"""reach.py: which forward jumps Delphi leaves short."""

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.reach import widen  # noqa: E402

NOP = b"\x90"


def listing(jump: str) -> str:
    return f"F\tproc\tfar\n\t{jump}\t@1@2\n@1@2:\n\tret\t\nF\tendp\n"


@pytest.mark.parametrize(("op", "code", "reach"), [("je", 0x74, 124), ("jmp", 0xEB, 126)])
def test_only_jumps_past_delphis_reach_become_long(op: str, code: int, reach: int) -> None:
    def assembled(distance: int) -> dict[str, bytes]:
        return {"F": bytes([code, distance]) + NOP * distance + b"\xc3"}
    assert widen(listing(op), assembled(reach)) is None
    longer = widen(listing(op), assembled(reach + 1))
    assert longer is not None and "\tjmp\tnear ptr @1@2" in longer
    assert ("\tjne\tshort @over@1" in longer) == (op == "je")


def test_a_long_conditional_jump_counts_as_one() -> None:
    asm = "F\tproc\tfar\n\tje\t@1@2\n\tjmp\t@1@2\n@1@2:\n\tret\t\nF\tendp\n"
    code = b"\x75\x03\xe9\x81\x00" + b"\xeb\x7f" + NOP * 127 + b"\xc3"  # jne over; jmp far target; jmp short target
    longer = widen(asm, {"F": code})
    assert longer is not None and longer.splitlines()[1:3] == ["\tje\t@1@2", "\tjmp\tnear ptr @1@2"]


def test_backward_jumps_keep_the_full_range() -> None:
    asm = "F\tproc\tfar\n@1@2:\n\tjne\t@1@2\n\tret\t\nF\tendp\n"
    assert widen(asm, {"F": NOP * 126 + b"\x75\x80\xc3"}) is None


def test_a_listing_that_does_not_fit_the_object_is_an_error() -> None:
    with pytest.raises(ValueError, match="was assembled as"):
        widen(listing("je"), {"F": b"\x7c\x00\xc3"})


def test_methods_are_widened_too() -> None:
    asm = listing("jmp").replace("F\t", "T@F\t")
    assert widen(asm, {"T@F": bytes([0xEB, 127]) + NOP * 127 + b"\xc3"}) is not None
