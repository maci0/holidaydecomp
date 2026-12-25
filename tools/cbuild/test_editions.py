"""Finding the C routines of another edition in its code."""
from __future__ import annotations

import sys
import zlib
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.editions import TEXT_BASE, by_value, conflicting, in_order, places, spell_texts  # noqa: E402


def test_texts_become_offsets_past_the_segment():
    spelled, literals = spell_texts('F(CODE_TEXT("2\\\\"), CODE_TEXT("a" "b\\351"));')
    assert spelled == f"F(CODE_LITERAL({TEXT_BASE + 1:#x}), CODE_LITERAL({TEXT_BASE + 4:#x}));"
    assert literals == b"\0\x022\\\x03ab\xe9"


def test_constants_are_compared_by_value():
    load = b"\xbf\x04\x00\x0e\x57"  # mov di,4; push cs; push di
    here, there = b"\0\0\0\0\x02ab", b"\0\0\0\0\x02ac"
    assert by_value(load, here) != by_value(load, there)
    assert by_value(load, here) == b"\xbf" + (zlib.crc32(b"\x02ab") & 0xFFFF).to_bytes(2, "little") + b"\x0e\x57"
    assert by_value(load, here[:4]) == load  # past the segment


@pytest.mark.parametrize(("code", "found"), [
    (b"\xc3\x55\x89\xe5\xa1\x34\x12\xc9\xc3", [1]),
    (b"\xc3\x55\x89\xe5\xa1\x34\x12\xc9\xcb", []),  # another return
    (b"\x55\x89\xe5\xa1\x34\x12\xc9\xc3" * 2, [0, 8]),
])
def test_a_routine_is_found_whatever_its_relocated_bytes(code: bytes, found: list[int]):
    assert places(b"\x55\x89\xe5\xa1\0\0\xc9\xc3", {4, 5}, code, 0, len(code)) == found


def test_routines_keep_their_order():
    # routine 1 also stands before routine 0, where the order would lose the longer one
    assert in_order([(0, 10, 40), (1, 0, 5), (1, 50, 55), (2, 42, 45)]) == {0: (10, 40), 1: (50, 55)}
    assert in_order([]) == {}


def test_a_name_stands_for_one_address():
    raw = {1: b"\x55\xc3\x55\xc3\x90\xc3"}
    assert not conflicting([(3, 0, 4)], None, 0, raw)
    assert conflicting([(3, 0, 4), (3, 0, 8)], None, 0, raw)
    assert not conflicting([(0, 1, 0)], (0, 1, 0), 2, raw)
    assert not conflicting([(0, 1, 2)], (0, 1, 0), 2, raw)  # an identical copy
    assert conflicting([(0, 1, 4)], (0, 1, 0), 2, raw)
    assert not conflicting([(0, 2, 0)], (0, 1, 0), 3, {1: b"\x55\xc3\0", 2: b"\x55\xc3"})
    assert conflicting([(1, 1, 0)], (0, 1, 0), 2, raw)  # an import
