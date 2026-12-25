"""`switch` statements as Borland gets them."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.cases import Types, edition, spell_cases, uses_table  # noqa: E402

BYTES = "uint8_t Kind;\n"


def squeezed(text: str) -> str:
    return " ".join(text.replace(";", "; ").split())


def test_the_selector_is_loaded_once_and_compared_in_turn():
    text = BYTES + "void F(void)\n{\n    switch (Kind) {\n    case 7:\n    case 'A':\n        G();\n        break;\n    case 2:\n        return;\n    default:\n        H();\n    }\n}\n"
    out = spell_cases(text)
    assert out.count("\n") == text.count("\n")
    assert squeezed(out) == ("uint8_t Kind; void F(void) { { _AL = Kind; if (_AL == 7 || _AL == 'A') { G(); } "
                             "else if (_AL == 2) { return; } else { H(); } } }")


def test_nested_switches_and_macros_keep_their_lines():
    text = ("uint16_t A, B;\n#define PICK(X) \\\n    switch (A) { \\\n    case X: \\\n        switch (B) { \\\n        case 1: \\\n            F(); \\\n"
            "            break; \\\n        } \\\n        break; \\\n    case 3: \\\n        G(); \\\n    }\nint C;\n").replace("case X", "case 9")
    out = spell_cases(text)
    assert out.count("\\\n") == text.count("\\\n") and out.count("\n") == text.count("\n")
    assert "switch" not in out and "_AX = B; if (_AX == 1)" in squeezed(out.replace("\\", " "))


@pytest.mark.parametrize("body", [
    "case 1: F(); case 2: G(); break;",
    "case 1: if (A) break; F(); break; case 2: G(); break;",
    "default: F(); break; case 1: G(); break;",
    "case 0: F(); break;",
    "case 5: break;",
    "case 1: F(); break; case 2: case 3: case 4: case 5: G(); break;",
])
def test_these_stay_borlands(body: str):
    text = BYTES + f"void F(void) {{ switch (Kind) {{ {body} }} }}"
    assert spell_cases(text) == text


def test_a_loop_in_an_arm_may_break():
    out = spell_cases(BYTES + "void F(void) { switch (Kind) { case 1: while (A) { if (B) break; } break; case 2: G(); break; } }")
    assert "if (_AL == 1) { while (A) { if (B) break; } }" in squeezed(out)


def test_jump_tables_need_five_labels_and_half_the_range():
    assert uses_table([1, 2, 3, 4, 5]) and uses_table([0, 2, 4, 6, 9])
    assert not uses_table([1, 2, 3, 4]) and not uses_table([0, 2, 4, 6, 10])


def test_widths_come_from_the_types():
    text = ("typedef uint8_t TRow[256];\nextern TRow *NEAR Map;\ntypedef struct {\n    uint16_t Kind;\n    struct {\n        uint8_t Low;\n    } Part;\n} TSlot;\n"
            "extern TSlot *NEAR Slots;\n#define SLOT Slots[Index]\n#define CELL(M, X) (M)[X][0]\n#define LOCAL Mode\n"
            "void F(uint8_t Kind, uint16_t *Key)\n{\n    TSlot *With;\n    int Mode;\n    G();\n}\n")
    types, at = Types(text), text.index("G();")
    for selector, register in {
            "Kind": "_AL", "*Key": "_AX", "SLOT.Kind": "_AX", "With->Part.Low": "_AL", "Map[1][2]": "_AL", "CELL(Map, 3)": "_AL",
            "LOCAL": "_AX", "Kind - 1": "_AX", "(uint8_t)Unknown": "_AL", "Unknown": None}.items():
        assert types.register(selector, at) == register, selector


def test_a_block_has_its_own_variables():
    text = "void F(void)\n{\n    uint16_t With;\n    G();\n    {\n        uint8_t With;\n        H();\n    }\n    I();\n}\n"
    types = Types(text)
    assert [types.register("With", text.index(call)) for call in ("G();", "H();", "I();")] == ["_AX", "_AL", "_AX"]


def test_a_type_knows_its_subscripts():
    types = Types("extern int A, *B, C[8][4];\n")
    assert types.levels == {"A": 0, "B": 1, "C": 2}


def test_an_unknown_width_asks_for_a_cast():
    with pytest.raises(ValueError, match="cast it"):
        spell_cases("void F(void) { switch (X) { case 1: F(); break; case 2: G(); break; } }")


def test_edition_decides_english_only():
    text = "#ifdef ENGLISH\na\n#else\nb\n#ifdef OTHER\nc\n#endif\n#endif\n#ifndef OTHER\nd\n#endif\n"
    assert edition(text, ()) == "\n\n\nb\n#ifdef OTHER\nc\n#endif\n\n#ifndef OTHER\nd\n#endif\n"
    assert edition(text, ("ENGLISH",)) == "\na\n\n\n\n\n\n\n#ifndef OTHER\nd\n#endif\n"


def test_a_range_is_two_comparisons():
    text = BYTES + "int Mode;\nvoid F(void) { switch (Kind) { case 'A' ... 'Z': F(); break; case 7: case 1 ... 2: G(); break; } }"
    assert "if (_AL >= 'A' && _AL <= 'Z') { F(); } else if (_AL == 7 || (_AL >= 1 && _AL <= 2)) { G(); }" in squeezed(spell_cases(text))
    assert "if ((int)_AX >= 0 && (int)_AX <= 9)" in spell_cases("int Mode;\nvoid F(void) { switch (Mode) { case 0 ... 9: F(); break; } }")


def test_a_call_with_a_cast_declares_nothing():
    types = Types("typedef struct { int Low; } TList;\nvoid F(TList *Self)\n{\n    Draw(*(void **)&C, Self);\n    G();\n}\n")
    assert types.of("Self->Low", len(types.blank) - 5) == "int"


def test_an_edition_decides_joined_conditions():
    text = "#if defined(SPLICE) && defined(HD)\nA\n#else\nB\n#endif\n#if defined(HD) && !defined(ENGLISH)\nC\n#endif\n#ifndef HD\nD\n#endif\n#if X > 1\nE\n#endif\n"
    german, hd = edition(text, ("SPLICE",)), edition(text, ("SPLICE", "HD", "ENGLISH"))
    assert german.split() == "B D #if X > 1 E #endif".split()
    assert hd.split() == "#if defined(SPLICE) && defined(HD) A #else B #endif #if X > 1 E #endif".split()  # SPLICE is the compiler's
    assert german.count("\n") == hd.count("\n") == text.count("\n")
