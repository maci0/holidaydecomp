"""Local variables in the order of Delphi's frame."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.locals import spell_locals  # noqa: E402


def body(text: str) -> str:
    return " ".join(spell_locals(text).split())


def test_the_first_variable_is_the_highest():
    out = body("void F(void)\n{\n    int A, B;\n    TPoint C;\n    A = B + C.X;\n}\n")
    assert out == "void F(void) { struct { TPoint C; int B, A; } L; L.A = L.B + L.C.X; }"


@pytest.mark.parametrize(("declarations", "fields"), [
    ("uint8_t A; int B;", "int B; uint8_t Pad1; uint8_t A;"),  # a word is at an even offset
    ("uint8_t A, B; int C;", "int C; uint8_t B, A;"),
    ("uint8_t A;", "uint8_t Pad1; uint8_t A;"),  # so is the whole frame's end
    ("int A; uint8_t B[13]; int C;", "int C; uint8_t B[13]; uint8_t Pad1; int A;"),  # and the start of an array
    ("uint8_t A, B[3]; int C;", "int C; uint8_t B[3], A;"),
    ("uint8_t A, B[4];", "uint8_t B[4]; uint8_t Pad1; uint8_t A;"),
])
def test_bytes_delphi_skips(declarations: str, fields: str):
    assert f"{{ {fields} }} L;" in body(f"void F(void)\n{{\n    {declarations}\n    G();\n}}\n")


def test_lines_keep_their_numbers():
    text = "void F(void)\n{\n    int A;\n    int B;\n    A = B;\n}\nint G;\n"
    assert spell_locals(text).count("\n") == text.count("\n")


def test_members_and_other_routines_keep_their_names():
    out = body("void F(void)\n{\n    int X;\n    P->X = X + Q.X;\n}\nvoid G(int X)\n{\n    H(X);\n}\n")
    assert "P->X = L.X + Q.X;" in out and "H(X);" in out


def test_a_macro_that_names_a_variable_gets_a_variant():
    out = spell_locals("#define CELL Map[X][Y]\nvoid F(int Y)\n{\n    int X;\n    X = CELL;\n}\nvoid G(int X, int Y)\n{\n    H(CELL);\n}\n")
    assert "#define CELL Map[X][Y]\n" in out and "#define L1_CELL Map[L.X][Y]" in out
    assert "L.X = L1_CELL;" in out and "H(CELL);" in out


@pytest.mark.parametrize("text", [
    "void F(void)\n{\n    struct {\n        int A;\n    } L;\n    L.A = 1;\n}\n",
    "void F(void)\n{\n    int A;\n    if (A) {\n        int B;\n        B = A;\n    }\n}\n",
    "void F(int A)\n{\n    G(A);\n}\n",
    "extern int A;\n",
])
def test_these_stay(text: str):
    assert spell_locals(text) == text


def test_a_record_of_an_odd_size_starts_at_an_even_offset():
    record = "typedef struct {\n    int A;\n    uint8_t B, C, D;\n} TOdd;\ntypedef struct {\n    int A;\n    uint8_t B, C;\n} TEven;\n"
    out = body(record + "void F(void)\n{\n    int A;\n    TOdd B;\n    TEven C;\n    G();\n}\n")
    assert "{ TEven C; TOdd B; uint8_t Pad1; int A; } L;" in out
