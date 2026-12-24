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
#include "ui/overview_map.h"
#include "ui/top_menu.h"
#include "game/construction.h"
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
    while (SecondChildAccountingCursor != 0) {
        const TAccountingCategoryNode *With; /* with SecondChildAccountingCursor^ */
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
    while (FirstChildAccountingCursor != 0) {
        const TAccountingClassZeroNode *With; /* with FirstChildAccountingCursor^ */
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
    while (RegionAccountingCursor != 0) {
        const TRegionState *With; /* with RegionAccountingCursor^ */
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00010512 */
/* FRAME 512 */
void NEAR CheckScenarioOutcome(void)
{
    if (EndingFinanceColorState[1] == 0) {
        if (HasPlayerWonScenario()) {
            EndingFinanceColorState[1] = 1;
            if (ScenarioStateFlags[1] == 0 && EndingFinanceColorState[0] == 0) {
                uint8_t DateText[256], NetWorthText[256];
                EndingRatingScore = ComputePlayerRatingScore(PLAYER);
                RecordCurrentHighScore(FirstOwnerDisplayName, (DateToStr(DateText, Date()), DateText),
                                       (FormatScaledInteger(NetWorthText, ComputeActorNetWorth(PLAYER)), NetWorthText),
                                       EndingRatingScore, HighscoreFormPtr);
                EndingHasRecordedHighScore = 1;
            } else {
                EndingHasRecordedHighScore = 0;
                EndingRatingScore = 0;
            }
            ShowGameOutcomeMovie(EndingFormPtr);
            ARM_ENDS();
        } else if (HasPlayerLostScenario()) {
            EndingFinanceColorState[1] = 0;
            EndingRatingScore = 0;
            EndingHasRecordedHighScore = 0;
            ShowGameOutcomeMovie(EndingFormPtr);
        }
    }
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
    while (Cursor != 0) {                                                                                              \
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
    while (PlacementValueCursor != 0) {
        const TPlacementNode *With; /* with PlacementValueCursor^ */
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
        for (SecondChildReferenceCursor = L.With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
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
    while (L.Found == 0 && L.Radius <= LAST_CLEAR_GROUND_RADIUS) {
        L.X = L.StartX - L.Radius;
        /* the rows above and below; each test of Found repeats the loop's, as the original does */
        while (L.Found == 0 && L.EndX + L.Radius >= L.X) {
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
        while (L.Found == 0 && L.EndY + L.Radius - 1 >= L.Y) { /* the columns to the left and right */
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
    for (FirstChildAccountingCursor = FirstRegionChildHeadOffset; FirstChildAccountingCursor != 0;
         FirstChildAccountingCursor = ((TAccountingClassZeroNode *)FirstChildAccountingCursor)->Next) {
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
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00011bf7 */
/* VALUE ARGS */ extern void NEAR UpdateRegionCompositeScores(TRegionState *RegionState);
/* the ledger's rows: a class's income and upkeep, then the other charges */
#define CLASS_0_INCOME 0
#define CLASS_1_INCOME 1
#define CLASS_2_INCOME 2
#define CLASS_3_INCOME 3
#define CLASS_0_UPKEEP 4
#define CLASS_1_UPKEEP 5
#define CLASS_2_UPKEEP 6
#define CLASS_3_UPKEEP 7
#define COMPANY_CHARGE 8
#define PROPERTY_CHARGE 9
#define LOAN_INTEREST 10
#define BALANCE_CHANGE 11
#define LEDGER(Row) OwnerLedger[Row][AccountingLoopIndex]
#define OWNER_LEDGER(Row) OwnerLedger[Row][OWNER(With)]
#define LAST_ACTOR ActorCountBytes[1]
#define ACTOR_LIQUIDATION_EVENT 10
#define OWNER(Node) MAP_CELL(TileOwnerIdMap, (Node)->TileX, (Node)->TileY)
#define CAPACITY(Node) (int32_t)(int)PlacementRules[(Node)->Kind].Capacity
#define NODE_CLASS(Node) (ClassCategories + 1)[(int)PlacementRules[(Node)->Kind].ClassID]
#define LAST_TILE_X(Node) (Footprints[(Node)->Kind].Width + (Node)->TileX - 1)
#define LAST_TILE_Y(Node) (Footprints[(Node)->Kind].Height + (Node)->TileY - 1)
/* Score, weighted by the owner's rating and advertising and by the tourist wave */
#define OWNER_SCORES(Score, Index)                                                                                     \
    APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(Score, (uint32_t)(ActorStatusPtr->Ratings - 1)[OWNER(L.WithNode)], Index),     \
                            (uint32_t)(ActorStatusPtr->AdvertisingLevels - 1)[OWNER(L.WithNode)], (Index) + 1),        \
                (uint32_t)GlobalStatistics->WaveValue, (Index) + 2)
/* phase 2 */
static void ClearLedger(void)
{
    int Last;
    Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            LEDGER(CLASS_0_INCOME) = 0;
            LEDGER(CLASS_1_INCOME) = 0;
            LEDGER(CLASS_2_INCOME) = 0;
            LEDGER(CLASS_3_INCOME) = 0;
            LEDGER(CLASS_0_UPKEEP) = 0;
            LEDGER(CLASS_1_UPKEEP) = 0;
            LEDGER(CLASS_2_UPKEEP) = 0;
            LEDGER(CLASS_3_UPKEEP) = 0;
            LEDGER(COMPANY_CHARGE) = 0;
            LEDGER(PROPERTY_CHARGE) = 0;
            LEDGER(LOAN_INTEREST) = 0;
            LEDGER(BALANCE_CHANGE) = 0;
            if (AccountingLoopIndex == Last)
                break;
        }
}

/* phase 4: advertising, property and loans */
static void ChargeCompanies(void)
{
    int Last;
    OwnerLedger[COMPANY_CHARGE][PLAYER] = ComputeActorCompanyCharge(PLAYER);
    OwnerLedger[PROPERTY_CHARGE][PLAYER] = -ComputeSelectedPropertyValueCharge();
    OwnerLedger[LOAN_INTEREST][PLAYER] = GetActorLoanInterestCharge(PLAYER);
    Last = LAST_ACTOR;
    _AX = 2;
    if ((int)_AX <= Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            LEDGER(LOAN_INTEREST) = GetActorLoanInterestCharge(AccountingLoopIndex) / 6;
            if (AccountingLoopIndex == Last)
                break;
        }
    OwnerLedger[PROPERTY_CHARGE][PLAYER] = OwnerLedger[PROPERTY_CHARGE][PLAYER] - AnnualFixedCharge;
    Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            AccountingTotal = -LEDGER(LOAN_INTEREST) + LEDGER(PROPERTY_CHARGE) - LEDGER(COMPANY_CHARGE);
            LEDGER(BALANCE_CHANGE) = LEDGER(BALANCE_CHANGE) + AccountingTotal;
            AdjustActorBalance(AccountingTotal, AccountingLoopIndex);
            if (AccountingLoopIndex == Last)
                break;
        }
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 9, -OwnerLedger[COMPANY_CHARGE][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 10, -OwnerLedger[LOAN_INTEREST][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, OwnerLedger[PROPERTY_CHARGE][PLAYER], FinanceMenuFormPtr);
    RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
}

/* phase 6: the capacity of class 0, by fee band */
static void SumClassZeroCapacity(void)
{
    struct {
        TAccountingClassZeroNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
        TRegionState *With;                 /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        L.With->Boards[0].Total = 0;
        for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
            L.With->Boards[0].Bands[AccountingLoopIndex] = 0;
            if (AccountingLoopIndex == BAND_COUNT - 1)
                break;
        }
        for (FirstChildReferenceCursor = L.With->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            L.WithNode = (TAccountingClassZeroNode *)FirstChildReferenceCursor->Child;
            L.With->Boards[0].Bands[QuantizeBaseValueBand(L.WithNode->Fee)] =
                LONG_SUM(L.With->Boards[0].Bands[QuantizeBaseValueBand(L.WithNode->Fee)], CAPACITY(L.WithNode));
        }
        for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
            L.With->Boards[0].Total = L.With->Boards[0].Bands[AccountingLoopIndex] + L.With->Boards[0].Total;
            if (AccountingLoopIndex == BAND_COUNT - 1)
                break;
        }
    }
}

/* phase 8 */
static void UpdateRegionScores(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        const TRegionState *With = RegionAccountingCursor;
        (void)With;
        UpdateRegionCompositeScores(RegionAccountingCursor);
    }
}

/* phase 10 */
static void ClearRegionTotals(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TRegionState *With = RegionAccountingCursor;
        With->RequestedTotal = 0;
        With->AllowedTotal = 0;
    }
}

/* phase 12 */
static void WeighClassZeroTargets(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        TAccountingClassZeroNode *With = ClassZeroCursor;
        With->WeightedTargetPercent = APPLY_SCORE(
            APPLY_SCORE(APPLY_SCORE((int32_t)(int)PlacementRules[With->Kind].BaseScore, (uint32_t)With->Condition, 0),
                        (uint32_t)With->DistanceLookupValue, 1),
            (uint32_t)GetCoarseMapValue(With->TileX, With->TileY), 2);
    }
}

/* phase 14 */
static void RateClassZeroValues(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        TAccountingClassZeroNode *With = ClassZeroCursor;
        With->ValueRatioScore = ComputeBaseValueRatioScore(With->Fee, With->WeightedTargetPercent);
    }
}

/* phase 16 */
static void RequestClassZero(void)
{
    struct {
        TAccountingClassZeroNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
        TRegionState *With;                 /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        for (FirstChildReferenceCursor = L.With->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            L.WithNode = (TAccountingClassZeroNode *)FirstChildReferenceCursor->Child;
            FirstWeightedScore =
                OWNER_SCORES(ApplyWeightedScoreFactor(
                                 ApplyWeightedScoreFactor(NEUTRAL_PERCENT, (uint32_t)L.With->CompositePercent, 3),
                                 (uint32_t)L.With->BandCompositePercents[QuantizeBaseValueBand(L.WithNode->Fee)], 4),
                             5);
            SecondWeightedScore = ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor((uint32_t)AccountingScoreBytes[0], FirstWeightedScore, 9),
                (uint32_t)L.WithNode->ValueRatioScore, 8);
            L.WithNode->RequestedQuantity = MinInt32(
                CAPACITY(L.WithNode), (CAPACITY(L.WithNode) * SecondWeightedScore + NEUTRAL_PERCENT) / MAXIMUM_PERCENT);
        }
    }
}

/* phase 18 */
static void SumRequests(void)
{
    struct {
        TAccountingClassZeroNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
        TRegionState *Unused;
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        for (FirstChildReferenceCursor = RegionAccountingCursor->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            L.WithNode = (TAccountingClassZeroNode *)FirstChildReferenceCursor->Child;
            RegionAccountingCursor->RequestedTotal =
                RegionAccountingCursor->RequestedTotal + L.WithNode->RequestedQuantity;
        }
    }
}

/* phase 20: a region allows no more guests than it has places of category 6 */
static void LimitRequests(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TRegionState *With = RegionAccountingCursor;
        With->AllowedTotal = MinInt32(With->Boards[0].CategoryValues[6 - 3], With->RequestedTotal);
    }
}

/* phase 22: shares the allowed total out in proportion, carrying the remainder */
static void AllocateClassZero(void)
{
    struct {
        TAccountingClassZeroNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
        TRegionState *With;                 /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        FirstChildReferenceCursor = L.With->FirstChildReferences;
        AccountingRemainder = 0;
        for (; FirstChildReferenceCursor != 0; FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            L.WithNode = (TAccountingClassZeroNode *)FirstChildReferenceCursor->Child;
            if (L.With->AllowedTotal < L.With->RequestedTotal) {
                if (L.With->RequestedTotal > 0) {
                    AccountingTotal = L.WithNode->RequestedQuantity * RegionAccountingCursor->AllowedTotal;
                    AccountingRemainder =
                        AccountingTotal % RegionAccountingCursor->RequestedTotal + AccountingRemainder;
                    L.WithNode->ClassZeroCount = AccountingTotal / RegionAccountingCursor->RequestedTotal;
                    if (AccountingRemainder >= RegionAccountingCursor->RequestedTotal) {
                        L.WithNode->ClassZeroCount++;
                        AccountingRemainder = AccountingRemainder - RegionAccountingCursor->RequestedTotal;
                    }
                    L.WithNode->ClassZeroCount = MinInt32((int32_t)L.WithNode->ClassZeroCount, CAPACITY(L.WithNode));
                } else
                    L.WithNode->ClassZeroCount = 0;
            } else
                L.WithNode->ClassZeroCount = L.WithNode->RequestedQuantity;
        }
    }
}

/* phase 24: does nothing */
static void VisitClassZero(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        const TAccountingClassZeroNode *With = ClassZeroCursor;
        if (OWNER(With) == PLAYER)
            ARM_ENDS();
    }
}

/* phase 26 */
static void EarnClassZeroFees(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        const TAccountingClassZeroNode *With = ClassZeroCursor;
        if ((int)PlacementRules[With->Kind].ClassID == 0) {
            LONG_STORE(LONG_SUM((int32_t)With->ClassZeroCount * With->Fee, OWNER_LEDGER(CLASS_0_INCOME)),
                       &OWNER_LEDGER(CLASS_0_INCOME));
            ARM_ENDS();
        } else
            LONG_STORE(LONG_SUM((int32_t)With->ClassZeroCount * With->Fee, OWNER_LEDGER(CLASS_1_INCOME)),
                       &OWNER_LEDGER(CLASS_1_INCOME));
    }
}

/* phase 28 */
static void PayClassZeroUpkeep(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        const TAccountingClassZeroNode *With = ClassZeroCursor;
        if ((int)PlacementRules[With->Kind].ClassID == 0) {
            LONG_STORE(LONG_SUM(BuildingPrices[With->Kind].MaintenanceCost, OWNER_LEDGER(CLASS_0_UPKEEP)),
                       &OWNER_LEDGER(CLASS_0_UPKEEP));
            ARM_ENDS();
        } else
            LONG_STORE(LONG_SUM(BuildingPrices[With->Kind].MaintenanceCost, OWNER_LEDGER(CLASS_1_UPKEEP)),
                       &OWNER_LEDGER(CLASS_1_UPKEEP));
    }
}

/* Sets the rating of a building's tiles to AccountingTileRating; redraws them when it reaches another ten. */
static void ShowTileRating(const TAccountingClassZeroNode *With)
{
    struct {
        int LastY, LastX;
        const void *Caller; /* the caller's `with` pointer */
    } L;
    if (RIGHT_FIRST(_SI, AccountingTileRating / 10, !=, (int)MAP_CELL(TileRatingMap, With->TileX, With->TileY) / 10))
        AccountingRatingBandChanged = 1;
    else
        AccountingRatingBandChanged = 0;
    L.LastX = LAST_TILE_X(With);
    _AX = With->TileX;
    if ((int)_AX <= L.LastX)
        for (AccountingFootprintX = _AX;; AccountingFootprintX++) {
            L.LastY = LAST_TILE_Y(With);
            _AX = With->TileY;
            if ((int)_AX <= L.LastY)
                for (AccountingFootprintY = _AX;; AccountingFootprintY++) {
                    _CL = AccountingTileRating;
                    MAP_CELL(TileRatingMap, AccountingFootprintX, AccountingFootprintY) = _CL;
                    if (AccountingFootprintY == L.LastY)
                        break;
                }
            if (AccountingFootprintX == L.LastX)
                break;
        }
    if (AccountingRatingBandChanged != 0) {
        RefreshOverviewTileRatingArea(With->TileX, With->TileY, LAST_TILE_X(With), LAST_TILE_Y(With),
                                      OverviewMapFormPtr);
        if (MapOverlayFlags[1] != 0)
            RedrawMapBetweenPoints(With->TileX, With->TileY, LAST_TILE_X(With), LAST_TILE_Y(With));
    }
}

/* phase 30 */
static void RateClassZeroTiles(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        const TAccountingClassZeroNode *With = ClassZeroCursor;
        AccountingTileRating =
            INT_QUOTIENT((int)PlacementRules[With->Kind].Capacity, With->ClassZeroCount * MAXIMUM_PERCENT);
        ShowTileRating(With);
    }
}

/* phase 32 */
static void SettleClassZero(void)
{
    int Last;
    Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            AccountingTotal =
                LEDGER(CLASS_0_INCOME) - LEDGER(CLASS_0_UPKEEP) + LEDGER(CLASS_1_INCOME) - LEDGER(CLASS_1_UPKEEP);
            LEDGER(BALANCE_CHANGE) = LEDGER(BALANCE_CHANGE) + AccountingTotal;
            AdjustActorBalance(AccountingTotal, AccountingLoopIndex);
            if (AccountingLoopIndex == Last)
                break;
        }
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT, OwnerLedger[CLASS_0_INCOME][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 4, -OwnerLedger[CLASS_0_UPKEEP][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 1, OwnerLedger[CLASS_1_INCOME][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 5, -OwnerLedger[CLASS_1_UPKEEP][PLAYER], FinanceMenuFormPtr);
    RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
}

/* phase 34: the guests, by fee band */
static void CountGuestsByBand(void)
{
    struct {
        TAccountingClassZeroNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
        TRegionState *With;                 /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
            L.With->Boards[1].Bands[AccountingLoopIndex] = 0;
            if (AccountingLoopIndex == BAND_COUNT - 1)
                break;
        }
        for (FirstChildReferenceCursor = L.With->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            L.WithNode = (TAccountingClassZeroNode *)FirstChildReferenceCursor->Child;
            AccountingValueBandIndex = QuantizeBaseValueBand(L.WithNode->Fee);
            LONG_STORE(LONG_SUM((int32_t)L.WithNode->ClassZeroCount,
                                RegionAccountingCursor->Boards[1].Bands[AccountingValueBandIndex]),
                       &RegionAccountingCursor->Boards[1].Bands[AccountingValueBandIndex]);
        }
    }
}

/* phase 36 */
static void SumGuests(void)
{
    TRegionStatistics *With; /* with RegionAccountingCursor^.Boards[1] */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = &RegionAccountingCursor->Boards[1];
        With->Total = 0;
        for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
            With->Total = With->Bands[AccountingLoopIndex] + With->Total;
            if (AccountingLoopIndex == BAND_COUNT - 1)
                break;
        }
    }
}

/* phase 38 */
static void SumGlobalGuests(void)
{
    union {
        TRegionStatistics *WithBoard; /* with GlobalStatistics^.SecondBoard */
        TRegionState *WithRegion;     /* with RegionAccountingCursor^ */
    } L;
    L.WithBoard = &GlobalStatistics->SecondBoard;
    L.WithBoard->Total = 0;
    for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
        L.WithBoard->Bands[AccountingLoopIndex] = 0;
        if (AccountingLoopIndex == BAND_COUNT - 1)
            break;
    }
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.WithRegion = RegionAccountingCursor;
        GlobalStatistics->SecondBoard.Total = GlobalStatistics->SecondBoard.Total + L.WithRegion->Boards[1].Total;
        for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
            LONG_STORE(LONG_SUM(L.WithRegion->Boards[1].Bands[AccountingLoopIndex],
                                GlobalStatistics->SecondBoard.Bands[AccountingLoopIndex]),
                       &GlobalStatistics->SecondBoard.Bands[AccountingLoopIndex]);
            if (AccountingLoopIndex == BAND_COUNT - 1)
                break;
        }
    }
}

/* phase 40 */
static void CountActorGuests(void)
{
    for (AccountingLoopIndex = 1;; AccountingLoopIndex++) {
        SetActorClassZeroCount(0, AccountingLoopIndex);
        if (AccountingLoopIndex == 8)
            break;
    }
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        const TAccountingClassZeroNode *With = ClassZeroCursor;
        SetActorClassZeroCount(LONG_SUM(GetActorClassZeroCount(OWNER(With)), (int32_t)With->ClassZeroCount),
                               OWNER(With));
    }
}

/* phase 50 */
static void CopyGuests(void)
{
    TRegionState *With; /* with RegionAccountingCursor^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        RecordStore(&With->Boards[1], &With->Boards[2], sizeof(TRegionStatisticsRow));
    }
}

/* phase 52 */
static void TransformGuests(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TransformStatisticsVector(&RegionAccountingCursor->Boards[2]);
    }
}

/* phase 54 */
static void WeighCategoryTargets(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        With->WeightedTargetPercent = APPLY_SCORE(
            APPLY_SCORE(APPLY_SCORE((int32_t)(int)PlacementRules[With->Kind].BaseScore, (uint32_t)With->Condition, 10),
                        (uint32_t)With->DistanceLookupValue, 11),
            (uint32_t)GetCoarseMapValue(With->TileX, With->TileY), 12);
    }
}

/* phase 56: the monthly price of a place */
static void RateCategoryValues(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        With->ValueRatioScore = ComputeCategoryValueRatioScore(
            LONG_QUOTIENT(LONG_PRODUCT(30, CAPACITY(With)), With->Price * MAXIMUM_PERCENT), With->WeightedTargetPercent,
            GetTileStatisticsCategory(With->Kind));
        With->ValueBand =
            QuantizeCategoryValueBand(LONG_QUOTIENT(LONG_PRODUCT(30, CAPACITY(With)), With->Price * MAXIMUM_PERCENT),
                                      GetTileStatisticsCategory(With->Kind));
    }
}

/* phase 57: the capacity of the other classes, by category */
static void SumCategoryCapacity(void)
{
    struct {
        TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
        TRegionState *With;                /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        ClearAccountingBoardTail(&L.With->Boards[0]);
        for (SecondChildReferenceCursor = L.With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            L.WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            if (NODE_CLASS(L.WithNode) == 1)
                L.With->Boards[0]
                    .CategoryRows[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)]
                    .Bands[L.WithNode->ValueBand] =
                    LONG_SUM(L.With->Boards[0]
                                 .CategoryRows[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)]
                                 .Bands[L.WithNode->ValueBand],
                             CAPACITY(L.WithNode));
            else if (NODE_CLASS(L.WithNode) == 2)
                (L.With->Boards[0].CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)] = LONG_SUM(
                    (L.With->Boards[0].CategoryValues - 3)[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)],
                    CAPACITY(L.WithNode));
        }
        for (AccountingCategoryIndex = 0;; AccountingCategoryIndex++) {
            for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
                L.With->Boards[0].CategoryRows[AccountingCategoryIndex].Total =
                    LONG_SUM(L.With->Boards[0].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex],
                             L.With->Boards[0].CategoryRows[AccountingCategoryIndex].Total);
                if (AccountingLoopIndex == BAND_COUNT - 1)
                    break;
            }
            if (AccountingCategoryIndex == 2)
                break;
        }
    }
}

/* phase 58 */
static void RequestCategories(void)
{
    struct {
        TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
        TRegionState *With;                /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        for (SecondChildReferenceCursor = L.With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            L.WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            if (NODE_CLASS(L.WithNode) == 1) {
                FirstWeightedScore = OWNER_SCORES(
                    APPLY_SCORE(APPLY_SCORE(NEUTRAL_PERCENT,
                                            (uint32_t)ComputeClampedHalfPercentRatio(
                                                L.With->Boards[2].Total,
                                                L.With->Boards[0]
                                                    .CategoryRows[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)]
                                                    .Total),
                                            13),
                                (uint32_t)ComputeClampedHalfPercentRatio(
                                    L.With->Boards[2].Bands[L.WithNode->ValueBand],
                                    L.With->Boards[0]
                                        .CategoryRows[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)]
                                        .Bands[L.WithNode->ValueBand]),
                                14),
                    15);
                ARM_ENDS();
            } else
                FirstWeightedScore = OWNER_SCORES(
                    APPLY_SCORE(NEUTRAL_PERCENT,
                                (uint32_t)ComputeClampedHalfPercentRatio(
                                    L.With->Boards[2].Total, (L.With->Boards[0].CategoryValues -
                                                              3)[(int8_t)GetTileStatisticsCategory(L.WithNode->Kind)]),
                                18),
                    19);
            SecondWeightedScore = ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor((uint32_t)AccountingScoreBytes[0], (uint32_t)L.WithNode->ValueRatioScore, 22),
                FirstWeightedScore, 23);
            L.WithNode->RequestedQuantity = MinInt32(
                CAPACITY(L.WithNode), (CAPACITY(L.WithNode) * SecondWeightedScore + NEUTRAL_PERCENT) / MAXIMUM_PERCENT);
        }
    }
}

/* phase 60 */
static void ClearCategoryRequests(void)
{
    TRegionState *With; /* with RegionAccountingCursor^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        ClearAccountingBoardTail(&With->Boards[2]);
        ClearAccountingBoardTail(&With->Boards[3]);
    }
}

/* phase 62 */
static void SumCategoryRequests(void)
{
    struct {
        TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
        TRegionState *With;                /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        for (SecondChildReferenceCursor = L.With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            L.WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            AccountingCategoryIndex = GetTileStatisticsCategory(L.WithNode->Kind);
            _AL = NODE_CLASS(L.WithNode);
            if (_AL == 1) {
                LONG_STORE(L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Total +
                               L.WithNode->RequestedQuantity,
                           &L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Total);
                LONG_STORE(L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand] +
                               L.WithNode->RequestedQuantity,
                           &L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand]);
            } else if (_AL == 2)
                LONG_STORE((L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex] +
                               L.WithNode->RequestedQuantity,
                           &(L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex]);
        }
    }
}

/* phase 64: guests a band cannot serve ask in the next lower one */
static void AllowBandRequests(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TRegionState *With = RegionAccountingCursor;
        for (AccountingCategoryIndex = 0;; AccountingCategoryIndex++) {
            AccountingRemainder = 0;
            for (AccountingLoopIndex = BAND_COUNT - 1;; AccountingLoopIndex--) {
                With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex] =
                    MinInt32(With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex],
                             With->Boards[2].Bands[AccountingLoopIndex] + AccountingRemainder);
                AccountingRemainder =
                    LONG_DIFFERENCE(With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex],
                                    With->Boards[2].Bands[AccountingLoopIndex] + AccountingRemainder);
                if (AccountingLoopIndex == 0)
                    break;
            }
            if (AccountingCategoryIndex == 2)
                break;
        }
    }
}

/* phase 66 */
static void AllowCategoryRequests(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TRegionState *With = RegionAccountingCursor;
        for (AccountingCategoryIndex = 3;; AccountingCategoryIndex++) {
            _AL = AccountingCategoryIndex;
            if (_AL == 7 || _AL == 9 || _AL == 8 || _AL == 6) {
                (With->Boards[3].CategoryValues - 3)[AccountingCategoryIndex] =
                    MinInt32((With->Boards[0].CategoryValues - 3)[AccountingCategoryIndex], With->Boards[2].Total);
                ARM_ENDS();
            } else
                (With->Boards[3].CategoryValues - 3)[AccountingCategoryIndex] =
                    MinInt32((With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex], With->Boards[2].Total);
            if (AccountingCategoryIndex == 9)
                break;
        }
    }
}

/* phase 68: as phase 22, with a remainder for each category and band */
static void AllocateCategories(void)
{
    struct {
        TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
        TRegionState *With;                /* with RegionAccountingCursor^ */
    } L;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        L.With = RegionAccountingCursor;
        for (AccountingCategoryIndex = 0;; AccountingCategoryIndex++) {
            for (AccountingLoopIndex = 0;; AccountingLoopIndex++) {
                CategoryBandRemainders[AccountingCategoryIndex][AccountingLoopIndex] = 0;
                if (AccountingLoopIndex == BAND_COUNT - 1)
                    break;
            }
            if (AccountingCategoryIndex == 2)
                break;
        }
        for (AccountingCategoryIndex = 3;; AccountingCategoryIndex++) {
            CategoryRemainders[AccountingCategoryIndex] = 0;
            if (AccountingCategoryIndex == 9)
                break;
        }
        for (SecondChildReferenceCursor = L.With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            L.WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            if (!IN_SET(ResetAmountBuildingKinds, L.WithNode->Kind) &&
                !IN_SET(RevenueRateCappedBuildingKinds, L.WithNode->Kind)) {
                AccountingCategoryIndex = GetTileStatisticsCategory(L.WithNode->Kind);
                _AL = NODE_CLASS(L.WithNode);
                if (_AL == 1) {
                    if (LONG_EQUAL(
                            L.With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand],
                            L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand]))
                        L.WithNode->AllocatedQuantity = L.WithNode->RequestedQuantity;
                    else if (L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand] > 0) {
                        AccountingTotal =
                            L.With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand] *
                            L.WithNode->RequestedQuantity;
                        LONG_STORE(LONG_SUM(AccountingTotal % L.With->Boards[2]
                                                                  .CategoryRows[AccountingCategoryIndex]
                                                                  .Bands[L.WithNode->ValueBand],
                                            CategoryBandRemainders[AccountingCategoryIndex][L.WithNode->ValueBand]),
                                   &CategoryBandRemainders[AccountingCategoryIndex][L.WithNode->ValueBand]);
                        L.WithNode->AllocatedQuantity =
                            AccountingTotal /
                            L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand];
                        if (LONG_AT_LEAST(
                                L.With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[L.WithNode->ValueBand],
                                CategoryBandRemainders[AccountingCategoryIndex][L.WithNode->ValueBand])) {
                            L.WithNode->AllocatedQuantity++;
                            LONG_STORE(
                                LONG_DIFFERENCE(L.With->Boards[2]
                                                    .CategoryRows[AccountingCategoryIndex]
                                                    .Bands[L.WithNode->ValueBand],
                                                CategoryBandRemainders[AccountingCategoryIndex][L.WithNode->ValueBand]),
                                &CategoryBandRemainders[AccountingCategoryIndex][L.WithNode->ValueBand]);
                        }
                        L.WithNode->AllocatedQuantity = MinInt32(L.WithNode->AllocatedQuantity, CAPACITY(L.WithNode));
                    }
                } else if (_AL == 2) {
                    if (LONG_EQUAL((L.With->Boards[3].CategoryValues - 3)[AccountingCategoryIndex],
                                   (L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex]))
                        L.WithNode->AllocatedQuantity = L.WithNode->RequestedQuantity;
                    else if ((L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex] > 0) {
                        AccountingTotal = (L.With->Boards[3].CategoryValues - 3)[AccountingCategoryIndex] *
                                          L.WithNode->RequestedQuantity;
                        LONG_STORE(
                            LONG_SUM(AccountingTotal % (L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex],
                                     CategoryRemainders[AccountingCategoryIndex]),
                            &CategoryRemainders[AccountingCategoryIndex]);
                        L.WithNode->AllocatedQuantity =
                            AccountingTotal / (L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex];
                        if (LONG_AT_LEAST((L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex],
                                          CategoryRemainders[AccountingCategoryIndex])) {
                            L.WithNode->AllocatedQuantity++;
                            LONG_STORE(LONG_DIFFERENCE((L.With->Boards[2].CategoryValues - 3)[AccountingCategoryIndex],
                                                       CategoryRemainders[AccountingCategoryIndex]),
                                       &CategoryRemainders[AccountingCategoryIndex]);
                        }
                        L.WithNode->AllocatedQuantity = MinInt32(L.WithNode->AllocatedQuantity, CAPACITY(L.WithNode));
                    }
                }
            }
        }
    }
}

/* phase 70 */
static void RateCategoryCapacity(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        With->CapacityPercent = LONG_QUOTIENT(CAPACITY(With), With->AllocatedQuantity * MAXIMUM_PERCENT);
    }
}

/* phase 72 */
static void RateCategoryTiles(void)
{
    TAccountingCategoryNode *With; /* with SecondChildAccountingCursor^ */
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        With = CategoryCursor;
        AccountingTileRating = With->CapacityPercent;
        ShowTileRating((TAccountingClassZeroNode *)With);
    }
}

/* phase 74 */
static void EarnCategoryPrices(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        const TAccountingCategoryNode *With = CategoryCursor;
        if ((int)PlacementRules[With->Kind].ClassID == 2) {
            LONG_STORE(
                LONG_SUM(LONG_QUOTIENT(MAXIMUM_PERCENT,
                                       LONG_PRODUCT(With->Price, (uint32_t)With->CapacityPercent) + NEUTRAL_PERCENT),
                         OWNER_LEDGER(CLASS_2_INCOME)),
                &OWNER_LEDGER(CLASS_2_INCOME));
            ARM_ENDS();
        } else
            LONG_STORE(
                LONG_SUM(LONG_QUOTIENT(MAXIMUM_PERCENT,
                                       LONG_PRODUCT(With->Price, (uint32_t)With->CapacityPercent) + NEUTRAL_PERCENT),
                         OWNER_LEDGER(CLASS_3_INCOME)),
                &OWNER_LEDGER(CLASS_3_INCOME));
    }
}

/* phase 76 */
static void PayCategoryUpkeep(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        const TAccountingCategoryNode *With = CategoryCursor;
        if ((int)PlacementRules[With->Kind].ClassID == 2) {
            LONG_STORE(LONG_SUM(BuildingPrices[With->Kind].MaintenanceCost, OWNER_LEDGER(CLASS_2_UPKEEP)),
                       &OWNER_LEDGER(CLASS_2_UPKEEP));
            ARM_ENDS();
        } else
            LONG_STORE(LONG_SUM(BuildingPrices[With->Kind].MaintenanceCost, OWNER_LEDGER(CLASS_3_UPKEEP)),
                       &OWNER_LEDGER(CLASS_3_UPKEEP));
    }
}

/* phase 78 */
static void SettleCategories(void)
{
    int Last;
    Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            AccountingTotal =
                LEDGER(CLASS_2_INCOME) - LEDGER(CLASS_2_UPKEEP) + LEDGER(CLASS_3_INCOME) - LEDGER(CLASS_3_UPKEEP);
            LEDGER(BALANCE_CHANGE) = LEDGER(BALANCE_CHANGE) + AccountingTotal;
            AdjustActorBalance(AccountingTotal, AccountingLoopIndex);
            if (AccountingLoopIndex == Last)
                break;
        }
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 2, OwnerLedger[CLASS_2_INCOME][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 6, -OwnerLedger[CLASS_2_UPKEEP][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 3, OwnerLedger[CLASS_3_INCOME][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 7, -OwnerLedger[CLASS_3_UPKEEP][PLAYER], FinanceMenuFormPtr);
    RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
}

/* phase 80 */
static void WearClassZero(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        TAccountingClassZeroNode *With = ClassZeroCursor;
        if (With->Condition > 0 && WORD_RIGHT_FIRST(_DX, (uint16_t)DecayProbabilities[0], >, Random(100)))
            With->Condition--;
    }
}

/* phase 82 */
static void WearCategories(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        if (With->Condition > 0 &&
            WORD_RIGHT_FIRST(_DX, (uint16_t)DecayProbabilities[(int8_t)NODE_CLASS(With)], >, Random(100)))
            With->Condition--;
    }
}

/* phase 88 */
static void SumActorCapacity(void)
{
    struct {
        union {
            TAccountingCategoryNode
                *WithNode; /* with FirstChildAccountingCursor^, then with SecondChildAccountingCursor^ */
            struct {
                int Unused, Last;
            } Actors;
        } Shared;
        TActorStatusTable *With; /* with ActorStatusPtr^ */
    } L;
    L.With = ActorStatusPtr;
    L.Shared.Actors.Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= L.Shared.Actors.Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            (L.With->ClassZeroValueTotals - 1)[AccountingLoopIndex] = 0;
            (L.With->ClassOneOrTwoValueTotals - 1)[AccountingLoopIndex] = 0;
            if (AccountingLoopIndex == L.Shared.Actors.Last)
                break;
        }
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        L.Shared.WithNode = (TAccountingCategoryNode *)ClassZeroCursor;
        LONG_STORE(LONG_SUM(CAPACITY(L.Shared.WithNode), (L.With->ClassZeroValueTotals - 1)[OWNER(L.Shared.WithNode)]),
                   &(L.With->ClassZeroValueTotals - 1)[OWNER(L.Shared.WithNode)]);
    }
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        L.Shared.WithNode = CategoryCursor;
        LONG_STORE(
            LONG_SUM(CAPACITY(L.Shared.WithNode), (L.With->ClassOneOrTwoValueTotals - 1)[OWNER(L.Shared.WithNode)]),
            &(L.With->ClassOneOrTwoValueTotals - 1)[OWNER(L.Shared.WithNode)]);
    }
}

/* phase 90: the owners' value ratios, weighted by capacity */
static void AverageValueRatios(void)
{
    union {
        TAccountingCategoryNode *With; /* with SecondChildAccountingCursor^ */
        struct {
            int Unused, Last;
        } Actors;
    } L;
    L.Actors.Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= L.Actors.Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            (ActorStatusPtr->WeightedValueRatioAverages - 1)[AccountingLoopIndex] = 0;
            if (AccountingLoopIndex == L.Actors.Last)
                break;
        }
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        L.With = CategoryCursor;
        LONG_STORE(LONG_SUM(LONG_PRODUCT(CAPACITY(L.With), (uint32_t)L.With->ValueRatioScore),
                            (ActorStatusPtr->WeightedValueRatioAverages - 1)[OWNER(L.With)]),
                   &(ActorStatusPtr->WeightedValueRatioAverages - 1)[OWNER(L.With)]);
    }
    L.Actors.Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= L.Actors.Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            if ((ActorStatusPtr->ClassOneOrTwoValueTotals - 1)[AccountingLoopIndex] > 0)
                LONG_STORE(LONG_QUOTIENT((ActorStatusPtr->ClassOneOrTwoValueTotals - 1)[AccountingLoopIndex],
                                         (ActorStatusPtr->WeightedValueRatioAverages - 1)[AccountingLoopIndex]),
                           &(ActorStatusPtr->WeightedValueRatioAverages - 1)[AccountingLoopIndex]);
            else
                (ActorStatusPtr->WeightedValueRatioAverages - 1)[AccountingLoopIndex] = NEUTRAL_PERCENT;
            if (AccountingLoopIndex == L.Actors.Last)
                break;
        }
}

/* phase 92 */
static void RateActors(void)
{
    struct {
        int Last;
        TActorStatusTable *With; /* with ActorStatusPtr^ */
    } L;
    L.With = ActorStatusPtr;
    L.Last = LAST_ACTOR;
    _AX = 1;
    if ((int)_AX <= L.Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            if ((L.With->ClassZeroValueTotals - 1)[AccountingLoopIndex] > 0)
                (L.With->ClassCapacityRatioScores - 1)[AccountingLoopIndex] = MaxInt32(
                    0, MinInt32(MAXIMUM_PERCENT,
                                LONG_QUOTIENT((L.With->ClassZeroValueTotals - 1)[AccountingLoopIndex],
                                              (L.With->ClassOneOrTwoValueTotals - 1)[AccountingLoopIndex] * 5)));
            else
                (L.With->ClassCapacityRatioScores - 1)[AccountingLoopIndex] = NEUTRAL_PERCENT;
            (L.With->Ratings - 1)[AccountingLoopIndex] = BlendTowardTargetScore(
                BlendTowardTargetScore(
                    (uint32_t)(L.With->Ratings - 1)[AccountingLoopIndex],
                    NormalizeScorePercent((L.With->WeightedValueRatioAverages - 1)[AccountingLoopIndex], 36), 36),
                (uint32_t)(L.With->ClassCapacityRatioScores - 1)[AccountingLoopIndex], 37);
            if (AccountingLoopIndex == L.Last)
                break;
        }
}

/* phase 100: a bankrupt company is for sale; the player's first 100,000, million and ten million */
static void ReportFortunes(void)
{
    int Last;
    Last = LAST_ACTOR;
    _AX = 2;
    if ((int)_AX <= Last)
        for (AccountingLoopIndex = _AX;; AccountingLoopIndex++) {
            if (IsActorNewlyBankrupt(AccountingLoopIndex) &&
                (ActorStatusPtr->BankruptcyEventIssued - 1)[AccountingLoopIndex] == 0) {
                ArmTimedEvent(ACTOR_LIQUIDATION_EVENT, (int32_t)AccountingLoopIndex, 0,
                              LONG_PRODUCT(3, LONG_QUOTIENT(5, ComputeActorPropertyValue(AccountingLoopIndex))) + 1000,
                              0, ViewportOriginY, ViewportOriginX);
                (ActorStatusPtr->BankruptcyEventIssued - 1)[AccountingLoopIndex] = 1;
            }
            if (AccountingLoopIndex == Last)
                break;
        }
    if (ScenarioStateFlags[1] == 0 && EndingFinanceColorState[0] == 0) {
        AccountingTotal = ComputeActorNetWorth(PLAYER);
        if (AccountingTotal > 100000) {
            if (TimedEventTable[12].StartThreshold == 1)
                ArmTimedEvent(12, PLAYER, 0, 100000, 0, ViewportOriginY, ViewportOriginX);
            else if (AccountingTotal > 1000000) {
                if (TimedEventTable[16].StartThreshold == 1)
                    ArmTimedEvent(16, PLAYER, 0, 1000000, 0, ViewportOriginY, ViewportOriginX);
                else if (AccountingTotal > 10000000)
                    if (TimedEventTable[18].StartThreshold == 1)
                        ArmTimedEvent(18, PLAYER, 0, 10000000, 0, ViewportOriginY, ViewportOriginX);
            }
        }
    }
}

/* phase 120 */
static void SpawnVisitors(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        _AL = CategoryCursor->Kind;
        if (_AL == 26) {
            _AX = Random(2);
            if (_AX == 0)
                AdjustOriginActorsNearClearRegionRoadTile(17);
            else if (_AX == 1)
                AdjustOriginActorsNearClearRegionRoadTile(18);
        } else if (_AL == 10) {
            _AX = Random(2);
            if (_AX == 0)
                AdjustOriginActorsNearClearRegionRoadTile(21);
            else if (_AX == 1)
                AdjustOriginActorsNearClearRegionRoadTile(22);
        } else if (_AL == 27) {
            _AX = Random(2);
            if (_AX == 0)
                AdjustOriginActorsNearClearRegionRoadTile(19);
            else if (_AX == 1)
                AdjustOriginActorsNearClearRegionRoadTile(20);
        } else if (_AL == SURF_RENTAL_TILE_KIND) {
            _AX = Random(2);
            if (_AX == 0)
                AdjustOriginActorsNearClearFlatWaterTile(32);
            else if (_AX == 1)
                AdjustOriginActorsNearClearFlatWaterTile(33);
        }
    }
}

/* phase 130: computer players raise the fees of full buildings and cut those of dear ones */
static void AdjustFees(void)
{
    for (ClassZeroCursor = ClassZeroHead; ClassZeroCursor != 0; ClassZeroCursor = ClassZeroCursor->Next) {
        TAccountingClassZeroNode *With = ClassZeroCursor;
        if (OWNER(With) != PLAYER) {
            if ((int)PlacementRules[With->Kind].Capacity == With->ClassZeroCount)
                With->Fee = StepFeeUp(With->Fee);
            else if (With->ValueRatioScore < MAXIMUM_PERCENT)
                With->Fee = StepFeeDown(With->Fee);
        }
    }
}

/* phase 132 */
static void AdjustPrices(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        if (OWNER(With) != PLAYER) {
            if (With->CapacityPercent == MAXIMUM_PERCENT)
                With->Price = StepPriceUp(With->Price, With->Kind);
            else if (With->ValueRatioScore < MAXIMUM_PERCENT)
                With->Price = StepPriceDown(With->Price);
        }
    }
}

/* One step of the month's accounting, by day; the days between advance a computer player. */
/* FRAME 8 */
void NEAR RunAccountingPhase(uint16_t Phase)
{
    _AX = Phase;
    if (_AX == 2)
        ClearLedger();
    else if (_AX == 4)
        ChargeCompanies();
    else if (_AX == 6)
        SumClassZeroCapacity();
    else if (_AX == 8)
        UpdateRegionScores();
    else if (_AX == 10)
        ClearRegionTotals();
    else if (_AX == 12)
        WeighClassZeroTargets();
    else if (_AX == 14)
        RateClassZeroValues();
    else if (_AX == 16)
        RequestClassZero();
    else if (_AX == 18)
        SumRequests();
    else if (_AX == 20)
        LimitRequests();
    else if (_AX == 22)
        AllocateClassZero();
    else if (_AX == 24)
        VisitClassZero();
    else if (_AX == 26)
        EarnClassZeroFees();
    else if (_AX == 28)
        PayClassZeroUpkeep();
    else if (_AX == 29)
        RefreshMenu();
    else if (_AX == 30)
        RateClassZeroTiles();
    else if (_AX == 32)
        SettleClassZero();
    else if (_AX == 34)
        CountGuestsByBand();
    else if (_AX == 36)
        SumGuests();
    else if (_AX == 38)
        SumGlobalGuests();
    else if (_AX == 40)
        CountActorGuests();
    else if (_AX == 50)
        CopyGuests();
    else if (_AX == 52)
        TransformGuests();
    else if (_AX == 54)
        WeighCategoryTargets();
    else if (_AX == 56)
        RateCategoryValues();
    else if (_AX == 57)
        SumCategoryCapacity();
    else if (_AX == 58)
        RequestCategories();
    else if (_AX == 60)
        ClearCategoryRequests();
    else if (_AX == 62)
        SumCategoryRequests();
    else if (_AX == 64)
        AllowBandRequests();
    else if (_AX == 66)
        AllowCategoryRequests();
    else if (_AX == 68)
        AllocateCategories();
    else if (_AX == 70)
        RateCategoryCapacity();
    else if (_AX == 71)
        RefreshMenu();
    else if (_AX == 72)
        RateCategoryTiles();
    else if (_AX == 74)
        EarnCategoryPrices();
    else if (_AX == 76)
        PayCategoryUpkeep();
    else if (_AX == 78)
        SettleCategories();
    else if (_AX == 80)
        WearClassZero();
    else if (_AX == 82)
        WearCategories();
    else if (_AX == 88)
        SumActorCapacity();
    else if (_AX == 90)
        AverageValueRatios();
    else if (_AX == 92)
        RateActors();
    else if (_AX == 100)
        ReportFortunes();
    else if (_AX == 120)
        SpawnVisitors();
    else if (_AX == 130)
        AdjustFees();
    else if (_AX == 132)
        AdjustPrices();
    else if (_AX == 139) {
        RecordFinanceHistorySample(FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    } else if (ActorUpdateFlags[1] != 0)
        StepNextActorTask();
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
    for (FirstChildAccountingCursor = FirstRegionChildHead; FirstChildAccountingCursor != 0;
         FirstChildAccountingCursor = ((TRegionChildNode *)FirstChildAccountingCursor)->Next) {
        L.With = FirstChildAccountingCursor;
        if (OWNER_PERIOD > 0 && INT_REMAINDER(OWNER_PERIOD, GetCalendarYear(GameCalendar)) == 0) {
            if (TILE_OWNER == PLAYER) {
                AdjustActorBalance(-REPAIR_COST, TILE_OWNER);
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -REPAIR_COST, FinanceMenuFormPtr);
            }
            L.With->Condition = 127;
        }
    }
    for (SecondChildAccountingCursor = SecondRegionChildHead; SecondChildAccountingCursor != 0;
         SecondChildAccountingCursor = ((TRegionChildNode *)SecondChildAccountingCursor)->Next) {
        L.With = SecondChildAccountingCursor;
        if (OWNER_PERIOD > 0 && INT_REMAINDER(OWNER_PERIOD, GetCalendarYear(GameCalendar)) == 0) {
            if (TILE_OWNER == PLAYER) {
                AdjustActorBalance(-REPAIR_COST, TILE_OWNER);
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -REPAIR_COST, FinanceMenuFormPtr);
            }
            L.With->Condition = 127;
        }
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
    for (L.Current = PlacementHead; L.Current != 0; L.Current = L.Following) {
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
