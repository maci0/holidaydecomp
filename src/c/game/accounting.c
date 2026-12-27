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
#define STORE_ACTOR_COUNT(Count) PrimaryActorTileStateMap[With->OriginTileX][With->OriginTileY] = (Count)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010002 */
uint8_t NEAR IsActorNewlyBankrupt(uint8_t ActorIndex)
{
    if (ActorStatusPtr->BankruptcyEventIssued[ActorIndex - 1] != 0)
        return 0;
    else if (ActorIndex == 1)
        return -LoanLimit > ComputeActorNetWorth(ActorIndex) &&
               GetFinanceAccountValue(PREVIOUS_TOTAL_ACCOUNT, FinanceMenuFormPtr) < 0;
    return (-LoanLimit > ComputeActorNetWorth(ActorIndex)) != 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000100a2 */
int32_t NEAR SumActorSurfRentalQuantity(uint8_t ActorIndex)
{
    AccountingTotal = 0;
    SecondChildAccountingCursor = SecondRegionChildHead;
    while (SecondChildAccountingCursor != 0) {
        const TAccountingCategoryNode *With; /* with SecondChildAccountingCursor^ */
        With = SecondChildAccountingCursor;
        if (With->Kind == SURF_RENTAL_TILE_KIND && TileOwnerIdMap[With->TileX][With->TileY] == ActorIndex)
            AccountingTotal = AccountingTotal + With->AllocatedQuantity;
        SecondChildAccountingCursor = ((TAccountingCategoryNode *)SecondChildAccountingCursor)->Next;
    }
    return AccountingTotal;
}
#endif

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x00010134 */
int32_t NEAR SumActorCampingSiteGuests(uint8_t ActorIndex)
{
    AccountingTotal = 0;
    FirstChildAccountingCursor = FirstRegionChildHead;
    while (FirstChildAccountingCursor != 0) {
        const TAccountingLodgingNode *With;
        With = FirstChildAccountingCursor;
        if (With->Kind == CAMPING_SITE_TILE_KIND && TileOwnerIdMap[With->TileX][With->TileY] == ActorIndex)
            AccountingTotal = With->OccupiedGuests + AccountingTotal;
        FirstChildAccountingCursor = ((TAccountingLodgingNode *)FirstChildAccountingCursor)->Next;
    }
    return AccountingTotal;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010134 */
int32_t NEAR SumActorGuestsAboveFee320(uint8_t ActorIndex)
{
    AccountingTotal = 0;
    FirstChildAccountingCursor = FirstRegionChildHead;
    while (FirstChildAccountingCursor != 0) {
        const TAccountingLodgingNode *With; /* with FirstChildAccountingCursor^ */
        With = FirstChildAccountingCursor;
        if (TileOwnerIdMap[With->TileX][With->TileY] == ActorIndex && With->Fee > 320)
            AccountingTotal = With->OccupiedGuests + AccountingTotal;
        FirstChildAccountingCursor = ((TAccountingLodgingNode *)FirstChildAccountingCursor)->Next;
    }
    return AccountingTotal;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000101d2 */
/* the regions' composite percentages, weighted by land tiles and rounded */
int32_t NEAR ComputeWeightedRegionScore(void)
{
    int32_t WeightedSum, TotalWeight;
    WeightedSum = 0;
    TotalWeight = 0;
    RegionAccountingCursor = RegionHead;
    while (RegionAccountingCursor != 0) {
        const TRegionState *With; /* with RegionAccountingCursor^ */
        With = RegionAccountingCursor;
        WeightedSum = (int32_t)With->CompositePercent * With->LandTileCount + WeightedSum;
        TotalWeight = With->LandTileCount + TotalWeight;
        RegionAccountingCursor = RegionAccountingCursor->Next;
    }
    return (TotalWeight / 2 + WeightedSum) / TotalWeight;
}
#endif

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x00010317 */
uint8_t NEAR HasSingleRegionAtThreshold42(void)
{
    int QualifyingRegions;
    QualifyingRegions = 0;
    RegionAccountingCursor = RegionHead;
    while (RegionAccountingCursor != 0) {
        const TRegionState *With;
        With = RegionAccountingCursor;
        if (With->LandTileCount >= 42)
            QualifyingRegions++;
        RegionAccountingCursor = RegionAccountingCursor->Next;
    }
    return QualifyingRegions == 1;
}

/* ADDRESS: ENGLISH 0x0001036e */
uint8_t NEAR HasNineScenario11Objects(uint8_t ActorIndex)
{
    int QualifyingObjects;
    QualifyingObjects = 0;
    SecondChildAccountingCursor = SecondRegionChildHead;
    while (SecondChildAccountingCursor != 0) {
        const TAccountingCategoryNode *With;
        With = SecondChildAccountingCursor;
        if (IN_SET(Scenario11Objects, With->Kind) && With->CapacityPercent >= 80 &&
            TileOwnerIdMap[With->TileX][With->TileY] == ActorIndex)
            QualifyingObjects++;
        SecondChildAccountingCursor = ((TAccountingCategoryNode *)SecondChildAccountingCursor)->Next;
    }
    return QualifyingObjects >= 9;
}

/* ADDRESS: ENGLISH 0x000103fc */
/* whether the player's camping sites and hotels hold more than half of every region's visitors */
uint8_t NEAR AllRegionsMeetScenario13Threshold(void)
{
    int32_t RegionGuestTotals[3001];
    uint16_t CellRegionId;
    int RegionIndex;
    uint8_t AllRegionsMeetThreshold;
    union {
        const TAccountingLodgingNode *Cell;
        const TRegionState *Region;
    } With;
    for (RegionIndex = 0; RegionIndex <= 3000; RegionIndex++) {
        RegionGuestTotals[RegionIndex] = 0;
    }
    FirstChildAccountingCursor = FirstRegionChildHead;
    while (FirstChildAccountingCursor != 0) {
        With.Cell = FirstChildAccountingCursor;
        if (TileOwnerIdMap[With.Cell->TileX][With.Cell->TileY] == PLAYER) {
            CellRegionId = GetRegionIdAtCell(With.Cell->TileX, With.Cell->TileY);
            RegionGuestTotals[CellRegionId] = With.Cell->OccupiedGuests + RegionGuestTotals[CellRegionId];
        }
        FirstChildAccountingCursor = ((TAccountingLodgingNode *)FirstChildAccountingCursor)->Next;
    }
    AllRegionsMeetThreshold = 1;
    RegionAccountingCursor = RegionHead;
    while (RegionAccountingCursor != 0 && AllRegionsMeetThreshold) {
        With.Region = RegionAccountingCursor;
        AllRegionsMeetThreshold = With.Region->Boards[1].Total / 2 < RegionGuestTotals[With.Region->RegionId];
        RegionAccountingCursor = RegionAccountingCursor->Next;
    }
    return AllRegionsMeetThreshold;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010297 */
#define BANKRUPT(Actor) (ActorStatusPtr->BankruptcyEventIssued[(Actor) - 1] != 0)
uint8_t NEAR HasPlayerWonScenario(void)
{
    uint8_t ScenarioWon;
    switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
        case SCENARIO_RETIREMENT:
            ScenarioWon = GetCalendarYear(GameCalendar) == 2056;
            break;
        case SCENARIO_MONEY:
            ScenarioWon = ComputeActorNetWorth(PLAYER) >= 50000000;
            break;
        case SCENARIO_GUESTS:
            ScenarioWon = SumRecentFinanceHistory(PLAYER, FinanceMenuFormPtr) >= 120000;
            break;
        case SCENARIO_KING:
            ScenarioWon = !BANKRUPT(PLAYER) && BANKRUPT(2) && BANKRUPT(3) && BANKRUPT(4) && BANKRUPT(5) &&
                          BANKRUPT(6) && BANKRUPT(7) && BANKRUPT(8);
            break;
        case SCENARIO_LUXURY:
            ScenarioWon = SumActorGuestsAboveFee320(PLAYER) >= 4000;
            break;
        case SCENARIO_SURFER:
            ScenarioWon = SumActorSurfRentalQuantity(PLAYER) >= 4000;
            break;
        case SCENARIO_ECO:
            ScenarioWon =
                SumRecentFinanceHistory(PLAYER, FinanceMenuFormPtr) >= 12000 && ComputeWeightedRegionScore() > 70;
            break;
#ifdef ENGLISH
        case SCENARIO_EAST_FRISIA:
            ScenarioWon = HasSingleRegionAtThreshold42();
            break;
        case SCENARIO_CAMPER:
            ScenarioWon = SumActorCampingSiteGuests(PLAYER) >= 5000;
            break;
        case SCENARIO_BED_AND_BREAKFAST:
            ScenarioWon = GetCalendarYear(GameCalendar) == 2021;
            break;
        case SCENARIO_PR_MIRACLE:
            ScenarioWon = HasNineScenario11Objects(PLAYER);
            break;
        case SCENARIO_HURRY:
            ScenarioWon = GetCalendarYear(GameCalendar) == 2001;
            break;
        case SCENARIO_CHALLENGE:
            ScenarioWon = AllRegionsMeetScenario13Threshold();
            break;
#endif
        case SCENARIO_TUTORIAL:
            ScenarioWon = (int)GetCalendarYear(GameCalendar) >= 2001 || ComputeActorNetWorth(PLAYER) >= 1000000;
            break;
    }
    return ScenarioWon;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001042b */
uint8_t NEAR HasPlayerLostScenario(void)
{
    uint8_t ScenarioLost;
    switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
        case SCENARIO_RETIREMENT:
            ScenarioLost = IsActorNewlyBankrupt(PLAYER);
            if (ScenarioLost)
                ActorStatusPtr->BankruptcyEventIssued[PLAYER - 1] = 1;
            break;
        case SCENARIO_MONEY:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case SCENARIO_GUESTS:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case SCENARIO_KING:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
        case SCENARIO_LUXURY:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2027;
            break;
        case SCENARIO_SURFER:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2007;
            break;
        case SCENARIO_ECO:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2017;
            break;
#ifdef ENGLISH
        case SCENARIO_EAST_FRISIA:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2016;
            break;
        case SCENARIO_CAMPER:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2011;
            break;
        case SCENARIO_BED_AND_BREAKFAST:
            ScenarioLost = IsActorNewlyBankrupt(PLAYER);
            if (ScenarioLost)
                ActorStatusPtr->BankruptcyEventIssued[PLAYER - 1] = 1;
            break;
        case SCENARIO_PR_MIRACLE:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2026;
            break;
        case SCENARIO_HURRY:
            ScenarioLost = IsActorNewlyBankrupt(PLAYER);
            if (ScenarioLost)
                ActorStatusPtr->BankruptcyEventIssued[PLAYER - 1] = 1;
            break;
        case SCENARIO_CHALLENGE:
            ScenarioLost = GetCalendarYear(GameCalendar) == 2026;
            break;
#endif
        case SCENARIO_TUTORIAL:
            ScenarioLost = IsActorNewlyBankrupt(PLAYER);
            if (ScenarioLost)
                ActorStatusPtr->BankruptcyEventIssued[PLAYER - 1] = 1;
            break;
    }
    return ScenarioLost;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010512 */
void NEAR CheckScenarioOutcome(void)
{
    if (EndingFinanceColorState[SCENARIO_WON_FLAG] == 0) {
        if (HasPlayerWonScenario()) {
            EndingFinanceColorState[SCENARIO_WON_FLAG] = 1;
            if (ScenarioStateFlags[SCENARIO_CHEAT_USED_FLAG] == 0 && EndingFinanceColorState[FREE_BUILD_MODE_FLAG] == 0) {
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
        } else if (HasPlayerLostScenario()) {
            EndingFinanceColorState[SCENARIO_WON_FLAG] = 0;
            EndingRatingScore = 0;
            EndingHasRecordedHighScore = 0;
            ShowGameOutcomeMovie(EndingFormPtr);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000105d9 */
int32_t ComputeActorCompanyCharge(uint8_t ActorIndex)
{
    return ActorStatusPtr->ClassZeroValueTotals[ActorIndex - 1] *
           (uint16_t)ActorStatusPtr->AdvertisingLevels[ActorIndex - 1] * CompanyChargeMultiplier;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001062c */
int32_t ComputeSelectedPropertyValueCharge(void)
{
    if (EndingFinanceColorState[FINANCE_AUTO_COMPENSATION_FLAG] != 0)
        return ComputeActorPropertyValue(1) / 120;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010660 */
int32_t ComputeBuildingRepairCost(uint8_t TileKind, uint8_t Condition)
{
    return BuildingPrices[TileKind].BasePrice * ((FULL_BUILDING_CONDITION - Condition) * RepairCostFactor) / 1000;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000106b6 */
uint8_t NEAR ComputeClampedHalfPercentRatio(int32_t Numerator, int32_t Denominator)
{
    if (Denominator > 0)
        return MinInt32(MAXIMUM_PERCENT, MaxInt32(0, Numerator * 50 / Denominator));
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010709 */
int32_t NEAR InterpolateCategoryTargetValue(uint8_t Percent, int8_t CategoryIndex)
{
    return CategoryLowerTargets[CategoryIndex] +
           (int32_t)Percent * (CategoryUpperTargets[CategoryIndex] - CategoryLowerTargets[CategoryIndex]) / 100;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010776 */
uint8_t NEAR ComputeCategoryValueRatioScore(int32_t ActualValue, uint8_t Percent, uint8_t CategoryIndex)
{
    int32_t RatioScore, TargetValue;
    TargetValue = InterpolateCategoryTargetValue(Percent, CategoryIndex);
    if (ActualValue > 0)
        RatioScore = TargetValue * 50 / ActualValue;
    else
        RatioScore = MAXIMUM_PERCENT;
    if (RatioScore >= 50)
        return MinInt32(MAXIMUM_PERCENT, MaxInt32(0, RatioScore));
    return MinInt32(MAXIMUM_PERCENT, MaxInt32(0, (RatioScore - 25) * 2));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010829 */
int32_t NEAR InterpolateBaseTargetValue(uint8_t Percent)
{
    return (int32_t)Percent * BaseTargetRange / 100 + BaseLowerTarget;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010863 */
uint8_t NEAR ComputeBaseValueRatioScore(int32_t ActualValue, uint8_t Percent)
{
    if (ActualValue == 0)
        return MAXIMUM_PERCENT;

    {
        int32_t RatioScore, TargetValue;
        TargetValue = InterpolateBaseTargetValue(Percent);
        RatioScore = TargetValue * 50 / ActualValue;
        if (RatioScore >= 50)
            return MinInt32(MAXIMUM_PERCENT, MaxInt32(0, RatioScore));
        return MinInt32(MAXIMUM_PERCENT, MaxInt32(0, (RatioScore - 25) * 2));
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010907 */
uint8_t NEAR QuantizeCategoryValueBand(int32_t Value, int8_t CategoryIndex)
{ /* divides by the upper target, then subtracts the lower; QuantizeBaseValueBand divides by the range */
    return MinInt32(
        9, MaxInt32(0, (Value - CategoryLowerTargets[CategoryIndex]) * 10 / CategoryUpperTargets[CategoryIndex] -
                           CategoryLowerTargets[CategoryIndex]));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001097f */
uint8_t NEAR QuantizeBaseValueBand(int32_t Value)
{
    return MinInt32(9, MaxInt32(0, (Value - BaseLowerTarget) * 10 / BaseTargetRange));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000109c8 */
void NEAR ClearAccountingBoardTail(TRegionStatistics *Board)
{
    uint8_t BandIndex;
    int8_t CategoryIndex;
    TRegionStatistics *With; /* with Board^ */
    With = Board;
    for (CategoryIndex = 0; CategoryIndex <= 2; CategoryIndex++) {
        With->CategoryRows[CategoryIndex].Total = 0;
        for (BandIndex = 0; BandIndex <= 9; BandIndex++) {
            With->CategoryRows[CategoryIndex].Bands[BandIndex] = 0;
        }
    }
    for (CategoryIndex = 3; CategoryIndex <= 9; CategoryIndex++) {
        With->CategoryValues[CategoryIndex - 3] = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010a56 */
int32_t NEAR ComputeBuildingCurrentValue(TObject Node)
{
    const TRegionChildNode *With; /* with Node^ */
    With = Node;
    if (PlacementRules[With->StructureKind].BaseScore > 0)
        return BuildingPrices[With->StructureKind].BasePrice * (uint16_t)With->WeightedTargetPercent /
               PlacementRules[With->StructureKind].BaseScore;
    return BuildingPrices[With->StructureKind].BasePrice * (uint16_t)With->Condition / 127;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010b0b */
/* adds Value for every node of the list whose tile Actor owns */
#define SUM_OWNED_NODES(Cursor, Head, Value)                                                                           \
    Cursor = Head;                                                                                                     \
    while (Cursor != 0) {                                                                                              \
        if (TileOwnerIdMap[Cursor->X][Cursor->Y] == ActorIndex)                                                        \
            AccountingTotal = Value + AccountingTotal;                                                                 \
        Cursor = Cursor->Next;                                                                                         \
    }
#define FIRST_CHILD (*(TRegionChildNode * NEAR *)&FirstChildAccountingCursor)
#define SECOND_CHILD (*(TRegionChildNode * NEAR *)&SecondChildAccountingCursor)
int32_t ComputeActorPropertyValue(uint8_t ActorIndex)
{
    AccountingTotal = 0;
    SUM_OWNED_NODES(FIRST_CHILD, FirstRegionChildHead, ComputeBuildingCurrentValue(FirstChildAccountingCursor))
    SUM_OWNED_NODES(SECOND_CHILD, SecondRegionChildHead, ComputeBuildingCurrentValue(SecondChildAccountingCursor))
    PlacementValueCursor = PlacementHead;
    while (PlacementValueCursor != 0) {
        const TPlacementNode *With; /* with PlacementValueCursor^ */
        With = PlacementValueCursor;
        if (TileOwnerIdMap[With->CellX][With->CellY] == ActorIndex)
            AccountingTotal = BuildingPrices[With->Kind].BasePrice + AccountingTotal;
        PlacementValueCursor = PlacementValueCursor->Next;
    }
    return AccountingTotal;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010c6e */
int32_t ComputeActorNetWorth(uint8_t ActorIndex)
{
    int32_t PropertyValue, CashMinusLoans;
    PropertyValue = ClampNonNegative(ComputeActorPropertyValue(ActorIndex));
    CashMinusLoans = GetActorBalance(ActorIndex) - GetActorLoanBalance(ActorIndex);
    if (CashMinusLoans > 0) {
        if (0x7FFFFFFF - CashMinusLoans - PropertyValue < 0) /* MaxLongInt */
            return 0x7FFFFFFF;
        return PropertyValue + CashMinusLoans;
    }
    return PropertyValue + CashMinusLoans;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010d10 */
int32_t NEAR NormalizeScorePercent(int32_t Score, int8_t BoundsIndex)
{
    if (PercentLowerBounds[BoundsIndex] == 0 && PercentUpperBounds[BoundsIndex] == MAXIMUM_PERCENT)
        return MaxInt32(0, MinInt32(MAXIMUM_PERCENT, Score));
    return MaxInt32(0,
                    MinInt32(MAXIMUM_PERCENT, (Score - PercentLowerBounds[BoundsIndex]) * MAXIMUM_PERCENT /
                                                  (PercentUpperBounds[BoundsIndex] - PercentLowerBounds[BoundsIndex])));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010de9 */
int32_t NEAR ApplyWeightedScoreFactor(int32_t Score, int32_t Factor, int8_t WeightIndex)
{
    return MaxInt32(
        0, MinInt32(MAXIMUM_PERCENT, ((WeightDenominators[WeightIndex] - WeightNumerators[WeightIndex]) * Score +
                                      WeightNumerators[WeightIndex] * Score * Factor / 50) /
                                         WeightDenominators[WeightIndex]));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00010ea1 */
int32_t NEAR BlendTowardTargetScore(int32_t CurrentScore, int32_t TargetScore, int8_t WeightIndex)
{
    return MaxInt32(
        0, MinInt32(MAXIMUM_PERCENT, CurrentScore + ((TargetScore - CurrentScore) * WeightNumerators[WeightIndex] +
                                                     WeightDenominators[WeightIndex] / 2) /
                                                        WeightDenominators[WeightIndex]));
}
#endif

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
#define BAND_SHARE(Row) ((BOARD.CategoryRows[Row].Bands[BandIndex] * NEUTRAL_PERCENT) / BOARD.Bands[BandIndex])
#define BOARD With->Boards[0]
#define CAPACITY PlacementRules[WithNode->Kind].Capacity
void NEAR UpdateRegionCompositeScores(TRegionState *RegionState)
{
    int32_t TileBalance;
    TRegionStatisticsRow Transformed[3];
    int8_t CategoryIndex;
    TRegionStatisticsRow WeightedScore, Capacity;
    int BandIndex;
    TRegionState *With;                      /* with RegionState^ */
    const TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
    if (RegionState != 0) {
        With = RegionState;
        if (With->LandTileCount > 0) {
            TileBalance = With->PalmAndFootprintCount - (uint32_t)With->SecondaryRegionCount;
            TileBalance = TileBalance * NEUTRAL_PERCENT / With->LandTileCount + NEUTRAL_PERCENT;
            With->TileCountBalancePercent = MaxInt32(MinInt32(TileBalance, MAXIMUM_PERCENT), 0);
        } else
            With->TileCountBalancePercent = NEUTRAL_PERCENT;
        WeightedScore.Total = 0;
        Capacity.Total = 0;
        for (BandIndex = 0; BandIndex <= BAND_COUNT - 1; BandIndex++) {
            WeightedScore.Bands[BandIndex] = 0;
            Capacity.Bands[BandIndex] = 0;
        }
        for (SecondChildReferenceCursor = With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            switch ((ClassCategories + 1)[PlacementRules[WithNode->Kind].ClassID]) {
                case 1:
                    WeightedScore.Bands[WithNode->ValueBand] =
                        WeightedScore.Bands[WithNode->ValueBand] + (uint32_t)WithNode->ValueBand * CAPACITY;
                    Capacity.Bands[WithNode->ValueBand] = Capacity.Bands[WithNode->ValueBand] + CAPACITY;
                    break;
                case 2:
                    WeightedScore.Total = WeightedScore.Total + (uint32_t)WithNode->ValueRatioScore * CAPACITY;
                    Capacity.Total = Capacity.Total + CAPACITY;
                    break;
            }
        }
        if (Capacity.Total > 0)
            With->WeightedMeanPercent = WeightedScore.Total / Capacity.Total;
        else
            With->WeightedMeanPercent = NEUTRAL_PERCENT;
        /* each band overwrites the mean, so the last one wins */
        for (BandIndex = 0; BandIndex <= BAND_COUNT - 1; BandIndex++) {
            if (Capacity.Bands[BandIndex] > 0)
                With->WeightedMeanPercent = WeightedScore.Bands[BandIndex] / Capacity.Bands[BandIndex];
            else
                With->WeightedMeanPercent = NEUTRAL_PERCENT;
        }
        if (BOARD.Total > 0)
            With->CompositePercent = APPLY_SCORE(
                APPLY_SCORE(
                    APPLY_SCORE(
                        APPLY_SCORE(
                            APPLY_SCORE(
                                APPLY_SCORE(APPLY_SCORE(ApplyWeightedScoreFactor(
                                                            NEUTRAL_PERCENT, (uint32_t)With->TileCountBalancePercent,
                                                            TILE_BALANCE_SCORE),
                                                        (uint32_t)With->WeightedMeanPercent, WEIGHTED_MEAN_SCORE),
                                            CATEGORY_SHARE(4), 26),
                                CATEGORY_SHARE(3), 27),
                            CATEGORY_SHARE(5), 28),
                        CATEGORY_SHARE(7), 29),
                    CATEGORY_SHARE(8), 30),
                CATEGORY_SHARE(9), 31);
        else {
            With->CompositePercent = With->TileCountBalancePercent;
        }
        if (BOARD.Total > 0) {
            for (CategoryIndex = 0; CategoryIndex <= 2; CategoryIndex++) {
                RecordStore(&BOARD.CategoryRows[CategoryIndex], &Transformed[CategoryIndex],
                            sizeof(TRegionStatisticsRow));
                TransformStatisticsVector(&Transformed[CategoryIndex]);
            }
            for (BandIndex = 0; BandIndex <= BAND_COUNT - 1; BandIndex++) {
                if (BOARD.Bands[BandIndex] > 0)
                    With->BandCompositePercents[BandIndex] = APPLY_SCORE(
                        APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(NEUTRAL_PERCENT, (uint32_t)With->BandScoreInputs[BandIndex],
                                                            FIRST_BAND_SCORE),
                                                BAND_SHARE(0), FIRST_BAND_SCORE + 1),
                                    BAND_SHARE(1), FIRST_BAND_SCORE + 2),
                        BAND_SHARE(2), FIRST_BAND_SCORE + 3);
                else
                    With->BandCompositePercents[BandIndex] = NEUTRAL_PERCENT;
            }
        } else
            for (BandIndex = 0; BandIndex <= BAND_COUNT - 1; BandIndex++) {
                With->BandCompositePercents[BandIndex] = NEUTRAL_PERCENT;
            }
    }
}
#undef BOARD
#undef CAPACITY
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000115dd */
void NEAR AdjustOriginActorsNearClearRegionRoadTile(uint16_t ActorKind)
{
    int TargetY, TargetX, ActiveActorCount;
    const TOriginActorAllocationView *With; /* with SecondChildAccountingCursor^ */
    With = SecondChildAccountingCursor;
    ActiveActorCount = PrimaryActorTileStateMap[With->OriginTileX][With->OriginTileY];
    if (ActiveActorCount == 255)
        ActiveActorCount = 0;
    if ((With->CapacityPercent - 1) / 20 >= ActiveActorCount) {
        if (FindClearRegionRoadTileDistance(10, With->OriginTileX, With->OriginTileY, With->OriginTileX + 1,
                                            With->OriginTileY + 1, (uint16_t *)&TargetX,
                                            (uint16_t *)&TargetY) != TILE_DISTANCE_NOT_FOUND)
            if (TrySpawnOriginLinkedActor(MAKE_LONG(With->OriginTileX, With->OriginTileY), TargetY, TargetX, ActorKind))
                STORE_ACTOR_COUNT(ActiveActorCount + 1);
    } else if (((With->CapacityPercent - 1) / 20 < ActiveActorCount - 1) && ActiveActorCount != 0)
        RemoveFirstOriginLinkedActor(With->OriginTileY, With->OriginTileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000116be */
void NEAR AdjustOriginActorsNearClearFlatWaterTile(uint16_t ActorKind)
{
    int TargetY, TargetX, ActiveActorCount;
    const TOriginActorAllocationView *With; /* with SecondChildAccountingCursor^ */
    With = SecondChildAccountingCursor;
    ActiveActorCount = PrimaryActorTileStateMap[With->OriginTileX][With->OriginTileY];
    if (ActiveActorCount == 255)
        ActiveActorCount = 0;
    if ((With->CapacityPercent - 1) / 20 >= ActiveActorCount) {
        if (FindClearFlatWaterTileDistance(10, With->OriginTileX, With->OriginTileY, With->OriginTileX + 1,
                                           With->OriginTileY + 1, (uint16_t *)&TargetX,
                                           (uint16_t *)&TargetY) != TILE_DISTANCE_NOT_FOUND)
            if (TrySpawnOriginLinkedActor(MAKE_LONG(With->OriginTileX, With->OriginTileY), TargetY, TargetX, ActorKind))
                STORE_ACTOR_COUNT(ActiveActorCount + 1);
    } else if (((With->CapacityPercent - 1) / 20 < ActiveActorCount - 1) && ActiveActorCount != 0)
        RemoveFirstOriginLinkedActor(With->OriginTileY, With->OriginTileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001179f */
uint8_t NEAR IsClearGroundTileInRegion(uint16_t RegionId, int X, int Y)
{
    uint8_t IsClear;
    IsClear = 0;
    /* base kind 0: sand */
    if (IsValidMapPoint(X, Y) && GetRegionIdAtCell(X, Y) == RegionId && TerrainBaseKindMap[X][Y] == 0 &&
        TerrainSlopeKindMap[X][Y] == 16 && StructureTileKindMap[X][Y] == 255 && TileOwnerIdMap[X][Y] == 0 &&
        TerrainHeightMap[X][Y] == 1)
        IsClear = 1;
    return IsClear;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011848 */
#define LAST_CLEAR_GROUND_RADIUS 6
#define KEEP_IF_CLEAR()                                                                                                \
    if (IsClearGroundTileInRegion(RegionId, X, Y)) {                                                                   \
        Found = 1;                                                                                                     \
        Result = 1;                                                                                                    \
    }
uint8_t NEAR FindClearGroundAroundFootprint(int AnchorY, int AnchorX, int32_t *Position)
{
    uint8_t Result;
    uint16_t RegionId;
    int X, Y, Radius;
    uint8_t Found;
    int StartX, StartY, EndX, EndY;
    StartX = AnchorX;
    StartY = AnchorY;
    EndX = Footprints[StructureTileKindMap[StartX][StartY]].Width + StartX - 1;
    EndY = Footprints[StructureTileKindMap[StartX][StartY]].Height + StartY - 1;
    RegionId = GetRegionIdAtCell(StartX, StartY);
    Found = 0;
    Radius = 1;
    while (Found == 0 && Radius <= LAST_CLEAR_GROUND_RADIUS) {
        X = StartX - Radius;
        /* the rows above and below; each test of Found repeats the loop's, as the original does */
        while (Found == 0 && EndX + Radius >= X) {
            if (Found == 0) {
                Y = StartY - Radius;
                KEEP_IF_CLEAR();
            }
            if (Found == 0) {
                Y = EndY + Radius;
                KEEP_IF_CLEAR();
            }
            if (Found == 0)
                X++;
        }
        if (Found == 0)
            Y = StartY - Radius + 1;
        while (Found == 0 && EndY + Radius - 1 >= Y) { /* the columns to the left and right */
            if (Found == 0) {
                X = StartX - Radius;
                KEEP_IF_CLEAR();
            }
            if (Found == 0) {
                X = EndX + Radius;
                KEEP_IF_CLEAR();
            }
            if (Found == 0)
                Y++;
        }
        Radius++;
    }
    if (Found == 0)
        Result = 0;
    else {
        ((TPoint *)Position)->X = X;
        ((TPoint *)Position)->Y = Y;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000119ea */
void NEAR AddTouristTileNearNode(void)
{
    int32_t NewTilePosition;
    TTouristTileStorageView *With; /* with FirstChildAccountingCursor^ */
    With = FirstChildAccountingCursor;
    if (FindClearGroundAroundFootprint(With->AnchorTileY, With->AnchorTileX, &NewTilePosition)) {
        PlaceTouristTile(HIGH_WORD(NewTilePosition), LOW_WORD(NewTilePosition),
                         TileOwnerIdMap[With->AnchorTileX][With->AnchorTileY]);
        With->TileCount++;
        With->TilePositions[With->TileCount] = NewTilePosition;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011a52 */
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
void NEAR RandomizeStoredTouristTileVariant(void)
{
    TTouristTileStorageView *Node;
    const TPoint *Tile;
    Node = FirstChildAccountingCursor;
    Tile = (TPoint *)&Node->TilePositions[Random(Node->TileCount) + 1];
    TileVisualVariantMap[Tile->X][Tile->Y] = Random(Footprints[TOURIST_TILE_KIND].VariantCount);
    RedrawMapRect(Tile->X, Tile->Y, 1, 1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011aea */
void NEAR AdjustStoredTouristTileCount(uint8_t TargetCount)
{
    const TTouristTileStorageView *With; /* with FirstChildAccountingCursor^ */
    With = FirstChildAccountingCursor;
    if (With->TileCount < TargetCount)
        AddTouristTileNearNode();
    else if (With->TileCount > TargetCount)
        RemoveLastStoredTouristTile();
    else {
        switch (Random(5)) {
            case 0:
                if (TargetCount < 5)
                    AddTouristTileNearNode();
                break;
            case 1:
                if (TargetCount > 0)
                    RemoveLastStoredTouristTile();
                break;
            default:
                if (TargetCount > 0)
                    RandomizeStoredTouristTileVariant();
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011b4b */
void UpdateLodgingNodeTouristTiles(void)
{
    for (FirstChildAccountingCursor = FirstRegionChildHeadOffset; FirstChildAccountingCursor != 0;
         FirstChildAccountingCursor = ((TAccountingLodgingNode *)FirstChildAccountingCursor)->Next) {
        const TAccountingLodgingNode *With = FirstChildAccountingCursor;
        if (Random(30) == 0) {
            switch (With->OccupiedGuests) {
                case 0 ... 2:
                    AdjustStoredTouristTileCount(0);
                    break;
                case 3 ... 10:
                    AdjustStoredTouristTileCount(1);
                    break;
                case 11 ... 30:
                    AdjustStoredTouristTileCount(2);
                    break;
                case 31 ... 60:
                    AdjustStoredTouristTileCount(3);
                    break;
                case 61 ... 110:
                    AdjustStoredTouristTileCount(4);
                    break;
                default:
                    AdjustStoredTouristTileCount(5);
                    break;
            }
        }
    }
}
#endif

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
#define OWNER(Node) TileOwnerIdMap[(Node)->TileX][(Node)->TileY]
#define CAPACITY(Node) (int32_t)PlacementRules[(Node)->Kind].Capacity
#define NODE_CLASS(Node) (ClassCategories + 1)[PlacementRules[(Node)->Kind].ClassID]
#define LAST_TILE_X(Node) (Footprints[(Node)->Kind].Width + (Node)->TileX - 1)
#define LAST_TILE_Y(Node) (Footprints[(Node)->Kind].Height + (Node)->TileY - 1)
/* Score, weighted by the owner's rating and advertising and by the tourist wave */
#define OWNER_SCORES(Score, Index)                                                                                     \
    APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(Score, (uint32_t)ActorStatusPtr->Ratings[OWNER(WithNode) - 1], Index),         \
                            (uint32_t)ActorStatusPtr->AdvertisingLevels[OWNER(WithNode) - 1], (Index) + 1),            \
                (uint32_t)GlobalStatistics->WaveValue, (Index) + 2)
/* phase 2 */
static void ClearLedger(void)
{
    int Last;
    Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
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
    for (AccountingLoopIndex = 2; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
        LEDGER(LOAN_INTEREST) = GetActorLoanInterestCharge(AccountingLoopIndex) / 6;
    }
    OwnerLedger[PROPERTY_CHARGE][PLAYER] = OwnerLedger[PROPERTY_CHARGE][PLAYER] - AnnualFixedCharge;
    Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
        AccountingTotal = -LEDGER(LOAN_INTEREST) + LEDGER(PROPERTY_CHARGE) - LEDGER(COMPANY_CHARGE);
        LEDGER(BALANCE_CHANGE) = LEDGER(BALANCE_CHANGE) + AccountingTotal;
        AdjustActorBalance(AccountingTotal, AccountingLoopIndex);
    }
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 9, -OwnerLedger[COMPANY_CHARGE][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 10, -OwnerLedger[LOAN_INTEREST][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, OwnerLedger[PROPERTY_CHARGE][PLAYER], FinanceMenuFormPtr);
    RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
}

/* phase 6: the capacity of class 0, by fee band */
static void SumLodgingCapacity(void)
{
    TRegionState *With;                       /* with RegionAccountingCursor^ */
    const TAccountingLodgingNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        With->Boards[0].Total = 0;
        for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
            With->Boards[0].Bands[AccountingLoopIndex] = 0;
        }
        for (FirstChildReferenceCursor = With->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            WithNode = (TAccountingLodgingNode *)FirstChildReferenceCursor->Child;
            With->Boards[0].Bands[QuantizeBaseValueBand(WithNode->Fee)] =
                CAPACITY(WithNode) + With->Boards[0].Bands[QuantizeBaseValueBand(WithNode->Fee)];
        }
        for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
            With->Boards[0].Total = With->Boards[0].Bands[AccountingLoopIndex] + With->Boards[0].Total;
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
static void WeighLodgingTargets(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        TAccountingLodgingNode *With = LodgingCursor;
        With->WeightedTargetPercent =
            APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(PlacementRules[With->Kind].BaseScore, (uint32_t)With->Condition, 0),
                                    (uint32_t)With->DistanceLookupValue, 1),
                        (uint32_t)GetCoarseMapValue(With->TileX, With->TileY), 2);
    }
}

/* phase 14 */
static void RateLodgingValues(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        TAccountingLodgingNode *With = LodgingCursor;
        With->ValueRatioScore = ComputeBaseValueRatioScore(With->Fee, With->WeightedTargetPercent);
    }
}

/* phase 16 */
static void RequestLodging(void)
{
    TRegionState *With;                 /* with RegionAccountingCursor^ */
    TAccountingLodgingNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        for (FirstChildReferenceCursor = With->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            WithNode = (TAccountingLodgingNode *)FirstChildReferenceCursor->Child;
            FirstWeightedScore =
                OWNER_SCORES(ApplyWeightedScoreFactor(
                                 ApplyWeightedScoreFactor(NEUTRAL_PERCENT, (uint32_t)With->CompositePercent, 3),
                                 (uint32_t)With->BandCompositePercents[QuantizeBaseValueBand(WithNode->Fee)], 4),
                             5);
            SecondWeightedScore = ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor((uint32_t)AccountingScoreBytes[0], FirstWeightedScore, 9),
                (uint32_t)WithNode->ValueRatioScore, 8);
            WithNode->RequestedQuantity = MinInt32(
                CAPACITY(WithNode), (CAPACITY(WithNode) * SecondWeightedScore + NEUTRAL_PERCENT) / MAXIMUM_PERCENT);
        }
    }
}

/* phase 18 */
static void SumRequests(void)
{
    TRegionState *Unused;
    const TAccountingLodgingNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
    (void)Unused;
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        for (FirstChildReferenceCursor = RegionAccountingCursor->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            WithNode = (TAccountingLodgingNode *)FirstChildReferenceCursor->Child;
            RegionAccountingCursor->RequestedTotal =
                RegionAccountingCursor->RequestedTotal + WithNode->RequestedQuantity;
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
static void AllocateLodging(void)
{
    TRegionState *With;                 /* with RegionAccountingCursor^ */
    TAccountingLodgingNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        FirstChildReferenceCursor = With->FirstChildReferences;
        AccountingRemainder = 0;
        for (; FirstChildReferenceCursor != 0; FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            WithNode = (TAccountingLodgingNode *)FirstChildReferenceCursor->Child;
            if (With->AllowedTotal < With->RequestedTotal) {
                if (With->RequestedTotal > 0) {
                    AccountingTotal = WithNode->RequestedQuantity * RegionAccountingCursor->AllowedTotal;
                    AccountingRemainder =
                        AccountingTotal % RegionAccountingCursor->RequestedTotal + AccountingRemainder;
                    WithNode->OccupiedGuests = AccountingTotal / RegionAccountingCursor->RequestedTotal;
                    if (AccountingRemainder >= RegionAccountingCursor->RequestedTotal) {
                        WithNode->OccupiedGuests++;
                        AccountingRemainder = AccountingRemainder - RegionAccountingCursor->RequestedTotal;
                    }
                    WithNode->OccupiedGuests = MinInt32(WithNode->OccupiedGuests, CAPACITY(WithNode));
                } else
                    WithNode->OccupiedGuests = 0;
            } else
                WithNode->OccupiedGuests = WithNode->RequestedQuantity;
        }
    }
}

/* phase 24: does nothing */
static void VisitLodging(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        const TAccountingLodgingNode *With = LodgingCursor;
        if (OWNER(With) == PLAYER) {
        }
    }
}

/* phase 26 */
static void EarnLodgingFees(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        const TAccountingLodgingNode *With = LodgingCursor;
        if (PlacementRules[With->Kind].ClassID == 0)
            OWNER_LEDGER(CLASS_0_INCOME) = OWNER_LEDGER(CLASS_0_INCOME) + With->OccupiedGuests * With->Fee;
        else
            OWNER_LEDGER(CLASS_1_INCOME) = OWNER_LEDGER(CLASS_1_INCOME) + With->OccupiedGuests * With->Fee;
    }
}

/* phase 28 */
static void PayLodgingUpkeep(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        const TAccountingLodgingNode *With = LodgingCursor;
        if (PlacementRules[With->Kind].ClassID == 0)
            OWNER_LEDGER(CLASS_0_UPKEEP) = OWNER_LEDGER(CLASS_0_UPKEEP) + BuildingPrices[With->Kind].MaintenanceCost;
        else
            OWNER_LEDGER(CLASS_1_UPKEEP) = OWNER_LEDGER(CLASS_1_UPKEEP) + BuildingPrices[With->Kind].MaintenanceCost;
    }
}

/* Sets the rating of a building's tiles to AccountingTileRating; redraws them when it reaches another ten. */
static void ShowTileRating(const TAccountingLodgingNode *With)
{
    const void *Caller; /* the caller's `with` pointer */
    int LastX, LastY;
    (void)Caller;
    if (AccountingTileRating / 10 != TileRatingMap[With->TileX][With->TileY] / 10)
        AccountingRatingBandChanged = 1;
    else
        AccountingRatingBandChanged = 0;
    LastX = LAST_TILE_X(With);
    for (AccountingFootprintX = With->TileX; AccountingFootprintX <= LastX; AccountingFootprintX++) {
        LastY = LAST_TILE_Y(With);
        for (AccountingFootprintY = With->TileY; AccountingFootprintY <= LastY; AccountingFootprintY++) {
            TileRatingMap[AccountingFootprintX][AccountingFootprintY] = AccountingTileRating;
        }
    }
    if (AccountingRatingBandChanged != 0) {
        RefreshOverviewTileRatingArea(With->TileX, With->TileY, LAST_TILE_X(With), LAST_TILE_Y(With),
                                      OverviewMapFormPtr);
        if (MapOverlayFlags[MAP_OVERLAY_RATING] != 0)
            RedrawMapBetweenPoints(With->TileX, With->TileY, LAST_TILE_X(With), LAST_TILE_Y(With));
    }
}

/* phase 30 */
static void RateLodgingTiles(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        const TAccountingLodgingNode *With = LodgingCursor;
        AccountingTileRating =
            INT_QUOTIENT(PlacementRules[With->Kind].Capacity, With->OccupiedGuests * MAXIMUM_PERCENT);
        ShowTileRating(With);
    }
}

/* phase 32 */
static void SettleLodging(void)
{
    int Last;
    Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
        AccountingTotal =
            LEDGER(CLASS_0_INCOME) - LEDGER(CLASS_0_UPKEEP) + LEDGER(CLASS_1_INCOME) - LEDGER(CLASS_1_UPKEEP);
        LEDGER(BALANCE_CHANGE) = LEDGER(BALANCE_CHANGE) + AccountingTotal;
        AdjustActorBalance(AccountingTotal, AccountingLoopIndex);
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
    TRegionState *With;                       /* with RegionAccountingCursor^ */
    const TAccountingLodgingNode *WithNode; /* with FirstChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
            With->Boards[1].Bands[AccountingLoopIndex] = 0;
        }
        for (FirstChildReferenceCursor = With->FirstChildReferences; FirstChildReferenceCursor != 0;
             FirstChildReferenceCursor = FirstChildReferenceCursor->Next) {
            WithNode = (TAccountingLodgingNode *)FirstChildReferenceCursor->Child;
            AccountingValueBandIndex = QuantizeBaseValueBand(WithNode->Fee);
            RegionAccountingCursor->Boards[1].Bands[AccountingValueBandIndex] =
                RegionAccountingCursor->Boards[1].Bands[AccountingValueBandIndex] + WithNode->OccupiedGuests;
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
        for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
            With->Total = With->Bands[AccountingLoopIndex] + With->Total;
        }
    }
}

/* phase 38 */
static void SumGlobalGuests(void)
{
    union {
        TRegionStatistics *WithBoard; /* with GlobalStatistics^.SecondBoard */
        TRegionState *WithRegion;     /* with RegionAccountingCursor^ */
    } Shared;
    Shared.WithBoard = &GlobalStatistics->SecondBoard;
    Shared.WithBoard->Total = 0;
    for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
        Shared.WithBoard->Bands[AccountingLoopIndex] = 0;
    }
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        Shared.WithRegion = RegionAccountingCursor;
        GlobalStatistics->SecondBoard.Total = GlobalStatistics->SecondBoard.Total + Shared.WithRegion->Boards[1].Total;
        for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
            GlobalStatistics->SecondBoard.Bands[AccountingLoopIndex] =
                GlobalStatistics->SecondBoard.Bands[AccountingLoopIndex] +
                Shared.WithRegion->Boards[1].Bands[AccountingLoopIndex];
        }
    }
}

/* phase 40 */
static void CountActorGuests(void)
{
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= 8; AccountingLoopIndex++) {
        SetActorGuestCount(0, AccountingLoopIndex);
    }
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        const TAccountingLodgingNode *With = LodgingCursor;
        SetActorGuestCount(With->OccupiedGuests + GetActorGuestCount(OWNER(With)), OWNER(With));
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
        With->WeightedTargetPercent =
            APPLY_SCORE(APPLY_SCORE(APPLY_SCORE(PlacementRules[With->Kind].BaseScore, (uint32_t)With->Condition, 10),
                                    (uint32_t)With->DistanceLookupValue, 11),
                        (uint32_t)GetCoarseMapValue(With->TileX, With->TileY), 12);
    }
}

/* phase 56: the monthly price of a place */
static void RateCategoryValues(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        With->ValueRatioScore =
            ComputeCategoryValueRatioScore(With->Price * MAXIMUM_PERCENT / (CAPACITY(With) * 30),
                                           With->WeightedTargetPercent, GetTileStatisticsCategory(With->Kind));
        With->ValueBand = QuantizeCategoryValueBand(With->Price * MAXIMUM_PERCENT / (CAPACITY(With) * 30),
                                                    GetTileStatisticsCategory(With->Kind));
    }
}

/* phase 57: the capacity of the other classes, by category */
static void SumCategoryCapacity(void)
{
    TRegionState *With;                      /* with RegionAccountingCursor^ */
    const TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        ClearAccountingBoardTail(&With->Boards[0]);
        for (SecondChildReferenceCursor = With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            if (NODE_CLASS(WithNode) == 1)
                With->Boards[0].CategoryRows[GetTileStatisticsCategory(WithNode->Kind)].Bands[WithNode->ValueBand] =
                    CAPACITY(WithNode) +
                    With->Boards[0].CategoryRows[GetTileStatisticsCategory(WithNode->Kind)].Bands[WithNode->ValueBand];
            else if (NODE_CLASS(WithNode) == 2)
                With->Boards[0].CategoryValues[GetTileStatisticsCategory(WithNode->Kind) - 3] =
                    CAPACITY(WithNode) + With->Boards[0].CategoryValues[GetTileStatisticsCategory(WithNode->Kind) - 3];
        }
        for (AccountingCategoryIndex = 0; AccountingCategoryIndex <= 2; AccountingCategoryIndex++) {
            for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
                With->Boards[0].CategoryRows[AccountingCategoryIndex].Total =
                    With->Boards[0].CategoryRows[AccountingCategoryIndex].Total +
                    With->Boards[0].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex];
            }
        }
    }
}

/* phase 58 */
static void RequestCategories(void)
{
    TRegionState *With;                /* with RegionAccountingCursor^ */
    TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        for (SecondChildReferenceCursor = With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            if (NODE_CLASS(WithNode) == 1) {
                FirstWeightedScore = OWNER_SCORES(
                    APPLY_SCORE(
                        APPLY_SCORE(NEUTRAL_PERCENT,
                                    (uint32_t)ComputeClampedHalfPercentRatio(
                                        With->Boards[2].Total,
                                        With->Boards[0].CategoryRows[GetTileStatisticsCategory(WithNode->Kind)].Total),
                                    13),
                        (uint32_t)ComputeClampedHalfPercentRatio(
                            With->Boards[2].Bands[WithNode->ValueBand],
                            With->Boards[0]
                                .CategoryRows[GetTileStatisticsCategory(WithNode->Kind)]
                                .Bands[WithNode->ValueBand]),
                        14),
                    15);
            } else
                FirstWeightedScore = OWNER_SCORES(
                    APPLY_SCORE(NEUTRAL_PERCENT,
                                (uint32_t)ComputeClampedHalfPercentRatio(
                                    With->Boards[2].Total,
                                    With->Boards[0].CategoryValues[GetTileStatisticsCategory(WithNode->Kind) - 3]),
                                18),
                    19);
            SecondWeightedScore = ApplyWeightedScoreFactor(
                ApplyWeightedScoreFactor((uint32_t)AccountingScoreBytes[0], (uint32_t)WithNode->ValueRatioScore, 22),
                FirstWeightedScore, 23);
            WithNode->RequestedQuantity = MinInt32(
                CAPACITY(WithNode), (CAPACITY(WithNode) * SecondWeightedScore + NEUTRAL_PERCENT) / MAXIMUM_PERCENT);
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
    TRegionState *With;                      /* with RegionAccountingCursor^ */
    const TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        for (SecondChildReferenceCursor = With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            AccountingCategoryIndex = GetTileStatisticsCategory(WithNode->Kind);
            switch (NODE_CLASS(WithNode)) {
                case 1:
                    With->Boards[2].CategoryRows[AccountingCategoryIndex].Total =
                        With->Boards[2].CategoryRows[AccountingCategoryIndex].Total + WithNode->RequestedQuantity;
                    With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand] =
                        With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand] +
                        WithNode->RequestedQuantity;
                    break;
                case 2:
                    With->Boards[2].CategoryValues[AccountingCategoryIndex - 3] =
                        With->Boards[2].CategoryValues[AccountingCategoryIndex - 3] + WithNode->RequestedQuantity;
                    break;
            }
        }
    }
}

/* phase 64: guests a band cannot serve ask in the next lower one */
static void AllowBandRequests(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TRegionState *With = RegionAccountingCursor;
        for (AccountingCategoryIndex = 0; AccountingCategoryIndex <= 2; AccountingCategoryIndex++) {
            AccountingRemainder = 0;
            for (AccountingLoopIndex = BAND_COUNT - 1; AccountingLoopIndex >= 0; AccountingLoopIndex--) {
                With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex] =
                    MinInt32(With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex],
                             With->Boards[2].Bands[AccountingLoopIndex] + AccountingRemainder);
                AccountingRemainder = With->Boards[2].Bands[AccountingLoopIndex] + AccountingRemainder -
                                      With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[AccountingLoopIndex];
            }
        }
    }
}

/* phase 66 */
static void AllowCategoryRequests(void)
{
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        TRegionState *With = RegionAccountingCursor;
        for (AccountingCategoryIndex = 3; AccountingCategoryIndex <= 9; AccountingCategoryIndex++) {
            switch (AccountingCategoryIndex) {
                case 7:
                case 9:
                case 8:
                case 6:
                    With->Boards[3].CategoryValues[AccountingCategoryIndex - 3] =
                        MinInt32(With->Boards[0].CategoryValues[AccountingCategoryIndex - 3], With->Boards[2].Total);
                    break;
                default:
                    With->Boards[3].CategoryValues[AccountingCategoryIndex - 3] =
                        MinInt32(With->Boards[2].CategoryValues[AccountingCategoryIndex - 3], With->Boards[2].Total);
                    break;
            }
        }
    }
}

/* phase 68: as phase 22, with a remainder for each category and band */
static void AllocateCategories(void)
{
    TRegionState *With;                /* with RegionAccountingCursor^ */
    TAccountingCategoryNode *WithNode; /* with SecondChildReferenceCursor^.Child^ */
    for (RegionAccountingCursor = RegionHead; RegionAccountingCursor != 0;
         RegionAccountingCursor = RegionAccountingCursor->Next) {
        With = RegionAccountingCursor;
        for (AccountingCategoryIndex = 0; AccountingCategoryIndex <= 2; AccountingCategoryIndex++) {
            for (AccountingLoopIndex = 0; AccountingLoopIndex <= BAND_COUNT - 1; AccountingLoopIndex++) {
                CategoryBandRemainders[AccountingCategoryIndex][AccountingLoopIndex] = 0;
            }
        }
        for (AccountingCategoryIndex = 3; AccountingCategoryIndex <= 9; AccountingCategoryIndex++) {
            CategoryRemainders[AccountingCategoryIndex] = 0;
        }
        for (SecondChildReferenceCursor = With->SecondChildReferences; SecondChildReferenceCursor != 0;
             SecondChildReferenceCursor = SecondChildReferenceCursor->Next) {
            WithNode = (TAccountingCategoryNode *)SecondChildReferenceCursor->Child;
            if (!IN_SET(ResetAmountBuildingKinds, WithNode->Kind) &&
                !IN_SET(RevenueRateCappedBuildingKinds, WithNode->Kind)) {
                AccountingCategoryIndex = GetTileStatisticsCategory(WithNode->Kind);
                switch (NODE_CLASS(WithNode)) {
                    case 1:
                        if (With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand] ==
                            With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand])
                            WithNode->AllocatedQuantity = WithNode->RequestedQuantity;
                        else if (With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand] > 0) {
                            AccountingTotal =
                                With->Boards[3].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand] *
                                WithNode->RequestedQuantity;
                            CategoryBandRemainders[AccountingCategoryIndex][WithNode->ValueBand] =
                                CategoryBandRemainders[AccountingCategoryIndex][WithNode->ValueBand] +
                                AccountingTotal %
                                    With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand];
                            WithNode->AllocatedQuantity =
                                AccountingTotal /
                                With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand];
                            if (CategoryBandRemainders[AccountingCategoryIndex][WithNode->ValueBand] >=
                                With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand]) {
                                WithNode->AllocatedQuantity++;
                                CategoryBandRemainders[AccountingCategoryIndex][WithNode->ValueBand] =
                                    CategoryBandRemainders[AccountingCategoryIndex][WithNode->ValueBand] -
                                    With->Boards[2].CategoryRows[AccountingCategoryIndex].Bands[WithNode->ValueBand];
                            }
                            WithNode->AllocatedQuantity = MinInt32(WithNode->AllocatedQuantity, CAPACITY(WithNode));
                        }
                        break;
                    case 2:
                        if (With->Boards[2].CategoryValues[AccountingCategoryIndex - 3] ==
                            With->Boards[3].CategoryValues[AccountingCategoryIndex - 3])
                            WithNode->AllocatedQuantity = WithNode->RequestedQuantity;
                        else if (With->Boards[2].CategoryValues[AccountingCategoryIndex - 3] > 0) {
                            AccountingTotal = With->Boards[3].CategoryValues[AccountingCategoryIndex - 3] *
                                              WithNode->RequestedQuantity;
                            CategoryRemainders[AccountingCategoryIndex] =
                                CategoryRemainders[AccountingCategoryIndex] +
                                AccountingTotal % With->Boards[2].CategoryValues[AccountingCategoryIndex - 3];
                            WithNode->AllocatedQuantity =
                                AccountingTotal / With->Boards[2].CategoryValues[AccountingCategoryIndex - 3];
                            if (CategoryRemainders[AccountingCategoryIndex] >=
                                With->Boards[2].CategoryValues[AccountingCategoryIndex - 3]) {
                                WithNode->AllocatedQuantity++;
                                CategoryRemainders[AccountingCategoryIndex] =
                                    CategoryRemainders[AccountingCategoryIndex] -
                                    With->Boards[2].CategoryValues[AccountingCategoryIndex - 3];
                            }
                            WithNode->AllocatedQuantity = MinInt32(WithNode->AllocatedQuantity, CAPACITY(WithNode));
                        }
                        break;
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
        With->CapacityPercent = With->AllocatedQuantity * MAXIMUM_PERCENT / CAPACITY(With);
    }
}

/* phase 72 */
static void RateCategoryTiles(void)
{
    TAccountingCategoryNode *With; /* with SecondChildAccountingCursor^ */
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        With = CategoryCursor;
        AccountingTileRating = With->CapacityPercent;
        ShowTileRating((TAccountingLodgingNode *)With);
    }
}

/* phase 74 */
static void EarnCategoryPrices(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        const TAccountingCategoryNode *With = CategoryCursor;
        if (PlacementRules[With->Kind].ClassID == 2) {
            OWNER_LEDGER(CLASS_2_INCOME) =
                OWNER_LEDGER(CLASS_2_INCOME) +
                ((uint32_t)With->CapacityPercent * With->Price + NEUTRAL_PERCENT) / MAXIMUM_PERCENT;
        } else
            OWNER_LEDGER(CLASS_3_INCOME) =
                OWNER_LEDGER(CLASS_3_INCOME) +
                ((uint32_t)With->CapacityPercent * With->Price + NEUTRAL_PERCENT) / MAXIMUM_PERCENT;
    }
}

/* phase 76 */
static void PayCategoryUpkeep(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        const TAccountingCategoryNode *With = CategoryCursor;
        if (PlacementRules[With->Kind].ClassID == 2)
            OWNER_LEDGER(CLASS_2_UPKEEP) = OWNER_LEDGER(CLASS_2_UPKEEP) + BuildingPrices[With->Kind].MaintenanceCost;
        else
            OWNER_LEDGER(CLASS_3_UPKEEP) = OWNER_LEDGER(CLASS_3_UPKEEP) + BuildingPrices[With->Kind].MaintenanceCost;
    }
}

/* phase 78 */
static void SettleCategories(void)
{
    int Last;
    Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
        AccountingTotal =
            LEDGER(CLASS_2_INCOME) - LEDGER(CLASS_2_UPKEEP) + LEDGER(CLASS_3_INCOME) - LEDGER(CLASS_3_UPKEEP);
        LEDGER(BALANCE_CHANGE) = LEDGER(BALANCE_CHANGE) + AccountingTotal;
        AdjustActorBalance(AccountingTotal, AccountingLoopIndex);
    }
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 2, OwnerLedger[CLASS_2_INCOME][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 6, -OwnerLedger[CLASS_2_UPKEEP][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 3, OwnerLedger[CLASS_3_INCOME][PLAYER], FinanceMenuFormPtr);
    AddFinanceAccountValue(FIRST_PERIOD_ACCOUNT + 7, -OwnerLedger[CLASS_3_UPKEEP][PLAYER], FinanceMenuFormPtr);
    RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
}

/* phase 80 */
static void WearLodging(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        TAccountingLodgingNode *With = LodgingCursor;
        if (With->Condition > 0 && (DecayProbabilities[0] > Random(100)))
            With->Condition--;
    }
}

/* phase 82 */
static void WearCategories(void)
{
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        TAccountingCategoryNode *With = CategoryCursor;
        if (With->Condition > 0 && (DecayProbabilities[(int8_t)NODE_CLASS(With)] > Random(100)))
            With->Condition--;
    }
}

/* phase 88 */
static void SumActorCapacity(void)
{
    TActorStatusTable *With; /* with ActorStatusPtr^ */
    union {
        TAccountingCategoryNode
            *WithNode; /* with FirstChildAccountingCursor^, then with SecondChildAccountingCursor^ */
        struct {
            int Unused, Last;
        } Actors;
    } Shared;
    With = ActorStatusPtr;
    Shared.Actors.Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Shared.Actors.Last; AccountingLoopIndex++) {
        With->ClassZeroValueTotals[AccountingLoopIndex - 1] = 0;
        With->ClassOneOrTwoValueTotals[AccountingLoopIndex - 1] = 0;
    }
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        Shared.WithNode = (TAccountingCategoryNode *)LodgingCursor;
        With->ClassZeroValueTotals[OWNER(Shared.WithNode) - 1] =
            With->ClassZeroValueTotals[OWNER(Shared.WithNode) - 1] + CAPACITY(Shared.WithNode);
    }
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        Shared.WithNode = CategoryCursor;
        With->ClassOneOrTwoValueTotals[OWNER(Shared.WithNode) - 1] =
            With->ClassOneOrTwoValueTotals[OWNER(Shared.WithNode) - 1] + CAPACITY(Shared.WithNode);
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
    } Shared;
    Shared.Actors.Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Shared.Actors.Last; AccountingLoopIndex++) {
        ActorStatusPtr->WeightedValueRatioAverages[AccountingLoopIndex - 1] = 0;
    }
    for (CategoryCursor = CategoryHead; CategoryCursor != 0; CategoryCursor = CategoryCursor->Next) {
        Shared.With = CategoryCursor;
        ActorStatusPtr->WeightedValueRatioAverages[OWNER(Shared.With) - 1] =
            ActorStatusPtr->WeightedValueRatioAverages[OWNER(Shared.With) - 1] +
            (uint32_t)Shared.With->ValueRatioScore * CAPACITY(Shared.With);
    }
    Shared.Actors.Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Shared.Actors.Last; AccountingLoopIndex++) {
        if (ActorStatusPtr->ClassOneOrTwoValueTotals[AccountingLoopIndex - 1] > 0)
            ActorStatusPtr->WeightedValueRatioAverages[AccountingLoopIndex - 1] =
                ActorStatusPtr->WeightedValueRatioAverages[AccountingLoopIndex - 1] /
                ActorStatusPtr->ClassOneOrTwoValueTotals[AccountingLoopIndex - 1];
        else
            ActorStatusPtr->WeightedValueRatioAverages[AccountingLoopIndex - 1] = NEUTRAL_PERCENT;
    }
}

/* phase 92 */
static void RateActors(void)
{
    TActorStatusTable *With; /* with ActorStatusPtr^ */
    int Last;
    With = ActorStatusPtr;
    Last = LAST_ACTOR;
    for (AccountingLoopIndex = 1; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
        if (With->ClassZeroValueTotals[AccountingLoopIndex - 1] > 0)
            With->ClassCapacityRatioScores[AccountingLoopIndex - 1] =
                MaxInt32(0, MinInt32(MAXIMUM_PERCENT, With->ClassOneOrTwoValueTotals[AccountingLoopIndex - 1] * 5 /
                                                          With->ClassZeroValueTotals[AccountingLoopIndex - 1]));
        else
            With->ClassCapacityRatioScores[AccountingLoopIndex - 1] = NEUTRAL_PERCENT;
        With->Ratings[AccountingLoopIndex - 1] = BlendTowardTargetScore(
            BlendTowardTargetScore((uint32_t)With->Ratings[AccountingLoopIndex - 1],
                                   NormalizeScorePercent(With->WeightedValueRatioAverages[AccountingLoopIndex - 1], 36),
                                   36),
            (uint32_t)With->ClassCapacityRatioScores[AccountingLoopIndex - 1], 37);
    }
}

/* phase 100: a bankrupt company is for sale; the player's first 100,000, million and ten million */
static void ReportFortunes(void)
{
    int Last;
    Last = LAST_ACTOR;
    for (AccountingLoopIndex = 2; AccountingLoopIndex <= Last; AccountingLoopIndex++) {
        if (IsActorNewlyBankrupt(AccountingLoopIndex) &&
            ActorStatusPtr->BankruptcyEventIssued[AccountingLoopIndex - 1] == 0) {
            ArmTimedEvent(ACTOR_LIQUIDATION_EVENT, AccountingLoopIndex, 0,
                          ComputeActorPropertyValue(AccountingLoopIndex) / 5 * 3 + 1000, 0, ViewportOriginY,
                          ViewportOriginX);
            ActorStatusPtr->BankruptcyEventIssued[AccountingLoopIndex - 1] = 1;
        }
    }
    if (ScenarioStateFlags[SCENARIO_CHEAT_USED_FLAG] == 0 && EndingFinanceColorState[FREE_BUILD_MODE_FLAG] == 0) {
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
        switch (CategoryCursor->Kind) {
            case 26:
                switch (Random(2)) {
                    case 0:
                        AdjustOriginActorsNearClearRegionRoadTile(17);
                        break;
                    case 1:
                        AdjustOriginActorsNearClearRegionRoadTile(18);
                        break;
                }
                break;
            case 10:
                switch (Random(2)) {
                    case 0:
                        AdjustOriginActorsNearClearRegionRoadTile(21);
                        break;
                    case 1:
                        AdjustOriginActorsNearClearRegionRoadTile(22);
                        break;
                }
                break;
            case 27:
                switch (Random(2)) {
                    case 0:
                        AdjustOriginActorsNearClearRegionRoadTile(19);
                        break;
                    case 1:
                        AdjustOriginActorsNearClearRegionRoadTile(20);
                        break;
                }
                break;
            case SURF_RENTAL_TILE_KIND:
                switch (Random(2)) {
                    case 0:
                        AdjustOriginActorsNearClearFlatWaterTile(32);
                        break;
                    case 1:
                        AdjustOriginActorsNearClearFlatWaterTile(33);
                        break;
                }
                break;
        }
    }
}

/* phase 130: computer players raise the fees of full buildings and cut those of dear ones */
static void AdjustFees(void)
{
    for (LodgingCursor = LodgingHead; LodgingCursor != 0; LodgingCursor = LodgingCursor->Next) {
        TAccountingLodgingNode *With = LodgingCursor;
        if (OWNER(With) != PLAYER) {
            if (PlacementRules[With->Kind].Capacity == With->OccupiedGuests)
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
    switch (Phase) {
        case 2:
            ClearLedger();
            break;
        case 4:
            ChargeCompanies();
            break;
        case 6:
            SumLodgingCapacity();
            break;
        case 8:
            UpdateRegionScores();
            break;
        case 10:
            ClearRegionTotals();
            break;
        case 12:
            WeighLodgingTargets();
            break;
        case 14:
            RateLodgingValues();
            break;
        case 16:
            RequestLodging();
            break;
        case 18:
            SumRequests();
            break;
        case 20:
            LimitRequests();
            break;
        case 22:
            AllocateLodging();
            break;
        case 24:
            VisitLodging();
            break;
        case 26:
            EarnLodgingFees();
            break;
        case 28:
            PayLodgingUpkeep();
            break;
        case 29:
            RefreshMenu();
            break;
        case 30:
            RateLodgingTiles();
            break;
        case 32:
            SettleLodging();
            break;
        case 34:
            CountGuestsByBand();
            break;
        case 36:
            SumGuests();
            break;
        case 38:
            SumGlobalGuests();
            break;
        case 40:
            CountActorGuests();
            break;
        case 50:
            CopyGuests();
            break;
        case 52:
            TransformGuests();
            break;
        case 54:
            WeighCategoryTargets();
            break;
        case 56:
            RateCategoryValues();
            break;
        case 57:
            SumCategoryCapacity();
            break;
        case 58:
            RequestCategories();
            break;
        case 60:
            ClearCategoryRequests();
            break;
        case 62:
            SumCategoryRequests();
            break;
        case 64:
            AllowBandRequests();
            break;
        case 66:
            AllowCategoryRequests();
            break;
        case 68:
            AllocateCategories();
            break;
        case 70:
            RateCategoryCapacity();
            break;
        case 71:
            RefreshMenu();
            break;
        case 72:
            RateCategoryTiles();
            break;
        case 74:
            EarnCategoryPrices();
            break;
        case 76:
            PayCategoryUpkeep();
            break;
        case 78:
            SettleCategories();
            break;
        case 80:
            WearLodging();
            break;
        case 82:
            WearCategories();
            break;
        case 88:
            SumActorCapacity();
            break;
        case 90:
            AverageValueRatios();
            break;
        case 92:
            RateActors();
            break;
        case 100:
            ReportFortunes();
            break;
        case 120:
            SpawnVisitors();
            break;
        case 130:
            AdjustFees();
            break;
        case 132:
            AdjustPrices();
            break;
        case 139:
            RecordFinanceHistorySample(FinanceMenuFormPtr);
            RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
            break;
        default:
            if (ActorUpdateFlags[1] != 0)
                StepNextActorTask();
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00014f64 */
/* the owner of the building's tile, and how many years pass between its renovations */
#define TILE_OWNER TileOwnerIdMap[With->X][With->Y]
#define OWNER_PERIOD RenovationPeriods[TILE_OWNER - 1]
#define REPAIR_COST ComputeBuildingRepairCost(With->StructureKind, With->Condition)
void NEAR RunAnnualAccountingRollover(void)
{
    uint16_t Unused;
    TRegionChildNode *With; /* with FinanceMenuFormPtr^, then with FirstChildCursor^ and SecondChildCursor^ */
    (void)Unused;
    With = (TRegionChildNode *)FinanceMenuFormPtr;
    RollFinanceAccountValues((TFinanceWindowState *)With);
    if (GameFeatureFlags[FEATURE_AUTO_FINANCE_DISPLAY] != 0)
        OpenFinanceView(1, (TFinanceWindowState *)With);
    for (FirstChildAccountingCursor = FirstRegionChildHead; FirstChildAccountingCursor != 0;
         FirstChildAccountingCursor = ((TRegionChildNode *)FirstChildAccountingCursor)->Next) {
        With = FirstChildAccountingCursor;
        if (OWNER_PERIOD > 0 && GetCalendarYear(GameCalendar) % OWNER_PERIOD == 0) {
            if (TILE_OWNER == PLAYER) {
                AdjustActorBalance(-REPAIR_COST, TILE_OWNER);
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -REPAIR_COST, FinanceMenuFormPtr);
            }
            With->Condition = FULL_BUILDING_CONDITION;
        }
    }
    for (SecondChildAccountingCursor = SecondRegionChildHead; SecondChildAccountingCursor != 0;
         SecondChildAccountingCursor = ((TRegionChildNode *)SecondChildAccountingCursor)->Next) {
        With = SecondChildAccountingCursor;
        if (OWNER_PERIOD > 0 && GetCalendarYear(GameCalendar) % OWNER_PERIOD == 0) {
            if (TILE_OWNER == PLAYER) {
                AdjustActorBalance(-REPAIR_COST, TILE_OWNER);
                AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -REPAIR_COST, FinanceMenuFormPtr);
            }
            With->Condition = FULL_BUILDING_CONDITION;
        }
    }
    switch (EconomyDifficulty) {
        case ECONOMY_DIFFICULTY_EASY:
            LoanLimit = LoanLimit + 100000;
            break;
        case ECONOMY_DIFFICULTY_NORMAL:
            LoanLimit = LoanLimit + 50000;
            break;
        case ECONOMY_DIFFICULTY_HARD:
            LoanLimit = LoanLimit + 10000;
            break;
    }
}
#undef TILE_OWNER
#undef OWNER_PERIOD
#undef REPAIR_COST
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00015212 */
/* Nested in DispatchAccountingTick. */
void NEAR AdvancePlacementCountdowns(uint16_t Enclosing)
{
    TPlacementNode *Current, *Following;
    for (Current = PlacementHead; Current != 0; Current = Following) {
        Following = Current->Next;
        Current->TicksRemaining = Current->TicksRemaining - 1;
        if (Current->TicksRemaining <= 0) {
            if (InfoBoxFormPtr->InfoBoxActive != 0 && Current->CellX <= LOW_INT(InfoBoxFormPtr->PackedMapPoint) &&
                Current->CellY <= HIGH_INT(InfoBoxFormPtr->PackedMapPoint) &&
                Footprints[Current->Kind].Width + Current->CellX > LOW_INT(InfoBoxFormPtr->PackedMapPoint) &&
                Footprints[Current->Kind].Height + Current->CellY > HIGH_INT(InfoBoxFormPtr->PackedMapPoint))
                HideInfoBox(InfoBoxFormPtr);
            CompleteTimedPlacement(Current);
        }
    }
}
#endif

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
        RunAccountingPhase(AccountingTick);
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
#define READ_BOUND(Table) Table[BoundIndex] = ReadInteger(DataFile)
#define READ_CATEGORY_TARGETS(Table)                                                                                   \
    for (AccountingCategoryIndex = 0; AccountingCategoryIndex <= 9; AccountingCategoryIndex++) {                       \
        Table[AccountingCategoryIndex] = ReadInteger(DataFile);                                                        \
        ReadEnd(DataFile);                                                                                             \
    }
void LoadAccountingTablesFromFile(void)
{
    TText DataFile;
    int8_t BoundIndex;
    uint8_t Temp[256];
    AssignText(DataFile, (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_TEXT("abrechne.dat")), Temp));
    ResetText(DataFile);
    for (BoundIndex = 0; BoundIndex <= 37; BoundIndex++) {
        ReadLnEnd(DataFile); /* each value follows a line of comment */
        READ_BOUND(WeightNumerators);
        ReadEnd(DataFile);
        READ_BOUND(WeightDenominators);
        ReadEnd(DataFile);
        READ_BOUND(PercentLowerBounds);
        ReadEnd(DataFile);
        READ_BOUND(PercentUpperBounds);
        ReadLnEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    BaseLowerTarget = ReadInteger(DataFile);
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    BaseUpperTarget = ReadInteger(DataFile);
    ReadLnEnd(DataFile);
    BaseTargetRange = BaseUpperTarget - BaseLowerTarget;
    ReadLnEnd(DataFile);
    READ_CATEGORY_TARGETS(CategoryLowerTargets)
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    READ_CATEGORY_TARGETS(CategoryUpperTargets)
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000157dc */
void InitializeAccountingTables(void)
{
    WeightNumerators = GetMem(0x98);
    WeightDenominators = GetMem(0x98);
    PercentLowerBounds = GetMem(0x98);
    PercentUpperBounds = GetMem(0x98);
    LoadAccountingTablesFromFile();
    AccountingDayMark = 0;
    AccountingTick = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001582f */
#define FREE_POINTER(P, Size) FreeMem((P), Size)
void FreeAccountingTables(void)
{
    FREE_POINTER(WeightNumerators, 0x98);
    FREE_POINTER(WeightDenominators, 0x98);
    FREE_POINTER(PercentLowerBounds, 0x98);
    FREE_POINTER(PercentUpperBounds, 0x98);
}
#endif
