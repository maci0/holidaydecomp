unit GFX;
{ Pascal reconstruction of German code segment 6 (16269 bytes).
  Role: calendar, graphics and game resource helpers.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

const
  TextAlignLeft = 0;
  TextAlignCenter = 1;
  TextAlignRight = 2;

type
  PByteValue = ^Byte;
  PBytePointerSlot = ^PByteValue;

  TCoordinateQueue = packed record
    Values: PChar;
    XCoordinates: PChar;
    YCoordinates: PChar;
  end;
  PCoordinateQueue = ^TCoordinateQueue;
  TMonthName = string[15];
  TMonthNameTable = array[1..12] of TMonthName;
  PMonthNameTable = ^TMonthNameTable;
  TStatusMessageTable = array[1..31] of string;
  PStatusMessageTable = ^TStatusMessageTable;
  { The calendar record GetCalendarDay, GetCalendarMonth and GetCalendarYear read: +4 and +5
    are the two Byte counters AdvanceCalendarDay advances, +6 the Word year GetCalendarYear returns. }
  TCalendarFieldsView = packed record
    MonthNamePointerByte0, MonthNamePointerByte1, MonthNamePointerByte2, MonthNamePointerByte3: Byte;
    Day, Month: Byte;
    Year: Word;
  end;
  PCalendarFieldsView = ^TCalendarFieldsView;
  TCoordinateQueuePointers = packed record
    Values, XCoordinates, YCoordinates: Pointer;
  end;
  PCoordinateQueuePointers = ^TCoordinateQueuePointers;
  { NormalizeMapPoint divides by signed words at +6 and +10 (cdq/idiv).
    DARSTELL splits +6 and +8 into bytes in TTileRenderDefinitionView. }
  TMultiTileFootprintView = packed record
    VariantCount, QuarterTurnKind: Word;
    FirstObjectIndex: SmallInt;
    Width, Height: SmallInt;
    VariantSpan, FramePeriod: SmallInt;
    ObjectSheetIndex: Word;
  end;
  TMultiTileFootprintTable = array[0..255] of TMultiTileFootprintView;
  PMultiTileFootprintTable = ^TMultiTileFootprintTable;
  { The two-Word record NormalizeMapPoint writes through its var parameter: same shape
    as MAP's TMapTilePoint, kept local so the interface needs no new uses edge. }
  TMapPoint = packed record
    X: Word;
    Y: Word;
  end;
  { The record GetEarlierCalendarMonthName reads: MonthNames at +0 is loaded with les di and
    indexes a TMonthNameTable, whose 16-byte string[15] entries are what shl ax,4 scales by;
    Day, Month and Year sit at +4/+5/+6 exactly as in TCalendarFieldsView. }
  TCalendarTextView = packed record
    MonthNames: Pointer;
    Day, Month: Byte;
    Year: Word;
  end;
  PCalendarTextView = ^TCalendarTextView;
  PPointerSlot = ^Pointer;
  { Native 16-byte footprint view; signed dimensions at +6 and +8. }
  TFootprintView = TMultiTileFootprintView;
  TFootprintViews = array[0..126] of TFootprintView;
  PFootprintViews = ^TFootprintViews;
  TPlacementBaseScore = packed record
    case Byte of
      0: (Value: SmallInt);
      1: (LowByte, HighByte: Byte);
  end;
  { The 20-byte tile rule record behind MAP.BuildingAttributesPtr:
    127 records, terrain rule at +$E and slope rule at +$10 for the two
    placement checks, and coarse-map scale at +$12. }
  TPlacementTileRuleView = packed record
    InitialCountdown: SmallInt;
    BuildTime: SmallInt;
    Category: Word;
    Capacity: SmallInt;
    BaseScore: TPlacementBaseScore;
    ClassID: Word;
    BuildChoiceExclusionCode: Word;
    TerrainPlacementRule, SlopePlacementRule: Word;
    CoarseMapScalePercent: SmallInt;
  end;
  TPlacementTileRuleTable = array[0..126] of TPlacementTileRuleView;
  PPlacementTileRuleTable = ^TPlacementTileRuleTable;
  { The 16-byte record behind MAP.BuildingPricesPtr: ValidateTilePlacement reads
    the LongInt at +0 into its var parameter Cost, shl ax,4 stride. }
  TBuildingPriceView = packed record
    BasePrice, MaintenanceCost, RevenueRate, InitialRevenueRate: LongInt;
  end;
  TBuildingPriceTable = array[0..126] of TBuildingPriceView;
  PBuildingPriceTable = ^TBuildingPriceTable;
  TAllocatedFootprintTable = TFootprintViews;
  TAllocatedBuildingPriceTable = TBuildingPriceTable;
  TAllocatedPlacementRuleTable = TPlacementTileRuleTable;
  { Byte-indexed access views; allocation still uses the TAllocated* tables. }
  TByteIndexedFootprints = array[0..255] of TFootprintView;
  TByteIndexedBuildingPrices = array[0..255] of TBuildingPriceView;
  TByteIndexedPlacementRules = array[0..255] of TPlacementTileRuleView;
  TBuildingSpritePosition = packed record
    Height: SmallInt;
    case Byte of
      0: (Width, XorX, XorY, AndX, AndY, Lift, ShiftX: SmallInt;
          OverlayIndex, Behind, GroundFlag, Occlusion: SmallInt);
      1: (UnsignedWidth, SourceX, SourceY, MaskX, MaskY: Word;
          Top: SmallInt; HalfWidth: Word; Overlay: SmallInt; Roof, Ground, Reserved: Word);
  end;
  TAllocatedBuildingSpritePositions = array[0..672] of TBuildingSpritePosition;
const
  BuildingSpritePositionSizeCheck = 1 div Ord(SizeOf(TBuildingSpritePosition) = 24);
  BuildingSpriteTableSizeCheck = 1 div Ord(SizeOf(TAllocatedBuildingSpritePositions) = 16152);
  FootprintRecordSizeCheck = 1 div Ord(SizeOf(TFootprintView) = 16);
  BuildingPriceRecordSizeCheck = 1 div Ord(SizeOf(TBuildingPriceView) = 16);
  PlacementRuleRecordSizeCheck = 1 div Ord(SizeOf(TPlacementTileRuleView) = 20);
  AllocatedFootprintSizeCheck = 1 div Ord(SizeOf(TAllocatedFootprintTable) = 2032);
  AllocatedBuildingPriceSizeCheck = 1 div Ord(SizeOf(TAllocatedBuildingPriceTable) = 2032);
  AllocatedPlacementRuleSizeCheck = 1 div Ord(SizeOf(TAllocatedPlacementRuleTable) = 2540);
  ByteIndexedPriceSizeCheck = 1 div Ord(SizeOf(TByteIndexedBuildingPrices) = 4096);
  ByteIndexedPlacementSizeCheck = 1 div Ord(SizeOf(TByteIndexedPlacementRules) = 5120);
type
  { The native object has eight data bytes followed by its constructor VMT word. }
  TCalendarState = object
    MonthNames: PMonthNameTable;
    Day, Month: Byte;
    Year: Word;
    constructor Initialize;
  end;
  TSignedMapPoint = packed record
    X, Y: SmallInt;
  end;
  TGlyphByteTable = array[0..255] of Byte;
  PGlyphByteTable = ^TGlyphByteTable;
  TClassSlotIndices = array[0..11] of ShortInt;

procedure AdvanceCalendarDay(var Calendar: TCalendarFieldsView);
function FormatCalendarDate(var Calendar: TCalendarTextView): string;
function GetEarlierCalendarMonthName(MonthsBefore: LongInt; var Calendar: TCalendarTextView): string;
function FormatEarlierCalendarYear(YearsBefore: LongInt; var Calendar: TCalendarFieldsView): string;
function GetCalendarMonthName(var Calendar: TCalendarTextView): string;
function FormatCalendarYear(var Calendar: TCalendarFieldsView): string;
function GetCalendarDay(Calendar: PCalendarFieldsView): Byte;
function GetCalendarMonth(Calendar: PCalendarFieldsView): Byte;
function GetCalendarYear(Calendar: PCalendarFieldsView): Word;
procedure WriteCalendarDate(var Stream: file; var Calendar: TCalendarFieldsView);
procedure ReadCalendarDate(var Stream: file; var Calendar: TCalendarFieldsView);
function GetMappedCategoryName(ClassID: Byte): string;
function ValidateTilePlacement(OriginX, OriginY: Integer; BuildingKind, Actor: Byte; var Cost: LongInt): Word;
procedure InitializeByteBuffer(var Buffer: PByteValue);
function AppendByteBufferEntry(var Buffer: PChar; Value: Char): Byte;
function GetByteBufferEntry(var Buffer: PByteValue; Index: Byte): Byte;
function RemoveByteBufferEntry(var Buffer: PByteValue; Index: Byte): Byte;
function GetByteBufferCount(Buffer: PBytePointerSlot): Byte;
procedure ClearByteBuffer(Buffer: PBytePointerSlot);
procedure ReleaseByteBuffer(var Buffer: PByteValue);
procedure WriteByteBuffer(var Stream: file; var Buffer: PByteValue);
procedure ReadByteBuffer(var Stream: file; var Buffer: PByteValue);
procedure InitializeCoordinateQueue(var Queue: TCoordinateQueue);
function AppendCoordinateQueueEntry(Queue: PCoordinateQueue; TileY, TileX: Word; Value: Byte): Byte;
function GetCoordinateQueueEntry(var Queue: TCoordinateQueue; Index: Byte; var Point: TMapPoint): Byte;
function RemoveCoordinateQueueEntry(var Queue: TCoordinateQueue; Index: Byte): Byte;
function GetCoordinateQueueCount(Queue: PCoordinateQueuePointers): Byte;
procedure ClearCoordinateQueue(Queue: PCoordinateQueuePointers);
procedure ReleaseCoordinateQueue(var Queue: TCoordinateQueue);
procedure WriteCoordinateQueue(var StateFile: file; var Queue: TCoordinateQueue);
procedure ReadCoordinateQueue(var StateFile: file; var Queue: TCoordinateQueue);
function ClampNonNegative(Value: LongInt): LongInt;
function MaxInt32(Left, Right: LongInt): LongInt;
function MinInt32(Left, Right: LongInt): LongInt;
function SquareInt32(Value: LongInt): LongInt;
function AbsDifference32(Left, Right: LongInt): LongInt;
function FormatGroupedNumberString(S: string): string;
function FormatScaledInteger(Value: LongInt): string;
function FormatScaledHundredths(Value: LongInt): string;
procedure CacheBitmapCanvasHandles;
function PointWithinBounds(X, Y, MinX, MinY, MaxX, MaxY: Integer): Boolean;
{$IFDEF HD_WIN32}
function PackTile(X, Y: Integer): LongInt;
{$ENDIF}
procedure NormalizeMapPoint(Position: LongInt; var Point: TMapPoint);
function GetRegionRoadOrBridgeFlag(RegionId: Word; TileX, TileY: Integer): Byte;
function FindEligibleRegionTileDistance(FirstX, FirstY, LastX, LastY: Integer): Word;
function GetCoarseMapValue(TileX, TileY: Integer): Byte;
procedure ScaleCoarseMapDiamondAndRedraw(TileX, TileY: Integer; ScalePercent, Radius: LongInt; ReverseScale: Byte);
procedure ApplyTileCoarseMapEffect(TileX, TileY: Integer; BuildingKind, ReverseScale: Byte);
procedure ScaleCoarseMapAtPoint(TileX, TileY: Integer; ScalePercent: LongInt);
procedure ApplyTileCoarseMapEffectAndRedraw(TileX, TileY: Integer; BuildingKind, ReverseScale: Byte);
function GetRegionIdAtCell(TileX, TileY: SmallInt): Word;
function IsValidMapPoint(X, Y: Integer): Boolean;
function IsValidPackedMapPoint(Position: LongInt): Boolean;
function GetMaxCellHeight(TileX, TileY: SmallInt): Byte;
function GetMinCellHeight(TileX, TileY: SmallInt): Byte;
procedure RestoreInfoImageStrip(Left, Width: Word);
procedure RestoreStatusImageStrip(Left, Width: Word);
{$IFDEF MULTIPLAYER}
{ This host is carrying out an action of its guest. }
function ActsForGuest: Boolean;
{ The balance waits until DrawHeldInfoText. }
procedure HoldInfoText;
procedure DrawHeldInfoText;
{$ENDIF}
procedure DrawSignedInfoText(S: string);
procedure DrawRightInfoText(S: string);
procedure DrawStatusText(S: string);
procedure ShowStatusMessage(MessageIndex: Word);
procedure ShowTileStatusMessage(TileY, TileX: Word);
procedure DrawBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer; RefreshAfterDraw: Byte;
  TextAlignment: Word; Text: string);
{$IFDEF HD}
procedure DrawSingleLineBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer; RefreshAfterDraw: Byte;
  TextAlignment: Word; Text: string);
{$ENDIF}
procedure InitializeFontResources;
procedure ReleaseFontResources;
procedure WriteGameCalendar(var Stream: file);
procedure ReadGameCalendar(var Stream: file);
{$IFNDEF ENGLISH}
procedure InitializeGameResources;
procedure ReleaseGameResources;
procedure GenerateMapWithBusyCursor;
procedure LoadGameResources;
procedure ReleaseGameSession;
{$ENDIF}

var
  MonateText6: string;
{$IFDEF MULTIPLAYER}
  LanCompanyStatus: string[255];
  LanCompanyStatusSerial: LongWord;
  LanCompanyStatusCode, LanCompanyStatusTileX, LanCompanyStatusTileY: Word;
  StatusTextCount: Integer; { tells whether an action brought its player a message }
{$ENDIF}

{$I GFX.INC}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF MULTIPLAYER}LANPLAY, {$ENDIF}{$IFDEF HD}HDVIEW, HDTEXT, {$ENDIF}
  WINPROCS, WINTYPES, STATEIO, SESSION, DUMMY, HELP, ABRECHNE, BACKGROU, MIDIPLAY, COMMONTX,
  BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, INFOBOXU, DATMENU, KOMPASS,
  MONITOR, DARSTELL, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN,
  MAP, UEMAP2;
{$ELSE}
uses {$IFDEF MULTIPLAYER}LANPLAY, {$ENDIF}{$IFDEF HD}HDVIEW, HDTEXT, {$ENDIF}
  WinProcs, WinTypes, STATEIO, BACKGROU, DUMMY, ABRECHNE, BAUMENU, SCHIRM, ENDE, AUKTION,
  SABOTAGE, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, OPTIONEN, HIGHSCOR, GELDMENU,
  WORLDOBJ, WASNUN, PAUSE, HELP, ANIM, SOUND, BAUEN, MAP, UEMAP2;
{$ENDIF}

{ ADDRESS: MAIN 0x0006000d }
constructor TCalendarState.Initialize;
var
  MonthIndex: Byte;
  DataFile: Text;
  MonthName: string;
begin
  {$I-}
  GetMem(MonthNames, SizeOf(TMonthNameTable));
  Assign(DataFile, PString(@MAP.TextFilesDirectory)^ + 'Monate.txt');
  Reset(DataFile);
  for MonthIndex := 1 to 12 do
    if not Eof(DataFile) then
    begin
      ReadLn(DataFile, MonthName);
      MonthNames^[MonthIndex] := MonthName;
    end
    else
      Halt(0);
  Close(DataFile);
  Day := 1;
  Month := 1;
  Year := 1996;
  {$I+}
end;

{ ADDRESS: MAIN 0x000600eb }
procedure AdvanceCalendarDay(var Calendar: TCalendarFieldsView);
begin
  Inc(Calendar.Day);
  if CalendarMonthLengths[Calendar.Year mod 4, Calendar.Month] < Calendar.Day then
  begin
    Calendar.Day := 1;
    Inc(Calendar.Month);
    if Calendar.Month > 12 then
    begin
      Inc(Calendar.Year);
      Calendar.Month := 1;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00060148 }
function FormatCalendarDate(var Calendar: TCalendarTextView): string;
const
  FirstOrdinalSuffix = 'st';
  SecondOrdinalSuffix = 'nd';
  ThirdOrdinalSuffix = 'rd';
  DefaultOrdinalSuffix = 'th';
  DayPeriod = '.';
  DateSpace = ' ';
var
  Suffix: string[3];
begin
  case MAP.LocaleMode of
    1, 2:
      case Calendar.Day of
        1, 21, 31: Suffix := FirstOrdinalSuffix;
        2, 22: Suffix := SecondOrdinalSuffix;
        3, 23: Suffix := ThirdOrdinalSuffix;
      else
        Suffix := DefaultOrdinalSuffix;
      end;
    0: Suffix := DayPeriod;
    3: Suffix := '';
  end;
  FormatCalendarDate := IntToStr(Calendar.Day) + Suffix + DateSpace +
    PMonthNameTable(Calendar.MonthNames)^[Calendar.Month] + DateSpace + IntToStr(Calendar.Year);
end;

{ ADDRESS: MAIN 0x00060263 }
function GetEarlierCalendarMonthName(MonthsBefore: LongInt; var Calendar: TCalendarTextView): string;
const
  { Keeps Month - MonthsBefore non-negative before mod 12 across the supported range. }
  CalendarMonthWrapBias = $1D4BF;
begin
  if (Calendar.Year - 1996) * 12 + Calendar.Month > MonthsBefore then
    GetEarlierCalendarMonthName :=
      PMonthNameTable(Calendar.MonthNames)^[((Calendar.Month + CalendarMonthWrapBias - MonthsBefore) mod 12) + 1]
  else
    GetEarlierCalendarMonthName := PMonthNameTable(Calendar.MonthNames)^[1];
end;

{ ADDRESS: MAIN 0x000602ef }
function FormatEarlierCalendarYear(YearsBefore: LongInt; var Calendar: TCalendarFieldsView): string;
begin
  FormatEarlierCalendarYear := IntToStr(MaxInt32(1996, Calendar.Year - YearsBefore));
end;

{ ADDRESS: MAIN 0x0006032c }
function GetCalendarMonthName(var Calendar: TCalendarTextView): string;
begin
  GetCalendarMonthName := PMonthNameTable(Calendar.MonthNames)^[Calendar.Month];
end;

{ ADDRESS: MAIN 0x00060357 }
function FormatCalendarYear(var Calendar: TCalendarFieldsView): string;
begin
  FormatCalendarYear := IntToStr(Calendar.Year);
end;

{ ADDRESS: MAIN 0x00060382 }
function GetCalendarDay(Calendar: PCalendarFieldsView): Byte;
begin
  GetCalendarDay := Calendar^.Day;
end;

{ ADDRESS: MAIN 0x00060397 }
function GetCalendarMonth(Calendar: PCalendarFieldsView): Byte;
begin
  GetCalendarMonth := Calendar^.Month;
end;

{ ADDRESS: MAIN 0x000603ac }
function GetCalendarYear(Calendar: PCalendarFieldsView): Word;
begin
  GetCalendarYear := Calendar^.Year;
end;

{ ADDRESS: MAIN 0x000603c1 }
procedure WriteCalendarDate(var Stream: file; var Calendar: TCalendarFieldsView);
begin
  {$I-}
  BlockWrite(Stream, Calendar.Day, 1);
  BlockWrite(Stream, Calendar.Month, 1);
  BlockWrite(Stream, Calendar.Year, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060413 }
procedure ReadCalendarDate(var Stream: file; var Calendar: TCalendarFieldsView);
begin
  {$I-}
  BlockRead(Stream, Calendar.Day, 1);
  BlockRead(Stream, Calendar.Month, 1);
  BlockRead(Stream, Calendar.Year, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060465 }
function GetMappedCategoryName(ClassID: Byte): string;
type
  TCategoryNameSlots = array[0..10] of string[25];
  PCategoryNameSlots = ^TCategoryNameSlots;
begin
  if (ClassID >= 2) and (ClassID <> 7) and (ClassID <= 11) then
    if ClassID <= 10 then
      GetMappedCategoryName := PCategoryNameSlots(MAP.InfoBoxTables.CategoryNames)^[ClassSlotIndices[ClassID]]
    else
      GetMappedCategoryName := PCategoryNameSlots(MAP.InfoBoxTables.CategoryNames)^[7];
end;

{ ADDRESS: MAIN 0x000604e3 }
function ValidateTilePlacement(OriginX, OriginY: Integer; BuildingKind, Actor: Byte; var Cost: LongInt): Word;
label ScanRows, ScanColumns, NextRow, NextColumn, AfterBaseChecks, Done;
var
  ScanY, ScanX: SmallInt;
  BaseHeight: Byte;
  ResultCode: Word;
begin
  ResultCode := 0;
  if (OriginX < 0) or (OriginY < 0) or
    (PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Width + OriginX - 1 > MAP.LastMapTileIndex) or
    (PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Height + OriginY - 1 > MAP.LastMapTileIndex) then
  begin
    ResultCode := MAP.StatusOutsideMap;
    goto Done;
  end;
  Cost := PBuildingPriceTable(MAP.BuildingPricesPtr)^[BuildingKind].BasePrice;
  if GetActorBalance(Actor) < Cost then
    if Actor = ActiveCompany then
    begin
      ResultCode := MAP.StatusPlayerCannotAfford;
      goto Done;
    end;
  BaseHeight := GetMaxCellHeight(OriginX, OriginY);
  ScanY := OriginY;
ScanRows:
  if PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Height + OriginY - 1 < ScanY then
    goto Done;
  if ResultCode <> 0 then goto Done;
  ScanX := OriginX;
ScanColumns:
  if PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Width + OriginX - 1 < ScanX then
    goto NextRow;
  if ResultCode <> 0 then goto NextRow;
{$IFDEF MULTIPLAYER}
  if LanMatch and (MAP.TileOwnerIdMap^[ScanX, ScanY] <> 0) and
    (MAP.TileOwnerIdMap^[ScanX, ScanY] <> Actor) then
  begin
    ResultCode := MAP.StatusNotYourProperty;
    goto AfterBaseChecks;
  end;
{$ENDIF}
  if GetMaxCellHeight(ScanX, ScanY) > GetMinCellHeight(ScanX, ScanY) then
    if (PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].TerrainPlacementRule = 2) and
      (BuildingKind <> MAP.PalmTreeTileKind) then
    begin
      Cost := Cost + MAP.EconomyModelState.Statistics.UnevenGroundCost;
      if GetActorBalance(Actor) < Cost then
        if Actor = ActiveCompany then
          ResultCode := MAP.StatusPlayerCannotAfford;
    end;
  if ResultCode <> 0 then goto AfterBaseChecks;
  if (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstRoadTerrainKind) and
    (MAP.TerrainBaseKindMap^[ScanX, ScanY] < MAP.FirstRiverBridgeTerrainKind) then
  begin
    ResultCode := MAP.StatusRoadInWay;
    goto AfterBaseChecks;
  end;
  if (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstRiverBridgeTerrainKind) and
    (MAP.TerrainBaseKindMap^[ScanX, ScanY] <= MAP.LastRiverBridgeTerrainKind) then
  begin
    ResultCode := MAP.StatusBridgeInWay;
    goto AfterBaseChecks;
  end;
  if MAP.TerrainBaseKindMap^[ScanX, ScanY] > MAP.LastRiverBridgeTerrainKind then
  begin
    ResultCode := MAP.StatusRiverInWay;
    goto AfterBaseChecks;
  end;
  if (MAP.StructureTileKindMap^[ScanX, ScanY] <> MAP.EmptyStructureTileKind) and
    (MAP.StructureTileKindMap^[ScanX, ScanY] <> MAP.PalmTreeTileKind) then
  begin
    ResultCode := MAP.StatusBuildingInWay;
    MAP.BlockedTileX := ScanX;
    MAP.BlockedTileY := ScanY;
    goto AfterBaseChecks;
  end;
  if GetMaxCellHeight(ScanX, ScanY) <> BaseHeight then
  begin
    ResultCode := MAP.StatusTerrainTooUneven;
    goto AfterBaseChecks;
  end;
  case PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].TerrainPlacementRule of
    0: if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.SandTerrainKind then ResultCode := MAP.StatusSandOnly;
    1: if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.GrassTerrainKind then ResultCode := MAP.StatusGrassOnly;
    2: if MAP.TerrainBaseKindMap^[ScanX, ScanY] = MAP.WaterTerrainKind then ResultCode := MAP.StatusWaterNotBuildable;
    3: if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.WaterTerrainKind then ResultCode := MAP.StatusShoreOnly;
    4:
      if ScanX = OriginX then
      begin
        if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.SandTerrainKind then ResultCode := MAP.StatusSandOnly;
      end
      else if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.WaterTerrainKind then
        ResultCode := MAP.StatusShoreOnly;
    5:
      if ScanY = OriginY then
      begin
        if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.WaterTerrainKind then ResultCode := MAP.StatusShoreOnly;
      end
      else if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.SandTerrainKind then
        ResultCode := MAP.StatusSandOnly;
    6:
      if ScanX = OriginX then
      begin
        if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.WaterTerrainKind then ResultCode := MAP.StatusShoreOnly;
      end
      else if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.SandTerrainKind then
        ResultCode := MAP.StatusSandOnly;
    7:
      if ScanY = OriginY then
      begin
        if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.SandTerrainKind then ResultCode := MAP.StatusSandOnly;
      end
      else if MAP.TerrainBaseKindMap^[ScanX, ScanY] <> MAP.WaterTerrainKind then
        ResultCode := MAP.StatusShoreOnly;
  end;
AfterBaseChecks:
  if ResultCode <> 0 then goto NextColumn;
  case PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].SlopePlacementRule of
    0: if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> MAP.FlatTerrainSlopeKind then ResultCode := MAP.StatusLevelGroundRequired;
    1:
      if (MAP.TerrainSlopeKindMap^[ScanX, ScanY] >= 8) and (MAP.TerrainSlopeKindMap^[ScanX, ScanY] <= 11) then
        ResultCode := MAP.StatusTerrainTooSteep;
    2:
      { kept: TerrainSlopeKindMap holds Bytes, so the "< 0" test never passes; dropping it changes the generated code. }
      if (MAP.TerrainSlopeKindMap^[ScanX, ScanY] < 0) or (MAP.TerrainSlopeKindMap^[ScanX, ScanY] > 3) then
        ResultCode := MAP.StatusCannotBuildHere;
    4:
      if ScanX = OriginX then
      begin
        if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> MAP.FlatTerrainSlopeKind then ResultCode := MAP.StatusLevelGroundRequired;
      end
      else if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> 0 then
        ResultCode := MAP.StatusCannotBuildHere;
    5:
      if ScanY = OriginY then
      begin
        if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> 1 then ResultCode := MAP.StatusCannotBuildHere;
      end
      else if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> MAP.FlatTerrainSlopeKind then
        ResultCode := MAP.StatusLevelGroundRequired;
    6:
      if ScanX = OriginX then
      begin
        if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> 2 then ResultCode := MAP.StatusCannotBuildHere;
      end
      else if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> MAP.FlatTerrainSlopeKind then
        ResultCode := MAP.StatusLevelGroundRequired;
    7:
      if ScanY = OriginY then
      begin
        if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> MAP.FlatTerrainSlopeKind then ResultCode := MAP.StatusLevelGroundRequired;
      end
      else if MAP.TerrainSlopeKindMap^[ScanX, ScanY] <> 3 then
        ResultCode := MAP.StatusCannotBuildHere;
    8: if MAP.StructureTileKindMap^[ScanX, ScanY] = MAP.PalmTreeTileKind then ResultCode := MAP.StatusPalmAlreadyHere;
  end;
NextColumn:
  Inc(ScanX);
  goto ScanColumns;
NextRow:
  Inc(ScanY);
  goto ScanRows;
Done:
  ValidateTilePlacement := ResultCode;
end;

{ ADDRESS: MAIN 0x00060ad2 }
procedure InitializeByteBuffer(var Buffer: PByteValue);
begin
  GetMem(Buffer, SizeOf(string));
  Buffer^ := 0;
end;

{ ADDRESS: MAIN 0x00060af2 }
function AppendByteBufferEntry(var Buffer: PChar; Value: Char): Byte;
begin
  if Ord(Buffer[0]) < 254 then
  begin
    Inc(Buffer[0]);
    Buffer[Ord(Buffer[0])] := Value;
    AppendByteBufferEntry := Ord(Buffer[0]);
  end
  else
    AppendByteBufferEntry := 255;
end;

{ ADDRESS: MAIN 0x00060b3d }
function GetByteBufferEntry(var Buffer: PByteValue; Index: Byte): Byte;
begin
  if (GetByteBufferCount(@Buffer) >= Index) and (Index > 0) then
    GetByteBufferEntry := Ord(PChar(Buffer)[Index])
  else
    GetByteBufferEntry := 255;
end;

{ ADDRESS: MAIN 0x00060b76 }
function RemoveByteBufferEntry(var Buffer: PByteValue; Index: Byte): Byte;
var
  Cursor: Byte;
begin
  if (GetByteBufferCount(@Buffer) >= Index) and (Index > 0) then
  begin
    RemoveByteBufferEntry := Ord(PChar(Buffer)[Index]);
    for Cursor := Index to GetByteBufferCount(@Buffer) - 1 do
      PChar(Buffer)[Cursor] := PChar(Buffer)[Cursor + 1];
    Dec(Buffer^);
  end
  else
    RemoveByteBufferEntry := 255;
end;

{ ADDRESS: MAIN 0x00060c01 }
function GetByteBufferCount(Buffer: PBytePointerSlot): Byte;
begin
  GetByteBufferCount := Buffer^^;
end;

{ ADDRESS: MAIN 0x00060c18 }
procedure ClearByteBuffer(Buffer: PBytePointerSlot);
begin
  Buffer^^ := 0;
end;

{ ADDRESS: MAIN 0x00060c29 }
procedure ReleaseByteBuffer(var Buffer: PByteValue);
begin
  FreeMem(Buffer, SizeOf(string));
end;

{ ADDRESS: MAIN 0x00060c42 }
procedure WriteByteBuffer(var Stream: file; var Buffer: PByteValue);
begin
  {$I-}
  BlockWrite(Stream, Buffer^, SizeOf(string));
  {$I+}
end;

{ ADDRESS: MAIN 0x00060c62 }
procedure ReadByteBuffer(var Stream: file; var Buffer: PByteValue);
begin
  {$I-}
  BlockRead(Stream, Buffer^, SizeOf(string));
  {$I+}
end;

{ ADDRESS: MAIN 0x00060c82 }
procedure InitializeCoordinateQueue(var Queue: TCoordinateQueue);
begin
  InitializeByteBuffer(PBytePointerSlot(@Queue.Values)^);
  InitializeByteBuffer(PBytePointerSlot(@Queue.XCoordinates)^);
  InitializeByteBuffer(PBytePointerSlot(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060caf }
function AppendCoordinateQueueEntry(Queue: PCoordinateQueue; TileY, TileX: Word; Value: Byte): Byte;
var
  Index: Byte;
{$IFNDEF HD_WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
  if {$IFDEF HD_WIN32}IsValidMapPoint(TileX, TileY){$ELSE}IsValidPackedMapPoint(PackedTile){$ENDIF} then
  begin
    Index := AppendByteBufferEntry(Queue^.Values, Chr(Value));
    if (Index <> 255) and (AppendByteBufferEntry(Queue^.XCoordinates, Chr(TileX)) = Index) and
      (AppendByteBufferEntry(Queue^.YCoordinates, Chr(TileY)) = Index) then
      AppendCoordinateQueueEntry := Index
    else
      AppendCoordinateQueueEntry := 255;
  end
  else
    AppendCoordinateQueueEntry := 255;
end;

{ ADDRESS: MAIN 0x00060d20 }
function GetCoordinateQueueEntry(var Queue: TCoordinateQueue; Index: Byte; var Point: TMapPoint): Byte;
begin
  Point.X := GetByteBufferEntry(PBytePointerSlot(@Queue.XCoordinates)^, Index);
  Point.Y := GetByteBufferEntry(PBytePointerSlot(@Queue.YCoordinates)^, Index);
  GetCoordinateQueueEntry := GetByteBufferEntry(PBytePointerSlot(@Queue.Values)^, Index);
end;

{ ADDRESS: MAIN 0x00060d71 }
function RemoveCoordinateQueueEntry(var Queue: TCoordinateQueue; Index: Byte): Byte;
var
  EntryValue: Byte;
begin
  EntryValue := RemoveByteBufferEntry(PBytePointerSlot(@Queue.Values)^, Index);
  if (EntryValue <> 255) and
    (RemoveByteBufferEntry(PBytePointerSlot(@Queue.YCoordinates)^, Index) <> 255) and
    (RemoveByteBufferEntry(PBytePointerSlot(@Queue.XCoordinates)^, Index) <> 255) then
    RemoveCoordinateQueueEntry := EntryValue
  else
    RemoveCoordinateQueueEntry := 255;
end;

{ ADDRESS: MAIN 0x00060dcb }
function GetCoordinateQueueCount(Queue: PCoordinateQueuePointers): Byte;
var
  Count: Byte;
begin
  Count := GetByteBufferCount(@Queue^.Values);
  if (GetByteBufferCount(@Queue^.XCoordinates) = Count) and (GetByteBufferCount(@Queue^.YCoordinates) = Count) then
    GetCoordinateQueueCount := Count
  else
    GetCoordinateQueueCount := 255;
end;

{ ADDRESS: MAIN 0x00060e15 }
procedure ClearCoordinateQueue(Queue: PCoordinateQueuePointers);
begin
  ClearByteBuffer(@Queue^.Values);
  ClearByteBuffer(@Queue^.XCoordinates);
  ClearByteBuffer(@Queue^.YCoordinates);
end;

{ ADDRESS: MAIN 0x00060e42 }
procedure ReleaseCoordinateQueue(var Queue: TCoordinateQueue);
begin
  ReleaseByteBuffer(PBytePointerSlot(@Queue.Values)^);
  ReleaseByteBuffer(PBytePointerSlot(@Queue.XCoordinates)^);
  ReleaseByteBuffer(PBytePointerSlot(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060e6f }
procedure WriteCoordinateQueue(var StateFile: file; var Queue: TCoordinateQueue);
begin
  WriteByteBuffer(StateFile, PBytePointerSlot(@Queue.Values)^);
  WriteByteBuffer(StateFile, PBytePointerSlot(@Queue.XCoordinates)^);
  WriteByteBuffer(StateFile, PBytePointerSlot(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060eab }
procedure ReadCoordinateQueue(var StateFile: file; var Queue: TCoordinateQueue);
begin
  ReadByteBuffer(StateFile, PBytePointerSlot(@Queue.Values)^);
  ReadByteBuffer(StateFile, PBytePointerSlot(@Queue.XCoordinates)^);
  ReadByteBuffer(StateFile, PBytePointerSlot(@Queue.YCoordinates)^);
end;

{ ADDRESS: ENGLISH 0x0006204f }
{ ADDRESS: MAIN 0x00060ee7 }
function ClampNonNegative(Value: LongInt): LongInt;
begin
  if Value > 0 then
    ClampNonNegative := Value
  else
    ClampNonNegative := 0;
end;

{ ADDRESS: ENGLISH 0x00062081 }
{ ADDRESS: MAIN 0x00060f19 }
function MaxInt32(Left, Right: LongInt): LongInt;
begin
  if Left > Right then
    MaxInt32 := Left
  else
    MaxInt32 := Right;
end;

{ ADDRESS: ENGLISH 0x000620bb }
{ ADDRESS: MAIN 0x00060f53 }
function MinInt32(Left, Right: LongInt): LongInt;
begin
  if Left < Right then
    MinInt32 := Left
  else
    MinInt32 := Right;
end;

{ ADDRESS: ENGLISH 0x000620f5 }
{ ADDRESS: MAIN 0x00060f8d }
function SquareInt32(Value: LongInt): LongInt;
begin
  SquareInt32 := Value * Value;
end;

{ ADDRESS: ENGLISH 0x0006211a }
{ ADDRESS: MAIN 0x00060fb2 }
function AbsDifference32(Left, Right: LongInt): LongInt;
begin
  AbsDifference32 := Abs(Left - Right);
end;

{ ADDRESS: MAIN 0x00060fdd }
function FormatGroupedNumberString(S: string): string;
var
  SeparatorIndex, SignLength: Integer;
  GroupSep: Char;
begin
  case MAP.LocaleMode of
    0: GroupSep := '.';
    3: GroupSep := '_';
  else
    GroupSep := ',';
  end;
  SeparatorIndex := Length(S) - 2;
  if S[1] = '-' then
    SignLength := 1
  else
    SignLength := 0;
  while SignLength + 2 <= SeparatorIndex do
  begin
    Insert(GroupSep, S, SeparatorIndex);
    SeparatorIndex := SeparatorIndex - 3;
  end;
  FormatGroupedNumberString := S;
end;

{$F-}
{ ADDRESS: MAIN 0x0006108b }
function FormatHundredthsString(S: string): string;
var
  SeparatorIndex, SignLength: Integer;
  DecimalSep, GroupSep: Char;
begin
  case MAP.LocaleMode of
    0:
      begin
        DecimalSep := ',';
        GroupSep := '.';
      end;
    3:
      begin
        DecimalSep := '.';
        GroupSep := '_';
      end;
  else
    DecimalSep := '.';
    GroupSep := ',';
  end;
  if S[1] = '-' then
    SignLength := 1
  else
    SignLength := 0;
  while Length(S) - SignLength < 3 do
    Insert('0', S, SignLength + 1);
  SeparatorIndex := Length(S) - 1;
  Insert(DecimalSep, S, SeparatorIndex);
  SeparatorIndex := SeparatorIndex - 5;
  while SignLength + 2 <= SeparatorIndex do
  begin
    Insert(GroupSep, S, SeparatorIndex);
    SeparatorIndex := SeparatorIndex - 3;
  end;
  FormatHundredthsString := S;
end;
{$F+}

{ ADDRESS: MAIN 0x000611a0 }
function FormatScaledInteger(Value: LongInt): string;
var
  Cents: LongInt;
  Sign: string[1];
begin
  if Value < 0 then
    Sign := '-'
  else
    Sign := '';
  Value := Abs(Value);
  if Value < MaxLongInt div MAP.CurrencyDisplayState.Factor then
    FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Value * MAP.CurrencyDisplayState.Factor))
  else
  begin
    Cents := (Value mod 100) * MAP.CurrencyDisplayState.Factor;
    Value := (Value div 100) * MAP.CurrencyDisplayState.Factor + Cents div 100;
    Cents := Cents mod 100;
    if Value = 0 then
      FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Cents))
    else if Cents < 10 then
      FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Value) + '0' + IntToStr(Cents))
    else
      FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Value) + IntToStr(Cents));
  end;
end;

{ ADDRESS: MAIN 0x000613da }
function FormatScaledHundredths(Value: LongInt): string;
begin
  FormatScaledHundredths := FormatHundredthsString(IntToStr(Value * MAP.CurrencyDisplayState.Factor));
end;

{ ADDRESS: MAIN 0x00061418 }
procedure CacheBitmapCanvasHandles;
begin
  MAP.PalmAtlasDC := Graphics.TBitmap(MAP.SharedBitmapSlots.PalmAtlasBitmap).Canvas.Handle;
  MAP.HouseAtlasDC := Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap).Canvas.Handle;
  MAP.BitmapCanvases.Building6Canvas := Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap).Canvas.Handle;
  MAP.BitmapCanvases.GroundAnimation2Canvas :=
    Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap).Canvas.Handle;
  MAP.BitmapCanvases.Building5Canvas := Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap).Canvas.Handle;
  MAP.BitmapCanvases.AutoCanvas := Graphics.TBitmap(MAP.AdditionalBitmapSlots.AutoBitmap).Canvas.Handle;
  MAP.GroundAtlasDC := Graphics.TBitmap(MAP.SharedBitmapSlots.GroundAtlasBitmap).Canvas.Handle;
{$IFDEF HD_WIN32}
  MAP.BitmapCanvases.HouseCanvas := MAP.HouseAtlasDC;
  MAP.BitmapCanvases.GroundCanvas := MAP.GroundAtlasDC;
{$ENDIF}
  MAP.BitmapCanvases.Building9Canvas := Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap).Canvas.Handle;
  MAP.BitmapCanvases.GroundAnimationCanvas := Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimationBitmap).Canvas.Handle;
  MAP.BitmapCanvases.FlightCanvas := Graphics.TBitmap(MAP.SharedBitmapSlots.AircraftAtlasBitmap).Canvas.Handle;
end;

{ ADDRESS: ENGLISH 0x0006267f }
{ ADDRESS: MAIN 0x00061517 }
function PointWithinBounds(X, Y, MinX, MinY, MaxX, MaxY: Integer): Boolean;
begin
  if (X >= MinX) and (X <= MaxX) and (Y >= MinY) and (Y <= MaxY) then
    PointWithinBounds := True
  else
    PointWithinBounds := False;
end;

{$IFDEF HD_WIN32}
function PackTile(X, Y: Integer): LongInt;
begin
  PackTile := Word(X) or (LongInt(Word(Y)) shl 16);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x0006154c }
procedure NormalizeMapPoint(Position: LongInt; var Point: TMapPoint);
var
  Coordinates: TSignedMapPoint absolute Position;
  CellOffset: Integer;
  Kind: Word;
  FootprintWidth: Integer;
  UnusedFrameWord: Word;
begin
  Kind := StructureTileKindMap^[Coordinates.X, Coordinates.Y];
  CellOffset := TileVisualVariantMap^[Coordinates.X, Coordinates.Y] mod
    PMultiTileFootprintTable(TileRenderDefinitionsPtr)^[Kind].VariantSpan;
  FootprintWidth := PMultiTileFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width;
  Point.X := Coordinates.X - (CellOffset mod FootprintWidth);
  Point.Y := Coordinates.Y - (CellOffset div FootprintWidth);
end;

{$F-}
{ ADDRESS: MAIN 0x000615d2 }
function IsRegionTileEligible(RegionId, TileX, TileY: Word): Boolean;
var
  Eligible: Boolean;
begin
  Eligible := False;
  if IsValidMapPoint(Integer(TileX), Integer(TileY)) and (GetRegionIdAtCell(Integer(TileX), Integer(TileY)) = RegionId) then
    if (MAP.TerrainBaseKindMap^[TileX, TileY] >= MAP.FirstRoadTerrainKind) and
      (MAP.TerrainBaseKindMap^[TileX, TileY] <= MAP.LastRiverBridgeTerrainKind) then
      Eligible := True
    else if (MAP.StructureTileKindMap^[TileX, TileY] <= 127) and
      ((PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[TileX, TileY]].ClassID = 9) or
        (PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[TileX, TileY]].ClassID = 10)) then
      Eligible := True;
  IsRegionTileEligible := Eligible;
end;
{$F+}

{ ADDRESS: MAIN 0x000616a2 }
function GetRegionRoadOrBridgeFlag(RegionId: Word; TileX, TileY: Integer): Byte;
var
  RoadOrBridgeFlag: Byte;
begin
  RoadOrBridgeFlag := 0;
  if IsValidMapPoint(TileX, TileY) and (GetRegionIdAtCell(TileX, TileY) = RegionId) and
    (TerrainBaseKindMap^[TileX, TileY] >= FirstRoadTerrainKind) and
    (TerrainBaseKindMap^[TileX, TileY] <= LastRiverBridgeTerrainKind) then
    RoadOrBridgeFlag := 1;
  GetRegionRoadOrBridgeFlag := RoadOrBridgeFlag;
end;

{ ADDRESS: MAIN 0x00061706 }
function FindEligibleRegionTileDistance(FirstX, FirstY, LastX, LastY: Integer): Word;
var
  RegionId, ScanX, ScanY, Distance: Integer;
  Found, UnusedFrameByte: Byte;
begin
  RegionId := GetRegionIdAtCell(FirstX, FirstY);
  Found := 0;
  Distance := 1;
  while (Found = 0) and (Distance < 5) do
  begin
    for ScanX := FirstX - Distance to LastX + Distance do
    begin
      if IsRegionTileEligible(RegionId, ScanX, FirstY - Distance) then
      begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
      if IsRegionTileEligible(RegionId, ScanX, LastY + Distance) then
      begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
    end;
    for ScanY := FirstY - Distance + 1 to LastY + Distance - 1 do
    begin
      if IsRegionTileEligible(RegionId, FirstX - Distance, ScanY) then
      begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
      if IsRegionTileEligible(RegionId, LastX + Distance, ScanY) then
      begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
    end;
    Inc(Distance);
  end;
  if Found = 0 then
    FindEligibleRegionTileDistance := TileDistanceNotFound;
end;

{ ADDRESS: MAIN 0x0006180d }
function GetCoarseMapValue(TileX, TileY: Integer): Byte;
begin
  if (TileX >= 0) and (TileX <= MAP.LastMapTileIndex) and (TileY >= 0) and (TileY <= MAP.LastMapTileIndex) then
    GetCoarseMapValue := CoarseMapValues^[TileX div 2, TileY div 2]
  else
    GetCoarseMapValue := 0;
end;

const
  PercentIdentity = 100;
  TerrainGridBytes = SizeOf(MAP.TTileByteGrid);
  CoarseMapBytes = SizeOf(MAP.TCoarseMapValues);
  RegionIdGridBytes = SizeOf(MAP.TTileWordGrid);

{ ADDRESS: MAIN 0x0006185d }
procedure ScaleCoarseMapDiamondAndRedraw(TileX, TileY: Integer; ScalePercent, Radius: LongInt; ReverseScale: Byte);
var
  CenterX, CenterY, CoarseX, CoarseY, CellPercent, Distance, UnusedFrameLong: LongInt;
begin
  if ScalePercent = PercentIdentity then Exit;
  CenterX := TileX div 2;
  CenterY := TileY div 2;
  for CoarseX := MaxInt32(0, CenterX - Radius) to MinInt32(MAP.LastHalfTileIndex, CenterX + Radius) do
    for CoarseY := MaxInt32(0, CenterY - Radius) to MinInt32(MAP.LastHalfTileIndex, CenterY + Radius) do
    begin
      Distance := Abs(CenterX - CoarseX) + Abs(CenterY - CoarseY);
      CellPercent := (ScalePercent - PercentIdentity) * MaxInt32(0, Radius + 1 - Distance) div (Radius + 1) + PercentIdentity;
      if ReverseScale <> 0 then CellPercent := (CellPercent div 2 + PercentIdentity * PercentIdentity) div CellPercent;
      MAP.CoarseMapValues^[CoarseX, CoarseY] := Byte(MaxInt32(2,
        MinInt32(255, (MAP.CoarseMapValues^[CoarseX, CoarseY] * CellPercent + 50) div PercentIdentity)));
    end;
  UEMAP2.RefreshOverviewCoarseValueArea(Word(MaxInt32(0, TileX - Radius)),
    Word(MaxInt32(0, TileY - Radius)), Word(MinInt32(MAP.LastMapTileIndex, TileX + Radius)),
    Word(MinInt32(MAP.LastMapTileIndex, TileY + Radius)), @PByteValue(MAP.OverviewMapFormPtr)^);
end;

{$F-}
{ ADDRESS: MAIN 0x00061ae9 }
procedure ScaleCoarseMapDiamond(TileX, TileY: Integer; ScalePercent, Radius: LongInt; ReverseScale: Byte);
var
  CenterX, CenterY, CoarseX, CoarseY, CellPercent, Distance, UnusedFrameLong: LongInt;
begin
  if ScalePercent = PercentIdentity then Exit;
  CenterX := TileX div 2;
  CenterY := TileY div 2;
  for CoarseX := MaxInt32(0, CenterX - Radius) to MinInt32(MAP.LastHalfTileIndex, CenterX + Radius) do
    for CoarseY := MaxInt32(0, CenterY - Radius) to MinInt32(MAP.LastHalfTileIndex, CenterY + Radius) do
    begin
      Distance := Abs(CenterX - CoarseX) + Abs(CenterY - CoarseY);
      CellPercent := (ScalePercent - PercentIdentity) * MaxInt32(0, Radius + 1 - Distance) div (Radius + 1) + PercentIdentity;
      if ReverseScale <> 0 then CellPercent := (CellPercent div 2 + PercentIdentity * PercentIdentity) div CellPercent;
      MAP.CoarseMapValues^[CoarseX, CoarseY] := Byte(MaxInt32(2,
        MinInt32(255, (MAP.CoarseMapValues^[CoarseX, CoarseY] * CellPercent + 50) div PercentIdentity)));
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x00061d10 }
procedure ApplyTileCoarseMapEffect(TileX, TileY: Integer; BuildingKind, ReverseScale: Byte);
begin
  ScaleCoarseMapDiamond(
    PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Width div 2 + TileX,
    PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Height div 2 + TileY,
    PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].CoarseMapScalePercent,
    MaxInt32(1, MinInt32(MAP.CoarseMapEffectExtent shr 1,
        Abs(PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].CoarseMapScalePercent - PercentIdentity) div 6)),
    ReverseScale);
end;

{ ADDRESS: MAIN 0x00061daa }
procedure ScaleCoarseMapAtPoint(TileX, TileY: Integer; ScalePercent: LongInt);
const
  PointEffectRadius = 3;
  ForwardScale = 0;
begin
  ScaleCoarseMapDiamond(TileX, TileY, ScalePercent, PointEffectRadius, ForwardScale);
end;

{ ADDRESS: MAIN 0x00061dc6 }
procedure ApplyTileCoarseMapEffectAndRedraw(TileX, TileY: Integer; BuildingKind, ReverseScale: Byte);
begin
  ScaleCoarseMapDiamondAndRedraw(
    PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Width div 2 + TileX,
    PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Height div 2 + TileY,
    PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].CoarseMapScalePercent,
    MaxInt32(1, MinInt32(MAP.CoarseMapEffectExtent shr 1,
        Abs(PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].CoarseMapScalePercent - PercentIdentity) div 6)),
    ReverseScale);
end;

{ ADDRESS: ENGLISH 0x00062fca }
{ ADDRESS: MAIN 0x00061e62 }
function GetRegionIdAtCell(TileX, TileY: SmallInt): Word;
begin
  if (TileX < 0) or (TileX > MAP.LastMapTileIndex) or (TileY < 0) or (TileY > MAP.LastMapTileIndex) then
    GetRegionIdAtCell := 0
  else if TileRegionIdHalfMap^[TileX div 2, TileY] > 0 then
    GetRegionIdAtCell := TileRegionIdHalfMap^[TileX div 2, TileY]
  else
    case TerrainSlopeKindMap^[TileX, TileY] of
      0: GetRegionIdAtCell := TileRegionIdHalfMap^[(TileX - 1) div 2, TileY];
      1: GetRegionIdAtCell := TileRegionIdHalfMap^[TileX div 2, TileY + 1];
      2: GetRegionIdAtCell := TileRegionIdHalfMap^[(TileX + 1) div 2, TileY];
      3: GetRegionIdAtCell := TileRegionIdHalfMap^[TileX div 2, TileY - 1];
    else
      GetRegionIdAtCell := 0;
    end;
end;

{ ADDRESS: ENGLISH 0x000630fb }
{ ADDRESS: MAIN 0x00061f93 }
function IsValidMapPoint(X, Y: Integer): Boolean;
begin
  if (X < 0) or (X > MAP.LastMapTileIndex) or (Y < 0) or (Y > MAP.LastMapTileIndex) then
    IsValidMapPoint := False
  else
    IsValidMapPoint := True;
end;

{ ADDRESS: ENGLISH 0x0006312a }
{ ADDRESS: MAIN 0x00061fc2 }
function IsValidPackedMapPoint(Position: LongInt): Boolean;
var
  Point: TMapPoint absolute Position;
begin
  IsValidPackedMapPoint := IsValidMapPoint(Integer(Point.X), Integer(Point.Y));
end;

{ ADDRESS: MAIN 0x00061fdb }
function GetMaxCellHeight(TileX, TileY: SmallInt): Byte;
begin
  if (TileX <= 0) or (TileX >= MAP.LastMapTileIndex) or (TileY <= 0) or (TileY >= MAP.LastMapTileIndex) then
    GetMaxCellHeight := 0
  else
    GetMaxCellHeight := MaxInt32(TerrainHeightMap^[TileX, TileY],
      MaxInt32(TerrainHeightMap^[TileX - 1, TileY],
        MaxInt32(TerrainHeightMap^[TileX, TileY - 1], TerrainHeightMap^[TileX - 1, TileY - 1])));
end;

{ ADDRESS: MAIN 0x0006208d }
function GetMinCellHeight(TileX, TileY: SmallInt): Byte;
begin
  if (TileX <= 0) or (TileX >= MAP.LastMapTileIndex) or (TileY <= 0) or (TileY >= MAP.LastMapTileIndex) then
    GetMinCellHeight := 0
  else
    GetMinCellHeight := MinInt32(TerrainHeightMap^[TileX, TileY],
      MinInt32(TerrainHeightMap^[TileX - 1, TileY],
        MinInt32(TerrainHeightMap^[TileX, TileY - 1], TerrainHeightMap^[TileX - 1, TileY - 1])));
end;

{ ADDRESS: MAIN 0x0006213f }
procedure RestoreInfoImageStrip(Left, Width: Word);
{$IFDEF HD}
const
  InfoStripHeight = 18;
{$ENDIF}
var
  DestinationDC, SourceDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage).Handle;
  WinProcs.BitBlt(DestinationDC, Left, 0, Width, InfoStripHeight, SourceDC, Left, 0, SRCCOPY);
{$ELSE}
  DestinationDC := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, 0, Width, SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage.Height,
    SourceDC, Left, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000621a8 }
procedure RestoreStatusImageStrip(Left, Width: Word);
var
  DestinationDC, SourceDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Statusimage).Handle;
  WinProcs.BitBlt(DestinationDC, Left, 0, Width, 16, SourceDC, Left, 0, SRCCOPY);
{$ELSE}
  DestinationDC := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Statusimage.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, 0, Width, SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Statusimage.Height,
    SourceDC, Left, 0, SRCCOPY);
{$ENDIF}
end;

{$IFDEF MULTIPLAYER}
function ActsForGuest: Boolean;
begin
  Result := DATEN.LanActsForGuest;
end;

var
  HoldsInfoText: Boolean;
  HeldInfoText: string;

procedure HoldInfoText;
begin
  HoldsInfoText := True;
  HeldInfoText := '';
end;

procedure DrawHeldInfoText;
begin
  HoldsInfoText := False;
  if HeldInfoText <> '' then DrawSignedInfoText(HeldInfoText);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00062211 }
procedure DrawSignedInfoText(S: string);
begin
{$IFDEF MULTIPLAYER}
  if ActsForGuest then Exit;
  if HoldsInfoText then
  begin
    HeldInfoText := S;
    Exit;
  end;
{$ENDIF}
  RestoreInfoImageStrip(0, 152);
  if S[1] = '-' then
    {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage,
      11, 4, 1, 120, 1, TextAlignRight, S)
  else
    {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage,
      10, 4, 1, 120, 1, TextAlignRight, S);
end;

{ ADDRESS: MAIN 0x0006228d }
procedure DrawRightInfoText(S: string);
{$IFDEF HD}
var
  Strip: TImage;
  StripWidth: Integer;
{$ENDIF}
begin
{$IFDEF HD}
  Strip := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage;
  StripWidth := Strip.Picture.Width div BitmapScale(Strip);
  RestoreInfoImageStrip(StripWidth - 240, 240);
  DrawSingleLineBitmapText(Strip, 10, StripWidth - 190, 1, 182, 1, TextAlignRight, S);
{$ELSE}
  RestoreInfoImageStrip(400, 640);
  DrawBitmapText(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InfoImage, 10, 450, 1, 182, 1, TextAlignRight, S);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000622de }
procedure DrawStatusText(S: string);
begin
{$IFDEF MULTIPLAYER}
  Inc(StatusTextCount);
  if ActsForGuest then
  begin
    LanCompanyStatus := S;
    LanCompanyStatusCode := 0;
    LanCompanyStatusTileX := 0;
    LanCompanyStatusTileY := 0;
    Inc(LanCompanyStatusSerial);
    Exit;
  end;
{$ENDIF}
  RestoreStatusImageStrip(0, 220);
  {$IFDEF HD}DrawSingleLineBitmapText{$ELSE}DrawBitmapText{$ENDIF}(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Statusimage,
    11, 2, 0, 200, 1, TextAlignCenter, S);
end;

{ ADDRESS: MAIN 0x0006232d }
procedure ShowStatusMessage(MessageIndex: Word);
begin
{$IFDEF MULTIPLAYER}
  if not ActsForGuest then
{$ENDIF}
  DATEN.StatusMessageTicks := 20;
  DrawStatusText(PStatusMessageTable(MAP.StatusMessagesPtr)^[MessageIndex]);
{$IFDEF MULTIPLAYER}
  if ActsForGuest then LanCompanyStatusCode := MessageIndex;
{$ENDIF}
  PlaySoundEffect(SoundDuck);
end;

{ ADDRESS: MAIN 0x0006235a }
procedure ShowTileStatusMessage(TileY, TileX: Word);
const
  BuildingKindCount = 127;
var
  Kind: Byte;
begin
  Kind := MAP.StructureTileKindMap^[TileX, TileY];
  if Kind < BuildingKindCount then
  begin
    if Kind <> MAP.PalmTreeTileKind then
    begin
{$IFDEF MULTIPLAYER}
      if not ActsForGuest then
{$ENDIF}
      DATEN.StatusMessageTicks := 20;
      DrawStatusText(MAP.BuildingShortNamesPtr^[Kind] + ' ' + PStatusMessageTable(MAP.StatusMessagesPtr)^[MAP.StatusInTheWay]);
{$IFDEF MULTIPLAYER}
      if ActsForGuest then
      begin
        LanCompanyStatusCode := $FFFF;
        LanCompanyStatusTileX := TileX;
        LanCompanyStatusTileY := TileY;
      end;
{$ENDIF}
      PlaySoundEffect(SoundDuck);
    end;
  end
  else
    ShowStatusMessage(MAP.StatusBuildingInWay);
end;

{ ADDRESS: MAIN 0x000623d3 }
procedure DrawBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer;
  RefreshAfterDraw: Byte; TextAlignment: Word; Text: string);
{$IFDEF HD}
begin
  if Length(Text) <= 0 then Exit;
  MAP.FontCanvasHandle := Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle;
  DrawScaledText(LogicalCanvas(TImage(Image)).Handle, MAP.FontCanvasHandle,
    BitmapScale(TImage(Image)), FontIndex, Left, Top, Width, TextAlignment, False, Text,
    TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
  if RefreshAfterDraw <> 0 then
    TImage(@PByteValue(Image)^).Refresh;
end;

procedure DrawSingleLineBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer;
  RefreshAfterDraw: Byte; TextAlignment: Word; Text: string);
begin
  if Length(Text) <= 0 then Exit;
  MAP.FontCanvasHandle := Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle;
  DrawScaledText(LogicalCanvas(TImage(Image)).Handle, MAP.FontCanvasHandle,
    BitmapScale(TImage(Image)), FontIndex, Left, Top, Width, TextAlignment, True, Text,
    TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
  if RefreshAfterDraw <> 0 then
    TImage(@PByteValue(Image)^).Refresh;
end;
{$ELSE}
label
  Finish, InitializeNextLine, CheckRemainingText, ScanLineText, CheckFirstLine, CheckCurrentSpace, CheckOverflow,
  WrapAtLastSpace, FinishLine, AlignWrappedLine, ResetLineWidth, AlignSingleCharacter, BeginRendering, RefreshImage,
  StoreLineCount;
type
  TTextLine = packed record EndIndex, OffsetX: Integer; end;
var
  TargetCanvasHandle, CharacterIndex, BreakOrLineIndex, WidthOrCursorX, LineIndex, SavedWidthOrLineCount: Integer;
  Lines: array[0..9] of TTextLine;
  NoWordBreak, FitsFirstLine: Byte;
begin
  if Length(Text) <= 0 then
    goto Finish;
  TargetCanvasHandle := TImage(@PByteValue(Image)^).Canvas.Handle;
  MAP.FontCanvasHandle := Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle;
  CharacterIndex := 0;
  goto InitializeNextLine;
  repeat
    Inc(CharacterIndex);
  InitializeNextLine:
    Lines[CharacterIndex].EndIndex := 0;
    Lines[CharacterIndex].OffsetX := 0;
  until CharacterIndex = 9;
  CharacterIndex := 1;
  BreakOrLineIndex := 1;
  LineIndex := 0;
  WidthOrCursorX := 0;
  SavedWidthOrLineCount := 0;
  { kept: the loop above already zeroed these fields; dropping the three zero stores changes the generated code. }
  Lines[0].EndIndex := 0;
  Lines[1].EndIndex := 1;
  Lines[0].OffsetX := 0;
  Lines[1].OffsetX := 0;
  NoWordBreak := 1;
  if Length(Text) <= 1 then
    goto AlignSingleCharacter;
CheckRemainingText:
  if Length(Text) <= CharacterIndex then
    goto StoreLineCount;
ScanLineText:
  while (PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])] + WidthOrCursorX <= Width) and
    (Length(Text) > CharacterIndex) do
  begin
    if Text[CharacterIndex] = ' ' then
    begin
      BreakOrLineIndex := CharacterIndex;
      SavedWidthOrLineCount := WidthOrCursorX;
      NoWordBreak := 0;
    end;
    WidthOrCursorX := WidthOrCursorX + PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
    Inc(CharacterIndex);
  end;
CheckFirstLine:
  if (Length(Text) <= CharacterIndex) and (LineIndex = 0) then
    FitsFirstLine := 1
  else
    FitsFirstLine := 0;
  if Length(Text) <= BreakOrLineIndex then
    goto FinishLine;
CheckCurrentSpace:
  if Text[CharacterIndex] = ' ' then
    goto FinishLine;
  if Length(Text) <= CharacterIndex then
    goto FinishLine;
CheckOverflow:
  if PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])] + WidthOrCursorX <= Width then
    goto FinishLine;
WrapAtLastSpace:
  CharacterIndex := BreakOrLineIndex;
  WidthOrCursorX := SavedWidthOrLineCount;
  if NoWordBreak = 1 then
    CharacterIndex := Length(Text);
  Inc(LineIndex);
  Lines[LineIndex].EndIndex := CharacterIndex;
  case TextAlignment of
    TextAlignCenter: Lines[LineIndex].OffsetX := (Width - WidthOrCursorX) div 2;
    TextAlignRight: Lines[LineIndex].OffsetX := Width - WidthOrCursorX;
  else
    Lines[LineIndex].OffsetX := 0;
  end;
  goto ResetLineWidth;
FinishLine:
  if NoWordBreak <> 0 then
    CharacterIndex := Length(Text);
  Inc(LineIndex);
  Lines[LineIndex].EndIndex := CharacterIndex;
  if NoWordBreak <> 0 then
    case TextAlignment of
      TextAlignCenter:
        Lines[LineIndex].OffsetX := (Width - WidthOrCursorX -
          PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])]) div 2;
      TextAlignRight:
        Lines[LineIndex].OffsetX := Width - WidthOrCursorX -
          PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
    else
      Lines[LineIndex].OffsetX := 0;
    end
  else
  begin
    if FitsFirstLine <> 0 then
    begin
      case TextAlignment of
        TextAlignCenter:
          Lines[LineIndex].OffsetX := (Width - WidthOrCursorX -
            PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])]) div 2;
        TextAlignRight:
          Lines[LineIndex].OffsetX := Width - WidthOrCursorX -
            PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
      else
        Lines[LineIndex].OffsetX := 0;
      end;
      goto ResetLineWidth;
    end;
  AlignWrappedLine:
    case TextAlignment of
      TextAlignCenter: Lines[LineIndex].OffsetX := (Width - WidthOrCursorX) div 2;
      TextAlignRight:
        Lines[LineIndex].OffsetX := Width - WidthOrCursorX -
          PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
    else
      Lines[LineIndex].OffsetX := 0;
    end;
  end;
ResetLineWidth:
  WidthOrCursorX := 0;
  goto CheckRemainingText;
StoreLineCount:
  SavedWidthOrLineCount := LineIndex;
  goto BeginRendering;
AlignSingleCharacter:
  LineIndex := 1;
  case TextAlignment of
    1: Lines[LineIndex].OffsetX := (Width - PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[1])]) div 2;
    2: Lines[LineIndex].OffsetX := Width - PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[1])];
  else
    Lines[LineIndex].OffsetX := 0;
  end;
BeginRendering:
  LineIndex := 1;
  WidthOrCursorX := Left + Lines[LineIndex].OffsetX;
  for BreakOrLineIndex := 0 to SavedWidthOrLineCount do
  begin
    for CharacterIndex := Lines[LineIndex - 1].EndIndex + 1 to Lines[LineIndex].EndIndex do
    begin
      WinProcs.BitBlt(TargetCanvasHandle, WidthOrCursorX, Top, 12, 14, MAP.FontCanvasHandle,
        PGlyphByteTable(MAP.FontGlyphColumns)^[Ord(Text[CharacterIndex])] * 12, 0, SRCAND);
      WinProcs.BitBlt(TargetCanvasHandle, WidthOrCursorX, Top, 12, 14, MAP.FontCanvasHandle,
        PGlyphByteTable(MAP.FontGlyphColumns)^[Ord(Text[CharacterIndex])] * 12, FontIndex * 14, SRCINVERT);
      WidthOrCursorX := WidthOrCursorX + PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
    end;
    Inc(LineIndex);
    Top := Top + 14;
    WidthOrCursorX := Left + Lines[LineIndex].OffsetX;
  end;
RefreshImage:
  if RefreshAfterDraw <> 0 then
    TImage(@PByteValue(Image)^).Refresh;
Finish:
end;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x00062972 }
procedure LoadFontMetrics;
const
  MetricLineCount = 32;
  GlyphsPerLine = 8;
  MetricFieldWidth = 5;
var
  LineIndex, GlyphInLine: Integer;
  MetricsFile: Text;
  MetricLine: string;
begin
  {$I-}
  Assign(MetricsFile, MAP.GameDataDirectory + 'fontdat1.dat');
  Reset(MetricsFile);
  for LineIndex := 0 to MetricLineCount - 1 do
  begin
    if not Eof(MetricsFile) then
      ReadLn(MetricsFile, MetricLine)
    else
      Halt(0);
    for GlyphInLine := 0 to GlyphsPerLine - 1 do
    begin
      PGlyphByteTable(MAP.FontGlyphColumns)^[LineIndex * GlyphsPerLine + GlyphInLine] :=
        Byte(StrToInt(Copy(MetricLine, 1, MetricFieldWidth)));
      Delete(MetricLine, 1, MetricFieldWidth);
    end;
  end;
  Close(MetricsFile);
  Assign(MetricsFile, MAP.GameDataDirectory + 'fontdat2.dat');
  Reset(MetricsFile);
  for LineIndex := 0 to MetricLineCount - 1 do
  begin
    if not Eof(MetricsFile) then
      ReadLn(MetricsFile, MetricLine)
    else
      Halt(0);
    for GlyphInLine := 0 to GlyphsPerLine - 1 do
    begin
      PGlyphByteTable(MAP.FontGlyphAdvances)^[LineIndex * GlyphsPerLine + GlyphInLine] :=
        Byte(StrToInt(Copy(MetricLine, 1, MetricFieldWidth)));
      Delete(MetricLine, 1, MetricFieldWidth);
    end;
  end;
  Close(MetricsFile);
  {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x00062b19 }
procedure InitializeFontResources;
begin
  MAP.FontBitmap := Pointer(Graphics.TBitmap.Create);
  Graphics.TBitmap(MAP.FontBitmap).LoadFromFile(MAP.BitmapDirectory + 'font.BMP');
  GetMem(MAP.FontGlyphAdvances, SizeOf(TGlyphByteTable));
  GetMem(MAP.FontGlyphColumns, SizeOf(TGlyphByteTable));
  LoadFontMetrics;
{$IFDEF HD}
  LoadOutlineInks(Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle,
    PGlyphByteTable(MAP.FontGlyphColumns)^[Ord('H')]);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00062b7e }
procedure ReleaseFontResources;
begin
{$IFDEF HD}
  ReleaseOutlineFonts;
{$ENDIF}
  TObject(MAP.FontBitmap).Free;
  FreeMem(MAP.FontGlyphAdvances, SizeOf(TGlyphByteTable));
  FreeMem(MAP.FontGlyphColumns, SizeOf(TGlyphByteTable));
end;

{ ADDRESS: MAIN 0x00062bae }
procedure WriteGameCalendar(var Stream: file);
begin
  WriteCalendarDate(Stream, PCalendarFieldsView(MAP.GameCalendar)^);
end;

{ ADDRESS: MAIN 0x00062bc5 }
procedure ReadGameCalendar(var Stream: file);
begin
  ReadCalendarDate(Stream, PCalendarFieldsView(MAP.GameCalendar)^);
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00062bdc }
procedure InitializeIsometricCoordinateGrid;
type
  PSignedMapPoint = ^TSignedMapPoint;
var
  { Preserve the native 24-byte frame and counters at bp-12 and bp-14. }
  UnusedFrameBytesA: array[0..9] of Byte;
  Col, Row: Integer;
  UnusedFrameBytesB: array[0..9] of Byte;
begin
  MAP.ViewportOriginX := 20;
  MAP.ViewportOriginY := 20;
  PSignedMapPoint(@MAP.SavedMapPointBits)^.X := 20;
  PSignedMapPoint(@MAP.SavedMapPointBits)^.Y := 20;
  for Row := 0 to 60 do
    for Col := 0 to 10 do
    begin
      MAP.IsometricGrid[Col, Row].X := (Row + 1) div 2 + Col;
      MAP.IsometricGrid[Col, Row].Y := -Col + Row div 2;
    end;
end;

{ ADDRESS: MAIN 0x00062c5f }
procedure AllocateMapLayers;
begin
  GetMem(MAP.TerrainHeightMap, TerrainGridBytes);
  GetMem(MAP.TerrainSlopeKindMap, TerrainGridBytes);
  GetMem(MAP.TerrainBaseKindMap, TerrainGridBytes);
  GetMem(MAP.StructureTileKindMap, TerrainGridBytes);
  GetMem(MAP.TileVisualVariantMap, TerrainGridBytes);
  GetMem(MAP.TileOwnerIdMap, TerrainGridBytes);
  GetMem(MAP.TileRatingMap, TerrainGridBytes);
  GetMem(MAP.TileRegionIdHalfMap, RegionIdGridBytes);
  GetMem(MAP.CoarseMapValues, CoarseMapBytes);
end;

{ ADDRESS: MAIN 0x00062ceb }
procedure ReleaseMapLayers;
begin
  FreeMem(MAP.TerrainHeightMap, TerrainGridBytes);
  FreeMem(MAP.TerrainSlopeKindMap, TerrainGridBytes);
  FreeMem(MAP.TerrainBaseKindMap, TerrainGridBytes);
  FreeMem(MAP.StructureTileKindMap, TerrainGridBytes);
  FreeMem(MAP.TileVisualVariantMap, TerrainGridBytes);
  FreeMem(MAP.TileOwnerIdMap, TerrainGridBytes);
  FreeMem(MAP.TileRatingMap, TerrainGridBytes);
  FreeMem(MAP.TileRegionIdHalfMap, RegionIdGridBytes);
  FreeMem(MAP.CoarseMapValues, CoarseMapBytes);
end;

{ ADDRESS: MAIN 0x00062d80 }
procedure AllocateGameDataTables;
begin
  GetMem(MAP.BuildingPositionsPtr, SizeOf(TAllocatedBuildingSpritePositions));
  GetMem(MAP.TileRenderDefinitionsPtr, SizeOf(TAllocatedFootprintTable));
  GetMem(MAP.GraphicResources.GroundPositionsPtr, SizeOf(MAP.TGroundPositionTable));
  GetMem(MAP.GroundNumberTablePtr, SizeOf(MAP.TGroundNumberWords));
  GetMem(MAP.GraphicResources.GraphicPositionsPtr, SizeOf(MAP.TGraphicPositionTable));
  GetMem(MAP.TerrainPositionTables.RoadPositionsPtr, SizeOf(MAP.TRoadPositionTable));
  GetMem(MAP.TerrainPositionTables.RiverPositionsPtr, SizeOf(MAP.TRiverPositionTable));
  GetMem(MAP.BuildingPricesPtr, SizeOf(TAllocatedBuildingPriceTable));
  GetMem(MAP.BuildingAttributesPtr, SizeOf(TAllocatedPlacementRuleTable));
  GetMem(MAP.StatusMessagesPtr, SizeOf(TStatusMessageTable));
  GetMem(MAP.BuildingShortNamesPtr, SizeOf(MAP.TBuildingNameRows));
  GetMem(MAP.BuildingLongNamesPtr, SizeOf(MAP.TBuildingNameRows));
  GetMem(MAP.BuildingCategoryNamesPtr, SizeOf(MAP.TBuildingCategoryNameRows));
end;

{ ADDRESS: MAIN 0x00062e48 }
procedure LoadGameDataTables;
begin
  MONITOR.LoadBuildingPositions;
  MONITOR.LoadBuildingNumbers;
  MONITOR.LoadGroundPositions;
  MONITOR.LoadGroundNumbers;
  MONITOR.LoadGraphicPositions;
  MONITOR.LoadRoadPositions;
  MONITOR.LoadRiverPositions;
  MONITOR.LoadBuildingPrices;
  MONITOR.LoadBuildingData;
  MONITOR.LoadErrorMessages;
  MONITOR.LoadBuildingNames;
  MONITOR.LoadBuildingCategoryNames;
end;

{ ADDRESS: MAIN 0x00062e89 }
procedure InitializeGameDataTables;
begin
  AllocateGameDataTables;
  LoadGameDataTables;
end;

{ ADDRESS: MAIN 0x00062e94 }
procedure ReleaseGameDataTables;
begin
  FreeMem(MAP.BuildingPositionsPtr, SizeOf(TAllocatedBuildingSpritePositions));
  FreeMem(MAP.TileRenderDefinitionsPtr, SizeOf(TAllocatedFootprintTable));
  FreeMem(MAP.GraphicResources.GroundPositionsPtr, SizeOf(MAP.TGroundPositionTable));
  FreeMem(MAP.GroundNumberTablePtr, SizeOf(MAP.TGroundNumberWords));
  FreeMem(MAP.GraphicResources.GraphicPositionsPtr, SizeOf(MAP.TGraphicPositionTable));
  FreeMem(MAP.TerrainPositionTables.RoadPositionsPtr, SizeOf(MAP.TRoadPositionTable));
  FreeMem(MAP.TerrainPositionTables.RiverPositionsPtr, SizeOf(MAP.TRiverPositionTable));
  FreeMem(MAP.BuildingShortNamesPtr, SizeOf(MAP.TBuildingNameRows));
  FreeMem(MAP.BuildingLongNamesPtr, SizeOf(MAP.TBuildingNameRows));
  FreeMem(MAP.BuildingCategoryNamesPtr, SizeOf(MAP.TBuildingCategoryNameRows));
  FreeMem(MAP.BuildingPricesPtr, SizeOf(TAllocatedBuildingPriceTable));
  FreeMem(MAP.BuildingAttributesPtr, SizeOf(TAllocatedPlacementRuleTable));
  FreeMem(MAP.StatusMessagesPtr, SizeOf(TStatusMessageTable));
end;

{ ADDRESS: MAIN 0x0006307a }
procedure LoadGameBitmaps;
begin
  MAP.SharedBitmapSlots.SceneBackgroundBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.AdditionalBitmapSlots.AutoBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.InfoStripBackgroundBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.StatusStripBackgroundBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.DisabledButtonBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.ButtonBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.VerticalTrackBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.HorizontalTrackBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.ThumbBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.UpPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.DownPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.LeftScrollPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.RightScrollPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.AdditionalBitmapSlots.GroundAnimationBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.PalmAtlasBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.AircraftAtlasBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.GroundAtlasBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas1Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas6Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas5Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas9Bitmap := Pointer(Graphics.TBitmap.Create);
  WASNUN.UpdateProgressPercent(9, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'second.bmp');
  WASNUN.UpdateProgressPercent(11, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.AutoBitmap).LoadFromFile(MAP.BitmapDirectory + 'auto.bmp');
  WASNUN.UpdateProgressPercent(13, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'statusle.bmp');
  WASNUN.UpdateProgressPercent(15, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'infolei.bmp');
  WASNUN.UpdateProgressPercent(16, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).LoadFromFile(MAP.BitmapDirectory + 'buttoff.bmp');
  WASNUN.UpdateProgressPercent(18, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.ButtonBitmap).LoadFromFile(MAP.BitmapDirectory + 'button.bmp');
  Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).LoadFromFile(MAP.BitmapDirectory + 'scronosu.BMP');
  WASNUN.UpdateProgressPercent(20, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).LoadFromFile(MAP.BitmapDirectory + 'scroweos.BMP');
  WASNUN.UpdateProgressPercent(22, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).LoadFromFile(MAP.BitmapDirectory + 'scroll1.BMP');
  WASNUN.UpdateProgressPercent(24, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutno.BMP');
  WASNUN.UpdateProgressPercent(25, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutsu.BMP');
  WASNUN.UpdateProgressPercent(26, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.LeftScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutwe.BMP');
  WASNUN.UpdateProgressPercent(27, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.RightScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutos.BMP');
  WASNUN.UpdateProgressPercent(28, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimationBitmap).LoadFromFile(MAP.BitmapDirectory + 'groundan.BMP');
  WASNUN.UpdateProgressPercent(30, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap).LoadFromFile(MAP.BitmapDirectory + 'granim2.BMP');
  WASNUN.UpdateProgressPercent(33, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.PalmAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxPalm2.BMP');
  WASNUN.UpdateProgressPercent(35, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.AircraftAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxflug.BMP');
  WASNUN.UpdateProgressPercent(37, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.GroundAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxgroun.BMP');
  WASNUN.UpdateProgressPercent(40, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus1.BMP');
  WASNUN.UpdateProgressPercent(42, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus6.BMP');
  WASNUN.UpdateProgressPercent(45, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus5.BMP');
  WASNUN.UpdateProgressPercent(47, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus9.BMP');
end;

{ ADDRESS: MAIN 0x000636e5 }
procedure InitializeGameSubsystems;
begin
  Screen.Cursor := crNoDrop;
  MAP.ActiveMapToolMode := MapToolPointer;
  DATEN.ResetModeButtonStates;
  MAP.GameCalendar := New(PNativeCalendarState, Initialize);
  WASNUN.UpdateProgressPercent(55, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  ABRECHNE.InitializeAccountingTables;
  WASNUN.UpdateProgressPercent(57, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  ANIM.InitializeAnimationSubsystem;
  WASNUN.UpdateProgressPercent(60, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUEN.InitializeBuildState;
  WASNUN.UpdateProgressPercent(62, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SABOTAGE.LoadSabotageData;
  WASNUN.UpdateProgressPercent(65, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DATMENU.ResetFileMenuState;
  WASNUN.UpdateProgressPercent(67, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  WORLDOBJ.InitializeFinanceAndRegionState;
  WASNUN.UpdateProgressPercent(70, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  MONITOR.LoadNewsMonitorResources;
  WASNUN.UpdateProgressPercent(72, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  AUKTION.LoadAuctionTextResources;
  WASNUN.UpdateProgressPercent(75, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUMENU.InitializeBuildMenu(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
  WASNUN.UpdateProgressPercent(77, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  UEMAP2.InitializeOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  WASNUN.UpdateProgressPercent(80, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  INFOBOXU.InitializeInfoBox(PByteValue(MAP.InfoBoxFormPtr)^);
  WASNUN.UpdateProgressPercent(82, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  GELDMENU.InitializeFinanceWindow(MAP.FinanceMenuFormPtr^);
  WASNUN.UpdateProgressPercent(85, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DATEN.AllocateAndLoadTimedEvents;
  WASNUN.UpdateProgressPercent(90, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DARSTELL.AllocateAndLoadRenderTables;
  WASNUN.UpdateProgressPercent(92, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SOUND.AllocateSabotageAndBuildingEventBuffers;
  WASNUN.UpdateProgressPercent(94, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUMENU.ResetMidiPlaylist;
  WASNUN.UpdateProgressPercent(96, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  HELP.InitializeContextHintWindow(@DATMENU.TImageBitmapFormView(MAP.ContextHintFormSlot.FormPointer^));
  WASNUN.UpdateProgressPercent(98, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  HIGHSCOR.InitializeHighScoreResources(@Byte(MAP.HighscoreFormPtr^));
  WASNUN.UpdateProgressPercent(99, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  KOMPASS.TKompassform(MAP.CompassFormPtr).InitializeCompass;
  Screen.Cursor := crDefault;
end;
{$F+}

{ ADDRESS: MAIN 0x000638a3 }
procedure InitializeGameResources;
begin
  Randomize;
  DUMMY.InitializeDummyCloseImage(DummyFormPtr^);
  DATEN.InitializeEconomyAndWindowTable;
  InitializeMapDataGrids;
  AllocateMapLayers;
  InitializeGameDataTables;
  InitializeIsometricCoordinateGrid;
  InitializeFontResources;
  InitializeWaveMixer;
  ENDE.InitializeCommonTextResources;
end;

{ ADDRESS: MAIN 0x000638da }
procedure ReleaseGameResources;
begin
  ReleaseGameDataTables;
  ReleaseMapDataGrids;
  ReleaseMapLayers;
  DATEN.FreeEconomyModelBuffers;
  STATEIO.GameResourceShutdownHook;
  ReleaseFontResources;
  ShutdownWaveMixer;
  ENDE.ReleaseCommonTextResources;
  DUMMY.ReleaseDummyCloseImage(DummyFormPtr^);
end;

{ ADDRESS: MAIN 0x0006390e }
procedure GenerateMapWithBusyCursor;
begin
  Screen.Cursor := crNoDrop;
  MAP.InitializeMapTerrain;
  Screen.Cursor := crDefault;
end;

{ ADDRESS: MAIN 0x00063932 }
procedure LoadGameResources;
begin
  WASNUN.UpdateProgressPercent(1, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  LoadGameDataTables;
  WASNUN.UpdateProgressPercent(7, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  LoadGameBitmaps;
  WASNUN.UpdateProgressPercent(50, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  InitializeGameSubsystems;
  WASNUN.UpdateProgressPercent(100, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
end;

{ The original frees neither StatusStripBackgroundBitmap nor GroundAnimation2Bitmap here, although
  LoadGameBitmaps creates both; they stay allocated until the program exits. }
{ ADDRESS: MAIN 0x00063974 }
procedure ReleaseGameSession;
begin
  DATEN.ActorFrameEnabled := 0;
  SCHIRM.PauseMainAnimationTimer;
  TForm(MAP.FileMenuState.FormPtr).Hide;
  SABOTAGE.FreeSabotageData;
  BAUMENU.ReleaseBuildMenuTables(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
  WORLDOBJ.ReleaseRegionAndActorState;
  ANIM.ReleaseAnimationSubsystem;
  BAUEN.ReleaseBuildState;
  MONITOR.FreeNewsMonitorResources;
  AUKTION.FreeAuctionTextResources;
  UEMAP2.ReleaseOverviewWindowAssets(UEMAP2.TOverviewWindowView(MAP.OverviewMapFormPtr^));
  INFOBOXU.FreeInfoBoxResources(TForm(@PByteValue(MAP.InfoBoxFormPtr)^));
  BAUMENU.CloseMidiPlayer;
  GELDMENU.ReleaseFinanceWindowResources(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  ABRECHNE.FreeAccountingTables;
  DATEN.FreeTimedEventsTable;
  SOUND.FreeSabotageBuffer;
  DARSTELL.FreeRenderTables;
  HELP.ReleaseContextHintBitmap(@DATMENU.TImageBitmapFormView(MAP.ContextHintFormSlot.FormPointer^));
  HIGHSCOR.ReleaseHighScoreResources(@PByteValue(MAP.HighscoreFormPtr)^);
  KOMPASS.ReleaseCompassWindowResources(MAP.CompassFormPtr^);
  FreeMem(MAP.GameCalendar, SizeOf(TCalendarState));
  TObject(MAP.SharedBitmapSlots.PalmAtlasBitmap).Free;
  TObject(MAP.SharedBitmapSlots.AircraftAtlasBitmap).Free;
  TObject(MAP.SharedBitmapSlots.GroundAtlasBitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.UpPressedBitmap).Free;
  TObject(MAP.SharedBitmapSlots.DownPressedBitmap).Free;
  TObject(MAP.LeftScrollPressedBitmap).Free;
  TObject(MAP.RightScrollPressedBitmap).Free;
  TObject(MAP.SharedBitmapSlots.SceneBackgroundBitmap).Free;
  TObject(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap).Free;
  TObject(MAP.SharedBitmapSlots.DisabledButtonBitmap).Free;
  TObject(MAP.SharedBitmapSlots.ButtonBitmap).Free;
  TObject(MAP.SharedBitmapSlots.VerticalTrackBitmap).Free;
  TObject(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Free;
  TObject(MAP.SharedBitmapSlots.ThumbBitmap).Free;
  TObject(MAP.AdditionalBitmapSlots.AutoBitmap).Free;
  TObject(MAP.AdditionalBitmapSlots.GroundAnimationBitmap).Free;
  ReleaseGameResources;
end;
{$ENDIF}
end.
