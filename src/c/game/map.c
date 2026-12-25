/* MAP.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "ui/progress.h"
#include "ui/background.h"
#include "render/map_render.h"
#include "ui/overview_map.h"
#include "game/animation.h"
#include "game/world_objects.h"
#include "game/map.h"

/* terrain editing */
#define RISES_BY_TWO(LowX, LowY, HighX, HighY) ((TerrainHeightMap[HighX][HighY] - TerrainHeightMap[LowX][LowY]) == 2)
#define LEVELS_BELOW(Distance) ((Distance) - 1 - 1)
#define HEIGHT_EXCEEDS(X, Y, Distance) (TerrainHeightMap[X][Y] > LEVELS_BELOW(Distance))
#define MAXIMUM_HEIGHT 20
#define RAISED_CELLS(Edit) ENCLOSING_VALUE(TRaisedCellQueue *, Edit, -12)
/* what the priced editors share */
#define PRICED_X(Edit) ENCLOSING_VALUE(int, Edit, 14)
#define PRICED_Y(Edit) ENCLOSING_VALUE(int, Edit, 12)
#define EDIT_COST(Edit) ENCLOSING_VALUE(int32_t *, Edit, 6)
#define FAILURE_Y(Edit) ENCLOSING_VALUE(uint16_t, Edit, -6)
#define FAILURE_X(Edit) ENCLOSING_VALUE(uint16_t, Edit, -8)
#define CHARGE(Edit, Cost) *EDIT_COST(Edit) = *EDIT_COST(Edit) + (Cost)
#define EXTEND_PRICED_BOUNDS(Bounds)                                                                                   \
    Bounds.FirstX = MinInt32((uint32_t)Bounds.FirstX, PRICED_X(Enclosing) + OffsetX);                                  \
    Bounds.FirstY = MinInt32((uint32_t)Bounds.FirstY, PRICED_Y(Enclosing) + OffsetY);                                  \
    Bounds.LastX = MaxInt32((uint32_t)Bounds.LastX, PRICED_X(Enclosing) + OffsetX);                                    \
    Bounds.LastY = MaxInt32((uint32_t)Bounds.LastY, PRICED_Y(Enclosing) + OffsetY)
#define BLOCKED_ACTOR_KIND 42
#define REDRAW_EDITED_AREA()                                                                                           \
    RedrawMapBetweenPoints(Bounds.FirstX, Bounds.FirstY, Bounds.LastX + 1, Bounds.LastY + 1);                          \
    RefreshOverviewMapArea(Bounds.FirstX, Bounds.FirstY, Bounds.LastX + 1, Bounds.LastY + 1, OverviewMapFormPtr)
/* the cell of a grid centred on the edited vertex */
#define EDIT_CELL(Grid, X, Y) (((uint8_t (*)[EDIT_GRID_SPAN]) & (Grid)[EDIT_RADIUS][EDIT_RADIUS])[X][Y])
#define EDIT_GRID_BYTES (EDIT_GRID_SPAN * EDIT_GRID_SPAN)
typedef struct {
    uint8_t X, Y;
} TRaisedCell;
typedef struct {
    uint16_t Count;
    TRaisedCell Cells[80];
} TRaisedCellQueue;
#define RAISED_CELL(Queue, Index) ((TRaisedCell *)(Queue))[Index] /* from 1 */
/* the area whose slopes follow an edit, as it lies in the frame */
typedef struct {
    uint8_t LastY, FirstY, LastX, FirstX;
} TEditBounds;
/* what the terrain editors share with their nested routines, by their frames */
#define EDIT_RESULT(Edit) ENCLOSING_VALUE(uint16_t, Edit, -4)
#define VERTEX_X(Edit) ENCLOSING_VALUE(int, Edit, 6)
#define VERTEX_Y(Edit) ENCLOSING_VALUE(int, Edit, 4)
#define EXTEND_BOUNDS(Bounds)                                                                                          \
    Bounds.FirstX = MinInt32((uint32_t)Bounds.FirstX, VERTEX_X(Enclosing) + OffsetX);                                  \
    Bounds.FirstY = MinInt32((uint32_t)Bounds.FirstY, VERTEX_Y(Enclosing) + OffsetY);                                  \
    Bounds.LastX = MaxInt32((uint32_t)Bounds.LastX, VERTEX_X(Enclosing) + OffsetX);                                    \
    Bounds.LastY = MaxInt32((uint32_t)Bounds.LastY, VERTEX_Y(Enclosing) + OffsetY)
#define TERRAIN_BASE_AT(X, Y) TerrainBaseKindMap[X][Y]
#define STEEP(LowX, LowY, HighX, HighY)                                                                                \
    ((EDIT_CELL(EditHeights, HighX, HighY) - EDIT_CELL(EditHeights, LowX, LowY)) == 2)
#define LOAD_EDIT_CELL(X, Y)                                                                                           \
    EDIT_CELL(EditHeights, ScanX, ScanY) = TerrainHeightMap[(X) + ScanX][(Y) + ScanY];                                 \
    EDIT_CELL(EditStructures, ScanX, ScanY) = StructureTileKindMap[(X) + ScanX][(Y) + ScanY]
#define STORE_EDIT_CELL(X, Y)                                                                                          \
    TerrainHeightMap[ScanX][ScanY] = EDIT_CELL(EditHeights, ScanX - (X), ScanY - (Y));                                 \
    StructureTileKindMap[ScanX][ScanY] = EDIT_CELL(EditStructures, ScanX - (X), ScanY - (Y))
#define UPDATE_EDITED_SLOPES() UpdateTerrainSlopesInRect(Bounds.FirstX, Bounds.FirstY, Bounds.LastX, Bounds.LastY)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160002 */
void NEAR RaiseHeightRecursive(uint16_t X, uint16_t Y, uint16_t Enclosing)
{
    TerrainHeightMap[X][Y]++;
    if (RISES_BY_TWO(X + 1, Y, X, Y))
        RaiseHeightRecursive(X + 1, Y, Enclosing);
    if (RISES_BY_TWO(X, Y + 1, X, Y))
        RaiseHeightRecursive(X, Y + 1, Enclosing);
    if (RISES_BY_TWO(X - 1, Y, X, Y))
        RaiseHeightRecursive(X - 1, Y, Enclosing);
    if (RISES_BY_TWO(X, Y - 1, X, Y))
        RaiseHeightRecursive(X, Y - 1, Enclosing);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160130 */
uint16_t NEAR RaiseHeightWithinBounds(int VertexX, int VertexY)
{
    if (TerrainHeightMap[VertexX][VertexY] < MAXIMUM_HEIGHT &&
        !HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexX) && !HEIGHT_EXCEEDS(VertexX, VertexY, VertexY) &&
        !HEIGHT_EXCEEDS(VertexX, VertexY, VertexX) && !HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexY)) {
        RaiseHeightRecursive(VertexX, VertexY, ENCLOSING_FRAME);
        return 0;
    }
    return 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001601f0 */
uint8_t NEAR IsRaisedTerrainCellQueued(uint8_t CellX, uint8_t CellY, uint16_t Enclosing)
{
    uint8_t Result;
    uint16_t QueueIndex;
    uint8_t Found;
    QueueIndex = 1;
    Found = 0;
    while (QueueIndex <= RAISED_CELLS(Enclosing)->Count && Found == 0) {
        if (RAISED_CELL(RAISED_CELLS(Enclosing), QueueIndex).X == CellX &&
            RAISED_CELL(RAISED_CELLS(Enclosing), QueueIndex).Y == CellY) {
            Result = 1;
            Found = 1;
        } else
            QueueIndex++;
    }
    Result = Found;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016025b */
void NEAR EnqueueRaisedTerrainCell(uint16_t CellX, uint16_t CellY, uint16_t Enclosing)
{
    TRaisedCellQueue *With;
    With = ENCLOSING_VALUE(TRaisedCellQueue *, Enclosing, -12);
    With->Count++;
    RAISED_CELL(With, With->Count).X = CellX;
    RAISED_CELL(With, With->Count).Y = CellY;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160291 */
#define EDIT OUTER_FRAME(Enclosing)
#define TERRAIN_BASE TERRAIN_BASE_AT(OffsetX + PRICED_X(EDIT), OffsetY + PRICED_Y(EDIT))
uint16_t NEAR ValidateRaiseTerrainCell(int OffsetX, int OffsetY, uint16_t Enclosing)
{
    uint16_t CellStatus;
    CellStatus = 0;
    if (EDIT_CELL(EditStructures, OffsetX, OffsetY) != 255) {
        if (EDIT_CELL(EditStructures, OffsetX, OffsetY) == PALM_TREE_TILE_KIND) {
            EDIT_CELL(EditStructures, OffsetX, OffsetY) = 255;
            CHARGE(EDIT, PalmRemovalCost);
        } else
            CellStatus = STATUS_BUILDING_IN_WAY;
    }
    if (CellStatus == 0)
        if (TERRAIN_BASE >= FIRST_ROAD_TERRAIN)
            if (TERRAIN_BASE < FIRST_RIVER_BRIDGE_TERRAIN)
                CellStatus = STATUS_ROAD_IN_WAY;
    if (CellStatus == 0)
        if (TERRAIN_BASE >= FIRST_RIVER_BRIDGE_TERRAIN)
            CellStatus = STATUS_RIVER_IN_WAY;
    if (CellStatus == 0)
        if (PrimaryActorTileStateMap[OffsetX + PRICED_X(EDIT)][OffsetY + PRICED_Y(EDIT)] != 255)
            CellStatus = STATUS_ACTOR_IN_WAY;
    if (CellStatus != 0) {
        FAILURE_X(EDIT) = OffsetX + PRICED_X(EDIT);
        FAILURE_Y(EDIT) = OffsetY + PRICED_Y(EDIT);
    }
    return CellStatus;
}
#undef EDIT
#undef TERRAIN_BASE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001603fa */
void NEAR PropagateTerrainRaise(int OffsetX, int OffsetY, uint16_t Enclosing)
{
#ifdef HD
    if (__abs__(OffsetX) >= EDIT_RADIUS || __abs__(OffsetY) >= EDIT_RADIUS) {
        EDIT_RESULT(Enclosing) = STATUS_TERRAIN_TOO_STEEP;
        return;
    }
#endif
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateRaiseTerrainCell(OffsetX, OffsetY, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateRaiseTerrainCell(OffsetX + 1, OffsetY, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateRaiseTerrainCell(OffsetX, OffsetY + 1, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateRaiseTerrainCell(OffsetX + 1, OffsetY + 1, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0) {
        EDIT_CELL(EditHeights, OffsetX, OffsetY)++;
        EXTEND_PRICED_BOUNDS(ENCLOSING_VALUE(TEditBounds, Enclosing, -16));
        if (EDIT_CELL(EditHeights, OffsetX, OffsetY) == 1) {
            CHARGE(Enclosing, TerrainRaiseToOneCost);
            EnqueueRaisedTerrainCell(OffsetX + PRICED_X(Enclosing), OffsetY + PRICED_Y(Enclosing), Enclosing);
        } else
            CHARGE(Enclosing, TerrainRaiseAboveOneCost);
        if (STEEP(OffsetX + 1, OffsetY, OffsetX, OffsetY))
            PropagateTerrainRaise(OffsetX + 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY + 1, OffsetX, OffsetY))
            PropagateTerrainRaise(OffsetX, OffsetY + 1, Enclosing);
        if (STEEP(OffsetX - 1, OffsetY, OffsetX, OffsetY))
            PropagateTerrainRaise(OffsetX - 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY - 1, OffsetX, OffsetY))
            PropagateTerrainRaise(OffsetX, OffsetY - 1, Enclosing);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016069f */
uint16_t RaiseTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost)
{
    uint16_t Result, EditResult;
    TPoint Failure;
    TRaisedCellQueue *RaisedCells;
    TEditBounds Bounds;
    int ScanX, ScanY, LastX, LastY;
    RaisedCells = GetMem(sizeof(TRaisedCellQueue));
    RaisedCells->Count = 0;
    Failure.X = X;
    Failure.Y = Y;
    EditResult = 0;
    *EditCost = 0;
    if (IsValidMapPoint(X, Y)) {
        if (TerrainHeightMap[X][Y] >= MAXIMUM_HEIGHT)
            EditResult = STATUS_MAXIMUM_HEIGHT;
        else if (HEIGHT_EXCEEDS(X, Y, LAST_MAP_TILE - X))
            EditResult = STATUS_NEAR_SOUTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(X, Y, Y))
            EditResult = STATUS_NEAR_NORTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(X, Y, X))
            EditResult = STATUS_NEAR_NORTH_WEST_EDGE;
        else if (HEIGHT_EXCEEDS(X, Y, LAST_MAP_TILE - Y))
            EditResult = STATUS_NEAR_SOUTH_WEST_EDGE;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (ScanX = -EDIT_RADIUS; ScanX <= EDIT_RADIUS; ScanX++) {
                for (ScanY = -EDIT_RADIUS; ScanY <= EDIT_RADIUS; ScanY++) {
                    if (X + ScanX >= 0 && X + ScanX <= LAST_MAP_TILE && Y + ScanY >= 0 && Y + ScanY <= LAST_MAP_TILE) {
                        LOAD_EDIT_CELL(X, Y);
                    } else {
                        EDIT_CELL(EditHeights, ScanX, ScanY) = 0;
                        EDIT_CELL(EditStructures, ScanX, ScanY) = 255;
                    }
                }
            }
            Bounds.FirstX = X;
            Bounds.LastX = X;
            Bounds.FirstY = Y;
            Bounds.LastY = Y;
            PropagateTerrainRaise(0, 0, ENCLOSING_FRAME);
            if (ActorIndex == ACTIVE_COMPANY)
                if (GetActorBalance(ActorIndex) < *EditCost)
                    EditResult = STATUS_PLAYER_CANNOT_AFFORD;
            if (EditResult == 0) {
                LastX = MinInt32(LAST_MAP_TILE, X + EDIT_RADIUS);
                for (ScanX = MaxInt32(0, X - EDIT_RADIUS); ScanX <= LastX; ScanX++) {
                    LastY = MinInt32(LAST_MAP_TILE, Y + EDIT_RADIUS);
                    for (ScanY = MaxInt32(0, Y - EDIT_RADIUS); ScanY <= LastY; ScanY++) {
                        STORE_EDIT_CELL(X, Y);
                        if (TerrainHeightMap[ScanX][ScanY] == 1)
                            if (IsRaisedTerrainCellQueued(ScanX, ScanY, ENCLOSING_FRAME) != 0)
                                UpdateCellRegionMembership(ScanX, ScanY);
                    }
                }
                UPDATE_EDITED_SLOPES();
                REDRAW_EDITED_AREA();
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        EditResult = STATUS_WATER_TOO_DEEP;
    if (EditResult != 0) {
        SpawnActorAtPosition(POINT_BITS(Failure), BLOCKED_ACTOR_KIND);
        BlockedTilePosition = POINT_BITS(Failure);
    }
    Result = EditResult;
    FreeMem(RaisedCells, sizeof(TRaisedCellQueue));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160ace */
void NEAR EnqueueFreeRaisedTerrainCell(uint16_t CellX, uint16_t CellY, uint16_t Enclosing)
{
    TRaisedCellQueue *With;
    With = ENCLOSING_VALUE(TRaisedCellQueue *, Enclosing, -8);
    With->Count++;
    RAISED_CELL(With, With->Count).X = CellX;
    RAISED_CELL(With, With->Count).Y = CellY;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160b04 */
uint16_t NEAR ValidateFreeRaiseTerrainCell(int OffsetX, int OffsetY, uint16_t Enclosing)
{
    uint16_t CellStatus;
    CellStatus = 0;
    if (EDIT_CELL(EditStructures, OffsetX, OffsetY) == PALM_TREE_TILE_KIND)
        EDIT_CELL(EditStructures, OffsetX, OffsetY) = 255;
    if (CellStatus == 0)
        if (TERRAIN_BASE_AT(OffsetX + VERTEX_X(OUTER_FRAME(Enclosing)), OffsetY + VERTEX_Y(OUTER_FRAME(Enclosing))) >=
                FIRST_RIVER_BRIDGE_TERRAIN &&
            TERRAIN_BASE_AT(OffsetX + VERTEX_X(OUTER_FRAME(Enclosing)), OffsetY + VERTEX_Y(OUTER_FRAME(Enclosing))) <=
                LAST_RIVER_TERRAIN)
            CellStatus = STATUS_RIVER_IN_WAY;
    return CellStatus;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160ba3 */
void NEAR PropagateFreeTerrainRaise(int OffsetX, int OffsetY, uint16_t Enclosing)
{
#ifdef HD
    if (__abs__(OffsetX) >= EDIT_RADIUS || __abs__(OffsetY) >= EDIT_RADIUS) {
        EDIT_RESULT(Enclosing) = STATUS_TERRAIN_TOO_STEEP;
        return;
    }
#endif
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateFreeRaiseTerrainCell(OffsetX, OffsetY, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateFreeRaiseTerrainCell(OffsetX + 1, OffsetY, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateFreeRaiseTerrainCell(OffsetX, OffsetY + 1, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0)
        EDIT_RESULT(Enclosing) = ValidateFreeRaiseTerrainCell(OffsetX + 1, OffsetY + 1, ENCLOSING_FRAME);
    if (EDIT_RESULT(Enclosing) == 0) {
        EDIT_CELL(EditHeights, OffsetX, OffsetY)++;
        EXTEND_BOUNDS(ENCLOSING_VALUE(TEditBounds, Enclosing, -12));
        if (EDIT_CELL(EditHeights, OffsetX, OffsetY) == 1)
            EnqueueFreeRaisedTerrainCell(OffsetX + VERTEX_X(Enclosing), OffsetY + VERTEX_Y(Enclosing), Enclosing);
        if (STEEP(OffsetX + 1, OffsetY, OffsetX, OffsetY))
            PropagateFreeTerrainRaise(OffsetX + 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY + 1, OffsetX, OffsetY))
            PropagateFreeTerrainRaise(OffsetX, OffsetY + 1, Enclosing);
        if (STEEP(OffsetX - 1, OffsetY, OffsetX, OffsetY))
            PropagateFreeTerrainRaise(OffsetX - 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY - 1, OffsetX, OffsetY))
            PropagateFreeTerrainRaise(OffsetX, OffsetY - 1, Enclosing);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160e0c */
uint16_t NEAR RaiseTerrainVertexFree(int VertexX, int VertexY)
{
    uint16_t Result, EditResult;
    TRaisedCellQueue *RaisedCells;
    TEditBounds Bounds;
    int ScanX, ScanY, LastX, LastY;
    RaisedCells = GetMem(sizeof(TRaisedCellQueue));
    RaisedCells->Count = 0;
    EditResult = 0;
    if (IsValidMapPoint(VertexX, VertexY)) {
        if (TerrainHeightMap[VertexX][VertexY] >= MAXIMUM_HEIGHT)
            EditResult = STATUS_MAXIMUM_HEIGHT;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexX))
            EditResult = STATUS_NEAR_SOUTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, VertexY))
            EditResult = STATUS_NEAR_NORTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, VertexX))
            EditResult = STATUS_NEAR_NORTH_WEST_EDGE;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexY))
            EditResult = STATUS_NEAR_SOUTH_WEST_EDGE;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (ScanX = -EDIT_RADIUS; ScanX <= EDIT_RADIUS; ScanX++) {
                for (ScanY = -EDIT_RADIUS; ScanY <= EDIT_RADIUS; ScanY++) {
                    if (VertexX + ScanX >= 0 && VertexX + ScanX <= LAST_MAP_TILE && VertexY + ScanY >= 0 &&
                        VertexY + ScanY <= LAST_MAP_TILE) {
                        LOAD_EDIT_CELL(VertexX, VertexY);
                    } else {
                        EDIT_CELL(EditHeights, ScanX, ScanY) = 0;
                        EDIT_CELL(EditStructures, ScanX, ScanY) = 255;
                    }
                }
            }
            Bounds.FirstX = VertexX;
            Bounds.LastX = VertexX;
            Bounds.FirstY = VertexY;
            Bounds.LastY = VertexY;
            PropagateFreeTerrainRaise(0, 0, ENCLOSING_FRAME);
            if (EditResult == 0) {
                LastX = MinInt32(LAST_MAP_TILE, VertexX + EDIT_RADIUS);
                for (ScanX = MaxInt32(0, VertexX - EDIT_RADIUS); ScanX <= LastX; ScanX++) {
                    LastY = MinInt32(LAST_MAP_TILE, VertexY + EDIT_RADIUS);
                    for (ScanY = MaxInt32(0, VertexY - EDIT_RADIUS); ScanY <= LastY; ScanY++) {
                        STORE_EDIT_CELL(VertexX, VertexY);
                    }
                }
                UPDATE_EDITED_SLOPES();
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        EditResult = STATUS_WATER_TOO_DEEP;
    Result = EditResult;
    FreeMem(RaisedCells, sizeof(TRaisedCellQueue));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00161162 */
void NEAR LowerHeightRecursive(uint16_t X, uint16_t Y, uint16_t Enclosing)
{
    TerrainHeightMap[X][Y]--;
    if (RISES_BY_TWO(X, Y, X + 1, Y))
        LowerHeightRecursive(X + 1, Y, Enclosing);
    if (RISES_BY_TWO(X, Y, X, Y + 1))
        LowerHeightRecursive(X, Y + 1, Enclosing);
    if (RISES_BY_TWO(X, Y, X - 1, Y))
        LowerHeightRecursive(X - 1, Y, Enclosing);
    if (RISES_BY_TWO(X, Y, X, Y - 1))
        LowerHeightRecursive(X, Y - 1, Enclosing);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00161290 */
uint16_t NEAR LowerHeightAboveZero(uint16_t VertexX, uint16_t VertexY)
{
    if (TerrainHeightMap[VertexX][VertexY] > 0) {
        LowerHeightRecursive(VertexX, VertexY, ENCLOSING_FRAME);
        return 0;
    }
    return 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001612c7 */
#define FAIL_AT(X, Y)                                                                                                  \
    FAILURE_X(Enclosing) = X;                                                                                          \
    FAILURE_Y(Enclosing) = Y
#define CLEAR_STRUCTURE(X, Y, MapX, MapY)                                                                              \
    if (EDIT_CELL(EditStructures, X, Y) != 255) {                                                                      \
        if (EDIT_CELL(EditStructures, X, Y) == PALM_TREE_TILE_KIND) {                                                  \
            EDIT_CELL(EditStructures, X, Y) = 255;                                                                     \
            CHARGE(Enclosing, PalmRemovalCost);                                                                        \
        } else {                                                                                                       \
            EDIT_RESULT(Enclosing) = STATUS_BUILDING_IN_WAY;                                                           \
            FAIL_AT(MapX, MapY);                                                                                       \
        }                                                                                                              \
    }
#define NAME_TERRAIN(X, Y)                                                                                             \
    if (TERRAIN_BASE_AT(X, Y) >= FIRST_RIVER_BRIDGE_TERRAIN)                                                           \
        EDIT_RESULT(Enclosing) = STATUS_RIVER_IN_WAY;                                                                  \
    else                                                                                                               \
        EDIT_RESULT(Enclosing) = STATUS_ROAD_IN_WAY;
#define AT_X (OffsetX + PRICED_X(Enclosing))
#define AT_Y (OffsetY + PRICED_Y(Enclosing))
#define NEXT_X (AT_X + 1)
#define NEXT_Y (AT_Y + 1)
void NEAR PropagateTerrainLower(int OffsetX, int OffsetY, uint16_t Enclosing)
{
#ifdef HD
    if (__abs__(OffsetX) >= EDIT_RADIUS || __abs__(OffsetY) >= EDIT_RADIUS) {
        EDIT_RESULT(Enclosing) = STATUS_TERRAIN_TOO_STEEP;
        return;
    }
#endif
    CLEAR_STRUCTURE(OffsetX, OffsetY, AT_X, AT_Y)
    CLEAR_STRUCTURE(OffsetX + 1, OffsetY, NEXT_X, AT_Y)
    CLEAR_STRUCTURE(OffsetX, OffsetY + 1, AT_X, NEXT_Y)
    CLEAR_STRUCTURE(OffsetX + 1, OffsetY + 1, NEXT_X, NEXT_Y)
    if (EDIT_RESULT(Enclosing) == 0) {
        if (TERRAIN_BASE_AT(AT_X, AT_Y) >= FIRST_ROAD_TERRAIN) {
            NAME_TERRAIN(AT_X, AT_Y)
            FAIL_AT(AT_X, AT_Y);
        } else if (TERRAIN_BASE_AT(NEXT_X, AT_Y) >= FIRST_ROAD_TERRAIN) {
            NAME_TERRAIN(NEXT_X, AT_Y)
            FAIL_AT(NEXT_X, AT_Y);
        } else if (TERRAIN_BASE_AT(AT_X, NEXT_Y) >= FIRST_ROAD_TERRAIN) {
            NAME_TERRAIN(AT_X, NEXT_Y)
            FAIL_AT(AT_X, NEXT_Y);
        } else if (TERRAIN_BASE_AT(NEXT_X, NEXT_Y) >= FIRST_ROAD_TERRAIN) {
            NAME_TERRAIN(NEXT_X, NEXT_Y)
            FAIL_AT(NEXT_X, NEXT_Y);
        }
    }
    if (EDIT_RESULT(Enclosing) == 0) {
        EDIT_CELL(EditHeights, OffsetX, OffsetY)--;
        EXTEND_PRICED_BOUNDS(ENCLOSING_VALUE(TEditBounds, Enclosing, -12));
        if (EDIT_CELL(EditHeights, OffsetX, OffsetY) == 0) {
            CHARGE(Enclosing, TerrainLowerToZeroCost);
        } else {
            CHARGE(Enclosing, TerrainLowerAboveZeroCost);
        }
        if (STEEP(OffsetX, OffsetY, OffsetX + 1, OffsetY))
            PropagateTerrainLower(OffsetX + 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY, OffsetX, OffsetY + 1))
            PropagateTerrainLower(OffsetX, OffsetY + 1, Enclosing);
        if (STEEP(OffsetX, OffsetY, OffsetX - 1, OffsetY))
            PropagateTerrainLower(OffsetX - 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY, OffsetX, OffsetY - 1))
            PropagateTerrainLower(OffsetX, OffsetY - 1, Enclosing);
    }
}
#undef AT_X
#undef AT_Y
#undef NEXT_X
#undef NEXT_Y
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00161907 */
uint16_t LowerTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost)
{
    uint16_t Result, EditResult;
    TPoint Failure;
    TEditBounds Bounds;
    int ScanX, ScanY, LastX, LastY;
    Failure.X = X;
    Failure.Y = Y;
    EditResult = 0;
    *EditCost = 0;
    if (X >= 0 && X <= LAST_MAP_TILE && Y >= 0 && Y <= LAST_MAP_TILE) {
        if (TerrainHeightMap[X][Y] <= 0)
            EditResult = STATUS_ALREADY_DEEP;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (ScanX = -EDIT_RADIUS; ScanX <= EDIT_RADIUS; ScanX++) {
                for (ScanY = -EDIT_RADIUS; ScanY <= EDIT_RADIUS; ScanY++) {
                    if (IsValidMapPoint(X + ScanX, Y + ScanY)) {
                        LOAD_EDIT_CELL(X, Y);
                    } else {
                        EDIT_CELL(EditHeights, ScanX, ScanY) = 0;
                        EDIT_CELL(EditStructures, ScanX, ScanY) = 255;
                    }
                }
            }
            Bounds.FirstX = X;
            Bounds.LastX = X;
            Bounds.FirstY = Y;
            Bounds.LastY = Y;
            PropagateTerrainLower(0, 0, ENCLOSING_FRAME);
            if (ActorIndex == ACTIVE_COMPANY)
                if (GetActorBalance(ActorIndex) < *EditCost)
                    EditResult = STATUS_PLAYER_CANNOT_AFFORD;
            if (EditResult == 0) {
                LastX = MinInt32(LAST_MAP_TILE, X + EDIT_RADIUS);
                for (ScanX = MaxInt32(0, X - EDIT_RADIUS); ScanX <= LastX; ScanX++) {
                    LastY = MinInt32(LAST_MAP_TILE, Y + EDIT_RADIUS);
                    for (ScanY = MaxInt32(0, Y - EDIT_RADIUS); ScanY <= LastY; ScanY++) {
                        STORE_EDIT_CELL(X, Y);
                    }
                }
                UPDATE_EDITED_SLOPES();
                REDRAW_EDITED_AREA();
                if (TerrainHeightMap[X][Y] == 0)
                    RemoveCellFromRegion(X, Y);
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        EditResult = STATUS_ALREADY_DEEP;
    if (EditResult != 0) {
        SpawnActorAtPosition(POINT_BITS(Failure), BLOCKED_ACTOR_KIND);
        BlockedTilePosition = POINT_BITS(Failure);
    }
    Result = EditResult;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00161c54 */
#define CUT_PALM(X, Y)                                                                                                 \
    if (EDIT_CELL(EditStructures, X, Y) == PALM_TREE_TILE_KIND)                                                        \
    EDIT_CELL(EditStructures, X, Y) = 255
#define AT_VERTEX_X (OffsetX + VERTEX_X(Enclosing))
#define AT_VERTEX_Y (OffsetY + VERTEX_Y(Enclosing))
#define CHECK_RIVER(X, Y)                                                                                              \
    if (EDIT_RESULT(Enclosing) == 0)                                                                                   \
        if (TERRAIN_BASE_AT(X, Y) >= FIRST_RIVER_BRIDGE_TERRAIN && TERRAIN_BASE_AT(X, Y) <= LAST_RIVER_TERRAIN)        \
    EDIT_RESULT(Enclosing) = STATUS_RIVER_IN_WAY
void NEAR PropagateFreeTerrainLower(int OffsetX, int OffsetY, uint16_t Enclosing)
{
#ifdef HD
    if (__abs__(OffsetX) >= EDIT_RADIUS || __abs__(OffsetY) >= EDIT_RADIUS) {
        EDIT_RESULT(Enclosing) = STATUS_TERRAIN_TOO_STEEP;
        return;
    }
#endif
    CUT_PALM(OffsetX, OffsetY);
    CUT_PALM(OffsetX + 1, OffsetY);
    CUT_PALM(OffsetX, OffsetY + 1);
    CUT_PALM(OffsetX + 1, OffsetY + 1);
    CHECK_RIVER(AT_VERTEX_X, AT_VERTEX_Y);
    CHECK_RIVER(AT_VERTEX_X + 1, AT_VERTEX_Y);
    CHECK_RIVER(AT_VERTEX_X, AT_VERTEX_Y + 1);
    CHECK_RIVER(AT_VERTEX_X + 1, AT_VERTEX_Y + 1);
    if (EDIT_RESULT(Enclosing) == 0) {
        EDIT_CELL(EditHeights, OffsetX, OffsetY)--;
        EXTEND_BOUNDS(ENCLOSING_VALUE(TEditBounds, Enclosing, -8));
        if (STEEP(OffsetX, OffsetY, OffsetX + 1, OffsetY))
            PropagateFreeTerrainLower(OffsetX + 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY, OffsetX, OffsetY + 1))
            PropagateFreeTerrainLower(OffsetX, OffsetY + 1, Enclosing);
        if (STEEP(OffsetX, OffsetY, OffsetX - 1, OffsetY))
            PropagateFreeTerrainLower(OffsetX - 1, OffsetY, Enclosing);
        if (STEEP(OffsetX, OffsetY, OffsetX, OffsetY - 1))
            PropagateFreeTerrainLower(OffsetX, OffsetY - 1, Enclosing);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162053 */
uint16_t NEAR LowerTerrainVertexFree(int VertexX, int VertexY)
{
    uint16_t Result, EditResult;
    TEditBounds Bounds;
    int ScanX, ScanY, LastX, LastY;
    EditResult = 0;
    if (VertexX >= 0 && VertexX <= LAST_MAP_TILE && VertexY >= 0 && VertexY <= LAST_MAP_TILE) {
        if (TerrainHeightMap[VertexX][VertexY] <= 0)
            EditResult = STATUS_ALREADY_DEEP;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (ScanX = -EDIT_RADIUS; ScanX <= EDIT_RADIUS; ScanX++) {
                for (ScanY = -EDIT_RADIUS; ScanY <= EDIT_RADIUS; ScanY++) {
                    if (IsValidMapPoint(VertexX + ScanX, VertexY + ScanY)) {
                        LOAD_EDIT_CELL(VertexX, VertexY);
                    } else {
                        EDIT_CELL(EditHeights, ScanX, ScanY) = 0;
                        EDIT_CELL(EditStructures, ScanX, ScanY) = 255;
                    }
                }
            }
            Bounds.FirstX = VertexX;
            Bounds.LastX = VertexX;
            Bounds.FirstY = VertexY;
            Bounds.LastY = VertexY;
            PropagateFreeTerrainLower(0, 0, ENCLOSING_FRAME);
            if (EditResult == 0) {
                LastX = MinInt32(LAST_MAP_TILE, VertexX + EDIT_RADIUS);
                for (ScanX = MaxInt32(0, VertexX - EDIT_RADIUS); ScanX <= LastX; ScanX++) {
                    LastY = MinInt32(LAST_MAP_TILE, VertexY + EDIT_RADIUS);
                    for (ScanY = MaxInt32(0, VertexY - EDIT_RADIUS); ScanY <= LastY; ScanY++) {
                        STORE_EDIT_CELL(VertexX, VertexY);
                    }
                }
                UPDATE_EDITED_SLOPES();
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        EditResult = STATUS_ALREADY_DEEP;
    Result = EditResult;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001622dd */
/* RebuildLandRegions' locals, by its frame, and FloodFillLandRegion's */
#define NEXT_REGION_ID(Rebuild) ENCLOSING_VALUE(uint16_t, Rebuild, -2)
#define PENDING_TILE_XS(Rebuild) ENCLOSING_VALUE(uint8_t *, Rebuild, -6)
#define PENDING_TILE_YS(Rebuild) ENCLOSING_VALUE(uint8_t *, Rebuild, -10)
#define PENDING_STEPS(Rebuild) ENCLOSING_VALUE(uint8_t *, Rebuild, -14)
#define FILL_RESUME_STEP ENCLOSING_VALUE(uint8_t, Enclosing, -2)
#define FILL_TILE_Y ENCLOSING_VALUE(uint8_t, Enclosing, -3)
#define FILL_TILE_X ENCLOSING_VALUE(uint8_t, Enclosing, -4)
#define FILL_PENDING_COUNT ENCLOSING_VALUE(uint16_t, Enclosing, -6)
#define REBUILD OUTER_FRAME(Enclosing)
#define PENDING_ENTRY(List) List(REBUILD)[FILL_PENDING_COUNT]
void NEAR PushState(uint8_t NextStep, uint16_t Enclosing)
{
    PENDING_ENTRY(PENDING_TILE_XS) = FILL_TILE_X;
    PENDING_ENTRY(PENDING_TILE_YS) = FILL_TILE_Y;
    PENDING_ENTRY(PENDING_STEPS) = NextStep;
    FILL_PENDING_COUNT++;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016233b */
void NEAR PopState(uint16_t Enclosing)
{
    FILL_PENDING_COUNT--;
    FILL_TILE_X = PENDING_ENTRY(PENDING_TILE_XS);
    FILL_TILE_Y = PENDING_ENTRY(PENDING_TILE_YS);
    FILL_RESUME_STEP = PENDING_ENTRY(PENDING_STEPS);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016239a */
void NEAR EnterCell(uint8_t NextTileX, uint8_t NextTileY, uint16_t Enclosing)
{
    FILL_TILE_X = NextTileX;
    FILL_TILE_Y = NextTileY;
    FILL_RESUME_STEP = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001623c3 */
#define UNASSIGNED_REGION 0xFFFF
#define IS_LAND(X, Y) (TerrainHeightMap[X][Y] > 0)
#define IS_UNASSIGNED(HalfX, Y) (TileRegionIdHalfMap[HalfX][Y] == UNASSIGNED_REGION)
#define HALF_X ((uint16_t)TileX / 2)
#define NEAR_HALF_X(Step) (HALF_X Step)
#define STEPPED(Sum) (UNFOLDED(Sum))
#define FILL_FROM(X, Y, Next)                                                                                          \
    PushState(Next, ENCLOSING_FRAME);                                                                                  \
    EnterCell(X, Y, ENCLOSING_FRAME)
/* a pair of tiles shares a region id: the row above or below, from this tile or past its partner */
#define FILL_ROW(Side, Row, Next)                                                                                      \
    if (IS_LAND(TileX, TileY Row) && IS_UNASSIGNED(HALF_X, TileY Row)) {                                               \
        FILL_FROM(TileX, STEPPED(TileY Row), Next);                                                                    \
    } else if (IS_LAND(TileX Side, TileY) && IS_LAND(TileX Side, TileY Row) && IS_UNASSIGNED(HALF_X, TileY Row)) {     \
        FILL_FROM(STEPPED(TileX Side), STEPPED(TileY Row), Next);                                                      \
    } else                                                                                                             \
        ResumeStep = Next
void NEAR FloodFillLandRegion(uint8_t StartTileX, uint8_t StartTileY, uint16_t Enclosing)
{
    uint8_t FillFinished, ResumeStep, TileY, TileX;
    uint16_t PendingCount;
    uint8_t CurrentStep;
    PendingCount = 0;
    FillFinished = 0;
    EnterCell(StartTileX, StartTileY, ENCLOSING_FRAME);
    while (FillFinished == 0) {
        CurrentStep = ResumeStep;
        switch (CurrentStep) {
            case 0:
                REGION_ID_CELL(TileX, TileY) = NEXT_REGION_ID(Enclosing);
                ResumeStep = 1;
                break;
            case 1:
                if (TileX % 2 == 0) {
                    FILL_ROW(+1, -1, 2);
                } else {
                    FILL_ROW(-1, -1, 2);
                }
                break;
            case 2:
                if (TileX % 2 == 0) {
                    FILL_ROW(+1, +1, 3);
                } else {
                    FILL_ROW(-1, +1, 3);
                }
                break;
            case 3:
                if (TileX % 2 == 0) {
                    if (IS_LAND(TileX - 1, TileY) && IS_UNASSIGNED(NEAR_HALF_X(-1), TileY)) {
                        FILL_FROM(STEPPED(TileX - 1), TileY, 4);
                    } else
                        ResumeStep = 4;
                } else if (IS_LAND(TileX - 1, TileY) && IS_LAND(TileX - 1 - 1, TileY) &&
                           IS_UNASSIGNED(NEAR_HALF_X(-1), TileY)) {
                    FILL_FROM(STEPPED(TileX - 1 - 1), TileY, 4);
                } else
                    ResumeStep = 4;
                break;
            case 4:
                if (TileX % 2 == 0) {
                    if (IS_LAND(TileX + 1, TileY) && IS_LAND(TileX + 1 + 1, TileY) &&
                        IS_UNASSIGNED(NEAR_HALF_X(+1), TileY)) {
                        FILL_FROM(STEPPED(TileX + 1 + 1), TileY, 5);
                    } else
                        ResumeStep = 5;
                } else if (IS_LAND(TileX + 1, TileY) && IS_UNASSIGNED(NEAR_HALF_X(+1), TileY)) {
                    FILL_FROM(STEPPED(TileX + 1), TileY, 5);
                } else
                    ResumeStep = 5;
                break;
            case 5:
                if (PendingCount == 0)
                    FillFinished = 1;
                else
                    PopState(ENCLOSING_FRAME);
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001629c0 */
#define PENDING_BUFFER_BYTES 35001
void NEAR RebuildLandRegions(void)
{
    uint16_t NextRegionId;
    void *PendingTileXs, *PendingTileYs, *PendingSteps;
    uint8_t ScanColumn, ScanRow;
    PendingTileXs = GetMem(PENDING_BUFFER_BYTES);
    PendingTileYs = GetMem(PENDING_BUFFER_BYTES);
    PendingSteps = GetMem(PENDING_BUFFER_BYTES);
    NextRegionId = 1;
    for (ScanRow = 0; ScanRow <= LAST_MAP_TILE; ScanRow++) {
        for (ScanColumn = 0; ScanColumn <= LAST_HALF_TILE; ScanColumn++) {
            TileRegionIdHalfMap[ScanColumn][ScanRow] = UNASSIGNED_REGION;
        }
    }
    for (ScanRow = 0; ScanRow <= LAST_MAP_TILE; ScanRow++) {
        for (ScanColumn = 0; ScanColumn <= LAST_MAP_TILE; ScanColumn++) {
            if (ScanColumn % 2 == 0) {
                if (TerrainHeightMap[ScanColumn][ScanRow] == 0 &&
                    REGION_ID_CELL(ScanColumn, ScanRow) == UNASSIGNED_REGION)
                    REGION_ID_CELL(ScanColumn, ScanRow) = 0;
                if (IS_LAND(ScanColumn, ScanRow) && REGION_ID_CELL(ScanColumn, ScanRow) == UNASSIGNED_REGION) {
                    FloodFillLandRegion(ScanColumn, ScanRow, ENCLOSING_FRAME);
                    NextRegionId++;
                }
            } else if (IS_LAND(ScanColumn, ScanRow) && REGION_ID_CELL(ScanColumn, ScanRow) == 0) {
                FloodFillLandRegion(ScanColumn, ScanRow, ENCLOSING_FRAME);
                NextRegionId++;
            }
        }
    }
    HighestRegionId = NextRegionId - 1;
    FreeMem(PendingTileXs, PENDING_BUFFER_BYTES);
    FreeMem(PendingTileYs, PENDING_BUFFER_BYTES);
    FreeMem(PendingSteps, PENDING_BUFFER_BYTES);
}
#undef REBUILD
#undef PENDING_ENTRY
#undef STEPPED
#undef IS_LAND
#undef IS_UNASSIGNED
#undef HALF_X
#undef NEAR_HALF_X
#undef FILL_FROM
#undef FILL_ROW
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162b9b */
/* EditResult stays unset for border and out-of-map vertices; every caller ignores the result. */
uint16_t LevelVertexToHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *TotalCost)
{
    uint16_t EditResult;
    int32_t StepCost;
    *TotalCost = 0;
    if (X > 0 && Y > 0 && X < 250 && Y < 250) {
        EditResult = 0;
        while (TerrainHeightMap[X][Y] < TargetHeight && EditResult == 0) {
            EditResult = RaiseTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = *TotalCost + StepCost;
        }
        while (TerrainHeightMap[X][Y] > TargetHeight && EditResult == 0) {
            EditResult = LowerTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = *TotalCost + StepCost;
        }
    }
    return EditResult;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162c83 */
uint16_t StepVertexTowardHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *TotalCost)
{
    uint16_t EditResult;
    int32_t StepCost;
    *TotalCost = 0;
    if (X > 0 && Y > 0 && X < 250 && Y < 250) {
        EditResult = 0;
        if (TerrainHeightMap[X][Y] < TargetHeight && EditResult == 0) {
            EditResult = RaiseTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = *TotalCost + StepCost;
        } else if (TerrainHeightMap[X][Y] > TargetHeight && EditResult == 0) {
            EditResult = LowerTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = *TotalCost + StepCost;
        }
    } else
        EditResult = 22; /* StatusOutsideMap */
    return EditResult;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162d70 */
uint16_t NEAR LevelVertexToHeightFree(int VertexX, int VertexY, int TargetHeight)
{
    uint16_t EditResult;
    EditResult = 0;
    if (VertexX > 0 && VertexY > 0 && VertexX < 250 && VertexY < 250) {
        while (TerrainHeightMap[VertexX][VertexY] < TargetHeight && EditResult == 0) {
            EditResult = RaiseTerrainVertexFree(VertexX, VertexY);
        }
        while (TerrainHeightMap[VertexX][VertexY] > TargetHeight && EditResult == 0) {
            EditResult = LowerTerrainVertexFree(VertexX, VertexY);
        }
    } else
        EditResult = 22; /* StatusOutsideMap */
    return EditResult;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162e03 */
uint16_t NEAR LevelCellCornersToHeight(int CellY, int CellX, int TargetHeight)
{
    uint16_t EditResult;
    EditResult = 0;
    EditResult = LevelVertexToHeightFree(CellX, CellY, TargetHeight);
    if (EditResult == 0)
        EditResult = LevelVertexToHeightFree(CellX - 1, CellY, TargetHeight);
    if (EditResult == 0)
        EditResult = LevelVertexToHeightFree(CellX, CellY - 1, TargetHeight);
    if (EditResult == 0)
        EditResult = LevelVertexToHeightFree(CellX - 1, CellY - 1, TargetHeight);
    return EditResult;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162e6f */
uint16_t NEAR SetDirectionalCellSlope(int CellY, int CellX, uint8_t UpperHeight, uint8_t Direction)
{
    uint16_t EditResult;
    EditResult = 0;
    if (Direction == 0) {
        EditResult = LevelVertexToHeightFree(CellX, CellY, UpperHeight - 1);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight - 1);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight);
    } else if (Direction == 1) {
        EditResult = LevelVertexToHeightFree(CellX, CellY, UpperHeight - 1);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight - 1);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight);
    } else if (Direction == 2) {
        EditResult = LevelVertexToHeightFree(CellX, CellY, UpperHeight);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight - 1);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight - 1);
    } else if (Direction == 3) {
        EditResult = LevelVertexToHeightFree(CellX, CellY, UpperHeight);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight - 1);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight);
        if (EditResult == 0)
            EditResult = LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight - 1);
    }
    return EditResult;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00163030 */
void NEAR ResetMapLayers(void)
{
    uint8_t Col, Row;
    for (Row = 0; Row <= 250; Row++) {
        for (Col = 0; Col <= 250; Col++) {
            TerrainHeightMap[Col][Row] = 0;
            TerrainSlopeKindMap[Col][Row] = 16; /* flat */
            StructureTileKindMap[Col][Row] = 255;
            TerrainBaseKindMap[Col][Row] = 2; /* water */
            TileVisualVariantMap[Col][Row] = 0;
            TileOwnerIdMap[Col][Row] = 0;
            TileRatingMap[Col][Row] = 0;
        }
    }
    for (Row = 0; Row <= 250; Row++) {
        for (Col = 0; Col <= 125; Col++) {
            TileRegionIdHalfMap[Col][Row] = 0;
        }
    }
    HighestRegionId = 0;
    for (Row = 0; Row <= 125; Row++) {
        for (Col = 0; Col <= 125; Col++) {
            CoarseMapValues[Col][Row] = 127;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00163199 */
void RefreshTerrainTile(uint8_t X, uint8_t Y)
{
    if (IsValidMapPoint(X, Y))
        if (StructureTileKindMap[X][Y] == 255) {
            switch (GetMinCellHeight(X, Y)) {
                case 0:
                    TerrainBaseKindMap[X][Y] = WATER_TERRAIN;
                    break;
                case 1:
                    if (GetMaxCellHeight(X, Y) >= 3) {
                        TerrainBaseKindMap[X][Y] = GRASS_SAND_TERRAIN;
                        TileVisualVariantMap[X][Y] = 1;
                    } else
                        TerrainBaseKindMap[X][Y] = SAND_TERRAIN;
                    break;
                case 2:
                    if (GetMaxCellHeight(X, Y) >= 3) {
                        TerrainBaseKindMap[X][Y] = GRASS_SAND_TERRAIN;
                        TileVisualVariantMap[X][Y] = 0;
                    } else
                        TerrainBaseKindMap[X][Y] = SAND_TERRAIN;
                    break;
                default:
                    TerrainBaseKindMap[X][Y] = GRASS_TERRAIN;
                    break;
            }
            if (TerrainBaseKindMap[X][Y] != GRASS_SAND_TERRAIN)
                if (TileVisualVariantMap[X][Y] >=
                    (int)GroundFrames[TerrainSlopeTableOffsets[TerrainBaseKindMap[X][Y]] + TerrainSlopeKindMap[X][Y]]
                        .FrameCount)
                    TileVisualVariantMap[X][Y] = 0;
        }
}
#endif

/* the vertex height plus the slope kind's delta is the height at (X, Y); Delphi evaluates right operands first */
#define CORNER_FITS(Corner, X, Y)                                                                                      \
    (TerrainHeightMap[TileX][TileY] + SlopeCornerHeightDeltas[SlopeKind][Corner] == TerrainHeightMap[X][Y])

#ifdef SPLICE
/* ADDRESS: MAIN 0x001633bc */
void UpdateTerrainSlopesInRect(uint8_t FirstTileX, uint8_t FirstTileY, uint8_t LastTileX, uint8_t LastTileY)
{
    uint8_t SlopeKind;
    int TileX, TileY, LastY, LastX;
    LastY = LastTileY + 1;
    for (TileY = FirstTileY; TileY <= LastY; TileY++) {
        LastX = LastTileX + 1;
        for (TileX = FirstTileX; TileX <= LastX; TileX++) {
            SlopeKind = 0;
            while (!(CORNER_FITS(0, TileX, TileY - 1) && CORNER_FITS(1, TileX - 1, TileY - 1) &&
                     CORNER_FITS(2, TileX - 1, TileY)) &&
                   SlopeKind <= 18) {
                SlopeKind++;
            }
            if (SlopeKind > 18)
                TerrainSlopeKindMap[TileX][TileY] = SlopeKind;
            else
                TerrainSlopeKindMap[TileX][TileY] = SlopeKind;
            if (TerrainBaseKindMap[TileX][TileY] < FIRST_ROAD_TERRAIN)
                RefreshTerrainTile(TileX, TileY);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016354c */
void NEAR UpdateAllTerrainSlopes(void)
{
    uint8_t SlopeKind, TileX, TileY;
    for (TileY = 1; TileY <= 249; TileY++) {
        for (TileX = 1; TileX <= 249; TileX++) {
            if (GetMaxCellHeight(TileX, TileY) == 0) {
                TerrainSlopeKindMap[TileX][TileY] = 16; /* flat */
                TerrainBaseKindMap[TileX][TileY] = 2;   /* water */
            } else {
                SlopeKind = 0;
                while (!(CORNER_FITS(0, TileX, TileY - 1) && CORNER_FITS(1, TileX - 1, TileY - 1) &&
                         CORNER_FITS(2, TileX - 1, TileY)) &&
                       SlopeKind <= 18) {
                    SlopeKind++;
                }
                /* both arms store SlopeKind */
                if (SlopeKind > 18)
                    TerrainSlopeKindMap[TileX][TileY] = SlopeKind;
                else
                    TerrainSlopeKindMap[TileX][TileY] = SlopeKind;
                RefreshTerrainTile(TileX, TileY);
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016371e */
void NEAR SwapMapCells(int32_t *FirstCell, int32_t *SecondCell)
{
    int32_t SavedCell;
    SavedCell = *FirstCell;
    *FirstCell = *SecondCell;
    *SecondCell = SavedCell;
}
#endif

/* MapWorkspacePointers[Slot] as the TMapDataGrid it points to, at the chosen terrain preset */
#define PRESET(Slot) (((uint16_t (*)[5])MapWorkspacePointers[Slot])[TerrainPresetRow][TerrainPresetColumn])

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016375a */
/* the cell at (X, Y) from the centre of a polygon grid */
#define POLYGON_CENTRE(Grid) ((uint16_t (*)[101])(&(Grid)[50][50]))
#define EDGE_CELL(X, Y) POLYGON_CENTRE(TerrainPolygonMask)[X][Y]
#define SWAP_EDGE_ENDS() SwapMapCells(&POINT_BITS(EdgeStart), &POINT_BITS(EdgeEnd))
/* FRAME 30 */
void NEAR RasterizeTerrainPolygonEdge(TPoint EdgeStart, TPoint EdgeEnd, uint16_t Enclosing)
{
    int AxisIndex;
    double Slope, CrossAxis, Numerator;
    union {
        int32_t Difference;
        struct {
            int Unused, Last;
        } Loop;
    } Shared;
    (void)Enclosing;
    if (INT_ABS(EdgeEnd.Y - EdgeStart.Y) > INT_ABS(EdgeEnd.X - EdgeStart.X)) {
        if (EdgeStart.Y > EdgeEnd.Y)
            SWAP_EDGE_ENDS();
        Shared.Difference = EdgeEnd.X - EdgeStart.X;
        Numerator = Shared.Difference;
        Shared.Difference = EdgeEnd.Y - EdgeStart.Y;
        Slope = Numerator / Shared.Difference;
        CrossAxis = EdgeStart.X;
        EDGE_CELL(EdgeStart.X, EdgeStart.Y) = 1;
        Shared.Loop.Last = EdgeEnd.Y;
        for (AxisIndex = EdgeStart.Y + 1; AxisIndex <= Shared.Loop.Last; AxisIndex++) {
            CrossAxis = CrossAxis + Slope;
            POLYGON_CENTRE(TerrainPolygonMask)[ROUND(CrossAxis)][AxisIndex] = 1;
        }
    } else {
        if (EdgeStart.X > EdgeEnd.X)
            SWAP_EDGE_ENDS();
        Shared.Difference = EdgeEnd.Y - EdgeStart.Y;
        Numerator = Shared.Difference;
        Shared.Difference = EdgeEnd.X - EdgeStart.X;
        Slope = Numerator / Shared.Difference;
        CrossAxis = EdgeStart.Y;
        EDGE_CELL(EdgeStart.X, EdgeStart.Y) = 1;
        Shared.Loop.Last = EdgeEnd.X;
        for (AxisIndex = EdgeStart.X + 1; AxisIndex <= Shared.Loop.Last; AxisIndex++) {
            CrossAxis = CrossAxis + Slope;
            EDGE_CELL(AxisIndex, ROUND(CrossAxis)) = 1;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00163904 */
#define POLYGON_CELL(Grid) POLYGON_CENTRE(Grid)[OffsetX][OffsetY]
#define POLYGON_HEIGHT TerrainHeightMap[OffsetX + CenterX][OffsetY + CenterY]
#define RASTERIZE_EDGE(Start, End) RasterizeTerrainPolygonEdge(Start, End, ENCLOSING_FRAME)
void NEAR RaiseRandomTerrainPolygon(int CenterX, int CenterY, int Radius)
{
    TPoint MinusXMinusY, PlusXMinusY, MinusXPlusY, PlusXPlusY; /* corners */
    int FirstEdgeX, LastEdgeX;
    int OffsetX, OffsetY;
    int LastOuter, LastInner;
    Radius = MinInt32(Radius, 50);
    if (CenterX > Radius && CenterY > Radius && LAST_MAP_TILE - Radius > CenterX && LAST_MAP_TILE - Radius > CenterY) {
        LastOuter = Radius;
        for (OffsetX = -Radius; OffsetX <= LastOuter; OffsetX++) {
            LastInner = Radius;
            for (OffsetY = -Radius; OffsetY <= LastInner; OffsetY++) {
                POLYGON_CELL(TerrainPolygonMask) = 0;
                POLYGON_CELL(TerrainPolygonBackup) = POLYGON_HEIGHT;
            }
        }
        MinusXMinusY.X = LONG_NEGATED(Random(Radius) + 1);
        MinusXMinusY.Y = LONG_NEGATED(Random(Radius) + 1);
        PlusXMinusY.X = Random(Radius) + 1;
        PlusXMinusY.Y = LONG_NEGATED(Random(Radius) + 1);
        MinusXPlusY.X = LONG_NEGATED(Random(Radius) + 1);
        MinusXPlusY.Y = Random(Radius) + 1;
        PlusXPlusY.X = Random(Radius) + 1;
        PlusXPlusY.Y = Random(Radius) + 1;
        RASTERIZE_EDGE(MinusXMinusY, MinusXPlusY);
        RASTERIZE_EDGE(PlusXMinusY, PlusXPlusY);
        RASTERIZE_EDGE(MinusXMinusY, PlusXMinusY);
        RASTERIZE_EDGE(MinusXPlusY, PlusXPlusY);
        LastOuter = Radius;
        for (OffsetY = -Radius; OffsetY <= LastOuter; OffsetY++) { /* fills each row between its outermost edges */
            OffsetX = -Radius;
            while (POLYGON_CELL(TerrainPolygonMask) == 0 && OffsetX <= Radius)
                OffsetX++;
            if (OffsetX < Radius) {
                FirstEdgeX = OffsetX;
                OffsetX = Radius;
                while (POLYGON_CELL(TerrainPolygonMask) == 0 && OffsetX > FirstEdgeX)
                    OffsetX--;
                LastEdgeX = OffsetX;
                LastInner = LastEdgeX;
                for (OffsetX = FirstEdgeX; OffsetX <= LastInner; OffsetX++) {
                    POLYGON_CELL(TerrainPolygonMask) = 1;
                }
            }
        }
        LastOuter = Radius;
        for (OffsetX = -Radius; OffsetX <= LastOuter; OffsetX++) {
            LastInner = Radius;
            for (OffsetY = -Radius; OffsetY <= LastInner; OffsetY++) {
                do {
                } while (
                    ((int)(POLYGON_CELL(TerrainPolygonMask) + POLYGON_CELL(TerrainPolygonBackup)) > POLYGON_HEIGHT) &&
                    POLYGON_HEIGHT < MAXIMUM_HEIGHT &&
                    RaiseHeightWithinBounds(OffsetX + CenterX, OffsetY + CenterY) == 0);
            }
        }
    }
}
#undef POLYGON_CENTRE
#undef POLYGON_CELL
#undef POLYGON_HEIGHT
#undef RASTERIZE_EDGE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00163c5c */
/* a random value from the first of a terrain bound's columns up to the second */
#define RANDOM_BETWEEN(Row, Low, High)                                                                                 \
    (TerrainPathPointBounds[Row][Low] +                                                                                \
     (int32_t)Random(TerrainPathPointBounds[Row][High] - TerrainPathPointBounds[Row][Low]))
/* SegmentPercent of the way along the path segment, plus a random offset around zero */
#define SEGMENT_LENGTH(Axis) (PathPoints[PathIndex + 1].Axis - PathPoints[PathIndex].Axis)
#define JITTERED_PATH(Axis, JitterSlot)                                                                                \
    ((SEGMENT_LENGTH(Axis) * SegmentPercent / 100 + PathPoints[PathIndex].Axis) +                                      \
     (int32_t)Random(PRESET(JitterSlot)) - ((int)PRESET(9) / 2))
#define EXTRA_POLYGON_COORDINATE(Low, High)                                                                            \
    (TerrainPathPointBounds[12][Low] +                                                                                 \
     (TerrainPathPointBounds[12][High] - TerrainPathPointBounds[12][Low]) * (int32_t)Random(101) / 100)
void NEAR GenerateClosedPathTerrain(void)
{
    TPoint PathPoints[13];
    int SegmentPercent;
    uint16_t ExtraPolygonCount, PolygonX, PolygonY;
    int PathIndex, PolygonIndex, LastIndex;
    for (PathIndex = 0; PathIndex <= 11; PathIndex++) {
        PathPoints[PathIndex].X = RANDOM_BETWEEN(PathIndex, 0, 2);
        PathPoints[PathIndex].Y = RANDOM_BETWEEN(PathIndex, 1, 3);
    }
    PathPoints[12] = PathPoints[0];
    for (PathIndex = 0; PathIndex <= 11; PathIndex++) {
        LastIndex = PRESET(5);
        for (PolygonIndex = 1; PolygonIndex <= LastIndex; PolygonIndex++) {
            SegmentPercent = Random(101);
            PolygonX = JITTERED_PATH(X, 9);
            PolygonY = JITTERED_PATH(Y, 9);
            RaiseRandomTerrainPolygon(PolygonX, PolygonY, Random(PRESET(7)) + 1);
        }
        LastIndex = PRESET(6);
        for (PolygonIndex = 1; PolygonIndex <= LastIndex; PolygonIndex++) {
            SegmentPercent = Random(101);
            PolygonX = JITTERED_PATH(X, 10);
            PolygonY = JITTERED_PATH(Y, 10);
            RaiseRandomTerrainPolygon(PolygonX, PolygonY, Random(PRESET(8)) + 1);
        }
    }
    ExtraPolygonCount = Random(30) + 20;
    LastIndex = ExtraPolygonCount;
    for (PathIndex = 1; PathIndex <= LastIndex; PathIndex++) {
        RaiseRandomTerrainPolygon(EXTRA_POLYGON_COORDINATE(0, 2), EXTRA_POLYGON_COORDINATE(1, 3), Random(3) + 2);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016404c */
void NEAR ScatterTerrainPolygonsInCircle(int CenterX, int CenterY, int CircleRadius, int ScatterOdds,
                                         int PolygonRadiusLimit)
{
    int32_t RadiusSquared;
    int TileX, TileY, PolygonRadius, LastX, LastY;
    RadiusSquared = SquareInt32(CircleRadius);
    PolygonRadiusLimit = MinInt32(39, PolygonRadiusLimit);
    LastX = CenterX + CircleRadius;
    for (TileX = CenterX - CircleRadius; TileX <= LastX; TileX++) {
        LastY = CenterY + CircleRadius;
        for (TileY = CenterY - CircleRadius; TileY <= LastY; TileY++) {
            if (SquareInt32(TileX - CenterX) + SquareInt32(TileY - CenterY) <= RadiusSquared &&
                Random(ScatterOdds) == 0) {
                PolygonRadius = Random(PolygonRadiusLimit - 4) + 4;
                switch (PolygonRadius) {
                    case 1 ... 49:
                        RaiseRandomTerrainPolygon(TileX, TileY, PolygonRadius);
                        break;
                }
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016412c */
void NEAR GenerateCentralTerrain(void)
{
    ScatterTerrainPolygonsInCircle(125, 125, PRESET(2), PRESET(3), 35);
    ScatterTerrainPolygonsInCircle(Random(50) + 100, Random(50) + 100, PRESET(2) - 30, PRESET(4), 20);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001641b5 */
void NEAR GenerateScatteredTerrain(int CircleCount)
{
    int CircleIndex, LastCircle;
    LastCircle = CircleCount;
    for (CircleIndex = 1; CircleIndex <= LastCircle; CircleIndex++) {
        ScatterTerrainPolygonsInCircle(Random(200) + 25, Random(200) + 25, (int)PRESET(1) + (int32_t)Random(10),
                                       (int)PRESET(0) + (int32_t)Random(15), 15);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016424f */
/* the river graphic for each terrain base kind: 0 and 1, on a slope also 4 and 2 */
#define RIVER_GRAPHIC(Kind0, Kind1)                                                                                    \
    {                                                                                                                  \
        if (BaseKind == 0)                                                                                             \
            GraphicIndex = Kind0;                                                                                      \
        else if (BaseKind == 1)                                                                                        \
            GraphicIndex = Kind1;                                                                                      \
    }
#define SLOPE_RIVER_GRAPHIC(Kind0, Kind1, Kind4, Kind2)                                                                \
    {                                                                                                                  \
        if (BaseKind == 0)                                                                                             \
            GraphicIndex = Kind0;                                                                                      \
        else if (BaseKind == 1)                                                                                        \
            GraphicIndex = Kind1;                                                                                      \
        else if (BaseKind == 4)                                                                                        \
            GraphicIndex = Kind4;                                                                                      \
        else if (BaseKind == 2)                                                                                        \
            GraphicIndex = Kind2;                                                                                      \
    }
void NEAR AssignRiverTileGraphic(uint16_t TileY, uint16_t TileX, uint8_t IncomingDirection, uint8_t OutgoingDirection)
{
    uint8_t BaseKind, SlopeKind, GraphicIndex;
    BaseKind = TerrainBaseKindMap[TileX][TileY];
    SlopeKind = TerrainSlopeKindMap[TileX][TileY];
    GraphicIndex = 255;
    if (IncomingDirection == 0) {
        if (OutgoingDirection == 0) {
            if (SlopeKind == 16)
                RIVER_GRAPHIC(4, 5)
            else if (SlopeKind == 3)
                SLOPE_RIVER_GRAPHIC(25, 26, 27, 31)
        } else if (OutgoingDirection == 1)
            RIVER_GRAPHIC(12, 13)
        else if (OutgoingDirection == 3)
            RIVER_GRAPHIC(10, 11)
    } else if (IncomingDirection == 1) {
        if (OutgoingDirection == 0)
            RIVER_GRAPHIC(8, 9)
        else if (OutgoingDirection == 1) {
            if (SlopeKind == 16)
                RIVER_GRAPHIC(6, 7)
            else if (SlopeKind == 0)
                SLOPE_RIVER_GRAPHIC(16, 17, 18, 28)
        } else if (OutgoingDirection == 2)
            RIVER_GRAPHIC(10, 11)
    } else if (IncomingDirection == 2) {
        if (OutgoingDirection == 1)
            RIVER_GRAPHIC(14, 15)
        else if (OutgoingDirection == 2) {
            if (SlopeKind == 16)
                RIVER_GRAPHIC(4, 5)
            else if (SlopeKind == 1)
                SLOPE_RIVER_GRAPHIC(19, 20, 21, 29)
        } else if (OutgoingDirection == 3)
            RIVER_GRAPHIC(8, 9)
    } else if (IncomingDirection == 3) {
        if (OutgoingDirection == 0)
            RIVER_GRAPHIC(14, 15)
        else if (OutgoingDirection == 2)
            RIVER_GRAPHIC(12, 13)
        else if (OutgoingDirection == 3) {
            if (SlopeKind == 16)
                RIVER_GRAPHIC(6, 7)
            else if (SlopeKind == 2)
                SLOPE_RIVER_GRAPHIC(22, 23, 24, 30)
        }
    }
    if (GraphicIndex != 255) {
        StructureTileKindMap[TileX][TileY] = 255;
        TerrainBaseKindMap[TileX][TileY] = GraphicIndex + FIRST_RIVER_BRIDGE_TERRAIN;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164506 */
/* The failure test never passes: the loop ends at 1500 attempts, so a failed search returns 1 with the last cell. */
uint8_t NEAR ChooseRiverSourceCandidate(TPoint *SourceCell)
{
    uint16_t AttemptCount;
    AttemptCount = 0;
    do {
        AttemptCount++;
        SourceCell->X = Random(249) + 1;
        SourceCell->Y = Random(249) + 1;
    } while (AttemptCount < 1500 && GetMinCellHeight(SourceCell->X, SourceCell->Y) < 4);
    if (AttemptCount > 1500)
        return 0;
    return 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164560 */
void NEAR StepCellInCardinalDirection(TPoint *Cell, uint8_t Direction)
{
    if (Direction == 0)
        Cell->Y++;
    else if (Direction == 1)
        Cell->X++;
    else if (Direction == 2)
        Cell->Y--;
    else if (Direction == 3)
        Cell->X--;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016459a */
#define LOWEST_RIVER_SOURCE_HEIGHT 3
uint16_t NEAR FlattenRiverSourcePair(TPoint SourceCell, TPoint AdjacentCell, uint8_t UnusedDirection)
{
    uint8_t SharedHeight;
    uint16_t EditResult;
    SharedHeight = MinInt32((uint16_t)GetMinCellHeight(SourceCell.X, SourceCell.Y),
                            (uint16_t)GetMinCellHeight(AdjacentCell.X, AdjacentCell.Y));
    if (SharedHeight >= LOWEST_RIVER_SOURCE_HEIGHT) {
        EditResult = LevelCellCornersToHeight(SourceCell.Y, SourceCell.X, SharedHeight);
        if (EditResult == 0)
            EditResult = LevelCellCornersToHeight(AdjacentCell.Y, AdjacentCell.X, SharedHeight);
        if (EditResult == 0)
            return 0;
        return 1;
    }
    return 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164618 */
#define CARDINAL_DIRECTION_COUNT 4
#define FIRST_RIVER_SOURCE_TERRAIN 87 /* two for each direction */
uint16_t NEAR PlaceRiverSourcePair(TPoint *RiverCell, uint8_t *Direction)
{
    uint16_t Result;
    TPoint AdjacentCell;
    *Direction = Random(CARDINAL_DIRECTION_COUNT);
    AdjacentCell = *RiverCell;
    StepCellInCardinalDirection(&AdjacentCell, *Direction);
    if (FlattenRiverSourcePair(*RiverCell, AdjacentCell, *Direction) == 0) {
        StructureTileKindMap[RiverCell->X][RiverCell->Y] = 255;
        StructureTileKindMap[AdjacentCell.X][AdjacentCell.Y] = 255;
        TerrainBaseKindMap[RiverCell->X][RiverCell->Y] = *Direction * 2 + FIRST_RIVER_SOURCE_TERRAIN;
        TerrainBaseKindMap[AdjacentCell.X][AdjacentCell.Y] = *Direction * 2 + (FIRST_RIVER_SOURCE_TERRAIN + 1);
        *RiverCell = AdjacentCell;
        StepCellInCardinalDirection(RiverCell, *Direction);
        Result = 0;
    } else
        Result = 1;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016470c */
uint16_t NEAR SumCellCornerHeights(int TileX, int TileY)
{ /* the sum of the four vertices; Delphi evaluates right operands first */
    return TerrainHeightMap[TileX - 1][TileY - 1] +
           (TerrainHeightMap[TileX][TileY] + TerrainHeightMap[TileX][TileY - 1] + TerrainHeightMap[TileX - 1][TileY]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164786 */
uint8_t NEAR HasAdjacentRiverTile(int TileX, int TileY)
{
    /* Delphi loads each column index into DX first */
    if (TerrainBaseKindMap[TileX - 1][TileY] >= FIRST_RIVER_BRIDGE_TERRAIN ||
        TerrainBaseKindMap[TileX + 1][TileY] >= FIRST_RIVER_BRIDGE_TERRAIN ||
        TerrainBaseKindMap[TileX][TileY - 1] >= FIRST_RIVER_BRIDGE_TERRAIN ||
        TerrainBaseKindMap[TileX][TileY + 1] >= FIRST_RIVER_BRIDGE_TERRAIN)
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001647ff */
int NEAR CountAdjacentRiverTiles(int TileY, int TileX)
{
    uint16_t AdjacentCount;
    AdjacentCount = 0;
    if (TerrainBaseKindMap[TileX - 1][TileY] >= FIRST_RIVER_BRIDGE_TERRAIN)
        AdjacentCount++;
    if (TerrainBaseKindMap[TileX][TileY - 1] >= FIRST_RIVER_BRIDGE_TERRAIN)
        AdjacentCount++;
    if (TerrainBaseKindMap[TileX + 1][TileY] >= FIRST_RIVER_BRIDGE_TERRAIN)
        AdjacentCount++;
    if (TerrainBaseKindMap[TileX][TileY + 1] >= FIRST_RIVER_BRIDGE_TERRAIN)
        AdjacentCount++;
    return AdjacentCount;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164885 */
#define BLOCKED_HEIGHT_SCORE 0xFFFF
uint16_t NEAR GetRiverCandidateHeightScore(int CandidateX, int CandidateY, uint16_t Enclosing)
{
    uint16_t HeightScore;
    if (CandidateX >= 1 && CandidateY >= 1 && CandidateX <= 249 && CandidateY <= 249) {
        if (HasAdjacentRiverTile(CandidateX, CandidateY))
            HeightScore = BLOCKED_HEIGHT_SCORE;
        else
            HeightScore = SumCellCornerHeights(CandidateX, CandidateY);
    } else
        HeightScore = BLOCKED_HEIGHT_SCORE;
    return HeightScore;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001648d7 */
#define BLOCK(Try, Score)                                                                                              \
    Try = 0;                                                                                                           \
    Score = BLOCKED_HEIGHT_SCORE
#define SAMPLED(Operation, Coordinate) Operation(SampleDistance, Coordinate)
/* compares ever farther tiles until one direction has the lowest ground */
uint8_t NEAR ChooseRiverDirectionByHeight(int TileY, int TileX, uint8_t IncomingDirection)
{
    uint8_t Result;
    uint16_t MinusYScore, MinusXScore, PlusYScore, PlusXScore;
    uint16_t TryMinusY, TryMinusX, TryPlusY, TryPlusX;
    uint16_t BestScore, SampleDistance;
    TryMinusY = 1;
    TryMinusX = 1;
    TryPlusY = 1;
    TryPlusX = 1;
    switch (IncomingDirection) {
        case 0:
            BLOCK(TryMinusY, MinusYScore);
            break;
        case 1:
            BLOCK(TryMinusX, MinusXScore);
            break;
        case 2:
            BLOCK(TryPlusY, PlusYScore);
            break;
        case 3:
            BLOCK(TryPlusX, PlusXScore);
            break;
    }
    SampleDistance = 1;
    do {
        if (TryMinusY == 1)
            MinusYScore = GetRiverCandidateHeightScore(TileX, SAMPLED(LONG_DIFFERENCE, TileY), ENCLOSING_FRAME);
        if (TryMinusX == 1)
            MinusXScore = GetRiverCandidateHeightScore(SAMPLED(LONG_DIFFERENCE, TileX), TileY, ENCLOSING_FRAME);
        if (TryPlusY == 1)
            PlusYScore = GetRiverCandidateHeightScore(TileX, SAMPLED(LONG_SUM, TileY), ENCLOSING_FRAME);
        if (TryPlusX == 1)
            PlusXScore = GetRiverCandidateHeightScore(SAMPLED(LONG_SUM, TileX), TileY, ENCLOSING_FRAME);
        BestScore = MinInt32(MinusYScore, MinInt32(MinusXScore, MinInt32(PlusYScore, PlusXScore)));
        if (MinusYScore > BestScore) {
            BLOCK(TryMinusY, MinusYScore);
        }
        if (MinusXScore > BestScore) {
            BLOCK(TryMinusX, MinusXScore);
        }
        if (PlusXScore > BestScore) {
            BLOCK(TryPlusX, PlusXScore);
        }
        if (PlusYScore > BestScore) {
            BLOCK(TryPlusY, PlusYScore);
        }
        SampleDistance++;
    } while (TryMinusX + TryMinusY + TryPlusY + TryPlusX > 1);
    if (TryMinusX == 1)
        Result = 3;
    if (TryMinusY == 1)
        Result = 2;
    if (TryPlusY == 1)
        Result = 0;
    if (TryPlusX == 1)
        Result = 1;
    return Result;
}
#undef BLOCK
#undef SAMPLED
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164a7d */
uint16_t NEAR AdvanceRiverOneTile(TPoint *RiverCell, uint8_t *IncomingDirection)
{
    uint8_t EntryHeight, CandidateHeight, NextDirection;
    uint16_t EditResult;
    switch (*IncomingDirection) {
        case 0:
        case 1:
            EntryHeight = TerrainHeightMap[RiverCell->X - 1][RiverCell->Y - 1];
            break;
        case 2:
        case 3:
            EntryHeight = TerrainHeightMap[RiverCell->X][RiverCell->Y];
            break;
    }
    if (GetMaxCellHeight(RiverCell->X, RiverCell->Y) > EntryHeight)
        CandidateHeight = EntryHeight;
    else
        CandidateHeight = MaxInt32(0, EntryHeight - 1);
    EditResult = 0;
    if (CandidateHeight == EntryHeight) {
        EditResult = LevelCellCornersToHeight(RiverCell->Y, RiverCell->X, EntryHeight);
        if (EditResult == 0)
            NextDirection = ChooseRiverDirectionByHeight(RiverCell->Y, RiverCell->X, *IncomingDirection);
    } else {
        EditResult = SetDirectionalCellSlope(RiverCell->Y, RiverCell->X, EntryHeight, *IncomingDirection);
        NextDirection = *IncomingDirection;
    }
    if (EditResult == 0) {
        if (CountAdjacentRiverTiles(RiverCell->Y, RiverCell->X) > 1)
            EditResult = 1;
        else {
            AssignRiverTileGraphic(RiverCell->Y, RiverCell->X, *IncomingDirection, NextDirection);
            switch (NextDirection) {
                case 0:
                    RiverCell->Y++;
                    break;
                case 1:
                    RiverCell->X++;
                    break;
                case 2:
                    RiverCell->Y--;
                    break;
                case 3:
                    RiverCell->X--;
                    break;
            }
            *IncomingDirection = NextDirection;
        }
    }
    return EditResult;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164bea */
int8_t NEAR GetOppositeCardinalDirection(uint8_t Direction)
{
    return (Direction + 2) % 4;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164c06 */
/* Nested in EraseFailedRiver. */
uint16_t NEAR StepToAdjacentRiverTileForErasure(TPoint *CurrentCell, uint16_t Enclosing)
{
    uint16_t Result;
    Result = 0;
    if (TerrainBaseKindMap[CurrentCell->X][CurrentCell->Y - 1] >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->Y--;
    else if (TerrainBaseKindMap[CurrentCell->X - 1][CurrentCell->Y] >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->X--;
    else if (TerrainBaseKindMap[CurrentCell->X][CurrentCell->Y + 1] >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->Y++;
    else if (TerrainBaseKindMap[CurrentCell->X + 1][CurrentCell->Y] >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->X++;
    else
        Result = 1;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164cb1 */
void NEAR EraseFailedRiver(TPoint RiverCell, uint8_t Direction)
{
    uint16_t EraseResult;
    StepCellInCardinalDirection(&RiverCell, GetOppositeCardinalDirection(Direction));
    if (TerrainBaseKindMap[RiverCell.X][RiverCell.Y] >= FIRST_RIVER_BRIDGE_TERRAIN)
        RefreshTerrainTile(RiverCell.X, RiverCell.Y);
    EraseResult = StepToAdjacentRiverTileForErasure(&RiverCell, ENCLOSING_FRAME);
    for (;;) {
        if (EraseResult != 0)
            break;
        RefreshTerrainTile(RiverCell.X, RiverCell.Y);
        EraseResult = StepToAdjacentRiverTileForErasure(&RiverCell, ENCLOSING_FRAME);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164d19 */
void NEAR GenerateSingleRiver(void)
{
    TPoint RiverCell;
    uint8_t Direction;
    uint16_t RiverResult;
    if (ChooseRiverSourceCandidate(&RiverCell)) {
        RiverResult = PlaceRiverSourcePair(&RiverCell, &Direction);
        if (RiverResult == 0) {
            do
                RiverResult = AdvanceRiverOneTile(&RiverCell, &Direction);
            while (GetMaxCellHeight(RiverCell.X, RiverCell.Y) != 0 && RiverResult == 0);
            if (RiverResult != 0)
                EraseFailedRiver(RiverCell, Direction);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164d79 */
void NEAR GenerateRivers(uint16_t RiverCount)
{
    uint16_t RiverIndex;
    uint16_t Last;
    Last = RiverCount;
    for (RiverIndex = 1; RiverIndex <= Last; RiverIndex++) {
        GenerateSingleRiver();
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164dae */
void NEAR PopulateTerrainVariantsAndPalmTrees(void)
{
    uint8_t Col, Row;
    for (Row = 1; Row <= LAST_INTERIOR_TILE; Row++) {
        for (Col = 1; Col <= LAST_INTERIOR_TILE; Col++) {
            if (TerrainBaseKindMap[Col][Row] == GRASS_TERRAIN || TerrainBaseKindMap[Col][Row] == SAND_TERRAIN ||
                TerrainBaseKindMap[Col][Row] == GRASS_SAND_TERRAIN) {
                if (TerrainBaseKindMap[Col][Row] != GRASS_SAND_TERRAIN) {
                    if (TerrainSlopeKindMap[Col][Row] == 16)
                        switch (Random(6)) {
                            case 0:
                            case 1:
                            case 2:
                                TileVisualVariantMap[Col][Row] = 0;
                                break;
                            case 3:
                                TileVisualVariantMap[Col][Row] = 1;
                                break;
                            case 4:
                                TileVisualVariantMap[Col][Row] = 2;
                                break;
                            case 5:
                                TileVisualVariantMap[Col][Row] = 3;
                                break;
                        }
                    else {
                        TileVisualVariantMap[Col][Row] = Random(2);
                    }
                }
                if (StructureTileKindMap[Col][Row] == 255)
                    if (Random(100) < InitialPalmTreeChance) {
                        StructureTileKindMap[Col][Row] = PALM_TREE_TILE_KIND;
                        TileVisualVariantMap[Col][Row] =
                            (TileVisualVariantMap[Col][Row] *
                             TileRenderDefinitionsPtr[PALM_TREE_TILE_KIND].FramePeriod) +
                            (int32_t)Random(TileRenderDefinitionsPtr[PALM_TREE_TILE_KIND].VariantCount);
                    }
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164fd1 */
/* a cell's height times four less its four neighbours', the last subtracted read first */
#define HEIGHT_ABOVE_NEIGHBOURS(X, Y)                                                                                  \
    (TerrainHeightMap[X][Y] * 4 - TerrainHeightMap[(X) - 1][Y] - TerrainHeightMap[X][(Y) - 1] -                        \
     TerrainHeightMap[(X) + 1][Y] - TerrainHeightMap[X][(Y) + 1])
void NEAR SmoothTerrainHeights(void)
{
    int HeightAboveNeighbours;
    uint16_t TileX, TileY;
    for (TileX = 1; TileX <= 249; TileX++) {
        for (TileY = 1; TileY <= 249; TileY++) {
            HeightAboveNeighbours = HEIGHT_ABOVE_NEIGHBOURS(TileX, TileY);
            if (HeightAboveNeighbours >= 3)
                LowerHeightAboveZero(TileX, TileY);
            else if (HeightAboveNeighbours <= -3)
                RaiseHeightWithinBounds(TileX, TileY);
        }
    }
    for (TileX = 249; TileX >= 1; TileX--) {
        for (TileY = 249; TileY >= 1; TileY--) {
            HeightAboveNeighbours = HEIGHT_ABOVE_NEIGHBOURS(TileX, TileY);
            if (HeightAboveNeighbours >= 3)
                LowerHeightAboveZero(TileX, TileY);
            else if (HeightAboveNeighbours <= -3)
                RaiseHeightWithinBounds(TileX, TileY);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016517b */
#define WATER_WITHOUT_EFFECT_SLOPE 16
/* Nested in ApplyInitialCoarseMapEffects. */
void NEAR ApplyInitialCoarseCellEffects(uint8_t TileX, uint8_t TileY, uint16_t Enclosing)
{
    if (TerrainBaseKindMap[TileX][TileY] >= FIRST_RIVER_BRIDGE_TERRAIN)
        ScaleCoarseMapAtPoint(TileX, TileY, 112);
    if (TerrainBaseKindMap[TileX][TileY] == WATER_TERRAIN)
        if (TerrainSlopeKindMap[TileX][TileY] != WATER_WITHOUT_EFFECT_SLOPE)
            ScaleCoarseMapAtPoint(TileX, TileY, 108);
    if (TerrainBaseKindMap[TileX][TileY] == SAND_TERRAIN)
        if (TerrainHeightMap[TileX][TileY] <= 1)
            ScaleCoarseMapAtPoint(TileX, TileY, 101);
    if (StructureTileKindMap[TileX][TileY] != 255)
        ApplyTileCoarseMapEffect(TileX, TileY, StructureTileKindMap[TileX][TileY], 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001652a4 */
void NEAR ApplyInitialCoarseMapEffects(void)
{
    uint8_t ScanTileX, ScanTileY;
    for (ScanTileX = 0; ScanTileX <= LAST_MAP_TILE; ScanTileX++) {
        for (ScanTileY = 0; ScanTileY <= LAST_MAP_TILE; ScanTileY++) {
            ApplyInitialCoarseCellEffects(ScanTileX, ScanTileY, ENCLOSING_FRAME);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001652d4 */
#define PROGRESS_FORM ((TWasNunForm *)MapWorkspacePointers[15]) /* TerrainProgressSlot */
/* one generation step, then the progress bar; one statement, as asmopt.py takes a call on its own line for a join */
#define PROGRESS_STEP(Step, Percent)                                                                                   \
    Step;                                                                                                              \
    UpdateProgressPercent(Percent, PROGRESS_FORM)
#define TERRAIN_POLYGON_BYTES 0x4FB2
void InitializeMapTerrain(void)
{
    if (BackgroundFormPtr->LoadMapFlag != 0 || BackgroundFormPtr->ScenarioModeFlag != 0) {
        ShowProgressMessage(3, PROGRESS_FORM);
        PROGRESS_STEP(ResetMapLayers(), 100);
    } else {
        ShowProgressMessage(1, PROGRESS_FORM);
        PROGRESS_STEP(ResetMapLayers(), 5);
        MapWorkspacePointers[13] = GetMem(TERRAIN_POLYGON_BYTES);
        MapWorkspacePointers[14] = GetMem(TERRAIN_POLYGON_BYTES);
        switch (TerrainGeneratorMode) {
            case 0:
                GenerateClosedPathTerrain();
                break;
            case 1:
                GenerateScatteredTerrain(20);
                break;
            case 2:
                GenerateCentralTerrain();
                break;
        }
        FreeMem(MapWorkspaceGrids[13], TERRAIN_POLYGON_BYTES);
        PROGRESS_STEP(FreeMem(MapWorkspaceGrids[14], TERRAIN_POLYGON_BYTES), 26);
        PROGRESS_STEP(SmoothTerrainHeights(), 32);
        PROGRESS_STEP(UpdateAllTerrainSlopes(), 48);
        PROGRESS_STEP(PopulateTerrainVariantsAndPalmTrees(), 51);
        PROGRESS_STEP(GenerateRivers(GeneratedRiverCountBytes), 70);
        PROGRESS_STEP(RebuildLandRegions(), 74);
        PROGRESS_STEP(ApplyInitialCoarseMapEffects(), 100);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001653fe */
#define LEVEL_BOTH_POINTS(Height)                                                                                      \
    LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, Height, Actor, &Cost);                                     \
    LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, Height, Actor, &Cost)
#define IS_AT_HEIGHT(Point, Height) RIGHT_FIRST(_CX, TerrainHeightMap[Point.X][Point.Y], ==, Height)
uint8_t TryLevelTerrainEdge(int Y, int X, uint8_t Direction, uint8_t Actor)
{ /* levels the two vertices of the tile edge facing Direction, then one step beyond if the tile stays uneven */
    TPoint FirstPoint, SecondPoint;
    uint8_t BaseHeight;
    int32_t Cost;
    uint8_t Outcome;
    if (X > 0 && X < 250 && Y > 0 && Y < 250) {
        POINT_BITS(FirstPoint) = MAKE_LONG(X, Y);
        POINT_BITS(SecondPoint) = MAKE_LONG(X, Y);
        if (Direction == 1) {
            BaseHeight = TerrainHeightMap[X - 1][Y];
            SecondPoint.Y--;
        } else if (Direction == 0) {
            BaseHeight = TerrainHeightMap[X][Y - 1];
            FirstPoint.X--;
        } else if (Direction == 2) {
            BaseHeight = TerrainHeightMap[X][Y];
            FirstPoint.X--;
            FirstPoint.Y--;
            SecondPoint.Y--;
        } else if (Direction == 3) {
            BaseHeight = TerrainHeightMap[X][Y];
            FirstPoint.X--;
            SecondPoint.X--;
            SecondPoint.Y--;
        }
        LEVEL_BOTH_POINTS(BaseHeight);
        if (GetMinCellHeight(X, Y) == GetMaxCellHeight(X, Y))
            Outcome = 1;
        else if (GetMinCellHeight(X, Y) < BaseHeight) {
            LEVEL_BOTH_POINTS(BaseHeight - 1);
            if (IS_AT_HEIGHT(FirstPoint, BaseHeight - 1) && IS_AT_HEIGHT(SecondPoint, BaseHeight - 1))
                Outcome = 1;
            else
                Outcome = 0;
        } else {
            LEVEL_BOTH_POINTS(BaseHeight + 1);
            if (IS_AT_HEIGHT(FirstPoint, BaseHeight + 1) && IS_AT_HEIGHT(SecondPoint, BaseHeight + 1))
                Outcome = 1;
            else
                Outcome = 0;
        }
    } else
        Outcome = 0;
    return Outcome;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00165653 */
#define MAP_FILE ENCLOSING_LOCAL(Enclosing, 256) /* LoadMapDataGrids' MapFile */
void NEAR ReadMapDataGrid(uint16_t (*Grid)[5], uint16_t Enclosing)
{
    uint16_t Row, Column;
    for (Row = 0; Row <= 4; Row++) {
        for (Column = 0; Column <= 4; Column++) {
            Grid[Row][Column] = ReadInteger(MAP_FILE);
            ReadEnd(MAP_FILE);
        }
        ReadLnEnd(MAP_FILE);
    }
    ReadLnEnd(MAP_FILE);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001656ce */
#define READ_GRID(Slot) ReadMapDataGrid((uint16_t (*)[5])MapWorkspacePointers[Slot], ENCLOSING_FRAME)
void NEAR LoadMapDataGrids(void)
{
    uint8_t MapFile[256];
    uint8_t Temp[256];
    AssignText(MapFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x56C1)), Temp)); /* Maperste.dat */
    ResetText(MapFile);
    ReadLnEnd(MapFile);
    READ_GRID(0);
    READ_GRID(1);
    READ_GRID(2);
    READ_GRID(3);
    READ_GRID(4);
    READ_GRID(5);
    READ_GRID(6);
    READ_GRID(7);
    READ_GRID(8);
    READ_GRID(9);
    READ_GRID(10);
    CloseText(MapFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00165788 */
#define MAP_DATA_GRID_BYTES 50
void InitializeMapDataGrids(void)
{
    MapWorkspacePointers[0] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[1] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[2] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[3] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[4] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[5] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[6] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[7] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[8] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[9] = GetMem(MAP_DATA_GRID_BYTES);
    MapWorkspacePointers[10] = GetMem(MAP_DATA_GRID_BYTES);
    LoadMapDataGrids();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016582a */
void ReleaseMapDataGrids(void)
{ /* ScatterOddsSlot (0) .. SecondaryPolygonJitterSlot (10), SizeOf(TMapDataGrid) = 50 */
    FreeMem(MapWorkspaceGrids[0], 50);
    FreeMem(MapWorkspaceGrids[1], 50);
    FreeMem(MapWorkspaceGrids[2], 50);
    FreeMem(MapWorkspaceGrids[3], 50);
    FreeMem(MapWorkspaceGrids[4], 50);
    FreeMem(MapWorkspaceGrids[5], 50);
    FreeMem(MapWorkspaceGrids[6], 50);
    FreeMem(MapWorkspaceGrids[7], 50);
    FreeMem(MapWorkspaceGrids[8], 50);
    FreeMem(MapWorkspaceGrids[9], 50);
    FreeMem(MapWorkspaceGrids[10], 50);
}
#endif
