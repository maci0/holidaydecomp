#!/usr/bin/env python3
"""Render the README status graphs from Rebrew status and status.json."""
from __future__ import annotations

import argparse
import base64
import json
import os
import re
from collections.abc import Iterator
from html import escape
from itertools import groupby
from pathlib import Path
from typing import Any

import rebrew
from rebrew.config import load_config
from rebrew.coverage import progress_svg
from rebrew.status.collect import collect_status

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
STATUS_JSON = ROOT / "status.json"
# Status graphs track the two main game editions; holiuvbe is rebuilt separately via make holiuvbe.
TARGETS = {"main": "measurement", "english": "english_measurement"}

FONTS = ASSETS / "brand/fonts"
INK, MUTED, SAND, LAGOON, TRACK = "#05202b", "#3d5662", "#fff1d2", "#12b5b0", "#ead6a6"
BAND = 8
# Neighbours in the legend stay apart for colour-blind readers, and every colour has 3:1 on sand.
COLORS = {
    "EXACT": "#008c7a", "RELOC": "#7a4fc0", "ASSEMBLY": "#a87400", "LIBRARY": "#1f66c2", "PROVEN": "#4b8a1e",
    "NEAR_MATCHING": "#b8408a", "SIZE_MISMATCH": "#d9551e", "PENDING": "#8a7a55", "COMPILE_ERROR": "#a01235",
}
WIDTH, LEFT, RIGHT = 720, 28, 692
BAR = 560
PITCH, COLUMNS = 6, 111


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


def page(rebrew_svg: str, heading: str, subtitle: str, body: list[str], height: float) -> str:
    """A sheet in the project's colours, with the title and the full description of Rebrew's own graph.

    Fonts are embedded because GitHub shows the file as an image, which loads nothing else.
    """
    described = re.search(r'<title id="title">.*</desc>', rebrew_svg, re.S)
    if described is None:
        raise SystemExit("Rebrew's graph has no title and description")
    faces = "".join(
        f"@font-face{{font-family:{family};src:url(data:font/woff2;base64,{base64.b64encode((FONTS / file).read_bytes()).decode()})}}"
        for family, file in (("display", "BarlowCondensed-ExtraBold-graphs.woff2"), ("text", "HolidaySans-graphs.woff2"))
    )
    style = (
        f'{faces}text{{font:15px text,"IBM Plex Sans","Segoe UI",sans-serif;fill:{MUTED}}}'
        f'.d{{font:800 34px display,"Barlow Condensed","Arial Narrow",sans-serif;fill:{INK}}}.n{{font-size:27px}}'
        f".b{{font-weight:600;fill:{INK}}}.e{{text-anchor:end}}"
        "@media(forced-colors:active){text{fill:CanvasText}path,line{stroke:CanvasText}rect{stroke:CanvasText;fill:none}}"
    )
    return "\n".join([
        f'<svg xmlns="http://www.w3.org/2000/svg" xml:lang="en" width="{WIDTH}" height="{height:g}" '
        f'viewBox="0 0 {WIDTH} {height:g}" role="img" aria-labelledby="title description"><style>{style}</style>',
        described[0],
        f'<defs><clipPath id="card"><rect x="1" y="1" width="{WIDTH - 2}" height="{height - 2:g}" rx="4"/></clipPath></defs>',
        '<g clip-path="url(#card)">',
        f'<rect x="1" y="1" width="{WIDTH - 2}" height="{height - 2:g}" fill="{SAND}"/>',
        f'<rect x="1" y="1" width="{WIDTH - 2}" height="{BAND}" fill="{LAGOON}"/>',
        f'<path d="M1 {1 + BAND}H{WIDTH - 1}" stroke="{INK}" stroke-width="2"/>',
        "</g>",
        f'<rect x="1" y="1" width="{WIDTH - 2}" height="{height - 2:g}" rx="4" fill="none" stroke="{INK}" stroke-width="2"/>',
        text(LEFT, 54, heading, "d"),
        text(RIGHT, 54, f"rebrew {rebrew.__version__}", "e"),
        text(LEFT, 79, subtitle),
        *body,
        "</svg>",
    ]) + "\n"


def text(x: float, y: float, value: str, style: str = "") -> str:
    return f'<text x="{x:g}" y="{y:g}"{f" class={chr(34)}{style}{chr(34)}" if style else ""}>{escape(value)}</text>'


def section(y: float, name: str, remark: str) -> list[str]:
    return [f'<path d="M{LEFT} {y:g}H{RIGHT}" stroke="{INK}" stroke-width="2"/>',
            text(LEFT, y + 32, name, "d n"), text(RIGHT, y + 30, remark, "e")]


def status_graph(report: dict[str, Any], rebrew_svg: str) -> str:
    body: list[str] = []
    y = 104
    for name, target in report["targets"].items():
        functions, file = target["functions"]["total"], target["file"]
        assembly = target["naked_matched"]
        matched = target["status"].get("EXACT", 0) + target["status"].get("RELOC", 0)
        body += section(y, name, f"{assembly:,} assembly matches · {functions - matched:,} functions still to match")
        y += 62
        for label, unit, count, total in (
            ("Code accounting", "bytes", target["accounted_text_bytes"], target["total_text_bytes"]),
            ("C function matches", "functions", matched - assembly, functions),
            ("Raw file, original offsets", "bytes", file["matched_bytes"], file["total_bytes"]),
        ):
            # Round down, so that only a complete measure reads 100%.
            permille, width = 1000 * count // total, BAR * count // total
            body += [text(LEFT, y, label, "b"),
                     text(LEFT + BAR, y, f"{count:,} / {total:,} {unit}", "e"),
                     f'<rect x="{LEFT}" y="{y + 9}" width="{BAR}" height="12" rx="2" fill="{TRACK}"/>',
                     f'<rect x="{LEFT}" y="{y + 9}" width="{width}" height="12" rx="2" fill="{COLORS["EXACT"]}"/>',
                     text(RIGHT, y + 21, f"{permille // 10}.{permille % 10}%", "d n e")]
            y += 46
        equal = file["matched_bytes"] == file["total_bytes"]
        if equal:
            body.append(f'<path d="M{LEFT + 1} {y - 7}l5 5 9-10" fill="none" stroke="{COLORS["EXACT"]}" stroke-width="3"/>')
        body.append(text(LEFT + (24 if equal else 0), y - 2,
                         f"Raw file {'equals' if equal else 'differs from'} reference", "b"))
        y += 24
    body += notes(y, "Code accounting includes libraries and padding.",
                  "C counts exclude whole-function assembly. PROVEN is not a byte match.",
                  "Stored verdicts and existing images; not fresh verification.")
    return page(rebrew_svg, "Reconstruction metrics",
                "Code bytes, function counts and raw-file agreement · separate measures", body, y + 86)


def notes(y: float, *lines: str) -> list[str]:
    rule = f'<path d="M{LEFT} {y}H{RIGHT}" stroke="{INK}"/>'
    return [rule, *(text(LEFT, y + 24 + 20 * i, line) for i, line in enumerate(lines))]


def blocks(states: list[str], top: int) -> Iterator[str]:
    """Neighbours of one state share a dashed line. Pending blocks are smaller, relocated ones hollow."""
    runs: dict[str, list[str]] = {}
    for row in range(0, len(states), COLUMNS):
        y, x = top + row // COLUMNS * PITCH + PITCH / 2, LEFT
        for state, group in groupby(states[row:row + COLUMNS]):
            count = len(list(group))
            inset = 1 if state == "PENDING" else 0
            runs.setdefault(state, []).append(f"M{x + inset} {y:g}h{count * PITCH - 1 - 2 * inset}")
            x += count * PITCH
    for state, lines in runs.items():
        size = 3 if state == "PENDING" else 5
        yield (f'<path d="{"".join(lines)}" stroke="{COLORS[state]}" stroke-width="{size}" '
               f'stroke-dasharray="{size} {PITCH - size}"/>')
        if state == "RELOC":
            yield f'<path d="{"".join(lines)}" stroke="{SAND}" stroke-dasharray="0 2 1 3"/>'


def function_map(rows: dict[str, list[tuple[int, str]]], rebrew_svg: str) -> str:
    body: list[str] = []
    y = 104
    for name, functions in rows.items():
        body += section(y, name, f"{len(functions):,} blocks, including libraries")
        body += blocks([state for _, state in sorted(functions)], y + 46)
        y += 46 + -(-len(functions) // COLUMNS) * PITCH + 24
    body.append(f'<path d="M{LEFT} {y - 6}H{RIGHT}" stroke="{INK}"/>')
    for i, (state, (_, label)) in enumerate(progress_svg.MAP_COLORS.items()):
        x, line = LEFT + i % 5 * 134, y + 18 + i // 5 * 24
        size = 7 if state == "PENDING" else 11
        body.append(f'<path d="M{x + (11 - size) / 2:g} {line - 5}h{size}" stroke="{COLORS[state]}" stroke-width="{size}"/>')
        if state == "RELOC":
            body.append(f'<path d="M{x + 3} {line - 5}h5" stroke="{SAND}" stroke-width="5"/>')
        body.append(text(x + 19, line, label))
    y += 60
    body += notes(y, "Library and PROVEN blocks do not count as C byte matches.", "Blocks do not measure code size.")
    return page(rebrew_svg, "Function map", "One block per function · left to right, in address order", body, y + 66)


def graphs(report: dict[str, Any]) -> dict[Path, str]:
    label = f"rebrew {rebrew.__version__}"
    # collect_map loads each target's config relative to the working directory.
    os.chdir(ROOT)
    rows = progress_svg.collect_map(report)
    # Rebrew's renderers check the counts and describe them in words for screen readers.
    return {
        ASSETS / "reconstruction-status.svg": status_graph(report, progress_svg.render(report, label)),
        ASSETS / "function-map.svg": function_map(rows, progress_svg.render_map(rows, label)),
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
