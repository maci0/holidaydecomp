#!/usr/bin/env python3
"""Render the README status graphs from Rebrew status and status.json."""
from __future__ import annotations

import argparse
import base64
import json
import os
from collections import Counter
from collections.abc import Iterator
from html import escape
from itertools import groupby
from pathlib import Path
from typing import Any

import rebrew
from rebrew.config import load_config
from rebrew.coverage import progress_svg
from rebrew.metadata.functions import load_metadata
from rebrew.status.collect import collect_status

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
STATUS_JSON = ROOT / "status.json"
# The retail editions with code of their own; holiuvbe is rebuilt separately via make holiuvbe.
TARGETS = {
    "main": ("measurement", "German, 1996"),
    "english": ("english_measurement", "English, 1997"),
    "erweitert": ("erweitert_measurement", "German expanded, 1997"),
}
SAME_CODE = {"japan_measurement": ("English, Japanese disc, 1998", "Same code as the English game of 1997, other resources.")}

FONTS = ASSETS / "brand/fonts"
INK, MUTED, SAND, LAGOON, TRACK = "#05202b", "#3d5662", "#fff1d2", "#12b5b0", "#ead6a6"
BAND = 8
# Neighbours in the legend stay apart for colour-blind readers, and every colour has 3:1 on sand.
STATES = {
    "EXACT": ("#008c7a", "Exact"), "RELOC": ("#7a4fc0", "Relocated"), "ASSEMBLY": ("#a87400", "Assembly"),
    "LIBRARY": ("#1f66c2", "Library"), "PROVEN": ("#4b8a1e", "Proven only"), "NEAR_MATCHING": ("#b8408a", "Near match"),
    "SIZE_MISMATCH": ("#d9551e", "Size differs"), "PENDING": ("#8a7a55", "No verdict"),
    "COMPILE_ERROR": ("#a01235", "Compile error"),
}
WIDTH, LEFT, RIGHT = 720, 28, 692
BAR = 560
PITCH, COLUMNS = 6, 111


def function_rows() -> dict[str, list[tuple[int, str]]]:
    """Address and state of every procedure, from Rebrew's effective verdicts."""
    # collect_map loads each target's config relative to the working directory.
    os.chdir(ROOT)
    configs = {name: load_config(root=ROOT, target=name) for name in TARGETS}
    rows = progress_svg.collect_map({"targets": {name: collect_status(cfg).to_dict() for name, cfg in configs.items()}})
    metadata = load_metadata(ROOT)
    return {name: [(va, "LIBRARY" if metadata.get((cfg.module, va), {}).get("kind") == "LIBRARY" else state)
                   for va, state in rows[name]] for name, cfg in configs.items()}


def page(heading: str, subtitle: str, description: str, body: list[str], height: float) -> str:
    """A sheet in the project's colours.

    Fonts are embedded because GitHub shows the file as an image, which loads nothing else.
    """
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
        f'<title id="title">{escape(heading)}</title>',
        f'<desc id="description">{escape(description)}</desc>',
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


def share(y: float, label: str, count: int, total: int, unit: str) -> tuple[list[str], str]:
    """A labelled bar, and the same in words for screen readers."""
    if not 0 <= count <= total or not total:
        raise SystemExit(f"{label}: {count} of {total} {unit}; run make status-measure")
    # Round down, so that only a complete measure reads 100%.
    permille = 1000 * count // total
    percent = "100%" if permille == 1000 else f"{permille // 10}.{permille % 10}%"
    amount = f"{count:,} / {total:,} {unit}"
    return [text(LEFT, y, label, "b"), text(LEFT + BAR, y, amount, "e"),
            f'<rect x="{LEFT}" y="{y + 9}" width="{BAR}" height="12" rx="2" fill="{TRACK}"/>',
            f'<rect x="{LEFT}" y="{y + 9}" width="{BAR * count // total}" height="12" rx="2" fill="{STATES["EXACT"][0]}"/>',
            text(RIGHT, y + 21, percent, "d n e")], f"{label}: {amount} ({percent})."


def parts(y: float, label: str, total: int, pieces: list[tuple[str, str, int]]) -> tuple[list[str], str]:
    """A bar divided into (name, colour, bytes), with a line for each."""
    if min(count for _, _, count in pieces) < 0 or sum(count for _, _, count in pieces) != total:
        raise SystemExit(f"{label}: the parts do not add up to {total} bytes; run make status-measure")
    body = [text(LEFT, y, label, "b"), text(LEFT + BAR, y, f"{total:,} bytes", "e")]
    before = 0
    for i, (name, colour, count) in enumerate(pieces):
        x, end, line = LEFT + BAR * before // total, LEFT + BAR * (before + count) // total, y + 43 + 22 * i
        body += [f'<rect x="{x}" y="{y + 9}" width="{max(end - x - 1, 1)}" height="12" fill="{colour}"/>',
                 f'<path d="M{LEFT} {line - 5}h11" stroke="{colour}" stroke-width="11"/>',
                 text(LEFT + 19, line, name), text(LEFT + BAR, line, f"{count:,} bytes", "e")]
        before += count
    return body, f"{label}: {total:,} bytes. " + " ".join(f"{name}: {count:,}." for name, _, count in pieces)


def status_graph(measurements: dict[str, Any], rows: dict[str, list[tuple[int, str]]]) -> str:
    """Each packaged image against its original, as make status-measure found it (CI has no originals)."""
    body: list[str] = []
    words = []
    y = 104

    def file_match(key: str, title: str) -> dict[str, Any]:
        nonlocal y
        measured = measurements.get(key)
        if measured is None:
            raise SystemExit(f"status.json has no {key}; run make status-measure")
        body.extend(section(y, title, Path(measured["artifact"]).name))
        y += 62
        bar, said = share(y, "File match", measured["same_offset_bytes"], measured["reference_bytes"], "bytes")
        equal = measured["raw_exact"]
        verdict = f"{'Identical to' if equal else 'Differs from'} the original file"
        if equal:
            bar.append(f'<path d="M{LEFT + 1} {y + 39}l5 5 9-10" fill="none" stroke="{STATES["EXACT"][0]}" stroke-width="3"/>')
        body.extend([*bar, text(LEFT + (24 if equal else 0), y + 44, verdict, "b")])
        words.append(f"{title}: {said} {verdict}.")
        y += 76
        return measured

    for name, (key, title) in TARGETS.items():
        measured = file_match(key, title)
        count = Counter(state for _, state in rows[name])
        bar, said = share(y, "Function matches", count["EXACT"] + count["RELOC"],
                          count.total() - count["LIBRARY"], "game functions")
        body += bar
        words.append(said)
        y += 46
        total, matched, library = (measured[f"{part}_text_bytes"] for part in ("total", "matched", "library"))
        bar, said = parts(y, "Code by origin", total, [
            ("Matched game functions", STATES["EXACT"][0], matched),
            ("Delphi library, linked in", STATES["LIBRARY"][0], library),
            ("Class tables, text and the rest", MUTED, total - matched - library),
        ])
        body += bar
        words.append(said)
        y += 114
    for key, (title, remark) in SAME_CODE.items():
        file_match(key, title)
        body.append(text(LEFT, y - 6, remark))
        words.append(remark)
        y += 24
    remarks = ("Function matches leave out library code and assembly.",
               "Stored verdicts and existing images; not fresh verification.")
    body += notes(y - 12, *remarks)
    return page("Reconstruction status", "Rebuilt retail files against the originals, byte by byte",
                " ".join([*words, *remarks]), body, y + 54)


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
        yield (f'<path d="{"".join(lines)}" stroke="{STATES[state][0]}" stroke-width="{size}" '
               f'stroke-dasharray="{size} {PITCH - size}"/>')
        if state == "RELOC":
            yield f'<path d="{"".join(lines)}" stroke="{SAND}" stroke-dasharray="0 2 1 3"/>'


def function_map(rows: dict[str, list[tuple[int, str]]]) -> str:
    body: list[str] = []
    words = []
    y = 104
    for name, functions in rows.items():
        count = Counter(state for _, state in functions)
        remark = f"{count.total() - count['LIBRARY']:,} game functions · {count['LIBRARY']:,} library functions"
        body += section(y, TARGETS[name][1], remark)
        body += blocks([state for _, state in sorted(functions)], y + 46)
        words.append(f"{TARGETS[name][1]}: " + ", ".join(f"{n:,} {STATES[state][1].lower()}" for state, n in count.most_common()) + ".")
        y += 46 + -(-len(functions) // COLUMNS) * PITCH + 24
    body.append(f'<path d="M{LEFT} {y - 6}H{RIGHT}" stroke="{INK}"/>')
    used = {state for functions in rows.values() for _, state in functions}
    for i, state in enumerate(state for state in STATES if state in used):
        colour, label = STATES[state]
        x, line = LEFT + i % 5 * 134, y + 18 + i // 5 * 24
        size = 7 if state == "PENDING" else 11
        body.append(f'<path d="M{x + (11 - size) / 2:g} {line - 5}h{size}" stroke="{colour}" stroke-width="{size}"/>')
        if state == "RELOC":
            body.append(f'<path d="M{x + 3} {line - 5}h5" stroke="{SAND}" stroke-width="5"/>')
        body.append(text(x + 19, line, label))
    y += 36 + (len(used) - 1) // 5 * 24
    remarks = ("Blocks do not measure code size.",)
    body += notes(y, *remarks)
    return page("Function map", "One block per function · left to right, in address order",
                " ".join(["One block per function, in address order.", *words, *remarks]), body, y + 46)


def graphs(measurements: dict[str, Any]) -> dict[Path, str]:
    rows = function_rows()
    return {
        ASSETS / "reconstruction-status.svg": status_graph(measurements, rows),
        ASSETS / "function-map.svg": function_map(rows),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    outputs = graphs(json.loads(STATUS_JSON.read_text()))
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
