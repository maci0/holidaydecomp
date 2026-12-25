"""Local variables, laid out for Borland as Delphi lays them out.

Delphi gives a routine's variables their places from BP down in the order of their declarations, each larger than a byte at
an even offset. Borland orders them its own way, so c_build.py puts them in one struct, whose first field is the lowest:

    int A; uint8_t B; TPoint C;  ... A = B;     ->     struct { TPoint C; uint8_t Pad1; uint8_t B; int A; } L;  ... L.A = L.B;
"""
from __future__ import annotations

import re

from cbuild.loops import closing, masked
from cbuild.results import ROUTINE

DIRECTIVE = re.compile(r"^[ \t]*#(?:.*\\\n)*.*", re.M)
MACRO = re.compile(r"[ \t]*#define (\w+)(?:\(([^)]*)\))?")
WORD = re.compile(r"(?<![\w.])(?<!->)[A-Za-z_]\w*")
DECLARATION = re.compile(r"(?:const )?(?:struct|union|[A-Za-z_]\w*)\b[\s*]*(?=[A-Za-z_{])")
DECLARATOR = re.compile(r"(\**)\s*(\w+)((?:\[[^\]]*\])*)$")
TYPE = re.compile(r"(?:const )?(?:struct )?(?:long double|\w+)")
INITIALIZED = re.compile(r"\s*(?:const )?\w+ \*?\w+ = ")
BYTES = frozenset({"uint8_t", "int8_t", "char"})  # the types of an odd size
RECORD = re.compile(r"\btypedef struct(?: \w+)? \{([^{}]*)\} (\w+);")
STATEMENTS = ("return", "goto", "else", "do", "case", "default", "break", "continue")


def fields(blank: str, k: int, end: int, odd_types: frozenset[str] = BYTES) -> tuple[list[tuple[str, list[tuple[str, str, bool]]]], int]:
    """The declarations from k on, each as its type and its variables (declarator, name, whether it takes an odd number of
    bytes), and where they end."""
    out: list[tuple[str, list[tuple[str, str, bool]]]] = []
    while True:
        start = k + len(blank[k:end]) - len(blank[k:end].lstrip())
        if not (m := DECLARATION.match(blank, start, end)) or m[0].split()[0] in STATEMENTS:
            return out, k
        depth, stop = 0, start
        while stop < end and (depth or blank[stop] != ";"):
            depth += (blank[stop] in "{[(") - (blank[stop] in "}])")
            stop += 1
        text = " ".join(blank[start:stop].split())
        if re.search(r"[=(]", re.sub(r"\{.*\}|\[[^\]]*\]", "", text)):
            return out, k
        head = text[:text.rindex("}") + 1] if "}" in text else "".join(TYPE.findall(text)[:1])
        items = []
        for item in text[len(head):].split(","):
            if (d := DECLARATOR.match(item.strip())) is None:
                return out, k
            size = int(head in odd_types and not d[1])
            for n in re.findall(r"\[([^\]]*)\]", d[3]):
                size *= int(n, 0) if re.fullmatch(r"\d+|0x[0-9A-Fa-f]+", n) else 2
            items.append((d[0], d[2], size % 2 == 1))
        out.append((head, items))
        k = stop + 1


def odd_records(blank: str) -> frozenset[str]:
    """The names of the file's struct types that take an odd number of bytes."""
    odd: set[str] = set()
    for m in RECORD.finditer(blank):
        items = [i for _, group in fields(m[1], 0, len(m[1]), BYTES | odd)[0] for i in group]
        if sum(single for _, _, single in items) % 2:
            odd.add(m[2])
    return frozenset(odd)


def frame(declarations: list[tuple[str, list[tuple[str, str, bool]]]]) -> str:
    """The struct that holds the variables, the first one highest, with the bytes Delphi skips."""
    out: list[str] = []
    odd = False
    for head, items in declarations:
        group: list[str] = []
        for declarator, _, single in items:
            if odd ^ single if "[" in declarator or head not in BYTES and single else odd and not single:
                if group:
                    out.append(f"{head} {', '.join(reversed(group))};")
                out.append(f"uint8_t Pad{len(out)};")
                group, odd = [], not odd
            group.append(declarator)
            odd ^= single
        out.append(f"{head} {', '.join(reversed(group))};")
    if odd:
        out.append(f"uint8_t Pad{len(out)};")
    return f"struct {{ {' '.join(reversed(out))} }} L;"


def inner_variables(code: str, k: int, end: int) -> bool:
    """Whether a block inside a routine declares variables."""
    return any(fields(code, m.end(), end)[0] or INITIALIZED.match(code, m.end()) for m in re.compile(r"\{").finditer(code, k, end))


def spell_locals(text: str) -> str:
    """text with every routine's variables in a struct. A macro that names some of them gets a variant for the routine."""
    blank = masked(text)
    code = DIRECTIVE.sub(lambda m: re.sub(r"[^\n]", " ", m[0]), blank)
    macros: dict[str, list[re.Match[str]]] = {}
    bodies: dict[str, list[tuple[int, int, set[str]]]] = {}  # where each definition's text starts and ends, its parameters
    for m in DIRECTIVE.finditer(blank):
        if d := MACRO.match(blank, m.start(), m.end()):
            macros.setdefault(d[1], []).append(d)
            bodies.setdefault(d[1], []).append((d.end(), m.end(), {p.strip() for p in (d[2] or "").split(",")}))
    words = {name: {w[0] for a, z, own in found for w in WORD.finditer(blank, a, z) if w[0] not in own and w[0] != name}
             for name, found in bodies.items()}
    edits: dict[int, tuple[int, str]] = {}
    variants: dict[tuple[str, frozenset[str]], str] = {}
    plain: set[str] = set()  # macros used as they are

    def names_in(macro: str, names: set[str], path: tuple[str, ...] = ()) -> frozenset[str]:
        """Which of names the macro uses, itself or through other macros."""
        inner = [names_in(w, names, (*path, macro)) for w in words[macro] if w in macros and w not in path]
        return frozenset(words[macro] & names).union(*inner)

    def spelled(word: str, names: set[str]) -> str:
        if word in names:
            return f"L.{word}"
        if word in macros and (used := names_in(word, names)):
            return variants.setdefault((word, used), f"L{len(variants) + 1}_{word}")
        if word in macros and word not in plain:
            plain.add(word)
            for inner in words[word]:
                spelled(inner, set())
        return word

    odd_types = BYTES | odd_records(code)
    at = 0
    for m in ROUTINE.finditer(code):
        body = re.compile(r"\s*\{").match(code, closing(code, m.end()) + 1)
        if body is None:
            continue
        end = closing(code, body.end() - 1)
        variables, stop = fields(code, body.end(), end, odd_types)
        names = {name for _, items in variables for _, name, _ in items}
        if not variables or re.search(r"\bL;", code[body.end():end]) or inner_variables(code, stop, end):
            continue
        for w in WORD.finditer(code, at, body.end()):
            spelled(w[0], set())
        at = end
        edits[body.end()] = stop, f" {frame(variables)}" + "\n" * blank.count("\n", body.end(), stop)
        for w in WORD.finditer(code, stop, end):
            if (new := spelled(w[0], names)) != w[0]:
                edits[w.start()] = w.end(), new
    for w in WORD.finditer(code, at):
        spelled(w[0], set())
    added: dict[int, str] = {}
    done: set[str] = set()
    while todo := [v for v in variants.items() if v[1] not in done]:
        for (macro, used), variant in todo:
            done.add(variant)
            for d, (a, z, own) in zip(macros[macro], bodies[macro], strict=True):
                new, at = "", a
                for w in WORD.finditer(blank, a, z):
                    if w[0] not in own:
                        new, at = f"{new}{text[at:w.start()]}{spelled(w[0], set(used))}", w.end()
                new += text[at:z]
                parameters = f"({d[2]})" if d[2] is not None else ""
                added[z] = added.get(z, "") + f"\n#undef {variant}\n#define {variant}{parameters}{new}"
    for z, new in added.items():
        edits[z] = z, new
    for macro in {macro for macro, _ in variants} - plain:
        for d, (_, z, _) in zip(macros[macro], bodies[macro], strict=True):
            edits[d.start()] = z, added[z]
            edits.pop(z, None)
    out, at = [], 0
    for start in sorted(edits):
        stop, new = edits[start]
        out += [text[at:start], new]
        at = stop
    return "".join(out) + text[at:]
