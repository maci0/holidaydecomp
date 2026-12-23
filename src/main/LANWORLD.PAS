unit LANWORLD;

interface

{$IFDEF MULTIPLAYER}
uses Windows, LANCODE;

procedure CaptureWorld(var Data: AnsiString);
procedure CaptureFigures(var Figures: TLanFigures);
{ Previous is the last world applied, or empty, and Changes what differs from it. Only that is checked and installed. }
function ApplyWorld(const Data, Previous: AnsiString; Changes: TLanCoder): Boolean;
{ False if they are damaged. }
function ShowFigures(const Figures: TLanFigures): Boolean;
{ Puts the figures last shown back, turned as the map is now. }
procedure RefreshWorldActors;

type
  TWorldTile = record
    X, Y: Integer;
    Terrain: Boolean; { height, ground or slope changed, which neighboring tiles show as well }
    RatingOnly: Boolean;
  end;

var
  HostActiveCompany, WorldStatusLocale: Byte;
  WorldStatus: string[255];
  WorldStatusSerial: LongWord;
  WorldStatusCode, WorldStatusTileX, WorldStatusTileY: Word;
  WorldError: string;
  WorldBalanceChanged, WorldDateChanged: Boolean; { by the last world }
  { What else the last world changed. WorldMapChanged means the whole map, WorldTiles single tiles of it. }
  WorldMapChanged, WorldFinanceChanged, WorldRulesChanged: Boolean;
  WorldTileCount: Integer;
  WorldTiles: array of TWorldTile;
{$ENDIF}

implementation

{$IFDEF MULTIPLAYER}
uses SysUtils, ANIM, DARSTELL, DATEN, GELDMENU, GFX, MAP, SCHLUSS;

const
  WorldVersion = 5;
  LastBuildingKind = 126;
  LastTimeUnit = 7;
  LargestCurrencyFactor = 1000;
  LastActorSprite = 682;
  FirstWorldActor = ActorSlotHighWaterStart;
  MaxWorldActors = LastActorSlotIndex - FirstWorldActor + 1;
  MaxWorldNodes = (LastMapTileIndex + 1) * (LastMapTileIndex + 1);

type
  { The host's prices and building data. The players may have different game data: the German CD, the English CD, the free
    assets or a mix. The guest shows and compares amounts with these. }
  TWorldRules = packed record
    Prices: GFX.TBuildingPriceTable;
    Buildings: GFX.TPlacementTileRuleTable;
    Finance: TFinanceTerms;
    RaiseToOne, RaiseAboveOne, LowerToZero, LowerAboveZero: LongInt;
    Construction: MAP.TConstructionCosts;
    PalmRemoval, UnevenGround, FixedCharge, StatisticsDivisor: LongInt;
    StatisticsMatrix: TEconomyStatisticsMatrix;
    CurrencyFactor: LongInt;
    CoarseExtent, StructureExtent: Byte;
  end;

  TWorldHeader = packed record
    Version: Word;
    ActiveCompany, Outcome, CompanyCount, StormSurge: Byte;
    Locale, Day, Month: Byte;
    StatusText: string[255];
    StatusSerial: LongWord;
    StatusCode, StatusTileX, StatusTileY: Word;
    Year: Word;
    OwnerColors: array[0..8] of Byte;
    PlayerNames: array[1..8] of string[32];
    Ledger: TActorLedgerAndWaveView;
    AdvertisingLevels, Ratings: array[1..8] of Byte;
    Renovation: array[0..1] of Byte;
    Accounts1, Accounts2: TFinanceAccountValues;
    History: TFinanceHistoryTable;
    Rules: TWorldRules;
    PlacementCount, FirstCount, SecondCount, RegionCount: Word;
  end;

  TWorldMap = packed record
    Height, Ground, Structure, Slope, Variant, Owner, Rating: TTileByteGrid;
    Coarse: TCoarseMapValues;
    Region: TTileWordGrid;
  end;
  PWorldMap = ^TWorldMap;

  TPlacement = packed record
    X, Y, Ticks: Word;
    Kind, Category: Byte;
  end;

  TBuilding = packed record
    X, Y: Word;
    Kind, Age, Distance, Condition: Byte;
    Count: SmallInt;
    UnitValue: LongInt;
    ValueScore: Byte;
  end;

  TRegion = packed record
    Id: Word;
    LandTileCount: Word;
    CompositePercent: Byte;
    BoardTotal: LongInt;
  end;

  PRegionLink = ^PRegionState;
  PPlacementLink = ^PPlacementNode;

  PFirstBuilding = ^TFirstBuilding;
  PFirstBuildingLink = ^PFirstBuilding;
  TFirstBuilding = packed record
    Kind, Age, Distance: Byte;
    X, Y: Word;
    Condition: Byte;
    Next: PFirstBuilding;
    Padding: array[0..3] of Byte;
    Count: SmallInt;
    UnitValue: LongInt;
    Score: Byte;
    Tail: array[0..20] of Byte;
  end;

  PSecondBuilding = ^TSecondBuilding;
  PSecondBuildingLink = ^PSecondBuilding;
  TSecondBuilding = packed record
    Kind, Age, Distance: Byte;
    X, Y: Word;
    Condition: Byte;
    Next: PSecondBuilding;
    Padding: array[0..8] of Byte;
    Count: Byte;
    UnitValue: LongInt;
    Score: Byte;
  end;

const
  FirstBuildingSizeCheck = 1 div Ord(SizeOf(TFirstBuilding) = FirstRegionChildNodeBytes);
  SecondBuildingSizeCheck = 1 div Ord(SizeOf(TSecondBuilding) = SecondRegionChildNodeBytes);
  { LANCODE knows these layouts only by their sizes. }
  HeaderSizeCheck = 1 div Ord(SizeOf(TWorldHeader) = LanHeaderBytes);
  MapSizeCheck = 1 div Ord(SizeOf(TWorldMap) = LanMapBytes);
  PlacementSizeCheck = 1 div Ord(SizeOf(TPlacement) = 8);
  BuildingSizeCheck = 1 div Ord(SizeOf(TBuilding) = 15);
  RegionSizeCheck = 1 div Ord(SizeOf(TRegion) = 9);
  SlotSizeCheck = 1 div Ord(LastActorSlotIndex = LastLanSlot);

var
  ShownFigures: TLanFigures;
  PlacementHead: PPlacementNode absolute MAP.PlacementHeadOffset;
  FirstHead: PFirstBuilding absolute MAP.FirstRegionChildHeadOffset;
  SecondHead: PSecondBuilding absolute MAP.SecondRegionChildHeadOffset;
  RegionHead: PRegionState absolute MAP.RegionHeadOffset;

function WorldBytes(const Header: TWorldHeader): Integer;
begin
  Result := SizeOf(Header) + SizeOf(TWorldMap) + Integer(Header.PlacementCount) * SizeOf(TPlacement) +
    (Integer(Header.FirstCount) + Integer(Header.SecondCount)) * SizeOf(TBuilding) +
    Integer(Header.RegionCount) * SizeOf(TRegion);
end;

{ The visible figures as they stand on a map that faces north. Turning the map works out the place on the tile and the
  picture of some kinds, so those are left out. }
procedure CaptureFigures(var Figures: TLanFigures);
const
  PlacedKinds = [17..22, 32..36, HelicopterActorKind];
var
  SavedSlots: PObjectSlotViews;
  SavedFacing: ShortInt;
  Index, Count: Integer;
begin
  SetLength(Figures, MaxWorldActors);
  SavedSlots := nil;
  SavedFacing := MapFacing;
  if SavedFacing <> 0 then
  begin
    New(SavedSlots);
    SavedSlots^ := Slots^;
    MapFacing := 0;
    ANIM.RefreshActorsForViewRotation;
  end;
  Count := 0;
  for Index := FirstWorldActor to LastActorSlotIndex do
    if (Slots^[Index].Visible = 1) and (Slots^[Index].Kind <> 0) then
    begin
      with Figures[Count], PActorStates(Slots)^[Index] do
      begin
        Slot := Index;
        Figures[Count].Kind := Slots^[Index].Kind;
        SkipOcclusion := Byte(SkipOcclusionAndTileCleanup <> 0);
        Value := KindSpecificValue;
        Parts[fpTileX] := TileX;
        Parts[fpTileY] := TileY;
        Parts[fpSelector] := KindSpecificSelector;
        Parts[fpState] := KindSpecificState;
        Parts[fpSprite] := SpriteIndex;
        Parts[fpPixelX] := PixelOffsetX;
        Parts[fpPixelY] := PixelOffsetY;
        Parts[fpSecond] := 0;
        Parts[fpTail] := 0;
        if Slots^[Index].Kind in PlacedKinds then
        begin
          Parts[fpSprite] := 0;
          Parts[fpPixelX] := 0;
          Parts[fpPixelY] := 0;
        end;
        case Slots^[Index].Kind of
          53..56: Parts[fpSecond] := KindSpecificSecondWord;
          HelicopterActorKind: Parts[fpTail] := KindSpecificTailWord;
        end;
      end;
      Inc(Count);
    end;
  SetLength(Figures, Count);
  if SavedSlots <> nil then
  begin
    MapFacing := SavedFacing;
    Slots^ := SavedSlots^;
    Dispose(SavedSlots);
  end;
end;

procedure CaptureRules(var Rules: TWorldRules);
begin
  Rules.Prices := GFX.PBuildingPriceTable(BuildingPricesPtr)^;
  Rules.Buildings := GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^;
  Rules.Finance := FinanceTerms;
  Rules.RaiseToOne := TerrainRaiseToOneCost;
  Rules.RaiseAboveOne := TerrainRaiseAboveOneCost;
  Rules.LowerToZero := TerrainLowerToZeroCost;
  Rules.LowerAboveZero := TerrainLowerAboveZeroCost;
  Rules.Construction := MAP.ConstructionCosts;
  Rules.PalmRemoval := PalmRemovalCost;
  Rules.UnevenGround := EconomyModelState.Statistics.UnevenGroundCost;
  Rules.FixedCharge := EconomyModelState.Statistics.FixedCharge;
  Rules.StatisticsDivisor := EconomyModelState.Statistics.StatisticsDivisor;
  Rules.StatisticsMatrix := EconomyModelState.Statistics.StatisticsMatrix^;
  Rules.CurrencyFactor := CurrencyDisplayState.Factor;
  Rules.CoarseExtent := CoarseMapEffectExtent;
  Rules.StructureExtent := Byte(StructureClassEffectExtent);
end;

{ What a building is and where it may stand must match the guest's own data, which places and draws it. }
function ValidRules(const Rules: TWorldRules): Boolean;
var
  Kind: Integer;
begin
  Result := False;
  if (Rules.CurrencyFactor < 1) or (Rules.CurrencyFactor > LargestCurrencyFactor) or (Rules.StatisticsDivisor < 1) then Exit;
  for Kind := 0 to LastBuildingKind do
    with GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind] do
      if (Rules.Buildings[Kind].ClassID <> ClassID) or
        (Rules.Buildings[Kind].BuildChoiceExclusionCode <> BuildChoiceExclusionCode) or
        (Rules.Buildings[Kind].TerrainPlacementRule <> TerrainPlacementRule) or
        (Rules.Buildings[Kind].SlopePlacementRule <> SlopePlacementRule) or
        ((Rules.Buildings[Kind].Capacity > 0) <> (Capacity > 0)) or
        (Rules.Buildings[Kind].Category > LastTimeUnit) then
      begin
        WorldError := 'game data, building ' + IntToStr(Kind);
        Exit;
      end;
  Result := True;
end;

procedure ApplyRules(const Rules: TWorldRules);
begin
  GFX.PBuildingPriceTable(BuildingPricesPtr)^ := Rules.Prices;
  GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^ := Rules.Buildings;
  FinanceTerms := Rules.Finance;
  TerrainRaiseToOneCost := Rules.RaiseToOne;
  TerrainRaiseAboveOneCost := Rules.RaiseAboveOne;
  TerrainLowerToZeroCost := Rules.LowerToZero;
  TerrainLowerAboveZeroCost := Rules.LowerAboveZero;
  MAP.ConstructionCosts := Rules.Construction;
  PalmRemovalCost := Rules.PalmRemoval;
  EconomyModelState.Statistics.UnevenGroundCost := Rules.UnevenGround;
  EconomyModelState.Statistics.FixedCharge := Rules.FixedCharge;
  EconomyModelState.Statistics.StatisticsDivisor := Rules.StatisticsDivisor;
  EconomyModelState.Statistics.StatisticsMatrix^ := Rules.StatisticsMatrix;
  CurrencyDisplayState.Factor := Rules.CurrencyFactor;
  CoarseMapEffectExtent := Rules.CoarseExtent;
  StructureClassEffectExtent := Rules.StructureExtent;
end;

procedure CaptureWorld(var Data: AnsiString);
var
  Header: TWorldHeader;
  Grids: PWorldMap;
  Calendar: PCalendarFieldsView;
  Finance: PFinanceWindowStateView;
  Placement: PPlacementNode;
  First: PFirstBuilding;
  Second: PSecondBuilding;
  Region: PRegionState;
  PlacementData: TPlacement;
  BuildingData: TBuilding;
  RegionData: TRegion;
  I, Cursor: Integer;

  procedure Write(const Value; Bytes: Integer);
  begin
    Move(Value, Data[Cursor], Bytes);
    Inc(Cursor, Bytes);
  end;

begin
  FillChar(Header, SizeOf(Header), 0);
  Header.Version := WorldVersion;
  Header.ActiveCompany := ActiveCompany;
  Header.Outcome := LanOutcome;
  Header.CompanyCount := ActorCountBytes[LastConfiguredActorIndex];
  Header.StormSurge := Byte(StormSurgeActive <> 0);
  Calendar := PCalendarFieldsView(GameCalendar);
  Header.Locale := LocaleMode;
  Header.StatusText := LanCompanyStatus;
  Header.StatusSerial := LanCompanyStatusSerial;
  Header.StatusCode := LanCompanyStatusCode;
  Header.StatusTileX := LanCompanyStatusTileX;
  Header.StatusTileY := LanCompanyStatusTileY;
  Header.Day := Calendar^.Day;
  Header.Month := Calendar^.Month;
  Header.Year := Calendar^.Year;
  for I := 1 to 8 do Header.OwnerColors[I] := OwnerColorState.PlayerColorOrder[I - 1];
  for I := 1 to Header.CompanyCount do
  begin
    Header.PlayerNames[I] := TileOwnerDisplayNames[I];
    Header.Ledger.Balances[I] := ActorLedgerAndWave.Balances[I];
    Header.Ledger.LoanBalances[I] := ActorLedgerAndWave.LoanBalances[I];
    Header.Ledger.LoanCharges[I] := ActorLedgerAndWave.LoanCharges[I];
    Header.Ledger.ClassZeroCounts[I] := ActorLedgerAndWave.ClassZeroCounts[I];
    Header.AdvertisingLevels[I] := MinInt32(7, ActorStatusPtr^.AdvertisingLevels[I]);
    Header.Ratings[I] := ActorStatusPtr^.Ratings[I];
  end;
  for I := 0 to 1 do Header.Renovation[I] := RenovationPeriods[I];
  CopyLanFinanceAccounts(Header.Accounts1, Header.Accounts2);
  Finance := PFinanceWindowStateView(FinanceMenuFormPtr);
  Header.History := Finance^.HistoryGraphs^;
  CaptureRules(Header.Rules);
  Header.PlacementCount := PlacementNodeCount;
  Header.FirstCount := FirstRegionChildCount;
  Header.SecondCount := SecondRegionChildCount;
  Header.RegionCount := HighestRegionId;
  SetLength(Data, WorldBytes(Header));
  Cursor := 1;
  Write(Header, SizeOf(Header));
  Grids := PWorldMap(@Data[Cursor]);
  Grids^.Height := TerrainHeightMap^;
  Grids^.Ground := TerrainBaseKindMap^;
  Grids^.Structure := StructureTileKindMap^;
  Grids^.Slope := TerrainSlopeKindMap^;
  Grids^.Variant := TileVisualVariantMap^;
  Grids^.Owner := TileOwnerIdMap^;
  Grids^.Rating := TileRatingMap^;
  Grids^.Coarse := CoarseMapValues^;
  Grids^.Region := TileRegionIdHalfMap^;
  Inc(Cursor, SizeOf(TWorldMap));
  Placement := PlacementHead;
  for I := 1 to Header.PlacementCount do
  begin
    PlacementData.X := Placement^.CellX;
    PlacementData.Y := Placement^.CellY;
    PlacementData.Ticks := Placement^.TicksRemaining;
    PlacementData.Kind := Placement^.Kind;
    PlacementData.Category := Placement^.CategoryIndex;
    Write(PlacementData, SizeOf(PlacementData));
    Placement := Placement^.Next;
  end;
  First := FirstHead;
  for I := 1 to Header.FirstCount do
  begin
    BuildingData.X := First^.X;
    BuildingData.Y := First^.Y;
    BuildingData.Kind := First^.Kind;
    BuildingData.Age := First^.Age;
    BuildingData.Distance := First^.Distance;
    BuildingData.Condition := First^.Condition;
    BuildingData.Count := First^.Count;
    BuildingData.UnitValue := First^.UnitValue;
    BuildingData.ValueScore := First^.Score;
    Write(BuildingData, SizeOf(BuildingData));
    First := First^.Next;
  end;
  Second := SecondHead;
  for I := 1 to Header.SecondCount do
  begin
    BuildingData.X := Second^.X;
    BuildingData.Y := Second^.Y;
    BuildingData.Kind := Second^.Kind;
    BuildingData.Age := Second^.Age;
    BuildingData.Distance := Second^.Distance;
    BuildingData.Condition := Second^.Condition;
    BuildingData.Count := Second^.Count;
    BuildingData.UnitValue := Second^.UnitValue;
    BuildingData.ValueScore := Second^.Score;
    Write(BuildingData, SizeOf(BuildingData));
    Second := Second^.Next;
  end;
  Region := RegionHead;
  for I := 1 to Header.RegionCount do
  begin
    RegionData.Id := Region^.RegionId;
    RegionData.LandTileCount := Region^.LandTileCount;
    RegionData.CompositePercent := Region^.CompositePercent;
    RegionData.BoardTotal := Region^.Board1.Total;
    Write(RegionData, SizeOf(RegionData));
    Region := Region^.Next;
  end;
  Assert(Cursor = Length(Data) + 1);
end;

procedure RefreshWorldActors;
var
  I: Integer;
begin
  FillChar(Slots^[FirstWorldActor], MaxWorldActors * SizeOf(TObjectSlotView), 0);
  for I := 0 to High(ShownFigures) do
    with ShownFigures[I], PActorStates(Slots)^[Slot] do
    begin
      Slots^[Slot].Kind := ShownFigures[I].Kind;
      Visible := 1;
      SkipOcclusionAndTileCleanup := SkipOcclusion;
      KindSpecificValue := Value;
      TileX := Parts[fpTileX];
      TileY := Parts[fpTileY];
      KindSpecificSelector := Parts[fpSelector];
      KindSpecificState := Parts[fpState];
      SpriteIndex := Parts[fpSprite];
      PixelOffsetX := Parts[fpPixelX];
      PixelOffsetY := Parts[fpPixelY];
      KindSpecificSecondWord := Parts[fpSecond];
      KindSpecificTailWord := Parts[fpTail];
    end;
  ANIM.RefreshActorsForViewRotation;
end;

procedure ListChangedTiles(const Before, After: TWorldMap; Changes: TLanCoder);
var
  I: Integer;
begin
  WorldTileCount := Changes.ChangedCellCount;
  if Length(WorldTiles) < WorldTileCount then SetLength(WorldTiles, WorldTileCount);
  for I := 0 to WorldTileCount - 1 do
    with WorldTiles[I] do
    begin
      X := Changes.ChangedCells[I] div LanSide;
      Y := Changes.ChangedCells[I] mod LanSide;
      Terrain := (Before.Height[X, Y] <> After.Height[X, Y]) or (Before.Ground[X, Y] <> After.Ground[X, Y]) or
        (Before.Slope[X, Y] <> After.Slope[X, Y]);
      RatingOnly := not Terrain and (Before.Structure[X, Y] = After.Structure[X, Y]) and
        (Before.Variant[X, Y] = After.Variant[X, Y]) and (Before.Owner[X, Y] = After.Owner[X, Y]);
    end;
end;

{ True if the lists hold the same buildings in the same places and no other building came or went on the map. }
function SameBuildings(const Data, Previous: AnsiString; Changes: TLanCoder): Boolean;
var
  Header, Before: ^TWorldHeader;
  Grids, OldGrids: PWorldMap;
  I, X, Y, Cursor: Integer;

  function SameKeys(Count, RecordBytes, KeyBytes: Integer): Boolean;
  var
    I: Integer;
  begin
    Result := False;
    for I := 1 to Count do
    begin
      if not CompareMem(@Data[Cursor], @Previous[Cursor], KeyBytes) then Exit;
      Inc(Cursor, RecordBytes);
    end;
    Result := True;
  end;

begin
  Result := False;
  Header := @Data[1];
  Before := @Previous[1];
  if not CompareMem(@Header^.PlacementCount, @Before^.PlacementCount, SizeOf(TLanCounts)) then Exit;
  Grids := @Data[1 + SizeOf(TWorldHeader)];
  OldGrids := @Previous[1 + SizeOf(TWorldHeader)];
  for I := 0 to Changes.ChangedCellCount - 1 do
  begin
    X := Changes.ChangedCells[I] div LanSide;
    Y := Changes.ChangedCells[I] mod LanSide;
    if (Grids^.Structure[X, Y] <> OldGrids^.Structure[X, Y]) and
      not ((Grids^.Structure[X, Y] in DATEN.TerrainDisplayStructureKinds) and
      (OldGrids^.Structure[X, Y] in DATEN.TerrainDisplayStructureKinds)) then Exit;
    { The variant tells which part of the building a tile holds. }
    if not (Grids^.Structure[X, Y] in DATEN.TerrainDisplayStructureKinds) and
      (Grids^.Variant[X, Y] <> OldGrids^.Variant[X, Y]) then Exit;
  end;
  if Changes.ListsChanged then
  begin
    Cursor := 1 + SizeOf(TWorldHeader) + SizeOf(TWorldMap);
    { Each record starts with its place. The kind follows it, in a placement after the ticks. }
    for I := 0 to Integer(Header^.PlacementCount) - 1 do
      if Data[Cursor + I * SizeOf(TPlacement) + 6] <> Previous[Cursor + I * SizeOf(TPlacement) + 6] then Exit;
    if not SameKeys(Header^.PlacementCount, SizeOf(TPlacement), 4) or
      not SameKeys(Integer(Header^.FirstCount) + Header^.SecondCount, SizeOf(TBuilding), 5) or
      not SameKeys(Header^.RegionCount, SizeOf(TRegion), 2) then Exit;
  end;
  Result := True;
end;

{ The values with which turning the map looks up a figure's place and picture. }
function ValidFigure(const Figure: TLanFigure): Boolean;
const
  PlaneBankFrames = 31;
  LastPlaneFrame = 16 * PlaneBankFrames - 1;
  ShadowSlots = 100; { a plane's or helicopter's shadow lies this far behind it }
begin
  with Figure do
  begin
    Result := (Slot >= FirstWorldActor) and (Slot <= LastActorSlotIndex) and (Kind <> 0) and
      (Word(Parts[fpSprite]) <= LastActorSprite);
    if Result then
      case Kind of
        7..9: Result := (Slot <= LastActorSlotIndex - ShadowSlots) and (Word(Parts[fpState]) < 16) and (Value >= 0) and
          (Value <= LastPlaneFrame - Parts[fpState] * PlaneBankFrames);
        17..22: Result := (Word(Parts[fpState]) <= High(TByteAnimationFrameTable)) and (Value >= 0) and
          (Value <= High(TByteAnimationFrameRow));
        32..36, HelicopterActorKind: Result := (Word(Parts[fpSelector]) < 8) and (Value >= 0) and (Value < 16) and
          ((Kind <> HelicopterActorKind) or (Slot <= LastActorSlotIndex - ShadowSlots));
        53..58: Result := Word(Parts[fpState]) <= 40;
      end;
  end;
end;

function ShowFigures(const Figures: TLanFigures): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 0 to High(Figures) do Result := Result and ValidFigure(Figures[I]);
  if Result then
  begin
    ShownFigures := Figures;
    RefreshWorldActors;
    for I := 0 to High(Figures) do
      with Slots^[Figures[I].Slot] do
        Result := Result and (SpriteIndex <= LastActorSprite) and
          (SmallInt(TileX) >= -LastMapTileIndex) and (SmallInt(TileX) <= 2 * LastMapTileIndex) and
          (SmallInt(TileY) >= -LastMapTileIndex) and (SmallInt(TileY) <= 2 * LastMapTileIndex);
  end;
  if Result then Exit;
  WorldError := 'figure';
  ShownFigures := nil;
  RefreshWorldActors;
end;

function ApplyWorld(const Data, Previous: AnsiString; Changes: TLanCoder): Boolean;
var
  Before: TWorldHeader;
  SameKeys: Boolean;
  Header: TWorldHeader;
  Grids: PWorldMap;
  Calendar: PCalendarFieldsView;
  Finance: PFinanceWindowStateView;
  Placement, Placements: PPlacementNode;
  First, FirstList: PFirstBuilding;
  Second, SecondList: PSecondBuilding;
  Region, Regions: PRegionState;
  RegionLink: PRegionLink;
  PlacementLink: PPlacementLink;
  FirstLink: PFirstBuildingLink;
  SecondLink: PSecondBuildingLink;
  PlacementData: TPlacement;
  BuildingData: TBuilding;
  RegionData: TRegion;
  Coverage, RegionIds: PTileByteGrid;
  I, X, Y, Cell, Cursor, NodeStart, Kind, ClassId, Width, Height, CellOffset, OriginX, OriginY: Integer;
  Counts, Series, Sample: Integer;

  procedure Read(var Value; Bytes: Integer);
  begin
    Move(Data[Cursor], Value, Bytes);
    Inc(Cursor, Bytes);
  end;

  procedure FillFirst(var Node: TFirstBuilding);
  begin
    Node.X := BuildingData.X;
    Node.Y := BuildingData.Y;
    Node.Kind := BuildingData.Kind;
    Node.Age := BuildingData.Age;
    Node.Distance := BuildingData.Distance;
    Node.Condition := BuildingData.Condition;
    Node.Count := BuildingData.Count;
    Node.UnitValue := BuildingData.UnitValue;
    Node.Score := BuildingData.ValueScore;
  end;

  procedure FillSecond(var Node: TSecondBuilding);
  begin
    Node.X := BuildingData.X;
    Node.Y := BuildingData.Y;
    Node.Kind := BuildingData.Kind;
    Node.Age := BuildingData.Age;
    Node.Distance := BuildingData.Distance;
    Node.Condition := BuildingData.Condition;
    Node.Count := BuildingData.Count;
    Node.UnitValue := BuildingData.UnitValue;
    Node.Score := BuildingData.ValueScore;
  end;

  procedure FillRegion(var Node: TRegionState);
  begin
    Node.RegionId := RegionData.Id;
    Node.LandTileCount := RegionData.LandTileCount;
    Node.CompositePercent := RegionData.CompositePercent;
    Node.Board1.Total := RegionData.BoardTotal;
  end;

  function ValidBuilding(Kind: Integer): Boolean;
  begin
    Result := (Kind >= 0) and (Kind <= LastBuildingKind);
    if Result then
      with GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Kind] do
        Result := (Width > 0) and (Height > 0) and (FramePeriod > 0) and (VariantSpan > 0);
  end;

  function ValidGridCell: Boolean;
  var
    Ground, Slope, Variant, Period, GroundIndex, F: Integer;
  begin
    Result := False;
    Kind := Grids^.Structure[X, Y];
    Ground := Grids^.Ground[X, Y];
    Slope := Grids^.Slope[X, Y];
    Variant := Grids^.Variant[X, Y];
    if (Ground > LastBridgeSpanTerrainKind) or (Slope > 18) or (Grids^.Owner[X, Y] > 8) then Exit;
    if ((Kind = 11) and (Variant > 3)) or ((Kind = 52) and (Variant > 5)) then Exit;
    if ((Y = 0) and (Slope = 3)) or ((Y = LastMapTileIndex) and (Slope = 1)) then Exit;
    Period := 1;
    if Kind <> 255 then
    begin
      if not ValidBuilding(Kind) then Exit;
      Period := GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Kind].FramePeriod;
    end;
    if (Ground < FirstRoadTerrainKind) or (Ground >= FirstBridgeSpanTerrainKind) then
    begin
      if Ground >= FirstBridgeSpanTerrainKind then Ground := WaterTerrainKind;
      for F := 0 to 3 do
      begin
        GroundIndex := DATEN.TerrainSlopeTableOffsets[Ground] + PSlopeRotationRows(SlopeRotationTablePtr)^[F, Slope];
        if (GroundIndex > High(TGroundFrameEntries)) or
          (Integer(PGroundFrameEntries(GroundNumberTablePtr)^[GroundIndex].FirstSprite) +
            Variant div Period > High(TGroundSpritePositions)) then Exit;
      end;
    end;
    Result := True;
  end;

begin
  Result := False;
  WorldError := 'header';
  if Length(Data) < SizeOf(Header) + SizeOf(TWorldMap) then Exit;
  Cursor := 1;
  Read(Header, SizeOf(Header));
  if (Header.Version <> WorldVersion) or (Length(Data) <> WorldBytes(Header)) or
    (Header.ActiveCompany < 1) or (Header.ActiveCompany > 2) or (Header.Outcome > 3) or
    (Header.CompanyCount < 2) or (Header.CompanyCount > 8) or (Header.StormSurge > 1) or (Header.Locale > 3) or
    (Header.Month < 1) or (Header.Month > 12) or (Header.Day < 1) or (Header.Day > 31) or
    (Integer(Header.RegionCount) > High(SmallInt)) or
    (Integer(Header.FirstCount) + Header.SecondCount + Header.PlacementCount > MaxWorldNodes) then Exit;
  WorldError := 'status';
  if Header.StatusCode = $FFFF then
  begin
    if (Header.StatusTileX > LastMapTileIndex) or (Header.StatusTileY > LastMapTileIndex) then Exit;
  end
  else if Header.StatusCode > High(TStatusMessageTable) then Exit;
  for I := 1 to 8 do
  begin
    if (Header.OwnerColors[I] < 1) or (Header.OwnerColors[I] > 8) then
    begin
      WorldError := 'company color ' + IntToStr(I) + '=' + IntToStr(Header.OwnerColors[I]);
      Exit;
    end;
    if (Ord(Header.PlayerNames[I][0]) > 32) or (Header.AdvertisingLevels[I] > 7) then
    begin
      WorldError := 'company details ' + IntToStr(I);
      Exit;
    end;
  end;
  WorldError := 'renovation period';
  for I := 0 to 1 do
    if Header.Renovation[I] > 5 then Exit;
  WorldError := 'finance history';
  for I := Low(Header.History) to High(Header.History) do
    with Header.History[I] do
    begin
      if (Count > 120) or (First >= 120) or (MaxValue < MinValue) then Exit;
      for Series := 1 to Header.CompanyCount do
        for Sample := 0 to Integer(Count) - 1 do
          if (Rows[(First + Sample) mod 120, Series] < MinValue) or
            (Rows[(First + Sample) mod 120, Series] > MaxValue) then Exit;
    end;
  WorldRulesChanged := True;
  if Previous <> '' then
  begin
    Move(Previous[1], Before, SizeOf(Before));
    WorldRulesChanged := not CompareMem(@Before.Rules, @Header.Rules, SizeOf(Header.Rules));
  end;
  WorldError := 'game data';
  if WorldRulesChanged and not ValidRules(Header.Rules) then Exit;

  Grids := PWorldMap(@Data[Cursor]);
  Inc(Cursor, SizeOf(TWorldMap));
  NodeStart := Cursor;
  SameKeys := False;
  WorldMapChanged := True;
  WorldBalanceChanged := True;
  WorldDateChanged := True;
  WorldFinanceChanged := True;
  WorldTileCount := 0;
  if Previous <> '' then
  begin
    SameKeys := SameBuildings(Data, Previous, Changes);
    WorldDateChanged := (Before.Day <> Header.Day) or (Before.Month <> Header.Month) or (Before.Year <> Header.Year);
    WorldBalanceChanged := Before.Ledger.Balances[ActiveCompany] <> Header.Ledger.Balances[ActiveCompany];
    WorldMapChanged := (Before.StormSurge <> Header.StormSurge) or
      not CompareMem(@Before.OwnerColors, @Header.OwnerColors, SizeOf(Header.OwnerColors));
    ListChangedTiles(PWorldMap(@Previous[SizeOf(Header) + 1])^, Grids^, Changes);
    WorldFinanceChanged := WorldDateChanged or (Before.ActiveCompany <> Header.ActiveCompany) or
      not CompareMem(@Before.Ledger, @Header.Ledger, Integer(@Header.PlacementCount) - Integer(@Header.Ledger));
  end;
  { The first world lists no changes. }
  if Previous = '' then Counts := LanCells else Counts := Changes.ChangedCellCount;
  for I := 0 to Counts - 1 do
  begin
    if Previous = '' then Cell := I else Cell := Changes.ChangedCells[I];
    X := Cell div LanSide;
    Y := Cell mod LanSide;
    if not ValidGridCell then
    begin
      WorldError := 'tile ' + IntToStr(X) + ',' + IntToStr(Y) + ' ground=' + IntToStr(Grids^.Ground[X, Y]) +
        ' slope=' + IntToStr(Grids^.Slope[X, Y]) + ' structure=' + IntToStr(Grids^.Structure[X, Y]) +
        ' variant=' + IntToStr(Grids^.Variant[X, Y]) + ' owner=' + IntToStr(Grids^.Owner[X, Y]);
      Exit;
    end;
  end;
  if Changes.MapChanged or not SameKeys then
  begin
    WorldError := 'region grid';
    for X := 0 to LastHalfTileIndex do
      for Y := 0 to LastMapTileIndex do
        if (Grids^.Region[X, Y] > Header.RegionCount) and (Grids^.Region[X, Y] <> $FFFF) then Exit;
  end;

  if not SameKeys then
  begin
    New(Coverage);
    RegionIds := nil;
    try
      New(RegionIds);
      FillChar(Coverage^, SizeOf(TTileByteGrid), 0);
      FillChar(RegionIds^, SizeOf(TTileByteGrid), 0);
      WorldError := 'placement';
      for I := 1 to Header.PlacementCount do
      begin
        Read(PlacementData, SizeOf(PlacementData));
        if not ValidBuilding(PlacementData.Kind) then Exit;
        Width := GFX.PFootprintViews(TileRenderDefinitionsPtr)^[PlacementData.Kind].Width;
        Height := GFX.PFootprintViews(TileRenderDefinitionsPtr)^[PlacementData.Kind].Height;
        if (Integer(PlacementData.X) + Width - 1 > LastMapTileIndex) or
          (Integer(PlacementData.Y) + Height - 1 > LastMapTileIndex) then Exit;
        for X := PlacementData.X to Integer(PlacementData.X) + Width - 1 do
          for Y := PlacementData.Y to Integer(PlacementData.Y) + Height - 1 do
            if Grids^.Structure[X, Y] = ConstructionSiteTileKind then Coverage^[X, Y] := 1;
      end;
      WorldError := 'building';
      Counts := Integer(Header.FirstCount) + Header.SecondCount;
      for I := 1 to Counts do
      begin
        Read(BuildingData, SizeOf(BuildingData));
        with BuildingData do
        begin
          if (X > LastMapTileIndex) or (Y > LastMapTileIndex) or not ValidBuilding(Kind) then Exit;
          if (Grids^.Structure[X, Y] <> Kind) or (Coverage^[X, Y] <> 0) then Exit;
          ClassId := GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID;
          if (ClassId < Low(ClassCategories)) or (ClassId > High(ClassCategories)) then Exit;
          ClassId := ClassCategories[ClassId];
          if I <= Header.FirstCount then
          begin
            if ClassId <> 0 then Exit;
          end
          else if (ClassId < 1) or (ClassId > 2) or (Count < 0) or (Count > 255) then Exit;
          Coverage^[X, Y] := 2;
        end;
      end;
      WorldError := 'building coverage';
      for X := 0 to LastMapTileIndex do
        for Y := 0 to LastMapTileIndex do
        begin
          Kind := Grids^.Structure[X, Y];
          if Kind = ConstructionSiteTileKind then
          begin
            if Coverage^[X, Y] <> 1 then Exit;
          end
          else if not (Kind in DATEN.TerrainDisplayStructureKinds) then
          begin
            ClassId := GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID;
            if (ClassId < Low(ClassCategories)) or (ClassId > High(ClassCategories)) then Exit;
            if ClassCategories[ClassId] in [0, 1, 2] then
            begin
              with GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Kind] do
              begin
                CellOffset := Grids^.Variant[X, Y] mod VariantSpan;
                OriginX := X - (CellOffset mod Width);
                OriginY := Y - (CellOffset div Width);
              end;
              if (OriginX < 0) or (OriginY < 0) then Exit;
              if (Grids^.Structure[OriginX, OriginY] <> Kind) or (Coverage^[OriginX, OriginY] <> 2) then Exit;
            end;
          end;
        end;
      WorldError := 'region';
      for I := 1 to Header.RegionCount do
      begin
        Read(RegionData, SizeOf(RegionData));
        if (RegionData.Id = 0) or (RegionData.Id > Header.RegionCount) then Exit;
        X := RegionData.Id div (LastMapTileIndex + 1);
        Y := RegionData.Id mod (LastMapTileIndex + 1);
        if RegionIds^[X, Y] <> 0 then Exit;
        RegionIds^[X, Y] := 1;
      end;
    finally
      if RegionIds <> nil then Dispose(RegionIds);
      Dispose(Coverage);
    end;
  end;

  if not SameKeys then
  begin
    { Allocate replacement lists before changing the live world. }
    Cursor := NodeStart;
    Placements := nil;
    FirstList := nil;
    SecondList := nil;
    Regions := nil;
    try
      PlacementLink := @Placements;
      for I := 1 to Header.PlacementCount do
      begin
        Read(PlacementData, SizeOf(PlacementData));
        New(Placement);
        FillChar(Placement^, SizeOf(TPlacementNode), 0);
        PlacementLink^ := Placement;
        PlacementLink := @Placement^.Next;
        Placement^.CellX := PlacementData.X;
        Placement^.CellY := PlacementData.Y;
        Placement^.TicksRemaining := PlacementData.Ticks;
        Placement^.Kind := PlacementData.Kind;
        Placement^.CategoryIndex := PlacementData.Category;
      end;
      FirstLink := @FirstList;
      for I := 1 to Header.FirstCount do
      begin
        Read(BuildingData, SizeOf(BuildingData));
        New(First);
        FillChar(First^, SizeOf(TFirstBuilding), 0);
        FirstLink^ := First;
        FirstLink := @First^.Next;
        FillFirst(First^);
      end;
      SecondLink := @SecondList;
      for I := 1 to Header.SecondCount do
      begin
        Read(BuildingData, SizeOf(BuildingData));
        New(Second);
        FillChar(Second^, SizeOf(TSecondBuilding), 0);
        SecondLink^ := Second;
        SecondLink := @Second^.Next;
        FillSecond(Second^);
      end;
      RegionLink := @Regions;
      for I := 1 to Header.RegionCount do
      begin
        Read(RegionData, SizeOf(RegionData));
        New(Region);
        FillChar(Region^, SizeOf(TRegionState), 0);
        RegionLink^ := Region;
        RegionLink := @Region^.Next;
        FillRegion(Region^);
      end;

      FreeRegionList;
      FreeFirstRegionChildList;
      FreeSecondRegionChildList;
      FreePlacementList;
      RegionHead := Regions;
      FirstHead := FirstList;
      SecondHead := SecondList;
      PlacementHead := Placements;
      Regions := nil;
      FirstList := nil;
      SecondList := nil;
      Placements := nil;
      HighestRegionId := Header.RegionCount;
      FirstRegionChildCount := Header.FirstCount;
      SecondRegionChildCount := Header.SecondCount;
      PlacementNodeCount := Header.PlacementCount;
    finally
      while Placements <> nil do
      begin
        Placement := Placements;
        Placements := Placement^.Next;
        Dispose(Placement);
      end;
      while FirstList <> nil do
      begin
        First := FirstList;
        FirstList := First^.Next;
        Dispose(First);
      end;
      while SecondList <> nil do
      begin
        Second := SecondList;
        SecondList := Second^.Next;
        Dispose(Second);
      end;
      while Regions <> nil do
      begin
        Region := Regions;
        Regions := Region^.Next;
        Dispose(Region);
      end;
    end;
  end;

  if SameKeys and Changes.ListsChanged then
  begin
    Cursor := NodeStart;
    Placement := PlacementHead;
    for I := 1 to Header.PlacementCount do
    begin
      Read(PlacementData, SizeOf(PlacementData));
      Placement^.TicksRemaining := PlacementData.Ticks;
      Placement^.CategoryIndex := PlacementData.Category;
      Placement := Placement^.Next;
    end;
    First := FirstHead;
    for I := 1 to Header.FirstCount do
    begin
      Read(BuildingData, SizeOf(BuildingData));
      FillFirst(First^);
      First := First^.Next;
    end;
    Second := SecondHead;
    for I := 1 to Header.SecondCount do
    begin
      Read(BuildingData, SizeOf(BuildingData));
      FillSecond(Second^);
      Second := Second^.Next;
    end;
    Region := RegionHead;
    for I := 1 to Header.RegionCount do
    begin
      Read(RegionData, SizeOf(RegionData));
      FillRegion(Region^);
      Region := Region^.Next;
    end;
  end;

  if Previous = '' then
  begin
    TerrainHeightMap^ := Grids^.Height;
    TerrainBaseKindMap^ := Grids^.Ground;
    StructureTileKindMap^ := Grids^.Structure;
    TerrainSlopeKindMap^ := Grids^.Slope;
    TileVisualVariantMap^ := Grids^.Variant;
    TileOwnerIdMap^ := Grids^.Owner;
    TileRatingMap^ := Grids^.Rating;
  end
  else
    for I := 0 to Changes.ChangedCellCount - 1 do
    begin
      X := Changes.ChangedCells[I] div LanSide;
      Y := Changes.ChangedCells[I] mod LanSide;
      TerrainHeightMap^[X, Y] := Grids^.Height[X, Y];
      TerrainBaseKindMap^[X, Y] := Grids^.Ground[X, Y];
      StructureTileKindMap^[X, Y] := Grids^.Structure[X, Y];
      TerrainSlopeKindMap^[X, Y] := Grids^.Slope[X, Y];
      TileVisualVariantMap^[X, Y] := Grids^.Variant[X, Y];
      TileOwnerIdMap^[X, Y] := Grids^.Owner[X, Y];
      TileRatingMap^[X, Y] := Grids^.Rating[X, Y];
    end;
  if Changes.MapChanged then
  begin
    CoarseMapValues^ := Grids^.Coarse;
    TileRegionIdHalfMap^ := Grids^.Region;
    for X := 0 to LastHalfTileIndex do
      for Y := 0 to LastMapTileIndex do
        if TileRegionIdHalfMap^[X, Y] = $FFFF then TileRegionIdHalfMap^[X, Y] := 0;
  end;
  HostActiveCompany := Header.ActiveCompany;
  WorldStatusLocale := Header.Locale;
  WorldStatus := Header.StatusText;
  WorldStatusSerial := Header.StatusSerial;
  WorldStatusCode := Header.StatusCode;
  WorldStatusTileX := Header.StatusTileX;
  WorldStatusTileY := Header.StatusTileY;
  LanOutcome := Header.Outcome;
  ActorCountBytes[LastConfiguredActorIndex] := Header.CompanyCount;
  ActorCountBytes[ComputerOpponentCountIndex] := Header.CompanyCount - 2;
  StormSurgeActive := Header.StormSurge;
  Calendar := PCalendarFieldsView(GameCalendar);
  Calendar^.Day := Header.Day;
  Calendar^.Month := Header.Month;
  Calendar^.Year := Header.Year;
  for I := 1 to 8 do OwnerColorState.PlayerColorOrder[I - 1] := Header.OwnerColors[I];
  for I := 1 to 8 do
  begin
    if I <= 2 then TileOwnerDisplayNames[I] := LanCompanyName(I)
    else TileOwnerDisplayNames[I] := Header.PlayerNames[I];
    PlayerNames[I - 1] := TileOwnerDisplayNames[I];
  end;
  ActorLedgerAndWave.Balances := Header.Ledger.Balances;
  ActorLedgerAndWave.LoanBalances := Header.Ledger.LoanBalances;
  ActorLedgerAndWave.LoanCharges := Header.Ledger.LoanCharges;
  ActorLedgerAndWave.ClassZeroCounts := Header.Ledger.ClassZeroCounts;
  for I := 1 to Header.CompanyCount do
  begin
    ActorStatusPtr^.AdvertisingLevels[I] := Header.AdvertisingLevels[I];
    ActorStatusPtr^.Ratings[I] := Header.Ratings[I];
  end;
  Finance := PFinanceWindowStateView(FinanceMenuFormPtr);
  Finance^.HistoryGraphs^ := Header.History;
  for I := 0 to 1 do RenovationPeriods[I] := Header.Renovation[I];
  if WorldRulesChanged then ApplyRules(Header.Rules);
  if WorldFinanceChanged then ApplyLanFinanceAccounts(Header.Accounts1, Header.Accounts2);
  WorldError := '';
  Result := True;
end;
{$ENDIF}

end.
