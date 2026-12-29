unit WORLDOBJ;
{ Pascal reconstruction of German code segment 15 (13684 bytes).
  Role: world-object placement, actor balances and region membership.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses Classes, UIBASE;

const
  { Direct player-cursor construction category, outside AI build categories 0..10. }
  DirectConstructionCategory = 11;

type
  TConstructionPoint = packed record X, Y: SmallInt; end;

procedure TriggerPhaseScheduledNodeEvents(FramePhase: SmallInt);
function GetActorGuestCount(Actor: Byte): LongInt;
procedure SetActorGuestCount(Count: LongInt; Actor: Byte);
function GetActorBalance(Actor: Byte): LongInt;
procedure AdjustActorBalance(Amount: LongInt; Actor: Byte);
procedure SetActorLoanBalance(Amount: LongInt; Actor: Byte);
function GetActorLoanBalance(Actor: Byte): LongInt;
function GetActorLoanInterestCharge(Actor: Byte): LongInt;
procedure TryTakeActorLoan(Amount: LongInt; Actor: Byte);
procedure TryRepayActorLoan(Amount: LongInt; Actor: Byte);
function ComputeCompositeSineWave(WaveInput: LongInt): Byte;
procedure TransformStatisticsVector(Vector: UIBASE.PRegionStatisticsRow);
procedure UpdateCellRegionMembership(TileX, TileY: Byte);
procedure RemoveCellFromRegion(TileX, TileY: Byte);
function FindClassifiedNodeAtPoint(TileY, TileX: SmallInt): UIBASE.PRegionChildCoordinatesView;
procedure QueryClassifiedNodeValues(TileY, TileX: SmallInt; var ConditionValue: Byte;
  var TotalValue, UnitValue: LongInt;
  var CountOrPercent: SmallInt; var DistanceValue, ValueScore: Byte);
function FindPlacementContainingPoint(TileY, TileX: SmallInt): UIBASE.PPlacementNode;
procedure PlaceConstruction(Position: LongInt; Kind, Actor, CategoryIndex: Byte; Amount: LongInt);
procedure CompleteTimedPlacement(PlacementPtr: UIBASE.PPlacementNode);
function TryPlaceConstructionLine(StartY, StartX, EndY, EndX: SmallInt; var LastPoint: TConstructionPoint;
  Actor: Byte): Boolean;
procedure DemolishTileOrBuilding(PackedPoint: Pointer; Actor: Byte);
procedure InitializeFinanceAndRegionState;
procedure ReleaseRegionAndActorState;
procedure WriteFinanceAndStatisticsState(var StateFile: file);
procedure ReadFinanceAndStatisticsState(var StateFile: file);

implementation

uses {$IFDEF PLUS}ACHIEVE, {$ENDIF}{$IFDEF EXPANDED}SESSION, {$ENDIF}
  DATEN, MODEBAR, BAUMENU, GFX, DARSTELL, SCHLUSS, GELDMENU, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;

var
  FinanceMenuForm: GELDMENU.TGeldmenuform absolute MAP.FinanceMenuFormPtr;

{ ADDRESS: ENGLISH 0x00100002 }
{ ADDRESS: ERWEITERT 0x00100002 }
{ ADDRESS: MAIN 0x000f0002 }
procedure TriggerPhaseScheduledNodeEvents(FramePhase: SmallInt);
const
  SpawnPhaseCount = 30;
  ChancePercentRange = 100;
var
  LodgingNode: SCHLUSS.PLodgingNode;
  FacilityNode: SCHLUSS.PFacilityNode;
begin
  LodgingNode := MAP.LodgingHeadOffset;
  while LodgingNode <> nil do
  begin
    with LodgingNode^ do
      if LongInt(FramePhase) = (LongInt(TileX) + LongInt(TileY)) mod SpawnPhaseCount then
        if Random(ChancePercentRange) < (LongInt(OccupiedGuests) * ChancePercentRange) div
          LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity) then
          EREIGN.SpawnActorsForTileKind(PackedPosition);
    LodgingNode := LodgingNode^.Next;
  end;
  FacilityNode := MAP.FacilityHeadOffset;
  while FacilityNode <> nil do
  begin
    with FacilityNode^ do
      if LongInt(FramePhase) = (LongInt(TileX) * LongInt(TileY)) mod SpawnPhaseCount then
        if AllocatedPercent > Random(ChancePercentRange) then EREIGN.SpawnActorsForTileKind(PackedPosition);
    FacilityNode := FacilityNode^.Next;
  end;
end;

{ ADDRESS: ENGLISH 0x0010014c }
{ ADDRESS: ERWEITERT 0x0010014c }
{ ADDRESS: MAIN 0x000f014c }
function GetActorGuestCount(Actor: Byte): LongInt;
begin
  GetActorGuestCount := MAP.ActorLedgerAndWave.GuestCounts[Actor];
end;

{ ADDRESS: ENGLISH 0x00100172 }
{ ADDRESS: ERWEITERT 0x00100172 }
{ ADDRESS: MAIN 0x000f0172 }
procedure SetActorGuestCount(Count: LongInt; Actor: Byte);
begin
  MAP.ActorLedgerAndWave.GuestCounts[Actor] := Count;
end;

{ ADDRESS: ENGLISH 0x00100191 }
{ ADDRESS: ERWEITERT 0x00100191 }
{ ADDRESS: MAIN 0x000f0191 }
function GetActorBalance(Actor: Byte): LongInt;
begin
  if DATEN.OwnerColorState.EndingAndFinanceFlags[DATEN.FreeBuildModeFlag] = 0 then
  begin
    if (Actor >= 1) and (Actor <= DATEN.ActorCountState.LastConfiguredActorIndex) then
      GetActorBalance := MAP.ActorLedgerAndWave.Balances[Actor]
    else
      GetActorBalance := 100000000;
  end
  else
    GetActorBalance := 100000000;
end;

{ ADDRESS: ENGLISH 0x001001e7 }
{ ADDRESS: ERWEITERT 0x001001e7 }
{ ADDRESS: MAIN 0x000f01e7 }
procedure AdjustActorBalance(Amount: LongInt; Actor: Byte);
const
  MaxBalance = MaxLongInt;
  MinBalance = -2147483647 - 1;
begin
  if (DATEN.OwnerColorState.EndingAndFinanceFlags[DATEN.FreeBuildModeFlag] = 0) and (Actor >= 1) and
    (Actor <= DATEN.ActorCountState.LastConfiguredActorIndex) then
  begin
    if (Amount > 0) and (MAP.ActorLedgerAndWave.Balances[Actor] > 0) then
    begin
      if MaxBalance - MAP.ActorLedgerAndWave.Balances[Actor] - Amount < 0 then
        MAP.ActorLedgerAndWave.Balances[Actor] := MaxBalance
      else
        MAP.ActorLedgerAndWave.Balances[Actor] := MAP.ActorLedgerAndWave.Balances[Actor] + Amount;
    end
    else if (Amount < 0) and (MAP.ActorLedgerAndWave.Balances[Actor] < 0) then
    begin
      if MinBalance - MAP.ActorLedgerAndWave.Balances[Actor] - Amount > 0 then
        MAP.ActorLedgerAndWave.Balances[Actor] := MinBalance
      else
        MAP.ActorLedgerAndWave.Balances[Actor] := MAP.ActorLedgerAndWave.Balances[Actor] + Amount;
    end
    else
      MAP.ActorLedgerAndWave.Balances[Actor] := MAP.ActorLedgerAndWave.Balances[Actor] + Amount;
    if Actor = ActiveCompany then
      GFX.DrawSignedInfoText(GFX.FormatScaledInteger(MAP.ActorLedgerAndWave.Balances[ActiveCompany]) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    if ({$IFDEF PLUS}not IsHumanCompany(Actor){$ELSE}Actor > 1{$ENDIF}) and (Amount < 0) then
      case DATEN.EconomyDifficulty of
        DATEN.EconomyDifficultyNormal:
          MAP.ActorLedgerAndWave.Balances[Actor] := MAP.ActorLedgerAndWave.Balances[Actor] - Amount div 6;
        DATEN.EconomyDifficultyHard:
          MAP.ActorLedgerAndWave.Balances[Actor] := MAP.ActorLedgerAndWave.Balances[Actor] - Amount div 3;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00100466 }
{ ADDRESS: ERWEITERT 0x00100466 }
{ ADDRESS: MAIN 0x000f0466 }
procedure SetActorLoanBalance(Amount: LongInt; Actor: Byte);
begin
  MAP.ActorLedgerAndWave.LoanBalances[Actor] := Amount;
  MAP.ActorLedgerAndWave.LoanCharges[Actor] := ((MAP.ActorLedgerAndWave.LoanBalances[Actor] div 24) *
    MAP.FinanceTerms.LoanChargeFactor) div 50;
end;

{$F-}
{ ADDRESS: ENGLISH 0x001004ce }
{ ADDRESS: ERWEITERT 0x001004ce }
{ ADDRESS: MAIN 0x000f04ce }
procedure AdjustActorLoanBalance(Amount: LongInt; Actor: Byte);
begin
  MAP.ActorLedgerAndWave.LoanBalances[Actor] := MAP.ActorLedgerAndWave.LoanBalances[Actor] + Amount;
  if MAP.ActorLedgerAndWave.LoanBalances[Actor] < 0 then
    MAP.ActorLedgerAndWave.LoanBalances[Actor] := 0;
  MAP.ActorLedgerAndWave.LoanCharges[Actor] := ((MAP.ActorLedgerAndWave.LoanBalances[Actor] div 24) *
    MAP.FinanceTerms.LoanChargeFactor) div 50;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0010057a }
{ ADDRESS: ERWEITERT 0x0010057a }
{ ADDRESS: MAIN 0x000f057a }
function GetActorLoanBalance(Actor: Byte): LongInt;
begin
  GetActorLoanBalance := MAP.ActorLedgerAndWave.LoanBalances[Actor];
end;

{ ADDRESS: ENGLISH 0x001005a0 }
{ ADDRESS: ERWEITERT 0x001005a0 }
{ ADDRESS: MAIN 0x000f05a0 }
function GetActorLoanInterestCharge(Actor: Byte): LongInt;
begin
  GetActorLoanInterestCharge := MAP.ActorLedgerAndWave.LoanCharges[Actor];
end;

{ ADDRESS: ENGLISH 0x001005c6 }
{ ADDRESS: ERWEITERT 0x001005c6 }
{ ADDRESS: MAIN 0x000f05c6 }
procedure TryTakeActorLoan(Amount: LongInt; Actor: Byte);
begin
  if MAP.FinanceTerms.LoanLimit - Amount >= GetActorLoanBalance(Actor) then
  begin
    AdjustActorBalance(Amount, Actor);
    AdjustActorLoanBalance(Amount, Actor);
  end
  else
    MAP.ActorLoanRequestFlags[Actor] := 1;
end;

{ ADDRESS: ENGLISH 0x0010061b }
{ ADDRESS: ERWEITERT 0x0010061b }
{ ADDRESS: MAIN 0x000f061b }
procedure TryRepayActorLoan(Amount: LongInt; Actor: Byte);
begin
  if (GetActorBalance(Actor) >= Amount) and (GetActorLoanBalance(Actor) > 0) then
  begin
    AdjustActorBalance(-Amount, Actor);
    AdjustActorLoanBalance(-Amount, Actor);
    MAP.ActorLoanRequestFlags[Actor] := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00100692 }
{ ADDRESS: ERWEITERT 0x00100692 }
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
{ ADDRESS: ENGLISH 0x0010075f }
{ ADDRESS: ERWEITERT 0x0010075f }
{ ADDRESS: MAIN 0x000f075f }
procedure RandomizeSineWaveDivisors;
begin
  MAP.ActorLedgerAndWave.PrimaryWaveDivisor := Random(2000) + 2000;
  MAP.ActorLedgerAndWave.SecondaryWaveDivisor := Random(200) + 300;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00100780 }
{ ADDRESS: ERWEITERT 0x00100780 }
{ ADDRESS: MAIN 0x000f0780 }
procedure TransformStatisticsVector(Vector: UIBASE.PRegionStatisticsRow);
var
  TransformedVector: DATEN.TRegionStatisticsRow;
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
      Product := Vector^.Bands[InputIndex] *
        LongInt(MAP.EconomyModelState.Statistics.StatisticsMatrix^[OutputIndex, InputIndex]);
      TransformedVector.Bands[OutputIndex] := TransformedVector.Bands[OutputIndex] +
        Product div MAP.EconomyModelState.Statistics.StatisticsDivisor;
      RemainderCarry := RemainderCarry + Product mod MAP.EconomyModelState.Statistics.StatisticsDivisor;
      if RemainderCarry >= MAP.EconomyModelState.Statistics.StatisticsDivisor then
      begin
        Inc(TransformedVector.Bands[OutputIndex]);
        RemainderCarry := RemainderCarry - MAP.EconomyModelState.Statistics.StatisticsDivisor;
      end;
    end;
    TransformedVector.Total := TransformedVector.Total + TransformedVector.Bands[OutputIndex];
  end;
  Vector^ := TransformedVector;
end;

{$F-}
{ ADDRESS: ENGLISH 0x001008b2 }
{ ADDRESS: ERWEITERT 0x001008b2 }
{ ADDRESS: MAIN 0x000f08b2 }
procedure AllocateGlobalStatisticsState;
var
  UnusedFrameWord: Word;
begin
  GetMem(MAP.GlobalStatisticsPtr, SizeOf(DATEN.TGlobalStatistics));
  with MAP.GlobalStatisticsPtr^ do
  begin
    DATEN.ClearRegionStatistics(@CapacityBoard);
    DATEN.ClearRegionStatistics(@GuestBoard);
    ClassNineOrTenRegionCount := 0;
    WaveValue := ComputeCompositeSineWave(0);
  end;
end;

{ ADDRESS: ENGLISH 0x00100903 }
{ ADDRESS: ERWEITERT 0x00100903 }
{ ADDRESS: MAIN 0x000f0903 }
procedure FreeGlobalStatisticsState;
begin
  FreeMem(MAP.GlobalStatisticsPtr, SizeOf(DATEN.TGlobalStatistics));
end;

{ ADDRESS: ENGLISH 0x00100918 }
{ ADDRESS: ERWEITERT 0x00100918 }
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
      BankruptcyEventIssued[ActorIndex] := DATEN.ActorCountState.LastConfiguredActorIndex < ActorIndex;
    end;
    AdvertisingLevels[1] := 0;
{$IFDEF PLUS}
    if IsHumanCompany(2) then AdvertisingLevels[2] := AdvertisingLevels[1];
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x001009e1 }
{ ADDRESS: ERWEITERT 0x001009e1 }
{ ADDRESS: MAIN 0x000f09e1 }
procedure FreeActorStatusTable;
begin
  FreeMem(MAP.ActorStatusPtr, SizeOf(MAP.TActorStatusTable));
end;
{$F+}

{ ADDRESS: ENGLISH 0x001009f6 }
{ ADDRESS: ERWEITERT 0x001009f6 }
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
  if TileX <= MAP.LastInteriorTileIndex then
    Down := MAP.TerrainHeightMap^[TileX + 1, TileY]
  else
    Down := 0;
  if TileY <= MAP.LastInteriorTileIndex then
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

{ ADDRESS: ENGLISH 0x00100d00 }
{ ADDRESS: ERWEITERT 0x00100d00 }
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
  if TileX <= MAP.LastInteriorTileIndex then
    Down := MAP.TerrainHeightMap^[TileX + 1, TileY]
  else
    Down := 0;
  if TileY <= MAP.LastInteriorTileIndex then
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
{ ADDRESS: ENGLISH 0x00100eda }
{ ADDRESS: ERWEITERT 0x00100eda }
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
    case MAP.BuildingAttributesPtr^[Kind].ClassID of
      6:
        Region^.PalmAndFootprintCount :=
          Region^.PalmAndFootprintCount + LongInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantSpan);
    else
      Region^.SecondaryRegionCount :=
        Region^.SecondaryRegionCount + LongInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantSpan);
    end;
    case DATEN.ClassCategories[MAP.BuildingAttributesPtr^[Kind].ClassID] of
      0:
        begin
          SCHLUSS.AddLodgingNode(TileX, TileY, Kind);
          with Region^ do
            CapacityBoard.Groups[-1].Total :=
              CapacityBoard.Groups[-1].Total + LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
          with MAP.GlobalStatisticsPtr^ do
            CapacityBoard.Groups[-1].Total :=
              CapacityBoard.Groups[-1].Total + LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
        end;
      1:
        begin
          SCHLUSS.AddFacilityNode(TileX, TileY, Kind);
          with Region^ do
            CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total +
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
          with MAP.GlobalStatisticsPtr^ do
            CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total +
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
        end;
      2:
        begin
          SCHLUSS.AddFacilityNode(TileX, TileY, Kind);
          with Region^ do
            CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] +
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
          with MAP.GlobalStatisticsPtr^ do
            CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] +
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
        end;
    end;
    case MAP.BuildingAttributesPtr^[Kind].ClassID of
      MAP.AirportBuildingClassId:
        begin
          Inc(Region^.ClassNineOrTenTileCount);
          with MAP.GlobalStatisticsPtr^ do
            if Region^.ClassNineOrTenTileCount = 1 then
              Inc(ClassNineOrTenRegionCount);
        end;
      MAP.HarborBuildingClassId:
        begin
          Inc(Region^.ClassNineOrTenTileCount);
          with MAP.GlobalStatisticsPtr^ do
            if Region^.ClassNineOrTenTileCount = 1 then
              Inc(ClassNineOrTenRegionCount);
        end;
    end;
    GFX.ApplyTileCoarseMapEffect(TileX, TileY, Kind, 0);
  end;
end;

{ ADDRESS: ENGLISH 0x0010124e }
{ ADDRESS: ERWEITERT 0x0010124e }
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
    case MAP.BuildingAttributesPtr^[Kind].ClassID of
      6:
        Region^.PalmAndFootprintCount :=
          Region^.PalmAndFootprintCount - LongInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantSpan);
    else
      Region^.SecondaryRegionCount :=
        Region^.SecondaryRegionCount - LongInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantSpan);
    end;
    case DATEN.ClassCategories[MAP.BuildingAttributesPtr^[Kind].ClassID] of
      0:
        begin
          SCHLUSS.RemoveLodgingNodeAtTile(TileX, TileY);
          with Region^ do
            CapacityBoard.Groups[-1].Total :=
              CapacityBoard.Groups[-1].Total - LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
          with MAP.GlobalStatisticsPtr^ do
            CapacityBoard.Groups[-1].Total :=
              CapacityBoard.Groups[-1].Total - LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
        end;
      1:
        begin
          SCHLUSS.RemoveFacilityNodeAtTile(TileX, TileY);
          with Region^ do
            CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total -
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
          with MAP.GlobalStatisticsPtr^ do
            CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total :=
              CapacityBoard.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Total -
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
        end;
      2:
        begin
          SCHLUSS.RemoveFacilityNodeAtTile(TileX, TileY);
          with Region^ do
            CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] -
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
          with MAP.GlobalStatisticsPtr^ do
            CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] :=
              CapacityBoard.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))] -
              LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
        end;
    end;
    case MAP.BuildingAttributesPtr^[Kind].ClassID of
      MAP.AirportBuildingClassId:
        begin
          Dec(Region^.ClassNineOrTenTileCount);
          with MAP.GlobalStatisticsPtr^ do
            if Region^.ClassNineOrTenTileCount = 0 then
              Dec(ClassNineOrTenRegionCount);
        end;
      MAP.HarborBuildingClassId:
        begin
          Dec(Region^.ClassNineOrTenTileCount);
          with MAP.GlobalStatisticsPtr^ do
            if Region^.ClassNineOrTenTileCount = 0 then
              Dec(ClassNineOrTenRegionCount);
        end;
    end;
    GFX.ApplyTileCoarseMapEffect(TileX, TileY, Kind, 1);
  end;
end;

{ ADDRESS: ENGLISH 0x001015d9 }
{ ADDRESS: ERWEITERT 0x001015d9 }
{ ADDRESS: MAIN 0x000f15d9 }
procedure RegisterPendingPlacement(TileX, TileY, TileKind: Byte; CategoryIndex: ShortInt);
var
  Owner: Byte;
begin
  Owner := MAP.TileOwnerIdMap^[TileX, TileY];
  SCHLUSS.AddPlacementNode(TileX, TileY, TileKind, Byte(CategoryIndex));
  if (Owner >= 2) {$IFDEF PLUS}and not IsHumanCompany(Owner){$ENDIF} and
      (Owner <= DATEN.ActorCountState.LastConfiguredActorIndex) then
    MAP.EconomyModelState.CategoryCapacities^[Owner, CategoryIndex] :=
      MAP.EconomyModelState.CategoryCapacities^[Owner, CategoryIndex] +
      MAP.BuildingAttributesPtr^[TileKind].Capacity;
end;

{ ADDRESS: ENGLISH 0x00101684 }
{ ADDRESS: ERWEITERT 0x00101684 }
{ ADDRESS: MAIN 0x000f1684 }
procedure RemoveTileRegionContributions(TileX, TileY, TileKind: Byte);
begin
  SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
end;
{$F+}

{ ADDRESS: ENGLISH 0x0010169a }
{ ADDRESS: ERWEITERT 0x0010169a }
{ ADDRESS: MAIN 0x000f169a }
function FindClassifiedNodeAtPoint(TileY, TileX: SmallInt): UIBASE.PRegionChildCoordinatesView;
var
  Current: SCHLUSS.PRegionChildCoordinatesView;
  Found: Boolean;
  Point: GFX.TMapPoint;
{$IFNDEF WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
  { The native miss has an undefined result. }
{$IFDEF PLUS}
  FindClassifiedNodeAtPoint := nil;
{$ENDIF}
  Found := False;
  GFX.NormalizeMapPoint({$IFDEF WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Point);
  case DATEN.ClassCategories[MAP.BuildingAttributesPtr^[MAP.StructureTileKindMap^[Point.X,
        Point.Y]].ClassID] of
    0:
      begin
        Current := SCHLUSS.PRegionChildCoordinatesView(MAP.LodgingHeadOffset);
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
        Current := SCHLUSS.PRegionChildCoordinatesView(MAP.FacilityHeadOffset);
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

{ ADDRESS: ENGLISH 0x001017a0 }
{ ADDRESS: ERWEITERT 0x001017a0 }
{ ADDRESS: MAIN 0x000f17a0 }
procedure QueryClassifiedNodeValues(TileY, TileX: SmallInt; var ConditionValue: Byte;
  var TotalValue, UnitValue: LongInt;
  var CountOrPercent: SmallInt; var DistanceValue, ValueScore: Byte);
var
  LodgingNode: SCHLUSS.PLodgingNode;
  FacilityNode: SCHLUSS.PFacilityNode;
  Found: Boolean;
  Point: GFX.TMapPoint;
{$IFNDEF WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
  Found := False;
  GFX.NormalizeMapPoint({$IFDEF WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Point);
  CountOrPercent := 0;
  case DATEN.ClassCategories[MAP.BuildingAttributesPtr^[MAP.StructureTileKindMap^[Point.X,
        Point.Y]].ClassID] of
    0:
      begin
        LodgingNode := MAP.LodgingHeadOffset;
        while (LodgingNode <> nil) and not Found do
        begin
          if (LodgingNode^.UnsignedX = Point.X) and (LodgingNode^.UnsignedY = Point.Y) then
          begin
            ConditionValue := LodgingNode^.Condition;
            TotalValue := LodgingNode^.Fee * LongInt(LodgingNode^.OccupiedGuests);
            UnitValue := LodgingNode^.Fee;
            CountOrPercent := LodgingNode^.OccupiedGuests;
            DistanceValue := LodgingNode^.DistanceLookupValue;
            ValueScore := LodgingNode^.ValueRatioScore;
            Found := True;
          end;
          LodgingNode := LodgingNode^.Next;
        end;
      end;
    1, 2:
      begin
        FacilityNode := MAP.FacilityHeadOffset;
        while (FacilityNode <> nil) and not Found do
        begin
          if (FacilityNode^.UnsignedX = Point.X) and (FacilityNode^.UnsignedY = Point.Y) then
          begin
            ConditionValue := FacilityNode^.Condition;
            TotalValue := (FacilityNode^.Price * LongInt(FacilityNode^.AllocatedPercent)) div 100;
            UnitValue := FacilityNode^.Price;
            CountOrPercent := FacilityNode^.AllocatedPercent;
            DistanceValue := FacilityNode^.DistanceLookupValue;
            Found := True;
          end;
          FacilityNode := FacilityNode^.Next;
        end;
      end;
  end;
  if not Found then
  begin
    ConditionValue := 0;
    TotalValue := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00101995 }
{ ADDRESS: ERWEITERT 0x00101995 }
{ ADDRESS: MAIN 0x000f1995 }
function FindPlacementContainingPoint(TileY, TileX: SmallInt): UIBASE.PPlacementNode;
var
  Current: SCHLUSS.PPlacementNode;
  UnusedFrameWordA, UnusedFrameWordB: Word;
  Found: Boolean;
begin
  FindPlacementContainingPoint := nil;
  if MAP.StructureTileKindMap^[TileX, TileY] = MAP.ConstructionSiteTileKind then
  begin
    Found := False;
    Current := MAP.PlacementHeadOffset;
    while (Current <> nil) and not Found do
    begin
      with Current^ do
        if (CellX <= TileX) and (CellY <= TileY) and
          (MAP.TileRenderDefinitionsPtr^[Kind].Width + CellX > TileX) and
          (MAP.TileRenderDefinitionsPtr^[Kind].Height + CellY > TileY) then
        begin
          Found := True;
          FindPlacementContainingPoint := Current;
        end;
      Current := Current^.Next;
    end;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00101a66 }
{ ADDRESS: ERWEITERT 0x00101a66 }
{ ADDRESS: MAIN 0x000f1a66 }
procedure SetClassifiedNodeDistanceLookupAtPoint(TileY, TileX: SmallInt; DistanceLookupValue: Byte);
var
  LodgingNode: SCHLUSS.PLodgingNode;
  FacilityNode: SCHLUSS.PFacilityNode;
  Found: Boolean;
  Point: GFX.TMapPoint;
{$IFNDEF WIN32}
  PackedTile: LongInt absolute TileX;
{$ENDIF}
begin
  Found := False;
  GFX.NormalizeMapPoint({$IFDEF WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Point);
  case DATEN.ClassCategories[MAP.BuildingAttributesPtr^[MAP.StructureTileKindMap^[Point.X,
        Point.Y]].ClassID] of
    0:
      begin
        LodgingNode := MAP.LodgingHeadOffset;
        while (LodgingNode <> nil) and not Found do
        begin
          if (LodgingNode^.UnsignedX = Point.X) and (LodgingNode^.UnsignedY = Point.Y) then
          begin
            LodgingNode^.DistanceLookupValue := DistanceLookupValue;
            Found := True;
          end;
          LodgingNode := LodgingNode^.Next;
        end;
      end;
    1, 2:
      begin
        FacilityNode := MAP.FacilityHeadOffset;
        while (FacilityNode <> nil) and not Found do
        begin
          if (FacilityNode^.UnsignedX = Point.X) and (FacilityNode^.UnsignedY = Point.Y) then
          begin
            FacilityNode^.DistanceLookupValue := DistanceLookupValue;
            Found := True;
          end;
          FacilityNode := FacilityNode^.Next;
        end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00101b5e }
{ ADDRESS: ERWEITERT 0x00101b5e }
{ ADDRESS: MAIN 0x000f1b5e }
procedure InitializeConstructionFootprint(Kind: Byte; OriginY, OriginX: SmallInt; Actor: Byte; CategoryIndex: ShortInt);
var
  Region: SCHLUSS.PRegionState;
  TileX, TileY: Byte;
begin
  Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(OriginX, OriginY));
  for TileX := Byte(OriginX) to Byte(MAP.TileRenderDefinitionsPtr^[Kind].Width + OriginX - 1) do
    for TileY := Byte(OriginY) to Byte(MAP.TileRenderDefinitionsPtr^[Kind].Height + OriginY - 1) do
    begin
      if MAP.StructureTileKindMap^[TileX, TileY] = MAP.PalmTreeTileKind then
      begin
        Dec(Region^.PalmAndFootprintCount);
        GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.PalmTreeTileKind, 1);
      end;
      MAP.StructureTileKindMap^[TileX, TileY] := MAP.ConstructionSiteTileKind;
      GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.ConstructionSiteTileKind, 0);
      MAP.TileVisualVariantMap^[TileX, TileY] :=
        Random(MAP.TileRenderDefinitionsPtr^[MAP.ConstructionSiteTileKind].VariantCount);
      MAP.TileOwnerIdMap^[TileX, TileY] := Actor;
    end;
  DARSTELL.RedrawMapRect(OriginX, OriginY, MAP.TileRenderDefinitionsPtr^[Kind].Width,
    MAP.TileRenderDefinitionsPtr^[Kind].Height);
  UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewChangedArea(OriginX, OriginY,
    MAP.TileRenderDefinitionsPtr^[Kind].Width + OriginX - 1, MAP.TileRenderDefinitionsPtr^[Kind].Height + OriginY - 1);
  RegisterPendingPlacement(Byte(OriginX), Byte(OriginY), Kind, CategoryIndex);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00101d21 }
{ ADDRESS: ERWEITERT 0x00101d21 }
{ ADDRESS: MAIN 0x000f1d21 }
procedure PlaceConstruction(Position: LongInt; Kind, Actor, CategoryIndex: Byte; Amount: LongInt);
begin
  if Kind = MAP.PalmTreeTileKind then
    DATEN.PlacePalmTree(GFX.TSignedMapPoint(Position).Y, GFX.TSignedMapPoint(Position).X)
  else
    InitializeConstructionFootprint(Kind, GFX.TSignedMapPoint(Position).Y, GFX.TSignedMapPoint(Position).X,
      Actor, CategoryIndex);
{$IFDEF PLUS}
  if Kind = MAP.PalmTreeTileKind then ACHIEVE.OnPalmPlanted(Actor);
{$ENDIF}
  AdjustActorBalance(-Amount, Actor);
  if Actor = ActiveCompany then
  begin
    FinanceMenuForm.AddFinanceAccountValue(FinanceAccountInvestments,
      -MAP.BuildingPricesPtr^[Kind].BasePrice);
    FinanceMenuForm.RefreshFinanceTotalsIfVisible;
    ANIM.SpawnFloatingValueIndicator(Position, Amount);
  end;
  { Exclusion code 1 also removes the choice after placement. }
  if (MAP.BuildingAttributesPtr^[Kind].BuildChoiceExclusionCode = 1) and
    (Actor = ActiveCompany){$IFDEF PLUS} and not GFX.ActsForGuest{$ENDIF} then
  begin
    BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).RemoveBuildMenuChoice(Kind);
    MAP.MainMenuItemIndex := MAP.MapToolPointer;
    ToggleSelectedModeButton;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00101de9 }
{ ADDRESS: ERWEITERT 0x00101de9 }
{ ADDRESS: MAIN 0x000f1de9 }
procedure ApplyCompletedPlacementTiles(PlacementPtr: UIBASE.PPlacementNode);
var
  TileX, TileY, Variant: Byte;
  UnusedFrameBytes: array[0..4] of Byte;
begin
  with PlacementPtr^ do
  begin
    if SmallInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantCount) > 1 then
      case Kind of
        { kept: this label order is the native compare order; sorting the labels changes the generated code. }
        MAP.PalmTreeTileKind, MAP.CampingSiteTileKind, MAP.KioskTileKind:
          Variant :=
            Byte(LongInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantSpan) *
              LongInt(Random(SmallInt(MAP.TileRenderDefinitionsPtr^[Kind].VariantCount))));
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
    for TileY := Byte(CellY) to Byte(MAP.TileRenderDefinitionsPtr^[Kind].Height + CellY - 1) do
      for TileX := Byte(CellX) to Byte(MAP.TileRenderDefinitionsPtr^[Kind].Width + CellX - 1) do
      begin
        GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.ConstructionSiteTileKind, 1);
        MAP.StructureTileKindMap^[TileX, TileY] := Kind;
        MAP.TileVisualVariantMap^[TileX, TileY] := Byte(Word(Variant + TileX - CellX) +
            Word(MAP.TileRenderDefinitionsPtr^[Kind].Width) * Word(TileY - CellY));
      end;
    AddTileToRegionStatistics(Byte(CellX), Byte(CellY), Kind);
    DARSTELL.RedrawMapRect(CellX, CellY, MAP.TileRenderDefinitionsPtr^[Kind].Width,
      MAP.TileRenderDefinitionsPtr^[Kind].Height);
    UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewLayers1To4Area(CellX, CellY,
      MAP.TileRenderDefinitionsPtr^[Kind].Width, MAP.TileRenderDefinitionsPtr^[Kind].Height);
    UBERMENU.RefreshMenu;
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0010203d }
{ ADDRESS: ERWEITERT 0x0010203d }
{ ADDRESS: MAIN 0x000f203d }
procedure CompleteTimedPlacement(PlacementPtr: UIBASE.PPlacementNode);
var
  Owner: Byte;
begin
  ApplyCompletedPlacementTiles(PlacementPtr);
  with PlacementPtr^ do
  begin
    Owner := MAP.TileOwnerIdMap^[CellX, CellY];
    if (Owner >= 2) {$IFDEF PLUS}and not IsHumanCompany(Owner){$ENDIF} and
      (Owner <= DATEN.ActorCountState.LastConfiguredActorIndex) then
      MAP.EconomyModelState.CategoryCapacities^[Owner, SignedCategoryIndex] :=
        MAP.EconomyModelState.CategoryCapacities^[Owner, SignedCategoryIndex] -
        LongInt(MAP.BuildingAttributesPtr^[Kind].Capacity);
    ANIM.RemoveConstructionSiteActorsInFootprint(CellY, CellX, Kind);
    if Kind in [MAP.TennisArenaIdleTileKind..MAP.LastMissHolidayActiveTileKind] then
      SOUND.QueueBuildingSpecialEvent(PackedPosition, Kind)
    else if Kind in DATEN.Scenario11ObjectKinds then
      MAP.ActorStatusPtr^.Ratings[Owner] := Byte(GFX.MinInt32(100, LongInt(MAP.ActorStatusPtr^.Ratings[Owner] + 30)));
  end;
  SCHLUSS.RemovePlacementNode(PlacementPtr);
{$IFDEF PLUS}
  if LanMatch then DARSTELL.RenderFullMapView;
{$ENDIF}
end;

{$F-}
{ ADDRESS: ENGLISH 0x00102178 }
{ ADDRESS: ERWEITERT 0x00102178 }
{ ADDRESS: MAIN 0x000f2178 }
procedure RefreshRegionNodeDistanceLookupsAroundLine(StartX, StartY, EndX, EndY: SmallInt);
var
  TileY, TileX: SmallInt;
  Region: SCHLUSS.PRegionState;
begin
  Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(StartX, StartY));
  if (MAP.PointerInput.DragStartTerrainKind <> MAP.WaterTerrainKind) and
    (MAP.PointerInput.DragStartTerrainKind <> MAP.ShoreTerrainKind) then
    Region^.SecondaryRegionCount :=
      Region^.SecondaryRegionCount + GFX.MaxInt32(Abs(StartX - EndX), Abs(StartY - EndY)) + 1;
  for TileX := SmallInt(GFX.MinInt32(GFX.MaxInt32(0, GFX.MinInt32(StartX, EndX) - 5 + 1 - 4), MAP.LastMapTileIndex)) to
    SmallInt(GFX.MaxInt32(GFX.MinInt32(MAP.LastMapTileIndex, GFX.MaxInt32(StartX, EndX) + 5 - 1), 0)) do
    for TileY :=
      SmallInt(GFX.MinInt32(GFX.MaxInt32(0, GFX.MinInt32(StartY, EndY) - 5 + 1 - 4), MAP.LastMapTileIndex)) to
      SmallInt(GFX.MaxInt32(GFX.MinInt32(MAP.LastMapTileIndex, GFX.MaxInt32(StartY, EndY) + 5 - 1), 0)) do
      if (MAP.StructureTileKindMap^[TileX, TileY] < GFX.BuildingKindCount) and
        (MAP.TileVisualVariantMap^[TileX, TileY] = 0) then
        SetClassifiedNodeDistanceLookupAtPoint(TileY, TileX,
          MAP.EconomyModelState.RoadConnectionConversions[SmallInt
            (GFX.FindEligibleRegionTileDistance(TileX, TileY,
              MAP.TileRenderDefinitionsPtr^[MAP.StructureTileKindMap^[TileX, TileY]].Width + TileX - 1,
              MAP.TileRenderDefinitionsPtr^[MAP.StructureTileKindMap^[TileX, TileY]].Height +
                TileY - 1))]);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00102396 }
{ ADDRESS: ERWEITERT 0x00102396 }
{ ADDRESS: MAIN 0x000f2396 }
function TryPlaceConstructionLine(StartY, StartX, EndY, EndX: SmallInt; var LastPoint: TConstructionPoint;
  Actor: Byte): Boolean;
var
  LastX, LastY: Byte;
  Cost, NewlyOwnedTileCount: LongInt;
{$IFDEF WIN32}
  PackedStart, PackedEnd: LongInt;
{$ELSE}
  { The Win16 stack packs each X and Y pair. }
  PackedStart: LongInt absolute StartX;
  PackedEnd: LongInt absolute EndX;
{$ENDIF}
begin
  TryPlaceConstructionLine := False;
{$IFDEF WIN32}
  PackedStart := GFX.PackTile(StartX, StartY);
  PackedEnd := GFX.PackTile(EndX, EndY);
{$ENDIF}
  if GFX.IsValidPackedMapPoint(PackedStart) and GFX.IsValidPackedMapPoint(PackedEnd) then
  begin
    if (Actor = ActiveCompany) and
      (MAP.ConstructionCosts.LinePlacementPerTile * GFX.MaxInt32(GFX.MaxInt32(StartY, EndY) - GFX.MinInt32(StartY,
        EndY) + 1,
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
      UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewRouteArea(StartX, StartY, LastX, LastY);
      DARSTELL.RedrawMapBetweenPoints(SmallInt(GFX.MinInt32(StartX, LastX) - 1), SmallInt(GFX.MinInt32(StartY,
        LastY) - 1),
        SmallInt(GFX.MaxInt32(StartX, LastX) + 1), SmallInt(GFX.MaxInt32(StartY, LastY) + 1));
      Cost := MAP.ConstructionCosts.LinePlacementPerTile * NewlyOwnedTileCount;
      AdjustActorBalance(-Cost, Actor);
      if Actor = ActiveCompany then
      begin
        FinanceMenuForm.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost);
        FinanceMenuForm.RefreshFinanceTotalsIfVisible;
        ANIM.SpawnFloatingValueIndicator(PackedEnd, Cost);
      end;
    end
    else if Actor = ActiveCompany then
      if (MAP.StructureTileKindMap^[StartX, StartY] <> MAP.EmptyStructureTileKind) and
        (MAP.StructureTileKindMap^[StartX, StartY] <> MAP.RiverBridgeTileKind) and
        (MAP.StructureTileKindMap^[StartX, StartY] <> MAP.BridgeSpanTileKind) then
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
{ ADDRESS: ENGLISH 0x0010267e }
{ ADDRESS: ERWEITERT 0x0010267e }
{ ADDRESS: MAIN 0x000f267e }
procedure ClearStoredNodeTouristTiles(TargetY, TargetX: Word);
var
  Current: SCHLUSS.PLodgingNode;
  TileIndex: Byte;
begin
  case MAP.BuildingAttributesPtr^[MAP.StructureTileKindMap^[TargetX, TargetY]].ClassID of
    0, 1:
      begin
        Current := MAP.LodgingHeadOffset;
        while Current <> nil do
          with Current^ do
            if (UnsignedX = TargetX) and (UnsignedY = TargetY) then
            begin
              for TileIndex := 1 to TileCount do
                DATEN.ClearTouristTileAtPosition(TilePositions[TileIndex]);
              Current := nil;
            end
            else
              Current := Current^.Next;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x0010273a }
{ ADDRESS: ERWEITERT 0x0010273a }
{ ADDRESS: MAIN 0x000f273a }
procedure RemoveLinkedActorsForSelectedKinds(TileY, TileX: Word);
begin
  case MAP.StructureTileKindMap^[TileX, TileY] of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    26, MAP.BicycleRentalTileKind, 27, MAP.SurfRentalTileKind: ANIM.RemoveOriginLinkedActors(TileY, TileX);
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0010280b }
{ ADDRESS: ERWEITERT 0x0010280b }
{ ADDRESS: MAIN 0x000f280b }
procedure DemolishTileOrBuilding(PackedPoint: Pointer; Actor: Byte);
type
  TPoint = TConstructionPoint;
var
  Kind, TileX, TileY: Byte;
  Cost: LongInt;
  Origin: TPoint;
  ScanY, ScanX: SmallInt;
  FirstPoint: TPoint;
  Node: SCHLUSS.PPlacementNode;
  BridgeDemolitionCost: LongInt;
{$IFNDEF WIN32}
  ScanPoint: TPoint absolute ScanX;
{$ENDIF}

{$F-}
  { ADDRESS: ENGLISH 0x0010276f }
  { ADDRESS: ERWEITERT 0x0010276f }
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
    Kind := MAP.StructureTileKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y];
    if not (Kind in DATEN.TerrainDisplayStructureKinds) then
    begin
      if (Actor <> 0) and (MAP.TileOwnerIdMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] <> Actor) then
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
          Cost := MAP.BuildingPricesPtr^[Kind].BasePrice div 20;
          if (GetActorBalance(Actor) < Cost) and (Actor = ActiveCompany) then
            GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford)
          else
          begin
            AdjustActorBalance(-Cost, Actor);
            if Actor = ActiveCompany then
            begin
              FinanceMenuForm.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost);
              FinanceMenuForm.RefreshFinanceTotalsIfVisible;
            end;
            GFX.NormalizeMapPoint(LongInt(PackedPoint), GFX.PMapPoint(@Origin)^);
            if Actor = ActiveCompany then ANIM.SpawnFloatingValueIndicator(LongInt(Origin), Cost);
            ClearStoredNodeTouristTiles(Origin.Y, Origin.X);
            RemoveLinkedActorsForSelectedKinds(Origin.Y, Origin.X);
            ANIM.ClearTileActorsAndSpawnDemolition(Origin.Y, Origin.X);
            RemoveTileRegionContributions(Byte(Origin.X), Byte(Origin.Y), Kind);
            for TileX := Byte(Origin.X) to Byte(MAP.TileRenderDefinitionsPtr^[Kind].Width + Origin.X - 1) do
              for TileY := Byte(Origin.Y) to Byte(MAP.TileRenderDefinitionsPtr^[Kind].Height + Origin.Y - 1) do
              begin
                MAP.StructureTileKindMap^[TileX, TileY] := MAP.EmptyStructureTileKind;
                MAP.TileVisualVariantMap^[TileX, TileY] := 0;
                MAP.RefreshTerrainTile(TileX, TileY);
                MAP.TileOwnerIdMap^[TileX, TileY] := 0;
                MAP.TileRatingMap^[TileX, TileY] := 0;
              end;
            DARSTELL.RedrawMapRect(Origin.X, Origin.Y, MAP.TileRenderDefinitionsPtr^[Kind].Width,
              MAP.TileRenderDefinitionsPtr^[Kind].Height);
            UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewPlacementArea(Origin.X, Origin.Y,
              MAP.TileRenderDefinitionsPtr^[Kind].Width + Origin.X - 1, MAP.TileRenderDefinitionsPtr^[Kind].Height +
                Origin.Y - 1);
            ANIM.ClearToolPreviewActorSlots(Origin.Y, Origin.X);
          end;
        end;
      end
      else
      begin
        Node := FindPlacementContainingPoint(TPoint(PackedPoint).Y, TPoint(PackedPoint).X);
        with Node^ do
        begin
          for ScanX := CellX to MAP.TileRenderDefinitionsPtr^[Kind].Width + CellX - 1 do
            for ScanY := CellY to MAP.TileRenderDefinitionsPtr^[Kind].Height + CellY - 1 do
            begin
              ANIM.ClearTileActorsAndSpawnDemolition(ScanY, ScanX);
              MAP.StructureTileKindMap^[ScanX, ScanY] := MAP.EmptyStructureTileKind;
              MAP.TileVisualVariantMap^[ScanX, ScanY] := 0;
              MAP.RefreshTerrainTile(Byte(ScanX), Byte(ScanY));
              MAP.TileOwnerIdMap^[ScanX, ScanY] := 0;
              MAP.TileRatingMap^[ScanX, ScanY] := 0;
              ANIM.ClearToolPreviewActorSlots(ScanY, ScanX);
            end;
          Cost := (-MAP.BuildingPricesPtr^[Kind].BasePrice * LongInt(SignedTicksRemaining)) div
            LongInt(MAP.BuildingAttributesPtr^[Kind].InitialCountdown);
          AdjustActorBalance(-Cost, Actor);
          if Actor = ActiveCompany then
          begin
            FinanceMenuForm.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost);
            FinanceMenuForm.RefreshFinanceTotalsIfVisible;
            ANIM.SpawnFloatingValueIndicator(PackedPosition, Cost);
          end;
          DARSTELL.RedrawMapBetweenPoints(CellX, CellY,
            MAP.TileRenderDefinitionsPtr^[Kind].Width + CellX - 1,
            MAP.TileRenderDefinitionsPtr^[Kind].Height + CellY - 1);
          UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewPlacementArea(CellX, CellY,
            MAP.TileRenderDefinitionsPtr^[Kind].Width + CellX - 1,
              MAP.TileRenderDefinitionsPtr^[Kind].Height + CellY - 1);
        end;
        SCHLUSS.RemovePlacementNode(Node);
      end;
    end
    else if (MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] >= MAP.FirstRoadTerrainKind) and
      (MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] <= MAP.LastRiverBridgeTerrainKind) then
    begin
      if (Actor <> 0) and (MAP.TileOwnerIdMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] <> Actor) then
      begin
        if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusNotYourProperty);
      end
      else if (GetActorBalance(Actor) < MAP.ConstructionCosts.DemolitionPerTile) and (Actor = ActiveCompany) then
        GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford)
      else
      begin
        AdjustActorBalance(-MAP.ConstructionCosts.DemolitionPerTile, Actor);
        ANIM.ClearTileActorsAndSpawnDemolition(TPoint(PackedPoint).Y, TPoint(PackedPoint).X);
        if Actor = ActiveCompany then
        begin
          FinanceMenuForm.AddFinanceAccountValue(FinanceAccountPeriodLast,
            -MAP.ConstructionCosts.DemolitionPerTile);
          FinanceMenuForm.RefreshFinanceTotalsIfVisible;
          ANIM.SpawnFloatingValueIndicator(LongInt(PackedPoint), MAP.ConstructionCosts.DemolitionPerTile);
        end;
        MAP.TileOwnerIdMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] := 0;
        if (MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X,
          TPoint(PackedPoint).Y] >= MAP.FirstRiverBridgeTerrainKind) and
          (MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] <= MAP.LastRiverBridgeTerrainKind) then
        begin
          MAP.StructureTileKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] := MAP.EmptyStructureTileKind;
          case MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X,
            TPoint(PackedPoint).Y] - MAP.FirstRiverBridgeTerrainKind of
            0: MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] :=
              MAP.FirstBridgeableRiverTerrainKind;
            1: MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] :=
              MAP.FirstBridgeableRiverTerrainKind + 2;
            2: MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] :=
              MAP.FirstBridgeableRiverTerrainKind + 1;
            3: MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] :=
              MAP.LastBridgeableRiverTerrainKind;
          end;
        end
        else
          MAP.RefreshTerrainTile(Byte(TPoint(PackedPoint).X), Byte(TPoint(PackedPoint).Y));
        UBERMENU.RefreshAdjacentConstructionTiles(TPoint(PackedPoint).X, TPoint(PackedPoint).Y);
        DARSTELL.RedrawMapBetweenPoints(TPoint(PackedPoint).X - 1, TPoint(PackedPoint).Y - 1, TPoint(PackedPoint).X + 1,
          TPoint(PackedPoint).Y + 1);
        UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewRemovalArea(
          TPoint(PackedPoint).X - 1, TPoint(PackedPoint).Y - 1, TPoint(PackedPoint).X + 1, TPoint(PackedPoint).Y + 1);
        ANIM.ClearToolPreviewActorSlots(TPoint(PackedPoint).Y, TPoint(PackedPoint).X);
      end;
    end
    else if (MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X,
      TPoint(PackedPoint).Y] >= MAP.FirstBridgeSpanTerrainKind) and
      (MAP.TerrainBaseKindMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] <= MAP.LastBridgeSpanTerrainKind) then
    begin
      if (Actor <> 0) and (MAP.TileOwnerIdMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] <> Actor) then
      begin
        if Actor = ActiveCompany then GFX.ShowStatusMessage(MAP.StatusNotYourProperty);
      end
      else
      begin
        { kept: BridgeDemolitionCost sums DemolitionPerTile for every bridge tile but is never charged. }
        BridgeDemolitionCost := 0;
{$IFDEF WIN32}
        ScanX := TPoint(PackedPoint).X;
        ScanY := TPoint(PackedPoint).Y;
{$ELSE}
        ScanPoint := TPoint(PackedPoint);
{$ENDIF}
        FirstPoint := TPoint(PackedPoint);
        case MAP.TileVisualVariantMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] of
          2, 4:
            begin
              Dec(ScanX);
              while (MAP.TerrainBaseKindMap^[ScanX, ScanY] >= MAP.FirstBridgeSpanTerrainKind) and
                (MAP.TerrainBaseKindMap^[ScanX, ScanY] <= MAP.LastBridgeSpanTerrainKind) do
              begin
                ClearDemolitionSegmentTile(ScanY, ScanX);
{$IFDEF WIN32}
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
{$IFDEF WIN32}
                FirstPoint.X := ScanX;
                FirstPoint.Y := ScanY;
{$ELSE}
                FirstPoint := ScanPoint;
{$ENDIF}
                Inc(ScanY);
              end;
            end;
        end;
{$IFDEF WIN32}
        ScanX := TPoint(PackedPoint).X;
        ScanY := TPoint(PackedPoint).Y;
{$ELSE}
        ScanPoint := TPoint(PackedPoint);
{$ENDIF}
        case MAP.TileVisualVariantMap^[TPoint(PackedPoint).X, TPoint(PackedPoint).Y] of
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
        ClearDemolitionSegmentTile(TPoint(PackedPoint).Y, TPoint(PackedPoint).X);
        UBERMENU.RefreshAdjacentConstructionTiles(FirstPoint.X, FirstPoint.Y);
        UBERMENU.RefreshAdjacentConstructionTiles(ScanX, ScanY);
        DARSTELL.RedrawMapBetweenPoints(SmallInt(GFX.MinInt32(FirstPoint.X, ScanX) - 1),
          SmallInt(GFX.MinInt32(FirstPoint.Y, ScanY) - 1),
          SmallInt(GFX.MaxInt32(FirstPoint.X, ScanX) + 1), SmallInt(GFX.MaxInt32(FirstPoint.Y, ScanY) + 1));
        UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewRemovalArea(
          SmallInt(GFX.MinInt32(FirstPoint.X, ScanX) - 1), SmallInt(GFX.MinInt32(FirstPoint.Y, ScanY) - 1),
          SmallInt(GFX.MaxInt32(FirstPoint.X, ScanX) + 1), SmallInt(GFX.MaxInt32(FirstPoint.Y, ScanY) + 1));
      end;
    end
    else if Actor = ActiveCompany then
      GFX.ShowStatusMessage(MAP.StatusNotPossible);
  end;
end;

{ ADDRESS: ENGLISH 0x00103271 }
{ ADDRESS: ERWEITERT 0x00103271 }
{ ADDRESS: MAIN 0x000f3271 }
procedure InitializeFinanceAndRegionState;
var
  ActorIndex: Word;
begin
  for ActorIndex := 2 to 8 do
  begin
    MAP.ActorLedgerAndWave.Balances[ActorIndex] := MAP.FinanceTerms.InitialFunds;
    SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, Byte(ActorIndex));
  end;
  case DATEN.EconomyDifficulty of
    DATEN.EconomyDifficultyEasy:
      begin
        MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit * 2;
        MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
        DATEN.GameFeatureFlags.Disasters := 0;
        DATEN.PlayerRatingPenaltyFlag := 1;
      end;
    DATEN.EconomyDifficultyNormal:
      begin
        { The self-assignment is kept: dropping it changes the generated code. }
        MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit;
        MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
        DATEN.GameFeatureFlags.Disasters := 1;
        DATEN.PlayerRatingPenaltyFlag := 0;
      end;
    DATEN.EconomyDifficultyHard:
      begin
        MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit div 2;
        MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
        DATEN.GameFeatureFlags.Disasters := 1;
        DATEN.PlayerRatingPenaltyFlag := 0;
      end;
  end;
  MAP.ActorLedgerAndWave.Balances[1] := MAP.FinanceTerms.InitialFunds;
  SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, 1);
{$IFDEF PLUS}
  if IsHumanCompany(2) then
  begin
    MAP.ActorLedgerAndWave.Balances[2] := MAP.ActorLedgerAndWave.Balances[1];
    SetActorLoanBalance(MAP.ActorLedgerAndWave.LoanBalances[1], 2);
  end;
{$ENDIF}
  for ActorIndex := 1 to 8 do
  begin
    SetActorGuestCount(0, Byte(ActorIndex));
    MAP.ActorLoanRequestFlags[ActorIndex] := 0;
  end;
  RandomizeSineWaveDivisors;
  SCHLUSS.ResetPlacementList;
  SCHLUSS.ResetLodgingList;
  SCHLUSS.ResetFacilityList;
  SCHLUSS.InitializeRegionList;
  AllocateGlobalStatisticsState;
  AllocateActorStatusTable;
end;

{ ADDRESS: ENGLISH 0x001033c6 }
{ ADDRESS: ERWEITERT 0x001033c6 }
{ ADDRESS: MAIN 0x000f33c6 }
procedure ReleaseRegionAndActorState;
begin
  FreeActorStatusTable;
  FreeGlobalStatisticsState;
  FreeRegionList;
  FreePlacementList;
  FreeLodgingList;
  FreeFacilityList;
end;

{ ADDRESS: ENGLISH 0x001033e5 }
{ ADDRESS: ERWEITERT 0x001033e5 }
{ ADDRESS: MAIN 0x000f33e5 }
procedure WriteFinanceAndStatisticsState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.GlobalStatisticsPtr^, SizeOf(DATEN.TGlobalStatistics));
  BlockWrite(StateFile, MAP.ActorStatusPtr^, SizeOf(MAP.TActorStatusTable));
  BlockWrite(StateFile, MAP.ActorLoanRequestFlags, SizeOf(MAP.ActorLoanRequestFlags));
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.Balances, SizeOf(MAP.ActorLedgerAndWave.Balances));
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.LoanBalances, SizeOf(MAP.ActorLedgerAndWave.LoanBalances));
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.LoanCharges, SizeOf(MAP.ActorLedgerAndWave.LoanCharges));
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.GuestCounts, SizeOf(MAP.ActorLedgerAndWave.GuestCounts));
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.PrimaryWaveDivisor, SizeOf(MAP.ActorLedgerAndWave.PrimaryWaveDivisor));
  BlockWrite(StateFile, MAP.ActorLedgerAndWave.SecondaryWaveDivisor,
    SizeOf(MAP.ActorLedgerAndWave.SecondaryWaveDivisor));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x001034ad }
{ ADDRESS: ERWEITERT 0x001034ad }
{ ADDRESS: MAIN 0x000f34ad }
procedure ReadFinanceAndStatisticsState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.GlobalStatisticsPtr^, SizeOf(DATEN.TGlobalStatistics));
  BlockRead(StateFile, MAP.ActorStatusPtr^, SizeOf(MAP.TActorStatusTable));
  BlockRead(StateFile, MAP.ActorLoanRequestFlags, SizeOf(MAP.ActorLoanRequestFlags));
  BlockRead(StateFile, MAP.ActorLedgerAndWave.Balances, SizeOf(MAP.ActorLedgerAndWave.Balances));
  BlockRead(StateFile, MAP.ActorLedgerAndWave.LoanBalances, SizeOf(MAP.ActorLedgerAndWave.LoanBalances));
  BlockRead(StateFile, MAP.ActorLedgerAndWave.LoanCharges, SizeOf(MAP.ActorLedgerAndWave.LoanCharges));
  BlockRead(StateFile, MAP.ActorLedgerAndWave.GuestCounts, SizeOf(MAP.ActorLedgerAndWave.GuestCounts));
  BlockRead(StateFile, MAP.ActorLedgerAndWave.PrimaryWaveDivisor, SizeOf(MAP.ActorLedgerAndWave.PrimaryWaveDivisor));
  BlockRead(StateFile, MAP.ActorLedgerAndWave.SecondaryWaveDivisor,
    SizeOf(MAP.ActorLedgerAndWave.SecondaryWaveDivisor));
  {$I+}
end;
end.
