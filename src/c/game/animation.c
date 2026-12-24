/* ANIM.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/map_render.h"
#include "game/map_queries.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "vcl.h"
#include "ui/main_window.h"
#include "game/events.h"
#include "win16.h"
#include "game/animation.h"
#include "game/objects.h"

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00110324 */
#define LAST_SPAWNED_SLOT 1400
#define FIRST_FLYING_SLOT 1400
#define LAST_FLYING_SLOT 1500
#define SHADOW_SLOTS 100 /* from a flying actor's slot to its shadow's */
#define FLYING_ALTITUDE 220
#define PLANE_SPRITE 107
#define PLANE_SHADOW_SPRITE 131
#define SPAWN_TILE (*(TPoint *)&Position)
#define SLOT Slots[ActorIndex]
#define SHADOW Slots[ShadowIndex]
#define SET_KIND(Slot, NewKind)                                                                                        \
    _DL = NewKind;                                                                                                     \
    Slot.Kind = _DL
#define SHOW_ACTOR(Slot, KeepsTile)                                                                                    \
    Slot.UnusedSlotFlag = 1;                                                                                           \
    Slot.SkipOcclusionAndTileCleanup = KeepsTile;                                                                      \
    Slot.Visible = 1
#define CLAIM_ACTOR_TILE                                                                                               \
    _CL = (uint8_t)Kind;                                                                                               \
    MAP_CELL(PrimaryActorTileStateMap, SLOT.TileX, SLOT.TileY) = _CL
#define INHERIT_SPAWN_ORIGIN                                                                                           \
    LONG_STORE(SpawnOriginPosition, &POINT_BITS(SLOT.OriginTileX));                                                    \
    SpawnOriginLowWord = -1
#define SHOW_CYCLED_SPRITE(Count, First)                                                                               \
    _CX = SLOT.TileY;                                                                                                  \
    _DX = SLOT.TileX;                                                                                                  \
    _AX = ((int)SLOT.KindSpecificState + (int)_DX + (int)_CX) % (Count);                                               \
    _DX = ActorSpriteCycle[(int)(_AX += (First))] + 24;                                                                \
    SLOT.SpriteIndex = _DX
static void StartRoadActor(int32_t Position, uint16_t Kind, uint16_t ActorIndex)
{
    SET_KIND(SLOT, (uint8_t)Kind);
    LONG_STORE(Position, &POINT_BITS(SLOT.TileX));
    _DX = (Kind - 17) * 8 + 157;
    SLOT.SpriteIndex = _DX;
    SLOT.KindSpecificSelector = 2;
    SLOT.KindSpecificState = 2;
    SLOT.KindSpecificValue = 0;
    _DX = ROAD_FRAME(SLOT.KindSpecificState, _DX).X;
    SLOT.PixelOffsetX = _DX;
    _DX = ROAD_FRAME(SLOT.KindSpecificState, _DX).Y;
    SLOT.PixelOffsetY = _DX;
}
/* on the tile, without an offset */
static void StartActorAt(int32_t Position, uint16_t Kind, uint16_t ActorIndex)
{
    SLOT.PixelOffsetX = 0;
    SLOT.PixelOffsetY = 0;
    SET_KIND(SLOT, (uint8_t)Kind);
    LONG_STORE(Position, &POINT_BITS(SLOT.TileX));
    SHOW_ACTOR(SLOT, 0);
}
static void StartWhale(uint16_t Kind, uint16_t ActorIndex)
{
    _DX = 28 - RIGHT_FIRST(_DX, (int)SLOT.TileX, +, SLOT.TileY) % 28;
    SLOT.KindSpecificState = _DX;
    LONG_STORE((int)SLOT.KindSpecificState + 700, &SLOT.KindSpecificValue);
    SHOW_CYCLED_SPRITE(28, 22);
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)
        PlaySoundEffect(1);
    CLAIM_ACTOR_TILE;
}
/* the effect's own offset, duration and first sprite */
static void StartEffect(uint16_t ActorIndex, uint16_t OffsetX, uint16_t OffsetY, int32_t Duration, uint16_t Sprite)
{
    SLOT.PixelOffsetX = OffsetX;
    SLOT.PixelOffsetY = OffsetY;
    SHOW_ACTOR(SLOT, 0);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = Duration;
    SLOT.SpriteIndex = Sprite;
}
/* for a tile within two of its own */
static void SendSurfer(uint16_t Kind, uint16_t ActorIndex)
{
    _DX = LONG_DIFFERENCE(2, LONG_SUM((int32_t)Random(5), (int32_t)(int)SLOT.TileX));
    SLOT.KindSpecificFirstWord = _DX;
    _DX = LONG_DIFFERENCE(2, LONG_SUM((int32_t)Random(5), (int32_t)(int)SLOT.TileY));
    SLOT.KindSpecificSecondWord = _DX;
    CLAIM_ACTOR_TILE;
    INHERIT_SPAWN_ORIGIN;
}
/* from the nearest map corner to the harbor tile at Position */
static void StartShip(int32_t Position, uint16_t Kind, uint16_t ActorIndex, uint16_t StructureKind)
{
    _DX = UNFOLDED(SPAWN_TILE.X) + HarborActorOffsets[StructureKind].X;
    SLOT.KindSpecificFirstWord = _DX;
    _DX = UNFOLDED(SPAWN_TILE.Y) + HarborActorOffsets[StructureKind].Y;
    SLOT.KindSpecificSecondWord = _DX;
    LONG_STORE(POINT_BITS(SLOT.TileX), &POINT_BITS(SLOT.OriginTileX));
    SET_KIND(SLOT, (uint8_t)Kind);
    SHOW_ACTOR(SLOT, 0);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = 0;
    SLOT.KindSpecificTailWord = 0;
}
static void StartBlast(int32_t Position, uint16_t Kind, uint16_t ActorIndex, uint16_t Sprite)
{
    SET_KIND(SLOT, (uint8_t)Kind);
    LONG_STORE(Position, &POINT_BITS(SLOT.TileX));
    SHOW_ACTOR(SLOT, 0);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = 8;
    SLOT.SpriteIndex = Sprite;
    _DX = RIGHT_FIRST(_DX, 31, -, ActorSpriteMetrics[SLOT.SpriteIndex].Width / 2);
    SLOT.PixelOffsetX = _DX;
    _DX = RIGHT_FIRST(_DX, 16, -, ActorSpriteMetrics[SLOT.SpriteIndex].Height / 2);
    SLOT.PixelOffsetY = _DX;
}
#define SITE EventSites[UNFOLDED(ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y) - 40)]
/* the tiles a plane needs to come down */
#define DESCENT_TILES                                                                                                  \
    ((int)RIGHT_FIRST(_DX, FLYING_ALTITUDE, -, (int)(ReadBoundedMaxCellHeight(SPAWN_TILE.X, SPAWN_TILE.Y) - 1) * 9) /  \
     24)
/* the target: before the runway's end at (EndX, EndY), as far off as the descent takes */
#define APPROACH_ALONG_X(EndX, EndY)                                                                                   \
    _DX = WORD_SUM(SITE.EndX, DESCENT_TILES + SPAWN_TILE.X);                                                           \
    SLOT.KindSpecificFirstWord = _DX;                                                                                  \
    _DX = SITE.EndY + SPAWN_TILE.Y;                                                                                    \
    SLOT.KindSpecificSecondWord = _DX;                                                                                 \
    _DX = SITE.EndX + SPAWN_TILE.X;                                                                                    \
    SLOT.OriginTileX = _DX;                                                                                            \
    _DX = SITE.EndY + SPAWN_TILE.Y;                                                                                    \
    SLOT.OriginTileY = _DX
#define APPROACH_ALONG_Y(EndX, EndY)                                                                                   \
    _DX = SITE.EndX + SPAWN_TILE.X;                                                                                    \
    SLOT.KindSpecificFirstWord = _DX;                                                                                  \
    _DX = WORD_SUM(SITE.EndY, DESCENT_TILES + SPAWN_TILE.Y);                                                           \
    SLOT.KindSpecificSecondWord = _DX;                                                                                 \
    _DX = SITE.EndX + SPAWN_TILE.X;                                                                                    \
    SLOT.OriginTileX = _DX;                                                                                            \
    _DX = SITE.EndY + SPAWN_TILE.Y;                                                                                    \
    SLOT.OriginTileY = _DX
static void ChooseApproach(int32_t Position, uint16_t ActorIndex)
{
    _DX = SITE.Kind;
    SLOT.KindSpecificSelector = _DX;
    _AX = SLOT.KindSpecificSelector;
    if (_AX == 25) {
        if (Random(2) == 1) {
            APPROACH_ALONG_X(X, Y);
            ARM_ENDS();
        } else {
            APPROACH_ALONG_X(AlternateX, AlternateY);
        }
    } else if (_AX == 31) {
        if (Random(2) == 1) {
            APPROACH_ALONG_Y(X, Y);
            ARM_ENDS();
        } else {
            APPROACH_ALONG_Y(AlternateX, AlternateY);
        }
    }
}
#define PLANE_FACING_SPRITE(First) RIGHT_FIRST(_DX, ((int)SLOT.Kind - 7) * 8 + (First), +, SLOT.KindSpecificState)
#define COPY_TO_SHADOW                                                                                                 \
    LONG_STORE(POINT_BITS(SLOT.TileX), &POINT_BITS(SHADOW.TileX));                                                     \
    _DX = SLOT.KindSpecificSelector;                                                                                   \
    SHADOW.KindSpecificSelector = _DX;                                                                                 \
    SHADOW.PixelOffsetX = 0;                                                                                           \
    SHADOW.KindSpecificState = 0
static void StartPlane(uint16_t Kind, uint16_t ActorIndex, uint16_t ShadowIndex)
{
    SET_KIND(SLOT, (uint8_t)Kind);
    LONG_STORE(GetNearestMapCorner(POINT_BITS(SLOT.KindSpecificFirstWord)), &POINT_BITS(SLOT.TileX));
    SLOT.PixelOffsetX = 0;
    SLOT.PixelOffsetY = -5;
    SHOW_ACTOR(SLOT, 1);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = 0;
    _DX = PLANE_FACING_SPRITE(PLANE_SPRITE);
    SLOT.SpriteIndex = _DX;
    SLOT.KindSpecificTailWord = FLYING_ALTITUDE;
    _AX = Kind + 3;
    SET_KIND(SHADOW, _AL);
    COPY_TO_SHADOW;
    _DX = PLANE_FACING_SPRITE(PLANE_SHADOW_SPRITE);
    SHADOW.SpriteIndex = _DX;
    SHADOW.KindSpecificValue = 0;
    SHADOW.PixelOffsetY = 0;
    SHOW_ACTOR(SHADOW, 1);
}
static void StartHelicopter(int32_t Position, uint16_t Kind, uint16_t ActorIndex, uint16_t ShadowIndex)
{
    SLOT.KindSpecificFirstWord = 3;
    SET_KIND(SLOT, (uint8_t)Kind);
    LONG_STORE(Position, &POINT_BITS(SLOT.TileX));
    SHOW_ACTOR(SLOT, 1);
    _DX = Random(8);
    SLOT.KindSpecificSelector = _DX;
    SLOT.KindSpecificState = 20;
    LONG_STORE(CoordinateFrameRanges[SLOT.KindSpecificSelector].InitialFrame, &SLOT.KindSpecificValue);
    SLOT.SpriteIndex = 408;
    SLOT.KindSpecificTailWord = 0;
    _AX = Kind + 1;
    SET_KIND(SHADOW, _AL);
    COPY_TO_SHADOW;
    SHADOW.KindSpecificValue = 0;
    SHADOW.PixelOffsetY = 0;
    SHOW_ACTOR(SHADOW, 1);
}
#undef SLOT
#undef SHADOW
#define SLOT Slots[L.ActorIndex]
#define SWIM(Count, First)                                                                                             \
    SLOT.KindSpecificState = 0;                                                                                        \
    SLOT.KindSpecificValue = 255;                                                                                      \
    SHOW_CYCLED_SPRITE(Count, First)
#define CORNER_X(Corner) (FacingOffsets[MapFacing][Corner].X + L.Origin.X)
#define CORNER_Y(Corner) (FacingOffsets[MapFacing][Corner].Y + L.Origin.Y)
#define EFFECT_AT_VIEW_CORNER(Corner, OffsetX, OffsetY, Duration, Sprite)                                              \
    NormalizeMapPoint(Position, &L.Origin);                                                                            \
    SET_KIND(SLOT, (uint8_t)Kind);                                                                                     \
    _DX = CORNER_X(Corner);                                                                                            \
    SLOT.TileX = _DX;                                                                                                  \
    _DX = CORNER_Y(Corner);                                                                                            \
    SLOT.TileY = _DX;                                                                                                  \
    StartEffect(L.ActorIndex, OffsetX, OffsetY, Duration, Sprite)
#define PLAY_IF_VISIBLE(Sound)                                                                                         \
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                          \
    PlaySoundEffect(Sound)
#define ASSIGN_EFFECT(X, Y, OffsetX, OffsetY, Sprite, KeepsTile, Duration, FirstWord, SecondWord)                      \
    AssignActorSlotFields(L.ActorIndex, X, Y, OffsetX, OffsetY, 0, Sprite, 1, KeepsTile, 1, (uint8_t)Kind, 0,          \
                          Duration, FirstWord, SecondWord, 0, 0, 0)
#define EFFECT_AT_TILE(OffsetX, OffsetY, Sprite, Duration)                                                             \
    ASSIGN_EFFECT(SPAWN_TILE.X, SPAWN_TILE.Y, OffsetX, OffsetY, Sprite, 0, Duration, 0, 0)
#define EFFECT_AT_CORNER(Corner, OffsetX, OffsetY, Sprite, Duration)                                                   \
    NormalizeMapPoint(Position, &L.Origin);                                                                            \
    ASSIGN_EFFECT(CORNER_X(Corner), CORNER_Y(Corner), OffsetX, OffsetY, Sprite, 0, Duration, 0, 0)
#define EFFECT_BY_STRUCTURE(Table, First, OffsetX, OffsetY, Sprite, Duration)                                          \
    NormalizeMapPoint(Position, &L.Origin);                                                                            \
    ASSIGN_EFFECT(FACING_POINT(Table, ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y), First).X + L.Origin.X, \
                  FACING_POINT(Table, ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y), First).Y + L.Origin.Y, \
                  OffsetX, OffsetY, Sprite, 0, Duration, 0, 0)
#define TRAVELLING_EFFECT(OffsetX, OffsetY, Step)                                                                      \
    ASSIGN_EFFECT(SPAWN_TILE.X, SPAWN_TILE.Y, OffsetX, OffsetY, FACING_SPRITE_BASE(Kind), 0, 4,                        \
                  InitialEffectTileTravelCount, Step)
#define SLOPE_MARK(Duration)                                                                                           \
    ASSIGN_EFFECT(SPAWN_TILE.X, SPAWN_TILE.Y, 0, 0, GetRotatedSlopeKind(SPAWN_TILE.X, SPAWN_TILE.Y) + 380, 1,          \
                  Duration, 0, 0)
/* FRAME 14 */
/* IF CHAIN */
void SpawnActorAtPosition(int32_t Position, uint16_t Kind)
{
    struct {
        int LastIndex;
        uint16_t StructureKind;
        TPoint Origin;
        uint8_t Unused, UsedHighWaterSlot;
        int ShadowIndex, ActorIndex;
    } L;
    if (Kind != 7 && Kind != 8 && Kind != 9 && Kind != HELICOPTER_ACTOR) {
        L.UsedHighWaterSlot = 0;
        L.LastIndex = ActorSlotHighWater;
        L.ActorIndex = ACTOR_SLOT_HIGH_WATER_START;
        if (L.ActorIndex <= L.LastIndex)
            for (;; L.ActorIndex++) {
                if (SLOT.Kind == 0 && L.ActorIndex < LAST_SPAWNED_SLOT) {
                    if (ActorProcessingOptionBytes[1] != 0)
                        switch (Kind) {
                            case 17:
                            case 18:
                            case 19:
                            case 20:
                            case 21:
                            case 22:
                                if (HasActorSpawnConflict(SPAWN_TILE.Y, SPAWN_TILE.X, Kind, L.ActorIndex) == 0) {
                                    StartRoadActor(Position, Kind, L.ActorIndex);
                                    switch (ReadBoundedTerrainBaseKind(SPAWN_TILE.X, SPAWN_TILE.Y)) {
                                        case 10:
                                        case 12:
                                        case 14:
                                        case 16:
                                        case 25:
                                        case 27:
                                        case 29:
                                        case 31:
                                            SLOT.KindSpecificState = 2;
                                            break;
                                        case 11:
                                        case 13:
                                        case 15:
                                        case 26:
                                        case 28:
                                        case 30:
                                            SLOT.KindSpecificState = 0;
                                            break;
                                        case 17:
                                        case 32:
                                            SLOT.KindSpecificState = 4;
                                            break;
                                        case 18:
                                        case 33:
                                            SLOT.KindSpecificState = 6;
                                            break;
                                        case 19:
                                        case 34:
                                            SLOT.KindSpecificState = 8;
                                            break;
                                        case 20:
                                        case 35:
                                            SLOT.KindSpecificState = 10;
                                            break;
                                        case 21:
                                        case 36:
                                        case 51:
                                            SLOT.KindSpecificState = 12;
                                            break;
                                        case 22:
                                        case 37:
                                        case 52:
                                            SLOT.KindSpecificState = 14;
                                            break;
                                        case 23:
                                        case 38:
                                        case 53:
                                            SLOT.KindSpecificState = 17;
                                            break;
                                        case 24:
                                        case 39:
                                        case 54:
                                            SLOT.KindSpecificState = 18;
                                            break;
                                    }
                                    SHOW_ACTOR(SLOT, 0);
                                    _CL = (uint8_t)SLOT.KindSpecificState;
                                    MAP_CELL(PrimaryActorTileStateMap, SPAWN_TILE.X, SPAWN_TILE.Y) = _CL;
                                    UpdateRoadTrafficSpriteOffsets(L.ActorIndex);
                                    INHERIT_SPAWN_ORIGIN;
                                }
                                break;
                            case WHALE_ACTOR:
                                StartActorAt(Position, Kind, L.ActorIndex);
                                StartWhale(Kind, L.ActorIndex);
                                break;
                            case SHARK_ACTOR:
                                StartActorAt(Position, Kind, L.ActorIndex);
                                SWIM(12, 10);
                                CLAIM_ACTOR_TILE;
                                break;
                            case TENNIS_ACTOR:
                                StartActorAt(Position, Kind, L.ActorIndex);
                                SWIM(10, 0);
                                break;
                            case 26:
                                EFFECT_AT_VIEW_CORNER(0, 34, -13, 12, 227);
                                PLAY_IF_VISIBLE(6);
                                break;
                            case 27:
                                EFFECT_AT_VIEW_CORNER(0, 6, -11, 40, 239);
                                PLAY_IF_VISIBLE(30);
                                break;
                            case 28:
                                EFFECT_AT_VIEW_CORNER(1, 50, -7, 8, 259);
                                PLAY_IF_VISIBLE(25);
                                break;
                            case 29:
                                EFFECT_AT_VIEW_CORNER(1, 55, -39, 8, 267);
                                PLAY_IF_VISIBLE(7);
                                break;
                            case 30:
                                EFFECT_AT_VIEW_CORNER(1, -36, -33, 8, 275);
                                ARM_ENDS();
                                break;
                            case 31:
                                EFFECT_AT_VIEW_CORNER(1, 9, -8, 8, 283);
                                break;
                            case 32:
                                StartActorAt(Position, Kind, L.ActorIndex);
                                SLOT.KindSpecificState = 0;
                                SLOT.KindSpecificValue = 0;
                                SLOT.SpriteIndex = 291;
                                LONG_STORE(Position, &POINT_BITS(SLOT.OriginTileX));
                                SendSurfer(Kind, L.ActorIndex);
                                ARM_ENDS();
                                break;
                            case 33:
                                StartActorAt(Position, Kind, L.ActorIndex);
                                SLOT.KindSpecificState = 0;
                                SLOT.KindSpecificValue = 0;
                                SLOT.SpriteIndex = 299;
                                LONG_STORE(Position, &POINT_BITS(SLOT.OriginTileX));
                                LONG_STORE(Position, &POINT_BITS(SLOT.OriginTileX)); /* twice in the original too */
                                SendSurfer(Kind, L.ActorIndex);
                                break;
                            case 34:
                            case 35:
                            case 36:
                                LONG_STORE(GetNearestMapCorner(Position), &POINT_BITS(SLOT.TileX));
                                L.StructureKind = ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y);
                                StartShip(Position, Kind, L.ActorIndex, L.StructureKind);
                                _AX = Kind;
                                if (_AX == 34)
                                    SLOT.SpriteIndex = 307;
                                else if (_AX == 35)
                                    SLOT.SpriteIndex = 315;
                                else if (_AX == 36)
                                    SLOT.SpriteIndex = 323;
                                SLOT.PixelOffsetX = 0;
                                SLOT.PixelOffsetY = 0;
                                CLAIM_ACTOR_TILE;
                                break;
                            case CONSTRUCTION_SITE_ACTOR:
                                EFFECT_AT_TILE(6, -4, 339, 20);
                                if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)
                                    switch (Random(5)) {
                                        case 0:
                                            PlaySoundEffect(19);
                                            break;
                                        case 1:
                                            PlaySoundEffect(33);
                                            break;
                                        case 2:
                                            PlaySoundEffect(38);
                                            break;
                                        case 3:
                                            PlaySoundEffect(39);
                                            break;
                                        case 4:
                                            PlaySoundEffect(32);
                                            break;
                                    }
                                break;
                            case 39:
                                EFFECT_AT_TILE(14, 3, 359, 10);
                                break;
                            case 40:
                                EFFECT_AT_CORNER(0, 33, 5, 364, 32);
                                break;
                            case 41:
                                EFFECT_AT_TILE(32, 3, 372, 8);
                                break;
                            case 48:
                                EFFECT_AT_TILE(25, 15, 432, 6);
                                break;
                            case 49:
                                EFFECT_AT_CORNER(0, 19, -2, 438, 9);
                                break;
                            case 50:
                                EFFECT_AT_CORNER(1, 24, -22, 447, 7);
                                break;
                            case 51:
                                EFFECT_BY_STRUCTURE(StructureOffsets, 104, 26, -7, 454, 7);
                                break;
                            case 52:
                                EFFECT_AT_CORNER(1, -29, -34, 461, 17);
                                break;
                            case 53:
                                TRAVELLING_EFFECT(-1, 12, 4);
                                UpdateActorNegativeYOffsets(L.ActorIndex);
                                break;
                            case 54:
                                TRAVELLING_EFFECT(27, 12, 4);
                                UpdateActorNegativeXOffsets(L.ActorIndex);
                                break;
                            case 55:
                                TRAVELLING_EFFECT(7, 11, 2);
                                UpdateActorTwoStepNegativeYOffsets(L.ActorIndex);
                                break;
                            case 56:
                                TRAVELLING_EFFECT(25, 11, 2);
                                UpdateActorTwoStepNegativeXOffsets(L.ActorIndex);
                                break;
                            case 57:
                                TRAVELLING_EFFECT(16, 7, 0);
                                break;
                            case 58:
                                TRAVELLING_EFFECT(16, 7, 0);
                                break;
                            case 59:
                                EFFECT_AT_CORNER(0, -16, -29, 502, 20);
                                PLAY_IF_VISIBLE(42);
                                break;
                            case 60:
                                EFFECT_AT_CORNER(1, 8, -89, 504, 20);
                                break;
                            case 61:
                                EFFECT_AT_CORNER(1, 7, -15, 514, 20);
                                break;
                            case 62:
                                EFFECT_AT_CORNER(2, 54, -33, 524, 18);
                                break;
                            case 63:
                                EFFECT_AT_CORNER(0, 0, 2, 533, 40);
                                break;
                            case 64:
                                EFFECT_AT_CORNER(1, 10, 2, 543, 20);
                                break;
                            case 65:
                                Data3C00[0x42] = 1; /* ControlData.MissHolidayActorSpawned */
                                EFFECT_BY_STRUCTURE(MissHolidayOffsets, 123, 18, 12, 553, 255);
                                break;
                            case 66:
                                EFFECT_AT_TILE(19, 12, 563, 255);
                                break;
                            case 67:
                                EFFECT_AT_TILE(25, 14, 573, 100);
                                break;
                            case 68:
                                EFFECT_AT_CORNER(0, 2, -35, 583, 100);
                                break;
                            case 69:
                                EFFECT_AT_CORNER(0, 16, -7, 593, 10);
                                break;
                            case 71:
                                EFFECT_AT_CORNER(0, 59, 2, 603, 10);
                                PLAY_IF_VISIBLE(40);
                                break;
                            case 72:
                                EFFECT_AT_CORNER(0, -8, -4, 613, 10);
                                PLAY_IF_VISIBLE(40);
                                break;
                            case 73:
                                EFFECT_AT_CORNER(0, 49, -9, 623, 10);
                                PLAY_IF_VISIBLE(40);
                                break;
                            case 74:
                                EFFECT_AT_CORNER(0, 22, 0, 633, 10);
                                PLAY_IF_VISIBLE(40);
                                break;
                            case 75:
                                EFFECT_AT_CORNER(0, 27, 11, 643, 10);
                                PLAY_IF_VISIBLE(40);
                                break;
                            case 76:
                                EFFECT_AT_CORNER(0, 10, -12, 653, 10);
                                PLAY_IF_VISIBLE(40);
                                break;
                            case 77:
                                EFFECT_AT_CORNER(1, 0, -55, 663, 60);
                                break;
                            case 78:
                                EFFECT_AT_CORNER(1, 64, -23, 673, 60);
                                break;
                            case 79:
                                EFFECT_AT_CORNER(1, 0, 9, 663, 60);
                                break;
                            case 80:
                                EFFECT_AT_CORNER(1, 0, -23, 663, 60);
                                break;
                        }
                    _AX = Kind;
                    if (_AX == 6) {
                        ARM_ENDS();
                    } else if (_AX == EXPLOSION_ACTOR) {
                        StartBlast(Position, Kind, L.ActorIndex, 219);
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0) {
                            _AX = Random(2);
                            if (_AX == 0)
                                PlaySoundEffect(22);
                            else if (_AX == 1)
                                PlaySoundEffect(23);
                        }
                    } else if (_AX == DEMOLITION_ACTOR) {
                        StartBlast(Position, Kind, L.ActorIndex, 331);
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0) {
                            _AX = Random(2);
                            if (_AX == 0)
                                PlaySoundEffect(21);
                            else if (_AX == 1)
                                PlaySoundEffect(5);
                        }
                    } else if (_AX == 42) {
                        SLOPE_MARK(10);
                    } else if (_AX == 70) {
                        SLOPE_MARK(100);
                    } else if (_AX == 43 || _AX == 44 || _AX == 45) {
                        EFFECT_AT_TILE(0, 0, (Kind - 43) * 3 + 399, 30);
                        CLAIM_ACTOR_TILE;
                    }
                    if (L.ActorIndex == ActorSlotHighWater)
                        L.UsedHighWaterSlot = 1;
                    L.ActorIndex = ActorSlotHighWater; /* ends the loop */
                }
                if (L.ActorIndex == L.LastIndex)
                    break;
            }
        if (L.UsedHighWaterSlot == 1 && (int)ActorSlotHighWater < LAST_SPAWNED_SLOT)
            ActorSlotHighWater++;
    } else if (ActorProcessingOptionBytes[1] != 0) {
        for (L.ActorIndex = FIRST_FLYING_SLOT;; L.ActorIndex++) {
            if (SLOT.Kind == 0) {
                if (Kind != HELICOPTER_ACTOR) {
                    ChooseApproach(Position, L.ActorIndex);
                    L.ShadowIndex = L.ActorIndex + SHADOW_SLOTS;
                    StartPlane(Kind, L.ActorIndex, L.ShadowIndex);
                    L.ActorIndex = LAST_FLYING_SLOT; /* ends the loop */
                } else {
                    L.ShadowIndex = L.ActorIndex + SHADOW_SLOTS;
                    StartHelicopter(Position, Kind, L.ActorIndex, L.ShadowIndex);
                    UpdateHelicopterSpritesAndOffsets(L.ActorIndex);
                    L.ActorIndex = LAST_FLYING_SLOT; /* ends the loop */
                    MAP_CELL(PrimaryActorTileStateMap, SPAWN_TILE.X, SPAWN_TILE.Y) = 1;
                }
            }
            if (L.ActorIndex == LAST_FLYING_SLOT)
                break;
        }
    }
}
#undef SLOT
#endif
#pragma option -O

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
/* ADDRESS: MAIN 0x00112c3b */
/* RemoveOriginLinkedActors, but only the first actor found: the loop ends by raising ActorIndex to its limit. */
/* FRAME 10 */
uint8_t RemoveFirstOriginLinkedActor(uint16_t OriginY, uint16_t OriginX)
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
                    MAP_CELL(PrimaryActorTileStateMap, L.With->TileX, L.With->TileY) = 255;
                    L.ActorIndex = ActorSlotHighWater;
                }
            } else if (_AL == 32 || _AL == 33) {
                if (UNFOLDED(OriginX) == L.With->OriginTileX && UNFOLDED(OriginY) == L.With->OriginTileY) {
                    RemoveActorSlot(L.ActorIndex);
                    L.Result = 1;
                    MAP_CELL(PrimaryActorTileStateMap, L.With->TileX, L.With->TileY) = 255;
                    L.ActorIndex = ActorSlotHighWater;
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
/* ADDRESS: MAIN 0x00113496 */
#define LAST_RESERVED_ACTOR_SLOT 35
#define SLOT Slots[ActorIndex]
#define SPRITE_METRICS ActorSpriteMetrics[SLOT.SpriteIndex]
/* FRAME 8 */
void SaveActorBackgroundForDrawing(uint16_t ActorIndex)
{
    struct {
        int TileY, TileX;
        uint16_t Unused[2];
    } L;
    MapBackgroundDC = TCanvas__GetHandle(TBitmap__GetCanvas(SceneBackgroundBitmap));
    MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->Hauptbild));
    L.TileX = SLOT.TileX;
    L.TileY = SLOT.TileY;
    SpriteScratchClipHeight = SPRITE_METRICS.Height;
    SpriteScratchClipWidth = SPRITE_METRICS.Width;
    SpriteScratchSourceX = SPRITE_METRICS.SourceX;
    SpriteScratchSourceY = SPRITE_METRICS.SourceY;
    switch (SLOT.Kind) {
        case 26:
        case 27:
        case 28:
        case 29:
        case 30:
        case 31:
        case 38:
        case 39:
        case 40:
        case 41:
        case 46:
        case 47:
        case 48:
        case 49:
        case 50:
        case 51:
        case 52:
        case 59:
        case 60:
        case 61:
        case 62:
        case 63:
        case 64:
        case 65:
        case 66:
        case 67:
        case 68:
        case 69:
        case 71:
        case 72:
        case 73:
        case 74:
        case 75:
        case 76:
        case 77:
        case 78:
        case 79:
        case 80:
            ProjectedSlopeKind = GetRotatedSlopeKind(L.TileX, L.TileY);
            ElevationPixelOffset = GetMaxCellHeight(L.TileX, L.TileY) * 9;
            break;
        default:
            ProjectedCornerHeight = GetViewCornerHeightOrZero(L.TileX, L.TileY);
            ProjectedSlopeKind = GetRotatedSlopeKind(L.TileX, L.TileY);
            ElevationPixelOffset =
                RIGHT_FIRST(_DX, (ProjectedCornerHeight - 1) * 9, +, TerrainSlopeHeights[ProjectedSlopeKind]);
            if (ActorIndex == 0)
                ElevationPixelOffset = (ProjectedCornerHeight - 1) * 9;
    }
    ProjectActorToScreenCoords(&SpriteScratchScreenX, &SpriteScratchScreenY, ActorIndex);
    SLOT.UnusedSlotFlag = 0;
    _DX = SpriteScratchScreenX;
    SLOT.ScreenLeft = _DX;
    _DX = SpriteScratchScreenY;
    SLOT.ScreenTop = _DX;
    _DX = SpriteScratchClipWidth;
    SLOT.ScreenWidth = _DX;
    _DX = SpriteScratchClipHeight;
    SLOT.ScreenHeight = _DX;
    BitBlt(MapBackgroundDC, SpriteScratchScreenX, SpriteScratchScreenY, SpriteScratchClipWidth, SpriteScratchClipHeight,
           MainMapCanvasHandle, SpriteScratchScreenX, SpriteScratchScreenY, SRCCOPY);
    if (SLOT.Kind == 7 || SLOT.Kind == 8 || SLOT.Kind == 9 || SLOT.Kind == 46)
        SpriteScratchScreenY = SpriteScratchScreenY + 2000;
    if (SLOT.Kind == 10 || SLOT.Kind == 11 || SLOT.Kind == 12 || SLOT.Kind == 47)
        SpriteScratchScreenY = SpriteScratchScreenY + 1000;
    if ((int)ActorIndex > LAST_RESERVED_ACTOR_SLOT)
        RecordActorSortEntry(ActorIndex);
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
/* ADDRESS: MAIN 0x00113a19 */
#define VIEW_X (TileX - ViewportOriginXSigned)
#define VIEW_Y (TileY - ViewportOriginYSigned)
#define ACTOR Slots[SpriteOrActorIndex]
#define ACTOR_METRICS ActorSpriteMetrics[ACTOR.SpriteIndex]
#define USE_SPRITE(Sprite)                                                                                             \
    SpriteScratchClipHeight = Sprite.Height;                                                                           \
    SpriteScratchClipWidth = Sprite.Width;                                                                             \
    SpriteScratchSourceX = Sprite.SourceX;                                                                             \
    SpriteScratchSourceY = Sprite.SourceY;                                                                             \
    SpriteScratchMaskX = Sprite.MaskX;                                                                                 \
    SpriteScratchMaskY = Sprite.MaskY
/* the first image of the terrain kind on the tile's slope */
#define GROUND_SPRITE                                                                                                  \
    GroundFrames[RIGHT_FIRST(_DX, TerrainSlopeTableOffsets[SpriteOrActorIndex], +, GetRotatedSlopeKind(TileX, TileY))] \
        .FirstSprite
#define COVER_KIND TileRenderDefinitionsPtr[Cover.Kind]
#define COVER_PATTERN BuildingSpritePositions[Cover.Pattern]
/* CoverOffsets[MapFacing][Index][Field], the index's offset formed first, as Delphi does, and held in DX */
#ifdef __BORLANDC__
#define COVER_OFFSET(Index, Field)                                                                                     \
    (_DX = (Index) << 3,                                                                                               \
     *(int NEAR *)&((uint8_t NEAR *)&CoverOffsets[0][0][Field])[MapFacing * sizeof(CoverOffsets[0]) + _DX])
#else
#define COVER_OFFSET(Index, Field) (CoverOffsets[MapFacing][Index][Field])
#endif
#define COVER_TILE_X COVER_OFFSET(L.CoverIndex, 0)
#define COVER_TILE_Y COVER_OFFSET(L.CoverIndex, 1)
#define COVER_COLUMN COVER_OFFSET(CoverIndex, 2)
#define COVER_ROW COVER_OFFSET(CoverIndex, 3)
#define SPRITE_RIGHT (SpriteScratchScreenX + (int)SpriteScratchClipWidth)
#define SPRITE_BOTTOM (SpriteScratchScreenY + (int)SpriteScratchClipHeight)
#define CUT_COVER_LEFT                                                                                                 \
    Cover.MaskX = Cover.MaskX + SpriteScratchScreenX - Cover.Left;                                                     \
    Cover.SourceX = Cover.SourceX + SpriteScratchScreenX - Cover.Left
#define CUT_COVER_TOP                                                                                                  \
    Cover.MaskY = Cover.MaskY + SpriteScratchScreenY - Cover.Top;                                                      \
    Cover.SourceY = Cover.SourceY + SpriteScratchScreenY - Cover.Top
/* where the tile's structure goes on the map image */
static void PlaceCover(int CoverIndex)
{
    _AL = MapFacing;
    if (_AL == 0) {
        Cover.Left =
            RIGHT_FIRST(_DX, ProjectedTileColumn << 6, +, RIGHT_FIRST(_CX, COVER_COLUMN, +, ProjectedTileRow & 1) << 5);
        Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
        Cover.Left = RIGHT_FIRST(_DX, Cover.Left + Cover.OffsetX, +, ViewportParityBias << 5);
    } else if (_AL == 2) {
        Cover.Left =
            RIGHT_FIRST(_DX, ProjectedTileColumn << 6, +, RIGHT_FIRST(_CX, COVER_COLUMN, -, ProjectedTileRow & 1) << 5);
        Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
        Cover.Left = RIGHT_FIRST(_DX, Cover.Left + Cover.OffsetX, -, ViewportParityBias << 5);
    } else if (_AL == 3) {
        Cover.Left =
            RIGHT_FIRST(_DX, ProjectedTileColumn << 6, +, RIGHT_FIRST(_CX, COVER_COLUMN, -, ProjectedTileRow & 1) << 5);
        Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
        Cover.Left = Cover.Left + Cover.OffsetX;
        Cover.BaseY = (ViewportParityBias << 4) + Cover.BaseY;
        ARM_ENDS();
    } else if (_AL == 1) {
        Cover.Left = RIGHT_FIRST(_DX, ProjectedTileColumn << 6, +,
                                 RIGHT_FIRST(_CX, COVER_COLUMN, +, RIGHT_FIRST(_DX, 1, -, ProjectedTileRow & 1)) << 5);
        Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
        Cover.Left = Cover.Left + Cover.OffsetX;
        Cover.BaseY = ((1 - ViewportParityBias) << 4) + Cover.BaseY;
    }
}
/* SpriteOrActorIndex is a terrain kind (source 0), a road or river image (1 and 3) or an actor (2 and 4) */
/* FRAME 268 */
/* IF CHAIN */
void DrawSceneSprite(uint16_t SpriteOrActorIndex, int TileX, int TileY, uint8_t DrawTerrainOcclusion,
                     uint16_t UnusedSpriteWord, uint8_t SpriteSourceMode, uint8_t FirstOcclusionIndex)
{
    struct {
        uint8_t Temp[256];
        uint8_t Padding, Frame;
        uint16_t SourceDC;
        int TileY, TileX, Unused, CoverIndex;
    } L;
    L.TileX = TileX;
    L.TileY = TileY;
    CacheBitmapCanvasHandles();
    MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->Hauptbild));
    _AL = MapFacing;
    if (_AL == 0) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_X, -, VIEW_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_Y, +, VIEW_X);
    } else if (_AL == 2) {
        ProjectedTileColumn = RIGHT_FIRST(_DX, 10, -, HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_X, -, VIEW_Y)));
        ProjectedTileRow = RIGHT_FIRST(_DX, 26, -, RIGHT_FIRST(_DX, VIEW_Y, +, VIEW_X));
    } else if (_AL == 3) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_X, +, VIEW_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_X, -, VIEW_Y);
        ProjectedTileColumn = 13 - ProjectedTileColumn;
    } else if (_AL == 1) {
        ProjectedTileColumn = HALVED_COLUMN(RIGHT_FIRST(_DX, VIEW_X, +, VIEW_Y));
        ProjectedTileRow = RIGHT_FIRST(_DX, VIEW_X, -, VIEW_Y);
        ProjectedTileRow = 19 - ProjectedTileRow;
    }
    switch (ACTOR.Kind) {
        case 26:
        case 27:
        case 28:
        case 29:
        case 30:
        case 31:
        case 38:
        case 39:
        case 40:
        case 41:
        case 46:
        case 47:
        case 48:
        case 49:
        case 50:
        case 51:
        case 52:
        case 59:
        case 60:
        case 61:
        case 62:
        case 63:
        case 64:
        case 65:
        case 66:
        case 67:
        case 68:
        case 69:
        case 71:
        case 72:
        case 73:
        case 74:
        case 75:
        case 76:
        case 77:
        case 78:
        case 79:
        case 80:
            ProjectedSlopeKind = GetRotatedSlopeKind(L.TileX, L.TileY);
            ElevationPixelOffset = GetMaxCellHeight(L.TileX, L.TileY) * 9;
            break;
        default:
            ProjectedCornerHeight = GetViewCornerHeightOrZero(L.TileX, L.TileY);
            ProjectedSlopeKind = GetRotatedSlopeKind(L.TileX, L.TileY);
            ElevationPixelOffset =
                RIGHT_FIRST(_DX, (ProjectedCornerHeight - 1) * 9, +, TerrainSlopeHeights[ProjectedSlopeKind]);
            if (SpriteOrActorIndex == 0)
                ElevationPixelOffset = (ProjectedCornerHeight - 1) * 9;
    }
    SpriteScratchScreenX = ACTOR.ScreenLeft;
    SpriteScratchScreenY = ACTOR.ScreenTop;
    if (ACTOR.Kind != 1) {
        switch (SpriteSourceMode) {
            case 0:
                if (SpriteOrActorIndex == 9)
                    SpriteOrActorIndex = GROUND_SPRITE;
                else if (ReadBoundedStructureTileKind(TileX, TileY) != 255)
                    SpriteOrActorIndex = WORD_SUM(
                        INT_QUOTIENT(TileRenderDefinitionsPtr[ReadBoundedStructureTileKind(TileX, TileY)].FramePeriod,
                                     ReadBoundedTileVisualVariant(TileX, TileY)),
                        GROUND_SPRITE);
                else
                    SpriteOrActorIndex = WORD_SUM(ReadBoundedTileVisualVariant(TileX, TileY), GROUND_SPRITE);
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(GroundSprites[SpriteDescriptorIndex]);
                L.SourceDC = GroundAtlasDC;
                ARM_ENDS();
                break;
            case 1:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(RoadSprites[SpriteDescriptorIndex]);
                L.SourceDC = GroundAtlasDC;
                ARM_ENDS();
                break;
            case 2:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(ACTOR_METRICS);
                ACTOR.UnusedSlotFlag = 0;
                L.SourceDC = BitmapCanvasDCs[ACTOR_METRICS.SheetIndex];
                ARM_ENDS();
                break;
            case 3:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(RiverSprites[SpriteDescriptorIndex]);
                L.SourceDC = GroundAtlasDC;
                ARM_ENDS();
                break;
            case 4:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(ACTOR_METRICS);
                L.SourceDC = BitmapCanvasDCs[ACTOR_METRICS.SheetIndex];
                break;
        }
        BitBlt(MainMapCanvasHandle, SpriteScratchScreenX, SpriteScratchScreenY, SpriteScratchClipWidth,
               SpriteScratchClipHeight, L.SourceDC, SpriteScratchMaskX, SpriteScratchMaskY, SRCAND);
        BitBlt(MainMapCanvasHandle, SpriteScratchScreenX, SpriteScratchScreenY, SpriteScratchClipWidth,
               SpriteScratchClipHeight, L.SourceDC, SpriteScratchSourceX, SpriteScratchSourceY, SRCINVERT);
        if (DrawTerrainOcclusion == 1) {
            if (ACTOR.Kind != 59)
                for (L.CoverIndex = 0;; L.CoverIndex++) {
                    L.TileX = COVER_TILE_X + TileX;
                    L.TileY = COVER_TILE_Y + TileY;
                    if (L.TileX > 0 && L.TileX < LAST_MAP_TILE && L.TileY > 0 && L.TileY < LAST_MAP_TILE) {
                        Cover.Kind = ReadBoundedStructureTileKind(L.TileX, L.TileY);
                        if (Cover.Kind < 254) {
                            L.Frame = RotateTileKindAndFrame((TTileKindView *)&Cover.Kind,
                                                             ReadBoundedTileVisualVariant(L.TileX, L.TileY));
                            Cover.Pattern = RIGHT_FIRST(_DX, COVER_KIND.FirstObjectIndex, +,
                                                        (_CX = COVER_KIND.FramePeriod, L.Frame) % (int)_CX);
                            if (ReadBoundedTerrainSlopeKind(L.TileX, L.TileY) != FLAT_SLOPE &&
                                COVER_PATTERN.Behind == 1) {
                                Cover.TerrainHeight = GetMaxCellHeight(L.TileX, L.TileY);
                                Cover.Height = CoverSlope.Height;
                                Cover.MaskX = CoverSlope.MaskX;
                                Cover.MaskY = CoverSlope.MaskY;
                                Cover.SourceX = CoverSlope.SourceX;
                                Cover.SourceY = CoverSlope.SourceY;
                                Cover.Width = CoverSlope.Width;
                                Cover.OffsetX = CoverSlope.OffsetX;
                                PlaceCover(L.CoverIndex);
                                Cover.Elevation = (Cover.TerrainHeight - 1) * 9 + CoverSlope.Lift;
                                Cover.Top = Cover.BaseY - Cover.Elevation - 25;
                                if ((int)SpriteScratchClipHeight + SpriteScratchScreenY > Cover.Top &&
                                    SPRITE_RIGHT > Cover.Left && Cover.Left + Cover.Width > SpriteScratchScreenX) {
                                    if (Cover.Left > SpriteScratchScreenX) {
                                        Cover.Width = RIGHT_FIRST(_DX, (int)SpriteScratchClipWidth, -,
                                                                  Cover.Left - SpriteScratchScreenX);
                                        ARM_ENDS();
                                    } else if (RIGHT_FIRST(_DX, Cover.Left + Cover.Width, <, SPRITE_RIGHT)) {
                                        Cover.Width = Cover.Width + Cover.Left - SpriteScratchScreenX;
                                        CUT_COVER_LEFT;
                                        Cover.Left = SpriteScratchScreenX;
                                        ARM_ENDS();
                                    } else {
                                        CUT_COVER_LEFT;
                                        Cover.Width = SpriteScratchClipWidth;
                                        Cover.Left = SpriteScratchScreenX;
                                    }
                                    if (Cover.Top > SpriteScratchScreenY) {
                                        Cover.Height = RIGHT_FIRST(_DX, (int)SpriteScratchClipHeight, -,
                                                                   Cover.Top - SpriteScratchScreenY);
                                        ARM_ENDS();
                                    } else {
                                        Cover.Height = SpriteScratchClipHeight;
                                        CUT_COVER_TOP;
                                        Cover.Top = SpriteScratchScreenY;
                                    }
                                    BitBlt(MainMapCanvasHandle, Cover.Left, Cover.Top, Cover.Width, Cover.Height,
                                           HouseAtlasDC, Cover.MaskX, Cover.MaskY, SRCAND);
                                    BitBlt(MainMapCanvasHandle, Cover.Left, Cover.Top, Cover.Width, Cover.Height,
                                           HouseAtlasDC, Cover.SourceX, Cover.SourceY, SRCINVERT);
                                }
                            }
                        }
                    }
                    if (L.CoverIndex == 2)
                        break;
                }
            _AX = FirstOcclusionIndex;
            if ((int)_AX <= 29)
                for (L.CoverIndex = _AX;; L.CoverIndex++) {
                    L.TileX = COVER_TILE_X + TileX;
                    L.TileY = COVER_TILE_Y + TileY;
                    if (L.TileX > 0 && L.TileX < LAST_MAP_TILE && L.TileY > 0 && L.TileY < LAST_MAP_TILE) {
                        Cover.Kind = ReadBoundedStructureTileKind(L.TileX, L.TileY);
                        if (Cover.Kind < 254) {
                            L.Frame = RotateTileKindAndFrame((TTileKindView *)&Cover.Kind,
                                                             ReadBoundedTileVisualVariant(L.TileX, L.TileY));
                            Cover.Pattern = RIGHT_FIRST(_DX, COVER_KIND.FirstObjectIndex, +,
                                                        (_CX = COVER_KIND.FramePeriod, L.Frame) % (int)_CX);
                            if (COVER_PATTERN.Occlusion != 1 &&
                                !(ACTOR.Kind >= FIRST_ROAD_ACTOR && ACTOR.Kind <= LAST_ROAD_ACTOR &&
                                  COVER_PATTERN.Occlusion == 2)) {
                                Cover.TerrainHeight = GetMaxCellHeight(L.TileX, L.TileY);
                                Cover.Sheet = COVER_KIND.ObjectSheetIndex;
                                Cover.Height = COVER_PATTERN.Height;
                                Cover.MaskX = COVER_PATTERN.AndX;
                                Cover.MaskY = COVER_PATTERN.AndY;
                                Cover.SourceX = COVER_PATTERN.XorX;
                                Cover.SourceY = COVER_PATTERN.XorY;
                                Cover.Width = COVER_PATTERN.Width;
                                Cover.OffsetX = COVER_PATTERN.ShiftX;
                                PlaceCover(L.CoverIndex);
                                Cover.Elevation =
                                    RIGHT_FIRST(_DX, (Cover.TerrainHeight - 1) * 9, +, COVER_PATTERN.Lift);
                                Cover.Top = Cover.BaseY - Cover.Elevation - 25;
                                if ((int)SpriteScratchClipHeight + SpriteScratchScreenY > Cover.Top &&
                                    SPRITE_RIGHT > Cover.Left && Cover.Left + Cover.Width > SpriteScratchScreenX) {
                                    if (Cover.Left > SpriteScratchScreenX) {
                                        if (RIGHT_FIRST(_DX, Cover.Left + Cover.Width, <, SPRITE_RIGHT)) {
                                            ARM_ENDS(); /* all of it is within the sprite */
                                        } else {
                                            Cover.Width = RIGHT_FIRST(_DX, (int)SpriteScratchClipWidth, -,
                                                                      Cover.Left - SpriteScratchScreenX);
                                            ARM_ENDS();
                                        }
                                    } else if (RIGHT_FIRST(_DX, Cover.Left + Cover.Width, <, SPRITE_RIGHT)) {
                                        Cover.Width = Cover.Width + Cover.Left - SpriteScratchScreenX;
                                        CUT_COVER_LEFT;
                                        Cover.Left = SpriteScratchScreenX;
                                        ARM_ENDS();
                                    } else {
                                        CUT_COVER_LEFT;
                                        Cover.Width = SpriteScratchClipWidth;
                                        Cover.Left = SpriteScratchScreenX;
                                    }
                                    if (Cover.Top > SpriteScratchScreenY) {
                                        if (RIGHT_FIRST(_DX, Cover.Top + Cover.Height, <, SPRITE_BOTTOM)) {
                                            ARM_ENDS(); /* all of it is within the sprite */
                                        } else {
                                            Cover.Height = RIGHT_FIRST(_DX, (int)SpriteScratchClipHeight, -,
                                                                       Cover.Top - SpriteScratchScreenY);
                                            ARM_ENDS();
                                        }
                                    } else if (RIGHT_FIRST(_DX, Cover.Top + Cover.Height, <, SPRITE_BOTTOM)) {
                                        Cover.Height = Cover.Height + Cover.Top - SpriteScratchScreenY;
                                        CUT_COVER_TOP;
                                        Cover.Top = SpriteScratchScreenY;
                                        ARM_ENDS();
                                    } else {
                                        Cover.Height = SpriteScratchClipHeight;
                                        CUT_COVER_TOP;
                                        Cover.Top = SpriteScratchScreenY;
                                    }
                                    BitBlt(MainMapCanvasHandle, Cover.Left, Cover.Top, Cover.Width, Cover.Height,
                                           BitmapCanvasDCs[Cover.Sheet], Cover.MaskX, Cover.MaskY, SRCAND);
                                    BitBlt(MainMapCanvasHandle, Cover.Left, Cover.Top, Cover.Width, Cover.Height,
                                           BitmapCanvasDCs[Cover.Sheet], Cover.SourceX, Cover.SourceY, SRCINVERT);
                                }
                            }
                        }
                    }
                    if (L.CoverIndex == 29)
                        break;
                }
        }
    } else
        DrawBitmapText(
            *(TObject *)&MainScreenFormPtr->Hauptbild, 1, SpriteScratchScreenX, SpriteScratchScreenY, 100, 0, 0,
            (FormatScaledInteger(L.Temp, ACTOR.KindSpecificValue), PStrCat(L.Temp, CODE_LITERAL(0x3A17)), /* ' ' */
             PStrCat(L.Temp, CurrencyTextPtr), L.Temp));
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
                PLACE_ACTOR_BY_STRUCTURE(MissHolidayOffsets, 123);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00117fb1 */
#define MAP_TOOL_PREVIEWED                                                                                             \
    (((int)ActiveMapToolMode <= 21 && (int)ActiveMapToolMode >= 8) || ActiveMapToolMode == 6 || ActiveMapToolMode == 7)
void RenderAnimationFrame(void)
{
    RefreshActorsForViewRotation();
    if (ActorProcessingOptionBytes[0] != 0) {
        if (ActorFrameEnabled == 1) {
            SpawnWorldAndViewportActors();
            CollectAndSortVisibleActors();
            if (MAP_TOOL_PREVIEWED)
                UpdateMapToolPreview();
            RenderSortedVisibleActors();
            if (MAP_TOOL_PREVIEWED)
                RenderMapToolPreview();
            TControl__Refresh(MainScreenFormPtr->Hauptbild);
            if (MAP_TOOL_PREVIEWED)
                RestoreObjectBackgroundRects();
            RestoreSortedObjectBackgroundRects();
        }
    } else
        TControl__Refresh(MainScreenFormPtr->Hauptbild);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001180a7 */
#define NEXT_NUMBER(Temp, Digits) (int)StrToInt((SysCopy(Temp, L.DataLine, 1, Digits), Temp))
#define DROP_NUMBER(Digits) SysDelete(L.DataLine, 1, Digits)
/* FRAME 776 */
void NEAR LoadAnimationDataTables(void)
{
    struct {
        union { /* the frame loop keeps its last index above its own buffer */
            struct {
                uint8_t Unused[2], Temp[256];
            } Row;
            struct {
                uint8_t Temp[256];
                int LastFrame;
            } Frame;
        } S;
        uint8_t DataLine[256];
        TText AnimationFile;
        int EntryIndex;
        int8_t FrameByte, WordIndex;
        int RowIndex;
    } L;
    AssignText(L.AnimationFile, (PStrLoad(L.S.Row.Temp, GameDataDirectory), PStrCat(L.S.Row.Temp, CODE_LITERAL(0x8066)),
                                 L.S.Row.Temp)); /* animdat1.dat */
    ResetText(L.AnimationFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        READ_LINE_OR_HALT(L.AnimationFile, L.DataLine);
        for (L.WordIndex = 0;; L.WordIndex++) {
            _CX = NEXT_NUMBER(L.S.Row.Temp, 5);
            FAR_CELL(int, (int (*)[11])ActorSpriteMetrics, L.RowIndex, L.WordIndex, _DX) = _CX;
            DROP_NUMBER(5);
            if (L.WordIndex == 10)
                break;
        }
        if (L.RowIndex == 682)
            break;
    }
    CloseText(L.AnimationFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        for (L.EntryIndex = 0;; L.EntryIndex++) {
            for (L.FrameByte = 0;; L.FrameByte++) {
                FAR_CELL3(uint8_t, (uint8_t (*)[47][4])ActorFrames, L.RowIndex, L.EntryIndex, L.FrameByte) = 0;
                if (L.FrameByte == 3)
                    break;
            }
            if (L.EntryIndex == 46)
                break;
        }
        if (L.RowIndex == 39)
            break;
    }
    AssignText(L.AnimationFile, (PStrLoad(L.S.Row.Temp, GameDataDirectory), PStrCat(L.S.Row.Temp, CODE_LITERAL(0x8073)),
                                 L.S.Row.Temp)); /* animdat2.dat */
    ResetText(L.AnimationFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        L.EntryIndex = 0;
        do {
            READ_LINE_OR_HALT(L.AnimationFile, L.DataLine);
            for (L.FrameByte = 0;; L.FrameByte++) {
                _SI = NEXT_NUMBER(L.S.Row.Temp, 5);
                FAR_CELL3(uint8_t, (uint8_t (*)[47][4])ActorFrames, L.RowIndex, L.EntryIndex, L.FrameByte) =
                    (uint8_t)_SI;
                DROP_NUMBER(5);
                if (L.FrameByte == 3)
                    break;
            }
            L.EntryIndex++;
        } while (FAR_CELL(TByteAnimationFrame, ActorFrames, L.RowIndex, L.EntryIndex - 1, _DX).StepAction !=
                 255); /* the last */
        if (L.RowIndex == 39)
            break;
    }
    CloseText(L.AnimationFile);
    AssignText(L.AnimationFile, (PStrLoad(L.S.Row.Temp, GameDataDirectory), PStrCat(L.S.Row.Temp, CODE_LITERAL(0x8080)),
                                 L.S.Row.Temp)); /* neintrag.dat */
    ResetText(L.AnimationFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        READ_LINE_OR_HALT(L.AnimationFile, L.DataLine);
        for (L.EntryIndex = 0;; L.EntryIndex++) {
            _CL = (uint8_t)NEXT_NUMBER(L.S.Row.Temp, 3);
            FAR_CELL(uint8_t, NextPathStates, L.RowIndex, L.EntryIndex, _DX) = _CL;
            DROP_NUMBER(3);
            if (L.EntryIndex == 3)
                break;
        }
        if (L.RowIndex == 100)
            break;
    }
    CloseText(L.AnimationFile);
    AssignText(L.AnimationFile, (PStrLoad(L.S.Row.Temp, GameDataDirectory), PStrCat(L.S.Row.Temp, CODE_LITERAL(0x808D)),
                                 L.S.Row.Temp)); /* animdat3.dat */
    ResetText(L.AnimationFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        L.S.Frame.LastFrame = CoordinateFrameRanges[L.RowIndex].LastFrame;
        L.EntryIndex = 0;
        if (L.EntryIndex <= L.S.Frame.LastFrame) {
            for (;; L.EntryIndex++) {
                READ_LINE_OR_HALT(L.AnimationFile, L.DataLine);
                _CX = NEXT_NUMBER(L.S.Frame.Temp, 5);
                FAR_CELL(TAnimationFrame, CoordinateFrames, L.RowIndex, L.EntryIndex, _DX).X = _CX;
                DROP_NUMBER(5);
                _CX = NEXT_NUMBER(L.S.Frame.Temp, 5);
                FAR_CELL(TAnimationFrame, CoordinateFrames, L.RowIndex, L.EntryIndex, _DX).Y = _CX;
                DROP_NUMBER(5);
                _CX = NEXT_NUMBER(L.S.Frame.Temp, 5);
                FAR_CELL(TAnimationFrame, CoordinateFrames, L.RowIndex, L.EntryIndex, _DX).Direction = _CX;
                DROP_NUMBER(5);
                if (L.EntryIndex == L.S.Frame.LastFrame)
                    break;
            }
        }
        if (L.RowIndex == 15)
            break;
    }
    CloseText(L.AnimationFile);
    AssignText(L.AnimationFile, (PStrLoad(L.S.Row.Temp, GameDataDirectory), PStrCat(L.S.Row.Temp, CODE_LITERAL(0x809A)),
                                 L.S.Row.Temp)); /* animdat4.dat */
    ResetText(L.AnimationFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        for (L.EntryIndex = 0;; L.EntryIndex++) {
            READ_LINE_OR_HALT(L.AnimationFile, L.DataLine);
            _CX = NEXT_NUMBER(L.S.Row.Temp, 5);
            FAR_CELL(TAnimationFrame, CompactActorFrames, L.RowIndex, L.EntryIndex, _DX).X = _CX;
            DROP_NUMBER(5);
            _CX = NEXT_NUMBER(L.S.Row.Temp, 5);
            FAR_CELL(TAnimationFrame, CompactActorFrames, L.RowIndex, L.EntryIndex, _DX).Y = _CX;
            DROP_NUMBER(5);
            _CX = NEXT_NUMBER(L.S.Row.Temp, 5);
            FAR_CELL(TAnimationFrame, CompactActorFrames, L.RowIndex, L.EntryIndex, _DX).Direction = _CX;
            DROP_NUMBER(5);
            if (L.EntryIndex == 15)
                break;
        }
        if (L.RowIndex == 7)
            break;
    }
    CloseText(L.AnimationFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011868c */
#define LAST_ACTOR_SLOT 1600
#define LAST_RESERVED_ACTOR_SLOT 35
/* FRAME 4 */
void InitializeAnimationSubsystem(void)
{
    struct {
        int GridRow, Index;
    } L;
    *(void *NEAR *)&VisibleActorsPtr = GetMem(0x258C);
    *(void *NEAR *)&Slots = GetMem(0xFA28);
    *(void *NEAR *)&ActorSpriteMetricsTablePtr = GetMem(0x3AB2);
    *(void *NEAR *)&ActorFrameTable = GetMem(0x1D60);
    *(void *NEAR *)&PrimaryActorTileStateMap = GetMem(0xF619);
    *(void *NEAR *)&SecondaryActorTileStateMap = GetMem(0xF619);
    *(void *NEAR *)&TerrainTransitionsPtr = GetMem(0x194);
    *(void *NEAR *)&ActorCoordinateFrameTablePtr = GetMem(0xBA0);
    *(void *NEAR *)&CompactActorFrameTablePtr = GetMem(0x300);
    for (L.Index = 0;; L.Index++) {
        for (L.GridRow = 0;; L.GridRow++) {
            FAR_CELL(uint8_t, PrimaryActorTileStateMap, L.Index, L.GridRow, _DX) = 255;
            FAR_CELL(uint8_t, SecondaryActorTileStateMap, L.Index, L.GridRow, _DX) = 255;
            if (L.GridRow == 250)
                break;
        }
        if (L.Index == 250)
            break;
    }
    for (L.Index = 1;; L.Index++) {
        Slots[L.Index].TileX = 0;
        Slots[L.Index].TileY = 0;
        Slots[L.Index].PixelOffsetX = 0;
        Slots[L.Index].PixelOffsetY = 0;
        Slots[L.Index].KindSpecificSelector = 0;
        Slots[L.Index].SpriteIndex = 0;
        Slots[L.Index].ScreenLeft = 0;
        Slots[L.Index].ScreenTop = 0;
        Slots[L.Index].ScreenWidth = 0;
        Slots[L.Index].ScreenHeight = 0;
        Slots[L.Index].Visible = 0;
        Slots[L.Index].Kind = 0;
        Slots[L.Index].KindSpecificState = 0;
        Slots[L.Index].KindSpecificValue = 100;
        if (L.Index == LAST_ACTOR_SLOT)
            break;
    }
    for (L.Index = 1;; L.Index++) {
        Slots[L.Index].Kind = 6;
        if (L.Index == LAST_RESERVED_ACTOR_SLOT)
            break;
    }
    for (L.Index = 0;; L.Index++) {
        Slots[L.Index].UnusedSlotFlag = 1;
        Slots[L.Index].SkipOcclusionAndTileCleanup = 0;
        if (L.Index == LAST_ACTOR_SLOT)
            break;
    }
    ActorSlotHighWater = 47;
    SpawnedSharkCount = 0;
    SpawnedWhaleCount = 0;
    LoadAnimationDataTables();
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00118a07 */
void ReadAnimationState(void *StateFile)
{
    BlockRead(StateFile, StepDeltas, sizeof(StepDeltas), 0);
    BlockRead(StateFile, Slots, (uint16_t)(1601 * sizeof(*Slots)), 0);
    BlockRead(StateFile, ActorFrames, 40 * sizeof(*ActorFrames), 0);
    BlockRead(StateFile, NextPathStates, 101 * sizeof(*NextPathStates), 0);
    BlockRead(StateFile, CoordinateFrames, 16 * sizeof(*CoordinateFrames), 0);
    BlockRead(StateFile, &ActorSlotHighWater, 2, 0);
    BlockRead(StateFile, &SpawnedWhaleCount, 2, 0);
    BlockRead(StateFile, &SpawnedSharkCount, 2, 0);
}
#endif
