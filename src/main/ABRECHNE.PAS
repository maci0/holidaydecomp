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
type
  PLong1=^LongInt;
  PPointer1=^Pointer;
  TTitle1=string[7];PTitle1=^TTitle1;
{$F+}
  TScore1=function(Owner:Byte):LongInt;
  TFormat1=function(N:LongInt):string;
  TReport1=procedure(Title,Day,Amount:string;Value:LongInt;Target:Pointer);
  TShow1=procedure(Target:Pointer);
{$F-}
  TScoreView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TScore1);end;
  TFormatView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TFormat1);end;
  TReportView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TReport1);end;
  TShowView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TShow1);end;
const
  Score:TScoreView1=(Address:@DATEN.Proc2_0FAA);
  Format:TFormatView1=(Address:@GFX.Proc6_11A0);
  Report:TReportView1=(Address:@HIGHSCOR.Proc8_1BDF);
  Show:TShowView1=(Address:@SCHLUSS.Proc13_1016);
begin
  if DataVal.Pair0070[1]=0 then
    if Proc1_0297 then
    begin
      DataVal.Pair0070[1]:=1;
      if (DataVal.Pair006E[1]=0) and (DataVal.Pair0070[0]=0) then
      begin
        PLong1(@DataVal.Pair0068[0])^:=Score.Invoke(1);
        Report.Invoke(PTitle1(@DataVal.Data0A00[2])^,DateToStr(Date),Format.Invoke(Proc1_0C6E(1)),
          PLong1(@DataVal.Pair0068[0])^,@MAP.G6EE0^);
        DataVal.Pair0068[4]:=1;
      end
      else
      begin
        DataVal.Pair0068[4]:=0;
        PLong1(@DataVal.Pair0068[0])^:=0;
      end;
      Show.Invoke(@PPointer1(@MAP.Pad1751[4])^^);
    end
    else if Proc1_042B then
    begin
      DataVal.Pair0070[1]:=0;
      PLong1(@DataVal.Pair0068[0])^:=0;
      DataVal.Pair0068[4]:=0;
      Show.Invoke(@PPointer1(@MAP.Pad1751[4])^^);
    end;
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

{$F-}
{ ADDRESS: MAIN 0x00011bf7 }
procedure Proc1_1BF7(A0:Word);
type
  PState1=^TState1;PNodeA1=^TNodeA1;PNodeB1=^TNodeB1;
  PRefA1=^TRefA1;PRefB1=^TRefB1;
  TBoardView1=packed record
    case Boolean of False:(Full:TBoard1);True:(Row:TRow1);
  end;
  TState1=packed record
    S00:Byte;Pad1:array[0..1]of Byte;S03,S04:Byte;
    S05:array[0..9]of Byte;S0F:Byte;S10:array[0..9]of Byte;
    S1A,S1E:LongInt;Boards:array[0..3]of TBoardView1;
    S352,S354,S356:Word;S358:PRefA1;S35C:PRefB1;Next:PState1;
  end;
  TNodeA1=packed record
    N00,N01,N02:Byte;NX,NY:Integer;N07:Byte;Next:PNodeA1;
    N0C:LongInt;N10:Integer;N12:LongInt;N16:Byte;
  end;
  TNodeB1=packed record
    N00,N01,N02:Byte;NX,NY:Integer;N07:Byte;Next:PNodeB1;
    N0C,N10:LongInt;N14,N15:Byte;N16:LongInt;N1A:Byte;
  end;
  TRefA1=packed record Data:PNodeA1;Next:PRefA1;end;
  TRefB1=packed record Data:PNodeB1;Next:PRefB1;end;
  TGlobals1=packed record
    Pad0:array[0..$C4F]of Byte;Rows:array[0..11,0..7]of LongInt;
    Pad4C6A:array[0..19]of Byte;CurrentState:PState1;
    RefA:PRefA1;RefB:PRefB1;CurrentA:PNodeA1;CurrentB:PNodeB1;
    Pad4C92:array[0..3]of Byte;Temp:LongInt;Pad4C9A:array[0..3]of Byte;
    Remainder:LongInt;Pad4CA2:array[0..3]of Byte;Group:Byte;Pad4CA7:Byte;
    I,J,K:Integer;Choice:ShortInt;Pad4CAF:Byte;
    CB0:array[0..2,0..9]of LongInt;Tail:array[3..9]of LongInt;
    CountA:Integer;Changed:Boolean;Pad4D47:Byte;AccA,AccB:LongInt;
  end;
  TInit1=packed record
    Pad0:array[0..$17]of Byte;Blocked1,Blocked2:set of Byte;
    Pad1458:array[0..$20]of Byte;Owners:Byte;
  end;
  TCategories1=packed record Pad0:array[0..$76]of Byte;Values:array[0..0]of Byte;end;
  TFinancial1=packed record Pad0:array[0..3]of Byte;Fixed:LongInt;
    Pad64FE:array[0..15]of Byte;Wear:array[0..3]of Byte;end;
  TPlayerStats1=packed record
    Counts:array[1..8]of Byte;Averages:array[1..8]of LongInt;
    Smoothed:array[1..8]of Byte;Rates:array[1..8]of Byte;
    Pad38:array[0..7]of Byte;CountA,CountB:array[1..8]of LongInt;
    Issued:array[1..8]of Byte;
  end;
  PPlayerStats1=^TPlayerStats1;
  TPolicy1=packed record Pad0:array[0..$CD]of Byte;Board:TBoardView1;V19A:Byte;end;
  PPolicy1=^TPolicy1;
  TCoeff1=packed record V0,V4,V8,VC:LongInt;end;
  TCoeffs1=array[0..0]of TCoeff1;PCoeffs1=^TCoeffs1;
  TKind1=packed record Pad0:array[0..5]of Byte;V6,V8:Integer;Category:Word;
    PadC:array[0..7]of Byte;end;
  TKinds1=array[0..0]of TKind1;PKinds1=^TKinds1;
  TDesc1=packed record Pad0:array[0..5]of Byte;Width,Height:Integer;
    PadA:array[0..5]of Byte;end;
  TDescs1=array[0..0]of TDesc1;PDescs1=^TDescs1;
  TViewport1=packed record Value:Byte;end;PViewport1=^TViewport1;
  TNotice1=packed record Status:LongInt;Pad4:array[0..47]of Byte;end;
  TNotices1=array[0..18]of TNotice1;PNotices1=^TNotices1;
  TPolicyRoot1=packed record Pad0:array[0..1]of Byte;Value:Pointer;end;
{$F+}
  TRead1=function(Owner:Byte):LongInt;
  TWrite1=procedure(Amount:LongInt;Owner:Byte);
  TClass1=function(Kind:Byte):ShortInt;
  TAdjust1=function(Amount:LongInt;Kind:Byte):LongInt;
{$F-}
  TReadView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TRead1);end;
  TWriteView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TWrite1);end;
  TClassView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TClass1);end;
  TAdjustView1=record case Boolean of False:(Address:Pointer);True:(Invoke:TAdjust1);end;
const
  Balance:TReadView1=(Address:@SEG15.Proc15_05A0);
  Reserve:TReadView1=(Address:@SEG15.Proc15_014C);
  WriteReserve:TWriteView1=(Address:@SEG15.Proc15_0172);
  Apply:TWriteView1=(Address:@SEG15.Proc15_01E7);
  ClassCode:TClassView1=(Address:@DATEN.Proc2_2493);
  Adjust:TAdjustView1=(Address:@DATEN.Proc2_1AE2);
var
  G:TGlobals1 absolute MapShift22;
  Init:TInit1 absolute DataVal.Data1400;
  Categories:TCategories1 absolute DataVal.PadData1200_00CA;
  Financial:TFinancial1 absolute Pad64F6;
  RootState:PState1 absolute W6F0C;
  RootA:PNodeA1 absolute W6F10;RootB:PNodeB1 absolute W6F14;
  PolicyRoot:TPolicyRoot1 absolute Pad1786;
  Notices:Pointer absolute Pad6536;
begin
  case A0 of
    2:begin
      for G.I:=1 to Init.Owners do
      begin
        G.Rows[0,G.I]:=0;
        G.Rows[1,G.I]:=0;
        G.Rows[2,G.I]:=0;
        G.Rows[3,G.I]:=0;
        G.Rows[4,G.I]:=0;
        G.Rows[5,G.I]:=0;
        G.Rows[6,G.I]:=0;
        G.Rows[7,G.I]:=0;
        G.Rows[8,G.I]:=0;
        G.Rows[9,G.I]:=0;
        G.Rows[10,G.I]:=0;
        G.Rows[11,G.I]:=0;
      end;
    end;
    4:begin
      G.Rows[8,1]:=Proc1_05D9(1);
      G.Rows[9,1]:=-Proc1_062C;
      G.Rows[10,1]:=Balance.Invoke(1);
      for G.I:=2 to Init.Owners do G.Rows[10,G.I]:=Balance.Invoke(Byte(G.I)) div 6;
      G.Rows[9,1]:=G.Rows[9,1]-Financial.Fixed;
      for G.I:=1 to Init.Owners do
      begin
        G.Temp:=-G.Rows[10,G.I]+G.Rows[9,G.I]-G.Rows[8,G.I];
        G.Rows[11,G.I]:=G.Rows[11,G.I]+G.Temp;
        Apply.Invoke(G.Temp,Byte(G.I));
      end;
      GELD.Proc14_1419($68,-G.Rows[8,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($69,-G.Rows[10,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($6A,G.Rows[9,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_2617(GELD.PFar14L(G6F04)^);
    end;
    6:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          Boards[0].Full.Head:=0;
          for G.I:=0 to 9 do Boards[0].Full.Mid[G.I]:=0;
          G.RefA:=S358;
          while G.RefA<>nil do
          begin
            with G.RefA^.Data^ do
              Boards[0].Full.Mid[Proc1_097F(N12)]:=Boards[0].Full.Mid[Proc1_097F(N12)]+PKinds1(G7372)^[N00].V6;
            G.RefA:=G.RefA^.Next;
          end;
          for G.I:=0 to 9 do Boards[0].Full.Head:=Boards[0].Full.Head+Boards[0].Full.Mid[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    8:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do Proc1_0F37(G.CurrentState);
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    10:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do begin S1A:=0;S1E:=0;end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    12:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
          N01:=Proc1_0DE9(Proc1_0DE9(Proc1_0DE9(PKinds1(G7372)^[N00].V8,
            Proc1_0D10(LongInt(N07),0),0),Proc1_0D10(LongInt(N02),1),1),
            Proc1_0D10(LongInt(Proc6_180D(NX,NY)),2),2);
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    14:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do N16:=Proc1_0863(N12,N01);
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    16:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.RefA:=S358;
          while G.RefA<>nil do
          begin
            with G.RefA^.Data^ do
            begin
              G.AccA:=Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(Proc1_0DE9(50,LongInt(S04),3),LongInt(S05[Proc1_097F(N12)]),4),
       Proc1_0D10(LongInt(PPlayerStats1(G6F24)^.Rates[G5514^[NX,NY]]),5),5),
       Proc1_0D10(LongInt(PPlayerStats1(G6F24)^.Counts[G5514^[NX,NY]]),6),6),
       Proc1_0D10(LongInt(PPolicy1(PolicyRoot.Value)^.V19A),7),7);
              G.AccB:=Proc1_0DE9(Proc1_0DE9(LongInt(Byte(DataVal.G004C)),G.AccA,9),LongInt(N16),8);
              N0C:=Proc6_0F53(PKinds1(G7372)^[N00].V6,
                (PKinds1(G7372)^[N00].V6*G.AccB+50) div 100);
            end;
            G.RefA:=G.RefA^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    18:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
        G.RefA:=S358;
        while G.RefA<>nil do
        begin
          with G.RefA^.Data^ do G.CurrentState^.S1A:=G.CurrentState^.S1A+N0C;
          G.RefA:=G.RefA^.Next;
        end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    20:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do S1E:=Proc6_0F53(Boards[0].Full.Tail[6],S1A);
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    22:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.RefA:=S358;
          G.Remainder:=0;
          while G.RefA<>nil do
          begin
            with G.RefA^.Data^ do
              if S1E<S1A then
              begin
                if S1A>0 then
                begin
                  G.Temp:=N0C*G.CurrentState^.S1E;
                  G.Remainder:=G.Remainder+G.Temp mod G.CurrentState^.S1A;
                  N10:=G.Temp div G.CurrentState^.S1A;
                  if G.Remainder>=G.CurrentState^.S1A then
                  begin
                    Inc(N10);
                    G.Remainder:=G.Remainder-G.CurrentState^.S1A;
                  end;
                  N10:=Proc6_0F53(N10,PKinds1(G7372)^[N00].V6);
                end
                else N10:=0;
              end
              else N10:=N0C;
            G.RefA:=G.RefA^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    24:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do if G5514^[NX,NY]=1 then;
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    26:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
          if PKinds1(G7372)^[N00].Category=0 then
            G.Rows[0,G5514^[NX,NY]]:=G.Rows[0,G5514^[NX,NY]]+LongInt(N10)*N12
          else G.Rows[1,G5514^[NX,NY]]:=G.Rows[1,G5514^[NX,NY]]+LongInt(N10)*N12;
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    28:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
          if PKinds1(G7372)^[N00].Category=0 then
            G.Rows[4,G5514^[NX,NY]]:=G.Rows[4,G5514^[NX,NY]]+PCoeffs1(G736E)^[N00].V4
          else G.Rows[5,G5514^[NX,NY]]:=G.Rows[5,G5514^[NX,NY]]+PCoeffs1(G736E)^[N00].V4;
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    29:begin
      MENU.Proc16_0123;
    end;
    30:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
        begin
          G.CountA:=(N10*100) div PKinds1(G7372)^[N00].V6;
          if G.CountA div 10<>Integer(G5518^[NX,NY]) div 10 then G.Changed:=True
          else G.Changed:=False;
          for G.J:=NX to PDescs1(Sel10Board)^[N00].Width+NX-1 do
            for G.K:=NY to PDescs1(Sel10Board)^[N00].Height+NY-1 do
              G5518^[G.J,G.K]:=G.CountA;
          if G.Changed then
          begin
            UEBERMAP.Proc23_1534(NX,NY,PDescs1(Sel10Board)^[N00].Width+NX-1,
              PDescs1(Sel10Board)^[N00].Height+NY-1,@PViewport1(G723A)^);
            if DataVal.Pair0058[1]<>0 then
              DARSTELL.Proc10_264D(NX,NY,PDescs1(Sel10Board)^[N00].Width+NX-1,
                PDescs1(Sel10Board)^[N00].Height+NY-1);
          end;
        end;
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    32:begin
      for G.I:=1 to Init.Owners do
      begin
        G.Temp:=G.Rows[0,G.I]-G.Rows[4,G.I]+G.Rows[1,G.I]-G.Rows[5,G.I];
        G.Rows[11,G.I]:=G.Rows[11,G.I]+G.Temp;
        Apply.Invoke(G.Temp,Byte(G.I));
      end;
      GELD.Proc14_1419($5F,G.Rows[0,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($63,-G.Rows[4,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($60,G.Rows[1,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($64,-G.Rows[5,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_2617(GELD.PFar14L(G6F04)^);
    end;
    34:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          for G.I:=0 to 9 do Boards[1].Full.Mid[G.I]:=0;
          G.RefA:=S358;
          while G.RefA<>nil do
          begin
            with G.RefA^.Data^ do
            begin
              G.Group:=Proc1_097F(N12);
              G.CurrentState^.Boards[1].Full.Mid[G.Group]:=G.CurrentState^.Boards[1].Full.Mid[G.Group]+N10;
            end;
            G.RefA:=G.RefA^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    36:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^.Boards[1].Row do
        begin
          Pair:=0;
          for G.I:=0 to 9 do Pair:=Pair+Cells[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    38:begin
      with PPolicy1(PolicyRoot.Value)^.Board.Row do
      begin
        Pair:=0;
        for G.I:=0 to 9 do Cells[G.I]:=0;
      end;
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          PPolicy1(PolicyRoot.Value)^.Board.Full.Head:=PPolicy1(PolicyRoot.Value)^.Board.Full.Head+
        Boards[1].Full.Head;
          for G.I:=0 to 9 do
            PPolicy1(PolicyRoot.Value)^.Board.Full.Mid[G.I]:=
        PPolicy1(PolicyRoot.Value)^.Board.Full.Mid[G.I]+Boards[1].Full.Mid[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    40:begin
      for G.I:=1 to 8 do WriteReserve.Invoke(0,Byte(G.I));
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
          WriteReserve.Invoke(N10+Reserve.Invoke(G5514^[NX,NY]),G5514^[NX,NY]);
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    50:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do Boards[2].Row:=Boards[1].Row;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    52:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        SEG15.Proc15_0780(@G.CurrentState^.Boards[2]);
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    54:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
          N01:=Proc1_0DE9(Proc1_0DE9(Proc1_0DE9(PKinds1(G7372)^[N00].V8,
            Proc1_0D10(LongInt(N07),10),10),Proc1_0D10(LongInt(N02),11),11),
            Proc1_0D10(LongInt(Proc6_180D(NX,NY)),12),12);
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    56:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
        begin
          N1A:=Proc1_0776((N16*100) div (LongInt(PKinds1(G7372)^[N00].V6)*30),N01,ClassCode.Invoke(N00));
          N14:=Proc1_0907((N16*100) div (LongInt(PKinds1(G7372)^[N00].V6)*30),ClassCode.Invoke(N00));
        end;
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    57:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          Proc1_09C8(@Boards[0]);
          G.RefB:=S35C;
          while G.RefB<>nil do
          begin
            with G.RefB^.Data^ do
              if Categories.Values[PKinds1(G7372)^[N00].Category]=1 then
                Boards[0].Full.Rows[ClassCode.Invoke(N00)].Cells[N14]:=
                  Boards[0].Full.Rows[ClassCode.Invoke(N00)].Cells[N14]+PKinds1(G7372)^[N00].V6
              else if Categories.Values[PKinds1(G7372)^[N00].Category]=2 then
                Boards[0].Full.Tail[ClassCode.Invoke(N00)]:=
                  Boards[0].Full.Tail[ClassCode.Invoke(N00)]+PKinds1(G7372)^[N00].V6;
            G.RefB:=G.RefB^.Next;
          end;
          for G.Choice:=0 to 2 do
            for G.I:=0 to 9 do
              Boards[0].Full.Rows[G.Choice].Pair:=Boards[0].Full.Rows[G.Choice].Pair+
                Boards[0].Full.Rows[G.Choice].Cells[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    58:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.RefB:=S35C;
          while G.RefB<>nil do
          begin
            with G.RefB^.Data^ do
            begin
              if Categories.Values[PKinds1(G7372)^[N00].Category]=1 then G.AccA:=Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(50,Proc1_0D10(LongInt(Proc1_06B6(Boards[2].Full.Head,
        Boards[0].Full.Rows[ClassCode.Invoke(N00)].Pair)),13),13),
       Proc1_0D10(LongInt(Proc1_06B6(Boards[2].Full.Mid[N14],
        Boards[0].Full.Rows[ClassCode.Invoke(N00)].Cells[N14])),14),14),
       Proc1_0D10(LongInt(PPlayerStats1(G6F24)^.Rates[G5514^[NX,NY]]),15),15),
       Proc1_0D10(LongInt(PPlayerStats1(G6F24)^.Counts[G5514^[NX,NY]]),16),16),
       Proc1_0D10(LongInt(PPolicy1(PolicyRoot.Value)^.V19A),17),17)
              else G.AccA:=Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(
      Proc1_0DE9(50,Proc1_0D10(LongInt(Proc1_06B6(Boards[2].Full.Head,
        Boards[0].Full.Tail[ClassCode.Invoke(N00)])),18),18),
       Proc1_0D10(LongInt(PPlayerStats1(G6F24)^.Rates[G5514^[NX,NY]]),19),19),
       Proc1_0D10(LongInt(PPlayerStats1(G6F24)^.Counts[G5514^[NX,NY]]),20),20),
       Proc1_0D10(LongInt(PPolicy1(PolicyRoot.Value)^.V19A),21),21);
              G.AccB:=Proc1_0DE9(Proc1_0DE9(LongInt(Byte(DataVal.G004C)),LongInt(N1A),22),G.AccA,23);
              N10:=Proc6_0F53(PKinds1(G7372)^[N00].V6,
                (PKinds1(G7372)^[N00].V6*G.AccB+50) div 100);
            end;
            G.RefB:=G.RefB^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    60:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          Proc1_09C8(@Boards[2]);
          Proc1_09C8(@Boards[3]);
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    62:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.RefB:=S35C;
          while G.RefB<>nil do
          begin
            with G.RefB^.Data^ do
            begin
              G.Choice:=ClassCode.Invoke(N00);
              case Categories.Values[PKinds1(G7372)^[N00].Category] of
                1:begin
                  Boards[2].Full.Rows[G.Choice].Pair:=Boards[2].Full.Rows[G.Choice].Pair+N10;
                  Boards[2].Full.Rows[G.Choice].Cells[N14]:=Boards[2].Full.Rows[G.Choice].Cells[N14]+N10;
                end;
                2:Boards[2].Full.Tail[G.Choice]:=Boards[2].Full.Tail[G.Choice]+N10;
              end;
            end;
            G.RefB:=G.RefB^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    64:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          for G.Choice:=0 to 2 do
          begin
            G.Remainder:=0;
            for G.I:=9 downto 0 do
            begin
              Boards[3].Full.Rows[G.Choice].Cells[G.I]:=Proc6_0F53(
                Boards[2].Full.Rows[G.Choice].Cells[G.I],Boards[2].Full.Mid[G.I]+G.Remainder);
              G.Remainder:=Boards[2].Full.Mid[G.I]+G.Remainder-Boards[3].Full.Rows[G.Choice].Cells[G.I];
            end;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    66:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
          for G.Choice:=3 to 9 do
            case G.Choice of
              7,9,8,6:Boards[3].Full.Tail[G.Choice]:=Proc6_0F53(Boards[0].Full.Tail[G.Choice],Boards[2].Full.Head);
            else
              Boards[3].Full.Tail[G.Choice]:=Proc6_0F53(Boards[2].Full.Tail[G.Choice],Boards[2].Full.Head);
            end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    68:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          for G.Choice:=0 to 2 do
            for G.I:=0 to 9 do G.CB0[G.Choice,G.I]:=0;
          for G.Choice:=3 to 9 do G.Tail[G.Choice]:=0;
          G.RefB:=S35C;
          while G.RefB<>nil do
          begin
            with G.RefB^.Data^ do
              if not (N00 in Init.Blocked2) and not (N00 in Init.Blocked1) then
              begin
                G.Choice:=ClassCode.Invoke(N00);
                case Categories.Values[PKinds1(G7372)^[N00].Category] of
                  1:begin
                    if Boards[2].Full.Rows[G.Choice].Cells[N14]=Boards[3].Full.Rows[G.Choice].Cells[N14] then
                      N0C:=N10
                    else if Boards[2].Full.Rows[G.Choice].Cells[N14]>0 then
                    begin
                      G.Temp:=Boards[3].Full.Rows[G.Choice].Cells[N14]*N10;
                      G.CB0[G.Choice,N14]:=G.CB0[G.Choice,N14]+
                        G.Temp mod Boards[2].Full.Rows[G.Choice].Cells[N14];
                      N0C:=G.Temp div Boards[2].Full.Rows[G.Choice].Cells[N14];
                      if G.CB0[G.Choice,N14]>=Boards[2].Full.Rows[G.Choice].Cells[N14] then
                      begin
                        Inc(N0C);
                        G.CB0[G.Choice,N14]:=G.CB0[G.Choice,N14]-Boards[2].Full.Rows[G.Choice].Cells[N14];
                      end;
                      N0C:=Proc6_0F53(N0C,PKinds1(G7372)^[N00].V6);
                    end;
                  end;
                  2:begin
                    if Boards[2].Full.Tail[G.Choice]=Boards[3].Full.Tail[G.Choice] then N0C:=N10
                    else if Boards[2].Full.Tail[G.Choice]>0 then
                    begin
                      G.Temp:=Boards[3].Full.Tail[G.Choice]*N10;
                      G.Tail[G.Choice]:=G.Tail[G.Choice]+G.Temp mod Boards[2].Full.Tail[G.Choice];
                      N0C:=G.Temp div Boards[2].Full.Tail[G.Choice];
                      if G.Tail[G.Choice]>=Boards[2].Full.Tail[G.Choice] then
                      begin
                        Inc(N0C);
                        G.Tail[G.Choice]:=G.Tail[G.Choice]-Boards[2].Full.Tail[G.Choice];
                      end;
                      N0C:=Proc6_0F53(N0C,PKinds1(G7372)^[N00].V6);
                    end;
                  end;
                end;
              end;
            G.RefB:=G.RefB^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    70:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do N15:=(N0C*100) div PKinds1(G7372)^[N00].V6;
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    71:begin
      MENU.Proc16_0123;
    end;
    72:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
        begin
          G.CountA:=N15;
          if G.CountA div 10<>Integer(G5518^[NX,NY]) div 10 then G.Changed:=True
          else G.Changed:=False;
          for G.J:=NX to PDescs1(Sel10Board)^[N00].Width+NX-1 do
            for G.K:=NY to PDescs1(Sel10Board)^[N00].Height+NY-1 do
              G5518^[G.J,G.K]:=G.CountA;
          if G.Changed then
          begin
            UEBERMAP.Proc23_1534(NX,NY,PDescs1(Sel10Board)^[N00].Width+NX-1,
              PDescs1(Sel10Board)^[N00].Height+NY-1,@PViewport1(G723A)^);
            if DataVal.Pair0058[1]<>0 then
              DARSTELL.Proc10_264D(NX,NY,PDescs1(Sel10Board)^[N00].Width+NX-1,
                PDescs1(Sel10Board)^[N00].Height+NY-1);
          end;
        end;
        G.CurrentB:=G.CurrentB^.Next;
      end;

    end;
    74:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
          if PKinds1(G7372)^[N00].Category=2 then
            G.Rows[2,G5514^[NX,NY]]:=G.Rows[2,G5514^[NX,NY]]+(LongInt(N15)*N16+50) div 100
          else G.Rows[3,G5514^[NX,NY]]:=G.Rows[3,G5514^[NX,NY]]+(LongInt(N15)*N16+50) div 100;
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    76:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
          if PKinds1(G7372)^[N00].Category=2 then
            G.Rows[6,G5514^[NX,NY]]:=G.Rows[6,G5514^[NX,NY]]+PCoeffs1(G736E)^[N00].V4
          else G.Rows[7,G5514^[NX,NY]]:=G.Rows[7,G5514^[NX,NY]]+PCoeffs1(G736E)^[N00].V4;
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    78:begin
      for G.I:=1 to Init.Owners do
      begin
        G.Temp:=G.Rows[2,G.I]-G.Rows[6,G.I]+G.Rows[3,G.I]-G.Rows[7,G.I];
        G.Rows[11,G.I]:=G.Rows[11,G.I]+G.Temp;
        Apply.Invoke(G.Temp,Byte(G.I));
      end;
      GELD.Proc14_1419($61,G.Rows[2,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($65,-G.Rows[6,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($62,G.Rows[3,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_1419($66,-G.Rows[7,1],@GELD.PFar14L(G6F04)^);
      GELD.Proc14_2617(GELD.PFar14L(G6F04)^);

    end;
    80:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
          if (N07>0) and (Financial.Wear[0]>Word(Random(100))) then Dec(N07);
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    82:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
          if (N07>0) and
            (Financial.Wear[ShortInt(Categories.Values[PKinds1(G7372)^[N00].Category])]>Word(Random(100)))
        then Dec(N07);
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    88:begin
      with PPlayerStats1(G6F24)^ do
      begin
        for G.I:=1 to Init.Owners do begin CountA[G.I]:=0;CountB[G.I]:=0;end;
        G.CurrentA:=RootA;
        while G.CurrentA<>nil do
        begin
          with G.CurrentA^ do CountA[G5514^[NX,NY]]:=CountA[G5514^[NX,NY]]+PKinds1(G7372)^[N00].V6;
          G.CurrentA:=G.CurrentA^.Next;
        end;
        G.CurrentB:=RootB;
        while G.CurrentB<>nil do
        begin
          with G.CurrentB^ do CountB[G5514^[NX,NY]]:=CountB[G5514^[NX,NY]]+PKinds1(G7372)^[N00].V6;
          G.CurrentB:=G.CurrentB^.Next;
        end;
      end;
    end;
    90:begin
      for G.I:=1 to Init.Owners do PPlayerStats1(G6F24)^.Averages[G.I]:=0;
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
          PPlayerStats1(G6F24)^.Averages[G5514^[NX,NY]]:=PPlayerStats1(G6F24)^.Averages[G5514^[NX,NY]]+
        LongInt(N1A)*PKinds1(G7372)^[N00].V6;
        G.CurrentB:=G.CurrentB^.Next;
      end;
      for G.I:=1 to Init.Owners do
        if PPlayerStats1(G6F24)^.CountB[G.I]>0 then
          PPlayerStats1(G6F24)^.Averages[G.I]:=PPlayerStats1(G6F24)^.Averages[G.I] div
        PPlayerStats1(G6F24)^.CountB[G.I]
        else PPlayerStats1(G6F24)^.Averages[G.I]:=50;
    end;
    92:begin
      with PPlayerStats1(G6F24)^ do
        for G.I:=1 to Init.Owners do
        begin
          if CountA[G.I]>0 then Smoothed[G.I]:=Proc6_0F19(0,Proc6_0F53(100,(CountB[G.I]*5) div CountA[G.I]))
          else Smoothed[G.I]:=50;
          Rates[G.I]:=Proc1_0EA1(Proc1_0EA1(LongInt(Rates[G.I]),Proc1_0D10(Averages[G.I],36),36),
        LongInt(Smoothed[G.I]),37);
        end;
    end;
    100:begin
      for G.I:=2 to Init.Owners do
        if Proc1_0002(Byte(G.I)) and (PPlayerStats1(G6F24)^.Issued[G.I]=0) then
        begin
          DATEN.Proc2_3006(10,G.I,0,(Proc1_0B0B(Byte(G.I)) div 5)*3+1000,0,W5532,W5530);
          PPlayerStats1(G6F24)^.Issued[G.I]:=1;
        end;
      if (DataVal.Pair006E[1]=0) and (DataVal.Pair0070[0]=0) then
      begin
        G.Temp:=Proc1_0C6E(1);
        if G.Temp>100000 then
          if PNotices1(Notices)^[12].Status=1 then DATEN.Proc2_3006(12,1,0,100000,0,W5532,W5530)
          else if G.Temp>1000000 then
            if PNotices1(Notices)^[16].Status=1 then DATEN.Proc2_3006(16,1,0,1000000,0,W5532,W5530)
            else if G.Temp>10000000 then
              if PNotices1(Notices)^[18].Status=1 then DATEN.Proc2_3006(18,1,0,10000000,0,W5532,W5530);
      end;
    end;
    120:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        case G.CurrentB^.N00 of
          26:case Random(2) of 0:Proc1_15DD(17);1:Proc1_15DD(18);end;
          10:case Random(2) of 0:Proc1_15DD(21);1:Proc1_15DD(22);end;
          27:case Random(2) of 0:Proc1_15DD(19);1:Proc1_15DD(20);end;
          109:case Random(2) of 0:Proc1_16BE(32);1:Proc1_16BE(33);end;
        end;
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    130:begin
      G.CurrentA:=RootA;
      while G.CurrentA<>nil do
      begin
        with G.CurrentA^ do
          if G5514^[NX,NY]<>1 then
            if PKinds1(G7372)^[N00].V6=N10 then N12:=DATEN.Proc2_1D62(N12)
            else if N16<100 then N12:=DATEN.Proc2_1E05(N12);
        G.CurrentA:=G.CurrentA^.Next;
      end;
    end;
    132:begin
      G.CurrentB:=RootB;
      while G.CurrentB<>nil do
      begin
        with G.CurrentB^ do
          if G5514^[NX,NY]<>1 then
            if N15=100 then N16:=Adjust.Invoke(N16,N00)
            else if N1A<100 then N16:=DATEN.Proc2_1C86(N16);
        G.CurrentB:=G.CurrentB^.Next;
      end;
    end;
    139:begin
      GELD.Proc14_210A(@GELD.PFar14L(G6F04)^);
      GELD.Proc14_2617(GELD.PFar14L(G6F04)^);
    end;
  else
    if DataVal.Pair0056[1]<>0 then BAUEN.Proc21_302E;
  end;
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
{ Synthetic CallersInit1 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
