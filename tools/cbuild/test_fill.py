"""c_build.py's filler helpers on small hand-written units."""

import shutil
import sys
import uuid
from pathlib import Path

import pytest

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path.insert(0, str(ROOT / "tools"))
from c_build import (  # noqa: E402
    plain_types,
    BLOCK_END,
    PROPERTY_SETTERS,
    check_literals,
    code_literals,
    data_reads,
    fill_unit,
    literal_macros,
    own_imports,
    shorten_long_names,
    table_literal,
    type_of_vmt,
    used_units,
    with_table,
)
from cbuild.omf import detached_tables, table_places  # noqa: E402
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
    assert code_literals(UNIT.replace("'x'", "''"), 0x10004, 14) == ["' '", "'credits.bmp'"]  # `= ''` has none
    assert code_literals(UNIT, 0x10004, None) == ["' '", "'credits.bmp'", "'x'"]


def test_a_routine_ends_at_its_own_endif():
    body = "#ifdef A\n#define B 1\n#endif\nvoid F(void)\n{\n    X(B);\n}\n#pragma option -O\n#endif\n#define Y 1\n"
    assert BLOCK_END.split(body)[0].endswith("    X(B);\n") and "#define B" in BLOCK_END.split(body)[0]


def test_code_literals_place_a_named_constant_where_it_is_used():
    text = """unit Demo;
interface
implementation
{ ADDRESS: MAIN 0x00010004 }
procedure Check;
const
  Missing = 'gone';
  Unused = 'never';
begin
  if not FileExists('a.dat') then Show(Missing);
  Show(Missing);
end;
end.
"""
    assert code_literals(text, 0x10004, 11) == ["'a.dat'", "'gone'"]


def test_the_original_must_hold_the_literals_in_the_same_order():
    segment = b"\x90\x05a.dat" + bytes(16) + b"\x04gone"
    check_literals(segment, 0x10000 + len(segment), ["'a.dat'", table_literal(16), "'gone'"], [table_literal(16)])
    with pytest.raises(SystemExit, match="another literal than 'a.dat'"):
        check_literals(segment, 0x10000 + len(segment), ["'gone'", table_literal(16), "'a.dat'"], [table_literal(16)])


def test_literal_macros_follow_macros_that_expand_to_a_code_literal():
    c = "#define CODE_LITERAL(O) (O)\n#define SPACE CODE_LITERAL(0x2206)\n#define TEXT(V) (V, SPACE)\n"
    pattern = literal_macros(c)
    assert pattern.search("x = TEXT(1);")
    assert not pattern.search("x = TEXTURE(1);")


def test_fill_unit_writes_pascal_and_assembler_fillers_of_the_given_size():
    out = fill_unit(UNIT, {0x10004: 30, 0x10020: 9},
                    {0x10004: [("call Beep", 5), ("if Pointer(DEMO.TF) = nil then;", 10)], 0x10020: [("call Beep", 5)]},
                    {0x10004: ["'credits.bmp'"]})
    show = out[out.index("procedure Show"):out.index("procedure Tick")]
    assert "{$IFNDEF ENGLISH}procedure KeepLiteral(const S: string); begin end;{$ENDIF}" in out
    assert "    KeepLiteral('credits.bmp');" in show
    assert "  asm\n  call Beep\n  end;\n  if Pointer(DEMO.TF) = nil then;\n  asm\n  db " in show  # the C's order
    assert show.count("90h") == 30 - 7 - 5 - 10  # frame, call, type test
    tick = out[out.index("procedure Tick"):]
    assert "{$IFNDEF ENGLISH} assembler;" in tick and "  call Beep" in tick
    assert tick.count("90h") == 9 - 1 - 5  # bare `ret`, the call
    assert "{$ELSE}" in tick and "  Beep;" in tick


def test_fill_unit_assigns_a_property_whose_setter_basm_cannot_name():
    out = fill_unit(UNIT, {0x10004: 30}, {0x10004: [PROPERTY_SETTERS["TSCREEN@SETCURSOR"]]}, {})
    show = out[out.index("procedure Show"):out.index("procedure Tick")]
    assert "  Screen.Cursor := 0;\n  asm\n  db " in show
    assert show.count("90h") == 30 - 7 - 13  # frame, assignment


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


def test_a_typed_constant_only_another_units_filled_routines_read_gets_its_read_there(unit_dir):
    (unit_dir / "DEMO.INC").unlink(missing_ok=True)
    (unit_dir / "TABLES.INC").write_text("const\n  Raw: array[0..1] of Byte = (1, 2);\n", encoding="latin-1")
    (unit_dir / "DEMO.PAS").write_text(UNIT.replace("  Beep;", "  Beep; Count := TABLES.Raw[0];"), encoding="latin-1")
    assert data_reads(unit_dir, {0x10020}) == {0x10020: [("mov al, byte ptr Raw", 3)]}



def test_a_jump_table_is_detached_only_when_something_precedes_it():
    code = bytes(10)  # the routine before: six bytes and a table of two entries
    user = b"\x2e\xff\xa7\x06\x00\xc3"
    routines = [("BEFORE", (code, {6, 8}, 0)), ("USER", (user, {3}, 10))]
    assert detached_tables([0x10000, 0x1000A], routines) == {}
    assert detached_tables([0x10000, 0x10020], routines) == {0: 6}
    assert detached_tables([0x10000, 0x10020], [routines[0], ("USER", (b"\xc3", set(), 10))]) == {}


def test_a_table_before_the_first_routine_is_detached():
    routines = [("", (bytes(4), {0, 2}, 0)), ("USER", (b"\x2e\xff\xa7\x00\x00\xc3", {3}, 4))]
    assert detached_tables([0x10000 + 0x20 - 5, 0x10020], routines) == {0: 0}


def test_the_original_names_the_place_of_a_jump_table_among_the_literals():
    user = b"\x2e\xff\xa7\x06\x00\xc3", {3}, 10
    original = bytes(0x20) + b"\x2e\xff\xa7\x18\x00\xc3"
    assert table_places(original, 0x10020, user, 10) == [(6, 10, 0x18)]
    two = b"\x2e\xff\xa7\x06\x00\x2e\xff\xa7\x08\x00", {3, 8}, 10
    assert table_places(bytes(0x20) + b"\x2e\xff\xa7\x18\x00\x2e\xff\xa7\x1a\x00", 0x10020, two, 10) == [(6, 10, 0x18)]
    apart = table_places(bytes(0x20) + b"\x2e\xff\xa7\x10\x00\x2e\xff\xa7\x1a\x00", 0x10020, two, 10)
    assert apart == [(6, 8, 0x10), (8, 10, 0x1A)]  # a literal lies between them
    with pytest.raises(SystemExit, match="after the routine's entry"):
        table_places(original, 0x10020, (user[0], user[1], 6), 6)


def test_a_table_literal_goes_where_the_table_is():
    table = table_literal(16)
    assert with_table(["'Schluss.txt'", "' '"], table, 18) == ["'Schluss.txt'", table, "' '"]
    assert with_table(["'a.b'"], table, 16) == ["'a.b'", table]
    assert with_table([], table, 16) == [table]
    second = table_literal(200, 1)  # spelled in pieces
    assert with_table(with_table(["'a.b'", "'c'"], second, 202), table, 222) == [table, "'a.b'", second, "'c'"]
    with pytest.raises(SystemExit):
        with_table(["'a.b'"], table, 17)


def test_a_shortened_vmt_name_means_its_native_type():
    types = {"tnativeoptionsnewscategory0toggle": ("TNativeOptionsNewsCategory0Toggle", "object"), "tinfo": ("TInfo", "class"),
             "tnativestart": ("TNativeStart", "object"), "tnativestartform": ("TNativeStartForm", "object"),
             "tnativerowa": ("TNativeRowA", "object"), "tnativerowb": ("TNativeRowB", "object")}
    assert type_of_vmt("_TOptionsNewsCategory0_VMT", types) == types["tnativeoptionsnewscategory0toggle"]
    assert type_of_vmt("TINFO_VMT", types) == types["tinfo"] and type_of_vmt("TStart_VMT", types) == types["tnativestart"]
    ancestor = types | {"tstart": ("TStart", "object"), "toptionsnewscategory0toggle": ("TOptionsNewsCategory0Toggle", "object")}
    assert type_of_vmt("TStart_VMT", ancestor) == types["tnativestart"]
    assert type_of_vmt("TOptionsNewsCategory0Toggle_VMT", ancestor) == types["tnativeoptionsnewscategory0toggle"]
    assert type_of_vmt("TRow_VMT", types) is None and type_of_vmt("TInfo", types) is None


@pytest.mark.parametrize("name", ["TNativeHighScoreCategory0Toggle", "TNativeCompassCollapseButton_VM"])
def test_a_vmt_name_borland_cuts_stops_the_build(name):
    types = {name.removesuffix("_VM").lower(): (name.removesuffix("_VM"), "object")}
    with pytest.raises(SystemExit, match="longer than 31"):
        type_of_vmt("_" + name, types)


def test_a_table_literal_takes_the_tables_bytes():
    spelled = table_literal(200)
    assert "".join(string_value(t.text) for t in lex(spelled) if t.kind == "string") == "T" * 199
    assert max(map(len, spelled.splitlines())) < 126
    with pytest.raises(SystemExit):
        table_literal(258)


def test_a_functions_pascal_filler_leaves_room_for_its_result():
    text = "implementation\n{ ADDRESS: MAIN 0x00010004 }\nfunction Busy(A: Word): Boolean;\nbegin\n  Busy := A = 1;\nend;\nend.\n"
    out = fill_unit(text, {0x10004: 40}, {}, {0x10004: ["'TTT'"]})
    assert out.count("90h") == 40 - 7 - 4
    with pytest.raises(SystemExit):
        fill_unit(text.replace("Boolean", "Real"), {0x10004: 40}, {}, {0x10004: ["'TTT'"]})


def test_a_filler_follows_a_header_that_ends_a_conditional():
    text = ("implementation\n{$IFDEF LAN}\nprocedure Load(A: Word; B: Byte);\n{$ELSE}\n{ ADDRESS: MAIN 0x00010004 }\n"
            "procedure Load(A: Word);\n{$ENDIF}\nbegin\n  Use(A);\nend;\nend.\n")
    out = fill_unit(text, {0x10004: 40}, {}, {})
    assert "procedure Load(A: Word);\n{$ENDIF}\n{$IFNDEF ENGLISH} assembler;" in out
    assert out.count("{$IF") == out.count("{$ENDIF}")


def test_a_typed_constant_with_a_name_too_long_for_basm_is_read_through_its_alias(unit_dir):
    long_name = "RestrictedKindsOfTheFirstTerrainBytes"
    include = f"const\n  {long_name}: array[0..1] of Byte = (1, 2);\n"
    (unit_dir / "DEMO.INC").write_text(include + f"var\n  Kinds: array[0..1] of Byte absolute {long_name};\n", encoding="latin-1")
    (unit_dir / "DEMO.PAS").write_text(UNIT.replace("  Beep;", "  Beep; Count := Kinds[0];"), encoding="latin-1")
    assert data_reads(unit_dir, {0x10020}) == {0x10020: [("mov al, byte ptr Kinds", 3)]}
    (unit_dir / "DEMO.INC").write_text(include, encoding="latin-1")
    (unit_dir / "DEMO.PAS").write_text(UNIT.replace("  Beep;", f"  Beep; Count := {long_name}[0];"), encoding="latin-1")
    with pytest.raises(SystemExit, match="too long for BASM"):
        data_reads(unit_dir, {0x10020})


def test_an_alias_of_a_16_bit_type_is_spelled_out():
    text = plain_types("typedef uint16_t HDC; /* x */\nHDC SourceDC;\nint HDCount;\n")
    assert text == " /* x */\nuint16_t SourceDC;\nint HDCount;\n"
    assert plain_types("int A;\n") == "int A;\n"
