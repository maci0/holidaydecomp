"""sources.py on the real src/c tree."""

import sys
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path.insert(0, str(ROOT / "tools"))
from cbuild.sources import C_ROOT, c_sources, unit_of  # noqa: E402


def test_every_c_file_names_a_pascal_unit_once():
    sources = c_sources()
    assert sources["BAUMENU"] == C_ROOT / "ui" / "build_menu.c"
    assert sources["DUMMY"] == C_ROOT / "game" / "map_queries.c"
    assert len(sources) == len(list(C_ROOT.glob("*/*.c")))
    for unit, path in sources.items():
        assert (ROOT / "src" / "main" / f"{unit}.PAS").is_file(), path


def test_a_header_names_no_unit():
    try:
        unit_of(C_ROOT / "include" / "types.h")
    except SystemExit as e:
        assert "first line must name its Pascal unit" in str(e)
    else:
        raise AssertionError("types.h accepted as a unit")
