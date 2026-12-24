/* ABRECHNE.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "game/world_objects.h"
#include "game/animation.h"
#include "render/map_render.h"
#include "ui/finance_menu.h"
#include "ui/game_over.h"
#include "ui/high_scores.h"
#include "ui/info_box.h"
#include "game/accounting.h"

#define MAXIMUM_PERCENT 100
/* Delphi computes the new count before the cell's address. */
#define STORE_ACTOR_COUNT(Count)                                                                                       \
    (_AX = (Count), _CL = _AL, MAP_CELL(PrimaryActorTileStateMap, With->OriginTileX, With->OriginTileY) = _CL)

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010002 */
/* FRAME 2 */
uint8_t NEAR IsActorNewlyBankrupt(uint8_t ActorIndex)
{
    uint8_t Result;
    if ((ActorStatusPtr->BankruptcyEventIssued - 1)[ActorIndex] != 0)
        Result = 0;
    else if (ActorIndex == 1)
        Result = LONG_GREATER(ComputeActorNetWorth(ActorIndex), -LoanLimit) &&
                 GetFinanceAccountValue(PREVIOUS_TOTAL_ACCOUNT, FinanceMenuFormPtr) < 0;
    else
        Result = LONG_GREATER(ComputeActorNetWorth(ActorIndex), -LoanLimit) != 0;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000100a2 */
/* FRAME 8 */
int32_t NEAR SumActorSurfRentalQuantity(uint8_t ActorIndex)
{
    int32_t Result;
    AccountingTotal = 0;
    SecondChildAccountingCursor = SecondRegionChildHead;
    for (;;) {
        const TAccountingCategoryNode *With; /* with SecondChildAccountingCursor^ */
        if (SecondChildAccountingCursor == 0)
            break;
        With = SecondChildAccountingCursor;
        if (With->Kind == SURF_RENTAL_TILE_KIND && MAP_CELL(TileOwnerIdMap, With->TileX, With->TileY) == ActorIndex)
            AccountingTotal = AccountingTotal + With->AllocatedQuantity;
        SecondChildAccountingCursor = ((TAccountingCategoryNode *)SecondChildAccountingCursor)->Next;
    }
    Result = AccountingTotal;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010134 */
/* FRAME 8 */
int32_t NEAR SumActorClassZeroCountsAboveFee320(uint8_t ActorIndex)
{
    int32_t Result;
    AccountingTotal = 0;
    FirstChildAccountingCursor = FirstRegionChildHead;
    for (;;) {
        const TAccountingClassZeroNode *With; /* with FirstChildAccountingCursor^ */
        if (FirstChildAccountingCursor == 0)
            break;
        With = FirstChildAccountingCursor;
        if (MAP_CELL(TileOwnerIdMap, With->TileX, With->TileY) == ActorIndex && With->Fee > 320)
            AccountingTotal = (int32_t)With->ClassZeroCount + AccountingTotal;
        FirstChildAccountingCursor = ((TAccountingClassZeroNode *)FirstChildAccountingCursor)->Next;
    }
    Result = AccountingTotal;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000101d2 */
/* the regions' composite percentages, weighted by land tiles and rounded */
/* FRAME 16 */
int32_t NEAR ComputeWeightedRegionScore(void)
{
    int32_t Result;
    int32_t WeightedSum, TotalWeight;
    WeightedSum = 0;
    TotalWeight = 0;
    RegionAccountingCursor = RegionHead;
    for (;;) {
        const TRegionState *With; /* with RegionAccountingCursor^ */
        if (RegionAccountingCursor == 0)
            break;
        With = RegionAccountingCursor;
        WeightedSum = LONG_PRODUCT((int32_t)With->LandTileCount, (int32_t)With->CompositePercent) + WeightedSum;
        TotalWeight = (int32_t)With->LandTileCount + TotalWeight;
        RegionAccountingCursor = ((TRegionState *)RegionAccountingCursor)->Next;
    }
    Result = (TotalWeight / 2 + WeightedSum) / TotalWeight;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010297 */
#define BANKRUPT(Actor) (ActorStatusPtr->BankruptcyEventIssued[(Actor) - 1] != 0)
/* FRAME 2 */
uint8_t NEAR HasPlayerWonScenario(void)
{
    uint8_t Result, ScenarioWon;
    switch (ScenarioStateFlags[0]) {
        case 0:
            ScenarioWon = GetCalendarYear(GameCalendar) == 2056;
            break;
        case 1:
            ScenarioWon = ComputeActorNetWorth(PLAYER) >= 50000000;
            break;
        case 2:
            ScenarioWon = SumRecentFinanceHistory(PLAYER, FinanceMenuFormPtr) >= 120000;
            break;
        case 3:
            ScenarioWon = !BANKRUPT(PLAYER) && BANKRUPT(2) && BANKRUPT(3) && BANKRUPT(4) && BANKRUPT(5) &&
                          BANKRUPT(6) && BANKRUPT(7) && BANKRUPT(8);
            break;
        case 4:
            ScenarioWon = SumActorClassZeroCountsAboveFee320(PLAYER) >= 4000;
            break;
        case 5:
            ScenarioWon = SumActorSurfRentalQuantity(PLAYER) >= 4000;
            break;
        case 6:
            ScenarioWon =
                SumRecentFinanceHistory(PLAYER, FinanceMenuFormPtr) >= 12000 && ComputeWeightedRegionScore() > 70;
            break;
        case 7:
            ScenarioWon = (int)GetCalendarYear(GameCalendar) >= 2001 || ComputeActorNetWorth(PLAYER) >= 1000000;
            break;
    }
    Result = ScenarioWon;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0001042b */
/* FRAME 2 */
uint8_t NEAR HasPlayerLostScenario(void)
{
    uint8_t Result, ScenarioLost;
    switch (ScenarioStateFlags[0]) {
        case 0:
            ScenarioLost = IsActorNewlyBankrupt(PLAYER);
            if (ScenarioLost)
                ActorStatusPtr->BankruptcyEventIssued[PLAYER - 1] = 1;
            break;
        case 1:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case 2:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case 3:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case 4:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2027;
            break;
        case 5:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2007;
            break;
        case 6:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case 7:
            ScenarioLost = IsActorNewlyBankrupt(PLAYER);
            if (ScenarioLost)
                ActorStatusPtr->BankruptcyEventIssued[PLAYER - 1] = 1;
            break;
    }
    Result = ScenarioLost;
    return Result;
}
#endif
#pragma option -O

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
/* ADDRESS: MAIN 0x00010709 */
/* FRAME 4 */
int32_t NEAR InterpolateCategoryTargetValue(uint8_t Percent, int8_t CategoryIndex)
{
    int32_t Result;
    Result =
        LONG_SUM(LONG_PRODUCT(LONG_DIFFERENCE(CategoryLowerTargets[CategoryIndex], CategoryUpperTargets[CategoryIndex]),
                              (int32_t)Percent) /
                     100,
                 CategoryLowerTargets[CategoryIndex]);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010a56 */
/* FRAME 8 */
int32_t NEAR ComputeBuildingCurrentValue(TObject Node)
{
    int32_t Result;
    const TRegionChildNode *With; /* with Node^ */
    With = *(TRegionChildNode **)&Node;
    if ((int)PlacementRules[With->StructureKind].BaseScore > 0)
        Result = LONG_QUOTIENT(
            (int32_t)(int)PlacementRules[With->StructureKind].BaseScore,
            LONG_PRODUCT((uint16_t)With->WeightedTargetPercent, BuildingPrices[With->StructureKind].BasePrice));
    else
        Result = LONG_PRODUCT((uint16_t)With->Condition, BuildingPrices[With->StructureKind].BasePrice) / 127;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010b0b */
/* adds Value for every node of the list whose tile Actor owns */
#define SUM_OWNED_NODES(Cursor, Head, Value)                                                                           \
    Cursor = Head;                                                                                                     \
    for (;;) {                                                                                                         \
        if (Cursor == 0)                                                                                               \
            break;                                                                                                     \
        if (MAP_CELL(TileOwnerIdMap, Cursor->X, Cursor->Y) == ActorIndex)                                              \
            AccountingTotal = Value + AccountingTotal;                                                                 \
        Cursor = Cursor->Next;                                                                                         \
    }
#define FIRST_CHILD (*(TRegionChildNode * NEAR *)&FirstChildAccountingCursor)
#define SECOND_CHILD (*(TRegionChildNode * NEAR *)&SecondChildAccountingCursor)
/* FRAME 8 */
int32_t ComputeActorPropertyValue(uint8_t ActorIndex)
{
    int32_t Result;
    AccountingTotal = 0;
    SUM_OWNED_NODES(FIRST_CHILD, FirstRegionChildHead,
                    ComputeBuildingCurrentValue(*(TObject NEAR *)&FirstChildAccountingCursor))
    SUM_OWNED_NODES(SECOND_CHILD, SecondRegionChildHead,
                    ComputeBuildingCurrentValue(*(TObject NEAR *)&SecondChildAccountingCursor))
    PlacementValueCursor = PlacementHead;
    for (;;) {
        const TPlacementNode *With; /* with PlacementValueCursor^ */
        if (PlacementValueCursor == 0)
            break;
        With = PlacementValueCursor;
        if (MAP_CELL(TileOwnerIdMap, With->CellX, With->CellY) == ActorIndex)
            AccountingTotal = BuildingPrices[With->Kind].BasePrice + AccountingTotal;
        PlacementValueCursor = PlacementValueCursor->Next;
    }
    Result = AccountingTotal;
    return Result;
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010f37 */
#define NEUTRAL_PERCENT 50
#define BAND_COUNT 10
#define TILE_BALANCE_SCORE 24
#define WEIGHTED_MEAN_SCORE 25
#define FIRST_BAND_SCORE 32 /* the band's input, then the three category rows */
#define APPLY_SCORE(Score, Percent, Index) ApplyWeightedScoreFactor(Score, NormalizeScorePercent(Percent, Index), Index)
#define SHARE(Part, Whole) ((Part) * NEUTRAL_PERCENT / (Whole))
#define CATEGORY_SHARE(Category) SHARE(BOARD.CategoryValues[(Category) - 3], BOARD.Total)
#define BAND_SHARE(Row)                                                                                                \
    LONG_QUOTIENT(BOARD.Bands[L.BandIndex], BOARD.CategoryRows[Row].Bands[L.BandIndex] * NEUTRAL_PERCENT)
#define BOARD L.With->Boards[0]
#define CAPACITY (int32_t)(int)PlacementRules[L.WithNode->Kind].Capacity
/* FRAME 236 */
void NEAR UpdateRegionCompositeScores(TRegionState *RegionState)
{
    struct {
        TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
        TRegionState *With;                /* with RegionState^ */
        int BandIndex;
        TRegionStatisticsRow Capacity, WeightedScore;
        uint8_t Unused;
        int8_t CategoryIndex;
        TRegionStatisticsRow Transformed[3];
        int32_t TileBalance;
    } L;
    if (RegionState != 0) {
        L.With = RegionState;
        if (L.With->LandTileCount > 0) {
            L.TileBalance =
                LONG_DIFFERENCE((uint32_t)L.With->SecondaryRegionCount, (uint32_t)L.With->PalmAndFootprintCount);
            L.TileBalance =
                LONG_QUOTIENT((uint32_t)L.With->LandTileCount, L.TileBalance * NEUTRAL_PERCENT) + NEUTRAL_PERCENT;
            L.With->TileCountBalancePercent = MaxInt32(MinInt32(L.TileBalance, MAXIMUM_PERCENT), 0);
        } else
            L.With->TileCountBalancePercent = NEUTRAL_PERCENT;
        L.WeightedScore.Total = 0;
        L.Capacity.Total = 0;
        for (L.BandIndex = 0;; L.BandIndex++) {
            L.WeightedScore.Bands[L.BandIndex] = 0;
            L.Capacity.Bands[L.BandIndex] = 0;
            if (L.BandIndex == BAND_COUNT - 1)
                break;
        }
        SecondChildReferenceCursor = L.With->SecondChildReferences;
        for (;;) {
            if (SecondChildReferenceCursor == 0)
                break;
            L.WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            _AL = (ClassCategories + 1)[(int)PlacementRules[L.WithNode->Kind].ClassID];
            if (_AL == 1) {
                L.WeightedScore.Bands[L.WithNode->ValueBand] =
                    LONG_SUM(LONG_PRODUCT(CAPACITY, (uint32_t)L.WithNode->ValueBand),
                             L.WeightedScore.Bands[L.WithNode->ValueBand]);
                L.Capacity.Bands[L.WithNode->ValueBand] = LONG_SUM(CAPACITY, L.Capacity.Bands[L.WithNode->ValueBand]);
            } else if (_AL == 2) {
                L.WeightedScore.Total =
                    LONG_SUM(LONG_PRODUCT(CAPACITY, (uint32_t)L.WithNode->ValueRatioScore), L.WeightedScore.Total);
                L.Capacity.Total = LONG_SUM(CAPACITY, L.Capacity.Total);
            }
            SecondChildReferenceCursor = SecondChildReferenceCursor->Next;
        }
        if (L.Capacity.Total > 0)
            L.With->WeightedMeanPercent = L.WeightedScore.Total / L.Capacity.Total;
        else
            L.With->WeightedMeanPercent = NEUTRAL_PERCENT;
        /* each band overwrites the mean, so the last one wins */
        for (L.BandIndex = 0;; L.BandIndex++) {
            if (L.Capacity.Bands[L.BandIndex] > 0)
                L.With->WeightedMeanPercent = L.WeightedScore.Bands[L.BandIndex] / L.Capacity.Bands[L.BandIndex];
            else
                L.With->WeightedMeanPercent = NEUTRAL_PERCENT;
            if (L.BandIndex == BAND_COUNT - 1)
                break;
        }
        if (BOARD.Total > 0)
            L.With->CompositePercent = APPLY_SCORE(
                APPLY_SCORE(
                    APPLY_SCORE(
                        APPLY_SCORE(
                            APPLY_SCORE(
                                APPLY_SCORE(APPLY_SCORE(ApplyWeightedScoreFactor(
                                                            NEUTRAL_PERCENT, (uint32_t)L.With->TileCountBalancePercent,
                                                            TILE_BALANCE_SCORE),
                                                        (uint32_t)L.With->WeightedMeanPercent, WEIGHTED_MEAN_SCORE),
                                            CATEGORY_SHARE(4), 26),
                                CATEGORY_SHARE(3), 27),
                            CATEGORY_SHARE(5), 28),
                        CATEGORY_SHARE(7), 29),
                    CATEGORY_SHARE(8), 30),
                CATEGORY_SHARE(9), 31);
        else {
            L.With->CompositePercent = L.With->TileCountBalancePercent;
            ARM_ENDS();
        }
        if (BOARD.Total > 0) {
            for (L.CategoryIndex = 0;; L.CategoryIndex++) {
                RecordStore(&BOARD.CategoryRows[L.CategoryIndex], &L.Transformed[L.CategoryIndex],
                            sizeof(TRegionStatisticsRow));
                TransformStatisticsVector(&L.Transformed[L.CategoryIndex]);
                if (L.CategoryIndex == 2)
                    break;
            }
            for (L.BandIndex = 0;; L.BandIndex++) {
                if (BOARD.Bands[L.BandIndex] > 0)
                    L.With->BandCompositePercents[L.BandIndex] =
                        APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(NEUTRAL_PERCENT,
                                                                        (uint32_t)L.With->BandScoreInputs[L.BandIndex],
                                                                        FIRST_BAND_SCORE),
                                                            BAND_SHARE(0), FIRST_BAND_SCORE + 1),
                                                BAND_SHARE(1), FIRST_BAND_SCORE + 2),
                                    BAND_SHARE(2), FIRST_BAND_SCORE + 3);
                else
                    L.With->BandCompositePercents[L.BandIndex] = NEUTRAL_PERCENT;
                if (L.BandIndex == BAND_COUNT - 1)
                    break;
            }
        } else
            for (L.BandIndex = 0;; L.BandIndex++) {
                L.With->BandCompositePercents[L.BandIndex] = NEUTRAL_PERCENT;
                if (L.BandIndex == BAND_COUNT - 1)
                    break;
            }
    }
}
#undef BOARD
#undef CAPACITY
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00011848 */
#define LAST_CLEAR_GROUND_RADIUS 6
#define KEEP_IF_CLEAR()                                                                                                \
    if (IsClearGroundTileInRegion(L.RegionId, L.X, L.Y)) {                                                             \
        L.Found = 1;                                                                                                   \
        L.Result = 1;                                                                                                  \
    }
/* FRAME 20 */
/* IF CHAIN */
uint8_t NEAR FindClearGroundAroundFootprint(int AnchorY, int AnchorX, int32_t *Position)
{
    struct {
        int EndY, EndX, StartY, StartX;
        uint8_t Unused, Found;
        int Radius, Y, X;
        uint16_t RegionId;
        uint8_t UnusedToo, Result;
    } L;
    L.StartX = AnchorX;
    L.StartY = AnchorY;
    L.EndX = Footprints[MAP_CELL(StructureTileKindMap, L.StartX, L.StartY)].Width + L.StartX - 1;
    L.EndY = Footprints[MAP_CELL(StructureTileKindMap, L.StartX, L.StartY)].Height + L.StartY - 1;
    L.RegionId = GetRegionIdAtCell(L.StartX, L.StartY);
    L.Found = 0;
    L.Radius = 1;
    for (;;) {
        if (L.Found != 0 || L.Radius > LAST_CLEAR_GROUND_RADIUS)
            break;
        L.X = L.StartX - L.Radius;
        for (;;) { /* the rows above and below; each test of Found repeats the loop's, as the original does */
            if (L.Found != 0 || L.EndX + L.Radius < L.X)
                break;
            if (L.Found == 0) {
                L.Y = L.StartY - L.Radius;
                KEEP_IF_CLEAR();
            }
            if (L.Found == 0) {
                L.Y = L.EndY + L.Radius;
                KEEP_IF_CLEAR();
            }
            if (L.Found == 0)
                L.X++;
        }
        if (L.Found == 0)
            L.Y = L.StartY - L.Radius + 1;
        for (;;) { /* the columns to the left and right */
            if (L.Found != 0 || L.EndY + L.Radius - 1 < L.Y)
                break;
            if (L.Found == 0) {
                L.X = L.StartX - L.Radius;
                KEEP_IF_CLEAR();
            }
            if (L.Found == 0) {
                L.X = L.EndX + L.Radius;
                KEEP_IF_CLEAR();
            }
            if (L.Found == 0)
                L.Y++;
        }
        L.Radius++;
    }
    if (L.Found == 0)
        L.Result = 0;
    else {
        ((TPoint *)Position)->X = L.X;
        ((TPoint *)Position)->Y = L.Y;
    }
    return L.Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000119ea */
/* FRAME 8 */
void NEAR AddTouristTileNearNode(void)
{
    struct {
        TTouristTileStorageView *With; /* with FirstChildAccountingCursor^ */
        int32_t NewTilePosition;
    } L;
    L.With = FirstChildAccountingCursor;
    if (FindClearGroundAroundFootprint(L.With->AnchorTileY, L.With->AnchorTileX, &L.NewTilePosition)) {
        PlaceTouristTile(HIGH_WORD(L.NewTilePosition), LOW_WORD(L.NewTilePosition),
                         MAP_CELL(TileOwnerIdMap, L.With->AnchorTileX, L.With->AnchorTileY));
        L.With->TileCount++;
        LONG_STORE(L.NewTilePosition, &L.With->TilePositions[L.With->TileCount]);
    }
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00011b4b */
/* FRAME 4 */
void UpdateClassZeroNodeTouristTiles(void)
{
    const TAccountingClassZeroNode *With; /* with FirstChildAccountingCursor^ */
    FirstChildAccountingCursor = FirstRegionChildHeadOffset;
    for (;;) {
        if (FirstChildAccountingCursor == 0)
            break;
        With = FirstChildAccountingCursor;
        if (Random(30) == 0) {
            _AX = With->ClassZeroCount;
            if (IN_RANGE((int)_AX, 0, 2))
                AdjustStoredTouristTileCount(0);
            else if (IN_RANGE((int)_AX, 3, 10))
                AdjustStoredTouristTileCount(1);
            else if (IN_RANGE((int)_AX, 11, 30))
                AdjustStoredTouristTileCount(2);
            else if (IN_RANGE((int)_AX, 31, 60))
                AdjustStoredTouristTileCount(3);
            else if (IN_RANGE((int)_AX, 61, 110))
                AdjustStoredTouristTileCount(4);
            else
                AdjustStoredTouristTileCount(5);
        }
        FirstChildAccountingCursor = ((TAccountingClassZeroNode *)FirstChildAccountingCursor)->Next;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00014f64 */
/* the owner of the building's tile, and how many years pass between its renovations */
#define TILE_OWNER MAP_CELL(TileOwnerIdMap, L.With->X, L.With->Y)
#define OWNER_PERIOD (RenovationPeriods - 1)[TILE_OWNER]
#define REPAIR_COST ComputeBuildingRepairCost(L.With->StructureKind, L.With->Condition)
/* FRAME 6 */
void NEAR RunAnnualAccountingRollover(void)
{
    struct {
        TRegionChildNode *With; /* with FinanceMenuFormPtr^, then with FirstChildCursor^ and SecondChildCursor^ */
        uint16_t Unused;
    } L;
    L.With = (TRegionChildNode *)FinanceMenuFormPtr;
    RollFinanceAccountValues((TFinanceWindowState *)L.With);
    if (GameFeatureFlags[4] != 0)
        OpenFinanceView(1, (TFinanceWindowState *)L.With);
    FirstChildAccountingCursor = FirstRegionChildHead;
    for (;;) {
        if (FirstChildAccountingCursor == 0)
            break;
        L.With = FirstChildAccountingCursor;
        if (OWNER_PERIOD > 0 && INT_REMAINDER(OWNER_PERIOD, GetCalendarYear(GameCalendar)) == 0) {
            if (TILE_OWNER == PLAYER) {
                AdjustActorBalance(-REPAIR_COST, TILE_OWNER);
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -REPAIR_COST, FinanceMenuFormPtr);
            }
            L.With->Condition = 127;
        }
        FirstChildAccountingCursor = ((TRegionChildNode *)FirstChildAccountingCursor)->Next;
    }
    SecondChildAccountingCursor = SecondRegionChildHead;
    for (;;) {
        if (SecondChildAccountingCursor == 0)
            break;
        L.With = SecondChildAccountingCursor;
        if (OWNER_PERIOD > 0 && INT_REMAINDER(OWNER_PERIOD, GetCalendarYear(GameCalendar)) == 0) {
            if (TILE_OWNER == PLAYER) {
                AdjustActorBalance(-REPAIR_COST, TILE_OWNER);
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -REPAIR_COST, FinanceMenuFormPtr);
            }
            L.With->Condition = 127;
        }
        SecondChildAccountingCursor = ((TRegionChildNode *)SecondChildAccountingCursor)->Next;
    }
    _AX = EconomyDifficulty;
    if (_AX == 0)
        LoanLimit = LoanLimit + 100000;
    else if (_AX == 1)
        LoanLimit = LoanLimit + 50000;
    else if (_AX == 2)
        LoanLimit = LoanLimit + 10000;
}
#undef TILE_OWNER
#undef OWNER_PERIOD
#undef REPAIR_COST
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00015212 */
/* Nested in DispatchAccountingTick. */
/* FRAME 8 */
void NEAR AdvancePlacementCountdowns(uint16_t Enclosing)
{
    struct {
        TPlacementNode *Following, *Current;
    } L;
    L.Current = PlacementHead;
    for (;;) {
        if (L.Current == 0)
            break;
        L.Following = L.Current->Next;
        L.Current->TicksRemaining = L.Current->TicksRemaining - 1;
        if ((int)L.Current->TicksRemaining <= 0) {
            if (InfoBoxFormPtr->InfoBoxActive != 0 && L.Current->CellX <= LOW_INT(InfoBoxFormPtr->PackedMapPoint) &&
                L.Current->CellY <= HIGH_INT(InfoBoxFormPtr->PackedMapPoint) &&
                Footprints[L.Current->Kind].Width + L.Current->CellX > LOW_INT(InfoBoxFormPtr->PackedMapPoint) &&
                Footprints[L.Current->Kind].Height + L.Current->CellY > HIGH_INT(InfoBoxFormPtr->PackedMapPoint))
                HideInfoBox(InfoBoxFormPtr);
            CompleteTimedPlacement(*(TObject *)&L.Current);
        }
        L.Current = L.Following;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00015307 */
void DispatchAccountingTick(void)
{
    if (GetCalendarDay(GameCalendar) != AccountingDayMark) {
        AdvancePlacementCountdowns(ENCLOSING_FRAME);
        AccountingDayMark = GetCalendarDay(GameCalendar);
    } else {
        AccountingTick++;
        if (AccountingTick > 12 && GetCalendarDay(GameCalendar) == 1) {
            AccountingTick = 0;
            if (GetCalendarMonth(GameCalendar) == 1)
                RunAnnualAccountingRollover();
        }
        if (GetCalendarMonth(GameCalendar) == 1 && AccountingTick == 5)
            CheckScenarioOutcome();
        RunAccountingPhase((uint16_t)AccountingTick);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001539f */
void ReadAccountingStateFromFile(void *StateFile)
{
    BlockRead(StateFile, AccountingScoreBytes, 1, 0);
    BlockRead(StateFile, &AccountingDayMark, 2, 0);
    BlockRead(StateFile, &AccountingTick, 4, 0);
    BlockRead(StateFile, &BaseLowerTarget, 4, 0);
    BlockRead(StateFile, &BaseUpperTarget, 4, 0);
    BlockRead(StateFile, &BaseTargetRange, 4, 0);
    BlockRead(StateFile, CategoryLowerTargets, 11 * sizeof(int32_t), 0);
    BlockRead(StateFile, CategoryUpperTargets, 11 * sizeof(int32_t), 0);
    BlockRead(StateFile, AccountingSaveBlock, 384, 0);
    BlockRead(StateFile, WeightNumerators, 38 * sizeof(int32_t), 0);
    BlockRead(StateFile, WeightDenominators, 38 * sizeof(int32_t), 0);
    BlockRead(StateFile, PercentLowerBounds, 38 * sizeof(int32_t), 0);
    BlockRead(StateFile, PercentUpperBounds, 38 * sizeof(int32_t), 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000154c0 */
void WriteAccountingStateToFile(void *StateFile)
{
    BlockWrite(StateFile, AccountingScoreBytes, 1, 0);
    BlockWrite(StateFile, &AccountingDayMark, 2, 0);
    BlockWrite(StateFile, &AccountingTick, 4, 0);
    BlockWrite(StateFile, &BaseLowerTarget, 4, 0);
    BlockWrite(StateFile, &BaseUpperTarget, 4, 0);
    BlockWrite(StateFile, &BaseTargetRange, 4, 0);
    BlockWrite(StateFile, CategoryLowerTargets, 11 * sizeof(int32_t), 0);
    BlockWrite(StateFile, CategoryUpperTargets, 11 * sizeof(int32_t), 0);
    BlockWrite(StateFile, AccountingSaveBlock, 384, 0);
    BlockWrite(StateFile, WeightNumerators, 38 * sizeof(int32_t), 0);
    BlockWrite(StateFile, WeightDenominators, 38 * sizeof(int32_t), 0);
    BlockWrite(StateFile, PercentLowerBounds, 38 * sizeof(int32_t), 0);
    BlockWrite(StateFile, PercentUpperBounds, 38 * sizeof(int32_t), 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000155ee */
#define READ_BOUND(Table) LONG_STORE(ReadInteger(L.DataFile), &Table[L.BoundIndex])
#define READ_CATEGORY_TARGETS(Table)                                                                                   \
    for (AccountingCategoryIndex = 0;; AccountingCategoryIndex++) {                                                    \
        LONG_STORE(ReadInteger(L.DataFile), &Table[AccountingCategoryIndex]);                                          \
        ReadEnd(L.DataFile);                                                                                           \
        if (AccountingCategoryIndex == 9)                                                                              \
            break;                                                                                                     \
    }
/* FRAME 514 */
void LoadAccountingTablesFromFile(void)
{
    struct {
        uint8_t Temp[256], UnusedByte;
        int8_t BoundIndex;
        TText DataFile;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x55E1)), L.Temp)); /* abrechne.dat */
    ResetText(L.DataFile);
    for (L.BoundIndex = 0;; L.BoundIndex++) {
        ReadLnEnd(L.DataFile); /* each value follows a line of comment */
        READ_BOUND(WeightNumerators);
        ReadEnd(L.DataFile);
        READ_BOUND(WeightDenominators);
        ReadEnd(L.DataFile);
        READ_BOUND(PercentLowerBounds);
        ReadEnd(L.DataFile);
        READ_BOUND(PercentUpperBounds);
        ReadLnEnd(L.DataFile);
        if (L.BoundIndex == 37)
            break;
    }
    ReadLnEnd(L.DataFile);
    BaseLowerTarget = ReadInteger(L.DataFile);
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    BaseUpperTarget = ReadInteger(L.DataFile);
    ReadLnEnd(L.DataFile);
    BaseTargetRange = BaseUpperTarget - BaseLowerTarget;
    ReadLnEnd(L.DataFile);
    READ_CATEGORY_TARGETS(CategoryLowerTargets)
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    READ_CATEGORY_TARGETS(CategoryUpperTargets)
    CloseText(L.DataFile);
}
#endif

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
