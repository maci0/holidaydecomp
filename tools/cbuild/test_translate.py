"""pascal.py, sema.py and translate.py on small hand-written units."""

import shutil
import uuid
from collections.abc import Iterator
from pathlib import Path

import pytest
from convert import choice_vectors
from pascal import ParseError, Routine, lex, parse, routines
from sema import Program
from translate import Output, Translator, Unsupported

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())

UNIT = """unit Demo;
interface
type
  TCell = packed record Kind: Byte; Height: Word; end;
  TPair = record Flag: Byte; Value: Word; end;
  PCells = ^TCells;
  TCells = array[1..4] of TCell;
  TShape = packed record
    Tag: Byte;
    case Boolean of
      False: (Width: Word);
      True: (Low, High: Byte);
  end;
var
  Cells: PCells;
  Total: LongInt;
  Shape: TShape;
  Chosen: set of Byte;
  Shift: Integer;
  Grid: array[0..3, 0..4] of Word;
function Twice(Value: Integer): Integer;
function Funds(Owner: Byte): LongInt;
implementation
{$F+}
{ ADDRESS: MAIN 0x00010000 }
function Twice(Value: Integer): Integer;
begin
  Twice := Value * 2;
end;
{$F-}
{ ADDRESS: MAIN 0x00010010 }
procedure ClearKinds;
var I: Byte;
begin
  for I := 1 to 4 do
    Cells^[I].Kind := 0;
end;
{ ADDRESS: MAIN 0x00010030 }
procedure Scale(Factor: LongInt);
begin
  Total := Total * Factor;
  {$IFDEF ENGLISH} Total := 0; {$ENDIF}
end;
{ ADDRESS: MAIN 0x00010050 }
procedure Pick(Flag: Boolean);
begin
  if Flag then Total := 1 else Total := 2;
end;
{ ADDRESS: MAIN 0x00010070 }
procedure Classify(Kind: Byte);
begin
  case Kind of
    1: Total := 1;
    2, 3: Total := 2;
    4..5: Total := 3;
  else
    Total := 0;
  end;
end;
{ ADDRESS: MAIN 0x00010090 }
procedure SetHigh;
begin
  Shape.High := Shape.Tag;
end;
{ ADDRESS: MAIN 0x000100b0 }
procedure Mark(Kind: Byte);
begin
  if Kind in Chosen then Total := 1;
  if not (Kind in Chosen) then Total := Kind shr 2;
  Shape.Width := Abs(Shift) shr 1;
end;
{ ADDRESS: MAIN 0x000100d0 }
procedure Nested(Kind: Byte);
begin
  case Kind of
    1: if Total = 0 then Total := 1;
    2: Total := 2;
  end;
end;
{ ADDRESS: MAIN 0x000100f0 }
procedure ReadGrid(Row, Column: Integer);
begin
  Total := Grid[Row, Column];
end;
{ ADDRESS: MAIN 0x00010ef0 }
function Funds(Owner: Byte): LongInt;
begin
  Funds := Total;
end;
{ ADDRESS: MAIN 0x00010f00 }
procedure CompareCall(Price: LongInt);
begin
  if Price > Funds(1) then Total := 1;
  if Price < Funds(1) then Total := 2;
end;
end.
"""


def program(tmp: Path) -> Program:
    (tmp / "DEMO.PAS").write_text(UNIT, encoding="latin-1")
    return Program(tmp)


def translate(prog: Program, name: str, choices: tuple[int, ...] = ()) -> tuple[str, Output, Translator]:
    r = next(r for r in routines(prog.units["demo"]) if r.header.name == name)
    out = Output()
    tr = Translator(prog, "demo", r, out, lambda s: True, choices)
    return tr.translate(), out, tr


@pytest.fixture
def folder() -> Iterator[Path]:
    path = ROOT / ".scratch" / f"test_translate-{uuid.uuid4().hex}"
    path.mkdir(parents=True)
    yield path
    shutil.rmtree(path)


@pytest.fixture
def prog(folder: Path) -> Program:
    return program(folder)


def test_lexer_drops_inactive_conditional_arms_and_keeps_addresses() -> None:
    tokens = lex("{$IFDEF X} a {$ELSE} b {$ENDIF} { ADDRESS: MAIN 0x00000010 }\nprocedure")
    assert [t.text for t in tokens[:-1]] == ["b", "procedure"]
    assert tokens[1].address == 0x10
    assert [t.text for t in lex("{$IFDEF X} a {$ELSE} b {$ENDIF}", frozenset({"X"}))[:-1]] == ["a"]


def test_parse_reports_the_offset_of_a_syntax_error() -> None:
    with pytest.raises(ParseError, match="offset"):
        parse("unit X; interface implementation begin if then end.")


def test_routines_carry_address_and_far_switch(prog: Program) -> None:
    by_name = {r.header.name: r for r in routines(prog.units["demo"])}
    assert by_name["Twice"].address == 0x10000 and by_name["Twice"].header.far_switch
    assert not by_name["ClearKinds"].header.far_switch
    assert isinstance(by_name["Scale"], Routine)


def test_packed_record_has_no_alignment_and_plain_record_aligns_words(prog: Program) -> None:
    cell = prog.scopes["demo"]["tcell"].type
    pair = prog.scopes["demo"]["tpair"].type
    assert (cell.fields["height"][0], cell.size) == (1, 3)
    assert (pair.fields["value"][0], pair.size) == (2, 4)


def test_function_result_goes_through_a_result_local(prog: Program) -> None:
    text, _, _ = translate(prog, "Twice")
    assert text == "int Twice(int Value)\n{ int Result;\n  Result = Value * 2;\n  return Result; }"


def test_for_loop_uses_delphis_shape_and_low_bound_index(prog: Program) -> None:
    text, out, _ = translate(prog, "ClearKinds")
    assert "I = 1; goto body1;" in text and "next1: I++;" in text and "if (I != 4) goto next1;" in text
    assert "Cells[(I) - 1].kind = 0;" in text.replace("[I - 1]", "[(I) - 1]")
    assert out.structs["TCell"] == "struct TCell { uint8_t kind; uint16_t height; };"
    assert out.externs["Cells"] == "extern struct TCell *NEAR Cells;"


def test_longint_multiply_is_a_plain_c_product(prog: Program) -> None:
    text, _, _ = translate(prog, "Scale")
    assert "Total * Factor" in text
    assert "Total = 0" not in text  # the ENGLISH arm is not compiled


def test_a_long_compared_with_a_call_can_evaluate_the_call_first(prog: Program) -> None:
    plain, _, tr = translate(prog, "CompareCall")
    assert "Price > " in plain and [kind for _, kind in tr.points].count("long") == 2
    first, out, _ = translate(prog, "CompareCall", tuple(int(kind == "long") for _, kind in tr.points))
    assert "LONG_GREATER(Funds(1), Price) != 0" in first and "LONG_LESS(Funds(1), Price) != 0" in first
    assert out.externs["LONG_GREATER"] == "extern uint8_t LONG_GREATER(int32_t Right, int32_t Left);"


def test_if_has_a_goto_spelling_as_a_decision_point(prog: Program) -> None:
    plain, _, tr = translate(prog, "Pick")
    assert tr.points == [(2, "if")]
    assert "if (Flag) Total = 1; else Total = 2;" in plain
    spelled, _, _ = translate(prog, "Pick", (1,))
    assert "if (!(Flag)) goto f1; Total = 1; goto e1; f1: Total = 2; e1: ;" in spelled.replace("\n  ", " ")


def test_unsupported_construct_names_itself(prog: Program) -> None:
    r = parse("unit Y; interface implementation procedure P; label 1; begin goto 1; end; end.")
    tr = Translator(prog, "demo", routines(r)[0], Output(), lambda s: True)
    with pytest.raises(Unsupported, match="statement goto|label"):
        tr.translate()


def test_case_spellings(prog: Program) -> None:
    switch, _, tr = translate(prog, "Classify")
    assert tr.points == [(3, "case")]
    assert "switch (Kind) { case 1: Total = 1; break; case 2: case 3: Total = 2; break; case 4: case 5:" in switch
    assert "default: { Total = 0; } break;" in switch
    chain, _, _ = translate(prog, "Classify", (1,))
    assert "if (Kind == 1) Total = 1; else if (Kind == 2 || Kind == 3) Total = 2; else if ((Kind >= 4 && Kind <= 5))" in chain
    pinned, _, _ = translate(prog, "Classify", (2,))
    assert "_AL = Kind;\n  if (_AL == 1)" in pinned


def test_variant_record_is_a_union_of_offset_views(prog: Program) -> None:
    text, out, _ = translate(prog, "SetHigh")
    assert "Shape.v.high.high = Shape.v.tag.tag;" in text
    assert out.structs["TShape"] == ("struct TShape { union { struct { uint8_t tag; } tag; struct { uint8_t Pad[1]; "
                                     "uint16_t width; } width; struct { uint8_t Pad[1]; uint8_t low; } low; "
                                     "struct { uint8_t Pad[2]; uint8_t high; } high; uint8_t Size[3]; } v; };")


def test_set_membership_abs_and_logical_shift(prog: Program) -> None:
    text, _, _ = translate(prog, "Mark")
    member = "(_AL = Kind, _AH = 1, _DX = 32, SysSetMask(), _BX = _DX, Chosen[_BX] & _AL)"
    assert f"if ({member} != 0) Total = 1;" in text
    assert f"if ({member} == 0) Total = (int)((uint16_t)Kind >> 2);" in text
    assert "(int)((uint16_t)(__abs__(Shift)) >> 1)" in text


def test_if_arm_of_a_case_chain_keeps_the_next_arm(prog: Program) -> None:
    chain, _, _ = translate(prog, "Nested", (1,))
    assert "if (Kind == 1) { if (Total == 0) Total = 1; } else if (Kind == 2) Total = 2;" in chain


TEXTS = """unit Demo;
interface
type TName = string[20];
var Title: TName; Names: array[1..4] of string; Data: file; Count: Word;
implementation
{ ADDRESS: MAIN 0x00010000 }
procedure SetTitle(const Text: string);
begin
  Title := Text;
  Names[2] := Title + '!';
end;
{ ADDRESS: MAIN 0x00010010 }
function Echo(Text: string): string;
begin
  Echo := Text;
end;
{ ADDRESS: MAIN 0x00010030 }
procedure Load(var Total: LongInt; P: Pointer);
begin
  BlockRead(Data, Count, 2);
  BlockRead(Data, Total, 4);
end;
{ ADDRESS: MAIN 0x00010040 }
procedure Use;
var N: LongInt;
begin
  Load(N, nil);
  Title := Echo(Title);
end;
end.
"""


@pytest.fixture
def texts(folder: Path) -> Program:
    (folder / "DEMO.PAS").write_text(TEXTS, encoding="latin-1")
    return Program(folder)


def test_string_assignment_and_concatenation_use_the_runtime_calls(texts: Program) -> None:
    text, out, _ = translate(texts, "SetTitle")
    assert "PStrStore(Text, Title, 20);" in text
    assert "PStrLoad(Temp1, Title); PStrCat(Temp1, CODE_LITERAL(0x0)); PStrStore(Temp1, Names[2 - 1], 255);" in text
    assert out.externs["PStrCat"].startswith("/* STRING RESULT */")


def test_string_function_writes_its_hidden_result_and_copies_a_value_parameter(texts: Program) -> None:
    text, _, _ = translate(texts, "Echo")
    assert text.startswith("/* STRING RESULT */\nvoid NEAR Echo(uint8_t *Result, uint8_t *TextArg)")
    assert "StrParam(Text, TextArg);" in text and "PStrStore(Text, Result, 255);" in text


def test_blockread_takes_addresses_and_a_nil_result(texts: Program) -> None:
    text, _, _ = translate(texts, "Load")
    assert "BlockRead(Data, &Count, 2, 0);" in text and "BlockRead(Data, Total, 4, 0);" in text


def test_reference_parameters_are_named_by_position(texts: Program) -> None:
    text, out, _ = translate(texts, "Use")
    assert "Load(&N, 0);" in text and "Echo(Temp1, Title); PStrStore(Temp1, Title, 20);" in text
    assert out.externs["Load"].startswith("/* REF ARGS 1 */ ")
    assert out.externs["Echo"].startswith("/* STRING RESULT */ /* REF ARGS 1 */ ")


def test_a_word_cell_can_form_its_columns_offset_first(prog: Program) -> None:
    plain, _, tr = translate(prog, "ReadGrid")
    assert "Grid[Row][Column]" in plain and (3, "index") in tr.points
    scaled, _, _ = translate(prog, "ReadGrid", tuple(2 * (kind == "index") for _, kind in tr.points))
    assert "(_DX = Column * 2, *(uint16_t NEAR *)&((uint8_t NEAR *)Grid)[Row * sizeof(Grid[0]) + _DX])" in scaled


def test_choice_vectors_cover_the_largest_option_count_of_a_kind() -> None:
    alike, others = choice_vectors([(2, "index"), (3, "index")])
    assert alike == [(0, 0), (1, 1), (2, 2)]
    assert (0, 2) in others and not set(alike) & set(others)
