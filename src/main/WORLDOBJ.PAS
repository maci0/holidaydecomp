unit WORLDOBJ;
{ Pascal reconstruction of German code segment 15 (13684 bytes).
  Role: world-object placement, actor balances and region membership.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses Classes;

type
  TConstructionPoint = packed record X,Y:SmallInt;end;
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
procedure UpdateCellRegionMembership(R,C:Byte);
procedure RemoveCellFromRegion(Y, X: Byte);
function FindClassifiedNodeAtPoint(YCoord, XCoord: SmallInt): Pointer;
procedure QueryClassifiedNodeValues(X,Y:SmallInt;var Kind:Byte;var Total,Value:LongInt;var
  Count:SmallInt;var State,Extra:Byte);
function FindPlacementContainingPoint(YCoord, XCoord: SmallInt): Pointer;
procedure PlaceConstruction(Position: LongInt; Kind, Actor, CategoryIndex: Byte; Amount: LongInt);
procedure CompleteTimedPlacement(P: Pointer);
function TryPlaceConstructionLine(C1,R1,C2,R2:SmallInt;var Point:TConstructionPoint;Actor:Byte):Boolean;
procedure DemolishTileOrBuilding(PackedPoint:Pointer;Actor:Byte);
procedure InitializeFinanceAndRegionState;
procedure ReleaseRegionAndActorState;
procedure WriteFinanceAndStatisticsState(P: Pointer);
procedure ReadFinanceAndStatisticsState(P: Pointer);


implementation

{$IFDEF ENGLISH}
uses SESSION, DATEN, BAUMENU, GFX, DARSTELL, SCHLUSS, GELDMENU, UBERMENU, ANIM, EREIGN, SOUND, MAP,
  UEMAP2, UIBASE;
{$ELSE}
uses DATEN, BAUMENU, GFX, DARSTELL, SCHLUSS, GELDMENU, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2,
  UIBASE;
{$ENDIF}

{ ADDRESS: MAIN 0x000f0002 }
procedure TriggerPhaseScheduledNodeEvents;
type
 PClassZeroEventNodeView=^TClassZeroEventNodeView;
 TClassZeroEventNodeView=packed record
  Kind:Byte;Flags:array[0..1]of Byte;
  case Byte of
   0:(X,Y:SmallInt;UnreadByteBeforeLink:Byte;Next:PClassZeroEventNodeView;
      Gap:array[0..3]of Byte;Count:SmallInt;Rest:array[0..25]of Byte);
   1:(XY:LongInt);
 end;
 PSecondListEventNodeView=^TSecondListEventNodeView;
 TSecondListEventNodeView=packed record
  Kind:Byte;Flags:array[0..1]of Byte;
  case Byte of
   0:(X,Y:SmallInt;UnreadByteBeforeLink:Byte;Next:PSecondListEventNodeView;
      Gap:array[0..8]of Byte;SpawnThreshold:Byte;Rest:array[0..4]of Byte);
   1:(XY:LongInt);
 end;
 TShape=packed record Opaque:array[0..5]of Byte;Capacity:SmallInt;Rest:array[0..11]of Byte;end;
 TShapes=array[0..0]of TShape;PShapes=^TShapes;
const
  SpawnPhaseCount = 30;
  ChancePercentRange = 100;
var
  ClassZeroNodeHead: PClassZeroEventNodeView absolute MAP.FirstRegionChildHeadOffset;
  SecondEventNodeHead: PSecondListEventNodeView absolute MAP.SecondRegionChildHeadOffset;
 First:PClassZeroEventNodeView;Second:PSecondListEventNodeView;
begin
 First:=ClassZeroNodeHead;
 while First<>nil do
 begin
  with First^ do
   if LongInt(FramePhase)=(LongInt(X)+LongInt(Y)) mod SpawnPhaseCount then
    if Random(ChancePercentRange)<(LongInt(Count)*ChancePercentRange) div
    LongInt(PShapes(MAP.BuildingAttributesPtr)^[Kind].Capacity) then
     EREIGN.SpawnActorsForTileKind(XY);
  First:=First^.Next;
 end;
 Second:=SecondEventNodeHead;
 while Second<>nil do
 begin
  with Second^ do
   if LongInt(FramePhase)=(LongInt(X)*LongInt(Y)) mod SpawnPhaseCount then
    if SpawnThreshold>Random(ChancePercentRange) then EREIGN.SpawnActorsForTileKind(XY);
  Second:=Second^.Next;
 end;
end;

{ ADDRESS: MAIN 0x000f014c }
function GetActorClassZeroCount(Actor: Byte): LongInt;
type
  TActorClassZeroCountView = packed record
    Opaque: array[0..91] of Byte;
    Counts: array[0..8] of LongInt;
  end;
var
  ClassZeroCounts: TActorClassZeroCountView absolute MAP.ActorLedgerAndWaveStorage;
begin
  GetActorClassZeroCount := ClassZeroCounts.Counts[Actor];
end;

{ ADDRESS: MAIN 0x000f0172 }
procedure SetActorClassZeroCount(Count: LongInt; Actor: Byte);
type
  TActorClassZeroCountView = packed record
    Opaque: array[0..91] of Byte;
    Counts: array[0..8] of LongInt;
  end;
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

{ ADDRESS: MAIN 0x000f01e7 }
procedure AdjustActorBalance;
type
 PString = ^string;
 TBalances = array[1..8] of LongInt;
 TCurrencyView = packed record
  Opaque: array[0..3] of Byte;
  Text: PString;
 end;
const MaxBalance=MaxLongInt;MinBalance=-2147483647-1;
var
 Balance: TBalances absolute MAP.ActorLedgerAndWaveStorage;
 Currency: TCurrencyView absolute MAP.SharedTextPointerStorage;
begin
 if (DATEN.EndingFinanceColorState[0]=0) and (Actor>=1) and (
    Actor<=DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
 begin
  if (Amount>0) and (Balance[Actor]>0) then
  begin
   if MaxBalance-Balance[Actor]-Amount<0 then Balance[Actor]:=MaxBalance
   else Balance[Actor]:=Balance[Actor]+Amount;
  end
  else if (Amount<0) and (Balance[Actor]<0) then
  begin
   if MinBalance-Balance[Actor]-Amount>0 then Balance[Actor]:=MinBalance
   else Balance[Actor]:=Balance[Actor]+Amount;
  end
  else Balance[Actor]:=Balance[Actor]+Amount;
  if Actor=1 then
  begin
   GFX.DrawSignedInfoText(GFX.FormatScaledInteger(Balance[1])+' '+Currency.Text^);
  end;
  if (Actor>1) and (Amount<0) then
   case DATEN.EconomyDifficulty of
    1:Balance[Actor]:=Balance[Actor]-Amount div 6;
    2:Balance[Actor]:=Balance[Actor]-Amount div 3;
   end;
 end;
end;

{ ADDRESS: MAIN 0x000f0466 }
procedure SetActorLoanBalance(Amount: LongInt; Actor: Byte);
type
  TActorLoanBalanceView = packed record
    Opaque: array[0..27] of Byte;
    Balances: array[0..8] of LongInt;
  end;
  TActorLoanChargeView = packed record
    Opaque: array[0..59] of Byte;
    Charges: array[0..8] of LongInt;
  end;
  TLoanChargeParametersView = packed record
    Opaque: array[0..15] of Byte;
    LoanChargeFactor: LongInt;
  end;
var
  Loans: TActorLoanBalanceView absolute MAP.ActorLedgerAndWaveStorage;
  LoanCharges: TActorLoanChargeView absolute MAP.ActorLedgerAndWaveStorage;
  LoanParameters: TLoanChargeParametersView absolute MAP.FinanceParametersStorage;
begin
  Loans.Balances[Actor] := Amount;
  LoanCharges.Charges[Actor] := ((Loans.Balances[Actor] div 24) * LoanParameters.LoanChargeFactor) div 50;
end;

{$F-}
{ ADDRESS: MAIN 0x000f04ce }
procedure AdjustActorLoanBalance(Amount: LongInt; Actor: Byte);
type
  TActorLoanBalanceView = packed record
    Opaque: array[0..27] of Byte;
    Balances: array[0..8] of LongInt;
  end;
  TActorLoanChargeView = packed record
    Opaque: array[0..59] of Byte;
    Charges: array[0..8] of LongInt;
  end;
  TLoanChargeParametersView = packed record
    Opaque: array[0..15] of Byte;
    LoanChargeFactor: LongInt;
  end;
var
  Loans: TActorLoanBalanceView absolute MAP.ActorLedgerAndWaveStorage;
  LoanCharges: TActorLoanChargeView absolute MAP.ActorLedgerAndWaveStorage;
  LoanParameters: TLoanChargeParametersView absolute MAP.FinanceParametersStorage;
begin
  Loans.Balances[Actor] := Loans.Balances[Actor] + Amount;
  if Loans.Balances[Actor] < 0 then
    Loans.Balances[Actor] := 0;
  LoanCharges.Charges[Actor] := ((Loans.Balances[Actor] div 24) * LoanParameters.LoanChargeFactor) div 50;
end;
{$F+}

{ ADDRESS: MAIN 0x000f057a }
function GetActorLoanBalance(Actor: Byte): LongInt;
type
  TActorLoanBalanceView = packed record
    Opaque: array[0..27] of Byte;
    Balances: array[0..8] of LongInt;
  end;
var
  Loans: TActorLoanBalanceView absolute MAP.ActorLedgerAndWaveStorage;
begin
  GetActorLoanBalance := Loans.Balances[Actor];
end;

{ ADDRESS: MAIN 0x000f05a0 }
function GetActorLoanInterestCharge(Actor: Byte): LongInt;
type
  TActorLoanChargeView = packed record
    Opaque: array[0..59] of Byte;
    Charges: array[0..8] of LongInt;
  end;
var
  LoanCharges: TActorLoanChargeView absolute MAP.ActorLedgerAndWaveStorage;
begin
  GetActorLoanInterestCharge := LoanCharges.Charges[Actor];
end;

{ ADDRESS: MAIN 0x000f05c6 }
procedure TryTakeActorLoan(Amount: LongInt; Actor: Byte);
type
  TLoanLimitView = packed record
    Opaque: array[0..11] of Byte;
    LoanLimit: LongInt;
  end;
var
  LoanParameters: TLoanLimitView absolute MAP.FinanceParametersStorage;
  LoanRequestFlags: array[1..8] of Byte absolute MAP.ActorLoanRequestFlags;
begin
  if LoanParameters.LoanLimit - Amount >= GetActorLoanBalance(Actor) then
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
type
  TSineDivisorView = packed record
    Opaque: array[0..127] of Byte;
    PrimaryDivisor: Integer;
    SecondaryDivisor: Integer;
  end;
var
  WaveDivisors: TSineDivisorView absolute MAP.ActorLedgerAndWaveStorage;
  PrimaryDivisor, SecondaryDivisor, InputValue: Real;
  RoundedWaveValue: LongInt;
begin
  InputValue := WaveInput;
  PrimaryDivisor := WaveDivisors.PrimaryDivisor;
  SecondaryDivisor := WaveDivisors.SecondaryDivisor;
  RoundedWaveValue := Round(Sin(InputValue / PrimaryDivisor) * 90 + 127 + Sin(InputValue / SecondaryDivisor) * 37);
  ComputeCompositeSineWave := RoundedWaveValue;
end;

{$F-}
{ ADDRESS: MAIN 0x000f075f }
procedure RandomizeSineWaveDivisors;
type
  TSineDivisorView = packed record
    Opaque: array[0..127] of Byte;
    PrimaryDivisor: Integer;
    SecondaryDivisor: Integer;
  end;
var
  WaveDivisors: TSineDivisorView absolute MAP.ActorLedgerAndWaveStorage;
begin
  WaveDivisors.PrimaryDivisor := Random(2000) + 2000;
  WaveDivisors.SecondaryDivisor := Random(200) + 300;
end;
{$F+}

{ ADDRESS: MAIN 0x000f0780 }
procedure TransformStatisticsVector;
type
  TStatisticsMatrix = array[0..9, 0..9] of SmallInt;
  PStatisticsMatrix = ^TStatisticsMatrix;
  TStatisticsVector = packed record
    Total: LongInt;
    Values: array[0..9] of LongInt;
  end;
  PStatisticsVector = ^TStatisticsVector;
  TStatisticsTransformView = packed record
    Opaque: array[0..7] of Byte;
    Divisor: LongInt;
    Matrix: PStatisticsMatrix;
  end;
var
  Transform: TStatisticsTransformView absolute MAP.EconomyModelStorage;
  TransformedVector:TStatisticsVector;OutputIndex,InputIndex:Word;RemainderCarry,Product:LongInt;
begin
 RemainderCarry:=0;
 TransformedVector.Total:=0;
 for OutputIndex:=0 to 9 do
 begin
  TransformedVector.Values[OutputIndex]:=0;
  for InputIndex:=0 to 9 do
  begin
   Product:=PStatisticsVector(Vector)^.Values[InputIndex]*LongInt(Transform.Matrix^[OutputIndex,InputIndex]);
   TransformedVector.Values[OutputIndex]:=TransformedVector.Values[OutputIndex]+Product div Transform.Divisor;
   RemainderCarry:=RemainderCarry+Product mod Transform.Divisor;
   if RemainderCarry>=Transform.Divisor then
   begin
    Inc(TransformedVector.Values[OutputIndex]);
    RemainderCarry:=RemainderCarry-Transform.Divisor;
   end;
  end;
  TransformedVector.Total:=TransformedVector.Total+TransformedVector.Values[OutputIndex];
 end;
 PStatisticsVector(Vector)^:=TransformedVector;
end;

{$F-}
{ ADDRESS: MAIN 0x000f08b2 }
procedure AllocateGlobalStatisticsState;
type
  PGlobalStatisticsView = ^TGlobalStatisticsView;
  TGlobalStatisticsView = packed record
    ClassNineOrTenRegionCount: Word;
    First, Second: array[0..203] of Byte;
    WaveValue: Byte;
  end;
  TGlobalStatisticsSlot = packed record
    Opaque: Word;
    State: PGlobalStatisticsView;
  end;
var
  GlobalStatisticsSlot: TGlobalStatisticsSlot absolute MAP.GlobalStatisticsSlotStorage;
  I: Word;
begin
  GetMem(GlobalStatisticsSlot.State, SizeOf(TGlobalStatisticsView));
  with GlobalStatisticsSlot.State^ do
  begin
    DATEN.ClearRegionStatistics(DATEN.PRegionStatistics(@First));
    DATEN.ClearRegionStatistics(DATEN.PRegionStatistics(@Second));
    ClassNineOrTenRegionCount := 0;
    WaveValue := ComputeCompositeSineWave(0);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f0903 }
procedure FreeGlobalStatisticsState;
type
  TGlobalStatisticsView = packed record
    ClassNineOrTenRegionCount: Word;
    First, Second: array[0..203] of Byte;
    WaveValue: Byte;
  end;
  TGlobalStatisticsSlot = packed record
    Opaque: Word;
    Statistics: Pointer;
  end;
var
  GlobalStatisticsSlot: TGlobalStatisticsSlot absolute MAP.GlobalStatisticsSlotStorage;
begin
  FreeMem(GlobalStatisticsSlot.Statistics, SizeOf(TGlobalStatisticsView));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f0918 }
procedure AllocateActorStatusTable;
type
  PActorStatusTableView = ^TActorStatusTableView;
  TActorStatusTableView = packed record
    Kinds: array[1..8] of Byte;
    A: array[1..8] of LongInt;
    B, C, D: array[1..8] of Byte;
    ClassZeroValueTotals, ClassOneOrTwoValueTotals: array[1..8] of LongInt;
    ActorDisabled: array[1..8] of Boolean;
  end;
var
  ActorStatus: PActorStatusTableView absolute MAP.ActorStatusPtr;
  ActorIndex: Integer;
begin
  GetMem(ActorStatus, SizeOf(TActorStatusTableView));
  with ActorStatus^ do
  begin
    for ActorIndex := 1 to 8 do
    begin
      D[ActorIndex] := 50;
      C[ActorIndex] := 50;
      Kinds[ActorIndex] := 7;
      B[ActorIndex] := 50;
      A[ActorIndex] := 50;
      ClassZeroValueTotals[ActorIndex] := 0;
      ClassOneOrTwoValueTotals[ActorIndex] := 0;
      ActorDisabled[ActorIndex] := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] < ActorIndex;
    end;
    Kinds[1] := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f09e1 }
procedure FreeActorStatusTable;
type
  TActorStatusTableView = packed record
    Kinds: array[1..8] of Byte;
    A: array[1..8] of LongInt;
    B, C, D: array[1..8] of Byte;
    ClassZeroValueTotals, ClassOneOrTwoValueTotals: array[1..8] of LongInt;
    ActorDisabled: array[1..8] of Boolean;
  end;
begin
  FreeMem(MAP.ActorStatusPtr, SizeOf(TActorStatusTableView));
end;
{$F+}

{ ADDRESS: MAIN 0x000f09f6 }
procedure UpdateCellRegionMembership(R,C:Byte);
var Up,Right,Left,Down:Byte;Parent:SCHLUSS.PRegionState;ID:Word;
begin
 if R>=1 then Up:=MAP.TerrainHeightMap^[R-1,C] else Up:=0;
 if C>=1 then Left:=MAP.TerrainHeightMap^[R,C-1] else Left:=0;
 if R<=249 then Down:=MAP.TerrainHeightMap^[R+1,C] else Down:=0;
 if C<=249 then Right:=MAP.TerrainHeightMap^[R,C+1] else Right:=0;
 if Up+Right+Down+Left=0 then MAP.TileRegionIdHalfMap^[R div 2,C]:=SCHLUSS.CreateRegion
 else
 begin
  if Up>0 then Up:=Byte(GFX.GetRegionIdAtCell(R-1,C));
  if Right>0 then Right:=Byte(GFX.GetRegionIdAtCell(R,C+1));
  if Left>0 then Left:=Byte(GFX.GetRegionIdAtCell(R,C-1));
  if Down>0 then Down:=Byte(GFX.GetRegionIdAtCell(R+1,C));
  ID:=Word(GFX.MaxInt32(GFX.MaxInt32(GFX.MaxInt32(Up,Down),Right),Left));
  if ((Up=0) or (Up=ID)) and ((Down=0) or (Down=ID)) and
     ((Right=0) or (Right=ID)) and ((Left=0) or (Left=ID)) then
  begin
   Parent:=SCHLUSS.FindRegionById(ID);Inc(Parent^.LandTileCount);MAP.TileRegionIdHalfMap^[R div 2,C]:=ID;
  end
  else
  begin
   MAP.TileRegionIdHalfMap^[R div 2,C]:=SCHLUSS.MergeRegions(Up,Down);
   MAP.TileRegionIdHalfMap^[R div 2,C]:=SCHLUSS.MergeRegions(GFX.GetRegionIdAtCell(R,C),GFX.GetRegionIdAtCell(R,C-1));
   MAP.TileRegionIdHalfMap^[R div 2,C]:=SCHLUSS.MergeRegions(GFX.GetRegionIdAtCell(R,C),GFX.GetRegionIdAtCell(R,C+1));
   Inc(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(R,C))^.LandTileCount);
  end;
 end;
end;

{ ADDRESS: MAIN 0x000f0d00 }
procedure RemoveCellFromRegion;
var Up,Right,Left,Down:Byte;Parent:SCHLUSS.PRegionState;ID:Word;
begin
 if Y>=1 then Up:=MAP.TerrainHeightMap^[Y-1,X] else Up:=0;
 if X>=1 then Left:=MAP.TerrainHeightMap^[Y,X-1] else Left:=0;
 if Y<=249 then Down:=MAP.TerrainHeightMap^[Y+1,X] else Down:=0;
 if X<=249 then Right:=MAP.TerrainHeightMap^[Y,X+1] else Right:=0;
 ID:=GFX.GetRegionIdAtCell(Y,X);
 if ID<>0 then
 begin
  Parent:=SCHLUSS.FindRegionById(ID);
  if (Up+Right+Down+Left=0) and (Parent^.LandTileCount<=1) then
  begin
   SCHLUSS.RemoveRegionAndCompactIds(ID);
   MAP.TileRegionIdHalfMap^[Y div 2,X]:=0;
  end
  else
  begin
   Dec(Parent^.LandTileCount);
   if Integer(Y) mod 2=0 then
   begin
    if (Y<250) and (MAP.TerrainHeightMap^[Y+1,X]=0) then MAP.TileRegionIdHalfMap^[Y div 2,X]:=0;
   end
   else if MAP.TerrainHeightMap^[Y-1,X]=0 then MAP.TileRegionIdHalfMap^[Y div 2,X]:=0;
  end;
 end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f0eda }
procedure AddTileToRegionStatistics(Row, Column, Kind: Byte);
type
 TStatisticsGroupView=packed record Value:LongInt;Entries:array[0..9]of LongInt;end;
 TRegionStatisticsView=packed record Groups:array[-1..2]of TStatisticsGroupView;Details:array[3..9]of LongInt;end;
 TRegionContributionView=packed record
  UnreadRegionId:SmallInt;ClassNineOrTenTileCount:Byte;Opaque:array[0..30]of Byte;
  Stats:TRegionStatisticsView;Others:array[0..611]of Byte;
  LandTileCount,Kind12AndFootprintCount,SecondaryRegionCount:Word;First,Second,Next:Pointer;
 end;
 PRegionContributionView=^TRegionContributionView;
 TGlobalStatisticsView=packed record Count:Word;First,
   Second:TRegionStatisticsView;Value:Byte;end;PGlobalStatisticsView=^TGlobalStatisticsView;
 TTileFootprintContributionView=packed record Count:SmallInt;Pad:array[0..7]of
   Byte;RegionCounterContribution:SmallInt;Rest:array[0..3]of Byte;end;
 TTileFootprintContributionTable=array[0..0]of
   TTileFootprintContributionView;PTileFootprintContributionTable=^TTileFootprintContributionTable;
 TTileStatisticsRuleView=packed record Pad:array[0..5]of
   Byte;StatisticsValue:SmallInt;Pad8:Word;ClassId:SmallInt;Rest:array[0..7]of Byte;end;
 TTileStatisticsRuleTable=array[0..0]of TTileStatisticsRuleView;PTileStatisticsRuleTable=^TTileStatisticsRuleTable;
 TGlobalStatisticsSlot=packed record Opaque:Word;State:PGlobalStatisticsView;end;

var
 GlobalStatisticsSlot:TGlobalStatisticsSlot absolute MAP.GlobalStatisticsSlotStorage;
 Region:PRegionContributionView;Owner:Byte;RegionId:Word;
begin
 Owner:=MAP.TileOwnerIdMap^[Row,Column];
 RegionId:=GFX.GetRegionIdAtCell(Row,Column);
 if RegionId<>0 then
 begin
  Region:=PRegionContributionView(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(Row,Column)));
  case PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassId of
   6:Region^.Kind12AndFootprintCount:=
     Region^.Kind12AndFootprintCount+LongInt(PTileFootprintContributionTable(
       MAP.TileRenderDefinitionsPtr)^[Kind].RegionCounterContribution);
   else Region^.SecondaryRegionCount:=Region^.SecondaryRegionCount+LongInt(PTileFootprintContributionTable(
     MAP.TileRenderDefinitionsPtr)^[Kind].RegionCounterContribution);
  end;
  case DATEN.ClassCategories[PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassId] of
   0:begin
    SCHLUSS.AddFirstRegionChild(Row,Column,Kind);
    with Region^ do Stats.Groups[-1].Value:=Stats.Groups[-1]
      .Value+LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
    with GlobalStatisticsSlot.State^ do First.Groups[-1].Value:=First.Groups[-1]
      .Value+LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
   end;
   1:begin
    SCHLUSS.AddSecondRegionChild(Row,Column,Kind);
    with Region^ do Stats.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Value:=
      Stats.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        .Value+LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
    with GlobalStatisticsSlot.State^ do First.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Value:=
      First.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        .Value+LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
   end;
   2:begin
    SCHLUSS.AddSecondRegionChild(Row,Column,Kind);
    with Region^ do Stats.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]:=
      Stats.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        +LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
    with GlobalStatisticsSlot.State^ do First.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]:=
      First.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        +LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
   end;
  end;
  case PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassId of
   9:begin
    Inc(Region^.ClassNineOrTenTileCount);
    with GlobalStatisticsSlot.State^ do if Region^.ClassNineOrTenTileCount=1 then Inc(Count);
   end;
   10:begin
    Inc(Region^.ClassNineOrTenTileCount);
    with GlobalStatisticsSlot.State^ do if Region^.ClassNineOrTenTileCount=1 then Inc(Count);
   end;
  end;
  GFX.ApplyTileCoarseMapEffect(Row,Column,Kind,0);
 end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f124e }
procedure SubtractTileFromRegionStatistics(Row, Column, Kind: Byte);
type
 TStatisticsGroupView=packed record Value:LongInt;Entries:array[0..9]of LongInt;end;
 TRegionStatisticsView=packed record Groups:array[-1..2]of TStatisticsGroupView;Details:array[3..9]of LongInt;end;
 TRegionContributionView=packed record
  UnreadRegionId:SmallInt;ClassNineOrTenTileCount:Byte;Opaque:array[0..30]of Byte;
  Stats:TRegionStatisticsView;Others:array[0..611]of Byte;
  LandTileCount,Kind12AndFootprintCount,SecondaryRegionCount:Word;First,Second,Next:Pointer;
 end;
 PRegionContributionView=^TRegionContributionView;
 TGlobalStatisticsView=packed record Count:Word;First,
   Second:TRegionStatisticsView;Value:Byte;end;PGlobalStatisticsView=^TGlobalStatisticsView;
 TTileFootprintContributionView=packed record Count:SmallInt;Pad:array[0..7]of
   Byte;RegionCounterContribution:SmallInt;Rest:array[0..3]of Byte;end;
 TTileFootprintContributionTable=array[0..0]of
   TTileFootprintContributionView;PTileFootprintContributionTable=^TTileFootprintContributionTable;
 TTileStatisticsRuleView=packed record Pad:array[0..5]of
   Byte;StatisticsValue:SmallInt;Pad8:Word;ClassId:SmallInt;Rest:array[0..7]of Byte;end;
 TTileStatisticsRuleTable=array[0..0]of TTileStatisticsRuleView;PTileStatisticsRuleTable=^TTileStatisticsRuleTable;
 TGlobalStatisticsSlot=packed record Opaque:Word;State:PGlobalStatisticsView;end;

var
 GlobalStatisticsSlot:TGlobalStatisticsSlot absolute MAP.GlobalStatisticsSlotStorage;
 Region:PRegionContributionView;Owner:Byte;RegionId:Word;
begin
 Owner:=MAP.TileOwnerIdMap^[Row,Column];
 RegionId:=GFX.GetRegionIdAtCell(Row,Column);
 if RegionId<>0 then
 begin
  Region:=PRegionContributionView(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(Row,Column)));
  case PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassId of
   6:Region^.Kind12AndFootprintCount:=
     Region^.Kind12AndFootprintCount-LongInt(PTileFootprintContributionTable(
       MAP.TileRenderDefinitionsPtr)^[Kind].RegionCounterContribution);
   else Region^.SecondaryRegionCount:=Region^.SecondaryRegionCount-LongInt(PTileFootprintContributionTable(
     MAP.TileRenderDefinitionsPtr)^[Kind].RegionCounterContribution);
  end;
  case DATEN.ClassCategories[PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassId] of
   0:begin
    SCHLUSS.RemoveFirstRegionChildAtTile(Row,Column);
    with Region^ do Stats.Groups[-1].Value:=Stats.Groups[-1]
      .Value-LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
    with GlobalStatisticsSlot.State^ do First.Groups[-1].Value:=First.Groups[-1]
      .Value-LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
   end;
   1:begin
    SCHLUSS.RemoveSecondRegionChildAtTile(Row,Column);
    with Region^ do Stats.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Value:=
      Stats.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        .Value-LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
    with GlobalStatisticsSlot.State^ do First.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))].Value:=
      First.Groups[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        .Value-LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
   end;
   2:begin
    SCHLUSS.RemoveSecondRegionChildAtTile(Row,Column);
    with Region^ do Stats.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]:=
      Stats.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        -LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
    with GlobalStatisticsSlot.State^ do First.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]:=
      First.Details[ShortInt(DATEN.GetTileStatisticsCategory(Kind))]
        -LongInt(PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].StatisticsValue);
   end;
  end;
  case PTileStatisticsRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassId of
   9:begin
    Dec(Region^.ClassNineOrTenTileCount);
    with GlobalStatisticsSlot.State^ do if Region^.ClassNineOrTenTileCount=0 then Dec(Count);
   end;
   10:begin
    Dec(Region^.ClassNineOrTenTileCount);
    with GlobalStatisticsSlot.State^ do if Region^.ClassNineOrTenTileCount=0 then Dec(Count);
   end;
  end;
  GFX.ApplyTileCoarseMapEffect(Row,Column,Kind,1);
 end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f15d9 }
procedure RegisterPendingPlacement(TileX, TileY, TileKind: Byte; CategoryIndex: ShortInt);
type
  TPlayer = packed record
    CategoryPlacementTotals: array[0..12] of LongInt;
  end;
  TPlayers = array[2..8] of TPlayer;
  PPlayers = ^TPlayers;
  TStorage = packed record
    Opaque: array[0..27] of Byte;
    Players: PPlayers;
  end;
  TTile = packed record
    Opaque: array[0..5] of Byte;
    Capacity: SmallInt;
    Rest: array[0..11] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
var
  Storage: TStorage absolute MAP.EconomyModelStorage;
  Owner: Byte;
begin
  Owner := MAP.TileOwnerIdMap^[TileX, TileY];
  SCHLUSS.AddPlacementNode(TileX, TileY, TileKind, Byte(CategoryIndex));
  if (Owner >= 2) and (Owner <= DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
    Storage.Players^[Owner].CategoryPlacementTotals[CategoryIndex] :=
      Storage.Players^[Owner].CategoryPlacementTotals[CategoryIndex] +
      PTiles(MAP.BuildingAttributesPtr)^[TileKind].Capacity;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f1684 }
procedure RemoveTileRegionContributions(TileX, TileY, TileKind: Byte);
begin
  SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
end;
{$F+}

{ ADDRESS: MAIN 0x000f169a }
function FindClassifiedNodeAtPoint(YCoord, XCoord: SmallInt): Pointer;
type
  PClassNodeView = ^TClassNodeView;
  TClassNodeView = packed record
    UnreadChildPrefix: Word;
    NodeState: Byte;
    X, Y: Word;
    Kind: Byte;
    Next: PClassNodeView;
  end;
  TKindRuleView = packed record
    Opaque: array[0..9] of Byte;
    ClassID: Word;
    Rest: array[0..7] of Byte;
  end;
  TKindRules = array[0..0] of TKindRuleView;
  PKindRules = ^TKindRules;
var
  ClassZeroHead: PClassNodeView absolute MAP.FirstRegionChildHeadOffset;
  ClassOneOrTwoHead: PClassNodeView absolute MAP.SecondRegionChildHeadOffset;
  Current: PClassNodeView;
  Found: Boolean;
  Point: GFX.TMapPoint;
begin
  { Native leaves the result undefined when no matching class/node is found. }
  Found := False;
  GFX.NormalizeMapPoint(MAP.PLongIntValue(@XCoord)^, Point);
  case DATEN.ClassCategories[PKindRules(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Point.X, Point.Y]].ClassID] of
    0:
      begin
        Current := ClassZeroHead;
        while (Current <> nil) and not Found do
        begin
          if (Current^.X = Point.X) and (Current^.Y = Point.Y) then
          begin
            FindClassifiedNodeAtPoint := Current;
            Found := True;
          end
          else
            Current := Current^.Next;
        end;
      end;
    1, 2:
      begin
        Current := ClassOneOrTwoHead;
        while (Current <> nil) and not Found do
        begin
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
end;

{ ADDRESS: MAIN 0x000f17a0 }
procedure QueryClassifiedNodeValues(X,Y:SmallInt;var Kind:Byte;var Total,Value:LongInt;
 var Count:SmallInt;var State,Extra:Byte);
type
 PFirstRegionChildView=^TFirstRegionChildView;PSecondRegionChildView=^TSecondRegionChildView;
 TFirstRegionChildView=packed record UnreadChildPrefix:Word;
 NodeState:Byte;
 X,Y:Word;
 Kind:Byte;
 Next:PFirstRegionChildView;
 Pad:array[0..3]of Byte;
 Count:SmallInt;
 Value:LongInt;
 Extra:Byte;
 Rest:array[0..20]of Byte;
 end;

 TSecondRegionChildView=packed record UnreadChildPrefix:Word;
 NodeState:Byte;
 X,Y:Word;
 Kind:Byte;
 Next:PSecondRegionChildView;
 Pad:array[0..8]of Byte;
 Count:Byte;
 Value:LongInt;
 Last:Byte;
 end;

 TPoint=GFX.TMapPoint;
 TTile=packed record Pad:array[0..9]of Byte;ClassID:Word;Rest:array[0..7]of Byte;end;
 TTiles=array[0..0]of TTile;PTiles=^TTiles;
 TGrid=array[0..250,0..250]of Byte;PGrid=^TGrid;
var FirstChild:PFirstRegionChildView;SecondChild:PSecondRegionChildView;Found:Boolean;Point:TPoint;
 First:PFirstRegionChildView absolute MAP.FirstRegionChildHeadOffset;
 Second:PSecondRegionChildView absolute MAP.SecondRegionChildHeadOffset;
begin
 Found:=False;
 GFX.NormalizeMapPoint(MAP.PLongIntValue(@Y)^,Point);
 Count:=0;
 case DATEN.ClassCategories[PTiles(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Point.X,Point.Y]].ClassID] of
  0:begin
   FirstChild:=First;
   while (FirstChild<>nil) and not Found do
   begin
    if (FirstChild^.X=Point.X) and (FirstChild^.Y=Point.Y) then
    begin
     Kind:=FirstChild^.Kind;
     Total:=FirstChild^.Value*LongInt(FirstChild^.Count);
     Value:=FirstChild^.Value;
     Count:=FirstChild^.Count;
     State:=FirstChild^.NodeState;
     Extra:=FirstChild^.Extra;
     Found:=True;
    end;
    FirstChild:=FirstChild^.Next;
   end;
  end;
  1,2:begin
   SecondChild:=Second;
   while (SecondChild<>nil) and not Found do
   begin
    if (SecondChild^.X=Point.X) and (SecondChild^.Y=Point.Y) then
    begin
     Kind:=SecondChild^.Kind;
     Total:=(SecondChild^.Value*LongInt(SecondChild^.Count)) div 100;
     Value:=SecondChild^.Value;
     Count:=SecondChild^.Count;
     State:=SecondChild^.NodeState;
     Found:=True;
    end;
    SecondChild:=SecondChild^.Next;
   end;
  end;
 end;
 if not Found then begin Kind:=0;Total:=0;end;
end;

{ ADDRESS: MAIN 0x000f1995 }
function FindPlacementContainingPoint(YCoord, XCoord: SmallInt): Pointer;
type
  PPlacementView = ^TPlacementView;
  TPlacementView = packed record
    UnreadPrefixByte: Byte;
    X, Y: SmallInt;
    TicksRemaining: Word;
    Kind, CategoryIndex: Byte;
    Next: PPlacementView;
  end;
var
  Head: PPlacementView absolute MAP.PlacementHeadOffset;
  Current: PPlacementView;
  I, J: Word;
  Found: Boolean;
begin
  FindPlacementContainingPoint := nil;
  if MAP.StructureTileKindMap^[XCoord, YCoord] = 31 then
  begin
    Found := False;
    Current := Head;
    while (Current <> nil) and not Found do
    begin
      with Current^ do
        if (X <= XCoord) and (Y <= YCoord) and
           (GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + X > XCoord) and
           (GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + Y > YCoord) then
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
procedure SetClassifiedNodeStateAtPoint(TileY, TileX: SmallInt; NodeState: Byte);
type
  PItem = ^TItem;
  TItem = packed record
    UnreadKindByte, UnreadByteBeforeState, State: Byte;
    X, Y: Word;
    UnreadByteBeforeLink: Byte;
    Next: PItem;
  end;
  TTile = packed record
    Opaque: array[0..9] of Byte;
    ClassID: Word;
    Rest: array[0..7] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
var
  Head1: PItem absolute MAP.FirstRegionChildHeadOffset;
  Head2: PItem absolute MAP.SecondRegionChildHeadOffset;
  First, Second: PItem;
  Found: Boolean;
  Point: GFX.TMapPoint;
begin
  Found := False;
  GFX.NormalizeMapPoint(MAP.PLongIntValue(@TileX)^, Point);
  case DATEN.ClassCategories[PTiles(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Point.X, Point.Y]].ClassID] of
    0:
      begin
        First := Head1;
        while (First <> nil) and not Found do
        begin
          if (First^.X = Point.X) and (First^.Y = Point.Y) then
          begin
            First^.State := NodeState;
            Found := True;
          end;
          First := First^.Next;
        end;
      end;
    1, 2:
      begin
        Second := Head2;
        while (Second <> nil) and not Found do
        begin
          if (Second^.X = Point.X) and (Second^.Y = Point.Y) then
          begin
            Second^.State := NodeState;
            Found := True;
          end;
          Second := Second^.Next;
        end;
      end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f1b5e }
procedure InitializeConstructionFootprint(Kind: Byte; X, Y: SmallInt; Actor: Byte; CategoryIndex: ShortInt);
type
  TTileVariantCountView = packed record
    Count: Word;
    Opaque: array[0..13] of Byte;
  end;
  TTileVariantCounts = array[0..126] of TTileVariantCountView;
  PTileVariantCounts = ^TTileVariantCounts;
var
  Parent: SCHLUSS.PRegionState;
  R, C: Byte;
begin
  Parent := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(Y, X));
  for R := Byte(Y) to Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + Y - 1) do
    for C := Byte(X) to Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + X - 1) do
    begin
      if MAP.StructureTileKindMap^[R, C] = 12 then
      begin
        Dec(Parent^.Kind12AndFootprintCount);
        GFX.ApplyTileCoarseMapEffect(R, C, 12, 1);
      end;
      MAP.StructureTileKindMap^[R, C] := 31;
      GFX.ApplyTileCoarseMapEffect(R, C, 31, 0);
      MAP.TileVisualVariantMap^[R, C] := Random(PTileVariantCounts(MAP.TileRenderDefinitionsPtr)^[
        31].Count);
      MAP.TileOwnerIdMap^[R, C] := Actor;
    end;
  DARSTELL.RedrawMapRect(Y, X,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height);
  UEMAP2.RefreshOverviewChangedArea(Y, X,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + Y - 1,
    GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + X - 1,
    @SCHLUSS.PPointerSlot(MAP.OverviewMapFormPtr)^);
  RegisterPendingPlacement(Byte(Y), Byte(X), Kind, CategoryIndex);
end;
{$F+}

{ ADDRESS: MAIN 0x000f1d21 }
procedure PlaceConstruction;
type
  PByte = ^Byte;
  TPositionWords = packed record LowWord,HighWord:Integer;end;
  TConstructionMenuRule = packed record
    Opaque: array[0..11] of Byte;
    RemoveAfterPlacement: Word;
    Rest: array[0..5] of Byte;
  end;
  TConstructionMenuRules = array[0..0] of TConstructionMenuRule;
  PConstructionMenuRules = ^TConstructionMenuRules;
var CoordinateWords:TPositionWords absolute Position;
begin
 if Kind=12 then DATEN.SetTileKind12(CoordinateWords.HighWord,CoordinateWords.LowWord)
 else InitializeConstructionFootprint(Kind,CoordinateWords.HighWord,CoordinateWords.LowWord,Actor,CategoryIndex);
 AdjustActorBalance(-Amount,Actor);
 if Actor=1 then
 begin
  GELDMENU.AddFinanceAccountValue(FinanceAccountPeriod8,-GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].BasePrice,
    @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  ANIM.SpawnFloatingValueIndicator(Position,Amount);
 end;
 if (PConstructionMenuRules(MAP.BuildingAttributesPtr)^[Kind].RemoveAfterPlacement=1) and (Actor=1) then
 begin
  BAUMENU.RemoveBuildMenuChoice(Kind,PByte(MAP.BuildMenuFormPtr)^);
  MAP.MainMenuItemIndex:=22;

{$IFDEF ENGLISH}
SESSION.ToggleSelectedModeButton
{$ELSE}
DATEN.ToggleSelectedModeButton
{$ENDIF}
;
 end;
end;

{$F-}
{ ADDRESS: MAIN 0x000f1de9 }
procedure ApplyCompletedPlacementTiles(P:Pointer);
type
 TNode=packed record UnreadPrefixByte:Byte;X,Y:SmallInt;TicksRemaining:Word;Kind:Byte;CategoryIndex:ShortInt;
   Next:Pointer;end;PNode=^TNode;
 TCompletedPlacementFootprint=packed record Count:SmallInt;Pad:array[0..3]of
   Byte;FootprintWidth,FootprintHeight,VariantStride:SmallInt;Rest:array[0..3]of Byte;end;
 TCompletedPlacementFootprints=array[0..0]of TCompletedPlacementFootprint;
 PCompletedPlacementFootprints=^TCompletedPlacementFootprints;
 PByte=^Byte;

var I,J,Variant:Byte;Reserved:array[0..4]of Byte;
begin
 with PNode(P)^ do
 begin
  if PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Count>1 then
   case Kind of
    12,0,21:Variant:=
      Byte(LongInt(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].VariantStride)*
        LongInt(Random(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].Count)));
    59:if MAP.TerrainBaseKindMap^[X,Y]=0 then Variant:=1 else Variant:=0;
    else Variant:=0;
   end
  else Variant:=0;
  for J:=Byte(Y) to Byte(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind]
    .FootprintHeight+Y-1) do
   for I:=Byte(X) to Byte(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind]
     .FootprintWidth+X-1) do
   begin
    GFX.ApplyTileCoarseMapEffect(I,J,31,1);
    MAP.StructureTileKindMap^[I,J]:=Kind;
    MAP.TileVisualVariantMap^[I,J]:=Byte(Word(Variant+I-X)+
      Word(PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].FootprintWidth)*Word(J-Y));
   end;
  AddTileToRegionStatistics(Byte(X),Byte(Y),Kind);
  DARSTELL.RedrawMapRect(X,Y,PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind]
    .FootprintWidth,
    PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].FootprintHeight);
  UEMAP2.RefreshOverviewModes1To4Area(
    X,Y,PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].FootprintWidth,
    PCompletedPlacementFootprints(MAP.TileRenderDefinitionsPtr)^[Kind].FootprintHeight,
    @PByte(MAP.OverviewMapFormPtr)^);
  UBERMENU.RefreshMenu;
 end;
end;
{$F+}

{ ADDRESS: MAIN 0x000f203d }
procedure CompleteTimedPlacement;
type
 TNode=packed record UnreadPrefixByte:Byte;
  case Byte of
   0:(Location:LongInt;TicksRemaining:Word;Kind:Byte;CategoryIndex:ShortInt;Next:Pointer);
   1:(X,Y:SmallInt);
 end;PNode=^TNode;
 TPlayer=packed record CategoryPlacementTotals:array[0..12]of LongInt;end;
 TPlayers=array[2..8]of TPlayer;PPlayers=^TPlayers;
 TBuildingCapacityView=packed record Pad:array[0..5]of Byte;Capacity:SmallInt;Rest:array[0..11]of Byte;end;
 TBuildingCapacityTable=array[0..0]of TBuildingCapacityView;
 PBuildingCapacityTable=^TBuildingCapacityTable;
 TState=packed record Pad:array[0..47]of Byte;C:array[1..8]of Byte;Rest:array[0..79]of Byte;end;PState=^TState;
 TPlayerStorage=packed record Opaque:array[0..27]of Byte;Data:PPlayers;end;
 TKindFlags=packed record Opaque:array[0..87]of Byte;Values:UIBASE.TByteSet;end;
var
 PlayerStorage:TPlayerStorage absolute MAP.EconomyModelStorage;
 KindFlags:TKindFlags absolute DATEN.Data1400;
 Owner:Byte;
begin
 ApplyCompletedPlacementTiles(P);
 with PNode(P)^ do
 begin
  Owner:=MAP.TileOwnerIdMap^[X,Y];
  if (Owner>=2) and (Owner<=DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]) then
   PlayerStorage.Data^[Owner].CategoryPlacementTotals[CategoryIndex]:=
      PlayerStorage.Data^[Owner].CategoryPlacementTotals[CategoryIndex]-
      LongInt(PBuildingCapacityTable(MAP.BuildingAttributesPtr)^[Kind].Capacity);
  ANIM.RemoveKind38ActorsInFootprint(Y,X,Kind);
  if Kind in[111..124] then
   SOUND.QueueBuildingSpecialEvent(Location,Kind)
  else if Kind in KindFlags.Values then
   PState(MAP.ActorStatusPtr)^.C[Owner]:=Byte(GFX.MinInt32(100,LongInt(PState(MAP.ActorStatusPtr)^.C[Owner]+30)));
 end;
 SCHLUSS.RemovePlacementNode(P);
end;

{$F-}
{ ADDRESS: MAIN 0x000f2178 }
procedure RefreshRegionNodeStatesAroundLine(R1,C1,R2,C2:SmallInt);
type
 TLineRefreshFootprint=packed record
  Pad:array[0..5]of Byte;FootprintWidth,FootprintHeight:SmallInt;Rest:array[0..5]of Byte;
 end;
 TLineRefreshFootprints=array[0..126]of TLineRefreshFootprint;PLineRefreshFootprints=^TLineRefreshFootprints;
 TFlags=packed record Pad:array[0..18]of Byte;Values:array[0..7]of Byte;end;
var
 C,R:SmallInt;P:SCHLUSS.PRegionState;
 Flags:TFlags absolute MAP.EconomyModelStorage;
begin
 P:=SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(R1,C1));
 if (MAP.PointerInput.DragStartTerrainKind<>2) and (MAP.PointerInput.DragStartTerrainKind<>3) then
  P^.SecondaryRegionCount:=P^.SecondaryRegionCount+GFX.MaxInt32(Abs(R1-R2),Abs(C1-C2))+1;
 for R:=SmallInt(GFX.MinInt32(GFX.MaxInt32(0,GFX.MinInt32(R1,R2)-5+1-4),250)) to
         SmallInt(GFX.MaxInt32(GFX.MinInt32(250,GFX.MaxInt32(R1,R2)+5-1),0)) do
  for C:=SmallInt(GFX.MinInt32(GFX.MaxInt32(0,GFX.MinInt32(C1,C2)-5+1-4),250)) to
          SmallInt(GFX.MaxInt32(GFX.MinInt32(250,GFX.MaxInt32(C1,C2)+5-1),0)) do
   if (MAP.StructureTileKindMap^[R,C]<127) and (MAP.TileVisualVariantMap^[R,C]=0) then
    SetClassifiedNodeStateAtPoint(C,R,Flags.Values[GFX.FindEligibleRegionTileDistance(R,C,
     PLineRefreshFootprints(MAP.TileRenderDefinitionsPtr)^[MAP.StructureTileKindMap^[R,C]]
       .FootprintWidth+R-1,
     PLineRefreshFootprints(MAP.TileRenderDefinitionsPtr)^[MAP.StructureTileKindMap^[R,C]]
       .FootprintHeight+C-1)]);
end;
{$F+}

{ ADDRESS: MAIN 0x000f2396 }
function TryPlaceConstructionLine(C1,R1,C2,R2:SmallInt;var Point:TConstructionPoint;Actor:Byte):Boolean;
type
 PByte=^Byte;
 TKindSet=packed record Pad:array[0..109]of Byte;Values:UIBASE.TByteSet;end;
var R,C:Byte;Cost,Count:LongInt;
 { C2 was pushed above R2, so their word pair is the native coordinate LongInt. }
 C2R2:LongInt absolute R2;
 SetKinds:TKindSet absolute DATEN.PadData1200_018A;
begin
 TryPlaceConstructionLine:=False;
 if GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@R1)^) and GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@R2)^) then
 begin
  if (Actor=1) and
   (MAP.ConstructionCosts.LinePlacementPerTile*GFX.MaxInt32(GFX.MaxInt32(C1,
     C2)-GFX.MinInt32(C1,
     C2)+1,
     GFX.MaxInt32(R1,
     R2)-GFX.MinInt32(R1,
     R2)+1)>GetActorBalance(1)) then
  begin GFX.ShowStatusMessage(14);MAP.DragPreviewActiveFlag:=0;end
  else
   if UBERMENU.TryPlaceOwnedTileLine(Actor,Byte(R1),Byte(C1),Byte(R2),Byte(C2),R,C,Count) then
   begin
    TryPlaceConstructionLine:=True;
    RefreshRegionNodeStatesAroundLine(R1,C1,R,C);
    UEMAP2.RefreshOverviewRouteArea(R1,C1,R,C,@PByte(MAP.OverviewMapFormPtr)^);
    DARSTELL.RedrawMapBetweenPoints(SmallInt(GFX.MinInt32(R1,
     R)-1),
     SmallInt(GFX.MinInt32(C1,
     C)-1),
     SmallInt(GFX.MaxInt32(R1,
     R)+1),
     SmallInt(GFX.MaxInt32(C1,
     C)+1));
    Cost:=MAP.ConstructionCosts.LinePlacementPerTile*Count;
    AdjustActorBalance(-Cost,Actor);
    if Actor=1 then
    begin
     GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,
       GELDMENU.PFinanceWindowStateView(@PByte(MAP.FinanceMenuFormPtr)^));
     GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
     ANIM.SpawnFloatingValueIndicator(C2R2,Cost);
    end;
   end
   else if Actor=1 then
    if (MAP.StructureTileKindMap^[R1,C1]<>255) and (MAP.StructureTileKindMap^[R1,C1]<>11) and
      (MAP.StructureTileKindMap^[R1,C1]<>52) then
     GFX.ShowTileStatusMessage(C1,R1)
    else if (MAP.TerrainBaseKindMap^[R1,
     C1]>=55) and (MAP.TerrainBaseKindMap^[R1,
     C1]<=94) and not(MAP.TerrainBaseKindMap^[R1,
     C1] in SetKinds.Values) then
     GFX.ShowStatusMessage(31);
  Point.X:=R;Point.Y:=C;
 end
 else MAP.DragPreviewActiveFlag:=0;
end;

{$F-}
{ ADDRESS: MAIN 0x000f267e }
procedure ClearStoredNodeAuxiliaryTiles(TileY, TileX: Word);
type
  PItem = ^TItem;
  TItem = packed record
    UnreadKindByte, UnreadByteAfterKind, UnreadByteBeforeTileX: Byte;
    X, Y: Word;
    UnreadByteBeforeLink: Byte;
    Next: PItem;
    Opaque: array[0..10] of Byte;
    AuxiliaryTilePositions: array[1..5] of GFX.TMapPoint;
    AuxiliaryTileCount: Byte;
  end;
  TTile = packed record
    Opaque: array[0..9] of Byte;
    ClassID: Word;
    Rest: array[0..7] of Byte;
  end;
  TTiles = array[0..0] of TTile;
  PTiles = ^TTiles;
var
  Head: PItem absolute MAP.FirstRegionChildHeadOffset;
  Current: PItem;
  I: Byte;
begin
  case PTiles(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[TileX, TileY]].ClassID of
    0, 1:
      begin
        Current := Head;
        while Current <> nil do
        begin
          with Current^ do
            if (X = TileX) and (Y = TileY) then
            begin
              for I := 1 to AuxiliaryTileCount do
                DATEN.ClearMiddleTileAtPosition(MAP.PLongIntValue(@AuxiliaryTilePositions[I].X)^);
              Current := nil;
            end
            else
              Current := Current^.Next;
        end;
      end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000f273a }
procedure RemoveLinkedActorsForSelectedKinds(TileY, TileX: Word);
begin
  case MAP.StructureTileKindMap^[TileX, TileY] of
    26, 10, 27, 109: ANIM.RemoveOriginLinkedActors(TileY, TileX);
  end;
end;
{$F+}

{$F-}
{ ClearDemolitionSegmentTile is defined in DemolishTileOrBuilding below. }
{$F+}

{ ADDRESS: MAIN 0x000f280b }
procedure DemolishTileOrBuilding(PackedPoint:Pointer;Actor:Byte);
type
 TPoint=TConstructionPoint;
 TNativeCoord=GFX.TMapPoint;PNativeCoord=^TNativeCoord;
 TWords=packed record Lo,Hi:Word;end;
 TMeta=packed record Count:SmallInt;Rest:array[0..17]of Byte;end;
 TMetas=array[0..0]of TMeta;PMetas=^TMetas;
 TNode=packed record
  UnreadPrefixByte:Byte;
  case Byte of
   0:(X,Y,TicksRemaining:SmallInt;Kind,CategoryIndex:Byte;Next:Pointer);
   1:(XY:LongInt);
 end;
 PNode=^TNode;PByte=^Byte;
 TKindA=packed record Pad:array[0..13]of Byte;Values:UIBASE.TByteSet;end;
 TKindB=packed record Pad:array[0..23]of Byte;Values:UIBASE.TByteSet;end;
var
 Kind,I,J:Byte;Cost:LongInt;At:TPoint;C0,R0:SmallInt;First:TPoint;Node:PNode;Accum:LongInt;
 Pos:TPoint absolute PackedPoint;Here:TPoint absolute R0;
 SetA:TKindA absolute DATEN.AdjacentTerrainKindSetStorage;
 SetB:TKindB absolute DATEN.Data1400;
{$F-}
{ ADDRESS: MAIN 0x000f276f }
procedure ClearDemolitionSegmentTile(C,R:Word);
begin
 ANIM.ClearTileActorsAndSpawnKind37(C,R);Accum:=Accum+MAP.ConstructionCosts.DemolitionPerTile;
 MAP.StructureTileKindMap^[R,C]:=255;MAP.TileVisualVariantMap^[R,C]:=0;MAP.TerrainBaseKindMap^[R,C]
   :=2;MAP.TileOwnerIdMap^[R,C]:=0;MAP.TileRatingMap^[R,C]:=0;
 ANIM.ClearInitialObjectKinds(C,R);
end;
{$F+}
begin
 if not GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@Pos.X)^) then
 begin if Actor=1 then GFX.ShowStatusMessage(24);end
 else
 begin
  Kind:=MAP.StructureTileKindMap^[Pos.X,Pos.Y];
  if not(Kind in SetA.Values) then
  begin
   if (Actor<>0) and (MAP.TileOwnerIdMap^[Pos.X,Pos.Y]<>Actor) then
   begin if Actor=1 then GFX.ShowStatusMessage(23);end
   else
    if Kind<>31 then
    begin
     if Kind in SetB.Values then
     begin if Actor=1 then GFX.ShowStatusMessage(29);end
     else
     begin
      Cost:=GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].BasePrice div 20;
      if (GetActorBalance(Actor)<Cost) and (Actor=1) then
      begin GFX.ShowStatusMessage(14);end
      else
      begin
       AdjustActorBalance(-Cost,Actor);
       if Actor=1 then
       begin GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,
         GELDMENU.PFinanceWindowStateView(@PByte(MAP.FinanceMenuFormPtr)^));
       GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
       end;

       GFX.NormalizeMapPoint(MAP.PLongIntValue(@Pos.X)^,PNativeCoord(@At)^);
       if Actor=1 then ANIM.SpawnFloatingValueIndicator(LongInt(At),Cost);
       ClearStoredNodeAuxiliaryTiles(At.Y,At.X);RemoveLinkedActorsForSelectedKinds(At.Y,At.X)
         ;ANIM.ClearTileActorsAndSpawnKind37(At.Y,At.X);
       RemoveTileRegionContributions(Byte(At.X),Byte(At.Y),Kind);
       for I:=Byte(At.X) to Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width+At.X-1) do
        for J:=Byte(At.Y) to Byte(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height+At.Y-1) do
        begin
         MAP.StructureTileKindMap^[I,J]:=255;MAP.TileVisualVariantMap^[I,J]:=0;MAP.RefreshTerrainTile(I,J)
           ;MAP.TileOwnerIdMap^[I,J]:=0;MAP.TileRatingMap^[I,J]:=0;
        end;
       DARSTELL.RedrawMapRect(At.X,At.Y,
         GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width,
         GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height);
       UEMAP2.RefreshOverviewPlacementArea(At.X,
       At.Y,
       GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width+At.X-1,
       GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height+At.Y-1,
       @PByte(MAP.OverviewMapFormPtr)^);

       ANIM.ClearInitialObjectKinds(At.Y,At.X);
      end;
     end;
    end
    else
    begin
     Node:=PNode(FindPlacementContainingPoint(Pos.Y,Pos.X));
     with Node^ do
     begin
      for R0:=X to GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width+X-1 do
       for C0:=Y to GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height+Y-1 do
       begin
        ANIM.ClearTileActorsAndSpawnKind37(C0,R0);MAP.StructureTileKindMap^[R0,C0]
          :=255;MAP.TileVisualVariantMap^[R0,C0]:=0;
        MAP.RefreshTerrainTile(Byte(R0),Byte(C0));MAP.TileOwnerIdMap^[R0,C0]:=0;MAP.TileRatingMap^[R0,C0]:=0;
      ANIM.ClearInitialObjectKinds(C0,R0);
       end;
      Cost:=(-GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].BasePrice*LongInt(TicksRemaining)) div
    LongInt(PMetas(MAP.BuildingAttributesPtr)^[Kind].Count);
      AdjustActorBalance(-Cost,Actor);
      if Actor=1 then
      begin
       GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,
         GELDMENU.PFinanceWindowStateView(@PByte(MAP.FinanceMenuFormPtr)^));
       GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
       ANIM.SpawnFloatingValueIndicator(XY,Cost);
      end;
      DARSTELL.RedrawMapBetweenPoints(X,Y,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width+X-1,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height+Y-1);
      UEMAP2.RefreshOverviewPlacementArea(X,
       Y,
       GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width+X-1,
       GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height+Y-1,
       @PByte(MAP.OverviewMapFormPtr)^);

     end;
     SCHLUSS.RemovePlacementNode(Node);
    end;
  end
  else
   if (MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]>=10) and (MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]<=58) then
   begin
    if (Actor<>0) and (MAP.TileOwnerIdMap^[Pos.X,Pos.Y]<>Actor) then
    begin if Actor=1 then GFX.ShowStatusMessage(23);end
    else
     if (GetActorBalance(Actor)<MAP.ConstructionCosts.DemolitionPerTile) and (Actor=1) then
     begin GFX.ShowStatusMessage(14);end
     else
     begin
      AdjustActorBalance(-MAP.ConstructionCosts.DemolitionPerTile,Actor);ANIM.ClearTileActorsAndSpawnKind37(Pos.Y,Pos.X);
      if Actor=1 then
      begin
       GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-MAP.ConstructionCosts.DemolitionPerTile,
        GELDMENU.PFinanceWindowStateView(@PByte(MAP.FinanceMenuFormPtr)^));
       GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
       ANIM.SpawnFloatingValueIndicator(LongInt(Pos),MAP.ConstructionCosts.DemolitionPerTile);
      end;
      MAP.TileOwnerIdMap^[Pos.X,Pos.Y]:=0;
      if (MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]>=55) and (MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]<=58) then
      begin
       MAP.StructureTileKindMap^[Pos.X,Pos.Y]:=255;
       case MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]-55 of
        0:MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]:=59;
        1:MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]:=61;
        2:MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]:=60;
        3:MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]:=62;
       end;
      end
      else MAP.RefreshTerrainTile(Byte(Pos.X),Byte(Pos.Y));
      UBERMENU.RefreshAdjacentConstructionTiles(Pos.X,Pos.Y);
      DARSTELL.RedrawMapBetweenPoints(Pos.X-1,Pos.Y-1,Pos.X+1,Pos.Y+1);
      UEMAP2.RefreshOverviewRemovalArea(Pos.X-1,Pos.Y-1,Pos.X+1,Pos.Y+1,@PByte(MAP.OverviewMapFormPtr)^);
      ANIM.ClearInitialObjectKinds(Pos.Y,Pos.X);
     end;
   end
   else if (MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]>=95) and (MAP.TerrainBaseKindMap^[Pos.X,Pos.Y]<=100) then
   begin
    if (Actor<>0) and (MAP.TileOwnerIdMap^[Pos.X,Pos.Y]<>Actor) then
    begin if Actor=1 then GFX.ShowStatusMessage(23);end
    else
    begin
     Accum:=0;Here:=Pos;First:=Pos;
     case MAP.TileVisualVariantMap^[Pos.X,Pos.Y] of
      2,4:begin
       Dec(R0);
       while (MAP.TerrainBaseKindMap^[R0,C0]>=95) and (MAP.TerrainBaseKindMap^[R0,C0]<=100) do
       begin ClearDemolitionSegmentTile(C0,R0);First:=Here;Dec(R0);end;
      end;
      3,5:begin
       Inc(C0);
       while (MAP.TerrainBaseKindMap^[R0,C0]>=95) and (MAP.TerrainBaseKindMap^[R0,C0]<=100) do
       begin ClearDemolitionSegmentTile(C0,R0);First:=Here;Inc(C0);end;
      end;
     end;
     Here:=Pos;
     case MAP.TileVisualVariantMap^[Pos.X,Pos.Y] of
      0,4:begin
       Inc(R0);
       while (MAP.TerrainBaseKindMap^[R0,C0]>=95) and (MAP.TerrainBaseKindMap^[R0,C0]<=100) do
       begin ClearDemolitionSegmentTile(C0,R0);Inc(R0);end;
       Dec(R0);
      end;
      1,5:begin
       Dec(C0);
       while (MAP.TerrainBaseKindMap^[R0,C0]>=95) and (MAP.TerrainBaseKindMap^[R0,C0]<=100) do
       begin ClearDemolitionSegmentTile(C0,R0);Dec(C0);end;
       Inc(C0);
      end;
     end;
     ClearDemolitionSegmentTile(Pos.Y,Pos.X);
     UBERMENU.RefreshAdjacentConstructionTiles(First.X,First.Y);
     UBERMENU.RefreshAdjacentConstructionTiles(R0,C0);
     DARSTELL.RedrawMapBetweenPoints(SmallInt(GFX.MinInt32(First.X,R0)-1),SmallInt(GFX.MinInt32(First.Y,C0)-1),
      SmallInt(GFX.MaxInt32(First.X,R0)+1),SmallInt(GFX.MaxInt32(First.Y,C0)+1));
     UEMAP2.RefreshOverviewRemovalArea(SmallInt(GFX.MinInt32(First.X,R0)-1),SmallInt(GFX.MinInt32(First.Y,C0)-1),
      SmallInt(GFX.MaxInt32(First.X,R0)+1),SmallInt(GFX.MaxInt32(First.Y,C0)+1),@PByte(MAP.OverviewMapFormPtr)^);
    end;
   end
   else if Actor=1 then GFX.ShowStatusMessage(24);
 end;
end;

{ ADDRESS: MAIN 0x000f3271 }
procedure InitializeFinanceAndRegionState;
type
  TInitialFinanceView = packed record
    Opaque: array[0..11] of Byte;
    LoanLimit, LoanChargeFactor, InitialFunds: LongInt;
  end;
  TBalances = array[1..8] of LongInt;
  TLoanRequestFlagArray = array[1..8] of Byte;
var
  FinanceParameters: TInitialFinanceView absolute MAP.FinanceParametersStorage;
  Balances: TBalances absolute MAP.ActorLedgerAndWaveStorage;
  LoanRequestFlags: TLoanRequestFlagArray absolute MAP.ActorLoanRequestFlags;
  ActorIndex:Word;
begin
 for ActorIndex:=2 to 8 do
 begin
  Balances[ActorIndex]:=FinanceParameters.InitialFunds;
  SetActorLoanBalance(FinanceParameters.InitialFunds,Byte(ActorIndex));
 end;
 case DATEN.EconomyDifficulty of
  0:begin
   FinanceParameters.LoanLimit:=FinanceParameters.LoanLimit*2;
   FinanceParameters.InitialFunds:=FinanceParameters.LoanLimit div 2;
   DATEN.GameFeatureFlags[5]:=0;
   DATEN.PlayerRatingPenaltyFlag:=1;
  end;
  1:begin
   FinanceParameters.LoanLimit:=FinanceParameters.LoanLimit;
   FinanceParameters.InitialFunds:=FinanceParameters.LoanLimit div 2;
   DATEN.GameFeatureFlags[5]:=1;
   DATEN.PlayerRatingPenaltyFlag:=0;
  end;
  2:begin
   FinanceParameters.LoanLimit:=FinanceParameters.LoanLimit div 2;
   FinanceParameters.InitialFunds:=FinanceParameters.LoanLimit div 2;
   DATEN.GameFeatureFlags[5]:=1;
   DATEN.PlayerRatingPenaltyFlag:=0;
  end;
 end;
 Balances[1]:=FinanceParameters.InitialFunds;
 SetActorLoanBalance(FinanceParameters.InitialFunds,1);
 for ActorIndex:=1 to 8 do
 begin
  SetActorClassZeroCount(0,Byte(ActorIndex));
  LoanRequestFlags[ActorIndex]:=0;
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
procedure WriteFinanceAndStatisticsState;
type
  PBinaryFile = ^File;
  PByte = ^Byte;
  TGlobalStatisticsView = packed record
    ClassNineOrTenRegionCount: Word;
    First, Second: array[0..203] of Byte;
    WaveValue: Byte;
  end;
  TActorStatusTableView = packed record
    Kinds: array[1..8] of Byte;
    A: array[1..8] of LongInt;
    B, C, D: array[1..8] of Byte;
    ClassZeroValueTotals, ClassOneOrTwoValueTotals: array[1..8] of LongInt;
    ActorDisabled: array[1..8] of Boolean;
  end;
  TSlot = packed record
    Opaque: Word;
    Data: Pointer;
  end;
var
  Slot: TSlot absolute MAP.GlobalStatisticsSlotStorage;
{$I-}
begin
 BlockWrite(PBinaryFile(P)^,PByte(Slot.Data)^,SizeOf(TGlobalStatisticsView));
 BlockWrite(PBinaryFile(P)^,PByte(MAP.ActorStatusPtr)^,SizeOf(TActorStatusTableView));
 BlockWrite(PBinaryFile(P)^,MAP.ActorLoanRequestFlags,8);
 BlockWrite(PBinaryFile(P)^,MAP.ActorLedgerAndWave.Balances,32);
 BlockWrite(PBinaryFile(P)^,MAP.ActorLedgerAndWave.LoanBalances,32);
 BlockWrite(PBinaryFile(P)^,MAP.ActorLedgerAndWave.LoanCharges,32);
 BlockWrite(PBinaryFile(P)^,MAP.ActorLedgerAndWave.ClassZeroCounts,32);
 BlockWrite(PBinaryFile(P)^,MAP.ActorLedgerAndWave.PrimaryWaveDivisor,2);
 BlockWrite(PBinaryFile(P)^,MAP.ActorLedgerAndWave.SecondaryWaveDivisor,2);
end;
{$I+}

{ ADDRESS: MAIN 0x000f34ad }
procedure ReadFinanceAndStatisticsState;
type
  PBinaryFile = ^File;
  PByte = ^Byte;
  TGlobalStatisticsView = packed record
    ClassNineOrTenRegionCount: Word;
    First, Second: array[0..203] of Byte;
    WaveValue: Byte;
  end;
  TActorStatusTableView = packed record
    Kinds: array[1..8] of Byte;
    A: array[1..8] of LongInt;
    B, C, D: array[1..8] of Byte;
    ClassZeroValueTotals, ClassOneOrTwoValueTotals: array[1..8] of LongInt;
    ActorDisabled: array[1..8] of Boolean;
  end;
  TSlot = packed record
    Opaque: Word;
    Data: Pointer;
  end;
var
  Slot: TSlot absolute MAP.GlobalStatisticsSlotStorage;
{$I-}
begin
 BlockRead(PBinaryFile(P)^,PByte(Slot.Data)^,SizeOf(TGlobalStatisticsView));
 BlockRead(PBinaryFile(P)^,PByte(MAP.ActorStatusPtr)^,SizeOf(TActorStatusTableView));
 BlockRead(PBinaryFile(P)^,MAP.ActorLoanRequestFlags,8);
 BlockRead(PBinaryFile(P)^,MAP.ActorLedgerAndWave.Balances,32);
 BlockRead(PBinaryFile(P)^,MAP.ActorLedgerAndWave.LoanBalances,32);
 BlockRead(PBinaryFile(P)^,MAP.ActorLedgerAndWave.LoanCharges,32);
 BlockRead(PBinaryFile(P)^,MAP.ActorLedgerAndWave.ClassZeroCounts,32);
 BlockRead(PBinaryFile(P)^,MAP.ActorLedgerAndWave.PrimaryWaveDivisor,2);
 BlockRead(PBinaryFile(P)^,MAP.ActorLedgerAndWave.SecondaryWaveDivisor,2);
end;
{$I+}
end.
