#!/usr/bin/env python3
"""library_reach.py: test whether missing library routines are reachable from already-linked code.

Beside `library_gap` (454 missing funcs, 63 910 bytes) and `library_calls` (81 called: 52 present, 29 missing; 30 called-but-absent), checks whether any absent routine is called by code already linked (source/API lever) or only by unreconstructed bodies (missing-source lever).

    python3 tools/library_reach.py            # verdict with numbers
    python3 tools/library_reach.py --json     # structured

Bounds:
* Presence/reachability uses `library_calls`'s 16-byte leading-window test in the rebuild.
* Bodies read to first return (64-byte cap): call counts are floors; verdict uses callee offset sets.
* Flags byte-exact callers from `build/matched-procedures.json` (measured 2026-10-14: none for missing routines).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import decompile  #: noqa: E402
import library_attribution  #: noqa: E402
from rebrew.formats import ne_analysis  #: noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original" / "holiday.exe"
REBUILT = ROOT / "bin" / "main" / "HOLIDAY.EXE"
CACHE = ROOT / "build" / "library-reach.json"
LEDGER = ROOT / "build" / "matched-procedures.json"

LIBRARY = set(range(25, 34))
WINDOW = 16


def _present(windows: set[bytes], data: bytes, offset: int) -> bool:
    window = data[offset : offset + WINDOW]
    return len(window) == WINDOW and window in windows


NUMBER = re.compile(r"-?0x[0-9a-f]+|\b\d+\b")


def _masked(text: str) -> str:
    """Mask address-like values (>= 0x100); keep small code immediates (e.g. `mov ah, 0x4a`, `cmp al, 5`)."""
    def replace(match: re.Match) -> str:
        value = match.group(0).lstrip("-")
        number = int(value, 16) if value.startswith("0x") else int(value)
        return "#" if number >= 0x100 else match.group(0)

    return NUMBER.sub(replace, text)


def _shape(instruction) -> tuple[str, str]:
    """A far call's operands are both layout: the original's file holds a resolved
    segment and offset, the rebuild's holds `0` and a placeholder whose atype-3
    relocation record carries the real target."""
    if instruction.mnemonic in ("lcall", "ljmp"):
        return instruction.mnemonic, "#"
    return instruction.mnemonic, _masked(instruction.op_str)


def code_identity(original: Path = ORIGINAL, rebuilt: Path = REBUILT) -> dict:
    """Verify linked library routines match original code instruction-for-instruction (layout operands masked, small immediates exact).

    Measured 2026-10-14: 50 present routines, 21 byte-identical, all 50 instruction-identical.
    """
    image = decompile.Image(original)
    built = ne_analysis.NeImage(rebuilt).data
    engine = decompile.engine()
    rows = [r for r in library_attribution.census(original, rebuilt)["rows"]
            if r["presence"] == "present"]
    literal, streams, unaligned = 0, 0, []
    for row in rows:
        body = image.segments[row["segment"]].data[row["offset"] : row["offset"] + row["size"]]
        if built.find(body) >= 0:
            literal += 1
        # the copy that matches the longest prefix is the routine: a fixed-length search
        # finds unrelated bytes and disassembles those
        at, prefix = -1, 0
        for start in range(0, len(built) - 8):
            length = 0
            while (length < len(body) and start + length < len(built)
                   and built[start + length] == body[length]):
                length += 1
            if length > prefix:
                at, prefix = start, length
        if prefix < 12:
            unaligned.append(f"{row['segment']}:{row['offset']:#06x}")
            continue
        theirs = [_shape(i) for i in engine.disasm(body, 0)]
        ours = [_shape(i) for i in engine.disasm(built[at : at + len(body)], 0)]
        shared = min(len(theirs), len(ours))
        if shared and theirs[:shared] == ours[:shared]:
            streams += 1
        else:
            unaligned.append(f"{row['segment']}:{row['offset']:#06x}")
    return {
        "present": len(rows),
        "byte_identical_in_the_file": literal,
        "same_instruction_stream": streams,
        "different": unaligned,
    }


def _size(image, caller: str) -> int:
    """The caller procedure's size, for the worklist line."""
    segment, _, offset = caller.partition(":")
    for function in decompile.discover(image.segments[int(segment)]):
        if function.offset == int(offset, 16):
            return function.size
    return 0


def census(original: Path = ORIGINAL, rebuilt: Path = REBUILT) -> dict:
    """Which callers could still pull each missing routine in, and are they there."""
    image = decompile.Image(original)
    data = original.read_bytes()
    built = ne_analysis.NeImage(rebuilt)
    windows = {built.data[i : i + WINDOW] for i in range(len(built.data) - WINDOW + 1)}
    attributed = library_attribution.census(original, rebuilt)
    missing = [row for row in attributed["rows"] if row["presence"] == "absent"]
    exact: set[str] = set()
    if LEDGER.is_file():
        exact = {
            row["target"]
            for row in json.loads(LEDGER.read_text(encoding="utf-8"))["procedures"]
            if row["verdict"] == "byte-exact"
        }

    # Callers of the missing routines, per callee offset.
    callers_of: dict[int, set[tuple[int, int]]] = {}
    for segment in image.program_segments():
        for function in decompile.discover(
            segment, decompile.form_classes_by_segment(image).get(segment.index, [])
        ):
            body = decompile.procedure_body(segment, function)
            for ins in body:
                if ins.mnemonic in ("lcall", "ljmp") and len(ins.operands) >= 2:
                    callers_of.setdefault(ins.operands[1].imm, set()).add(
                        (segment.index, function.offset)
                    )

    rows: list[dict] = []
    for row in missing:
        offset = row["offset"]
        callers = sorted(callers_of.get(offset, ()))
        routes = []
        for segment, at in callers:
            segment_data = image.segments[segment].data
            built_in = _present(windows, segment_data, at)
            name = f"{segment}:{at:#06x}"
            routes.append(
                {
                    "caller": name,
                    "in_rebuild": built_in,
                    "library_caller": segment in LIBRARY,
                    "byte_exact": name in exact,
                }
            )
        from_rebuild = [r for r in routes if r["in_rebuild"] and not r["library_caller"]]
        from_library = [r for r in routes if r["in_rebuild"] and r["library_caller"]]
        from_ledger = [r for r in routes if r["byte_exact"]]
        rows.append(
            {
                "target": f"{row['segment']}:{row['offset']:#06x}",
                "sites": row["sites"],
                "size": row["size"],
                "callers": len(routes),
                "routes_in_rebuild": len(from_rebuild),
                "routes_from_library": len(from_library),
                "byte_exact_callers": [r["caller"] for r in from_ledger],
                "caller_list": [
                    {
                        "caller": r["caller"],
                        "in_rebuild": r["in_rebuild"],
                        "byte_exact": r["byte_exact"],
                        "size": _size(image, r["caller"]),
                    }
                    for r in routes
                ],
            }
        )

    pullable = [row for row in rows if row["routes_in_rebuild"] or row["routes_from_library"]]
    return {
        "key": f"{len(data)}:{hashlib.sha256(data).hexdigest()}",
        "missing": len(rows),
        "with_byte_exact_caller": len([row for row in rows if row["byte_exact_callers"]]),
        "pullable_from_the_rebuild": len(pullable),
        "pullable_from_a_linked_library_routine": len(
            [row for row in rows if row["routes_from_library"]]
        ),
        "rows": rows,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true", help="print the census as JSON")
    args = parser.parse_args()

    result = census()
    if args.json:
        print(json.dumps(result, indent=1))
        return 0
    text = json.dumps(result, indent=1)
    if not CACHE.is_file() or CACHE.read_text(encoding="utf-8") != text:
        CACHE.parent.mkdir(parents=True, exist_ok=True)
        CACHE.write_text(text, encoding="utf-8")
        print(f"wrote {CACHE.relative_to(ROOT)}")
    print(
        f"missing library routines: {result['missing']}; "
        f"{result['pullable_from_the_rebuild']} have a caller the rebuild already links"
        + (
            ""
            if result["pullable_from_the_rebuild"]
            else " — so the rebuild's link is already as complete as its sources allow"
        )
    )
    print(
        f"{result['with_byte_exact_caller']} of them have a caller the ledger has already "
        "reconstructed byte-exactly, which is the only route a source change could open"
    )
    for row in result["rows"]:
        if row["routes_in_rebuild"] or row["routes_from_library"]:
            print(
                f"  {row['target']}: {row['sites']} sites, {row['callers']} callers, "
                f"{row['routes_in_rebuild']} from game code the rebuild has, "
                f"{row['routes_from_library']} from library code it has"
            )
    identity = code_identity()
    print(
        f"\nof the {identity['present']} library routines the rebuild links, "
        f"{identity['byte_identical_in_the_file']} are byte-identical in the file and "
        f"{identity['same_instruction_stream']} are the same code instruction for "
        f"instruction once layout operands are masked"
        + (f"; {len(identity['different'])} differ" if identity["different"] else "")
    )
    print("\nthe worklist, per missing routine: its game callers and their sizes")
    for row in result["rows"]:
        if row["byte_exact_callers"]:
            continue
        listed = ", ".join(
            f"{c['caller']} ({c['size']} B{', reconstructed' if c['byte_exact'] else ''})"
            for c in row["caller_list"][:4]
        )
        print(f"  {row['target']}: {row['callers']} callers — {listed}"
              f"{' ...' if row['callers'] > 4 else ''}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
