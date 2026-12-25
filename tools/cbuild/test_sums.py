"""Sums that Borland would rearrange."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.sums import spell_sums  # noqa: E402

DECLARED = """extern uint8_t Short(uint8_t A, int B);
extern int T[9];
extern int Ratings[9];
void F(int A, int B, int32_t L)
{
    int X;
    %s
}
"""


def spelled(statement: str) -> str:
    return spell_sums(DECLARED % statement).split("int X;\n")[1].split("\n")[0].strip()


@pytest.mark.parametrize(("statement", "result"), [
    ("X = A - 1 + B;", "X = UNFOLDED(A - 1) + B;"),
    ("X = A + 1 + 1;", "X = UNFOLDED(A + 1) + 1;"),
    ("X = 24 - A - 2;", "X = UNFOLDED(24 - A) - 2;"),
    ("X = A % 8 + 3;", "X = UNFOLDED(A % 8) + 3;"),
    ("if (A + B >= 0)", "if (UNFOLDED(A + B) >= 0)"),
    ("X = T[A - 1];", "X = T[UNFOLDED(A - 1)];"),
    ("X = (uint8_t)(A + B);", "X = (uint8_t)UNFOLDED(A + B);"),
    ("Short(A + 1, B + 1);", "Short(UNFOLDED(A + 1), B + 1);"),
])
def test_sums_are_computed_as_written(statement: str, result: str):
    assert spelled(statement) == result


@pytest.mark.parametrize("statement", [
    "X = A + B - 1;", "X = 1 - A;", "X = 1 - A + B;", "L = L - 1 + L;", "X = T[2 + 1];", "X = T[A];", "X = ClassCategories[A + 1];",
    "X = UNFOLDED(A - 1) + B;", "X = (uint8_t)(A);",
])
def test_these_stay(statement: str):
    assert spelled(statement) == statement


def test_macros_and_line_numbers():
    text = "#define STEP (A - 1 + A)\nextern int A;\nint G(void)\n{\n    return A - 1 +\n           STEP;\n}\n"
    out = spell_sums(text)
    assert "#define STEP (UNFOLDED(A - 1) + A)" in out and out.count("\n") == text.count("\n")
