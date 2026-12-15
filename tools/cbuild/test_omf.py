"""omf.fixup_targets on a hand-built 16-bit OMF object."""

import struct
import uuid
from pathlib import Path

from omf import fixup_targets

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())


def record(kind: int, body: bytes) -> bytes:
    return bytes([kind]) + struct.pack("<H", len(body) + 1) + body + b"\0"


def name(text: str) -> bytes:
    return bytes([len(text)]) + text.encode()


def test_far_call_fixups_name_their_externals_per_public() -> None:
    code = b"\x9a\0\0\0\0\xcb" + b"\x9a\0\0\0\0\xcb"  # F: call far G; retf   H: call far K; retf
    # FIXUPP: far pointer (type 3) at 1 and at 7, segment-relative, frame = target, target = EXTDEF index
    fix = bytes([0xCC, 0x01, 0x56, 0x01]) + bytes([0xCC, 0x07, 0x56, 0x02])
    raw = b"".join([
        record(0x8C, name("G") + b"\0" + name("K") + b"\0"),
        record(0x90, b"\0\x01" + name("F") + b"\0\0\0" + name("H") + b"\x06\0\0"),
        record(0xA0, b"\x01\0\0" + code),
        record(0x9C, fix),
    ])
    path = ROOT / ".scratch" / f"test-omf-{uuid.uuid4().hex}.obj"
    path.parent.mkdir(exist_ok=True)
    path.write_bytes(raw)
    try:
        assert fixup_targets(path) == {"F": [(1, "G", 3, True)], "H": [(1, "K", 3, True)]}
    finally:
        path.unlink()
