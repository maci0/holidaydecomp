"""Stage Pascal initializers and encode edition-specific resources from tracked source."""
import argparse
from pathlib import Path
import json
import re
import shutil
import struct

from rebrew.formats import dfm
from rebrew.formats.win16_res import encode_resource

from delphi_disc import disc_file
from gen_forms import load_forms, resource

ROOT = Path(__file__).resolve().parent.parent
# The Japanese disc has the English program, linked with other resources.
RESOURCES = {"main": "HOLIDAY.RES", "english": "HOLIDAYE.RES", "erweitert": "HOLIDAYX.RES", "japan": "HOLIDAYE.RES"}
# Its Delphi was English; the toolchain image and the other three games have the German messages.
# DCC reads a message file from the directory of the unit that names it, so the units come along.
ENGLISH_MESSAGES = {
    "CONSTS.DCU": "0856fda702f9e807bb7944961cd7b252f0299c46034f641c63a6019e58bd20ba",
    "CONSTS.RES": "9b4c14dd6d89a67579635f072f890f8c80b0963b218d98faaf9a4f7443dc4f42",
    "MCIMSG.RES": "0a005af4a2cc14e9a735c9e5766e00dfca25c453e28c90502632a2338bdd175f",
    "MPLAYER.DCU": "a4298edcffa59b1f35701403f2f5be7e4af206e39494cc7a9a3fdb391618f9ba",
    "SYSUTILS.DCU": "ecaa0b50e7166dda1b882b53f94cada34a67814efcb621b757569e4eccb6660b",
    "SYSUTILS.RES": "94bb2f15ea1bf5c19cb3b7adfe68ebbdafe4de8cc5b9ff26c7cfb87bf340bf7b",
}


def icon_resources(model, reserved=0):
    palette = model['palette_rgb']
    colors = model['color_index_rows']
    transparency = model['transparency_rows']
    if (len(palette) != 16 or any(len(rgb) != 3 or any(type(c) is not int or not 0 <= c <= 255
                                                    for c in rgb) for rgb in palette)
            or len(colors) != 32 or any(not re.fullmatch('[0-9a-fA-F]{32}', row) for row in colors)
            or len(transparency) != 32 or any(not re.fullmatch('[01]{32}', row) for row in transparency)):
        raise ValueError('Expected a 32 by 32 indexed icon with 16 RGB colors and a transparency mask')
    pixels = b''.join(bytes.fromhex(row) for row in reversed(colors))
    mask = b''.join(int(row, 2).to_bytes(4, 'big') for row in reversed(transparency))
    bitmap = struct.pack('<IiiHHIIiiII', 40, 32, 64, 1, 4, 0, len(pixels) + len(mask), 0, 0, 0, 0)
    bitmap += bytes(c for r, g, b in palette for c in (b, g, r, 0)) + pixels + mask
    group = struct.pack('<HHHBBBBHHIH', 0, 1, 1, 32, 32, 16, reserved, 1, 4, len(bitmap), 1)
    icon = struct.pack('<HHHBBBBHHII', 0, 1, 1, 32, 32, 16, 0, 0, 0, len(bitmap), 22) + bitmap
    resources = encode_resource(1, bitmap, 3, 0x1010) + encode_resource('MAINICON', group, 14, 0x1010)
    return icon, resources


def stage_data(root: Path, output: Path) -> None:
    for include in sorted((root / 'src/data').glob('*.INC')):
        if not (root / 'src/main' / (include.stem + '.PAS')).is_file():
            raise ValueError('No owning source unit for ' + include.name)
        shutil.copyfile(include, output / include.name)


def stage_runtime(root: Path, output: Path) -> None:
    for name in ('GRAPHICS.PAS', 'SDKPRIM.INC'):
        shutil.copyfile(root / 'src/runtime' / name, output / name)


def forms_with_icon(root: Path, target: str, icon: bytes) -> list[dfm.Component]:
    forms = load_forms(root / 'src/forms/layouts.json', target=target)
    main = next(form for form in forms if form.cls == 'THauptschirm')
    if any(name == 'Icon.Data' for name, _ in main.props):
        raise ValueError('Icon.Data already has a source owner')
    main.props.insert(10, ('Icon.Data', dfm.Binary(icon)))
    return forms


def write_resources(root: Path, output: Path, target: str, icon_name: str = 'icon.json') -> None:
    icon, prefix = icon_resources(json.loads((root / 'src/data' / icon_name).read_text()),
                                  reserved=0xC0 if target == 'japan' else 0)
    (output / RESOURCES[target]).write_bytes(prefix + resource(forms_with_icon(root, target, icon)))
    print(f"Prepared {RESOURCES[target]} and owner data includes from source")


def stage_messages(root: Path, output: Path, target: str) -> None:
    """Put the English Delphi messages beside the program, or remove those of an earlier build."""
    for name, sha256 in ENGLISH_MESSAGES.items():
        if target == "japan":
            (output / name).write_bytes(disc_file(root / "toolchain" / name, f"LIB/{name}", sha256))
        else:
            (output / name).unlink(missing_ok=True)


def prepare(root: Path = ROOT, target: str = "main") -> None:
    output = root / 'src/main'
    stage_data(root, output)
    stage_runtime(root, output)
    stage_messages(root, output, target)
    write_resources(root, output, target)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", nargs="?", choices=tuple(RESOURCES), default="main")
    prepare(target=parser.parse_args().target)
