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
    EventCompensationAmount =                                                                                          \
        LONG_SUM(LONG_QUOTIENT(2, BuildingPrices[StructureTileKindMap[X][Y]].BasePrice), EventCompensationAmount)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140002 */
uint8_t NEAR PackedMapPositionsEqual(int32_t FirstPosition, int32_t SecondPosition)
{
    uint8_t Result;
    if (LOW_WORD(FirstPosition) != LOW_WORD(SecondPosition) || HIGH_WORD(FirstPosition) != HIGH_WORD(SecondPosition))
        _AL = 0;
    else
        _AL = 1;
    Result = _AL;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140026 */
#define LAST_FOOTPRINT_X (Footprints[Kind].Width + OriginX - 1)
#define LAST_FOOTPRINT_Y (Footprints[Kind].Height + OriginY - 1)
#define REMOVE_ACTORS(IsRemoved)                                                                                       \
    LastActor = ActorSlotHighWater;                                                                                    \
    ActorIndex = ACTOR_SLOT_HIGH_WATER_START;                                                                          \
    if (ActorIndex <= LastActor) {                                                                                     \
        for (;; ActorIndex++) {                                                                                        \
            _AL = Slots[ActorIndex].Kind;                                                                              \
            if (IsRemoved)                                                                                             \
                RemoveActorSlot(ActorIndex);                                                                           \
            if (ActorIndex == LastActor)                                                                               \
                break;                                                                                                 \
        }                                                                                                              \
    }
/* FRAME 16 */
/* IF CHAIN */
void NEAR ReplaceBuildingFootprintKind(uint16_t OriginY, uint16_t OriginX, uint8_t Kind)
{
    TAccountingCategoryNode *Node;
    uint8_t TileX, TileY;
    const TRegionState *Region;
    int ActorIndex;
    _AL = Kind;
    if (_AL == 111) {
        int LastActor;
        REMOVE_ACTORS(_AL >= 77 && _AL <= 80)
    } else if (_AL == 122 || _AL == 121) {
        int LastActor;
        REMOVE_ACTORS(_AL == 65)
    }
    Node = (TAccountingCategoryNode *)FindClassifiedNodeAtPoint(OriginY, OriginX);
    {
        uint8_t LastX, LastY;
        _AX = LAST_FOOTPRINT_X;
        LastX = _AL;
        TileX = OriginX;
        if (TileX <= LastX) {
            for (;; TileX++) {
                _AX = LAST_FOOTPRINT_Y;
                LastY = _AL;
                TileY = OriginY;
                if (TileY <= LastY) {
                    for (;; TileY++) {
                        _CL = Kind;
                        MAP_CELL(StructureTileKindMap, TileX, TileY) = _CL;
                        if (TileY == LastY)
                            break;
                    }
                }
                if (TileX == LastX)
                    break;
            }
        }
    }
    Node->Kind = Kind;
    if (IN_SET(StockInitializedBuildingKinds, Kind)) {
        TAccountingCategoryNode *With; /* with Node^ */
        With = Node;
        Region = FindRegionById(GetRegionIdAtCell(With->TileX, With->TileY));
        With->AllocatedQuantity = MinInt32((int32_t)PlacementRules[With->Kind].Capacity, Region->Boards[1].Total);
        With->CapacityPercent =
            LONG_QUOTIENT((int32_t)PlacementRules[With->Kind].Capacity, With->AllocatedQuantity * 100);
    } else if (IN_SET(ResetAmountBuildingKinds, Kind)) {
        Node->AllocatedQuantity = 0;
        Node->CapacityPercent = 0;
    }
    RedrawMapRect(OriginX, OriginY, LAST_FOOTPRINT_X, LAST_FOOTPRINT_Y);
    RefreshOverviewChangedArea(OriginX, OriginY, LAST_FOOTPRINT_X, LAST_FOOTPRINT_Y, OverviewMapFormPtr);
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001402ad */
/* FRAME 8 */
void QueueBuildingSpecialEvent(int32_t Position, uint8_t BuildingKind)
{
    int EventIndex;
    uint8_t Queued;
    EventIndex = 1;
    Queued = 0;
    for (;;) {
        TBuildingEventSlot *With; /* with BuildingEvents^[EventIndex] */
        if (EventIndex > 3 || Queued != 0)
            break;
        With = &(BuildingEvents - 1)[EventIndex];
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
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140346 */
/* FRAME 2 */
void ReplaceActorOwnershipGridValue(uint8_t OldOwner, uint8_t NewOwner)
{
    uint8_t TileX, TileY;
    for (TileX = 0;; TileX++) {
        for (TileY = 0;; TileY++) {
            if (TileOwnerIdMap[TileX][TileY] == OldOwner)
                TileOwnerIdMap[TileX][TileY] = NewOwner;
            if (TileY == 250)
                break;
        }
        if (TileX == 250)
            break;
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
/* FRAME 8 */
/* WITH CALL */
void SetBuildingFootprintOwner(int32_t Position, uint8_t Actor)
{
    uint8_t TileX, TileY;
    if (TILE_KIND == CONSTRUCTION_SITE_TILE_KIND) {
        const TPlacementNode *With; /* with FindPlacementContainingPoint()^ */
        uint8_t LastX, LastY;
        With = FindPlacementContainingPoint(HIGH_WORD(Position), LOW_WORD(Position));
        LastX = _AX = LAST_X(With->Kind);
        TileX = LOW_WORD(Position);
        if (TileX <= LastX) {
            for (;; TileX++) {
                LastY = _AX = LAST_Y(With->Kind);
                TileY = HIGH_WORD(Position);
                if (TileY <= LastY) {
                    for (;; TileY++) {
                        TileOwnerIdMap[TileX][TileY] = Actor;
                        if (TileY == LastY)
                            break;
                    }
                }
                if (TileX == LastX)
                    break;
            }
        }
        RedrawMapRect(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(With->Kind), LAST_Y(With->Kind));
        RefreshOverviewChangedArea(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(With->Kind), LAST_Y(With->Kind),
                                   OverviewMapFormPtr);
    } else if (TILE_KIND != 255) {
        uint8_t LastX, LastY;
        LastX = _AX = LAST_X(TILE_KIND);
        TileX = LOW_WORD(Position);
        if (TileX <= LastX) {
            for (;; TileX++) {
                LastY = _AX = LAST_Y(TILE_KIND);
                TileY = HIGH_WORD(Position);
                if (TileY <= LastY) {
                    for (;; TileY++) {
                        TileOwnerIdMap[TileX][TileY] = Actor;
                        if (TileY == LastY)
                            break;
                    }
                }
                if (TileX == LastX)
                    break;
            }
        }
        RedrawMapRect(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(TILE_KIND), LAST_Y(TILE_KIND));
        RefreshOverviewChangedArea(LOW_WORD(Position), HIGH_WORD(Position), LAST_X(TILE_KIND), LAST_Y(TILE_KIND),
                                   OverviewMapFormPtr);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140691 */
void DispatchBuildingChoiceForActor(uint8_t BuildingKind, uint8_t Actor)
{
    switch (Actor) {
        case 0:
            AddBuildMenuChoice(BuildingKind, BuildMenuFormPtr);
            _AL = BuildingKind;
            if (_AL == 96 || _AL == 100 || _AL == 104) {
                AddBuildingToMatchingChoices(BuildingKind);
                AddBuildingToMatchingChoices(UNFOLDED(BuildingKind + 1));
                AddBuildingToMatchingChoices(UNFOLDED(BuildingKind + 2));
                AddBuildingToMatchingChoices(UNFOLDED(BuildingKind + 3));
            } else if (_AL == 44 || _AL == 46 || _AL == 48 || _AL == 50) {
                AddBuildingToMatchingChoices(BuildingKind);
                AddBuildingToMatchingChoices(UNFOLDED(BuildingKind + 1));
            } else
                AddBuildingToMatchingChoices(BuildingKind);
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
#pragma option -O
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0014074d */
#define IS_FLAT_WATER(Tile)                                                                                            \
    (ReadBoundedTerrainBaseKind((Tile).X, (Tile).Y) == WATER_TERRAIN &&                                                \
     ReadBoundedTerrainSlopeKind((Tile).X, (Tile).Y) == 16)
/* an oil spill on flat water two tiles off a beach, spread at random over the water around it */
/* FRAME 12 */
/* IF CHAIN */
void BeginOilSpill(TPoint *OutputPosition)
{
    int AttemptIndex, StepIndex;
    TPoint Tile, Next;
    for (AttemptIndex = 0;; AttemptIndex++) {
        Tile.X = Random(250);
        Tile.Y = Random(250);
        if (IS_FLAT_WATER(Tile) && (ReadBoundedTerrainBaseKind(Tile.X + 2, Tile.Y) == SAND_TERRAIN ||
                                    ReadBoundedTerrainBaseKind(Tile.X - 2, Tile.Y) == SAND_TERRAIN ||
                                    ReadBoundedTerrainBaseKind(Tile.X, Tile.Y + 2) == SAND_TERRAIN ||
                                    ReadBoundedTerrainBaseKind(Tile.X, Tile.Y - 2) == SAND_TERRAIN)) {
            AttemptIndex = 1000;
            for (_AX = 0, StepIndex = _AX;; StepIndex++) {
                Next.X = LONG_DIFFERENCE(1, LONG_SUM((uint16_t)Random(3), (int32_t)Tile.X));
                Next.Y = LONG_DIFFERENCE(1, LONG_SUM((uint16_t)Random(3), (int32_t)Tile.Y));
                if (IS_FLAT_WATER(Next)) {
                    POINT_BITS(Tile) = POINT_BITS(Next);
                    if (HasAnyActorAtTile(Tile.Y, Tile.X) == 0) {
                        _AX = Random(3);
                        if (_AX == 0)
                            SpawnActorAtPosition(POINT_BITS(Tile), 43);
                        else if (_AX == 1)
                            SpawnActorAtPosition(POINT_BITS(Tile), 44);
                        else if (_AX == 2)
                            SpawnActorAtPosition(POINT_BITS(Tile), 45);
                    }
                }
                if (StepIndex == 50)
                    break;
            }
        }
        if (AttemptIndex == 1000)
            break;
    }
    *(int32_t *)OutputPosition = POINT_BITS(Tile);
    POINT_BITS(OilSpillCenterX) = *(int32_t *)OutputPosition;
    EventCompensationEnabled = EndingFinanceColorState[2];
    EventCompensationAmount = ComputeActorPropertyValue(PLAYER) / 100;
    ScaleCoarseMapDiamondAndRedraw(OutputPosition->X, OutputPosition->Y, 50, 30, 0);
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140915 */
/* FRAME 4 */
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
    ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
    if (ActorIndex <= Last) {
        for (;; ActorIndex++) {
            if (Slots[ActorIndex].Kind == 43 || Slots[ActorIndex].Kind == 44 || Slots[ActorIndex].Kind == 45) {
                RemoveActorSlot(ActorIndex);
                MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) = 255;
            }
            if (ActorIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001409ea */
/* FRAME 10 */
void ClearActorOwnedMapObjects(uint8_t Actor)
{
    int TileY, TileX, ActorIndex;
    uint8_t SavedSoundEffectsEnabled;
    int Last;
    SavedSoundEffectsEnabled = GameFeatureFlags[1];
    GameFeatureFlags[1] = 0;
    for (TileX = 0;; TileX++) {
        for (TileY = 0;; TileY++) {
            if ((!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY]) ||
                 IN_RANGE(TerrainBaseKindMap[TileX][TileY], FIRST_ROAD_TERRAIN, LAST_RIVER_BRIDGE_TERRAIN)) &&
                TileOwnerIdMap[TileX][TileY] == Actor) {
                DemolishTileOrBuilding(MAKE_LONG(TileX, TileY), 0);
                if (PrimaryActorTileStateMap[TileX][TileY] != 255 || SecondaryActorTileStateMap[TileX][TileY] != 255) {
                    Last = ActorSlotHighWater;
                    ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
                    if (ActorIndex <= Last) {
                        for (;; ActorIndex++) {
                            if (Slots[ActorIndex].TileX == (uint16_t)TileX &&
                                Slots[ActorIndex].TileY == (uint16_t)TileY) {
                                RemoveActorSlot(ActorIndex);
                                PrimaryActorTileStateMap[TileX][TileY] = 255;
                                SecondaryActorTileStateMap[TileX][TileY] = 255;
                            }
                            if (ActorIndex == Last)
                                break;
                        }
                    }
                }
            }
            if (TileY == 250)
                break;
        }
        if (TileX == 250)
            break;
    }
    GameFeatureFlags[1] = SavedSoundEffectsEnabled;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140b49 */
/* FRAME 8 */
void ApplyStormSurge(void)
{
    int TileY, TileX, ActorIndex, Last;
    EventCompensationEnabled = EndingFinanceColorState[2];
    EventCompensationAmount = 0;
    for (TileX = 0;; TileX++) {
        for (TileY = 0;; TileY++) {
            if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY])) {
                if (GetMinCellHeight(TileX, TileY) <= 1) {
                    if (TileOwnerIdMap[TileX][TileY] == 1)
                        COMPENSATE_HALF_PRICE(TileX, TileY);
                    DemolishTileOrBuilding(MAKE_LONG(TileX, TileY), 0);
                }
                if (GetMinCellHeight(TileX, TileY) <= 1 && (PrimaryActorTileStateMap[TileX][TileY] != 255 ||
                                                            SecondaryActorTileStateMap[TileX][TileY] != 255)) {
                    Last = ActorSlotHighWater;
                    ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
                    if (ActorIndex <= Last) {
                        for (;; ActorIndex++) {
                            if (Slots[ActorIndex].TileX == (uint16_t)TileX &&
                                Slots[ActorIndex].TileY == (uint16_t)TileY) {
                                RemoveActorSlot(ActorIndex);
                                PrimaryActorTileStateMap[TileX][TileY] = 255;
                                SecondaryActorTileStateMap[TileX][TileY] = 255;
                            }
                            if (ActorIndex == Last)
                                break;
                        }
                    }
                }
            }
            if (TileY == 250)
                break;
        }
        if (TileX == 250)
            break;
    }
}
#endif
#pragma option -O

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
    EventCompensationEnabled = EndingFinanceColorState[2];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140d1c */
/* FRAME 6 */
void ApplyEarthquakeDamageBatch(void)
{
    uint16_t SampleIndex, TileY, TileX;
    for (SampleIndex = 1;; SampleIndex++) {
        TileX = Random(250);
        TileY = Random(250);
        if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY])) {
            if (TileOwnerIdMap[TileX][TileY] == 1)
                COMPENSATE_HALF_PRICE(TileX, TileY);
            ClearTileActorsAndSpawnDemolition(TileY, TileX);
            DemolishTileOrBuilding(MAKE_LONG(TileX, TileY), 0);
        }
        if (SampleIndex == 100)
            break;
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140e17 */
/* FRAME 8 */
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
    for (;;) {
        if (EventIndex > SABOTAGE_EVENT_SLOTS || Found != 0)
            break;
        if (PackedMapPositionsEqual((SabotageEvents - 1)[EventIndex].Location, POINT_BITS(Origin)) &&
            (SabotageEvents - 1)[EventIndex].Kind == SABOTAGE_RUNWAY_SOAP)
            Found = 1;
        else
            EventIndex++;
    }
    if (Found)
        (SabotageEvents - 1)[EventIndex].Delay = 1;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140ec8 */
/* FRAME 10 */
uint8_t HasSabotageKindAtPosition(int32_t Location, uint8_t Kind)
{
    uint8_t Result;
    int EventIndex;
    uint8_t Found;
    TPoint Origin;
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[LOW_WORD(Location)][HIGH_WORD(Location)]))
        NormalizeMapPoint(Location, &Origin);
    else
        POINT_BITS(Origin) = Location;
    EventIndex = 1;
    Found = 0;
    for (;;) {
        if (EventIndex > SABOTAGE_EVENT_SLOTS || Found != 0)
            break;
        if (PackedMapPositionsEqual((SabotageEvents - 1)[EventIndex].Location, POINT_BITS(Origin)) &&
            (SabotageEvents - 1)[EventIndex].Kind == Kind)
            Found = 1;
        EventIndex++;
    }
    Result = Found;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140f6c */
/* FRAME 2 */
void AllocateSabotageAndBuildingEventBuffers(void)
{
    int EventIndex;
    SabotageEvents = GetMem(SABOTAGE_EVENT_SLOTS * sizeof(TSabotageEventSlot));
    BuildingEvents = GetMem(BUILDING_EVENT_SLOTS * sizeof(TBuildingEventSlot));
    FillChar(SabotageEvents, SABOTAGE_EVENT_SLOTS * sizeof(TSabotageEventSlot), 0);
    FillChar(BuildingEvents, BUILDING_EVENT_SLOTS * sizeof(TBuildingEventSlot), 0);
    for (EventIndex = 1;; EventIndex++) {
        (SabotageEvents - 1)[EventIndex].Used = 0;
        if (EventIndex == SABOTAGE_EVENT_SLOTS)
            break;
    }
    for (EventIndex = 1;; EventIndex++) {
        (BuildingEvents - 1)[EventIndex].Used = 0;
        if (EventIndex == BUILDING_EVENT_SLOTS)
            break;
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
/* FRAME 10 */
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
        TileX = X;
        if (TileX > LastX)
            return;
        for (;; TileX++) {
            LastY = Footprints[Kind].Height + Y - 1;
            TileY = Y;
            if (TileY <= LastY) {
                for (;; TileY++) {
                    SpawnActorAtPosition(MAKE_LONG(TileX, TileY), 219);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001410c6 */
/* FRAME 6 */
void NEAR SpawnSurfChampionshipActors(int Y, int X)
{
    int TargetY, TargetX, AttemptIndex;
    for (AttemptIndex = 1;; AttemptIndex++) {
        if (FindClearFlatWaterTileDistance(15, X, Y, X + 1, Y + 1, (uint16_t *)&TargetX, (uint16_t *)&TargetY) !=
            TILE_DISTANCE_NOT_FOUND) {
            _AX = Random(2);
            if (_AX == 0) {
                if (TrySpawnOriginLinkedActor(MAKE_LONG(X, Y), TargetY, TargetX, 32))
                    PrimaryActorTileStateMap[X][Y]++;
            } else if (_AX == 1) {
                if (TrySpawnOriginLinkedActor(MAKE_LONG(X, Y), TargetY, TargetX, 33))
                    PrimaryActorTileStateMap[X][Y]++;
            }
        }
        if (AttemptIndex == 5)
            break;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0014117e */
#define EVENT_X LOW_INT(With->Location)
#define EVENT_Y HIGH_INT(With->Location)
#define EVENT_BUILDING MAP_CELL(StructureTileKindMap, EVENT_X, EVENT_Y)
#define EVENT_OWNER MAP_CELL(TileOwnerIdMap, EVENT_X, EVENT_Y)
#define RATING(Actor) (ActorStatusPtr->Ratings - 1)[Actor]
#define RAISE_OWNER_RATING(Points)                                                                                     \
    _CL = MinInt32(100, RATING(EVENT_OWNER) + (Points));                                                               \
    RATING(EVENT_OWNER) = _CL
/* one step of every sabotage and building event under way */
/* FRAME 14 */
/* IF CHAIN */
void AdvanceSabotageAndBuildingEvents(void)
{
    int EventIndex;
    TPlacementNode *Node;
    for (EventIndex = 1;; EventIndex++) {
        TSabotageEventSlot *With; /* with SabotageEvents^[EventIndex] */
        With = &(SabotageEvents - 1)[EventIndex];
        if (With->Used != 0) {
            switch ((int8_t)With->Kind) {
                case SABOTAGE_PIRANHAS:
                    _AX = With->Delay;
                    if (_AX == 120) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 0);
                    } else if (_AX == 0) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 1);
                    }
                    break;
                case SABOTAGE_SHARK_DIVER:
                    _AX = With->Delay;
                    if (_AX == 119) {
                        QueueNewsMessage(NEWS_KILLER_SHARKS_SIGHTED, With->InitiatingActor, 0, 0, 0, With->Location, 0);
                    } else if (_AX == 118) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 10, 0);
                    } else if (_AX == 0) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 10, 1);
                    }
                    break;
                case SABOTAGE_BOMB:
                    _AX = With->Delay;
                    if (_AX == 9) {
                        QueueNewsMessage(NEWS_GAS_EXPLOSION, With->InitiatingActor, With->TargetOwner, 0, 0,
                                         With->Location, 0);
                    }
                    break;
                case SABOTAGE_STINK_BOMB:
                    _AX = With->Delay;
                    if (_AX == 90) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 0);
                    } else if (_AX == 0) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 1);
                    }
                    break;
                case SABOTAGE_RATS:
                    _AX = With->Delay;
                    if (_AX == 90) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 0);
                    } else if (_AX == 0) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 60, 1, 1);
                    }
                    break;
                case SABOTAGE_RUNWAY_SOAP:
                    _AX = With->Delay;
                    if (_AX == 2) {
                        With->Delay = 1;
                    } else if (_AX == 1) {
                        QueueNewsMessage(NEWS_PLANE_CRASH, With->InitiatingActor, 0, 0, 0, With->Location, 0);
                    }
                    break;
                case SABOTAGE_CONSTRUCTION_DELAY:
                    _AX = With->Delay;
                    if (_AX == 10) {
                        if (EVENT_BUILDING == CONSTRUCTION_SITE) {
                            TPlacementNode *WithNode; /* with Node^ */
                            Node = FindPlacementContainingPoint(EVENT_Y, EVENT_X);
                            WithNode = Node;
                            WithNode->TicksRemaining =
                                (uint16_t)PlacementRules[WithNode->Kind].InitialCountdown + WithNode->TicksRemaining;
                        } else
                            With->Delay = 0;
                    }
                    break;
                case SABOTAGE_SMEAR_CAMPAIGN:
                    _AX = With->Delay;
                    if (_AX == 10) {
                        _DL = MaxInt32(0, RATING(With->TargetOwner) - 50);
                        RATING(With->TargetOwner) = _DL;
                    }
                    break;
            }
            if (With->Delay <= 0)
                With->Used = 0;
            else
                With->Delay--;
        }
        if (EventIndex == SABOTAGE_EVENT_SLOTS)
            break;
    }
    for (EventIndex = 1;; EventIndex++) {
        TBuildingEventSlot *With; /* with BuildingEvents^[EventIndex] */
        With = &(BuildingEvents - 1)[EventIndex];
        if (With->Used != 0) {
            _AL = With->Kind;
            if (_AL == 0) { /* a tennis event */
                _AL = EVENT_BUILDING;
                if (_AL == 111 || _AL == 112) {
                    _AX = With->Delay;
                    if (_AX == 55) {
                        ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, 112);
                    } else if (_AX == 54) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 0);
                    } else if (_AX == 53) {
                        RAISE_OWNER_RATING(50);
                    } else if (_AX == 52) {
                        QueueNewsMessage(NEWS_TENNIS_EVENT_CROWDS, EVENT_OWNER, 0, 0, 0, With->Location, 1);
                    } else if (_AX == 2) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 1);
                    } else if (_AX == 1) {
                        ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, 111);
                    }
                }
            } else if (_AL == 1) { /* a surf championship */
                _AL = EVENT_BUILDING;
                if (_AL >= 113 && _AL <= 120) {
                    _AX = With->Delay;
                    if (_AX == 56) {
                        ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, UNFOLDED(EVENT_BUILDING + 4));
                    } else if (_AX == 55) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 0);
                    } else if (_AX == 54) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 53) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 52) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 51) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 50) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 49) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 43) {
                        RAISE_OWNER_RATING(50);
                    } else if (_AX == 42) {
                        QueueNewsMessage(NEWS_SURF_CHAMPIONSHIP_RUNNING, EVENT_OWNER, 0, 0, 0, With->Location, 1);
                    } else if (_AX == 36) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 30) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 20) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 10) {
                        SpawnSurfChampionshipActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 3) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 1);
                    } else if (_AX == 2) {
                        RemoveOriginLinkedActors(EVENT_Y, EVENT_X);
                    } else if (_AX == 1) {
                        ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, UNFOLDED(EVENT_BUILDING - 4));
                    }
                }
            } else if (_AL == 2) { /* a Miss Holiday contest */
                _AL = EVENT_BUILDING;
                if (_AL >= 121 && _AL <= 124) {
                    _AX = With->Delay;
                    if (_AX == 25) {
                        ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, UNFOLDED(EVENT_BUILDING + 2));
                    } else if (_AX == 24) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 0);
                    } else if (_AX == 23) {
                        RAISE_OWNER_RATING(30);
                    } else if (_AX == 20) {
                        QueueNewsMessage(NEWS_MISS_HOLIDAY_CONTEST_RUNNING, EVENT_OWNER, 0, 0, 0, With->Location, 1);
                    } else if (_AX == 2) {
                        ScaleCoarseMapDiamondAndRedraw(EVENT_X, EVENT_Y, 160, 1, 1);
                    } else if (_AX == 1) {
                        ReplaceBuildingFootprintKind(EVENT_Y, EVENT_X, UNFOLDED(EVENT_BUILDING - 2));
                    }
                }
            }
            if (With->Delay <= 0)
                With->Used = 0;
            else
                With->Delay--;
        }
        if (EventIndex == 3)
            break;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00141b31 */
void NEAR ApplyDetectedSabotagePenalty(uint8_t Actor, int8_t Kind, int Y, int X)
{
    _DL = MaxInt32(0, RATING(Actor) - 50);
    RATING(Actor) = _DL;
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00141d5e */
/* FRAME 4 */
/* IF CHAIN */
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
        for (;;) {
            if (EventIndex > 5 || Queued != 0)
                break;
            if ((SabotageEvents - 1)[EventIndex].Used == 0) {
                Queued = 1;
                _DL = Actor;
                (SabotageEvents - 1)[EventIndex].InitiatingActor = _DL;
                _DL = TileOwnerIdMap[X][Y];
                (SabotageEvents - 1)[EventIndex].TargetOwner = _DL;
                _DL = Kind;
                (SabotageEvents - 1)[EventIndex].Kind = _DL;
                (SabotageEvents - 1)[EventIndex].Location = MAKE_LONG(X, Y);
                _DX = Delay;
                (SabotageEvents - 1)[EventIndex].Delay = _DX;
                (SabotageEvents - 1)[EventIndex].Used = 1;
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00141f65 */
/* FRAME 6 */
void RequestSabotageAtTile(uint8_t Actor, int8_t Kind, int Y, int X)
{
    int AllowedKindIndex;
    TPoint Coord;
    if (IsValidPackedMapPoint(MAKE_LONG(X, Y)) == 0)
        ShowStatusMessage(22); /* StatusOutsideMap */
    else if (TileOwnerIdMap[X][Y] == Actor)
        ShowStatusMessage(25); /* StatusAlreadyYours */
    else if (Actor == 1 && LONG_GREATER(GetActorBalance(Actor), SabotageActionTable[Kind].Cost))
        ShowStatusMessage(14); /* StatusPlayerCannotAfford */
    else
        switch (Kind) {
            case 0: /* piranhas */
                if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[X][Y])) {
                    AllowedKindIndex = 0;
                    for (;;) {
                        if (AllowedKindIndex > 5)
                            break;
                        if (WORD_RIGHT_FIRST(_CX, StructureTileKindMap[X][Y], ==,
                                             SabotageActionTable[Kind].AllowedBuildingKinds[AllowedKindIndex])) {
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
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014232f */
/* FRAME 350 */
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
/* FRAME 350 */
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
/* FRAME 2 */
void SetWaveOutputVolume(int32_t Volume)
{
    uint16_t WaveResult;
    if (GameFeatureFlags_L0002[0] != 0) {
        WaveEffectsVolume = Volume;
        StereoVolume = LONG_SUM(LONG_PRODUCT(RIGHT_CHANNEL, LONG_PRODUCT(VOLUME_STEP, WaveEffectsVolume)),
                                LONG_PRODUCT(VOLUME_STEP, WaveEffectsVolume));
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
        StereoVolume = LONG_SUM(LONG_PRODUCT(RIGHT_CHANNEL, LONG_PRODUCT(VOLUME_STEP, NewsVolume)),
                                LONG_PRODUCT(VOLUME_STEP, NewsVolume));
        WaveResult = waveOutSetVolume(0, StereoVolume);
        (void)WaveResult;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142518 */
void DeactivateWaveMixer(void)
{
    if (GameFeatureFlags[2] != 0 && WaveMixerActive != 0) {
        WaveMixFlushChannel(WaveMixSession, 0, 1);
        WaveMixerActive = WaveMixActivate(WaveMixSession, 0) != 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014254f */
void ActivateWaveMixer(void)
{
    if (GameFeatureFlags[2] != 0 && WaveMixerActive == 0)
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
#define SOUND_EFFECT_COUNT 42
/* FRAME 2 */
void ShutdownWaveMixer(void)
{
    int WaveIndex;
    if (GameFeatureFlags[2] != 0) {
        SetWaveOutputVolume(SavedOutputVolume);
        if (WaveMixSession == 0) {
            ARM_ENDS();
            goto Done;
        }
        WaveMixCloseChannel(WaveMixSession, 0, WAVE_MIX_ALL);
        for (WaveIndex = 1;; WaveIndex++) {
            if (WaveHandles[WaveIndex] != 0)
                WaveMixFreeWave(WaveMixSession, WaveHandles[WaveIndex]);
            if (WaveIndex == SOUND_EFFECT_COUNT)
                break;
        }
        WaveMixCloseSession(WaveMixSession);
    Done:;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00142824 */
#define EFFECT_PATH(Directory, FileName)                                                                               \
    PStrLoad(Temp, Directory);                                                                                         \
    PStrCat(Temp, CODE_LITERAL(FileName));                                                                             \
    PStrStore(Temp, FilePath, 255)
/* the wave file of a sound effect, 1..42 */
/* FRAME 512 */
/* STRING RESULT */
void NEAR GetSoundEffectFilePath(uint8_t *Result, uint8_t WaveIndex)
{
    uint8_t FilePath[256], Temp[256];
    switch (WaveIndex) {
        case 1: /* waal.wav */
            EFFECT_PATH(SoundDirectory, 0x25E9);
            break;
        case 2: /* chikli8b.wav */
            EFFECT_PATH(SoundDirectory, 0x25F2);
            break;
        case 3: /* hupe.wav */
            EFFECT_PATH(SoundDirectory, 0x25FF);
            break;
        case 4: /* hupe3.wav */
            EFFECT_PATH(SoundDirectory, 0x2608);
            break;
        case 5: /* abris18b.wav */
            EFFECT_PATH(SoundDirectory, 0x2612);
            break;
        case 6: /* elektriz.wav */
            EFFECT_PATH(SoundDirectory, 0x261F);
            break;
        case 7: /* loewe8b.wav */
            EFFECT_PATH(SoundDirectory, 0x262C);
            break;
        case 8: /* butthi8b.wav */
            EFFECT_PATH(SoundDirectory, 0x2638);
            break;
        case 9: /* buttmi8b.wav */
            EFFECT_PATH(SoundDirectory, 0x2645);
            break;
        case 10: /* buttlo8b.wav */
            EFFECT_PATH(SoundDirectory, 0x2652);
            break;
        case 11: /* clicla8b.wav */
            EFFECT_PATH(SoundDirectory, 0x265F);
            break;
        case 12: /* duck8b.wav */
            EFFECT_PATH(SoundDirectory, 0x266C);
            break;
        case 13: /* auf8b.wav */
            EFFECT_PATH(SoundDirectory, 0x2677);
            break;
        case 14: /* zu8b.wav */
            EFFECT_PATH(SoundDirectory, 0x2681);
            break;
        case 15: /* bike38b.wav */
            EFFECT_PATH(SoundDirectory, 0x268A);
            break;
        case 16: /* brandung.wav */
            EFFECT_PATH(SoundDirectory, 0x2696);
            break;
        case 17: /* strasb8b.wav */
            EFFECT_PATH(SoundDirectory, 0x26A3);
            break;
        case 18: /* brems8b.wav */
            EFFECT_PATH(SoundDirectory, 0x26B0);
            break;
        case 19: /* hammer.wav */
            EFFECT_PATH(SoundDirectory, 0x26BC);
            break;
        case 20: /* aukha8b.wav */
            EFFECT_PATH(SoundDirectory, 0x26C7);
            break;
        case 21: /* crashku1.wav */
            EFFECT_PATH(SoundDirectory, 0x26D3);
            break;
        case 22: /* exploku1.wav */
            EFFECT_PATH(SoundDirectory, 0x26E0);
            break;
        case 23: /* exploku2.wav */
            EFFECT_PATH(SoundDirectory, 0x26ED);
            break;
        case 24: /* fliegst2.wav */
            EFFECT_PATH(SoundDirectory, 0x26FA);
            break;
        case 25: /* elefant.wav */
            EFFECT_PATH(SoundDirectory, 0x2707);
            break;
        case 26: /* zum1.wav */
            EFFECT_PATH(SpeechDirectory, 0x2713);
            break;
        case 27: /* zum2.wav */
            EFFECT_PATH(SpeechDirectory, 0x271C);
            break;
        case 28: /* zum3.wav */
            EFFECT_PATH(SpeechDirectory, 0x2725);
            break;
        case 29: /* hublop8b.wav */
            EFFECT_PATH(SoundDirectory, 0x272E);
            break;
        case 30: /* klaerku.wav */
            EFFECT_PATH(SoundDirectory, 0x273B);
            break;
        case 31: /* klonga8b.wav */
            EFFECT_PATH(SoundDirectory, 0x2747);
            break;
        case 32: /* kranku.wav */
            EFFECT_PATH(SoundDirectory, 0x2754);
            break;
        case 33: /* kreisse.wav */
            EFFECT_PATH(SoundDirectory, 0x275F);
            break;
        case 34: /* moew2.wav */
            EFFECT_PATH(SoundDirectory, 0x276B);
            break;
        case 35: /* nebel48b.wav */
            EFFECT_PATH(SoundDirectory, 0x2775);
            break;
        case 36: /* newskurz.wav */
            EFFECT_PATH(SoundDirectory, 0x2782);
            break;
        case 37: /* payedit2.wav */
            EFFECT_PATH(SoundDirectory, 0x278F);
            break;
        case 38: /* pressl.wav */
            EFFECT_PATH(SoundDirectory, 0x279C);
            break;
        case 39: /* saege.wav */
            EFFECT_PATH(SoundDirectory, 0x27A7);
            break;
        case 40: /* putt.wav */
            EFFECT_PATH(SoundDirectory, 0x27B1);
            break;
        case 41: /* hole-in.wav */
            EFFECT_PATH(SoundDirectory, 0x27BA);
            break;
        case 42: /* disco.wav */
            EFFECT_PATH(SoundDirectory, 0x27C6);
            break;
    }
    PStrStore(FilePath, Result, 255);
}
#undef EFFECT_PATH
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142f5e */
/* FRAME 908 */
void InitializeWaveMixer(void)
{
    struct {
        uint8_t Temp[256];
        char FileName[102];
        uint16_t WaveResult;
        uint8_t Unused[514];
        uint16_t WaveIndex, Error;
        TWaveMixConfig Config;
        TWaveMixInfo Info;
    } L;
    if (GameFeatureFlags[2] != 0) {
        L.WaveResult = waveOutGetVolume(0, &StereoVolume);
        WaveEffectsVolume = LONG_LOW_WORD(StereoVolume) / VOLUME_STEP;
        NewsVolume = WaveEffectsVolume;
        SavedOutputVolume = WaveEffectsVolume;
        MidiVolumePercent = WaveEffectsVolume;
        FillChar(&WaveHandles[1], SOUND_EFFECT_COUNT * sizeof(int32_t), 0);
        WaveMixSession = 0;
        L.Info.Size = sizeof(TWaveMixInfo);
        if (WaveMixGetInfo(&L.Info) != 0)
            MessageBeep(0xFFFF);
        L.Config.Size = sizeof(TWaveMixConfig);
        L.Config.Flags = WAVE_MIX_CONFIG_CHANNELS;
        L.Config.Channels = 1;
        WaveMixSession = WaveMixConfigureInit(&L.Config);
        for (L.WaveIndex = 1;; L.WaveIndex++) {
            StrPCopy(L.FileName, (GetSoundEffectFilePath(L.Temp, (uint8_t)L.WaveIndex), L.Temp));
            WaveHandles[L.WaveIndex] = WaveMixOpenWave(WaveMixSession, L.FileName, 0, WAVE_MIX_FILE);
            SoundLoadedFlags[L.WaveIndex] = WaveHandles[L.WaveIndex] != 0;
            (SoundReplayCountdowns - 1)[L.WaveIndex] = 0;
            if (L.WaveIndex == SOUND_EFFECT_COUNT)
                break;
        }
        L.Error = WaveMixOpenChannel(WaveMixSession, 0, WAVE_MIX_ALL);
        if (L.Error != 0) {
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
/* FRAME 18 */
void PlaySoundEffect(uint16_t EffectIndex)
{
    TWaveMixPlayParams Playback;
    if (GameFeatureFlags[2] != 0 && GameFeatureFlags[1] != 0) {
        if (EffectIndex == 43)
            EffectIndex = 3;
        if (EffectIndex == 44)
            EffectIndex = 2;
        if ((SoundReplayCountdowns - 1)[EffectIndex] == 0) {
            Playback.Size = sizeof(TWaveMixPlayParams);
            Playback.MixSession = WaveMixSession;
            Playback.NotifyWindow = 0;
            Playback.Flags = WAVE_MIX_USE_LRU_CHANNEL;
            Playback.Loops = 0;
            Playback.Channel = 0;
            Playback.Wave = WaveHandles[EffectIndex];
            WaveMixPlay(&Playback);
            (SoundReplayCountdowns - 1)[EffectIndex] = SoundReplayDelays[EffectIndex];
        }
    }
}
#endif
