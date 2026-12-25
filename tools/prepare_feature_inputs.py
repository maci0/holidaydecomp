"""Stage sources and resources for the HD, free data and Win32 builds outside src/main.

win32 is the original game with its own icon, the others have the free data icon. win16-hd and win32-hd also get their
pictures from src/art."""
import argparse
import json
from pathlib import Path
import shutil

from rebrew.formats import dfm
from rebrew.formats.win16_res import encode_resource

from prepare_build_inputs import ROOT, RESOURCES, forms_with_icon, icon_resources, stage_data, stage_runtime, write_resources

ICON = 'free-data-icon.json'
ORIGINAL_ICON = 'icon.json'
# The wood beside the row of icons and, for LAN games, the network keys, at interface scale 1 and 2.
PICTURES = {'win16-hd': ('WOOD1', 'WOOD2'), 'win32-hd': ('WOOD1', 'WOOD2', 'KEYS1', 'KEYS2')}
BITMAP_RESOURCE = 2
FILE_HEADER_BYTES = 14


def win32_resources(directory: Path, name: str, icon: bytes, forms: list[dfm.Component]) -> None:
    directory.mkdir(parents=True, exist_ok=True)
    (directory / 'GAME.ico').write_bytes(icon)
    lines = ['LANGUAGE 0, 0', 'MAINICON ICON "GAME.ico"']
    for form in forms:
        resource = form.cls.upper()
        stream = b'TPF0' + dfm.encode(form)
        parsed, end = dfm.parse_form(stream)
        if end != len(stream) or dfm.encode(parsed) != stream[4:]:
            raise ValueError(f'Invalid form stream for {resource}')
        (directory / f'{resource}.dfm').write_bytes(stream)
        lines.append(f'{resource} RCDATA "{resource}.dfm"')
    (directory / name).write_text('\n'.join(lines) + '\n')


def prepare(system: str, stage: Path, target: str = "english", root: Path = ROOT) -> None:
    if system == 'win32-hd' and target != 'english':
        raise ValueError('Win32 HD requires the English form layout')
    source = root / 'src/main'
    if stage.resolve() == source.resolve():
        raise ValueError('Feature builds require a staging directory outside src/main')
    stage.mkdir(parents=True, exist_ok=True)
    for unit in (*source.glob('*.PAS'), source / 'HOLIDAY.DPR'):
        if unit.name != 'GRAPHICS.PAS':
            shutil.copyfile(unit, stage / unit.name)
    stage_data(root, stage)
    if system in ('win16', 'win16-hd'):
        stage_runtime(root, stage)
        write_resources(root, stage, target, ICON)
        with (stage / RESOURCES[target]).open('ab') as resources:
            for name in PICTURES.get(system, ()):
                bitmap = (root / f'src/art/{name}.BMP').read_bytes()[FILE_HEADER_BYTES:]
                resources.write(encode_resource(name, bitmap, BITMAP_RESOURCE))
        return
    model = ICON if system == 'win32-hd' else ORIGINAL_ICON
    icon, _ = icon_resources(json.loads((root / 'src/data' / model).read_text()))
    script = Path(RESOURCES[target]).with_suffix('.rc').name
    win32_resources(stage, script, icon, forms_with_icon(root, target, icon))
    with (stage / script).open('a') as lines:
        for name in PICTURES.get(system, ()):
            shutil.copyfile(root / f'src/art/{name}.BMP', stage / f'{name}.BMP')
            lines.write(f'{name} BITMAP "{name}.BMP"\n')
    print(f"Prepared {script} and owner data includes from source")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("system", choices=("win16", "win16-hd", "win32", "win32-hd"))
    parser.add_argument("stage", type=Path)
    parser.add_argument("target", nargs="?", choices=tuple(RESOURCES), default="english")
    args = parser.parse_args()
    prepare(args.system, args.stage, args.target)
