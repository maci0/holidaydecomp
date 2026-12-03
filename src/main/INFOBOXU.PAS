unit Infoboxu;
{ Reconstructed scaffold, holiday.exe code segment 7 (16296 bytes).
  This is form unit for TInfobox2; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TInfobox2, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24;

type
  TCompassDragState = packed record
    Active: Byte;
    OriginX, OriginY, CurrentX, CurrentY: Integer;
    SavedHeight: Integer;
    Latched: Byte;
  end;
  TCompassModeButtonState = packed record
    Pad: array[0..$10E] of Byte;
    Selected: Byte;
    Tail: array[0..7] of Byte;
  end;
  PCompassStateView = ^TCompassStateView;
  TCompassStateView = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
    Pad180: array[0..$23] of Byte;
    Buttons: array[0..3] of TCompassModeButtonState;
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
  TInfoGroupLayout = packed record
    W0, W2: Integer;
    B4: Byte;
    Text: string[50];
    W38, W3A: Integer;
    B3C: Byte;
    W3D, W3F: Integer;
  end;
  TInfoGroupLayouts = array[0..0] of TInfoGroupLayout;
  PInfoGroupLayouts = ^TInfoGroupLayouts;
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
  TInfoBoxState = object
    Pad1D: array[1..30] of Byte;
    W1E: Word;
    W20: Word;
    Pad22: array[1..346] of Byte;
    Image: TImage;
    B180: Byte;
    RowVisibilityMasks: Pointer;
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
    PackedMapPoint: LongInt;
    InfoBoxActive: Byte;
    procedure SetFlag;
  end;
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
procedure Far17E1(A0: Word; var A1);
procedure DrawInfoBoxTextRow(A0: ShortInt; var A1: TInfoBoxState);
procedure DrawInfoBoxReleasedButton(A0: ShortInt; var A1: TInfoBoxState);
procedure DrawInfoBoxPressedButton(A0: ShortInt; var A1: TInfoBoxState);
procedure PlaceInfoBoxButton(A0: ShortInt; var A1: TInfoBoxState);
procedure DrawInfoGroupHeader(Group: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoGroupFooter(Group: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoGroup(Group: ShortInt; var Info: TInfoBoxState);
procedure LoadInfoBoxData(var Info: TInfoBoxState);
procedure InitializeInfoBoxEntryBitmaps(Window: Pointer);
procedure UpdateInfoBoxDescriptor(var State: TInfoBoxState);
procedure DrawVisibleInfoBoxSections(var A0: TInfoBoxState);
procedure RedrawInfoBox(var A0: TInfoBoxState);
procedure PositionAndShowInfoBox(A0, A1: Integer; A2: LongInt; var A3: TInfoBoxState);
procedure ShowInfoBoxByCursor(A0, A1: Integer; A2: LongInt; var A3: TInfoBoxState);
procedure HideInfoBox(A0: Pointer);
procedure InitializeInfoBox(var Window);
procedure FreeInfoBoxResources(A0: TForm);
procedure DispatchInfoBoxAction(Action: ShortInt; var State: TInfoBoxState);
procedure Proc7_2742(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc7_27B4(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc7_284B(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Far348A(A0: Pointer);


type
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

uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, DATMENU, MONITOR, SCHLUSS, SEG15, UBERMENU, SOUND, MAP;

procedure Far17E1(A0: Word; var A1);
begin
end;

procedure Far348A(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x0007014b }
procedure DrawInfoBoxTextRow(A0: ShortInt; var A1: TInfoBoxState);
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
var
  Text: string;
begin
  Text := '';
  case A0 of
    0:
      case PRules7(G7372)^[A1.Kind].Group of
        0, 1, 2: Text := PNames7(BuildingLongNamesPtr)^[A1.Kind] + '   ' + IntToStr(A1.Building^.Age) + '_*';
      else Text := PNames7(BuildingLongNamesPtr)^[A1.Kind];
      end;
    1:
      if A1.Kind = 31 then
        Text := PNames7(BuildingLongNamesPtr)^[A1.Special^.Kind]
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
    3: Text := POwnerNames7(@DATEN.Buf0902)^ [TileOwnerIdMap^[PInfoPoint7(@A1.PackedMapPoint)^.Lo,
      PInfoPoint7(@A1.PackedMapPoint)^.Hi]];
    4: Text := GFX.FormatScaledInteger(A1.Money);
    5: Text := GFX.FormatScaledInteger(PCosts7(G736E)^[A1.Kind].Price);
    6: Text := IntToStr(A1.Capacity) + '/' + IntToStr(PRules7(G7372)^[A1.Kind].Capacity);
    7: Text := IntToStr(LongInt(A1.Capacity) * PRules7(G7372)^[A1.Kind].Capacity div 100) +
         '/' + IntToStr(PRules7(G7372)^[A1.Kind].Capacity);
    8: Text := GFX.FormatScaledInteger(A1.Building^.L12 div 4);
    9:
      with A1.Building^ do
      begin
        Text := GFX.FormatScaledHundredths((L16 * 100 div 30) div PRules7(G7372)^[Kind].Capacity);
        A1.TextPairs^[9, 0] := PText26Names7(PPointer7(@MAP.Pad65E8[16])^)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))];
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
    GFX.DrawBitmapText(Pointer(A1.Image), 9, A1.TextRows^[A0].Left0, A1.StoredHeight,
      A1.TextRows^[A0].Right0 - A1.TextRows^[A0].Left0, 0, A1.TextColors^[A0, 0], A1.TextPairs^[A0, 0]);
  if A1.TextRows^[A0].Right1 <> 0 then
    GFX.DrawBitmapText(Pointer(A1.Image), 9, A1.TextRows^[A0].Left1, A1.StoredHeight,
      A1.TextRows^[A0].Right1 - A1.TextRows^[A0].Left1, 0, A1.TextColors^[A0, 2], Text);
  if A1.TextRows^[A0].Right2 <> 0 then
    GFX.DrawBitmapText(Pointer(A1.Image), 9, A1.TextRows^[A0].Left2, A1.StoredHeight,
      A1.TextRows^[A0].Right2 - A1.TextRows^[A0].Left2, 0, A1.TextColors^[A0, 1], A1.TextPairs^[A0, 1]);
  A1.StoredHeight := A1.StoredHeight + A1.TextRows^[A0].Step;
  A1.StoredWidth := GFX.MaxInt32(A1.StoredWidth, A1.TextRows^[A0].MaxHeight);
end;

{ ADDRESS: MAIN 0x0007098d }
procedure DrawInfoBoxReleasedButton(A0: ShortInt; var A1: TInfoBoxState);
var
  DestDC, SourceDC: HDC;
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[A0] do
  begin
    DestDC := A1.Image.Canvas.Handle;
    SourceDC := A1.Bitmaps[B25].Canvas.Handle;
    WinProcs.BitBlt(DestDC, W0, W29, W2, W4, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Pointer(A1.Image), 9, W0, W29 + 2, W2, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070a44 }
procedure DrawInfoBoxPressedButton(A0: ShortInt; var A1: TInfoBoxState);
var
  DestDC, SourceDC: HDC;
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[A0] do
  begin
    DestDC := A1.Image.Canvas.Handle;
    SourceDC := A1.Bitmaps[B26].Canvas.Handle;
    WinProcs.BitBlt(DestDC, W0, W29, W2, W4, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Pointer(A1.Image), 9, W0 + 1, W29 + 3, W2, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070afe }
procedure PlaceInfoBoxButton(A0: ShortInt; var A1: TInfoBoxState);
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[A0] do
  begin
    W29 := A1.StoredHeight;
    B27 := 1;
    B28 := 0;
  end;
  DrawInfoBoxReleasedButton(A0, A1);
end;

{ ADDRESS: MAIN 0x00070b40 }
procedure DrawInfoGroupHeader(Group: ShortInt; var Info: TInfoBoxState);
type
  TInfoHeaderNames = array[0..0] of string[25];
  PInfoHeaderNames = ^TInfoHeaderNames;
begin
  if Group = 2 then
  begin
    with PInfoGroupLayouts(PPointer7(@MAP.Pad65E8[0])^)^[Group] do
      with Info.Building^ do
      begin
        DrawBitmapText(Pointer(Info.Image), 9, W38, Info.StoredHeight, W3A, 0, 0,
          PInfoHeaderNames(PPointer7(@MAP.Pad65E8[16])^)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]);
      end;
  end
  else
  begin
    with PInfoGroupLayouts(PPointer7(@MAP.Pad65E8[0])^)^[Group] do
      DrawBitmapText(Pointer(Info.Image), 9, W38, Info.StoredHeight, W3A, 0, 0, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070c00 }
procedure DrawInfoGroupFooter(Group: ShortInt; var Info: TInfoBoxState);
type
  TInfoFooterRuleView = packed record
    Pad0: array[0..5] of Byte;
    Divisor: Integer;
    Pad8: array[0..11] of Byte;
  end;
  TInfoFooterRules = array[0..0] of TInfoFooterRuleView;
  PInfoFooterRules = ^TInfoFooterRules;
  TInfoTextBlocks = array[0..5] of string[255];
  PInfoTextBlocks = ^TInfoTextBlocks;
begin
  with PInfoGroupLayouts(PPointer7(@MAP.Pad65E8[0])^)^[Group] do
  case Group of
    1:
      DrawBitmapText(Pointer(Info.Image), 9, W3D, Info.StoredHeight, W3F, 0, 1,
        FormatScaledInteger(Info.Building^.L12 div 4) + ' ' + PInfoTextBlocks(PPointer7(@MAP.Pad734E[0])^)^[5]);
    2:
      with Info.Building^ do
        DrawBitmapText(Pointer(Info.Image), 9, W3D, Info.StoredHeight, W3F, 0, 1,
          FormatScaledHundredths((L16 * 100 div 30) div PInfoFooterRules(G7372)^[Kind].Divisor) + ' '
          + PInfoTextBlocks(PPointer7(@MAP.Pad734E[0])^)^[5]);
  end;
end;

{ ADDRESS: MAIN 0x00070d3a }
procedure DrawInfoGroup(Group: ShortInt; var Info: TInfoBoxState);
type
  { shortcut: mask/layout row counts are unresolved, size views when their initializer is recovered. }
  TInfoGroupEntryMasks = array[0..0, 0..8] of Byte;
  PInfoGroupEntryMasks = ^TInfoGroupEntryMasks;
var
  Entry: ShortInt;
begin
  for Entry := 0 to 8 do
    if PInfoGroupEntryMasks(PPointer7(@MAP.Pad65E8[8])^)^[Group, Entry] <> 0 then
      PlaceInfoBoxButton(Entry, Info);
  with PInfoGroupLayouts(PPointer7(@MAP.Pad65E8[0])^)^[Group] do
  begin
    if B4 <> 0 then
      DrawInfoGroupHeader(Group, Info);
    if B3C <> 0 then
      DrawInfoGroupFooter(Group, Info);
    Info.StoredHeight := Info.StoredHeight + W2;
    Info.StoredWidth := MaxInt32(Info.StoredWidth, W0);
  end;
end;

{$I-}
{ ADDRESS: MAIN 0x00070e13 }
procedure LoadInfoBoxData(var Info: TInfoBoxState);
type
  TInfoBoxDataDirectory = string[145];
  PInfoBoxDataDirectory = ^TInfoBoxDataDirectory;
  TInfoBoxRowMasks = array[0..14, 0..16] of Byte;
  PInfoBoxRowMasks = ^TInfoBoxRowMasks;
  TInfoBoxGeometryWords = array[0..16, 0..8] of Integer;
  PInfoBoxGeometryWords = ^TInfoBoxGeometryWords;
  TInfoBoxLayoutFlags = array[0..7, 0..8] of Byte;
  PInfoBoxLayoutFlags = ^TInfoBoxLayoutFlags;
  TInfoBoxEntryFlags = array[0..14, 0..7] of Byte;
  PInfoBoxEntryFlags = ^TInfoBoxEntryFlags;
  TInfoBoxCategoryNames = array[0..10] of string[25];
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
var
  I, Group, Column, Pair, Color, LabelIndex, LayoutIndex, EntryIndex, NameIndex: ShortInt;
  F: TextFile;
  Line: string;
  Spare: Word;
  N: Integer;
begin
  AssignFile(F, PInfoBoxDataDirectory(@MAP.G4DE2)^ + 'Infobox.dat');
  Reset(F);
  Readln(F);
  for Group := 0 to 14 do
  begin
    for I := 0 to 16 do
    begin
      Read(F, N);
      if N = 0 then PInfoBoxRowMasks(Info.RowVisibilityMasks)^[Group, I] := 0
      else PInfoBoxRowMasks(Info.RowVisibilityMasks)^[Group, I] := 1;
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
      PInfoBoxGeometryWords(Info.TextRows)^[I, Column] := StrToInt(Copy(Line, 1, 5));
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
  Info.WidthRef^ := StrToInt(Copy(Line, 1, 5));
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
  Info.HeightRef^ := StrToInt(Copy(Line, 1, 5));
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
      if Copy(Line, 1, 5) = 'cente' then Info.TextColors^[I, Color] := 1
      else if Copy(Line, 1, 5) = ' left' then Info.TextColors^[I, Color] := 0
      else Info.TextColors^[I, Color] := 2;
      Delete(Line, 1, 6);
    end;
  end;
  Readln(F);
  Readln(F);
  Readln(F);
  for LayoutIndex := 0 to 7 do
    with PInfoGroupLayouts(PPointer7(@MAP.Pad65E8[0])^)^[LayoutIndex] do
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
      if N = 0 then PInfoBoxLayoutFlags(PPointer7(@MAP.Pad65E8[8])^)^[LayoutIndex, EntryIndex] := 0
      else PInfoBoxLayoutFlags(PPointer7(@MAP.Pad65E8[8])^)^[LayoutIndex, EntryIndex] := 1;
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
      if N = 0 then PInfoBoxEntryFlags(PPointer7(@MAP.Pad65E8[12])^)^[Group, LayoutIndex] := 0
      else PInfoBoxEntryFlags(PPointer7(@MAP.Pad65E8[12])^)^[Group, LayoutIndex] := 1;
    end;
    Readln(F);
  end;
  CloseFile(F);
  AssignFile(F, PInfoBoxDataDirectory(@MAP.AuktionTxt)^ + 'Infobox.txt');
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
      Info.TextPairs^[I, Pair] := Line;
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
    Info.Labels^[LabelIndex] := Line;
  end;
  Readln(F);
  Readln(F);
  Readln(F);
  for LayoutIndex := 0 to 7 do
    with PInfoGroupLayouts(PPointer7(@MAP.Pad65E8[0])^)^[LayoutIndex] do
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
    Readln(F, PInfoBoxCategoryNames(PPointer7(@MAP.Pad65E8[16])^)^[NameIndex]);
  CloseFile(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000717f3 }
procedure InitializeInfoBoxEntryBitmaps(Window: Pointer);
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
procedure UpdateInfoBoxDescriptor(var State: TInfoBoxState);
type
  TInfoBoxDescriptor = packed record
    Pad0: array[0..$17F] of Byte;
    PreferRegionSelection: Byte;
    Pad181: array[0..31] of Byte;
    Kind, Owner, Tile: Byte;
    Mode: ShortInt;
    DetailState, DetailKind: Byte;
    Total, Value: LongInt;
    Count: Integer;
    DetailExtra: Byte;
    Placement, ClassNode, Region: Pointer;
    Pad1BE: array[0..35] of Byte;
    X, Y: Integer;
  end;
  TInfoBoxKindRule = packed record
    Pad0: array[0..9] of Byte;
    ClassId: Word;
    PadC: array[0..7] of Byte;
  end;
  TInfoBoxKindRules = array[0..0] of TInfoBoxKindRule;
  PInfoBoxKindRules = ^TInfoBoxKindRules;
  TModeBytes7 = array[0..0] of ShortInt;
  PModeBytes7 = ^TModeBytes7;
var
  View: TInfoBoxDescriptor absolute State;
begin
  if IsValidPackedMapPoint(MAP.PLong22(@View.X)^) then
  begin
    if (View.PreferRegionSelection <> 0) and (GetRegionIdAtCell(View.X, View.Y) <> 0) then
    begin
      View.Region := FindRegionById(GetRegionIdAtCell(View.X, View.Y));
      View.Mode := 14;
    end
    else
    begin
      View.Kind := StructureTileKindMap^[View.X, View.Y];
      View.Tile := TerrainBaseKindMap^[View.X, View.Y];
      View.Owner := GetMaxCellHeight(View.X, View.Y);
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
        View.Mode := PModeBytes7(@SCHIRM.Data1600[$17D])^[PInfoBoxKindRules(G7372)^[View.Kind].ClassId];
        if View.Kind <> $1F then
        begin
          QueryClassifiedNodeValues(View.Y, View.X, View.DetailKind,
            View.Total, View.Value, SmallInt(View.Count), View.DetailState, View.DetailExtra);
          View.ClassNode := FindClassifiedNodeAtPoint(View.Y, View.X);
        end
        else
        begin
          View.Placement := FindPlacementContainingPoint(View.Y, View.X);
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
procedure DrawVisibleInfoBoxSections(var A0: TInfoBoxState);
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
      DrawInfoBoxTextRow(I, A0);
  if MAP.Pad645A[$5E] <> 0 then
  begin
    if IsValidPackedMapPoint(MAP.PLong22(@View.X)^) then
    begin
      if (TileOwnerIdMap^[View.X, View.Y] <= 1) and (TerrainBaseKindMap^[View.X, View.Y] <> 2) then
      begin
        for J := 0 to 7 do
          if PButtons7(PPointer7(@MAP.Pad65E8[12])^)^[View.Mode, J] <> 0 then
            DrawInfoGroup(J, A0);
      end
      else
        DrawInfoGroup(7, A0);
    end
    else
      DrawInfoGroup(7, A0);
  end;
end;

{ ADDRESS: MAIN 0x00071b92 }
procedure RedrawInfoBox(var A0: TInfoBoxState);
var
  DestDC, SourceDC: HDC;
begin
  SourceDC := A0.Bitmaps[8].Canvas.Handle;
  DestDC := A0.Image.Canvas.Handle;
  WinProcs.BitBlt(DestDC, 0, 0, A0.WidthRef^, A0.HeightRef^, SourceDC, 0, 0, SRCCOPY);
  UpdateInfoBoxDescriptor(A0);
  A0.StoredWidth := 0;
  A0.StoredHeight := 3;
  DrawVisibleInfoBoxSections(A0);
  A0.StoredHeight := A0.StoredHeight + 2;
  DestDC := A0.Image.Canvas.Handle;
  SourceDC := A0.Bitmaps[8].Canvas.Handle;
  WinProcs.BitBlt(DestDC, A0.StoredWidth - 3, 0, 4, A0.StoredHeight, SourceDC, $11B, 0, SRCCOPY);
  WinProcs.BitBlt(DestDC, 0, A0.StoredHeight - 3, A0.StoredWidth - 1, 4, SourceDC, 0, $CB, SRCCOPY);
  A0.Image.Refresh;
end;

{ ADDRESS: MAIN 0x00071ccf }
procedure PositionAndShowInfoBox(A0, A1: Integer; A2: LongInt; var A3: TInfoBoxState);
begin
  A3.InfoBoxActive := 1;
  A3.PackedMapPoint := A2;
  TForm(@A3).Height := 0;
  A3.Image.Top := 0;
  A3.Image.Left := 0;
  A3.Image.Width := A3.WidthRef^;
  A3.Image.Height := A3.HeightRef^;
  RedrawInfoBox(A3);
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
    if A0 + $14 + A3.StoredWidth < TForm(MainScreenFormPtr).ClientWidth then
      TForm(@A3).Left := A0 + $A + TForm(MainScreenFormPtr).Left
    else
      TForm(@A3).Left := A0 - $A - A3.StoredWidth + TForm(MainScreenFormPtr).Left;
    if A1 + $14 + A3.StoredHeight < TForm(MainScreenFormPtr).ClientHeight then
      TForm(@A3).Top := A1 + $A + TForm(MainScreenFormPtr).Top
    else
      TForm(@A3).Top := A1 - $A - A3.StoredHeight + TForm(MainScreenFormPtr).Top;
  end;
  TForm(@A3).BringToFront;
  TForm(@A3).Height := A3.StoredHeight;
end;

{ ADDRESS: MAIN 0x00071e83 }
procedure TInfoBoxState.SetFlag;
begin
  B180 := 1;
  PositionAndShowInfoBox(W1E, W20, PackedMapPoint, Self);
end;

{ ADDRESS: MAIN 0x00071eac }
procedure ShowInfoBoxByCursor(A0, A1: Integer; A2: LongInt; var A3: TInfoBoxState);
begin
  A3.B180 := 0;
  if MAP.Pad645A[$5E] <> 0 then
    SaveAndDisableOtherWindows(7);
  PositionAndShowInfoBox(A0, A1, A2, A3);
end;

{ ADDRESS: MAIN 0x00071ee0 }
procedure HideInfoBox(A0: Pointer);
type
  PObject7 = ^TInfoBoxState;
begin
  TForm(A0).Height := 0;
  PObject7(A0)^.InfoBoxActive := 0;
  if MAP.Pad645A[$5E] <> 0 then
    RestoreWindowEnabledStates;
  TForm(MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00071f69 }
procedure InitializeInfoBox(var Window);
type
  TInfoBoxBitmapDirectory = string[247];
  PInfoBoxBitmapDirectory = ^TInfoBoxBitmapDirectory;
const
  InfoBoxStateSizeCheck = 1 div Ord(SizeOf(TInfoBoxState) = $1E7);
var
  Info: TInfoBoxState absolute Window;
begin
  Info.Bitmaps[8] := Graphics.TBitmap.Create;
  Info.Bitmaps[0] := Graphics.TBitmap.Create;
  Info.Bitmaps[1] := Graphics.TBitmap.Create;
  Info.Bitmaps[2] := Graphics.TBitmap.Create;
  Info.Bitmaps[3] := Graphics.TBitmap.Create;
  Info.Bitmaps[4] := Graphics.TBitmap.Create;
  Info.Bitmaps[5] := Graphics.TBitmap.Create;
  Info.Bitmaps[6] := Graphics.TBitmap.Create;
  Info.Bitmaps[7] := Graphics.TBitmap.Create;
  Info.Bitmaps[8].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'Infobox.bmp');
  Info.Bitmaps[0].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBButton.bmp');
  Info.Bitmaps[1].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBButpre.bmp');
  Info.Bitmaps[2].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBBlnk.bmp');
  Info.Bitmaps[3].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBBlnkpr.bmp');
  Info.Bitmaps[4].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBBrts.bmp');
  Info.Bitmaps[5].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBBrtspr.bmp');
  Info.Bitmaps[6].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBButton.bmp');
  Info.Bitmaps[7].LoadFromFile(PInfoBoxBitmapDirectory(@MAP.G4F98)^ + 'IBButpre.bmp');
  GetMem(PPointer7(@MAP.Pad65E8[0])^, 520);
  GetMem(PPointer7(@MAP.Pad65E8[4])^, 387);
  GetMem(PPointer7(@MAP.Pad65E8[8])^, 72);
  GetMem(PPointer7(@MAP.Pad65E8[12])^, 120);
  GetMem(Info.RowVisibilityMasks, 255);
  GetMem(Info.TextRows, 306);
  GetMem(Info.WidthRef, 2);
  GetMem(Info.HeightRef, 2);
  GetMem(Info.TextPairs, 8704);
  GetMem(Info.TextColors, 102);
  GetMem(Info.Labels, 2560);
  GetMem(PPointer7(@MAP.Pad65E8[16])^, 286);
  LoadInfoBoxData(Info);
  InitializeInfoBoxEntryBitmaps(@Window);
  TForm(@Window).Height := 0;
  Info.InfoBoxActive := 0;
  TForm(@Window).Show;
end;


{ ADDRESS: MAIN 0x00072302 }
procedure FreeInfoBoxResources(A0: TForm);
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
function PointInInfoBoxButton(X, Y: Integer; Entry: ShortInt): Boolean;
begin
  with PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[Entry] do
    if (W0 <= X) and (W29 <= Y) and (W0 + W2 >= X) and (W29 + W4 >= Y) then
      PointInInfoBoxButton := True
    else
      PointInInfoBoxButton := False;
end;
{$F+}

{ ADDRESS: MAIN 0x000724d6 }
procedure DispatchInfoBoxAction(Action: ShortInt; var State: TInfoBoxState);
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
  TInfoBoxActionView = packed record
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
  TGate7 = packed record
    Pad0: array[0..$1DF] of Byte;
    Pending: LongInt;
  end;
  PGate7 = ^TGate7;
  PPGate7 = ^PGate7;
var
  Unused: array[0..7] of Byte;
  View: TInfoBoxActionView absolute State;
begin
  case Action of
    0:
      begin
        DATEN.PurchaseItem(View.Node.Ptr, 1);
        RedrawInfoBox(State);
      end;
    1:
      begin
        if DATEN.ClassCategories[PRules7(G7372)^[View.Node.Ptr^.Kind].Category] = 0 then
          with View.Node.Ptr^ do ValueA := DATEN.StepFeeDown(ValueA)
        else
          with View.Node.Ptr^ do ValueB := DATEN.StepPriceDown(ValueB);
        RedrawInfoBox(State);
      end;
    2:
      begin
        if DATEN.ClassCategories[PRules7(G7372)^[View.Node.Ptr^.Kind].Category] = 0 then
          with View.Node.Ptr^ do ValueA := DATEN.StepFeeUp(ValueA)
        else
          with View.Node.Ptr^ do
          begin
            ValueB := DATEN.StepPriceUp(ValueB, Kind);
          end;
        RedrawInfoBox(State);
      end;
    4:
      begin
        with View.Node.Ptr^ do
          if PPGate7(@MAP.Pad6536)^^.Pending = 0 then
          begin
            if GFX.PRecE16(G736E)^[View.Kind].A <= 10 then
              DATEN.ArmTimedEvent(9, 1, 0, GFX.PRecE16(G736E)^[View.Kind].C * 2, 0, Y, X)
            else
              DATEN.ArmTimedEvent(9, 1, 0, GFX.PRecE16(G736E)^[View.Kind].A div 4, 0, Y, X);
            RedrawInfoBox(State);
          end;
      end;
    3:
      begin
        DATEN.PayForConstructionSpeedup(View.Other.Ptr, 1);
        RedrawInfoBox(State);
      end;
    5: HideInfoBox(@State);
    6: HideInfoBox(@State);
    7: State.SetFlag;
    8:
      begin
        HideInfoBox(@State);
        UBERMENU.ShowMenu(UBERMENU.PMenuWindowState(GFX.PPtr6(@MAP.MenuWindowOffset)^)^);
      end;
  end;
end;

procedure Proc7_2742;
begin
end;

{ ADDRESS: MAIN 0x00072742 }
procedure TInfobox2.InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PObject7 = ^TInfoBoxState;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if (PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B27 <> 0) and PointInInfoBoxButton(X, Y, I) then
    begin
      DrawInfoBoxPressedButton(I, PObject7(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(8);
      PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B28 := 1;
    end;

end;

procedure Proc7_27B4;
begin
end;

{ ADDRESS: MAIN 0x000727b4 }
procedure TInfobox2.InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PObject7 = ^TInfoBoxState;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if (PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B27 <> 0) and
      (PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B28 <> 0) then
    begin
      DrawInfoBoxReleasedButton(I, PObject7(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(10);
      if PointInInfoBoxButton(X, Y, I) then
        DispatchInfoBoxAction(I, PObject7(Self)^);
      PEntries7(PPointer7(@MAP.Pad65E8[4])^)^[I].B28 := 0;
    end;

end;

procedure Proc7_284B;
begin
end;

{ ADDRESS: MAIN 0x0007284b }
procedure TInfobox2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  PObject7 = ^TInfoBoxState;
var
  RawShift: Byte absolute Shift;
begin
  if MONITOR.TFernseher(MAP.MonitorFormPtr).Visible then
  begin
    MONITOR.TFernseher(MAP.MonitorFormPtr).FormKeyDown(Sender, Key, Shift);
  end
  else if (RawShift = 0) or (RawShift = 1) then
  begin
    case Key of
      $0D, $1B: HideInfoBox(@PObject7(Self)^);
    end;
  end
  else if RawShift = 2 then
  begin
    if Key = $73 then
    begin
      Key := $FF;
      HideInfoBox(@PObject7(Self)^);
    end;
  end;

end;
{ Synthetic CallersInit7 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
