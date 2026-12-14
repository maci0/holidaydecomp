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


def win32_resources(directory: Path, icon: bytes, forms: list[dfm.Component]) -> None:
    directory.mkdir(parents=True, exist_ok=True)
    (directory / 'HD.ico').write_bytes(icon)
    lines = ['LANGUAGE 0, 0', 'MAINICON ICON "HD.ico"']
    for form in forms:
        name = form.cls.upper()
        stream = b'TPF0' + dfm.encode(form)
        parsed, end = dfm.parse_form(stream)
        if end != len(stream) or dfm.encode(parsed) != stream[4:]:
            raise ValueError(f'Invalid form stream for {name}')
        (directory / f'{name}.dfm').write_bytes(stream)
        lines.append(f'{name} RCDATA "{name}.dfm"')
    (directory / 'HOLIDAYE.rc').write_text('\n'.join(lines) + '\n')


def prepare(root: Path = ROOT, target: str = "main", *, free_data: bool = False,
            win32_dir: Path | None = None) -> None:
    if win32_dir is not None and (target != 'english' or not free_data):
        raise ValueError('Win32 requires the English form layout and free icon')
    resource_name = {"main": "HOLIDAY.RES", "english": "HOLIDAYE.RES"}[target]
    source = root / 'src/main'
    data = root / 'src/data'
    for include in sorted(data.glob('*.INC')):
        if not (source / (include.stem + '.PAS')).is_file():
            raise ValueError('No owning source unit for ' + include.name)
        shutil.copyfile(include, source / include.name)
    for name in ('GRAPHICS.PAS', 'SDKPRIM.INC'):
        shutil.copyfile(root / 'src/runtime' / name, source / name)
    icon_name = 'free-data-icon.json' if free_data else 'icon.json'
    icon, prefix = icon_resources(json.loads((data / icon_name).read_text()))
    forms = load_forms(root / "src/forms/layouts.json", target=target)
    main = next(form for form in forms if form.cls == 'THauptschirm')
    if any(name == 'Icon.Data' for name, _ in main.props):
        raise ValueError('Icon.Data already has a source owner')
    main.props.insert(10, ('Icon.Data', dfm.Binary(icon)))
    if win32_dir is not None:
        win32_resources(win32_dir, icon, forms)
        resource_name = 'HOLIDAYE.rc'
    else:
        (source / resource_name).write_bytes(prefix + resource(forms))
    print(f"Prepared {resource_name} and owner data includes from source")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", nargs="?", choices=("main", "english"), default="main")
    parser.add_argument("--free-data", action="store_true")
    parser.add_argument("--win32-dir", type=Path)
    args = parser.parse_args()
    prepare(target=args.target, free_data=args.free_data, win32_dir=args.win32_dir)
