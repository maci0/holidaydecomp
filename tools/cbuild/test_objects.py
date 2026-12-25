"""Objects passed as Delphi passes them."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.objects import spell_objects  # noqa: E402

DECLARED = """typedef uint32_t TObject;
typedef struct { TImage *Image; TObject Any; } TForm;
typedef void (*TDraw)(TObject C, int X);
extern void Refresh(TObject C);
extern void Draw(void *C, int X);
extern TForm *NEAR Form;
#define IMAGE Form->Image
#define DRAW(Item) VMT_METHOD(TDraw, (Item)->Control, 8)
void F(TObject Sender, TForm *Self)
{
    %s
}
"""


def spelled(statement: str) -> str:
    return spell_objects(DECLARED % statement).split("{\n    ")[1].split("\n}")[0]


@pytest.mark.parametrize(("statement", "result"), [
    ("Refresh(Self->Image);", "Refresh(*(TObject *)&Self->Image);"),
    ("Refresh(IMAGE);", "Refresh(*(TObject *)&IMAGE);"),
    ("Refresh(Form);", "Refresh(*(TObject NEAR *)&Form);"),
    ("VMT_METHOD(TDraw, Self, 8)(Self->Image, 1);", "VMT_METHOD(TDraw, Self, 8)(*(TObject *)&Self->Image, 1);"),
    ("DRAW (Self)(Self->Image, 1);", "DRAW (Self)(*(TObject *)&Self->Image, 1);"),
    ("Draw(Sender, 1);", "Draw(*(void * *)&Sender, 1);"),
])
def test_a_variable_of_another_type_is_read_as_the_parameter(statement: str, result: str):
    assert spelled(statement) == result


@pytest.mark.parametrize("statement", [
    "Refresh(Sender);", "Refresh(Self->Any);", "Refresh(0);", "Refresh(Make(1));", "Refresh(&Self->Image);", "Refresh((TObject)Self);", "Draw(Self, 1);",
])
def test_these_stay(statement: str):
    assert spelled(statement) == statement
