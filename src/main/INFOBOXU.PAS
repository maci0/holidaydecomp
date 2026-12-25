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
    LeadingButtonFields: array[0..270] of Byte;
    Selected: Byte;
    TrailingButtonFields: array[0..7] of Byte;
  end;
  TCompassStateView = packed record
    FormFields: array[0..379] of Byte;
    Image: TImage;
    Bitmaps: array[0..35] of Byte;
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
    Kind, Age, DistanceLookupValue: Byte;
    TileX, TileY: Word;
    Condition: Byte;
    Next: Pointer;
    RequestedQuantity: LongInt;
    ClassZeroCount: SmallInt;
    Fee, Price: LongInt;
  end;
  PInfoBoxBuildingView = ^TInfoBoxBuildingView;
  TInfoBoxPlacementView = packed record
    UnreadPrefixByte: Byte;
    CellX, CellY: SmallInt;
    TicksRemaining: SmallInt;
    Kind: Byte;
  end;
  PInfoBoxPlacementView = ^TInfoBoxPlacementView;
  TInfoBoxRegionView = packed record
    RegionId: SmallInt;
    ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent: Byte;
    BandCompositePercents: array[0..9] of Byte;
    WeightedMeanPercent: Byte;
    BandScoreInputs: array[0..9] of Byte;
    RequestedTotal, AllowedTotal: LongInt;
    Board0Bytes: array[0..203] of Byte;
    Board1Total: LongInt;
    Board1TailAndBoards2To3: array[0..607] of Byte;
    LandTileCount: Word;
  end;
  PInfoBoxRegionView = ^TInfoBoxRegionView;
  TInfoBoxState = object
{$IFDEF HD_WIN32}
    FormFields: array[1..VclFormBytes] of Byte;
{$ELSE}
    FormFieldsBeforePosition: array[1..30] of Byte;
    StoredLeft: Word;
    StoredTop: Word;
    FormFieldsAfterTop: array[1..346] of Byte;
{$ENDIF}
    Image: TImage;
    UseStoredScreenPosition: Byte;
    RowVisibilityMasks: Pointer;
    TextRows: PInfoBoxTextRowLayouts;
    WidthRef, HeightRef: PIntegerValue;
    TextPairs: PInfoBoxRowTextPairs;
    TextAlignments: PInfoBoxTextAlignments;
    Labels: PInfoBoxTerrainLabels;
    LayoutHeight, LayoutWidth: Integer;
    Kind, MaxTerrainCornerHeight, BaseTerrainKind, DisplayMode, DistanceLookupValue, Condition: Byte;
    Money: LongInt;
    UnitValue: array[0..3] of Byte;
    CountOrPercent: SmallInt;
    ValueRatioScore: Byte;
    Placement: PInfoBoxPlacementView;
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
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    Dispatch: PControlDispatchSlotsView;
    LeadingListFields: array[0..9] of Byte;
    FileNames: PMapFileNameRows;
    SelectedIndex, ItemCount: Integer;
    FirstVisibleIndex: Word;
  end;
  TMapLoaderButtonStorage = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    Dispatch: PControlDispatchSlotsView;
    Rest: array[0..264] of Byte;
  end;
  TFormImageAnchor = packed record
    OpaqueHead: array[0..0] of Byte;
  end;
  PFormImageAnchor = ^TFormImageAnchor;
  PMapLoaderControlState = ^TMapLoaderControlState;
  TMapLoaderControlState = packed record
    FormFields: array[0..379] of Byte;
    Image: PFormImageAnchor;
    MapList: TEmbeddedControlListView;
    Buttons: array[0..3] of TMapLoaderButtonStorage;
    UnusedControlList: TEmbeddedControlListView;
  end;
  PMainCompassControlView = ^TMainCompassControlView;
  TMainCompassControlView = packed record
    FormAndLeadingControls: array[0..411] of Byte;
    CompassImage: PFormImageAnchor;
    ControlsBeforeCompassToggle: array[0..619] of Byte;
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
procedure InitializeInfoBoxEntryBitmaps(UnusedWindow: Pointer);
procedure UpdateInfoBoxDescriptor(var State: TInfoBoxState);
procedure DrawVisibleInfoBoxSections(var Info: TInfoBoxState);
procedure RedrawInfoBox(var Info: TInfoBoxState);
{$IFDEF MULTIPLAYER}
procedure RefreshLanInfoBox(var Info: TInfoBoxState);
{$ENDIF}
procedure PositionAndShowInfoBox(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
procedure ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt; var Info: TInfoBoxState);
procedure HideInfoBox(Info: Pointer);
procedure InitializeInfoBox(var Window);
procedure FreeInfoBoxResources(Window: TForm);
procedure DispatchInfoBoxAction(Action: ShortInt; var State: TInfoBoxState);
{$IFDEF MULTIPLAYER}
procedure ApplyLanBuildingAction(Action: Byte; Position: LongInt);
{$ENDIF}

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
    InfoLayoutHeight, InfoLayoutWidth: Integer;
    InfoKind, InfoMaxTerrainCornerHeight, InfoBaseTerrainKind, InfoDisplayMode, InfoDistanceLookupValue, InfoCondition: Byte;
    InfoMoney: LongInt;
    InfoUnreadAfterMoney: array[0..3] of Byte;
    InfoCountOrPercent: SmallInt;
    InfoValueRatioScore: Byte;
    InfoPlacement: PInfoBoxPlacementView;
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
uses {$IFDEF MULTIPLAYER}LANCMD, LANPLAY, {$ENDIF}{$IFDEF HD}HDVIEW, HDTEXT, {$ENDIF}
  WINPROCS, WINTYPES, SCHIRM, ENDE, TIMEEVNT, GFX, GAMELOAD, DATMENU, MONITOR, WAVEFX, SCHLUSS,
  WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses {$IFDEF HD}HDVIEW, HDTEXT, {$ENDIF}
  WinProcs, WinTypes, SCHIRM, ENDE, GFX, DATMENU, MONITOR, SCHLUSS, WORLDOBJ, UBERMENU, SOUND,
  MAP;
{$ENDIF}

const
{$IFDEF HD}
  UntrackedBuildingInfoMode = -1;
{$ENDIF}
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
  InfoBoxImageEnd = VclFormBytes + SizeOf(TImage);
  InfoBoxKindOffset = InfoBoxImageEnd + 1 + 7 * SizeOf(Pointer) + 2 * SizeOf(Integer);

{ ADDRESS: MAIN 0x0007014b }
procedure DrawInfoBoxTextRow(RowIndex: ShortInt; var Info: TInfoBoxState);
type
  TInfoBoxDisplayRules = GFX.TByteIndexedPlacementRules;
  PInfoBoxDisplayRules = ^TInfoBoxDisplayRules;
  TInfoBoxPriceTable = GFX.TByteIndexedBuildingPrices;
  PInfoBoxPriceTable = ^TInfoBoxPriceTable;
  TInfoBoxCategoryNames = TInfoBoxCategoryTable;
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
  TInfoBoxMapPoint = packed record TileX, TileY: SmallInt; end;
  PInfoBoxMapPoint = ^TInfoBoxMapPoint;
const
  LeadingTextAlignmentColumn = 0;
  TrailingTextAlignmentColumn = 1;
  ValueTextAlignmentColumn = 2;
var
  ValueText: string;
begin
  ValueText := '';
  case RowIndex of
    0:
{$IFDEF HD}
      if Info.Building = nil then
        ValueText := BuildingLongNamesPtr^[Info.Kind]
      else
{$ENDIF}
      case Integer(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].ClassID) of
        0, 1, 2: ValueText := BuildingLongNamesPtr^[Info.Kind] + '   ' + IntToStr(Info.Building^.Age) + '_*';
      else
        ValueText := BuildingLongNamesPtr^[Info.Kind];
      end;
    1:
      if Info.Kind = ConstructionSiteTileKind then
        ValueText := BuildingLongNamesPtr^[Info.Placement^.Kind]
      else
        case Info.BaseTerrainKind of
          WaterTerrainKind:
            if Info.MaxTerrainCornerHeight = 0 then
              ValueText := Info.Labels^[0]
            else
              ValueText := Info.Labels^[1];
          GrassTerrainKind: ValueText := Info.Labels^[2];
          SandTerrainKind: ValueText := Info.Labels^[3];
          GrassSandTerrainKind: ValueText := Info.Labels^[4];
          FirstRoadTerrainKind..FirstGrassRoadTerrainKind - 1: ValueText := Info.Labels^[5];
          FirstGrassRoadTerrainKind..LastGrassRoadTerrainKind: ValueText := Info.Labels^[6];
          LastGrassRoadTerrainKind + 1..FirstRiverBridgeTerrainKind - 1: ValueText := Info.Labels^[7];
          FirstRiverBridgeTerrainKind..LastRiverBridgeTerrainKind, FirstBridgeSpanTerrainKind..LastBridgeSpanTerrainKind:
            ValueText := Info.Labels^[8];
          LastRiverBridgeTerrainKind + 1..LastRiverTerrainKind: ValueText := Info.Labels^[9];
        end;
    2: ;
    3:
      ValueText := DATEN.TileOwnerDisplayNames[TileOwnerIdMap^[PInfoBoxMapPoint(@Info.PackedMapPoint)^.TileX,
          PInfoBoxMapPoint(@Info.PackedMapPoint)^.TileY]];
    4: ValueText := GFX.FormatScaledInteger(Info.Money);
    5: ValueText := GFX.FormatScaledInteger(PInfoBoxPriceTable(BuildingPricesPtr)^[Info.Kind].MaintenanceCost);
    6:
      ValueText := IntToStr(Info.CountOrPercent) + '/' +
        IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity);
    7:
      ValueText :=
        IntToStr(LongInt(Info.CountOrPercent) * PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity div 100) +
        '/' + IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Info.Kind].Capacity);
    8: ValueText := GFX.FormatScaledInteger(Info.Building^.Fee div 4);
    9:
      with Info.Building^ do
      begin
        ValueText := GFX.FormatScaledHundredths((Price * 100 div 30) div
          PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity);
        Info.TextPairs^[9, 0] :=
          PInfoBoxCategoryNames(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))];
      end;
    10: ValueText := IntToStr(Info.Condition * 100 div 127);
    11:
      ValueText := DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[19] + ' ' +
        IntToStr(Info.Placement^.TicksRemaining) + ' ' +
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[20];
    12: ValueText := IntToStr(Info.MaxTerrainCornerHeight * 3);
    14: ValueText := IntToStr(Info.Region^.CompositePercent);
    15: ValueText := IntToStr(Info.Region^.Board1Total);
    16: ValueText := IntToStr(Info.Region^.LandTileCount);
  end;
  if Info.TextRows^[RowIndex].LeadingTextRight <> 0 then
    {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(Info.Image, 9,
      Info.TextRows^[RowIndex].LeadingTextLeft, Info.LayoutHeight,
      Info.TextRows^[RowIndex].LeadingTextRight - Info.TextRows^[RowIndex].LeadingTextLeft, 0,
      Info.TextAlignments^[RowIndex, LeadingTextAlignmentColumn], Info.TextPairs^[RowIndex, 0]);
  if Info.TextRows^[RowIndex].ValueTextRight <> 0 then
    {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(Info.Image, 9,
      Info.TextRows^[RowIndex].ValueTextLeft, Info.LayoutHeight,
      Info.TextRows^[RowIndex].ValueTextRight - Info.TextRows^[RowIndex].ValueTextLeft, 0,
      Info.TextAlignments^[RowIndex, ValueTextAlignmentColumn], ValueText);
  if Info.TextRows^[RowIndex].TrailingTextRight <> 0 then
    {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(Info.Image, 9,
      Info.TextRows^[RowIndex].TrailingTextLeft, Info.LayoutHeight,
      Info.TextRows^[RowIndex].TrailingTextRight - Info.TextRows^[RowIndex].TrailingTextLeft, 0,
      Info.TextAlignments^[RowIndex, TrailingTextAlignmentColumn], Info.TextPairs^[RowIndex, 1]);
  Info.LayoutHeight := Info.LayoutHeight + Info.TextRows^[RowIndex].HeightAdvance;
  Info.LayoutWidth := GFX.MaxInt32(Info.LayoutWidth, Info.TextRows^[RowIndex].MinimumWindowWidth);
end;

{ ADDRESS: MAIN 0x0007098d }
procedure DrawInfoBoxReleasedButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
var
  DestinationDC, SourceDC: HDC;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
{$IFDEF HD}
    DestinationDC := LogicalCanvas(Info.Image).Handle;
{$ELSE}
    DestinationDC := Info.Image.Canvas.Handle;
{$ENDIF}
    SourceDC := Info.Bitmaps[ReleasedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Info.Image, 9, Left, Top + 2, Width, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070a44 }
procedure DrawInfoBoxPressedButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
var
  DestinationDC, SourceDC: HDC;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
{$IFDEF HD}
    DestinationDC := LogicalCanvas(Info.Image).Handle;
{$ELSE}
    DestinationDC := Info.Image.Canvas.Handle;
{$ENDIF}
    SourceDC := Info.Bitmaps[PressedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Info.Image, 9, Left + 1, Top + 3, Width, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070afe }
procedure PlaceInfoBoxButton(ButtonIndex: ShortInt; var Info: TInfoBoxState);
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
    Top := Info.LayoutHeight;
    Visible := 1;
    Pressed := 0;
  end;
  DrawInfoBoxReleasedButton(ButtonIndex, Info);
end;

{ ADDRESS: MAIN 0x00070b40 }
procedure DrawInfoGroupHeader(Group: ShortInt; var Info: TInfoBoxState);
type
  TInfoBoxCategoryNames = TInfoBoxCategoryTable;
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
begin
  if Group = 2 then
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
      with Info.Building^ do
        {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Info.Image, 9, HeaderLeft, Info.LayoutHeight,
          HeaderWidth, 0, 0,
          PInfoBoxCategoryNames(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))])
  else
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
      {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Info.Image, 9, HeaderLeft, Info.LayoutHeight,
        HeaderWidth, 0, 0, Text);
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
        {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Info.Image, 9, FooterLeft, Info.LayoutHeight,
          FooterWidth, 0, 1,
          FormatScaledInteger(Info.Building^.Fee div 4) + ' ' +
            DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5]);
      2:
        with Info.Building^ do
          {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Info.Image, 9, FooterLeft, Info.LayoutHeight,
            FooterWidth, 0, 1,
            FormatScaledHundredths((Price * 100 div 30) div PInfoFooterRules(BuildingAttributesPtr)^[Kind].Capacity) + ' ' +
              DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5]);
    end;
end;

type
  TInfoBoxGroupButtonFlags = TInfoBoxGroupButtonMaskTable;
  PInfoBoxGroupButtonFlags = ^TInfoBoxGroupButtonFlags;
  TInfoBoxModeGroupFlags = TInfoBoxModeGroupMaskTable;
  PInfoBoxModeGroupFlags = ^TInfoBoxModeGroupFlags;
  PInfoBoxState = ^TInfoBoxState;

{ ADDRESS: MAIN 0x00070d3a }
procedure DrawInfoGroup(Group: ShortInt; var Info: TInfoBoxState);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 8 do
    if (PInfoBoxGroupButtonFlags(MAP.InfoBoxTables.GroupButtonMasks)^[Group, ButtonIndex] <> 0)
      {$IFDEF MULTIPLAYER}and (not LanMatch or (ButtonIndex <> 4)){$ENDIF} then
      PlaceInfoBoxButton(ButtonIndex, Info);
  with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
  begin
    if HasHeader <> 0 then
      DrawInfoGroupHeader(Group, Info);
    if HasFooter <> 0 then
      DrawInfoGroupFooter(Group, Info);
    Info.LayoutHeight := Info.LayoutHeight + HeightAdvance;
    Info.LayoutWidth := MaxInt32(Info.LayoutWidth, MinimumWindowWidth);
  end;
end;

{ ADDRESS: MAIN 0x00070e13 }
procedure LoadInfoBoxData(var Info: TInfoBoxState);
type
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
  RowIndex, ModeIndex, Column, Pair, AlignmentColumn, LabelIndex, LayoutIndex, ButtonIndex, NameIndex: ShortInt;
  DataFile: TextFile;
  Line: string;
  UnusedFrameWord: Word;
  FlagValue: Integer;
begin
  {$I-}
  AssignFile(DataFile, MAP.GameDataDirectory + 'Infobox.dat');
  Reset(DataFile);
  ReadLn(DataFile);
  for ModeIndex := 0 to 14 do
  begin
    for RowIndex := 0 to 16 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        PInfoBoxRowMasks(Info.RowVisibilityMasks)^[ModeIndex, RowIndex] := 0
      else
        PInfoBoxRowMasks(Info.RowVisibilityMasks)^[ModeIndex, RowIndex] := 1;
    end;
    ReadLn(DataFile);
  end;
  if not Eof(DataFile) then
  begin
    ReadLn(DataFile, Line);
    ReadLn(DataFile, Line);
  end
  else
    Halt;
  for RowIndex := 0 to 16 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt;
    for Column := 0 to 8 do
    begin
      PInfoBoxGeometryWords(Info.TextRows)^[RowIndex, Column] := StrToInt(Copy(Line, 1, LayoutFieldWidth));
      Delete(Line, 1, LayoutFieldWidth);
    end;
  end;
  if not Eof(DataFile) then
  begin
    ReadLn(DataFile, Line);
    ReadLn(DataFile, Line);
  end
  else
    Halt;
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt;
  Info.WidthRef^ := StrToInt(Copy(Line, 1, LayoutFieldWidth));
  if not Eof(DataFile) then
  begin
    ReadLn(DataFile, Line);
    ReadLn(DataFile, Line);
  end
  else
    Halt;
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt;
  Info.HeightRef^ := StrToInt(Copy(Line, 1, LayoutFieldWidth));
  if not Eof(DataFile) then
  begin
    ReadLn(DataFile, Line);
    ReadLn(DataFile, Line);
  end
  else
    Halt;
  for RowIndex := 0 to 16 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt;
    for AlignmentColumn := 0 to 2 do
    begin
      if Copy(Line, 1, AlignmentKeywordWidth) = 'cente' then
        Info.TextAlignments^[RowIndex, AlignmentColumn] := AlignCenter
      else if Copy(Line, 1, AlignmentKeywordWidth) = ' left' then
        Info.TextAlignments^[RowIndex, AlignmentColumn] := AlignLeft
      else
        Info.TextAlignments^[RowIndex, AlignmentColumn] := AlignRight;
      Delete(Line, 1, AlignmentFieldStride);
    end;
  end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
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
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for ButtonIndex := 0 to 8 do
    with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
    begin
      Read(DataFile, Left);
      Read(DataFile, Width);
      Read(DataFile, Height);
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  for LayoutIndex := 0 to 7 do
  begin
    for ButtonIndex := 0 to 8 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        PInfoBoxGroupButtonFlags(MAP.InfoBoxTables.GroupButtonMasks)^[LayoutIndex, ButtonIndex] := 0
      else
        PInfoBoxGroupButtonFlags(MAP.InfoBoxTables.GroupButtonMasks)^[LayoutIndex, ButtonIndex] := 1;
    end;
    ReadLn(DataFile);
  end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  for ModeIndex := 0 to 14 do
  begin
    for LayoutIndex := 0 to 7 do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        PInfoBoxModeGroupFlags(MAP.InfoBoxTables.ModeGroupMasks)^[ModeIndex, LayoutIndex] := 0
      else
        PInfoBoxModeGroupFlags(MAP.InfoBoxTables.ModeGroupMasks)^[ModeIndex, LayoutIndex] := 1;
    end;
    ReadLn(DataFile);
  end;
  CloseFile(DataFile);
  AssignFile(DataFile, PString(@MAP.TextFilesDirectory)^ + 'Infobox.txt');
  Reset(DataFile);
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt;
  for RowIndex := 0 to 16 do
    for Pair := 0 to 1 do
    begin
      if not Eof(DataFile) then
        ReadLn(DataFile, Line)
      else
        Halt;
      Info.TextPairs^[RowIndex, Pair] := Line;
    end;
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt;
  for LabelIndex := 0 to 9 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt;
    Info.Labels^[LabelIndex] := Line;
  end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for LayoutIndex := 0 to 7 do
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[LayoutIndex] do
    begin
      Read(DataFile, Text);
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for ButtonIndex := 0 to 8 do
    with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
    begin
      Read(DataFile, Text);
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  for NameIndex := 0 to 9 do
    ReadLn(DataFile, PInfoBoxCategoryNames(MAP.InfoBoxTables.CategoryNames)^[NameIndex]);
  CloseFile(DataFile);
  {$I+}
{$IFDEF HD}
  { Widen the trailing unit column uniformly when retail unit strings (e.g. DM/M, müNN)
    exceed free-data INFOBOX.DAT's 27px trailing slot, keeping value columns aligned. }
  FlagValue := 0;
  for RowIndex := 0 to 16 do
    if (Info.TextRows^[RowIndex].TrailingTextRight > Info.TextRows^[RowIndex].TrailingTextLeft) and
      (Info.TextPairs^[RowIndex, 1] <> '') then
    begin
      UnusedFrameWord := HDTEXT.MeasureTextLogicalWidth(Info.TextPairs^[RowIndex, 1], UIScale,
        TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
      if Integer(UnusedFrameWord) >
        Info.TextRows^[RowIndex].TrailingTextRight - Info.TextRows^[RowIndex].TrailingTextLeft then
      begin
        if Integer(UnusedFrameWord) -
          (Info.TextRows^[RowIndex].TrailingTextRight - Info.TextRows^[RowIndex].TrailingTextLeft) > FlagValue then
          FlagValue := Integer(UnusedFrameWord) -
            (Info.TextRows^[RowIndex].TrailingTextRight - Info.TextRows^[RowIndex].TrailingTextLeft);
      end;
    end;
  if FlagValue > 0 then
  begin
    for RowIndex := 0 to 16 do
      if (Info.TextRows^[RowIndex].TrailingTextRight > Info.TextRows^[RowIndex].TrailingTextLeft) and
        (Info.TextRows^[RowIndex].ValueTextRight > Info.TextRows^[RowIndex].ValueTextLeft) then
      begin
        if Info.TextRows^[RowIndex].ValueTextRight - Info.TextRows^[RowIndex].ValueTextLeft - 36 < FlagValue then
          FlagValue := Info.TextRows^[RowIndex].ValueTextRight - Info.TextRows^[RowIndex].ValueTextLeft - 36;
      end;
    if FlagValue > 0 then
      for RowIndex := 0 to 16 do
        if (Info.TextRows^[RowIndex].TrailingTextRight > Info.TextRows^[RowIndex].TrailingTextLeft) and
          (Info.TextRows^[RowIndex].ValueTextRight > Info.TextRows^[RowIndex].ValueTextLeft) then
        begin
          Dec(Info.TextRows^[RowIndex].TrailingTextLeft, FlagValue);
          Dec(Info.TextRows^[RowIndex].ValueTextRight, FlagValue);
        end;
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000717f3 }
procedure InitializeInfoBoxEntryBitmaps(UnusedWindow: Pointer);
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
    FormFieldsAndInfoimage: array[0..InfoBoxImageEnd - 1] of Byte;
    PreferRegionSelection: Byte;
    RowLayoutPointersAndSize: array[0..7 * SizeOf(Pointer) + 2 * SizeOf(Integer) - 1] of Byte;
    StructureKind, MaxTerrainCornerHeight, BaseTerrainKind: Byte;
    DisplayMode: ShortInt;
    DistanceLookupValue, Condition: Byte;
    TotalValue, UnitValue: LongInt;
    CountOrPercent: SmallInt;
    ValueRatioScore: Byte;
    Placement, ClassifiedNode, Region: Pointer;
    Bitmaps: array[0..9 * SizeOf(Graphics.TBitmap) - 1] of Byte;
    TileX, TileY: SmallInt;
  end;
var
  View: TInfoBoxDescriptor absolute State;
begin
  if IsValidPackedMapPoint(MAP.PLongIntValue(@View.TileX)^) then
  begin
    if (View.PreferRegionSelection <> 0) and (GetRegionIdAtCell(View.TileX, View.TileY) <> 0) then
    begin
      View.Region := FindRegionById(GetRegionIdAtCell(View.TileX, View.TileY));
      View.DisplayMode := 14;
    end
    else
    begin
      View.StructureKind := StructureTileKindMap^[View.TileX, View.TileY];
      View.BaseTerrainKind := TerrainBaseKindMap^[View.TileX, View.TileY];
      View.MaxTerrainCornerHeight := GetMaxCellHeight(View.TileX, View.TileY);
      if View.StructureKind in TerrainDisplayStructureKinds then
      begin
        if ((View.BaseTerrainKind >= FirstRoadTerrainKind) and (View.BaseTerrainKind <= LastRiverBridgeTerrainKind)) or
          ((View.BaseTerrainKind >= FirstBridgeSpanTerrainKind) and (View.BaseTerrainKind <= LastBridgeSpanTerrainKind)) then
          View.DisplayMode := 11
        else
          View.DisplayMode := 12;
      end
      else
      begin
        { The rule and mode tables are indexed unchecked, as in the native code; their extents are not recovered. }
        View.DisplayMode := SCHIRM.InfoBoxModeLookup.ByBuildingClass[
          GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[View.StructureKind].ClassID];
        if View.StructureKind <> ConstructionSiteTileKind then
        begin
{$IFDEF HD}
          View.ClassifiedNode := FindClassifiedNodeAtPoint(View.TileY, View.TileX);
          if View.ClassifiedNode = nil then
          begin
            View.DisplayMode := UntrackedBuildingInfoMode;
            Exit;
          end;
{$ENDIF}
          QueryClassifiedNodeValues(View.TileY, View.TileX, View.Condition,
            View.TotalValue, View.UnitValue, SmallInt(View.CountOrPercent), View.DistanceLookupValue, View.ValueRatioScore);
{$IFNDEF HD}
          View.ClassifiedNode := FindClassifiedNodeAtPoint(View.TileY, View.TileX);
{$ENDIF}
        end
        else
          View.Placement := FindPlacementContainingPoint(View.TileY, View.TileX);
      end;
    end;
  end
  else
  begin
    View.DisplayMode := 12;
    View.BaseTerrainKind := WaterTerrainKind;
    View.MaxTerrainCornerHeight := 0;
  end;
end;

{ ADDRESS: MAIN 0x00071a75 }
procedure DrawVisibleInfoBoxSections(var Info: TInfoBoxState);
type
  TInfoBoxRowMasks = TInfoBoxRowMaskTable;
  PInfoBoxRowMasks = ^TInfoBoxRowMasks;
  TInfoBoxVisibilityView = packed record
    FormAndImageFields: array[0..InfoBoxImageEnd] of Byte;
    RowVisibilityMasks: PInfoBoxRowMasks;
    TextRowsThroughBaseTerrainKind: array[0..6 * SizeOf(Pointer) + 2 * SizeOf(Integer) + 2] of Byte;
    DisplayMode: ShortInt;
    DistanceLookupThroughBitmaps: array[0..60] of Byte;
    TileX, TileY: SmallInt;
  end;
var
  RowIndex, GroupIndex, ButtonIndex: ShortInt;
  View: TInfoBoxVisibilityView absolute Info;
begin
  for ButtonIndex := 0 to 8 do
    PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible := 0;
{$IFDEF HD}
  if View.DisplayMode = UntrackedBuildingInfoMode then
  begin
    DrawInfoBoxTextRow(0, Info);
    if MAP.WindowUiState.InfoBoxLatched <> 0 then
      DrawInfoGroup(7, Info);
    Exit;
  end;
{$ENDIF}
  for RowIndex := 0 to 16 do
    if View.RowVisibilityMasks^[View.DisplayMode, RowIndex] <> 0 then
      DrawInfoBoxTextRow(RowIndex, Info);
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    if IsValidPackedMapPoint(MAP.PLongIntValue(@View.TileX)^) then
    begin
      if {$IFDEF MULTIPLAYER}
        ((TileOwnerIdMap^[View.TileX, View.TileY] = 0) or (TileOwnerIdMap^[View.TileX, View.TileY] = ActiveCompany)) and
{$ELSE}
        (TileOwnerIdMap^[View.TileX, View.TileY] <= 1) and
{$ENDIF}
        (TerrainBaseKindMap^[View.TileX, View.TileY] <> WaterTerrainKind) then
      begin
        for GroupIndex := 0 to 7 do
          if PInfoBoxModeGroupFlags(MAP.InfoBoxTables.ModeGroupMasks)^[View.DisplayMode, GroupIndex] <> 0 then
            DrawInfoGroup(GroupIndex, Info);
      end
      else
        DrawInfoGroup(7, Info);
    end
    else
      DrawInfoGroup(7, Info);
end;

{ ADDRESS: MAIN 0x00071b92 }
procedure RedrawInfoBox(var Info: TInfoBoxState);
var
  DestinationDC, SourceDC: HDC;
begin
  SourceDC := Info.Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Info.Image).Handle;
{$ELSE}
  DestinationDC := Info.Image.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, 0, 0, Info.WidthRef^, Info.HeightRef^, SourceDC, 0, 0, SRCCOPY);
  UpdateInfoBoxDescriptor(Info);
  Info.LayoutWidth := 0;
  Info.LayoutHeight := 3;
  DrawVisibleInfoBoxSections(Info);
  Info.LayoutHeight := Info.LayoutHeight + 2;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Info.Image).Handle;
{$ELSE}
  DestinationDC := Info.Image.Canvas.Handle;
{$ENDIF}
  SourceDC := Info.Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
{$IFDEF HD}
  { Free-data INFOBOX.BMP places its 2px right border (white + dark) at x=285..286;
    retail INFOBOX.BMP places its 3px bevel at x=283..285 (x=285 is black). }
  if (GetPixel(SourceDC, 285, 30) = $FFFFFF) and (GetPixel(SourceDC, 286, 30) <> $FFFFFF) then
  begin
    WinProcs.BitBlt(DestinationDC, 0, Info.LayoutHeight - 3, Info.LayoutWidth, 3, SourceDC, 0, 203, SRCCOPY);
    WinProcs.BitBlt(DestinationDC, Info.LayoutWidth - 2, 0, 2, Info.LayoutHeight - 1, SourceDC, 285, 0, SRCCOPY);
  end
  else
  begin
    WinProcs.BitBlt(DestinationDC, Info.LayoutWidth - 3, 0, 4, Info.LayoutHeight, SourceDC, 283, 0, SRCCOPY);
    WinProcs.BitBlt(DestinationDC, 0, Info.LayoutHeight - 3, Info.LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
  end;
{$ELSE}
  WinProcs.BitBlt(DestinationDC, Info.LayoutWidth - 3, 0, 4, Info.LayoutHeight, SourceDC, 283, 0, SRCCOPY);
  WinProcs.BitBlt(DestinationDC, 0, Info.LayoutHeight - 3, Info.LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
{$ENDIF}
{$IFDEF MULTIPLAYER}
  if LanGuest then Info.Image.Invalidate else
{$ENDIF}
    Info.Image.Refresh;
end;

{$IFDEF MULTIPLAYER}
procedure RefreshLanInfoBox(var Info: TInfoBoxState);
begin
  { Snapshot replacement invalidates node pointers. Retain the popup's selection and position. }
  Info.Placement := nil;
  Info.Building := nil;
  Info.Region := nil;
  Info.Image.Width := Info.WidthRef^;
  Info.Image.Height := Info.HeightRef^;
  if UIScale > 1 then Info.Image.Picture.Graphic := nil;
  PrepareScaledBitmap(Info.Image);
  RedrawInfoBox(Info);
  Info.Image.Width := Info.LayoutWidth;
  Info.Image.Height := Info.LayoutHeight;
  PrepareScaledBitmap(Info.Image);
  ScaleImage(Info.Image);
  with TForm(@Info) do SetBounds(Left, Top, Info.Image.Width, Info.Image.Height);
end;
{$ENDIF}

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
{$IFDEF HD}
  if UIScale > 1 then Info.Image.Picture.Graphic := nil;
  PrepareScaledBitmap(Info.Image);
{$ENDIF}
  RedrawInfoBox(Info);
  TForm(@Info).Width := Info.LayoutWidth;
  Info.Image.Width := Info.LayoutWidth;
  Info.Image.Height := Info.LayoutHeight;
{$IFDEF HD}
  PrepareScaledBitmap(Info.Image);
  ScaleImage(Info.Image);
  TForm(@Info).Width := Info.Image.Width;
{$ENDIF}
  if Info.UseStoredScreenPosition <> 0 then
  begin
    TForm(@Info).Left := AnchorX;
    TForm(@Info).Top := AnchorY;
  end
  else
  begin
    if AnchorX + InfoBoxCursorClearance + Info.LayoutWidth{$IFDEF HD} * UIScale{$ENDIF} <
        TForm(MainScreenFormPtr).ClientWidth then
      TForm(@Info).Left := AnchorX + InfoBoxCursorGap + TForm(MainScreenFormPtr).Left
    else
      TForm(@Info).Left := AnchorX - InfoBoxCursorGap - Info.LayoutWidth{$IFDEF HD} * UIScale{$ENDIF} +
        TForm(MainScreenFormPtr).Left;
    if AnchorY + InfoBoxCursorClearance + Info.LayoutHeight{$IFDEF HD} * UIScale{$ENDIF} <
        TForm(MainScreenFormPtr).ClientHeight then
      TForm(@Info).Top := AnchorY + InfoBoxCursorGap + TForm(MainScreenFormPtr).Top
    else
      TForm(@Info).Top := AnchorY - InfoBoxCursorGap - Info.LayoutHeight{$IFDEF HD} * UIScale{$ENDIF} +
        TForm(MainScreenFormPtr).Top;
  end;
  TForm(@Info).BringToFront;
  TForm(@Info).Height := Info.LayoutHeight{$IFDEF HD} * UIScale{$ENDIF};
end;

{ ADDRESS: MAIN 0x00071e83 }
procedure TInfoBoxState.ShowAtStoredPosition;
begin
  UseStoredScreenPosition := 1;
{$IFDEF HD_WIN32}
  PositionAndShowInfoBox(TForm(@Self).Left, TForm(@Self).Top, PackedMapPoint, Self);
{$ELSE}
  PositionAndShowInfoBox(StoredLeft, StoredTop, PackedMapPoint, Self);
{$ENDIF}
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
const
  InfoBoxStateSizeCheck = 1 div Ord(SizeOf(TInfoBoxState) = VclFormBytes +
    {$IFDEF HD_WIN32}111{$ELSE}107{$ENDIF});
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
    FormAndImageFields: array[0..InfoBoxImageEnd] of Byte;
    Buffers: array[0..6] of Pointer;
    LayoutHeightThroughRegion: array[0..2 * SizeOf(Integer) + 28] of Byte;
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

{$IFDEF MULTIPLAYER}
procedure ApplyLanBuildingAction(Action: Byte; Position: LongInt);
var
  Point: GFX.TMapPoint absolute Position;
  Building: PInfoBoxBuildingView;
  Placement: Pointer;
begin
  if not IsValidPackedMapPoint(Position) then Exit;
  if MAP.TileOwnerIdMap^[Point.X, Point.Y] <> ActiveCompany then Exit;
  if Action = 3 then
  begin
    Placement := FindPlacementContainingPoint(Point.Y, Point.X);
    if Placement <> nil then DATEN.PayForConstructionSpeedup(Placement, ActiveCompany);
    Exit;
  end;
  if MAP.StructureTileKindMap^[Point.X, Point.Y] in DATEN.TerrainDisplayStructureKinds +
    [MAP.ConstructionSiteTileKind] then Exit;
  Building := FindClassifiedNodeAtPoint(Point.Y, Point.X);
  if Building = nil then Exit;
  with Building^ do
    case Action of
      0: DATEN.RepairBuilding(Building, ActiveCompany);
      1: if DATEN.ClassCategories[GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID] = 0 then
           Fee := DATEN.StepFeeDown(Fee)
         else
           Price := DATEN.StepPriceDown(Price);
      2: if DATEN.ClassCategories[GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID] = 0 then
           Fee := DATEN.StepFeeUp(Fee)
         else
           Price := DATEN.StepPriceUp(Price, Kind);
    end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000724d6 }
procedure DispatchInfoBoxAction(Action: ShortInt; var State: TInfoBoxState);
type
  TInfoBoxNodePointerView = packed record
    case Byte of
      0: (Ptr: PInfoBoxBuildingView);
      1: (Lo, Hi: Word);
  end;
  TInfoBoxActionView = packed record
    FormThroughLayoutWidth: array[0..InfoBoxKindOffset - 1] of Byte;
    Kind: Byte;
    TerrainThroughValueRatioScore: array[0..15] of Byte;
    Placement, ClassifiedNode: TInfoBoxNodePointerView;
  end;
  TInfoBoxActionRules = GFX.TByteIndexedPlacementRules;
  PInfoBoxActionRules = ^TInfoBoxActionRules;
var
  UnusedFrameBytes: array[0..7] of Byte;
  View: TInfoBoxActionView absolute State;
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then
  begin
    if Action = 4 then Exit;
    if (Action >= 0) and (Action <= 3) then
    begin
      if LANPLAY.IsGuest then LANCMD.QueueBuildingAction(Action, State.PackedMapPoint)
      else ApplyLanBuildingAction(Action, State.PackedMapPoint);
      RedrawInfoBox(State);
      Exit;
    end;
  end;
{$ENDIF}
  case Action of
    0:
      begin
        DATEN.RepairBuilding(View.ClassifiedNode.Ptr, ActiveCompany);
        RedrawInfoBox(State);
      end;
    1:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[View.ClassifiedNode.Ptr^.Kind].ClassID] = 0 then
          with View.ClassifiedNode.Ptr^ do Fee := DATEN.StepFeeDown(Fee)
        else
          with View.ClassifiedNode.Ptr^ do Price := DATEN.StepPriceDown(Price);
        RedrawInfoBox(State);
      end;
    2:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[View.ClassifiedNode.Ptr^.Kind].ClassID] = 0 then
          with View.ClassifiedNode.Ptr^ do Fee := DATEN.StepFeeUp(Fee)
        else
          with View.ClassifiedNode.Ptr^ do Price := DATEN.StepPriceUp(Price, Kind);
        RedrawInfoBox(State);
      end;
    4:
      with View.ClassifiedNode.Ptr^ do
        if MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].ElapsedTicks = 0 then
        begin
          if GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].BasePrice <= 10 then
            {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
              GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].RevenueRate * 2, 0, TileY, TileX)
          else
            {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
              GFX.PBuildingPriceTable(BuildingPricesPtr)^[View.Kind].BasePrice div 4, 0, TileY, TileX);
          RedrawInfoBox(State);
        end;
    3:
      begin
        DATEN.PayForConstructionSpeedup(View.Placement.Ptr, ActiveCompany);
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
      PlaySoundEffect(SoundButtonHigh);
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
      PlaySoundEffect(SoundButtonLow);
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
  if TFernseher(MAP.MonitorFormPtr).Visible then
    TFernseher(MAP.MonitorFormPtr).FormKeyDown(Sender, Key, Shift)
  else if (RawShift = 0) or (RawShift = 1) then
    case Key of
      VK_RETURN, VK_ESCAPE: HideInfoBox(@PInfoBoxState(Self)^);
    end
  else if RawShift = 2 then
    if Key = VK_F4 then
    begin
      Key := 255;
      HideInfoBox(@PInfoBoxState(Self)^);
    end;
end;
end.
