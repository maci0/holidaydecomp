/* BAUEN.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "game/world_objects.h"
#include "ui/game_over.h"
#include "game/map.h"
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
/* ADDRESS: MAIN 0x00150523 */
/* one rule's matching building kinds, Items[1..Count] */
typedef struct {
    uint8_t Count, Items[40];
} TBuildingChoiceBucket;
#define BUCKETS (*(TBuildingChoiceBucket * NEAR *)&BuildingChoiceBuckets)
/* FRAME 2 */
void AddBuildingToMatchingChoices(uint8_t BuildingKind)
{
    int8_t RuleIndex;
    for (RuleIndex = 0;; RuleIndex++) {
        if (MatchesBuildingChoiceRule(BuildingKind, RuleIndex)) {
            BUCKETS[RuleIndex].Count++;
            _CL = BuildingKind;
            _DX = BUCKETS[RuleIndex].Count;
            (BUCKETS[RuleIndex].Items - 1)[_DX] = _CL;
        }
        if (RuleIndex == 10)
            break;
    }
}
#undef BUCKETS
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150582 */
/* FRAME 2 */
uint8_t NEAR TryOffsetBuildCoordinate(TPoint *Coordinate, uint8_t Distance, uint8_t Direction)
{
    uint8_t Result, Success;
    Success = 1;
    if (Direction == 0) {
        if (250 - Distance >= Coordinate->Y)
            Coordinate->Y = Distance + Coordinate->Y;
        else
            Success = 0;
    } else if (Direction == 1) {
        if (250 - Distance >= Coordinate->X)
            Coordinate->X = Distance + Coordinate->X;
        else
            Success = 0;
    } else if (Direction == 2) {
        if (Distance <= Coordinate->Y)
            Coordinate->Y = Coordinate->Y - Distance;
        else
            Success = 0;
    } else if (Direction == 3) {
        if (Distance <= Coordinate->X)
            Coordinate->X = Coordinate->X - Distance;
        else
            Success = 0;
    } else
        Success = 0;
    Result = Success;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015064b */
/* FRAME 2 */
uint8_t NEAR ClassifyBuildRouteTile(uint16_t TileY, uint16_t TileX)
{
    uint8_t Result, TileClass;
    if (IsValidPackedMapPoint(MAKE_LONG(TileX, TileY)) == 0)
        TileClass = 6;
    else if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY]))
        TileClass = 3;
    else if (TerrainBaseKindMap[TileX][TileY] == WATER_TERRAIN)
        TileClass = 1;
    else if (IN_RANGE(TerrainBaseKindMap[TileX][TileY], FIRST_ROAD_TERRAIN, LAST_RIVER_BRIDGE_TERRAIN))
        TileClass = 4;
    else if (TerrainBaseKindMap[TileX][TileY] > LAST_RIVER_BRIDGE_TERRAIN &&
             TerrainBaseKindMap[TileX][TileY] <= LAST_RIVER_TERRAIN &&
             !IN_SET(RestrictedLineTerrainKinds, TerrainBaseKindMap[TileX][TileY]))
        TileClass = 2;
    else if (!IN_SET(BuildRouteSlopeKinds, TerrainSlopeKindMap[TileX][TileY]))
        TileClass = 5;
    else
        TileClass = 0;
    Result = TileClass;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150cb6 */
/* a road or river bridge tile (kinds 10..58) of Actor at the scan position */
#define IS_ACTOR_ROAD_TILE                                                                                             \
    (IsValidMapPoint(ScanX, ScanY) && TerrainBaseKindMap[ScanX][ScanY] >= 10 &&                                        \
     TerrainBaseKindMap[ScanX][ScanY] <= 58 && TileOwnerIdMap[ScanX][ScanY] == Actor)
/* FRAME 8 */
uint8_t NEAR HasActorRoadCoverage(uint8_t Actor, int TileX, int TileY, uint8_t Width, uint8_t Height)
{ /* every column, or else every row, of the footprint and its border has a road tile within 3 tiles */
    uint8_t Result;
    int ScanX, ScanY;
    uint8_t StripCovered;
    Result = 0;
    StripCovered = 1;
    ScanX = TileX - 1;
    for (;;) {
        if (Width + TileX < ScanX || StripCovered == 0)
            break;
        StripCovered = 0;
        ScanY = TileY - 3;
        for (;;) {
            if (UNFOLDED(Height + TileY - 1) + 3 < ScanY || StripCovered)
                break;
            if (IS_ACTOR_ROAD_TILE)
                StripCovered = 1;
            ScanY++;
        }
        ScanX++;
    }
    if (StripCovered)
        Result = 1;
    else {
        StripCovered = 1;
        ScanY = TileY - 1;
        for (;;) {
            if (Height + TileY < ScanY || StripCovered == 0)
                break;
            StripCovered = 0;
            ScanX = TileX - 3;
            for (;;) {
                if (UNFOLDED(Width + TileX - 1) + 3 < ScanX || StripCovered)
                    break;
                if (IS_ACTOR_ROAD_TILE)
                    StripCovered = 1;
                ScanX++;
            }
            ScanY++;
        }
        if (StripCovered)
            Result = 1;
    }
    return Result;
}
#undef IS_ACTOR_ROAD_TILE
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
/* ADDRESS: MAIN 0x00151454 */
/* FRAME 8 */
uint8_t NEAR FindActorBuildingPlacement(uint8_t ActorIndex)
{
    uint8_t Result;
    int32_t BuildSite; /* a packed map point */
    uint8_t SiteFound;
    BuildSite = (SearchSeedPointsPtr - 2)[ActorIndex];
    SiteFound = FindActorBuildSiteNearSeed(ActorIndex, &BuildSite);
    if (SiteFound)
        (CandidatePointsPtr - 2)[ActorIndex] = BuildSite;
    Result = SiteFound;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00151f44 */
/* FRAME 14 */
/* IF CHAIN */
uint8_t NEAR TryPrepareQueuedBuildPosition(uint8_t Actor)
{
    uint8_t Result, PositionFound, QueueEmpty;
    int32_t Attempts;
    TPoint RouteCoord;
    uint8_t RouteDirection, TileClass;
    PositionFound = 0;
    QueueEmpty = 0;
    Attempts = 1;
    for (;;) {
        if (Attempts > 10 || PositionFound != 0 || QueueEmpty != 0)
            break;
        if (SelectQueuedRouteStart(Actor)) {
            RouteCoord = (RouteStartCoordinates - 2)[Actor];
            RouteDirection = (RouteStartDirectionBytes - 2)[Actor];
            if ((AIInitialRouteFlagBytes - 2)[Actor] != 0)
                TryLevelTerrainEdge(RouteCoord.Y, RouteCoord.X, RouteDirection, Actor);
            if (TryOffsetBuildCoordinate(&RouteCoord, 1, RouteDirection)) {
                TileClass = ClassifyBuildRouteTile(RouteCoord.Y, RouteCoord.X);
                if (TileClass == 0)
                    PositionFound = 1;
                else if (TileClass != 5)
                    Attempts++;
                else if (TryLevelTerrainEdge(RouteCoord.Y, RouteCoord.X, RouteDirection, Actor) != 0)
                    PositionFound = 1;
                else
                    Attempts++;
            } else
                Attempts++;
        } else
            QueueEmpty = 1;
    }
    Result = PositionFound;
    return Result;
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0015207b */
#define CANDIDATE_POINTS ((TPoint *)CandidatePointsPtr - 2)
/* FRAME 14 */
uint8_t NEAR FindActorStartingIsland(uint8_t Actor)
{
    uint8_t Result;
    TPoint Candidate;
    uint16_t Attempts;
    const TRegionState *CandidateRegion;
    uint16_t RegionId;
    Candidate = CANDIDATE_POINTS[Actor];
    Attempts = 0;
    RegionId = GetRegionIdAtCell(Candidate.X, Candidate.Y);
    CandidateRegion = FindRegionById(RegionId);
    for (;;) {
        if (!((RegionId == 0 || CandidateRegion->LandTileCount < 200) && Attempts < 100))
            break;
        Attempts++;
        _AX = Random(4);
        if (_AX == 0)
            Candidate.X = MinInt32(250, LONG_SUM((int32_t)Random(20), (int32_t)Candidate.X));
        else if (_AX == 1)
            Candidate.X = MaxInt32(0, LONG_DIFFERENCE((int32_t)Random(20), (int32_t)Candidate.X));
        else if (_AX == 2)
            Candidate.Y = MinInt32(250, LONG_SUM((int32_t)Random(20), (int32_t)Candidate.Y));
        else if (_AX == 3)
            Candidate.Y = MaxInt32(0, LONG_DIFFERENCE((int32_t)Random(20), (int32_t)Candidate.Y));
        RegionId = GetRegionIdAtCell(Candidate.X, Candidate.Y);
        CandidateRegion = FindRegionById(RegionId);
    }
    if (Attempts >= 100)
        Result = 0;
    else {
        Result = 1;
        CANDIDATE_POINTS[Actor] = Candidate;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001521de */
/* FRAME 14 */
uint8_t NEAR FindDifferentIslandForActor(uint8_t Actor)
{
    uint8_t Result;
    TPoint Candidate;
    uint16_t InitialRegionId, Attempts;
    const TRegionState *InitialRegion;
    Candidate = CANDIDATE_POINTS[Actor];
    InitialRegionId = GetRegionIdAtCell(Candidate.X, Candidate.Y);
    InitialRegion = FindRegionById(InitialRegionId);
    Attempts = 0;
    for (;;) {
        if (!((GetRegionIdAtCell(Candidate.X, Candidate.Y) == 0 ||
               (int32_t)InitialRegionId == (int32_t)(int)GetRegionIdAtCell(Candidate.X, Candidate.Y) ||
               InitialRegion->LandTileCount < 200) &&
              Attempts < 50))
            break;
        Attempts++;
        _AX = Random(4);
        if (_AX == 0)
            Candidate.X = MinInt32(250, LONG_SUM((int32_t)Random(15), (int32_t)Candidate.X));
        else if (_AX == 1)
            Candidate.X = MaxInt32(0, LONG_DIFFERENCE((int32_t)Random(15), (int32_t)Candidate.X));
        else if (_AX == 2)
            Candidate.Y = MinInt32(250, LONG_SUM((int32_t)Random(15), (int32_t)Candidate.Y));
        else if (_AX == 3)
            Candidate.Y = MaxInt32(0, LONG_DIFFERENCE((int32_t)Random(15), (int32_t)Candidate.Y));
    }
    if (Attempts >= 50)
        Result = 0;
    else {
        Result = 1;
        CANDIDATE_POINTS[Actor] = Candidate;
    }
    return Result;
}
#undef CANDIDATE_POINTS
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152a60 */
void NEAR BalanceActorLoans(uint8_t ActorIndex)
{
    for (;;) {
        if (GetActorBalance(ActorIndex) >= 0 || (ActorLoanRequestFlags - 1)[ActorIndex] != 0)
            break;
        TryTakeActorLoan(AILoanStep, ActorIndex);
    }
    for (;;) {
        if (GetActorBalance(ActorIndex) <= AILoanStep || GetActorLoanBalance(ActorIndex) < AILoanStep)
            break;
        TryRepayActorLoan(AILoanStep, ActorIndex);
    }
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
