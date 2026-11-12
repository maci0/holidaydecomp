unit ABRECHNE;
{ Reconstructed scaffold, holiday.exe code segment 1 (22644 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: abrechne.dat.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses SysUtils;

type
  TRow1 = packed record
    Pair: LongInt;
    Cells: array[0..9] of LongInt;
  end;
  TBoard1 = packed record
    Head: LongInt;
    Mid: array[0..9] of LongInt;
    Rows: array[0..2] of TRow1;
    Tail: array[3..9] of LongInt;
  end;
  PBoard1 = ^TBoard1;
function Proc1_05D9(A0: Byte): LongInt;
function Proc1_062C: LongInt;
function Proc1_0660(A0, A1: Byte): LongInt;
function Proc1_0B0B(A0: Byte): LongInt;
function Proc1_0C6E(A0: Byte): LongInt;
procedure Proc1_1B4B;
procedure Proc1_5307;
procedure Proc1_539F(var A0: File);
procedure Proc1_54C0(var A0: File);
procedure Proc1_55EE;
procedure Proc1_57DC;
procedure Proc1_582F;


implementation

uses DATEN, GFX, KOMPASS, HIGHSCOR, DARSTELL, SCHLUSS, GELD, SEG15, MENU, ANIM, BAUEN, MAP,
  UEBERMAP, DataVal;

{$F-}
{ ADDRESS: MAIN 0x00010002 }
function Proc1_0002(A0: Byte): Boolean;
type
  TState1 = packed record
    Pad: array[0..$7E]of Byte;
    Flags: array[0..255]of Byte;
  end;
  PState1 = ^TState1;
  TBalance1 = packed record
    Pad: array[0..$B]of Byte;
    Value: LongInt;
  end;
var
  State: PState1 absolute G6F24;
  Balance: TBalance1 absolute Pad64C2;
begin
  if State^.Flags[A0] <> 0 then
    Proc1_0002 := False
  else if A0 = 1 then
    Proc1_0002 := (Proc1_0C6E(A0) < -Balance.Value)
      and (Proc14_13F1($5E, PFar14L(@G6F04^)) < 0)
  else
    Proc1_0002 := Proc1_0C6E(A0) < -Balance.Value;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000100a2 }
function Proc1_00A2(A0: Byte): LongInt;
type
  PNode1 = ^TNode1;
  TNode1 = packed record
    K, B1, B2: Byte;
    X, Y: Integer;
    B7: Byte;
    Next: PNode1;
    Value0C: LongInt;
    Value10: Integer;
    Value12: LongInt;
  end;
var
  Head: PNode1 absolute W6F14;
  Cursor: PNode1 absolute G4C8E;
  Total: LongInt absolute G4C96;
begin
  Total := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if (K = $6D) and (G5514^[X, Y] = A0) then
        Total := Total + Value0C;
    Cursor := Cursor^.Next;
  end;
  Proc1_00A2 := Total;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010134 }
function Proc1_0134(A0: Byte): LongInt;
type
  PNode1 = ^TNode1;
  TNode1 = packed record
    K, B1, B2: Byte;
    X, Y: Integer;
    B7: Byte;
    Next: PNode1;
    Value0C: LongInt;
    Value10: Integer;
    Value12: LongInt;
  end;
var
  Head: PNode1 absolute W6F10;
  Cursor: PNode1 absolute G4C8A;
  Total: LongInt absolute G4C96;
begin
  Total := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if (G5514^[X, Y] = A0) and (Value12 > 320) then
        Total := LongInt(Value10) + Total;
    Cursor := Cursor^.Next;
  end;
  Proc1_0134 := Total;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000101d2 }
function Proc1_01D2: LongInt;
type
  PNode1 = ^TNode1;
  TNode1 = packed record
    Pad0: array[0..3] of Byte;
    Count4: Byte;
    Pad5: array[$5..$351] of Byte;
    Value352: Word;
    Pad354: array[$354..$35F] of Byte;
    Next: PNode1;
  end;
var
  Weighted, CountTotal: LongInt;
  Head: PNode1 absolute W6F0C;
  Cursor: PNode1 absolute G4C7E;
begin
  Weighted := 0;
  CountTotal := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
    begin
      Weighted := LongInt(Count4) * Value352 + Weighted;
      CountTotal := LongInt(Value352) + CountTotal;
    end;
    Cursor := Cursor^.Next;
  end;
  Proc1_01D2 := (Weighted + CountTotal div 2) div CountTotal;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010297 }
function Proc1_0297: Boolean;
type
  TState1 = packed record
    Pad: array[0..$7F]of Byte;
    Flags: array[0..7]of Byte;
  end;
  PState1 = ^TState1;
  PRecord1 = ^TRec1345;
var
  B: Boolean;
  State: PState1 absolute G6F24;
begin
  case ShortInt(DataVal.Pair006E[0]) of
    0: B := Proc6_03AC(@PCur6(G65D6)^) = 2056;
    1: B := Proc1_0C6E(1) >= 50000000;
    2: B := Proc14_1345(1, PRecord1(@G6F04^)^) >= 120000;
    3: B := (State^.Flags[0] = 0)
         and (State^.Flags[1] <> 0)
         and (State^.Flags[2] <> 0)
         and (State^.Flags[3] <> 0)
         and (State^.Flags[4] <> 0)
         and (State^.Flags[5] <> 0)
         and (State^.Flags[6] <> 0)
         and (State^.Flags[7] <> 0);
    4: B := Proc1_0134(1) >= 4000;
    5: B := Proc1_00A2(1) >= 4000;
    6: B := (Proc14_1345(1, PRecord1(@G6F04^)^) >= 12000)
         and (Proc1_01D2 > 70);
    7: B := (Integer(Proc6_03AC(@PCur6(G65D6)^)) >= 2001)
         or (Proc1_0C6E(1) >= 1000000);
  end;
  Proc1_0297 := B;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0001042b }
function Proc1_042B: Boolean;
type
  TState1 = packed record
    Pad: array[0..$7F]of Byte;
    Done: Byte;
  end;
  PState1 = ^TState1;
var
  B: Boolean;
  State: PState1 absolute G6F24;
begin
  case ShortInt(DataVal.Pair006E[0]) of
    0: begin
         B := Proc1_0002(1);
         if B then State^.Done := 1;
       end;
    1: B := Proc6_03AC(@PCur6(G65D6)^) = 2017;
    2: B := Proc6_03AC(@PCur6(G65D6)^) = 2017;
    3: B := Proc6_03AC(@PCur6(G65D6)^) = 2017;
    4: B := Proc6_03AC(@PCur6(G65D6)^) = 2027;
    5: B := Proc6_03AC(@PCur6(G65D6)^) = 2007;
    6: B := Proc6_03AC(@PCur6(G65D6)^) = 2017;
    7: begin
         B := Proc1_0002(1);
         if B then State^.Done := 1;
       end;
  end;
  Proc1_042B := B;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010512 }
procedure Proc1_0512;
begin
end;
{$F+}

{ ADDRESS: MAIN 0x000105d9 }
function Proc1_05D9(A0: Byte): LongInt;
type
  TStats1 = packed record
    Counts: array[1..60] of Byte;
    Amounts: array[0..255] of LongInt;
  end;
  PStats1 = ^TStats1;
  TMultiplier1 = packed record
    Pad: array[0..3] of Byte;
    Value: LongInt;
  end;
var
  Multiplier: TMultiplier1 absolute Pad64C2;
begin
  Proc1_05D9 := PStats1(G6F24)^.Amounts[A0] * PStats1(G6F24)^.Counts[A0]
    * Multiplier.Value;
end;

{ ADDRESS: MAIN 0x0001062c }
function Proc1_062C: LongInt;
begin
  if DataVal.Pair0070[2] <> 0 then
    Proc1_062C := Proc1_0B0B(1) div 120
  else
    Proc1_062C := 0;
end;

{ ADDRESS: MAIN 0x00010660 }
function Proc1_0660(A0, A1: Byte): LongInt;
type
  TFactor1 = packed record
    Value: LongInt;
    Pad: array[4..15] of Byte;
  end;
  TFactors1 = array[0..255] of TFactor1;
  PFactors1 = ^TFactors1;
var
  Rate: LongInt absolute Pad64C2;
begin
  Proc1_0660 := (PFactors1(G736E)^[A0].Value * ((127 - Integer(A1)) * Rate)) div 1000;
end;

{$F-}
{ ADDRESS: MAIN 0x000106b6 }
function Proc1_06B6(A0, A1: LongInt): Byte;
begin
  if A1 > 0 then
    Proc1_06B6 := Proc6_0F53(100, Proc6_0F19(0, (A0 * 50) div A1))
  else
    Proc1_06B6 := 0;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010709 }
function Proc1_0709(A0: Byte; A1: ShortInt): LongInt;
type
  TInterpolation1 = packed record
    Pad: array[0..$0BFB] of Byte;
    Lower, Upper: array[0..10] of LongInt;
  end;
var
  State: TInterpolation1 absolute MapShift22;
begin
  Proc1_0709 := (LongInt(A0) * (State.Upper[A1] - State.Lower[A1])) div 100
    + State.Lower[A1];
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010776 }
function Proc1_0776(N: LongInt; A0, A1: Byte): Byte;
var
  U, T: LongInt;
begin
  T := Proc1_0709(A0, A1);
  if N > 0 then
    U := (T * 50) div N
  else
    U := 100;
  if U >= 50 then
    Proc1_0776 := Proc6_0F53(100, Proc6_0F19(0, U))
  else
    Proc1_0776 := Proc6_0F53(100, Proc6_0F19(0, (U - 25) * 2));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010829 }
function Proc1_0829(A0: Byte): LongInt;
type
  TAccounting1 = packed record
    Pad: array[0..$0BEF] of Byte;
    Base: LongInt;
    Gap: array[0..3] of Byte;
    Rate: LongInt;
  end;
var
  State: TAccounting1 absolute MapShift22;
begin
  Proc1_0829 := (LongInt(A0) * State.Rate) div 100 + State.Base;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010863 }
function Proc1_0863(N: LongInt; B: Byte): Byte;
var
  U, T: LongInt;
begin
  if N = 0 then
    Proc1_0863 := 100
  else
  begin
    T := Proc1_0829(B);
    U := (T * 50) div N;
    if U >= 50 then
      Proc1_0863 := Proc6_0F53(100, Proc6_0F19(0, U))
    else
      Proc1_0863 := Proc6_0F53(100, Proc6_0F19(0, (U - 25) * 2));
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010907 }
function Proc1_0907(A0: LongInt; A1: ShortInt): Byte;
type
  TInterpolation1 = packed record
    Pad: array[0..$0BFB] of Byte;
    Lower, Upper: array[0..10] of LongInt;
  end;
var
  State: TInterpolation1 absolute MapShift22;
begin
  Proc1_0907 := Proc6_0F53(9, Proc6_0F19(0,
    ((A0 - State.Lower[A1]) * 10) div State.Upper[A1] - State.Lower[A1]));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0001097f }
function Proc1_097F(A0: LongInt): Byte;
type
  TAccounting1 = packed record
    Pad: array[0..$0BEF] of Byte;
    Base: LongInt;
    Gap: array[0..3] of Byte;
    Rate: LongInt;
  end;
var
  State: TAccounting1 absolute MapShift22;
begin
  Proc1_097F := Proc6_0F53(9, Proc6_0F19(0, ((A0 - State.Base) * 10) div State.Rate));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010a56 }
function Proc1_0A56(A0: Pointer): LongInt;
type
  TInput1 = packed record
    K, B1: Byte;
    Pad: array[2..6] of Byte;
    B7: Byte;
  end;
  PInput1 = ^TInput1;
  TFactor1 = packed record
    Value: LongInt;
    Pad: array[4..15] of Byte;
  end;
  TFactors1 = array[0..255] of TFactor1;
  PFactors1 = ^TFactors1;
  TDivisor1 = packed record
    Pad: array[0..7] of Byte;
    Value: Integer;
    Rest: array[10..19] of Byte;
  end;
  TDivisors1 = array[0..255] of TDivisor1;
  PDivisors1 = ^TDivisors1;
begin
  with PInput1(A0)^ do
    if PDivisors1(G7372)^[K].Value > 0 then
      Proc1_0A56 := (PFactors1(G736E)^[K].Value * B1) div PDivisors1(G7372)^[K].Value
    else
      Proc1_0A56 := (PFactors1(G736E)^[K].Value * B7) div 127;
end;
{$F+}

{ ADDRESS: MAIN 0x00010b0b }
function Proc1_0B0B(A0: Byte): LongInt;
type
  PNode1 = ^TNode1;
  TNode1 = packed record
    K, B1, B2: Byte;
    X, Y: Integer;
    B7: Byte;
    Next: PNode1;
  end;
  PNode2 = ^TNode2;
  TNode2 = packed record
    B0: Byte;
    X, Y: Integer;
    Pad5: array[0..1] of Byte;
    K7, B8: Byte;
    Next: PNode2;
  end;
  TFactor1 = packed record
    Value: LongInt;
    Pad: array[4..15] of Byte;
  end;
  TFactors1 = array[0..255] of TFactor1;
  PFactors1 = ^TFactors1;
var
  HeadA: PNode1 absolute W6F10;
  HeadB: PNode1 absolute W6F14;
  HeadC: PNode2 absolute W6F08;
  CursorA: PNode1 absolute G4C8A;
  CursorB: PNode1 absolute G4C8E;
  CursorC: PNode2 absolute Pad0DF4;
  Total: LongInt absolute G4C96;
begin
  Total := 0;
  CursorA := HeadA;
  while CursorA <> nil do
  begin
    with CursorA^ do
      if G5514^[X, Y] = A0 then
        Total := Proc1_0A56(CursorA) + Total;
    CursorA := CursorA^.Next;
  end;
  CursorB := HeadB;
  while CursorB <> nil do
  begin
    with CursorB^ do
      if G5514^[X, Y] = A0 then
        Total := Proc1_0A56(CursorB) + Total;
    CursorB := CursorB^.Next;
  end;
  CursorC := HeadC;
  while CursorC <> nil do
  begin
    with CursorC^ do
      if G5514^[X, Y] = A0 then
        Total := PFactors1(G736E)^[K7].Value + Total;
    CursorC := CursorC^.Next;
  end;
  Proc1_0B0B := Total;
end;

{ ADDRESS: MAIN 0x00010c6e }
function Proc1_0C6E(A0: Byte): LongInt;
{ shortcut: callback view bridges the verified SEG15 return ABI until its declaration is typed. }
type
  TBalance1 = packed record
    case Boolean of
      False: (Address: Pointer);
      True: (Read: function(A0: Byte): LongInt);
  end;
var
  Base, Delta: LongInt;
  Balance: TBalance1;
begin
  Balance.Address := @Proc15_057A;
  Base := Proc6_0EE7(Proc1_0B0B(A0));
  Delta := Proc15_0191(A0) - Balance.Read(A0);
  if Delta > 0 then
  begin
    if (MaxLongInt - Delta - Base) < 0 then
      Proc1_0C6E := MaxLongInt
    else
      Proc1_0C6E := Base + Delta;
  end
  else
    Proc1_0C6E := Base + Delta;
end;

{$F-}
{ ADDRESS: MAIN 0x00010d10 }
function Proc1_0D10(A0: LongInt; A1: ShortInt): LongInt;
type
  TValues1 = array[0..0] of LongInt;
  PValues1 = ^TValues1;
  TBounds1 = packed record
    Pad: array[0..$3B] of Byte;
    Lower, Upper, PercentLower, PercentUpper: PValues1;
  end;
var
  Bounds: TBounds1 absolute Pad0D94;
begin
  if (Bounds.PercentLower^[A1] = 0) and (Bounds.PercentUpper^[A1] = 100) then
    Proc1_0D10 := Proc6_0F19(0, Proc6_0F53(100, A0))
  else
    Proc1_0D10 := Proc6_0F19(0, Proc6_0F53(100,
      ((A0 - Bounds.PercentLower^[A1]) * 100)
      div (Bounds.PercentUpper^[A1] - Bounds.PercentLower^[A1])));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010de9 }
function Proc1_0DE9(A0, A1: LongInt; A2: ShortInt): LongInt;
type
  TValues1 = array[0..0] of LongInt;
  PValues1 = ^TValues1;
  TBounds1 = packed record
    Pad: array[0..$3B] of Byte;
    Lower, Upper, PercentLower, PercentUpper: PValues1;
  end;
var
  Bounds: TBounds1 absolute Pad0D94;
begin
  Proc1_0DE9 := Proc6_0F19(0, Proc6_0F53(100,
    (((Bounds.Upper^[A2] - Bounds.Lower^[A2]) * A0)
      + ((Bounds.Lower^[A2] * A0 * A1) div 50)) div Bounds.Upper^[A2]));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010ea1 }
function Proc1_0EA1(A0, A1: LongInt; A2: ShortInt): LongInt;
type
  TValues1 = array[0..0] of LongInt;
  PValues1 = ^TValues1;
  TBounds1 = packed record
    Pad: array[0..$3B] of Byte;
    Lower, Upper, PercentLower, PercentUpper: PValues1;
  end;
var
  Bounds: TBounds1 absolute Pad0D94;
begin
  Proc1_0EA1 := Proc6_0F19(0, Proc6_0F53(100,
    A0 + (((A1 - A0) * Bounds.Lower^[A2] + (Bounds.Upper^[A2] div 2))
      div Bounds.Upper^[A2])));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010f37 }
procedure Proc1_0F37(A0:Pointer);
type
  TStructure1=packed record
    Kind:Byte;
    Pad1:array[1..$13]of Byte;
    Group:Byte;
    Pad15:array[$15..$19]of Byte;
    Units:Byte;
  end;
  PStructure1=^TStructure1;
  PLink1=^TLink1;
  TLink1=packed record
    Data:PStructure1;
    Next:PLink1;
  end;
  TState1=packed record
    Pad0:array[0..2]of Byte;
    Percent3,Percent4:Byte;
    Percents5:array[0..9]of Byte;
    PercentF:Byte;
    Percents10:array[0..9]of Byte;
    Pad1A:array[$1A..$21]of Byte;
    Amount22:LongInt;
    Amounts26:array[0..9]of LongInt;
    Rows:array[0..2]of TRow1;
    D2,D6,DA,DE,E2,E6,EA:LongInt;
    PadEE:array[$EE..$351]of Byte;
    Count352,First354,Second356:Word;
    Pad358:array[$358..$35B]of Byte;
    List:PLink1;
  end;
  PState1=^TState1;
  TKind1=packed record
    Pad0:array[0..5]of Byte;
    Weight:Integer;
    Pad8:array[0..1]of Byte;
    Category:Word;
    PadC:array[$C..$13]of Byte;
  end;
  TKinds1=array[0..0]of TKind1;
  PKinds1=^TKinds1;
  TCategories1=packed record
    Pad0:array[0..$76]of Byte;
    Values:array[0..0]of Byte;
  end;
var
  Temp:LongInt;
  LocalRows:array[0..2]of TRow1;
  J:ShortInt;
  Numerator,Denominator:TRow1;
  I:Integer;
  Cursor:PLink1 absolute G4C86;
  Categories:TCategories1 absolute DataVal.PadData1200_00CA;
begin
  if A0<>nil then
    with PState1(A0)^ do
    begin
      if Count352>0 then
      begin
        Temp:=LongInt(First354)-LongInt(Second356);
        Temp:=50+(Temp*50) div Count352;
        Percent3:=Proc6_0F19(Proc6_0F53(Temp,100),0);
      end
      else Percent3:=50;
      Numerator.Pair:=0;
      Denominator.Pair:=0;
      for I:=0 to 9 do
      begin
        Numerator.Cells[I]:=0;
        Denominator.Cells[I]:=0;
      end;
      Cursor:=List;
      while Cursor<>nil do
      begin
        with Cursor^.Data^ do
          case Categories.Values[PKinds1(G7372)^[Kind].Category] of
            1:begin
                Numerator.Cells[Group]:=Numerator.Cells[Group]+LongInt(Group)*PKinds1(G7372)^[Kind].Weight;
                Denominator.Cells[Group]:=Denominator.Cells[Group]+PKinds1(G7372)^[Kind].Weight;
              end;
            2:begin
                Numerator.Pair:=Numerator.Pair+LongInt(Units)*PKinds1(G7372)^[Kind].Weight;
                Denominator.Pair:=Denominator.Pair+PKinds1(G7372)^[Kind].Weight;
              end;
          end;
        Cursor:=Cursor^.Next;
      end;
      if Denominator.Pair>0 then PercentF:=Numerator.Pair div Denominator.Pair
      else PercentF:=50;
      for I:=0 to 9 do
        if Denominator.Cells[I]>0 then PercentF:=Numerator.Cells[I] div Denominator.Cells[I]
        else PercentF:=50;
      if Amount22>0 then
        Percent4:=Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(Proc1_0DE9(50,Percent3,24),Proc1_0D10(PercentF,25),25),
 Proc1_0D10((D6*50) div Amount22,26),26),
 Proc1_0D10((D2*50) div Amount22,27),27),
 Proc1_0D10((DA*50) div Amount22,28),28),
 Proc1_0D10((E2*50) div Amount22,29),29),
 Proc1_0D10((E6*50) div Amount22,30),30),
 Proc1_0D10((EA*50) div Amount22,31),31)
      else Percent4:=Percent3;
      if Amount22>0 then
      begin
        for J:=0 to 2 do
        begin
          LocalRows[J]:=Rows[J];
          SEG15.Proc15_0780(@LocalRows[J]);
        end;
        for I:=0 to 9 do
          if Amounts26[I]>0 then
            Percents5[I]:=Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(
Proc1_0DE9(50,Proc1_0D10(Percents10[I],32),32),
 Proc1_0D10((Rows[0].Cells[I]*50) div Amounts26[I],33),33),
 Proc1_0D10((Rows[1].Cells[I]*50) div Amounts26[I],34),34),
 Proc1_0D10((Rows[2].Cells[I]*50) div Amounts26[I],35),35)
          else Percents5[I]:=50;
      end
      else
        for I:=0 to 9 do Percents5[I]:=50;
    end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x000115dd }
procedure Proc1_15DD(A0: Word);
{ shortcut: preserve native locals while bridging ANIM return typing, revisit the owning function API. }
type
  TState1 = packed record
    Pad0: array[0..2]of Byte;
    X3, Y5: Integer;
    Pad7: array[$7..$14]of Byte;
    B15: Byte;
  end;
  PState1 = ^TState1;
  TCopy1 = function(A0,A1,A2,A3,A4:Word):Boolean;
  TBridge1 = packed record
    case Boolean of
      False: (Address: Pointer);
      True: (Read: TCopy1);
  end;
var
  X, Y, Level: Integer;
  Saved: PState1;
  Bridge: TBridge1;
  Root: PState1 absolute G4C8E;
begin
  Bridge.Address := @Proc17_2C04;
  Saved := Root;
  Level := MapTile1^[Saved^.X3, Saved^.Y5];
  if Level = $FF then
    Level := 0;
  if (Integer(Saved^.B15) - 1) div 20 >= Level then
  begin
    if Proc2_1F8F(10, Saved^.X3, Saved^.Y5, Saved^.X3 + 1, Saved^.Y5 + 1, @Y, @X) <> $FFFF then
      if Bridge.Read(Saved^.Y5, Saved^.X3, X, Y, A0) then
        MapTile1^[Saved^.X3, Saved^.Y5] := Level + 1;
  end
  else if ((Integer(Saved^.B15) - 1) div 20 < Level - 1) and (Level <> 0) then
    Proc17_2C3B(Saved^.Y5, Saved^.X3);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000116be }
procedure Proc1_16BE(A0: Word);
{ shortcut: preserve native locals while bridging ANIM return typing, revisit the owning function API. }
type
  TState1 = packed record
    Pad0: array[0..2]of Byte;
    X3, Y5: Integer;
    Pad7: array[$7..$14]of Byte;
    B15: Byte;
  end;
  PState1 = ^TState1;
  TCopy1 = function(A0,A1,A2,A3,A4:Word):Boolean;
  TBridge1 = packed record
    case Boolean of
      False: (Address: Pointer);
      True: (Read: TCopy1);
  end;
var
  X, Y, Level: Integer;
  Saved: PState1;
  Bridge: TBridge1;
  Root: PState1 absolute G4C8E;
begin
  Bridge.Address := @Proc17_2C04;
  Saved := Root;
  Level := MapTile1^[Saved^.X3, Saved^.Y5];
  if Level = $FF then
    Level := 0;
  if (Integer(Saved^.B15) - 1) div 20 >= Level then
  begin
    if Proc2_20E0(10, Saved^.X3, Saved^.Y5, Saved^.X3 + 1, Saved^.Y5 + 1, @Y, @X) <> $FFFF then
      if Bridge.Read(Saved^.Y5, Saved^.X3, X, Y, A0) then
        MapTile1^[Saved^.X3, Saved^.Y5] := Level + 1;
  end
  else if ((Integer(Saved^.B15) - 1) div 20 < Level - 1) and (Level <> 0) then
    Proc17_2C3B(Saved^.Y5, Saved^.X3);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0001179f }
function Proc1_179F(A0: Word; A1, A2: Integer): Boolean;
var
  Flag: Boolean;
begin
  Flag := False;
  if Proc6_1F93(A1, A2) and (Proc6_1E62(A1, A2) = A0)
    and (MapTileA^[A1, A2] = 0) and (MapTileC^[A1, A2] = $10)
    and (MapTileMid^[A1, A2] = $FF) and (G5514^[A1, A2] = 0)
    and (Map0^[A1, A2] = 1) then
    Flag := True;
  Proc1_179F := Flag;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011848 }
function Proc1_1848(A0, A1: Integer; var A2: LongInt): Boolean;
type
  TDesc1 = packed record
    Pad0: array[0..5] of Byte;
    F6, F8: Integer;
    PadA: array[0..5] of Byte;
  end;
  TDescs1 = array[0..255] of TDesc1;
  PDescs1 = ^TDescs1;
  TPair1 = packed record
    LowWord, HighWord: Integer;
  end;
var
  Key: Word;
  X, Y, Radius: Integer;
  Found: Boolean;
  StartX, StartY, EndX, EndY: Integer;
begin
  StartX := A1;
  StartY := A0;
  EndX := PDescs1(Sel10Board)^[MapTileMid^[StartX, StartY]].F6 + StartX - 1;
  EndY := PDescs1(Sel10Board)^[MapTileMid^[StartX, StartY]].F8 + StartY - 1;
  Key := Proc6_1E62(StartX, StartY);
  Found := False;
  Radius := 1;
  while (not Found) and (Radius <= 6) do
  begin
    X := StartX - Radius;
    while (not Found) and (X <= EndX + Radius) do
    begin
      if not Found then
      begin
        Y := StartY - Radius;
        if Proc1_179F(Key, X, Y) then
        begin
          Found := True;
          Proc1_1848 := True;
        end;
      end;
      if not Found then
      begin
        Y := EndY + Radius;
        if Proc1_179F(Key, X, Y) then
        begin
          Found := True;
          Proc1_1848 := True;
        end;
      end;
      if not Found then
        Inc(X);
    end;
    if not Found then
      Y := StartY - Radius + 1;
    while (not Found) and (Y <= EndY + Radius - 1) do
    begin
      if not Found then
      begin
        X := StartX - Radius;
        if Proc1_179F(Key, X, Y) then
        begin
          Found := True;
          Proc1_1848 := True;
        end;
      end;
      if not Found then
      begin
        X := EndX + Radius;
        if Proc1_179F(Key, X, Y) then
        begin
          Found := True;
          Proc1_1848 := True;
        end;
      end;
      if not Found then
        Inc(Y);
    end;
    Inc(Radius);
  end;
  if not Found then
    Proc1_1848 := False
  else
  begin
    TPair1(A2).LowWord := X;
    TPair1(A2).HighWord := Y;
  end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x000119ea }
procedure Proc1_19EA;
{ shortcut: legacy third Word argument adds high-byte zeroing; revisit the callee API. }
type
  TPair1 = packed record LowWord, HighWord: Integer; end;
  TState1 = packed record
    Pad0: array[0..2]of Byte;
    X3,Y5: Integer;
    Pad7: array[$7..$12]of Byte;
    Pairs: array[0..5]of LongInt;
    Count: Byte;
  end;
  PState1 = ^TState1;
var
  Point: LongInt;
  State: PState1 absolute G4C8A;
begin
  with State^ do
    if Proc1_1848(Y5, X3, Point) then
    begin
      Proc2_11CD(TPair1(Point).HighWord, TPair1(Point).LowWord, G5514^[X3,Y5]);
      Inc(Count);
      Pairs[Count] := Point;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011a52 }
procedure Proc1_1A52;
{ shortcut: nested with adds an unused four-byte slot, revisit when the shared pair parameter is recovered. }
type
  TPair1 = packed record
    LowWord, HighWord: Word;
  end;
  TState1 = packed record
    Pad: array[0..$12] of Byte;
    Pairs: array[0..5] of TPair1;
    Count: Byte;
  end;
  PState1 = ^TState1;
var
  State: PState1 absolute G4C8A;
begin
  with State^ do
  begin
    with Pairs[Count] do
      Proc2_122F(HighWord, LowWord);
    Dec(Count);
  end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011a81 }
procedure Proc1_1A81;
type
  TPair1 = packed record LowWord, HighWord: Integer; end;
  TState1 = packed record
    Pad0: array[0..$12]of Byte;
    Pairs: array[0..5]of TPair1;
    Count: Byte;
  end;
  PState1 = ^TState1;
  TRange1 = packed record
    Pad: array[0..$23F]of Byte;
    Value240: Word;
  end;
  PRange1 = ^TRange1;
var
  State: PState1 absolute G4C8A;
begin
  with State^ do
    with Pairs[Random(Count) + 1] do
    begin
      G5510^[LowWord, HighWord] := Random(PRange1(Sel10Board)^.Value240);
      Proc10_21F9(LowWord, HighWord, 1, 1);
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011aea }
procedure Proc1_1AEA(A0: Byte);
type
  TState1 = packed record
    Pad: array[0..$2A]of Byte;
    Count: Byte;
  end;
  PState1 = ^TState1;
var
  State: PState1 absolute G4C8A;
begin
  with State^ do
    if Count < A0 then
      Proc1_19EA
    else if Count > A0 then
      Proc1_1A52
    else
      case Random(5) of
        0: if A0 < 5 then Proc1_19EA;
        1: if A0 > 0 then Proc1_1A52;
      else
        if A0 > 0 then Proc1_1A81;
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x00011b4b }
procedure Proc1_1B4B;
type
  PState1 = ^TState1;
  TState1 = packed record
    Pad0: array[0..7]of Byte;
    Next: PState1;
    PadC: array[$C..$F]of Byte;
    Value10: Integer;
  end;
var
  Head: PState1 absolute W6F10;
  Cursor: PState1 absolute G4C8A;
begin
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if Random(30) = 0 then
        case Value10 of
          0..2: Proc1_1AEA(0);
          3..10: Proc1_1AEA(1);
          11..30: Proc1_1AEA(2);
          31..60: Proc1_1AEA(3);
          61..110: Proc1_1AEA(4);
        else
          Proc1_1AEA(5);
        end;
    Cursor := Cursor^.Next;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00011bf7 }
procedure Proc1_1BF7(A0: Word);
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00014f64 }
procedure Proc1_4F64;
type
  TAccount1=packed record
    Data:GELD.TRec300;
  end;
  PAccount1=^TAccount1;
  PExpiry1=^TExpiry1;
  TExpiry1=packed record
    Kind:Byte;
    Pad1:array[0..1]of Byte;
    X,Y:Integer;
    State:Byte;
    Next:PExpiry1;
  end;
  TPeriods1=packed record
    Pad0:array[0..$68]of Byte;
    Values:array[0..0]of Byte;
  end;
  TBalance1=packed record
    Pad0:array[0..$B]of Byte;
    Value:LongInt;
  end;
{$F+}
  TApply1=procedure(Amount:LongInt;Owner:Byte);
{$F-}
  TApplyView1=record
    case Boolean of
      False:(Address:Pointer);
      True:(Invoke:TApply1);
  end;
const
  Apply:TApplyView1=(Address:@SEG15.Proc15_01E7);
var
  Reserved:Word;
  Periods:TPeriods1 absolute DataVal.PadData1200_00CA;
  Option:Word absolute DataVal.Data0000_008C;
  Balance:TBalance1 absolute Pad64C2;
  CursorA:PExpiry1 absolute G4C8A;
  CursorB:PExpiry1 absolute G4C8E;
  RootA:PExpiry1 absolute W6F10;
  RootB:PExpiry1 absolute W6F14;
begin
  with PAccount1(G6F04)^ do
  begin
    GELD.Proc14_269D(GELD.PFar14L(@Data));
    if DataVal.Pair0060[4]<>0 then GELD.Proc14_2B11(1,Data);
  end;
  CursorA:=RootA;
  while CursorA<>nil do
  begin
    with CursorA^ do
      if (Periods.Values[G5514^[X,Y]]>0) and
        (Integer(Proc6_03AC(@PCur6(G65D6)^)) mod Periods.Values[G5514^[X,Y]]=0) then
      begin
        if G5514^[X,Y]=1 then
        begin
          Apply.Invoke(-Proc1_0660(Kind,State),G5514^[X,Y]);
          GELD.Proc14_1419($6A,-Proc1_0660(Kind,State),@GELD.PFar14L(G6F04)^);
        end;
        State:=$7F;
      end;
    CursorA:=CursorA^.Next;
  end;
  CursorB:=RootB;
  while CursorB<>nil do
  begin
    with CursorB^ do
      if (Periods.Values[G5514^[X,Y]]>0) and
        (Integer(Proc6_03AC(@PCur6(G65D6)^)) mod Periods.Values[G5514^[X,Y]]=0) then
      begin
        if G5514^[X,Y]=1 then
        begin
          Apply.Invoke(-Proc1_0660(Kind,State),G5514^[X,Y]);
          GELD.Proc14_1419($6A,-Proc1_0660(Kind,State),@GELD.PFar14L(G6F04)^);
        end;
        State:=$7F;
      end;
    CursorB:=CursorB^.Next;
  end;
  case Option of
    0:Balance.Value:=Balance.Value+100000;
    1:Balance.Value:=Balance.Value+50000;
    2:Balance.Value:=Balance.Value+10000;
  end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00015212 }
procedure Proc1_5212(A0:Word);
type
  PNode1=^TNode1;
  TNode1=packed record
    Pad0:Byte;
    X,Y,Count:Integer;
    Kind,Owner:Byte;
    Next:PNode1;
  end;
  TNodePointer1=packed record
    case Boolean of
      False:(Value:PNode1);
      True:(LowWord,HighWord:Word);
  end;
  TViewport1=packed record
    Pad0:array[0..$1E1]of Byte;
    X,Y:Integer;
    Active:Byte;
  end;
  PViewport1=^TViewport1;
  TDesc1=packed record
    Pad0:array[0..5]of Byte;
    Width,Height:Integer;
    PadA:array[0..5]of Byte;
  end;
  TDescs1=array[0..0]of TDesc1;
  PDescs1=^TDescs1;
var
  Current,Following:TNodePointer1;
  Root:PNode1 absolute W6F08;
begin
  Current.Value:=Root;
  while Current.Value<>nil do
  begin
    Following.Value:=Current.Value^.Next;
    Current.Value^.Count:=Current.Value^.Count-1;
    if Current.Value^.Count<=0 then
    begin
      if (PViewport1(P65FC)^.Active<>0) and
        (Current.Value^.X<=PViewport1(P65FC)^.X) and
        (Current.Value^.Y<=PViewport1(P65FC)^.Y) and
        (PDescs1(Sel10Board)^[Current.Value^.Kind].Width+Current.Value^.X>PViewport1(P65FC)^.X) and
        (PDescs1(Sel10Board)^[Current.Value^.Kind].Height+Current.Value^.Y>PViewport1(P65FC)^.Y) then
        KOMPASS.Proc7_1EE0(@PViewport1(P65FC)^);
      SEG15.Proc15_203D(Current.HighWord,Current.LowWord);
    end;
    Current.Value:=Following.Value;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00015307 }
procedure Proc1_5307;
type
  TStream1=packed record
    Pad:array[0..$BE9]of Byte;
    Tick:LongInt;
    Mark:Word;
  end;
var
  Stream:TStream1 absolute MapShift22;
begin
  if Proc6_0382(@PCur6(G65D6)^)<>Stream.Mark then
  begin
    Proc1_5212(0);
    Stream.Mark:=Proc6_0382(@PCur6(G65D6)^);
  end
  else
  begin
    Inc(Stream.Tick);
    if (Stream.Tick>12) and (Proc6_0382(@PCur6(G65D6)^)=1) then
    begin
      Stream.Tick:=0;
      if Proc6_0397(@PCur6(G65D6)^)=1 then Proc1_4F64;
    end;
    if (Proc6_0397(@PCur6(G65D6)^)=1) and (Stream.Tick=5) then Proc1_0512;
    Proc1_1BF7(Word(Stream.Tick));
  end;
end;

{ ADDRESS: MAIN 0x0001539f }
procedure Proc1_539F(var A0: File);
type
  TStream1 = packed record
    Pad: array[0..$BE9]of Byte;
    Tick: LongInt;
    Mark: Word;
    BaseLower,BaseUpper,Rate: LongInt;
    Lower,Upper: array[0..10]of LongInt;
  end;
  TBlock1 = array[0..383]of Byte;
  TValues1 = array[0..37]of LongInt;
  PValues1 = ^TValues1;
  TBounds1 = packed record
    Pad: array[0..$3B]of Byte;
    Lower,Upper,PercentLower,PercentUpper: PValues1;
  end;
var
  Stream: TStream1 absolute MapShift22;
  Block: TBlock1 absolute G4AEE;
  Bounds: TBounds1 absolute Pad0D94;
{$I-}
begin
  BlockRead(A0, DataVal.Pair004C[0], 1);
  BlockRead(A0, Stream.Mark, 2);
  BlockRead(A0, Stream.Tick, 4);
  BlockRead(A0, Stream.BaseLower, 4);
  BlockRead(A0, Stream.BaseUpper, 4);
  BlockRead(A0, Stream.Rate, 4);
  BlockRead(A0, Stream.Lower, 44);
  BlockRead(A0, Stream.Upper, 44);
  BlockRead(A0, Block, 384);
  BlockRead(A0, Bounds.Lower^, 152);
  BlockRead(A0, Bounds.Upper^, 152);
  BlockRead(A0, Bounds.PercentLower^, 152);
  BlockRead(A0, Bounds.PercentUpper^, 152);
end;
{$I+}

{ ADDRESS: MAIN 0x000154c0 }
procedure Proc1_54C0(var A0: File);
type
  TStream1 = packed record
    Pad: array[0..$BE9]of Byte;
    Tick: LongInt;
    Mark: Word;
    BaseLower,BaseUpper,Rate: LongInt;
    Lower,Upper: array[0..10]of LongInt;
  end;
  TBlock1 = array[0..383]of Byte;
  TValues1 = array[0..37]of LongInt;
  PValues1 = ^TValues1;
  TBounds1 = packed record
    Pad: array[0..$3B]of Byte;
    Lower,Upper,PercentLower,PercentUpper: PValues1;
  end;
var
  Stream: TStream1 absolute MapShift22;
  Block: TBlock1 absolute G4AEE;
  Bounds: TBounds1 absolute Pad0D94;
{$I-}
begin
  BlockWrite(A0, DataVal.Pair004C[0], 1);
  BlockWrite(A0, Stream.Mark, 2);
  BlockWrite(A0, Stream.Tick, 4);
  BlockWrite(A0, Stream.BaseLower, 4);
  BlockWrite(A0, Stream.BaseUpper, 4);
  BlockWrite(A0, Stream.Rate, 4);
  BlockWrite(A0, Stream.Lower, 44);
  BlockWrite(A0, Stream.Upper, 44);
  BlockWrite(A0, Block, 384);
  BlockWrite(A0, Bounds.Lower^, 152);
  BlockWrite(A0, Bounds.Upper^, 152);
  BlockWrite(A0, Bounds.PercentLower^, 152);
  BlockWrite(A0, Bounds.PercentUpper^, 152);
end;
{$I+}

{ ADDRESS: MAIN 0x000155ee }
procedure Proc1_55EE;
type
  TValues1 = array[0..37]of LongInt;
  PValues1 = ^TValues1;
  TBounds1 = packed record
    Pad: array[0..$3B]of Byte;
    Lower, Upper, PercentLower, PercentUpper: PValues1;
  end;
  TArithmetic1 = packed record
    Pad: array[0..$BEF]of Byte;
    BaseLower, BaseUpper, Rate: LongInt;
    Lower, Upper: array[0..10]of LongInt;
  end;
var
  F: Text;
  I: ShortInt;
  Bounds: TBounds1 absolute Pad0D94;
  Arithmetic: TArithmetic1 absolute MapShift22;
  Counter: ShortInt absolute G4CAE;
  FilePath: String[144] absolute G4DE2;
{$I-}
begin
  Assign(F, FilePath + 'abrechne.dat');
  Reset(F);
  for I := 0 to 37 do
  begin
    ReadLn(F);
    Read(F, Bounds.Lower^[I]);
    Read(F, Bounds.Upper^[I]);
    Read(F, Bounds.PercentLower^[I]);
    ReadLn(F, Bounds.PercentUpper^[I]);
  end;
  ReadLn(F);
  ReadLn(F, Arithmetic.BaseLower);
  ReadLn(F);
  ReadLn(F, Arithmetic.BaseUpper);
  Arithmetic.Rate := Arithmetic.BaseUpper - Arithmetic.BaseLower;
  ReadLn(F);
  for Counter := 0 to 9 do
    Read(F, Arithmetic.Lower[Counter]);
  ReadLn(F);
  ReadLn(F);
  for Counter := 0 to 9 do
    Read(F, Arithmetic.Upper[Counter]);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000157dc }
procedure Proc1_57DC;
type
  TBounds1 = packed record
    Pad: array[0..$3B]of Byte;
    Lower, Upper, PercentLower, PercentUpper: Pointer;
  end;
  TInit1 = packed record
    Pad: array[0..$BE9]of Byte;
    Total: LongInt;
    Flag: Word;
  end;
var
  Bounds: TBounds1 absolute Pad0D94;
  Init: TInit1 absolute MapShift22;
begin
  GetMem(Bounds.Lower, $98);
  GetMem(Bounds.Upper, $98);
  GetMem(Bounds.PercentLower, $98);
  GetMem(Bounds.PercentUpper, $98);
  Proc1_55EE;
  Init.Flag := 0;
  Init.Total := 0;
end;

{ ADDRESS: MAIN 0x0001582f }
procedure Proc1_582F;
type
  TBounds1 = packed record
    Pad: array[0..$3B]of Byte;
    Lower, Upper, PercentLower, PercentUpper: Pointer;
  end;
var
  Bounds: TBounds1 absolute Pad0D94;
begin
  FreeMem(Bounds.Lower, $98);
  FreeMem(Bounds.Upper, $98);
  FreeMem(Bounds.PercentLower, $98);
  FreeMem(Bounds.PercentUpper, $98);
end;

{$F-}
{ ADDRESS: MAIN 0x000109c8 }
procedure Proc1_09C8(P: PBoard1);
var
  I: Byte;
  J: ShortInt;
begin
  with P^ do
  begin
    for J := 0 to 2 do
    begin
      Rows[J].Pair := 0;
      for I := 0 to 9 do
        Rows[J].Cells[I] := 0;
    end;
    for J := 3 to 9 do
      Tail[J] := 0;
  end;
end;
{$F+}
{ Synthetic CallersInit1 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
