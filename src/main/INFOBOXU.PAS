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
  PMapFileNameNode = ^TMapFileNameNode;
  TMapFileNameNode = packed record
    Text: string[255];
    Next: PMapFileNameNode;
  end;
  TMapFileNameCache = packed record
    Head: PMapFileNameNode;
    Count: Integer;
    Loaded: Boolean;
  end;
  TMapFileNameRows = array[1..255] of string[255];
  PMapFileNameRows = ^TMapFileNameRows;
  TInfoBoxButton = packed record
    Left, Width, Height: Integer;
    Text: string[30];
    ReleasedBitmapIndex, PressedBitmapIndex: ShortInt;
    Visible, Pressed: Byte;
    Top: Integer;
  end;
  TInfoBoxButtonTable = array[0..127] of TInfoBoxButton;
  PInfoBoxButtonTable = ^TInfoBoxButtonTable;
  TInfoGroupLayout = packed record
    MinimumWindowWidth, HeightAdvance: Integer;
    HasHeader: Byte;
    Text: string[50];
    HeaderLeft, HeaderWidth: Integer;
    HasFooter: Byte;
    FooterLeft, FooterWidth: Integer;
  end;
  TInfoGroupLayouts = array[0..0] of TInfoGroupLayout;
  PInfoGroupLayouts = ^TInfoGroupLayouts;
  PPointer7 = ^Pointer;
  PInteger7 = ^Integer;
  TInfoBoxTextRowLayout = packed record
    HeightAdvance, LeadingTextLeft, LeadingTextRight, ValueTextLeft, ValueTextRight, TrailingTextLeft,
      TrailingTextRight, Spare, MinimumWindowWidth: Integer;
  end;
  TInfoBoxTextRowLayouts = array[0..16] of TInfoBoxTextRowLayout;
  PInfoBoxTextRowLayouts = ^TInfoBoxTextRowLayouts;
  TInfoBoxTextAlignments = array[0..16, 0..2] of Word;
  PInfoBoxTextAlignments = ^TInfoBoxTextAlignments;
  TInfoBoxRowTextPairs = array[0..16, 0..1] of string[255];
  PInfoBoxRowTextPairs = ^TInfoBoxRowTextPairs;
  TInfoBoxTerrainLabels = array[0..9] of string[255];
  PInfoBoxTerrainLabels = ^TInfoBoxTerrainLabels;
  TInfoBoxBuildingView = packed record
    Kind, Age: Byte;
    Pad2: array[0..15] of Byte;
    L12, L16: LongInt;
  end;
  PInfoBoxBuildingView = ^TInfoBoxBuildingView;
  TInfoBoxPlacementView = packed record
    Pad0: array[0..4] of Byte;
    TicksRemaining: Integer;
    Kind: Byte;
  end;
  PInfoBoxPlacementView = ^TInfoBoxPlacementView;
  TInfoBoxRegionView = packed record
    Pad0: array[0..3] of Byte;
    B4: Byte;
    Pad5: array[0..$E8] of Byte;
    LEE: LongInt;
    PadF2: array[0..$25F] of Byte;
    LandTileCount: Word;
  end;
  PInfoBoxRegionView = ^TInfoBoxRegionView;
  TInfoBoxState = object
    Pad1D: array[1..30] of Byte;
    StoredLeft: Word;
    StoredTop: Word;
    Pad22: array[1..346] of Byte;
    Image: TImage;
    UseStoredScreenPosition: Byte;
    RowVisibilityMasks: Pointer;
    TextRows: PInfoBoxTextRowLayouts;
    WidthRef, HeightRef: PInteger7;
    TextPairs: PInfoBoxRowTextPairs;
    TextAlignments: PInfoBoxTextAlignments;
    Labels: PInfoBoxTerrainLabels;
    StoredHeight, StoredWidth: Integer;
    Kind, Terrain, TerrainGroup, DisplayMode, B1A5, Rate: Byte;
    Money: LongInt;
    Pad1AB: array[0..3] of Byte;
    Capacity: Integer;
    B1B1: Byte;
    Special: PInfoBoxPlacementView;
    Building: PInfoBoxBuildingView;
    Region: PInfoBoxRegionView;
    Bitmaps: array[0..8] of Graphics.TBitmap;
    PackedMapPoint: LongInt;
    InfoBoxActive: Byte;
    procedure SetFlag;
  end;
  PByte7 = ^Byte;

  TControlDispatchSlotsView = packed record
    Pad0: array[0..11] of Byte;
    H0C: procedure(A0, A1: Pointer);
    H10: procedure(A0, A1, A2: Pointer);
    H14: procedure(A0, A1: Pointer);
    Pad18: array[0..3] of Byte;
    H1C: function(A0, A1: Word; A2, A3: Pointer): Boolean;
    H20: function(A0, A1: Word; A2: Byte; A3, A4: Pointer): Boolean;
  end;
  PControlDispatchSlotsView = ^TControlDispatchSlotsView;
  TEmbeddedControlListView = packed record
    Pad0: array[0..8] of Byte;
    Dispatch: PControlDispatchSlotsView;
    Pad1: array[0..9] of Byte;
    FileNames: PMapFileNameRows;
    SelectedIndex, ItemCount: Integer;
    FirstVisibleIndex: Word;
  end;
  PEmbeddedControlListView = ^TEmbeddedControlListView;
  TMapLoaderButtonStorage = packed record
    Pad0: array[0..8] of Byte;
    Dispatch: PControlDispatchSlotsView;
    Rest: array[0..264] of Byte;
  end;
  TFormImageAnchor = packed record
    Pad: array[0..0] of Byte;
  end;
  PFormImageAnchor = ^TFormImageAnchor;
  PMapLoaderControlState = ^TMapLoaderControlState;
  TMapLoaderControlState = packed record
    Pad0: array[0..$17B] of Byte;
    Image: PFormImageAnchor;
    MapList: TEmbeddedControlListView;
    Buttons: array[0..3] of TMapLoaderButtonStorage;
    Sub5F9: TEmbeddedControlListView;
  end;
  PMainCompassControlView = ^TMainCompassControlView;
  TMainCompassControlView = packed record
    Pad0: array[0..$19B] of Byte;
    CompassImage: PFormImageAnchor;
    Pad1A0: array[0..619] of Byte;
    CompassToggle: TEmbeddedControlListView;
  end;

procedure DrawInfoBoxTextRow(RowIndex: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoBoxReleasedButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoBoxPressedButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
procedure PlaceInfoBoxButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoGroupHeader(Group: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoGroupFooter(Group: ShortInt; var Info: TInfoBoxState);
procedure DrawInfoGroup(Group: ShortInt; var Info: TInfoBoxState);
procedure LoadInfoBoxData(var Info: TInfoBoxState);
procedure InitializeInfoBoxEntryBitmaps(Window: Pointer);
procedure UpdateInfoBoxDescriptor(var State: TInfoBoxState);
procedure DrawVisibleInfoBoxSections(var Info: TInfoBoxState);
procedure RedrawInfoBox(var Info: TInfoBoxState);
procedure PositionAndShowInfoBox(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
procedure ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
procedure HideInfoBox(Info: Pointer);
procedure InitializeInfoBox(var Window);
procedure FreeInfoBoxResources(Window: TForm);
procedure DispatchInfoBoxAction(Action: ShortInt; var State: TInfoBoxState);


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

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, SCHIRM, ENDE, TIMEEVNT, GFX, GAMELOAD, DATMENU, MONITOR, WAVEFX, SCHLUSS,
  SEG15, UBERMENU, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, DATMENU, MONITOR, SCHLUSS, SEG15, UBERMENU, SOUND, MAP;
{$ENDIF}

const
  InfoBoxGroupLayoutBytes = 520;
  InfoBoxButtonBytes = 387;
  InfoBoxGroupButtonMaskBytes = 72;
  InfoBoxModeGroupMaskBytes = 120;
  InfoBoxCategoryNameBytes = 286;
  InfoBoxRowVisibilityBytes = 255;
  InfoBoxTextRowBytes = 306;
  InfoBoxDimensionBytes = 2;
  InfoBoxTextPairBytes = 8704;
  InfoBoxTextAlignmentBytes = 102;
  InfoBoxTerrainLabelBytes = 2560;
  InfoBoxBackgroundBitmapIndex = 8;
  InfoBoxCursorGap = 10;
  InfoBoxCursorClearance = 20;

{ ADDRESS: MAIN 0x0007014b }
procedure DrawInfoBoxTextRow(RowIndex: ShortInt; var Info: TInfoBoxState);
type
  TInfoBoxDisplayRule = packed record
    Pad0: array[0..5] of Byte;
    Capacity: Integer;
    Pad8: Word;
    Group: Integer;
    Tail: array[0..7] of Byte;
  end;
  TInfoBoxDisplayRules = array[0..255] of TInfoBoxDisplayRule;
  PInfoBoxDisplayRules = ^TInfoBoxDisplayRules;
  TInfoBoxStringRows = array[0..126] of string[255];
  PInfoBoxStringRows = ^TInfoBoxStringRows;
  TTileOwnerNameRows = array[0..8] of string[255];
  PTileOwnerNameRows = ^TTileOwnerNameRows;
  TInfoBoxPriceView = packed record
    Pad0: LongInt;
    Price: LongInt;
    Pad8: array[0..7] of Byte;
  end;
  TInfoBoxPriceTable = array[0..255] of TInfoBoxPriceView;
  PInfoBoxPriceTable = ^TInfoBoxPriceTable;
  TInfoBoxCategoryNameRows = array[0..10] of string[25];
  PInfoBoxCategoryNameRows = ^TInfoBoxCategoryNameRows;
  TInfoBoxMapPoint = packed record TileX, TileY: Integer; end;
  PInfoBoxMapPoint = ^TInfoBoxMapPoint;
const
  LeadingTextAlignmentColumn = 0;
  TrailingTextAlignmentColumn = 1;
  ValueTextAlignmentColumn = 2;
var
  Text: string;
begin
  Text := '';
  case RowIndex of
    0:
      case PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Group of
        0, 1, 2: Text := PInfoBoxStringRows(BuildingLongNamesPtr)^[Info.Kind] + '   ' + IntToStr(Info.Building^.Age) +
          '_*';
      else Text := PInfoBoxStringRows(BuildingLongNamesPtr)^[Info.Kind];
      end;
    1:
      if Info.Kind = 31 then
        Text := PInfoBoxStringRows(BuildingLongNamesPtr)^[Info.Special^.Kind]
      else
        case Info.TerrainGroup of
          2: if Info.Terrain = 0 then Text := Info.Labels^[0] else Text := Info.Labels^[1];
          1: Text := Info.Labels^[2];
          0: Text := Info.Labels^[3];
          4: Text := Info.Labels^[4];
          10..24: Text := Info.Labels^[5];
          25..39: Text := Info.Labels^[6];
          40..54: Text := Info.Labels^[7];
          55..58, 95..100: Text := Info.Labels^[8];
          59..94: Text := Info.Labels^[9];
        end;
    2: ;
    3: Text := PTileOwnerNameRows(@DATEN.TileOwnerNamesFirstBytes)^ [TileOwnerIdMap^[PInfoBoxMapPoint(
    @Info.PackedMapPoint)^.TileX,
      PInfoBoxMapPoint(@Info.PackedMapPoint)^.TileY]];
    4: Text := GFX.FormatScaledInteger(Info.Money);
    5: Text := GFX.FormatScaledInteger(PInfoBoxPriceTable(BuildingPricesPtr)^[Info.Kind].Price);
    6: Text := IntToStr(Info.Capacity) + '/' + IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity);
    7: Text := IntToStr(LongInt(Info.Capacity) * PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity div
      100) +
         '/' + IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity);
    8: Text := GFX.FormatScaledInteger(Info.Building^.L12 div 4);
    9:
      with Info.Building^ do
      begin
        Text := GFX.FormatScaledHundredths((L16 * 100 div 30) div
          PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity);
        Info.TextPairs^[9, 0] :=
          PInfoBoxCategoryNameRows(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))];
      end;
    10: Text := IntToStr(Info.Rate * 100 div 127);
    11: Text := PInfoBoxStringRows(PPointer7(@MAP.Pad734E[0])^)^[19] + ' ' +
          IntToStr(Info.Special^.TicksRemaining) + ' ' + PInfoBoxStringRows(PPointer7(@MAP.Pad734E[0])^)^[20];
    12: Text := IntToStr(Info.Terrain * 3);
    14: Text := IntToStr(Info.Region^.B4);
    15: Text := IntToStr(Info.Region^.LEE);
    16: Text := IntToStr(Info.Region^.LandTileCount);
  end;
  if Info.TextRows^[RowIndex].LeadingTextRight <> 0 then
    GFX.DrawBitmapText(Pointer(Info.Image), 9, Info.TextRows^[RowIndex].LeadingTextLeft, Info.StoredHeight,
      Info.TextRows^[RowIndex].LeadingTextRight - Info.TextRows^[RowIndex].LeadingTextLeft, 0,
        Info.TextAlignments^[RowIndex, LeadingTextAlignmentColumn], Info.TextPairs^[RowIndex, 0]);
  if Info.TextRows^[RowIndex].ValueTextRight <> 0 then
    GFX.DrawBitmapText(Pointer(Info.Image), 9, Info.TextRows^[RowIndex].ValueTextLeft, Info.StoredHeight,
      Info.TextRows^[RowIndex].ValueTextRight - Info.TextRows^[RowIndex].ValueTextLeft, 0,
        Info.TextAlignments^[RowIndex, ValueTextAlignmentColumn], Text);
  if Info.TextRows^[RowIndex].TrailingTextRight <> 0 then
    GFX.DrawBitmapText(Pointer(Info.Image), 9, Info.TextRows^[RowIndex].TrailingTextLeft, Info.StoredHeight,
      Info.TextRows^[RowIndex].TrailingTextRight - Info.TextRows^[RowIndex].TrailingTextLeft, 0,
        Info.TextAlignments^[RowIndex, TrailingTextAlignmentColumn], Info.TextPairs^[RowIndex, 1]);
  Info.StoredHeight := Info.StoredHeight + Info.TextRows^[RowIndex].HeightAdvance;
  Info.StoredWidth := GFX.MaxInt32(Info.StoredWidth, Info.TextRows^[RowIndex].MinimumWindowWidth);
end;

{ ADDRESS: MAIN 0x0007098d }
procedure DrawInfoBoxReleasedButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
var
  DestDC, SourceDC: HDC;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
    DestDC := Info.Image.Canvas.Handle;
    SourceDC := Info.Bitmaps[ReleasedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Pointer(Info.Image), 9, Left, Top + 2, Width, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070a44 }
procedure DrawInfoBoxPressedButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
var
  DestDC, SourceDC: HDC;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
    DestDC := Info.Image.Canvas.Handle;
    SourceDC := Info.Bitmaps[PressedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Pointer(Info.Image), 9, Left + 1, Top + 3, Width, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070afe }
procedure PlaceInfoBoxButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
    Top := Info.StoredHeight;
    Visible := 1;
    Pressed := 0;
  end;
  DrawInfoBoxReleasedButton(ButtonIndex, Info);
end;

{ ADDRESS: MAIN 0x00070b40 }
procedure DrawInfoGroupHeader(Group: ShortInt; var Info: TInfoBoxState);
type
  TInfoHeaderNames = array[0..0] of string[25];
  PInfoHeaderNames = ^TInfoHeaderNames;
begin
  if Group = 2 then
  begin
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
      with Info.Building^ do
      begin
        DrawBitmapText(Pointer(Info.Image), 9, HeaderLeft, Info.StoredHeight, HeaderWidth, 0, 0,
          PInfoHeaderNames(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]);
      end;
  end
  else
  begin
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
      DrawBitmapText(Pointer(Info.Image), 9, HeaderLeft, Info.StoredHeight, HeaderWidth, 0, 0, Text);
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
  with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
  case Group of
    1:
      DrawBitmapText(Pointer(Info.Image), 9, FooterLeft, Info.StoredHeight, FooterWidth, 0, 1,
        FormatScaledInteger(Info.Building^.L12 div 4) + ' ' + PInfoTextBlocks(PPointer7(@MAP.Pad734E[0])^)^[5]);
    2:
      with Info.Building^ do
        DrawBitmapText(Pointer(Info.Image), 9, FooterLeft, Info.StoredHeight, FooterWidth, 0, 1,
          FormatScaledHundredths((L16 * 100 div 30) div PInfoFooterRules(BuildingAttributesPtr)^[Kind].Divisor) + ' '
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
    if PInfoGroupEntryMasks(MAP.InfoBoxTables.GroupButtonMasks)^[Group, Entry] <> 0 then
      PlaceInfoBoxButton(Entry, Info);
  with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
  begin
    if HasHeader <> 0 then
      DrawInfoGroupHeader(Group, Info);
    if HasFooter <> 0 then
      DrawInfoGroupFooter(Group, Info);
    Info.StoredHeight := Info.StoredHeight + HeightAdvance;
    Info.StoredWidth := MaxInt32(Info.StoredWidth, MinimumWindowWidth);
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
const
  LayoutFieldWidth = 5;
  AlignmentKeywordWidth = 5;
  AlignmentFieldStride = 6;
  AlignLeft = 0;
  AlignCenter = 1;
  AlignRight = 2;
var
  I, Group, Column, Pair, AlignmentColumn, LabelIndex, LayoutIndex, EntryIndex, NameIndex: ShortInt;
  DataFile: TextFile;
  Line: string;
  Spare: Word;
  FlagValue: Integer;
begin
  AssignFile(DataFile, MAP.GameDataDirectory + 'Infobox.dat');
  Reset(DataFile);
  Readln(DataFile);
  for Group := 0 to 14 do
  begin
    for I := 0 to 16 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then PInfoBoxRowMasks(Info.RowVisibilityMasks)^[Group, I] := 0
      else PInfoBoxRowMasks(Info.RowVisibilityMasks)^[Group, I] := 1;
    end;
    Readln(DataFile);
  end;
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
    Readln(DataFile, Line);
  end
  else Halt;
  for I := 0 to 16 do
  begin
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
    for Column := 0 to 8 do
    begin
      PInfoBoxGeometryWords(Info.TextRows)^[I, Column] := StrToInt(Copy(Line, 1, LayoutFieldWidth));
      Delete(Line, 1, LayoutFieldWidth);
    end;
  end;
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
    Readln(DataFile, Line);
  end
  else Halt;
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
  Info.WidthRef^ := StrToInt(Copy(Line, 1, LayoutFieldWidth));
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
    Readln(DataFile, Line);
  end
  else Halt;
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
  Info.HeightRef^ := StrToInt(Copy(Line, 1, LayoutFieldWidth));
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
    Readln(DataFile, Line);
  end
  else Halt;
  for I := 0 to 16 do
  begin
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
    for AlignmentColumn := 0 to 2 do
    begin
      if Copy(Line, 1, AlignmentKeywordWidth) = 'cente' then Info.TextAlignments^[I, AlignmentColumn] := AlignCenter
      else if Copy(Line, 1, AlignmentKeywordWidth) = ' left' then Info.TextAlignments^[I, AlignmentColumn] := AlignLeft
      else Info.TextAlignments^[I, AlignmentColumn] := AlignRight;
      Delete(Line, 1, AlignmentFieldStride);
    end;
  end;
  Readln(DataFile);
  Readln(DataFile);
  Readln(DataFile);
  for LayoutIndex := 0 to 7 do
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[LayoutIndex] do
    begin
      Read(DataFile, MinimumWindowWidth);
      Read(DataFile, HeightAdvance);
      Read(DataFile, FlagValue);
      if FlagValue = 0 then HasHeader := 0 else HasHeader := 1;
      Read(DataFile, HeaderLeft);
      Read(DataFile, HeaderWidth);
      Read(DataFile, FlagValue);
      if FlagValue = 0 then HasFooter := 0 else HasFooter := 1;
      Read(DataFile, FooterLeft);
      Read(DataFile, FooterWidth);
      Readln(DataFile);
    end;
  Readln(DataFile);
  Readln(DataFile);
  Readln(DataFile);
  for EntryIndex := 0 to 8 do
    with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[EntryIndex] do
    begin
      Read(DataFile, Left);
      Read(DataFile, Width);
      Read(DataFile, Height);
      Readln(DataFile);
    end;
  Readln(DataFile);
  Readln(DataFile);
  for LayoutIndex := 0 to 7 do
  begin
    for EntryIndex := 0 to 8 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then PInfoBoxLayoutFlags(MAP.InfoBoxTables.GroupButtonMasks)^[LayoutIndex, EntryIndex] := 0
      else PInfoBoxLayoutFlags(MAP.InfoBoxTables.GroupButtonMasks)^[LayoutIndex, EntryIndex] := 1;
    end;
    Readln(DataFile);
  end;
  Readln(DataFile);
  Readln(DataFile);
  for Group := 0 to 14 do
  begin
    for LayoutIndex := 0 to 7 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then PInfoBoxEntryFlags(MAP.InfoBoxTables.ModeGroupMasks)^[Group, LayoutIndex] := 0
      else PInfoBoxEntryFlags(MAP.InfoBoxTables.ModeGroupMasks)^[Group, LayoutIndex] := 1;
    end;
    Readln(DataFile);
  end;
  CloseFile(DataFile);
  AssignFile(DataFile, PInfoBoxDataDirectory(@MAP.AuktionTxt)^ + 'Infobox.txt');
  Reset(DataFile);
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
  for I := 0 to 16 do
    for Pair := 0 to 1 do
    begin
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
      Info.TextPairs^[I, Pair] := Line;
    end;
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
  for LabelIndex := 0 to 9 do
  begin
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
    Info.Labels^[LabelIndex] := Line;
  end;
  Readln(DataFile);
  Readln(DataFile);
  Readln(DataFile);
  for LayoutIndex := 0 to 7 do
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[LayoutIndex] do
    begin
      Read(DataFile, Text);
      Readln(DataFile);
    end;
  Readln(DataFile);
  Readln(DataFile);
  Readln(DataFile);
  for EntryIndex := 0 to 8 do
    with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[EntryIndex] do
    begin
      Read(DataFile, Text);
      Readln(DataFile);
    end;
  Readln(DataFile);
  Readln(DataFile);
  for NameIndex := 0 to 9 do
    Readln(DataFile, PInfoBoxCategoryNames(MAP.InfoBoxTables.CategoryNames)^[NameIndex]);
  CloseFile(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x000717f3 }
procedure InitializeInfoBoxEntryBitmaps(Window: Pointer);
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[0] do
  begin
    ReleasedBitmapIndex := 0;
    PressedBitmapIndex := 1;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[1] do
  begin
    ReleasedBitmapIndex := 2;
    PressedBitmapIndex := 3;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[2] do
  begin
    ReleasedBitmapIndex := 4;
    PressedBitmapIndex := 5;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[3] do
  begin
    ReleasedBitmapIndex := 0;
    PressedBitmapIndex := 1;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[4] do
  begin
    ReleasedBitmapIndex := 0;
    PressedBitmapIndex := 1;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[5] do
  begin
    ReleasedBitmapIndex := 6;
    PressedBitmapIndex := 7;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[6] do
  begin
    ReleasedBitmapIndex := 6;
    PressedBitmapIndex := 7;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[7] do
  begin
    ReleasedBitmapIndex := 6;
    PressedBitmapIndex := 7;
  end;
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[8] do
  begin
    ReleasedBitmapIndex := 6;
    PressedBitmapIndex := 7;
  end;
end;

{ ADDRESS: MAIN 0x00071899 }
procedure UpdateInfoBoxDescriptor(var State: TInfoBoxState);
type
  TInfoBoxDescriptor = packed record
    Pad0: array[0..$17F] of Byte;
    PreferRegionSelection: Byte;
    Pad181: array[0..31] of Byte;
    StructureKind, MaxTerrainCornerHeight, BaseTerrainKind: Byte;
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
      View.StructureKind := StructureTileKindMap^[View.X, View.Y];
      View.BaseTerrainKind := TerrainBaseKindMap^[View.X, View.Y];
      View.MaxTerrainCornerHeight := GetMaxCellHeight(View.X, View.Y);
      if View.StructureKind in TerrainDisplayStructureKinds then
      begin
        if ((View.BaseTerrainKind >= 10) and (View.BaseTerrainKind <= 58)) or
          ((View.BaseTerrainKind >= 95) and (View.BaseTerrainKind <= 100)) then
          View.Mode := 11
        else
          View.Mode := 12;
      end
      else
      begin
        { shortcut: unchecked rule/mode views retain native indexing until extents are recovered. }
        View.Mode := SCHIRM.InfoBoxModeLookup.ByBuildingClass[
          PInfoBoxKindRules(BuildingAttributesPtr)^[View.StructureKind].ClassId];
        if View.StructureKind <> $1F then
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
    View.BaseTerrainKind := 2;
    View.MaxTerrainCornerHeight := 0;
  end;
end;

{ ADDRESS: MAIN 0x00071a75 }
procedure DrawVisibleInfoBoxSections(var Info: TInfoBoxState);
type
  { shortcut: mask row counts are unresolved, size these views when their initializer is recovered. }
  TModeTextRowMasks = array[0..0, 0..16] of Byte;
  PModeTextRowMasks = ^TModeTextRowMasks;
  TModeGroupMasks = array[0..0, 0..7] of Byte;
  PModeGroupMasks = ^TModeGroupMasks;
  TInfoBoxVisibilityView = packed record
    Pad0: array[0..$180] of Byte;
    TextRowMasks: PModeTextRowMasks;
    Pad185: array[0..30] of Byte;
    DisplayMode: ShortInt;
    Pad1A5: array[0..60] of Byte;
    X, Y: Integer;
  end;
var
  RowIndex, GroupIndex, ButtonIndex: ShortInt;
  View: TInfoBoxVisibilityView absolute Info;
begin
  for ButtonIndex := 0 to 8 do
    PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible := 0;
  for RowIndex := 0 to 16 do
    if View.TextRowMasks^[View.DisplayMode, RowIndex] <> 0 then
      DrawInfoBoxTextRow(RowIndex, Info);
  if MAP.Pad645A[$5E] <> 0 then
  begin
    if IsValidPackedMapPoint(MAP.PLong22(@View.X)^) then
    begin
      if (TileOwnerIdMap^[View.X, View.Y] <= 1) and (TerrainBaseKindMap^[View.X, View.Y] <> 2) then
      begin
        for GroupIndex := 0 to 7 do
          if PModeGroupMasks(MAP.InfoBoxTables.ModeGroupMasks)^[View.DisplayMode, GroupIndex] <> 0 then
            DrawInfoGroup(GroupIndex, Info);
      end
      else
        DrawInfoGroup(7, Info);
    end
    else
      DrawInfoGroup(7, Info);
  end;
end;

{ ADDRESS: MAIN 0x00071b92 }
procedure RedrawInfoBox(var Info: TInfoBoxState);
var
  DestDC, SourceDC: HDC;
begin
  SourceDC := Info.Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
  DestDC := Info.Image.Canvas.Handle;
  WinProcs.BitBlt(DestDC, 0, 0, Info.WidthRef^, Info.HeightRef^, SourceDC, 0, 0, SRCCOPY);
  UpdateInfoBoxDescriptor(Info);
  Info.StoredWidth := 0;
  Info.StoredHeight := 3;
  DrawVisibleInfoBoxSections(Info);
  Info.StoredHeight := Info.StoredHeight + 2;
  DestDC := Info.Image.Canvas.Handle;
  SourceDC := Info.Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
  WinProcs.BitBlt(DestDC, Info.StoredWidth - 3, 0, 4, Info.StoredHeight, SourceDC, $11B, 0, SRCCOPY);
  WinProcs.BitBlt(DestDC, 0, Info.StoredHeight - 3, Info.StoredWidth - 1, 4, SourceDC, 0, $CB, SRCCOPY);
  Info.Image.Refresh;
end;

{ ADDRESS: MAIN 0x00071ccf }
procedure PositionAndShowInfoBox(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
begin
  Info.InfoBoxActive := 1;
  Info.PackedMapPoint := MapPoint;
  TForm(@Info).Height := 0;
  Info.Image.Top := 0;
  Info.Image.Left := 0;
  Info.Image.Width := Info.WidthRef^;
  Info.Image.Height := Info.HeightRef^;
  RedrawInfoBox(Info);
  TForm(@Info).Width := Info.StoredWidth;
  Info.Image.Width := Info.StoredWidth;
  Info.Image.Height := Info.StoredHeight;
  if Info.UseStoredScreenPosition <> 0 then
  begin
    TForm(@Info).Left := AnchorX;
    TForm(@Info).Top := AnchorY;
  end
  else
  begin
    if AnchorX + InfoBoxCursorClearance + Info.StoredWidth < TForm(MainScreenFormPtr).ClientWidth then
      TForm(@Info).Left := AnchorX + InfoBoxCursorGap + TForm(MainScreenFormPtr).Left
    else
      TForm(@Info).Left := AnchorX - InfoBoxCursorGap - Info.StoredWidth + TForm(MainScreenFormPtr).Left;
    if AnchorY + InfoBoxCursorClearance + Info.StoredHeight < TForm(MainScreenFormPtr).ClientHeight then
      TForm(@Info).Top := AnchorY + InfoBoxCursorGap + TForm(MainScreenFormPtr).Top
    else
      TForm(@Info).Top := AnchorY - InfoBoxCursorGap - Info.StoredHeight + TForm(MainScreenFormPtr).Top;
  end;
  TForm(@Info).BringToFront;
  TForm(@Info).Height := Info.StoredHeight;
end;

{ ADDRESS: MAIN 0x00071e83 }
procedure TInfoBoxState.SetFlag;
begin
  UseStoredScreenPosition := 1;
  PositionAndShowInfoBox(StoredLeft, StoredTop, PackedMapPoint, Self);
end;

{ ADDRESS: MAIN 0x00071eac }
procedure ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
begin
  Info.UseStoredScreenPosition := 0;
  if MAP.Pad645A[$5E] <> 0 then
    SaveAndDisableOtherWindows(7);
  PositionAndShowInfoBox(AnchorX, AnchorY, MapPoint, Info);
end;

{ ADDRESS: MAIN 0x00071ee0 }
procedure HideInfoBox(Info: Pointer);
type
  PInfoBoxState = ^TInfoBoxState;
begin
  TForm(Info).Height := 0;
  PInfoBoxState(Info)^.InfoBoxActive := 0;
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
  Info.Bitmaps[InfoBoxBackgroundBitmapIndex] := Graphics.TBitmap.Create;
  Info.Bitmaps[0] := Graphics.TBitmap.Create;
  Info.Bitmaps[1] := Graphics.TBitmap.Create;
  Info.Bitmaps[2] := Graphics.TBitmap.Create;
  Info.Bitmaps[3] := Graphics.TBitmap.Create;
  Info.Bitmaps[4] := Graphics.TBitmap.Create;
  Info.Bitmaps[5] := Graphics.TBitmap.Create;
  Info.Bitmaps[6] := Graphics.TBitmap.Create;
  Info.Bitmaps[7] := Graphics.TBitmap.Create;
  Info.Bitmaps[InfoBoxBackgroundBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'Infobox.bmp');
  Info.Bitmaps[0].LoadFromFile(MAP.BitmapDirectory + 'IBButton.bmp');
  Info.Bitmaps[1].LoadFromFile(MAP.BitmapDirectory + 'IBButpre.bmp');
  Info.Bitmaps[2].LoadFromFile(MAP.BitmapDirectory + 'IBBlnk.bmp');
  Info.Bitmaps[3].LoadFromFile(MAP.BitmapDirectory + 'IBBlnkpr.bmp');
  Info.Bitmaps[4].LoadFromFile(MAP.BitmapDirectory + 'IBBrts.bmp');
  Info.Bitmaps[5].LoadFromFile(MAP.BitmapDirectory + 'IBBrtspr.bmp');
  Info.Bitmaps[6].LoadFromFile(MAP.BitmapDirectory + 'IBButton.bmp');
  Info.Bitmaps[7].LoadFromFile(MAP.BitmapDirectory + 'IBButpre.bmp');
  GetMem(MAP.InfoBoxTables.GroupLayouts, InfoBoxGroupLayoutBytes);
  GetMem(MAP.InfoBoxTables.Buttons, InfoBoxButtonBytes);
  GetMem(MAP.InfoBoxTables.GroupButtonMasks, InfoBoxGroupButtonMaskBytes);
  GetMem(MAP.InfoBoxTables.ModeGroupMasks, InfoBoxModeGroupMaskBytes);
  GetMem(Info.RowVisibilityMasks, InfoBoxRowVisibilityBytes);
  GetMem(Info.TextRows, InfoBoxTextRowBytes);
  GetMem(Info.WidthRef, InfoBoxDimensionBytes);
  GetMem(Info.HeightRef, InfoBoxDimensionBytes);
  GetMem(Info.TextPairs, InfoBoxTextPairBytes);
  GetMem(Info.TextAlignments, InfoBoxTextAlignmentBytes);
  GetMem(Info.Labels, InfoBoxTerrainLabelBytes);
  GetMem(MAP.InfoBoxTables.CategoryNames, InfoBoxCategoryNameBytes);
  LoadInfoBoxData(Info);
  InitializeInfoBoxEntryBitmaps(@Window);
  TForm(@Window).Height := 0;
  Info.InfoBoxActive := 0;
  TForm(@Window).Show;
end;


{ ADDRESS: MAIN 0x00072302 }
procedure FreeInfoBoxResources(Window: TForm);
type
  PInfoBoxResourceView = ^TInfoBoxResourceView;
  TInfoBoxResourceView = packed record
    Pad0: array[0..$180] of Byte;
    Buffers: array[0..6] of Pointer;
    Pad19D: array[0..32] of Byte;
    Bitmaps: array[0..8] of Graphics.TBitmap;
  end;
var
  View: PInfoBoxResourceView absolute Window;
begin
  Window.Hide;
  FreeMem(View^.Buffers[0], InfoBoxRowVisibilityBytes);
  FreeMem(View^.Buffers[1], InfoBoxTextRowBytes);
  FreeMem(View^.Buffers[2], InfoBoxDimensionBytes);
  FreeMem(View^.Buffers[3], InfoBoxDimensionBytes);
  FreeMem(View^.Buffers[4], InfoBoxTextPairBytes);
  FreeMem(View^.Buffers[5], InfoBoxTextAlignmentBytes);
  FreeMem(View^.Buffers[6], InfoBoxTerrainLabelBytes);
  FreeMem(MAP.InfoBoxTables.GroupLayouts, InfoBoxGroupLayoutBytes);
  FreeMem(MAP.InfoBoxTables.Buttons, InfoBoxButtonBytes);
  FreeMem(MAP.InfoBoxTables.GroupButtonMasks, InfoBoxGroupButtonMaskBytes);
  FreeMem(MAP.InfoBoxTables.ModeGroupMasks, InfoBoxModeGroupMaskBytes);
  FreeMem(MAP.InfoBoxTables.CategoryNames, InfoBoxCategoryNameBytes);
  View^.Bitmaps[InfoBoxBackgroundBitmapIndex].Free;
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
function PointInInfoBoxButton(X, Y: Integer; ButtonIndex: ShortInt): Boolean;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
    if (Left <= X) and (Top <= Y) and (Left + Width >= X) and (Top + Height >= Y) then
      PointInInfoBoxButton := True
    else
      PointInInfoBoxButton := False;
end;
{$F+}

{ ADDRESS: MAIN 0x000724d6 }
procedure DispatchInfoBoxAction(Action: ShortInt; var State: TInfoBoxState);
type
  PInfoBoxActionNode = ^TInfoBoxActionNode;
  TInfoBoxActionNode = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    X, Y: Word;
    Pad7: array[0..$A] of Byte;
    ValueA, ValueB: LongInt;
  end;
  TInfoBoxNodePointerView = packed record
    case Byte of
      0: (Ptr: PInfoBoxActionNode);
      1: (Lo, Hi: Word);
  end;
  TInfoBoxActionView = packed record
    Pad0: array[0..$1A0] of Byte;
    Kind: Byte;
    Pad1A2: array[0..$F] of Byte;
    Placement, ClassifiedNode: TInfoBoxNodePointerView;
  end;
  TInfoBoxActionRule = packed record
    Pad0: array[0..9] of Byte;
    Category: Word;
    PadC: array[0..7] of Byte;
  end;
  TInfoBoxActionRules = array[0..255] of TInfoBoxActionRule;
  PInfoBoxActionRules = ^TInfoBoxActionRules;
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
        DATEN.PurchaseItem(View.ClassifiedNode.Ptr, 1);
        RedrawInfoBox(State);
      end;
    1:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[View.ClassifiedNode.Ptr^.Kind].Category]
          = 0 then
          with View.ClassifiedNode.Ptr^ do ValueA := DATEN.StepFeeDown(ValueA)
        else
          with View.ClassifiedNode.Ptr^ do ValueB := DATEN.StepPriceDown(ValueB);
        RedrawInfoBox(State);
      end;
    2:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[View.ClassifiedNode.Ptr^.Kind].Category]
          = 0 then
          with View.ClassifiedNode.Ptr^ do ValueA := DATEN.StepFeeUp(ValueA)
        else
          with View.ClassifiedNode.Ptr^ do
          begin
            ValueB := DATEN.StepPriceUp(ValueB, Kind);
          end;
        RedrawInfoBox(State);
      end;
    4:
      begin
        with View.ClassifiedNode.Ptr^ do
          if PPGate7(@MAP.TimedEventTableStorage)^^.Pending = 0 then
          begin
            if GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].BasePrice <= 10 then

{$IFDEF ENGLISH}
TIMEEVNT.ArmTimedEvent
{$ELSE}
DATEN.ArmTimedEvent
{$ENDIF}
(9, 1, 0, GFX.PBuildingPriceTable(BuildingPricesPtr)
                ^[View.Kind].InitialRecordedPrice * 2, 0, Y, X)
            else

{$IFDEF ENGLISH}
TIMEEVNT.ArmTimedEvent
{$ELSE}
DATEN.ArmTimedEvent
{$ENDIF}
(9, 1, 0, GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].BasePrice div 4, 0, Y, X);
            RedrawInfoBox(State);
          end;
      end;
    3:
      begin
        DATEN.PayForConstructionSpeedup(View.Placement.Ptr, 1);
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

{ ADDRESS: MAIN 0x00072742 }
procedure TInfobox2.InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PInfoBoxState = ^TInfoBoxState;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[I].Visible <> 0) and PointInInfoBoxButton(X, Y, I) then
    begin
      DrawInfoBoxPressedButton(I, PInfoBoxState(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(8);
      PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[I].Pressed := 1;
    end;

end;

{ ADDRESS: MAIN 0x000727b4 }
procedure TInfobox2.InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PInfoBoxState = ^TInfoBoxState;
var
  I: ShortInt;
begin
  for I := 0 to 8 do
    if (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[I].Visible <> 0) and
      (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[I].Pressed <> 0) then
    begin
      DrawInfoBoxReleasedButton(I, PInfoBoxState(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(10);
      if PointInInfoBoxButton(X, Y, I) then
        DispatchInfoBoxAction(I, PInfoBoxState(Self)^);
      PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[I].Pressed := 0;
    end;

end;

{ ADDRESS: MAIN 0x0007284b }
procedure TInfobox2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  PInfoBoxState = ^TInfoBoxState;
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
      $0D, $1B: HideInfoBox(@PInfoBoxState(Self)^);
    end;
  end
  else if RawShift = 2 then
  begin
    if Key = $73 then
    begin
      Key := $FF;
      HideInfoBox(@PInfoBoxState(Self)^);
    end;
  end;

end;
end.
