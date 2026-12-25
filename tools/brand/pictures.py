#!/usr/bin/env python3
# /// script
# requires-python = ">=3.13"
# dependencies = ["fonttools==4.69.1", "numpy==2.5.5", "pillow==13.0.0", "skia-pathops"]
# ///
"""Letter the printed hero: uv run tools/brand/pictures.py PRINTS, with hero.sh's output folder.

Writes the hero, the README header, the social preview and the Python launcher's banner.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

from marks import BRAND, INK, ROOT, SUN, Lettering, box, circle, path, place, render
from pathops import PathOp, op
from PIL import Image

HERO = (3200, 1800)
BOLD, SEMIBOLD = Lettering(), Lettering(BRAND / "fonts/BarlowCondensed-SemiBold.ttf")


def line(lettering: Lettering, text: str, size: float, x: float, baseline: float, fill: str = INK) -> str:
    """One line whose first letter starts exactly at x."""
    letters, sun, (x0, *_) = lettering.word(text)
    scale = size / 100
    shapes = path(place(letters, scale, x - x0 * scale, baseline), fill)
    return shapes + (path(place(sun, scale, x - x0 * scale, baseline), SUN) if "holiday" in text.lower() else "")


def reflected(shapes: str, horizon: float, depth: float, width: float) -> str:
    """The lettering upside down in the water, squashed to 60% and broken by waves that widen towards the viewer."""
    waves, y = [], horizon + 7.0
    while y < horizon + depth:
        reach = (y - horizon) / depth
        thick, gap = 13 + 15 * reach, 6 + 22 * reach
        edge = [(x, y + (3 + 5 * reach) * math.sin(x / (60 + 90 * reach) + y)) for x in range(0, round(width) + 40, 20)]
        under = [(x, v + thick * (0.75 + 0.25 * math.sin(x / 130 + y))) for x, v in reversed(edge)]
        waves.append("M" + "L".join(f"{x} {v:.1f}" for x, v in edge + under) + "Z")
        y += thick + gap
    tinted = shapes.replace(INK, "#0A7484").replace(SUN, "#7CC79A")
    return (
        f'<clipPath id="waves"><path d="{"".join(waves)}"/></clipPath>'
        f'<g clip-path="url(#waves)"><g transform="translate(0 {horizon * 1.6:g}) scale(1 -0.6)">{tinted}</g></g>'
    )


def lettered(picture: Image.Image, crop: tuple[int, int, int, int], width: int, *lines: str) -> Image.Image:
    """The crop at the given width, with lines drawn in the coordinates of the crop."""
    part = picture.crop(crop)
    height = round(width * part.height / part.width)
    letters = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {part.width} {part.height}">{"".join(lines)}</svg>'
    result = part.resize((width, height), Image.Resampling.LANCZOS).convert("RGBA")
    result.alpha_composite(render(letters, width).crop((0, 0, width, height)))
    return result.convert("RGB")


def ticket(x: float, y: float, width: float, height: float) -> str:
    """A paper strip with a notch in each short edge."""
    strip = box(x, y, x + width, y + height)
    for edge in (x, x + width):
        strip = op(strip, circle(edge, y + height / 2, 34), PathOp.DIFFERENCE)
    return path(strip, "#FFF1D2")


def named(picture: Image.Image, crop: tuple[int, int, int, int], width: int, size: int, *more: str) -> Image.Image:
    """The crop with the name standing on the horizon, like the palm of the mark, and mirrored in the water."""
    horizon = 1120 - crop[1]
    name = line(BOLD, "Holiday", size, 130, horizon - 0.845 * size) + line(BOLD, "Island", size, 130, horizon)
    return lettered(picture, crop, width, reflected(name, horizon, 330, 1300), name, *more)


def main(prints: Path) -> None:
    hero, title = (Image.open(prints / name).convert("RGB") for name in ("hero.png", "title.png"))
    if title.size != HERO:
        raise SystemExit(f"{prints}/title.png must be {HERO[0]}x{HERO[1]}")
    hero.save(BRAND / "hero.webp", lossless=True, method=6)
    named(title, (0, 480, 3200, 1547), 1760, 360).save(ROOT / "assets/header.webp", quality=92, method=6)
    named(title, (0, 580, 3200, 1444), 800, 300).save(ROOT / "launcher/banner.png", optimize=True)
    card = (
        ticket(130, 1130, 920, 290),
        line(SEMIBOLD, "The 1996 resort game,", 100, 202, 1249),
        line(SEMIBOLD, "rebuilt byte for byte", 100, 202, 1351),
    )
    named(title, (0, 200, 3200, 1800), 1280, 440, *card).save(ROOT / "assets/social.png", optimize=True)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
