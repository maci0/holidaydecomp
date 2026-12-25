"""Returned values as Borland gets them."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.results import spell_results  # noqa: E402


def test_the_last_return_stores_the_result_first():
    text = "int F(int X)\n{\n    int Y;\n    Y = X;\n    return Y + 1;\n}\n"
    assert spell_results(text) == "int F(int X)\n{ int Result;\n    int Y;\n    Y = X;\n    { Result = Y + 1; }\n return Result; }\n"


def test_earlier_returns_leave_at_the_end():
    out = spell_results("uint8_t NEAR F(int X)\n{\n    if (X)\n        return 1;\n    return 0;\n}\n")
    assert out.startswith("uint8_t NEAR F(int X)\n{ uint8_t Result;")
    assert "{ Result = 1; _CX = 0x7800 + 2; goto leave; }" in out and "{ Result = 0; }\n leave: return Result; }" in out


def test_both_arms_at_the_end_need_no_label_twice():
    out = spell_results("int F(int X)\n{\n    if (X) {\n        return 1;\n    } else {\n        return 2;\n    }\n}\n")
    assert out.count("goto leave") == 1 and out.count("leave:") == 1


def test_a_pointer_result_and_a_static_routine():
    assert "{ TNode * Result;" in spell_results("static TNode *F(void)\n{\n    return Head;\n}\n")


@pytest.mark.parametrize("text", [
    "int F(void)\n{\n    int Result;\n    Result = 1;\n    return Result;\n}\n",
    "int F(void)\n{\n    struct { int Result; } L;\n    return L.Result;\n}\n",
    "void *F(void *Self)\n{\n    return Self;\n}\n",
    "void F(void)\n{\n    if (X)\n        return;\n    G();\n}\n",
    "extern int F(void);\n",
])
def test_these_stay(text: str):
    assert spell_results(text) == text


def test_the_lines_stay():
    text = "int F(void)\n{\n    return A &&\n        B; /* return 1; */\n}\nint G(void)\n{\n    return 2;\n}\n"
    out = spell_results(text)
    assert out.count("\n") == text.count("\n") and out.count("Result =") == 2
