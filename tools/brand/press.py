"""Print the hero from scene.py's ink masks: flat inks at the size of the masks, reduced to WIDTH for clean edges.

press.py MASKS OUT WIDTH writes hero.png, wide.png, the layers sky, sea, island and foreground, and title.png, which
leaves out the two small clouds to make room for lettering.
"""

import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import uniform_filter

from island import INKS

SRC, OUT, W = Path(sys.argv[1]), Path(sys.argv[2]), int(sys.argv[3])


def rgb(h):
    return np.array([int(h[i : i + 2], 16) for i in (1, 3, 5)], np.uint8)


#            lit        shade      cut: light needed for the lit ink, 0 to 1
PLATE = {
    "wall": ("#FFF6E4", "#74C2E2", 0.05),
    "trim": ("#FFFFFF", "#A6DBEC", 0.05),
    "glass": ("#0B4A63", "#0B3A4C", 0.05),
    "glow": ("#FFBF3C", "#F08A2C", 0.05),
    "shutter": ("#12B5B0", "#0A7E8E", 0.05),
    "awning_a": ("#FF6B4A", "#C23F2E", 0.05),
    "awning_b": ("#FFFFFF", "#A6DBEC", 0.05),
    "roof": ("#FF6B4A", "#B8351A", 0.12),
    "ridge": ("#FFBF3C", "#8E2A20", 0.05),
    "rail": ("#0B3A4C", "#05202B", 0.05),
    "stone": ("#FFD98F", "#D98A4E", 0.05),
    "paving": ("#FFF1D2", "#EDB56C", 0.05),
    "sand": ("#FFE7B4", "#EDA95A", 0.10),
    "wetsand": ("#F2BE74", "#C9824A", 0.1),
    "grass": ("#5DBB57", "#12806C", 0.30),
    "leaf": ("#2FA45C", "#0B5B58", 0.42),
    "leaf_b": ("#6CC24F", "#12806C", 0.42),
    "trunk": ("#E07A4A", "#5A2B2E", 0.30),
    "frond": ("#1E9A5E", "#083A45", 0.30),
    "wood": ("#FFC777", "#B4603A", 0.05),
    "wood_dark": ("#B4603A", "#4A2630", 0.10),
    "hull": ("#FFFFFF", "#8CCFE6", 0.10),
    "hull_trim": ("#FF6B4A", "#A82E1C", 0.05),
    "sail_a": ("#FFFFFF", "#BFE6EE", 0.10),
    "sail_b": ("#FF6B4A", "#D24A30", 0.10),
    "flag": ("#FFBF3C", "#F08A2C", 0.05),
    "rock": ("#7FB4BE", "#0B4A5C", 0.35),
    "fore_frond": ("#0F7A66", "#05202B", 0.45),
    "fore_trunk": ("#A9502F", "#1E1A28", 0.35),
    "sun_trim": ("#FFBF3C", "#E08A28", 0.05),
    "parasol_a": ("#FF6B4A", "#C23F2E", 0.05),
    "parasol_b": ("#FFFFFF", "#A6DBEC", 0.05),
}
SUN = (1780, 985, 405)  # in the 3200 x 1800 frame
HZ = 1120
SKY = (
    (405, "#FFBF3C"),
    (530, "#FFE08A"),
    (690, "#FFF1D2"),
    (900, "#C6EAF0"),
    (1160, "#86CFF0"),
    (1480, "#54B3EE"),
    (1850, "#2E9BE6"),
    (9999, "#1E86D6"),
)
SEA = ((0, "#0A6C8E"), (34, "#0C84A0"), (92, "#0FA0AC"), (200, "#12B5B0"), (420, "#0F9FA6"), (9999, "#0C8496"))


def reduce(a, k):
    h, w = a.shape[0] // k * k, a.shape[1] // k * k
    return a[:h, :w].reshape(h // k, k, w // k, k, *a.shape[2:]).astype(np.float32).mean((1, 3))


class Sheet:
    """A colour sheet with coverage at mask size."""

    def __init__(self, h, w):
        self.c, self.a = np.zeros((h, w, 3), np.uint8), np.zeros((h, w), bool)

    def ink(self, mask, colour):
        self.c[mask] = rgb(colour) if isinstance(colour, str) else colour
        self.a |= mask

    def over(self, other):
        self.c[other.a] = other.c[other.a]
        self.a |= other.a

    def reduced(self, k):
        a = reduce(self.a[..., None], k)
        c = reduce(self.c * self.a[..., None], k) / np.maximum(a, 1e-6)
        return np.concatenate([c, a * 255], -1).round().astype(np.uint8)


main = np.load(SRC / "main.npz")
H0, W0 = main["ink"].shape
S = W0 / 3200
K = W0 // W
yy, xx = np.mgrid[0:H0, 0:W0].astype(np.float32)
X, Y = (xx + 0.5) / S, (yy + 0.5) / S  # frame coordinates


def shapes(draw):
    """Rasterise shapes drawn in frame coordinates."""
    im = Image.new("1", (W0, H0))
    d = ImageDraw.Draw(im)
    draw(d)
    return np.array(im)


def poly(d, pts):
    d.polygon([(x * S, y * S) for x, y in pts], fill=1)


def disc(d, x, y, r):
    d.ellipse(((x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S), fill=1)


def cloud(x, y, w, h, puffs, sun):
    """A flat-bottomed cumulus from ellipses (place along w, height, half width, half height; parts of w and h): (whole, shade).
    sun: how far the lit part leans, in parts of w."""

    def body(d, dx=0.0, dy=0.0):
        for a, b, rx, ry in (*puffs, (-0.30, 0.10, 0.20, 0.11), (0.30, 0.10, 0.20, 0.11), (0, 0.10, 0.32, 0.12)):
            cx, cy = x + (a + dx) * w, y - (b + dy) * h
            d.ellipse(((cx - rx * w) * S, (cy - ry * h) * S, (cx + rx * w) * S, (cy + ry * h) * S), fill=1)

    whole = shapes(body) & (Y < y)
    return whole, whole & ~shapes(lambda d: body(d, sun, 0.13))


BANK = (
    (-0.35, 0.20, 0.12, 0.17),
    (-0.24, 0.36, 0.13, 0.25),
    (-0.10, 0.55, 0.14, 0.30),
    (0.05, 0.74, 0.15, 0.32),
    (0.20, 0.52, 0.14, 0.30),
    (0.33, 0.30, 0.12, 0.22),
    (-0.02, 0.32, 0.24, 0.30),
    (0.14, 0.28, 0.20, 0.28),
)
LOW = (
    (-0.30, 0.22, 0.13, 0.20),
    (-0.14, 0.44, 0.14, 0.34),
    (0.05, 0.60, 0.15, 0.42),
    (0.21, 0.36, 0.13, 0.30),
    (0.33, 0.18, 0.11, 0.16),
    (0.03, 0.28, 0.22, 0.28),
)


def sky(small_clouds=True):
    s = Sheet(H0, W0)
    r = np.hypot(X - SUN[0], Y - SUN[1])
    last = 0
    for rad, col in SKY:
        s.ink((r >= last) & (r < rad), col)
        last = rad
    for x, y, w, h, puffs, sun in (
        (2760, 690, 1300, 500, BANK, -0.012),
        (560, 984, 560, 150, LOW, 0.010),
        (1040, 1052, 300, 62, LOW, 0.008),
    )[: 3 if small_clouds else 1]:
        whole, shade = cloud(x, y, w, h, puffs, sun)
        s.ink(whole, "#FFFFFF")
        s.ink(shade, "#BFE5F0")

    # headlands on the horizon
    def ridge(pts, rough, seed):
        k = np.random.default_rng(seed)
        px, py = np.array(pts, float).T
        x = np.linspace(px[0], px[-1], 220)
        t = np.interp(x, px, np.arange(len(px)))
        j = np.clip(t.astype(int), 0, len(px) - 2)
        f = t - j
        y = (
            py[j]
            + (py[j + 1] - py[j]) * (f * f * (3 - 2 * f))
            + np.convolve(k.normal(0, rough, 260), np.ones(15) / 15, "same")[:220]
        )
        return shapes(lambda d: poly(d, [(x[0], HZ + 2), *zip(x, np.minimum(y, HZ)), (x[-1], HZ + 2)]))

    s.ink(
        ridge(
            [(-20, 1050), (90, 1012), (170, 1046), (300, 996), (390, 1036), (470, 1050), (620, 1098), (800, 1120)], 5, 1
        ),
        "#74BFE8",
    )
    s.ink(
        ridge([(-20, 1078), (60, 1062), (150, 1086), (230, 1070), (340, 1098), (440, 1092), (560, 1120)], 5, 2),
        "#3893D0",
    )
    for x, y, b in ((1452, 566, 26), (1548, 610, 18), (1372, 640, 15), (1600, 548, 12)):  # gulls
        s.ink(
            shapes(
                lambda d: (
                    poly(
                        d,
                        [(x, y), (x - b * 0.5, y - b * 0.42), (x - b * 1.3, y - b * 0.2), (x - b * 0.5, y - b * 0.24)],
                    ),
                    poly(
                        d,
                        [(x, y), (x + b * 0.5, y - b * 0.48), (x + b * 1.3, y - b * 0.3), (x + b * 0.5, y - b * 0.28)],
                    ),
                )
            ),
            "#0B3A4C",
        )
    return s


def sea():
    s = Sheet(H0, W0)
    wet = Y >= HZ
    dy = Y - HZ
    last = -1
    for b, (depth, col) in enumerate(SEA):
        edge = (
            depth * (1 + 0.10 * np.sin(X / (90 + 60 * b) + b) + 0.06 * np.sin(X / (37 + 21 * b) + 2 * b))
            if 0 < depth < 9999
            else depth
        )
        s.ink(wet & (dy >= last) & (dy < edge + 1e-3) if b else wet & (dy <= SEA[1][0]), col)
        last = edge
    ink, d = main["ink"], main["inland"].astype(np.float32)
    surf = ink == INKS.index("sea")
    wob = 0.8 * np.sin(X / 33) + 0.5 * np.sin(X / 13 + 1)
    for reach, col in ((10, "#2CC7BE"), (5, "#74DDCD"), (2.4, "#B7EEDD"), (0.9, "#FFFFFF")):
        s.ink(surf & (d > -reach - wob * reach * 0.09), col)
    lit = main["light"] > 12
    s.ink(surf & ~lit & (d < -1.5), "#0A7E8E")

    # ripples: long flat lens shapes, longer and thicker towards the viewer
    def ripples(n, colour, x0, x1, y0, y1, seed, size=1.0, where=None):
        r = np.random.default_rng(seed)

        def draw(q):
            for _ in range(n):
                t = r.uniform() ** 0.8
                y = y0 + (y1 - y0) * t
                x = r.uniform(x0, x1)
                p = (y - HZ) / 680
                L = (26 + 190 * p) * r.uniform(0.5, 1.5) * size
                h = (1.8 + 9 * p) * r.uniform(0.7, 1.2) * size**0.5
                poly(
                    q,
                    [
                        (x - L, y),
                        (x - L * 0.4, y - h),
                        (x + L * 0.3, y - h * 0.7),
                        (x + L, y + h * 0.2),
                        (x + L * 0.25, y + h),
                        (x - L * 0.5, y + h * 0.6),
                    ],
                )

        m = shapes(draw) & surf & (d < -14)
        s.ink(m if where is None else m & where, colour)

    ripples(150, "#0C93A2", -100, 3300, 1170, 1800, 1)
    ripples(120, "#2CC7BE", -100, 3300, 1240, 1800, 2, 0.8)
    # the sun's path
    r = np.random.default_rng(12)

    def path(q, lo, hi, n, wide):
        for i in range(n):
            t = (i + r.uniform(0.1, 0.9)) / n
            y = HZ + 4 + (hi - lo) * t**1.35
            half = (SUN[2] * 0.92 - 130 * t) * wide
            x = SUN[0] + r.normal(0, 0.42) * half
            p = (y - HZ) / 680
            L = (30 + 110 * p) * r.uniform(0.6, 1.6) + 40 * (1 - t)
            h = 2.2 + 9 * p
            poly(
                q,
                [
                    (x - L, y),
                    (x - L * 0.3, y - h),
                    (x + L * 0.4, y - h * 0.8),
                    (x + L, y),
                    (x + L * 0.3, y + h),
                    (x - L * 0.4, y + h * 0.7),
                ],
            )

    s.ink(shapes(lambda q: path(q, 0, 560, 90, 1.0)) & surf & (d < -5), "#FFBF3C")
    s.ink(shapes(lambda q: path(q, 0, 420, 46, 0.6)) & surf & (d < -5), "#FFF1D2")
    return s


def reflections(s):
    """Broken mirror images of whatever stands in or at the water."""
    m = np.load(SRC / "mirror.npz")
    ink = m["ink"]
    surf = main["ink"] == INKS.index("sea")
    d = main["inland"].astype(np.float32)
    dy = np.maximum(Y - HZ, 1)
    band = np.sin(np.log(dy) * 34 + 0.8 * np.sin(X / 47)) + 0.35 * np.sin(X / 90 + dy / 9)
    keep = (
        surf
        & (ink > 0)
        & (d < -2.2)
        & (band > -0.25)
        & (
            (m["y"].astype(np.float32) < 206)
            | np.isin(ink, [INKS.index(n) for n in ("sail_a", "sail_b", "hull", "hull_trim")])
        )
    )
    dark = {
        "sail_a": "#BDF0E4",
        "sail_b": "#F08A6A",
        "hull": "#A6E6DC",
        "hull_trim": "#D86A4E",
        "wood": "#0B7F8C",
        "wood_dark": "#0A6675",
        "frond": "#0B7F7C",
        "trunk": "#3E8F86",
        "awning_a": "#E8805F",
        "awning_b": "#A6E6DC",
        "trim": "#A6E6DC",
    }
    for n, c in dark.items():
        s.ink(keep & (ink == INKS.index(n)) & (X < 1700 if n == "trim" else True), c)


def solid(name, skip=("sea", "none")):
    z = main if name == "main" else np.load(SRC / f"{name}.npz")
    ink, light, d = z["ink"], z["light"].astype(np.float32) / 255, z["inland"].astype(np.float32)
    s = Sheet(H0, W0)
    lut_l, lut_s, cut = (
        np.zeros((len(INKS), 3), np.uint8),
        np.zeros((len(INKS), 3), np.uint8),
        np.zeros(len(INKS), np.float32),
    )
    for n, (bright, shade, least) in PLATE.items():
        i = INKS.index(n)
        lut_l[i], lut_s[i], cut[i] = rgb(bright), rgb(shade), least
    ink = ink.copy()
    wob = 0.5 * np.sin(X / 41) + 0.3 * np.sin(X / 17)
    g = ink == INKS.index("sand")
    ink[g & (d < 1.5 + wob)] = INKS.index("wetsand")
    ink[g & (d > 23 + 3 * wob)] = INKS.index("grass")
    sail = np.isin(ink, [INKS.index("sail_a"), INKS.index("sail_b"), INKS.index("hull")])
    r = sail.any(1).nonzero()[0]  # settle the renderer's one-sample noise on the big flat sails
    if len(r):
        q = slice(r[0], r[-1] + 1)
        n = int(9 * S)
        w = uniform_filter(sail[q].astype(np.float32), n)
        light = light.copy()
        light[q] = np.where(sail[q], uniform_filter(light[q] * sail[q], n) / np.maximum(w, 1e-3), light[q])
    on = ~np.isin(ink, [INKS.index(k) for k in skip])
    lit = light > cut[ink]
    s.c[on & lit] = lut_l[ink[on & lit]]
    s.c[on & ~lit] = lut_s[ink[on & ~lit]]
    s.a = on
    return s


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    layers = {"sky": sky(), "sea": sea(), "island": solid("main"), "foreground": solid("fore")}
    reflections(layers["sea"])
    for name, sheet in layers.items():
        Image.fromarray(sheet.reduced(K)).save(OUT / f"{name}.png", optimize=True)
    for name, backdrop in (("hero", layers["sky"]), ("title", sky(small_clouds=False))):
        flat = Sheet(H0, W0)
        for sheet in (backdrop, *list(layers.values())[1:]):
            flat.over(sheet)
        picture = Image.fromarray(flat.reduced(K)[..., :3])
        picture.save(OUT / f"{name}.png", optimize=True)
        if name == "hero":
            top = round(480 * W / 3200)
            picture.crop((0, top, W, top + round(W / 3))).save(OUT / "wide.png", optimize=True)
