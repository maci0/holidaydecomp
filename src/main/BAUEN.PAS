unit BAUEN;
{ Pascal reconstruction of German code segment 21 (15314 bytes).
  Role: WLB*/WLT* road- and building-placement logic, Compbau.dat.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses GFX;

procedure InitializeActorBuildSeeds;
{$IFDEF EXPANDED}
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

uses DATEN, TIMEEVNT, SCHLUSS, WORLDOBJ, ANIM, MAP, UIBASE;

const
  RouteTileClear = 0;
  RouteTileWater = 1;
  RouteTileRiver = 2;
  RouteTileBlockedStructure = 3;
  RouteTileRoadOrBridge = 4;
  RouteTileBadSlope = 5;
  RouteTileOutOfBounds = 6;

  UnusedBuildingRuleValue = 255;
  NoChosenBuilding = 255;

  BuildStateChooseCategory = 0;
  BuildStateChooseBuilding = 1;
  BuildStateFindBuildSeed = 2;
  BuildStateFindBuildSite = 3;
  BuildStateBuild = 4;
  BuildStateLevelBuildSite = 5;
  BuildStateEqualizeBuildHeight = 6;
  BuildStateBuildRoad = 7;
  BuildStateChangeIsland = 8;
  BuildStateFindStartingIsland = 9;
  BuildStateFindRoadStart = 10;
  BuildStateIdle = 11;

  TaskStateBuild = 0;
  TaskStateBuildAssigned = 1;
  TaskStatePlanNextStep = 2;
  TaskStateSellBuilding = 3;
  TaskStateWait = 4;
  TaskStateDemolishBuilding = 5;

type
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  TBuildingRuleRows = array[0..12, 0..6] of Byte;


{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x00160002 }
{ ADDRESS: ERWEITERT 0x00160002 }
procedure SetScenario10BuildingChoiceCount;
begin
  MAP.AIQueues.BuildingChoiceBuckets^[10, 0] := 7;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00160011 }
{ ADDRESS: ERWEITERT 0x00160011 }
{ ADDRESS: MAIN 0x00150002 }
procedure InitializeActorBuildSeeds;
var
  Actor: Byte;
  TileY, TileX: Integer;
{$IFDEF WIN32}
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
    MAP.AIInitialRouteFlags^[Actor] := 0;
    MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseCategory;
    MAP.AIBuildBeforeCoverageFlags^[Actor] := 0;
{$IFDEF WIN32}
    FindFirstOwnedTile(Actor, MAP.AIConstruction.CandidatePoints^[Actor]);
{$ELSE}
    for TileX := 1 to MAP.LastMapTileIndex do
      for TileY := 1 to MAP.LastMapTileIndex do
        if TileOwnerIdMap^[TileX, TileY] = Actor then
        begin
          MAP.AIConstruction.CandidatePoints^[Actor] := TileCoord;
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
        AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
          TileY, TileX, Random(4));
    end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00160230 }
{ ADDRESS: ERWEITERT 0x0016022f }
{ ADDRESS: MAIN 0x00150221 }
function ComputeActorAuctionBidLimit(ActorIndex: Byte; Amount: LongInt): LongInt;
var
  BidLimit: LongInt;
  { ADDRESS: ENGLISH 0x00160176 }
  { ADDRESS: ERWEITERT 0x00160176 }
  { ADDRESS: MAIN 0x00150167 }
  function ComputeRandomizedBidBudget: LongInt;
  var
    AvailableFunds: LongInt;
  begin
    AvailableFunds := GetActorBalance(ActorIndex) - WORLDOBJ.GetActorLoanBalance(ActorIndex) + MAP.FinanceTerms.LoanLimit;
    if Amount > AvailableFunds then
      ComputeRandomizedBidBudget := 0
    else
{$IFDEF ERWEITERT}
      ComputeRandomizedBidBudget := Amount + Random(20) * ((MinInt32(AvailableFunds, Amount * 3) - Amount) div 19);
{$ELSE}
      ComputeRandomizedBidBudget := Amount + Random(1000) * (MinInt32(AvailableFunds, Amount * 3) - Amount) div 999;
{$ENDIF}
  end;
begin
  if (ActorIndex >= 2) and (ActorIndex <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
  begin
    if ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] <> 0 then
      BidLimit := 0
    else if MAP.AuctionDecisions.Selector = MAP.NewsBuildingAuction then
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
    else if MAP.AuctionDecisions.Selector <> MAP.NewsActorLiquidationAuction then
    begin
      if MAP.AIInitialRouteFlags^[ActorIndex] <> 0 then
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
    if (MAP.AuctionDecisions.Selector = MAP.NewsBuildingAuction) and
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

{ ADDRESS: ENGLISH 0x00160382 }
{ ADDRESS: ERWEITERT 0x00160381 }
{ ADDRESS: MAIN 0x00150373 }
procedure InitializeAuctionBidLimits(Amount: LongInt);
var
  ActorIndex: Integer;
begin
  for ActorIndex := 1 to 8 do
    MAP.AuctionDecisions.BidLimits[ActorIndex] := ComputeActorAuctionBidLimit(Byte(ActorIndex), Amount);
end;

{$F-}
{ ADDRESS: ENGLISH 0x001603b5 }
{ ADDRESS: ERWEITERT 0x001603b4 }
{ ADDRESS: MAIN 0x001503a6 }
function MatchesBuildingChoiceRule(BuildingKind: Byte; RuleIndex: ShortInt): Boolean;
begin
  MatchesBuildingChoiceRule :=
    ((MAP.AIBuildingRulesTablePtr^[RuleIndex].RequiredBaseScore = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].RequiredBaseScore =
        Word(MAP.BuildingAttributesPtr^[BuildingKind].BaseScore.Value))) and
    ((MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedClass1 = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedClass1 =
        MAP.BuildingAttributesPtr^[BuildingKind].ClassID) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedClass2 = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedClass2 =
        MAP.BuildingAttributesPtr^[BuildingKind].ClassID)) and
    ((MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding1 = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding1 = BuildingKind) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding2 = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding2 = BuildingKind) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding3 = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding3 = BuildingKind) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding4 = UnusedBuildingRuleValue) or
      (MAP.AIBuildingRulesTablePtr^[RuleIndex].AllowedBuilding4 = BuildingKind));
end;
{$F+}

{ ADDRESS: ENGLISH 0x00160532 }
{ ADDRESS: ERWEITERT 0x00160531 }
{ ADDRESS: MAIN 0x00150523 }
procedure AddBuildingToMatchingChoices(BuildingKind: Byte);
type
  TBuildingChoiceBucket = packed record
    Count: Byte;
    Items: array[1..40] of Byte;
  end;
  TBuildingChoiceBuckets = array[0..10] of TBuildingChoiceBucket;
  PBuildingChoiceBuckets = ^TBuildingChoiceBuckets;
var
  RuleIndex: ShortInt;
begin
  for RuleIndex := 0 to 10 do
    if MatchesBuildingChoiceRule(BuildingKind, RuleIndex) then
    begin
      Inc(PBuildingChoiceBuckets(MAP.AIQueues.BuildingChoiceBuckets)^[RuleIndex].Count);
      PBuildingChoiceBuckets(MAP.AIQueues.BuildingChoiceBuckets)^[RuleIndex].Items[
        PBuildingChoiceBuckets(MAP.AIQueues.BuildingChoiceBuckets)^[RuleIndex].Count] := BuildingKind;
    end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00160591 }
{ ADDRESS: ERWEITERT 0x00160590 }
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

{ ADDRESS: ENGLISH 0x0016065a }
{ ADDRESS: ERWEITERT 0x00160659 }
{ ADDRESS: MAIN 0x0015064b }
function ClassifyBuildRouteTile(TileY, TileX: Word): Byte;
var
  TileClass: Byte;
{$IFNDEF WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
{$IFDEF WIN32}
  if not IsValidMapPoint(TileX, TileY) then
{$ELSE}
  if not IsValidPackedMapPoint(PackedTile) then
{$ENDIF}
    TileClass := RouteTileOutOfBounds
  else if not (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) then
    TileClass := RouteTileBlockedStructure
  else if TerrainBaseKindMap^[TileX, TileY] = WaterTerrainKind then
    TileClass := RouteTileWater
  else if (TerrainBaseKindMap^[TileX, TileY] >= FirstRoadTerrainKind) and
    (TerrainBaseKindMap^[TileX, TileY] <= LastRiverBridgeTerrainKind) then
    TileClass := RouteTileRoadOrBridge
  else if (TerrainBaseKindMap^[TileX, TileY] > LastRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[TileX, TileY] <= LastRiverTerrainKind) and
    not (TerrainBaseKindMap^[TileX, TileY] in DATEN.RestrictedLineTerrainKinds) then
    TileClass := RouteTileRiver
  else if not (TerrainSlopeKindMap^[TileX, TileY] in DATEN.BuildRouteSlopeKinds) then
    TileClass := RouteTileBadSlope
  else
    TileClass := RouteTileClear;
  ClassifyBuildRouteTile := TileClass;
end;

{ ADDRESS: ENGLISH 0x00160799 }
{ ADDRESS: ERWEITERT 0x00160798 }
{ ADDRESS: MAIN 0x0015078a }
function SelectActorBuildingChoice(Actor: Byte): Boolean;
var
  CategoryIndex: ShortInt;
  ChoiceSelected, CandidateFound: Boolean;
  Attempts: Integer;
begin
  CategoryIndex := MAP.AIChosenCategoryTablePtr^[Actor];
  ChoiceSelected := False;
  { kept: each while loop below runs once, since its body sets CandidateFound; plain statements change the generated code. }
  case CategoryIndex of
    0:
      begin
        CandidateFound := False;
        Attempts := 1;
        while not CandidateFound and (Attempts <= 100) do
        begin
          MAP.AIChosenBuildingTablePtr^[Actor] :=
            MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex,
              Random(MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex, 0]) + 1];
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
          MAP.AIChosenBuildingTablePtr^[Actor] :=
            MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex,
              Random(MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex, 0]) + 1];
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
          MAP.AIChosenBuildingTablePtr^[Actor] :=
            MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex,
              Random(MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex, 0]) + 1];
          CandidateFound := True;
          ChoiceSelected := True;
          Inc(Attempts);
        end;
      end;
    1, 2, 3:
      begin
        MAP.AIChosenBuildingTablePtr^[Actor] :=
          MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex,
            Random(MAP.AIQueues.BuildingChoiceBuckets^[CategoryIndex, 0]) + 1];
        ChoiceSelected := True;
      end;
  end;
  SelectActorBuildingChoice := ChoiceSelected;
end;

{ ADDRESS: ENGLISH 0x00160996 }
{ ADDRESS: ERWEITERT 0x00160995 }
{ ADDRESS: MAIN 0x00150987 }
function ChooseActorBuildCategory(Actor: Byte): Boolean;
var
  CandidateCoord: TBuildCoordinate;
  RegionId: Word;
  Region: SCHLUSS.PRegionState;
  { ADDRESS: ENGLISH 0x00160936 }
  { ADDRESS: ERWEITERT 0x00160935 }
  { ADDRESS: MAIN 0x00150927 }
  function TrySelectActorBuildCategory(RegionValue, Threshold: LongInt; CategoryIndex: ShortInt): Boolean;
  begin
    TrySelectActorBuildCategory := False;
    if MAP.EconomyModelState.CategoryCapacities^[Actor, CategoryIndex] + RegionValue <= Threshold then
    begin
      MAP.AIChosenCategoryTablePtr^[Actor] := Byte(CategoryIndex);
      TrySelectActorBuildCategory := True;
    end;
  end;
begin
  CandidateCoord := MAP.AIConstruction.CandidatePoints^[Actor];
  RegionId := GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
  if RegionId = 0 then
    ChooseActorBuildCategory := False
  else if MAP.AIBuildBeforeCoverageFlags^[Actor] <> 0 then
  begin
    MAP.AIChosenCategoryTablePtr^[Actor] := 0;
    ChooseActorBuildCategory := True;
  end
  else
  begin
    ChooseActorBuildCategory := True;
    Region := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(RegionId));
    with Region^ do
    begin
      if TrySelectActorBuildCategory(CapacityBoard.CategoryValues[6], CapacityBoard.Total, 0) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryValues[7] + Random(50), CapacityBoard.Total * 3 div 5, 1) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryValues[8] + Random(50), CapacityBoard.Total * 3 div 5, 2) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryValues[9] + Random(50), CapacityBoard.Total * 3 div 5, 3) then Exit;
      if TrySelectActorBuildCategory(TileCountBalancePercent + Random(20), 51, 4) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryValues[5] + Random(40), CapacityBoard.Total * 3 div 5, 4) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryValues[4] + Random(40), CapacityBoard.Total * 3 div 5, 5) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryRows[1].Total + Random(40), CapacityBoard.Total * 3 div 5, 6) then Exit;
      if TrySelectActorBuildCategory(
        CapacityBoard.CategoryValues[3] + Random(40), CapacityBoard.Total * 3 div 5, 7) then Exit;
      if not TrySelectActorBuildCategory(
        CapacityBoard.CategoryRows[2].Total + Random(40), CapacityBoard.Total * 3 div 5, 9) then
        if not TrySelectActorBuildCategory(
          CapacityBoard.CategoryRows[0].Total + Random(40), CapacityBoard.Total * 3 div 5, 8) then
          MAP.AIChosenCategoryTablePtr^[Actor] := 10;
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00160cc5 }
{ ADDRESS: ERWEITERT 0x00160cc4 }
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

{ ADDRESS: ENGLISH 0x00160e3f }
{ ADDRESS: ERWEITERT 0x00160e3e }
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
      if MAP.AIBuildBeforeCoverageFlags^[Actor] <> 0 then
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

{$F-}
{ ADDRESS: ENGLISH 0x00161318 }
{ ADDRESS: ERWEITERT 0x00161317 }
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
  { ADDRESS: ENGLISH 0x00161278 }
  { ADDRESS: ERWEITERT 0x00161277 }
  { ADDRESS: MAIN 0x00151269 }
  function IsValidActorBuildSite(SiteX, SiteY: Integer): Boolean;
    { ADDRESS: ENGLISH 0x00160f76 }
    { ADDRESS: ERWEITERT 0x00160f75 }
    { ADDRESS: MAIN 0x00150f67 }
    function IsBuildFootprintTerrainClear: Boolean;
    var
      ScanX, ScanY: Integer;
    begin
      IsBuildFootprintTerrainClear := True;
      for ScanX := SiteX to MAP.TileRenderDefinitionsPtr^[BuildingKind].Width + SiteX - 1 do
        for ScanY := SiteY to MAP.TileRenderDefinitionsPtr^[BuildingKind].Height + SiteY - 1 do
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

    { ADDRESS: ENGLISH 0x00161206 }
    { ADDRESS: ERWEITERT 0x00161205 }
    { ADDRESS: MAIN 0x001511f7 }
    function MeetsActorBuildSiteRules: Boolean;

      { ADDRESS: ENGLISH 0x001610a7 }
      { ADDRESS: ERWEITERT 0x001610a6 }
      { ADDRESS: MAIN 0x00151098 }
      function HasNearbyOwnedClass01Tile: Boolean;
      var
        ScanX, ScanY: Integer;
        MatchingTileFound: Boolean;
      begin
        HasNearbyOwnedClass01Tile := False;
        MatchingTileFound := False;
        ScanX := SiteX - 1 - 1;
        while (MAP.TileRenderDefinitionsPtr^[BuildingKind].Width + SiteX - 1 + 2 >= ScanX) and
          not MatchingTileFound do
        begin
          ScanY := SiteY - 1 - 1;
          while (MAP.TileRenderDefinitionsPtr^[BuildingKind].Height + SiteY - 1 + 2 >= ScanY) and
            not MatchingTileFound do
          begin
            if IsValidMapPoint(ScanX, ScanY) and not (StructureTileKindMap^[ScanX, ScanY] in TerrainLikeStructureKinds) and
              (TileOwnerIdMap^[ScanX, ScanY] = Actor) and
              ((SmallInt(MAP.BuildingAttributesPtr^[StructureTileKindMap^[ScanX, ScanY]].ClassID) = 0) or
                (SmallInt(MAP.BuildingAttributesPtr^[StructureTileKindMap^[ScanX, ScanY]].ClassID) = 1)) then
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
      case MAP.AIChosenCategoryTablePtr^[Actor] of
        10:
          if GetCoarseMapValue(SiteX, SiteY) < 180 then
            MeetsActorBuildSiteRules := False;
      end;
      case SmallInt(MAP.BuildingAttributesPtr^[BuildingKind].ClassID) of
        { kept: this label order is the native compare order; sorting the labels changes the generated code. }
        MAP.UtilityBuildingClassId, MAP.AirportBuildingClassId:
          if HasNearbyOwnedClass01Tile then
            MeetsActorBuildSiteRules := False;
      end;
    end;
  begin
    IsValidActorBuildSite := False;
    if LongInt(SmallInt(GetRegionIdAtCell(SiteX, SiteY))) = LongInt(SeedRegionId) then
      if IsBuildFootprintTerrainClear then
        if MAP.AIBuildBeforeCoverageFlags^[Actor] <> 0 then
          IsValidActorBuildSite := True
        else if HasActorRoadCoverage(Actor, SiteX, SiteY,
          Byte(MAP.TileRenderDefinitionsPtr^[BuildingKind].Width),
          Byte(MAP.TileRenderDefinitionsPtr^[BuildingKind].Height)) then
          if MeetsActorBuildSiteRules then
            IsValidActorBuildSite := True;
  end;
begin
  BuildingKind := MAP.AIChosenBuildingTablePtr^[Actor];
  Attempts := 0;
  SiteFound := False;
  SeedX := SearchCoord.X;
  SeedY := SearchCoord.Y;
  SeedRegionId := GetRegionIdAtCell(SeedX, SeedY);
  if SeedRegionId <> 0 then
    while not SiteFound and (Attempts <= 50) do
    begin
      CandidateX := Random(SearchSpan) +
        (SeedX - SearchRadius - MAP.TileRenderDefinitionsPtr^[BuildingKind].Width + 1);
      CandidateY := Random(SearchSpan) +
        (SeedY - SearchRadius - MAP.TileRenderDefinitionsPtr^[BuildingKind].Height + 1);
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

{ ADDRESS: ENGLISH 0x00161405 }
{ ADDRESS: ERWEITERT 0x00161404 }
{ ADDRESS: MAIN 0x001513f6 }
function PrepareActorBuildSearchSeed(ActorIndex: Byte): Boolean;
var
  SearchSeed: TBuildCoordinate;
  SeedFound: Boolean;
begin
  SearchSeed := MAP.AIConstruction.CandidatePoints^[ActorIndex];
  SeedFound := FindActorBuildSeedInRegion(ActorIndex, SearchSeed);
  if SeedFound then
    MAP.AIConstruction.SearchSeedPoints^[ActorIndex] := SearchSeed;
  PrepareActorBuildSearchSeed := SeedFound;
end;

{ ADDRESS: ENGLISH 0x00161463 }
{ ADDRESS: ERWEITERT 0x00161462 }
{ ADDRESS: MAIN 0x00151454 }
function FindActorBuildingPlacement(ActorIndex: Byte): Boolean;
var
  BuildSite: TBuildCoordinate;
  SiteFound: Boolean;
begin
  BuildSite := MAP.AIConstruction.SearchSeedPoints^[ActorIndex];
  SiteFound := FindActorBuildSiteNearSeed(ActorIndex, BuildSite);
  if SiteFound then
    MAP.AIConstruction.CandidatePoints^[ActorIndex] := BuildSite;
  FindActorBuildingPlacement := SiteFound;
end;

{ ADDRESS: ENGLISH 0x001614c1 }
{ ADDRESS: ERWEITERT 0x001614c0 }
{ ADDRESS: MAIN 0x001514b2 }
procedure QueueBuildRouteStartsAroundFootprint(BuildingKind: Byte; FootprintOrigin: TBuildCoordinate; Actor: Byte);
var
  FootprintMaxY, FootprintMaxX, TileY, TileX: Integer;
begin
  GFX.ClearCoordinateQueue(MAP.AIQueues.FootprintRouteQueues^[Actor]);
  FootprintMaxX := MAP.TileRenderDefinitionsPtr^[BuildingKind].Width + FootprintOrigin.X - 1;
  FootprintMaxY := MAP.TileRenderDefinitionsPtr^[BuildingKind].Height + FootprintOrigin.Y - 1;
  for TileX := FootprintOrigin.X - 2 to FootprintMaxX + 2 do
    for TileY := FootprintOrigin.Y - 2 to FootprintMaxY + 2 do
      if (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) and
        (TerrainSlopeKindMap^[TileX, TileY] in DATEN.BuildRouteSlopeKinds) and (GFX.GetMinCellHeight(TileX, TileY) > 0) then
      begin
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.FootprintRouteQueues^[Actor],
          TileY, TileX, 0);
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.FootprintRouteQueues^[Actor],
          TileY, TileX, 1);
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.FootprintRouteQueues^[Actor],
          TileY, TileX, 2);
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.FootprintRouteQueues^[Actor],
          TileY, TileX, 3);
      end;
end;

{ ADDRESS: ENGLISH 0x0016164a }
{ ADDRESS: ERWEITERT 0x00161649 }
{ ADDRESS: MAIN 0x0015163b }
function TryActorConstruction(Actor: Byte): Word;
var
  ConstructionCost: LongInt;
  PlacementResult: Word;
begin
  PlacementResult :=
    GFX.ValidateTilePlacement(MAP.AIConstruction.CandidatePoints^[Actor].X,
      MAP.AIConstruction.CandidatePoints^[Actor].Y,
      MAP.AIChosenBuildingTablePtr^[Actor], Actor, ConstructionCost);
  if PlacementResult = MAP.StatusPlayerCannotAfford then
    PlacementResult := MAP.StatusSuccess;
  if PlacementResult = MAP.StatusSuccess then
  begin
    WORLDOBJ.PlaceConstruction(LongInt(MAP.AIConstruction.CandidatePoints^[Actor]),
      MAP.AIChosenBuildingTablePtr^[Actor], Actor,
      MAP.AIChosenCategoryTablePtr^[Actor], ConstructionCost);
    if (MAP.AIInitialRouteFlags^[Actor] <> 0) and (MAP.AIChosenCategoryTablePtr^[Actor] = 0) then
      QueueBuildRouteStartsAroundFootprint(MAP.AIChosenBuildingTablePtr^[Actor],
        MAP.AIConstruction.CandidatePoints^[Actor], Actor);
  end;
  TryActorConstruction := PlacementResult;
end;

{ ADDRESS: ENGLISH 0x0016174a }
{ ADDRESS: ERWEITERT 0x00161749 }
{ ADDRESS: MAIN 0x0015173b }
function StepActorFootprintLeveling(Actor: Byte): Boolean;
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
begin
  if MAP.AILevelingPhases[Actor] = SelectLevelHeight then
  begin
    FootprintOrigin := MAP.AIConstruction.CandidatePoints^[Actor];
    BuildingKind := MAP.AIChosenBuildingTablePtr^[Actor];
    LowestHeight := Byte(DATEN.LevelingMinHeightSeed);
    HighestHeight := 0;
    for TileX := FootprintOrigin.X - 1 to
      MAP.TileRenderDefinitionsPtr^[BuildingKind].Width + FootprintOrigin.X - 1 do
      for TileY := FootprintOrigin.Y - 1 to
        MAP.TileRenderDefinitionsPtr^[BuildingKind].Height + FootprintOrigin.Y - 1 do
      begin
        LowestHeight := GFX.MinInt32(LowestHeight, TerrainHeightMap^[TileX, TileY]);
        HighestHeight := GFX.MaxInt32(HighestHeight, TerrainHeightMap^[TileX, TileY]);
      end;
    TargetHeight := (HighestHeight + LowestHeight) div 2;
    if (TargetHeight > 0) and (TargetHeight < 10) and
      (((MAP.BuildingAttributesPtr^[BuildingKind].TerrainPlacementRule = 0) and (TargetHeight <= 2)) or
        ((MAP.BuildingAttributesPtr^[BuildingKind].TerrainPlacementRule = 1) and (TargetHeight >= 3)) or
        (MAP.BuildingAttributesPtr^[BuildingKind].TerrainPlacementRule = 2)) then
    begin
      MAP.AITargetHeights[Actor] := TargetHeight;
      MAP.AILevelingPhases[Actor] := LevelFootprint;
      StepActorFootprintLeveling := False;
    end
    else
    begin
      { kept: the phase is already SelectLevelHeight here; dropping the store changes the generated code. }
      MAP.AILevelingPhases[Actor] := SelectLevelHeight;
      StepActorFootprintLeveling := True;
    end;
  end
  else if MAP.AILevelingPhases[Actor] = LevelFootprint then
  begin
    Cost := 0;
    FootprintOrigin := MAP.AIConstruction.CandidatePoints^[Actor];
    BuildingKind := MAP.AIChosenBuildingTablePtr^[Actor];
    TileHandled := False;
    LevelingResult := MAP.StatusSuccess;
    ColumnAttempt := 1;
    ColumnCount := MAP.TileRenderDefinitionsPtr^[BuildingKind].Width + 1;
    TileX := Random(ColumnCount);
    while (ColumnAttempt <= ColumnCount) and not TileHandled do
    begin
      RowAttempt := 1;
      RowCount := MAP.TileRenderDefinitionsPtr^[BuildingKind].Height + 1;
      TileY := Random(RowCount);
      while (RowAttempt <= RowCount) and not TileHandled do
      begin
        if (TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <> 0) and
          (TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <> Actor) then
        begin
          MAP.AISampledTileOwners[Actor] :=
            TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1];
          TileHandled := True;
          LevelingResult := 1;
        end
        else if TerrainHeightMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <>
          GFX.MinInt32(10, MAP.AITargetHeights[Actor]) then
        begin
          LevelingResult := MAP.StepVertexTowardHeightWithCost(TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1,
            GFX.MinInt32(10, MAP.AITargetHeights[Actor]), Actor, Cost);
          TileHandled := True;
        end;
        Inc(RowAttempt);
        TileY := (TileY + 17) mod RowCount;
      end;
      Inc(ColumnAttempt);
      TileX := (TileX + 17) mod ColumnCount;
    end;
    if not TileHandled or (LevelingResult <> MAP.StatusSuccess) then
    begin
      StepActorFootprintLeveling := True;
      MAP.AILevelingPhases[Actor] := SelectLevelHeight;
    end
    else
      StepActorFootprintLeveling := False;
  end;
end;

{ ADDRESS: ENGLISH 0x00161b19 }
{ ADDRESS: ERWEITERT 0x00161b18 }
{ ADDRESS: MAIN 0x00151b0a }
function ExtendActorBuildRoute(Actor: Byte): Boolean;
var
  RouteExtended: Boolean;
  StartCoord, EndCoord, PlacedEndCoord: TBuildCoordinate;
  RouteDirection: Byte;
begin
  StartCoord := MAP.AIConstruction.RouteStartPoints^[Actor];
  RouteDirection := MAP.AIConstruction.RouteStartDirections^[Actor];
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
      MAP.AIConstruction.CandidatePoints^[Actor] := EndCoord;
      if MAP.AIInitialRouteFlags^[Actor] <> 0 then
      begin
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
          StartCoord.Y, StartCoord.X, (Integer(RouteDirection) + 2) mod 4);
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
          EndCoord.Y, EndCoord.X, RouteDirection);
        if GFX.GetMaxCellHeight(EndCoord.X, EndCoord.Y) = GFX.GetMinCellHeight(EndCoord.X, EndCoord.Y) then
        begin
          GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 3) mod 4);
        end;
        if GFX.GetMaxCellHeight(StartCoord.X, StartCoord.Y) = GFX.GetMinCellHeight(StartCoord.X, StartCoord.Y) then
        begin
          GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
            StartCoord.Y, StartCoord.X, (Integer(RouteDirection) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
            StartCoord.Y, StartCoord.X, (Integer(RouteDirection) + 3) mod 4);
        end;
      end
      else
      begin
        GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
          EndCoord.Y, EndCoord.X, RouteDirection);
        if ((GFX.AbsDifference32(EndCoord.X, StartCoord.X) >= 2) or
            (GFX.AbsDifference32(EndCoord.Y, StartCoord.Y) >= 2)) and
          (GFX.GetMaxCellHeight(EndCoord.X, EndCoord.Y) = GFX.GetMinCellHeight(EndCoord.X, EndCoord.Y)) then
        begin
          GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor],
            EndCoord.Y, EndCoord.X, (Integer(RouteDirection) + 3) mod 4);
        end;
      end;
    end;
  end;
  ExtendActorBuildRoute := RouteExtended;
end;

{ ADDRESS: ENGLISH 0x00161dfc }
{ ADDRESS: ERWEITERT 0x00161dfb }
{ ADDRESS: MAIN 0x00151ded }
function SelectQueuedRouteStart(Actor: Byte): Boolean;
type
  TRouteStartMapPoints = array[2..8] of GFX.TMapPoint;
  PRouteStartMapPoints = ^TRouteStartMapPoints;
var
  QueueCount, QueueIndex: Byte;
begin
  if MAP.AIInitialRouteFlags^[Actor] <> 0 then
  begin
    QueueCount := GFX.GetCoordinateQueueCount(MAP.AIQueues.FootprintRouteQueues^[Actor]);
    if QueueCount > 0 then
    begin
      QueueIndex := Random(QueueCount) + 1;
      MAP.AIConstruction.RouteStartDirections^[Actor] :=
        GFX.GetCoordinateQueueEntry(MAP.AIQueues.FootprintRouteQueues^[Actor], QueueIndex,
          PRouteStartMapPoints(MAP.AIConstruction.RouteStartPoints)^[Actor]);
      GFX.RemoveCoordinateQueueEntry(MAP.AIQueues.FootprintRouteQueues^[Actor], QueueIndex);
      SelectQueuedRouteStart := True;
    end
    else
      SelectQueuedRouteStart := False;
  end
  else
  begin
    QueueCount := GFX.GetCoordinateQueueCount(MAP.AIQueues.RouteCandidateQueues^[Actor]);
    if QueueCount > 0 then
    begin
      QueueIndex := Random(QueueCount) + 1;
      MAP.AIConstruction.RouteStartDirections^[Actor] :=
        GFX.GetCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor], QueueIndex,
          PRouteStartMapPoints(MAP.AIConstruction.RouteStartPoints)^[Actor]);
      GFX.RemoveCoordinateQueueEntry(MAP.AIQueues.RouteCandidateQueues^[Actor], QueueIndex);
      SelectQueuedRouteStart := True;
    end
    else
      SelectQueuedRouteStart := False;
  end;
end;

{ ADDRESS: ENGLISH 0x00161f53 }
{ ADDRESS: ERWEITERT 0x00161f52 }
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
      RouteCoord := MAP.AIConstruction.RouteStartPoints^[Actor];
      RouteDirection := MAP.AIConstruction.RouteStartDirections^[Actor];
      if MAP.AIInitialRouteFlags^[Actor] <> 0 then
        MAP.TryLevelTerrainEdge(RouteCoord.Y, RouteCoord.X, RouteDirection, Actor);
      if TryOffsetBuildCoordinate(RouteCoord, 1, RouteDirection) then
      begin
        TileClass := ClassifyBuildRouteTile(RouteCoord.Y, RouteCoord.X);
        if TileClass = RouteTileClear then
          PositionFound := True
        else if TileClass <> RouteTileBadSlope then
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

{ ADDRESS: ENGLISH 0x0016206f }
{ ADDRESS: ERWEITERT 0x0016206e }
{ ADDRESS: MAIN 0x00152060 }
function TryFindActorRoadBuildPoint(Actor: Byte): Boolean;
var
  PositionFound: Boolean;
begin
  PositionFound := TryPrepareQueuedBuildPosition(Actor);
  TryFindActorRoadBuildPoint := PositionFound;
end;

{ ADDRESS: ENGLISH 0x0016208a }
{ ADDRESS: ERWEITERT 0x00162089 }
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
  CandidateCoord := MAP.AIConstruction.CandidatePoints^[Actor];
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
    MAP.AIConstruction.CandidatePoints^[Actor] := CandidateCoord;
  end;
end;

{ ADDRESS: ENGLISH 0x001621ed }
{ ADDRESS: ERWEITERT 0x001621ec }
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
  CandidateCoord := MAP.AIConstruction.CandidatePoints^[Actor];
  InitialRegionId := GFX.GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
  InitialRegion := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(InitialRegionId));
{$IFDEF PLUS}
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
    MAP.AIConstruction.CandidatePoints^[Actor] := CandidateCoord;
  end;
end;

{ ADDRESS: ENGLISH 0x00162472 }
{ ADDRESS: ERWEITERT 0x00162471 }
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
  case ShortInt(MAP.AIBuildStateTablePtr^[Actor]) of
    BuildStateIdle: AIBuildStateText := IdleText;
    BuildStateFindStartingIsland:
      begin
        AIBuildStateText := FindStartingIslandText;
        if FindActorStartingIsland(Actor) then
        begin
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseBuilding;
          MAP.AIChosenCategoryTablePtr^[Actor] := 0;
          MAP.AIBuildBeforeCoverageFlags^[Actor] := 1;
          MAP.AIInitialRouteFlags^[Actor] := 1;
        end;
      end;
    BuildStateChangeIsland:
      begin
        AIBuildStateText := ChangeIslandText;
        if FindDifferentIslandForActor(Actor) then
        begin
          MAP.AIBuildStepStateTablePtr^[Actor].IslandSearchFailures := 0;
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseBuilding;
          MAP.AIChosenCategoryTablePtr^[Actor] := 0;
          MAP.AIBuildBeforeCoverageFlags^[Actor] := 1;
          MAP.AIInitialRouteFlags^[Actor] := 1;
        end
        else
        begin
          Inc(MAP.AIBuildStepStateTablePtr^[Actor].IslandSearchFailures);
          if MAP.AIBuildStepStateTablePtr^[Actor].IslandSearchFailures >= 100 then
          begin
            MAP.AIBuildStepStateTablePtr^[Actor].IslandSearchFailures := 0;
            MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseBuilding;
            MAP.AIChosenCategoryTablePtr^[Actor] := 0;
            MAP.AIBuildBeforeCoverageFlags^[Actor] := 1;
            MAP.AIInitialRouteFlags^[Actor] := 1;
          end;
        end;
      end;
    BuildStateChooseCategory:
      begin
        AIBuildStateText := ChooseCategoryText;
        ChooseActorBuildCategory(Actor);
        MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseBuilding;
      end;
    BuildStateChooseBuilding:
      begin
        AIBuildStateText := ChooseBuildingText;
        if SelectActorBuildingChoice(Actor) then
        begin
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindBuildSeed;
          MAP.AIBuildStepStateTablePtr^[Actor].SeedAttempts := 0;
        end
        else
        begin
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseCategory;
          MAP.AITaskStateTablePtr^[Actor] := TaskStateWait;
        end;
      end;
    BuildStateFindBuildSeed:
      begin
        AIBuildStateText := FindBuildSeedText;
        Inc(MAP.AIBuildStepStateTablePtr^[Actor].SeedAttempts);
        if MAP.AIBuildStepStateTablePtr^[Actor].SeedAttempts > MinInt32(8,
            MAP.TileRenderDefinitionsPtr^[MAP.AIChosenBuildingTablePtr^[Actor]].VariantSpan)
          * 4 then
        begin
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindRoadStart;
          if MAP.AITaskStateTablePtr^[Actor] <> TaskStateBuildAssigned then
            MAP.AITaskStateTablePtr^[Actor] := TaskStatePlanNextStep;
        end
        else if PrepareActorBuildSearchSeed(Actor) then
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindBuildSite;
      end;
    BuildStateFindBuildSite:
      begin
        AIBuildStateText := FindBuildSiteText;
        if FindActorBuildingPlacement(Actor) then
        begin
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateBuild;
          MAP.AIBuildStepStateTablePtr^[Actor].ConstructionAttempts := 0;
        end
        else
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindBuildSeed;
      end;
    BuildStateBuild:
      begin
        AIBuildStateText := BuildText;
        Inc(MAP.AIBuildStepStateTablePtr^[Actor].ConstructionAttempts);
        ConstructionResult := TryActorConstruction(Actor);
        if ConstructionResult = MAP.StatusSuccess then
        begin
          if MAP.AIBuildBeforeCoverageFlags^[Actor] <> 0 then
          begin
            MAP.AITaskStateTablePtr^[Actor] := TaskStatePlanNextStep;
            MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindRoadStart;
            MAP.AIBuildBeforeCoverageFlags^[Actor] := 0;
          end
          else
          begin
            MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseCategory;
            MAP.AITaskStateTablePtr^[Actor] := TaskStatePlanNextStep;
          end;
        end
        else if MAP.AIBuildStepStateTablePtr^[Actor].ConstructionAttempts > 1 then
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindBuildSeed
        else
          case ConstructionResult of
            MAP.StatusLevelGroundRequired: MAP.AIBuildStateTablePtr^[Actor] := BuildStateLevelBuildSite;
            MAP.StatusTerrainTooUneven: MAP.AIBuildStateTablePtr^[Actor] := BuildStateEqualizeBuildHeight;
          else
            MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindBuildSeed;
          end;
      end;
    BuildStateLevelBuildSite:
      begin
        AIBuildStateText := LevelBuildSiteText;
        if StepActorFootprintLeveling(Actor) then
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateBuild;
      end;
    BuildStateEqualizeBuildHeight:
      begin
        AIBuildStateText := EqualizeBuildHeightText;
        if StepActorFootprintLeveling(Actor) then
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateBuild;
      end;
    BuildStateBuildRoad:
      begin
        AIBuildStateText := BuildRoadText;
        if DragPreviewActiveFlag = 0 then
          if ExtendActorBuildRoute(Actor) then
          begin
            if MAP.AITaskStateTablePtr^[Actor] <> TaskStateBuildAssigned then
            begin
              MAP.AITaskStateTablePtr^[Actor] := TaskStatePlanNextStep;
              MAP.AIBuildStateTablePtr^[Actor] := BuildStateChooseCategory;
            end
            else
            begin
              MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindBuildSeed;
              MAP.AIBuildStepStateTablePtr^[Actor].SeedAttempts := 0;
            end;
            MAP.AIBuildStepStateTablePtr^[Actor].RoadPointSearchAttempts := 0;
            if MAP.AIInitialRouteFlags^[Actor] <> 0 then
              MAP.AIInitialRouteFlags^[Actor] := 0;
          end
          else
            MAP.AIBuildStateTablePtr^[Actor] := BuildStateFindRoadStart;
      end;
    BuildStateFindRoadStart:
      begin
        AIBuildStateText := FindRoadStartText;
        Inc(MAP.AIBuildStepStateTablePtr^[Actor].RoadPointSearchAttempts);
        if MAP.AIBuildStepStateTablePtr^[Actor].RoadPointSearchAttempts <= 20 then
        begin
          if TryFindActorRoadBuildPoint(Actor) then
            MAP.AIBuildStateTablePtr^[Actor] := BuildStateBuildRoad;
        end
        else
        begin
          MAP.AIBuildStepStateTablePtr^[Actor].RoadPointSearchAttempts := 0;
          MAP.AIBuildStateTablePtr^[Actor] := BuildStateChangeIsland;
        end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00162a6f }
{ ADDRESS: ERWEITERT 0x00162a6e }
{ ADDRESS: MAIN 0x00152a60 }
procedure BalanceActorLoans(ActorIndex: Byte);
begin
  while (GetActorBalance(ActorIndex) < 0) and (MAP.ActorLoanRequestFlags[ActorIndex] = 0) do
    TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, ActorIndex);
  while (GetActorBalance(ActorIndex) > MAP.FinanceTerms.AILoanStep) and
    (WORLDOBJ.GetActorLoanBalance(ActorIndex) >= MAP.FinanceTerms.AILoanStep) do
    TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, ActorIndex);
end;

{ ADDRESS: ENGLISH 0x00162aed }
{ ADDRESS: ERWEITERT 0x00162aec }
{ ADDRESS: MAIN 0x00152ade }
function FindLowestEligibleBuildingPercent(var SelectedCoord: TBuildCoordinate; Actor: Byte): Boolean;
var
  BestPercent: Integer;
  LodgingNode: SCHLUSS.PLodgingNode;
  FacilityNode: SCHLUSS.PFacilityNode;
begin
  BestPercent := 100;
  LodgingNode := MAP.LodgingHeadOffset;
  while LodgingNode <> nil do
  begin
    with LodgingNode^ do
      if TileOwnerIdMap^[TileX, TileY] = Actor then
        if MAP.BuildingPricesPtr^[Kind].MaintenanceCost > OccupiedGuests * Fee then
          if OccupiedGuests * 100 div MAP.BuildingAttributesPtr^[Kind].Capacity < BestPercent then
          begin
            LongInt(SelectedCoord) := PackedPosition;
            BestPercent := OccupiedGuests * 100 div MAP.BuildingAttributesPtr^[Kind].Capacity;
          end;
    LodgingNode := LodgingNode^.Next;
  end;
  FacilityNode := MAP.FacilityHeadOffset;
  while FacilityNode <> nil do
  begin
    with FacilityNode^ do
      if TileOwnerIdMap^[TileX, TileY] = Actor then
        if MAP.BuildingPricesPtr^[Kind].MaintenanceCost > AllocatedPercent * Price div 100 then
          if AllocatedPercent < BestPercent then
            if MAP.BuildingAttributesPtr^[Kind].BuildChoiceExclusionCode <> 1 then
            begin
              LongInt(SelectedCoord) := PackedPosition;
              BestPercent := AllocatedPercent;
            end;
    FacilityNode := FacilityNode^.Next;
  end;
  FindLowestEligibleBuildingPercent := BestPercent < 100;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00162cd0 }
{ ADDRESS: ERWEITERT 0x00162ccf }
{ ADDRESS: MAIN 0x00152cc1 }
procedure AssignActorBuildingChoice(BuildingKind, ActorIndex: Byte);
begin
  MAP.AITaskStateTablePtr^[ActorIndex] := TaskStateBuildAssigned;
  MAP.AIChosenBuildingTablePtr^[ActorIndex] := BuildingKind;
  MAP.AIBuildStateTablePtr^[ActorIndex] := BuildStateFindBuildSeed;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00162d69 }
{ ADDRESS: ERWEITERT 0x00162d68 }
{ ADDRESS: MAIN 0x00152d5a }
procedure AdvanceActorTaskState(Actor: Byte);
const
  PlanNextStepText = 'WLTNaechstenSchrittueberlegen';
  DemolishBuildingText = 'WLTGebaeudeabreissen';
  WaitText = 'WLTAbwarten';
  SellBuildingText = 'WLTGebaeudeverkaufen';
var
  BuildingOrigin: TMapPoint;
  UnusedFrameLong: LongInt;
  DemolitionTarget: TBuildCoordinate;
  BuildingKind: Byte;
begin
  if ActorStatusPtr^.BankruptcyEventIssuedBytes[Actor] <> 0 then Exit;
  case ShortInt(MAP.AITaskStateTablePtr^[Actor]) of
    TaskStateBuild: AdvanceActorBuildingState(Actor);
    TaskStateBuildAssigned: AdvanceActorBuildingState(Actor);
    TaskStatePlanNextStep:
      begin
        AIBuildStateText := PlanNextStepText;
        BalanceActorLoans(Actor);
        if (MAP.ActorLoanRequestFlags[Actor] <> 0) and (GetActorBalance(Actor) < 0) then
        begin
          if Random(100) < 1 then
            MAP.AITaskStateTablePtr^[Actor] := TaskStateDemolishBuilding
          else
            MAP.AITaskStateTablePtr^[Actor] := TaskStateWait;
        end
        else if Random(1000) >= 1 then
          MAP.AITaskStateTablePtr^[Actor] := TaskStateBuild
        else
          MAP.AITaskStateTablePtr^[Actor] := TaskStateDemolishBuilding;
      end;
    TaskStateDemolishBuilding:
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
                if MAP.BuildingPricesPtr^[BuildingKind].BasePrice <= 10 then
                  ArmTimedEvent(MAP.BuildingAuctionEventIndex, Actor, 0,
                    MAP.BuildingPricesPtr^[BuildingKind].RevenueRate * 2, 0,
                    BuildingOrigin.Y, BuildingOrigin.X)
                else
                  ArmTimedEvent(MAP.BuildingAuctionEventIndex, Actor, 0,
                    MAP.BuildingPricesPtr^[BuildingKind].BasePrice div 4, 0,
                    BuildingOrigin.Y, BuildingOrigin.X);
            end
            else
            begin
              ClearTileActorsAndSpawnDemolition(DemolitionTarget.Y, DemolitionTarget.X);
              DemolishTileOrBuilding(Pointer(DemolitionTarget), Actor);
              ClearToolPreviewActorSlots(DemolitionTarget.Y, DemolitionTarget.X);
            end;
            MAP.AITaskStateTablePtr^[Actor] := TaskStatePlanNextStep;
          end
          else
            MAP.AITaskStateTablePtr^[Actor] := TaskStateWait;
        end;
      end;
    TaskStateWait:
      begin
        AIBuildStateText := WaitText;
        Inc(AIWaitTicks[Actor]);
        if AIWaitTicks[Actor] > 10 then
        begin
          AIWaitTicks[Actor] := 0;
          MAP.AITaskStateTablePtr^[Actor] := TaskStatePlanNextStep;
        end;
      end;
    TaskStateSellBuilding: AIBuildStateText := SellBuildingText;
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0016303d }
{ ADDRESS: ERWEITERT 0x0016303c }
{ ADDRESS: MAIN 0x0015302e }
procedure StepNextActorTask;
var
  UnusedFrameWord: packed record
    LowByte, HighByte: Byte;
  end;
begin
  AIBuildStateText := 'Gar nix';
  UnusedFrameWord.LowByte := 0;
  Inc(MAP.AIConstruction.TaskIteration);
  if DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] > 0 then
    AdvanceActorTaskState(MAP.AIConstruction.TaskIteration mod DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 2
      {$IFDEF PLUS} + DATEN.HumanCompanies - 1{$ENDIF});
end;

{ ADDRESS: ENGLISH 0x0016308f }
{ ADDRESS: ERWEITERT 0x0016308e }
{ ADDRESS: MAIN 0x00153080 }
procedure WriteBuildState(var StateFile: file);
var
  Actor: Byte;
begin
  {$I-}
  BlockWrite(StateFile, MAP.AIWaitTicks, SizeOf(MAP.AIWaitTicks));
  BlockWrite(StateFile, MAP.AIRedevelopmentTicks, SizeOf(MAP.AIRedevelopmentTicks));
  BlockWrite(StateFile, MAP.AILevelingPhases, SizeOf(MAP.AILevelingPhases));
  BlockWrite(StateFile, MAP.AITargetHeights, SizeOf(MAP.AITargetHeights));
  BlockWrite(StateFile, MAP.AISampledTileOwners, SizeOf(MAP.AISampledTileOwners));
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
    GFX.WriteCoordinateQueue(StateFile, MAP.AIQueues.FootprintRouteQueues^[Actor]);
    GFX.WriteCoordinateQueue(StateFile, MAP.AIQueues.RouteCandidateQueues^[Actor]);
  end;
  BlockWrite(StateFile, MAP.AIQueues.BuildingChoiceBuckets^, SizeOf(TConstructionChoices));
  BlockWrite(StateFile, AIBuildingRulesTablePtr^, SizeOf(TBuildingRuleRows));
  BlockWrite(StateFile, AIBuildStateText, SizeOf(string));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x001632fb }
{ ADDRESS: ERWEITERT 0x001632fa }
{ ADDRESS: MAIN 0x001532ec }
procedure ReadBuildState(var StateFile: file);
var
  Actor: Byte;
begin
  {$I-}
  BlockRead(StateFile, MAP.AIWaitTicks, SizeOf(MAP.AIWaitTicks));
  BlockRead(StateFile, MAP.AIRedevelopmentTicks, SizeOf(MAP.AIRedevelopmentTicks));
  BlockRead(StateFile, MAP.AILevelingPhases, SizeOf(MAP.AILevelingPhases));
  BlockRead(StateFile, MAP.AITargetHeights, SizeOf(MAP.AITargetHeights));
  BlockRead(StateFile, MAP.AISampledTileOwners, SizeOf(MAP.AISampledTileOwners));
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
    GFX.ReadCoordinateQueue(StateFile, MAP.AIQueues.FootprintRouteQueues^[Actor]);
    GFX.ReadCoordinateQueue(StateFile, MAP.AIQueues.RouteCandidateQueues^[Actor]);
  end;
  BlockRead(StateFile, MAP.AIQueues.BuildingChoiceBuckets^, SizeOf(TConstructionChoices));
  BlockRead(StateFile, AIBuildingRulesTablePtr^, SizeOf(TBuildingRuleRows));
  BlockRead(StateFile, AIBuildStateText, SizeOf(string));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00163567 }
{ ADDRESS: ERWEITERT 0x00163566 }
{ ADDRESS: MAIN 0x00153558 }
procedure ResetActorBuildStates;
type
  PConstructionActorWords = ^TConstructionActorWords;
  PConstructionActorBytes = ^TConstructionActorBytes;
  PConstructionActorCells = ^TConstructionActorCells;
var
  Actor: Byte;
  StepByteIndex, CategoryIndex: ShortInt;
begin
  for Actor := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    MAP.AIWaitTicks[Actor] := 0;
    MAP.AIRedevelopmentTicks[Actor] := 0;
    MAP.AILevelingPhases[Actor] := 0;
    MAP.AITargetHeights[Actor] := 0;
    MAP.AISampledTileOwners[Actor] := 0;
    MAP.AIConstruction.CandidatePoints^[Actor].X := Random(200) + 25;
    MAP.AIConstruction.CandidatePoints^[Actor].Y := Random(200) + 25;
    MAP.AIConstruction.SearchSeedPoints^[Actor] :=
      MAP.AIConstruction.CandidatePoints^[Actor];
    PConstructionActorWords(MAP.AIConstruction.ConstructionActorWordTables[0])^[Actor] := Random(7);
    PConstructionActorWords(MAP.AIConstruction.ConstructionActorWordTables[1])^[Actor] := 1;
    PConstructionActorWords(MAP.AIConstruction.ConstructionActorWordTables[2])^[Actor] := Random(2) + 7;
    PConstructionActorWords(MAP.AIConstruction.ConstructionActorWordTables[3])^[Actor] :=
      PConstructionActorWords(MAP.AIConstruction.ConstructionActorWordTables[0])^[Actor];
    PConstructionActorBytes(AIBuildStateTablePtr)^[Actor] := BuildStateFindStartingIsland;
    PConstructionActorBytes(AITaskStateTablePtr)^[Actor] := TaskStatePlanNextStep;
    PConstructionActorBytes(AIChosenCategoryTablePtr)^[Actor] := 0;
    PConstructionActorBytes(AIChosenBuildingTablePtr)^[Actor] := NoChosenBuilding;
    for CategoryIndex := 0 to 12 do
      MAP.EconomyModelState.CategoryCapacities^[Actor, CategoryIndex] := 0;
    PConstructionActorBytes(AIBuildBeforeCoverageFlags)^[Actor] := 0;
    PConstructionActorBytes(AIInitialRouteFlags)^[Actor] := 0;
    GFX.ClearCoordinateQueue(MAP.AIQueues.RouteCandidateQueues^[Actor]);
    GFX.ClearCoordinateQueue(MAP.AIQueues.FootprintRouteQueues^[Actor]);
    MAP.AIConstruction.RouteStartPoints^[Actor] :=
      MAP.AIConstruction.CandidatePoints^[Actor];
    PConstructionActorBytes(MAP.AIConstruction.RouteStartDirections)^[Actor] := 0;
    for StepByteIndex := 4 to 11 do
      PConstructionActorCells(AIBuildStepStateTablePtr)^[Actor, StepByteIndex] := 0;
  end;
  MAP.AIConstruction.TaskIteration := 0;
end;

{$F-}
{ ADDRESS: ENGLISH 0x001637e9 }
{ ADDRESS: ERWEITERT 0x001637e8 }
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
        PBuildingRuleRows(AIBuildingRulesTablePtr)^[CategoryIndex, RuleEntryIndex] := UnusedBuildingRuleValue
      else
        PBuildingRuleRows(AIBuildingRulesTablePtr)^[CategoryIndex, RuleEntryIndex] := Byte(RuleValue);
    end;
  CloseFile(RulesFile);
  {$I+}
end;
{$F+}

{ ADDRESS: ENGLISH 0x0016389a }
{ ADDRESS: ERWEITERT 0x00163899 }
{ ADDRESS: MAIN 0x0015388b }
procedure InitializeBuildState;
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
  GetMem(MAP.EconomyModelState.CategoryCapacities, SizeOf(MAP.TAICategoryCapacityTable));
  GetMem(AIBuildStepStateTablePtr, SizeOf(TConstructionActorCells));
  GetMem(MAP.AIQueues.FootprintRouteQueues, SizeOf(TPlayerCoordinateQueues));
  GetMem(MAP.AIQueues.RouteCandidateQueues, SizeOf(TPlayerCoordinateQueues));
  GetMem(MAP.AIQueues.BuildingChoiceBuckets, SizeOf(TConstructionChoices));
  GetMem(AIBuildingRulesTablePtr, SizeOf(TBuildingRuleRows));
  for Actor := 2 to 8 do
  begin
    GFX.InitializeCoordinateQueue(MAP.AIQueues.RouteCandidateQueues^[Actor]);
    GFX.InitializeCoordinateQueue(MAP.AIQueues.FootprintRouteQueues^[Actor]);
  end;
  LoadActorBuildingRules;
  for RuleIndex := 0 to 10 do
  begin
    ChoiceCount := 0;
    for BuildingKind := 0 to GFX.BuildingKindCount - 1 do
      if MatchesBuildingChoiceRule(BuildingKind, RuleIndex) and
        (MAP.BuildingAttributesPtr^[BuildingKind].BuildChoiceExclusionCode = 0) then
      begin
        Inc(ChoiceCount);
        MAP.AIQueues.BuildingChoiceBuckets^[RuleIndex, ChoiceCount] := BuildingKind;
      end;
    MAP.AIQueues.BuildingChoiceBuckets^[RuleIndex, 0] := ChoiceCount;
  end;
  ResetActorBuildStates;
end;

{ ADDRESS: ENGLISH 0x00163a7b }
{ ADDRESS: ERWEITERT 0x00163a7a }
{ ADDRESS: MAIN 0x00153a6c }
procedure ReleaseBuildState;
var
  Actor: Byte;
begin
  for Actor := 2 to 8 do
  begin
    GFX.ReleaseCoordinateQueue(MAP.AIQueues.RouteCandidateQueues^[Actor]);
    GFX.ReleaseCoordinateQueue(MAP.AIQueues.FootprintRouteQueues^[Actor]);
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
  FreeMem(MAP.EconomyModelState.CategoryCapacities, SizeOf(MAP.TAICategoryCapacityTable));
  FreeMem(AIBuildBeforeCoverageFlags, SizeOf(TConstructionActorBytes));
  FreeMem(AIInitialRouteFlags, SizeOf(TConstructionActorBytes));
  FreeMem(AIChosenBuildingTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AIBuildStepStateTablePtr, SizeOf(TConstructionActorCells));
  FreeMem(MAP.AIQueues.FootprintRouteQueues, SizeOf(TPlayerCoordinateQueues));
  FreeMem(MAP.AIQueues.RouteCandidateQueues, SizeOf(TPlayerCoordinateQueues));
  FreeMem(MAP.AIQueues.BuildingChoiceBuckets, SizeOf(TConstructionChoices));
end;
end.
