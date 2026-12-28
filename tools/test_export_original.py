"""The export of the original decompilation carries no added feature."""
from pathlib import Path
import re

import pytest

from export_original import ROOT, export, strip_features, used_units


def test_strip_features_keeps_the_original_branch():
    source = """uses A
{$IFDEF PLUS}
  , PLUSVIEW
{$ENDIF}
  ;

{$IFDEF PLUS}
var Peer: Integer;

{$ENDIF}
{$IFDEF ENGLISH}
{$IFDEF PLUS}
  Pick;
{$ENDIF}
{$ELSE}
  Size := {$IFDEF WIN32}400{$ELSE}383{$ENDIF};
{$ENDIF}
{$IFNDEF WIN32}
  Call(1{$IFDEF PLUS}, 2{$ENDIF});
{$ENDIF}
"""
    assert strip_features(source) == """uses A;

{$IFNDEF ENGLISH}
  Size := 383;
{$ENDIF}
  Call(1);
"""


@pytest.mark.parametrize("source", ["{$ENDIF}", "{$IFDEF PLUS}"])
def test_strip_features_rejects_unbalanced_conditionals(source):
    with pytest.raises(ValueError):
        strip_features(source)


def test_used_units_follows_both_editions_and_ignores_comments():
    sources = {"HOLIDAY": "{$IFDEF ENGLISH} uses A; {$ELSE} uses B; {$ENDIF}", "A": "{ uses D; } uses C;",
               "B": "", "C": "", "D": ""}
    assert used_units(sources) == {"HOLIDAY", "A", "B", "C"}


def test_export_is_clean(tmp_path):
    tree = tmp_path / "tree"
    export(tree)
    conditionals = set()
    for path in (tree / "src").rglob("*"):
        if path.suffix in {".PAS", ".DPR", ".INC"}:
            conditionals |= set(re.findall(r"\{\$IFN?DEF (\w+)\}", path.read_text("latin-1")))
    assert conditionals == {"EXPANDED", "ENGLISH", "ERWEITERT"}
    units = {path.stem for path in (tree / "src/main").glob("*.PAS")}
    assert {"SCHIRM", "MAP", "GFX"} <= units
    assert not units & {"PLUSVIEW", "PLUSKEYS", "PLUSTEXT", "SPANDATA", "LANGAME", "LANCHAT", "FRAMES", "ACHIEVE", "ACHSTORE"}
    assert not (tree / "src/data/plus-icon.json").exists()
    with pytest.raises(SystemExit, match="not empty"):
        export(tree)


def test_expected_hashes_are_those_of_the_retail_builds():
    status = (ROOT / "status.json").read_text()
    for line in Path(ROOT / "tools/original/SHA256SUMS").read_text().splitlines():
        assert f'"reference_sha256": "{line.split()[0]}"' in status
