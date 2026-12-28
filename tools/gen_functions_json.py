#!/usr/bin/env python3
"""gen_functions_json.py: translate `tools/decompile.py`'s procedure inventory of the three retail files into `src/<target>/function_structure.json` for `rebrew recommend`/`rebrew intake`.

* VA: `segment * 0x10000 + offset` (e.g. seg 7, `0x3AC` -> `MAIN.0x000703ac` in `src/rebrew-functions.toml`).
* Names: `func_<va:08x>` (e.g. `func_000703ac`; no invented names).
* Size: prologue-table span to next procedure.
* Size of a segment's last procedure: the bytes in the file. The packer drops a final zero byte, which is the high half of `retf N`.
* Scope: program segments only (0-24 in the 1996 game, 0-25 in the 1997 ones), without the VCL and data segments behind them.

Reviewed corrections live in `src/<target>/function_merges.toml` so that regeneration replays `extent_history` + sha256 deterministically: `[[merge]]` (head, tail, old/new sizes) for a body that discovery splits, `[[missing]]` (va, size) for one it overlooks and `[[retire]]` (va, size) for data it takes for one, each with timestamp and evidence.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT / "tools") not in sys.path:
    sys.path.insert(0, str(ROOT / "tools"))

import decompile  # noqa: E402

# Target: the original file and the number of its program segments.
TARGETS = {"main": ("holiday.exe", 25), "english": ("holiday_en.exe", 26), "erweitert": ("holiday_erw.exe", 26)}


def va(segment: int, offset: int) -> int:
    """Rebrew's linearisation of (segment, offset); confirmed against the store."""
    return segment * 0x10000 + offset


def apply_reviews(rows: list[dict[str, object]], store_path: Path, binary_hash: str) -> list[dict[str, object]]:
    """Replay every recorded correction on the discovered rows, in store order.

    The checks mirror `repair-extents` itself: head and tail of a merge must
    both be discovered, the head's size must be the recorded old one, the head
    must end where the tail starts, and the tail must end at the recorded new
    size. A discovery shift therefore fails loudly instead of replaying an
    extent against moved bytes.
    """
    if not store_path.is_file():
        raise SystemExit(f"{store_path} is missing; reviewed extents cannot be replayed")
    store = tomllib.loads(store_path.read_text(encoding="utf-8"))
    by_va = {int(row["va"]): row for row in rows}
    for entry in store.get("merge", []):
        head_va = int(str(entry["head"]), 16)
        tail_va = int(str(entry["tail"]), 16)
        old_size = int(entry["old_size"])
        new_size = int(entry["new_size"])
        if head_va not in by_va or tail_va not in by_va:
            raise SystemExit(
                f"merge {entry['head']}={entry['tail']}: "
                f"{[hex(va) for va in (head_va, tail_va) if va not in by_va]} not discovered"
            )
        head = by_va[head_va]
        tail = by_va.pop(tail_va)
        head_size = int(head["size"])
        tail_size = int(tail["size"])
        expected = tail_va + tail_size - head_va
        if head_size != old_size or head_va + head_size != tail_va or new_size != expected:
            raise SystemExit(
                f"merge {entry['head']}={entry['tail']}: discovery reads "
                f"{head_size} ending {head_va + head_size:#x} then {tail_size} ending "
                f"{tail_va + tail_size:#x}, so the fold is {expected} bytes; "
                f"the store records old {old_size} and new {new_size}"
            )
        event = {
            "old_size": old_size,
            "new_size": new_size,
            "reason": str(entry["reason"]),
            "binary_hash": binary_hash,
            "changed_at": str(entry["changed_at"]),
            "merged": {
                "va": tail_va,
                "size": tail_size,
                "name": str(tail.get("name") or ""),
                "extent_history": [],
            },
        }
        head["extent_history"] = [*head.get("extent_history", []), event]
        head["size"] = new_size
    for entry in store.get("retire", []):
        va = int(str(entry["va"]), 16)
        if va not in by_va or int(by_va[va]["size"]) != int(entry["size"]):
            raise SystemExit(f"retire {entry['va']}: discovery reads {by_va.get(va)}, the store records {entry['size']} bytes")
        del by_va[va]
    for entry in store.get("missing", []):
        va, size = int(str(entry["va"]), 16), int(entry["size"])
        clash = [hex(at) for at, row in by_va.items() if at < va + size and va < at + int(row["size"])]
        if clash:
            raise SystemExit(f"missing {entry['va']}: {size} bytes overlap {clash}")
        by_va[va] = {"va": va, "size": size, "name": f"func_{va:08x}", "extent_history": [{
            "old_size": None, "new_size": size, "reason": str(entry["reason"]),
            "binary_hash": binary_hash, "changed_at": str(entry["changed_at"]),
        }]}
    return [by_va[va] for va in sorted(by_va)]


def original(target: str) -> Path:
    return decompile.ORIGINAL.with_name(TARGETS[target][0])


def output(target: str) -> Path:
    return ROOT / "src" / target / "function_structure.json"


def inventory(target: str = "main") -> list[dict[str, object]]:
    """`[{va, size, name}]` for every procedure in the program segments."""
    source = original(target)
    image = decompile.Image(source)
    classes = decompile.form_classes_by_segment(image)
    rows: list[dict[str, object]] = []
    for segment in range(TARGETS[target][1]):
        for function in decompile.discover(image.segments[segment], classes.get(segment, [])):
            rows.append({
                "va": va(segment, function.offset),
                "size": function.size,
                "name": f"func_{va(segment, function.offset):08x}",
            })
    return apply_reviews(rows, output(target).with_name("function_merges.toml"),
                         hashlib.sha256(source.read_bytes()).hexdigest())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true",
                        help="fail when an inventory on disk is stale")
    args = parser.parse_args()

    for target in TARGETS:
        out = output(target)
        if not original(target).is_file():
            print(f"{original(target)} is missing; {out} is left as it is", file=sys.stderr)
            continue
        rows = inventory(target)
        text = json.dumps(rows, indent=2) + "\n"
        if not args.check:
            out.write_text(text, encoding="utf-8")
            print(f"wrote {out}: {len(rows)} functions")
        elif not out.is_file() or out.read_text(encoding="utf-8") != text:
            print(f"{out} is stale; run python3 tools/gen_functions_json.py", file=sys.stderr)
            return 1
        else:
            print(f"{out} is current ({len(rows)} functions)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
