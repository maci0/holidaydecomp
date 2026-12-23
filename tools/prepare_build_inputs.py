"""Stage Pascal initializers and encode edition-specific resources from tracked source."""
import argparse
from pathlib import Path
import json
import re
import shutil
import struct

from rebrew.formats import dfm
from rebrew.formats.win16_res import encode_resource

from gen_forms import load_forms, resource

ROOT = Path(__file__).resolve().parent.parent
RESOURCES = {"main": "HOLIDAY.RES", "english": "HOLIDAYE.RES"}


def icon_resources(model):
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
    group = struct.pack('<HHHBBBBHHIH', 0, 1, 1, 32, 32, 16, 0, 1, 4, len(bitmap), 1)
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
    icon, prefix = icon_resources(json.loads((root / 'src/data' / icon_name).read_text()))
    (output / RESOURCES[target]).write_bytes(prefix + resource(forms_with_icon(root, target, icon)))
    print(f"Prepared {RESOURCES[target]} and owner data includes from source")


def prepare(root: Path = ROOT, target: str = "main") -> None:
    output = root / 'src/main'
    stage_data(root, output)
    stage_runtime(root, output)
    write_resources(root, output, target)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", nargs="?", choices=tuple(RESOURCES), default="main")
    prepare(target=parser.parse_args().target)
