"""Link C routines into an NE EXE whose Pascal left a same-size `assembler` filler at each routine.

The C object supplies every code byte. Each fixup is resolved by name through the symbol table that
`callees.py` writes (build/c/symbols.txt), or through this object's own publics for a far call within it:
- a 2-byte data offset gets the DS offset plus the displacement the C keeps in the code;
- a near call gets the displacement to its target;
- an internal far call gets the target offset, and its selector word joins the target segment's chain;
- an import far call joins its import record's chain (the offset word holds the link, the selector is 0).
Chains are rebuilt in address order: the filler's own sites (its calls, see c_build.fill_unit) leave
them, and a C site goes between the existing chain sites that bracket it.
The relocation records themselves stay as DCC wrote them; a site whose record DCC did not emit is an error.
"""

from __future__ import annotations

import struct
from dataclasses import dataclass
from pathlib import Path

from cbuild.omf import FIXUP_WIDTH, SEGMENT_TARGET

CHAIN_END = 0xFFFF
SOURCE_SELECTOR, SOURCE_FAR_POINTER = 2, 3
LOCATION_OFFSET, LOCATION_SEGMENT, LOCATION_FAR_POINTER = 1, 2, 3
NEAR_CALL, FAR_CALL = 0xE8, 0x9A
INTERNAL, DS_OFFSET = 0, 3
RECORD = struct.Struct("<BBHHH")
ADDITIVE = 4  # record flag: the site is not a chain


@dataclass(frozen=True)
class Routine:
    segment: int  # 1-based
    offset: int
    code: bytes
    fixups: list[tuple[int, str, int, bool]]  # omf.fixup_targets entries
    local: dict[int, tuple[int, int]]  # object offset -> (segment, offset) of a routine in the same object
    relocated: set[int]  # positions the object fixes up


def read_symbols(path: Path) -> dict[str, tuple[int, int, int]]:
    out = {}
    for line in path.read_text(encoding="latin-1").splitlines():
        name, kind, a, b = line.split()
        out[name] = (int(kind), int(a, 16), int(b, 16))
    return out


class Segment:
    """One code segment of the image: its stored bytes and its relocation records."""

    def __init__(self, data: bytearray, file_offset: int, length: int) -> None:
        self.data, self.base, self.length = data, file_offset, length
        self.table = file_offset + length
        count = struct.unpack_from("<H", data, self.table)[0]
        self.records = [list(RECORD.unpack_from(data, self.table + 2 + i * 8)) for i in range(count)]
        walks = {i: self.walk(r[2]) for i, r in enumerate(self.records) if not r[1] & ADDITIVE}
        self.chains = {i: w for i, w in walks.items() if w is not None}
        self.added: dict[int, list[int]] = {}  # record index -> new chain sites
        self.spans: list[tuple[int, int]] = []  # rewritten routines: their old chain sites are dropped

    def walk(self, head: int) -> list[int] | None:
        """The chain's sites, or None when the links leave the segment or loop: not a chain."""
        sites: list[int] = []
        seen: set[int] = set()
        while head != CHAIN_END:
            if head in seen or head + 2 > self.length:
                return None
            seen.add(head)
            sites.append(head)
            head = self.word(head)
        return sites

    def word(self, at: int) -> int:
        return struct.unpack_from("<H", self.data, self.base + at)[0]

    def put(self, at: int, value: int) -> None:
        struct.pack_into("<H", self.data, self.base + at, value & 0xFFFF)

    def record(self, source: int, flags: int, target1: int, target2: int) -> int:
        for i, (src, flg, _, t1, t2) in enumerate(self.records):
            if src & 0xF == source and flg == flags and t1 == target1 and t2 == target2:
                return i
        raise SystemExit(f"no relocation record (source {source}, flags {flags}, {target1:#x}:{target2:#x}) "
                         "in the DCC build to chain a C site into")

    def chain(self, index: int, site: int) -> None:
        self.added.setdefault(index, []).append(site)

    def relink(self) -> None:
        """Drop each chain's sites inside rewritten spans and thread in the added ones in address order."""
        for index, chain in self.chains.items():
            head, sites = self.records[index][2], self.added.get(index, [])
            walk = [at for at in chain if not any(lo <= at < hi for lo, hi in self.spans)]
            if not walk and not sites:
                raise SystemExit(f"relocation record {index} {self.records[index]} lost every site")
            for site in sorted(sites):
                spot = next((k + 1 for k in range(len(walk)) if walk[k] < site
                             and (k + 1 == len(walk) or site < walk[k + 1])), 0)
                walk.insert(spot, site)
            for a, b in zip(walk, walk[1:] + [CHAIN_END]):
                self.put(a, b)
            if walk[0] != head:
                self.records[index][2] = walk[0]
                RECORD.pack_into(self.data, self.table + 2 + index * 8, *self.records[index])
        self.added.clear()


def within_object(local: dict[int, tuple[int, int]], at: int) -> tuple[int, int]:
    """(segment, offset) of object offset at: inside the routine starting at or before it (a jump table)."""
    start = max((k for k in local if k <= at), default=None)
    if start is None:
        raise SystemExit(f"object offset {at:#x} precedes every routine")
    segment, offset = local[start]
    return segment, offset + at - start


def link_routine(seg: Segment, routine: Routine, symbols: dict[str, tuple[int, int, int]]) -> None:
    start = routine.offset
    seg.spans.append((start, start + len(routine.code)))
    stored = max(0, min(len(routine.code), seg.length - start))
    if any(routine.code[stored:]):
        raise SystemExit(f"{start:#x}: code past the stored segment end ({seg.length:#x}) is not zero")
    # bytes past the stored end are the loader's zero fill; the relocation table follows the stored bytes
    seg.data[seg.base + start:seg.base + start + stored] = routine.code[:stored]
    covered: set[int] = set()
    for position, name, location, segment_relative in routine.fixups:
        covered |= set(range(position, position + FIXUP_WIDTH[location]))
        word = struct.unpack_from("<H", routine.code, position)[0]
        if name.startswith(SEGMENT_TARGET) and location == LOCATION_SEGMENT:
            # the selector half of a procedure pointer into this object: the routine's own segment
            target_segment, target, kind = routine.segment, 0, INTERNAL
        elif name.startswith(SEGMENT_TARGET):
            target_segment, target = within_object(routine.local, word + int(name.partition("+")[2] or 0))
            kind, word = INTERNAL, 0
        else:
            if name not in symbols:
                raise SystemExit(f"{start:#x}+{position}: {name} is not in the symbol table")
            kind, target_segment, target = symbols[name]
        at = start + position
        if location == LOCATION_OFFSET and kind == DS_OFFSET and segment_relative:
            seg.put(at, target + word)
        elif location == LOCATION_OFFSET and not segment_relative and routine.code[position - 1] == NEAR_CALL:
            if target_segment != routine.segment:
                raise SystemExit(f"{at:#x}: near call into segment {target_segment}")
            seg.put(at, target - (at + 2))
        elif location == LOCATION_OFFSET and segment_relative and kind == INTERNAL:  # offset of a routine
            seg.put(at, target + word)
        elif location == LOCATION_SEGMENT and kind == INTERNAL:  # its selector
            seg.put(at, 0)
            seg.chain(seg.record(SOURCE_SELECTOR, 0, target_segment, 0), at)
        elif location == LOCATION_FAR_POINTER and routine.code[position - 1] == FAR_CALL and kind == INTERNAL:
            seg.put(at, target)
            seg.chain(seg.record(SOURCE_SELECTOR, 0, target_segment, 0), at + 2)
        elif location == LOCATION_FAR_POINTER and routine.code[position - 1] == FAR_CALL and kind in (1, 2):
            seg.put(at + 2, 0)
            seg.chain(seg.record(SOURCE_FAR_POINTER, kind, target_segment, target), at)
        else:
            raise SystemExit(f"{at:#x}: unsupported fixup (location {location}, {name}, kind {kind})")
    if routine.relocated - covered:
        raise SystemExit(f"{start:#x}: fixups at {sorted(routine.relocated - covered)} have no target")
