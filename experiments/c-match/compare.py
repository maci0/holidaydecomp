"""Compare C-compiled functions with the Delphi 1 reference bytes.

    compare.py OBJ [--show]

Reads code and public symbols from an OMF object, cuts each function at the
next public, and compares it with the reference procedure named in TARGETS.
A far call's 4 operand bytes are relocated in both images, so they are masked.
"""

import struct
import sys
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path.insert(0, str(ROOT / "tools"))

import capstone  # noqa: E402
from decompile import ORIGINAL, logical_segment_bytes  # noqa: E402
from rebrew.formats.ne_analysis import NeImage  # noqa: E402

LEDATA, LEDATA32, PUBDEF, PUBDEF32 = 0xA0, 0xA1, 0x90, 0x91
FAR_CALL = 0x9A
# Watcom upper-cases __pascal names; value is (NE segment, offset, size).
TARGETS = {
    "GETCALENDARDAY": (6, 0x0382, 21),
    "GETCALENDARMONTH": (6, 0x0397, 21),
    "GETCALENDARYEAR": (6, 0x03AC, 21),
    "GETBYTEBUFFERCOUNT": (6, 0x0C01, 23),
    "CLEARBYTEBUFFER": (6, 0x0C18, 17),
    "ISVALIDPACKEDMAPPOINT": (6, 0x1FC2, 25),
    "GETOPPOSITECARDINALDIRECTION": (22, 0x4BEA, 28),
    "PROJECTOVERVIEWPIXELX": (23, 0x0422, 33),
    "PROJECTOVERVIEWPIXELY": (23, 0x0443, 28),
    "PACKEDMAPPOSITIONSEQUAL": (20, 0x0002, 36),
}


def _index(data: bytes, pos: int) -> tuple[int, int]:
    if data[pos] & 0x80:
        return ((data[pos] & 0x7F) << 8) | data[pos + 1], pos + 2
    return data[pos], pos + 1


def read_omf(path: Path) -> dict[str, bytes]:
    """Return {public name: code bytes} for every public in a 16-bit OMF object."""
    raw = path.read_bytes()
    code: dict[int, bytearray] = {}
    publics: list[tuple[int, int, str]] = []
    pos = 0
    while pos < len(raw):
        kind, length = raw[pos], struct.unpack_from("<H", raw, pos + 1)[0]
        body = raw[pos + 3:pos + 2 + length]  # drop checksum
        pos += 3 + length
        if kind == LEDATA:
            seg, p = _index(body, 0)
            offset = struct.unpack_from("<H", body, p)[0]
            buf = code.setdefault(seg, bytearray())
            data = body[p + 2:]
            buf[len(buf):] = bytes(max(0, offset + len(data) - len(buf)))
            buf[offset:offset + len(data)] = data
        elif kind == PUBDEF:
            _, p = _index(body, 0)
            seg, p = _index(body, p)
            if seg == 0:
                p += 2
            while p < len(body):
                name = body[p + 1:p + 1 + body[p]].decode()
                p += 1 + body[p]
                offset = struct.unpack_from("<H", body, p)[0]
                _, p = _index(body, p + 2)
                publics.append((seg, offset, name))
        elif kind in (LEDATA32, PUBDEF32):
            raise ValueError("32-bit OMF record; compile 16-bit")
    out = {}
    publics.sort()
    for i, (seg, offset, name) in enumerate(publics):
        end = publics[i + 1][1] if i + 1 < len(publics) and publics[i + 1][0] == seg else len(code[seg])
        out[name] = bytes(code[seg][offset:end])
    return out


def mask_far_calls(code: bytes) -> bytes:
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    out = bytearray(code)
    for ins in md.disasm(code, 0):
        if ins.bytes[0] == FAR_CALL:
            out[ins.address + 1:ins.address + 5] = b"\0\0\0\0"
    return bytes(out)


def listing(code: bytes) -> list[str]:
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    return [f"{i.bytes.hex():<14} {i.mnemonic} {i.op_str}" for i in md.disasm(code, 0)]


def main() -> int:
    """A public NAME_Vn is variant n of TARGETS[NAME]; a target counts as exact if any variant is."""
    image = NeImage(ORIGINAL)
    candidates = read_omf(Path(sys.argv[1]))
    show = "--show" in sys.argv
    exact = set()
    for cname, code in sorted(candidates.items()):
        name = cname.split("_V")[0]
        if name not in TARGETS:
            continue
        seg, offset, size = TARGETS[name]
        want = mask_far_calls(logical_segment_bytes(image, seg)[offset:offset + size])
        got = mask_far_calls(code)
        prefix = next((i for i, (a, b) in enumerate(zip(want, got)) if a != b), min(len(want), len(got)))
        if want == got:
            exact.add(name)
        print(f"{cname:32} {'EXACT' if want == got else 'diff '} delphi {len(want):3} c {len(got):3}"
              f" same-prefix-bytes {prefix:3} positional {sum(a == b for a, b in zip(want, got))}")
        if show and want != got:
            for left, right in zip(listing(want) + [""] * 40, listing(got) + [""] * 40):
                if left or right:
                    print(f"    {left:42} | {right}")
    print(f"exact {len(exact)}/{len(TARGETS)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
