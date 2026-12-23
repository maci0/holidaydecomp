"""delphify.py: BX becomes DI only where BX addresses memory."""

import sys
from pathlib import Path

import capstone

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cbuild.delphify import AX_IMM8, _rename_bx, _tables  # noqa: E402


def rename(code: str) -> str:
    raw = bytearray.fromhex(code)
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    md.detail = True
    _rename_bx(raw, 0, len(raw), md)
    return raw.hex()


def test_bx_base_register_becomes_di() -> None:
    assert rename("8bd88b07") == "8bf88b05"  # mov bx,ax; mov ax,[bx] -> mov di,ax; mov ax,[di]


def test_bx_holding_a_value_stays() -> None:
    assert rename("8bda8956fe03c3") == "8bda8956fe03c3"  # mov bx,dx; mov [bp-2],dx; add ax,bx


def test_jump_table_offsets_are_found() -> None:
    assert _tables(bytes.fromhex("89c3d1e32effa73412c3")) == {0x1234}


def test_small_constants_use_the_accumulator_forms() -> None:
    assert {modrm >> 3 & 7: code for modrm, code in AX_IMM8.items()} == {0: 0x05, 4: 0x25, 5: 0x2D, 7: 0x3D}  # add, and, sub, cmp
