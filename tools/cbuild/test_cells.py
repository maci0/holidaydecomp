"""Cells of tables as Borland gets them."""
from __future__ import annotations

import re
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.cells import spell_cells  # noqa: E402

TYPES = """typedef uint8_t TRow[251];
typedef uint8_t TPair[2][256];
typedef struct { int X, Y; int32_t Sum; uint8_t Name[21]; } TPlace;
typedef struct { int32_t Rows[12][8]; } THistory;
typedef struct { int X, Y; TRow *Marks; uint8_t (*Pairs)[2][256]; TPlace (*Places)[9]; } TSlot;
extern TRow *NEAR Map;
extern TPair *NEAR Texts;
extern uint8_t NEAR Small[8][4];
extern int (*NEAR Steps)[2][27];
extern uint16_t (*NEAR Grid)[101], NEAR Sizes[8];
extern int32_t (*NEAR Sums)[13];
extern THistory *NEAR Histories;
extern int8_t NEAR Facing;
extern int F(int X);
#define MAP_CELL(Map, X, Y) Map[(_DX = (Y), (X))][_DX]
#define LAST 7
#define AT(P) Map[(P)->X][(P)->Y]
#define FIRST(X, Y) Map[X][Y]
#define NUMBERED(Step) Map[A][Step]
#define NAMED(Field) P->Places[A][B].Field
#define CELL Map[A][B]
#define WRAPPED(X) Map[X] \\
    [B]
"""


def spelled(statement: str) -> str:
    text = f"{TYPES}void G(int A, int B, int8_t C, int32_t D, TSlot *P)\n{{\n    {statement};\n}}\n"
    out = spell_cells(text)
    assert out.count("\n") == text.count("\n")
    return out[out.index("{\n    ", out.index("void G(")) + 6:out.rindex(";")]


def macro(name: str, uses: str) -> str:
    out = spell_cells(f"{TYPES}void G(int A, int B, TSlot *P)\n{{\n    {uses};\n}}\n")
    return next(line for line in out.splitlines() if re.match(rf"#define {name}\b", line))


@pytest.mark.parametrize(("cell", "out"), [
    ("Map[A][P->Y]", "MAP_CELL(Map, A, P->Y)"),
    ("Map[A][B]", "MAP_CELL(Map, A, B)"),
    ("Map[A][F(B)]", "MAP_CELL(Map, A, F(B))"),
    ("P->Marks[A][B + 1]", "MAP_CELL(P->Marks, A, B + 1)"),
    ("(Map - 2)[A][B]", "MAP_CELL((Map - 2), A, B)"),
    ("Map[A][Map[B][P->Y]]", "MAP_CELL(Map, A, MAP_CELL(Map, B, P->Y))"),
    ("Grid[A][B]", "FAR_CELL(uint16_t, Grid, A, B, _DX)"),
    ("Grid[Map[A][B]][C]", "FAR_CELL(uint16_t, Grid, MAP_CELL(Map, A, B), C, _CX)"),  # the row needs DX
    ("Grid[A / 2][B]", "FAR_CELL(uint16_t, Grid, A / 2, B, _SI)"),  # and CX
    ("Grid[(uint16_t)A / 2][B]", "FAR_CELL(uint16_t, Grid, (uint16_t)A / 2, B, _DX)"),  # a shift
    ("P->Places[A][B].X", "FAR_CELL(TPlace, P->Places, A, B, _DX).X"),
    ("((int (*)[4])Sizes)[A][B]", "FAR_CELL(int, ((int (*)[4])Sizes), A, B, _DX)"),
    ("Steps[C][A][B + 1]", "FAR_CELL3(int, Steps, C, A, B + 1)"),
    ("Steps[C][A - 1][B]", "(&FAR_CELL3(int, Steps, C, A, B))[-(int)(1 * sizeof((Steps)[0][0]) / sizeof(int))]"),
    ("Steps[C][A][0]", "((int *)(_DX = (A) * sizeof((Steps)[0][0]), (uint8_t *)(Steps)[C] + _DX))[0]"),
])
def test_the_column_comes_first(cell: str, out: str):
    assert spelled(f"A = {cell}") == f"A = {out}"


@pytest.mark.parametrize(("statement", "register"), [
    ("Sums[A][B] = F(B)", "_CX"),  # DX holds half of the value
    ("Sums[A][B] = 0", "_DX"),
    ("P->Places[A][B].Sum = D", "_CX"),
    ("P->Places[A][B].X = D", "_DX"),
    ("LONG_STORE(D, &Sums[A][B])", "_CX"),
    ("D = Sums[A][B]", "_DX"),
])
def test_a_long_to_store_takes_dx(statement: str, register: str):
    assert f", {register})" in spelled(statement)


@pytest.mark.parametrize("cell", [
    "Map[P->X][LAST]", "Map[P->X][0]", "Grid[A][LAST]", "Grid[3][B]",  # nothing to compute
    "Map[A / 2][B / 2]",  # the division needs DX
    "Small[A][B + 1]", "Sizes[A]",  # DI takes the row
    "Small[Facing][3]",
    "Map[A]", "Texts[A][B + 1]", "P->Pairs[A][B + 1]", "Steps[A][B]",  # a row or a string
    "P->Places[A][B].Name", "&P->Places[A][B]", "&Grid[A][B]",  # an address
    "Grid[F(A)][B]",  # a call would lose the register
    "Map[A][_DX]", "Map[A][_CX]",
])
def test_the_rest_stays(cell: str):
    assert spelled(f"A = {cell}") == f"A = {cell}"


@pytest.mark.parametrize(("cell", "out"), [
    ("Small[Facing][B]", "NEAR_CELL(uint8_t, Small, Facing, B, 0)"),
    ("Small[Facing][F(B) - 53]", "NEAR_CELL(uint8_t, Small, Facing, F(B), 53)"),
    ("Histories->Rows[A][B]", "FAR_CELL(int32_t, Histories->Rows, A, B, _DX)"),
    ("Histories->Rows[A % 12][B - 1]", "(&FAR_CELL(int32_t, Histories->Rows, A % 12, B, _SI))[-1]"),
    ("Histories[C].Rows[A][B]", "(*(int32_t *)(_CX = (B) * sizeof(int32_t), _DX = (A) * sizeof((Histories[C].Rows)[0]), "
                                "(uint8_t *)(Histories[C].Rows) + _DX + _CX))"),
])
def test_arrays_without_a_pointer_of_their_own(cell: str, out: str):
    assert spelled(f"A = {cell}") == f"A = {out}"


def test_a_store_to_a_near_table_stays():
    assert spelled("Small[Facing][B] = 1") == "Small[Facing][B] = 1"


def test_macros_follow_their_uses():
    assert macro("AT", "AT(P) = 1") == "#define AT(P) MAP_CELL(Map, (P)->X, (P)->Y)"
    assert macro("FIRST", "FIRST(A, B) = 1; FIRST(A, P->Y) = 1") == "#define FIRST(X, Y) MAP_CELL(Map, X, Y)"
    assert macro("NUMBERED", "NUMBERED(0) = 1; NUMBERED(3) = 1") == "#define NUMBERED(Step) Map[A][Step]"
    assert macro("NAMED", "F(NAMED(Name))") == "#define NAMED(Field) P->Places[A][B].Field"
    assert macro("NAMED", "A = NAMED(X)") == "#define NAMED(Field) FAR_CELL(TPlace, P->Places, A, B, _DX).Field"
    assert macro("CELL", "CELL = 1") == "#define CELL MAP_CELL(Map, A, B)"
    assert macro("WRAPPED", "WRAPPED(A) = 1") == "#define WRAPPED(X) MAP_CELL(Map, X, \\"


def test_the_macros_themselves_stay():
    text = "typedef uint8_t TRow[251];\nextern TRow *NEAR Map;\n#define MAP_CELL(Map, X, Y) Map[X][Y + 1]\n"
    assert spell_cells(text) == text


def test_the_index_comes_first_in_a_table_of_an_enclosing_routine():
    head = "#define ENCLOSING_VALUE(Type, Enclosing, Offset) (*(Type _ss *)((Enclosing) + (Offset)))\n#define NAMES(Frame) ENCLOSING_VALUE(uint8_t *, Frame, -6)\n"
    out = spell_cells(f"{head}void G(int A, uint16_t Enclosing)\n{{\n    A = NAMES(Enclosing)[A];\n    A = NAMES(Enclosing)[2];\n}}\n")
    assert "A = (*(uint8_t *)(_AX = (A) * sizeof(uint8_t), (uint8_t *)(NAMES(Enclosing)) + _AX));" in out
    assert "A = NAMES(Enclosing)[2];" in out
