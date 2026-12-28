#!/usr/bin/env python3
"""Write a decompilati.onl report.json from the committed status.json receipt."""
from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STATUS_JSON = ROOT / "status.json"
DEFAULT_OUTPUT = ROOT / "report.json"

# Game functions only; library-derived procedures stay out, as in the status graphs.
AREAS = (
    ("HOLIDAY.EXE", "measurement", "procedures"),
    ("HOLIDAYE.EXE", "english_measurement", "english_procedures"),
)


def _int(value: object, label: str) -> int:
    if not isinstance(value, int) or isinstance(value, bool) or value < 0:
        raise SystemExit(f"{label} must be a non-negative integer")
    return value


def _game_functions(status: dict, key: str) -> tuple[int, int]:
    counts = status.get(key)
    if not isinstance(counts, dict):
        raise SystemExit(f"status.json has no {key}")
    if key == "procedures":
        total = sum(_int(counts.get(name, 0), f"{key}.{name}")
                    for name in ("candidate", "empty_stub", "unbound"))
        matching = _int(counts.get("exact", 0), f"{key}.exact") + _int(counts.get("reloc", 0), f"{key}.reloc")
    else:
        matching = _int(counts.get("exact", 0), f"{key}.exact")
        total = matching + _int(counts.get("other", 0), f"{key}.other")
    if matching > total:
        raise SystemExit(f"{key}: matching functions exceed the game-function total")
    return total, matching


def _code(measurement: dict, label: str) -> dict[str, int]:
    total = _int(measurement.get("reference_bytes"), f"{label}.reference_bytes")
    matching = _int(measurement.get("same_offset_bytes"), f"{label}.same_offset_bytes")
    if matching > total:
        raise SystemExit(f"{label}: matching bytes exceed the file size")
    linked = total if measurement.get("raw_exact") is True else 0
    return {
        "total": total,
        "matching": matching,
        "non_matching": 0,
        "linked": linked,
    }


def area(status: dict, name: str, measurement_key: str, functions_key: str) -> dict:
    measurement = status.get(measurement_key)
    if not isinstance(measurement, dict):
        raise SystemExit(f"status.json has no {measurement_key}; run make status-measure")
    functions_total, functions_matching = _game_functions(status, functions_key)
    return {
        "name": name,
        "code": _code(measurement, measurement_key),
        "functions": {"total": functions_total, "matching": functions_matching},
    }


def _sum_code(areas: list[dict]) -> dict[str, int]:
    keys = ("total", "matching", "non_matching", "linked")
    return {key: sum(item["code"][key] for item in areas) for key in keys}


def _sum_functions(areas: list[dict]) -> dict[str, int]:
    return {
        "total": sum(item["functions"]["total"] for item in areas),
        "matching": sum(item["functions"]["matching"] for item in areas),
    }


def validate(report: dict) -> None:
    if report.get("unit") != "bytes":
        raise SystemExit('report unit must be "bytes"')
    blocks = [("code", report.get("code")), ("functions", report.get("functions"))]
    for item in report.get("areas") or []:
        if not isinstance(item, dict) or not item.get("name"):
            raise SystemExit("each area needs a name")
        blocks.append((f"{item['name']} code", item.get("code")))
        blocks.append((f"{item['name']} functions", item.get("functions")))
    for label, block in blocks:
        if not isinstance(block, dict):
            raise SystemExit(f"{label} is missing")
        if "total" in block and "matching" in block and "non_matching" in block:
            total = _int(block["total"], f"{label}.total")
            matching = _int(block["matching"], f"{label}.matching")
            non_matching = _int(block["non_matching"], f"{label}.non_matching")
            linked = _int(block.get("linked", 0), f"{label}.linked")
            if matching + non_matching > total:
                raise SystemExit(f"{label}: matching + non_matching exceeds total")
            if linked > total:
                raise SystemExit(f"{label}: linked exceeds total")
        elif "total" in block and "matching" in block:
            total = _int(block["total"], f"{label}.total")
            matching = _int(block["matching"], f"{label}.matching")
            if matching > total:
                raise SystemExit(f"{label}: matching exceeds total")
        else:
            raise SystemExit(f"{label} is incomplete")


def report(status: dict | None = None) -> dict:
    data = json.loads(STATUS_JSON.read_text()) if status is None else status
    areas = [area(data, name, measurement, functions) for name, measurement, functions in AREAS]
    payload = {
        "unit": "bytes",
        "code": _sum_code(areas),
        "functions": _sum_functions(areas),
        "areas": areas,
    }
    validate(payload)
    return payload


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--check", action="store_true", help="validate an existing report.json")
    args = parser.parse_args()
    if args.check:
        validate(json.loads(args.output.read_text()))
        print(f"{args.output} matches the decompilati.onl report schema")
        return 0
    payload = report()
    args.output.write_text(json.dumps(payload, indent=2) + "\n")
    print(f"Wrote {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
