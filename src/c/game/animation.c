/* ANIM.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/map_render.h"
#include "game/map_queries.h"
#include "render/graphics.h"
#include "game/animation.h"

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
#undef NEXT_TILE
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
