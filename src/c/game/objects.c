/* OBJEKT.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/animation.h"
#include "game/map_queries.h"
#include "game/sound.h"

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00130002 */
/* a harbor tile, 88 to 107, at (TileX, TileY) */
#define IS_HARBOR(TileX, TileY)                                                                                        \
    (ReadBoundedStructureTileKind(TileX, TileY) >= 88 && ReadBoundedStructureTileKind(TileX, TileY) <= 107)
/* FRAME 6 */
uint16_t NEAR ResolveAdjacentHarborHeading(uint16_t ActorIndex)
{
    uint16_t Result;
    const TObjectSlotView *With; /* with Slots^[ActorIndex] */
    With = &Slots[ActorIndex];
    if (IS_HARBOR(With->TileX + 1, With->TileY))
        Result = 2;
    else if (IS_HARBOR(With->TileX - 1, With->TileY))
        Result = 2;
    else if (IS_HARBOR(With->TileX, With->TileY - 1))
        Result = 0;
    else if (IS_HARBOR(With->TileX, With->TileY + 1))
        Result = 0;
    else
        RemoveActorSlot(ActorIndex);
    return Result;
}
#undef IS_HARBOR
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001300ef */
/* The steps from Position to a map corner; the Y part is formed first. */
#define CORNER_DISTANCE(Corner)                                                                                        \
    RIGHT_FIRST(_CX, __abs__((int)LOW_WORD(Position) - (int)MapCorners[Corner][0]), +,                                 \
                __abs__((int)HIGH_WORD(Position) - (int)MapCorners[Corner][1]))
/* FRAME 18 */
int32_t GetNearestMapCorner(int32_t Position)
{
    int32_t Result;
    int CornerIndex;
    int CornerDistances[4];
    int BestDistance, BestCorner;
    BestDistance = 5000;
    CornerDistances[0] = CORNER_DISTANCE(0);
    CornerDistances[1] = CORNER_DISTANCE(1);
    CornerDistances[2] = CORNER_DISTANCE(2);
    CornerDistances[3] = CORNER_DISTANCE(3);
    for (CornerIndex = 0;; CornerIndex++) {
        if (CornerDistances[CornerIndex] < BestDistance) {
            BestDistance = CornerDistances[CornerIndex];
            BestCorner = CornerIndex;
        }
        if (CornerIndex == 3)
            break;
    }
    Result = ((int32_t NEAR *)MapCorners)[BestCorner];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001301c0 */
/* FRAME 2 */
uint8_t IsActorNavigationTileClear(uint16_t TileY, uint16_t TileX, uint16_t UnusedActorIndex)
{
    uint8_t Result;
    if (ReadBoundedTerrainBaseKind(TileX, TileY) == 2 && ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 &&
        ReadBoundedActorTileState(0, TileY, TileX) == 255 && ReadBoundedStructureTileKind(TileX, TileY) == 255)
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130217 */
/* FRAME 6 */
uint8_t NEAR IsActorDirectionBlocked(int Direction, uint16_t ActorIndex)
{
    uint8_t Result;
    int NextTileY, NextTileX;
    if (Direction >= 0 && Direction <= 7) {
        NextTileX = (int)Slots[ActorIndex].TileX + MotionDeltas[Direction].X;
        NextTileY = (int)Slots[ActorIndex].TileY + MotionDeltas[Direction].Y;
        if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) == 2 && /* water */
            ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) == 16 &&
            ReadBoundedStructureTileKind(NextTileX, NextTileY) == 255 &&
            ReadBoundedActorTileState(0, NextTileY, NextTileX) == 255)
            Result = 0;
        else
            Result = 1;
    } else {
        RemoveActorSlot(ActorIndex);
        Result = 0;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001302c3 */
/* FRAME 6 */
uint8_t NEAR IsActorDirectionTerrainBlocked(int Direction, uint16_t ActorIndex)
{
    uint8_t Result;
    int NextTileY, NextTileX;
    if (Direction >= 0 && Direction <= 7) {
        NextTileX = (int)Slots[ActorIndex].TileX + MotionDeltas[Direction].X;
        NextTileY = (int)Slots[ActorIndex].TileY + MotionDeltas[Direction].Y;
        if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) == 2 && /* water */
            ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) == 16 &&
            ReadBoundedStructureTileKind(NextTileX, NextTileY) == 255)
            Result = 0;
        else
            Result = 1;
    } else {
        RemoveActorSlot(ActorIndex);
        Result = 0;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130357 */
/* FRAME 6 */
uint8_t NEAR CanActorStepToClearTile(uint16_t Direction, uint16_t ActorIndex)
{
    uint8_t Result;
    int NextTileY, NextTileX;
    NextTileX = (int)Slots[ActorIndex].TileX + MotionDeltas[Direction].X;
    NextTileY = (int)Slots[ActorIndex].TileY + MotionDeltas[Direction].Y;
    if (IsActorNavigationTileClear(NextTileY, NextTileX, ActorIndex))
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001303b3 */
/* FRAME 8 */
void ChooseRandomActorTargetOrRemove(int SearchWidth, uint16_t ActorIndex, int LastAttempt)
{
    int AttemptIndex, TargetY, TargetX, Last;
    Last = LastAttempt;
    AttemptIndex = 0;
    if (AttemptIndex > Last)
        return;
    for (;; AttemptIndex++) {
        TargetX = LONG_DIFFERENCE((SearchWidth - 1) / 2,
                                  LONG_SUM((int32_t)Random(SearchWidth), (int32_t)(int)Slots[ActorIndex].TileX));
        TargetY = LONG_DIFFERENCE((SearchWidth - 1) / 2,
                                  LONG_SUM((int32_t)Random(SearchWidth), (int32_t)(int)Slots[ActorIndex].TileY));
        if (IsActorNavigationTileClear(TargetY, TargetX, ActorIndex)) {
            AttemptIndex = LastAttempt;
            Slots[ActorIndex].KindSpecificFirstWord = TargetX;
            Slots[ActorIndex].KindSpecificSecondWord = TargetY;
        } else if (AttemptIndex == LastAttempt)
            RemoveActorSlot(ActorIndex);
        if (AttemptIndex == Last)
            break;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130497 */
/* FRAME 4 */
int NEAR AdjustOctantDirectionOnce(int Direction)
{
    struct {
        int Unused;
        int Result;
    } L; /* Delphi frame: Result [bp-2] */
    if (Direction > 7)
        L.Result = Direction - 8;
    else if (Direction < 0)
        L.Result = Direction + 8;
    else
        L.Result = Direction;
    return L.Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001304ca */
uint8_t NEAR IsOutsideInnerMapBounds(int UnusedActorIndex, int TileX, int TileY)
{
    uint8_t Result;
    if (TileX > 0 && TileX < 250 && TileY > 0 && TileY < 250)
        Result = 0;
    else
        Result = 1;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001304f9 */
/* A heading near the actor's own: its octant plus an entry of the row of random turns. */
#define TURNED_HEADING                                                                                                 \
    AdjustOctantDirectionOnce(                                                                                         \
        RIGHT_FIRST(_DX, Slots[ActorIndex].KindSpecificSelector, +, DetourTurns[L.RandomRow][L.ChoiceIndex]))
#define IS_BLOCKED(Tile)                                                                                               \
    (ReadBoundedTerrainBaseKind((Tile).X, (Tile).Y) != WATER_TERRAIN ||                                                \
     ReadBoundedTerrainSlopeKind((Tile).X, (Tile).Y) != 16 || IsOutsideInnerMapBounds(ActorIndex, (Tile).X, (Tile).Y))
/* FRAME 14 */
void NEAR ChooseActorDetourOrRemove(uint16_t ActorIndex)
{
    struct {
        uint16_t RandomRow;
        uint8_t Found, Clear;
        int Direction;
        TPoint ProbeTile;
        uint16_t ChoiceIndex, ProbeIndex;
    } L;
    L.Found = 0;
    L.RandomRow = Random(8);
    for (L.ChoiceIndex = 0;; L.ChoiceIndex++) {
        L.Clear = 1;
        L.Direction = TURNED_HEADING;
        for (L.ProbeIndex = 0;; L.ProbeIndex++) {
            L.ProbeTile.X =
                WORD_RIGHT_FIRST(_DX, Slots[ActorIndex].TileX, +, (uint16_t)MotionDeltas[L.Direction].X * L.ProbeIndex);
            L.ProbeTile.Y =
                WORD_RIGHT_FIRST(_DX, Slots[ActorIndex].TileY, +, (uint16_t)MotionDeltas[L.Direction].Y * L.ProbeIndex);
            if (IS_BLOCKED(L.ProbeTile)) {
                L.Clear = 0;
                break;
            }
            if (L.ProbeIndex == 9)
                break;
        }
        if (L.Clear != 0) {
            Slots[ActorIndex].KindSpecificTailWord = 9;
            _DX = TURNED_HEADING;
            Slots[ActorIndex].KindSpecificSelector = _DX;
            L.Found = 1;
            break;
        }
        if (L.ChoiceIndex == 5)
            break;
    }
    L.RandomRow = Random(8);
    if (L.Found == 0) {
        for (L.ChoiceIndex = 0;; L.ChoiceIndex++) {
            *(int32_t *)&L.ProbeTile = *(int32_t *)&Slots[ActorIndex].TileX;
            L.Clear = 1;
            L.Direction = TURNED_HEADING;
            for (L.ProbeIndex = 0;; L.ProbeIndex++) { /* the tile never moves: the actor's own is tested five times */
                if (IS_BLOCKED(L.ProbeTile)) {
                    L.Clear = 0;
                    break;
                }
                if (L.ProbeIndex == 4)
                    break;
            }
            if (L.Clear != 0) {
                Slots[ActorIndex].KindSpecificTailWord = 4;
                _DX = TURNED_HEADING;
                Slots[ActorIndex].KindSpecificSelector = _DX;
                L.Found = 1;
                break;
            }
            if (L.ChoiceIndex == 5)
                break;
        }
        if (L.Found == 0)
            RemoveActorSlot(ActorIndex);
    }
    if (Random(50) == 1)
        RemoveActorSlot(ActorIndex);
}
#undef TURNED_HEADING
#undef IS_BLOCKED
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00130745 */
#define SET_PIXEL_OFFSET(X, Y) (Slots[ActorIndex].PixelOffsetX = (X), Slots[ActorIndex].PixelOffsetY = (Y))
void UpdateActorNegativeYOffsets(uint16_t ActorIndex)
{
    _AL = MapFacing;
    if (_AL == 0) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(8, 9);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(16, 5);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(24, 1);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(0, 14);
    } else if (_AL == 2) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(16, 5);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(8, 9);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(0, 14);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(24, 1);
    } else if (_AL == 1) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(20, 9);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(12, 4);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(4, 1);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(28, 14);
    } else if (_AL == 3) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(12, 4);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(20, 9);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(28, 14);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(4, 1);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00130a14 */
void UpdateActorNegativeXOffsets(uint16_t ActorIndex)
{
    _AL = MapFacing;
    if (_AL == 3) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(8, 9);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(16, 5);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(24, 1);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(0, 14);
    } else if (_AL == 1) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(16, 5);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(8, 9);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(0, 14);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(24, 1);
    } else if (_AL == 0) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(20, 9);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(12, 4);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(4, 1);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(28, 14);
    } else if (_AL == 2) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 3)
            SET_PIXEL_OFFSET(12, 4);
        else if (_AX == 2)
            SET_PIXEL_OFFSET(20, 9);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(28, 14);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(4, 1);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00130ce3 */
void UpdateActorTwoStepNegativeYOffsets(uint16_t ActorIndex)
{
    _AL = MapFacing;
    if (_AL == 3) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 0)
            SET_PIXEL_OFFSET(10, 2);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(25, 11);
    } else if (_AL == 1) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 1)
            SET_PIXEL_OFFSET(10, 2);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(25, 11);
    } else if (_AL == 0) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 1)
            SET_PIXEL_OFFSET(22, 2);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(7, 11);
    } else if (_AL == 2) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 0)
            SET_PIXEL_OFFSET(22, 2);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(7, 11);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00130e6d */
void UpdateActorTwoStepNegativeXOffsets(uint16_t ActorIndex)
{
    _AL = MapFacing;
    if (_AL == 3) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 1)
            SET_PIXEL_OFFSET(23, 3);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(8, 12);
    } else if (_AL == 1) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 0)
            SET_PIXEL_OFFSET(23, 3);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(8, 12);
    } else if (_AL == 0) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 1)
            SET_PIXEL_OFFSET(11, 3);
        else if (_AX == 0)
            SET_PIXEL_OFFSET(26, 12);
    } else if (_AL == 2) {
        _AX = Slots[ActorIndex].KindSpecificSecondWord;
        if (_AX == 0)
            SET_PIXEL_OFFSET(11, 3);
        else if (_AX == 1)
            SET_PIXEL_OFFSET(26, 12);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0013109f */
#define SLOT Slots[ActorIndex]
#define SHADOW Slots[(uint16_t)(_AX = ActorIndex + 100)] /* a flying actor's shadow */
#define MOTION SLOT.KindSpecificSelector
#define MOTION_DELTA MotionDeltas[MOTION]
#define ACTOR_TILE MAP_CELL(PrimaryActorTileStateMap, SLOT.TileX, SLOT.TileY)
#define TILE_EMPTY 255
#define NEXT_FRAME SLOT.KindSpecificState++
#define ENDED LONG_AT_LEAST(SLOT.KindSpecificValue, (int32_t)(int)SLOT.KindSpecificState)
#define SHOW_SPRITE(Sprite)                                                                                            \
    _DX = (Sprite);                                                                                                    \
    SLOT.SpriteIndex = _DX
#define SHOW_CYCLED_SPRITE(Frame, First)                                                                               \
    _AX = (Frame);                                                                                                     \
    _DX = ActorSpriteCycle[(int)(_AX += (First))] + 24;                                                                \
    SLOT.SpriteIndex = _DX
/* the frame, one step on for each tile to the south or east */
#define STAGGERED_FRAME (_CX = SLOT.TileY, _DX = SLOT.TileX, (int)SLOT.KindSpecificState + (int)_DX + (int)_CX)
/* one tile on in the actor's direction */
#define MOVE_ON                                                                                                        \
    _DX = RIGHT_FIRST(_DX, SLOT.TileX, +, MOTION_DELTA.X);                                                             \
    SLOT.TileX = _DX;                                                                                                  \
    _DX = RIGHT_FIRST(_DX, SLOT.TileY, +, MOTION_DELTA.Y);                                                             \
    SLOT.TileY = _DX
#define MOVE_ON_WATER                                                                                                  \
    SLOT.KindSpecificValue++;                                                                                          \
    if (SLOT.KindSpecificValue > 15) {                                                                                 \
        SLOT.KindSpecificValue = 0;                                                                                    \
        ACTOR_TILE = TILE_EMPTY;                                                                                       \
        MOVE_ON;                                                                                                       \
        _CL = SLOT.Kind;                                                                                               \
        ACTOR_TILE = _CL;                                                                                              \
    }
/* the middle of a tile, where an actor may turn */
#define IS_CENTERED(Frames)                                                                                            \
    (FAR_CELL(TAnimationFrame, Frames, MOTION, (uint16_t)SLOT.KindSpecificValue, _DX).X == 31 &&                       \
     FAR_CELL(TAnimationFrame, Frames, MOTION, (uint16_t)SLOT.KindSpecificValue, _DX).Y == 15)
#define FIND_ROUTE                                                                                                     \
    ActorRouteMask = 0;                                                                                                \
    if (RIGHT_FIRST(_DX, (int)SLOT.TileX, >, SLOT.KindSpecificFirstWord))                                              \
        ActorRouteMask = ActorRouteMask + 1;                                                                           \
    if (RIGHT_FIRST(_DX, (int)SLOT.TileX, <, SLOT.KindSpecificFirstWord))                                              \
        ActorRouteMask = ActorRouteMask + 2;                                                                           \
    if (RIGHT_FIRST(_DX, (int)SLOT.TileY, >, SLOT.KindSpecificSecondWord))                                             \
        ActorRouteMask = ActorRouteMask + 4;                                                                           \
    if (RIGHT_FIRST(_DX, (int)SLOT.TileY, <, SLOT.KindSpecificSecondWord))                                             \
    ActorRouteMask = ActorRouteMask + 8
#define TARGET_REACHED (RouteMotions[ActorRouteMask] == 255)
#define TURN_TO_TARGET                                                                                                 \
    _DX = RouteMotions[ActorRouteMask];                                                                                \
    MOTION = _DX;                                                                                                      \
    LONG_STORE(MotionStartFrames[MOTION], &SLOT.KindSpecificValue)
#define IS_AT(X, Y) (RIGHT_FIRST(_DX, (int)SLOT.TileX, ==, X) && RIGHT_FIRST(_DX, (int)SLOT.TileY, ==, Y))
#define NEXT_X RIGHT_FIRST(_DX, (int)SLOT.TileX, +, MOTION_DELTA.X)
#define NEXT_Y RIGHT_FIRST(_DX, (int)SLOT.TileY, +, MOTION_DELTA.Y)
#define RESTART_WALK                                                                                                   \
    if (SLOT.KindSpecificFirstWord == 0)                                                                               \
        RemoveActorSlot(ActorIndex);                                                                                   \
    SLOT.KindSpecificState = 1
#define SHOW_WALKER(Kind)                                                                                              \
    SHOW_SPRITE(RIGHT_FIRST(_DX, FacingSpriteBases[MapFacing][(Kind) - 53], +, SLOT.KindSpecificState))
/* a surfer: from target to target, a new one when it cannot go on */
static void AdvanceSurfer(uint16_t ActorIndex)
{
    MOVE_ON_WATER;
    if (IS_CENTERED(CompactActorFrames)) {
        FIND_ROUTE;
        if (TARGET_REACHED) {
            ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
            ARM_ENDS();
        } else {
            TURN_TO_TARGET;
        }
        if (CanActorStepToClearTile(MOTION, ActorIndex) == 0) {
            ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
            FIND_ROUTE;
            if (TARGET_REACHED) {
                ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
                ARM_ENDS();
            } else {
                TURN_TO_TARGET;
            }
            if (CanActorStepToClearTile(MOTION, ActorIndex) == 0)
                RemoveActorSlot(ActorIndex);
        }
    }
    UpdateSurfChampionshipSpriteOffsets(ActorIndex);
}
#define SHOW_SHIP                                                                                                      \
    _AL = SLOT.Kind;                                                                                                   \
    if (_AL >= 34 && _AL <= 36)                                                                                        \
    UpdateHarborActorSpriteOffsets(ActorIndex)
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
                        LONG_STORE(POINT_BITS(SLOT.OriginTileX), &POINT_BITS(SLOT.KindSpecificFirstWord));
                        SLOT.KindSpecificState = 100;
                        _DX = ResolveAdjacentHarborHeading(ActorIndex);
                        MOTION = _DX;
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                            PlaySoundEffect(35);
                    }
                    if (IS_AT(SLOT.OriginTileX, SLOT.OriginTileY))
                        RemoveActorSlot(ActorIndex);
                    ARM_ENDS();
                } else {
                    TURN_TO_TARGET;
                }
                if (IsActorDirectionBlocked(MOTION, ActorIndex) == 1)
                    ChooseActorDetourOrRemove(ActorIndex);
                ARM_ENDS();
            } else if (IsActorDirectionTerrainBlocked(MOTION, ActorIndex) == 1) {
                RemoveActorSlot(ActorIndex);
                ARM_ENDS();
            } else if (UNFOLDED(NEXT_X) > 0 && NEXT_X < LAST_MAP_TILE && UNFOLDED(NEXT_Y) > 0 &&
                       NEXT_Y < LAST_MAP_TILE) {
                ACTOR_TILE = TILE_EMPTY;
                _SI = SLOT.Kind;
                _CX = NEXT_Y;
                PrimaryActorTileStateMap[NEXT_X][_CX] = _SI;
                SLOT.KindSpecificTailWord--;
                ARM_ENDS();
            } else
                RemoveActorSlot(ActorIndex);
        }
        ARM_ENDS();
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
    struct {
        uint16_t Unused;
        TPoint Probe;
    } L;
    if (ActorProcessingOptionBytes[1] != 0)
        switch (SLOT.Kind) {
            case TENNIS_ACTOR:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_CYCLED_SPRITE(STAGGERED_FRAME % 10, 0);
                }
                ARM_ENDS();
                break;
            case WHALE_ACTOR:
                NEXT_FRAME;
                if (ENDED) {
                    RemoveActorSlot(ActorIndex);
                    SpawnedWhaleCount--;
                    ACTOR_TILE = TILE_EMPTY;
                    ARM_ENDS();
                } else {
                    SHOW_CYCLED_SPRITE((int)SLOT.KindSpecificState % 28, 22);
                    if ((int)SLOT.KindSpecificState % 28 == 0) {
                        L.Probe.X = RIGHT_FIRST(_DX, SLOT.TileX, +, WhaleSteps[MapFacing].X);
                        L.Probe.Y = RIGHT_FIRST(_DX, SLOT.TileY, +, WhaleSteps[MapFacing].Y);
                        if (L.Probe.X > 0 && L.Probe.X < LAST_MAP_TILE && L.Probe.Y > 0 && L.Probe.Y < LAST_MAP_TILE) {
                            if (ReadBoundedTerrainBaseKind(L.Probe.X, L.Probe.Y) == WATER_TERRAIN &&
                                ReadBoundedTerrainSlopeKind(L.Probe.X, L.Probe.Y) == FLAT_SLOPE &&
                                ReadBoundedActorTileState(0, L.Probe.Y, L.Probe.X) == TILE_EMPTY) {
                                if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                                    PlaySoundEffect(1);
                                ACTOR_TILE = TILE_EMPTY;
                                _DX = L.Probe.Y;
                                SLOT.TileY = _DX;
                                _DX = L.Probe.X;
                                SLOT.TileX = _DX;
                                ACTOR_TILE = WHALE_ACTOR;
                                ARM_ENDS();
                            } else {
                                SpawnedWhaleCount--;
                                RemoveActorSlot(ActorIndex);
                                ACTOR_TILE = TILE_EMPTY;
                            }
                            ARM_ENDS();
                        } else {
                            SpawnedWhaleCount--;
                            RemoveActorSlot(ActorIndex);
                            ACTOR_TILE = TILE_EMPTY;
                        }
                    }
                }
                ARM_ENDS();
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
                ARM_ENDS();
                break;
            case 27:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 239);
                }
                ARM_ENDS();
                break;
            case SHARK_ACTOR:
                NEXT_FRAME;
                if (ENDED) {
                    RemoveActorSlot(ActorIndex);
                    SpawnedSharkCount--;
                    ACTOR_TILE = TILE_EMPTY;
                    ARM_ENDS();
                } else {
                    SHOW_CYCLED_SPRITE(STAGGERED_FRAME % 12, 10);
                }
                ARM_ENDS();
                break;
            case 28:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 259);
                }
                ARM_ENDS();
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
                ARM_ENDS();
                break;
            case 30:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 275);
                }
                ARM_ENDS();
                break;
            case 31:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 283);
                }
                ARM_ENDS();
                break;
            case CONSTRUCTION_SITE_ACTOR:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 339);
                }
                ARM_ENDS();
                break;
            case 39:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 359);
                }
                ARM_ENDS();
                break;
            case 40:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 8) + 364);
                }
                ARM_ENDS();
                break;
            case 41:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 372);
                }
                ARM_ENDS();
                break;
            case 32:
            case 33:
                AdvanceSurfer(ActorIndex);
                ARM_ENDS();
                break;
            case 34:
            case 35:
            case 36:
                AdvanceShip(ActorIndex);
                ARM_ENDS();
                break;
            case HELICOPTER_ACTOR:
                switch (SLOT.KindSpecificFirstWord) {
                    case 3: /* on the ground */
                        SLOT.KindSpecificState--;
                        if (SLOT.KindSpecificState == 0)
                            SLOT.KindSpecificFirstWord = 0;
                        ARM_ENDS();
                        break;
                    case 4: /* back */
                        SLOT.KindSpecificState--;
                        if (SLOT.KindSpecificState == 0) {
                            RemoveActorSlot(ActorIndex);
                            ACTOR_TILE = TILE_EMPTY;
                        }
                        ARM_ENDS();
                        break;
                    case 0: /* rising; KindSpecificTailWord is the altitude */
                        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)))
                            PlaySoundEffect(29);
                        if ((int)SLOT.KindSpecificTailWord < 220) {
                            _DX = SLOT.KindSpecificTailWord + 3;
                            SLOT.KindSpecificTailWord = _DX;
                            ARM_ENDS();
                        } else {
                            SLOT.KindSpecificFirstWord = 2;
                            SLOT.KindSpecificSecondWord = 8;
                            SLOT.OriginTileY = 0;
                            _DX = Random(5) + 3;
                            SLOT.KindSpecificState = _DX;
                            _DX = SLOT.KindSpecificState;
                            SLOT.OriginTileX = _DX;
                        }
                        ARM_ENDS();
                        break;
                    case 1: /* landing */
                        if ((int)SLOT.KindSpecificTailWord > 0) {
                            _DX = SLOT.KindSpecificTailWord - 3;
                            SLOT.KindSpecificTailWord = _DX;
                            if ((int)SLOT.KindSpecificTailWord <= 0) {
                                SLOT.KindSpecificTailWord = 0;
                                SLOT.KindSpecificFirstWord = 4;
                                SLOT.KindSpecificState = 20;
                            }
                        }
                        ARM_ENDS();
                        break;
                    case 2: /* a circuit of KindSpecificSecondWord more legs, OriginTileX tiles each */
                        SLOT.KindSpecificValue++;
                        if (LONG_GREATER((int32_t)CoordinateFrameRanges[MOTION].LastFrame, SLOT.KindSpecificValue)) {
                            SLOT.KindSpecificValue = 0;
                            MOVE_ON;
                            _DX = SLOT.TileX;
                            SHADOW.TileX = _DX;
                            _DX = SLOT.TileY;
                            SHADOW.TileY = _DX;
                        }
                        if (IS_CENTERED(CoordinateFrames)) {
                            SLOT.OriginTileY++;
                            if (RIGHT_FIRST(_DX, (int)SLOT.OriginTileY, ==, SLOT.OriginTileX)) {
                                SLOT.OriginTileY = 0;
                                _DX = AdjustOctantDirectionOnce(MOTION + 1);
                                MOTION = _DX;
                                SLOT.KindSpecificSecondWord--;
                                if (SLOT.KindSpecificSecondWord == 0)
                                    SLOT.KindSpecificFirstWord = 1;
                            }
                            LONG_STORE(CoordinateFrameRanges[MOTION].InitialFrame, &SLOT.KindSpecificValue);
                        }
                        break;
                }
                UpdateHelicopterSpritesAndOffsets(ActorIndex);
                ARM_ENDS();
                break;
            case 48:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 432);
                }
                ARM_ENDS();
                break;
            case 49:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 438);
                }
                ARM_ENDS();
                break;
            case 50:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 447);
                }
                ARM_ENDS();
                break;
            case 51:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 454);
                }
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
                break;
            case 57:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.TileY--;
                    SLOT.KindSpecificFirstWord--;
                    RESTART_WALK;
                }
                SHOW_WALKER(57);
                ARM_ENDS();
                break;
            case 58:
                NEXT_FRAME;
                if (ENDED) {
                    SLOT.TileX--;
                    SLOT.KindSpecificFirstWord--;
                    RESTART_WALK;
                }
                SHOW_WALKER(58);
                ARM_ENDS();
                break;
            case 59:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 2) + 502);
                }
                ARM_ENDS();
                break;
            case 60:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 504);
                }
                ARM_ENDS();
                break;
            case 61:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 514);
                }
                ARM_ENDS();
                break;
            case 62:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 524);
                }
                ARM_ENDS();
                break;
            case 63:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 533);
                }
                ARM_ENDS();
                break;
            case 64:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE((int)SLOT.KindSpecificState / 2 + 543);
                }
                ARM_ENDS();
                break;
            case 65:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 553);
                }
                ARM_ENDS();
                break;
            case 66:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 563);
                }
                ARM_ENDS();
                break;
            case 67:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 573);
                }
                ARM_ENDS();
                break;
            case 68:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 583);
                }
                ARM_ENDS();
                break;
            case 69:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(SLOT.KindSpecificState + 593);
                }
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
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
                ARM_ENDS();
                break;
            case 77:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 663);
                }
                ARM_ENDS();
                break;
            case 78:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 673);
                }
                ARM_ENDS();
                break;
            case 79:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 663);
                }
                ARM_ENDS();
                break;
            case 80:
                NEXT_FRAME;
                if (ENDED)
                    RemoveActorSlot(ActorIndex);
                else {
                    SHOW_SPRITE(UNFOLDED((int)SLOT.KindSpecificState % 10) + 663);
                }
                break;
        }
    _AL = SLOT.Kind;
    if (_AL == 42) {
        NEXT_FRAME;
        if (ENDED)
            RemoveActorSlot(ActorIndex);
        ARM_ENDS();
    } else if (_AL == 70) {
        NEXT_FRAME;
        if (ENDED)
            RemoveActorSlot(ActorIndex);
        ARM_ENDS();
    } else if (_AL == EXPLOSION_ACTOR) {
        NEXT_FRAME;
        if (ENDED)
            RemoveActorSlot(ActorIndex);
        else {
            SHOW_SPRITE(SLOT.KindSpecificState + 219);
        }
        ARM_ENDS();
    } else if (_AL == DEMOLITION_ACTOR) {
        NEXT_FRAME;
        if (ENDED)
            RemoveActorSlot(ActorIndex);
        else {
            SHOW_SPRITE(SLOT.KindSpecificState + 331);
        }
        ARM_ENDS();
    } else if (_AL == 1) {
        SLOT.PixelOffsetY--;
        if (SLOT.PixelOffsetY == 0)
            RemoveActorSlot(ActorIndex);
        ARM_ENDS();
    } else if (_AL == 43 || _AL == 44 || _AL == 45) {
        NEXT_FRAME;
        if (ENDED)
            SLOT.KindSpecificState = 0;
        SHOW_SPRITE(RIGHT_FIRST(_DX, (SLOT.Kind - 43) * 3 + 399, +, (int)SLOT.KindSpecificState / 10));
    }
}
#endif
#pragma option -O
