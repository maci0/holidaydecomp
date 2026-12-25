"""Counted C loops, spelled out for Borland.

Pascal's `for I := A to E do S` stores A, tests it once unless A and E are constants, and leaves after the pass with
I = E, before the step. `for (I = A; I <= E; I++) { S }` in src/c means that loop. Borland would compile it as a `while`
that tests I at every pass, so c_build.py hands it the loop Delphi compiles:

    for (I = A;; I++) { S if (I == E) break; }                          A and E constants
    { I = A; if (I <= E) for (;; I++) { S if (I == E) break; } }        otherwise

`I--` with `>=` counts down; a test with more terms makes an ordinary loop. E is read at every pass, so src/c puts Pascal's once-evaluated end in a variable.
"""
from __future__ import annotations

import re

IGNORED = re.compile(r'/\*.*?\*/|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'', re.S)
FOR = re.compile(r"\bfor \(")
STEP = {"++": "<=", "--": ">="}


def masked(text: str) -> str:
    """text with comments, strings and character constants blanked, at the same offsets."""
    return IGNORED.sub(lambda m: re.sub(r"[^\n]", " ", m[0]), text)


def closing(text: str, start: int) -> int:
    """The offset of the bracket that closes the one at start."""
    pair = {"(": ")", "{": "}", "[": "]"}[text[start]]
    depth = 0
    for k in range(start, len(text)):
        depth += (text[k] == text[start]) - (text[k] == pair)
        if not depth:
            return k
    raise ValueError(f"unclosed {text[start]} in {text[start:start + 60]!r}")


def is_constant(expression: str) -> bool:
    """Numbers and constant macros, which src/c spells in capitals."""
    return not re.search(r"[a-z]", re.sub(r"\b0x|(?<=[0-9A-F])[uUlL]+\b", "", expression))


def counted(header: str) -> tuple[str, str, str, str] | None:
    """`I = A; I <= E; I++` -> (I, A, E, step), or None for any other loop."""
    parts = [" ".join(p.replace("\\\n", " ").split()) for p in header.split(";")]
    if len(parts) != 3 or parts[2][-2:] not in STEP:
        return None
    variable, step = parts[2][:-2], parts[2][-2:]
    start, test = f"{variable} = ", f"{variable} {STEP[step]} "
    if not parts[0].startswith(start) or not parts[1].startswith(test) or re.search(r"&&|\|\|", parts[1]):
        return None
    return variable, parts[0][len(start):], parts[1][len(test):], step


def spell_out(text: str) -> str:
    """text with every counted loop as Borland must see it, on the same lines."""
    blank = masked(text)
    for m in reversed(list(FOR.finditer(blank))):
        end = closing(blank, m.end() - 1)
        loop = counted(text[m.end():end])
        if loop is None:
            continue
        variable, first, last, step = loop
        body = re.compile(r"[\s\\]*\{").match(blank, end + 1)
        if body is None:
            raise ValueError(f"a counted loop needs braces: {text[m.start():end + 1]}")
        close = closing(blank, body.end() - 1)
        lines = "".join(re.findall(r"\\?\n", text[m.start():body.end()]))
        leave = f"if ({variable} == {last}) break; }}"
        if is_constant(first) and is_constant(last):
            head = f"for ({variable} = {first};; {variable}{step}) {{{lines}"
        else:
            head = f"{{ {variable} = {first}; if ({variable} {STEP[step]} {last}) for (;; {variable}{step}) {{{lines}"
            leave += " }"
        for old, new in ((slice(close, close + 1), leave), (slice(m.start(), body.end()), head)):
            text = text[:old.start] + new + text[old.stop:]
            blank = blank[:old.start] + masked(new) + blank[old.stop:]
    return text
