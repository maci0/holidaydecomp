#!/usr/bin/env python3
"""gen_functions_json.py: translate `tools/decompile.py`'s 1306-procedure inventory (`docs/worklist.csv`) into `src/<target>/function_structure.json` for `rebrew recommend`/`rebrew intake`.

* VA: `segment * 0x10000 + offset` (e.g. seg 7, `0x3AC` -> `MAIN.0x000703ac` in `src/rebrew-functions.toml`).
* Names: `func_<va:08x>` (e.g. `func_000703ac`; no invented names).
* Size: prologue-table span to next procedure.
* Scope: program segments 0-24 only (excludes VCL 25-33 and data 34).

Reviewed extent repairs (`rebrew binary repair-extents --merge <head>=<tail>` or `repair-extents 0xVA=SIZE`) live in `src/main/function_merges.toml` as `[[merge]]` (head, tail, old/new sizes) and `[[span]]` (va, old/new size) blocks with timestamp, command and receipt so regeneration replays `extent_history` + sha256 deterministically.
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

TARGET = ROOT / "src" / "main"
OUT = TARGET / "function_structure.json"
PROGRAM_SEGMENTS = range(25)
MERGE_STORE = TARGET / "function_merges.toml"


def va(segment: int, offset: int) -> int:
    """Rebrew's linearisation of (segment, offset) — confirmed against the store."""
    return segment * 0x10000 + offset


def apply_merges(rows: list[dict[str, object]]) -> list[dict[str, object]]:
    """Fold every recorded merge into the discovered rows, in store order.

    The checks mirror `repair-extents` itself: head and tail must both be
    discovered, the head's size must be the recorded old one, the head must end
    where the tail starts, and the tail must end at the recorded new size. A
    discovery shift therefore fails loudly instead of replaying an extent
    against moved bytes.
    """
    if not MERGE_STORE.is_file():
        raise SystemExit(f"{MERGE_STORE} is missing; reviewed extents cannot be replayed")
    store = tomllib.loads(MERGE_STORE.read_text(encoding="utf-8"))
    by_va = {int(row["va"]): row for row in rows}
    binary_hash = hashlib.sha256(decompile.ORIGINAL.read_bytes()).hexdigest()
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
        tail = by_va[tail_va]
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
        by_va.pop(tail_va)
        rows.remove(tail)
    return rows


def apply_spans(rows: list[dict[str, object]]) -> list[dict[str, object]]:
    """Apply every recorded end-correction: one row's own extent, no tail.

    The checks are the drift guard, same as a merge's head check: the row
    must exist and read the recorded old size. The event mirrors
    `repair-extents`'s update-event shape, with no `merged` key.
    """
    if not MERGE_STORE.is_file():
        raise SystemExit(f"{MERGE_STORE} is missing; reviewed extents cannot be replayed")
    store = tomllib.loads(MERGE_STORE.read_text(encoding="utf-8"))
    binary_hash = hashlib.sha256(decompile.ORIGINAL.read_bytes()).hexdigest()
    by_va = {int(row["va"]): row for row in rows}
    for entry in store.get("span", []):
        va = int(str(entry["va"]), 16)
        old_size = int(entry["old_size"])
        new_size = int(entry["new_size"])
        row = by_va.get(va)
        if row is None:
            raise SystemExit(f"span {entry['va']}: no discovered row for it")
        current = int(row["size"])
        if current != old_size:
            raise SystemExit(
                f"span {entry['va']}: discovery reads {current}, the store records {old_size}"
            )
        row["size"] = new_size
        event = {
            "old_size": old_size,
            "new_size": new_size,
            "reason": str(entry["reason"]),
            "binary_hash": binary_hash,
            "changed_at": str(entry["changed_at"]),
        }
        row["extent_history"] = [*row.get("extent_history", []), event]
    return rows


def inventory() -> list[dict[str, object]]:
    """`[{va, size, name}]` for every procedure in the program segments."""
    image = decompile.Image(decompile.ORIGINAL)
    classes = decompile.form_classes_by_segment(image)
    rows: list[dict[str, object]] = []
    for segment in PROGRAM_SEGMENTS:
        for function in decompile.discover(image.segments[segment], classes.get(segment, [])):
            rows.append({
                "va": va(segment, function.offset),
                "size": function.size,
                "name": f"func_{va(segment, function.offset):08x}",
            })
    rows = apply_merges(rows)
    rows = apply_spans(rows)
    rows.sort(key=lambda row: int(row["va"]))
    return rows


def render() -> str:
    return json.dumps(inventory(), indent=2) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true",
                        help="fail when the inventory on disk is stale")
    args = parser.parse_args()

    text = render()
    if args.check:
        if not OUT.is_file() or OUT.read_text(encoding="utf-8") != text:
            print(f"{OUT} is stale; run python3 tools/gen_functions_json.py", file=sys.stderr)
            return 1
        print(f"{OUT} is current ({len(inventory())} functions)")
        return 0
    OUT.write_text(text, encoding="utf-8")
    print(f"wrote {OUT}: {len(inventory())} functions")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
