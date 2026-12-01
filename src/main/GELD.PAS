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

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DataVal;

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
  TFinanceItemBounds = packed record
    Left: Word;
    Top: Word;
    Right: Word;
    Bottom: Word;
  end;
  PFinanceItemBoundsTable = ^TFinanceItemBoundsTable;
  TFinanceItemBoundsTable = array[0..255] of TFinanceItemBounds;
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
    Items: PFinanceItemBoundsTable;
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
    function Pick(mode: ShortInt): Graphics.TBitmap;
  end;
  TFinanceCompanyNames = array[0..7] of String[20];
  PFinanceCompanyNames = ^TFinanceCompanyNames;
  TFinanceTaxNames = array[0..5] of String[20];
  PFinanceTaxNames = ^TFinanceTaxNames;
  TFinanceNameBanks = packed record
    Pad: array[0..$55] of Byte;
    Companies: PFinanceCompanyNames; Taxes: PFinanceTaxNames; Tail: Word;
  end;
  TFinanceTaxModeData = packed record
    Pad: array[0..$69] of Byte; Current: Byte; Tail: array[0..20] of Byte;
  end;
  TFinanceAccountValues = array[$52..$6E] of LongInt;
  TFinanceCurrentStats = packed record Pad: array[0..$190] of Byte; Values: TFinanceAccountValues; end;
  PFinanceCurrentStats = ^TFinanceCurrentStats;

  TFinanceHistory = packed record
    Rows: array[0..119, 1..8] of LongInt;
    MaxValue, MinValue: LongInt;
    Count, First: Byte;
  end;
  TFinanceHistoryTable = array[2..5] of TFinanceHistory;
  PFinanceHistoryTable = ^TFinanceHistoryTable;
  TFinanceModeCycle = array[0..5] of Byte;
  TFinanceModeByItem = array[9..14] of Byte;
  TFinanceSelectedItems = array[0..5] of ShortInt;
  TFinanceModeTables = packed record
    Prefix: array[0..$31] of Byte;
    PreviousMode, NextMode: TFinanceModeCycle;
    ModeByItem: TFinanceModeByItem;
    SelectedItem: TFinanceSelectedItems;
  end;
const
  FinanceModeTablesSizeCheck = 1 div Ord(SizeOf(TFinanceModeTables) = $4A);
var
  FinanceModeTables: TFinanceModeTables absolute DataVal.Data3200;

function ItemAt14(P: PFar14; N: Byte): TFour14;
procedure OpenFinanceMenu(A0, A1: Word);
procedure RefreshFinanceValueCaption(Toggle: Pointer);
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
function Proc14_0CBD(N: Byte; var P): Word;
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
procedure Proc14_151B(K: Byte; D, C, B, A: Integer; var P: TFar14);
procedure Proc14_16B7(var A0: TRec300);
procedure Proc14_1BA5(var A0: TRec300);
procedure Proc14_1D1F(var A0: TRec300);
procedure RedrawFinanceWindow(var P: TRec300);
procedure Far1F73(var A0: TThing300);
procedure DrawFinanceHeading(var P: TRec300);
procedure DrawFinanceMenuSelection(var P: TRec0DEA);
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
procedure LoadFinanceWindowData(var Finance: TRec0DEA);
procedure InitializeFinanceWindow(var Window);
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
  MAP;

function ItemAt14(P: PFar14; N: Byte): TFour14;
begin
  ItemAt14 := P^.Items[N];
end;

{ ADDRESS: MAIN 0x000e01e8 }
procedure OpenFinanceMenu;
begin
  MENU.ShowMenu(MENU.TMenuWindowState(GFX.PPtr6(@MAP.MenuWindowOffset)^^));
end;

{ ADDRESS: MAIN 0x000e01fc }
procedure RefreshFinanceValueCaption(Toggle: Pointer);
type
  TFinanceCaptionControlView = SEG24.TBitmapControlCallView;
  PFinanceCaptionControlView = ^TFinanceCaptionControlView;
  TFinanceValueToggleStateView = packed record Pad: array[0..$10E] of Byte; SelectedState: Byte; end;
  PFinanceValueToggleStateView = ^TFinanceValueToggleStateView;
  TFinanceValueCaption = packed record
    UnknownPrefix: array[0..8] of Byte; VmtOffset: Word; Text: String; UnknownTail: array[0..3] of Byte;
  end;
  TFinanceCaptionWindowView = packed record
    Pad0: array[0..$17F] of Byte; Image: TImage;
    Pad184: array[0..$8E] of Byte; FinanceBackground: Graphics.TBitmap;
    Pad217: array[0..$36B] of Byte; Caption: TFinanceValueCaption;
  end;
  PFinanceCaptionWindowView = ^TFinanceCaptionWindowView;
  TFinanceValueLabels = array[0..5] of String;
  PFinanceValueLabels = ^TFinanceValueLabels;
const
  FinanceValueCaptionSizeCheck = 1 div Ord(SizeOf(TFinanceValueCaption) = $10F);
  FinanceCaptionWindowSizeCheck = 1 div Ord(SizeOf(TFinanceCaptionWindowView) = $692);
begin
  DataVal.Pair0070[2] := PFinanceValueToggleStateView(Toggle)^.SelectedState;
  PFinanceCaptionWindowView(MAP.G6F04)^.Caption.Text :=
    GFX.FormatScaledInteger(ABRECHNE.Proc1_062C) + '_' +
    PFinanceValueLabels(GFX.PPtr6(@MAP.Pad734E)^)^[5];
  PFinanceCaptionControlView(@PFinanceCaptionWindowView(MAP.G6F04)^.Caption)^.RestoreBackground(
    PFinanceCaptionWindowView(MAP.G6F04)^.Image, PFinanceCaptionWindowView(MAP.G6F04)^.FinanceBackground);
  PFinanceCaptionControlView(@PFinanceCaptionWindowView(MAP.G6F04)^.Caption)^.Draw(
    PFinanceCaptionWindowView(MAP.G6F04)^.Image);
end;

{ ADDRESS: MAIN 0x000e0294 }
function Proc14_0294(A0: Word; A1: Word; A2: ShortInt; var A3: TRec0DEA): Byte;
begin
  Result := Far6D7(A0, A1, A3.Items^[A2].Left, A3.Items^[A2].Top,
                   A3.Items^[A2].Right, A3.Items^[A2].Bottom);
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
function TObj14.Pick(mode: ShortInt): Graphics.TBitmap;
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
  Proc14_0C8B := TImage(Proc14_0B76(N, @P)).Canvas.Handle;
end;

{ ADDRESS: MAIN 0x000e0cbd }
function Proc14_0CBD(N: Byte; var P): Word;
begin
  Proc14_0CBD := TObj14(P).Pick(N).Canvas.Handle;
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
          P^.Items^[A0].Left,
          P^.Items^[A0].Top,
          P^.Items^[A0].Right - P^.Items^[A0].Left + 1,
          P^.Items^[A0].Bottom - P^.Items^[A0].Top + 1,
          Vcbd,
          P^.Items^[A0].Left,
          P^.Items^[A0].Top,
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
      FarF2F(T, 9, P.Items^[S].Left, P.Items^[S].Top,
             P.Items^[S].Right - P.Items^[S].Left + 1, 0, 0, Q);
    1, 5, 9:
      FarFA1(T, 9, P.Items^[S].Left, P.Items^[S].Top,
             P.Items^[S].Right - P.Items^[S].Left + 1, 0, 1, Q);
    3:
      Far1013(T, 1, P.Items^[S].Left, P.Items^[S].Top,
              P.Items^[S].Right - P.Items^[S].Left + 1, 0, 1, Q);
    0, 4:
      Far1085(T, 9, P.Items^[S].Left, P.Items^[S].Top,
              P.Items^[S].Right - P.Items^[S].Left + 1, 0, 2, Q);
    7:
      Far10FA(T, 11, P.Items^[S].Left, P.Items^[S].Top,
              P.Items^[S].Right - P.Items^[S].Left + 1, 0, 2, Q);
    8:
      Far1375(T, 9, P.Items^[S].Left + 1, P.Items^[S].Top + 1,
              P.Items^[S].Right - P.Items^[S].Left + 1, 0, 1, Q);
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
  WinProcs.BitBlt(Dst, P.Items^[N].Left, P.Items^[N].Top,
    P.Items^[N].Right - P.Items^[N].Left + 1,
    P.Items^[N].Bottom - P.Items^[N].Top + 1, Src, 0, 0, SRCCOPY);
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

{ ADDRESS: MAIN 0x000e151b }
procedure Proc14_151B(K: Byte; D, C, B, A: Integer; var P: TFar14);
type
  PRec14B4 = ^TRec14B4;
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
    Proc14_14B4(K, D, C, PRec14B4(@P)^);
    for i := C + 1 to A do
    begin
      T := T + Step;
      Proc14_14B4(K, Round(T), i, PRec14B4(@P)^);
    end;
  end
  else
  begin
    U := A - C;
    Step := U / (B - D);
    T := C;
    Proc14_14B4(K, D, C, PRec14B4(@P)^);
    for i := D + 1 to B do
    begin
      T := T + Step;
      Proc14_14B4(K, i, Round(T), PRec14B4(@P)^);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e16b7 }
procedure Proc14_16B7(var A0: TRec300);
type
  PRec1345 = ^TRec1345;
  TGraphColors14 = array[-3..8] of Byte;
  TCalendar14 = GFX.TCalendarTextView;
  PCalendar14 = ^TCalendar14;
  TGraphLabels14 = array[0..5] of String; PGraphLabels14 = ^TGraphLabels14;
const
  HistorySize14 = 1 div Ord(SizeOf(TFinanceHistory) = $F0A);
  HistoriesSize14 = 1 div Ord(SizeOf(TFinanceHistoryTable) = $3C28);
var
  Scale, Origin, Span, Bottom, Top: Double;
  Width, Series, Sample: LongInt;
  Colors: TGraphColors14 absolute DataVal.Pair0070;
begin
  case A0.F188 of
    2..5:
      with PFinanceHistoryTable(PRec1345(@A0)^.Ptr24B)^[ShortInt(A0.F188)] do
      begin
        Span := MaxValue div 2 - MinValue div 2;
        if Span <> 0 then
        begin
          Bottom := Integer(PRec0DEA(@A0)^.Items^[111].Bottom) - 1;
          Top := Integer(PRec0DEA(@A0)^.Items^[111].Top);
          Scale := (Top - Bottom) / Span / 2;
          Origin := (MaxValue * Bottom - MinValue * Top) / Span / 2;
          Width := Integer(PRec0DEA(@A0)^.Items^[111].Right) - 1 - Integer(PRec0DEA(@A0)^.Items^[111].Left);
          for Series := DataVal.Data1400[$79] downto 1 do
            for Sample := 1 to Count - 1 do
              Proc14_151B(Colors[Series],
                Integer(PRec0DEA(@A0)^.Items^[111].Left) + (Sample - 1) * Width div (Count - 1),
                Round(Rows[(First + Sample - 1) mod 120, Series] * Scale + Origin),
                Integer(PRec0DEA(@A0)^.Items^[111].Left) + Sample * Width div (Count - 1),
                Round(Rows[(First + Sample) mod 120, Series] * Scale + Origin),
                PFar14(@A0)^);
        end;
        Proc14_0DEA($74, 2, GFX.GetEarlierCalendarMonthName(120, PCalendar14(MAP.GameCalendar)^) + ' ' +
          GFX.FormatEarlierCalendarYear(10, GFX.PCalendarFieldsView(MAP.GameCalendar)^), PRec0DEA(@A0)^);
        Proc14_0DEA($75, 0, GFX.GetCalendarMonthName(PCalendar14(MAP.GameCalendar)^) + ' ' +
          GFX.FormatCalendarYear(GFX.PCalendarFieldsView(MAP.GameCalendar)^), PRec0DEA(@A0)^);
        case A0.F188 of
          2, 3:
          begin
            Proc14_0DEA($71, 2, GFX.FormatScaledInteger(MaxValue) + '_' +
              PGraphLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
            Proc14_0DEA($72, 2, GFX.FormatScaledInteger((MaxValue + MinValue) div 2) + '_' +
              PGraphLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
            Proc14_0DEA($73, 2, GFX.FormatScaledInteger(MinValue) + '_' +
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
      PPaintForm14(@A0)^.Caption583.Text := GFX.FormatScaledInteger(ABRECHNE.Proc1_062C) + '_' +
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
procedure RedrawFinanceWindow(var P: TRec300);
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
procedure DrawFinanceHeading;
type
  TMessageSlots14 = array[0..14] of String;
  PMessageSlots14 = ^TMessageSlots14;
begin
  Proc14_0CEF(4, PRec0DEA(@P));
  Proc14_0DEA(7, 3, PMessageSlots14(GFX.PPtr6(@MAP.Pad734E)^)^[14], PRec0DEA(@P)^);
  TImage(PRec14(@P)^.At180).Refresh;
end;

{ ADDRESS: MAIN 0x000e1f79 }
procedure DrawFinanceMenuSelection(var P: TRec0DEA);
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
    Items: PFinanceItemBoundsTable;
  end;
const
  PaintViewSize14 = 1 div Ord(SizeOf(TSelectionPaint14) = $696);
var Src, Dst: Word; N: ShortInt;
begin
  Proc14_0CEF(8, PRec0DEA(@PSelectionPaint14(@P)^));
  Src := PSelectionPaint14(@P)^.Bitmap227.Canvas.Handle;
  Dst := PSelectionPaint14(@P)^.MenuImage.Canvas.Handle;
  N := FinanceModeTables.SelectedItem[PSelectionPaint14(@P)^.Mode];
  WinProcs.BitBlt(Dst,
    PSelectionPaint14(@P)^.Items^[N].Left, PSelectionPaint14(@P)^.Items^[N].Top,
    PSelectionPaint14(@P)^.Items^[N].Right - PSelectionPaint14(@P)^.Items^[N].Left + 1,
    PSelectionPaint14(@P)^.Items^[N].Bottom - PSelectionPaint14(@P)^.Items^[N].Top + 1,
    Src, PSelectionPaint14(@P)^.Items^[N].Left - PSelectionPaint14(@P)^.Items^[9].Left,
    PSelectionPaint14(@P)^.Items^[N].Top - PSelectionPaint14(@P)^.Items^[9].Top, SRCCOPY);
  Proc14_1100($F, P);
  OPTION.PDispatch(@PSelectionPaint14(@P)^.Dispatch)^.Slot4(PSelectionPaint14(@P)^.MenuImage);
  PSelectionPaint14(@P)^.MenuImage.Repaint;
end;

{ ADDRESS: MAIN 0x000e20e7 }
procedure Proc14_20E7(A0: Byte; var P: TRec300);
begin
  P.F188 := A0;
  RedrawFinanceWindow(P);
  DrawFinanceMenuSelection(PRec0DEA(@P)^);
end;

{ ADDRESS: MAIN 0x000e210a }
procedure Proc14_210A(A0: Pointer);
type
  PRec1345 = ^TRec1345;
  TPlayerCounters14 = packed record Pad: array[0..$2F] of Byte; Counters: array[1..8] of Byte; end;
  PPlayerCounters14 = ^TPlayerCounters14;
const
  HistorySize14 = 1 div Ord(SizeOf(TFinanceHistory) = $F0A);
  HistoriesSize14 = 1 div Ord(SizeOf(TFinanceHistoryTable) = $3C28);
var I: Byte;
begin
  with PFinanceHistoryTable(PRec1345(A0)^.Ptr24B)^[2] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := SEG15.Proc15_0191(I) - SEG15.Proc15_057A(I);
      MaxValue := GFX.MaxInt32(Rows[(First + Count) mod 120, I], MaxValue);
      MinValue := GFX.MinInt32(Rows[(First + Count) mod 120, I], MinValue);
      MaxValue := GFX.MaxInt32(-MinValue, MaxValue);
      MinValue := GFX.MinInt32(MinValue, -MaxValue);
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
  with PFinanceHistoryTable(PRec1345(A0)^.Ptr24B)^[3] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := ABRECHNE.Proc1_0C6E(I);
      MaxValue := GFX.MaxInt32(Rows[(First + Count) mod 120, I], MaxValue);
      MinValue := GFX.MinInt32(Rows[(First + Count) mod 120, I], MinValue);
      MaxValue := GFX.MaxInt32(-MinValue, MaxValue);
      MinValue := GFX.MinInt32(MinValue, -MaxValue);
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
  with PFinanceHistoryTable(PRec1345(A0)^.Ptr24B)^[4] do
  begin
    for I := 1 to DataVal.Data1400[$79] do
    begin
      Rows[(First + Count) mod 120, I] := SEG15.Proc15_014C(I);
      MaxValue := ((GFX.MaxInt32(Rows[(First + Count) mod 120, I], MaxValue) + 1) div 2) * 2;
    end;
    if Count < 120 then Inc(Count)
    else First := (First + 1) mod 120;
  end;
  with PFinanceHistoryTable(PRec1345(A0)^.Ptr24B)^[5] do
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
  DrawFinanceMenuSelection(PRec0DEA(@P)^);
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
  Proc14_1452(@P^);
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
  TSummaryLabels14 = array[0..5] of String;
  PSummaryLabels14 = ^TSummaryLabels14;
const
  BanksSize14 = 1 div Ord(SizeOf(TFinanceNameBanks) = 96);
  ModeViewSize14 = 1 div Ord(SizeOf(TFinanceTaxModeData) = 128);
  CompanySize14 = 1 div Ord(SizeOf(TFinanceCompanyNames) = $A8);
  TaxSize14 = 1 div Ord(SizeOf(TFinanceTaxNames) = $7E);
var
  I: ShortInt;
  Names: TFinanceNameBanks absolute MAP.Pad645A;
  TaxMode: TFinanceTaxModeData absolute DataVal.PadData1200_00CA;
begin
  case A0.F188 of
    0:
    begin
      Proc14_0DEA($19, 5, Names.Companies^[GFX.PByte6(MAP.G6F24)^], PRec0DEA(@A0)^);
      Proc14_0DEA($1A, 4, GFX.FormatScaledInteger(ABRECHNE.Proc1_05D9(1)) + ' ' +
        PSummaryLabels14(GFX.PPtr6(@MAP.Pad734E)^)^[5], PRec0DEA(@A0)^);
      Proc14_0DEA($1B, 5, Names.Taxes^[TaxMode.Current], PRec0DEA(@A0)^);
      for I := $6C to $6E do
        if PFinanceCurrentStats(@A0)^.Values[I] >= 0 then
          Proc14_0DEA(I, 4, GFX.FormatScaledInteger(PFinanceCurrentStats(@A0)^.Values[I]), PRec0DEA(@A0)^)
        else
          Proc14_0DEA(I, 7, GFX.FormatScaledInteger(PFinanceCurrentStats(@A0)^.Values[I]), PRec0DEA(@A0)^);
    end;
    1:
      for I := $52 to $6E do
        if PFinanceCurrentStats(@A0)^.Values[I] >= 0 then
          Proc14_0DEA(I, 4, GFX.FormatScaledInteger(PFinanceCurrentStats(@A0)^.Values[I]), PRec0DEA(@A0)^)
        else
          Proc14_0DEA(I, 7, GFX.FormatScaledInteger(PFinanceCurrentStats(@A0)^.Values[I]), PRec0DEA(@A0)^);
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
  KOMPASS.HideInfoBox(@GFX.PByte6(MAP.P65FC)^);
  TControl(@P).Enabled := True;
  P.Pad3[8] := MAP.B5FBE;
  P.F205 := $11;
  Proc14_1452(@P);
  TControl(@P).BringToFront;
  TControl(@P).Height := PRec0DEA(@P)^.Items^[0].Bottom - 1;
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
procedure LoadFinanceWindowData(var Finance: TRec0DEA);
type
  PFinancePathString = ^String;
  TFinanceMenuTextLines = array[$1C..$34] of String;
  PFinanceMenuTextLines = ^TFinanceMenuTextLines;
  TFinanceBoundsWords = array[0..$75, 0..3] of Word;
  PFinanceBoundsWords = ^TFinanceBoundsWords;
var
  ItemIndex, CoordinateIndex: ShortInt;
  InputFile: Text;
  LineText: String;
begin
  {$I-}
  Assign(InputFile, PFinancePathString(@MAP.AuktionTxt)^ + 'Geldmenu.txt');
  Reset(InputFile);
  if not Eof(InputFile) then ReadLn(InputFile, LineText) else Halt(0);
  for ItemIndex := $1C to $34 do
  begin
    if not Eof(InputFile) then ReadLn(InputFile, LineText) else Halt(0);
    PFinanceMenuTextLines(Finance.F189)^[ItemIndex] := LineText;
  end;
  ReadLn(InputFile, LineText);
  Finance.F18D^.Str0 := LineText;
  Close(InputFile);
  Assign(InputFile, PFinancePathString(@MAP.G4DE2)^ + 'Geldmenu.dat');
  Reset(InputFile);
  for ItemIndex := 0 to $75 do
  begin
    if not Eof(InputFile) then ReadLn(InputFile) else Halt(0);
    for CoordinateIndex := 0 to 3 do
    begin
      ReadLn(InputFile, PFinanceBoundsWords(Finance.Items)^[ItemIndex, CoordinateIndex]);
    end;
  end;
  Close(InputFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x000e2e6c }
procedure InitializeFinanceWindow(var Window);
type
  TFinanceWindowStateView = packed record
    Pad: array[0..$17B] of Byte;
    Heading, Image, Menu: TImage;
    ViewMode: Byte; WindowLabels, ShortLabel: Pointer;
    AccountValues: array[82..110] of LongInt;
    PressedButton: Byte; DragCoordinates: array[0..7] of Byte; Dragging: Byte;
    Bitmaps: array[0..14] of Graphics.TBitmap;
    HistoryGraphs: PFinanceHistoryTable;
    MenuButton: array[0..$115] of Byte;
    PrimaryCaption, SecondaryCaption, ValueCaption: array[0..$10E] of Byte;
    ItemBounds: PFinanceItemBoundsTable; UnknownStateByte: Byte; ValueToggle: array[0..$117] of Byte;
  end;
  TCommonFinanceLabels = array[0..23] of String; PCommonFinanceLabels = ^TCommonFinanceLabels;
  TFinanceWindowLabels = array[28..52] of String; PFinanceWindowLabels = ^TFinanceWindowLabels;
  PFinanceAssetPathString = ^String;
  TFinanceControlVMT = packed record
    InstanceSize: Word; NegativeInstanceSize: Integer; Reserved: LongInt;
    Activate, Enable, Disable, Draw, RestoreBackground: Pointer;
  end;
  TFinanceToggleVMT = packed record
    Base: TFinanceControlVMT; StateChanged: Pointer;
  end;
  TFinanceButtonVMT = packed record
    Base: TFinanceControlVMT; MouseDown, MouseUp: Pointer;
  end;
const
  FinanceWindowSizeCheck = 1 div Ord(SizeOf(TFinanceWindowStateView) = $7AF);
  ControlVMTSizeCheck = 1 div Ord(SizeOf(TFinanceControlVMT) = 28);
  ToggleVMTSizeCheck = 1 div Ord(SizeOf(TFinanceToggleVMT) = 32);
  ButtonVMTSizeCheck = 1 div Ord(SizeOf(TFinanceButtonVMT) = 36);
  { shortcut: local finance VMTs until their native pool ownership is recovered. }
  FinanceValueToggleVMT: TFinanceToggleVMT = (Base: (
    InstanceSize: $118; NegativeInstanceSize: -$118; Reserved: 0;
    Activate: @RefreshFinanceValueCaption; Enable: @SEG24.TBitmapControl.Enable;
    Disable: @SEG24.TBitmapControl.Disable; Draw: @DATEN.TToggleCallbacks.DrawAlternateCaption;
    RestoreBackground: @SEG24.TBitmapControl.RestoreBackground);
    StateChanged: @DATEN.TToggleCallbacks.AlternateStateChangedWithSound);
  FinanceMenuButtonVMT: TFinanceButtonVMT = (Base: (
    InstanceSize: $116; NegativeInstanceSize: -$116; Reserved: 0;
    Activate: @OpenFinanceMenu; Enable: @SEG24.TBitmapControl.Enable;
    Disable: @SEG24.TBitmapControl.Disable; Draw: @DATEN.TButtonCallbacks.DrawCaption;
    RestoreBackground: @SEG24.TBitmapControl.RestoreBackground);
    MouseDown: @DATEN.TButtonCallbacks.MouseDownWithSound;
    MouseUp: @DATEN.TButtonCallbacks.MouseUpWithSound);
  ToggleConstructor: record case Byte of
    0: (Code: Pointer);
    1: (Invoke: procedure(NormalBitmapRef,SelectedBitmapRef:Pointer;
      Caption:string;TextAlignment,FontIndex:Word;
      InitialLeft,InitialTop,InitialWidth,InitialHeight:Integer;VmtOffset:Word;Receiver:Pointer))
  end = (Code: @SEG24.TBitmapToggle.Initialize);
  LabelConstructor: record case Byte of
    0: (Code: Pointer);
    1: (Invoke: procedure(Caption:string;TextAlignment,FontIndex:Word;
      InitialLeft,InitialTop,InitialWidth,InitialHeight:Integer;VmtOffset:Word;Receiver:Pointer))
  end = (Code: @SEG24.TTextLabel.Initialize);
var AccountIndex, GraphIndex: ShortInt; SampleIndex, SeriesIndex: Integer;
  Finance:TFinanceWindowStateView absolute Window;
begin
  Finance.ViewMode := 0;
  GetMem(Finance.ItemBounds, $3B0);
  GetMem(Finance.WindowLabels, $1900);
  GetMem(Finance.ShortLabel, $100);
  GetMem(Finance.HistoryGraphs, $3C28);
  for GraphIndex := 2 to 5 do
    case GraphIndex of
      2, 3:
      begin
        Finance.HistoryGraphs^[GraphIndex].MinValue := -1;
        Finance.HistoryGraphs^[GraphIndex].MaxValue := 1;
        Finance.HistoryGraphs^[GraphIndex].Count := 1;
        Finance.HistoryGraphs^[GraphIndex].First := 0;
        for SeriesIndex := 1 to 8 do
          for SampleIndex := 0 to 119 do
            Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
      end;
      4:
      begin
        Finance.HistoryGraphs^[GraphIndex].MinValue := 0;
        Finance.HistoryGraphs^[GraphIndex].MaxValue := 2;
        Finance.HistoryGraphs^[GraphIndex].Count := 1;
        Finance.HistoryGraphs^[GraphIndex].First := 0;
        for SeriesIndex := 1 to 8 do
          for SampleIndex := 0 to 119 do
            Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
      end;
      5:
      begin
        Finance.HistoryGraphs^[GraphIndex].MinValue := 1;
        Finance.HistoryGraphs^[GraphIndex].MaxValue := 100;
        Finance.HistoryGraphs^[GraphIndex].Count := 1;
        Finance.HistoryGraphs^[GraphIndex].First := 0;
        for SeriesIndex := 1 to 8 do
          for SampleIndex := 0 to 119 do
            Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 50;
      end;
    end;
  LoadFinanceWindowData(PRec0DEA(@Window)^);
  for AccountIndex := 82 to 107 do Finance.AccountValues[AccountIndex] := 0;
  Finance.AccountValues[108] := SEG15.Proc15_0191(1);
  Finance.AccountValues[109] := -SEG15.Proc15_057A(1);
  Finance.AccountValues[110] := SEG15.Proc15_0191(1) - SEG15.Proc15_057A(1);
  Finance.Bitmaps[0] := Graphics.TBitmap.Create;
  Finance.Bitmaps[1] := Graphics.TBitmap.Create;
  Finance.Bitmaps[2] := Graphics.TBitmap.Create;
  Finance.Bitmaps[3] := Graphics.TBitmap.Create;
  Finance.Bitmaps[4] := Graphics.TBitmap.Create;
  Finance.Bitmaps[5] := Graphics.TBitmap.Create;
  Finance.Bitmaps[7] := Graphics.TBitmap.Create;
  Finance.Bitmaps[8] := Graphics.TBitmap.Create;
  Finance.Bitmaps[9] := Graphics.TBitmap.Create;
  Finance.Bitmaps[10] := Graphics.TBitmap.Create;
  Finance.Bitmaps[6] := Graphics.TBitmap.Create;
  Finance.Bitmaps[0].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'spieler.bmp');
  Finance.Bitmaps[1].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldfin.bmp');
  Finance.Bitmaps[2].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldbil.bmp');
  Finance.Bitmaps[3].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldstat.bmp');
  Finance.Bitmaps[4].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldmenu.BMP');
  Finance.Bitmaps[5].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldueb.BMP');
  Finance.Bitmaps[7].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldb1pr.BMP');
  Finance.Bitmaps[8].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldb7pr.BMP');
  Finance.Bitmaps[9].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldb3pr.BMP');
  Finance.Bitmaps[10].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldb2pr.BMP');
  Finance.Bitmaps[6].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldmepr.BMP');
  Finance.Bitmaps[13] := Graphics.TBitmap.Create;
  Finance.Bitmaps[14] := Graphics.TBitmap.Create;
  Finance.Bitmaps[13].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldb5.BMP');
  Finance.Bitmaps[14].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldb5pr.BMP');
  DataVal.BitmapButtonConstructor.Invoke(
    @Finance.Bitmaps[13], @Finance.Bitmaps[14],
    PCommonFinanceLabels(GFX.PPtr6(@MAP.Pad734E)^)^[21],
    9, 8, 5, $70, $20, Ofs(FinanceMenuButtonVMT), @Finance.MenuButton);
  Finance.Bitmaps[11] := Graphics.TBitmap.Create;
  Finance.Bitmaps[12] := Graphics.TBitmap.Create;
  Finance.Bitmaps[11].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldch.BMP');
  Finance.Bitmaps[12].LoadFromFile(PFinanceAssetPathString(@MAP.G4F98)^ + 'geldchpr.BMP');
  ToggleConstructor.Invoke(
    @Finance.Bitmaps[11], @Finance.Bitmaps[12],
    PFinanceWindowLabels(Finance.WindowLabels)^[31],
    0, 9, $F2, $7C, $82, $12, Ofs(FinanceValueToggleVMT), @Finance.ValueToggle);
  LabelConstructor.Invoke(PCommonFinanceLabels(GFX.PPtr6(@MAP.Pad734E)^)^[22],
    0, 9, 10, 124, 200, $12, Ofs(DataVal.LabelVMT2), @Finance.PrimaryCaption);
  LabelConstructor.Invoke(PCommonFinanceLabels(GFX.PPtr6(@MAP.Pad734E)^)^[23],
    0, 9, 20, 145, 190, $12, Ofs(DataVal.LabelVMT2), @Finance.SecondaryCaption);
  LabelConstructor.Invoke('',
    2, 9, 266, 145, 104, $12, Ofs(DataVal.LabelVMT2), @Finance.ValueCaption);
  TForm(@Window).Width := Finance.ItemBounds^[0].Right + 1;
  TForm(@Window).Top := 0;
  TForm(@Window).Left := Integer(MAP.W54FC) - Integer(Finance.ItemBounds^[0].Right);
  Finance.Heading.Width := Finance.ItemBounds^[4].Right + 1;
  Finance.Heading.Height := Finance.ItemBounds^[4].Bottom + 1;
  Finance.Heading.Left := Finance.ItemBounds^[1].Left;
  Finance.Heading.Top := Finance.ItemBounds^[1].Top;
  Finance.Image.Width := Finance.ItemBounds^[17].Right + 1;
  Finance.Image.Height := Finance.ItemBounds^[17].Bottom + 1;
  Finance.Image.Left := Finance.ItemBounds^[2].Left;
  Finance.Image.Top := Finance.ItemBounds^[2].Top;
  Finance.Menu.Width := Finance.ItemBounds^[8].Right + 1;
  Finance.Menu.Height := Finance.ItemBounds^[8].Bottom + 1;
  Finance.Menu.Left := Finance.ItemBounds^[3].Left;
  Finance.Menu.Top := Finance.ItemBounds^[3].Top;
  DrawFinanceHeading(PRec300(@Window)^);
  RedrawFinanceWindow(PRec300(@Window)^);
  OPTION.PDispatch(@Finance.MenuButton)^.Slot2(Finance.Menu);
  DrawFinanceMenuSelection(PRec0DEA(@Window)^);
  TForm(@Window).Height := 0;
  TForm(@Window).Show;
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
    if SEG24.ToggleSelectionAtPoint(Word(X), Word(Y), PRec300(Self)^.F180, PRec300(Self)^.F697) <> 0 then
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
  TGlobalLabels14 = array[0..5] of String; PGlobalLabels14 = ^TGlobalLabels14;
  TTaxCycles14 = packed record
    Pad: array[0..$93] of Byte; Previous, Next: array[0..5] of Byte;
    Tail: array[0..$15F] of Byte;
  end;
  TTransferAmount14 = packed record Pad: array[0..7] of Byte; Words: array[0..1] of Word; Tail: array[0..11] of Byte; end;
const
  CyclesSize14 = 1 div Ord(SizeOf(TTaxCycles14) = 512);
  AmountSize14 = 1 div Ord(SizeOf(TTransferAmount14) = 24);
var
  Names: TFinanceNameBanks absolute MAP.Pad645A;
  TaxMode: TFinanceTaxModeData absolute DataVal.PadData1200_00CA;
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
            SEG15.Proc15_05C6(LongInt(Amount.Words), 1);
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
            SEG15.Proc15_061B(LongInt(Amount.Words), 1);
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
            GFX.PByte6(MAP.G6F24)^ := Byte(GFX.MaxInt32(0, Integer(GFX.PByte6(MAP.G6F24)^) - 1));
            Proc14_0DEA($19, 5, Names.Companies^[GFX.PByte6(MAP.G6F24)^], PRec0DEA(Self)^);
            Proc14_0DEA($1A, 4, GFX.FormatScaledInteger(ABRECHNE.Proc1_05D9(1)) + ' ' +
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
            GFX.PByte6(MAP.G6F24)^ := Byte(GFX.MinInt32(7, Integer(GFX.PByte6(MAP.G6F24)^) + 1));
            Proc14_0DEA($19, 5, Names.Companies^[GFX.PByte6(MAP.G6F24)^], PRec0DEA(Self)^);
            Proc14_0DEA($1A, 4, GFX.FormatScaledInteger(ABRECHNE.Proc1_05D9(1)) + ' ' +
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
    Left := GFX.MinInt32(Integer(MAP.W54FC) - Width,
      GFX.MaxInt32(0, PDrag14(Self)^.X1 - PDrag14(Self)^.X0));
    Top := GFX.MinInt32(Integer(MAP.W54FE) - Height,
      GFX.MaxInt32(0, PDrag14(Self)^.Y1 - PDrag14(Self)^.Y0));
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
      PRec0DEA(Self)^.Items^[0].Bottom + 1;
  PRec300(Self)^.F205 := 0;
end;

{ ADDRESS: MAIN 0x000e09f7 }
procedure TGeldmenuform.MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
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
          if FinanceModeTables.ModeByItem[I] <> PRec300(Self)^.F188 then
          begin
            Proc14_20E7(FinanceModeTables.ModeByItem[I], PRec300(Self)^);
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
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $D, $1B: Proc14_2BB4(@PRec300(Self)^);
      $20: TControl(MAP.P6532).BringToFront;
      $25: Proc14_20E7(FinanceModeTables.PreviousMode[ShortInt(PRec300(Self)^.F188)], PRec300(Self)^);
      $27: Proc14_20E7(FinanceModeTables.NextMode[ShortInt(PRec300(Self)^.F188)], PRec300(Self)^);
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
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
