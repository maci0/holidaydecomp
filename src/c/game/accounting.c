/* ABRECHNE.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "game/world_objects.h"
#include "game/animation.h"
#include "render/map_render.h"
#include "game/accounting.h"

#define MAXIMUM_PERCENT 100
/* Delphi computes the new count before the cell's address. */
#define STORE_ACTOR_COUNT(Count)                                                                                       \
    (_AX = (Count), _CL = _AL, MAP_CELL(PrimaryActorTileStateMap, With->OriginTileX, With->OriginTileY) = _CL)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000105d9 */
/* FRAME 4 */
int32_t ComputeActorCompanyCharge(uint8_t ActorIndex)
{
    int32_t Result;
    Result = LONG_PRODUCT((uint16_t)(ActorStatusPtr->AdvertisingLevels - 1)[ActorIndex],
                          (ActorStatusPtr->ClassZeroValueTotals - 1)[ActorIndex]) *
             CompanyChargeMultiplier;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001062c */
/* FRAME 4 */
int32_t ComputeSelectedPropertyValueCharge(void)
{
    int32_t Result;
    if (EndingFinanceColorState[2] != 0)
        Result = ComputeActorPropertyValue(1) / 120;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010660 */
/* FRAME 4 */
int32_t ComputeBuildingRepairCost(uint8_t TileKind, uint8_t Condition)
{
    int32_t Result;
    Result = LONG_QUOTIENT(1000, LONG_PRODUCT(LONG_PRODUCT(RepairCostFactor, RIGHT_FIRST(_DX, 127, -, Condition)),
                                              BuildingPrices[TileKind].BasePrice));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000106b6 */
/* FRAME 2 */
uint8_t NEAR ComputeClampedHalfPercentRatio(int32_t Numerator, int32_t Denominator)
{
    uint8_t Result;
    if (Denominator > 0)
        Result = MinInt32(MAXIMUM_PERCENT, MaxInt32(0, Numerator * 50 / Denominator));
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010776 */
/* FRAME 10 */
uint8_t NEAR ComputeCategoryValueRatioScore(int32_t ActualValue, uint8_t Percent, uint8_t CategoryIndex)
{
    uint8_t Result;
    int32_t RatioScore, TargetValue;
    TargetValue = InterpolateCategoryTargetValue(Percent, CategoryIndex);
    if (ActualValue > 0)
        RatioScore = TargetValue * 50 / ActualValue;
    else
        RatioScore = MAXIMUM_PERCENT;
    if (RatioScore >= 50)
        Result = MinInt32(MAXIMUM_PERCENT, MaxInt32(0, RatioScore));
    else
        Result = MinInt32(MAXIMUM_PERCENT, MaxInt32(0, (RatioScore - 25) * 2));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010829 */
/* FRAME 4 */
int32_t NEAR InterpolateBaseTargetValue(uint8_t Percent)
{
    int32_t Result;
    Result = LONG_SUM(BaseLowerTarget, LONG_QUOTIENT(100, LONG_PRODUCT(BaseTargetRange, (int32_t)Percent)));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010863 */
/* FRAME 10 */
uint8_t NEAR ComputeBaseValueRatioScore(int32_t ActualValue, uint8_t Percent)
{
    uint8_t Result;
    if (ActualValue == 0)
        Result = MAXIMUM_PERCENT;
    else {
        int32_t RatioScore, TargetValue;
        TargetValue = InterpolateBaseTargetValue(Percent);
        RatioScore = TargetValue * 50 / ActualValue;
        if (RatioScore >= 50)
            Result = MinInt32(MAXIMUM_PERCENT, MaxInt32(0, RatioScore));
        else
            Result = MinInt32(MAXIMUM_PERCENT, MaxInt32(0, (RatioScore - 25) * 2));
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010907 */
/* FRAME 2 */
uint8_t NEAR QuantizeCategoryValueBand(int32_t Value, int8_t CategoryIndex)
{ /* divides by the upper target, then subtracts the lower; QuantizeBaseValueBand divides by the range */
    uint8_t Result;
    Result = MinInt32(
        9,
        MaxInt32(0, LONG_DIFFERENCE(
                        CategoryLowerTargets[CategoryIndex],
                        LONG_QUOTIENT(CategoryUpperTargets[CategoryIndex],
                                      LONG_PRODUCT(10, LONG_DIFFERENCE(CategoryLowerTargets[CategoryIndex], Value))))));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001097f */
/* FRAME 2 */
uint8_t NEAR QuantizeBaseValueBand(int32_t Value)
{
    uint8_t Result;
    Result = MinInt32(9, MaxInt32(0, LONG_PRODUCT(10, Value - BaseLowerTarget) / BaseTargetRange));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000109c8 */
/* FRAME 6 */
void NEAR ClearAccountingBoardTail(TRegionStatistics *Board)
{
    uint8_t BandIndex;
    int8_t CategoryIndex;
    TRegionStatistics *With; /* with Board^ */
    With = Board;
    for (CategoryIndex = 0;; CategoryIndex++) {
        With->CategoryRows[CategoryIndex].Total = 0;
        for (BandIndex = 0;; BandIndex++) {
            With->CategoryRows[CategoryIndex].Bands[BandIndex] = 0;
            if (BandIndex == 9)
                break;
        }
        if (CategoryIndex == 2)
            break;
    }
    for (CategoryIndex = 3;; CategoryIndex++) {
        (With->CategoryValues - 3)[CategoryIndex] = 0;
        if (CategoryIndex == 9)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010c6e */
/* FRAME 12 */
int32_t ComputeActorNetWorth(uint8_t ActorIndex)
{
    int32_t Result, PropertyValue, CashMinusLoans;
    PropertyValue = ClampNonNegative(ComputeActorPropertyValue(ActorIndex));
    CashMinusLoans = LONG_DIFFERENCE(GetActorLoanBalance(ActorIndex), GetActorBalance(ActorIndex));
    if (CashMinusLoans > 0) {
        if (LONG_DIFFERENCE(PropertyValue, LONG_DIFFERENCE(CashMinusLoans, 0x7FFFFFFF)) < 0) /* MaxLongInt */
            Result = 0x7FFFFFFF;
        else
            Result = LONG_SUM(CashMinusLoans, PropertyValue);
    } else
        Result = LONG_SUM(CashMinusLoans, PropertyValue);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010d10 */
/* FRAME 4 */
int32_t NEAR NormalizeScorePercent(int32_t Score, int8_t BoundsIndex)
{
    int32_t Result;
    if (PercentLowerBounds[BoundsIndex] == 0 && PercentUpperBounds[BoundsIndex] == MAXIMUM_PERCENT)
        Result = MaxInt32(0, MinInt32(MAXIMUM_PERCENT, Score));
    else
        Result = MaxInt32(
            0, MinInt32(MAXIMUM_PERCENT,
                        LONG_QUOTIENT(
                            LONG_DIFFERENCE(PercentLowerBounds[BoundsIndex], PercentUpperBounds[BoundsIndex]),
                            LONG_PRODUCT(MAXIMUM_PERCENT, LONG_DIFFERENCE(PercentLowerBounds[BoundsIndex], Score)))));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010de9 */
/* FRAME 4 */
int32_t NEAR ApplyWeightedScoreFactor(int32_t Score, int32_t Factor, int8_t WeightIndex)
{
    int32_t Result;
    Result = MaxInt32(
        0, MinInt32(
               MAXIMUM_PERCENT,
               LONG_QUOTIENT(
                   WeightDenominators[WeightIndex],
                   LONG_SUM(LONG_QUOTIENT(50, LONG_PRODUCT(Factor, LONG_PRODUCT(Score, WeightNumerators[WeightIndex]))),
                            LONG_PRODUCT(Score, LONG_DIFFERENCE(WeightNumerators[WeightIndex],
                                                                WeightDenominators[WeightIndex]))))));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010ea1 */
/* FRAME 4 */
int32_t NEAR BlendTowardTargetScore(int32_t CurrentScore, int32_t TargetScore, int8_t WeightIndex)
{
    int32_t Result;
    Result = MaxInt32(
        0, MinInt32(MAXIMUM_PERCENT, LONG_SUM(LONG_QUOTIENT(WeightDenominators[WeightIndex],
                                                            LONG_SUM(WeightDenominators[WeightIndex] / 2,
                                                                     LONG_PRODUCT(WeightNumerators[WeightIndex],
                                                                                  TargetScore - CurrentScore))),
                                              CurrentScore)));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000115dd */
/* FRAME 10 */
void NEAR AdjustOriginActorsNearClearRegionRoadTile(uint16_t ActorKind)
{
    int TargetY, TargetX, ActiveActorCount;
    const TOriginActorAllocationView *With; /* with SecondChildAccountingCursor^ */
    With = SecondChildAccountingCursor;
    ActiveActorCount = MAP_CELL(PrimaryActorTileStateMap, With->OriginTileX, With->OriginTileY);
    if (ActiveActorCount == 255)
        ActiveActorCount = 0;
    if ((With->CapacityPercent - 1) / 20 >= ActiveActorCount) {
        if (FindClearRegionRoadTileDistance(10, With->OriginTileX, With->OriginTileY, With->OriginTileX + 1,
                                            With->OriginTileY + 1, (uint16_t *)&TargetX,
                                            (uint16_t *)&TargetY) != TILE_DISTANCE_NOT_FOUND)
            if (TrySpawnOriginLinkedActor(MAKE_LONG(With->OriginTileX, With->OriginTileY), TargetY, TargetX, ActorKind))
                STORE_ACTOR_COUNT(ActiveActorCount + 1);
    } else if (RIGHT_FIRST(_SI, (With->CapacityPercent - 1) / 20, <, ActiveActorCount - 1) && ActiveActorCount != 0)
        RemoveFirstOriginLinkedActor(With->OriginTileY, With->OriginTileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000116be */
/* FRAME 10 */
void NEAR AdjustOriginActorsNearClearFlatWaterTile(uint16_t ActorKind)
{
    int TargetY, TargetX, ActiveActorCount;
    const TOriginActorAllocationView *With; /* with SecondChildAccountingCursor^ */
    With = SecondChildAccountingCursor;
    ActiveActorCount = MAP_CELL(PrimaryActorTileStateMap, With->OriginTileX, With->OriginTileY);
    if (ActiveActorCount == 255)
        ActiveActorCount = 0;
    if ((With->CapacityPercent - 1) / 20 >= ActiveActorCount) {
        if (FindClearFlatWaterTileDistance(10, With->OriginTileX, With->OriginTileY, With->OriginTileX + 1,
                                           With->OriginTileY + 1, (uint16_t *)&TargetX,
                                           (uint16_t *)&TargetY) != TILE_DISTANCE_NOT_FOUND)
            if (TrySpawnOriginLinkedActor(MAKE_LONG(With->OriginTileX, With->OriginTileY), TargetY, TargetX, ActorKind))
                STORE_ACTOR_COUNT(ActiveActorCount + 1);
    } else if (RIGHT_FIRST(_SI, (With->CapacityPercent - 1) / 20, <, ActiveActorCount - 1) && ActiveActorCount != 0)
        RemoveFirstOriginLinkedActor(With->OriginTileY, With->OriginTileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001179f */
uint8_t NEAR IsClearGroundTileInRegion(uint16_t RegionId, int X, int Y)
{
    uint8_t Result, IsClear;
    IsClear = 0;
    /* base kind 0: sand */
    if (IsValidMapPoint(X, Y) && GetRegionIdAtCell(X, Y) == RegionId && TerrainBaseKindMap[X][Y] == 0 &&
        TerrainSlopeKindMap[X][Y] == 16 && StructureTileKindMap[X][Y] == 255 && TileOwnerIdMap[X][Y] == 0 &&
        TerrainHeightMap[X][Y] == 1)
        IsClear = 1;
    Result = IsClear;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011a52 */
/* FRAME 4 */
void NEAR RemoveLastStoredTouristTile(void)
{
    TTouristTileStorageView *Node;
    Node = FirstChildAccountingCursor;
    ClearTouristTileAtPosition(Node->TilePositions[Node->TileCount]);
    Node->TileCount--;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011a81 */
/* FRAME 8 */
void NEAR RandomizeStoredTouristTileVariant(void)
{
    struct {
        TPoint *Tile;
        TTouristTileStorageView *Node;
    } L;
    L.Node = FirstChildAccountingCursor;
    L.Tile = (TPoint *)&L.Node->TilePositions[Random(L.Node->TileCount) + 1];
    _CL = Random(Footprints[TOURIST_TILE_KIND].VariantCount);
    MAP_CELL(TileVisualVariantMap, L.Tile->X, L.Tile->Y) = _CL;
    RedrawMapRect(L.Tile->X, L.Tile->Y, 1, 1);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00011aea */
/* FRAME 4 */
void NEAR AdjustStoredTouristTileCount(uint8_t TargetCount)
{
    const TTouristTileStorageView *With; /* with FirstChildAccountingCursor^ */
    With = FirstChildAccountingCursor;
    if (With->TileCount < TargetCount)
        AddTouristTileNearNode();
    else if (With->TileCount > TargetCount)
        RemoveLastStoredTouristTile();
    else {
        _AX = Random(5);
        if (_AX == 0) {
            if (TargetCount < 5)
                AddTouristTileNearNode();
        } else if (_AX == 1) {
            if (TargetCount > 0)
                RemoveLastStoredTouristTile();
        } else if (TargetCount > 0)
            RandomizeStoredTouristTileVariant();
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000157dc */
void InitializeAccountingTables(void)
{
    WeightNumerators = (int32_t *)GetMem(0x98);
    WeightDenominators = (int32_t *)GetMem(0x98);
    PercentLowerBounds = (int32_t *)GetMem(0x98);
    PercentUpperBounds = (int32_t *)GetMem(0x98);
    LoadAccountingTablesFromFile();
    AccountingDayMark = 0;
    AccountingTick = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001582f */
#define FREE_POINTER(P, Size) FreeMem(*(TObject NEAR *)&(P), Size)
void FreeAccountingTables(void)
{
    FREE_POINTER(WeightNumerators, 0x98);
    FREE_POINTER(WeightDenominators, 0x98);
    FREE_POINTER(PercentLowerBounds, 0x98);
    FREE_POINTER(PercentUpperBounds, 0x98);
}
#endif
