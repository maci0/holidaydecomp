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

{$IFDEF MULTIPLAYER}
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
{$IFDEF MULTIPLAYER}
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

{ ADDRESS: MAIN 0x0007014b }
procedure TInfobox2.DrawInfoBoxTextRow(RowIndex: ShortInt);
type
  TInfoBoxDisplayRules = GFX.TByteIndexedPlacementRules;
  PInfoBoxDisplayRules = ^TInfoBoxDisplayRules;
  TInfoBoxPriceTable = GFX.TByteIndexedBuildingPrices;
  PInfoBoxPriceTable = ^TInfoBoxPriceTable;
  TInfoBoxCategoryNames = TInfoBoxCategoryTable;
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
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
      if Building = nil then
        ValueText := BuildingLongNamesPtr^[Kind]
      else
{$ENDIF}
      case Integer(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].ClassID) of
        0, 1, 2: ValueText := BuildingLongNamesPtr^[Kind] + '   ' + IntToStr(Building^.Age) + '_*';
      else
        ValueText := BuildingLongNamesPtr^[Kind];
      end;
    1:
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
    3:
      ValueText := DATEN.TileOwnerDisplayNames[TileOwnerIdMap^[SelectedPoint.TileX,
          SelectedPoint.TileY]];
    4: ValueText := GFX.FormatScaledInteger(Money);
    5: ValueText := GFX.FormatScaledInteger(PInfoBoxPriceTable(BuildingPricesPtr)^[Kind].MaintenanceCost);
    6:
      ValueText := IntToStr(CountOrPercent) + '/' +
        IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity);
    7:
      ValueText :=
        IntToStr(LongInt(CountOrPercent) * PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity div 100) +
        '/' + IntToStr(PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity);
    8: ValueText := GFX.FormatScaledInteger(Building^.Fee div 4);
    9:
      with Building^ do
      begin
        ValueText := GFX.FormatScaledHundredths((Price * 100 div 30) div
          PInfoBoxDisplayRules(BuildingAttributesPtr)^[Kind].Capacity);
        TextPairs^[9, 0] :=
          PInfoBoxCategoryNames(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))];
      end;
    10: ValueText := IntToStr(Condition * 100 div 127);
    11:
      ValueText := DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[19] + ' ' +
        IntToStr(Placement^.TicksRemaining) + ' ' +
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[20];
    12: ValueText := IntToStr(MaxTerrainCornerHeight * 3);
    14: ValueText := IntToStr(Region^.CompositePercent);
    15: ValueText := IntToStr(Region^.Board1Total);
    16: ValueText := IntToStr(Region^.LandTileCount);
  end;
  if TextRows^[RowIndex].LeadingTextRight <> 0 then
    {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(Infoimage, 9,
      TextRows^[RowIndex].LeadingTextLeft, LayoutHeight,
      TextRows^[RowIndex].LeadingTextRight - TextRows^[RowIndex].LeadingTextLeft, 0,
      TextAlignments^[RowIndex, LeadingTextAlignmentColumn], TextPairs^[RowIndex, 0]);
  if TextRows^[RowIndex].ValueTextRight <> 0 then
    {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(Infoimage, 9,
      TextRows^[RowIndex].ValueTextLeft, LayoutHeight,
      TextRows^[RowIndex].ValueTextRight - TextRows^[RowIndex].ValueTextLeft, 0,
      TextAlignments^[RowIndex, ValueTextAlignmentColumn], ValueText);
  if TextRows^[RowIndex].TrailingTextRight <> 0 then
    {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(Infoimage, 9,
      TextRows^[RowIndex].TrailingTextLeft, LayoutHeight,
      TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft, 0,
      TextAlignments^[RowIndex, TrailingTextAlignmentColumn], TextPairs^[RowIndex, 1]);
  LayoutHeight := LayoutHeight + TextRows^[RowIndex].HeightAdvance;
  LayoutWidth := GFX.MaxInt32(LayoutWidth, TextRows^[RowIndex].MinimumWindowWidth);
end;

{ ADDRESS: MAIN 0x0007098d }
procedure TInfobox2.DrawInfoBoxReleasedButton(ButtonIndex: ShortInt);
var
  DestinationDC, SourceDC: HDC;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
{$IFDEF HD}
    DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
    DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
    SourceDC := Bitmaps[ReleasedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Infoimage, 9, Left, Top + 2, Width, 0,
      TextAlignCenter, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070a44 }
procedure TInfobox2.DrawInfoBoxPressedButton(ButtonIndex: ShortInt);
var
  DestinationDC, SourceDC: HDC;
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
{$IFDEF HD}
    DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
    DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
    SourceDC := Bitmaps[PressedBitmapIndex].Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
    {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Infoimage, 9, Left + 1, Top + 3, Width, 0,
      TextAlignCenter, Text);
  end;
end;

{ ADDRESS: MAIN 0x00070afe }
procedure TInfobox2.PlaceInfoBoxButton(ButtonIndex: ShortInt);
begin
  with PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex] do
  begin
    Top := LayoutHeight;
    Visible := 1;
    Pressed := 0;
  end;
  DrawInfoBoxReleasedButton(ButtonIndex);
end;

{ ADDRESS: MAIN 0x00070b40 }
procedure TInfobox2.DrawInfoGroupHeader(Group: ShortInt);
type
  TInfoBoxCategoryNames = TInfoBoxCategoryTable;
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
begin
  if Group = 2 then
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
      with Building^ do
        {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Infoimage, 9, HeaderLeft, LayoutHeight,
          HeaderWidth, 0, TextAlignLeft,
          PInfoBoxCategoryNames(MAP.InfoBoxTables.CategoryNames)^[ShortInt(DATEN.GetTileStatisticsCategory(Kind))])
  else
    with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
      {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Infoimage, 9, HeaderLeft, LayoutHeight,
        HeaderWidth, 0, TextAlignLeft, Text);
end;

{ ADDRESS: MAIN 0x00070c00 }
procedure TInfobox2.DrawInfoGroupFooter(Group: ShortInt);
type
  TInfoFooterRules = GFX.TByteIndexedPlacementRules;
  PInfoFooterRules = ^TInfoFooterRules;
begin
  with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
    case Group of
      1:
        {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Infoimage, 9, FooterLeft, LayoutHeight,
          FooterWidth, 0, TextAlignCenter,
          FormatScaledInteger(Building^.Fee div 4) + ' ' +
            DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5]);
      2:
        with Building^ do
          {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(Infoimage, 9, FooterLeft, LayoutHeight,
            FooterWidth, 0, TextAlignCenter,
            FormatScaledHundredths((Price * 100 div 30) div PInfoFooterRules(BuildingAttributesPtr)^[Kind].Capacity) + ' ' +
              DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5]);
    end;
end;

type
  TInfoBoxGroupButtonFlags = TInfoBoxGroupButtonMaskTable;
  PInfoBoxGroupButtonFlags = ^TInfoBoxGroupButtonFlags;
  TInfoBoxModeGroupFlags = TInfoBoxModeGroupMaskTable;
  PInfoBoxModeGroupFlags = ^TInfoBoxModeGroupFlags;

{ ADDRESS: MAIN 0x00070d3a }
procedure TInfobox2.DrawInfoGroup(Group: ShortInt);
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 8 do
    if (PInfoBoxGroupButtonFlags(MAP.InfoBoxTables.GroupButtonMasks)^[Group, ButtonIndex] <> 0)
      {$IFDEF MULTIPLAYER}and (not LanMatch or (ButtonIndex <> 4)){$ENDIF} then
      PlaceInfoBoxButton(ButtonIndex);
  with PInfoGroupLayouts(MAP.InfoBoxTables.GroupLayouts)^[Group] do
  begin
    if HasHeader <> 0 then
      DrawInfoGroupHeader(Group);
    if HasFooter <> 0 then
      DrawInfoGroupFooter(Group);
    LayoutHeight := LayoutHeight + HeightAdvance;
    LayoutWidth := MaxInt32(LayoutWidth, MinimumWindowWidth);
  end;
end;

{ ADDRESS: MAIN 0x00070e13 }
procedure TInfobox2.LoadInfoBoxData;
type
  TInfoBoxGeometryWords = array[0..16, 0..8] of Integer;
  PInfoBoxGeometryWords = ^TInfoBoxGeometryWords;
  TInfoBoxCategoryNames = TInfoBoxCategoryTable;
  PInfoBoxCategoryNames = ^TInfoBoxCategoryNames;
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
  for RowIndex := 0 to 16 do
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
  for RowIndex := 0 to 16 do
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
    if (TextRows^[RowIndex].TrailingTextRight > TextRows^[RowIndex].TrailingTextLeft) and
      (TextPairs^[RowIndex, 1] <> '') then
    begin
      UnusedFrameWord := HDTEXT.MeasureTextLogicalWidth(TextPairs^[RowIndex, 1], UIScale,
        TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
      if Integer(UnusedFrameWord) >
        TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft then
      begin
        if Integer(UnusedFrameWord) -
          (TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft) > FlagValue then
          FlagValue := Integer(UnusedFrameWord) -
            (TextRows^[RowIndex].TrailingTextRight - TextRows^[RowIndex].TrailingTextLeft);
      end;
    end;
  if FlagValue > 0 then
  begin
    for RowIndex := 0 to 16 do
      if (TextRows^[RowIndex].TrailingTextRight > TextRows^[RowIndex].TrailingTextLeft) and
        (TextRows^[RowIndex].ValueTextRight > TextRows^[RowIndex].ValueTextLeft) then
      begin
        if TextRows^[RowIndex].ValueTextRight - TextRows^[RowIndex].ValueTextLeft - 36 < FlagValue then
          FlagValue := TextRows^[RowIndex].ValueTextRight - TextRows^[RowIndex].ValueTextLeft - 36;
      end;
    if FlagValue > 0 then
      for RowIndex := 0 to 16 do
        if (TextRows^[RowIndex].TrailingTextRight > TextRows^[RowIndex].TrailingTextLeft) and
          (TextRows^[RowIndex].ValueTextRight > TextRows^[RowIndex].ValueTextLeft) then
        begin
          Dec(TextRows^[RowIndex].TrailingTextLeft, FlagValue);
          Dec(TextRows^[RowIndex].ValueTextRight, FlagValue);
        end;
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000717f3 }
procedure TInfobox2.InitializeInfoBoxEntryBitmaps;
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
procedure TInfobox2.UpdateInfoBoxDescriptor;
begin
  if IsValidPackedMapPoint(SelectedPoint.PackedValue) then
  begin
    if (UseStoredScreenPosition <> 0) and
      (GetRegionIdAtCell(SelectedPoint.TileX, SelectedPoint.TileY) <> 0) then
    begin
      Region := PInfoBoxRegionView(FindRegionById(GetRegionIdAtCell(SelectedPoint.TileX,
        SelectedPoint.TileY)));
      DisplayMode := 14;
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
          DisplayMode := 11
        else
          DisplayMode := 12;
      end
      else
      begin
        { The rule and mode tables are indexed unchecked, as in the native code; their extents are not recovered. }
        DisplayMode := SCHIRM.InfoBoxModeLookup.ByBuildingClass[
          GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID];
        if Kind <> ConstructionSiteTileKind then
        begin
{$IFDEF HD}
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
{$IFNDEF HD}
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
    DisplayMode := 12;
    BaseTerrainKind := WaterTerrainKind;
    MaxTerrainCornerHeight := 0;
  end;
end;

{ ADDRESS: MAIN 0x00071a75 }
procedure TInfobox2.DrawVisibleInfoBoxSections;
var
  RowIndex, GroupIndex, ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 8 do
    PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible := 0;
{$IFDEF HD}
  if DisplayMode = UntrackedBuildingInfoMode then
  begin
    DrawInfoBoxTextRow(0);
    if MAP.WindowUiState.InfoBoxLatched <> 0 then
      DrawInfoGroup(7);
    Exit;
  end;
{$ENDIF}
  for RowIndex := 0 to 16 do
    if RowVisibilityMasks^[DisplayMode, RowIndex] <> 0 then
      DrawInfoBoxTextRow(RowIndex);
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    if IsValidPackedMapPoint(SelectedPoint.PackedValue) then
    begin
      if {$IFDEF MULTIPLAYER}
        ((TileOwnerIdMap^[SelectedPoint.TileX, SelectedPoint.TileY] = 0) or
          (TileOwnerIdMap^[SelectedPoint.TileX, SelectedPoint.TileY] = ActiveCompany)) and
{$ELSE}
        (TileOwnerIdMap^[SelectedPoint.TileX, SelectedPoint.TileY] <= 1) and
{$ENDIF}
        (TerrainBaseKindMap^[SelectedPoint.TileX, SelectedPoint.TileY] <> WaterTerrainKind) then
      begin
        for GroupIndex := 0 to 7 do
          if PInfoBoxModeGroupFlags(MAP.InfoBoxTables.ModeGroupMasks)^[DisplayMode, GroupIndex] <> 0 then
            DrawInfoGroup(GroupIndex);
      end
      else
        DrawInfoGroup(7);
    end
    else
      DrawInfoGroup(7);
end;

{ ADDRESS: MAIN 0x00071b92 }
procedure TInfobox2.RedrawInfoBox;
var
  DestinationDC, SourceDC: HDC;
begin
  SourceDC := Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
{$IFDEF HD}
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
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Infoimage).Handle;
{$ELSE}
  DestinationDC := Infoimage.Canvas.Handle;
{$ENDIF}
  SourceDC := Bitmaps[InfoBoxBackgroundBitmapIndex].Canvas.Handle;
{$IFDEF HD}
  { Free-data INFOBOX.BMP places its 2px right border (white + dark) at x=285..286;
    retail INFOBOX.BMP places its 3px bevel at x=283..285 (x=285 is black). }
  if (GetPixel(SourceDC, 285, 30) = $FFFFFF) and (GetPixel(SourceDC, 286, 30) <> $FFFFFF) then
  begin
    WinProcs.BitBlt(DestinationDC, 0, LayoutHeight - 3, LayoutWidth, 3, SourceDC, 0, 203, SRCCOPY);
    WinProcs.BitBlt(DestinationDC, LayoutWidth - 2, 0, 2, LayoutHeight - 1, SourceDC, 285, 0, SRCCOPY);
  end
  else
  begin
    WinProcs.BitBlt(DestinationDC, LayoutWidth - 3, 0, 4, LayoutHeight, SourceDC, 283, 0, SRCCOPY);
    WinProcs.BitBlt(DestinationDC, 0, LayoutHeight - 3, LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
  end;
{$ELSE}
  WinProcs.BitBlt(DestinationDC, LayoutWidth - 3, 0, 4, LayoutHeight, SourceDC, 283, 0, SRCCOPY);
  WinProcs.BitBlt(DestinationDC, 0, LayoutHeight - 3, LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
{$ENDIF}
{$IFDEF MULTIPLAYER}
  if LanGuest then Infoimage.Invalidate else
{$ENDIF}
    Infoimage.Refresh;
end;

{$IFDEF MULTIPLAYER}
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
{$IFDEF HD}
  if UIScale > 1 then Infoimage.Picture.Graphic := nil;
  PrepareScaledBitmap(Infoimage);
{$ENDIF}
  RedrawInfoBox;
  Width := LayoutWidth;
  Infoimage.Width := LayoutWidth;
  Infoimage.Height := LayoutHeight;
{$IFDEF HD}
  PrepareScaledBitmap(Infoimage);
  ScaleImage(Infoimage);
  Width := Infoimage.Width;
{$ENDIF}
  if UseStoredScreenPosition <> 0 then
  begin
    Left := AnchorX;
    Top := AnchorY;
  end
  else
  begin
    if AnchorX + InfoBoxCursorClearance + LayoutWidth{$IFDEF HD} * UIScale{$ENDIF} <
        TForm(MainScreenFormPtr).ClientWidth then
      Left := AnchorX + InfoBoxCursorGap + TForm(MainScreenFormPtr).Left
    else
      Left := AnchorX - InfoBoxCursorGap - LayoutWidth{$IFDEF HD} * UIScale{$ENDIF} +
        TForm(MainScreenFormPtr).Left;
    if AnchorY + InfoBoxCursorClearance + LayoutHeight{$IFDEF HD} * UIScale{$ENDIF} <
        TForm(MainScreenFormPtr).ClientHeight then
      Top := AnchorY + InfoBoxCursorGap + TForm(MainScreenFormPtr).Top
    else
      Top := AnchorY - InfoBoxCursorGap - LayoutHeight{$IFDEF HD} * UIScale{$ENDIF} +
        TForm(MainScreenFormPtr).Top;
  end;
  BringToFront;
  Height := LayoutHeight{$IFDEF HD} * UIScale{$ENDIF};
end;

{ ADDRESS: MAIN 0x00071e83 }
procedure TInfobox2.ShowAtStoredPosition;
begin
  UseStoredScreenPosition := 1;
  PositionAndShowInfoBox(Left, Top, SelectedPoint.PackedValue);
end;

{ ADDRESS: MAIN 0x00071eac }
procedure TInfobox2.ShowInfoBoxByCursor(AnchorX, AnchorY: Integer; MapPoint: LongInt);
begin
  UseStoredScreenPosition := 0;
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    SaveAndDisableOtherWindows(7);
  PositionAndShowInfoBox(AnchorX, AnchorY, MapPoint);
end;

{ ADDRESS: MAIN 0x00071ee0 }
procedure TInfobox2.HideInfoBox;
begin
  Height := 0;
  InfoBoxActive := 0;
  if MAP.WindowUiState.InfoBoxLatched <> 0 then
    RestoreWindowEnabledStates;
  TForm(MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00071f69 }
procedure TInfobox2.InitializeInfoBox;
begin
  Bitmaps[InfoBoxBackgroundBitmapIndex] := Graphics.TBitmap.Create;
  Bitmaps[0] := Graphics.TBitmap.Create;
  Bitmaps[1] := Graphics.TBitmap.Create;
  Bitmaps[2] := Graphics.TBitmap.Create;
  Bitmaps[3] := Graphics.TBitmap.Create;
  Bitmaps[4] := Graphics.TBitmap.Create;
  Bitmaps[5] := Graphics.TBitmap.Create;
  Bitmaps[6] := Graphics.TBitmap.Create;
  Bitmaps[7] := Graphics.TBitmap.Create;
  Bitmaps[InfoBoxBackgroundBitmapIndex].LoadFromFile(MAP.BitmapDirectory + 'Infobox.bmp');
  Bitmaps[0].LoadFromFile(MAP.BitmapDirectory + 'IBButton.bmp');
  Bitmaps[1].LoadFromFile(MAP.BitmapDirectory + 'IBButpre.bmp');
  Bitmaps[2].LoadFromFile(MAP.BitmapDirectory + 'IBBlnk.bmp');
  Bitmaps[3].LoadFromFile(MAP.BitmapDirectory + 'IBBlnkpr.bmp');
  Bitmaps[4].LoadFromFile(MAP.BitmapDirectory + 'IBBrts.bmp');
  Bitmaps[5].LoadFromFile(MAP.BitmapDirectory + 'IBBrtspr.bmp');
  Bitmaps[6].LoadFromFile(MAP.BitmapDirectory + 'IBButton.bmp');
  Bitmaps[7].LoadFromFile(MAP.BitmapDirectory + 'IBButpre.bmp');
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
  Bitmaps[0].Free;
  Bitmaps[1].Free;
  Bitmaps[2].Free;
  Bitmaps[3].Free;
  Bitmaps[4].Free;
  Bitmaps[5].Free;
  Bitmaps[6].Free;
  Bitmaps[7].Free;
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
procedure TInfobox2.DispatchInfoBoxAction(Action: ShortInt);
type
  TInfoBoxActionRules = GFX.TByteIndexedPlacementRules;
  PInfoBoxActionRules = ^TInfoBoxActionRules;
var
  UnusedFrameBytes: array[0..7] of Byte;
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then
  begin
    if Action = 4 then Exit;
    if (Action >= 0) and (Action <= 3) then
    begin
      if LANPLAY.IsGuest then LANCMD.QueueBuildingAction(Action, SelectedPoint.PackedValue)
      else ApplyLanBuildingAction(Action, SelectedPoint.PackedValue);
      RedrawInfoBox;
      Exit;
    end;
  end;
{$ENDIF}
  case Action of
    0:
      begin
        DATEN.RepairBuilding(Building, ActiveCompany);
        RedrawInfoBox;
      end;
    1:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[Building^.Kind].ClassID] = 0 then
          with Building^ do Fee := DATEN.StepFeeDown(Fee)
        else
          with Building^ do Price := DATEN.StepPriceDown(Price);
        RedrawInfoBox;
      end;
    2:
      begin
        if DATEN.ClassCategories[PInfoBoxActionRules(BuildingAttributesPtr)^[Building^.Kind].ClassID] = 0 then
          with Building^ do Fee := DATEN.StepFeeUp(Fee)
        else
          with Building^ do Price := DATEN.StepPriceUp(Price, Kind);
        RedrawInfoBox;
      end;
    4:
      with Building^ do
        if MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].ElapsedTicks = 0 then
        begin
          if GFX.PBuildingPriceTable(BuildingPricesPtr)^[Self.Kind].BasePrice <= 10 then
            {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
              GFX.PBuildingPriceTable(BuildingPricesPtr)^[Self.Kind].RevenueRate * 2, 0, TileY, TileX)
          else
            {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.BuildingAuctionEventIndex, 1, 0,
              GFX.PBuildingPriceTable(BuildingPricesPtr)^[Self.Kind].BasePrice div 4, 0, TileY, TileX);
          RedrawInfoBox;
        end;
    3:
      begin
        DATEN.PayForConstructionSpeedup(Placement, ActiveCompany);
        RedrawInfoBox;
      end;
    5: HideInfoBox;
    6: HideInfoBox;
    7: ShowAtStoredPosition;
    8:
      begin
        HideInfoBox;
        UBERMENU.Tumenuform(GFX.PPointerSlot(@MAP.MenuWindowOffset)^).ShowMenu;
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
      DrawInfoBoxPressedButton(ButtonIndex);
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
      DrawInfoBoxReleasedButton(ButtonIndex);
      Infoimage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInInfoBoxButton(X, Y, ButtonIndex) then
        DispatchInfoBoxAction(ButtonIndex);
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
      VK_RETURN, VK_ESCAPE: HideInfoBox;
    end
  else if RawShift = 2 then
    if Key = VK_F4 then
    begin
      Key := 255;
      HideInfoBox;
    end;
end;
end.
