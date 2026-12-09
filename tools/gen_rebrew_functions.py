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


def rows() -> list[dict]:
    inventory = json.loads((ROOT / "src/main/function_structure.json").read_text())
    current = load_metadata(ROOT)
    bindings = {}
    names = {}
    for va, (file, symbol, empty) in pascal_source.bindings("MAIN", ROOT).items():
        bindings[va] = (file, symbol, "empty stub" if empty else "candidate")
        stored = current.get(("MAIN", va), {})
        if stored.get("file") == file and stored.get("symbol") == symbol:
            names[va] = stored.get("name", symbol)
    result = []
    for native in inventory:
        va = int(native["va"])
        stored = current.get(("MAIN", va), {})
        if retired_binding(stored):
            result.append({"module": "MAIN", "va": va, "identity": {}, "fields": {
                "size": int(native["size"]), "note": stored.get("note", "Reviewed source claim retired."),
            }})
            continue
        identity = {"kind": "FUNCTION", "name": native["name"]}
        library = current.get(("MAIN", va), {})
        if library.get("kind") == "LIBRARY":
            identity.update(kind="LIBRARY", name=library.get("name", native["name"]))
        fields = {"size": int(native["size"]), "note": "No reconstructed definition bound."}
        if va in bindings:
            file, symbol, state = bindings[va]
            identity.update(file=file, name=names.get(va, symbol), symbol=symbol)
            fields["note"] = f"Source body: {state}; not a byte-match verdict."
        result.append({"module": "MAIN", "va": va, "identity": identity, "fields": fields})
    return result


def english_renames() -> list[dict]:
    """ENGLISH rows whose stored file or symbol disagrees with the `ADDRESS: ENGLISH` comment of
    an already bound routine: a source rename. Unbound comments stay for Rebrew to record."""
    current = load_metadata(ROOT)
    result = []
    for va, (file, symbol, _) in pascal_source.bindings("ENGLISH", ROOT).items():
        stored = current.get(("ENGLISH", va), {})
        if stored.get("symbol") and (stored.get("file"), stored.get("symbol")) != (file, symbol):
            result.append({"module": "ENGLISH", "va": va,
                           "identity": {"file": file, "name": symbol, "symbol": symbol}, "fields": {}})
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    directory = load_config(root=ROOT).metadata_dir
    wanted = rows()
    if args.check:
        current = load_metadata(directory)
        for row in wanted:
            stored = current.get((row["module"], row["va"]), {})
            expected = row["identity"] | row["fields"]
            if any(stored.get(key) != value for key, value in expected.items()):
                print(f"Rebrew metadata is stale at {row['va']:#x}; run make metadata")
                return 1
        # English bindings are recorded through Rebrew; the comments must agree with them.
        english = {va: (row["file"], row["symbol"]) for (module, va), row in current.items()
                   if module == "ENGLISH" and row.get("file") and row.get("symbol")}
        comments = {va: (file, symbol) for va, (file, symbol, _) in pascal_source.bindings("ENGLISH", ROOT).items()}
        for va in sorted(english.keys() ^ comments.keys() | {va for va in english if english[va] != comments.get(va)}):
            print(f"ENGLISH {va:#x}: metadata {english.get(va)} but source comment {comments.get(va)}")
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
        renames = english_renames()
        if renames:
            record_function_rows(directory, renames, overwrite_name=True, updated_by="intake")
        if ORIGINAL.exists():
            path = ROOT / "layout/main/segments.json"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(json.dumps(layout(), indent=2) + "\n")
        print(f"Recorded {len(wanted)} native procedures; no match statuses assigned")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
