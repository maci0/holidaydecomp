"""Translate one parsed Pascal routine into the C dialect of src/c (see c_build.py and asmopt.py): fixed-width
types, far pascal routines and far pointers left implicit (`-ml -p`), `NEAR` for near routines and data.

The C follows Delphi 1's code shapes where Borland C++ would choose differently: `for` loops as Delphi's
guard, store and bottom test; `case` as a compare chain on AL/AX; a function result in a `Result` local.
Anything outside the supported subset raises Unsupported with the construct's name, so a caller can
count what blocks each routine.
"""

from __future__ import annotations

from dataclasses import dataclass, field

from pascal import Header, Routine
from sema import BOOLEAN, INTEGER, LONGINT, WORD, Program, Symbol, Type, routine_scope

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
                 choices: tuple[int, ...] = ()) -> None:
        """choices: the spelling picked at each decision point, in order (0 where absent); see choose."""
        self.p, self.unit, self.routine, self.out = program, unit, routine, out
        self.choices, self.points = choices, 0
        self.far_of = far_of  # Symbol of a routine -> True when far
        self.scope = routine_scope(program, unit, routine)
        self.locals = {n for n, s in self.scope.items() if n not in program.scopes[unit] or s is not program.scopes[unit][n]}
        self.labels = 0
        self.result_type: Type | None = None
        self.method_class: Type | None = None

    def choose(self, options: int) -> int:
        """A decision point with options equivalent C spellings: the caller's choice, 0 by default.
        self.points counts the points met, so a search can enumerate choice vectors."""
        k = self.points
        self.points += 1
        return min(self.choices[k], options - 1) if k < len(self.choices) else 0

    # ---- types
    def ctype(self, t: Type, name: str = "") -> str:
        """A C declarator for name of type t."""
        space = f" {name}" if name else ""
        if t.kind in ("int", "bool", "char", "enum"):
            return f"{scalar(t)}{space}"
        if t.kind == "set" and t.size in (1, 2):  # a small set is its bit mask
            return f"{'uint8_t' if t.size == 1 else 'uint16_t'}{space}"
        if t.kind == "pointer":
            if t.target is None or t.target.kind in ("untyped",) or t.name.lower() == "pointer":
                return f"void *{name}"
            if t.target.kind == "array" and t.target.size == 0:
                raise Unsupported("open array pointer")
            if t.target.kind == "array":  # a pointer to the first element (row): no >64K array type
                return self.ctype(t.target.target, f"*{name}" if t.target.target.kind != "array" else f"(*{name})")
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

    def declare_routine(self, s: Symbol, cname: str, header: Header, self_type: Type | None = None) -> None:
        if cname in self.out.externs:
            return
        params = self.c_params(header, s.unit, self_type)
        result = self.result_ctype(header, s.unit)
        self.out.externs[cname] = f"extern {result} {'' if self.far_of(s) else 'NEAR '}{cname}({params});"

    def result_ctype(self, header: Header, unit: str) -> str:
        if header.kind == "procedure" or header.result is None:
            return "void"
        t = self.p.type_of(unit, header.result, self.p.scopes[unit])
        if t.kind == "string":
            raise Unsupported("string function")
        return self.ctype(t)

    def c_params(self, header: Header, unit: str, self_type: Type | None) -> str:
        parts = []
        for prm in header.params:
            t = self.p.type_of(unit, prm.type, self.p.scopes[unit]) if prm.type is not None else None
            for n in prm.names:
                parts.append(self.param_decl(t, prm.mode, n))
        if self_type is not None:
            parts.append("void *Self")
        return ", ".join(parts) or "void"

    def param_decl(self, t: Type | None, mode: str, name: str) -> str:
        if t is None:
            return f"void *{name}"
        if mode == "var" or mode == "const" and t.size > 4 or t.kind in ("record", "array", "string") and t.size > 4:
            if t.kind == "string":
                raise Unsupported("string parameter")
            return self.ctype(t, f"*{name}")
        if t.kind in ("record", "array"):
            raise Unsupported("small record value parameter")
        if t.kind == "real":
            raise Unsupported("real")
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
        if h.result is not None:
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
        text = f"{result} {'' if far else 'NEAR '}{name}({params})\n{{ " + " ".join(decls)
        text += ("\n  " if decls else "") + "\n  ".join(body) + " }"
        return text

    # ---- statements
    def stmts(self, stmts: list) -> list[str]:
        out = []
        for s in stmts:
            out.extend(self.stmt(s))
        return out

    def block(self, s: object) -> str:
        lines = self.stmt(s)
        return lines[0] if len(lines) == 1 else "{ " + " ".join(lines) + " }"

    def stmt(self, s: object) -> list[str]:
        kind = s[0]
        if kind == "block":
            inner = self.stmts(s[1])
            return ["{ " + " ".join(inner) + " }"] if inner else [";"]
        if kind == "assign":
            target, ttype = self.lvalue(s[1])
            value, vtype = self.expr(s[2], ttype)
            return [f"{target} = {self.convert(value, vtype, ttype)};"]
        if kind == "expr":
            if s[1][0] == "name" and s[1][1].lower() == "exit":
                return ["return Result;" if self.result_type is not None else "return;"]
            return [self.call_stmt(s[1])]
        if kind == "if":
            cond = self.cond(s[1])
            if self.choose(2) == 1:  # Delphi's layout spelled out: inverted test, then-arm, jump over else-arm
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
            return [f"while ({self.cond(s[1])}) {self.block(s[2])}"]
        if kind == "repeat":
            return [f"do {{ {' '.join(self.stmts(s[1]))} }} while (!({self.cond(s[2])}));"]
        if kind == "for":
            return self.for_(s)
        if kind == "case":
            return self.case(s)
        raise Unsupported(f"statement {kind}")

    def for_(self, s: tuple) -> list[str]:
        _, var, a, direction, b, body = s
        v, vt = self.lvalue(var)
        start, st = self.expr(a, vt)
        bound = self.p.fold(self.unit, b, self.scope)
        if not isinstance(bound, int) or not isinstance(self.p.fold(self.unit, a, self.scope), int):
            raise Unsupported("for with a computed bound")
        self.labels += 1
        n = self.labels
        step = "++" if direction == "to" else "--"
        first = self.p.fold(self.unit, a, self.scope)
        if (bound < first) if direction == "to" else (bound > first):
            return []
        init = f"_AX = {start}; {v} = _AX;" if vt.size == 2 else f"{v} = {start};"
        return [f"{init} goto body{n};", f"next{n}: {v}{step};",
                f"body{n}: {self.block(body)}", f"if ({v} != {bound}) goto next{n};"]

    def case(self, s: tuple) -> list[str]:
        """Three spellings: a C switch, an else-if chain on the selector, or one through AL/AX (Delphi loads
        the selector once)."""
        _, e, arms, other = s
        selector, st = self.expr(e, None)
        if st.size not in (1, 2):
            raise Unsupported("case on a LongInt")
        spelling = self.choose(3)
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
            text += f"{'else ' if k else ''}if ({' || '.join(tests)}) {self.block(arm)} "
        if other is not None:
            text += f"else {self.block(other)}"
        return out + [text.strip()]

    def call_stmt(self, e: object) -> str:
        text, t = self.expr(e, None, statement=True)
        if not text.endswith((")", "++", "--")) and " += " not in text and " -= " not in text:
            raise Unsupported("expression statement")
        return text + ";"

    # ---- expressions
    def lvalue(self, e: object) -> tuple[str, Type]:
        if e[0] == "name" and e[1].lower() == self.routine.header.name.rpartition(".")[2].lower() and self.result_type is not None:
            return "Result", self.result_type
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
        if s is None:
            s = self.p.find_public(self.unit, key)
        if s is None and self.method_class is not None:
            if key in self.method_class.fields or key in self.method_class.methods:
                return Symbol("member", name, self.unit)
        if s is None:
            raise Unsupported(f"unknown name {name}")
        return s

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
            raise Unsupported("string literal")
        if kind == "nil":
            return "0", Type("pointer", 4)
        if kind == "name":
            return self.name_expr(e[1], statement)
        if kind == "un":
            text, t = self.expr(e[2], want)
            if e[1] == "-":
                return f"-{self.paren(text)}", t
            if t.kind == "bool":
                return f"!{self.paren(text)}", t
            return f"~{self.paren(text)}", t
        if kind == "bin":
            return self.binary(e)
        if kind == "call":
            return self.call(e, statement)
        if kind == "deref":
            text, t = self.expr(e[1], None)
            if t.kind != "pointer" or t.target is None:
                raise Unsupported("dereference of an untyped pointer")
            if t.target.kind == "array":
                return text, t  # P^[i]: P points at the first element (see ctype)
            return f"(*{text})", t.target
        if kind == "index":
            text, t = self.expr(e[1], None)
            if t.kind == "pointer" and t.target is not None and t.target.kind == "array":
                t = t.target  # declared as a pointer to its first element, indexed directly
            indexes = []
            for idx in e[2]:
                if t.kind != "array":
                    raise Unsupported(f"index into {t.kind}")
                i, _ = self.expr(idx, INTEGER)
                if t.lo:
                    i = f"{self.paren(i)} - {t.lo}"
                indexes.append(i)
                text, t = f"{text}[{i}]", t.target
            if len(indexes) == 2 and not lvalue and self.choose(2) == 1:  # Delphi loads the last index into DX first
                head = text[:-len(f"[{indexes[0]}][{indexes[1]}]")]
                text = f"(_DX = {indexes[1]}, {head}[{indexes[0]}][_DX])"
            return text, t
        if kind == "field":
            return self.field(e)
        if kind == "addr":
            text, t = self.expr(e[1], None)
            return f"&{text}", Type("pointer", 4, target=t)
        raise Unsupported(f"expression {kind}")

    def paren(self, text: str) -> str:
        return text if text.replace("_", "").isalnum() or text.startswith("(") and text.endswith(")") else f"({text})"

    def binary(self, e: tuple) -> tuple[str, Type]:
        op = e[1]
        if op in ("in", "is", "as", "/"):
            raise Unsupported(f"operator {op}")
        lt_text, lt = self.expr(e[2], None)
        rt_text, rt = self.expr(e[3], lt)
        if lt.kind in ("string", "set", "real") or rt.kind in ("string", "set", "real"):
            raise Unsupported(f"{lt.kind} operands")
        boolean = lt.kind == "bool" and op in ("and", "or", "xor")
        cop = {"=": "==", "<>": "!=", "<": "<", ">": ">", "<=": "<=", ">=": ">=", "+": "+", "-": "-", "*": "*",
               "div": "/", "mod": "%", "shl": "<<", "shr": ">>",
               "and": "&&" if boolean else "&", "or": "||" if boolean else "|", "xor": "^" if not boolean else "!="}[op]
        if op in ("=", "<>", "<", ">", "<=", ">="):
            if lt.kind == "int" and rt.kind == "int" and lt.signed != rt.signed and lt.size == rt.size == 2:
                raise Unsupported("mixed sign comparison")
            t = BOOLEAN
        elif boolean:
            t = BOOLEAN
        else:
            if lt.kind == "int" and rt.kind == "int" and lt.size == rt.size == 2 and lt.signed != rt.signed \
                    and op in ("+", "-", "*", "div", "mod"):
                raise Unsupported("Integer and Word arithmetic widens to LongInt")
            t = lt if lt.size >= rt.size else rt
            if t.kind == "int" and t.size == 4 and op in LONG_HELPERS:
                return self.long_helper(op, e[2], e[3]), t
        return f"{self.paren(lt_text)} {cop} {self.paren(rt_text)}", t

    def long_helper(self, op: str, left: object, right: object) -> str:
        """LongInt `*`, `div`, `mod` as Delphi compiles them: a System helper taking DX:AX and BX:CX."""
        helper = LONG_HELPERS[op]
        self.out.externs.setdefault(helper, f"extern int32_t {helper}(void);  /* System: DX:AX op BX:CX */")
        steps = []
        if self.long_nested(left):
            steps.append(self.expr(left, LONGINT)[0])  # leaves its result in DX:AX
        else:
            steps += self.long_halves(left, "_AX", "_DX")
        if self.long_nested(right):
            raise Unsupported("LongInt helper with a computed right operand")
        steps += self.long_halves(right, "_CX", "_BX")
        return f"({', '.join(steps + [helper + '()'])})"

    def long_nested(self, e: object) -> bool:
        return e[0] == "bin" and e[1] in LONG_HELPERS

    def long_halves(self, e: object, low: str, high: str) -> list[str]:
        v = self.p.fold(self.unit, e, self.scope)
        if isinstance(v, int):
            return [f"{low} = {v & 0xFFFF:#x}", f"{high} = {(v >> 16) & 0xFFFF:#x}"]
        text, t = self.expr(e, LONGINT)
        if not (t.kind == "int" and t.size == 4) or e[0] not in ("name", "index", "field", "deref"):
            raise Unsupported("LongInt helper operand that is not a LongInt variable")
        return [f"{low} = LOW_WORD({text})", f"{high} = HIGH_WORD({text})"]

    def name_expr(self, name: str, statement: bool) -> tuple[str, Type]:
        low = name.lower()
        if low in ("true", "false"):
            return ("1" if low == "true" else "0"), BOOLEAN
        s = self.lookup(name)
        if s.kind == "member":
            return self.member(("name", "Self"), name)
        if s.kind == "const":
            v = self.p.fold(s.unit, s.value, self.p.scopes[s.unit])
            if not isinstance(v, int):
                raise Unsupported("non-integer constant")
            return (str(v) if -10 < v < 10 else hex(v) if v >= 0 else str(v)), (s.type if s.type is not None else INTEGER)
        if s.kind == "routine":
            return self.call(("call", ("name", name), []), statement)
        if s.kind in ("param", "local") or name.lower() in self.locals and s.kind == "var":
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
                return self.method_call(fn, e[2])
            if fn[0] != "name":
                raise Unsupported("call through an expression")
            low = fn[1].lower()
            if low in INTRINSICS:
                return INTRINSICS[low](self, e[2])
            s = self.lookup(fn[1])
            if s.kind == "type":
                if len(e[2]) != 1:
                    raise Unsupported("bad typecast")
                text, t = self.expr(e[2][0], s.type)
                if s.type.kind in ("int", "bool", "char", "enum") and t.kind in ("int", "bool", "char", "enum"):
                    return (f"({scalar(s.type)})({text})" if t.size != s.type.size or t.signed != s.type.signed else text), s.type
                if s.type.kind in ("class", "external", "pointer") and t.kind in ("class", "external", "pointer"):
                    if s.type.kind == "pointer" and s.type is not t:
                        return f"(({self.ctype(s.type)}){text})", s.type
                    return text, s.type
                raise Unsupported("typecast")
            if s.kind == "member":
                return self.method_call(("field", ("name", "Self"), fn[1]), e[2])
            symbol = s
        if symbol.kind != "routine":
            raise Unsupported(f"call of {symbol.kind}")
        routine = symbol.value
        header = routine.header if isinstance(routine, Routine) else routine
        cname = self.cname(symbol)
        self.declare_routine(symbol, cname, header)
        args = self.args(header, symbol.unit, e[2])
        result = self.p.type_of(symbol.unit, header.result, self.p.scopes[symbol.unit]) if header.result is not None else None
        return f"{cname}({', '.join(args)})", result or Type("void", 0)

    def args(self, header: Header, unit: str, values: list) -> list[str]:
        params = [(p, n) for p in header.params for n in p.names]
        if len(params) != len(values):
            raise Unsupported("default or missing arguments")
        out = []
        for (prm, _), v in zip(params, values):
            t = self.p.type_of(unit, prm.type, self.p.scopes[unit]) if prm.type is not None else None
            if t is None:
                raise Unsupported("untyped parameter")
            by_ref = prm.mode == "var" or prm.mode == "const" and t.size > 4 or t.kind in ("record", "array") and t.size > 4
            text, vt = self.expr(v, t)
            if by_ref:
                text = f"&{text}" if not text.startswith("(*") else text[2:-1]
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


LONG_HELPERS = {"*": "SysLongMul", "div": "SysLongDiv", "mod": "SysLongMod"}  # System's register-based helpers


def intrinsic_inc(tr: Translator, args: list, op: str = "+") -> tuple[str, Type]:
    target, t = tr.lvalue(args[0])
    if len(args) == 1:
        return f"{target}{op}{op}", Type("void", 0)
    amount, _ = tr.expr(args[1], t)
    return f"{target} {op}= {amount}", Type("void", 0)


def intrinsic_ord(tr: Translator, args: list) -> tuple[str, Type]:
    text, t = tr.expr(args[0], None)
    return text, t


INTRINSICS = {
    "inc": intrinsic_inc,
    "dec": lambda tr, a: intrinsic_inc(tr, a, "-"),
    "ord": intrinsic_ord,
}
