/* MAP.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "ui/progress.h"
#include "ui/background.h"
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
                    for (;;) {
                        if (!(!(CORNER_FITS(0, TileX, TileY - 1) && CORNER_FITS(1, TileX - 1, TileY - 1) &&
                                CORNER_FITS(2, TileX - 1, TileY)) &&
                              SlopeKind <= 18))
                            break;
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

/* MapWorkspacePointers[Slot] as the TMapDataGrid it points to, at the chosen terrain preset */
#define PRESET(Slot) (((uint16_t (*)[5])MapWorkspacePointers[Slot])[TerrainPresetRow][TerrainPresetColumn])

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
