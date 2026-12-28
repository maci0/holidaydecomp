unit Infoboxu;
{ Pascal reconstruction of German code segment 7 (16296 bytes).
  Role: form TInfobox2 (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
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
  PInfoBoxCategoryTable = ^TInfoBoxCategoryTable;
  TInfoBoxRowMaskTable = array[0..14, 0..16] of Byte;
  PInfoBoxRowMaskTable = ^TInfoBoxRowMaskTable;
  TInfoBoxMapPoint = packed record
    case Boolean of
      False: (PackedValue: LongInt);
      True: (TileX, TileY: SmallInt);
  end;
  TInfoBoxGroupButtonMaskTable = array[0..7, 0..8] of Byte;
  TInfoBoxModeGroupMaskTable = array[0..14, 0..7] of Byte;
  TInfoBoxBuildingView = packed record
    Kind, Age, DistanceLookupValue: Byte;
    TileX, TileY: Word;
    Condition: Byte;
    Next: Pointer;
    RequestedQuantity: LongInt;
    OccupiedGuests: SmallInt;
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
    CapacityBoardBytes: array[0..203] of Byte;
    RegionGuestTotal: LongInt;
    GuestBoardTailAndDemandBoards: array[0..607] of Byte;
    LandTileCount: Word;
  end;
  PInfoBoxRegionView = ^TInfoBoxRegionView;

{$IFDEF PLUS}
procedure ApplyLanBuildingAction(Action: Byte; Position: LongInt);
{$ENDIF}

type
  TInfobox2 = class(TForm)
    Infoimage: TImage;
  private
    UseStoredScreenPosition: Byte;
    RowVisibilityMasks: PInfoBoxRowMaskTable;
    TextRows: PInfoBoxTextRowLayouts;
    WidthRef, HeightRef: PIntegerValue;
    TextPairs: PInfoBoxRowTextPairs;
    TextAlignments: PInfoBoxTextAlignments;
    Labels: PInfoBoxTerrainLabels;
    LayoutHeight, LayoutWidth: Integer;
    Kind, MaxTerrainCornerHeight, BaseTerrainKind: Byte;
    DisplayMode: ShortInt;
    DistanceLookupValue, Condition: Byte;
    Money, UnitValue: LongInt;
    CountOrPercent: SmallInt;
    ValueRatioScore: Byte;
    Placement: PInfoBoxPlacementView;
    Building: PInfoBoxBuildingView;
    Region: PInfoBoxRegionView;
    Bitmaps: array[0..8] of Graphics.TBitmap;
  public
    SelectedPoint: TInfoBoxMapPoint;
    InfoBoxActive: Byte;
    procedure DrawInfoBoxTextRow(RowIndex: ShortInt);
    procedure DrawInfoBoxReleasedButton(ButtonIndex: ShortInt);
    procedure DrawInfoBoxPressedButton(ButtonIndex: ShortInt);
    procedure PlaceInfoBoxButton(ButtonIndex: ShortInt);
    procedure DrawInfoGroupHeader(Group: ShortInt);
    procedure DrawInfoGroupFooter(Group: ShortInt);
    procedure DrawInfoGroup(Group: ShortInt);
    procedure LoadInfoBoxData;
    procedure InitializeInfoBoxEntryBitmaps;
    procedure UpdateInfoBoxDescriptor;
    procedure DrawVisibleInfoBoxSections;
    procedure RedrawInfoBox;
{$IFDEF PLUS}
    procedure RefreshLanInfoBox;
{$ENDIF}
    procedure PositionAndShowInfoBox(AnchorX, AnchorY: Integer; MapPoint: LongInt);
    procedure ShowAtStoredPosition;
    procedure ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt);
    procedure HideInfoBox;
    procedure InitializeInfoBox;
    procedure FreeInfoBoxResources;
    procedure DispatchInfoBoxAction(Action: ShortInt);
  published
    procedure InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANCMD, LANPLAY, PLUSVIEW, PLUSTEXT, {$ENDIF}
  WINPROCS, WINTYPES, SCHIRM, ENDE, TIMEEVNT, GFX, GAMELOAD, DATMENU, MONITOR, WAVEFX, SCHLUSS,
  WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, TIMEEVNT, SCHIRM, ENDE, GFX, DATMENU, MONITOR, SCHLUSS, WORLDOBJ,
  UBERMENU, SOUND, WAVEFX, MAP;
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
  LeadingTextPairIndex = 0;
  TrailingTextPairIndex = 1;
  InfoBoxTextAlignmentBytes = SizeOf(TInfoBoxTextAlignments);
  InfoBoxTerrainLabelBytes = SizeOf(TInfoBoxTerrainLabels);
  InfoBoxButtonBitmapIndex = 0;
  InfoBoxButtonPressedBitmapIndex = 1;
  InfoBoxDecreaseBitmapIndex = 2;
  InfoBoxDecreasePressedBitmapIndex = 3;
  InfoBoxIncreaseBitmapIndex = 4;
  InfoBoxIncreasePressedBitmapIndex = 5;
  InfoBoxSecondaryButtonBitmapIndex = 6;
  InfoBoxSecondaryButtonPressedBitmapIndex = 7;
  InfoBoxBackgroundBitmapIndex = 8;
  InfoBoxCursorGap = 10;
  InfoBoxCursorClearance = 20;
  LastInfoBoxButtonIndex = 8;
  LastInfoBoxGroupIndex = 7;
  LastInfoBoxModeIndex = 14;
  LastInfoBoxRowIndex = 16;
  InfoBoxRowTitle = 0;
  InfoBoxRowTerrainOrSite = 1;
  InfoBoxRowOwner = 3;
  InfoBoxRowValue = 4;
  InfoBoxRowMaintenance = 5;
  InfoBoxRowOccupancy = 6;
  InfoBoxRowCapacityPercent = 7;
  InfoBoxRowFee = 8;
  InfoBoxRowCategoryPrice = 9;
  InfoBoxRowCondition = 10;
  InfoBoxRowConstructionTime = 11;
  InfoBoxRowElevation = 12;
  InfoBoxRowRegionScore = 14;
  InfoBoxRowRegionGuests = 15;
  InfoBoxRowRegionLandTiles = 16;
  InfoBoxModeRoadOrBridge = 11;
  InfoBoxModeTerrain = 12;
  InfoBoxModeRegion = 14;
  InfoBoxGroupFee = 1;
  InfoBoxGroupPrice = 2;
  InfoBoxGroupClose = 7;
  InfoBoxActionRepair = 0;
  InfoBoxActionDecreasePrice = 1;
  InfoBoxActionIncreasePrice = 2;
  InfoBoxActionSpeedupConstruction = 3;
  InfoBoxActionAuctionBuilding = 4;
  InfoBoxActionClose1 = 5;
  InfoBoxActionClose2 = 6;
  InfoBoxActionShowRegion = 7;
  InfoBoxActionOpenMenu = 8;
{$IFDEF PLUS}
  UntrackedBuildingInfoMode = -1;

procedure DrawBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer;
  RefreshAfterDraw: Byte; TextAlignment: Word; Text: string);
begin
  GFX.DrawSingleLineBitmapText(Image, FontIndex, Left, Top, Width, RefreshAfterDraw, TextAlignment, Text);
end;
{$ENDIF}

type
  TInfoBoxGroupButtonFlags = TInfoBoxGroupButtonMaskTable;
  PInfoBoxGroupButtonFlags = ^TInfoBoxGroupButtonFlags;
  TInfoBoxModeGroupFlags = TInfoBoxModeGroupMaskTable;
  PInfoBoxModeGroupFlags = ^TInfoBoxModeGroupFlags;
  TInfoBoxTableView = packed record
    GroupLayouts: PInfoGroupLayouts;
    Buttons: PInfoBoxButtonTable;
    GroupButtonMasks: PInfoBoxGroupButtonFlags;
    ModeGroupMasks: PInfoBoxModeGroupFlags;
    CategoryNames: PInfoBoxCategoryTable;
  end;

var
  InfoTables: TInfoBoxTableView absolute MAP.InfoBoxTables;
  BytePlacementRules: GFX.PByteIndexedPlacementRules absolute MAP.BuildingAttributesPtr;
  PlacementRules: GFX.PPlacementTileRuleTable absolute MAP.BuildingAttributesPtr;
  ByteBuildingPrices: GFX.PByteIndexedBuildingPrices absolute MAP.BuildingPricesPtr;
  BuildingPrices: GFX.PBuildingPriceTable absolute MAP.BuildingPricesPtr;

{ ADDRESS: ENGLISH 0x0007014b }
{ ADDRESS: ERWEITERT 0x0007014b }
{ ADDRESS: MAIN 0x0007014b }
procedure TInfobox2.DrawInfoBoxTextRow(RowIndex: ShortInt);
const
  LeadingTextAlignmentColumn = 0;
  TrailingTextAlignmentColumn = 1;
  ValueTextAlignmentColumn = 2;
var
  ValueText: string;
begin
  ValueText := '';
  case RowIndex of
    InfoBoxRowTitle:
{$IFDEF PLUS}
      if Building = nil then
        ValueText := BuildingLongNamesPtr^[Kind]
      else
{$ENDIF}
      case Integer(BytePlacementRules^[Kind].ClassID) of
        0, 1, 2: ValueText := BuildingLongNamesPtr^[Kind] + '   ' + IntToStr(Building^.Age) + '_*';
      else
        ValueText := BuildingLongNamesPtr^[Kind];
      end;
    InfoBoxRowTerrainOrSite:
      if Kind = ConstructionSiteTileKind then
        ValueText := BuildingLongNamesPtr^[Placement^.Kind]
      else
        case BaseTerrainKind of
          WaterTerrainKind:
            if MaxTerrainCornerHeight = 0 then
              ValueText := Labels^[0]
            else
              ValueText := Labels^[1];
          GrassTerrainKind: ValueText := Labels^[2];
          SandTerrainKind: ValueText := Labels^[3];
          GrassSandTerrainKind: ValueText := Labels^[4];
          FirstRoadTerrainKind..FirstGrassRoadTerrainKind - 1: ValueText := Labels^[5];
          FirstGrassRoadTerrainKind..LastGrassRoadTerrainKind: ValueText := Labels^[6];
          LastGrassRoadTerrainKind + 1..FirstRiverBridgeTerrainKind - 1: ValueText := Labels^[7];
          FirstRiverBridgeTerrainKind..LastRiverBridgeTerrainKind, FirstBridgeSpanTerrainKind..LastBridgeSpanTerrainKind:
            ValueText := Labels^[8];
          LastRiverBridgeTerrainKind + 1..LastRiverTerrainKind: ValueText := Labels^[9];
        end;
    2: ;
    InfoBoxRowOwner:
      ValueText := DATEN.TileOwnerDisplayNames[TileOwnerIdMap^[SelectedPoint.TileX,
          SelectedPoint.TileY]];
    InfoBoxRowValue: ValueText := GFX.FormatScaledInteger(Money);
    InfoBoxRowMaintenance: ValueText := GFX.FormatScaledInteger(ByteBuildingPrices^[Kind].MaintenanceCost);
    InfoBoxRowOccupancy:
      ValueText := IntToStr(CountOrPercent) + '/' +
        IntToStr(BytePlacementRules^[Kind].Capacity);
    InfoBoxRowCapacityPercent:
      ValueText :=
        IntToStr(LongInt(CountOrPercent) * BytePlacementRules^[Kind].Capacity div 100) +
        '/' + IntToStr(BytePlacementRules^[Kind].Capacity);
    InfoBoxRowFee: ValueText := GFX.FormatScaledInteger(Building^.Fee div 4);
    InfoBoxRowCategoryPrice:
      with Building^ do
      begin
        ValueText := GFX.FormatScaledHundredths((Price * 100 div 30) div
          BytePlacementRules^[Kind].Capacity);
        TextPairs^[InfoBoxRowCategoryPrice, LeadingTextPairIndex] :=
          InfoTables.CategoryNames^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))];
      end;
    InfoBoxRowCondition: ValueText := IntToStr(Condition * 100 div MAP.FullBuildingCondition);
    InfoBoxRowConstructionTime:
      ValueText := MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionRemainingPrefix] + ' ' +
        IntToStr(Placement^.TicksRemaining) + ' ' +
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionRemainingSuffix];
    InfoBoxRowElevation: ValueText := IntToStr(MaxTerrainCornerHeight * 3);
    InfoBoxRowRegionScore: ValueText := IntToStr(Region^.CompositePercent);
    InfoBoxRowRegionGuests: ValueText := IntToStr(Region^.RegionGuestTotal);
    InfoBoxRowRegionLandTiles: ValueText := IntToStr(Region^.LandTileCount);
  end;
  if TextRows^[RowIndex].LeadingTextRight <> 0 then
    DrawBitmapText(Infoimage, GFX.FontBody,
      TextRows^[RowIndex].LeadingTextLeft, LayoutHeight,
      TextRows^[RowIndex].LeadingTextRight - TextRows^[RowIndex].LeadingTextLeft, 0,
      TextAlignments^[RowIndex, LeadingTextAlignmentColumn], TextPairs^[RowIndex, LeadingTextPairIndex]);
  if TextRows^[RowIndex].ValueTextRight <> 0 then
    DrawBitmapText(Infoimage, GFX.FontBody,
      TextRows^[RowIndex].ValueTextLeft, LayoutHeight,
      TextRows^[RowIndex].ValueTextRight - TextRows^[RowIndex].ValueTextLeft, 0,
      TextAlignments^[RowIndex, ValueTextAlignmentColumn], ValueText);
  if TextRows^[RowIndex].TrailingTextRight <> 0 then
    DrawBitmapText(Infoimage, GFX.FontBody,
      TextRows^[RowIndex].TrailingTextLeft, LayoutHeight,
      TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft, 0,
      TextAlignments^[RowIndex, TrailingTextAlignmentColumn], TextPairs^[RowIndex, TrailingTextPairIndex]);
  LayoutHeight := LayoutHeight + TextRows^[RowIndex].HeightAdvance;
  LayoutWidth := GFX.MaxInt32(LayoutWidth, TextRows^[RowIndex].MinimumWindowWidth);
end;

{ ADDRESS: ENGLISH 0x0007098d }
{ ADDRESS: ERWEITERT 0x0007098d }
{ ADDRESS: MAIN 0x0007098d }
procedure TInfobox2.DrawInfoBoxReleasedButton(ButtonIndex: ShortInt);
var
  DestinationDC, SourceDC: HDC;
begin
  with InfoTables.Buttons^[ButtonIndex] do
  begin
{$IFDEF PLUS}
    DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
    DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
    SourceDC := Bitmaps[ReleasedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Infoimage, GFX.FontBody, Left, Top + 2, Width, 0,
      TextAlignCenter, Text);
  end;
end;

{ ADDRESS: ENGLISH 0x00070a44 }
{ ADDRESS: ERWEITERT 0x00070a44 }
{ ADDRESS: MAIN 0x00070a44 }
procedure TInfobox2.DrawInfoBoxPressedButton(ButtonIndex: ShortInt);
var
  DestinationDC, SourceDC: HDC;
begin
  with InfoTables.Buttons^[ButtonIndex] do
  begin
{$IFDEF PLUS}
    DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
    DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
    SourceDC := Bitmaps[PressedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Infoimage, GFX.FontBody, Left + 1, Top + 3, Width, 0,
      TextAlignCenter, Text);
  end;
end;

{ ADDRESS: ENGLISH 0x00070afe }
{ ADDRESS: ERWEITERT 0x00070afe }
{ ADDRESS: MAIN 0x00070afe }
procedure TInfobox2.PlaceInfoBoxButton(ButtonIndex: ShortInt);
begin
  with InfoTables.Buttons^[ButtonIndex] do
  begin
    Top := LayoutHeight;
    Visible := 1;
    Pressed := 0;
  end;
  DrawInfoBoxReleasedButton(ButtonIndex);
end;

{ ADDRESS: ENGLISH 0x00070b40 }
{ ADDRESS: ERWEITERT 0x00070b40 }
{ ADDRESS: MAIN 0x00070b40 }
procedure TInfobox2.DrawInfoGroupHeader(Group: ShortInt);
begin
  if Group = InfoBoxGroupPrice then
    with InfoTables.GroupLayouts^[Group] do
      with Building^ do
        DrawBitmapText(Infoimage, GFX.FontBody, HeaderLeft, LayoutHeight,
          HeaderWidth, 0, TextAlignLeft,
          InfoTables.CategoryNames^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))])
  else
    with InfoTables.GroupLayouts^[Group] do
      DrawBitmapText(Infoimage, GFX.FontBody, HeaderLeft, LayoutHeight,
        HeaderWidth, 0, TextAlignLeft, Text);
end;

{ ADDRESS: ENGLISH 0x00070c00 }
{ ADDRESS: ERWEITERT 0x00070c00 }
{ ADDRESS: MAIN 0x00070c00 }
procedure TInfobox2.DrawInfoGroupFooter(Group: ShortInt);
begin
  with InfoTables.GroupLayouts^[Group] do
    case Group of
      InfoBoxGroupFee:
        DrawBitmapText(Infoimage, GFX.FontBody, FooterLeft, LayoutHeight,
          FooterWidth, 0, TextAlignCenter,
          FormatScaledInteger(Building^.Fee div 4) + ' ' +
            MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
      InfoBoxGroupPrice:
        with Building^ do
          DrawBitmapText(Infoimage, GFX.FontBody, FooterLeft, LayoutHeight,
            FooterWidth, 0, TextAlignCenter,
            FormatScaledHundredths((Price * 100 div 30) div BytePlacementRules^[Kind].Capacity) + ' ' +
              MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
    end;
end;

{ ADDRESS: ENGLISH 0x00070d3a }
{ ADDRESS: ERWEITERT 0x00070d3a }
{ ADDRESS: MAIN 0x00070d3a }
procedure TInfobox2.DrawInfoGroup(Group: ShortInt);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    if (InfoTables.GroupButtonMasks^[Group, ButtonIndex] <> 0)
      {$IFDEF PLUS}and (not LanMatch or (ButtonIndex <> InfoBoxActionAuctionBuilding)){$ENDIF} then
      PlaceInfoBoxButton(ButtonIndex);
  with InfoTables.GroupLayouts^[Group] do
  begin
    if HasHeader <> 0 then
      DrawInfoGroupHeader(Group);
    if HasFooter <> 0 then
      DrawInfoGroupFooter(Group);
    LayoutHeight := LayoutHeight + HeightAdvance;
    LayoutWidth := MaxInt32(LayoutWidth, MinimumWindowWidth);
  end;
end;

{ ADDRESS: ENGLISH 0x00070e13 }
{ ADDRESS: ERWEITERT 0x00070e13 }
{ ADDRESS: MAIN 0x00070e13 }
procedure TInfobox2.LoadInfoBoxData;
type
  TInfoBoxGeometryWords = array[0..16, 0..8] of Integer;
  PInfoBoxGeometryWords = ^TInfoBoxGeometryWords;
const
  LayoutFieldWidth = 5;
  AlignmentKeywordWidth = 5;
  AlignmentFieldStride = 6;
var
  RowIndex, ModeIndex, Column, Pair, AlignmentColumn, LabelIndex, LayoutIndex, ButtonIndex, NameIndex: ShortInt;
  DataFile: TextFile;
  Line: string;
  UnusedFrameWord: Word;
  FlagValue: Integer;
{$IFDEF PLUS}
  MeasuredWidth: Word;
  MaxOverflow: Integer;
{$ENDIF}
begin
  {$I-}
  AssignFile(DataFile, MAP.GameDataDirectory + 'Infobox.dat');
  Reset(DataFile);
  ReadLn(DataFile);
  for ModeIndex := 0 to LastInfoBoxModeIndex do
  begin
    for RowIndex := 0 to LastInfoBoxRowIndex do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        RowVisibilityMasks^[ModeIndex, RowIndex] := 0
      else
        RowVisibilityMasks^[ModeIndex, RowIndex] := 1;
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
  for RowIndex := 0 to LastInfoBoxRowIndex do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt;
    for Column := 0 to 8 do
    begin
      PInfoBoxGeometryWords(TextRows)^[RowIndex, Column] := StrToInt(Copy(Line, 1, LayoutFieldWidth));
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
  WidthRef^ := StrToInt(Copy(Line, 1, LayoutFieldWidth));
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
  HeightRef^ := StrToInt(Copy(Line, 1, LayoutFieldWidth));
  if not Eof(DataFile) then
  begin
    ReadLn(DataFile, Line);
    ReadLn(DataFile, Line);
  end
  else
    Halt;
  for RowIndex := 0 to LastInfoBoxRowIndex do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt;
    for AlignmentColumn := 0 to 2 do
    begin
      if Copy(Line, 1, AlignmentKeywordWidth) = 'cente' then
        TextAlignments^[RowIndex, AlignmentColumn] := TextAlignCenter
      else if Copy(Line, 1, AlignmentKeywordWidth) = ' left' then
        TextAlignments^[RowIndex, AlignmentColumn] := TextAlignLeft
      else
        TextAlignments^[RowIndex, AlignmentColumn] := TextAlignRight;
      Delete(Line, 1, AlignmentFieldStride);
    end;
  end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for LayoutIndex := 0 to LastInfoBoxGroupIndex do
    with InfoTables.GroupLayouts^[LayoutIndex] do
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
  for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    with InfoTables.Buttons^[ButtonIndex] do
    begin
      Read(DataFile, Left);
      Read(DataFile, Width);
      Read(DataFile, Height);
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  for LayoutIndex := 0 to LastInfoBoxGroupIndex do
  begin
    for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        InfoTables.GroupButtonMasks^[LayoutIndex, ButtonIndex] := 0
      else
        InfoTables.GroupButtonMasks^[LayoutIndex, ButtonIndex] := 1;
    end;
    ReadLn(DataFile);
  end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  for ModeIndex := 0 to LastInfoBoxModeIndex do
  begin
    for LayoutIndex := 0 to LastInfoBoxGroupIndex do
    begin
      Read(DataFile, FlagValue);
      if FlagValue = 0 then
        InfoTables.ModeGroupMasks^[ModeIndex, LayoutIndex] := 0
      else
        InfoTables.ModeGroupMasks^[ModeIndex, LayoutIndex] := 1;
    end;
    ReadLn(DataFile);
  end;
  CloseFile(DataFile);
  AssignFile(DataFile, MAP.TextDirectory + 'Infobox.txt');
  Reset(DataFile);
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt;
  for RowIndex := 0 to LastInfoBoxRowIndex do
    for Pair := 0 to 1 do
    begin
      if not Eof(DataFile) then
        ReadLn(DataFile, Line)
      else
        Halt;
      TextPairs^[RowIndex, Pair] := Line;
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
    Labels^[LabelIndex] := Line;
  end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for LayoutIndex := 0 to LastInfoBoxGroupIndex do
    with InfoTables.GroupLayouts^[LayoutIndex] do
    begin
      Read(DataFile, Text);
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    with InfoTables.Buttons^[ButtonIndex] do
    begin
      Read(DataFile, Text);
      ReadLn(DataFile);
    end;
  ReadLn(DataFile);
  ReadLn(DataFile);
  for NameIndex := 0 to 9 do
    ReadLn(DataFile, InfoTables.CategoryNames^[NameIndex]);
  CloseFile(DataFile);
  {$I+}
{$IFDEF PLUS}
  { Widen the trailing unit column uniformly when retail unit strings (e.g. DM/M, m u.NN)
    exceed free-data INFOBOX.DAT's 27px trailing slot, keeping value columns aligned. }
  MaxOverflow := 0;
  for RowIndex := 0 to LastInfoBoxRowIndex do
    if (TextRows^[RowIndex].TrailingTextRight > TextRows^[RowIndex].TrailingTextLeft) and
      (TextPairs^[RowIndex, TrailingTextPairIndex] <> '') then
    begin
      MeasuredWidth := PLUSTEXT.MeasureTextLogicalWidth(TextPairs^[RowIndex, TrailingTextPairIndex], UIScale,
        TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
      if Integer(MeasuredWidth) >
        TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft then
      begin
        if Integer(MeasuredWidth) -
          (TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft) > MaxOverflow then
          MaxOverflow := Integer(MeasuredWidth) -
            (TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft);
      end;
    end;
  if MaxOverflow > 0 then
  begin
    for RowIndex := 0 to LastInfoBoxRowIndex do
      if (TextRows^[RowIndex].TrailingTextRight > TextRows^[RowIndex].TrailingTextLeft) and
        (TextRows^[RowIndex].ValueTextRight > TextRows^[RowIndex].ValueTextLeft) then
      begin
        if TextRows^[RowIndex].ValueTextRight - TextRows^[RowIndex].ValueTextLeft - 36 < MaxOverflow then
          MaxOverflow := TextRows^[RowIndex].ValueTextRight - TextRows^[RowIndex].ValueTextLeft - 36;
      end;
    if MaxOverflow > 0 then
      for RowIndex := 0 to LastInfoBoxRowIndex do
        if (TextRows^[RowIndex].TrailingTextRight > TextRows^[RowIndex].TrailingTextLeft) and
          (TextRows^[RowIndex].ValueTextRight > TextRows^[RowIndex].ValueTextLeft) then
        begin
          Dec(TextRows^[RowIndex].TrailingTextLeft, MaxOverflow);
          Dec(TextRows^[RowIndex].ValueTextRight, MaxOverflow);
        end;
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000717f3 }
{ ADDRESS: ERWEITERT 0x000717f3 }
{ ADDRESS: MAIN 0x000717f3 }
procedure TInfobox2.InitializeInfoBoxEntryBitmaps;
begin
  with InfoTables.Buttons^[InfoBoxActionRepair] do
  begin
    ReleasedBitmapIndex := InfoBoxButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxButtonPressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionDecreasePrice] do
  begin
    ReleasedBitmapIndex := InfoBoxDecreaseBitmapIndex;
    PressedBitmapIndex := InfoBoxDecreasePressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionIncreasePrice] do
  begin
    ReleasedBitmapIndex := InfoBoxIncreaseBitmapIndex;
    PressedBitmapIndex := InfoBoxIncreasePressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionSpeedupConstruction] do
  begin
    ReleasedBitmapIndex := InfoBoxButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxButtonPressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionAuctionBuilding] do
  begin
    ReleasedBitmapIndex := InfoBoxButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxButtonPressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionClose1] do
  begin
    ReleasedBitmapIndex := InfoBoxSecondaryButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxSecondaryButtonPressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionClose2] do
  begin
    ReleasedBitmapIndex := InfoBoxSecondaryButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxSecondaryButtonPressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionShowRegion] do
  begin
    ReleasedBitmapIndex := InfoBoxSecondaryButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxSecondaryButtonPressedBitmapIndex;
  end;
  with InfoTables.Buttons^[InfoBoxActionOpenMenu] do
  begin
    ReleasedBitmapIndex := InfoBoxSecondaryButtonBitmapIndex;
    PressedBitmapIndex := InfoBoxSecondaryButtonPressedBitmapIndex;
  end;
end;

{ ADDRESS: ENGLISH 0x00071899 }
{ ADDRESS: ERWEITERT 0x00071899 }
{ ADDRESS: MAIN 0x00071899 }
procedure TInfobox2.UpdateInfoBoxDescriptor;
begin
  if IsValidPackedMapPoint(SelectedPoint.PackedValue) then
  begin
    if (UseStoredScreenPosition <> 0) and
      (GetRegionIdAtCell(SelectedPoint.TileX, SelectedPoint.TileY) <> 0) then
    begin
      Region := PInfoBoxRegionView(FindRegionById(GetRegionIdAtCell(SelectedPoint.TileX,
        SelectedPoint.TileY)));
      DisplayMode := InfoBoxModeRegion;
    end
    else
    begin
      Kind := StructureTileKindMap^[SelectedPoint.TileX, SelectedPoint.TileY];
      BaseTerrainKind := TerrainBaseKindMap^[SelectedPoint.TileX, SelectedPoint.TileY];
      MaxTerrainCornerHeight := GetMaxCellHeight(SelectedPoint.TileX, SelectedPoint.TileY);
      if Kind in TerrainDisplayStructureKinds then
      begin
        if ((BaseTerrainKind >= FirstRoadTerrainKind) and
          (BaseTerrainKind <= LastRiverBridgeTerrainKind)) or
          ((BaseTerrainKind >= FirstBridgeSpanTerrainKind) and
            (BaseTerrainKind <= LastBridgeSpanTerrainKind)) then
          DisplayMode := InfoBoxModeRoadOrBridge
        else
          DisplayMode := InfoBoxModeTerrain;
      end
      else
      begin
        { The rule and mode tables are indexed unchecked, as in the native code; their extents are not recovered. }
        DisplayMode := SCHIRM.InfoBoxModeLookup.ByBuildingClass[
          PlacementRules^[Kind].ClassID];
        if Kind <> ConstructionSiteTileKind then
        begin
{$IFDEF PLUS}
          Building := PInfoBoxBuildingView(FindClassifiedNodeAtPoint(SelectedPoint.TileY,
            SelectedPoint.TileX));
          if Building = nil then
          begin
            DisplayMode := UntrackedBuildingInfoMode;
            Exit;
          end;
{$ENDIF}
          QueryClassifiedNodeValues(SelectedPoint.TileY, SelectedPoint.TileX, Condition,
            Money, UnitValue, CountOrPercent, DistanceLookupValue, ValueRatioScore);
{$IFNDEF PLUS}
          Building := PInfoBoxBuildingView(FindClassifiedNodeAtPoint(SelectedPoint.TileY,
            SelectedPoint.TileX));
{$ENDIF}
        end
        else
          Placement := PInfoBoxPlacementView(FindPlacementContainingPoint(SelectedPoint.TileY,
            SelectedPoint.TileX));
      end;
    end;
  end
  else
  begin
    DisplayMode := InfoBoxModeTerrain;
    BaseTerrainKind := WaterTerrainKind;
    MaxTerrainCornerHeight := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00071a75 }
{ ADDRESS: ERWEITERT 0x00071a75 }
{ ADDRESS: MAIN 0x00071a75 }
procedure TInfobox2.DrawVisibleInfoBoxSections;
var
  RowIndex, GroupIndex, ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    InfoTables.Buttons^[ButtonIndex].Visible := 0;
{$IFDEF PLUS}
  if DisplayMode = UntrackedBuildingInfoMode then
  begin
    DrawInfoBoxTextRow(InfoBoxRowTitle);
    if MAP.WindowUiState.InfoBoxLatched <> 0 then
      DrawInfoGroup(InfoBoxGroupClose);
    Exit;
  end;
{$ENDIF}
  for RowIndex := 0 to LastInfoBoxRowIndex do
    if RowVisibilityMasks^[DisplayMode, RowIndex] <> 0 then
      DrawInfoBoxTextRow(RowIndex);
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    if IsValidPackedMapPoint(SelectedPoint.PackedValue) then
    begin
      if {$IFDEF PLUS}
        ((TileOwnerIdMap^[SelectedPoint.TileX, SelectedPoint.TileY] = 0) or
          (TileOwnerIdMap^[SelectedPoint.TileX, SelectedPoint.TileY] = ActiveCompany)) and
{$ELSE}
        (TileOwnerIdMap^[SelectedPoint.TileX, SelectedPoint.TileY] <= 1) and
{$ENDIF}
        (TerrainBaseKindMap^[SelectedPoint.TileX, SelectedPoint.TileY] <> WaterTerrainKind) then
      begin
        for GroupIndex := 0 to LastInfoBoxGroupIndex do
          if InfoTables.ModeGroupMasks^[DisplayMode, GroupIndex] <> 0 then
            DrawInfoGroup(GroupIndex);
      end
      else
        DrawInfoGroup(InfoBoxGroupClose);
    end
    else
      DrawInfoGroup(InfoBoxGroupClose);
end;

{ ADDRESS: ENGLISH 0x00071b92 }
{ ADDRESS: ERWEITERT 0x00071b92 }
{ ADDRESS: MAIN 0x00071b92 }
procedure TInfobox2.RedrawInfoBox;
var
  DestinationDC, SourceDC: HDC;
begin
  SourceDC := Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
  DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, 0, 0, WidthRef^, HeightRef^, SourceDC, 0, 0, SRCCOPY);
  UpdateInfoBoxDescriptor;
  LayoutWidth := 0;
  LayoutHeight := 3;
  DrawVisibleInfoBoxSections;
  LayoutHeight := LayoutHeight + 2;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
  DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
  SourceDC := Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
{$IFDEF PLUS}
  { Free-data INFOBOX.BMP places its 2px right border (white + dark) at x=285..286;
    retail INFOBOX.BMP places its 3px bevel at x=283..285 (x=285 is black). }
  if (GetPixel(SourceDC, 285, 30) = clWhite) and (GetPixel(SourceDC, 286, 30) <> clWhite) then
  begin
    WinProcs.BitBlt(DestinationDC, 0, LayoutHeight - 3, LayoutWidth, 3, SourceDC, 0, 203, SRCCOPY);
    WinProcs.BitBlt(DestinationDC, LayoutWidth - 2, 0, 2, LayoutHeight - 1, SourceDC, 285, 0, SRCCOPY);
  end
  else
  begin
    WinProcs.BitBlt(DestinationDC, LayoutWidth - 3, 0, 4, LayoutHeight, SourceDC, 283, 0, SRCCOPY);
    WinProcs.BitBlt(DestinationDC, 0, LayoutHeight - 3, LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
  end;
  if LanGuest then Infoimage.Invalidate else
    Infoimage.Refresh;
{$ELSE}
  WinProcs.BitBlt(DestinationDC, LayoutWidth - 3, 0, 4, LayoutHeight, SourceDC, 283, 0, SRCCOPY);
  WinProcs.BitBlt(DestinationDC, 0, LayoutHeight - 3, LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
  Infoimage.Refresh;
{$ENDIF}
end;

{$IFDEF PLUS}
procedure TInfobox2.RefreshLanInfoBox;
begin
  { Snapshot replacement invalidates node pointers. Retain the popup's selection and position. }
  Placement := nil;
  Building := nil;
  Region := nil;
  Infoimage.Width := WidthRef^;
  Infoimage.Height := HeightRef^;
  if UIScale > 1 then Infoimage.Picture.Graphic := nil;
  PrepareScaledBitmap(Infoimage);
  RedrawInfoBox;
  Infoimage.Width := LayoutWidth;
  Infoimage.Height := LayoutHeight;
  PrepareScaledBitmap(Infoimage);
  ScaleImage(Infoimage);
  SetBounds(Left, Top, Infoimage.Width, Infoimage.Height);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00071ccf }
{ ADDRESS: ERWEITERT 0x00071ccf }
{ ADDRESS: MAIN 0x00071ccf }
procedure TInfobox2.PositionAndShowInfoBox(AnchorX, AnchorY: Integer; MapPoint: LongInt);
begin
  InfoBoxActive := 1;
  SelectedPoint.PackedValue := MapPoint;
  Height := 0;
  Infoimage.Top := 0;
  Infoimage.Left := 0;
  Infoimage.Width := WidthRef^;
  Infoimage.Height := HeightRef^;
{$IFDEF PLUS}
  if UIScale > 1 then Infoimage.Picture.Graphic := nil;
  PrepareScaledBitmap(Infoimage);
{$ENDIF}
  RedrawInfoBox;
  Width := LayoutWidth;
  Infoimage.Width := LayoutWidth;
  Infoimage.Height := LayoutHeight;
{$IFDEF PLUS}
  PrepareScaledBitmap(Infoimage);
  ScaleImage(Infoimage);
  Width := Infoimage.Width;
  LayoutWidth := LayoutWidth * UIScale;
  LayoutHeight := LayoutHeight * UIScale;
{$ENDIF}
  if UseStoredScreenPosition <> 0 then
  begin
    Left := AnchorX;
    Top := AnchorY;
  end
  else
  begin
    if AnchorX + InfoBoxCursorClearance + LayoutWidth <
        TForm(MainScreenFormPtr).ClientWidth then
      Left := AnchorX + InfoBoxCursorGap + TForm(MainScreenFormPtr).Left
    else
      Left := AnchorX - InfoBoxCursorGap - LayoutWidth +
        TForm(MainScreenFormPtr).Left;
    if AnchorY + InfoBoxCursorClearance + LayoutHeight <
        TForm(MainScreenFormPtr).ClientHeight then
      Top := AnchorY + InfoBoxCursorGap + TForm(MainScreenFormPtr).Top
    else
      Top := AnchorY - InfoBoxCursorGap - LayoutHeight +
        TForm(MainScreenFormPtr).Top;
  end;
  BringToFront;
  Height := LayoutHeight;
end;

{ ADDRESS: ENGLISH 0x00071e83 }
{ ADDRESS: ERWEITERT 0x00071e83 }
{ ADDRESS: MAIN 0x00071e83 }
procedure TInfobox2.ShowAtStoredPosition;
begin
  UseStoredScreenPosition := 1;
  PositionAndShowInfoBox(Left, Top, SelectedPoint.PackedValue);
end;

{ ADDRESS: ENGLISH 0x00071eac }
{ ADDRESS: ERWEITERT 0x00071eac }
{ ADDRESS: MAIN 0x00071eac }
procedure TInfobox2.ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt);
begin
  UseStoredScreenPosition := 0;
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    SaveAndDisableOtherWindows(DATEN.WindowIndexInfoBox);
  PositionAndShowInfoBox(AnchorX, AnchorY, MapPoint);
end;

{ ADDRESS: ENGLISH 0x00071ee0 }
{ ADDRESS: ERWEITERT 0x00071ee0 }
{ ADDRESS: MAIN 0x00071ee0 }
procedure TInfobox2.HideInfoBox;
begin
  Height := 0;
  InfoBoxActive := 0;
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    RestoreWindowEnabledStates;
  TForm(MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: ENGLISH 0x00071f69 }
{ ADDRESS: ERWEITERT 0x00071f69 }
{ ADDRESS: MAIN 0x00071f69 }
procedure TInfobox2.InitializeInfoBox;
begin
  Bitmaps[InfoBoxBackgroundBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxButtonBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxButtonPressedBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxDecreaseBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxDecreasePressedBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxIncreaseBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxIncreasePressedBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxSecondaryButtonBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxSecondaryButtonPressedBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxBackgroundBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'Infobox.bmp');
  Bitmaps[InfoBoxButtonBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBButton.bmp');
  Bitmaps[InfoBoxButtonPressedBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBButpre.bmp');
  Bitmaps[InfoBoxDecreaseBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBBlnk.bmp');
  Bitmaps[InfoBoxDecreasePressedBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBBlnkpr.bmp');
  Bitmaps[InfoBoxIncreaseBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBBrts.bmp');
  Bitmaps[InfoBoxIncreasePressedBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBBrtspr.bmp');
  Bitmaps[InfoBoxSecondaryButtonBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBButton.bmp');
  Bitmaps[InfoBoxSecondaryButtonPressedBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'IBButpre.bmp');
  GetMem(MAP.InfoBoxTables.GroupLayouts, InfoBoxGroupLayoutBytes);
  GetMem(MAP.InfoBoxTables.Buttons, InfoBoxButtonBytes);
  GetMem(MAP.InfoBoxTables.GroupButtonMasks, InfoBoxGroupButtonMaskBytes);
  GetMem(MAP.InfoBoxTables.ModeGroupMasks, InfoBoxModeGroupMaskBytes);
  GetMem(RowVisibilityMasks, InfoBoxRowVisibilityBytes);
  GetMem(TextRows, InfoBoxTextRowBytes);
  GetMem(WidthRef, InfoBoxDimensionBytes);
  GetMem(HeightRef, InfoBoxDimensionBytes);
  GetMem(TextPairs, InfoBoxTextPairBytes);
  GetMem(TextAlignments, InfoBoxTextAlignmentBytes);
  GetMem(Labels, InfoBoxTerrainLabelBytes);
  GetMem(MAP.InfoBoxTables.CategoryNames, InfoBoxCategoryNameBytes);
  LoadInfoBoxData;
  InitializeInfoBoxEntryBitmaps;
  Height := 0;
  InfoBoxActive := 0;
  Show;
end;

{ ADDRESS: ENGLISH 0x00072302 }
{ ADDRESS: ERWEITERT 0x00072302 }
{ ADDRESS: MAIN 0x00072302 }
procedure TInfobox2.FreeInfoBoxResources;
begin
  Hide;
  FreeMem(RowVisibilityMasks, InfoBoxRowVisibilityBytes);
  FreeMem(TextRows, InfoBoxTextRowBytes);
  FreeMem(WidthRef, InfoBoxDimensionBytes);
  FreeMem(HeightRef, InfoBoxDimensionBytes);
  FreeMem(TextPairs, InfoBoxTextPairBytes);
  FreeMem(TextAlignments, InfoBoxTextAlignmentBytes);
  FreeMem(Labels, InfoBoxTerrainLabelBytes);
  FreeMem(MAP.InfoBoxTables.GroupLayouts, InfoBoxGroupLayoutBytes);
  FreeMem(MAP.InfoBoxTables.Buttons, InfoBoxButtonBytes);
  FreeMem(MAP.InfoBoxTables.GroupButtonMasks, InfoBoxGroupButtonMaskBytes);
  FreeMem(MAP.InfoBoxTables.ModeGroupMasks, InfoBoxModeGroupMaskBytes);
  FreeMem(MAP.InfoBoxTables.CategoryNames, InfoBoxCategoryNameBytes);
  Bitmaps[InfoBoxBackgroundBitmapIndex].Free;
  Bitmaps[InfoBoxButtonBitmapIndex].Free;
  Bitmaps[InfoBoxButtonPressedBitmapIndex].Free;
  Bitmaps[InfoBoxDecreaseBitmapIndex].Free;
  Bitmaps[InfoBoxDecreasePressedBitmapIndex].Free;
  Bitmaps[InfoBoxIncreaseBitmapIndex].Free;
  Bitmaps[InfoBoxIncreasePressedBitmapIndex].Free;
  Bitmaps[InfoBoxSecondaryButtonBitmapIndex].Free;
  Bitmaps[InfoBoxSecondaryButtonPressedBitmapIndex].Free;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00072478 }
{ ADDRESS: ERWEITERT 0x00072478 }
{ ADDRESS: MAIN 0x00072478 }
function PointInInfoBoxButton(X, Y: Integer; ButtonIndex: ShortInt): Boolean;
begin
  with InfoTables.Buttons^[ButtonIndex] do
    if (Left <= X) and (Top <= Y) and (Left + Width >= X) and (Top + Height >= Y) then
      PointInInfoBoxButton := True
    else
      PointInInfoBoxButton := False;
end;
{$F+}

{$IFDEF PLUS}
procedure ApplyLanBuildingAction(Action: Byte; Position: LongInt);
var
  Point: GFX.TMapPoint absolute Position;
  Building: PInfoBoxBuildingView;
  Placement: Pointer;
begin
  if not IsValidPackedMapPoint(Position) then Exit;
  if MAP.TileOwnerIdMap^[Point.X, Point.Y] <> ActiveCompany then Exit;
  if Action = InfoBoxActionSpeedupConstruction then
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
      InfoBoxActionRepair: DATEN.RepairBuilding(Building, ActiveCompany);
      InfoBoxActionDecreasePrice: if DATEN.ClassCategories[PlacementRules^[Kind].ClassID] = 0 then
           Fee := DATEN.StepFeeDown(Fee)
         else
           Price := DATEN.StepPriceDown(Price);
      InfoBoxActionIncreasePrice: if DATEN.ClassCategories[PlacementRules^[Kind].ClassID] = 0 then
           Fee := DATEN.StepFeeUp(Fee)
         else
           Price := DATEN.StepPriceUp(Price, Kind);
    end;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000724d6 }
{ ADDRESS: ERWEITERT 0x000724d6 }
{ ADDRESS: MAIN 0x000724d6 }
procedure TInfobox2.DispatchInfoBoxAction(Action: ShortInt);
var
  UnusedFrameBytes: array[0..7] of Byte;
begin
{$IFDEF PLUS}
  if LanMatch then
  begin
    if Action = InfoBoxActionAuctionBuilding then Exit;
    if (Action >= InfoBoxActionRepair) and (Action <= InfoBoxActionSpeedupConstruction) then
    begin
      if LANPLAY.IsGuest then LANCMD.QueueBuildingAction(Action, SelectedPoint.PackedValue)
      else ApplyLanBuildingAction(Action, SelectedPoint.PackedValue);
      RedrawInfoBox;
      Exit;
    end;
  end;
{$ENDIF}
  case Action of
    InfoBoxActionRepair:
      begin
        DATEN.RepairBuilding(Building, ActiveCompany);
        RedrawInfoBox;
      end;
    InfoBoxActionDecreasePrice:
      begin
        if DATEN.ClassCategories[BytePlacementRules^[Building^.Kind].ClassID] = 0 then
          with Building^ do Fee := DATEN.StepFeeDown(Fee)
        else
          with Building^ do Price := DATEN.StepPriceDown(Price);
        RedrawInfoBox;
      end;
    InfoBoxActionIncreasePrice:
      begin
        if DATEN.ClassCategories[BytePlacementRules^[Building^.Kind].ClassID] = 0 then
          with Building^ do Fee := DATEN.StepFeeUp(Fee)
        else
          with Building^ do Price := DATEN.StepPriceUp(Price, Kind);
        RedrawInfoBox;
      end;
    InfoBoxActionAuctionBuilding:
      with Building^ do
        if MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].ElapsedTicks = 0 then
        begin
          if BuildingPrices^[Self.Kind].BasePrice <= 10 then
            ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
              BuildingPrices^[Self.Kind].RevenueRate * 2, 0, TileY, TileX)
          else
            ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
              BuildingPrices^[Self.Kind].BasePrice div 4, 0, TileY, TileX);
          RedrawInfoBox;
        end;
    InfoBoxActionSpeedupConstruction:
      begin
        DATEN.PayForConstructionSpeedup(Placement, ActiveCompany);
        RedrawInfoBox;
      end;
    InfoBoxActionClose1: HideInfoBox;
    InfoBoxActionClose2: HideInfoBox;
    InfoBoxActionShowRegion: ShowAtStoredPosition;
    InfoBoxActionOpenMenu:
      begin
        HideInfoBox;
        UBERMENU.Tumenuform(MAP.MenuFormPtr).ShowMenu;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00072742 }
{ ADDRESS: ERWEITERT 0x00072742 }
{ ADDRESS: MAIN 0x00072742 }
procedure TInfobox2.InfoimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    if (InfoTables.Buttons^[ButtonIndex].Visible <> 0) and
      PointInInfoBoxButton(X, Y, ButtonIndex) then
    begin
      DrawInfoBoxPressedButton(ButtonIndex);
      Infoimage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
      InfoTables.Buttons^[ButtonIndex].Pressed := 1;
    end;
end;

{ ADDRESS: ENGLISH 0x000727b4 }
{ ADDRESS: ERWEITERT 0x000727b4 }
{ ADDRESS: MAIN 0x000727b4 }
procedure TInfobox2.InfoimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to LastInfoBoxButtonIndex do
    if (InfoTables.Buttons^[ButtonIndex].Visible <> 0) and
      (InfoTables.Buttons^[ButtonIndex].Pressed <> 0) then
    begin
      DrawInfoBoxReleasedButton(ButtonIndex);
      Infoimage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInInfoBoxButton(X, Y, ButtonIndex) then
        DispatchInfoBoxAction(ButtonIndex);
      InfoTables.Buttons^[ButtonIndex].Pressed := 0;
    end;
end;

{ ADDRESS: ENGLISH 0x0007284b }
{ ADDRESS: ERWEITERT 0x0007284b }
{ ADDRESS: MAIN 0x0007284b }
procedure TInfobox2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  RawShift: Byte absolute Shift;
begin
  if TFernseher(MAP.MonitorFormPtr).Visible then
    TFernseher(MAP.MonitorFormPtr).FormKeyDown(Sender, Key, Shift)
  else if (RawShift = 0) or (RawShift = 1) then
    case Key of
      VK_RETURN, VK_ESCAPE: HideInfoBox;
    end
  else if RawShift = 2 then
    if Key = VK_F4 then
    begin
      Key := MAP.KeyConsumed;
      HideInfoBox;
    end;
end;
end.
