unit ABRECHNE;
{ Pascal reconstruction of German code segment 1 (22644 bytes).
  Role: accounting phases, scenario win/loss checks and actor net worth; tables from abrechne.dat.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses SysUtils;

function ComputeActorCompanyCharge(ActorIndex: Byte): LongInt;
function ComputeSelectedPropertyValueCharge: LongInt;
function ComputeBuildingRepairCost(TileKind, Condition: Byte): LongInt;
function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;
function ComputeActorNetWorth(ActorIndex: Byte): LongInt;
procedure UpdateClassZeroNodeTouristTiles;
procedure DispatchAccountingTick;
procedure ReadAccountingStateFromFile(var StateFile: file);
procedure WriteAccountingStateToFile(var StateFile: file);
procedure LoadAccountingTablesFromFile;
procedure InitializeAccountingTables;
procedure FreeAccountingTables;

implementation

{$IFDEF ENGLISH}
uses HELP, BACKGROU, DATEN, TIMEEVNT, WASNUN, PAUSE, GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL,
  LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, BAUEN, MAP, UEMAP2;
{$ELSE}
uses DATEN, GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU,
  WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, BAUEN, MAP, UEMAP2;
{$ENDIF}

type
  TAccountingBandRow = DATEN.TRegionStatisticsRow;
  TAccountingBoard = DATEN.TRegionStatistics;
  PAccountingBoard = ^TAccountingBoard;
  TAccountingKind = GFX.TPlacementTileRuleView;
  TAccountingKinds = GFX.TAllocatedPlacementRuleTable;
  PAccountingKinds = ^TAccountingKinds;
  TBuildingBasePrices = GFX.TByteIndexedBuildingPrices;
  PBuildingBasePrices = ^TBuildingBasePrices;
  TPackedTilePosition = packed record TileX, TileY: Integer; end;
  TTouristTileStorageView = packed record
    Pad0: array[0..2] of Byte;
    AnchorTileX, AnchorTileY: Integer;
    Pad7: array[7..18] of Byte;
    case Boolean of
      False: (TilePositions: array[0..5] of LongInt; TileCount: Byte);
      True: (TileCoordinates: array[0..5] of TPackedTilePosition);
  end;
  PTouristTileStorageView = ^TTouristTileStorageView;
  PAccountingClassZeroNode = ^TAccountingClassZeroNode;
  TAccountingClassZeroNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    TileX, TileY: Integer;
    Condition: Byte;
    Next: PAccountingClassZeroNode;
    RequestedQuantity: LongInt;
    case Boolean of
      False: (ClassZeroCount: Integer; Fee: LongInt; ValueRatioScore: Byte);
      True: (AllocatedQuantity: Integer);
  end;
  PAccountingCategoryNode = ^TAccountingCategoryNode;
  TAccountingCategoryNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    TileX, TileY: Integer;
    Condition: Byte;
    Next: PAccountingCategoryNode;
    AllocatedQuantity, RequestedQuantity: LongInt;
    ValueBand, CapacityPercent: Byte;
    Price: LongInt;
    ValueRatioScore: Byte;
  end;
  TOriginActorAllocationView = packed record
    Pad0: array[0..2] of Byte;
    case Byte of
      0: (OriginTileX, OriginTileY: Integer; Pad7: array[7..20] of Byte; CapacityPercent: Byte);
      1: (PackedOrigin: LongInt);
  end;
  POriginActorAllocationView = ^TOriginActorAllocationView;
  TAccountingStateHeaderView = packed record
    Pad: array[0..1] of Byte;
    Tick: LongInt;
    DayMark: Word;
    BaseLower, BaseUpper, BaseTargetRange: LongInt;
    CategoryLowerTargets, CategoryUpperTargets: array[0..10] of LongInt;
  end;
  TAccountingSaveBlock = array[0..383] of Byte;

{$F-}
{ ADDRESS: MAIN 0x00010002 }
function IsActorNewlyBankrupt(ActorIndex: Byte): Boolean;
begin
  if ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] <> 0 then
    IsActorNewlyBankrupt := False
  else if ActorIndex = 1 then
    IsActorNewlyBankrupt :=
      (ComputeActorNetWorth(ActorIndex) < -MAP.FinanceTerms.LoanLimit) and
      (GetFinanceAccountValue(FinanceAccountPreviousTotal, PFinanceWindowStateView(@FinanceMenuFormPtr^)) < 0)
  else
    IsActorNewlyBankrupt := ComputeActorNetWorth(ActorIndex) < -MAP.FinanceTerms.LoanLimit;
end;

{ ADDRESS: MAIN 0x000100a2 }
function SumActorSurfRentalQuantity(ActorIndex: Byte): LongInt;
var
  CategoryHead: PAccountingCategoryNode absolute SecondRegionChildHeadOffset;
  CategoryCursor: PAccountingCategoryNode absolute SecondChildAccountingCursor;
begin
  AccountingTotal := 0;
  CategoryCursor := CategoryHead;
  while CategoryCursor <> nil do
  begin
    with CategoryCursor^ do
      if (Kind = SurfRentalTileKind) and (TileOwnerIdMap^[TileX, TileY] = ActorIndex) then
        AccountingTotal := AccountingTotal + AllocatedQuantity;
    CategoryCursor := CategoryCursor^.Next;
  end;
  SumActorSurfRentalQuantity := AccountingTotal;
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00010134 }
function SumActorCampingSiteClassZeroCount(ActorIndex: Byte): LongInt;
var
  ClassZeroHead: PAccountingClassZeroNode absolute FirstRegionChildHeadOffset;
  ClassZeroCursor: PAccountingClassZeroNode absolute FirstChildAccountingCursor;
begin
  AccountingTotal := 0;
  ClassZeroCursor := ClassZeroHead;
  while ClassZeroCursor <> nil do
  begin
    with ClassZeroCursor^ do
      if (Kind = CampingSiteTileKind) and (TileOwnerIdMap^[TileX, TileY] = ActorIndex) then
        AccountingTotal := LongInt(ClassZeroCount) + AccountingTotal;
    ClassZeroCursor := ClassZeroCursor^.Next;
  end;
  SumActorCampingSiteClassZeroCount := AccountingTotal;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00010134 }
function SumActorClassZeroCountsAboveFee320(ActorIndex: Byte): LongInt;
var
  ClassZeroHead: PAccountingClassZeroNode absolute FirstRegionChildHeadOffset;
  ClassZeroCursor: PAccountingClassZeroNode absolute FirstChildAccountingCursor;
begin
  AccountingTotal := 0;
  ClassZeroCursor := ClassZeroHead;
  while ClassZeroCursor <> nil do
  begin
    with ClassZeroCursor^ do
      if (TileOwnerIdMap^[TileX, TileY] = ActorIndex) and (Fee > 320) then
        AccountingTotal := LongInt(ClassZeroCount) + AccountingTotal;
    ClassZeroCursor := ClassZeroCursor^.Next;
  end;
  SumActorClassZeroCountsAboveFee320 := AccountingTotal;
end;

{ ADDRESS: MAIN 0x000101d2 }
function ComputeWeightedRegionScore: LongInt;
var
  WeightedSum, TotalWeight: LongInt;
  RegionHead: SCHLUSS.PRegionState absolute RegionHeadOffset;
  RegionCursor: SCHLUSS.PRegionState absolute RegionAccountingCursor;
begin
  WeightedSum := 0;
  TotalWeight := 0;
  RegionCursor := RegionHead;
  while RegionCursor <> nil do
  begin
    with RegionCursor^ do
    begin
      WeightedSum := LongInt(CompositePercent) * LandTileCount + WeightedSum;
      TotalWeight := LongInt(LandTileCount) + TotalWeight;
    end;
    RegionCursor := RegionCursor^.Next;
  end;
  ComputeWeightedRegionScore := (WeightedSum + TotalWeight div 2) div TotalWeight;
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00010317 }
function HasSingleRegionAtThreshold42: Boolean;
var
  QualifyingRegions: Integer;
  RegionHead: SCHLUSS.PRegionState absolute RegionHeadOffset;
  RegionCursor: SCHLUSS.PRegionState absolute RegionAccountingCursor;
begin
  QualifyingRegions := 0;
  RegionCursor := RegionHead;
  while RegionCursor <> nil do
  begin
    with RegionCursor^ do
      if LandTileCount >= 42 then Inc(QualifyingRegions);
    RegionCursor := RegionCursor^.Next;
  end;
  HasSingleRegionAtThreshold42 := QualifyingRegions = 1;
end;

{ ADDRESS: ENGLISH 0x0001036e }
function HasNineScenario11Objects(ActorIndex: Byte): Boolean;
var
  QualifyingObjects: Integer;
  CategoryHead: PAccountingCategoryNode absolute SecondRegionChildHeadOffset;
  CategoryCursor: PAccountingCategoryNode absolute SecondChildAccountingCursor;
begin
  QualifyingObjects := 0;
  CategoryCursor := CategoryHead;
  while CategoryCursor <> nil do
  begin
    with CategoryCursor^ do
      if (Kind in DATEN.ScenarioKindSets.Scenario11Objects) and
        (CapacityPercent >= 80) and (TileOwnerIdMap^[TileX, TileY] = ActorIndex) then
        Inc(QualifyingObjects);
    CategoryCursor := CategoryCursor^.Next;
  end;
  HasNineScenario11Objects := QualifyingObjects >= 9;
end;

{ ADDRESS: ENGLISH 0x000103fc }
function AllRegionsMeetScenario13Threshold: Boolean;
var
  RegionClassZeroTotals: array[0..3000] of LongInt;
  CellRegionId: Word;
  RegionIndex: Integer;
  AllRegionsMeetThreshold: Boolean;
  ClassZeroHead: PAccountingClassZeroNode absolute FirstRegionChildHeadOffset;
  ClassZeroCursor: PAccountingClassZeroNode absolute FirstChildAccountingCursor;
  RegionHead: SCHLUSS.PRegionState absolute RegionHeadOffset;
  RegionCursor: SCHLUSS.PRegionState absolute RegionAccountingCursor;
begin
  for RegionIndex := 0 to 3000 do RegionClassZeroTotals[RegionIndex] := 0;
  ClassZeroCursor := ClassZeroHead;
  while ClassZeroCursor <> nil do
  begin
    with ClassZeroCursor^ do
      if TileOwnerIdMap^[TileX, TileY] = 1 then
      begin
        CellRegionId := GFX.GetRegionIdAtCell(TileX, TileY);
        RegionClassZeroTotals[CellRegionId] := LongInt(ClassZeroCount) + RegionClassZeroTotals[CellRegionId];
      end;
    ClassZeroCursor := ClassZeroCursor^.Next;
  end;
  AllRegionsMeetThreshold := True;
  RegionCursor := RegionHead;
  while (RegionCursor <> nil) and AllRegionsMeetThreshold do
  begin
    with RegionCursor^ do
      AllRegionsMeetThreshold := RegionClassZeroTotals[Word(RegionId)] > Board1.Total div 2;
    RegionCursor := RegionCursor^.Next;
  end;
  AllRegionsMeetScenario13Threshold := AllRegionsMeetThreshold;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00010555 }
{ ADDRESS: MAIN 0x00010297 }
function HasPlayerWonScenario: Boolean;
var
  ScenarioWon: Boolean;
begin
  case ShortInt(DATEN.ScenarioStateFlags[0]) of
    0: ScenarioWon := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2056;
    1: ScenarioWon := ComputeActorNetWorth(1) >= 50000000;
    2: ScenarioWon := SumRecentFinanceHistory(1, PFinanceWindowStateView(@FinanceMenuFormPtr^)^) >= 120000;
    3:
      ScenarioWon :=
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[1] = 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[2] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[3] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[4] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[5] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[6] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[7] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[8] <> 0);
    4: ScenarioWon := SumActorClassZeroCountsAboveFee320(1) >= 4000;
    5: ScenarioWon := SumActorSurfRentalQuantity(1) >= 4000;
    6:
      ScenarioWon :=
        (SumRecentFinanceHistory(1, PFinanceWindowStateView(@FinanceMenuFormPtr^)^) >= 12000) and
        (ComputeWeightedRegionScore > 70);
{$IFDEF ENGLISH}
    8: ScenarioWon := HasSingleRegionAtThreshold42;
    9: ScenarioWon := SumActorCampingSiteClassZeroCount(1) >= 5000;
    10: ScenarioWon := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2021;
    11: ScenarioWon := HasNineScenario11Objects(1);
    12: ScenarioWon := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2001;
    13: ScenarioWon := AllRegionsMeetScenario13Threshold;
{$ENDIF}
    7:
      ScenarioWon :=
        (Integer(GetCalendarYear(@PCalendarFieldsView(GameCalendar)^)) >= 2001) or
        (ComputeActorNetWorth(1) >= 1000000);
  end;
  HasPlayerWonScenario := ScenarioWon;
end;

{ ADDRESS: ENGLISH 0x0001075f }
{ ADDRESS: MAIN 0x0001042b }
function HasPlayerLostScenario: Boolean;
var
  ScenarioLost: Boolean;
begin
  case ShortInt(DATEN.ScenarioStateFlags[0]) of
    0:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
    1: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2017;
    2: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2017;
    3: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2017;
    4: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2027;
    5: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2007;
    6: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2017;
{$IFDEF ENGLISH}
    8: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2016;
    9: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2011;
    10:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
    11: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2026;
    12:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
    13: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2026;
{$ENDIF}
    7:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
  end;
  HasPlayerLostScenario := ScenarioLost;
end;

{ ADDRESS: MAIN 0x00010512 }
procedure CheckScenarioOutcome;
var
  SessionLabel: DATEN.TSessionLabelView absolute DATEN.Data0A00;
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;
begin
  if DATEN.EndingFinanceColorState[1] = 0 then
    if HasPlayerWonScenario then
    begin
      DATEN.EndingFinanceColorState[1] := 1;
      if (DATEN.ScenarioStateFlags[1] = 0) and (DATEN.EndingFinanceColorState[0] = 0) then
      begin
        Score.RatingScore := DATEN.ComputePlayerRatingScore(1);
        HIGHSCOR.RecordCurrentHighScore(SessionLabel.Text, DateToStr(Date),
          GFX.FormatScaledInteger(ComputeActorNetWorth(1)),
          Score.RatingScore, @MAP.HighscoreFormPtr^);
        Score.HasRecordedHighScore := 1;
      end
      else
      begin
        Score.HasRecordedHighScore := 0;
        Score.RatingScore := 0;
      end;
      SCHLUSS.ShowGameOutcomeMovie(SCHLUSS.PEndingWindowView(MAP.EndingFormPtr)^);
    end
    else if HasPlayerLostScenario then
    begin
      DATEN.EndingFinanceColorState[1] := 0;
      Score.RatingScore := 0;
      Score.HasRecordedHighScore := 0;
      SCHLUSS.ShowGameOutcomeMovie(SCHLUSS.PEndingWindowView(MAP.EndingFormPtr)^);
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x000105d9 }
function ComputeActorCompanyCharge(ActorIndex: Byte): LongInt;
begin
  ComputeActorCompanyCharge :=
    ActorStatusPtr^.ClassZeroValueTotals[ActorIndex] * ActorStatusPtr^.AdvertisingLevels[ActorIndex] *
    MAP.FinanceTerms.CompanyChargeMultiplier;
end;

{ ADDRESS: MAIN 0x0001062c }
function ComputeSelectedPropertyValueCharge: LongInt;
begin
  if DATEN.EndingFinanceColorState[2] <> 0 then
    ComputeSelectedPropertyValueCharge := ComputeActorPropertyValue(1) div 120
  else
    ComputeSelectedPropertyValueCharge := 0;
end;

{ ADDRESS: MAIN 0x00010660 }
function ComputeBuildingRepairCost(TileKind, Condition: Byte): LongInt;
begin
  ComputeBuildingRepairCost := (PBuildingBasePrices(BuildingPricesPtr)^[TileKind].BasePrice * ((127 - Integer(Condition)) *
    MAP.FinanceTerms.RepairCostFactor)) div 1000;
end;

const
  MaximumPercent = 100;
  PercentDivisor = 100;

{$F-}
{ ADDRESS: MAIN 0x000106b6 }
function ComputeClampedHalfPercentRatio(Numerator, Denominator: LongInt): Byte;
begin
  if Denominator > 0 then
    ComputeClampedHalfPercentRatio := MinInt32(MaximumPercent, MaxInt32(0, (Numerator * 50) div Denominator))
  else
    ComputeClampedHalfPercentRatio := 0;
end;

{ ADDRESS: MAIN 0x00010709 }
function InterpolateCategoryTargetValue(Percent: Byte; CategoryIndex: ShortInt): LongInt;
var
  TargetBounds: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  InterpolateCategoryTargetValue :=
    (LongInt(Percent) *
      (TargetBounds.CategoryUpperTargets[CategoryIndex] -
        TargetBounds.CategoryLowerTargets[CategoryIndex])) div PercentDivisor +
    TargetBounds.CategoryLowerTargets[CategoryIndex];
end;

{ ADDRESS: MAIN 0x00010776 }
function ComputeCategoryValueRatioScore(ActualValue: LongInt; Percent, CategoryIndex: Byte): Byte;
var
  RatioScore, TargetValue: LongInt;
begin
  TargetValue := InterpolateCategoryTargetValue(Percent, CategoryIndex);
  if ActualValue > 0 then
    RatioScore := (TargetValue * 50) div ActualValue
  else
    RatioScore := MaximumPercent;
  if RatioScore >= 50 then
    ComputeCategoryValueRatioScore := MinInt32(MaximumPercent, MaxInt32(0, RatioScore))
  else
    ComputeCategoryValueRatioScore := MinInt32(MaximumPercent, MaxInt32(0, (RatioScore - 25) * 2));
end;

{ ADDRESS: MAIN 0x00010829 }
function InterpolateBaseTargetValue(Percent: Byte): LongInt;
var
  TargetParameters: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  InterpolateBaseTargetValue := (LongInt(Percent) * TargetParameters.BaseTargetRange) div PercentDivisor +
    TargetParameters.BaseLower;
end;

{ ADDRESS: MAIN 0x00010863 }
function ComputeBaseValueRatioScore(ActualValue: LongInt; Percent: Byte): Byte;
var
  RatioScore, TargetValue: LongInt;
begin
  if ActualValue = 0 then
    ComputeBaseValueRatioScore := MaximumPercent
  else
  begin
    TargetValue := InterpolateBaseTargetValue(Percent);
    RatioScore := (TargetValue * 50) div ActualValue;
    if RatioScore >= 50 then
      ComputeBaseValueRatioScore := MinInt32(MaximumPercent, MaxInt32(0, RatioScore))
    else
      ComputeBaseValueRatioScore := MinInt32(MaximumPercent, MaxInt32(0, (RatioScore - 25) * 2));
  end;
end;

{ ADDRESS: MAIN 0x00010907 }
function QuantizeCategoryValueBand(Value: LongInt; CategoryIndex: ShortInt): Byte;
var
  TargetBounds: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  { kept: divides by the upper target, then subtracts the lower target; QuantizeBaseValueBand
    divides by the upper-minus-lower range. }
  QuantizeCategoryValueBand := MinInt32(9, MaxInt32(0,
    ((Value - TargetBounds.CategoryLowerTargets[CategoryIndex]) * 10) div TargetBounds.CategoryUpperTargets[CategoryIndex] -
      TargetBounds.CategoryLowerTargets[CategoryIndex]));
end;

{ ADDRESS: MAIN 0x0001097f }
function QuantizeBaseValueBand(Value: LongInt): Byte;
var
  TargetParameters: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  QuantizeBaseValueBand :=
    MinInt32(9, MaxInt32(0, ((Value - TargetParameters.BaseLower) * 10) div TargetParameters.BaseTargetRange));
end;

{ ADDRESS: MAIN 0x000109c8 }
procedure ClearAccountingBoardTail(Board: PAccountingBoard);
var
  BandIndex: Byte;
  CategoryIndex: ShortInt;
begin
  with Board^ do
  begin
    for CategoryIndex := 0 to 2 do
    begin
      CategoryRows[CategoryIndex].Total := 0;
      for BandIndex := 0 to 9 do
        CategoryRows[CategoryIndex].Bands[BandIndex] := 0;
    end;
    for CategoryIndex := 3 to 9 do
      CategoryValues[CategoryIndex] := 0;
  end;
end;

{ ADDRESS: MAIN 0x00010a56 }
function ComputeBuildingCurrentValue(BuildingNode: Pointer): LongInt;
type
  TBuildingValueDivisors = array[0..255] of TAccountingKind;
  PBuildingValueDivisors = ^TBuildingValueDivisors;
const
  FullCondition = 127;
begin
  with SCHLUSS.PRegionChildCoordinatesView(BuildingNode)^ do
    if PBuildingValueDivisors(BuildingAttributesPtr)^[StructureKind].BaseScore.Value > 0 then
      ComputeBuildingCurrentValue :=
        (PBuildingBasePrices(BuildingPricesPtr)^[StructureKind].BasePrice * WeightedTargetPercent) div
        PBuildingValueDivisors(BuildingAttributesPtr)^[StructureKind].BaseScore.Value
    else
      ComputeBuildingCurrentValue :=
        (PBuildingBasePrices(BuildingPricesPtr)^[StructureKind].BasePrice * Condition) div FullCondition;
end;
{$F+}

{ ADDRESS: MAIN 0x00010b0b }
function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;
var
  FirstChildHead: SCHLUSS.PRegionChildCoordinatesView absolute FirstRegionChildHeadOffset;
  SecondChildHead: SCHLUSS.PRegionChildCoordinatesView absolute SecondRegionChildHeadOffset;
  PlacementHead: SCHLUSS.PPlacementNode absolute PlacementHeadOffset;
  FirstChildCursor: SCHLUSS.PRegionChildCoordinatesView absolute FirstChildAccountingCursor;
  SecondChildCursor: SCHLUSS.PRegionChildCoordinatesView absolute SecondChildAccountingCursor;
  PlacementCursor: SCHLUSS.PPlacementNode absolute PlacementValueCursor;
begin
  AccountingTotal := 0;
  FirstChildCursor := FirstChildHead;
  while FirstChildCursor <> nil do
  begin
    with FirstChildCursor^ do
      if TileOwnerIdMap^[SignedX, SignedY] = ActorIndex then
        AccountingTotal := ComputeBuildingCurrentValue(FirstChildCursor) + AccountingTotal;
    FirstChildCursor := FirstChildCursor^.Next;
  end;
  SecondChildCursor := SecondChildHead;
  while SecondChildCursor <> nil do
  begin
    with SecondChildCursor^ do
      if TileOwnerIdMap^[SignedX, SignedY] = ActorIndex then
        AccountingTotal := ComputeBuildingCurrentValue(SecondChildCursor) + AccountingTotal;
    SecondChildCursor := SecondChildCursor^.Next;
  end;
  PlacementCursor := PlacementHead;
  while PlacementCursor <> nil do
  begin
    with PlacementCursor^ do
      if TileOwnerIdMap^[CellX, CellY] = ActorIndex then
        AccountingTotal := PBuildingBasePrices(BuildingPricesPtr)^[Kind].BasePrice + AccountingTotal;
    PlacementCursor := PlacementCursor^.Next;
  end;
  ComputeActorPropertyValue := AccountingTotal;
end;

{ ADDRESS: MAIN 0x00010c6e }
function ComputeActorNetWorth(ActorIndex: Byte): LongInt;
var
  PropertyValue, CashMinusLoans: LongInt;
begin
  PropertyValue := ClampNonNegative(ComputeActorPropertyValue(ActorIndex));
  CashMinusLoans := GetActorBalance(ActorIndex) - WORLDOBJ.GetActorLoanBalance(ActorIndex);
  if CashMinusLoans > 0 then
  begin
    if (MaxLongInt - CashMinusLoans - PropertyValue) < 0 then
      ComputeActorNetWorth := MaxLongInt
    else
      ComputeActorNetWorth := PropertyValue + CashMinusLoans;
  end
  else
    ComputeActorNetWorth := PropertyValue + CashMinusLoans;
end;

{$F-}
{ ADDRESS: MAIN 0x00010d10 }
function NormalizeScorePercent(Score: LongInt; BoundsIndex: ShortInt): LongInt;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  if (Bounds.PercentLower^[BoundsIndex] = 0) and (Bounds.PercentUpper^[BoundsIndex] = MaximumPercent) then
    NormalizeScorePercent := MaxInt32(0, MinInt32(MaximumPercent, Score))
  else
    NormalizeScorePercent := MaxInt32(0, MinInt32(MaximumPercent,
      ((Score - Bounds.PercentLower^[BoundsIndex]) * MaximumPercent) div
      (Bounds.PercentUpper^[BoundsIndex] - Bounds.PercentLower^[BoundsIndex])));
end;

{ ADDRESS: MAIN 0x00010de9 }
function ApplyWeightedScoreFactor(Score, Factor: LongInt; WeightIndex: ShortInt): LongInt;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  ApplyWeightedScoreFactor :=
    MaxInt32(0,
      MinInt32(MaximumPercent,
        (((Bounds.WeightDenominators^[WeightIndex] - Bounds.WeightNumerators^[WeightIndex]) * Score) +
          ((Bounds.WeightNumerators^[WeightIndex] * Score * Factor) div 50)) div Bounds.WeightDenominators^[WeightIndex]));
end;

{ ADDRESS: MAIN 0x00010ea1 }
function BlendTowardTargetScore(CurrentScore, TargetScore: LongInt; WeightIndex: ShortInt): LongInt;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  BlendTowardTargetScore := MaxInt32(0, MinInt32(MaximumPercent,
    CurrentScore + (((TargetScore - CurrentScore) * Bounds.WeightNumerators^[WeightIndex] +
      (Bounds.WeightDenominators^[WeightIndex] div 2)) div Bounds.WeightDenominators^[WeightIndex])));
end;

{ ADDRESS: MAIN 0x00010f37 }
procedure UpdateRegionCompositeScores(RegionState: Pointer);
var
  TileBalance: LongInt;
  TransformedCategoryRows: array[0..2] of TAccountingBandRow;
  CategoryIndex: ShortInt;
  WeightedScoreSums, CapacitySums: TAccountingBandRow;
  BandIndex: Integer;
  CategoryLink: SCHLUSS.PRegionChildReference absolute SecondChildReferenceCursor;
begin
  if RegionState <> nil then
    with SCHLUSS.PRegionState(RegionState)^ do
    begin
      if LandTileCount > 0 then
      begin
        TileBalance := LongInt(PalmAndFootprintCount) - LongInt(SecondaryRegionCount);
        TileBalance := 50 + (TileBalance * 50) div LandTileCount;
        TileCountBalancePercent := MaxInt32(MinInt32(TileBalance, MaximumPercent), 0);
      end
      else
        TileCountBalancePercent := 50;
      WeightedScoreSums.Total := 0;
      CapacitySums.Total := 0;
      for BandIndex := 0 to 9 do
      begin
        WeightedScoreSums.Bands[BandIndex] := 0;
        CapacitySums.Bands[BandIndex] := 0;
      end;
      CategoryLink := SecondChildReferences;
      while CategoryLink <> nil do
      begin
        with PAccountingCategoryNode(CategoryLink^.Child)^ do
          case DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].ClassID] of
            1:
              begin
                WeightedScoreSums.Bands[ValueBand] :=
                  WeightedScoreSums.Bands[ValueBand] +
                  LongInt(ValueBand) * PAccountingKinds(BuildingAttributesPtr)^[Kind].Capacity;
                CapacitySums.Bands[ValueBand] := CapacitySums.Bands[ValueBand] +
                  PAccountingKinds(BuildingAttributesPtr)^[Kind].Capacity;
              end;
            2:
              begin
                WeightedScoreSums.Total := WeightedScoreSums.Total + LongInt(ValueRatioScore) *
                  PAccountingKinds(BuildingAttributesPtr)^[Kind].Capacity;
                CapacitySums.Total := CapacitySums.Total + PAccountingKinds(BuildingAttributesPtr)^[Kind].Capacity;
              end;
          end;
        CategoryLink := CategoryLink^.Next;
      end;
      if CapacitySums.Total > 0 then
        WeightedMeanPercent := WeightedScoreSums.Total div CapacitySums.Total
      else
        WeightedMeanPercent := 50;
      { kept: each band overwrites WeightedMeanPercent, so the total above is lost and band 9 wins;
        BandScoreInputs is never written and keeps its initial 50. }
      for BandIndex := 0 to 9 do
        if CapacitySums.Bands[BandIndex] > 0 then
          WeightedMeanPercent := WeightedScoreSums.Bands[BandIndex] div CapacitySums.Bands[BandIndex]
        else
          WeightedMeanPercent := 50;
      { Category values 3, 4, 5, 7, 8, 9 correspond to score weights 27, 26, 28, 29, 30, 31. }
      if Board0.Total > 0 then
        CompositePercent := ApplyWeightedScoreFactor(
          ApplyWeightedScoreFactor(
            ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(
                  ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(50, TileCountBalancePercent, 24),
                      NormalizeScorePercent(WeightedMeanPercent, 25), 25),
                    NormalizeScorePercent((Board0.CategoryValues[4] * 50) div Board0.Total, 26), 26),
                  NormalizeScorePercent((Board0.CategoryValues[3] * 50) div Board0.Total, 27), 27),
                NormalizeScorePercent((Board0.CategoryValues[5] * 50) div Board0.Total, 28), 28),
              NormalizeScorePercent((Board0.CategoryValues[7] * 50) div Board0.Total, 29), 29),
            NormalizeScorePercent((Board0.CategoryValues[8] * 50) div Board0.Total, 30), 30),
          NormalizeScorePercent((Board0.CategoryValues[9] * 50) div Board0.Total, 31), 31)
      else
        CompositePercent := TileCountBalancePercent;
      if Board0.Total > 0 then
      begin
        { kept: the transformed rows are never read; the band scores below use the untransformed Board0.CategoryRows. }
        for CategoryIndex := 0 to 2 do
        begin
          TransformedCategoryRows[CategoryIndex] := Board0.CategoryRows[CategoryIndex];
          WORLDOBJ.TransformStatisticsVector(@TransformedCategoryRows[CategoryIndex]);
        end;
        for BandIndex := 0 to 9 do
          if Board0.Bands[BandIndex] > 0 then
            BandCompositePercents[BandIndex] := ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(
                  ApplyWeightedScoreFactor(50, NormalizeScorePercent(BandScoreInputs[BandIndex], 32), 32),
                  NormalizeScorePercent((Board0.CategoryRows[0].Bands[BandIndex] * 50) div Board0.Bands[BandIndex], 33), 33),
                NormalizeScorePercent((Board0.CategoryRows[1].Bands[BandIndex] * 50) div Board0.Bands[BandIndex], 34), 34),
              NormalizeScorePercent((Board0.CategoryRows[2].Bands[BandIndex] * 50) div Board0.Bands[BandIndex], 35), 35)
          else
            BandCompositePercents[BandIndex] := 50;
      end
      else
        for BandIndex := 0 to 9 do BandCompositePercents[BandIndex] := 50;
    end;
end;

{ ADDRESS: MAIN 0x000115dd }
procedure AdjustOriginActorsNearClearRegionRoadTile(ActorKind: Word);
var
  TargetY, TargetX, ActiveActorCount: Integer;
  Node: POriginActorAllocationView absolute SecondChildAccountingCursor;
begin
  with Node^ do
  begin
    ActiveActorCount := PrimaryActorTileStateMap^[OriginTileX, OriginTileY];
    if ActiveActorCount = 255 then
      ActiveActorCount := 0;
    if (Integer(CapacityPercent) - 1) div 20 >= ActiveActorCount then
    begin
      if FindClearRegionRoadTileDistance(10, OriginTileX, OriginTileY,
        OriginTileX + 1, OriginTileY + 1, @TargetX, @TargetY) <> TileDistanceNotFound then
        if ANIM.TrySpawnOriginLinkedActor(PackedOrigin, TargetY, TargetX, ActorKind) then
          PrimaryActorTileStateMap^[OriginTileX, OriginTileY] := ActiveActorCount + 1;
    end
    else if ((Integer(CapacityPercent) - 1) div 20 < ActiveActorCount - 1) and (ActiveActorCount <> 0) then
      RemoveFirstOriginLinkedActor(OriginTileY, OriginTileX);
  end;
end;

{ ADDRESS: MAIN 0x000116be }
procedure AdjustOriginActorsNearClearFlatWaterTile(ActorKind: Word);
var
  TargetY, TargetX, ActiveActorCount: Integer;
  Node: POriginActorAllocationView absolute SecondChildAccountingCursor;
begin
  with Node^ do
  begin
    ActiveActorCount := PrimaryActorTileStateMap^[OriginTileX, OriginTileY];
    if ActiveActorCount = 255 then
      ActiveActorCount := 0;
    if (Integer(CapacityPercent) - 1) div 20 >= ActiveActorCount then
    begin
      if FindClearFlatWaterTileDistance(10, OriginTileX, OriginTileY,
        OriginTileX + 1, OriginTileY + 1, @TargetX, @TargetY) <> TileDistanceNotFound then
        if ANIM.TrySpawnOriginLinkedActor(PackedOrigin, TargetY, TargetX, ActorKind) then
          PrimaryActorTileStateMap^[OriginTileX, OriginTileY] := ActiveActorCount + 1;
    end
    else if ((Integer(CapacityPercent) - 1) div 20 < ActiveActorCount - 1) and (ActiveActorCount <> 0) then
      RemoveFirstOriginLinkedActor(OriginTileY, OriginTileX);
  end;
end;

{ ADDRESS: MAIN 0x0001179f }
function IsClearGroundTileInRegion(RegionId: Word; X, Y: Integer): Boolean;
var
  IsClear: Boolean;
begin
  IsClear := False;
  if IsValidMapPoint(X, Y) and (GetRegionIdAtCell(X, Y) = RegionId) and
    (TerrainBaseKindMap^[X, Y] = SandTerrainKind) and (TerrainSlopeKindMap^[X, Y] = 16) and
    (StructureTileKindMap^[X, Y] = 255) and (TileOwnerIdMap^[X, Y] = 0) and (TerrainHeightMap^[X, Y] = 1) then
    IsClear := True;
  IsClearGroundTileInRegion := IsClear;
end;

{ ADDRESS: MAIN 0x00011848 }
function FindClearGroundAroundFootprint(AnchorY, AnchorX: Integer; var Position: LongInt): Boolean;
type
  TFootprintDimensionTable = GFX.TByteIndexedFootprints;
  PFootprintDimensionTable = ^TFootprintDimensionTable;
const
  MaximumSearchRadius = 6;
var
  RegionId: Word;
  X, Y, Radius: Integer;
  Found: Boolean;
  StartX, StartY, EndX, EndY: Integer;
begin
  StartX := AnchorX;
  StartY := AnchorY;
  EndX := PFootprintDimensionTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[StartX, StartY]].Width + StartX - 1;
  EndY := PFootprintDimensionTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[StartX, StartY]].Height + StartY - 1;
  RegionId := GetRegionIdAtCell(StartX, StartY);
  Found := False;
  Radius := 1;
  while not Found and (Radius <= MaximumSearchRadius) do
  begin
    X := StartX - Radius;
    while not Found and (X <= EndX + Radius) do
    begin
      { kept: the loop condition already ensures "not Found"; dropping the test changes the generated code. }
      if not Found then
      begin
        Y := StartY - Radius;
        if IsClearGroundTileInRegion(RegionId, X, Y) then
        begin
          Found := True;
          FindClearGroundAroundFootprint := True;
        end;
      end;
      if not Found then
      begin
        Y := EndY + Radius;
        if IsClearGroundTileInRegion(RegionId, X, Y) then
        begin
          Found := True;
          FindClearGroundAroundFootprint := True;
        end;
      end;
      if not Found then
        Inc(X);
    end;
    if not Found then
      Y := StartY - Radius + 1;
    while not Found and (Y <= EndY + Radius - 1) do
    begin
      { kept: the loop condition already ensures "not Found"; dropping the test changes the generated code. }
      if not Found then
      begin
        X := StartX - Radius;
        if IsClearGroundTileInRegion(RegionId, X, Y) then
        begin
          Found := True;
          FindClearGroundAroundFootprint := True;
        end;
      end;
      if not Found then
      begin
        X := EndX + Radius;
        if IsClearGroundTileInRegion(RegionId, X, Y) then
        begin
          Found := True;
          FindClearGroundAroundFootprint := True;
        end;
      end;
      if not Found then
        Inc(Y);
    end;
    Inc(Radius);
  end;
  if not Found then
    FindClearGroundAroundFootprint := False
  else
  begin
    TPackedTilePosition(Position).TileX := X;
    TPackedTilePosition(Position).TileY := Y;
  end;
end;

{ ADDRESS: MAIN 0x000119ea }
procedure AddTouristTileNearNode;
var
  NewTilePosition: LongInt;
  Node: PTouristTileStorageView absolute FirstChildAccountingCursor;
begin
  with Node^ do
    if FindClearGroundAroundFootprint(AnchorTileY, AnchorTileX, NewTilePosition) then
    begin
      PlaceTouristTile(TPackedTilePosition(NewTilePosition).TileY, TPackedTilePosition(NewTilePosition).TileX,
        TileOwnerIdMap^[AnchorTileX, AnchorTileY]);
      Inc(TileCount);
      TilePositions[TileCount] := NewTilePosition;
    end;
end;

{ ADDRESS: MAIN 0x00011a52 }
procedure RemoveLastStoredTouristTile;
var
  Node: PTouristTileStorageView absolute FirstChildAccountingCursor;
begin
  with Node^ do
  begin
    ClearTouristTileAtPosition(TilePositions[TileCount]);
    Dec(TileCount);
  end;
end;

{ ADDRESS: MAIN 0x00011a81 }
procedure RandomizeStoredTouristTileVariant;
var
  Node: PTouristTileStorageView absolute FirstChildAccountingCursor;
begin
  with Node^ do
    with TileCoordinates[Random(TileCount) + 1] do
    begin
      TileVisualVariantMap^[TileX, TileY] :=
        Random(GFX.PFootprintViews(TileRenderDefinitionsPtr)^[TouristTileKind].VariantCount);
      RedrawMapRect(TileX, TileY, 1, 1);
    end;
end;

{ ADDRESS: MAIN 0x00011aea }
procedure AdjustStoredTouristTileCount(TargetCount: Byte);
var
  Node: PTouristTileStorageView absolute FirstChildAccountingCursor;
begin
  with Node^ do
    if TileCount < TargetCount then
      AddTouristTileNearNode
    else if TileCount > TargetCount then
      RemoveLastStoredTouristTile
    else
      case Random(5) of
        0: if TargetCount < 5 then AddTouristTileNearNode;
        1: if TargetCount > 0 then RemoveLastStoredTouristTile;
      else
        if TargetCount > 0 then
          RandomizeStoredTouristTileVariant;
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x00011b4b }
procedure UpdateClassZeroNodeTouristTiles;
var
  Head: PAccountingClassZeroNode absolute FirstRegionChildHeadOffset;
  Cursor: PAccountingClassZeroNode absolute FirstChildAccountingCursor;
begin
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if Random(30) = 0 then
        case ClassZeroCount of
          0..2: AdjustStoredTouristTileCount(0);
          3..10: AdjustStoredTouristTileCount(1);
          11..30: AdjustStoredTouristTileCount(2);
          31..60: AdjustStoredTouristTileCount(3);
          61..110: AdjustStoredTouristTileCount(4);
        else
          AdjustStoredTouristTileCount(5);
        end;
    Cursor := Cursor^.Next;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00011bf7 }
procedure RunAccountingPhase(Phase: Word);
type
  PRegionAccountingState = ^TRegionAccountingState;
  PFirstAccountingChildRef = ^TFirstAccountingChildRef;
  PSecondAccountingChildRef = ^TSecondAccountingChildRef;
  TAccountingBoardView = packed record
    case Boolean of False: (Full: TAccountingBoard); True: (FirstBandRow: TAccountingBandRow);
  end;
  TRegionAccountingState = packed record
    RegionId: Integer;
    ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent: Byte;
    BandCompositePercents: array[0..9] of Byte;
    WeightedMeanPercent: Byte;
    BandScoreInputs: array[0..9] of Byte;
    RequestedTotal, AllowedTotal: LongInt;
    Boards: array[0..3] of TAccountingBoardView;
    LandTileCount, PalmAndFootprintCount, SecondaryRegionCount: Word;
    FirstChildReferences: PFirstAccountingChildRef;
    SecondChildReferences: PSecondAccountingChildRef;
    Next: PRegionAccountingState;
  end;
  TFirstAccountingChildRef = packed record Child: PAccountingClassZeroNode; Next: PFirstAccountingChildRef; end;
  TSecondAccountingChildRef = packed record Child: PAccountingCategoryNode; Next: PSecondAccountingChildRef; end;
  TAccountingPhaseStorageView = packed record
    Pad0: array[0..103] of Byte;
    OwnerLedgerRows: array[0..11, 0..7] of LongInt;
    SavedTailAndBoundPointers: array[0..19] of Byte;
    RegionCursor: PRegionAccountingState;
    FirstChildReferenceCursor: PFirstAccountingChildRef;
    SecondChildReferenceCursor: PSecondAccountingChildRef;
    FirstChildCursor: PAccountingClassZeroNode;
    SecondChildCursor: PAccountingCategoryNode;
    PlacementValueCursor: array[0..3] of Byte;
    ScratchValue: LongInt;
    UnusedAfterScratchValue: array[0..3] of Byte;
    Remainder: LongInt;
    UnusedAfterRemainder: array[0..3] of Byte;
    ValueBandIndex: Byte;
    UnusedAfterValueBandIndex: Byte;
    LoopIndex, FootprintX, FootprintY: Integer;
    CategoryIndex: ShortInt;
    UnusedAfterCategoryIndex: Byte;
    CategoryBandRemainders: array[0..2, 0..9] of LongInt;
    CategoryRemainders: array[3..9] of LongInt;
    TileRating: Integer;
    RatingBandChanged: Boolean;
    UnusedAfterRatingBandChanged: Byte;
    FirstWeightedScore, SecondWeightedScore: LongInt;
  end;
  TEconomyDecayView = packed record Pad0: array[0..23] of Byte; DecayProbabilities: array[0..3] of Byte; end;
  TGlobalAccountingView = packed record
    ClassNineOrTenRegionCount: Word;
    FirstBoard, SecondBoard: TAccountingBoardView;
    WaveValue: Byte;
  end;
  PGlobalAccountingView = ^TGlobalAccountingView;
  TGlobalAccountingSlotView = packed record Pad0: array[0..1] of Byte; State: PGlobalAccountingView; end;
var
  G: TAccountingPhaseStorageView absolute ProgramAndAccountingStorage;
  EconomyModel: TEconomyDecayView absolute EconomyModelStorage;
  BuildingRules: PAccountingKinds absolute BuildingAttributesPtr;
  BuildingPrices: GFX.PBuildingPriceTable absolute BuildingPricesPtr;
  Footprints: GFX.PFootprintViews absolute TileRenderDefinitionsPtr;
  RegionHead: PRegionAccountingState absolute RegionHeadOffset;
  FirstChildHead: PAccountingClassZeroNode absolute FirstRegionChildHeadOffset;
  SecondChildHead: PAccountingCategoryNode absolute SecondRegionChildHeadOffset;
  GlobalAccountingSlot: TGlobalAccountingSlotView absolute GlobalStatisticsSlotStorage;
begin
  case Phase of
    2:
      for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
      begin
        G.OwnerLedgerRows[0, G.LoopIndex] := 0;
        G.OwnerLedgerRows[1, G.LoopIndex] := 0;
        G.OwnerLedgerRows[2, G.LoopIndex] := 0;
        G.OwnerLedgerRows[3, G.LoopIndex] := 0;
        G.OwnerLedgerRows[4, G.LoopIndex] := 0;
        G.OwnerLedgerRows[5, G.LoopIndex] := 0;
        G.OwnerLedgerRows[6, G.LoopIndex] := 0;
        G.OwnerLedgerRows[7, G.LoopIndex] := 0;
        G.OwnerLedgerRows[8, G.LoopIndex] := 0;
        G.OwnerLedgerRows[9, G.LoopIndex] := 0;
        G.OwnerLedgerRows[10, G.LoopIndex] := 0;
        G.OwnerLedgerRows[11, G.LoopIndex] := 0;
      end;
    4:
      begin
        G.OwnerLedgerRows[8, 1] := ComputeActorCompanyCharge(1);
        G.OwnerLedgerRows[9, 1] := -ComputeSelectedPropertyValueCharge;
        G.OwnerLedgerRows[10, 1] := WORLDOBJ.GetActorLoanInterestCharge(1);
        for G.LoopIndex := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          G.OwnerLedgerRows[10, G.LoopIndex] := WORLDOBJ.GetActorLoanInterestCharge(Byte(G.LoopIndex)) div 6;
        G.OwnerLedgerRows[9, 1] := G.OwnerLedgerRows[9, 1] - MAP.EconomyModelState.Statistics.FixedCharge;
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          G.ScratchValue :=
            -G.OwnerLedgerRows[10, G.LoopIndex] + G.OwnerLedgerRows[9, G.LoopIndex] - G.OwnerLedgerRows[8, G.LoopIndex];
          G.OwnerLedgerRows[11, G.LoopIndex] := G.OwnerLedgerRows[11, G.LoopIndex] + G.ScratchValue;
          WORLDOBJ.AdjustActorBalance(G.ScratchValue, Byte(G.LoopIndex));
        end;
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger8, -G.OwnerLedgerRows[8, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger10, -G.OwnerLedgerRows[10, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, G.OwnerLedgerRows[9, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      end;
    6:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            Boards[0].Full.Total := 0;
            for G.LoopIndex := 0 to 9 do Boards[0].Full.Bands[G.LoopIndex] := 0;
            G.FirstChildReferenceCursor := FirstChildReferences;
            while G.FirstChildReferenceCursor <> nil do
            begin
              with G.FirstChildReferenceCursor^.Child^ do
                Boards[0].Full.Bands[QuantizeBaseValueBand(Fee)] :=
                  Boards[0].Full.Bands[QuantizeBaseValueBand(Fee)] + BuildingRules^[Kind].Capacity;
              G.FirstChildReferenceCursor := G.FirstChildReferenceCursor^.Next;
            end;
            for G.LoopIndex := 0 to 9 do Boards[0].Full.Total := Boards[0].Full.Total + Boards[0].Full.Bands[G.LoopIndex];
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    8:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          { The "with" is kept: dropping it changes the generated code. }
          with G.RegionCursor^ do UpdateRegionCompositeScores(G.RegionCursor);
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    10:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            RequestedTotal := 0;
            AllowedTotal := 0;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    12:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            WeightedTargetPercent := ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(BuildingRules^[Kind].BaseScore.Value,
                  NormalizeScorePercent(LongInt(Condition), 0), 0),
                NormalizeScorePercent(LongInt(DistanceLookupValue), 1), 1),
              NormalizeScorePercent(LongInt(GetCoarseMapValue(TileX, TileY)), 2), 2);
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    14:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do ValueRatioScore := ComputeBaseValueRatioScore(Fee, WeightedTargetPercent);
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    16:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            G.FirstChildReferenceCursor := FirstChildReferences;
            while G.FirstChildReferenceCursor <> nil do
            begin
              with G.FirstChildReferenceCursor^.Child^ do
              begin
                G.FirstWeightedScore := ApplyWeightedScoreFactor(
                  ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(
                      ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(50, LongInt(CompositePercent), 3),
                        LongInt(BandCompositePercents[QuantizeBaseValueBand(Fee)]), 4),
                      NormalizeScorePercent(LongInt(ActorStatusPtr^.Ratings[TileOwnerIdMap^[TileX, TileY]]), 5), 5),
                    NormalizeScorePercent(LongInt(ActorStatusPtr^.AdvertisingLevels[TileOwnerIdMap^[TileX, TileY]]), 6), 6),
                  NormalizeScorePercent(LongInt(GlobalAccountingSlot.State^.WaveValue), 7), 7);
                G.SecondWeightedScore :=
                  ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(LongInt(Byte(DATEN.AccountingScoreInput)),
                      G.FirstWeightedScore, 9), LongInt(ValueRatioScore), 8);
                RequestedQuantity := MinInt32(BuildingRules^[Kind].Capacity,
                  (BuildingRules^[Kind].Capacity * G.SecondWeightedScore + 50) div PercentDivisor);
              end;
              G.FirstChildReferenceCursor := G.FirstChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    18:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            G.FirstChildReferenceCursor := FirstChildReferences;
            while G.FirstChildReferenceCursor <> nil do
            begin
              with G.FirstChildReferenceCursor^.Child^ do
                G.RegionCursor^.RequestedTotal := G.RegionCursor^.RequestedTotal + RequestedQuantity;
              G.FirstChildReferenceCursor := G.FirstChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    20:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do AllowedTotal := MinInt32(Boards[0].Full.CategoryValues[6], RequestedTotal);
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    22:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            G.FirstChildReferenceCursor := FirstChildReferences;
            G.Remainder := 0;
            while G.FirstChildReferenceCursor <> nil do
            begin
              with G.FirstChildReferenceCursor^.Child^ do
                if AllowedTotal < RequestedTotal then
                begin
                  if RequestedTotal > 0 then
                  begin
                    G.ScratchValue := RequestedQuantity * G.RegionCursor^.AllowedTotal;
                    G.Remainder := G.Remainder + G.ScratchValue mod G.RegionCursor^.RequestedTotal;
                    AllocatedQuantity := G.ScratchValue div G.RegionCursor^.RequestedTotal;
                    if G.Remainder >= G.RegionCursor^.RequestedTotal then
                    begin
                      Inc(AllocatedQuantity);
                      G.Remainder := G.Remainder - G.RegionCursor^.RequestedTotal;
                    end;
                    AllocatedQuantity := MinInt32(AllocatedQuantity, BuildingRules^[Kind].Capacity);
                  end
                  else
                    AllocatedQuantity := 0;
                end
                else
                  AllocatedQuantity := RequestedQuantity;
              G.FirstChildReferenceCursor := G.FirstChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    24:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          { The empty test is kept: dropping it changes the generated code. }
          with G.FirstChildCursor^ do if TileOwnerIdMap^[TileX, TileY] = 1 then;
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    26:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            if BuildingRules^[Kind].ClassID = 0 then
              G.OwnerLedgerRows[0, TileOwnerIdMap^[TileX, TileY]] :=
                G.OwnerLedgerRows[0, TileOwnerIdMap^[TileX, TileY]] + LongInt(AllocatedQuantity) * Fee
            else
              G.OwnerLedgerRows[1, TileOwnerIdMap^[TileX, TileY]] :=
                G.OwnerLedgerRows[1, TileOwnerIdMap^[TileX, TileY]] + LongInt(AllocatedQuantity) * Fee;
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    28:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            if BuildingRules^[Kind].ClassID = 0 then
              G.OwnerLedgerRows[4, TileOwnerIdMap^[TileX, TileY]] :=
                G.OwnerLedgerRows[4, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost
            else
              G.OwnerLedgerRows[5, TileOwnerIdMap^[TileX, TileY]] :=
                G.OwnerLedgerRows[5, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost;
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    29: UBERMENU.RefreshMenu;
    30:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
          begin
            G.TileRating := (AllocatedQuantity * 100) div BuildingRules^[Kind].Capacity;
            if G.TileRating div 10 <> Integer(TileRatingMap^[TileX, TileY]) div 10 then
              G.RatingBandChanged := True
            else
              G.RatingBandChanged := False;
            for G.FootprintX := TileX to Footprints^[Kind].Width + TileX - 1 do
              for G.FootprintY := TileY to Footprints^[Kind].Height + TileY - 1 do
                TileRatingMap^[G.FootprintX, G.FootprintY] := G.TileRating;
            if G.RatingBandChanged then
            begin
              UEMAP2.RefreshOverviewTileRatingArea(TileX, TileY, Footprints^[Kind].Width + TileX - 1,
                Footprints^[Kind].Height + TileY - 1, @PByteValue(OverviewMapFormPtr)^);
              if DATEN.MapOverlayFlags[1] <> 0 then
                DARSTELL.RedrawMapBetweenPoints(TileX, TileY, Footprints^[Kind].Width + TileX - 1,
                  Footprints^[Kind].Height + TileY - 1);
            end;
          end;
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    32:
      begin
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          G.ScratchValue := G.OwnerLedgerRows[0, G.LoopIndex] - G.OwnerLedgerRows[4, G.LoopIndex] +
            G.OwnerLedgerRows[1, G.LoopIndex] - G.OwnerLedgerRows[5, G.LoopIndex];
          G.OwnerLedgerRows[11, G.LoopIndex] := G.OwnerLedgerRows[11, G.LoopIndex] + G.ScratchValue;
          WORLDOBJ.AdjustActorBalance(G.ScratchValue, Byte(G.LoopIndex));
        end;
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger0, G.OwnerLedgerRows[0, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger4, -G.OwnerLedgerRows[4, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger1, G.OwnerLedgerRows[1, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger5, -G.OwnerLedgerRows[5, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      end;
    34:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            for G.LoopIndex := 0 to 9 do Boards[1].Full.Bands[G.LoopIndex] := 0;
            G.FirstChildReferenceCursor := FirstChildReferences;
            while G.FirstChildReferenceCursor <> nil do
            begin
              with G.FirstChildReferenceCursor^.Child^ do
              begin
                G.ValueBandIndex := QuantizeBaseValueBand(Fee);
                G.RegionCursor^.Boards[1].Full.Bands[G.ValueBandIndex] :=
                  G.RegionCursor^.Boards[1].Full.Bands[G.ValueBandIndex] + AllocatedQuantity;
              end;
              G.FirstChildReferenceCursor := G.FirstChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    36:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^.Boards[1].FirstBandRow do
          begin
            Total := 0;
            for G.LoopIndex := 0 to 9 do Total := Total + Bands[G.LoopIndex];
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    38:
      begin
        with GlobalAccountingSlot.State^.SecondBoard.FirstBandRow do
        begin
          Total := 0;
          for G.LoopIndex := 0 to 9 do Bands[G.LoopIndex] := 0;
        end;
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            GlobalAccountingSlot.State^.SecondBoard.Full.Total :=
              GlobalAccountingSlot.State^.SecondBoard.Full.Total + Boards[1].Full.Total;
            for G.LoopIndex := 0 to 9 do
              GlobalAccountingSlot.State^.SecondBoard.Full.Bands[G.LoopIndex] :=
                GlobalAccountingSlot.State^.SecondBoard.Full.Bands[G.LoopIndex] + Boards[1].Full.Bands[G.LoopIndex];
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    40:
      begin
        for G.LoopIndex := 1 to 8 do WORLDOBJ.SetActorClassZeroCount(0, Byte(G.LoopIndex));
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            WORLDOBJ.SetActorClassZeroCount(AllocatedQuantity + WORLDOBJ.GetActorClassZeroCount(TileOwnerIdMap^[TileX, TileY]),
              TileOwnerIdMap^[TileX, TileY]);
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    50:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do Boards[2].FirstBandRow := Boards[1].FirstBandRow;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    52:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          WORLDOBJ.TransformStatisticsVector(@G.RegionCursor^.Boards[2]);
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    54:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            WeightedTargetPercent := ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(BuildingRules^[Kind].BaseScore.Value,
                  NormalizeScorePercent(LongInt(Condition), 10), 10),
                NormalizeScorePercent(LongInt(DistanceLookupValue), 11), 11),
              NormalizeScorePercent(LongInt(GetCoarseMapValue(TileX, TileY)), 12), 12);
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    56:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
          begin
            ValueRatioScore :=
              ComputeCategoryValueRatioScore((Price * 100) div (LongInt(BuildingRules^[Kind].Capacity) * 30),
                WeightedTargetPercent, ShortInt(DATEN.GetTileStatisticsCategory(Kind)));
            ValueBand :=
              QuantizeCategoryValueBand((Price * 100) div (LongInt(BuildingRules^[Kind].Capacity) * 30),
                ShortInt(DATEN.GetTileStatisticsCategory(Kind)));
          end;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    57:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            ClearAccountingBoardTail(@Boards[0]);
            G.SecondChildReferenceCursor := SecondChildReferences;
            while G.SecondChildReferenceCursor <> nil do
            begin
              with G.SecondChildReferenceCursor^.Child^ do
                if DATEN.ClassCategories[BuildingRules^[Kind].ClassID] = 1 then
                  Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand] :=
                    Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand] +
                    BuildingRules^[Kind].Capacity
                else if DATEN.ClassCategories[BuildingRules^[Kind].ClassID] = 2 then
                  Boards[0].Full.CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
                    Boards[0].Full.CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] +
                    BuildingRules^[Kind].Capacity;
              G.SecondChildReferenceCursor := G.SecondChildReferenceCursor^.Next;
            end;
            for G.CategoryIndex := 0 to 2 do
              for G.LoopIndex := 0 to 9 do
                Boards[0].Full.CategoryRows[G.CategoryIndex].Total := Boards[0].Full.CategoryRows[G.CategoryIndex].Total +
                  Boards[0].Full.CategoryRows[G.CategoryIndex].Bands[G.LoopIndex];
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    58:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            G.SecondChildReferenceCursor := SecondChildReferences;
            while G.SecondChildReferenceCursor <> nil do
            begin
              with G.SecondChildReferenceCursor^.Child^ do
              begin
                if DATEN.ClassCategories[BuildingRules^[Kind].ClassID] = 1 then
                  G.FirstWeightedScore := ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(
                      ApplyWeightedScoreFactor(
                        ApplyWeightedScoreFactor(
                          ApplyWeightedScoreFactor(50,
                            NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Full.Total,
                              Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total)), 13), 13),
                          NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Full.Bands[ValueBand],
                            Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand])),
                            14), 14),
                        NormalizeScorePercent(LongInt(ActorStatusPtr^.Ratings[TileOwnerIdMap^[TileX, TileY]]), 15), 15),
                      NormalizeScorePercent(LongInt(ActorStatusPtr^.AdvertisingLevels[TileOwnerIdMap^[TileX, TileY]]), 16),
                      16),
                    NormalizeScorePercent(LongInt(GlobalAccountingSlot.State^.WaveValue), 17), 17)
                else
                  G.FirstWeightedScore := ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(
                      ApplyWeightedScoreFactor(
                        ApplyWeightedScoreFactor(50,
                          NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Full.Total,
                            Boards[0].Full.CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))])), 18), 18),
                        NormalizeScorePercent(LongInt(ActorStatusPtr^.Ratings[TileOwnerIdMap^[TileX, TileY]]), 19), 19),
                      NormalizeScorePercent(LongInt(ActorStatusPtr^.AdvertisingLevels[TileOwnerIdMap^[TileX, TileY]]), 20),
                      20),
                    NormalizeScorePercent(LongInt(GlobalAccountingSlot.State^.WaveValue), 21), 21);
                G.SecondWeightedScore :=
                  ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(LongInt(Byte(DATEN.AccountingScoreInput)),
                      LongInt(ValueRatioScore), 22), G.FirstWeightedScore, 23);
                RequestedQuantity := MinInt32(BuildingRules^[Kind].Capacity,
                  (BuildingRules^[Kind].Capacity * G.SecondWeightedScore + 50) div PercentDivisor);
              end;
              G.SecondChildReferenceCursor := G.SecondChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    60:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            ClearAccountingBoardTail(@Boards[2]);
            ClearAccountingBoardTail(@Boards[3]);
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    62:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            G.SecondChildReferenceCursor := SecondChildReferences;
            while G.SecondChildReferenceCursor <> nil do
            begin
              with G.SecondChildReferenceCursor^.Child^ do
              begin
                G.CategoryIndex := ShortInt(DATEN.GetTileStatisticsCategory(Kind));
                case DATEN.ClassCategories[BuildingRules^[Kind].ClassID] of
                  1:
                    begin
                      Boards[2].Full.CategoryRows[G.CategoryIndex].Total :=
                        Boards[2].Full.CategoryRows[G.CategoryIndex].Total + RequestedQuantity;
                      Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] :=
                        Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] + RequestedQuantity;
                    end;
                  2:
                    Boards[2].Full.CategoryValues[G.CategoryIndex] :=
                      Boards[2].Full.CategoryValues[G.CategoryIndex] + RequestedQuantity;
                end;
              end;
              G.SecondChildReferenceCursor := G.SecondChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    64:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
            for G.CategoryIndex := 0 to 2 do
            begin
              G.Remainder := 0;
              for G.LoopIndex := 9 downto 0 do
              begin
                Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[G.LoopIndex] := MinInt32(
                  Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[G.LoopIndex],
                  Boards[2].Full.Bands[G.LoopIndex] + G.Remainder);
                G.Remainder := Boards[2].Full.Bands[G.LoopIndex] + G.Remainder -
                  Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[G.LoopIndex];
              end;
            end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    66:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
            for G.CategoryIndex := 3 to 9 do
              case G.CategoryIndex of
                { kept: this label order is the native compare order; sorting the labels changes the generated code. }
                7, 9, 8, 6:
                  Boards[3].Full.CategoryValues[G.CategoryIndex] :=
                    MinInt32(Boards[0].Full.CategoryValues[G.CategoryIndex], Boards[2].Full.Total);
              else
                Boards[3].Full.CategoryValues[G.CategoryIndex] :=
                  MinInt32(Boards[2].Full.CategoryValues[G.CategoryIndex], Boards[2].Full.Total);
              end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    68:
      begin
        G.RegionCursor := RegionHead;
        while G.RegionCursor <> nil do
        begin
          with G.RegionCursor^ do
          begin
            for G.CategoryIndex := 0 to 2 do
              for G.LoopIndex := 0 to 9 do G.CategoryBandRemainders[G.CategoryIndex, G.LoopIndex] := 0;
            for G.CategoryIndex := 3 to 9 do G.CategoryRemainders[G.CategoryIndex] := 0;
            G.SecondChildReferenceCursor := SecondChildReferences;
            while G.SecondChildReferenceCursor <> nil do
            begin
              with G.SecondChildReferenceCursor^.Child^ do
                if not (Kind in DATEN.ResetAmountBuildingKinds) and not (Kind in DATEN.RevenueRateCappedBuildingKinds) then
                begin
                  G.CategoryIndex := ShortInt(DATEN.GetTileStatisticsCategory(Kind));
                  case DATEN.ClassCategories[BuildingRules^[Kind].ClassID] of
                    1:
                      if Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] =
                        Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] then
                        AllocatedQuantity := RequestedQuantity
                      else if Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] > 0 then
                      begin
                        G.ScratchValue := Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] * RequestedQuantity;
                        G.CategoryBandRemainders[G.CategoryIndex, ValueBand] :=
                          G.CategoryBandRemainders[G.CategoryIndex, ValueBand] +
                          G.ScratchValue mod Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand];
                        AllocatedQuantity := G.ScratchValue div Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand];
                        if G.CategoryBandRemainders[G.CategoryIndex, ValueBand] >=
                          Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] then
                        begin
                          Inc(AllocatedQuantity);
                          G.CategoryBandRemainders[G.CategoryIndex, ValueBand] :=
                            G.CategoryBandRemainders[G.CategoryIndex, ValueBand] -
                            Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand];
                        end;
                        AllocatedQuantity := MinInt32(AllocatedQuantity, BuildingRules^[Kind].Capacity);
                      end;
                    2:
                      if Boards[2].Full.CategoryValues[G.CategoryIndex] =
                        Boards[3].Full.CategoryValues[G.CategoryIndex] then
                        AllocatedQuantity := RequestedQuantity
                      else if Boards[2].Full.CategoryValues[G.CategoryIndex] > 0 then
                      begin
                        G.ScratchValue := Boards[3].Full.CategoryValues[G.CategoryIndex] * RequestedQuantity;
                        G.CategoryRemainders[G.CategoryIndex] :=
                          G.CategoryRemainders[G.CategoryIndex] +
                          G.ScratchValue mod Boards[2].Full.CategoryValues[G.CategoryIndex];
                        AllocatedQuantity := G.ScratchValue div Boards[2].Full.CategoryValues[G.CategoryIndex];
                        if G.CategoryRemainders[G.CategoryIndex] >= Boards[2].Full.CategoryValues[G.CategoryIndex] then
                        begin
                          Inc(AllocatedQuantity);
                          G.CategoryRemainders[G.CategoryIndex] :=
                            G.CategoryRemainders[G.CategoryIndex] - Boards[2].Full.CategoryValues[G.CategoryIndex];
                        end;
                        AllocatedQuantity := MinInt32(AllocatedQuantity, BuildingRules^[Kind].Capacity);
                      end;
                  end;
                end;
              G.SecondChildReferenceCursor := G.SecondChildReferenceCursor^.Next;
            end;
          end;
          G.RegionCursor := G.RegionCursor^.Next;
        end;
      end;
    70:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            CapacityPercent := (AllocatedQuantity * 100) div BuildingRules^[Kind].Capacity;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    71: UBERMENU.RefreshMenu;
    72:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
          begin
            G.TileRating := CapacityPercent;
            if G.TileRating div 10 <> Integer(TileRatingMap^[TileX, TileY]) div 10 then
              G.RatingBandChanged := True
            else
              G.RatingBandChanged := False;
            for G.FootprintX := TileX to Footprints^[Kind].Width + TileX - 1 do
              for G.FootprintY := TileY to Footprints^[Kind].Height + TileY - 1 do
                TileRatingMap^[G.FootprintX, G.FootprintY] := G.TileRating;
            if G.RatingBandChanged then
            begin
              UEMAP2.RefreshOverviewTileRatingArea(TileX, TileY, Footprints^[Kind].Width + TileX - 1,
                Footprints^[Kind].Height + TileY - 1, @PByteValue(OverviewMapFormPtr)^);
              if DATEN.MapOverlayFlags[1] <> 0 then
                DARSTELL.RedrawMapBetweenPoints(TileX, TileY, Footprints^[Kind].Width + TileX - 1,
                  Footprints^[Kind].Height + TileY - 1);
            end;
          end;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    74:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            if BuildingRules^[Kind].ClassID = 2 then
              G.OwnerLedgerRows[2, TileOwnerIdMap^[TileX, TileY]] := G.OwnerLedgerRows[2, TileOwnerIdMap^[TileX, TileY]] +
                (LongInt(CapacityPercent) * Price + 50) div PercentDivisor
            else
              G.OwnerLedgerRows[3, TileOwnerIdMap^[TileX, TileY]] := G.OwnerLedgerRows[3, TileOwnerIdMap^[TileX, TileY]] +
                (LongInt(CapacityPercent) * Price + 50) div PercentDivisor;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    76:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            if BuildingRules^[Kind].ClassID = 2 then
              G.OwnerLedgerRows[6, TileOwnerIdMap^[TileX, TileY]] :=
                G.OwnerLedgerRows[6, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost
            else
              G.OwnerLedgerRows[7, TileOwnerIdMap^[TileX, TileY]] :=
                G.OwnerLedgerRows[7, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    78:
      begin
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          G.ScratchValue := G.OwnerLedgerRows[2, G.LoopIndex] - G.OwnerLedgerRows[6, G.LoopIndex] +
            G.OwnerLedgerRows[3, G.LoopIndex] - G.OwnerLedgerRows[7, G.LoopIndex];
          G.OwnerLedgerRows[11, G.LoopIndex] := G.OwnerLedgerRows[11, G.LoopIndex] + G.ScratchValue;
          WORLDOBJ.AdjustActorBalance(G.ScratchValue, Byte(G.LoopIndex));
        end;
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger2, G.OwnerLedgerRows[2, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger6, -G.OwnerLedgerRows[6, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger3, G.OwnerLedgerRows[3, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.AddFinanceAccountValue(FinanceAccountLedger7, -G.OwnerLedgerRows[7, 1],
          @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      end;
    80:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            if (Condition > 0) and (EconomyModel.DecayProbabilities[0] > Random(100)) then Dec(Condition);
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    82:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            if (Condition > 0) and
              (EconomyModel.DecayProbabilities[ShortInt(DATEN.ClassCategories[BuildingRules^[Kind].ClassID])] >
                Random(100)) then
              Dec(Condition);
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    88:
      with ActorStatusPtr^ do
      begin
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          ClassZeroValueTotals[G.LoopIndex] := 0;
          ClassOneOrTwoValueTotals[G.LoopIndex] := 0;
        end;
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            ClassZeroValueTotals[TileOwnerIdMap^[TileX, TileY]] :=
              ClassZeroValueTotals[TileOwnerIdMap^[TileX, TileY]] + BuildingRules^[Kind].Capacity;
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            ClassOneOrTwoValueTotals[TileOwnerIdMap^[TileX, TileY]] :=
              ClassOneOrTwoValueTotals[TileOwnerIdMap^[TileX, TileY]] + BuildingRules^[Kind].Capacity;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    90:
      begin
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          ActorStatusPtr^.WeightedValueRatioAverages[G.LoopIndex] := 0;
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            ActorStatusPtr^.WeightedValueRatioAverages[TileOwnerIdMap^[TileX, TileY]] :=
              ActorStatusPtr^.WeightedValueRatioAverages[TileOwnerIdMap^[TileX, TileY]] +
              LongInt(ValueRatioScore) * BuildingRules^[Kind].Capacity;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          if ActorStatusPtr^.ClassOneOrTwoValueTotals[G.LoopIndex] > 0 then
            ActorStatusPtr^.WeightedValueRatioAverages[G.LoopIndex] :=
              ActorStatusPtr^.WeightedValueRatioAverages[G.LoopIndex] div ActorStatusPtr^.ClassOneOrTwoValueTotals[G.LoopIndex]
          else
            ActorStatusPtr^.WeightedValueRatioAverages[G.LoopIndex] := 50;
      end;
    92:
      with ActorStatusPtr^ do
        for G.LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          if ClassZeroValueTotals[G.LoopIndex] > 0 then
            ClassCapacityRatioScores[G.LoopIndex] := MaxInt32(0, MinInt32(MaximumPercent,
              (ClassOneOrTwoValueTotals[G.LoopIndex] * 5) div ClassZeroValueTotals[G.LoopIndex]))
          else
            ClassCapacityRatioScores[G.LoopIndex] := 50;
          Ratings[G.LoopIndex] := BlendTowardTargetScore(BlendTowardTargetScore(LongInt(Ratings[G.LoopIndex]),
              NormalizeScorePercent(WeightedValueRatioAverages[G.LoopIndex], 36), 36),
            LongInt(ClassCapacityRatioScores[G.LoopIndex]), 37);
        end;
    100:
      begin
        for G.LoopIndex := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          if IsActorNewlyBankrupt(Byte(G.LoopIndex)) and (ActorStatusPtr^.BankruptcyEventIssuedBytes[G.LoopIndex] = 0) then
          begin
            {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(MAP.ActorLiquidationEventIndex, G.LoopIndex, 0,
              (ComputeActorPropertyValue(Byte(G.LoopIndex)) div 5) * 3 + 1000, 0, ViewportOriginY, ViewportOriginX);
            ActorStatusPtr^.BankruptcyEventIssuedBytes[G.LoopIndex] := 1;
          end;
        if (DATEN.ScenarioStateFlags[1] = 0) and (DATEN.EndingFinanceColorState[0] = 0) then
        begin
          G.ScratchValue := ComputeActorNetWorth(1);
          if G.ScratchValue > 100000 then
            if MAP.TimedEventTablePtr^[12].StartThreshold = 1 then
              {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(12, 1, 0, 100000, 0, ViewportOriginY, ViewportOriginX)
            else if G.ScratchValue > 1000000 then
              if MAP.TimedEventTablePtr^[16].StartThreshold = 1 then
                {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(16, 1, 0, 1000000, 0, ViewportOriginY,
                  ViewportOriginX)
              else if G.ScratchValue > 10000000 then
                if MAP.TimedEventTablePtr^[18].StartThreshold = 1 then
                  {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ArmTimedEvent(18, 1, 0, 10000000, 0, ViewportOriginY,
                    ViewportOriginX);
        end;
      end;
    120:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          case G.SecondChildCursor^.Kind of
            26:
              case Random(2) of
                0: AdjustOriginActorsNearClearRegionRoadTile(17);
                1: AdjustOriginActorsNearClearRegionRoadTile(18);
              end;
            10:
              case Random(2) of
                0: AdjustOriginActorsNearClearRegionRoadTile(21);
                1: AdjustOriginActorsNearClearRegionRoadTile(22);
              end;
            27:
              case Random(2) of
                0: AdjustOriginActorsNearClearRegionRoadTile(19);
                1: AdjustOriginActorsNearClearRegionRoadTile(20);
              end;
            SurfRentalTileKind:
              case Random(2) of
                0: AdjustOriginActorsNearClearFlatWaterTile(32);
                1: AdjustOriginActorsNearClearFlatWaterTile(33);
              end;
          end;
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    130:
      begin
        G.FirstChildCursor := FirstChildHead;
        while G.FirstChildCursor <> nil do
        begin
          with G.FirstChildCursor^ do
            if TileOwnerIdMap^[TileX, TileY] <> 1 then
              if BuildingRules^[Kind].Capacity = AllocatedQuantity then
                Fee := DATEN.StepFeeUp(Fee)
              else if ValueRatioScore < MaximumPercent then
                Fee := DATEN.StepFeeDown(Fee);
          G.FirstChildCursor := G.FirstChildCursor^.Next;
        end;
      end;
    132:
      begin
        G.SecondChildCursor := SecondChildHead;
        while G.SecondChildCursor <> nil do
        begin
          with G.SecondChildCursor^ do
            if TileOwnerIdMap^[TileX, TileY] <> 1 then
              if CapacityPercent = MaximumPercent then
                Price := DATEN.StepPriceUp(Price, Kind)
              else if ValueRatioScore < MaximumPercent then
                Price := DATEN.StepPriceDown(Price);
          G.SecondChildCursor := G.SecondChildCursor^.Next;
        end;
      end;
    139:
      begin
        GELDMENU.RecordFinanceHistorySample(@GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      end;
  else
    if DATEN.ActorUpdateFlags[1] <> 0 then
      BAUEN.StepNextActorTask;
  end;
end;

{ ADDRESS: MAIN 0x00014f64 }
procedure RunAnnualAccountingRollover;
type
  { This view retains the native finance window argument code. }
  TAccountingFinanceWindowView = packed record
    Window: GELDMENU.TFinanceInteractionView;
  end;
  PAccountingFinanceWindowView = ^TAccountingFinanceWindowView;
  TRenovationPeriodOwnerView = packed record
    Pad0: array[0..104] of Byte;
    { Owner 1 addresses RenovationPeriods[0]; owner 0 addresses the preceding byte. }
    ByOwnerId: array[0..8] of Byte;
  end;
var
  UnusedFrameWord: Word;
  RenovationPeriodView: TRenovationPeriodOwnerView absolute DATEN.PadData1200_00CA;
  FirstChildCursor: SCHLUSS.PRegionChildCoordinatesView absolute FirstChildAccountingCursor;
  SecondChildCursor: SCHLUSS.PRegionChildCoordinatesView absolute SecondChildAccountingCursor;
  FirstChildHead: SCHLUSS.PRegionChildCoordinatesView absolute FirstRegionChildHeadOffset;
  SecondChildHead: SCHLUSS.PRegionChildCoordinatesView absolute SecondRegionChildHeadOffset;
begin
  with PAccountingFinanceWindowView(FinanceMenuFormPtr)^ do
  begin
    GELDMENU.RollFinanceAccountValues(GELDMENU.PFinanceWindowStateView(@Window));
    if DATEN.GameFeatureFlags[4] <> 0 then GELDMENU.OpenFinanceView(1, Window);
  end;
  FirstChildCursor := FirstChildHead;
  while FirstChildCursor <> nil do
  begin
    with FirstChildCursor^ do
      if (RenovationPeriodView.ByOwnerId[TileOwnerIdMap^[SignedX, SignedY]] > 0) and
        (Integer(GetCalendarYear(@PCalendarFieldsView(GameCalendar)^)) mod
          RenovationPeriodView.ByOwnerId[TileOwnerIdMap^[SignedX, SignedY]] = 0) then
      begin
        if TileOwnerIdMap^[SignedX, SignedY] = 1 then
        begin
          WORLDOBJ.AdjustActorBalance(-ComputeBuildingRepairCost(StructureKind, Condition), TileOwnerIdMap^[SignedX, SignedY]);
          GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -ComputeBuildingRepairCost(StructureKind, Condition),
            @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        end;
        Condition := 127;
      end;
    FirstChildCursor := FirstChildCursor^.Next;
  end;
  SecondChildCursor := SecondChildHead;
  while SecondChildCursor <> nil do
  begin
    with SecondChildCursor^ do
      if (RenovationPeriodView.ByOwnerId[TileOwnerIdMap^[SignedX, SignedY]] > 0) and
        (Integer(GetCalendarYear(@PCalendarFieldsView(GameCalendar)^)) mod
          RenovationPeriodView.ByOwnerId[TileOwnerIdMap^[SignedX, SignedY]] = 0) then
      begin
        if TileOwnerIdMap^[SignedX, SignedY] = 1 then
        begin
          WORLDOBJ.AdjustActorBalance(-ComputeBuildingRepairCost(StructureKind, Condition), TileOwnerIdMap^[SignedX, SignedY]);
          GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -ComputeBuildingRepairCost(StructureKind, Condition),
            @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        end;
        Condition := 127;
      end;
    SecondChildCursor := SecondChildCursor^.Next;
  end;
  case DATEN.EconomyDifficulty of
    0: MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit + 100000;
    1: MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit + 50000;
    2: MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit + 10000;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00015307 }
procedure DispatchAccountingTick;
var
  AccountingClock: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;

{$F-}
  { ADDRESS: MAIN 0x00015212 }
  procedure AdvancePlacementCountdowns;
  type
    TTimedPlacementPointerView = packed record
      case Boolean of
        False: (Value: SCHLUSS.PPlacementNode);
        True: (LowWord, HighWord: Word);
    end;
    TInfoBoxWindowView = packed record
      Pad0: array[0..481] of Byte;
      TileX, TileY: Integer;
      Active: Byte;
    end;
    PInfoBoxWindowView = ^TInfoBoxWindowView;
  var
    Current, Following: TTimedPlacementPointerView;
    PendingPlacements: SCHLUSS.PPlacementNode absolute PlacementHeadOffset;
  begin
    Current.Value := PendingPlacements;
    while Current.Value <> nil do
    begin
      Following.Value := Current.Value^.Next;
      Current.Value^.SignedTicksRemaining := Current.Value^.SignedTicksRemaining - 1;
      if Current.Value^.SignedTicksRemaining <= 0 then
      begin
        if (PInfoBoxWindowView(InfoBoxFormPtr)^.Active <> 0) and
          (Current.Value^.CellX <= PInfoBoxWindowView(InfoBoxFormPtr)^.TileX) and
          (Current.Value^.CellY <= PInfoBoxWindowView(InfoBoxFormPtr)^.TileY) and
          (GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Current.Value^.Kind].Width + Current.Value^.CellX >
            PInfoBoxWindowView(InfoBoxFormPtr)^.TileX) and
          (GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Current.Value^.Kind].Height + Current.Value^.CellY >
            PInfoBoxWindowView(InfoBoxFormPtr)^.TileY) then
          INFOBOXU.HideInfoBox(@PInfoBoxWindowView(InfoBoxFormPtr)^);
        WORLDOBJ.CompleteTimedPlacement(Current.Value);
      end;
      Current.Value := Following.Value;
    end;
  end;
{$F+}

begin
  if GetCalendarDay(@PCalendarFieldsView(GameCalendar)^) <> AccountingClock.DayMark then
  begin
    AdvancePlacementCountdowns;
    AccountingClock.DayMark := GetCalendarDay(@PCalendarFieldsView(GameCalendar)^);
  end
  else
  begin
    Inc(AccountingClock.Tick);
    if (AccountingClock.Tick > 12) and (GetCalendarDay(@PCalendarFieldsView(GameCalendar)^) = 1) then
    begin
      AccountingClock.Tick := 0;
      if GetCalendarMonth(@PCalendarFieldsView(GameCalendar)^) = 1 then RunAnnualAccountingRollover;
    end;
    if (GetCalendarMonth(@PCalendarFieldsView(GameCalendar)^) = 1) and (AccountingClock.Tick = 5) then CheckScenarioOutcome;
    RunAccountingPhase(Word(AccountingClock.Tick));
  end;
end;

{ ADDRESS: MAIN 0x0001539f }
procedure ReadAccountingStateFromFile(var StateFile: file);
var
  StateHeader: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
  SavedBlock: TAccountingSaveBlock absolute AccountingSaveBlockHead;
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  {$I-}
  BlockRead(StateFile, DATEN.AccountingScoreBytes[0], 1);
  BlockRead(StateFile, StateHeader.DayMark, 2);
  BlockRead(StateFile, StateHeader.Tick, 4);
  BlockRead(StateFile, StateHeader.BaseLower, 4);
  BlockRead(StateFile, StateHeader.BaseUpper, 4);
  BlockRead(StateFile, StateHeader.BaseTargetRange, 4);
  BlockRead(StateFile, StateHeader.CategoryLowerTargets, SizeOf(StateHeader.CategoryLowerTargets));
  BlockRead(StateFile, StateHeader.CategoryUpperTargets, SizeOf(StateHeader.CategoryUpperTargets));
  BlockRead(StateFile, SavedBlock, SizeOf(TAccountingSaveBlock));
  BlockRead(StateFile, Bounds.WeightNumerators^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, Bounds.WeightDenominators^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, Bounds.PercentLower^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, Bounds.PercentUpper^, SizeOf(TAccountingBoundValues));
  {$I+}
end;

{ ADDRESS: MAIN 0x000154c0 }
procedure WriteAccountingStateToFile(var StateFile: file);
var
  StateHeader: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
  SavedBlock: TAccountingSaveBlock absolute AccountingSaveBlockHead;
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  {$I-}
  BlockWrite(StateFile, DATEN.AccountingScoreBytes[0], 1);
  BlockWrite(StateFile, StateHeader.DayMark, 2);
  BlockWrite(StateFile, StateHeader.Tick, 4);
  BlockWrite(StateFile, StateHeader.BaseLower, 4);
  BlockWrite(StateFile, StateHeader.BaseUpper, 4);
  BlockWrite(StateFile, StateHeader.BaseTargetRange, 4);
  BlockWrite(StateFile, StateHeader.CategoryLowerTargets, SizeOf(StateHeader.CategoryLowerTargets));
  BlockWrite(StateFile, StateHeader.CategoryUpperTargets, SizeOf(StateHeader.CategoryUpperTargets));
  BlockWrite(StateFile, SavedBlock, SizeOf(TAccountingSaveBlock));
  BlockWrite(StateFile, Bounds.WeightNumerators^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, Bounds.WeightDenominators^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, Bounds.PercentLower^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, Bounds.PercentUpper^, SizeOf(TAccountingBoundValues));
  {$I+}
end;

{ ADDRESS: MAIN 0x000155ee }
procedure LoadAccountingTablesFromFile;
var
  DataFile: Text;
  BoundIndex: ShortInt;
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
  TargetParameters: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'abrechne.dat');
  Reset(DataFile);
  for BoundIndex := 0 to 37 do
  begin
    ReadLn(DataFile);
    Read(DataFile, Bounds.WeightNumerators^[BoundIndex]);
    Read(DataFile, Bounds.WeightDenominators^[BoundIndex]);
    Read(DataFile, Bounds.PercentLower^[BoundIndex]);
    ReadLn(DataFile, Bounds.PercentUpper^[BoundIndex]);
  end;
  ReadLn(DataFile);
  ReadLn(DataFile, TargetParameters.BaseLower);
  ReadLn(DataFile);
  ReadLn(DataFile, TargetParameters.BaseUpper);
  TargetParameters.BaseTargetRange := TargetParameters.BaseUpper - TargetParameters.BaseLower;
  ReadLn(DataFile);
  for AccountingCategoryIndex := 0 to 9 do
    Read(DataFile, TargetParameters.CategoryLowerTargets[AccountingCategoryIndex]);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for AccountingCategoryIndex := 0 to 9 do
    Read(DataFile, TargetParameters.CategoryUpperTargets[AccountingCategoryIndex]);
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x000157dc }
procedure InitializeAccountingTables;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
  AccountingClock: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  GetMem(Bounds.WeightNumerators, SizeOf(TAccountingBoundValues));
  GetMem(Bounds.WeightDenominators, SizeOf(TAccountingBoundValues));
  GetMem(Bounds.PercentLower, SizeOf(TAccountingBoundValues));
  GetMem(Bounds.PercentUpper, SizeOf(TAccountingBoundValues));
  LoadAccountingTablesFromFile;
  AccountingClock.DayMark := 0;
  AccountingClock.Tick := 0;
end;

{ ADDRESS: MAIN 0x0001582f }
procedure FreeAccountingTables;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  FreeMem(Bounds.WeightNumerators, SizeOf(TAccountingBoundValues));
  FreeMem(Bounds.WeightDenominators, SizeOf(TAccountingBoundValues));
  FreeMem(Bounds.PercentLower, SizeOf(TAccountingBoundValues));
  FreeMem(Bounds.PercentUpper, SizeOf(TAccountingBoundValues));
end;
end.
