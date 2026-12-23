"""pascal.py, sema.py and translate.py on small hand-written units."""

import uuid
from pathlib import Path

import pytest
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
function Twice(Value: Integer): Integer;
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
def prog() -> Program:
    tmp = ROOT / ".scratch" / f"test_translate-{uuid.uuid4().hex}"
    tmp.mkdir(parents=True)
    return program(tmp)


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
