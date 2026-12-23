/* ANIM.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/map_render.h"
#include "game/map_queries.h"
#include "render/graphics.h"
#include "game/animation.h"

#define CONSTRUCTION_SITE_ACTOR 38 /* MAP.ConstructionSiteActorKind */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00110002 */
void ClearMissHolidayActorSpawned(void)
{
    Data3C00[0x42] = 0;
} /* ControlData.MissHolidayActorSpawned */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011000c */
/* FRAME 6 */
uint8_t IsPackedPositionVisible(int32_t Position)
{
    uint8_t Result;
    Result = IsMapPointVisible(LOW_WORD(Position), HIGH_WORD(Position));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00110025 */
void NEAR AssignActorSlotFields(uint16_t ActorIndex, uint16_t TileX, uint16_t TileY, uint16_t PixelOffsetX,
                                uint16_t PixelOffsetY, uint16_t KindSpecificSelector, uint16_t SpriteIndex,
                                uint8_t UnusedSlotFlag, uint8_t SkipOcclusionAndTileCleanup, uint8_t Visible,
                                uint8_t ActorKind, uint16_t KindSpecificState, int32_t KindSpecificValue,
                                uint16_t KindSpecificFirstWord, uint16_t KindSpecificSecondWord, uint16_t OriginTileX,
                                uint16_t OriginTileY, uint16_t KindSpecificTailWord)
{
    Slots[ActorIndex].TileX = TileX;
    Slots[ActorIndex].TileY = TileY;
    Slots[ActorIndex].PixelOffsetX = PixelOffsetX;
    Slots[ActorIndex].PixelOffsetY = PixelOffsetY;
    Slots[ActorIndex].KindSpecificSelector = KindSpecificSelector;
    Slots[ActorIndex].SpriteIndex = SpriteIndex;
    Slots[ActorIndex].UnusedSlotFlag = UnusedSlotFlag;
    Slots[ActorIndex].SkipOcclusionAndTileCleanup = SkipOcclusionAndTileCleanup;
    Slots[ActorIndex].Visible = Visible;
    Slots[ActorIndex].Kind = ActorKind;
    Slots[ActorIndex].KindSpecificState = KindSpecificState;
    Slots[ActorIndex].KindSpecificValue = KindSpecificValue;
    Slots[ActorIndex].KindSpecificFirstWord = KindSpecificFirstWord;
    Slots[ActorIndex].KindSpecificSecondWord = KindSpecificSecondWord;
    Slots[ActorIndex].OriginTileX = OriginTileX;
    Slots[ActorIndex].OriginTileY = OriginTileY;
    Slots[ActorIndex].KindSpecificTailWord = KindSpecificTailWord;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00110153 */
/* FRAME 2 */
void SpawnFloatingValueIndicator(int32_t Position, int32_t Value)
{
    int ActorIndex;
    for (ActorIndex = 36;; ActorIndex++) { /* LastReservedActorSlot + 1 .. ActorSlotHighWaterStart - 1 */
        if (Slots[ActorIndex].Kind == 0) {
            Slots[ActorIndex].Kind = 1;
            POINT_BITS(Slots[ActorIndex].TileX) = Position;
            Slots[ActorIndex].PixelOffsetY = 15;
            Slots[ActorIndex].UnusedSlotFlag = 1;
            Slots[ActorIndex].SkipOcclusionAndTileCleanup = 1;
            Slots[ActorIndex].Visible = 1;
            Slots[ActorIndex].KindSpecificState = 0;
            Slots[ActorIndex].KindSpecificValue = Value;
            Slots[ActorIndex].SpriteIndex = 0;
            ActorIndex = 46; /* leaves the loop */
        }
        if (ActorIndex == 46)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00112c04 */
/* FRAME 2 */
uint8_t TrySpawnOriginLinkedActor(int32_t OriginPosition, uint16_t SpawnY, uint16_t SpawnX, uint16_t ActorKind)
{
    uint8_t Result;
    SpawnOriginPosition = OriginPosition;
    SpawnActorAtPosition(MAKE_LONG(SpawnX, SpawnY), ActorKind);
    if (SpawnOriginLowWord == -1)
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00112df2 */
void RemoveActorSlot(uint16_t ActorIndex)
{
    _AL = Slots[ActorIndex].Kind;
    if (_AL == 7 || _AL == 8 || _AL == 9 || _AL == 46) {
        Slots[ActorIndex].Kind = 0;
        Slots[ActorIndex + 100].Kind = 0; /* the paired slot */
    } else if (_AL == 17 || _AL == 18 || _AL == 19 || _AL == 20 || _AL == 21 || _AL == 22) {
        if (MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY) > 0)
            MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY)--;
        if (MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY) == 0)
            MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY) = 0xFF;
        ClearActorTransitionTileLayers(ActorIndex);
    } else if (_AL == 32 || _AL == 33) {
        if (MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY) > 0)
            MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY)--;
        if (MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY) == 0)
            MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].OriginTileX, Slots[ActorIndex].OriginTileY) = 0xFF;
    } else if (Slots[ActorIndex].Kind != 0 && (int)Slots[ActorIndex].TileX > 0 && (int)Slots[ActorIndex].TileX < 250 &&
               (int)Slots[ActorIndex].TileY > 0 && (int)Slots[ActorIndex].TileY < 250) {
        MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) = 0xFF;
        MAP_CELL(SecondaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) = 0xFF;
    }
    Slots[ActorIndex].Kind = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00113083 */
void NEAR RecordActorSortEntry(uint16_t ActorIndex)
{ /* Delphi multiplies the index by SizeOf(entry) = 6 with shifts through SI */
    _DX = ActorIndex;
    _AX = VisibleActorCount;
    _AX <<= 1;
    _SI = _AX;
    _AX <<= 1;
    _AX += _SI;
    *(uint16_t *)((uint8_t *)VisibleActorsPtr + _AX) = _DX;
    _DX = SpriteScratchScreenY;
    _AX = VisibleActorCount;
    _AX <<= 1;
    _SI = _AX;
    _AX <<= 1;
    _AX += _SI;
    *(uint16_t *)((uint8_t *)VisibleActorsPtr + _AX + 4) = _DX;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011385d */
/* FRAME 2 */
void CollectAndSortVisibleActors(void)
{
    uint16_t ActorIndex;
    VisibleActorCount = 0;
    for (ActorIndex = 36;; ActorIndex++) {
        if (Slots[ActorIndex].Kind != 0 && Slots[ActorIndex].Visible == 1 &&
            IsPackedPositionVisible(POINT_BITS(Slots[ActorIndex].TileX)) == 1) {
            VisibleActorCount++;
            SaveActorBackgroundForDrawing(ActorIndex);
        }
        if (ActorIndex == 1600)
            break;
    }
    SortVisibleActorSlots();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114b93 */
/* FRAME 6 */
uint8_t HasAnyActorAtTile(uint16_t TileY, uint16_t TileX)
{
    uint8_t Result;
    int ActorIndex, Limit;
    Result = 0;
    Limit = ActorSlotHighWater;
    ActorIndex = 47; /* ActorSlotHighWaterStart */
    if (ActorIndex > Limit)
        goto e;
    for (;; ActorIndex++) {
        if (Slots[ActorIndex].Kind != 0 && Slots[ActorIndex].TileX == TileX && Slots[ActorIndex].TileY == TileY)
            Result = 1;
        if (ActorIndex == Limit)
            break;
    }
e:
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114bfa */
/* FRAME 2 */
uint8_t GetRotatedSlopeKind(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    _DX = ReadBoundedTerrainSlopeKind(TileX, TileY);
    Result = SlopeRotationTablePtr[MapFacing][_DX];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114c27 */
/* FRAME 2 */
uint8_t GetViewCornerHeightOrZero(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if (IsValidMapPoint(TileX, TileY))
        Result = GetViewCornerHeight(TileX, TileY);
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114e18 */
#define NEXT_TILE_X RIGHT_FIRST(_DX, Slots[ActorIndex].TileX, +, StepDeltas[Direction].X)
#define NEXT_TILE_Y RIGHT_FIRST(_DX, Slots[ActorIndex].TileY, +, StepDeltas[Direction].Y)
/* FRAME 2 */
uint8_t MatchesActorStepTerrain(uint8_t Direction, uint16_t ActorIndex)
{
    uint8_t Result;
    if (ReadBoundedTerrainBaseKind(NEXT_TILE_X, NEXT_TILE_Y) < 10 ||
        (ReadBoundedTerrainBaseKind(NEXT_TILE_X, NEXT_TILE_Y) > 58 &&
         ReadBoundedStructureTileKind(NEXT_TILE_X, NEXT_TILE_Y) != 11 &&
         ReadBoundedStructureTileKind(NEXT_TILE_X, NEXT_TILE_Y) != 52))
        Result = 0;
    else
        Result = 1;
    return Result;
}
#undef NEXT_TILE_X
#undef NEXT_TILE_Y
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114f4f */
/* ControlData.Deltas: one step in each direction, at byte 46 of ANIM's ControlData */
typedef struct {
    int X, Y;
} TDirectionDelta;
#define CONTROL_DELTAS ((TDirectionDelta NEAR *)&Data3C00[46])
/* the next tile of Map in Direction; Delphi loads the column index into DX first */
#define NEXT_TILE(Map)                                                                                                 \
    (_DX = Slots[ActorIndex].TileY + CONTROL_DELTAS[Direction].Y,                                                      \
     Map[Slots[ActorIndex].TileX + CONTROL_DELTAS[Direction].X][_DX])
uint8_t NextTileMatchesAnyLayerState(uint16_t Direction, uint16_t ActorIndex, uint8_t State1, uint8_t State2,
                                     uint8_t State3, uint8_t State4, uint8_t State5, uint8_t State6)
{
    uint8_t Result;
    Result = 0;
    if (NEXT_TILE(SecondaryActorTileStateMap) == 0xFF) {
        if (NEXT_TILE(PrimaryActorTileStateMap) == State1)
            Result = 1;
        if (NEXT_TILE(PrimaryActorTileStateMap) == State2)
            Result = 1;
        if (NEXT_TILE(PrimaryActorTileStateMap) == State3)
            Result = 1;
        if (NEXT_TILE(PrimaryActorTileStateMap) == State4)
            Result = 1;
        if (NEXT_TILE(PrimaryActorTileStateMap) == State5)
            Result = 1;
        if (NEXT_TILE(PrimaryActorTileStateMap) == State6)
            Result = 1;
    }
    if (NEXT_TILE(PrimaryActorTileStateMap) == 0xFF) {
        if (NEXT_TILE(SecondaryActorTileStateMap) == State1)
            Result = 1;
        if (NEXT_TILE(SecondaryActorTileStateMap) == State2)
            Result = 1;
        if (NEXT_TILE(SecondaryActorTileStateMap) == State3)
            Result = 1;
        if (NEXT_TILE(SecondaryActorTileStateMap) == State4)
            Result = 1;
        if (NEXT_TILE(SecondaryActorTileStateMap) == State5)
            Result = 1;
        if (NEXT_TILE(SecondaryActorTileStateMap) == State6)
            Result = 1;
    }
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00115386 */
#define NEXT_TERRAIN_KIND                                                                                              \
    ReadBoundedTerrainBaseKind(Slots[ActorIndex].TileX + CONTROL_DELTAS[Direction].X,                                  \
                               Slots[ActorIndex].TileY + CONTROL_DELTAS[Direction].Y)
/* FRAME 4 */
uint8_t IsNextActorStepBlocked(uint16_t Direction, uint16_t ActorIndex)
{ /* the next tile holds an actor whose state does not let this one pass */
    uint8_t Result;
    Result = 0;
    if (NEXT_TILE(PrimaryActorTileStateMap) != 0xFF || NEXT_TILE(SecondaryActorTileStateMap) != 0xFF) {
        switch (Slots[ActorIndex].KindSpecificState) {
            case 0:
            case 9:
            case 10:
            case 12:
            case 16:
            case 22:
                if (NEXT_TERRAIN_KIND == 18 || NEXT_TERRAIN_KIND == 33) {
                    if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 6, 17, 23) == 0)
                        Result = 1;
                } else if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 13, 17, 23) == 0)
                    Result = 1;
                break;
            case 1:
            case 5:
            case 6:
            case 13:
            case 17:
            case 23:
                if (NEXT_TERRAIN_KIND == 20 || NEXT_TERRAIN_KIND == 35) {
                    if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 10, 16, 22) == 0)
                        Result = 1;
                } else if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 12, 16, 22) == 0)
                    Result = 1;
                break;
            case 2:
            case 4:
            case 11:
            case 14:
            case 19:
            case 21:
                if (NEXT_TERRAIN_KIND == 19 || NEXT_TERRAIN_KIND == 34) {
                    if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 8, 18, 20) == 0)
                        Result = 1;
                } else if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 15, 18, 20) == 0)
                    Result = 1;
                break;
            case 3:
            case 7:
            case 8:
            case 15:
            case 18:
            case 20:
                if (NEXT_TERRAIN_KIND == 17 || NEXT_TERRAIN_KIND == 32) {
                    if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 4, 19, 21) == 0)
                        Result = 1;
                } else if (NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 14, 19, 21) == 0)
                    Result = 1;
                break;
        }
    }
    return Result;
}
#undef NEXT_TERRAIN_KIND
#undef NEXT_TILE
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011571e */
/* the actor's tile in Map; Delphi loads the column index into DX first */
#define ACTOR_TILE(Map) MAP_CELL(Map, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY)
#define CLEAR_ACTOR_STATE(Map)                                                                                         \
    if (RIGHT_FIRST(_CX, ACTOR_TILE(Map), ==, Slots[ActorIndex].KindSpecificState))                                    \
    ACTOR_TILE(Map) = 255
void ClearActorTileLayers(uint16_t ActorIndex)
{ /* the two conditional clears are overwritten below */
    CLEAR_ACTOR_STATE(PrimaryActorTileStateMap);
    CLEAR_ACTOR_STATE(SecondaryActorTileStateMap);
    ACTOR_TILE(PrimaryActorTileStateMap) = 255;
    ACTOR_TILE(SecondaryActorTileStateMap) = 255;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00115e73 */
#define PLACE_ACTOR_STATE(Map) (_CL = LOW_BYTE(Slots[ActorIndex].KindSpecificState), ACTOR_TILE(Map) = _CL)
void PlaceActorStateInTileLayer(uint16_t ActorIndex)
{
    if (ACTOR_TILE(PrimaryActorTileStateMap) == 255)
        PLACE_ACTOR_STATE(PrimaryActorTileStateMap);
    else if (ACTOR_TILE(SecondaryActorTileStateMap) == 255)
        PLACE_ACTOR_STATE(SecondaryActorTileStateMap);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00116769 */
void UpdateActorMotionForTerrain(uint16_t ActorIndex, uint16_t MotionState, uint16_t Direction)
{
    if (MatchesActorStepTerrain(Direction, ActorIndex) == 0) {
        _AX = MotionState;
        if (_AX == 5 || _AX == 7 || _AX == 9 || _AX == 11) {
            if (Random(100) < 60) {
                ClearActorTileLayers(ActorIndex);
                Slots[ActorIndex].KindSpecificState = MotionState;
                PlaceActorStateInTileLayer(ActorIndex);
            }
        } else {
            ClearActorTileLayers(ActorIndex);
            Slots[ActorIndex].KindSpecificState = MotionState;
            PlaceActorStateInTileLayer(ActorIndex);
        }
    } else if ((MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) == 0xFF &&
                (_CX = Slots[ActorIndex].KindSpecificState,
                 MAP_CELL(SecondaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY)) == (int)_CX) ||
               (MAP_CELL(SecondaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) == 0xFF &&
                (_CX = Slots[ActorIndex].KindSpecificState,
                 MAP_CELL(PrimaryActorTileStateMap, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY)) == (int)_CX)) {
        if (Random(100) < 50) {
            ClearActorTileLayers(ActorIndex);
            Slots[ActorIndex].KindSpecificState = MotionState;
            PlaceActorStateInTileLayer(ActorIndex);
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00116975 */
/* FRAME 18 */
void ClearTileActorsAndSpawnDemolition(int TileY, int TileX)
{
    uint16_t SlotIndex;
    TPoint Origin;
    int CellY, CellX, OffsetX, OffsetY, LastOffsetX, LastOffsetY;
    for (SlotIndex = 36;; SlotIndex++) {
        if (Slots[SlotIndex].TileX == TileX && Slots[SlotIndex].TileY == TileY)
            RemoveActorSlot(SlotIndex);
        if (SlotIndex == 1600)
            break;
    }
    if (ReadBoundedStructureTileKind(TileX, TileY) < 0xFF && ReadBoundedStructureTileKind(TileX, TileY) != 12) {
        NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Origin);
        PreviewKindStorage = ReadBoundedStructureTileKind(Origin.X, Origin.Y);
        LastOffsetX = Footprints[PreviewKindStorage].Width - 1;
        OffsetX = 0;
        if (OffsetX > LastOffsetX)
            return;
        for (;; OffsetX++) {
            LastOffsetY = Footprints[PreviewKindStorage].Height - 1;
            OffsetY = 0;
            if (OffsetY > LastOffsetY)
                goto next_column;
            for (;; OffsetY++) {
                CellX = Origin.X + OffsetX;
                CellY = Origin.Y + OffsetY;
                SpawnActorAtPosition(MAKE_LONG(CellX, CellY), 37);
                PrimaryActorTileStateMap[CellX][CellY] = 0xFF;
                SecondaryActorTileStateMap[CellX][CellY] = 0xFF;
                for (SlotIndex = 36;; SlotIndex++) {
                    if ((_DX = Origin.X + OffsetX, Slots[SlotIndex].TileX) == (int)_DX &&
                        (_DX = Origin.Y + OffsetY, Slots[SlotIndex].TileY) == (int)_DX) {
                        _AL = Slots[SlotIndex].Kind;
                        if (_AL == 7 || _AL == 10 || _AL == 8 || _AL == 11 || _AL == 9 || _AL == 12) {
                            if (Slots[SlotIndex].SkipOcclusionAndTileCleanup == 0) {
                                Slots[SlotIndex].Kind = 0;
                                MAP_CELL(PrimaryActorTileStateMap, Slots[SlotIndex].TileX, Slots[SlotIndex].TileY) =
                                    0xFF;
                                MAP_CELL(SecondaryActorTileStateMap, Slots[SlotIndex].TileX, Slots[SlotIndex].TileY) =
                                    0xFF;
                            }
                        } else if (_AL == 25 || _AL == 37 || _AL == 1)
                            ;
                        else
                            Slots[SlotIndex].Kind = 0;
                    }
                    if (SlotIndex == 1600)
                        break;
                }
                if (OffsetY == LastOffsetY)
                    break;
            }
        next_column:
            if (OffsetX == LastOffsetX)
                break;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116bac */
/* FRAME 2 */
void RemoveConstructionSiteActorsInFootprint(int TileY, int TileX, uint8_t TileKind)
{
    uint16_t SlotIndex;
    for (SlotIndex = 47;; SlotIndex++) {
        if ((int)Slots[SlotIndex].TileX >= TileX &&
            RIGHT_FIRST(_DX, (int)Slots[SlotIndex].TileX, <, Footprints[TileKind].Width + TileX) &&
            (int)Slots[SlotIndex].TileY >= TileY &&
            RIGHT_FIRST(_DX, (int)Slots[SlotIndex].TileY, <, Footprints[TileKind].Height + TileY) &&
            Slots[SlotIndex].Kind == CONSTRUCTION_SITE_ACTOR)
            RemoveActorSlot(SlotIndex);
        if (SlotIndex == 1400)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116c5a */
/* FRAME 2 */
void ClearToolPreviewActorSlots(uint16_t UnusedFirst, uint16_t UnusedSecond)
{
    uint16_t SlotIndex;
    for (SlotIndex = 0;; SlotIndex++) {
        ToolPreviewSlots[SlotIndex].Kind = 0;
        if (SlotIndex == 35)
            break;
    }
    ToolPreviewActorCount = 0;
    PreviewKindStorage = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116c8b */
/* FRAME 2 */
void ClearToolPreviewActors(void)
{
    uint16_t SlotIndex;
    for (SlotIndex = 0;; SlotIndex++) {
        ToolPreviewSlots[SlotIndex].Kind = 0;
        if (SlotIndex == 35)
            break;
    }
    ToolPreviewActorCount = 0;
    PreviewKindStorage = 0;
}
#endif
#ifdef SPLICE
/* ADDRESS: MAIN 0x00117ee3 */
/* FRAME 4 */
void HideFilteredActorKinds(void)
{
    int ActorIndex, Limit;
    Limit = ActorSlotHighWater;
    _AX = 47; /* ActorSlotHighWaterStart */
    if ((int)_AX > Limit)
        goto e;
    ActorIndex = _AX;
    goto body;
next:
    ActorIndex++;
body:
    _AL = Slots[ActorIndex].Kind;
    if (_AL == 6)
        goto keep;
    if (_AL == 42)
        goto keep;
    if (_AL == 70)
        goto keep;
    if (_AL == 1)
        goto keep;
    if (_AL == 25)
        goto keep;
    if (_AL == 37)
        goto keep;
    if (_AL == 43)
        goto keep;
    if (_AL == 44)
        goto keep;
    if (_AL != 45)
        goto other;
keep:
    goto cont;
other:
    Slots[ActorIndex].Visible = 0;
cont:
    if (ActorIndex != Limit)
        goto next;
e:;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00117f4a */
/* FRAME 4 */
void ShowFilteredActorKinds(void)
{
    int ActorIndex, Limit;
    Limit = ActorSlotHighWater;
    _AX = 47; /* ActorSlotHighWaterStart */
    if ((int)_AX > Limit)
        goto e;
    ActorIndex = _AX;
    goto body;
next:
    ActorIndex++;
body:
    _AL = Slots[ActorIndex].Kind;
    if (_AL == 6)
        goto keep;
    if (_AL == 42)
        goto keep;
    if (_AL == 70)
        goto keep;
    if (_AL == 1)
        goto keep;
    if (_AL == 25)
        goto keep;
    if (_AL == 37)
        goto keep;
    if (_AL == 43)
        goto keep;
    if (_AL == 44)
        goto keep;
    if (_AL != 45)
        goto other;
keep:
    goto cont;
other:
    Slots[ActorIndex].Visible = 1;
cont:
    if (ActorIndex != Limit)
        goto next;
e:;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001188bb */
void ReleaseAnimationSubsystem(void)
{
    FreeMem(*(TObject NEAR *)&Slots, 0xFA28);
    FreeMem(ActorSpriteMetricsTablePtr, 0x3AB2);
    FreeMem(ActorFrameTable, 0x1D60);
    FreeMem(*(TObject NEAR *)&PrimaryActorTileStateMap, 0xF619);
    FreeMem(*(TObject NEAR *)&SecondaryActorTileStateMap, 0xF619);
    FreeMem(TerrainTransitionsPtr, 0x194);
    FreeMem(ActorCoordinateFrameTablePtr, 0xBA0);
    FreeMem(*(TObject NEAR *)&VisibleActorsPtr, 0x258C);
    FreeMem(CompactActorFrameTablePtr, 0x300);
}
#endif
