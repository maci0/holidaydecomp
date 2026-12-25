#!/usr/bin/env python3
"""convert_atype2.py: convert internal `(3, 0)` far fixups to reference `(2, 0)` form (`.scratch/decode-far-segment-words.md` section 5: `rtype = 0`, 1-based `target`, `addend = 0`).

NE fixup records are fixed 8-byte `<BBHHH>` entries (`ne_analysis.fixups` `count * 8`; `.scratch/verify_record_layout.py` confirms `9A` alignment: 734/928 vs 80 in rebuild, 22/36 vs 2 in reference), so converting in place changes no sizes or counts. Leaves imports (`rtype = 1`) and other atypes untouched; writes a copy.

Run last (after `tools/emit_chains.py` reads addends and `tools/prune_chain_records.py` matches pre-shift offsets):
    python3 tools/emit_chains.py bin/main/HOLIDAY.EXE build/chained.exe
    python3 tools/prune_chain_records.py build/chained.exe build/pruned.exe
    python3 tools/convert_atype2.py build/pruned.exe build/final.exe
    uv run --frozen python tools/convert_atype2.py build/pruned.exe build/final.exe --score
"""

from __future__ import annotations

import argparse
import struct
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "tools"))

from rebrew.formats import ne_analysis  # noqa: E402
from rebrew.formats.ne_analysis import NeImage  # noqa: E402

#: Score window (docs/roadmap.md). Gates use 32.
DEFAULT_WINDOW = 16
#: One record: atype, rtype, source offset, target, addend.
RECORD = "<BBHHH"
RECORD_SIZE = 8


def convert(image: NeImage) -> tuple[bytearray, dict]:
    """Convert internal atype-3 records (`site + 1`, with addend) to atype-2 (`site + 3`, zero addend; `.scratch/verify_record_layout.py` checks `offset - 3` against `9A`) so the loader patches the segment word rather than the callee offset."""
    out = bytearray(image.data)
    converted = imports_kept = records = 0
    segments = 0
    for segment in image.segment_records:
        if not segment.flags & 0x0100 or not segment.on_disk:
            continue
        start = segment.file_offset + segment.length
        count = struct.unpack_from("<H", out, start)[0]
        segments += 1
        for index in range(count):
            position = start + 2 + index * RECORD_SIZE
            atype, rtype = out[position], out[position + 1]
            records += 1
            if atype == 3 and rtype != 0:
                imports_kept += 1
                continue
            if atype != 3:
                continue
            out[position] = 2
            # the source offset is the u16 after atype and rtype; a far call
            # needs five bytes, so `site + 3` cannot leave the u16 range
            source_offset = struct.unpack_from("<H", out, position + 2)[0]
            struct.pack_into("<H", out, position + 2, source_offset + 2)
            out[position + 6 : position + 8] = b"\x00\x00"
            converted += 1
    return out, {
        "converted": converted,
        "records": records,
        "imports_kept": imports_kept,
        "segments": segments,
    }


def census(path: Path) -> dict[tuple[int, int, int], int]:
    """(segment, atype, rtype) -> count, read back through rebrew's own parser."""
    from collections import Counter

    ne = NeImage(path)
    return Counter(
        (segment, fixup.address_type, fixup.relocation_type)
        for segment in range(ne.seg_count)
        for fixup in ne.fixups(segment)
    )


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("source", type=Path, help="the EXE to convert")
    ap.add_argument("out", type=Path, help="where to write the converted image")
    ap.add_argument("--score", action="store_true",
                    help="print the raw and the converted content score against the original")
    ap.add_argument("--window", type=int, default=DEFAULT_WINDOW,
                    help=f"score window, default {DEFAULT_WINDOW}")
    args = ap.parse_args()

    image = NeImage(args.source)
    data, stats = convert(image)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_bytes(bytes(data))
    print(
        f"converted {stats['converted']} internal far records to atype-2 in "
        f"{stats['records']} records over {stats['segments']} segment(s) "
        f"({stats['imports_kept']} import records left at atype-3) "
        f"-> {args.out} ({len(data)} bytes)"
    )
    if args.score:
        original = ne_analysis.NeImage(REPO / "original" / "holiday.exe")
        for label, path in (("raw", args.source), ("converted", args.out)):
            covered, total = ne_analysis.byte_score(
                original, ne_analysis.NeImage(path), args.window)
            print(f"{label:10} {covered:,} / {total:,} = "
                  f"{100.0 * covered / total:.2f} % (window {args.window})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
