#!/usr/bin/env python3
# /// script
# requires-python = ">=3.13"
# dependencies = ["fonttools==4.69.1", "numpy==2.5.5", "pillow==13.0.0", "skia-pathops"]
# ///
"""Draw the mark, the wordmarks, the logo and the app icons: uv run tools/brand/marks.py. Needs rsvg-convert."""

from __future__ import annotations

import io
import math
import struct
import subprocess
from collections.abc import Iterable, Sequence
from pathlib import Path

import numpy as np
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from pathops import Path as Shape
from pathops import PathOp, op
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BRAND = ROOT / "assets/brand"
FONT = BRAND / "fonts/BarlowCondensed-ExtraBold.ttf"
INK, SUN, LAGOON, CORAL, FOAM = "#05202B", "#FFBF3C", "#12B5B0", "#FF6B4A", "#FFFFFF"
HORIZON = 44.0  # in the mark's 64-unit square
Point = tuple[float, float]
Box = tuple[float, float, float, float]


# Shapes


def polygon(points: Sequence[Point]) -> Shape:
    shape = Shape()
    shape.moveTo(*points[0])
    for point in points[1:]:
        shape.lineTo(*point)
    shape.close()
    return shape


def box(x0: float, y0: float, x1: float, y1: float) -> Shape:
    return polygon([(x0, y0), (x1, y0), (x1, y1), (x0, y1)])


def circle(cx: float, cy: float, r: float) -> Shape:
    k = 0.5522847498 * r
    shape = Shape()
    shape.moveTo(cx + r, cy)
    shape.cubicTo(cx + r, cy + k, cx + k, cy + r, cx, cy + r)
    shape.cubicTo(cx - k, cy + r, cx - r, cy + k, cx - r, cy)
    shape.cubicTo(cx - r, cy - k, cx - k, cy - r, cx, cy - r)
    shape.cubicTo(cx + k, cy - r, cx + r, cy - k, cx + r, cy)
    shape.close()
    return shape


def union(*shapes: Shape) -> Shape:
    result = Shape()
    for shape in shapes:
        result = op(result, shape, PathOp.UNION)
    return result


def place(shape: Shape, scale: float = 1.0, x: float = 0.0, y: float = 0.0) -> Shape:
    result = Shape()
    shape.draw(TransformPen(result.getPen(), (scale, 0, 0, scale, x, y)))
    return result


def path(shape: Shape, fill: str) -> str:
    """The shape as an SVG path with two decimals."""

    def number(value: float) -> str:
        text = f"{value:.2f}".rstrip("0").rstrip(".")
        return "0" if text == "-0" else text

    parts = []
    for verb, points in shape.segments:
        if verb == "qCurveTo":  # split implied on-curve points
            for i in range(len(points) - 1):
                control, end = points[i], points[i + 1]
                if i < len(points) - 2:
                    end = ((control[0] + end[0]) / 2, (control[1] + end[1]) / 2)
                parts.append("Q" + " ".join(number(v) for v in (*control, *end)))
            continue
        letter = {"moveTo": "M", "lineTo": "L", "curveTo": "C", "closePath": "Z", "endPath": ""}[verb]
        parts.append(letter + " ".join(number(v) for point in points for v in point))
    return f'<path fill="{fill}" d="{"".join(parts)}"/>'


def svg(view: Box, title: str, *body: str) -> str:
    frame = " ".join(f"{v:.2f}".rstrip("0").rstrip(".") for v in view)
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{frame}" role="img"><title>{title}</title>{"".join(body)}</svg>\n'


def render(source: str, width: int) -> Image.Image:
    done = subprocess.run(["rsvg-convert", "-w", str(width)], input=source.encode(), capture_output=True, check=True)
    return Image.open(io.BytesIO(done.stdout)).convert("RGBA")


# The mark


def frond(start: Point, a: Point, b: Point, tip: Point, width: float, teeth: int, side: int) -> Shape:
    """A leaf whose back is the curve start, a, b, tip. Its cut edge hangs width below, on the given side."""

    def at(t: float, offset: float) -> Point:
        u = 1 - t
        points = (start, a, b, tip)
        place_ = (u**3, 3 * u * u * t, 3 * u * t * t, t**3)
        slope = (-3 * u * u, 3 * u * u - 6 * u * t, 6 * u * t - 3 * t * t, 3 * t * t)
        x, y = (sum(w * p[i] for w, p in zip(place_, points)) for i in (0, 1))
        dx, dy = (sum(w * p[i] for w, p in zip(slope, points)) for i in (0, 1))
        length = math.hypot(dx, dy)
        return x - dy / length * offset * side, y + dx / length * offset * side

    shape = Shape()
    shape.moveTo(*start)
    shape.cubicTo(*a, *b, *tip)
    cut = 1.0
    for t in {0: (), 1: (0.60,), 2: (0.74, 0.46)}[teeth]:
        shape.quadTo(*at((cut + t) / 2, width * 0.62), *at(t, width * 0.42))  # up into the cut
        shape.lineTo(*at(t + 0.075, width))  # out to the next leaflet's point
        cut = t
    shape.quadTo(*at(cut * 0.62, width * 0.92), *at(0, width * 0.25))
    shape.close()
    return shape


def palm(teeth: int = 2, fat: float = 1.0, trunk_width: float = 1.0) -> Shape:
    """The palm on its islet, standing on HORIZON."""
    x, y = crown = (35.2, 22.6)
    trunk = Shape()
    trunk.moveTo(24.4 - trunk_width, HORIZON)
    trunk.cubicTo(28.0, 39, 31.6, 31.5, x - 1.5 * trunk_width, y)
    trunk.lineTo(x + 1.7 * trunk_width, y + 0.4)
    trunk.cubicTo(35.4, 31.5, 32.8, 38, 29.4 + trunk_width, HORIZON)
    trunk.close()
    islet = Shape()
    islet.moveTo(11.5, HORIZON)
    islet.cubicTo(18, 38.4, 35, 37.2, 44, HORIZON)
    islet.close()
    leaves = (
        ((27.5, 14.5), (16.5, 17.0), (11.6, 28.6), 6.4, -1),
        ((30.5, 11.8), (22.0, 8.0), (15.4, 12.4), 5.4, -1),
        ((35.0, 13.6), (41.0, 7.0), (48.6, 9.6), 5.2, 1),
        ((42.6, 13.2), (53.4, 14.2), (57.0, 24.4), 6.0, 1),
        ((42.4, 20.6), (50.6, 26.4), (50.6, 37.6), 6.2, 1),
        ((28.6, 20.6), (21.4, 26.6), (20.6, 36.4), 5.6, -1),
    )
    return union(trunk, islet, *(frond(crown, a, b, tip, w * fat, teeth, side) for a, b, tip, w, side in leaves))


def small_palm() -> Shape:
    """Thick fronds without cuts, for 16 to 32 pixels."""
    crown = (34.0, 22.0)
    trunk = Shape()
    trunk.moveTo(26, HORIZON)
    trunk.cubicTo(29, 38, 31, 32, 31.4, 22)
    trunk.lineTo(36.6, 22)
    trunk.cubicTo(36.4, 32, 34.6, 38, 32.4, HORIZON)
    trunk.close()
    islet = Shape()
    islet.moveTo(14, HORIZON)
    islet.cubicTo(20, 39, 38, 39, 46, HORIZON)
    islet.close()
    leaves = (
        ((26, 13), (15, 15), (9.5, 28.5), 8, -1),
        ((30, 10), (21, 6.5), (15, 11), 7, -1),
        ((37, 10), (44, 6), (50, 10), 7, 1),
        ((42, 13), (53, 15), (57, 27.5), 8, 1),
        ((42, 20), (49, 26), (49.5, 37), 7.4, 1),
        ((27, 20), (20.5, 26), (19.5, 37), 7.4, -1),
    )
    return union(trunk, islet, *(frond(crown, a, b, tip, w, 0, side) for a, b, tip, w, side in leaves))


def disc(radius: float, horizon: float, gap: float) -> tuple[Shape, Shape]:
    """The sun above the horizon and the water below it."""
    whole = circle(32, 32, radius)
    sun = op(whole, box(0, 0, 64, horizon), PathOp.INTERSECTION)
    return sun, op(whole, box(0, horizon + gap, 64, 64), PathOp.INTERSECTION)


def write_marks() -> None:
    for name, radius, gap, tree in (("mark", 30, 2.5, palm()), ("mark-small", 32, 4, small_palm())):
        sun, water = disc(radius, HORIZON, gap)
        body = path(sun, SUN), path(water, LAGOON), path(tree, INK)
        (BRAND / f"{name}.svg").write_text(svg((0, 0, 64, 64), "Holiday Island", *body))
    sun, water = disc(30, HORIZON, 2.5)
    single = union(op(sun, palm(), PathOp.DIFFERENCE), water)
    (BRAND / "mark-mono.svg").write_text(svg((0, 0, 64, 64), "Holiday Island", path(single, "currentColor")))


# The app icon

# At 16 pixels there is no room for curves: k is ink, + is ink at 45%.
PALM_16 = """
................
................
....kk+..+kk....
...k++kk+k++k...
......kkkk......
...kkkkkkkkkk...
..kk.+kkkk+.kk..
..k..k+kk+k..k..
.....k.kk.k.....
......+k+.......
....+kkkkk+.....
""".split()
GLINTS = ((50.2, 22, 1.9), (54.4, 14, 1.7), (58.0, 7, 1.4))  # y, width and height of the sun's path


def icon(size: int, horizon: int, gap: int, tree: Shape | None, glints: bool = False) -> str:
    """The mark with its horizon on whole pixels of the given size."""
    unit = 64 / size
    sun, water = disc(32 if size < 64 else 31, horizon * unit, gap * unit)
    body = [path(sun, SUN), path(water, LAGOON)]
    for y, width, height in GLINTS if glints else ():
        body.append(
            f'<rect x="{32 - width / 2:g}" y="{y}" width="{width}" height="{height}" rx="{height / 2:g}" fill="{SUN}"/>'
        )
    if tree:
        body.append(path(place(tree, y=horizon * unit - HORIZON), INK))
    return svg((0, 0, 64, 64), "Holiday Island", *body)


def icon_16() -> Image.Image:
    pixels = np.array(render(icon(16, 11, 1, None), 16)).astype(float)
    ink = np.array([int(INK[i : i + 2], 16) for i in (1, 3, 5)])
    for y, row in enumerate(PALM_16):
        for x, cell in enumerate(row):
            cover = {".": 0.0, "+": 0.45, "k": 1.0}[cell]
            pixels[y, x, :3] = pixels[y, x, :3] * (1 - cover) + ink * cover
    return Image.fromarray(pixels.round().astype(np.uint8), "RGBA")


def ico(frames: Iterable[Image.Image]) -> bytes:
    """Uncompressed 32-bit frames, which every Windows and Wine reads, and a PNG frame for 256 pixels."""
    blobs = []
    for frame in frames:
        size = frame.width
        if size >= 256:
            buffer = io.BytesIO()
            frame.save(buffer, "PNG", optimize=True)
            blobs.append((size, buffer.getvalue()))
            continue
        pixels = np.array(frame)[::-1]
        bits = np.packbits(pixels[..., 3] == 0, axis=1)
        mask = np.zeros((size, (size + 31) // 32 * 4), np.uint8)
        mask[:, : bits.shape[1]] = bits
        header = struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0, 0, 0, 0, 0, 0)
        blobs.append((size, header + pixels[..., [2, 1, 0, 3]].tobytes() + mask.tobytes()))
    directory, offset = struct.pack("<HHH", 0, 1, len(blobs)), 6 + 16 * len(blobs)
    for size, blob in blobs:
        directory += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(blob), offset)
        offset += len(blob)
    return directory + b"".join(blob for _, blob in blobs)


def write_icons() -> None:
    large, medium, small = palm(), palm(teeth=1, fat=1.12, trunk_width=1.25), small_palm()
    source = icon(256, 176, 8, large, glints=True)
    (BRAND / "icon.svg").write_text(source)
    render(source, 512).save(ROOT / "launcher/icon.png", optimize=True)
    frames = [icon_16()]
    for size, horizon, gap, tree in ((24, 16, 1, small), (32, 22, 1, small), (48, 33, 2, medium), (64, 44, 2, medium)):
        frames.append(render(icon(size, horizon, gap, tree), size))
    frames += [render(source, size) for size in (128, 256)]
    (ROOT / "launcher/launcher.ico").write_bytes(ico(frames))


# Lettering


class Lettering:
    """Outlines text in Barlow Condensed and puts a sun on the i of Holiday."""

    def __init__(self, file: Path = FONT) -> None:
        self.font = TTFont(file)
        self.glyphs = self.font.getGlyphSet()
        self.names = self.font.getBestCmap()
        self.pairs = [
            table
            for lookup in self.font["GPOS"].table.LookupList.Lookup
            for table in (getattr(s, "ExtSubTable", s) for s in lookup.SubTable)
            if table.LookupType == 2
        ]

    def kern(self, left: str, right: str) -> int:
        for table in self.pairs:
            if left not in table.Coverage.glyphs:
                continue
            if table.Format == 1:
                for record in table.PairSet[table.Coverage.glyphs.index(left)].PairValueRecord:
                    if record.SecondGlyph == right:
                        return getattr(record.Value1, "XAdvance", 0) if record.Value1 else 0
            else:
                row = table.Class1Record[table.ClassDef1.classDefs.get(left, 0)]
                value = row.Class2Record[table.ClassDef2.classDefs.get(right, 0)].Value1
                if value and getattr(value, "XAdvance", 0):
                    return value.XAdvance
        return 0

    def word(self, text: str) -> tuple[Shape, Shape, Box]:
        """The letters at size 100 on the baseline 0, the sun, and the box around both."""
        scale = 100 / self.font["head"].unitsPerEm
        letters, sun, x, before = Shape(), Shape(), 0.0, None
        sunny = text.lower().index("holiday") + 3 if "holiday" in text.lower() else -9
        for index, character in enumerate(text):
            name = self.names[ord(character)]
            if before:
                room = 16 if index in (sunny, sunny + 1) else 0
                x += (self.kern(before, name) + 2 + room) * scale
            outline = Shape()
            shown = "dotlessi" if index == sunny else name
            self.glyphs[shown].draw(TransformPen(outline.getPen(glyphSet=self.glyphs), (scale, 0, 0, -scale, x, 0)))
            letters = op(letters, outline, PathOp.UNION)
            if index == sunny:
                centre, r = x + self.glyphs[shown].width * scale / 2, 9.8
                cut = -self.font["OS/2"].sxHeight * scale - 4.6
                sky = box(centre - r, cut - 3 * r, centre + r, cut)
                sun = op(circle(centre, cut - r * 0.52, r), sky, PathOp.INTERSECTION)
            x += self.glyphs[name].width * scale
            before = name
        x0, y0, x1, y1 = union(letters, sun).bounds
        return letters, sun, (x0, y0, x1 - x0, y1 - y0)


def lockup(lettering: Lettering, text: str) -> str:
    """Sun, palm and water cut by a ticket strip that carries the name."""
    width, height, radius, top, bottom, measure = 1536, 1024, 476, 606, 866, 1170
    cx, cy, unit = width / 2, height / 2 - 4, radius / 30 * 0.91
    whole = circle(cx, cy, radius)
    sun = op(whole, box(0, 0, width, top), PathOp.INTERSECTION)
    water = op(whole, box(0, bottom, width, height), PathOp.INTERSECTION)
    tree = place(palm(), unit, cx - 31.8 * unit, top - HORIZON * unit + 0.5)
    left, right = cx - measure / 2 - 74, cx + measure / 2 + 74
    strip = box(left, top, right, bottom)
    for x in (left, right):
        strip = op(strip, circle(x, (top + bottom) / 2, 34), PathOp.DIFFERENCE)
    letters, dot, (x0, _, drawn, _) = lettering.word(text)
    scale = measure / drawn
    x, baseline = cx - measure / 2 - x0 * scale, (top + bottom) / 2 + 35 * scale - 17
    glints = [
        f'<rect x="{cx - w / 2:g}" y="{bottom + dy}" width="{w}" height="{h}" rx="{h / 2:g}" fill="{SUN}"/>'
        for dy, w, h in ((34, 330, 17), (70, 200, 15))
    ]
    return svg(
        (0, 0, width, height),
        text,
        path(sun, SUN),
        path(water, LAGOON),
        *glints,
        path(union(tree, strip), INK),
        path(place(letters, scale, x, baseline), FOAM),
        path(place(dot, scale, x, baseline), SUN),
    )


def launcher_ticket(lettering: Lettering) -> str:
    """The README's download button: a coral ticket with the mark on its stub."""
    width, height, stub, notch = 660, 160, 160, 16
    paper = box(0, 0, width, height)
    for x, y in ((stub, 0), (stub, height), (0, height / 2), (width, height / 2)):
        paper = op(paper, circle(x, y, notch), PathOp.DIFFERENCE)
    holes = union(*(circle(stub, y, 3) for y in range(28, height - 20, 13)))
    small = Lettering(BRAND / "fonts/BarlowCondensed-SemiBold.ttf")
    lines = []
    for face, text, size, baseline in ((lettering, "Get the launcher", 66, 84), (small, "Windows and Linux", 40, 128)):
        letters, _, (x0, *_) = face.word(text)
        lines.append(path(place(letters, size / 100, stub + 34 - x0 * size / 100, baseline), INK))
    sun, water = disc(30, HORIZON, 2.5)
    mark = [path(place(shape, 1.75, 29, 24), fill) for shape, fill in ((sun, SUN), (water, LAGOON), (palm(), INK))]
    return svg(
        (0, 0, width, height),
        "Get the launcher for Windows and Linux",
        path(op(paper, holes, PathOp.DIFFERENCE), CORAL),
        *mark,
        *lines,
    )


def write_lettering() -> None:
    lettering = Lettering()
    for name, text in (("wordmark", "Holiday Island"), ("wordmark-holidaydecomp", "holidaydecomp")):
        letters, sun, view = lettering.word(text)
        for suffix, fill in (("", INK), ("-light", FOAM)):
            (BRAND / f"{name}{suffix}.svg").write_text(svg(view, text, path(letters, fill), path(sun, SUN)))
    (BRAND / "lockup.svg").write_text(lockup(lettering, "Holiday Island"))
    (ROOT / "assets/get-launcher.svg").write_text(launcher_ticket(lettering))
    logo = lockup(lettering, "holidaydecomp")
    (BRAND / "logo.svg").write_text(logo)
    render(logo, 1536).save(ROOT / "assets/logo.png", optimize=True)


if __name__ == "__main__":
    write_marks()
    write_icons()
    write_lettering()
