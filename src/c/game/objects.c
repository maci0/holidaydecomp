/* OBJEKT.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/animation.h"
#include "game/map_queries.h"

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
