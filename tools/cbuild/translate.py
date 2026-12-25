"""Translate one parsed Pascal routine into the C dialect of src/c (see c_build.py and asmopt.py): fixed-width
types, far pascal routines and far pointers left implicit (`-ml -p`), `NEAR` for near routines and data.

The C follows Delphi 1's code shapes where Borland C++ would choose differently: `for` loops as Delphi's
guard, store and bottom test; `case` as a compare chain on AL/AX; a function result in a `Result` local.
Anything outside the supported subset raises Unsupported with the construct's name, so a caller can
count what blocks each routine.
"""

from __future__ import annotations

import copy
import re
import zlib
from dataclasses import dataclass, field

from pascal import Header, Routine
from cbuild.editions import quoted
from sema import BOOLEAN, BUILTINS, INTEGER, LONGINT, STRING, WORD, Program, Symbol, Type, routine_scope

LONG_RIGHT_FIRST = {"+": "LONG_SUM", "-": "LONG_DIFFERENCE", "*": "LONG_PRODUCT", "div": "LONG_QUOTIENT"}  # rtl.h
LONG_CONDITIONS = {">": ("LONG_GREATER", "!="), ">=": ("LONG_AT_LEAST", "!="), "<": ("LONG_LESS", "!="),
                   "<=": ("LONG_AT_MOST", "!="), "=": ("LONG_EQUAL", "!="), "<>": ("LONG_EQUAL", "==")}
C_KEYWORDS = frozenset("auto break case char const continue default do double else enum extern float for goto if "
                       "int long register return short signed sizeof static struct switch typedef union unsigned "
                       "void volatile while far near pascal cdecl huge interrupt asm".split())


class Unsupported(Exception):
    pass


@dataclass
class Output:
    externs: dict[str, str] = field(default_factory=dict)  # C name -> declaration
    structs: dict[str, str] = field(default_factory=dict)  # struct name -> definition, in dependency order
    struct_names: dict[int, str] = field(default_factory=dict)  # id(Type) -> its struct name
    types: list[Type] = field(default_factory=list)  # every type named, kept alive for struct_names
    variants: set[str] = field(default_factory=set)  # structs laid out as views (see define_struct)


def scalar(t: Type) -> str:
    if t.kind == "int":
        return {(1, False): "uint8_t", (1, True): "int8_t", (2, True): "int", (2, False): "uint16_t",
                (4, True): "int32_t", (4, False): "uint32_t"}[(t.size, t.signed)]
    if t.kind in ("bool", "char", "enum"):
        return {1: "uint8_t", 2: "uint16_t", 4: "uint32_t"}[t.size]
    raise Unsupported(f"type {t.kind}")


class Translator:
    def __init__(self, program: Program, unit: str, routine: Routine, out: Output, far_of,
                 choices: tuple[int, ...] = (), literal=None) -> None:
        """choices: the spelling picked at each decision point, in order (0 where absent); see choose.
        literal: a string constant's text -> its offset in the original's code segment, or None."""
        self.p, self.unit, self.routine, self.out = program, unit, routine, out
        self.choices, self.points = choices, []
        self.far_of = far_of  # Symbol of a routine -> True when far
        self.scope = routine_scope(program, unit, routine)
        self.locals = {n for n, s in self.scope.items() if n not in program.scopes[unit] or s is not program.scopes[unit][n]}
        self.labels = 0
        self.negative_adds: list[int] = []  # constants n of `X + (-n)` (see asmopt.py)
        self.result_type: Type | None = None
        self.string_result: Type | None = None  # a string function's: stored through the Result parameter
        self.method_class: Type | None = None
        self.withs: list[tuple[str, Type]] = []  # open `with` records, innermost last: C lvalue and type
        self.literal = literal
        self.before: list[str] | None = None  # calls that build string temporaries ahead of the statement being translated
        self.strings = 0  # the string temporaries of that statement
        self.temps = 0  # compiler temporaries, each declared in the block that needs it: Delphi reuses the slots

    def choose(self, options: int, kind: str) -> int:
        """A decision point with options equivalent C spellings: the caller's choice, 0 by default.
        self.points lists each point's option count and kind, so a search can enumerate choice vectors."""
        k = len(self.points)
        self.points.append((options, kind))
        return min(self.choices[k], options - 1) if k < len(self.choices) else 0

    # ---- types
    def ctype(self, t: Type, name: str = "") -> str:
        """A C declarator for name of type t."""
        space = f" {name}" if name else ""
        if t.kind in ("int", "bool", "char", "enum"):
            return f"{scalar(t)}{space}"
        if t.kind == "set" and t.size in (1, 2):  # a small set is its bit mask
            return f"{'uint8_t' if t.size == 1 else 'uint16_t'}{space}"
        if t.kind == "set":
            return f"uint8_t{space}[{t.size}]" if name and not name.startswith("*") else f"uint8_t{space}"
        if t.kind in ("string", "file"):  # a string's length byte and characters, a file's record
            return f"uint8_t{space}[{t.size}]" if name and not name.startswith("*") else f"uint8_t{space}"
        if t.kind == "pointer":
            if t.target is None or t.target.kind in ("untyped",) or t.name.lower() == "pointer":
                return f"void *{name}"
            if t.target.kind == "array" and t.target.size == 0:
                raise Unsupported("open array pointer")
            if t.target.kind == "array":  # a pointer to the first element (row): no >64K array type
                return self.ctype(t.target.target, f"*{name}" if t.target.target.kind not in ("array", "string") else f"(*{name})")
            return self.ctype(t.target, f"*{name}")
        if t.kind in ("class", "external"):
            if t.kind == "class" and t.is_object:
                return f"struct {self.struct(t)}{space}"
            return f"void *{name}"
        if t.kind == "record":
            return f"struct {self.struct(t)}{space}"
        if t.kind == "array":  # indexed as [i - lo]
            return self.ctype(t.target, f"{name}[{t.hi - t.lo + 1}]")
        if t.kind == "proc" and not t.of_object:
            return f"void *{name}"
        raise Unsupported(f"type {t.kind}")

    def raise_(self, what: str) -> str:
        raise Unsupported(what)

    def struct(self, t: Type) -> str:
        """The C struct name of record or class t, defining it in self.out first; a second type with the
        same Pascal name (another unit's) gets a numbered name."""
        if not t.name:
            raise Unsupported("anonymous record")
        self.out.types.append(t)  # keeps id(t) unique
        if id(t) in self.out.struct_names:
            return self.out.struct_names[id(t)]
        name, n = t.name, 1
        while name in self.out.structs:
            n += 1
            name = f"{t.name}{n}"
        self.out.struct_names[id(t)] = name
        self.out.structs[name] = ""  # placeholder against recursion
        try:
            return self.define_struct(t, name)
        except Unsupported:
            del self.out.structs[name], self.out.struct_names[id(t)]
            raise

    def define_struct(self, t: Type, name: str) -> str:
        fields = sorted(t.fields.items(), key=lambda kv: (kv[1][0] if kv[1][0] is not None else -1))
        if any(off is not None and off < prev[0] + prev[1].size
               for (_, prev), (_, (off, _)) in zip(fields, fields[1:]) if prev[0] is not None):
            return self.define_variant(t, name, fields)
        members, offset, pad = [], 0, 0
        for fname, (off, ft) in fields:
            if off is None:
                raise Unsupported("class layout with an external parent")
            if off > offset:
                members.append(f"uint8_t Pad{pad}[{off - offset}];")
                pad += 1
            members.append(self.ctype(ft, ft and self.field_name(fname, t)) + ";")
            offset = off + ft.size
        if t.size > offset:
            members.append(f"uint8_t Pad{pad}[{t.size - offset}];")
        del self.out.structs[name]
        self.out.structs[name] = f"struct {name} {{ {' '.join(members)} }};"
        return name

    def define_variant(self, t: Type, name: str, fields: list) -> str:
        """A variant record: one union `v` of per-field views, each padded to its field's offset (C89 has no
        anonymous members); a field reads as `X.v.F.F`."""
        if t.kind != "record":
            raise Unsupported("variant record")
        views = []
        for fname, (off, ft) in fields:
            c = self.field_name(fname, t)
            pad = f"uint8_t Pad[{off}]; " if off else ""
            views.append(f"struct {{ {pad}{self.ctype(ft, c)}; }} {c};")
        views.append(f"uint8_t Size[{t.size}];")
        del self.out.structs[name]
        self.out.structs[name] = f"struct {name} {{ union {{ {' '.join(views)} }} v; }};"
        self.out.variants.add(name)
        return name

    def field_name(self, key: str, t: Type) -> str:
        return key.capitalize() if key in C_KEYWORDS else key

    # ---- names
    def cname(self, s: Symbol) -> str:
        return s.name if s.name.lower() not in C_KEYWORDS else f"pas_{s.name}"

    def returns_string(self, header: Header, unit: str) -> bool:
        return header.kind == "function" and header.result is not None \
            and self.p.type_of(unit, header.result, self.p.scopes[unit]).kind == "string"

    def declare_routine(self, s: Symbol, cname: str, header: Header, self_type: Type | None = None) -> None:
        if cname in self.out.externs:
            return
        params = self.c_params(header, s.unit, self_type)
        result = self.result_ctype(header, s.unit)
        tag = "/* STRING RESULT */ " if self.returns_string(header, s.unit) else ""
        tag += self.ref_tag(header, s.unit)
        self.out.externs[cname] = f"{tag}extern {result} {'' if self.far_of(s) else 'NEAR '}{cname}({params});"

    def ref_tag(self, header: Header, unit: str) -> str:
        """`/* REF ARGS n... */`: the pointer parameters that are references. Delphi passes one through ES:DI."""
        refs, at = [], 0
        for prm in header.params:
            t = self.p.type_of(unit, prm.type, self.p.scopes[unit]) if prm.type is not None else None
            for _ in prm.names:
                if self.param_decl(t, prm.mode, "X").find("*") < 0 and (t is None or t.kind not in ("pointer", "class")):
                    continue
                at += 1
                if t is None or prm.mode == "var" or t.kind not in ("pointer", "class"):
                    refs.append(at)
        return f"/* REF ARGS {' '.join(map(str, refs))} */ " if refs else ""

    def result_ctype(self, header: Header, unit: str) -> str:
        if header.kind == "procedure" or header.result is None:
            return "void"
        t = self.p.type_of(unit, header.result, self.p.scopes[unit])
        return "void" if t.kind == "string" else self.ctype(t)

    def c_params(self, header: Header, unit: str, self_type: Type | None) -> str:
        parts = ["uint8_t *Result"] if self.returns_string(header, unit) else []  # the caller's buffer
        for prm in header.params:
            t = self.p.type_of(unit, prm.type, self.p.scopes[unit]) if prm.type is not None else None
            for n in prm.names:
                copied = t is not None and t.kind == "string" and prm.mode not in ("var", "const")
                parts.append(self.param_decl(t, prm.mode, f"{n}Arg" if copied else n))
        if self_type is not None:
            parts.append("void *Self")
        return ", ".join(parts) or "void"

    def param_decl(self, t: Type | None, mode: str, name: str) -> str:
        if t is None:
            return f"void *{name}"
        if mode == "var" or mode == "const" and t.size > 4 or t.kind in ("record", "array", "string") and t.size > 4:
            if t.kind == "file":
                return f"void *{name}"
            return self.ctype(t, f"*{name}")
        if t.kind in ("record", "array"):
            raise Unsupported("small record value parameter")
        if t.kind == "real" or t.kind == "set" and t.size > 2:
            raise Unsupported(f"{t.kind} parameter")
        return self.ctype(t, name)

    def global_var(self, s: Symbol) -> str:
        name = self.cname(s)
        if s.absolute is not None:
            return self.alias(s)
        if name not in self.out.externs:
            self.out.externs[name] = f"extern {self.ctype(s.type, 'NEAR ' + name)};"
        return name

    # ---- routine
    def translate(self) -> str:
        r, h = self.routine, self.routine.header
        if r.body is None or r.body[0] != "block":
            raise Unsupported("assembler routine")
        if any(isinstance(d, Routine) for d in r.decls):
            raise Unsupported("nested routine")
        name = h.name.replace(".", "__")
        self_type = None
        if "." in h.name:
            self_type = self.scope["self"].type
            if h.kind in ("constructor", "destructor"):
                raise Unsupported(h.kind)
            self.method_class = self_type
        params = self.c_params(h, self.unit, self_type)
        result = self.result_ctype(h, self.unit)
        body: list[str] = []
        decls: list[str] = []
        body += self.string_copies(h, decls)
        if self.returns_string(h, self.unit):
            self.string_result = self.scope["result"].type
        elif h.result is not None:
            self.result_type = self.scope["result"].type
            decls.append(self.ctype(self.result_type, "Result") + ";")
        for d in r.decls:
            if d[0] == "var":
                if d[3] is not None:
                    continue  # an alias: each use names the variable it overlays (see alias)
                for n in d[1]:
                    decls.append(self.ctype(self.scope[n.lower()].type, n) + ";")
            elif d[0] == "const" and d[2] is not None:
                raise Unsupported("typed local constant")
            elif d[0] == "label":
                pass
        body.extend(self.stmts(r.body[1]))
        if self.result_type is not None:
            body.append("return Result;")
        far = h.far_switch or "." in h.name or "far" in h.directives or "export" in h.directives \
            or h.name.lower() in {x.name.lower() for x in self.p.units[self.unit].interface if isinstance(x, Header)}
        tag = f"/* ADD NEGATIVE {' '.join(map(str, self.negative_adds))} */\n" if self.negative_adds else ""
        if self.string_result is not None:
            tag = "/* STRING RESULT */\n" + tag
        text = tag + f"{result} {'' if far else 'NEAR '}{name}({params})\n{{ " + " ".join(decls)
        text += ("\n  " if decls else "") + "\n  ".join(body) + " }"
        return text

    def string_copies(self, h: Header, decls: list[str]) -> list[str]:
        """Delphi copies a value `string` parameter into the frame: the C parameter is NameArg, the copy Name."""
        out = []
        for prm in h.params:
            if prm.type is None or prm.mode in ("var", "const"):
                continue
            t = self.p.type_of(self.unit, prm.type, self.p.scopes[self.unit])
            if t.kind == "string":
                for n in prm.names:
                    if t.size != 256:
                        raise Unsupported("short string value parameter")
                    self.out.externs["StrParam"] = "extern void StrParam(uint8_t NEAR *Copy, uint8_t *Arg);"
                    decls.append(self.ctype(t, n) + ";")
                    out.append(f"StrParam({n}, {n}Arg);")
        return out

    # ---- strings
    RTL = {"PStrLoad": "/* STRING RESULT */ extern void PStrLoad(uint8_t *Temp, uint8_t *Source);",
           "PStrCat": "/* STRING RESULT */ extern void PStrCat(uint8_t *Temp, uint8_t *Source);",
           "PStrStore": "/* REF ARGS */ extern void PStrStore(uint8_t *Source, uint8_t *Dest, uint8_t MaxLength);",
           "SysCharStr": "/* STRING RESULT */ extern void SysCharStr(uint8_t *Dest, uint8_t Ch);",
           "IntToStr": "/* STRING RESULT */ extern void IntToStr(uint8_t *Result, int32_t Value);"}

    def rtl(self, name: str) -> str:
        self.out.externs[name] = self.RTL[name]
        return name

    def string_temp(self) -> str:
        if self.before is None:
            raise Unsupported("string temporary in a loop condition")
        self.strings += 1
        return f"Temp{self.strings}"

    def terms(self, e: object) -> list:
        return self.terms(e[2]) + self.terms(e[3]) if e[0] == "bin" and e[1] == "+" else [e]

    def literal_text(self, e: object) -> str | None:
        """The string constant e is, by value or name."""
        value = self.p.fold(self.unit, e, self.scope) if e[0] in ("str", "name", "field") else None
        return e[1] if e[0] == "str" else value if isinstance(value, str) else None

    def string(self, e: object) -> str:
        """e as a pointer to a string; a computed one is built in a temporary by calls in self.before."""
        constant = self.literal_text(e)
        if constant is not None:
            offset = self.literal(constant) if self.literal is not None else 0
            if offset is None:
                raise Unsupported("string literal not in the original")
            return f"CODE_TEXT({quoted(constant)})"
        parts = self.terms(e)
        if len(parts) > 1:
            temp = self.string_temp()
            first = self.string(parts[0])
            self.before.append(f"{self.rtl('PStrLoad')}({temp}, {first});")
            for x in parts[1:]:
                text = self.string(x)
                self.before.append(f"{self.rtl('PStrCat')}({temp}, {text});")
            return temp
        if e[0] == "call" and e[1] == ("name", "IntToStr") or e[0] == "call" and e[1][0] == "name" and e[1][1].lower() == "inttostr":
            temp = self.string_temp()
            text, t = self.expr(e[2][0], LONGINT)
            self.before.append(f"{self.rtl('IntToStr')}({temp}, {text if t.size == 4 else f'(int32_t){self.paren(text)}'});")
            return temp
        text, t = self.expr(e, STRING)
        if t.kind == "char" or t.kind == "int" and e[0] == "str":
            temp = self.string_temp()
            self.before.append(f"{self.rtl('SysCharStr')}({temp}, {text});")
            return temp
        if t.kind != "string":
            raise Unsupported(f"{t.kind} as a string")
        return text

    # ---- statements
    def stmts(self, stmts: list) -> list[str]:
        out = []
        for s, near in zip(stmts, zip([None, *stmts], [*stmts[1:], None])):
            lines = self.stmt(s)
            if self.zero_word(s) and any(self.zero_word(x) for x in near):
                # asmopt.py takes two constant word stores in a row for the halves of a LongInt
                lines = ["_AX = 0;", lines[0].replace(" = 0;", " = _AX;")]
            out.extend(lines)
        return out

    def zero_word(self, s: tuple | None) -> bool:
        """`Record.Field := 0` on a word."""
        if s is None or s[0] != "assign" or self.p.fold(self.unit, s[2], self.scope) != 0:
            return False
        saved = copy.deepcopy((self.out.structs, self.out.externs))
        try:
            text, t = self.lvalue(s[1])
        except Unsupported:
            return False
        finally:
            self.out.structs, self.out.externs = saved
        return t.kind == "int" and t.size == 2 and "." in text

    def block(self, s: object) -> str:
        lines = self.stmt(s)
        return lines[0] if len(lines) == 1 else "{ " + " ".join(lines) + " }"

    def arm(self, s: object) -> str:
        """block, an `if` braced: without an `else` it would take the next arm's."""
        text = self.block(s)
        return f"{{ {text} }}" if text.startswith("if ") else text

    def stmt(self, s: object) -> list[str]:
        """s in C. String temporaries live in a block around the statement that needs them."""
        if s[0] not in ("assign", "expr", "if", "case"):
            return self.plain_stmt(s)
        saved, self.before, self.strings = (self.before, self.strings), [], 0
        lines = self.plain_stmt(s)
        before, n = self.before, self.strings
        self.before, self.strings = saved
        if not n:
            return lines
        return ["{ " + " ".join([f"uint8_t Temp{k + 1}[256];" for k in range(n)] + before + lines) + " }"]

    def plain_stmt(self, s: object) -> list[str]:
        kind = s[0]
        if kind == "block":
            inner = self.stmts(s[1])
            return ["{ " + " ".join(inner) + " }"] if inner else [";"]
        if kind == "assign":
            target, ttype = self.lvalue(s[1])
            if ttype.kind == "string":
                source = self.string(s[2])
                return [f"{self.rtl('PStrStore')}({source}, {target}, {ttype.hi});"]
            value, vtype = self.expr(s[2], ttype)
            if "[" in target and ttype.kind in ("int", "bool", "char", "enum") and ttype.size <= 2 \
                    and not isinstance(self.p.fold(self.unit, s[2], self.scope), int) and self.choose(2, "value") == 1:
                # Delphi evaluates the value before the target's address
                reg = ("_CL", "_CX") if "][" in target or "/" in target else ("_DL", "_DX")
                pin = reg[ttype.size - 1]
                if ttype.size == 1 and s[2][0] == "bin" and vtype.size == 2:  # computed as a word, stored as a byte
                    return [f"_AX = {value};", f"{pin} = _AL;", f"{target} = {pin};"]
                return [f"{pin} = {value};", f"{target} = {pin};"]
            return [f"{target} = {self.convert(value, vtype, ttype)};"]
        if kind == "expr":
            if s[1][0] == "name" and s[1][1].lower() == "exit":
                return ["return Result;" if self.result_type is not None else "return;"]
            return [self.call_stmt(s[1])]
        if kind == "if":
            cond = self.cond(s[1])
            if self.choose(2, "if") == 1:  # Delphi's layout spelled out: inverted test, then-arm, jump over else-arm
                self.labels += 1
                n = self.labels
                then = self.block(s[2])
                if s[3] is None:
                    return [f"if (!({cond})) goto e{n};", then, f"e{n}: ;"]
                return [f"if (!({cond})) goto f{n};", then, f"goto e{n};", f"f{n}: {self.block(s[3])}", f"e{n}: ;"]
            text = f"if ({cond}) {self.block(s[2])}"
            if s[3] is not None:
                text += f" else {self.block(s[3])}"
            return [text]
        if kind == "while":
            saved, self.before = self.before, None
            cond = self.cond(s[1])
            self.before = saved
            # Delphi tests at the top, a C while at the bottom
            return [f"for (;;) {{ if (!({cond})) break; {self.block(s[2])} }}"]
        if kind == "repeat":
            return [f"do {{ {' '.join(self.stmts(s[1]))} }} while (!({self.cond(s[2])}));"]
        if kind == "for":
            return self.for_(s)
        if kind == "case":
            return self.case(s)
        if kind == "with":
            return self.with_(s)
        if kind == "empty":
            return [";"]
        raise Unsupported(f"statement {kind}")

    def with_(self, s: tuple) -> list[str]:
        """Delphi keeps the address of a record reached through a pointer in a frame temporary; a named one it addresses."""
        _, subjects, body = s
        decls: list[str] = []
        out, opened = [], len(self.withs)
        for subject in subjects:
            text, t = self.expr(subject, None)
            if t.kind != "record" and not (t.kind == "class" and t.fields):
                raise Unsupported(f"with on {t.kind}")
            if t.kind == "record" and ("*" in text or "[" in text):
                self.temps += 1
                name = f"With{self.temps}"
                decls.append(f"struct {self.struct(t)} *{name};")
                out.append(f"{name} = {self.address(text)};")
                text = f"(*{name})"
            self.withs.append((text, t))
        out += self.stmts(body[1]) if body[0] == "block" else self.stmt(body)
        del self.withs[opened:]
        return ["{ " + " ".join(decls + out) + " }"]

    def for_(self, s: tuple) -> list[str]:
        _, var, a, direction, b, body = s
        v, vt = self.lvalue(var)
        start, st = self.expr(a, vt)
        bound = self.p.fold(self.unit, b, self.scope)
        first = self.p.fold(self.unit, a, self.scope)
        self.labels += 1
        n = self.labels
        step = "++" if direction == "to" else "--"
        if not isinstance(bound, int) or not isinstance(first, int):
            limit, lt = self.expr(b, vt)
            out = []
            if not isinstance(bound, int):  # Delphi evaluates the bound once, into a temporary
                self.temps += 1
                name = f"Last{self.temps}"
                if vt.size == 1 and b[0] == "bin" and lt.size == 2:
                    out, limit = [f"{self.ctype(vt, name)}; _AX = {limit}; {name} = _AL;"], name
                else:
                    out, limit = [f"{self.ctype(vt, name)}; {name} = {self.convert(limit, lt, vt)};"], name
            past = ">" if direction == "to" else "<"
            loop = out + [f"{v} = {start};", f"if ({v} {past} {limit}) goto out{n};", f"goto body{n};", f"next{n}: {v}{step};",
                          f"body{n}: {self.block(body)}", f"if ({v} != {limit}) goto next{n};", f"out{n}: ;"]
            return ["{ " + " ".join(loop) + " }"]
        if (bound < first) if direction == "to" else (bound > first):
            return []
        return [f"{v} = {start}; goto body{n};", f"next{n}: {v}{step};",
                f"body{n}: {self.block(body)}", f"if ({v} != {bound}) goto next{n};"]

    def case(self, s: tuple) -> list[str]:
        """Three spellings: a C switch, an else-if chain on the selector, or one through AL/AX (Delphi loads
        the selector once)."""
        _, e, arms, other = s
        selector, st = self.expr(e, None)
        if st.size not in (1, 2):
            raise Unsupported("case on a LongInt")
        spelling = self.choose(3, "case")
        if spelling == 0:
            body = []
            for labels, arm in arms:
                for label in labels:
                    if label[0] != "range":
                        body.append(f"case {self.expr(label, st)[0]}:")
                        continue
                    lo, hi = (self.p.fold(self.unit, x, self.scope) for x in label[1:])
                    if not (isinstance(lo, int) and isinstance(hi, int) and 0 <= hi - lo < 32):
                        raise Unsupported("case range in a switch")
                    body += [f"case {v}:" for v in range(lo, hi + 1)]
                body.append(f"{self.block(arm)} break;")
            if other is not None:
                body.append(f"default: {self.block(other)} break;")
            return [f"switch ({selector}) {{ {' '.join(body)} }}"]
        pin = ("_AL" if st.size == 1 else "_AX") if spelling == 2 else None
        v = pin or selector
        out = [f"{pin} = {selector};"] if pin else []
        text = ""
        for k, (labels, arm) in enumerate(arms):
            tests = []
            for label in labels:
                if label[0] == "range":
                    tests.append(f"({v} >= {self.expr(label[1], st)[0]} && {v} <= {self.expr(label[2], st)[0]})")
                else:
                    tests.append(f"{v} == {self.expr(label, st)[0]}")
            text += f"{'else ' if k else ''}if ({' || '.join(tests)}) {self.arm(arm)} "
        if other is not None:
            text += f"else {self.arm(other)}"
        return out + [text.strip()]

    def call_stmt(self, e: object) -> str:
        text, t = self.expr(e, None, statement=True)
        if not text.endswith((")", "++", "--")) and " += " not in text and " -= " not in text:
            raise Unsupported("expression statement")
        return text + ";"

    # ---- expressions
    def lvalue(self, e: object) -> tuple[str, Type]:
        if e[0] == "name" and e[1].lower() == self.routine.header.name.rpartition(".")[2].lower() \
                and (self.result_type or self.string_result) is not None:
            return "Result", self.result_type or self.string_result
        text, t = self.expr(e, None, lvalue=True)
        return text, t

    def cond(self, e: object) -> str:
        text, t = self.expr(e, BOOLEAN)
        return text

    def convert(self, text: str, src: Type, dst: Type) -> str:
        return text

    def lookup(self, name: str) -> Symbol:
        key = name.lower()
        s = self.scope.get(key)
        if s is None and key in BUILTINS:
            return Symbol("type", name, self.unit, type=BUILTINS[key])
        if s is None:
            s = self.p.find_public(self.unit, key)
        if s is None and self.method_class is not None:
            if key in self.method_class.fields or key in self.method_class.methods:
                return Symbol("member", name, self.unit)
        if s is None and self.p.oracle is not None:  # a constant of a VCL or Windows unit
            question = ("const", name)
            self.p.oracle.ask([question])
            value = self.p.oracle.get(question)
            if isinstance(value, int):
                return Symbol("const", name, self.unit, value=("num", value))
        if s is None:
            raise Unsupported(f"unknown name {name}")
        return s

    def in_with(self, name: str) -> tuple[str, Type] | None:
        """name as a field of the innermost open `with` record that has it."""
        for text, t in reversed(self.withs):
            if name.lower() in t.fields:
                return self.field_of(text, t, name)
            if name.lower() in t.methods:
                raise Unsupported("method in a with")
        return None

    def expr(self, e: object, want: Type | None, lvalue: bool = False, statement: bool = False) -> tuple[str, Type]:
        kind = e[0]
        if kind == "num":
            if isinstance(e[1], float):
                raise Unsupported("real literal")
            v = e[1]
            return (str(v) if v < 10 else hex(v).upper().replace("0X", "0x")), (INTEGER if -32768 <= v <= 32767 else WORD if v <= 65535 else LONGINT)
        if kind == "str":
            if len(e[1]) == 1:
                return str(ord(e[1])), BOOLEAN.__class__("char", 1)
            return self.string(e), STRING
        if kind == "nil":
            return "0", Type("pointer", 4)
        if kind == "name":
            return self.name_expr(e[1], statement)
        if kind == "un":
            text, t = self.expr(e[2], want)
            if e[1] == "not" and e[2][0] == "bin" and e[2][1] == "in":
                return text.removesuffix("!= 0") + "== 0", t  # one test of the element's bit
            if e[1] == "-":
                return f"-{self.paren(text)}", t
            if t.kind == "bool":
                return f"!{self.paren(text)}" if " && " in text or " || " in text else f"{self.paren(text)} == 0", t
            return f"~{self.paren(text)}", t
        if kind == "bin":
            return self.binary(e)
        if kind == "call":
            return self.call(e, statement)
        if kind == "deref":
            text, t = self.expr(e[1], None)
            if t.kind != "pointer" or t.target is None:
                raise Unsupported("dereference of an untyped pointer")
            if t.target.kind == "string":
                return text, t.target
            if t.target.kind == "array":
                return text, t  # P^[i]: P points at the first element (see ctype)
            return f"(*{text})", t.target
        if kind == "index":
            text, t = self.expr(e[1], None)
            if t.kind == "pointer" and t.target is not None and t.target.kind == "array":
                t = t.target  # declared as a pointer to its first element, indexed directly
            indexes = []
            if t.kind == "string" and len(e[2]) == 1:
                i, _ = self.expr(e[2][0], INTEGER)
                return f"{text}[{i}]", Type("char", 1)
            for idx in e[2]:
                if t.kind != "array":
                    raise Unsupported(f"index into {t.kind}")
                i, _ = self.expr(idx, INTEGER)
                if t.lo and not indexes and not i.lstrip("-").isdigit() and self.choose(2, "bound") == (t.lo > 0):
                    text = f"({text} - {t.lo})"  # Delphi folds the lower bound into the displacement
                elif t.lo:
                    i = f"{self.paren(i)} - {t.lo}"
                indexes.append(i)
                text, t = f"{text}[{i}]", t.target
            if len(indexes) == 2 and lvalue and not indexes[1].isalnum() and self.choose(2, "index") == 1:
                head = text[:-len(f"[{indexes[0]}][{indexes[1]}]")]
                text = f"{head}[(_DX = {indexes[1]}, {indexes[0]})][_DX]"
            scaled = t.size > 1 and t.kind not in ("string", "array", "set")  # Delphi forms the offset of the last index first
            pick = self.choose(3 if scaled else 2, "index") if len(indexes) == 2 and not lvalue else 0
            if pick == 2:
                return self.scaled_cell(e[1], text[:-len(f"[{indexes[0]}][{indexes[1]}]")], indexes, t), t
            if pick == 1:  # Delphi loads the last index into DX first
                head = text[:-len(f"[{indexes[0]}][{indexes[1]}]")]
                reg = "_BX" if "/" in indexes[0] + indexes[1] else "_DX"  # a division clobbers DX
                text = f"({reg} = {indexes[1]}, {head}[{indexes[0]}][{reg}])"
            return text, t
        if kind == "field":
            return self.field(e)
        if kind == "addr":
            text, t = self.expr(e[1], None)
            if t.kind == "string":
                return text, Type("pointer", 4, target=t)
            return f"&{text}", Type("pointer", 4, target=t)
        raise Unsupported(f"expression {kind}")

    def paren(self, text: str) -> str:
        """text as one operand: bare when a name or number, or when its first `(` closes at its end."""
        if text.replace("_", "").isalnum():
            return text
        depth = 0
        for k, c in enumerate(text):
            depth += (c == "(") - (c == ")")
            if depth == 0:
                break
        return text if text.startswith("(") and k == len(text) - 1 else f"({text})"

    def address(self, text: str) -> str:
        """The address of the lvalue text: the pointer itself for a dereference."""
        return text[2:-1] if text.startswith("(*") and self.paren(text) == text else f"&{text}"

    def binary(self, e: tuple) -> tuple[str, Type]:
        op = e[1]
        if op == "in":
            return self.member_of(e[2], e[3])
        if op in ("is", "as", "/"):
            raise Unsupported(f"operator {op}")
        lt_text, lt = self.expr(e[2], None)
        rt_text, rt = self.expr(e[3], lt)
        if lt.kind in ("string", "set", "real") or rt.kind in ("string", "set", "real"):
            raise Unsupported(f"{lt.kind} operands")
        boolean = lt.kind == "bool" and op in ("and", "or", "xor")
        cop = {"=": "==", "<>": "!=", "<": "<", ">": ">", "<=": "<=", ">=": ">=", "+": "+", "-": "-", "*": "*",
               "div": "/", "mod": "%", "shl": "<<", "shr": ">>",
               "and": "&&" if boolean else "&", "or": "||" if boolean else "|", "xor": "^" if not boolean else "!="}[op]
        right = self.p.fold(self.unit, e[3], self.scope)
        if op == "+" and isinstance(right, int) and right < 0:
            self.negative_adds.append(-right)
        if op in ("=", "<>", "<", ">", "<=", ">="):
            if self.mixed(e, lt, rt):  # Delphi compares them as LongInts
                lt_text, rt_text, lt, rt = f"(int32_t){self.paren(lt_text)}", f"(int32_t){self.paren(rt_text)}", LONGINT, LONGINT
            t = BOOLEAN
        elif boolean:
            t = BOOLEAN
        else:
            if op in ("+", "-", "*", "div", "mod") and self.mixed(e, lt, rt):
                lt_text, rt_text, lt, rt = f"(int32_t){self.paren(lt_text)}", f"(int32_t){self.paren(rt_text)}", LONGINT, LONGINT
            t = lt if lt.size >= rt.size else rt
            if t.kind == "int" and t.size == 2 and op in ("+", "-") and self.has_constant_term(e[2]):
                # Delphi keeps each constant where it stands; Borland would fold or move it
                lt_text = f"{'(int)' if t.signed else ''}(_AX = {lt_text})"
        if op == "shr" and lt.kind == "int":  # Delphi's shift is logical, a promoted Byte's too
            size = max(lt.size, 2)
            text = f"({scalar(Type('int', size))}){self.paren(lt_text)} >> {self.paren(rt_text)}"
            return (f"({scalar(Type('int', size, signed=True))})({text})", INTEGER if size == 2 else LONGINT) if lt.signed or lt.size == 1 else (text, lt)
        if op == "mod" and isinstance(right, int) and right > 0 and right & (right - 1) == 0 and lt.kind == "int" \
                and lt.size == 2 and not lt.signed:  # Delphi divides where Borland masks
            return f"(_CX = {right}, {lt_text}) % _CX", t
        if not boolean and rt.kind in ("int", "bool", "char", "enum") and rt.size <= 2 and self.computed(e[3], rt, lt, cop) \
                and self.choose(2, "order") == 1:
            return self.right_first(lt_text, cop, rt_text, lt, rt), t
        if t.kind == "int" and t.size == 4 and op in LONG_RIGHT_FIRST and self.choose(2, "long") == 1:
            self.out.externs[LONG_RIGHT_FIRST[op]] = f"extern int32_t {LONG_RIGHT_FIRST[op]}(int32_t Right, int32_t Left);"
            rt_text, lt_text = (f"(uint16_t){self.paren(x)}" if xt.size == 1 and not xt.signed else x
                                for x, xt in ((rt_text, rt), (lt_text, lt)))
            return f"{LONG_RIGHT_FIRST[op]}({rt_text}, {lt_text})", t
        if op in LONG_CONDITIONS and 4 in (lt.size, rt.size) and lt.kind == rt.kind == "int" and re.search(r"\b[A-Za-z]\w*\(", rt_text) \
                and self.choose(2, "long") == 1:  # a call on the right goes first
            name, test = LONG_CONDITIONS[op]
            self.out.externs[name] = f"extern uint8_t {name}(int32_t Right, int32_t Left);"
            return f"{name}({rt_text}, {lt_text}) {test} 0", t
        return f"{self.paren(lt_text)} {cop} {self.paren(rt_text)}", t

    def member_of(self, element: object, members: object) -> tuple[str, Type]:
        """`element in members` for a set variable; Delphi masks a constant element in place and calls System otherwise."""
        if members[0] not in ("name", "field", "index", "deref"):
            raise Unsupported("in a set expression")
        s, t = self.expr(members, None)
        if t.kind != "set":
            raise Unsupported(f"in {t.kind}")
        k = self.p.fold(self.unit, element, self.scope)
        if isinstance(k, int):
            byte = k // 8 - t.lo // 8
            return (f"({s} & {1 << k % 8})" if t.size == 1 else f"(((uint8_t *)&{s})[{byte}] & {1 << k % 8})") + " != 0", BOOLEAN
        if t.size <= 2 or t.lo >= 8:
            raise Unsupported("in a small set")
        text, _ = self.expr(element, None)
        self.out.externs["SysSetMask"] = "extern void CDECL SysSetMask(void);"
        return f"(_AL = {text}, _AH = 1, _DX = {t.size}, SysSetMask(), _BX = _DX, {s}[_BX] & _AL) != 0", BOOLEAN

    def mixed(self, e: tuple, lt: Type, rt: Type) -> bool:
        """An Integer and a Word operand; a constant both can hold takes the other's type."""
        return lt.kind == rt.kind == "int" and lt.size == rt.size == 2 and lt.signed != rt.signed and not any(
            isinstance(v := self.p.fold(self.unit, x, self.scope), int) and 0 <= v <= 32767 for x in e[2:4])

    def scaled_cell(self, table: tuple, head: str, indexes: list[str], t: Type) -> str:
        """head[Row][Column] with the column's byte offset formed first and held in DX, or in CX when the row needs DX."""
        reg = "_CX" if re.search(r"_D[XLH]\b|/|%", indexes[0]) else "_DX"
        offset = f"{reg} = {self.paren(indexes[1])} * {t.size}"
        while table[0] in ("field", "index"):
            table = table[1]
        if table[0] == "name" and self.in_with(table[1]) is None and self.lookup(table[1]).kind == "var":  # in the data segment
            return f"({offset}, *({self.ctype(t, 'NEAR *')})&((uint8_t NEAR *){head})[{self.paren(indexes[0])} * sizeof({head}[0]) + {reg}])"
        return f"({offset}, *({self.ctype(t, '*')})((uint8_t *){head}[{indexes[0]}] + {reg}))"

    def computed(self, e: object, t: Type, other: Type, op: str) -> bool:
        """Operand e needs code of its own: it is not a constant, nor a variable the instruction can name."""
        if isinstance(self.p.fold(self.unit, e, self.scope), int):
            return False
        bytes_compared = t.size == other.size == 1 and op in ("==", "!=", "<", ">", "<=", ">=")
        return e[0] != "name" or t.size == 1 and not bytes_compared or self.lookup(e[1]).kind == "routine"

    def right_first(self, left: str, op: str, right: str, lt: Type, rt: Type) -> str:
        """`left op right` with the right operand evaluated first and kept in the first register the left operand
        leaves free: DX, CX, then SI (Delphi's BX, see asmopt.py); CX for a divisor. Where the left operand needs them
        all, it goes first, into CX."""
        def busy(text: str) -> set[str]:
            used = {r for r in ("DX", "CX", "SI") if re.search(rf"_{r[0]}[XLHI]\b", text)}
            used |= {"DX", "CX"} if "/" in text or "%" in text else {"DX"} if " * " in text else set()
            return used | ({"DX"} if re.search(r"\]\[(?!\d)", text) else set())  # a map column
        compare = {"==": "==", "!=": "!=", "<": ">", ">": "<", "<=": ">=", ">=": "<="}
        if lt.size == rt.size == 1 and op in ("==", "!=") and left.endswith(")") and right.endswith(")") and "[" not in left + right:
            return f"{self.paren(right)} {op} {self.paren(left)}"  # two calls
        free = [r for r in (("CX",) if op in ("/", "%") else ("DX", "CX", "SI")) if r not in busy(left)]
        if not free:
            if op not in ("+", "*", *compare) or "CX" in busy(right):
                return f"{self.paren(left)} {op} {self.paren(right)}"
            left, right, lt, rt, op, free = right, left, rt, lt, compare.get(op, op), ["CX"]
        if lt.size == rt.size == 1 and op in compare and free[0] != "SI":
            pin = value = f"_{free[0][0]}L"
        else:
            pin = f"_{free[0]}"
            unsigned = not lt.signed and lt.size == 2 or op == "*" and not (lt.signed and rt.signed)
            value = pin if unsigned else f"(int){pin}"
        return f"({pin} = {right}, {left}) {op} {value}"

    def has_constant_term(self, e: object) -> bool:
        """e is a sum or difference with a constant term."""
        return e[0] == "bin" and e[1] in ("+", "-") and any(
            isinstance(self.p.fold(self.unit, x, self.scope), int) or self.has_constant_term(x) for x in e[2:4])

    def name_expr(self, name: str, statement: bool) -> tuple[str, Type]:
        low = name.lower()
        if low in ("true", "false"):
            return ("1" if low == "true" else "0"), BOOLEAN
        if (found := self.in_with(name)) is not None:
            return found
        s = self.lookup(name)
        if s.kind == "member":
            return self.member(("name", "Self"), name)
        if s.kind == "const":
            v = self.p.fold(s.unit, s.value, self.p.scopes[s.unit])
            if not isinstance(v, int):
                raise Unsupported("non-integer constant")
            return (str(v) if -10 < v < 10 else hex(v) if v >= 0 else str(v)), (s.type if s.type is not None else WORD if 32767 < v <= 65535 else INTEGER)
        if s.kind == "routine":
            return self.call(("call", ("name", name), []), statement)
        if s.kind in ("param", "local") or name.lower() in self.locals and s.kind == "var":
            if s.kind == "param" and s.type.kind in ("string", "file"):
                return self.cname(s), s.type
            if s.kind == "param" and (s.mode == "var" or s.mode == "const" and s.type.size > 4
                                      or s.type.kind in ("record", "array") and s.type.size > 4):
                return f"(*{self.cname(s)})", s.type
            if s.kind == "param" and s.type.kind == "untyped":
                raise Unsupported("untyped parameter")
            if s.absolute is not None:
                return self.alias(s), s.type
            return self.cname(s), s.type
        if s.kind == "var":
            return self.global_var(s), s.type
        raise Unsupported(f"name of kind {s.kind}")

    def alias(self, s: Symbol) -> str:
        """`X: T absolute Y` as Y's storage read through T."""
        target, t = self.expr(s.absolute, None)
        if target.startswith("(*") and t.kind == s.type.kind and t.size == s.type.size:
            return target
        if s.type.kind == "pointer" and s.type.target is not None and target.isidentifier():
            struct = self.ctype(s.type, "NEAR *").replace(" ", "")  # one name per pointer type
            name = f"{target[:22]}_{zlib.crc32(struct.encode()) & 0xFFFFFF:06x}"
            self.out.externs[name] = f"extern {self.ctype(s.type, 'NEAR ' + name)};"
            return name
        return f"(*({self.ctype(s.type, '(*)')})&{self.paren(target)})"

    def field(self, e: tuple) -> tuple[str, Type]:
        base = e[1]
        if base[0] == "name" and base[1].lower() in self.p.public and base[1].lower() not in self.scope:
            s = self.p.public[base[1].lower()].get(e[2].lower())
            if s is None:
                raise Unsupported(f"unknown {base[1]}.{e[2]}")
            if s.kind == "routine":
                return self.call(("call", ("name", e[2]), []), False, symbol=s)
            return self.name_expr_symbol(s)
        return self.member(base, e[2])

    def name_expr_symbol(self, s: Symbol) -> tuple[str, Type]:
        if s.kind == "var":
            return self.global_var(s), s.type
        if s.kind == "const":
            v = self.p.fold(s.unit, s.value, self.p.scopes[s.unit])
            if not isinstance(v, int):
                raise Unsupported("non-integer constant")
            return str(v), s.type if s.type is not None else INTEGER
        raise Unsupported(f"qualified {s.kind}")

    def member(self, base: object, name: str) -> tuple[str, Type]:
        text, t = self.expr(base, None) if base != ("name", "Self") else ("Self", self.method_class)
        return self.field_of(text, t, name)

    def field_of(self, text: str, t: Type, name: str) -> tuple[str, Type]:
        key = name.lower()
        if t.kind == "record":
            if key not in t.fields:
                raise Unsupported(f"no field {name}")
            c = self.field_name(key, t)
            if self.struct(t) in self.out.variants:
                return f"{text}.v.{c}.{c}", t.fields[key][1]
            return f"{text}.{c}", t.fields[key][1]
        if t.kind == "pointer" and t.target is not None and t.target.kind == "record":
            raise Unsupported("implicit dereference")
        if t.kind == "class" and not t.is_object:
            if key in t.fields:
                off, ft = t.fields[key]
                if off is None:
                    raise Unsupported("field of a class with an external parent")
                self.struct(t)
                return f"((struct {t.name} *){text})->{self.field_name(key, t)}", ft
            raise Unsupported(f"class member {name}")
        if t.kind == "class" and t.is_object:
            if key in t.fields:
                self.struct(t)
                return f"{text}.{self.field_name(key, t)}", t.fields[key][1]
            raise Unsupported(f"object member {name}")
        raise Unsupported(f"member of {t.kind}")

    def call(self, e: tuple, statement: bool, symbol: Symbol | None = None) -> tuple[str, Type]:
        fn = e[1]
        if symbol is None:
            if fn[0] == "field":
                base = fn[1]
                if base[0] == "name" and base[1].lower() in self.p.public and base[1].lower() not in self.scope:  # Unit.Name(...)
                    s = self.p.public[base[1].lower()].get(fn[2].lower())
                    if s is None:
                        raise Unsupported(f"unknown {base[1]}.{fn[2]}")
                    return self.cast(s.type, e[2]) if s.kind == "type" else self.call(e, statement, symbol=s)
                return self.method_call(fn, e[2])
            if fn[0] != "name":
                raise Unsupported("call through an expression")
            low = fn[1].lower()
            if low in INTRINSICS:
                return INTRINSICS[low](self, e[2])
            s = self.lookup(fn[1])
            if s.kind == "type":
                return self.cast(s.type, e[2])
            if s.kind == "member":
                return self.method_call(("field", ("name", "Self"), fn[1]), e[2])
            symbol = s
        if symbol.kind != "routine":
            raise Unsupported(f"call of {symbol.kind}")
        routine = symbol.value
        header = routine.header if isinstance(routine, Routine) else routine
        cname = self.cname(symbol)
        self.declare_routine(symbol, cname, header)
        if self.returns_string(header, symbol.unit):
            if statement:
                raise Unsupported("string function as a statement")
            args = self.args(header, symbol.unit, e[2])
            temp = self.string_temp()  # allocated after those of its arguments
            self.before.append(f"{cname}({', '.join([temp] + args)});")
            return temp, STRING
        args = self.args(header, symbol.unit, e[2])
        result = self.p.type_of(symbol.unit, header.result, self.p.scopes[symbol.unit]) if header.result is not None else None
        return f"{cname}({', '.join(args)})", result or Type("void", 0)

    def cast(self, to: Type, values: list) -> tuple[str, Type]:
        if len(values) != 1:
            raise Unsupported("bad typecast")
        text, t = self.expr(values[0], to)
        if to.kind in ("int", "bool", "char", "enum") and t.kind in ("int", "bool", "char", "enum"):
            if to.size == 1 and t.size == 2 and values[0][0] == "bin" and "_AX" not in text:  # Delphi computes in AX
                return f"({scalar(to)})(_AX = {text})", to
            return (f"({scalar(to)})({text})" if t.size != to.size or t.signed != to.signed else text), to
        if to.kind in ("class", "external", "pointer") and t.kind in ("class", "external", "pointer"):
            if to.kind == "pointer" and to is not t:
                return f"(({self.ctype(to)}){text})", to
            return text, to
        raise Unsupported("typecast")

    def args(self, header: Header, unit: str, values: list) -> list[str]:
        params = [(p, n) for p in header.params for n in p.names]
        if len(params) != len(values):
            raise Unsupported("default or missing arguments")
        out = []
        for (prm, _), v in zip(params, values):
            t = self.p.type_of(unit, prm.type, self.p.scopes[unit]) if prm.type is not None else None
            if t is None:
                raise Unsupported("untyped parameter")
            if t.kind == "string":
                out.append(self.string(v))
                continue
            by_ref = prm.mode == "var" or prm.mode == "const" and t.size > 4 or t.kind in ("record", "array") and t.size > 4
            text, vt = self.expr(v, t)
            if not by_ref and t.kind == "int" and t.size == 4 and vt.kind == "int" and vt.size == 1 and not vt.signed:
                text = f"(uint16_t){self.paren(text)}"  # Delphi zero-extends; C would promote to a signed int
            if t.kind == "file":
                out.append(text)
                continue
            if by_ref:
                text = self.address(text)
            out.append(text)
        return out

    def method_call(self, fn: tuple, values: list) -> tuple[str, Type]:
        text, t = self.expr(fn[1], None) if fn[1] != ("name", "Self") else ("Self", self.method_class)
        if t.kind != "class":
            raise Unsupported(f"method of {t.kind}")
        key = fn[2].lower()
        if key not in t.methods:
            raise Unsupported(f"method {fn[2]}")
        header, owner = t.methods[key]
        if "virtual" in header.directives or "dynamic" in header.directives or "override" in header.directives:
            raise Unsupported("virtual method")
        cname = f"{owner}__{header.name}"
        owner_unit = next((u for u, sc in self.p.scopes.items() if owner.lower() in sc and sc[owner.lower()].kind == "type"), self.unit)
        if cname not in self.out.externs:
            params = self.c_params(header, owner_unit, t)
            self.out.externs[cname] = f"extern {self.result_ctype(header, owner_unit)} {cname}({params});"
        args = self.args(header, owner_unit, values)
        result = self.p.type_of(owner_unit, header.result, self.p.scopes[owner_unit]) if header.result is not None else Type("void", 0)
        return f"{cname}({', '.join(args + [text])})", result


def intrinsic_inc(tr: Translator, args: list, op: str = "+") -> tuple[str, Type]:
    target, t = tr.lvalue(args[0])
    if len(args) == 1:
        return f"{target}{op}{op}", Type("void", 0)
    amount, _ = tr.expr(args[1], t)
    return f"{target} {op}= {amount}", Type("void", 0)


def intrinsic_abs(tr: Translator, args: list) -> tuple[str, Type]:
    text, t = tr.expr(args[0], INTEGER)
    if t.kind != "int" or t.size > 2:
        raise Unsupported("Abs of a LongInt")
    tr.out.externs["__abs__"] = "int CDECL __abs__(int);"
    return f"__abs__({text})", INTEGER


def intrinsic_ord(tr: Translator, args: list) -> tuple[str, Type]:
    text, t = tr.expr(args[0], None)
    return text, t


def pointer_slot(tr: Translator, e: object) -> str:
    text, t = tr.expr(e, None)
    if t.kind not in ("pointer", "class", "external"):
        raise Unsupported(f"heap call on {t.kind}")
    return text


def intrinsic_getmem(tr: Translator, args: list) -> tuple[str, Type]:
    tr.out.externs["GetMem"] = "extern void *GetMem(uint16_t Size);"
    slot = pointer_slot(tr, args[0])
    size, _ = tr.expr(args[1], WORD)
    return f"*(void **)&{slot} = GetMem({size})", Type("void", 0)


def intrinsic_freemem(tr: Translator, args: list) -> tuple[str, Type]:
    tr.out.externs["FreeMem"] = "extern void FreeMem(TObject P, uint16_t Size);"
    slot = pointer_slot(tr, args[0])
    size, _ = tr.expr(args[1], WORD)
    return f"FreeMem(*(TObject *)&{slot}, {size})", Type("void", 0)


def intrinsic_random(tr: Translator, args: list) -> tuple[str, Type]:
    if len(args) != 1:
        raise Unsupported("Random without a range")
    tr.out.externs["Random"] = "extern uint16_t Random(uint16_t Range);"
    return f"Random({tr.expr(args[0], WORD)[0]})", WORD


def intrinsic_sizeof(tr: Translator, args: list) -> tuple[str, Type]:
    size = tr.p.fold(tr.unit, ("call", ("name", "SizeOf"), args), tr.scope)
    if not isinstance(size, int):
        raise Unsupported("SizeOf an expression")
    return hex(size), WORD


def intrinsic_length(tr: Translator, args: list) -> tuple[str, Type]:
    return f"{tr.string(args[0])}[0]", Type("int", 1)


def block_io(name: str):
    def translate(tr: Translator, args: list) -> tuple[str, Type]:
        tr.out.externs[name] = f"/* REF ARGS */ extern void {name}(void *F, void *Buf, uint16_t Count, uint16_t *Result);"
        file, ft = tr.expr(args[0], None)
        buffer, bt = tr.expr(args[1], None)
        count, _ = tr.expr(args[2], WORD)
        if ft.kind != "file":
            raise Unsupported(f"{name} arguments")
        result = f"&{tr.expr(args[3], None)[0]}" if len(args) > 3 else "0"
        if bt.kind not in ("string", "array", "file") and not (args[1][0] == "deref" and bt.kind == "pointer"):
            buffer = tr.address(buffer)
        return f"{name}({file}, {buffer}, {count}, {result})", Type("void", 0)
    return translate


INTRINSICS = {
    "length": intrinsic_length,
    "blockread": block_io("BlockRead"),
    "blockwrite": block_io("BlockWrite"),
    "getmem": intrinsic_getmem,
    "freemem": intrinsic_freemem,
    "random": intrinsic_random,
    "sizeof": intrinsic_sizeof,
    "inc": intrinsic_inc,
    "dec": lambda tr, a: intrinsic_inc(tr, a, "-"),
    "ord": intrinsic_ord,
    "abs": intrinsic_abs,
}
