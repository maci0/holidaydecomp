#!/usr/bin/env python3
"""Bind the native inventory to reconstructed Pascal through Rebrew's managed API."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re

import gen_tree
from rebrew.config import load_config
from rebrew.metadata.functions import load_metadata, record_function_rows
from rebrew.metadata.binding_history import retired_binding

ROOT = Path(__file__).resolve().parent.parent


def layout() -> dict:
    from rebrew.formats.ne_analysis import NeImage
    image = NeImage(gen_tree.ORIGINAL)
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


def body_state(body: str) -> str:
    text = re.sub(r"\{.*?\}|\(\*.*?\*\)|//[^\n]*", "", body, flags=re.S)
    # An empty old-object destructor still emits the compiler lifecycle protocol.
    if re.match(r"\s*destructor\b", text, re.I):
        return "candidate"
    return "empty stub" if re.search(r"\bbegin\s*end\s*;\s*$", text, re.I) else "candidate"


def definition_file(segment: int, unit: str, symbol: str) -> str:
    if segment == 0:
        unit = "BACKGROU"
        if symbol in gen_tree.STATE_IO_PROCEDURES:
            unit = "STATEIO"
        elif symbol in gen_tree.DUMMY_PROCEDURES:
            unit = "DUMMY"
    return f"src/main/{unit}.PAS"


def rows() -> list[dict]:
    inventory = json.loads((ROOT / "src/main/function_structure.json").read_text())
    current = load_metadata(ROOT)
    bindings = {}
    names = {}
    for segment, unit, classes, _ in gen_tree.generated_units():
        definitions = {}
        free = gen_tree._RECOVERED_FREE_BODIES.get(segment, [])
        if segment == 4:
            addresses = gen_tree.native_function_offsets(4)
            free = [row for row in free if gen_tree.segment4_unit_for(
                gen_tree.pascal_definition_name(row[0]), addresses) == unit]
        if segment == 5:
            addresses = gen_tree.native_function_offsets(5)
            free = [row for row in free if gen_tree.segment5_unit_for(
                gen_tree.pascal_definition_name(row[0]), addresses) == unit]
        if segment == 7:
            addresses = gen_tree.native_function_offsets(7)
            free = [row for row in free if gen_tree.segment7_unit_for(
                gen_tree.pascal_definition_name(row[0]), addresses) == unit]
        for declaration, body, _ in free:
            match = re.match(r"(?:procedure|function|constructor|destructor)\s+([\w.]+)", declaration, re.I)
            if match:
                symbol = match[1]
                if symbol in definitions:
                    raise ValueError(f"duplicate Pascal definition: {symbol}")
                definitions[symbol] = body
        for (owner, method), body in gen_tree._RECOVERED_METHOD_BODIES.items():
            if owner in classes:
                definitions[f"{owner}.{method}"] = body
        # Reviewed metadata owns overrides whose Pascal names do not encode a VA.
        for (module, va), stored in current.items():
            symbol = stored.get("symbol", "")
            owner = definition_file(segment, unit, symbol)
            if module == "MAIN" and stored.get("file") == owner and symbol in definitions:
                bindings[va] = (owner, symbol, body_state(definitions[symbol]))
                names[va] = stored.get("name", symbol)
        for symbol, body in definitions.items():
            match = re.fullmatch(r"(?:\w+\.)?(Proc(\d+)_([0-9A-F]+))", symbol, re.I)
            if not match or int(match[2]) != segment:
                continue
            va = segment * 0x10000 + int(match[3], 16)
            stored = current.get(("MAIN", va), {})
            # An old free wrapper cannot reactivate a retired or replaced claim.
            if stored.get("binding_history") or (stored.get("file") and stored.get("symbol") != symbol):
                continue
            owner = definition_file(segment, unit, symbol)
            bindings.setdefault(va, (owner, symbol, body_state(body)))
            names.setdefault(va, match[1])
    if gen_tree.ORIGINAL.is_file():
        import decompile
        image = decompile.Image(gen_tree.ORIGINAL)
        for segment, unit, classes, _ in gen_tree.generated_units():
            for owner in classes:
                for method, offset in decompile.published_methods(image.segments[segment], owner):
                    body = gen_tree._RECOVERED_METHOD_BODIES.get((owner, method), "")
                    state = "candidate" if body.strip() else "empty stub"
                    bindings[segment * 0x10000 + offset] = (
                        f"src/main/{unit}.PAS", f"{owner}.{method}", state,
                    )
                for (cls, method), body in gen_tree._RECOVERED_METHOD_BODIES.items():
                    if cls == owner and re.fullmatch(r"M[0-9A-F]+", method):
                        bindings[segment * 0x10000 + int(method[1:], 16)] = (
                            f"src/main/{unit}.PAS", f"{owner}.{method}", body_state(body),
                        )
    else:
        # RTTI addresses were imported with the local reference; preserve them on asset-free clones.
        for (module, va), stored in current.items():
            name = stored.get("name", "")
            if module == "MAIN" and "." in name and stored.get("file"):
                state = "candidate" if stored.get("note") == "Source body: candidate; not a byte-match verdict." else "empty stub"
                bindings[va] = (stored["file"], name, state)
    bindings[0x43] = ("src/main/HOLIDAY.DPR", "HOLIDAY", "candidate")
    if "procedure StopTV;" in gen_tree._RECOVERED_METHOD_LOCALS.get(("TFernseher", "FormKeyDown"), ""):
        bindings[0x926B7] = ("src/main/MONITOR.PAS", "StopTV", "candidate")
    for va, parent, child in ((0x160002, "RaiseHeightWithinBounds", "RaiseHeightRecursive"),
                              (0x161162, "LowerHeightAboveZero", "LowerHeightRecursive"),
                              (0x1612C7, "LowerTerrainVertexWithCost", "PropagateTerrainLower"),
                              (0x161C54, "LowerTerrainVertexFree", "PropagateFreeTerrainLower"),
                              (0x1623C3, "RebuildLandRegions", "FloodFillLandRegion"),
                              (0x1622DD, "RebuildLandRegions", "PushState"),
                              (0x16233B, "RebuildLandRegions", "PopState"),
                              (0x16239A, "RebuildLandRegions", "SetCell"),
                              (0x164885, "ChooseRiverDirectionByHeight", "GetRiverCandidateHeightScore"),
                              (0x164C06, "EraseFailedRiver", "StepToAdjacentRiverTileForErasure"),
                              (0x160ACE, "RaiseTerrainVertexFree", "EnqueueFreeRaisedTerrainCell"),
                              (0x160B04, "RaiseTerrainVertexFree", "ValidateFreeRaiseTerrainCell"),
                              (0x160BA3, "RaiseTerrainVertexFree", "PropagateFreeTerrainRaise"),
                              (0x1601F0, "RaiseTerrainVertexWithCost", "IsRaisedTerrainCellQueued"),
                              (0x16025B, "RaiseTerrainVertexWithCost", "EnqueueRaisedTerrainCell"),
                              (0x160291, "RaiseTerrainVertexWithCost", "ValidateRaiseTerrainCell"),
                              (0x1603FA, "RaiseTerrainVertexWithCost", "PropagateTerrainRaise"),
                              (0x16375A, "RaiseRandomTerrainPolygon", "RasterizeTerrainPolygonEdge"),
                              (0x16517B, "ApplyInitialCoarseMapEffects", "ApplyInitialCoarseCellEffects"),
                              (0x165653, "LoadMapDataGrids", "ReadMapDataGrid")):
        if any(re.match(rf"(?:function|procedure)\s+{parent}\b", declaration)
               and re.search(rf"\b(?:function|procedure)\s+{child}\b", body)
               for declaration, body, _ in gen_tree._RECOVERED_FREE_BODIES.get(22, [])):
            bindings[va] = ("src/main/MAP.PAS", child, "candidate")
    if any(declaration == "procedure DispatchAccountingTick;"
           and "procedure AdvancePlacementCountdowns;" in body
           for declaration, body, _ in gen_tree._RECOVERED_FREE_BODIES.get(1, [])):
        bindings[0x15212] = ("src/main/ABRECHNE.PAS", "AdvancePlacementCountdowns", "candidate")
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
        if gen_tree.ORIGINAL.exists():
            path = ROOT / "layout/main/segments.json"
            if not path.exists() or json.loads(path.read_text()) != layout():
                print("NE segment metadata is stale; run make metadata")
                return 1
        print(f"Rebrew metadata current: {len(wanted)} native procedures")
    elif args.dry_run:
        print(f"Would record {len(wanted)} native procedures")
    else:
        record_function_rows(directory, wanted, overwrite_name=True, updated_by="intake")
        if gen_tree.ORIGINAL.exists():
            path = ROOT / "layout/main/segments.json"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(json.dumps(layout(), indent=2) + "\n")
        print(f"Recorded {len(wanted)} native procedures; no match statuses assigned")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
