"""Model the poster island and render its ink masks in headless Blender. hero.sh runs it.

blender -b --factory-startup -P scene.py -- OUT WIDTH [main] [mirror] [fore]

Each part becomes OUT/PART.npz with the ink number of every pixel, its direct sunlight, its distance inland and its
distance from the camera. press.py turns the masks into flat colour.
"""

import math
import random
import sys
from functools import cache
from pathlib import Path

import bmesh
import bpy
import numpy as np
import OpenImageIO as oiio
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).parent))
import island
from island import INKS

ID = {n: i for i, n in enumerate(INKS)}
MATS = {}
LIGHT = Vector((-1, 0.10, 0.44)).normalized()


class Shape:
    """Faces with an ink each. M places local coordinates in the world."""

    def __init__(self):
        self.v, self.f, self.m, self.s = [], [], [], []

    def add(self, verts, faces, ink, smooth=False, M=None):
        n = len(self.v)
        self.v += [tuple(M @ Vector(p)) for p in verts] if M else [tuple(p) for p in verts]
        self.f += [tuple(i + n for i in f) for f in faces]
        self.m += [ID[ink]] * len(faces)
        self.s += [smooth] * len(faces)

    def box(self, a, b, ink, M=None):
        (x0, y0, z0), (x1, y1, z1) = a, b
        self.add(
            [
                (x0, y0, z0),
                (x1, y0, z0),
                (x1, y1, z0),
                (x0, y1, z0),
                (x0, y0, z1),
                (x1, y0, z1),
                (x1, y1, z1),
                (x0, y1, z1),
            ],
            [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)],
            ink,
            M=M,
        )

    def tube(self, pts, radii, ink, sides=8, smooth=True, M=None):
        """A tube along pts."""
        vs, fs = [], []
        for i, (p, r) in enumerate(zip(pts, radii)):
            t = (Vector(pts[min(i + 1, len(pts) - 1)]) - Vector(pts[max(i - 1, 0)])).normalized()
            a = t.cross(Vector((0, 1, 0)) if abs(t.y) < 0.9 else Vector((1, 0, 0))).normalized()
            b = t.cross(a)
            for k in range(sides):
                an = 2 * math.pi * k / sides
                vs.append(Vector(p) + (a * math.cos(an) + b * math.sin(an)) * r)
        for i in range(len(pts) - 1):
            for k in range(sides):
                k2 = (k + 1) % sides
                fs.append((i * sides + k, i * sides + k2, (i + 1) * sides + k2, (i + 1) * sides + k))
        fs.append(tuple(range(sides))[::-1])
        fs.append(tuple((len(pts) - 1) * sides + k for k in range(sides)))
        self.add(vs, fs, ink, smooth, M)

    def cone(self, c, r, z0, z1, inks, sides, M=None, r1=0.0, phase=0.0):
        """A pyramid or cone whose sides take the inks in turn."""
        for k in range(sides):
            a0, a1 = phase + 2 * math.pi * k / sides, phase + 2 * math.pi * (k + 1) / sides

            def p(a, rr, z):
                return (c[0] + rr * math.cos(a), c[1] + rr * math.sin(a), z)

            if r1:
                self.add(
                    [p(a0, r, z0), p(a1, r, z0), p(a1, r1, z1), p(a0, r1, z1)], [(0, 1, 2, 3)], inks[k % len(inks)], M=M
                )
            else:
                self.add([p(a0, r, z0), p(a1, r, z0), (c[0], c[1], z1)], [(0, 1, 2)], inks[k % len(inks)], M=M)

    def blob(self, c, r, ink, seed=0, squash=0.85):
        rnd = np.random.default_rng(seed)
        vs, fs = icosphere()
        v = vs.copy()
        ph = rnd.uniform(0, 6.28, 6)
        n = (
            1
            + 0.10 * np.sin(v[:, 0] * 4 + ph[0]) * np.sin(v[:, 2] * 4 + ph[1])
            + 0.07 * np.sin(v[:, 1] * 7 + ph[2]) * np.sin(v[:, 0] * 6 + ph[3])
        )
        v = v * n[:, None] * np.array([r, r, r * squash]) + np.array(c)
        self.add(v.tolist(), fs, ink, True)

    def build(self, name):
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.v, [], self.f)
        for n in INKS[1:]:
            me.materials.append(MATS[n])
        me.polygons.foreach_set("material_index", [i - 1 for i in self.m])
        me.polygons.foreach_set("use_smooth", self.s)
        me.validate()
        me.update()
        ob = bpy.data.objects.new(name, me)
        bpy.context.collection.objects.link(ob)
        return ob


@cache
def icosphere():
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
    bm.verts.ensure_lookup_table()
    r = np.array([v.co[:] for v in bm.verts]), [tuple(v.index for v in f.verts) for f in bm.faces]
    bm.free()
    return r


def ground(x, y):
    return float(island.height(np.array(x, float), np.array(y, float)))


def palm(
    sh,
    base,
    height,
    lean,
    radius,
    seed,
    fronds=14,
    trunk_r=0.42,
    leaf="frond",
    trunk="trunk",
    pairs=19,
    width=1.75,
    droop=1.0,
):
    rnd = random.Random(seed)
    b = Vector(base)
    top = b + Vector((lean[0], lean[1], height))
    pts, rad = [], []
    for i in range(23):
        t = i / 22
        s = t * t * (1.6 - 0.6 * t)  # the trunk leaves the ground bent and straightens
        pts.append(b + Vector((lean[0] * s, lean[1] * s, height * t)))
        rad.append(trunk_r * (1.45 - 0.75 * t**0.6) * (1.0 + (0.10 if i % 2 else 0)))
    sh.tube(pts, rad, trunk, 9)
    for i in range(5):
        a = i * 1.257 + seed
        sh.blob(
            top + Vector((math.cos(a) * trunk_r * 1.2, math.sin(a) * trunk_r * 1.2, -trunk_r * 1.2)),
            trunk_r * 0.95,
            "wood_dark",
            i,
        )
    for i in range(fronds):
        az = i * 2.39996 + seed
        k = (i + 0.5) / fronds
        el = math.radians(76 - 92 * k + rnd.uniform(-6, 6))
        L = radius * rnd.uniform(0.94, 1.1) * (1.0 if k > 0.2 else 0.88)
        d = Vector((math.cos(az) * math.cos(el), math.sin(az) * math.cos(el), math.sin(el)))
        p = top.copy()
        N = 26
        spine = [p.copy()]
        for j in range(N):
            d = (d + Vector((0, 0, -0.050 * droop * (1 + 1.2 * j / N)))).normalized()
            p = p + d * L / N
            spine.append(p.copy())
        sh.tube(spine, [trunk_r * 0.20 * (1 - 0.8 * j / N) for j in range(N + 1)], leaf, 4)
        for j in range(pairs):
            t = 0.10 + 0.90 * j / (pairs - 1)
            q = t * N
            j0 = min(int(q), N - 1)
            o = spine[j0].lerp(spine[j0 + 1], q - j0)
            fwd = (spine[j0 + 1] - spine[j0]).normalized()
            side = fwd.cross(Vector((0, 0, 1)))
            if side.length < 0.05:
                side = Vector((math.sin(az), -math.cos(az), 0))
            side.normalize()
            up = side.cross(fwd).normalized()
            ll = L * 0.30 * (math.sin(math.pi * min(1, (t * 0.86 + 0.12))) ** 0.6) * rnd.uniform(0.9, 1.08)
            w = L / pairs * 0.62 * width
            for sg in (-1, 1):
                di = (side * sg * 0.80 + fwd * (0.42 + 0.5 * t) - up * 0.30).normalized()
                tip = o + di * ll - Vector((0, 0, ll * 0.16 * droop))
                mid = o + di * ll * 0.45 - Vector((0, 0, ll * 0.05))
                f = fwd * w
                sh.add(
                    [o - f * 0.55, mid - f, tip, mid + f, o + f * 0.55],
                    [(0, 1, 2, 3, 4)] if sg < 0 else [(4, 3, 2, 1, 0)],
                    leaf,
                )


def hotel(sh, M):
    """The Grand Hotel: 64 m front at v=0 facing -v, 20 m deep, an arcade and four floors, two towers and a centre pavilion."""
    G, F, N = 5.2, 3.9, 4

    def front(u0, u1, v, bays, floors=N, g=0.0, axis="u", towers=False):
        """Windows, balconies and awnings on a wall. axis u: wall at v facing -v; axis v: wall at u=v facing +u."""

        def P(a, off, z):
            return (a, v - off, z) if axis == "u" else (v + off, a, z)

        def bx(a0, a1, o0, o1, z0, z1, ink):
            p, q = P(a0, o0, z0), P(a1, o1, z1)
            sh.box([min(i, j) for i, j in zip(p, q)], [max(i, j) for i, j in zip(p, q)], ink, M)

        def arch(c, w, z0, z1, off, ink):
            r = w / 2
            ring = [(c - r, z0), (c + r, z0)] + [
                (c + r * math.cos(a), z1 - r + r * math.sin(a)) for a in np.linspace(0, math.pi, 13)
            ]
            vs = [P(a, off, z) for a, z in ring]
            sh.add(vs, [tuple(range(len(vs)))], ink, M=M)

        bw = (u1 - u0) / bays
        for b in range(bays):
            c = u0 + bw * (b + 0.5)
            w = min(1.9, bw * 0.46)
            arch(c, w * 1.45, g + 0.15, g + G - 0.75, 0.03, "glass")  # arcade
            bx(c - w * 0.82, c + w * 0.82, 0, 1.7, g + G - 1.75, g + G - 1.6, "awning_a")
            n = 6
            for s in range(n):  # striped awning
                a0, a1 = c - w * 0.95 + 1.9 * w * s / n, c - w * 0.95 + 1.9 * w * (s + 1) / n
                vs = [
                    P(a0, 0.05, g + G - 0.55),
                    P(a1, 0.05, g + G - 0.55),
                    P(a1, 1.9, g + G - 1.75),
                    P(a0, 1.9, g + G - 1.75),
                    P(a1, 1.9, g + G - 2.15),
                    P(a0, 1.9, g + G - 2.15),
                ]
                fs = [(0, 3, 2, 1), (3, 5, 4, 2)]
                sh.add(vs, fs if axis == "u" else [f[::-1] for f in fs], "awning_a" if s % 2 else "awning_b", M=M)
            for f in range(floors):
                z = g + G + f * F + 0.55
                h = 2.55
                bx(
                    c - w * 0.5,
                    c + w * 0.5,
                    0,
                    0.04,
                    z,
                    z + h,
                    "glow" if (b * 7 + f * 5 + int(u0 * 3) + 90) % 9 == 0 else "glass",
                )
                bx(c - 0.06, c + 0.06, 0.03, 0.09, z, z + h, "trim")
                bx(c - w * 0.5, c + w * 0.5, 0.03, 0.09, z + h * 0.68, z + h * 0.72, "trim")
                bx(c - w * 0.5 - 0.62, c - w * 0.5 - 0.04, 0, 0.14, z, z + h, "shutter")
                bx(c + w * 0.5 + 0.04, c + w * 0.5 + 0.62, 0, 0.14, z, z + h, "shutter")
                bx(c - w * 0.5 - 0.7, c + w * 0.5 + 0.7, 0, 0.34, z + h + 0.12, z + h + 0.36, "trim")
                if f in (0, 2):
                    bx(c - w * 0.5 - 0.8, c + w * 0.5 + 0.8, 0, 1.15, z - 0.5, z - 0.28, "trim")
                    for a in np.linspace(c - w * 0.5 - 0.74, c + w * 0.5 + 0.74, 9):
                        bx(a - 0.035, a + 0.035, 1.02, 1.09, z - 0.28, z + 0.62, "rail")
                    bx(c - w * 0.5 - 0.8, c + w * 0.5 + 0.8, 1.0, 1.13, z + 0.6, z + 0.72, "rail")

    def block(u0, u1, v0, v1, z1, eave=0.9):
        sh.box((u0, v0, -4), (u1, v1, z1), "wall", M)
        sh.box((u0 - 0.25, v0 - 0.25, G - 0.25), (u1 + 0.25, v1 + 0.25, G + 0.12), "trim", M)
        sh.box((u0 - 0.55, v0 - 0.55, z1 - 0.7), (u1 + 0.55, v1 + 0.55, z1 - 0.25), "trim", M)
        sh.box((u0 - eave, v0 - eave, z1 - 0.25), (u1 + eave, v1 + eave, z1 + 0.1), "trim", M)
        sh.box((u0 - 0.2, v0 - 0.2, -4), (u1 + 0.2, v1 + 0.2, 0.5), "stone", M)

    def hip(u0, u1, v0, v1, z0, h, inset, e=1.0):
        a, b, c, d = u0 - e, u1 + e, v0 - e, v1 + e
        m = (c + d) / 2
        vs = [(a, c, z0), (b, c, z0), (b, d, z0), (a, d, z0), (a + inset, m, z0 + h), (b - inset, m, z0 + h)]
        sh.add(vs, [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4)], "roof", M=M)
        sh.box((a + inset - 0.3, m - 0.3, z0 + h - 0.2), (b - inset + 0.3, m + 0.3, z0 + h + 0.25), "ridge", M)

    H = G + N * F + 1.1
    block(-29, 29, 0, 20, H)
    hip(-29, 29, 0, 20, H + 0.1, 6.4, 11)
    front(-20, -8, 0, 3)
    front(8, 20, 0, 3)
    front(8.2, 19.6, 29, 3, axis="v")
    # centre pavilion
    H2 = H + 4.0
    block(-8, 8, -3.2, 14, H2)
    front(-7.2, 7.2, -3.2, 3, N + 1)
    hip(-8, 8, -3.2, 14, H2 + 0.1, 7.6, 6.4)
    # dormers
    for u in (-17.5, -12, 12, 17.5):
        sh.box((u - 1.1, 0.7, H), (u + 1.1, 6, H + 2.6), "wall", M)
        sh.box((u - 0.6, 0.62, H + 0.7), (u + 0.6, 0.72, H + 2.1), "glass", M)
        sh.add(
            [
                (u - 1.5, 0.3, H + 2.5),
                (u + 1.5, 0.3, H + 2.5),
                (u, 0.3, H + 4.0),
                (u - 1.5, 7, H + 2.5),
                (u + 1.5, 7, H + 2.5),
                (u, 7, H + 4.0),
            ],
            [(0, 1, 2), (1, 4, 5, 2), (0, 2, 5, 3)],
            "roof",
            M=M,
        )
    # end towers
    for u0, u1 in ((-30, -20.5), (20.5, 30)):
        T = H + 5.2
        block(u0, u1, -1.6, 7.9, T)
        front(u0 + 0.6, u1 - 0.6, -1.6, 2, N + 1)
        if u1 == 30:
            front(-1.0, 7.3, 30, 2, N + 1, axis="v")
        c = ((u0 + u1) / 2, 3.15)
        r = 8.0
        sh.cone(c, r, T + 0.1, T + 9.6, ["roof"], 4, M, phase=math.pi / 4)
        pole(sh, M @ Vector((c[0], c[1], T + 9.2)), 5.2, 2.7)
    pole(sh, M @ Vector((0, 5.4, H2 + 7.4)), 7.2, 4.0)
    sh.box((-2.9, -7.2, -0.2), (2.9, -3.0, G + 0.1), "trim", M)  # porch
    for a in (-2.4, 0, 2.4):
        sh.box((a - 0.85, -7.28, 0.1), (a + 0.85, -7.2, G - 0.9), "glass", M)


def pole(sh, p, h, flag):
    sh.tube([p, p + Vector((0, 0, h))], [0.11, 0.08], "trim", 6)
    n = 9
    vs = []
    for i in range(n):
        t = i / (n - 1)
        y = 0.32 * math.sin(t * 6.5) * t
        vs += [
            (p.x + t * flag, p.y + y, p.z + h - 0.1 + 0.18 * math.sin(t * 5) * t),
            (p.x + t * flag, p.y + y, p.z + h - 0.1 - flag * 0.56 + 0.18 * math.sin(t * 5) * t),
        ]
    sh.add(vs, [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n - 1)], "flag")


def parasol(sh, p, r=2.0, a=("parasol_a", "parasol_b"), h=3.0):
    sh.tube([p, p + Vector((0, 0, h))], [0.07, 0.07], "trim", 5)
    sh.cone((p.x, p.y), r, p.z + h - 0.75, p.z + h + 0.15, a, 12)
    for s in (-1, 1):
        sh.box(
            (p.x + s * 1.3 - 0.4, p.y - 1.1, p.z + 0.32),
            (p.x + s * 1.3 + 0.4, p.y + 0.9, p.z + 0.46),
            a[0] if s > 0 else "awning_b",
        )


def pier(sh, a, b, w=3.4, z=1.9):
    a, b = Vector(a), Vector(b)
    d = b - a
    L = d.length
    M = Matrix.Translation(a) @ Matrix.Rotation(math.atan2(d.y, d.x), 4, "Z")
    sh.box((0, -w / 2, z - 0.3), (L, w / 2, z), "wood", M)
    for i in range(int(L / 3.1) + 1):
        for s in (-1, 1):
            x = i * 3.1
            sh.tube(
                [M @ Vector((x, s * w / 2, -4)), M @ Vector((x, s * w / 2, z + 1.25))], [0.19, 0.19], "wood_dark", 6
            )
    for s in (-1, 1):
        for zz in (z + 0.62, z + 1.1):
            sh.box((0, s * w / 2 - 0.05, zz), (L, s * w / 2 + 0.05, zz + 0.11), "wood_dark", M)
    # the pavilion at the head
    c = (L + 3.0, 0)
    sh.box((L - 0.6, -3.6, z - 0.3), (L + 6.6, 3.6, z), "wood", M)
    for x in (L - 0.2, L + 3, L + 6.2):
        for y in (-3.2, 3.2):
            sh.tube([M @ Vector((x, y, -4)), M @ Vector((x, y, z + 0.1))], [0.24, 0.24], "wood_dark", 6)
    for k in range(8):
        an = math.pi / 8 + k * math.pi / 4
        q = M @ Vector((c[0] + 2.75 * math.cos(an), 2.75 * math.sin(an), z))
        sh.tube([q, q + Vector((0, 0, 3.2))], [0.13, 0.13], "trim", 6)
    sh.cone(c, 3.9, z + 3.0, z + 3.35, ["trim"], 8, M, 3.9, math.pi / 8)
    sh.cone(c, 3.95, z + 3.3, z + 5.9, ["awning_a", "awning_b"], 16, M)
    pole(sh, M @ Vector((c[0], c[1], z + 5.8)), 2.6, 1.7)


def sailboat(sh, p, s=1.0, turn=0.0):
    M = Matrix.Translation(p) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Scale(s, 4)
    secs = []
    for i in range(15):
        t = i / 14
        x = -6.6 + 13.8 * t
        b = 1.75 * math.sin(math.pi * min(1, 0.20 + 0.80 * t) ** 1.1) ** 0.75 if t < 1 else 0.02
        sheer = 1.25 + 0.55 * (2 * t - 0.85) ** 2
        k = -0.6 + 0.7 * max(0, t - 0.7) / 0.3
        secs.append(
            [(x, -b, sheer), (x + 0.1 * t, -b * 0.82, 0.35), (x, 0, k), (x + 0.1 * t, b * 0.82, 0.35), (x, b, sheer)]
        )
    vs = [q for sc in secs for q in sc]
    for i in range(14):
        for j in range(4):
            sh.add(
                [vs[i * 5 + j], vs[i * 5 + j + 1], vs[i * 5 + 6 + j], vs[i * 5 + 5 + j]],
                [(0, 1, 2, 3)],
                "hull" if j in (0, 3) else "hull_trim",
                M=M,
            )
        sh.add([secs[i][0], secs[i + 1][0], secs[i + 1][4], secs[i][4]], [(0, 1, 2, 3)], "wood", M=M)
    sh.add(secs[0], [(4, 3, 2, 1, 0)], "hull", M=M)
    sh.box((-3.6, -0.95, 1.2), (1.2, 0.95, 2.25), "hull_trim", M)
    sh.box((-3.8, -1.1, 2.2), (1.4, 1.1, 2.36), "trim", M)
    sh.tube([M @ Vector((0.9, 0, 1.2)), M @ Vector((0.9, 0, 18.6))], [0.13 * s, 0.08 * s], "wood_dark", 6)
    sh.tube([M @ Vector((0.9, 0, 2.9)), M @ Vector((-6.2, 0, 3.1))], [0.09 * s, 0.08 * s], "wood_dark", 6)

    def sail(tack, clew, head, belly, bands, n=20):
        T, C, Hh = map(Vector, (tack, clew, head))
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n
            row = []
            for t in (t0, t1):
                a, c = T.lerp(Hh, t), C.lerp(Hh, t)
                row.append(
                    [
                        a.lerp(c, u)
                        + Vector((0, -belly * math.sin(math.pi * u) * math.sin(math.pi * (0.12 + 0.8 * t)), 0))
                        - Vector((0.0, 0, 0))
                        for u in (0, 0.25, 0.5, 0.75, 1)
                    ]
                )
            for u in range(4):
                sh.add([row[0][u], row[0][u + 1], row[1][u + 1], row[1][u]], [(0, 1, 2, 3)], bands(t0), M=M)

    sail(
        (0.7, 0, 3.2),
        (-6.0, 0, 3.3),
        (0.75, 0, 18.2),
        1.0,
        lambda t: "sail_b" if 0.22 < t < 0.36 or 0.46 < t < 0.56 else "sail_a",
    )
    sail((7.0, 0, 1.9), (1.5, 0, 2.7), (1.0, 0, 16.4), 0.9, lambda t: "sail_b")
    pole(sh, M @ Vector((0.9, 0, 18.4)), 1.0 * s, 1.5 * s)


def launch(sh, p, turn):
    M = Matrix.Translation(p) @ Matrix.Rotation(turn, 4, "Z")

    def ring(z, w, e):
        return [(-4.2, -w, z), (1.6, -w, z), (4.6 + e, 0, z + 0.5), (1.6, w, z), (-4.2, w, z)]

    lo, hi = ring(-0.4, 1.0, -0.8), ring(1.05, 1.5, 0.4)
    vs = lo + hi
    sh.add(vs, [(i, (i + 1) % 5, 5 + (i + 1) % 5, 5 + i) for i in range(5)] + [(5, 6, 7, 8, 9)], "hull", M=M)
    sh.box((-1.8, -1.05, 1.05), (1.0, 1.05, 2.3), "trim", M)
    sh.box((-1.4, -1.12, 1.45), (0.6, 1.12, 2.0), "glass", M)
    sh.box((-2.2, -1.25, 2.3), (1.3, 1.25, 2.45), "awning_a", M)


def terrain(sh):
    xs, ys = np.arange(-40, 230, 1.0), np.arange(120, 470, 1.0)
    X, Y = np.meshgrid(xs, ys)
    Z = island.height(X, Y)
    D = -island.shore(X, Y)
    nx = len(xs)
    vs = np.stack([X, Y, Z], -1).reshape(-1, 3).tolist()
    by = {}
    for j in range(len(ys) - 1):
        for i in range(nx - 1):
            d = D[j : j + 2, i : i + 2].mean()
            if d < -4:
                continue
            ink = "sand"
            by.setdefault(ink, []).append((j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i))
    n = len(sh.v)
    sh.v += vs
    for ink, fs in by.items():
        sh.f += [tuple(k + n for k in f) for f in fs]
        sh.m += [ID[ink]] * len(fs)
        sh.s += [True] * len(fs)


def main_scene():
    sh = Shape()
    terrain(sh)
    rnd = random.Random(4)
    hx, hy = 67, 272
    hz = 9.8
    M = Matrix.Translation((hx, hy, hz)) @ Matrix.Rotation(math.radians(-45), 4, "Z")
    # terrace under the hotel
    sh.box((-34, -13, -9), (34, 22, 0), "stone", M)
    sh.box((-34.5, -13.5, -0.3), (34.5, 22, 0.12), "paving", M)
    for u in np.arange(-34, 34.1, 1.0):
        sh.box((u - 0.17, -13.3, 0.1), (u + 0.17, -13.0, 0.95), "trim", M)
    sh.box((-34.3, -13.45, 0.95), (34.3, -12.85, 1.2), "trim", M)
    for v in np.arange(-12.5, 20, 1.0):
        sh.box((34.0, v - 0.17, 0.1), (34.3, v + 0.17, 0.95), "trim", M)
    sh.box((33.85, -13.4, 0.95), (34.45, 20, 1.2), "trim", M)
    for u in np.arange(-32, 33, 8):
        sh.box((u - 0.5, -13.7, -9), (u + 0.5, -13, 1.6), "trim", M)
    for i, u in enumerate((-29, -21.5, -14, 12, 19.5, 27)):
        parasol(
            sh,
            M @ Vector((u, -9.5, 0.12)),
            2.3,
            ("sun_trim", "parasol_b") if i % 2 else ("parasol_a", "parasol_b"),
            3.2,
        )
    hotel(sh, M)
    # forest on the hill and hedges at the terrace
    n = 0
    local = M.inverted()
    for k in range(4600):
        x, y = rnd.uniform(20, 215), rnd.uniform(200, 440)
        d = -float(island.shore(np.array(x), np.array(y)))
        if d < 20:
            continue
        q = local @ Vector((x, y, hz))
        if -39 < q.x < 39 and -16 < q.y < 25:
            continue
        if q.y < -10 and rnd.random() < 0.80:
            continue
        r = rnd.uniform(3.4, 6.6) * (1 if q.y > 24 else 0.42)
        z = ground(x, y)
        sh.blob((x, y, z + r * 0.35), r, rnd.choice(("leaf", "leaf", "leaf_b")), k)
        n += 1
    for u in np.arange(-36, 37, 2.6):
        if abs(u) < 4:
            continue
        p = M @ Vector((u + rnd.uniform(-0.6, 0.6), -16.2 + rnd.uniform(-1.2, 0.8), 0))
        r = rnd.uniform(1.2, 2.1)
        sh.blob((p.x, p.y, ground(p.x, p.y) + r * 0.3), r, rnd.choice(("leaf", "leaf_b")), int(u * 10) + 999)
    # beach
    for i, (x, y, k) in enumerate(
        (
            (34, 169.5, 0),
            (40.5, 175, 1),
            (45.5, 168, 0),
            (54, 173, 1),
            (62, 167.5, 0),
            (71, 172, 1),
            (76.5, 167.5, 0),
            (24, 184, 1),
        )
    ):
        parasol(sh, Vector((x, y, ground(x, y))), 2.2, ("sun_trim", "parasol_b") if k else ("parasol_a", "parasol_b"))
    for i, (x, y, r) in enumerate(((-7, 176, 1.8), (-4.6, 174.4, 1.1), (-9.5, 178.5, 1.2), (1, 169, 0.9))):
        sh.blob((x, y, ground(x, y) + 0.1), r, "rock", 40 + i, 0.7)
    # palms: the tall one stands in front of the sun
    for x, y, h, lean, r, s in (
        (5.5, 176, 26.5, (4.2, 0), 10.4, 3),
        (13.5, 184, 17.5, (-3.4, 0), 8.0, 8),
        (20, 190, 21, (3.5, -1), 8.4, 12),
        (28, 199, 15, (-2, 0), 7.2, 21),
        (87, 190, 21, (4.5, -2), 8.8, 5),
        (80, 186, 15, (-3.2, 0), 7.4, 14),
        (94, 200, 24, (2, 0), 9, 33),
        (42, 232, 22, (-3, 0), 8.0, 17),
        (52, 224, 17, (2.5, 0), 7.2, 26),
    ):
        palm(sh, (x, y, ground(x, y) - 0.4), h, lean, r, s, trunk_r=0.36 + h * 0.008)
    pier(sh, (4, 168, 0), (-9.0, 154, 0))
    launch(sh, Vector((3.6, 147.5, 0)), math.radians(206))
    return sh


def fore_scene():
    """The near palm that frames the right edge."""
    sh = Shape()
    palm(sh, (20.2, 44, -8), 30.6, (-4.0, 0), 7.6, 2, 17, 0.36, "fore_frond", "fore_trunk", 27, 1.7, 0.95)
    return sh


def materials():
    """One white diffuse material per ink; its pass index is the ink number."""
    result = {}
    for number, name in enumerate(INKS):
        material = bpy.data.materials.new(name)
        material.pass_index = number
        material.use_nodes = True
        tree = material.node_tree
        tree.nodes.clear()
        diffuse = tree.nodes.new("ShaderNodeBsdfDiffuse")
        diffuse.inputs[0].default_value = (1, 1, 1, 1)
        tree.links.new(diffuse.outputs[0], tree.nodes.new("ShaderNodeOutputMaterial").inputs[0])
        result[name] = material
    return result


def studio(width):
    """A level camera with a shifted lens, one sun without a penumbra, one sample per pixel and no light bounces."""
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.render.threads_mode, scene.render.threads = "FIXED", 4
    scene.render.film_transparent = True
    scene.render.resolution_x, scene.render.resolution_y = width, width * 9 // 16
    scene.render.resolution_percentage = 100
    cycles = scene.cycles
    cycles.device, cycles.samples, cycles.max_bounces = "CPU", 1, 0
    cycles.use_adaptive_sampling = cycles.use_denoising = cycles.use_light_tree = False
    cycles.light_sampling_threshold = 0
    cycles.pixel_filter_type, cycles.filter_width = "BOX", 0.01
    scene.world = bpy.data.worlds.new("dark")
    scene.world.color = (0, 0, 0)
    scene.world.cycles.sampling_method = "NONE"  # otherwise half the samples look at the dark sky
    lens = bpy.data.cameras.new("camera")
    lens.sensor_width, lens.lens, lens.clip_end = 36, 36 * island.FOCAL, 4000
    lens.shift_y = (island.HORIZON - 0.5) * 9 / 16
    camera = scene.camera = bpy.data.objects.new("camera", lens)
    camera.location, camera.rotation_euler = (0, 0, island.CAM_H), (math.pi / 2, 0, 0)
    lamp = bpy.data.lights.new("sun", "SUN")
    lamp.energy, lamp.angle = math.pi, 0
    sun = bpy.data.objects.new("sun", lamp)
    for item in (camera, sun):
        bpy.context.collection.objects.link(item)
    layer = bpy.context.view_layer
    layer.use_pass_material_index = layer.use_pass_diffuse_direct = layer.use_pass_position = True
    image = scene.render.image_settings
    image.media_type = "MULTI_LAYER_IMAGE"
    image.file_format, image.color_depth, image.exr_codec = "OPEN_EXR_MULTILAYER", "32", "ZIP"
    return sun


def shoot(name, light, sun, out):
    """Render one part and keep only the numbers the print needs."""
    sun.rotation_euler = light.to_track_quat("Z", "Y").to_euler()
    path = str(out / f"{name}.exr")
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    f = oiio.ImageInput.open(path)
    chans = {}
    part = 0  # one part per pass
    while f.seek_subimage(part, 0):
        px = f.read_image(part, 0, 0, 100, oiio.FLOAT)
        chans |= {q.lower(): px[:, :, i] for i, q in enumerate(f.spec().channelnames)}
        part += 1
    f.close()

    def pick(*k):
        return next(v for q, v in chans.items() if all(s in q for s in k))

    ink = np.rint(pick("material")).astype(np.uint8)
    if name == "mirror":
        ink[pick("position", ".z") > -0.03] = 0  # nothing under water mirrors
    x, y = pick("position", ".x"), pick("position", ".y")
    inland = np.zeros(ink.shape, np.float32)
    flat = np.isin(ink, [ID["sand"], ID["sea"], ID["grass"]])
    inland[flat] = -island.shore(x[flat], y[flat])
    np.savez(
        out / f"{name}.npz",
        ink=ink,
        inland=np.clip(inland, -120, 60).astype(np.float16),
        y=np.clip(y, 0, 4000).astype(np.float16),
        light=(np.clip(pick("diff", ".r"), 0, 1) * 255).astype(np.uint8),
    )
    Path(path).unlink()


def main():
    out, width, *parts = sys.argv[sys.argv.index("--") + 1 :]
    out, parts = Path(out), parts or ["main", "mirror", "fore"]
    out.mkdir(parents=True, exist_ok=True)
    for item in list(bpy.data.objects):
        bpy.data.objects.remove(item)
    MATS.update(materials())
    sun = studio(int(width))
    if "main" in parts or "mirror" in parts:
        boat = Shape()
        sailboat(boat, Vector((-6.2, 300, 0)), 1.22, math.radians(-27))
        objects = [main_scene().build("island"), boat.build("boat")]
        if "main" in parts:
            sea = Shape()
            sea.add([(-900, 60, 0), (900, 60, 0), (6000, 3900, 0), (-6000, 3900, 0)], [(0, 1, 2, 3)], "sea")
            sea = sea.build("sea")
            shoot("main", LIGHT, sun, out)
            bpy.data.objects.remove(sea)
        if "mirror" in parts:  # the same scene upside down
            for item in objects:
                item.scale = (1, 1, -1)
            shoot("mirror", Vector((LIGHT.x, LIGHT.y, -LIGHT.z)), sun, out)
        for item in objects:
            bpy.data.objects.remove(item)
    if "fore" in parts:
        fore_scene().build("fore")
        shoot("fore", LIGHT, sun, out)


main()
