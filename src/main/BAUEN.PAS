unit BAUEN;
{ Reconstructed Pascal unit for German code segment 21 (15314 bytes).
  Role: WLB*/WLT* road- and building-placement logic, Compbau.dat.
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses Classes;

type
  TBuildCoordinate = packed record
    X: Integer;
    Y: Integer;
  end;
  TActorByteTable = array[2..384] of Byte;
  PActorByteTable = ^TActorByteTable;
  TConstructionGuard = array[-127..255] of Byte;
  PConstructionGuard = ^TConstructionGuard;
  TBuildingEventPriceView = packed record
    BasePrice, MaintenanceCost, RevenueRate, InitialRevenueRate: LongInt;
  end;
  TBuildingEventPriceTable = array[0..255] of TBuildingEventPriceView;
  PBuildingEventPriceTable = ^TBuildingEventPriceTable;
  TDemolitionCoordinateView = packed record
    case Word of
      0: (Coordinate: TBuildCoordinate);
      1: (PackedCoordinate: Pointer);
  end;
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
  TBuildSearchBudgetView = packed record
    UnreadPrefix: array[0..9] of Byte;
    SearchBudgetFactor: Integer;
    UnreadSuffix: array[0..3] of Byte;
  end;
  TBuildSearchBudgetTable = array[0..255] of TBuildSearchBudgetView;
  PBuildSearchBudgetTable = ^TBuildSearchBudgetTable;
procedure InitializeActorBuildSeeds;
{$IFDEF ENGLISH}
procedure SetScenario10BuildingChoiceCount;
{$ENDIF}
procedure InitializeAuctionBidLimits(Amount: LongInt);
procedure AddBuildingToMatchingChoices(Building: Byte);
procedure AssignActorBuildingChoice(BuildingKind, ActorIndex: Byte);
procedure StepNextActorTask;
procedure WriteBuildState(var StateFile: File);
procedure ReadBuildState(var StateFile: File);
procedure ResetActorBuildStates;
procedure InitializeBuildState;
procedure ReleaseBuildState;


implementation

{$IFDEF ENGLISH}
uses DATEN, TIMEEVNT, GFX, SCHLUSS, WORLDOBJ, ANIM, MAP, UIBASE;
{$ELSE}
uses DATEN, GFX, SCHLUSS, WORLDOBJ, ANIM, MAP, UIBASE;
{$ENDIF}

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00160002 }
procedure SetScenario10BuildingChoiceCount;
type
  TBuildingChoiceTable = array[0..12, 0..40] of Byte;
  PBuildingChoiceTable = ^TBuildingChoiceTable;
  PPBuildingChoiceTable = ^PBuildingChoiceTable;
begin
  PPBuildingChoiceTable(@MAP.AIQueues.BuildingChoiceBuckets)^^[10, 0] := 7;
end;
{$ENDIF}
{ ADDRESS: MAIN 0x00150002 }
procedure InitializeActorBuildSeeds;
type
  PPointerSlot = ^Pointer;
  TConstructionCoords = array[2..2] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  TConstructionStreams = array[2..2] of GFX.TCoordinateQueue;
  PConstructionStreams = ^TConstructionStreams;
var
  Player: Byte;
  Y, X: Integer;
  Coord: TBuildCoordinate absolute X;
begin
  for Player := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    PActorByteTable(AIInitialRouteFlags)^[Player] := 0;
    PActorByteTable(AIBuildStateTablePtr)^[Player] := 0;
    PActorByteTable(AIBuildBeforeCoverageFlags)^[Player] := 0;
    for X := 1 to 250 do
      for Y := 1 to 250 do
        if TileOwnerIdMap^[X, Y] = Player then
        begin
          { shortcut: one-row views retain native strides until allocation extents are recorded. }
          PConstructionCoords(MAP.AIConstruction.CandidatePoints)^[Player] := Coord;
          { Aliased stores preserve the native early exit from both for loops. }
          Coord.X := 250;
          Coord.Y := 250;
        end;
  end;
  for X := 1 to 250 do
    for Y := 1 to 250 do
    begin
      Player := TileOwnerIdMap^[X, Y];
      if (Player >= 2) and (Player <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) and
        (TerrainBaseKindMap^[X, Y] >= 10) and (TerrainBaseKindMap^[X, Y] <= 58) and (Random(3) = 1) then
        AppendCoordinateQueueEntry(@PConstructionStreams(MAP.AIQueues.RouteCandidateQueues)^[Player], Y, X, Random(4));
    end;
end;

{$F-}

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150221 }
function ComputeActorAuctionBidLimit(Player: Byte; Budget: LongInt): LongInt;
type
  PLongIntValue = ^LongInt;
  TAuctionBidTileView = packed record
    Pad: array[0..515] of Byte;
    TileX, TileY: Word;
  end;
  PAuctionBidTileView = ^TAuctionBidTileView;
var
  Value: LongInt;
  AuctionTile: PAuctionBidTileView absolute MAP.TimedEventTableStorage;

{ ADDRESS: MAIN 0x00150167 }
function ComputeRandomizedBidBudget: LongInt;
var
  Available: LongInt;
begin
  Available := GetActorBalance(Player) - WORLDOBJ.GetActorLoanBalance(Player) +
    MAP.FinanceTerms.LoanLimit;
  if Budget > Available then
    ComputeRandomizedBidBudget := 0
  else
    ComputeRandomizedBidBudget := Budget +
      Random(1000) * (MinInt32(Available, Budget * 3) - Budget) div 999;
end;

begin
  if (Player >= 2) and (Player <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
  begin
    if PConstructionGuard(ActorStatusPtr)^[Player] <> 0 then
      Value := 0
    else if MAP.AuctionDecisions.SelectorBits = 21 then
    begin
      if IsValidPackedMapPoint(MAP.PLongIntValue(@AuctionTile^.TileX)^) then
      begin
        if TileOwnerIdMap^[AuctionTile^.TileX, AuctionTile^.TileY] = Player then
          Value := 0
        else
          Value := ComputeRandomizedBidBudget;
      end
      else
        Value := ComputeRandomizedBidBudget;
    end
    else if MAP.AuctionDecisions.SelectorBits <> 22 then
    begin
      if PActorByteTable(AIInitialRouteFlags)^[Player] <> 0 then
        Value := 0
      else
        Value := ComputeRandomizedBidBudget;
    end
    else
      Value := ComputeRandomizedBidBudget;
  end
  else if Player = 1 then
  begin
    Value := GetActorBalance(1);
    if (MAP.AuctionDecisions.SelectorBits = 21) and
      IsValidPackedMapPoint(MAP.PLongIntValue(@AuctionTile^.TileX)^) and
      (TileOwnerIdMap^[AuctionTile^.TileX, AuctionTile^.TileY] = Player) then
      Value := 0;
  end
  else
    Value := 0;
  ComputeActorAuctionBidLimit := Value;
end;
{$F+}

{ ADDRESS: MAIN 0x00150373 }
procedure InitializeAuctionBidLimits(Amount: LongInt);
var
  Player: Integer;
begin
  for Player := 1 to 8 do
    MAP.AuctionDecisions.BidLimits[Player] :=
      ComputeActorAuctionBidLimit(Byte(Player), Amount);
end;

{$F-}
{ ADDRESS: MAIN 0x001503a6 }
function MatchesBuildingChoiceRule(Building: Byte; Kind: ShortInt): Boolean;
type
  TBuildingChoiceRuleView = packed record
    RequiredFirstAttribute, SecondAttributeOption1, SecondAttributeOption2, AllowedBuilding1, AllowedBuilding2,
      AllowedBuilding3, AllowedBuilding4: Byte;
  end;
  TBuildingChoiceRuleTable = array[0..12] of TBuildingChoiceRuleView;
  PBuildingChoiceRuleTable = ^TBuildingChoiceRuleTable;
  TBuildingChoiceAttributes = packed record
    Pad0: array[0..7] of Byte;
    FirstMatchedAttribute, SecondMatchedAttribute: Word;
    Pad12: array[0..7] of Byte;
  end;
  TBuildingChoiceAttributeTable = array[0..255] of TBuildingChoiceAttributes;
  PBuildingChoiceAttributeTable = ^TBuildingChoiceAttributeTable;
begin
  MatchesBuildingChoiceRule :=
    ((PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].RequiredFirstAttribute = 255) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].RequiredFirstAttribute =
       PBuildingChoiceAttributeTable(BuildingAttributesPtr)^[Building].FirstMatchedAttribute)) and
    ((PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].SecondAttributeOption1 = 255) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].SecondAttributeOption1 =
       PBuildingChoiceAttributeTable(BuildingAttributesPtr)^[Building].SecondMatchedAttribute) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].SecondAttributeOption2 = 255) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].SecondAttributeOption2 =
       PBuildingChoiceAttributeTable(BuildingAttributesPtr)^[Building].SecondMatchedAttribute)) and
    ((PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding1 = 255) or (
      PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding1 = Building) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding2 = 255) or (
       PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding2 = Building) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding3 = 255) or (
       PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding3 = Building) or
     (PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding4 = 255) or (
       PBuildingChoiceRuleTable(AIBuildingRulesTablePtr)^[Kind].AllowedBuilding4 = Building));
end;
{$F+}

{ ADDRESS: MAIN 0x00150523 }
procedure AddBuildingToMatchingChoices(Building: Byte);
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
    if MatchesBuildingChoiceRule(Building, RuleIndex) then
    begin
      Inc(PPBuildingChoiceBuckets(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex].Count);
      PPBuildingChoiceBuckets(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex].Items[
        PPBuildingChoiceBuckets(@MAP.AIQueues.BuildingChoiceBuckets)^^[RuleIndex].Count] := Building;
    end;
end;

{$F-}
{ ADDRESS: MAIN 0x00150582 }
function TryOffsetBuildCoordinate(var Coordinate: TBuildCoordinate; Amount, Direction: Byte): Boolean;
var
  Success: Boolean;
begin
  Success := True;
  case Direction of
    0:
      if (250 - Amount) >= Coordinate.Y then
        Coordinate.Y := Amount + Coordinate.Y
      else
        Success := False;
    1:
      if (250 - Amount) >= Coordinate.X then
        Coordinate.X := Amount + Coordinate.X
      else
        Success := False;
    2:
      if Amount <= Coordinate.Y then
        Coordinate.Y := Coordinate.Y - Amount
      else
        Success := False;
    3:
      if Amount <= Coordinate.X then
        Coordinate.X := Coordinate.X - Amount
      else
        Success := False;
  else
    Success := False;
  end;
  TryOffsetBuildCoordinate := Success;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015064b }
function ClassifyBuildRouteTile(Y, X: Word): Byte;
type
  TConstructionTileSets = packed record
    Pad: array[0..77] of Byte;
    Occupied, Special: UIBASE.TByteSet;
  end;
var
  Code: Byte;
  TileSets: TConstructionTileSets absolute DATEN.PadData1200_018A;
begin
  if not IsValidPackedMapPoint(MAP.PLongIntValue(@X)^) then
    Code := 6
  else if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
    Code := 3
  else if TerrainBaseKindMap^[X, Y] = 2 then
    Code := 1
  else if (TerrainBaseKindMap^[X, Y] >= 10) and (TerrainBaseKindMap^[X, Y] <= 58) then
    Code := 4
  else if (TerrainBaseKindMap^[X, Y] > 58) and (TerrainBaseKindMap^[X, Y] <= 94) and
    not (TerrainBaseKindMap^[X, Y] in TileSets.Special) then
    Code := 2
  else if not (TerrainSlopeKindMap^[X, Y] in TileSets.Occupied) then
    Code := 5
  else
    Code := 0;
  ClassifyBuildRouteTile := Code;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015078a }
function SelectActorBuildingChoice(Actor: Byte): Boolean;
type
  TConstructionChoices = array[0..12, 0..40] of Byte;
  PConstructionChoices = ^TConstructionChoices;
  PPConstructionChoices = ^PConstructionChoices;
var
  Kind: ShortInt;
  Done, Found: Boolean;
  Attempts: Integer;
begin
  Kind := PActorByteTable(AIChosenCategoryTablePtr)^[Actor];
  Done := False;
  case Kind of
    0:
      begin
        Found := False;
        Attempts := 1;
        while (not Found) and (Attempts <= 100) do
        begin
          PActorByteTable(AIChosenBuildingTablePtr)^[Actor] := PPConstructionChoices(
            @MAP.AIQueues.BuildingChoiceBuckets)^^[Kind,
            Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[Kind, 0]) + 1];
          Found := True;
          Done := True;
          Inc(Attempts);
        end;
      end;
    10:
      begin
        Found := False;
        Attempts := 1;
        while (not Found) and (Attempts <= 100) do
        begin
          PActorByteTable(AIChosenBuildingTablePtr)^[Actor] := PPConstructionChoices(
            @MAP.AIQueues.BuildingChoiceBuckets)^^[Kind,
            Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[Kind, 0]) + 1];
          Found := True;
          Done := True;
          Inc(Attempts);
        end;
      end;
    4, 5, 6, 7, 8, 9:
      begin
        Found := False;
        Attempts := 1;
        while (not Found) and (Attempts <= 100) do
        begin
          PActorByteTable(AIChosenBuildingTablePtr)^[Actor] := PPConstructionChoices(
            @MAP.AIQueues.BuildingChoiceBuckets)^^[Kind,
            Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[Kind, 0]) + 1];
          Found := True;
          Done := True;
          Inc(Attempts);
        end;
      end;
    1, 2, 3:
      begin
        PActorByteTable(AIChosenBuildingTablePtr)^[Actor] := PPConstructionChoices(
          @MAP.AIQueues.BuildingChoiceBuckets)^^[Kind,
          Random(PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[Kind, 0]) + 1];
        Done := True;
      end;
  end;
  SelectActorBuildingChoice := Done;
end;
{$F+}

{$F-}
{ TrySelectActorBuildCategory is defined inside its native parent ChooseActorBuildCategory. }
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150987 }
function ChooseActorBuildCategory(Actor: Byte): Boolean;
type
  TConstructionCoords = array[2..8] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  TBuildCategoryDecisionRegionView = packed record
    Pad0: array[0..2] of Byte;
    TileCountBalancePercent: Byte;
    Pad4: array[0..29] of Byte;
    CategoryDecisionLimit: LongInt;
    Pad26: array[0..39] of Byte;
    Category8Adjustment: LongInt;
    Pad52: array[0..39] of Byte;
    Category6Adjustment: LongInt;
    Pad7E: array[0..39] of Byte;
    Category9Adjustment: LongInt;
    PadAA: array[0..39] of Byte;
    Category7Adjustment, Category5Adjustment, Category4Adjustment, Category0Adjustment, Category1Adjustment,
      Category2Adjustment, Category3Adjustment: LongInt;
  end;
  PBuildCategoryDecisionRegionView = ^TBuildCategoryDecisionRegionView;
var
  Coord: TBuildCoordinate;
  Region: Word;
  Info: PBuildCategoryDecisionRegionView;
{ ADDRESS: MAIN 0x00150927 }
  function TrySelectActorBuildCategory(Extra, Limit: LongInt; Choice: ShortInt): Boolean;
  type
    TConstructionChoiceCosts = array[0..12] of LongInt;
    TConstructionPlayerCosts = array[2..8] of TConstructionChoiceCosts;
    PConstructionPlayerCosts = ^TConstructionPlayerCosts;
    PPConstructionPlayerCosts = ^PConstructionPlayerCosts;
  begin
    TrySelectActorBuildCategory := False;
    if PPConstructionPlayerCosts(@MAP.AICategoryCosts.Table)^^[Actor][Choice] + Extra <= Limit then
    begin
      PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := Byte(Choice);
      TrySelectActorBuildCategory := True;
    end;
  end;
begin
  Coord := PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor];
  Region := GFX.GetRegionIdAtCell(Coord.X, Coord.Y);
  if Region = 0 then
    ChooseActorBuildCategory := False
  else if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
  begin
    PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 0;
    ChooseActorBuildCategory := True;
  end
  else
  begin
    ChooseActorBuildCategory := True;
    Info := PBuildCategoryDecisionRegionView(SCHLUSS.FindRegionById(Region));
    with Info^ do
    begin
      if TrySelectActorBuildCategory(Category0Adjustment, CategoryDecisionLimit, 0) then Exit;
      if TrySelectActorBuildCategory(Category1Adjustment + Random(50), CategoryDecisionLimit * 3 div 5, 1) then Exit;
      if TrySelectActorBuildCategory(Category2Adjustment + Random(50), CategoryDecisionLimit * 3 div 5, 2) then Exit;
      if TrySelectActorBuildCategory(Category3Adjustment + Random(50), CategoryDecisionLimit * 3 div 5, 3) then Exit;
      if TrySelectActorBuildCategory(TileCountBalancePercent + Random(20), 51, 4) then Exit;
      if TrySelectActorBuildCategory(Category4Adjustment + Random(40), CategoryDecisionLimit * 3 div 5, 4) then Exit;
      if TrySelectActorBuildCategory(Category5Adjustment + Random(40), CategoryDecisionLimit * 3 div 5, 5) then Exit;
      if TrySelectActorBuildCategory(Category6Adjustment + Random(40), CategoryDecisionLimit * 3 div 5, 6) then Exit;
      if TrySelectActorBuildCategory(Category7Adjustment + Random(40), CategoryDecisionLimit * 3 div 5, 7) then Exit;
      if not TrySelectActorBuildCategory(Category9Adjustment + Random(40), CategoryDecisionLimit * 3 div 5, 9) then
        if not TrySelectActorBuildCategory(Category8Adjustment + Random(40), CategoryDecisionLimit * 3 div 5, 8) then
          PActorByteTable(AIChosenCategoryTablePtr)^[Actor] := 10;
    end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150cb6 }
function HasActorRoadCoverage(Value: Byte; RowOrigin, ColOrigin: Integer; RowSpan, ColSpan: Byte): Boolean;
var
  I, J: Integer;
  Ok: Boolean;
begin
  HasActorRoadCoverage := False;
  Ok := True;
  I := RowOrigin - 1;
  while (RowSpan + RowOrigin >= I) and Ok do
  begin
    Ok := False;
    J := ColOrigin - 3;
    while (ColSpan + ColOrigin - 1 + 3 >= J) and not Ok do
    begin
      if IsValidMapPoint(I, J) and (TerrainBaseKindMap^[I, J] >= 10) and (TerrainBaseKindMap^[I, J] <= 58)
        and (TileOwnerIdMap^[I, J] = Value) then
        Ok := True;
      Inc(J);
    end;
    Inc(I);
  end;
  if Ok then
    HasActorRoadCoverage := True
  else
  begin
    Ok := True;
    J := ColOrigin - 1;
    while (ColSpan + ColOrigin >= J) and Ok do
    begin
      Ok := False;
      I := RowOrigin - 3;
      while (RowSpan + RowOrigin - 1 + 3 >= I) and not Ok do
      begin
        if IsValidMapPoint(I, J) and (TerrainBaseKindMap^[I, J] >= 10) and (TerrainBaseKindMap^[I, J] <= 58)
          and (TileOwnerIdMap^[I, J] = Value) then
          Ok := True;
        Inc(I);
      end;
      Inc(J);
    end;
    if Ok then
      HasActorRoadCoverage := True;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150e30 }
function FindActorBuildSeedInRegion(Actor: Byte; var Coord: TBuildCoordinate): Boolean;
var
  Found: Boolean;
  Attempts, Region: Word;
  X, Y: Integer;
begin
  Found := False;
  Attempts := 0;
  X := Coord.X;
  Y := Coord.Y;
  Region := GetRegionIdAtCell(X, Y);
  while not Found and (Attempts < 100) do
  begin
    X := MinInt32(250, MaxInt32(0, Random(5) + (X - 1 - 1)));
    Y := MinInt32(250, MaxInt32(0, Random(5) + (Y - 1 - 1)));
    if LongInt(SmallInt(GetRegionIdAtCell(X, Y))) = LongInt(Region) then
    begin
      if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
      begin
        Found := True;
        Coord.X := X;
        Coord.Y := Y;
      end
      else if (TerrainBaseKindMap^[X, Y] >= 10) and (TerrainBaseKindMap^[X, Y] <= 58) then
      begin
        Found := True;
        Coord.X := X;
        Coord.Y := Y;
      end;
    end;
    Inc(Attempts);
  end;
  FindActorBuildSeedInRegion := Found;
end;
{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151309 }
function FindActorBuildSiteNearSeed(Actor: Byte; var Coord: TBuildCoordinate): Boolean;
const
  SearchSpan = 17;
  SearchRadius = 8;
type
  TBuildFootprintView = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TBuildFootprintTable = array[0..255] of TBuildFootprintView;
  PBuildFootprintTable = ^TBuildFootprintTable;
var
  SeedRegionId: Word;
  Kind: Byte;
  Attempts: Word;
  Found: Boolean;
  SeedX, SeedY, X, Y: Integer;

{ ADDRESS: MAIN 0x00151269 }
function IsValidActorBuildSite(X, Y: Integer): Boolean;

{ ADDRESS: MAIN 0x00150f67 }
function IsBuildFootprintTerrainClear: Boolean;
var
  I, J: Integer;
begin
  IsBuildFootprintTerrainClear := True;
  for I := X to PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width + X - 1 do
    for J := Y to PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height + Y - 1 do
      if not IsValidMapPoint(I, J) then
        IsBuildFootprintTerrainClear := False
      else if not (StructureTileKindMap^[I, J] in TerrainLikeStructureKinds) then
        IsBuildFootprintTerrainClear := False
      else if TerrainBaseKindMap^[I, J] >= 10 then
        IsBuildFootprintTerrainClear := False
      else if (Kind >= 88) and (Kind <= 107) then
      begin
        if GetMaxCellHeight(I, J) <> 1 then
          IsBuildFootprintTerrainClear := False
        else if GetMaxCellHeight(I, J) < 1 then
          IsBuildFootprintTerrainClear := False;
      end;
end;

{ ADDRESS: MAIN 0x001511f7 }
function MeetsActorBuildSiteRules: Boolean;
type
  TConstructionRule = packed record
    Pad0: array[0..9] of Byte;
    Tag: Integer;
    PadC: array[0..7] of Byte;
  end;
  TConstructionRules = array[0..255] of TConstructionRule;
  PConstructionRules = ^TConstructionRules;

{ ADDRESS: MAIN 0x00151098 }
function HasNearbyActorTag01Tile: Boolean;
var
  I, J: Integer;
  Found: Boolean;
begin
  HasNearbyActorTag01Tile := False;
  Found := False;
  I := X - 1 - 1;
  while (PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width + X - 1 + 2 >= I) and not Found do
  begin
    J := Y - 1 - 1;
    while (PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height + Y - 1 + 2 >= J) and not Found do
    begin
      if IsValidMapPoint(I, J) and not (StructureTileKindMap^[I, J] in TerrainLikeStructureKinds) and
        (TileOwnerIdMap^[I, J] = Actor) and
        ((PConstructionRules(BuildingAttributesPtr)^[StructureTileKindMap^[I, J]].Tag = 0) or
         (PConstructionRules(BuildingAttributesPtr)^[StructureTileKindMap^[I, J]].Tag = 1)) then
      begin
        HasNearbyActorTag01Tile := True;
        Found := True;
      end;
      Inc(J);
    end;
    Inc(I);
  end;
end;

begin
  MeetsActorBuildSiteRules := True;
  case PActorByteTable(AIChosenCategoryTablePtr)^[Actor] of
    10:
      if GetCoarseMapValue(X, Y) < 180 then
        MeetsActorBuildSiteRules := False;
  end;
  case PConstructionRules(BuildingAttributesPtr)^[Kind].Tag of
    11, 9:
      begin
        if HasNearbyActorTag01Tile then
          MeetsActorBuildSiteRules := False;
      end;
  end;
end;


begin
  IsValidActorBuildSite := False;
  if LongInt(SmallInt(GetRegionIdAtCell(X, Y))) = LongInt(SeedRegionId) then
  begin
    if IsBuildFootprintTerrainClear then
    begin
      if PActorByteTable(AIBuildBeforeCoverageFlags)^[Actor] <> 0 then
        IsValidActorBuildSite := True
      else if HasActorRoadCoverage(Actor, X, Y,
        Byte(PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width),
        Byte(PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height)) then
      begin
        if MeetsActorBuildSiteRules then
          IsValidActorBuildSite := True;
      end;
    end;
  end;
end;

begin
  Kind := PActorByteTable(AIChosenBuildingTablePtr)^[Actor];
  Attempts := 0;
  Found := False;
  SeedX := Coord.X;
  SeedY := Coord.Y;
  SeedRegionId := GetRegionIdAtCell(SeedX, SeedY);
  if SeedRegionId <> 0 then
    while not Found and (Attempts <= 50) do
    begin
      X := Random(SearchSpan) + (SeedX - SearchRadius - PBuildFootprintTable(
        TileRenderDefinitionsPtr)^[Kind].Width + 1);
      Y := Random(SearchSpan) + (SeedY - SearchRadius - PBuildFootprintTable(
        TileRenderDefinitionsPtr)^[Kind].Height + 1);
      if IsValidActorBuildSite(X, Y) then
      begin
        Found := True;
        Coord.X := X;
        Coord.Y := Y;
      end;
      Inc(Attempts);
    end;
  FindActorBuildSiteNearSeed := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001513f6 }
function PrepareActorBuildSearchSeed(ActorIndex: Byte): Boolean;
type
  TActorBuildCoordinates = array[2..2] of TBuildCoordinate;
  PActorBuildCoordinates = ^TActorBuildCoordinates;
  PPActorBuildCoordinates = ^PActorBuildCoordinates;
var
  SearchSeed: TBuildCoordinate;
  Found: Boolean;
begin
  { shortcut: unchecked one-row view until the coordinate table allocation extent is established. }
  SearchSeed := PPActorBuildCoordinates(@MAP.AIConstruction.CandidatePoints)^^[ActorIndex];
  Found := FindActorBuildSeedInRegion(ActorIndex, SearchSeed);
  if Found then
    PPActorBuildCoordinates(@MAP.AIConstruction.SearchSeedPoints)^^[ActorIndex] := SearchSeed;
  PrepareActorBuildSearchSeed := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151454 }
function FindActorBuildingPlacement(ActorIndex: Byte): Boolean;
type
  TActorBuildCoordinates = array[2..2] of TBuildCoordinate;
  PActorBuildCoordinates = ^TActorBuildCoordinates;
  PPActorBuildCoordinates = ^PActorBuildCoordinates;
var
  BuildSite: TBuildCoordinate;
  Found: Boolean;
begin
  { shortcut: unchecked one-row view until the coordinate table allocation extent is established. }
  BuildSite := PPActorBuildCoordinates(@MAP.AIConstruction.SearchSeedPoints)^^[ActorIndex];
  Found := FindActorBuildSiteNearSeed(ActorIndex, BuildSite);
  if Found then
    PPActorBuildCoordinates(@MAP.AIConstruction.CandidatePoints)^^[ActorIndex] := BuildSite;
  FindActorBuildingPlacement := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001514b2 }
procedure QueueBuildRouteStartsAroundFootprint(Kind: Byte; Coord: TBuildCoordinate; Actor: Byte);
type
  TBuildFootprintView = packed record
    Pad: array[0..5] of Byte;
    Width, Height: Integer;
    Tail: array[0..5] of Byte;
  end;
  TBuildFootprintTable = array[0..255] of TBuildFootprintView;
  PBuildFootprintTable = ^TBuildFootprintTable;
  TFootprintRouteQueueRows = array[2..2] of GFX.TCoordinateQueuePointers;
  PFootprintRouteQueueRows = ^TFootprintRouteQueueRows;
  PPFootprintRouteQueueRows = ^PFootprintRouteQueueRows;
  TConstructionTileSets = packed record
    Pad: array[0..77] of Byte;
    Occupied: UIBASE.TByteSet;
  end;
var
  MaxY, MaxX, TileY, TileX: Integer;
  TileSets: TConstructionTileSets absolute DATEN.PadData1200_018A;
begin
  GFX.ClearCoordinateQueue(@PPFootprintRouteQueueRows(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
  MaxX := PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width + Coord.X - 1;
  MaxY := PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height + Coord.Y - 1;
  for TileX := Coord.X - 2 to MaxX + 2 do
    for TileY := Coord.Y - 2 to MaxY + 2 do
      if (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) and
        (TerrainSlopeKindMap^[TileX, TileY] in TileSets.Occupied) and (GFX.GetMinCellHeight(TileX, TileY) > 0) then
      begin
        GFX.AppendCoordinateQueueEntry(GFX.PCoordinateQueue(@PPFootprintRouteQueueRows(
          @MAP.AIQueues.FootprintRouteQueues)^^[Actor]),
    TileY, TileX, 0);
        GFX.AppendCoordinateQueueEntry(GFX.PCoordinateQueue(@PPFootprintRouteQueueRows(
          @MAP.AIQueues.FootprintRouteQueues)^^[Actor]),
    TileY, TileX, 1);
        GFX.AppendCoordinateQueueEntry(GFX.PCoordinateQueue(@PPFootprintRouteQueueRows(
          @MAP.AIQueues.FootprintRouteQueues)^^[Actor]),
    TileY, TileX, 2);
        GFX.AppendCoordinateQueueEntry(GFX.PCoordinateQueue(@PPFootprintRouteQueueRows(
          @MAP.AIQueues.FootprintRouteQueues)^^[Actor]),
    TileY, TileX, 3);
      end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015163b }
function TryActorConstruction(Actor: Byte): Word;
type
  TConstructionCoords = array[2..2] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
var
  Cost: LongInt;
  Code: Word;
begin
  Code := GFX.ValidateTilePlacement(PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor].X,
    PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor].Y, PActorByteTable(AIChosenBuildingTablePtr)
      ^[Actor], Actor,
      Cost);
  if Code = 14 then
    Code := 0;
  if Code = 0 then
  begin
    WORLDOBJ.PlaceConstruction(LongInt(PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor]),
      PActorByteTable(AIChosenBuildingTablePtr)^[Actor],Actor,PActorByteTable(AIChosenCategoryTablePtr)^[Actor],Cost);
    if (PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0) and (PActorByteTable(AIChosenCategoryTablePtr)^[Actor] = 0) then
      QueueBuildRouteStartsAroundFootprint(PActorByteTable(AIChosenBuildingTablePtr)^[Actor],
        PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor], Actor);
  end;
  TryActorConstruction := Code;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015173b }
function StepActorFootprintLeveling(Actor: Byte): Boolean;
type
  TActorFootprintLevelingState = packed record
    Pad0: array[0..1] of Byte;
    WaitTicks, RedevelopmentTicks, LevelingPhases: array[1..8] of Word;
    TargetHeights, SampledTileOwners: array[1..8] of Byte;
  end;
  TConstructionCoords = array[2..8] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  TBuildFootprintView = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    Tail: array[0..5] of Byte;
  end;
  TBuildFootprintTable = array[0..255] of TBuildFootprintView;
  PBuildFootprintTable = ^TBuildFootprintTable;
  TBuildingLevelModeView = packed record
    Pad0: array[0..13] of Byte;
    LevelMode: Word;
    Tail: array[0..3] of Byte;
  end;
  TBuildingLevelModes = array[0..255] of TBuildingLevelModeView;
  PBuildingLevelModes = ^TBuildingLevelModes;
const
  SelectLevelHeight = 0;
  LevelFootprint = 1;
var
  Cost: LongInt;
  FootprintOrigin: TBuildCoordinate;
  Kind, LowestHeight, HighestHeight, TargetHeight: Byte;
  TileX, TileY: Integer;
  Done: Boolean;
  Spare: Byte;
  Code: Word;
  RowCount, ColCount, Cols, Rows: Integer;
  LevelingState: TActorFootprintLevelingState absolute MAP.AIWaitTicks;
begin
  if LevelingState.LevelingPhases[Actor] = SelectLevelHeight then
  begin
    FootprintOrigin := PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor];
    Kind := PActorByteTable(AIChosenBuildingTablePtr)^[Actor];
    LowestHeight := DATEN.LevelingMinHeightSeedBytes[0];
    HighestHeight := 0;
    for TileX := FootprintOrigin.X - 1 to PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind]
      .Width + FootprintOrigin.X - 1 do
      for TileY := FootprintOrigin.Y - 1 to PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind]
        .Height + FootprintOrigin.Y - 1 do
      begin
        LowestHeight := GFX.MinInt32(LowestHeight, TerrainHeightMap^[TileX, TileY]);
        HighestHeight := GFX.MaxInt32(HighestHeight, TerrainHeightMap^[TileX, TileY]);
      end;
    TargetHeight := (HighestHeight + LowestHeight) div 2;
    if (TargetHeight > 0) and (TargetHeight < 10) and
      (((PBuildingLevelModes(BuildingAttributesPtr)^[Kind].LevelMode = 0) and (TargetHeight <= 2)) or
       ((PBuildingLevelModes(BuildingAttributesPtr)^[Kind].LevelMode = 1) and (TargetHeight >= 3)) or
       (PBuildingLevelModes(BuildingAttributesPtr)^[Kind].LevelMode = 2)) then
    begin
      LevelingState.TargetHeights[Actor] := TargetHeight;
      LevelingState.LevelingPhases[Actor] := LevelFootprint;
      StepActorFootprintLeveling := False;
    end
    else
    begin
      LevelingState.LevelingPhases[Actor] := SelectLevelHeight;
      StepActorFootprintLeveling := True;
    end;
  end
  else if LevelingState.LevelingPhases[Actor] = LevelFootprint then
  begin
    Cost := 0;
    FootprintOrigin := PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor];
    Kind := PActorByteTable(AIChosenBuildingTablePtr)^[Actor];
    Done := False;
    Code := 0;
    ColCount := 1;
    Cols := PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width + 1;
    TileX := Random(Cols);
    while (ColCount <= Cols) and (not Done) do
    begin
      RowCount := 1;
      Rows := PBuildFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height + 1;
      TileY := Random(Rows);
      while (RowCount <= Rows) and (not Done) do
      begin
        if (TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <> 0) and
          (TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <> Actor) then
        begin
          LevelingState.SampledTileOwners[Actor] := TileOwnerIdMap^[TileX + FootprintOrigin.X - 1, TileY +
            FootprintOrigin.Y - 1];
          Done := True;
          Code := 1;
        end
        else if TerrainHeightMap^[TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1] <>
          GFX.MinInt32(10, LevelingState.TargetHeights[Actor]) then
        begin
          Code := MAP.StepVertexTowardHeightWithCost(TileX + FootprintOrigin.X - 1, TileY + FootprintOrigin.Y - 1,
            GFX.MinInt32(10, LevelingState.TargetHeights[Actor]), Actor, Cost);
          Done := True;
        end;
        Inc(RowCount);
        TileY := (TileY + 17) mod Rows;
      end;
      Inc(ColCount);
      TileX := (TileX + 17) mod Cols;
    end;
    if (not Done) or (Code <> 0) then
    begin
      StepActorFootprintLeveling := True;
      LevelingState.LevelingPhases[Actor] := SelectLevelHeight;
    end
    else StepActorFootprintLeveling := False;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151b0a }
function ExtendActorBuildRoute(Actor: Byte): Boolean;
type
  TConstructionCoords = array[2..8] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  TConstructionQueues = array[2..8] of GFX.TCoordinateQueue;
  PConstructionQueues = ^TConstructionQueues;
  PPConstructionQueues = ^PConstructionQueues;
  PPointerSlot = ^Pointer;
var
  Ok: Boolean;
  OldCoord, Trial, OutputCoord: TBuildCoordinate;
  Direction: Byte;
begin
  OldCoord := PPConstructionCoords(@MAP.AIConstruction.RouteStartPoints)^^[Actor];
  Direction := PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor];
  Trial := OldCoord;
  if not TryOffsetBuildCoordinate(Trial, 5, Direction) then
    Ok := False
  else
  begin
    Ok := WORLDOBJ.TryPlaceConstructionLine(OldCoord.Y,OldCoord.X,Trial.Y,Trial.X,
      WORLDOBJ.TConstructionPoint(OutputCoord),Actor);
    if Ok then
    begin
      Trial.X := OutputCoord.X;
      Trial.Y := OutputCoord.Y;
      PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor] := Trial;
      if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
      begin
        GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
          OldCoord.Y, OldCoord.X, (Integer(Direction) + 2) mod 4);
        GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],Trial.Y,
          Trial.X,Direction);
        if GFX.GetMaxCellHeight(Trial.X, Trial.Y) = GFX.GetMinCellHeight(Trial.X, Trial.Y) then
        begin
          GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            Trial.Y, Trial.X, (Integer(Direction) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            Trial.Y, Trial.X, (Integer(Direction) + 3) mod 4);
        end;
        if GFX.GetMaxCellHeight(OldCoord.X, OldCoord.Y) = GFX.GetMinCellHeight(OldCoord.X, OldCoord.Y) then
        begin
          GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            OldCoord.Y, OldCoord.X, (Integer(Direction) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            OldCoord.Y, OldCoord.X, (Integer(Direction) + 3) mod 4);
        end;
      end
      else
      begin
        GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],Trial.Y,
          Trial.X,Direction);
        if ((GFX.AbsDifference32(Trial.X, OldCoord.X) >= 2) or
          (GFX.AbsDifference32(Trial.Y, OldCoord.Y) >= 2)) and
          (GFX.GetMaxCellHeight(Trial.X, Trial.Y) = GFX.GetMinCellHeight(Trial.X, Trial.Y)) then
        begin
          GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            Trial.Y, Trial.X, (Integer(Direction) + 1) mod 4);
          GFX.AppendCoordinateQueueEntry(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],
            Trial.Y, Trial.X, (Integer(Direction) + 3) mod 4);
        end;
      end;
    end;
  end;
  ExtendActorBuildRoute := Ok;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151ded }
function SelectQueuedBuildCandidate(Actor: Byte): Boolean;
type
  TConstructionCoords = array[2..2] of GFX.TMapPoint;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  TConstructionQueues = array[2..2] of GFX.TCoordinateQueue;
  PConstructionQueues = ^TConstructionQueues;
  PPConstructionQueues = ^PConstructionQueues;
var
  Count, Choice: Byte;
begin
  if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
  begin
    Count := GFX.GetCoordinateQueueCount(GFX.PCoordinateQueuePointers(@PPConstructionQueues(
    @MAP.AIQueues.FootprintRouteQueues)^^[Actor]));
    if Count > 0 then
    begin
      Choice := Random(Count) + 1;
      PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor] :=
        GFX.GetCoordinateQueueEntry(PPConstructionQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor],Choice,
          PPConstructionCoords(@MAP.AIConstruction.RouteStartPoints)^^[Actor]);
      GFX.RemoveCoordinateQueueEntry(PPConstructionQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor],Choice);
      SelectQueuedBuildCandidate := True;
    end
    else
      SelectQueuedBuildCandidate := False;
  end
  else
  begin
    Count := GFX.GetCoordinateQueueCount(GFX.PCoordinateQueuePointers(@PPConstructionQueues(
    @MAP.AIQueues.RouteCandidateQueues)^^[Actor]));
    if Count > 0 then
    begin
      Choice := Random(Count) + 1;
      PActorByteTable(MAP.AIConstruction.RouteStartDirections)^[Actor] :=
        GFX.GetCoordinateQueueEntry(PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],Choice,
          PPConstructionCoords(@MAP.AIConstruction.RouteStartPoints)^^[Actor]);
      GFX.RemoveCoordinateQueueEntry(PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor],Choice);
      SelectQueuedBuildCandidate := True;
    end
    else
      SelectQueuedBuildCandidate := False;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151f44 }
function TryPrepareQueuedBuildPosition(Actor: Byte): Boolean;
type
  TConstructionCoords = array[2..2] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  PActorByteTableSlot = ^PActorByteTable;
var
  Found, Empty: Boolean;
  Attempts: LongInt;
  Coord: TBuildCoordinate;
  Direction, Code: Byte;
begin
  Found := False;
  Empty := False;
  Attempts := 1;
  while (Attempts <= 10) and not Found and not Empty do
  begin
    if SelectQueuedBuildCandidate(Actor) then
    begin
      Coord := PPConstructionCoords(@MAP.AIConstruction.RouteStartPoints)^^[Actor];
      Direction := PActorByteTableSlot(@MAP.AIConstruction.RouteStartDirections)^^[Actor];
      if PActorByteTable(AIInitialRouteFlags)^[Actor] <> 0 then
        MAP.TryLevelTerrainEdge(Coord.Y, Coord.X, Direction, Actor);
      if TryOffsetBuildCoordinate(Coord, 1, Direction) then
      begin
        Code := ClassifyBuildRouteTile(Coord.Y, Coord.X);
        if Code = 0 then
          Found := True
        else if Code <> 5 then
          Inc(Attempts)
        else if MAP.TryLevelTerrainEdge(Coord.Y, Coord.X, Direction, Actor) <> 0 then
          Found := True
        else
          Inc(Attempts);
      end
      else
        Inc(Attempts);
    end
    else
      Empty := True;
  end;
  TryPrepareQueuedBuildPosition := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152060 }
function TryFindActorRoadBuildPoint(Actor: Byte): Boolean;
var
  Ok: Boolean;
begin
  Ok := TryPrepareQueuedBuildPosition(Actor);
  TryFindActorRoadBuildPoint := Ok;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015207b }
function FindActorStartingIsland(Actor: Byte): Boolean;
const
  MinimumIslandTiles = 200;
  IslandSearchLimit = 100;
type
  TConstructionCoords = array[2..2] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  PIslandRegionView = ^TIslandRegionView;
  { Read-only minimum layout from the getter's key and next pointer. }
  TIslandRegionView = packed record
    RegionKey: Integer;
    Pad2: array[0..847] of Byte;
    TileCount: Word;
    Pad354: array[0..11] of Byte;
    Next: Pointer;
  end;
var
  Coord: TBuildCoordinate;
  Attempts: Word;
  RegionInfo: PIslandRegionView;
  Region: Word;
begin
  Coord := PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor];
  Attempts := 0;
  Region := GFX.GetRegionIdAtCell(Coord.X, Coord.Y);
  RegionInfo := PIslandRegionView(SCHLUSS.FindRegionById(Region));
  while ((Region = 0) or (RegionInfo^.TileCount < MinimumIslandTiles)) and (Attempts < IslandSearchLimit) do
  begin
    Inc(Attempts);
    case Random(4) of
      0: Coord.X := GFX.MinInt32(250, Coord.X + Random(20));
      1: Coord.X := GFX.MaxInt32(0, Coord.X - Random(20));
      2: Coord.Y := GFX.MinInt32(250, Coord.Y + Random(20));
      3: Coord.Y := GFX.MaxInt32(0, Coord.Y - Random(20));
    end;
    Region := GFX.GetRegionIdAtCell(Coord.X, Coord.Y);
    RegionInfo := PIslandRegionView(SCHLUSS.FindRegionById(Region));
  end;
  if Attempts >= IslandSearchLimit then
    FindActorStartingIsland := False
  else
  begin
    FindActorStartingIsland := True;
    PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor] := Coord;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001521de }
function FindDifferentIslandForActor(Actor: Byte): Boolean;
const
  MinimumIslandTiles = 200;
  IslandSearchLimit = 50;
type
  TConstructionCoords = array[2..2] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionCoords;
  PPConstructionCoords = ^PConstructionCoords;
  PIslandRegionView = ^TIslandRegionView;
  { Read-only minimum layout from the getter's key and next pointer. }
  TIslandRegionView = packed record
    RegionKey: Integer;
    Pad2: array[0..847] of Byte;
    TileCount: Word;
    Pad354: array[0..11] of Byte;
    Next: Pointer;
  end;
var
  Coord: TBuildCoordinate;
  Region: Word;
  Attempts: Word;
  RegionInfo: PIslandRegionView;
begin
  Coord := PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor];
  Region := GFX.GetRegionIdAtCell(Coord.X, Coord.Y);
  RegionInfo := PIslandRegionView(SCHLUSS.FindRegionById(Region));
  Attempts := 0;
  while ((GFX.GetRegionIdAtCell(Coord.X, Coord.Y) = 0) or
    (Region = SmallInt(GFX.GetRegionIdAtCell(Coord.X, Coord.Y))) or
    (RegionInfo^.TileCount < MinimumIslandTiles)) and (Attempts < IslandSearchLimit) do
  begin
    Inc(Attempts);
    case Random(4) of
      0: Coord.X := GFX.MinInt32(250, Coord.X + Random(15));
      1: Coord.X := GFX.MaxInt32(0, Coord.X - Random(15));
      2: Coord.Y := GFX.MinInt32(250, Coord.Y + Random(15));
      3: Coord.Y := GFX.MaxInt32(0, Coord.Y - Random(15));
    end;
  end;
  if Attempts >= IslandSearchLimit then
    FindDifferentIslandForActor := False
  else
  begin
    FindDifferentIslandForActor := True;
    PPConstructionCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor] := Coord;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152463 }
procedure AdvanceActorBuildingState(Actor: Byte);
const
  M11 = 'WLBNichtstun';
  M9 = 'WLBStartInselsuchen';
  M8 = 'WLBInselwechseln';
  M0 = 'WLBGebaeudeartauswaehlen';
  M1 = 'WLBGebaeudewaehlen';
  M2 = 'WLBGebaeudeBauPunktsuchen';
  M3 = 'WLBGebaeudeBauPunktsuchen2';
  M4 = 'WLBGebaeudebauen';
  M5 = 'WLBBauplatzebenmachen';
  M6 = 'WLBBauplatzhoeheausgleichen';
  M7 = 'WLBStrassebauen';
  M10 = 'WLBStrassenBauPunktsuchen';
var
  ConstructionResult: Integer;
begin
  if PConstructionGuard(ActorStatusPtr)^[Actor] <> 0 then Exit;
  case ShortInt(PActorByteTable(AIBuildStateTablePtr)^[Actor]) of
    11:
      AIBuildStateText := M11;
    9:
      begin
        AIBuildStateText := M9;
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
        AIBuildStateText := M8;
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
        AIBuildStateText := M0;
        ChooseActorBuildCategory(Actor);
        PActorByteTable(AIBuildStateTablePtr)^[Actor] := 1;
      end;
    1:
      begin
        AIBuildStateText := M1;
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
        AIBuildStateText := M2;
        Inc(PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].SeedAttempts);
        if PActorBuildStepCounters(AIBuildStepStateTablePtr)^[Actor].SeedAttempts >
          MinInt32(8,
            PBuildSearchBudgetTable(TileRenderDefinitionsPtr)^[PActorByteTable(
            AIChosenBuildingTablePtr)^[Actor]].SearchBudgetFactor) * 4
    then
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
        AIBuildStateText := M3;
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
        AIBuildStateText := M4;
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
            20: PActorByteTable(AIBuildStateTablePtr)^[Actor] := 5;
            12: PActorByteTable(AIBuildStateTablePtr)^[Actor] := 6;
          else
            PActorByteTable(AIBuildStateTablePtr)^[Actor] := 2;
          end;
      end;
    5:
      begin
        AIBuildStateText := M5;
        if StepActorFootprintLeveling(Actor) then
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 4;
      end;
    6:
      begin
        AIBuildStateText := M6;
        if StepActorFootprintLeveling(Actor) then
          PActorByteTable(AIBuildStateTablePtr)^[Actor] := 4;
      end;
    7:
      begin
        AIBuildStateText := M7;
        if DragPreviewActiveFlag = 0 then
        begin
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
      end;
    10:
      begin
        AIBuildStateText := M10;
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152a60 }
procedure BalanceActorLoans(ActorIndex: Byte);
type
  TLoanRequestFlags = array[1..8] of Byte;
  TConstructionCharge = packed record
    Pad0: array[0..7] of Byte;
    case Byte of
      0: (Value: LongInt);
      1: (Words: TBuildCoordinate);
  end;
var
  Charge: TConstructionCharge absolute MAP.FinanceParametersStorage;
  LoanRequestFlags: TLoanRequestFlags absolute MAP.ActorLoanRequestFlags;
begin
  while (GetActorBalance(ActorIndex) < 0) and (LoanRequestFlags[ActorIndex] = 0) do
    TryTakeActorLoan(Charge.Value, ActorIndex);
  while (GetActorBalance(ActorIndex) > Charge.Value) and
    (WORLDOBJ.GetActorLoanBalance(ActorIndex) >= Charge.Value) do
    TryRepayActorLoan(Charge.Value, ActorIndex);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152ade }
function FindLowestEligibleBuildingPercent(var X: TBuildCoordinate; Actor: Byte): Boolean;
type
  PConstructionFirst = ^TConstructionFirst;
  TConstructionFirst = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    Coord: TBuildCoordinate;
    Pad7: Byte;
    Next: PConstructionFirst;
    PadC: array[0..3] of Byte;
    Weight: Integer;
    Value: LongInt;
  end;
  PConstructionSecond = ^TConstructionSecond;
  TConstructionSecond = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    Coord: TBuildCoordinate;
    Pad7: Byte;
    Next: PConstructionSecond;
    PadC: array[0..8] of Byte;
    Percent: Byte;
    Value: LongInt;
  end;
  TConstructionCost = packed record
    Pad0: array[0..3] of Byte;
    Limit: LongInt;
    Pad8: array[0..7] of Byte;
  end;
  TConstructionCosts = array[0..255] of TConstructionCost;
  PConstructionCosts = ^TConstructionCosts;
  TConstructionRule = packed record
    Pad0: array[0..5] of Byte;
    Capacity: Integer;
    Pad8: array[0..3] of Byte;
    Mode: Word;
    PadE: array[0..5] of Byte;
  end;
  TConstructionRules = array[0..255] of TConstructionRule;
  PConstructionRules = ^TConstructionRules;
  PPConstructionFirst = ^PConstructionFirst;
  PPConstructionSecond = ^PConstructionSecond;
var
  Best: Integer;
  First: PConstructionFirst;
  Second: PConstructionSecond;
begin
  Best := 100;
  First := PPConstructionFirst(@MAP.FirstRegionChildHeadOffset)^;
  while First <> nil do
  begin
    with First^ do
      if TileOwnerIdMap^[Coord.X, Coord.Y] = Actor then
        if PConstructionCosts(BuildingPricesPtr)^[Kind].Limit > Weight * Value then
          if Weight * 100 div PConstructionRules(BuildingAttributesPtr)^[Kind].Capacity < Best then
          begin
            X := Coord;
            Best := Weight * 100 div PConstructionRules(BuildingAttributesPtr)^[Kind].Capacity;
          end;
    First := First^.Next;
  end;
  Second := PPConstructionSecond(@MAP.SecondRegionChildHeadOffset)^;
  while Second <> nil do
  begin
    with Second^ do
      if TileOwnerIdMap^[Coord.X, Coord.Y] = Actor then
        if PConstructionCosts(BuildingPricesPtr)^[Kind].Limit > Percent * Value div 100 then
          if Percent < Best then
            if PConstructionRules(BuildingAttributesPtr)^[Kind].Mode <> 1 then
            begin
              X := Coord;
              Best := Percent;
            end;
    Second := Second^.Next;
  end;
  FindLowestEligibleBuildingPercent := Best < 100;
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
  TActorFlags = array[1..8] of Byte;
const
  Msg2 = 'WLTNaechstenSchrittueberlegen';
  Msg5 = 'WLTGebaeudeabreissen';
  Msg4 = 'WLTAbwarten';
  Msg3 = 'WLTGebaeudeverkaufen';
var
  BuildingOrigin: TMapPoint;
  Hold: LongInt;
  LoanRequestFlags: TActorFlags absolute MAP.ActorLoanRequestFlags;
  DemolitionTarget: TDemolitionCoordinateView;
  BuildingKind: Byte;
begin
  if PConstructionGuard(ActorStatusPtr)^[Actor] <> 0 then Exit;
  case ShortInt(PActorByteTable(AITaskStateTablePtr)^[Actor]) of
    0:
      AdvanceActorBuildingState(Actor);
    1:
      AdvanceActorBuildingState(Actor);
    2:
      begin
        AIBuildStateText := Msg2;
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
        AIBuildStateText := Msg5;
        Inc(AIRedevelopmentTicks[Actor]);
        if AIRedevelopmentTicks[Actor] > 1 then
        begin
          AIRedevelopmentTicks[Actor] := 0;
          if FindLowestEligibleBuildingPercent(DemolitionTarget.Coordinate, Actor) then
          begin
            if Random(100) < 20 then
            begin
              NormalizeMapPoint(MAP.PLongIntValue(@DemolitionTarget.Coordinate.X)^, BuildingOrigin);
              BuildingKind := StructureTileKindMap^[BuildingOrigin.X, BuildingOrigin.Y];
              if BuildingKind <> 255 then
              begin
                if PBuildingEventPriceTable(BuildingPricesPtr)^[BuildingKind].BasePrice <= 10 then
                  ArmTimedEvent(9, Actor, 0, PBuildingEventPriceTable(BuildingPricesPtr)
                    ^[BuildingKind].RevenueRate * 2, 0, BuildingOrigin.Y,
                    BuildingOrigin.X)
                else
                  ArmTimedEvent(9, Actor, 0, PBuildingEventPriceTable(BuildingPricesPtr)^[BuildingKind].BasePrice div 4, 0,
                    BuildingOrigin.Y, BuildingOrigin.X);
              end;
            end
            else
            begin
              ClearTileActorsAndSpawnKind37(DemolitionTarget.Coordinate.Y, DemolitionTarget.Coordinate.X);
              DemolishTileOrBuilding(DemolitionTarget.PackedCoordinate, Actor);
              ClearInitialObjectKinds(DemolitionTarget.Coordinate.Y, DemolitionTarget.Coordinate.X);
            end;
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
          end
          else
            PActorByteTable(AITaskStateTablePtr)^[Actor] := 4;
        end;
      end;
    4:
      begin
        AIBuildStateText := Msg4;
        Inc(AIWaitTicks[Actor]);
        if AIWaitTicks[Actor] > 10 then
        begin
          AIWaitTicks[Actor] := 0;
          PActorByteTable(AITaskStateTablePtr)^[Actor] := 2;
        end;
      end;
    3:
      AIBuildStateText := Msg3;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x0015302e }
procedure StepNextActorTask;
type
  PLongIntValue = ^LongInt;
var
  B: Word;
  LowB: Byte absolute B;
begin
  AIBuildStateText := 'Gar nix';
  LowB := 0;
  Inc(MAP.AIConstruction.TaskIteration);
  if DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] > 0 then
    AdvanceActorTaskState(MAP.AIConstruction.TaskIteration mod DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 2);
end;

{ ADDRESS: MAIN 0x00153080 }
procedure WriteBuildState(var StateFile: File);
{$I-}
type
  TPlayerCoordinateQueues = array[2..8] of GFX.TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  PPPlayerCoordinateQueues = ^PPlayerCoordinateQueues;
  PPointerSlot = ^Pointer;
  TConstructionChoices = array[0..12, 0..40] of Byte;
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  TBuildingRuleRows = array[0..12, 0..6] of Byte;
  TActorBuildSaveView = packed record
    Pad0: array[0..1] of Byte;
    WaitTickBytes, RedevelopmentTickBytes, LevelingPhaseBytes: array[0..15] of Byte;
    TargetHeightBytes, SampledTileOwnerBytes: array[0..7] of Byte;
  end;
var
  Actor: Byte;
  Fixed: TActorBuildSaveView absolute MAP.AIWaitTicks;
begin
  BlockWrite(StateFile, Fixed.WaitTickBytes, SizeOf(Fixed.WaitTickBytes));
  BlockWrite(StateFile, Fixed.RedevelopmentTickBytes, SizeOf(Fixed.RedevelopmentTickBytes));
  BlockWrite(StateFile, Fixed.LevelingPhaseBytes, SizeOf(Fixed.LevelingPhaseBytes));
  BlockWrite(StateFile, Fixed.TargetHeightBytes, SizeOf(Fixed.TargetHeightBytes));
  BlockWrite(StateFile, Fixed.SampledTileOwnerBytes, SizeOf(Fixed.SampledTileOwnerBytes));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.CandidatePoints)^^, SizeOf(TConstructionActorPoints));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.SearchSeedPoints)^^, SizeOf(TConstructionActorPoints));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.RouteStartPoints)^^, SizeOf(TConstructionActorPoints));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.RouteStartDirections)^^, SizeOf(TConstructionActorBytes));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[0])^^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[1])^^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[2])^^, SizeOf(TConstructionActorWords));
  BlockWrite(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[3])^^, SizeOf(TConstructionActorWords));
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
  BlockWrite(StateFile, PPointerSlot(@MAP.AIQueues.BuildingChoiceBuckets)^^, SizeOf(TConstructionChoices));
  BlockWrite(StateFile, AIBuildingRulesTablePtr^, SizeOf(TBuildingRuleRows));
  BlockWrite(StateFile, AIBuildStateText, SizeOf(String));
end;
{$I+}

{ ADDRESS: MAIN 0x001532ec }
procedure ReadBuildState(var StateFile: File);
{$I-}
type
  TPlayerCoordinateQueues = array[2..8] of GFX.TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  PPPlayerCoordinateQueues = ^PPlayerCoordinateQueues;
  PPointerSlot = ^Pointer;
  TConstructionChoices = array[0..12, 0..40] of Byte;
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  TBuildingRuleRows = array[0..12, 0..6] of Byte;
  TActorBuildSaveView = packed record
    Pad0: array[0..1] of Byte;
    WaitTickBytes, RedevelopmentTickBytes, LevelingPhaseBytes: array[0..15] of Byte;
    TargetHeightBytes, SampledTileOwnerBytes: array[0..7] of Byte;
  end;
var
  Actor: Byte;
  Fixed: TActorBuildSaveView absolute MAP.AIWaitTicks;
begin
  BlockRead(StateFile, Fixed.WaitTickBytes, SizeOf(Fixed.WaitTickBytes));
  BlockRead(StateFile, Fixed.RedevelopmentTickBytes, SizeOf(Fixed.RedevelopmentTickBytes));
  BlockRead(StateFile, Fixed.LevelingPhaseBytes, SizeOf(Fixed.LevelingPhaseBytes));
  BlockRead(StateFile, Fixed.TargetHeightBytes, SizeOf(Fixed.TargetHeightBytes));
  BlockRead(StateFile, Fixed.SampledTileOwnerBytes, SizeOf(Fixed.SampledTileOwnerBytes));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.CandidatePoints)^^, SizeOf(TConstructionActorPoints));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.SearchSeedPoints)^^, SizeOf(TConstructionActorPoints));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.RouteStartPoints)^^, SizeOf(TConstructionActorPoints));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.RouteStartDirections)^^, SizeOf(TConstructionActorBytes));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[0])^^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[1])^^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[2])^^, SizeOf(TConstructionActorWords));
  BlockRead(StateFile, PPointerSlot(@MAP.AIConstruction.UnresolvedActorWordTables[3])^^, SizeOf(TConstructionActorWords));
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
  BlockRead(StateFile, PPointerSlot(@MAP.AIQueues.BuildingChoiceBuckets)^^, SizeOf(TConstructionChoices));
  BlockRead(StateFile, AIBuildingRulesTablePtr^, SizeOf(TBuildingRuleRows));
  BlockRead(StateFile, AIBuildStateText, SizeOf(String));
end;
{$I+}

{ ADDRESS: MAIN 0x00153558 }
procedure ResetActorBuildStates;
type
  TActorBuildResetView = packed record
    Pad0: array[0..1] of Byte;
    WaitTicks, RedevelopmentTicks, LevelingPhases: array[1..8] of Word;
    TargetHeights, SampledTileOwners: array[1..8] of Byte;
  end;
  TConstructionActorWords = array[2..8] of Word;
  PConstructionActorWords = ^TConstructionActorWords;
  PPConstructionActorWords = ^PConstructionActorWords;
  TConstructionActorCoords = array[2..8] of TBuildCoordinate;
  PConstructionActorCoords = ^TConstructionActorCoords;
  PPConstructionActorCoords = ^PConstructionActorCoords;
  TConstructionActorBytes = array[2..8] of Byte;
  PConstructionActorBytes = ^TConstructionActorBytes;
  PPConstructionActorBytes = ^PConstructionActorBytes;
  TConstructionActorValues = array[2..8, 0..12] of LongInt;
  PConstructionActorValues = ^TConstructionActorValues;
  PPConstructionActorValues = ^PConstructionActorValues;
  TConstructionQueues = array[2..8] of GFX.TCoordinateQueuePointers;
  PConstructionQueues = ^TConstructionQueues;
  PPConstructionQueues = ^PConstructionQueues;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  PConstructionActorCells = ^TConstructionActorCells;
  PLongIntValue = ^LongInt;
var
  Actor: Byte;
  I, J: ShortInt;
  Fixed: TActorBuildResetView absolute MAP.AIWaitTicks;
begin
  for Actor := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
  begin
    Fixed.WaitTicks[Actor] := 0;
    Fixed.RedevelopmentTicks[Actor] := 0;
    Fixed.LevelingPhases[Actor] := 0;
    Fixed.TargetHeights[Actor] := 0;
    Fixed.SampledTileOwners[Actor] := 0;
    PPConstructionActorCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor].X := Random(200) + 25;
    PPConstructionActorCoords(@MAP.AIConstruction.CandidatePoints)^^[Actor].Y := Random(200) + 25;
    PPConstructionActorCoords(@MAP.AIConstruction.SearchSeedPoints)^^[Actor] := PPConstructionActorCoords(
    @MAP.AIConstruction.CandidatePoints)^^[Actor];
    PPConstructionActorWords(@MAP.AIConstruction.UnresolvedActorWordTables[0])^^[Actor] := Random(7);
    PPConstructionActorWords(@MAP.AIConstruction.UnresolvedActorWordTables[1])^^[Actor] := 1;
    PPConstructionActorWords(@MAP.AIConstruction.UnresolvedActorWordTables[2])^^[Actor] := Random(2) + 7;
    PPConstructionActorWords(@MAP.AIConstruction.UnresolvedActorWordTables[3])^^[Actor] := PPConstructionActorWords(
    @MAP.AIConstruction.UnresolvedActorWordTables[0])^^[Actor];
    PConstructionActorBytes(AIBuildStateTablePtr)^[Actor] := 9;
    PConstructionActorBytes(AITaskStateTablePtr)^[Actor] := 2;
    PConstructionActorBytes(AIChosenCategoryTablePtr)^[Actor] := 0;
    PConstructionActorBytes(AIChosenBuildingTablePtr)^[Actor] := 255;
    for J := 0 to 12 do
      PPConstructionActorValues(@MAP.AICategoryCosts.Table)^^[Actor, J] := 0;
    PConstructionActorBytes(AIBuildBeforeCoverageFlags)^[Actor] := 0;
    PConstructionActorBytes(AIInitialRouteFlags)^[Actor] := 0;
    GFX.ClearCoordinateQueue(@PPConstructionQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
    GFX.ClearCoordinateQueue(@PPConstructionQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
    PPConstructionActorCoords(@MAP.AIConstruction.RouteStartPoints)^^[Actor] := PPConstructionActorCoords(
    @MAP.AIConstruction.CandidatePoints)^^[Actor];
    PPConstructionActorBytes(@MAP.AIConstruction.RouteStartDirections)^^[Actor] := 0;
    for I := 4 to 11 do
      PConstructionActorCells(AIBuildStepStateTablePtr)^[Actor, I] := 0;
  end;
  MAP.AIConstruction.TaskIteration := 0;
end;

{$F-}
{$I-}
{ ADDRESS: MAIN 0x001537da }
procedure LoadActorBuildingRules;
type
  TRuleDirectory = string[145];
  TBuildingRuleRows = array[0..12, 0..6] of Byte;
  PBuildingRuleRows = ^TBuildingRuleRows;
var
  CategoryIndex, RuleEntryIndex: ShortInt;
  RulesFile: TextFile;
  RuleValue: Integer;
begin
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
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x0015388b }
procedure InitializeBuildState;
type
  TPlayerCoordinateQueues = array[2..8] of GFX.TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  PPPlayerCoordinateQueues = ^PPlayerCoordinateQueues;
  PPointerSlot = ^Pointer;
  TConstructionChoices = array[0..12, 0..40] of Byte;
  PConstructionChoices = ^TConstructionChoices;
  PPConstructionChoices = ^PConstructionChoices;
  TConstructionRule = packed record Pad: array[0..11] of Byte; BuildChoiceExclusionCode: Word; Tail: array[0..5]
    of Byte; end;
  TConstructionRules = array[0..126] of TConstructionRule;
  PConstructionRules = ^TConstructionRules;
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  TConstructionActorValues = array[2..8, 0..12] of LongInt;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  TBuildingRuleRows = array[0..12, 0..6] of Byte;
var
  Actor, Count, Building: Byte;
  Mode: ShortInt;
begin
  GetMem(MAP.AIConstruction.UnresolvedActorWordTables[0], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.UnresolvedActorWordTables[1], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.UnresolvedActorWordTables[2], SizeOf(TConstructionActorWords));
  GetMem(MAP.AIConstruction.UnresolvedActorWordTables[3], SizeOf(TConstructionActorWords));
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
  GetMem(MAP.AICategoryCosts.Table, SizeOf(TConstructionActorValues));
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
  for Mode := 0 to 10 do
  begin
    Count := 0;
    for Building := 0 to 126 do
      if MatchesBuildingChoiceRule(Building, Mode) and (PConstructionRules(BuildingAttributesPtr)
        ^[Building].BuildChoiceExclusionCode = 0) then
      begin
        Inc(Count);
        PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[Mode, Count] := Building;
      end;
    PPConstructionChoices(@MAP.AIQueues.BuildingChoiceBuckets)^^[Mode, 0] := Count;
  end;
  ResetActorBuildStates;
end;

{ ADDRESS: MAIN 0x00153a6c }
procedure ReleaseBuildState;
type
  TPlayerCoordinateQueues = array[2..8] of GFX.TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  PPPlayerCoordinateQueues = ^PPlayerCoordinateQueues;
  PPointerSlot = ^Pointer;
  TConstructionChoices = array[0..12, 0..40] of Byte;
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  TConstructionActorValues = array[2..8, 0..12] of LongInt;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
var
  Actor: Byte;
begin
  for Actor := 2 to 8 do
  begin
    GFX.ReleaseCoordinateQueue(PPPlayerCoordinateQueues(@MAP.AIQueues.RouteCandidateQueues)^^[Actor]);
    GFX.ReleaseCoordinateQueue(PPPlayerCoordinateQueues(@MAP.AIQueues.FootprintRouteQueues)^^[Actor]);
  end;
  FreeMem(MAP.AIConstruction.UnresolvedActorWordTables[0], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.UnresolvedActorWordTables[1], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.UnresolvedActorWordTables[2], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.UnresolvedActorWordTables[3], SizeOf(TConstructionActorWords));
  FreeMem(MAP.AIConstruction.SearchSeedPoints, SizeOf(TConstructionActorPoints));
  FreeMem(MAP.AIConstruction.CandidatePoints, SizeOf(TConstructionActorPoints));
  FreeMem(MAP.AIConstruction.RouteStartPoints, SizeOf(TConstructionActorPoints));
  FreeMem(MAP.AIConstruction.RouteStartDirections, SizeOf(TConstructionActorBytes));
  FreeMem(AIBuildStateTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AITaskStateTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AIChosenCategoryTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(MAP.AICategoryCosts.Table, SizeOf(TConstructionActorValues));
  FreeMem(AIBuildBeforeCoverageFlags, SizeOf(TConstructionActorBytes));
  FreeMem(AIInitialRouteFlags, SizeOf(TConstructionActorBytes));
  FreeMem(AIChosenBuildingTablePtr, SizeOf(TConstructionActorBytes));
  FreeMem(AIBuildStepStateTablePtr, SizeOf(TConstructionActorCells));
  FreeMem(MAP.AIQueues.FootprintRouteQueues, SizeOf(TPlayerCoordinateQueues));
  FreeMem(MAP.AIQueues.RouteCandidateQueues, SizeOf(TPlayerCoordinateQueues));
  FreeMem(MAP.AIQueues.BuildingChoiceBuckets, SizeOf(TConstructionChoices));
end;
end.
