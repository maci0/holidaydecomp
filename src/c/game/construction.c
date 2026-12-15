/* BAUEN.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "game/construction.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150373 */
/* FRAME 2 */
void InitializeAuctionBidLimits(int32_t Amount)
{
    int ActorIndex;
    for (ActorIndex = 1;; ActorIndex++) {
        AuctionBidLimits[ActorIndex] = ComputeActorAuctionBidLimit((uint8_t)ActorIndex, Amount);
        if (ActorIndex == 8)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001513f6 */
/* FRAME 8 */
uint8_t NEAR PrepareActorBuildSearchSeed(uint8_t ActorIndex)
{
    struct {
        uint8_t Pad1;
        uint8_t SeedFound;
        int32_t SearchSeed;
        uint8_t Pad2;
        uint8_t Result;
    } L; /* Delphi frame: [bp-7], [bp-6], [bp-1] */
    L.SearchSeed = (CandidatePointsPtr - 2)[ActorIndex];
    L.SeedFound = FindActorBuildSeedInRegion(ActorIndex, &L.SearchSeed);
    if (L.SeedFound != 0)
        (SearchSeedPointsPtr - 2)[ActorIndex] = L.SearchSeed;
    L.Result = L.SeedFound;
    return L.Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152060 */
uint8_t NEAR TryFindActorRoadBuildPoint(uint8_t Actor)
{
    uint8_t Result;
    uint8_t PositionFound;
    PositionFound = TryPrepareQueuedBuildPosition(Actor);
    Result = PositionFound;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152cc1 */
void AssignActorBuildingChoice(uint8_t BuildingKind, uint8_t ActorIndex)
{
    (AITaskStateTablePtr + ActorIndex)[-2] = 1;
    _DL = BuildingKind;
    (AIChosenBuildingTablePtr + ActorIndex)[-2] = _DL;
    (AIBuildStateTablePtr + ActorIndex)[-2] = 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00153a6c */
#define FREE_POINTER(P, Size) FreeMem(*(TObject NEAR *)&(P), Size)
/* FRAME 2 */
void ReleaseBuildState(void)
{
    uint8_t Actor;
    for (Actor = 2;; Actor++) {
        ReleaseCoordinateQueue(&(RouteCandidateQueues - 2)[Actor]);
        ReleaseCoordinateQueue(&(FootprintRouteQueues - 2)[Actor]);
        if (Actor == 8)
            break;
    }
    FreeMem(ConstructionActorWordTables[0], 14);
    FreeMem(ConstructionActorWordTables[1], 14);
    FreeMem(ConstructionActorWordTables[2], 14);
    FreeMem(ConstructionActorWordTables[3], 14);
    FREE_POINTER(SearchSeedPointsPtr, 28);
    FREE_POINTER(CandidatePointsPtr, 28);
    FreeMem(RouteStartPoints, 28);
    FreeMem(RouteStartDirections, 7);
    FREE_POINTER(AIBuildStateTablePtr, 7);
    FREE_POINTER(AITaskStateTablePtr, 7);
    FreeMem(AIChosenCategoryTablePtr, 7);
    FreeMem(CategoryCapacities, 0x16C);
    FreeMem(AIBuildBeforeCoverageFlags, 7);
    FreeMem(AIInitialRouteFlags, 7);
    FREE_POINTER(AIChosenBuildingTablePtr, 7);
    FreeMem(AIBuildStepStateTablePtr, 0x54);
    FREE_POINTER(FootprintRouteQueues, 0x54);
    FREE_POINTER(RouteCandidateQueues, 0x54);
    FreeMem(BuildingChoiceBuckets, 0x215);
}
#endif
