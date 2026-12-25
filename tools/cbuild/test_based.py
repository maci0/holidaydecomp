"""Tables that start at another index than 0."""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.based import spell_based  # noqa: E402


@pytest.mark.parametrize(("text", "result"), [
    ("Ratings[Actor - 1] = 0;", "(Ratings - 1)[Actor] = 0;"),
    ("P->Boards[0].CategoryValues[F(X) - 3]", "(P->Boards[0].CategoryValues - 3)[F(X)]"),
    ("((TCaption *)W->Items)[Index - 1]", "((TCaption *)W->Items - 1)[Index]"),
    ("Ratings[SabotageEvents[I - 1].Kind - 1]", "(Ratings - 1)[(SabotageEvents - 1)[I].Kind]"),
    ("AITaskWords[3][Actor - 2]", "(AITaskWords[3] - 2)[Actor]"),
])
def test_the_table_starts_earlier(text: str, result: str):
    assert spell_based(text) == result


@pytest.mark.parametrize("text", ["Other[Actor - 1]", "Ratings[Actor - 2]", "Ratings[Actor]", "AITaskWords[Actor - 2]", "/* Ratings[Actor - 1] */"])
def test_these_stay(text: str):
    assert spell_based(text) == text


def test_line_numbers():
    text = "#define R Ratings[Actor \\\n- 1]\n"
    assert spell_based(text) == "#define R (Ratings - 1)[Actor\\\n]\n"
