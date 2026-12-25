"""Operands of 16-bit arithmetic as Borland gets them."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.operands import spell_operands  # noqa: E402

TYPES = """typedef uint8_t TRow[256];
typedef struct { int X, Y; uint16_t Tile; uint8_t Kind; } TSlot;
extern TRow *NEAR Map;
extern TSlot *NEAR Slots;
extern int NEAR Bounds[8][4];
extern int32_t NEAR Total;
extern int F(int X);
#define SLOT Slots[Index]
#define LAST 7
#define SUM(P) A + (P)->X
"""


LONGS = TYPES + """extern int32_t L2(void);
extern int32_t *NEAR Longs;
"""


def spelled(expression: str, types: str = TYPES) -> str:
    text = f"{types}void G(int A, int B, uint8_t C, uint16_t Index, TSlot *P)\n{{\n    A = {expression};\n}}\n"
    out = spell_operands(text)
    assert out.count("\n") == text.count("\n")
    return out[out.index("    A = ") + 8:out.rindex(";")]


@pytest.mark.parametrize(("expression", "out"), [
    ("A + SLOT.X", "RIGHT_FIRST(_DX, A, +, SLOT.X)"),
    ("A - C", "RIGHT_FIRST(_DX, A, -, C)"),
    ("A - B * 9", "RIGHT_FIRST(_DX, A, -, B * 9)"),
    ("A + F(B)", "RIGHT_FIRST(_DX, A, +, F(B))"),
    ("A * SLOT.Tile", "WORD_RIGHT_FIRST(_DX, A, *, SLOT.Tile)"),
    ("Map[A][B] - SLOT.X", "RIGHT_FIRST(_CX, Map[A][B], -, SLOT.X)"),  # the left operand needs DX
    ("A % 32 + B * 9", "RIGHT_FIRST(_SI, A % 32, +, B * 9)"),  # and a division CX
    ("A / C", "RIGHT_FIRST(_CX, A, /, C)"),
    ("SLOT.X > SLOT.Y", "RIGHT_FIRST(_DX, SLOT.X, >, SLOT.Y)"),
    ("A - B * 9 - SLOT.X", "RIGHT_FIRST(_CX, RIGHT_FIRST(_DX, A, -, B * 9), -, SLOT.X)"),
    ("F(A - SLOT.X)", "F(RIGHT_FIRST(_DX, A, -, SLOT.X))"),
    ("F(A) + SLOT.X", "WORD_SUM(SLOT.X, F(A))"),  # a routine keeps no register, so on the stack
    ("F(A) % SLOT.X", "INT_REMAINDER(SLOT.X, F(A))"),
    ("Map[A][B] - SLOT.X - SLOT.Y - P[A].X", "WORD_DIFFERENCE(P[A].X, RIGHT_FIRST(_SI, RIGHT_FIRST(_CX, Map[A][B], -, SLOT.X), -, SLOT.Y))"),
])
def test_a_computed_right_operand_comes_first(expression: str, out: str):
    assert spelled(expression) == out


@pytest.mark.parametrize("expression", [
    "A + 5", "A - LAST * 2", "SLOT.X - LAST",  # constants
    "SLOT.X + B", "A - P->X", "A + Slots->X", "A + Bounds[3][1]", "A + Bounds[Index][1]",  # in memory
    "A < B * 9", "C == SLOT.Kind",  # compared the other way round, or as bytes
    "P + SLOT.X", "Longs + A",  # pointers
    "B - SUM(P)",  # a macro without brackets
    "A + _DX", "_DX - SLOT.X",
])
def test_these_stay(expression: str):
    assert spelled(expression) == expression


@pytest.mark.parametrize(("expression", "out"), [
    ("Total + SLOT.X", "LONG_SUM(SLOT.X, Total)"),
    ("A + Total", "LONG_SUM(Total, A)"),
    ("Total - (int32_t)A", "LONG_DIFFERENCE((int32_t)A, Total)"),
    ("Total * 3L", "LONG_PRODUCT(3L, Total)"),
    ("L2() + L2()", "LONG_SUM(L2(), L2())"),
    ("(uint32_t)A * Total", "LONG_PRODUCT(Total, (uint32_t)A)"),
    ("(Longs[A] + 1) / 5", "LONG_QUOTIENT(5, (LONG_SUM(1, Longs[A])))"),
    ("Longs[A] * 3 / 5", "LONG_PRODUCT(3, Longs[A]) / 5"),  # Borland leaves a product in place
    ("L2() > L2()", "LONG_GREATER(L2(), L2())"),
])
def test_with_32_bits_the_right_operand_goes_on_the_stack(expression: str, out: str):
    assert spelled(expression, LONGS) == out


def test_a_macro_may_break_its_line_after_the_operator():
    out = spell_operands(LONGS + "#define PART(A) ((int32_t)(A) / \\\n (Longs[A] - 1))\nvoid G(int A) { Total = PART(A); }\n")
    assert "#define PART(A) (LONG_QUOTIENT(\\\n (LONG_DIFFERENCE(1, Longs[A])), (int32_t)(A)))\n" in out


@pytest.mark.parametrize("expression", [
    "Total > Longs[A]", "L2() > Total", "L2() > 5", "Total == Total",  # compared in place
])
def test_these_32_bit_comparisons_stay(expression: str):
    assert spelled(expression, LONGS) == expression


def test_a_row_that_needs_a_register_leaves_one_less():
    grid = TYPES + "extern int (*NEAR Grid)[9];\n"
    assert spelled("Grid[A][B] - SLOT.X", grid) == "RIGHT_FIRST(_CX, Grid[A][B], -, SLOT.X)"
    assert spelled("Grid[Bounds[A][B]][C] - SLOT.X", grid) == "RIGHT_FIRST(_SI, Grid[Bounds[A][B]][C], -, SLOT.X)"


def test_macros_take_their_types_from_the_first_use():
    text = TYPES + "#define NEXT(I, Step) (Slots[I].X + Steps[Step].X * 2)\n#define PLUS(V) (A + V)\n" \
        "void G(int A, uint8_t I, uint8_t D) { TSlot *Steps; A = NEXT(I, D); A = PLUS(I); }\n"
    out = spell_operands(text)
    assert "#define NEXT(I, Step) (RIGHT_FIRST(_DX, Slots[I].X, +, Steps[Step].X * 2))\n#define PLUS(V) (A + V)\n" in out


@pytest.mark.parametrize(("expression", "out"), [
    ("A < P->X", "(int)(_AX = A, _AX) < P->X"),
    ("Index == P->Tile", "(_AX = Index, _AX) == P->Tile"),
    ("C == P->Kind", "C == P->Kind"),
    ("LAST < P->X", "LAST < P->X"),
    ("P->X < A", "P->X < A"),
])
def test_a_variable_is_loaded_before_a_field_behind_a_pointer(expression: str, out: str):
    assert spelled(expression) == out
