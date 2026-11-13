unit GFX;
{ Reconstructed scaffold, holiday.exe code segment 6 (16269 bytes).
  This is form unit for TCreditform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TCreditform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  PByte6 = ^Byte;
  PPByte6 = ^PByte6;
  TFlag6 = packed record
    Byte0: Byte;
  end;
  TThree6 = packed record
    B0: PChar;
    B1: PChar;
    B2: PChar;
  end;
  PThree6 = ^TThree6;
  TSlot15_6 = String[15];
  TStrings15_6 = array[1..12] of TSlot15_6;
  PStrings15_6 = ^TStrings15_6;
  TMessageSlots6 = array[1..31] of String;
  PMessageSlots6 = ^TMessageSlots6;
  { The cursor record the three field getters 0382/0397/03AC read: +4 and +5
    are the two Byte counters 0x00EB advances, +6 the Word page they report. }
  TCur6 = packed record
    B0, B1, B2, B3: Byte;
    B4, B5: Byte;
    W6: Word;
  end;
  PCur6 = ^TCur6;
  TThree6Ptr = packed record
    P0, P1, P2: Pointer;
  end;
  PThree6Ptr = ^TThree6Ptr;
  { Proc6_154C indexes a 16-byte stride record whose +6 and +6+4 fields are
    Words: neither DARSTELL's TRow16 (Bytes there) nor MAP's TCell22 fits, so
    GFX keeps its own; the Words are Integer because the body divides by them
    signed (cdq/idiv, not xor dx,dx/div). }
  TSel6 = packed record
    B0, B1, B2, B3, B4, B5: Byte;
    W6: Integer;
    B8, B9: Byte;
    W0A: Integer;
    BC, BD, BE, BF: Byte;
  end;
  TSelArr6 = array[0..255] of TSel6;
  PSel6 = ^TSelArr6;
  { The two-Word record Proc6_154C writes through its var parameter: same shape
    as MAP's TCell22, kept local so the interface needs no new uses edge. }
  TCoord6 = packed record
    X: Word;
    Y: Word;
  end;
  { The cell Proc6_0263 walks: Ptr at +0 is loaded with les di, and B4/B5/W6
    sit at +4/+5/+6 exactly as in TCur6. The grid is 16-byte stride: the
    element size is what shl ax,4 scales by, TCell6 fills the first 8 bytes,
    and the second 8 are never touched by Proc6_0263 or Proc6_0000d. }
  TCell6 = packed record
    Ptr: Pointer;
    B4, B5: Byte;
    W6: Word;
  end;
  { What keeps a computed far pointer in es:di so it pushes es then di: an
    index on a pointer-to-grid yields the address (les di, es:[di], add di,
    ax), where PChar arithmetic over a Pointer field moved the value through
    ax:dx and pushed dx then ax instead. }
  TCell16 = array[0..15] of Byte;
  TCell16Grid = array[0..0] of TCell16;
  PCell16Grid = ^TCell16Grid;
  { Byte-extent views for embedded credit controls. The published callbacks
    use OPTION.PDispatch for the native near VMT pointer at +9. }
  TDisp1C = packed record
    Pad: array[0..$1B] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp1C = ^TDisp1C;
  TDisp20 = packed record
    Pad: array[0..$1F] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp20 = ^TDisp20;
  TThing6 = packed record
    Pad: array[0..1] of Byte;
  end;
  PThing6 = ^TThing6;
  TItem1C = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp1C;
    Rest: array[0..264] of Byte;
  end;
  TItem20 = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp20;
    Rest: array[0..264] of Byte;
  end;
  TOut6A = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: PThing6;
    Pad180: array[0..$B] of Byte;
    Sub1: TItem1C;
    Sub2: TItem1C;
  end;
  POut6A = ^TOut6A;
  TOut6B = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: PThing6;
    Pad180: array[0..$B] of Byte;
    Sub1: TItem20;
    Sub2: TItem20;
  end;
  POut6B = ^TOut6B;
  PPtr6 = ^Pointer;
  { The 16-byte tile shape record behind the 0x54f2 table Sel10Board
    points at: W6 and W8 are Integers at +6 and +8, and Delphi 1 packs
    without word alignment, so the six-byte pad in front lands the fields
    (Pad[0..4] measured at +5/+7 with imul 0x12 stride, tag seg6dc6h). }
  TTileTbl6 = packed record
    Pad0: array[0..5] of Byte;
    W6, W8: Integer;
    Rest: array[0..5] of Byte;
  end;
  TTileTblArr6 = array[0..0] of TTileTbl6;
  PTileTbl6 = ^TTileTblArr6;
  { The 20-byte tile record behind MAP.G7372, TRec736E's shape:
    127 records, WE at +0xe and W10 at +0x10 for the two
    Proc6_04E3 dispatches, W12 at +0x12 for the 1DC6/1D10 pair. }
  TTileRec6 = packed record
    Pad0: array[0..$d] of Byte;
    WE, W10: Word;
    W12: Integer;
  end;
  TTileRecArr6 = array[0..0] of TTileRec6;
  PTileRec6 = ^TTileRecArr6;
  { The 16-byte record behind MAP.G736E: Proc6_04E3 reads and writes
    the LongInt at +0 through its var parameter, shl ax,4 stride.
    Layout copies key21 TRec736E (A, gap, C, gap). }
  TRecE16 = packed record
    A: LongInt;
    Gap4: array[0..3] of Byte;
    C: LongInt;
    GapC: array[0..3] of Byte;
  end;
  TRecE16Arr = array[0..0] of TRecE16;
  PRecE16 = ^TRecE16Arr;
  { The native object has eight data bytes followed by its constructor VMT word. }
  TCell6G = object
    Grid: PStrings15_6;
    B4, B5: Byte;
    W6: Word;
    constructor Proc6_000D;
  end;
  PCell6G = ^TCell6G;
  TPair2 = packed record
    X, Y: Integer;
  end;
  TThingQ = packed record
    Pad: array[0..3] of Byte;
  end;
  PThingQ = ^TThingQ;
  TCharWq = array[0..0] of Byte;
  PCharWq = ^TCharWq;
  TNameMap6 = array[0..11] of ShortInt;
const
  NameMap6: TNameMap6 = (2, 0, 0, 1, 3, 4, 5, 10, 2, 6, 6, 0);
function Proc6_0AF2(var Buf: PChar; Ch: Char): Byte;
function Proc6_0CAF(S: PThree6; C1, C2, C3: Word): Byte;
function Proc6_0EE7(A: LongInt): LongInt;
function Proc6_0F19(A, B: LongInt): LongInt;
function Proc6_0F53(A, B: LongInt): LongInt;
function Proc6_0FB2(A, B: LongInt): LongInt;
function Proc6_1517(A, B, AMin, BMin, AMax, BMax: Integer): Boolean;
function Proc6_1E62(Row, Col: SmallInt): Word;
function Proc6_1F93(A, B: Integer): Boolean;
function Proc6_1FC2(A0, A1: Word): Boolean;
procedure Clear6(P: PPByte6);
procedure Far0468;
procedure Far15CDB(A0, A1, A2: string);
procedure Far625;
procedure Far6AC(A0: string);
function FarB47(A0: string): Boolean;
procedure FarA31(A0, A1: string; A2: Word);
procedure Far8EF;
procedure Far15E7E(A0: string; A1: Pointer; A2: Word);
procedure Far70B(A0: string);
procedure Far0093;
procedure Proc6_00EB(var P: TCur6);
procedure Proc6_0148(var A0: Pointer; var A1: TCell6);
procedure Proc6_3F80(A0: Pointer; A1: PByte6; A2: Pointer);
procedure Far15E7D(A0, A1: string; A2: Word);
procedure Far15E7C(var A0; A1: Word);
procedure Far164C(A0: string);
procedure Far164CP(A0: Pointer);
procedure Far164C0;
procedure Far764(A0: Pointer; A1: LongInt);
procedure Far15E7(A0, A1: Pointer; A2: Word);
function Proc6_0263(Limit: LongInt; var Obj: TCell6): String;
procedure Far15E7B(var A0, A1; A2: Word);
procedure Far16E9(A0: string; A1: Char);
procedure Far1716A(A0, A1: string; A2, A3: Word);
procedure Far1716B(A0: string; A1, A2: Word);
function Proc6_0FDD(S: String): String;
function Proc6_02EF(A: LongInt; var P: TCur6): String;
function Proc6_032C(var P: TCell6): String;
function Proc6_0357(var P: TCur6): String;
function Proc6_0382(P: PCur6): Byte;
function Proc6_0397(P: PCur6): Byte;
function Proc6_03AC(P: PCur6): Word;
procedure Proc6_03C1(var F: File; var P: TCur6);
procedure Proc6_0413(var F: File; var P: TCur6);
function Proc6_0465(N: Byte): String;
function Proc6_04E3(A0, A1: Integer; A2, A3: Byte; var A4: LongInt): Word;
procedure Proc6_0AD2(var P: PByte6);
function Proc6_0B3D(var P: PByte6; N: Byte): Byte;
function Proc6_0B76(var P: PByte6; N: Byte): Byte;
function Proc6_0C01(P: PPByte6): Byte;
procedure Proc6_0C18(P: PPByte6);
procedure Proc6_0C29(var P: PByte6);
procedure Proc6_0C42(var F: File; var P: PByte6);
procedure Proc6_0C62(var F: File; var P: PByte6);
procedure Proc6_0C82(var P: TThree6);
function Proc6_0D20(var P: TThree6; N: Byte; var R: TCoord6): Byte;
function Proc6_0D71(var P: TThree6; N: Byte): Byte;
function Proc6_0DCB(R: PThree6Ptr): Byte;
procedure Proc6_0E15(R: PThree6Ptr);
procedure Proc6_0E42(var P: TThree6);
procedure Proc6_0E6F(var F: File; var P: TThree6);
procedure Proc6_0EAB(var F: File; var P: TThree6);
function Proc6_0F8D(A: LongInt): LongInt;
function Proc6_11A0(Value: LongInt): string;
function Proc6_13DA(Value: LongInt): String;
procedure Proc6_1418;
procedure Proc6_154C(A0, A1: Integer; var P: TCoord6);
function Proc6_16A2(A0, A1, A2: Integer): Byte;
function Proc6_1706(A0, A1, A2, A3: Integer): Word;
function Proc6_180D(Row, Col: Integer): Byte;
procedure Proc6_185D(A0, A1: Integer; A2, A3: LongInt; A4: Byte);
procedure Proc6_1D10(A0, A1: Integer; A2, A3: Byte);
procedure Proc6_1DAA(A0, A1: Integer; A2: LongInt);
procedure Proc6_1DC6(A0, A1: Integer; A2, A3: Byte);
function Proc6_1FDB(A0, A1: SmallInt): Byte;
function Proc6_208D(A0, A1: SmallInt): Byte;
procedure Proc6_213F(A0, A1: Word);
procedure Proc6_21A8(A0, A1: Word);
procedure Proc6_2211(S: String);
procedure Proc6_228D(S: String);
procedure Proc6_22DE(S: String);
procedure Proc6_232D(A0: Word);
procedure Proc6_235A(A0, A1: Word);
procedure Proc6_23D3(A0: Pointer; A1: Word; A2, A3, A4: Integer; A5: Byte; A6: Word; A7: string);
procedure Proc6_2B19;
procedure Proc6_2B7E;
procedure Proc6_2BAE(var F: File);
procedure Proc6_2BC5(var F: File);
procedure Far19C(A0: Pointer; A1: Word);
procedure Proc6_38A3;
procedure Proc6_38DA;
procedure Far1E21;
procedure Far3C01(var A0);
procedure Far064A;
procedure Far2F5E;
procedure Far3EA6;
procedure Far0765;
procedure Far1E9B;
procedure Far2577;
procedure Far3F02;
procedure Far3CEC(var A0);
procedure Proc6_390E;
procedure Proc6_3932;
procedure Proc6_3974;
procedure Proc6_3C0F(A0, A1: Word);
procedure Proc6_3C42(P: Pointer);
procedure Proc6_3E6F(P: Pointer);
procedure SetTwo6(A: Pointer; var P: TFlag6);
procedure SetTwo6B(A: Pointer; var P: TFlag6);
var
  MonateText6: string;


type
  TCreditform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..567] of Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

implementation

uses THINTERG, TDUMMYFO, ABRECHNE, DATEN, BAUFEN, DATWIN, AUKTION, KOMPASS, HIGHSCOR, HAUS,
  DARSTELL, GELD, SEG15, ANIM, SOUND, BAUEN, MAP, UEBERMAP, SEG24, DataVal, OPTION, WinProcs,
  WinTypes;

{ ADDRESS: MAIN 0x00060af2 }
function Proc6_0AF2(var Buf: PChar; Ch: Char): Byte;
begin
  if Ord(Buf[0]) < $FE then
  begin
    Inc(Buf[0]);
    Buf[Ord(Buf[0])] := Ch;
    Proc6_0AF2 := Ord(Buf[0]);
  end
  else
    Proc6_0AF2 := $FF;
end;

{ ADDRESS: MAIN 0x00060caf }
function Proc6_0CAF(S: PThree6; C1, C2, C3: Word): Byte;
var
  R: Byte;
begin
  if Proc6_1FC2(C1, C2) then
  begin
    R := Proc6_0AF2(S^.B0, Chr(C3));
    if (R <> $FF) and (Proc6_0AF2(S^.B1, Chr(C2)) = R)
      and (Proc6_0AF2(S^.B2, Chr(C1)) = R) then
      Proc6_0CAF := R
    else
      Proc6_0CAF := $FF;
  end
  else
    Proc6_0CAF := $FF;
end;

{ ADDRESS: MAIN 0x00060ee7 }
function Proc6_0EE7(A: LongInt): LongInt;
begin
  if A > 0 then
    Proc6_0EE7 := A
  else
    Proc6_0EE7 := 0;
end;

{ ADDRESS: MAIN 0x00060f19 }
function Proc6_0F19(A, B: LongInt): LongInt;
begin
  if A > B then
    Proc6_0F19 := A
  else
    Proc6_0F19 := B;
end;

{ ADDRESS: MAIN 0x00060f53 }
function Proc6_0F53(A, B: LongInt): LongInt;
begin
  if A < B then
    Proc6_0F53 := A
  else
    Proc6_0F53 := B;
end;

{ ADDRESS: MAIN 0x00060fb2 }
function Proc6_0FB2(A, B: LongInt): LongInt;
begin
  Proc6_0FB2 := Abs(A - B);
end;

{ ADDRESS: MAIN 0x00061517 }
function Proc6_1517(A, B, AMin, BMin, AMax, BMax: Integer): Boolean;
begin
  if (A >= AMin) and (A <= AMax) and (B >= BMin) and (B <= BMax) then
    Proc6_1517 := True
  else
    Proc6_1517 := False;
end;

{ ADDRESS: MAIN 0x00061e62 }
function Proc6_1E62(Row, Col: SmallInt): Word;
begin
  if (Row < 0) or (Row > $fa) or (Col < 0) or (Col > $fa) then
    Proc6_1E62 := 0
  else if HalfMap^[Row div 2, Col] > 0 then
    Proc6_1E62 := HalfMap^[Row div 2, Col]
  else
  begin
    case MapTileC^[Row, Col] of
      0: Proc6_1E62 := HalfMap^[(Row - 1) div 2, Col];
      1: Proc6_1E62 := HalfMap^[Row div 2, Col + 1];
      2: Proc6_1E62 := HalfMap^[(Row + 1) div 2, Col];
      3: Proc6_1E62 := HalfMap^[Row div 2, Col - 1];
    else
      Proc6_1E62 := 0;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00061f93 }
function Proc6_1F93(A, B: Integer): Boolean;
begin
  if (A < 0) or (A > $FA) or (B < 0) or (B > $FA) then
    Proc6_1F93 := False
  else
    Proc6_1F93 := True;
end;

{ ADDRESS: MAIN 0x00061fc2 }
function Proc6_1FC2(A0, A1: Word): Boolean;
begin
  Proc6_1FC2 := Proc6_1F93(Integer(A1), Integer(A0));
end;

procedure Clear6(P: PPByte6);
begin
  P^^ := 0;
end;

{$I-}
{ ADDRESS: MAIN 0x0006000d }
constructor TCell6G.Proc6_000D;
type PString6 = ^String;
var I: Byte; F: Text; S: String;
begin
  GetMem(Grid, $C0);
  Assign(F, PString6(@MAP.AuktionTxt)^ + 'Monate.txt');
  Reset(F);
  for I := 1 to 12 do
    if not Eof(F) then
    begin
      ReadLn(F, S);
      Grid^[I] := S;
    end
    else
      Halt(0);
  Close(F);
  B4 := 1;
  B5 := 1;
  W6 := $7CC;
end;
{$I+}

procedure Far0468;
begin
end;

procedure Far15CDB(A0, A1, A2: string);
begin
end;

procedure Far625;
begin
end;

procedure Far6AC(A0: string);
begin
end;

function FarB47(A0: string): Boolean;
begin
  FarB47 := True;
end;

procedure FarA31(A0, A1: string; A2: Word);
begin
end;

procedure Far8EF;
begin
end;

procedure Far15E7E(A0: string; A1: Pointer; A2: Word);
begin
end;

procedure Far70B(A0: string);
begin
end;

procedure Far0093;
begin
end;

{ ADDRESS: MAIN 0x000600eb }
procedure Proc6_00EB(var P: TCur6);
begin
  Inc(P.B4);
  if Data1600[(P.W6 mod 4) * 12 + P.B5] < P.B4 then begin
    P.B4 := 1;
    Inc(P.B5);
    if P.B5 > $C then begin
      Inc(P.W6);
      P.B5 := 1;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00060148 }
procedure Proc6_0148(var A0: Pointer; var A1: TCell6);
const
  C138 = 'st';
  C13B = 'nd';
  C13E = 'rd';
  C141 = 'th';
  C144 = '.';
  C146 = ' ';
var
  L4: string[3];
  S104: string;
  S204: string;
begin
  case MAP.Pad64BE[0] of
    1, 2:
      begin
        case A1.B4 of
          1, $15, $1F:
            Far15E7D(C138, L4, 3);
          2, $16:
            Far15E7D(C13B, L4, 3);
          3, $17:
            Far15E7D(C13E, L4, 3);
        else
          Far15E7D(C141, L4, 3);
        end;
      end;
    0:
      Far15E7D(C144, L4, 3);
    3:
      L4 := '';
  end;
  Far764(@S104, A1.B4);
  Far164C(L4);
  Far164C(C146);
  Far164CP(PChar(@PCell16Grid(A1.Ptr)^[A1.B5]) - 16);
  Far164C(C146);
  Far764(@S204, A1.W6);
  Far164C0;
  Far15E7C(A0, $FF);
end;

procedure Proc6_3F80(A0: Pointer; A1: PByte6; A2: Pointer);
begin
  A1^ := 2;
end;

procedure Far15E7D(A0, A1: string; A2: Word);
begin
end;

procedure Far15E7C(var A0; A1: Word);
begin
end;

procedure Far164C(A0: string);
begin
end;

procedure Far164CP(A0: Pointer);
begin
end;

procedure Far164C0;
begin
end;

procedure Far764(A0: Pointer; A1: LongInt);
begin
end;

procedure Far15E7(A0, A1: Pointer; A2: Word);
begin
end;

{ ADDRESS: MAIN 0x00060263 }
function Proc6_0263(Limit: LongInt; var Obj: TCell6): String;
begin
  if (Obj.W6 - $7CC) * 12 + Obj.B5 > Limit then
    Proc6_0263 := PStrings15_6(Obj.Ptr)^[((Obj.B5 + $1D4BF - Limit) mod 12) + 1]
  else
    Proc6_0263 := PStrings15_6(Obj.Ptr)^[1];
end;

procedure Far15E7B(var A0, A1; A2: Word);
begin
end;

procedure Far16E9(A0: string; A1: Char);
begin
end;

procedure Far1716A(A0, A1: string; A2, A3: Word);
begin
end;

procedure Far1716B(A0: string; A1, A2: Word);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x0006108b }
function Proc6_0108B(S: String): String;
var
  I, Sign: Integer;
  DecimalSep, GroupSep: Char;
begin
  case MAP.Pad64BE[0] of
    0: begin DecimalSep := ','; GroupSep := '.'; end;
    3: begin DecimalSep := '.'; GroupSep := '_'; end;
  else
    DecimalSep := '.'; GroupSep := ',';
  end;
  if S[1] = '-' then Sign := 1 else Sign := 0;
  while Length(S) - Sign < 3 do
    Insert('0', S, Sign + 1);
  I := Length(S) - 1;
  Insert(DecimalSep, S, I);
  I := I - 5;
  while Sign + 2 <= I do
  begin
    Insert(GroupSep, S, I);
    I := I - 3;
  end;
  Proc6_0108B := S;
end;
{$F+}

{ ADDRESS: MAIN 0x00060fdd }
function Proc6_0FDD(S: String): String;
var
  I, Sign: Integer;
  GroupSep: Char;
begin
  case MAP.Pad64BE[0] of
    0: GroupSep := '.';
    3: GroupSep := '_';
  else
    GroupSep := ',';
  end;
  I := Length(S) - 2;
  if S[1] = '-' then Sign := 1 else Sign := 0;
  while Sign + 2 <= I do
  begin
    Insert(GroupSep, S, I);
    I := I - 3;
  end;
  Proc6_0FDD := S;
end;

{ ADDRESS: MAIN 0x000602ef }
function Proc6_02EF;
begin
  Proc6_02EF := IntToStr(Proc6_0F19($7CC, P.W6 - A));
end;

{ ADDRESS: MAIN 0x0006032c }
function Proc6_032C;
begin
  Proc6_032C := PStrings15_6(P.Ptr)^[P.B5];
end;

{ ADDRESS: MAIN 0x00060357 }
function Proc6_0357;
begin
  Proc6_0357 := IntToStr(P.W6);
end;

{ ADDRESS: MAIN 0x00060382 }
function Proc6_0382(P: PCur6): Byte;
begin
  Proc6_0382 := P^.B4;
end;

{ ADDRESS: MAIN 0x00060397 }
function Proc6_0397(P: PCur6): Byte;
begin
  Proc6_0397 := P^.B5;
end;

{ ADDRESS: MAIN 0x000603ac }
function Proc6_03AC(P: PCur6): Word;
begin
  Proc6_03AC := P^.W6;
end;

{ ADDRESS: MAIN 0x000603c1 }
procedure Proc6_03C1;
begin
  {$I-}
  BlockWrite(F, P.B4, 1);
  BlockWrite(F, P.B5, 1);
  BlockWrite(F, P.W6, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060413 }
procedure Proc6_0413;
begin
  {$I-}
  BlockRead(F, P.B4, 1);
  BlockRead(F, P.B5, 1);
  BlockRead(F, P.W6, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060465 }
function Proc6_0465(N: Byte): String;
type
  TNameSlots6 = array[0..7] of String[25];
  PNameSlots6 = ^TNameSlots6;
begin
  if (N >= 2) and (N <> 7) and (N <= 11) then
    if N <= 10 then
      Proc6_0465 := PNameSlots6(PPtr6(@MAP.Pad65E8[16])^)^[NameMap6[N]]
    else
      Proc6_0465 := PNameSlots6(PPtr6(@MAP.Pad65E8[16])^)^[7];
end;

{ ADDRESS: MAIN 0x000604e3 }
function Proc6_04E3(A0, A1: Integer; A2, A3: Byte; var A4: LongInt): Word;
label LoopRow, LoopCol, NextRow, ContinueCol, Join, FDBCheck, Done;
var
  Row, Col: SmallInt;
  Check1: Byte;
  Flag: Word;
begin
  Flag := 0;
  if (A0 < 0) or (A1 < 0) or (PTileTbl6(MAP.Sel10Board)^[A2].W6 + A0 - 1 > $FA)
     or (PTileTbl6(MAP.Sel10Board)^[A2].W8 + A1 - 1 > $FA) then
  begin
    Flag := $16;
    goto Done;
  end;
  A4 := PRecE16(MAP.G736E)^[A2].A;
  if Proc15_0191(A3) < A4 then
    if A3 = 1 then
    begin
      Flag := $e;
      goto Done;
    end;
  Check1 := Proc6_1FDB(A0, A1);
  Row := A1;
LoopRow:
  if PTileTbl6(MAP.Sel10Board)^[A2].W8 + A1 - 1 < Row then goto Done;
  if Flag <> 0 then goto Done;
  Col := A0;
LoopCol:
  if PTileTbl6(MAP.Sel10Board)^[A2].W6 + A0 - 1 < Col then goto NextRow;
  if Flag <> 0 then goto NextRow;
  if Proc6_1FDB(Col, Row) > Proc6_208D(Col, Row) then
  begin
    if (PTileRec6(MAP.G7372)^[A2].WE = 2) and (A2 <> $C) then
    begin
      A4 := A4 + PLong22(@MAP.Pad64F6)^;
      if Proc15_0191(A3) < A4 then
        if A3 = 1 then
          Flag := $e;
    end;
  end;
  if Flag <> 0 then goto Join;
  if (MAP.MapTileA^[Col, Row] >= $A) and (MAP.MapTileA^[Col, Row] < $37) then
            begin
              Flag := $2;
              goto Join;
            end;
            if (MAP.MapTileA^[Col, Row] >= $37) and (MAP.MapTileA^[Col, Row] <= $3A) then
            begin
              Flag := $F;
              goto Join;
            end;
            if MAP.MapTileA^[Col, Row] > $3A then
            begin
              Flag := $10;
              goto Join;
            end;
            if (MAP.MapTileMid^[Col, Row] <> $FF) and (MAP.MapTileMid^[Col, Row] <> $C) then
            begin
              Flag := $1;
              MAP.W64BA := Col;
              MAP.W64BC := Row;
              goto Join;
  if Proc6_1FDB(Col, Row) <> Check1 then
  begin
    Flag := $C;
    goto Join;
  end;
            end;
  case PTileRec6(MAP.G7372)^[A2].WE of
              0: if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
              1: if MAP.MapTileA^[Col, Row] <> 1 then Flag := $12;
              2: if MAP.MapTileA^[Col, Row] = 2 then Flag := $0B;
              3: if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
              4: if Col = A0 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
              5: if Row = A1 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
              6: if Col = A0 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
              7: if Row = A1 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
            end;
  Join:
  if Flag <> 0 then goto ContinueCol;
  case PTileRec6(MAP.G7372)^[A2].W10 of
                0: if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                1: if (MAP.MapTileC^[Col, Row] >= 8) and (MAP.MapTileC^[Col, Row] <= $B) then Flag := $A;
                2: if (MAP.MapTileC^[Col, Row] < 0) or (MAP.MapTileC^[Col, Row] > 3) then Flag := $15;
                4: if Col = A0 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                   end
                   else if MAP.MapTileC^[Col, Row] <> 0 then Flag := $15;
                5: if Row = A1 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> 1 then Flag := $15;
                   end
                   else if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                6: if Col = A0 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> 2 then Flag := $15;
                   end
                   else if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                7: if Row = A1 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                   end
                   else if MAP.MapTileC^[Col, Row] <> 3 then Flag := $15;
                8: if MAP.MapTileMid^[Col, Row] = $C then Flag := $1B;
              end;
ContinueCol:
  Inc(Col);
  goto LoopCol;
NextRow:
  Inc(Row);
  goto LoopRow;
Done:
  Proc6_04E3 := Flag;
end;


{ ADDRESS: MAIN 0x00060ad2 }
procedure Proc6_0AD2;
begin
  GetMem(P, $100);
  P^ := 0;
end;

{ ADDRESS: MAIN 0x00060b3d }
function Proc6_0B3D(var P: PByte6; N: Byte): Byte;
begin
  if (Proc6_0C01(@P) >= N) and (N > 0) then
    Proc6_0B3D := Ord(PChar(P)[N])
  else
    Proc6_0B3D := $FF;
end;

{ ADDRESS: MAIN 0x00060b76 }
function Proc6_0B76;
var I: Byte;
begin
  if (Proc6_0C01(@P) >= N) and (N > 0) then
  begin
    Proc6_0B76 := Ord(PChar(P)[N]);
    for I := N to Proc6_0C01(@P) - 1 do
      PChar(P)[I] := PChar(P)[I + 1];
    Dec(P^);
  end
  else
    Proc6_0B76 := $FF;
end;

{ ADDRESS: MAIN 0x00060c01 }
function Proc6_0C01(P: PPByte6): Byte;
begin
  Proc6_0C01 := P^^;
end;

{ ADDRESS: MAIN 0x00060c18 }
procedure Proc6_0C18(P: PPByte6);
begin
  P^^ := 0;
end;

{ ADDRESS: MAIN 0x00060c29 }
procedure Proc6_0C29;
begin
  FreeMem(P, $100);
end;

{ ADDRESS: MAIN 0x00060c42 }
procedure Proc6_0C42;
begin
  {$I-}
  BlockWrite(F, P^, $100);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060c62 }
procedure Proc6_0C62;
begin
  {$I-}
  BlockRead(F, P^, $100);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060c82 }
procedure Proc6_0C82;
begin
  Proc6_0AD2(PPByte6(@P.B0)^);
  Proc6_0AD2(PPByte6(@P.B1)^);
  Proc6_0AD2(PPByte6(@P.B2)^);
end;

{ ADDRESS: MAIN 0x00060d20 }
function Proc6_0D20;
begin
  R.X := Proc6_0B3D(PPByte6(@P.B1)^, N);
  R.Y := Proc6_0B3D(PPByte6(@P.B2)^, N);
  Proc6_0D20 := Proc6_0B3D(PPByte6(@P.B0)^, N);
end;

{ ADDRESS: MAIN 0x00060d71 }
function Proc6_0D71;
var V: Byte;
begin
  V := Proc6_0B76(PPByte6(@P.B0)^, N);
  if (V <> $FF) and
     (Proc6_0B76(PPByte6(@P.B2)^, N) <> $FF) and
     (Proc6_0B76(PPByte6(@P.B1)^, N) <> $FF) then
    Proc6_0D71 := V
  else
    Proc6_0D71 := $FF;
end;

{ ADDRESS: MAIN 0x00060dcb }
function Proc6_0DCB(R: PThree6Ptr): Byte;
var
  R0: Byte;
begin
  R0 := Proc6_0C01(@R^.P0);
  if (Proc6_0C01(@R^.P1) = R0) and (Proc6_0C01(@R^.P2) = R0) then
    Proc6_0DCB := R0
  else
    Proc6_0DCB := $FF;
end;

{ ADDRESS: MAIN 0x00060e15 }
procedure Proc6_0E15(R: PThree6Ptr);
begin
  Proc6_0C18(@R^.P0);
  Proc6_0C18(@R^.P1);
  Proc6_0C18(@R^.P2);
end;

{ ADDRESS: MAIN 0x00060e42 }
procedure Proc6_0E42;
begin
  Proc6_0C29(PPByte6(@P.B0)^);
  Proc6_0C29(PPByte6(@P.B1)^);
  Proc6_0C29(PPByte6(@P.B2)^);
end;

{ ADDRESS: MAIN 0x00060e6f }
procedure Proc6_0E6F;
begin
  Proc6_0C42(F, PPByte6(@P.B0)^);
  Proc6_0C42(F, PPByte6(@P.B1)^);
  Proc6_0C42(F, PPByte6(@P.B2)^);
end;

{ ADDRESS: MAIN 0x00060eab }
procedure Proc6_0EAB;
begin
  Proc6_0C62(F, PPByte6(@P.B0)^);
  Proc6_0C62(F, PPByte6(@P.B1)^);
  Proc6_0C62(F, PPByte6(@P.B2)^);
end;

{ ADDRESS: MAIN 0x00060f8d }
function Proc6_0F8D;
begin
  Proc6_0F8D := A * A;
end;

{ ADDRESS: MAIN 0x000611a0 }
function Proc6_11A0(Value: LongInt): string;
var Cents: LongInt; Sign: String[1];
begin
  if Value < 0 then Sign := '-' else Sign := '';
  Value := Abs(Value);
  if Value < $7FFFFFFF div MAP.PLong22(@MAP.TileAnchorB[$100])^ then
    Proc6_11A0 := Sign + Proc6_0FDD(IntToStr(Value * MAP.PLong22(@MAP.TileAnchorB[$100])^))
  else
  begin
    Cents := (Value mod 100) * MAP.PLong22(@MAP.TileAnchorB[$100])^;
    Value := (Value div 100) * MAP.PLong22(@MAP.TileAnchorB[$100])^ + Cents div 100;
    Cents := Cents mod 100;
    if Value = 0 then
      Proc6_11A0 := Sign + Proc6_0FDD(IntToStr(Cents))
    else if Cents < 10 then
      Proc6_11A0 := Sign + Proc6_0FDD(IntToStr(Value) + '0' + IntToStr(Cents))
    else
      Proc6_11A0 := Sign + Proc6_0FDD(IntToStr(Value) + IntToStr(Cents));
  end;
end;

{ ADDRESS: MAIN 0x000613da }
function Proc6_13DA;
begin
  Proc6_13DA := Proc6_0108B(IntToStr(Value * MAP.PLong22(@MAP.TileAnchorB[$100])^));
end;

{ ADDRESS: MAIN 0x00061418 }
procedure Proc6_1418;
type PWord6 = ^Word;
begin
  MAP.W5FC0 := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2])^).Canvas.Handle;
  MAP.W5FC2 := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$E])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$0])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$12])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$2])^ := Graphics.TBitmap(PPtr6(@MAP.Pad6032[$8])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$4])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$16])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$6])^ := Graphics.TBitmap(PPtr6(@MAP.Pad6032[$C])^).Canvas.Handle;
  MAP.W5FCE := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$A])^).Canvas.Handle;
  PWord6(@MAP.Pad5FD0[$2])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1A])^).Canvas.Handle;
  PWord6(@MAP.Pad5FD0[$6])^ := Graphics.TBitmap(PPtr6(@MAP.Pad6032[$4])^).Canvas.Handle;
  PWord6(@MAP.Pad5FD0[$E])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$6])^).Canvas.Handle;
end;

{ ADDRESS: MAIN 0x0006154c }
procedure Proc6_154C(A0, A1: Integer; var P: TCoord6);
var
  N: Integer;
  Kind: Word;
  W: Integer;
  Spare: Word;
begin
  Kind := MapTileMid^[A1, A0];
  N := G5510^[A1, A0] mod PSel6(Sel10Board)^[Kind].W0A;
  W := PSel6(Sel10Board)^[Kind].W6;
  P.X := A1 - (N mod W);
  P.Y := A0 - (N div W);
end;

{$F-}
{ ADDRESS: MAIN 0x000615d2 }
function Proc6_15D2(A0, A1, A2: Word): Boolean;
type
  TKind20 = packed record
    Pad0: array[0..9] of Byte;
    WA: Word;
    Tail: array[0..7] of Byte;
  end;
  TKindArray20 = array[0..0] of TKind20;
  PKindArray20 = ^TKindArray20;
var R: Boolean;
begin
  R := False;
  if Proc6_1F93(Integer(A1), Integer(A2)) and
     (Proc6_1E62(Integer(A1), Integer(A2)) = A0) then
    if (MAP.MapTileA^[A1, A2] >= $A) and (MAP.MapTileA^[A1, A2] <= $3A) then
      R := True
    else if (MAP.MapTileMid^[A1, A2] <= $7F) and
      ((PKindArray20(MAP.G7372)^[MAP.MapTileMid^[A1, A2]].WA = 9) or
       (PKindArray20(MAP.G7372)^[MAP.MapTileMid^[A1, A2]].WA = $A)) then
      R := True;
  Proc6_15D2 := R;
end;
{$F+}

{ ADDRESS: MAIN 0x000616a2 }
function Proc6_16A2(A0, A1, A2: Integer): Byte;
var
  Res: Byte;
begin
  Res := 0;
  if Proc6_1F93(A1, A2) and (Proc6_1E62(A1, A2) = A0) and
     (MapTileA^[A1, A2] >= $0A) and (MapTileA^[A1, A2] <= $3A) then
    Res := 1;
  Proc6_16A2 := Res;
end;

{ ADDRESS: MAIN 0x00061706 }
function Proc6_1706(A0, A1, A2, A3: Integer): Word;
var
  T, U, V, I: Integer;
  Flag, Spare: Byte;
begin
  T := Proc6_1E62(A0, A1);
  Flag := 0;
  I := 1;
  while (Flag = 0) and (I < 5) do begin
    for U := A0 - I to A2 + I do begin
      if Proc6_15D2(T, U, A1 - I) then begin
        Flag := 1;
        Proc6_1706 := I;
      end;
      if Proc6_15D2(T, U, A3 + I) then begin
        Flag := 1;
        Proc6_1706 := I;
      end;
    end;
    for V := A1 - I + 1 to A3 + I - 1 do begin
      if Proc6_15D2(T, A0 - I, V) then begin
        Flag := 1;
        Proc6_1706 := I;
      end;
      if Proc6_15D2(T, A2 + I, V) then begin
        Flag := 1;
        Proc6_1706 := I;
      end;
    end;
    Inc(I);
  end;
  if Flag = 0 then
    Proc6_1706 := $FFFF;
end;

{ ADDRESS: MAIN 0x0006180d }
function Proc6_180D(Row, Col: Integer): Byte;
begin
  if (Row >= 0) and (Row <= $FA) and (Col >= 0) and (Col <= $FA) then
    Proc6_180D := G5524^[Row div 2, Col div 2]
  else
    Proc6_180D := 0;
end;

{ ADDRESS: MAIN 0x0006185d }
procedure Proc6_185D(A0, A1: Integer; A2, A3: LongInt; A4: Byte);
var HX, HY, I, J, F, D, Reserved: LongInt;
begin
  if A2 = 100 then Exit;
  HX := A0 div 2;
  HY := A1 div 2;
  for I := Proc6_0F19(0, HX - A3) to Proc6_0F53(125, HX + A3) do
    for J := Proc6_0F19(0, HY - A3) to Proc6_0F53(125, HY + A3) do
    begin
      D := Abs(HX - I) + Abs(HY - J);
      F := (A2 - 100) * Proc6_0F19(0, A3 + 1 - D) div (A3 + 1) + 100;
      if A4 <> 0 then F := (F div 2 + 10000) div F;
      MAP.G5524^[I, J] := Byte(Proc6_0F19(2,
        Proc6_0F53(255, (MAP.G5524^[I, J] * F + 50) div 100)));
    end;
  UEBERMAP.Proc23_15C4(Word(Proc6_0F19(0, A0 - A3)),
    Word(Proc6_0F19(0, A1 - A3)), Word(Proc6_0F53(250, A0 + A3)),
    Word(Proc6_0F53(250, A1 + A3)), @PByte6(MAP.G723A)^);
end;

{$F-}
{ ADDRESS: MAIN 0x00061ae9 }
procedure Proc6_1AE9(A0, A1: Integer; A2, A3: LongInt; A4: Byte);
var HX, HY, I, J, F, D, Reserved: LongInt;
begin
  if A2 = 100 then Exit;
  HX := A0 div 2;
  HY := A1 div 2;
  for I := Proc6_0F19(0, HX - A3) to Proc6_0F53(125, HX + A3) do
    for J := Proc6_0F19(0, HY - A3) to Proc6_0F53(125, HY + A3) do
    begin
      D := Abs(HX - I) + Abs(HY - J);
      F := (A2 - 100) * Proc6_0F19(0, A3 + 1 - D) div (A3 + 1) + 100;
      if A4 <> 0 then F := (F div 2 + 10000) div F;
      MAP.G5524^[I, J] := Byte(Proc6_0F19(2,
        Proc6_0F53(255, (MAP.G5524^[I, J] * F + 50) div 100)));
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x00061d10 }
procedure Proc6_1D10(A0, A1: Integer; A2, A3: Byte);
begin
  Proc6_1AE9(
    PTileTbl6(MAP.Sel10Board)^[A2].W6 div 2 + A0,
    PTileTbl6(MAP.Sel10Board)^[A2].W8 div 2 + A1,
    PTileRec6(MAP.G7372)^[A2].W12,
    Proc6_0F19(1, Proc6_0F53(MAP.G64BF shr 1,
      Abs(PTileRec6(MAP.G7372)^[A2].W12 - $64) div 6)),
    A3);
end;

{ ADDRESS: MAIN 0x00061daa }
procedure Proc6_1DAA;
begin
  Proc6_1AE9(A0, A1, A2, 3, 0);
end;

{ ADDRESS: MAIN 0x00061dc6 }
procedure Proc6_1DC6(A0, A1: Integer; A2, A3: Byte);
begin
  Proc6_185D(
    PTileTbl6(MAP.Sel10Board)^[A2].W6 div 2 + A0,
    PTileTbl6(MAP.Sel10Board)^[A2].W8 div 2 + A1,
    PTileRec6(MAP.G7372)^[A2].W12,
    Proc6_0F19(1, Proc6_0F53(MAP.G64BF shr 1,
      Abs(PTileRec6(MAP.G7372)^[A2].W12 - $64) div 6)),
    A3);
end;

{ ADDRESS: MAIN 0x00061fdb }
function Proc6_1FDB(A0, A1: SmallInt): Byte;
begin
  if (A0 <= 0) or (A0 >= $FA) or (A1 <= 0) or (A1 >= $FA) then
    Proc6_1FDB := 0
  else
    Proc6_1FDB := Proc6_0F19(Map0^[A0, A1],
      Proc6_0F19(Map0^[A0 - 1, A1],
        Proc6_0F19(Map0^[A0, A1 - 1], Map0^[A0 - 1, A1 - 1])));
end;

{ ADDRESS: MAIN 0x0006208d }
function Proc6_208D(A0, A1: SmallInt): Byte;
begin
  if (A0 <= 0) or (A0 >= $FA) or (A1 <= 0) or (A1 >= $FA) then
    Proc6_208D := 0
  else
    Proc6_208D := Proc6_0F53(Map0^[A0, A1],
      Proc6_0F53(Map0^[A0 - 1, A1],
        Proc6_0F53(Map0^[A0, A1 - 1], Map0^[A0 - 1, A1 - 1])));
end;

{ ADDRESS: MAIN 0x0006213f }
procedure Proc6_213F;
var Dst, Src: Word;
begin
  Src := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2A])^).Canvas.Handle;
  Dst := DATWIN.THauptschirm(MAP.P6532).InfoImage.Canvas.Handle;
  BitBlt(Dst, A0, 0, A1, DATWIN.THauptschirm(MAP.P6532).InfoImage.Height,
    Src, A0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000621a8 }
procedure Proc6_21A8;
var Dst, Src: Word;
begin
  Src := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2E])^).Canvas.Handle;
  Dst := DATWIN.THauptschirm(MAP.P6532).Statusimage.Canvas.Handle;
  BitBlt(Dst, A0, 0, A1, DATWIN.THauptschirm(MAP.P6532).Statusimage.Height,
    Src, A0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00062211 }
procedure Proc6_2211;
begin
  Proc6_213F(0, $98);
  if S[1] = '-' then
    Proc6_23D3(DATWIN.THauptschirm(MAP.P6532).InfoImage, $B, 4, 1, $78, 1, 2, S)
  else
    Proc6_23D3(DATWIN.THauptschirm(MAP.P6532).InfoImage, $A, 4, 1, $78, 1, 2, S);
end;

{ ADDRESS: MAIN 0x0006228d }
procedure Proc6_228D;
begin
  Proc6_213F($190, $280);
  Proc6_23D3(DATWIN.THauptschirm(MAP.P6532).InfoImage, $A, $1C2, 1, $B6, 1, 2, S);
end;

{ ADDRESS: MAIN 0x000622de }
procedure Proc6_22DE;
begin
  Proc6_21A8(0, $DC);
  Proc6_23D3(DATWIN.THauptschirm(MAP.P6532).Statusimage, $B, 2, 0, $C8, 1, 1, S);
end;

{ ADDRESS: MAIN 0x0006232d }
procedure Proc6_232D;
begin
  DataVal.G009A := $14;
  Proc6_22DE(PMessageSlots6(MAP.G734A)^[A0]);
  SOUND.Proc20_30B6($C);
end;

{ ADDRESS: MAIN 0x0006235a }
procedure Proc6_235A;
type
  TTileMessages6 = array[0..126] of String;
  PTileMessages6 = ^TTileMessages6;
var N: Byte;
begin
  N := MAP.MapTileMid^[A1, A0];
  if N < $7F then
  begin
    if N <> $C then
    begin
      DataVal.G009A := $14;
      Proc6_22DE(PTileMessages6(MAP.G7366)^[N] + ' ' +
        PMessageSlots6(MAP.G734A)^[30]);
      SOUND.Proc20_30B6($C);
    end;
  end
  else
    Proc6_232D(1);
end;

{ ADDRESS: MAIN 0x000623d3 }
procedure Proc6_23D3(A0: Pointer; A1: Word; A2, A3, A4: Integer;
              A5: Byte; A6: Word; A7: string);
            label Done, Check1, WalkHead, Body1, Seg1, Tok1, Width2b,
                  Rollback, Seg2, Check2, ModeB2, SumReset, Single1,
                  RenderSetup, Final, TmpSet;
            var
              W102, Idx, LastSp, Sum, Cnt, Tmp: Integer;
              Slot: array[0..9] of TPair2;
              Flag1, Flag2: Byte;
            begin
              if Length(A7) <= 0 then
                goto Done;
              W102 := TImage(@PByte6(A0)^).Canvas.Handle;
              MAP.W65E6 := Graphics.TBitmap(MAP.G65E2).Canvas.Handle;
              Idx := 0;
              goto Check1;
              repeat
                Inc(Idx);
              Check1:
                Slot[Idx].X := 0;
                Slot[Idx].Y := 0;
              until Idx = 9;
              Idx := 1;
              LastSp := 1;
              Cnt := 0;
              Sum := 0;
              Tmp := 0;
              Slot[0].X := 0;
              Slot[1].X := 1;
              Slot[0].Y := 0;
              Slot[1].Y := 0;
              Flag1 := 1;
              if Length(A7) <= 1 then
                goto Single1;
            WalkHead:
              if Length(A7) <= Idx then
                goto TmpSet;
            Body1:
              while (PCharWq(MAP.G65DE)^[Ord(A7[Idx])] + Sum <= A4) and (Length(A7) > Idx) do
              begin
                if A7[Idx] = ' ' then
                begin
                  LastSp := Idx;
                  Tmp := Sum;
                  Flag1 := 0;
                end;
                Sum := Sum + PCharWq(MAP.G65DE)^[Ord(A7[Idx])];
                Inc(Idx);
              end;
            Seg1:
              if (Length(A7) <= Idx) and (Cnt = 0) then
                Flag2 := 1
              else
                Flag2 := 0;
              if Length(A7) <= LastSp then
                goto Seg2;
            Tok1:
              if A7[Idx] = ' ' then
                goto Seg2;
              if Length(A7) <= Idx then
                goto Seg2;
            Width2b:
              if PCharWq(MAP.G65DE)^[Ord(A7[Idx])] + Sum <= A4 then
                goto Seg2;
            Rollback:
              Idx := LastSp;
              Sum := Tmp;
              if Flag1 = 1 then
                Idx := Length(A7);
              Inc(Cnt);
              Slot[Cnt].X := Idx;
              case A6 of
                1:
                  Slot[Cnt].Y := (A4 - Sum) div 2;
                2:
                  Slot[Cnt].Y := A4 - Sum;
              else
                Slot[Cnt].Y := 0;
              end;
              goto SumReset;
            Seg2:
              if Flag1 <> 0 then
                Idx := Length(A7);
              Inc(Cnt);
              Slot[Cnt].X := Idx;
              if Flag1 = 0 then
                goto Check2;
              case A6 of
                1:
                  Slot[Cnt].Y := (A4 - Sum - PCharWq(MAP.G65DE)^[Ord(A7[Idx])]) div 2;
                2:
                  Slot[Cnt].Y := A4 - Sum - PCharWq(MAP.G65DE)^[Ord(A7[Idx])];
              else
                Slot[Cnt].Y := 0;
              end;
              goto SumReset;
            Check2:
              if Flag2 <> 0 then
              begin
                case A6 of
                  1:
                    Slot[Cnt].Y := (A4 - Sum - PCharWq(MAP.G65DE)^[Ord(A7[Idx])]) div 2;
                  2:
                    Slot[Cnt].Y := A4 - Sum - PCharWq(MAP.G65DE)^[Ord(A7[Idx])];
                else
                  Slot[Cnt].Y := 0;
                end;
                goto SumReset;
              end;
            ModeB2:
              case A6 of
                1:
                  Slot[Cnt].Y := (A4 - Sum) div 2;
                2:
                  Slot[Cnt].Y := A4 - Sum - PCharWq(MAP.G65DE)^[Ord(A7[Idx])];
              else
                Slot[Cnt].Y := 0;
              end;
            SumReset:
              Sum := 0;
              goto WalkHead;
            TmpSet:
              Tmp := Cnt;
              goto RenderSetup;
            Single1:
              Cnt := 1;
              case A6 of
                1:
                  Slot[Cnt].Y := (A4 - PCharWq(MAP.G65DE)^[Ord(A7[1])]) div 2;
                2:
                  Slot[Cnt].Y := A4 - PCharWq(MAP.G65DE)^[Ord(A7[1])];
              else
                Slot[Cnt].Y := 0;
              end;
            RenderSetup:
              Cnt := 1;
              Sum := A2 + Slot[Cnt].Y;
              for LastSp := 0 to Tmp do
              begin
                for Idx := Slot[Cnt - 1].X + 1 to Slot[Cnt].X do
                begin
                  WinProcs.BitBlt(W102, Sum, A3, $C, $E, MAP.W65E6,
                    PCharWq(MAP.G65DA)^[Ord(A7[Idx])] * 12, 0, SRCAND);
                  WinProcs.BitBlt(W102, Sum, A3, $C, $E, MAP.W65E6,
                    PCharWq(MAP.G65DA)^[Ord(A7[Idx])] * 12, A1 * 14, SRCINVERT);
                  Sum := Sum + PCharWq(MAP.G65DE)^[Ord(A7[Idx])];
                end;
                Inc(Cnt);
                A3 := A3 + $E;
                Sum := A2 + Slot[Cnt].Y;
              end;
            Final:
              if A5 <> 0 then
                TImage(@PByte6(A0)^).Refresh;
            Done:
            end;

{$F-}
{$I-}
{ ADDRESS: MAIN 0x00062972 }
procedure Proc6_2972;
type PString6 = ^String;
var I, J: Integer; F: Text; S: String;
begin
  Assign(F, PString6(@MAP.G4DE2)^ + 'fontdat1.dat');
  Reset(F);
  for I := 0 to 31 do
  begin
    if not Eof(F) then ReadLn(F, S) else Halt(0);
    for J := 0 to 7 do
    begin
      PCharWq(MAP.G65DA)^[I * 8 + J] := Byte(StrToInt(Copy(S, 1, 5)));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
  Assign(F, PString6(@MAP.G4DE2)^ + 'fontdat2.dat');
  Reset(F);
  for I := 0 to 31 do
  begin
    if not Eof(F) then ReadLn(F, S) else Halt(0);
    for J := 0 to 7 do
    begin
      PCharWq(MAP.G65DE)^[I * 8 + J] := Byte(StrToInt(Copy(S, 1, 5)));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x00062b19 }
procedure Proc6_2B19;
type PString6 = ^String;
begin
  MAP.G65E2 := Pointer(Graphics.TBitmap.Create);
  Graphics.TBitmap(MAP.G65E2).LoadFromFile(PString6(@MAP.G4F98)^ + 'font.BMP');
  GetMem(MAP.G65DE, $100);
  GetMem(MAP.G65DA, $100);
  Proc6_2972;
end;

{ ADDRESS: MAIN 0x00062b7e }
procedure Proc6_2B7E;
begin
  TObject(MAP.G65E2).Free;
  FreeMem(MAP.G65DE, $100);
  FreeMem(MAP.G65DA, $100);
end;

{ ADDRESS: MAIN 0x00062bae }
procedure Proc6_2BAE;
begin
  Proc6_03C1(F, PCur6(MAP.G65D6)^);
end;

{ ADDRESS: MAIN 0x00062bc5 }
procedure Proc6_2BC5;
begin
  Proc6_0413(F, PCur6(MAP.G65D6)^);
end;

{$F-}
{ ADDRESS: MAIN 0x00062bdc }
procedure Proc6_2BDC;
type
  PPair2_6 = ^TPair2;
  TCoordGrid6 = array[0..10, 0..60] of TPair2;
  PCoordGrid6 = ^TCoordGrid6;
{ Preserve the native $18-byte frame and counters at bp-$C and bp-$E. }
var
  ReservedBefore: array[0..9] of Byte;
  Col, Row: Integer;
  ReservedAfter: array[0..9] of Byte;
begin
  MAP.W5530 := $14;
  MAP.W5532 := $14;
  PPair2_6(@MAP.P604C)^.X := $14;
  PPair2_6(@MAP.P604C)^.Y := $14;
  for Row := 0 to 60 do
    for Col := 0 to 10 do
    begin
      PCoordGrid6(@MAP.Pad5536)^[Col, Row].X := (Row + 1) div 2 + Col;
      PCoordGrid6(@MAP.Pad5536)^[Col, Row].Y := -Col + Row div 2;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062c5f }
procedure Proc6_2C5F;
begin
  GetMem(MAP.Map0, $F619);
  GetMem(MAP.MapTileC, $F619);
  GetMem(MAP.MapTileA, $F619);
  GetMem(MAP.MapTileMid, $F619);
  GetMem(MAP.G5510, $F619);
  GetMem(MAP.G5514, $F619);
  GetMem(MAP.G5518, $F619);
  GetMem(MAP.HalfMap, $F714);
  GetMem(MAP.G5524, $3E04);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062ceb }
procedure Proc6_2CEB;
begin
  FreeMem(MAP.Map0, $F619);
  FreeMem(MAP.MapTileC, $F619);
  FreeMem(MAP.MapTileA, $F619);
  FreeMem(MAP.MapTileMid, $F619);
  FreeMem(MAP.G5510, $F619);
  FreeMem(MAP.G5514, $F619);
  FreeMem(MAP.G5518, $F619);
  FreeMem(MAP.HalfMap, $F714);
  FreeMem(MAP.G5524, $3E04);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062d80 }
procedure Proc6_2D80;
begin
  GetMem(PPtr6(@MAP.Pad54F6)^, $3F18);
  GetMem(MAP.Sel10Board, $7F0);
  GetMem(PPtr6(@MAP.Pad54DC[6])^, $69C);
  GetMem(MAP.Tbl54E6, $17C);
  GetMem(PPtr6(@MAP.Pad54DC[2])^, $63C);
  GetMem(PPtr6(@MAP.Pad54EA)^, $21C);
  GetMem(PPtr6(@MAP.Pad54EA[4])^, $1E0);
  GetMem(MAP.G736E, $7F0);
  GetMem(MAP.G7372, $9EC);
  GetMem(MAP.G734A, $1F00);
  GetMem(MAP.G7366, $7F00);
  GetMem(MAP.G736A, $7F00);
  GetMem(MAP.G7362, $800);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062e48 }
procedure Proc6_2E48;
begin
  HAUS.Proc9_2DFF;
  HAUS.Proc9_2ED8;
  HAUS.Proc9_2FBD;
  HAUS.Proc9_3098;
  HAUS.Proc9_3172;
  HAUS.Proc9_3256;
  HAUS.Proc9_3339;
  HAUS.Proc9_341C;
  HAUS.Proc9_34EE;
  HAUS.Proc9_387C;
  HAUS.Proc9_358F;
  HAUS.Proc9_36B2;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062e89 }
procedure Proc6_2E89;
begin
  Proc6_2D80;
  Proc6_2E48;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062e94 }
procedure Proc6_2E94;
begin
  Far19C(PPtr6(@MAP.Pad54F6)^, $3F18);
  Far19C(PPtr6(@MAP.Sel10Board)^, $7F0);
  Far19C(PPtr6(@MAP.Pad54DC[6])^, $69C);
  Far19C(PPtr6(@MAP.Tbl54E6)^, $17C);
  Far19C(PPtr6(@MAP.Pad54DC[2])^, $63C);
  Far19C(PPtr6(@MAP.Pad54EA)^, $21C);
  Far19C(PPtr6(@MAP.Pad54EA[4])^, $1E0);
  Far19C(MAP.G7366, $7F00);
  Far19C(MAP.G736A, $7F00);
  Far19C(MAP.G7362, $800);
  Far19C(MAP.G736E, $7F0);
  Far19C(MAP.G7372, $9EC);
  Far19C(MAP.G734A, $1F00);
end;
{$F+}

procedure Far19C(A0: Pointer; A1: Word);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x0006307a }
procedure Proc6_307A;
type PString6 = ^String;
begin
  PPtr6(@MAP.Pad5FE4[$1E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$C])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$26])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$22])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$36])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$3A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$32])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$3E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$42])^ := Pointer(Graphics.TBitmap.Create);
  MAP.G602A := Pointer(Graphics.TBitmap.Create);
  MAP.G602E := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$4])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$8])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$6])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$12])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$16])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$1A])^ := Pointer(Graphics.TBitmap.Create);
  HIGHSCOR.Proc8_376E(9, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'second.bmp');
  HIGHSCOR.Proc8_376E(11, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$C])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'auto.bmp');
  HIGHSCOR.Proc8_376E(13, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'statusle.bmp');
  HIGHSCOR.Proc8_376E(15, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'infolei.bmp');
  HIGHSCOR.Proc8_376E(16, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$26])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'buttoff.bmp');
  HIGHSCOR.Proc8_376E(18, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$22])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'button.bmp');
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$36])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scronosu.BMP');
  HIGHSCOR.Proc8_376E(20, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$3A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scroweos.BMP');
  HIGHSCOR.Proc8_376E(22, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$32])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scroll1.BMP');
  HIGHSCOR.Proc8_376E(24, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$3E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutno.BMP');
  HIGHSCOR.Proc8_376E(25, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$42])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutsu.BMP');
  HIGHSCOR.Proc8_376E(26, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(MAP.G602A).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutwe.BMP');
  HIGHSCOR.Proc8_376E(27, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(MAP.G602E).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutos.BMP');
  HIGHSCOR.Proc8_376E(28, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$4])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'groundan.BMP');
  HIGHSCOR.Proc8_376E(30, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$8])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'granim2.BMP');
  HIGHSCOR.Proc8_376E(33, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxPalm2.BMP');
  HIGHSCOR.Proc8_376E(35, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$6])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxflug.BMP');
  HIGHSCOR.Proc8_376E(37, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxgroun.BMP');
  HIGHSCOR.Proc8_376E(40, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus1.BMP');
  HIGHSCOR.Proc8_376E(42, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$12])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus6.BMP');
  HIGHSCOR.Proc8_376E(45, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$16])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus5.BMP');
  HIGHSCOR.Proc8_376E(47, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus9.BMP');
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000636e5 }
procedure Proc6_36E5;
type
  TPair6 = packed record Lo, Hi: Word; end;
  PPair6 = ^TPair6;
begin
  Screen.Cursor := -13;
  MAP.W6056 := 22;
  DATEN.Proc2_2FA9;
  MAP.G65D6 := New(PCell6G, Proc6_000D);
  HIGHSCOR.Proc8_376E(55, @PByte6(MAP.G71F2[15])^);
  ABRECHNE.Proc1_57DC;
  HIGHSCOR.Proc8_376E(57, @PByte6(MAP.G71F2[15])^);
  ANIM.Proc17_868C;
  HIGHSCOR.Proc8_376E(60, @PByte6(MAP.G71F2[15])^);
  BAUEN.Proc21_388B;
  HIGHSCOR.Proc8_376E(62, @PByte6(MAP.G71F2[15])^);
  AUKTION.Proc5_361F;
  HIGHSCOR.Proc8_376E(65, @PByte6(MAP.G71F2[15])^);
  HIGHSCOR.Proc8_154D;
  HIGHSCOR.Proc8_376E(67, @PByte6(MAP.G71F2[15])^);
  SEG15.Proc15_3271;
  HIGHSCOR.Proc8_376E(70, @PByte6(MAP.G71F2[15])^);
  HAUS.Proc9_1FFD;
  HIGHSCOR.Proc8_376E(72, @PByte6(MAP.G71F2[15])^);
  AUKTION.Proc5_2449;
  HIGHSCOR.Proc8_376E(75, @PByte6(MAP.G71F2[15])^);
  BAUFEN.Proc3_2FA2(PPair6(@MAP.P6516)^.Hi, PPair6(@MAP.P6516)^.Lo);
  HIGHSCOR.Proc8_376E(77, @PByte6(MAP.G71F2[15])^);
  UEBERMAP.Proc23_4538(UEBERMAP.POver23(@PByte6(MAP.G723A)^));
  HIGHSCOR.Proc8_376E(80, @PByte6(MAP.G71F2[15])^);
  KOMPASS.Proc7_1F69(PPair6(@MAP.P65FC)^.Hi, PPair6(@MAP.P65FC)^.Lo);
  HIGHSCOR.Proc8_376E(82, @PByte6(MAP.G71F2[15])^);
  GELD.Proc14_2E6C(PPtr6(@MAP.G6F04)^);
  HIGHSCOR.Proc8_376E(85, @PByte6(MAP.G71F2[15])^);
  DATEN.Proc2_3AB4;
  HIGHSCOR.Proc8_376E(90, @PByte6(MAP.G71F2[15])^);
  DARSTELL.Proc10_2D4C;
  HIGHSCOR.Proc8_376E(92, @PByte6(MAP.G71F2[15])^);
  SOUND.Proc20_0F6C;
  HIGHSCOR.Proc8_376E(94, @PByte6(MAP.G71F2[15])^);
  BAUFEN.Proc3_37DE;
  HIGHSCOR.Proc8_376E(96, @PByte6(MAP.G71F2[15])^);
  HIGHSCOR.Proc8_3D02(PPair6(@PPtr6(@MAP.TileAnchorB[$FC])^)^.Hi, PPair6(@PPtr6(@MAP.TileAnchorB[$FC])^)^.Lo);
  HIGHSCOR.Proc8_376E(98, @PByte6(MAP.G71F2[15])^);
  HIGHSCOR.Proc8_3183(PPair6(@MAP.G6EE0)^.Hi, PPair6(@MAP.G6EE0)^.Lo);
  HIGHSCOR.Proc8_376E(99, @PByte6(MAP.G71F2[15])^);
  KOMPASS.Proc7_2C04(PPair6(@MAP.G6620)^.Hi, PPair6(@MAP.G6620)^.Lo);
  Screen.Cursor := crDefault;
end;
{$F+}

{ ADDRESS: MAIN 0x000638a3 }
procedure Proc6_38A3;
begin
  Far1E21;
  Far3C01(G6624^);
  Far064A;
  Proc22_5788;
  Proc6_2C5F;
  Proc6_2E89;
  Proc6_2BDC;
  Proc6_2B19;
  Far2F5E;
  Far3EA6;
end;

{ ADDRESS: MAIN 0x000638da }
procedure Proc6_38DA;
begin
  Proc6_2E94;
  Proc22_582A;
  Proc6_2CEB;
  Far0765;
  Far1E9B;
  Proc6_2B7E;
  Far2577;
  Far3F02;
  Far3CEC(G6624^);
end;

procedure Far1E21;
begin
end;

procedure Far3C01(var A0);
begin
end;

procedure Far064A;
begin
end;

procedure Far2F5E;
begin
end;

procedure Far3EA6;
begin
end;

procedure Far0765;
begin
end;

procedure Far1E9B;
begin
end;

procedure Far2577;
begin
end;

procedure Far3F02;
begin
end;

procedure Far3CEC(var A0);
begin
end;

{ ADDRESS: MAIN 0x0006390e }
procedure Proc6_390E;
begin
  Screen.Cursor := -13;
  MAP.Proc22_52D4;
  Screen.Cursor := crDefault;
end;

{ ADDRESS: MAIN 0x00063932 }
procedure Proc6_3932;
begin
  HIGHSCOR.Proc8_376E(1, @PByte6(MAP.G71F2[15])^);
  Proc6_2E48;
  HIGHSCOR.Proc8_376E(7, @PByte6(MAP.G71F2[15])^);
  Proc6_307A;
  HIGHSCOR.Proc8_376E($32, @PByte6(MAP.G71F2[15])^);
  Proc6_36E5;
  HIGHSCOR.Proc8_376E($64, @PByte6(MAP.G71F2[15])^);
end;

{ ADDRESS: MAIN 0x00063974 }
procedure Proc6_3974;
type
  TPair6 = packed record Lo, Hi: Word; end;
  PPair6 = ^TPair6;
  PFinance6 = ^TRec38D2;
begin
  DataVal.G0056 := 0;
  DATWIN.Proc4_24A0;
  TForm(PPtr6(@MAP.Pad6600[0])^).Hide;
  AUKTION.Proc5_38F8;
  BAUFEN.Proc3_3203(PPair6(@MAP.P6516)^.Hi, PPair6(@MAP.P6516)^.Lo);
  SEG15.Proc15_33C6;
  ANIM.Proc17_88BB;
  BAUEN.Proc21_3A6C;
  HAUS.Proc9_249D;
  AUKTION.Proc5_24F1;
  UEBERMAP.Proc23_4B29(PPair6(@MAP.G723A)^.Hi, PPair6(@MAP.G723A)^.Lo);
  KOMPASS.Proc7_2302(PPair6(@MAP.P65FC)^.Hi, PPair6(@MAP.P65FC)^.Lo);
  BAUFEN.Proc3_3814;
  GELD.Proc14_38D2(PFinance6(MAP.G6F04)^);
  ABRECHNE.Proc1_582F;
  DATEN.Proc2_3E75;
  SOUND.Proc20_0FEC;
  DARSTELL.Proc10_2DF8;
  HIGHSCOR.Proc8_3DB1(PPair6(@PPtr6(@MAP.TileAnchorB[$FC])^)^.Hi, PPair6(@PPtr6(@MAP.TileAnchorB[$FC])^)^.Lo);
  HIGHSCOR.Proc8_315C(PPair6(@MAP.G6EE0)^.Hi, PPair6(@MAP.G6EE0)^.Lo);
  KOMPASS.Proc7_30B7(KOMPASS.PBlk7(@PByte6(MAP.G6620)^));
  FreeMem(MAP.G65D6, SizeOf(TCell6G));
  TObject(PPtr6(@MAP.Pad5FE4[$2])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$6])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$12])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$16])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$1A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$3E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$42])^).Free;
  TObject(MAP.G602A).Free;
  TObject(MAP.G602E).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$1E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$2A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$26])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$22])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$36])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$3A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$32])^).Free;
  TObject(PPtr6(@MAP.Pad6032[$C])^).Free;
  TObject(PPtr6(@MAP.Pad6032[$4])^).Free;
  Proc6_38DA;
end;

{ ADDRESS: MAIN 0x00063c0f }
procedure Proc6_3C0F;
begin
  Proc6_3E6F(@PByte6(MAP.G71F2[16])^);
end;

{ ADDRESS: MAIN 0x00063c42 }
procedure Proc6_3C42(P: Pointer);
type
  PCreditSetup6 = ^TCreditSetup6;
  TCreditSetup6 = packed record
    Pad0: array[0..$17B] of Byte;
    Bild: TImage;
    Bitmap0, Bitmap1, Bitmap2: Graphics.TBitmap;
    Sub1, Sub2: array[0..$115] of Byte;
  end;
  PCaption6 = ^TCaption6;
  TCaption6 = packed record Pad0: array[0..$CFF] of Byte; S: String; end;
  PString6 = ^String;
  TCreditVMT6 = packed record
    Size: Word;
    NegSize: Integer;
    Reserved: LongInt;
    Slot1, Slot2, Slot3, Slot4, Slot5, Slot6, Slot7: Pointer;
  end;
const
  SetupSizeCheck6 = 1 div Ord(SizeOf(TCreditSetup6) = $3B8);
  VMTSizeCheck6 = 1 div Ord(SizeOf(TCreditVMT6) = 36);
  EmptyCaptionLength6: Byte = 0;
  { shortcut: explicit native VMT until the shared object types are recovered. }
  CreditVMT6: TCreditVMT6 = (
    Size: $116; NegSize: -$116; Reserved: 0;
    Slot1: @Proc6_3C0F;
    Slot2: @SEG24.TControl24.Slot0C;
    Slot3: @SEG24.TControl24.Slot10;
    Slot4: @DATEN.Proc2_1432;
    Slot5: @SEG24.TControl24.Slot18;
    Slot6: @DATEN.Proc2_14C1;
    Slot7: @DATEN.Proc2_14F7);
  { shortcut: word-ABI views of SEG24 object constructors until GELD/GFX declare their derived object types. }
  Button6: record case Byte of
    0: (Address: Pointer);
    1: (Invoke: procedure(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13: Word))
  end =
    (Address: @SEG24.TButton24.Proc24_083B);
begin
  PCreditSetup6(P)^.Bitmap0 := Graphics.TBitmap.Create;
  PCreditSetup6(P)^.Bitmap1 := Graphics.TBitmap.Create;
  PCreditSetup6(P)^.Bitmap2 := Graphics.TBitmap.Create;
  PCreditSetup6(P)^.Bitmap0.LoadFromFile(PString6(@MAP.G4F98)^ + 'credits.bmp');
  PCreditSetup6(P)^.Bitmap1.LoadFromFile(PString6(@MAP.G4F98)^ + 'stkn.bmp');
  PCreditSetup6(P)^.Bitmap2.LoadFromFile(PString6(@MAP.G4F98)^ + 'stknpr.bmp');
  Button6.Invoke(
    Seg(PCreditSetup6(P)^.Bitmap1), Ofs(PCreditSetup6(P)^.Bitmap1),
    Seg(PCreditSetup6(P)^.Bitmap2), Ofs(PCreditSetup6(P)^.Bitmap2),
    Seg(PCaption6(PPtr6(@MAP.Pad734E)^)^.S),
    Ofs(PCaption6(PPtr6(@MAP.Pad734E)^)^.S),
    9, $F8, $1C4, $90, $16, Ofs(CreditVMT6),
    Seg(PCreditSetup6(P)^.Sub1), Ofs(PCreditSetup6(P)^.Sub1));
  Button6.Invoke(
    Seg(MAP.ShutdownObjects[0]), Ofs(MAP.ShutdownObjects[0]),
    Seg(MAP.ShutdownObjects[1]), Ofs(MAP.ShutdownObjects[1]),
    Seg(EmptyCaptionLength6), Ofs(EmptyCaptionLength6),
    9, 0, 0, $10, $10, Ofs(CreditVMT6),
    Seg(PCreditSetup6(P)^.Sub2), Ofs(PCreditSetup6(P)^.Sub2));
  PCreditSetup6(P)^.Bild.Height := 480;
  PCreditSetup6(P)^.Bild.Width := 640;
  PCreditSetup6(P)^.Bild.Top := 0;
  PCreditSetup6(P)^.Bild.Left := 0;
  PCreditSetup6(P)^.Bild.Canvas.Draw(0, 0, PCreditSetup6(P)^.Bitmap0);
  TForm(P).Height := 480;
  TForm(P).Width := 640;
  TForm(P).Top := (Integer(MAP.W54FE) - 480) div 2;
  TForm(P).Left := (Integer(MAP.W54FC) - 640) div 2;
  OPTION.PDispatch(@PCreditSetup6(P)^.Sub2)^.Slot2(PCreditSetup6(P)^.Bild);
  TControl(PPtr6(@MAP.Pad6ED4[8])^).Enabled := False;
  TForm(P).Show;
end;

{ ADDRESS: MAIN 0x00063e6f }
procedure Proc6_3E6F;
begin
  TCreditform(P).Hide;
  TControl(PPtr6(@MAP.Pad6ED4[8])^).Enabled := True;
  TObject(PPtr6(@TCreditform(P).UnrecoveredState[0])^).Free;
  TObject(PPtr6(@TCreditform(P).UnrecoveredState[4])^).Free;
  TObject(PPtr6(@TCreditform(P).UnrecoveredState[8])^).Free;
  TCreditform(P).Close;
end;

procedure SetTwo6(A: Pointer; var P: TFlag6);
begin
  P.Byte0 := 2;
end;

procedure SetTwo6B(A: Pointer; var P: TFlag6);
begin
  P.Byte0 := 2;
end;

{ ADDRESS: MAIN 0x00063ec4 }
procedure TCreditform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if OPTION.PDispatch(@POut6A(Self)^.Sub2)^.Slot6(X, Y, POut6A(Self)^.F17C) or
     OPTION.PDispatch(@POut6A(Self)^.Sub1)^.Slot6(X, Y, POut6A(Self)^.F17C) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f22 }
procedure TCreditform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if OPTION.PDispatch(@POut6B(Self)^.Sub2)^.Slot7(X, Y, POut6B(Self)^.F17C) or
     OPTION.PDispatch(@POut6B(Self)^.Sub1)^.Slot7(X, Y, POut6B(Self)^.F17C) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f80 }
procedure TCreditform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
{ Synthetic CallersInit6 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
