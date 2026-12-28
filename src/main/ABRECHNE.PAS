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
procedure UpdateLodgingNodeTouristTiles;
procedure DispatchAccountingTick;
procedure ReadAccountingStateFromFile(var StateFile: file);
procedure WriteAccountingStateToFile(var StateFile: file);
procedure LoadAccountingTablesFromFile;
procedure InitializeAccountingTables;
procedure FreeAccountingTables;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANGAME, LANSTATE, SOUND, {$ENDIF}
  HELP, BACKGROU, DATEN, TIMEEVNT, WASNUN, PAUSE, GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL,
  LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, BAUEN, MAP, UEMAP2;
{$ELSE}
uses SESSION, DATEN, MODEBAR, TIMEEVNT, GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS,
  GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, BAUEN, MAP, UEMAP2;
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
  TPackedTilePosition = SCHLUSS.TRegionTilePoint;
  TAccountingStateHeaderView = packed record
    UnusedPrefixWord: Word;
    Tick: LongInt;
    DayMark: Word;
    BaseLower, BaseUpper, BaseTargetRange: LongInt;
    CategoryLowerTargets, CategoryUpperTargets: array[0..10] of LongInt;
  end;
  TAccountingSaveBlock = array[0..383] of Byte;
{$IFDEF WIN32}
  TAccountingSaveStorage = packed record
    Header: TAccountingStateHeaderView;
    Block: TAccountingSaveBlock;
  end;
const
  AccountingHeaderSizeCheck = 1 div Ord(SizeOf(TAccountingStateHeaderView) = AccountingHeaderBytes);
  AccountingSaveBlockSizeCheck = 1 div Ord(SizeOf(TAccountingSaveBlock) = AccountingBlockBytes);
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x00010002 }
{ ADDRESS: ERWEITERT 0x00010002 }
{ ADDRESS: MAIN 0x00010002 }
function IsActorNewlyBankrupt(ActorIndex: Byte): Boolean;
begin
  if ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] <> 0 then
    IsActorNewlyBankrupt := False
  else if ActorIndex = 1 then
    IsActorNewlyBankrupt :=
      (ComputeActorNetWorth(ActorIndex) < -MAP.FinanceTerms.LoanLimit) and
      (GELDMENU.TGeldmenuform(FinanceMenuFormPtr).GetFinanceAccountValue(FinanceAccountPreviousTotal) < 0)
  else
    IsActorNewlyBankrupt := ComputeActorNetWorth(ActorIndex) < -MAP.FinanceTerms.LoanLimit;
end;

{ ADDRESS: ENGLISH 0x000100a2 }
{ ADDRESS: ERWEITERT 0x000100a2 }
{ ADDRESS: MAIN 0x000100a2 }
function SumActorSurfRentalQuantity(ActorIndex: Byte): LongInt;
var
  CategoryHead: SCHLUSS.PFacilityNode absolute FacilityHeadOffset;
  CategoryCursor: SCHLUSS.PFacilityNode absolute FacilityAccountingCursor;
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

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x00010134 }
{ ADDRESS: ERWEITERT 0x00010134 }
function SumActorCampingSiteGuests(ActorIndex: Byte): LongInt;
var
  LodgingHead: SCHLUSS.PLodgingNode absolute LodgingHeadOffset;
  LodgingCursor: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
begin
  AccountingTotal := 0;
  LodgingCursor := LodgingHead;
  while LodgingCursor <> nil do
  begin
    with LodgingCursor^ do
      if (Kind = CampingSiteTileKind) and (TileOwnerIdMap^[TileX, TileY] = ActorIndex) then
        AccountingTotal := LongInt(OccupiedGuests) + AccountingTotal;
    LodgingCursor := LodgingCursor^.Next;
  end;
  SumActorCampingSiteGuests := AccountingTotal;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000101c4 }
{ ADDRESS: ERWEITERT 0x000101c4 }
{ ADDRESS: MAIN 0x00010134 }
function SumActorGuestsAboveFee320(ActorIndex: Byte): LongInt;
var
  LodgingHead: SCHLUSS.PLodgingNode absolute LodgingHeadOffset;
  LodgingCursor: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
begin
  AccountingTotal := 0;
  LodgingCursor := LodgingHead;
  while LodgingCursor <> nil do
  begin
    with LodgingCursor^ do
      if (TileOwnerIdMap^[TileX, TileY] = ActorIndex) and (Fee > 320) then
        AccountingTotal := LongInt(OccupiedGuests) + AccountingTotal;
    LodgingCursor := LodgingCursor^.Next;
  end;
  SumActorGuestsAboveFee320 := AccountingTotal;
end;

{ ADDRESS: ENGLISH 0x00010262 }
{ ADDRESS: ERWEITERT 0x00010262 }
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

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x00010317 }
{ ADDRESS: ERWEITERT 0x00010317 }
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
{ ADDRESS: ERWEITERT 0x0001036e }
function HasNineScenario11Objects(ActorIndex: Byte): Boolean;
var
  QualifyingObjects: Integer;
  CategoryHead: SCHLUSS.PFacilityNode absolute FacilityHeadOffset;
  CategoryCursor: SCHLUSS.PFacilityNode absolute FacilityAccountingCursor;
begin
  QualifyingObjects := 0;
  CategoryCursor := CategoryHead;
  while CategoryCursor <> nil do
  begin
    with CategoryCursor^ do
      if (Kind in DATEN.ScenarioKindSets.Scenario11Objects) and
        (AllocatedPercent >= 80) and (TileOwnerIdMap^[TileX, TileY] = ActorIndex) then
        Inc(QualifyingObjects);
    CategoryCursor := CategoryCursor^.Next;
  end;
  HasNineScenario11Objects := QualifyingObjects >= 9;
end;

{ ADDRESS: ENGLISH 0x000103fc }
{ ADDRESS: ERWEITERT 0x000103fc }
function AllRegionsMeetScenario13Threshold: Boolean;
var
  RegionGuestTotals: array[0..3000] of LongInt;
  CellRegionId: Word;
  RegionIndex: Integer;
  AllRegionsMeetThreshold: Boolean;
  LodgingHead: SCHLUSS.PLodgingNode absolute LodgingHeadOffset;
  LodgingCursor: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
  RegionHead: SCHLUSS.PRegionState absolute RegionHeadOffset;
  RegionCursor: SCHLUSS.PRegionState absolute RegionAccountingCursor;
begin
  for RegionIndex := 0 to 3000 do RegionGuestTotals[RegionIndex] := 0;
  LodgingCursor := LodgingHead;
  while LodgingCursor <> nil do
  begin
    with LodgingCursor^ do
      if TileOwnerIdMap^[TileX, TileY] = DATEN.ActiveCompany then
      begin
        CellRegionId := GFX.GetRegionIdAtCell(TileX, TileY);
        RegionGuestTotals[CellRegionId] := LongInt(OccupiedGuests) + RegionGuestTotals[CellRegionId];
      end;
    LodgingCursor := LodgingCursor^.Next;
  end;
  AllRegionsMeetThreshold := True;
  RegionCursor := RegionHead;
  while (RegionCursor <> nil) and AllRegionsMeetThreshold do
  begin
    with RegionCursor^ do
      AllRegionsMeetThreshold := RegionGuestTotals[Word(RegionId)] > GuestBoard.Total div 2;
    RegionCursor := RegionCursor^.Next;
  end;
  AllRegionsMeetScenario13Threshold := AllRegionsMeetThreshold;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00010555 }
{ ADDRESS: ERWEITERT 0x00010555 }
{ ADDRESS: MAIN 0x00010297 }
function HasPlayerWonScenario: Boolean;
var
  ScenarioWon: Boolean;
  Calendar: PCalendarState absolute GameCalendar;
begin
  case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
    DATEN.ScenarioRetirement: ScenarioWon := Calendar^.GetYear = 2056;
    DATEN.ScenarioMoney: ScenarioWon := ComputeActorNetWorth(1) >= 50000000;
    DATEN.ScenarioGuests: ScenarioWon := GELDMENU.TGeldmenuform(FinanceMenuFormPtr).SumRecentFinanceHistory(1) >= 120000;
    DATEN.ScenarioKing:
      ScenarioWon :=
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[1] = 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[2] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[3] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[4] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[5] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[6] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[7] <> 0) and
        (ActorStatusPtr^.BankruptcyEventIssuedBytes[8] <> 0);
    DATEN.ScenarioLuxury: ScenarioWon := SumActorGuestsAboveFee320(1) >= 4000;
    DATEN.ScenarioSurfer: ScenarioWon := SumActorSurfRentalQuantity(1) >= 4000;
    DATEN.ScenarioEco:
      ScenarioWon :=
        (GELDMENU.TGeldmenuform(FinanceMenuFormPtr).SumRecentFinanceHistory(1) >= 12000) and
        (ComputeWeightedRegionScore > 70);
{$IFDEF EXPANDED}
    DATEN.ScenarioEastFrisia: ScenarioWon := HasSingleRegionAtThreshold42;
    DATEN.ScenarioCamper: ScenarioWon := SumActorCampingSiteGuests(1) >= 5000;
    DATEN.ScenarioBedAndBreakfast: ScenarioWon := Calendar^.GetYear = 2021;
    DATEN.ScenarioPrMiracle: ScenarioWon := HasNineScenario11Objects(1);
    DATEN.ScenarioHurry: ScenarioWon := Calendar^.GetYear = 2001;
    DATEN.ScenarioChallenge: ScenarioWon := AllRegionsMeetScenario13Threshold;
{$ENDIF}
    DATEN.ScenarioTutorial:
      ScenarioWon :=
        (Integer(Calendar^.GetYear) >= 2001) or
        (ComputeActorNetWorth(1) >= 1000000);
  end;
  HasPlayerWonScenario := ScenarioWon;
end;

{ ADDRESS: ENGLISH 0x0001075f }
{ ADDRESS: ERWEITERT 0x0001075f }
{ ADDRESS: MAIN 0x0001042b }
function HasPlayerLostScenario: Boolean;
var
  ScenarioLost: Boolean;
  Calendar: PCalendarState absolute GameCalendar;
begin
  case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
    DATEN.ScenarioRetirement:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
    DATEN.ScenarioMoney: ScenarioLost := Calendar^.GetYear = 2017;
    DATEN.ScenarioGuests: ScenarioLost := Calendar^.GetYear = 2017;
    DATEN.ScenarioKing: ScenarioLost := Calendar^.GetYear = 2017;
    DATEN.ScenarioLuxury: ScenarioLost := Calendar^.GetYear = 2027;
    DATEN.ScenarioSurfer: ScenarioLost := Calendar^.GetYear = 2007;
    DATEN.ScenarioEco: ScenarioLost := Calendar^.GetYear = 2017;
{$IFDEF EXPANDED}
    DATEN.ScenarioEastFrisia: ScenarioLost := Calendar^.GetYear = 2016;
    DATEN.ScenarioCamper: ScenarioLost := Calendar^.GetYear = 2011;
    DATEN.ScenarioBedAndBreakfast:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
    DATEN.ScenarioPrMiracle: ScenarioLost := Calendar^.GetYear = 2026;
    DATEN.ScenarioHurry:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
    DATEN.ScenarioChallenge: ScenarioLost := Calendar^.GetYear = 2026;
{$ENDIF}
    DATEN.ScenarioTutorial:
      begin
        ScenarioLost := IsActorNewlyBankrupt(1);
        if ScenarioLost then ActorStatusPtr^.BankruptcyEventIssuedBytes[1] := 1;
      end;
  end;
  HasPlayerLostScenario := ScenarioLost;
end;

{$IFDEF PLUS}
{ LAN games have no auctions, so nobody can buy a bankrupt rival. As in a solo auction without bids, its property goes. }
procedure CloseBankruptRivals;
var
  Actor: Integer;
  Info: INFOBOXU.TInfobox2 absolute MAP.InfoBoxFormPtr;
begin
  for Actor := HumanCompanies + 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    if IsActorNewlyBankrupt(Actor) then
    begin
      ActorStatusPtr^.BankruptcyEventIssuedBytes[Actor] := 1;
      if Info.InfoBoxActive <> 0 then Info.HideInfoBox;
      SOUND.ClearActorOwnedMapObjects(Actor);
      LANGAME.TellBothPlayers(DATEN.TileOwnerDisplayNames[Actor] + ' is bankrupt',
        DATEN.TileOwnerDisplayNames[Actor] + ' ist bankrott');
    end;
end;

function RichestRivalWorth: LongInt;
var
  Actor: Integer;
begin
  Result := Low(LongInt);
  for Actor := HumanCompanies + 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    if ActorStatusPtr^.BankruptcyEventIssuedBytes[Actor] = 0 then
      Result := MaxInt32(Result, ComputeActorNetWorth(Actor));
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000108e0 }
{ ADDRESS: ERWEITERT 0x000108e0 }
{ ADDRESS: MAIN 0x00010512 }
procedure CheckScenarioOutcome;
var
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;
begin
{$IFDEF PLUS}
  if LanMatch then
  begin
    if LanCoop then
      LanOutcome := DecideCoopOutcome(PCalendarState(GameCalendar)^.GetYear, ComputeActorNetWorth(1),
        RichestRivalWorth, MAP.FinanceTerms.LoanLimit, GELDMENU.LanPreviousFinanceTotal(1))
    else
      LanOutcome := DecideLanOutcome(PCalendarState(GameCalendar)^.GetYear,
        ComputeActorNetWorth(1), ComputeActorNetWorth(2), MAP.FinanceTerms.LoanLimit,
        GELDMENU.LanPreviousFinanceTotal(1), GELDMENU.LanPreviousFinanceTotal(2));
    if LanOutcome <> LanInProgress then LANGAME.ShowLanOutcome;
    Exit;
  end;
{$ENDIF}
  if DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] = 0 then
    if HasPlayerWonScenario then
    begin
      DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] := 1;
      if (DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] = 0) and
          (DATEN.EndingFinanceColorState[DATEN.FreeBuildModeFlag] = 0) then
      begin
        Score.RatingScore := DATEN.ComputePlayerRatingScore(1);
        HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).RecordCurrentHighScore(
          DATEN.TileOwnerDisplayNames[1], DateToStr(Date),
          GFX.FormatScaledInteger(ComputeActorNetWorth(1)), Score.RatingScore);
        Score.HasRecordedHighScore := 1;
      end
      else
      begin
        Score.HasRecordedHighScore := 0;
        Score.RatingScore := 0;
      end;
      SCHLUSS.TSchlussform(MAP.EndingFormPtr).ShowGameOutcomeMovie;
    end
    else if HasPlayerLostScenario then
    begin
      DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] := 0;
      Score.RatingScore := 0;
      Score.HasRecordedHighScore := 0;
      SCHLUSS.TSchlussform(MAP.EndingFormPtr).ShowGameOutcomeMovie;
    end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000109a7 }
{ ADDRESS: ERWEITERT 0x000109a7 }
{ ADDRESS: MAIN 0x000105d9 }
function ComputeActorCompanyCharge(ActorIndex: Byte): LongInt;
begin
  ComputeActorCompanyCharge :=
    ActorStatusPtr^.ClassZeroValueTotals[ActorIndex] * ActorStatusPtr^.AdvertisingLevels[ActorIndex] *
    MAP.FinanceTerms.CompanyChargeMultiplier;
end;

{ ADDRESS: ENGLISH 0x000109fa }
{ ADDRESS: ERWEITERT 0x000109fa }
{ ADDRESS: MAIN 0x0001062c }
function ComputeSelectedPropertyValueCharge: LongInt;
begin
  if DATEN.EndingFinanceColorState[DATEN.FinanceAutoCompensationFlag] <> 0 then
    ComputeSelectedPropertyValueCharge := ComputeActorPropertyValue(1) div 120
  else
    ComputeSelectedPropertyValueCharge := 0;
end;

{ ADDRESS: ENGLISH 0x00010a2e }
{ ADDRESS: ERWEITERT 0x00010a2e }
{ ADDRESS: MAIN 0x00010660 }
function ComputeBuildingRepairCost(TileKind, Condition: Byte): LongInt;
begin
  ComputeBuildingRepairCost := (PBuildingBasePrices(BuildingPricesPtr)^[TileKind].BasePrice *
    ((MAP.FullBuildingCondition - Integer(Condition)) * MAP.FinanceTerms.RepairCostFactor)) div 1000;
end;

const
  MaximumPercent = 100;
  PercentDivisor = 100;

{$F-}
{ ADDRESS: ENGLISH 0x00010a84 }
{ ADDRESS: ERWEITERT 0x00010a84 }
{ ADDRESS: MAIN 0x000106b6 }
function ComputeClampedHalfPercentRatio(Numerator, Denominator: LongInt): Byte;
begin
  if Denominator > 0 then
    ComputeClampedHalfPercentRatio := MinInt32(MaximumPercent, MaxInt32(0, (Numerator * 50) div Denominator))
  else
    ComputeClampedHalfPercentRatio := 0;
end;

{ ADDRESS: ENGLISH 0x00010ad7 }
{ ADDRESS: ERWEITERT 0x00010ad7 }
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

{ ADDRESS: ENGLISH 0x00010b44 }
{ ADDRESS: ERWEITERT 0x00010b44 }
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

{ ADDRESS: ENGLISH 0x00010bf7 }
{ ADDRESS: ERWEITERT 0x00010bf7 }
{ ADDRESS: MAIN 0x00010829 }
function InterpolateBaseTargetValue(Percent: Byte): LongInt;
var
  TargetParameters: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  InterpolateBaseTargetValue := (LongInt(Percent) * TargetParameters.BaseTargetRange) div PercentDivisor +
    TargetParameters.BaseLower;
end;

{ ADDRESS: ENGLISH 0x00010c31 }
{ ADDRESS: ERWEITERT 0x00010c31 }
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

{ ADDRESS: ENGLISH 0x00010cd5 }
{ ADDRESS: ERWEITERT 0x00010cd5 }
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

{ ADDRESS: ENGLISH 0x00010d4d }
{ ADDRESS: ERWEITERT 0x00010d4d }
{ ADDRESS: MAIN 0x0001097f }
function QuantizeBaseValueBand(Value: LongInt): Byte;
var
  TargetParameters: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  QuantizeBaseValueBand :=
    MinInt32(9, MaxInt32(0, ((Value - TargetParameters.BaseLower) * 10) div TargetParameters.BaseTargetRange));
end;

{ ADDRESS: ENGLISH 0x00010d96 }
{ ADDRESS: ERWEITERT 0x00010d96 }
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

{ ADDRESS: ENGLISH 0x00010e24 }
{ ADDRESS: ERWEITERT 0x00010e24 }
{ ADDRESS: MAIN 0x00010a56 }
function ComputeBuildingCurrentValue(BuildingNode: Pointer): LongInt;
type
  TBuildingValueDivisors = array[0..255] of TAccountingKind;
  PBuildingValueDivisors = ^TBuildingValueDivisors;
begin
  with SCHLUSS.PRegionChildCoordinatesView(BuildingNode)^ do
    if PBuildingValueDivisors(BuildingAttributesPtr)^[StructureKind].BaseScore.Value > 0 then
      ComputeBuildingCurrentValue :=
        (PBuildingBasePrices(BuildingPricesPtr)^[StructureKind].BasePrice * WeightedTargetPercent) div
        PBuildingValueDivisors(BuildingAttributesPtr)^[StructureKind].BaseScore.Value
    else
      ComputeBuildingCurrentValue :=
        (PBuildingBasePrices(BuildingPricesPtr)^[StructureKind].BasePrice * Condition) div
        MAP.FullBuildingCondition;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00010ed9 }
{ ADDRESS: ERWEITERT 0x00010ed9 }
{ ADDRESS: MAIN 0x00010b0b }
function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;
var
  LodgingHead: SCHLUSS.PRegionChildCoordinatesView absolute LodgingHeadOffset;
  FacilityHead: SCHLUSS.PRegionChildCoordinatesView absolute FacilityHeadOffset;
  PlacementHead: SCHLUSS.PPlacementNode absolute PlacementHeadOffset;
  LodgingCursor: SCHLUSS.PRegionChildCoordinatesView absolute LodgingAccountingCursor;
  FacilityCursor: SCHLUSS.PRegionChildCoordinatesView absolute FacilityAccountingCursor;
  PlacementCursor: SCHLUSS.PPlacementNode absolute PlacementValueCursor;
begin
  AccountingTotal := 0;
  LodgingCursor := LodgingHead;
  while LodgingCursor <> nil do
  begin
    with LodgingCursor^ do
      if TileOwnerIdMap^[SignedX, SignedY] = ActorIndex then
        AccountingTotal := ComputeBuildingCurrentValue(LodgingCursor) + AccountingTotal;
    LodgingCursor := LodgingCursor^.Next;
  end;
  FacilityCursor := FacilityHead;
  while FacilityCursor <> nil do
  begin
    with FacilityCursor^ do
      if TileOwnerIdMap^[SignedX, SignedY] = ActorIndex then
        AccountingTotal := ComputeBuildingCurrentValue(FacilityCursor) + AccountingTotal;
    FacilityCursor := FacilityCursor^.Next;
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

{ ADDRESS: ENGLISH 0x0001103c }
{ ADDRESS: ERWEITERT 0x0001103c }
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
{ ADDRESS: ENGLISH 0x000110de }
{ ADDRESS: ERWEITERT 0x000110de }
{ ADDRESS: MAIN 0x00010d10 }
function NormalizeScorePercent(Score: LongInt; BoundsIndex: ShortInt): LongInt;
begin
  if (AccountingSaveTailAndBoundStorage.PercentLower^[BoundsIndex] = 0) and
    (AccountingSaveTailAndBoundStorage.PercentUpper^[BoundsIndex] = MaximumPercent) then
    NormalizeScorePercent := MaxInt32(0, MinInt32(MaximumPercent, Score))
  else
    NormalizeScorePercent := MaxInt32(0, MinInt32(MaximumPercent,
      ((Score - AccountingSaveTailAndBoundStorage.PercentLower^[BoundsIndex]) * MaximumPercent) div
      (AccountingSaveTailAndBoundStorage.PercentUpper^[BoundsIndex] -
        AccountingSaveTailAndBoundStorage.PercentLower^[BoundsIndex])));
end;

{ ADDRESS: ENGLISH 0x000111b7 }
{ ADDRESS: ERWEITERT 0x000111b7 }
{ ADDRESS: MAIN 0x00010de9 }
function ApplyWeightedScoreFactor(Score, Factor: LongInt; WeightIndex: ShortInt): LongInt;
begin
  ApplyWeightedScoreFactor :=
    MaxInt32(0,
      MinInt32(MaximumPercent,
        (((AccountingSaveTailAndBoundStorage.WeightDenominators^[WeightIndex] -
          AccountingSaveTailAndBoundStorage.WeightNumerators^[WeightIndex]) * Score) +
          ((AccountingSaveTailAndBoundStorage.WeightNumerators^[WeightIndex] * Score * Factor) div 50)) div
        AccountingSaveTailAndBoundStorage.WeightDenominators^[WeightIndex]));
end;

{ ADDRESS: ENGLISH 0x0001126f }
{ ADDRESS: ERWEITERT 0x0001126f }
{ ADDRESS: MAIN 0x00010ea1 }
function BlendTowardTargetScore(CurrentScore, TargetScore: LongInt; WeightIndex: ShortInt): LongInt;
begin
  BlendTowardTargetScore := MaxInt32(0, MinInt32(MaximumPercent,
    CurrentScore + (((TargetScore - CurrentScore) *
      AccountingSaveTailAndBoundStorage.WeightNumerators^[WeightIndex] +
      (AccountingSaveTailAndBoundStorage.WeightDenominators^[WeightIndex] div 2)) div
      AccountingSaveTailAndBoundStorage.WeightDenominators^[WeightIndex])));
end;

{ ADDRESS: ENGLISH 0x00011305 }
{ ADDRESS: ERWEITERT 0x00011305 }
{ ADDRESS: MAIN 0x00010f37 }
procedure UpdateRegionCompositeScores(RegionState: Pointer);
var
  TileBalance: LongInt;
  TransformedCategoryRows: array[0..2] of TAccountingBandRow;
  CategoryIndex: ShortInt;
  WeightedScoreSums, CapacitySums: TAccountingBandRow;
  BandIndex: Integer;
  CategoryLink: SCHLUSS.PRegionChildReference absolute FacilityReferenceCursor;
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
      CategoryLink := FacilityReferences;
      while CategoryLink <> nil do
      begin
        with SCHLUSS.PFacilityNode(CategoryLink^.Child)^ do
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
      if CapacityBoard.Total > 0 then
        CompositePercent := ApplyWeightedScoreFactor(
          ApplyWeightedScoreFactor(
            ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(
                  ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(50, TileCountBalancePercent, 24),
                      NormalizeScorePercent(WeightedMeanPercent, 25), 25),
                    NormalizeScorePercent((CapacityBoard.CategoryValues[4] * 50) div CapacityBoard.Total, 26), 26),
                  NormalizeScorePercent((CapacityBoard.CategoryValues[3] * 50) div CapacityBoard.Total, 27), 27),
                NormalizeScorePercent((CapacityBoard.CategoryValues[5] * 50) div CapacityBoard.Total, 28), 28),
              NormalizeScorePercent((CapacityBoard.CategoryValues[7] * 50) div CapacityBoard.Total, 29), 29),
            NormalizeScorePercent((CapacityBoard.CategoryValues[8] * 50) div CapacityBoard.Total, 30), 30),
          NormalizeScorePercent((CapacityBoard.CategoryValues[9] * 50) div CapacityBoard.Total, 31), 31)
      else
        CompositePercent := TileCountBalancePercent;
      if CapacityBoard.Total > 0 then
      begin
        { kept: the transformed rows are never read; the band scores below use the untransformed
          CapacityBoard.CategoryRows. }
        for CategoryIndex := 0 to 2 do
        begin
          TransformedCategoryRows[CategoryIndex] := CapacityBoard.CategoryRows[CategoryIndex];
          WORLDOBJ.TransformStatisticsVector(@TransformedCategoryRows[CategoryIndex]);
        end;
        for BandIndex := 0 to 9 do
          if CapacityBoard.Bands[BandIndex] > 0 then
            BandCompositePercents[BandIndex] := ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(
                  ApplyWeightedScoreFactor(50, NormalizeScorePercent(BandScoreInputs[BandIndex], 32), 32),
                  NormalizeScorePercent(
                    (CapacityBoard.CategoryRows[0].Bands[BandIndex] * 50) div CapacityBoard.Bands[BandIndex], 33), 33),
                NormalizeScorePercent(
                  (CapacityBoard.CategoryRows[1].Bands[BandIndex] * 50) div CapacityBoard.Bands[BandIndex], 34), 34),
              NormalizeScorePercent(
                (CapacityBoard.CategoryRows[2].Bands[BandIndex] * 50) div CapacityBoard.Bands[BandIndex], 35), 35)
          else
            BandCompositePercents[BandIndex] := 50;
      end
      else
        for BandIndex := 0 to 9 do BandCompositePercents[BandIndex] := 50;
    end;
end;

{ ADDRESS: ENGLISH 0x000119ab }
{ ADDRESS: ERWEITERT 0x000119ab }
{ ADDRESS: MAIN 0x000115dd }
procedure AdjustOriginActorsNearClearRegionRoadTile(ActorKind: Word);
var
  TargetY, TargetX, ActiveActorCount: Integer;
  Node: SCHLUSS.PFacilityNode absolute FacilityAccountingCursor;
begin
  with Node^ do
  begin
    ActiveActorCount := PrimaryActorTileStateMap^[TileX, TileY];
    if ActiveActorCount = MAP.EmptyActorTileState then
      ActiveActorCount := 0;
    if (Integer(AllocatedPercent) - 1) div 20 >= ActiveActorCount then
    begin
      if FindClearRegionRoadTileDistance(10, TileX, TileY,
        TileX + 1, TileY + 1, @TargetX, @TargetY) <> TileDistanceNotFound then
        if ANIM.TrySpawnOriginLinkedActor(PackedPosition, TargetY, TargetX, ActorKind) then
          PrimaryActorTileStateMap^[TileX, TileY] := ActiveActorCount + 1;
    end
    else if ((Integer(AllocatedPercent) - 1) div 20 < ActiveActorCount - 1) and (ActiveActorCount <> 0) then
      RemoveFirstOriginLinkedActor(TileY, TileX);
  end;
end;

{ ADDRESS: ENGLISH 0x00011a8c }
{ ADDRESS: ERWEITERT 0x00011a8c }
{ ADDRESS: MAIN 0x000116be }
procedure AdjustOriginActorsNearClearFlatWaterTile(ActorKind: Word);
var
  TargetY, TargetX, ActiveActorCount: Integer;
  Node: SCHLUSS.PFacilityNode absolute FacilityAccountingCursor;
begin
  with Node^ do
  begin
    ActiveActorCount := PrimaryActorTileStateMap^[TileX, TileY];
    if ActiveActorCount = MAP.EmptyActorTileState then
      ActiveActorCount := 0;
    if (Integer(AllocatedPercent) - 1) div 20 >= ActiveActorCount then
    begin
      if FindClearFlatWaterTileDistance(10, TileX, TileY,
        TileX + 1, TileY + 1, @TargetX, @TargetY) <> TileDistanceNotFound then
        if ANIM.TrySpawnOriginLinkedActor(PackedPosition, TargetY, TargetX, ActorKind) then
          PrimaryActorTileStateMap^[TileX, TileY] := ActiveActorCount + 1;
    end
    else if ((Integer(AllocatedPercent) - 1) div 20 < ActiveActorCount - 1) and (ActiveActorCount <> 0) then
      RemoveFirstOriginLinkedActor(TileY, TileX);
  end;
end;

{ ADDRESS: ENGLISH 0x00011b6d }
{ ADDRESS: ERWEITERT 0x00011b6d }
{ ADDRESS: MAIN 0x0001179f }
function IsClearGroundTileInRegion(RegionId: Word; X, Y: Integer): Boolean;
var
  IsClear: Boolean;
begin
  IsClear := False;
  if IsValidMapPoint(X, Y) and (GetRegionIdAtCell(X, Y) = RegionId) and
    (TerrainBaseKindMap^[X, Y] = SandTerrainKind) and (TerrainSlopeKindMap^[X, Y] = FlatTerrainSlopeKind) and
    (StructureTileKindMap^[X, Y] = EmptyStructureTileKind) and (TileOwnerIdMap^[X, Y] = 0) and
    (TerrainHeightMap^[X, Y] = 1) then
    IsClear := True;
  IsClearGroundTileInRegion := IsClear;
end;

{ ADDRESS: ENGLISH 0x00011c16 }
{ ADDRESS: ERWEITERT 0x00011c16 }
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

{ ADDRESS: ENGLISH 0x00011db8 }
{ ADDRESS: ERWEITERT 0x00011db8 }
{ ADDRESS: MAIN 0x000119ea }
procedure AddTouristTileNearNode;
var
  NewTilePosition: LongInt;
  Node: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
begin
  with Node^ do
    if FindClearGroundAroundFootprint(TileY, TileX, NewTilePosition) then
    begin
      PlaceTouristTile(TPackedTilePosition(NewTilePosition).TileY, TPackedTilePosition(NewTilePosition).TileX,
        TileOwnerIdMap^[TileX, TileY]);
      Inc(TileCount);
      TilePositions[TileCount] := NewTilePosition;
    end;
end;

{ ADDRESS: ENGLISH 0x00011e20 }
{ ADDRESS: ERWEITERT 0x00011e20 }
{ ADDRESS: MAIN 0x00011a52 }
procedure RemoveLastStoredTouristTile;
var
  Node: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
begin
  with Node^ do
  begin
    ClearTouristTileAtPosition(TilePositions[TileCount]);
    Dec(TileCount);
  end;
end;

{ ADDRESS: ENGLISH 0x00011e4f }
{ ADDRESS: ERWEITERT 0x00011e4f }
{ ADDRESS: MAIN 0x00011a81 }
procedure RandomizeStoredTouristTileVariant;
var
  Node: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
begin
  with Node^ do
    with TileCoordinates[Random(TileCount) + 1] do
    begin
      TileVisualVariantMap^[TileX, TileY] :=
        Random(GFX.PFootprintViews(TileRenderDefinitionsPtr)^[TouristTileKind].VariantCount);
      RedrawMapRect(TileX, TileY, 1, 1);
    end;
end;

{ ADDRESS: ENGLISH 0x00011eb8 }
{ ADDRESS: ERWEITERT 0x00011eb8 }
{ ADDRESS: MAIN 0x00011aea }
procedure AdjustStoredTouristTileCount(TargetCount: Byte);
var
  Node: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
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

{ ADDRESS: ENGLISH 0x00011f19 }
{ ADDRESS: ERWEITERT 0x00011f19 }
{ ADDRESS: MAIN 0x00011b4b }
procedure UpdateLodgingNodeTouristTiles;
var
  Head: SCHLUSS.PLodgingNode absolute LodgingHeadOffset;
  Cursor: SCHLUSS.PLodgingNode absolute LodgingAccountingCursor;
begin
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if Random(30) = 0 then
        case OccupiedGuests of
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
{ ADDRESS: ENGLISH 0x00011fc5 }
{ ADDRESS: ERWEITERT 0x00011fc5 }
{ ADDRESS: MAIN 0x00011bf7 }
procedure RunAccountingPhase(Phase: Word);
{$IFNDEF PLUS}
const
  LedgerOwner = 1;
{$ENDIF}
type
  TAccountingLedgerView = packed record
    Prefix: array[0..103] of Byte;
    OwnerLedgerRows: array[0..11, 0..7] of LongInt;
  end;
var
  Ledger: TAccountingLedgerView absolute ProgramAndAccountingStorage;
  RegionCursor: SCHLUSS.PRegionState absolute MAP.RegionAccountingCursor;
  LodgingReference: SCHLUSS.PRegionChildReference absolute MAP.LodgingReferenceCursor;
  FacilityReference: SCHLUSS.PRegionChildReference absolute MAP.FacilityReferenceCursor;
  LodgingCursor: SCHLUSS.PLodgingNode absolute MAP.LodgingAccountingCursor;
  FacilityCursor: SCHLUSS.PFacilityNode absolute MAP.FacilityAccountingCursor;
  BuildingRules: PAccountingKinds absolute BuildingAttributesPtr;
  BuildingPrices: GFX.PBuildingPriceTable absolute BuildingPricesPtr;
  Footprints: GFX.PFootprintViews absolute TileRenderDefinitionsPtr;
  RegionHead: SCHLUSS.PRegionState absolute RegionHeadOffset;
  LodgingHead: SCHLUSS.PLodgingNode absolute LodgingHeadOffset;
  FacilityHead: SCHLUSS.PFacilityNode absolute FacilityHeadOffset;
  GlobalAccountingSlot: DATEN.TGlobalStatisticsSlot absolute GlobalStatisticsSlotStorage;
{$IFDEF WIN32}
  LoopIndex, FootprintX, FootprintY: SmallInt;
  CategoryIndex: ShortInt;
{$ELSE}
  LoopIndex: Integer absolute MAP.AccountingLoopIndex;
  FootprintX: Integer absolute MAP.AccountingFootprintX;
  FootprintY: Integer absolute MAP.AccountingFootprintY;
  CategoryIndex: ShortInt absolute MAP.AccountingCategoryIndex;
{$ENDIF}
{$IFDEF PLUS}
  LedgerOwner, HumanCount: Byte;
{$ENDIF}
begin
{$IFDEF PLUS}
  HumanCount := HumanCompanies;
{$ENDIF}
  case Phase of
    2:
      for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
      begin
        Ledger.OwnerLedgerRows[0, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[1, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[2, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[3, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[4, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[5, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[6, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[7, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[8, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[9, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[10, LoopIndex] := 0;
        Ledger.OwnerLedgerRows[11, LoopIndex] := 0;
      end;
    4:
      begin
        Ledger.OwnerLedgerRows[8, 1] := ComputeActorCompanyCharge(1);
        Ledger.OwnerLedgerRows[9, 1] := -ComputeSelectedPropertyValueCharge;
        Ledger.OwnerLedgerRows[10, 1] := WORLDOBJ.GetActorLoanInterestCharge(1);
        for LoopIndex := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          Ledger.OwnerLedgerRows[10, LoopIndex] := WORLDOBJ.GetActorLoanInterestCharge(Byte(LoopIndex)) div 6;
        Ledger.OwnerLedgerRows[9, 1] := Ledger.OwnerLedgerRows[9, 1] - MAP.EconomyModelState.Statistics.FixedCharge;
{$IFDEF PLUS}
        if HumanCount = 2 then
        begin
          Ledger.OwnerLedgerRows[8, 2] := ComputeActorCompanyCharge(2);
          Ledger.OwnerLedgerRows[9, 2] := -MAP.EconomyModelState.Statistics.FixedCharge;
          Ledger.OwnerLedgerRows[10, 2] := WORLDOBJ.GetActorLoanInterestCharge(2);
        end;
{$ENDIF}
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          MAP.AccountingTotal :=
            -Ledger.OwnerLedgerRows[10, LoopIndex] + Ledger.OwnerLedgerRows[9, LoopIndex] -
            Ledger.OwnerLedgerRows[8, LoopIndex];
          Ledger.OwnerLedgerRows[11, LoopIndex] := Ledger.OwnerLedgerRows[11, LoopIndex] + MAP.AccountingTotal;
          WORLDOBJ.AdjustActorBalance(MAP.AccountingTotal, Byte(LoopIndex));
        end;
{$IFDEF PLUS}
        for LedgerOwner := 1 to HumanCount do
        begin
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountCompanyCharge,
            -Ledger.OwnerLedgerRows[8, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountLoanInterest,
            -Ledger.OwnerLedgerRows[10, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast,
            Ledger.OwnerLedgerRows[9, LedgerOwner], LedgerOwner);
        end;
{$ELSE}
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountCompanyCharge,
          -Ledger.OwnerLedgerRows[8, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountLoanInterest,
          -Ledger.OwnerLedgerRows[10, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast,
          Ledger.OwnerLedgerRows[9, LedgerOwner]);
{$ENDIF}
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
      end;
    6:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            Boards[0].Total := 0;
            for LoopIndex := 0 to 9 do Boards[0].Bands[LoopIndex] := 0;
            LodgingReference := LodgingReferences;
            while LodgingReference <> nil do
            begin
              with LodgingReference^.LodgingNode^ do
                Boards[0].Bands[QuantizeBaseValueBand(Fee)] :=
                  Boards[0].Bands[QuantizeBaseValueBand(Fee)] + BuildingRules^[Kind].Capacity;
              LodgingReference := LodgingReference^.Next;
            end;
            for LoopIndex := 0 to 9 do Boards[0].Total := Boards[0].Total + Boards[0].Bands[LoopIndex];
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    8:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          { The "with" is kept: dropping it changes the generated code. }
          with RegionCursor^ do UpdateRegionCompositeScores(RegionCursor);
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    10:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            RequestedTotal := 0;
            AllowedTotal := 0;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    12:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            WeightedTargetPercent := ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(BuildingRules^[Kind].BaseScore.Value,
                  NormalizeScorePercent(LongInt(Condition), 0), 0),
                NormalizeScorePercent(LongInt(DistanceLookupValue), 1), 1),
              NormalizeScorePercent(LongInt(GetCoarseMapValue(TileX, TileY)), 2), 2);
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    14:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do ValueRatioScore := ComputeBaseValueRatioScore(Fee, WeightedTargetPercent);
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    16:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            LodgingReference := LodgingReferences;
            while LodgingReference <> nil do
            begin
              with LodgingReference^.LodgingNode^ do
              begin
                MAP.FirstWeightedScore := ApplyWeightedScoreFactor(
                  ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(
                      ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(50, LongInt(CompositePercent), 3),
                        LongInt(BandCompositePercents[QuantizeBaseValueBand(Fee)]), 4),
                      NormalizeScorePercent(LongInt(ActorStatusPtr^.Ratings[TileOwnerIdMap^[TileX, TileY]]), 5), 5),
                    NormalizeScorePercent(LongInt(ActorStatusPtr^.AdvertisingLevels[TileOwnerIdMap^[TileX, TileY]]), 6), 6),
                  NormalizeScorePercent(LongInt(GlobalAccountingSlot.State^.WaveValue), 7), 7);
                MAP.SecondWeightedScore :=
                  ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(LongInt(Byte(DATEN.AccountingScoreInput)),
                      MAP.FirstWeightedScore, 9), LongInt(ValueRatioScore), 8);
                RequestedQuantity := MinInt32(BuildingRules^[Kind].Capacity,
                  (BuildingRules^[Kind].Capacity * MAP.SecondWeightedScore + 50) div PercentDivisor);
              end;
              LodgingReference := LodgingReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    18:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            LodgingReference := LodgingReferences;
            while LodgingReference <> nil do
            begin
              with LodgingReference^.LodgingNode^ do
                RegionCursor^.RequestedTotal := RegionCursor^.RequestedTotal + RequestedQuantity;
              LodgingReference := LodgingReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    20:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do AllowedTotal := MinInt32(Boards[0].CategoryValues[6], RequestedTotal);
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    22:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            LodgingReference := LodgingReferences;
            MAP.AccountingRemainder := 0;
            while LodgingReference <> nil do
            begin
              with LodgingReference^.LodgingNode^ do
                if AllowedTotal < RequestedTotal then
                begin
                  if RequestedTotal > 0 then
                  begin
                    MAP.AccountingTotal := RequestedQuantity * RegionCursor^.AllowedTotal;
                    MAP.AccountingRemainder := MAP.AccountingRemainder +
                      MAP.AccountingTotal mod RegionCursor^.RequestedTotal;
                    OccupiedGuests := MAP.AccountingTotal div RegionCursor^.RequestedTotal;
                    if MAP.AccountingRemainder >= RegionCursor^.RequestedTotal then
                    begin
                      Inc(OccupiedGuests);
                      MAP.AccountingRemainder := MAP.AccountingRemainder - RegionCursor^.RequestedTotal;
                    end;
                    OccupiedGuests := MinInt32(OccupiedGuests, BuildingRules^[Kind].Capacity);
                  end
                  else
                    OccupiedGuests := 0;
                end
                else
                  OccupiedGuests := RequestedQuantity;
              LodgingReference := LodgingReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    24:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          { The empty test is kept: dropping it changes the generated code. }
          with LodgingCursor^ do if TileOwnerIdMap^[TileX, TileY] = 1 then;
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    26:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            if BuildingRules^[Kind].ClassID = 0 then
              Ledger.OwnerLedgerRows[0, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[0, TileOwnerIdMap^[TileX, TileY]] + LongInt(OccupiedGuests) * Fee
            else
              Ledger.OwnerLedgerRows[1, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[1, TileOwnerIdMap^[TileX, TileY]] + LongInt(OccupiedGuests) * Fee;
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    28:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            if BuildingRules^[Kind].ClassID = 0 then
              Ledger.OwnerLedgerRows[4, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[4, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost
            else
              Ledger.OwnerLedgerRows[5, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[5, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost;
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    29: UBERMENU.RefreshMenu;
    30:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
          begin
            MAP.AccountingTileRating := (OccupiedGuests * MaximumPercent) div BuildingRules^[Kind].Capacity;
            if MAP.AccountingTileRating div 10 <> Integer(TileRatingMap^[TileX, TileY]) div 10 then
              MAP.AccountingRatingBandChanged := True
            else
              MAP.AccountingRatingBandChanged := False;
            for FootprintX := TileX to Footprints^[Kind].Width + TileX - 1 do
              for FootprintY := TileY to Footprints^[Kind].Height + TileY - 1 do
                TileRatingMap^[FootprintX, FootprintY] := MAP.AccountingTileRating;
            if MAP.AccountingRatingBandChanged then
            begin
              UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewTileRatingArea(TileX, TileY,
                Footprints^[Kind].Width + TileX - 1, Footprints^[Kind].Height + TileY - 1);
              if DATEN.MapOverlayFlags[DATEN.MapOverlayRating] <> 0 then
                DARSTELL.RedrawMapBetweenPoints(TileX, TileY, Footprints^[Kind].Width + TileX - 1,
                  Footprints^[Kind].Height + TileY - 1);
            end;
          end;
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    32:
      begin
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          MAP.AccountingTotal := Ledger.OwnerLedgerRows[0, LoopIndex] - Ledger.OwnerLedgerRows[4, LoopIndex] +
            Ledger.OwnerLedgerRows[1, LoopIndex] - Ledger.OwnerLedgerRows[5, LoopIndex];
          Ledger.OwnerLedgerRows[11, LoopIndex] := Ledger.OwnerLedgerRows[11, LoopIndex] + MAP.AccountingTotal;
          WORLDOBJ.AdjustActorBalance(MAP.AccountingTotal, Byte(LoopIndex));
        end;
{$IFDEF PLUS}
        for LedgerOwner := 1 to HumanCount do
        begin
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountLodgingRevenue,
            Ledger.OwnerLedgerRows[0, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountLodgingMaintenance,
            -Ledger.OwnerLedgerRows[4, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherLodgingRevenue,
            Ledger.OwnerLedgerRows[1, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherLodgingMaintenance,
            -Ledger.OwnerLedgerRows[5, LedgerOwner], LedgerOwner);
        end;
{$ELSE}
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountLodgingRevenue,
          Ledger.OwnerLedgerRows[0, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountLodgingMaintenance,
          -Ledger.OwnerLedgerRows[4, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherLodgingRevenue,
          Ledger.OwnerLedgerRows[1, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherLodgingMaintenance,
          -Ledger.OwnerLedgerRows[5, LedgerOwner]);
{$ENDIF}
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
      end;
    34:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            for LoopIndex := 0 to 9 do Boards[1].Bands[LoopIndex] := 0;
            LodgingReference := LodgingReferences;
            while LodgingReference <> nil do
            begin
              with LodgingReference^.LodgingNode^ do
              begin
                MAP.AccountingValueBandIndex := QuantizeBaseValueBand(Fee);
                RegionCursor^.Boards[1].Bands[MAP.AccountingValueBandIndex] :=
                  RegionCursor^.Boards[1].Bands[MAP.AccountingValueBandIndex] + OccupiedGuests;
              end;
              LodgingReference := LodgingReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    36:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^.Boards[1].Groups[-1] do
          begin
            Total := 0;
            for LoopIndex := 0 to 9 do Total := Total + Bands[LoopIndex];
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    38:
      begin
        with GlobalAccountingSlot.State^.GuestBoard.Groups[-1] do
        begin
          Total := 0;
          for LoopIndex := 0 to 9 do Bands[LoopIndex] := 0;
        end;
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            GlobalAccountingSlot.State^.GuestBoard.Total :=
              GlobalAccountingSlot.State^.GuestBoard.Total + Boards[1].Total;
            for LoopIndex := 0 to 9 do
              GlobalAccountingSlot.State^.GuestBoard.Bands[LoopIndex] :=
                GlobalAccountingSlot.State^.GuestBoard.Bands[LoopIndex] + Boards[1].Bands[LoopIndex];
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    40:
      begin
        for LoopIndex := 1 to 8 do WORLDOBJ.SetActorGuestCount(0, Byte(LoopIndex));
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            WORLDOBJ.SetActorGuestCount(OccupiedGuests + WORLDOBJ.GetActorGuestCount(TileOwnerIdMap^[TileX, TileY]),
              TileOwnerIdMap^[TileX, TileY]);
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    50:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do Boards[2].Groups[-1] := Boards[1].Groups[-1];
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    52:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          WORLDOBJ.TransformStatisticsVector(@RegionCursor^.Boards[2]);
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    54:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            WeightedTargetPercent := ApplyWeightedScoreFactor(
              ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor(BuildingRules^[Kind].BaseScore.Value,
                  NormalizeScorePercent(LongInt(Condition), 10), 10),
                NormalizeScorePercent(LongInt(DistanceLookupValue), 11), 11),
              NormalizeScorePercent(LongInt(GetCoarseMapValue(TileX, TileY)), 12), 12);
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    56:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
          begin
            ValueRatioScore :=
              ComputeCategoryValueRatioScore((Price * MaximumPercent) div (LongInt(BuildingRules^[Kind].Capacity) * 30),
                WeightedTargetPercent, ShortInt(DATEN.GetTileStatisticsCategory(Kind)));
            ValueBand :=
              QuantizeCategoryValueBand((Price * MaximumPercent) div (LongInt(BuildingRules^[Kind].Capacity) * 30),
                ShortInt(DATEN.GetTileStatisticsCategory(Kind)));
          end;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    57:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            ClearAccountingBoardTail(@Boards[0]);
            FacilityReference := FacilityReferences;
            while FacilityReference <> nil do
            begin
              with FacilityReference^.FacilityNode^ do
                if DATEN.ClassCategories[BuildingRules^[Kind].ClassID] = 1 then
                  Boards[0].CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand] :=
                    Boards[0].CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand] +
                    BuildingRules^[Kind].Capacity
                else if DATEN.ClassCategories[BuildingRules^[Kind].ClassID] = 2 then
                  Boards[0].CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
                    Boards[0].CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] +
                    BuildingRules^[Kind].Capacity;
              FacilityReference := FacilityReference^.Next;
            end;
            for CategoryIndex := 0 to 2 do
              for LoopIndex := 0 to 9 do
                Boards[0].CategoryRows[CategoryIndex].Total := Boards[0].CategoryRows[CategoryIndex].Total +
                  Boards[0].CategoryRows[CategoryIndex].Bands[LoopIndex];
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    58:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            FacilityReference := FacilityReferences;
            while FacilityReference <> nil do
            begin
              with FacilityReference^.FacilityNode^ do
              begin
                if DATEN.ClassCategories[BuildingRules^[Kind].ClassID] = 1 then
                  MAP.FirstWeightedScore := ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(
                      ApplyWeightedScoreFactor(
                        ApplyWeightedScoreFactor(
                          ApplyWeightedScoreFactor(50,
                            NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Total,
                              Boards[0].CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total)), 13), 13),
                          NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Bands[ValueBand],
                            Boards[0].CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand])),
                            14), 14),
                        NormalizeScorePercent(LongInt(ActorStatusPtr^.Ratings[TileOwnerIdMap^[TileX, TileY]]), 15), 15),
                      NormalizeScorePercent(LongInt(ActorStatusPtr^.AdvertisingLevels[TileOwnerIdMap^[TileX, TileY]]), 16),
                      16),
                    NormalizeScorePercent(LongInt(GlobalAccountingSlot.State^.WaveValue), 17), 17)
                else
                  MAP.FirstWeightedScore := ApplyWeightedScoreFactor(
                    ApplyWeightedScoreFactor(
                      ApplyWeightedScoreFactor(
                        ApplyWeightedScoreFactor(50,
                          NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Total,
                            Boards[0].CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))])), 18), 18),
                        NormalizeScorePercent(LongInt(ActorStatusPtr^.Ratings[TileOwnerIdMap^[TileX, TileY]]), 19), 19),
                      NormalizeScorePercent(LongInt(ActorStatusPtr^.AdvertisingLevels[TileOwnerIdMap^[TileX, TileY]]), 20),
                      20),
                    NormalizeScorePercent(LongInt(GlobalAccountingSlot.State^.WaveValue), 21), 21);
                MAP.SecondWeightedScore :=
                  ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(LongInt(Byte(DATEN.AccountingScoreInput)),
                      LongInt(ValueRatioScore), 22), MAP.FirstWeightedScore, 23);
                RequestedQuantity := MinInt32(BuildingRules^[Kind].Capacity,
                  (BuildingRules^[Kind].Capacity * MAP.SecondWeightedScore + 50) div PercentDivisor);
              end;
              FacilityReference := FacilityReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    60:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            ClearAccountingBoardTail(@Boards[2]);
            ClearAccountingBoardTail(@Boards[3]);
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    62:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            FacilityReference := FacilityReferences;
            while FacilityReference <> nil do
            begin
              with FacilityReference^.FacilityNode^ do
              begin
                CategoryIndex := ShortInt(DATEN.GetTileStatisticsCategory(Kind));
                case DATEN.ClassCategories[BuildingRules^[Kind].ClassID] of
                  1:
                    begin
                      Boards[2].CategoryRows[CategoryIndex].Total :=
                        Boards[2].CategoryRows[CategoryIndex].Total + RequestedQuantity;
                      Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand] :=
                        Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand] + RequestedQuantity;
                    end;
                  2:
                    Boards[2].CategoryValues[CategoryIndex] :=
                      Boards[2].CategoryValues[CategoryIndex] + RequestedQuantity;
                end;
              end;
              FacilityReference := FacilityReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    64:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
            for CategoryIndex := 0 to 2 do
            begin
              MAP.AccountingRemainder := 0;
              for LoopIndex := 9 downto 0 do
              begin
                Boards[3].CategoryRows[CategoryIndex].Bands[LoopIndex] := MinInt32(
                  Boards[2].CategoryRows[CategoryIndex].Bands[LoopIndex],
                  Boards[2].Bands[LoopIndex] + MAP.AccountingRemainder);
                MAP.AccountingRemainder := Boards[2].Bands[LoopIndex] + MAP.AccountingRemainder -
                  Boards[3].CategoryRows[CategoryIndex].Bands[LoopIndex];
              end;
            end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    66:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
            for CategoryIndex := 3 to 9 do
              case CategoryIndex of
                { kept: this label order is the native compare order; sorting the labels changes the generated code. }
                7, 9, 8, 6:
                  Boards[3].CategoryValues[CategoryIndex] :=
                    MinInt32(Boards[0].CategoryValues[CategoryIndex], Boards[2].Total);
              else
                Boards[3].CategoryValues[CategoryIndex] :=
                  MinInt32(Boards[2].CategoryValues[CategoryIndex], Boards[2].Total);
              end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    68:
      begin
        RegionCursor := RegionHead;
        while RegionCursor <> nil do
        begin
          with RegionCursor^ do
          begin
            for CategoryIndex := 0 to 2 do
              for LoopIndex := 0 to 9 do MAP.CategoryBandRemainders[CategoryIndex, LoopIndex] := 0;
            for CategoryIndex := 3 to 9 do MAP.CategoryRemainders[CategoryIndex] := 0;
            FacilityReference := FacilityReferences;
            while FacilityReference <> nil do
            begin
              with FacilityReference^.FacilityNode^ do
                if not (Kind in DATEN.ResetAmountBuildingKinds) and not (Kind in DATEN.RevenueRateCappedBuildingKinds) then
                begin
                  CategoryIndex := ShortInt(DATEN.GetTileStatisticsCategory(Kind));
                  case DATEN.ClassCategories[BuildingRules^[Kind].ClassID] of
                    1:
                      if Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand] =
                        Boards[3].CategoryRows[CategoryIndex].Bands[ValueBand] then
                        AllocatedQuantity := RequestedQuantity
                      else if Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand] > 0 then
                      begin
                        MAP.AccountingTotal := Boards[3].CategoryRows[CategoryIndex].Bands[ValueBand] * RequestedQuantity;
                        MAP.CategoryBandRemainders[CategoryIndex, ValueBand] :=
                          MAP.CategoryBandRemainders[CategoryIndex, ValueBand] +
                          MAP.AccountingTotal mod Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand];
                        AllocatedQuantity := MAP.AccountingTotal div
                          Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand];
                        if MAP.CategoryBandRemainders[CategoryIndex, ValueBand] >=
                          Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand] then
                        begin
                          Inc(AllocatedQuantity);
                          MAP.CategoryBandRemainders[CategoryIndex, ValueBand] :=
                            MAP.CategoryBandRemainders[CategoryIndex, ValueBand] -
                            Boards[2].CategoryRows[CategoryIndex].Bands[ValueBand];
                        end;
                        AllocatedQuantity := MinInt32(AllocatedQuantity, BuildingRules^[Kind].Capacity);
                      end;
                    2:
                      if Boards[2].CategoryValues[CategoryIndex] =
                        Boards[3].CategoryValues[CategoryIndex] then
                        AllocatedQuantity := RequestedQuantity
                      else if Boards[2].CategoryValues[CategoryIndex] > 0 then
                      begin
                        MAP.AccountingTotal := Boards[3].CategoryValues[CategoryIndex] * RequestedQuantity;
                        MAP.CategoryRemainders[CategoryIndex] :=
                          MAP.CategoryRemainders[CategoryIndex] +
                          MAP.AccountingTotal mod Boards[2].CategoryValues[CategoryIndex];
                        AllocatedQuantity := MAP.AccountingTotal div Boards[2].CategoryValues[CategoryIndex];
                        if MAP.CategoryRemainders[CategoryIndex] >= Boards[2].CategoryValues[CategoryIndex] then
                        begin
                          Inc(AllocatedQuantity);
                          MAP.CategoryRemainders[CategoryIndex] :=
                            MAP.CategoryRemainders[CategoryIndex] - Boards[2].CategoryValues[CategoryIndex];
                        end;
                        AllocatedQuantity := MinInt32(AllocatedQuantity, BuildingRules^[Kind].Capacity);
                      end;
                  end;
                end;
              FacilityReference := FacilityReference^.Next;
            end;
          end;
          RegionCursor := RegionCursor^.Next;
        end;
      end;
    70:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            AllocatedPercent := (AllocatedQuantity * MaximumPercent) div BuildingRules^[Kind].Capacity;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    71: UBERMENU.RefreshMenu;
    72:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
          begin
            MAP.AccountingTileRating := AllocatedPercent;
            if MAP.AccountingTileRating div 10 <> Integer(TileRatingMap^[TileX, TileY]) div 10 then
              MAP.AccountingRatingBandChanged := True
            else
              MAP.AccountingRatingBandChanged := False;
            for FootprintX := TileX to Footprints^[Kind].Width + TileX - 1 do
              for FootprintY := TileY to Footprints^[Kind].Height + TileY - 1 do
                TileRatingMap^[FootprintX, FootprintY] := MAP.AccountingTileRating;
            if MAP.AccountingRatingBandChanged then
            begin
              UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewTileRatingArea(TileX, TileY,
                Footprints^[Kind].Width + TileX - 1, Footprints^[Kind].Height + TileY - 1);
              if DATEN.MapOverlayFlags[DATEN.MapOverlayRating] <> 0 then
                DARSTELL.RedrawMapBetweenPoints(TileX, TileY, Footprints^[Kind].Width + TileX - 1,
                  Footprints^[Kind].Height + TileY - 1);
            end;
          end;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    74:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            if BuildingRules^[Kind].ClassID = 2 then
              Ledger.OwnerLedgerRows[2, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[2, TileOwnerIdMap^[TileX, TileY]] +
                (LongInt(AllocatedPercent) * Price + 50) div PercentDivisor
            else
              Ledger.OwnerLedgerRows[3, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[3, TileOwnerIdMap^[TileX, TileY]] +
                (LongInt(AllocatedPercent) * Price + 50) div PercentDivisor;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    76:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            if BuildingRules^[Kind].ClassID = 2 then
              Ledger.OwnerLedgerRows[6, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[6, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost
            else
              Ledger.OwnerLedgerRows[7, TileOwnerIdMap^[TileX, TileY]] :=
                Ledger.OwnerLedgerRows[7, TileOwnerIdMap^[TileX, TileY]] + BuildingPrices^[Kind].MaintenanceCost;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    78:
      begin
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          MAP.AccountingTotal := Ledger.OwnerLedgerRows[2, LoopIndex] - Ledger.OwnerLedgerRows[6, LoopIndex] +
            Ledger.OwnerLedgerRows[3, LoopIndex] - Ledger.OwnerLedgerRows[7, LoopIndex];
          Ledger.OwnerLedgerRows[11, LoopIndex] := Ledger.OwnerLedgerRows[11, LoopIndex] + MAP.AccountingTotal;
          WORLDOBJ.AdjustActorBalance(MAP.AccountingTotal, Byte(LoopIndex));
        end;
{$IFDEF PLUS}
        for LedgerOwner := 1 to HumanCount do
        begin
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountFacilityClass2Revenue,
            Ledger.OwnerLedgerRows[2, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountFacilityClass2Maintenance,
            -Ledger.OwnerLedgerRows[6, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherFacilityRevenue,
            Ledger.OwnerLedgerRows[3, LedgerOwner], LedgerOwner);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherFacilityMaintenance,
            -Ledger.OwnerLedgerRows[7, LedgerOwner], LedgerOwner);
        end;
{$ELSE}
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountFacilityClass2Revenue,
          Ledger.OwnerLedgerRows[2, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountFacilityClass2Maintenance,
          -Ledger.OwnerLedgerRows[6, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherFacilityRevenue,
          Ledger.OwnerLedgerRows[3, LedgerOwner]);
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountOtherFacilityMaintenance,
          -Ledger.OwnerLedgerRows[7, LedgerOwner]);
{$ENDIF}
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
      end;
    80:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            if (Condition > 0) and (MAP.EconomyModelState.DecayProbabilities[0] > Random(PercentDivisor)) then
              Dec(Condition);
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    82:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            if (Condition > 0) and
              (MAP.EconomyModelState.DecayProbabilities[ShortInt(DATEN.ClassCategories[BuildingRules^[Kind].ClassID])] >
                Random(PercentDivisor)) then
              Dec(Condition);
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    88:
      with ActorStatusPtr^ do
      begin
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          ClassZeroValueTotals[LoopIndex] := 0;
          ClassOneOrTwoValueTotals[LoopIndex] := 0;
        end;
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            ClassZeroValueTotals[TileOwnerIdMap^[TileX, TileY]] :=
              ClassZeroValueTotals[TileOwnerIdMap^[TileX, TileY]] + BuildingRules^[Kind].Capacity;
          LodgingCursor := LodgingCursor^.Next;
        end;
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            ClassOneOrTwoValueTotals[TileOwnerIdMap^[TileX, TileY]] :=
              ClassOneOrTwoValueTotals[TileOwnerIdMap^[TileX, TileY]] + BuildingRules^[Kind].Capacity;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    90:
      begin
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          ActorStatusPtr^.WeightedValueRatioAverages[LoopIndex] := 0;
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            ActorStatusPtr^.WeightedValueRatioAverages[TileOwnerIdMap^[TileX, TileY]] :=
              ActorStatusPtr^.WeightedValueRatioAverages[TileOwnerIdMap^[TileX, TileY]] +
              LongInt(ValueRatioScore) * BuildingRules^[Kind].Capacity;
          FacilityCursor := FacilityCursor^.Next;
        end;
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          if ActorStatusPtr^.ClassOneOrTwoValueTotals[LoopIndex] > 0 then
            ActorStatusPtr^.WeightedValueRatioAverages[LoopIndex] :=
              ActorStatusPtr^.WeightedValueRatioAverages[LoopIndex] div ActorStatusPtr^.ClassOneOrTwoValueTotals[LoopIndex]
          else
            ActorStatusPtr^.WeightedValueRatioAverages[LoopIndex] := 50;
      end;
    92:
      with ActorStatusPtr^ do
        for LoopIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
        begin
          if ClassZeroValueTotals[LoopIndex] > 0 then
            ClassCapacityRatioScores[LoopIndex] := MaxInt32(0, MinInt32(MaximumPercent,
              (ClassOneOrTwoValueTotals[LoopIndex] * 5) div ClassZeroValueTotals[LoopIndex]))
          else
            ClassCapacityRatioScores[LoopIndex] := 50;
          Ratings[LoopIndex] := BlendTowardTargetScore(BlendTowardTargetScore(LongInt(Ratings[LoopIndex]),
              NormalizeScorePercent(WeightedValueRatioAverages[LoopIndex], 36), 36),
            LongInt(ClassCapacityRatioScores[LoopIndex]), 37);
        end;
    100:
      begin
{$IFDEF PLUS}
        if LanMatch then
        begin
          CloseBankruptRivals;
          Exit;
        end;
{$ENDIF}
        for LoopIndex := 2 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
          if IsActorNewlyBankrupt(Byte(LoopIndex)) and (ActorStatusPtr^.BankruptcyEventIssuedBytes[LoopIndex] = 0) then
          begin
            ArmTimedEvent(MAP.ActorLiquidationEventIndex, LoopIndex, 0,
              (ComputeActorPropertyValue(Byte(LoopIndex)) div 5) * 3 + 1000, 0, ViewportOriginY, ViewportOriginX);
            ActorStatusPtr^.BankruptcyEventIssuedBytes[LoopIndex] := 1;
{$IFDEF ERWEITERT}
            Break;
{$ENDIF}
          end;
        if (DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] = 0) and
          (DATEN.EndingFinanceColorState[DATEN.FreeBuildModeFlag] = 0) then
        begin
          MAP.AccountingTotal := ComputeActorNetWorth(1);
          if MAP.AccountingTotal > 100000 then
            if MAP.TimedEventTablePtr^[MAP.NetWorth100kEventIndex].StartThreshold = 1 then
              ArmTimedEvent(MAP.NetWorth100kEventIndex, 1, 0, 100000, 0,
                ViewportOriginY, ViewportOriginX)
            else if MAP.AccountingTotal > 1000000 then
              if MAP.TimedEventTablePtr^[MAP.NetWorth1MEventIndex].StartThreshold = 1 then
                ArmTimedEvent(MAP.NetWorth1MEventIndex, 1, 0, 1000000, 0,
                  ViewportOriginY, ViewportOriginX)
              else if MAP.AccountingTotal > 10000000 then
                if MAP.TimedEventTablePtr^[MAP.NetWorth10MEventIndex].StartThreshold = 1 then
                  ArmTimedEvent(MAP.NetWorth10MEventIndex, 1, 0, 10000000, 0,
                    ViewportOriginY, ViewportOriginX);
        end;
      end;
    120:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          case FacilityCursor^.Kind of
            26:
              case Random(2) of
                0: AdjustOriginActorsNearClearRegionRoadTile(MAP.FirstRoadTrafficActorKind);
                1: AdjustOriginActorsNearClearRegionRoadTile(MAP.FirstRoadTrafficActorKind + 1);
              end;
            MAP.BicycleRentalTileKind:
              case Random(2) of
                0: AdjustOriginActorsNearClearRegionRoadTile(MAP.Bicycle1ActorKind);
                1: AdjustOriginActorsNearClearRegionRoadTile(MAP.Bicycle2ActorKind);
              end;
            27:
              case Random(2) of
                0: AdjustOriginActorsNearClearRegionRoadTile(MAP.FirstRoadTrafficActorKind + 2);
                1: AdjustOriginActorsNearClearRegionRoadTile(MAP.FirstRoadTrafficActorKind + 3);
              end;
            SurfRentalTileKind:
              case Random(2) of
                0: AdjustOriginActorsNearClearFlatWaterTile(MAP.Surfer1ActorKind);
                1: AdjustOriginActorsNearClearFlatWaterTile(MAP.Surfer2ActorKind);
              end;
          end;
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    130:
      begin
        LodgingCursor := LodgingHead;
        while LodgingCursor <> nil do
        begin
          with LodgingCursor^ do
            if {$IFDEF PLUS}not IsHumanCompany(TileOwnerIdMap^[TileX, TileY]){$ELSE}
              TileOwnerIdMap^[TileX, TileY] <> 1{$ENDIF} then
              if BuildingRules^[Kind].Capacity = OccupiedGuests then
                Fee := DATEN.StepFeeUp(Fee)
              else if ValueRatioScore < MaximumPercent then
                Fee := DATEN.StepFeeDown(Fee);
          LodgingCursor := LodgingCursor^.Next;
        end;
      end;
    132:
      begin
        FacilityCursor := FacilityHead;
        while FacilityCursor <> nil do
        begin
          with FacilityCursor^ do
            if {$IFDEF PLUS}not IsHumanCompany(TileOwnerIdMap^[TileX, TileY]){$ELSE}
              TileOwnerIdMap^[TileX, TileY] <> 1{$ENDIF} then
              if AllocatedPercent = MaximumPercent then
                Price := DATEN.StepPriceUp(Price, Kind)
              else if ValueRatioScore < MaximumPercent then
                Price := DATEN.StepPriceDown(Price);
          FacilityCursor := FacilityCursor^.Next;
        end;
      end;
    139:
      begin
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).RecordFinanceHistorySample;
        GELDMENU.TGeldmenuform(FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
      end;
  else
    if DATEN.ActorUpdateFlags[1] <> 0 then
      BAUEN.StepNextActorTask;
  end;
end;

{ ADDRESS: ENGLISH 0x00015332 }
{ ADDRESS: ERWEITERT 0x00015337 }
{ ADDRESS: MAIN 0x00014f64 }
procedure RunAnnualAccountingRollover;
var
  UnusedFrameWord: Word;
  { Owner 1 addresses RenovationPeriods[0]; owner 0 addresses the preceding byte. }
  RenovationPeriodByOwner: array[1..8] of Byte absolute DATEN.RenovationPeriods;
  LodgingCursor: SCHLUSS.PRegionChildCoordinatesView absolute LodgingAccountingCursor;
  FacilityCursor: SCHLUSS.PRegionChildCoordinatesView absolute FacilityAccountingCursor;
  LodgingHead: SCHLUSS.PRegionChildCoordinatesView absolute LodgingHeadOffset;
  FacilityHead: SCHLUSS.PRegionChildCoordinatesView absolute FacilityHeadOffset;
  Calendar: PCalendarState absolute GameCalendar;
begin
  with GELDMENU.TGeldmenuform(FinanceMenuFormPtr) do
  begin
    RollFinanceAccountValues;
    if DATEN.GameFeatureFlags[DATEN.FeatureAutoFinanceDisplay] <> 0 then OpenFinanceView(1);
  end;
  LodgingCursor := LodgingHead;
  while LodgingCursor <> nil do
  begin
    with LodgingCursor^ do
      if (RenovationPeriodByOwner[TileOwnerIdMap^[SignedX, SignedY]] > 0) and
        (Integer(Calendar^.GetYear) mod
          RenovationPeriodByOwner[TileOwnerIdMap^[SignedX, SignedY]] = 0) then
      begin
        if {$IFDEF PLUS}IsHumanCompany(TileOwnerIdMap^[SignedX, SignedY])
           {$ELSE}TileOwnerIdMap^[SignedX, SignedY] = 1{$ENDIF} then
        begin
          WORLDOBJ.AdjustActorBalance(-ComputeBuildingRepairCost(StructureKind, Condition),
            TileOwnerIdMap^[SignedX, SignedY]);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast,
            -ComputeBuildingRepairCost(StructureKind, Condition)
            {$IFDEF PLUS}, TileOwnerIdMap^[SignedX, SignedY]{$ENDIF});
        end;
        Condition := MAP.FullBuildingCondition;
      end;
    LodgingCursor := LodgingCursor^.Next;
  end;
  FacilityCursor := FacilityHead;
  while FacilityCursor <> nil do
  begin
    with FacilityCursor^ do
      if (RenovationPeriodByOwner[TileOwnerIdMap^[SignedX, SignedY]] > 0) and
        (Integer(Calendar^.GetYear) mod
          RenovationPeriodByOwner[TileOwnerIdMap^[SignedX, SignedY]] = 0) then
      begin
        if {$IFDEF PLUS}IsHumanCompany(TileOwnerIdMap^[SignedX, SignedY])
           {$ELSE}TileOwnerIdMap^[SignedX, SignedY] = 1{$ENDIF} then
        begin
          WORLDOBJ.AdjustActorBalance(-ComputeBuildingRepairCost(StructureKind, Condition),
            TileOwnerIdMap^[SignedX, SignedY]);
          GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast,
            -ComputeBuildingRepairCost(StructureKind, Condition)
            {$IFDEF PLUS}, TileOwnerIdMap^[SignedX, SignedY]{$ENDIF});
        end;
        Condition := MAP.FullBuildingCondition;
      end;
    FacilityCursor := FacilityCursor^.Next;
  end;
  case DATEN.EconomyDifficulty of
    DATEN.EconomyDifficultyEasy: MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit + 100000;
    DATEN.EconomyDifficultyNormal: MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit + 50000;
    DATEN.EconomyDifficultyHard: MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit + 10000;
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000156d5 }
{ ADDRESS: ERWEITERT 0x000156da }
{ ADDRESS: MAIN 0x00015307 }
procedure DispatchAccountingTick;
var
  AccountingClock: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;

{$F-}
  { ADDRESS: ENGLISH 0x000155e0 }
  { ADDRESS: ERWEITERT 0x000155e5 }
  { ADDRESS: MAIN 0x00015212 }
  procedure AdvancePlacementCountdowns;
  type
    TTimedPlacementPointerView = packed record
      case Boolean of
        False: (Value: SCHLUSS.PPlacementNode);
        True: (LowWord, HighWord: Word);
    end;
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
        if (INFOBOXU.TInfobox2(InfoBoxFormPtr).InfoBoxActive <> 0) and
          (Current.Value^.CellX <= INFOBOXU.TInfobox2(InfoBoxFormPtr).SelectedPoint.TileX) and
          (Current.Value^.CellY <= INFOBOXU.TInfobox2(InfoBoxFormPtr).SelectedPoint.TileY) and
          (GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Current.Value^.Kind].Width + Current.Value^.CellX >
            INFOBOXU.TInfobox2(InfoBoxFormPtr).SelectedPoint.TileX) and
          (GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Current.Value^.Kind].Height + Current.Value^.CellY >
            INFOBOXU.TInfobox2(InfoBoxFormPtr).SelectedPoint.TileY) then
          INFOBOXU.TInfobox2(InfoBoxFormPtr).HideInfoBox;
        WORLDOBJ.CompleteTimedPlacement(Current.Value);
      end;
      Current.Value := Following.Value;
    end;
  end;
{$F+}

begin
  if PCalendarState(GameCalendar)^.GetDay <> AccountingClock.DayMark then
  begin
    AdvancePlacementCountdowns;
    AccountingClock.DayMark := PCalendarState(GameCalendar)^.GetDay;
  end
  else
  begin
    Inc(AccountingClock.Tick);
    if (AccountingClock.Tick > 12) and (PCalendarState(GameCalendar)^.GetDay = 1) then
    begin
      AccountingClock.Tick := 0;
      if PCalendarState(GameCalendar)^.GetMonth = 1 then RunAnnualAccountingRollover;
    end;
    if (PCalendarState(GameCalendar)^.GetMonth = 1) and (AccountingClock.Tick = 5) then CheckScenarioOutcome;
    RunAccountingPhase(Word(AccountingClock.Tick));
  end;
end;

{ ADDRESS: ENGLISH 0x0001576d }
{ ADDRESS: ERWEITERT 0x00015772 }
{ ADDRESS: MAIN 0x0001539f }
procedure ReadAccountingStateFromFile(var StateFile: file);
var
  StateHeader: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
{$IFDEF WIN32}
  SavedState: TAccountingSaveStorage absolute ProgramAndAccountingStorage;
{$ELSE}
  SavedBlock: TAccountingSaveBlock absolute AccountingSaveBlockHead;
{$ENDIF}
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
  BlockRead(StateFile, {$IFDEF WIN32}SavedState.Block{$ELSE}SavedBlock{$ENDIF}, SizeOf(TAccountingSaveBlock));
  BlockRead(StateFile, AccountingSaveTailAndBoundStorage.WeightNumerators^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, AccountingSaveTailAndBoundStorage.WeightDenominators^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, AccountingSaveTailAndBoundStorage.PercentLower^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, AccountingSaveTailAndBoundStorage.PercentUpper^, SizeOf(TAccountingBoundValues));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0001588e }
{ ADDRESS: ERWEITERT 0x00015893 }
{ ADDRESS: MAIN 0x000154c0 }
procedure WriteAccountingStateToFile(var StateFile: file);
var
  StateHeader: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
{$IFDEF WIN32}
  SavedState: TAccountingSaveStorage absolute ProgramAndAccountingStorage;
{$ELSE}
  SavedBlock: TAccountingSaveBlock absolute AccountingSaveBlockHead;
{$ENDIF}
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
  BlockWrite(StateFile, {$IFDEF WIN32}SavedState.Block{$ELSE}SavedBlock{$ENDIF}, SizeOf(TAccountingSaveBlock));
  BlockWrite(StateFile, AccountingSaveTailAndBoundStorage.WeightNumerators^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, AccountingSaveTailAndBoundStorage.WeightDenominators^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, AccountingSaveTailAndBoundStorage.PercentLower^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, AccountingSaveTailAndBoundStorage.PercentUpper^, SizeOf(TAccountingBoundValues));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000159bc }
{ ADDRESS: ERWEITERT 0x000159c1 }
{ ADDRESS: MAIN 0x000155ee }
procedure LoadAccountingTablesFromFile;
var
  DataFile: Text;
  BoundIndex: ShortInt;
{$IFDEF WIN32}
  AccountingCategoryIndex: ShortInt;
{$ENDIF}
  TargetParameters: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'abrechne.dat');
  Reset(DataFile);
  for BoundIndex := 0 to High(TAccountingBoundValues) do
  begin
    ReadLn(DataFile);
    Read(DataFile, AccountingSaveTailAndBoundStorage.WeightNumerators^[BoundIndex]);
    Read(DataFile, AccountingSaveTailAndBoundStorage.WeightDenominators^[BoundIndex]);
    Read(DataFile, AccountingSaveTailAndBoundStorage.PercentLower^[BoundIndex]);
    ReadLn(DataFile, AccountingSaveTailAndBoundStorage.PercentUpper^[BoundIndex]);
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

{ ADDRESS: ENGLISH 0x00015baa }
{ ADDRESS: ERWEITERT 0x00015baf }
{ ADDRESS: MAIN 0x000157dc }
procedure InitializeAccountingTables;
var
  AccountingClock: TAccountingStateHeaderView absolute ProgramAndAccountingStorage;
begin
  GetMem(AccountingSaveTailAndBoundStorage.WeightNumerators, SizeOf(TAccountingBoundValues));
  GetMem(AccountingSaveTailAndBoundStorage.WeightDenominators, SizeOf(TAccountingBoundValues));
  GetMem(AccountingSaveTailAndBoundStorage.PercentLower, SizeOf(TAccountingBoundValues));
  GetMem(AccountingSaveTailAndBoundStorage.PercentUpper, SizeOf(TAccountingBoundValues));
  LoadAccountingTablesFromFile;
  AccountingClock.DayMark := 0;
  AccountingClock.Tick := 0;
end;

{ ADDRESS: ENGLISH 0x00015bfd }
{ ADDRESS: ERWEITERT 0x00015c02 }
{ ADDRESS: MAIN 0x0001582f }
procedure FreeAccountingTables;
begin
  FreeMem(AccountingSaveTailAndBoundStorage.WeightNumerators, SizeOf(TAccountingBoundValues));
  FreeMem(AccountingSaveTailAndBoundStorage.WeightDenominators, SizeOf(TAccountingBoundValues));
  FreeMem(AccountingSaveTailAndBoundStorage.PercentLower, SizeOf(TAccountingBoundValues));
  FreeMem(AccountingSaveTailAndBoundStorage.PercentUpper, SizeOf(TAccountingBoundValues));
end;
end.
