unit SEG15;
{ Reconstructed scaffold, holiday.exe code segment 15 (13684 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: no strings, logic-only unit, name unknown.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses Classes;

type
  TLinePoint15 = packed record X,Y:SmallInt;end;
procedure Forward15(A, B, C: Byte);
procedure Proc15_0002(Day: SmallInt);
function Proc15_014C(A0: Byte): LongInt;
procedure Proc15_0172(A0: LongInt; A1: Byte);
function Proc15_0191(Actor: Byte): LongInt;
procedure Proc15_01E7(Amount: LongInt; Actor: Byte);
procedure Proc15_0466(Amount: LongInt; Actor: Byte);
function Proc15_057A(A0: Byte): LongInt;
function Proc15_05A0(A0: Byte): LongInt;
procedure Proc15_05C6(Amount: LongInt; Actor: Byte);
procedure Proc15_061B(Amount: LongInt; Actor: Byte);
function Proc15_0692(A0: LongInt): Byte;
procedure Proc15_0780(A0: Pointer);
procedure Proc15_09F6(R,C:Byte);
procedure Proc15_0D00(Y, X: Byte);
function Proc15_169A(A0, A1: SmallInt): Pointer;
procedure Proc15_17A0(X,Y:SmallInt;var Kind:Byte;var Total,Value:LongInt;var Count:SmallInt;var State,Extra:Byte);
function Proc15_1995(A0, A1: SmallInt): Pointer;
procedure Proc15_1D21(X, Y: Integer; Kind, Actor, Code: Byte; Amount: LongInt);
procedure Proc15_203D(P: Pointer);
function Proc15_2396(C1,R1,C2,R2:SmallInt;var Point:TLinePoint15;Actor:Byte):Boolean;
procedure Proc15_280B(PackedPoint:Pointer;Actor:Byte);
procedure Proc15_3271;
procedure Proc15_33C6;
procedure Proc15_33E5(P: Pointer);
procedure Proc15_34AD(P: Pointer);
procedure Stub124E(A, B, C: Byte);


implementation

uses DATEN, BAUFEN, GFX, DARSTELL, SCHLUSS, GELD, MENU, ANIM, EREIGN, SOUND, MAP, UEBERMAP,
  DataVal;

procedure Forward15(A, B, C: Byte);
begin
  Stub124E(A, B, C);
end;

{ ADDRESS: MAIN 0x000f0002 }
procedure Proc15_0002;
type
 P44=^T44;
 T44=packed record
  Kind:Byte;Flags:array[0..1]of Byte;X,Y:SmallInt;B7:Byte;Next:P44;
  Gap:array[0..3]of Byte;F10:SmallInt;Rest:array[0..25]of Byte;
 end;
 P27=^T27;
 T27=packed record
  Kind:Byte;Flags:array[0..1]of Byte;X,Y:SmallInt;B7:Byte;Next:P27;
  Gap:array[0..8]of Byte;F15:Byte;Rest:array[0..4]of Byte;
 end;
 TShape=packed record Opaque:array[0..5]of Byte;S6:SmallInt;Rest:array[0..11]of Byte;end;
 TShapes=array[0..0]of TShape;PShapes=^TShapes;
var
  Head44: P44 absolute MAP.W6F10;
  Head27: P27 absolute MAP.W6F14;
 First:P44;Second:P27;
begin
 First:=Head44;
 while First<>nil do
 begin
  with First^ do
   if LongInt(Day)=(LongInt(X)+LongInt(Y)) mod 30 then
    if Random(100)<(LongInt(F10)*100) div LongInt(PShapes(MAP.G7372)^[Kind].S6) then
     EREIGN.Proc18_1A25(Y,X);
  First:=First^.Next;
 end;
 Second:=Head27;
 while Second<>nil do
 begin
  with Second^ do
   if LongInt(Day)=(LongInt(X)*LongInt(Y)) mod 30 then
    if F15>Random(100) then EREIGN.Proc18_1A25(Y,X);
  Second:=Second^.Next;
 end;
end;

{ ADDRESS: MAIN 0x000f014c }
function Proc15_014C(A0: Byte): LongInt;
type
  TValues = packed record
    Opaque: array[0..$5B] of Byte;
    Values: array[0..8] of LongInt;
  end;
var
  Storage: TValues absolute MAP.Pad6F30;
begin
  Proc15_014C := Storage.Values[A0];
end;

{ ADDRESS: MAIN 0x000f0172 }
procedure Proc15_0172(A0: LongInt; A1: Byte);
type
  TValues = packed record
    Opaque: array[0..$5B] of Byte;
    Values: array[0..8] of LongInt;
  end;
var
  Storage: TValues absolute MAP.Pad6F30;
begin
  Storage.Values[A1] := A0;
end;

{ ADDRESS: MAIN 0x000f0191 }
function Proc15_0191(Actor: Byte): LongInt;
var
  Balances: array[1..8] of LongInt absolute MAP.Pad6F30;
begin
  if DataVal.Pair0070[0] = 0 then
  begin
    if (Actor >= 1) and (Actor <= DataVal.Data1400[$79]) then
      Proc15_0191 := Balances[Actor]
    else
      Proc15_0191 := 100000000;
  end
  else
    Proc15_0191 := 100000000;
end;

{ ADDRESS: MAIN 0x000f01e7 }
procedure Proc15_01E7;
type
 PString = ^string;
 TBalances = array[1..8] of LongInt;
 TCurrencyView = packed record
  Opaque: array[0..3] of Byte;
  Text: PString;
 end;
 TFormat=function(Value:LongInt):string;
 TRender=procedure(S:string);
 TFormatSlot=packed record case Byte of 0:(Call:TFormat);1:(Code:Pointer);end;
 TRenderSlot=packed record case Byte of 0:(Call:TRender);1:(Code:Pointer);end;
const MaxBalance=$7FFFFFFF;MinBalance=-2147483647-1;
var
 Balance: TBalances absolute MAP.Pad6F30;
 Currency: TCurrencyView absolute MAP.Pad734E;
 Level: Word absolute DataVal.Data0000_008C;
 Format: TFormatSlot;
 Render: TRenderSlot;
begin
 if (DataVal.Pair0070[0]=0) and (Actor>=1) and (Actor<=DataVal.Data1400[$79]) then
 begin
  if (Amount>0) and (Balance[Actor]>0) then
  begin
   if MaxBalance-Balance[Actor]-Amount<0 then Balance[Actor]:=MaxBalance
   else Balance[Actor]:=Balance[Actor]+Amount;
  end
  else if (Amount<0) and (Balance[Actor]<0) then
  begin
   if MinBalance-Balance[Actor]-Amount>0 then Balance[Actor]:=MinBalance
   else Balance[Actor]:=Balance[Actor]+Amount;
  end
  else Balance[Actor]:=Balance[Actor]+Amount;
  if Actor=1 then
  begin
   { shortcut: use direct string calls when GFX declarations are unified. }
   Format.Code:=@GFX.Proc6_11A0;
   Render.Code:=@GFX.Proc6_2211;
   Render.Call(Format.Call(Balance[1])+' '+Currency.Text^);
  end;
  if (Actor>1) and (Amount<0) then
   case Level of
    1:Balance[Actor]:=Balance[Actor]-Amount div 6;
    2:Balance[Actor]:=Balance[Actor]-Amount div 3;
   end;
 end;
end;

{ ADDRESS: MAIN 0x000f0466 }
procedure Proc15_0466(Amount: LongInt; Actor: Byte);
type
  TInput = packed record
    Opaque: array[0..$1B] of Byte;
    Values: array[0..8] of LongInt;
  end;
  TOutput = packed record
    Opaque: array[0..$3B] of Byte;
    Values: array[0..8] of LongInt;
  end;
  TParameters = packed record
    Opaque: array[0..$0F] of Byte;
    Rate: LongInt;
  end;
var
  Input: TInput absolute MAP.Pad6F30;
  Output: TOutput absolute MAP.Pad6F30;
  Parameters: TParameters absolute MAP.Pad64C2;
begin
  Input.Values[Actor] := Amount;
  Output.Values[Actor] := ((Input.Values[Actor] div 24) * Parameters.Rate) div 50;
end;

{$F-}
{ ADDRESS: MAIN 0x000f04ce }
procedure Proc15_04CE(Amount: LongInt; Actor: Byte);
type
  TInput = packed record
    Opaque: array[0..$1B] of Byte;
    Values: array[0..8] of LongInt;
  end;
  TOutput = packed record
    Opaque: array[0..$3B] of Byte;
    Values: array[0..8] of LongInt;
  end;
  TParameters = packed record
    Opaque: array[0..$0F] of Byte;
    Rate: LongInt;
  end;
var
  Input: TInput absolute MAP.Pad6F30;
  Output: TOutput absolute MAP.Pad6F30;
  Parameters: TParameters absolute MAP.Pad64C2;
begin
  Input.Values[Actor] := Input.Values[Actor] + Amount;
  if Input.Values[Actor] < 0 then
    Input.Values[Actor] := 0;
  Output.Values[Actor] := ((Input.Values[Actor] div 24) * Parameters.Rate) div 50;
end;
{$F+}

{ ADDRESS: MAIN 0x000f057a }
function Proc15_057A(A0: Byte): LongInt;
type
  TValues = packed record
    Opaque: array[0..$1B] of Byte;
    Values: array[0..8] of LongInt;
  end;
var
  Storage: TValues absolute MAP.Pad6F30;
begin
  Proc15_057A := Storage.Values[A0];
end;

{ ADDRESS: MAIN 0x000f05a0 }
function Proc15_05A0(A0: Byte): LongInt;
type
  TValues = packed record
    Opaque: array[0..$3B] of Byte;
    Values: array[0..8] of LongInt;
  end;
var
  Storage: TValues absolute MAP.Pad6F30;
begin
  Proc15_05A0 := Storage.Values[A0];
end;

{ ADDRESS: MAIN 0x000f05c6 }
procedure Proc15_05C6(Amount: LongInt; Actor: Byte);
type
  TLimit = packed record
    Opaque: array[0..$0B] of Byte;
    Value: LongInt;
  end;
var
  Limit: TLimit absolute MAP.Pad64C2;
  Flags: array[1..8] of Byte absolute MAP.G6F28;
begin
  if Limit.Value - Amount >= Proc15_057A(Actor) then
  begin
    Proc15_01E7(Amount, Actor);
    Proc15_04CE(Amount, Actor);
  end
  else
    Flags[Actor] := 1;
end;

{ ADDRESS: MAIN 0x000f061b }
procedure Proc15_061B(Amount: LongInt; Actor: Byte);
var
  Flags: array[1..8] of Byte absolute MAP.G6F28;
begin
  if (Proc15_0191(Actor) >= Amount) and (Proc15_057A(Actor) > 0) then
  begin
    Proc15_01E7(-Amount, Actor);
    Proc15_04CE(-Amount, Actor);
    Flags[Actor] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000f0692 }
function Proc15_0692(A0: LongInt): Byte;
type
  TRanges = packed record
    Opaque: array[0..$7F] of Byte;
    A: Integer;
    B: Integer;
  end;
var
  Ranges: TRanges absolute MAP.Pad6F30;
  Period1, Period2, Input: Real;
  Value: LongInt;
begin
  Input := A0;
  Period1 := Ranges.A;
  Period2 := Ranges.B;
  Value := Round(Sin(Input / Period1) * 90 + 127 + Sin(Input / Period2) * 37);
  Proc15_0692 := Value;
end;

{$F-}
{ ADDRESS: MAIN 0x000f075f }
procedure Proc15_075F;
type
  TRanges = packed record
    Opaque: array[0..$7F] of Byte;
    A: Integer;
    B: Integer;
  end;
var
  Ranges: TRanges absolute MAP.Pad6F30;
begin
  Ranges.A := Random($7D0) + $7D0;
  Ranges.B := Random($C8) + $12C;
end;
{$F+}

{ ADDRESS: MAIN 0x000f0780 }
procedure Proc15_0780;
type
  TMatrix = array[0..9, 0..9] of SmallInt;
  PMatrix = ^TMatrix;
  TInput = packed record
    Total: LongInt;
    Values: array[0..9] of LongInt;
  end;
  PInput = ^TInput;
  TParams = packed record
    Opaque: array[0..7] of Byte;
    Divisor: LongInt;
    Matrix: PMatrix;
  end;
var
  Params: TParams absolute MAP.Pad64F6;
  Output:TInput;I,J:Word;Carry,Product:LongInt;
begin
 Carry:=0;
 Output.Total:=0;
 for I:=0 to 9 do
 begin
  Output.Values[I]:=0;
  for J:=0 to 9 do
  begin
   Product:=PInput(A0)^.Values[J]*LongInt(Params.Matrix^[I,J]);
   Output.Values[I]:=Output.Values[I]+Product div Params.Divisor;
   Carry:=Carry+Product mod Params.Divisor;
   if Carry>=Params.Divisor then
   begin
    Inc(Output.Values[I]);
    Carry:=Carry-Params.Divisor;
   end;
  end;
  Output.Total:=Output.Total+Output.Values[I];
 end;
 PInput(A0)^:=Output;
end;

{$F-}
{ ADDRESS: MAIN 0x000f08b2 }
procedure Proc15_08B2;
type
  PState = ^TState;
  TState = packed record
    Count: Word;
    First, Second: array[0..$CB] of Byte;
    Value: Byte;
  end;
  TStorage = packed record
    Opaque: Word;
    State: PState;
  end;
var
  Storage: TStorage absolute MAP.Pad1786;
  I: Word;
begin
  GetMem(Storage.State, $19B);
  with Storage.State^ do
  begin
    DATEN.Proc2_23D6(DATEN.PBoard2(@First));
    DATEN.Proc2_23D6(DATEN.PBoard2(@Second));
    Count := 0;
    Value := Proc15_0692(0);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f0903 }
procedure Proc15_0903;
type
  TStorage = packed record
    Opaque: Word;
    Value: Pointer;
  end;
var
  Storage: TStorage absolute MAP.Pad1786;
begin
  FreeMem(Storage.Value, $19B);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f0918 }
procedure Proc15_0918;
type
  PState = ^TState;
  TState = packed record
    Kinds: array[1..8] of Byte;
    A: array[1..8] of LongInt;
    B, C, D: array[1..8] of Byte;
    E, F: array[1..8] of LongInt;
    G: array[1..8] of Boolean;
  end;
var
  State: PState absolute MAP.G6F24;
  I: Integer;
begin
  GetMem(State, $88);
  with State^ do
  begin
    for I := 1 to 8 do
    begin
      D[I] := 50;
      C[I] := 50;
      Kinds[I] := 7;
      B[I] := 50;
      A[I] := 50;
      E[I] := 0;
      F[I] := 0;
      G[I] := DataVal.Data1400[$79] < I;
    end;
    Kinds[1] := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f09e1 }
procedure Proc15_09E1;
begin
  FreeMem(MAP.G6F24, $88);
end;
{$F+}

{ ADDRESS: MAIN 0x000f09f6 }
procedure Proc15_09F6(R,C:Byte);
var Up,Right,Left,Down:Byte;Parent:SCHLUSS.PChain364_13;ID:Word;
begin
 if R>=1 then Up:=MAP.Map0^[R-1,C] else Up:=0;
 if C>=1 then Left:=MAP.Map0^[R,C-1] else Left:=0;
 if R<=249 then Down:=MAP.Map0^[R+1,C] else Down:=0;
 if C<=249 then Right:=MAP.Map0^[R,C+1] else Right:=0;
 if Up+Right+Down+Left=0 then MAP.HalfMap^[R div 2,C]:=SCHLUSS.Proc13_2698
 else
 begin
  if Up>0 then Up:=Byte(GFX.Proc6_1E62(R-1,C));
  if Right>0 then Right:=Byte(GFX.Proc6_1E62(R,C+1));
  if Left>0 then Left:=Byte(GFX.Proc6_1E62(R,C-1));
  if Down>0 then Down:=Byte(GFX.Proc6_1E62(R+1,C));
  ID:=Word(GFX.Proc6_0F19(GFX.Proc6_0F19(GFX.Proc6_0F19(Up,Down),Right),Left));
  if ((Up=0) or (Up=ID)) and ((Down=0) or (Down=ID)) and
     ((Right=0) or (Right=ID)) and ((Left=0) or (Left=ID)) then
  begin
   Parent:=SCHLUSS.Proc13_2591(ID);Inc(Parent^.F352);MAP.HalfMap^[R div 2,C]:=ID;
  end
  else
  begin
   MAP.HalfMap^[R div 2,C]:=SCHLUSS.Proc13_27A5(Up,Down);
   MAP.HalfMap^[R div 2,C]:=SCHLUSS.Proc13_27A5(GFX.Proc6_1E62(R,C),GFX.Proc6_1E62(R,C-1));
   MAP.HalfMap^[R div 2,C]:=SCHLUSS.Proc13_27A5(GFX.Proc6_1E62(R,C),GFX.Proc6_1E62(R,C+1));
   Inc(SCHLUSS.Proc13_2591(GFX.Proc6_1E62(R,C))^.F352);
  end;
 end;
end;

{ ADDRESS: MAIN 0x000f0d00 }
procedure Proc15_0D00;
var Up,Right,Left,Down:Byte;Parent:SCHLUSS.PChain364_13;ID:Word;
begin
 if Y>=1 then Up:=MAP.Map0^[Y-1,X] else Up:=0;
 if X>=1 then Left:=MAP.Map0^[Y,X-1] else Left:=0;
 if Y<=249 then Down:=MAP.Map0^[Y+1,X] else Down:=0;
 if X<=249 then Right:=MAP.Map0^[Y,X+1] else Right:=0;
 ID:=GFX.Proc6_1E62(Y,X);
 if ID<>0 then
 begin
  Parent:=SCHLUSS.Proc13_2591(ID);
  if (Up+Right+Down+Left=0) and (Parent^.F352<=1) then
  begin
   SCHLUSS.Proc13_2A2B(ID);
   MAP.HalfMap^[Y div 2,X]:=0;
  end
  else
  begin
   Dec(Parent^.F352);
   if Integer(Y) mod 2=0 then
   begin
    if (Y<250) and (MAP.Map0^[Y+1,X]=0) then MAP.HalfMap^[Y div 2,X]:=0;
   end
   else if MAP.Map0^[Y-1,X]=0 then MAP.HalfMap^[Y div 2,X]:=0;
  end;
 end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f0eda }
procedure Proc15_0EDA(R, C, Kind: Byte);
type
 TGroup=packed record Value:LongInt;Entries:array[0..9]of LongInt;end;
 TStats=packed record Groups:array[-1..2]of TGroup;Details:array[3..9]of LongInt;end;
 TParent=packed record
  F0:SmallInt;F2:Byte;Opaque:array[0..30]of Byte;
  Stats:TStats;Others:array[0..611]of Byte;
  F352,F354,F356:Word;First,Second,Next:Pointer;
 end;
 PParent=^TParent;
 TState=packed record Count:Word;First,Second:TStats;Value:Byte;end;PState=^TState;
 TShape=packed record Count:SmallInt;Pad:array[0..7]of Byte;SA:SmallInt;Rest:array[0..3]of Byte;end;
 TShapes=array[0..0]of TShape;PShapes=^TShapes;
 TMeta=packed record Pad:array[0..5]of Byte;S6:SmallInt;Pad8:Word;ClassA:SmallInt;Rest:array[0..7]of Byte;end;
 TMetas=array[0..0]of TMeta;PMetas=^TMetas;
 TStorage=packed record Opaque:Word;State:PState;end;
 TDispatch=packed record
  Opaque:array[0..$76]of Byte;
  Values:array[0..11]of Byte;
 end;

{$F+}
type TIndexFn=function(Kind:Byte):ShortInt;
 TIndexSlot=packed record case Byte of 0:(Call:TIndexFn);1:(Code:Pointer);end;
{$F-}
var
 Storage:TStorage absolute MAP.Pad1786;
 Dispatch:TDispatch absolute DataVal.PadData1200_00CA;
 Parent:PParent;Owner:Byte;ID:Word;Classifier:TIndexSlot;
begin
 { shortcut: call the Byte/ShortInt API directly when DATEN declarations are unified. }
 Classifier.Code:=@DATEN.Proc2_2493;
 Owner:=MAP.G5514^[R,C];
 ID:=GFX.Proc6_1E62(R,C);
 if ID<>0 then
 begin
  Parent:=PParent(SCHLUSS.Proc13_2591(GFX.Proc6_1E62(R,C)));
  case PMetas(MAP.G7372)^[Kind].ClassA of
   6:Parent^.F354:=Parent^.F354+LongInt(PShapes(MAP.Sel10Board)^[Kind].SA);
   else Parent^.F356:=Parent^.F356+LongInt(PShapes(MAP.Sel10Board)^[Kind].SA);
  end;
  case Dispatch.Values[PMetas(MAP.G7372)^[Kind].ClassA] of
   0:begin
    SCHLUSS.Proc13_1A08(R,C,Kind);
    with Parent^ do Stats.Groups[-1].Value:=Stats.Groups[-1].Value+LongInt(PMetas(MAP.G7372)^[Kind].S6);
    with Storage.State^ do First.Groups[-1].Value:=First.Groups[-1].Value+LongInt(PMetas(MAP.G7372)^[Kind].S6);
   end;
   1:begin
    SCHLUSS.Proc13_1B3E(R,C,Kind);
    with Parent^ do Stats.Groups[Classifier.Call(Kind)].Value:=
      Stats.Groups[Classifier.Call(Kind)].Value+LongInt(PMetas(MAP.G7372)^[Kind].S6);
    with Storage.State^ do First.Groups[Classifier.Call(Kind)].Value:=
      First.Groups[Classifier.Call(Kind)].Value+LongInt(PMetas(MAP.G7372)^[Kind].S6);
   end;
   2:begin
    SCHLUSS.Proc13_1B3E(R,C,Kind);
    with Parent^ do Stats.Details[Classifier.Call(Kind)]:=
      Stats.Details[Classifier.Call(Kind)]+LongInt(PMetas(MAP.G7372)^[Kind].S6);
    with Storage.State^ do First.Details[Classifier.Call(Kind)]:=
      First.Details[Classifier.Call(Kind)]+LongInt(PMetas(MAP.G7372)^[Kind].S6);
   end;
  end;
  case PMetas(MAP.G7372)^[Kind].ClassA of
   9:begin
    Inc(Parent^.F2);
    with Storage.State^ do if Parent^.F2=1 then Inc(Count);
   end;
   10:begin
    Inc(Parent^.F2);
    with Storage.State^ do if Parent^.F2=1 then Inc(Count);
   end;
  end;
  GFX.Proc6_1D10(R,C,Kind,0);
 end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f124e }
procedure Proc15_124E(R, C, Kind: Byte);
type
 TGroup=packed record Value:LongInt;Entries:array[0..9]of LongInt;end;
 TStats=packed record Groups:array[-1..2]of TGroup;Details:array[3..9]of LongInt;end;
 TParent=packed record
  F0:SmallInt;F2:Byte;Opaque:array[0..30]of Byte;
  Stats:TStats;Others:array[0..611]of Byte;
  F352,F354,F356:Word;First,Second,Next:Pointer;
 end;
 PParent=^TParent;
 TState=packed record Count:Word;First,Second:TStats;Value:Byte;end;PState=^TState;
 TShape=packed record Count:SmallInt;Pad:array[0..7]of Byte;SA:SmallInt;Rest:array[0..3]of Byte;end;
 TShapes=array[0..0]of TShape;PShapes=^TShapes;
 TMeta=packed record Pad:array[0..5]of Byte;S6:SmallInt;Pad8:Word;ClassA:SmallInt;Rest:array[0..7]of Byte;end;
 TMetas=array[0..0]of TMeta;PMetas=^TMetas;
 TStorage=packed record Opaque:Word;State:PState;end;
 TDispatch=packed record
  Opaque:array[0..$76]of Byte;
  Values:array[0..11]of Byte;
 end;

{$F+}
type TIndexFn=function(Kind:Byte):ShortInt;
 TIndexSlot=packed record case Byte of 0:(Call:TIndexFn);1:(Code:Pointer);end;
{$F-}
var
 Storage:TStorage absolute MAP.Pad1786;
 Dispatch:TDispatch absolute DataVal.PadData1200_00CA;
 Parent:PParent;Owner:Byte;ID:Word;Classifier:TIndexSlot;
begin
 { shortcut: call the Byte/ShortInt API directly when DATEN declarations are unified. }
 Classifier.Code:=@DATEN.Proc2_2493;
 Owner:=MAP.G5514^[R,C];
 ID:=GFX.Proc6_1E62(R,C);
 if ID<>0 then
 begin
  Parent:=PParent(SCHLUSS.Proc13_2591(GFX.Proc6_1E62(R,C)));
  case PMetas(MAP.G7372)^[Kind].ClassA of
   6:Parent^.F354:=Parent^.F354-LongInt(PShapes(MAP.Sel10Board)^[Kind].SA);
   else Parent^.F356:=Parent^.F356-LongInt(PShapes(MAP.Sel10Board)^[Kind].SA);
  end;
  case Dispatch.Values[PMetas(MAP.G7372)^[Kind].ClassA] of
   0:begin
    SCHLUSS.Proc13_1E6D(R,C);
    with Parent^ do Stats.Groups[-1].Value:=Stats.Groups[-1].Value-LongInt(PMetas(MAP.G7372)^[Kind].S6);
    with Storage.State^ do First.Groups[-1].Value:=First.Groups[-1].Value-LongInt(PMetas(MAP.G7372)^[Kind].S6);
   end;
   1:begin
    SCHLUSS.Proc13_1FE0(R,C);
    with Parent^ do Stats.Groups[Classifier.Call(Kind)].Value:=
      Stats.Groups[Classifier.Call(Kind)].Value-LongInt(PMetas(MAP.G7372)^[Kind].S6);
    with Storage.State^ do First.Groups[Classifier.Call(Kind)].Value:=
      First.Groups[Classifier.Call(Kind)].Value-LongInt(PMetas(MAP.G7372)^[Kind].S6);
   end;
   2:begin
    SCHLUSS.Proc13_1FE0(R,C);
    with Parent^ do Stats.Details[Classifier.Call(Kind)]:=
      Stats.Details[Classifier.Call(Kind)]-LongInt(PMetas(MAP.G7372)^[Kind].S6);
    with Storage.State^ do First.Details[Classifier.Call(Kind)]:=
      First.Details[Classifier.Call(Kind)]-LongInt(PMetas(MAP.G7372)^[Kind].S6);
   end;
  end;
  case PMetas(MAP.G7372)^[Kind].ClassA of
   9:begin
    Dec(Parent^.F2);
    with Storage.State^ do if Parent^.F2=0 then Dec(Count);
   end;
   10:begin
    Dec(Parent^.F2);
    with Storage.State^ do if Parent^.F2=0 then Dec(Count);
   end;
  end;
  GFX.Proc6_1D10(R,C,Kind,1);
 end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f15d9 }
procedure Proc15_15D9(A0, A1, A2: Byte; A3: ShortInt);
type
  TPlayer = packed record
    Values: array[0..12] of LongInt;
  end;
  TPlayers = array[2..8] of TPlayer;
  PPlayers = ^TPlayers;
  TStorage = packed record
    Opaque: array[0..$1B] of Byte;
    Players: PPlayers;
  end;
  TTile = packed record
    Opaque: array[0..5] of Byte;
    Value: SmallInt;
    Rest: array[0..11] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
var
  Storage: TStorage absolute MAP.Pad64F6;
  Owner: Byte;
begin
  Owner := MAP.G5514^[A0, A1];
  SCHLUSS.Proc13_1C7D(A0, A1, A2, Byte(A3));
  if (Owner >= 2) and (Owner <= DataVal.Data1400[$79]) then
    Storage.Players^[Owner].Values[A3] := Storage.Players^[Owner].Values[A3] +
      PTiles(MAP.G7372)^[A2].Value;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f1684 }
procedure Proc15_1684(A0, A1, A2: Byte);
begin
  Proc15_124E(A0, A1, A2);
end;
{$F+}

{ ADDRESS: MAIN 0x000f169a }
function Proc15_169A(A0, A1: SmallInt): Pointer;
type
  PItem = ^TItem;
  TItem = packed record
    F0, F1, F2: Byte;
    X, Y: Word;
    F7: Byte;
    Next: PItem;
  end;
  TTile = packed record
    Opaque: array[0..9] of Byte;
    ClassID: Word;
    Rest: array[0..7] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
  TDispatch = packed record
    Opaque: array[0..$76] of Byte;
    Values: array[0..11] of Byte;
  end;
var
  Head1: PItem absolute MAP.W6F10;
  Head2: PItem absolute MAP.W6F14;
  Dispatch: TDispatch absolute DataVal.PadData1200_00CA;
  Current: PItem;
  Found: Boolean;
  Point: GFX.TCoord6;
begin
  Found := False;
  GFX.Proc6_154C(A0, A1, Point);
  case Dispatch.Values[PTiles(MAP.G7372)^[MAP.MapTileMid^[Point.X, Point.Y]].ClassID] of
    0:
      begin
        Current := Head1;
        while (Current <> nil) and not Found do
        begin
          if (Current^.X = Point.X) and (Current^.Y = Point.Y) then
          begin
            Proc15_169A := Current;
            Found := True;
          end
          else
            Current := Current^.Next;
        end;
      end;
    1, 2:
      begin
        Current := Head2;
        while (Current <> nil) and not Found do
        begin
          if (Current^.X = Point.X) and (Current^.Y = Point.Y) then
          begin
            Proc15_169A := Current;
            Found := True;
          end
          else
            Current := Current^.Next;
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000f17a0 }
procedure Proc15_17A0(X,Y:SmallInt;var Kind:Byte;var Total,Value:LongInt;
 var Count:SmallInt;var State,Extra:Byte);
type
 PA=^TA;PB=^TB;
 TA=packed record F0:Word;
 F2:Byte;
 X,Y:Word;
 Kind:Byte;
 Next:PA;
 Pad:array[0..3]of Byte;
 Count:SmallInt;
 Value:LongInt;
 Extra:Byte;
 Rest:array[0..20]of Byte;
 end;
 
 TB=packed record F0:Word;
 F2:Byte;
 X,Y:Word;
 Kind:Byte;
 Next:PB;
 Pad:array[0..8]of Byte;
 Count:Byte;
 Value:LongInt;
 Last:Byte;
 end;
 
 TPoint=GFX.TCoord6;
 TTile=packed record Pad:array[0..9]of Byte;ClassID:Word;Rest:array[0..7]of Byte;end;
 TTiles=array[0..0]of TTile;PTiles=^TTiles;
 TGrid=array[0..250,0..250]of Byte;PGrid=^TGrid;
 TDispatch=packed record Pad:array[0..$76]of Byte;Values:array[0..11]of Byte;end;
var A:PA;B:PB;Found:Boolean;Point:TPoint;
 First:PA absolute MAP.W6F10;
 Second:PB absolute MAP.W6F14;
 Dispatch:TDispatch absolute DataVal.PadData1200_00CA;
begin
 Found:=False;
 GFX.Proc6_154C(X,Y,Point);
 Count:=0;
 case Dispatch.Values[PTiles(MAP.G7372)^[MAP.MapTileMid^[Point.X,Point.Y]].ClassID] of
  0:begin
   A:=First;
   while (A<>nil) and not Found do
   begin
    if (A^.X=Point.X) and (A^.Y=Point.Y) then
    begin
     Kind:=A^.Kind;
     Total:=A^.Value*LongInt(A^.Count);
     Value:=A^.Value;
     Count:=A^.Count;
     State:=A^.F2;
     Extra:=A^.Extra;
     Found:=True;
    end;
    A:=A^.Next;
   end;
  end;
  1,2:begin
   B:=Second;
   while (B<>nil) and not Found do
   begin
    if (B^.X=Point.X) and (B^.Y=Point.Y) then
    begin
     Kind:=B^.Kind;
     Total:=(B^.Value*LongInt(B^.Count)) div 100;
     Value:=B^.Value;
     Count:=B^.Count;
     State:=B^.F2;
     Found:=True;
    end;
    B:=B^.Next;
   end;
  end;
 end;
 if not Found then begin Kind:=0;Total:=0;end;
end;

{ ADDRESS: MAIN 0x000f1995 }
function Proc15_1995(A0, A1: SmallInt): Pointer;
type
  PPlacement = ^TPlacement;
  TPlacement = packed record
    F0: Byte;
    F1, F3: SmallInt;
    F5: Word;
    Kind, F8: Byte;
    Next: PPlacement;
  end;
var
  Head: PPlacement absolute MAP.W6F08;
  Current: PPlacement;
  I, J: Word;
  Found: Boolean;
begin
  Proc15_1995 := nil;
  if MAP.MapTileMid^[A1, A0] = $1F then
  begin
    Found := False;
    Current := Head;
    while (Current <> nil) and not Found do
    begin
      with Current^ do
        if (F1 <= A1) and (F3 <= A0) and
           (GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6 + F1 > A1) and
           (GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8 + F3 > A0) then
        begin
          Found := True;
          Proc15_1995 := Current;
        end;
      Current := Current^.Next;
    end;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f1a66 }
procedure Proc15_1A66(A0, A1: SmallInt; Flag: Byte);
type
  PItem = ^TItem;
  TItem = packed record
    F0, F1, F2: Byte;
    X, Y: Word;
    F7: Byte;
    Next: PItem;
  end;
  TTile = packed record
    Opaque: array[0..9] of Byte;
    ClassID: Word;
    Rest: array[0..7] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
  TDispatch = packed record
    Opaque: array[0..$76] of Byte;
    Values: array[0..11] of Byte;
  end;
var
  Head1: PItem absolute MAP.W6F10;
  Head2: PItem absolute MAP.W6F14;
  Dispatch: TDispatch absolute DataVal.PadData1200_00CA;
  First, Second: PItem;
  Found: Boolean;
  Point: GFX.TCoord6;
begin
  Found := False;
  GFX.Proc6_154C(A0, A1, Point);
  case Dispatch.Values[PTiles(MAP.G7372)^[MAP.MapTileMid^[Point.X, Point.Y]].ClassID] of
    0:
      begin
        First := Head1;
        while (First <> nil) and not Found do
        begin
          if (First^.X = Point.X) and (First^.Y = Point.Y) then
          begin
            First^.F2 := Flag;
            Found := True;
          end;
          First := First^.Next;
        end;
      end;
    1, 2:
      begin
        Second := Head2;
        while (Second <> nil) and not Found do
        begin
          if (Second^.X = Point.X) and (Second^.Y = Point.Y) then
          begin
            Second^.F2 := Flag;
            Found := True;
          end;
          Second := Second^.Next;
        end;
      end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f1b5e }
procedure Proc15_1B5E(Kind: Byte; X, Y: SmallInt; Actor: Byte; Code: ShortInt);
type
  TCount16 = packed record
    Count: Word;
    Opaque: array[0..13] of Byte;
  end;
  TCounts = array[0..126] of TCount16;
  PCounts = ^TCounts;
var
  Parent: SCHLUSS.PChain364_13;
  R, C: Byte;
begin
  Parent := SCHLUSS.Proc13_2591(GFX.Proc6_1E62(Y, X));
  for R := Byte(Y) to Byte(GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6 + Y - 1) do
    for C := Byte(X) to Byte(GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8 + X - 1) do
    begin
      if MAP.MapTileMid^[R, C] = $0C then
      begin
        Dec(Parent^.F354);
        GFX.Proc6_1D10(R, C, $0C, 1);
      end;
      MAP.MapTileMid^[R, C] := $1F;
      GFX.Proc6_1D10(R, C, $1F, 0);
      MAP.G5510^[R, C] := Random(PCounts(MAP.Sel10Board)^[31].Count);
      MAP.G5514^[R, C] := Actor;
    end;
  DARSTELL.Proc10_21F9(Y, X,
    GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6,
    GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8);
  UEBERMAP.Proc23_1624(Y, X,
    GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6 + Y - 1,
    GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8 + X - 1,
    @SCHLUSS.PSlot13(MAP.G723A)^);
  Proc15_15D9(Byte(Y), Byte(X), Kind, Code);
end;
{$F+}

{ ADDRESS: MAIN 0x000f1d21 }
procedure Proc15_1D21;
type
  PByte = ^Byte;
  TWords = packed record Lo, Hi: Word; end;
  TInfo = packed record
    Opaque: array[0..11] of Byte;
    FC: Word;
    Rest: array[0..5] of Byte;
  end;
  TInfos = array[0..0] of TInfo;
  PInfos = ^TInfos;
var AmountWords:TWords absolute Amount;
begin
 if Kind=$0C then DATEN.Proc2_1129(X,Y) else Proc15_1B5E(Kind,X,Y,Actor,Code);
 Proc15_01E7(-Amount,Actor);
 if Actor=1 then
 begin
  GELD.Proc14_1419($67,-GFX.PRecE16(MAP.G736E)^[Kind].A,
    @GELD.PFar14L(MAP.G6F04)^);
  GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
  ANIM.Proc17_0153(X,Y,AmountWords.Hi,AmountWords.Lo);
 end;
 if (PInfos(MAP.G7372)^[Kind].FC=1) and (Actor=1) then
 begin
  { shortcut: BAUFEN widening disappears when its Kind formal is unified as Byte. }
  BAUFEN.Proc3_26B9(Kind,PByte(MAP.P6516)^);
  MAP.B5FBE:=$16;
  DATEN.Proc2_2C8B;
 end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f1de9 }
procedure Proc15_1DE9(P:Pointer);
type
 TNode=packed record B0:Byte;X,Y:SmallInt;F5:Word;Kind:Byte;Code:ShortInt;Next:Pointer;end;PNode=^TNode;
 TShape=packed record Count:SmallInt;Pad:array[0..3]of Byte;W6,W8,WA:SmallInt;Rest:array[0..3]of Byte;end;
 TShapes=array[0..0]of TShape;PShapes=^TShapes;
 PByte=^Byte;

var I,J,Variant:Byte;Reserved:array[0..4]of Byte;
begin
 with PNode(P)^ do
 begin
  if PShapes(MAP.Sel10Board)^[Kind].Count>1 then
   case Kind of
    $0C,0,$15:Variant:=
      Byte(LongInt(PShapes(MAP.Sel10Board)^[Kind].WA)*LongInt(Random(PShapes(MAP.Sel10Board)^[Kind].Count)));
    $3B:if MAP.MapTileA^[X,Y]=0 then Variant:=1 else Variant:=0;
    else Variant:=0;
   end
  else Variant:=0;
  for J:=Byte(Y) to Byte(PShapes(MAP.Sel10Board)^[Kind].W8+Y-1) do
   for I:=Byte(X) to Byte(PShapes(MAP.Sel10Board)^[Kind].W6+X-1) do
   begin
    GFX.Proc6_1D10(I,J,$1F,1);
    MAP.MapTileMid^[I,J]:=Kind;
    MAP.G5510^[I,J]:=Byte(Word(Variant+I-X)+Word(PShapes(MAP.Sel10Board)^[Kind].W6)*Word(J-Y));
   end;
  Proc15_0EDA(Byte(X),Byte(Y),Kind);
  DARSTELL.Proc10_21F9(X,Y,PShapes(MAP.Sel10Board)^[Kind].W6,PShapes(MAP.Sel10Board)^[Kind].W8);
  UEBERMAP.Proc23_1654(X,Y,PShapes(MAP.Sel10Board)^[Kind].W6,PShapes(MAP.Sel10Board)^[Kind].W8,@PByte(MAP.G723A)^);
  MENU.Proc16_0123;
 end;
end;
{$F+}

{ ADDRESS: MAIN 0x000f203d }
procedure Proc15_203D;
type
 TNode=packed record B0:Byte;X,Y:SmallInt;F5:Word;Kind:Byte;Code:ShortInt;Next:Pointer;end;PNode=^TNode;
 TPlayer=packed record Values:array[0..12]of LongInt;end;
 TPlayers=array[2..8]of TPlayer;PPlayers=^TPlayers;
 TMeta=packed record Pad:array[0..5]of Byte;S6:SmallInt;Rest:array[0..11]of Byte;end;
 TMetas=array[0..0]of TMeta;PMetas=^TMetas;
 TState=packed record Pad:array[0..$2F]of Byte;C:array[1..8]of Byte;Rest:array[0..79]of Byte;end;PState=^TState;
 TPlayerStorage=packed record Opaque:array[0..$1B]of Byte;Data:PPlayers;end;
 TKindFlags=packed record Opaque:array[0..$57]of Byte;Values:DataVal.TByteSet;end;
type TNotify=procedure(Y,X:SmallInt;Kind:Byte);
 TSoundSlot=packed record case Byte of 0:(Call:TNotify);1:(Code:Pointer);end;
var
 PlayerStorage:TPlayerStorage absolute MAP.Pad64F6;
 KindFlags:TKindFlags absolute DataVal.Data1400;
 Owner:Byte;Audio:TSoundSlot;
begin
 Proc15_1DE9(P);
 with PNode(P)^ do
 begin
  Owner:=MAP.G5514^[X,Y];
  if (Owner>=2) and (Owner<=DataVal.Data1400[$79]) then
   PlayerStorage.Data^[Owner].Values[Code]:=
      PlayerStorage.Data^[Owner].Values[Code]-LongInt(PMetas(MAP.G7372)^[Kind].S6);
  ANIM.Proc17_6BAC(Y,X,Kind);
  if Kind in[$6F..$7C] then
  begin
   { shortcut: use direct coordinate words when SOUND declarations are unified. }
   Audio.Code:=@SOUND.Proc20_02AD;
   Audio.Call(Y,X,Kind);
  end
  else if Kind in KindFlags.Values then
   PState(MAP.G6F24)^.C[Owner]:=Byte(GFX.Proc6_0F53(100,LongInt(PState(MAP.G6F24)^.C[Owner]+30)));
 end;
 SCHLUSS.Proc13_2153(P);
end;

{$F-}
{ ADDRESS: MAIN 0x000f2178 }
procedure Proc15_2178(R1,C1,R2,C2:SmallInt);
type
 TShape=packed record
  Pad:array[0..5]of Byte;W6,W8:SmallInt;Rest:array[0..5]of Byte;
 end;
 TShapes=array[0..126]of TShape;PShapes=^TShapes;
 TFlags=packed record Pad:array[0..$12]of Byte;Values:array[0..7]of Byte;end;
var
 C,R:SmallInt;P:SCHLUSS.PChain364_13;
 Flags:TFlags absolute MAP.Pad64F6;
begin
 P:=SCHLUSS.Proc13_2591(GFX.Proc6_1E62(R1,C1));
 if (MAP.Pad7044[$A]<>2) and (MAP.Pad7044[$A]<>3) then
  P^.F356:=P^.F356+GFX.Proc6_0F19(Abs(R1-R2),Abs(C1-C2))+1;
 for R:=SmallInt(GFX.Proc6_0F53(GFX.Proc6_0F19(0,GFX.Proc6_0F53(R1,R2)-5+1-4),250)) to
         SmallInt(GFX.Proc6_0F19(GFX.Proc6_0F53(250,GFX.Proc6_0F19(R1,R2)+5-1),0)) do
  for C:=SmallInt(GFX.Proc6_0F53(GFX.Proc6_0F19(0,GFX.Proc6_0F53(C1,C2)-5+1-4),250)) to
          SmallInt(GFX.Proc6_0F19(GFX.Proc6_0F53(250,GFX.Proc6_0F19(C1,C2)+5-1),0)) do
   if (MAP.MapTileMid^[R,C]<$7F) and (MAP.G5510^[R,C]=0) then
    Proc15_1A66(C,R,Flags.Values[GFX.Proc6_1706(R,C,
     PShapes(MAP.Sel10Board)^[MAP.MapTileMid^[R,C]].W6+R-1,
     PShapes(MAP.Sel10Board)^[MAP.MapTileMid^[R,C]].W8+C-1)]);
end;
{$F+}

{ ADDRESS: MAIN 0x000f2396 }
function Proc15_2396(C1,R1,C2,R2:SmallInt;var Point:TLinePoint15;Actor:Byte):Boolean;
type
 PByte=^Byte;
 TWords=packed record Lo,Hi:Word;end;
 TDraw=function(Actor,R1,C1,R2,C2:Byte;var R,C:Byte;var Count:LongInt):Boolean;
 TSlot=packed record case Byte of 0:(Call:TDraw);1:(Code:Pointer);end;
 TQuota=packed record Pad:array[0..3]of Byte;Rate:LongInt;end;
 TKindSet=packed record Pad:array[0..$6D]of Byte;Values:DataVal.TByteSet;end;
var R,C:Byte;Cost,Count:LongInt;Slot:TSlot;Words:TWords absolute Cost;
 Quota:TQuota absolute MAP.Pad64EA;
 SetKinds:TKindSet absolute DataVal.PadData1200_018A;
begin
 Proc15_2396:=False;
 Slot.Code:=@MENU.Proc16_3216;
 if GFX.Proc6_1FC2(C1,R1) and GFX.Proc6_1FC2(C2,R2) then
 begin
  if (Actor=1) and
   (Quota.Rate*GFX.Proc6_0F19(GFX.Proc6_0F19(C1,
     C2)-GFX.Proc6_0F53(C1,
     C2)+1,
     GFX.Proc6_0F19(R1,
     R2)-GFX.Proc6_0F53(R1,
     R2)+1)>Proc15_0191(1)) then
  begin GFX.Proc6_232D($E);MAP.G634C:=0;end
  else
   if Slot.Call(Actor,Byte(R1),Byte(C1),Byte(R2),Byte(C2),R,C,Count) then
   begin
    Proc15_2396:=True;
    Proc15_2178(R1,C1,R,C);
    UEBERMAP.Proc23_15F4(R1,C1,R,C,@PByte(MAP.G723A)^);
    DARSTELL.Proc10_264D(SmallInt(GFX.Proc6_0F53(R1,
     R)-1),
     SmallInt(GFX.Proc6_0F53(C1,
     C)-1),
     SmallInt(GFX.Proc6_0F19(R1,
     R)+1),
     SmallInt(GFX.Proc6_0F19(C1,
     C)+1));
    Cost:=Quota.Rate*Count;
    Proc15_01E7(-Cost,Actor);
    if Actor=1 then
    begin
     GELD.Proc14_1419($6A,-Cost,GELD.PFar14L(@PByte(MAP.G6F04)^));
     GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
     ANIM.Proc17_0153(C2,R2,Words.Hi,Words.Lo);
    end;
   end
   else if Actor=1 then
    if (MAP.MapTileMid^[R1,C1]<>$FF) and (MAP.MapTileMid^[R1,C1]<>$B) and (MAP.MapTileMid^[R1,C1]<>$34) then
     GFX.Proc6_235A(C1,R1)
    else if (MAP.MapTileA^[R1,
     C1]>=$37) and (MAP.MapTileA^[R1,
     C1]<=$5E) and not(MAP.MapTileA^[R1,
     C1] in SetKinds.Values) then
     GFX.Proc6_232D($1F);
  Point.X:=R;Point.Y:=C;
 end
 else MAP.G634C:=0;
end;

{$F-}
{ ADDRESS: MAIN 0x000f267e }
procedure Proc15_267E(A0, A1: Word);
type
  PItem = ^TItem;
  TItem = packed record
    F0, F1, F2: Byte;
    X, Y: Word;
    F7: Byte;
    Next: PItem;
    Opaque: array[0..10] of Byte;
    Slots: array[1..5] of GFX.TCoord6;
    Count: Byte;
  end;
  TTile = packed record
    Opaque: array[0..9] of Byte;
    ClassID: Word;
    Rest: array[0..7] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
var
  Head: PItem absolute MAP.W6F10;
  Current: PItem;
  I: Byte;
begin
  case PTiles(MAP.G7372)^[MAP.MapTileMid^[A1, A0]].ClassID of
    0, 1:
      begin
        Current := Head;
        while Current <> nil do
        begin
          with Current^ do
            if (X = A1) and (Y = A0) then
            begin
              { shortcut: use the record ABI when DATEN's declaration is unified. }
              for I := 1 to Count do
                with Slots[I] do
                  DATEN.Proc2_122F(Y, X);
              Current := nil;
            end
            else
              Current := Current^.Next;
        end;
      end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f273a }
procedure Proc15_273A(A0, A1: Word);
begin
  case MAP.MapTileMid^[A1, A0] of
    $1A, $0A, $1B, $6D: ANIM.Proc17_2D2A(A0, A1);
  end;
end;
{$F+}

{$F-}
{ Proc15_276F is defined in Proc15_280B below. }
{$F+}

{ ADDRESS: MAIN 0x000f280b }
procedure Proc15_280B(PackedPoint:Pointer;Actor:Byte);
type
 TPoint=TLinePoint15;
 TNativeCoord=GFX.TCoord6;PNativeCoord=^TNativeCoord;
 TWords=packed record Lo,Hi:Word;end;
 TMeta=packed record Count:SmallInt;Rest:array[0..17]of Byte;end;
 TMetas=array[0..0]of TMeta;PMetas=^TMetas;
 TNode=packed record B0:Byte;X,Y,Remaining:SmallInt;Kind,Code:Byte;Next:Pointer;end;
 PNode=^TNode;PByte=^Byte;
 TKindA=packed record Pad:array[0..$D]of Byte;Values:DataVal.TByteSet;end;
 TKindB=packed record Pad:array[0..$17]of Byte;Values:DataVal.TByteSet;end;
var
 Kind,I,J:Byte;Cost:LongInt;At:TPoint;C0,R0:SmallInt;First:TPoint;Node:PNode;Accum:LongInt;
 Pos:TPoint absolute PackedPoint;Here:TPoint absolute R0;
 CostWords:TWords absolute Cost;
 Rate:LongInt absolute MAP.Pad64EA;
 RateWords:TWords absolute Rate;
 SetA:TKindA absolute DataVal.Pair136A;
 SetB:TKindB absolute DataVal.Data1400;
{$F-}
{ ADDRESS: MAIN 0x000f276f }
procedure Proc15_276F(C,R:Word);
begin
 ANIM.Proc17_6975(C,R);Accum:=Accum+Rate;
 MAP.MapTileMid^[R,C]:=$FF;MAP.G5510^[R,C]:=0;MAP.MapTileA^[R,C]:=2;MAP.G5514^[R,C]:=0;MAP.G5518^[R,C]:=0;
 ANIM.Proc17_6C5A(C,R);
end;
{$F+}
begin
 if not GFX.Proc6_1FC2(Pos.Y,Pos.X) then
 begin if Actor=1 then GFX.Proc6_232D($18);end
 else
 begin
  Kind:=MAP.MapTileMid^[Pos.X,Pos.Y];
  if not(Kind in SetA.Values) then
  begin
   if (Actor<>0) and (MAP.G5514^[Pos.X,Pos.Y]<>Actor) then
   begin if Actor=1 then GFX.Proc6_232D($17);end
   else
    if Kind<>$1F then
    begin
     if Kind in SetB.Values then
     begin if Actor=1 then GFX.Proc6_232D($1D);end
     else
     begin
      Cost:=GFX.PRecE16(MAP.G736E)^[Kind].A div 20;
      if (Proc15_0191(Actor)<Cost) and (Actor=1) then
      begin GFX.Proc6_232D($E);end
      else
      begin
       Proc15_01E7(-Cost,Actor);
       if Actor=1 then
       begin GELD.Proc14_1419($6A,-Cost,GELD.PFar14L(@PByte(MAP.G6F04)^));
       GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
       end;
       
       GFX.Proc6_154C(Pos.Y,Pos.X,PNativeCoord(@At)^);
       if Actor=1 then ANIM.Proc17_0153(At.Y,At.X,CostWords.Hi,CostWords.Lo);
       Proc15_267E(At.Y,At.X);Proc15_273A(At.Y,At.X);ANIM.Proc17_6975(At.Y,At.X);
       Proc15_1684(Byte(At.X),Byte(At.Y),Kind);
       for I:=Byte(At.X) to Byte(GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6+At.X-1) do
        for J:=Byte(At.Y) to Byte(GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8+At.Y-1) do
        begin
         MAP.MapTileMid^[I,J]:=$FF;MAP.G5510^[I,J]:=0;MAP.Proc22_3199(I,J);MAP.G5514^[I,J]:=0;MAP.G5518^[I,J]:=0;
        end;
       DARSTELL.Proc10_21F9(At.X,At.Y,GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6,GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8);
       UEBERMAP.Proc23_1564(At.X,
       At.Y,
       GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6+At.X-1,
       GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8+At.Y-1,
       @PByte(MAP.G723A)^);
       
       ANIM.Proc17_6C5A(At.Y,At.X);
      end;
     end;
    end
    else
    begin
     Node:=PNode(Proc15_1995(Pos.Y,Pos.X));
     with Node^ do
     begin
      for R0:=X to GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6+X-1 do
       for C0:=Y to GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8+Y-1 do
       begin
        ANIM.Proc17_6975(C0,R0);MAP.MapTileMid^[R0,C0]:=$FF;MAP.G5510^[R0,C0]:=0;
        MAP.Proc22_3199(Byte(R0),Byte(C0));MAP.G5514^[R0,C0]:=0;MAP.G5518^[R0,C0]:=0;ANIM.Proc17_6C5A(C0,R0);
       end;
      Cost:=(-GFX.PRecE16(MAP.G736E)^[Kind].A*LongInt(Remaining)) div LongInt(PMetas(MAP.G7372)^[Kind].Count);
      Proc15_01E7(-Cost,Actor);
      if Actor=1 then
      begin
       GELD.Proc14_1419($6A,-Cost,GELD.PFar14L(@PByte(MAP.G6F04)^));GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
       ANIM.Proc17_0153(Y,X,CostWords.Hi,CostWords.Lo);
      end;
      DARSTELL.Proc10_264D(X,Y,GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6+X-1,GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8+Y-1);
      UEBERMAP.Proc23_1564(X,
       Y,
       GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W6+X-1,
       GFX.PTileTbl6(MAP.Sel10Board)^[Kind].W8+Y-1,
       @PByte(MAP.G723A)^);
       
     end;
     SCHLUSS.Proc13_2153(Node);
    end;
  end
  else
   if (MAP.MapTileA^[Pos.X,Pos.Y]>=$A) and (MAP.MapTileA^[Pos.X,Pos.Y]<=$3A) then
   begin
    if (Actor<>0) and (MAP.G5514^[Pos.X,Pos.Y]<>Actor) then
    begin if Actor=1 then GFX.Proc6_232D($17);end
    else
     if (Proc15_0191(Actor)<Rate) and (Actor=1) then
     begin GFX.Proc6_232D($E);end
     else
     begin
      Proc15_01E7(-Rate,Actor);ANIM.Proc17_6975(Pos.Y,Pos.X);
      if Actor=1 then
      begin
       GELD.Proc14_1419($6A,-Rate,GELD.PFar14L(@PByte(MAP.G6F04)^));GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
       ANIM.Proc17_0153(Pos.Y,Pos.X,RateWords.Hi,RateWords.Lo);
      end;
      MAP.G5514^[Pos.X,Pos.Y]:=0;
      if (MAP.MapTileA^[Pos.X,Pos.Y]>=$37) and (MAP.MapTileA^[Pos.X,Pos.Y]<=$3A) then
      begin
       MAP.MapTileMid^[Pos.X,Pos.Y]:=$FF;
       case MAP.MapTileA^[Pos.X,Pos.Y]-$37 of
        0:MAP.MapTileA^[Pos.X,Pos.Y]:=$3B;
        1:MAP.MapTileA^[Pos.X,Pos.Y]:=$3D;
        2:MAP.MapTileA^[Pos.X,Pos.Y]:=$3C;
        3:MAP.MapTileA^[Pos.X,Pos.Y]:=$3E;
       end;
      end
      else MAP.Proc22_3199(Byte(Pos.X),Byte(Pos.Y));
      MENU.Proc16_302A(Pos.X,Pos.Y);
      DARSTELL.Proc10_264D(Pos.X-1,Pos.Y-1,Pos.X+1,Pos.Y+1);
      UEBERMAP.Proc23_1594(Pos.X-1,Pos.Y-1,Pos.X+1,Pos.Y+1,@PByte(MAP.G723A)^);
      ANIM.Proc17_6C5A(Pos.Y,Pos.X);
     end;
   end
   else if (MAP.MapTileA^[Pos.X,Pos.Y]>=$5F) and (MAP.MapTileA^[Pos.X,Pos.Y]<=$64) then
   begin
    if (Actor<>0) and (MAP.G5514^[Pos.X,Pos.Y]<>Actor) then
    begin if Actor=1 then GFX.Proc6_232D($17);end
    else
    begin
     Accum:=0;Here:=Pos;First:=Pos;
     case MAP.G5510^[Pos.X,Pos.Y] of
      2,4:begin
       Dec(R0);
       while (MAP.MapTileA^[R0,C0]>=$5F) and (MAP.MapTileA^[R0,C0]<=$64) do
       begin Proc15_276F(C0,R0);First:=Here;Dec(R0);end;
      end;
      3,5:begin
       Inc(C0);
       while (MAP.MapTileA^[R0,C0]>=$5F) and (MAP.MapTileA^[R0,C0]<=$64) do
       begin Proc15_276F(C0,R0);First:=Here;Inc(C0);end;
      end;
     end;
     Here:=Pos;
     case MAP.G5510^[Pos.X,Pos.Y] of
      0,4:begin
       Inc(R0);
       while (MAP.MapTileA^[R0,C0]>=$5F) and (MAP.MapTileA^[R0,C0]<=$64) do
       begin Proc15_276F(C0,R0);Inc(R0);end;
       Dec(R0);
      end;
      1,5:begin
       Dec(C0);
       while (MAP.MapTileA^[R0,C0]>=$5F) and (MAP.MapTileA^[R0,C0]<=$64) do
       begin Proc15_276F(C0,R0);Dec(C0);end;
       Inc(C0);
      end;
     end;
     Proc15_276F(Pos.Y,Pos.X);MENU.Proc16_302A(First.X,First.Y);MENU.Proc16_302A(R0,C0);
     DARSTELL.Proc10_264D(SmallInt(GFX.Proc6_0F53(First.X,R0)-1),SmallInt(GFX.Proc6_0F53(First.Y,C0)-1),
      SmallInt(GFX.Proc6_0F19(First.X,R0)+1),SmallInt(GFX.Proc6_0F19(First.Y,C0)+1));
     UEBERMAP.Proc23_1594(SmallInt(GFX.Proc6_0F53(First.X,R0)-1),SmallInt(GFX.Proc6_0F53(First.Y,C0)-1),
      SmallInt(GFX.Proc6_0F19(First.X,R0)+1),SmallInt(GFX.Proc6_0F19(First.Y,C0)+1),@PByte(MAP.G723A)^);
    end;
   end
   else if Actor=1 then GFX.Proc6_232D($18);
 end;
end;

{ ADDRESS: MAIN 0x000f3271 }
procedure Proc15_3271;
type
  TParameters = packed record
    Opaque: array[0..11] of Byte;
    Limit, Rate, Funds: LongInt;
  end;
  TBalances = array[1..8] of LongInt;
  TFlags = array[1..8] of Byte;
var
  Parameters: TParameters absolute MAP.Pad64C2;
  Balances: TBalances absolute MAP.Pad6F30;
  Flags: TFlags absolute MAP.G6F28;
  Mode: Word absolute DataVal.Data0000_008C;
  I:Word;
begin
 for I:=2 to 8 do
 begin
  Balances[I]:=Parameters.Funds;
  Proc15_0466(Parameters.Funds,Byte(I));
 end;
 case Mode of
  0:begin
   Parameters.Limit:=Parameters.Limit*2;
   Parameters.Funds:=Parameters.Limit div 2;
   DataVal.Pair0060[5]:=0;
   DataVal.PadData1200_00CA[$72]:=1;
  end;
  1:begin
   Parameters.Limit:=Parameters.Limit;
   Parameters.Funds:=Parameters.Limit div 2;
   DataVal.Pair0060[5]:=1;
   DataVal.PadData1200_00CA[$72]:=0;
  end;
  2:begin
   Parameters.Limit:=Parameters.Limit div 2;
   Parameters.Funds:=Parameters.Limit div 2;
   DataVal.Pair0060[5]:=1;
   DataVal.PadData1200_00CA[$72]:=0;
  end;
 end;
 Balances[1]:=Parameters.Funds;
 Proc15_0466(Parameters.Funds,1);
 for I:=1 to 8 do
 begin
  Proc15_0172(0,Byte(I));
  Flags[I]:=0;
 end;
 Proc15_075F;
 SCHLUSS.Proc13_19D0;
 SCHLUSS.Proc13_19AC;
 SCHLUSS.Proc13_19BE;
 SCHLUSS.Proc13_2BBA;
 Proc15_08B2;
 Proc15_0918;
end;

{ ADDRESS: MAIN 0x000f33c6 }
procedure Proc15_33C6;
begin
  Proc15_09E1;
  Proc15_0903;
  Proc13_2CE9;
  Proc13_24BD;
  Proc13_2435;
  Proc13_2479;
end;

{ ADDRESS: MAIN 0x000f33e5 }
procedure Proc15_33E5;
type
  PBinaryFile = ^File;
  PByte = ^Byte;
  TSlot = packed record
    Opaque: Word;
    Data: Pointer;
  end;
var
  Slot: TSlot absolute MAP.Pad1786;
{$I-}
begin
 BlockWrite(PBinaryFile(P)^,PByte(Slot.Data)^,411);
 BlockWrite(PBinaryFile(P)^,PByte(MAP.G6F24)^,136);
 BlockWrite(PBinaryFile(P)^,MAP.G6F28,8);
 BlockWrite(PBinaryFile(P)^,MAP.Pad6F30[0],32);
 BlockWrite(PBinaryFile(P)^,MAP.Pad6F30[$20],32);
 BlockWrite(PBinaryFile(P)^,MAP.Pad6F30[$40],32);
 BlockWrite(PBinaryFile(P)^,MAP.Pad6F30[$60],32);
 BlockWrite(PBinaryFile(P)^,MAP.Pad6F30[$80],2);
 BlockWrite(PBinaryFile(P)^,MAP.Pad6F30[$82],2);
end;
{$I+}

{ ADDRESS: MAIN 0x000f34ad }
procedure Proc15_34AD;
type
  PBinaryFile = ^File;
  PByte = ^Byte;
  TSlot = packed record
    Opaque: Word;
    Data: Pointer;
  end;
var
  Slot: TSlot absolute MAP.Pad1786;
{$I-}
begin
 BlockRead(PBinaryFile(P)^,PByte(Slot.Data)^,411);
 BlockRead(PBinaryFile(P)^,PByte(MAP.G6F24)^,136);
 BlockRead(PBinaryFile(P)^,MAP.G6F28,8);
 BlockRead(PBinaryFile(P)^,MAP.Pad6F30[0],32);
 BlockRead(PBinaryFile(P)^,MAP.Pad6F30[$20],32);
 BlockRead(PBinaryFile(P)^,MAP.Pad6F30[$40],32);
 BlockRead(PBinaryFile(P)^,MAP.Pad6F30[$60],32);
 BlockRead(PBinaryFile(P)^,MAP.Pad6F30[$80],2);
 BlockRead(PBinaryFile(P)^,MAP.Pad6F30[$82],2);
end;
{$I+}

procedure Stub124E(A, B, C: Byte);
begin
end;
{ Synthetic CallersInit15 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
