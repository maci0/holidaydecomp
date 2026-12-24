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
#define RISES_BY_TWO(LowX, LowY, HighX, HighY)                                                                         \
    (RIGHT_FIRST(_CX, MAP_CELL(TerrainHeightMap, HighX, HighY), -, MAP_CELL(TerrainHeightMap, LowX, LowY)) == 2)
#define LEVELS_BELOW(Distance) (UNFOLDED(UNFOLDED(Distance) - 1) - 1)
#define HEIGHT_EXCEEDS(X, Y, Distance) RIGHT_FIRST(_CX, MAP_CELL(TerrainHeightMap, X, Y), >, LEVELS_BELOW(Distance))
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
    RedrawMapBetweenPoints(L.Bounds.FirstX, L.Bounds.FirstY, L.Bounds.LastX + 1, L.Bounds.LastY + 1);                  \
    RefreshOverviewMapArea(L.Bounds.FirstX, L.Bounds.FirstY, L.Bounds.LastX + 1, L.Bounds.LastY + 1, OverviewMapFormPtr)
/* the cell of a grid centred on the edited vertex, Y evaluated first */
#ifdef __BORLANDC__
#define EDIT_CELL(Grid, X, Y) ((uint8_t *)(Grid)[(_DX = (Y), (X))] + _DX)[EDIT_RADIUS * EDIT_GRID_SPAN + EDIT_RADIUS]
#else
#define EDIT_CELL(Grid, X, Y) (Grid)[(X) + EDIT_RADIUS][(Y) + EDIT_RADIUS]
#endif
#define EDIT_GRID_BYTES (EDIT_GRID_SPAN * EDIT_GRID_SPAN)
typedef struct {
    uint8_t X, Y;
} TRaisedCell;
typedef struct {
    uint16_t Count;
    TRaisedCell Cells[80];
} TRaisedCellQueue;
#define RAISED_CELL(Queue, Index) ((TRaisedCell *)(Queue))[Index] /* from 1 */
#ifdef __BORLANDC__                                               /* the index scaled first */
#define QUEUED_CELL(Queue, Index) (*(TRaisedCell *)(_AX = (Index) * sizeof(TRaisedCell), (uint8_t *)(Queue) + _AX))
#else
#define QUEUED_CELL(Queue, Index) RAISED_CELL(Queue, Index)
#endif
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
#define TERRAIN_BASE_AT(X, Y) MAP_CELL(TerrainBaseKindMap, X, Y)
#define STEEP(LowX, LowY, HighX, HighY)                                                                                \
    (RIGHT_FIRST(_CX, EDIT_CELL(EditHeights, HighX, HighY), -, EDIT_CELL(EditHeights, LowX, LowY)) == 2)
#define LOAD_EDIT_CELL(X, Y)                                                                                           \
    _CL = MAP_CELL(TerrainHeightMap, (X) + L.ScanX, (Y) + L.ScanY);                                                    \
    EDIT_CELL(EditHeights, L.ScanX, L.ScanY) = _CL;                                                                    \
    _CL = MAP_CELL(StructureTileKindMap, (X) + L.ScanX, (Y) + L.ScanY);                                                \
    EDIT_CELL(EditStructures, L.ScanX, L.ScanY) = _CL
#define STORE_EDIT_CELL(X, Y)                                                                                          \
    _CL = EDIT_CELL(EditHeights, L.ScanX - (X), L.ScanY - (Y));                                                        \
    MAP_CELL(TerrainHeightMap, L.ScanX, L.ScanY) = _CL;                                                                \
    _CL = EDIT_CELL(EditStructures, L.ScanX - (X), L.ScanY - (Y));                                                     \
    MAP_CELL(StructureTileKindMap, L.ScanX, L.ScanY) = _CL
#define UPDATE_EDITED_SLOPES()                                                                                         \
    UpdateTerrainSlopesInRect(L.Bounds.FirstX, L.Bounds.FirstY, L.Bounds.LastX, L.Bounds.LastY)

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00160002 */
void NEAR RaiseHeightRecursive(uint16_t X, uint16_t Y, uint16_t Enclosing)
{
    MAP_CELL(TerrainHeightMap, X, Y)++;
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00160130 */
/* FRAME 2 */
uint16_t NEAR RaiseHeightWithinBounds(int VertexX, int VertexY)
{
    uint16_t Result;
    if (MAP_CELL(TerrainHeightMap, VertexX, VertexY) < MAXIMUM_HEIGHT &&
        !HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexX) && !HEIGHT_EXCEEDS(VertexX, VertexY, VertexY) &&
        !HEIGHT_EXCEEDS(VertexX, VertexY, VertexX) && !HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexY)) {
        RaiseHeightRecursive(VertexX, VertexY, ENCLOSING_FRAME);
        Result = 0;
    } else
        Result = 1;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001601f0 */
/* FRAME 6 */
uint8_t NEAR IsRaisedTerrainCellQueued(uint8_t CellX, uint8_t CellY, uint16_t Enclosing)
{
    struct {
        uint8_t Unused, Found;
        uint16_t QueueIndex;
        uint8_t Unused2, Result;
    } L;
    L.QueueIndex = 1;
    L.Found = 0;
    while (L.QueueIndex <= RAISED_CELLS(Enclosing)->Count && L.Found == 0) {
        if (QUEUED_CELL(RAISED_CELLS(Enclosing), L.QueueIndex).X == CellX &&
            QUEUED_CELL(RAISED_CELLS(Enclosing), L.QueueIndex).Y == CellY) {
            L.Result = 1;
            L.Found = 1;
        } else
            L.QueueIndex++;
    }
    L.Result = L.Found;
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0016025b */
/* FRAME 4 */
void NEAR EnqueueRaisedTerrainCell(uint16_t CellX, uint16_t CellY, uint16_t Enclosing)
{
    TRaisedCellQueue *With;
    With = ENCLOSING_VALUE(TRaisedCellQueue *, Enclosing, -12);
    With->Count++;
    _DL = CellX;
    RAISED_CELL(With, With->Count).X = _DL;
    _DL = CellY;
    RAISED_CELL(With, With->Count).Y = _DL;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00160291 */
#define EDIT OUTER_FRAME(Enclosing)
#define TERRAIN_BASE TERRAIN_BASE_AT(OffsetX + PRICED_X(EDIT), OffsetY + PRICED_Y(EDIT))
/* FRAME 4 */
uint16_t NEAR ValidateRaiseTerrainCell(int OffsetX, int OffsetY, uint16_t Enclosing)
{
    uint16_t Result, CellStatus;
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
        if (MAP_CELL(PrimaryActorTileStateMap, OffsetX + PRICED_X(EDIT), OffsetY + PRICED_Y(EDIT)) != 255)
            CellStatus = STATUS_ACTOR_IN_WAY;
    if (CellStatus != 0) {
        FAILURE_X(EDIT) = OffsetX + PRICED_X(EDIT);
        FAILURE_Y(EDIT) = OffsetY + PRICED_Y(EDIT);
    }
    Result = CellStatus;
    return Result;
}
#undef EDIT
#undef TERRAIN_BASE
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001603fa */
void NEAR PropagateTerrainRaise(int OffsetX, int OffsetY, uint16_t Enclosing)
{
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0016069f */
/* FRAME 24 */
uint16_t RaiseTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost)
{
    struct {
        int LastY, LastX, ScanY, ScanX;
        TEditBounds Bounds;
        TRaisedCellQueue *RaisedCells;
        TPoint Failure;
        uint16_t EditResult, Result;
    } L;
    L.RaisedCells = GetMem(sizeof(TRaisedCellQueue));
    L.RaisedCells->Count = 0;
    L.Failure.X = X;
    L.Failure.Y = Y;
    L.EditResult = 0;
    *EditCost = 0;
    if (IsValidMapPoint(X, Y)) {
        if (MAP_CELL(TerrainHeightMap, X, Y) >= MAXIMUM_HEIGHT)
            L.EditResult = STATUS_MAXIMUM_HEIGHT;
        else if (HEIGHT_EXCEEDS(X, Y, LAST_MAP_TILE - X))
            L.EditResult = STATUS_NEAR_SOUTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(X, Y, Y))
            L.EditResult = STATUS_NEAR_NORTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(X, Y, X))
            L.EditResult = STATUS_NEAR_NORTH_WEST_EDGE;
        else if (HEIGHT_EXCEEDS(X, Y, LAST_MAP_TILE - Y))
            L.EditResult = STATUS_NEAR_SOUTH_WEST_EDGE;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (L.ScanX = -EDIT_RADIUS;; L.ScanX++) {
                for (L.ScanY = -EDIT_RADIUS;; L.ScanY++) {
                    if (UNFOLDED(X + L.ScanX) >= 0 && X + L.ScanX <= LAST_MAP_TILE && UNFOLDED(Y + L.ScanY) >= 0 &&
                        Y + L.ScanY <= LAST_MAP_TILE) {
                        LOAD_EDIT_CELL(X, Y);
                    } else {
                        EDIT_CELL(EditHeights, L.ScanX, L.ScanY) = 0;
                        EDIT_CELL(EditStructures, L.ScanX, L.ScanY) = 255;
                    }
                    if (L.ScanY == EDIT_RADIUS)
                        break;
                }
                if (L.ScanX == EDIT_RADIUS)
                    break;
            }
            L.Bounds.FirstX = X;
            L.Bounds.LastX = X;
            L.Bounds.FirstY = Y;
            L.Bounds.LastY = Y;
            PropagateTerrainRaise(0, 0, ENCLOSING_FRAME);
            if (ActorIndex == ACTIVE_COMPANY)
                if (GetActorBalance(ActorIndex) < *EditCost)
                    L.EditResult = STATUS_PLAYER_CANNOT_AFFORD;
            if (L.EditResult == 0) {
                L.LastX = MinInt32(LAST_MAP_TILE, X + EDIT_RADIUS);
                L.ScanX = MaxInt32(0, X - EDIT_RADIUS);
                if (L.ScanX <= L.LastX)
                    for (;; L.ScanX++) {
                        L.LastY = MinInt32(LAST_MAP_TILE, Y + EDIT_RADIUS);
                        L.ScanY = MaxInt32(0, Y - EDIT_RADIUS);
                        if (L.ScanY <= L.LastY)
                            for (;; L.ScanY++) {
                                STORE_EDIT_CELL(X, Y);
                                if (MAP_CELL(TerrainHeightMap, L.ScanX, L.ScanY) == 1)
                                    if (IsRaisedTerrainCellQueued(L.ScanX, L.ScanY, ENCLOSING_FRAME) != 0)
                                        UpdateCellRegionMembership(L.ScanX, L.ScanY);
                                if (L.ScanY == L.LastY)
                                    break;
                            }
                        if (L.ScanX == L.LastX)
                            break;
                    }
                UPDATE_EDITED_SLOPES();
                REDRAW_EDITED_AREA();
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        L.EditResult = STATUS_WATER_TOO_DEEP;
    if (L.EditResult != 0) {
        SpawnActorAtPosition(POINT_BITS(L.Failure), BLOCKED_ACTOR_KIND);
        BlockedTilePosition = POINT_BITS(L.Failure);
    }
    L.Result = L.EditResult;
    FreeMem(*(TObject *)&L.RaisedCells, sizeof(TRaisedCellQueue));
    return L.Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00160ace */
/* FRAME 4 */
void NEAR EnqueueFreeRaisedTerrainCell(uint16_t CellX, uint16_t CellY, uint16_t Enclosing)
{
    TRaisedCellQueue *With;
    With = ENCLOSING_VALUE(TRaisedCellQueue *, Enclosing, -8);
    With->Count++;
    _DL = CellX;
    RAISED_CELL(With, With->Count).X = _DL;
    _DL = CellY;
    RAISED_CELL(With, With->Count).Y = _DL;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00160b04 */
/* FRAME 4 */
uint16_t NEAR ValidateFreeRaiseTerrainCell(int OffsetX, int OffsetY, uint16_t Enclosing)
{
    uint16_t Result, CellStatus;
    CellStatus = 0;
    if (EDIT_CELL(EditStructures, OffsetX, OffsetY) == PALM_TREE_TILE_KIND)
        EDIT_CELL(EditStructures, OffsetX, OffsetY) = 255;
    if (CellStatus == 0)
        if (TERRAIN_BASE_AT(OffsetX + VERTEX_X(OUTER_FRAME(Enclosing)), OffsetY + VERTEX_Y(OUTER_FRAME(Enclosing))) >=
                FIRST_RIVER_BRIDGE_TERRAIN &&
            TERRAIN_BASE_AT(OffsetX + VERTEX_X(OUTER_FRAME(Enclosing)), OffsetY + VERTEX_Y(OUTER_FRAME(Enclosing))) <=
                LAST_RIVER_TERRAIN)
            CellStatus = STATUS_RIVER_IN_WAY;
    Result = CellStatus;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00160ba3 */
void NEAR PropagateFreeTerrainRaise(int OffsetX, int OffsetY, uint16_t Enclosing)
{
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00160e0c */
/* FRAME 20 */
uint16_t NEAR RaiseTerrainVertexFree(int VertexX, int VertexY)
{
    struct {
        int LastY, LastX, ScanY, ScanX;
        TEditBounds Bounds;
        TRaisedCellQueue *RaisedCells;
        uint16_t EditResult, Result;
    } L;
    L.RaisedCells = GetMem(sizeof(TRaisedCellQueue));
    L.RaisedCells->Count = 0;
    L.EditResult = 0;
    if (IsValidMapPoint(VertexX, VertexY)) {
        if (MAP_CELL(TerrainHeightMap, VertexX, VertexY) >= MAXIMUM_HEIGHT)
            L.EditResult = STATUS_MAXIMUM_HEIGHT;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexX))
            L.EditResult = STATUS_NEAR_SOUTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, VertexY))
            L.EditResult = STATUS_NEAR_NORTH_EAST_EDGE;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, VertexX))
            L.EditResult = STATUS_NEAR_NORTH_WEST_EDGE;
        else if (HEIGHT_EXCEEDS(VertexX, VertexY, LAST_MAP_TILE - VertexY))
            L.EditResult = STATUS_NEAR_SOUTH_WEST_EDGE;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (L.ScanX = -EDIT_RADIUS;; L.ScanX++) {
                for (L.ScanY = -EDIT_RADIUS;; L.ScanY++) {
                    if (UNFOLDED(VertexX + L.ScanX) >= 0 && VertexX + L.ScanX <= LAST_MAP_TILE &&
                        UNFOLDED(VertexY + L.ScanY) >= 0 && VertexY + L.ScanY <= LAST_MAP_TILE) {
                        LOAD_EDIT_CELL(VertexX, VertexY);
                    } else {
                        EDIT_CELL(EditHeights, L.ScanX, L.ScanY) = 0;
                        EDIT_CELL(EditStructures, L.ScanX, L.ScanY) = 255;
                    }
                    if (L.ScanY == EDIT_RADIUS)
                        break;
                }
                if (L.ScanX == EDIT_RADIUS)
                    break;
            }
            L.Bounds.FirstX = VertexX;
            L.Bounds.LastX = VertexX;
            L.Bounds.FirstY = VertexY;
            L.Bounds.LastY = VertexY;
            PropagateFreeTerrainRaise(0, 0, ENCLOSING_FRAME);
            if (L.EditResult == 0) {
                L.LastX = MinInt32(LAST_MAP_TILE, VertexX + EDIT_RADIUS);
                L.ScanX = MaxInt32(0, VertexX - EDIT_RADIUS);
                if (L.ScanX <= L.LastX)
                    for (;; L.ScanX++) {
                        L.LastY = MinInt32(LAST_MAP_TILE, VertexY + EDIT_RADIUS);
                        L.ScanY = MaxInt32(0, VertexY - EDIT_RADIUS);
                        if (L.ScanY <= L.LastY)
                            for (;; L.ScanY++) {
                                STORE_EDIT_CELL(VertexX, VertexY);
                                if (L.ScanY == L.LastY)
                                    break;
                            }
                        if (L.ScanX == L.LastX)
                            break;
                    }
                UPDATE_EDITED_SLOPES();
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        L.EditResult = STATUS_WATER_TOO_DEEP;
    L.Result = L.EditResult;
    FreeMem(*(TObject *)&L.RaisedCells, sizeof(TRaisedCellQueue));
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00161162 */
void NEAR LowerHeightRecursive(uint16_t X, uint16_t Y, uint16_t Enclosing)
{
    MAP_CELL(TerrainHeightMap, X, Y)--;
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00161290 */
/* FRAME 2 */
uint16_t NEAR LowerHeightAboveZero(uint16_t VertexX, uint16_t VertexY)
{
    uint16_t Result;
    if (MAP_CELL(TerrainHeightMap, VertexX, VertexY) > 0) {
        LowerHeightRecursive(VertexX, VertexY, ENCLOSING_FRAME);
        Result = 0;
    } else
        Result = 1;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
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
#define NEXT_X (UNFOLDED(AT_X) + 1)
#define NEXT_Y (UNFOLDED(AT_Y) + 1)
void NEAR PropagateTerrainLower(int OffsetX, int OffsetY, uint16_t Enclosing)
{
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
            ARM_ENDS();
        } else {
            CHARGE(Enclosing, TerrainLowerAboveZeroCost);
            ARM_ENDS();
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00161907 */
/* FRAME 20 */
uint16_t LowerTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost)
{
    struct {
        int LastY, LastX, ScanY, ScanX;
        TEditBounds Bounds;
        TPoint Failure;
        uint16_t EditResult, Result;
    } L;
    L.Failure.X = X;
    L.Failure.Y = Y;
    L.EditResult = 0;
    *EditCost = 0;
    if (X >= 0 && X <= LAST_MAP_TILE && Y >= 0 && Y <= LAST_MAP_TILE) {
        if (MAP_CELL(TerrainHeightMap, X, Y) <= 0)
            L.EditResult = STATUS_ALREADY_DEEP;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (L.ScanX = -EDIT_RADIUS;; L.ScanX++) {
                for (L.ScanY = -EDIT_RADIUS;; L.ScanY++) {
                    if (IsValidMapPoint(X + L.ScanX, Y + L.ScanY)) {
                        LOAD_EDIT_CELL(X, Y);
                    } else {
                        EDIT_CELL(EditHeights, L.ScanX, L.ScanY) = 0;
                        EDIT_CELL(EditStructures, L.ScanX, L.ScanY) = 255;
                    }
                    if (L.ScanY == EDIT_RADIUS)
                        break;
                }
                if (L.ScanX == EDIT_RADIUS)
                    break;
            }
            L.Bounds.FirstX = X;
            L.Bounds.LastX = X;
            L.Bounds.FirstY = Y;
            L.Bounds.LastY = Y;
            PropagateTerrainLower(0, 0, ENCLOSING_FRAME);
            if (ActorIndex == ACTIVE_COMPANY)
                if (GetActorBalance(ActorIndex) < *EditCost)
                    L.EditResult = STATUS_PLAYER_CANNOT_AFFORD;
            if (L.EditResult == 0) {
                L.LastX = MinInt32(LAST_MAP_TILE, X + EDIT_RADIUS);
                L.ScanX = MaxInt32(0, X - EDIT_RADIUS);
                if (L.ScanX <= L.LastX)
                    for (;; L.ScanX++) {
                        L.LastY = MinInt32(LAST_MAP_TILE, Y + EDIT_RADIUS);
                        L.ScanY = MaxInt32(0, Y - EDIT_RADIUS);
                        if (L.ScanY <= L.LastY)
                            for (;; L.ScanY++) {
                                STORE_EDIT_CELL(X, Y);
                                if (L.ScanY == L.LastY)
                                    break;
                            }
                        if (L.ScanX == L.LastX)
                            break;
                    }
                UPDATE_EDITED_SLOPES();
                REDRAW_EDITED_AREA();
                if (MAP_CELL(TerrainHeightMap, X, Y) == 0)
                    RemoveCellFromRegion(X, Y);
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        L.EditResult = STATUS_ALREADY_DEEP;
    if (L.EditResult != 0) {
        SpawnActorAtPosition(POINT_BITS(L.Failure), BLOCKED_ACTOR_KIND);
        BlockedTilePosition = POINT_BITS(L.Failure);
    }
    L.Result = L.EditResult;
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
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
    CUT_PALM(OffsetX, OffsetY);
    CUT_PALM(OffsetX + 1, OffsetY);
    CUT_PALM(OffsetX, OffsetY + 1);
    CUT_PALM(OffsetX + 1, OffsetY + 1);
    CHECK_RIVER(AT_VERTEX_X, AT_VERTEX_Y);
    CHECK_RIVER(UNFOLDED(AT_VERTEX_X) + 1, AT_VERTEX_Y);
    CHECK_RIVER(AT_VERTEX_X, UNFOLDED(AT_VERTEX_Y) + 1);
    CHECK_RIVER(UNFOLDED(AT_VERTEX_X) + 1, UNFOLDED(AT_VERTEX_Y) + 1);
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00162053 */
/* FRAME 16 */
uint16_t NEAR LowerTerrainVertexFree(int VertexX, int VertexY)
{
    struct {
        int LastY, LastX, ScanY, ScanX;
        TEditBounds Bounds;
        uint16_t EditResult, Result;
    } L;
    L.EditResult = 0;
    if (VertexX >= 0 && VertexX <= LAST_MAP_TILE && VertexY >= 0 && VertexY <= LAST_MAP_TILE) {
        if (MAP_CELL(TerrainHeightMap, VertexX, VertexY) <= 0)
            L.EditResult = STATUS_ALREADY_DEEP;
        else {
            EditHeights = GetMem(EDIT_GRID_BYTES);
            EditStructures = GetMem(EDIT_GRID_BYTES);
            for (L.ScanX = -EDIT_RADIUS;; L.ScanX++) {
                for (L.ScanY = -EDIT_RADIUS;; L.ScanY++) {
                    if (IsValidMapPoint(VertexX + L.ScanX, VertexY + L.ScanY)) {
                        LOAD_EDIT_CELL(VertexX, VertexY);
                    } else {
                        EDIT_CELL(EditHeights, L.ScanX, L.ScanY) = 0;
                        EDIT_CELL(EditStructures, L.ScanX, L.ScanY) = 255;
                    }
                    if (L.ScanY == EDIT_RADIUS)
                        break;
                }
                if (L.ScanX == EDIT_RADIUS)
                    break;
            }
            L.Bounds.FirstX = VertexX;
            L.Bounds.LastX = VertexX;
            L.Bounds.FirstY = VertexY;
            L.Bounds.LastY = VertexY;
            PropagateFreeTerrainLower(0, 0, ENCLOSING_FRAME);
            if (L.EditResult == 0) {
                L.LastX = MinInt32(LAST_MAP_TILE, VertexX + EDIT_RADIUS);
                L.ScanX = MaxInt32(0, VertexX - EDIT_RADIUS);
                if (L.ScanX <= L.LastX)
                    for (;; L.ScanX++) {
                        L.LastY = MinInt32(LAST_MAP_TILE, VertexY + EDIT_RADIUS);
                        L.ScanY = MaxInt32(0, VertexY - EDIT_RADIUS);
                        if (L.ScanY <= L.LastY)
                            for (;; L.ScanY++) {
                                STORE_EDIT_CELL(VertexX, VertexY);
                                if (L.ScanY == L.LastY)
                                    break;
                            }
                        if (L.ScanX == L.LastX)
                            break;
                    }
                UPDATE_EDITED_SLOPES();
            }
            FreeMem(MapWorkspaceGrids[11], EDIT_GRID_BYTES);
            FreeMem(MapWorkspaceGrids[12], EDIT_GRID_BYTES);
        }
    } else
        L.EditResult = STATUS_ALREADY_DEEP;
    L.Result = L.EditResult;
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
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
#define PENDING_ENTRY(List) (*(_AX = FILL_PENDING_COUNT, List(REBUILD) + _AX)) /* the index formed first */
void NEAR PushState(uint8_t NextStep, uint16_t Enclosing)
{
    _DL = FILL_TILE_X;
    PENDING_ENTRY(PENDING_TILE_XS) = _DL;
    _DL = FILL_TILE_Y;
    PENDING_ENTRY(PENDING_TILE_YS) = _DL;
    _DL = NextStep;
    PENDING_ENTRY(PENDING_STEPS) = _DL;
    FILL_PENDING_COUNT++;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0016239a */
void NEAR EnterCell(uint8_t NextTileX, uint8_t NextTileY, uint16_t Enclosing)
{
    FILL_TILE_X = NextTileX;
    FILL_TILE_Y = NextTileY;
    FILL_RESUME_STEP = 0;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001623c3 */
#define UNASSIGNED_REGION 0xFFFF
#define IS_LAND(X, Y) (MAP_CELL(TerrainHeightMap, X, Y) > 0)
#define IS_UNASSIGNED(HalfX, Y) (REGION_ID_HALF_CELL(HalfX, Y) == UNASSIGNED_REGION)
#define HALF_X ((uint16_t)TileX / 2)
#define NEAR_HALF_X(Step) (UNFOLDED(HALF_X) Step)
#define STEPPED(Sum) ((uint8_t)UNFOLDED(Sum))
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
/* FRAME 8 */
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
                _CX = NEXT_REGION_ID(Enclosing);
                REGION_ID_CELL(TileX, TileY) = _CX;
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
                } else if (IS_LAND(TileX - 1, TileY) && IS_LAND(UNFOLDED(TileX - 1) - 1, TileY) &&
                           IS_UNASSIGNED(NEAR_HALF_X(-1), TileY)) {
                    FILL_FROM(STEPPED(UNFOLDED(TileX - 1) - 1), TileY, 4);
                } else
                    ResumeStep = 4;
                break;
            case 4:
                if (TileX % 2 == 0) {
                    if (IS_LAND(TileX + 1, TileY) && IS_LAND(UNFOLDED(TileX + 1) + 1, TileY) &&
                        IS_UNASSIGNED(NEAR_HALF_X(+1), TileY)) {
                        FILL_FROM(STEPPED(UNFOLDED(TileX + 1) + 1), TileY, 5);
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
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001629c0 */
#define PENDING_BUFFER_BYTES 35001
/* FRAME 16 */
void NEAR RebuildLandRegions(void)
{
    uint16_t NextRegionId;
    void *PendingTileXs, *PendingTileYs, *PendingSteps;
    uint8_t ScanColumn, ScanRow;
    PendingTileXs = GetMem(PENDING_BUFFER_BYTES);
    PendingTileYs = GetMem(PENDING_BUFFER_BYTES);
    PendingSteps = GetMem(PENDING_BUFFER_BYTES);
    NextRegionId = 1;
    for (ScanRow = 0;; ScanRow++) {
        for (ScanColumn = 0;; ScanColumn++) {
            REGION_ID_HALF_CELL(ScanColumn, ScanRow) = UNASSIGNED_REGION;
            if (ScanColumn == LAST_HALF_TILE)
                break;
        }
        if (ScanRow == LAST_MAP_TILE)
            break;
    }
    for (ScanRow = 0;; ScanRow++) {
        for (ScanColumn = 0;; ScanColumn++) {
            if (ScanColumn % 2 == 0) {
                if (MAP_CELL(TerrainHeightMap, ScanColumn, ScanRow) == 0 &&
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
            if (ScanColumn == LAST_MAP_TILE)
                break;
        }
        if (ScanRow == LAST_MAP_TILE)
            break;
    }
    HighestRegionId = NextRegionId - 1;
    FreeMem((TObject)PendingTileXs, PENDING_BUFFER_BYTES);
    FreeMem((TObject)PendingTileYs, PENDING_BUFFER_BYTES);
    FreeMem((TObject)PendingSteps, PENDING_BUFFER_BYTES);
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
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162b9b */
/* EditResult stays unset for border and out-of-map vertices; every caller ignores the result. */
/* FRAME 8 */
uint16_t LevelVertexToHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *TotalCost)
{
    uint16_t Result, EditResult;
    int32_t StepCost;
    *TotalCost = 0;
    if (X > 0 && Y > 0 && X < 250 && Y < 250) {
        EditResult = 0;
        while (TerrainHeightMap[X][Y] < TargetHeight && EditResult == 0) {
            EditResult = RaiseTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = LONG_SUM(StepCost, *TotalCost);
        }
        while (TerrainHeightMap[X][Y] > TargetHeight && EditResult == 0) {
            EditResult = LowerTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = LONG_SUM(StepCost, *TotalCost);
        }
    }
    Result = EditResult;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00162c83 */
/* FRAME 8 */
uint16_t StepVertexTowardHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *TotalCost)
{
    uint16_t Result, EditResult;
    int32_t StepCost;
    *TotalCost = 0;
    if (X > 0 && Y > 0 && X < 250 && Y < 250) {
        EditResult = 0;
        if (TerrainHeightMap[X][Y] < TargetHeight && EditResult == 0) {
            EditResult = RaiseTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = LONG_SUM(StepCost, *TotalCost);
        } else if (TerrainHeightMap[X][Y] > TargetHeight && EditResult == 0) {
            EditResult = LowerTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = LONG_SUM(StepCost, *TotalCost);
        }
    } else
        EditResult = 22; /* StatusOutsideMap */
    Result = EditResult;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162d70 */
/* FRAME 4 */
uint16_t NEAR LevelVertexToHeightFree(int VertexX, int VertexY, int TargetHeight)
{
    uint16_t Result, EditResult;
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
    Result = EditResult;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00162e03 */
/* FRAME 4 */
uint16_t NEAR LevelCellCornersToHeight(int CellY, int CellX, int TargetHeight)
{
    uint16_t Result, EditResult;
    EditResult = 0;
    EditResult = LevelVertexToHeightFree(CellX, CellY, TargetHeight);
    if (EditResult == 0)
        EditResult = LevelVertexToHeightFree(CellX - 1, CellY, TargetHeight);
    if (EditResult == 0)
        EditResult = LevelVertexToHeightFree(CellX, CellY - 1, TargetHeight);
    if (EditResult == 0)
        EditResult = LevelVertexToHeightFree(CellX - 1, CellY - 1, TargetHeight);
    Result = EditResult;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00162e6f */
/* FRAME 4 */
uint16_t NEAR SetDirectionalCellSlope(int CellY, int CellX, uint8_t UpperHeight, uint8_t Direction)
{
    uint16_t Result, EditResult;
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
    Result = EditResult;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00163030 */
/* FRAME 2 */
void NEAR ResetMapLayers(void)
{
    uint8_t Col, Row;
    for (Row = 0;; Row++) {
        for (Col = 0;; Col++) {
            TerrainHeightMap[Col][Row] = 0;
            TerrainSlopeKindMap[Col][Row] = 16; /* flat */
            StructureTileKindMap[Col][Row] = 255;
            TerrainBaseKindMap[Col][Row] = 2; /* water */
            TileVisualVariantMap[Col][Row] = 0;
            TileOwnerIdMap[Col][Row] = 0;
            TileRatingMap[Col][Row] = 0;
            if (Col == 250)
                break;
        }
        if (Row == 250)
            break;
    }
    for (Row = 0;; Row++) {
        for (Col = 0;; Col++) {
            TileRegionIdHalfMap[Col][Row] = 0;
            if (Col == 125)
                break;
        }
        if (Row == 250)
            break;
    }
    HighestRegionId = 0;
    for (Row = 0;; Row++) {
        for (Col = 0;; Col++) {
            CoarseMapValues[Col][Row] = 127;
            if (Col == 125)
                break;
        }
        if (Row == 125)
            break;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00163199 */
void RefreshTerrainTile(uint8_t X, uint8_t Y)
{
    if (IsValidMapPoint(X, Y))
        if (StructureTileKindMap[X][Y] == 255) {
            _AL = GetMinCellHeight(X, Y);
            if (_AL == 0)
                TerrainBaseKindMap[X][Y] = WATER_TERRAIN;
            else if (_AL == 1) {
                if (GetMaxCellHeight(X, Y) >= 3) {
                    TerrainBaseKindMap[X][Y] = GRASS_SAND_TERRAIN;
                    TileVisualVariantMap[X][Y] = 1;
                } else
                    TerrainBaseKindMap[X][Y] = SAND_TERRAIN;
            } else if (_AL == 2) {
                if (GetMaxCellHeight(X, Y) >= 3) {
                    TerrainBaseKindMap[X][Y] = GRASS_SAND_TERRAIN;
                    TileVisualVariantMap[X][Y] = 0;
                } else
                    TerrainBaseKindMap[X][Y] = SAND_TERRAIN;
            } else
                TerrainBaseKindMap[X][Y] = GRASS_TERRAIN;
            if (TerrainBaseKindMap[X][Y] != GRASS_SAND_TERRAIN)
                if (RIGHT_FIRST(_CX, TileVisualVariantMap[X][Y], >=,
                                GroundFrames[RIGHT_FIRST(_CX, TerrainSlopeTableOffsets[TerrainBaseKindMap[X][Y]], +,
                                                         TerrainSlopeKindMap[X][Y])]
                                    .FrameCount))
                    TileVisualVariantMap[X][Y] = 0;
        }
}
#endif
#pragma option -O

/* the vertex height plus the slope kind's delta is the height at (X, Y); Delphi evaluates right operands first */
#define CORNER_FITS(Corner, X, Y)                                                                                      \
    ((_SI = (_DX = (Y), TerrainHeightMap[X][_DX]),                                                                     \
      (_CX = SlopeCornerHeightDeltas[SlopeKind][Corner], MAP_CELL(TerrainHeightMap, TileX, TileY)) + (int)_CX) == _SI)

#ifdef SPLICE
/* ADDRESS: MAIN 0x001633bc */
/* FRAME 10 */
void UpdateTerrainSlopesInRect(uint8_t FirstTileX, uint8_t FirstTileY, uint8_t LastTileX, uint8_t LastTileY)
{
    uint8_t SlopeKind;
    int TileX, TileY, LastY, LastX;
    LastY = LastTileY + 1;
    TileY = FirstTileY;
    if (TileY <= LastY) {
        for (;; TileY++) {
            LastX = LastTileX + 1;
            TileX = FirstTileX;
            if (TileX <= LastX) {
                for (;; TileX++) {
                    SlopeKind = 0;
                    while (!(CORNER_FITS(0, TileX, TileY - 1) && CORNER_FITS(1, TileX - 1, TileY - 1) &&
                             CORNER_FITS(2, TileX - 1, TileY)) &&
                           SlopeKind <= 18) {
                        SlopeKind++;
                    }
                    if (SlopeKind > 18)
                        TerrainSlopeKindMap[TileX][TileY] = SlopeKind;
                    else { /* pinned as in UpdateAllTerrainSlopes */
                        _CL = SlopeKind;
                        TerrainSlopeKindMap[TileX][TileY] = _CL;
                    }
                    if (TerrainBaseKindMap[TileX][TileY] < FIRST_ROAD_TERRAIN)
                        RefreshTerrainTile(TileX, TileY);
                    if (TileX == LastX)
                        break;
                }
            }
            if (TileY == LastY)
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016354c */
/* FRAME 4 */
void NEAR UpdateAllTerrainSlopes(void)
{
    uint8_t SlopeKind, TileX, TileY;
    for (TileY = 1;; TileY++) {
        for (TileX = 1;; TileX++) {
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
                /* both arms store SlopeKind; the pin keeps Borland from merging them */
                if (SlopeKind > 18)
                    TerrainSlopeKindMap[TileX][TileY] = SlopeKind;
                else {
                    _CL = SlopeKind;
                    TerrainSlopeKindMap[TileX][TileY] = _CL;
                }
                RefreshTerrainTile(TileX, TileY);
            }
            if (TileX == 249)
                break;
        }
        if (TileY == 249)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016371e */
/* FRAME 4 */
void NEAR SwapMapCells(TObject *FirstCell, TObject *SecondCell)
{
    TObject SavedCell;
    SavedCell = *FirstCell;
    *FirstCell = *SecondCell;
    *SecondCell = SavedCell;
}
#endif

/* MapWorkspacePointers[Slot] as the TMapDataGrid it points to, at the chosen terrain preset */
#define PRESET(Slot) (((uint16_t (*)[5])MapWorkspacePointers[Slot])[TerrainPresetRow][TerrainPresetColumn])

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0016375a */
/* the cell at (X, Y) from the centre of a polygon grid */
#define POLYGON_CENTRE(Grid) ((uint16_t (*)[101]) & (Grid)[50][50])
#define EDGE_CELL(X, Y) FAR_CELL(uint16_t, POLYGON_CENTRE(TerrainPolygonMask), X, Y, _DX)
#define SWAP_EDGE_ENDS() SwapMapCells((TObject *)&EdgeStart, (TObject *)&EdgeEnd)
/* FRAME 30 */
void NEAR RasterizeTerrainPolygonEdge(TPoint EdgeStart, TPoint EdgeEnd, uint16_t Enclosing)
{
    struct {
        union {
            int32_t Difference;
            struct {
                int Unused, Last;
            } Loop;
        } Shared;
        double Numerator, CrossAxis, Slope;
        int AxisIndex;
    } L;
    (void)Enclosing;
    if (RIGHT_FIRST(_CX, INT_ABS(EdgeEnd.Y - EdgeStart.Y), >, INT_ABS(EdgeEnd.X - EdgeStart.X))) {
        if (EdgeStart.Y > EdgeEnd.Y)
            SWAP_EDGE_ENDS();
        L.Shared.Difference = EdgeEnd.X - EdgeStart.X;
        L.Numerator = L.Shared.Difference;
        L.Shared.Difference = EdgeEnd.Y - EdgeStart.Y;
        L.Slope = L.Numerator / L.Shared.Difference;
        L.CrossAxis = EdgeStart.X;
        EDGE_CELL(EdgeStart.X, EdgeStart.Y) = 1;
        L.Shared.Loop.Last = EdgeEnd.Y;
        _AX = EdgeStart.Y + 1;
        if ((int)_AX <= L.Shared.Loop.Last)
            for (L.AxisIndex = _AX;; L.AxisIndex++) {
                L.CrossAxis = L.CrossAxis + L.Slope;
                POLYGON_CENTRE(TerrainPolygonMask)[(int)ROUND(L.CrossAxis)][L.AxisIndex] = 1;
                if (L.AxisIndex == L.Shared.Loop.Last)
                    break;
            }
    } else {
        if (EdgeStart.X > EdgeEnd.X)
            SWAP_EDGE_ENDS();
        L.Shared.Difference = EdgeEnd.Y - EdgeStart.Y;
        L.Numerator = L.Shared.Difference;
        L.Shared.Difference = EdgeEnd.X - EdgeStart.X;
        L.Slope = L.Numerator / L.Shared.Difference;
        L.CrossAxis = EdgeStart.Y;
        EDGE_CELL(EdgeStart.X, EdgeStart.Y) = 1;
        L.Shared.Loop.Last = EdgeEnd.X;
        _AX = EdgeStart.X + 1;
        if ((int)_AX <= L.Shared.Loop.Last)
            for (L.AxisIndex = _AX;; L.AxisIndex++) {
                L.CrossAxis = L.CrossAxis + L.Slope;
                EDGE_CELL(L.AxisIndex, (int)ROUND(L.CrossAxis)) = 1;
                if (L.AxisIndex == L.Shared.Loop.Last)
                    break;
            }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00163904 */
#define POLYGON_CELL(Grid) FAR_CELL(uint16_t, POLYGON_CENTRE(Grid), L.OffsetX, L.OffsetY, _DX)
#define POLYGON_HEIGHT MAP_CELL(TerrainHeightMap, L.OffsetX + CenterX, L.OffsetY + CenterY)
#define RASTERIZE_EDGE(Start, End) RasterizeTerrainPolygonEdge(L.Start, L.End, ENCLOSING_FRAME)
/* FRAME 28 */
void NEAR RaiseRandomTerrainPolygon(int CenterX, int CenterY, int Radius)
{
    struct {
        int LastInner, LastOuter;
        int OffsetY, OffsetX;
        int LastEdgeX, FirstEdgeX;
        TPoint PlusXPlusY, MinusXPlusY, PlusXMinusY, MinusXMinusY; /* corners */
    } L;
    Radius = MinInt32(Radius, 50);
    if (CenterX > Radius && CenterY > Radius && LAST_MAP_TILE - Radius > CenterX && LAST_MAP_TILE - Radius > CenterY) {
        L.LastOuter = Radius;
        _AX = -Radius;
        if ((int)_AX <= L.LastOuter)
            for (L.OffsetX = _AX;; L.OffsetX++) {
                L.LastInner = Radius;
                _AX = -Radius;
                if ((int)_AX <= L.LastInner)
                    for (L.OffsetY = _AX;; L.OffsetY++) {
                        POLYGON_CELL(TerrainPolygonMask) = 0;
                        _CX = POLYGON_HEIGHT;
                        POLYGON_CELL(TerrainPolygonBackup) = _CX;
                        if (L.OffsetY == L.LastInner)
                            break;
                    }
                if (L.OffsetX == L.LastOuter)
                    break;
            }
        L.MinusXMinusY.X = (int)LONG_NEGATED(Random(Radius) + 1);
        L.MinusXMinusY.Y = (int)LONG_NEGATED(Random(Radius) + 1);
        L.PlusXMinusY.X = Random(Radius) + 1;
        L.PlusXMinusY.Y = (int)LONG_NEGATED(Random(Radius) + 1);
        L.MinusXPlusY.X = (int)LONG_NEGATED(Random(Radius) + 1);
        L.MinusXPlusY.Y = Random(Radius) + 1;
        L.PlusXPlusY.X = Random(Radius) + 1;
        L.PlusXPlusY.Y = Random(Radius) + 1;
        RASTERIZE_EDGE(MinusXMinusY, MinusXPlusY);
        RASTERIZE_EDGE(PlusXMinusY, PlusXPlusY);
        RASTERIZE_EDGE(MinusXMinusY, PlusXMinusY);
        RASTERIZE_EDGE(MinusXPlusY, PlusXPlusY);
        L.LastOuter = Radius;
        _AX = -Radius;
        if ((int)_AX <= L.LastOuter)
            for (L.OffsetY = _AX;; L.OffsetY++) { /* fills each row between its outermost edges */
                L.OffsetX = -Radius;
                while (POLYGON_CELL(TerrainPolygonMask) == 0 && L.OffsetX <= Radius)
                    L.OffsetX++;
                if (L.OffsetX < Radius) {
                    L.FirstEdgeX = L.OffsetX;
                    L.OffsetX = Radius;
                    while (POLYGON_CELL(TerrainPolygonMask) == 0 && L.OffsetX > L.FirstEdgeX)
                        L.OffsetX--;
                    L.LastEdgeX = L.OffsetX;
                    L.LastInner = L.LastEdgeX;
                    _AX = L.FirstEdgeX;
                    if ((int)_AX <= L.LastInner)
                        for (L.OffsetX = _AX;; L.OffsetX++) {
                            POLYGON_CELL(TerrainPolygonMask) = 1;
                            if (L.OffsetX == L.LastInner)
                                break;
                        }
                }
                if (L.OffsetY == L.LastOuter)
                    break;
            }
        L.LastOuter = Radius;
        _AX = -Radius;
        if ((int)_AX <= L.LastOuter)
            for (L.OffsetX = _AX;; L.OffsetX++) {
                L.LastInner = Radius;
                _AX = -Radius;
                if ((int)_AX <= L.LastInner)
                    for (L.OffsetY = _AX;; L.OffsetY++) {
                        do {
                        } while (RIGHT_FIRST(_SI,
                                             (int)WORD_RIGHT_FIRST(_CX, POLYGON_CELL(TerrainPolygonMask), +,
                                                                   POLYGON_CELL(TerrainPolygonBackup)),
                                             >, POLYGON_HEIGHT) &&
                                 POLYGON_HEIGHT < MAXIMUM_HEIGHT &&
                                 RaiseHeightWithinBounds(L.OffsetX + CenterX, L.OffsetY + CenterY) == 0);
                        if (L.OffsetY == L.LastInner)
                            break;
                    }
                if (L.OffsetX == L.LastOuter)
                    break;
            }
    }
}
#undef POLYGON_CENTRE
#undef POLYGON_CELL
#undef POLYGON_HEIGHT
#undef RASTERIZE_EDGE
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00163c5c */
/* a random value from the first of a terrain bound's columns up to the second */
#define RANDOM_BETWEEN(Row, Low, High)                                                                                 \
    LONG_SUM((int32_t)Random(TerrainPathPointBounds[Row][High] - TerrainPathPointBounds[Row][Low]),                    \
             (int32_t)TerrainPathPointBounds[Row][Low])
/* SegmentPercent of the way along the path segment, plus a random offset around zero */
#define SEGMENT_LENGTH(Axis) (L.PathPoints[UNFOLDED(L.PathIndex + 1)].Axis - L.PathPoints[L.PathIndex].Axis)
#define JITTERED_PATH(Axis, JitterSlot)                                                                                \
    LONG_DIFFERENCE((int32_t)((int)PRESET(9) / 2), LONG_SUM((int32_t)Random(PRESET(JitterSlot)),                       \
                                                            (int32_t)(SEGMENT_LENGTH(Axis) * L.SegmentPercent / 100 +  \
                                                                      L.PathPoints[L.PathIndex].Axis)))
#define EXTRA_POLYGON_COORDINATE(Low, High)                                                                            \
    LONG_SUM(LONG_QUOTIENT(100, LONG_PRODUCT((int32_t)Random(101), (int32_t)(TerrainPathPointBounds[12][High] -        \
                                                                             TerrainPathPointBounds[12][Low]))),       \
             (int32_t)TerrainPathPointBounds[12][Low])
/* FRAME 66 */
void NEAR GenerateClosedPathTerrain(void)
{
    struct {
        int LastIndex, PolygonIndex, PathIndex;
        uint16_t PolygonY, PolygonX, ExtraPolygonCount;
        int SegmentPercent;
        TPoint PathPoints[13];
    } L; /* the first field is the lowest */
    for (L.PathIndex = 0;; L.PathIndex++) {
        L.PathPoints[L.PathIndex].X = RANDOM_BETWEEN(L.PathIndex, 0, 2);
        L.PathPoints[L.PathIndex].Y = RANDOM_BETWEEN(L.PathIndex, 1, 3);
        if (L.PathIndex == 11)
            break;
    }
    L.PathPoints[12] = L.PathPoints[0];
    for (L.PathIndex = 0;; L.PathIndex++) {
        L.LastIndex = PRESET(5);
        L.PolygonIndex = 1;
        if (L.PolygonIndex <= L.LastIndex) {
            for (;; L.PolygonIndex++) {
                L.SegmentPercent = Random(101);
                L.PolygonX = JITTERED_PATH(X, 9);
                L.PolygonY = JITTERED_PATH(Y, 9);
                RaiseRandomTerrainPolygon(L.PolygonX, L.PolygonY, Random(PRESET(7)) + 1);
                if (L.PolygonIndex == L.LastIndex)
                    break;
            }
        }
        L.LastIndex = PRESET(6);
        L.PolygonIndex = 1;
        if (L.PolygonIndex <= L.LastIndex) {
            for (;; L.PolygonIndex++) {
                L.SegmentPercent = Random(101);
                L.PolygonX = JITTERED_PATH(X, 10);
                L.PolygonY = JITTERED_PATH(Y, 10);
                RaiseRandomTerrainPolygon(L.PolygonX, L.PolygonY, Random(PRESET(8)) + 1);
                if (L.PolygonIndex == L.LastIndex)
                    break;
            }
        }
        if (L.PathIndex == 11)
            break;
    }
    L.ExtraPolygonCount = Random(30) + 20;
    L.LastIndex = L.ExtraPolygonCount;
    L.PathIndex = 1;
    if (L.PathIndex <= L.LastIndex) {
        for (;; L.PathIndex++) {
            RaiseRandomTerrainPolygon(EXTRA_POLYGON_COORDINATE(0, 2), EXTRA_POLYGON_COORDINATE(1, 3), Random(3) + 2);
            if (L.PathIndex == L.LastIndex)
                break;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016404c */
/* FRAME 14 */
void NEAR ScatterTerrainPolygonsInCircle(int CenterX, int CenterY, int CircleRadius, int ScatterOdds,
                                         int PolygonRadiusLimit)
{
    int32_t RadiusSquared;
    int TileX, TileY, PolygonRadius, LastX, LastY;
    RadiusSquared = SquareInt32(CircleRadius);
    PolygonRadiusLimit = MinInt32(39, PolygonRadiusLimit);
    LastX = CenterX + CircleRadius;
    TileX = CenterX - CircleRadius;
    if (TileX <= LastX) {
        for (;; TileX++) {
            LastY = CenterY + CircleRadius;
            TileY = CenterY - CircleRadius;
            if (TileY <= LastY) {
                for (;; TileY++) {
                    if (LONG_SUM(SquareInt32(TileY - CenterY), SquareInt32(TileX - CenterX)) <= RadiusSquared &&
                        Random(ScatterOdds) == 0) {
                        PolygonRadius = Random(PolygonRadiusLimit - 4) + 4;
                        _AX = PolygonRadius;
                        if (IN_RANGE((int)_AX, 1, 49))
                            RaiseRandomTerrainPolygon(TileX, TileY, PolygonRadius);
                    }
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
/* FRAME 4 */
void NEAR GenerateScatteredTerrain(int CircleCount)
{
    int CircleIndex, LastCircle;
    LastCircle = CircleCount;
    CircleIndex = 1;
    if (CircleIndex <= LastCircle) {
        for (;; CircleIndex++) {
            ScatterTerrainPolygonsInCircle(Random(200) + 25, Random(200) + 25,
                                           (int)LONG_SUM((int32_t)Random(10), (int32_t)(int)PRESET(1)),
                                           (int)LONG_SUM((int32_t)Random(15), (int32_t)(int)PRESET(0)), 15);
            if (CircleIndex == LastCircle)
                break;
        }
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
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
/* FRAME 4 */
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
        _CL = GraphicIndex + FIRST_RIVER_BRIDGE_TERRAIN;
        TerrainBaseKindMap[TileX][TileY] = _CL;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164506 */
/* The failure test never passes: the loop ends at 1500 attempts, so a failed search returns 1 with the last cell. */
/* FRAME 4 */
uint8_t NEAR ChooseRiverSourceCandidate(TPoint *SourceCell)
{
    uint8_t Result;
    uint16_t AttemptCount;
    AttemptCount = 0;
    do {
        AttemptCount++;
        SourceCell->X = Random(249) + 1;
        SourceCell->Y = Random(249) + 1;
    } while (AttemptCount < 1500 && GetMinCellHeight(SourceCell->X, SourceCell->Y) < 4);
    if (AttemptCount > 1500)
        Result = 0;
    else
        Result = 1;
    return Result;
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0016459a */
#define LOWEST_RIVER_SOURCE_HEIGHT 3
/* FRAME 6 */
uint16_t NEAR FlattenRiverSourcePair(TPoint SourceCell, TPoint AdjacentCell, uint8_t UnusedDirection)
{
    uint16_t Result;
    uint8_t SharedHeight;
    uint16_t EditResult;
    SharedHeight = MinInt32((uint16_t)GetMinCellHeight(SourceCell.X, SourceCell.Y),
                            (uint16_t)GetMinCellHeight(AdjacentCell.X, AdjacentCell.Y));
    if (SharedHeight >= LOWEST_RIVER_SOURCE_HEIGHT) {
        EditResult = LevelCellCornersToHeight(SourceCell.Y, SourceCell.X, SharedHeight);
        if (EditResult == 0)
            EditResult = LevelCellCornersToHeight(AdjacentCell.Y, AdjacentCell.X, SharedHeight);
        if (EditResult == 0)
            Result = 0;
        else
            Result = 1;
    } else
        Result = 1;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164618 */
#define CARDINAL_DIRECTION_COUNT 4
#define FIRST_RIVER_SOURCE_TERRAIN 87 /* two for each direction */
/* FRAME 6 */
uint16_t NEAR PlaceRiverSourcePair(TPoint *RiverCell, uint8_t *Direction)
{
    struct {
        TPoint AdjacentCell;
        uint16_t Result;
    } L;
    *Direction = (uint8_t)Random(CARDINAL_DIRECTION_COUNT);
    L.AdjacentCell = *RiverCell;
    StepCellInCardinalDirection(&L.AdjacentCell, *Direction);
    if (FlattenRiverSourcePair(*RiverCell, L.AdjacentCell, *Direction) == 0) {
        MAP_CELL(StructureTileKindMap, RiverCell->X, RiverCell->Y) = 255;
        MAP_CELL(StructureTileKindMap, L.AdjacentCell.X, L.AdjacentCell.Y) = 255;
        _AX = *Direction * 2 + FIRST_RIVER_SOURCE_TERRAIN;
        _CL = _AL;
        MAP_CELL(TerrainBaseKindMap, RiverCell->X, RiverCell->Y) = _CL;
        _AX = *Direction * 2 + FIRST_RIVER_SOURCE_TERRAIN + 1;
        _CL = _AL;
        MAP_CELL(TerrainBaseKindMap, L.AdjacentCell.X, L.AdjacentCell.Y) = _CL;
        *RiverCell = L.AdjacentCell;
        StepCellInCardinalDirection(RiverCell, *Direction);
        L.Result = 0;
    } else
        L.Result = 1;
    return L.Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016470c */
/* FRAME 2 */
uint16_t NEAR SumCellCornerHeights(int TileX, int TileY)
{ /* the sum of the four vertices; Delphi evaluates right operands first */
    uint16_t Result;
    Result = (_CX = (_SI = TerrainHeightMap[TileX - 1][TileY],
                     (_CX = TerrainHeightMap[TileX][TileY - 1], TerrainHeightMap[TileX][TileY]) + (int)_CX) +
                    (int)_SI,
              TerrainHeightMap[TileX - 1][TileY - 1]) +
             (int)_CX;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164786 */
uint8_t NEAR HasAdjacentRiverTile(int TileX, int TileY)
{
    uint8_t Result;
    /* Delphi loads each column index into DX first */
    if (MAP_CELL(TerrainBaseKindMap, TileX - 1, TileY) >= FIRST_RIVER_BRIDGE_TERRAIN ||
        MAP_CELL(TerrainBaseKindMap, TileX + 1, TileY) >= FIRST_RIVER_BRIDGE_TERRAIN ||
        MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) >= FIRST_RIVER_BRIDGE_TERRAIN ||
        MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) >= FIRST_RIVER_BRIDGE_TERRAIN)
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001647ff */
/* FRAME 4 */
int NEAR CountAdjacentRiverTiles(int TileY, int TileX)
{
    int Result;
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
    Result = AdjacentCount;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164885 */
#define BLOCKED_HEIGHT_SCORE 0xFFFF
/* FRAME 4 */
uint16_t NEAR GetRiverCandidateHeightScore(int CandidateX, int CandidateY, uint16_t Enclosing)
{
    uint16_t Result, HeightScore;
    if (CandidateX >= 1 && CandidateY >= 1 && CandidateX <= 249 && CandidateY <= 249) {
        if (HasAdjacentRiverTile(CandidateX, CandidateY))
            HeightScore = BLOCKED_HEIGHT_SCORE;
        else
            HeightScore = SumCellCornerHeights(CandidateX, CandidateY);
    } else
        HeightScore = BLOCKED_HEIGHT_SCORE;
    Result = HeightScore;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001648d7 */
#define BLOCK(Direction)                                                                                               \
    L.Try##Direction = 0;                                                                                              \
    L.Direction##Score = BLOCKED_HEIGHT_SCORE
#define SAMPLED(Operation, Coordinate) (int)Operation((uint32_t)L.SampleDistance, (int32_t)(Coordinate))
/* compares ever farther tiles until one direction has the lowest ground */
/* FRAME 22 */
uint8_t NEAR ChooseRiverDirectionByHeight(int TileY, int TileX, uint8_t IncomingDirection)
{
    struct {
        uint16_t SampleDistance, BestScore;
        uint16_t TryPlusX, TryPlusY, TryMinusX, TryMinusY;
        uint16_t PlusXScore, PlusYScore, MinusXScore, MinusYScore;
        uint8_t Unused, Result;
    } L;
    L.TryMinusY = 1;
    L.TryMinusX = 1;
    L.TryPlusY = 1;
    L.TryPlusX = 1;
    _AL = IncomingDirection;
    if (_AL == 0) {
        BLOCK(MinusY);
    } else if (_AL == 1) {
        BLOCK(MinusX);
    } else if (_AL == 2) {
        BLOCK(PlusY);
    } else if (_AL == 3) {
        BLOCK(PlusX);
    }
    L.SampleDistance = 1;
    do {
        if (L.TryMinusY == 1)
            L.MinusYScore = GetRiverCandidateHeightScore(TileX, SAMPLED(LONG_DIFFERENCE, TileY), ENCLOSING_FRAME);
        if (L.TryMinusX == 1)
            L.MinusXScore = GetRiverCandidateHeightScore(SAMPLED(LONG_DIFFERENCE, TileX), TileY, ENCLOSING_FRAME);
        if (L.TryPlusY == 1)
            L.PlusYScore = GetRiverCandidateHeightScore(TileX, SAMPLED(LONG_SUM, TileY), ENCLOSING_FRAME);
        if (L.TryPlusX == 1)
            L.PlusXScore = GetRiverCandidateHeightScore(SAMPLED(LONG_SUM, TileX), TileY, ENCLOSING_FRAME);
        L.BestScore =
            MinInt32((uint32_t)L.MinusYScore,
                     MinInt32((uint32_t)L.MinusXScore, MinInt32((uint32_t)L.PlusYScore, (uint32_t)L.PlusXScore)));
        if (L.MinusYScore > L.BestScore) {
            BLOCK(MinusY);
        }
        if (L.MinusXScore > L.BestScore) {
            BLOCK(MinusX);
        }
        if (L.PlusXScore > L.BestScore) {
            BLOCK(PlusX);
        }
        if (L.PlusYScore > L.BestScore) {
            BLOCK(PlusY);
        }
        L.SampleDistance++;
    } while (L.TryMinusX + L.TryMinusY + L.TryPlusY + L.TryPlusX > 1);
    if (L.TryMinusX == 1)
        L.Result = 3;
    if (L.TryMinusY == 1)
        L.Result = 2;
    if (L.TryPlusY == 1)
        L.Result = 0;
    if (L.TryPlusX == 1)
        L.Result = 1;
    return L.Result;
}
#undef BLOCK
#undef SAMPLED
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164a7d */
/* FRAME 8 */
uint16_t NEAR AdvanceRiverOneTile(TPoint *RiverCell, uint8_t *IncomingDirection)
{
    uint16_t Result;
    uint8_t EntryHeight, CandidateHeight, NextDirection;
    uint16_t EditResult;
    _AL = *IncomingDirection;
    if (_AL == 0 || _AL == 1)
        EntryHeight = MAP_CELL(TerrainHeightMap, RiverCell->X - 1, RiverCell->Y - 1);
    else if (_AL == 2 || _AL == 3)
        EntryHeight = MAP_CELL(TerrainHeightMap, RiverCell->X, RiverCell->Y);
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
            _AL = NextDirection;
            if (_AL == 0)
                RiverCell->Y++;
            else if (_AL == 1)
                RiverCell->X++;
            else if (_AL == 2)
                RiverCell->Y--;
            else if (_AL == 3)
                RiverCell->X--;
            *IncomingDirection = NextDirection;
        }
    }
    Result = EditResult;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164bea */
int8_t NEAR GetOppositeCardinalDirection(uint8_t Direction)
{
    int8_t Result;
    Result = (Direction + 2) % 4;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164c06 */
/* Nested in EraseFailedRiver. */
/* FRAME 2 */
uint16_t NEAR StepToAdjacentRiverTileForErasure(TPoint *CurrentCell, uint16_t Enclosing)
{
    uint16_t Result;
    Result = 0;
    if (MAP_CELL(TerrainBaseKindMap, CurrentCell->X, CurrentCell->Y - 1) >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->Y--;
    else if (MAP_CELL(TerrainBaseKindMap, CurrentCell->X - 1, CurrentCell->Y) >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->X--;
    else if (MAP_CELL(TerrainBaseKindMap, CurrentCell->X, CurrentCell->Y + 1) >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->Y++;
    else if (MAP_CELL(TerrainBaseKindMap, CurrentCell->X + 1, CurrentCell->Y) >= FIRST_RIVER_BRIDGE_TERRAIN)
        CurrentCell->X++;
    else
        Result = 1;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164cb1 */
/* FRAME 2 */
void NEAR EraseFailedRiver(TPoint RiverCell, uint8_t Direction)
{
    uint16_t EraseResult;
    StepCellInCardinalDirection(&RiverCell, GetOppositeCardinalDirection(Direction));
    if (MAP_CELL(TerrainBaseKindMap, RiverCell.X, RiverCell.Y) >= FIRST_RIVER_BRIDGE_TERRAIN)
        RefreshTerrainTile((uint8_t)RiverCell.X, (uint8_t)RiverCell.Y);
    EraseResult = StepToAdjacentRiverTileForErasure(&RiverCell, ENCLOSING_FRAME);
    for (;;) {
        if (EraseResult != 0)
            break;
        RefreshTerrainTile((uint8_t)RiverCell.X, (uint8_t)RiverCell.Y);
        EraseResult = StepToAdjacentRiverTileForErasure(&RiverCell, ENCLOSING_FRAME);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164d19 */
/* FRAME 8 */
void NEAR GenerateSingleRiver(void)
{
    struct {
        uint16_t RiverResult;
        uint8_t UnusedByte, Direction;
        TPoint RiverCell;
    } L;
    if (ChooseRiverSourceCandidate(&L.RiverCell)) {
        L.RiverResult = PlaceRiverSourcePair(&L.RiverCell, &L.Direction);
        if (L.RiverResult == 0) {
            do
                L.RiverResult = AdvanceRiverOneTile(&L.RiverCell, &L.Direction);
            while (GetMaxCellHeight(L.RiverCell.X, L.RiverCell.Y) != 0 && L.RiverResult == 0);
            if (L.RiverResult != 0)
                EraseFailedRiver(L.RiverCell, L.Direction);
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
    RiverIndex = 1;
    if (RiverIndex > Last)
        return;
    for (;; RiverIndex++) {
        GenerateSingleRiver();
        if (RiverIndex == Last)
            break;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164dae */
/* FRAME 2 */
void NEAR PopulateTerrainVariantsAndPalmTrees(void)
{
    uint8_t Col, Row;
    for (Row = 1;; Row++) {
        for (Col = 1;; Col++) {
            if (MAP_CELL(TerrainBaseKindMap, Col, Row) == GRASS_TERRAIN ||
                MAP_CELL(TerrainBaseKindMap, Col, Row) == SAND_TERRAIN ||
                MAP_CELL(TerrainBaseKindMap, Col, Row) == GRASS_SAND_TERRAIN) {
                if (MAP_CELL(TerrainBaseKindMap, Col, Row) != GRASS_SAND_TERRAIN) {
                    if (MAP_CELL(TerrainSlopeKindMap, Col, Row) == 16)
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
                        _CL = Random(2);
                        TileVisualVariantMap[Col][Row] = _CL;
                    }
                }
                if (MAP_CELL(StructureTileKindMap, Col, Row) == 255)
                    if (Random(100) < InitialPalmTreeChance) {
                        StructureTileKindMap[Col][Row] = PALM_TREE_TILE_KIND;
                        _CL = LONG_SUM(
                            (int32_t)Random(TileRenderDefinitionsPtr[PALM_TREE_TILE_KIND].VariantCount),
                            (int32_t)(int)(MAP_CELL(TileVisualVariantMap, Col, Row) *
                                           (uint16_t)TileRenderDefinitionsPtr[PALM_TREE_TILE_KIND].FramePeriod));
                        TileVisualVariantMap[Col][Row] = _CL;
                    }
            }
            if (Col == LAST_INTERIOR_TILE)
                break;
        }
        if (Row == LAST_INTERIOR_TILE)
            break;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00164fd1 */
/* a cell's height times four less its four neighbours', the last subtracted read first */
#define HEIGHT_ABOVE_NEIGHBOURS(X, Y)                                                                                  \
    WORD_DIFFERENCE(                                                                                                   \
        MAP_CELL(TerrainHeightMap, X, (Y) + 1),                                                                        \
        WORD_DIFFERENCE(MAP_CELL(TerrainHeightMap, (X) + 1, Y),                                                        \
                        (_SI = MAP_CELL(TerrainHeightMap, X, (Y) - 1), _CX = MAP_CELL(TerrainHeightMap, (X) - 1, Y),   \
                         MAP_CELL(TerrainHeightMap, X, Y) * 4 - (int)_CX - (int)_SI)))
/* FRAME 6 */
void NEAR SmoothTerrainHeights(void)
{
    int HeightAboveNeighbours;
    uint16_t TileX, TileY;
    for (TileX = 1;; TileX++) {
        for (TileY = 1;; TileY++) {
            HeightAboveNeighbours = (int16_t)HEIGHT_ABOVE_NEIGHBOURS(TileX, TileY);
            if (HeightAboveNeighbours >= 3)
                LowerHeightAboveZero(TileX, TileY);
            else if (HeightAboveNeighbours <= -3)
                RaiseHeightWithinBounds(TileX, TileY);
            if (TileY == 249)
                break;
        }
        if (TileX == 249)
            break;
    }
    for (TileX = 249;; TileX--) {
        for (TileY = 249;; TileY--) {
            HeightAboveNeighbours = (int16_t)HEIGHT_ABOVE_NEIGHBOURS(TileX, TileY);
            if (HeightAboveNeighbours >= 3)
                LowerHeightAboveZero(TileX, TileY);
            else if (HeightAboveNeighbours <= -3)
                RaiseHeightWithinBounds(TileX, TileY);
            if (TileY == 1)
                break;
        }
        if (TileX == 1)
            break;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016517b */
#define WATER_WITHOUT_EFFECT_SLOPE 16
/* Nested in ApplyInitialCoarseMapEffects. */
void NEAR ApplyInitialCoarseCellEffects(uint8_t TileX, uint8_t TileY, uint16_t Enclosing)
{
    if (MAP_CELL(TerrainBaseKindMap, TileX, TileY) >= FIRST_RIVER_BRIDGE_TERRAIN)
        ScaleCoarseMapAtPoint(TileX, TileY, 112);
    if (MAP_CELL(TerrainBaseKindMap, TileX, TileY) == WATER_TERRAIN)
        if (MAP_CELL(TerrainSlopeKindMap, TileX, TileY) != WATER_WITHOUT_EFFECT_SLOPE)
            ScaleCoarseMapAtPoint(TileX, TileY, 108);
    if (MAP_CELL(TerrainBaseKindMap, TileX, TileY) == SAND_TERRAIN)
        if (MAP_CELL(TerrainHeightMap, TileX, TileY) <= 1)
            ScaleCoarseMapAtPoint(TileX, TileY, 101);
    if (MAP_CELL(StructureTileKindMap, TileX, TileY) != 255)
        ApplyTileCoarseMapEffect(TileX, TileY, MAP_CELL(StructureTileKindMap, TileX, TileY), 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001652a4 */
/* FRAME 2 */
void NEAR ApplyInitialCoarseMapEffects(void)
{
    uint8_t ScanTileX, ScanTileY;
    for (ScanTileX = 0;; ScanTileX++) {
        for (ScanTileY = 0;; ScanTileY++) {
            ApplyInitialCoarseCellEffects(ScanTileX, ScanTileY, ENCLOSING_FRAME);
            if (ScanTileY == LAST_MAP_TILE)
                break;
        }
        if (ScanTileX == LAST_MAP_TILE)
            break;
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
        _AX = TerrainGeneratorMode;
        if (_AX == 0)
            GenerateClosedPathTerrain();
        else if (_AX == 1)
            GenerateScatteredTerrain(20);
        else if (_AX == 2)
            GenerateCentralTerrain();
        FreeMem(MapWorkspaceGrids[13], TERRAIN_POLYGON_BYTES);
        PROGRESS_STEP(FreeMem(MapWorkspaceGrids[14], TERRAIN_POLYGON_BYTES), 26);
        PROGRESS_STEP(SmoothTerrainHeights(), 32);
        PROGRESS_STEP(UpdateAllTerrainSlopes(), 48);
        PROGRESS_STEP(PopulateTerrainVariantsAndPalmTrees(), 51);
        PROGRESS_STEP(GenerateRivers(*(uint16_t NEAR *)GeneratedRiverCountBytes), 70);
        PROGRESS_STEP(RebuildLandRegions(), 74);
        PROGRESS_STEP(ApplyInitialCoarseMapEffects(), 100);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001653fe */
#define LEVEL_BOTH_POINTS(Height)                                                                                      \
    LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, Height, Actor, &Cost);                                     \
    LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, Height, Actor, &Cost)
#define IS_AT_HEIGHT(Point, Height) RIGHT_FIRST(_CX, TerrainHeightMap[Point.X][Point.Y], ==, Height)
/* FRAME 18 */
uint8_t TryLevelTerrainEdge(int Y, int X, uint8_t Direction, uint8_t Actor)
{ /* levels the two vertices of the tile edge facing Direction, then one step beyond if the tile stays uneven */
    uint8_t Result;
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
    Result = Outcome;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00165653 */
#define MAP_FILE ENCLOSING_LOCAL(Enclosing, 256) /* LoadMapDataGrids' MapFile */
/* FRAME 4 */
void NEAR ReadMapDataGrid(uint16_t (*Grid)[5], uint16_t Enclosing)
{
    struct {
        uint16_t Column, Row;
    } L;
    for (L.Row = 0;; L.Row++) {
        for (L.Column = 0;; L.Column++) {
            _CX = (uint16_t)ReadInteger(MAP_FILE);
            FAR_CELL(uint16_t, Grid, L.Row, L.Column, _DX) = _CX;
            ReadEnd(MAP_FILE);
            if (L.Column == 4)
                break;
        }
        ReadLnEnd(MAP_FILE);
        if (L.Row == 4)
            break;
    }
    ReadLnEnd(MAP_FILE);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001656ce */
#define READ_GRID(Slot) ReadMapDataGrid((uint16_t (*)[5])MapWorkspacePointers[Slot], ENCLOSING_FRAME)
/* FRAME 512 */
void NEAR LoadMapDataGrids(void)
{
    struct {
        uint8_t Temp[256];
        uint8_t MapFile[256];
    } L;
    AssignText(L.MapFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x56C1)), L.Temp)); /* Maperste.dat */
    ResetText(L.MapFile);
    ReadLnEnd(L.MapFile);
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
    CloseText(L.MapFile);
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
