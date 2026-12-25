"""`return X;`, spelled out for Borland as Delphi compiles a function's result.

Delphi keeps the result in a variable of the frame and loads it at the one exit:

    { if (A) return X; return Y; }   ->   { T Result; if (A) { Result = X; goto leave; } Result = Y; leave: return Result; }

An instruction of its own before each jump (see arms.py) keeps Borland from merging two that return the same value.

`return Result;`, `return L.Result;` and `return Self;` are that exit already.
"""
from __future__ import annotations

import re

from cbuild.loops import closing, masked

ROUTINE = re.compile(r"^((?:\w+[ *]+)+)(?:(?:NEAR|FAR|CDECL) )*(\w+)(?=\()", re.M)
RETURN = re.compile(r"\breturn\b(?=[\s(])")
KEPT = re.compile(r"(?:L\.)?Result|Self")


def spell_results(text: str) -> str:
    """text with every returned value in a `Result` first, on the same lines."""
    blank = masked(text)
    out, at = [], 0
    for m in ROUTINE.finditer(blank):
        if m.start() < at or m[1].split()[0] in ("return", "else", "typedef"):
            continue
        body = re.compile(r"\s*\{").match(blank, closing(blank, m.end()) + 1)
        if body is None:
            continue
        end = closing(blank, body.end() - 1)
        returns = [(r.start(), r.end(), blank.index(";", r.end())) for r in RETURN.finditer(blank, body.end(), end)]
        if not returns or all(KEPT.fullmatch(blank[a:b].strip()) for _, a, b in returns):
            continue
        kind = re.sub(r"\b(?:static|NEAR|FAR|CDECL)\b ?", "", m[1]).strip()
        out += [text[at:body.end()], f" {kind} Result;"]
        at, jumps = body.end(), 0
        for start, value, stop in returns:
            last = not blank[stop + 1:end].strip(" \n}")
            jumps += not last
            out += [text[at:start], "{ Result =", text[value:stop], "; }" if last else f"; _CX = 0x7800 + {len(out)}; goto leave; }}"]
            at = stop + 1
        out += [text[at:end], " leave:" if jumps else "", " return Result; }"]
        at = end + 1
    return "".join(out) + text[at:]
