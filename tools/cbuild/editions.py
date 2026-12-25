"""The C routines of the English or the HD game against that edition's Pascal build.

`/* ADDRESS: */` comments give places in the German original only. In another edition a routine is found by its bytes: those
of a unit in the order of the C file, inside the unit's part of the MAP file, or else anywhere in the units (the HD source
moved some to new units). Relocated bytes and far call targets are left out on both sides, as in `c_build.py --check`. A
string or `Single` in the code segment, whose offset differs per edition, is compared by its value. `name_conflicts` then
requires that each name the C calls or reads stands for one address there, and a routine's name for its own code.
"""
from __future__ import annotations

import re
import zlib
from collections import defaultdict
from collections.abc import Iterable
from pathlib import Path
from typing import NamedTuple

from cbuild.omf import SEGMENT_TARGET, fixup_targets, mask, mask_far_calls, read_omf

EDITIONS = {  # the reference, the MAP file of its Pascal build, the defines
    "english": ("original/holiday_en.exe", "bin/english/HOLIDAY.MAP", ("ENGLISH", "SPLICE")),
    "hd": ("dist/HOLIDAYHD.EXE", "dist/HOLIDAYHD.MAP", ("ENGLISH", "HD", "SPLICE")),
}
TEXT_BASE = 0xD000  # the offsets CODE_TEXT literals get, past those of any segment
CODE_TEXT = re.compile(r'\bCODE_TEXT\(((?:\s*"(?:[^"\\]|\\.)*")+)\s*\)')
C_ADDRESS = re.compile(r"/\* ADDRESS: MAIN 0x([0-9a-fA-F]+) \*/")
STRING = re.compile(r'"((?:[^"\\]|\\.)*)"')
MAP_UNIT = re.compile(r"^ ([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H\s+(\S+)\s+CODE", re.M)
STRING_LOAD = re.compile(rb"\xbf(..)\x0e\x57", re.S)  # mov di,offset; push cs; push di
SINGLE_LOAD = re.compile(rb"(?:\x2e|\xcd\x3c.)[\xd8-\xdf][\x06\x0e\x16\x1e\x26\x2e\x36\x3e](..)", re.S)  # fxxx dword cs:[offset]
FAR_CALL, NEAR_CALL = 0x9A, 0xE8
OFFSET, FAR_POINTER = 1, 3  # location types of an OMF fixup
SHORTEST_MOVED = 6  # bytes a routine needs to be looked for outside its unit


class Span(NamedTuple):
    segment: int
    start: int
    end: int


def value_of(spelled: str) -> bytes:
    """The bytes of a Pascal string constant, from the C strings in CODE_TEXT(...)."""
    text = re.sub(r"\\([0-7]{1,3}|.)", lambda e: chr(int(e[1], 8)) if e[1][0].isdigit() else e[1], "".join(STRING.findall(spelled)))
    return bytes([len(text)]) + text.encode("latin-1")


def quoted(text: str) -> str:
    """text as a C string."""
    return '"' + "".join("\\" + c if c in '"\\' else c if " " <= c <= "~" else f"\\{ord(c):03o}" for c in text) + '"'


def place_texts(text: str, segment: bytes) -> str:
    """text with each CODE_TEXT("...") of a German routine as the CODE_LITERAL of its offset in the original's segment. Delphi
    puts the strings of a routine right before its code, each once. One that is not found stays."""
    addresses = [(m.start(), int(m[1], 16) & 0xFFFF) for m in C_ADDRESS.finditer(text)]
    starts = sorted(at for _, at in addresses)
    used: dict[int, dict[bytes, int | None]] = {}
    owners: dict[int, int] = {}  # place in text -> the routine
    for m in CODE_TEXT.finditer(text):
        if before := [at for place, at in addresses if place < m.start()]:
            owners[m.start()] = before[-1]
            used.setdefault(before[-1], {})[value_of(m[1])] = None
    for start, texts in used.items():
        low, end = max((s for s in starts if s < start), default=0), start
        # the strings end where the code starts; other constants may stand between
        while found := next((t for t, at in sorted(texts.items(), key=lambda kv: -len(kv[0])) if at is None and segment[low:end].endswith(t)), None):
            end = texts[found] = end - len(found)
        for t in texts:
            if texts[t] is None and (at := segment.rfind(t, low, end)) >= 0:
                texts[t] = at

    def place(m: re.Match[str]) -> str:
        at = used.get(owners.get(m.start(), -1), {}).get(value_of(m[1]))
        return m[0] if at is None else f"CODE_LITERAL({at:#x})"
    return CODE_TEXT.sub(place, text)


def spell_texts(text: str) -> tuple[str, bytes]:
    """text with each CODE_TEXT("...") as the CODE_LITERAL of an offset from TEXT_BASE on, and the bytes there."""
    literals = bytearray(b"\0")

    def place(m: re.Match[str]) -> str:
        at = TEXT_BASE + len(literals)
        literals.extend(value_of(m[1]))
        return f"CODE_LITERAL({at:#x})"
    return CODE_TEXT.sub(place, text), bytes(literals)


def by_value(code: bytes, segment: bytes) -> bytes:
    """code with the offset of each constant in its segment replaced by a checksum of the constant."""
    out = bytearray(code)
    for pattern, size in ((STRING_LOAD, None), (SINGLE_LOAD, 4)):
        for m in pattern.finditer(code):
            at = int.from_bytes(m[1], "little")
            if at < len(segment):
                value = segment[at:at + (size or 1 + segment[at])]
                out[m.start(1):m.end(1)] = (zlib.crc32(value) & 0xFFFF).to_bytes(2, "little")
    return bytes(out)


def places(want: bytes, relocated: set[int], code: bytes, start: int, end: int) -> list[int]:
    """Where in code[start:end] a routine's masked bytes stand."""
    masked = {m for k in range(len(want)) if want[k] == 0x9A for m in range(k, k + 5)} | relocated
    runs = [r for r in re.finditer(rb"\x01+", bytes(k not in masked for k in range(len(want))))]
    found = []
    probe = max(runs, key=lambda r: r.end() - r.start(), default=None)
    if probe is None:
        return []
    lead, needle = probe.start(), want[probe.start():min(probe.end(), probe.start() + 16)]
    at = code.find(needle, start + lead, end)
    while at >= 0:
        if (q := at - lead) + len(want) <= end and mask(mask_far_calls(code[q:q + len(want)]), relocated) == want:
            found.append(q)
        at = code.find(needle, at + 1, end)
    return found


def in_order(candidates: list[tuple[int, int, int]]) -> dict[int, tuple[int, int]]:
    """Of (routine, start, end), those that cover the most bytes with routines and starts both rising."""
    best: list[tuple[int, int]] = []
    for k, (routine, start, end) in enumerate(candidates):
        weight, before = max(((best[j][0], j) for j in range(k) if candidates[j][0] < routine and candidates[j][2] <= start),
                             default=(0, -1))
        best.append((weight + end - start, before))
    at = max(range(len(best)), key=lambda j: best[j][0], default=-1)
    placed = {}
    while at >= 0:
        placed[candidates[at][0]] = candidates[at][1:]
        at = best[at][1]
    return placed


def compare(exe: Path, map_file: Path, objects: dict[str, tuple[Path, bytes]]) -> dict[str, list[tuple[str, Span | None]]]:
    """unit -> its C routines, each with its place in the edition or None. objects: unit -> its object and own constants."""
    from decompile import logical_segment_bytes
    from rebrew.formats.ne_analysis import NeImage

    image = NeImage(exe)
    units = {m[4].upper(): Span(int(m[1], 16) - 1, int(m[2], 16), int(m[2], 16) + int(m[3], 16))
             for m in MAP_UNIT.finditer(map_file.read_text(encoding="latin-1"))}
    segments: dict[int, bytes] = {}
    for unit in units.values():
        if unit.segment not in segments:
            stored = logical_segment_bytes(image, unit.segment)
            segments[unit.segment] = by_value(stored, stored).ljust(max(u.end for u in units.values() if u.segment == unit.segment), b"\0")
    result: dict[str, list[tuple[str, Span | None]]] = {}
    for name, (obj, constants) in objects.items():
        home = units[name]
        routines = []
        for routine, (code, relocated, _) in sorted(read_omf(obj).items(), key=lambda kv: kv[1][2]):
            routines.append((routine, mask(mask_far_calls(by_value(code, constants)), relocated), relocated))
        candidates = [(i, q, q + len(want)) for i, (_, want, relocated) in enumerate(routines)
                      for q in places(want, relocated, segments[home.segment], home.start, home.end)]
        found = {i: Span(home.segment, *span) for i, span in in_order(candidates).items()}
        for i, (_, want, relocated) in enumerate(routines):
            if i not in found and len(want) >= SHORTEST_MOVED:  # out of order, or in a unit the HD source split off
                span = next((Span(u.segment, q, q + len(want)) for u in [home, *units.values()]
                             for q in places(want, relocated, segments[u.segment], u.start, u.end)
                             if all(u.segment != t.segment or q >= t.end or q + len(want) <= t.start for t in found.values())), None)
                found |= {i: span} if span else {}
        result[name] = [(routine, found.get(i)) for i, (routine, _, _) in enumerate(routines)]
    return result


def conflicting(targets: Iterable[tuple[int, int, int]], own: tuple[int, int, int] | None, size: int, raw: dict[int, bytes]) -> bool:
    """Whether a name stands for several addresses, or for other code than the `size` bytes at its routine's `own`. An empty
    routine may be found at another empty one, and the file leaves out the zeros a segment ends with."""
    def code_at(target: tuple[int, int, int]) -> bytes | None:
        kind, segment, offset = target
        return raw[segment][offset:offset + size].ljust(size, b"\0") if kind == 0 else None

    several = set(targets)
    return len(several) > 1 or own is not None and any(code_at(target) != code_at(own) for target in several)


def name_conflicts(exe: Path, objects: dict[str, tuple[Path, bytes]], found: dict[str, list[tuple[str, Span | None]]]) -> tuple[int, list[str]]:
    """How many names the C uses, and a line for each that stands for several addresses or for other code than its
    routine's. An address is (kind, a, b): 0 a routine's segment and offset, 1 and 2 an import's module and ordinal or name,
    3 an offset in the data segment."""
    from rebrew.formats.ne_analysis import NeImage
    from rebrew.formats.ne_relocations import TARGET_MASK, read_segment_fixups

    image = NeImage(exe)
    raw: dict[int, bytes] = {}
    pointers: dict[tuple[int, int], tuple[int, int, int]] = {}  # (segment, place of a far pointer) -> what it names
    for segment in image.segment_records:
        if not segment.on_disk:
            continue
        code = raw[segment.index] = image.seg_bytes(segment.index - 1)
        for at, fixup in read_segment_fixups(image.data, segment, code).items():
            kind = fixup.flags & TARGET_MASK
            if fixup.source == 3:
                pointers[segment.index, at] = kind, fixup.target1, fixup.target2
            elif fixup.source == 2 and at >= 2:  # a selector alone: the offset is in the code
                pointers[segment.index, at - 2] = kind, fixup.target1, int.from_bytes(code[at - 2:at], "little")
    used: dict[str, dict[tuple[int, int, int], set[str]]] = defaultdict(lambda: defaultdict(set))
    defined: dict[str, tuple[int, int, int]] = {}
    sizes: dict[str, int] = {}
    for unit, (obj, _) in objects.items():
        routines, sites = read_omf(obj), fixup_targets(obj)
        starts = {start: name for name, (_, _, start) in routines.items()}
        for name, span in found[unit]:
            if span is None:
                continue
            segment, code = span.segment + 1, routines[name][0]
            defined[name] = 0, segment, span.start
            sizes[name] = len(code)
            for at, callee, location, relative in sites.get(name, ()):
                if callee.startswith(SEGMENT_TARGET):  # a routine of this object, or a jump table
                    callee = starts.get(int.from_bytes(code[at:at + 2], "little") + int(callee.partition("+")[2] or 0), "")
                    if location != FAR_POINTER or not callee:
                        continue
                place = span.start + at
                word = int.from_bytes(raw[segment][place:place + 2], "little")
                if location == FAR_POINTER and at and code[at - 1] == FAR_CALL and (segment, place) in pointers:
                    target = pointers[segment, place]
                elif location == OFFSET and not relative and at and code[at - 1] == NEAR_CALL:
                    target = 0, segment, (place + 2 + word) & 0xFFFF
                elif location == OFFSET and relative and (segment, place) not in pointers:
                    target = 3, 0, (word - int.from_bytes(code[at:at + 2], "little")) & 0xFFFF
                else:
                    continue
                used[callee][target].add(f"{unit}:{name}")
    lines = []
    for name, targets in sorted(used.items()):
        if conflicting(targets, defined.get(name), sizes.get(name, 0), raw):
            lines.append(f"{name}: " + "; ".join(f"{k} {a:04X}:{b:04X} in {', '.join(sorted(users))}" for (k, a, b), users in sorted(targets.items()))
                         + (f"; found at {defined[name][1]:04X}:{defined[name][2]:04X}" if name in defined else ""))
    return len(used), lines
