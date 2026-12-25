"""The island's plan, shared by the Blender scene and the print step. Metres; the camera looks along +y."""

import numpy as np

# One name per printed ink. A mask pixel holds the position in this list.
INKS = """
none wall trim glass glow shutter awning_a awning_b roof ridge rail stone paving sand wetsand grass leaf leaf_b trunk frond
wood wood_dark hull hull_trim sail_a sail_b flag rock fore_frond fore_trunk sun_trim parasol_a parasol_b sea
""".split()

CAM_H = 12.0  # camera height
FOCAL = 50 / 36  # focal length in frame widths
HORIZON = 1120 / 1800


def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def ell(x, y, cx, cy, rx, ry, rot=0.0):
    c, s = np.cos(rot), np.sin(rot)
    u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c
    return (np.sqrt((u / rx) ** 2 + (v / ry) ** 2) - 1) * min(rx, ry)


def shore(x, y):
    """Signed distance to the water line, negative on land."""
    d = ell(x, y, 104, 316, 80, 148, 0.06)
    d = smin(d, ell(x, y, 20, 178, 30, 15, -0.12), 26)
    d = smin(d, ell(x, y, 78, 180, 56, 27, 0.04), 18)
    d = smin(d, ell(x, y, 60, 192, 36, 22, 0), 14)
    wob = 1.3 * np.sin(x * 0.11 + 1.3) + 0.8 * np.sin(x * 0.23 + y * 0.09) + 0.7 * np.sin(y * 0.17 + 0.4)
    return d + wob


def height(x, y):
    d = -shore(x, y)
    z = np.where(d < 0, d * 0.35, 3.0 * (1 - np.exp(-np.clip(d, 0, None) / 11)))

    def step(a, b, t):
        return (lambda s: s * s * (3 - 2 * s))(np.clip((t - a) / (b - a), 0, 1))

    z = z + 4.2 * step(18, 34, d)

    def peak(cx, cy, rx, ry):
        return np.exp(-(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2))

    hill = 62 * peak(104, 356, 34, 40) + 34 * peak(68, 346, 18, 28) + 40 * peak(150, 350, 30, 40)
    return z + hill * step(10, 60, d)
