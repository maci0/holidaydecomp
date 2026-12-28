#!/usr/bin/env python3
"""Generate STATUS.md and status.json from tracked source and Rebrew metadata."""
from __future__ import annotations

import argparse
from collections import Counter
import hashlib
import json
import re
from pathlib import Path

import unit_names
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
JSON_PATH = ROOT / "status.json"
DOC = ROOT / "STATUS.md"
# The 1997 editions next to MAIN: target -> heading, original file, packaged rebuild, metadata module.
EDITIONS = {
    "english": ("English", "original/holiday_en.exe", "dist/HOLIDAYE.EXE", "ENGLISH"),
    "erweitert": ("German expanded", "original/holiday_erw.exe", "dist/HOLIDAYX.EXE", "ERWEITERT"),
    "japan": ("English, Japanese disc,", "original/holiday_jp.exe", "dist/HOLIDAYJ.EXE", "ENGLISH"),
}


def source_paths() -> list[Path]:
    names = {f"{unit}.PAS" for _, unit, _, _ in unit_names.SOURCE_UNITS}
    names.update(("STATEIO.PAS", "HOLIDAY.DPR"))
    return [ROOT / "src/main" / name for name in sorted(names)]


def source_hash() -> str:
    digest = hashlib.sha256()
    paths = source_paths() + [ROOT / p for p in (
        "tools/gen_data.py", "tools/gen_pools.py",
        "tools/gen_tables.py", "tools/dfm_extract.py",
        "tools/gen_forms.py", "src/forms/layouts.json",
        "build.sh", "rebrew-project.toml", "uv.lock",
        "src/main/library/WINPROCS.INC",
        "tools/optimize_executable.py", "tools/delphi_disc.py",
        "tools/prepare_build_inputs.py",
        "src/runtime/GRAPHICS.PAS", "src/runtime/SDKPRIM.INC",
    )]
    paths += sorted((ROOT / "src/data").glob("*.INC"))
    paths.append(ROOT / "src/data/icon.json")
    for path in sorted(paths):
        digest.update(path.relative_to(ROOT).as_posix().encode() + b"\0" + path.read_bytes())
    return digest.hexdigest()


def library_text_bytes(link_map: Path) -> int:
    """Code bytes of the units in DCC's map that have no source here: the Delphi library."""
    units = {path.stem.upper() for path in source_paths()}
    segments = re.findall(r"^ \w{4}:\w{4}\s+(\w+)H\s+(\S+)\s+CODE\s*$", link_map.read_text("latin-1"), re.M)
    if not units <= {name.upper() for _, name in segments}:
        raise SystemExit(f"{link_map} lacks some source units; rebuild it")
    return sum(int(size, 16) for size, name in segments if name.upper() not in units)


def report(measure: bool = False) -> dict:
    fingerprint = source_hash()
    units = {f"src/main/{name}.PAS": Counter() for _, name, _, _ in unit_names.SOURCE_UNITS}
    totals = Counter()
    modules = {module: Counter() for *_, module in EDITIONS.values()}
    for (module, _), entry in load_metadata(ROOT).items():
        if module in modules:
            modules[module]["library" if entry.get("kind") == "LIBRARY" else "exact" if entry.get("status") == "EXACT" else "other"] += 1
        if module != "MAIN":
            continue
        file = entry.get("file")
        note = entry.get("note", "")
        state = "unbound"
        if entry.get("kind") == "LIBRARY":
            state = "library"
        elif file:
            state = "candidate" if note == "Source body: candidate; not a byte-match verdict." else "empty_stub"
            units.setdefault(file, Counter())[state] += 1
        totals[state] += 1
        if entry.get("status") in {"EXACT", "RELOC"}:
            totals[entry["status"].lower()] += 1
    measurement = None
    edition_measurements = dict.fromkeys(EDITIONS)
    if JSON_PATH.exists():
        previous = json.loads(JSON_PATH.read_text())
        if previous.get("source_sha256") == fingerprint:
            measurement = previous.get("measurement")
            edition_measurements = {target: previous.get(f"{target}_measurement") for target in EDITIONS}
    def measure_image(target, reference, artifact, raw):
        from rebrew.config import load_config
        from rebrew.formats import ne_analysis
        from rebrew.status.collect import collect_status
        accounting = collect_status(load_config(root=ROOT, target=target)).to_dict()
        original = ne_analysis.NeImage(ROOT / reference)
        rebuilt = ne_analysis.NeImage(ROOT / artifact)
        covered, total, segments = ne_analysis.comparison_content(original, rebuilt, 16)
        return {
            "metric": "whole-file matching-window union", "window": 16,
            "artifact": artifact, "stage": "stock W8LOSS output",
            "raw_input_sha256": hashlib.sha256((ROOT / raw).read_bytes()).hexdigest(),
            "covered_bytes": covered, "reference_bytes": total,
            "same_offset_bytes": sum(a == b for a, b in zip(original.data, rebuilt.data)),
            "rebuilt_bytes": len(rebuilt.data), "raw_exact": original.data == rebuilt.data,
            "reference_sha256": hashlib.sha256(original.data).hexdigest(),
            "rebuilt_sha256": hashlib.sha256(rebuilt.data).hexdigest(),
            "segments": [{"index": index, "bytes": size, "covered_bytes": count}
                         for index, size, count in segments],
            "matched_text_bytes": accounting["matched_bytes"],
            "library_text_bytes": library_text_bytes((ROOT / raw).with_suffix(".MAP")),
            "total_text_bytes": accounting["total_text_bytes"],
        }

    if measure:
        measurement = measure_image("main", "original/holiday.exe", "dist/HOLIDAY.EXE", "bin/main/HOLIDAY.EXE")
        for target, (_, reference, artifact, _) in EDITIONS.items():
            if (ROOT / reference).is_file() and (ROOT / artifact).is_file():
                edition_measurements[target] = measure_image(target, reference, artifact, f"bin/{target}/HOLIDAY.EXE")
    return {
        "target": "main", "source_sha256": fingerprint,
        "source_files": len(source_paths()), "procedures": dict(sorted(totals.items())),
        **{f"{target}_procedures": dict(sorted(modules[module].items())) for target, (*_, module) in EDITIONS.items()},
        "form_layouts": len(json.loads((ROOT / "src/forms/layouts.json").read_text())["forms"]),
        "units": [{"file": file, "candidate": counts["candidate"], "empty_stub": counts["empty_stub"]}
                  for file, counts in units.items()],
        "measurement": measurement,
        **{f"{target}_measurement": measured for target, measured in edition_measurements.items()},
    }


def render(data: dict) -> str:
    counts = data["procedures"]
    total = sum(counts.get(key, 0) for key in ("candidate", "empty_stub", "unbound", "library"))
    lines = [
        "# Decompilation status", "", "Generated by `tools/gen_status.py`; update with `make status`.", "",
        f"Main tracks **{data['source_files']} Pascal/project files** and **{total} native procedures**.", "",
        f"[src/forms](src/forms/README.md) tracks **{data['form_layouts']} asset-free layouts**.", "",
        "| Source state | Procedures |", "| --- | ---: |",
        f"| Non-empty source candidates | {counts.get('candidate', 0)} |",
        f"| Empty source bodies | {counts.get('empty_stub', 0)} |",
        f"| No source definition bound | {counts.get('unbound', 0)} |",
        f"| Library-derived procedures | {counts.get('library', 0)} |",
        f"| Recorded raw EXACT verdicts | {counts.get('exact', 0)} |",
        f"| Recorded relocation-masked RELOC verdicts | {counts.get('reloc', 0)} |", "",
        "Non-empty bodies contain code. Completeness, correctness and byte agreement need separate evidence.",
        "Count library procedures separately from game reversing progress.",
        "Rebrew defaults unverified bindings to STUB; its source coverage includes empty stubs.",
        "Historical probes carry no verified function verdicts.", "",
        "## Current build measurement", "",
    ]
    measurement = data["measurement"]
    if measurement:
        covered, size = measurement["covered_bytes"], measurement["reference_bytes"]
        if measurement.get("artifact"):
            lines += [f"Measured artifact: `{measurement['artifact']}` ({measurement['stage']}). "
                      "Raw DCC output remains in `bin/main/HOLIDAY.EXE` for source checks.", ""]
        lines += [
            f"**{covered:,}/{size:,} bytes ({100 * covered / size:.2f}%)** overlap in exact 16-byte windows.",
            f"Same-offset bytes: {measurement['same_offset_bytes']:,}/{size:,}. "
            f"Rebuild size: {measurement['rebuilt_bytes']:,} bytes. "
            f"Complete-file equality: **{'yes' if measurement['raw_exact'] else 'no'}**.", "",
            "Matches can occur at different offsets. Source/input hashes and segment overlap are in [status.json](status.json).", "",
        ]
    else:
        lines += ["No build measurement for these sources. Build locally, then run `make status-measure`.", ""]
    for target, (title, *_) in EDITIONS.items():
        measured = data.get(f"{target}_measurement")
        if not measured:
            continue
        procedures = data[f"{target}_procedures"]
        lines += [f"## {title} packaged image", "",
                  f"Tracks **{sum(procedures.values())} native procedures**: {procedures.get('exact', 0)} recorded raw EXACT, "
                  f"{procedures.get('library', 0)} library-derived, {procedures.get('other', 0)} other.", "",
                  f"Same-offset bytes: {measured['same_offset_bytes']:,}/{measured['reference_bytes']:,}. "
                  f"Complete-file equality: **{'yes' if measured['raw_exact'] else 'no'}**.", "",
                  f"SHA-256: `{measured['rebuilt_sha256']}`.", ""]
    lines += [
        "Binary overlap includes library code, data and resources; it is **not a percentage decompiled**.", "",
        "## By source unit", "", "| Unit | Non-empty candidates | Empty stubs |",
        "| --- | ---: | ---: |",
    ]
    for row in data["units"]:
        path = row["file"]
        lines.append(f"| [{Path(path).name}]({path}) | {row['candidate']} | {row['empty_stub']} |")
    lines += [
        "", "## Remaining work", "",
        "- Review native source bindings, genuine empty routines and declaration-only dispatch views.",
        "- Verify native behavior and per-procedure bindings before recording function verdicts.",
        "- Resolve original field types, object ownership, near/far calls and compiler layout differences.",
        "- Migrate reviewed global ownership into `rebrew-data.toml`; it currently has no verified data rows.",
        "", "Use `rebrew status --json` and `rebrew todo --json` for the managed function inventory.",
        "Native checks require your own reference and Delphi toolchain. Full gameplay parity is unverified.", "",
    ]
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--measure", action="store_true", help="measure the local reference and rebuilt images")
    args = parser.parse_args()
    data = report(args.measure)
    outputs = {JSON_PATH: json.dumps(data, indent=2) + "\n", DOC: render(data)}
    if args.check:
        stale = [p.name for p, text in outputs.items() if not p.exists() or p.read_text() != text]
        if stale:
            print("Stale status tracker: " + ", ".join(stale) + "; run make status")
            return 1
        print("Decompilation status tracker current")
    else:
        for path, text in outputs.items():
            path.write_text(text)
        print("Updated STATUS.md and status.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
