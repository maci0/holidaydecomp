unit ABRECHNE;
{ Reconstructed Pascal unit for German code segment 1 (22644 bytes).
  Role: abrechne.dat.
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses SysUtils;

type
  TAccountingBandRow = packed record
    Total: LongInt;
    Bands: array[0..9] of LongInt;
  end;
  TAccountingBoard = packed record
    Total: LongInt;
    Bands: array[0..9] of LongInt;
    CategoryRows: array[0..2] of TAccountingBandRow;
    CategoryValues: array[3..9] of LongInt;
  end;
  PAccountingBoard = ^TAccountingBoard;
function ComputeActorCompanyCharge(ActorIndex: Byte): LongInt;
function ComputeSelectedPropertyValueCharge: LongInt;
function ComputeBuildingRepairCost(TileKind, Condition: Byte): LongInt;
function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;
function ComputeActorNetWorth(ActorIndex: Byte): LongInt;
procedure UpdateClassZeroNodeKind36Tiles;
procedure DispatchAccountingTick;
procedure ReadAccountingStateFromFile(var StateFile: File);
procedure WriteAccountingStateToFile(var StateFile: File);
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

{$F-}
{ ADDRESS: MAIN 0x00010002 }
function IsActorBankrupt(ActorIndex: Byte): Boolean;
type
  TBankruptcyGateView = packed record
    Pad: array[0..126]of Byte;
    SkipBankruptcyCheck: array[0..255]of Byte;
  end;
  PBankruptcyGateView = ^TBankruptcyGateView;
  TBankruptcyThresholdView = packed record
    Pad: array[0..11]of Byte;
    Threshold: LongInt;
  end;
var
  Gate: PBankruptcyGateView absolute ActorStatusPtr;
  NetWorthThreshold: TBankruptcyThresholdView absolute FinanceParametersStorage;
begin
  if Gate^.SkipBankruptcyCheck[ActorIndex] <> 0 then
    IsActorBankrupt := False
  else if ActorIndex = 1 then
    IsActorBankrupt := (ComputeActorNetWorth(ActorIndex) < -NetWorthThreshold.Threshold)
      and (GetFinanceAccountValue(FinanceAccountPreviousTotal, PFinanceWindowStateView(@FinanceMenuFormPtr^)) < 0)
  else
    IsActorBankrupt := ComputeActorNetWorth(ActorIndex) < -NetWorthThreshold.Threshold;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000100a2 }
function SumActorKind109Value(ActorIndex: Byte): LongInt;
type
  PKind109ValueNode = ^TKind109ValueNode;
  TKind109ValueNode = packed record
    Kind, UnusedByteAfterKind, UnusedByteBeforeTileX: Byte;
    TileX, TileY: Integer;
    UnusedByteBeforeLink: Byte;
    Next: PKind109ValueNode;
    SummedValue: LongInt;
    UnusedWord: Integer;
    UnusedLongInt: LongInt;
  end;
var
  Head: PKind109ValueNode absolute SecondRegionChildHeadOffset;
  Cursor: PKind109ValueNode absolute SecondChildAccountingCursorOffset;
  Total: LongInt absolute AccountingTotalLowWord;
begin
  Total := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if (Kind = 109) and (TileOwnerIdMap^[TileX, TileY] = ActorIndex) then
        Total := Total + SummedValue;
    Cursor := Cursor^.Next;
  end;
  SumActorKind109Value := Total;
end;
{$F+}

{$F-}
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00010134 }
function SumActorKind0Value(Actor: Byte): LongInt;
type
  PActorValueNode = ^TActorValueNode;
  TActorValueNode = packed record
    Kind, UnusedByteAfterKind, UnusedByteBeforeTileX: Byte;
    TileX, TileY: Integer;
    UnusedByteBeforeLink: Byte;
    Next: PActorValueNode;
    UnusedValueBeforeCount: LongInt;
    Count: Integer;
    Fee: LongInt;
  end;
var
  ActorValueHead: PActorValueNode absolute FirstRegionChildHeadOffset;
  ActorValueCursor: PActorValueNode absolute FirstChildAccountingCursorOffset;
  ActorValueTotal: LongInt absolute AccountingTotalLowWord;
begin
  ActorValueTotal := 0;
  ActorValueCursor := ActorValueHead;
  while ActorValueCursor <> nil do
  begin
    with ActorValueCursor^ do
      if (Kind = 0) and (TileOwnerIdMap^[TileX, TileY] = Actor) then
        ActorValueTotal := LongInt(Count) + ActorValueTotal;
    ActorValueCursor := ActorValueCursor^.Next;
  end;
  SumActorKind0Value := ActorValueTotal;
end;
{$ENDIF}
{ ADDRESS: MAIN 0x00010134 }
function SumActorClassZeroCountsAboveFee320(ActorIndex: Byte): LongInt;
type
  PClassZeroCountNode = ^TClassZeroCountNode;
  TClassZeroCountNode = packed record
    UnusedKindByte, UnusedByteAfterKind, UnusedByteBeforeTileX: Byte;
    TileX, TileY: Integer;
    UnusedByteBeforeLink: Byte;
    Next: PClassZeroCountNode;
    UnusedValueBeforeCount: LongInt;
    Count: Integer;
    Fee: LongInt;
  end;
var
  Head: PClassZeroCountNode absolute FirstRegionChildHeadOffset;
  Cursor: PClassZeroCountNode absolute FirstChildAccountingCursorOffset;
  Total: LongInt absolute AccountingTotalLowWord;
begin
  Total := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if (TileOwnerIdMap^[TileX, TileY] = ActorIndex) and (Fee > 320) then
        Total := LongInt(Count) + Total;
    Cursor := Cursor^.Next;
  end;
  SumActorClassZeroCountsAboveFee320 := Total;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000101d2 }
function ComputeWeightedRegionScore: LongInt;
type
  PRegionScoreWeightNode = ^TRegionScoreWeightNode;
  TRegionScoreWeightNode = packed record
    Pad0: array[0..3] of Byte;
    Score: Byte;
    Pad5: array[5..849] of Byte;
    Weight: Word;
    Pad354: array[852..863] of Byte;
    Next: PRegionScoreWeightNode;
  end;
var
  WeightedSum, TotalWeight: LongInt;
  Head: PRegionScoreWeightNode absolute RegionHeadOffset;
  Cursor: PRegionScoreWeightNode absolute RegionAccountingCursorOffset;
begin
  WeightedSum := 0;
  TotalWeight := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
    begin
      WeightedSum := LongInt(Score) * Weight + WeightedSum;
      TotalWeight := LongInt(Weight) + TotalWeight;
    end;
    Cursor := Cursor^.Next;
  end;
  ComputeWeightedRegionScore := (WeightedSum + TotalWeight div 2) div TotalWeight;
end;
{$F+}

{$F-}
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00010317 }
function HasSingleRegionAtThreshold42: Boolean;
type
  PRegionThresholdNode = ^TRegionThresholdNode;
  TRegionThresholdNode = packed record
    Pad0: array[0..849] of Byte;
    Kind12AndFootprintCount: Word;
    Pad354: array[852..863] of Byte;
    Next: PRegionThresholdNode;
  end;
var
  Count: Integer;
  Head: PRegionThresholdNode absolute RegionHeadOffset;
  Cursor: PRegionThresholdNode absolute RegionAccountingCursorOffset;
begin
  Count := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if Kind12AndFootprintCount >= 42 then Inc(Count);
    Cursor := Cursor^.Next;
  end;
  HasSingleRegionAtThreshold42 := Count = 1;
end;

{ ADDRESS: ENGLISH 0x0001036e }
function HasNineScenario11Objects(Actor: Byte): Boolean;
type
  PScenario11ObjectNode = ^TScenario11ObjectNode;
  TScenario11ObjectNode = packed record
    Kind, UnusedByteAfterKind, UnusedByteBeforeTileX: Byte;
    X, Y: Integer;
    UnusedByteBeforeLink: Byte;
    Next: PScenario11ObjectNode;
    Pad0C: array[12..20] of Byte;
    CapacityPercent: Byte;
  end;
var
  Count: Integer;
  Head: PScenario11ObjectNode absolute SecondRegionChildHeadOffset;
  Cursor: PScenario11ObjectNode absolute SecondChildAccountingCursorOffset;
begin
  Count := 0;
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if (Kind in DATEN.ScenarioKindSets.Scenario11Objects) and
         (CapacityPercent >= 80) and (TileOwnerIdMap^[X, Y] = Actor) then
        Inc(Count);
    Cursor := Cursor^.Next;
  end;
  HasNineScenario11Objects := Count >= 9;
end;

{ ADDRESS: ENGLISH 0x000103fc }
function AllRegionsMeetScenario13Threshold: Boolean;
type
  PValueNode = ^TValueNode;
  TValueNode = packed record
    Kind, UnusedByteAfterKind, UnusedByteBeforeTileX: Byte;
    X, Y: Integer;
    UnusedByteBeforeLink: Byte;
    Next: PValueNode;
    Pad0C: array[12..15] of Byte;
    ContributionCount: Integer;
  end;
  PRegionNode = ^TRegionNode;
  TRegionNode = packed record
    RegionId: Word;
    Pad02: array[2..237] of Byte;
    ThresholdBase: LongInt;
    PadF2: array[242..863] of Byte;
    Next: PRegionNode;
  end;
var
  Totals: array[0..3000] of LongInt;
  RegionId: Word;
  I: Integer;
  Passed: Boolean;
  ValueHead: PValueNode absolute FirstRegionChildHeadOffset;
  ValueCursor: PValueNode absolute FirstChildAccountingCursorOffset;
  RegionHead: PRegionNode absolute RegionHeadOffset;
  RegionCursor: PRegionNode absolute RegionAccountingCursorOffset;
begin
  for I := 0 to 3000 do Totals[I] := 0;
  ValueCursor := ValueHead;
  while ValueCursor <> nil do
  begin
    with ValueCursor^ do
      if TileOwnerIdMap^[X, Y] = 1 then
      begin
        RegionId := GFX.GetRegionIdAtCell(X, Y);
        Totals[RegionId] := LongInt(ContributionCount) + Totals[RegionId];
      end;
    ValueCursor := ValueCursor^.Next;
  end;
  Passed := True;
  RegionCursor := RegionHead;
  while (RegionCursor <> nil) and Passed do
  begin
    with RegionCursor^ do
      Passed := Totals[RegionId] > ThresholdBase div 2;
    RegionCursor := RegionCursor^.Next;
  end;
  AllRegionsMeetScenario13Threshold := Passed;
end;
{$ENDIF}
{ ADDRESS: ENGLISH 0x00010555 }
{ ADDRESS: MAIN 0x00010297 }
function HasPlayerWonScenario: Boolean;
type
  TScenarioVictoryActorFlags = packed record
    Pad: array[0..127]of Byte;
    ActorFlags: array[0..7]of Byte;
  end;
  PScenarioVictoryActorFlags = ^TScenarioVictoryActorFlags;
  PScenarioFinanceHistoryView = ^TFinanceWindowStateView;
var
  ScenarioWon: Boolean;
  ActorStatus: PScenarioVictoryActorFlags absolute ActorStatusPtr;
begin
  case ShortInt(DATEN.ScenarioStateFlags[0]) of
    0: ScenarioWon := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2056;
    1: ScenarioWon := ComputeActorNetWorth(1) >= 50000000;
    2: ScenarioWon := SumRecentFinanceHistory(1, PScenarioFinanceHistoryView(@FinanceMenuFormPtr^)^) >= 120000;
    3: ScenarioWon := (ActorStatus^.ActorFlags[0] = 0)
         and (ActorStatus^.ActorFlags[1] <> 0)
         and (ActorStatus^.ActorFlags[2] <> 0)
         and (ActorStatus^.ActorFlags[3] <> 0)
         and (ActorStatus^.ActorFlags[4] <> 0)
         and (ActorStatus^.ActorFlags[5] <> 0)
         and (ActorStatus^.ActorFlags[6] <> 0)
         and (ActorStatus^.ActorFlags[7] <> 0);
    4: ScenarioWon := SumActorClassZeroCountsAboveFee320(1) >= 4000;
    5: ScenarioWon := SumActorKind109Value(1) >= 4000;
    6: ScenarioWon := (SumRecentFinanceHistory(1, PScenarioFinanceHistoryView(@FinanceMenuFormPtr^)^) >= 12000)
         and (ComputeWeightedRegionScore > 70);
{$IFDEF ENGLISH}
    8: ScenarioWon := HasSingleRegionAtThreshold42;
    9: ScenarioWon := SumActorKind0Value(1) >= 5000;
    10: ScenarioWon := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2021;
    11: ScenarioWon := HasNineScenario11Objects(1);
    12: ScenarioWon := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2001;
    13: ScenarioWon := AllRegionsMeetScenario13Threshold;
{$ENDIF}
    7: ScenarioWon := (Integer(GetCalendarYear(@PCalendarFieldsView(GameCalendar)^)) >= 2001)
         or (ComputeActorNetWorth(1) >= 1000000);
  end;
  HasPlayerWonScenario := ScenarioWon;
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x0001075f }
{ ADDRESS: MAIN 0x0001042b }
function HasPlayerLostScenario: Boolean;
type
  TScenarioLossPlayerFlagView = packed record
    Pad: array[0..127]of Byte;
    PlayerFlag: Byte;
  end;
  PScenarioLossPlayerFlagView = ^TScenarioLossPlayerFlagView;
var
  ScenarioLost: Boolean;
  PlayerStatus: PScenarioLossPlayerFlagView absolute ActorStatusPtr;
begin
  case ShortInt(DATEN.ScenarioStateFlags[0]) of
    0: begin
         ScenarioLost := IsActorBankrupt(1);
         if ScenarioLost then PlayerStatus^.PlayerFlag := 1;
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
    10: begin
          ScenarioLost := IsActorBankrupt(1);
          if ScenarioLost then PlayerStatus^.PlayerFlag := 1;
        end;
    11: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2026;
    12: begin
          ScenarioLost := IsActorBankrupt(1);
          if ScenarioLost then PlayerStatus^.PlayerFlag := 1;
        end;
    13: ScenarioLost := GetCalendarYear(@PCalendarFieldsView(GameCalendar)^) = 2026;
{$ENDIF}
    7: begin
         ScenarioLost := IsActorBankrupt(1);
         if ScenarioLost then PlayerStatus^.PlayerFlag := 1;
       end;
  end;
  HasPlayerLostScenario := ScenarioLost;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010512 }
procedure CheckScenarioOutcome;
var SessionLabel: DATEN.TSessionLabelView absolute DATEN.Data0A00;
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;
begin
  if DATEN.EndingFinanceColorState[1]=0 then
    if HasPlayerWonScenario then
    begin
      DATEN.EndingFinanceColorState[1]:=1;
      if (DATEN.ScenarioStateFlags[1]=0) and (DATEN.EndingFinanceColorState[0]=0) then
      begin
        Score.RatingScore:=DATEN.ComputePlayerRatingScore(1);
        HIGHSCOR.RecordCurrentHighScore(SessionLabel.Text,DateToStr(Date),
          GFX.FormatScaledInteger(ComputeActorNetWorth(1)),
          Score.RatingScore,@MAP.HighscoreFormPtr^);
        Score.HasRecordedHighScore:=1;
      end
      else
      begin
        Score.HasRecordedHighScore:=0;
        Score.RatingScore:=0;
      end;
      SCHLUSS.ShowGameOutcomeMovie(SCHLUSS.PEndingWindowView(MAP.EndingFormPtr)^);
    end
    else if HasPlayerLostScenario then
    begin
      DATEN.EndingFinanceColorState[1]:=0;
      Score.RatingScore:=0;
      Score.HasRecordedHighScore:=0;
      SCHLUSS.ShowGameOutcomeMovie(SCHLUSS.PEndingWindowView(MAP.EndingFormPtr)^);
    end;
end;

{$F+}

{ ADDRESS: MAIN 0x000105d9 }
function ComputeActorCompanyCharge(ActorIndex: Byte): LongInt;
type
  TAccountingStats = packed record
    Counts: array[1..60] of Byte;
    Amounts: array[0..255] of LongInt;
  end;
  PAccountingStats = ^TAccountingStats;
  TAccountingMultiplier = packed record
    Pad: array[0..3] of Byte;
    Value: LongInt;
  end;
var
  Multiplier: TAccountingMultiplier absolute FinanceParametersStorage;
begin
  ComputeActorCompanyCharge := PAccountingStats(ActorStatusPtr)^.Amounts[ActorIndex] * PAccountingStats(
    ActorStatusPtr)^.Counts[ActorIndex]
    * Multiplier.Value;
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
type
  TRepairPriceView = packed record
    Price: LongInt;
    Pad: array[4..15] of Byte;
  end;
  TRepairPrices = array[0..255] of TRepairPriceView;
  PRepairPrices = ^TRepairPrices;
var
  RepairRate: LongInt absolute FinanceParametersStorage;
begin
  ComputeBuildingRepairCost := (PRepairPrices(BuildingPricesPtr)^[TileKind].Price * ((127 - Integer(Condition)) *
    RepairRate)) div 1000;
end;

{$F-}
{ ADDRESS: MAIN 0x000106b6 }
function ComputeClampedHalfPercentRatio(Numerator, Denominator: LongInt): Byte;
const
  MaximumPercent = 100;
begin
  if Denominator > 0 then
    ComputeClampedHalfPercentRatio := MinInt32(MaximumPercent, MaxInt32(0, (Numerator * 50) div Denominator))
  else
    ComputeClampedHalfPercentRatio := 0;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010709 }
function InterpolateCategoryTargetValue(Percent: Byte; CategoryIndex: ShortInt): LongInt;
type
  TCategoryTargetBounds = packed record
    Pad: array[0..19] of Byte;
    Lower, Upper: array[0..10] of LongInt;
  end;
const
  PercentDivisor = 100;
var
  TargetBounds: TCategoryTargetBounds absolute ProgramAndAccountingStorage;
begin
  InterpolateCategoryTargetValue := (LongInt(Percent) * (TargetBounds.Upper[CategoryIndex] -
    TargetBounds.Lower[CategoryIndex]))
    div PercentDivisor
    + TargetBounds.Lower[CategoryIndex];
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010776 }
function ComputeCategoryValueRatioScore(ActualValue: LongInt; Percent, CategoryIndex: Byte): Byte;
const
  MaximumPercent = 100;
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010829 }
function InterpolateBaseTargetValue(Percent: Byte): LongInt;
type
  TBaseTargetParameters = packed record
    Pad: array[0..7] of Byte;
    Base: LongInt;
    Gap: array[0..3] of Byte;
    TargetRange: LongInt;
  end;
const
  PercentDivisor = 100;
var
  TargetParameters: TBaseTargetParameters absolute ProgramAndAccountingStorage;
begin
  InterpolateBaseTargetValue := (LongInt(Percent) * TargetParameters.TargetRange) div PercentDivisor + TargetParameters.Base;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010863 }
function ComputeBaseValueRatioScore(ActualValue: LongInt; Percent: Byte): Byte;
const
  MaximumPercent = 100;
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010907 }
function QuantizeCategoryValueBand(Value: LongInt; CategoryIndex: ShortInt): Byte;
type
  TCategoryTargetBounds = packed record
    Pad: array[0..19] of Byte;
    Lower, Upper: array[0..10] of LongInt;
  end;
var
  TargetBounds: TCategoryTargetBounds absolute ProgramAndAccountingStorage;
begin
  QuantizeCategoryValueBand := MinInt32(9, MaxInt32(0,
    ((Value - TargetBounds.Lower[CategoryIndex]) * 10) div TargetBounds.Upper[CategoryIndex] -
      TargetBounds.Lower[CategoryIndex]));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0001097f }
function QuantizeBaseValueBand(Value: LongInt): Byte;
type
  TBaseTargetParameters = packed record
    Pad: array[0..7] of Byte;
    Base: LongInt;
    Gap: array[0..3] of Byte;
    TargetRange: LongInt;
  end;
var
  TargetParameters: TBaseTargetParameters absolute ProgramAndAccountingStorage;
begin
  QuantizeBaseValueBand := MinInt32(9, MaxInt32(0, ((Value - TargetParameters.Base) * 10) div TargetParameters.TargetRange));
end;
{$F+}

{$F-}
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010a56 }
function ComputeBuildingCurrentValue(BuildingNode: Pointer): LongInt;
type
  TBuildingValueNodeView = packed record
    Kind, PositiveDivisorMultiplier: Byte;
    Pad: array[2..6] of Byte;
    FallbackMultiplier: Byte;
  end;
  PBuildingValueNodeView = ^TBuildingValueNodeView;
  TBuildingBasePriceView = packed record
    Value: LongInt;
    Pad: array[4..15] of Byte;
  end;
  TBuildingBasePrices = array[0..255] of TBuildingBasePriceView;
  PBuildingBasePrices = ^TBuildingBasePrices;
  TBuildingValueDivisorView = packed record
    Pad: array[0..7] of Byte;
    Value: Integer;
    Rest: array[10..19] of Byte;
  end;
  TBuildingValueDivisors = array[0..255] of TBuildingValueDivisorView;
  PBuildingValueDivisors = ^TBuildingValueDivisors;
const
  FallbackDivisor = 127;
begin
  with PBuildingValueNodeView(BuildingNode)^ do
    if PBuildingValueDivisors(BuildingAttributesPtr)^[Kind].Value > 0 then
      ComputeBuildingCurrentValue := (PBuildingBasePrices(BuildingPricesPtr)^[Kind].Value * PositiveDivisorMultiplier) div
    PBuildingValueDivisors(BuildingAttributesPtr)^[Kind].Value
    else
      ComputeBuildingCurrentValue := (PBuildingBasePrices(BuildingPricesPtr)^[Kind].Value * FallbackMultiplier)
        div FallbackDivisor;
end;
{$F+}

{ ADDRESS: MAIN 0x00010b0b }
function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;
type
  PLinkedBuildingValueNode = ^TLinkedBuildingValueNode;
  TLinkedBuildingValueNode = packed record
    Kind, PositiveDivisorMultiplier, UnusedByteBeforeTileX: Byte;
    TileX, TileY: Integer;
    FallbackMultiplier: Byte;
    Next: PLinkedBuildingValueNode;
  end;
  PLinkedTilePriceNode = ^TLinkedTilePriceNode;
  TLinkedTilePriceNode = packed record
    UnusedPrefixByte: Byte;
    TileX, TileY: Integer;
    Pad5: array[0..1] of Byte;
    Kind, UnusedByteBeforeLink: Byte;
    Next: PLinkedTilePriceNode;
  end;
  TBuildingBasePriceView = packed record
    Value: LongInt;
    Pad: array[4..15] of Byte;
  end;
  TBuildingBasePrices = array[0..255] of TBuildingBasePriceView;
  PBuildingBasePrices = ^TBuildingBasePrices;
var
  HeadA: PLinkedBuildingValueNode absolute FirstRegionChildHeadOffset;
  HeadB: PLinkedBuildingValueNode absolute SecondRegionChildHeadOffset;
  HeadC: PLinkedTilePriceNode absolute PlacementHeadOffset;
  CursorA: PLinkedBuildingValueNode absolute FirstChildAccountingCursorOffset;
  CursorB: PLinkedBuildingValueNode absolute SecondChildAccountingCursorOffset;
  CursorC: PLinkedTilePriceNode absolute PlacementValueCursorStorage;
  Total: LongInt absolute AccountingTotalLowWord;
begin
  Total := 0;
  CursorA := HeadA;
  while CursorA <> nil do
  begin
    with CursorA^ do
      if TileOwnerIdMap^[TileX, TileY] = ActorIndex then
        Total := ComputeBuildingCurrentValue(CursorA) + Total;
    CursorA := CursorA^.Next;
  end;
  CursorB := HeadB;
  while CursorB <> nil do
  begin
    with CursorB^ do
      if TileOwnerIdMap^[TileX, TileY] = ActorIndex then
        Total := ComputeBuildingCurrentValue(CursorB) + Total;
    CursorB := CursorB^.Next;
  end;
  CursorC := HeadC;
  while CursorC <> nil do
  begin
    with CursorC^ do
      if TileOwnerIdMap^[TileX, TileY] = ActorIndex then
        Total := PBuildingBasePrices(BuildingPricesPtr)^[Kind].Value + Total;
    CursorC := CursorC^.Next;
  end;
  ComputeActorPropertyValue := Total;
end;

{ ADDRESS: MAIN 0x00010c6e }
function ComputeActorNetWorth(ActorIndex: Byte): LongInt;
var
  Base, Delta: LongInt;
begin
  Base := ClampNonNegative(ComputeActorPropertyValue(ActorIndex));
  Delta := GetActorBalance(ActorIndex) - WORLDOBJ.GetActorLoanBalance(ActorIndex);
  if Delta > 0 then
  begin
    if (MaxLongInt - Delta - Base) < 0 then
      ComputeActorNetWorth := MaxLongInt
    else
      ComputeActorNetWorth := Base + Delta;
  end
  else
    ComputeActorNetWorth := Base + Delta;
end;

{$F-}
{ ADDRESS: MAIN 0x00010d10 }
function NormalizeScorePercent(Score: LongInt; BoundsIndex: ShortInt): LongInt;
type
  TScoreBoundValues = array[0..0] of LongInt;
  PScoreBoundValues = ^TScoreBoundValues;
  TScoreBoundTableView = packed record
    Pad: array[0..59] of Byte;
    Lower, Upper, PercentLower, PercentUpper: PScoreBoundValues;
  end;
const
  MaximumPercent = 100;
var
  Bounds: TScoreBoundTableView absolute AccountingSaveTailAndBoundStorage;
begin
  if (Bounds.PercentLower^[BoundsIndex] = 0) and (Bounds.PercentUpper^[BoundsIndex] = MaximumPercent) then
    NormalizeScorePercent := MaxInt32(0, MinInt32(MaximumPercent, Score))
  else
    NormalizeScorePercent := MaxInt32(0, MinInt32(MaximumPercent,
      ((Score - Bounds.PercentLower^[BoundsIndex]) * MaximumPercent)
      div (Bounds.PercentUpper^[BoundsIndex] - Bounds.PercentLower^[BoundsIndex])));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010de9 }
function ApplyWeightedScoreFactor(Score, Factor: LongInt; WeightIndex: ShortInt): LongInt;
type
  TScoreBoundValues = array[0..0] of LongInt;
  PScoreBoundValues = ^TScoreBoundValues;
  TScoreBoundTableView = packed record
    Pad: array[0..59] of Byte;
    Lower, Upper, PercentLower, PercentUpper: PScoreBoundValues;
  end;
const
  MaximumPercent = 100;
var
  Bounds: TScoreBoundTableView absolute AccountingSaveTailAndBoundStorage;
begin
  ApplyWeightedScoreFactor := MaxInt32(0, MinInt32(MaximumPercent,
    (((Bounds.Upper^[WeightIndex] - Bounds.Lower^[WeightIndex]) * Score)
      + ((Bounds.Lower^[WeightIndex] * Score * Factor) div 50)) div Bounds.Upper^[WeightIndex]));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010ea1 }
function BlendTowardTargetScore(CurrentScore, TargetScore: LongInt; WeightIndex: ShortInt): LongInt;
type
  TScoreBoundValues = array[0..0] of LongInt;
  PScoreBoundValues = ^TScoreBoundValues;
  TScoreBoundTableView = packed record
    Pad: array[0..59] of Byte;
    Lower, Upper, PercentLower, PercentUpper: PScoreBoundValues;
  end;
const
  MaximumPercent = 100;
var
  Bounds: TScoreBoundTableView absolute AccountingSaveTailAndBoundStorage;
begin
  BlendTowardTargetScore := MaxInt32(0, MinInt32(MaximumPercent,
    CurrentScore + (((TargetScore - CurrentScore) * Bounds.Lower^[WeightIndex] + (Bounds.Upper^[WeightIndex] div 2))
      div Bounds.Upper^[WeightIndex])));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00010f37 }
procedure UpdateRegionCompositeScores(RegionState:Pointer);
type
  TRegionScoredChildView=packed record
    Kind:Byte;
    Pad1:array[1..19]of Byte;
    Group:Byte;
    Pad15:array[21..25]of Byte;
    Units:Byte;
  end;
  PRegionScoredChildView=^TRegionScoredChildView;
  PRegionScoredChildLink=^TRegionScoredChildLink;
  TRegionScoredChildLink=packed record
    Data:PRegionScoredChildView;
    Next:PRegionScoredChildLink;
  end;
  TRegionCompositeScoreView=packed record
    Pad0:array[0..2]of Byte;
    TileCountBalancePercent,CompositePercent:Byte;
    BandCompositePercents:array[0..9]of Byte;
    WeightedMeanPercent:Byte;
    BandScoreInputs:array[0..9]of Byte;
    Pad1A:array[26..33]of Byte;
    Amount22:LongInt;
    Amounts26:array[0..9]of LongInt;
    Rows:array[0..2]of TAccountingBandRow;
    Weight27InputTotal,Weight26InputTotal,Weight28InputTotal,UnusedInputTotal,Weight29InputTotal,
      Weight30InputTotal,Weight31InputTotal:LongInt;
    PadEE:array[238..849]of Byte;
    LandTileCount,Kind12AndFootprintCount,SecondaryRegionCount:Word;
    Pad358:array[856..859]of Byte;
    List:PRegionScoredChildLink;
  end;
  PRegionCompositeScoreView=^TRegionCompositeScoreView;
  TAccountingKind=packed record
    Pad0:array[0..5]of Byte;
    Weight:Integer;
    Pad8:array[0..1]of Byte;
    Category:Word;
    PadC:array[12..19]of Byte;
  end;
  TAccountingKinds=array[0..0]of TAccountingKind;
  PAccountingKinds=^TAccountingKinds;
var
  Temp:LongInt;
  LocalRows:array[0..2]of TAccountingBandRow;
  J:ShortInt;
  Numerator,Denominator:TAccountingBandRow;
  I:Integer;
  Cursor:PRegionScoredChildLink absolute RegionScoreLinkCursorOffset;
begin
  if RegionState<>nil then
    with PRegionCompositeScoreView(RegionState)^ do
    begin
      if LandTileCount>0 then
      begin
        Temp:=LongInt(Kind12AndFootprintCount)-LongInt(SecondaryRegionCount);
        Temp:=50+(Temp*50) div LandTileCount;
        TileCountBalancePercent:=MaxInt32(MinInt32(Temp,100),0);
      end
      else TileCountBalancePercent:=50;
      Numerator.Total:=0;
      Denominator.Total:=0;
      for I:=0 to 9 do
      begin
        Numerator.Bands[I]:=0;
        Denominator.Bands[I]:=0;
      end;
      Cursor:=List;
      while Cursor<>nil do
      begin
        with Cursor^.Data^ do
          case DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category] of
            1:begin
                Numerator.Bands[Group]:=Numerator.Bands[Group]+LongInt(Group)*PAccountingKinds(
            BuildingAttributesPtr)^[Kind].Weight;
                Denominator.Bands[Group]:=Denominator.Bands[Group]+PAccountingKinds(BuildingAttributesPtr)^[Kind].Weight;
              end;
            2:begin
                Numerator.Total:=Numerator.Total+LongInt(Units)*PAccountingKinds(BuildingAttributesPtr)^[Kind].Weight;
                Denominator.Total:=Denominator.Total+PAccountingKinds(BuildingAttributesPtr)^[Kind].Weight;
              end;
          end;
        Cursor:=Cursor^.Next;
      end;
      if Denominator.Total>0 then WeightedMeanPercent:=Numerator.Total div Denominator.Total
      else WeightedMeanPercent:=50;
      for I:=0 to 9 do
        if Denominator.Bands[I]>0 then WeightedMeanPercent:=Numerator.Bands[I] div Denominator.Bands[I]
        else WeightedMeanPercent:=50;
      if Amount22>0 then
        CompositePercent:=ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(50,TileCountBalancePercent,24),NormalizeScorePercent(
  WeightedMeanPercent,25),25),
 NormalizeScorePercent((Weight26InputTotal*50) div Amount22,26),26),
 NormalizeScorePercent((Weight27InputTotal*50) div Amount22,27),27),
 NormalizeScorePercent((Weight28InputTotal*50) div Amount22,28),28),
 NormalizeScorePercent((Weight29InputTotal*50) div Amount22,29),29),
 NormalizeScorePercent((Weight30InputTotal*50) div Amount22,30),30),
 NormalizeScorePercent((Weight31InputTotal*50) div Amount22,31),31)
      else CompositePercent:=TileCountBalancePercent;
      if Amount22>0 then
      begin
        for J:=0 to 2 do
        begin
          LocalRows[J]:=Rows[J];
          WORLDOBJ.TransformStatisticsVector(@LocalRows[J]);
        end;
        for I:=0 to 9 do
          if Amounts26[I]>0 then
            BandCompositePercents[I]:=ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(
ApplyWeightedScoreFactor(50,NormalizeScorePercent(BandScoreInputs[I],32),32),
 NormalizeScorePercent((Rows[0].Bands[I]*50) div Amounts26[I],33),33),
 NormalizeScorePercent((Rows[1].Bands[I]*50) div Amounts26[I],34),34),
 NormalizeScorePercent((Rows[2].Bands[I]*50) div Amounts26[I],35),35)
          else BandCompositePercents[I]:=50;
      end
      else
        for I:=0 to 9 do BandCompositePercents[I]:=50;
    end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x000115dd }
procedure AdjustOriginActorsNearClearRegionTile(ActorKind: Word);
type
  TOriginActorAllocationView = packed record
    Pad0: array[0..2]of Byte;
    case Byte of
      0: (OriginTileX, OriginTileY: Integer; Pad7: array[7..20]of Byte; ActorThresholdInput: Byte);
      1: (PackedOrigin: LongInt);
  end;
  POriginActorAllocationView = ^TOriginActorAllocationView;
var
  X, Y, ActiveActorCount: Integer;
  Root: POriginActorAllocationView absolute SecondChildAccountingCursorOffset;
begin
  with Root^ do
  begin
  ActiveActorCount := PrimaryActorTileStateMap^[OriginTileX, OriginTileY];
  if ActiveActorCount = 255 then
    ActiveActorCount := 0;
  if (Integer(ActorThresholdInput) - 1) div 20 >= ActiveActorCount then
  begin
    if FindClearRegionTileDistance(10, OriginTileX, OriginTileY,
         OriginTileX + 1, OriginTileY + 1, @Y, @X) <> TileDistanceNotFound then
      if ANIM.TrySpawnOriginLinkedActor(PackedOrigin, X, Y, ActorKind) then
        PrimaryActorTileStateMap^[OriginTileX, OriginTileY] := ActiveActorCount + 1;
  end
  else if ((Integer(ActorThresholdInput) - 1) div 20 < ActiveActorCount - 1) and (ActiveActorCount <> 0) then
    RemoveFirstOriginLinkedActor(OriginTileY, OriginTileX);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000116be }
procedure AdjustOriginActorsNearClearType2Tile(ActorKind: Word);
type
  TOriginActorAllocationView = packed record
    Pad0: array[0..2]of Byte;
    case Byte of
      0: (OriginTileX, OriginTileY: Integer; Pad7: array[7..20]of Byte; ActorThresholdInput: Byte);
      1: (PackedOrigin: LongInt);
  end;
  POriginActorAllocationView = ^TOriginActorAllocationView;
var
  X, Y, ActiveActorCount: Integer;
  Root: POriginActorAllocationView absolute SecondChildAccountingCursorOffset;
begin
  with Root^ do
  begin
  ActiveActorCount := PrimaryActorTileStateMap^[OriginTileX, OriginTileY];
  if ActiveActorCount = 255 then
    ActiveActorCount := 0;
  if (Integer(ActorThresholdInput) - 1) div 20 >= ActiveActorCount then
  begin
    if FindClearType2TileDistance(10, OriginTileX, OriginTileY,
         OriginTileX + 1, OriginTileY + 1, @Y, @X) <> TileDistanceNotFound then
      if ANIM.TrySpawnOriginLinkedActor(PackedOrigin, X, Y, ActorKind) then
        PrimaryActorTileStateMap^[OriginTileX, OriginTileY] := ActiveActorCount + 1;
  end
  else if ((Integer(ActorThresholdInput) - 1) div 20 < ActiveActorCount - 1) and (ActiveActorCount <> 0) then
    RemoveFirstOriginLinkedActor(OriginTileY, OriginTileX);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0001179f }
function IsClearGroundTileInRegion(RegionId: Word; X, Y: Integer): Boolean;
var
  Flag: Boolean;
begin
  Flag := False;
  if IsValidMapPoint(X, Y) and (GetRegionIdAtCell(X, Y) = RegionId)
    and (TerrainBaseKindMap^[X, Y] = 0) and (TerrainSlopeKindMap^[X, Y] = 16)
    and (StructureTileKindMap^[X, Y] = 255) and (TileOwnerIdMap^[X, Y] = 0)
    and (TerrainHeightMap^[X, Y] = 1) then
    Flag := True;
  IsClearGroundTileInRegion := Flag;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011848 }
function FindClearGroundAroundFootprint(AnchorY, AnchorX: Integer; var Position: LongInt): Boolean;
type
  TFootprintDimensions = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TFootprintDimensionTable = array[0..255] of TFootprintDimensions;
  PFootprintDimensionTable = ^TFootprintDimensionTable;
  TPackedSearchPosition = packed record
    TileX, TileY: Integer;
  end;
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
  EndX := PFootprintDimensionTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[StartX, StartY]]
    .Width + StartX - 1;
  EndY := PFootprintDimensionTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[StartX, StartY]]
    .Height + StartY - 1;
  RegionId := GetRegionIdAtCell(StartX, StartY);
  Found := False;
  Radius := 1;
  while (not Found) and (Radius <= MaximumSearchRadius) do
  begin
    X := StartX - Radius;
    while (not Found) and (X <= EndX + Radius) do
    begin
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
    while (not Found) and (Y <= EndY + Radius - 1) do
    begin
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
    TPackedSearchPosition(Position).TileX := X;
    TPackedSearchPosition(Position).TileY := Y;
  end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x000119ea }
procedure AddKind36TileNearNode;
type
  TKind36TilePosition = packed record TileX, TileY: Integer; end;
  TKind36TileInsertionView = packed record
    Pad0: array[0..2]of Byte;
    AnchorTileX,AnchorTileY: Integer;
    Pad7: array[7..18]of Byte;
    TilePositions: array[0..5]of LongInt;
    TileCount: Byte;
  end;
  PKind36TileInsertionView = ^TKind36TileInsertionView;
var
  NewTilePosition: LongInt;
  Node: PKind36TileInsertionView absolute FirstChildAccountingCursorOffset;
begin
  with Node^ do
    if FindClearGroundAroundFootprint(AnchorTileY, AnchorTileX, NewTilePosition) then
    begin
      SetTileKind36(TKind36TilePosition(NewTilePosition).TileY, TKind36TilePosition(NewTilePosition).TileX,
        TileOwnerIdMap^[AnchorTileX,AnchorTileY]);
      Inc(TileCount);
      TilePositions[TileCount] := NewTilePosition;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011a52 }
procedure RemoveLastStoredKind36Tile;
type
  TKind36TileRemovalView = packed record
    Pad: array[0..18] of Byte;
    TilePositions: array[0..5] of LongInt;
    TileCount: Byte;
  end;
  PKind36TileRemovalView = ^TKind36TileRemovalView;
var
  Node: PKind36TileRemovalView absolute FirstChildAccountingCursorOffset;
begin
  with Node^ do
  begin
    ClearMiddleTileAtPosition(TilePositions[TileCount]);
    Dec(TileCount);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011a81 }
procedure RandomizeStoredKind36TileVariant;
type
  TKind36TilePosition = packed record TileX, TileY: Integer; end;
  TKind36TileVariantView = packed record
    Pad0: array[0..18]of Byte;
    TilePositions: array[0..5]of TKind36TilePosition;
    TileCount: Byte;
  end;
  PKind36TileVariantView = ^TKind36TileVariantView;
  TKind36VariantRangeView = packed record
    Pad: array[0..575]of Byte;
    RandomVariantRange: Word;
  end;
  PKind36VariantRangeView = ^TKind36VariantRangeView;
var
  Node: PKind36TileVariantView absolute FirstChildAccountingCursorOffset;
begin
  with Node^ do
    with TilePositions[Random(TileCount) + 1] do
    begin
      TileVisualVariantMap^[TileX, TileY] := Random(PKind36VariantRangeView(
        TileRenderDefinitionsPtr)^.RandomVariantRange);
      RedrawMapRect(TileX, TileY, 1, 1);
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00011aea }
procedure AdjustStoredKind36TileCount(TargetCount: Byte);
type
  TKind36TileCountView = packed record
    Pad: array[0..42]of Byte;
    TileCount: Byte;
  end;
  PKind36TileCountView = ^TKind36TileCountView;
var
  Node: PKind36TileCountView absolute FirstChildAccountingCursorOffset;
begin
  with Node^ do
    if TileCount < TargetCount then
      AddKind36TileNearNode
    else if TileCount > TargetCount then
      RemoveLastStoredKind36Tile
    else
      case Random(5) of
        0: if TargetCount < 5 then AddKind36TileNearNode;
        1: if TargetCount > 0 then RemoveLastStoredKind36Tile;
      else
        if TargetCount > 0 then RandomizeStoredKind36TileVariant;
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x00011b4b }
procedure UpdateClassZeroNodeKind36Tiles;
type
  PClassZeroKind36WalkNode = ^TClassZeroKind36WalkNode;
  TClassZeroKind36WalkNode = packed record
    Pad0: array[0..7]of Byte;
    Next: PClassZeroKind36WalkNode;
    PadC: array[12..15]of Byte;
    ClassZeroCount: Integer;
  end;
var
  Head: PClassZeroKind36WalkNode absolute FirstRegionChildHeadOffset;
  Cursor: PClassZeroKind36WalkNode absolute FirstChildAccountingCursorOffset;
begin
  Cursor := Head;
  while Cursor <> nil do
  begin
    with Cursor^ do
      if Random(30) = 0 then
        case ClassZeroCount of
          0..2: AdjustStoredKind36TileCount(0);
          3..10: AdjustStoredKind36TileCount(1);
          11..30: AdjustStoredKind36TileCount(2);
          31..60: AdjustStoredKind36TileCount(3);
          61..110: AdjustStoredKind36TileCount(4);
        else
          AdjustStoredKind36TileCount(5);
        end;
    Cursor := Cursor^.Next;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00011bf7 }
procedure RunAccountingPhase(Phase:Word);
type
  PRegionAccountingState=^TRegionAccountingState;PAccountingNodeA=^TAccountingNodeA;PAccountingNodeB=^TAccountingNodeB;
  PAccountingRefA=^TAccountingRefA;PAccountingRefB=^TAccountingRefB;
  TAccountingBoardView=packed record
    case Boolean of False:(Full:TAccountingBoard);True:(FirstBandRow:TAccountingBandRow);
  end;
  TRegionAccountingState=packed record
    UnusedLeadingByte:Byte;Pad1:array[0..1]of Byte;TileCountBalancePercent,CompositePercent:Byte;
    BandCompositePercents:array[0..9]of Byte;WeightedMeanPercent:Byte;BandScoreInputs:array[0..9]of Byte;
    RequestedTotal,AllowedTotal:LongInt;Boards:array[0..3]of TAccountingBoardView;
    LandTileCount,Kind12AndFootprintCount,SecondaryRegionCount:Word;
    FirstChildReferences:PAccountingRefA;SecondChildReferences:PAccountingRefB;Next:PRegionAccountingState;
  end;
  TAccountingNodeA=packed record
    Kind,WeightedTargetPercent,UnresolvedScoreInput:Byte;TileX,TileY:Integer;Condition:Byte;Next:PAccountingNodeA;
    RequestedQuantity:LongInt;AllocatedQuantity:Integer;Fee:LongInt;ValueRatioScore:Byte;
  end;
  TAccountingNodeB=packed record
    Kind,WeightedTargetPercent,UnresolvedScoreInput:Byte;TileX,TileY:Integer;Condition:Byte;Next:PAccountingNodeB;
    AllocatedQuantity,RequestedQuantity:LongInt;ValueBand,CapacityPercent:Byte;Price:LongInt;ValueRatioScore:Byte;
  end;
  TAccountingRefA=packed record Data:PAccountingNodeA;Next:PAccountingRefA;end;
  TAccountingRefB=packed record Data:PAccountingNodeB;Next:PAccountingRefB;end;
  TAccountingPhaseStorageView=packed record
    Pad0:array[0..103]of Byte;OwnerLedgerRows:array[0..11,0..7]of LongInt;
    Pad4C6A:array[0..19]of Byte;CurrentState:PRegionAccountingState;
    FirstChildReferenceCursor:PAccountingRefA;SecondChildReferenceCursor:PAccountingRefB;
      FirstChildCursor:PAccountingNodeA;SecondChildCursor:PAccountingNodeB;
    Pad4C92:array[0..3]of Byte;Temp:LongInt;Pad4C9A:array[0..3]of Byte;
    Remainder:LongInt;Pad4CA2:array[0..3]of Byte;ValueBandIndex:Byte;Pad4CA7:Byte;
    I,J,K:Integer;CategoryIndex:ShortInt;Pad4CAF:Byte;
    CategoryBandRemainders:array[0..2,0..9]of LongInt;CategoryRemainders:array[3..9]of LongInt;
    TileRating:Integer;RatingBandChanged:Boolean;Pad4D47:Byte;FirstWeightedScore,SecondWeightedScore:LongInt;
  end;
  TAccountingInit=packed record
    Pad0:array[0..23]of Byte;Blocked1,Blocked2:set of Byte;
    Pad1458:array[0..32]of Byte;Owners:Byte;
  end;
  TAccountingFinancial=packed record Pad0:array[0..3]of Byte;Fixed:LongInt;
    Pad64FE:array[0..15]of Byte;Wear:array[0..3]of Byte;end;
  TAccountingPlayerStats=packed record
    Counts:array[1..8]of Byte;Averages:array[1..8]of LongInt;
    Smoothed:array[1..8]of Byte;Rates:array[1..8]of Byte;
    Pad38:array[0..7]of Byte;CountA,CountB:array[1..8]of LongInt;
    Issued:array[1..8]of Byte;
  end;
  PAccountingPlayerStats=^TAccountingPlayerStats;
  TGlobalAccountingView = packed record
    Prefix: array[0..205] of Byte;
    SecondBoard: TAccountingBoardView;
    UnresolvedScoreInputByte: Byte;
  end;
  PGlobalAccountingView=^TGlobalAccountingView;
  TAccountingCoeff=packed record V0,V4,V8,VC:LongInt;end;
  TAccountingCoeffs=array[0..0]of TAccountingCoeff;PAccountingCoeffs=^TAccountingCoeffs;
  TAccountingKind=packed record Pad0:array[0..5]of Byte;V6,V8:Integer;Category:Word;
    PadC:array[0..7]of Byte;end;
  TAccountingKinds=array[0..0]of TAccountingKind;PAccountingKinds=^TAccountingKinds;
  TAccountingFootprintView=packed record Pad0:array[0..5]of Byte;Width,Height:Integer;
    PadA:array[0..5]of Byte;end;
  TAccountingFootprintViews=array[0..0]of TAccountingFootprintView;PAccountingFootprintViews=^TAccountingFootprintViews;
  TAccountingViewport=packed record Value:Byte;end;PAccountingViewport=^TAccountingViewport;
  TAccountingNotice=packed record Status:LongInt;Pad4:array[0..47]of Byte;end;
  TAccountingNotices=array[0..18]of TAccountingNotice;PAccountingNotices=^TAccountingNotices;
  TGlobalAccountingSlotView=packed record Pad0:array[0..1]of Byte;State:Pointer;end;
var
  G:TAccountingPhaseStorageView absolute ProgramAndAccountingStorage;
  Init:TAccountingInit absolute DATEN.Data1400;
  Financial:TAccountingFinancial absolute EconomyModelStorage;
  RootState:PRegionAccountingState absolute RegionHeadOffset;
  RootA:PAccountingNodeA absolute FirstRegionChildHeadOffset;RootB:PAccountingNodeB absolute SecondRegionChildHeadOffset;
  GlobalAccountingSlot:TGlobalAccountingSlotView absolute GlobalStatisticsSlotStorage;
  Notices:Pointer absolute TimedEventTableStorage;
begin
  case Phase of
    2:begin
      for G.I:=1 to Init.Owners do
      begin
        G.OwnerLedgerRows[0,G.I]:=0;
        G.OwnerLedgerRows[1,G.I]:=0;
        G.OwnerLedgerRows[2,G.I]:=0;
        G.OwnerLedgerRows[3,G.I]:=0;
        G.OwnerLedgerRows[4,G.I]:=0;
        G.OwnerLedgerRows[5,G.I]:=0;
        G.OwnerLedgerRows[6,G.I]:=0;
        G.OwnerLedgerRows[7,G.I]:=0;
        G.OwnerLedgerRows[8,G.I]:=0;
        G.OwnerLedgerRows[9,G.I]:=0;
        G.OwnerLedgerRows[10,G.I]:=0;
        G.OwnerLedgerRows[11,G.I]:=0;
      end;
    end;
    4:begin
      G.OwnerLedgerRows[8,1]:=ComputeActorCompanyCharge(1);
      G.OwnerLedgerRows[9,1]:=-ComputeSelectedPropertyValueCharge;
      G.OwnerLedgerRows[10,1]:=WORLDOBJ.GetActorLoanInterestCharge(1);
      for G.I:=2 to Init.Owners do G.OwnerLedgerRows[10,G.I]:=WORLDOBJ.GetActorLoanInterestCharge(Byte(G.I)) div 6;
      G.OwnerLedgerRows[9,1]:=G.OwnerLedgerRows[9,1]-Financial.Fixed;
      for G.I:=1 to Init.Owners do
      begin
        G.Temp:=-G.OwnerLedgerRows[10,G.I]+G.OwnerLedgerRows[9,G.I]-G.OwnerLedgerRows[8,G.I];
        G.OwnerLedgerRows[11,G.I]:=G.OwnerLedgerRows[11,G.I]+G.Temp;
        WORLDOBJ.AdjustActorBalance(G.Temp,Byte(G.I));
      end;
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger8,-G.OwnerLedgerRows[8,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger10,-G.OwnerLedgerRows[10,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,G.OwnerLedgerRows[9,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    end;
    6:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          Boards[0].Full.Total:=0;
          for G.I:=0 to 9 do Boards[0].Full.Bands[G.I]:=0;
          G.FirstChildReferenceCursor:=FirstChildReferences;
          while G.FirstChildReferenceCursor<>nil do
          begin
            with G.FirstChildReferenceCursor^.Data^ do
              Boards[0].Full.Bands[QuantizeBaseValueBand(Fee)]:=Boards[0].Full.Bands[QuantizeBaseValueBand(Fee)]
                +PAccountingKinds(BuildingAttributesPtr)^[Kind].V6;
            G.FirstChildReferenceCursor:=G.FirstChildReferenceCursor^.Next;
          end;
          for G.I:=0 to 9 do Boards[0].Full.Total:=Boards[0].Full.Total+Boards[0].Full.Bands[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    8:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do UpdateRegionCompositeScores(G.CurrentState);
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    10:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do begin RequestedTotal:=0;AllowedTotal:=0;end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    12:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
          WeightedTargetPercent:=ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(
            PAccountingKinds(BuildingAttributesPtr)^[Kind].V8,
            NormalizeScorePercent(LongInt(Condition),0),0),NormalizeScorePercent(LongInt(UnresolvedScoreInput),1),1),
            NormalizeScorePercent(LongInt(GetCoarseMapValue(TileX,TileY)),2),2);
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    14:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do ValueRatioScore:=ComputeBaseValueRatioScore(Fee,WeightedTargetPercent);
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    16:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.FirstChildReferenceCursor:=FirstChildReferences;
          while G.FirstChildReferenceCursor<>nil do
          begin
            with G.FirstChildReferenceCursor^.Data^ do
            begin
              G.FirstWeightedScore:=ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(50,LongInt(CompositePercent),3),LongInt(
        BandCompositePercents[QuantizeBaseValueBand(Fee)]),4),
       NormalizeScorePercent(LongInt(PAccountingPlayerStats(ActorStatusPtr)^.Rates[TileOwnerIdMap^[TileX,TileY]]),5),5),
       NormalizeScorePercent(LongInt(PAccountingPlayerStats(ActorStatusPtr)^.Counts[TileOwnerIdMap^[TileX,TileY]]),6),6),
       NormalizeScorePercent(LongInt(PGlobalAccountingView(GlobalAccountingSlot.State)^.UnresolvedScoreInputByte),7),7);
              G.SecondWeightedScore:=ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(LongInt(Byte(
    DATEN.AccountingScoreInput)),
    G.FirstWeightedScore,9),
                LongInt(ValueRatioScore),8);
              RequestedQuantity:=MinInt32(PAccountingKinds(BuildingAttributesPtr)^[Kind].V6,
                (PAccountingKinds(BuildingAttributesPtr)^[Kind].V6*G.SecondWeightedScore+50) div 100);
            end;
            G.FirstChildReferenceCursor:=G.FirstChildReferenceCursor^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    18:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
        G.FirstChildReferenceCursor:=FirstChildReferences;
        while G.FirstChildReferenceCursor<>nil do
        begin
          with G.FirstChildReferenceCursor^.Data^ do
            G.CurrentState^.RequestedTotal:=G.CurrentState^.RequestedTotal+RequestedQuantity;
          G.FirstChildReferenceCursor:=G.FirstChildReferenceCursor^.Next;
        end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    20:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do AllowedTotal:=MinInt32(Boards[0].Full.CategoryValues[6],RequestedTotal);
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    22:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.FirstChildReferenceCursor:=FirstChildReferences;
          G.Remainder:=0;
          while G.FirstChildReferenceCursor<>nil do
          begin
            with G.FirstChildReferenceCursor^.Data^ do
              if AllowedTotal<RequestedTotal then
              begin
                if RequestedTotal>0 then
                begin
                  G.Temp:=RequestedQuantity*G.CurrentState^.AllowedTotal;
                  G.Remainder:=G.Remainder+G.Temp mod G.CurrentState^.RequestedTotal;
                  AllocatedQuantity:=G.Temp div G.CurrentState^.RequestedTotal;
                  if G.Remainder>=G.CurrentState^.RequestedTotal then
                  begin
                    Inc(AllocatedQuantity);
                    G.Remainder:=G.Remainder-G.CurrentState^.RequestedTotal;
                  end;
                  AllocatedQuantity:=MinInt32(AllocatedQuantity,PAccountingKinds(BuildingAttributesPtr)^[Kind].V6);
                end
                else AllocatedQuantity:=0;
              end
              else AllocatedQuantity:=RequestedQuantity;
            G.FirstChildReferenceCursor:=G.FirstChildReferenceCursor^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    24:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do if TileOwnerIdMap^[TileX,TileY]=1 then;
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    26:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
          if PAccountingKinds(BuildingAttributesPtr)^[Kind].Category=0 then
            G.OwnerLedgerRows[0,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[0,TileOwnerIdMap^[TileX,
    TileY]]+LongInt(AllocatedQuantity)*Fee
          else G.OwnerLedgerRows[1,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[1,TileOwnerIdMap^[TileX,
    TileY]]+LongInt(AllocatedQuantity)*Fee;
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    28:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
          if PAccountingKinds(BuildingAttributesPtr)^[Kind].Category=0 then
            G.OwnerLedgerRows[4,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[4,TileOwnerIdMap^[TileX,TileY]]+
            PAccountingCoeffs(
              BuildingPricesPtr)^[Kind].V4
          else G.OwnerLedgerRows[5,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[5,TileOwnerIdMap^[TileX,TileY]]
            +PAccountingCoeffs(
            BuildingPricesPtr)^[Kind].V4;
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    29:begin
      UBERMENU.RefreshMenu;
    end;
    30:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
        begin
          G.TileRating:=(AllocatedQuantity*100) div PAccountingKinds(BuildingAttributesPtr)^[Kind].V6;
          if G.TileRating div 10<>Integer(TileRatingMap^[TileX,TileY]) div 10 then G.RatingBandChanged:=True
          else G.RatingBandChanged:=False;
          for G.J:=TileX to PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Width+TileX-1 do
            for G.K:=TileY to PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Height+TileY-1 do
              TileRatingMap^[G.J,G.K]:=G.TileRating;
          if G.RatingBandChanged then
          begin
            UEMAP2.RefreshOverviewMode4Area(TileX,TileY,PAccountingFootprintViews(
            TileRenderDefinitionsPtr)^[Kind].Width+TileX-1,
              PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Height+TileY-1,
            @PAccountingViewport(OverviewMapFormPtr)^);
            if DATEN.MapOverlayFlags[1]<>0 then
              DARSTELL.RedrawMapBetweenPoints(TileX,TileY,PAccountingFootprintViews(
            TileRenderDefinitionsPtr)^[Kind].Width+TileX-1,
                PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Height+TileY-1);
          end;
        end;
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    32:begin
      for G.I:=1 to Init.Owners do
      begin
        G.Temp:=G.OwnerLedgerRows[0,G.I]-G.OwnerLedgerRows[4,G.I]+G.OwnerLedgerRows[1,G.I]-G.OwnerLedgerRows[5,G.I];
        G.OwnerLedgerRows[11,G.I]:=G.OwnerLedgerRows[11,G.I]+G.Temp;
        WORLDOBJ.AdjustActorBalance(G.Temp,Byte(G.I));
      end;
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger0,G.OwnerLedgerRows[0,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger4,-G.OwnerLedgerRows[4,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger1,G.OwnerLedgerRows[1,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger5,-G.OwnerLedgerRows[5,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    end;
    34:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          for G.I:=0 to 9 do Boards[1].Full.Bands[G.I]:=0;
          G.FirstChildReferenceCursor:=FirstChildReferences;
          while G.FirstChildReferenceCursor<>nil do
          begin
            with G.FirstChildReferenceCursor^.Data^ do
            begin
              G.ValueBandIndex:=QuantizeBaseValueBand(Fee);
              G.CurrentState^.Boards[1].Full.Bands[G.ValueBandIndex]:=
    G.CurrentState^.Boards[1].Full.Bands[G.ValueBandIndex]+AllocatedQuantity;
            end;
            G.FirstChildReferenceCursor:=G.FirstChildReferenceCursor^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    36:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^.Boards[1].FirstBandRow do
        begin
          Total:=0;
          for G.I:=0 to 9 do Total:=Total+Bands[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    38:begin
      with PGlobalAccountingView(GlobalAccountingSlot.State)^.SecondBoard.FirstBandRow do
      begin
        Total:=0;
        for G.I:=0 to 9 do Bands[G.I]:=0;
      end;
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          PGlobalAccountingView(GlobalAccountingSlot.State)^.SecondBoard.Full.Total :=
            PGlobalAccountingView(GlobalAccountingSlot.State)^.SecondBoard.Full.Total+
        Boards[1].Full.Total;
          for G.I:=0 to 9 do
            PGlobalAccountingView(GlobalAccountingSlot.State)^.SecondBoard.Full.Bands[G.I] :=
              PGlobalAccountingView(GlobalAccountingSlot.State)^.SecondBoard.Full.Bands[G.I]+Boards[1].Full.Bands[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    40:begin
      for G.I:=1 to 8 do WORLDOBJ.SetActorClassZeroCount(0,Byte(G.I));
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
          WORLDOBJ.SetActorClassZeroCount(AllocatedQuantity+WORLDOBJ.GetActorClassZeroCount(TileOwnerIdMap^[TileX,TileY]),
            TileOwnerIdMap^[TileX,TileY]);
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    50:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do Boards[2].FirstBandRow:=Boards[1].FirstBandRow;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    52:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        WORLDOBJ.TransformStatisticsVector(@G.CurrentState^.Boards[2]);
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    54:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          WeightedTargetPercent:=ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(
            PAccountingKinds(BuildingAttributesPtr)^[Kind].V8,
            NormalizeScorePercent(LongInt(Condition),10),10),NormalizeScorePercent(LongInt(UnresolvedScoreInput),11),11),
            NormalizeScorePercent(LongInt(GetCoarseMapValue(TileX,TileY)),12),12);
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    56:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
        begin
          ValueRatioScore:=ComputeCategoryValueRatioScore((Price*100) div (LongInt(PAccountingKinds(BuildingAttributesPtr)
            ^[Kind].V6)*30),WeightedTargetPercent,
            ShortInt(DATEN.GetTileStatisticsCategory(Kind)));
          ValueBand:=QuantizeCategoryValueBand((Price*100) div (LongInt(PAccountingKinds(BuildingAttributesPtr)^[
            Kind].V6)*30),
            ShortInt(DATEN.GetTileStatisticsCategory(Kind)));
        end;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    57:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          ClearAccountingBoardTail(@Boards[0]);
          G.SecondChildReferenceCursor:=SecondChildReferences;
          while G.SecondChildReferenceCursor<>nil do
          begin
            with G.SecondChildReferenceCursor^.Data^ do
              if DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category]=1 then
                Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand]:=
                  Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand]+
                  PAccountingKinds(BuildingAttributesPtr)^[Kind].V6
              else if DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category]=2 then
                Boards[0].Full.CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]:=
                  Boards[0].Full.CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]+PAccountingKinds(
    BuildingAttributesPtr)^[Kind].V6;
            G.SecondChildReferenceCursor:=G.SecondChildReferenceCursor^.Next;
          end;
          for G.CategoryIndex:=0 to 2 do
            for G.I:=0 to 9 do
              Boards[0].Full.CategoryRows[G.CategoryIndex].Total:=Boards[0].Full.CategoryRows[G.CategoryIndex].Total+
                Boards[0].Full.CategoryRows[G.CategoryIndex].Bands[G.I];
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    58:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.SecondChildReferenceCursor:=SecondChildReferences;
          while G.SecondChildReferenceCursor<>nil do
          begin
            with G.SecondChildReferenceCursor^.Data^ do
            begin
              if DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category]=1 then
    G.FirstWeightedScore:=ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(50,NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Full.Total,
        Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total)),13),13),
       NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Full.Bands[ValueBand],
        Boards[0].Full.CategoryRows[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Bands[ValueBand])),14),14),
       NormalizeScorePercent(LongInt(PAccountingPlayerStats(ActorStatusPtr)^.Rates[TileOwnerIdMap^[TileX,TileY]]),15),15),
       NormalizeScorePercent(LongInt(PAccountingPlayerStats(ActorStatusPtr)^.Counts[TileOwnerIdMap^[TileX,TileY]]),16),16),
       NormalizeScorePercent(LongInt(PGlobalAccountingView(GlobalAccountingSlot.State)^.UnresolvedScoreInputByte),17),17)
              else G.FirstWeightedScore:=ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(
      ApplyWeightedScoreFactor(50,NormalizeScorePercent(LongInt(ComputeClampedHalfPercentRatio(Boards[2].Full.Total,
        Boards[0].Full.CategoryValues[ShortInt(DATEN.GetTileStatisticsCategory(Kind))])),18),18),
       NormalizeScorePercent(LongInt(PAccountingPlayerStats(ActorStatusPtr)^.Rates[TileOwnerIdMap^[TileX,TileY]]),19),19),
       NormalizeScorePercent(LongInt(PAccountingPlayerStats(ActorStatusPtr)^.Counts[TileOwnerIdMap^[TileX,TileY]]),20),20),
       NormalizeScorePercent(LongInt(PGlobalAccountingView(GlobalAccountingSlot.State)^.UnresolvedScoreInputByte),21),21);
              G.SecondWeightedScore:=ApplyWeightedScoreFactor(ApplyWeightedScoreFactor(LongInt(Byte(
    DATEN.AccountingScoreInput)),
                LongInt(ValueRatioScore),22),G.FirstWeightedScore,23);
              RequestedQuantity:=MinInt32(PAccountingKinds(BuildingAttributesPtr)^[Kind].V6,
                (PAccountingKinds(BuildingAttributesPtr)^[Kind].V6*G.SecondWeightedScore+50) div 100);
            end;
            G.SecondChildReferenceCursor:=G.SecondChildReferenceCursor^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    60:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          ClearAccountingBoardTail(@Boards[2]);
          ClearAccountingBoardTail(@Boards[3]);
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    62:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          G.SecondChildReferenceCursor:=SecondChildReferences;
          while G.SecondChildReferenceCursor<>nil do
          begin
            with G.SecondChildReferenceCursor^.Data^ do
            begin
              G.CategoryIndex:=ShortInt(DATEN.GetTileStatisticsCategory(Kind));
              case DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category] of
                1:begin
                  Boards[2].Full.CategoryRows[G.CategoryIndex].Total:=
                    Boards[2].Full.CategoryRows[G.CategoryIndex].Total+RequestedQuantity;
                  Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand]:=
                    Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand]+RequestedQuantity;
                end;
                2:Boards[2].Full.CategoryValues[G.CategoryIndex]:=
                    Boards[2].Full.CategoryValues[G.CategoryIndex]+RequestedQuantity;
              end;
            end;
            G.SecondChildReferenceCursor:=G.SecondChildReferenceCursor^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    64:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          for G.CategoryIndex:=0 to 2 do
          begin
            G.Remainder:=0;
            for G.I:=9 downto 0 do
            begin
              Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[G.I]:=MinInt32(
                Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[G.I],Boards[2].Full.Bands[G.I]+G.Remainder);
              G.Remainder:=Boards[2].Full.Bands[G.I]+G.Remainder-Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[G.I];
            end;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    66:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
          for G.CategoryIndex:=3 to 9 do
            case G.CategoryIndex of
              7,9,8,6:Boards[3].Full.CategoryValues[G.CategoryIndex]:=MinInt32(Boards[0].Full.CategoryValues[G.CategoryIndex],
    Boards[2].Full.Total);
            else
              Boards[3].Full.CategoryValues[G.CategoryIndex]:=MinInt32(Boards[2].Full.CategoryValues[G.CategoryIndex],
    Boards[2].Full.Total);
            end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    68:begin
      G.CurrentState:=RootState;
      while G.CurrentState<>nil do
      begin
        with G.CurrentState^ do
        begin
          for G.CategoryIndex:=0 to 2 do
            for G.I:=0 to 9 do G.CategoryBandRemainders[G.CategoryIndex,G.I]:=0;
          for G.CategoryIndex:=3 to 9 do G.CategoryRemainders[G.CategoryIndex]:=0;
          G.SecondChildReferenceCursor:=SecondChildReferences;
          while G.SecondChildReferenceCursor<>nil do
          begin
            with G.SecondChildReferenceCursor^.Data^ do
              if not (Kind in Init.Blocked2) and not (Kind in Init.Blocked1) then
              begin
                G.CategoryIndex:=ShortInt(DATEN.GetTileStatisticsCategory(Kind));
                case DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category] of
                  1:begin
                    if Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand]=
                      Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] then
                      AllocatedQuantity:=RequestedQuantity
                    else if Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand]>0 then
                    begin
                      G.Temp:=Boards[3].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand]*RequestedQuantity;
                      G.CategoryBandRemainders[G.CategoryIndex,ValueBand]:=G.CategoryBandRemainders[G.CategoryIndex,
    ValueBand]+
                        G.Temp mod Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand];
                      AllocatedQuantity:=G.Temp div Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand];
                      if G.CategoryBandRemainders[G.CategoryIndex,
    ValueBand]>=Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand] then
                      begin
                        Inc(AllocatedQuantity);
                        G.CategoryBandRemainders[G.CategoryIndex,ValueBand]:=G.CategoryBandRemainders[G.CategoryIndex,
    ValueBand]-
                          Boards[2].Full.CategoryRows[G.CategoryIndex].Bands[ValueBand];
                      end;
                      AllocatedQuantity:=MinInt32(AllocatedQuantity,PAccountingKinds(BuildingAttributesPtr)^[Kind].V6);
                    end;
                  end;
                  2:begin
                    if Boards[2].Full.CategoryValues[G.CategoryIndex]=Boards[3].Full.CategoryValues[G.CategoryIndex]
    then AllocatedQuantity:=RequestedQuantity
                    else if Boards[2].Full.CategoryValues[G.CategoryIndex]>0 then
                    begin
                      G.Temp:=Boards[3].Full.CategoryValues[G.CategoryIndex]*RequestedQuantity;
                      G.CategoryRemainders[G.CategoryIndex]:=G.CategoryRemainders[G.CategoryIndex]+G.Temp mod
    Boards[2].Full.CategoryValues[G.CategoryIndex];
                      AllocatedQuantity:=G.Temp div Boards[2].Full.CategoryValues[G.CategoryIndex];
                      if G.CategoryRemainders[G.CategoryIndex]>=Boards[2].Full.CategoryValues[G.CategoryIndex] then
                      begin
                        Inc(AllocatedQuantity);
                        G.CategoryRemainders[G.CategoryIndex]:=
    G.CategoryRemainders[G.CategoryIndex]-Boards[2].Full.CategoryValues[G.CategoryIndex];
                      end;
                      AllocatedQuantity:=MinInt32(AllocatedQuantity,PAccountingKinds(BuildingAttributesPtr)^[Kind].V6);
                    end;
                  end;
                end;
              end;
            G.SecondChildReferenceCursor:=G.SecondChildReferenceCursor^.Next;
          end;
        end;
        G.CurrentState:=G.CurrentState^.Next;
      end;
    end;
    70:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          CapacityPercent:=(AllocatedQuantity*100) div PAccountingKinds(BuildingAttributesPtr)^[Kind].V6;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    71:begin
      UBERMENU.RefreshMenu;
    end;
    72:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
        begin
          G.TileRating:=CapacityPercent;
          if G.TileRating div 10<>Integer(TileRatingMap^[TileX,TileY]) div 10 then G.RatingBandChanged:=True
          else G.RatingBandChanged:=False;
          for G.J:=TileX to PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Width+TileX-1 do
            for G.K:=TileY to PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Height+TileY-1 do
              TileRatingMap^[G.J,G.K]:=G.TileRating;
          if G.RatingBandChanged then
          begin
            UEMAP2.RefreshOverviewMode4Area(TileX,TileY,PAccountingFootprintViews(
            TileRenderDefinitionsPtr)^[Kind].Width+TileX-1,
              PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Height+TileY-1,
            @PAccountingViewport(OverviewMapFormPtr)^);
            if DATEN.MapOverlayFlags[1]<>0 then
              DARSTELL.RedrawMapBetweenPoints(TileX,TileY,PAccountingFootprintViews(
            TileRenderDefinitionsPtr)^[Kind].Width+TileX-1,
                PAccountingFootprintViews(TileRenderDefinitionsPtr)^[Kind].Height+TileY-1);
          end;
        end;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;

    end;
    74:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          if PAccountingKinds(BuildingAttributesPtr)^[Kind].Category=2 then
            G.OwnerLedgerRows[2,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[2,TileOwnerIdMap^[TileX,TileY]]+(
    LongInt(CapacityPercent)*Price+50) div 100
          else G.OwnerLedgerRows[3,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[3,TileOwnerIdMap^[TileX,TileY]]+(
    LongInt(CapacityPercent)*Price+50) div 100;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    76:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          if PAccountingKinds(BuildingAttributesPtr)^[Kind].Category=2 then
            G.OwnerLedgerRows[6,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[6,TileOwnerIdMap^[TileX,TileY]]+
            PAccountingCoeffs(
              BuildingPricesPtr)^[Kind].V4
          else G.OwnerLedgerRows[7,TileOwnerIdMap^[TileX,TileY]]:=G.OwnerLedgerRows[7,TileOwnerIdMap^[TileX,TileY]]
            +PAccountingCoeffs(
            BuildingPricesPtr)^[Kind].V4;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    78:begin
      for G.I:=1 to Init.Owners do
      begin
        G.Temp:=G.OwnerLedgerRows[2,G.I]-G.OwnerLedgerRows[6,G.I]+G.OwnerLedgerRows[3,G.I]-G.OwnerLedgerRows[7,G.I];
        G.OwnerLedgerRows[11,G.I]:=G.OwnerLedgerRows[11,G.I]+G.Temp;
        WORLDOBJ.AdjustActorBalance(G.Temp,Byte(G.I));
      end;
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger2,G.OwnerLedgerRows[2,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger6,-G.OwnerLedgerRows[6,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger3,G.OwnerLedgerRows[3,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.AddFinanceAccountValue(FinanceAccountLedger7,-G.OwnerLedgerRows[7,1],
        @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);

    end;
    80:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
          if (Condition>0) and (Financial.Wear[0]>Word(Random(100))) then Dec(Condition);
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    82:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          if (Condition>0) and
            (Financial.Wear[ShortInt(DATEN.ClassCategories[PAccountingKinds(BuildingAttributesPtr)^[Kind].Category])
              ]>Word(Random(100)))
        then Dec(Condition);
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    88:begin
      with PAccountingPlayerStats(ActorStatusPtr)^ do
      begin
        for G.I:=1 to Init.Owners do begin CountA[G.I]:=0;CountB[G.I]:=0;end;
        G.FirstChildCursor:=RootA;
        while G.FirstChildCursor<>nil do
        begin
          with G.FirstChildCursor^ do CountA[TileOwnerIdMap^[TileX,TileY]]:=CountA[TileOwnerIdMap^[TileX,
    TileY]]+PAccountingKinds(BuildingAttributesPtr)^[Kind].V6;
          G.FirstChildCursor:=G.FirstChildCursor^.Next;
        end;
        G.SecondChildCursor:=RootB;
        while G.SecondChildCursor<>nil do
        begin
          with G.SecondChildCursor^ do CountB[TileOwnerIdMap^[TileX,TileY]]:=CountB[TileOwnerIdMap^[TileX,
    TileY]]+PAccountingKinds(BuildingAttributesPtr)^[Kind].V6;
          G.SecondChildCursor:=G.SecondChildCursor^.Next;
        end;
      end;
    end;
    90:begin
      for G.I:=1 to Init.Owners do PAccountingPlayerStats(ActorStatusPtr)^.Averages[G.I]:=0;
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          PAccountingPlayerStats(ActorStatusPtr)^.Averages[TileOwnerIdMap^[TileX,TileY]]:=PAccountingPlayerStats(
            ActorStatusPtr)
            ^.Averages[TileOwnerIdMap^[TileX,TileY]]+
        LongInt(ValueRatioScore)*PAccountingKinds(BuildingAttributesPtr)^[Kind].V6;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
      for G.I:=1 to Init.Owners do
        if PAccountingPlayerStats(ActorStatusPtr)^.CountB[G.I]>0 then
          PAccountingPlayerStats(ActorStatusPtr)^.Averages[G.I]:=PAccountingPlayerStats(ActorStatusPtr)^.Averages[G.I] div
        PAccountingPlayerStats(ActorStatusPtr)^.CountB[G.I]
        else PAccountingPlayerStats(ActorStatusPtr)^.Averages[G.I]:=50;
    end;
    92:begin
      with PAccountingPlayerStats(ActorStatusPtr)^ do
        for G.I:=1 to Init.Owners do
        begin
          if CountA[G.I]>0 then Smoothed[G.I]:=MaxInt32(0,MinInt32(100,(CountB[G.I]*5) div CountA[G.I]))
          else Smoothed[G.I]:=50;
          Rates[G.I]:=BlendTowardTargetScore(BlendTowardTargetScore(LongInt(Rates[G.I]),
            NormalizeScorePercent(Averages[G.I],36),36),
        LongInt(Smoothed[G.I]),37);
        end;
    end;
    100:begin
      for G.I:=2 to Init.Owners do
        if IsActorBankrupt(Byte(G.I)) and (PAccountingPlayerStats(ActorStatusPtr)^.Issued[G.I]=0) then
        begin

{$IFDEF ENGLISH}
TIMEEVNT.ArmTimedEvent
{$ELSE}
DATEN.ArmTimedEvent
{$ENDIF}
(10,G.I,0,(ComputeActorPropertyValue(Byte(G.I)) div 5)*3+1000,0,ViewportOriginY,
            ViewportOriginX);
          PAccountingPlayerStats(ActorStatusPtr)^.Issued[G.I]:=1;
        end;
      if (DATEN.ScenarioStateFlags[1]=0) and (DATEN.EndingFinanceColorState[0]=0) then
      begin
        G.Temp:=ComputeActorNetWorth(1);
        if G.Temp>100000 then
          if PAccountingNotices(Notices)^[12].Status=1 then
{$IFDEF ENGLISH}
TIMEEVNT.ArmTimedEvent
{$ELSE}
DATEN.ArmTimedEvent
{$ENDIF}
(12,1,0,100000,0,ViewportOriginY,ViewportOriginX)
          else if G.Temp>1000000 then
            if PAccountingNotices(Notices)^[16].Status=1 then
{$IFDEF ENGLISH}
TIMEEVNT.ArmTimedEvent
{$ELSE}
DATEN.ArmTimedEvent
{$ENDIF}
(16,1,0,1000000,0,ViewportOriginY,
              ViewportOriginX)
            else if G.Temp>10000000 then
              if PAccountingNotices(Notices)^[18].Status=1 then
{$IFDEF ENGLISH}
TIMEEVNT.ArmTimedEvent
{$ELSE}
DATEN.ArmTimedEvent
{$ENDIF}
(18,1,0,10000000,0,ViewportOriginY,
                ViewportOriginX);
      end;
    end;
    120:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        case G.SecondChildCursor^.Kind of
          26:case Random(2) of 0:AdjustOriginActorsNearClearRegionTile(17);1:AdjustOriginActorsNearClearRegionTile(18);end;
          10:case Random(2) of 0:AdjustOriginActorsNearClearRegionTile(21);1:AdjustOriginActorsNearClearRegionTile(22);end;
          27:case Random(2) of 0:AdjustOriginActorsNearClearRegionTile(19);1:AdjustOriginActorsNearClearRegionTile(20);end;
          109:case Random(2) of 0:AdjustOriginActorsNearClearType2Tile(32);1:AdjustOriginActorsNearClearType2Tile(33);end;
        end;
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    130:begin
      G.FirstChildCursor:=RootA;
      while G.FirstChildCursor<>nil do
      begin
        with G.FirstChildCursor^ do
          if TileOwnerIdMap^[TileX,TileY]<>1 then
            if PAccountingKinds(BuildingAttributesPtr)^[Kind].V6=AllocatedQuantity then Fee:=DATEN.StepFeeUp(Fee)
            else if ValueRatioScore<100 then Fee:=DATEN.StepFeeDown(Fee);
        G.FirstChildCursor:=G.FirstChildCursor^.Next;
      end;
    end;
    132:begin
      G.SecondChildCursor:=RootB;
      while G.SecondChildCursor<>nil do
      begin
        with G.SecondChildCursor^ do
          if TileOwnerIdMap^[TileX,TileY]<>1 then
            if CapacityPercent=100 then Price:=DATEN.StepPriceUp(Price,Kind)
            else if ValueRatioScore<100 then Price:=DATEN.StepPriceDown(Price);
        G.SecondChildCursor:=G.SecondChildCursor^.Next;
      end;
    end;
    139:begin
      GELDMENU.RecordFinanceHistorySample(@GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
      GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    end;
  else
    if DATEN.ActorUpdateFlags[1]<>0 then BAUEN.StepNextActorTask;
  end;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00014f64 }
procedure RunAnnualAccountingRollover;
type
  TAccountingAccount=packed record
    Data:GELDMENU.TFinanceInteractionView;
  end;
  PAccountingAccount=^TAccountingAccount;
  PAccountingExpiry=^TAccountingExpiry;
  TAccountingExpiry=packed record
    Kind:Byte;
    Pad1:array[0..1]of Byte;
    X,Y:Integer;
    State:Byte;
    Next:PAccountingExpiry;
  end;
  TAccountingPeriods=packed record
    Pad0:array[0..104]of Byte;
    Values:array[0..0]of Byte;
  end;
  TAccountingBalance=packed record
    Pad0:array[0..11]of Byte;
    Value:LongInt;
  end;
var
  Reserved:Word;
  Periods:TAccountingPeriods absolute DATEN.PadData1200_00CA;
  Balance:TAccountingBalance absolute FinanceParametersStorage;
  CursorA:PAccountingExpiry absolute FirstChildAccountingCursorOffset;
  CursorB:PAccountingExpiry absolute SecondChildAccountingCursorOffset;
  RootA:PAccountingExpiry absolute FirstRegionChildHeadOffset;
  RootB:PAccountingExpiry absolute SecondRegionChildHeadOffset;
begin
  with PAccountingAccount(FinanceMenuFormPtr)^ do
  begin
    GELDMENU.RollFinanceAccountValues(GELDMENU.PFinanceWindowStateView(@Data));
    if DATEN.GameFeatureFlags[4]<>0 then GELDMENU.OpenFinanceView(1,Data);
  end;
  CursorA:=RootA;
  while CursorA<>nil do
  begin
    with CursorA^ do
      if (Periods.Values[TileOwnerIdMap^[X,Y]]>0) and
        (Integer(GetCalendarYear(@PCalendarFieldsView(GameCalendar)^)) mod Periods.Values[TileOwnerIdMap^[X,Y]]=0) then
      begin
        if TileOwnerIdMap^[X,Y]=1 then
        begin
          WORLDOBJ.AdjustActorBalance(-ComputeBuildingRepairCost(Kind,State),TileOwnerIdMap^[X,Y]);
          GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-ComputeBuildingRepairCost(Kind,State),
            @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        end;
        State:=127;
      end;
    CursorA:=CursorA^.Next;
  end;
  CursorB:=RootB;
  while CursorB<>nil do
  begin
    with CursorB^ do
      if (Periods.Values[TileOwnerIdMap^[X,Y]]>0) and
        (Integer(GetCalendarYear(@PCalendarFieldsView(GameCalendar)^)) mod Periods.Values[TileOwnerIdMap^[X,Y]]=0) then
      begin
        if TileOwnerIdMap^[X,Y]=1 then
        begin
          WORLDOBJ.AdjustActorBalance(-ComputeBuildingRepairCost(Kind,State),TileOwnerIdMap^[X,Y]);
          GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-ComputeBuildingRepairCost(Kind,State),
            @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
        end;
        State:=127;
      end;
    CursorB:=CursorB^.Next;
  end;
  case DATEN.EconomyDifficulty of
    0:Balance.Value:=Balance.Value+100000;
    1:Balance.Value:=Balance.Value+50000;
    2:Balance.Value:=Balance.Value+10000;
  end;
end;

{$F+}

{ ADDRESS: MAIN 0x00015307 }
procedure DispatchAccountingTick;
type
  TAccountingTickState=packed record
    Pad:array[0..1]of Byte;
    Tick:LongInt;
    DayMark:Word;
  end;
var
  AccountingClock:TAccountingTickState absolute ProgramAndAccountingStorage;
{$F-}
{ ADDRESS: MAIN 0x00015212 }
procedure AdvancePlacementCountdowns;
type
  PTimedPlacementView=^TTimedPlacementView;
  TTimedPlacementView=packed record
    Pad0:Byte;
    X,Y,TicksRemaining:Integer;
    Kind,Code:Byte;
    Next:PTimedPlacementView;
  end;
  TTimedPlacementPointerView=packed record
    case Boolean of
      False:(Value:PTimedPlacementView);
      True:(LowWord,HighWord:Word);
  end;
  TInfoBoxViewportView=packed record
    Pad0:array[0..481]of Byte;
    X,Y:Integer;
    Active:Byte;
  end;
  PInfoBoxViewportView=^TInfoBoxViewportView;
  TPlacementFootprintView=packed record
    Pad0:array[0..5]of Byte;
    Width,Height:Integer;
    PadA:array[0..5]of Byte;
  end;
  TPlacementFootprintViews=array[0..0]of TPlacementFootprintView;
  PPlacementFootprintViews=^TPlacementFootprintViews;
var
  Current,Following:TTimedPlacementPointerView;
  PendingPlacements:PTimedPlacementView absolute PlacementHeadOffset;
begin
  Current.Value:=PendingPlacements;
  while Current.Value<>nil do
  begin
    Following.Value:=Current.Value^.Next;
    Current.Value^.TicksRemaining:=Current.Value^.TicksRemaining-1;
    if Current.Value^.TicksRemaining<=0 then
    begin
      if (PInfoBoxViewportView(InfoBoxFormPtr)^.Active<>0) and
        (Current.Value^.X<=PInfoBoxViewportView(InfoBoxFormPtr)^.X) and
        (Current.Value^.Y<=PInfoBoxViewportView(InfoBoxFormPtr)^.Y) and
        (PPlacementFootprintViews(TileRenderDefinitionsPtr)^[Current.Value^.Kind].Width+Current.Value^.X
  >PInfoBoxViewportView(InfoBoxFormPtr)^.X) and
        (PPlacementFootprintViews(TileRenderDefinitionsPtr)^[Current.Value^.Kind].Height+Current.Value^.Y
  >PInfoBoxViewportView(InfoBoxFormPtr)^.Y) then
        INFOBOXU.HideInfoBox(@PInfoBoxViewportView(InfoBoxFormPtr)^);
      WORLDOBJ.CompleteTimedPlacement(Current.Value);
    end;
    Current.Value:=Following.Value;
  end;
end;
{$F+}
begin
  if GetCalendarDay(@PCalendarFieldsView(GameCalendar)^)<>AccountingClock.DayMark then
  begin
    AdvancePlacementCountdowns;
    AccountingClock.DayMark:=GetCalendarDay(@PCalendarFieldsView(GameCalendar)^);
  end
  else
  begin
    Inc(AccountingClock.Tick);
    if (AccountingClock.Tick>12) and (GetCalendarDay(@PCalendarFieldsView(GameCalendar)^)=1) then
    begin
      AccountingClock.Tick:=0;
      if GetCalendarMonth(@PCalendarFieldsView(GameCalendar)^)=1 then RunAnnualAccountingRollover;
    end;
    if (GetCalendarMonth(@PCalendarFieldsView(GameCalendar)^)=1) and (AccountingClock.Tick=5) then CheckScenarioOutcome;
    RunAccountingPhase(Word(AccountingClock.Tick));
  end;
end;

{ ADDRESS: MAIN 0x0001539f }
procedure ReadAccountingStateFromFile(var StateFile: File);
type
  TAccountingSaveHeaderView = packed record
    Pad: array[0..1]of Byte;
    Tick: LongInt;
    DayMark: Word;
    BaseLower,BaseUpper,Rate: LongInt;
    Lower,Upper: array[0..10]of LongInt;
  end;
  TAccountingSaveBlock = array[0..383]of Byte;
  TAccountingBoundValues = array[0..37]of LongInt;
  PAccountingBoundValues = ^TAccountingBoundValues;
  TAccountingBoundStorageView = packed record
    Pad: array[0..59]of Byte;
    Lower,Upper,PercentLower,PercentUpper: PAccountingBoundValues;
  end;
var
  Stream: TAccountingSaveHeaderView absolute ProgramAndAccountingStorage;
  SavedBlock: TAccountingSaveBlock absolute AccountingSaveBlockHead;
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
{$I-}
begin
  BlockRead(StateFile, DATEN.AccountingScoreBytes[0], 1);
  BlockRead(StateFile, Stream.DayMark, 2);
  BlockRead(StateFile, Stream.Tick, 4);
  BlockRead(StateFile, Stream.BaseLower, 4);
  BlockRead(StateFile, Stream.BaseUpper, 4);
  BlockRead(StateFile, Stream.Rate, 4);
  BlockRead(StateFile, Stream.Lower, SizeOf(Stream.Lower));
  BlockRead(StateFile, Stream.Upper, SizeOf(Stream.Upper));
  BlockRead(StateFile, SavedBlock, SizeOf(TAccountingSaveBlock));
  BlockRead(StateFile, Bounds.Lower^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, Bounds.Upper^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, Bounds.PercentLower^, SizeOf(TAccountingBoundValues));
  BlockRead(StateFile, Bounds.PercentUpper^, SizeOf(TAccountingBoundValues));
end;
{$I+}

{ ADDRESS: MAIN 0x000154c0 }
procedure WriteAccountingStateToFile(var StateFile: File);
type
  TAccountingSaveHeaderView = packed record
    Pad: array[0..1]of Byte;
    Tick: LongInt;
    DayMark: Word;
    BaseLower,BaseUpper,Rate: LongInt;
    Lower,Upper: array[0..10]of LongInt;
  end;
  TAccountingSaveBlock = array[0..383]of Byte;
  TAccountingBoundValues = array[0..37]of LongInt;
  PAccountingBoundValues = ^TAccountingBoundValues;
  TAccountingBoundStorageView = packed record
    Pad: array[0..59]of Byte;
    Lower,Upper,PercentLower,PercentUpper: PAccountingBoundValues;
  end;
var
  Stream: TAccountingSaveHeaderView absolute ProgramAndAccountingStorage;
  SavedBlock: TAccountingSaveBlock absolute AccountingSaveBlockHead;
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
{$I-}
begin
  BlockWrite(StateFile, DATEN.AccountingScoreBytes[0], 1);
  BlockWrite(StateFile, Stream.DayMark, 2);
  BlockWrite(StateFile, Stream.Tick, 4);
  BlockWrite(StateFile, Stream.BaseLower, 4);
  BlockWrite(StateFile, Stream.BaseUpper, 4);
  BlockWrite(StateFile, Stream.Rate, 4);
  BlockWrite(StateFile, Stream.Lower, SizeOf(Stream.Lower));
  BlockWrite(StateFile, Stream.Upper, SizeOf(Stream.Upper));
  BlockWrite(StateFile, SavedBlock, SizeOf(TAccountingSaveBlock));
  BlockWrite(StateFile, Bounds.Lower^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, Bounds.Upper^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, Bounds.PercentLower^, SizeOf(TAccountingBoundValues));
  BlockWrite(StateFile, Bounds.PercentUpper^, SizeOf(TAccountingBoundValues));
end;
{$I+}

{ ADDRESS: MAIN 0x000155ee }
procedure LoadAccountingTablesFromFile;
type
  TAccountingBoundValues = array[0..37]of LongInt;
  PAccountingBoundValues = ^TAccountingBoundValues;
  TAccountingBoundStorageView = packed record
    Pad: array[0..59]of Byte;
    Lower, Upper, PercentLower, PercentUpper: PAccountingBoundValues;
  end;
  TAccountingCalibrationView = packed record
    Pad: array[0..7]of Byte;
    BaseLower, BaseUpper, Rate: LongInt;
    Lower, Upper: array[0..10]of LongInt;
  end;
var
  F: Text;
  I: ShortInt;
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
  Arithmetic: TAccountingCalibrationView absolute ProgramAndAccountingStorage;
  CategoryIndex: ShortInt absolute AccountingCategoryIndexStorage;
  FilePath: String[144] absolute GameDataPathHead;
{$I-}
begin
  Assign(F, FilePath + 'abrechne.dat');
  Reset(F);
  for I := 0 to 37 do
  begin
    ReadLn(F);
    Read(F, Bounds.Lower^[I]);
    Read(F, Bounds.Upper^[I]);
    Read(F, Bounds.PercentLower^[I]);
    ReadLn(F, Bounds.PercentUpper^[I]);
  end;
  ReadLn(F);
  ReadLn(F, Arithmetic.BaseLower);
  ReadLn(F);
  ReadLn(F, Arithmetic.BaseUpper);
  Arithmetic.Rate := Arithmetic.BaseUpper - Arithmetic.BaseLower;
  ReadLn(F);
  for CategoryIndex := 0 to 9 do
    Read(F, Arithmetic.Lower[CategoryIndex]);
  ReadLn(F);
  ReadLn(F);
  for CategoryIndex := 0 to 9 do
    Read(F, Arithmetic.Upper[CategoryIndex]);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000157dc }
procedure InitializeAccountingTables;
type
  TAccountingBoundValues = array[0..37] of LongInt;
  TAccountingBoundStorageView = packed record
    Pad: array[0..59]of Byte;
    Lower, Upper, PercentLower, PercentUpper: Pointer;
  end;
  TAccountingClockInitView = packed record
    Pad: array[0..1]of Byte;
    Tick: LongInt;
    DayMark: Word;
  end;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
  Init: TAccountingClockInitView absolute ProgramAndAccountingStorage;
begin
  GetMem(Bounds.Lower, SizeOf(TAccountingBoundValues));
  GetMem(Bounds.Upper, SizeOf(TAccountingBoundValues));
  GetMem(Bounds.PercentLower, SizeOf(TAccountingBoundValues));
  GetMem(Bounds.PercentUpper, SizeOf(TAccountingBoundValues));
  LoadAccountingTablesFromFile;
  Init.DayMark := 0;
  Init.Tick := 0;
end;

{ ADDRESS: MAIN 0x0001582f }
procedure FreeAccountingTables;
type
  TAccountingBoundValues = array[0..37] of LongInt;
  TAccountingBoundStorageView = packed record
    Pad: array[0..59]of Byte;
    Lower, Upper, PercentLower, PercentUpper: Pointer;
  end;
var
  Bounds: TAccountingBoundStorageView absolute AccountingSaveTailAndBoundStorage;
begin
  FreeMem(Bounds.Lower, SizeOf(TAccountingBoundValues));
  FreeMem(Bounds.Upper, SizeOf(TAccountingBoundValues));
  FreeMem(Bounds.PercentLower, SizeOf(TAccountingBoundValues));
  FreeMem(Bounds.PercentUpper, SizeOf(TAccountingBoundValues));
end;
end.
