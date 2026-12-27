/* SOUND.PAS: C routines. */
#include "rtl.h"
#include "win16.h"
#include "data.h"
#include "ui/finance_menu.h"
#include "game/world_objects.h"
#include "game/accounting.h"
#include "game/animation.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "render/map_render.h"
#include "ui/main_window.h"
#include "ui/news_tv.h"
#include "ui/game_over.h"
#include "ui/overview_map.h"
#include "game/map_queries.h"
#include "game/sound.h"
#include "game/construction.h"
#include "ui/build_menu.h"

#define SABOTAGE_EVENT_SLOTS 5
#define BUILDING_EVENT_SLOTS 3
#define SABOTAGE_BUILDING(Delay)                                                                                       \
    {                                                                                                                  \
        if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[X][Y])) {                                          \
            NormalizeMapPoint(MAKE_LONG(X, Y), &Coord);                                                                \
            ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, Delay);                                            \
        } else                                                                                                         \
            ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);                                                           \
    }
#define COMPENSATE_HALF_PRICE(X, Y)                                                                                    \
    EventCompensationAmount = (EventCompensationAmount + BuildingPrices[StructureTileKindMap[X][Y]].BasePrice / 2)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140002 */
uint8_t NEAR PackedMapPositionsEqual(int32_t FirstPosition, int32_t SecondPosition)
{
    return LOW_WORD(FirstPosition) == LOW_WORD(SecondPosition) && HIGH_WORD(FirstPosition) == HIGH_WORD(SecondPosition);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140026 */
#define LAST_FOOTPRINT_X (Footprints[Kind].Width + OriginX - 1)
#define LAST_FOOTPRINT_Y (Footprints[Kind].Height + OriginY - 1)
void NEAR ReplaceBuildingFootprintKind(uint16_t OriginY, uint16_t OriginX, uint8_t Kind)
{
    TAccountingCategoryNode *Node;
    uint8_t TileX, TileY;
    const TRegionState *Region;
    int ActorIndex;
    switch (Kind) {
        case 111: {
            int LastActor;
            LastActor = ActorSlotHighWater;
            for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= LastActor; ActorIndex++) {
                switch (Slots[ActorIndex].Kind) {
                    case 77 ... 80:
                        RemoveActorSlot(ActorIndex);
                        break;
                }
            }

        } break;
        case 122:
        case 121: {
            int LastActor;
            LastActor = ActorSlotHighWater;
            for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= LastActor; ActorIndex++) {
                switch (Slots[ActorIndex].Kind) {
                    case 65:
                        RemoveActorSlot(ActorIndex);
                        break;
                }
            }

        } break;
    }
    Node = (TAccountingCategoryNode *)FindClassifiedNodeAtPoint(OriginY, OriginX);
    {
        uint8_t LastX, LastY;
        LastX = LAST_FOOTPRINT_X;
        for (TileX = OriginX; TileX <= LastX; TileX++) {
            LastY = LAST_FOOTPRINT_Y;
            for (TileY = OriginY; TileY <= LastY; TileY++) {
                StructureTileKindMap[TileX][TileY] = Kind;
            }
        }
    }
    Node->Kind = Kind;
    if (IN_SET(StockInitializedBuildingKinds, Kind)) {
        TAccountingCategoryNode *With; /* with Node^ */
        With = Node;
        Region = FindRegionById(GetRegionIdAtCell(With->TileX, With->TileY));
        With->AllocatedQuantity = MinInt32(PlacementRules[With->Kind].Capacity, Region->Boards[1].Total);
        With->CapacityPercent = With->AllocatedQuantity * 100 / PlacementRules[With->Kind].Capacity;
    } else if (IN_SET(ResetAmountBuildingKinds, Kind)) {
        Node->AllocatedQuantity = 0;
        Node->CapacityPercent = 0;
    }
    RedrawMapRect(OriginX, OriginY, LAST_FOOTPRINT_X, LAST_FOOTPRINT_Y);
    RefreshOverviewChangedArea(OriginX, OriginY, LAST_FOOTPRINT_X, LAST_FOOTPRINT_Y, OverviewMapFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001402ad */
void QueueBuildingSpecialEvent(int32_t Position, uint8_t BuildingKind)
{
    int EventIndex;
    uint8_t Queued;
    EventIndex = 1;
    Queued = 0;
    while (EventIndex <= 3 && Queued == 0) {
        TBuildingEventSlot *With; /* with BuildingEvents^[EventIndex] */
        With = &BuildingEvents[EventIndex - 1];
        if (With->Used == 0) {
            Queued = 1;
            With->Location = Position;
            With->Used = 1;
            switch (BuildingKind) {
                case 111:
                    With->Kind = 0;
                    With->Delay = 60;
                    break;
                case 113:
                case 114:
                case 115:
                case 116:
                    With->Kind = 1;
                    With->Delay = 60;
                    break;
                case 121:
                case 122:
                    With->Kind = 2;
                    With->Delay = 30;
                    break;
            }
        }
        EventIndex++;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140346 */
void ReplaceActorOwnershipGridValue(uint8_t OldOwner, uint8_t NewOwner)
{
    uint8_t TileX, TileY;
    for (TileX = 0; TileX <= 250; TileX++) {
        for (TileY = 0; TileY <= 250; TileY++) {
            if (TileOwnerIdMap[TileX][TileY] == OldOwner)
                TileOwnerIdMap[TileX][TileY] = NewOwner;
        }
    }
    RedrawMainMap(MainScreenFormPtr);
    RefreshOverviewChangedArea(1, 1, 249, 249, OverviewMapFormPtr);
}
#endif

#define TILE_KIND StructureTileKindMap[LOW_WORD(Position)][HIGH_WORD(Position)]
#define LAST_X(Kind) (Footprints[Kind].Width + LOW_WORD(Position) - 1)
#define LAST_Y(Kind) (Footprints[Kind].Height + HIGH_WORD(Position) - 1)

#ifdef SPLICE
/* ADDRESS: MAIN 0x001403ca */
/* WITH CALL */
void SetBuildingFootprintOwner(int32_t Position, uint8_t Actor)
{
    uint8_t TileX, TileY;
    if (TILE_KIND == CONSTRUCTION_SITE_TILE_KIND) {
        const TPlacementNode *With; /* with FindPlacementContainingPoint()^ */
        uint8_t LastX, LastY;
        With = FindPlacementContainingPoint(HIGH_WORD(Position), LOW_WORD(Position));
        LastX = LAST_X(With->Kind);
        for (TileX = LOW_WORD(Position); TileX <= LastX; TileX++) {
            LastY = LAST_Y(With->Kind);
            for (TileY = HIGH_WORD(Position); TileY <= LastY; TileY++) {
                TileOwnerIdMap[TileX][TileY] = Actor;
            }
        }
        RedrawMapRect(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(With->Kind), LAST_Y(With->Kind));
        RefreshOverviewChangedArea(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(With->Kind), LAST_Y(With->Kind),
                                   OverviewMapFormPtr);
    } else if (TILE_KIND != 255) {
        uint8_t LastX, LastY;
        LastX = LAST_X(TILE_KIND);
        for (TileX = LOW_WORD(Position); TileX <= LastX; TileX++) {
            LastY = LAST_Y(TILE_KIND);
            for (TileY = HIGH_WORD(Position); TileY <= LastY; TileY++) {
                TileOwnerIdMap[TileX][TileY] = Actor;
            }
        }
        RedrawMapRect(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(TILE_KIND), LAST_Y(TILE_KIND));
        RefreshOverviewChangedArea(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(TILE_KIND), LAST_Y(TILE_KIND),
                                   OverviewMapFormPtr);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140691 */
void DispatchBuildingChoiceForActor(uint8_t BuildingKind, uint8_t Actor)
{
    switch (Actor) {
        case 0:
            AddBuildMenuChoice(BuildingKind, BuildMenuFormPtr);
            switch (BuildingKind) {
                case 96:
                case 100:
                case 104:
                    AddBuildingToMatchingChoices(BuildingKind);
                    AddBuildingToMatchingChoices(BuildingKind + 1);
                    AddBuildingToMatchingChoices(BuildingKind + 2);
                    AddBuildingToMatchingChoices(BuildingKind + 3);
                    break;
                case 44:
                case 46:
                case 48:
                case 50:
                    AddBuildingToMatchingChoices(BuildingKind);
                    AddBuildingToMatchingChoices(BuildingKind + 1);
                    break;
                default:
                    AddBuildingToMatchingChoices(BuildingKind);
                    break;
            }
            break;
        case 1:
            AddBuildMenuChoice(BuildingKind, BuildMenuFormPtr);
            break;
        case 2:
        case 3:
        case 4:
        case 5:
        case 6:
        case 7:
            AssignActorBuildingChoice(BuildingKind, Actor);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014074d */
#define IS_FLAT_WATER(Tile)                                                                                            \
    (ReadBoundedTerrainBaseKind((Tile).X, (Tile).Y) == WATER_TERRAIN &&                                                \
     ReadBoundedTerrainSlopeKind((Tile).X, (Tile).Y) == 16)
/* an oil spill on flat water two tiles off a beach, spread at random over the water around it */
void BeginOilSpill(TPoint *OutputPosition)
{
    int AttemptIndex, StepIndex;
    TPoint Tile, Next;
    for (AttemptIndex = 0; AttemptIndex <= 1000; AttemptIndex++) {
        Tile.X = Random(250);
        Tile.Y = Random(250);
        if (IS_FLAT_WATER(Tile) && (ReadBoundedTerrainBaseKind(Tile.X + 2, Tile.Y) == SAND_TERRAIN ||
                                    ReadBoundedTerrainBaseKind(Tile.X - 2, Tile.Y) == SAND_TERRAIN ||
                                    ReadBoundedTerrainBaseKind(Tile.X, Tile.Y + 2) == SAND_TERRAIN ||
                                    ReadBoundedTerrainBaseKind(Tile.X, Tile.Y - 2) == SAND_TERRAIN)) {
            AttemptIndex = 1000;
            for (StepIndex = 0; StepIndex <= 50; StepIndex++) {
                Next.X = (int32_t)Tile.X + Random(3) - 1;
                Next.Y = (int32_t)Tile.Y + Random(3) - 1;
                if (IS_FLAT_WATER(Next)) {
                    POINT_BITS(Tile) = POINT_BITS(Next);
                    if (HasAnyActorAtTile(Tile.Y, Tile.X) == 0) {
                        switch (Random(3)) {
                            case 0:
                                SpawnActorAtPosition(POINT_BITS(Tile), 43);
                                break;
                            case 1:
                                SpawnActorAtPosition(POINT_BITS(Tile), 44);
                                break;
                            case 2:
                                SpawnActorAtPosition(POINT_BITS(Tile), 45);
                                break;
                        }
                    }
                }
            }
        }
    }
    *(int32_t *)OutputPosition = POINT_BITS(Tile);
    POINT_BITS(OilSpillCenterX) = *(int32_t *)OutputPosition;
    EventCompensationEnabled = EndingFinanceColorState[FINANCE_AUTO_COMPENSATION_FLAG];
    EventCompensationAmount = ComputeActorPropertyValue(PLAYER) / 100;
    ScaleCoarseMapDiamondAndRedraw(OutputPosition->X, OutputPosition->Y, 50, 30, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140915 */
void FinishOilSpill(void)
{
    int ActorIndex, Last;
    ScaleCoarseMapDiamondAndRedraw(OilSpillCenterX, OilSpillCenterY, 50, 30, 1);
    if (EventCompensationEnabled != 0) {
        AdjustActorBalance(EventCompensationAmount, 1);
        AddFinanceAccountValue(0x6A, EventCompensationAmount, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
    Last = ActorSlotHighWater;
    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Last; ActorIndex++) {
        if (Slots[ActorIndex].Kind == 43 || Slots[ActorIndex].Kind == 44 || Slots[ActorIndex].Kind == 45) {
            RemoveActorSlot(ActorIndex);
            PrimaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] = 255;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001409ea */
void ClearActorOwnedMapObjects(uint8_t Actor)
{
    int TileY, TileX, ActorIndex;
    uint8_t SavedSoundEffectsEnabled;
    int Last;
    SavedSoundEffectsEnabled = GameFeatureFlags[FEATURE_SOUND_EFFECTS];
    GameFeatureFlags[FEATURE_SOUND_EFFECTS] = 0;
    for (TileX = 0; TileX <= 250; TileX++) {
        for (TileY = 0; TileY <= 250; TileY++) {
            if ((!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY]) ||
                 IN_RANGE(TerrainBaseKindMap[TileX][TileY], FIRST_ROAD_TERRAIN, LAST_RIVER_BRIDGE_TERRAIN)) &&
                TileOwnerIdMap[TileX][TileY] == Actor) {
                DemolishTileOrBuilding(MAKE_LONG(TileX, TileY), 0);
                if (PrimaryActorTileStateMap[TileX][TileY] != 255 || SecondaryActorTileStateMap[TileX][TileY] != 255) {
                    Last = ActorSlotHighWater;
                    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Last; ActorIndex++) {
                        if (Slots[ActorIndex].TileX == TileX && Slots[ActorIndex].TileY == TileY) {
                            RemoveActorSlot(ActorIndex);
                            PrimaryActorTileStateMap[TileX][TileY] = 255;
                            SecondaryActorTileStateMap[TileX][TileY] = 255;
                        }
                    }
                }
            }
        }
    }
    GameFeatureFlags[FEATURE_SOUND_EFFECTS] = SavedSoundEffectsEnabled;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140b49 */
void ApplyStormSurge(void)
{
    int TileY, TileX, ActorIndex, Last;
    EventCompensationEnabled = EndingFinanceColorState[FINANCE_AUTO_COMPENSATION_FLAG];
    EventCompensationAmount = 0;
    for (TileX = 0; TileX <= 250; TileX++) {
        for (TileY = 0; TileY <= 250; TileY++) {
            if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY])) {
                if (GetMinCellHeight(TileX, TileY) <= 1) {
                    if (TileOwnerIdMap[TileX][TileY] == 1)
                        COMPENSATE_HALF_PRICE(TileX, TileY);
                    DemolishTileOrBuilding(MAKE_LONG(TileX, TileY), 0);
                }
                if (GetMinCellHeight(TileX, TileY) <= 1 && (PrimaryActorTileStateMap[TileX][TileY] != 255 ||
                                                            SecondaryActorTileStateMap[TileX][TileY] != 255)) {
                    Last = ActorSlotHighWater;
                    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Last; ActorIndex++) {
                        if (Slots[ActorIndex].TileX == TileX && Slots[ActorIndex].TileY == TileY) {
                            RemoveActorSlot(ActorIndex);
                            PrimaryActorTileStateMap[TileX][TileY] = 255;
                            SecondaryActorTileStateMap[TileX][TileY] = 255;
                        }
                    }
                }
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140cce */
void CreditStormSurgeCompensation(void)
{
    if (EventCompensationEnabled != 0) {
        AdjustActorBalance(EventCompensationAmount, 1);
        AddFinanceAccountValue(0x6A, EventCompensationAmount, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140d09 */
void BeginEarthquake(void)
{
    EventCompensationAmount = 0;
    EventCompensationEnabled = EndingFinanceColorState[FINANCE_AUTO_COMPENSATION_FLAG];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140d1c */
void ApplyEarthquakeDamageBatch(void)
{
    uint16_t SampleIndex, TileY, TileX;
    for (SampleIndex = 1; SampleIndex <= 100; SampleIndex++) {
        TileX = Random(250);
        TileY = Random(250);
        if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY])) {
            if (TileOwnerIdMap[TileX][TileY] == 1)
                COMPENSATE_HALF_PRICE(TileX, TileY);
            ClearTileActorsAndSpawnDemolition(TileY, TileX);
            DemolishTileOrBuilding(MAKE_LONG(TileX, TileY), 0);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140ddc */
void CreditEarthquakeCompensation(void)
{
    if (EventCompensationEnabled != 0) {
        AdjustActorBalance(EventCompensationAmount, 1);
        AddFinanceAccountValue(0x6A, EventCompensationAmount, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140e17 */
void ShortenRunwaySoapCountdown(int32_t Location)
{
    int EventIndex;
    uint8_t Found;
    TPoint Origin;
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[LOW_WORD(Location)][HIGH_WORD(Location)]))
        NormalizeMapPoint(Location, &Origin);
    else
        POINT_BITS(Origin) = Location;
    EventIndex = 1;
    Found = 0;
    while (EventIndex <= SABOTAGE_EVENT_SLOTS && Found == 0) {
        if (PackedMapPositionsEqual(SabotageEvents[EventIndex - 1].Location, POINT_BITS(Origin)) &&
            SabotageEvents[EventIndex - 1].Kind == SABOTAGE_RUNWAY_SOAP)
            Found = 1;
        else
            EventIndex++;
    }
    if (Found)
        SabotageEvents[EventIndex - 1].Delay = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140ec8 */
uint8_t HasSabotageKindAtPosition(int32_t Location, uint8_t Kind)
{
    int EventIndex;
    uint8_t Found;
    TPoint Origin;
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[LOW_WORD(Location)][HIGH_WORD(Location)]))
        NormalizeMapPoint(Location, &Origin);
    else
        POINT_BITS(Origin) = Location;
    EventIndex = 1;
    Found = 0;
    while (EventIndex <= SABOTAGE_EVENT_SLOTS && Found == 0) {
        if (PackedMapPositionsEqual(SabotageEvents[EventIndex - 1].Location, POINT_BITS(Origin)) &&
            SabotageEvents[EventIndex - 1].Kind == Kind)
            Found = 1;
        EventIndex++;
    }
    return Found;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140f6c */
void AllocateSabotageAndBuildingEventBuffers(void)
{
    int EventIndex;
    SabotageEvents = GetMem(SABOTAGE_EVENT_SLOTS * sizeof(TSabotageEventSlot));
    BuildingEvents = GetMem(BUILDING_EVENT_SLOTS * sizeof(TBuildingEventSlot));
    FillChar(SabotageEvents, SABOTAGE_EVENT_SLOTS * sizeof(TSabotageEventSlot), 0);
    FillChar(BuildingEvents, BUILDING_EVENT_SLOTS * sizeof(TBuildingEventSlot), 0);
    for (EventIndex = 1; EventIndex <= SABOTAGE_EVENT_SLOTS; EventIndex++) {
        SabotageEvents[EventIndex - 1].Used = 0;
    }
    for (EventIndex = 1; EventIndex <= BUILDING_EVENT_SLOTS; EventIndex++) {
        BuildingEvents[EventIndex - 1].Used = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140fec */
void FreeSabotageBuffer(void)
{
    FreeMem(SabotageEventSlotsOffset, 0x32);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00141000 */
void NEAR ClearSabotageTargetAtTile(int Y, int X)
{
    int TileY, TileX;
    uint8_t Kind;
    int LastX, LastY;
    Kind = StructureTileKindMap[X][Y];
    ClearTileActorsAndSpawnDemolition(Y, X);
    DemolishTileOrBuilding(MAKE_LONG(X, Y), 0);
    ClearToolPreviewActorSlots(Y, X);
    if (!IN_SET(TerrainLikeStructureKinds, Kind)) {
        LastX = Footprints[Kind].Width + X - 1;
        for (TileX = X; TileX <= LastX; TileX++) {
            LastY = Footprints[Kind].Height + Y - 1;
            for (TileY = Y; TileY <= LastY; TileY++) {
                SpawnActorAtPosition(MAKE_LONG(TileX, TileY), 219);
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001410c6 */
void NEAR SpawnSurfChampionshipActors(int Y, int X)
{
    int TargetY, TargetX, AttemptIndex;
    for (AttemptIndex = 1; AttemptIndex <= 5; AttemptIndex++) {
        if (FindClearFlatWaterTileDistance(15, X, Y, X + 1, Y + 1, (uint16_t *)&TargetX, (uint16_t *)&TargetY) !=
            TILE_DISTANCE_NOT_FOUND) {
            switch (Random(2)) {
                case 0:
                    if (TrySpawnOriginLinkedActor(MAKE_LONG(X, Y), TargetY, TargetX, 32))
                        PrimaryActorTileStateMap[X][Y]++;
                    break;
                case 1:
                    if (TrySpawnOriginLinkedActor(MAKE_LONG(X, Y), TargetY, TargetX, 33))
                        PrimaryActorTileStateMap[X][Y]++;
                    break;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014117e */
#define EVENT_X LOW_INT(With->Location)
#define EVENT_Y HIGH_INT(With->Location)
#define EVENT_BUILDING StructureTileKindMap[EVENT_X][EVENT_Y]
#define EVENT_OWNER TileOwnerIdMap[EVENT_X][EVENT_Y]
#define RATING(Actor) ActorStatusPtr->Ratings[Actor - 1]
#define RAISE_OWNER_RATING(Points) RATING(EVENT_OWNER) = MinInt32(100, RATING(EVENT_OWNER) + (Points))
/* one step of every sabotage and building event under way */
void AdvanceSabotageAndBuildingEvents(void)
{
    int EventIndex;
    TPlacementNode *Node;
    for (EventIndex = 1; EventIndex <= SABOTAGE_EVENT_SLOTS; EventIndex++) {
        TSabotageEventSlot *With; /* with SabotageEvents^[EventIndex] */
        With = &SabotageEvents[EventIndex - 1];
        if (With->Used != 0) {
            switch ((int8_t)With->Kind) {
                case SABOTAGE_PIRANHAS:
                    switch (With->Delay) {
                        case 120:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 0);
                            break;
                        case 0:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 1);
                            break;
                    }
                    break;
                case SABOTAGE_SHARK_DIVER:
                    switch (With->Delay) {
                        case 119:
                            QueueNewsMessage(NEWS_KILLER_SHARKS_SIGHTED, With->InitiatingActor, 0, 0, 0, With->Location,
                                             0);
                            break;
                        case 118:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 10, 0);
                            break;
                        case 0:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 10, 1);
                            break;
                    }
                    break;
                case SABOTAGE_BOMB:
                    switch (With->Delay) {
                        case 9:
                            QueueNewsMessage(NEWS_GAS_EXPLOSION, With->InitiatingActor, With->TargetOwner, 0, 0,
                                             With->Location, 0);
                            break;
                    }
                    break;
                case SABOTAGE_STINK_BOMB:
                    switch (With->Delay) {
                        case 90:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 0);
                            break;
                        case 0:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 1);
                            break;
                    }
                    break;
                case SABOTAGE_RATS:
                    switch (With->Delay) {
                        case 90:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 0);
                            break;
                        case 0:
                            ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 1);
                            break;
                    }
                    break;
                case SABOTAGE_RUNWAY_SOAP:
                    switch (With->Delay) {
                        case 2:
                            With->Delay = 1;
                            break;
                        case 1:
                            QueueNewsMessage(NEWS_PLANE_CRASH, With->InitiatingActor, 0, 0, 0, With->Location, 0);
                            break;
                    }
                    break;
                case SABOTAGE_CONSTRUCTION_DELAY:
                    switch (With->Delay) {
                        case 10:
                            if (EVENT_BUILDING == CONSTRUCTION_SITE) {
                                TPlacementNode *WithNode; /* with Node^ */
                                Node = FindPlacementContainingPoint(EVENT_Y, EVENT_X);
                                WithNode = Node;
                                WithNode->TicksRemaining =
                                    PlacementRules[WithNode->Kind].InitialCountdown + WithNode->TicksRemaining;
                            } else
                                With->Delay = 0;
                            break;
                    }
                    break;
                case SABOTAGE_SMEAR_CAMPAIGN:
                    switch (With->Delay) {
                        case 10:
                            RATING(With->TargetOwner) = MaxInt32(0, RATING(With->TargetOwner) - 50);
                            break;
                    }
                    break;
            }
            if (With->Delay <= 0)
                With->Used = 0;
            else
                With->Delay--;
        }
    }
    for (EventIndex = 1; EventIndex <= 3; EventIndex++) {
        TBuildingEventSlot *With; /* with BuildingEvents^[EventIndex] */
        With = &BuildingEvents[EventIndex - 1];
        if (With->Used != 0) {
            switch (With->Kind) {
                case 0:
                    /* a tennis event */
                    switch (EVENT_BUILDING) {
                        case 111:
                        case 112:
                            switch (With->Delay) {
                                case 55:
                                    ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, 112);
                                    break;
                                case 54:
                                    ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 0);
                                    break;
                                case 53:
                                    RAISE_OWNER_RATING(50);
                                    break;
                                case 52:
                                    QueueNewsMessage(NEWS_TENNIS_EVENT_CROWDS, EVENT_OWNER, 0, 0, 0, With->Location, 1);
                                    break;
                                case 2:
                                    ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 1);
                                    break;
                                case 1:
                                    ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, 111);
                                    break;
                            }
                            break;
                    }
                    break;
                case 1:
                    /* a surf championship */
                    switch (EVENT_BUILDING) {
                        case 113 ... 120:
                            switch (With->Delay) {
                                case 56:
                                    ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, EVENT_BUILDING + 4);
                                    break;
                                case 55:
                                    ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 0);
                                    break;
                                case 54:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 53:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 52:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 51:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 50:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 49:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 43:
                                    RAISE_OWNER_RATING(50);
                                    break;
                                case 42:
                                    QueueNewsMessage(NEWS_SURF_CHAMPIONSHIP_RUNNING, EVENT_OWNER, 0, 0, 0,
                                                     With->Location, 1);
                                    break;
                                case 36:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 30:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 20:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 10:
                                    SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                                    break;
                                case 3:
                                    ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 1);
                                    break;
                                case 2:
                                    RemoveOriginLinkedActors(EVENT_Y, EVENT_X);
                                    break;
                                case 1:
                                    ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, EVENT_BUILDING - 4);
                                    break;
                            }
                            break;
                    }
                    break;
                case 2:
                    /* a Miss Holiday contest */
                    switch (EVENT_BUILDING) {
                        case 121 ... 124:
                            switch (With->Delay) {
                                case 25:
                                    ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, EVENT_BUILDING + 2);
                                    break;
                                case 24:
                                    ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 0);
                                    break;
                                case 23:
                                    RAISE_OWNER_RATING(30);
                                    break;
                                case 20:
                                    QueueNewsMessage(NEWS_MISS_HOLIDAY_CONTEST_RUNNING, EVENT_OWNER, 0, 0, 0,
                                                     With->Location, 1);
                                    break;
                                case 2:
                                    ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 1);
                                    break;
                                case 1:
                                    ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, EVENT_BUILDING - 2);
                                    break;
                            }
                            break;
                    }
                    break;
            }
            if (With->Delay <= 0)
                With->Used = 0;
            else
                With->Delay--;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001419d2 */
#define REPORT_SABOTAGE(News) QueueNewsMessage(News, Actor, TileOwnerIdMap[X][Y], 0, 0, MAKE_LONG(X, Y), 0)
void NEAR ApplySuccessfulSabotageEffects(uint8_t Actor, int8_t Kind, int Y, int X)
{
    switch (Kind) {
        case SABOTAGE_PIRANHAS:
            REPORT_SABOTAGE(NEWS_POOL_ACCIDENTS);
            break;
        case SABOTAGE_SHARK_DIVER:
            SpawnActorAtPosition(MAKE_LONG(X, Y), SHARK_ACTOR);
            break;
        case SABOTAGE_BOMB:
            ClearSabotageTargetAtTile(Y, X);
            break;
        case SABOTAGE_STINK_BOMB:
            REPORT_SABOTAGE(NEWS_STENCH_ATTACK);
            break;
        case SABOTAGE_RATS:
            REPORT_SABOTAGE(NEWS_RAT_PLAGUE);
            break;
        case SABOTAGE_RUNWAY_SOAP:
            break;
        case SABOTAGE_CONSTRUCTION_DELAY:
            REPORT_SABOTAGE(NEWS_CONSTRUCTION_STRIKE);
            break;
        case SABOTAGE_SMEAR_CAMPAIGN:
            REPORT_SABOTAGE(NEWS_RESORT_OWNER_CRITICIZED);
            break;
        case SABOTAGE_ROAD:
            ClearSabotageTargetAtTile(Y, X);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00141b31 */
void NEAR ApplyDetectedSabotagePenalty(uint8_t Actor, int8_t Kind, int Y, int X)
{
    RATING(Actor) = MaxInt32(0, RATING(Actor) - 50);
    switch (Kind) {
        case SABOTAGE_PIRANHAS:
            REPORT_SABOTAGE(NEWS_PIRANHA_SABOTAGE_THWARTED);
            break;
        case SABOTAGE_SHARK_DIVER:
            REPORT_SABOTAGE(NEWS_HOTELIER_BEHIND_SABOTAGE);
            break;
        case SABOTAGE_BOMB:
            REPORT_SABOTAGE(NEWS_BOMB_ATTACK_THWARTED);
            break;
        case SABOTAGE_STINK_BOMB:
            REPORT_SABOTAGE(NEWS_STINK_BOMBS_SOLVED);
            break;
        case SABOTAGE_RATS:
            REPORT_SABOTAGE(NEWS_SABOTEUR_ARRESTED);
            break;
        case SABOTAGE_RUNWAY_SOAP:
            REPORT_SABOTAGE(NEWS_RUNWAY_SOAP_REMOVED);
            break;
        case SABOTAGE_CONSTRUCTION_DELAY:
            REPORT_SABOTAGE(NEWS_BRIBERY_UNCOVERED);
            break;
        case SABOTAGE_SMEAR_CAMPAIGN:
            REPORT_SABOTAGE(NEWS_HOTELIER_SUSPECTED);
            break;
        case SABOTAGE_ROAD:
            REPORT_SABOTAGE(NEWS_ROAD_SABOTAGE_THWARTED);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00141d5e */
void NEAR ChargeAndAttemptSabotage(uint8_t Actor, int8_t Kind, int Y, int X, uint16_t Delay)
{
    int EventIndex;
    uint8_t Queued;
    AdjustActorBalance(-SabotageActionTable[Kind].Cost, Actor);
    if (Actor == 1) {
        AddFinanceAccountValue(0x6A, -SabotageActionTable[Kind].Cost, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
        SpawnFloatingValueIndicator(MAKE_LONG(X, Y), SabotageActionTable[Kind].Cost);
    }
    if (Random(100) < 30) {
        if (Random(100) < 50)
            QueueNewsMessage(NEWS_SABOTEUR_LEFT_ISLAND, Actor, TileOwnerIdMap[X][Y], 0, 0, MAKE_LONG(X, Y), 0);
        else
            ApplyDetectedSabotagePenalty(Actor, Kind, Y, X);
    } else {
        EventIndex = 1;
        Queued = 0;
        while (EventIndex <= 5 && Queued == 0) {
            if (SabotageEvents[EventIndex - 1].Used == 0) {
                Queued = 1;
                SabotageEvents[EventIndex - 1].InitiatingActor = Actor;
                SabotageEvents[EventIndex - 1].TargetOwner = TileOwnerIdMap[X][Y];
                SabotageEvents[EventIndex - 1].Kind = Kind;
                SabotageEvents[EventIndex - 1].Location = MAKE_LONG(X, Y);
                SabotageEvents[EventIndex - 1].Delay = Delay;
                SabotageEvents[EventIndex - 1].Used = 1;
            }
            EventIndex++;
        }
        if (Queued == 0)
            QueueNewsMessage(NEWS_SABOTEUR_LEFT_ISLAND, Actor, TileOwnerIdMap[X][Y], 0, 0, MAKE_LONG(X, Y), 0);
        else
            ApplySuccessfulSabotageEffects(Actor, Kind, Y, X);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00141f65 */
void RequestSabotageAtTile(uint8_t Actor, int8_t Kind, int Y, int X)
{
    int AllowedKindIndex;
    TPoint Coord;
    if (IsValidPackedMapPoint(MAKE_LONG(X, Y)) == 0)
        ShowStatusMessage(STATUS_OUTSIDE_MAP);
    else if (TileOwnerIdMap[X][Y] == Actor)
        ShowStatusMessage(STATUS_ALREADY_YOURS);
    else if (Actor == 1 && SabotageActionTable[Kind].Cost > GetActorBalance(Actor))
        ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
    else
        switch (Kind) {
            case 0: /* piranhas */
                if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[X][Y])) {
                    AllowedKindIndex = 0;
                    while (AllowedKindIndex <= 5) {
                        if (StructureTileKindMap[X][Y] ==
                            SabotageActionTable[Kind].AllowedBuildingKinds[AllowedKindIndex]) {
                            AllowedKindIndex = 5;
                            NormalizeMapPoint(MAKE_LONG(X, Y), &Coord);
                            ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 120);
                        }
                        AllowedKindIndex++;
                    }
                    if (AllowedKindIndex == 5) /* never: the loop ends with 6 */
                        ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                } else
                    ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                break;
            case 3: /* shark diver */
                if (TerrainSlopeKindMap[X][Y] == 16 && TerrainBaseKindMap[X][Y] == WATER_TERRAIN)
                    ChargeAndAttemptSabotage(Actor, Kind, Y, X, 120);
                else
                    ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                break;
            case 1: /* bomb */
                SABOTAGE_BUILDING(10);
                break;
            case 2: /* stink bomb */
                SABOTAGE_BUILDING(90);
                break;
            case 4: /* rats */
                SABOTAGE_BUILDING(90);
                break;
            case SABOTAGE_RUNWAY_SOAP:
                if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[X][Y])) {
                    if (PlacementRules[StructureTileKindMap[X][Y]].ClassID == 9) {
                        NormalizeMapPoint(MAKE_LONG(X, Y), &Coord);
                        ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
                    } else
                        ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                } else
                    ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                break;
            case 6: /* construction delay */
                if (StructureTileKindMap[X][Y] == CONSTRUCTION_SITE_TILE_KIND)
                    ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10);
                else
                    ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                break;
            case 7: /* smear campaign */
                if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[X][Y]))
                    ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10);
                else
                    ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                break;
            case 8: /* road */
                if (TerrainBaseKindMap[X][Y] >= FIRST_ROAD_TERRAIN &&
                    TerrainBaseKindMap[X][Y] <= LAST_RIVER_BRIDGE_TERRAIN)
                    ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10);
                else
                    ShowStatusMessage(STATUS_SABOTAGE_NOT_POSSIBLE);
                break;
        }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014232f */
void WriteSabotageAndBuildingEventState(void *StateFile)
{
    uint8_t Padding[350];
    BlockWrite(StateFile, SabotageEvents, SABOTAGE_EVENT_SLOTS * sizeof(TSabotageEventSlot), 0);
    FillChar(Padding, sizeof(Padding), 0);
    BlockWrite(StateFile, Padding, sizeof(Padding), 0);
    BlockWrite(StateFile, &EventCompensationAmount, 4, 0);
    BlockWrite(StateFile, &EventCompensationEnabled, 1, 0);
    BlockWrite(StateFile, &OilSpillCenterX, 4, 0); /* and OilSpillCenterY */
    BlockWrite(StateFile, BuildingEvents, BUILDING_EVENT_SLOTS * sizeof(TBuildingEventSlot), 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001423c9 */
void ReadSabotageAndBuildingEventState(void *StateFile)
{
    uint8_t Padding[350];
    BlockRead(StateFile, SabotageEvents, SABOTAGE_EVENT_SLOTS * sizeof(TSabotageEventSlot), 0);
    BlockRead(StateFile, Padding, sizeof(Padding), 0);
    BlockRead(StateFile, &EventCompensationAmount, 4, 0);
    BlockRead(StateFile, &EventCompensationEnabled, 1, 0);
    BlockRead(StateFile, &OilSpillCenterX, 4, 0); /* and OilSpillCenterY */
    BlockRead(StateFile, BuildingEvents, BUILDING_EVENT_SLOTS * sizeof(TBuildingEventSlot), 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142453 */
void SetWaveOutputVolume(int32_t Volume)
{
    uint16_t WaveResult;
    if (GameFeatureFlags_L0002[0] != 0) {
        WaveEffectsVolume = Volume;
        StereoVolume = WaveEffectsVolume * VOLUME_STEP + WaveEffectsVolume * VOLUME_STEP * RIGHT_CHANNEL;
        WaveResult = waveOutSetVolume(0, StereoVolume);
        (void)WaveResult;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001424bc */
/* FRAME 6 */
void ApplyNewsVolume(uint16_t UnusedFirstWord, uint16_t UnusedSecondWord)
{
    uint16_t WaveResult;
    if (GameFeatureFlags_L0002[0] != 0) {
        StereoVolume = NewsVolume * VOLUME_STEP + NewsVolume * VOLUME_STEP * RIGHT_CHANNEL;
        WaveResult = waveOutSetVolume(0, StereoVolume);
        (void)WaveResult;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142518 */
void DeactivateWaveMixer(void)
{
    if (GameFeatureFlags[FEATURE_WAVE_AUDIO_AVAILABLE] != 0 && WaveMixerActive != 0) {
        WaveMixFlushChannel(WaveMixSession, 0, 1);
        WaveMixerActive = WaveMixActivate(WaveMixSession, 0) != 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014254f */
void ActivateWaveMixer(void)
{
    if (GameFeatureFlags[FEATURE_WAVE_AUDIO_AVAILABLE] != 0 && WaveMixerActive == 0)
        WaveMixerActive = WaveMixActivate(WaveMixSession, 1) == 0;
}
#endif

#ifdef SPLICE /* {$IFNDEF ENGLISH} in SOUND.PAS */
/* ADDRESS: MAIN 0x00143145 */
void SoundWriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x0014314c */
void SoundReadStateHook(void *StateFile)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142577 */
void ShutdownWaveMixer(void)
{
    int WaveIndex;
    if (GameFeatureFlags[FEATURE_WAVE_AUDIO_AVAILABLE] != 0) {
        SetWaveOutputVolume(SavedOutputVolume);
        if (WaveMixSession == 0)
            return;
        WaveMixCloseChannel(WaveMixSession, 0, WAVE_MIX_ALL);
        for (WaveIndex = 1; WaveIndex <= SOUND_EFFECT_COUNT; WaveIndex++) {
            if (WaveHandles[WaveIndex] != 0)
                WaveMixFreeWave(WaveMixSession, WaveHandles[WaveIndex]);
        }
        WaveMixCloseSession(WaveMixSession);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142824 */
#define EFFECT_PATH(Directory, FileName)                                                                               \
    PStrLoad(Temp, Directory);                                                                                         \
    PStrCat(Temp, FileName);                                                                                           \
    PStrStore(Temp, FilePath, 255)
/* the wave file of a sound effect, 1..42 */
/* STRING RESULT */
void NEAR GetSoundEffectFilePath(uint8_t *Result, uint8_t WaveIndex)
{
    uint8_t FilePath[256], Temp[256];
    switch (WaveIndex) {
        case SOUND_WHALE:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("waal.wav"));
            break;
        case SOUND_CHIKLI:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("chikli8b.wav"));
            break;
        case SOUND_HORN:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("hupe.wav"));
            break;
        case SOUND_HORN3:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("hupe3.wav"));
            break;
        case SOUND_DEMOLITION:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("abris18b.wav"));
            break;
        case SOUND_ELECTRICITY:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("elektriz.wav"));
            break;
        case SOUND_LION:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("loewe8b.wav"));
            break;
        case SOUND_BUTTON_HIGH:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("butthi8b.wav"));
            break;
        case SOUND_BUTTON_MID:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("buttmi8b.wav"));
            break;
        case SOUND_BUTTON_LOW:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("buttlo8b.wav"));
            break;
        case SOUND_CLICK_CLACK:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("clicla8b.wav"));
            break;
        case SOUND_DUCK:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("duck8b.wav"));
            break;
        case SOUND_WINDOW_OPEN:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("auf8b.wav"));
            break;
        case SOUND_WINDOW_CLOSE:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("zu8b.wav"));
            break;
        case SOUND_BICYCLE:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("bike38b.wav"));
            break;
        case SOUND_SURF:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("brandung.wav"));
            break;
        case SOUND_ROAD_BUILD:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("strasb8b.wav"));
            break;
        case SOUND_BRAKES:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("brems8b.wav"));
            break;
        case SOUND_HAMMER:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("hammer.wav"));
            break;
        case SOUND_AUCTION_GAVEL:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("aukha8b.wav"));
            break;
        case SOUND_CRASH:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("crashku1.wav"));
            break;
        case SOUND_EXPLOSION1:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("exploku1.wav"));
            break;
        case SOUND_EXPLOSION2:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("exploku2.wav"));
            break;
        case SOUND_PLANE_TAKEOFF:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("fliegst2.wav"));
            break;
        case SOUND_ELEPHANT:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("elefant.wav"));
            break;
        case SOUND_AUCTION_GOING_ONCE:
            EFFECT_PATH(SpeechDirectory, CODE_TEXT("zum1.wav"));
            break;
        case SOUND_AUCTION_GOING_TWICE:
            EFFECT_PATH(SpeechDirectory, CODE_TEXT("zum2.wav"));
            break;
        case SOUND_AUCTION_SOLD:
            EFFECT_PATH(SpeechDirectory, CODE_TEXT("zum3.wav"));
            break;
        case SOUND_HELICOPTER:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("hublop8b.wav"));
            break;
        case SOUND_SEWAGE_PLANT:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("klaerku.wav"));
            break;
        case SOUND_KLONG:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("klonga8b.wav"));
            break;
        case SOUND_CRANE:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("kranku.wav"));
            break;
        case SOUND_CIRCULAR_SAW:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("kreisse.wav"));
            break;
        case SOUND_SEAGULL:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("moew2.wav"));
            break;
        case SOUND_FOGHORN:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("nebel48b.wav"));
            break;
        case SOUND_NEWS:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("newskurz.wav"));
            break;
        case SOUND_PAYMENT:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("payedit2.wav"));
            break;
        case SOUND_JACKHAMMER:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("pressl.wav"));
            break;
        case SOUND_SAW:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("saege.wav"));
            break;
        case SOUND_GOLF_PUTT:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("putt.wav"));
            break;
        case SOUND_GOLF_HOLE_IN_ONE:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("hole-in.wav"));
            break;
        case SOUND_DISCO:
            EFFECT_PATH(SoundDirectory, CODE_TEXT("disco.wav"));
            break;
    }
    PStrStore(FilePath, Result, 255);
}
#undef EFFECT_PATH
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142f5e */
void InitializeWaveMixer(void)
{
    TWaveMixInfo Info;
    TWaveMixConfig Config;
    uint16_t Error, WaveIndex;
    uint8_t Unused[514];
    uint16_t WaveResult;
    char FileName[102];
    uint8_t Temp[256];
    (void)Unused;
    if (GameFeatureFlags[FEATURE_WAVE_AUDIO_AVAILABLE] != 0) {
        WaveResult = waveOutGetVolume(0, &StereoVolume);
        (void)WaveResult;
        WaveEffectsVolume = LONG_LOW_WORD(StereoVolume) / VOLUME_STEP;
        NewsVolume = WaveEffectsVolume;
        SavedOutputVolume = WaveEffectsVolume;
        MidiVolumePercent = WaveEffectsVolume;
        FillChar(&WaveHandles[1], SOUND_EFFECT_COUNT * sizeof(int32_t), 0);
        WaveMixSession = 0;
        Info.Size = sizeof(TWaveMixInfo);
        if (WaveMixGetInfo(&Info) != 0)
            MessageBeep(0xFFFF);
        Config.Size = sizeof(TWaveMixConfig);
        Config.Flags = WAVE_MIX_CONFIG_CHANNELS;
        Config.Channels = 1;
        WaveMixSession = WaveMixConfigureInit(&Config);
        for (WaveIndex = 1; WaveIndex <= SOUND_EFFECT_COUNT; WaveIndex++) {
            StrPCopy(FileName, (GetSoundEffectFilePath(Temp, WaveIndex), Temp));
            WaveHandles[WaveIndex] = WaveMixOpenWave(WaveMixSession, FileName, 0, WAVE_MIX_FILE);
            SoundLoadedFlags[WaveIndex] = WaveHandles[WaveIndex] != 0;
            SoundReplayCountdowns[WaveIndex - 1] = 0;
        }
        Error = WaveMixOpenChannel(WaveMixSession, 0, WAVE_MIX_ALL);
        if (Error != 0) {
            MessageBeep(0xFFFF);
            MessageBeep(0xFFFF);
        }
        WaveMixerActive = 0;
        ActivateWaveMixer();
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001430b6 */
void PlaySoundEffect(uint16_t EffectIndex)
{
    TWaveMixPlayParams Playback;
    if (GameFeatureFlags[FEATURE_WAVE_AUDIO_AVAILABLE] != 0 && GameFeatureFlags[FEATURE_SOUND_EFFECTS] != 0) {
        if (EffectIndex == SOUND_EFFECT_3_ALIAS)
            EffectIndex = SOUND_HORN;
        if (EffectIndex == SOUND_EFFECT_2_ALIAS)
            EffectIndex = SOUND_CHIKLI;
        if (SoundReplayCountdowns[EffectIndex - 1] == 0) {
            Playback.Size = sizeof(TWaveMixPlayParams);
            Playback.MixSession = WaveMixSession;
            Playback.NotifyWindow = 0;
            Playback.Flags = WAVE_MIX_USE_LRU_CHANNEL;
            Playback.Loops = 0;
            Playback.Channel = 0;
            Playback.Wave = WaveHandles[EffectIndex];
            WaveMixPlay(&Playback);
            SoundReplayCountdowns[EffectIndex - 1] = SoundReplayDelays[EffectIndex];
        }
    }
}
#endif
