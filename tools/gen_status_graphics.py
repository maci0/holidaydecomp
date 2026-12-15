#!/usr/bin/env python3
"""Render the README status graphs from Rebrew status and status.json."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
from typing import Any

import rebrew
from rebrew.config import load_config
from rebrew.coverage import progress_svg
from rebrew.status.collect import collect_status

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
STATUS_JSON = ROOT / "status.json"
# holiuvbe is a reference-only target with no reconstruction (rebrew-project.toml).
TARGETS = {"main": "measurement", "english": "english_measurement"}


def status_report(measurements: dict[str, Any]) -> dict[str, Any]:
    """Rebrew's status report, with each target's packaged-image comparison from status.json.

    Rebrew scores ``raw_link`` or ``build/<target>``; this project's final image is the
    W8LOSS output in dist/, measured by ``make status-measure``.
    """
    targets = {}
    for name, key in TARGETS.items():
        target = collect_status(load_config(root=ROOT, target=name)).to_dict()
        measured = measurements.get(key)
        if measured is None:
            raise SystemExit(f"status.json has no {key}; run make status-measure")
        # Code accounting reads the original executable, which CI does not have.
        target["accounted_text_bytes"] = measured["accounted_text_bytes"]
        target["total_text_bytes"] = measured["total_text_bytes"]
        target["file"] = {
            "matched_bytes": measured["same_offset_bytes"],
            "total_bytes": measured["reference_bytes"],
            "built": measured["artifact"],
        }
        targets[name] = target
    return {"targets": targets}


def graphs(report: dict[str, Any]) -> dict[Path, str]:
    label = f"rebrew {rebrew.__version__}"
    # collect_map loads each target's config relative to the working directory.
    os.chdir(ROOT)
    return {
        ASSETS / "reconstruction-status.svg": progress_svg.render(report, label),
        ASSETS / "function-map.svg": progress_svg.render_map(progress_svg.collect_map(report), label),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    outputs = graphs(status_report(json.loads(STATUS_JSON.read_text())))
    if args.check:
        stale = [p.name for p, text in outputs.items() if not p.exists() or p.read_text() != text]
        if stale:
            print("Stale status graphs: " + ", ".join(stale) + "; run make status-graphics")
            return 1
        print("Status graphs current")
    else:
        for path, text in outputs.items():
            path.write_text(text)
        print("Updated " + ", ".join(p.name for p in outputs))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
