"""Counted loops as Borland gets them."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.loops import spell_out  # noqa: E402


def test_constant_bounds_need_no_test_before_the_loop():
    assert spell_out("for (I = 1; I <= LAST_ROW - 1; I++) {\n    F(I);\n}\n") == "for (I = 1;; I++) {\n    F(I);\nif (I == LAST_ROW - 1) break; }\n"
    assert spell_out("for (I = 9; I >= 0; I--) { F(I); }") == "for (I = 9;; I--) { F(I); if (I == 0) break; }"


def test_other_bounds_are_tested_once():
    assert spell_out("if (A) for (L.X = 0; L.X <= L.Last; L.X++) { F(); } else G();") == (
        "if (A) { L.X = 0; if (L.X <= L.Last) for (;; L.X++) { F(); if (L.X == L.Last) break; } } else G();")


def test_nested_loops_and_macros_keep_their_lines():
    text = "#define FILL(Start) \\\n    for (X = 0; X <= 3; \\\n         X++) { \\\n        for (Z = Start; Z <= 5; Z++) { S; } \\\n    }\nint a;\n"
    out = spell_out(text)
    assert out.count("\\\n") == text.count("\\\n") and out.count("\n") == text.count("\n")
    assert "for (X = 0;; X++) {" in out and "{ Z = Start; if (Z <= 5) for (;; Z++) { S; if (Z == 5) break; } }" in out


@pytest.mark.parametrize("text", [
    "for (P = Head; P != 0; P = P->Next) { F(P); }",
    "for (I = 0; I <= 9 && !Found; I++) { F(I); }",
    "for (I = 0; I < 9; I++) { F(I); }",
    "/* for (I = 0; I <= 9; I++) { } */",
    "for (I = 1;; I++) { if (I == 9) break; }",
])
def test_other_loops_stay(text):
    assert spell_out(text) == text


def test_brackets_in_comments_and_strings_do_not_close_a_loop():
    assert spell_out("for (I = 1; I <= 2; I++) { /* } */ F(\"}\", '}'); }") == "for (I = 1;; I++) { /* } */ F(\"}\", '}'); if (I == 2) break; }"


def test_a_counted_loop_needs_braces():
    with pytest.raises(ValueError, match="needs braces"):
        spell_out("for (I = 1; I <= 2; I++) F(I);")
