"""Object parameters, for Borland as Delphi passes them.

A TObject is a pointer in the C source and 32 bits to Borland, which then pushes a pointer variable from its place as
Delphi does:

    TControl__Refresh(Form->Image)   ->   TControl__Refresh(*(TObject *)&Form->Image)
"""
from __future__ import annotations

import re

from cbuild.cases import Types, joined, outer
from cbuild.loops import closing, masked
from cbuild.stores import is_constant

ROUTINE = re.compile(r"^[ \t]*(?:extern |static )?\w[\w *]*?\b(\w+)\(([^()]*)\)\s*[;{]", re.M)
METHOD = re.compile(r"^[ \t]*typedef \w+ \*?\((?:\w+ )*\*(\w+)\)\(([^()]*)\);", re.M)


def places(parameters: str) -> dict[int, bool]:
    """Which parameters are objects (True) and which are other pointers."""
    return {i: x.split()[0] == "TObject" for i, x in enumerate(parameters.split(",")) if re.match(r"\s*(?:TObject |(?:const )?\w+ \*)\w+\s*$", x)}


def spell_objects(text: str) -> str:
    """text with each variable passed as a TObject read as one."""
    blank, types = masked(text), Types(text)
    taken = {m[1]: found for pattern in (ROUTINE, METHOD) for m in pattern.finditer(types.code) if (found := places(m[2]))}
    methods = {name: m[1] for _, name, _, (body, _) in types.macros if (m := re.match(r"VMT_METHOD\((\w+)", body))}
    edits: list[tuple[int, str]] = []
    for m in re.finditer(r"\bVMT_METHOD\((\w+)|\b(\w+)(?= ?\()", blank):
        method = m[1] or methods.get(m[2])
        if not (short := taken.get(method or m[2])):
            continue
        k = m.end()
        if method:
            k = closing(blank, blank.index("(", m.start())) + 1
            k += len(blank[k:]) - len(blank[k:].lstrip(" \n\\"))
        if blank[k] != "(":
            continue
        end, at = closing(blank, k), k + 1
        for i, x in enumerate(outer(blank[at:end]).split(",")):
            argument = text[at:at + len(x)]
            if i in short and passed(argument, at, types, short[i]):
                pointer = "TObject" if short[i] else "void *"
                edits.append((at + len(argument) - len(argument.lstrip(" \n\\")), f"*({pointer} NEAR *)&" if near(argument, at, types) else f"*({pointer} *)&"))
            at += len(x) + 1
    for at, new in sorted(edits, reverse=True):
        text = text[:at] + new + text[at:]
    return text


def near(argument: str, at: int, types: Types) -> bool:
    """Whether an argument is a variable of the data segment."""
    return types.expanded(joined(argument), at).strip("() ") in types.globals


def passed(argument: str, at: int, types: Types, whole: bool) -> bool:
    """Whether an argument is a variable of another type than its parameter: an object for a pointer, or the reverse."""
    name = types.expanded(joined(argument), at).strip()
    if not re.match(r"[A-Za-z_(*]", name) or re.match(r"(?:const )?\w+ [\w*]", name) or re.match(r"\(\w[\w ]*\**\)\s*[\w&*(]", name) \
            or re.search(r" \S+ ", outer(name)) or is_constant(name, types.values) or re.search(r"\w\(", outer(name)):
        return False
    return (types.of(name, at) == "TObject") != whole
