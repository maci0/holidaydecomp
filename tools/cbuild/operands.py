"""Operands of arithmetic, spelled out for Borland as Delphi evaluates them.

Delphi needs a right operand in memory or as a constant. One it must compute comes first and waits in a register that
the left operand leaves free:

    A + Slots[I].X   ->   RIGHT_FIRST(_DX, A, +, Slots[I].X)

With 32 bits, or where the left operand calls a routine or leaves no register, it waits on the stack. The operator is
then a pseudo-routine of rtl.h that takes the right operand first:

    Total + F(X)       ->   LONG_SUM(F(X), Total)
    F(X) + Slots[I].X  ->   WORD_SUM(Slots[I].X, F(X))
"""
from __future__ import annotations

import re

from cbuild.cases import Types, joined, outer
from cbuild.loops import closing, masked
from cbuild.stores import direct, is_constant

LEVELS = [{"==", "!=", "<", ">", "<=", ">="}, {"<<", ">>"}, {"+", "-"}, {"*", "/", "%"}]
SPACE = r"[ \t]*(?:\\?\n[ \t]*)?"
BREAK = re.compile(r"[;,?:{}]|&&|\|\||(?<= )(?:[-+*/%&|^]|<<|>>)?=(?=[ \n\\])|(?<= )[&|^](?=[ \n\\])|\b(?:return|else|do|case|goto|if|while|for|switch)\b")
OPERATOR = re.compile(r"(?<= )(==|!=|<=|>=|<<|>>|[-+*/%<>])(?=[ \n\\])")
LONGS = {"+": "SUM", "-": "DIFFERENCE", "*": "PRODUCT", "/": "QUOTIENT", ">": "GREATER", ">=": "AT_LEAST", "<": "LESS", "<=": "AT_MOST", "==": "EQUAL"}
STACKED = {"+": "WORD_SUM", "-": "WORD_DIFFERENCE", "==": "WORD_EQUAL", "/": "INT_QUOTIENT", "%": "INT_REMAINDER"}
WORDS = {"int32_t": "long", "uint32_t": "long", "int": "int", "int16_t": "int", "uint16_t": "uint16_t", "uint8_t": "byte", "int8_t": "int", "char": "int"}


def bare(expression: str) -> str:
    """An expression without the brackets around it."""
    expression = expression.strip()
    while expression.startswith("(") and closing(expression, 0) == len(expression) - 1:
        expression = expression[1:-1].strip()
    return expression


def subscripts(expression: str, values: dict[str, str]) -> int:
    """The most varying subscripts of one cell anywhere in an expression, with those its row needs while the column waits."""
    most, i = 0, 0
    while (i := expression.find("[", i)) >= 0:
        count, row = 0, 0
        while expression[i:i + 1] == "[":
            close = closing(expression, i)
            inside = expression[i + 1:close]
            count += not is_constant(inside, values)
            most, i = max(most, count + row - 1 if row > 1 else 0), close + 1
            row = max(row, subscripts(inside, values))
        most = max(most, count, row)
    return most


class Operands:
    def __init__(self, text: str) -> None:
        self.text, self.blank, self.types = text, masked(text), Types(text)
        self.count: list[str] = []

    def region(self, start: int, end: int) -> str:
        """text[start:end] with the operands inside it spelled out."""
        seen = self.sight(start, end)
        out, at = "", 0
        for m in [*BREAK.finditer(seen), None]:
            stop = m.start() if m else len(seen)
            out += self.expression(start + at, start + stop, 0)
            if m:
                out += self.text[start + stop:start + m.end()]
                at = m.end()
        return out

    def sight(self, start: int, end: int) -> str:
        """blank[start:end] without what brackets enclose."""
        out, i = [], start
        while i < end:
            if self.blank[i] in "([{":
                close = closing(self.blank, i)
                if close < end:
                    out.append("(" + " " * (close - i - 1) + ")")
                    i = close + 1
                    continue
            out.append(self.blank[i])
            i += 1
        return "".join(out)

    def expression(self, start: int, end: int, level: int) -> str:
        if level == len(LEVELS):
            return self.brackets(start, end)
        seen = self.sight(start, end)
        found = [m for m in OPERATOR.finditer(seen) if m[1] in LEVELS[level] and seen[:m.start()].strip(" \n\\\t")]
        if not found:
            return self.expression(start, end, level + 1)
        m = found[-1]
        middle, after = start + m.start(), start + m.end()
        left, right = self.expression(start, middle, level), self.expression(after, end, level + 1)
        plain = left + self.text[middle:after] + right
        register = self.register(joined(self.text[start:middle]), left, m[1], joined(self.text[after:end]), start)
        wide = register is None and self.waits(joined(self.text[start:middle]), m[1], joined(self.text[after:end]), start)
        if register is None and not wide:
            if m[1] in LEVELS[0] and (load := self.loaded(joined(self.text[start:middle]), joined(self.text[after:end]), start)):
                lead = left[:len(left) - len(left.lstrip(" \n\\\t"))]
                signed = "(int)" if self.kind(self.text[start:middle], start) == "int" else ""
                return f"{lead}{signed}({load} = {left[len(lead):].rstrip()}, {load}) {self.text[middle:after]}{right}"
            return plain
        self.count.append(f"{joined(self.text[start:middle])} {m[1]} {joined(self.text[after:end])}")
        ahead, behind = self.blank[start:middle], self.blank[after:end]  # comments are blank here
        lead = left[:len(ahead) - len(ahead.lstrip(" \n\\\t"))]
        kept = len(behind) - len(behind.rstrip(" \n\\\t"))
        tail = right[len(right) - kept:]
        if wide or register in STACKED.values():
            return f"{lead}{register or 'LONG_' + LONGS[m[1]]}({right[:len(right) - len(tail)].lstrip(" ")}, {left[len(lead):].rstrip(" ")}){tail}"
        word = "WORD_" if self.kind(self.text[after:end], start) == "uint16_t" else ""
        return f"{lead}{word}RIGHT_FIRST({register}, {left[len(lead):].rstrip(" ")}, {m[1]}, {right[:len(right) - len(tail)].lstrip(" ")}){tail}"

    def loaded(self, left: str, right: str, at: int) -> str | None:
        """The register that a variable is loaded into first when it is compared with a field behind a pointer; Borland compares the other way round."""
        cell = re.sub(r"^\(u?int\d*(?:_t)?\)", "", bare(self.types.expanded(right, at)))
        if "->" not in cell and "[" not in cell or re.search(r"[(\[][^()\[]* [-+*/%&|<>]+ |\w\(", cell) or OPERATOR.search(outer(cell)):
            return None
        if not re.fullmatch(r"(?:\(int\))?[A-Za-z][\w.]*", left.strip()) or left.strip() in self.types.parameters(at) or is_constant(left, self.types.values):
            return None
        words = all(self.types.register(x, at) == "_AX" and self.kind(x, at) for x in (left, cell))
        return "_AX" if words else None

    def waits(self, left: str, operator: str, right: str, at: int) -> bool:
        """Whether Delphi evaluates the right operand of 32-bit arithmetic first."""
        if operator not in LONGS:
            return False
        left, _ = self.types.actual(left, at)
        right, at = self.types.actual(right, at)
        kinds = self.kind(left, at), self.kind(right, at)
        if None in kinds or "long" not in kinds:
            return False
        if operator in LEVELS[0]:
            if self.variable(left, at):
                return operator == "==" and self.long_in_place(right, at) and not self.variable(right, at)
            return not self.fixed(right, at) and not self.long_in_place(left, at) and (
                self.variable(right, at) and re.search(r" [-+] ", outer(left)) is not None or not self.long_in_place(right, at))
        if operator == "/" and self.fixed(right, at):  # not of a product: Borland leaves that in place
            return not self.long_in_place(left, at) and " * " not in outer(bare(left))
        if operator == "*" and self.types.expanded(left, at).strip("( ").startswith("uint32_t)"):
            return True
        return self.fixed(left, at) and subscripts(self.types.expanded(right, at), self.types.values) > 0 or self.variable(right, at) and "(unsigned long)" not in self.types.expanded(left, at) or not self.long_in_place(right, at)

    def variable(self, operand: str, at: int) -> bool:
        return re.fullmatch(r"[\w. ()]+", self.types.expanded(operand, at)) is not None and self.long_in_place(operand, at)

    def fixed(self, operand: str, at: int) -> bool:
        return is_constant(re.sub(r"^\(u?int32_t\)", "", self.types.expanded(operand, at).strip()).strip("() "), self.types.values)

    def long_in_place(self, operand: str, at: int) -> bool:
        """Whether instructions can name both halves of an operand; not of a 16-bit one, which must be extended."""
        cell = self.types.expanded(operand, at).strip()
        while cell.startswith("(") and closing(cell, 0) == len(cell) - 1:
            cell = cell[1:-1].strip()
        if cell[:1] in "-~" or self.kind(re.sub(r"^\(u?int32_t\)\s*(?=[\w(*])", "", cell), at) != "long":
            return False
        return self.in_place(re.sub(r"^\(u?int32_t\)\s*(?=[\w(*])", "", cell), at)

    def constant(self, name: str) -> str:
        """A constant without the names of others."""
        for _ in range(9):
            name = re.sub(r"\b[A-Za-z_]\w*", lambda m: self.types.values.get(m[0], m[0]), name)
        return name

    def brackets(self, start: int, end: int) -> str:
        out, i = "", start
        while i < end:
            if self.blank[i] in "([{":
                close = closing(self.blank, i)
                if close < end:
                    out += self.text[i] + self.region(i + 1, close) + self.text[close]
                    i = close + 1
                    continue
            out += self.text[i]
            i += 1
        return out

    def kind(self, expression: str, at: int) -> str | None:
        """int, uint16_t, byte or long; None for anything else."""
        try:
            if re.fullmatch(r"(?:INT_ABS|__abs__)\(.*\)", joined(expression)):
                return "int"
            if re.fullmatch(r"(?:LONG_\w+|ROUND)\(.*\)", joined(expression).strip()) and closing(joined(expression).strip(), joined(expression).strip().index("(")) == len(joined(expression).strip()) - 1:
                return "long"
            e = self.types.expanded(expression, at).strip()
            while e.startswith("(") and closing(e, 0) == len(e) - 1:
                e = e[1:-1].strip()
            if is_constant(e, self.types.values):
                return "long" if re.search(r"\d[Uu]?[Ll]\b", self.constant(e)) else "int"
            if re.search(r" (?:==|!=|<=|>=|<|>|&&|\|\|) ", outer(e)):
                return None
            parts = [x for x in re.split(r"(?<= )(?:<<|>>|[-+*/%&|^])(?= )", outer(e)) if x.strip()]
            if len(parts) > 1:
                kinds, i = [], 0
                for x in parts:
                    i = outer(e).index(x, i)
                    kinds.append(self.kind(e[i:i + len(x)], at))
                return None if None in kinds else "long" if "long" in kinds else "uint16_t" if "uint16_t" in kinds else "int"
            if e[:1] in "-~!":
                return self.kind(e[1:], at)
            if re.match(r"\(\w[\w ]*\*+ ?\)", e) and "[" not in outer(e):
                return None  # a pointer
            if "*" not in e[:1] and not re.match(r"\(u?int\d*(?:_t)?\)", e) and (name := re.search(r"\w+$", e)) and name[0] in self.types.pointers:
                return None
            kind = self.types.of(e, at) or ""
            if getattr(kind, "levels", 0) > e.count("*", 0, len(e) - len(e.lstrip("*"))) + outer(e)[outer(e).rfind(">") + 1:].rpartition(".")[2].count("["):
                return None  # an array or a pointer
            return WORDS.get(kind) or WORDS.get(self.types.structs.get(kind, {}).get("", ""))
        except (ValueError, RecursionError):
            return None

    def in_place(self, operand: str, at: int) -> bool:
        """Whether an instruction can name an operand: a constant, or a word at an address that needs no AX."""
        if re.search(r"INT_ABS\(|__abs__\(", operand):
            return False
        cell = self.types.expanded(operand, at).strip()
        arithmetic = re.compile(r" (?:<<|>>|[-+*/%&|^]) |\)(?:<<|>>|[-+*/%])\(")  # without spaces in RIGHT_FIRST
        if arithmetic.search(outer(cell)) and not arithmetic.search(outer(operand.strip())):
            return True  # a macro without brackets: its operators join those around it
        while True:
            if cell.startswith("(") and closing(cell, 0) == len(cell) - 1:
                cell = cell[1:-1].strip()
            elif cast := re.match(r"\((?:int|uint16_t)\)\s*(?=[\w(*])", cell):
                cell = cell[cast.end():]
            else:
                break
        if is_constant(cell, self.types.values):
            return True
        if self.kind(cell, at) == "byte" or re.match(r"\(u?int8_t\)", cell) or arithmetic.search(outer(cell)) \
                or re.search(r"\w\($", outer(cell)[:outer(cell).find("(") + 1]):
            return False
        varying = subscripts(cell, self.types.values)
        return varying == 0 or varying == 1 and direct(cell, at, self.types)

    def register(self, left: str, spelled: str, operator: str, right: str, at: int) -> str | None:
        """Where the right operand waits, None if Delphi uses it in place."""
        lone = re.sub(r"^\((?:int|uint16_t)\)|[() ]", "", right.strip())
        if lone in self.types.parameters(at):  # often a constant where the macro is used
            return None
        left, _ = self.types.actual(left, at)
        right, at = self.types.actual(right, at)
        kinds = self.kind(left, at), self.kind(right, at)
        if None in kinds or "long" in kinds or kinds == ("byte", "byte") and operator in LEVELS[0] or operator in LEVELS[1]:
            return None
        if re.search(r"(?<!, )\b_[A-DS][XLHI]\b|_[A-DS][XLHI]\b(?!\))", left + right):
            return None
        if self.in_place(right, at) or operator in LEVELS[0] and self.in_place(left, at):
            return None
        if any(name in self.types.globals and name != "__abs__" for name in re.findall(r"\b(\w+)\(", self.types.expanded(left, at)) if not any(x[1] == name for x in self.types.macros)):
            return STACKED.get(operator)
        used = set(re.findall(r"_[CDS][XI]\b", spelled))
        used.update(("_DX", "_CX")[:max(subscripts(self.types.expanded(left, at), self.types.values) - 1, 0)])
        if operator in "/%" or re.search(r"INT_ABS\(|__abs__\(", left):  # an extension to 32 bits, in DX
            used.add("_DX")
        if re.search(r"[/%]", self.types.expanded(left, at)):
            used.update(("_DX", "_CX"))
        return next((x for x in ("_DX", "_CX", "_SI") if x not in used), STACKED.get(operator))


def spell_operands(text: str) -> str:
    """text with computed right operands first, on the same lines."""
    work = Operands(text)
    out, at = [], 0
    for m in re.finditer(r"^(#define \w+(?:\([^)]*\))?|#)((?:[^\n]*\\\n)*[^\n]*)", work.blank, re.M):
        body = work.region(m.start(2), m.end()) if len(m[1]) > 1 and not m[1].startswith("#define LONG_") else text[m.start(2):m.end()]
        out += [work.region(at, m.start()), text[m.start():m.start(2)], body]
        at = m.end()
    return "".join(out) + work.region(at, len(text))
