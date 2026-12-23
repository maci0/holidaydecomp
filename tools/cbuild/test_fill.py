"""c_build.py's filler helpers on small hand-written units."""

import shutil
import sys
import uuid
from pathlib import Path

import pytest

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path.insert(0, str(ROOT / "tools"))
from c_build import (  # noqa: E402
    code_literals,
    data_reads,
    fill_unit,
    literal_macros,
    own_imports,
    shorten_long_names,
    table_literal,
    used_units,
)
from cbuild.omf import detached_tables  # noqa: E402
from cbuild.pascal import lex, string_value  # noqa: E402

UNIT = """unit Demo;
interface
{$IFDEF ENGLISH}
uses Graphics, WinTypes;
{$ELSE}
uses WinTypes, Graphics;
{$ENDIF}
implementation
uses SysUtils;

function WaveMixActivate(Session, Active: Word): Word; far; external 'WAVEMIX' index 4;
function Helper(A: Word): Word; forward;

{ ADDRESS: MAIN 0x00010004 }
procedure Show(var Window);
begin
  Caption(' ' + 'credits.bmp' + 'x');
end;

{ ADDRESS: MAIN 0x00010020 }
procedure Tick;
begin
  Beep;
end;

end.
"""


@pytest.fixture
def unit_dir():
    work = ROOT / ".scratch" / f"test-fill-{uuid.uuid4().hex}"
    work.mkdir(parents=True)
    yield work
    shutil.rmtree(work)


def test_used_units_follow_the_german_branch_in_order(unit_dir):
    path = unit_dir / "DEMO.PAS"
    path.write_text(UNIT, encoding="latin-1")
    assert used_units(path) == ["wintypes", "graphics", "sysutils"]


def test_own_imports_key_each_external_by_its_symbol(unit_dir):
    path = unit_dir / "DEMO.PAS"
    path.write_text(UNIT, encoding="latin-1")
    symbols = {"WAVEMIXACTIVATE": (1, 1, 4), "HELPER": (0, 2, 0x10)}
    assert own_imports(path, symbols) == {(1, 1, 4): "WaveMixActivate"}


def test_code_literals_match_the_gap_with_and_without_one_character_strings():
    # ' ' (2 bytes) + 'credits.bmp' (12) + 'x' (2)
    assert code_literals(UNIT, 0x10004, 16) == ["' '", "'credits.bmp'", "'x'"]
    assert code_literals(UNIT, 0x10004, 12) == ["'credits.bmp'"]
    assert code_literals(UNIT, 0x10004, 5) is None
    assert code_literals(UNIT, 0x10004, None) == ["' '", "'credits.bmp'", "'x'"]


def test_literal_macros_follow_macros_that_expand_to_a_code_literal():
    c = "#define CODE_LITERAL(O) (O)\n#define SPACE CODE_LITERAL(0x2206)\n#define TEXT(V) (V, SPACE)\n"
    pattern = literal_macros(c)
    assert pattern.search("x = TEXT(1);")
    assert not pattern.search("x = TEXTURE(1);")


def test_fill_unit_writes_pascal_and_assembler_fillers_of_the_given_size():
    out = fill_unit(UNIT, {0x10004: 30, 0x10020: 9}, {0x10020: [("call Beep", 5)]},
                    {0x10004: ["'credits.bmp'"]}, {0x10004: [("if Pointer(DEMO.TF) = nil then;", 10)]})
    show = out[out.index("procedure Show"):out.index("procedure Tick")]
    assert "{$IFNDEF ENGLISH}procedure KeepLiteral(const S: string); begin end;{$ENDIF}" in out
    assert "    KeepLiteral('credits.bmp');" in show
    assert "  if Pointer(DEMO.TF) = nil then;" in show
    assert show.count("90h") == 30 - 7 - 10  # frame, live test
    tick = out[out.index("procedure Tick"):]
    assert "{$IFNDEF ENGLISH} assembler;" in tick and "  call Beep" in tick
    assert tick.count("90h") == 9 - 1 - 5  # bare `ret`, the call
    assert "{$ELSE}" in tick and "  Beep;" in tick


def test_shorten_long_names_renames_plain_routines_everywhere_and_keeps_methods(unit_dir):
    long_name = "AllocateSabotageAndBuildingEventBuffers"
    (unit_dir / "A.PAS").write_text(f"procedure {long_name};\nprocedure TForm1.{long_name}X;\n", encoding="latin-1")
    (unit_dir / "B.PAS").write_text(f"  A.{long_name};\n", encoding="latin-1")
    shorten_long_names(unit_dir)
    a = (unit_dir / "A.PAS").read_text(encoding="latin-1")
    b = (unit_dir / "B.PAS").read_text(encoding="latin-1")
    alias = a.split()[1].rstrip(";")
    assert len(alias) <= 32 and alias != long_name
    assert f"A.{alias};" in b
    assert f"TForm1.{long_name}X" in a


def test_a_typed_constant_only_filled_routines_read_gets_a_read_in_one_filler(unit_dir):
    (unit_dir / "DEMO.INC").write_text(
        "const\n  Raw: array[0..1] of Byte = (1, 2);\n  Shared: Byte = 3;\nvar\n  MonthDays: array[0..1] of Byte absolute Raw;\n",
        encoding="latin-1")
    text = UNIT.replace("  Beep;", "  Beep; Count := MonthDays[Shared];").replace("Caption(", "Use(Shared); { MonthDays } Caption(")
    (unit_dir / "DEMO.PAS").write_text(text, encoding="latin-1")
    assert data_reads(unit_dir, {0x10020}) == {0x10020: [("mov al, byte ptr Raw", 3)]}
    assert data_reads(unit_dir, set()) == {}


def test_a_jump_table_is_detached_only_when_something_precedes_it():
    code = bytes(10)  # the routine before: six bytes and a table of two entries
    user = b"\x2e\xff\xa7\x06\x00\xc3"
    routines = [("BEFORE", (code, {6, 8}, 0)), ("USER", (user, {3}, 10))]
    assert detached_tables([0x10000, 0x1000A], routines) == {}
    assert detached_tables([0x10000, 0x10020], routines) == {0: 6}
    assert detached_tables([0x10000, 0x10020], [routines[0], ("USER", (b"\xc3", set(), 10))]) == {}


def test_a_table_literal_takes_the_tables_bytes():
    spelled = table_literal(200)
    assert "".join(string_value(t.text) for t in lex(spelled) if t.kind == "string") == "T" * 199
    assert max(map(len, spelled.splitlines())) < 126
    with pytest.raises(SystemExit):
        table_literal(258)


def test_a_functions_pascal_filler_leaves_room_for_its_result():
    text = "implementation\n{ ADDRESS: MAIN 0x00010004 }\nfunction Busy(A: Word): Boolean;\nbegin\n  Busy := A = 1;\nend;\nend.\n"
    out = fill_unit(text, {0x10004: 40}, {}, {0x10004: ["'TTT'"]}, {})
    assert out.count("90h") == 40 - 7 - 4
    with pytest.raises(SystemExit):
        fill_unit(text.replace("Boolean", "Real"), {0x10004: 40}, {}, {0x10004: ["'TTT'"]}, {})


def test_a_filler_follows_a_header_that_ends_a_conditional():
    text = ("implementation\n{$IFDEF LAN}\nprocedure Load(A: Word; B: Byte);\n{$ELSE}\n{ ADDRESS: MAIN 0x00010004 }\n"
            "procedure Load(A: Word);\n{$ENDIF}\nbegin\n  Use(A);\nend;\nend.\n")
    out = fill_unit(text, {0x10004: 40}, {}, {}, {})
    assert "procedure Load(A: Word);\n{$ENDIF}\n{$IFNDEF ENGLISH} assembler;" in out
    assert out.count("{$IF") == out.count("{$ENDIF}")
