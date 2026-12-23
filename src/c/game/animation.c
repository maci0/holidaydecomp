/* ANIM.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/map_render.h"
#include "game/map_queries.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "game/animation.h"

#define CONSTRUCTION_SITE_ACTOR 38 /* MAP.ConstructionSiteActorKind */

/* Table[MapFacing][Structure - First] of a table of points, as FACING_CELL */
#ifdef __BORLANDC__
#define FACING_POINT(Table, Structure, First)                                                                          \
    (*(TPoint NEAR *)(_DX = (Structure) << 2,                                                                          \
                      &((uint8_t NEAR *)&(Table)[0][-(First)])[MapFacing * sizeof((Table)[0]) + _DX]))
#else
#define FACING_POINT(Table, Structure, First) ((Table)[MapFacing][(Structure) - (First)])
#endif
/* the first sprite of a kind from 53 on */
#ifdef __BORLANDC__
#define FACING_SPRITE_BASE(Kind)                                                                                       \
    (_DX = (Kind) << 1, *(int NEAR *)&((uint8_t NEAR *)&FacingSpriteBases[0][-53])[MapFacing * 12 + _DX])
#else
#define FACING_SPRITE_BASE(Kind) FacingSpriteBases[MapFacing][(Kind) - 53]
#endif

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00112d2a */
/* FRAME 10 */
uint8_t RemoveOriginLinkedActors(uint16_t OriginY, uint16_t OriginX)
{
    struct {
        TObjectSlotView *With; /* with Slots^[ActorIndex] */
        int Limit, ActorIndex;
        uint8_t Unused, Result;
    } L;
    L.Result = 0;
    L.Limit = ActorSlotHighWater;
    L.ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
    if (L.ActorIndex <= L.Limit) {
        for (;; L.ActorIndex++) {
            L.With = &Slots[L.ActorIndex];
            _AL = L.With->Kind;
            if (_AL == 17 || _AL == 18 || _AL == 19 || _AL == 20 || _AL == 21 || _AL == 22) {
                if (UNFOLDED(OriginX) == L.With->OriginTileX && UNFOLDED(OriginY) == L.With->OriginTileY) {
                    ClearActorTransitionTileLayers(L.ActorIndex);
                    RemoveActorSlot(L.ActorIndex);
                    L.Result = 1;
                }
            } else if (_AL == 32 || _AL == 33) {
                if (UNFOLDED(OriginX) == L.With->OriginTileX && UNFOLDED(OriginY) == L.With->OriginTileY) {
                    MAP_CELL(PrimaryActorTileStateMap, L.With->TileX, L.With->TileY) = 255;
                    RemoveActorSlot(L.ActorIndex);
                    L.Result = 1;
                }
            }
            if (L.ActorIndex == L.Limit)
                break;
        }
    }
    return L.Result;
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001130ba */
#define VIEW_TILE_X ((int)Slots[ActorIndex].TileX - ViewportOriginXSigned)
#define VIEW_TILE_Y ((int)Slots[ActorIndex].TileY - ViewportOriginYSigned)
/* rounded down for the negative columns left of the view */
#define HALVED_COLUMN(Sum) (((Sum) + 1000) / 2 - 500)
/* IF CHAIN */
void NEAR ProjectActorToScreenCoords(int *ScreenX, int *ScreenY, uint16_t ActorIndex)
{
    _AL = MapFacing;
    if (_AL == 0) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_TILE_X, -, VIEW_TILE_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_TILE_X, +, VIEW_TILE_Y);
        ProjectedPixelY = ProjectedTileRow << 4;
        ProjectedPixelX = RIGHT_FIRST(_DX, ProjectedTileColumn << 6, +, (ProjectedTileRow & 1) << 5);
        *ScreenX = RIGHT_FIRST(_DX, Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32, +, ViewportParityBias << 5);
        *ScreenY = Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset;
    } else if (_AL == 2) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_TILE_X, -, VIEW_TILE_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_TILE_X, +, VIEW_TILE_Y);
        ProjectedTileColumn = 10 - ProjectedTileColumn;
        ProjectedTileRow = 26 - ProjectedTileRow;
        ProjectedPixelY = ProjectedTileRow << 4;
        ProjectedPixelX = RIGHT_FIRST(_DX, ProjectedTileColumn << 6, -, (ProjectedTileRow & 1) << 5);
        *ScreenX = RIGHT_FIRST(_DX, Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32, -, ViewportParityBias << 5);
        *ScreenY = Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset;
    } else if (_AL == 3) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_TILE_X, +, VIEW_TILE_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_TILE_X, -, VIEW_TILE_Y);
        ProjectedTileColumn = 13 - ProjectedTileColumn;
        ProjectedPixelY = ProjectedTileRow << 4;
        ProjectedPixelX = RIGHT_FIRST(_DX, ProjectedTileColumn << 6, -, (ProjectedTileRow & 1) << 5);
        *ScreenX = Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32;
        *ScreenY = RIGHT_FIRST(_DX, Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset, +,
                               ViewportParityBias << 4);
    } else if (_AL == 1) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_TILE_X, +, VIEW_TILE_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_TILE_X, -, VIEW_TILE_Y);
        ProjectedTileRow = 19 - ProjectedTileRow;
        ProjectedPixelY = ProjectedTileRow << 4;
        ProjectedPixelX =
            RIGHT_FIRST(_DX, ProjectedTileColumn << 6, +, RIGHT_FIRST(_DX, 1, -, ProjectedTileRow & 1) << 5);
        *ScreenX = Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32;
        *ScreenY = RIGHT_FIRST(_DX, Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset, +,
                               (1 - ViewportParityBias) << 4);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00113727 */
/* FRAME 14 */
void NEAR SortVisibleActorSlots(void)
{
    int SortPass, EntryIndex;
    struct {
        uint16_t Unused, ActorIndex;
        int Key;
    } Saved;
    int LastPass;
    LastPass = VisibleActorCount - 1;
    SortPass = 1;
    if (SortPass <= LastPass) {
        for (;; SortPass++) {
            int LastEntry;
            LastEntry = VisibleActorCount - 1;
            EntryIndex = 1;
            if (EntryIndex <= LastEntry) {
                for (;; EntryIndex++) {
                    if ((_DX = VisibleActorsPtr[EntryIndex + 1].Key, (int)VisibleActorsPtr[EntryIndex].Key) >
                        (int)_DX) {
                        Saved.Key = VisibleActorsPtr[EntryIndex].Key;
                        Saved.ActorIndex = VisibleActorsPtr[EntryIndex].ActorIndex;
                        _DX = VisibleActorsPtr[EntryIndex + 1].Key;
                        VisibleActorsPtr[EntryIndex].Key = _DX;
                        _DX = VisibleActorsPtr[EntryIndex + 1].ActorIndex;
                        VisibleActorsPtr[EntryIndex].ActorIndex = _DX;
                        _DX = Saved.Key;
                        VisibleActorsPtr[EntryIndex + 1].Key = _DX;
                        _DX = Saved.ActorIndex;
                        VisibleActorsPtr[EntryIndex + 1].ActorIndex = _DX;
                    }
                    if (EntryIndex == LastEntry)
                        break;
                }
            }
            if (SortPass == LastPass)
                break;
        }
    }
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001138c4 */
/* FRAME 6 */
void RenderSortedVisibleActors(void)
{
    struct {
        uint16_t Unused;
        int SortedIndex;
    } L; /* Delphi frame: [bp-4], [bp-2] */
    if ((int)VisibleActorCount > 0) {
        int LastEntry;
        LastEntry = VisibleActorCount;
        L.SortedIndex = 1;
        if (L.SortedIndex <= LastEntry) {
            for (;; L.SortedIndex++) {
                if (Slots[VisibleActorsPtr[L.SortedIndex].ActorIndex].Visible != 0)
                    DrawSceneSprite(
                        VisibleActorsPtr[L.SortedIndex].ActorIndex,
                        Slots[VisibleActorsPtr[L.SortedIndex].ActorIndex].TileX,
                        Slots[VisibleActorsPtr[L.SortedIndex].ActorIndex].TileY,
                        (uint8_t)(Slots[VisibleActorsPtr[L.SortedIndex].ActorIndex].SkipOcclusionAndTileCleanup == 0),
                        5, 2, 1);
                if (L.SortedIndex == LastEntry)
                    break;
            }
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00114ae2 */
/* Kinds 17..22 occupy their tile's state map entry; any other kind conflicts with an actor of its kind there. */
/* FRAME 6 */
uint8_t HasActorSpawnConflict(uint16_t TileY, uint16_t TileX, uint16_t Kind, uint16_t Unused)
{
    uint8_t Result;
    int ActorIndex, Limit;
    Result = 0;
    switch (Kind) {
        case 17:
        case 18:
        case 19:
        case 20:
        case 21:
        case 22:
            if (PrimaryActorTileStateMap[TileX][TileY] != 255 || SecondaryActorTileStateMap[TileX][TileY] != 255)
                Result = 1;
            break;
        default:
            Limit = ActorSlotHighWater;
            ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
            if (ActorIndex <= Limit) {
                for (;; ActorIndex++) {
                    if (Slots[ActorIndex].Kind == Kind && Slots[ActorIndex].TileX == TileX &&
                        Slots[ActorIndex].TileY == TileY)
                        Result = 1;
                    if (ActorIndex == Limit)
                        break;
                }
            }
            break;
    }
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114b93 */
/* FRAME 6 */
uint8_t HasAnyActorAtTile(uint16_t TileY, uint16_t TileX)
{
    uint8_t Result;
    int ActorIndex, Limit;
    Result = 0;
    Limit = ActorSlotHighWater;
    ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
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
/* ADDRESS: MAIN 0x00114c55 */
/* Table[MapFacing][Col], the column's offset formed first, as Delphi does, and held in DX */
#ifdef __BORLANDC__
#define FACING_CELL(Table, Col)                                                                                        \
    (_DX = (Col) << 1, *(int NEAR *)&((uint8_t NEAR *)(Table))[MapFacing * sizeof((Table)[0]) + _DX])
#else
#define FACING_CELL(Table, Col) ((Table)[MapFacing][Col])
#endif
#define ROAD_FRAME(Row, Register)                                                                                      \
    FAR_CELL(TByteAnimationFrame, ActorFrames, Row, (uint16_t)Slots[ActorIndex].KindSpecificValue, Register)
/* FRAME 2 */
void UpdateRoadTrafficSpriteOffsets(uint16_t ActorIndex)
{
    int TerrainKind;
    _DX = (_CX = (Slots[ActorIndex].Kind - 17) * 8,
           FACING_CELL(SpriteOffsets, ROAD_FRAME(Slots[ActorIndex].KindSpecificState, _DX).Direction) + 155 + _CX);
    Slots[ActorIndex].SpriteIndex = _DX;
    ActorSpriteHalfWidth = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2;
    _DX = ROAD_FRAME(FACING_CELL(FacingFrameRows, Slots[ActorIndex].KindSpecificState), _CX).X - ActorSpriteHalfWidth;
    Slots[ActorIndex].PixelOffsetX = _DX;
    _DX = ROAD_FRAME(FACING_CELL(FacingFrameRows, Slots[ActorIndex].KindSpecificState), _CX).Y - SpriteHalfHeight;
    Slots[ActorIndex].PixelOffsetY = _DX;
    TerrainKind = ReadBoundedTerrainBaseKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY);
    if (TerrainKind == 96 || TerrainKind == 97 || TerrainKind == 99 || TerrainKind == 100) {
        _DX = Slots[ActorIndex].PixelOffsetY - 9;
        Slots[ActorIndex].PixelOffsetY = _DX;
    }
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00115841 */
/* clears the actor's own state from one tile of both layers, then the tile whatever it holds */
#define CLEAR_LAYERS(X, Y)                                                                                             \
    if (WORD_RIGHT_FIRST(_CX, MAP_CELL(PrimaryActorTileStateMap, X, Y), ==, Slots[ActorIndex].KindSpecificState))      \
        MAP_CELL(PrimaryActorTileStateMap, X, Y) = 0xFF;                                                               \
    if (WORD_RIGHT_FIRST(_CX, MAP_CELL(SecondaryActorTileStateMap, X, Y), ==, Slots[ActorIndex].KindSpecificState))    \
        MAP_CELL(SecondaryActorTileStateMap, X, Y) = 0xFF;                                                             \
    MAP_CELL(PrimaryActorTileStateMap, X, Y) = 0xFF;                                                                   \
    MAP_CELL(SecondaryActorTileStateMap, X, Y) = 0xFF
/* IF CHAIN */
void ClearActorTransitionTileLayers(uint16_t ActorIndex)
{
    _AL = ROAD_FRAME(Slots[ActorIndex].KindSpecificState, _DX).StepAction;
    if (_AL == 10) {
        CLEAR_LAYERS(Slots[ActorIndex].TileX + 1, Slots[ActorIndex].TileY);
    } else if (_AL == 11) {
        CLEAR_LAYERS(Slots[ActorIndex].TileX - 1, Slots[ActorIndex].TileY);
    } else if (_AL == 12) {
        CLEAR_LAYERS(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY - 1);
    } else if (_AL == 13) {
        CLEAR_LAYERS(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY + 1);
    } else {
        CLEAR_LAYERS(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY);
    }
}
#endif
#pragma option -O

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
/* ADDRESS: MAIN 0x00115f3e */
#define NEXT_X (Slots[ActorIndex].TileX + CONTROL_DELTAS[Direction].X)
#define NEXT_Y (Slots[ActorIndex].TileY + CONTROL_DELTAS[Direction].Y)
/* a road's next tile takes the state of the path leading on in direction Step */
#define RESERVE_NEXT_TILE(Map, Step)                                                                                   \
    if (ReadBoundedTerrainBaseKind(NEXT_X, NEXT_Y) >= FIRST_ROAD_TERRAIN) {                                            \
        _CL = NextPathStates[ReadBoundedTerrainBaseKind(NEXT_X, NEXT_Y) - FIRST_ROAD_TERRAIN][Step];                   \
        _DX = NEXT_Y;                                                                                                  \
        Map[NEXT_X][_DX] = _CL;                                                                                        \
    }
#define RESERVE_IN_DIRECTION(Map)                                                                                      \
    _AX = Direction;                                                                                                   \
    if (_AX == 0) {                                                                                                    \
        RESERVE_NEXT_TILE(Map, 0);                                                                                     \
    } else if (_AX == 1) {                                                                                             \
        RESERVE_NEXT_TILE(Map, 1);                                                                                     \
    } else if (_AX == 2) {                                                                                             \
        RESERVE_NEXT_TILE(Map, 2);                                                                                     \
    } else if (_AX == 3) {                                                                                             \
        RESERVE_NEXT_TILE(Map, 3);                                                                                     \
    }
#define ACTOR_TILE(Map) MAP_CELL(Map, Slots[ActorIndex].TileX, Slots[ActorIndex].TileY)
#define HOLDS_ACTOR_STATE(Map) ((_CX = Slots[ActorIndex].KindSpecificState, ACTOR_TILE(Map)) == _CX)
/* moves an actor's tile reservation one step on, in the first layer free there */
/* FRAME 2 */
/* IF CHAIN */
void ReserveNextActorTileState(uint16_t ActorIndex, uint16_t Direction)
{
    if (NEXT_TILE(PrimaryActorTileStateMap) == 255) {
        RESERVE_IN_DIRECTION(PrimaryActorTileStateMap);
    } else if (NEXT_TILE(SecondaryActorTileStateMap) == 255) {
        RESERVE_IN_DIRECTION(SecondaryActorTileStateMap);
    }
    ACTOR_TILE(PrimaryActorTileStateMap) = 255;
    ACTOR_TILE(SecondaryActorTileStateMap) = 255;
    /* Both layers hold 255 here, so this only writes 255 again; the original does it too. */
    if (HOLDS_ACTOR_STATE(PrimaryActorTileStateMap))
        ACTOR_TILE(PrimaryActorTileStateMap) = 255;
    else if (HOLDS_ACTOR_STATE(SecondaryActorTileStateMap))
        ACTOR_TILE(SecondaryActorTileStateMap) = 255;
}
#undef NEXT_TILE
#endif
#pragma option -O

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x001168f1 */
/* ARM CALLS */
void PlayActorSoundWithRemovalChance(uint16_t ActorIndex)
{
    if (Random(100) == 1)
        RemoveActorSlot(ActorIndex);
    switch (Slots[ActorIndex].Kind) {
        case 21:
        case 22:
            _AX = Random(3);
            if (_AX == 0)
                PlaySoundEffect(2);
            else if (_AX == 1)
                PlaySoundEffect(15);
            else if (_AX == 2)
                PlaySoundEffect(44);
            break;
        case 17:
            PlaySoundEffect(4);
            break;
        case 18:
            PlaySoundEffect(43);
            break;
        case 19:
        case 20:
            PlaySoundEffect(3);
            break;
    }
}
#endif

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
    for (SlotIndex = ACTOR_SLOT_HIGH_WATER_START;; SlotIndex++) {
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
#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00116cba */
#define COMPACT_FRAME(Row, Register)                                                                                   \
    FAR_CELL(TAnimationFrame, CompactActorFrames, Row, (uint16_t)Slots[ActorIndex].KindSpecificValue, Register)
#define FACED_SPRITE(FirstSprite)                                                                                      \
    (FACING_CELL(SpriteOffsets, COMPACT_FRAME(Slots[ActorIndex].KindSpecificSelector, _DX).Direction) + (FirstSprite))
#define FACED_FRAME COMPACT_FRAME(FACING_CELL(SpriteOffsets, Slots[ActorIndex].KindSpecificSelector), _CX)
/* IF CHAIN */
void UpdateHarborActorSpriteOffsets(uint16_t ActorIndex)
{
    _AL = Slots[ActorIndex].Kind;
    if (_AL == 34) {
        _DX = FACED_SPRITE(307);
        Slots[ActorIndex].SpriteIndex = _DX;
    } else if (_AL == 35) {
        _DX = (_AX = FACED_SPRITE(307), _AX + 8);
        Slots[ActorIndex].SpriteIndex = _DX;
    } else if (_AL == 36) {
        _DX = (_AX = FACED_SPRITE(307), _AX + 16);
        Slots[ActorIndex].SpriteIndex = _DX;
    }
    ActorSpriteHalfWidth = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2;
    _DX = FACED_FRAME.X - ActorSpriteHalfWidth;
    Slots[ActorIndex].PixelOffsetX = _DX;
    _DX = FACED_FRAME.Y - SpriteHalfHeight;
    Slots[ActorIndex].PixelOffsetY = _DX;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00116ee7 */
/* IF CHAIN */
void UpdateSurfChampionshipSpriteOffsets(uint16_t ActorIndex)
{
    _AL = Slots[ActorIndex].Kind;
    if (_AL == 32) {
        _DX = FACED_SPRITE(291);
        Slots[ActorIndex].SpriteIndex = _DX;
    } else if (_AL == 33) {
        _DX = (_AX = FACED_SPRITE(291), _AX + 8);
        Slots[ActorIndex].SpriteIndex = _DX;
    }
    _DX = (_SI = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2, FACED_FRAME.X - (int)_SI);
    Slots[ActorIndex].PixelOffsetX = _DX;
    _DX = (_SI = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2, FACED_FRAME.Y - (int)_SI);
    Slots[ActorIndex].PixelOffsetY = _DX;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001170ab */
/* the sprite FirstSprite further than a frame's heading as the view shows it, and one of a later phase */
#define HEADED_SPRITE(Frame, FirstSprite) (FACING_CELL(SpriteOffsets, (Frame).Direction) + (FirstSprite))
#define LATER_PHASE(Sprite, Offset) (_AX = (Sprite), _AX + (Offset))
#define SHOW_PLANE(Frame)                                                                                              \
    _DX = HEADED_SPRITE(Frame, 107);                                                                                   \
    Slots[ActorIndex].SpriteIndex = _DX;                                                                               \
    _DX = HEADED_SPRITE(Frame, 131);                                                                                   \
    Slots[ActorIndex + 100].SpriteIndex = _DX
#define SHOW_LATER_PLANE(Frame, Offset)                                                                                \
    _DX = LATER_PHASE(HEADED_SPRITE(Frame, 107), Offset);                                                              \
    Slots[ActorIndex].SpriteIndex = _DX;                                                                               \
    _DX = LATER_PHASE(HEADED_SPRITE(Frame, 131), Offset);                                                              \
    Slots[ActorIndex + 100].SpriteIndex = _DX
#define FLIGHT_FRAME                                                                                                   \
    FAR_CELL(TAnimationFrame, CoordinateFrames, Slots[ActorIndex].KindSpecificState,                                   \
             (uint16_t)Slots[ActorIndex].KindSpecificValue, _DX)
/* IF CHAIN */
void NEAR UpdatePlaneAndShadowSprites(uint16_t ActorIndex)
{
    _AX = Slots[ActorIndex].KindSpecificSelector;
    if (_AX == 27) {
        _AL = Slots[ActorIndex].Kind;
        if (_AL == 7) {
            SHOW_PLANE(CoordinateFrames[10][0]);
        } else if (_AL == 8) {
            SHOW_LATER_PLANE(CoordinateFrames[10][0], 8);
        } else if (_AL == 9) {
            SHOW_LATER_PLANE(CoordinateFrames[10][0], 16);
        }
    } else if (_AX == 35) {
        _AL = Slots[ActorIndex].Kind;
        if (_AL == 7) {
            SHOW_PLANE(CoordinateFrames[13][0]);
        } else if (_AL == 8) {
            SHOW_LATER_PLANE(CoordinateFrames[13][0], 8);
        } else if (_AL == 9) {
            SHOW_LATER_PLANE(CoordinateFrames[13][0], 16);
        }
    } else {
        _AL = Slots[ActorIndex].Kind;
        if (_AL == 7) {
            SHOW_PLANE(FLIGHT_FRAME);
        } else if (_AL == 8) {
            SHOW_LATER_PLANE(FLIGHT_FRAME, 8);
        } else if (_AL == 9) {
            SHOW_LATER_PLANE(FLIGHT_FRAME, 16);
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001175de */
#define VIEWED_FRAME                                                                                                   \
    FAR_CELL(TAnimationFrame, CoordinateFrames, FACING_CELL(MotionRows, Slots[ActorIndex].KindSpecificSelector),       \
             (uint16_t)Slots[ActorIndex].KindSpecificValue, _CX)
/* KindSpecificTailWord is the height above the ground */
#define FLYING_OFFSET_Y                                                                                                \
    (WORD_SUM(GetMaxCellHeight(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY),                                      \
              (_SI = Slots[ActorIndex].KindSpecificTailWord, VIEWED_FRAME.Y - (int)_SI - 5)) -                         \
     SpriteHalfHeight)
void UpdateHelicopterSpritesAndOffsets(uint16_t ActorIndex)
{
    _DX = LONG_SUM(
        LONG_PRODUCT(
            8, LONG_SUM((int32_t)(int)Slots[ActorIndex].KindSpecificTailWord, Slots[ActorIndex].KindSpecificValue) & 1),
        (int32_t)FACED_SPRITE(408));
    Slots[ActorIndex].SpriteIndex = _DX;
    ActorSpriteHalfWidth = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2;
    _DX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    Slots[ActorIndex].PixelOffsetX = _DX;
    if (Slots[ActorIndex].KindSpecificFirstWord == 1) { /* both arms are the same in the original too */
        _DX = FLYING_OFFSET_Y;
        Slots[ActorIndex].PixelOffsetY = _DX;
    } else {
        _DX = FLYING_OFFSET_Y;
        Slots[ActorIndex].PixelOffsetY = _DX;
    }
    _DX = LATER_PHASE(FACED_SPRITE(408), 16);
    Slots[ActorIndex + 100].SpriteIndex = _DX;
    _DX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    Slots[ActorIndex + 100].PixelOffsetX = _DX;
    _DX = VIEWED_FRAME.Y - SpriteHalfHeight + 5;
    Slots[ActorIndex + 100].PixelOffsetY = _DX;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00117a14 */
#define PLACE_ACTOR_AT_VIEW_CORNER(Corner)                                                                             \
    NormalizeMapPoint(POINT_BITS(Slots[ActorIndex].TileX), &Origin);                                                   \
    _DX = FacingOffsets[MapFacing][Corner].X + Origin.X;                                                               \
    Slots[ActorIndex].TileX = _DX;                                                                                     \
    _DX = FacingOffsets[MapFacing][Corner].Y + Origin.Y;                                                               \
    Slots[ActorIndex].TileY = _DX
#define PLACE_ACTOR_BY_STRUCTURE(Table, First)                                                                         \
    NormalizeMapPoint(POINT_BITS(Slots[ActorIndex].TileX), &Origin);                                                   \
    RotatedX =                                                                                                         \
        FACING_POINT(Table, ReadBoundedStructureTileKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY), First).X + \
        Origin.X;                                                                                                      \
    RotatedY =                                                                                                         \
        FACING_POINT(Table, ReadBoundedStructureTileKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY), First).Y + \
        Origin.Y;                                                                                                      \
    _DX = RotatedX;                                                                                                    \
    Slots[ActorIndex].TileX = _DX;                                                                                     \
    _DX = RotatedY;                                                                                                    \
    Slots[ActorIndex].TileY = _DX
#define SHOW_FACING_SPRITE                                                                                             \
    _DX = (_CX = Slots[ActorIndex].KindSpecificState, FACING_SPRITE_BASE(Slots[ActorIndex].Kind) + (int)_CX);          \
    Slots[ActorIndex].SpriteIndex = _DX
/* FRAME 10 */
void NEAR RefreshActorsForViewRotation(void)
{
    uint16_t ActorIndex;
    TPoint Origin;
    int RotatedY, RotatedX;
    for (ActorIndex = 0;; ActorIndex++) {
        switch (Slots[ActorIndex].Kind) {
            case 26:
            case 27:
            case 40:
            case 49:
            case 59:
            case 63:
            case 68:
            case 69:
            case 71:
            case 72:
            case 73:
            case 74:
            case 75:
            case 76:
                PLACE_ACTOR_AT_VIEW_CORNER(0);
                break;
            case 28:
            case 29:
            case 30:
            case 31:
            case 50:
            case 52:
            case 60:
            case 61:
            case 64:
            case 77:
            case 78:
            case 79:
            case 80:
                PLACE_ACTOR_AT_VIEW_CORNER(1);
                break;
            case 62:
                PLACE_ACTOR_AT_VIEW_CORNER(2);
                break;
            case 42:
            case 70:
                _DX = (uint16_t)GetRotatedSlopeKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) + 380;
                Slots[ActorIndex].SpriteIndex = _DX;
                break;
            case 17:
            case 18:
            case 19:
            case 20:
            case 21:
            case 22:
                UpdateRoadTrafficSpriteOffsets(ActorIndex);
                break;
            case 32:
            case 33:
                UpdateSurfChampionshipSpriteOffsets(ActorIndex);
                break;
            case 34:
            case 35:
            case 36:
                UpdateHarborActorSpriteOffsets(ActorIndex);
                break;
            case 7:
            case 8:
            case 9:
                UpdatePlaneAndShadowSprites(ActorIndex);
                break;
            case 46: /* a helicopter */
                UpdateHelicopterSpritesAndOffsets(ActorIndex);
                break;
            case 53:
                UpdateActorNegativeYOffsets(ActorIndex);
                SHOW_FACING_SPRITE;
                break;
            case 54:
                UpdateActorNegativeXOffsets(ActorIndex);
                SHOW_FACING_SPRITE;
                break;
            case 55:
                UpdateActorTwoStepNegativeYOffsets(ActorIndex);
                SHOW_FACING_SPRITE;
                break;
            case 56:
                UpdateActorTwoStepNegativeXOffsets(ActorIndex);
                SHOW_FACING_SPRITE;
                break;
            case 57:
                SHOW_FACING_SPRITE;
                break;
            case 58:
                SHOW_FACING_SPRITE;
                break;
            case 51:
                PLACE_ACTOR_BY_STRUCTURE(StructureOffsets, 104);
                break;
            case 65:
                PLACE_ACTOR_BY_STRUCTURE(MissHolidayOffsets, 0);
                break;
        }
        if (ActorIndex == 1600)
            break;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00117ee3 */
/* FRAME 4 */
void HideFilteredActorKinds(void)
{
    int ActorIndex, Limit;
    Limit = ActorSlotHighWater;
    _AX = ACTOR_SLOT_HIGH_WATER_START;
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
    _AX = ACTOR_SLOT_HIGH_WATER_START;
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00118950 */
void WriteAnimationState(void *StateFile)
{
    BlockWrite(StateFile, StepDeltas, sizeof(StepDeltas), 0);
    BlockWrite(StateFile, Slots, (uint16_t)(1601 * sizeof(*Slots)), 0);
    BlockWrite(StateFile, ActorFrames, 40 * sizeof(*ActorFrames), 0);
    BlockWrite(StateFile, NextPathStates, 101 * sizeof(*NextPathStates), 0);
    BlockWrite(StateFile, CoordinateFrames, 16 * sizeof(*CoordinateFrames), 0);
    BlockWrite(StateFile, &ActorSlotHighWater, 2, 0);
    BlockWrite(StateFile, &SpawnedWhaleCount, 2, 0);
    BlockWrite(StateFile, &SpawnedSharkCount, 2, 0);
}
#endif
