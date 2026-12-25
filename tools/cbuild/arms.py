"""Arms that end alike, kept apart for Borland.

Delphi compiles every arm of an `if` or a `case` to its own end. Borland merges the tails of two that end alike, unless
each ends with an instruction of its own. c_build.py gives them one, which asmopt.py (`arm_ends`) drops:

    if (A) { S; } else ...       ->   if (A) { S; _CX = 0x7000 + n; } else ...
    case K: S; break;            ->   case K: S; _CX = 0x7000 + n; break;
    if (A) return;               ->   if (A) { _CX = 0x7000 + n; return; }        a jump over a jump, as in Delphi
    if (A) { S; return; }        ->   if (A) { S; _CX = 0x7C00 + n; return; }     a jump to the exit, not to another jump
"""
from __future__ import annotations

import re

from cbuild.loops import closing, masked

SPACE = " \n\\"
IF = re.compile(r"\bif \(")
SWITCH = re.compile(r"\bswitch \(")
HEAD = re.compile(r"(if|for|while|switch) \(")
DO = re.compile(r"do\b")
ELSE = re.compile(r"else\b")
DIRECTIVE = re.compile(r"^[ \t]*#(?:.*\\\n)*.*", re.M)
LEAVES = re.compile(r"\b(?:break|continue|return|goto)\b[^;{}]*;[\s\\]*$")
# with all of its arms marked, this routine exceeds a table of Borland's: its `case` arms go without
CROWDED = re.compile(r"\bAdvanceActorEventState\([^;{}]*\)\s*\{")


def before(blank: str, k: int) -> int:
    """The offset of the last character before k that is not white space."""
    while blank[k - 1] in SPACE:
        k -= 1
    return k - 1


def after(blank: str, k: int) -> int:
    """The offset of the first character from k on that is not white space."""
    while blank[k] in SPACE:
        k += 1
    return k


def statement(blank: str, k: int) -> int:
    """The offset behind the statement that starts at k."""
    if blank[k] == "{":
        return closing(blank, k) + 1
    if DO.match(blank, k):
        return blank.index(";", statement(blank, after(blank, k + 2))) + 1
    if head := HEAD.match(blank, k):
        end = statement(blank, after(blank, closing(blank, head.end() - 1) + 1))
        if head[1] == "if" and ELSE.match(blank, n := after(blank, end)):
            end = statement(blank, after(blank, n + 4))
        return end
    while blank[k] != ";":
        if blank[k] == "}":  # a macro call without `;`
            raise ValueError(f"no end of the statement in {blank[k - 60:k + 1]!r}")
        k = closing(blank, k) + 1 if blank[k] in "({[" else k + 1
    return k + 1

EXIT = re.compile(r";\s*(return;)\s*\}(?!\s*\Z)")


def arms(blank: str) -> tuple[dict[int, str], set[int]]:
    """What to insert into blank, by offset, with `MARK` for the instruction; and where `case` arms end."""
    marks: dict[int, str] = {}
    cases, switches = set(), set()

    def ends(k: int) -> bool:
        """An arm that ends at k needs an instruction."""
        last = before(blank, k)
        return last not in switches and blank[last] in ";}" and not LEAVES.search(blank, max(0, last - 200), last + 1)

    for m in SWITCH.finditer(blank):
        start = after(blank, closing(blank, m.end() - 1) + 1)
        if blank[start] != "{":
            continue
        stop, depth = closing(blank, start), 0
        switches.add(stop)
        for b in re.finditer(r"[{}]|\bbreak;", blank[start + 1:stop]):
            depth += (b[0] == "{") - (b[0] == "}")
            if b[0] == "break;" and not depth:
                k = start + 1 + b.start()
                if ends(k):
                    cases.add(k)
                elif blank[before(blank, k)] == ":" and re.search(r"[;{}]", blank[start + 1:k]):
                    marks[k] = "MARK "  # an empty arm; asmopt.py knows one that comes first (`zero_arm_switch`)
    marks |= dict.fromkeys(cases, "MARK ")
    for m in EXIT.finditer(blank):
        marks[m.start(1)] = "EXIT "
    for m in IF.finditer(blank):
        start = after(blank, closing(blank, m.end() - 1) + 1)
        try:
            stop = statement(blank, start)
        except (IndexError, ValueError):  # the rest of a macro's body
            continue
        followed = ELSE.match(blank, after(blank, stop))
        if blank[start] == "{":
            if after(blank, start + 1) == stop - 1 or followed and ends(stop - 1):
                marks[stop - 1] = "MARK "
        elif followed and ends(stop):
            marks |= {start: "{ ", stop: " MARK }"}
        elif blank.startswith("return;", start):  # Delphi jumps over the jump to the exit
            marks |= {start: "{ MARK ", stop: " }"}
    return marks, cases


def spell_arms(text: str) -> str:
    """text with an instruction of its own at the end of each arm, on the same lines."""
    blank = masked(text)
    code = DIRECTIVE.sub(lambda m: re.sub(r"[^\n]", " ", m[0]), blank) + "\0"
    marks, cases = arms(code)
    for m in CROWDED.finditer(code):
        marks = {k: v for k, v in marks.items() if k not in cases or not m.end() < k < closing(code, m.end() - 1)}
    for m in DIRECTIVE.finditer(blank):
        marks |= {m.start() + k: v for k, v in arms(m[0] + "\0")[0].items()}
    out, at = [], 0
    for n, k in enumerate(sorted(marks)):
        out += [text[at:k], marks[k].replace("MARK", f"_CX = 0x7000 + {n};").replace("EXIT", f"_CX = 0x7C00 + {n};")]
        at = k
    return "".join(out) + text[at:]
