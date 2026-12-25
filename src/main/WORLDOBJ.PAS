unit WORLDOBJ;
{ Pascal reconstruction of German code segment 15 (13684 bytes).
  Role: world-object placement, actor balances and region membership.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses Classes;

type
  TConstructionPoint = packed record X, Y: SmallInt; end;

procedure TriggerPhaseScheduledNodeEvents(FramePhase: SmallInt);
function GetActorClassZeroCount(Actor: Byte): LongInt;
procedure SetActorClassZeroCount(Count: LongInt; Actor: Byte);
function GetActorBalance(Actor: Byte): LongInt;
procedure AdjustActorBalance(Amount: LongInt; Actor: Byte);
procedure SetActorLoanBalance(Amount: LongInt; Actor: Byte);
function GetActorLoanBalance(Actor: Byte): LongInt;
function GetActorLoanInterestCharge(Actor: Byte): LongInt;
procedure TryTakeActorLoan(Amount: LongInt; Actor: Byte);
procedure TryRepayActorLoan(Amount: LongInt; Actor: Byte);
function ComputeCompositeSineWave(WaveInput: LongInt): Byte;
procedure TransformStatisticsVector(Vector: Pointer);
procedure UpdateCellRegionMembership(TileX, TileY: Byte);
procedure RemoveCellFromRegion(TileX, TileY: Byte);
function FindClassifiedNodeAtPoint(TileY, TileX: SmallInt): Pointer;
procedure QueryClassifiedNodeValues(TileY, TileX: SmallInt; var ConditionValue: Byte; var TotalValue, UnitValue: LongInt;
  var CountOrPercent: SmallInt; var DistanceValue, ValueScore: Byte);
function FindPlacementContainingPoint(TileY, TileX: SmallInt): Pointer;
procedure PlaceConstruction(Position: LongInt; Kind, Actor, CategoryIndex: Byte; Amount: LongInt);
procedure CompleteTimedPlacement(PlacementPtr: Pointer);
function TryPlaceConstructionLine(StartY, StartX, EndY, EndX: SmallInt; var LastPoint: TConstructionPoint;
  Actor: Byte): Boolean;
procedure DemolishTileOrBuilding(PackedPoint: Pointer; Actor: Byte);
procedure InitializeFinanceAndRegionState;
procedure ReleaseRegionAndActorState;
procedure WriteFinanceAndStatisticsState(var StateFile: file);
procedure ReadFinanceAndStatisticsState(var StateFile: file);

implementation

{$IFDEF ENGLISH}
uses SESSION, DATEN, BAUMENU, GFX, DARSTELL, SCHLUSS, GELDMENU, UBERMENU, ANIM, EREIGN, SOUND, MAP,
  UEMAP2;
{$ELSE}
uses DATEN, BAUMENU, GFX, DARSTELL, SCHLUSS, GELDMENU, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

type
  TActorClassZeroCountView = packed record
    SkippedBeforeClassZeroCounts: array[0..91] of Byte;
    Counts: array[0..8] of LongInt;
  end;
  TActorLoanBalanceView = packed record
    SkippedBeforeLoanBalances: array[0..27] of Byte;
    Balances: array[0..8] of LongInt;
  end;
  TActorLoanChargeView = packed record
    SkippedBeforeLoanCharges: array[0..59] of Byte;
    Charges: array[0..8] of LongInt;
  end;

  PGlobalStatisticsView = ^TGlobalStatisticsView;
  TGlobalStatisticsView = packed record
    ClassNineOrTenRegionCount: Word;
    FirstBoard, SecondBoard: DATEN.TRegionStatistics;
    WaveValue: Byte;
  end;
  TGlobalStatisticsSlot = packed record
    UnusedPrefixWord: Word;
    State: PGlobalStatisticsView;
  end;

{ ADDRESS: MAIN 0x000f0002 }
procedure TriggerPhaseScheduledNodeEvents(FramePhase: SmallInt);
type
  PClassZeroEventNodeView = ^TClassZeroEventNodeView;
  TClassZeroEventNodeView = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (X, Y: SmallInt; UnreadByteBeforeLink: Byte; Next: PClassZeroEventNodeView;
        Gap: array[0..3] of Byte; ClassZeroCount: SmallInt; Rest: array[0..25] of Byte);
      1: (XY: LongInt);
  end;
  PClassOneOrTwoEventNodeView = ^TClassOneOrTwoEventNodeView;
  TClassOneOrTwoEventNodeView = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (X, Y: SmallInt; UnreadByteBeforeLink: Byte; Next: PClassOneOrTwoEventNodeView;
        Gap: array[0..8] of Byte; AllocatedPercent: Byte; Rest: array[0..4] of Byte);
      1: (XY: LongInt);
  end;
const
  SpawnPhaseCount = 30;
  ChancePercentRange = 100;
var
  ClassZeroNodeHead: PClassZeroEventNodeView absolute MAP.FirstRegionChildHeadOffset;
  ClassOneOrTwoNodeHead: PClassOneOrTwoEventNodeView absolute MAP.SecondRegionChildHeadOffset;
  ClassZeroNode: PClassZeroEventNodeView;
  ClassOneOrTwoNode: PClassOneOrTwoEventNodeView;
begin
  ClassZeroNode := ClassZeroNodeHead;
  while ClassZeroNode <> nil do
  begin
    with ClassZeroNode^ do
      if LongInt(FramePhase) = (LongInt(X) + LongInt(Y)) mod SpawnPhaseCount then
        if Random(ChancePercentRange) < (LongInt(ClassZeroCount) * ChancePercentRange) div
          LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity) then
          EREIGN.SpawnActorsForTileKind(XY);
    ClassZeroNode := ClassZeroNode^.Next;
  end;
  ClassOneOrTwoNode := ClassOneOrTwoNodeHead;
  while ClassOneOrTwoNode <> nil do
  begin
    with ClassOneOrTwoNode^ do
      if LongInt(FramePhase) = (LongInt(X) * LongInt(Y)) mod SpawnPhaseCount then
        if AllocatedPercent > Random(ChancePercentRange) then EREIGN.SpawnActorsForTileKind(XY);
    ClassOneOrTwoNode := ClassOneOrTwoNode^.Next;
  end;
end;

{ ADDRESS: MAIN 0x000f014c }
function GetActorClassZeroCount(Actor: Byte): LongInt;
var
  ClassZeroCounts: TActorClassZeroCountView absolute MAP.ActorLedgerAndWaveStorage;
begin
  GetActorClassZeroCount := ClassZeroCounts.Counts[Actor];
end;

{ ADDRESS: MAIN 0x000f0172 }
procedure SetActorClassZeroCount(Count: LongInt; Actor: Byte);
var
  ClassZeroCounts: TActorClassZeroCountView absolute MAP.ActorLedgerAndWaveStorage;
begin
  ClassZeroCounts.Counts[Actor] := Count;
end;

{ ADDRESS: MAIN 0x000f0191 }
function GetActorBalance(Actor: Byte): LongInt;
var
  Balances: array[1..8] of LongInt absolute MAP.ActorLedgerAndWaveStorage;
begin
  if DATEN.EndingFinanceColorState[0] = 0 then
  begin
    if (Actor >= 1) and (Actor <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
      GetActorBalance := Balances[Actor]
    else
      GetActorBalance := 100000000;
  end
  else
    GetActorBalance := 100000000;
end;

type
  TBalances = array[1..8] of LongInt;
  PPlacementView = SCHLUSS.PPlacementNode;

{ ADDRESS: MAIN 0x000f01e7 }
procedure AdjustActorBalance(Amount: LongInt; Actor: Byte);
type
  PString = ^string;
const
  MaxBalance = MaxLongInt;
  MinBalance = -2147483647 - 1;
var
  Balances: TBalances absolute MAP.ActorLedgerAndWaveStorage;
begin
  if (DATEN.EndingFinanceColorState[0] = 0) and (Actor >= 1) and
    (Actor <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
  begin
    if (Amount > 0) and (Balances[Actor] > 0) then
    begin
      if MaxBalance - Balances[Actor] - Amount < 0 then
        Balances[Actor] := MaxBalance
      else
        Balances[Actor] := Balances[Actor] + Amount;
    end
    else if (Amount < 0) and (Balances[Actor] < 0) then
    begin
      if MinBalance - Balances[Actor] - Amount > 0 then
        Balances[Actor] := MinBalance
      else
        Balances[Actor] := Balances[Actor] + Amount;
    end
    else
      Balances[Actor] := Balances[Actor] + Amount;
    if Actor = ActiveCompany then
      GFX.DrawSignedInfoText(GFX.FormatScaledInteger(Balances[ActiveCompany]) + ' ' +
        PString(MAP.SharedTextPointers.CurrencyTextPtr)^);
    if ({$IFDEF MULTIPLAYER}not IsHumanCompany(Actor){$ELSE}Actor > 1{$ENDIF}) and (Amount < 0) then
      case DATEN.EconomyDifficulty of
        1: Balances[Actor] := Balances[Actor] - Amount div 6;
        2: Balances[Actor] := Balances[Actor] - Amount div 3;
      end;
  end;
end;

var
  Loans: TActorLoanBalanceView absolute MAP.ActorLedgerAndWaveStorage;
  GlobalStatisticsSlot: TGlobalStatisticsSlot absolute MAP.GlobalStatisticsSlotStorage;

{ ADDRESS: MAIN 0x000f0466 }
procedure SetActorLoanBalance(Amount: LongInt; Actor: Byte);
var
  LoanCharges: TActorLoanChargeView absolute MAP.ActorLedgerAndWaveStorage;
begin
  Loans.Balances[Actor] := Amount;
  LoanCharges.Charges[Actor] := ((Loans.Balances[Actor] div 24) * MAP.FinanceTerms.LoanChargeFactor) div 50;
end;

{$F-}
{ ADDRESS: MAIN 0x000f04ce }
procedure AdjustActorLoanBalance(Amount: LongInt; Actor: Byte);
var
  LoanCharges: TActorLoanChargeView absolute MAP.ActorLedgerAndWaveStorage;
begin
  Loans.Balances[Actor] := Loans.Balances[Actor] + Amount;
  if Loans.Balances[Actor] < 0 then
    Loans.Balances[Actor] := 0;
  LoanCharges.Charges[Actor] := ((Loans.Balances[Actor] div 24) * MAP.FinanceTerms.LoanChargeFactor) div 50;
end;
{$F+}

{ ADDRESS: MAIN 0x000f057a }
function GetActorLoanBalance(Actor: Byte): LongInt;
begin
  GetActorLoanBalance := Loans.Balances[Actor];
end;

{ ADDRESS: MAIN 0x000f05a0 }
function GetActorLoanInterestCharge(Actor: Byte): LongInt;
var
  LoanCharges: TActorLoanChargeView absolute MAP.ActorLedgerAndWaveStorage;
begin
  GetActorLoanInterestCharge := LoanCharges.Charges[Actor];
end;

{ ADDRESS: MAIN 0x000f05c6 }
procedure TryTakeActorLoan(Amount: LongInt; Actor: Byte);
var
  LoanRequestFlags: array[1..8] of Byte absolute MAP.ActorLoanRequestFlags;
begin
  if MAP.FinanceTerms.LoanLimit - Amount >= GetActorLoanBalance(Actor) then
  begin
    AdjustActorBalance(Amount, Actor);
    AdjustActorLoanBalance(Amount, Actor);
  end
  else
    LoanRequestFlags[Actor] := 1;
end;

{ ADDRESS: MAIN 0x000f061b }
procedure TryRepayActorLoan(Amount: LongInt; Actor: Byte);
var
  LoanRequestFlags: array[1..8] of Byte absolute MAP.ActorLoanRequestFlags;
begin
  if (GetActorBalance(Actor) >= Amount) and (GetActorLoanBalance(Actor) > 0) then
  begin
    AdjustActorBalance(-Amount, Actor);
    AdjustActorLoanBalance(-Amount, Actor);
    LoanRequestFlags[Actor] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000f0692 }
function ComputeCompositeSineWave(WaveInput: LongInt): Byte;
var
  PrimaryDivisor, SecondaryDivisor, InputValue: Real;
  RoundedWaveValue: LongInt;
begin
  InputValue := WaveInput;
  PrimaryDivisor := MAP.ActorLedgerAndWave.PrimaryWaveDivisor;
  SecondaryDivisor := MAP.ActorLedgerAndWave.SecondaryWaveDivisor;
  RoundedWaveValue := Round(Sin(InputValue / PrimaryDivisor) * 90 + 127 + Sin(InputValue / SecondaryDivisor) * 37);
  ComputeCompositeSineWave := RoundedWaveValue;
end;

{$F-}
{ ADDRESS: MAIN 0x000f075f }
procedure RandomizeSineWaveDivisors;
begin
  MAP.ActorLedgerAndWave.PrimaryWaveDivisor := Random(2000) + 2000;
  MAP.ActorLedgerAndWave.SecondaryWaveDivisor := Random(200) + 300;
end;
{$F+}

{ ADDRESS: MAIN 0x000f0780 }
procedure TransformStatisticsVector(Vector: Pointer);
type
  TStatisticsVector = DATEN.TRegionStatisticsRow;
  PStatisticsVector = ^TStatisticsVector;
var
  Transform: MAP.TEconomyStatisticsView absolute MAP.EconomyModelStorage;
  TransformedVector: TStatisticsVector;
  OutputIndex, InputIndex: Word;
  RemainderCarry, Product: LongInt;
begin
  RemainderCarry := 0;
  TransformedVector.Total := 0;
  for OutputIndex := 0 to 9 do
  begin
    TransformedVector.Bands[OutputIndex] := 0;
    for InputIndex := 0 to 9 do
    begin
      Product := PStatisticsVector(Vector)^.Bands[InputIndex] * LongInt(Transform.StatisticsMatrix^[OutputIndex, InputIndex]);
      TransformedVector.Bands[OutputIndex] := TransformedVector.Bands[OutputIndex] + Product div Transform.StatisticsDivisor;
      RemainderCarry := RemainderCarry + Product mod Transform.StatisticsDivisor;
      if RemainderCarry >= Transform.StatisticsDivisor then
      begin
        Inc(TransformedVector.Bands[OutputIndex]);
        RemainderCarry := RemainderCarry - Transform.StatisticsDivisor;
      end;
    end;
    TransformedVector.Total := TransformedVector.Total + TransformedVector.Bands[OutputIndex];
  end;
  PStatisticsVector(Vector)^ := TransformedVector;
end;

{$F-}
{ ADDRESS: MAIN 0x000f08b2 }
procedure AllocateGlobalStatisticsState;
var
  UnusedFrameWord: Word;
begin
  GetMem(GlobalStatisticsSlot.State, SizeOf(TGlobalStatisticsView));
  with GlobalStatisticsSlot.State^ do
  begin
    DATEN.ClearRegionStatistics(@FirstBoard);
    DATEN.ClearRegionStatistics(@SecondBoard);
    ClassNineOrTenRegionCount := 0;
    WaveValue := ComputeCompositeSineWave(0);
  end;
end;

{ ADDRESS: MAIN 0x000f0903 }
procedure FreeGlobalStatisticsState;
begin
  FreeMem(GlobalStatisticsSlot.State, SizeOf(TGlobalStatisticsView));
end;

{ ADDRESS: MAIN 0x000f0918 }
procedure AllocateActorStatusTable;
var
  ActorIndex: Integer;
begin
  GetMem(MAP.ActorStatusPtr, SizeOf(MAP.TActorStatusTable));
  with MAP.ActorStatusPtr^ do
  begin
    for ActorIndex := 1 to 8 do
    begin
      UnusedActorValues[ActorIndex] := 50;
      Ratings[ActorIndex] := 50;
      AdvertisingLevels[ActorIndex] := 7;
      ClassCapacityRatioScores[ActorIndex] := 50;
      WeightedValueRatioAverages[ActorIndex] := 50;
      ClassZeroValueTotals[ActorIndex] := 0;
      ClassOneOrTwoValueTotals[ActorIndex] := 0;
      { Inactive actor slots start with the bankruptcy event marked as issued. }
      BankruptcyEventIssued[ActorIndex] := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] < ActorIndex;
    end;
    AdvertisingLevels[1] := 0;
{$IFDEF MULTIPLAYER}
    if IsHumanCompany(2) then AdvertisingLevels[2] := AdvertisingLevels[1];
{$ENDIF}
  end;
end;

{ ADDRESS: MAIN 0x000f09e1 }
procedure FreeActorStatusTable;
begin
  FreeMem(MAP.ActorStatusPtr, SizeOf(MAP.TActorStatusTable));
end;
{$F+}

{ ADDRESS: MAIN 0x000f09f6 }
procedure UpdateCellRegionMembership(TileX, TileY: Byte);
var
  Up, Right, Left, Down: Byte;
  Region: SCHLUSS.PRegionState;
  RegionId: Word;
begin
  if TileX >= 1 then
    Up := MAP.TerrainHeightMap^[TileX - 1, TileY]
  else
    Up := 0;
  if TileY >= 1 then
    Left := MAP.TerrainHeightMap^[TileX, TileY - 1]
  else
    Left := 0;
  if TileX <= MAP.LastMapTileIndex - 1 then
    Down := MAP.TerrainHeightMap^[TileX + 1, TileY]
  else
    Down := 0;
  if TileY <= MAP.LastMapTileIndex - 1 then
    Right := MAP.TerrainHeightMap^[TileX, TileY + 1]
  else
    Right := 0;
  if Up + Right + Down + Left = 0 then
    MAP.TileRegionIdHalfMap^[TileX div 2, TileY] := SCHLUSS.CreateRegion
  else
  begin
    if Up > 0 then Up := Byte(GFX.GetRegionIdAtCell(TileX - 1, TileY));
    if Right > 0 then Right := Byte(GFX.GetRegionIdAtCell(TileX, TileY + 1));
    if Left > 0 then Left := Byte(GFX.GetRegionIdAtCell(TileX, TileY - 1));
    if Down > 0 then Down := Byte(GFX.GetRegionIdAtCell(TileX + 1, TileY));
    RegionId := Word(GFX.MaxInt32(GFX.MaxInt32(GFX.MaxInt32(Up, Down), Right), Left));
    if ((Up = 0) or (Up = RegionId)) and ((Down = 0) or (Down = RegionId)) and
      ((Right = 0) or (Right = RegionId)) and ((Left = 0) or (Left = RegionId)) then
    begin
      Region := SCHLUSS.FindRegionById(RegionId);
      Inc(Region^.LandTileCount);
      MAP.TileRegionIdHalfMap^[TileX div 2, TileY] := RegionId;
    end
    else
    begin
      MAP.TileRegionIdHalfMap^[TileX div 2, TileY] := SCHLUSS.MergeRegions(Up, Down);
      MAP.TileRegionIdHalfMap^[TileX div 2, TileY] :=
        SCHLUSS.MergeRegions(GFX.GetRegionIdAtCell(TileX, TileY), GFX.GetRegionIdAtCell(TileX, TileY - 1));
      MAP.TileRegionIdHalfMap^[TileX div 2, TileY] :=
        SCHLUSS.MergeRegions(GFX.GetRegionIdAtCell(TileX, TileY), GFX.GetRegionIdAtCell(TileX, TileY + 1));
      Inc(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(TileX, TileY))^.LandTileCount);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000f0d00 }
procedure RemoveCellFromRegion(TileX, TileY: Byte);
var
  Up, Right, Left, Down: Byte;
  Region: SCHLUSS.PRegionState;
  RegionId: Word;
begin
  if TileX >= 1 then
    Up := MAP.TerrainHeightMap^[TileX - 1, TileY]
  else
    Up := 0;
  if TileY >= 1 then
    Left := MAP.TerrainHeightMap^[TileX, TileY - 1]
  else
    Left := 0;
  if TileX <= MAP.LastMapTileIndex - 1 then
    Down := MAP.TerrainHeightMap^[TileX + 1, TileY]
  else
    Down := 0;
  if TileY <= MAP.LastMapTileIndex - 1 then
    Right := MAP.TerrainHeightMap^[TileX, TileY + 1]
  else
    Right := 0;
  RegionId := GFX.GetRegionIdAtCell(TileX, TileY);
  if RegionId <> 0 then
  begin
    Region := SCHLUSS.FindRegionById(RegionId);
    if (Up + Right + Down + Left = 0) and (Region^.LandTileCount <= 1) then
    begin
      SCHLUSS.RemoveRegionAndCompactIds(RegionId);
      MAP.TileRegionIdHalfMap^[TileX div 2, TileY] := 0;
    end
    else
    begin
      Dec(Region^.LandTileCount);
      if Integer(TileX) mod 2 = 0 then
      begin
        if (TileX < MAP.LastMapTileIndex) and (MAP.TerrainHeightMap^[TileX + 1, TileY] = 0) then
          MAP.TileRegionIdHalfMap^[TileX div 2, TileY] := 0;
      end
      else if MAP.TerrainHeightMap^[TileX - 1, TileY] = 0 then
        MAP.TileRegionIdHalfMap^[TileX div 2, TileY] := 0;
    end;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f0eda }
procedure AddTileToRegionStatistics(TileX, TileY, Kind: Byte);
var
  Region: SCHLUSS.PRegionState;
  Owner: Byte;
  RegionId: Word;
begin
  Owner := MAP.TileOwnerIdMap^[TileX, TileY];
  RegionId := GFX.GetRegionIdAtCell(TileX, TileY);
  if RegionId <> 0 then
  begin
    Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(TileX, TileY));
    case SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID) of
      6:
        Region^.PalmAndFootprintCount :=
          Region^.PalmAndFootprintCount + LongInt(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].VariantSpan);
    else
      Region^.SecondaryRegionCount :=
        Region^.SecondaryRegionCount + LongInt(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].VariantSpan);
    end;
    case DATEN.ClassCategories[SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID)] of
      0:
        begin
          SCHLUSS.AddFirstRegionChild(TileX, TileY, Kind);
          with Region^ do
            Board0.Groups[-1].Total :=
              Board0.Groups[-1].Total + LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
          with GlobalStatisticsSlot.State^ do
            FirstBoard.Groups[-1].Total :=
              FirstBoard.Groups[-1].Total + LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
        end;
      1:
        begin
          SCHLUSS.AddSecondRegionChild(TileX, TileY, Kind);
          with Region^ do
            Board0.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              Board0.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total +
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
          with GlobalStatisticsSlot.State^ do
            FirstBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              FirstBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total +
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
        end;
      2:
        begin
          SCHLUSS.AddSecondRegionChild(TileX, TileY, Kind);
          with Region^ do
            Board0.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              Board0.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] +
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
          with GlobalStatisticsSlot.State^ do
            FirstBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              FirstBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] +
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
        end;
    end;
    case SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID) of
      9:
        begin
          Inc(Region^.ClassNineOrTenTileCount);
          with GlobalStatisticsSlot.State^ do
            if Region^.ClassNineOrTenTileCount = 1 then
              Inc(ClassNineOrTenRegionCount);
        end;
      10:
        begin
          Inc(Region^.ClassNineOrTenTileCount);
          with GlobalStatisticsSlot.State^ do
            if Region^.ClassNineOrTenTileCount = 1 then
              Inc(ClassNineOrTenRegionCount);
        end;
    end;
    GFX.ApplyTileCoarseMapEffect(TileX, TileY, Kind, 0);
  end;
end;

{ ADDRESS: MAIN 0x000f124e }
procedure SubtractTileFromRegionStatistics(TileX, TileY, Kind: Byte);
var
  Region: SCHLUSS.PRegionState;
  Owner: Byte;
  RegionId: Word;
begin
  Owner := MAP.TileOwnerIdMap^[TileX, TileY];
  RegionId := GFX.GetRegionIdAtCell(TileX, TileY);
  if RegionId <> 0 then
  begin
    Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(TileX, TileY));
    case SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID) of
      6:
        Region^.PalmAndFootprintCount :=
          Region^.PalmAndFootprintCount - LongInt(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].VariantSpan);
    else
      Region^.SecondaryRegionCount :=
        Region^.SecondaryRegionCount - LongInt(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].VariantSpan);
    end;
    case DATEN.ClassCategories[SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID)] of
      0:
        begin
          SCHLUSS.RemoveFirstRegionChildAtTile(TileX, TileY);
          with Region^ do
            Board0.Groups[-1].Total :=
              Board0.Groups[-1].Total - LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
          with GlobalStatisticsSlot.State^ do
            FirstBoard.Groups[-1].Total :=
              FirstBoard.Groups[-1].Total - LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
        end;
      1:
        begin
          SCHLUSS.RemoveSecondRegionChildAtTile(TileX, TileY);
          with Region^ do
            Board0.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              Board0.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total -
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
          with GlobalStatisticsSlot.State^ do
            FirstBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              FirstBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total -
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
        end;
      2:
        begin
          SCHLUSS.RemoveSecondRegionChildAtTile(TileX, TileY);
          with Region^ do
            Board0.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              Board0.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] -
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
          with GlobalStatisticsSlot.State^ do
            FirstBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              FirstBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] -
              LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
        end;
    end;
    case SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID) of
      9:
        begin
          Dec(Region^.ClassNineOrTenTileCount);
          with GlobalStatisticsSlot.State^ do
            if Region^.ClassNineOrTenTileCount = 0 then
              Dec(ClassNineOrTenRegionCount);
        end;
      10:
        begin
          Dec(Region^.ClassNineOrTenTileCount);
          with GlobalStatisticsSlot.State^ do
            if Region^.ClassNineOrTenTileCount = 0 then
              Dec(ClassNineOrTenRegionCount);
        end;
    end;
    GFX.ApplyTileCoarseMapEffect(TileX, TileY, Kind, 1);
  end;
end;

{ ADDRESS: MAIN 0x000f15d9 }
procedure RegisterPendingPlacement(TileX, TileY, TileKind: Byte; CategoryIndex: ShortInt);
var
  Owner: Byte;
begin
  Owner := MAP.TileOwnerIdMap^[TileX, TileY];
  SCHLUSS.AddPlacementNode(TileX, TileY, TileKind, Byte(CategoryIndex));
  if (Owner >= 2) {$IFDEF MULTIPLAYER}and not IsHumanCompany(Owner){$ENDIF} and
      (Owner <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
    MAP.EconomyModelState.CategoryCapacities^[Owner, CategoryIndex] :=
      MAP.EconomyModelState.CategoryCapacities^[Owner, CategoryIndex] +
      GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[TileKind].Capacity;
end;

{ ADDRESS: MAIN 0x000f1684 }
procedure RemoveTileRegionContributions(TileX, TileY, TileKind: Byte);
begin
  SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
end;
{$F+}

{ ADDRESS: MAIN 0x000f169a }
function FindClassifiedNodeAtPoint(TileY, TileX: SmallInt): Pointer;
var
  ClassZeroHead: SCHLUSS.PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  ClassOneOrTwoHead: SCHLUSS.PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;
  Current: SCHLUSS.PRegionChildCoordinatesView;
  Found: Boolean;
  Point: GFX.TMapPoint;
{$IFNDEF HD_WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
  { The native miss has an undefined result. }
{$IFDEF HD}
  FindClassifiedNodeAtPoint := nil;
{$ENDIF}
  Found := False;
  GFX.NormalizeMapPoint({$IFDEF HD_WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Point);
  case DATEN.ClassCategories[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Point.X,
        Point.Y]].ClassID] of
    0:
      begin
        Current := ClassZeroHead;
        while (Current <> nil) and not Found do
          if (Current^.X = Point.X) and (Current^.Y = Point.Y) then
          begin
            FindClassifiedNodeAtPoint := Current;
            Found := True;
          end
          else
            Current := Current^.Next;
      end;
    1, 2:
      begin
        Current := ClassOneOrTwoHead;
        while (Current <> nil) and not Found do
          if (Current^.X = Point.X) and (Current^.Y = Point.Y) then
          begin
            FindClassifiedNodeAtPoint := Current;
            Found := True;
          end
          else
            Current := Current^.Next;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000f17a0 }
procedure QueryClassifiedNodeValues(TileY, TileX: SmallInt; var ConditionValue: Byte; var TotalValue, UnitValue: LongInt;
  var CountOrPercent: SmallInt; var DistanceValue, ValueScore: Byte);
type
  PFirstRegionChildView = ^TFirstRegionChildView;
  PSecondRegionChildView = ^TSecondRegionChildView;
  TFirstRegionChildView = packed record
    StructureKind, WeightedTargetPercent: Byte;
    DistanceLookupValue: Byte;
    TileX, TileY: Word;
    Condition: Byte;
    Next: PFirstRegionChildView;
    RequestedQuantity: LongInt;
    ClassZeroCount: SmallInt;
    Fee: LongInt;
    ValueRatioScore: Byte;
    Rest: array[0..20] of Byte;
  end;
  TSecondRegionChildView = packed record
    StructureKind, WeightedTargetPercent: Byte;
    DistanceLookupValue: Byte;
    TileX, TileY: Word;
    Condition: Byte;
    Next: PSecondRegionChildView;
    AllocatedQuantity, RequestedQuantity: LongInt;
    ValueBand: Byte;
    AllocatedPercent: Byte;
    Price: LongInt;
    ValueRatioScore: Byte;
  end;
var
  FirstChild: PFirstRegionChildView;
  SecondChild: PSecondRegionChildView;
  Found: Boolean;
  Point: GFX.TMapPoint;
{$IFNDEF HD_WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
  FirstHead: PFirstRegionChildView absolute MAP.FirstRegionChildHeadOffset;
  SecondHead: PSecondRegionChildView absolute MAP.SecondRegionChildHeadOffset;
begin
  Found := False;
  GFX.NormalizeMapPoint({$IFDEF HD_WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Point);
  CountOrPercent := 0;
  case DATEN.ClassCategories[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Point.X,
        Point.Y]].ClassID] of
    0:
      begin
        FirstChild := FirstHead;
        while (FirstChild <> nil) and not Found do
        begin
          if (FirstChild^.TileX = Point.X) and (FirstChild^.TileY = Point.Y) then
          begin
            ConditionValue := FirstChild^.Condition;
            TotalValue := FirstChild^.Fee * LongInt(FirstChild^.ClassZeroCount);
            UnitValue := FirstChild^.Fee;
            CountOrPercent := FirstChild^.ClassZeroCount;
            DistanceValue := FirstChild^.DistanceLookupValue;
            ValueScore := FirstChild^.ValueRatioScore;
            Found := True;
          end;
          FirstChild := FirstChild^.Next;
        end;
      end;
    1, 2:
      begin
        SecondChild := SecondHead;
        while (SecondChild <> nil) and not Found do
        begin
          if (SecondChild^.TileX = Point.X) and (SecondChild^.TileY = Point.Y) then
          begin
            ConditionValue := SecondChild^.Condition;
            TotalValue := (SecondChild^.Price * LongInt(SecondChild^.AllocatedPercent)) div 100;
            UnitValue := SecondChild^.Price;
            CountOrPercent := SecondChild^.AllocatedPercent;
            DistanceValue := SecondChild^.DistanceLookupValue;
            Found := True;
          end;
          SecondChild := SecondChild^.Next;
        end;
      end;
  end;
  if not Found then
  begin
    ConditionValue := 0;
    TotalValue := 0;
  end;
end;

{ ADDRESS: MAIN 0x000f1995 }
function FindPlacementContainingPoint(TileY, TileX: SmallInt): Pointer;
var
  Head: SCHLUSS.PPlacementNode absolute MAP.PlacementHeadOffset;
  Current: SCHLUSS.PPlacementNode;
  UnusedFrameWordA, UnusedFrameWordB: Word;
  Found: Boolean;
begin
  FindPlacementContainingPoint := nil;
  if MAP.StructureTileKindMap^[TileX, TileY] = MAP.ConstructionSiteTileKind then
  begin
    Found := False;
    Current := Head;
    while (Current <> nil) and not Found do
    begin
      with Current^ do
        if (CellX <= TileX) and (CellY <= TileY) and
          (GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX > TileX) and
          (GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY > TileY) then
        begin
          Found := True;
          FindPlacementContainingPoint := Current;
        end;
      Current := Current^.Next;
    end;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f1a66 }
procedure SetClassifiedNodeDistanceLookupAtPoint(TileY, TileX: SmallInt; DistanceLookupValue: Byte);
type
  PClassifiedNodeStateView = ^TClassifiedNodeStateView;
  TClassifiedNodeStateView = packed record
    UnreadKindByte, UnreadByteBeforeLookup, DistanceLookupValue: Byte;
    TileX, TileY: Word;
    UnreadByteBeforeLink: Byte;
    Next: PClassifiedNodeStateView;
  end;
var
  FirstHead: PClassifiedNodeStateView absolute MAP.FirstRegionChildHeadOffset;
  SecondHead: PClassifiedNodeStateView absolute MAP.SecondRegionChildHeadOffset;
  FirstChild, SecondChild: PClassifiedNodeStateView;
  Found: Boolean;
  Point: GFX.TMapPoint;
{$IFNDEF HD_WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
  Found := False;
  GFX.NormalizeMapPoint({$IFDEF HD_WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Point);
  case DATEN.ClassCategories[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Point.X,
        Point.Y]].ClassID] of
    0:
      begin
        FirstChild := FirstHead;
        while (FirstChild <> nil) and not Found do
        begin
          if (FirstChild^.TileX = Point.X) and (FirstChild^.TileY = Point.Y) then
          begin
            FirstChild^.DistanceLookupValue := DistanceLookupValue;
            Found := True;
          end;
          FirstChild := FirstChild^.Next;
        end;
      end;
    1, 2:
      begin
        SecondChild := SecondHead;
        while (SecondChild <> nil) and not Found do
        begin
          if (SecondChild^.TileX = Point.X) and (SecondChild^.TileY = Point.Y) then
          begin
            SecondChild^.DistanceLookupValue := DistanceLookupValue;
            Found := True;
          end;
          SecondChild := SecondChild^.Next;
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000f1b5e }
procedure InitializeConstructionFootprint(Kind: Byte; OriginY, OriginX: SmallInt; Actor: Byte; CategoryIndex: ShortInt);
type
  TTileVariantCounts = GFX.TAllocatedFootprintTable;
  PTileVariantCounts = ^TTileVariantCounts;
var
  Region: SCHLUSS.PRegionState;
  TileX, TileY: Byte;
begin
  Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(OriginX, OriginY));
  for TileX := Byte(OriginX) to Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + OriginX - 1) do
    for TileY := Byte(OriginY) to Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + OriginY - 1) do
    begin
      if MAP.StructureTileKindMap^[TileX, TileY] = MAP.PalmTreeTileKind then
      begin
        Dec(Region^.PalmAndFootprintCount);
        GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.PalmTreeTileKind, 1);
      end;
      MAP.StructureTileKindMap^[TileX, TileY] := MAP.ConstructionSiteTileKind;
      GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.ConstructionSiteTileKind, 0);
      MAP.TileVisualVariantMap^[TileX, TileY] :=
        Random(PTileVariantCounts(MAP.TileRenderDefinitionsPtr)^[MAP.ConstructionSiteTileKind].VariantCount);
      MAP.TileOwnerIdMap^[TileX, TileY] := Actor;
    end;
  DARSTELL.RedrawMapRect(OriginX, OriginY,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height);
  UEMAP2.RefreshOverviewChangedArea(OriginX, OriginY,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + OriginX - 1,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + OriginY - 1,
    @PByteValue(MAP.OverviewMapFormPtr)^);
  RegisterPendingPlacement(Byte(OriginX), Byte(OriginY), Kind, CategoryIndex);
end;
{$F+}

{ ADDRESS: MAIN 0x000f1d21 }
procedure PlaceConstruction(Position: LongInt; Kind, Actor, CategoryIndex: Byte; Amount: LongInt);
type
  TPositionWords = packed record X, Y: SmallInt; end;
  TConstructionMenuRules = GFX.TAllocatedPlacementRuleTable;
  PConstructionMenuRules = ^TConstructionMenuRules;
var
  CoordinateWords: TPositionWords absolute Position;
begin
  if Kind = MAP.PalmTreeTileKind then
    DATEN.PlacePalmTree(CoordinateWords.Y, CoordinateWords.X)
  else
    InitializeConstructionFootprint(Kind, CoordinateWords.Y, CoordinateWords.X, Actor, CategoryIndex);
  AdjustActorBalance(-Amount, Actor);
  if Actor = ActiveCompany then
  begin
    GELDMENU.AddFinanceAccountValue(FinanceAccountInvestments,
      -GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].BasePrice,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(Position, Amount);
  end;
  { Exclusion code 1 also removes the choice after placement. }
  if (PConstructionMenuRules(MAP.BuildingAttributesPtr)^[Kind].BuildChoiceExclusionCode = 1) and
    (Actor = ActiveCompany){$IFDEF MULTIPLAYER} and not GFX.ActsForGuest{$ENDIF} then
  begin
    BAUMENU.RemoveBuildMenuChoice(Kind, PByteValue(MAP.BuildMenuFormPtr)^);
    MAP.MainMenuItemIndex := 22;
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f1de9 }
procedure ApplyCompletedPlacementTiles(PlacementPtr: Pointer);
type
  TCompletedPlacementFootprints = GFX.TAllocatedFootprintTable;
  PCompletedPlacementFootprints = ^TCompletedPlacementFootprints;
var
  TileX, TileY, Variant: Byte;
  UnusedFrameBytes: array[0..4] of Byte;
begin
  with PPlacementView(PlacementPtr)^ do
  begin
    if SmallInt(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].VariantCount) > 1 then
      case Kind of
        { kept: this label order is the native compare order; sorting the labels changes the generated code. }
        MAP.PalmTreeTileKind, MAP.CampingSiteTileKind, MAP.KioskTileKind:
          Variant :=
            Byte(LongInt(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].VariantSpan) *
              LongInt(Random(SmallInt(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].VariantCount))));
        59:
          if MAP.TerrainBaseKindMap^[CellX, CellY] = MAP.SandTerrainKind then
            Variant := 1
          else
            Variant := 0;
      else
        Variant := 0;
      end
    else
      Variant := 0;
    for TileY := Byte(CellY) to Byte(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY - 1) do
      for TileX := Byte(CellX) to Byte(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX - 1) do
      begin
        GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.ConstructionSiteTileKind, 1);
        MAP.StructureTileKindMap^[TileX, TileY] := Kind;
        MAP.TileVisualVariantMap^[TileX, TileY] := Byte(Word(Variant + TileX - CellX) +
            Word(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Width) * Word(TileY - CellY));
      end;
    AddTileToRegionStatistics(Byte(CellX), Byte(CellY), Kind);
    DARSTELL.RedrawMapRect(CellX, CellY, PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Width,
      PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Height);
    UEMAP2.RefreshOverviewLayers1To4Area(CellX, CellY,
      PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Width,
      PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Height, @PByteValue(MAP.OverviewMapFormPtr)^);
    UBERMENU.RefreshMenu;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x000f203d }
procedure CompleteTimedPlacement(PlacementPtr: Pointer);
type
  TBuildingCapacityTable = GFX.TAllocatedPlacementRuleTable;
  PBuildingCapacityTable = ^TBuildingCapacityTable;
var
  Owner: Byte;
begin
  ApplyCompletedPlacementTiles(PlacementPtr);
  with PPlacementView(PlacementPtr)^ do
  begin
    Owner := MAP.TileOwnerIdMap^[CellX, CellY];
    if (Owner >= 2) {$IFDEF MULTIPLAYER}and not IsHumanCompany(Owner){$ENDIF} and
      (Owner <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
      MAP.EconomyModelState.CategoryCapacities^[Owner, SignedCategoryIndex] :=
        MAP.EconomyModelState.CategoryCapacities^[Owner, SignedCategoryIndex] -
        LongInt(PBuildingCapacityTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
    ANIM.RemoveConstructionSiteActorsInFootprint(CellY, CellX, Kind);
    if Kind in [111..124] then
      SOUND.QueueBuildingSpecialEvent(PackedPosition, Kind)
    else if Kind in DATEN.ScenarioKindSets.Scenario11Objects then
      MAP.ActorStatusPtr^.Ratings[Owner] := Byte(GFX.MinInt32(100, LongInt(MAP.ActorStatusPtr^.Ratings[Owner] + 30)));
  end;
  SCHLUSS.RemovePlacementNode(PlacementPtr);
{$IFDEF MULTIPLAYER}
  if LanMatch then DARSTELL.RenderFullMapView;
{$ENDIF}
end;

{$F-}
{ ADDRESS: MAIN 0x000f2178 }
procedure RefreshRegionNodeDistanceLookupsAroundLine(StartX, StartY, EndX, EndY: SmallInt);
type
  TLineRefreshFootprints = GFX.TAllocatedFootprintTable;
  PLineRefreshFootprints = ^TLineRefreshFootprints;
var
  TileY, TileX: SmallInt;
  Region: SCHLUSS.PRegionState;
begin
  Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(StartX, StartY));
  if (MAP.PointerInput.DragStartTerrainKind <> MAP.WaterTerrainKind) and (MAP.PointerInput.DragStartTerrainKind <> 3) then
    Region^.SecondaryRegionCount := Region^.SecondaryRegionCount + GFX.MaxInt32(Abs(StartX - EndX), Abs(StartY - EndY)) + 1;
  for TileX := SmallInt(GFX.MinInt32(GFX.MaxInt32(0, GFX.MinInt32(StartX, EndX) - 5 + 1 - 4), MAP.LastMapTileIndex)) to
    SmallInt(GFX.MaxInt32(GFX.MinInt32(MAP.LastMapTileIndex, GFX.MaxInt32(StartX, EndX) + 5 - 1), 0)) do
    for TileY := SmallInt(GFX.MinInt32(GFX.MaxInt32(0, GFX.MinInt32(StartY, EndY) - 5 + 1 - 4), MAP.LastMapTileIndex)) to
      SmallInt(GFX.MaxInt32(GFX.MinInt32(MAP.LastMapTileIndex, GFX.MaxInt32(StartY, EndY) + 5 - 1), 0)) do
      if (MAP.StructureTileKindMap^[TileX, TileY] < 127) and (MAP.TileVisualVariantMap^[TileX, TileY] = 0) then
        SetClassifiedNodeDistanceLookupAtPoint(TileY, TileX,
          MAP.EconomyModelState.RoadConnectionConversions[{$IFDEF HD_WIN32}SmallInt{$ENDIF}
            (GFX.FindEligibleRegionTileDistance(TileX, TileY,
              PLineRefreshFootprints(MAP.TileRenderDefinitionsPtr)^[MAP.StructureTileKindMap^[TileX, TileY]].Width + TileX - 1,
              PLineRefreshFootprints(MAP.TileRenderDefinitionsPtr)^[MAP.StructureTileKindMap^[TileX, TileY]].Height +
                TileY - 1))]);
end;
{$F+}

{ ADDRESS: MAIN 0x000f2396 }
function TryPlaceConstructionLine(StartY, StartX, EndY, EndX: SmallInt; var LastPoint: TConstructionPoint;
  Actor: Byte): Boolean;
var
  LastX, LastY: Byte;
  Cost, NewlyOwnedTileCount: LongInt;
{$IFDEF HD_WIN32}
  PackedStart, PackedEnd: LongInt;
{$ELSE}
  { The Win16 stack packs each X and Y pair. }
  PackedStart: LongInt absolute StartX;
  PackedEnd: LongInt absolute EndX;
{$ENDIF}
begin
  TryPlaceConstructionLine := False;
{$IFDEF HD_WIN32}
  PackedStart := GFX.PackTile(StartX, StartY);
  PackedEnd := GFX.PackTile(EndX, EndY);
{$ENDIF}
  if GFX.IsValidPackedMapPoint(PackedStart) and GFX.IsValidPackedMapPoint(PackedEnd) then
  begin
    if (Actor = ActiveCompany) and
      (MAP.ConstructionCosts.LinePlacementPerTile * GFX.MaxInt32(GFX.MaxInt32(StartY, EndY) - GFX.MinInt32(StartY, EndY) + 1,
          GFX.MaxInt32(StartX, EndX) - GFX.MinInt32(StartX, EndX) + 1) > GetActorBalance(ActiveCompany)) then
    begin
      GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
      MAP.DragPreviewActiveFlag := 0;
    end
    else if UBERMENU.TryPlaceOwnedTileLine(Actor, Byte(StartX), Byte(StartY), Byte(EndX), Byte(EndY), LastX, LastY,
      NewlyOwnedTileCount) then
    begin
      TryPlaceConstructionLine := True;
      RefreshRegionNodeDistanceLookupsAroundLine(StartX, StartY, LastX, LastY);
      UEMAP2.RefreshOverviewRouteArea(StartX, StartY, LastX, LastY, @PByteValue(MAP.OverviewMapFormPtr)^);
      DARSTELL.RedrawMapBetweenPoints(SmallInt(GFX.MinInt32(StartX, LastX) - 1), SmallInt(GFX.MinInt32(StartY, LastY) - 1),
        SmallInt(GFX.MaxInt32(StartX, LastX) + 1), SmallInt(GFX.MaxInt32(StartY, LastY) + 1));
      Cost := MAP.ConstructionCosts.LinePlacementPerTile * NewlyOwnedTileCount;
      AdjustActorBalance(-Cost, Actor);
      if Actor = ActiveCompany then
      begin
        GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
          @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
        GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
        ANIM.SpawnFloatingValueIndicator(PackedEnd, Cost);
      end;
    end
    else if Actor = ActiveCompany then
      if (MAP.StructureTileKindMap^[StartX, StartY] <> MAP.EmptyStructureTileKind) and
        (MAP.StructureTileKindMap^[StartX, StartY] <> 11) and
        (MAP.StructureTileKindMap^[StartX, StartY] <> 52) then
        GFX.ShowTileStatusMessage(StartY, StartX)
      else if (MAP.TerrainBaseKindMap^[StartX, StartY] >= MAP.FirstRiverBridgeTerrainKind) and
        (MAP.TerrainBaseKindMap^[StartX, StartY] <= MAP.LastRiverTerrainKind) and
        not (MAP.TerrainBaseKindMap^[StartX, StartY] in DATEN.RestrictedLineTerrainKinds) then
        GFX.ShowStatusMessage(MAP.StatusBridgeNotPossible);
    LastPoint.X := LastX;
    LastPoint.Y := LastY;
  end
  else
    MAP.DragPreviewActiveFlag := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x000f267e }
procedure ClearStoredNodeTouristTiles(TileY, TileX: Word);
type
  PTouristTileNode = ^TTouristTileNode;
  TTouristTileNode = packed record
    UnreadKindByte, UnreadByteAfterKind, UnreadByteBeforeNodeX: Byte;
    NodeX, NodeY: Word;
    UnreadByteBeforeLink: Byte;
    Next: PTouristTileNode;
    UnreadBytesBeforeTilePositions: array[0..10] of Byte;
    TouristTilePositions: array[1..5] of GFX.TMapPoint;
    TouristTileCount: Byte;
  end;
var
  Head: PTouristTileNode absolute MAP.FirstRegionChildHeadOffset;
  Current: PTouristTileNode;
  TileIndex: Byte;
begin
  case GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[TileX, TileY]].ClassID of
    0, 1:
      begin
        Current := Head;
        while Current <> nil do
          with Current^ do
            if (NodeX = TileX) and (NodeY = TileY) then
            begin
              for TileIndex := 1 to TouristTileCount do
                DATEN.ClearTouristTileAtPosition(LongInt(TouristTilePositions[TileIndex]));
              Current := nil;
            end
            else
              Current := Current^.Next;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000f273a }
procedure RemoveLinkedActorsForSelectedKinds(TileY, TileX: Word);
begin
  case MAP.StructureTileKindMap^[TileX, TileY] of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    26, 10, 27, MAP.SurfRentalTileKind: ANIM.RemoveOriginLinkedActors(TileY, TileX);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x000f280b }
procedure DemolishTileOrBuilding(PackedPoint: Pointer; Actor: Byte);
type
  TPoint = TConstructionPoint;
  TNativeCoord = GFX.TMapPoint;
  PNativeCoord = ^TNativeCoord;
var
  Kind, TileX, TileY: Byte;
  Cost: LongInt;
  Origin: TPoint;
  ScanY, ScanX: SmallInt;
  FirstPoint: TPoint;
  Node: PPlacementView;
  BridgeDemolitionCost: LongInt;
  TargetPoint: TPoint absolute PackedPoint;
{$IFNDEF HD_WIN32}
  ScanPoint: TPoint absolute ScanX;
{$ENDIF}

{$F-}
  { ADDRESS: MAIN 0x000f276f }
  procedure ClearDemolitionSegmentTile(SegmentY, SegmentX: Word);
  begin
    ANIM.ClearTileActorsAndSpawnDemolition(SegmentY, SegmentX);
    BridgeDemolitionCost := BridgeDemolitionCost + MAP.ConstructionCosts.DemolitionPerTile;
    MAP.StructureTileKindMap^[SegmentX, SegmentY] := MAP.EmptyStructureTileKind;
    MAP.TileVisualVariantMap^[SegmentX, SegmentY] := 0;
    MAP.TerrainBaseKindMap^[SegmentX, SegmentY] := MAP.WaterTerrainKind;
    MAP.TileOwnerIdMap^[SegmentX, SegmentY] := 0;
    MAP.TileRatingMap^[SegmentX, SegmentY] := 0;
    ANIM.ClearToolPreviewActorSlots(SegmentY, SegmentX);
  end;
{$F+}

begin
  if not GFX.IsValidPackedMapPoint(LongInt(PackedPoint)) then
  begin
    if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusNotPossible);
  end
  else
  begin
    Kind := MAP.StructureTileKindMap^[TargetPoint.X, TargetPoint.Y];
    if not (Kind in DATEN.TerrainDisplayStructureKinds) then
    begin
      if (Actor <> 0) and (MAP.TileOwnerIdMap^[TargetPoint.X, TargetPoint.Y] <> Actor) then
      begin
        if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusNotYourProperty);
      end
      else if Kind <> MAP.ConstructionSiteTileKind then
      begin
        if Kind in DATEN.RevenueRateCappedBuildingKinds then
        begin
          if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusSpectatorsProtest);
        end
        else
        begin
          Cost := GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].BasePrice div 20;
          if (GetActorBalance(Actor) < Cost) and (Actor = ActiveCompany) then
            GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford)
          else
          begin
            AdjustActorBalance(-Cost, Actor);
            if Actor = ActiveCompany then
            begin
              GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
                @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
              GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
            end;
            GFX.NormalizeMapPoint(LongInt(PackedPoint), PNativeCoord(@Origin)^);
            if Actor = ActiveCompany then ANIM.SpawnFloatingValueIndicator(LongInt(Origin), Cost);
            ClearStoredNodeTouristTiles(Origin.Y, Origin.X);
            RemoveLinkedActorsForSelectedKinds(Origin.Y, Origin.X);
            ANIM.ClearTileActorsAndSpawnDemolition(Origin.Y, Origin.X);
            RemoveTileRegionContributions(Byte(Origin.X), Byte(Origin.Y), Kind);
            for TileX := Byte(Origin.X) to
              Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + Origin.X - 1) do
              for TileY := Byte(Origin.Y) to
                Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + Origin.Y - 1) do
              begin
                MAP.StructureTileKindMap^[TileX, TileY] := MAP.EmptyStructureTileKind;
                MAP.TileVisualVariantMap^[TileX, TileY] := 0;
                MAP.RefreshTerrainTile(TileX, TileY);
                MAP.TileOwnerIdMap^[TileX, TileY] := 0;
                MAP.TileRatingMap^[TileX, TileY] := 0;
              end;
            DARSTELL.RedrawMapRect(Origin.X, Origin.Y,
              GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width,
              GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height);
            UEMAP2.RefreshOverviewPlacementArea(Origin.X, Origin.Y,
              GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + Origin.X - 1,
              GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + Origin.Y - 1,
              @PByteValue(MAP.OverviewMapFormPtr)^);
            ANIM.ClearToolPreviewActorSlots(Origin.Y, Origin.X);
          end;
        end;
      end
      else
      begin
        Node := PPlacementView(FindPlacementContainingPoint(TargetPoint.Y, TargetPoint.X));
        with Node^ do
        begin
          for ScanX := CellX to GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX - 1 do
            for ScanY := CellY to GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY - 1 do
            begin
              ANIM.ClearTileActorsAndSpawnDemolition(ScanY, ScanX);
              MAP.StructureTileKindMap^[ScanX, ScanY] := MAP.EmptyStructureTileKind;
              MAP.TileVisualVariantMap^[ScanX, ScanY] := 0;
              MAP.RefreshTerrainTile(Byte(ScanX), Byte(ScanY));
              MAP.TileOwnerIdMap^[ScanX, ScanY] := 0;
              MAP.TileRatingMap^[ScanX, ScanY] := 0;
              ANIM.ClearToolPreviewActorSlots(ScanY, ScanX);
            end;
          Cost := (-GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].BasePrice * LongInt(SignedTicksRemaining)) div
            LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].InitialCountdown);
          AdjustActorBalance(-Cost, Actor);
          if Actor = ActiveCompany then
          begin
            GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
              @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
            GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
            ANIM.SpawnFloatingValueIndicator(PackedPosition, Cost);
          end;
          DARSTELL.RedrawMapBetweenPoints(CellX, CellY,
            GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX - 1,
            GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY - 1);
          UEMAP2.RefreshOverviewPlacementArea(CellX, CellY,
            GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX - 1,
            GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY - 1,
            @PByteValue(MAP.OverviewMapFormPtr)^);
        end;
        SCHLUSS.RemovePlacementNode(Node);
      end;
    end
    else if (MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] >= MAP.FirstRoadTerrainKind) and
      (MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] <= MAP.LastRiverBridgeTerrainKind) then
    begin
      if (Actor <> 0) and (MAP.TileOwnerIdMap^[TargetPoint.X, TargetPoint.Y] <> Actor) then
      begin
        if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusNotYourProperty);
      end
      else if (GetActorBalance(Actor) < MAP.ConstructionCosts.DemolitionPerTile) and (Actor = ActiveCompany) then
        GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford)
      else
      begin
        AdjustActorBalance(-MAP.ConstructionCosts.DemolitionPerTile, Actor);
        ANIM.ClearTileActorsAndSpawnDemolition(TargetPoint.Y, TargetPoint.X);
        if Actor = ActiveCompany then
        begin
          GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -MAP.ConstructionCosts.DemolitionPerTile,
            @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
          GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
          ANIM.SpawnFloatingValueIndicator(LongInt(TargetPoint), MAP.ConstructionCosts.DemolitionPerTile);
        end;
        MAP.TileOwnerIdMap^[TargetPoint.X, TargetPoint.Y] := 0;
        if (MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] >= MAP.FirstRiverBridgeTerrainKind) and
          (MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] <= MAP.LastRiverBridgeTerrainKind) then
        begin
          MAP.StructureTileKindMap^[TargetPoint.X, TargetPoint.Y] := MAP.EmptyStructureTileKind;
          case MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] - MAP.FirstRiverBridgeTerrainKind of
            0: MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] := 59;
            1: MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] := 61;
            2: MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] := 60;
            3: MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] := 62;
          end;
        end
        else
          MAP.RefreshTerrainTile(Byte(TargetPoint.X), Byte(TargetPoint.Y));
        UBERMENU.RefreshAdjacentConstructionTiles(TargetPoint.X, TargetPoint.Y);
        DARSTELL.RedrawMapBetweenPoints(TargetPoint.X - 1, TargetPoint.Y - 1, TargetPoint.X + 1, TargetPoint.Y + 1);
        UEMAP2.RefreshOverviewRemovalArea(TargetPoint.X - 1, TargetPoint.Y - 1, TargetPoint.X + 1, TargetPoint.Y + 1,
          @PByteValue(MAP.OverviewMapFormPtr)^);
        ANIM.ClearToolPreviewActorSlots(TargetPoint.Y, TargetPoint.X);
      end;
    end
    else if (MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] >= MAP.FirstBridgeSpanTerrainKind) and
      (MAP.TerrainBaseKindMap^[TargetPoint.X, TargetPoint.Y] <= MAP.LastBridgeSpanTerrainKind) then
    begin
      if (Actor <> 0) and (MAP.TileOwnerIdMap^[TargetPoint.X, TargetPoint.Y] <> Actor) then
      begin
        if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusNotYourProperty);
      end
      else
      begin
        { kept: BridgeDemolitionCost sums DemolitionPerTile for every bridge tile but is never charged. }
        BridgeDemolitionCost := 0;
{$IFDEF HD_WIN32}
        ScanX := TargetPoint.X;
        ScanY := TargetPoint.Y;
{$ELSE}
        ScanPoint := TargetPoint;
{$ENDIF}
        FirstPoint := TargetPoint;
        case MAP.TileVisualVariantMap^[TargetPoint.X, TargetPoint.Y] of
          2, 4:
            begin
              Dec(ScanX);
              while (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstBridgeSpanTerrainKind) and
                (MAP.TerrainBaseKindMap^[ScanX, ScanY] <= MAP.LastBridgeSpanTerrainKind) do
              begin
                ClearDemolitionSegmentTile(ScanY, ScanX);
{$IFDEF HD_WIN32}
                FirstPoint.X := ScanX;
                FirstPoint.Y := ScanY;
{$ELSE}
                FirstPoint := ScanPoint;
{$ENDIF}
                Dec(ScanX);
              end;
            end;
          3, 5:
            begin
              Inc(ScanY);
              while (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstBridgeSpanTerrainKind) and
                (MAP.TerrainBaseKindMap^[ScanX, ScanY] <= MAP.LastBridgeSpanTerrainKind) do
              begin
                ClearDemolitionSegmentTile(ScanY, ScanX);
{$IFDEF HD_WIN32}
                FirstPoint.X := ScanX;
                FirstPoint.Y := ScanY;
{$ELSE}
                FirstPoint := ScanPoint;
{$ENDIF}
                Inc(ScanY);
              end;
            end;
        end;
{$IFDEF HD_WIN32}
        ScanX := TargetPoint.X;
        ScanY := TargetPoint.Y;
{$ELSE}
        ScanPoint := TargetPoint;
{$ENDIF}
        case MAP.TileVisualVariantMap^[TargetPoint.X, TargetPoint.Y] of
          0, 4:
            begin
              Inc(ScanX);
              while (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstBridgeSpanTerrainKind) and
                (MAP.TerrainBaseKindMap^[ScanX, ScanY] <= MAP.LastBridgeSpanTerrainKind) do
              begin
                ClearDemolitionSegmentTile(ScanY, ScanX);
                Inc(ScanX);
              end;
              Dec(ScanX);
            end;
          1, 5:
            begin
              Dec(ScanY);
              while (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstBridgeSpanTerrainKind) and
                (MAP.TerrainBaseKindMap^[ScanX, ScanY] <= MAP.LastBridgeSpanTerrainKind) do
              begin
                ClearDemolitionSegmentTile(ScanY, ScanX);
                Dec(ScanY);
              end;
              Inc(ScanY);
            end;
        end;
        ClearDemolitionSegmentTile(TargetPoint.Y, TargetPoint.X);
        UBERMENU.RefreshAdjacentConstructionTiles(FirstPoint.X, FirstPoint.Y);
        UBERMENU.RefreshAdjacentConstructionTiles(ScanX, ScanY);
        DARSTELL.RedrawMapBetweenPoints(SmallInt(GFX.MinInt32(FirstPoint.X, ScanX) - 1),
          SmallInt(GFX.MinInt32(FirstPoint.Y, ScanY) - 1),
          SmallInt(GFX.MaxInt32(FirstPoint.X, ScanX) + 1), SmallInt(GFX.MaxInt32(FirstPoint.Y, ScanY) + 1));
        UEMAP2.RefreshOverviewRemovalArea(SmallInt(GFX.MinInt32(FirstPoint.X, ScanX) - 1),
          SmallInt(GFX.MinInt32(FirstPoint.Y, ScanY) - 1),
          SmallInt(GFX.MaxInt32(FirstPoint.X, ScanX) + 1), SmallInt(GFX.MaxInt32(FirstPoint.Y, ScanY) + 1),
          @PByteValue(MAP.OverviewMapFormPtr)^);
      end;
    end
    else if Actor = ActiveCompany then
      GFX.ShowStatusMessage(MAP.StatusNotPossible);
  end;
end;

{ ADDRESS: MAIN 0x000f3271 }
procedure InitializeFinanceAndRegionState;
type
  TLoanRequestFlagArray = array[1..8] of Byte;
var
  Balances: TBalances absolute MAP.ActorLedgerAndWaveStorage;
  LoanRequestFlags: TLoanRequestFlagArray absolute MAP.ActorLoanRequestFlags;
  ActorIndex: Word;
begin
  for ActorIndex := 2 to 8 do
  begin
    Balances[ActorIndex] := MAP.FinanceTerms.InitialFunds;
    SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, Byte(ActorIndex));
  end;
  case DATEN.EconomyDifficulty of
    0:
      begin
        MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit * 2;
        MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
        DATEN.GameFeatureFlags[5] := 0;
        DATEN.PlayerRatingPenaltyFlag := 1;
      end;
    1:
      begin
        { The self-assignment is kept: dropping it changes the generated code. }
        MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit;
        MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
        DATEN.GameFeatureFlags[5] := 1;
        DATEN.PlayerRatingPenaltyFlag := 0;
      end;
    2:
      begin
        MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit div 2;
        MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
        DATEN.GameFeatureFlags[5] := 1;
        DATEN.PlayerRatingPenaltyFlag := 0;
      end;
  end;
  Balances[1] := MAP.FinanceTerms.InitialFunds;
  SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, 1);
{$IFDEF MULTIPLAYER}
  if IsHumanCompany(2) then
  begin
    Balances[2] := Balances[1];
    SetActorLoanBalance(Loans.Balances[1], 2);
  end;
{$ENDIF}
  for ActorIndex := 1 to 8 do
  begin
    SetActorClassZeroCount(0, Byte(ActorIndex));
    LoanRequestFlags[ActorIndex] := 0;
  end;
  RandomizeSineWaveDivisors;
  SCHLUSS.ResetPlacementList;
  SCHLUSS.ResetFirstRegionChildList;
  SCHLUSS.ResetSecondRegionChildList;
  SCHLUSS.InitializeRegionList;
  AllocateGlobalStatisticsState;
  AllocateActorStatusTable;
end;

{ ADDRESS: MAIN 0x000f33c6 }
procedure ReleaseRegionAndActorState;
begin
  FreeActorStatusTable;
  FreeGlobalStatisticsState;
  FreeRegionList;
  FreePlacementList;
  FreeFirstRegionChildList;
  FreeSecondRegionChildList;
end;

{ ADDRESS: MAIN 0x000f33e5 }
procedure WriteFinanceAndStatisticsState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, GlobalStatisticsSlot.State^, SizeOf(TGlobalStatisticsView));
  BlockWrite(StateFile, MAP.ActorStatusPtr^, SizeOf(MAP.TActorStatusTable));
  BlockWrite(StateFile, MAP.ActorLoanRequestFlags, 8);
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.Balances, 32);
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.LoanBalances, 32);
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.LoanCharges, 32);
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.ClassZeroCounts, 32);
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.PrimaryWaveDivisor, 2);
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.SecondaryWaveDivisor, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x000f34ad }
procedure ReadFinanceAndStatisticsState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, GlobalStatisticsSlot.State^, SizeOf(TGlobalStatisticsView));
  BlockRead(StateFile, MAP.ActorStatusPtr^, SizeOf(MAP.TActorStatusTable));
  BlockRead(StateFile, MAP.ActorLoanRequestFlags, 8);
  BlockRead(StateFile, MAP.ActorLedgerAndWave.Balances, 32);
  BlockRead(StateFile, MAP.ActorLedgerAndWave.LoanBalances, 32);
  BlockRead(StateFile, MAP.ActorLedgerAndWave.LoanCharges, 32);
  BlockRead(StateFile, MAP.ActorLedgerAndWave.ClassZeroCounts, 32);
  BlockRead(StateFile, MAP.ActorLedgerAndWave.PrimaryWaveDivisor, 2);
  BlockRead(StateFile, MAP.ActorLedgerAndWave.SecondaryWaveDivisor, 2);
  {$I+}
end;
end.
