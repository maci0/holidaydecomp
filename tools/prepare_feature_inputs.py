"""Stage sources and free-data resources for the HD, Win32 and LAN builds outside src/main."""
import argparse
import json
from pathlib import Path
import shutil

from rebrew.formats import dfm

from prepare_build_inputs import ROOT, RESOURCES, forms_with_icon, icon_resources, stage_data, stage_runtime, write_resources

ICON = 'free-data-icon.json'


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


def prepare(system: str, stage: Path, target: str = "english", root: Path = ROOT) -> None:
    if system == 'win32' and target != 'english':
        raise ValueError('Win32 requires the English form layout')
    source = root / 'src/main'
    if stage.resolve() == source.resolve():
        raise ValueError('Feature builds require a staging directory outside src/main')
    stage.mkdir(parents=True, exist_ok=True)
    for unit in (*source.glob('*.PAS'), source / 'HOLIDAY.DPR'):
        if unit.name != 'GRAPHICS.PAS':
            shutil.copyfile(unit, stage / unit.name)
    stage_data(root, stage)
    if system == 'win16':
        stage_runtime(root, stage)
        write_resources(root, stage, target, ICON)
        return
    icon, _ = icon_resources(json.loads((root / 'src/data' / ICON).read_text()))
    win32_resources(stage, icon, forms_with_icon(root, target, icon))
    print("Prepared HOLIDAYE.rc and owner data includes from source")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("system", choices=("win16", "win32"))
    parser.add_argument("stage", type=Path)
    parser.add_argument("target", nargs="?", choices=tuple(RESOURCES), default="english")
    args = parser.parse_args()
    prepare(args.system, args.stage, args.target)
