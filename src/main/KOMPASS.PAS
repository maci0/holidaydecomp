unit KOMPASS;
{ Reconstructed scaffold, holiday.exe code segment 7 (16296 bytes).
  This is unit holding TKompassform, TLadenForm, TInfobox2; the original kept its forms inside the
  segment's own  unit (docs/tree.md).
  Evidence: form TKompassform (1 components), form TLadenForm (1 components), form TInfobox2 (1
  components).
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  TCompassDrag7 = packed record
    Active: Byte;
    OriginX, OriginY, CurrentX, CurrentY: Integer;
    SavedHeight: Integer;
    Latched: Byte;
  end;
  TModeButton7 = packed record
    Pad: array[0..$10E] of Byte;
    Selected: Byte;
    Tail: array[0..7] of Byte;
  end;
  PModeView7 = ^TModeView7;
  TModeView7 = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
    Pad180: array[0..$23] of Byte;
    Buttons: array[0..3] of TModeButton7;
  end;
  PTextNode7 = ^TTextNode7;
  TTextNode7 = packed record
    Text: string[255];
    Next: PTextNode7;
  end;
  TTextStore7 = packed record
    Head: PTextNode7;
    Count: Integer;
    Loaded: Boolean;
  end;
  TTextNames7 = array[1..255] of string[255];
  PTextNames7 = ^TTextNames7;
  TEntry7 = packed record
    W0, W2, W4: Integer;
    Text: string[30];
    B25, B26: ShortInt;
    B27, B28: Byte;
    W29: Integer;
  end;
  TEntries7 = array[0..127] of TEntry7;
  PEntries7 = ^TEntries7;
  TLayout7 = packed record
    W0, W2: Integer;
    B4: Byte;
    Text: string[50];
    W38, W3A: Integer;
    B3C: Byte;
    W3D, W3F: Integer;
  end;
  TLayouts7 = array[0..0] of TLayout7;
  PLayouts7 = ^TLayouts7;
  PPointer7 = ^Pointer;
  PInteger7 = ^Integer;
  TInfoRow7 = packed record
    Step, Left0, Right0, Left1, Right1, Left2, Right2, Spare, MaxHeight: Integer;
  end;
  TInfoRows7 = array[0..16] of TInfoRow7;
  PInfoRows7 = ^TInfoRows7;
  TInfoColors7 = array[0..16, 0..2] of Word;
  PInfoColors7 = ^TInfoColors7;
  TInfoPairs7 = array[0..16, 0..1] of string[255];
  PInfoPairs7 = ^TInfoPairs7;
  TInfoLabels7 = array[0..9] of string[255];
  PInfoLabels7 = ^TInfoLabels7;
  TInfoBuilding7 = packed record
    Kind, Age: Byte;
    Pad2: array[0..15] of Byte;
    L12, L16: LongInt;
  end;
  PInfoBuilding7 = ^TInfoBuilding7;
  TInfoSpecial7 = packed record
    Pad0: array[0..4] of Byte;
    W5: Integer;
    Kind: Byte;
  end;
  PInfoSpecial7 = ^TInfoSpecial7;
  TInfoRegion7 = packed record
    Pad0: array[0..3] of Byte;
    B4: Byte;
    Pad5: array[0..$E8] of Byte;
    LEE: LongInt;
    PadF2: array[0..$25F] of Byte;
    W352: Word;
  end;
  PInfoRegion7 = ^TInfoRegion7;
  TObj7 = object
    Pad1D: array[1..30] of Byte;
    W1E: Word;
    W20: Word;
    Pad22: array[1..346] of Byte;
    Image: TImage;
    B180: Byte;
    Buffer181: Pointer;
    TextRows: PInfoRows7;
    WidthRef, HeightRef: PInteger7;
    TextPairs: PInfoPairs7;
    TextColors: PInfoColors7;
    Labels: PInfoLabels7;
    StoredHeight, StoredWidth: Integer;
    Kind, Terrain, TerrainGroup, B1A4, B1A5, Rate: Byte;
    Money: LongInt;
    Pad1AB: array[0..3] of Byte;
    Capacity: Integer;
    B1B1: Byte;
    Special: PInfoSpecial7;
    Building: PInfoBuilding7;
    Region: PInfoRegion7;
    Bitmaps: array[0..8] of Graphics.TBitmap;
    L1E2: LongInt;
    B1E6: Byte;
    procedure SetFlag;
  end;
  TBlk7 = packed record
    Pad180: array[0..$17F] of Byte;
    F180: Pointer;
    F184: Pointer;
    F188: Pointer;
    F18C: Pointer;
    F190: Pointer;
    F194: Pointer;
    F198: Pointer;
    F19C: Pointer;
    F1A0: Pointer;
  end;
  PBlk7 = ^TBlk7;
  PByte7 = ^Byte;
  TDisp7 = record
    Pad: array[0..$1F] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Byte;
  end;
  PDisp7 = ^TDisp7;
  TItem7 = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp7;
    Rest: array[0..266] of Byte;
  end;
  TOuter7 = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: Pointer;
    Pad180: array[0..32] of Byte;
    Items: array[0..3] of TItem7;
  end;
  POuter7 = ^TOuter7;
  TRecLad7 = packed record
    Pad: array[0..279] of Byte;
  end;
  TLad7 = packed record
    Pad17C: array[0..$17B] of Byte;
    L17C: LongInt;
    Pad180: array[0..$23] of Byte;
    Items: array[0..3] of TRecLad7;
  end;
  PLad7 = ^TLad7;
  TDispO7 = packed record
    Pad0: array[0..11] of Byte;
    H0C: procedure(A0, A1: Pointer);
    H10: procedure(A0, A1, A2: Pointer);
    H14: procedure(A0, A1: Pointer);
    Pad18: array[0..3] of Byte;
    H1C: function(A0, A1: Word; A2, A3: Pointer): Boolean;
    H20: function(A0, A1: Word; A2: Byte; A3, A4: Pointer): Boolean;
  end;
  PDispO7 = ^TDispO7;
  TSub7 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDispO7;
    Pad1: array[0..9] of Byte;
    Names: PTextNames7;
    W1B, W1D: Integer;
    W1F: Word;
  end;
  PSub7 = ^TSub7;
  TItemO7 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDispO7;
    Rest: array[0..264] of Byte;
  end;
  TBlob7 = packed record
    Pad: array[0..0] of Byte;
  end;
  PBlob7 = ^TBlob7;
  PObs7 = ^TObs7;
  TObs7 = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: PBlob7;
    Sub180: TSub7;
    Items: array[0..3] of TItemO7;
    Sub5F9: TSub7;
  end;
  PSeg7 = ^TSeg7;
  TSeg7 = packed record
    Pad0: array[0..$19B] of Byte;
    F19C: PBlob7;
    Pad1A0: array[0..619] of Byte;
    Sub40C: TSub7;
  end;
  TDisp1C7 = packed record
    Pad0: array[0..27] of Byte;
    H1C: function(A0, A1: Word; A2, A3: Pointer): Boolean;
    H20: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp1C7 = ^TDisp1C7;
  TItemD7 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDisp1C7;
    Rest: array[0..264] of Byte;
  end;
  TObs3329 = packed record
    Pad1C: array[0..$1D] of Byte;
    W1E: Word;
    W20: Word;
    W22: SmallInt;
    W24: Word;
    Pad26: array[0..341] of Byte;
    F17C: PBlob7;
    Pad180: array[0..$23] of Byte;
    Items: array[0..3] of TItem7;
    Sub604: TItemD7;
    B71A: Byte;
    W71B: Word;
    W71D: Word;
    Pad71F: array[0..3] of Byte;
    W723: Word;
    B725: Byte;
  end;
procedure Far22C6(var A0);
procedure Far56CE(A0: Pointer);
procedure Far20C4(A0: Pointer);
procedure Far17E1(A0: Word; var A1);
procedure Proc7_014B(A0: ShortInt; var A1: TObj7);
procedure Proc7_098D(A0: ShortInt; var A1: TObj7);
procedure Proc7_0A44(A0: ShortInt; var A1: TObj7);
procedure Proc7_0AFE(A0: ShortInt; var A1: TObj7);
procedure Proc7_0B40(A0: ShortInt; var A1: TObj7);
procedure Proc7_0C00(A0: ShortInt; var A1: TObj7);
procedure Proc7_0D3A(A0: ShortInt; var A1: TObj7);
procedure Proc7_0E13(var A0: TObj7);
procedure Proc7_17F3(A0: Pointer);
procedure Proc7_1899(var A0: TObj7);
procedure Proc7_1A75(var A0: TObj7);
procedure Proc7_1B92(var A0: TObj7);
procedure Proc7_1CCF(A0, A1: Integer; A2: LongInt; var A3: TObj7);
procedure Proc7_1EAC(A0, A1: Integer; A2: LongInt; var A3: TObj7);
procedure Proc7_1EE0(A0: Pointer);
procedure Proc7_1F69(A0: TForm);
procedure Proc7_2302(A0: TForm);
procedure Proc7_24D6(Action: ShortInt; var A1: TObj7);
procedure Proc7_2742(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc7_27B4(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc7_284B(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc7_29E3(A0, A1: Word);
procedure Proc7_2A41(A0, A1: Word);
procedure Proc7_2A9F(A0, A1: Word);
procedure Proc7_2AFD(A0, A1: Word);
procedure Proc7_2B5B(A0: Pointer);
procedure Proc7_30B7(P: PBlk7);
procedure Proc7_314F(var A0);
procedure Proc7_3243(var A0);
procedure Proc7_3256(var A0: TModeView7);
procedure Proc7_3329(A0, A1, A2: Word; A3: Byte; A4, A5: Word; var A6: TObs3329);
procedure Far348A(A0: Pointer);
procedure Proc7_346F(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc7_34FC(A0, A1, A2, A3, A4, A5: Word; var A6: TObs3329);
procedure Proc7_3557(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc7_3682(A0: Pointer);
function Proc7_36A2(A0, A1: Word; A2: Byte; A3, A4: Word; A5: Pointer): Boolean;
procedure Proc7_36D5(A0: PSub7);
procedure Proc7_3776(A0: PSub7);
procedure Proc7_3817(A0, A1: Word);
procedure Proc7_3836(A0, A1: Word);
procedure Proc7_3A13(var A0: TObs7);
procedure Proc7_3A95(var A0: TObs7);
procedure Proc7_3DFA(var A0: TObs7);
procedure Proc7_3E24(A0, A1, A2: Word; A3: Byte; A4, A5: Word; A6: PObs7);
procedure Proc7_3EF5(A0, A1, A2, A3, A4, A5: Word; P: POuter7);
procedure Proc7_3F9B(A0, A1: Word; P: PByte7; A4, A5: Word);


type
  TKompassform = class(TForm)
    Bild: TImage;
  private
    Bitmaps: array[0..8] of Graphics.TBitmap;
    ModeButtons: array[0..3] of TModeButton7;
    MouseWidget: array[0..$115] of Byte;
    Drag: TCompassDrag7;
    procedure Proc7_2C04;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;
  TLadenForm = class(TForm)
    Bild: TImage;
  private
    Selector: array[0..$20] of Byte;
    UpButton, DownButton, LoadButton, CancelButton: array[0..$115] of Byte;
    BackgroundBitmap: Graphics.TBitmap;
    procedure Proc7_3B46;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;
  TInfobox2 = class(TForm)
    Infoimage: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..102] of Byte;
  published
    procedure InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

uses DATEN, DATWIN, GFX, HAUS, SCHLUSS, SEG15, MENU, SOUND, MAP, SEG24, DataVal, WinProcs,
  WinTypes;

procedure Far22C6(var A0);
begin
end;

procedure Far56CE(A0: Pointer);
begin
end;

procedure Far20C4(A0: Pointer);
begin
end;

procedure Far17E1(A0: Word; var A1);
begin
end;

{ ADDRESS: MAIN 0x0007014b }
procedure Proc7_014B(A0: ShortInt; var A1: TObj7);
type
  TRule7 = packed record
    Pad0: array[0..5] of Byte;
    Capacity: Integer;
    Pad8: Word;
    Group: Integer;
    Tail: array[0..7] of Byte;
  end;
  TRules7 = array[0..255] of TRule7;
  PRules7 = ^TRules7;
  TNames7 = array[0..126] of string[255];
  PNames7 = ^TNames7;
  TOwnerNames7 = array[0..8] of string[255];
  POwnerNames7 = ^TOwnerNames7;
  TCost7 = packed record
    Pad0: LongInt;
    Price: LongInt;
    Pad8: array[0..7] of Byte;
  end;
  TCosts7 = array[0..255] of TCost7;
  PCosts7 = ^TCosts7;
  TText26Names7 = array[0..10] of string[25];
  PText26Names7 = ^TText26Names7;
  TInfoPoint7 = packed record Lo, Hi: Integer; end;
  PInfoPoint7 = ^TInfoPoint7;
  TMoneyText7 = function(Value: LongInt): string;
  TCategory7 = function(Kind: Byte): ShortInt;
const
  MoneyAddress: Pointer = @GFX.Proc6_11A0;
  RatioAddress: Pointer = @GFX.Proc6_13DA;
  CategoryAddress: Pointer = @DATEN.Proc2_2493;
var
  Text: string;
  MoneyText: TMoneyText7 absolute MoneyAddress;
  RatioText: TMoneyText7 absolute RatioAddress;
  Category: TCategory7 absolute CategoryAddress;
begin
  Text := '';
  case A0 of
    0:
      case PRules7(G7372)^[A1.Kind].Group of
        0, 1, 2: Text := PNames7(G736A)^[A1.Kind] + '   ' + IntToStr(A1.Building^.Age) + '_*';
      else Text := PNames7(G736A)^[A1.Kind];
      end;
    1:
      if A1.Kind = 31 then
        Text := PNames7(G736A)^[A1.Special^.Kind]
      else
        case A1.TerrainGroup of
          2: if A1.Terrain = 0 then Text := A1.Labels^[0] else Text := A1.Labels^[1];
          1: Text := A1.Labels^[2];
          0: Text := A1.Labels^[3];
          4: Text := A1.Labels^[4];
          10..24: Text := A1.Labels^[5];
          25..39: Text := A1.Labels^[6];
          40..54: Text := A1.Labels^[7];
          55..58, 95..100: Text := A1.Labels^[8];
          59..94: Text := A1.Labels^[9];
        end;
    2: ;
    3: Text := POwnerNames7(@DataVal.Buf0902)^ [G5514^[PInfoPoint7(@A1.L1E2)^.Lo, PInfoPoint7(@A1.L1E2)^.Hi]];
    4: Text := MoneyText(A1.Money);
    5: Text := MoneyText(PCosts7(G736E)^[A1.Kind].Price);
    6: Text := IntToStr(A1.Capacity) + '/' + IntToStr(PRules7(G7372)^[A1.Kind].Capacity);
    7: Text := IntToStr(LongInt(A1.Capacity) * PRules7(G7372)^[A1.Kind].Capacity div 100) +
         '/' + IntToStr(PRules7(G7372)^[A1.Kind].Capacity);
    8: Text := MoneyText(A1.Building^.L12 div 4);
    9:
      with A1.Building^ do
      begin
        Text := RatioText((L16 * 100 div 30) div PRules7(G7372)^[Kind].Capacity);
        A1.TextPairs^[9, 0] := PText26Names7(PPointer7(@MAP.Pad65E8[16])^)^[Category(Kind)];
      end;
    10: Text := IntToStr(A1.Rate * 100 div 127);
    11: Text := PNames7(PPointer7(@MAP.Pad734E[0])^)^[19] + ' ' +
          IntToStr(A1.Special^.W5) + ' ' + PNames7(PPointer7(@MAP.Pad734E[0])^)^[20];
    12: Text := IntToStr(A1.Terrain * 3);
    14: Text := IntToStr(A1.Region^.B4);
    15: Text := IntToStr(A1.Region^.LEE);
    16: Text := IntToStr(A1.Region^.W352);
  end;
  if A1.TextRows^[A0].Right0 <> 0 then
    GFX.Proc6_23D3(Pointer(A1.Image), 9, A1.TextRows^[A0].Left0, A1.StoredHeight,
      A1.TextRows^[A0].Right0 - A1.TextRows^[A0].Left0, 0, A1.TextColors^[A0, 0], A1.TextPairs^[A0, 0]);
  if A1.TextRows^[A0].Right1 <> 0 then
    GFX.Proc6_23D3(Pointer(A1.Image), 9, A1.TextRows^[A0].Left1, A1.StoredHeight,
      A1.TextRows^[A0].Right1 - A1.TextRows^[A0].Left1, 0, A1.TextColors^[A0, 2], Text);
  if A1.TextRows^[A0].Right2 <> 0 then
    GFX.Proc6_23D3(Pointer(A1.Image), 9, A1.TextRows^[A0].Left2, A1.StoredHeight,
      A1.TextRows^[A0].Right2 - A1.TextRows^[A0].Left2, 0, A1.TextColors^[A0, 1], A1.TextPairs^[A0, 1]);
  A1.StoredHeight := A1.StoredHeight + A1.TextRows^[A0].Step;
  A1.StoredWidth := GFX.Proc6_0F19(A1.StoredWidth, A1.TextRows^[A0].MaxHeight);
end;

{ ADDRESS: MAIN 0x0007098d }
procedure Proc7_098D(A0: ShortInt; var A1: TObj7);
var
  DestDC, SourceDC: HDC;
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[A0] do
  begin
    DestDC := A1.Image.Canvas.Handle;
    SourceDC := A1.Bitmaps[B25].Canvas.Handle;
    WinProcs.BitBlt(DestDC, W0, W29, W2, W4, SourceDC, 0, 0, SRCCOPY);
    Proc6_23D3(Pointer(A1.Image), 9, W0, W29 + 2, W2, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070a44 }
procedure Proc7_0A44(A0: ShortInt; var A1: TObj7);
var
  DestDC, SourceDC: HDC;
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[A0] do
  begin
    DestDC := A1.Image.Canvas.Handle;
    SourceDC := A1.Bitmaps[B26].Canvas.Handle;
    WinProcs.BitBlt(DestDC, W0, W29, W2, W4, SourceDC, 0, 0, SRCCOPY);
    Proc6_23D3(Pointer(A1.Image), 9, W0 + 1, W29 + 3, W2, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070afe }
procedure Proc7_0AFE(A0: ShortInt; var A1: TObj7);
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[A0] do
  begin
    W29 := A1.StoredHeight;
    B27 := 1;
    B28 := 0;
  end;
  Proc7_098D(A0, A1);
end;

{ ADDRESS: MAIN 0x00070b40 }
procedure Proc7_0B40(A0: ShortInt; var A1: TObj7);
type
  TKind7 = packed record Kind: Byte; end;
  PKind7 = ^TKind7;
  THeaderView7 = packed record
    Pad: array[0..$1B5] of Byte;
    Data: PKind7;
  end;
  TNames7 = array[0..0] of string[25];
  PNames7 = ^TNames7;
var
  View: THeaderView7 absolute A1;
begin
  if A0 = 2 then
  begin
    with PLayouts7(PPointer7(@MAP.Pad65E8[0])^)^[A0] do
      with View.Data^ do
      begin
        { shortcut: capture the shared lookup's byte result until its declaration returns a value. }
        Proc2_2493(Kind);
        asm
          mov A0, al
        end;
        Proc6_23D3(Pointer(A1.Image), 9, W38, A1.StoredHeight, W3A, 0, 0,
          PNames7(PPointer7(@MAP.Pad65E8[16])^)^[A0]);
      end;
  end
  else
  begin
    with PLayouts7(PPointer7(@MAP.Pad65E8[0])^)^[A0] do
      Proc6_23D3(Pointer(A1.Image), 9, W38, A1.StoredHeight, W3A, 0, 0, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070c00 }
procedure Proc7_0C00(A0: ShortInt; var A1: TObj7);
type
  TBuilding7 = packed record
    Kind: Byte;
    Pad1: array[0..16] of Byte;
    L12, L16: LongInt;
  end;
  PBuilding7 = ^TBuilding7;
  TFooterView7 = packed record
    Pad: array[0..$1B5] of Byte;
    Data: PBuilding7;
  end;
  TValue7 = packed record
    case Byte of
      0: (Text: string[255]);
      1: (Value: LongInt);
      2: (Lo, Hi: Word);
  end;
  TFooterFrame7 = packed record
    case Byte of
      0: (Unused: array[0..3] of Byte; A: TValue7; Row: ^TLayout7);
      1: (B: TValue7; Selected: PBuilding7; RowB: ^TLayout7);
  end;
  TRuleFooter7 = packed record
    Pad0: array[0..5] of Byte;
    W6: Integer;
    Pad8: array[0..11] of Byte;
  end;
  TRulesFooter7 = array[0..0] of TRuleFooter7;
  PRulesFooter7 = ^TRulesFooter7;
  TTextBlocks7 = array[0..5] of string[255];
  PTextBlocks7 = ^TTextBlocks7;
var
  Frame: TFooterFrame7;
  View: TFooterView7 absolute A1;
begin
  Frame.Row := @PLayouts7(PPointer7(@MAP.Pad65E8[0])^)^[A0];
  if A0 = 1 then
  begin
    Frame.A.Value := View.Data^.L12 div 4;
    { shortcut: supply the hidden string result until the shared formatter declaration returns string. }
    asm
      lea di, Frame.A.Text
      push ss
      push di
    end;
    Proc6_11A0(Frame.A.Hi, Frame.A.Lo);
    asm
      add sp, 4
    end;
    Insert(' ', Frame.A.Text, Length(Frame.A.Text) + 1);
    Insert(PTextBlocks7(PPointer7(@MAP.Pad734E[0])^)^[5], Frame.A.Text, Length(Frame.A.Text) + 1);
    Proc6_23D3(Pointer(A1.Image), 9, Frame.Row^.W3D, A1.StoredHeight, Frame.Row^.W3F,
      0, 1, Frame.A.Text);
  end
  else if A0 = 2 then
  begin
    Frame.Selected := View.Data;
    Frame.B.Value := (Frame.Selected^.L16 * 100 div 30) div
      PRulesFooter7(G7372)^[Frame.Selected^.Kind].W6;
    asm
      lea di, Frame.B.Text
      push ss
      push di
    end;
    Proc6_13DA(Frame.B.Hi, Frame.B.Lo);
    asm
      add sp, 4
    end;
    Insert(' ', Frame.B.Text, Length(Frame.B.Text) + 1);
    Insert(PTextBlocks7(PPointer7(@MAP.Pad734E[0])^)^[5], Frame.B.Text, Length(Frame.B.Text) + 1);
    Proc6_23D3(Pointer(A1.Image), 9, Frame.RowB^.W3D, A1.StoredHeight, Frame.RowB^.W3F,
      0, 1, Frame.B.Text);
  end;
end;

{ ADDRESS: MAIN 0x00070d3a }
procedure Proc7_0D3A(A0: ShortInt; var A1: TObj7);
type
  { shortcut: mask/layout row counts are unresolved, size views when their initializer is recovered. }
  TEntryMasks7 = array[0..0, 0..8] of Byte;
  PEntryMasks7 = ^TEntryMasks7;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if PEntryMasks7(PPointer7(@MAP.Pad65E8[8])^)^[A0, I] <> 0 then
      Proc7_0AFE(I, A1);
  with PLayouts7(PPointer7(@MAP.Pad65E8[0])^)^[A0] do
  begin
    if B4 <> 0 then
      Proc7_0B40(A0, A1);
    if B3C <> 0 then
      Proc7_0C00(A0, A1);
    A1.StoredHeight := A1.StoredHeight + W2;
    A1.StoredWidth := Proc6_0F19(A1.StoredWidth, W0);
  end;
end;

{$I-}
{ ADDRESS: MAIN 0x00070e13 }
procedure Proc7_0E13(var A0: TObj7);
type
  TDirectory7 = string[145];
  PDirectory7 = ^TDirectory7;
  TInfoMask7 = array[0..14, 0..16] of Byte;
  PInfoMask7 = ^TInfoMask7;
  TInfoWords7 = array[0..16, 0..8] of Integer;
  PInfoWords7 = ^TInfoWords7;
  TLayoutFlags7 = array[0..7, 0..8] of Byte;
  PLayoutFlags7 = ^TLayoutFlags7;
  TGroupFlags7 = array[0..14, 0..7] of Byte;
  PGroupFlags7 = ^TGroupFlags7;
  TCategoryNames7 = array[0..10] of string[25];
  PCategoryNames7 = ^TCategoryNames7;
var
  I, Group, Column, Pair, Color, LabelIndex, LayoutIndex, EntryIndex, NameIndex: ShortInt;
  F: TextFile;
  Line: string;
  Spare: Word;
  N: Integer;
begin
  AssignFile(F, PDirectory7(@MAP.G4DE2)^ + 'Infobox.dat');
  Reset(F);
  Readln(F);
  for Group := 0 to 14 do
  begin
    for I := 0 to 16 do
    begin
      Read(F, N);
      if N = 0 then PInfoMask7(A0.Buffer181)^[Group, I] := 0
      else PInfoMask7(A0.Buffer181)^[Group, I] := 1;
    end;
    Readln(F);
  end;
  if not Eof(F) then
  begin
    Readln(F, Line);
    Readln(F, Line);
  end
  else Halt;
  for I := 0 to 16 do
  begin
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
    for Column := 0 to 8 do
    begin
      PInfoWords7(A0.TextRows)^[I, Column] := StrToInt(Copy(Line, 1, 5));
      Delete(Line, 1, 5);
    end;
  end;
  if not Eof(F) then
  begin
    Readln(F, Line);
    Readln(F, Line);
  end
  else Halt;
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
  A0.WidthRef^ := StrToInt(Copy(Line, 1, 5));
  if not Eof(F) then
  begin
    Readln(F, Line);
    Readln(F, Line);
  end
  else Halt;
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
  A0.HeightRef^ := StrToInt(Copy(Line, 1, 5));
  if not Eof(F) then
  begin
    Readln(F, Line);
    Readln(F, Line);
  end
  else Halt;
  for I := 0 to 16 do
  begin
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
    for Color := 0 to 2 do
    begin
      if Copy(Line, 1, 5) = 'cente' then A0.TextColors^[I, Color] := 1
      else if Copy(Line, 1, 5) = ' left' then A0.TextColors^[I, Color] := 0
      else A0.TextColors^[I, Color] := 2;
      Delete(Line, 1, 6);
    end;
  end;
  Readln(F);
  Readln(F);
  Readln(F);
  for LayoutIndex := 0 to 7 do
    with PLayouts7(PPointer7(@MAP.Pad65E8[0])^)^[LayoutIndex] do
    begin
      Read(F, W0);
      Read(F, W2);
      Read(F, N);
      if N = 0 then B4 := 0 else B4 := 1;
      Read(F, W38);
      Read(F, W3A);
      Read(F, N);
      if N = 0 then B3C := 0 else B3C := 1;
      Read(F, W3D);
      Read(F, W3F);
      Readln(F);
    end;
  Readln(F);
  Readln(F);
  Readln(F);
  for EntryIndex := 0 to 8 do
    with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[EntryIndex] do
    begin
      Read(F, W0);
      Read(F, W2);
      Read(F, W4);
      Readln(F);
    end;
  Readln(F);
  Readln(F);
  for LayoutIndex := 0 to 7 do
  begin
    for EntryIndex := 0 to 8 do
    begin
      Read(F, N);
      if N = 0 then PLayoutFlags7(PPointer7(@MAP.Pad65E8[8])^)^[LayoutIndex, EntryIndex] := 0
      else PLayoutFlags7(PPointer7(@MAP.Pad65E8[8])^)^[LayoutIndex, EntryIndex] := 1;
    end;
    Readln(F);
  end;
  Readln(F);
  Readln(F);
  for Group := 0 to 14 do
  begin
    for LayoutIndex := 0 to 7 do
    begin
      Read(F, N);
      if N = 0 then PGroupFlags7(PPointer7(@MAP.Pad65E8[12])^)^[Group, LayoutIndex] := 0
      else PGroupFlags7(PPointer7(@MAP.Pad65E8[12])^)^[Group, LayoutIndex] := 1;
    end;
    Readln(F);
  end;
  CloseFile(F);
  AssignFile(F, PDirectory7(@MAP.AuktionTxt)^ + 'Infobox.txt');
  Reset(F);
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
  for I := 0 to 16 do
    for Pair := 0 to 1 do
    begin
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
      A0.TextPairs^[I, Pair] := Line;
    end;
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
  for LabelIndex := 0 to 9 do
  begin
  if not Eof(F) then
  begin
    Readln(F, Line);
  end
  else Halt;
    A0.Labels^[LabelIndex] := Line;
  end;
  Readln(F);
  Readln(F);
  Readln(F);
  for LayoutIndex := 0 to 7 do
    with PLayouts7(PPointer7(@MAP.Pad65E8[0])^)^[LayoutIndex] do
    begin
      Read(F, Text);
      Readln(F);
    end;
  Readln(F);
  Readln(F);
  Readln(F);
  for EntryIndex := 0 to 8 do
    with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[EntryIndex] do
    begin
      Read(F, Text);
      Readln(F);
    end;
  Readln(F);
  Readln(F);
  for NameIndex := 0 to 9 do
    Readln(F, PCategoryNames7(PPointer7(@MAP.Pad65E8[16])^)^[NameIndex]);
  CloseFile(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000717f3 }
procedure Proc7_17F3(A0: Pointer);
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[0] do
  begin
    B25 := 0;
    B26 := 1;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[1] do
  begin
    B25 := 2;
    B26 := 3;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[2] do
  begin
    B25 := 4;
    B26 := 5;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[3] do
  begin
    B25 := 0;
    B26 := 1;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[4] do
  begin
    B25 := 0;
    B26 := 1;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[5] do
  begin
    B25 := 6;
    B26 := 7;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[6] do
  begin
    B25 := 6;
    B26 := 7;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[7] do
  begin
    B25 := 6;
    B26 := 7;
  end;
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[8] do
  begin
    B25 := 6;
    B26 := 7;
  end;
end;

{ ADDRESS: MAIN 0x00071899 }
procedure Proc7_1899(var A0: TObj7);
type
  TDescriptor7 = packed record
    Pad0: array[0..$17F] of Byte;
    B180: Byte;
    Pad181: array[0..31] of Byte;
    Kind, Owner, Tile: Byte;
    Mode: ShortInt;
    B1A5, B1A6: Byte;
    L1A7, L1AB: LongInt;
    W1AF: Integer;
    B1B1: Byte;
    Ref1B2, Ref1B6, Ref1BA: Pointer;
    Pad1BE: array[0..35] of Byte;
    X, Y: Integer;
  end;
  TRule7 = packed record
    Pad0: array[0..9] of Byte;
    W0A: Word;
    PadC: array[0..7] of Byte;
  end;
  TRules7 = array[0..0] of TRule7;
  PRules7 = ^TRules7;
  TModeBytes7 = array[0..0] of ShortInt;
  PModeBytes7 = ^TModeBytes7;
var
  View: TDescriptor7 absolute A0;
begin
  if Proc6_1FC2(View.Y, View.X) then
  begin
    if (View.B180 <> 0) and (Proc6_1E62(View.X, View.Y) <> 0) then
    begin
      { shortcut: capture native AX:DX results until shared getter declarations return pointers. }
      Proc13_2591(Proc6_1E62(View.X, View.Y));
      asm
        les di, A0
        mov word ptr es:[di+$1BA], ax
        mov word ptr es:[di+$1BC], dx
      end;
      View.Mode := 14;
    end
    else
    begin
      View.Kind := MapTileMid^[View.X, View.Y];
      View.Tile := MapTileA^[View.X, View.Y];
      View.Owner := Proc6_1FDB(View.X, View.Y);
      if View.Kind in Set1378 then
      begin
        if ((View.Tile >= 10) and (View.Tile <= 58)) or
          ((View.Tile >= 95) and (View.Tile <= 100)) then
          View.Mode := 11
        else
          View.Mode := 12;
      end
      else
      begin
        { shortcut: unchecked rule/mode views retain native indexing until extents are recovered. }
        View.Mode := PModeBytes7(@DataVal.Data1600[$17D])^[PRules7(G7372)^[View.Kind].W0A];
        if View.Kind <> $1F then
        begin
          { shortcut: split output addresses until the shared descriptor declaration groups far references. }
          Proc15_17A0(View.Y, View.X,
            Seg(View.B1A6), Ofs(View.B1A6), Seg(View.L1A7), Ofs(View.L1A7),
            Seg(View.L1AB), Ofs(View.L1AB), Seg(View.W1AF), Ofs(View.W1AF),
            Seg(View.B1A5), Ofs(View.B1A5), Seg(View.B1B1), Ofs(View.B1B1));
          Proc15_169A(View.Y, View.X);
          asm
            les di, A0
            mov word ptr es:[di+$1B6], ax
            mov word ptr es:[di+$1B8], dx
          end;
        end
        else
        begin
          Proc15_1995(View.Y, View.X);
          asm
            les di, A0
            mov word ptr es:[di+$1B2], ax
            mov word ptr es:[di+$1B4], dx
          end;
        end;
      end;
    end;
  end
  else
  begin
    View.Mode := 12;
    View.Tile := 2;
    View.Owner := 0;
  end;
end;

{ ADDRESS: MAIN 0x00071a75 }
procedure Proc7_1A75(var A0: TObj7);
type
  { shortcut: mask row counts are unresolved, size these views when their initializer is recovered. }
  TLabels7 = array[0..0, 0..16] of Byte;
  PLabels7 = ^TLabels7;
  TButtons7 = array[0..0, 0..7] of Byte;
  PButtons7 = ^TButtons7;
  TEnableView7 = packed record
    Pad0: array[0..$180] of Byte;
    Labels: PLabels7;
    Pad185: array[0..30] of Byte;
    Mode: ShortInt;
    Pad1A5: array[0..60] of Byte;
    X, Y: Integer;
  end;
var
  I, J, K: ShortInt;
  View: TEnableView7 absolute A0;
begin
  for K := 0 to 8 do
    PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[K].B27 := 0;
  for I := 0 to 16 do
    if View.Labels^[View.Mode, I] <> 0 then
      Proc7_014B(I, A0);
  if MAP.Pad645A[$5E] <> 0 then
  begin
    if Proc6_1FC2(View.Y, View.X) then
    begin
      if (G5514^[View.X, View.Y] <= 1) and (MapTileA^[View.X, View.Y] <> 2) then
      begin
        for J := 0 to 7 do
          if PButtons7(PPointer7(@MAP.Pad65E8[12])^)^[View.Mode, J] <> 0 then
            Proc7_0D3A(J, A0);
      end
      else
        Proc7_0D3A(7, A0);
    end
    else
      Proc7_0D3A(7, A0);
  end;
end;

{ ADDRESS: MAIN 0x00071b92 }
procedure Proc7_1B92(var A0: TObj7);
var
  DestDC, SourceDC: HDC;
begin
  SourceDC := A0.Bitmaps[8].Canvas.Handle;
  DestDC := A0.Image.Canvas.Handle;
  WinProcs.BitBlt(DestDC, 0, 0, A0.WidthRef^, A0.HeightRef^, SourceDC, 0, 0, SRCCOPY);
  Proc7_1899(A0);
  A0.StoredWidth := 0;
  A0.StoredHeight := 3;
  Proc7_1A75(A0);
  A0.StoredHeight := A0.StoredHeight + 2;
  DestDC := A0.Image.Canvas.Handle;
  SourceDC := A0.Bitmaps[8].Canvas.Handle;
  WinProcs.BitBlt(DestDC, A0.StoredWidth - 3, 0, 4, A0.StoredHeight, SourceDC, $11B, 0, SRCCOPY);
  WinProcs.BitBlt(DestDC, 0, A0.StoredHeight - 3, A0.StoredWidth - 1, 4, SourceDC, 0, $CB, SRCCOPY);
  A0.Image.Refresh;
end;

{ ADDRESS: MAIN 0x00071ccf }
procedure Proc7_1CCF(A0, A1: Integer; A2: LongInt; var A3: TObj7);
begin
  A3.B1E6 := 1;
  A3.L1E2 := A2;
  TForm(@A3).Height := 0;
  A3.Image.Top := 0;
  A3.Image.Left := 0;
  A3.Image.Width := A3.WidthRef^;
  A3.Image.Height := A3.HeightRef^;
  Proc7_1B92(A3);
  TForm(@A3).Width := A3.StoredWidth;
  A3.Image.Width := A3.StoredWidth;
  A3.Image.Height := A3.StoredHeight;
  if A3.B180 <> 0 then
  begin
    TForm(@A3).Left := A0;
    TForm(@A3).Top := A1;
  end
  else
  begin
    if A0 + $14 + A3.StoredWidth < TForm(P6532).ClientWidth then
      TForm(@A3).Left := A0 + $A + TForm(P6532).Left
    else
      TForm(@A3).Left := A0 - $A - A3.StoredWidth + TForm(P6532).Left;
    if A1 + $14 + A3.StoredHeight < TForm(P6532).ClientHeight then
      TForm(@A3).Top := A1 + $A + TForm(P6532).Top
    else
      TForm(@A3).Top := A1 - $A - A3.StoredHeight + TForm(P6532).Top;
  end;
  TForm(@A3).BringToFront;
  TForm(@A3).Height := A3.StoredHeight;
end;

procedure TObj7.SetFlag;
begin
  B180 := 1;
  Proc7_1CCF(W1E, W20, L1E2, Self);
end;

{ ADDRESS: MAIN 0x00071eac }
procedure Proc7_1EAC(A0, A1: Integer; A2: LongInt; var A3: TObj7);
begin
  A3.B180 := 0;
  if MAP.Pad645A[$5E] <> 0 then
    Proc2_2970(7);
  Proc7_1CCF(A0, A1, A2, A3);
end;

{ ADDRESS: MAIN 0x00071ee0 }
procedure Proc7_1EE0(A0: Pointer);
type
  PObject7 = ^TObj7;
begin
  TForm(A0).Height := 0;
  PObject7(A0)^.B1E6 := 0;
  if MAP.Pad645A[$5E] <> 0 then
    Proc2_29CC;
  TForm(P6532).BringToFront;
end;

{ ADDRESS: MAIN 0x00071f69 }
procedure Proc7_1F69(A0: TForm);
type
  PInitView7 = ^TInitView7;
  TInitView7 = packed record
    Pad0: array[0..$180] of Byte;
    Buffers: array[0..6] of Pointer;
    Pad19D: array[0..32] of Byte;
    Bitmaps: array[0..8] of Graphics.TBitmap;
    L1E2: LongInt;
    B1E6: Byte;
  end;
  TDirectory7 = string[247];
  PDirectory7 = ^TDirectory7;
var
  View: PInitView7 absolute A0;
begin
  View^.Bitmaps[8] := Graphics.TBitmap.Create;
  View^.Bitmaps[0] := Graphics.TBitmap.Create;
  View^.Bitmaps[1] := Graphics.TBitmap.Create;
  View^.Bitmaps[2] := Graphics.TBitmap.Create;
  View^.Bitmaps[3] := Graphics.TBitmap.Create;
  View^.Bitmaps[4] := Graphics.TBitmap.Create;
  View^.Bitmaps[5] := Graphics.TBitmap.Create;
  View^.Bitmaps[6] := Graphics.TBitmap.Create;
  View^.Bitmaps[7] := Graphics.TBitmap.Create;
  View^.Bitmaps[8].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'Infobox.bmp');
  View^.Bitmaps[0].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBButton.bmp');
  View^.Bitmaps[1].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBButpre.bmp');
  View^.Bitmaps[2].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBBlnk.bmp');
  View^.Bitmaps[3].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBBlnkpr.bmp');
  View^.Bitmaps[4].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBBrts.bmp');
  View^.Bitmaps[5].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBBrtspr.bmp');
  View^.Bitmaps[6].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBButton.bmp');
  View^.Bitmaps[7].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'IBButpre.bmp');
  GetMem(PPointer7(@MAP.Pad65E8[0])^, 520);
  GetMem(PPointer7(@MAP.Pad65E8[4])^, 387);
  GetMem(PPointer7(@MAP.Pad65E8[8])^, 72);
  GetMem(PPointer7(@MAP.Pad65E8[12])^, 120);
  GetMem(View^.Buffers[0], 255);
  GetMem(View^.Buffers[1], 306);
  GetMem(View^.Buffers[2], 2);
  GetMem(View^.Buffers[3], 2);
  GetMem(View^.Buffers[4], 8704);
  GetMem(View^.Buffers[5], 102);
  GetMem(View^.Buffers[6], 2560);
  GetMem(PPointer7(@MAP.Pad65E8[16])^, 286);
  asm
    les di, A0
    push es
    push di
    call Proc7_0E13
  end;
  Proc7_17F3(@PChar(A0)^);
  A0.Height := 0;
  View^.B1E6 := 0;
  asm
    push es
    push di
    call Forms.TForm.Show
  end;
end;

{ ADDRESS: MAIN 0x00072302 }
procedure Proc7_2302(A0: TForm);
type
  PFreeView7 = ^TFreeView7;
  TFreeView7 = packed record
    Pad0: array[0..$180] of Byte;
    Buffers: array[0..6] of Pointer;
    Pad19D: array[0..32] of Byte;
    Bitmaps: array[0..8] of Graphics.TBitmap;
  end;
var
  View: PFreeView7 absolute A0;
begin
  A0.Hide;
  FreeMem(View^.Buffers[0], 255);
  FreeMem(View^.Buffers[1], 306);
  FreeMem(View^.Buffers[2], 2);
  FreeMem(View^.Buffers[3], 2);
  FreeMem(View^.Buffers[4], 8704);
  FreeMem(View^.Buffers[5], 102);
  FreeMem(View^.Buffers[6], 2560);
  FreeMem(PPointer7(@MAP.Pad65E8[0])^, 520);
  FreeMem(PPointer7(@MAP.Pad65E8[4])^, 387);
  FreeMem(PPointer7(@MAP.Pad65E8[8])^, 72);
  FreeMem(PPointer7(@MAP.Pad65E8[12])^, 120);
  FreeMem(PPointer7(@MAP.Pad65E8[16])^, 286);
  View^.Bitmaps[8].Free;
  View^.Bitmaps[0].Free;
  View^.Bitmaps[1].Free;
  View^.Bitmaps[2].Free;
  View^.Bitmaps[3].Free;
  View^.Bitmaps[4].Free;
  View^.Bitmaps[5].Free;
  View^.Bitmaps[6].Free;
  View^.Bitmaps[7].Free;
end;

{$F-}
{ ADDRESS: MAIN 0x00072478 }
function Proc7_2478(X, Y: Integer; Entry: ShortInt): Boolean;
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[Entry] do
    if (W0 <= X) and (W29 <= Y) and (W0 + W2 >= X) and (W29 + W4 >= Y) then
      Proc7_2478 := True
    else
      Proc7_2478 := False;
end;
{$F+}

{ ADDRESS: MAIN 0x000724d6 }
procedure Proc7_24D6(Action: ShortInt; var A1: TObj7);
type
  PNode7 = ^TNode7;
  TNode7 = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    X, Y: Word;
    Pad7: array[0..$A] of Byte;
    ValueA, ValueB: LongInt;
  end;
  TFarNode7 = packed record
    case Byte of
      0: (Ptr: PNode7);
      1: (Lo, Hi: Word);
  end;
  TActionView7 = packed record
    Pad0: array[0..$1A0] of Byte;
    Kind: Byte;
    Pad1A2: array[0..$F] of Byte;
    Other, Node: TFarNode7;
  end;
  TRule7 = packed record
    Pad0: array[0..9] of Byte;
    Category: Word;
    PadC: array[0..7] of Byte;
  end;
  TRules7 = array[0..255] of TRule7;
  PRules7 = ^TRules7;
  TClassTable7 = packed record
    Pad0: array[0..$72] of Byte;
    Classes: array[0..22] of Byte;
  end;
  TGate7 = packed record
    Pad0: array[0..$1DF] of Byte;
    Pending: LongInt;
  end;
  PGate7 = ^TGate7;
  PPGate7 = ^PGate7;
var
  Unused: array[0..7] of Byte;
  View: TActionView7 absolute A1;
  Classes: TClassTable7 absolute DataVal.PadData1200_0000;
begin
  case Action of
    0:
      begin
        DATEN.Proc2_1931(View.Node.Hi, View.Node.Lo, 1);
        Proc7_1B92(A1);
      end;
    1:
      begin
        if Classes.Classes[PRules7(G7372)^[View.Node.Ptr^.Kind].Category] = 0 then
          with View.Node.Ptr^ do ValueA := DATEN.Proc2_1E05(ValueA)
        else
          with View.Node.Ptr^ do ValueB := DATEN.Proc2_1C86(ValueB);
        Proc7_1B92(A1);
      end;
    2:
      begin
        if Classes.Classes[PRules7(G7372)^[View.Node.Ptr^.Kind].Category] = 0 then
          with View.Node.Ptr^ do ValueA := DATEN.Proc2_1D62(ValueA)
        else
          with View.Node.Ptr^ do
          begin
            { Preserve the LongInt result and the compiler's native with temporary. }
            asm
              mov word ptr [bp-$C], di
              mov word ptr [bp-$A], es
              push word ptr es:[di+$18]
              push word ptr es:[di+$16]
              mov al, es:[di]
              push ax
              call DATEN.Proc2_1AE2
              les di, dword ptr [bp-$C]
              mov es:[di+$16], ax
              mov es:[di+$18], dx
            end;
          end;
        Proc7_1B92(A1);
      end;
    4:
      begin
        with View.Node.Ptr^ do
          if PPGate7(@MAP.Pad6536)^^.Pending = 0 then
          begin
            if GFX.PRecE16(G736E)^[View.Kind].A <= 10 then
              DATEN.Proc2_3006(9, 1, 0, GFX.PRecE16(G736E)^[View.Kind].C * 2, 0, Y, X)
            else
              DATEN.Proc2_3006(9, 1, 0, GFX.PRecE16(G736E)^[View.Kind].A div 4, 0, Y, X);
            Proc7_1B92(A1);
          end;
      end;
    3:
      begin
        DATEN.Proc2_19F1(View.Other.Hi, View.Other.Lo, 1);
        Proc7_1B92(A1);
      end;
    5: Proc7_1EE0(@A1);
    6: Proc7_1EE0(@A1);
    7: A1.SetFlag;
    8:
      begin
        Proc7_1EE0(@A1);
        asm
          les di, dword ptr MAP.G6FB4
          push es
          push di
          call MENU.Proc16_0EA8
        end;
      end;
  end;
end;

procedure Proc7_2742;
begin
end;

procedure Proc7_27B4;
begin
end;

procedure Proc7_284B;
begin
end;

{ ADDRESS: MAIN 0x000729e3 }
procedure Proc7_29E3(A0, A1: Word);
var
  P: Pointer;
begin
  Proc2_254D(0);
  P := G6620;
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[1]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[2]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[3]);
end;

{ ADDRESS: MAIN 0x00072a41 }
procedure Proc7_2A41(A0, A1: Word);
var
  P: Pointer;
begin
  Proc2_254D(3);
  P := G6620;
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[0]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[2]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[3]);
end;

{ ADDRESS: MAIN 0x00072a9f }
procedure Proc7_2A9F(A0, A1: Word);
var
  P: Pointer;
begin
  Proc2_254D(2);
  P := G6620;
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[0]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[1]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[3]);
end;

{ ADDRESS: MAIN 0x00072afd }
procedure Proc7_2AFD(A0, A1: Word);
var
  P: Pointer;
begin
  Proc2_254D(1);
  P := G6620;
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[0]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[1]);
  Proc24_06FE(PLad7(P)^.L17C, @PLad7(P)^.Items[2]);
end;

{ ADDRESS: MAIN 0x00072b5b }
procedure Proc7_2B5B(A0: Pointer);
begin
  Proc7_3243(G6620^);
  Proc24_06FE(LongInt(PSeg7(P6532)^.F19C), @PSeg7(P6532)^.Sub40C);
  Far22C6(PSeg7(P6532)^.F19C^);
end;

{ ADDRESS: MAIN 0x00072c04 }
procedure TKompassform.Proc7_2C04;
type
  TModeVmt7 = packed record
    Size, NegSize: Word;
    Reserved: LongInt;
    Action, Draw, Command, Paint, Destroy, Press: Pointer;
  end;
  TMouseVmt7 = packed record
    Size, NegSize: Word;
    Reserved: LongInt;
    Action, Draw, Command, Paint, Destroy, Press, Release: Pointer;
  end;
  TDirectory7 = string[247];
  PDirectory7 = ^TDirectory7;
const
  SouthVmt: TModeVmt7 = (Size: $118; NegSize: $FEE8; Reserved: 0;
    Action: @Proc7_29E3; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1572; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_15D2);
  EastVmt: TModeVmt7 = (Size: $118; NegSize: $FEE8; Reserved: 0;
    Action: @Proc7_2A41; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1572; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_15D2);
  NorthVmt: TModeVmt7 = (Size: $118; NegSize: $FEE8; Reserved: 0;
    Action: @Proc7_2A9F; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1572; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_15D2);
  WestVmt: TModeVmt7 = (Size: $118; NegSize: $FEE8; Reserved: 0;
    Action: @Proc7_2AFD; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1572; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_15D2);
  MouseVmt: TMouseVmt7 = (Size: $116; NegSize: $FEEA; Reserved: 0;
    Action: @Proc7_2B5B; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1432; Destroy: @SEG24.Proc24_011D;
    Press: @DATEN.Proc2_14C1; Release: @DATEN.Proc2_14F7);
  EmptyCaption: Byte = 0; { Empty short-string length byte. }
begin
  Bitmaps[0] := Graphics.TBitmap.Create;
  Bitmaps[1] := Graphics.TBitmap.Create;
  Bitmaps[2] := Graphics.TBitmap.Create;
  Bitmaps[3] := Graphics.TBitmap.Create;
  Bitmaps[4] := Graphics.TBitmap.Create;
  Bitmaps[5] := Graphics.TBitmap.Create;
  Bitmaps[6] := Graphics.TBitmap.Create;
  Bitmaps[7] := Graphics.TBitmap.Create;
  Bitmaps[8] := Graphics.TBitmap.Create;
  Bitmaps[0].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'komp.bmp');
  Bitmaps[1].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompsu.bmp');
  Bitmaps[2].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompsupr.bmp');
  Bitmaps[3].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompos.bmp');
  Bitmaps[4].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompospr.bmp');
  Bitmaps[5].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompno.bmp');
  Bitmaps[6].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompnopr.bmp');
  Bitmaps[7].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompwe.bmp');
  Bitmaps[8].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompwepr.bmp');
  asm
    mov di, offset MAP.ShutdownObjects
    push ds
    push di
    mov di, offset MAP.ShutdownObjects+4
    push ds
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 9
    push 0
    push 0
    push 16
    push 16
    mov ax, offset MouseVmt
    push ax
    les di, Self
    add di, $604
    push es
    push di
    call SEG24.Proc24_083B
  end;
  asm
    les di, Self
    add di, $184
    push es
    push di
    les di, Self
    add di, $188
    push es
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 0
    push 9
    push 20
    push 53
    push 20
    push 20
    mov ax, offset SouthVmt
    push ax
    les di, Self
    add di, $1A4
    push es
    push di
    call SEG24.Proc24_0559
  end;
  asm
    les di, Self
    add di, $18C
    push es
    push di
    les di, Self
    add di, $190
    push es
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 0
    push 9
    push 37
    push 36
    push 20
    push 20
    mov ax, offset EastVmt
    push ax
    les di, Self
    add di, $2BC
    push es
    push di
    call SEG24.Proc24_0559
  end;
  asm
    les di, Self
    add di, $194
    push es
    push di
    les di, Self
    add di, $198
    push es
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 0
    push 9
    push 20
    push 19
    push 20
    push 20
    mov ax, offset NorthVmt
    push ax
    les di, Self
    add di, $3D4
    push es
    push di
    call SEG24.Proc24_0559
  end;
  asm
    les di, Self
    add di, $19C
    push es
    push di
    les di, Self
    add di, $1A0
    push es
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 0
    push 9
    push 3
    push 36
    push 20
    push 20
    mov ax, offset WestVmt
    push ax
    les di, Self
    add di, $4EC
    push es
    push di
    call SEG24.Proc24_0559
  end;
  Bild.Canvas.Draw(0, 0, Bitmaps[0]);
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $1A4
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$C]
  end;
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $2BC
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$C]
  end;
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $3D4
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$C]
  end;
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $4EC
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$C]
  end;
  Height := 76;
  Width := 60;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := 0;
  Left := Integer(MAP.W54FC) - Width;
  Height := 0;
  Show;
end;

{ ADDRESS: MAIN 0x000730b7 }
procedure Proc7_30B7(P: PBlk7);
begin
  Far56CE(P);
  Far20C4(P^.F180);
  Far20C4(P^.F184);
  Far20C4(P^.F188);
  Far20C4(P^.F18C);
  Far20C4(P^.F190);
  Far20C4(P^.F194);
  Far20C4(P^.F198);
  Far20C4(P^.F19C);
  Far20C4(P^.F1A0);
end;

{ ADDRESS: MAIN 0x0007314f }
procedure Proc7_314F(var A0);
var View: TModeView7 absolute A0;
begin
  asm
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $604
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$C]
  end;
  View.Buttons[0].Selected := 0;
  View.Buttons[1].Selected := 0;
  View.Buttons[2].Selected := 0;
  View.Buttons[3].Selected := 0;
  case DataVal.Pred7c of
    0: View.Buttons[0].Selected := 1;
    3: View.Buttons[1].Selected := 1;
    2: View.Buttons[2].Selected := 1;
    1: View.Buttons[3].Selected := 1;
  end;
  { Near VMT +14 redraws each button with the owning image. }
  asm
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $1A4
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $2BC
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $3D4
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $4EC
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
  end;
  TForm(@A0).Height := View.Image.Height;
end;

{ ADDRESS: MAIN 0x00073243 }
procedure Proc7_3243(var A0);
begin
  Far17E1(0, A0);
end;

{ ADDRESS: MAIN 0x00073256 }
procedure Proc7_3256(var A0: TModeView7);
begin
  A0.Buttons[0].Selected := 0;
  A0.Buttons[1].Selected := 0;
  A0.Buttons[2].Selected := 0;
  A0.Buttons[3].Selected := 0;
  case DataVal.Pred7c of
    0: A0.Buttons[0].Selected := 1;
    3: A0.Buttons[1].Selected := 1;
    2: A0.Buttons[2].Selected := 1;
    1: A0.Buttons[3].Selected := 1;
  end;
  { Near VMT +14 redraws each button with the owning image. }
  asm
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $1A4
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $2BC
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $3D4
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
    les di, A0
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $4EC
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$14]
  end;
  A0.Image.Refresh;
end;

procedure Proc7_3329(A0, A1, A2: Word; A3: Byte; A4, A5: Word; var A6: TObs3329);
begin
  A6.B71A := 0;
  if Proc24_0666(A4, A5, A6.F17C, @A6.Items[0])
     or Proc24_0666(A4, A5, A6.F17C, @A6.Items[1])
     or Proc24_0666(A4, A5, A6.F17C, @A6.Items[2])
     or Proc24_0666(A4, A5, A6.F17C, @A6.Items[3])
     or A6.Sub604.Disp^.H1C(A4, A5, A6.F17C, @A6.Sub604) then
    Far22C6(A6.F17C^)
  else if (SmallInt(A4) >= $10) and (SmallInt(A4) <= A6.W22) and (SmallInt(A5) >= 0)
         and (SmallInt(A5) < $10) then
  begin
    A6.B71A := 1;
    Far348A(@A6.W71B);
    A6.W71B := A6.W71B - A6.W1E;
    A6.W71D := A6.W71D - A6.W20;
    if A6.B725 = 0 then
    begin
      A6.W723 := A6.W24;
      Far17E1($10, A6);
    end;
    if (A3 and $40) <> 0 then
      A6.B725 := 1
    else
      A6.B725 := 0;
  end;
end;

procedure Far348A(A0: Pointer);
begin
end;

procedure Proc7_346F;
begin
end;

procedure Proc7_34FC(A0, A1, A2, A3, A4, A5: Word; var A6: TObs3329);
begin
  if A6.Sub604.Disp^.H20(A4, A5, A6.F17C, @A6.Sub604) then
    Far22C6(A6.F17C^)
  else if (A6.B71A <> 0) and (A6.B725 = 0) then
    Far17E1(A6.W723, A6);
end;

procedure Proc7_3557;
begin
end;

{ ADDRESS: MAIN 0x00073682 }
procedure Proc7_3682(A0: Pointer);
type
  PCheck7 = ^TRec409;
begin
  if Proc24_0409(PCheck7(A0)^) then
    Proc7_3A95(PObs7(G6ED0)^);
end;

{ ADDRESS: MAIN 0x000736a2 }
function Proc7_36A2(A0, A1: Word; A2: Byte; A3, A4: Word; A5: Pointer): Boolean;
type
  PRectState7 = ^TRectState24;
begin
  if Proc24_0431(A0, A1, A2, A3, A4, PRectState7(A5)^) then
    Proc7_36A2 := True
  else
    Proc7_36A2 := False;
end;

{ ADDRESS: MAIN 0x000736d5 }
procedure Proc7_36D5(A0: PSub7);
var
  Q: PSub7;
begin
  Q := @PObs7(G6ED0)^.Sub180;
  if Proc24_03CC(Q) then
  begin
    Q^.W1F := Q^.W1F - 1;
    Q^.Disp^.H14(PObs7(G6ED0)^.F17C, Q);
  end;
  if not Proc24_03CC(Q) then
    A0^.Disp^.H10(PObs7(G6ED0)^.F17C, @PObs7(G6ED0)^.Sub5F9, A0);
  if Proc24_03E7(Q) then
    PObs7(G6ED0)^.Items[1].Disp^.H0C(PObs7(G6ED0)^.F17C, @PObs7(G6ED0)^.Items[1]);
end;

{ ADDRESS: MAIN 0x00073776 }
procedure Proc7_3776(A0: PSub7);
var
  Q: PSub7;
begin
  Q := @PObs7(G6ED0)^.Sub180;
  if Proc24_03E7(Q) then
  begin
    Q^.W1F := Q^.W1F + 1;
    Q^.Disp^.H14(PObs7(G6ED0)^.F17C, Q);
  end;
  if not Proc24_03E7(Q) then
    A0^.Disp^.H10(PObs7(G6ED0)^.F17C, @PObs7(G6ED0)^.Sub5F9, A0);
  if Proc24_03CC(Q) then
    PObs7(G6ED0)^.Items[0].Disp^.H0C(PObs7(G6ED0)^.F17C, @PObs7(G6ED0)^.Items[0]);
end;

{ ADDRESS: MAIN 0x00073817 }
procedure Proc7_3817;
type
  PControl7 = ^TControl;
begin
  PControl7(@MAP.Pad66CA)^.Enabled := True;
  Proc7_3DFA(PObs7(G6ED0)^);
end;

{ ADDRESS: MAIN 0x00073836 }
procedure Proc7_3836;
type
  PCheck7 = ^TRec409;
begin
  if Proc24_0409(PCheck7(@PObs7(G6ED0)^.Sub180)^) then
    Proc7_3A95(PObs7(G6ED0)^);
end;

{$F-}
{ ADDRESS: MAIN 0x0007385b }
procedure Proc7_385B;
var
  Next: PTextNode7;
  Head: PTextNode7 absolute MAP.Pad6ED4;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, SizeOf(TTextNode7));
    Head := Next;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007389d }
procedure Proc7_389D(A0: string);
var
  Node: PTextNode7;
  Head: PTextNode7 absolute MAP.Pad6ED4;
begin
  GetMem(Node, SizeOf(TTextNode7));
  Node^.Next := Head;
  Node^.Text := A0;
  Head := Node;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007390d }
function Proc7_390D(Index: Integer): string;
const
  Missing = 'Fehler!!';
var
  I: Integer;
  Node: PTextNode7;
  Head: PTextNode7 absolute MAP.Pad6ED4;
begin
  I := 0;
  Node := Head;
  while (I < Index) and (Node <> nil) do
  begin
    Inc(I);
    Node := Node^.Next;
  end;
  if Node <> nil then
    Proc7_390D := Node^.Text
  else
    Proc7_390D := Missing;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00073983 }
procedure Proc7_3983;
type
  TMapPath7 = string[145];
  PMapPath7 = ^TMapPath7;
var
  Search: TSearchRec;
  Count: Integer;
  Store: TTextStore7 absolute MAP.Pad6ED4;
begin
  Proc7_385B;
  Count := 0;
  if FindFirst(PMapPath7(@MAP.TileAnchorA[$2C])^ + '*.map', $3F, Search) = 0 then
  begin
    Delete(Search.Name, Length(Search.Name) - 3, 4);
    Proc7_389D(Search.Name);
    Count := 1;
    while FindNext(Search) = 0 do
    begin
      Delete(Search.Name, Length(Search.Name) - 3, 4);
      Proc7_389D(Search.Name);
      Inc(Count);
    end;
  end;
  Store.Count := Count;
end;
{$F+}

{ ADDRESS: MAIN 0x00073a13 }
procedure Proc7_3A13(var A0: TObs7);
var
  I: Integer;
  Store: TTextStore7 absolute MAP.Pad6ED4;
begin
  if not Store.Loaded then
  begin
    Proc7_3983;
    Store.Loaded := True;
  end;
  with A0.Sub180 do
  begin
    for I := 1 to Store.Count do
      Names^[I] := Proc7_390D(I - 1);
    W1D := Store.Count;
    W1F := 1;
  end;
end;

{ ADDRESS: MAIN 0x00073a95 }
procedure Proc7_3A95(var A0: TObs7);
type
  TMapName7 = packed record
    Pad0: array[0..$53] of Byte;
    Name: string[12];
  end;
  TLoadTimer7 = packed record
    Pad0: array[0..$183] of Byte;
    Timer: TTimer;
  end;
  PLoadTimer7 = ^TLoadTimer7;
var
  { shortcut: rebind this view when the DataVal span ending at Set1358 is regenerated. }
  MapName: TMapName7 absolute DataVal.PadData1200_0000;
begin
  MapName.Name := A0.Sub180.Names^[A0.Sub180.W1B] + '.map';
  TForm(PPointer7(@MAP.Pad66CA[0])^).Hide;
  PLoadTimer7(P6456)^.Timer.Tag := 1000;
  MAP.PTRec6456(P6456)^.B190 := 1;
  MAP.PTRec6456(P6456)^.B191 := 0;
  PLoadTimer7(P6456)^.Timer.Interval := 1;
  PLoadTimer7(P6456)^.Timer.Enabled := True;
  Proc7_3DFA(A0);
end;

{ ADDRESS: MAIN 0x00073b46 }
procedure TLadenForm.Proc7_3B46;
type
  TVmt7 = packed record
    Size, NegSize: Word;
    Reserved: LongInt;
    Action, Draw, Command, Paint, Destroy, Press, Release: Pointer;
  end;
  TDirectory7 = string[247];
  PDirectory7 = ^TDirectory7;
const
  SelectorVmt: TVmt7 = (Size: $21; NegSize: $FFDF; Reserved: 0;
    Action: @Proc7_3682; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1838; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_1919; Release: @Proc7_36A2);
  UpVmt: TVmt7 = (Size: $116; NegSize: $FEEA; Reserved: 0;
    Action: @Proc7_36D5; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1432; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_14C1; Release: @DATEN.Proc2_14F7);
  DownVmt: TVmt7 = (Size: $116; NegSize: $FEEA; Reserved: 0;
    Action: @Proc7_3776; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1432; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_14C1; Release: @DATEN.Proc2_14F7);
  CancelVmt: TVmt7 = (Size: $116; NegSize: $FEEA; Reserved: 0;
    Action: @Proc7_3817; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1432; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_14C1; Release: @DATEN.Proc2_14F7);
  LoadVmt: TVmt7 = (Size: $116; NegSize: $FEEA; Reserved: 0;
    Action: @Proc7_3836; Draw: @SEG24.Proc24_00BA; Command: @SEG24.Proc24_00E4;
    Paint: @DATEN.Proc2_1432; Destroy: @SEG24.Proc24_011D; Press: @DATEN.Proc2_14C1; Release: @DATEN.Proc2_14F7);
  EmptyCaption: Byte = 0; { Empty short-string length byte. }
var
  Store: TTextStore7 absolute MAP.Pad6ED4;
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'datwin2a.bmp');
  asm
    mov di, offset MAP.ShutdownObjects
    push ds
    push di
    mov di, offset MAP.ShutdownObjects+4
    push ds
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 9
    push 0
    push 0
    push 16
    push 16
    mov ax, offset CancelVmt
    push ax
    les di, Self
    add di, $4E3
    push es
    push di
    call SEG24.Proc24_083B
  end;
  asm
    mov di, offset MAP.ShutdownObjects+8
    push ds
    push di
    mov di, offset MAP.ShutdownObjects+12
    push ds
    push di
    les di, dword ptr MAP.Pad734E[0]
    add di, $700
    push es
    push di
    push 9
    push 34
    push 186
    push 78
    push 17
    mov ax, offset LoadVmt
    push ax
    les di, Self
    add di, $3CD
    push es
    push di
    call SEG24.Proc24_083B
  end;
  asm
    mov di, offset MAP.ShutdownObjects+16
    push ds
    push di
    push 9
    push 10
    push 15
    push 24
    push 46
    push 96
    push 108
    mov ax, offset SelectorVmt
    push ax
    les di, Self
    add di, $180
    push es
    push di
    call SEG24.Proc24_0316
  end;
  asm
    mov di, offset MAP.ShutdownObjects+20
    push ds
    push di
    mov di, offset MAP.ShutdownObjects+24
    push ds
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 9
    push 57
    push 159
    push 28
    push 17
    mov ax, offset DownVmt
    push ax
    les di, Self
    add di, $2B7
    push es
    push di
    call SEG24.Proc24_083B
  end;
  asm
    mov di, offset MAP.ShutdownObjects+28
    push ds
    push di
    mov di, offset MAP.ShutdownObjects+32
    push ds
    push di
    mov di, offset EmptyCaption
    push ds
    push di
    push 9
    push 57
    push 25
    push 28
    push 17
    mov ax, offset UpVmt
    push ax
    les di, Self
    add di, $1A1
    push es
    push di
    call SEG24.Proc24_083B
  end;
  Store.Loaded := False;
  Proc7_3A13(PObs7(Self)^);
  Height := 210;
  Width := 146;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := Integer(MAP.W54FE) - Height;
  Left := (Integer(MAP.W54FC) - Width) div 2;
  Bild.Canvas.Draw(0, 0, BackgroundBitmap);
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $180
    push es
    push di
    mov di, es:[di+9]
    call dword ptr [di+$C]
  end;
  if SEG24.Proc24_03CC(@Selector) then
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $1A1
    push es
    push di
    mov di, es:[di+9]
    call dword ptr [di+$C]
  end;
  if SEG24.Proc24_03E7(@Selector) then
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $2B7
    push es
    push di
    mov di, es:[di+9]
    call dword ptr [di+$C]
  end;
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $3CD
    push es
    push di
    mov di, es:[di+9]
    call dword ptr [di+$C]
  end;
  asm
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $4E3
    push es
    push di
    mov di, es:[di+9]
    call dword ptr [di+$C]
  end;
  Bild.Refresh;
  Show;
  BringToFront;
end;

{ ADDRESS: MAIN 0x00073dfa }
procedure Proc7_3DFA(var A0: TObs7);
type
  PClose7 = ^TClose7;
  TClose7 = packed record
    Pad: array[0..$5F8] of Byte;
    Child: TObject;
  end;
begin
  TForm(@A0).Hide;
  PClose7(@A0)^.Child.Free;
  TForm(@A0).Close;
end;

procedure Proc7_3E24(A0, A1, A2: Word; A3: Byte; A4, A5: Word; A6: PObs7);
begin
  if A6^.Sub180.Disp^.H20(A4, A5, A3, A6^.F17C, @A6^.Sub180)
     or A6^.Items[3].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[3])
     or A6^.Items[2].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[2])
     or A6^.Items[1].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[1])
     or A6^.Items[0].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[0]) then
    Far22C6(A6^.F17C^);
end;

procedure Proc7_3EF5(A0, A1, A2, A3, A4, A5: Word; P: POuter7);
label Tail, Done;
begin
  if P^.Items[2].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[2]) <> 0 then goto Tail;
  if P^.Items[3].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[3]) <> 0 then goto Tail;
  if P^.Items[1].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[1]) <> 0 then goto Tail;
  if P^.Items[0].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[0]) = 0 then goto Done;
Tail:
  Far22C6(P^.F17C^);
Done:
end;

procedure Proc7_3F9B(A0, A1: Word; P: PByte7; A4, A5: Word);
begin
  P^ := 2;
end;

{ ADDRESS: MAIN 0x00073329 }
procedure TKompassform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
label RefreshImage, Unhandled, Done;
type
  PDragPoint7 = ^TPoint;
begin
  Drag.Active := 0;
  SEG24.Proc24_0666(X, Y, Pointer(Bild), @ModeButtons[0]);
  asm
    or al, al
    jz @Next
    jmp RefreshImage
@Next:
  end;
  SEG24.Proc24_0666(X, Y, Pointer(Bild), @ModeButtons[1]);
  asm
    or al, al
    jnz RefreshImage
  end;
  SEG24.Proc24_0666(X, Y, Pointer(Bild), @ModeButtons[2]);
  asm
    or al, al
    jnz RefreshImage
  end;
  SEG24.Proc24_0666(X, Y, Pointer(Bild), @ModeButtons[3]);
  asm
    or al, al
    jnz RefreshImage
  end;
  asm
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $604
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$1C]
    or al, al
    jz Unhandled
  end;
RefreshImage:
  Bild.Refresh;
  goto Done;
Unhandled:
  if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
  begin
    Drag.Active := 1;
    GetCursorPos(PDragPoint7(@Drag.OriginX)^);
    Drag.OriginX := Drag.OriginX - Left;
    Drag.OriginY := Drag.OriginY - Top;
    if Drag.Latched = 0 then
    begin
      Drag.SavedHeight := Height;
      Height := 16;
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;
Done:

end;

{ ADDRESS: MAIN 0x000734fc }
procedure TKompassform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
label Unhandled, Done;
type
  PDrag7 = ^TDrag7;
  TDrag7 = packed record
    Pad: array[0..$719] of Byte;
    Active: Byte;
    Origin, Current: TPoint;
    SavedHeight: Integer;
    Latched: Byte;
  end;
var
  View: PDrag7 absolute Self;
begin
  { The embedded object's VMT is a near DS pointer at +9. }
  asm
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $604
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$20]
    or al, al
    jz Unhandled
  end;
  Bild.Refresh;
  goto Done;
Unhandled:
  if (View^.Active <> 0) and (View^.Latched = 0) then
    Height := View^.SavedHeight;
Done:

end;

{ ADDRESS: MAIN 0x0007346f }
procedure TKompassform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PDrag7 = ^TDrag7;
  TDrag7 = packed record
    Pad: array[0..$719] of Byte;
    Active: Byte;
    Origin, Current: TPoint;
  end;
var
  View: PDrag7 absolute Self;
begin
  if (View^.Active <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(View^.Current);
    Left := Proc6_0F53(Integer(MAP.W54FC) - Width,
      Proc6_0F19(0, View^.Current.X - View^.Origin.X));
    Top := Proc6_0F53(Integer(MAP.W54FE) - Height,
      Proc6_0F19(0, View^.Current.Y - View^.Origin.Y));
  end;

end;

{ ADDRESS: MAIN 0x00073557 }
procedure TKompassform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  DATWIN.Proc4_2E09(Pointer(Sender), @Key, Shift, @MAP.P6532^);
end;

{ ADDRESS: MAIN 0x00073e24 }
procedure TLadenForm.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
label Done;
begin
  { The selector accepts Shift; the four button probes use X/Y only. }
  asm
    push X
    push Y
    mov al, byte ptr Shift
    push ax
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $180
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$20]
    or al, al
    jz @Next
    jmp @Refresh
@Next:
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $4E3
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$1C]
    or al, al
    jne @Refresh
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $3CD
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$1C]
    or al, al
    jne @Refresh
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $2B7
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$1C]
    or al, al
    jne @Refresh
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $1A1
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$1C]
    or al, al
    jz Done
@Refresh:
  end;
  Bild.Refresh;
Done:

end;

{ ADDRESS: MAIN 0x00073ef5 }
procedure TLadenForm.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
label Done;
begin
  { Native near VMT words at +9; preserve release order and Boolean short circuit. }
  asm
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $3CD
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$20]
    or al, al
    jne @Refresh
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $4E3
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$20]
    or al, al
    jne @Refresh
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $2B7
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$20]
    or al, al
    jne @Refresh
    push X
    push Y
    les di, Self
    push word ptr es:[di+$17E]
    push word ptr es:[di+$17C]
    add di, $1A1
    push es
    push di
    mov di, word ptr es:[di+9]
    call dword ptr [di+$20]
    or al, al
    jz Done
@Refresh:
  end;
  Bild.Refresh;
Done:

end;

{ ADDRESS: MAIN 0x00073f9b }
procedure TLadenForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

{ ADDRESS: MAIN 0x00072742 }
procedure TInfobox2.InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PObject7 = ^TObj7;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if (PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B27 <> 0) and Proc7_2478(X, Y, I) then
    begin
      Proc7_0A44(I, PObject7(Self)^);
      Infoimage.Refresh;
      Proc20_30B6(8);
      PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B28 := 1;
    end;

end;

{ ADDRESS: MAIN 0x000727b4 }
procedure TInfobox2.InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PObject7 = ^TObj7;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if (PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B27 <> 0) and
      (PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B28 <> 0) then
    begin
      Proc7_098D(I, PObject7(Self)^);
      Infoimage.Refresh;
      Proc20_30B6(10);
      if Proc7_2478(X, Y, I) then
        Proc7_24D6(I, PObject7(Self)^);
      PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B28 := 0;
    end;

end;

{ ADDRESS: MAIN 0x0007284b }
procedure TInfobox2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  PObject7 = ^TObj7;
  TWords7 = packed record Lo, Hi: Word; end;
  TPopup7 = packed record Pad: array[0..40] of Byte; B29: Byte; end;
  PPopup7 = ^TPopup7;
var
  RawShift: Byte absolute Shift;
  SenderWords: TWords7 absolute Sender;
begin
  if PPopup7(G6628)^.B29 <> 0 then
  begin
    { shortcut: split the popup key-handler arguments until its shared declaration groups pointers. }
    HAUS.Proc9_26F6(SenderWords.Hi, SenderWords.Lo, Seg(Key), Ofs(Key), RawShift,
      Seg(G6628^), Ofs(G6628^));
  end
  else if (RawShift = 0) or (RawShift = 1) then
  begin
    case Key of
      $0D, $1B: Proc7_1EE0(@PObject7(Self)^);
    end;
  end
  else if RawShift = 2 then
  begin
    if Key = $73 then
    begin
      Key := $FF;
      Proc7_1EE0(@PObject7(Self)^);
    end;
  end;

end;
{ Synthetic CallersInit7 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
