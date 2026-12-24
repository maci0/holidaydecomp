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
#define LAST_TILE_NEAR(Start, End)                                                                                     \
    (int)MaxInt32(MinInt32(250, LONG_DIFFERENCE(1, LONG_SUM(5, MaxInt32(Start, End)))), 0)
#define FIRST_TILE_NEAR(Start, End)                                                                                    \
    (int)MinInt32(MaxInt32(0, LONG_DIFFERENCE(4, LONG_SUM(1, LONG_DIFFERENCE(5, MinInt32(Start, End))))), 250)

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0002 */
/* FRAME 12 */
void TriggerPhaseScheduledNodeEvents(int FramePhase)
{
    TFirstRegionChild *FirstChild;
    TSecondRegionChild *SecondChild;
    FirstChild = (TFirstRegionChild *)FirstRegionChildHead;
    while (FirstChild != 0) {
        const TFirstRegionChild *With; /* with FirstChild^ */
        With = FirstChild;
        if (LONG_EQUAL(LONG_SUM((int32_t)(int)With->Node.Y, (int32_t)(int)With->Node.X) % 30, (int32_t)FramePhase))
            if (LONG_LESS(LONG_QUOTIENT((int32_t)PlacementRules[With->Node.StructureKind].Capacity,
                                        LONG_PRODUCT(100, (int32_t)With->ClassZeroCount)),
                          Random(100)))
                SpawnActorsForTileKind(POINT_BITS(With->Node.X));
        FirstChild = (TFirstRegionChild *)FirstChild->Node.Next;
    }
    SecondChild = (TSecondRegionChild *)SecondRegionChildHead;
    while (SecondChild != 0) {
        const TSecondRegionChild *With; /* with SecondChild^ */
        With = SecondChild;
        if (LONG_EQUAL(LONG_PRODUCT((int32_t)(int)With->Node.Y, (int32_t)(int)With->Node.X) % 30, (int32_t)FramePhase))
            if (WORD_RIGHT_FIRST(_DX, With->AllocatedPercent, >, Random(100)))
                SpawnActorsForTileKind(POINT_BITS(With->Node.X));
        SecondChild = (TSecondRegionChild *)SecondChild->Node.Next;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f014c */
int32_t GetActorClassZeroCount(uint8_t Actor)
{
    int32_t Result;
    Result = ClassZeroCounts[Actor];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0172 */
/* DI UNSAVED */
void SetActorClassZeroCount(int32_t Count, uint8_t Actor)
{
    _CX = LOW_WORD(Count);
    _BX = HIGH_WORD(Count);
    _DI = (uint16_t)Actor << 2;
    *(uint16_t NEAR *)((uint8_t NEAR *)ClassZeroCounts + _DI) = _CX;
    *(uint16_t NEAR *)((uint8_t NEAR *)ClassZeroCounts + 2 + _DI) = _BX;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0191 */
/* FRAME 4 */
int32_t GetActorBalance(uint8_t Actor)
{
    int32_t Result;
    if (EndingFinanceColorState[0] == 0) {
        if (Actor >= 1 && Actor <= ActorCountBytes[1]) /* [LastConfiguredActorIndex] */
            Result = ActorBalances[Actor];
        else
            Result = 100000000L;
    } else
        Result = 100000000L;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f01e7 */
#define BALANCE ActorBalances[Actor]
/* FRAME 256 */
/* IF CHAIN */
void AdjustActorBalance(int32_t Amount, uint8_t Actor)
{
    uint8_t Temp[256];
    if (EndingFinanceColorState[0] == 0 && Actor >= 1 && Actor <= ActorCountBytes[1]) {
        if (Amount > 0 && BALANCE > 0) {
            if (LONG_DIFFERENCE(BALANCE, 0x7FFFFFFFL) - Amount < 0)
                BALANCE = 0x7FFFFFFFL;
            else
                LONG_STORE(BALANCE + Amount, &BALANCE);
        } else if (Amount < 0 && BALANCE < 0) {
            if (LONG_DIFFERENCE(BALANCE, (int32_t)0x80000000L) - Amount > 0)
                BALANCE = 0x80000000L;
            else
                LONG_STORE(BALANCE + Amount, &BALANCE);
        } else
            LONG_STORE(BALANCE + Amount, &BALANCE);
        if (Actor == PLAYER)
            DrawSignedInfoText((FormatScaledInteger(Temp, ActorBalances[PLAYER]), PStrCat(Temp, CODE_LITERAL(0x01E5)),
                                PStrCat(Temp, CurrencyTextPtr), Temp));
        if (Actor > PLAYER && Amount < 0) {
            _AX = EconomyDifficulty;
            if (_AX == 1)
                LONG_STORE(LONG_DIFFERENCE(Amount / 6, BALANCE), &BALANCE);
            else if (_AX == 2)
                LONG_STORE(LONG_DIFFERENCE(Amount / 3, BALANCE), &BALANCE);
        }
    }
}
#undef BALANCE
#endif
#pragma option -O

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
    int32_t Result;
    Result = LoanBalances[Actor];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f05a0 */
int32_t GetActorLoanInterestCharge(uint8_t Actor)
{
    int32_t Result;
    Result = LoanCharges[Actor];
    return Result;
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0692 */
/* FRAME 54 */
uint8_t ComputeCompositeSineWave(int32_t WaveInput)
{
    struct {
        long double FirstWave, SecondInput, FirstInput; /* intermediate results */
        int32_t Rounded;
        TReal InputValue, SecondaryDivisor, PrimaryDivisor;
        uint8_t Unused, Result;
    } L;
    REAL_STORE(L.InputValue, WaveInput);
    REAL_STORE(L.PrimaryDivisor, (int)PrimaryWaveDivisor);
    REAL_STORE(L.SecondaryDivisor, (int)SecondaryWaveDivisor);
    L.FirstInput = REAL_VALUE(L.InputValue);
    L.FirstWave =
        SysSin(L.FirstInput / REAL_VALUE(L.PrimaryDivisor)) * CODE_SINGLE(0x686, 90) + CODE_SINGLE(0x68A, 127);
    L.SecondInput = REAL_VALUE(L.InputValue);
    L.Rounded = ROUND(SysSin(L.SecondInput / REAL_VALUE(L.SecondaryDivisor)) * CODE_SINGLE(0x68E, 37) + L.FirstWave);
    L.Result = L.Rounded;
    return L.Result;
}
#endif
#pragma option -O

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
/* FRAME 56 */
void TransformStatisticsVector(void *Vector)
{
    struct {
        int32_t Product, RemainderCarry;
        uint16_t InputIndex, OutputIndex;
        TRegionStatisticsRow Transformed;
    } L; /* the first field is the lowest */
    L.RemainderCarry = 0;
    L.Transformed.Total = 0;
    for (L.OutputIndex = 0;; L.OutputIndex++) {
        L.Transformed.Bands[L.OutputIndex] = 0;
        for (L.InputIndex = 0;; L.InputIndex++) {
            L.Product = LONG_PRODUCT((int32_t)FAR_CELL(int, StatisticsWeights, L.OutputIndex, L.InputIndex, _DX),
                                     ((TRegionStatisticsRow *)Vector)->Bands[L.InputIndex]);
            L.Transformed.Bands[L.OutputIndex] =
                LONG_SUM(LONG_QUOTIENT(StatisticsDivisor, L.Product), L.Transformed.Bands[L.OutputIndex]);
            L.RemainderCarry = LONG_SUM(L.Product % StatisticsDivisor, L.RemainderCarry);
            if (L.RemainderCarry >= StatisticsDivisor) {
                L.Transformed.Bands[L.OutputIndex]++;
                L.RemainderCarry = LONG_DIFFERENCE(StatisticsDivisor, L.RemainderCarry);
            }
            if (L.InputIndex == 9)
                break;
        }
        L.Transformed.Total = L.Transformed.Total + L.Transformed.Bands[L.OutputIndex];
        if (L.OutputIndex == 9)
            break;
    }
    RecordStore(&L.Transformed, Vector, sizeof L.Transformed);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f08b2 */
/* FRAME 6 */
void NEAR AllocateGlobalStatisticsState(void)
{
    struct {
        TGlobalStatisticsView *With; /* with GlobalStatistics^ */
        uint16_t Unused;
    } L;
    *(void *NEAR *)&GlobalStatistics = GetMem(sizeof(TGlobalStatisticsView));
    L.With = GlobalStatistics;
    ClearRegionStatistics(&L.With->FirstBoard);
    ClearRegionStatistics(&L.With->SecondBoard);
    L.With->ClassNineOrTenRegionCount = 0;
    L.With->WaveValue = ComputeCompositeSineWave(0);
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
/* FRAME 6 */
void NEAR AllocateActorStatusTable(void)
{
    struct {
        TActorStatusTable *With; /* with ActorStatusPtr^ */
        int ActorIndex;
    } L;
    ActorStatusPtr = GetMem(sizeof(TActorStatusTable));
    L.With = (TActorStatusTable *)ActorStatusPtr;
    for (L.ActorIndex = 1;; L.ActorIndex++) {
        (L.With->UnusedActorValues - 1)[L.ActorIndex] = 50;
        (L.With->Ratings - 1)[L.ActorIndex] = 50;
        (L.With->AdvertisingLevels - 1)[L.ActorIndex] = 7;
        (L.With->ClassCapacityRatioScores - 1)[L.ActorIndex] = 50;
        (L.With->WeightedValueRatioAverages - 1)[L.ActorIndex] = 50;
        (L.With->ClassZeroValueTotals - 1)[L.ActorIndex] = 0;
        (L.With->ClassOneOrTwoValueTotals - 1)[L.ActorIndex] = 0;
        /* inactive actors start with the bankruptcy event issued */
        _DL = ActorCountBytes[1] < L.ActorIndex;
        (L.With->BankruptcyEventIssued - 1)[L.ActorIndex] = _DL;
        if (L.ActorIndex == 8)
            break;
    }
    L.With->AdvertisingLevels[0] = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f09e1 */
void NEAR FreeActorStatusTable(void)
{
    FreeMem(*(TObject NEAR *)&ActorStatusPtr, sizeof(TActorStatusTable));
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f09f6 */
/* FRAME 10 */
/* the terrain heights of the cell's four neighbours, 0 past the map's edge */
#define READ_NEIGHBOUR_HEIGHTS                                                                                         \
    if (TileX >= 1)                                                                                                    \
        Up = MAP_CELL(TerrainHeightMap, TileX - 1, TileY);                                                             \
    else                                                                                                               \
        Up = 0;                                                                                                        \
    if (TileY >= 1)                                                                                                    \
        Left = MAP_CELL(TerrainHeightMap, TileX, TileY - 1);                                                           \
    else                                                                                                               \
        Left = 0;                                                                                                      \
    if (TileX <= LAST_MAP_TILE - 1)                                                                                    \
        Down = MAP_CELL(TerrainHeightMap, TileX + 1, TileY);                                                           \
    else                                                                                                               \
        Down = 0;                                                                                                      \
    if (TileY <= LAST_MAP_TILE - 1)                                                                                    \
        Right = MAP_CELL(TerrainHeightMap, TileX, TileY + 1);                                                          \
    else                                                                                                               \
        Right = 0
#define NEIGHBOUR_HEIGHT_SUM (_SI = Left, _CX = Down, _DX = Right, Up + _DX + _CX + _SI)
void UpdateCellRegionMembership(uint8_t TileX, uint8_t TileY)
{
    uint8_t Up, Right, Left, Down;
    TRegionState *Region;
    uint16_t RegionId;
    READ_NEIGHBOUR_HEIGHTS;
    if (NEIGHBOUR_HEIGHT_SUM == 0) {
        _CX = CreateRegion();
        REGION_ID_CELL(TileX, TileY) = _CX;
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
            _CX = RegionId;
            REGION_ID_CELL(TileX, TileY) = _CX;
        } else {
            _CX = MergeRegions(Up, Down);
            REGION_ID_CELL(TileX, TileY) = _CX;
            _CX = MergeRegions(GetRegionIdAtCell(TileX, TileY), GetRegionIdAtCell(TileX, TileY - 1));
            REGION_ID_CELL(TileX, TileY) = _CX;
            _CX = MergeRegions(GetRegionIdAtCell(TileX, TileY), GetRegionIdAtCell(TileX, TileY + 1));
            REGION_ID_CELL(TileX, TileY) = _CX;
            FindRegionById(GetRegionIdAtCell(TileX, TileY))->LandTileCount++;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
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
                if (TileX < LAST_MAP_TILE && MAP_CELL(TerrainHeightMap, TileX + 1, TileY) == 0)
                    REGION_ID_CELL(TileX, TileY) = 0;
            } else if (MAP_CELL(TerrainHeightMap, TileX - 1, TileY) == 0)
                REGION_ID_CELL(TileX, TileY) = 0;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0eda */
/* FRAME 12 */
/* IF CHAIN */
void NEAR AddTileToRegionStatistics(uint8_t TileX, uint8_t TileY, uint8_t Kind)
{
    TRegionState *Region;
    uint8_t Owner;
    uint16_t RegionId;
    Owner = MAP_CELL(TileOwnerIdMap, TileX, TileY);
    (void)Owner; /* Delphi stores it and never reads it */
    RegionId = GetRegionIdAtCell(TileX, TileY);
    if (RegionId != 0) {
        Region = FindRegionById(GetRegionIdAtCell(TileX, TileY));
        _AX = PlacementRules[Kind].ClassID;
        if (_AX == 6)
            Region->PalmAndFootprintCount =
                LONG_SUM((int32_t)Footprints[Kind].VariantSpan, Region->PalmAndFootprintCount);
        else
            Region->SecondaryRegionCount =
                LONG_SUM((int32_t)Footprints[Kind].VariantSpan, Region->SecondaryRegionCount);
        _AL = (ClassCategories + 1)[(int)PlacementRules[Kind].ClassID];
        if (_AL == 0) {
            AddFirstRegionChild(TileX, TileY, Kind);
            {
                TRegionState *With; /* with Region^ */
                With = Region;
                With->Boards[0].Total = LONG_SUM((int32_t)PlacementRules[Kind].Capacity, With->Boards[0].Total);
            }
            {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                With = GlobalStatistics;
                With->FirstBoard.Total = LONG_SUM((int32_t)PlacementRules[Kind].Capacity, With->FirstBoard.Total);
            }
        } else if (_AL == 1) {
            AddSecondRegionChild(TileX, TileY, Kind);
            {
                TRegionState *With; /* with Region^ */
                With = Region;
                With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                    LONG_SUM(With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total,
                             (int32_t)PlacementRules[Kind].Capacity);
            }
            {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                With = GlobalStatistics;
                With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                    LONG_SUM(With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total,
                             (int32_t)PlacementRules[Kind].Capacity);
            }
        } else if (_AL == 2) {
            AddSecondRegionChild(TileX, TileY, Kind);
            {
                TRegionState *With; /* with Region^ */
                With = Region;
                (With->Boards[0].CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)] =
                    LONG_SUM((With->Boards[0].CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)],
                             (int32_t)PlacementRules[Kind].Capacity);
            }
            {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                With = GlobalStatistics;
                (With->FirstBoard.CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)] =
                    LONG_SUM((With->FirstBoard.CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)],
                             (int32_t)PlacementRules[Kind].Capacity);
            }
        }
        _AX = PlacementRules[Kind].ClassID;
        if (_AX == 9) {
            TGlobalStatisticsView *With; /* with GlobalStatistics^ */
            Region->ClassNineOrTenTileCount++;
            With = GlobalStatistics;
            if (Region->ClassNineOrTenTileCount == 1)
                With->ClassNineOrTenRegionCount++;
        } else if (_AX == 10) {
            TGlobalStatisticsView *With; /* with GlobalStatistics^ */
            Region->ClassNineOrTenTileCount++;
            With = GlobalStatistics;
            if (Region->ClassNineOrTenTileCount == 1)
                With->ClassNineOrTenRegionCount++;
        }
        ApplyTileCoarseMapEffect(TileX, TileY, Kind, 0);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f124e */
/* FRAME 12 */
/* IF CHAIN */
void NEAR SubtractTileFromRegionStatistics(uint8_t TileX, uint8_t TileY, uint8_t Kind)
{
    TRegionState *Region;
    uint8_t Owner;
    uint16_t RegionId;
    Owner = MAP_CELL(TileOwnerIdMap, TileX, TileY);
    (void)Owner; /* Delphi stores it and never reads it */
    RegionId = GetRegionIdAtCell(TileX, TileY);
    if (RegionId != 0) {
        Region = FindRegionById(GetRegionIdAtCell(TileX, TileY));
        _AX = PlacementRules[Kind].ClassID;
        if (_AX == 6)
            Region->PalmAndFootprintCount =
                LONG_DIFFERENCE((int32_t)Footprints[Kind].VariantSpan, Region->PalmAndFootprintCount);
        else
            Region->SecondaryRegionCount =
                LONG_DIFFERENCE((int32_t)Footprints[Kind].VariantSpan, Region->SecondaryRegionCount);
        _AL = (ClassCategories + 1)[(int)PlacementRules[Kind].ClassID];
        if (_AL == 0) {
            RemoveFirstRegionChildAtTile(TileX, TileY);
            {
                TRegionState *With; /* with Region^ */
                With = Region;
                With->Boards[0].Total = LONG_DIFFERENCE((int32_t)PlacementRules[Kind].Capacity, With->Boards[0].Total);
            }
            {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                With = GlobalStatistics;
                With->FirstBoard.Total =
                    LONG_DIFFERENCE((int32_t)PlacementRules[Kind].Capacity, With->FirstBoard.Total);
            }
        } else if (_AL == 1) {
            RemoveSecondRegionChildAtTile(TileX, TileY);
            {
                TRegionState *With; /* with Region^ */
                With = Region;
                With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                    LONG_DIFFERENCE((int32_t)PlacementRules[Kind].Capacity,
                                    With->Boards[0].CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total);
            }
            {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                With = GlobalStatistics;
                With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total =
                    LONG_DIFFERENCE((int32_t)PlacementRules[Kind].Capacity,
                                    With->FirstBoard.CategoryRows[(int8_t)GetTileStatisticsCategory(Kind)].Total);
            }
        } else if (_AL == 2) {
            RemoveSecondRegionChildAtTile(TileX, TileY);
            {
                TRegionState *With; /* with Region^ */
                With = Region;
                (With->Boards[0].CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)] =
                    LONG_DIFFERENCE((int32_t)PlacementRules[Kind].Capacity,
                                    (With->Boards[0].CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)]);
            }
            {
                TGlobalStatisticsView *With; /* with GlobalStatistics^ */
                With = GlobalStatistics;
                (With->FirstBoard.CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)] =
                    LONG_DIFFERENCE((int32_t)PlacementRules[Kind].Capacity,
                                    (With->FirstBoard.CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(Kind)]);
            }
        }
        _AX = PlacementRules[Kind].ClassID;
        if (_AX == 9) {
            TGlobalStatisticsView *With; /* with GlobalStatistics^ */
            Region->ClassNineOrTenTileCount--;
            With = GlobalStatistics;
            if (Region->ClassNineOrTenTileCount == 0)
                With->ClassNineOrTenRegionCount--;
        } else if (_AX == 10) {
            TGlobalStatisticsView *With; /* with GlobalStatistics^ */
            Region->ClassNineOrTenTileCount--;
            With = GlobalStatistics;
            if (Region->ClassNineOrTenTileCount == 0)
                With->ClassNineOrTenRegionCount--;
        }
        ApplyTileCoarseMapEffect(TileX, TileY, Kind, 1);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f15d9 */
/* FRAME 2 */
void NEAR RegisterPendingPlacement(uint8_t TileX, uint8_t TileY, uint8_t TileKind, int8_t CategoryIndex)
{
    uint8_t Owner;
    Owner = MAP_CELL(TileOwnerIdMap, TileX, TileY);
    AddPlacementNode(TileX, TileY, TileKind, CategoryIndex);
    if (Owner >= 2 && Owner <= ActorCountBytes[1])
        *(int32_t *)(_CX = CategoryIndex << 2, (uint8_t *)(ActorCategoryCapacities - 2)[Owner] + _CX) =
            LONG_SUM(PlacementRules[TileKind].Capacity, MAP_CELL((ActorCategoryCapacities - 2), Owner, CategoryIndex));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1684 */
void NEAR RemoveTileRegionContributions(uint8_t TileX, uint8_t TileY, uint8_t TileKind)
{
    SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f169a */
/* FRAME 14 */
TRegionChildNode *FindClassifiedNodeAtPoint(int TileY, int TileX)
{
    TRegionChildNode *Result, *Current;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    _AL = (ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID];
    if (_AL == 0) {
        Current = FirstRegionChildHead;
        while (Current != 0 && Found == 0) {
            if (Current->X == Point.X && Current->Y == Point.Y) {
                Result = Current;
                Found = 1;
            } else
                Current = Current->Next;
        }
    } else if (_AL == 1 || _AL == 2) {
        Current = SecondRegionChildHead;
        while (Current != 0 && Found == 0) {
            if (Current->X == Point.X && Current->Y == Point.Y) {
                Result = Current;
                Found = 1;
            } else
                Current = Current->Next;
        }
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f17a0 */
/* FRAME 14 */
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
    _AL = (ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID];
    if (_AL == 0) {
        FirstChild = (TFirstRegionChild *)FirstRegionChildHead;
        while (FirstChild != 0 && Found == 0) {
            if (FirstChild->Node.X == Point.X && FirstChild->Node.Y == Point.Y) {
                *ConditionValue = FirstChild->Node.Condition;
                *TotalValue = LONG_PRODUCT((int32_t)FirstChild->ClassZeroCount, FirstChild->Fee);
                *UnitValue = FirstChild->Fee;
                *CountOrPercent = FirstChild->ClassZeroCount;
                *DistanceValue = FirstChild->Node.DistanceLookupValue;
                *ValueScore = FirstChild->ValueRatioScore;
                Found = 1;
            }
            FirstChild = (TFirstRegionChild *)FirstChild->Node.Next;
        }
    } else if (_AL == 1 || _AL == 2) {
        SecondChild = (TSecondRegionChild *)SecondRegionChildHead;
        while (SecondChild != 0 && Found == 0) {
            if (SecondChild->Node.X == Point.X && SecondChild->Node.Y == Point.Y) {
                *ConditionValue = SecondChild->Node.Condition;
                *TotalValue = LONG_PRODUCT((uint16_t)SecondChild->AllocatedPercent, SecondChild->Price) / 100;
                *UnitValue = SecondChild->Price;
                *CountOrPercent = SecondChild->AllocatedPercent;
                *DistanceValue = SecondChild->Node.DistanceLookupValue;
                Found = 1;
            }
            SecondChild = (TSecondRegionChild *)SecondChild->Node.Next;
        }
    }
    if (Found == 0) {
        *ConditionValue = 0;
        *TotalValue = 0;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1995 */
/* FRAME 18 */
TPlacementNode *FindPlacementContainingPoint(int TileY, int TileX)
{
    struct {
        TPlacementNode *With; /* with Current^ */
        uint8_t Unused, Found;
        int UnusedWords[2];
        TPlacementNode *Current, *Result;
    } L;
    L.Result = 0;
    if (MAP_CELL(StructureTileKindMap, TileX, TileY) == CONSTRUCTION_SITE_TILE_KIND) {
        L.Found = 0;
        L.Current = PlacementHead;
        while (L.Current != 0 && L.Found == 0) {
            L.With = L.Current;
            if (L.With->CellX <= TileX && L.With->CellY <= TileY &&
                Footprints[L.With->Kind].Width + L.With->CellX > TileX &&
                Footprints[L.With->Kind].Height + L.With->CellY > TileY) {
                L.Found = 1;
                L.Result = L.Current;
            }
            L.Current = L.Current->Next;
        }
    }
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1a66 */
/* FRAME 14 */
void NEAR SetClassifiedNodeDistanceLookupAtPoint(int TileY, int TileX, uint8_t DistanceLookupValue)
{
    TRegionChildNode *FirstChild, *SecondChild;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    _AL = (ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID];
    if (_AL == 0) {
        FirstChild = FirstRegionChildHead;
        while (FirstChild != 0 && Found == 0) {
            if (FirstChild->X == Point.X && FirstChild->Y == Point.Y) {
                FirstChild->DistanceLookupValue = DistanceLookupValue;
                Found = 1;
            }
            FirstChild = FirstChild->Next;
        }
    } else if (_AL == 1 || _AL == 2) {
        SecondChild = SecondRegionChildHead;
        while (SecondChild != 0 && Found == 0) {
            if (SecondChild->X == Point.X && SecondChild->Y == Point.Y) {
                SecondChild->DistanceLookupValue = DistanceLookupValue;
                Found = 1;
            }
            SecondChild = SecondChild->Next;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1b5e */
/* FRAME 8 */
void NEAR InitializeConstructionFootprint(uint8_t Kind, int OriginY, int OriginX, uint8_t Actor, int8_t CategoryIndex)
{
    TRegionState *Region;
    uint8_t TileX, TileY, LastTileX, LastTileY;
    Region = FindRegionById(GetRegionIdAtCell(OriginX, OriginY));
    LastTileX = (uint8_t)UNFOLDED(Footprints[Kind].Width + OriginX - 1);
    TileX = OriginX;
    if (TileX <= LastTileX) {
        for (;; TileX++) {
            LastTileY = (uint8_t)UNFOLDED(Footprints[Kind].Height + OriginY - 1);
            TileY = OriginY;
            if (TileY <= LastTileY) {
                for (;; TileY++) {
                    if (StructureTileKindMap[TileX][TileY] == 12) {
                        Region->PalmAndFootprintCount--;
                        ApplyTileCoarseMapEffect(TileX, TileY, 12, 1);
                    }
                    StructureTileKindMap[TileX][TileY] = 31;
                    ApplyTileCoarseMapEffect(TileX, TileY, 31, 0);
                    _CL = Random(Footprints[31].VariantCount);
                    TileVisualVariantMap[TileX][TileY] = _CL;
                    _CL = Actor;
                    TileOwnerIdMap[TileX][TileY] = _CL;
                    if (TileY == LastTileY)
                        break;
                }
            }
            if (TileX == LastTileX)
                break;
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1de9 */
/* FRAME 14 */
/* IF CHAIN */
void NEAR ApplyCompletedPlacementTiles(TObject Placement)
{
    struct {
        uint8_t LastTileX, LastTileY;
        TPlacementNode *With;
        uint8_t Unused[5], Variant, TileY, TileX;
    } L;
    L.With = (TPlacementNode *)Placement;
    if ((int)Footprints[L.With->Kind].VariantCount > 1) {
        _AL = L.With->Kind;
        if (_AL == 12 || _AL == 0 || _AL == 21)
            L.Variant = (uint8_t)LONG_PRODUCT((uint32_t)Random(Footprints[L.With->Kind].VariantCount),
                                              Footprints[L.With->Kind].VariantSpan);
        else if (_AL == 59) {
            if (MAP_CELL(TerrainBaseKindMap, L.With->CellX, L.With->CellY) == 0)
                L.Variant = 1;
            else
                L.Variant = 0;
        } else
            L.Variant = 0;
    } else
        L.Variant = 0;
    L.LastTileY = (uint8_t)UNFOLDED(Footprints[L.With->Kind].Height + L.With->CellY - 1);
    L.TileY = L.With->CellY;
    if (L.TileY <= L.LastTileY) {
        for (;; L.TileY++) {
            L.LastTileX = (uint8_t)UNFOLDED(Footprints[L.With->Kind].Width + L.With->CellX - 1);
            L.TileX = L.With->CellX;
            if (L.TileX <= L.LastTileX) {
                for (;; L.TileX++) {
                    ApplyTileCoarseMapEffect(L.TileX, L.TileY, 31, 1);
                    _CL = L.With->Kind;
                    StructureTileKindMap[L.TileX][L.TileY] = _CL;
                    _CL =
                        (uint8_t)(_AX = WORD_RIGHT_FIRST(
                                      _CX, (uint16_t)(WORD_RIGHT_FIRST(_DX, L.Variant, +, L.TileX) - L.With->CellX), +,
                                      WORD_RIGHT_FIRST(_DX, (uint16_t)Footprints[L.With->Kind].Width, *,
                                                       L.TileY - L.With->CellY)));
                    TileVisualVariantMap[L.TileX][L.TileY] = _CL;
                    if (L.TileX == L.LastTileX)
                        break;
                }
            }
            if (L.TileY == L.LastTileY)
                break;
        }
    }
    AddTileToRegionStatistics(L.With->CellX, L.With->CellY, L.With->Kind);
    RedrawMapRect(L.With->CellX, L.With->CellY, Footprints[L.With->Kind].Width, Footprints[L.With->Kind].Height);
    RefreshOverviewLayers1To4Area(L.With->CellX, L.With->CellY, Footprints[L.With->Kind].Width,
                                  Footprints[L.With->Kind].Height, OverviewMapFormPtr);
    RefreshMenu();
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f203d */
#define OWNER_CAPACITY FAR_CELL(int32_t, ActorCategoryCapacities - 2, L.Owner, (int8_t)L.With->CategoryIndex, _DX)
/* FRAME 6 */
void CompleteTimedPlacement(TObject Placement)
{
    struct {
        TPlacementNode *With; /* with Placement^ */
        uint8_t UnusedByte, Owner;
    } L;
    ApplyCompletedPlacementTiles(Placement);
    L.With = *(TPlacementNode **)&Placement;
    L.Owner = MAP_CELL(TileOwnerIdMap, L.With->CellX, L.With->CellY);
    if (L.Owner >= 2 && L.Owner <= ActorCountBytes[1])
        LONG_STORE(LONG_DIFFERENCE((int32_t)PlacementRules[L.With->Kind].Capacity, OWNER_CAPACITY), &OWNER_CAPACITY);
    RemoveConstructionSiteActorsInFootprint(L.With->CellY, L.With->CellX, L.With->Kind);
    _AL = L.With->Kind;
    if (IN_RANGE(_AL, 111, 124))
        QueueBuildingSpecialEvent(*(int32_t *)&L.With->CellX, L.With->Kind);
    else if (IN_SET(Scenario11Objects, L.With->Kind)) {
        _DL = MinInt32(100, (ActorStatusPtr->Ratings - 1)[L.Owner] + 30);
        (ActorStatusPtr->Ratings - 1)[L.Owner] = _DL;
    }
    RemovePlacementNode(*(TPlacementNode **)&Placement);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f2178 */
/* FRAME 12 */
void NEAR RefreshRegionNodeDistanceLookupsAroundLine(int StartX, int StartY, int EndX, int EndY)
{
    int TileY, TileX;
    TRegionState *Region;
    int LastX, LastY;
    Region = FindRegionById(GetRegionIdAtCell(StartX, StartY));
    if (DragStartTerrainKind != WATER_TERRAIN && DragStartTerrainKind != 3)
        Region->SecondaryRegionCount = (uint16_t)LONG_SUM(
            1, LONG_SUM(MaxInt32(__abs__(StartX - EndX), __abs__(StartY - EndY)), Region->SecondaryRegionCount));
    LastX = LAST_TILE_NEAR(StartX, EndX);
    TileX = FIRST_TILE_NEAR(StartX, EndX);
    if (TileX > LastX)
        return;
    for (;; TileX++) {
        LastY = LAST_TILE_NEAR(StartY, EndY);
        TileY = FIRST_TILE_NEAR(StartY, EndY);
        if (TileY <= LastY) {
            for (;; TileY++) {
                if (StructureTileKindMap[TileX][TileY] < 127 && TileVisualVariantMap[TileX][TileY] == 0)
                    SetClassifiedNodeDistanceLookupAtPoint(
                        TileY, TileX,
                        (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
                            TileX, TileY, Footprints[StructureTileKindMap[TileX][TileY]].Width + TileX - 1,
                            Footprints[StructureTileKindMap[TileX][TileY]].Height + TileY - 1)]);
                if (TileY == LastY)
                    break;
            }
        }
        if (TileX == LastX)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f2396 */
/* FRAME 12 */
uint8_t TryPlaceConstructionLine(int StartY, int StartX, int EndY, int EndX, TPoint *LastPoint, uint8_t Actor)
{
    uint8_t Result, LastX, LastY;
    int32_t Cost, NewlyOwnedTileCount;
    Result = 0;
    if (IsValidPackedMapPoint(MAKE_LONG(StartX, StartY)) && IsValidPackedMapPoint(MAKE_LONG(EndX, EndY))) {
        if (Actor == 1 &&
            LONG_GREATER(
                GetActorBalance(1),
                LONG_PRODUCT(MaxInt32(LONG_SUM(1, LONG_DIFFERENCE(MinInt32(StartY, EndY), MaxInt32(StartY, EndY))),
                                      LONG_SUM(1, LONG_DIFFERENCE(MinInt32(StartX, EndX), MaxInt32(StartX, EndX)))),
                             LinePlacementCost))) {
            ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
            DragPreviewActiveFlag = 0;
        } else if (TryPlaceOwnedTileLine(Actor, (uint8_t)StartX, (uint8_t)StartY, (uint8_t)EndX, (uint8_t)EndY, &LastX,
                                         &LastY, &NewlyOwnedTileCount)) {
            Result = 1;
            RefreshNodeDistancesAroundLine(StartX, StartY, LastX, LastY);
            RefreshOverviewRouteArea(StartX, StartY, LastX, LastY, OverviewMapFormPtr);
            RedrawMapBetweenPoints(LONG_DIFFERENCE(1, MinInt32(StartX, (uint16_t)LastX)),
                                   LONG_DIFFERENCE(1, MinInt32(StartY, (uint16_t)LastY)),
                                   LONG_SUM(1, MaxInt32(StartX, (uint16_t)LastX)),
                                   LONG_SUM(1, MaxInt32(StartY, (uint16_t)LastY)));
            Cost = LONG_PRODUCT(NewlyOwnedTileCount, LinePlacementCost);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f267e */
/* FRAME 12 */
void NEAR ClearStoredNodeTouristTiles(uint16_t TileY, uint16_t TileX)
{
    struct {
        uint8_t UnusedLow, LastTile;
        TTouristTileStorageView *With; /* with Current^ */
        uint8_t Unused, TileIndex;
        TTouristTileStorageView *Current;
    } L;
    _AX = PlacementRules[MAP_CELL(StructureTileKindMap, TileX, TileY)].ClassID;
    if (_AX == 0 || _AX == 1) {
        L.Current = FirstRegionChildHeadOffset;
        while (L.Current != 0) {
            L.With = L.Current;
            if (L.With->AnchorTileX == TileX && L.With->AnchorTileY == TileY) {
                L.LastTile = L.With->TileCount;
                L.TileIndex = 1;
                if (L.TileIndex <= L.LastTile) {
                    for (;; L.TileIndex++) {
                        ClearTouristTileAtPosition(L.With->TilePositions[L.TileIndex]);
                        if (L.TileIndex == L.LastTile)
                            break;
                    }
                }
                L.Current = 0;
            } else
                L.Current = L.Current->Next;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f273a */
void NEAR RemoveLinkedActorsForSelectedKinds(uint16_t TileY, uint16_t TileX)
{
    _AL = StructureTileKindMap[TileX][TileY];
    if (_AL == 26 || _AL == 10 || _AL == 27 || _AL == 109)
        RemoveOriginLinkedActors(TileY, TileX);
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

#pragma option -O- /* -O cross-jumps the arm tails */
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
    while (TERRAIN_AT(L.Scan.X, L.Scan.Y) >= FIRST_BRIDGE_SPAN_TERRAIN &&                                              \
           TERRAIN_AT(L.Scan.X, L.Scan.Y) <= LAST_BRIDGE_SPAN_TERRAIN) {                                               \
        ClearDemolitionSegmentTile(L.Scan.Y, L.Scan.X, ENCLOSING_FRAME);                                               \
        Then;                                                                                                          \
    }
#define BEFORE_BRIDGE(Axis) (int)LONG_DIFFERENCE(1, MinInt32(L.First.Axis, L.Scan.Axis))
#define BEYOND_BRIDGE(Axis) (int)LONG_SUM(1, MaxInt32(L.First.Axis, L.Scan.Axis))
#define LAST_X(Kind, X) (Footprints[Kind].Width + (X) - 1)
#define LAST_Y(Kind, Y) (Footprints[Kind].Height + (Y) - 1)
/* FRAME 36 */
/* IF CHAIN */
void DemolishTileOrBuilding(int32_t Position, uint8_t Actor)
{
    struct {
        int LastScanY, LastScanX;
        union {
            TPlacementNode *With; /* with Node^ */
            struct {
                uint8_t Unused[2], Y, X;
            } LastTile;
        } U;
        int32_t BridgeCost; /* of every tile, but never charged */
        TPlacementNode *Node;
        TPoint First, Scan, Origin;
        int32_t Cost;
        uint8_t Unused, TileY, TileX, Kind;
    } L;
    if (IsValidPackedMapPoint(Position) == 0) {
        REPORT(STATUS_NOT_POSSIBLE);
        return;
    }
    L.Kind = StructureTileKindMap[AT.X][AT.Y];
    if (!IN_SET(TerrainDisplayStructureKinds, L.Kind)) {
        if (IS_FOREIGN) {
            REPORT(STATUS_NOT_YOUR_PROPERTY);
        } else if (L.Kind != CONSTRUCTION_SITE) {
            if (IN_SET(RevenueRateCappedBuildingKinds, L.Kind)) {
                REPORT(STATUS_SPECTATORS_PROTEST);
            } else {
                L.Cost = LONG_QUOTIENT(DEMOLITION_COST_DIVISOR, BuildingPrices[L.Kind].BasePrice);
                if (GetActorBalance(Actor) < L.Cost && Actor == 1)
                    ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
                else {
                    AdjustActorBalance(-L.Cost, Actor);
                    if (Actor == 1) {
                        BOOK_COST(L.Cost);
                    }
                    NormalizeMapPoint(Position, &L.Origin);
                    if (Actor == 1)
                        SpawnFloatingValueIndicator(POINT_BITS(L.Origin), L.Cost);
                    ClearStoredNodeTouristTiles(L.Origin.Y, L.Origin.X);
                    RemoveLinkedActorsForSelectedKinds(L.Origin.Y, L.Origin.X);
                    ClearTileActorsAndSpawnDemolition(L.Origin.Y, L.Origin.X);
                    RemoveTileRegionContributions((uint8_t)L.Origin.X, (uint8_t)L.Origin.Y, L.Kind);
                    _AX = LAST_X(L.Kind, L.Origin.X);
                    L.U.LastTile.X = _AL;
                    L.TileX = (uint8_t)L.Origin.X;
                    if (L.TileX <= L.U.LastTile.X)
                        for (;; L.TileX++) {
                            _AX = LAST_Y(L.Kind, L.Origin.Y);
                            L.U.LastTile.Y = _AL;
                            L.TileY = (uint8_t)L.Origin.Y;
                            if (L.TileY <= L.U.LastTile.Y)
                                for (;; L.TileY++) {
                                    CLEAR_TILE(L.TileX, L.TileY);
                                    if (L.TileY == L.U.LastTile.Y)
                                        break;
                                }
                            if (L.TileX == L.U.LastTile.X)
                                break;
                        }
                    RedrawMapRect(L.Origin.X, L.Origin.Y, Footprints[L.Kind].Width, Footprints[L.Kind].Height);
                    RefreshOverviewPlacementArea(L.Origin.X, L.Origin.Y, LAST_X(L.Kind, L.Origin.X),
                                                 LAST_Y(L.Kind, L.Origin.Y), OverviewMapFormPtr);
                    ClearToolPreviewActorSlots(L.Origin.Y, L.Origin.X);
                }
            }
        } else {
            L.Node = FindPlacementContainingPoint(AT.Y, AT.X);
            L.U.With = L.Node;
            L.LastScanX = LAST_X(L.U.With->Kind, L.U.With->CellX);
            L.Scan.X = L.U.With->CellX;
            if (L.Scan.X <= L.LastScanX)
                for (;; L.Scan.X++) {
                    L.LastScanY = LAST_Y(L.U.With->Kind, L.U.With->CellY);
                    L.Scan.Y = L.U.With->CellY;
                    if (L.Scan.Y <= L.LastScanY)
                        for (;; L.Scan.Y++) {
                            ClearTileActorsAndSpawnDemolition(L.Scan.Y, L.Scan.X);
                            CLEAR_TILE(L.Scan.X, L.Scan.Y);
                            ClearToolPreviewActorSlots(L.Scan.Y, L.Scan.X);
                            if (L.Scan.Y == L.LastScanY)
                                break;
                        }
                    if (L.Scan.X == L.LastScanX)
                        break;
                }
            L.Cost =
                LONG_QUOTIENT(PlacementRules[L.U.With->Kind].InitialCountdown,
                              LONG_PRODUCT((int)L.U.With->TicksRemaining, -BuildingPrices[L.U.With->Kind].BasePrice));
            AdjustActorBalance(-L.Cost, Actor);
            if (Actor == 1) {
                BOOK_COST(L.Cost);
                SpawnFloatingValueIndicator(MAKE_LONG(L.U.With->CellX, L.U.With->CellY), L.Cost);
            }
            RedrawMapBetweenPoints(L.U.With->CellX, L.U.With->CellY, LAST_X(L.U.With->Kind, L.U.With->CellX),
                                   LAST_Y(L.U.With->Kind, L.U.With->CellY));
            RefreshOverviewPlacementArea(L.U.With->CellX, L.U.With->CellY, LAST_X(L.U.With->Kind, L.U.With->CellX),
                                         LAST_Y(L.U.With->Kind, L.U.With->CellY), OverviewMapFormPtr);
            RemovePlacementNode(L.Node);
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
                _AX = TERRAIN_AT(AT.X, AT.Y) - FIRST_RIVER_BRIDGE_TERRAIN;
                if (_AX == 0)
                    TERRAIN_AT(AT.X, AT.Y) = 59; /* the river without the bridge */
                else if (_AX == 1)
                    TERRAIN_AT(AT.X, AT.Y) = 61;
                else if (_AX == 2)
                    TERRAIN_AT(AT.X, AT.Y) = 60;
                else if (_AX == 3)
                    TERRAIN_AT(AT.X, AT.Y) = 62;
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
            L.BridgeCost = 0;
            L.Scan = AT;
            L.First = AT;
            _AL = TileVisualVariantMap[AT.X][AT.Y];
            if (_AL == 2 || _AL == 4) {
                L.Scan.X--;
                CLEAR_BRIDGE_WHILE(L.First = L.Scan; L.Scan.X--)
            } else if (_AL == 3 || _AL == 5) {
                L.Scan.Y++;
                CLEAR_BRIDGE_WHILE(L.First = L.Scan; L.Scan.Y++)
            }
            L.Scan = AT;
            _AL = TileVisualVariantMap[AT.X][AT.Y];
            if (_AL == 0 || _AL == 4) {
                L.Scan.X++;
                CLEAR_BRIDGE_WHILE(L.Scan.X++)
                L.Scan.X--;
            } else if (_AL == 1 || _AL == 5) {
                L.Scan.Y--;
                CLEAR_BRIDGE_WHILE(L.Scan.Y--)
                L.Scan.Y++;
            }
            ClearDemolitionSegmentTile(AT.Y, AT.X, ENCLOSING_FRAME);
            RefreshAdjacentConstructionTiles(L.First.X, L.First.Y);
            RefreshAdjacentConstructionTiles(L.Scan.X, L.Scan.Y);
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f3271 */
/* FRAME 2 */
void InitializeFinanceAndRegionState(void)
{
    uint16_t ActorIndex;
    for (ActorIndex = 2;; ActorIndex++) {
        ActorBalances[ActorIndex] = InitialFunds;
        SetActorLoanBalance(InitialFunds, ActorIndex);
        if (ActorIndex == 8)
            break;
    }
    _AX = EconomyDifficulty;
    if (_AX == 0) {
        LoanLimit = LONG_PRODUCT(2, LoanLimit);
        InitialFunds = LONG_QUOTIENT(2, LoanLimit);
        GameFeatureFlags[5] = 0;
        PlayerRatingPenaltyFlag = 1;
    } else if (_AX == 1) {
        LoanLimit = LoanLimit; /* as in the original */
        InitialFunds = LONG_QUOTIENT(2, LoanLimit);
        GameFeatureFlags[5] = 1;
        PlayerRatingPenaltyFlag = 0;
    } else if (_AX == 2) {
        LoanLimit = LONG_QUOTIENT(2, LoanLimit);
        InitialFunds = LONG_QUOTIENT(2, LoanLimit);
        GameFeatureFlags[5] = 1;
        PlayerRatingPenaltyFlag = 0;
    }
    ActorBalances[1] = InitialFunds;
    SetActorLoanBalance(InitialFunds, 1);
    for (ActorIndex = 1;; ActorIndex++) {
        SetActorClassZeroCount(0, ActorIndex);
        (ActorLoanRequestFlags - 1)[ActorIndex] = 0;
        if (ActorIndex == 8)
            break;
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
#pragma option -O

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
