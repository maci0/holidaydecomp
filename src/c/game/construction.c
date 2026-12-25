/* BAUEN.PAS: C routines. */
#include "render/hd_view.h"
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

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x00160002 */
void SetScenario10BuildingChoiceCount(void)
{
    BuildingChoiceBuckets[10][0] = 7;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150002 */
void InitializeActorBuildSeeds(void)
{
    uint8_t Actor;
    TPoint Tile;
    uint8_t LastActor;
    LastActor = ActorCountBytes[1]; /* [LastConfiguredActorIndex] */
    for (Actor = 2; Actor <= LastActor; Actor++) {
        AIInitialRouteFlagBytes[Actor - 2] = 0;
        AIBuildStateTablePtr[Actor - 2] = BUILD_CHOOSE_CATEGORY;
        (*(uint8_t *NEAR *)&AIBuildBeforeCoverageFlags)[Actor - 2] = 0;
        for (Tile.X = 1; Tile.X <= LAST_MAP_TILE; Tile.X++) {
            for (Tile.Y = 1; Tile.Y <= LAST_MAP_TILE; Tile.Y++) {
                if (TileOwnerIdMap[Tile.X][Tile.Y] == Actor) {
                    (*(TPoint * NEAR *)&CandidatePointsPtr)[Actor - 2] = Tile;
                    Tile.X = LAST_MAP_TILE; /* leaves both loops */
                    Tile.Y = LAST_MAP_TILE;
                }
            }
        }
    }
    for (Tile.X = 1; Tile.X <= LAST_MAP_TILE; Tile.X++) {
        for (Tile.Y = 1; Tile.Y <= LAST_MAP_TILE; Tile.Y++) {
            Actor = TileOwnerIdMap[Tile.X][Tile.Y];
            if (Actor >= 2 && Actor <= ActorCountBytes[1] && TerrainBaseKindMap[Tile.X][Tile.Y] >= FIRST_ROAD_TERRAIN &&
                TerrainBaseKindMap[Tile.X][Tile.Y] <= LAST_RIVER_BRIDGE_TERRAIN && Random(3) == 1)
                AppendCoordinateQueueEntry(&RouteCandidateQueues[Actor - 2], Tile.Y, Tile.X, Random(4));
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150167 */
#define BID_ACTOR ENCLOSING_VALUE(uint8_t, Enclosing, 8)
#define BID_AMOUNT ENCLOSING_VALUE(int32_t, Enclosing, 4)
int32_t NEAR ComputeRandomizedBidBudget(uint16_t Enclosing)
{
    int32_t Result, AvailableFunds;
    AvailableFunds = GetActorBalance(BID_ACTOR) - GetActorLoanBalance(BID_ACTOR) + LoanLimit;
    if (BID_AMOUNT > AvailableFunds)
        Result = 0;
    else
        Result = Random(1000) * (MinInt32(AvailableFunds, BID_AMOUNT * 3) - BID_AMOUNT) / 999 + BID_AMOUNT;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150221 */
#define AUCTION_POINT ((TPoint *)&TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition)
#define OWNS_AUCTIONED_BUILDING(Actor) (TileOwnerIdMap[AUCTION_POINT->X][AUCTION_POINT->Y] == (Actor))
/* TYPECASTS */
int32_t NEAR ComputeActorAuctionBidLimit(uint8_t ActorIndex, int32_t Amount)
{
    int32_t Result, BidLimit;
    if (ActorIndex >= 2 && ActorIndex <= ActorCountBytes[1]) {
        if (ActorStatusPtr->BankruptcyEventIssued[ActorIndex - 1] != 0)
            BidLimit = 0;
        else if (AuctionSelector == AUCTION_BUILDING) {
            if (IsValidPackedMapPoint(TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition)) {
                if (OWNS_AUCTIONED_BUILDING(ActorIndex))
                    BidLimit = 0;
                else
                    BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
            } else
                BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
        } else if (AuctionSelector != AUCTION_LIQUIDATION) {
            if (AIInitialRouteFlagBytes[ActorIndex - 2] != 0)
                BidLimit = 0;
            else
                BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
        } else
            BidLimit = ComputeRandomizedBidBudget(ENCLOSING_FRAME);
    } else if (ActorIndex == 1) {
        BidLimit = GetActorBalance(1);
        if (AuctionSelector == AUCTION_BUILDING &&
            IsValidPackedMapPoint(TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition) &&
            OWNS_AUCTIONED_BUILDING(ActorIndex))
            BidLimit = 0;
    } else
        BidLimit = 0;
    Result = BidLimit;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150373 */
void InitializeAuctionBidLimits(int32_t Amount)
{
    int ActorIndex;
    for (ActorIndex = 1; ActorIndex <= 8; ActorIndex++) {
        AuctionBidLimits[ActorIndex] = ComputeActorAuctionBidLimit(ActorIndex, Amount);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001503a6 */
/* one allowed class or building, or any */
#define ALLOWS(Allowed, Value) (AIBuildingRules[RuleIndex].Allowed == ANY_BUILDING || Value)
#define ALLOWS_CLASS(Class) ALLOWS(Class, AIBuildingRules[RuleIndex].Class == PlacementRules[BuildingKind].ClassID)
#define ALLOWS_BUILDING(I) ALLOWS(AllowedBuildings[I], AIBuildingRules[RuleIndex].AllowedBuildings[I] == BuildingKind)
uint8_t NEAR MatchesBuildingChoiceRule(uint8_t BuildingKind, int8_t RuleIndex)
{
    return ALLOWS(RequiredBaseScore,
                  AIBuildingRules[RuleIndex].RequiredBaseScore == PlacementRules[BuildingKind].BaseScore) &&
           (ALLOWS_CLASS(AllowedClass1) || ALLOWS_CLASS(AllowedClass2)) &&
           (ALLOWS_BUILDING(0) || ALLOWS_BUILDING(1) || ALLOWS_BUILDING(2) || ALLOWS_BUILDING(3));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150523 */
void AddBuildingToMatchingChoices(uint8_t BuildingKind)
{
    int8_t RuleIndex;
    for (RuleIndex = 0; RuleIndex <= 10; RuleIndex++) {
        if (MatchesBuildingChoiceRule(BuildingKind, RuleIndex)) {
            BuildingChoiceBuckets[RuleIndex][0]++;
            BuildingChoiceBuckets[RuleIndex][BuildingChoiceBuckets[RuleIndex][0]] = BuildingKind;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150582 */
uint8_t NEAR TryOffsetBuildCoordinate(TPoint *Coordinate, uint8_t Distance, uint8_t Direction)
{
    uint8_t Success;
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
    return Success;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015064b */
uint8_t NEAR ClassifyBuildRouteTile(uint16_t TileY, uint16_t TileX)
{
    uint8_t TileClass;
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
    return TileClass;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015078a */
#define TAKE_RANDOM_CHOICE                                                                                             \
    AIChosenBuildingTablePtr[Actor - 2] =                                                                              \
        BuildingChoiceBuckets[CategoryIndex][Random(BuildingChoiceBuckets[CategoryIndex][0]) + 1]
/* the loop runs once: its body sets CandidateFound */
#define SEARCH_CHOICE                                                                                                  \
    CandidateFound = 0;                                                                                                \
    Attempts = 1;                                                                                                      \
    while (CandidateFound == 0 && Attempts <= 100) {                                                                   \
        TAKE_RANDOM_CHOICE;                                                                                            \
        CandidateFound = 1;                                                                                            \
        ChoiceSelected = 1;                                                                                            \
        Attempts++;                                                                                                    \
    }
uint8_t NEAR SelectActorBuildingChoice(uint8_t Actor)
{
    int8_t CategoryIndex;
    uint8_t ChoiceSelected, CandidateFound;
    int Attempts;
    CategoryIndex = (*(uint8_t *NEAR *)&AIChosenCategoryTablePtr)[Actor - 2];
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
    return ChoiceSelected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150927 */
#define CHOOSING_ACTOR ENCLOSING_VALUE(uint8_t, Enclosing, 4)
uint8_t NEAR TrySelectActorBuildCategory(int32_t RegionValue, int32_t Threshold, int8_t CategoryIndex,
                                         uint16_t Enclosing)
{
    uint8_t Result;
    Result = 0;
    if (ActorCategoryCapacities[CHOOSING_ACTOR - 2][CategoryIndex] + RegionValue <= Threshold) {
        AIChosenCategories[CHOOSING_ACTOR - 2] = CategoryIndex;
        Result = 1;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150987 */
#define TRY_CATEGORY(Value, Threshold, Category)                                                                       \
    TrySelectActorBuildCategory(Value, Threshold, Category, ENCLOSING_FRAME)
/* three fifths of the region's capacity, blurred by up to Spread */
#define TRY_SHARE(Value, Spread, Category)                                                                             \
    TRY_CATEGORY((Value) + Random(Spread), With->Boards[0].Total * 3 / 5, Category)
#define CATEGORY_VALUE(Category) With->Boards[0].CategoryValues[(Category) - 3]
uint8_t NEAR ChooseActorBuildCategory(uint8_t Actor)
{
    uint8_t Result;
    TPoint CandidateCoord;
    uint16_t RegionId;
    const TRegionState *Region;
    const TRegionState *With;
    CandidateCoord = (*(TPoint * NEAR *)&CandidatePointsPtr)[Actor - 2];
    RegionId = GetRegionIdAtCell(CandidateCoord.X, CandidateCoord.Y);
    if (RegionId == 0)
        Result = 0;
    else if (AIBuildBeforeCoverageFlagBytes[Actor - 2] != 0) {
        AIChosenCategories[Actor - 2] = 0;
        Result = 1;
    } else {
        Result = 1;
        Region = FindRegionById(RegionId);
        With = Region;
        if (TRY_CATEGORY(CATEGORY_VALUE(6), With->Boards[0].Total, 0) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(7), 50, 1) == 0 && TRY_SHARE(CATEGORY_VALUE(8), 50, 2) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(9), 50, 3) == 0 &&
            TRY_CATEGORY(With->TileCountBalancePercent + Random(20), 51, 4) == 0 &&
            TRY_SHARE(CATEGORY_VALUE(5), 40, 4) == 0 && TRY_SHARE(CATEGORY_VALUE(4), 40, 5) == 0 &&
            TRY_SHARE(With->Boards[0].CategoryRows[1].Total, 40, 6) == 0 && TRY_SHARE(CATEGORY_VALUE(3), 40, 7) == 0 &&
            TRY_SHARE(With->Boards[0].CategoryRows[2].Total, 40, 9) == 0 &&
            TRY_SHARE(With->Boards[0].CategoryRows[0].Total, 40, 8) == 0)
            AIChosenCategories[Actor - 2] = 10;
    }
    return Result;
}
#undef TRY_CATEGORY
#undef TRY_SHARE
#undef CATEGORY_VALUE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150cb6 */
/* a road or river bridge tile (kinds 10..58) of Actor at the scan position */
#define IS_ACTOR_ROAD_TILE                                                                                             \
    (IsValidMapPoint(ScanX, ScanY) && TerrainBaseKindMap[ScanX][ScanY] >= 10 &&                                        \
     TerrainBaseKindMap[ScanX][ScanY] <= 58 && TileOwnerIdMap[ScanX][ScanY] == Actor)
uint8_t NEAR HasActorRoadCoverage(uint8_t Actor, int TileX, int TileY, uint8_t Width, uint8_t Height)
{ /* every column, or else every row, of the footprint and its border has a road tile within 3 tiles */
    uint8_t Result;
    int ScanX, ScanY;
    uint8_t StripCovered;
    Result = 0;
    StripCovered = 1;
    ScanX = TileX - 1;
    while (Width + TileX >= ScanX && StripCovered != 0) {
        StripCovered = 0;
        ScanY = TileY - 3;
        while (Height + TileY - 1 + 3 >= ScanY && StripCovered == 0) {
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
        while (Height + TileY >= ScanY && StripCovered != 0) {
            StripCovered = 0;
            ScanX = TileX - 3;
            while (Width + TileX - 1 + 3 >= ScanX && StripCovered == 0) {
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
/* ADDRESS: MAIN 0x00150e30 */
/* a step of up to two tiles either way, kept on the map */
#define NEARBY_COORDINATE(Coordinate) MinInt32(LAST_MAP_TILE, MaxInt32(0, ((Coordinate) - 1 - 1) + (int32_t)Random(5)))
uint8_t NEAR FindActorBuildSeedInRegion(uint8_t Actor, int32_t *Seed)
{
    uint8_t SeedFound;
    uint16_t Attempts, SeedRegionId;
    int CandidateX, CandidateY;
    SeedFound = 0;
    Attempts = 0;
    CandidateX = ((TPoint *)Seed)->X;
    CandidateY = ((TPoint *)Seed)->Y;
    SeedRegionId = GetRegionIdAtCell(CandidateX, CandidateY);
    while (SeedFound == 0 && Attempts < 100) {
        CandidateX = NEARBY_COORDINATE(CandidateX);
        CandidateY = NEARBY_COORDINATE(CandidateY);
        if (SeedRegionId == (int32_t)(int)GetRegionIdAtCell(CandidateX, CandidateY)) {
            if ((*(uint8_t *NEAR *)&AIBuildBeforeCoverageFlags)[Actor - 2] != 0) {
                SeedFound = 1;
                ((TPoint *)Seed)->X = CandidateX;
                ((TPoint *)Seed)->Y = CandidateY;
            } else if (TerrainBaseKindMap[CandidateX][CandidateY] >= FIRST_ROAD_TERRAIN &&
                       TerrainBaseKindMap[CandidateX][CandidateY] <= LAST_RIVER_BRIDGE_TERRAIN) {
                SeedFound = 1;
                ((TPoint *)Seed)->X = CandidateX;
                ((TPoint *)Seed)->Y = CandidateY;
            }
        }
        Attempts++;
    }
    return SeedFound;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00150f67 */
/* what the nested routines of FindActorBuildSiteNearSeed read of it, by its frame, and of IsValidActorBuildSite */
#define SEARCHING_ACTOR(Search) ENCLOSING_VALUE(uint8_t, Search, 8)
#define SEED_REGION(Search) ENCLOSING_VALUE(uint16_t, Search, -4)
#define SEARCH_KIND(Search) ENCLOSING_VALUE(uint8_t, Search, -5)
#define SITE_X(Site) ENCLOSING_VALUE(int, Site, 8)
#define SITE_Y(Site) ENCLOSING_VALUE(int, Site, 6)
#define KIND SEARCH_KIND(OUTER_FRAME(Enclosing))
uint8_t NEAR IsBuildFootprintTerrainClear(uint16_t Enclosing)
{
    uint8_t Result;
    int ScanX, ScanY, LastX, LastY;
    Result = 1;
    LastX = Footprints[KIND].Width + SITE_X(Enclosing) - 1;
    for (ScanX = SITE_X(Enclosing); ScanX <= LastX; ScanX++) {
        LastY = Footprints[KIND].Height + SITE_Y(Enclosing) - 1;
        for (ScanY = SITE_Y(Enclosing); ScanY <= LastY; ScanY++) {
            if (IsValidMapPoint(ScanX, ScanY) == 0)
                Result = 0;
            else if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[ScanX][ScanY]))
                Result = 0;
            else if (TerrainBaseKindMap[ScanX][ScanY] >= 10)
                Result = 0;
            else if (KIND >= 88 && KIND <= 107) { /* harbors */
                if (GetMaxCellHeight(ScanX, ScanY) != 1)
                    Result = 0;
                else if (GetMaxCellHeight(ScanX, ScanY) < 1) /* never, as in the original */
                    Result = 0;
            }
        }
    }
    return Result;
}
#undef KIND
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151098 */
#define SITE OUTER_FRAME(Enclosing)
#define SEARCH OUTER_FRAME(SITE)
#define SCANNED_CLASS PlacementRules[StructureTileKindMap[ScanX][ScanY]].ClassID
/* within two tiles of the footprint */
uint8_t NEAR HasNearbyOwnedClass01Tile(uint16_t Enclosing)
{
    uint8_t Result;
    int ScanX, ScanY;
    uint8_t MatchingTileFound;
    Result = 0;
    MatchingTileFound = 0;
    ScanX = SITE_X(SITE) - 1 - 1;
    while (Footprints[SEARCH_KIND(SEARCH)].Width + SITE_X(SITE) - 1 + 2 >= ScanX && MatchingTileFound == 0) {
        ScanY = SITE_Y(SITE) - 1 - 1;
        while (Footprints[SEARCH_KIND(SEARCH)].Height + SITE_Y(SITE) - 1 + 2 >= ScanY && MatchingTileFound == 0) {
            if (IsValidMapPoint(ScanX, ScanY) != 0 &&
                !IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[ScanX][ScanY])) {
                _AL = TileOwnerIdMap[ScanX][ScanY];
                if (_AL == SEARCHING_ACTOR(SEARCH) && (SCANNED_CLASS == 0 || SCANNED_CLASS == 1)) {
                    Result = 1;
                    MatchingTileFound = 1;
                }
            }
            ScanY++;
        }
        ScanX++;
    }
    return Result;
}
#undef SITE
#undef SEARCH
#undef SCANNED_CLASS
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001511f7 */
#define SEARCH OUTER_FRAME(Enclosing)
uint8_t NEAR MeetsActorBuildSiteRules(uint16_t Enclosing)
{
    uint8_t Result;
    Result = 1;
    switch (AIChosenCategories[SEARCHING_ACTOR(SEARCH) - 2]) {
        case 10:
            if (GetCoarseMapValue(SITE_X(Enclosing), SITE_Y(Enclosing)) < 180)
                Result = 0;
            break;
    }
    switch (PlacementRules[SEARCH_KIND(SEARCH)].ClassID) {
        case 11:
        case 9:
            if (HasNearbyOwnedClass01Tile(ENCLOSING_FRAME) != 0)
                Result = 0;
            break;
    }
    return Result;
}
#undef SEARCH
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151269 */
uint8_t NEAR IsValidActorBuildSite(int SiteX, int SiteY, uint16_t Enclosing)
{
    uint8_t Result;
    Result = 0;
    if (SEED_REGION(Enclosing) == (int32_t)(int)GetRegionIdAtCell(SiteX, SiteY)) {
        if (IsBuildFootprintTerrainClear(ENCLOSING_FRAME) != 0) {
            if (AIBuildBeforeCoverageFlagBytes[SEARCHING_ACTOR(Enclosing) - 2] != 0)
                Result = 1;
            else if (HasActorRoadCoverage(SEARCHING_ACTOR(Enclosing), SiteX, SiteY,
                                          Footprints[SEARCH_KIND(Enclosing)].Width,
                                          Footprints[SEARCH_KIND(Enclosing)].Height) != 0) {
                if (MeetsActorBuildSiteRules(ENCLOSING_FRAME) != 0)
                    Result = 1;
            }
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151309 */
#define SEARCH_SPAN 17
#define SEARCH_RADIUS 8
/* tries up to 51 random sites around the seed */
uint8_t NEAR FindActorBuildSiteNearSeed(uint8_t Actor, int32_t *Site)
{
    uint8_t Result;
    uint16_t SeedRegionId;
    uint8_t BuildingKind;
    uint16_t Attempts;
    uint8_t SiteFound;
    int SeedX, SeedY, CandidateX, CandidateY;
    BuildingKind = AIChosenBuildingTablePtr[Actor - 2];
    Attempts = 0;
    SiteFound = 0;
    SeedX = ((TPoint *)Site)->X;
    SeedY = ((TPoint *)Site)->Y;
    SeedRegionId = GetRegionIdAtCell(SeedX, SeedY);
    if (SeedRegionId != 0) {
        while (SiteFound == 0 && Attempts <= 50) {
            CandidateX = SeedX - SEARCH_RADIUS - Footprints[BuildingKind].Width + 1 + (uint32_t)Random(SEARCH_SPAN);
            CandidateY = SeedY - SEARCH_RADIUS - Footprints[BuildingKind].Height + 1 + (uint32_t)Random(SEARCH_SPAN);
            if (IsValidActorBuildSite(CandidateX, CandidateY, ENCLOSING_FRAME) != 0) {
                SiteFound = 1;
                ((TPoint *)Site)->X = CandidateX;
                ((TPoint *)Site)->Y = CandidateY;
            }
            Attempts++;
        }
    }
    Result = SiteFound;
    return Result;
}
#undef SEARCH_SPAN
#undef SEARCH_RADIUS
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001513f6 */
uint8_t NEAR PrepareActorBuildSearchSeed(uint8_t ActorIndex)
{
    uint8_t Result;
    int32_t SearchSeed;
    uint8_t SeedFound;
    SearchSeed = CandidatePointsPtr[ActorIndex - 2];
    SeedFound = FindActorBuildSeedInRegion(ActorIndex, &SearchSeed);
    if (SeedFound != 0)
        SearchSeedPointsPtr[ActorIndex - 2] = SearchSeed;
    Result = SeedFound;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151454 */
uint8_t NEAR FindActorBuildingPlacement(uint8_t ActorIndex)
{
    int32_t BuildSite; /* a packed map point */
    uint8_t SiteFound;
    BuildSite = SearchSeedPointsPtr[ActorIndex - 2];
    SiteFound = FindActorBuildSiteNearSeed(ActorIndex, &BuildSite);
    if (SiteFound)
        CandidatePointsPtr[ActorIndex - 2] = BuildSite;
    return SiteFound;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001514b2 */
#define FOOTPRINT_ORIGIN (*(TPoint *)&Origin)
#define QUEUE_ROUTE_START(Direction)                                                                                   \
    AppendCoordinateQueueEntry(&FootprintRouteQueues[Actor - 2], TileY, TileX, Direction)
void NEAR QueueBuildRouteStartsAroundFootprint(uint8_t Kind, int32_t Origin, uint8_t Actor)
{
    int FootprintLastY, FootprintLastX, TileY, TileX, LastX, LastY;
    ClearCoordinateQueue(&FootprintRouteQueues[Actor - 2]);
    FootprintLastX = Footprints[Kind].Width + FOOTPRINT_ORIGIN.X - 1;
    FootprintLastY = Footprints[Kind].Height + FOOTPRINT_ORIGIN.Y - 1;
    LastX = FootprintLastX + 2;
    for (TileX = FOOTPRINT_ORIGIN.X - 2; TileX <= LastX; TileX++) {
        LastY = FootprintLastY + 2;
        for (TileY = FOOTPRINT_ORIGIN.Y - 2; TileY <= LastY; TileY++) {
            if (IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY]) &&
                IN_SET(BuildRouteSlopeKinds, TerrainSlopeKindMap[TileX][TileY]) && GetMinCellHeight(TileX, TileY) > 0) {
                QUEUE_ROUTE_START(0);
                QUEUE_ROUTE_START(1);
                QUEUE_ROUTE_START(2);
                QUEUE_ROUTE_START(3);
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015163b */
#define CANDIDATE ((TPoint *)CandidatePointsPtr)[Actor - 2]
uint16_t NEAR TryActorConstruction(uint8_t Actor)
{
    uint16_t Result;
    int32_t ConstructionCost;
    uint16_t PlacementResult;
    PlacementResult =
        ValidateTilePlacement(CANDIDATE.X, CANDIDATE.Y, AIChosenBuildingTablePtr[Actor - 2], Actor, &ConstructionCost);
    if (PlacementResult == 14) /* StatusPlayerCannotAfford */
        PlacementResult = 0;
    if (PlacementResult == 0) {
        PlaceConstruction(CandidatePointsPtr[Actor - 2], AIChosenBuildingTablePtr[Actor - 2], Actor,
                          AIChosenCategories[Actor - 2], ConstructionCost);
        if (AIInitialRouteFlagBytes[Actor - 2] != 0 && AIChosenCategories[Actor - 2] == 0)
            QueueBuildRouteStartsAroundFootprint(AIChosenBuildingTablePtr[Actor - 2], CandidatePointsPtr[Actor - 2],
                                                 Actor);
    }
    Result = PlacementResult;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015173b */
#define SELECT_LEVEL_HEIGHT 0
#define LEVEL_FOOTPRINT 1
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
    if (AILevelingPhases[Actor - 1] == SELECT_LEVEL_HEIGHT) {
        int LastX;
        Origin = (*(TPoint * NEAR *)&CandidatePointsPtr)[Actor - 2];
        BuildingKind = AIChosenBuildingTablePtr[Actor - 2];
        LowestHeight = LevelingMinHeightSeedBytes[0];
        HighestHeight = 0;
        LastX = Footprints[BuildingKind].Width + Origin.X - 1;
        for (TileX = Origin.X - 1; TileX <= LastX; TileX++) {
            int LastY;
            LastY = Footprints[BuildingKind].Height + Origin.Y - 1;
            for (TileY = Origin.Y - 1; TileY <= LastY; TileY++) {
                LowestHeight = MinInt32((uint16_t)LowestHeight, (uint16_t)TerrainHeightMap[TileX][TileY]);
                HighestHeight = MaxInt32((uint16_t)HighestHeight, (uint16_t)TerrainHeightMap[TileX][TileY]);
            }
        }
        TargetHeight = (uint16_t)(HighestHeight + LowestHeight) / 2;
        if (TargetHeight > 0 && TargetHeight < 10 &&
            ((PlacementRules[BuildingKind].TerrainPlacementRule == 0 && TargetHeight <= 2) ||
             (PlacementRules[BuildingKind].TerrainPlacementRule == 1 && TargetHeight >= 3) ||
             PlacementRules[BuildingKind].TerrainPlacementRule == 2)) {
            AITargetHeights[Actor - 1] = TargetHeight;
            AILevelingPhases[Actor - 1] = LEVEL_FOOTPRINT;
            Result = 0;
        } else {
            AILevelingPhases[Actor - 1] = SELECT_LEVEL_HEIGHT;
            Result = 1;
        }
    } else if (AILevelingPhases[Actor - 1] == LEVEL_FOOTPRINT) {
        Cost = 0;
        Origin = (*(TPoint * NEAR *)&CandidatePointsPtr)[Actor - 2];
        BuildingKind = AIChosenBuildingTablePtr[Actor - 2];
        TileHandled = 0;
        LevelingResult = 0;
        ColumnAttempt = 1;
        ColumnCount = Footprints[BuildingKind].Width + 1;
        TileX = Random(ColumnCount);
        while (ColumnAttempt <= ColumnCount && TileHandled == 0) {
            RowAttempt = 1;
            RowCount = Footprints[BuildingKind].Height + 1;
            TileY = Random(RowCount);
            while (RowAttempt <= RowCount && TileHandled == 0) {
                if (TileOwnerIdMap[TileX + Origin.X - 1][TileY + Origin.Y - 1] != 0 &&
                    TileOwnerIdMap[TileX + Origin.X - 1][TileY + Origin.Y - 1] != Actor) {
                    AISampledTileOwners[Actor - 1] = TileOwnerIdMap[TileX + Origin.X - 1][TileY + Origin.Y - 1];
                    TileHandled = 1;
                    LevelingResult = 1;
                } else if (((uint16_t)TerrainHeightMap[TileX + Origin.X - 1][TileY + Origin.Y - 1] ==
                            MinInt32(10, (uint16_t)AITargetHeights[Actor - 1])) == 0) {
                    LevelingResult = StepVertexTowardHeightWithCost(TileX + Origin.X - 1, TileY + Origin.Y - 1,
                                                                    MinInt32(10, (uint16_t)AITargetHeights[Actor - 1]),
                                                                    Actor, &Cost);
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
            AILevelingPhases[Actor - 1] = SELECT_LEVEL_HEIGHT;
        } else
            Result = 0;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151b0a */
#define ROUTE_POINTS(Points) (*(TPoint * NEAR *)&(Points) - 2)
#define QUEUE_ROUTE(Point, Direction)                                                                                  \
    AppendCoordinateQueueEntry(&RouteCandidateQueues[Actor - 2], (Point).Y, (Point).X, Direction)
#define TURNED(Direction, Turns) ((Direction + (Turns)) % 4) /* quarter turns */
#define IS_LEVEL(Point) (GetMinCellHeight((Point).X, (Point).Y) == GetMaxCellHeight((Point).X, (Point).Y))
/* builds a road from the actor's route start and queues the directions to go on from */
uint8_t NEAR ExtendActorBuildRoute(uint8_t Actor)
{
    uint8_t RouteExtended;
    TPoint StartCoord, EndCoord, PlacedEndCoord;
    uint8_t RouteDirection;
    StartCoord = RouteStartCoordinates[Actor - 2];
    RouteDirection = RouteStartDirectionBytes[Actor - 2];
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
            if (AIInitialRouteFlagBytes[Actor - 2] != 0) {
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
    return RouteExtended;
}
#undef ROUTE_POINTS
#undef QUEUE_ROUTE
#undef TURNED
#undef IS_LEVEL
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151ded */
/* moves a random entry of Queues[Actor] to the actor's route start; Result says whether there was one */
#define TAKE_ROUTE_START(Queues)                                                                                       \
    QueueCount = GetCoordinateQueueCount(&Queues[Actor - 2]);                                                          \
    if (QueueCount > 0) {                                                                                              \
        QueueIndex = Random(QueueCount) + 1;                                                                           \
        RouteStartDirectionBytes[Actor - 2] = GetCoordinateQueueEntry(                                                 \
            &Queues[Actor - 2], QueueIndex, &(*(TMapPoint * NEAR *)&RouteStartCoordinates)[Actor - 2]);                \
        RemoveCoordinateQueueEntry(&Queues[Actor - 2], QueueIndex);                                                    \
        Result = 1;                                                                                                    \
    } else                                                                                                             \
        Result = 0
uint8_t NEAR SelectQueuedRouteStart(uint8_t Actor)
{
    uint8_t Result, QueueCount, QueueIndex;
    if (AIInitialRouteFlagBytes[Actor - 2] != 0) {
        TAKE_ROUTE_START(FootprintRouteQueues);
    } else {
        TAKE_ROUTE_START(RouteCandidateQueues);
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00151f44 */
/* IF CHAIN */
uint8_t NEAR TryPrepareQueuedBuildPosition(uint8_t Actor)
{
    uint8_t PositionFound, QueueEmpty;
    int32_t Attempts;
    TPoint RouteCoord;
    uint8_t RouteDirection, TileClass;
    PositionFound = 0;
    QueueEmpty = 0;
    Attempts = 1;
    while (Attempts <= 10 && PositionFound == 0 && QueueEmpty == 0) {
        if (SelectQueuedRouteStart(Actor)) {
            RouteCoord = RouteStartCoordinates[Actor - 2];
            RouteDirection = RouteStartDirectionBytes[Actor - 2];
            if (AIInitialRouteFlagBytes[Actor - 2] != 0)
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
    return PositionFound;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152060 */
uint8_t NEAR TryFindActorRoadBuildPoint(uint8_t Actor)
{
    uint8_t PositionFound;
    PositionFound = TryPrepareQueuedBuildPosition(Actor);
    return PositionFound;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015207b */
#define CANDIDATE_POINTS ((TPoint *)CandidatePointsPtr - 2)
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
        switch (Random(4)) {
            case 0:
                Candidate.X = MinInt32(250, Candidate.X + (int32_t)Random(20));
                break;
            case 1:
                Candidate.X = MaxInt32(0, Candidate.X - (int32_t)Random(20));
                break;
            case 2:
                Candidate.Y = MinInt32(250, Candidate.Y + (int32_t)Random(20));
                break;
            case 3:
                Candidate.Y = MaxInt32(0, Candidate.Y - (int32_t)Random(20));
                break;
        }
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x001521de */
uint8_t NEAR FindDifferentIslandForActor(uint8_t Actor)
{
    uint8_t Result;
    TPoint Candidate;
    uint16_t InitialRegionId, Attempts;
    const TRegionState *InitialRegion;
    Candidate = CANDIDATE_POINTS[Actor];
    InitialRegionId = GetRegionIdAtCell(Candidate.X, Candidate.Y);
    InitialRegion = FindRegionById(InitialRegionId);
#ifdef HD
    if (InitialRegion == 0) {
        Result = FindActorStartingIsland(Actor);
        return Result;
    }
#endif
    Attempts = 0;
    while ((GetRegionIdAtCell(Candidate.X, Candidate.Y) == 0 ||
            InitialRegionId == (int32_t)(int)GetRegionIdAtCell(Candidate.X, Candidate.Y) ||
            InitialRegion->LandTileCount < 200) &&
           Attempts < 50) {
        Attempts++;
        switch (Random(4)) {
            case 0:
                Candidate.X = MinInt32(250, Candidate.X + (int32_t)Random(15));
                break;
            case 1:
                Candidate.X = MaxInt32(0, Candidate.X - (int32_t)Random(15));
                break;
            case 2:
                Candidate.Y = MinInt32(250, Candidate.Y + (int32_t)Random(15));
                break;
            case 3:
                Candidate.Y = MaxInt32(0, Candidate.Y - (int32_t)Random(15));
                break;
        }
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152463 */
#define BUILD_STATE(Actor) AIBuildStateTablePtr[Actor - 2]
#define TASK_STATE(Actor) AITaskStateTablePtr[Actor - 2]
#define STEP_COUNTERS(Actor) AIBuildStepCounters[Actor - 2]
#define SHOW_BUILD_STATE(Text) PStrStore(Text, AIBuildStateText, 255)
/* a new island: choose again, build before coverage, start with a route */
#define START_ON_ISLAND(Actor)                                                                                         \
    BUILD_STATE(Actor) = BUILD_CHOOSE_BUILDING;                                                                        \
    AIChosenCategories[Actor - 2] = 0;                                                                                 \
    AIBuildBeforeCoverageFlagBytes[Actor - 2] = 1;                                                                     \
    AIInitialRouteFlagBytes[Actor - 2] = 1
/* one step of an actor's construction */
void NEAR AdvanceActorBuildingState(uint8_t Actor)
{
    int ConstructionResult;
    if (ActorStatusPtr->BankruptcyEventIssued[Actor - 1] != 0)
        return;
    switch ((int8_t)BUILD_STATE(Actor)) {
        case BUILD_IDLE:
            SHOW_BUILD_STATE(CODE_TEXT("WLBNichtstun"));
            break;
        case BUILD_FIND_STARTING_ISLAND:
            SHOW_BUILD_STATE(CODE_TEXT("WLBStartInselsuchen"));
            if (FindActorStartingIsland(Actor)) {
                START_ON_ISLAND(Actor);
            }
            break;
        case BUILD_CHANGE_ISLAND:
            SHOW_BUILD_STATE(CODE_TEXT("WLBInselwechseln"));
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
            SHOW_BUILD_STATE(CODE_TEXT("WLBGebaeudeartauswaehlen"));
            ChooseActorBuildCategory(Actor);
            BUILD_STATE(Actor) = BUILD_CHOOSE_BUILDING;
            break;
        case BUILD_CHOOSE_BUILDING:
            SHOW_BUILD_STATE(CODE_TEXT("WLBGebaeudewaehlen"));
            if (SelectActorBuildingChoice(Actor)) {
                BUILD_STATE(Actor) = BUILD_FIND_SEED;
                STEP_COUNTERS(Actor).SeedAttempts = 0;
            } else {
                BUILD_STATE(Actor) = BUILD_CHOOSE_CATEGORY;
                TASK_STATE(Actor) = 4;
            }
            break;
        case BUILD_FIND_SEED:
            SHOW_BUILD_STATE(CODE_TEXT("WLBGebaeudeBauPunktsuchen"));
            STEP_COUNTERS(Actor).SeedAttempts++;
            if ((uint16_t)STEP_COUNTERS(Actor).SeedAttempts >
                MinInt32(8, TileRenderDefinitionsPtr[AIChosenBuildingTablePtr[Actor - 2]].VariantSpan) * 4) {
                BUILD_STATE(Actor) = BUILD_FIND_ROAD_START;
                if (TASK_STATE(Actor) != 1)
                    TASK_STATE(Actor) = 2;
            } else if (PrepareActorBuildSearchSeed(Actor))
                BUILD_STATE(Actor) = BUILD_FIND_SITE;
            break;
        case BUILD_FIND_SITE:
            SHOW_BUILD_STATE(CODE_TEXT("WLBGebaeudeBauPunktsuchen2"));
            if (FindActorBuildingPlacement(Actor)) {
                BUILD_STATE(Actor) = BUILD_CONSTRUCT;
                STEP_COUNTERS(Actor).ConstructionAttempts = 0;
            } else
                BUILD_STATE(Actor) = BUILD_FIND_SEED;
            break;
        case BUILD_CONSTRUCT:
            SHOW_BUILD_STATE(CODE_TEXT("WLBGebaeudebauen"));
            STEP_COUNTERS(Actor).ConstructionAttempts++;
            ConstructionResult = TryActorConstruction(Actor);
            if (ConstructionResult == 0) {
                if (AIBuildBeforeCoverageFlagBytes[Actor - 2] != 0) {
                    TASK_STATE(Actor) = 2;
                    BUILD_STATE(Actor) = BUILD_FIND_ROAD_START;
                    AIBuildBeforeCoverageFlagBytes[Actor - 2] = 0;
                } else {
                    BUILD_STATE(Actor) = BUILD_CHOOSE_CATEGORY;
                    TASK_STATE(Actor) = 2;
                }
            } else if (STEP_COUNTERS(Actor).ConstructionAttempts > 1)
                BUILD_STATE(Actor) = BUILD_FIND_SEED;
            else {
                switch (ConstructionResult) {
                    case STATUS_LEVEL_GROUND_REQUIRED:
                        BUILD_STATE(Actor) = BUILD_LEVEL_SITE;
                        break;
                    case STATUS_TERRAIN_TOO_UNEVEN:
                        BUILD_STATE(Actor) = BUILD_EQUALIZE_HEIGHT;
                        break;
                    default:
                        BUILD_STATE(Actor) = BUILD_FIND_SEED;
                        break;
                }
            }
            break;
        case BUILD_LEVEL_SITE:
            SHOW_BUILD_STATE(CODE_TEXT("WLBBauplatzebenmachen"));
            if (StepActorFootprintLeveling(Actor))
                BUILD_STATE(Actor) = BUILD_CONSTRUCT;
            break;
        case BUILD_EQUALIZE_HEIGHT:
            SHOW_BUILD_STATE(CODE_TEXT("WLBBauplatzhoeheausgleichen"));
            if (StepActorFootprintLeveling(Actor))
                BUILD_STATE(Actor) = BUILD_CONSTRUCT;
            break;
        case BUILD_ROAD:
            SHOW_BUILD_STATE(CODE_TEXT("WLBStrassebauen"));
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
                    if (AIInitialRouteFlagBytes[Actor - 2] != 0)
                        AIInitialRouteFlagBytes[Actor - 2] = 0;
                } else
                    BUILD_STATE(Actor) = BUILD_FIND_ROAD_START;
            }
            break;
        case BUILD_FIND_ROAD_START:
            SHOW_BUILD_STATE(CODE_TEXT("WLBStrassenBauPunktsuchen"));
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152a60 */
void NEAR BalanceActorLoans(uint8_t ActorIndex)
{
    while (GetActorBalance(ActorIndex) < 0 && ActorLoanRequestFlags[ActorIndex - 1] == 0) {
        TryTakeActorLoan(AILoanStep, ActorIndex);
    }
    while (GetActorBalance(ActorIndex) > AILoanStep && GetActorLoanBalance(ActorIndex) >= AILoanStep) {
        TryRepayActorLoan(AILoanStep, ActorIndex);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152ade */
#define CAPACITY_PERCENT(Child) ((Child)->ClassZeroCount * 100 / PlacementRules[(Child)->Node.StructureKind].Capacity)
uint8_t NEAR FindLowestEligibleBuildingPercent(TPoint *SelectedCoord, uint8_t Actor)
{
    int BestPercent;
    TFirstRegionChild *FirstChild;
    TSecondRegionChild *SecondChild;
    BestPercent = 100;
    FirstChild = (TFirstRegionChild *)FirstRegionChildHead;
    while (FirstChild != 0) {
        const TFirstRegionChild *With; /* with FirstChild^ */
        With = FirstChild;
        if (TileOwnerIdMap[With->Node.X][With->Node.Y] == Actor)
            if (BuildingPrices[With->Node.StructureKind].MaintenanceCost > With->Fee * With->ClassZeroCount)
                if (CAPACITY_PERCENT(With) < BestPercent) {
                    *SelectedCoord = *(const TPoint *)&With->Node.X;
                    BestPercent = CAPACITY_PERCENT(With);
                }
        FirstChild = (TFirstRegionChild *)FirstChild->Node.Next;
    }
    SecondChild = (TSecondRegionChild *)SecondRegionChildHead;
    while (SecondChild != 0) {
        const TSecondRegionChild *With; /* with SecondChild^ */
        With = SecondChild;
        if (TileOwnerIdMap[With->Node.X][With->Node.Y] == Actor)
            if (BuildingPrices[With->Node.StructureKind].MaintenanceCost >
                With->Price * (uint16_t)With->AllocatedPercent / 100)
                if (With->AllocatedPercent < BestPercent)
                    if (PlacementRules[With->Node.StructureKind].BuildChoiceExclusionCode != 1) {
                        *SelectedCoord = *(const TPoint *)&With->Node.X;
                        BestPercent = With->AllocatedPercent;
                    }
        SecondChild = (TSecondRegionChild *)SecondChild->Node.Next;
    }
    return BestPercent < 100;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00152cc1 */
void AssignActorBuildingChoice(uint8_t BuildingKind, uint8_t ActorIndex)
{
    (AITaskStateTablePtr + ActorIndex)[-2] = 1;
    (AIChosenBuildingTablePtr + ActorIndex)[-2] = BuildingKind;
    (AIBuildStateTablePtr + ActorIndex)[-2] = BUILD_FIND_SEED;
}
#endif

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
    ArmTimedEvent(BUILDING_AUCTION_EVENT, (uint32_t)Actor, 0, Amount, 0, BuildingOrigin.Y, BuildingOrigin.X)
/* one step of an actor's current task */
void NEAR AdvanceActorTaskState(uint8_t Actor)
{
    TPoint BuildingOrigin;
    int32_t Unused;
    TPoint DemolitionTarget;
    uint8_t BuildingKind;
    (void)Unused;
    if (ActorStatusPtr->BankruptcyEventIssued[Actor - 1] != 0)
        return;
    switch ((int8_t)TASK_STATE(Actor)) {
        case TASK_BUILD:
            AdvanceActorBuildingState(Actor);
            break;
        case TASK_BUILD_WITH_ROUTE:
            AdvanceActorBuildingState(Actor);
            break;
        case TASK_PLAN:
            SHOW_BUILD_STATE(CODE_TEXT("WLTNaechstenSchrittueberlegen"));
            BalanceActorLoans(Actor);
            if (ActorLoanRequestFlags[Actor - 1] != 0 && GetActorBalance(Actor) < 0) {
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
            SHOW_BUILD_STATE(CODE_TEXT("WLTGebaeudeabreissen"));
            AIRedevelopmentTicks[Actor - 1]++;
            if (AIRedevelopmentTicks[Actor - 1] > 1) {
                AIRedevelopmentTicks[Actor - 1] = 0;
                if (FindLowestEligibleBuildingPercent(&DemolitionTarget, Actor)) {
                    if (Random(100) < 20) {
                        NormalizeMapPoint(POINT_BITS(DemolitionTarget), &BuildingOrigin);
                        BuildingKind = StructureTileKindMap[BuildingOrigin.X][BuildingOrigin.Y];
                        if (BuildingKind != 255) {
                            if (BuildingPrices[BuildingKind].BasePrice <= 10)
                                AUCTION(BuildingPrices[BuildingKind].RevenueRate * 2);
                            else
                                AUCTION(BuildingPrices[BuildingKind].BasePrice / 4);
                        }
                    } else {
                        ClearTileActorsAndSpawnDemolition(DemolitionTarget.Y, DemolitionTarget.X);
                        DemolishTileOrBuilding(POINT_BITS(DemolitionTarget), Actor);
                        ClearToolPreviewActorSlots(DemolitionTarget.Y, DemolitionTarget.X);
                    }
                    TASK_STATE(Actor) = TASK_PLAN;
                } else
                    TASK_STATE(Actor) = TASK_WAIT;
            }
            break;
        case TASK_WAIT:
            SHOW_BUILD_STATE(CODE_TEXT("WLTAbwarten"));
            AIWaitTicks[Actor - 1]++;
            if (AIWaitTicks[Actor - 1] > 10) {
                AIWaitTicks[Actor - 1] = 0;
                TASK_STATE(Actor) = TASK_PLAN;
            }
            break;
        case TASK_SELL:
            SHOW_BUILD_STATE(CODE_TEXT("WLTGebaeudeverkaufen"));
            break;
    }
}
#undef AUCTION
#undef SHOW_BUILD_STATE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015302e */
void StepNextActorTask(void)
{
    uint16_t UnusedFrameWord;
    PStrStore(CODE_TEXT("Gar nix"), AIBuildStateText, 255);
    *(uint8_t NEAR *)&UnusedFrameWord = 0;
    AITaskIteration++;
    if (ActorCountBytes[0] > 0)
        AdvanceActorTaskState(AITaskIteration % ActorCountBytes[0] + 2);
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
    for (Actor = 2; Actor <= Last; Actor++) {                                                                          \
        TransferQueue(StateFile, &FootprintRouteQueues[Actor - 2]);                                                    \
        TransferQueue(StateFile, &RouteCandidateQueues[Actor - 2]);                                                    \
    }                                                                                                                  \
    Transfer(StateFile, *(void *NEAR *)&BuildingChoiceBuckets, 533, 0);                                                \
    Transfer(StateFile, AIBuildingRules, 91, 0);                                                                       \
    Transfer(StateFile, AIBuildStateText, 256, 0)
void WriteBuildState(void *StateFile)
{
    uint8_t Actor, Last;
    TRANSFER_BUILD_STATE(BlockWrite, WriteCoordinateQueue);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001532ec */
void ReadBuildState(void *StateFile)
{
    uint8_t Actor, Last;
    TRANSFER_BUILD_STATE(BlockRead, ReadCoordinateQueue);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00153558 */
void ResetActorBuildStates(void)
{
    uint8_t Actor;
    int8_t Step, CategoryIndex;
    uint8_t LastActor;
    LastActor = ActorCountBytes[1];
    for (Actor = 2; Actor <= LastActor; Actor++) {
        AIWaitTicks[Actor - 1] = 0;
        AIRedevelopmentTicks[Actor - 1] = 0;
        AILevelingPhases[Actor - 1] = 0;
        AITargetHeights[Actor - 1] = 0;
        AISampledTileOwners[Actor - 1] = 0;
        (*(TPoint * NEAR *)&CandidatePointsPtr)[Actor - 2].X = Random(200) + 25;
        (*(TPoint * NEAR *)&CandidatePointsPtr)[Actor - 2].Y = Random(200) + 25;
        SearchSeedPointsPtr[Actor - 2] = CandidatePointsPtr[Actor - 2];
        AITaskWords[0][Actor - 2] = Random(7);
        AITaskWords[1][Actor - 2] = 1;
        AITaskWords[2][Actor - 2] = Random(2) + 7;
        AITaskWords[3][Actor - 2] = AITaskWords[0][Actor - 2];
        AIBuildStateTablePtr[Actor - 2] = BUILD_FIND_STARTING_ISLAND;
        AITaskStateTablePtr[Actor - 2] = 2;
        AIChosenCategories[Actor - 2] = 0;
        AIChosenBuildingTablePtr[Actor - 2] = 255;
        for (CategoryIndex = 0; CategoryIndex <= 12; CategoryIndex++) {
            ActorCategoryCapacities[Actor - 2][CategoryIndex] = 0;
        }
        AIBuildBeforeCoverageFlagBytes[Actor - 2] = 0;
        AIInitialRouteFlagBytes[Actor - 2] = 0;
        ClearCoordinateQueue(&RouteCandidateQueues[Actor - 2]);
        ClearCoordinateQueue(&FootprintRouteQueues[Actor - 2]);
        RouteStartPointsPtr[Actor - 2] = CandidatePointsPtr[Actor - 2];
        RouteStartDirectionBytes[Actor - 2] = 0;
        for (Step = 4; Step <= 11; Step++) {
            AIBuildStepStates[Actor - 2][Step] = 0;
        }
    }
    AITaskIteration = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001537da */
void NEAR LoadActorBuildingRules(void)
{
    int8_t CategoryIndex, RuleEntryIndex;
    TText RulesFile;
    int RuleValue;
    uint8_t Path[256];
    AssignText(RulesFile, (PStrLoad(Path, GameDataDirectory), PStrCat(Path, CODE_TEXT("Compbau.dat")), Path));
    ResetText(RulesFile);
    for (CategoryIndex = 0; CategoryIndex <= 12; CategoryIndex++) {
        for (RuleEntryIndex = 0; RuleEntryIndex <= 6; RuleEntryIndex++) {
            RuleValue = ReadInteger(RulesFile);
            ReadEnd(RulesFile);
            if (RuleValue < 0) {
                AIBuildingRuleRows[CategoryIndex][RuleEntryIndex] = 255;
            } else {
                AIBuildingRuleRows[CategoryIndex][RuleEntryIndex] = RuleValue;
            }
        }
    }
    CloseText(RulesFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0015388b */
#define ACTOR_WORDS_BYTES (7 * sizeof(uint16_t)) /* actors 2..8 */
#define ACTOR_POINTS_BYTES (7 * sizeof(int32_t))
#define ACTOR_BYTES 7
#define ACTOR_QUEUES_BYTES (7 * sizeof(TCoordinateQueue))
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
    for (Actor = 2; Actor <= 8; Actor++) {
        InitializeCoordinateQueue(&RouteCandidateQueues[Actor - 2]);
        InitializeCoordinateQueue(&FootprintRouteQueues[Actor - 2]);
    }
    LoadActorBuildingRules();
    for (RuleIndex = 0; RuleIndex <= 10; RuleIndex++) {
        /* a bucket: one rule's matching building kinds behind their count */
        ChoiceCount = 0;
        for (BuildingKind = 0; BuildingKind <= 126; BuildingKind++) {
            if (MatchesBuildingChoiceRule(BuildingKind, RuleIndex) &&
                PlacementRules[BuildingKind].BuildChoiceExclusionCode == 0) {
                ChoiceCount++;
                BuildingChoiceBuckets[RuleIndex][ChoiceCount] = BuildingKind;
            }
        }
        BuildingChoiceBuckets[RuleIndex][0] = ChoiceCount;
    }
    ResetActorBuildStates();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00153a6c */
#define FREE_POINTER(P, Size) FreeMem((P), Size)
void ReleaseBuildState(void)
{
    uint8_t Actor;
    for (Actor = 2; Actor <= 8; Actor++) {
        ReleaseCoordinateQueue(&RouteCandidateQueues[Actor - 2]);
        ReleaseCoordinateQueue(&FootprintRouteQueues[Actor - 2]);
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
    FREE_POINTER(BuildingChoiceBuckets, 0x215);
}
#endif
