import pytest

from build_holiuvbe import (
    INDENT, UV_INSTALL_PATCHES, add_farcall_coment, extdef_names, omf_records, patch_uv_install,
    to_wasm_source,
)


def record(kind: int, body: bytes) -> bytes:
    rec = bytes([kind]) + (len(body) + 1).to_bytes(2, "little") + body
    return rec + bytes([-sum(rec) & 0xFF])


def test_extdef_names_and_farcall_coment_before_first_ledata():
    obj = record(0x80, b"\x01x") + record(0x8C, b"\x03FOO\x00\x03BAR\x00") + record(0xA0, b"\x01\x00\x00")
    assert extdef_names(obj) == ["FOO", "BAR"]
    out = add_farcall_coment(obj)
    assert [k for _, k, _ in omf_records(out)] == [0x80, 0x8C, 0x88, 0xA0]
    coment = out[len(obj) - 7:len(obj) - 7 + 8]
    assert coment[3:7] == b"\x80\xfeO\x01" and sum(coment) & 0xFF == 0


def test_truncated_omf_is_rejected():
    with pytest.raises(ValueError):
        omf_records(b"\x8c\x10\x00abc")


def test_to_wasm_source_orders_externs_and_fixes_encodings():
    asm = "\n".join([
        "                EXTRN   BAR :BYTE", "                EXTRN   FOO :BYTE",
        "_TEXT           SEGMENT WORD PUBLIC 'CODE'",
        "L1:             cmp     ax,0010H", "                mov     bx,0fffeH", "                push    0100H",
    ])
    out = to_wasm_source(asm, ["FOO", "BAR"]).split("\n")
    assert out[0].split()[1] == "FOO" and out[1].split()[1] == "BAR"
    assert "USE16 'CODE'" in out[2]
    assert out[3] == "L1:             db 03dH,010H,000H"
    assert out[4].endswith("bx,-2") and out[5].endswith("push    0100H")


def test_patch_uv_install_requires_each_block_once():
    asm = "".join(old for old, _ in UV_INSTALL_PATCHES)
    assert patch_uv_install(asm) == "".join(new for _, new in UV_INSTALL_PATCHES)
    with pytest.raises(ValueError):
        patch_uv_install(asm + UV_INSTALL_PATCHES[0][0])
    with pytest.raises(ValueError):
        patch_uv_install(INDENT + "nop\n")
