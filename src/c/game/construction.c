/* BAUEN.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "game/world_objects.h"
#include "ui/game_over.h"
#include "game/map.h"
#include "game/animation.h"
#include "game/game_data.h"
#include "game/construction.h"

/* AIBuildStateTablePtr */
#define BUILD_CHOOSE_CATEGORY 0
#define BUILD_CHOOSE_BUILDING 1
#define BUILD_FIND_SEED 2
#define BUILD_FIND_SITE 3
#define BUILD_CONSTRUCT 4
#define BUILD_LEVEL_SITE 5
#define BUILD_EQUALIZE_HEIGHT 6
#define BUILD_ROAD 7
#define BUILD_CHANGE_ISLAND 8
#define BUILD_FIND_STARTING_ISLAND 9
#define BUILD_FIND_ROAD_START 10
#define BUILD_IDLE 11
/* TryActorConstruction */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150002 */
/* FRAME 8 */
void InitializeActorBuildSeeds(void)
{
    uint8_t Actor;
    TPoint Tile;
    uint8_t LastActor;
    LastActor = ActorCountBytes[1]; /* [LastConfiguredActorIndex] */
    Actor = 2;
    if (Actor <= LastActor) {
        for (;; Actor++) {
            (AIInitialRouteFlagBytes - 2)[Actor] = 0;
            (AIBuildStateTablePtr - 2)[Actor] = BUILD_CHOOSE_CATEGORY;
            (*(uint8_t *NEAR *)&AIBuildBeforeCoverageFlags - 2)[Actor] = 0;
            for (Tile.X = 1;; Tile.X++) {
                for (Tile.Y = 1;; Tile.Y++) {
                    if (TileOwnerIdMap[Tile.X][Tile.Y] == Actor) {
                        (*(TPoint * NEAR *)&CandidatePointsPtr - 2)[Actor] = Tile;
                        Tile.X = LAST_MAP_TILE; /* leaves both loops */
                        Tile.Y = LAST_MAP_TILE;
                    }
                    if (Tile.Y == LAST_MAP_TILE)
                        break;
                }
                if (Tile.X == LAST_MAP_TILE)
                    break;
            }
            if (Actor == LastActor)
                break;
        }
    }
    for (Tile.X = 1;; Tile.X++) {
        for (Tile.Y = 1;; Tile.Y++) {
            Actor = TileOwnerIdMap[Tile.X][Tile.Y];
            if (Actor >= 2 && Actor <= ActorCountBytes[1] && TerrainBaseKindMap[Tile.X][Tile.Y] >= FIRST_ROAD_TERRAIN &&
                TerrainBaseKindMap[Tile.X][Tile.Y] <= LAST_RIVER_BRIDGE_TERRAIN && Random(3) == 1)
                AppendCoordinateQueueEntry(&(RouteCandidateQueues - 2)[Actor], Tile.Y, Tile.X, Random(4));
            if (Tile.Y == LAST_MAP_TILE)
                break;
        }
        if (Tile.X == LAST_MAP_TILE)
            break;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150167 */
#define BID_ACTOR ENCLOSING_VALUE(uint8_t, Enclosing, 8)
#define BID_AMOUNT ENCLOSING_VALUE(int32_t, Enclosing, 4)
/* FRAME 8 */
int32_t NEAR ComputeRandomizedBidBudget(uint16_t Enclosing)
{
    struct {
        int32_t AvailableFunds, Result;
    } L;
    L.AvailableFunds = LONG_DIFFERENCE(GetActorLoanBalance(BID_ACTOR), GetActorBalance(BID_ACTOR)) + LoanLimit;
    if (BID_AMOUNT > L.AvailableFunds)
        L.Result = 0;
    else
        L.Result = LONG_QUOTIENT(999, LONG_PRODUCT(MinInt32(L.AvailableFunds, BID_AMOUNT * 3) - BID_AMOUNT,
                                                   (int32_t)Random(1000))) +
                   BID_AMOUNT;
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150221 */
#define AUCTION_POINT ((TPoint *)&TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition)
#define OWNS_AUCTIONED_BUILDING(Actor) (MAP_CELL(TileOwnerIdMap, AUCTION_POINT->X, AUCTION_POINT->Y) == (Actor))
/* FRAME 8 */
/* TYPECASTS */
int32_t NEAR ComputeActorAuctionBidLimit(uint8_t ActorIndex, int32_t Amount)
{
    struct {
        int32_t BidLimit, Result;
    } L;
    if (ActorIndex >= 2 && ActorIndex <= ActorCountBytes[1]) {
        if (ActorStatusPtr->BankruptcyEventIssued[ActorIndex - 1] != 0)
            L.BidLimit = 0;
        else if (AuctionSelector == AUCTION_BUILDING) {
            if (IsValidPackedMapPoint(TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition)) {
                if (OWNS_AUCTIONED_BUILDING(ActorIndex))
                    L.BidLimit = 0;
                else
                    L.BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
                ARM_ENDS();
            } else
                L.BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
            ARM_ENDS();
        } else if (AuctionSelector != AUCTION_LIQUIDATION) {
            if ((AIInitialRouteFlagBytes - 2)[ActorIndex] != 0)
                L.BidLimit = 0;
            else
                L.BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
            ARM_ENDS();
        } else
            L.BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
        ARM_ENDS();
    } else if (ActorIndex == 1) {
        L.BidLimit = GetActorBalance(1);
        if (AuctionSelector == AUCTION_BUILDING &&
            IsValidPackedMapPoint(TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition) &&
            OWNS_AUCTIONED_BUILDING(ActorIndex))
            L.BidLimit = 0;
        ARM_ENDS();
    } else
        L.BidLimit = 0;
    L.Result = L.BidLimit;
    return L.Result;
}
#endif
#pragma option -O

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
/* ADDRESS: MAIN 0x001503a6 */
/* one allowed class or building, or any */
#define ALLOWS(Allowed, Value) (AIBuildingRules[RuleIndex].Allowed == ANY_BUILDING || Value)
#define ALLOWS_CLASS(Class)                                                                                            \
    ALLOWS(Class, WORD_RIGHT_FIRST(_DX, AIBuildingRules[RuleIndex].Class, ==, PlacementRules[BuildingKind].ClassID))
#define ALLOWS_BUILDING(I) ALLOWS(AllowedBuildings[I], AIBuildingRules[RuleIndex].AllowedBuildings[I] == BuildingKind)
/* FRAME 2 */
uint8_t NEAR MatchesBuildingChoiceRule(uint8_t BuildingKind, int8_t RuleIndex)
{
    uint8_t Result;
    Result = ALLOWS(RequiredBaseScore, WORD_RIGHT_FIRST(_DX, AIBuildingRules[RuleIndex].RequiredBaseScore, ==,
                                                        PlacementRules[BuildingKind].BaseScore)) &&
             (ALLOWS_CLASS(AllowedClass1) || ALLOWS_CLASS(AllowedClass2)) &&
             (ALLOWS_BUILDING(0) || ALLOWS_BUILDING(1) || ALLOWS_BUILDING(2) || ALLOWS_BUILDING(3));
    return Result;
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0015078a */
#define CHOICE_BUCKETS (*(uint8_t (*NEAR *)[41]) & BuildingChoiceBuckets)
#define TAKE_RANDOM_CHOICE                                                                                             \
    _DL = MAP_CELL(CHOICE_BUCKETS, CategoryIndex, Random(CHOICE_BUCKETS[CategoryIndex][0]) + 1);                       \
    (AIChosenBuildingTablePtr - 2)[Actor] = _DL
/* the loop runs once: its body sets CandidateFound */
#define SEARCH_CHOICE                                                                                                  \
    CandidateFound = 0;                                                                                                \
    Attempts = 1;                                                                                                      \
    for (;;) {                                                                                                         \
        if (!(CandidateFound == 0 && Attempts <= 100))                                                                 \
            break;                                                                                                     \
        TAKE_RANDOM_CHOICE;                                                                                            \
        CandidateFound = 1;                                                                                            \
        ChoiceSelected = 1;                                                                                            \
        Attempts++;                                                                                                    \
    }
/* FRAME 6 */
uint8_t NEAR SelectActorBuildingChoice(uint8_t Actor)
{
    uint8_t Result;
    int8_t CategoryIndex;
    uint8_t ChoiceSelected, CandidateFound;
    int Attempts;
    CategoryIndex = (*(uint8_t *NEAR *)&AIChosenCategoryTablePtr - 2)[Actor];
    ChoiceSelected = 0;
    switch (CategoryIndex) {
        case 0:
            SEARCH_CHOICE;
            break;
        case 10:
            SEARCH_CHOICE;
            break;
        case 4:
        case 5:
        case 6:
        case 7:
        case 8:
        case 9:
            SEARCH_CHOICE;
            break;
        case 1:
        case 2:
        case 3:
            TAKE_RANDOM_CHOICE;
            ChoiceSelected = 1;
            break;
    }
    Result = ChoiceSelected;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150927 */
#define CHOOSING_ACTOR ENCLOSING_VALUE(uint8_t, Enclosing, 4)
/* FRAME 2 */
uint8_t NEAR TrySelectActorBuildCategory(int32_t RegionValue, int32_t Threshold, int8_t CategoryIndex,
                                         uint16_t Enclosing)
{
    uint8_t Result;
    Result = 0;
    if (LONG_AT_MOST(Threshold, LONG_SUM(RegionValue, FAR_CELL(int32_t, ActorCategoryCapacities - 2, CHOOSING_ACTOR,
                                                               CategoryIndex, _DX)))) {
        _DL = CategoryIndex;
        (AIChosenCategories - 2)[CHOOSING_ACTOR] = _DL;
        Result = 1;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150987 */
#define TRY_CATEGORY(Value, Threshold, Category)                                                                       \
    TrySelectActorBuildCategory(Value, Threshold, Category, ENCLOSING_FRAME)
/* three fifths of the region's capacity, blurred by up to Spread */
#define TRY_SHARE(Value, Spread, Category)                                                                             \
    TRY_CATEGORY(LONG_SUM((uint32_t)Random(Spread), Value),                                                            \
                 LONG_QUOTIENT(5, LONG_PRODUCT(3, L.With->Boards[0].Total)), Category)
#define CATEGORY_VALUE(Category) L.With->Boards[0].CategoryValues[(Category) - 3]
/* FRAME 16 */
uint8_t NEAR ChooseActorBuildCategory(uint8_t Actor)
{
    struct {
        TRegionState *With, *Region;
        uint16_t RegionId;
        TPoint CandidateCoord;
        uint8_t Unused, Result;
    } L;
    L.CandidateCoord = (*(TPoint * NEAR *)&CandidatePointsPtr - 2)[Actor];
    L.RegionId = GetRegionIdAtCell(L.CandidateCoord.X, L.CandidateCoord.Y);
    if (L.RegionId == 0)
        L.Result = 0;
    else if ((AIBuildBeforeCoverageFlagBytes - 2)[Actor] != 0) {
        (AIChosenCategories - 2)[Actor] = 0;
        L.Result = 1;
    } else {
        L.Result = 1;
        L.Region = FindRegionById(L.RegionId);
        L.With = L.Region;
        if (TRY_CATEGORY(CATEGORY_VALUE(6), L.With->Boards[0].Total, 0) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(7), 50, 1) == 0 && TRY_SHARE(CATEGORY_VALUE(8), 50, 2) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(9), 50, 3) == 0 &&
            TRY_CATEGORY((uint16_t)WORD_RIGHT_FIRST(_DX, L.With->TileCountBalancePercent, +, Random(20)), 51, 4) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(5), 40, 4) == 0 && TRY_SHARE(CATEGORY_VALUE(4), 40, 5) == 0 &&
            TRY_SHARE(L.With->Boards[0].CategoryRows[1].Total, 40, 6) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(3), 40, 7) == 0 &&
            TRY_SHARE(L.With->Boards[0].CategoryRows[2].Total, 40, 9) == 0 &&
            TRY_SHARE(L.With->Boards[0].CategoryRows[0].Total, 40, 8) == 0)
            (AIChosenCategories - 2)[Actor] = 10;
    }
    return L.Result;
}
#undef TRY_CATEGORY
#undef TRY_SHARE
#undef CATEGORY_VALUE
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150e30 */
/* a step of up to two tiles either way, kept on the map */
#define NEARBY_COORDINATE(Coordinate)                                                                                  \
    MinInt32(LAST_MAP_TILE,                                                                                            \
             MaxInt32(0, LONG_SUM((int32_t)(uint16_t)Random(5), (int32_t)(int)(_AX = (Coordinate) - 1, _AX - 1))))
/* FRAME 10 */
uint8_t NEAR FindActorBuildSeedInRegion(uint8_t Actor, int32_t *Seed)
{
    uint8_t Result, SeedFound;
    uint16_t Attempts, SeedRegionId;
    int CandidateX, CandidateY;
    SeedFound = 0;
    Attempts = 0;
    CandidateX = ((TPoint *)Seed)->X;
    CandidateY = ((TPoint *)Seed)->Y;
    SeedRegionId = GetRegionIdAtCell(CandidateX, CandidateY);
    for (;;) {
        if (!(SeedFound == 0 && Attempts < 100))
            break;
        CandidateX = NEARBY_COORDINATE(CandidateX);
        CandidateY = NEARBY_COORDINATE(CandidateY);
        if (LONG_EQUAL((int32_t)(int)GetRegionIdAtCell(CandidateX, CandidateY), (int32_t)SeedRegionId)) {
            if ((*(uint8_t *NEAR *)&AIBuildBeforeCoverageFlags - 2)[Actor] != 0) {
                SeedFound = 1;
                ((TPoint *)Seed)->X = CandidateX;
                ((TPoint *)Seed)->Y = CandidateY;
            } else if (MAP_CELL(TerrainBaseKindMap, CandidateX, CandidateY) >= FIRST_ROAD_TERRAIN &&
                       MAP_CELL(TerrainBaseKindMap, CandidateX, CandidateY) <= LAST_RIVER_BRIDGE_TERRAIN) {
                SeedFound = 1;
                ((TPoint *)Seed)->X = CandidateX;
                ((TPoint *)Seed)->Y = CandidateY;
            }
        }
        Attempts++;
    }
    Result = SeedFound;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00150f67 */
/* what the nested routines of FindActorBuildSiteNearSeed read of it, by its frame, and of IsValidActorBuildSite */
#define SEARCHING_ACTOR(Search) ENCLOSING_VALUE(uint8_t, Search, 8)
#define SEED_REGION(Search) ENCLOSING_VALUE(uint16_t, Search, -4)
#define SEARCH_KIND(Search) ENCLOSING_VALUE(uint8_t, Search, -5)
#define SITE_X(Site) ENCLOSING_VALUE(int, Site, 8)
#define SITE_Y(Site) ENCLOSING_VALUE(int, Site, 6)
#define KIND SEARCH_KIND(OUTER_FRAME(Enclosing))
/* FRAME 10 */
uint8_t NEAR IsBuildFootprintTerrainClear(uint16_t Enclosing)
{
    struct {
        int LastY, LastX, ScanY, ScanX;
        uint8_t Unused, Result;
    } L;
    L.Result = 1;
    L.LastX = Footprints[KIND].Width + SITE_X(Enclosing) - 1;
    L.ScanX = SITE_X(Enclosing);
    if (L.ScanX <= L.LastX) {
        for (;; L.ScanX++) {
            L.LastY = Footprints[KIND].Height + SITE_Y(Enclosing) - 1;
            L.ScanY = SITE_Y(Enclosing);
            if (L.ScanY <= L.LastY) {
                for (;; L.ScanY++) {
                    if (IsValidMapPoint(L.ScanX, L.ScanY) == 0)
                        L.Result = 0;
                    else if (!IN_SET(TerrainLikeStructureKinds, MAP_CELL(StructureTileKindMap, L.ScanX, L.ScanY)))
                        L.Result = 0;
                    else if (MAP_CELL(TerrainBaseKindMap, L.ScanX, L.ScanY) >= 10)
                        L.Result = 0;
                    else if (KIND >= 88 && KIND <= 107) { /* harbors */
                        if (GetMaxCellHeight(L.ScanX, L.ScanY) != 1)
                            L.Result = 0;
                        else if (GetMaxCellHeight(L.ScanX, L.ScanY) < 1) /* never, as in the original */
                            L.Result = 0;
                    }
                    if (L.ScanY == L.LastY)
                        break;
                }
            }
            if (L.ScanX == L.LastX)
                break;
        }
    }
    return L.Result;
}
#undef KIND
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00151098 */
#define SITE OUTER_FRAME(Enclosing)
#define SEARCH OUTER_FRAME(SITE)
#define SCANNED_CLASS PlacementRules[MAP_CELL(StructureTileKindMap, L.ScanX, L.ScanY)].ClassID
/* within two tiles of the footprint */
/* FRAME 8 */
uint8_t NEAR HasNearbyOwnedClass01Tile(uint16_t Enclosing)
{
    struct {
        uint8_t Unused, MatchingTileFound;
        int ScanY, ScanX;
        uint8_t UnusedToo, Result;
    } L;
    L.Result = 0;
    L.MatchingTileFound = 0;
    L.ScanX = UNFOLDED(SITE_X(SITE) - 1) - 1;
    for (;;) {
        if (!(UNFOLDED(Footprints[SEARCH_KIND(SEARCH)].Width + SITE_X(SITE) - 1) + 2 >= L.ScanX &&
              L.MatchingTileFound == 0))
            break;
        L.ScanY = UNFOLDED(SITE_Y(SITE) - 1) - 1;
        for (;;) {
            if (!(UNFOLDED(Footprints[SEARCH_KIND(SEARCH)].Height + SITE_Y(SITE) - 1) + 2 >= L.ScanY &&
                  L.MatchingTileFound == 0))
                break;
            if (IsValidMapPoint(L.ScanX, L.ScanY) != 0 &&
                !IN_SET(TerrainLikeStructureKinds, MAP_CELL(StructureTileKindMap, L.ScanX, L.ScanY))) {
                _AL = MAP_CELL(TileOwnerIdMap, L.ScanX, L.ScanY);
                if (_AL == SEARCHING_ACTOR(SEARCH) && (SCANNED_CLASS == 0 || SCANNED_CLASS == 1)) {
                    L.Result = 1;
                    L.MatchingTileFound = 1;
                }
            }
            L.ScanY++;
        }
        L.ScanX++;
    }
    return L.Result;
}
#undef SITE
#undef SEARCH
#undef SCANNED_CLASS
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001511f7 */
#define SEARCH OUTER_FRAME(Enclosing)
/* FRAME 2 */
uint8_t NEAR MeetsActorBuildSiteRules(uint16_t Enclosing)
{
    uint8_t Result;
    Result = 1;
    _AL = (AIChosenCategories - 2)[SEARCHING_ACTOR(SEARCH)];
    if (_AL == 10) {
        if (GetCoarseMapValue(SITE_X(Enclosing), SITE_Y(Enclosing)) < 180)
            Result = 0;
    }
    _AX = PlacementRules[SEARCH_KIND(SEARCH)].ClassID;
    if (_AX == 11 || _AX == 9) {
        if (HasNearbyOwnedClass01Tile(ENCLOSING_FRAME) != 0)
            Result = 0;
    }
    return Result;
}
#undef SEARCH
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00151269 */
/* FRAME 2 */
uint8_t NEAR IsValidActorBuildSite(int SiteX, int SiteY, uint16_t Enclosing)
{
    uint8_t Result;
    Result = 0;
    if (LONG_EQUAL((int32_t)(int)GetRegionIdAtCell(SiteX, SiteY), (uint32_t)SEED_REGION(Enclosing))) {
        if (IsBuildFootprintTerrainClear(ENCLOSING_FRAME) != 0) {
            if ((AIBuildBeforeCoverageFlagBytes - 2)[SEARCHING_ACTOR(Enclosing)] != 0)
                Result = 1;
            else if (HasActorRoadCoverage(SEARCHING_ACTOR(Enclosing), SiteX, SiteY,
                                          (uint8_t)Footprints[SEARCH_KIND(Enclosing)].Width,
                                          (uint8_t)Footprints[SEARCH_KIND(Enclosing)].Height) != 0) {
                if (MeetsActorBuildSiteRules(ENCLOSING_FRAME) != 0)
                    Result = 1;
            }
        }
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00151309 */
#define SEARCH_SPAN 17
#define SEARCH_RADIUS 8
/* tries up to 51 random sites around the seed */
/* FRAME 18 */
uint8_t NEAR FindActorBuildSiteNearSeed(uint8_t Actor, int32_t *Site)
{
    struct {
        int CandidateY, CandidateX, SeedY, SeedX;
        uint8_t Unused, SiteFound;
        uint16_t Attempts;
        uint8_t UnusedToo, BuildingKind;
        uint16_t SeedRegionId;
        uint8_t UnusedThree, Result;
    } L;
    L.BuildingKind = (AIChosenBuildingTablePtr - 2)[Actor];
    L.Attempts = 0;
    L.SiteFound = 0;
    L.SeedX = ((TPoint *)Site)->X;
    L.SeedY = ((TPoint *)Site)->Y;
    L.SeedRegionId = GetRegionIdAtCell(L.SeedX, L.SeedY);
    if (L.SeedRegionId != 0) {
        for (;;) {
            if (!(L.SiteFound == 0 && L.Attempts <= 50))
                break;
            L.CandidateX = LONG_SUM((uint32_t)Random(SEARCH_SPAN),
                                    RIGHT_FIRST(_DX, L.SeedX - SEARCH_RADIUS, -, Footprints[L.BuildingKind].Width) + 1);
            L.CandidateY =
                LONG_SUM((uint32_t)Random(SEARCH_SPAN),
                         RIGHT_FIRST(_DX, L.SeedY - SEARCH_RADIUS, -, Footprints[L.BuildingKind].Height) + 1);
            if (IsValidActorBuildSite(L.CandidateX, L.CandidateY, ENCLOSING_FRAME) != 0) {
                L.SiteFound = 1;
                ((TPoint *)Site)->X = L.CandidateX;
                ((TPoint *)Site)->Y = L.CandidateY;
            }
            L.Attempts++;
        }
    }
    L.Result = L.SiteFound;
    return L.Result;
}
#undef SEARCH_SPAN
#undef SEARCH_RADIUS
#endif
#pragma option -O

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x001514b2 */
#define FOOTPRINT_ORIGIN (*(TPoint *)&Origin)
#define QUEUE_ROUTE_START(Direction)                                                                                   \
    AppendCoordinateQueueEntry(&(FootprintRouteQueues - 2)[Actor], TileY, TileX, Direction)
/* FRAME 12 */
void NEAR QueueBuildRouteStartsAroundFootprint(uint8_t Kind, int32_t Origin, uint8_t Actor)
{
    int FootprintLastY, FootprintLastX, TileY, TileX, LastX, LastY;
    ClearCoordinateQueue(&(FootprintRouteQueues - 2)[Actor]);
    FootprintLastX = Footprints[Kind].Width + FOOTPRINT_ORIGIN.X - 1;
    FootprintLastY = Footprints[Kind].Height + FOOTPRINT_ORIGIN.Y - 1;
    LastX = FootprintLastX + 2;
    TileX = FOOTPRINT_ORIGIN.X - 2;
    if (TileX <= LastX) {
        for (;; TileX++) {
            LastY = FootprintLastY + 2;
            TileY = FOOTPRINT_ORIGIN.Y - 2;
            if (TileY <= LastY) {
                for (;; TileY++) {
                    if (IN_SET(TerrainLikeStructureKinds, MAP_CELL(StructureTileKindMap, TileX, TileY)) &&
                        IN_SET(BuildRouteSlopeKinds, MAP_CELL(TerrainSlopeKindMap, TileX, TileY)) &&
                        GetMinCellHeight(TileX, TileY) > 0) {
                        QUEUE_ROUTE_START(0);
                        QUEUE_ROUTE_START(1);
                        QUEUE_ROUTE_START(2);
                        QUEUE_ROUTE_START(3);
                    }
                    if (TileY == LastY)
                        break;
                }
            }
            if (TileX == LastX)
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015163b */
#define CANDIDATE ((TPoint *)CandidatePointsPtr - 2)[Actor]
/* FRAME 8 */
uint16_t NEAR TryActorConstruction(uint8_t Actor)
{
    struct {
        uint16_t PlacementResult;
        int32_t ConstructionCost;
        uint16_t Result;
    } L;
    L.PlacementResult = ValidateTilePlacement(CANDIDATE.X, CANDIDATE.Y, (AIChosenBuildingTablePtr - 2)[Actor], Actor,
                                              &L.ConstructionCost);
    if (L.PlacementResult == 14) /* StatusPlayerCannotAfford */
        L.PlacementResult = 0;
    if (L.PlacementResult == 0) {
        PlaceConstruction((CandidatePointsPtr - 2)[Actor], (AIChosenBuildingTablePtr - 2)[Actor], Actor,
                          (AIChosenCategories - 2)[Actor], L.ConstructionCost);
        if ((AIInitialRouteFlagBytes - 2)[Actor] != 0 && (AIChosenCategories - 2)[Actor] == 0)
            QueueBuildRouteStartsAroundFootprint((AIChosenBuildingTablePtr - 2)[Actor], (CandidatePointsPtr - 2)[Actor],
                                                 Actor);
    }
    L.Result = L.PlacementResult;
    return L.Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0015173b */
#define SELECT_LEVEL_HEIGHT 0
#define LEVEL_FOOTPRINT 1
/* FRAME 34 */
uint8_t NEAR StepActorFootprintLeveling(uint8_t Actor)
{
    uint8_t Result;
    int32_t Cost;
    TPoint Origin;
    uint8_t BuildingKind, LowestHeight, HighestHeight, TargetHeight;
    int TileX, TileY;
    uint8_t TileHandled, UnusedFrameByte;
    uint16_t LevelingResult;
    int RowAttempt, ColumnAttempt, ColumnCount, RowCount;
    (void)UnusedFrameByte;
    if ((AILevelingPhases - 1)[Actor] == SELECT_LEVEL_HEIGHT) {
        int LastX;
        Origin = (*(TPoint * NEAR *)&CandidatePointsPtr - 2)[Actor];
        BuildingKind = (AIChosenBuildingTablePtr - 2)[Actor];
        LowestHeight = LevelingMinHeightSeedBytes[0];
        HighestHeight = 0;
        LastX = Footprints[BuildingKind].Width + Origin.X - 1;
        TileX = Origin.X - 1;
        if (TileX <= LastX) {
            for (;; TileX++) {
                int LastY;
                LastY = Footprints[BuildingKind].Height + Origin.Y - 1;
                TileY = Origin.Y - 1;
                if (TileY <= LastY) {
                    for (;; TileY++) {
                        LowestHeight =
                            MinInt32((uint16_t)LowestHeight, (uint16_t)MAP_CELL(TerrainHeightMap, TileX, TileY));
                        HighestHeight =
                            MaxInt32((uint16_t)HighestHeight, (uint16_t)MAP_CELL(TerrainHeightMap, TileX, TileY));
                        if (TileY == LastY)
                            break;
                    }
                }
                if (TileX == LastX)
                    break;
            }
        }
        TargetHeight = (uint16_t)WORD_RIGHT_FIRST(_DX, HighestHeight, +, LowestHeight) / 2;
        if (TargetHeight > 0 && TargetHeight < 10 &&
            ((PlacementRules[BuildingKind].TerrainPlacementRule == 0 && TargetHeight <= 2) ||
             (PlacementRules[BuildingKind].TerrainPlacementRule == 1 && TargetHeight >= 3) ||
             PlacementRules[BuildingKind].TerrainPlacementRule == 2)) {
            _DL = TargetHeight;
            (AITargetHeights - 1)[Actor] = _DL;
            (AILevelingPhases - 1)[Actor] = LEVEL_FOOTPRINT;
            Result = 0;
        } else {
            (AILevelingPhases - 1)[Actor] = SELECT_LEVEL_HEIGHT;
            Result = 1;
        }
    } else if ((AILevelingPhases - 1)[Actor] == LEVEL_FOOTPRINT) {
        Cost = 0;
        Origin = (*(TPoint * NEAR *)&CandidatePointsPtr - 2)[Actor];
        BuildingKind = (AIChosenBuildingTablePtr - 2)[Actor];
        TileHandled = 0;
        LevelingResult = 0;
        ColumnAttempt = 1;
        ColumnCount = Footprints[BuildingKind].Width + 1;
        TileX = Random(ColumnCount);
        for (;;) {
            if (!(ColumnAttempt <= ColumnCount && TileHandled == 0))
                break;
            RowAttempt = 1;
            RowCount = Footprints[BuildingKind].Height + 1;
            TileY = Random(RowCount);
            for (;;) {
                if (!(RowAttempt <= RowCount && TileHandled == 0))
                    break;
                if (MAP_CELL(TileOwnerIdMap, TileX + Origin.X - 1, TileY + Origin.Y - 1) != 0 &&
                    MAP_CELL(TileOwnerIdMap, TileX + Origin.X - 1, TileY + Origin.Y - 1) != Actor) {
                    _DL = MAP_CELL(TileOwnerIdMap, TileX + Origin.X - 1, TileY + Origin.Y - 1);
                    (AISampledTileOwners - 1)[Actor] = _DL;
                    TileHandled = 1;
                    LevelingResult = 1;
                } else if (LONG_EQUAL(
                               MinInt32(10, (uint16_t)(AITargetHeights - 1)[Actor]),
                               (uint16_t)MAP_CELL(TerrainHeightMap, TileX + Origin.X - 1, TileY + Origin.Y - 1)) == 0) {
                    LevelingResult = StepVertexTowardHeightWithCost(
                        TileX + Origin.X - 1, TileY + Origin.Y - 1,
                        MinInt32(10, (uint16_t)(AITargetHeights - 1)[Actor]), Actor, &Cost);
                    TileHandled = 1;
                }
                RowAttempt++;
                TileY = (TileY + 17) % RowCount;
            }
            ColumnAttempt++;
            TileX = (TileX + 17) % ColumnCount;
        }
        if (TileHandled == 0 || LevelingResult != 0) {
            Result = 1;
            (AILevelingPhases - 1)[Actor] = SELECT_LEVEL_HEIGHT;
        } else
            Result = 0;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00151b0a */
#define ROUTE_POINTS(Points) (*(TPoint * NEAR *)&(Points) - 2)
#define QUEUE_ROUTE(Point, Direction)                                                                                  \
    AppendCoordinateQueueEntry(&(RouteCandidateQueues - 2)[Actor], (Point).Y, (Point).X, Direction)
#define TURNED(Direction, Turns) ((uint8_t)((Direction + (Turns)) % 4)) /* quarter turns */
#define IS_LEVEL(Point) (GetMinCellHeight((Point).X, (Point).Y) == GetMaxCellHeight((Point).X, (Point).Y))
/* builds a road from the actor's route start and queues the directions to go on from */
/* FRAME 16 */
uint8_t NEAR ExtendActorBuildRoute(uint8_t Actor)
{
    uint8_t Result, RouteExtended;
    TPoint StartCoord, EndCoord, PlacedEndCoord;
    uint8_t RouteDirection;
    StartCoord = (RouteStartCoordinates - 2)[Actor];
    RouteDirection = (RouteStartDirectionBytes - 2)[Actor];
    EndCoord = StartCoord;
    if (TryOffsetBuildCoordinate(&EndCoord, 5, RouteDirection) == 0)
        RouteExtended = 0;
    else {
        RouteExtended =
            TryPlaceConstructionLine(StartCoord.Y, StartCoord.X, EndCoord.Y, EndCoord.X, &PlacedEndCoord, Actor);
        if (RouteExtended != 0) {
            EndCoord.X = PlacedEndCoord.X;
            EndCoord.Y = PlacedEndCoord.Y;
            ROUTE_POINTS(CandidatePointsPtr)[Actor] = EndCoord;
            if ((AIInitialRouteFlagBytes - 2)[Actor] != 0) {
                QUEUE_ROUTE(StartCoord, TURNED(RouteDirection, 2));
                QUEUE_ROUTE(EndCoord, RouteDirection);
                if (IS_LEVEL(EndCoord)) {
                    QUEUE_ROUTE(EndCoord, TURNED(RouteDirection, 1));
                    QUEUE_ROUTE(EndCoord, TURNED(RouteDirection, 3));
                }
                if (IS_LEVEL(StartCoord)) {
                    QUEUE_ROUTE(StartCoord, TURNED(RouteDirection, 1));
                    QUEUE_ROUTE(StartCoord, TURNED(RouteDirection, 3));
                }
            } else {
                QUEUE_ROUTE(EndCoord, RouteDirection);
                if ((LONG_AT_LEAST(2, AbsDifference32(EndCoord.X, StartCoord.X)) ||
                     AbsDifference32(EndCoord.Y, StartCoord.Y) >= 2) &&
                    IS_LEVEL(EndCoord)) {
                    QUEUE_ROUTE(EndCoord, TURNED(RouteDirection, 1));
                    QUEUE_ROUTE(EndCoord, TURNED(RouteDirection, 3));
                }
            }
        }
    }
    Result = RouteExtended;
    return Result;
}
#undef ROUTE_POINTS
#undef QUEUE_ROUTE
#undef TURNED
#undef IS_LEVEL
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00151ded */
/* moves a random entry of Queues[Actor] to the actor's route start; Result says whether there was one */
#define TAKE_ROUTE_START(Queues)                                                                                       \
    QueueCount = GetCoordinateQueueCount(&(Queues - 2)[Actor]);                                                        \
    if (QueueCount > 0) {                                                                                              \
        _AX = Random(QueueCount) + 1;                                                                                  \
        QueueIndex = _AL;                                                                                              \
        _DL = GetCoordinateQueueEntry(&(Queues - 2)[Actor], QueueIndex,                                                \
                                      &(*(TMapPoint * NEAR *)&RouteStartCoordinates - 2)[Actor]);                      \
        (RouteStartDirectionBytes - 2)[Actor] = _DL;                                                                   \
        RemoveCoordinateQueueEntry(&(Queues - 2)[Actor], QueueIndex);                                                  \
        Result = 1;                                                                                                    \
    } else                                                                                                             \
        Result = 0
/* FRAME 4 */
uint8_t NEAR SelectQueuedRouteStart(uint8_t Actor)
{
    uint8_t Result, QueueCount, QueueIndex;
    if ((AIInitialRouteFlagBytes - 2)[Actor] != 0) {
        TAKE_ROUTE_START(FootprintRouteQueues);
    } else {
        TAKE_ROUTE_START(RouteCandidateQueues);
    }
    return Result;
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00152463 */
#define BUILD_STATE(Actor) (AIBuildStateTablePtr - 2)[Actor]
#define TASK_STATE(Actor) (AITaskStateTablePtr - 2)[Actor]
#define STEP_COUNTERS(Actor) (AIBuildStepCounters - 2)[Actor]
#define SHOW_BUILD_STATE(Text) PStrStore(CODE_LITERAL(Text), AIBuildStateText, 255)
/* a new island: choose again, build before coverage, start with a route */
#define START_ON_ISLAND(Actor)                                                                                         \
    BUILD_STATE(Actor) = BUILD_CHOOSE_BUILDING;                                                                        \
    (AIChosenCategories - 2)[Actor] = 0;                                                                               \
    (AIBuildBeforeCoverageFlagBytes - 2)[Actor] = 1;                                                                   \
    (AIInitialRouteFlagBytes - 2)[Actor] = 1
/* one step of an actor's construction */
/* FRAME 2 */
/* IF CHAIN */
void NEAR AdvanceActorBuildingState(uint8_t Actor)
{
    int ConstructionResult;
    if ((ActorStatusPtr->BankruptcyEventIssued - 1)[Actor] != 0)
        return;
    switch ((int8_t)BUILD_STATE(Actor)) {
        case BUILD_IDLE:
            SHOW_BUILD_STATE(0x234B);
            break;
        case BUILD_FIND_STARTING_ISLAND:
            SHOW_BUILD_STATE(0x2358);
            if (FindActorStartingIsland(Actor)) {
                START_ON_ISLAND(Actor);
            }
            break;
        case BUILD_CHANGE_ISLAND:
            SHOW_BUILD_STATE(0x236C);
            if (FindDifferentIslandForActor(Actor)) {
                STEP_COUNTERS(Actor).IslandSearchFailures = 0;
                START_ON_ISLAND(Actor);
            } else {
                STEP_COUNTERS(Actor).IslandSearchFailures++;
                if (STEP_COUNTERS(Actor).IslandSearchFailures >= 100) {
                    STEP_COUNTERS(Actor).IslandSearchFailures = 0;
                    START_ON_ISLAND(Actor);
                }
            }
            break;
        case BUILD_CHOOSE_CATEGORY:
            SHOW_BUILD_STATE(0x237D);
            ChooseActorBuildCategory(Actor);
            BUILD_STATE(Actor) = BUILD_CHOOSE_BUILDING;
            break;
        case BUILD_CHOOSE_BUILDING:
            SHOW_BUILD_STATE(0x2396);
            if (SelectActorBuildingChoice(Actor)) {
                BUILD_STATE(Actor) = BUILD_FIND_SEED;
                STEP_COUNTERS(Actor).SeedAttempts = 0;
            } else {
                BUILD_STATE(Actor) = BUILD_CHOOSE_CATEGORY;
                TASK_STATE(Actor) = 4;
            }
            break;
        case BUILD_FIND_SEED:
            SHOW_BUILD_STATE(0x23A9);
            STEP_COUNTERS(Actor).SeedAttempts++;
            if (LONG_GREATER(
                    LONG_PRODUCT(
                        4, MinInt32(8, TileRenderDefinitionsPtr[(AIChosenBuildingTablePtr - 2)[Actor]].VariantSpan)),
                    (uint16_t)STEP_COUNTERS(Actor).SeedAttempts)) {
                BUILD_STATE(Actor) = BUILD_FIND_ROAD_START;
                if (TASK_STATE(Actor) != 1)
                    TASK_STATE(Actor) = 2;
            } else if (PrepareActorBuildSearchSeed(Actor))
                BUILD_STATE(Actor) = BUILD_FIND_SITE;
            break;
        case BUILD_FIND_SITE:
            SHOW_BUILD_STATE(0x23C3);
            if (FindActorBuildingPlacement(Actor)) {
                BUILD_STATE(Actor) = BUILD_CONSTRUCT;
                STEP_COUNTERS(Actor).ConstructionAttempts = 0;
            } else
                BUILD_STATE(Actor) = BUILD_FIND_SEED;
            break;
        case BUILD_CONSTRUCT:
            SHOW_BUILD_STATE(0x23DE);
            STEP_COUNTERS(Actor).ConstructionAttempts++;
            ConstructionResult = TryActorConstruction(Actor);
            if (ConstructionResult == 0) {
                if ((AIBuildBeforeCoverageFlagBytes - 2)[Actor] != 0) {
                    TASK_STATE(Actor) = 2;
                    BUILD_STATE(Actor) = BUILD_FIND_ROAD_START;
                    (AIBuildBeforeCoverageFlagBytes - 2)[Actor] = 0;
                } else {
                    BUILD_STATE(Actor) = BUILD_CHOOSE_CATEGORY;
                    TASK_STATE(Actor) = 2;
                }
            } else if (STEP_COUNTERS(Actor).ConstructionAttempts > 1)
                BUILD_STATE(Actor) = BUILD_FIND_SEED;
            else {
                _AX = ConstructionResult;
                if (_AX == STATUS_LEVEL_GROUND_REQUIRED)
                    BUILD_STATE(Actor) = BUILD_LEVEL_SITE;
                else if (_AX == STATUS_TERRAIN_TOO_UNEVEN)
                    BUILD_STATE(Actor) = BUILD_EQUALIZE_HEIGHT;
                else
                    BUILD_STATE(Actor) = BUILD_FIND_SEED;
            }
            break;
        case BUILD_LEVEL_SITE:
            SHOW_BUILD_STATE(0x23EF);
            if (StepActorFootprintLeveling(Actor))
                BUILD_STATE(Actor) = BUILD_CONSTRUCT;
            break;
        case BUILD_EQUALIZE_HEIGHT:
            SHOW_BUILD_STATE(0x2405);
            if (StepActorFootprintLeveling(Actor))
                BUILD_STATE(Actor) = BUILD_CONSTRUCT;
            break;
        case BUILD_ROAD:
            SHOW_BUILD_STATE(0x2421);
            if (DragPreviewActiveFlag == 0) {
                if (ExtendActorBuildRoute(Actor)) {
                    if (TASK_STATE(Actor) != 1) {
                        TASK_STATE(Actor) = 2;
                        BUILD_STATE(Actor) = BUILD_CHOOSE_CATEGORY;
                    } else {
                        BUILD_STATE(Actor) = BUILD_FIND_SEED;
                        STEP_COUNTERS(Actor).SeedAttempts = 0;
                    }
                    STEP_COUNTERS(Actor).RoadPointSearchAttempts = 0;
                    if ((AIInitialRouteFlagBytes - 2)[Actor] != 0)
                        (AIInitialRouteFlagBytes - 2)[Actor] = 0;
                } else
                    BUILD_STATE(Actor) = BUILD_FIND_ROAD_START;
            }
            break;
        case BUILD_FIND_ROAD_START:
            SHOW_BUILD_STATE(0x2431);
            STEP_COUNTERS(Actor).RoadPointSearchAttempts++;
            if (STEP_COUNTERS(Actor).RoadPointSearchAttempts <= 20) {
                if (TryFindActorRoadBuildPoint(Actor))
                    BUILD_STATE(Actor) = BUILD_ROAD;
            } else {
                STEP_COUNTERS(Actor).RoadPointSearchAttempts = 0;
                BUILD_STATE(Actor) = BUILD_CHANGE_ISLAND;
            }
            break;
    }
}
#undef START_ON_ISLAND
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00152ade */
#define CAPACITY_PERCENT(Child)                                                                                        \
    ((_CX = PlacementRules[(Child)->Node.StructureKind].Capacity, (Child)->ClassZeroCount * 100) / (int)_CX)
/* FRAME 16 */
uint8_t NEAR FindLowestEligibleBuildingPercent(TPoint *SelectedCoord, uint8_t Actor)
{
    uint8_t Result;
    int BestPercent;
    TFirstRegionChild *FirstChild;
    TSecondRegionChild *SecondChild;
    BestPercent = 100;
    FirstChild = (TFirstRegionChild *)FirstRegionChildHead;
    for (;;) {
        const TFirstRegionChild *With; /* with FirstChild^ */
        if (FirstChild == 0)
            break;
        With = FirstChild;
        if (MAP_CELL(TileOwnerIdMap, With->Node.X, With->Node.Y) == Actor)
            if (LONG_GREATER(LONG_PRODUCT((int32_t)With->ClassZeroCount, With->Fee),
                             BuildingPrices[With->Node.StructureKind].MaintenanceCost))
                if (CAPACITY_PERCENT(With) < BestPercent) {
                    *SelectedCoord = *(const TPoint *)&With->Node.X;
                    BestPercent = CAPACITY_PERCENT(With);
                }
        FirstChild = (TFirstRegionChild *)FirstChild->Node.Next;
    }
    SecondChild = (TSecondRegionChild *)SecondRegionChildHead;
    for (;;) {
        const TSecondRegionChild *With; /* with SecondChild^ */
        if (SecondChild == 0)
            break;
        With = SecondChild;
        if (MAP_CELL(TileOwnerIdMap, With->Node.X, With->Node.Y) == Actor)
            if (LONG_GREATER(LONG_QUOTIENT(100, LONG_PRODUCT((uint16_t)With->AllocatedPercent, With->Price)),
                             BuildingPrices[With->Node.StructureKind].MaintenanceCost))
                if (With->AllocatedPercent < BestPercent)
                    if (PlacementRules[With->Node.StructureKind].BuildChoiceExclusionCode != 1) {
                        *SelectedCoord = *(const TPoint *)&With->Node.X;
                        BestPercent = With->AllocatedPercent;
                    }
        SecondChild = (TSecondRegionChild *)SecondChild->Node.Next;
    }
    Result = BestPercent < 100;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152cc1 */
void AssignActorBuildingChoice(uint8_t BuildingKind, uint8_t ActorIndex)
{
    (AITaskStateTablePtr + ActorIndex)[-2] = 1;
    _DL = BuildingKind;
    (AIChosenBuildingTablePtr + ActorIndex)[-2] = _DL;
    (AIBuildStateTablePtr + ActorIndex)[-2] = BUILD_FIND_SEED;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00152d5a */
#define TASK_BUILD 0
#define TASK_BUILD_WITH_ROUTE 1
#define TASK_PLAN 2
#define TASK_SELL 3
#define TASK_WAIT 4
#define TASK_DEMOLISH 5
#define BUILDING_AUCTION_EVENT 9
#define AUCTION(Amount)                                                                                                \
    ArmTimedEvent(BUILDING_AUCTION_EVENT, (uint32_t)Actor, 0, Amount, 0, L.BuildingOrigin.Y, L.BuildingOrigin.X)
/* one step of an actor's current task */
/* FRAME 14 */
/* IF CHAIN */
void NEAR AdvanceActorTaskState(uint8_t Actor)
{
    struct {
        uint8_t UnusedByte, BuildingKind;
        TPoint DemolitionTarget;
        int32_t Unused;
        TPoint BuildingOrigin;
    } L;
    if ((ActorStatusPtr->BankruptcyEventIssued - 1)[Actor] != 0)
        return;
    switch ((int8_t)TASK_STATE(Actor)) {
        case TASK_BUILD:
            AdvanceActorBuildingState(Actor);
            break;
        case TASK_BUILD_WITH_ROUTE:
            AdvanceActorBuildingState(Actor);
            break;
        case TASK_PLAN:
            SHOW_BUILD_STATE(0x2CFA);
            BalanceActorLoans(Actor);
            if ((ActorLoanRequestFlags - 1)[Actor] != 0 && GetActorBalance(Actor) < 0) {
                if (Random(100) < 1)
                    TASK_STATE(Actor) = TASK_DEMOLISH;
                else
                    TASK_STATE(Actor) = TASK_WAIT;
            } else if (Random(1000) >= 1)
                TASK_STATE(Actor) = TASK_BUILD;
            else
                TASK_STATE(Actor) = TASK_DEMOLISH;
            break;
        case TASK_DEMOLISH:
            SHOW_BUILD_STATE(0x2D18);
            (AIRedevelopmentTicks - 1)[Actor]++;
            if ((AIRedevelopmentTicks - 1)[Actor] > 1) {
                (AIRedevelopmentTicks - 1)[Actor] = 0;
                if (FindLowestEligibleBuildingPercent(&L.DemolitionTarget, Actor)) {
                    if (Random(100) < 20) {
                        NormalizeMapPoint(*(int32_t *)&L.DemolitionTarget, &L.BuildingOrigin);
                        L.BuildingKind = StructureTileKindMap[L.BuildingOrigin.X][L.BuildingOrigin.Y];
                        if (L.BuildingKind != 255) {
                            if (BuildingPrices[L.BuildingKind].BasePrice <= 10)
                                AUCTION(LONG_PRODUCT(2, BuildingPrices[L.BuildingKind].RevenueRate));
                            else
                                AUCTION(LONG_QUOTIENT(4, BuildingPrices[L.BuildingKind].BasePrice));
                        }
                    } else {
                        ClearTileActorsAndSpawnDemolition(L.DemolitionTarget.Y, L.DemolitionTarget.X);
                        DemolishTileOrBuilding(POINT_BITS(L.DemolitionTarget), Actor);
                        ClearToolPreviewActorSlots(L.DemolitionTarget.Y, L.DemolitionTarget.X);
                    }
                    TASK_STATE(Actor) = TASK_PLAN;
                } else
                    TASK_STATE(Actor) = TASK_WAIT;
            }
            break;
        case TASK_WAIT:
            SHOW_BUILD_STATE(0x2D2D);
            (AIWaitTicks - 1)[Actor]++;
            if ((AIWaitTicks - 1)[Actor] > 10) {
                (AIWaitTicks - 1)[Actor] = 0;
                TASK_STATE(Actor) = TASK_PLAN;
            }
            break;
        case TASK_SELL:
            SHOW_BUILD_STATE(0x2D39);
            break;
    }
}
#undef AUCTION
#undef SHOW_BUILD_STATE
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015302e */
/* FRAME 2 */
void StepNextActorTask(void)
{
    uint16_t UnusedFrameWord;
    PStrStore(CODE_LITERAL(0x3026), AIBuildStateText, 255);
    *(uint8_t NEAR *)&UnusedFrameWord = 0;
    AITaskIteration++;
    if (ActorCountBytes[0] > 0)
        AdvanceActorTaskState((uint8_t)LONG_SUM(2, AITaskIteration % ActorCountBytes[0]));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00153080 */
/* the save file's construction block, by actor: 7 rivals from 2, or 8 actors from 1. Transfer is BlockWrite or
   BlockRead, TransferQueue the same for one queue. */
#define RIVALS 7
#define TRANSFER_BUILD_STATE(Transfer, TransferQueue)                                                                  \
    Transfer(StateFile, AIWaitTicks, sizeof(AIWaitTicks), 0);                                                          \
    Transfer(StateFile, AIRedevelopmentTicks, sizeof(AIRedevelopmentTicks), 0);                                        \
    Transfer(StateFile, AILevelingPhases, sizeof(AILevelingPhases), 0);                                                \
    Transfer(StateFile, AITargetHeights, sizeof(AITargetHeights), 0);                                                  \
    Transfer(StateFile, AISampledTileOwners, sizeof(AISampledTileOwners), 0);                                          \
    Transfer(StateFile, CandidatePointsPtr, RIVALS * sizeof(TPoint), 0);                                               \
    Transfer(StateFile, SearchSeedPointsPtr, RIVALS * sizeof(TPoint), 0);                                              \
    Transfer(StateFile, RouteStartPointsPtr, RIVALS * sizeof(TPoint), 0);                                              \
    Transfer(StateFile, RouteStartDirectionBytes, RIVALS, 0);                                                          \
    Transfer(StateFile, AITaskWords[0], RIVALS * sizeof(uint16_t), 0);                                                 \
    Transfer(StateFile, AITaskWords[1], RIVALS * sizeof(uint16_t), 0);                                                 \
    Transfer(StateFile, AITaskWords[2], RIVALS * sizeof(uint16_t), 0);                                                 \
    Transfer(StateFile, AITaskWords[3], RIVALS * sizeof(uint16_t), 0);                                                 \
    Transfer(StateFile, &AITaskIteration, 4, 0);                                                                       \
    Transfer(StateFile, AIBuildStateTablePtr, RIVALS, 0);                                                              \
    Transfer(StateFile, AITaskStateTablePtr, RIVALS, 0);                                                               \
    Transfer(StateFile, AIChosenCategories, RIVALS, 0);                                                                \
    Transfer(StateFile, AIBuildBeforeCoverageFlagBytes, RIVALS, 0);                                                    \
    Transfer(StateFile, AIInitialRouteFlagBytes, RIVALS, 0);                                                           \
    Transfer(StateFile, AIChosenBuildingTablePtr, RIVALS, 0);                                                          \
    Transfer(StateFile, AIBuildStepStates, RIVALS * 12, 0);                                                            \
    Last = ActorCountBytes[1]; /* LastConfiguredActorIndex */                                                          \
    Actor = 2;                                                                                                         \
    if (Actor <= Last) {                                                                                               \
        for (;; Actor++) {                                                                                             \
            TransferQueue(StateFile, &(FootprintRouteQueues - 2)[Actor]);                                              \
            TransferQueue(StateFile, &(RouteCandidateQueues - 2)[Actor]);                                              \
            if (Actor == Last)                                                                                         \
                break;                                                                                                 \
        }                                                                                                              \
    }                                                                                                                  \
    Transfer(StateFile, *(void *NEAR *)&BuildingChoiceBuckets, 533, 0);                                                \
    Transfer(StateFile, AIBuildingRules, 91, 0);                                                                       \
    Transfer(StateFile, AIBuildStateText, 256, 0)
/* FRAME 2 */
void WriteBuildState(void *StateFile)
{
    uint8_t Actor, Last;
    TRANSFER_BUILD_STATE(BlockWrite, WriteCoordinateQueue);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001532ec */
/* FRAME 2 */
void ReadBuildState(void *StateFile)
{
    uint8_t Actor, Last;
    TRANSFER_BUILD_STATE(BlockRead, ReadCoordinateQueue);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00153558 */
/* FRAME 4 */
void ResetActorBuildStates(void)
{
    uint8_t Actor;
    int8_t Step, CategoryIndex;
    uint8_t LastActor;
    LastActor = ActorCountBytes[1];
    Actor = 2;
    if (Actor <= LastActor) {
        for (;; Actor++) {
            (AIWaitTicks - 1)[Actor] = 0;
            (AIRedevelopmentTicks - 1)[Actor] = 0;
            (AILevelingPhases - 1)[Actor] = 0;
            (AITargetHeights - 1)[Actor] = 0;
            (AISampledTileOwners - 1)[Actor] = 0;
            _DX = Random(200) + 25;
            (*(TPoint * NEAR *)&CandidatePointsPtr - 2)[Actor].X = _DX;
            _DX = Random(200) + 25;
            (*(TPoint * NEAR *)&CandidatePointsPtr - 2)[Actor].Y = _DX;
            (SearchSeedPointsPtr - 2)[Actor] = (CandidatePointsPtr - 2)[Actor];
            _DX = Random(7);
            (AITaskWords[0] - 2)[Actor] = _DX;
            (AITaskWords[1] - 2)[Actor] = 1;
            _DX = Random(2) + 7;
            (AITaskWords[2] - 2)[Actor] = _DX;
            _DX = (AITaskWords[0] - 2)[Actor];
            (AITaskWords[3] - 2)[Actor] = _DX;
            (AIBuildStateTablePtr - 2)[Actor] = BUILD_FIND_STARTING_ISLAND;
            (AITaskStateTablePtr - 2)[Actor] = 2;
            (AIChosenCategories - 2)[Actor] = 0;
            (AIChosenBuildingTablePtr - 2)[Actor] = 255;
            for (CategoryIndex = 0;; CategoryIndex++) {
                FAR_CELL(int32_t, ActorCategoryCapacities - 2, Actor, CategoryIndex, _DX) = 0;
                if (CategoryIndex == 12)
                    break;
            }
            (AIBuildBeforeCoverageFlagBytes - 2)[Actor] = 0;
            (AIInitialRouteFlagBytes - 2)[Actor] = 0;
            ClearCoordinateQueue(&(RouteCandidateQueues - 2)[Actor]);
            ClearCoordinateQueue(&(FootprintRouteQueues - 2)[Actor]);
            (RouteStartPointsPtr - 2)[Actor] = (CandidatePointsPtr - 2)[Actor];
            (RouteStartDirectionBytes - 2)[Actor] = 0;
            for (Step = 4;; Step++) {
                MAP_CELL((AIBuildStepStates - 2), Actor, Step) = 0;
                if (Step == 11)
                    break;
            }
            if (Actor == LastActor)
                break;
        }
    }
    AITaskIteration = 0;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001537da */
/* FRAME 516 */
void NEAR LoadActorBuildingRules(void)
{
    struct {
        uint8_t Path[256];
        int RuleValue;
        TText RulesFile;
        int8_t RuleEntryIndex, CategoryIndex;
    } L;
    AssignText(L.RulesFile,
               (PStrLoad(L.Path, GameDataDirectory), PStrCat(L.Path, CODE_LITERAL(0x37CE)), L.Path)); /* Compbau.dat */
    ResetText(L.RulesFile);
    for (L.CategoryIndex = 0;; L.CategoryIndex++) {
        for (L.RuleEntryIndex = 0;; L.RuleEntryIndex++) {
            L.RuleValue = (int)ReadInteger(L.RulesFile);
            ReadEnd(L.RulesFile);
            if (L.RuleValue < 0) {
                _DX = L.RuleEntryIndex;
                AIBuildingRuleRows[L.CategoryIndex][_DX] = 255;
            } else {
                _CL = (uint8_t)L.RuleValue;
                _DX = L.RuleEntryIndex;
                AIBuildingRuleRows[L.CategoryIndex][_DX] = _CL;
            }
            if (L.RuleEntryIndex == 6)
                break;
        }
        if (L.CategoryIndex == 12)
            break;
    }
    CloseText(L.RulesFile);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015388b */
#define ACTOR_WORDS_BYTES (7 * sizeof(uint16_t)) /* actors 2..8 */
#define ACTOR_POINTS_BYTES (7 * sizeof(int32_t))
#define ACTOR_BYTES 7
#define ACTOR_QUEUES_BYTES (7 * sizeof(TCoordinateQueue))
/* FRAME 4 */
void InitializeBuildState(void)
{
    uint8_t Actor, ChoiceCount, BuildingKind;
    int8_t RuleIndex;
    *(void *NEAR *)&ConstructionActorWordTables[0] = GetMem(ACTOR_WORDS_BYTES);
    *(void *NEAR *)&ConstructionActorWordTables[1] = GetMem(ACTOR_WORDS_BYTES);
    *(void *NEAR *)&ConstructionActorWordTables[2] = GetMem(ACTOR_WORDS_BYTES);
    *(void *NEAR *)&ConstructionActorWordTables[3] = GetMem(ACTOR_WORDS_BYTES);
    *(void *NEAR *)&SearchSeedPointsPtr = GetMem(ACTOR_POINTS_BYTES);
    *(void *NEAR *)&CandidatePointsPtr = GetMem(ACTOR_POINTS_BYTES);
    *(void *NEAR *)&RouteStartPoints = GetMem(ACTOR_POINTS_BYTES);
    *(void *NEAR *)&RouteStartDirections = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&AIBuildStateTablePtr = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&AITaskStateTablePtr = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&AIChosenCategoryTablePtr = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&AIBuildBeforeCoverageFlags = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&AIInitialRouteFlags = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&AIChosenBuildingTablePtr = GetMem(ACTOR_BYTES);
    *(void *NEAR *)&CategoryCapacities = GetMem(7 * 13 * sizeof(int32_t));
    *(void *NEAR *)&AIBuildStepStateTablePtr = GetMem(7 * 12);
    *(void *NEAR *)&FootprintRouteQueues = GetMem(ACTOR_QUEUES_BYTES);
    *(void *NEAR *)&RouteCandidateQueues = GetMem(ACTOR_QUEUES_BYTES);
    *(void *NEAR *)&BuildingChoiceBuckets = GetMem(13 * 41);
    *(void *NEAR *)&AIBuildingRules = GetMem(13 * sizeof(TBuildingChoiceRule));
    for (Actor = 2;; Actor++) {
        InitializeCoordinateQueue(&(RouteCandidateQueues - 2)[Actor]);
        InitializeCoordinateQueue(&(FootprintRouteQueues - 2)[Actor]);
        if (Actor == 8)
            break;
    }
    LoadActorBuildingRules();
    for (RuleIndex = 0;; RuleIndex++) {
        /* a bucket: one rule's matching building kinds behind their count */
        ChoiceCount = 0;
        for (BuildingKind = 0;; BuildingKind++) {
            if (MatchesBuildingChoiceRule(BuildingKind, RuleIndex) &&
                PlacementRules[BuildingKind].BuildChoiceExclusionCode == 0) {
                ChoiceCount++;
                _CL = BuildingKind;
                _DX = ChoiceCount;
                (*(uint8_t (*NEAR *)[41]) & BuildingChoiceBuckets)[RuleIndex][_DX] = _CL;
            }
            if (BuildingKind == 126)
                break;
        }
        _DL = ChoiceCount;
        (*(uint8_t (*NEAR *)[41]) & BuildingChoiceBuckets)[RuleIndex][0] = _DL;
        if (RuleIndex == 10)
            break;
    }
    ResetActorBuildStates();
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
