#!/usr/bin/env python3
"""Bind the native inventory to reconstructed Pascal through Rebrew's managed API."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

import pascal_source
from rebrew.config import load_config
from rebrew.metadata.functions import load_metadata, record_function_rows
from rebrew.metadata.binding_history import retired_binding

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original" / "holiday.exe"
MODULES = ("MAIN", "ENGLISH", "ERWEITERT")


def layout() -> dict:
    from rebrew.formats.ne_analysis import NeImage
    image = NeImage(ORIGINAL)
    return {
        "target": "main", "format": "ne",
        "index_base": 0,
        "reference_sha256": hashlib.sha256(image.data).hexdigest(),
        "address_encoding": "zero-based segment * 0x10000 + offset",
        "segments": [
            {"index": s.index - 1, "number": s.index, "file_offset": s.file_offset, "bytes": s.length,
             "min_allocation": s.min_allocation, "flags": s.flags,
             "code": s.is_code, "on_disk": s.on_disk}
            for s in image.segment_records
        ],
    }


def rows(module: str = "MAIN") -> list[dict]:
    inventory = json.loads((ROOT / "src" / module.lower() / "function_structure.json").read_text())
    current = load_metadata(ROOT)
    bindings = {}
    names = {}
    for va, (file, symbol, empty) in pascal_source.bindings(module, ROOT).items():
        bindings[va] = (file, symbol, "empty stub" if empty else "candidate")
        stored = current.get((module, va), {})
        if stored.get("file") == file and stored.get("symbol") == symbol:
            names[va] = stored.get("name", symbol)
    if unknown := bindings.keys() - {int(native["va"]) for native in inventory}:
        raise SystemExit(f"{module} address comments that the inventory does not list: {', '.join(map(hex, sorted(unknown)))}")
    result = []
    for native in inventory:
        va = int(native["va"])
        stored = current.get((module, va), {})
        if retired_binding(stored):
            result.append({"module": module, "va": va, "identity": {}, "fields": {
                "size": int(native["size"]), "note": stored.get("note", "Reviewed source claim retired."),
            }})
            continue
        identity = {"kind": "FUNCTION", "name": native["name"]}
        if stored.get("kind") == "LIBRARY":
            identity.update(kind="LIBRARY", name=stored.get("name", native["name"]))
        fields = {"size": int(native["size"]), "note": "No reconstructed definition bound."}
        if va in bindings:
            file, symbol, state = bindings[va]
            identity.update(file=file, name=names.get(va, symbol), symbol=symbol)
            fields["note"] = f"Source body: {state}; not a byte-match verdict."
        result.append({"module": module, "va": va, "identity": identity, "fields": fields})
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    directory = load_config(root=ROOT).metadata_dir
    wanted = [row for module in MODULES for row in rows(module)]
    if args.check:
        current = load_metadata(directory)
        for row in wanted:
            stored = current.get((row["module"], row["va"]), {})
            expected = row["identity"] | row["fields"]
            if any(stored.get(key) != value for key, value in expected.items()):
                print(f"Rebrew metadata is stale at {row['va']:#x}; run make metadata")
                return 1
        stray = sorted(current.keys() - {(row["module"], row["va"]) for row in wanted})
        stray = [(module, va) for module, va in stray if module in MODULES]
        if stray:
            print(f"Rebrew metadata has procedures that no inventory lists: {', '.join(f'{m} {va:#x}' for m, va in stray)}")
            return 1
        if ORIGINAL.exists():
            path = ROOT / "layout/main/segments.json"
            if not path.exists() or json.loads(path.read_text()) != layout():
                print("NE segment metadata is stale; run make metadata")
                return 1
        print(f"Rebrew metadata current: {len(wanted)} native procedures")
    elif args.dry_run:
        print(f"Would record {len(wanted)} native procedures")
    else:
        record_function_rows(directory, wanted, overwrite_name=True, updated_by="intake")
        if ORIGINAL.exists():
            path = ROOT / "layout/main/segments.json"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(json.dumps(layout(), indent=2) + "\n")
        print(f"Recorded {len(wanted)} native procedures; no match statuses assigned")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
