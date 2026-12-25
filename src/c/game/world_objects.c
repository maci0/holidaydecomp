/* WORLDOBJ.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "render/map_render.h"
#include "ui/overview_map.h"
#include "game/animation.h"
#include "ui/game_over.h"
#include "game/sound.h"
#include "game/map.h"
#include "game/world_objects.h"
#include "game/game_data.h"
#include "game/accounting.h"
#include "ui/build_menu.h"
#include "ui/finance_menu.h"
#include "ui/top_menu.h"

/* The span of tiles whose road distance a line from Start to End can change, clipped to the map; the
   constants are the original's, added one by one. */
#define LAST_TILE_NEAR(Start, End) (int)MaxInt32(MinInt32(250, MaxInt32(Start, End) + 5 - 1), 0)
#define FIRST_TILE_NEAR(Start, End) (int)MinInt32(MaxInt32(0, MinInt32(Start, End) - 5 + 1 - 4), 250)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0002 */
void TriggerPhaseScheduledNodeEvents(int FramePhase)
{
    TFirstRegionChild *FirstChild;
    TSecondRegionChild *SecondChild;
    FirstChild = (TFirstRegionChild *)FirstRegionChildHead;
    while (FirstChild != 0) {
        const TFirstRegionChild *With; /* with FirstChild^ */
        With = FirstChild;
        if ((int32_t)FramePhase == ((int32_t)(int)With->Node.X + (int32_t)(int)With->Node.Y) % 30)
            if (Random(100) <
                (int32_t)With->ClassZeroCount * 100 / (int32_t)PlacementRules[With->Node.StructureKind].Capacity)
                SpawnActorsForTileKind(POINT_BITS(With->Node.X));
        FirstChild = (TFirstRegionChild *)FirstChild->Node.Next;
    }
    SecondChild = (TSecondRegionChild *)SecondRegionChildHead;
    while (SecondChild != 0) {
        const TSecondRegionChild *With; /* with SecondChild^ */
        With = SecondChild;
        if ((int32_t)FramePhase == (int32_t)(int)With->Node.X * (int32_t)(int)With->Node.Y % 30)
            if (With->AllocatedPercent > Random(100))
                SpawnActorsForTileKind(POINT_BITS(With->Node.X));
        SecondChild = (TSecondRegionChild *)SecondChild->Node.Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f014c */
int32_t GetActorClassZeroCount(uint8_t Actor)
{
    return ClassZeroCounts[Actor];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0172 */
void SetActorClassZeroCount(int32_t Count, uint8_t Actor)
{
    ClassZeroCounts[Actor] = Count;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0191 */
int32_t GetActorBalance(uint8_t Actor)
{
    if (EndingFinanceColorState[0] == 0) {
        if (Actor >= 1 && Actor <= ActorCountBytes[1]) /* [LastConfiguredActorIndex] */
            return ActorBalances[Actor];
        return 100000000L;
    }
    return 100000000L;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f01e7 */
#define BALANCE ActorBalances[Actor]
void AdjustActorBalance(int32_t Amount, uint8_t Actor)
{
    uint8_t Temp[256];
    if (EndingFinanceColorState[0] == 0 && Actor >= 1 && Actor <= ActorCountBytes[1]) {
        if (Amount > 0 && BALANCE > 0) {
            if (0x7FFFFFFFL - BALANCE - Amount < 0)
                BALANCE = 0x7FFFFFFFL;
            else
                BALANCE = BALANCE + Amount;
        } else if (Amount < 0 && BALANCE < 0) {
            if ((int32_t)0x80000000L - BALANCE - Amount > 0)
                BALANCE = 0x80000000L;
            else
                BALANCE = BALANCE + Amount;
        } else
            BALANCE = BALANCE + Amount;
        if (Actor == PLAYER)
            DrawSignedInfoText((FormatScaledInteger(Temp, ActorBalances[PLAYER]), PStrCat(Temp, CODE_LITERAL(0x01E5)),
                                PStrCat(Temp, CurrencyTextPtr), Temp));
        if (Actor > PLAYER && Amount < 0) {
            switch (EconomyDifficulty) {
                case 1:
                    BALANCE = BALANCE - Amount / 6;
                    break;
                case 2:
                    BALANCE = BALANCE - Amount / 3;
                    break;
            }
        }
    }
}
#undef BALANCE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0466 */
/* the charge per interest period on Actor's loan */
#define UPDATE_LOAN_CHARGE(Actor) LoanCharges[Actor] = LoanBalances[Actor] / 24 * LoanChargeFactor / 50
void SetActorLoanBalance(int32_t Amount, uint8_t Actor)
{
    LoanBalances[Actor] = Amount;
    UPDATE_LOAN_CHARGE(Actor);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f04ce */
void NEAR AdjustActorLoanBalance(int32_t Amount, uint8_t Actor)
{
    LoanBalances[Actor] = LoanBalances[Actor] + Amount;
    if (LoanBalances[Actor] < 0)
        LoanBalances[Actor] = 0;
    UPDATE_LOAN_CHARGE(Actor);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f057a */
int32_t GetActorLoanBalance(uint8_t Actor)
{
    return LoanBalances[Actor];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f05a0 */
int32_t GetActorLoanInterestCharge(uint8_t Actor)
{
    return LoanCharges[Actor];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f05c6 */
void TryTakeActorLoan(int32_t Amount, uint8_t Actor)
{
    if (LoanLimit - Amount >= GetActorLoanBalance(Actor)) {
        AdjustActorBalance(Amount, Actor);
        AdjustActorLoanBalance(Amount, Actor);
    } else
        ActorLoanRequestFlags[Actor - 1] = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f061b */
void TryRepayActorLoan(int32_t Amount, uint8_t Actor)
{
    if (GetActorBalance(Actor) >= Amount && GetActorLoanBalance(Actor) > 0) {
        AdjustActorBalance(-Amount, Actor);
        AdjustActorLoanBalance(-Amount, Actor);
        ActorLoanRequestFlags[Actor - 1] = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0692 */
uint8_t ComputeCompositeSineWave(int32_t WaveInput)
{
    uint8_t Result;
    TReal PrimaryDivisor, SecondaryDivisor, InputValue;
    int32_t Rounded;
    long double FirstInput, SecondInput, FirstWave; /* intermediate results */
    REAL_STORE(InputValue, WaveInput);
    REAL_STORE(PrimaryDivisor, (int)PrimaryWaveDivisor);
    REAL_STORE(SecondaryDivisor, (int)SecondaryWaveDivisor);
    FirstInput = REAL_VALUE(InputValue);
    FirstWave = SysSin(FirstInput / REAL_VALUE(PrimaryDivisor)) * CODE_SINGLE(0x686, 90) + CODE_SINGLE(0x68A, 127);
    SecondInput = REAL_VALUE(InputValue);
    Rounded = ROUND(SysSin(SecondInput / REAL_VALUE(SecondaryDivisor)) * CODE_SINGLE(0x68E, 37) + FirstWave);
    Result = Rounded;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f075f */
void NEAR RandomizeSineWaveDivisors(void)
{
    PrimaryWaveDivisor = Random(2000) + 2000;
    SecondaryWaveDivisor = Random(200) + 300;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0780 */
void TransformStatisticsVector(void *Vector)
{
    TRegionStatisticsRow Transformed;
    uint16_t OutputIndex, InputIndex;
    int32_t RemainderCarry, Product;
    RemainderCarry = 0;
    Transformed.Total = 0;
    for (OutputIndex = 0; OutputIndex <= 9; OutputIndex++) {
        Transformed.Bands[OutputIndex] = 0;
        for (InputIndex = 0; InputIndex <= 9; InputIndex++) {
            Product = ((TRegionStatisticsRow *)Vector)->Bands[InputIndex] *
                      (int32_t)StatisticsWeights[OutputIndex][InputIndex];
            Transformed.Bands[OutputIndex] = Transformed.Bands[OutputIndex] + Product / StatisticsDivisor;
            RemainderCarry = RemainderCarry + Product % StatisticsDivisor;
            if (RemainderCarry >= StatisticsDivisor) {
                Transformed.Bands[OutputIndex]++;
                RemainderCarry = RemainderCarry - StatisticsDivisor;
            }
        }
        Transformed.Total = Transformed.Total + Transformed.Bands[OutputIndex];
    }
    RecordStore(&Transformed, Vector, sizeof Transformed);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f08b2 */
void NEAR AllocateGlobalStatisticsState(void)
{
    uint16_t Unused;
    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
    (void)Unused;
    *(void *NEAR *)&GlobalStatistics = GetMem(sizeof(TGlobalStatisticsView));
    With = GlobalStatistics;
    ClearRegionStatistics(&With->FirstBoard);
    ClearRegionStatistics(&With->SecondBoard);
    With->ClassNineOrTenRegionCount = 0;
    With->WaveValue = ComputeCompositeSineWave(0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0903 */
void NEAR FreeGlobalStatisticsState(void)
{
    FreeMem(GlobalStatisticsState, 0x19B);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0918 */
void NEAR AllocateActorStatusTable(void)
{
    int ActorIndex;
    TActorStatusTable *With; /* with ActorStatusPtr^ */
    ActorStatusPtr = GetMem(sizeof(TActorStatusTable));
    With = (TActorStatusTable *)ActorStatusPtr;
    for (ActorIndex = 1; ActorIndex <= 8; ActorIndex++) {
        With->UnusedActorValues[ActorIndex - 1] = 50;
        With->Ratings[ActorIndex - 1] = 50;
        With->AdvertisingLevels[ActorIndex - 1] = 7;
        With->ClassCapacityRatioScores[ActorIndex - 1] = 50;
        With->WeightedValueRatioAverages[ActorIndex - 1] = 50;
        With->ClassZeroValueTotals[ActorIndex - 1] = 0;
        With->ClassOneOrTwoValueTotals[ActorIndex - 1] = 0;
        /* inactive actors start with the bankruptcy event issued */
        With->BankruptcyEventIssued[ActorIndex - 1] = ActorCountBytes[1] < ActorIndex;
    }
    With->AdvertisingLevels[0] = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f09e1 */
void NEAR FreeActorStatusTable(void)
{
    FreeMem(ActorStatusPtr, sizeof(TActorStatusTable));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f09f6 */
/* the terrain heights of the cell's four neighbours, 0 past the map's edge */
#define READ_NEIGHBOUR_HEIGHTS                                                                                         \
    if (TileX >= 1)                                                                                                    \
        Up = TerrainHeightMap[TileX - 1][TileY];                                                                       \
    else                                                                                                               \
        Up = 0;                                                                                                        \
    if (TileY >= 1)                                                                                                    \
        Left = TerrainHeightMap[TileX][TileY - 1];                                                                     \
    else                                                                                                               \
        Left = 0;                                                                                                      \
    if (TileX <= LAST_MAP_TILE - 1)                                                                                    \
        Down = TerrainHeightMap[TileX + 1][TileY];                                                                     \
    else                                                                                                               \
        Down = 0;                                                                                                      \
    if (TileY <= LAST_MAP_TILE - 1)                                                                                    \
        Right = TerrainHeightMap[TileX][TileY + 1];                                                                    \
    else                                                                                                               \
        Right = 0
#define NEIGHBOUR_HEIGHT_SUM (Up + Right + Down + Left)
void UpdateCellRegionMembership(uint8_t TileX, uint8_t TileY)
{
    uint8_t Up, Right, Left, Down;
    TRegionState *Region;
    uint16_t RegionId;
    READ_NEIGHBOUR_HEIGHTS;
    if (NEIGHBOUR_HEIGHT_SUM == 0) {
        REGION_ID_CELL(TileX, TileY) = CreateRegion();
    } else {
        /* from here the four hold region ids */
        if (Up > 0)
            Up = (uint8_t)GetRegionIdAtCell(TileX - 1, TileY);
        if (Right > 0)
            Right = (uint8_t)GetRegionIdAtCell(TileX, TileY + 1);
        if (Left > 0)
            Left = (uint8_t)GetRegionIdAtCell(TileX, TileY - 1);
        if (Down > 0)
            Down = (uint8_t)GetRegionIdAtCell(TileX + 1, TileY);
        RegionId = MaxInt32(MaxInt32(MaxInt32((uint16_t)Up, (uint16_t)Down), (uint16_t)Right), (uint16_t)Left);
        if ((Up == 0 || Up == RegionId) && (Down == 0 || Down == RegionId) && (Right == 0 || Right == RegionId) &&
            (Left == 0 || Left == RegionId)) {
            Region = FindRegionById(RegionId);
            Region->LandTileCount++;
            REGION_ID_CELL(TileX, TileY) = RegionId;
        } else {
            REGION_ID_CELL(TileX, TileY) = MergeRegions(Up, Down);
            REGION_ID_CELL(TileX, TileY) =
                MergeRegions(GetRegionIdAtCell(TileX, TileY), GetRegionIdAtCell(TileX, TileY - 1));
            REGION_ID_CELL(TileX, TileY) =
                MergeRegions(GetRegionIdAtCell(TileX, TileY), GetRegionIdAtCell(TileX, TileY + 1));
            FindRegionById(GetRegionIdAtCell(TileX, TileY))->LandTileCount++;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0d00 */
void RemoveCellFromRegion(uint8_t TileX, uint8_t TileY)
{
    uint8_t Up, Right, Left, Down;
    TRegionState *Region;
    uint16_t RegionId;
    READ_NEIGHBOUR_HEIGHTS;
    RegionId = GetRegionIdAtCell(TileX, TileY);
    if (RegionId != 0) {
        Region = FindRegionById(RegionId);
        if (NEIGHBOUR_HEIGHT_SUM == 0 && Region->LandTileCount <= 1) {
            RemoveRegionAndCompactIds(RegionId);
            REGION_ID_CELL(TileX, TileY) = 0;
        } else {
            Region->LandTileCount--;
            if (TileX % 2 == 0) {
                if (TileX < LAST_MAP_TILE && TerrainHeightMap[TileX + 1][TileY] == 0)
                    REGION_ID_CELL(TileX, TileY) = 0;
            } else if (TerrainHeightMap[TileX - 1][TileY] == 0)
                REGION_ID_CELL(TileX, TileY) = 0;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0eda */
void NEAR AddTileToRegionStatistics(uint8_t TileX, uint8_t TileY, uint8_t Kind)
{
    TRegionState *Region;
    uint8_t Owner;
    uint16_t RegionId;
    Owner = TileOwnerIdMap[TileX][TileY];
    (void)Owner; /* Delphi stores it and never reads it */
    RegionId = GetRegionIdAtCell(TileX, TileY);
    if (RegionId != 0) {
        Region = FindRegionById(GetRegionIdAtCell(TileX, TileY));
        switch (PlacementRules[Kind].ClassID) {
            case 6:
                Region->PalmAndFootprintCount = Region->PalmAndFootprintCount + (int32_t)Footprints[Kind].VariantSpan;
                break;
            default:
                Region->SecondaryRegionCount = Region->SecondaryRegionCount + (int32_t)Footprints[Kind].VariantSpan;
                break;
        }
        switch ((ClassCategories + 1)[(int)PlacementRules[Kind].ClassID]) {
            case 0:
                AddFirstRegionChild(TileX, TileY, Kind);
                {
                    TRegionState *With; /* with Region^ */
                    With = Region;
                    With->Boards[0].Total = With->Boards[0].Total + (int32_t)PlacementRules[Kind].Capacity;
                }
                {
                    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                    With = GlobalStatistics;
                    With->FirstBoard.Total = With->FirstBoard.Total + (int32_t)PlacementRules[Kind].Capacity;
                }
                break;
            case 1:
                AddSecondRegionChild(TileX, TileY, Kind);
                {
                    TRegionState *With; /* with Region^ */
                    With = Region;
                    With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                        (int32_t)PlacementRules[Kind].Capacity +
                        With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total;
                }
                {
                    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                    With = GlobalStatistics;
                    With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                        (int32_t)PlacementRules[Kind].Capacity +
                        With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total;
                }
                break;
            case 2:
                AddSecondRegionChild(TileX, TileY, Kind);
                {
                    TRegionState *With; /* with Region^ */
                    With = Region;
                    With->Boards[0].CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3] =
                        (int32_t)PlacementRules[Kind].Capacity +
                        With->Boards[0].CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3];
                }
                {
                    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                    With = GlobalStatistics;
                    With->FirstBoard.CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3] =
                        (int32_t)PlacementRules[Kind].Capacity +
                        With->FirstBoard.CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3];
                }
                break;
        }
        switch (PlacementRules[Kind].ClassID) {
            case 9: {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                Region->ClassNineOrTenTileCount++;
                With = GlobalStatistics;
                if (Region->ClassNineOrTenTileCount == 1)
                    With->ClassNineOrTenRegionCount++;
            } break;
            case 10: {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                Region->ClassNineOrTenTileCount++;
                With = GlobalStatistics;
                if (Region->ClassNineOrTenTileCount == 1)
                    With->ClassNineOrTenRegionCount++;
            } break;
        }
        ApplyTileCoarseMapEffect(TileX, TileY, Kind, 0);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f124e */
void NEAR SubtractTileFromRegionStatistics(uint8_t TileX, uint8_t TileY, uint8_t Kind)
{
    TRegionState *Region;
    uint8_t Owner;
    uint16_t RegionId;
    Owner = TileOwnerIdMap[TileX][TileY];
    (void)Owner; /* Delphi stores it and never reads it */
    RegionId = GetRegionIdAtCell(TileX, TileY);
    if (RegionId != 0) {
        Region = FindRegionById(GetRegionIdAtCell(TileX, TileY));
        switch (PlacementRules[Kind].ClassID) {
            case 6:
                Region->PalmAndFootprintCount = Region->PalmAndFootprintCount - (int32_t)Footprints[Kind].VariantSpan;
                break;
            default:
                Region->SecondaryRegionCount = Region->SecondaryRegionCount - (int32_t)Footprints[Kind].VariantSpan;
                break;
        }
        switch ((ClassCategories + 1)[(int)PlacementRules[Kind].ClassID]) {
            case 0:
                RemoveFirstRegionChildAtTile(TileX, TileY);
                {
                    TRegionState *With; /* with Region^ */
                    With = Region;
                    With->Boards[0].Total = With->Boards[0].Total - (int32_t)PlacementRules[Kind].Capacity;
                }
                {
                    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                    With = GlobalStatistics;
                    With->FirstBoard.Total = With->FirstBoard.Total - (int32_t)PlacementRules[Kind].Capacity;
                }
                break;
            case 1:
                RemoveSecondRegionChildAtTile(TileX, TileY);
                {
                    TRegionState *With; /* with Region^ */
                    With = Region;
                    With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                        With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total -
                        (int32_t)PlacementRules[Kind].Capacity;
                }
                {
                    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                    With = GlobalStatistics;
                    With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                        With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total -
                        (int32_t)PlacementRules[Kind].Capacity;
                }
                break;
            case 2:
                RemoveSecondRegionChildAtTile(TileX, TileY);
                {
                    TRegionState *With; /* with Region^ */
                    With = Region;
                    With->Boards[0].CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3] =
                        With->Boards[0].CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3] -
                        (int32_t)PlacementRules[Kind].Capacity;
                }
                {
                    TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                    With = GlobalStatistics;
                    With->FirstBoard.CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3] =
                        With->FirstBoard.CategoryValues[(int8_t)GetTileStatisticsCategory(Kind) - 3] -
                        (int32_t)PlacementRules[Kind].Capacity;
                }
                break;
        }
        switch (PlacementRules[Kind].ClassID) {
            case 9: {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                Region->ClassNineOrTenTileCount--;
                With = GlobalStatistics;
                if (Region->ClassNineOrTenTileCount == 0)
                    With->ClassNineOrTenRegionCount--;
            } break;
            case 10: {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                Region->ClassNineOrTenTileCount--;
                With = GlobalStatistics;
                if (Region->ClassNineOrTenTileCount == 0)
                    With->ClassNineOrTenRegionCount--;
            } break;
        }
        ApplyTileCoarseMapEffect(TileX, TileY, Kind, 1);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f15d9 */
void NEAR RegisterPendingPlacement(uint8_t TileX, uint8_t TileY, uint8_t TileKind, int8_t CategoryIndex)
{
    uint8_t Owner;
    Owner = TileOwnerIdMap[TileX][TileY];
    AddPlacementNode(TileX, TileY, TileKind, CategoryIndex);
    if (Owner >= 2 && Owner <= ActorCountBytes[1])
        ActorCategoryCapacities[Owner - 2][CategoryIndex] =
            ActorCategoryCapacities[Owner - 2][CategoryIndex] + PlacementRules[TileKind].Capacity;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1684 */
void NEAR RemoveTileRegionContributions(uint8_t TileX, uint8_t TileY, uint8_t TileKind)
{
    SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f169a */
TRegionChildNode *FindClassifiedNodeAtPoint(int TileY, int TileX)
{
    TRegionChildNode *Result, *Current;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    switch ((ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID]) {
        case 0:
            Current = FirstRegionChildHead;
            while (Current != 0 && Found == 0) {
                if (Current->X == Point.X && Current->Y == Point.Y) {
                    Result = Current;
                    Found = 1;
                } else
                    Current = Current->Next;
            }
            break;
        case 1:
        case 2:
            Current = SecondRegionChildHead;
            while (Current != 0 && Found == 0) {
                if (Current->X == Point.X && Current->Y == Point.Y) {
                    Result = Current;
                    Found = 1;
                } else
                    Current = Current->Next;
            }
            break;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f17a0 */
void QueryClassifiedNodeValues(int TileY, int TileX, uint8_t *ConditionValue, int32_t *TotalValue, int32_t *UnitValue,
                               int *CountOrPercent, uint8_t *DistanceValue, uint8_t *ValueScore)
{
    TFirstRegionChild *FirstChild;
    TSecondRegionChild *SecondChild;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    *CountOrPercent = 0;
    switch ((ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID]) {
        case 0:
            FirstChild = (TFirstRegionChild *)FirstRegionChildHead;
            while (FirstChild != 0 && Found == 0) {
                if (FirstChild->Node.X == Point.X && FirstChild->Node.Y == Point.Y) {
                    *ConditionValue = FirstChild->Node.Condition;
                    *TotalValue = FirstChild->Fee * (int32_t)FirstChild->ClassZeroCount;
                    *UnitValue = FirstChild->Fee;
                    *CountOrPercent = FirstChild->ClassZeroCount;
                    *DistanceValue = FirstChild->Node.DistanceLookupValue;
                    *ValueScore = FirstChild->ValueRatioScore;
                    Found = 1;
                }
                FirstChild = (TFirstRegionChild *)FirstChild->Node.Next;
            }
            break;
        case 1:
        case 2:
            SecondChild = (TSecondRegionChild *)SecondRegionChildHead;
            while (SecondChild != 0 && Found == 0) {
                if (SecondChild->Node.X == Point.X && SecondChild->Node.Y == Point.Y) {
                    *ConditionValue = SecondChild->Node.Condition;
                    *TotalValue = SecondChild->Price * (uint16_t)SecondChild->AllocatedPercent / 100;
                    *UnitValue = SecondChild->Price;
                    *CountOrPercent = SecondChild->AllocatedPercent;
                    *DistanceValue = SecondChild->Node.DistanceLookupValue;
                    Found = 1;
                }
                SecondChild = (TSecondRegionChild *)SecondChild->Node.Next;
            }
            break;
    }
    if (Found == 0) {
        *ConditionValue = 0;
        *TotalValue = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1995 */
TPlacementNode *FindPlacementContainingPoint(int TileY, int TileX)
{
    TPlacementNode *Result, *Current;
    int UnusedWords[2];
    uint8_t Found;
    const TPlacementNode *With; /* with Current^ */
    (void)UnusedWords;
    Result = 0;
    if (StructureTileKindMap[TileX][TileY] == CONSTRUCTION_SITE_TILE_KIND) {
        Found = 0;
        Current = PlacementHead;
        while (Current != 0 && Found == 0) {
            With = Current;
            if (With->CellX <= TileX && With->CellY <= TileY && Footprints[With->Kind].Width + With->CellX > TileX &&
                Footprints[With->Kind].Height + With->CellY > TileY) {
                Found = 1;
                Result = Current;
            }
            Current = Current->Next;
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1a66 */
void NEAR SetClassifiedNodeDistanceLookupAtPoint(int TileY, int TileX, uint8_t DistanceLookupValue)
{
    TRegionChildNode *FirstChild, *SecondChild;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    switch ((ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID]) {
        case 0:
            FirstChild = FirstRegionChildHead;
            while (FirstChild != 0 && Found == 0) {
                if (FirstChild->X == Point.X && FirstChild->Y == Point.Y) {
                    FirstChild->DistanceLookupValue = DistanceLookupValue;
                    Found = 1;
                }
                FirstChild = FirstChild->Next;
            }
            break;
        case 1:
        case 2:
            SecondChild = SecondRegionChildHead;
            while (SecondChild != 0 && Found == 0) {
                if (SecondChild->X == Point.X && SecondChild->Y == Point.Y) {
                    SecondChild->DistanceLookupValue = DistanceLookupValue;
                    Found = 1;
                }
                SecondChild = SecondChild->Next;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1b5e */
void NEAR InitializeConstructionFootprint(uint8_t Kind, int OriginY, int OriginX, uint8_t Actor, int8_t CategoryIndex)
{
    TRegionState *Region;
    uint8_t TileX, TileY, LastTileX, LastTileY;
    Region = FindRegionById(GetRegionIdAtCell(OriginX, OriginY));
    LastTileX = (uint8_t)(Footprints[Kind].Width + OriginX - 1);
    for (TileX = OriginX; TileX <= LastTileX; TileX++) {
        LastTileY = (uint8_t)(Footprints[Kind].Height + OriginY - 1);
        for (TileY = OriginY; TileY <= LastTileY; TileY++) {
            if (StructureTileKindMap[TileX][TileY] == 12) {
                Region->PalmAndFootprintCount--;
                ApplyTileCoarseMapEffect(TileX, TileY, 12, 1);
            }
            StructureTileKindMap[TileX][TileY] = 31;
            ApplyTileCoarseMapEffect(TileX, TileY, 31, 0);
            TileVisualVariantMap[TileX][TileY] = Random(Footprints[31].VariantCount);
            TileOwnerIdMap[TileX][TileY] = Actor;
        }
    }
    RedrawMapRect(OriginX, OriginY, Footprints[Kind].Width, Footprints[Kind].Height);
    RefreshOverviewChangedArea(OriginX, OriginY, Footprints[Kind].Width + OriginX - 1,
                               Footprints[Kind].Height + OriginY - 1, OverviewMapFormPtr);
    RegisterPendingPlacement(OriginX, OriginY, Kind, CategoryIndex);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1d21 */
void PlaceConstruction(int32_t Position, uint8_t Kind, uint8_t Actor, uint8_t CategoryIndex, int32_t Amount)
{
#define AT (*(TPoint *)&Position)
    if (Kind == PALM_TREE_TILE_KIND)
        PlacePalmTree(AT.Y, AT.X);
    else
        InitializeConstructionFootprint(Kind, AT.Y, AT.X, Actor, CategoryIndex);
#undef AT
    AdjustActorBalance(-Amount, Actor);
    if (Actor == 1) {
        AddFinanceAccountValue(ACCOUNT_INVESTMENTS, -BuildingPrices[Kind].BasePrice, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
        SpawnFloatingValueIndicator(Position, Amount);
    }
    /* exclusion code 1 also removes the choice after placement */
    if (PlacementRules[Kind].BuildChoiceExclusionCode == 1 && Actor == 1) {
        RemoveBuildMenuChoice(Kind, BuildMenuFormPtr);
        MainMenuItemIndex = 22;
        ToggleSelectedModeButton();
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1de9 */
void NEAR ApplyCompletedPlacementTiles(TObject Placement)
{
    uint8_t TileX, TileY, Variant, Unused[5];
    const TPlacementNode *With;
    uint8_t LastTileY, LastTileX;
    (void)Unused;
    With = (TPlacementNode *)Placement;
    if ((int)Footprints[With->Kind].VariantCount > 1) {
        switch (With->Kind) {
            case 12:
            case 0:
            case 21:
                Variant = (uint8_t)(Footprints[With->Kind].VariantSpan *
                                    (uint32_t)Random(Footprints[With->Kind].VariantCount));
                break;
            case 59:
                if (TerrainBaseKindMap[With->CellX][With->CellY] == 0)
                    Variant = 1;
                else
                    Variant = 0;
                break;
            default:
                Variant = 0;
                break;
        }
    } else
        Variant = 0;
    LastTileY = (uint8_t)(Footprints[With->Kind].Height + With->CellY - 1);
    for (TileY = With->CellY; TileY <= LastTileY; TileY++) {
        LastTileX = (uint8_t)(Footprints[With->Kind].Width + With->CellX - 1);
        for (TileX = With->CellX; TileX <= LastTileX; TileX++) {
            ApplyTileCoarseMapEffect(TileX, TileY, 31, 1);
            StructureTileKindMap[TileX][TileY] = With->Kind;
            TileVisualVariantMap[TileX][TileY] =
                (uint8_t)((uint16_t)(Variant + TileX - With->CellX) +
                          (uint16_t)Footprints[With->Kind].Width * (TileY - With->CellY));
        }
    }
    AddTileToRegionStatistics(With->CellX, With->CellY, With->Kind);
    RedrawMapRect(With->CellX, With->CellY, Footprints[With->Kind].Width, Footprints[With->Kind].Height);
    RefreshOverviewLayers1To4Area(With->CellX, With->CellY, Footprints[With->Kind].Width, Footprints[With->Kind].Height,
                                  OverviewMapFormPtr);
    RefreshMenu();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f203d */
#define OWNER_CAPACITY ActorCategoryCapacities[Owner - 2][(int8_t)With->CategoryIndex]
void CompleteTimedPlacement(TObject Placement)
{
    uint8_t Owner;
    const TPlacementNode *With; /* with Placement^ */
    ApplyCompletedPlacementTiles(Placement);
    With = Placement;
    Owner = TileOwnerIdMap[With->CellX][With->CellY];
    if (Owner >= 2 && Owner <= ActorCountBytes[1])
        OWNER_CAPACITY = OWNER_CAPACITY - (int32_t)PlacementRules[With->Kind].Capacity;
    RemoveConstructionSiteActorsInFootprint(With->CellY, With->CellX, With->Kind);
    switch (With->Kind) {
        case 111 ... 124:
            QueueBuildingSpecialEvent(POINT_BITS(With->CellX), With->Kind);
            break;
        default:
            if (IN_SET(Scenario11Objects, With->Kind)) {
                ActorStatusPtr->Ratings[Owner - 1] = MinInt32(100, ActorStatusPtr->Ratings[Owner - 1] + 30);
            }
            break;
    }
    RemovePlacementNode(Placement);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f2178 */
void NEAR RefreshRegionNodeDistanceLookupsAroundLine(int StartX, int StartY, int EndX, int EndY)
{
    int TileY, TileX;
    TRegionState *Region;
    int LastX, LastY;
    Region = FindRegionById(GetRegionIdAtCell(StartX, StartY));
    if (DragStartTerrainKind != WATER_TERRAIN && DragStartTerrainKind != 3)
        Region->SecondaryRegionCount =
            (uint16_t)(Region->SecondaryRegionCount + MaxInt32(__abs__(StartX - EndX), __abs__(StartY - EndY)) + 1);
    LastX = LAST_TILE_NEAR(StartX, EndX);
    for (TileX = FIRST_TILE_NEAR(StartX, EndX); TileX <= LastX; TileX++) {
        LastY = LAST_TILE_NEAR(StartY, EndY);
        for (TileY = FIRST_TILE_NEAR(StartY, EndY); TileY <= LastY; TileY++) {
            if (StructureTileKindMap[TileX][TileY] < 127 && TileVisualVariantMap[TileX][TileY] == 0)
                SetClassifiedNodeDistanceLookupAtPoint(
                    TileY, TileX,
                    (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
                        TileX, TileY, Footprints[StructureTileKindMap[TileX][TileY]].Width + TileX - 1,
                        Footprints[StructureTileKindMap[TileX][TileY]].Height + TileY - 1)]);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f2396 */
uint8_t TryPlaceConstructionLine(int StartY, int StartX, int EndY, int EndX, TPoint *LastPoint, uint8_t Actor)
{
    uint8_t Result, LastX, LastY;
    int32_t Cost, NewlyOwnedTileCount;
    Result = 0;
    if (IsValidPackedMapPoint(MAKE_LONG(StartX, StartY)) && IsValidPackedMapPoint(MAKE_LONG(EndX, EndY))) {
        if (Actor == 1 && LinePlacementCost * MaxInt32(MaxInt32(StartY, EndY) - MinInt32(StartY, EndY) + 1,
                                                       MaxInt32(StartX, EndX) - MinInt32(StartX, EndX) + 1) >
                              GetActorBalance(1)) {
            ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
            DragPreviewActiveFlag = 0;
        } else if (TryPlaceOwnedTileLine(Actor, (uint8_t)StartX, (uint8_t)StartY, (uint8_t)EndX, (uint8_t)EndY, &LastX,
                                         &LastY, &NewlyOwnedTileCount)) {
            Result = 1;
            RefreshNodeDistancesAroundLine(StartX, StartY, LastX, LastY);
            RefreshOverviewRouteArea(StartX, StartY, LastX, LastY, OverviewMapFormPtr);
            RedrawMapBetweenPoints(MinInt32(StartX, (uint16_t)LastX) - 1, MinInt32(StartY, (uint16_t)LastY) - 1,
                                   MaxInt32(StartX, (uint16_t)LastX) + 1, MaxInt32(StartY, (uint16_t)LastY) + 1);
            Cost = LinePlacementCost * NewlyOwnedTileCount;
            AdjustActorBalance(-Cost, Actor);
            if (Actor == 1) {
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -Cost, FinanceMenuFormPtr);
                RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
                SpawnFloatingValueIndicator(MAKE_LONG(EndX, EndY), Cost);
            }
        } else if (Actor == 1) {
            if (StructureTileKindMap[StartX][StartY] != 255 && StructureTileKindMap[StartX][StartY] != 11 &&
                StructureTileKindMap[StartX][StartY] != 52)
                ShowTileStatusMessage(StartY, StartX);
            else if (TerrainBaseKindMap[StartX][StartY] >= FIRST_RIVER_BRIDGE_TERRAIN &&
                     TerrainBaseKindMap[StartX][StartY] <= LAST_RIVER_TERRAIN &&
                     !IN_SET(RestrictedLineTerrainKinds, TerrainBaseKindMap[StartX][StartY]))
                ShowStatusMessage(STATUS_BRIDGE_NOT_POSSIBLE);
        }
        LastPoint->X = LastX;
        LastPoint->Y = LastY;
    } else
        DragPreviewActiveFlag = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f267e */
void NEAR ClearStoredNodeTouristTiles(uint16_t TileY, uint16_t TileX)
{
    const TTouristTileStorageView *Current;
    uint8_t TileIndex;
    const TTouristTileStorageView *With; /* with Current^ */
    uint8_t LastTile;
    switch (PlacementRules[StructureTileKindMap[TileX][TileY]].ClassID) {
        case 0:
        case 1:
            Current = FirstRegionChildHeadOffset;
            while (Current != 0) {
                With = Current;
                if (With->AnchorTileX == TileX && With->AnchorTileY == TileY) {
                    LastTile = With->TileCount;
                    for (TileIndex = 1; TileIndex <= LastTile; TileIndex++) {
                        ClearTouristTileAtPosition(With->TilePositions[TileIndex]);
                    }
                    Current = 0;
                } else
                    Current = Current->Next;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f273a */
void NEAR RemoveLinkedActorsForSelectedKinds(uint16_t TileY, uint16_t TileX)
{
    switch (StructureTileKindMap[TileX][TileY]) {
        case 26:
        case 10:
        case 27:
        case 109:
            RemoveOriginLinkedActors(TileY, TileX);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f276f */
#define BRIDGE_COST_OFFSET (-28) /* DemolishTileOrBuilding's BridgeCost */
#define BRIDGE_COST ENCLOSING_VALUE(int32_t, Enclosing, BRIDGE_COST_OFFSET)
#define EMPTY_CELL 255
void NEAR ClearDemolitionSegmentTile(uint16_t TileY, uint16_t TileX, uint16_t Enclosing)
{
    ClearTileActorsAndSpawnDemolition(TileY, TileX);
    BRIDGE_COST = BRIDGE_COST + DemolitionCostPerTile;
    StructureTileKindMap[TileX][TileY] = EMPTY_CELL;
    TileVisualVariantMap[TileX][TileY] = 0;
    TerrainBaseKindMap[TileX][TileY] = WATER_TERRAIN;
    TileOwnerIdMap[TileX][TileY] = 0;
    TileRatingMap[TileX][TileY] = 0;
    ClearToolPreviewActorSlots(TileY, TileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f280b */
#define AT (*(TPoint *)&Position)
#define DEMOLITION_COST_DIVISOR 20
#define REPORT(Status)                                                                                                 \
    if (Actor == 1)                                                                                                    \
    ShowStatusMessage(Status)
#define IS_FOREIGN (Actor != 0 && TileOwnerIdMap[AT.X][AT.Y] != Actor)
#define CLEAR_TILE(X, Y)                                                                                               \
    StructureTileKindMap[X][Y] = EMPTY_CELL;                                                                           \
    TileVisualVariantMap[X][Y] = 0;                                                                                    \
    RefreshTerrainTile((uint8_t)(X), (uint8_t)(Y));                                                                    \
    TileOwnerIdMap[X][Y] = 0;                                                                                          \
    TileRatingMap[X][Y] = 0
#define BOOK_COST(Cost)                                                                                                \
    AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -(Cost), FinanceMenuFormPtr);                                          \
    RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr)
#define TERRAIN_AT(X, Y) TerrainBaseKindMap[X][Y]
#define CLEAR_BRIDGE_WHILE(Then)                                                                                       \
    while (TERRAIN_AT(Scan.X, Scan.Y) >= FIRST_BRIDGE_SPAN_TERRAIN &&                                                  \
           TERRAIN_AT(Scan.X, Scan.Y) <= LAST_BRIDGE_SPAN_TERRAIN) {                                                   \
        ClearDemolitionSegmentTile(Scan.Y, Scan.X, ENCLOSING_FRAME);                                                   \
        Then;                                                                                                          \
    }
#define BEFORE_BRIDGE(Axis) (int)(MinInt32(First.Axis, Scan.Axis) - 1)
#define BEYOND_BRIDGE(Axis) (int)(MaxInt32(First.Axis, Scan.Axis) + 1)
#define LAST_X(Kind, X) (Footprints[Kind].Width + (X) - 1)
#define LAST_Y(Kind, Y) (Footprints[Kind].Height + (Y) - 1)
void DemolishTileOrBuilding(int32_t Position, uint8_t Actor)
{
    uint8_t Kind, TileX, TileY;
    int32_t Cost;
    TPoint Origin, Scan, First;
    TPlacementNode *Node;
    int32_t BridgeCost; /* of every tile, but never charged */
    union {
        TPlacementNode *With; /* with Node^ */
        struct {
            uint8_t Unused[2], Y, X;
        } LastTile;
    } U;
    int LastScanX, LastScanY;
    if (IsValidPackedMapPoint(Position) == 0) {
        REPORT(STATUS_NOT_POSSIBLE);
        return;
    }
    Kind = StructureTileKindMap[AT.X][AT.Y];
    if (!IN_SET(TerrainDisplayStructureKinds, Kind)) {
        if (IS_FOREIGN) {
            REPORT(STATUS_NOT_YOUR_PROPERTY);
        } else if (Kind != CONSTRUCTION_SITE) {
            if (IN_SET(RevenueRateCappedBuildingKinds, Kind)) {
                REPORT(STATUS_SPECTATORS_PROTEST);
            } else {
                Cost = BuildingPrices[Kind].BasePrice / DEMOLITION_COST_DIVISOR;
                if (GetActorBalance(Actor) < Cost && Actor == 1)
                    ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
                else {
                    AdjustActorBalance(-Cost, Actor);
                    if (Actor == 1) {
                        BOOK_COST(Cost);
                    }
                    NormalizeMapPoint(Position, &Origin);
                    if (Actor == 1)
                        SpawnFloatingValueIndicator(POINT_BITS(Origin), Cost);
                    ClearStoredNodeTouristTiles(Origin.Y, Origin.X);
                    RemoveLinkedActorsForSelectedKinds(Origin.Y, Origin.X);
                    ClearTileActorsAndSpawnDemolition(Origin.Y, Origin.X);
                    RemoveTileRegionContributions((uint8_t)Origin.X, (uint8_t)Origin.Y, Kind);
                    U.LastTile.X = LAST_X(Kind, Origin.X);
                    for (TileX = (uint8_t)Origin.X; TileX <= U.LastTile.X; TileX++) {
                        U.LastTile.Y = LAST_Y(Kind, Origin.Y);
                        for (TileY = (uint8_t)Origin.Y; TileY <= U.LastTile.Y; TileY++) {
                            CLEAR_TILE(TileX, TileY);
                        }
                    }
                    RedrawMapRect(Origin.X, Origin.Y, Footprints[Kind].Width, Footprints[Kind].Height);
                    RefreshOverviewPlacementArea(Origin.X, Origin.Y, LAST_X(Kind, Origin.X), LAST_Y(Kind, Origin.Y),
                                                 OverviewMapFormPtr);
                    ClearToolPreviewActorSlots(Origin.Y, Origin.X);
                }
            }
        } else {
            Node = FindPlacementContainingPoint(AT.Y, AT.X);
            U.With = Node;
            LastScanX = LAST_X(U.With->Kind, U.With->CellX);
            for (Scan.X = U.With->CellX; Scan.X <= LastScanX; Scan.X++) {
                LastScanY = LAST_Y(U.With->Kind, U.With->CellY);
                for (Scan.Y = U.With->CellY; Scan.Y <= LastScanY; Scan.Y++) {
                    ClearTileActorsAndSpawnDemolition(Scan.Y, Scan.X);
                    CLEAR_TILE(Scan.X, Scan.Y);
                    ClearToolPreviewActorSlots(Scan.Y, Scan.X);
                }
            }
            Cost = -BuildingPrices[U.With->Kind].BasePrice * (int)U.With->TicksRemaining /
                   PlacementRules[U.With->Kind].InitialCountdown;
            AdjustActorBalance(-Cost, Actor);
            if (Actor == 1) {
                BOOK_COST(Cost);
                SpawnFloatingValueIndicator(MAKE_LONG(U.With->CellX, U.With->CellY), Cost);
            }
            RedrawMapBetweenPoints(U.With->CellX, U.With->CellY, LAST_X(U.With->Kind, U.With->CellX),
                                   LAST_Y(U.With->Kind, U.With->CellY));
            RefreshOverviewPlacementArea(U.With->CellX, U.With->CellY, LAST_X(U.With->Kind, U.With->CellX),
                                         LAST_Y(U.With->Kind, U.With->CellY), OverviewMapFormPtr);
            RemovePlacementNode(Node);
        }
    } else if (TERRAIN_AT(AT.X, AT.Y) >= FIRST_ROAD_TERRAIN && TERRAIN_AT(AT.X, AT.Y) <= LAST_RIVER_BRIDGE_TERRAIN) {
        if (IS_FOREIGN) {
            REPORT(STATUS_NOT_YOUR_PROPERTY);
        } else if (GetActorBalance(Actor) < DemolitionCostPerTile && Actor == 1)
            ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
        else {
            AdjustActorBalance(-DemolitionCostPerTile, Actor);
            ClearTileActorsAndSpawnDemolition(AT.Y, AT.X);
            if (Actor == 1) {
                BOOK_COST(DemolitionCostPerTile);
                SpawnFloatingValueIndicator(Position, DemolitionCostPerTile);
            }
            TileOwnerIdMap[AT.X][AT.Y] = 0;
            if (TERRAIN_AT(AT.X, AT.Y) >= FIRST_RIVER_BRIDGE_TERRAIN &&
                TERRAIN_AT(AT.X, AT.Y) <= LAST_RIVER_BRIDGE_TERRAIN) {
                StructureTileKindMap[AT.X][AT.Y] = EMPTY_CELL;
                /* the river without the bridge */
                switch (TERRAIN_AT(AT.X, AT.Y) - FIRST_RIVER_BRIDGE_TERRAIN) {
                    case 0:
                        TERRAIN_AT(AT.X, AT.Y) = 59;
                        break;
                    case 1:
                        TERRAIN_AT(AT.X, AT.Y) = 61;
                        break;
                    case 2:
                        TERRAIN_AT(AT.X, AT.Y) = 60;
                        break;
                    case 3:
                        TERRAIN_AT(AT.X, AT.Y) = 62;
                        break;
                }
            } else
                RefreshTerrainTile((uint8_t)AT.X, (uint8_t)AT.Y);
            RefreshAdjacentConstructionTiles(AT.X, AT.Y);
            RedrawMapBetweenPoints(AT.X - 1, AT.Y - 1, AT.X + 1, AT.Y + 1);
            RefreshOverviewRemovalArea(AT.X - 1, AT.Y - 1, AT.X + 1, AT.Y + 1, OverviewMapFormPtr);
            ClearToolPreviewActorSlots(AT.Y, AT.X);
        }
    } else if (TERRAIN_AT(AT.X, AT.Y) >= FIRST_BRIDGE_SPAN_TERRAIN &&
               TERRAIN_AT(AT.X, AT.Y) <= LAST_BRIDGE_SPAN_TERRAIN) {
        if (IS_FOREIGN) {
            REPORT(STATUS_NOT_YOUR_PROPERTY);
        } else {
            BridgeCost = 0;
            (void)BridgeCost;
            Scan = AT;
            First = AT;
            switch (TileVisualVariantMap[AT.X][AT.Y]) {
                case 2:
                case 4:
                    Scan.X--;
                    CLEAR_BRIDGE_WHILE(First = Scan; Scan.X--)
                    break;
                case 3:
                case 5:
                    Scan.Y++;
                    CLEAR_BRIDGE_WHILE(First = Scan; Scan.Y++)
                    break;
            }
            Scan = AT;
            switch (TileVisualVariantMap[AT.X][AT.Y]) {
                case 0:
                case 4:
                    Scan.X++;
                    CLEAR_BRIDGE_WHILE(Scan.X++)
                    Scan.X--;
                    break;
                case 1:
                case 5:
                    Scan.Y--;
                    CLEAR_BRIDGE_WHILE(Scan.Y--)
                    Scan.Y++;
                    break;
            }
            ClearDemolitionSegmentTile(AT.Y, AT.X, ENCLOSING_FRAME);
            RefreshAdjacentConstructionTiles(First.X, First.Y);
            RefreshAdjacentConstructionTiles(Scan.X, Scan.Y);
            RedrawMapBetweenPoints(BEFORE_BRIDGE(X), BEFORE_BRIDGE(Y), BEYOND_BRIDGE(X), BEYOND_BRIDGE(Y));
            RefreshOverviewRemovalArea(BEFORE_BRIDGE(X), BEFORE_BRIDGE(Y), BEYOND_BRIDGE(X), BEYOND_BRIDGE(Y),
                                       OverviewMapFormPtr);
        }
    } else
        REPORT(STATUS_NOT_POSSIBLE);
}
#undef AT
#undef REPORT
#undef TERRAIN_AT
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f3271 */
void InitializeFinanceAndRegionState(void)
{
    uint16_t ActorIndex;
    for (ActorIndex = 2; ActorIndex <= 8; ActorIndex++) {
        ActorBalances[ActorIndex] = InitialFunds;
        SetActorLoanBalance(InitialFunds, ActorIndex);
    }
    switch (EconomyDifficulty) {
        case 0:
            LoanLimit = LoanLimit * 2;
            InitialFunds = LoanLimit / 2;
            GameFeatureFlags[5] = 0;
            PlayerRatingPenaltyFlag = 1;
            break;
        case 1:
            LoanLimit = LoanLimit; /* as in the original */
            InitialFunds = LoanLimit / 2;
            GameFeatureFlags[5] = 1;
            PlayerRatingPenaltyFlag = 0;
            break;
        case 2:
            LoanLimit = LoanLimit / 2;
            InitialFunds = LoanLimit / 2;
            GameFeatureFlags[5] = 1;
            PlayerRatingPenaltyFlag = 0;
            break;
    }
    ActorBalances[1] = InitialFunds;
    SetActorLoanBalance(InitialFunds, 1);
    for (ActorIndex = 1; ActorIndex <= 8; ActorIndex++) {
        SetActorClassZeroCount(0, ActorIndex);
        ActorLoanRequestFlags[ActorIndex - 1] = 0;
    }
    RandomizeSineWaveDivisors();
    ResetPlacementList();
    ResetFirstRegionChildList();
    ResetSecondRegionChildList();
    InitializeRegionList();
    AllocateGlobalStatisticsState();
    AllocateActorStatusTable();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f33c6 */
void ReleaseRegionAndActorState(void)
{
    FreeActorStatusTable();
    FreeGlobalStatisticsState();
    FreeRegionList();
    FreePlacementList();
    FreeFirstRegionChildList();
    FreeSecondRegionChildList();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f33e5 */
void WriteFinanceAndStatisticsState(void *StateFile)
{
    BlockWrite(StateFile, GlobalStatistics, sizeof(TGlobalStatisticsView), 0);
    BlockWrite(StateFile, ActorStatusPtr, sizeof(TActorStatusTable), 0);
    BlockWrite(StateFile, ActorLoanRequestFlags, 8, 0);
    BlockWrite(StateFile, &ActorBalances[1], 32, 0);
    BlockWrite(StateFile, &LoanBalances[1], 32, 0);
    BlockWrite(StateFile, &LoanCharges[1], 32, 0);
    BlockWrite(StateFile, &ClassZeroCounts[1], 32, 0);
    BlockWrite(StateFile, &PrimaryWaveDivisor, 2, 0);
    BlockWrite(StateFile, &SecondaryWaveDivisor, 2, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f34ad */
void ReadFinanceAndStatisticsState(void *StateFile)
{
    BlockRead(StateFile, GlobalStatistics, sizeof(TGlobalStatisticsView), 0);
    BlockRead(StateFile, ActorStatusPtr, sizeof(TActorStatusTable), 0);
    BlockRead(StateFile, ActorLoanRequestFlags, 8, 0);
    BlockRead(StateFile, &ActorBalances[1], 32, 0);
    BlockRead(StateFile, &LoanBalances[1], 32, 0);
    BlockRead(StateFile, &LoanCharges[1], 32, 0);
    BlockRead(StateFile, &ClassZeroCounts[1], 32, 0);
    BlockRead(StateFile, &PrimaryWaveDivisor, 2, 0);
    BlockRead(StateFile, &SecondaryWaveDivisor, 2, 0);
}
#endif
