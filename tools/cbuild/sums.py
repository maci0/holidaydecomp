"""Sums in the order the source gives, for Borland, which would gather their constants.

Delphi adds term by term. Borland adds the constants of a sum last, as one, and leaves a remainder in DX:

    A - 1 + B   ->   UNFOLDED(A - 1) + B
    A % 8 + 3   ->   UNFOLDED(A % 8) + 3
"""
from __future__ import annotations

import re

from cbuild.cases import joined, outer
from cbuild.loops import closing
from cbuild.operands import LEVELS, OPERATOR, Operands, bare
from cbuild.stores import is_constant

# Tables whose Pascal type starts at another index than 0: Delphi, too, puts the difference into the address.
BASED = {"ClassCategories", "RoadConnectionConversions"}


class Sums(Operands):
    def __init__(self, text: str) -> None:
        super().__init__(text)
        self.bytes = {m[1]: {i for i, x in enumerate(m[2].split(",")) if re.match(r"\s*(?:const )?u?int8_t \w+\s*$", x)}
                      for m in re.finditer(r"^(?:extern |static )?\w+ [\w *]*?(\w+)\(([^()]*)\)\s*[;{]", self.types.code, re.M)}

    def expression(self, start: int, end: int, level: int) -> str:
        if level == 0 and (sign := re.search(r" (?:==|!=|<|>|<=|>=) 0\s*$", self.blank[start:end])) and self.summed(start, start + sign.start()):
            head = self.text[start:start + sign.start()]
            lead = len(head) - len(head.lstrip(" \n\\\t"))
            self.count.append(joined(self.text[start:end]))
            return f"{head[:lead]}UNFOLDED({self.expression(start + lead, start + sign.start(), 1)}){self.text[start + sign.start():end]}"
        if LEVELS[level:level + 1] != [{"+", "-"}]:
            return super().expression(start, end, level) if level == len(LEVELS) else self.around(start, end, level)
        seen = self.sight(start, end)
        found = [m for m in OPERATOR.finditer(seen) if m[1] in LEVELS[level] and seen[:m.start()].strip(" \n\\\t")]
        bounds = [start, *(start + x for m in found for x in m.span()), end]
        terms = list(zip(bounds[::2], bounds[1::2], strict=True))
        out = self.around(*terms[0], level + 1)
        lead = len(out) - len(out.lstrip(" \n\\\t"))
        for i, (a, b) in enumerate(terms[1:], 1):
            if self.gathers(start, terms[:i], (a, b)):
                body = out[lead:].rstrip(" \n\\\t")
                out = f"{out[:lead]}UNFOLDED({body}){out[lead + len(body):]}"
                self.count.append(joined(self.text[start:end]))
            out += self.text[terms[i - 1][1]:a] + self.around(a, b, level + 1)
        return out

    def brackets(self, start: int, end: int) -> str:
        """The brackets of an operand, with the sums in them that Borland would shorten to a byte or fold into an address."""
        out, at = "", start
        if (call := re.fullmatch(r"\s*(\w+)(\(.*\))\s*", self.blank[start:end], re.S)) and self.bytes.get(call[1]) \
                and closing(self.blank, start + call.start(2)) == start + call.end(2) - 1:
            return self.call(start + call.start(2), start + call.end(2) - 1, self.bytes[call[1]], start, end)
        for m in re.finditer(r"\(u?int8_t\)\(|[\w)]\[", self.blank[start:end]):
            i = start + m.end() - 1
            if i < at or (close := closing(self.blank, i)) >= end or not self.shortened(i, close):
                continue
            sum_ = self.region(i + 1, close)
            self.count.append(joined(self.text[start:end]))
            index = self.blank[i] == "["
            out += super().brackets(at, i) + ("[" if index else "") + f"UNFOLDED({sum_})" + ("]" if index else "")
            at = close + 1
        return out + super().brackets(at, end)

    def call(self, opened: int, closed: int, short: set[int], start: int, end: int) -> str:
        """A call whose parameters at the places in short are bytes."""
        out, at = self.text[start:opened + 1], opened + 1
        for i, x in enumerate(self.sight(at, closed).split(",")):
            stop = at + len(x)
            new = self.region(at, stop)
            if i in short and "UNFOLDED" not in self.text[at:stop] and not is_constant(joined(self.text[at:stop]), self.types.values) and self.summed(at, stop):
                body = new.strip(" \n\\\t")
                new = new.replace(body, f"UNFOLDED({body})", 1)
                self.count.append(body)
            out += new + self.text[stop:stop + 1]
            at = stop + 1
        return out + self.text[closed + (at > closed):end]

    def shortened(self, i: int, close: int) -> bool:
        if "UNFOLDED" in self.text[i:close] or not self.summed(i + 1, close):
            return False
        if self.blank[i] == "(":
            return True
        table = re.search(r"\w*\)?$", self.blank[:i])
        return self.blank[close + 1:close + 2] != "[" and table is not None and table[0] not in {"", *BASED} \
            and not is_constant(joined(self.text[i + 1:close]), self.types.values)

    def summed(self, start: int, end: int) -> bool:
        """Whether an expression is a 16-bit sum, whose flags Borland would use instead of a comparison with 0."""
        whole = bare(self.types.expanded(joined(self.text[start:end]), start))
        return re.search(r" [-+] ", outer(whole)) is not None and self.kind(self.text[start:end], start) in ("int", "uint16_t", "byte")

    def around(self, start: int, end: int, level: int) -> str:
        """The operands of another level."""
        if level == len(LEVELS):
            return self.brackets(start, end)
        seen = self.sight(start, end)
        found = [m for m in OPERATOR.finditer(seen) if m[1] in LEVELS[level] and seen[:m.start()].strip(" \n\\\t")]
        out, at = "", start
        for m in found:
            out += self.expression(at, start + m.start(), level + 1) + self.text[start + m.start():start + m.end()]
            at = start + m.end()
        return out + self.expression(at, end, level + 1)

    def gathers(self, start: int, before: list[tuple[int, int]], term: tuple[int, int]) -> bool:
        """Whether Borland would move or fold a constant of the terms before this one."""
        head = joined(self.text[start:before[-1][1]])
        if "UNFOLDED" in head or self.kind(self.text[start:before[-1][1]], start) not in ("int", "uint16_t", "byte") \
                or self.kind(self.text[slice(*term)], start) not in ("int", "uint16_t", "byte"):
            return False
        if is_constant(bare(head), self.types.values):
            return False
        last = self.types.expanded(self.text[slice(*before[-1])], start) if len(before) > 1 else self.types.expanded(head, start)
        parts = re.split(r" [-+] ", outer(bare(last)))
        whole = bare(last)
        tail = whole[len(whole) - len(parts[-1]):]
        fixed = is_constant(joined(self.text[slice(*term)]), self.types.values)
        if len(before) == 1 and len(parts) == 1:
            return re.search(r" % ", outer(whole)) is not None
        return is_constant(tail, self.types.values) or fixed and any(is_constant(joined(self.text[slice(*x)]), self.types.values) for x in before)


def spell_sums(text: str) -> str:
    work = Sums(text)
    out, at = [], 0
    for m in re.finditer(r"^(#define \w+(?:\([^)]*\))?|#)((?:[^\n]*\\\n)*[^\n]*)", work.blank, re.M):
        body = work.region(m.start(2), m.end()) if len(m[1]) > 1 and not re.match(r"#define (?:LONG_|WORD_|UNFOLDED)", m[1]) else text[m.start(2):m.end()]
        out += [work.region(at, m.start()), text[m.start():m.start(2)], body]
        at = m.end()
    return "".join(out) + work.region(at, len(text))
