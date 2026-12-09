unit Infoboxu;
{ Pascal reconstruction of German code segment 7 (16296 bytes).
  Role: form TInfobox2 (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  TCompassDragState = packed record
    Active: Byte;
    OriginX, OriginY, CurrentX, CurrentY: Integer;
    SavedHeight: Integer;
    Latched: Byte;
  end;
  TCompassModeButtonState = packed record
    Pad: array[0..270] of Byte;
    Selected: Byte;
    Tail: array[0..7] of Byte;
  end;
  TCompassStateView = packed record
    Pad: array[0..379] of Byte;
    Image: TImage;
    Pad180: array[0..35] of Byte;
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
  TInfoBoxButtonTable = array[0..8] of TInfoBoxButton;
  PInfoBoxButtonTable = ^TInfoBoxButtonTable;
  TInfoGroupLayout = packed record
    MinimumWindowWidth, HeightAdvance: Integer;
    HasHeader: Byte;
    Text: string[50];
    HeaderLeft, HeaderWidth: Integer;
    HasFooter: Byte;
    FooterLeft, FooterWidth: Integer;
  end;
  TInfoGroupLayouts = array[0..7] of TInfoGroupLayout;
  PInfoGroupLayouts = ^TInfoGroupLayouts;
  PPointerSlot = ^Pointer;
  PIntegerValue = ^Integer;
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
  TInfoBoxCategoryTable = array[0..10] of string[25];
  TInfoBoxRowMaskTable = array[0..14, 0..16] of Byte;
  TInfoBoxGroupButtonMaskTable = array[0..7, 0..8] of Byte;
  TInfoBoxModeGroupMaskTable = array[0..14, 0..7] of Byte;
  TInfoBoxBuildingView = packed record
    Kind, Age, UnresolvedByte2: Byte;
    TileX, TileY: Word;
    UnresolvedBeforeFee: array[0..10] of Byte;
    Fee, Price: LongInt;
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
    CompositePercent: Byte;
    Pad5: array[0..232] of Byte;
    Board1Total: LongInt;
    PadF2: array[0..607] of Byte;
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
    WidthRef, HeightRef: PIntegerValue;
    TextPairs: PInfoBoxRowTextPairs;
    TextAlignments: PInfoBoxTextAlignments;
    Labels: PInfoBoxTerrainLabels;
    StoredHeight, StoredWidth: Integer;
    Kind, MaxTerrainCornerHeight, BaseTerrainKind, DisplayMode, UnreadDisplayByte, Condition: Byte;
    Money: LongInt;
    Pad1AB: array[0..3] of Byte;
    Capacity: Integer;
    UnreadBeforePlacement: Byte;
    Special: PInfoBoxPlacementView;
    Building: PInfoBoxBuildingView;
    Region: PInfoBoxRegionView;
    Bitmaps: array[0..8] of Graphics.TBitmap;
    PackedMapPoint: LongInt;
    InfoBoxActive: Byte;
    procedure ShowAtStoredPosition;
  end;
  PByteValue = ^Byte;

  TControlDispatchSlotsView = packed record
    UnreadDispatchBytes: array[0..35] of Byte;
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
    Pad0: array[0..379] of Byte;
    Image: PFormImageAnchor;
    MapList: TEmbeddedControlListView;
    Buttons: array[0..3] of TMapLoaderButtonStorage;
    Sub5F9: TEmbeddedControlListView;
  end;
  PMainCompassControlView = ^TMainCompassControlView;
  TMainCompassControlView = packed record
    Pad0: array[0..411] of Byte;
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
    InfoUseStoredScreenPosition: Byte;
    InfoRowVisibilityMasks: Pointer;
    InfoTextRows: PInfoBoxTextRowLayouts;
    InfoWidthRef, InfoHeightRef: PIntegerValue;
    InfoTextPairs: PInfoBoxRowTextPairs;
    InfoTextAlignments: PInfoBoxTextAlignments;
    InfoLabels: PInfoBoxTerrainLabels;
    InfoStoredHeight, InfoStoredWidth: Integer;
    InfoKind, InfoMaxTerrainCornerHeight, InfoBaseTerrainKind, InfoDisplayMode, InfoUnreadDisplayByte, InfoCondition: Byte;
    InfoMoney: LongInt;
    InfoUnreadAfterMoney: array[0..3] of Byte;
    InfoCapacity: Integer;
    InfoUnreadBeforePlacement: Byte;
    InfoSpecial: PInfoBoxPlacementView;
    InfoBuilding: PInfoBoxBuildingView;
    InfoRegion: PInfoBoxRegionView;
    InfoBitmaps: array[0..8] of Graphics.TBitmap;
    InfoPackedMapPoint: LongInt;
    InfoBoxActive: Byte;
  published
    procedure InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, SCHIRM, ENDE, TIMEEVNT, GFX, GAMELOAD, DATMENU, MONITOR, WAVEFX, SCHLUSS,
  WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, DATMENU, MONITOR, SCHLUSS, WORLDOBJ, UBERMENU, SOUND,
  MAP;
{$ENDIF}

const
  InfoBoxGroupLayoutBytes = SizeOf(TInfoGroupLayouts);
  InfoBoxButtonBytes = SizeOf(TInfoBoxButtonTable);
  InfoBoxGroupButtonMaskBytes = SizeOf(TInfoBoxGroupButtonMaskTable);
  InfoBoxModeGroupMaskBytes = SizeOf(TInfoBoxModeGroupMaskTable);
  InfoBoxCategoryNameBytes = SizeOf(TInfoBoxCategoryTable);
  InfoBoxRowVisibilityBytes = SizeOf(TInfoBoxRowMaskTable);
  InfoBoxTextRowBytes = SizeOf(TInfoBoxTextRowLayouts);
  InfoBoxDimensionBytes = SizeOf(Integer);
  InfoBoxTextPairBytes = SizeOf(TInfoBoxRowTextPairs);
  InfoBoxTextAlignmentBytes = SizeOf(TInfoBoxTextAlignments);
  InfoBoxTerrainLabelBytes = SizeOf(TInfoBoxTerrainLabels);
  InfoBoxBackgroundBitmapIndex = 8;
  InfoBoxCursorGap = 10;
  InfoBoxCursorClearance = 20;

{ ADDRESS: MAIN 0x0007014b }
procedure DrawInfoBoxTextRow(RowIndex: ShortInt; var Info: TInfoBoxState);
type
  TInfoBoxDisplayRules = GFX.TByteIndexedPlacementRules;
  PInfoBoxDisplayRules = ^TInfoBoxDisplayRules;
  TInfoBoxPriceTable = GFX.TByteIndexedBuildingPrices;
  PInfoBoxPriceTable = ^TInfoBoxPriceTable;
  TInfoBoxCategoryNameRows = TInfoBoxCategoryTable;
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
      case Integer(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].ClassID) of
        0, 1, 2: Text := BuildingLongNamesPtr^[Info.Kind] + '   ' + IntToStr(Info.Building^.Age) +
          '_*';
      else Text := BuildingLongNamesPtr^[Info.Kind];
      end;
    1:
      if Info.Kind = ConstructionSiteTileKind then
        Text := BuildingLongNamesPtr^[Info.Special^.Kind]
      else
        case Info.BaseTerrainKind of
          WaterTerrainKind:
            if Info.MaxTerrainCornerHeight = 0 then
              Text := Info.Labels^[0]
            else
              Text := Info.Labels^[1];
          GrassTerrainKind: Text := Info.Labels^[2];
          SandTerrainKind: Text := Info.Labels^[3];
          GrassSandTerrainKind: Text := Info.Labels^[4];
          FirstRoadTerrainKind..FirstGrassRoadTerrainKind - 1: Text := Info.Labels^[5];
          FirstGrassRoadTerrainKind..LastGrassRoadTerrainKind: Text := Info.Labels^[6];
          LastGrassRoadTerrainKind + 1..FirstRiverBridgeTerrainKind - 1: Text := Info.Labels^[7];
          FirstRiverBridgeTerrainKind..LastRiverBridgeTerrainKind, FirstBridgeSpanTerrainKind..LastBridgeSpanTerrainKind:
            Text := Info.Labels^[8];
          LastRiverBridgeTerrainKind + 1..LastRiverTerrainKind: Text := Info.Labels^[9];
        end;
    2: ;
    3: Text :=
      DATEN.TileOwnerDisplayNames[TileOwnerIdMap^[PInfoBoxMapPoint(@Info.PackedMapPoint)^.TileX,
      PInfoBoxMapPoint(@Info.PackedMapPoint)^.TileY]];
    4: Text := GFX.FormatScaledInteger(Info.Money);
    5: Text := GFX.FormatScaledInteger(PInfoBoxPriceTable(BuildingPricesPtr)^[Info.Kind].MaintenanceCost);
    6: Text := IntToStr(Info.Capacity) + '/' + IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity);
    7: Text := IntToStr(LongInt(Info.Capacity) * PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity div
      100) +
         '/' + IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity);
    8: Text := GFX.FormatScaledInteger(Info.Building^.Fee div 4);
    9:
      with Info.Building^ do
      begin
        Text := GFX.FormatScaledHundredths((Price * 100 div 30) div
          PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity);
        Info.TextPairs^[9, 0] :=
          PInfoBoxCategoryNameRows(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))];
      end;
    10: Text := IntToStr(Info.Condition * 100 div 127);
    11: Text := DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[19] + ' ' +
          IntToStr(Info.Special^.TicksRemaining) + ' ' +
          DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[20];
    12: Text := IntToStr(Info.MaxTerrainCornerHeight * 3);
    14: Text := IntToStr(Info.Region^.CompositePercent);
    15: Text := IntToStr(Info.Region^.Board1Total);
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
  TInfoHeaderNames = TInfoBoxCategoryTable;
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
  TInfoFooterRules = GFX.TByteIndexedPlacementRules;
  PInfoFooterRules = ^TInfoFooterRules;
begin
  with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
    case Group of
      1:
        DrawBitmapText(Pointer(Info.Image), 9, FooterLeft, Info.StoredHeight, FooterWidth, 0, 1,
          FormatScaledInteger(Info.Building^.Fee div 4) + ' ' +
          DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5]);
      2:
        with Info.Building^ do
          DrawBitmapText(Pointer(Info.Image), 9, FooterLeft, Info.StoredHeight, FooterWidth, 0, 1,
            FormatScaledHundredths((Price * 100 div 30) div PInfoFooterRules(BuildingAttributesPtr)^[Kind].Capacity) + ' '
            + DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5]);
    end;
end;

type
  TInfoBoxLayoutFlags = TInfoBoxGroupButtonMaskTable;
  PInfoBoxLayoutFlags = ^TInfoBoxLayoutFlags;
  TInfoBoxEntryFlags = TInfoBoxModeGroupMaskTable;
  PInfoBoxEntryFlags = ^TInfoBoxEntryFlags;
  PInfoBoxState = ^TInfoBoxState;

{ ADDRESS: MAIN 0x00070d3a }
procedure DrawInfoGroup(Group: ShortInt; var Info: TInfoBoxState);
var
  Entry: ShortInt;
begin
  for Entry := 0 to 8 do
    if PInfoBoxLayoutFlags(MAP.InfoBoxTables.GroupButtonMasks)^[Group, Entry] <> 0 then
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
  TInfoBoxRowMasks = TInfoBoxRowMaskTable;
  PInfoBoxRowMasks = ^TInfoBoxRowMasks;
  TInfoBoxGeometryWords = array[0..16, 0..8] of Integer;
  PInfoBoxGeometryWords = ^TInfoBoxGeometryWords;
  TInfoBoxCategoryNames = TInfoBoxCategoryTable;
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
const
  LayoutFieldWidth = 5;
  AlignmentKeywordWidth = 5;
  AlignmentFieldStride = 6;
  AlignLeft = 0;
  AlignCenter = 1;
  AlignRight = 2;
var
  RowIndex, Group, Column, Pair, AlignmentColumn, LabelIndex, LayoutIndex, EntryIndex, NameIndex: ShortInt;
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
    for RowIndex := 0 to 16 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then PInfoBoxRowMasks(Info.RowVisibilityMasks)^[Group, RowIndex] := 0
      else PInfoBoxRowMasks(Info.RowVisibilityMasks)^[Group, RowIndex] := 1;
    end;
    Readln(DataFile);
  end;
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
    Readln(DataFile, Line);
  end
  else Halt;
  for RowIndex := 0 to 16 do
  begin
    if not Eof(DataFile) then
    begin
      Readln(DataFile, Line);
    end
    else Halt;
    for Column := 0 to 8 do
    begin
      PInfoBoxGeometryWords(Info.TextRows)^[RowIndex, Column] := StrToInt(Copy(Line, 1, LayoutFieldWidth));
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
  for RowIndex := 0 to 16 do
  begin
    if not Eof(DataFile) then
    begin
      Readln(DataFile, Line);
    end
    else Halt;
    for AlignmentColumn := 0 to 2 do
    begin
      if Copy(Line, 1, AlignmentKeywordWidth) = 'cente' then Info.TextAlignments^[RowIndex, AlignmentColumn] := AlignCenter
      else if Copy(Line, 1, AlignmentKeywordWidth) = ' left' then Info.TextAlignments^[RowIndex, AlignmentColumn] := AlignLeft
      else Info.TextAlignments^[RowIndex, AlignmentColumn] := AlignRight;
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
      if FlagValue = 0 then
        HasHeader := 0
      else
        HasHeader := 1;
      Read(DataFile, HeaderLeft);
      Read(DataFile, HeaderWidth);
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        HasFooter := 0
      else
        HasFooter := 1;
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
  AssignFile(DataFile, PInfoBoxDataDirectory(@MAP.TextFilesDirectory)^ + 'Infobox.txt');
  Reset(DataFile);
  if not Eof(DataFile) then
  begin
    Readln(DataFile, Line);
  end
  else Halt;
  for RowIndex := 0 to 16 do
    for Pair := 0 to 1 do
    begin
      if not Eof(DataFile) then
      begin
        Readln(DataFile, Line);
      end
      else Halt;
      Info.TextPairs^[RowIndex, Pair] := Line;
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
    Pad0: array[0..383] of Byte;
    PreferRegionSelection: Byte;
    Pad181: array[0..31] of Byte;
    StructureKind, MaxTerrainCornerHeight, BaseTerrainKind: Byte;
    Mode: ShortInt;
    DistanceLookupValue, Condition: Byte;
    TotalValue, UnitValue: LongInt;
    CountOrPercent: Integer;
    ValueRatioScore: Byte;
    Placement, ClassNode, Region: Pointer;
    Pad1BE: array[0..35] of Byte;
    TileX, TileY: Integer;
  end;
var
  View: TInfoBoxDescriptor absolute State;
begin
  if IsValidPackedMapPoint(MAP.PLongIntValue(@View.TileX)^) then
  begin
    if (View.PreferRegionSelection <> 0) and (GetRegionIdAtCell(View.TileX, View.TileY) <> 0) then
    begin
      View.Region := FindRegionById(GetRegionIdAtCell(View.TileX, View.TileY));
      View.Mode := 14;
    end
    else
    begin
      View.StructureKind := StructureTileKindMap^[View.TileX, View.TileY];
      View.BaseTerrainKind := TerrainBaseKindMap^[View.TileX, View.TileY];
      View.MaxTerrainCornerHeight := GetMaxCellHeight(View.TileX, View.TileY);
      if View.StructureKind in TerrainDisplayStructureKinds then
      begin
        if ((View.BaseTerrainKind >= FirstRoadTerrainKind) and (View.BaseTerrainKind <= LastRiverBridgeTerrainKind)) or
          ((View.BaseTerrainKind >= FirstBridgeSpanTerrainKind) and
           (View.BaseTerrainKind <= LastBridgeSpanTerrainKind)) then
          View.Mode := 11
        else
          View.Mode := 12;
      end
      else
      begin
        { shortcut: unchecked rule/mode views retain native indexing until extents are recovered. }
        View.Mode := SCHIRM.InfoBoxModeLookup.ByBuildingClass[
          GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[View.StructureKind].ClassId];
        if View.StructureKind <> ConstructionSiteTileKind then
        begin
          QueryClassifiedNodeValues(View.TileY, View.TileX, View.Condition,
            View.TotalValue, View.UnitValue, SmallInt(View.CountOrPercent), View.DistanceLookupValue, View.ValueRatioScore);
          View.ClassNode := FindClassifiedNodeAtPoint(View.TileY, View.TileX);
        end
        else
        begin
          View.Placement := FindPlacementContainingPoint(View.TileY, View.TileX);
        end;
      end;
    end;
  end
  else
  begin
    View.Mode := 12;
    View.BaseTerrainKind := WaterTerrainKind;
    View.MaxTerrainCornerHeight := 0;
  end;
end;

{ ADDRESS: MAIN 0x00071a75 }
procedure DrawVisibleInfoBoxSections(var Info: TInfoBoxState);
type
  TModeTextRowMasks = TInfoBoxRowMaskTable;
  PModeTextRowMasks = ^TModeTextRowMasks;
  TInfoBoxVisibilityView = packed record
    Pad0: array[0..384] of Byte;
    TextRowMasks: PModeTextRowMasks;
    Pad185: array[0..30] of Byte;
    DisplayMode: ShortInt;
    Pad1A5: array[0..60] of Byte;
    TileX, TileY: Integer;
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
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
  begin
    if IsValidPackedMapPoint(MAP.PLongIntValue(@View.TileX)^) then
    begin
      if (TileOwnerIdMap^[View.TileX, View.TileY] <= 1) and
        (TerrainBaseKindMap^[View.TileX, View.TileY] <> WaterTerrainKind) then
      begin
        for GroupIndex := 0 to 7 do
          if PInfoBoxEntryFlags(MAP.InfoBoxTables.ModeGroupMasks)^[View.DisplayMode, GroupIndex] <> 0 then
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
  WinProcs.BitBlt(DestDC, Info.StoredWidth - 3, 0, 4, Info.StoredHeight, SourceDC, 283, 0, SRCCOPY);
  WinProcs.BitBlt(DestDC, 0, Info.StoredHeight - 3, Info.StoredWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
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
procedure TInfoBoxState.ShowAtStoredPosition;
begin
  UseStoredScreenPosition := 1;
  PositionAndShowInfoBox(StoredLeft, StoredTop, PackedMapPoint, Self);
end;

{ ADDRESS: MAIN 0x00071eac }
procedure ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
begin
  Info.UseStoredScreenPosition := 0;
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    SaveAndDisableOtherWindows(7);
  PositionAndShowInfoBox(AnchorX, AnchorY, MapPoint, Info);
end;

{ ADDRESS: MAIN 0x00071ee0 }
procedure HideInfoBox(Info: Pointer);
begin
  TForm(Info).Height := 0;
  PInfoBoxState(Info)^.InfoBoxActive := 0;
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    RestoreWindowEnabledStates;
  TForm(MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00071f69 }
procedure InitializeInfoBox(var Window);
type
  TInfoBoxBitmapDirectory = string[247];
const
  InfoBoxStateSizeCheck = 1 div Ord(SizeOf(TInfoBoxState) = 487);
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
    Pad0: array[0..384] of Byte;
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
  PInfoBoxActionNode = PInfoBoxBuildingView;
  TInfoBoxNodePointerView = packed record
    case Byte of
      0: (Ptr: PInfoBoxActionNode);
      1: (Lo, Hi: Word);
  end;
  TInfoBoxActionView = packed record
    Pad0: array[0..416] of Byte;
    Kind: Byte;
    Pad1A2: array[0..15] of Byte;
    Placement, ClassifiedNode: TInfoBoxNodePointerView;
  end;
  TInfoBoxActionRule = packed record
    Pad0: array[0..9] of Byte;
    Category: Word;
    PadC: array[0..7] of Byte;
  end;
  TInfoBoxActionRules = array[0..255] of TInfoBoxActionRule;
  PInfoBoxActionRules = ^TInfoBoxActionRules;
  PTimedEventRows = MAP.PTimedEventRows;
  PPTimedEventRows = ^PTimedEventRows;
var
  Unused: array[0..7] of Byte;
  View: TInfoBoxActionView absolute State;
begin
  case Action of
    0:
      begin
        DATEN.RepairBuilding(View.ClassifiedNode.Ptr, 1);
        RedrawInfoBox(State);
      end;
    1:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[View.ClassifiedNode.Ptr^.Kind].Category]
          = 0 then
          with View.ClassifiedNode.Ptr^ do Fee := DATEN.StepFeeDown(Fee)
        else
          with View.ClassifiedNode.Ptr^ do Price := DATEN.StepPriceDown(Price);
        RedrawInfoBox(State);
      end;
    2:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[View.ClassifiedNode.Ptr^.Kind].Category]
          = 0 then
          with View.ClassifiedNode.Ptr^ do Fee := DATEN.StepFeeUp(Fee)
        else
          with View.ClassifiedNode.Ptr^ do
          begin
            Price := DATEN.StepPriceUp(Price, Kind);
          end;
        RedrawInfoBox(State);
      end;
    4:
      begin
        with View.ClassifiedNode.Ptr^ do
          if PPTimedEventRows(@MAP.TimedEventTableStorage)^^[MAP.BuildingAuctionEventIndex].ElapsedTicks = 0 then
          begin
            if GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].BasePrice <= 10 then
              {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
                GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].RevenueRate * 2, 0, TileY, TileX)
            else
              {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
                GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].BasePrice div 4, 0, TileY, TileX);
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
    7: State.ShowAtStoredPosition;
    8:
      begin
        HideInfoBox(@State);
        UBERMENU.ShowMenu(UBERMENU.PMenuWindowState(GFX.PPointerSlot(@MAP.MenuWindowOffset)^)^);
      end;
  end;
end;

{ ADDRESS: MAIN 0x00072742 }
procedure TInfobox2.InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 8 do
    if (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible <> 0) and
      PointInInfoBoxButton(X, Y, ButtonIndex) then
    begin
      DrawInfoBoxPressedButton(ButtonIndex, PInfoBoxState(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(8);
      PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Pressed := 1;
    end;
end;

{ ADDRESS: MAIN 0x000727b4 }
procedure TInfobox2.InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 8 do
    if (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible <> 0) and
      (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Pressed <> 0) then
    begin
      DrawInfoBoxReleasedButton(ButtonIndex, PInfoBoxState(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(10);
      if PointInInfoBoxButton(X, Y, ButtonIndex) then
        DispatchInfoBoxAction(ButtonIndex, PInfoBoxState(Self)^);
      PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Pressed := 0;
    end;
end;

{ ADDRESS: MAIN 0x0007284b }
procedure TInfobox2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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
      13, 27: HideInfoBox(@PInfoBoxState(Self)^);
    end;
  end
  else if RawShift = 2 then
  begin
    if Key = 115 then
    begin
      Key := 255;
      HideInfoBox(@PInfoBoxState(Self)^);
    end;
  end;
end;
end.
