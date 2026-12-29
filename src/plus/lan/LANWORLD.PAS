unit LANWORLD;

interface

uses Windows, LANCODE;

{ World points at the game's own map and at copies of the rest, which last until the next call. }
procedure CaptureWorld(var World: TLanWorld);
{ See LANCODE.Fetch: for CaptureFigures and IsOutdated. }
procedure FetchTick(const Known: TLanWorld);
procedure CaptureFigures(var Figures: TLanFigures);
{ True if a guest with this view sees at once that something is not as in Known. }
function IsOutdated(const Known: TLanWorld; const View: TLanView): Boolean;
{ Checks and installs what differs from the game's own world. }
function ApplyWorld(const World: TLanWorld): Boolean;
{ Leaves out those with impossible values. The host never sends one, but Foreseen figures can be wrong. }
function ShowFigures(const Figures: TLanFigures; Foreseen: Boolean): Boolean;
{ Puts the figures last shown back, turned as the map is now. }
procedure RefreshWorldActors;
{ Rising amounts and dust: each game has its own. }
procedure AdvanceOwnFigures;
{ Keeps the dust of a building the guest tore down, and hides who was in it for that many ticks. }
procedure KeepDust(Ticks: Integer);
{ So many days after that of the last world. }
procedure ShowDate(DaysAhead: Integer);
{ In a game for one company, a building that it may have once leaves the menus of both players. }
procedure RemoveBuiltChoices;
{ The palms grow by random numbers that both games know. }
procedure GrowPalms;
{ For the guest: so many times in all. }
procedure ShowPalms(Rounds: Integer);
{ The header (LanHeaderBytes) of a new English match, with this computer's prices and building data. tools/lan/wire.py
  makes it too, without those. }
procedure CopyStart(Start: PChar);

type
  TWorldTile = record
    X, Y: Integer;
    Height: Boolean; { changed, which the next tiles in both directions show as well }
    RatingOnly: Boolean;
    OldStructure, OldVariant: Byte;
  end;

var
  WorldStatusLocale: Byte;
  WorldStatus: string[255];
  WorldStatusSerial: LongWord;
  WorldStatusCode, WorldStatusTileX, WorldStatusTileY: Word;
  WorldError: string;
  { What else the last world changed for the player to see. WorldMapChanged means the whole map, WorldTiles single tiles
    of it. }
  WorldMapChanged, WorldRulesChanged: Boolean;
  WorldTileCount: Integer;
  WorldTiles: array of TWorldTile;

implementation

uses SysUtils, ANIM, BAUMENU, DARSTELL, DATEN, GELDMENU, GFX, LANSTATE, MAP, OBJEKT, SCHLUSS, UIBASE;

const
  WorldVersion = 7;
  NoRegionId = $FFFF;
  LastBuildingKind = GFX.BuildingKindCount - 1;
  LastTimeUnit = 7;
  LargestCurrencyFactor = 1000;
  LastActorSprite = High(UIBASE.TAnimationSpriteMetricsTable);
  MaxCompanyCount = 8;
  MaxSlopeKind = 18;
  MaxAdvertisingLevel = 7;
  MaxRenovationPeriod = 5;
  MaxFinanceHistorySamples = 120;
  RatingsGraphIndex = 5;
  FirstWorldActor = ActorSlotHighWaterStart;
  MaxWorldNodes = (LastMapTileIndex + 1) * (LastMapTileIndex + 1);
  { Of the figures that come and go everywhere. Planes and helicopters have the slots after these. }
  LastCommonSlot = 1399;
  FirstDustSlot = 1300; { where the guest keeps its own dust }
  MaxHiddenTiles = 256;
  RatingStep = 10; { a building's mark shows one of eleven }
  ManyTiles = 2000; { changed ones worth drawing the whole map }
  FourEmptyTiles = -1; { EmptyStructureTileKind in each byte }
  SameName = #1; { a player is called like the company }
  { Of the medium level. }
  UsualLoanLimit = 4000000;
  UsualInterest = 9999;
  UsualCharge = 500;
  FirstYear = 1996;
  MiddleRating = 50;

type
  { The host's prices and building data. The players may have different game data: the German CD, the English CD, the
    free assets or a mix. The guest shows and compares amounts with these. }
  TWorldRules = packed record
    Prices: UIBASE.TBuildingPriceTable;
    Buildings: UIBASE.TPlacementTileRuleTable;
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
    GuestCompany, Outcome, CompanyCount, StormSurge: Byte;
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
    Company1Accounts, Company2Accounts: TFinanceAccountValues;
    History: TFinanceHistoryTable;
    Rules: TWorldRules;
    LanNames: array[1..2] of string[16];
    PlacementCount, LodgingCount, FacilityCount, RegionCount: Word;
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

  TPlacements = array[0..MaxWorldNodes - 1] of TPlacement;
  TBuildings = array[0..MaxWorldNodes - 1] of TBuilding;
  TRegions = array[0..High(Word)] of TRegion;

  THiddenTile = record
    X, Y, Ticks: Integer;
  end;

  PRegionLink = ^PRegionState;
  PPlacementLink = ^PPlacementNode;
  PLodgingNodeLink = ^PLodgingNode;
  PFacilityNodeLink = ^PFacilityNode;

const
  { Compile-time size assertions; field offsets verified in initialization below. }
  HeaderSizeCheck = 1 div Ord(SizeOf(TWorldHeader) = LanHeaderBytes);
  RulesSizeCheck = 1 div Ord(SizeOf(TWorldRules) = LanRulesBytes);
  MapSizeCheck = 1 div Ord(SizeOf(TWorldMap) = LanMapBytes);
  PlacementSizeCheck = 1 div Ord(SizeOf(TPlacement) = 8);
  BuildingSizeCheck = 1 div Ord(SizeOf(TBuilding) = 15);
  RegionSizeCheck = 1 div Ord(SizeOf(TRegion) = 9);
  SlotSizeCheck = 1 div Ord(LastActorSlotIndex = LastLanSlot);

  MonthLengths: array[0..3, 1..12] of Byte = (
    (31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31));

var
  ShownFigures: TLanFigures;
  Header: TWorldHeader; { of the last captured world }
  Lists: array[TLanList] of AnsiString;
  ChangedCells: TLanCells;
  SavedSlots: TActorStates;
  Growths: Integer;
  HostDay, HostMonth: Byte;
  HostYear: Word;
  HiddenTiles: array[0..MaxHiddenTiles - 1] of THiddenTile; { no figures of the host are shown there for a while }
  HiddenCount: Integer;
  { Nothing was outdated in this view when both worlds had so many changes. }
  Settled: Boolean;
  SettledView: TLanView;
  SettledChanges, SettledKnownChanges: Integer;
  Changes: TLanChanges; { of this game's map }
  NotedMapChanges: Integer; { how many of DARSTELL are among them }
  { When this game's map and that of the last world were alike, for ApplyWorld. }
  AlikeChanges, AlikeWorldChanges: Integer;
  { For the check of a world: 1 for a building site, 2 for a building's first tile. Clearing all of it would take longer
    than the check. }
  Coverage: TTileByteGrid;
  CoveredCells: TLanCells;
  CoveredCount: Integer;
  ListedRegions: array[0..High(SmallInt)] of Boolean;

{ The visible figures as they stand on a map that faces north. Turning the map works out the place on the tile and the
  picture of some kinds, so those are left out. }
procedure CaptureFigures(var Figures: TLanFigures);
const
  PlacedKinds = [FirstRoadTrafficActorKind..LastRoadTrafficActorKind,
    Surfer1ActorKind..HarborShip3ActorKind, HelicopterActorKind];

  procedure Capture(First, Last: Integer);
  var
    Index: Integer;
    Actor: ^TActorRuntimeStateView;
    Figure: ^TLanFigure;
  begin
    Actor := @Slots^[First];
    Figure := @Figures.Items[Figures.Count];
    for Index := First to Last do
    begin
      if (Actor^.Visible = 1) and not (Actor^.Kind in [0, DemolitionActorKind]) then
      begin
        with Figure^, Actor^ do
        begin
          Slot := Index;
          Figure^.Kind := Actor^.Kind;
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
          if Actor^.Kind in PlacedKinds then
          begin
            Parts[fpSprite] := 0;
            Parts[fpPixelX] := 0;
            Parts[fpPixelY] := 0;
          end;
          case Actor^.Kind of
            53..56: Parts[fpSecond] := KindSpecificSecondWord;
            HelicopterActorKind: Parts[fpTail] := KindSpecificTailWord;
          end;
        end;
        Inc(Figure);
        Inc(Figures.Count);
      end;
      Inc(Actor);
    end;
  end;

var
  Facing: ShortInt;
begin
  Facing := MapFacing;
  if Facing <> 0 then
  begin
    SavedSlots := Slots^;
    MapFacing := 0;
    ANIM.RefreshActorsForViewRotation;
  end;
  Figures.Count := 0;
  Capture(FirstWorldActor, MinInt32(ActorSlotHighWater, LastCommonSlot));
  Capture(LastCommonSlot + 1, LastActorSlotIndex);
  if Facing <> 0 then
  begin
    MapFacing := Facing;
    Slots^ := SavedSlots;
  end;
end;

procedure CaptureRules(var Rules: TWorldRules);
begin
  Rules.Prices := UIBASE.PBuildingPriceTable(BuildingPricesPtr)^;
  Rules.Buildings := UIBASE.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^;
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
  Rules.CurrencyFactor := CurrencyFactor;
  Rules.CoarseExtent := CoarseMapEffectExtent;
  Rules.StructureExtent := Byte(StructureClassEffectExtent);
end;

procedure CopyStart(Start: PChar);
var
  Own: ^TWorldHeader;
  Company, Sample, View: Integer;
begin
  Own := Pointer(Start);
  FillChar(Own^, SizeOf(Own^), 0);
  Own^.Version := WorldVersion;
  Own^.GuestCompany := 2;
  Own^.CompanyCount := 2;
  Own^.Locale := MAP.LocaleAmerican;
  Own^.Day := 1;
  Own^.Month := 1;
  Own^.Year := FirstYear;
  for Company := 1 to MaxCompanyCount do Own^.OwnerColors[Company] := Company;
  CaptureRules(Own^.Rules);
  { The level of the match changes these. }
  Own^.Rules.Finance.LoanLimit := UsualLoanLimit;
  Own^.Rules.Finance.InitialFunds := UsualLoanLimit div 2;
  for Company := 1 to 2 do
  begin
    Own^.PlayerNames[Company] := 'Player ' + IntToStr(Company);
    Own^.LanNames[Company] := SameName;
    Own^.Ratings[Company] := MiddleRating;
    Own^.Ledger.LoanBalances[Company] := UsualLoanLimit div 2;
    Own^.Ledger.LoanCharges[Company] := UsualInterest;
    { After the first month's booking. }
    Own^.Ledger.Balances[Company] := UsualLoanLimit div 2 - UsualInterest - UsualCharge;
  end;
  Own^.Company1Accounts[FinanceAccountLoanInterest] := -UsualInterest;
  Own^.Company1Accounts[FinanceAccountPeriodLast] := -UsualCharge;
  Own^.Company2Accounts := Own^.Company1Accounts;
  for View := Low(Own^.History) to High(Own^.History) do
    with Own^.History[View] do
    begin
      Count := 1;
      MinValue := -1;
      MaxValue := 1;
      if View = FinanceViewGuests then
      begin
        MinValue := 0;
        MaxValue := 2;
      end
      else if View = FinanceViewRatings then
      begin
        MinValue := 1;
        MaxValue := 100;
        for Sample := 0 to MaxFinanceHistorySamples - 1 do
          for Company := 1 to MaxCompanyCount do Rows[Sample, Company] := MiddleRating;
      end;
    end;
end;

{ What a building is and where it may stand must match the guest's own data, which places and draws it. }
function ValidRules(const Rules: TWorldRules): Boolean;
var
  Kind: Integer;
begin
  Result := False;
  if (Rules.CurrencyFactor < 1) or (Rules.CurrencyFactor > LargestCurrencyFactor) or (Rules.StatisticsDivisor < 1) then
    Exit;
  for Kind := 0 to LastBuildingKind do
    with MAP.BuildingAttributesPtr^[Kind] do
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
  UIBASE.PBuildingPriceTable(BuildingPricesPtr)^ := Rules.Prices;
  UIBASE.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^ := Rules.Buildings;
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
  CurrencyFactor := Rules.CurrencyFactor;
  CoarseMapEffectExtent := Rules.CoarseExtent;
  StructureClassEffectExtent := Rules.StructureExtent;
end;

function LiveGrids: TLanGrids;
begin
  Result[lgHeight] := PChar(TerrainHeightMap);
  Result[lgGround] := PChar(TerrainBaseKindMap);
  Result[lgStructure] := PChar(StructureTileKindMap);
  Result[lgSlope] := PChar(TerrainSlopeKindMap);
  Result[lgVariant] := PChar(TileVisualVariantMap);
  Result[lgOwner] := PChar(TileOwnerIdMap);
  Result[lgRating] := PChar(TileRatingMap);
end;

procedure NoteMapChanges;
var
  X, Y: Integer;
begin
  if DARSTELL.MapChangeCount - NotedMapChanges > High(DARSTELL.MapChanges) + 1 then
  begin
    NoteManyChanges(Changes);
    NotedMapChanges := DARSTELL.MapChangeCount;
  end;
  while NotedMapChanges < DARSTELL.MapChangeCount do
  begin
    with DARSTELL.MapChanges[NotedMapChanges and High(DARSTELL.MapChanges)] do
      for X := MaxInt32(Left, 0) to MinInt32(Left + Width - 1, LastMapTileIndex) do
        for Y := MaxInt32(Top, 0) to MinInt32(Top + Height - 1, LastMapTileIndex) do
          NoteChange(Changes, X * LanSide + Y);
    Inc(NotedMapChanges);
  end;
end;

procedure CaptureWorld(var World: TLanWorld);
var
  Calendar: PCalendarState;
  Finance: TGeldmenuform;
  Placement: PPlacementNode;
  Lodging: PLodgingNode;
  Facility: PFacilityNode;
  Region: PRegionState;
  List: TLanList;
  Counts: TLanCounts;
  I: Integer;
begin
  FillChar(Header, SizeOf(Header), 0);
  Header.Version := WorldVersion;
  Header.GuestCompany := HumanCompanies;
  Header.Outcome := LanOutcome;
  Header.CompanyCount := ActorCountState.LastConfiguredActorIndex;
  Header.StormSurge := Byte(StormSurgeActive <> 0);
  Calendar := PCalendarState(GameCalendar);
  Header.Locale := LocaleMode;
  if LanCompanyStatusCode = 0 then Header.StatusText := LanCompanyStatus;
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
    Header.Ledger.GuestCounts[I] := ActorLedgerAndWave.GuestCounts[I];
    Header.AdvertisingLevels[I] := MinInt32(7, ActorStatusPtr^.AdvertisingLevels[I]);
    Header.Ratings[I] := ActorStatusPtr^.Ratings[I];
  end;
  for I := 0 to 1 do Header.Renovation[I] := RenovationPeriods[I];
  CopyLanFinanceAccounts(Header.Company1Accounts, Header.Company2Accounts);
  Finance := TGeldmenuform(FinanceMenuFormPtr);
  Header.History := Finance.FinanceHistoryGraphs^;
  CaptureRules(Header.Rules);
  for I := 1 to 2 do
    if DATEN.LanNames[I] = Copy(Header.PlayerNames[I], 1, SizeOf(Header.LanNames[I]) - 1) then
      Header.LanNames[I] := SameName
    else Header.LanNames[I] := DATEN.LanNames[I];
  Header.PlacementCount := PlacementNodeCount;
  Header.LodgingCount := LodgingCount;
  Header.FacilityCount := FacilityCount;
  Header.RegionCount := HighestRegionId;
  Move(Header.PlacementCount, Counts, SizeOf(Counts));
  World.Header := @Header;
  World.Grids := LiveGrids;
  World.Coarse := PChar(CoarseMapValues);
  World.Regions := PChar(TileRegionIdHalfMap);
  World.Growths := Growths;
  NoteMapChanges;
  World.Changes := @Changes;
  World.Number := 0;
  World.NotesRatings := LanGuest; { its game does not rate anything itself }
  World.IslandSeed.Mode := MAP.LanIslandSeedMode;
  World.IslandSeed.PalmChance := MAP.LanIslandPalmChance;
  World.IslandSeed.TerrainSeed := MAP.LanIslandTerrainSeed;
  World.IslandSeed.PalmSeed := MAP.LanIslandPalmSeed;
  Move(MAP.LanIslandParams, World.IslandSeed.Params, SizeOf(World.IslandSeed.Params));
  World.IslandSeed.Rivers := MAP.LanIslandRivers;
  if MAP.LanIslandRivers > High(World.IslandSeed.Rivers) then World.IslandSeed.Mode := 0;
  for List := Low(List) to High(List) do
  begin
    if Length(Lists[List]) <= Counts[List] * LanRecordBytes[List] then
      SetLength(Lists[List], 1 + 2 * Counts[List] * LanRecordBytes[List]);
    World.Lists[List] := Pointer(Lists[List]);
  end;
  Placement := MAP.PlacementHeadOffset;
  for I := 0 to Integer(Header.PlacementCount) - 1 do
    with TPlacements(Pointer(World.Lists[llPlacements])^)[I] do
    begin
      X := Placement^.CellX;
      Y := Placement^.CellY;
      Ticks := Placement^.TicksRemaining;
      Kind := Placement^.Kind;
      Category := Placement^.CategoryIndex;
      Placement := Placement^.Next;
    end;
  Lodging := MAP.LodgingHeadOffset;
  for I := 0 to Integer(Header.LodgingCount) - 1 do
    with TBuildings(Pointer(World.Lists[llLodgings])^)[I] do
    begin
      X := Lodging^.UnsignedX;
      Y := Lodging^.UnsignedY;
      Kind := Lodging^.Kind;
      Age := Lodging^.WeightedTargetPercent;
      Distance := Lodging^.DistanceLookupValue;
      Condition := Lodging^.Condition;
      Count := Lodging^.OccupiedGuests;
      UnitValue := Lodging^.Fee;
      ValueScore := Lodging^.ValueRatioScore;
      Lodging := Lodging^.Next;
    end;
  Facility := MAP.FacilityHeadOffset;
  for I := 0 to Integer(Header.FacilityCount) - 1 do
    with TBuildings(Pointer(World.Lists[llFacilities])^)[I] do
    begin
      X := Facility^.UnsignedX;
      Y := Facility^.UnsignedY;
      Kind := Facility^.Kind;
      Age := Facility^.WeightedTargetPercent;
      Distance := Facility^.DistanceLookupValue;
      Condition := Facility^.Condition;
      Count := Facility^.AllocatedPercent;
      UnitValue := Facility^.Price;
      ValueScore := Facility^.ValueRatioScore;
      Facility := Facility^.Next;
    end;
  Region := MAP.RegionHeadOffset;
  for I := 0 to Integer(Header.RegionCount) - 1 do
    with TRegions(Pointer(World.Lists[llRegions])^)[I] do
    begin
      Id := Region^.RegionId;
      LandTileCount := Region^.LandTileCount;
      CompositePercent := Region^.CompositePercent;
      BoardTotal := Region^.GuestBoard.Total;
      Region := Region^.Next;
    end;
end;

procedure RemoveBuiltChoices;
var
  Placement: PPlacementNode;
  Lodging: PLodgingNode;
  Facility: PFacilityNode;
  Menu: BAUMENU.TBaumenue;
  Before: Integer;

  function Choices: Integer;
  var
    Mode: Integer;
  begin
    Result := 0;
    for Mode := Low(Menu.ChoiceCounts^) to High(Menu.ChoiceCounts^) do Inc(Result, Menu.ChoiceCounts^[Mode]);
  end;

  procedure Check(Kind: Byte);
  begin
    if (Kind <= LastBuildingKind) and
      (MAP.BuildingAttributesPtr^[Kind].BuildChoiceExclusionCode = 1) then
      Menu.RemoveBuildMenuChoice(Kind);
  end;

begin
  Menu := BAUMENU.TBaumenue(BuildMenuFormPtr);
  Before := Choices;
  Placement := MAP.PlacementHeadOffset;
  while Placement <> nil do
  begin
    Check(Placement^.Kind);
    Placement := Placement^.Next;
  end;
  Lodging := MAP.LodgingHeadOffset;
  while Lodging <> nil do
  begin
    Check(Lodging^.Kind);
    Lodging := Lodging^.Next;
  end;
  Facility := MAP.FacilityHeadOffset;
  while Facility <> nil do
  begin
    Check(Facility^.Kind);
    Facility := Facility^.Next;
  end;
  if (Choices <> Before) and (Menu.ActiveToolLayoutShown <> 0) then Menu.RefreshBuildMenuForActiveTool;
end;

procedure GrowPalms;
var
  Saved: LongInt;
begin
  Inc(Growths);
  Saved := RandSeed;
  RandSeed := GrowthSeed(Growths);
  DATEN.UpdatePalmTreeGrowth;
  RandSeed := Saved;
  NoteMapChanges; { before there are too many }
end;

procedure ShowPalms(Rounds: Integer);
begin
  while Growths < Rounds do GrowPalms;
end;

{ Two ratings of a tile with such a structure look the same. }
function SameMark(Old, New, Structure: Char): Boolean;
begin
  Result := (Ord(Old) div RatingStep = Ord(New) div RatingStep) or
    (Ord(Structure) in DATEN.TerrainDisplayStructureKinds);
end;

function IsOutdated(const Known: TLanWorld; const View: TLanView): Boolean;
var
  Grids: TLanGrids;

  function SameCell(Cell: Integer): Boolean;
  var
    Grid: TLanGrid;
  begin
    Result := False;
    for Grid := Low(Grid) to Pred(lgRating) do
      if Known.Grids[Grid][Cell] <> Grids[Grid][Cell] then Exit;
    Result :=
      not View.Ratings or SameMark(Known.Grids[lgRating][Cell], Grids[lgRating][Cell], Grids[lgStructure][Cell]);
  end;

  function SameNoted(const Changes: TLanChanges; Since: Integer): Boolean;
  var
    I, Cell: Integer;
  begin
    Result := False;
    for I := Since to Changes.Count - 1 do
    begin
      Cell := Changes.Cells[I and High(Changes.Cells)];
      if (View.WholeMap or Sees(View, Cell div LanSide, Cell mod LanSide)) and not SameCell(Cell) then Exit;
    end;
    Result := True;
  end;

  function SameView: Boolean;
  var
    X, FirstX, LastX, Reach, First, Count, Cell: Integer;
    Grid: TLanGrid;
  begin
    Result := False;
    { Neither X nor Y is farther from the middle than half of both distances. }
    Reach := (View.Sum + View.Difference) div 2 + ViewMargin;
    if View.WholeMap then Reach := LanSide;
    FirstX := MaxInt32(View.TileX - Reach, 0);
    LastX := MinInt32(View.TileX + Reach, LastMapTileIndex);
    First := MaxInt32(View.TileY - Reach, 0);
    Count := MinInt32(View.TileY + Reach, LastMapTileIndex) - First + 1;
    for X := FirstX to LastX do
      for Grid := Low(Grid) to Pred(lgRating) do
        if SameBytes(Known.Grids[Grid] + X * LanSide + First, Grids[Grid] + X * LanSide + First, Count) < Count then
          Exit;
    if View.Ratings then
      for X := FirstX to LastX do
        for Cell := X * LanSide + First to X * LanSide + First + Count - 1 do
          if not SameCell(Cell) then Exit;
    Result := True;
  end;

begin
  Result := True;
  with TWorldHeader(Pointer(Known.Header)^) do
    if (Ledger.Balances[HumanCompanies] <> ActorLedgerAndWave.Balances[HumanCompanies]) or
      (StatusSerial <> LanCompanyStatusSerial) or (Outcome <> LanOutcome) or
      (StormSurge <> Byte(StormSurgeActive <> 0)) then Exit;
  if DARSTELL.MapChangeCount <> NotedMapChanges then NoteMapChanges;
  if not Settled or not CompareMem(@View, @SettledView, SizeOf(View)) then
  begin
    SettledView := View;
    SettledChanges := Known.AlikeOtherChanges;
    SettledKnownChanges := Known.AlikeChanges;
  end;
  Grids := LiveGrids;
  if HasChanges(@Changes, SettledChanges) and HasChanges(Known.Changes, SettledKnownChanges) then
    Settled := SameNoted(Changes, SettledChanges) and SameNoted(Known.Changes^, SettledKnownChanges)
  else Settled := SameView;
  SettledChanges := Changes.Count;
  SettledKnownChanges := Known.Changes^.Count;
  Result := not Settled;
end;

procedure FetchTick(const Known: TLanWorld);
begin
  Fetch(@CaptureFigures, 128);
  Fetch(@Slots^[FirstWorldActor], (MinInt32(ActorSlotHighWater,
    LastCommonSlot) - FirstWorldActor + 1) * SizeOf(Slots^[0]));
  Fetch(@IsOutdated, 384);
  Fetch(@LiveGrids, 64);
  Fetch(@Known, SizeOf(Known));
  Fetch(@Known.Changes^.Count, 1);
  Fetch(@Changes.Count, 1);
  Fetch(@SettledView, 1);
  Fetch(@DARSTELL.MapChangeCount, 1);
  Fetch(@LanCompanyStatusSerial, 1);
  Fetch(@ActorLedgerAndWave.Balances, 1);
  with TWorldHeader(Pointer(Known.Header)^) do
  begin
    Fetch(@Outcome, 1);
    Fetch(@StatusSerial, 1);
    Fetch(@Ledger.Balances, 1);
  end;
end;

function IsHidden(X, Y: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to HiddenCount - 1 do Result := Result or (HiddenTiles[I].X = X) and (HiddenTiles[I].Y = Y);
end;

procedure HideFiguresAt(AtX, AtY, ForTicks: Integer);
begin
  if (HiddenCount = MaxHiddenTiles) or (ForTicks <= 0) then Exit;
  with HiddenTiles[HiddenCount] do
  begin
    X := AtX;
    Y := AtY;
    Ticks := ForTicks;
  end;
  Inc(HiddenCount);
end;

procedure ClearSlots(First, Last: Integer);
begin
  FillChar(Slots^[First], (Last - First + 1) * SizeOf(TActorRuntimeStateView), 0);
end;

procedure RefreshWorldActors;
var
  I: Integer;
begin
  ClearSlots(FirstWorldActor, FirstDustSlot - 1);
  ClearSlots(LastCommonSlot + 1, LastActorSlotIndex);
  for I := 0 to ShownFigures.Count - 1 do
    with ShownFigures.Items[I], Slots^[Slot] do
    begin
      if (HiddenCount > 0) and IsHidden(Parts[fpTileX], Parts[fpTileY]) then Continue;
      Slots^[Slot].Kind := ShownFigures.Items[I].Kind;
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

procedure KeepDust(Ticks: Integer);
var
  Slot, Kept: Integer;
begin
  Kept := FirstDustSlot;
  for Slot := FirstWorldActor to FirstDustSlot - 1 do
    if Slots^[Slot].Kind = DemolitionActorKind then
    begin
      HideFiguresAt(Slots^[Slot].TileX, Slots^[Slot].TileY, Ticks);
      while (Kept <= LastCommonSlot) and (Slots^[Kept].Kind <> 0) do Inc(Kept);
      if Kept <= LastCommonSlot then Slots^[Kept] := Slots^[Slot];
      Slots^[Slot].Kind := 0;
    end;
  RefreshWorldActors;
end;

procedure AdvanceOwnFigures;
var
  I, Slot, Left: Integer;
begin
  for Slot := LastReservedActorSlot + 1 to FirstWorldActor - 1 do OBJEKT.AdvanceActorSlotState(Slot);
  for Slot := FirstDustSlot to LastCommonSlot do
    if Slots^[Slot].Kind = DemolitionActorKind then OBJEKT.AdvanceActorSlotState(Slot)
    else Slots^[Slot].Kind := 0;
  Left := 0;
  for I := 0 to HiddenCount - 1 do
  begin
    HiddenTiles[Left] := HiddenTiles[I];
    Dec(HiddenTiles[Left].Ticks);
    if HiddenTiles[Left].Ticks > 0 then Inc(Left);
  end;
  HiddenCount := Left;
end;

procedure ShowDate(DaysAhead: Integer);
var
  Calendar: PCalendarState;
  Date: TCalendarState;
  I: Integer;
begin
  Calendar := PCalendarState(GameCalendar);
  Date := Calendar^;
  Date.Day := HostDay;
  Date.Month := HostMonth;
  Date.Year := HostYear;
  for I := 1 to DaysAhead do Date.AdvanceDay;
  if (Calendar^.Day = Date.Day) and (Calendar^.Month = Date.Month) and (Calendar^.Year = Date.Year) then Exit;
  Calendar^ := Date;
  GFX.DrawRightInfoText(GFX.PCalendarState(GameCalendar)^.FormatDate);
end;

{ The values with which turning the map looks up a figure's place and picture. }
function ValidFigure(const Figure: TLanFigure): Boolean;
const
  PlaneBankFrames = 31;
  LastPlaneFrame = 16 * PlaneBankFrames - 1;
  ShadowSlots = 100; { a plane's or helicopter's shadow lies this far behind it }
  NormalizeKinds = [PowerPlantActorKind, SewagePlantActorKind, ElephantActorKind, LionActorKind,
    30, 31, 40, 49, 50, 51, 52, DiscoActorKind, 60..64, MissHolidayActorKind, 68, 69,
    FirstGolfActorKind..LastGolfActorKind, FirstTennisEventActorKind..LastTennisEventActorKind];
var
  StructKind: Byte;
begin
  with Figure do
  begin
    Result := (Slot >= FirstWorldActor) and (Slot <= LastActorSlotIndex) and
      (Kind <> 0) and (Kind <= LastLanKind) and
      (Word(Parts[fpSprite]) <= LastActorSprite) and
      (Parts[fpTileX] >= -LastMapTileIndex) and (Parts[fpTileX] <= 2 * LastMapTileIndex) and
      (Parts[fpTileY] >= -LastMapTileIndex) and (Parts[fpTileY] <= 2 * LastMapTileIndex);
    if not Result then Exit;
    if Kind in NormalizeKinds then
    begin
      if (Parts[fpTileX] < 0) or (Parts[fpTileX] > LastMapTileIndex) or
        (Parts[fpTileY] < 0) or (Parts[fpTileY] > LastMapTileIndex) then
      begin
        Result := False;
        Exit;
      end;
      StructKind := StructureTileKindMap^[Parts[fpTileX], Parts[fpTileY]];
      if (MAP.TileRenderDefinitionsPtr^[StructKind].VariantSpan = 0) or
        (MAP.TileRenderDefinitionsPtr^[StructKind].Width = 0) then
      begin
        Result := False;
        Exit;
      end;
    end;
    case Kind of
      Airplane1ActorKind..Airplane3ActorKind:
        Result := (Slot <= LastActorSlotIndex - ShadowSlots) and (Word(Parts[fpState]) < 16) and (Value >= 0) and
          (Value <= LastPlaneFrame - Parts[fpState] * PlaneBankFrames);
      FirstRoadTrafficActorKind..LastRoadTrafficActorKind:
        Result := (Parts[fpTileX] >= 0) and (Parts[fpTileX] <= LastMapTileIndex) and
          (Parts[fpTileY] >= 0) and (Parts[fpTileY] <= LastMapTileIndex) and
          (Word(Parts[fpState]) <= High(TByteAnimationFrameTable)) and (Value >= 0) and
          (Value <= High(TByteAnimationFrameRow));
      Surfer1ActorKind..HarborShip3ActorKind:
        Result := (Parts[fpTileX] >= 0) and (Parts[fpTileX] <= LastMapTileIndex) and
          (Parts[fpTileY] >= 0) and (Parts[fpTileY] <= LastMapTileIndex) and
          (Word(Parts[fpSelector]) < 8) and (Value >= 0) and (Value < 16);
      HelicopterActorKind:
        Result := (Word(Parts[fpSelector]) < 8) and (Value >= 0) and (Value < 16) and
          (Slot <= LastActorSlotIndex - ShadowSlots);
      ShortTileHighlightActorKind, LongTileHighlightActorKind:
        Result := (Parts[fpTileX] >= 0) and (Parts[fpTileX] <= LastMapTileIndex) and
          (Parts[fpTileY] >= 0) and (Parts[fpTileY] <= LastMapTileIndex);
      53..58: Result := Word(Parts[fpState]) <= 40;
    end;
  end;
end;

function ShowFigures(const Figures: TLanFigures; Foreseen: Boolean): Boolean;
var
  I, Count: Integer;

  procedure Take(const Figure: TLanFigure; Good: Boolean);
  begin
    if Good then
    begin
      ShownFigures.Items[Count] := Figure;
      Inc(Count);
    end
    else if (Figure.Slot >= FirstWorldActor) and (Figure.Slot <= LastActorSlotIndex) then
      Slots^[Figure.Slot].Kind := 0;
  end;

begin
  Count := 0;
  for I := 0 to Figures.Count - 1 do Take(Figures.Items[I], ValidFigure(Figures.Items[I]));
  ShownFigures.Count := Count;
  RefreshWorldActors;
  Count := 0;
  for I := 0 to ShownFigures.Count - 1 do
    with Slots^[ShownFigures.Items[I].Slot] do
      Take(ShownFigures.Items[I], (SpriteIndex <= LastActorSprite) and
        (SmallInt(TileX) >= -LastMapTileIndex) and (SmallInt(TileX) <= 2 * LastMapTileIndex) and
        (SmallInt(TileY) >= -LastMapTileIndex) and (SmallInt(TileY) <= 2 * LastMapTileIndex));
  ShownFigures.Count := Count;
  Result := Foreseen or (Count = Figures.Count);
  if not Result then WorldError := 'figure';
end;

{ Lists the changed cells as WorldTiles. }
procedure ListChangedTiles(const Old, New: TLanGrids; Count: Integer);
var
  I, Cell: Integer;
begin
  WorldTileCount := 0;
  if Length(WorldTiles) < Count then SetLength(WorldTiles, Count);
  for I := 0 to Count - 1 do
    with WorldTiles[WorldTileCount] do
    begin
      Cell := ChangedCells[I];
      X := Cell div LanSide;
      Y := Cell mod LanSide;
      Height := Old[lgHeight][Cell] <> New[lgHeight][Cell];
      OldStructure := Ord(Old[lgStructure][Cell]);
      OldVariant := Ord(Old[lgVariant][Cell]);
      RatingOnly :=
        not Height and (Old[lgGround][Cell] = New[lgGround][Cell]) and (Old[lgSlope][Cell] = New[lgSlope][Cell]) and
        (Old[lgStructure][Cell] = New[lgStructure][Cell]) and (Old[lgVariant][Cell] = New[lgVariant][Cell]) and
          (Old[lgOwner][Cell] = New[lgOwner][Cell]);
      if not RatingOnly or not SameMark(Old[lgRating][Cell], New[lgRating][Cell], New[lgStructure][Cell]) then
        Inc(WorldTileCount);
    end;
end;

{ True if the lists hold the same buildings in the same places and no other building came or went on the map. }
function SameBuildings(const Old, New: TLanWorld; ChangedCount: Integer): Boolean;
var
  I, Cell: Integer;
  Counts: TLanCounts;

  function Terrain(const World: TLanWorld): Boolean;
  begin
    Result := Ord(World.Grids[lgStructure][Cell]) in DATEN.TerrainDisplayStructureKinds;
  end;

  function SameKeys(List: TLanList; Bytes: Integer): Boolean;
  var
    I: Integer;
  begin
    Result := False;
    for I := 0 to Integer(Counts[List]) - 1 do
      if SameBytes(Old.Lists[List] + I * LanRecordBytes[List], New.Lists[List] + I * LanRecordBytes[List],
        Bytes) < Bytes then
        Exit;
    Result := True;
  end;

begin
  Result := False;
  Move(TWorldHeader(Pointer(New.Header)^).PlacementCount, Counts, SizeOf(Counts));
  if not CompareMem(@TWorldHeader(Pointer(Old.Header)^).PlacementCount, @Counts, SizeOf(Counts)) then Exit;
  for I := 0 to ChangedCount - 1 do
  begin
    Cell := ChangedCells[I];
    if Terrain(New) then
    begin
      if not Terrain(Old) then Exit;
    end
    { The variant tells which part of the building a tile holds. }
    else if (Old.Grids[lgStructure][Cell] <> New.Grids[lgStructure][Cell]) or
      (Old.Grids[lgVariant][Cell] <> New.Grids[lgVariant][Cell]) then Exit;
  end;
  { Each record starts with its place. The kind follows it, in a placement after the ticks. }
  for I := 0 to Integer(Counts[llPlacements]) - 1 do
    if TPlacements(Pointer(Old.Lists[llPlacements])^)[I].Kind <>
      TPlacements(Pointer(New.Lists[llPlacements])^)[I].Kind then
      Exit;
  Result :=
    SameKeys(llPlacements, 4) and SameKeys(llLodgings, 5) and SameKeys(llFacilities, 5) and SameKeys(llRegions, 2);
end;

{ Before the new map is there: dust where a building goes. }
procedure RemoveOldBuildings(const New: TLanGrids; ChangedCount: Integer);
var
  I, X, Y, Old: Integer;
  Dust: Boolean;
begin
  Dust := False;
  for I := 0 to ChangedCount - 1 do
  begin
    X := ChangedCells[I] div LanSide;
    Y := ChangedCells[I] mod LanSide;
    Old := StructureTileKindMap^[X, Y];
    if (Old in DATEN.TerrainDisplayStructureKinds) or
      not (Ord(New[lgStructure][ChangedCells[I]]) in DATEN.TerrainDisplayStructureKinds) then Continue;
    { The dust of a building covers all of it. }
    if (Old = ConstructionSiteTileKind) or (TileVisualVariantMap^[X, Y] mod
      MAP.TileRenderDefinitionsPtr^[Old].VariantSpan = 0) then
    begin
      ANIM.ClearTileActorsAndSpawnDemolition(Y, X);
      Dust := True;
    end;
  end;
  if Dust then KeepDust(0);
end;

function ApplyWorld(const World: TLanWorld): Boolean;
var
  Live: TLanWorld;
  IncomingHeader, Before: ^TWorldHeader;
  Grids: PWorldMap;
  SameKeys, NewRegions: Boolean;
  Finance: TGeldmenuform;
  Placement, Placements: PPlacementNode;
  Lodging, LodgingList: PLodgingNode;
  Facility, FacilityList: PFacilityNode;
  Region, Regions: PRegionState;
  RegionLink: PRegionLink;
  PlacementLink: PPlacementLink;
  LodgingLink: PLodgingNodeLink;
  FacilityLink: PFacilityNodeLink;
  PlacementData: ^TPlacements;
  LodgingData, FacilityData: ^TBuildings;
  RegionData: ^TRegions;
  I, X, Y, Kind, ClassId, Width, Height, CellOffset, OriginX, OriginY: Integer;
  ChangedCount, Series, Sample, Cell: Integer;
  RegionCell: ^Word;
  Structure: PChar;

  procedure FillLodging(var Node: TLodgingNode; const BuildingData: TBuilding);
  begin
    Node.UnsignedX := BuildingData.X;
    Node.UnsignedY := BuildingData.Y;
    Node.Kind := BuildingData.Kind;
    Node.WeightedTargetPercent := BuildingData.Age;
    Node.DistanceLookupValue := BuildingData.Distance;
    Node.Condition := BuildingData.Condition;
    Node.OccupiedGuests := BuildingData.Count;
    Node.Fee := BuildingData.UnitValue;
    Node.ValueRatioScore := BuildingData.ValueScore;
  end;

  procedure FillFacility(var Node: TFacilityNode; const BuildingData: TBuilding);
  begin
    Node.UnsignedX := BuildingData.X;
    Node.UnsignedY := BuildingData.Y;
    Node.Kind := BuildingData.Kind;
    Node.WeightedTargetPercent := BuildingData.Age;
    Node.DistanceLookupValue := BuildingData.Distance;
    Node.Condition := BuildingData.Condition;
    Node.AllocatedPercent := BuildingData.Count;
    Node.Price := BuildingData.UnitValue;
    Node.ValueRatioScore := BuildingData.ValueScore;
  end;

  procedure FillRegion(var Node: TRegionState; const RegionData: TRegion);
  begin
    Node.RegionId := RegionData.Id;
    Node.LandTileCount := RegionData.LandTileCount;
    Node.CompositePercent := RegionData.CompositePercent;
    Node.GuestBoard.Total := RegionData.BoardTotal;
  end;

  function ValidBuilding(Kind: Integer): Boolean;
  begin
    Result := (Kind >= 0) and (Kind <= LastBuildingKind);
    if Result then
      with MAP.TileRenderDefinitionsPtr^[Kind] do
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
    if (Ground > LastBridgeSpanTerrainKind) or (Slope > MaxSlopeKind) or (Grids^.Owner[X, Y] > MaxCompanyCount) then
      Exit;
    if ((Kind = MAP.RiverBridgeTileKind) and (Variant > 3)) or ((Kind = MAP.BridgeSpanTileKind) and (Variant > 5)) then
      Exit;
    if ((Y = 0) and (Slope = 3)) or ((Y = LastMapTileIndex) and (Slope = 1)) then Exit;
    Period := 1;
    if Kind <> MAP.EmptyStructureTileKind then
    begin
      if not ValidBuilding(Kind) then Exit;
      Period := MAP.TileRenderDefinitionsPtr^[Kind].FramePeriod;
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

  procedure Cover(X, Y, By: Integer);
  begin
    Coverage[X, Y] := By;
    CoveredCells[CoveredCount] := X * LanSide + Y;
    Inc(CoveredCount);
  end;

  procedure Uncover;
  begin
    while CoveredCount > 0 do
    begin
      Dec(CoveredCount);
      Coverage[CoveredCells[CoveredCount] div LanSide, CoveredCells[CoveredCount] mod LanSide] := 0;
    end;
  end;

  function ValidBuildingData(const Building: TBuilding; IsFacility: Boolean): Boolean;
  begin
    Result := False;
    with Building do
    begin
      if (X > LastMapTileIndex) or (Y > LastMapTileIndex) or not ValidBuilding(Kind) then Exit;
      if (Grids^.Structure[X, Y] <> Kind) or (Coverage[X, Y] <> 0) then Exit;
      ClassId := MAP.BuildingAttributesPtr^[Kind].ClassID;
      if (ClassId < Low(ClassCategories)) or (ClassId > High(ClassCategories)) then Exit;
      ClassId := ClassCategories[ClassId];
      if IsFacility then Result := (ClassId in [1, 2]) and (Count >= 0) and (Count <= 255)
      else Result := ClassId = 0;
      Cover(X, Y, 2);
    end;
  end;

begin
  Result := False;
  WorldError := 'header';
  IncomingHeader := Pointer(World.Header);
  Grids := Pointer(World.Grids[lgHeight]); { the coder keeps the grids as TWorldMap has them }
  PlacementData := Pointer(World.Lists[llPlacements]);
  LodgingData := Pointer(World.Lists[llLodgings]);
  FacilityData := Pointer(World.Lists[llFacilities]);
  RegionData := Pointer(World.Lists[llRegions]);
  if (IncomingHeader^.Version <> WorldVersion) or
    (IncomingHeader^.GuestCompany < 1) or (IncomingHeader^.GuestCompany > 2) or (IncomingHeader^.Outcome > LanDraw) or
    (IncomingHeader^.CompanyCount < IncomingHeader^.GuestCompany) or (IncomingHeader^.CompanyCount > MaxCompanyCount) or
    (IncomingHeader^.StormSurge > 1) or (IncomingHeader^.Locale > MAP.LocaleFrench) or
    (IncomingHeader^.Month < 1) or (IncomingHeader^.Month > 12) or
    (IncomingHeader^.Day < 1) or (IncomingHeader^.Day > MonthLengths[IncomingHeader^.Year and 3,
      IncomingHeader^.Month]) or
    (Integer(IncomingHeader^.RegionCount) > High(SmallInt)) or
    (Integer(IncomingHeader^.LodgingCount) + IncomingHeader^.FacilityCount +
      IncomingHeader^.PlacementCount > MaxWorldNodes) then Exit;
  WorldError := 'status';
  if IncomingHeader^.StatusCode = GFX.TileStatusCode then
  begin
    if (IncomingHeader^.StatusTileX > LastMapTileIndex) or (IncomingHeader^.StatusTileY > LastMapTileIndex) then Exit;
  end
  else if IncomingHeader^.StatusCode > High(TStatusMessageTable) then Exit;
  for I := 1 to MaxCompanyCount do
  begin
    if (IncomingHeader^.OwnerColors[I] < 1) or (IncomingHeader^.OwnerColors[I] > MaxCompanyCount) then
    begin
      WorldError := 'company color ' + IntToStr(I) + '=' + IntToStr(IncomingHeader^.OwnerColors[I]);
      Exit;
    end;
    if (Ord(IncomingHeader^.PlayerNames[I][0]) >= SizeOf(IncomingHeader^.PlayerNames[I])) or
      (IncomingHeader^.AdvertisingLevels[I] > MaxAdvertisingLevel) then
    begin
      WorldError := 'company details ' + IntToStr(I);
      Exit;
    end;
  end;
  for I := 1 to 2 do
    if Ord(IncomingHeader^.LanNames[I][0]) >= SizeOf(IncomingHeader^.LanNames[I]) then Exit;
  WorldError := 'renovation period';
  for I := 0 to 1 do
    if IncomingHeader^.Renovation[I] > MaxRenovationPeriod then Exit;
  WorldError := 'finance history';
  for I := Low(IncomingHeader^.History) to High(IncomingHeader^.History) do
    with IncomingHeader^.History[I] do
    begin
      if (Count > MaxFinanceHistorySamples) or (First >= MaxFinanceHistorySamples) or (MaxValue < MinValue) then Exit;
      for Series := 1 to IncomingHeader^.CompanyCount do
        for Sample := 0 to Integer(Count) - 1 do
          { Graph 5 (ratings) keeps MinValue = 1 from init even when a company's rating drops to 0. }
          if ((I = RatingsGraphIndex) and (MinValue > 0) and (Rows[(First + Sample) mod MaxFinanceHistorySamples,
            Series] < 0)) or
            (((I <> RatingsGraphIndex) or (MinValue <= 0)) and (Rows[(First + Sample) mod MaxFinanceHistorySamples,
              Series] < MinValue)) or
            (Rows[(First + Sample) mod MaxFinanceHistorySamples, Series] > MaxValue) then Exit;
    end;
  CaptureWorld(Live);
  Before := Pointer(Live.Header);
  WorldRulesChanged := not CompareMem(@Before^.Rules, @IncomingHeader^.Rules, SizeOf(IncomingHeader^.Rules));
  WorldError := 'game data';
  if WorldRulesChanged and not ValidRules(IncomingHeader^.Rules) then Exit;

  ChangedCount := ListChangedCells(Live, World, AlikeChanges, AlikeWorldChanges, World.Number, ChangedCells);
  for I := 0 to ChangedCount - 1 do
  begin
    X := ChangedCells[I] div LanSide;
    Y := ChangedCells[I] mod LanSide;
    if not ValidGridCell then
    begin
      WorldError := 'tile ' + IntToStr(X) + ',' + IntToStr(Y) + ' ground=' + IntToStr(Grids^.Ground[X, Y]) +
        ' slope=' + IntToStr(Grids^.Slope[X, Y]) + ' structure=' + IntToStr(Grids^.Structure[X, Y]) +
        ' variant=' + IntToStr(Grids^.Variant[X, Y]) + ' owner=' + IntToStr(Grids^.Owner[X, Y]);
      Exit;
    end;
  end;
  ListChangedTiles(Live.Grids, World.Grids, ChangedCount);
  WorldMapChanged := (Before^.StormSurge <> IncomingHeader^.StormSurge) or (WorldTileCount > ManyTiles) or
    not CompareMem(@Before^.OwnerColors, @IncomingHeader^.OwnerColors, SizeOf(IncomingHeader^.OwnerColors));
  SameKeys := SameBuildings(Live, World, ChangedCount);
  NewRegions := SameBytes(Live.Regions, World.Regions, LanRegionBytes) < LanRegionBytes;
  if NewRegions or (IncomingHeader^.RegionCount < Before^.RegionCount) then
  begin
    WorldError := 'region grid';
    RegionCell := Pointer(World.Regions);
    for I := 1 to LanRegionBytes div SizeOf(Word) do
    begin
      if (RegionCell^ > IncomingHeader^.RegionCount) and (RegionCell^ <> NoRegionId) then Exit;
      Inc(RegionCell);
    end;
  end;

  if not SameKeys then
  begin
    Uncover; { what the last check left }
    WorldError := 'placement';
    for I := 0 to Integer(IncomingHeader^.PlacementCount) - 1 do
    begin
      if not ValidBuilding(PlacementData^[I].Kind) then Exit;
      Width := MAP.TileRenderDefinitionsPtr^[PlacementData^[I].Kind].Width;
      Height := MAP.TileRenderDefinitionsPtr^[PlacementData^[I].Kind].Height;
      if (Integer(PlacementData^[I].X) + Width - 1 > LastMapTileIndex) or
        (Integer(PlacementData^[I].Y) + Height - 1 > LastMapTileIndex) then Exit;
      for X := PlacementData^[I].X to Integer(PlacementData^[I].X) + Width - 1 do
        for Y := PlacementData^[I].Y to Integer(PlacementData^[I].Y) + Height - 1 do
          if (Grids^.Structure[X, Y] = ConstructionSiteTileKind) and (Coverage[X, Y] = 0) then Cover(X, Y, 1);
    end;
    WorldError := 'building';
    for I := 0 to Integer(IncomingHeader^.LodgingCount) - 1 do
      if not ValidBuildingData(LodgingData^[I], False) then Exit;
    for I := 0 to Integer(IncomingHeader^.FacilityCount) - 1 do
      if not ValidBuildingData(FacilityData^[I], True) then Exit;
    WorldError := 'building coverage';
    Structure := World.Grids[lgStructure];
    Cell := 0;
    while Cell < LanCells do
    begin
      Kind := Ord(Structure[Cell]);
      if Kind in DATEN.TerrainDisplayStructureKinds then
      begin
        { Most of the island and the sea. }
        Inc(Cell);
        while (Cell <= LanCells - SizeOf(LongInt)) and (PLongInt(Structure + Cell)^ = FourEmptyTiles) do
          Inc(Cell, SizeOf(LongInt));
        Continue;
      end;
      X := Cell div LanSide;
      Y := Cell mod LanSide;
      Inc(Cell);
      if Kind = ConstructionSiteTileKind then
      begin
        if Coverage[X, Y] <> 1 then Exit;
        Continue;
      end;
      ClassId := MAP.BuildingAttributesPtr^[Kind].ClassID;
      if (ClassId < Low(ClassCategories)) or (ClassId > High(ClassCategories)) then Exit;
      if not (ClassCategories[ClassId] in [0, 1, 2]) then Continue;
      with MAP.TileRenderDefinitionsPtr^[Kind] do
      begin
        CellOffset := Grids^.Variant[X, Y] mod VariantSpan;
        OriginX := X - (CellOffset mod Width);
        OriginY := Y - (CellOffset div Width);
      end;
      if (OriginX < 0) or (OriginY < 0) then Exit;
      if (Grids^.Structure[OriginX, OriginY] <> Kind) or (Coverage[OriginX, OriginY] <> 2) then Exit;
    end;
    WorldError := 'region';
    FillChar(ListedRegions, IncomingHeader^.RegionCount + 1, 0);
    for I := 0 to Integer(IncomingHeader^.RegionCount) - 1 do
    begin
      if (RegionData^[I].Id = 0) or (RegionData^[I].Id > IncomingHeader^.RegionCount) or
        ListedRegions[RegionData^[I].Id] then Exit;
      ListedRegions[RegionData^[I].Id] := True;
    end;
  end;

  if SameKeys then
  begin
    WorldError := 'facility';
    for I := 0 to Integer(IncomingHeader^.FacilityCount) - 1 do
      if (FacilityData^[I].Count < 0) or (FacilityData^[I].Count > 255) then Exit;
  end;

  { All validation passed; commit live game state atomically. }
  ActiveCompany := IncomingHeader^.GuestCompany;
  LanCoop := ActiveCompany = 1;
  ActorSlotHighWater := LastCommonSlot; { dust finds a free slot behind the host's figures }
  RemoveOldBuildings(World.Grids, ChangedCount);
  if not SameKeys then
  begin
    { Allocate replacement lists before changing the live world. }
    Placements := nil;
    LodgingList := nil;
    FacilityList := nil;
    Regions := nil;
    try
      PlacementLink := @Placements;
      for I := 0 to Integer(IncomingHeader^.PlacementCount) - 1 do
      begin
        New(Placement);
        FillChar(Placement^, SizeOf(TPlacementNode), 0);
        PlacementLink^ := Placement;
        PlacementLink := @Placement^.Next;
        Placement^.CellX := PlacementData^[I].X;
        Placement^.CellY := PlacementData^[I].Y;
        Placement^.TicksRemaining := PlacementData^[I].Ticks;
        Placement^.Kind := PlacementData^[I].Kind;
        Placement^.CategoryIndex := PlacementData^[I].Category;
      end;
      LodgingLink := @LodgingList;
      for I := 0 to Integer(IncomingHeader^.LodgingCount) - 1 do
      begin
        New(Lodging);
        FillChar(Lodging^, SizeOf(TLodgingNode), 0);
        LodgingLink^ := Lodging;
        LodgingLink := @Lodging^.Next;
        FillLodging(Lodging^, LodgingData^[I]);
      end;
      FacilityLink := @FacilityList;
      for I := 0 to Integer(IncomingHeader^.FacilityCount) - 1 do
      begin
        New(Facility);
        FillChar(Facility^, SizeOf(TFacilityNode), 0);
        FacilityLink^ := Facility;
        FacilityLink := @Facility^.Next;
        FillFacility(Facility^, FacilityData^[I]);
      end;
      RegionLink := @Regions;
      for I := 0 to Integer(IncomingHeader^.RegionCount) - 1 do
      begin
        New(Region);
        FillChar(Region^, SizeOf(TRegionState), 0);
        RegionLink^ := Region;
        RegionLink := @Region^.Next;
        FillRegion(Region^, RegionData^[I]);
      end;

      FreeRegionList;
      FreeLodgingList;
      FreeFacilityList;
      FreePlacementList;
      MAP.RegionHeadOffset := Regions;
      MAP.LodgingHeadOffset := LodgingList;
      MAP.FacilityHeadOffset := FacilityList;
      MAP.PlacementHeadOffset := Placements;
      Regions := nil;
      LodgingList := nil;
      FacilityList := nil;
      Placements := nil;
      HighestRegionId := IncomingHeader^.RegionCount;
      LodgingCount := IncomingHeader^.LodgingCount;
      FacilityCount := IncomingHeader^.FacilityCount;
      PlacementNodeCount := IncomingHeader^.PlacementCount;
    finally
      while Placements <> nil do
      begin
        Placement := Placements;
        Placements := Placement^.Next;
        Dispose(Placement);
      end;
      while LodgingList <> nil do
      begin
        Lodging := LodgingList;
        LodgingList := Lodging^.Next;
        Dispose(Lodging);
      end;
      while FacilityList <> nil do
      begin
        Facility := FacilityList;
        FacilityList := Facility^.Next;
        Dispose(Facility);
      end;
      while Regions <> nil do
      begin
        Region := Regions;
        Regions := Region^.Next;
        Dispose(Region);
      end;
    end;
  end;

  if SameKeys then
  begin
    Placement := MAP.PlacementHeadOffset;
    for I := 0 to Integer(IncomingHeader^.PlacementCount) - 1 do
    begin
      Placement^.TicksRemaining := PlacementData^[I].Ticks;
      Placement^.CategoryIndex := PlacementData^[I].Category;
      Placement := Placement^.Next;
    end;
    Lodging := MAP.LodgingHeadOffset;
    for I := 0 to Integer(IncomingHeader^.LodgingCount) - 1 do
    begin
      FillLodging(Lodging^, LodgingData^[I]);
      Lodging := Lodging^.Next;
    end;
    Facility := MAP.FacilityHeadOffset;
    for I := 0 to Integer(IncomingHeader^.FacilityCount) - 1 do
    begin
      FillFacility(Facility^, FacilityData^[I]);
      Facility := Facility^.Next;
    end;
    Region := MAP.RegionHeadOffset;
    for I := 0 to Integer(IncomingHeader^.RegionCount) - 1 do
    begin
      FillRegion(Region^, RegionData^[I]);
      Region := Region^.Next;
    end;
  end;

  for I := 0 to ChangedCount - 1 do
  begin
    X := ChangedCells[I] div LanSide;
    Y := ChangedCells[I] mod LanSide;
    TerrainHeightMap^[X, Y] := Grids^.Height[X, Y];
    TerrainBaseKindMap^[X, Y] := Grids^.Ground[X, Y];
    StructureTileKindMap^[X, Y] := Grids^.Structure[X, Y];
    TerrainSlopeKindMap^[X, Y] := Grids^.Slope[X, Y];
    TileVisualVariantMap^[X, Y] := Grids^.Variant[X, Y];
    TileOwnerIdMap^[X, Y] := Grids^.Owner[X, Y];
    TileRatingMap^[X, Y] := Grids^.Rating[X, Y];
  end;
  AlikeChanges := Changes.Count;
  AlikeWorldChanges := World.Changes^.Count;
  Growths := World.Growths;
  if SameBytes(Live.Coarse, World.Coarse, LanCoarseBytes) < LanCoarseBytes then CoarseMapValues^ := Grids^.Coarse;
  if NewRegions then
  begin
    TileRegionIdHalfMap^ := Grids^.Region;
    RegionCell := Pointer(TileRegionIdHalfMap);
    for I := 1 to LanRegionBytes div SizeOf(Word) do
    begin
      if RegionCell^ = NoRegionId then RegionCell^ := 0;
      Inc(RegionCell);
    end;
  end;
  for I := 1 to 2 do
    if IncomingHeader^.LanNames[I] = SameName then
      DATEN.LanNames[I] := Copy(IncomingHeader^.PlayerNames[I], 1, SizeOf(IncomingHeader^.LanNames[I]) - 1)
    else DATEN.LanNames[I] := IncomingHeader^.LanNames[I];
  WorldStatusLocale := IncomingHeader^.Locale;
  WorldStatus := IncomingHeader^.StatusText;
  WorldStatusSerial := IncomingHeader^.StatusSerial;
  WorldStatusCode := IncomingHeader^.StatusCode;
  WorldStatusTileX := IncomingHeader^.StatusTileX;
  WorldStatusTileY := IncomingHeader^.StatusTileY;
  LanOutcome := IncomingHeader^.Outcome;
  ActorCountState.LastConfiguredActorIndex := IncomingHeader^.CompanyCount;
  ActorCountState.ComputerOpponentCount := IncomingHeader^.CompanyCount - HumanCompanies;
  StormSurgeActive := IncomingHeader^.StormSurge;
  HostDay := IncomingHeader^.Day;
  HostMonth := IncomingHeader^.Month;
  HostYear := IncomingHeader^.Year;
  for I := 1 to MaxCompanyCount do OwnerColorState.PlayerColorOrder[I - 1] := IncomingHeader^.OwnerColors[I];
  for I := 1 to MaxCompanyCount do
  begin
    TileOwnerDisplayNames[I] := IncomingHeader^.PlayerNames[I];
    PlayerNames[I - 1] := TileOwnerDisplayNames[I];
  end;
  ActorLedgerAndWave.Balances := IncomingHeader^.Ledger.Balances;
  ActorLedgerAndWave.LoanBalances := IncomingHeader^.Ledger.LoanBalances;
  ActorLedgerAndWave.LoanCharges := IncomingHeader^.Ledger.LoanCharges;
  ActorLedgerAndWave.GuestCounts := IncomingHeader^.Ledger.GuestCounts;
  for I := 1 to IncomingHeader^.CompanyCount do
  begin
    ActorStatusPtr^.AdvertisingLevels[I] := IncomingHeader^.AdvertisingLevels[I];
    ActorStatusPtr^.Ratings[I] := IncomingHeader^.Ratings[I];
  end;
  Finance := TGeldmenuform(FinanceMenuFormPtr);
  Finance.FinanceHistoryGraphs^ := IncomingHeader^.History;
  for I := 0 to 1 do RenovationPeriods[I] := IncomingHeader^.Renovation[I];
  if WorldRulesChanged then ApplyRules(IncomingHeader^.Rules);
  ApplyLanFinanceAccounts(IncomingHeader^.Company1Accounts, IncomingHeader^.Company2Accounts);
  WorldError := '';
  Result := True;
end;

initialization
  if (PChar(@Header.Day) - PChar(@Header) <> LanHeaderDayAt) or
    (PChar(@Header.Month) - PChar(@Header) <> LanHeaderMonthAt) or
    (PChar(@Header.Year) - PChar(@Header) <> LanHeaderYearAt) or
    (PChar(@Header.Rules) - PChar(@Header) <> LanRulesAt) or
    (PChar(@Header.PlacementCount) - PChar(@Header) <> LanCountsAt) then
    raise Exception.Create('LANWORLD header layout mismatch with LANCODE constants');
end.
