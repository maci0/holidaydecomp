"""Render the HD program's own artwork with Blender: the plank behind the row of icons and the network keys.

    blender -b --factory-startup --python-exit-code 1 --python tools/render_hd_art.py [-- DIRECTORY]

Writes src/art/WOOD1.BMP and WOOD2.BMP (8 bits, PLANK_WIDTH pixels at interface scale 1 and 2) and KEYS1.BMP and
KEYS2.BMP (24 bits). A row of KEYS holds one state for each style of the game's keys, see STATES and STYLES.
The mean of WOOD's palette over the picture is MEAN in every channel: PLUSVIEW.PAS multiplies it to the color of the wood in
the installed graphics. The plank repeats without a seam.
"""
from __future__ import annotations

from math import cos, pi, sin
from pathlib import Path
import struct
import sys
import tempfile

import bpy
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
PLANK_WIDTH, STRIP_HEIGHT = 1600, 25  # pixels at scale 1
MEAN = 128
WOOD_SAMPLES, KEY_SAMPLES = 24, 96
WOOD_OVERSAMPLING = 4
KEY_SIDE, KEY_OVERSAMPLING = 25, 16
STATES = ("good", "waiting", "lost")
STYLES = ("enamel", "plain")  # of the free graphics and of the original ones
THREADS = 8
SEED = 1996


# --- pictures ---------------------------------------------------------------

def linear(color: str) -> tuple[float, float, float, float]:
    channels = [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    r, g, b = (c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4 for c in channels)
    return r, g, b, 1.0


def rgb(color: str) -> np.ndarray:
    return np.array([int(color[i:i + 2], 16) for i in (1, 3, 5)], float) / 255


def blurred(noise: np.ndarray, across: float, along: float) -> np.ndarray:
    """Gaussian blur that wraps around, scaled back to mean 0 and deviation 1."""
    fy = np.fft.fftfreq(noise.shape[0])[:, None]
    fx = np.fft.rfftfreq(noise.shape[1])[None, :]
    keep = np.exp(-2 * (pi * across * fy) ** 2 - 2 * (pi * along * fx) ** 2)
    result = np.fft.irfft2(np.fft.rfft2(noise) * keep, noise.shape)
    result -= result.mean()
    return result / result.std()


def shrink(picture: np.ndarray, factor: int) -> np.ndarray:
    height, width = picture.shape[0] // factor, picture.shape[1] // factor
    return picture.reshape(height, factor, width, factor, -1).mean((1, 3))


def sharpen(picture: np.ndarray, amount: float) -> np.ndarray:
    padded = np.pad(picture, ((1, 1), (1, 1), (0, 0)), "edge")
    around = (padded[:-2, 1:-1] + padded[2:, 1:-1] + padded[1:-1, :-2] + padded[1:-1, 2:]) / 4
    return picture + amount * (picture - around)


def to_image(name: str, pixels: np.ndarray) -> bpy.types.Image:
    """Linear colors or, with one channel, plain numbers."""
    height, width = pixels.shape[:2]
    image = bpy.data.images.new(name, width, height, float_buffer=True, is_data=True)
    full = np.ones((height, width, 4), np.float32)
    full[..., :3] = pixels.reshape(height, width, -1)
    image.pixels.foreach_set(full[::-1].ravel())
    image.pack()
    return image


def write_bmp(path: Path, pixels: np.ndarray, palette: np.ndarray | None = None) -> None:
    height, width = pixels.shape[:2]
    bits = 24 if palette is None else 8
    stored = pixels[::-1, :, ::-1] if palette is None else pixels[::-1]
    rows = stored.astype(np.uint8).reshape(height, -1)
    rows = np.pad(rows, ((0, 0), (0, -rows.shape[1] % 4)))
    table = b"" if palette is None else b"".join(bytes((int(b), int(g), int(r), 0)) for r, g, b in palette)
    start = 54 + len(table)
    header = struct.pack("<2sIIIIiiHHIIiiII", b"BM", start + rows.size, 0, start, 40, width, height, 1, bits, 0,
                         rows.size, 0, 0, len(table) // 4, 0)
    path.write_bytes(header + table + rows.tobytes())


# --- scene ------------------------------------------------------------------

def clear(width: int, height: int, across: float, samples: int) -> bpy.types.Scene:
    """An empty scene seen from above, across units wide, with the origin at the picture's middle."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.seed = 0
    scene.cycles.use_denoising = False
    scene.render.threads_mode, scene.render.threads = "FIXED", THREADS
    scene.render.resolution_x, scene.render.resolution_y = width, height
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "16"
    scene.view_settings.view_transform = "Standard"
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = across
    camera.location = (0, 0, 60)
    scene.collection.objects.link(camera)
    scene.camera = camera
    world = bpy.data.worlds.new("room")
    scene.world = world
    world.use_nodes = True
    background = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    background.inputs["Color"].default_value = linear("#fff3df")
    background.inputs["Strength"].default_value = .55
    return scene


def sun(strength: float, direction: tuple[float, float, float], angle: float) -> None:
    from mathutils import Vector
    light = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    light.data.energy, light.data.angle = strength, angle
    light.data.color = linear("#fff4e0")[:3]
    light.rotation_euler = Vector(direction).to_track_quat("Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(light)


def surface(name: str, color: str, rough: float, metal: float = 0, glow: float = 0, coat: float = 0) -> bpy.types.Material:
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    shader = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = linear(color)
    shader.inputs["Roughness"].default_value = rough
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Coat Weight"].default_value = coat
    shader.inputs["Emission Color"].default_value = linear(color)
    shader.inputs["Emission Strength"].default_value = glow
    return material


def render(scene: bpy.types.Scene, work: Path) -> np.ndarray:
    """The rendered picture from the top row down, with values as stored."""
    scene.render.filepath = str(work / "render.png")
    bpy.ops.render.render(write_still=True)
    image = bpy.data.images.load(scene.render.filepath)
    width, height = image.size
    image.colorspace_settings.name = "Non-Color"
    pixels = np.empty(width * height * 4, np.float32)
    image.pixels.foreach_get(pixels)
    return pixels.reshape(height, width, 4)[::-1].astype(float)


# --- the plank --------------------------------------------------------------

def timber(width: int, height: int, scale: int) -> tuple[np.ndarray, np.ndarray]:
    """Color and relief of a flat sawn board: a cut through growth rings that bend around a few knots."""
    noise = np.random.default_rng(SEED)
    y, x = np.mgrid[0:height, 0:width] / scale  # in pixels at scale 1

    def field(across: float, along: float) -> np.ndarray:
        """Wraps in both directions; the board shows only the upper half of a taller one."""
        return blurred(noise.standard_normal((height * 4, width)), across * scale, along * scale)[:height]

    pith = 12 + 17 * field(200, 130)[:1] + 4 * field(200, 45)[:1]
    depth = 15 + 5 * field(200, 150)[:1]
    around = y - pith + 1.1 * field(5, 60) + .35 * field(1.6, 28)
    # Fibers part before a knot and close behind it.
    knots = np.zeros_like(y)
    for at, row, size in ((214, 7.5, 2.1), (590, 18.5, 1.5), (871, 5.5, 1.3), (1129, 16, 2.4), (1452, 9, 1.6)):
        along = (x - at + PLANK_WIDTH / 2) % PLANK_WIDTH - PLANK_WIDTH / 2
        near = np.exp(-(along / (9 * size)) ** 2)
        around += near * np.sign(y - row) * -1.5 * size * np.exp(-np.abs(y - row) / (2.2 * size))
        knots += np.exp(-((along / (1.35 * size)) ** 2 + ((y - row) / (.8 * size)) ** 2))
    radius = np.sqrt(around ** 2 + depth ** 2)
    ring = radius / 1.55 + .3 * field(2, 70)
    phase = ring % 1
    late = np.clip(phase / .82, 0, 1) ** 2.4 * np.clip((1 - phase) / .18, 0, 1)
    fibers = field(.16, 9)
    pores = np.clip(field(.13, 3.2) - 1.15, 0, None)
    broad = field(4, 90)
    tone = .56 + .075 * broad + .055 * fibers - .3 * late - .13 * pores - .5 * np.clip(knots, 0, 1)
    ramp = [(0, "#1f0f07"), (.2, "#46250f"), (.42, "#743f1c"), (.62, "#97592c"), (.82, "#b87b43"), (1, "#d9a869")]
    stops = np.array([t for t, _ in ramp])
    colors = np.array([linear(c)[:3] for _, c in ramp])
    tone = np.clip(tone, 0, 1)
    color = np.stack([np.interp(tone, stops, colors[:, i]) for i in range(3)], -1)
    relief = .5 - .2 * late - .3 * pores + .05 * fibers - .25 * knots
    return color, relief


def plank(work: Path) -> np.ndarray:
    scale = 2 * WOOD_OVERSAMPLING
    width, height = PLANK_WIDTH * scale, STRIP_HEIGHT * scale
    scene = clear(width, height, PLANK_WIDTH, WOOD_SAMPLES)
    sun(3.1, (-.55, 1.15, 1.25), .3)
    color, relief = timber(width // 2, height // 2, scale // 2)

    # The moulding, from the lower edge to the upper one: a rolled edge, a groove, the slightly rounded face.
    section = [(-12.6, -1.6), (-12.45, -.7), (-12.1, -.1), (-11.6, .14), (-11.05, .16), (-10.7, 0), (-10.45, -.18),
               (-10.2, -.1), (-9.9, .12)]
    section += [(y, .12 + .42 * cos(y / 9.9 * pi / 2)) for y in np.linspace(-9.4, 9.4, 25)]
    section += [(-y, z) for y, z in section[8::-1]]
    ends = (-PLANK_WIDTH, PLANK_WIDTH)
    count = len(section)
    mesh = bpy.data.meshes.new("plank")
    mesh.from_pydata([(x, y, z) for x in ends for y, z in section], [],
                     [(i, i + count, i + count + 1, i + 1) for i in range(count - 1)])
    layer = mesh.uv_layers.new(name="board")
    for loop in mesh.loops:
        x, y, _ = mesh.vertices[loop.vertex_index].co
        layer.data[loop.index].uv = (x / PLANK_WIDTH + .5, y / STRIP_HEIGHT + .5)
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    board = bpy.data.objects.new("plank", mesh)
    scene.collection.objects.link(board)

    material = surface("varnish", "#8a5028", .42, coat=.35)
    tree = material.node_tree
    shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    shader.inputs["Coat Roughness"].default_value = .22
    for name, pixels, target in (("color", color, "Base Color"), ("relief", relief, "Normal")):
        texture = tree.nodes.new("ShaderNodeTexImage")
        texture.image = to_image(name, pixels)
        if name == "relief":
            bump = tree.nodes.new("ShaderNodeBump")
            bump.inputs["Strength"].default_value = .55
            bump.inputs["Distance"].default_value = .22
            tree.links.new(texture.outputs["Color"], bump.inputs["Height"])
            tree.links.new(bump.outputs["Normal"], shader.inputs[target])
        else:
            tree.links.new(texture.outputs["Color"], shader.inputs[target])
    mesh.materials.append(material)
    return render(scene, work)[..., :3]


def write_wood(path: Path, picture: np.ndarray) -> None:
    """Wood is a line through the color cube, so 256 steps of brightness hold it."""
    light = picture @ (.299, .587, .114)
    order = np.argsort(light, axis=None, kind="stable")
    low, high = np.percentile(light, (.05, 99.95))
    index = np.clip(np.round((light - low) / (high - low) * 255), 0, 255).astype(np.uint8)
    flat = picture.reshape(-1, 3)
    curve = np.stack([np.polynomial.Polynomial.fit(light.ravel()[order][::7], flat[order][::7, i], 5)(
        np.linspace(low, high, 256)) for i in range(3)], -1)
    palette = np.clip(curve, 0, 1)
    for _ in range(4):  # clipping moves the mean
        palette = np.clip(palette * (MEAN / 255 / palette[index].reshape(-1, 3).mean(0)), 0, 1)
    write_bmp(path, index, np.round(palette * 255))


# --- the network keys -------------------------------------------------------

def block(name: str, at: tuple[float, float], size: tuple[float, float], low: float, high: float, round_by: float,
          material: bpy.types.Material) -> None:
    """A box with rounded edges, placed by its middle."""
    bpy.ops.mesh.primitive_cube_add(size=1, location=(*at, (low + high) / 2))
    box = bpy.context.object
    box.name = name
    box.scale = (*size, high - low)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bevel = box.modifiers.new("edges", "BEVEL")
    bevel.width, bevel.segments = round_by, 5
    box.data.materials.append(material)
    for polygon in box.data.polygons:
        polygon.use_smooth = True


def rod(points: list[tuple[float, float, float]], radius: float, material: bpy.types.Material) -> None:
    curve = bpy.data.curves.new("rod", "CURVE")
    curve.dimensions, curve.bevel_depth, curve.bevel_resolution = "3D", radius, 6
    curve.use_fill_caps = True
    spline = curve.splines.new("POLY")
    spline.points.add(len(points) - 1)
    for point, where in zip(spline.points, points):
        point.co = (*where, 1)
    rope = bpy.data.objects.new("rod", curve)
    curve.materials.append(material)
    bpy.context.scene.collection.objects.link(rope)


def ball(at: tuple[float, float, float], size: tuple[float, float, float], material: bpy.types.Material) -> None:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, location=at)
    sphere = bpy.context.object
    sphere.scale = size
    sphere.data.materials.append(material)
    for polygon in sphere.data.polygons:
        polygon.use_smooth = True


def arc(center: tuple[float, float], radius: float, start: float, end: float, z: float) -> list[tuple[float, float, float]]:
    return [(center[0] + radius * cos(a), center[1] + radius * sin(a), z) for a in np.linspace(start, end, 12)]


def screen_glass(light: str, deep: str, glow: float) -> bpy.types.Material:
    """Glass that is lighter at its upper left corner."""
    material = surface("glass", deep, .2, glow=glow, coat=.6)
    tree = material.node_tree
    shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    place = tree.nodes.new("ShaderNodeTexCoord")
    slope = tree.nodes.new("ShaderNodeVectorMath")
    slope.operation = "DOT_PRODUCT"
    slope.inputs[1].default_value = (-.55, .75, 0)
    ramp = tree.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[0].color = .0, linear(deep)
    ramp.color_ramp.elements[1].position, ramp.color_ramp.elements[1].color = .62, linear(light)
    tree.links.new(place.outputs["Generated"], slope.inputs[0])
    shift = tree.nodes.new("ShaderNodeMath")
    shift.inputs[1].default_value = .35
    tree.links.new(slope.outputs["Value"], shift.inputs[0])
    tree.links.new(shift.outputs[0], ramp.inputs["Fac"])
    tree.links.new(ramp.outputs["Color"], shader.inputs["Base Color"])
    tree.links.new(ramp.outputs["Color"], shader.inputs["Emission Color"])
    return material


def computer(at: tuple[float, float], low: float, screen: tuple[str, str], lit: bool) -> None:
    x, y = at
    case = surface("case", "#2c5878", .34, metal=.2, coat=.6)
    block("foot", (x, y - 5.1), (6.4, 1.5), low, low + .9, .35, case)
    block("neck", (x, y - 4.2), (2.8, 1.8), low, low + .8, .2, case)
    block("case", (x, y), (11.4, 8.7), low, low + 2.2, .8, case)
    block("rim", (x, y + .1), (9.5, 6.7), low + 1.9, low + 2.35, .25, surface("rim", "#0b1620", .6))
    block("glass", (x, y + .1), (8.7, 5.9), low + 2.1, low + 2.5, .3, screen_glass(*screen, .4 if lit else .05))


def symbol(state: str, work: Path) -> np.ndarray:
    """Two computers and the cable between them. A mark tells the states apart without color."""
    side = KEY_SIDE * KEY_OVERSAMPLING
    scene = clear(side, side, KEY_SIDE, KEY_SAMPLES)
    sun(3.4, (-1, 1.5, 1.7), .3)
    green, amber, off = ("#62f58a", "#07943c"), ("#ffdd55", "#e88a00"), ("#6d8699", "#17242e")
    lit, far = {"good": (green, green), "waiting": (amber, off), "lost": (off, off)}[state]
    # The near computer is this one, the far one the other player's.
    computer((-4.9, 5.0), 0, far, state == "good")
    computer((4.4, -2.9), 1.4, lit, state != "lost")
    wire = surface("wire", "#f4b52a", .3, metal=.35, glow=.12)
    corner = arc((-6.0, -4.6), 1.9, pi, 3 * pi / 2, .8)
    if state == "lost":
        rod([(-7.9, 0, .8), (-7.9, -2.7, .8)], .72, wire)
        rod([(-4.6, -6.5, .8), (-1, -6.5, .8)], .72, wire)
    else:
        rod([(-7.9, 0, .8), *corner, (-1, -6.5, .8)], .72, wire)
    mark = {"good": "#1f9d45", "waiting": "#e08a00", "lost": "#d8281e"}[state]
    badge(state, (7, 6), surface("badge", mark, .35, glow=.12, coat=.5), surface("mark", "#ffffff", .5, glow=.55))
    return render(scene, work)


def badge(state: str, at: tuple[float, float], disc: bpy.types.Material, mark: bpy.types.Material) -> None:
    x, y = at
    ball((x, y, 2.2), (4.3, 4.3, 1.5), disc)
    top = 4.0
    if state == "good":
        rod([(x - 2.1, y + .1, top), (x - .8, y - 1.4, top), (x + 2.0, y + 1.9, top)], .56, mark)
    elif state == "waiting":
        for dx in (-2, 0, 2):  # one pixel each at scale 1
            ball((x + dx, y, top), (.68, .68, .5), mark)
    else:
        for way in (-1, 1):
            rod([(x - 1.7 * way, y - 1.7, top), (x + 1.7 * way, y + 1.7, top)], .66, mark)


def steps(size: int, *colors: str) -> np.ndarray:
    """Colors from the top row to the bottom one."""
    at = np.linspace(0, 1, size)
    column = np.stack([np.interp(at, np.linspace(0, 1, len(colors)), [rgb(c)[i] for c in colors]) for i in range(3)], -1)
    return np.repeat(column[:, None], size, 1)


def rounded(size: int, scale: int, box: tuple[float, float, float, float], radius: float) -> np.ndarray:
    y, x = (np.mgrid[0:size, 0:size] + .5) / scale
    left, top, right, bottom = box
    dx = np.maximum(np.maximum(left + radius - x, x - right + radius), 0)
    dy = np.maximum(np.maximum(top + radius - y, y - bottom + radius), 0)
    return np.clip((radius - np.hypot(dx, dy)) * scale + .5, 0, 1)[..., None]


def blank_key(style: str) -> np.ndarray:
    """An idle key as in the row of icons: cream enamel in a brass rim, or a plain gray button."""
    scale = KEY_OVERSAMPLING
    size = KEY_SIDE * scale
    if style == "plain":
        key = np.empty((size, size, 3))
        key[:] = rgb("#b3b3b3")
        key[-scale:] = key[:, -scale:] = rgb("#636363")
        key[:scale] = key[:, :scale] = rgb("#e3e3e3")
        return key
    key = steps(size, "#52382b", "#634733", "#21160e")
    for box, radius, colors in (
        ((.65, .62, 24.35, 24.25), 3.4, ("#fff1c5", "#c59553", "#634024")),
        ((1.25, 1.34, 23.75, 23.67), 2.8, ("#e4b97b", "#a87543", "#67412b")),
        ((2.25, 2.1, 22.75, 20.8), 2.35, ("#fff0d2", "#dfcaaa", "#b89f80")),
    ):
        inside = rounded(size, scale, box, radius)
        key = key * (1 - inside) + steps(size, *colors) * inside
    return key


def compose(style: str, picture: np.ndarray) -> np.ndarray:
    scale = KEY_OVERSAMPLING
    key = blank_key(style)
    alpha = picture[..., 3]
    padded = np.zeros_like(alpha)
    padded[round(.9 * scale):, round(.5 * scale):] = alpha[:-round(.9 * scale), :-round(.5 * scale)]
    kernel = blurred_mask(padded, .55 * scale)
    key = key * (1 - .55 * kernel) + rgb("#291d14" if style == "enamel" else "#303030") * .55 * kernel
    rim = blurred_mask(alpha, .3 * scale)
    key = key * (1 - .5 * rim) + rgb("#1c242b") * .5 * rim
    shown = np.divide(picture[..., :3], 1, out=np.zeros_like(picture[..., :3]))
    return key * (1 - alpha[..., None]) + shown * alpha[..., None]


def blurred_mask(mask: np.ndarray, deviation: float) -> np.ndarray:
    fy, fx = np.fft.fftfreq(mask.shape[0])[:, None], np.fft.rfftfreq(mask.shape[1])[None, :]
    keep = np.exp(-2 * (pi * deviation) ** 2 * (fy ** 2 + fx ** 2))
    return np.clip(np.fft.irfft2(np.fft.rfft2(mask) * keep, mask.shape), 0, 1)[..., None]


def main() -> None:
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    output = Path(arguments[0]) if arguments else ROOT / "src/art"
    parts = arguments[1:] or ["wood", "keys"]
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output) as directory:
        work = Path(directory)
        if "wood" in parts:
            picture = plank(work)
            for scale in (1, 2):
                write_wood(output / f"WOOD{scale}.BMP", sharpen(shrink(picture, 2 * WOOD_OVERSAMPLING // scale), .25))
        if "keys" in parts:
            symbols = [symbol(state, work) for state in STATES]
            for scale in (1, 2):
                rows = [np.hstack([sharpen(shrink(compose(style, picture), KEY_OVERSAMPLING // scale), .35)
                                   for style in STYLES]) for picture in symbols]
                write_bmp(output / f"KEYS{scale}.BMP", np.clip(np.round(np.vstack(rows) * 255), 0, 255))


main()
