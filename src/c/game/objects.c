/* OBJEKT.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/animation.h"
#include "game/map_queries.h"
#include "game/sound.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130002 */
/* a harbor tile, 88 to 107, at (TileX, TileY) */
#define IS_HARBOR(TileX, TileY)                                                                                        \
    (ReadBoundedStructureTileKind(TileX, TileY) >= 88 && ReadBoundedStructureTileKind(TileX, TileY) <= 107)
uint16_t NEAR ResolveAdjacentHarborHeading(uint16_t ActorIndex)
{
    const TObjectSlotView *With; /* with Slots^[ActorIndex] */
    With = &Slots[ActorIndex];
    if (IS_HARBOR(With->TileX + 1, With->TileY))
        return 2;
    else if (IS_HARBOR(With->TileX - 1, With->TileY))
        return 2;
    else if (IS_HARBOR(With->TileX, With->TileY - 1))
        return 0;
    else if (IS_HARBOR(With->TileX, With->TileY + 1))
        return 0;

    RemoveActorSlot(ActorIndex);
}
#undef IS_HARBOR
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001300ef */
/* The steps from Position to a map corner; the Y part is formed first. */
#define CORNER_DISTANCE(Corner)                                                                                        \
    (__abs__((int)LOW_WORD(Position) - (int)MapCorners[Corner].X) +                                                    \
     __abs__((int)HIGH_WORD(Position) - (int)MapCorners[Corner].Y))
int32_t GetNearestMapCorner(int32_t Position)
{
    int CornerIndex;
    int CornerDistances[4];
    int BestDistance, BestCorner;
    BestDistance = 5000;
    CornerDistances[0] = CORNER_DISTANCE(0);
    CornerDistances[1] = CORNER_DISTANCE(1);
    CornerDistances[2] = CORNER_DISTANCE(2);
    CornerDistances[3] = CORNER_DISTANCE(3);
    for (CornerIndex = 0; CornerIndex <= 3; CornerIndex++) {
        if (CornerDistances[CornerIndex] < BestDistance) {
            BestDistance = CornerDistances[CornerIndex];
            BestCorner = CornerIndex;
        }
    }
    return POINT_BITS(MapCorners[BestCorner]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001301c0 */
uint8_t IsActorNavigationTileClear(uint16_t TileY, uint16_t TileX, uint16_t UnusedActorIndex)
{
    if (ReadBoundedTerrainBaseKind(TileX, TileY) == 2 && ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 &&
        ReadBoundedActorTileState(0, TileY, TileX) == 255 && ReadBoundedStructureTileKind(TileX, TileY) == 255)
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130217 */
uint8_t NEAR IsActorDirectionBlocked(int Direction, uint16_t ActorIndex)
{
    int NextTileY, NextTileX;
    if (Direction >= 0 && Direction <= 7) {
        NextTileX = (int)Slots[ActorIndex].TileX + MotionDeltas[Direction].X;
        NextTileY = (int)Slots[ActorIndex].TileY + MotionDeltas[Direction].Y;
        if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) == 2 && /* water */
            ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) == 16 &&
            ReadBoundedStructureTileKind(NextTileX, NextTileY) == 255 &&
            ReadBoundedActorTileState(0, NextTileY, NextTileX) == 255)
            return 0;
        return 1;
    }

    RemoveActorSlot(ActorIndex);
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001302c3 */
uint8_t NEAR IsActorDirectionTerrainBlocked(int Direction, uint16_t ActorIndex)
{
    int NextTileY, NextTileX;
    if (Direction >= 0 && Direction <= 7) {
        NextTileX = (int)Slots[ActorIndex].TileX + MotionDeltas[Direction].X;
        NextTileY = (int)Slots[ActorIndex].TileY + MotionDeltas[Direction].Y;
        if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) == 2 && /* water */
            ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) == 16 &&
            ReadBoundedStructureTileKind(NextTileX, NextTileY) == 255)
            return 0;
        return 1;
    }

    RemoveActorSlot(ActorIndex);
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130357 */
uint8_t NEAR CanActorStepToClearTile(uint16_t Direction, uint16_t ActorIndex)
{
    int NextTileY, NextTileX;
    NextTileX = (int)Slots[ActorIndex].TileX + MotionDeltas[Direction].X;
    NextTileY = (int)Slots[ActorIndex].TileY + MotionDeltas[Direction].Y;
    if (IsActorNavigationTileClear(NextTileY, NextTileX, ActorIndex))
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001303b3 */
void ChooseRandomActorTargetOrRemove(int SearchWidth, uint16_t ActorIndex, int LastAttempt)
{
    int AttemptIndex, TargetY, TargetX, Last;
    Last = LastAttempt;
    for (AttemptIndex = 0; AttemptIndex <= Last; AttemptIndex++) {
        TargetX = (int32_t)(int)Slots[ActorIndex].TileX + (int32_t)Random(SearchWidth) - (SearchWidth - 1) / 2;
        TargetY = (int32_t)(int)Slots[ActorIndex].TileY + (int32_t)Random(SearchWidth) - (SearchWidth - 1) / 2;
        if (IsActorNavigationTileClear(TargetY, TargetX, ActorIndex)) {
            AttemptIndex = LastAttempt;
            Slots[ActorIndex].KindSpecificFirstWord = TargetX;
            Slots[ActorIndex].KindSpecificSecondWord = TargetY;
        } else if (AttemptIndex == LastAttempt)
            RemoveActorSlot(ActorIndex);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130497 */
/* FRAME 4 */
int NEAR AdjustOctantDirectionOnce(int Direction)
{
    int Result;
    if (Direction > 7)
        Result = Direction - 8;
    else if (Direction < 0)
        Result = Direction + 8;
    else
        Result = Direction;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001304ca */
uint8_t NEAR IsOutsideInnerMapBounds(int UnusedActorIndex, int TileX, int TileY)
{
    if (TileX > 0 && TileX < 250 && TileY > 0 && TileY < 250)
        return 0;
    return 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001304f9 */
/* A heading near the actor's own: its octant plus an entry of the row of random turns. */
#define TURNED_HEADING                                                                                                 \
    AdjustOctantDirectionOnce(Slots[ActorIndex].KindSpecificSelector + DetourTurns[RandomRow][ChoiceIndex])
#define IS_BLOCKED(Tile)                                                                                               \
    (ReadBoundedTerrainBaseKind((Tile).X, (Tile).Y) != WATER_TERRAIN ||                                                \
     ReadBoundedTerrainSlopeKind((Tile).X, (Tile).Y) != 16 || IsOutsideInnerMapBounds(ActorIndex, (Tile).X, (Tile).Y))
void NEAR ChooseActorDetourOrRemove(uint16_t ActorIndex)
{
    uint16_t ProbeIndex, ChoiceIndex;
    TPoint ProbeTile;
    int Direction;
    uint8_t Clear, Found;
    uint16_t RandomRow;
    Found = 0;
    RandomRow = Random(8);
    for (ChoiceIndex = 0; ChoiceIndex <= 5; ChoiceIndex++) {
        Clear = 1;
        Direction = TURNED_HEADING;
        for (ProbeIndex = 0; ProbeIndex <= 9; ProbeIndex++) {
            ProbeTile.X = Slots[ActorIndex].TileX + (uint16_t)MotionDeltas[Direction].X * ProbeIndex;
            ProbeTile.Y = Slots[ActorIndex].TileY + (uint16_t)MotionDeltas[Direction].Y * ProbeIndex;
            if (IS_BLOCKED(ProbeTile)) {
                Clear = 0;
                break;
            }
        }
        if (Clear != 0) {
            Slots[ActorIndex].KindSpecificTailWord = 9;
            Slots[ActorIndex].KindSpecificSelector = TURNED_HEADING;
            Found = 1;
            break;
        }
    }
    RandomRow = Random(8);
    if (Found == 0) {
        for (ChoiceIndex = 0; ChoiceIndex <= 5; ChoiceIndex++) {
            POINT_BITS(ProbeTile) = POINT_BITS(Slots[ActorIndex].TileX);
            Clear = 1;
            Direction = TURNED_HEADING;
            for (ProbeIndex = 0; ProbeIndex <= 4;
                 ProbeIndex++) { /* the tile never moves: the actor's own is tested five times */
                if (IS_BLOCKED(ProbeTile)) {
                    Clear = 0;
                    break;
                }
            }
            if (Clear != 0) {
                Slots[ActorIndex].KindSpecificTailWord = 4;
                Slots[ActorIndex].KindSpecificSelector = TURNED_HEADING;
                Found = 1;
                break;
            }
        }
        if (Found == 0)
            RemoveActorSlot(ActorIndex);
    }
    if (Random(50) == 1)
        RemoveActorSlot(ActorIndex);
}
#undef TURNED_HEADING
#undef IS_BLOCKED
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130745 */
#define SET_PIXEL_OFFSET(X, Y) (Slots[ActorIndex].PixelOffsetX = (X), Slots[ActorIndex].PixelOffsetY = (Y))
void UpdateActorNegativeYOffsets(uint16_t ActorIndex)
{
    switch (MapFacing) {
        case 0:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(8, 9);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(16, 5);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(24, 1);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(0, 14);
                    break;
            }
            break;
        case 2:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(16, 5);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(8, 9);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(0, 14);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(24, 1);
                    break;
            }
            break;
        case 1:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(20, 9);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(12, 4);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(4, 1);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(28, 14);
                    break;
            }
            break;
        case 3:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(12, 4);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(20, 9);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(28, 14);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(4, 1);
                    break;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130a14 */
void UpdateActorNegativeXOffsets(uint16_t ActorIndex)
{
    switch (MapFacing) {
        case 3:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(8, 9);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(16, 5);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(24, 1);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(0, 14);
                    break;
            }
            break;
        case 1:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(16, 5);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(8, 9);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(0, 14);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(24, 1);
                    break;
            }
            break;
        case 0:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(20, 9);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(12, 4);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(4, 1);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(28, 14);
                    break;
            }
            break;
        case 2:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 3:
                    SET_PIXEL_OFFSET(12, 4);
                    break;
                case 2:
                    SET_PIXEL_OFFSET(20, 9);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(28, 14);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(4, 1);
                    break;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130ce3 */
void UpdateActorTwoStepNegativeYOffsets(uint16_t ActorIndex)
{
    switch (MapFacing) {
        case 3:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 0:
                    SET_PIXEL_OFFSET(10, 2);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(25, 11);
                    break;
            }
            break;
        case 1:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 1:
                    SET_PIXEL_OFFSET(10, 2);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(25, 11);
                    break;
            }
            break;
        case 0:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 1:
                    SET_PIXEL_OFFSET(22, 2);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(7, 11);
                    break;
            }
            break;
        case 2:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 0:
                    SET_PIXEL_OFFSET(22, 2);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(7, 11);
                    break;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130e6d */
void UpdateActorTwoStepNegativeXOffsets(uint16_t ActorIndex)
{
    switch (MapFacing) {
        case 3:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 1:
                    SET_PIXEL_OFFSET(23, 3);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(8, 12);
                    break;
            }
            break;
        case 1:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 0:
                    SET_PIXEL_OFFSET(23, 3);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(8, 12);
                    break;
            }
            break;
        case 0:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 1:
                    SET_PIXEL_OFFSET(11, 3);
                    break;
                case 0:
                    SET_PIXEL_OFFSET(26, 12);
                    break;
            }
            break;
        case 2:
            switch (Slots[ActorIndex].KindSpecificSecondWord) {
                case 0:
                    SET_PIXEL_OFFSET(11, 3);
                    break;
                case 1:
                    SET_PIXEL_OFFSET(26, 12);
                    break;
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0013109f */
#define SLOT Slots[ActorIndex]
#define SHADOW Slots[ActorIndex + 100] /* a flying actor's shadow */
#define MOTION SLOT.KindSpecificSelector
#define MOTION_DELTA MotionDeltas[MOTION]
#define ACTOR_TILE PrimaryActorTileStateMap[SLOT.TileX][SLOT.TileY]
#define TILE_EMPTY 255
#define NEXT_FRAME SLOT.KindSpecificState++
#define ENDED ((int32_t)(int)SLOT.KindSpecificState >= SLOT.KindSpecificValue)
#define SHOW_SPRITE(Sprite) SLOT.SpriteIndex = (Sprite)
#define SHOW_CYCLED_SPRITE(Frame, First)                                                                               \
    _AX = (Frame);                                                                                                     \
    SLOT.SpriteIndex = ActorSpriteCycle[(int)(_AX += (First))] + 24
/* the frame, one step on for each tile to the south or east */
#define STAGGERED_FRAME ((int)SLOT.KindSpecificState + (int)SLOT.TileX + (int)SLOT.TileY)
/* one tile on in the actor's direction */
#define MOVE_ON                                                                                                        \
    SLOT.TileX = SLOT.TileX + MOTION_DELTA.X;                                                                          \
    SLOT.TileY = SLOT.TileY + MOTION_DELTA.Y
#define MOVE_ON_WATER                                                                                                  \
    SLOT.KindSpecificValue++;                                                                                          \
    if (SLOT.KindSpecificValue > 15) {                                                                                 \
        SLOT.KindSpecificValue = 0;                                                                                    \
        ACTOR_TILE = TILE_EMPTY;                                                                                       \
        MOVE_ON;                                                                                                       \
        ACTOR_TILE = SLOT.Kind;                                                                                        \
    }
/* the middle of a tile, where an actor may turn */
#define IS_CENTERED(Frames)                                                                                            \
    (Frames[MOTION][(uint16_t)SLOT.KindSpecificValue].X == 31 &&                                                       \
     Frames[MOTION][(uint16_t)SLOT.KindSpecificValue].Y == 15)
#define FIND_ROUTE                                                                                                     \
    ActorRouteMask = 0;                                                                                                \
    if ((int)SLOT.TileX > (int)SLOT.KindSpecificFirstWord)                                                             \
        ActorRouteMask = ActorRouteMask + 1;                                                                           \
    if ((int)SLOT.TileX < (int)SLOT.KindSpecificFirstWord)                                                             \
        ActorRouteMask = ActorRouteMask + 2;                                                                           \
    if ((int)SLOT.TileY > (int)SLOT.KindSpecificSecondWord)                                                            \
        ActorRouteMask = ActorRouteMask + 4;                                                                           \
    if ((int)SLOT.TileY < (int)SLOT.KindSpecificSecondWord)                                                            \
    ActorRouteMask = ActorRouteMask + 8
#define TARGET_REACHED (RouteMotions[ActorRouteMask] == 255)
#define TURN_TO_TARGET                                                                                                 \
    MOTION = RouteMotions[ActorRouteMask];                                                                             \
    SLOT.KindSpecificValue = MotionStartFrames[MOTION]
#define IS_AT(X, Y) (RIGHT_FIRST(_DX, (int)SLOT.TileX, ==, X) && RIGHT_FIRST(_DX, (int)SLOT.TileY, ==, Y))
#define NEXT_X ((int)SLOT.TileX + MOTION_DELTA.X)
#define NEXT_Y ((int)SLOT.TileY + MOTION_DELTA.Y)
#define RESTART_WALK                                                                                                   \
    if (SLOT.KindSpecificFirstWord == 0)                                                                               \
        RemoveActorSlot(ActorIndex);                                                                                   \
    SLOT.KindSpecificState = 1
#define SHOW_WALKER(Kind) SHOW_SPRITE(FacingSpriteBases[MapFacing][(Kind) - 53] + (int)SLOT.KindSpecificState)
/* a surfer: from target to target, a new one when it cannot go on */
static void AdvanceSurfer(uint16_t ActorIndex)
{
    MOVE_ON_WATER;
    if (IS_CENTERED(CompactActorFrames)) {
        FIND_ROUTE;
        if (TARGET_REACHED)
            ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
        else {
            TURN_TO_TARGET;
        }
        if (CanActorStepToClearTile(MOTION, ActorIndex) == 0) {
            ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
            FIND_ROUTE;
            if (TARGET_REACHED)
                ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
            else {
                TURN_TO_TARGET;
            }
            if (CanActorStepToClearTile(MOTION, ActorIndex) == 0)
                RemoveActorSlot(ActorIndex);
        }
    }
    UpdateSurfChampionshipSpriteOffsets(ActorIndex);
}
#define SHOW_SHIP                                                                                                      \
    switch (SLOT.Kind) {                                                                                               \
        case 34 ... 36:                                                                                                \
            UpdateHarborActorSpriteOffsets(ActorIndex);                                                                \
    }
/* a ship: to the harbor, a stop there while KindSpecificState counts down, and back; KindSpecificTailWord counts the
   tiles of a detour */
static void AdvanceShip(uint16_t ActorIndex)
{
    if (SLOT.KindSpecificState == 0) {
        MOVE_ON_WATER;
        if (IS_CENTERED(CompactActorFrames)) {
            if (SLOT.KindSpecificTailWord == 0) {
                FIND_ROUTE;
                if (TARGET_REACHED) {
                    if (IS_AT(SLOT.KindSpecificFirstWord, SLOT.KindSpecificSecondWord)) {
                        POINT_BITS(SLOT.KindSpecificFirstWord) = POINT_BITS(SLOT.OriginTileX);
                        SLOT.KindSpecificState = 100;
                        MOTION = ResolveAdjacentHarborHeading(ActorIndex);
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                            PlaySoundEffect(35);
                    }
                    if (IS_AT(SLOT.OriginTileX, SLOT.OriginTileY))
                        RemoveActorSlot(ActorIndex);
                } else {
                    TURN_TO_TARGET;
                }
                if (IsActorDirectionBlocked(MOTION, ActorIndex) == 1)
                    ChooseActorDetourOrRemove(ActorIndex);
            } else if (IsActorDirectionTerrainBlocked(MOTION, ActorIndex) == 1)
                RemoveActorSlot(ActorIndex);
            else if (NEXT_X > 0 && NEXT_X < LAST_MAP_TILE && NEXT_Y > 0 && NEXT_Y < LAST_MAP_TILE) {
                ACTOR_TILE = TILE_EMPTY;
                _SI = SLOT.Kind;
                _CX = NEXT_Y;
                PrimaryActorTileStateMap[NEXT_X][_CX] = _SI;
                SLOT.KindSpecificTailWord--;
            } else
                RemoveActorSlot(ActorIndex);
        }
    } else {
        SLOT.KindSpecificState--;
        SHOW_SHIP;
    }
    SHOW_SHIP;
}
/* One step of an actor: KindSpecificState counts its frames, up to KindSpecificValue. */
/* FRAME 6 */
void AdvanceActorSlotState(uint16_t ActorIndex)
{
    TPoint Probe;
    if (ActorProcessingOptionBytes[1] != 0)
        switch (SLOT.Kind) {
            case TENNIS_ACTOR:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_CYCLED_SPRITE(STAGGERED_FRAME % 10, 0);
                }
                break;
            case WHALE_ACTOR:
                NEXT_FRAME;
                if (ENDED) {
                    RemoveActorSlot(ActorIndex);
                    SpawnedWhaleCount--;
                    ACTOR_TILE = TILE_EMPTY;
                } else {
                    SHOW_CYCLED_SPRITE((int)SLOT.KindSpecificState % 28, 22);
                    if ((int)SLOT.KindSpecificState % 28 == 0) {
                        Probe.X = SLOT.TileX + WhaleSteps[MapFacing].X;
                        Probe.Y = SLOT.TileY + WhaleSteps[MapFacing].Y;
                        if (Probe.X > 0 && Probe.X < LAST_MAP_TILE && Probe.Y > 0 && Probe.Y < LAST_MAP_TILE) {
                            if (ReadBoundedTerrainBaseKind(Probe.X, Probe.Y) == WATER_TERRAIN &&
                                ReadBoundedTerrainSlopeKind(Probe.X, Probe.Y) == FLAT_SLOPE &&
                                ReadBoundedActorTileState(0, Probe.Y, Probe.X) == TILE_EMPTY) {
                                if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                                    PlaySoundEffect(1);
                                ACTOR_TILE = TILE_EMPTY;
                                SLOT.TileY = Probe.Y;
                                SLOT.TileX = Probe.X;
                                ACTOR_TILE = WHALE_ACTOR;
                            } else {
                                SpawnedWhaleCount--;
                                RemoveActorSlot(ActorIndex);
                                ACTOR_TILE = TILE_EMPTY;
                            }
                        } else {
                            SpawnedWhaleCount--;
                            RemoveActorSlot(ActorIndex);
                            ACTOR_TILE = TILE_EMPTY;
                        }
                    }
                }
                break;
            case 26:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 227);
                    if (SLOT.KindSpecificState == 7) {
                        SLOT.PixelOffsetX = -11;
                        SLOT.PixelOffsetY = -13;
                    }
                }
                break;
            case 27:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 239);
                }
                break;
            case SHARK_ACTOR:
                NEXT_FRAME;
                if (ENDED) {
                    RemoveActorSlot(ActorIndex);
                    SpawnedSharkCount--;
                    ACTOR_TILE = TILE_EMPTY;
                } else {
                    SHOW_CYCLED_SPRITE(STAGGERED_FRAME % 12, 10);
                }
                break;
            case 28:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 259);
                }
                break;
            case 29:
                if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) && SLOT.KindSpecificState == 0)
                    PlaySoundEffect(7);
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 267);
                }
                break;
            case 30:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 275);
                }
                break;
            case 31:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 283);
                }
                break;
            case CONSTRUCTION_SITE_ACTOR:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 339);
                }
                break;
            case 39:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 359);
                }
                break;
            case 40:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 8 + 364);
                }
                break;
            case 41:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 372);
                }
                break;
            case 32:
            case 33:
                AdvanceSurfer(ActorIndex);
                break;
            case 34:
            case 35:
            case 36:
                AdvanceShip(ActorIndex);
                break;
            case HELICOPTER_ACTOR:
                switch (SLOT.KindSpecificFirstWord) {
                    case 3: /* on the ground */
                        SLOT.KindSpecificState--;
                        if (SLOT.KindSpecificState == 0)
                            SLOT.KindSpecificFirstWord = 0;
                        break;
                    case 4: /* back */
                        SLOT.KindSpecificState--;
                        if (SLOT.KindSpecificState == 0) {
                            RemoveActorSlot(ActorIndex);
                            ACTOR_TILE = TILE_EMPTY;
                        }
                        break;
                    case 0: /* rising; KindSpecificTailWord is the altitude */
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                            PlaySoundEffect(29);
                        if ((int)SLOT.KindSpecificTailWord < 220)
                            SLOT.KindSpecificTailWord = SLOT.KindSpecificTailWord + 3;
                        else {
                            SLOT.KindSpecificFirstWord = 2;
                            SLOT.KindSpecificSecondWord = 8;
                            SLOT.OriginTileY = 0;
                            SLOT.KindSpecificState = Random(5) + 3;
                            SLOT.OriginTileX = SLOT.KindSpecificState;
                        }
                        break;
                    case 1: /* landing */
                        if ((int)SLOT.KindSpecificTailWord > 0) {
                            SLOT.KindSpecificTailWord = SLOT.KindSpecificTailWord - 3;
                            if ((int)SLOT.KindSpecificTailWord <= 0) {
                                SLOT.KindSpecificTailWord = 0;
                                SLOT.KindSpecificFirstWord = 4;
                                SLOT.KindSpecificState = 20;
                            }
                        }
                        break;
                    case 2: /* a circuit of KindSpecificSecondWord more legs, OriginTileX tiles each */
                        SLOT.KindSpecificValue++;
                        if (SLOT.KindSpecificValue > (int32_t)CoordinateFrameRanges[MOTION].LastFrame) {
                            SLOT.KindSpecificValue = 0;
                            MOVE_ON;
                            SHADOW.TileX = SLOT.TileX;
                            SHADOW.TileY = SLOT.TileY;
                        }
                        if (IS_CENTERED(CoordinateFrames)) {
                            SLOT.OriginTileY++;
                            if ((int)SLOT.OriginTileY == (int)SLOT.OriginTileX) {
                                SLOT.OriginTileY = 0;
                                MOTION = AdjustOctantDirectionOnce(MOTION + 1);
                                SLOT.KindSpecificSecondWord--;
                                if (SLOT.KindSpecificSecondWord == 0)
                                    SLOT.KindSpecificFirstWord = 1;
                            }
                            SLOT.KindSpecificValue = CoordinateFrameRanges[MOTION].InitialFrame;
                        }
                        break;
                }
                UpdateHelicopterSpritesAndOffsets(ActorIndex);
                break;
            case 48:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 432);
                }
                break;
            case 49:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 438);
                }
                break;
            case 50:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 447);
                }
                break;
            case 51:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 454);
                }
                break;
            case 52:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 461);
                    if (SLOT.KindSpecificState == 6) {
                        SLOT.PixelOffsetX = 8;
                        SLOT.PixelOffsetY = 3;
                    }
                }
                break;
            case 53:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.KindSpecificSecondWord--;
                    UpdateActorNegativeYOffsets(ActorIndex);
                    if (SLOT.KindSpecificSecondWord == 0) {
                        SLOT.TileY--;
                        SLOT.KindSpecificFirstWord--;
                        SLOT.KindSpecificSecondWord = 4;
                    }
                    RESTART_WALK;
                }
                SHOW_WALKER(53);
                break;
            case 54:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.KindSpecificSecondWord--;
                    UpdateActorNegativeXOffsets(ActorIndex);
                    if (SLOT.KindSpecificSecondWord == 0) {
                        SLOT.TileX--;
                        SLOT.KindSpecificFirstWord--;
                        SLOT.KindSpecificSecondWord = 4;
                    }
                    RESTART_WALK;
                }
                SHOW_WALKER(54);
                break;
            case 55:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.KindSpecificSecondWord--;
                    UpdateActorTwoStepNegativeYOffsets(ActorIndex);
                    if (SLOT.KindSpecificSecondWord == 0) {
                        SLOT.TileY--;
                        SLOT.KindSpecificFirstWord--;
                        SLOT.KindSpecificSecondWord = 2;
                    }
                    RESTART_WALK;
                }
                SHOW_WALKER(55);
                break;
            case 56:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.KindSpecificSecondWord--;
                    UpdateActorTwoStepNegativeXOffsets(ActorIndex);
                    if (SLOT.KindSpecificSecondWord == 0) {
                        SLOT.TileX--;
                        SLOT.KindSpecificFirstWord--;
                        SLOT.KindSpecificSecondWord = 2;
                    }
                    RESTART_WALK;
                }
                SHOW_WALKER(56);
                break;
            case 57:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.TileY--;
                    SLOT.KindSpecificFirstWord--;
                    RESTART_WALK;
                }
                SHOW_WALKER(57);
                break;
            case 58:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.TileX--;
                    SLOT.KindSpecificFirstWord--;
                    RESTART_WALK;
                }
                SHOW_WALKER(58);
                break;
            case 59:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 2 + 502);
                }
                break;
            case 60:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 504);
                }
                break;
            case 61:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 514);
                }
                break;
            case 62:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 524);
                }
                break;
            case 63:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 533);
                }
                break;
            case 64:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 543);
                }
                break;
            case 65:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 553);
                }
                break;
            case 66:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 563);
                }
                break;
            case 67:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 573);
                }
                break;
            case 68:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 583);
                }
                break;
            case 69:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 593);
                }
                break;
            case 71:
                NEXT_FRAME;
                if (SLOT.KindSpecificState == 9)
                    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                        PlaySoundEffect(41);
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 603);
                }
                break;
            case 72:
                NEXT_FRAME;
                if (SLOT.KindSpecificState == 9)
                    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                        PlaySoundEffect(41);
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 613);
                }
                break;
            case 73:
                NEXT_FRAME;
                if (SLOT.KindSpecificState == 9)
                    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                        PlaySoundEffect(41);
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 623);
                }
                break;
            case 74:
                NEXT_FRAME;
                if (SLOT.KindSpecificState == 9)
                    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                        PlaySoundEffect(41);
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 633);
                }
                break;
            case 75:
                NEXT_FRAME;
                if (SLOT.KindSpecificState == 9)
                    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                        PlaySoundEffect(41);
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 643);
                }
                break;
            case 76:
                NEXT_FRAME;
                if (SLOT.KindSpecificState == 9)
                    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                        PlaySoundEffect(41);
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 653);
                }
                break;
            case 77:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 663);
                }
                break;
            case 78:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 673);
                }
                break;
            case 79:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 663);
                }
                break;
            case 80:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState % 10 + 663);
                }
                break;
        }
    switch (SLOT.Kind) {
        case 42:
            NEXT_FRAME;
            if (ENDED)
                RemoveActorSlot(ActorIndex);
            break;
        case 70:
            NEXT_FRAME;
            if (ENDED)
                RemoveActorSlot(ActorIndex);
            break;
        case EXPLOSION_ACTOR:
            NEXT_FRAME;
            if (ENDED)
                RemoveActorSlot(ActorIndex);
            else {
                SHOW_SPRITE(SLOT.KindSpecificState + 219);
            }
            break;
        case DEMOLITION_ACTOR:
            NEXT_FRAME;
            if (ENDED)
                RemoveActorSlot(ActorIndex);
            else {
                SHOW_SPRITE(SLOT.KindSpecificState + 331);
            }
            break;
        case 1:
            SLOT.PixelOffsetY--;
            if (SLOT.PixelOffsetY == 0)
                RemoveActorSlot(ActorIndex);
            break;
        case 43:
        case 44:
        case 45:
            NEXT_FRAME;
            if (ENDED)
                SLOT.KindSpecificState = 0;
            SHOW_SPRITE((SLOT.Kind - 43) * 3 + 399 + (int)SLOT.KindSpecificState / 10);
            break;
    }
}
#endif
