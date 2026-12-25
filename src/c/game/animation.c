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
#define FACING_SPRITE_BASE(Kind) FacingSpriteBases[MapFacing][(Kind) - 53]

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
    return IsMapPointVisible(LOW_WORD(Position), HIGH_WORD(Position));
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
void SpawnFloatingValueIndicator(int32_t Position, int32_t Value)
{
    int ActorIndex;
    for (ActorIndex = 36; ActorIndex <= 46;
         ActorIndex++) { /* LastReservedActorSlot + 1 .. ActorSlotHighWaterStart - 1 */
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
    }
}
#endif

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
#define SHOW_ACTOR(Slot, KeepsTile)                                                                                    \
    Slot.UnusedSlotFlag = 1;                                                                                           \
    Slot.SkipOcclusionAndTileCleanup = KeepsTile;                                                                      \
    Slot.Visible = 1
#define CLAIM_ACTOR_TILE PrimaryActorTileStateMap[SLOT.TileX][SLOT.TileY] = (uint8_t)Kind
#define INHERIT_SPAWN_ORIGIN                                                                                           \
    POINT_BITS(SLOT.OriginTileX) = SpawnOriginPosition;                                                                \
    SpawnOriginLowWord = -1
#define SHOW_CYCLED_SPRITE(Count, First)                                                                               \
    _AX = ((int)SLOT.KindSpecificState + (int)SLOT.TileX + (int)SLOT.TileY) % (Count);                                 \
    SLOT.SpriteIndex = ActorSpriteCycle[(int)(_AX += (First))] + 24
static void StartRoadActor(int32_t Position, uint16_t Kind, uint16_t ActorIndex)
{
    SLOT.Kind = (uint8_t)Kind;
    POINT_BITS(SLOT.TileX) = Position;
    SLOT.SpriteIndex = (Kind - 17) * 8 + 157;
    SLOT.KindSpecificSelector = 2;
    SLOT.KindSpecificState = 2;
    SLOT.KindSpecificValue = 0;
    SLOT.PixelOffsetX = ROAD_FRAME(SLOT.KindSpecificState).X;
    SLOT.PixelOffsetY = ROAD_FRAME(SLOT.KindSpecificState).Y;
}
/* on the tile, without an offset */
static void StartActorAt(int32_t Position, uint16_t Kind, uint16_t ActorIndex)
{
    SLOT.PixelOffsetX = 0;
    SLOT.PixelOffsetY = 0;
    SLOT.Kind = (uint8_t)Kind;
    POINT_BITS(SLOT.TileX) = Position;
    SHOW_ACTOR(SLOT, 0);
}
static void StartWhale(uint16_t Kind, uint16_t ActorIndex)
{
    SLOT.KindSpecificState = 28 - ((int)SLOT.TileX + (int)SLOT.TileY) % 28;
    SLOT.KindSpecificValue = (int)SLOT.KindSpecificState + 700;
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
    SLOT.KindSpecificFirstWord = (int32_t)(int)SLOT.TileX + (int32_t)Random(5) - 2;
    SLOT.KindSpecificSecondWord = (int32_t)(int)SLOT.TileY + (int32_t)Random(5) - 2;
    CLAIM_ACTOR_TILE;
    INHERIT_SPAWN_ORIGIN;
}
/* from the nearest map corner to the harbor tile at Position */
static void StartShip(int32_t Position, uint16_t Kind, uint16_t ActorIndex, uint16_t StructureKind)
{
    SLOT.KindSpecificFirstWord = UNFOLDED(SPAWN_TILE.X) + HarborActorOffsets[StructureKind].X;
    SLOT.KindSpecificSecondWord = UNFOLDED(SPAWN_TILE.Y) + HarborActorOffsets[StructureKind].Y;
    POINT_BITS(SLOT.OriginTileX) = POINT_BITS(SLOT.TileX);
    SLOT.Kind = (uint8_t)Kind;
    SHOW_ACTOR(SLOT, 0);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = 0;
    SLOT.KindSpecificTailWord = 0;
}
static void StartBlast(int32_t Position, uint16_t Kind, uint16_t ActorIndex, uint16_t Sprite)
{
    SLOT.Kind = (uint8_t)Kind;
    POINT_BITS(SLOT.TileX) = Position;
    SHOW_ACTOR(SLOT, 0);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = 8;
    SLOT.SpriteIndex = Sprite;
    SLOT.PixelOffsetX = 31 - ActorSpriteMetrics[SLOT.SpriteIndex].Width / 2;
    SLOT.PixelOffsetY = 16 - ActorSpriteMetrics[SLOT.SpriteIndex].Height / 2;
}
#define SITE EventSites[ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y) - 40]
/* the tiles a plane needs to come down */
#define DESCENT_TILES                                                                                                  \
    ((int)(FLYING_ALTITUDE - (int)(ReadBoundedMaxCellHeight(SPAWN_TILE.X, SPAWN_TILE.Y) - 1) * 9) / 24)
/* the target: before the runway's end at (EndX, EndY), as far off as the descent takes */
#define APPROACH_ALONG_X(EndX, EndY)                                                                                   \
    SLOT.KindSpecificFirstWord = DESCENT_TILES + SPAWN_TILE.X + SITE.EndX;                                             \
    SLOT.KindSpecificSecondWord = SITE.EndY + SPAWN_TILE.Y;                                                            \
    SLOT.OriginTileX = SITE.EndX + SPAWN_TILE.X;                                                                       \
    SLOT.OriginTileY = SITE.EndY + SPAWN_TILE.Y
#define APPROACH_ALONG_Y(EndX, EndY)                                                                                   \
    SLOT.KindSpecificFirstWord = SITE.EndX + SPAWN_TILE.X;                                                             \
    SLOT.KindSpecificSecondWord = DESCENT_TILES + SPAWN_TILE.Y + SITE.EndY;                                            \
    SLOT.OriginTileX = SITE.EndX + SPAWN_TILE.X;                                                                       \
    SLOT.OriginTileY = SITE.EndY + SPAWN_TILE.Y
static void ChooseApproach(int32_t Position, uint16_t ActorIndex)
{
    SLOT.KindSpecificSelector = SITE.Kind;
    switch (SLOT.KindSpecificSelector) {
        case 25:
            if (Random(2) == 1) {
                APPROACH_ALONG_X(X, Y);
            } else {
                APPROACH_ALONG_X(AlternateX, AlternateY);
            }
            break;
        case 31:
            if (Random(2) == 1) {
                APPROACH_ALONG_Y(X, Y);
            } else {
                APPROACH_ALONG_Y(AlternateX, AlternateY);
            }
            break;
    }
}
#define PLANE_FACING_SPRITE(First) (((int)SLOT.Kind - 7) * 8 + (First) + (int)SLOT.KindSpecificState)
#define COPY_TO_SHADOW                                                                                                 \
    POINT_BITS(SHADOW.TileX) = POINT_BITS(SLOT.TileX);                                                                 \
    SHADOW.KindSpecificSelector = SLOT.KindSpecificSelector;                                                           \
    SHADOW.PixelOffsetX = 0;                                                                                           \
    SHADOW.KindSpecificState = 0
static void StartPlane(uint16_t Kind, uint16_t ActorIndex, uint16_t ShadowIndex)
{
    SLOT.Kind = (uint8_t)Kind;
    POINT_BITS(SLOT.TileX) = GetNearestMapCorner(POINT_BITS(SLOT.KindSpecificFirstWord));
    SLOT.PixelOffsetX = 0;
    SLOT.PixelOffsetY = -5;
    SHOW_ACTOR(SLOT, 1);
    SLOT.KindSpecificState = 0;
    SLOT.KindSpecificValue = 0;
    SLOT.SpriteIndex = PLANE_FACING_SPRITE(PLANE_SPRITE);
    SLOT.KindSpecificTailWord = FLYING_ALTITUDE;
    SHADOW.Kind = Kind + 3;
    COPY_TO_SHADOW;
    SHADOW.SpriteIndex = PLANE_FACING_SPRITE(PLANE_SHADOW_SPRITE);
    SHADOW.KindSpecificValue = 0;
    SHADOW.PixelOffsetY = 0;
    SHOW_ACTOR(SHADOW, 1);
}
static void StartHelicopter(int32_t Position, uint16_t Kind, uint16_t ActorIndex, uint16_t ShadowIndex)
{
    SLOT.KindSpecificFirstWord = 3;
    SLOT.Kind = (uint8_t)Kind;
    POINT_BITS(SLOT.TileX) = Position;
    SHOW_ACTOR(SLOT, 1);
    SLOT.KindSpecificSelector = Random(8);
    SLOT.KindSpecificState = 20;
    SLOT.KindSpecificValue = CoordinateFrameRanges[SLOT.KindSpecificSelector].InitialFrame;
    SLOT.SpriteIndex = 408;
    SLOT.KindSpecificTailWord = 0;
    SHADOW.Kind = Kind + 1;
    COPY_TO_SHADOW;
    SHADOW.KindSpecificValue = 0;
    SHADOW.PixelOffsetY = 0;
    SHOW_ACTOR(SHADOW, 1);
}
#undef SLOT
#undef SHADOW
#define SLOT Slots[ActorIndex]
#define SWIM(Count, First)                                                                                             \
    SLOT.KindSpecificState = 0;                                                                                        \
    SLOT.KindSpecificValue = 255;                                                                                      \
    SHOW_CYCLED_SPRITE(Count, First)
#define CORNER_X(Corner) (FacingOffsets[MapFacing][Corner].X + Origin.X)
#define CORNER_Y(Corner) (FacingOffsets[MapFacing][Corner].Y + Origin.Y)
#define EFFECT_AT_VIEW_CORNER(Corner, OffsetX, OffsetY, Duration, Sprite)                                              \
    NormalizeMapPoint(Position, &Origin);                                                                              \
    SLOT.Kind = (uint8_t)Kind;                                                                                         \
    SLOT.TileX = CORNER_X(Corner);                                                                                     \
    SLOT.TileY = CORNER_Y(Corner);                                                                                     \
    StartEffect(ActorIndex, OffsetX, OffsetY, Duration, Sprite)
#define PLAY_IF_VISIBLE(Sound)                                                                                         \
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                          \
    PlaySoundEffect(Sound)
#define ASSIGN_EFFECT(X, Y, OffsetX, OffsetY, Sprite, KeepsTile, Duration, FirstWord, SecondWord)                      \
    AssignActorSlotFields(ActorIndex, X, Y, OffsetX, OffsetY, 0, Sprite, 1, KeepsTile, 1, (uint8_t)Kind, 0, Duration,  \
                          FirstWord, SecondWord, 0, 0, 0)
#define EFFECT_AT_TILE(OffsetX, OffsetY, Sprite, Duration)                                                             \
    ASSIGN_EFFECT(SPAWN_TILE.X, SPAWN_TILE.Y, OffsetX, OffsetY, Sprite, 0, Duration, 0, 0)
#define EFFECT_AT_CORNER(Corner, OffsetX, OffsetY, Sprite, Duration)                                                   \
    NormalizeMapPoint(Position, &Origin);                                                                              \
    ASSIGN_EFFECT(CORNER_X(Corner), CORNER_Y(Corner), OffsetX, OffsetY, Sprite, 0, Duration, 0, 0)
#define EFFECT_BY_STRUCTURE(Table, First, OffsetX, OffsetY, Sprite, Duration)                                          \
    NormalizeMapPoint(Position, &Origin);                                                                              \
    ASSIGN_EFFECT(Table[MapFacing][ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y) - First].X + Origin.X,     \
                  Table[MapFacing][ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y) - First].Y + Origin.Y,     \
                  OffsetX, OffsetY, Sprite, 0, Duration, 0, 0)
#define TRAVELLING_EFFECT(OffsetX, OffsetY, Step)                                                                      \
    ASSIGN_EFFECT(SPAWN_TILE.X, SPAWN_TILE.Y, OffsetX, OffsetY, FACING_SPRITE_BASE(Kind), 0, 4,                        \
                  InitialEffectTileTravelCount, Step)
#define SLOPE_MARK(Duration)                                                                                           \
    ASSIGN_EFFECT(SPAWN_TILE.X, SPAWN_TILE.Y, 0, 0, GetRotatedSlopeKind(SPAWN_TILE.X, SPAWN_TILE.Y) + 380, 1,          \
                  Duration, 0, 0)
void SpawnActorAtPosition(int32_t Position, uint16_t Kind)
{
    int ActorIndex, ShadowIndex;
    uint8_t UsedHighWaterSlot;
    TPoint Origin;
    uint16_t StructureKind;
    int LastIndex;
    if (Kind != 7 && Kind != 8 && Kind != 9 && Kind != HELICOPTER_ACTOR) {
        UsedHighWaterSlot = 0;
        LastIndex = ActorSlotHighWater;
        for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= LastIndex; ActorIndex++) {
            if (SLOT.Kind == 0 && ActorIndex < LAST_SPAWNED_SLOT) {
                if (ActorProcessingOptionBytes[1] != 0)
                    switch (Kind) {
                        case 17:
                        case 18:
                        case 19:
                        case 20:
                        case 21:
                        case 22:
                            if (HasActorSpawnConflict(SPAWN_TILE.Y, SPAWN_TILE.X, Kind, ActorIndex) == 0) {
                                StartRoadActor(Position, Kind, ActorIndex);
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
                                PrimaryActorTileStateMap[SPAWN_TILE.X][SPAWN_TILE.Y] = (uint8_t)SLOT.KindSpecificState;
                                UpdateRoadTrafficSpriteOffsets(ActorIndex);
                                INHERIT_SPAWN_ORIGIN;
                            }
                            break;
                        case WHALE_ACTOR:
                            StartActorAt(Position, Kind, ActorIndex);
                            StartWhale(Kind, ActorIndex);
                            break;
                        case SHARK_ACTOR:
                            StartActorAt(Position, Kind, ActorIndex);
                            SWIM(12, 10);
                            CLAIM_ACTOR_TILE;
                            break;
                        case TENNIS_ACTOR:
                            StartActorAt(Position, Kind, ActorIndex);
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
                            break;
                        case 31:
                            EFFECT_AT_VIEW_CORNER(1, 9, -8, 8, 283);
                            break;
                        case 32:
                            StartActorAt(Position, Kind, ActorIndex);
                            SLOT.KindSpecificState = 0;
                            SLOT.KindSpecificValue = 0;
                            SLOT.SpriteIndex = 291;
                            POINT_BITS(SLOT.OriginTileX) = Position;
                            SendSurfer(Kind, ActorIndex);
                            break;
                        case 33:
                            StartActorAt(Position, Kind, ActorIndex);
                            SLOT.KindSpecificState = 0;
                            SLOT.KindSpecificValue = 0;
                            SLOT.SpriteIndex = 299;
                            POINT_BITS(SLOT.OriginTileX) = Position;
                            POINT_BITS(SLOT.OriginTileX) = Position; /* twice in the original too */
                            SendSurfer(Kind, ActorIndex);
                            break;
                        case 34:
                        case 35:
                        case 36:
                            POINT_BITS(SLOT.TileX) = GetNearestMapCorner(Position);
                            StructureKind = ReadBoundedStructureTileKind(SPAWN_TILE.X, SPAWN_TILE.Y);
                            StartShip(Position, Kind, ActorIndex, StructureKind);
                            switch (Kind) {
                                case 34:
                                    SLOT.SpriteIndex = 307;
                                    break;
                                case 35:
                                    SLOT.SpriteIndex = 315;
                                    break;
                                case 36:
                                    SLOT.SpriteIndex = 323;
                                    break;
                            }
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
                            UpdateActorNegativeYOffsets(ActorIndex);
                            break;
                        case 54:
                            TRAVELLING_EFFECT(27, 12, 4);
                            UpdateActorNegativeXOffsets(ActorIndex);
                            break;
                        case 55:
                            TRAVELLING_EFFECT(7, 11, 2);
                            UpdateActorTwoStepNegativeYOffsets(ActorIndex);
                            break;
                        case 56:
                            TRAVELLING_EFFECT(25, 11, 2);
                            UpdateActorTwoStepNegativeXOffsets(ActorIndex);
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
                switch (Kind) {
                    case 6:
                        break;
                    case EXPLOSION_ACTOR:
                        StartBlast(Position, Kind, ActorIndex, 219);
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0) {
                            switch (Random(2)) {
                                case 0:
                                    PlaySoundEffect(22);
                                    break;
                                case 1:
                                    PlaySoundEffect(23);
                                    break;
                            }
                        }
                        break;
                    case DEMOLITION_ACTOR:
                        StartBlast(Position, Kind, ActorIndex, 331);
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0) {
                            switch (Random(2)) {
                                case 0:
                                    PlaySoundEffect(21);
                                    break;
                                case 1:
                                    PlaySoundEffect(5);
                                    break;
                            }
                        }
                        break;
                    case 42:
                        SLOPE_MARK(10);
                        break;
                    case 70:
                        SLOPE_MARK(100);
                        break;
                    case 43:
                    case 44:
                    case 45:
                        EFFECT_AT_TILE(0, 0, (Kind - 43) * 3 + 399, 30);
                        CLAIM_ACTOR_TILE;
                        break;
                }
                if (ActorIndex == ActorSlotHighWater)
                    UsedHighWaterSlot = 1;
                ActorIndex = ActorSlotHighWater; /* ends the loop */
            }
        }
        if (UsedHighWaterSlot == 1 && (int)ActorSlotHighWater < LAST_SPAWNED_SLOT)
            ActorSlotHighWater++;
    } else if (ActorProcessingOptionBytes[1] != 0) {
        for (ActorIndex = FIRST_FLYING_SLOT; ActorIndex <= LAST_FLYING_SLOT; ActorIndex++) {
            if (SLOT.Kind == 0) {
                if (Kind != HELICOPTER_ACTOR) {
                    ChooseApproach(Position, ActorIndex);
                    ShadowIndex = ActorIndex + SHADOW_SLOTS;
                    StartPlane(Kind, ActorIndex, ShadowIndex);
                    ActorIndex = LAST_FLYING_SLOT; /* ends the loop */
                } else {
                    ShadowIndex = ActorIndex + SHADOW_SLOTS;
                    StartHelicopter(Position, Kind, ActorIndex, ShadowIndex);
                    UpdateHelicopterSpritesAndOffsets(ActorIndex);
                    ActorIndex = LAST_FLYING_SLOT; /* ends the loop */
                    PrimaryActorTileStateMap[SPAWN_TILE.X][SPAWN_TILE.Y] = 1;
                }
            }
        }
    }
}
#undef SLOT
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00112c04 */
uint8_t TrySpawnOriginLinkedActor(int32_t OriginPosition, uint16_t SpawnY, uint16_t SpawnX, uint16_t ActorKind)
{
    SpawnOriginPosition = OriginPosition;
    SpawnActorAtPosition(MAKE_LONG(SpawnX, SpawnY), ActorKind);
    if (SpawnOriginLowWord == -1)
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00112c3b */
/* RemoveOriginLinkedActors, but only the first actor found: the loop ends by raising ActorIndex to its limit. */
uint8_t RemoveFirstOriginLinkedActor(uint16_t OriginY, uint16_t OriginX)
{
    uint8_t Result;
    int ActorIndex, Limit;
    const TObjectSlotView *With; /* with Slots^[ActorIndex] */
    Result = 0;
    Limit = ActorSlotHighWater;
    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Limit; ActorIndex++) {
        With = &Slots[ActorIndex];
        switch (With->Kind) {
            case 17:
            case 18:
            case 19:
            case 20:
            case 21:
            case 22:
                if (UNFOLDED(OriginX) == With->OriginTileX && UNFOLDED(OriginY) == With->OriginTileY) {
                    ClearActorTransitionTileLayers(ActorIndex);
                    RemoveActorSlot(ActorIndex);
                    Result = 1;
                    PrimaryActorTileStateMap[With->TileX][With->TileY] = 255;
                    ActorIndex = ActorSlotHighWater;
                }
                break;
            case 32:
            case 33:
                if (UNFOLDED(OriginX) == With->OriginTileX && UNFOLDED(OriginY) == With->OriginTileY) {
                    RemoveActorSlot(ActorIndex);
                    Result = 1;
                    PrimaryActorTileStateMap[With->TileX][With->TileY] = 255;
                    ActorIndex = ActorSlotHighWater;
                }
                break;
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00112d2a */
uint8_t RemoveOriginLinkedActors(uint16_t OriginY, uint16_t OriginX)
{
    uint8_t Result;
    int ActorIndex, Limit;
    const TObjectSlotView *With; /* with Slots^[ActorIndex] */
    Result = 0;
    Limit = ActorSlotHighWater;
    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Limit; ActorIndex++) {
        With = &Slots[ActorIndex];
        switch (With->Kind) {
            case 17:
            case 18:
            case 19:
            case 20:
            case 21:
            case 22:
                if (UNFOLDED(OriginX) == With->OriginTileX && UNFOLDED(OriginY) == With->OriginTileY) {
                    ClearActorTransitionTileLayers(ActorIndex);
                    RemoveActorSlot(ActorIndex);
                    Result = 1;
                }
                break;
            case 32:
            case 33:
                if (UNFOLDED(OriginX) == With->OriginTileX && UNFOLDED(OriginY) == With->OriginTileY) {
                    PrimaryActorTileStateMap[With->TileX][With->TileY] = 255;
                    RemoveActorSlot(ActorIndex);
                    Result = 1;
                }
                break;
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00112df2 */
void RemoveActorSlot(uint16_t ActorIndex)
{
    switch (Slots[ActorIndex].Kind) {
        case 7:
        case 8:
        case 9:
        case 46:
            Slots[ActorIndex].Kind = 0;
            Slots[ActorIndex + 100].Kind = 0; /* the paired slot */
            break;
        case 17:
        case 18:
        case 19:
        case 20:
        case 21:
        case 22:
            if (PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY] > 0)
                PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY]--;
            if (PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY] == 0)
                PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY] = 0xFF;
            ClearActorTransitionTileLayers(ActorIndex);
            break;
        case 32:
        case 33:
            if (PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY] > 0)
                PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY]--;
            if (PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY] == 0)
                PrimaryActorTileStateMap[Slots[ActorIndex].OriginTileX][Slots[ActorIndex].OriginTileY] = 0xFF;
            break;
        default:
            if (Slots[ActorIndex].Kind != 0 && (int)Slots[ActorIndex].TileX > 0 && (int)Slots[ActorIndex].TileX < 250 &&
                (int)Slots[ActorIndex].TileY > 0 && (int)Slots[ActorIndex].TileY < 250) {
                PrimaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] = 0xFF;
                SecondaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] = 0xFF;
            }
            break;
    }
    Slots[ActorIndex].Kind = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00113083 */
void NEAR RecordActorSortEntry(uint16_t ActorIndex)
{
    VisibleActorsPtr[VisibleActorCount].ActorIndex = ActorIndex;
    VisibleActorsPtr[VisibleActorCount].Key = SpriteScratchScreenY;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001130ba */
#define VIEW_TILE_X ((int)Slots[ActorIndex].TileX - ViewportOriginXSigned)
#define VIEW_TILE_Y ((int)Slots[ActorIndex].TileY - ViewportOriginYSigned)
/* rounded down for the negative columns left of the view */
#define HALVED_COLUMN(Sum) (((Sum) + 1000) / 2 - 500)
void NEAR ProjectActorToScreenCoords(int *ScreenX, int *ScreenY, uint16_t ActorIndex)
{
    switch (MapFacing) {
        case 0:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_TILE_X - VIEW_TILE_Y);
            ProjectedTileRow = VIEW_TILE_X + VIEW_TILE_Y;
            ProjectedPixelY = ProjectedTileRow << 4;
            ProjectedPixelX = (ProjectedTileColumn << 6) + ((ProjectedTileRow & 1) << 5);
            *ScreenX = Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32 + (ViewportParityBias << 5);
            *ScreenY = Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset;
            break;
        case 2:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_TILE_X - VIEW_TILE_Y);
            ProjectedTileRow = VIEW_TILE_X + VIEW_TILE_Y;
            ProjectedTileColumn = 10 - ProjectedTileColumn;
            ProjectedTileRow = 26 - ProjectedTileRow;
            ProjectedPixelY = ProjectedTileRow << 4;
            ProjectedPixelX = (ProjectedTileColumn << 6) - ((ProjectedTileRow & 1) << 5);
            *ScreenX = Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32 - (ViewportParityBias << 5);
            *ScreenY = Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset;
            break;
        case 3:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_TILE_X + VIEW_TILE_Y);
            ProjectedTileRow = VIEW_TILE_X - VIEW_TILE_Y;
            ProjectedTileColumn = 13 - ProjectedTileColumn;
            ProjectedPixelY = ProjectedTileRow << 4;
            ProjectedPixelX = (ProjectedTileColumn << 6) - ((ProjectedTileRow & 1) << 5);
            *ScreenX = Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32;
            *ScreenY = Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset +
                       (ViewportParityBias << 4);
            break;
        case 1:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_TILE_X + VIEW_TILE_Y);
            ProjectedTileRow = VIEW_TILE_X - VIEW_TILE_Y;
            ProjectedTileRow = 19 - ProjectedTileRow;
            ProjectedPixelY = ProjectedTileRow << 4;
            ProjectedPixelX = (ProjectedTileColumn << 6) + ((1 - (ProjectedTileRow & 1)) << 5);
            *ScreenX = Slots[ActorIndex].PixelOffsetX + ProjectedPixelX - 32;
            *ScreenY = Slots[ActorIndex].PixelOffsetY + ProjectedPixelY - 25 - ElevationPixelOffset +
                       ((1 - ViewportParityBias) << 4);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00113496 */
#define LAST_RESERVED_ACTOR_SLOT 35
#define SLOT Slots[ActorIndex]
#define SPRITE_METRICS ActorSpriteMetrics[SLOT.SpriteIndex]
void SaveActorBackgroundForDrawing(uint16_t ActorIndex)
{
    uint16_t Unused[2];
    int TileX, TileY;
    (void)Unused;
    MapBackgroundDC = TCanvas__GetHandle(TBitmap__GetCanvas(SceneBackgroundBitmap));
    MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->Hauptbild));
    TileX = SLOT.TileX;
    TileY = SLOT.TileY;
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
            ProjectedSlopeKind = GetRotatedSlopeKind(TileX, TileY);
            ElevationPixelOffset = GetMaxCellHeight(TileX, TileY) * 9;
            break;
        default:
            ProjectedCornerHeight = GetViewCornerHeightOrZero(TileX, TileY);
            ProjectedSlopeKind = GetRotatedSlopeKind(TileX, TileY);
            ElevationPixelOffset = (ProjectedCornerHeight - 1) * 9 + TerrainSlopeHeights[ProjectedSlopeKind];
            if (ActorIndex == 0)
                ElevationPixelOffset = (ProjectedCornerHeight - 1) * 9;
    }
    ProjectActorToScreenCoords(&SpriteScratchScreenX, &SpriteScratchScreenY, ActorIndex);
    SLOT.UnusedSlotFlag = 0;
    SLOT.ScreenLeft = SpriteScratchScreenX;
    SLOT.ScreenTop = SpriteScratchScreenY;
    SLOT.ScreenWidth = SpriteScratchClipWidth;
    SLOT.ScreenHeight = SpriteScratchClipHeight;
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00113727 */
void NEAR SortVisibleActorSlots(void)
{
    int SortPass, EntryIndex;
    struct {
        uint16_t Unused, ActorIndex;
        int Key;
    } Saved;
    int LastPass;
    LastPass = VisibleActorCount - 1;
    for (SortPass = 1; SortPass <= LastPass; SortPass++) {
        int LastEntry;
        LastEntry = VisibleActorCount - 1;
        for (EntryIndex = 1; EntryIndex <= LastEntry; EntryIndex++) {
            if ((int)VisibleActorsPtr[EntryIndex].Key > (int)VisibleActorsPtr[EntryIndex + 1].Key) {
                Saved.Key = VisibleActorsPtr[EntryIndex].Key;
                Saved.ActorIndex = VisibleActorsPtr[EntryIndex].ActorIndex;
                VisibleActorsPtr[EntryIndex].Key = VisibleActorsPtr[EntryIndex + 1].Key;
                VisibleActorsPtr[EntryIndex].ActorIndex = VisibleActorsPtr[EntryIndex + 1].ActorIndex;
                VisibleActorsPtr[EntryIndex + 1].Key = Saved.Key;
                VisibleActorsPtr[EntryIndex + 1].ActorIndex = Saved.ActorIndex;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011385d */
void CollectAndSortVisibleActors(void)
{
    uint16_t ActorIndex;
    VisibleActorCount = 0;
    for (ActorIndex = 36; ActorIndex <= 1600; ActorIndex++) {
        if (Slots[ActorIndex].Kind != 0 && Slots[ActorIndex].Visible == 1 &&
            IsPackedPositionVisible(POINT_BITS(Slots[ActorIndex].TileX)) == 1) {
            VisibleActorCount++;
            SaveActorBackgroundForDrawing(ActorIndex);
        }
    }
    SortVisibleActorSlots();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001138c4 */
void RenderSortedVisibleActors(void)
{
    int SortedIndex;
    uint16_t Unused;
    (void)Unused;
    if ((int)VisibleActorCount > 0) {
        int LastEntry;
        LastEntry = VisibleActorCount;
        for (SortedIndex = 1; SortedIndex <= LastEntry; SortedIndex++) {
            if (Slots[VisibleActorsPtr[SortedIndex].ActorIndex].Visible != 0)
                DrawSceneSprite(
                    VisibleActorsPtr[SortedIndex].ActorIndex, Slots[VisibleActorsPtr[SortedIndex].ActorIndex].TileX,
                    Slots[VisibleActorsPtr[SortedIndex].ActorIndex].TileY,
                    (uint8_t)(Slots[VisibleActorsPtr[SortedIndex].ActorIndex].SkipOcclusionAndTileCleanup == 0), 5, 2,
                    1);
        }
    }
}
#endif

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
    GroundFrames[TerrainSlopeTableOffsets[SpriteOrActorIndex] + GetRotatedSlopeKind(TileX, TileY)].FirstSprite
#define COVER_KIND TileRenderDefinitionsPtr[Cover.Kind]
#define COVER_PATTERN BuildingSpritePositions[Cover.Pattern]
#define COVER_TILE_X CoverOffsets[MapFacing][CoverIndex].X
#define COVER_TILE_Y CoverOffsets[MapFacing][CoverIndex].Y
#define COVER_COLUMN CoverOffsets[MapFacing][CoverIndex].Column
#define COVER_ROW CoverOffsets[MapFacing][CoverIndex].Row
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
    switch (MapFacing) {
        case 0:
            Cover.Left = (ProjectedTileColumn << 6) + ((COVER_COLUMN + (ProjectedTileRow & 1)) << 5);
            Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
            Cover.Left = Cover.Left + Cover.OffsetX + (int)(ViewportParityBias << 5);
            break;
        case 2:
            Cover.Left = (ProjectedTileColumn << 6) + ((COVER_COLUMN - (ProjectedTileRow & 1)) << 5);
            Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
            Cover.Left = Cover.Left + Cover.OffsetX - (int)(ViewportParityBias << 5);
            break;
        case 3:
            Cover.Left = (ProjectedTileColumn << 6) + ((COVER_COLUMN - (ProjectedTileRow & 1)) << 5);
            Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
            Cover.Left = Cover.Left + Cover.OffsetX;
            Cover.BaseY = (ViewportParityBias << 4) + Cover.BaseY;
            break;
        case 1:
            Cover.Left = (ProjectedTileColumn << 6) + ((COVER_COLUMN + (1 - (ProjectedTileRow & 1))) << 5);
            Cover.BaseY = (COVER_ROW + ProjectedTileRow) << 4;
            Cover.Left = Cover.Left + Cover.OffsetX;
            Cover.BaseY = ((1 - ViewportParityBias) << 4) + Cover.BaseY;
            break;
    }
}
/* SpriteOrActorIndex is a terrain kind (source 0), a road or river image (1 and 3) or an actor (2 and 4) */
void DrawSceneSprite(uint16_t SpriteOrActorIndex, int TileX, int TileY, uint8_t DrawTerrainOcclusion,
                     uint16_t UnusedSpriteWord, uint8_t SpriteSourceMode, uint8_t FirstOcclusionIndex)
{
    int CoverIndex, Unused, CellX, CellY;
    uint16_t SourceDC;
    uint8_t Frame;
    uint8_t Temp[256];
    (void)Unused;
    CellX = TileX;
    CellY = TileY;
    CacheBitmapCanvasHandles();
    MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->Hauptbild));
    switch (MapFacing) {
        case 0:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_X - VIEW_Y);
            ProjectedTileRow = VIEW_Y + VIEW_X;
            break;
        case 2:
            ProjectedTileColumn = 10 - HALVED_COLUMN(VIEW_X - VIEW_Y);
            ProjectedTileRow = 26 - (VIEW_Y + VIEW_X);
            break;
        case 3:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_X + VIEW_Y);
            ProjectedTileRow = VIEW_X - VIEW_Y;
            ProjectedTileColumn = 13 - ProjectedTileColumn;
            break;
        case 1:
            ProjectedTileColumn = HALVED_COLUMN(VIEW_X + VIEW_Y);
            ProjectedTileRow = VIEW_X - VIEW_Y;
            ProjectedTileRow = 19 - ProjectedTileRow;
            break;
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
            ProjectedSlopeKind = GetRotatedSlopeKind(CellX, CellY);
            ElevationPixelOffset = GetMaxCellHeight(CellX, CellY) * 9;
            break;
        default:
            ProjectedCornerHeight = GetViewCornerHeightOrZero(CellX, CellY);
            ProjectedSlopeKind = GetRotatedSlopeKind(CellX, CellY);
            ElevationPixelOffset = (ProjectedCornerHeight - 1) * 9 + TerrainSlopeHeights[ProjectedSlopeKind];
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
                    SpriteOrActorIndex =
                        GROUND_SPRITE +
                        ReadBoundedTileVisualVariant(TileX, TileY) /
                            TileRenderDefinitionsPtr[ReadBoundedStructureTileKind(TileX, TileY)].FramePeriod;
                else
                    SpriteOrActorIndex = GROUND_SPRITE + ReadBoundedTileVisualVariant(TileX, TileY);
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(GroundSprites[SpriteDescriptorIndex]);
                SourceDC = GroundAtlasDC;
                break;
            case 1:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(RoadSprites[SpriteDescriptorIndex]);
                SourceDC = GroundAtlasDC;
                break;
            case 2:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(ACTOR_METRICS);
                ACTOR.UnusedSlotFlag = 0;
                SourceDC = BitmapCanvasDCs[ACTOR_METRICS.SheetIndex];
                break;
            case 3:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(RiverSprites[SpriteDescriptorIndex]);
                SourceDC = GroundAtlasDC;
                break;
            case 4:
                SpriteDescriptorIndex = SpriteOrActorIndex;
                USE_SPRITE(ACTOR_METRICS);
                SourceDC = BitmapCanvasDCs[ACTOR_METRICS.SheetIndex];
                break;
        }
        BitBlt(MainMapCanvasHandle, SpriteScratchScreenX, SpriteScratchScreenY, SpriteScratchClipWidth,
               SpriteScratchClipHeight, SourceDC, SpriteScratchMaskX, SpriteScratchMaskY, SRCAND);
        BitBlt(MainMapCanvasHandle, SpriteScratchScreenX, SpriteScratchScreenY, SpriteScratchClipWidth,
               SpriteScratchClipHeight, SourceDC, SpriteScratchSourceX, SpriteScratchSourceY, SRCINVERT);
        if (DrawTerrainOcclusion == 1) {
            if (ACTOR.Kind != 59)
                for (CoverIndex = 0; CoverIndex <= 2; CoverIndex++) {
                    CellX = COVER_TILE_X + TileX;
                    CellY = COVER_TILE_Y + TileY;
                    if (CellX > 0 && CellX < LAST_MAP_TILE && CellY > 0 && CellY < LAST_MAP_TILE) {
                        Cover.Kind = ReadBoundedStructureTileKind(CellX, CellY);
                        if (Cover.Kind < 254) {
                            Frame = RotateTileKindAndFrame(&Cover.Kind, ReadBoundedTileVisualVariant(CellX, CellY));
                            Cover.Pattern = COVER_KIND.FirstObjectIndex + Frame % COVER_KIND.FramePeriod;
                            if (ReadBoundedTerrainSlopeKind(CellX, CellY) != FLAT_SLOPE && COVER_PATTERN.Behind == 1) {
                                Cover.TerrainHeight = GetMaxCellHeight(CellX, CellY);
                                Cover.Height = CoverSlope.Height;
                                Cover.MaskX = CoverSlope.MaskX;
                                Cover.MaskY = CoverSlope.MaskY;
                                Cover.SourceX = CoverSlope.SourceX;
                                Cover.SourceY = CoverSlope.SourceY;
                                Cover.Width = CoverSlope.Width;
                                Cover.OffsetX = CoverSlope.OffsetX;
                                PlaceCover(CoverIndex);
                                Cover.Elevation = (Cover.TerrainHeight - 1) * 9 + CoverSlope.Lift;
                                Cover.Top = Cover.BaseY - Cover.Elevation - 25;
                                if ((int)SpriteScratchClipHeight + SpriteScratchScreenY > Cover.Top &&
                                    SPRITE_RIGHT > Cover.Left && Cover.Left + Cover.Width > SpriteScratchScreenX) {
                                    if (Cover.Left > SpriteScratchScreenX)
                                        Cover.Width = (int)SpriteScratchClipWidth - (Cover.Left - SpriteScratchScreenX);
                                    else if (Cover.Left + Cover.Width < SPRITE_RIGHT) {
                                        Cover.Width = Cover.Width + Cover.Left - SpriteScratchScreenX;
                                        CUT_COVER_LEFT;
                                        Cover.Left = SpriteScratchScreenX;
                                    } else {
                                        CUT_COVER_LEFT;
                                        Cover.Width = SpriteScratchClipWidth;
                                        Cover.Left = SpriteScratchScreenX;
                                    }
                                    if (Cover.Top > SpriteScratchScreenY) {
                                        Cover.Height =
                                            (int)SpriteScratchClipHeight - (Cover.Top - SpriteScratchScreenY);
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
                }
            for (CoverIndex = FirstOcclusionIndex; CoverIndex <= 29; CoverIndex++) {
                CellX = COVER_TILE_X + TileX;
                CellY = COVER_TILE_Y + TileY;
                if (CellX > 0 && CellX < LAST_MAP_TILE && CellY > 0 && CellY < LAST_MAP_TILE) {
                    Cover.Kind = ReadBoundedStructureTileKind(CellX, CellY);
                    if (Cover.Kind < 254) {
                        Frame = RotateTileKindAndFrame(&Cover.Kind, ReadBoundedTileVisualVariant(CellX, CellY));
                        Cover.Pattern = COVER_KIND.FirstObjectIndex + Frame % COVER_KIND.FramePeriod;
                        if (COVER_PATTERN.Occlusion != 1 &&
                            !(ACTOR.Kind >= FIRST_ROAD_ACTOR && ACTOR.Kind <= LAST_ROAD_ACTOR &&
                              COVER_PATTERN.Occlusion == 2)) {
                            Cover.TerrainHeight = GetMaxCellHeight(CellX, CellY);
                            Cover.Sheet = COVER_KIND.ObjectSheetIndex;
                            Cover.Height = COVER_PATTERN.Height;
                            Cover.MaskX = COVER_PATTERN.AndX;
                            Cover.MaskY = COVER_PATTERN.AndY;
                            Cover.SourceX = COVER_PATTERN.XorX;
                            Cover.SourceY = COVER_PATTERN.XorY;
                            Cover.Width = COVER_PATTERN.Width;
                            Cover.OffsetX = COVER_PATTERN.ShiftX;
                            PlaceCover(CoverIndex);
                            Cover.Elevation = (Cover.TerrainHeight - 1) * 9 + COVER_PATTERN.Lift;
                            Cover.Top = Cover.BaseY - Cover.Elevation - 25;
                            if ((int)SpriteScratchClipHeight + SpriteScratchScreenY > Cover.Top &&
                                SPRITE_RIGHT > Cover.Left && Cover.Left + Cover.Width > SpriteScratchScreenX) {
                                if (Cover.Left > SpriteScratchScreenX) {
                                    if (Cover.Left + Cover.Width < SPRITE_RIGHT) {
                                        /* all of it is within the sprite */
                                    } else {
                                        Cover.Width = (int)SpriteScratchClipWidth - (Cover.Left - SpriteScratchScreenX);
                                    }
                                } else if (Cover.Left + Cover.Width < SPRITE_RIGHT) {
                                    Cover.Width = Cover.Width + Cover.Left - SpriteScratchScreenX;
                                    CUT_COVER_LEFT;
                                    Cover.Left = SpriteScratchScreenX;
                                } else {
                                    CUT_COVER_LEFT;
                                    Cover.Width = SpriteScratchClipWidth;
                                    Cover.Left = SpriteScratchScreenX;
                                }
                                if (Cover.Top > SpriteScratchScreenY) {
                                    if (Cover.Top + Cover.Height < SPRITE_BOTTOM) {
                                        /* all of it is within the sprite */
                                    } else {
                                        Cover.Height =
                                            (int)SpriteScratchClipHeight - (Cover.Top - SpriteScratchScreenY);
                                    }
                                } else if (Cover.Top + Cover.Height < SPRITE_BOTTOM) {
                                    Cover.Height = Cover.Height + Cover.Top - SpriteScratchScreenY;
                                    CUT_COVER_TOP;
                                    Cover.Top = SpriteScratchScreenY;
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
            }
        }
    } else
        DrawBitmapText(MainScreenFormPtr->Hauptbild, 1, SpriteScratchScreenX, SpriteScratchScreenY, 100, 0, 0,
                       (FormatScaledInteger(Temp, ACTOR.KindSpecificValue),
                        PStrCat(Temp, CODE_LITERAL(0x3A17)), /* ' ' */
                        PStrCat(Temp, CurrencyTextPtr), Temp));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114ae2 */
/* Kinds 17..22 occupy their tile's state map entry; any other kind conflicts with an actor of its kind there. */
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
            for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Limit; ActorIndex++) {
                if (Slots[ActorIndex].Kind == Kind && Slots[ActorIndex].TileX == TileX &&
                    Slots[ActorIndex].TileY == TileY)
                    Result = 1;
            }
            break;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114b93 */
uint8_t HasAnyActorAtTile(uint16_t TileY, uint16_t TileX)
{
    uint8_t Result;
    int ActorIndex, Limit;
    Result = 0;
    Limit = ActorSlotHighWater;
    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Limit; ActorIndex++) {
        if (Slots[ActorIndex].Kind != 0 && Slots[ActorIndex].TileX == TileX && Slots[ActorIndex].TileY == TileY)
            Result = 1;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114bfa */
uint8_t GetRotatedSlopeKind(uint16_t TileX, uint16_t TileY)
{
    return SlopeRotationTablePtr[MapFacing][ReadBoundedTerrainSlopeKind(TileX, TileY)];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114c27 */
uint8_t GetViewCornerHeightOrZero(uint16_t TileX, uint16_t TileY)
{
    if (IsValidMapPoint(TileX, TileY))
        return GetViewCornerHeight(TileX, TileY);
    return 0;
}
#endif

#ifdef SPLICE
#define FACED_ROAD_FRAME                                                                                               \
    ActorFrames[FacingFrameRows[MapFacing][Slots[ActorIndex].KindSpecificState]]                                       \
               [(uint16_t)Slots[ActorIndex].KindSpecificValue]
/* ADDRESS: MAIN 0x00114c55 */
void UpdateRoadTrafficSpriteOffsets(uint16_t ActorIndex)
{
    int TerrainKind;
    Slots[ActorIndex].SpriteIndex =
        SpriteOffsets[MapFacing][ROAD_FRAME(Slots[ActorIndex].KindSpecificState).Direction] + 155 +
        (Slots[ActorIndex].Kind - 17) * 8;
    ActorSpriteHalfWidth = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2;
    Slots[ActorIndex].PixelOffsetX = FACED_ROAD_FRAME.X - ActorSpriteHalfWidth;
    Slots[ActorIndex].PixelOffsetY = FACED_ROAD_FRAME.Y - SpriteHalfHeight;
    TerrainKind = ReadBoundedTerrainBaseKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY);
    if (TerrainKind == 96 || TerrainKind == 97 || TerrainKind == 99 || TerrainKind == 100) {
        Slots[ActorIndex].PixelOffsetY = Slots[ActorIndex].PixelOffsetY - 9;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00114e18 */
#define NEXT_TILE_X (Slots[ActorIndex].TileX + StepDeltas[Direction].X)
#define NEXT_TILE_Y (Slots[ActorIndex].TileY + StepDeltas[Direction].Y)
uint8_t MatchesActorStepTerrain(uint8_t Direction, uint16_t ActorIndex)
{
    if (ReadBoundedTerrainBaseKind(NEXT_TILE_X, NEXT_TILE_Y) < 10 ||
        (ReadBoundedTerrainBaseKind(NEXT_TILE_X, NEXT_TILE_Y) > 58 &&
         ReadBoundedStructureTileKind(NEXT_TILE_X, NEXT_TILE_Y) != 11 &&
         ReadBoundedStructureTileKind(NEXT_TILE_X, NEXT_TILE_Y) != 52))
        return 0;
    return 1;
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
    Map[Slots[ActorIndex].TileX + CONTROL_DELTAS[Direction].X][Slots[ActorIndex].TileY + CONTROL_DELTAS[Direction].Y]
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011571e */
/* the actor's tile in Map; Delphi loads the column index into DX first */
#define ACTOR_TILE(Map) Map[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY]
#define CLEAR_ACTOR_STATE(Map)                                                                                         \
    if (ACTOR_TILE(Map) == (int)Slots[ActorIndex].KindSpecificState)                                                   \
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
/* ADDRESS: MAIN 0x00115841 */
/* clears the actor's own state from one tile of both layers, then the tile whatever it holds */
#define CLEAR_LAYERS(X, Y)                                                                                             \
    if (PrimaryActorTileStateMap[X][Y] == Slots[ActorIndex].KindSpecificState)                                         \
        PrimaryActorTileStateMap[X][Y] = 0xFF;                                                                         \
    if (SecondaryActorTileStateMap[X][Y] == Slots[ActorIndex].KindSpecificState)                                       \
        SecondaryActorTileStateMap[X][Y] = 0xFF;                                                                       \
    PrimaryActorTileStateMap[X][Y] = 0xFF;                                                                             \
    SecondaryActorTileStateMap[X][Y] = 0xFF
void ClearActorTransitionTileLayers(uint16_t ActorIndex)
{
    switch (ROAD_FRAME(Slots[ActorIndex].KindSpecificState).StepAction) {
        case 10:
            CLEAR_LAYERS(Slots[ActorIndex].TileX + 1, Slots[ActorIndex].TileY);
            break;
        case 11:
            CLEAR_LAYERS(Slots[ActorIndex].TileX - 1, Slots[ActorIndex].TileY);
            break;
        case 12:
            CLEAR_LAYERS(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY - 1);
            break;
        case 13:
            CLEAR_LAYERS(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY + 1);
            break;
        default:
            CLEAR_LAYERS(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00115e73 */
#define PLACE_ACTOR_STATE(Map) ACTOR_TILE(Map) = LOW_BYTE(Slots[ActorIndex].KindSpecificState)
void PlaceActorStateInTileLayer(uint16_t ActorIndex)
{
    if (ACTOR_TILE(PrimaryActorTileStateMap) == 255)
        PLACE_ACTOR_STATE(PrimaryActorTileStateMap);
    else if (ACTOR_TILE(SecondaryActorTileStateMap) == 255)
        PLACE_ACTOR_STATE(SecondaryActorTileStateMap);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00115f3e */
#define NEXT_X (Slots[ActorIndex].TileX + CONTROL_DELTAS[Direction].X)
#define NEXT_Y (Slots[ActorIndex].TileY + CONTROL_DELTAS[Direction].Y)
/* a road's next tile takes the state of the path leading on in direction Step */
#define RESERVE_NEXT_TILE(Map, Step)                                                                                   \
    if (ReadBoundedTerrainBaseKind(NEXT_X, NEXT_Y) >= FIRST_ROAD_TERRAIN) {                                            \
        Map[NEXT_X][NEXT_Y] = NextPathStates[ReadBoundedTerrainBaseKind(NEXT_X, NEXT_Y) - FIRST_ROAD_TERRAIN][Step];   \
    }
#define RESERVE_IN_DIRECTION(Map)                                                                                      \
    switch (Direction) {                                                                                               \
        case 0:                                                                                                        \
            RESERVE_NEXT_TILE(Map, 0);                                                                                 \
            break;                                                                                                     \
        case 1:                                                                                                        \
            RESERVE_NEXT_TILE(Map, 1);                                                                                 \
            break;                                                                                                     \
        case 2:                                                                                                        \
            RESERVE_NEXT_TILE(Map, 2);                                                                                 \
            break;                                                                                                     \
        case 3:                                                                                                        \
            RESERVE_NEXT_TILE(Map, 3);                                                                                 \
            break;                                                                                                     \
    }
#define ACTOR_TILE(Map) Map[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY]
#define HOLDS_ACTOR_STATE(Map) (ACTOR_TILE(Map) == Slots[ActorIndex].KindSpecificState)
/* moves an actor's tile reservation one step on, in the first layer free there */
/* FRAME 2 */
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116769 */
void UpdateActorMotionForTerrain(uint16_t ActorIndex, uint16_t MotionState, uint16_t Direction)
{
    if (MatchesActorStepTerrain(Direction, ActorIndex) == 0) {
        switch (MotionState) {
            case 5:
            case 7:
            case 9:
            case 11:
                if (Random(100) < 60) {
                    ClearActorTileLayers(ActorIndex);
                    Slots[ActorIndex].KindSpecificState = MotionState;
                    PlaceActorStateInTileLayer(ActorIndex);
                }
                break;
            default:
                ClearActorTileLayers(ActorIndex);
                Slots[ActorIndex].KindSpecificState = MotionState;
                PlaceActorStateInTileLayer(ActorIndex);
                break;
        }
    } else if ((PrimaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] == 0xFF &&
                SecondaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] ==
                    (int)Slots[ActorIndex].KindSpecificState) ||
               (SecondaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] == 0xFF &&
                PrimaryActorTileStateMap[Slots[ActorIndex].TileX][Slots[ActorIndex].TileY] ==
                    (int)Slots[ActorIndex].KindSpecificState)) {
        if (Random(100) < 50) {
            ClearActorTileLayers(ActorIndex);
            Slots[ActorIndex].KindSpecificState = MotionState;
            PlaceActorStateInTileLayer(ActorIndex);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001168f1 */
void PlayActorSoundWithRemovalChance(uint16_t ActorIndex)
{
    if (Random(100) == 1)
        RemoveActorSlot(ActorIndex);
    switch (Slots[ActorIndex].Kind) {
        case 21:
        case 22:
            switch (Random(3)) {
                case 0:
                    PlaySoundEffect(2);
                    break;
                case 1:
                    PlaySoundEffect(15);
                    break;
                case 2:
                    PlaySoundEffect(44);
                    break;
            }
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116975 */
void ClearTileActorsAndSpawnDemolition(int TileY, int TileX)
{
    uint16_t SlotIndex;
    TPoint Origin;
    int CellY, CellX, OffsetX, OffsetY, LastOffsetX, LastOffsetY;
    for (SlotIndex = 36; SlotIndex <= 1600; SlotIndex++) {
        if (Slots[SlotIndex].TileX == TileX && Slots[SlotIndex].TileY == TileY)
            RemoveActorSlot(SlotIndex);
    }
    if (ReadBoundedStructureTileKind(TileX, TileY) < 0xFF && ReadBoundedStructureTileKind(TileX, TileY) != 12) {
        NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Origin);
        PreviewKindStorage = ReadBoundedStructureTileKind(Origin.X, Origin.Y);
        LastOffsetX = Footprints[PreviewKindStorage].Width - 1;
        for (OffsetX = 0; OffsetX <= LastOffsetX; OffsetX++) {
            LastOffsetY = Footprints[PreviewKindStorage].Height - 1;
            for (OffsetY = 0; OffsetY <= LastOffsetY; OffsetY++) {
                CellX = Origin.X + OffsetX;
                CellY = Origin.Y + OffsetY;
                SpawnActorAtPosition(MAKE_LONG(CellX, CellY), 37);
                PrimaryActorTileStateMap[CellX][CellY] = 0xFF;
                SecondaryActorTileStateMap[CellX][CellY] = 0xFF;
                for (SlotIndex = 36; SlotIndex <= 1600; SlotIndex++) {
                    if (Slots[SlotIndex].TileX == Origin.X + OffsetX && Slots[SlotIndex].TileY == Origin.Y + OffsetY) {
                        switch (Slots[SlotIndex].Kind) {
                            case 7:
                            case 10:
                            case 8:
                            case 11:
                            case 9:
                            case 12:
                                if (Slots[SlotIndex].SkipOcclusionAndTileCleanup == 0) {
                                    Slots[SlotIndex].Kind = 0;
                                    PrimaryActorTileStateMap[Slots[SlotIndex].TileX][Slots[SlotIndex].TileY] = 0xFF;
                                    SecondaryActorTileStateMap[Slots[SlotIndex].TileX][Slots[SlotIndex].TileY] = 0xFF;
                                }
                                break;
                            case 25:
                            case 37:
                            case 1:

                                break;
                            default:
                                Slots[SlotIndex].Kind = 0;
                                break;
                        }
                    }
                }
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116bac */
void RemoveConstructionSiteActorsInFootprint(int TileY, int TileX, uint8_t TileKind)
{
    uint16_t SlotIndex;
    for (SlotIndex = ACTOR_SLOT_HIGH_WATER_START; SlotIndex <= 1400; SlotIndex++) {
        if ((int)Slots[SlotIndex].TileX >= TileX &&
            ((int)Slots[SlotIndex].TileX < Footprints[TileKind].Width + TileX) &&
            (int)Slots[SlotIndex].TileY >= TileY &&
            ((int)Slots[SlotIndex].TileY < Footprints[TileKind].Height + TileY) &&
            Slots[SlotIndex].Kind == CONSTRUCTION_SITE_ACTOR)
            RemoveActorSlot(SlotIndex);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116c5a */
void ClearToolPreviewActorSlots(uint16_t UnusedFirst, uint16_t UnusedSecond)
{
    uint16_t SlotIndex;
    for (SlotIndex = 0; SlotIndex <= 35; SlotIndex++) {
        ToolPreviewSlots[SlotIndex].Kind = 0;
    }
    ToolPreviewActorCount = 0;
    PreviewKindStorage = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116c8b */
void ClearToolPreviewActors(void)
{
    uint16_t SlotIndex;
    for (SlotIndex = 0; SlotIndex <= 35; SlotIndex++) {
        ToolPreviewSlots[SlotIndex].Kind = 0;
    }
    ToolPreviewActorCount = 0;
    PreviewKindStorage = 0;
}
#endif
#ifdef SPLICE
/* ADDRESS: MAIN 0x00116cba */
#define FACED_SPRITE(FirstSprite)                                                                                      \
    (SpriteOffsets[MapFacing][CompactActorFrames[Slots[ActorIndex].KindSpecificSelector]                               \
                                                [(uint16_t)Slots[ActorIndex].KindSpecificValue]                        \
                                                    .Direction] +                                                      \
     (FirstSprite))
#define FACED_FRAME                                                                                                    \
    CompactActorFrames[SpriteOffsets[MapFacing][Slots[ActorIndex].KindSpecificSelector]]                               \
                      [(uint16_t)Slots[ActorIndex].KindSpecificValue]
void UpdateHarborActorSpriteOffsets(uint16_t ActorIndex)
{
    switch (Slots[ActorIndex].Kind) {
        case 34:
            Slots[ActorIndex].SpriteIndex = FACED_SPRITE(307);
            break;
        case 35:
            Slots[ActorIndex].SpriteIndex = FACED_SPRITE(307) + 8;
            break;
        case 36:
            Slots[ActorIndex].SpriteIndex = FACED_SPRITE(307) + 16;
            break;
    }
    ActorSpriteHalfWidth = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2;
    Slots[ActorIndex].PixelOffsetX = FACED_FRAME.X - ActorSpriteHalfWidth;
    Slots[ActorIndex].PixelOffsetY = FACED_FRAME.Y - SpriteHalfHeight;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00116ee7 */
void UpdateSurfChampionshipSpriteOffsets(uint16_t ActorIndex)
{
    switch (Slots[ActorIndex].Kind) {
        case 32:
            Slots[ActorIndex].SpriteIndex = FACED_SPRITE(291);
            break;
        case 33:
            Slots[ActorIndex].SpriteIndex = FACED_SPRITE(291) + 8;
            break;
    }
    Slots[ActorIndex].PixelOffsetX = FACED_FRAME.X - (int)(ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2);
    Slots[ActorIndex].PixelOffsetY =
        FACED_FRAME.Y - (int)(ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001170ab */
/* the sprite FirstSprite further than a frame's heading as the view shows it, and one of a later phase */
#define HEADED_SPRITE(Frame, FirstSprite) (SpriteOffsets[MapFacing][(Frame).Direction] + (FirstSprite))
#define LATER_PHASE(Sprite, Offset) (UNFOLDED(Sprite) + (Offset))
#define SHOW_PLANE(Frame)                                                                                              \
    Slots[ActorIndex].SpriteIndex = HEADED_SPRITE(Frame, 107);                                                         \
    Slots[ActorIndex + 100].SpriteIndex = HEADED_SPRITE(Frame, 131)
#define SHOW_LATER_PLANE(Frame, Offset)                                                                                \
    Slots[ActorIndex].SpriteIndex = LATER_PHASE(HEADED_SPRITE(Frame, 107), Offset);                                    \
    Slots[ActorIndex + 100].SpriteIndex = LATER_PHASE(HEADED_SPRITE(Frame, 131), Offset)
#define FLIGHT_FRAME                                                                                                   \
    CoordinateFrames[Slots[ActorIndex].KindSpecificState][(uint16_t)Slots[ActorIndex].KindSpecificValue]
void NEAR UpdatePlaneAndShadowSprites(uint16_t ActorIndex)
{
    switch (Slots[ActorIndex].KindSpecificSelector) {
        case 27:
            switch (Slots[ActorIndex].Kind) {
                case 7:
                    SHOW_PLANE(CoordinateFrames[10][0]);
                    break;
                case 8:
                    SHOW_LATER_PLANE(CoordinateFrames[10][0], 8);
                    break;
                case 9:
                    SHOW_LATER_PLANE(CoordinateFrames[10][0], 16);
                    break;
            }
            break;
        case 35:
            switch (Slots[ActorIndex].Kind) {
                case 7:
                    SHOW_PLANE(CoordinateFrames[13][0]);
                    break;
                case 8:
                    SHOW_LATER_PLANE(CoordinateFrames[13][0], 8);
                    break;
                case 9:
                    SHOW_LATER_PLANE(CoordinateFrames[13][0], 16);
                    break;
            }
            break;
        default:
            switch (Slots[ActorIndex].Kind) {
                case 7:
                    SHOW_PLANE(FLIGHT_FRAME);
                    break;
                case 8:
                    SHOW_LATER_PLANE(FLIGHT_FRAME, 8);
                    break;
                case 9:
                    SHOW_LATER_PLANE(FLIGHT_FRAME, 16);
                    break;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001175de */
#define VIEWED_FRAME                                                                                                   \
    CoordinateFrames[MotionRows[MapFacing][Slots[ActorIndex].KindSpecificSelector]]                                    \
                    [(uint16_t)Slots[ActorIndex].KindSpecificValue]
/* KindSpecificTailWord is the height above the ground */
#define FLYING_OFFSET_Y                                                                                                \
    (VIEWED_FRAME.Y - (int)Slots[ActorIndex].KindSpecificTailWord - 5 +                                                \
     GetMaxCellHeight(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) - SpriteHalfHeight)
void UpdateHelicopterSpritesAndOffsets(uint16_t ActorIndex)
{
    Slots[ActorIndex].SpriteIndex =
        (int32_t)FACED_SPRITE(408) +
        ((Slots[ActorIndex].KindSpecificValue + (int32_t)(int)Slots[ActorIndex].KindSpecificTailWord) & 1) * 8;
    ActorSpriteHalfWidth = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[Slots[ActorIndex].SpriteIndex].Height / 2;
    Slots[ActorIndex].PixelOffsetX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    if (Slots[ActorIndex].KindSpecificFirstWord == 1) { /* both arms are the same in the original too */
        Slots[ActorIndex].PixelOffsetY = FLYING_OFFSET_Y;
    } else {
        Slots[ActorIndex].PixelOffsetY = FLYING_OFFSET_Y;
    }
    Slots[ActorIndex + 100].SpriteIndex = LATER_PHASE(FACED_SPRITE(408), 16);
    Slots[ActorIndex + 100].PixelOffsetX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    Slots[ActorIndex + 100].PixelOffsetY = VIEWED_FRAME.Y - SpriteHalfHeight + 5;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00117a14 */
#define PLACE_ACTOR_AT_VIEW_CORNER(Corner)                                                                             \
    NormalizeMapPoint(POINT_BITS(Slots[ActorIndex].TileX), &Origin);                                                   \
    Slots[ActorIndex].TileX = FacingOffsets[MapFacing][Corner].X + Origin.X;                                           \
    Slots[ActorIndex].TileY = FacingOffsets[MapFacing][Corner].Y + Origin.Y
#define PLACE_ACTOR_BY_STRUCTURE(Table, First)                                                                         \
    NormalizeMapPoint(POINT_BITS(Slots[ActorIndex].TileX), &Origin);                                                   \
    RotatedX =                                                                                                         \
        Table[MapFacing][ReadBoundedStructureTileKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) - First].X +   \
        Origin.X;                                                                                                      \
    RotatedY =                                                                                                         \
        Table[MapFacing][ReadBoundedStructureTileKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) - First].Y +   \
        Origin.Y;                                                                                                      \
    Slots[ActorIndex].TileX = RotatedX;                                                                                \
    Slots[ActorIndex].TileY = RotatedY
#define SHOW_FACING_SPRITE                                                                                             \
    Slots[ActorIndex].SpriteIndex =                                                                                    \
        (FACING_SPRITE_BASE(Slots[ActorIndex].Kind) + (int)Slots[ActorIndex].KindSpecificState)
void NEAR RefreshActorsForViewRotation(void)
{
    uint16_t ActorIndex;
    TPoint Origin;
    int RotatedY, RotatedX;
    for (ActorIndex = 0; ActorIndex <= 1600; ActorIndex++) {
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
                Slots[ActorIndex].SpriteIndex =
                    (uint16_t)GetRotatedSlopeKind(Slots[ActorIndex].TileX, Slots[ActorIndex].TileY) + 380;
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
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00117ee3 */
void HideFilteredActorKinds(void)
{
    int ActorIndex, Limit;
    Limit = ActorSlotHighWater;
    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Limit; ActorIndex++) {
        switch (Slots[ActorIndex].Kind) {
            case 6: /* in the order the game compares them */
            case 42:
            case 70:
            case 1:
            case 25:
            case 37:
            case 43:
            case 44:
            case 45:
                break;
            default:
                Slots[ActorIndex].Visible = 0;
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00117f4a */
void ShowFilteredActorKinds(void)
{
    int ActorIndex, Limit;
    Limit = ActorSlotHighWater;
    for (ActorIndex = ACTOR_SLOT_HIGH_WATER_START; ActorIndex <= Limit; ActorIndex++) {
        switch (Slots[ActorIndex].Kind) {
            case 6: /* in the order the game compares them */
            case 42:
            case 70:
            case 1:
            case 25:
            case 37:
            case 43:
            case 44:
            case 45:
                break;
            default:
                Slots[ActorIndex].Visible = 1;
                break;
        }
    }
}
#endif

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x001180a7 */
#define NEXT_NUMBER(Temp, Digits) (int)StrToInt((SysCopy(Temp, DataLine, 1, Digits), Temp))
#define DROP_NUMBER(Digits) SysDelete(DataLine, 1, Digits)
void NEAR LoadAnimationDataTables(void)
{
    int RowIndex;
    int8_t WordIndex, FrameByte;
    int EntryIndex;
    TText AnimationFile;
    uint8_t DataLine[256];
    union { /* the frame loop keeps its last index above its own buffer */
        struct {
            uint8_t Unused[2], Temp[256];
        } Row;
        struct {
            uint8_t Temp[256];
            int LastFrame;
        } Frame;
    } S;
    AssignText(AnimationFile, (PStrLoad(S.Row.Temp, GameDataDirectory), PStrCat(S.Row.Temp, CODE_LITERAL(0x8066)),
                               S.Row.Temp)); /* animdat1.dat */
    ResetText(AnimationFile);
    for (RowIndex = 0; RowIndex <= 682; RowIndex++) {
        READ_LINE_OR_HALT(AnimationFile, DataLine);
        for (WordIndex = 0; WordIndex <= 10; WordIndex++) {
            ((int (*)[11])ActorSpriteMetrics)[RowIndex][WordIndex] = NEXT_NUMBER(S.Row.Temp, 5);
            DROP_NUMBER(5);
        }
    }
    CloseText(AnimationFile);
    for (RowIndex = 0; RowIndex <= 39; RowIndex++) {
        for (EntryIndex = 0; EntryIndex <= 46; EntryIndex++) {
            for (FrameByte = 0; FrameByte <= 3; FrameByte++) {
                ((uint8_t (*)[47][4])ActorFrames)[RowIndex][EntryIndex][FrameByte] = 0;
            }
        }
    }
    AssignText(AnimationFile, (PStrLoad(S.Row.Temp, GameDataDirectory), PStrCat(S.Row.Temp, CODE_LITERAL(0x8073)),
                               S.Row.Temp)); /* animdat2.dat */
    ResetText(AnimationFile);
    for (RowIndex = 0; RowIndex <= 39; RowIndex++) {
        EntryIndex = 0;
        do {
            READ_LINE_OR_HALT(AnimationFile, DataLine);
            for (FrameByte = 0; FrameByte <= 3; FrameByte++) {
                _SI = NEXT_NUMBER(S.Row.Temp, 5);
                ((uint8_t (*)[47][4])ActorFrames)[RowIndex][EntryIndex][FrameByte] = (uint8_t)_SI;
                DROP_NUMBER(5);
            }
            EntryIndex++;
        } while (ActorFrames[RowIndex][EntryIndex - 1].StepAction != 255);
    }
    CloseText(AnimationFile);
    AssignText(AnimationFile, (PStrLoad(S.Row.Temp, GameDataDirectory), PStrCat(S.Row.Temp, CODE_LITERAL(0x8080)),
                               S.Row.Temp)); /* neintrag.dat */
    ResetText(AnimationFile);
    for (RowIndex = 0; RowIndex <= 100; RowIndex++) {
        READ_LINE_OR_HALT(AnimationFile, DataLine);
        for (EntryIndex = 0; EntryIndex <= 3; EntryIndex++) {
            NextPathStates[RowIndex][EntryIndex] = (uint8_t)NEXT_NUMBER(S.Row.Temp, 3);
            DROP_NUMBER(3);
        }
    }
    CloseText(AnimationFile);
    AssignText(AnimationFile, (PStrLoad(S.Row.Temp, GameDataDirectory), PStrCat(S.Row.Temp, CODE_LITERAL(0x808D)),
                               S.Row.Temp)); /* animdat3.dat */
    ResetText(AnimationFile);
    for (RowIndex = 0; RowIndex <= 15; RowIndex++) {
        S.Frame.LastFrame = CoordinateFrameRanges[RowIndex].LastFrame;
        for (EntryIndex = 0; EntryIndex <= S.Frame.LastFrame; EntryIndex++) {
            READ_LINE_OR_HALT(AnimationFile, DataLine);
            CoordinateFrames[RowIndex][EntryIndex].X = NEXT_NUMBER(S.Frame.Temp, 5);
            DROP_NUMBER(5);
            CoordinateFrames[RowIndex][EntryIndex].Y = NEXT_NUMBER(S.Frame.Temp, 5);
            DROP_NUMBER(5);
            CoordinateFrames[RowIndex][EntryIndex].Direction = NEXT_NUMBER(S.Frame.Temp, 5);
            DROP_NUMBER(5);
        }
    }
    CloseText(AnimationFile);
    AssignText(AnimationFile, (PStrLoad(S.Row.Temp, GameDataDirectory), PStrCat(S.Row.Temp, CODE_LITERAL(0x809A)),
                               S.Row.Temp)); /* animdat4.dat */
    ResetText(AnimationFile);
    for (RowIndex = 0; RowIndex <= 7; RowIndex++) {
        for (EntryIndex = 0; EntryIndex <= 15; EntryIndex++) {
            READ_LINE_OR_HALT(AnimationFile, DataLine);
            CompactActorFrames[RowIndex][EntryIndex].X = NEXT_NUMBER(S.Row.Temp, 5);
            DROP_NUMBER(5);
            CompactActorFrames[RowIndex][EntryIndex].Y = NEXT_NUMBER(S.Row.Temp, 5);
            DROP_NUMBER(5);
            CompactActorFrames[RowIndex][EntryIndex].Direction = NEXT_NUMBER(S.Row.Temp, 5);
            DROP_NUMBER(5);
        }
    }
    CloseText(AnimationFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0011868c */
#define LAST_ACTOR_SLOT 1600
#define LAST_RESERVED_ACTOR_SLOT 35
void InitializeAnimationSubsystem(void)
{
    int Index, GridRow;
    *(void *NEAR *)&VisibleActorsPtr = GetMem(0x258C);
    *(void *NEAR *)&Slots = GetMem(0xFA28);
    *(void *NEAR *)&ActorSpriteMetricsTablePtr = GetMem(0x3AB2);
    *(void *NEAR *)&ActorFrameTable = GetMem(0x1D60);
    *(void *NEAR *)&PrimaryActorTileStateMap = GetMem(0xF619);
    *(void *NEAR *)&SecondaryActorTileStateMap = GetMem(0xF619);
    *(void *NEAR *)&TerrainTransitionsPtr = GetMem(0x194);
    *(void *NEAR *)&ActorCoordinateFrameTablePtr = GetMem(0xBA0);
    *(void *NEAR *)&CompactActorFrameTablePtr = GetMem(0x300);
    for (Index = 0; Index <= 250; Index++) {
        for (GridRow = 0; GridRow <= 250; GridRow++) {
            PrimaryActorTileStateMap[Index][GridRow] = 255;
            SecondaryActorTileStateMap[Index][GridRow] = 255;
        }
    }
    for (Index = 1; Index <= LAST_ACTOR_SLOT; Index++) {
        Slots[Index].TileX = 0;
        Slots[Index].TileY = 0;
        Slots[Index].PixelOffsetX = 0;
        Slots[Index].PixelOffsetY = 0;
        Slots[Index].KindSpecificSelector = 0;
        Slots[Index].SpriteIndex = 0;
        Slots[Index].ScreenLeft = 0;
        Slots[Index].ScreenTop = 0;
        Slots[Index].ScreenWidth = 0;
        Slots[Index].ScreenHeight = 0;
        Slots[Index].Visible = 0;
        Slots[Index].Kind = 0;
        Slots[Index].KindSpecificState = 0;
        Slots[Index].KindSpecificValue = 100;
    }
    for (Index = 1; Index <= LAST_RESERVED_ACTOR_SLOT; Index++) {
        Slots[Index].Kind = 6;
    }
    for (Index = 0; Index <= LAST_ACTOR_SLOT; Index++) {
        Slots[Index].UnusedSlotFlag = 1;
        Slots[Index].SkipOcclusionAndTileCleanup = 0;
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
    FreeMem(Slots, 0xFA28);
    FreeMem(ActorSpriteMetricsTablePtr, 0x3AB2);
    FreeMem(ActorFrameTable, 0x1D60);
    FreeMem(PrimaryActorTileStateMap, 0xF619);
    FreeMem(SecondaryActorTileStateMap, 0xF619);
    FreeMem(TerrainTransitionsPtr, 0x194);
    FreeMem(ActorCoordinateFrameTablePtr, 0xBA0);
    FreeMem(VisibleActorsPtr, 0x258C);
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
