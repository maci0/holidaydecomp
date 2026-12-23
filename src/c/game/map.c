/* MAP.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "game/map.h"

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
        for (;;) {
            if (TerrainHeightMap[X][Y] >= TargetHeight || EditResult != 0)
                break;
            EditResult = RaiseTerrainVertexWithCost(X, Y, ActorIndex, &StepCost);
            *TotalCost = LONG_SUM(StepCost, *TotalCost);
        }
        for (;;) {
            if (TerrainHeightMap[X][Y] <= TargetHeight || EditResult != 0)
                break;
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
        for (;;) {
            if (TerrainHeightMap[VertexX][VertexY] >= TargetHeight || EditResult != 0)
                break;
            EditResult = RaiseTerrainVertexFree(VertexX, VertexY);
        }
        for (;;) {
            if (TerrainHeightMap[VertexX][VertexY] <= TargetHeight || EditResult != 0)
                break;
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016354c */
/* the vertex height plus the slope kind's delta is the height at (X, Y); Delphi evaluates right operands first */
#define CORNER_FITS(Corner, X, Y)                                                                                      \
    ((_SI = (_DX = (Y), TerrainHeightMap[X][_DX]),                                                                     \
      (_CX = SlopeCornerHeightDeltas[SlopeKind][Corner], MAP_CELL(TerrainHeightMap, TileX, TileY)) + (int)_CX) == _SI)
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
                for (;;) {
                    if (!(!(CORNER_FITS(0, TileX, TileY - 1) && CORNER_FITS(1, TileX - 1, TileY - 1) &&
                            CORNER_FITS(2, TileX - 1, TileY)) &&
                          SlopeKind <= 18))
                        break;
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016412c */
/* MapWorkspacePointers[Slot] as the TMapDataGrid it points to, at the chosen terrain preset */
#define PRESET(Slot)                                                                                                   \
    (((uint16_t (*)[5])MapWorkspacePointers[Slot])[*(uint16_t NEAR *)TerrainPresetRowBytes]                            \
                                                  [*(uint16_t NEAR *)TerrainPresetColumnBytes])
void NEAR GenerateCentralTerrain(void)
{
    ScatterTerrainPolygonsInCircle(125, 125, PRESET(2), PRESET(3), 35);
    ScatterTerrainPolygonsInCircle(Random(50) + 100, Random(50) + 100, PRESET(2) - 30, PRESET(4), 20);
}
#undef PRESET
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
        _CL = GraphicIndex + 55; /* FirstRiverBridgeTerrainKind */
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
void NEAR StepCellInCardinalDirection(uint16_t *Cell, uint8_t Direction)
{
    if (Direction == 0)
        Cell[1]++;
    else if (Direction == 1)
        Cell[0]++;
    else if (Direction == 2)
        Cell[1]--;
    else if (Direction == 3)
        Cell[0]--;
}
#endif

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
    /* Delphi loads each column index into DX first; 0x37 is FirstRiverBridgeTerrainKind */
    if (MAP_CELL(TerrainBaseKindMap, TileX - 1, TileY) >= 0x37 ||
        MAP_CELL(TerrainBaseKindMap, TileX + 1, TileY) >= 0x37 ||
        MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) >= 0x37 ||
        MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) >= 0x37)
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
{ /* 55 is FirstRiverBridgeTerrainKind */
    int Result;
    uint16_t AdjacentCount;
    AdjacentCount = 0;
    if (TerrainBaseKindMap[TileX - 1][TileY] >= 55)
        AdjacentCount++;
    if (TerrainBaseKindMap[TileX][TileY - 1] >= 55)
        AdjacentCount++;
    if (TerrainBaseKindMap[TileX + 1][TileY] >= 55)
        AdjacentCount++;
    if (TerrainBaseKindMap[TileX][TileY + 1] >= 55)
        AdjacentCount++;
    Result = AdjacentCount;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164bea */
int8_t NEAR GetOppositeCardinalDirection(uint8_t Direction)
{
    int8_t Result;
    Result = (Direction + 2) % 4;
    return Result;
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
