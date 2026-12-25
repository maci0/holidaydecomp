#!/usr/bin/env python3
"""call_pairs.py: per-unit outbound calls into library segments (complements `tools/library_calls.py`).

Uses `decompile.call_targets` (NE fixups first, then unique credible library-segment entry point; ambiguous offsets go to `unresolved` rather than `resolved_targets`'s caller rule).

    python3 tools/call_pairs.py            # per-unit table
    python3 tools/call_pairs.py --json     # structured per-segment split
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import decompile  # noqa: E402
import unit_names  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original" / "holiday.exe"
CACHE = ROOT / "build" / "call-pairs.json"

#: The library segments the game calls into: nine VCL/RTL units.
LIBRARY = range(25, 34)


def _unit(segment: int) -> str:
    return unit_names.segment_unit(segment)


def census(original: Path = ORIGINAL) -> dict:
    """Every far call in segments 0-24, by caller unit and callee segment."""
    image = decompile.Image(original)
    classes = decompile.form_classes_by_segment(image)
    data = original.read_bytes()

    rows: dict[int, dict] = {}
    unresolved = 0
    seen: set[tuple[int, int]] = set()
    # The callee segment the NE fixups name, where they cover the call. The prologue rule
    # misses 5 of 257 checkable sites (`tools/call_truth.py`), all frame-less `System`
    # calls (segment 33 read as uncalled until 2026-10-14).
    targets = decompile.call_targets(image)
    for segment in image.program_segments():
        entry = rows.setdefault(
            segment.index,
            {"unit": _unit(segment.index), "sites": 0, "to_library": 0, "per_segment": {}},
        )
        for function in decompile.discover(segment, classes.get(segment.index, [])):
            for ins in decompile.procedure_body(segment, function):
                if ins.mnemonic not in ("lcall", "ljmp") or len(ins.operands) < 2:
                    continue
                # Ranges overlap, so a site counts once by address (as in
                # `decompile.far_calls`).
                if (segment.index, ins.address) in seen:
                    continue
                seen.add((segment.index, ins.address))
                entry["sites"] += 1
                callee = targets.get((segment.index, ins.address))
                if callee is not None and callee in LIBRARY:
                    entry["to_library"] += 1
                    target = str(callee)
                    entry["per_segment"][target] = entry["per_segment"].get(target, 0) + 1
                elif callee is None:
                    # no fixup covers the call and no single segment can claim its
                    # offset: not attributed
                    entry["unresolved"] = entry.get("unresolved", 0) + 1
                    unresolved += 1

    ordered = [rows[s] for s in sorted(rows)]
    ordered.sort(key=lambda row: -row["to_library"])
    return {
        "key": f"{len(data)}:{hashlib.sha256(data).hexdigest()}",
        "units": ordered,
        "sites": sum(row["sites"] for row in ordered),
        "to_library": sum(row["to_library"] for row in ordered),
        "unresolved": unresolved,
        "library_segments_called": sorted(
            {int(s) for row in ordered for s in row["per_segment"]}
        ),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true", help="print the census as JSON")
    args = parser.parse_args()

    result = census()
    if args.json:
        print(json.dumps(result, indent=1))
        return 0

    text = json.dumps(result, indent=1, sort_keys=True) + "\n"
    if not CACHE.is_file() or CACHE.read_text(encoding="utf-8") != text:
        CACHE.parent.mkdir(parents=True, exist_ok=True)
        CACHE.write_text(text, encoding="utf-8")
        print(f"wrote {CACHE.relative_to(ROOT)}")

    print(f"{'unit':10s} {'seg':>4} {'far sites':>9} {'to library':>10} {'share':>7}")
    for row in result["units"]:
        segment = next(s for s in range(25) if _unit(s) == row["unit"])
        share = f"{100 * row['to_library'] / row['sites']:.0f}%" if row["sites"] else "-"
        print(f"{row['unit']:10s} {segment:4d} {row['sites']:9d} {row['to_library']:10d} {share:>7}")
    share = 100 * result["to_library"] / result["sites"]
    print(f"{'program':10s} {'':4s} {result['sites']:9d} {result['to_library']:10d} {share:6.0f}%")
    print(
        f"\nlibrary segments the game calls into: "
        f"{', '.join(str(s) for s in result['library_segments_called'])} "
        f"({result['unresolved']} sites have no fixup and no single candidate segment, "
        "so they are attributed to neither)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
