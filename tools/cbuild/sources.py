"""Where the C lives: src/c/<area>/<name>.c, each naming its Pascal unit on its first line (`/* ANIM.PAS: ... */`)."""

import re
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
C_ROOT = ROOT / "src" / "c"
C_INCLUDE = C_ROOT / "include"  # headers shared by every unit; a unit's own header sits beside its .c
UNIT_MARKER = re.compile(r"/\* (\w+)\.PAS: ")


def unit_of(source: Path) -> str:
    """The Pascal unit (upper case) whose routines source holds."""
    with source.open(encoding="latin-1") as f:
        m = UNIT_MARKER.match(f.readline())
    if not m:
        raise SystemExit(f"{source}: first line must name its Pascal unit, as `/* ANIM.PAS: ... */`")
    return m.group(1).upper()


def c_sources() -> dict[str, Path]:
    """Pascal unit -> C file, in unit order."""
    found: dict[str, Path] = {}
    for source in sorted(C_ROOT.glob("*/*.c")):
        unit = unit_of(source)
        if unit in found:
            raise SystemExit(f"{source} and {found[unit]} both hold {unit}.PAS")
        found[unit] = source
    return dict(sorted(found.items()))
