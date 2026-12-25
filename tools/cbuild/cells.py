"""Cells of tables, spelled out for Borland as Delphi addresses them.

Delphi evaluates the column first and keeps its offset in a register while it computes the row's:

    Map[X][P->Y]       ->   MAP_CELL(Map, X, P->Y)
    Grid[Row][Column]  ->   FAR_CELL(uint16_t, Grid, Row, Column, _DX)
    Steps[P][Row][C]   ->   FAR_CELL3(int, Steps, P, Row, C)
    Near[Row][C - 53]  ->   NEAR_CELL(int, Near, Row, C, 53)

The first three are tables behind a pointer, or arrays in a record behind one. The last is a table in the data segment;
where DI alone takes its row, it stays. A constant column needs no such help, nor does the address of a cell. In a map
of bytes a row that divides needs DX itself; Borland then orders the two as Delphi does.
"""
from __future__ import annotations

import re

from cbuild.cases import WIDTHS, Types, joined, outer
from cbuild.loops import closing, masked
from cbuild.operands import bare, subscripts
from cbuild.stores import is_constant

DIVISION = re.compile(r" [/%] ")


def primary(blank: str, end: int) -> int:
    """Where the operand that ends at end begins: `P->Rows`, `(Table - 2)`, `TABLE(Grid)`."""
    while True:
        if blank[end - 1] in ")]":
            depth = 0
            while True:
                end -= 1
                depth += (blank[end] in ")]") - (blank[end] in "([")
                if not depth:
                    break
        while re.match(r"\w", blank[end - 1]):
            end -= 1
        step = re.search(r"(?:->|\.)$", blank[:end].rstrip(" \\\n")[-2:])
        if step is None:
            return end
        end = len(blank[:end].rstrip(" \\\n")) - len(step[0])
        end = len(blank[:end].rstrip(" \\\n"))


def cell_of(base: str, at: int, types: Types) -> tuple[str, int]:
    """The type of the cells that a pointer reaches, and with how many subscripts; 0 for no pointer."""
    base = bare(types.expanded(base, at))
    kind = types.of(re.sub(r" [-+] \w+$", "", base), at) or ""
    if cast := re.match(r"\(\w+ ?\(\*(?:NEAR)?\)((?:\[[^\]]+\])+)", base):
        levels = 1 + cast[1].count("[")
    else:
        name = re.search(r"\w+$", bare(re.sub(r" [-+] \w+$", "", base)))
        levels = types.levels.get(name[0], 0) if name is not None and name[0] in types.pointers else 0
    while kind in types.rows and levels:
        kind, more = types.rows[kind]
        levels += more
    return kind, levels


def free_register(row: str, wide: bool, at: int, types: Types) -> str:
    """Where the column's offset waits: DX, or CX, or SI, by what the row needs; wide: DX holds half of a value to store."""
    row = types.expanded(*types.actual(row, at))
    used = ("_DX", "_CX")[:max(subscripts(row, types.values) - 1, wide)]
    if DIVISION.search(row) and "(uint16_t)" not in row:
        used = "_DX", "_CX"
    return next(x for x in ("_DX", "_CX", "_SI") if x not in used)


def near_cell(base: str, row: str, column: str, at: int, types: Types) -> str | None:
    """A cell of a table in the data segment."""
    first = "0"
    actual, use = types.actual(base.strip(), at)
    kind = types.globals.get(actual)
    if kind is None or getattr(kind, "levels", 0) != 2 or actual in types.pointers:
        return None
    if any(is_constant(bare(types.expanded(*use)), types.values) for x in (row, column) for use in types.uses(x, at)) or "_DX" in row \
            or re.fullmatch(r"_\w+", column.strip()):
        return None
    if re.fullmatch(r"[\w.]+", line := types.expanded(*types.actual(row, at)).strip("() ")) and types.register(line, at) == "_AX":
        return None  # DI takes the row
    if offset := re.search(r" - (\w+)$", column.rstrip()):
        column, first = column[:offset.start()], offset[1]
    return f"NEAR_CELL({kind}, {base}, {row}, {column}, {first})"


def outer_cell(base: str, index: str, at: int, types: Types) -> str | None:
    """A cell of a table whose address is in the frame of an enclosing routine: Delphi scales the index first."""
    if re.search(r"\bENCLOSING_VALUE\(", base) or "_AX" in index:
        return None
    frame = r"\(+\*\((\w+) \* (?:_ss )?\*\)(?:\(unsigned long\))?\("  # ENCLOSING_VALUE of a pointer
    pointer = re.match(rf"\(+(\w+) \*\){frame}|{frame}", types.expanded(*types.actual(base.strip(), at)))
    if pointer is None or is_constant(bare(types.expanded(*types.actual(index, at))), types.values):
        return None
    kind = pointer[1] or pointer[3]
    return f"(*({kind} *)(_AX = ({index}) * sizeof({kind}), (uint8_t *)({base}) + _AX))"


def member_cell(base: str, row: str, column: str, at: int, types: Types) -> str | None:
    """A cell of an array in a record behind a pointer."""
    actual, use = types.actual(joined(base), at)
    cell = types.expanded(actual, use)
    name = re.search(r"(?:->|\.)(\w+)$", cell)
    kind = types.of(cell, use)
    if name is None or kind is None or getattr(kind, "levels", 0) != 2 or name[1] in types.pointers \
            or not re.search(r"->|\)\[", cell) and cell.partition("[")[0] not in types.pointers:
        return None
    if any(is_constant(bare(types.expanded(*use)), types.values) for x in (row, column) for use in types.uses(x, at)) or "_SI" in row + column:
        return None
    first = ""
    if offset := re.search(r" - (\w+)$", column.rstrip()):
        column, first = column[:offset.start()], f"[-{offset[1]}]"
    if subscripts(cell, types.values):  # the record's own address needs AX
        new = f"({kind} *)(_CX = ({column}) * sizeof({kind}), _DX = ({row}) * sizeof(({base})[0]), (uint8_t *)({base}) + _DX + _CX)"
        return f"({new}){first}" if first else f"(*{new})"
    new = f"FAR_CELL({kind}, {base}, {row}, {column}, {free_register(row, False, at, types)})"
    return f"(&{new}){first}" if first else new


def spell_cells(text: str) -> str:
    """text with the cells of such tables as Borland must see them, on the same lines."""
    blank, types = masked(text), Types(text)
    end = len(text)
    while (first := blank.rfind("[", 0, end)) >= 0:
        end = first
        if not re.match(r"[\w)]", blank[first - 1:first]):
            continue
        indexes, after, gap = [], first, ""
        while more := re.compile(r"[ \\\n]*\[" if indexes else r"\[").match(blank, after):
            gap += more[0][:-1]
            close = closing(blank, more.end() - 1)
            indexes.append(text[more.end():close])
            after = close + 1
        start = primary(blank, first)
        line = blank[blank.rfind("\n", 0, start) + 1:start]
        if len(indexes) == 1 and (new := outer_cell(text[start:first], indexes[0], start, types)):
            text, blank = text[:start] + new + text[after:], blank[:start] + masked(new) + blank[after:]
            end = start
            continue
        if len(indexes) not in (2, 3) or re.match(r"#define (?:MAP_CELL|FAR_CELL3?)\(|\s*(?:typedef|extern)\b", line):
            continue
        base, row, column = text[start:first], indexes[-2], indexes[-1]
        actual, at = types.actual(joined(base), start)
        cell, levels = cell_of(actual, at, types)
        store = re.match(r"(?:\.\w+)*\s*[-+]?=(?!=)", blank[after:]) or re.search(r"\bLONG_STORE\([^;{}]*,\s*&$", blank[:start])
        if len(indexes) == 2 and (new := (None if store else near_cell(base, row, column, first, types))
                                  or member_cell(base, row, column, first, types)):
            text, blank = text[:start] + new + text[after:], blank[:start] + masked(new) + blank[after:]
            end = start + new.index(base) + len(base)
            continue
        if not cell or levels != len(indexes):
            continue
        if any("," in outer(masked(x)) or "_DX" in x for x in indexes) or re.fullmatch(r"_\w+", column.strip()):
            continue
        fixed_row, constant = (any(is_constant(bare(types.expanded(*use)), types.values) for use in types.uses(x, first)) for x in (row, column))
        fields = "".join(re.findall(r"^(?:\.\w+)*", blank[after:]))
        if len(indexes) == 3 and constant:
            new = f"(({cell} *)(_DX = ({row}) * sizeof(({base})[0][0]), (uint8_t *)({base})[{indexes[0]}] + _DX)){gap}[{column}]"
        elif len(indexes) == 3:
            lower = re.search(r" - (\w+)$", row.rstrip())  # the row counts from there: part of the displacement
            new = f"FAR_CELL3({cell}, {base}, {indexes[0]}, {row[:lower.start()] if lower else row},{gap or ' '}{column})"
            if lower:
                new = f"(&{new})[-(int)({lower[1]} * sizeof(({base})[0][0]) / sizeof({cell}))]"
        elif WIDTHS.get(cell) == "_AL":
            if constant or DIVISION.search(row):
                continue
            new = f"MAP_CELL({base}, {row},{gap or ' '}{column})"
        else:
            wide = re.search(r"\bLONG_STORE\([^;{}]*,\s*&$", blank[:start]) is not None
            address = re.search(r"(?<!&)&$", blank[:start]) is not None or fields \
                and types.levels.get(types.actual(fields.rpartition(".")[2], first)[0], 0)
            calls = re.search(r"\w\(|int32_t\)", types.expanded(*types.actual(row, first)))  # what waits is pushed
            if constant or fixed_row or calls or address and not wide:
                continue
            stored = re.match(r"\s*=(?!=)\s*([^;]*)", blank[after + len(fields):])
            wide = wide or stored is not None and types.of(f"{actual}[0][0]{fields}", at) == "int32_t" and not is_constant(stored[1], types.values)
            new = f"FAR_CELL({cell}, {base}, {row},{gap or ' '}{column}, {free_register(row, wide, first, types)})"
        text, blank = text[:start] + new + text[after:], blank[:start] + masked(new) + blank[after:]
        end = start + new.index(base) + len(base)
    return text
