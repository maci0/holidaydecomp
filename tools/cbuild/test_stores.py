"""Stores to table cells as Borland gets them."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.stores import spell_stores  # noqa: E402

TYPES = """typedef uint8_t TRow[256];
typedef struct { uint16_t Tile; uint8_t Kind; } TSlot;
extern TRow *NEAR Map;
extern TSlot *NEAR Slots;
extern uint16_t Words[8];
#define SLOT Slots[Index]
#define LAST 7
"""


def spelled(body: str, head: str = "void F(uint8_t X, uint8_t Y, uint16_t Index, uint8_t Value)") -> str:
    text = f"{TYPES}{head}\n{{\n{body}\n}}\n"
    out = spell_stores(text)
    assert out.count("\n") == text.count("\n")
    return out[out.index("\n{\n") + 3:-3]


@pytest.mark.parametrize(("store", "out"), [
    ("Slots[Index].Tile = G(1);", "_DX = G(1); Slots[Index].Tile = _DX;"),
    ("SLOT.Kind = Value;", "_DL = Value; SLOT.Kind = _DL;"),
    ("Map[X][Y] = G(1);", "_CL = G(1); Map[X][Y] = _CL;"),
    ("Words[X] = G(1);", "_DX = G(1); Words[X] = _DX;"),
    ("if (X) SLOT.Kind = Value; else G();", "if (X) _DL = Value, SLOT.Kind = _DL; else G();"),
    ("SLOT.Tile =\n    G(1);", "_DX = \n    G(1); SLOT.Tile = _DX;"),
])
def test_a_register_holds_the_value(store: str, out: str):
    assert spelled(store) == out


@pytest.mark.parametrize("store", [
    "Slots[Index].Tile = 5;", "SLOT.Kind = LAST - 1;",  # constants
    "Slots[3].Tile = G(1);", "Slots->Tile = G(1);",  # no address to compute
    "Words[Index] = G(1);", "Words[Index + 1] = G(1);",  # DI alone reaches the cell
    "SLOT.Tile = _DX;", "(_AX = G(1), SLOT.Tile = _AX);",  # held already
    "Value = G(1);", "SLOT.Tile += G(1);", "if (SLOT.Tile == G(1)) G(2);",
])
def test_these_need_none(store: str):
    assert spelled(store) == store


LONGS = TYPES + """typedef struct { int32_t Total; uint16_t X, Y; uint8_t Count; int32_t Sums[4]; } TRow32;
extern TRow32 *NEAR Rows;
extern int32_t NEAR Totals[8];
"""


@pytest.mark.parametrize(("store", "out"), [
    ("Rows[X].Total = G(1);", "LONG_STORE(G(1), &Rows[X].Total);"),
    ("Rows[X].Total = Rows[X].Total + 1;", "LONG_STORE(Rows[X].Total + 1, &Rows[X].Total);"),
    ("P->Sums[P->Count] = Long;", "LONG_STORE(Long, &P->Sums[P->Count]);"),
    ("*(int32_t *)&Rows[X].X = Long;", "LONG_STORE(Long, &*(int32_t *)&Rows[X].X);"),  # both words
    ("Rows[X]\n    .Total = G(1);", "LONG_STORE(G(1), &Rows[X]\n    .Total);"),
])
def test_32_bits_wait_on_the_stack(store: str, out: str, monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setitem(globals(), "TYPES", LONGS)
    assert spelled(store, "void F(uint8_t X, uint16_t Index, TRow32 *P, int32_t Long)") == out


@pytest.mark.parametrize("store", [
    "Rows[X].Total = 5;", "Rows->Total = G(1);", "Totals[Index] = G(1);", "Rows[X].Total = Long;",
    "L.Sums[X] = G(1);",  # in the frame
    "Rows[G(1)].Sums[X] = G(1);",  # a row that calls a routine
])
def test_these_32_bit_stores_need_none(store: str, monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setitem(globals(), "TYPES", LONGS)
    assert spelled(store, "void F(uint8_t X, uint16_t Index, TRow32 L, int32_t Long)") == store


def test_a_cell_that_is_a_macros_parameter_has_the_type_of_the_first_use():
    text = LONGS + "#define READ(Table) Table[X] = G(1)\nvoid F(uint8_t X) { READ(Totals); }\n"
    assert "#define READ(Table) LONG_STORE(G(1), &Table[X])\n" in spell_stores(text)


def test_a_lone_parameter_may_be_a_constant():
    assert spelled("SLOT.Kind = Value;", "static void F(uint16_t Index, uint8_t Value)") == "SLOT.Kind = Value;"
    text = TYPES + "#define SET(Value) \\\n    SLOT.Kind = Value; \\\n    SLOT.Tile = Value + X\nvoid F(uint16_t Index) { SET(1); }\n"
    assert "SLOT.Kind = Value; \\\n    _DX = Value + X; SLOT.Tile = _DX\n" in spell_stores(text)


@pytest.mark.parametrize(("store", "out"), [
    ("SLOT.Kind = A + 3;", "_DL = (_AX = A + 3, _AL); SLOT.Kind = _DL;"),
    ("Value = A - 1;", "Value = (_AX = A - 1, _AL);"),
    ("Words[Map[X][Y]] = G(1);", "_CX = G(1); Words[Map[X][Y]] = _CX;"),
    ("Grid[X][Y] = G(1);", "_DX = G(1); Grid[X][Y] = _DX;"),
])
def test_sums_nested_cells_and_near_tables(store: str, out: str):
    assert spelled(store, "extern int Grid[8][9];\nvoid F(uint8_t X, uint8_t Y, uint16_t Index, uint8_t Value, int A)") == out


def test_a_macro_with_constant_and_computed_arguments():
    head = "#define TURN(To) SLOT.Tile = To; G(1)\n#define LEAVE(To) TURN(To)\nvoid F(uint16_t Index, int A)"
    assert spelled("TURN(3); TURN(G(A));", head) == "TURN(3); TURN((_DX = G(A), _DX));"
    assert spelled("TURN(3); LEAVE(A);", head) == "TURN(3); LEAVE((_DX = A, _DX));"
