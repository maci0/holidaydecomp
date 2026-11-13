unit GELD;
{ Reconstructed scaffold, holiday.exe code segment 14 (15560 bytes).
  This is form unit for TGeldmenuform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TGeldmenuform, 3 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  PFar14 = ^TFar14;
  TFour14 = packed record
    Lo: Word;
    Hi: Word;
  end;
  TFar14 = packed record
    Pad: array[0..$48] of Byte;
    Items: array[0..255] of TFour14;
  end;
  TFar14L = packed record
    Head: array[0..$23] of Byte;
    W24: SmallInt;
    Tail: array[0..34] of Byte;
    Items: array[0..255] of LongInt;
  end;
  PFar14L = ^TFar14L;
  TRec14 = record
    Filler: array[0..379] of Byte;
    At17C: Pointer;
    At180: Pointer;
    At184: Pointer;
  end;
  PRec14 = ^TRec14;
  TItem0DEA = packed record
    W0: Word;
    W2: Word;
    W4: Word;
    W6: Word;
  end;
  PTItems0DEA = ^TItems0DEA;
  TItems0DEA = array[0..255] of TItem0DEA;
  TInner0DEA = packed record
    Pad: array[0..$3FF] of Byte;
    Str400: String;
    Str500: String;
  end;
  PInner0DEA = ^TInner0DEA;
  TInner3 = packed record
    Str0: String;
  end;
  PInner3 = ^TInner3;
  TRec0DEA = packed record
    Pad: array[0..$188] of Byte;
    F189: PInner0DEA;
    F18D: PInner3;
    PadB: array[0..$500] of Byte;
    Items: PTItems0DEA;
  end;
  PRec0DEA = ^TRec0DEA;
  TThing38 = packed record W: Word; end;
  PThing38 = ^TThing38;
  TThing300 = packed record W: Word; end;
  PThing300 = ^TThing300;
  TThing3B27 = packed record W: Word; end;
  PThing3B27 = ^TThing3B27;
  TRec2AB8 = packed record
    Pad: array[0..$1F8] of Byte;
    A: LongInt;
    B: LongInt;
    C: LongInt;
  end;
  T2D1345 = array[0..119, 1..8] of LongInt;
  TTab1345 = packed record
    Tab: T2D1345;
    Gap: array[0..7] of Byte;
    F08: Byte;
    F09: Byte;
  end;
  PTab1345 = ^TTab1345;
  TRec1345 = packed record
    Pad1: array[0..$24A] of Byte;
    Ptr24B: PChar;
  end;
  TThing14B4 = packed record
    W: Word;
  end;
  PThing14B4 = ^TThing14B4;
  TRec14B4 = packed record
    Pad1: array[0..$17F] of Byte;
    F180: PThing14B4;
    Pad2: array[0..$8A] of Byte;
    F20F: PThing14B4;
  end;
    TAcc1452 = packed record
    Head: array[0..$23] of Byte;
    W24: SmallInt;
    Tail: array[0..34] of Byte;
    Items: array[0..$6A] of LongInt;
    Acc: LongInt;
  end;
  PAcc1452 = ^TAcc1452;
  TRec3B27 = packed record
    Pad1: array[0..$24A] of Byte;
    Ptr24B: PThing3B27;
    Pad2: array[0..$448] of Byte;
  end;
  TRec300 = packed record
    Pad0: array[0..$17F] of Byte;
    F180: PThing300;
    Pad1: array[0..3] of Byte;
    F188: Byte;
    Pad2: array[0..$7B] of Byte;
    F205: Byte;
    Pad3: array[0..$490] of Byte;
    F697: Byte;
  end;
  PRec300 = ^TRec300;
  TRec38D2 = packed record
    Pad0: array[0..$188] of Byte;
    F189: Pointer;
    F18D: Pointer;
    Pad1: array[0..$7d] of Byte;
    F20F: PThing38;
    F213: PThing38;
    F217: PThing38;
    F21B: PThing38;
    PadGap: array[0..$7] of Byte;
    F227: PThing38;
    F22B: PThing38;
    F22F: PThing38;
    F233: PThing38;
    F237: PThing38;
    Pad2: array[0..$f] of Byte;
    F24B: Pointer;
    Pad3: array[0..$442] of Byte;
    F692: Pointer;
  end;
  TObj14 = object
    pad: array[1..392] of Byte;
    kind: Byte;
    gap: array[1..138] of Byte;
    f213: Pointer;
    f217: Pointer;
    f21B: Pointer;
    f21F: Pointer;
    f223: Pointer;
    function Pick(mode: ShortInt): Pointer;
  end;
  TCompanyNames14 = array[0..7] of String[20];
  PCompanyNames14 = ^TCompanyNames14;
  TTaxNames14 = array[0..5] of String[20];
  PTaxNames14 = ^TTaxNames14;
  TNameBanks14 = packed record
    Pad: array[0..$55] of Byte;
    Companies: PCompanyNames14; Taxes: PTaxNames14; Tail: Word;
  end;
  TTaxModeData14 = packed record
    Pad: array[0..$69] of Byte; Current: Byte; Tail: array[0..20] of Byte;
  end;
  TAccountValues14 = array[$52..$6E] of LongInt;
  TCurrentStats14 = packed record Pad: array[0..$190] of Byte; Values: TAccountValues14; end;
  PCurrentStats14 = ^TCurrentStats14;

  TFinanceHistory14 = packed record
    Rows: array[0..119, 1..8] of LongInt;
    MaxValue, MinValue: LongInt;
    Count, First: Byte;
  end;
  TFinanceHistories14 = array[2..5] of TFinanceHistory14;
  PFinanceHistories14 = ^TFinanceHistories14;

function ItemAt14(P: PFar14; N: Byte): TFour14;
procedure Proc14_01E8(A0, A1: Word);
procedure Proc14_01FC(P: Pointer);
function Proc14_0294(A0: Word; A1: Word; A2: ShortInt; var A3: TRec0DEA): Byte;
function Far6D7(A0, A1, A2, A3, A4, A5: Word): Byte;
function Far35A6(A0: Pointer; A1: Pointer; A2: Pointer): Boolean;
procedure Far381(var A0: TThing300);
procedure Far3C2(var A0: TThing300);
procedure Far403(var A0: TThing300);
procedure Far444(var A0: TThing300);
procedure Far484(var A0: TThing300);
procedure Far4C4(var A0: TThing300);
procedure Far546(var A0: TThing300);
function Far372(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
function Far3B3(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
function Far3F4(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
function Far435(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
function Far475(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
function Far4B5(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
procedure Far39D(A0: Byte; var A1: TRec300);
procedure Far3DE(A0: Byte; var A1: TRec300);
procedure Far41F(A0: Byte; var A1: TRec300);
procedure Far45F(A0: Byte; var A1: TRec300);
procedure Far49F(A0: Byte; var A1: TRec300);
procedure Far4FE(A0: Byte; var A1: TRec300);
procedure Far3C9(A0: Byte);
procedure Far40A(A0: Byte);
procedure Far44B(A0: Byte);
procedure Far48B(A0: Byte);
procedure Far4CB(A0: Byte);
procedure Far54D(A0: Byte);
procedure Proc14_0AD5(A, B, C: LongInt; D: Byte);
function Proc14_0B76(k: ShortInt; P: PRec14): Pointer;
function Proc14_0C8B(N: Byte; var P: TRec0DEA): Word;
function Proc14_0CBD(N: Byte; var P: TRec0DEA): Word;
function FarCCD(A0: Byte; A1: Pointer): Pointer;
function Far14C5(A0: Pointer): Pointer;
function FarCD8(A0: Pointer): Word;
function FarCFF(A0: Byte; A1: Pointer): Pointer;
function FarCE3(A0: Pointer): Pointer;
function Far119D(A0: Pointer): Word;
procedure Proc14_0CEF(A0: ShortInt; P: PRec0DEA);
procedure Far12DA(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Proc14_0DEA(S: ShortInt; R: ShortInt; Q: String; var P: TRec0DEA);
procedure FarF2F(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
procedure FarFA1(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
procedure Far1013(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
procedure Far1085(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
procedure Far10FA(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
procedure Far1375(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
procedure Proc14_1100(A0: Byte; var A1: TRec0DEA);
procedure Proc14_1178(N: ShortInt; var P: TRec0DEA);
function Proc14_1345(A0: Byte; var A1: TRec1345): LongInt;
function Far19B6(A0: LongInt; A1, A2: Word): Byte;
function Proc14_13F1(X: ShortInt; P: PFar14L): LongInt;
procedure Proc14_1419(I: ShortInt; N: LongInt; G: PFar14L);
procedure Proc14_1452(P: Pointer);
procedure Far14AE(var A0: TAcc1452);
procedure Far15BD(var A0: TAcc1452);
procedure Proc14_14B4(A0: Byte; A1: Word; A2: Word; var A3: TRec14B4);
function Far1FB3(var A0: TThing14B4): Pointer;
function Far14E2(var A0: TThing14B4): Word;
function Far14ED(var A0: TThing14B4): Pointer;
function Far1F96(var A0: TThing14B4): Word;
procedure Far20A8(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far15FD(A0: Byte; A1, A2: Word; A3: Pointer);
procedure Far169D(A0: Byte; A1, A2: Word; A3: Pointer);
procedure Far165D(A0, A1: Word; A2: Pointer);
procedure Far1975(A0: Word; A1: Pointer);
function Far1639(A0: Byte; A1: Double): Word;
function Far16FE(A0: Byte; A1: Word; A2: Double): Word;
procedure Proc14_151B(K: Byte; D, C, B, A: Integer; var P: TFar14);
procedure Proc14_16B7(var A0: TRec300);
procedure Proc14_1BA5(var A0: TRec300);
procedure Proc14_1D1F(var A0: TRec300);
procedure Proc14_1EEB(var P: TRec300);
procedure Far1F73(var A0: TThing300);
procedure Proc14_1F3F(var P: TRec300);
procedure Proc14_1F79(var P: TRec0DEA);
procedure Proc14_20E7(A0: Byte; var P: TRec300);
procedure Proc14_210A(A0: Pointer);
procedure Proc14_2617(var P: TFar14L);
procedure Proc14_2630(var P: TFar14L);
procedure Proc14_2653(P: PFar14L);
procedure Proc14_269D(P: PFar14L);
procedure Proc14_270F(var A0: TRec300);
procedure Proc14_28D3(var A0: TRec300);
procedure Proc14_2AB8(var P: TRec2AB8);
function Far2AD4(A0: Word): LongInt;
function Far2AEF(A0: Word): LongInt;
function Far2AF8(A0: Word): LongInt;
function Far317B(A0: Word): LongInt;
procedure Proc14_2B11(A0: Byte; var P: TRec300);
procedure Proc14_2B3A(var P: TRec300);
procedure Proc14_2BB4(P: Pointer);
procedure Proc14_2BFA(var P: TRec0DEA);
procedure Proc14_2E6C(P: Pointer);
procedure Proc14_38D2(var P: TRec38D2);
procedure FarFFFF(var A0: TRec38D2);
procedure Far3908(A0: Pointer; A1: Word);
procedure Far391D(A0: Pointer; A1: Word);
procedure Far3932(A0: Pointer; A1: Word);
procedure Far3941(A0: Pointer; A1: Word);
procedure Far3950(var A0: TThing38);
procedure Far395F(var A0: TThing38);
procedure Far396E(var A0: TThing38);
procedure Far397D(var A0: TThing38);
procedure Far398C(var A0: TThing38);
procedure Far399B(var A0: TThing38);
procedure Far39AA(var A0: TThing38);
procedure Far39B9(var A0: TThing38);
procedure Far3B41(var A0: TThing38);
procedure Proc14_3B27(var A0, A1: TRec3B27);
procedure Far3B5A(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3B73(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3B8C(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3BA5(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3BBE(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3BD7(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3BF2(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3C12(var A0: TRec3B27; var A1: TThing3B27; A2: Word; A3: Pointer);
procedure Proc14_3BF8(var A0, A1: TRec3B27);
procedure Far3C2B(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3C44(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3C5D(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3C76(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3C8F(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3CA8(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure Far3CC3(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
procedure FarCB7(var A0: TRec3B27; var A1: TThing3B27; A2: Word; A3: Pointer);


type
  TGeldmenuform = class(TForm)
    UeberschriftImage: TImage;
    BildImage: TImage;
    MenuImage: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..1574] of Byte;
  published
    procedure BildimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenuImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure MenuImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
  end;

implementation

uses ABRECHNE, DATEN, DATWIN, GFX, KOMPASS, SEG15, MENU, SOUND, SEG24, OPTION, WinProcs, WinTypes,
  MAP, DataVal;

function ItemAt14(P: PFar14; N: Byte): TFour14;
begin
  ItemAt14 := P^.Items[N];
end;

{ ADDRESS: MAIN 0x000e01e8 }
procedure Proc14_01E8;
begin
  MENU.Proc16_0EA8(Seg(PChar(GFX.PPtr6(@MAP.G6FB4)^)^),
    Ofs(PChar(GFX.PPtr6(@MAP.G6FB4)^)^));
end;

{ ADDRESS: MAIN 0x000e01fc }
procedure Proc14_01FC(P: Pointer);
type
  TGetPrice14 = function: LongInt;
  TGetPriceBits14 = packed record
    case Byte of 0: (Address: Pointer); 1: (Invoke: TGetPrice14);
  end;
  TDrawPrice14 = procedure(Image, BitmapRef, Receiver: Pointer);
  TVMTPrice14 = packed record Pad: array[0..$17] of Byte; Draw: TDrawPrice14; end;
  PVMTPrice14 = ^TVMTPrice14;
  TPriceInput14 = packed record Pad: array[0..$10E] of Byte; Mode: Byte; end;
  PPriceInput14 = ^TPriceInput14;
  TPriceCaption14 = packed record
    Bounds: array[0..8] of Byte; VMT: Word; Text: String; Tail: array[0..3] of Byte;
  end;
  TPriceForm14 = packed record
    Pad0: array[0..$17F] of Byte; Image: TImage;
    Pad184: array[0..$8E] of Byte; Bitmap213: Graphics.TBitmap;
    Pad217: array[0..$36B] of Byte; Caption: TPriceCaption14;
  end;
  PPriceForm14 = ^TPriceForm14;
  TPriceLabels14 = array[0..5] of String;
  PPriceLabels14 = ^TPriceLabels14;
const
  CaptionSize14 = 1 div Ord(SizeOf(TPriceCaption14) = $10F);
  FormSize14 = 1 div Ord(SizeOf(TPriceForm14) = $692);
  { shortcut: typed return view until the owner exports the native function. }
  GetPrice14: TGetPriceBits14 = (Address: @ABRECHNE.Proc1_062C);
begin
  DataVal.Pair0070[2] := PPriceInput14(P)^.Mode;
  PPriceForm14(MAP.G6F04)^.Caption.Text :=
    GFX.Proc6_11A0(GetPrice14.Invoke) + '_' +
    PPriceLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5];
  PVMTPrice14(Ptr(DSeg, PPriceForm14(MAP.G6F04)^.Caption.VMT))^.Draw(
    PPriceForm14(MAP.G6F04)^.Image,
    @PPriceForm14(MAP.G6F04)^.Bitmap213,
    @PPriceForm14(MAP.G6F04)^.Caption);
  OPTION.PDispatch(@PPriceForm14(MAP.G6F04)^.Caption)^.Slot4(
    PPriceForm14(MAP.G6F04)^.Image);
end;

{ ADDRESS: MAIN 0x000e0294 }
function Proc14_0294(A0: Word; A1: Word; A2: ShortInt; var A3: TRec0DEA): Byte;
begin
  Result := Far6D7(A0, A1, A3.Items^[A2].W0, A3.Items^[A2].W2,
                   A3.Items^[A2].W4, A3.Items^[A2].W6);
end;

function Far6D7(A0, A1, A2, A3, A4, A5: Word): Byte;
begin
  Far6D7 := 0;
end;

function Far35A6(A0: Pointer; A1: Pointer; A2: Pointer): Boolean;
begin
Far35A6 := False;
end;

procedure Far381(var A0: TThing300);
begin
end;

procedure Far3C2(var A0: TThing300);
begin
end;

procedure Far403(var A0: TThing300);
begin
end;

procedure Far444(var A0: TThing300);
begin
end;

procedure Far484(var A0: TThing300);
begin
end;

procedure Far4C4(var A0: TThing300);
begin
end;

procedure Far546(var A0: TThing300);
begin
end;

function Far372(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
begin
Far372 := False;
end;

function Far3B3(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
begin
Far3B3 := False;
end;

function Far3F4(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
begin
Far3F4 := False;
end;

function Far435(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
begin
Far435 := False;
end;

function Far475(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
begin
Far475 := False;
end;

function Far4B5(A0: Pointer; A1: Byte; var A2: TRec300): Boolean;
begin
Far4B5 := False;
end;

procedure Far39D(A0: Byte; var A1: TRec300);
begin
end;

procedure Far3DE(A0: Byte; var A1: TRec300);
begin
end;

procedure Far41F(A0: Byte; var A1: TRec300);
begin
end;

procedure Far45F(A0: Byte; var A1: TRec300);
begin
end;

procedure Far49F(A0: Byte; var A1: TRec300);
begin
end;

procedure Far4FE(A0: Byte; var A1: TRec300);
begin
end;

procedure Far3C9(A0: Byte);
begin
end;

procedure Far40A(A0: Byte);
begin
end;

procedure Far44B(A0: Byte);
begin
end;

procedure Far48B(A0: Byte);
begin
end;

procedure Far4CB(A0: Byte);
begin
end;

procedure Far54D(A0: Byte);
begin
end;

procedure Proc14_0AD5(A, B, C: LongInt; D: Byte);
var
  W: Word;
begin
end;

{ ADDRESS: MAIN 0x000e0b76 }
function Proc14_0B76(k: ShortInt; P: PRec14): Pointer;
begin
  if (k >= $11) and (k <= $75) then
    Result := P^.At180
  else if (k >= 8) and (k <= $10) then
    Result := P^.At184
  else if (k >= 4) and (k <= 7) then
    Result := P^.At17C;
end;

{ ADDRESS: MAIN 0x000e0be5 }
function TObj14.Pick(mode: ShortInt): Pointer;
begin
  if (mode >= 17) and (mode <= 117) then
  begin
    case kind of
      0: Pick := f213;
      1: Pick := f217;
    else
      Pick := f21B;
    end;
    Exit;
  end;
  if (mode >= 8) and (mode <= 16) then
    Pick := f21F
  else if (mode >= 4) and (mode <= 7) then
    Pick := f223;
end;

{ ADDRESS: MAIN 0x000e0c8b }
function Proc14_0C8B(N: Byte; var P: TRec0DEA): Word;
begin
  Proc14_0C8B := FarCD8(Far14C5(FarCCD(N, @P)));
end;

{ ADDRESS: MAIN 0x000e0cbd }
function Proc14_0CBD(N: Byte; var P: TRec0DEA): Word;
begin
  Proc14_0CBD := Far119D(FarCE3(FarCFF(N, @P)));
end;

function FarCCD(A0: Byte; A1: Pointer): Pointer;
begin
  FarCCD := NIL;
end;

function Far14C5(A0: Pointer): Pointer;
begin
  Far14C5 := NIL;
end;

function FarCD8(A0: Pointer): Word;
begin
  FarCD8 := 0;
end;

function FarCFF(A0: Byte; A1: Pointer): Pointer;
begin
  FarCFF := NIL;
end;

function FarCE3(A0: Pointer): Pointer;
begin
  FarCE3 := NIL;
end;

function Far119D(A0: Pointer): Word;
begin
  Far119D := 0;
end;

{ ADDRESS: MAIN 0x000e0cef }
procedure Proc14_0CEF(A0: ShortInt; P: PRec0DEA);
var
  Vcbd: Word;
  Vc8b: Word;
begin
  Vcbd := Proc14_0CBD(A0, P^);
  Vc8b := Proc14_0C8B(A0, P^);
  Far12DA(Vc8b,
          P^.Items^[A0].W0,
          P^.Items^[A0].W2,
          P^.Items^[A0].W4 - P^.Items^[A0].W0 + 1,
          P^.Items^[A0].W6 - P^.Items^[A0].W2 + 1,
          Vcbd,
          P^.Items^[A0].W0,
          P^.Items^[A0].W2,
          $CC,
          $20);
end;

procedure Far12DA(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

{ ADDRESS: MAIN 0x000e0dea }
procedure Proc14_0DEA(S: ShortInt; R: ShortInt; Q: String; var P: TRec0DEA);
var
  T: Pointer;
begin
  case R of
    4, 7, 5, 6:
      Proc14_0CEF(S, @P);
  end;
  T := Proc14_0B76(S, PRec14(@P));
  case R of
    2, 6:
      FarF2F(T, 9, P.Items^[S].W0, P.Items^[S].W2,
             P.Items^[S].W4 - P.Items^[S].W0 + 1, 0, 0, Q);
    1, 5, 9:
      FarFA1(T, 9, P.Items^[S].W0, P.Items^[S].W2,
             P.Items^[S].W4 - P.Items^[S].W0 + 1, 0, 1, Q);
    3:
      Far1013(T, 1, P.Items^[S].W0, P.Items^[S].W2,
              P.Items^[S].W4 - P.Items^[S].W0 + 1, 0, 1, Q);
    0, 4:
      Far1085(T, 9, P.Items^[S].W0, P.Items^[S].W2,
              P.Items^[S].W4 - P.Items^[S].W0 + 1, 0, 2, Q);
    7:
      Far10FA(T, 11, P.Items^[S].W0, P.Items^[S].W2,
              P.Items^[S].W4 - P.Items^[S].W0 + 1, 0, 2, Q);
    8:
      Far1375(T, 9, P.Items^[S].W0 + 1, P.Items^[S].W2 + 1,
              P.Items^[S].W4 - P.Items^[S].W0 + 1, 0, 1, Q);
  end;
end;

procedure FarF2F(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
begin
end;

procedure FarFA1(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
begin
end;

procedure Far1013(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
begin
end;

procedure Far1085(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
begin
end;

procedure Far10FA(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
begin
end;

procedure Far1375(A0: Pointer; A1, A2, A3, A4, A5, A6: Word; A7: String);
begin
end;

{ ADDRESS: MAIN 0x000e1100 }
procedure Proc14_1100(A0: Byte; var A1: TRec0DEA);
begin
  Proc14_0CEF(A0, @A1);
  case A0 of
    $17: Proc14_0DEA($20, 9, A1.F189^.Str400, A1);
    $18: Proc14_0DEA($21, 9, A1.F189^.Str500, A1);
    $0F: Proc14_0DEA($10, 9, A1.F18D^.Str0, A1);
  end;
end;

{ ADDRESS: MAIN 0x000e1178 }
procedure Proc14_1178(N: ShortInt; var P: TRec0DEA);
type PImages14 = ^TRec38D2;
var Src, Dst: Word;
begin
  Dst := Proc14_0C8B(Byte(N), P);
  case N of
    5: Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
    $17, $18: Src := Graphics.TBitmap(PImages14(@P)^.F22B).Canvas.Handle;
    $14, $12: Src := Graphics.TBitmap(PImages14(@P)^.F22F).Canvas.Handle;
    $15, $13: Src := Graphics.TBitmap(PImages14(@P)^.F237).Canvas.Handle;
    $F: Src := Graphics.TBitmap(PImages14(@P)^.F233).Canvas.Handle;
  end;
  WinProcs.BitBlt(Dst, P.Items^[N].W0, P.Items^[N].W2,
    P.Items^[N].W4 - P.Items^[N].W0 + 1,
    P.Items^[N].W6 - P.Items^[N].W2 + 1, Src, 0, 0, SRCCOPY);
  case N of
    $17: Proc14_0DEA($20, 8, P.F189^.Str400, P);
    $18: Proc14_0DEA($21, 8, P.F189^.Str500, P);
    $F: Proc14_0DEA($10, 8, P.F18D^.Str0, P);
  end;
end;

{ ADDRESS: MAIN 0x000e1345 }
function Proc14_1345(A0: Byte; var A1: TRec1345): LongInt;
var
  I: Byte;
  T: Byte;
  Acc: LongInt;
  Base: PTab1345;
begin
  Base := PTab1345(A1.Ptr24B + $1E14);
  Acc := 0;
  for I := 1 to Far19B6(LongInt(Base^.F08), 0, $C) do
    Acc := Acc + Base^.Tab
      [(Byte(Base^.F08) + Byte(Base^.F09) - I) mod 120, A0];
  Result := Acc;
end;

function Far19B6(A0: LongInt; A1, A2: Word): Byte;
begin
  Far19B6 := 0;
end;

{ ADDRESS: MAIN 0x000e13f1 }
function Proc14_13F1(X: ShortInt; P: PFar14L): LongInt;
begin
  Proc14_13F1 := P^.Items[X];
end;

{ ADDRESS: MAIN 0x000e1419 }
procedure Proc14_1419(I: ShortInt; N: LongInt; G: PFar14L);
begin
  G^.Items[I] := G^.Items[I] + N;
end;

{ ADDRESS: MAIN 0x000e1452 }
procedure Proc14_1452(P: Pointer);
var
  I: ShortInt;
begin
  PAcc1452(P)^.Acc := 0;
  for I := $5F to $6A do
    PAcc1452(P)^.Acc := PAcc1452(P)^.Acc + PAcc1452(P)^.Items[I];
  Far14AE(PAcc1452(P)^);
  Far15BD(PAcc1452(P)^);
end;

procedure Far14AE(var A0: TAcc1452);
begin
end;

procedure Far15BD(var A0: TAcc1452);
begin
end;

{ ADDRESS: MAIN 0x000e14b4 }
procedure Proc14_14B4(A0: Byte; A1: Word; A2: Word; var A3: TRec14B4);
var
  W1: Word;
  W2: Word;
begin
  W1 := Far14E2(PThing14B4(Far1FB3(A3.F180^))^);
  W2 := Far1F96(PThing14B4(Far14ED(A3.F20F^))^);
  Far20A8(W1, A1, A2, 2, 2, W2, (A0 - 1) * 2, 0, $CC, $20);
end;

function Far1FB3(var A0: TThing14B4): Pointer;
begin
  Far1FB3 := nil;
end;

function Far14E2(var A0: TThing14B4): Word;
begin
  Far14E2 := 0;
end;

function Far14ED(var A0: TThing14B4): Pointer;
begin
  Far14ED := nil;
end;

function Far1F96(var A0: TThing14B4): Word;
begin
  Far1F96 := 0;
end;

procedure Far20A8(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far15FD(A0: Byte; A1, A2: Word; A3: Pointer);
begin
end;

procedure Far169D(A0: Byte; A1, A2: Word; A3: Pointer);
begin
end;

procedure Far165D(A0, A1: Word; A2: Pointer);
begin
end;

procedure Far1975(A0: Word; A1: Pointer);
begin
end;

function Far1639(A0: Byte; A1: Double): Word;
begin
  Far1639 := 0;
end;

function Far16FE(A0: Byte; A1: Word; A2: Double): Word;
begin
  Far16FE := 0;
end;

{ ADDRESS: MAIN 0x000e151b }
procedure Proc14_151B(K: Byte; D, C, B, A: Integer; var P: TFar14);
var
  i: Integer;
  tmp: Integer;
  Step: Double;
  T: Double;
  U: Double;
begin
  if Abs(C - A) > Abs(D - B) then
  begin
    if C > A then
    begin
      tmp := C;
      C := A;
      A := tmp;
      tmp := D;
      D := B;
      B := tmp;
    end;
    U := B - D;
    Step := U / (A - C);
    T := D;
    Far15FD(K, D, C, @P);
    for i := C + 1 to A do
    begin
      T := T + Step;
      Far165D(Far1639(K, T), i, @P);
    end;
  end
  else
  begin
    U := A - C;
    Step := U / (B - D);
    T := C;
    Far169D(K, D, C, @P);
    for i := D + 1 to B do
    begin
      T := T + Step;
      Far1975(Far16FE(K, i, T), @P);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e16b7 }
procedure Proc14_16B7(var A0: TRec300);
type
  PRec1345 = ^TRec1345;
  TGraphColors14 = array[-3..8] of Byte;
  TCalendar14 = GFX.TCell6;
  PCalendar14 = ^TCalendar14;
  TGraphLabels14 = array[0..5] of String; PGraphLabels14 = ^TGraphLabels14;
const
  HistorySize14 = 1 div Ord(SizeOf(TFinanceHistory14) = $F0A);
  HistoriesSize14 = 1 div Ord(SizeOf(TFinanceHistories14) = $3C28);
var
  Scale, Origin, Span, Bottom, Top: Double;
  Width, Series, Sample: LongInt;
  Colors: TGraphColors14 absolute DataVal.Pair0070;
begin
  case A0.F188 of
    2..5:
      with PFinanceHistories14(PRec1345(@A0)^.Ptr24B)^[ShortInt(A0.F188)] do
      begin
        Span := MaxValue div 2 - MinValue div 2;
        if Span <> 0 then
        begin
          Bottom := Integer(PRec0DEA(@A0)^.Items^[111].W6) - 1;
          Top := Integer(PRec0DEA(@A0)^.Items^[111].W2);
          Scale := (Top - Bottom) / Span / 2;
          Origin := (MaxValue * Bottom - MinValue * Top) / Span / 2;
          Width := Integer(PRec0DEA(@A0)^.Items^[111].W4) - 1 - Integer(PRec0DEA(@A0)^.Items^[111].W0);
          for Series := DataVal.Data1400[$79] downto 1 do
            for Sample := 1 to Count - 1 do
              Proc14_151B(Colors[Series],
                Integer(PRec0DEA(@A0)^.Items^[111].W0) + (Sample - 1) * Width div (Count - 1),
                Round(Rows[(First + Sample - 1) mod 120, Series] * Scale + Origin),
                Integer(PRec0DEA(@A0)^.Items^[111].W0) + Sample * Width div (Count - 1),
                Round(Rows[(First + Sample) mod 120, Series] * Scale + Origin),
                PFar14(@A0)^);
        end;
        Proc14_0DEA($74, 2, GFX.Proc6_0263(120, PCalendar14(MAP.G65D6)^) + ' ' +
          GFX.Proc6_02EF(10, GFX.PCur6(MAP.G65D6)^), PRec0DEA(@A0)^);
        Proc14_0DEA($75, 0, GFX.Proc6_032C(PCalendar14(MAP.G65D6)^) + ' ' +
          GFX.Proc6_0357(GFX.PCur6(MAP.G65D6)^), PRec0DEA(@A0)^);
        case A0.F188 of
          2, 3:
          begin
            Proc14_0DEA($71, 2, GFX.Proc6_11A0(MaxValue) + '_' +
              PGraphLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
            Proc14_0DEA($72, 2, GFX.Proc6_11A0((MaxValue + MinValue) div 2) + '_' +
              PGraphLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
            Proc14_0DEA($73, 2, GFX.Proc6_11A0(MinValue) + '_' +
              PGraphLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
          end;
          4, 5:
          begin
            Proc14_0DEA($71, 0, IntToStr(MaxValue), PRec0DEA(@A0)^);
            Proc14_0DEA($72, 0, IntToStr((MaxValue + MinValue) div 2), PRec0DEA(@A0)^);
            Proc14_0DEA($73, 0, IntToStr(MinValue), PRec0DEA(@A0)^);
          end;
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000e1ba5 }
procedure Proc14_1BA5(var A0: TRec300);
begin
  case A0.F188 of
    0: ;
    1: begin
      if PChar(@A0)[$69F] <> #0 then
        OPTION.PDispatch(@A0.F697)^.Slot3(A0.F180, @A0.Pad3[$11]);
      if PChar(@A0)[$36D] <> #0 then
        OPTION.PDispatch(@A0.Pad3[$15F])^.Slot3(A0.F180, @A0.Pad3[$11]);
      if PChar(@A0)[$47C] <> #0 then
        OPTION.PDispatch(@A0.Pad3[$26E])^.Slot3(A0.F180, @A0.Pad3[$11]);
      if PChar(@A0)[$58B] <> #0 then
        OPTION.PDispatch(@A0.Pad3[$37D])^.Slot3(A0.F180, @A0.Pad3[$11]);
    end;
  else
    begin
      if PChar(@A0)[$69F] <> #0 then
        OPTION.PDispatch(@A0.F697)^.Slot3(A0.F180, @A0.Pad3[$15]);
      if PChar(@A0)[$36D] <> #0 then
        OPTION.PDispatch(@A0.Pad3[$15F])^.Slot3(A0.F180, @A0.Pad3[$15]);
      if PChar(@A0)[$47C] <> #0 then
        OPTION.PDispatch(@A0.Pad3[$26E])^.Slot3(A0.F180, @A0.Pad3[$15]);
      if PChar(@A0)[$58B] <> #0 then
        OPTION.PDispatch(@A0.Pad3[$37D])^.Slot3(A0.F180, @A0.Pad3[$15]);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e1d1f }
procedure Proc14_1D1F(var A0: TRec300);
type
  TGetCaption14 = function: LongInt;
  TGetCaptionBits14 = packed record
    case Byte of 0: (Address: Pointer); 1: (Invoke: TGetCaption14);
  end;
  TPaintHeader14 = packed record Bounds: array[0..7] of Byte; Flag: Byte; VMT: Word; end;
  TPaintCaption14 = packed record Header: TPaintHeader14; Text: String; Tail: array[0..3] of Byte; end;
  TPaintForm14 = packed record
    Pad0: array[0..$17F] of Byte; Image: TImage;
    Pad184: array[0..$8E] of Byte; Bitmap213: Graphics.TBitmap;
    Pad217: array[0..$14D] of Byte; Caption365: TPaintHeader14;
    Pad370: array[0..$103] of Byte; Caption474: TPaintHeader14;
    Pad47F: array[0..$103] of Byte; Caption583: TPaintCaption14;
    Pad692: array[0..4] of Byte; Caption697: TPaintHeader14;
  end;
  PPaintForm14 = ^TPaintForm14;
  TPaintBitmap14 = procedure(Image, BitmapRef, Receiver: Pointer);
  TPaintVMT14 = packed record Pad: array[0..$17] of Byte; Draw: TPaintBitmap14; end;
  PPaintVMT14 = ^TPaintVMT14;
  TPaintLabels14 = array[0..5] of String; PPaintLabels14 = ^TPaintLabels14;
const
  CaptionSize14 = 1 div Ord(SizeOf(TPaintCaption14) = $10F);
  HeaderSize14 = 1 div Ord(SizeOf(TPaintHeader14) = $B);
  FormViewSize14 = 1 div Ord(SizeOf(TPaintForm14) = $6A2);
  { shortcut: typed return view until the owner exports the native function. }
  GetCaption14: TGetCaptionBits14 = (Address: @ABRECHNE.Proc1_062C);
begin
  case A0.F188 of
    0:
    begin
      if PPaintForm14(@A0)^.Caption697.Flag = 0 then
        OPTION.PDispatch(@PPaintForm14(@A0)^.Caption697)^.Slot2(PPaintForm14(@A0)^.Image);
      PPaintVMT14(Ptr(DSeg, PPaintForm14(@A0)^.Caption697.VMT))^.Draw(
        PPaintForm14(@A0)^.Image, @PPaintForm14(@A0)^.Bitmap213, @PPaintForm14(@A0)^.Caption697);
      OPTION.PDispatch(@PPaintForm14(@A0)^.Caption697)^.Slot4(PPaintForm14(@A0)^.Image);
      if PPaintForm14(@A0)^.Caption365.Flag = 0 then
        OPTION.PDispatch(@PPaintForm14(@A0)^.Caption365)^.Slot2(PPaintForm14(@A0)^.Image);
      PPaintVMT14(Ptr(DSeg, PPaintForm14(@A0)^.Caption365.VMT))^.Draw(
        PPaintForm14(@A0)^.Image, @PPaintForm14(@A0)^.Bitmap213, @PPaintForm14(@A0)^.Caption365);
      OPTION.PDispatch(@PPaintForm14(@A0)^.Caption365)^.Slot4(PPaintForm14(@A0)^.Image);
      if PPaintForm14(@A0)^.Caption474.Flag = 0 then
        OPTION.PDispatch(@PPaintForm14(@A0)^.Caption474)^.Slot2(PPaintForm14(@A0)^.Image);
      PPaintVMT14(Ptr(DSeg, PPaintForm14(@A0)^.Caption474.VMT))^.Draw(
        PPaintForm14(@A0)^.Image, @PPaintForm14(@A0)^.Bitmap213, @PPaintForm14(@A0)^.Caption474);
      OPTION.PDispatch(@PPaintForm14(@A0)^.Caption474)^.Slot4(PPaintForm14(@A0)^.Image);
      PPaintForm14(@A0)^.Caption583.Text := GFX.Proc6_11A0(GetCaption14.Invoke) + '_' +
        PPaintLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5];
      if PPaintForm14(@A0)^.Caption583.Header.Flag = 0 then
        OPTION.PDispatch(@PPaintForm14(@A0)^.Caption583)^.Slot2(PPaintForm14(@A0)^.Image);
      PPaintVMT14(Ptr(DSeg, PPaintForm14(@A0)^.Caption583.Header.VMT))^.Draw(
        PPaintForm14(@A0)^.Image, @PPaintForm14(@A0)^.Bitmap213, @PPaintForm14(@A0)^.Caption583);
      OPTION.PDispatch(@PPaintForm14(@A0)^.Caption583)^.Slot4(PPaintForm14(@A0)^.Image);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e1eeb }
procedure Proc14_1EEB(var P: TRec300);
begin
  Proc14_1BA5(P);
  Proc14_0CEF($11, @P);
  Proc14_28D3(P);
  Proc14_270F(P);
  Proc14_16B7(P);
  Proc14_1D1F(P);
  Far1F73(P.F180^);
end;

procedure Far1F73(var A0: TThing300);
begin
end;

{ ADDRESS: MAIN 0x000e1f3f }
procedure Proc14_1F3F;
type
  TMessageSlots14 = array[0..14] of String;
  PMessageSlots14 = ^TMessageSlots14;
begin
  Proc14_0CEF(4, PRec0DEA(@P));
  Proc14_0DEA(7, 3, PMessageSlots14(GFX.PPtr6(@MAP.Pad734E)^)^[14], PRec0DEA(@P)^);
  TImage(PRec14(@P)^.At180).Refresh;
end;

{ ADDRESS: MAIN 0x000e1f79 }
procedure Proc14_1F79(var P: TRec0DEA);
type
  PSelectionPaint14 = ^TSelectionPaint14;
  TSelectionPaint14 = packed record
    Pad0: array[0..$183] of Byte;
    MenuImage: TImage;
    Mode: ShortInt;
    Pad189: array[0..$9D] of Byte;
    Bitmap227: Graphics.TBitmap;
    Pad22B: array[0..$23] of Byte;
    Dispatch: OPTION.TDispatch;
    Pad25A: array[0..$437] of Byte;
    Items: PTItems0DEA;
  end;
  TSelectedItems14 = array[0..5] of ShortInt;
const
  PaintViewSize14 = 1 div Ord(SizeOf(TSelectionPaint14) = $696);
  SelectedItem14: TSelectedItems14 = (9, 10, 11, 12, 13, 14);
var Src, Dst: Word; N: ShortInt;
begin
  Proc14_0CEF(8, PRec0DEA(@PSelectionPaint14(@P)^));
  Src := PSelectionPaint14(@P)^.Bitmap227.Canvas.Handle;
  Dst := PSelectionPaint14(@P)^.MenuImage.Canvas.Handle;
  N := SelectedItem14[PSelectionPaint14(@P)^.Mode];
  WinProcs.BitBlt(Dst,
    PSelectionPaint14(@P)^.Items^[N].W0, PSelectionPaint14(@P)^.Items^[N].W2,
    PSelectionPaint14(@P)^.Items^[N].W4 - PSelectionPaint14(@P)^.Items^[N].W0 + 1,
    PSelectionPaint14(@P)^.Items^[N].W6 - PSelectionPaint14(@P)^.Items^[N].W2 + 1,
    Src, PSelectionPaint14(@P)^.Items^[N].W0 - PSelectionPaint14(@P)^.Items^[9].W0,
    PSelectionPaint14(@P)^.Items^[N].W2 - PSelectionPaint14(@P)^.Items^[9].W2, SRCCOPY);
  Proc14_1100($F, P);
  OPTION.PDispatch(@PSelectionPaint14(@P)^.Dispatch)^.Slot4(PSelectionPaint14(@P)^.MenuImage);
  PSelectionPaint14(@P)^.MenuImage.Repaint;
end;

{ ADDRESS: MAIN 0x000e20e7 }
procedure Proc14_20E7(A0: Byte; var P: TRec300);
begin
  P.F188 := A0;
  Proc14_1EEB(P);
  Proc14_1F79(PRec0DEA(@P)^);
end;

{ ADDRESS: MAIN 0x000e210a }
procedure Proc14_210A(A0: Pointer);
type
  PRec1345 = ^TRec1345;
  TGetHistory14 = function(N: Byte): LongInt;
  TGetHistoryBits14 = packed record case Byte of 0: (Address: Pointer); 1: (Invoke: TGetHistory14); end;
  TPlayerCounters14 = packed record Pad: array[0..$2F] of Byte; Counters: array[1..8] of Byte; end;
  PPlayerCounters14 = ^TPlayerCounters14;
const
  HistorySize14 = 1 div Ord(SizeOf(TFinanceHistory14) = $F0A);
  HistoriesSize14 = 1 div Ord(SizeOf(TFinanceHistories14) = $3C28);
  { shortcut: physical Word slots retain native Byte reads until owner declarations integrate. }
  GetLoan14: TGetHistoryBits14 = (Address: @SEG15.Proc15_057A);
  GetIncome14: TGetHistoryBits14 = (Address: @ABRECHNE.Proc1_0C6E);
  GetPopulation14: TGetHistoryBits14 = (Address: @SEG15.Proc15_014C);
var I: Byte;
begin
  with PFinanceHistories14(PRec1345(A0)^.Ptr24B)^[2] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := SEG15.Proc15_0191(I) - GetLoan14.Invoke(I);
      MaxValue := GFX.Proc6_0F19(Rows[(First + Count) mod 120, I], MaxValue);
      MinValue := GFX.Proc6_0F53(Rows[(First + Count) mod 120, I], MinValue);
      MaxValue := GFX.Proc6_0F19(-MinValue, MaxValue);
      MinValue := GFX.Proc6_0F53(MinValue, -MaxValue);
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
  with PFinanceHistories14(PRec1345(A0)^.Ptr24B)^[3] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := GetIncome14.Invoke(I);
      MaxValue := GFX.Proc6_0F19(Rows[(First + Count) mod 120, I], MaxValue);
      MinValue := GFX.Proc6_0F53(Rows[(First + Count) mod 120, I], MinValue);
      MaxValue := GFX.Proc6_0F19(-MinValue, MaxValue);
      MinValue := GFX.Proc6_0F53(MinValue, -MaxValue);
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
  with PFinanceHistories14(PRec1345(A0)^.Ptr24B)^[4] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := GetPopulation14.Invoke(I);
      MaxValue := ((GFX.Proc6_0F19(Rows[(First + Count) mod 120, I], MaxValue) + 1) div 2) * 2;
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
  with PFinanceHistories14(PRec1345(A0)^.Ptr24B)^[5] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := PPlayerCounters14(MAP.G6F24)^.Counters[I];
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
end;

{ ADDRESS: MAIN 0x000e2617 }
procedure Proc14_2617(var P: TFar14L);
var
  T: Word;
begin
  if P.W24 > 0 then
    Proc14_1452(@P);
end;

{ ADDRESS: MAIN 0x000e2630 }
procedure Proc14_2630(var P: TFar14L);
var
  T: Word;
begin
  if P.W24 > 0 then
    Proc14_1452(@P);
  Proc14_1F79(PRec0DEA(@P)^);
end;

{ ADDRESS: MAIN 0x000e2653 }
procedure Proc14_2653(P: PFar14L);
var
  I, J: ShortInt;
begin
  I := $52;
  J := $5F;
  while I <= $5E do
  begin
    P^.Items[I] := 0;
    P^.Items[J] := 0;
    Inc(I);
    Inc(J);
  end;
end;

{ ADDRESS: MAIN 0x000e269d }
procedure Proc14_269D(P: PFar14L);
var
  I: ShortInt;
  J: ShortInt;
begin
  Proc14_1452(P);
  I := $52;
  J := $5F;
  while I <= $5E do
  begin
    P^.Items[I] := P^.Items[J];
    P^.Items[J] := 0;
    Inc(I);
    Inc(J);
  end;
  Proc14_2617(P^);
end;

{ ADDRESS: MAIN 0x000e270f }
procedure Proc14_270F(var A0: TRec300);
type
  TGetLongWord14 = function(N: Word): LongInt;
  TGetLongWordBits14 = packed record
    case Byte of 0: (Address: Pointer); 1: (Invoke: TGetLongWord14);
  end;
  TSummaryLabels14 = array[0..5] of String;
  PSummaryLabels14 = ^TSummaryLabels14;
const
  BanksSize14 = 1 div Ord(SizeOf(TNameBanks14) = 96);
  ModeViewSize14 = 1 div Ord(SizeOf(TTaxModeData14) = 128);
  CompanySize14 = 1 div Ord(SizeOf(TCompanyNames14) = $A8);
  TaxSize14 = 1 div Ord(SizeOf(TTaxNames14) = $7E);
  { shortcut: typed return view until the owner exports the native function. }
  GetTax14: TGetLongWordBits14 = (Address: @ABRECHNE.Proc1_05D9);
var
  I: ShortInt;
  Names: TNameBanks14 absolute MAP.Pad645A;
  TaxMode: TTaxModeData14 absolute DataVal.PadData1200_00CA;
begin
  case A0.F188 of
    0:
    begin
      Proc14_0DEA($19, 5, Names.Companies^[GFX.PByte6(MAP.G6F24)^], PRec0DEA(@A0)^);
      Proc14_0DEA($1A, 4, GFX.Proc6_11A0(GetTax14.Invoke(1)) + ' ' +
        PSummaryLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
      Proc14_0DEA($1B, 5, Names.Taxes^[TaxMode.Current], PRec0DEA(@A0)^);
      for I := $6C to $6E do
        if PCurrentStats14(@A0)^.Values[I] >= 0 then
          Proc14_0DEA(I, 4, GFX.Proc6_11A0(PCurrentStats14(@A0)^.Values[I]), PRec0DEA(@A0)^)
        else
          Proc14_0DEA(I, 7, GFX.Proc6_11A0(PCurrentStats14(@A0)^.Values[I]), PRec0DEA(@A0)^);
    end;
    1:
      for I := $52 to $6E do
        if PCurrentStats14(@A0)^.Values[I] >= 0 then
          Proc14_0DEA(I, 4, GFX.Proc6_11A0(PCurrentStats14(@A0)^.Values[I]), PRec0DEA(@A0)^)
        else
          Proc14_0DEA(I, 7, GFX.Proc6_11A0(PCurrentStats14(@A0)^.Values[I]), PRec0DEA(@A0)^);
  end;
end;

{ ADDRESS: MAIN 0x000e28d3 }
procedure Proc14_28D3(var A0: TRec300);
type
  TMenuLabels14 = array[28..52] of String;
  PMenuLabels14 = ^TMenuLabels14;
  TGlobalLabels14 = array[0..5] of String;
  PGlobalLabels14 = ^TGlobalLabels14;
  TShortLabels14 = array[0..34] of String[30];
  PShortLabels14 = ^TShortLabels14;
  TModeNames14 = packed record
    Pad: array[0..$8D] of Byte;
    Indices: array[0..5] of ShortInt;
    Tail: array[0..$16B] of Byte;
  end;
  TLabelTail14 = packed record Pad: array[0..7] of Byte; Bank: PShortLabels14; end;
const
  MenuLabelsSize14 = 1 div Ord(SizeOf(TMenuLabels14) = $1900);
  ShortLabelsSize14 = 1 div Ord(SizeOf(TShortLabels14) = $43D);
  ModeNamesSize14 = 1 div Ord(SizeOf(TModeNames14) = 512);
var
  I: ShortInt;
  ModeNames: TModeNames14 absolute DataVal.Data3200;
  { shortcut: native tail view until G03 DATWIN.P737A is integrated; no storage. }
  LabelTail: TLabelTail14 absolute MAP.G7372;
begin
  case ShortInt(A0.F188) of
    0:
    begin
      for I := 28 to 28 do
        Proc14_0DEA(I, 2, PMenuLabels14(PRec0DEA(@A0)^.F189)^[I], PRec0DEA(@A0)^);
      for I := 30 to 30 do
        Proc14_0DEA(I, 2, PMenuLabels14(PRec0DEA(@A0)^.F189)^[I], PRec0DEA(@A0)^);
      for I := 29 to 29 do
        Proc14_0DEA(I, 2, PMenuLabels14(PRec0DEA(@A0)^.F189)^[I], PRec0DEA(@A0)^);
      for I := 51 to 52 do
        Proc14_0DEA(I, 2, PMenuLabels14(PRec0DEA(@A0)^.F189)^[I], PRec0DEA(@A0)^);
      for I := 79 to 81 do
        Proc14_0DEA(I, 2, PGlobalLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
      for I := 32 to 33 do
        Proc14_0DEA(I, 1, PMenuLabels14(PRec0DEA(@A0)^.F189)^[I], PRec0DEA(@A0)^);
    end;
    1:
    begin
      for I := 34 to 52 do
        Proc14_0DEA(I, 2, PMenuLabels14(PRec0DEA(@A0)^.F189)^[I], PRec0DEA(@A0)^);
      for I := 53 to 81 do
        Proc14_0DEA(I, 2, PGlobalLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
    end;
    2, 3, 4, 5:
      Proc14_0DEA($70, 1, LabelTail.Bank^[ModeNames.Indices[ShortInt(A0.F188)]], PRec0DEA(@A0)^);
  end;
end;

{ ADDRESS: MAIN 0x000e2ab8 }
procedure Proc14_2AB8(var P: TRec2AB8);
begin
  P.A := Far2AD4(1);
  P.B := -Far2AEF(1);
  P.C := Far317B(1) - Far2AF8(1);
end;

function Far2AD4(A0: Word): LongInt;
begin
  Far2AD4 := 0;
end;

function Far2AEF(A0: Word): LongInt;
begin
  Far2AEF := 0;
end;

function Far2AF8(A0: Word): LongInt;
begin
  Far2AF8 := 0;
end;

function Far317B(A0: Word): LongInt;
begin
  Far317B := 0;
end;

{ ADDRESS: MAIN 0x000e2b11 }
procedure Proc14_2B11(A0: Byte; var P: TRec300);
begin
  if A0 <> P.F188 then
    Proc14_20E7(A0, P);
  Proc14_2B3A(P);
end;

{ ADDRESS: MAIN 0x000e2b3a }
procedure Proc14_2B3A(var P: TRec300);
begin
  KOMPASS.Proc7_1EE0(@GFX.PByte6(MAP.P65FC)^);
  TControl(@P).Enabled := True;
  P.Pad3[8] := MAP.B5FBE;
  P.F205 := $11;
  Proc14_1452(@P);
  TControl(@P).BringToFront;
  TControl(@P).Height := GFX.PCur6(PRec0DEA(@P)^.Items)^.W6 - 1;
  SOUND.Proc20_30B6($D);
  if P.F188 = 1 then SOUND.Proc20_30B6($25)
  else SOUND.Proc20_30B6($D);
end;

{ ADDRESS: MAIN 0x000e2bb4 }
procedure Proc14_2BB4;
begin
  SOUND.Proc20_30B6($E);
  DATEN.Proc2_2ADE(4);
  TControl(P).Height := 0;
  TControl(MAP.P6532).BringToFront;
end;

{ ADDRESS: MAIN 0x000e2bfa }
procedure Proc14_2BFA(var P: TRec0DEA);
type
  PString14 = ^String;
  TMenuText14 = array[$1C..$34] of String;
  PMenuText14 = ^TMenuText14;
  TCoords14 = array[0..$75, 0..3] of Word;
  PCoords14 = ^TCoords14;
var
  I, J: ShortInt;
  F: Text;
  S: String;
begin
  {$I-}
  Assign(F, PString14(@MAP.AuktionTxt)^ + 'Geldmenu.txt');
  Reset(F);
  if not Eof(F) then ReadLn(F, S) else Halt(0);
  for I := $1C to $34 do
  begin
    if not Eof(F) then ReadLn(F, S) else Halt(0);
    PMenuText14(P.F189)^[I] := S;
  end;
  ReadLn(F, S);
  P.F18D^.Str0 := S;
  Close(F);
  Assign(F, PString14(@MAP.G4DE2)^ + 'Geldmenu.dat');
  Reset(F);
  for I := 0 to $75 do
  begin
    if not Eof(F) then ReadLn(F) else Halt(0);
    for J := 0 to 3 do
    begin
      ReadLn(F, PCoords14(P.Items)^[I, J]);
    end;
  end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x000e2e6c }
procedure Proc14_2E6C(P: Pointer);
type
  TSetup14 = packed record
    Pad: array[0..$17B] of Byte;
    Heading, Image, Menu: TImage;
    Mode: Byte; Labels, ShortLabels: Pointer;
    Accounts: array[82..110] of LongInt;
    Pressed: Byte; Drag: array[0..7] of Byte; DragFlag: Byte;
    Bitmaps: array[0..14] of Graphics.TBitmap;
    Histories: PFinanceHistories14;
    Button: array[0..$115] of Byte;
    Caption1, Caption2, Caption3: array[0..$10E] of Byte;
    Items: PTItems0DEA; Pad696: Byte; Slider: array[0..$117] of Byte;
  end;
  PSetup14 = ^TSetup14;
  TLabelBank14 = array[0..23] of String; PLabelBank14 = ^TLabelBank14;
  TMenuLabels14 = array[28..52] of String; PMenuLabels14 = ^TMenuLabels14;
  PString14 = ^String;
  TVMT5Setup14 = packed record
    Size: Word; NegSize: Integer; Reserved: LongInt;
    Slot1, Slot2, Slot3, Slot4, Slot5: Pointer;
  end;
  TVMT6Setup14 = packed record Base: TVMT5Setup14; Slot6: Pointer; end;
  TVMT7Setup14 = packed record Base: TVMT6Setup14; Slot7: Pointer; end;
  TGetSetup14 = function(N: Word): LongInt;
  TGetBitsSetup14 = packed record case Byte of 0: (Address: Pointer); 1: (Invoke: TGetSetup14); end;
const
  SetupSize14 = 1 div Ord(SizeOf(TSetup14) = $7AF);
  VMT5Size14 = 1 div Ord(SizeOf(TVMT5Setup14) = 28);
  VMT6Size14 = 1 div Ord(SizeOf(TVMT6Setup14) = 32);
  VMT7Size14 = 1 div Ord(SizeOf(TVMT7Setup14) = 36);
  EmptyCaption14: Byte = 0;
  { shortcut: native VMT headers with current named methods until shared old-object types integrate. }
  CaptionVMT14: TVMT5Setup14 = (
    Size: $10F; NegSize: -$10F; Reserved: 0;
    Slot1: @SEG24.TControl24.Slot08; Slot2: @SEG24.TControl24.Slot0C;
    Slot3: @SEG24.TControl24.Slot10; Slot4: @DATEN.Proc2_152D; Slot5: @SEG24.TControl24.Slot18);
  SliderVMT14: TVMT6Setup14 = (Base: (
    Size: $118; NegSize: -$118; Reserved: 0;
    Slot1: @Proc14_01FC; Slot2: @SEG24.TControl24.Slot0C;
    Slot3: @SEG24.TControl24.Slot10; Slot4: @DATEN.Proc2_16B5; Slot5: @SEG24.TControl24.Slot18);
    Slot6: @DATEN.Proc2_1715);
  ButtonVMT14: TVMT7Setup14 = (Base: (Base: (
    Size: $116; NegSize: -$116; Reserved: 0;
    Slot1: @Proc14_01E8; Slot2: @SEG24.TControl24.Slot0C;
    Slot3: @SEG24.TControl24.Slot10; Slot4: @DATEN.Proc2_1432; Slot5: @SEG24.TControl24.Slot18);
    Slot6: @DATEN.Proc2_14C1); Slot7: @DATEN.Proc2_14F7);
  { shortcut: typed return view until the owner exports the native function. }
  GetLoan14: TGetBitsSetup14 = (Address: @SEG15.Proc15_057A);
  { shortcut: word-ABI views of SEG24 object constructors until GELD/GFX declare their derived object types. }
  Button14: record case Byte of
    0: (Address: Pointer);
    1: (Invoke: procedure(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13: Word))
  end =
    (Address: @SEG24.TButton24.Proc24_083B);
  Toggle14: record case Byte of
    0: (Address: Pointer);
    1: (Invoke: procedure(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13, A14: Word))
  end =
    (Address: @SEG24.TToggle24.Proc24_0559);
  Label14: record case Byte of
    0: (Address: Pointer);
    1: (Invoke: procedure(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9, A10: Word))
  end =
    (Address: @SEG24.TLabel24.Proc24_02A2);
var N, Mode: ShortInt; I, J: Integer;
begin
  PSetup14(P)^.Mode := 0;
  GetMem(PSetup14(P)^.Items, $3B0);
  GetMem(PSetup14(P)^.Labels, $1900);
  GetMem(PSetup14(P)^.ShortLabels, $100);
  GetMem(PSetup14(P)^.Histories, $3C28);
  for Mode := 2 to 5 do
    case Mode of
      2, 3:
      begin
        PSetup14(P)^.Histories^[Mode].MinValue := -1;
        PSetup14(P)^.Histories^[Mode].MaxValue := 1;
        PSetup14(P)^.Histories^[Mode].Count := 1;
        PSetup14(P)^.Histories^[Mode].First := 0;
        for J := 1 to 8 do
          for I := 0 to 119 do
            PSetup14(P)^.Histories^[Mode].Rows[I, J] := 0;
      end;
      4:
      begin
        PSetup14(P)^.Histories^[Mode].MinValue := 0;
        PSetup14(P)^.Histories^[Mode].MaxValue := 2;
        PSetup14(P)^.Histories^[Mode].Count := 1;
        PSetup14(P)^.Histories^[Mode].First := 0;
        for J := 1 to 8 do
          for I := 0 to 119 do
            PSetup14(P)^.Histories^[Mode].Rows[I, J] := 0;
      end;
      5:
      begin
        PSetup14(P)^.Histories^[Mode].MinValue := 1;
        PSetup14(P)^.Histories^[Mode].MaxValue := 100;
        PSetup14(P)^.Histories^[Mode].Count := 1;
        PSetup14(P)^.Histories^[Mode].First := 0;
        for J := 1 to 8 do
          for I := 0 to 119 do
            PSetup14(P)^.Histories^[Mode].Rows[I, J] := 50;
      end;
    end;
  Proc14_2BFA(PRec0DEA(P)^);
  for N := 82 to 107 do PSetup14(P)^.Accounts[N] := 0;
  PSetup14(P)^.Accounts[108] := SEG15.Proc15_0191(1);
  PSetup14(P)^.Accounts[109] := -GetLoan14.Invoke(1);
  PSetup14(P)^.Accounts[110] := SEG15.Proc15_0191(1) - GetLoan14.Invoke(1);
  PSetup14(P)^.Bitmaps[0] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[1] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[2] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[3] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[4] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[5] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[7] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[8] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[9] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[10] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[6] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[0].LoadFromFile(PString14(@MAP.G4F98)^ + 'spieler.bmp');
  PSetup14(P)^.Bitmaps[1].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldfin.bmp');
  PSetup14(P)^.Bitmaps[2].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldbil.bmp');
  PSetup14(P)^.Bitmaps[3].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldstat.bmp');
  PSetup14(P)^.Bitmaps[4].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldmenu.BMP');
  PSetup14(P)^.Bitmaps[5].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldueb.BMP');
  PSetup14(P)^.Bitmaps[7].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldb1pr.BMP');
  PSetup14(P)^.Bitmaps[8].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldb7pr.BMP');
  PSetup14(P)^.Bitmaps[9].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldb3pr.BMP');
  PSetup14(P)^.Bitmaps[10].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldb2pr.BMP');
  PSetup14(P)^.Bitmaps[6].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldmepr.BMP');
  PSetup14(P)^.Bitmaps[13] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[14] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[13].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldb5.BMP');
  PSetup14(P)^.Bitmaps[14].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldb5pr.BMP');
  Button14.Invoke(
    Seg(PSetup14(P)^.Bitmaps[13]), Ofs(PSetup14(P)^.Bitmaps[13]),
    Seg(PSetup14(P)^.Bitmaps[14]), Ofs(PSetup14(P)^.Bitmaps[14]),
    Seg(PLabelBank14(GFX.PPtr6(@MAP.Pad734E)^)^[21]),
    Ofs(PLabelBank14(GFX.PPtr6(@MAP.Pad734E)^)^[21]),
    9, 8, 5, $70, $20, Ofs(ButtonVMT14),
    Seg(PSetup14(P)^.Button), Ofs(PSetup14(P)^.Button));
  PSetup14(P)^.Bitmaps[11] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[12] := Graphics.TBitmap.Create;
  PSetup14(P)^.Bitmaps[11].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldch.BMP');
  PSetup14(P)^.Bitmaps[12].LoadFromFile(PString14(@MAP.G4F98)^ + 'geldchpr.BMP');
  Toggle14.Invoke(
    Seg(PSetup14(P)^.Bitmaps[11]), Ofs(PSetup14(P)^.Bitmaps[11]),
    Seg(PSetup14(P)^.Bitmaps[12]), Ofs(PSetup14(P)^.Bitmaps[12]),
    Seg(PMenuLabels14(PSetup14(P)^.Labels)^[31]),
    Ofs(PMenuLabels14(PSetup14(P)^.Labels)^[31]),
    0, 9, $F2, $7C, $82, $12, Ofs(SliderVMT14),
    Seg(PSetup14(P)^.Slider), Ofs(PSetup14(P)^.Slider));
  Label14.Invoke(
    Seg(PLabelBank14(GFX.PPtr6(@MAP.Pad734E)^)^[22]), Ofs(PLabelBank14(GFX.PPtr6(@MAP.Pad734E)^)^[22]),
    0, 9, 10, 124, 200, $12, Ofs(CaptionVMT14),
    Seg(PSetup14(P)^.Caption1), Ofs(PSetup14(P)^.Caption1));
  Label14.Invoke(
    Seg(PLabelBank14(GFX.PPtr6(@MAP.Pad734E)^)^[23]), Ofs(PLabelBank14(GFX.PPtr6(@MAP.Pad734E)^)^[23]),
    0, 9, 20, 145, 190, $12, Ofs(CaptionVMT14),
    Seg(PSetup14(P)^.Caption2), Ofs(PSetup14(P)^.Caption2));
  Label14.Invoke(
    Seg(EmptyCaption14), Ofs(EmptyCaption14),
    2, 9, 266, 145, 104, $12, Ofs(CaptionVMT14),
    Seg(PSetup14(P)^.Caption3), Ofs(PSetup14(P)^.Caption3));
  TForm(P).Height := PSetup14(P)^.Items^[0].W4 + 1;
  TForm(P).Top := 0;
  TForm(P).Left := Integer(MAP.W54FC) - Integer(PSetup14(P)^.Items^[0].W4);
  PSetup14(P)^.Heading.Height := PSetup14(P)^.Items^[4].W4 + 1;
  PSetup14(P)^.Heading.Width := PSetup14(P)^.Items^[4].W6 + 1;
  PSetup14(P)^.Heading.Left := PSetup14(P)^.Items^[1].W0;
  PSetup14(P)^.Heading.Top := PSetup14(P)^.Items^[1].W2;
  PSetup14(P)^.Image.Height := PSetup14(P)^.Items^[17].W4 + 1;
  PSetup14(P)^.Image.Width := PSetup14(P)^.Items^[17].W6 + 1;
  PSetup14(P)^.Image.Left := PSetup14(P)^.Items^[2].W0;
  PSetup14(P)^.Image.Top := PSetup14(P)^.Items^[2].W2;
  PSetup14(P)^.Menu.Height := PSetup14(P)^.Items^[8].W4 + 1;
  PSetup14(P)^.Menu.Width := PSetup14(P)^.Items^[8].W6 + 1;
  PSetup14(P)^.Menu.Left := PSetup14(P)^.Items^[3].W0;
  PSetup14(P)^.Menu.Top := PSetup14(P)^.Items^[3].W2;
  Proc14_1F3F(PRec300(P)^);
  Proc14_1EEB(PRec300(P)^);
  OPTION.PDispatch(@PSetup14(P)^.Button)^.Slot2(PSetup14(P)^.Menu);
  Proc14_1F79(PRec0DEA(P)^);
  TForm(P).Width := 0;
  TForm(P).Show;
end;

{ ADDRESS: MAIN 0x000e38d2 }
procedure Proc14_38D2(var P: TRec38D2);
var
  T: Word;
begin
  FarFFFF(P);
  Far3908(P.F18D, $100);
  Far391D(P.F189, $1900);
  Far3932(P.F692, $3b0);
  Far3941(P.F24B, $3c28);
  Far3950(P.F20F^);
  Far395F(P.F213^);
  Far396E(P.F217^);
  Far397D(P.F21B^);
  Far398C(P.F227^);
  Far399B(P.F22B^);
  Far39AA(P.F22F^);
  Far39B9(P.F233^);
  Far3B41(P.F237^);
end;

procedure FarFFFF(var A0: TRec38D2);
begin
end;

procedure Far3908(A0: Pointer; A1: Word);
begin
end;

procedure Far391D(A0: Pointer; A1: Word);
begin
end;

procedure Far3932(A0: Pointer; A1: Word);
begin
end;

procedure Far3941(A0: Pointer; A1: Word);
begin
end;

procedure Far3950(var A0: TThing38);
begin
end;

procedure Far395F(var A0: TThing38);
begin
end;

procedure Far396E(var A0: TThing38);
begin
end;

procedure Far397D(var A0: TThing38);
begin
end;

procedure Far398C(var A0: TThing38);
begin
end;

procedure Far399B(var A0: TThing38);
begin
end;

procedure Far39AA(var A0: TThing38);
begin
end;

procedure Far39B9(var A0: TThing38);
begin
end;

procedure Far3B41(var A0: TThing38);
begin
end;

{ ADDRESS: MAIN 0x000e3b27 }
procedure Proc14_3B27(var A0, A1: TRec3B27);
begin
  Far3B5A(A0, @A1.Pad1[$188], 1, NIL);
  Far3B73(A0, @A1.Pad1[$191], $74, NIL);
  Far3B8C(A0, @A1.Pad1[$205], 1, NIL);
  Far3BA5(A0, @A1.Pad1[$206], 4, NIL);
  Far3BBE(A0, @A1.Pad1[$20A], 4, NIL);
  Far3BD7(A0, @A1.Pad1[$20E], 1, NIL);
  Far3BF2(A0, @A1.Pad2[$447], 1, NIL);
  Far3C12(A0, A1.Ptr24B^, $3C28, NIL);
end;

procedure Far3B5A(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3B73(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3B8C(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3BA5(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3BBE(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3BD7(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3BF2(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3C12(var A0: TRec3B27; var A1: TThing3B27; A2: Word; A3: Pointer);
begin
end;

{ ADDRESS: MAIN 0x000e3bf8 }
procedure Proc14_3BF8(var A0, A1: TRec3B27);
begin
  Far3C2B(A0, @A1.Pad1[$188], 1, NIL);
  Far3C44(A0, @A1.Pad1[$191], $74, NIL);
  Far3C5D(A0, @A1.Pad1[$205], 1, NIL);
  Far3C76(A0, @A1.Pad1[$206], 4, NIL);
  Far3C8F(A0, @A1.Pad1[$20A], 4, NIL);
  Far3CA8(A0, @A1.Pad1[$20E], 1, NIL);
  Far3CC3(A0, @A1.Pad2[$447], 1, NIL);
  FarCB7(A0, A1.Ptr24B^, $3C28, NIL);
end;

procedure Far3C2B(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3C44(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3C5D(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3C76(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3C8F(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3CA8(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure Far3CC3(var A0: TRec3B27; A1: Pointer; A2: Word; A3: Pointer);
begin
end;

procedure FarCB7(var A0: TRec3B27; var A1: TThing3B27; A2: Word; A3: Pointer);
begin
end;

{ ADDRESS: MAIN 0x000e0300 }
procedure TGeldmenuform.BildimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    if SEG24.Proc24_0797(Word(X), Word(Y), PRec300(Self)^.F180, PRec300(Self)^.F697) <> 0 then
      TImage(PRec300(Self)^.F180).Refresh
    else
      case PRec300(Self)^.F188 of
        0:
          if Proc14_0294(Word(X), Word(Y), $17, PRec0DEA(Self)^) <> 0 then
          begin
            PRec300(Self)^.F205 := $17;
            Proc14_1178($17, PRec0DEA(Self)^);
            TImage(PRec300(Self)^.F180).Refresh;
            SOUND.Proc20_30B6(8);
          end
          else if Proc14_0294(Word(X), Word(Y), $18, PRec0DEA(Self)^) <> 0 then
          begin
            PRec300(Self)^.F205 := $18;
            Proc14_1178($18, PRec0DEA(Self)^);
            TImage(PRec300(Self)^.F180).Refresh;
            SOUND.Proc20_30B6(8);
          end
          else if Proc14_0294(Word(X), Word(Y), $12, PRec0DEA(Self)^) <> 0 then
          begin
            PRec300(Self)^.F205 := $12;
            Proc14_1178($12, PRec0DEA(Self)^);
            TImage(PRec300(Self)^.F180).Refresh;
            SOUND.Proc20_30B6(8);
          end
          else if Proc14_0294(Word(X), Word(Y), $13, PRec0DEA(Self)^) <> 0 then
          begin
            PRec300(Self)^.F205 := $13;
            Proc14_1178($13, PRec0DEA(Self)^);
            TImage(PRec300(Self)^.F180).Refresh;
            SOUND.Proc20_30B6(8);
          end
          else if Proc14_0294(Word(X), Word(Y), $14, PRec0DEA(Self)^) <> 0 then
          begin
            PRec300(Self)^.F205 := $14;
            Proc14_1178($14, PRec0DEA(Self)^);
            TImage(PRec300(Self)^.F180).Refresh;
            SOUND.Proc20_30B6(8);
          end
          else if Proc14_0294(Word(X), Word(Y), $15, PRec0DEA(Self)^) <> 0 then
          begin
            PRec300(Self)^.F205 := $15;
            Proc14_1178($15, PRec0DEA(Self)^);
            TImage(PRec300(Self)^.F180).Refresh;
            SOUND.Proc20_30B6(8);
          end;
      end;
end;

{ ADDRESS: MAIN 0x000e04d3 }
procedure TGeldmenuform.BildimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PRec2AB8 = ^TRec2AB8;
  TGetLong14 = function(N: Word): LongInt;
  TGetBits14 = packed record case Byte of 0: (Address: Pointer); 1: (Invoke: TGetLong14); end;
  TGlobalLabels14 = array[0..5] of String; PGlobalLabels14 = ^TGlobalLabels14;
  TTaxCycles14 = packed record
    Pad: array[0..$93] of Byte; Previous, Next: array[0..5] of Byte;
    Tail: array[0..$15F] of Byte;
  end;
  TTransferAmount14 = packed record Pad: array[0..7] of Byte; Words: array[0..1] of Word; Tail: array[0..11] of Byte; end;
const
  CyclesSize14 = 1 div Ord(SizeOf(TTaxCycles14) = 512);
  AmountSize14 = 1 div Ord(SizeOf(TTransferAmount14) = 24);
  { shortcut: typed return view until the owner exports the native function. }
  GetTax14: TGetBits14 = (Address: @ABRECHNE.Proc1_05D9);
var
  Names: TNameBanks14 absolute MAP.Pad645A;
  TaxMode: TTaxModeData14 absolute DataVal.PadData1200_00CA;
  TaxCycles: TTaxCycles14 absolute DataVal.Data3200;
  Amount: TTransferAmount14 absolute MAP.Pad64C2;
begin
  if Button = mbLeft then
  begin
    case PRec300(Self)^.F188 of
      0:
        if PRec300(Self)^.F205 = $17 then
        begin
          Proc14_1100($17, PRec0DEA(Self)^);
          if Proc14_0294(Word(X), Word(Y), $17, PRec0DEA(Self)^) <> 0 then
          begin
            SEG15.Proc15_05C6(Amount.Words[1], Amount.Words[0], 1);
            Proc14_2AB8(PRec2AB8(Self)^);
            Proc14_270F(PRec300(Self)^);
          end;
          TImage(PRec300(Self)^.F180).Refresh;
          SOUND.Proc20_30B6(10);
        end
        else if PRec300(Self)^.F205 = $18 then
        begin
          Proc14_1100($18, PRec0DEA(Self)^);
          if Proc14_0294(Word(X), Word(Y), $18, PRec0DEA(Self)^) <> 0 then
          begin
            SEG15.Proc15_061B(Amount.Words[1], Amount.Words[0], 1);
            Proc14_2AB8(PRec2AB8(Self)^);
            Proc14_270F(PRec300(Self)^);
          end;
          TImage(PRec300(Self)^.F180).Refresh;
          SOUND.Proc20_30B6(10);
        end
        else if PRec300(Self)^.F205 = $12 then
        begin
          Proc14_1100($12, PRec0DEA(Self)^);
          if Proc14_0294(Word(X), Word(Y), $12, PRec0DEA(Self)^) <> 0 then
          begin
            TaxMode.Current := TaxCycles.Next[TaxMode.Current];
            Proc14_0DEA($1B, 5, Names.Taxes^[TaxMode.Current], PRec0DEA(Self)^);
          end;
          TImage(PRec300(Self)^.F180).Refresh;
          SOUND.Proc20_30B6(10);
        end
        else if PRec300(Self)^.F205 = $13 then
        begin
          Proc14_1100($13, PRec0DEA(Self)^);
          if Proc14_0294(Word(X), Word(Y), $13, PRec0DEA(Self)^) <> 0 then
          begin
            TaxMode.Current := TaxCycles.Previous[TaxMode.Current];
            Proc14_0DEA($1B, 5, Names.Taxes^[TaxMode.Current], PRec0DEA(Self)^);
          end;
          TImage(PRec300(Self)^.F180).Refresh;
          SOUND.Proc20_30B6(10);
        end
        else if PRec300(Self)^.F205 = $14 then
        begin
          Proc14_1100($14, PRec0DEA(Self)^);
          if Proc14_0294(Word(X), Word(Y), $14, PRec0DEA(Self)^) <> 0 then
          begin
            GFX.PByte6(MAP.G6F24)^ := Byte(GFX.Proc6_0F19(0, Integer(GFX.PByte6(MAP.G6F24)^) - 1));
            Proc14_0DEA($19, 5, Names.Companies^[GFX.PByte6(MAP.G6F24)^], PRec0DEA(Self)^);
            Proc14_0DEA($1A, 4, GFX.Proc6_11A0(GetTax14.Invoke(1)) + ' ' +
              PGlobalLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(Self)^);
          end;
          TImage(PRec300(Self)^.F180).Refresh;
          SOUND.Proc20_30B6(10);
        end
        else if PRec300(Self)^.F205 = $15 then
        begin
          Proc14_1100($15, PRec0DEA(Self)^);
          if Proc14_0294(Word(X), Word(Y), $15, PRec0DEA(Self)^) <> 0 then
          begin
            GFX.PByte6(MAP.G6F24)^ := Byte(GFX.Proc6_0F53(7, Integer(GFX.PByte6(MAP.G6F24)^) + 1));
            Proc14_0DEA($19, 5, Names.Companies^[GFX.PByte6(MAP.G6F24)^], PRec0DEA(Self)^);
            Proc14_0DEA($1A, 4, GFX.Proc6_11A0(GetTax14.Invoke(1)) + ' ' +
              PGlobalLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(Self)^);
          end;
          TImage(PRec300(Self)^.F180).Refresh;
          SOUND.Proc20_30B6(10);
        end;
    end;
    PRec300(Self)^.F205 := 0;
  end;
end;

{ ADDRESS: MAIN 0x000e0820 }
procedure TGeldmenuform.UeberschriftImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  TDrag14 = packed record
    Pad0: array[0..$205] of Byte;
    X0, Y0, X1, Y1: Integer;
  end;
  PDrag14 = ^TDrag14;
  PPoint = ^TPoint;
begin
  if (Button = mbLeft) and
    (Proc14_0294(Word(X), Word(Y), 5, PRec0DEA(Self)^) <> 0) then
  begin
    PRec300(Self)^.F205 := 5;
    Proc14_1178(5, PRec0DEA(Self)^);
    UeberschriftImage.Refresh;
    SOUND.Proc20_30B6(8);
  end;
  if Proc14_0294(Word(X), Word(Y), 6, PRec0DEA(Self)^) <> 0 then
  begin
    PRec300(Self)^.F205 := 6;
    WinProcs.GetCursorPos(PPoint(@PDrag14(Self)^.X0)^);
    PDrag14(Self)^.X0 := PDrag14(Self)^.X0 - TControl(@GFX.PByte6(MAP.G6F04)^).Left;
    PDrag14(Self)^.Y0 := PDrag14(Self)^.Y0 - TControl(@GFX.PByte6(MAP.G6F04)^).Top;
    TControl(@GFX.PByte6(MAP.G6F04)^).Height := $10;
    UnrecoveredState[$50E] := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x000e08e0 }
procedure TGeldmenuform.UeberschriftImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  TDrag14 = packed record
    Pad0: array[0..$205] of Byte;
    X0, Y0, X1, Y1: Integer;
  end;
  PDrag14 = ^TDrag14;
  PPoint = ^TPoint;
begin
  if (PRec300(Self)^.F205 = 6) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PPoint(@PDrag14(Self)^.X1)^);
    Left := GFX.Proc6_0F53(Integer(MAP.W54FC) - Width,
      GFX.Proc6_0F19(0, PDrag14(Self)^.X1 - PDrag14(Self)^.X0));
    Top := GFX.Proc6_0F53(Integer(MAP.W54FE) - Height,
      GFX.Proc6_0F19(0, PDrag14(Self)^.Y1 - PDrag14(Self)^.Y0));
  end;
end;

{ ADDRESS: MAIN 0x000e096d }
procedure TGeldmenuform.UeberschriftImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if (Button = mbLeft) and (PRec300(Self)^.F205 = 5) then
  begin
    Proc14_1100(5, PRec0DEA(Self)^);
    UeberschriftImage.Refresh;
    SOUND.Proc20_30B6($A);
    if Proc14_0294(Word(X), Word(Y), 5, PRec0DEA(Self)^) <> 0 then
      Proc14_2BB4(@GFX.PByte6(MAP.G6F04)^);
  end;
  if (PRec300(Self)^.F205 = 6) and (UnrecoveredState[$50E] = 0) then
    TControl(@GFX.PByte6(MAP.G6F04)^).Height :=
      GFX.PCur6(PRec0DEA(Self)^.Items)^.W6 + 1;
  PRec300(Self)^.F205 := 0;
end;

{ ADDRESS: MAIN 0x000e09f7 }
procedure TGeldmenuform.MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type TModeByItem14 = array[9..14] of Byte;
const ModeByItem14: TModeByItem14 = (0, 1, 2, 3, 4, 5);
var I: ShortInt;
begin
  if Button = mbLeft then
    if OPTION.PDispatch(@PRec300(Self)^.Pad3[$49])^.Slot6(X, Y, MenuImage) then
      MenuImage.Refresh
    else if Proc14_0294(Word(X), Word(Y), $F, PRec0DEA(Self)^) <> 0 then
    begin
      PRec300(Self)^.F205 := $F;
      Proc14_1178($F, PRec0DEA(Self)^);
      MenuImage.Refresh;
      SOUND.Proc20_30B6(8);
    end
    else
      for I := 9 to $E do
        if Proc14_0294(Word(X), Word(Y), I, PRec0DEA(Self)^) <> 0 then
          if ModeByItem14[I] <> PRec300(Self)^.F188 then
          begin
            Proc14_20E7(ModeByItem14[I], PRec300(Self)^);
            SOUND.Proc20_30B6(9);
          end;
end;

{ ADDRESS: MAIN 0x000e0add }
procedure TGeldmenuform.MenuImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if OPTION.PDispatch(@PRec300(Self)^.Pad3[$49])^.Slot7(X, Y, MenuImage) then
      MenuImage.Refresh
    else if PRec300(Self)^.F205 = $F then
    begin
      Proc14_1100($F, PRec0DEA(Self)^);
      MenuImage.Refresh;
      SOUND.Proc20_30B6($A);
      if Proc14_0294(Word(X), Word(Y), $F, PRec0DEA(Self)^) <> 0 then
        Proc14_2BB4(@GFX.PByte6(MAP.G6F04)^);
    end;
    PRec300(Self)^.F205 := 0;
  end;
end;

{ ADDRESS: MAIN 0x000e39bf }
procedure TGeldmenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type TModeCycle14 = array[0..5] of Byte;
const
  PreviousMode14: TModeCycle14 = (5, 0, 1, 2, 3, 4);
  NextMode14: TModeCycle14 = (1, 2, 3, 4, 5, 0);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $D, $1B: Proc14_2BB4(@PRec300(Self)^);
      $20: TControl(MAP.P6532).BringToFront;
      $25: Proc14_20E7(PreviousMode14[ShortInt(PRec300(Self)^.F188)], PRec300(Self)^);
      $27: Proc14_20E7(NextMode14[ShortInt(PRec300(Self)^.F188)], PRec300(Self)^);
      $31: if PRec300(Self)^.F188 <> 0 then
        Proc14_20E7(0, PRec300(Self)^);
      $32: if PRec300(Self)^.F188 <> 1 then
        Proc14_20E7(1, PRec300(Self)^);
      $33: if PRec300(Self)^.F188 <> 2 then
        Proc14_20E7(2, PRec300(Self)^);
      $34: if PRec300(Self)^.F188 <> 3 then
        Proc14_20E7(3, PRec300(Self)^);
      $35: if PRec300(Self)^.F188 <> 4 then
        Proc14_20E7(4, PRec300(Self)^);
      $36: if PRec300(Self)^.F188 <> 5 then
        Proc14_20E7(5, PRec300(Self)^);
    else
      DATWIN.Proc4_2E09(Pointer(Sender), @Key, Shift, @GFX.PByte6(MAP.P6532)^);
    end
  else if Shift = [ssAlt] then
    if Key = $73 then
    begin
      Key := $FF;
      Proc14_2BB4(@PRec300(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x000e0ad5 }
procedure TGeldmenuform.MenuImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
{ Original two-byte frame; local name and type are unresolved. }
var Reserved: Integer;
begin
end;
{ Synthetic CallersInit14 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
