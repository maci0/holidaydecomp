unit UEBERMAP;
{ Reconstructed scaffold, holiday.exe code segment 23 (21383 bytes).
  This is form unit for TUebersichtsmap2; the original kept its forms inside the segment's own
  unit (docs/tree.md).
  Evidence: form TUebersichtsmap2, 7 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  TCell21 = packed record
    F0, F1, F2, F3, F4, F5, F6: Byte;
  end;
  TCellArr21 = array[0..0] of TCell21;
  PCell21 = ^TCellArr21;
  TMap21 = packed record
    W0, W1, W2, W3, W4: Word;
    W5: Word;
    W6, W7, W8, W9: Word;
  end;
  TMapArr21 = array[0..0] of TMap21;
  PMap21 = ^TMapArr21;
  TInner = packed record
    Pad: array[0..11] of Byte;
    Sel: Word;
    More: Word;
  end;
  PInner = ^TInner;
  TOuter = packed record
    Pad: array[0..$18f] of Byte;
    Inner: PInner;
  end;
  POuter = ^TOuter;
  TOuter2 = packed record
    Pad: array[0..$193] of Byte;
    Inner: PInner;
  end;
  POuter2 = ^TOuter2;
  TCell8 = packed record W0, W1, W2, W3: Word; end;
  TGrid8 = array[0..1, 0..21] of TCell8;
  PGrid8 = ^TGrid8;
  TTab8 = array[16..21] of TCell8;
  PTab8 = ^TTab8;
  PPtr23 = ^Pointer;
  TThing23 = class(TObject)
    procedure Slot0; virtual;
    procedure Slot1; virtual;
    procedure Slot2; virtual;
    procedure Slot3; virtual;
    procedure Slot4; virtual;
    procedure Slot5; virtual;
    procedure Slot6; virtual;
    procedure Slot7; virtual;
    procedure Slot8; virtual;
    procedure Slot9; virtual;
    procedure Slot10; virtual;
    procedure Slot11; virtual;
    procedure Slot12; virtual;
  end;
  TRec18C = packed record
    Pad: array[0..$21] of Byte;
    W22: Integer;
    W24: Integer;
  end;
  PRec18C = ^TRec18C;
  TRec20N = packed record
    W0, W2: Integer;
    Pad: array[0..15] of Byte;
  end;
  TArr20N = array[0..255] of TRec20N;
  TSet7 = set of 0..7;
  TRec7372N = packed record
    Pad: array[0..9] of Byte;
    W0A: Word;
    Rest: array[0..7] of Byte;
  end;
  TArr7372N = array[0..126] of TRec7372N;
  PArr7372N = ^TArr7372N;
  TOverState23 = packed record
    F198: ShortInt;
    F199: ShortInt;
    F19A: Byte;
    F19B: Integer;
    F19D: Integer;
    F19F: Byte;
    F1A0: Word;
    F1A2: Word;
    F1A4: Byte;
    F1A5: Byte;
    F1A6: Byte;
    F1A7: Byte;
    F1A8: PTab8;
    F1AC: Pointer;
    F1B0: Word;
    F1B2: Word;
    Pad1B4: array[0..7] of Byte;
    F1BC: Integer;
    F1BE: Word;
    F1C0, F1C2: Integer;
    F1C4: Word;
    F1C6: Integer;
    F1C8: Integer;
    F1CA: Integer;
    Pad1CC: array[0..5] of Byte;
    F1D2: TThing23;
    F1D6: TThing23;
    F1DA: TThing23;
    F1DE: TThing23;
    F1E2: TThing23;
    F1E6: TThing23;
    F1EA: TThing23;
    F1EE: TThing23;
    F1F2: TThing23;
    F1F6: TThing23;
    F1FA: TThing23;
    F1FE: TThing23;
    F202: TThing23;
    F206: TThing23;
    F20A: TThing23;
    F20E: PGrid8;
    Pad212: Byte;
    F213: ShortInt;
  end;
  TOver23 = packed record
    Pad000: array[0..$23] of Byte;
    F24: Integer;
    Pad26: array[0..$155] of Byte;
    F17C: TImage;
    F180: Pointer;
    F184: Pointer;
    F188: Pointer;
    F18C: PRec18C;
    Pad190: array[0..7] of Byte;
    F198: ShortInt;
    F199: ShortInt;
    F19A: Byte;
    F19B: Integer;
    F19D: Integer;
    F19F: Byte;
    F1A0: Word;
    F1A2: Word;
    F1A4: Byte;
    F1A5: Byte;
    F1A6: Byte;
    F1A7: Byte;
    F1A8: PTab8;
    F1AC: Pointer;
    F1B0: Word;
    F1B2: Word;
    Pad1B4: array[0..7] of Byte;
    F1BC: Integer;
    F1BE: Word;
    F1C0, F1C2: Integer;
    F1C4: Integer;
    F1C6: Integer;
    F1C8: Integer;
    F1CA: Integer;
    Pad1CC: array[0..5] of Byte;
    F1D2: TThing23;
    F1D6: TThing23;
    F1DA: TThing23;
    F1DE: TThing23;
    F1E2: TThing23;
    F1E6: TThing23;
    F1EA: TThing23;
    F1EE: TThing23;
    F1F2: TThing23;
    F1F6: TThing23;
    F1FA: TThing23;
    F1FE: TThing23;
    F202: TThing23;
    F206: TThing23;
    F20A: TThing23;
    F20E: PGrid8;
    Pad212: Byte;
    F213: ShortInt;
  end;
  POver23 = ^TOver23;
  TCallback23 = function(A0, A1: Word): Word;
  TRec6532 = packed record
    Pad: array[0..$407] of Byte;
    W408: Integer;
    W40A: Integer;
  end;
  PRec6532 = ^TRec6532;
  { Non-owning view of logical DataVal.Data3C00 through 3DCF. }
  TGeometry23 = packed record
    Prefix: array[0..$17F] of Byte;
    Rows: array[0..3, 0..9] of Integer;
  end;

function Const38(P: Pointer): Word;
function Const3A(P: Pointer): Word;
function Const3C(P: Pointer): Word;
function Proc23_02E9(A0, A1: Word; A2: ShortInt; var A3: TOver23): Byte;
procedure Proc23_038D(X, Y: Integer; var MapY, MapX, DX, DY: Integer; var Obj: TOver23);
function Proc23_0422(A0, A1: Word; A2: Pointer): Word;
function Proc23_0443(A0, A1: Word; A2: Pointer): Word;
function Proc23_045F(A0, A1: Word): Word;
function Proc23_04B1(A0, A1: Word): Word;
function Proc23_05F8(A0, A1: Word): Word;
function Proc23_0684(A0, A1: Word): Word;
function Proc23_0786(A0, A1: Word): Word;
function Proc23_07DF(A0, A1: Word): Word;
function Proc23_08A8(A0, A1: Word): Word;
function Proc23_0934(A0, A1: Word): Word;
function Proc23_098C(A0, A1: Word): Word;
function Proc23_0A0A(A0, A1: Word): Word;
function Proc23_0B57(A0, A1: Word): Word;
function Proc23_0C10(A0, A1: Word): Word;
function Proc23_0D18(A0, A1: Word): Word;
function Proc23_0D28(A0, A1: Word): Word;
function Proc23_0D53(A0, A1: Word): Word;
function Proc23_0D63(A0, A1: Word): Word;
function Proc23_0DC2(A0, A1: Word): Word;
function Proc23_0DD2(A0, A1: Word): Word;
procedure Proc23_0EEB(A0, A1, A2, A3: Word; C0, C1: TCallback23; var Obj: TOver23);
procedure Proc23_11B4(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_11E1(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_120E(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_123B(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1268(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1295(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_12C2(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_12EF(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_131C(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1349(var Obj: TOver23);
procedure Proc23_1485(var Obj: TOver23);
procedure Proc23_1504(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1534(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1564(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1594(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_15C4(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_15F4(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1624(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1654(A0, A1, A2, A3: Word; A4: Pointer);
procedure Proc23_1684(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; A6: Pointer);
procedure Proc23_16FA(A0, A1, A2, A3: Word; var Obj: TOver23);
procedure Proc23_171B(A0, A1, A2, A3: Word; var Obj: TOver23);
procedure Proc23_173E(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
procedure Proc23_1765(A0: TSet7; A1, A2, A3, A4: Word; A5, A6: Byte; var A7: TOver23);
procedure Proc23_17CF(A0: TSet7; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
procedure Proc23_1A49(var Obj: TOver23);
procedure Proc23_1A6E(DX, DY: Integer; var Obj: TOver23);
procedure Proc23_1C74(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_1D21(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
procedure Proc23_1E25(var Obj: TOver23);
procedure Proc23_1E4A(A0, A1, A2: Word; var Obj: TOver23);
procedure Proc23_1E73(Value: Word; var Obj: TOver23);
function Proc23_1E96(var Obj: TOver23): LongInt;
function Proc23_1F52(A1: LongInt; var Obj: TOver23): LongInt;
procedure Proc23_200E(var Obj: TOver23);
procedure Proc23_20A5(var Obj: TOver23);
procedure Proc23_20F2(A0: Integer; var Obj: TOver23);
procedure Proc23_216E(A, B: Word; R: POuter);
procedure Proc23_21C7(A0: Integer; A1: Pointer);
procedure Proc23_21FA(A0: Pointer);
procedure Proc23_222B(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_2421(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc23_24A1(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
procedure Proc23_257F(A0, A1, A2: Integer; var Obj: TOver23);
procedure Proc23_25A8(Value: Integer; var Obj: TOver23);
function Proc23_25CB(var Obj: TOver23): LongInt;
function Proc23_26A8(Value: LongInt; var Obj: TOver23): LongInt;
procedure Proc23_2785(var Obj: TOver23);
procedure Proc23_281C(var Obj: TOver23);
procedure Proc23_2869(A0: Integer; var Obj: TOver23);
procedure Proc23_28E5(A, B: Word; R: POuter2);
procedure Proc23_293E(A0: Integer; A1: Pointer);
procedure Proc23_2971(A0: Pointer);
procedure Proc23_29A2;
procedure Proc23_2DD3(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_2E01(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc23_2E99(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
procedure Proc23_303E(A0: ShortInt; var A1: TOver23);
procedure Proc23_31F8(var A0; A1: ShortInt; var A2; var A3: TOver23);
procedure Proc23_3363(Image: TImage; Mode: ShortInt; var Obj: TOver23);
procedure Proc23_346A(var Image; Mode: ShortInt; var Bitmap; var Obj: TOver23);
procedure Proc23_3553(var Obj: TOver23);
procedure Proc23_37F5(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_3AAB(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_3AC3(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_3C9B(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc23_3D2B(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc23_3E73(var Obj: TOver23);
procedure Proc23_3EEE(var Obj: TOver23);
procedure Proc23_3F7F(var Obj: TOver23);
procedure Proc23_3FAB(var Obj: TOver23);
procedure Proc23_4079(A0: POver23);
procedure Proc23_41AD(var Obj: TOver23);
procedure Proc23_4538(A0: POver23);
function Far535A(A0: Byte; A1: Pointer): TThing23;
procedure Far15CD(A0, A1: Pointer);
procedure Far164C(A0: string);
function Far182(A0: Word): Pointer;
procedure Far179D(A0: Word; A1: Pointer);
procedure Far177B(A0: Word; A1: Pointer);
procedure Far56E1(A0: Pointer);
procedure Proc23_4B29(var Obj: TOver23);
procedure Proc23_4C95(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc23_4E34(var A0: file; var A1: TOver23);
procedure Proc23_50DE(var A0: file; var A1: TOver23);
procedure Far22C6(var A0);
function FarE60(A0: Pointer): Pointer;
function Far1F2E(A0: Pointer): Word;
function Far56AC(A0: Pointer): Pointer;
procedure Far335B(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far354B(A0, A1, A2, A3, A4, A5, A6, A7, A8: Word);
function Far1517(A0, A1, A2, A3, A4, A5: Word): Byte;
procedure Far206A(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far17E1(A0: Word; A1: Pointer);
procedure Far17BF(A0: Word; A1: Pointer);
procedure Far2ACE(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far2DD3(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far31C8(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far3B41(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far201C(A0: Pointer);


type
  TUebersichtsmap2 = class(TForm)
    Ueberschriftbild: TImage;
    Umschaltbild: TImage;
    NSScrollbild: TImage;
    Menubild: TImage;
    MapBild: TImage;
    NSScrolltimer: TTimer;
    WOScrolltimer: TTimer;
  private
    State: TOverState23;
  published
    procedure MapBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MapBildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MapBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrolltimerTimer(Sender: TObject);
    procedure WOScrolltimerTimer(Sender: TObject);
    procedure UmschaltbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UmschaltbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenubildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenubildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MenubildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

uses DATEN, DATWIN, GFX, SOUND, MAP, DataVal, WinProcs;

function Const38(P: Pointer): Word;
var
  R: Word;
begin
  R := $38;
  Const38 := R;
end;

function Const3A(P: Pointer): Word;
var
  R: Word;
begin
  R := $3A;
  Const3A := R;
end;

function Const3C(P: Pointer): Word;
var
  R: Word;
begin
  R := $3C;
  Const3C := R;
end;

{ ADDRESS: MAIN 0x001702e9 }
function Proc23_02E9(A0, A1: Word; A2: ShortInt; var A3: TOver23): Byte;
begin
  Proc23_02E9 := Byte(GFX.Proc6_1517(A0, A1,
    A3.F20E^[A3.F213, A2].W0,
    A3.F20E^[A3.F213, A2].W1,
    A3.F20E^[A3.F213, A2].W2,
    A3.F20E^[A3.F213, A2].W3));
end;

{ ADDRESS: MAIN 0x0017038d }
procedure Proc23_038D;
var Half: Integer;
begin
  Half := (X + Integer(Obj.F1B0)) div 2;
  MapX := ((Y + Integer(Obj.F1B2) - Half + 250 + 1000) div 2) - 500;
  DY := (Y + Integer(Obj.F1B2) - Half + 250) mod 2;
  MapY := ((Y + Integer(Obj.F1B2) + Half - 250 + 1000) div 2) - 500;
  DX := (X + Integer(Obj.F1B0)) mod 2;
end;

{ ADDRESS: MAIN 0x00170422 }
function Proc23_0422(A0, A1: Word; A2: Pointer): Word;
begin
  Proc23_0422 := ((A0 - A1 + 250) * 2) - POver23(A2)^.F1B0;
end;

{ ADDRESS: MAIN 0x00170443 }
function Proc23_0443(A0, A1: Word; A2: Pointer): Word;
begin
  Proc23_0443 := (A0 + A1) - POver23(A2)^.F1B2;
end;

{ ADDRESS: MAIN 0x0017045f }
function Proc23_045F;
begin
  if (MapTileA^[A0, A1] = 1) and (MapTileMid^[A0, A1] in Set1358) then
    Proc23_045F := $32
  else
    Proc23_045F := $30;
end;

{ ADDRESS: MAIN 0x001704b1 }
function Proc23_04B1;
var
  Bytes73: array[-3..8] of Byte absolute Pair0070;
begin
  if ((MapTileA^[A0, A1] >= $0A) and (MapTileA^[A0, A1] <= $3A)) or
     ((MapTileA^[A0, A1] >= $5F) and (MapTileA^[A0, A1] <= $64)) then
    Proc23_04B1 := $18
  else if (MapTileA^[A0, A1] > $3A) and (MapTileA^[A0, A1] <= $5E) then
    Proc23_04B1 := $1A
  else if not (MapTileMid^[A0, A1] in Set1358) then
    Proc23_04B1 := (Bytes73[G5514^[A0, A1]] - 1) * 2
  else
    if MapTileA^[A0, A1] = 1 then
      Proc23_04B1 := Proc6_0F53((Integer(Map0^[A0, A1]) - 3) * 2, $24)
    else
      Proc23_04B1 := Map0^[A0, A1] * 2 + $1A;
end;

{ ADDRESS: MAIN 0x001705f8 }
function Proc23_05F8;
begin
  if MapTileMid^[A0, A1] in Set1358 then
  begin
    if MapTileA^[A0, A1] = 1 then
      Proc23_05F8 := $36
    else if (MapTileA^[A0, A1] = 0) or (MapTileA^[A0, A1] = 4) then
      Proc23_05F8 := $34
    else
      Proc23_05F8 := $30;
  end
  else
    Proc23_05F8 := $30;
end;

{ ADDRESS: MAIN 0x00170684 }
function Proc23_0684;
var
  Bytes73: array[-3..8] of Byte absolute Pair0070;
begin
  if ((MapTileA^[A0, A1] >= $0A) and (MapTileA^[A0, A1] <= $3A)) or
     ((MapTileA^[A0, A1] >= $5F) and (MapTileA^[A0, A1] <= $64)) then
    Proc23_0684 := $18
  else if (MapTileA^[A0, A1] > $3A) and (MapTileA^[A0, A1] <= $5E) then
    Proc23_0684 := $1A
  else if not (MapTileMid^[A0, A1] in Set1358) then
    Proc23_0684 := (Bytes73[G5514^[A0, A1]] - 1) * 2
  else
    Proc23_0684 := MapTileC^[A0, A1] * 2;
end;

{ ADDRESS: MAIN 0x00170786 }
function Proc23_0786;
begin
  if (MapTileA^[A0, A1] = 1) or
     ((MapTileA^[A0, A1] >= $19) and (MapTileA^[A0, A1] <= $27)) then
    Proc23_0786 := $32
  else
    Proc23_0786 := $30;
end;

{ ADDRESS: MAIN 0x001707df }
function Proc23_07DF;
begin
  if (MapTileA^[A0, A1] >= $37) and (MapTileA^[A0, A1] <= $5E) then
    Proc23_07DF := $1A
  else if (MapTileA^[A0, A1] = 1) or
          ((MapTileA^[A0, A1] >= $19) and (MapTileA^[A0, A1] <= $27)) then
    Proc23_07DF := Proc6_0F53((Integer(Map0^[A0, A1]) - 3) * 2, $24)
  else
    Proc23_07DF := Map0^[A0, A1] * 2 + $1A;
end;

{ ADDRESS: MAIN 0x001708a8 }
function Proc23_08A8;
begin
  if (MapTileA^[A0, A1] >= $37) and (MapTileA^[A0, A1] <= $5E) then
    Proc23_08A8 := $30
  else if (MapTileA^[A0, A1] = 1) or
          ((MapTileA^[A0, A1] >= $19) and (MapTileA^[A0, A1] <= $27)) then
    Proc23_08A8 := $36
  else
    Proc23_08A8 := $34;
end;

{ ADDRESS: MAIN 0x00170934 }
function Proc23_0934;
begin
  if (MapTileA^[A0, A1] >= $37) and (MapTileA^[A0, A1] <= $5E) then
    Proc23_0934 := $1A
  else
    Proc23_0934 := MapTileC^[A0, A1] * 2;
end;

{ ADDRESS: MAIN 0x0017098c }
function Proc23_098C;
begin
  if not (MapTileMid^[A0, A1] in Set1378) then
    Proc23_098C := $38
  else if (MapTileA^[A0, A1] = 1) and (MapTileMid^[A0, A1] in Set1358) then
    Proc23_098C := $32
  else
    Proc23_098C := $30;
end;

{ ADDRESS: MAIN 0x00170a0a }
function Proc23_0A0A(A0, A1: Word): Word;
begin
  if ((MapTileA^[A0, A1] >= $0A) and (MapTileA^[A0, A1] <= $3A)) or
     ((MapTileA^[A0, A1] >= $5F) and (MapTileA^[A0, A1] <= $64)) then
  begin
    Proc23_0A0A := $18;
    Exit;
  end;
  if (MapTileA^[A0, A1] > $3A) and (MapTileA^[A0, A1] <= $5E) then
  begin
    Proc23_0A0A := $1A;
    Exit;
  end;
  if not (MapTileMid^[A0, A1] in Set1358) then
  Proc23_0A0A := (PArr7372N(G7372)^[MapTileMid^[A0, A1]].W0A shl 1) + 2
  else if MapTileA^[A0, A1] = 1 then
    Proc23_0A0A := Proc6_0F53((Map0^[A0, A1] - 3) * 2, $24)
  else
    Proc23_0A0A := Map0^[A0, A1] * 2 + $1A;
end;

{ ADDRESS: MAIN 0x00170b57 }
function Proc23_0B57;
begin
  if not (MapTileMid^[A0, A1] in Set1378) then
    Proc23_0B57 := $38
  else if MapTileMid^[A0, A1] in Set1358 then
  begin
    if MapTileA^[A0, A1] = 1 then
      Proc23_0B57 := $36
    else if (MapTileA^[A0, A1] = 0) or (MapTileA^[A0, A1] = 4) then
      Proc23_0B57 := $34
    else
      Proc23_0B57 := $30;
  end
  else
    Proc23_0B57 := $30;
end;

{ ADDRESS: MAIN 0x00170c10 }
function Proc23_0C10(A0, A1: Word): Word;
begin
  if ((MapTileA^[A0, A1] >= $0A) and (MapTileA^[A0, A1] <= $3A)) or
     ((MapTileA^[A0, A1] >= $5F) and (MapTileA^[A0, A1] <= $64)) then
  begin
    Proc23_0C10 := $18;
    Exit;
  end;
  if (MapTileA^[A0, A1] > $3A) and (MapTileA^[A0, A1] <= $5E) then
  begin
    Proc23_0C10 := $1A;
    Exit;
  end;
  if not (MapTileMid^[A0, A1] in Set1358) then
  Proc23_0C10 := (PArr7372N(G7372)^[MapTileMid^[A0, A1]].W0A shl 1) + 2
  else
    Proc23_0C10 := MapTileC^[A0, A1] * 2;
end;

{ ADDRESS: MAIN 0x00170d18 }
function Proc23_0D18;
begin
  Proc23_0D18 := $3A;
end;

{ ADDRESS: MAIN 0x00170d28 }
function Proc23_0D28;
begin
  Proc23_0D28 := $24 - (Integer(GFX.Proc6_180D(Integer(A0), Integer(A1))) * $24) div $FF;
end;

{ ADDRESS: MAIN 0x00170d53 }
function Proc23_0D53;
begin
  Proc23_0D53 := $3C;
end;

{ ADDRESS: MAIN 0x00170d63 }
function Proc23_0D63;
begin
  if MapTileMid^[A0, A1] in Set1378 then
    Proc23_0D63 := $24
  else
    Proc23_0D63 := $20 - (Integer(G5518^[A0, A1]) shl 5) div 100;
end;

{ ADDRESS: MAIN 0x00170dc2 }
function Proc23_0DC2;
begin
  Proc23_0DC2 := $38;
end;

{ ADDRESS: MAIN 0x00170dd2 }
function Proc23_0DD2(A0, A1: Word): Word;
begin
  if MapTileMid^[A0, A1] = $0C then
  begin
    Proc23_0DD2 := $1E;
    Exit;
  end;
  if not (MapTileMid^[A0, A1] in Set1378) then
  begin
    if PArr7372N(G7372)^[MapTileMid^[A0, A1]].W0A = 6 then
      Proc23_0DD2 := $20
    else
      Proc23_0DD2 := $22;
  end
  else
  begin
    if ((MapTileA^[A0, A1] >= $0A) and (MapTileA^[A0, A1] <= $3A)) or
       ((MapTileA^[A0, A1] >= $5F) and (MapTileA^[A0, A1] <= $64)) then
    begin
      Proc23_0DD2 := $22;
      Exit;
    end;
    if (MapTileA^[A0, A1] >= $37) and (MapTileA^[A0, A1] <= $5E) then
      Proc23_0DD2 := $20
    else
      Proc23_0DD2 := $24;
  end;
end;

{ ADDRESS: MAIN 0x00170eeb }
procedure Proc23_0EEB;
var
  Col, Row: Integer;
  Spare: array[0..3] of Integer;
  MapX, MapY, DY, DX: Integer;
  Dest, Src: Word;
begin
  Dest := TImage(Obj.F18C).Canvas.Handle;
  Src := TBitmap(Obj.F1D2).Canvas.Handle;
  for Row := 0 to (Integer(A3) - Integer(A1)) div $26 - 1 do
    for Col := 0 to (Integer(A2) - Integer(A0)) div $30 - 1 do
      WinProcs.BitBlt(Dest, Col * $30 + Integer(A0), Row * $26 + Integer(A1),
        $30, $26, Src, 0, 0, $00CC0020);
  for Row := 0 to (Integer(A3) - Integer(A1)) div $26 - 1 do
    WinProcs.BitBlt(Dest,
      ((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0),
      Row * $26 + Integer(A1),
      Integer(A2) - (((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0)),
      $26, Src, 0, 0, $00CC0020);
  for Col := 0 to (Integer(A2) - Integer(A0)) div $30 - 1 do
    WinProcs.BitBlt(Dest, Col * $30 + Integer(A0),
      ((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1),
      $30, Integer(A3) - (((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1)),
      Src, 0, 0, $00CC0020);
  WinProcs.BitBlt(Dest,
    ((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0),
    ((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1),
    Integer(A2) - (((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0)),
    Integer(A3) - (((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1)),
    Src, 0, 0, $00CC0020);
  Row := Integer(A1) - 2;
  while Row <= Integer(A3) + 2 do
  begin
    Col := Integer(A0) - 1;
    while Col <= Integer(A2) + 1 do
    begin
      Proc23_038D(Col, Row, MapY, MapX, DX, DY, Obj);
      if GFX.Proc6_1FC2(MapX, MapY) then
        if MAP.MapTileA^[MapY, MapX] <> 2 then
          WinProcs.BitBlt(Dest, Col - DX, Row - DY - 2,
            2, 2, Src, C0(MapY, MapX), C1(MapY, MapX), $00CC0020);
      Col := Col + 2;
    end;
    Row := Row + 2;
  end;
end;

{ ADDRESS: MAIN 0x001711b4 }
procedure Proc23_11B4;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_045F, Proc23_04B1, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x001711e1 }
procedure Proc23_11E1;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_098C, Proc23_0A0A, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x0017120e }
procedure Proc23_120E;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_0D18, Proc23_0D28, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x0017123b }
procedure Proc23_123B;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_0DC2, Proc23_0DD2, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x00171268 }
procedure Proc23_1268;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_0D53, Proc23_0D63, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x00171295 }
procedure Proc23_1295;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_0786, Proc23_07DF, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x001712c2 }
procedure Proc23_12C2;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_0B57, Proc23_0C10, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x001712ef }
procedure Proc23_12EF;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_05F8, Proc23_0684, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x0017131c }
procedure Proc23_131C;
begin
  Proc23_0EEB(A0, A1, A2, A3, Proc23_08A8, Proc23_0934, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x00171349 }
procedure Proc23_1349;
var
  Src, Dest: Word;
  View: TGeometry23 absolute DataVal.Data3C00;
begin
  Dest := TImage(Obj.F18C).Canvas.Handle;
  Src := TBitmap(Obj.F1D6).Canvas.Handle;
  WinProcs.BitBlt(Dest,
    (PRec6532(P6532)^.W408 * 2 - 1) - Integer(Obj.F1B0) - View.Rows[ShortInt(Pred7c), 6],
    PRec6532(P6532)^.W40A - Integer(Obj.F1B2) - View.Rows[ShortInt(Pred7c), 7],
    View.Rows[ShortInt(Pred7c), 0], View.Rows[ShortInt(Pred7c), 1], Src,
    View.Rows[ShortInt(Pred7c), 2], View.Rows[ShortInt(Pred7c), 3], $008800C6);
  WinProcs.BitBlt(Dest,
    (PRec6532(P6532)^.W408 * 2 - 1) - Integer(Obj.F1B0) - View.Rows[ShortInt(Pred7c), 6],
    PRec6532(P6532)^.W40A - Integer(Obj.F1B2) - View.Rows[ShortInt(Pred7c), 7],
    View.Rows[ShortInt(Pred7c), 0], View.Rows[ShortInt(Pred7c), 1], Src,
    View.Rows[ShortInt(Pred7c), 4], View.Rows[ShortInt(Pred7c), 5], $00660046);
end;

{ ADDRESS: MAIN 0x00171485 }
procedure Proc23_1485;
var
  X, Y: Integer;
  View: TGeometry23 absolute DataVal.Data3C00;
begin
  X := (PRec6532(P6532)^.W408 * 2 - 1) - Integer(Obj.F1B0) - View.Rows[ShortInt(Pred7c), 6];
  Y := PRec6532(P6532)^.W40A - Integer(Obj.F1B2) - View.Rows[ShortInt(Pred7c), 7];
  Proc23_16FA(X - 1, Y - 1,
    View.Rows[ShortInt(Pred7c), 0] + X, View.Rows[ShortInt(Pred7c), 1] + Y, Obj);
end;

{ ADDRESS: MAIN 0x00171504 }
procedure Proc23_1504(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($3F, A0, A1, A2, A3, 0, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x00171534 }
procedure Proc23_1534(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($10, A0, A1, A2, A3, 0, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x00171564 }
procedure Proc23_1564(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($1F, A0, A1, A2, A3, 1, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x00171594 }
procedure Proc23_1594(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($1F, A0, A1, A2, A3, 1, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x001715c4 }
procedure Proc23_15C4(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684(4, A0, A1, A2, A3, 1, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x001715f4 }
procedure Proc23_15F4(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($1F, A0, A1, A2, A3, 1, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x00171624 }
procedure Proc23_1624(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($1F, A0, A1, A2, A3, 1, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x00171654 }
procedure Proc23_1654(A0, A1, A2, A3: Word; A4: Pointer);
begin
  Proc23_1684($1E, A0, A1, A2, A3, 1, A4);
  Far22C6(POver23(A4)^.F18C^);
end;

{ ADDRESS: MAIN 0x00171684 }
procedure Proc23_1684(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; A6: Pointer);
begin
  Proc23_173E(A0,
    Proc23_0422(A1, A2, @POver23(A6)^) - (A4 - A2) * 2,
    Proc23_0443(A1, A2, @POver23(A6)^),
    (A4 - A2) * 2 + Proc23_0422(A3, A4, @POver23(A6)^),
    Proc23_0443(A3, A4, @POver23(A6)^) + 1,
    A5, POver23(A6)^);
end;

{ ADDRESS: MAIN 0x001716fa }
procedure Proc23_16FA;
begin
  Proc23_17CF([0..5], A0, A1, A2, A3, 0, Obj);
end;

{ ADDRESS: MAIN 0x0017171b }
procedure Proc23_171B;
begin
  Proc23_1765([0..5], A0, A1, A2, A3, 0, 0, Obj);
end;

{ ADDRESS: MAIN 0x0017173e }
procedure Proc23_173E(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
begin
  Proc23_1765(TSet7(A0), A1, A2, A3, A4, A5, 1, A6);
end;

{ ADDRESS: MAIN 0x00171765 }
procedure Proc23_1765;
begin
  if A7.F199 in A0 then
  begin
    if A6 <> 0 then
      Proc23_1485(A7);
    Proc23_17CF(A0, A1, A2, A3, A4, A5, A7);
    Proc23_1349(A7);
  end;
end;

{ ADDRESS: MAIN 0x001717cf }
procedure Proc23_17CF(A0: TSet7; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
begin
  if A6.F199 in A0 then
    if A6.F19F = 1 then
    begin
      case A6.F199 of
        0: Proc23_11B4(A1, A2, A3, A4, @A6);
        1: Proc23_11E1(A1, A2, A3, A4, @A6);
        2: if A5 <> 0 then Proc23_120E(A1 - G64BF, A2 - G64BF, G64BF + A3, G64BF + A4, @A6)
           else Proc23_120E(A1, A2, A3, A4, @A6);
        3: if A5 <> 0 then Proc23_123B(A1 - Byte(G64C0), A2 - Byte(G64C0), Byte(G64C0) + A3, Byte(G64C0) + A4, @A6)
           else Proc23_123B(A1, A2, A3, A4, @A6);
        4: Proc23_1268(A1, A2, A3, A4, @A6);
        5: Proc23_1295(A1, A2, A3, A4, @A6);
      end;
    end
    else
    begin
      case A6.F199 of
        0: Proc23_12EF(A1, A2, A3, A4, @A6);
        1: Proc23_12C2(A1, A2, A3, A4, @A6);
        2: if A5 <> 0 then Proc23_120E(A1 - G64BF, A2 - G64BF, G64BF + A3, G64BF + A4, @A6)
           else Proc23_120E(A1, A2, A3, A4, @A6);
        3: if A5 <> 0 then Proc23_123B(A1 - Byte(G64C0), A2 - Byte(G64C0), Byte(G64C0) + A3, Byte(G64C0) + A4, @A6)
           else Proc23_123B(A1, A2, A3, A4, @A6);
        4: Proc23_1268(A1, A2, A3, A4, @A6);
        5: Proc23_131C(A1, A2, A3, A4, @A6);
      end;
    end;
end;

{ ADDRESS: MAIN 0x00171a49 }
procedure Proc23_1A49(var Obj: TOver23);
begin
  Proc23_1765([$0..$5], 0, 0, Obj.F19B, Obj.F19D,
              0, 0, Obj);
end;

{ ADDRESS: MAIN 0x00171a6e }
procedure Proc23_1A6E;
var Dest: Word;
begin
  Dest := TImage(Obj.F18C).Canvas.Handle;
  if Integer(Obj.F1B0) + DX > Obj.F1C6 then
    DX := Obj.F1C6 - Integer(Obj.F1B0)
  else if Integer(Obj.F1B0) + DX < Obj.F1C8 then
    DX := Obj.F1C8 - Integer(Obj.F1B0);
  if Integer(Obj.F1B2) + DY > Obj.F1C0 then
    DY := Obj.F1C0 - Integer(Obj.F1B2)
  else if Integer(Obj.F1B2) + DY < Obj.F1C2 then
    DY := Obj.F1C2 - Integer(Obj.F1B2);
  WinProcs.BitBlt(Dest, Word(Proc6_0EE7(-DX)), Word(Proc6_0EE7(-DY)),
    Obj.F19B - Abs(DX), Obj.F19D - Abs(DY), Dest,
    Word(Proc6_0EE7(DX)), Word(Proc6_0EE7(DY)), $00CC0020);
  Obj.F1B0 := Integer(Obj.F1B0) + DX;
  Obj.F1B2 := Integer(Obj.F1B2) + DY;
  if DX > 0 then
    Proc23_171B(Obj.F19B - DX, 0, Obj.F19B, Obj.F19D, Obj);
  if DX < 0 then
    Proc23_171B(0, 0, -DX, Obj.F19D, Obj);
  if DY > 0 then
    Proc23_171B(Word(Proc6_0EE7(-DX)), Obj.F19D - DY,
      Word(LongInt(Obj.F19B) - Proc6_0EE7(DX)), Obj.F19D, Obj);
  if DY < 0 then
    Proc23_171B(Word(Proc6_0EE7(-DX)), 0,
      Word(LongInt(Obj.F19B) - Proc6_0EE7(DX)), -DY, Obj);
  TImage(Obj.F18C).Refresh;
end;

procedure Proc23_1C74;
begin
end;

procedure Proc23_1D21(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
var
  T1, T2: Word;
begin
  if A2 = 0 then
  begin
    if A6^.F19A = 4 then
      if Far1517(A4, A5, 0, 0, $10, $10) <> 0 then
      begin
        if A6^.F19F = 1 then A6^.F19F := 0 else A6^.F19F := 1;
        Proc23_1A49(A6^);
        Far22C6(A6^.F18C^);
      end;
    if A6^.F19F = 1 then
      T1 := Far1F2E(Far56AC(A6^.F1EE))
    else
      T1 := Far1F2E(Far56AC(A6^.F1EA));
    T2 := Far1F2E(FarE60(A6^.F180));
    Far206A(T2, 0, 0, $10, $10, T1, 0, 0, $CC, $20);
    Far22C6(A6^.F180^);
    Proc20_30B6($A);
    A6^.F19A := 0;
  end;
end;

{ ADDRESS: MAIN 0x00171e25 }
procedure Proc23_1E25;
begin
  Proc23_1E73(Obj.F1B2, Obj);
  Proc23_25A8(Obj.F1B0, Obj);
end;

{ ADDRESS: MAIN 0x00171e4a }
procedure Proc23_1E4A;
begin
  Obj.F1C2 := A0;
  Obj.F1C0 := A1;
  Obj.F1C4 := A2;
  Proc23_200E(Obj);
end;

{ ADDRESS: MAIN 0x00171e73 }
procedure Proc23_1E73;
begin
  Proc23_20A5(Obj);
  Obj.F1C4 := Value;
  Proc23_200E(Obj);
end;

{ ADDRESS: MAIN 0x00171e96 }
function Proc23_1E96(var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, Q: LongInt;
begin
  L1 := Obj.F1C2;
  L2 := Obj.F1C0;
  L3 := Obj.F1C4;
  L4 := 16;
  L5 := TImage(Obj.F184).Height - 16 - 19;
  Q := ((L3 - L1) * (L5 - L4) + (L2 - L1) * L4) div (L2 - L1);
  Proc23_1E96 := Q;
end;

{ ADDRESS: MAIN 0x00171f52 }
function Proc23_1F52(A1: LongInt; var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, P: LongInt;
begin
  L1 := Obj.F1C2;
  L2 := Obj.F1C0;
  P := A1;
  L4 := 16;
  L5 := TImage(Obj.F184).Height - 16 - 19;
  L3 := ((P - L4) * (L2 - L1) + (L5 - L4) * L1) div (L5 - L4);
  Proc23_1F52 := L3;
end;

{ ADDRESS: MAIN 0x0017200e }
procedure Proc23_200E;
var Src, Dest: Word;
begin
  Src := TBitmap(PPtr23(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(Obj.F184).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Word(Proc23_1E96(Obj)), $10, $13, Src, 0, $10, $008800C6);
  WinProcs.BitBlt(Dest, 0, Word(Proc23_1E96(Obj)), $10, $13, Src, $10, $10, $00660046);
  TImage(Obj.F184).Refresh;
end;

{ ADDRESS: MAIN 0x001720a5 }
procedure Proc23_20A5;
begin
  if Obj.F213 = 0 then
    Proc23_31F8(Obj.F184, 7, Obj.F206, Obj)
  else
    Proc23_31F8(Obj.F184, 7, Obj.F20A, Obj);
end;

{ ADDRESS: MAIN 0x001720f2 }
procedure Proc23_20F2;
var T: Integer;
begin
  T := Integer(Obj.F1C4) + A0;
  if T < Obj.F1C2 then
    T := Obj.F1C2
  else if T > Obj.F1C0 then
    T := Obj.F1C0;
  Proc23_20A5(Obj);
  Obj.F1C4 := T;
  Proc23_200E(Obj);
  Proc23_1A6E(0, Integer(Obj.F1C4) - Integer(Obj.F1B2), Obj);
end;

procedure Proc23_216E(A, B: Word; R: POuter);
begin
  case R^.Inner^.Sel of
    0: ;
    1: Proc23_20F2(-5, POver23(R)^);
    2: Proc23_20F2(-30, POver23(R)^);
    3: Proc23_20F2(30, POver23(R)^);
    4: Proc23_20F2(5, POver23(R)^);
  end;
end;

{ ADDRESS: MAIN 0x001721c7 }
procedure Proc23_21C7;
begin
  TUebersichtsmap2(G723A).NSScrolltimer.Tag := A0;
  TUebersichtsmap2(G723A).NSScrolltimer.Enabled := True;
  G0056 := 0;
end;

{ ADDRESS: MAIN 0x001721fa }
procedure Proc23_21FA;
begin
  TUebersichtsmap2(G723A).NSScrolltimer.Tag := 0;
  TUebersichtsmap2(G723A).NSScrolltimer.Enabled := False;
  G0056 := 1;
end;

procedure Proc23_222B;
begin
end;

procedure Proc23_2421;
begin
end;

procedure Proc23_24A1(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
var
  Pad4: LongInt;
begin
  if A6^.F1A7 <> 0 then
  begin
    if A6^.F213 = 0 then
      Proc23_31F8(A6^.F184, 8, A6^.F206, A6^)
    else
      Proc23_31F8(A6^.F184, 8, A6^.F20A, A6^);
    A6^.F1A7 := 0;
    Far22C6(A6^.F184^);
  end;
  if A6^.F1A6 <> 0 then
  begin
    if A6^.F213 = 0 then
      Proc23_31F8(A6^.F184, 6, A6^.F206, A6^)
    else
      Proc23_31F8(A6^.F184, 6, A6^.F20A, A6^);
    A6^.F1A6 := 0;
    Far22C6(A6^.F184^);
  end;
  A6^.F1A5 := 0;
  Proc23_21FA(A6);
end;

{ ADDRESS: MAIN 0x0017257f }
procedure Proc23_257F(A0, A1, A2: Integer; var Obj: TOver23);
begin
  Obj.F1C8 := A0;
  Obj.F1C6 := A1;
  Obj.F1CA := A2;
  Proc23_2785(Obj);
end;

{ ADDRESS: MAIN 0x001725a8 }
procedure Proc23_25A8(Value: Integer; var Obj: TOver23);
begin
  Proc23_281C(Obj);
  Obj.F1CA := Value;
  Proc23_2785(Obj);
end;

{ ADDRESS: MAIN 0x001725cb }
function Proc23_25CB(var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, Q: LongInt;
begin
  L1 := Obj.F1C8;
  L2 := Obj.F1C6;
  L3 := Obj.F1CA;
  L4 := 16;
  L5 := Integer(Obj.F20E^[Obj.F213, 13].W2) - Integer(Obj.F20E^[Obj.F213, 13].W0) + 1;
  Q := ((L3 - L1) * (L5 - L4) + (L2 - L1) * L4) div (L2 - L1);
  Proc23_25CB := Q;
end;

{ ADDRESS: MAIN 0x001726a8 }
function Proc23_26A8(Value: LongInt; var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, P: LongInt;
begin
  L1 := Obj.F1C8;
  L2 := Obj.F1C6;
  P := Value;
  L4 := 16;
  L5 := Integer(Obj.F20E^[Obj.F213, 13].W2) - Integer(Obj.F20E^[Obj.F213, 13].W0) + 1;
  L3 := ((P - L4) * (L2 - L1) + (L5 - L4) * L1) div (L5 - L4);
  Proc23_26A8 := L3;
end;

{ ADDRESS: MAIN 0x00172785 }
procedure Proc23_2785;
var Src, Dest: Word;
begin
  Src := TBitmap(PPtr23(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(Obj.F188).Canvas.Handle;
  WinProcs.BitBlt(Dest, Word(Proc23_25CB(Obj)), 0, $14, $10, Src, 0, 0, $008800C6);
  WinProcs.BitBlt(Dest, Word(Proc23_25CB(Obj)), 0, $14, $10, Src, $14, 0, $00660046);
  TImage(Obj.F188).Refresh;
end;

{ ADDRESS: MAIN 0x0017281c }
procedure Proc23_281C;
begin
  if Obj.F213 = 0 then
    Proc23_31F8(Obj.F188, $0D, Obj.F1FA, Obj)
  else
    Proc23_31F8(Obj.F188, $0D, Obj.F1FE, Obj);
end;

{ ADDRESS: MAIN 0x00172869 }
procedure Proc23_2869;
var T: Integer;
begin
  T := Obj.F1CA + A0;
  if T < Obj.F1C8 then
    T := Obj.F1C8
  else if T > Obj.F1C6 then
    T := Obj.F1C6;
  Proc23_281C(Obj);
  Obj.F1CA := T;
  Proc23_2785(Obj);
  Proc23_1A6E(Obj.F1CA - Integer(Obj.F1B0), 0, Obj);
end;

procedure Proc23_28E5(A, B: Word; R: POuter2);
begin
  case R^.Inner^.Sel of
    0: ;
    1: Proc23_2869(-5, POver23(R)^);
    2: Proc23_2869(-30, POver23(R)^);
    3: Proc23_2869(30, POver23(R)^);
    4: Proc23_2869(5, POver23(R)^);
  end;
end;

{ ADDRESS: MAIN 0x0017293e }
procedure Proc23_293E;
begin
  TUebersichtsmap2(G723A).WOScrolltimer.Tag := A0;
  TUebersichtsmap2(G723A).WOScrolltimer.Enabled := True;
  G0056 := 0;
end;

{ ADDRESS: MAIN 0x00172971 }
procedure Proc23_2971;
begin
  TUebersichtsmap2(G723A).WOScrolltimer.Tag := 0;
  TUebersichtsmap2(G723A).WOScrolltimer.Enabled := False;
  G0056 := 1;
end;

procedure Proc23_29A2;
begin
end;

procedure Proc23_2DD3;
begin
end;

procedure Proc23_2E01;
begin
end;

procedure Proc23_2E99(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
var
  Pad4: LongInt;
begin
  if A6^.F19A = $C then
  begin
    if A6^.F213 = 0 then
      Proc23_31F8(A6^.F188, $C, A6^.F1FA, A6^)
    else
      Proc23_31F8(A6^.F188, $C, A6^.F1FE, A6^);
    Far22C6(A6^.F188^);
  end
  else if A6^.F19A = $E then
  begin
    if A6^.F213 = 0 then
      Proc23_31F8(A6^.F188, $E, A6^.F1FA, A6^)
    else
      Proc23_31F8(A6^.F188, $E, A6^.F1FE, A6^);
    Far22C6(A6^.F188^);
  end
  else if (A6^.F19A >= $10) and (A6^.F19A <= $14) then
  begin
    if Proc23_02E9(A4, A5, A6^.F19A, A6^) <> 0 then
      Proc23_303E(A6^.F19A, A6^);
  end
  else if A6^.F19A = $15 then
  begin
    if A6^.F213 = 0 then
      Proc23_31F8(A6^.F188, $15, A6^.F1FA, A6^)
    else
      Proc23_31F8(A6^.F188, $15, A6^.F1FE, A6^);
    Proc23_3EEE(A6^);
    Far22C6(A6^.F188^);
    Proc20_30B6($A);
    if Proc23_02E9(A4, A5, A6^.F19A, A6^) <> 0 then
      Proc23_3F7F(A6^);
  end;
  A6^.F19A := 0;
  Proc23_2971(A6);
end;

{ ADDRESS: MAIN 0x0017303e }
procedure Proc23_303E(A0: ShortInt; var A1: TOver23);
var
  TB, TA: Word;
begin
  if A0 <> $A then
  begin
    if A1.F198 = A0 then
    begin
      A1.F198 := $A;
      A1.F199 := 5;
    end
    else
    begin
      A1.F198 := A0;
      case A0 of
        $10: A1.F199 := 0;
        $11: A1.F199 := 1;
        $12: A1.F199 := 2;
        $13: A1.F199 := 3;
        $14: A1.F199 := 4;
      end;
    end;
  end;
  if A1.F213 = 0 then
    Proc23_31F8(A1.F188, $F, A1.F1FA, A1)
  else
    Proc23_31F8(A1.F188, $F, A1.F1FE, A1);
  if A1.F198 <> $A then
  begin
    TA := Graphics.TBitmap(A1.F202).Canvas.Handle;
    TB := TImage(A1.F188).Canvas.Handle;
    WinProcs.BitBlt(TB,
      A1.F20E^[A1.F213, A1.F198].W0,
      A1.F20E^[A1.F213, A1.F198].W1,
      $20, $20, TA,
      A1.F1A8^[A1.F198].W0,
      A1.F1A8^[A1.F198].W1,
      $00CC0020);
  end;
  TImage(A1.F188).Refresh;
  Proc23_1A49(A1);
  TImage(A1.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x001731f8 }
procedure Proc23_31F8;
var Dest, Src: Word;
begin
  Dest := TImage(PPtr23(@A0)^).Canvas.Handle;
  Src := TBitmap(PPtr23(@A2)^).Canvas.Handle;
  WinProcs.BitBlt(Dest,
    A3.F20E^[A3.F213, A1].W0,
    A3.F20E^[A3.F213, A1].W1,
    Integer(A3.F20E^[A3.F213, A1].W2) - Integer(A3.F20E^[A3.F213, A1].W0) + 1,
    Integer(A3.F20E^[A3.F213, A1].W3) - Integer(A3.F20E^[A3.F213, A1].W1) + 1,
    Src,
    A3.F20E^[A3.F213, A1].W0,
    A3.F20E^[A3.F213, A1].W1, $00CC0020);
end;

{ ADDRESS: MAIN 0x00173363 }
procedure Proc23_3363;
begin
  Image.Width := Integer(Obj.F20E^[Obj.F213, Mode].W2) -
    Integer(Obj.F20E^[Obj.F213, Mode].W0) + 1;
  Image.Height := Integer(Obj.F20E^[Obj.F213, Mode].W3) -
    Integer(Obj.F20E^[Obj.F213, Mode].W1) + 1;
  Image.Left := Integer(Obj.F20E^[Obj.F213, Mode].W0);
  Image.Top := Integer(Obj.F20E^[Obj.F213, Mode].W1);
end;

{ ADDRESS: MAIN 0x0017346a }
procedure Proc23_346A;
var
  Dest, Src: Word;
begin
  Dest := TImage(PPtr23(@Image)^).Canvas.Handle;
  Src := TBitmap(PPtr23(@Bitmap)^).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0,
    Integer(Obj.F20E^[Obj.F213, Mode].W2) - Integer(Obj.F20E^[Obj.F213, Mode].W0) + 1,
    Integer(Obj.F20E^[Obj.F213, Mode].W3) - Integer(Obj.F20E^[Obj.F213, Mode].W1) + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00173553 }
procedure Proc23_3553;
type
  TText23 = string[255];
  PText23 = ^TText23;
begin
  Proc23_3363(TImage(Obj.F18C), 9, Obj);
  Proc23_3363(Obj.F17C, 1, Obj);
  Proc23_3363(TImage(Obj.F184), 5, Obj);
  Proc23_3363(TImage(Obj.F180), 4, Obj);
  Proc23_3363(TImage(Obj.F188), 10, Obj);
  Obj.F19D := Integer(Obj.F20E^[Obj.F213, 9].W3) - Integer(Obj.F20E^[Obj.F213, 9].W1) + 1;
  Obj.F19B := Integer(Obj.F20E^[Obj.F213, 9].W2) - Integer(Obj.F20E^[Obj.F213, 9].W0) + 1;
  Obj.F1B2 := GFX.Proc6_0F53(Integer(Obj.F1B2), 502 - Obj.F19D);
  Obj.F1B0 := GFX.Proc6_0F53(Integer(Obj.F1B0), 1002 - Obj.F19B);
  Proc23_1E4A(0, 502 - Obj.F19D, Obj.F1B2, Obj);
  Proc23_257F(0, 1002 - Obj.F19B, Obj.F1B0, Obj);
  if Obj.F213 = 0 then
  begin
    Proc23_346A(Obj.F17C, 1, Obj.F1DA, Obj);
    Proc23_346A(Obj.F184, 5, Obj.F206, Obj);
    Proc23_346A(Obj.F188, 10, Obj.F1FA, Obj);
  end
  else
  begin
    Proc23_346A(Obj.F17C, 1, Obj.F1DE, Obj);
    Proc23_346A(Obj.F184, 5, Obj.F20A, Obj);
    Proc23_346A(Obj.F188, 10, Obj.F1FE, Obj);
  end;
  if Obj.F19F = 1 then
    Proc23_346A(Obj.F180, 4, Obj.F1EE, Obj)
  else
    Proc23_346A(Obj.F180, 4, Obj.F1EA, Obj);
  Proc23_3EEE(Obj);
  GFX.Proc6_23D3(Pointer(Obj.F17C), 9, 0, 2,
    Integer(Obj.F20E^[Obj.F213, 1].W2), 1, 1, PText23(Obj.F1AC)^);
end;

procedure Proc23_37F5;
begin
end;

procedure Proc23_3AAB;
begin
end;

procedure Proc23_3AC3;
begin
end;

procedure Proc23_3C9B;
begin
end;

procedure Proc23_3D2B;
begin
end;

{ ADDRESS: MAIN 0x00173e73 }
procedure Proc23_3E73;
begin
  TUebersichtsmap2(@Obj).Height := 0;
  TUebersichtsmap2(@Obj).Width := Integer(Obj.F20E^[Obj.F213, 0].W2) + 1;
  Proc23_3553(Obj);
  Proc23_303E($A, Obj);
  Proc23_1E25(Obj);
  TUebersichtsmap2(@Obj).Height := Integer(Obj.F20E^[Obj.F213, 0].W3) + 1;
end;

{ ADDRESS: MAIN 0x00173eee }
procedure Proc23_3EEE(var Obj: TOver23);
type
  { shortcut: prefix through the referenced caption; expand after bank extent verification. }
  TCaptionPrefix23 = packed record
    Pad00: array[0..$CFF] of Byte;
    Text: string[255];
  end;
  PCaptionPrefix23 = ^TCaptionPrefix23;
begin
  GFX.Proc6_23D3(Obj.F188, 9,
    Obj.F20E^[Obj.F213, 21].W0,
    Integer(Obj.F20E^[Obj.F213, 21].W1) + 8,
    Integer(Obj.F20E^[Obj.F213, 21].W2) - Integer(Obj.F20E^[Obj.F213, 21].W0),
    0, 1, PCaptionPrefix23(PPtr23(@MAP.Pad734E[0])^)^.Text);
end;

{ ADDRESS: MAIN 0x00173f7f }
procedure Proc23_3F7F;
begin
  Proc20_30B6($E);
  TUebersichtsmap2(@Obj).Height := 0;
  DATEN.Proc2_2ADE(5);
  TControl(@MAP.P6532^).BringToFront;
end;

{ ADDRESS: MAIN 0x00173fab }
procedure Proc23_3FAB;
begin
  Obj.F213 := 0;
  if Obj.F24 > 0 then
  begin
    TUebersichtsmap2(@Obj).Height := 0;
    TUebersichtsmap2(@Obj).Width := Integer(Obj.F20E^[Obj.F213, 0].W2) + 1;
    Proc23_3553(Obj);
    Proc23_303E($A, Obj);
    Proc23_1E25(Obj);
    TUebersichtsmap2(@Obj).Height := Integer(Obj.F20E^[Obj.F213, 0].W3) + 1;
  end
  else
  begin
    TUebersichtsmap2(@Obj).Width := Integer(Obj.F20E^[Obj.F213, 0].W2) + 1;
    Proc23_3553(Obj);
    Proc23_303E($A, Obj);
    Proc23_1E25(Obj);
  end;
end;

{ ADDRESS: MAIN 0x00174079 }
procedure Proc23_4079(A0: POver23);
begin
  A0^.F1B0 := Proc6_0F19(Proc6_0F53((PRec6532(P6532)^.W408 + 10) * 2 - A0^.F19B div 2, $3EA - A0^.F19B), 0);
  A0^.F1B2 := Proc6_0F19(Proc6_0F53(PRec6532(P6532)^.W40A + $D - A0^.F19D div 2, $1F6 - A0^.F19D), 0);
  Proc23_1E4A(0, $1F6 - A0^.F19D, A0^.F1B2, A0^);
  Proc23_257F(0, $3EA - A0^.F19B, A0^.F1B0, A0^);
  Proc23_303E($A, A0^);
  Far201C(A0);
  Proc23_1E25(A0^);
  Proc23_3EEE(A0^);
  Far17E1(A0^.F20E^[A0^.F213, 0].W3 + 1, A0);
  Proc20_30B6($D);
end;

{ ADDRESS: MAIN 0x001741ad }
procedure Proc23_41AD;
type
  TPath144_23 = string[144];
  TCaption23 = array[1..1] of string[255];
  PCaption23 = ^TCaption23;
  TTabWords23 = array[16..21, 0..3] of Integer;
  PTabWords23 = ^TTabWords23;
  TGridWords23 = array[0..1, 0..21, 0..3] of Integer;
  PGridWords23 = ^TGridWords23;
var
  I, J, K: ShortInt;
  F: Text;
  Line: string;
  TextPath: TPath144_23 absolute MAP.AuktionTxt;
  DataPath: TPath144_23 absolute MAP.G4DE2;
begin
  {$I-}
  Assign(F, TextPath + 'Uebermap.txt');
  Reset(F);
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for J := 1 to 1 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    PCaption23(Obj.F1AC)^[J] := Line;
  end;
  Close(F);
  Assign(F, DataPath + 'Uebermap.dat');
  Reset(F);
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for J := 16 to 21 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    for K := 0 to 3 do
    begin
      PTabWords23(Obj.F1A8)^[J, K] := StrToInt(Copy(Line, 1, 5));
      Delete(Line, 1, 5);
    end;
  end;
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for I := 0 to 1 do
    for J := 0 to 21 do
    begin
      if not Eof(F) then ReadLn(F, Line) else Halt(0);
      for K := 0 to 3 do
      begin
        PGridWords23(Obj.F20E)^[I, J, K] := StrToInt(Copy(Line, 1, 5));
        Delete(Line, 1, 5);
      end;
    end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00174538 }
procedure Proc23_4538(A0: POver23);
var
  Buf: string;
begin
  A0^.F1D2 := Far535A(1, Ptr($454A, $083F));
  A0^.F1D6 := Far535A(1, Ptr($4567, $083F));
  A0^.F1DA := Far535A(1, Ptr($4584, $083F));
  A0^.F1DE := Far535A(1, Ptr($45A1, $083F));
  A0^.F1E2 := Far535A(1, Ptr($45BE, $083F));
  A0^.F1E6 := Far535A(1, Ptr($45DB, $083F));
  A0^.F1EA := Far535A(1, Ptr($45F8, $083F));
  A0^.F1EE := Far535A(1, Ptr($4615, $083F));
  A0^.F1F2 := Far535A(1, Ptr($4632, $083F));
  A0^.F1F6 := Far535A(1, Ptr($464F, $083F));
  A0^.F1FA := Far535A(1, Ptr($466C, $083F));
  A0^.F1FE := Far535A(1, Ptr($4689, $083F));
  A0^.F202 := Far535A(1, Ptr($46A6, $083F));
  A0^.F206 := Far535A(1, Ptr($46C3, $083F));
  A0^.F20A := Far535A(1, Ptr($46E0, $083F));
  Far15CD(@Buf, @G4F98);
  Far164C('Ueberma2.BMP');
  A0^.F1D2.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('UeRecht.BMP');
  A0^.F1D6.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uebigueb.BMP');
  A0^.F1DA.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uesmaueb.BMP');
  A0^.F1DE.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uebigpre.BMP');
  A0^.F1E2.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uesmapre.BMP');
  A0^.F1E6.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uehoebut.BMP');
  A0^.F1EA.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('ueschbut.BMP');
  A0^.F1EE.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uehoepre.BMP');
  A0^.F1F2.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('ueschpre.BMP');
  A0^.F1F6.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uebigmen.BMP');
  A0^.F1FA.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uesmamen.BMP');
  A0^.F1FE.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uemenpre.BMP');
  A0^.F202.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uebigns.BMP');
  A0^.F206.Slot12;
  Far15CD(@Buf, @G4F98);
  Far164C('uesmans.BMP');
  A0^.F20A.Slot12;
  A0^.F1A8 := Far182($30);
  A0^.F20E := Far182($160);
  A0^.F1AC := Far182($100);
  Proc23_41AD(A0^);
  A0^.F19B := 0;
  A0^.F19D := 0;
  A0^.F1A0 := 0;
  A0^.F1A2 := 0;
  A0^.F213 := 0;
  A0^.F1A4 := 0;
  A0^.F1A5 := 0;
  A0^.F1A6 := 0;
  A0^.F1A7 := 0;
  A0^.F19F := 1;
  A0^.F198 := $0A;
  A0^.F19A := 0;
  A0^.F199 := 5;
  Proc23_3553(A0^);
  Far17E1(0, A0);
  Far17BF(A0^.F20E^[A0^.F213, 0].W2 + 1, A0);
  Far179D(0, A0);
  Far177B(0, A0);
  A0^.F1B0 := Proc6_0F19(Proc6_0F53((PRec6532(P6532)^.W408 + 10) * 2 - A0^.F19B div 2, $3EA - A0^.F19B), 0);
  A0^.F1B2 := Proc6_0F19(Proc6_0F53(PRec6532(P6532)^.W40A + $D - A0^.F19D div 2, $1F6 - A0^.F19D), 0);
  Proc23_1E4A(0, $1F6 - A0^.F19D, A0^.F1B2, A0^);
  Proc23_257F(0, $3EA - A0^.F19B, A0^.F1B0, A0^);
  Far56E1(A0);
end;

function Far535A(A0: Byte; A1: Pointer): TThing23;
begin
end;

procedure Far15CD(A0, A1: Pointer);
begin
end;

procedure Far164C(A0: string);
begin
end;

function Far182(A0: Word): Pointer;
begin
end;

procedure Far179D(A0: Word; A1: Pointer);
begin
end;

procedure Far177B(A0: Word; A1: Pointer);
begin
end;

procedure Far56E1(A0: Pointer);
begin
end;

procedure TThing23.Slot0;
begin
end;

procedure TThing23.Slot1;
begin
end;

procedure TThing23.Slot2;
begin
end;

procedure TThing23.Slot3;
begin
end;

procedure TThing23.Slot4;
begin
end;

procedure TThing23.Slot5;
begin
end;

procedure TThing23.Slot6;
begin
end;

procedure TThing23.Slot7;
begin
end;

procedure TThing23.Slot8;
begin
end;

procedure TThing23.Slot9;
begin
end;

procedure TThing23.Slot10;
begin
end;

procedure TThing23.Slot11;
begin
end;

procedure TThing23.Slot12;
begin
end;

{ ADDRESS: MAIN 0x00174b29 }
procedure Proc23_4B29;
begin
  TUebersichtsmap2(@Obj).Hide;
  Obj.F1D2.Free;
  Obj.F1D6.Free;
  Obj.F1DA.Free;
  Obj.F1DE.Free;
  Obj.F1E2.Free;
  Obj.F1E6.Free;
  Obj.F1EA.Free;
  Obj.F1EE.Free;
  Obj.F1F2.Free;
  Obj.F1F6.Free;
  Obj.F1FA.Free;
  Obj.F1FE.Free;
  Obj.F202.Free;
  Obj.F206.Free;
  Obj.F20A.Free;
  FreeMem(Obj.F1A8, SizeOf(TTab8));
  FreeMem(Obj.F20E, SizeOf(TGrid8));
  FreeMem(Obj.F1AC, $100);
end;

procedure Proc23_4C95;
begin
end;

{ ADDRESS: MAIN 0x00174e34 }
procedure Proc23_4E34(var A0: file; var A1: TOver23);
begin
  BlockWrite(A0, A1.F198, 1);
  BlockWrite(A0, A1.F199, 1);
  BlockWrite(A0, A1.F19A, 1);
  BlockWrite(A0, A1.F19B, 2);
  BlockWrite(A0, A1.F19D, 2);
  BlockWrite(A0, A1.F19F, 1);
  BlockWrite(A0, A1.F1A0, 2);
  BlockWrite(A0, A1.F1A2, 2);
  BlockWrite(A0, A1.F213, 1);
  BlockWrite(A0, A1.F1A4, 1);
  BlockWrite(A0, A1.F1A5, 1);
  BlockWrite(A0, A1.F1A6, 1);
  BlockWrite(A0, A1.F1A7, 1);
  BlockWrite(A0, A1.F1B0, 4);
  BlockWrite(A0, A1.Pad1B4[0], 4);
  BlockWrite(A0, A1.Pad1B4[4], 4);
  BlockWrite(A0, A1.F1BC, 2);
  BlockWrite(A0, A1.F1BE, 2);
  BlockWrite(A0, A1.F1C0, 2);
  BlockWrite(A0, A1.F1C2, 2);
  BlockWrite(A0, A1.F1C4, 2);
  BlockWrite(A0, A1.F1C6, 2);
  BlockWrite(A0, A1.F1C8, 2);
  BlockWrite(A0, A1.F1CA, 2);
  BlockWrite(A0, A1.Pad1CC[0], 4);
  BlockWrite(A0, A1.Pad1CC[4], 2);
  BlockWrite(A0, A1.Pad212, 1);
end;

{$I-}
{ ADDRESS: MAIN 0x001750de }
procedure Proc23_50DE(var A0: file; var A1: TOver23);
begin
  BlockRead(A0, A1.F198, 1);
  BlockRead(A0, A1.F199, 1);
  BlockRead(A0, A1.F19A, 1);
  BlockRead(A0, A1.F19B, 2);
  BlockRead(A0, A1.F19D, 2);
  BlockRead(A0, A1.F19F, 1);
  BlockRead(A0, A1.F1A0, 2);
  BlockRead(A0, A1.F1A2, 2);
  BlockRead(A0, A1.F213, 1);
  BlockRead(A0, A1.F1A4, 1);
  BlockRead(A0, A1.F1A5, 1);
  BlockRead(A0, A1.F1A6, 1);
  BlockRead(A0, A1.F1A7, 1);
  BlockRead(A0, A1.F1B0, 4);
  BlockRead(A0, A1.Pad1B4[0], 4);
  BlockRead(A0, A1.Pad1B4[4], 4);
  BlockRead(A0, A1.F1BC, 2);
  BlockRead(A0, A1.F1BE, 2);
  BlockRead(A0, A1.F1C0, 2);
  BlockRead(A0, A1.F1C2, 2);
  BlockRead(A0, A1.F1C4, 2);
  BlockRead(A0, A1.F1C6, 2);
  BlockRead(A0, A1.F1C8, 2);
  BlockRead(A0, A1.F1CA, 2);
  BlockRead(A0, A1.Pad1CC[0], 4);
  BlockRead(A0, A1.Pad1CC[4], 2);
  BlockRead(A0, A1.Pad212, 1);
end;
{$I+}

procedure Far22C6(var A0);
begin
end;

function FarE60(A0: Pointer): Pointer;
begin
  FarE60 := NIL;
end;

function Far1F2E(A0: Pointer): Word;
begin
  Far1F2E := 0;
end;

function Far56AC(A0: Pointer): Pointer;
begin
  Far56AC := NIL;
end;

procedure Far335B(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far354B(A0, A1, A2, A3, A4, A5, A6, A7, A8: Word);
begin
end;

function Far1517(A0, A1, A2, A3, A4, A5: Word): Byte;
begin
  Far1517 := 0;
end;

procedure Far206A(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far17E1(A0: Word; A1: Pointer);
begin
end;

procedure Far17BF(A0: Word; A1: Pointer);
begin
end;

procedure Far2ACE(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far2DD3(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far31C8(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far3B41(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far201C(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x001737f5 }
procedure TUebersichtsmap2.MapBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TAnchor23 = packed record
    Prefix: array[0..$1CB] of Byte;
    X, Y: Integer;
  end;
  PAnchor23 = ^TAnchor23;
var
  FramePad: LongInt;
  Cursor: TPoint;
  Geometry: TGeometry23 absolute DataVal.Data3C00;
begin
  if Shift = [ssLeft] then
  begin
    Proc23_1485(POver23(Self)^);
    X := X - Geometry.Rows[DataVal.Pred7c, 8];
    Y := Y - Geometry.Rows[DataVal.Pred7c, 9];
    PRec6532(MAP.P6532)^.W408 := (X + Integer(POver23(Self)^.F1B0)) div 2;
    PRec6532(MAP.P6532)^.W40A := Y + Integer(POver23(Self)^.F1B2);
    X := Geometry.Rows[DataVal.Pred7c, 8] + X;
    Y := Geometry.Rows[DataVal.Pred7c, 9] + Y;
    Proc23_1349(POver23(Self)^);
    TImage(POver23(Self)^.F18C).Refresh;
    Proc4_05A7(@MAP.P6532^);
    Proc4_04B0(@MAP.P6532^);
  end
  else if Shift = [ssRight] then
  begin
    PAnchor23(Self)^.X := TUebersichtsmap2(MAP.G723A).Left + TImage(POver23(Self)^.F18C).Left +
      (Integer(State.F20E^[State.F213, 9].W2) - Integer(State.F20E^[State.F213, 9].W0)) div 2;
    PAnchor23(Self)^.Y := TUebersichtsmap2(MAP.G723A).Top + TImage(POver23(Self)^.F18C).Top +
      (Integer(State.F20E^[State.F213, 9].W3) - Integer(State.F20E^[State.F213, 9].W1)) div 2;
    WinProcs.GetCursorPos(Cursor);
    Proc23_1A6E(-PAnchor23(Self)^.X + Cursor.X, -PAnchor23(Self)^.Y + Cursor.Y, POver23(Self)^);
    Proc23_1E25(POver23(Self)^);
    TImage(POver23(Self)^.F18C).Refresh;
  end;
end;

{ ADDRESS: MAIN 0x001739b1 }
procedure TUebersichtsmap2.MapBildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  FramePadA, FramePadB: LongInt;
  Geometry: TGeometry23 absolute DataVal.Data3C00;
begin
  if X < 0 then Exit;
  if X > POver23(Self)^.F18C^.W22 then Exit;
  if Y < 0 then Exit;
  if Y > POver23(Self)^.F18C^.W24 then Exit;
  if Shift <> [ssLeft] then Exit;
  Proc23_1485(POver23(Self)^);
  X := X - Geometry.Rows[DataVal.Pred7c, 8];
  Y := Y - Geometry.Rows[DataVal.Pred7c, 9];
  PRec6532(MAP.P6532)^.W408 := (X + Integer(POver23(Self)^.F1B0)) div 2;
  PRec6532(MAP.P6532)^.W40A := Y + Integer(POver23(Self)^.F1B2);
  X := Geometry.Rows[DataVal.Pred7c, 8] + X;
  Y := Geometry.Rows[DataVal.Pred7c, 9] + Y;
  Proc23_1349(POver23(Self)^);
  TImage(POver23(Self)^.F18C).Refresh;
  Proc4_05A7(@MAP.P6532^);
  Proc4_04B0(@MAP.P6532^);
end;

{ ADDRESS: MAIN 0x00173aab }
procedure TUebersichtsmap2.MapBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then Proc4_04B0(@MAP.P6532^);
end;

{ ADDRESS: MAIN 0x0017222b }
procedure TUebersichtsmap2.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var Src, Dest: Word;
begin
  if Y < 16 then
  begin
    Src := Graphics.TBitmap(PPtr23(@MAP.Pad5FE4[$3E])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
    State.F1A6 := 1;
    NSScrollbild.Refresh;
    SOUND.Proc20_30B6(9);
    Proc23_20F2(-5, POver23(Self)^);
    Proc23_21C7(1, @POver23(Self)^);
  end
  else if NSScrollbild.Height - 16 <= Y then
  begin
    Src := Graphics.TBitmap(PPtr23(@MAP.Pad5FE4[$42])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, $00CC0020);
    State.F1A7 := 1;
    NSScrollbild.Refresh;
    SOUND.Proc20_30B6(9);
    Proc23_20F2(5, POver23(Self)^);
    Proc23_21C7(4, @POver23(Self)^);
  end
  else if Y < Proc23_1E96(POver23(Self)^) then
  begin
    Proc23_20F2(-30, POver23(Self)^);
    SOUND.Proc20_30B6(9);
    Proc23_21C7(2, @POver23(Self)^);
  end
  else if Y > Proc23_1E96(POver23(Self)^) + 15 then
  begin
    Proc23_20F2(30, POver23(Self)^);
    SOUND.Proc20_30B6(9);
    Proc23_21C7(3, @POver23(Self)^);
  end
  else
  begin
    State.F1BE := Y - Proc23_1E96(POver23(Self)^);
    SOUND.Proc20_30B6(9);
    State.F1A5 := 1;
  end;
end;

{ ADDRESS: MAIN 0x00172421 }
procedure TUebersichtsmap2.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  T: Integer;
begin
  if ssLeft in Shift then
    if State.F1A5 <> 0 then
    begin
      T := Y - Integer(State.F1BE);
      if T < 0 then
        T := 0
      else if NSScrollbild.Height - 14 < T then
        T := NSScrollbild.Height - 14;
      Proc23_20F2(Integer(Proc23_1F52(T, POver23(Self)^) - Integer(State.F1B2)),
                  POver23(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x001724a1 }
procedure TUebersichtsmap2.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  { Native unused four-byte frame. }
  Pad4: LongInt;
begin
  if State.F1A7 <> 0 then begin
    if State.F213 = 0 then
      Proc23_31F8(NSScrollbild, 8, State.F206, POver23(Self)^)
    else
      Proc23_31F8(NSScrollbild, 8, State.F20A, POver23(Self)^);
    State.F1A7 := 0;
    NSScrollbild.Refresh;
  end;
  if State.F1A6 <> 0 then begin
    if State.F213 = 0 then
      Proc23_31F8(NSScrollbild, 6, State.F206, POver23(Self)^)
    else
      Proc23_31F8(NSScrollbild, 6, State.F20A, POver23(Self)^);
    State.F1A6 := 0;
    NSScrollbild.Refresh;
  end;
  State.F1A5 := 0;
  Proc23_21FA(@POver23(Self)^);
end;

{ ADDRESS: MAIN 0x0017216e }
procedure TUebersichtsmap2.NSScrolltimerTimer(Sender: TObject);
begin
  case POuter(Self)^.Inner^.Sel of
    0: ;
    1: Proc23_20F2(-5, POver23(Self)^);
    2: Proc23_20F2(-30, POver23(Self)^);
    3: Proc23_20F2(30, POver23(Self)^);
    4: Proc23_20F2(5, POver23(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x001728e5 }
procedure TUebersichtsmap2.WOScrolltimerTimer(Sender: TObject);
begin
  case POuter2(Self)^.Inner^.Sel of
    1: Proc23_2869(-5, POver23(Self)^);
    2: Proc23_2869(-30, POver23(Self)^);
    3: Proc23_2869(30, POver23(Self)^);
    4: Proc23_2869(5, POver23(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x00171c74 }
procedure TUebersichtsmap2.UmschaltbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Src, Dest: Word;
begin
  if Button = mbLeft then begin
    if State.F19F = 1 then
      Src := Graphics.TBitmap(Pointer(State.F1F6)).Canvas.Handle
    else
      Src := Graphics.TBitmap(Pointer(State.F1F2)).Canvas.Handle;
    Dest := Umschaltbild.Canvas.Handle;
    State.F19A := 4;
    WinProcs.BitBlt(Dest, 0, 0, $10, $10, Src, 0, 0, $00CC0020);
    Umschaltbild.Refresh;
    Proc20_30B6(8);
  end;
end;

{ ADDRESS: MAIN 0x00171d21 }
procedure TUebersichtsmap2.UmschaltbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Src, Dest: Word;
begin
  if Button = mbLeft then begin
    if State.F19A = 4 then
      if GFX.Proc6_1517(X, Y, 0, 0, $10, $10) then begin
        if State.F19F = 1 then State.F19F := 0 else State.F19F := 1;
        Proc23_1A49(POver23(Self)^);
        MapBild.Refresh;
      end;
    if State.F19F = 1 then
      Src := Graphics.TBitmap(Pointer(State.F1EE)).Canvas.Handle
    else
      Src := Graphics.TBitmap(Pointer(State.F1EA)).Canvas.Handle;
    Dest := Umschaltbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, $10, $10, Src, 0, 0, $00CC0020);
    Umschaltbild.Refresh;
    Proc20_30B6($A);
    State.F19A := 0;
  end;
end;

{ ADDRESS: MAIN 0x001729a2 }
procedure TUebersichtsmap2.MenubildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var T1, T2: Word;
begin
  if Button <> mbLeft then Exit;
  if Proc23_02E9(X, Y, $0C, POver23(Self)^) <> 0 then
  begin
    T1 := Far1F2E(Far56AC(G602A));
    T2 := Far1F2E(FarE60(POver23(Self)^.F188));
    Far2ACE(T2, 0, 0, $10, $10, T1, 0, 0, $CC, $20);
    POver23(Self)^.F19A := $0C;
    Far22C6(POver23(Self)^.F188);
    Proc20_30B6(9);
    Proc23_2869(-5, POver23(Self)^);
    Proc23_293E(1, Self);
  end
  else if Proc23_02E9(X, Y, $0E, POver23(Self)^) <> 0 then
  begin
    T1 := Far1F2E(Far56AC(G602E));
    T2 := Far1F2E(FarE60(POver23(Self)^.F188));
    Far2DD3(T2, POver23(Self)^.F20E^[POver23(Self)^.F213, 14].W0, 0, $10, $10, T1, 0, 0, $CC, $20);
    POver23(Self)^.F19A := $0E;
    Far22C6(POver23(Self)^.F188);
    Proc20_30B6(9);
    Proc23_2869(5, POver23(Self)^);
    Proc23_293E(4, Self);
  end
  else if Proc23_02E9(X, Y, $0D, POver23(Self)^) <> 0 then
  begin
    if X < Proc23_25CB(POver23(Self)^) then
    begin
      Proc23_2869(-$1E, POver23(Self)^);
      Proc20_30B6(9);
      Proc23_293E(2, Self);
    end
    else if X > Proc23_25CB(POver23(Self)^) + 15 then
    begin
      Proc23_2869($1E, POver23(Self)^);
      Proc20_30B6(9);
      Proc23_293E(3, Self);
    end
    else
    begin
      POver23(Self)^.F1BC := X - Proc23_25CB(POver23(Self)^);
      Proc20_30B6(9);
      POver23(Self)^.F19A := $0D;
    end;
  end
  else if Proc23_02E9(X, Y, $10, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $10;
    Proc20_30B6(9);
  end
  else if Proc23_02E9(X, Y, $11, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $11;
    Proc20_30B6(9);
  end
  else if Proc23_02E9(X, Y, $12, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $12;
    Proc20_30B6(9);
  end
  else if Proc23_02E9(X, Y, $13, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $13;
    Proc20_30B6(9);
  end
  else if Proc23_02E9(X, Y, $14, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $14;
    Proc20_30B6(9);
  end
  else if Proc23_02E9(X, Y, $15, POver23(Self)^) <> 0 then
  begin
    T1 := Far1F2E(Far56AC(POver23(Self)^.F202));
    T2 := Far1F2E(FarE60(POver23(Self)^.F188));
    Far31C8(T2,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W0,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W1,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W2 - POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W0,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W3 - POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W1 + 1,
            T1,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W0 - POver23(Self)^.F20E^[POver23(Self)^.F213, 16].W0,
            0, $CC, $20);
    Proc23_3EEE(POver23(Self)^);
    POver23(Self)^.F19A := $15;
    Far22C6(POver23(Self)^.F188);
    Proc20_30B6(8);
  end;
end;

{ ADDRESS: MAIN 0x00172e01 }
procedure TUebersichtsmap2.MenubildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  T, NewPos: Integer;
  { Native unused stack slot. }
  Pad6: Integer;
begin
  if ssLeft in Shift then
    if State.F19A = $0D then begin
      T := X - State.F1BC;
      if T < 0 then T := 0
      else if Integer(State.F20E^[State.F213, 13].W2) - $0E < T then
        T := Integer(State.F20E^[State.F213, 13].W2) - $0E;
      NewPos := Integer(Proc23_26A8(T, POver23(Self)^));
      Proc23_2869(NewPos - Integer(State.F1B0), POver23(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x00172e99 }
procedure TUebersichtsmap2.MenubildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var FramePad: LongInt;
begin
  case State.F19A of
    12:
    begin
      if State.F213 = 0 then
        Proc23_31F8(Menubild, 12, State.F1FA, POver23(Self)^)
      else
        Proc23_31F8(Menubild, 12, State.F1FE, POver23(Self)^);
      Menubild.Refresh;
    end;
    14:
    begin
      if State.F213 = 0 then
        Proc23_31F8(Menubild, 14, State.F1FA, POver23(Self)^)
      else
        Proc23_31F8(Menubild, 14, State.F1FE, POver23(Self)^);
      Menubild.Refresh;
    end;
    16..20:
      if Proc23_02E9(X, Y, State.F19A, POver23(Self)^) <> 0 then
        Proc23_303E(State.F19A, POver23(Self)^);
    21:
    begin
      if State.F213 = 0 then
        Proc23_31F8(Menubild, 21, State.F1FA, POver23(Self)^)
      else
        Proc23_31F8(Menubild, 21, State.F1FE, POver23(Self)^);
      Proc23_3EEE(POver23(Self)^);
      Menubild.Refresh;
      SOUND.Proc20_30B6(10);
      if Proc23_02E9(X, Y, State.F19A, POver23(Self)^) <> 0 then
        Proc23_3F7F(POver23(Self)^);
    end;
  end;
  State.F19A := 0;
  Proc23_2971(@POver23(Self)^);
end;

{ ADDRESS: MAIN 0x00173ac3 }
procedure TUebersichtsmap2.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var Dest, Src: Word;
begin
  if Integer(State.F20E^[State.F213, 2].W2) >= X then
  begin
    if ssLeft in Shift then
    begin
      State.F19A := 2;
      Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
      Dest := Ueberschriftbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
      Ueberschriftbild.Refresh;
      SOUND.Proc20_30B6(8);
    end;
  end
  else if Integer(State.F20E^[State.F213, 3].W0) <= X then
  begin
    if ssLeft in Shift then
    begin
      State.F19A := 3;
      if State.F213 = 0 then
        Src := Graphics.TBitmap(State.F1E6).Canvas.Handle
      else
        Src := Graphics.TBitmap(State.F1E2).Canvas.Handle;
      Dest := Ueberschriftbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, State.F20E^[State.F213, 3].W0, 0, 16, 16, Src, 0, 0, $00CC0020);
      Ueberschriftbild.Refresh;
      SOUND.Proc20_30B6(8);
    end;
  end
  else
  begin
    State.F19A := 1;
    WinProcs.GetCursorPos(PPoint(@State.Pad1B4)^);
    PPoint(@State.Pad1B4)^.X := PPoint(@State.Pad1B4)^.X - TUebersichtsmap2(MAP.G723A).Left;
    PPoint(@State.Pad1B4)^.Y := PPoint(@State.Pad1B4)^.Y - TUebersichtsmap2(MAP.G723A).Top;
    TUebersichtsmap2(MAP.G723A).ClientHeight := 16;
    State.Pad212 := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00173c9b }
procedure TUebersichtsmap2.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  TDrag23 = packed record
    Pad00: array[0..$1B3] of Byte;
    Origin, Cursor: TPoint;
  end;
  PDrag23 = ^TDrag23;
begin
  if ssLeft in Shift then
    if State.F19A = 1 then begin
      WinProcs.GetCursorPos(PDrag23(Self)^.Cursor);
      Left := Integer(GFX.Proc6_0F53(LongInt(Integer(MAP.W54FC) - Width),
        GFX.Proc6_0F19(0, LongInt(PDrag23(Self)^.Cursor.X - PDrag23(Self)^.Origin.X))));
      Top := Integer(GFX.Proc6_0F53(LongInt(Integer(MAP.W54FE) - Height),
        GFX.Proc6_0F19(0, LongInt(PDrag23(Self)^.Cursor.Y - PDrag23(Self)^.Origin.Y))));
    end;
end;

{ ADDRESS: MAIN 0x00173d2b }
procedure TUebersichtsmap2.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if State.F19A = 2 then
  begin
    Proc23_31F8(Ueberschriftbild, 2, State.F1DE, POver23(Self)^);
    Ueberschriftbild.Refresh;
    Proc20_30B6($A);
    if Proc23_02E9(X, Y, 2, POver23(Self)^) <> 0 then
      Proc23_3F7F(POver23(Self)^);
  end
  else if State.F19A = 3 then
  begin
    if State.F213 = 0 then
      Proc23_31F8(Ueberschriftbild, 3, State.F1DA, POver23(Self)^)
    else
      Proc23_31F8(Ueberschriftbild, 3, State.F1DE, POver23(Self)^);
    Ueberschriftbild.Refresh;
    Proc20_30B6($A);
    if Proc23_02E9(X, Y, 3, POver23(Self)^) <> 0 then
    begin
      if State.F213 = 0 then State.F213 := 1 else State.F213 := 0;
      Proc23_3E73(POver23(Self)^);
    end;
  end
  else if State.F19A = 1 then
    if State.Pad212 = 0 then
      Height := Integer(State.F20E^[State.F213, 0].W3) + 1;
  State.F19A := 0;
end;

{ ADDRESS: MAIN 0x00174c95 }
procedure TUebersichtsmap2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
{$F-}
{ ADDRESS: MAIN 0x00174c59 }
procedure Proc23_4C59(DX, DY: Integer);
begin
  Proc23_1A6E(DX, DY, POver23(Self)^);
  Proc23_1E25(POver23(Self)^);
  MapBild.Refresh;
end;
{$F+}
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $31, $70: Proc23_303E($10, POver23(Self)^);
      $32, $71: Proc23_303E($11, POver23(Self)^);
      $33, $72: Proc23_303E($12, POver23(Self)^);
      $34, $73: Proc23_303E($13, POver23(Self)^);
      $35, $74: Proc23_303E($14, POver23(Self)^);
      $23, $61: Proc23_4C59(-20, 20);
      $28, $62: Proc23_4C59(0, 20);
      $22, $63: Proc23_4C59(20, 20);
      $25, $64: Proc23_4C59(-20, 0);
      $27, $66: Proc23_4C59(20, 0);
      $24, $67: Proc23_4C59(-20, -20);
      $26, $68: Proc23_4C59(0, -20);
      $21, $69: Proc23_4C59(20, -20);
      $0D, $1B: Proc23_3F7F(POver23(Self)^);
      $20: TControl(@MAP.P6532^).BringToFront;
    else
      DATWIN.Proc4_2E09(Pointer(Sender), @Key, Shift, @MAP.P6532^);
    end
  else if Shift = [ssAlt] then
    if Key = $73 then begin
      Key := $FF;
      Proc23_3F7F(POver23(Self)^);
    end;
end;
{ Synthetic CallersInit23 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
