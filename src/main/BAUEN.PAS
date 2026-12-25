unit BAUEN;
{ Pascal reconstruction of German code segment 21 (15314 bytes).
  Role: WLB*/WLT* road- and building-placement logic, Compbau.dat.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses GFX;

type
  TBuildCoordinate = packed record
    X: SmallInt;
    Y: SmallInt;
  end;
  TActorByteTable = array[2..384] of Byte;
  PActorByteTable = ^TActorByteTable;
  TBuildingEventPriceTable = GFX.TByteIndexedBuildingPrices;
  PBuildingEventPriceTable = ^TBuildingEventPriceTable;
  TBuildStepCounters = packed record
    UnreadPrefix: array[0..1] of Byte;
    SeedAttempts: Byte;
    UnreadAfterSeedAttempts: Byte;
    ConstructionAttempts: Byte;
    UnreadBeforeIslandFailures: array[0..2] of Byte;
    IslandSearchFailures: Byte;
    UnreadBeforeRoadSearchAttempts: Byte;
    RoadPointSearchAttempts: Byte;
    UnreadSuffix: Byte;
  end;
  TActorBuildStepCounters = array[2..257] of TBuildStepCounters;
  PActorBuildStepCounters = ^TActorBuildStepCounters;
  TBuildSearchBudgetTable = GFX.TByteIndexedFootprints;
  PBuildSearchBudgetTable = ^TBuildSearchBudgetTable;
procedure InitializeActorBuildSeeds;
{$IFDEF ENGLISH}
procedure SetScenario10BuildingChoiceCount;
{$ENDIF}
procedure InitializeAuctionBidLimits(Amount: LongInt);
procedure AddBuildingToMatchingChoices(BuildingKind: Byte);
procedure AssignActorBuildingChoice(BuildingKind, ActorIndex: Byte);
procedure StepNextActorTask;
procedure WriteBuildState(var StateFile: file);
procedure ReadBuildState(var StateFile: file);
procedure ResetActorBuildStates;
procedure InitializeBuildState;
procedure ReleaseBuildState;

implementation

{$IFDEF ENGLISH}
uses DATEN, TIMEEVNT, SCHLUSS, WORLDOBJ, ANIM, MAP, UIBASE;
{$ELSE}
uses DATEN, SCHLUSS, WORLDOBJ, ANIM, MAP, UIBASE;
{$ENDIF}

type
  TPlayerCoordinateQueues = array[2..8] of GFX.TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  PPPlayerCoordinateQueues = ^PPlayerCoordinateQueues;
  TPlayerCoordinateQueuePointers = array[2..8] of GFX.TCoordinateQueuePointers;
  PPlayerCoordinateQueuePointers = ^TPlayerCoordinateQueuePointers;
  PPPlayerCoordinateQueuePointers = ^PPlayerCoordinateQueuePointers;
  TConstructionChoices = array[0..12, 0..40] of Byte;
  PConstructionChoices = ^TConstructionChoices;
  PPConstructionChoices = ^PConstructionChoices;
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  PConstructionActorPoints = ^TConstructionActorPoints;
  PPConstructionActorPoints = ^PConstructionActorPoints;
  TConstructionCategoryCapacities = MAP.TAICategoryCapacityTable;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  TBuildingRuleRows = array[0..12, 0..6] of Byte;
  TActorBuildFixedState = packed record
    BuildingEventSlotsSelector: Word;
    case Boolean of
      False: (WaitTickBytes, RedevelopmentTickBytes, LevelingPhaseBytes: array[0..15] of Byte;
        TargetHeightBytes, SampledTileOwnerBytes: array[0..7] of Byte);
      True: (WaitTicks, RedevelopmentTicks, LevelingPhases: array[1..8] of Word;
        TargetHeights, SampledTileOwners: array[1..8] of Byte);
  end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00160002 }
procedure SetScenario10BuildingChoiceCount;
begin
  PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[10, 0] := 7;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00150002 }
procedure InitializeActorBuildSeeds;
var
  Actor: Byte;
  TileY, TileX: Integer;
{$IFDEF HD_WIN32}
  procedure FindFirstOwnedTile(Owner: Byte; var Seed: TBuildCoordinate);
  var
    X, Y: Integer;
  begin
    for X := 1 to MAP.LastMapTileIndex do
      for Y := 1 to MAP.LastMapTileIndex do
        if TileOwnerIdMap^[X, Y] = Owner then
        begin
          Seed.X := X;
          Seed.Y := Y;
          Exit;
        end;
  end;
{$ELSE}
  TileCoord: TBuildCoordinate absolute TileX;
{$ENDIF}
begin
  for Actor := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    PActorByteTable(AIInitialRouteFlags)^[Actor] := 0;
    PActorByteTable(AIBuildStateTablePtr)^[Actor] := 0;
    PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] := 0;
{$IFDEF HD_WIN32}
    FindFirstOwnedTile(Actor, PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor]);
{$ELSE}
    for TileX := 1 to MAP.LastMapTileIndex do
      for TileY := 1 to MAP.LastMapTileIndex do
        if TileOwnerIdMap^[TileX, TileY] = Actor then
        begin
          PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor] := TileCoord;
          { Aliased stores preserve the native early exit from both for loops. }
          TileCoord.X := MAP.LastMapTileIndex;
          TileCoord.Y := MAP.LastMapTileIndex;
        end;
{$ENDIF}
  end;
  for TileX := 1 to MAP.LastMapTileIndex do
    for TileY := 1 to MAP.LastMapTileIndex do
    begin
      Actor := TileOwnerIdMap^[TileX, TileY];
      if (Actor >= 2) and (Actor <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) and
        (TerrainBaseKindMap^[TileX, TileY] >= FirstRoadTerrainKind) and
        (TerrainBaseKindMap^[TileX, TileY] <= LastRiverBridgeTerrainKind) and (Random(3) = 1) then
        AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
          TileY, TileX, Random(4));
    end;
end;

{$F-}
{ ADDRESS: MAIN 0x00150221 }
function ComputeActorAuctionBidLimit(ActorIndex: Byte; Amount: LongInt): LongInt;
var
  BidLimit: LongInt;
  { ADDRESS: MAIN 0x00150167 }
  function ComputeRandomizedBidBudget: LongInt;
  var
    AvailableFunds: LongInt;
  begin
    AvailableFunds := GetActorBalance(ActorIndex) - WORLDOBJ.GetActorLoanBalance(ActorIndex) + MAP.FinanceTerms.LoanLimit;
    if Amount > AvailableFunds then
      ComputeRandomizedBidBudget := 0
    else
      ComputeRandomizedBidBudget := Amount + Random(1000) * (MinInt32(AvailableFunds, Amount * 3) - Amount) div 999;
  end;
begin
  if (ActorIndex >= 2) and (ActorIndex <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
  begin
    if ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] <> 0 then
      BidLimit := 0
    else if MAP.AuctionDecisions.Selector = 21 then
    begin
      if IsValidPackedMapPoint(MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].PackedPosition) then
      begin
        if TileOwnerIdMap^[MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].Position.Lo,
          MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].Position.Hi] = ActorIndex then
          BidLimit := 0
        else
          BidLimit := ComputeRandomizedBidBudget;
      end
      else
        BidLimit := ComputeRandomizedBidBudget;
    end
    else if MAP.AuctionDecisions.Selector <> 22 then
    begin
      if PActorByteTable(AIInitialRouteFlags)^[ActorIndex] <> 0 then
        BidLimit := 0
      else
        BidLimit := ComputeRandomizedBidBudget;
    end
    else
      BidLimit := ComputeRandomizedBidBudget;
  end
  else if ActorIndex = 1 then
  begin
    BidLimit := GetActorBalance(1);
    if (MAP.AuctionDecisions.Selector = 21) and
      IsValidPackedMapPoint(MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].PackedPosition) and
      (TileOwnerIdMap^[MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].Position.Lo,
          MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].Position.Hi] = ActorIndex) then
      BidLimit := 0;
  end
  else
    BidLimit := 0;
  ComputeActorAuctionBidLimit := BidLimit;
end;
{$F+}

{ ADDRESS: MAIN 0x00150373 }
procedure InitializeAuctionBidLimits(Amount: LongInt);
var
  ActorIndex: Integer;
begin
  for ActorIndex := 1 to 8 do
    MAP.AuctionDecisions.BidLimits[ActorIndex] := ComputeActorAuctionBidLimit(Byte(ActorIndex), Amount);
end;

{$F-}
{ ADDRESS: MAIN 0x001503a6 }
function MatchesBuildingChoiceRule(BuildingKind: Byte; RuleIndex: ShortInt): Boolean;
type
  TBuildingChoiceRuleView = packed record
    RequiredBaseScore, AllowedClass1, AllowedClass2, AllowedBuilding1, AllowedBuilding2,
      AllowedBuilding3, AllowedBuilding4: Byte;
  end;
  TBuildingChoiceRuleTable = array[0..12] of TBuildingChoiceRuleView;
  PBuildingChoiceRuleTable = ^TBuildingChoiceRuleTable;
  TBuildingChoiceAttributeTable = GFX.TByteIndexedPlacementRules;
  PBuildingChoiceAttributeTable = ^TBuildingChoiceAttributeTable;
begin
  MatchesBuildingChoiceRule :=
    ((PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].RequiredBaseScore = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].RequiredBaseScore =
        Word(PBuildingChoiceAttributeTable(BuildingAttributesPtr)^[BuildingKind].BaseScore.Value))) and
    ((PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedClass1 = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedClass1 =
        PBuildingChoiceAttributeTable(BuildingAttributesPtr)^[BuildingKind].ClassID) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedClass2 = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedClass2 =
        PBuildingChoiceAttributeTable(BuildingAttributesPtr)^[BuildingKind].ClassID)) and
    ((PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding1 = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding1 = BuildingKind) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding2 = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding2 = BuildingKind) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding3 = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding3 = BuildingKind) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding4 = 255) or
      (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[RuleIndex].AllowedBuilding4 = BuildingKind));
end;
{$F+}

{ ADDRESS: MAIN 0x00150523 }
procedure AddBuildingToMatchingChoices(BuildingKind: Byte);
type
  TBuildingChoiceBucket = packed record
    Count: Byte;
    Items: array[1..40] of Byte;
  end;
  TBuildingChoiceBuckets = array[0..10] of TBuildingChoiceBucket;
  PBuildingChoiceBuckets = ^TBuildingChoiceBuckets;
  PPBuildingChoiceBuckets = ^PBuildingChoiceBuckets;
var
  RuleIndex: ShortInt;
begin
  for RuleIndex := 0 to 10 do
    if MatchesBuildingChoiceRule(BuildingKind, RuleIndex) then
    begin
      Inc(PPBuildingChoiceBuckets(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex].Count);
      PPBuildingChoiceBuckets(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex].Items[
        PPBuildingChoiceBuckets(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex].Count] := BuildingKind;
    end;
end;

{$F-}
{ ADDRESS: MAIN 0x00150582 }
function TryOffsetBuildCoordinate(var Coordinate: TBuildCoordinate; Distance, Direction: Byte): Boolean;
var
  Success: Boolean;
begin
  Success := True;
  case Direction of
    0:
      if (MAP.LastMapTileIndex - Distance) >= Coordinate.Y then
        Coordinate.Y := Distance + Coordinate.Y
      else
        Success := False;
    1:
      if (MAP.LastMapTileIndex - Distance) >= Coordinate.X then
        Coordinate.X := Distance + Coordinate.X
      else
        Success := False;
    2:
      if Distance <= Coordinate.Y then
        Coordinate.Y := Coordinate.Y - Distance
      else
        Success := False;
    3:
      if Distance <= Coordinate.X then
        Coordinate.X := Coordinate.X - Distance
      else
        Success := False;
  else
    Success := False;
  end;
  TryOffsetBuildCoordinate := Success;
end;

{ ADDRESS: MAIN 0x0015064b }
function ClassifyBuildRouteTile(TileY, TileX: Word): Byte;
var
  TileClass: Byte;
{$IFNDEF HD_WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
{$IFDEF HD_WIN32}
  if not IsValidMapPoint(TileX, TileY) then
{$ELSE}
  if not IsValidPackedMapPoint(PackedTile) then
{$ENDIF}
    TileClass := 6
  else if not (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) then
    TileClass := 3
  else if TerrainBaseKindMap^[TileX, TileY] = WaterTerrainKind then
    TileClass := 1
  else if (TerrainBaseKindMap^[TileX, TileY] >= FirstRoadTerrainKind) and
    (TerrainBaseKindMap^[TileX, TileY] <= LastRiverBridgeTerrainKind) then
    TileClass := 4
  else if (TerrainBaseKindMap^[TileX, TileY] > LastRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[TileX, TileY] <= LastRiverTerrainKind) and
    not (TerrainBaseKindMap^[TileX, TileY] in DATEN.RestrictedLineTerrainKinds) then
    TileClass := 2
  else if not (TerrainSlopeKindMap^[TileX, TileY] in DATEN.BuildRouteSlopeKinds) then
    TileClass := 5
  else
    TileClass := 0;
  ClassifyBuildRouteTile := TileClass;
end;

{ ADDRESS: MAIN 0x0015078a }
function SelectActorBuildingChoice(Actor: Byte): Boolean;
var
  CategoryIndex: ShortInt;
  ChoiceSelected, CandidateFound: Boolean;
  Attempts: Integer;
begin
  CategoryIndex := PActorByteTable(AIChosenCategoryTablePtr)^[Actor];
  ChoiceSelected := False;
  { kept: each while loop below runs once, since its body sets CandidateFound; plain statements change the generated code. }
  case CategoryIndex of
    0:
      begin
        CandidateFound := False;
        Attempts := 1;
        while not CandidateFound and (Attempts <= 100) do
        begin
          PActorByteTable(AIChosenBuildingTablePtr)^[Actor] :=
            PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex,
              Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex, 0]) + 1];
          CandidateFound := True;
          ChoiceSelected := True;
          Inc(Attempts);
        end;
      end;
    10:
      begin
        CandidateFound := False;
        Attempts := 1;
        while not CandidateFound and (Attempts <= 100) do
        begin
          PActorByteTable(AIChosenBuildingTablePtr)^[Actor] :=
            PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex,
              Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex, 0]) + 1];
          CandidateFound := True;
          ChoiceSelected := True;
          Inc(Attempts);
        end;
      end;
    4, 5, 6, 7, 8, 9:
      begin
        CandidateFound := False;
        Attempts := 1;
        while not CandidateFound and (Attempts <= 100) do
        begin
          PActorByteTable(AIChosenBuildingTablePtr)^[Actor] :=
            PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex,
              Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex, 0]) + 1];
          CandidateFound := True;
          ChoiceSelected := True;
          Inc(Attempts);
        end;
      end;
    1, 2, 3:
      begin
        PActorByteTable(AIChosenBuildingTablePtr)^[Actor] :=
          PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex,
            Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[CategoryIndex, 0]) + 1];
        ChoiceSelected := True;
      end;
  end;
  SelectActorBuildingChoice := ChoiceSelected;
end;

{ ADDRESS: MAIN 0x00150987 }
function ChooseActorBuildCategory(Actor: Byte): Boolean;
var
  CandidateCoord: TBuildCoordinate;
  RegionId: Word;
  Region: SCHLUSS.PRegionState;
  { ADDRESS: MAIN 0x00150927 }
  function TrySelectActorBuildCategory(RegionValue, Threshold: LongInt; CategoryIndex: ShortInt): Boolean;
  begin
    TrySelectActorBuildCategory := False;
    if MAP.EconomyModelState.CategoryCapacities^[Actor, CategoryIndex] + RegionValue <= Threshold then
    begin
      PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := Byte(CategoryIndex);
      TrySelectActorBuildCategory := True;
    end;
  end;
begin
  CandidateCoord := PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
  RegionId := GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
  if RegionId = 0 then
    ChooseActorBuildCategory := False
  else if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
  begin
    PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 0;
    ChooseActorBuildCategory := True;
  end
  else
  begin
    ChooseActorBuildCategory := True;
    Region := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(RegionId));
    with Region^ do
    begin
      if TrySelectActorBuildCategory(Board0.CategoryValues[6], Board0.Total, 0) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryValues[7] + Random(50), Board0.Total * 3 div 5, 1) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryValues[8] + Random(50), Board0.Total * 3 div 5, 2) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryValues[9] + Random(50), Board0.Total * 3 div 5, 3) then Exit;
      if TrySelectActorBuildCategory(TileCountBalancePercent + Random(20), 51, 4) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryValues[5] + Random(40), Board0.Total * 3 div 5, 4) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryValues[4] + Random(40), Board0.Total * 3 div 5, 5) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryRows[1].Total + Random(40), Board0.Total * 3 div 5, 6) then Exit;
      if TrySelectActorBuildCategory(Board0.CategoryValues[3] + Random(40), Board0.Total * 3 div 5, 7) then Exit;
      if not TrySelectActorBuildCategory(Board0.CategoryRows[2].Total + Random(40), Board0.Total * 3 div 5, 9) then
        if not TrySelectActorBuildCategory(Board0.CategoryRows[0].Total + Random(40), Board0.Total * 3 div 5, 8) then
          PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 10;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00150cb6 }
function HasActorRoadCoverage(Actor: Byte; TileX, TileY: Integer; Width, Height: Byte): Boolean;
var
  ScanX, ScanY: Integer;
  StripCovered: Boolean;
begin
  HasActorRoadCoverage := False;
  StripCovered := True;
  ScanX := TileX - 1;
  while (Width + TileX >= ScanX) and StripCovered do
  begin
    StripCovered := False;
    ScanY := TileY - 3;
    while (Height + TileY - 1 + 3 >= ScanY) and not StripCovered do
    begin
      if IsValidMapPoint(ScanX, ScanY) and (TerrainBaseKindMap^[ScanX, ScanY] >= FirstRoadTerrainKind) and
        (TerrainBaseKindMap^[ScanX, ScanY] <= LastRiverBridgeTerrainKind) and (TileOwnerIdMap^[ScanX, ScanY] = Actor) then
        StripCovered := True;
      Inc(ScanY);
    end;
    Inc(ScanX);
  end;
  if StripCovered then
    HasActorRoadCoverage := True
  else
  begin
    StripCovered := True;
    ScanY := TileY - 1;
    while (Height + TileY >= ScanY) and StripCovered do
    begin
      StripCovered := False;
      ScanX := TileX - 3;
      while (Width + TileX - 1 + 3 >= ScanX) and not StripCovered do
      begin
        if IsValidMapPoint(ScanX, ScanY) and (TerrainBaseKindMap^[ScanX, ScanY] >= FirstRoadTerrainKind) and
          (TerrainBaseKindMap^[ScanX, ScanY] <= LastRiverBridgeTerrainKind) and (TileOwnerIdMap^[ScanX, ScanY] = Actor) then
          StripCovered := True;
        Inc(ScanX);
      end;
      Inc(ScanY);
    end;
    if StripCovered then
      HasActorRoadCoverage := True;
  end;
end;

{ ADDRESS: MAIN 0x00150e30 }
function FindActorBuildSeedInRegion(Actor: Byte; var SeedCoord: TBuildCoordinate): Boolean;
var
  SeedFound: Boolean;
  Attempts, SeedRegionId: Word;
  CandidateX, CandidateY: Integer;
begin
  SeedFound := False;
  Attempts := 0;
  CandidateX := SeedCoord.X;
  CandidateY := SeedCoord.Y;
  SeedRegionId := GetRegionIdAtCell(CandidateX, CandidateY);
  while not SeedFound and (Attempts < 100) do
  begin
    CandidateX := MinInt32(MAP.LastMapTileIndex, MaxInt32(0, Random(5) + (CandidateX - 1 - 1)));
    CandidateY := MinInt32(MAP.LastMapTileIndex, MaxInt32(0, Random(5) + (CandidateY - 1 - 1)));
    if LongInt(SmallInt(GetRegionIdAtCell(CandidateX, CandidateY))) = LongInt(SeedRegionId) then
      if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
      begin
        SeedFound := True;
        SeedCoord.X := CandidateX;
        SeedCoord.Y := CandidateY;
      end
      else if (TerrainBaseKindMap^[CandidateX, CandidateY] >= FirstRoadTerrainKind) and
        (TerrainBaseKindMap^[CandidateX, CandidateY] <= LastRiverBridgeTerrainKind) then
      begin
        SeedFound := True;
        SeedCoord.X := CandidateX;
        SeedCoord.Y := CandidateY;
      end;
    Inc(Attempts);
  end;
  FindActorBuildSeedInRegion := SeedFound;
end;
{$F+}

const
  MinimumIslandTiles = 200;

type
  TBuildFootprintTable = GFX.TByteIndexedFootprints;
  PBuildFootprintTable = ^TBuildFootprintTable;

{$F-}
{ ADDRESS: MAIN 0x00151309 }
function FindActorBuildSiteNearSeed(Actor: Byte; var SearchCoord: TBuildCoordinate): Boolean;
const
  SearchSpan = 17;
  SearchRadius = 8;
var
  SeedRegionId: Word;
  BuildingKind: Byte;
  Attempts: Word;
  SiteFound: Boolean;
  SeedX, SeedY, CandidateX, CandidateY: Integer;
  { ADDRESS: MAIN 0x00151269 }
  function IsValidActorBuildSite(SiteX, SiteY: Integer): Boolean;
    { ADDRESS: MAIN 0x00150f67 }
    function IsBuildFootprintTerrainClear: Boolean;
    var
      ScanX, ScanY: Integer;
    begin
      IsBuildFootprintTerrainClear := True;
      for ScanX := SiteX to PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width + SiteX - 1 do
        for ScanY := SiteY to PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height + SiteY - 1 do
          if not IsValidMapPoint(ScanX, ScanY) then
            IsBuildFootprintTerrainClear := False
          else if not (StructureTileKindMap^[ScanX, ScanY] in TerrainLikeStructureKinds) then
            IsBuildFootprintTerrainClear := False
          else if TerrainBaseKindMap^[ScanX, ScanY] >= FirstRoadTerrainKind then
            IsBuildFootprintTerrainClear := False
          else if (BuildingKind >= MAP.FirstHarborTileKind) and (BuildingKind <= MAP.LastHarborTileKind) then
            if GetMaxCellHeight(ScanX, ScanY) <> 1 then
              IsBuildFootprintTerrainClear := False
            { kept: never true after the "<> 1" test above; dropping it changes the generated code. }
            else if GetMaxCellHeight(ScanX, ScanY) < 1 then
              IsBuildFootprintTerrainClear := False;
    end;

    { ADDRESS: MAIN 0x001511f7 }
    function MeetsActorBuildSiteRules: Boolean;
    type
      TConstructionRules = GFX.TByteIndexedPlacementRules;
      PConstructionRules = ^TConstructionRules;

      { ADDRESS: MAIN 0x00151098 }
      function HasNearbyOwnedClass01Tile: Boolean;
      var
        ScanX, ScanY: Integer;
        MatchingTileFound: Boolean;
      begin
        HasNearbyOwnedClass01Tile := False;
        MatchingTileFound := False;
        ScanX := SiteX - 1 - 1;
        while (PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width + SiteX - 1 + 2 >= ScanX) and
          not MatchingTileFound do
        begin
          ScanY := SiteY - 1 - 1;
          while (PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height + SiteY - 1 + 2 >= ScanY) and
            not MatchingTileFound do
          begin
            if IsValidMapPoint(ScanX, ScanY) and not (StructureTileKindMap^[ScanX, ScanY] in TerrainLikeStructureKinds) and
              (TileOwnerIdMap^[ScanX, ScanY] = Actor) and
              ((SmallInt(PConstructionRules(BuildingAttributesPtr)^[StructureTileKindMap^[ScanX, ScanY]].ClassID) = 0) or
                (SmallInt(PConstructionRules(BuildingAttributesPtr)^[StructureTileKindMap^[ScanX, ScanY]].ClassID) = 1)) then
            begin
              HasNearbyOwnedClass01Tile := True;
              MatchingTileFound := True;
            end;
            Inc(ScanY);
          end;
          Inc(ScanX);
        end;
      end;
    begin
      MeetsActorBuildSiteRules := True;
      { kept: a one-label case; an if test changes the generated code. }
      case PActorByteTable(AIChosenCategoryTablePtr)^[Actor] of
        10:
          if GetCoarseMapValue(SiteX, SiteY) < 180 then
            MeetsActorBuildSiteRules := False;
      end;
      case SmallInt(PConstructionRules(BuildingAttributesPtr)^[BuildingKind].ClassID) of
        { kept: this label order is the native compare order; sorting the labels changes the generated code. }
        11, 9:
          if HasNearbyOwnedClass01Tile then
            MeetsActorBuildSiteRules := False;
      end;
    end;
  begin
    IsValidActorBuildSite := False;
    if LongInt(SmallInt(GetRegionIdAtCell(SiteX, SiteY))) = LongInt(SeedRegionId) then
      if IsBuildFootprintTerrainClear then
        if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
          IsValidActorBuildSite := True
        else if HasActorRoadCoverage(Actor, SiteX, SiteY,
          Byte(PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width),
          Byte(PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height)) then
          if MeetsActorBuildSiteRules then
            IsValidActorBuildSite := True;
  end;
begin
  BuildingKind := PActorByteTable(AIChosenBuildingTablePtr)^[Actor];
  Attempts := 0;
  SiteFound := False;
  SeedX := SearchCoord.X;
  SeedY := SearchCoord.Y;
  SeedRegionId := GetRegionIdAtCell(SeedX, SeedY);
  if SeedRegionId <> 0 then
    while not SiteFound and (Attempts <= 50) do
    begin
      CandidateX := Random(SearchSpan) +
        (SeedX - SearchRadius - PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width + 1);
      CandidateY := Random(SearchSpan) +
        (SeedY - SearchRadius - PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height + 1);
      if IsValidActorBuildSite(CandidateX, CandidateY) then
      begin
        SiteFound := True;
        SearchCoord.X := CandidateX;
        SearchCoord.Y := CandidateY;
      end;
      Inc(Attempts);
    end;
  FindActorBuildSiteNearSeed := SiteFound;
end;

{ ADDRESS: MAIN 0x001513f6 }
function PrepareActorBuildSearchSeed(ActorIndex: Byte): Boolean;
var
  SearchSeed: TBuildCoordinate;
  SeedFound: Boolean;
begin
  SearchSeed := PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[ActorIndex];
  SeedFound := FindActorBuildSeedInRegion(ActorIndex, SearchSeed);
  if SeedFound then
    PPConstructionActorPoints(@MAP.AIConstruction.SearchSeedPoints)^^[ActorIndex] := SearchSeed;
  PrepareActorBuildSearchSeed := SeedFound;
end;

{ ADDRESS: MAIN 0x00151454 }
function FindActorBuildingPlacement(ActorIndex: Byte): Boolean;
var
  BuildSite: TBuildCoordinate;
  SiteFound: Boolean;
begin
  BuildSite := PPConstructionActorPoints(@MAP.AIConstruction.SearchSeedPoints)^^[ActorIndex];
  SiteFound := FindActorBuildSiteNearSeed(ActorIndex, BuildSite);
  if SiteFound then
    PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[ActorIndex] := BuildSite;
  FindActorBuildingPlacement := SiteFound;
end;

{ ADDRESS: MAIN 0x001514b2 }
procedure QueueBuildRouteStartsAroundFootprint(BuildingKind: Byte; FootprintOrigin: TBuildCoordinate; Actor: Byte);
var
  FootprintMaxY, FootprintMaxX, TileY, TileX: Integer;
begin
  GFX.ClearCoordinateQueue(@PPPlayerCoordinateQueuePointers(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
  FootprintMaxX := PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width + FootprintOrigin.X - 1;
  FootprintMaxY := PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height + FootprintOrigin.Y - 1;
  for TileX := FootprintOrigin.X - 2 to FootprintMaxX + 2 do
    for TileY := FootprintOrigin.Y - 2 to FootprintMaxY + 2 do
      if (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) and
        (TerrainSlopeKindMap^[TileX, TileY] in DATEN.BuildRouteSlopeKinds) and (GFX.GetMinCellHeight(TileX, TileY) > 0) then
      begin
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor],
          TileY, TileX, 0);
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor],
          TileY, TileX, 1);
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor],
          TileY, TileX, 2);
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor],
          TileY, TileX, 3);
      end;
end;

{ ADDRESS: MAIN 0x0015163b }
function TryActorConstruction(Actor: Byte): Word;
var
  ConstructionCost: LongInt;
  PlacementResult: Word;
begin
  PlacementResult :=
    GFX.ValidateTilePlacement(PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor].X,
      PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor].Y,
      PActorByteTable(AIChosenBuildingTablePtr)^[Actor], Actor, ConstructionCost);
  if PlacementResult = MAP.StatusPlayerCannotAfford then
    PlacementResult := 0;
  if PlacementResult = 0 then
  begin
    WORLDOBJ.PlaceConstruction(LongInt(PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor]),
      PActorByteTable(AIChosenBuildingTablePtr)^[Actor], Actor,
      PActorByteTable(AIChosenCategoryTablePtr)^[Actor], ConstructionCost);
    if (PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0) and (PActorByteTable(AIChosenCategoryTablePtr)^[Actor] = 0) then
      QueueBuildRouteStartsAroundFootprint(PActorByteTable(AIChosenBuildingTablePtr)^[Actor],
        PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor], Actor);
  end;
  TryActorConstruction := PlacementResult;
end;

{ ADDRESS: MAIN 0x0015173b }
function StepActorFootprintLeveling(Actor: Byte): Boolean;
type
  TBuildingLevelModes = GFX.TByteIndexedPlacementRules;
  PBuildingLevelModes = ^TBuildingLevelModes;
const
  SelectLevelHeight = 0;
  LevelFootprint = 1;
var
  Cost: LongInt;
  FootprintOrigin: TBuildCoordinate;
  BuildingKind, LowestHeight, HighestHeight, TargetHeight: Byte;
  TileX, TileY: Integer;
  TileHandled: Boolean;
  UnusedFrameByte: Byte;
  LevelingResult: Word;
  RowAttempt, ColumnAttempt, ColumnCount, RowCount: Integer;
  LevelingState: TActorBuildFixedState absolute MAP.AIWaitTicks;
begin
  if LevelingState.LevelingPhases[Actor] = SelectLevelHeight then
  begin
    FootprintOrigin := PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
    BuildingKind := PActorByteTable(AIChosenBuildingTablePtr)^[Actor];
    LowestHeight := DATEN.LevelingMinHeightSeedBytes[0];
    HighestHeight := 0;
    for TileX := FootprintOrigin.X - 1 to
      PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width + FootprintOrigin.X - 1 do
      for TileY := FootprintOrigin.Y - 1 to
        PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height + FootprintOrigin.Y - 1 do
      begin
        LowestHeight := GFX.MinInt32(LowestHeight, TerrainHeightMap^[TileX, TileY]);
        HighestHeight := GFX.MaxInt32(HighestHeight, TerrainHeightMap^[TileX, TileY]);
      end;
    TargetHeight := (HighestHeight + LowestHeight) div 2;
    if (TargetHeight > 0) and (TargetHeight < 10) and
      (((PBuildingLevelModes(BuildingAttributesPtr)^[BuildingKind].TerrainPlacementRule = 0) and (TargetHeight <= 2)) or
        ((PBuildingLevelModes(BuildingAttributesPtr)^[BuildingKind].TerrainPlacementRule = 1) and (TargetHeight >= 3)) or
        (PBuildingLevelModes(BuildingAttributesPtr)^[BuildingKind].TerrainPlacementRule = 2)) then
    begin
      LevelingState.TargetHeights[Actor] := TargetHeight;
      LevelingState.LevelingPhases[Actor] := LevelFootprint;
      StepActorFootprintLeveling := False;
    end
    else
    begin
      { kept: the phase is already SelectLevelHeight here; dropping the store changes the generated code. }
      LevelingState.LevelingPhases[Actor] := SelectLevelHeight;
      StepActorFootprintLeveling := True;
    end;
  end
  else if LevelingState.LevelingPhases[Actor] = LevelFootprint then
  begin
    Cost := 0;
    FootprintOrigin := PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
    BuildingKind := PActorByteTable(AIChosenBuildingTablePtr)^[Actor];
    TileHandled := False;
    LevelingResult := 0;
    ColumnAttempt := 1;
    ColumnCount := PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Width + 1;
    TileX := Random(ColumnCount);
    while (ColumnAttempt <= ColumnCount) and not TileHandled do
    begin
      RowAttempt := 1;
      RowCount := PBuildFootprintTable(TileRenderDefinitionsPtr)^[BuildingKind].Height + 1;
      TileY := Random(RowCount);
      while (RowAttempt <= RowCount) and not TileHandled do
      begin
        if (TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <> 0) and
          (TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <> Actor) then
        begin
          LevelingState.SampledTileOwners[Actor] :=
            TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1];
          TileHandled := True;
          LevelingResult := 1;
        end
        else if TerrainHeightMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <>
          GFX.MinInt32(10, LevelingState.TargetHeights[Actor]) then
        begin
          LevelingResult := MAP.StepVertexTowardHeightWithCost(TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1,
            GFX.MinInt32(10, LevelingState.TargetHeights[Actor]), Actor, Cost);
          TileHandled := True;
        end;
        Inc(RowAttempt);
        TileY := (TileY + 17) mod RowCount;
      end;
      Inc(ColumnAttempt);
      TileX := (TileX + 17) mod ColumnCount;
    end;
    if not TileHandled or (LevelingResult <> 0) then
    begin
      StepActorFootprintLeveling := True;
      LevelingState.LevelingPhases[Actor] := SelectLevelHeight;
    end
    else
      StepActorFootprintLeveling := False;
  end;
end;

{ ADDRESS: MAIN 0x00151b0a }
function ExtendActorBuildRoute(Actor: Byte): Boolean;
var
  RouteExtended: Boolean;
  StartCoord, EndCoord, PlacedEndCoord: TBuildCoordinate;
  RouteDirection: Byte;
begin
  StartCoord := PPConstructionActorPoints(@MAP.AIConstruction.RouteStartPoints)^^[Actor];
  RouteDirection := PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor];
  EndCoord := StartCoord;
  if not TryOffsetBuildCoordinate(EndCoord, 5, RouteDirection) then
    RouteExtended := False
  else
  begin
    RouteExtended := WORLDOBJ.TryPlaceConstructionLine(StartCoord.Y, StartCoord.X, EndCoord.Y, EndCoord.X,
      WORLDOBJ.TConstructionPoint(PlacedEndCoord), Actor);
    if RouteExtended then
    begin
      EndCoord.X := PlacedEndCoord.X;
      EndCoord.Y := PlacedEndCoord.Y;
      PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor] := EndCoord;
      if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
      begin
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
          StartCoord.Y, StartCoord.X, (Integer(RouteDirection) + 2) mod 4);
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
          EndCoord.Y, EndCoord.X, RouteDirection);
        if GFX.GetMaxCellHeight(EndCoord.X, EndCoord.Y) = GFX.GetMinCellHeight(EndCoord.X, EndCoord.Y) then
        begin
          GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 3) mod 4);
        end;
        if GFX.GetMaxCellHeight(StartCoord.X, StartCoord.Y) = GFX.GetMinCellHeight(StartCoord.X, StartCoord.Y) then
        begin
          GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            StartCoord.Y, StartCoord.X, (Integer(RouteDirection) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            StartCoord.Y, StartCoord.X, (Integer(RouteDirection) + 3) mod 4);
        end;
      end
      else
      begin
        GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
          EndCoord.Y, EndCoord.X, RouteDirection);
        if ((GFX.AbsDifference32(EndCoord.X, StartCoord.X) >= 2) or
            (GFX.AbsDifference32(EndCoord.Y, StartCoord.Y) >= 2)) and
          (GFX.GetMaxCellHeight(EndCoord.X, EndCoord.Y) = GFX.GetMinCellHeight(EndCoord.X, EndCoord.Y)) then
        begin
          GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(@PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 3) mod 4);
        end;
      end;
    end;
  end;
  ExtendActorBuildRoute := RouteExtended;
end;

{ ADDRESS: MAIN 0x00151ded }
function SelectQueuedRouteStart(Actor: Byte): Boolean;
type
  TRouteStartMapPoints = array[2..8] of GFX.TMapPoint;
  PRouteStartMapPoints = ^TRouteStartMapPoints;
  PPRouteStartMapPoints = ^PRouteStartMapPoints;
var
  QueueCount, QueueIndex: Byte;
begin
  if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
  begin
    QueueCount := GFX.GetCoordinateQueueCount(@PPPlayerCoordinateQueuePointers(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
    if QueueCount > 0 then
    begin
      QueueIndex := Random(QueueCount) + 1;
      PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor] :=
        GFX.GetCoordinateQueueEntry(PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor], QueueIndex,
          PPRouteStartMapPoints(@MAP.AIConstruction.RouteStartPoints)^^[Actor]);
      GFX.RemoveCoordinateQueueEntry(PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor], QueueIndex);
      SelectQueuedRouteStart := True;
    end
    else
      SelectQueuedRouteStart := False;
  end
  else
  begin
    QueueCount := GFX.GetCoordinateQueueCount(@PPPlayerCoordinateQueuePointers(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
    if QueueCount > 0 then
    begin
      QueueIndex := Random(QueueCount) + 1;
      PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor] :=
        GFX.GetCoordinateQueueEntry(PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor], QueueIndex,
          PPRouteStartMapPoints(@MAP.AIConstruction.RouteStartPoints)^^[Actor]);
      GFX.RemoveCoordinateQueueEntry(PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor], QueueIndex);
      SelectQueuedRouteStart := True;
    end
    else
      SelectQueuedRouteStart := False;
  end;
end;

{ ADDRESS: MAIN 0x00151f44 }
function TryPrepareQueuedBuildPosition(Actor: Byte): Boolean;
var
  PositionFound, QueueEmpty: Boolean;
  Attempts: LongInt;
  RouteCoord: TBuildCoordinate;
  RouteDirection, TileClass: Byte;
begin
  PositionFound := False;
  QueueEmpty := False;
  Attempts := 1;
  while (Attempts <= 10) and not PositionFound and not QueueEmpty do
    if SelectQueuedRouteStart(Actor) then
    begin
      RouteCoord := PPConstructionActorPoints(@MAP.AIConstruction.RouteStartPoints)^^[Actor];
      RouteDirection := PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor];
      if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
        MAP.TryLevelTerrainEdge(RouteCoord.Y, RouteCoord.X, RouteDirection, Actor);
      if TryOffsetBuildCoordinate(RouteCoord, 1, RouteDirection) then
      begin
        TileClass := ClassifyBuildRouteTile(RouteCoord.Y, RouteCoord.X);
        if TileClass = 0 then
          PositionFound := True
        else if TileClass <> 5 then
          Inc(Attempts)
        else if MAP.TryLevelTerrainEdge(RouteCoord.Y, RouteCoord.X, RouteDirection, Actor) <> 0 then
          PositionFound := True
        else
          Inc(Attempts);
      end
      else
        Inc(Attempts);
    end
    else
      QueueEmpty := True;
  TryPrepareQueuedBuildPosition := PositionFound;
end;

{ ADDRESS: MAIN 0x00152060 }
function TryFindActorRoadBuildPoint(Actor: Byte): Boolean;
var
  PositionFound: Boolean;
begin
  PositionFound := TryPrepareQueuedBuildPosition(Actor);
  TryFindActorRoadBuildPoint := PositionFound;
end;

{ ADDRESS: MAIN 0x0015207b }
function FindActorStartingIsland(Actor: Byte): Boolean;
const
  IslandSearchLimit = 100;
var
  CandidateCoord: TBuildCoordinate;
  Attempts: Word;
  CandidateRegion: SCHLUSS.PRegionState;
  RegionId: Word;
begin
  CandidateCoord := PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
  Attempts := 0;
  RegionId := GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
  CandidateRegion := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(RegionId));
  while ((RegionId = 0) or (CandidateRegion^.LandTileCount < MinimumIslandTiles)) and (Attempts < IslandSearchLimit) do
  begin
    Inc(Attempts);
    case Random(4) of
      0: CandidateCoord.X := GFX.MinInt32(MAP.LastMapTileIndex, CandidateCoord.X + Random(20));
      1: CandidateCoord.X := GFX.MaxInt32(0, CandidateCoord.X - Random(20));
      2: CandidateCoord.Y := GFX.MinInt32(MAP.LastMapTileIndex, CandidateCoord.Y + Random(20));
      3: CandidateCoord.Y := GFX.MaxInt32(0, CandidateCoord.Y - Random(20));
    end;
    RegionId := GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
    CandidateRegion := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(RegionId));
  end;
  if Attempts >= IslandSearchLimit then
    FindActorStartingIsland := False
  else
  begin
    FindActorStartingIsland := True;
    PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor] := CandidateCoord;
  end;
end;

{ ADDRESS: MAIN 0x001521de }
function FindDifferentIslandForActor(Actor: Byte): Boolean;
const
  IslandSearchLimit = 50;
var
  CandidateCoord: TBuildCoordinate;
  InitialRegionId: Word;
  Attempts: Word;
  InitialRegion: SCHLUSS.PRegionState;
begin
  CandidateCoord := PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
  InitialRegionId := GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
  InitialRegion := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(InitialRegionId));
{$IFDEF FREE_DATA}
  if InitialRegion = nil then
  begin
    FindDifferentIslandForActor := FindActorStartingIsland(Actor);
    Exit;
  end;
{$ENDIF}
  Attempts := 0;
  while ((GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y) = 0) or
      (InitialRegionId = SmallInt(GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y))) or
      (InitialRegion^.LandTileCount < MinimumIslandTiles)) and (Attempts < IslandSearchLimit) do
  begin
    Inc(Attempts);
    case Random(4) of
      0: CandidateCoord.X := GFX.MinInt32(MAP.LastMapTileIndex, CandidateCoord.X + Random(15));
      1: CandidateCoord.X := GFX.MaxInt32(0, CandidateCoord.X - Random(15));
      2: CandidateCoord.Y := GFX.MinInt32(MAP.LastMapTileIndex, CandidateCoord.Y + Random(15));
      3: CandidateCoord.Y := GFX.MaxInt32(0, CandidateCoord.Y - Random(15));
    end;
  end;
  if Attempts >= IslandSearchLimit then
    FindDifferentIslandForActor := False
  else
  begin
    FindDifferentIslandForActor := True;
    PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor] := CandidateCoord;
  end;
end;

{ ADDRESS: MAIN 0x00152463 }
procedure AdvanceActorBuildingState(Actor: Byte);
const
  IdleText = 'WLBNichtstun';
  FindStartingIslandText = 'WLBStartInselsuchen';
  ChangeIslandText = 'WLBInselwechseln';
  ChooseCategoryText = 'WLBGebaeudeartauswaehlen';
  ChooseBuildingText = 'WLBGebaeudewaehlen';
  FindBuildSeedText = 'WLBGebaeudeBauPunktsuchen';
  FindBuildSiteText = 'WLBGebaeudeBauPunktsuchen2';
  BuildText = 'WLBGebaeudebauen';
  LevelBuildSiteText = 'WLBBauplatzebenmachen';
  EqualizeBuildHeightText = 'WLBBauplatzhoeheausgleichen';
  BuildRoadText = 'WLBStrassebauen';
  FindRoadStartText = 'WLBStrassenBauPunktsuchen';
var
  ConstructionResult: Integer;
begin
  if ActorStatusPtr^.BankruptcyEventIssuedBytes[Actor] <> 0 then Exit;
  case ShortInt(PActorByteTable(AIBuildStateTablePtr)^[Actor]) of
    11: AIBuildStateText := IdleText;
    9:
      begin
        AIBuildStateText := FindStartingIslandText;
        if FindActorStartingIsland(Actor) then
        begin
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 1;
          PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 0;
          PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] := 1;
          PActorByteTable(AIInitialRouteFlags)^[Actor] := 1;
        end;
      end;
    8:
      begin
        AIBuildStateText := ChangeIslandText;
        if FindDifferentIslandForActor(Actor) then
        begin
          PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].IslandSearchFailures := 0;
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 1;
          PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 0;
          PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] := 1;
          PActorByteTable(AIInitialRouteFlags)^[Actor] := 1;
        end
        else
        begin
          Inc(PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].IslandSearchFailures);
          if PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].IslandSearchFailures >= 100 then
          begin
            PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].IslandSearchFailures := 0;
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 1;
            PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 0;
            PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] := 1;
            PActorByteTable(AIInitialRouteFlags)^[Actor] := 1;
          end;
        end;
      end;
    0:
      begin
        AIBuildStateText := ChooseCategoryText;
        ChooseActorBuildCategory(Actor);
        PActorByteTable(AIBuildStateTablePtr)^[Actor] := 1;
      end;
    1:
      begin
        AIBuildStateText := ChooseBuildingText;
        if SelectActorBuildingChoice(Actor) then
        begin
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 2;
          PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].SeedAttempts := 0;
        end
        else
        begin
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 0;
          PActorByteTable(AITaskStateTablePtr)^[Actor] := 4;
        end;
      end;
    2:
      begin
        AIBuildStateText := FindBuildSeedText;
        Inc(PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].SeedAttempts);
        if PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].SeedAttempts > MinInt32(8,
            PBuildSearchBudgetTable(TileRenderDefinitionsPtr)^[PActorByteTable(AIChosenBuildingTablePtr)^[Actor]].VariantSpan)
          * 4 then
        begin
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 10;
          if PActorByteTable(AITaskStateTablePtr)^[Actor] <> 1 then
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
        end
        else if PrepareActorBuildSearchSeed(Actor) then
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 3;
      end;
    3:
      begin
        AIBuildStateText := FindBuildSiteText;
        if FindActorBuildingPlacement(Actor) then
        begin
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 4;
          PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].ConstructionAttempts := 0;
        end
        else
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 2;
      end;
    4:
      begin
        AIBuildStateText := BuildText;
        Inc(PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].ConstructionAttempts);
        ConstructionResult := TryActorConstruction(Actor);
        if ConstructionResult = 0 then
        begin
          if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
          begin
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 10;
            PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] := 0;
          end
          else
          begin
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 0;
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
          end;
        end
        else if PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].ConstructionAttempts > 1 then
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 2
        else
          case ConstructionResult of
            MAP.StatusLevelGroundRequired: PActorByteTable(AIBuildStateTablePtr)^[Actor] := 5;
            MAP.StatusTerrainTooUneven: PActorByteTable(AIBuildStateTablePtr)^[Actor] := 6;
          else
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 2;
          end;
      end;
    5:
      begin
        AIBuildStateText := LevelBuildSiteText;
        if StepActorFootprintLeveling(Actor) then
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 4;
      end;
    6:
      begin
        AIBuildStateText := EqualizeBuildHeightText;
        if StepActorFootprintLeveling(Actor) then
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 4;
      end;
    7:
      begin
        AIBuildStateText := BuildRoadText;
        if DragPreviewActiveFlag = 0 then
          if ExtendActorBuildRoute(Actor) then
          begin
            if PActorByteTable(AITaskStateTablePtr)^[Actor] <> 1 then
            begin
              PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
              PActorByteTable(AIBuildStateTablePtr)^[Actor] := 0;
            end
            else
            begin
              PActorByteTable(AIBuildStateTablePtr)^[Actor] := 2;
              PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].SeedAttempts := 0;
            end;
            PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].RoadPointSearchAttempts := 0;
            if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
              PActorByteTable(AIInitialRouteFlags)^[Actor] := 0;
          end
          else
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 10;
      end;
    10:
      begin
        AIBuildStateText := FindRoadStartText;
        Inc(PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].RoadPointSearchAttempts);
        if PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].RoadPointSearchAttempts <= 20 then
        begin
          if TryFindActorRoadBuildPoint(Actor) then
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 7;
        end
        else
        begin
          PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].RoadPointSearchAttempts := 0;
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 8;
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00152a60 }
procedure BalanceActorLoans(ActorIndex: Byte);
type
  TLoanRequestFlags = array[1..8] of Byte;
var
  LoanRequestFlags: TLoanRequestFlags absolute MAP.ActorLoanRequestFlags;
begin
  while (GetActorBalance(ActorIndex) < 0) and (LoanRequestFlags[ActorIndex] = 0) do
    TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, ActorIndex);
  while (GetActorBalance(ActorIndex) > MAP.FinanceTerms.AILoanStep) and
    (WORLDOBJ.GetActorLoanBalance(ActorIndex) >= MAP.FinanceTerms.AILoanStep) do
    TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, ActorIndex);
end;

{ ADDRESS: MAIN 0x00152ade }
function FindLowestEligibleBuildingPercent(var SelectedCoord: TBuildCoordinate; Actor: Byte): Boolean;
type
  PFirstRegionChildView = ^TFirstRegionChildView;
  TFirstRegionChildView = packed record
    StructureKind: Byte;
    WeightedTargetPercent, DistanceLookupValue: Byte;
    Coord: TBuildCoordinate;
    Condition: Byte;
    Next: PFirstRegionChildView;
    RequestedCount: LongInt;
    ClassZeroCount: SmallInt;
    Fee: LongInt;
  end;
  PSecondRegionChildView = ^TSecondRegionChildView;
  TSecondRegionChildView = packed record
    StructureKind: Byte;
    WeightedTargetPercent, DistanceLookupValue: Byte;
    Coord: TBuildCoordinate;
    Condition: Byte;
    Next: PSecondRegionChildView;
    AllocatedCount, RequestedCount: LongInt;
    ValueBand, AllocatedPercent: Byte;
    Price: LongInt;
  end;
  TConstructionCosts = GFX.TByteIndexedBuildingPrices;
  PConstructionCosts = ^TConstructionCosts;
  TConstructionRules = GFX.TByteIndexedPlacementRules;
  PConstructionRules = ^TConstructionRules;
  PPFirstRegionChildView = ^PFirstRegionChildView;
  PPSecondRegionChildView = ^PSecondRegionChildView;
var
  BestPercent: Integer;
  FirstChild: PFirstRegionChildView;
  SecondChild: PSecondRegionChildView;
begin
  BestPercent := 100;
  FirstChild := PPFirstRegionChildView(@MAP.FirstRegionChildHeadOffset)^;
  while FirstChild <> nil do
  begin
    with FirstChild^ do
      if TileOwnerIdMap^[Coord.X, Coord.Y] = Actor then
        if PConstructionCosts(BuildingPricesPtr)^[StructureKind].MaintenanceCost > ClassZeroCount * Fee then
          if ClassZeroCount * 100 div PConstructionRules(BuildingAttributesPtr)^[StructureKind].Capacity < BestPercent then
          begin
            SelectedCoord := Coord;
            BestPercent := ClassZeroCount * 100 div PConstructionRules(BuildingAttributesPtr)^[StructureKind].Capacity;
          end;
    FirstChild := FirstChild^.Next;
  end;
  SecondChild := PPSecondRegionChildView(@MAP.SecondRegionChildHeadOffset)^;
  while SecondChild <> nil do
  begin
    with SecondChild^ do
      if TileOwnerIdMap^[Coord.X, Coord.Y] = Actor then
        if PConstructionCosts(BuildingPricesPtr)^[StructureKind].MaintenanceCost > AllocatedPercent * Price div 100 then
          if AllocatedPercent < BestPercent then
            if PConstructionRules(BuildingAttributesPtr)^[StructureKind].BuildChoiceExclusionCode <> 1 then
            begin
              SelectedCoord := Coord;
              BestPercent := AllocatedPercent;
            end;
    SecondChild := SecondChild^.Next;
  end;
  FindLowestEligibleBuildingPercent := BestPercent < 100;
end;
{$F+}

{ ADDRESS: MAIN 0x00152cc1 }
procedure AssignActorBuildingChoice(BuildingKind, ActorIndex: Byte);
begin
  PActorByteTable(AITaskStateTablePtr)^[ActorIndex] := 1;
  PActorByteTable(AIChosenBuildingTablePtr)^[ActorIndex] := BuildingKind;
  PActorByteTable(AIBuildStateTablePtr)^[ActorIndex] := 2;
end;

{$F-}
{ ADDRESS: MAIN 0x00152d5a }
procedure AdvanceActorTaskState(Actor: Byte);
type
  TLoanRequestFlags = array[1..8] of Byte;
const
  PlanNextStepText = 'WLTNaechstenSchrittueberlegen';
  DemolishBuildingText = 'WLTGebaeudeabreissen';
  WaitText = 'WLTAbwarten';
  SellBuildingText = 'WLTGebaeudeverkaufen';
var
  BuildingOrigin: TMapPoint;
  UnusedFrameLong: LongInt;
  LoanRequestFlags: TLoanRequestFlags absolute MAP.ActorLoanRequestFlags;
  DemolitionTarget: TBuildCoordinate;
  BuildingKind: Byte;
begin
  if ActorStatusPtr^.BankruptcyEventIssuedBytes[Actor] <> 0 then Exit;
  case ShortInt(PActorByteTable(AITaskStateTablePtr)^[Actor]) of
    0: AdvanceActorBuildingState(Actor);
    1: AdvanceActorBuildingState(Actor);
    2:
      begin
        AIBuildStateText := PlanNextStepText;
        BalanceActorLoans(Actor);
        if (LoanRequestFlags[Actor] <> 0) and (GetActorBalance(Actor) < 0) then
        begin
          if Random(100) < 1 then
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 5
          else
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 4;
        end
        else if Random(1000) >= 1 then
          PActorByteTable(AITaskStateTablePtr)^[Actor] := 0
        else
          PActorByteTable(AITaskStateTablePtr)^[Actor] := 5;
      end;
    5:
      begin
        AIBuildStateText := DemolishBuildingText;
        Inc(AIRedevelopmentTicks[Actor]);
        if AIRedevelopmentTicks[Actor] > 1 then
        begin
          AIRedevelopmentTicks[Actor] := 0;
          if FindLowestEligibleBuildingPercent(DemolitionTarget, Actor) then
          begin
            if Random(100) < 20 then
            begin
              NormalizeMapPoint(LongInt(DemolitionTarget), BuildingOrigin);
              BuildingKind := StructureTileKindMap^[BuildingOrigin.X, BuildingOrigin.Y];
              if BuildingKind <> EmptyStructureTileKind then
                if PBuildingEventPriceTable(BuildingPricesPtr)^[BuildingKind].BasePrice <= 10 then
                  ArmTimedEvent(MAP.BuildingAuctionEventIndex, Actor, 0,
                    PBuildingEventPriceTable(BuildingPricesPtr)^[BuildingKind].RevenueRate * 2, 0,
                    BuildingOrigin.Y, BuildingOrigin.X)
                else
                  ArmTimedEvent(MAP.BuildingAuctionEventIndex, Actor, 0,
                    PBuildingEventPriceTable(BuildingPricesPtr)^[BuildingKind].BasePrice div 4, 0,
                    BuildingOrigin.Y, BuildingOrigin.X);
            end
            else
            begin
              ClearTileActorsAndSpawnDemolition(DemolitionTarget.Y, DemolitionTarget.X);
              DemolishTileOrBuilding(Pointer(DemolitionTarget), Actor);
              ClearToolPreviewActorSlots(DemolitionTarget.Y, DemolitionTarget.X);
            end;
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
          end
          else
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 4;
        end;
      end;
    4:
      begin
        AIBuildStateText := WaitText;
        Inc(AIWaitTicks[Actor]);
        if AIWaitTicks[Actor] > 10 then
        begin
          AIWaitTicks[Actor] := 0;
          PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
        end;
      end;
    3: AIBuildStateText := SellBuildingText;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x0015302e }
procedure StepNextActorTask;
var
  UnusedFrameWord: Word;
  UnusedLowByte: Byte absolute UnusedFrameWord;
begin
  AIBuildStateText := 'Gar nix';
  UnusedLowByte := 0;
  Inc(MAP.AIConstruction.TaskIteration);
  if DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] > 0 then
    AdvanceActorTaskState(MAP.AIConstruction.TaskIteration mod DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 2
      {$IFDEF MULTIPLAYER} + DATEN.HumanCompanies - 1{$ENDIF});
end;

var
  BuildFixedState: TActorBuildFixedState absolute MAP.AIWaitTicks;

{ ADDRESS: MAIN 0x00153080 }
procedure WriteBuildState(var StateFile: file);
var
  Actor: Byte;
begin
  {$I-}
  BlockWrite(StateFile, BuildFixedState.WaitTickBytes, SizeOf(BuildFixedState.WaitTickBytes));
  BlockWrite(StateFile, BuildFixedState.RedevelopmentTickBytes, SizeOf(BuildFixedState.RedevelopmentTickBytes));
  BlockWrite(StateFile, BuildFixedState.LevelingPhaseBytes, SizeOf(BuildFixedState.LevelingPhaseBytes));
  BlockWrite(StateFile, BuildFixedState.TargetHeightBytes, SizeOf(BuildFixedState.TargetHeightBytes));
  BlockWrite(StateFile, BuildFixedState.SampledTileOwnerBytes, SizeOf(BuildFixedState.SampledTileOwnerBytes));
  BlockWrite(StateFile, MAP.AIConstruction.CandidatePoints^, SizeOf(TConstructionActorPoints));
  BlockWrite(StateFile, MAP.AIConstruction.SearchSeedPoints^, SizeOf(TConstructionActorPoints));
  BlockWrite(StateFile, MAP.AIConstruction.RouteStartPoints^, SizeOf(TConstructionActorPoints));
  BlockWrite(StateFile, MAP.AIConstruction.RouteStartDirections^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, MAP.AIConstruction.ConstructionActorWordTables[0]^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, MAP.AIConstruction.ConstructionActorWordTables[1]^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, MAP.AIConstruction.ConstructionActorWordTables[2]^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, MAP.AIConstruction.ConstructionActorWordTables[3]^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, MAP.AIConstruction.TaskIteration, 4);
  BlockWrite(StateFile, AIBuildStateTablePtr^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, AITaskStateTablePtr^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, AIChosenCategoryTablePtr^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, AIBuildBeforeCoverageFlags^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, AIInitialRouteFlags^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, AIChosenBuildingTablePtr^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, AIBuildStepStateTablePtr^, SizeOf(TConstructionActorCells));
  for Actor := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    GFX.WriteCoordinateQueue(StateFile, PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
    GFX.WriteCoordinateQueue(StateFile, PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
  end;
  BlockWrite(StateFile, MAP.AIQueues.BuildingChoiceBuckets^, SizeOf(TConstructionChoices));
  BlockWrite(StateFile, AIBuildingRulesTablePtr^, SizeOf(TBuildingRuleRows));
  BlockWrite(StateFile, AIBuildStateText, SizeOf(string));
  {$I+}
end;

{ ADDRESS: MAIN 0x001532ec }
procedure ReadBuildState(var StateFile: file);
var
  Actor: Byte;
begin
  {$I-}
  BlockRead(StateFile, BuildFixedState.WaitTickBytes, SizeOf(BuildFixedState.WaitTickBytes));
  BlockRead(StateFile, BuildFixedState.RedevelopmentTickBytes, SizeOf(BuildFixedState.RedevelopmentTickBytes));
  BlockRead(StateFile, BuildFixedState.LevelingPhaseBytes, SizeOf(BuildFixedState.LevelingPhaseBytes));
  BlockRead(StateFile, BuildFixedState.TargetHeightBytes, SizeOf(BuildFixedState.TargetHeightBytes));
  BlockRead(StateFile, BuildFixedState.SampledTileOwnerBytes, SizeOf(BuildFixedState.SampledTileOwnerBytes));
  BlockRead(StateFile, MAP.AIConstruction.CandidatePoints^, SizeOf(TConstructionActorPoints));
  BlockRead(StateFile, MAP.AIConstruction.SearchSeedPoints^, SizeOf(TConstructionActorPoints));
  BlockRead(StateFile, MAP.AIConstruction.RouteStartPoints^, SizeOf(TConstructionActorPoints));
  BlockRead(StateFile, MAP.AIConstruction.RouteStartDirections^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, MAP.AIConstruction.ConstructionActorWordTables[0]^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, MAP.AIConstruction.ConstructionActorWordTables[1]^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, MAP.AIConstruction.ConstructionActorWordTables[2]^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, MAP.AIConstruction.ConstructionActorWordTables[3]^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, MAP.AIConstruction.TaskIteration, 4);
  BlockRead(StateFile, AIBuildStateTablePtr^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, AITaskStateTablePtr^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, AIChosenCategoryTablePtr^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, AIBuildBeforeCoverageFlags^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, AIInitialRouteFlags^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, AIChosenBuildingTablePtr^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, AIBuildStepStateTablePtr^, SizeOf(TConstructionActorCells));
  for Actor := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    GFX.ReadCoordinateQueue(StateFile, PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
    GFX.ReadCoordinateQueue(StateFile, PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
  end;
  BlockRead(StateFile, MAP.AIQueues.BuildingChoiceBuckets^, SizeOf(TConstructionChoices));
  BlockRead(StateFile, AIBuildingRulesTablePtr^, SizeOf(TBuildingRuleRows));
  BlockRead(StateFile, AIBuildStateText, SizeOf(string));
  {$I+}
end;

{ ADDRESS: MAIN 0x00153558 }
procedure ResetActorBuildStates;
type
  PConstructionActorWords = ^TConstructionActorWords;
  PPConstructionActorWords = ^PConstructionActorWords;
  PConstructionActorBytes = ^TConstructionActorBytes;
  PConstructionActorCells = ^TConstructionActorCells;
var
  Actor: Byte;
  StepByteIndex, CategoryIndex: ShortInt;
begin
  for Actor := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    BuildFixedState.WaitTicks[Actor] := 0;
    BuildFixedState.RedevelopmentTicks[Actor] := 0;
    BuildFixedState.LevelingPhases[Actor] := 0;
    BuildFixedState.TargetHeights[Actor] := 0;
    BuildFixedState.SampledTileOwners[Actor] := 0;
    PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor].X := Random(200) + 25;
    PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor].Y := Random(200) + 25;
    PPConstructionActorPoints(@MAP.AIConstruction.SearchSeedPoints)^^[Actor] :=
      PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
    PPConstructionActorWords(@MAP.AIConstruction.ConstructionActorWordTables[0])^^[Actor] := Random(7);
    PPConstructionActorWords(@MAP.AIConstruction.ConstructionActorWordTables[1])^^[Actor] := 1;
    PPConstructionActorWords(@MAP.AIConstruction.ConstructionActorWordTables[2])^^[Actor] := Random(2) + 7;
    PPConstructionActorWords(@MAP.AIConstruction.ConstructionActorWordTables[3])^^[Actor] :=
      PPConstructionActorWords(@MAP.AIConstruction.ConstructionActorWordTables[0])^^[Actor];
    PConstructionActorBytes(AIBuildStateTablePtr)^[Actor] := 9;
    PConstructionActorBytes(AITaskStateTablePtr)^[Actor] := 2;
    PConstructionActorBytes(AIChosenCategoryTablePtr)^[Actor] := 0;
    PConstructionActorBytes(AIChosenBuildingTablePtr)^[Actor] := 255;
    for CategoryIndex := 0 to 12 do
      MAP.EconomyModelState.CategoryCapacities^[Actor, CategoryIndex] := 0;
    PConstructionActorBytes(AIBuildBeforeCoverageFlags)^[Actor] := 0;
    PConstructionActorBytes(AIInitialRouteFlags)^[Actor] := 0;
    GFX.ClearCoordinateQueue(@PPPlayerCoordinateQueuePointers(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
    GFX.ClearCoordinateQueue(@PPPlayerCoordinateQueuePointers(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
    PPConstructionActorPoints(@MAP.AIConstruction.RouteStartPoints)^^[Actor] :=
      PPConstructionActorPoints(@MAP.AIConstruction.CandidatePoints)^^[Actor];
    PConstructionActorBytes(MAP.AIConstruction.RouteStartDirections)^[Actor] := 0;
    for StepByteIndex := 4 to 11 do
      PConstructionActorCells(AIBuildStepStateTablePtr)^[Actor, StepByteIndex] := 0;
  end;
  MAP.AIConstruction.TaskIteration := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x001537da }
procedure LoadActorBuildingRules;
type
  PBuildingRuleRows = ^TBuildingRuleRows;
var
  CategoryIndex, RuleEntryIndex: ShortInt;
  RulesFile: TextFile;
  RuleValue: Integer;
begin
  {$I-}
  AssignFile(RulesFile, MAP.GameDataDirectory + 'Compbau.dat');
  Reset(RulesFile);
  for CategoryIndex := 0 to 12 do
    for RuleEntryIndex := 0 to 6 do
    begin
      Read(RulesFile, RuleValue);
      if RuleValue < 0 then
        PBuildingRuleRows(AIBuildingRulesTablePtr)^[CategoryIndex, RuleEntryIndex] := 255
      else
        PBuildingRuleRows(AIBuildingRulesTablePtr)^[CategoryIndex, RuleEntryIndex] := Byte(RuleValue);
    end;
  CloseFile(RulesFile);
  {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x0015388b }
procedure InitializeBuildState;
type
  TConstructionRules = GFX.TAllocatedPlacementRuleTable;
  PConstructionRules = ^TConstructionRules;
var
  Actor, ChoiceCount, BuildingKind: Byte;
  RuleIndex: ShortInt;
begin
  GetMem(MAP.AIConstruction.ConstructionActorWordTables[0], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.ConstructionActorWordTables[1], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.ConstructionActorWordTables[2], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.ConstructionActorWordTables[3], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.SearchSeedPoints, SizeOf(TConstructionActorPoints));
  GetMem(MAP.AIConstruction.CandidatePoints, SizeOf(TConstructionActorPoints));
  GetMem(MAP.AIConstruction.RouteStartPoints, SizeOf(TConstructionActorPoints));
  GetMem(MAP.AIConstruction.RouteStartDirections, SizeOf(TConstructionActorBytes));
  GetMem(AIBuildStateTablePtr, SizeOf(TConstructionActorBytes));
  GetMem(AITaskStateTablePtr, SizeOf(TConstructionActorBytes));
  GetMem(AIChosenCategoryTablePtr, SizeOf(TConstructionActorBytes));
  GetMem(AIBuildBeforeCoverageFlags, SizeOf(TConstructionActorBytes));
  GetMem(AIInitialRouteFlags, SizeOf(TConstructionActorBytes));
  GetMem(AIChosenBuildingTablePtr, SizeOf(TConstructionActorBytes));
  GetMem(MAP.EconomyModelState.CategoryCapacities, SizeOf(TConstructionCategoryCapacities));
  GetMem(AIBuildStepStateTablePtr, SizeOf(TConstructionActorCells));
  GetMem(MAP.AIQueues.FootprintRouteQueues, SizeOf(TPlayerCoordinateQueues));
  GetMem(MAP.AIQueues.RouteCandidateQueues, SizeOf(TPlayerCoordinateQueues));
  GetMem(MAP.AIQueues.BuildingChoiceBuckets, SizeOf(TConstructionChoices));
  GetMem(AIBuildingRulesTablePtr, SizeOf(TBuildingRuleRows));
  for Actor := 2 to 8 do
  begin
    GFX.InitializeCoordinateQueue(PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
    GFX.InitializeCoordinateQueue(PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
  end;
  LoadActorBuildingRules;
  for RuleIndex := 0 to 10 do
  begin
    ChoiceCount := 0;
    for BuildingKind := 0 to 126 do
      if MatchesBuildingChoiceRule(BuildingKind, RuleIndex) and
        (PConstructionRules(BuildingAttributesPtr)^[BuildingKind].BuildChoiceExclusionCode = 0) then
      begin
        Inc(ChoiceCount);
        PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex, ChoiceCount] := BuildingKind;
      end;
    PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex, 0] := ChoiceCount;
  end;
  ResetActorBuildStates;
end;

{ ADDRESS: MAIN 0x00153a6c }
procedure ReleaseBuildState;
var
  Actor: Byte;
begin
  for Actor := 2 to 8 do
  begin
    GFX.ReleaseCoordinateQueue(PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
    GFX.ReleaseCoordinateQueue(PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
  end;
  FreeMem(MAP.AIConstruction.ConstructionActorWordTables[0], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.ConstructionActorWordTables[1], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.ConstructionActorWordTables[2], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.ConstructionActorWordTables[3], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.SearchSeedPoints, SizeOf(TConstructionActorPoints));
  FreeMem(MAP.AIConstruction.CandidatePoints, SizeOf(TConstructionActorPoints));
  FreeMem(MAP.AIConstruction.RouteStartPoints, SizeOf(TConstructionActorPoints));
  FreeMem(MAP.AIConstruction.RouteStartDirections, SizeOf(TConstructionActorBytes));
  FreeMem(AIBuildStateTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AITaskStateTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AIChosenCategoryTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(MAP.EconomyModelState.CategoryCapacities, SizeOf(TConstructionCategoryCapacities));
  FreeMem(AIBuildBeforeCoverageFlags, SizeOf(TConstructionActorBytes));
  FreeMem(AIInitialRouteFlags, SizeOf(TConstructionActorBytes));
  FreeMem(AIChosenBuildingTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AIBuildStepStateTablePtr, SizeOf(TConstructionActorCells));
  FreeMem(MAP.AIQueues.FootprintRouteQueues, SizeOf(TPlayerCoordinateQueues));
  FreeMem(MAP.AIQueues.RouteCandidateQueues, SizeOf(TPlayerCoordinateQueues));
  FreeMem(MAP.AIQueues.BuildingChoiceBuckets, SizeOf(TConstructionChoices));
end;
end.
