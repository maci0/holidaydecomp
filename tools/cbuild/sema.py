"""Names and types of the parsed Pascal program: what each identifier in a routine body denotes.

Layouts follow Delphi 1 defaults ({$A+}: a field of 2 bytes or more starts on an even offset, a record's
size rounds up to even when it holds such a field). Names the tree does not declare (VCL, WinTypes) are
`External` types; their members come from the probe oracle (oracle.py) when a translation needs them.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path

from pascal import Header, Routine, Unit, parse


@dataclass(eq=False)
class Type:
    kind: str  # int, bool, char, enum, real, pointer, record, class, array, string, set, proc, external, untyped, file
    size: int
    signed: bool = False
    target: Type | None = None  # pointer target, array element
    fields: dict[str, tuple[int, Type]] = field(default_factory=dict)  # record / class fields, lowercased
    name: str = ""
    lo: int = 0  # array low bound, enum/subrange low
    hi: int = 0
    parent: Type | None = None  # class parent
    methods: dict[str, tuple[Header, str]] = field(default_factory=dict)  # lowercased -> (header, owning class)
    properties: dict[str, tuple] = field(default_factory=dict)
    is_object: bool = False  # `object` (static) rather than `class` (always a pointer)
    of_object: bool = False  # method pointer
    header: Header | None = None  # procedural type
    members: list = field(default_factory=list)  # unresolved class member decls

    def __repr__(self) -> str:
        return f"Type({self.kind}{':' + self.name if self.name else ''}, {self.size})"


def builtin(kind: str, size: int, signed: bool = False, name: str = "") -> Type:
    return Type(kind, size, signed, name=name)


INTEGER = builtin("int", 2, True, "Integer")
WORD = builtin("int", 2, False, "Word")
BYTE = builtin("int", 1, False, "Byte")
SHORTINT = builtin("int", 1, True, "ShortInt")
LONGINT = builtin("int", 4, True, "LongInt")
BOOLEAN = builtin("bool", 1, name="Boolean")
CHAR = builtin("char", 1, name="Char")
POINTER = Type("pointer", 4, name="Pointer")
STRING = Type("string", 256, hi=255, name="string")
UNTYPED = Type("untyped", 0)
BUILTINS = {
    "integer": INTEGER, "word": WORD, "byte": BYTE, "shortint": SHORTINT, "longint": LONGINT,
    "cardinal": WORD, "smallint": INTEGER, "boolean": BOOLEAN, "bytebool": BOOLEAN, "wordbool": builtin("bool", 2, name="WordBool"),
    "longbool": builtin("bool", 4, name="LongBool"), "char": CHAR, "pointer": POINTER,
    "pchar": Type("pointer", 4, target=CHAR, name="PChar"), "string": STRING,
    "real": builtin("real", 6, name="Real"), "single": builtin("real", 4, name="Single"),
    "double": builtin("real", 8, name="Double"), "extended": builtin("real", 10, name="Extended"),
    "comp": builtin("real", 8, name="Comp"), "text": Type("file", 256, name="Text"),
    # WinTypes handles and VCL scalars the tree uses without declaring
    "thandle": WORD, "hwnd": WORD, "hdc": WORD, "hbitmap": WORD, "hpalette": WORD, "hbrush": WORD,
    "hpen": WORD, "hfont": WORD, "hrgn": WORD, "hmenu": WORD, "hicon": WORD, "hcursor": WORD,
    "hinstance": WORD, "hglobal": WORD, "hmetafile": WORD, "bool": WORD, "uint": WORD,
    "tcolor": builtin("int", 4, True, "TColor"), "tmodalresult": WORD,
    "tshiftstate": Type("set", 1, name="TShiftState"), "tcloseaction": Type("enum", 1, name="TCloseAction"),
    "tmousebutton": Type("enum", 1, name="TMouseButton"),
    "tpoint": Type("record", 4, name="TPoint", fields={"x": (0, INTEGER), "y": (2, INTEGER)}),
    "trect": Type("record", 8, name="TRect", fields={"left": (0, INTEGER), "top": (2, INTEGER),
                                                  "right": (4, INTEGER), "bottom": (6, INTEGER)}),
}
EXTERNAL_CLASS_SIZE = 4  # a class variable is a far pointer


def align(offset: int, t: Type) -> int:
    return offset + (offset & 1) if t.size >= 2 or t.kind in ("record", "array") and t.size >= 2 else offset


@dataclass
class Symbol:
    kind: str  # const, type, var, routine, param, local, field, unit
    name: str
    unit: str
    type: Type | None = None
    value: object = None  # const expression, routine (Routine or Header)
    mode: str = ""  # param mode
    absolute: object = None


class Program:
    """Every unit of src/main parsed for one edition, with global symbols per unit."""

    def __init__(self, directory: Path, defines: frozenset[str] = frozenset(), oracle=None) -> None:
        """oracle: an oracle.Oracle answering the instance size of external (VCL) parent classes."""
        self.oracle = oracle
        self.units: dict[str, Unit] = {}
        self.pending: list = []  # (pointer type, unit, target node, scope): resolved after a section
        self.classes: list = []  # (class type, unit, scope): laid out after all units are declared
        self.laid: set[int] = set()  # ids of the classes laid out; self.classes keeps them alive
        self.laid_classes = 0  # leading entries of self.classes laid out
        # Only the units HOLIDAY.DPR reaches under these defines: src/main also holds units of other builds
        # (the LAN units of MULTIPLAYER) written in later Delphi syntax.
        files = {path.stem.lower(): path for path in directory.glob("*.PAS")}
        dpr = directory / "HOLIDAY.DPR"
        if dpr.is_file():
            todo = [u.lower() for u in parse(dpr.read_bytes().decode("latin-1"), defines, directory).uses]
        else:  # a test directory: every unit
            todo = list(files)
        while todo:
            name = todo.pop()
            if name in self.units or name not in files:
                continue
            unit = parse(files[name].read_bytes().decode("latin-1"), defines, directory)
            self.units[name] = unit
            todo += [u.lower() for u in unit.uses]
        self.units = dict(sorted(self.units.items()))
        self.scopes: dict[str, dict[str, Symbol]] = {}  # unit -> its interface and implementation names
        self.public: dict[str, dict[str, Symbol]] = {}  # unit -> its interface names
        self.types_done: dict[int, Type] = {}
        self.externals: dict[str, Type] = {}
        for name, unit in self.units.items():
            self.public[name], self.scopes[name] = {}, {}
        for name in self.uses_order():
            self.declare(name, self.units[name].interface, self.public[name], self.scopes[name])
        for name, unit in self.units.items():
            self.declare(name, unit.implementation, None, self.scopes[name])
        if oracle is not None:
            oracle.ask([("instance", t.parent.name) for t, _, _ in self.classes
                        if t.parent is not None and t.parent.kind == "external"])
        self.resolve_pending()

    def uses_order(self) -> list[str]:
        """Units with each after the units its interface uses (interface uses cannot be circular)."""
        order: list[str] = []
        def visit(name: str) -> None:
            if name in order or name not in self.units:
                return
            order.append(name)  # placeholder against cycles through implementation uses
            order.remove(name)
            for used in self.units[name].interface_uses:
                visit(used.lower())
            if name not in order:
                order.append(name)
        for name in self.units:
            visit(name)
        return order

    # ---- declarations
    def declare(self, unit: str, decls: list, public: dict | None, scope: dict, local: bool = False) -> None:
        for d in decls:
            entries: list[Symbol] = []
            if isinstance(d, (Routine, Header)):
                header = d.header if isinstance(d, Routine) else d
                if "." in header.name:
                    continue  # a method body: reached through its class
                key = header.name.lower()
                if key in scope and isinstance(d, Routine):
                    scope[key].value = d  # the body of an interface or forward header
                    continue
                entries.append(Symbol("routine", header.name, unit, value=d))
            elif d[0] == "const":
                entries.append(Symbol("const" if d[2] is None else "var", d[1], unit,
                                      type=self.type_of(unit, d[2], scope) if d[2] is not None else None, value=d[3]))
            elif d[0] == "type":
                t = self.type_of(unit, d[2], scope, d[1])
                entries.append(Symbol("type", d[1], unit, type=t))
                if t.kind == "enum" and isinstance(d[2], tuple) and d[2][0] == "enum":
                    for i, member in enumerate(d[2][1]):
                        entries.append(Symbol("const", member, unit, type=t, value=("num", i)))
            elif d[0] == "var":
                t = self.type_of(unit, d[2], scope)
                for n in d[1]:
                    entries.append(Symbol("var", n, unit, type=t, absolute=d[3], value=d[4]))
            for s in entries:
                scope[s.name.lower()] = s
                if public is not None:
                    public[s.name.lower()] = s

    def type_of(self, unit: str, node: object, scope: dict, name: str = "") -> Type:
        try:
            return self.build_type(unit, node, scope, name)
        except ValueError as e:  # an external constant in a bound: unknown until the oracle reads it
            return Type("unknown", 0, name=name or str(e))

    def build_type(self, unit: str, node: object, scope: dict, name: str = "") -> Type:
        kind = node[0]
        if kind == "name":
            return self.named(unit, node[1], scope)
        if kind == "pointer":
            target = node[1]
            t = Type("pointer", 4, name=name)
            self.pending.append((t, unit, target, scope))  # targets may be declared later in the section
            return t
        if kind == "array":
            elem = self.type_of(unit, node[2], scope)
            t = elem
            for dim in reversed(node[1]):
                lo, hi = self.bounds(unit, dim, scope)
                t = Type("array", (hi - lo + 1) * t.size, target=t, lo=lo, hi=hi)
            t.name = name
            return t
        if kind == "record":
            t = Type("record", 0, name=name)
            t.size = self.layout(unit, node[1], scope, t.fields, 0, packed=node[2])
            return t
        if kind == "class":
            t = Type("class", 0 if node[3] == "object" else 4, name=name, is_object=node[3] == "object")
            t.parent = self.named(unit, node[1], scope) if node[1] else None
            t.members = node[2]
            self.classes.append((t, unit, scope))
            return t
        if kind == "forward_class":
            return Type("class", 4, name=name)
        if kind == "classref":
            return Type("classref", 4, name=name)
        if kind == "set":
            lo, hi = self.bounds(unit, node[1], scope)
            return Type("set", (hi // 8) - (lo // 8) + 1, name=name, lo=lo, hi=hi)
        if kind == "string":
            n = self.const_int(unit, node[1], scope)
            return Type("string", n + 1, hi=n, name=name)
        if kind == "enum":
            return Type("enum", 1 if len(node[1]) <= 256 else 2, name=name, hi=len(node[1]) - 1)
        if kind == "range":
            lo, hi = self.const_int(unit, node[1], scope), self.const_int(unit, node[2], scope)
            size = 1 if -128 <= lo and hi <= 255 else 2 if -32768 <= lo and hi <= 65535 else 4
            return Type("int", size, signed=lo < 0, name=name, lo=lo, hi=hi)
        if kind == "proc":
            return Type("proc", 8 if node[2] else 4, name=name, header=node[1], of_object=node[2])
        if kind == "file":
            return Type("file", 128, name=name)
        if kind == "open":
            return Type("array", 0, target=self.type_of(unit, node[1], scope), name=name)
        raise ValueError(f"type node {kind}")

    def resolve_pending(self) -> None:
        while self.pending:
            t, unit, target, scope = self.pending.pop()
            t.target = self.type_of(unit, target, scope)
        owners = {id(c): (u, s) for c, u, s in self.classes}
        def lay(t: Type, unit: str, scope: dict) -> None:
            if id(t) in self.laid:
                return
            self.laid.add(id(t))
            base = 0
            if t.parent is not None:
                if t.parent.kind == "class" and id(t.parent) in owners:
                    lay(t.parent, *owners[id(t.parent)])
                    base = t.parent.lo  # instance size kept in lo
                    t.fields.update(t.parent.fields)
                    t.methods.update(t.parent.methods)
                    t.properties.update(t.parent.properties)
                else:  # an external (VCL) parent: its instance size from the oracle, -1 when unknown
                    size = self.oracle.get(("instance", t.parent.name)) if self.oracle is not None else None
                    base = size if isinstance(size, int) else -1
            elif not t.is_object:
                base = 4  # TObject: the VMT pointer
            fields = [m for m in t.members if isinstance(m, tuple) and m[0] == "field"]
            if base >= 0:
                t.lo = self.layout(unit, [(m[1], m[2]) for m in fields], scope, t.fields, base)
            else:
                t.lo = -1
                t.fields.update({n.lower(): (None, self.type_of(unit, m[2], scope)) for m in fields for n in m[1]})
            owner = t.name
            for m in t.members:
                if isinstance(m, Header):
                    t.methods[m.name.lower()] = (m, owner)
                elif m[0] == "property":
                    t.properties[m[1].lower()] = (m[2], m[3], owner)
            if t.is_object:
                t.size = t.lo
        for t, unit, scope in self.classes[self.laid_classes:]:
            lay(t, unit, scope)
        self.laid_classes = len(self.classes)
        while self.pending:
            t, unit, target, scope = self.pending.pop()
            t.target = self.type_of(unit, target, scope)

    def layout(self, unit: str, field_list: list, scope: dict, out: dict, offset: int, packed: bool = False) -> int:
        """Lay field_list out from offset into out; the end offset. A packed record has no alignment."""
        place = (lambda o, t: o) if packed else align
        widest = 0
        for entry in field_list:
            if entry[0] == "variant":
                _, tag, tag_type, arms = entry
                if tag:
                    t = self.type_of(unit, tag_type, scope)
                    offset = place(offset, t)
                    out[tag.lower()] = (offset, t)
                    offset += t.size
                start, end = offset, offset
                for arm in arms:
                    end = max(end, self.layout(unit, arm, scope, out, start, packed))
                offset = end
                continue
            names, node = entry
            t = self.type_of(unit, node, scope)
            for n in names:
                offset = place(offset, t)
                out[n.lower()] = (offset, t)
                offset += t.size
                widest = max(widest, t.size)
        return offset + (offset & 1) if widest >= 2 and not packed else offset

    def bounds(self, unit: str, node: object, scope: dict) -> tuple[int, int]:
        if node[0] == "range":
            return self.const_int(unit, node[1], scope), self.const_int(unit, node[2], scope)
        t = self.type_of(unit, node, scope)
        if t.kind == "enum" or t.kind == "int" and t.hi:
            return t.lo, t.hi
        if t.kind in ("bool", "char") or t.kind == "int" and t.size == 1:
            return (0, 1) if t.kind == "bool" else (-128, 127) if t.signed else (0, 255)
        raise ValueError(f"no bounds for {node}")

    def named(self, unit: str, dotted: str, scope: dict) -> Type:
        key = dotted.lower().rpartition(".")[2]
        if "." in dotted and dotted.lower().partition(".")[0] in self.public:
            s = self.public[dotted.lower().partition(".")[0]].get(key)
        else:
            s = scope.get(key) or self.find_public(unit, key)
        if s is not None and s.kind == "type":
            return s.type
        if key in BUILTINS:
            return BUILTINS[key]
        if key not in self.externals:
            self.externals[key] = Type("external", EXTERNAL_CLASS_SIZE, name=dotted.rpartition(".")[2])
        return self.externals[key]

    def find_public(self, unit: str, key: str) -> Symbol | None:
        for name in reversed(self.units[unit].uses):
            s = self.public.get(name.lower(), {}).get(key)
            if s is not None:
                return s
        return None

    def const_int(self, unit: str, node: object, scope: dict) -> int:
        v = self.fold(unit, node, scope)
        if not isinstance(v, int):
            raise ValueError(f"not an integer constant: {node}")
        return v

    def fold(self, unit: str, node: object, scope: dict) -> object:
        """A constant expression's value (int or str), or None."""
        kind = node[0]
        if kind == "num":
            return node[1]
        if kind == "str":
            return ord(node[1]) if len(node[1]) == 1 else node[1]
        if kind == "field" and node[1][0] == "name" and node[1][1].lower() in self.public:
            s = self.public[node[1][1].lower()].get(node[2].lower())
            return self.fold(s.unit, s.value, self.scopes[s.unit]) if s is not None and s.kind == "const" else None
        if kind == "name":
            s = scope.get(node[1].lower()) or self.find_public(unit, node[1].lower())
            if s is not None and s.kind == "const":
                return self.fold(s.unit, s.value, self.scopes[s.unit])
            return {"true": 1, "false": 0, "maxint": 32767, "maxlongint": 2147483647}.get(node[1].lower())
        if kind == "un":
            v = self.fold(unit, node[2], scope)
            return None if v is None else -v if node[1] == "-" else ~v if isinstance(v, int) else None
        if kind == "bin":
            a, b = self.fold(unit, node[2], scope), self.fold(unit, node[3], scope)
            if not isinstance(a, int) or not isinstance(b, int):
                return None
            ops = {"+": a + b, "-": a - b, "*": a * b, "div": int(a / b) if b else None, "mod": a % b if b else None,
                   "and": a & b, "or": a | b, "xor": a ^ b, "shl": a << b, "shr": a >> b}
            return ops.get(node[1])
        if kind == "call" and node[1][0] == "name":
            fn = node[1][1].lower()
            if fn in ("ord", "chr", "byte", "word", "integer", "longint") and len(node[2]) == 1:
                return self.fold(unit, node[2][0], scope)
            if fn == "sizeof":
                arg = node[2][0]
                if arg[0] == "name":
                    return self.named(unit, arg[1], scope).size
        return None


def routine_scope(program: Program, unit: str, routine: Routine) -> dict[str, Symbol]:
    """The names visible inside routine: the unit scope plus params, locals and (for a method) Self."""
    scope = dict(program.scopes[unit])
    header = routine.header
    if "." in header.name:
        cls_name = header.name.rpartition(".")[0]
        cls = program.named(unit, cls_name, scope)
        scope["self"] = Symbol("param", "Self", unit, type=cls)
    for p in header.params:
        t = program.type_of(unit, p.type, scope) if p.type is not None else UNTYPED
        for n in p.names:
            scope[n.lower()] = Symbol("param", n, unit, type=t, mode=p.mode)
    if header.result is not None:
        scope["result"] = Symbol("local", "Result", unit, type=program.type_of(unit, header.result, scope))
    program.declare(unit, routine.decls, None, scope)
    program.resolve_pending()
    return scope
