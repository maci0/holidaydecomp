"""The arms of `if` and `switch` as Borland gets them."""
from __future__ import annotations

import re
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.arms import spell_arms  # noqa: E402

MARK = re.compile(r"_CX = 0x7000 \+ \d+;")


def marked(text: str) -> str:
    out = spell_arms(text)
    numbers = MARK.findall(out)
    assert len(set(numbers)) == len(numbers)
    return MARK.sub("#;", out)


@pytest.mark.parametrize(("text", "expected"), [
    ("{ if (A) { F(); } else { F(); } }", "{ if (A) { F(); #; } else { F(); } }"),
    ("{ if (A) F(); else G(); }", "{ if (A) { F(); #; } else G(); }"),
    ("{ if (A) F(); else if (B) F(); else G(); }", "{ if (A) { F(); #; } else if (B) { F(); #; } else G(); }"),
    ("{ if (A) for (;;) { F(); } else G(); }", "{ if (A) { for (;;) { F(); } #;} else G(); }"),
    ("{ if (A) { } G(); }", "{ if (A) { #; } G(); }"),
    ("{ if (A) return; G(); }", "{ if (A) { #; return; } G(); }"),
])
def test_an_arm_of_an_if(text: str, expected: str):
    assert re.sub(r"\s+", "", marked(text)) == re.sub(r"\s+", "", expected)


@pytest.mark.parametrize("text", [
    "{ if (A) F(); G(); }",
    "{ if (A) { F(); } G(); }",
    "{ if (A) { F(); return 1; } else G(); }",
    "{ if (A) return 1; else G(); }",
    "{ while (A) { if (B) break; F(); } }",
    "/* if (A) F(); else G(); */",
])
def test_these_stay(text: str):
    assert spell_arms(text) == text


def test_the_arms_of_a_switch():
    text = "{ switch (K) { case 1: F(); break; case 2: { F(); break; } case 3: break; default: F(); } }"
    assert marked(text) == "{ switch (K) { case 1: F(); #; break; case 2: { F(); break; } case 3: #; break; default: F(); } }"


def test_an_empty_first_arm_and_one_that_ends_in_a_switch_stay():
    assert spell_arms("{ switch (K) { case 0: break; case 1: return; } }") == "{ switch (K) { case 0: break; case 1: return; } }"
    text = "{ if (A) { switch (K) { case 1: return; } } else F(); }"
    assert spell_arms(text) == text


def test_a_macro_keeps_its_lines_and_an_unfinished_one_its_text():
    text = "#define SHOW(X) \\\n    if (X) \\\n        F(X); \\\n    else \\\n        G(X)\n#define WHEN(X) if (X) F(X)\nint a;\n"
    out = marked(text)
    assert out.count("\n") == text.count("\n") and "{ F(X); #; }" in out and "#define WHEN(X) if (X) F(X)\n" in out


def test_the_crowded_routine_marks_no_case_arms():
    body = "(int A)\n{\n    switch (A) { case 1: if (B) F(); else G(); break; case 2: H(); break; }\n}\n"
    assert marked("void AdvanceActorEventState" + body).count("#;") == 1
    assert marked("void Other" + body).count("#;") == 3
