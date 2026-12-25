#!/usr/bin/env python3
"""fold_far.py: write internal atype-3 (`rtype=0`) addends into `FFFF 0000` far-call patch sites for byte-comparable segment diffs (leaving records intact and skipping `rtype=1` imports).

Delphi 1.0 writes `FFFF 0000` + `atype=3 rtype=0 offset=<patch site> target=<segment> addend=<callee offset>`, whereas retail `holiday.exe` (`docs/link-form.md`) stores the offset in-place with atype-2. Layout-dependent: with 82/92 `GRAPHICS` functions, folding shifted 829 -> 801 differing bytes and score 124117 -> 124112 (`ne_compare --score` / `--gap`).

Usage:
    uv run --frozen rebrew build delphi src/main/HOLIDAY.DPR --output build/HOLIDAY.EXE
    python3 tools/fold_far.py build/HOLIDAY.EXE build/HOLIDAY.folded.exe
    uv run --frozen python tools/fold_far.py bin/main/HOLIDAY.EXE build/HOLIDAY.folded.exe --score
    uv run --frozen python tools/ne_gap.py original/holiday.exe build/HOLIDAY.folded.exe
"""

from __future__ import annotations

import argparse
import struct
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "tools"))

import decompile as D  # noqa: E402
from rebrew.formats import ne_analysis  # noqa: E402

#: Score window (docs/roadmap.md). Gates use 32.
DEFAULT_WINDOW = 16


def fold(image: D.Image) -> tuple[bytearray, dict]:
    """Return the folded image and what was written."""
    out = bytearray(image.data)
    ne = struct.unpack_from("<I", out, 0x3C)[0]
    written = skipped_import = 0
    for segment, atype, rtype, offset, target, addend in D.relocation_records(image):
        if atype != 3:
            continue
        if rtype != 0:
            skipped_import += 1
            continue
        start = struct.unpack_from("<H", out, ne + 0x40 + segment * 8)[0] * image.align
        if offset + 2 > len(image.segments[segment].data):
            continue
        struct.pack_into("<H", out, start + offset, addend)
        written += 1
    return out, {
        "written": written,
        "skipped_import": skipped_import,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("source", type=Path, help="the EXE to fold")
    ap.add_argument("out", type=Path, help="where to write the folded image")
    ap.add_argument("--score", action="store_true",
                    help="print the raw and the folded content score against the original")
    ap.add_argument("--window", type=int, default=DEFAULT_WINDOW,
                    help=f"score window, default {DEFAULT_WINDOW}")
    args = ap.parse_args()

    image = D.Image(args.source)
    data, stats = fold(image)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_bytes(bytes(data))
    print(
        f"folded {stats['written']} far addresses in {args.source} "
        f"-> {args.out} ({len(data)} bytes), "
        f"{stats['skipped_import']} import records left alone"
    )
    if args.score:
        original = ne_analysis.NeImage(REPO / "original" / "holiday.exe")
        for label, path in (("raw", args.source), ("folded", args.out)):
            covered, total = ne_analysis.byte_score(
                original, ne_analysis.NeImage(path), args.window)
            print(f"{label:6} {covered:,} / {total:,} = "
                  f"{100.0 * covered / total:.2f} % (window {args.window})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
