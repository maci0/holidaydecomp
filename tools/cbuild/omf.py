"""Read 16-bit OMF objects: code per public symbol and relocated byte positions."""

import re
import struct
from pathlib import Path

import capstone

LEDATA, LEDATA32, PUBDEF, PUBDEF32, FIXUPP = 0xA0, 0xA1, 0x90, 0x91, 0x9C
# FIXUPP location type -> bytes patched: low byte, offset, base, far pointer, high byte, loader offset.
FIXUP_WIDTH = {0: 1, 1: 2, 2: 2, 3: 4, 4: 1, 5: 2}
FRAME_NONE = 3
FAR_CALL = 0x9A
def index_field(data: bytes, pos: int) -> tuple[int, int]:
    if data[pos] & 0x80:
        return ((data[pos] & 0x7F) << 8) | data[pos + 1], pos + 2
    return data[pos], pos + 1


def _fixup_positions(body: bytes, base: int) -> list[int]:
    """Byte positions (segment offsets) patched by one FIXUPP record."""
    out, p = [], 0
    while p < len(body):
        b = body[p]
        if not b & 0x80:  # THREAD subrecord: frame threads with method >= 3 carry no index
            p += 1
            if not (b & 0x40 and (b >> 2) & 7 >= FRAME_NONE):
                _, p = index_field(body, p)
            continue
        where = base + (((b & 3) << 8) | body[p + 1])
        out.extend(range(where, where + FIXUP_WIDTH[(b >> 2) & 0xF]))
        fixdat = body[p + 2]
        p += 3
        if not fixdat & 0x80 and (fixdat >> 4) & 7 < FRAME_NONE:
            _, p = index_field(body, p)
        if not fixdat & 0x08:
            _, p = index_field(body, p)
        if not fixdat & 0x04:
            p += 2
    return out


LEADING = ""  # the name of the code before an object's first routine: that routine's jump tables


def read_omf(path: Path, leading: bool = False) -> dict[str, tuple[bytes, set[int], int]]:
    """Return {public name: (code bytes, relocated positions, segment offset)} for a 16-bit OMF object, with leading
    also {LEADING: ...} where code precedes the first public."""
    raw = path.read_bytes()
    code: dict[int, bytearray] = {}
    relocated: dict[int, set[int]] = {}
    last = (0, 0)
    publics: list[tuple[int, int, str]] = []
    pos = 0
    while pos < len(raw):
        kind, length = raw[pos], struct.unpack_from("<H", raw, pos + 1)[0]
        body = raw[pos + 3:pos + 2 + length]  # drop checksum
        pos += 3 + length
        if kind == LEDATA:
            seg, p = index_field(body, 0)
            offset = struct.unpack_from("<H", body, p)[0]
            buf = code.setdefault(seg, bytearray())
            data = body[p + 2:]
            buf[len(buf):] = bytes(max(0, offset + len(data) - len(buf)))
            buf[offset:offset + len(data)] = data
            last = (seg, offset)
        elif kind == FIXUPP:
            relocated.setdefault(last[0], set()).update(_fixup_positions(body, last[1]))
        elif kind == PUBDEF:
            _, p = index_field(body, 0)
            seg, p = index_field(body, p)
            if seg == 0:
                p += 2
            while p < len(body):
                name = body[p + 1:p + 1 + body[p]].decode()
                p += 1 + body[p]
                offset = struct.unpack_from("<H", body, p)[0]
                _, p = index_field(body, p + 2)
                publics.append((seg, offset, name))
        elif kind in (LEDATA32, PUBDEF32):
            raise ValueError("32-bit OMF record; compile 16-bit")
    out = {}
    publics.sort()
    if leading and publics and publics[0][1]:
        publics.insert(0, (publics[0][0], 0, LEADING))
    for i, (seg, offset, name) in enumerate(publics):
        end = publics[i + 1][1] if i + 1 < len(publics) and publics[i + 1][0] == seg else len(code[seg])
        out[name] = (bytes(code[seg][offset:end]),
                     {x - offset for x in relocated.get(seg, ()) if offset <= x < end}, offset)
    return out


CASE_DISPATCH = b"\x2e\xff\xa7"  # jmp word ptr cs:[bx + table]


def _dispatched(code: bytes, routine: bytes) -> list[int]:
    """The jump tables the `case` dispatches of routine name, read at the same places of code."""
    return [int.from_bytes(code[m.end():m.end() + 2], "little") for m in re.finditer(re.escape(CASE_DISPATCH), routine)]


def detached_tables(addresses: list[int], routines: list[tuple[str, tuple[bytes, set[int], int]]]) -> dict[int, int]:
    """{i: position} where the code of routine i ends in the jump tables of routine i + 1 but the original has string
    literals or another routine between the two (table_places finds the tables there).
    addresses and routines (read_omf entries) are both in code order."""
    out = {}
    for i in range(len(routines) - 1):
        (_, (code, _, start)), (_, (user, _, entry)) = routines[i], routines[i + 1]
        tables = [t for t in _dispatched(user, user) if start <= t < entry]
        if tables and addresses[i] + len(code) != addresses[i + 1]:
            out[i] = min(tables) - start
    return out


def table_places(original: bytes, address: int, user: tuple[bytes, set[int], int], end: int) -> list[tuple[int, int, int]]:
    """Where the original has the jump tables of the routine at address: (start, stop, place) for each run of tables that
    is in one piece there too, start and stop as object offsets. Delphi writes them among the routine's string literals,
    in the order the code reaches them. original is the segment, user the routine's read_omf entry, end where its tables
    end in the object."""
    code, _, entry = user
    offset = address & 0xFFFF
    places: list[tuple[int, int, int]] = []
    pairs = zip(_dispatched(code, code), _dispatched(original[offset:], code), strict=True)
    for ours, theirs in sorted(set(pairs), reverse=True):
        if ours >= entry:
            raise SystemExit(f"{address:#x}: a jump table after the routine's entry")
        if places and theirs - ours == places[-1][2] - places[-1][0]:
            places[-1] = ours, places[-1][1], theirs
        else:
            places.append((ours, places[-1][0] if places else end, theirs))
    return places[::-1]


def mask_far_calls(code: bytes) -> bytes:
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    out = bytearray(code)
    for ins in md.disasm(code, 0):
        if ins.bytes[0] == FAR_CALL:
            out[ins.address + 1:ins.address + 5] = b"\0\0\0\0"
    return bytes(out)


def mask(code: bytes, positions: set[int]) -> bytes:
    """Zero relocated bytes; the C object's FIXUPP positions apply to both sides."""
    return bytes(0 if i in positions else b for i, b in enumerate(code))


def listing(code: bytes) -> list[str]:
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    return [f"{i.bytes.hex():<14} {i.mnemonic} {i.op_str}" for i in md.disasm(code, 0)]


EXTDEF, TARGET_SEGDEF, TARGET_EXTDEF = 0x8C, 0, 2
SEGMENT_TARGET = "@SEG"


def fixup_targets(path: Path) -> dict[str, list[tuple[int, str, int, bool]]]:
    """Return {public name or LEADING: [(position, external name or SEGMENT_TARGET, location type, segment-relative)]}
    per FIXUPP."""
    raw = path.read_bytes()
    externs: list[str] = []
    sites: dict[int, list[tuple[int, str, int, bool]]] = {}
    publics: list[tuple[int, int, str]] = []
    sizes: dict[int, int] = {}
    last = (0, 0)
    pos = 0
    while pos < len(raw):
        kind, length = raw[pos], struct.unpack_from("<H", raw, pos + 1)[0]
        body = raw[pos + 3:pos + 2 + length]
        pos += 3 + length
        if kind == EXTDEF:
            p = 0
            while p < len(body):
                externs.append(body[p + 1:p + 1 + body[p]].decode())
                p += 1 + body[p]
                _, p = index_field(body, p)
        elif kind == LEDATA:
            seg, p = index_field(body, 0)
            offset = struct.unpack_from("<H", body, p)[0]
            sizes[seg] = max(sizes.get(seg, 0), offset + len(body) - p - 2)
            last = (seg, offset)
        elif kind == FIXUPP:
            p = 0
            while p < len(body):
                b = body[p]
                if not b & 0x80:
                    p += 1
                    if not (b & 0x40 and (b >> 2) & 7 >= FRAME_NONE):
                        _, p = index_field(body, p)
                    continue
                where = last[1] + (((b & 3) << 8) | body[p + 1])
                fixdat = body[p + 2]
                p += 3
                if not fixdat & 0x80 and (fixdat >> 4) & 7 < FRAME_NONE:
                    _, p = index_field(body, p)
                target = None
                if not fixdat & 0x08:
                    index, p = index_field(body, p)
                    if fixdat & 3 == TARGET_EXTDEF:
                        target = externs[index - 1]
                    elif fixdat & 3 == TARGET_SEGDEF:
                        target = SEGMENT_TARGET  # this object's own segment: code word + displacement is the offset
                if not fixdat & 0x04:
                    if target == SEGMENT_TARGET:
                        target += f"+{struct.unpack_from('<H', body, p)[0]}"
                    p += 2
                if target is not None:
                    sites.setdefault(last[0], []).append((where, target, (b >> 2) & 0xF, bool(b & 0x40)))
        elif kind == PUBDEF:
            _, p = index_field(body, 0)
            seg, p = index_field(body, p)
            if seg == 0:
                p += 2
            while p < len(body):
                name = body[p + 1:p + 1 + body[p]].decode()
                p += 1 + body[p]
                offset = struct.unpack_from("<H", body, p)[0]
                _, p = index_field(body, p + 2)
                publics.append((seg, offset, name))
    out = {}
    publics.sort()
    if publics and publics[0][1]:
        publics.insert(0, (publics[0][0], 0, LEADING))
    for i, (seg, offset, name) in enumerate(publics):
        end = publics[i + 1][1] if i + 1 < len(publics) and publics[i + 1][0] == seg else sizes.get(seg, 0)
        out[name] = [(x - offset, *rest) for x, *rest in sites.get(seg, ()) if offset <= x < end]
    return out
