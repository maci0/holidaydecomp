/* UEMAP2.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "ui/overview_map.h"

#define THUMB_SIZE 14 /* pixels, along the scroll bar */

#define OVERVIEW_BOUND(Window, Control) (Window->LayoutControlBounds[Window->LayoutIndex][Control])
#ifdef __BORLANDC__ /* the control offset is formed first, in DX */
#define CONTROL_BOUNDS(Window, Control)                                                                                \
    (_DX = (int)(Control) << 3, (TRect *)((uint8_t *)(Window)->LayoutControlBounds[(Window)->LayoutIndex] + _DX))
#else
#define CONTROL_BOUNDS(Window, Control) (&OVERVIEW_BOUND((Window), Control))
#endif
#define IS_ROAD_OR_BRIDGE(Kind)                                                                                        \
    (IN_RANGE(Kind, FIRST_ROAD_TERRAIN, LAST_RIVER_BRIDGE_TERRAIN) ||                                                  \
     IN_RANGE(Kind, FIRST_BRIDGE_SPAN_TERRAIN, LAST_BRIDGE_SPAN_TERRAIN))
#define IS_RIVER(Kind) ((Kind) > LAST_RIVER_BRIDGE_TERRAIN && (Kind) <= LAST_RIVER_TERRAIN)

#ifdef SPLICE
/* ADDRESS: MAIN 0x001702e9 */
/* FRAME 2 */
uint8_t HitTestOverviewControl(uint16_t PixelX, uint16_t PixelY, int8_t ControlIndex, TOverviewWindowView *Window)
{
    uint8_t Result;
    Result = PointWithinBounds(PixelX, PixelY, CONTROL_BOUNDS(Window, ControlIndex)->Left,
                               CONTROL_BOUNDS(Window, ControlIndex)->Top, CONTROL_BOUNDS(Window, ControlIndex)->Right,
                               CONTROL_BOUNDS(Window, ControlIndex)->Bottom);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017038d */
/* FRAME 2 */
void OverviewPixelsToMapCell(int PixelX, int PixelY, int *CellX, int *CellY, int *PixelRemainderX, int *PixelRemainderY,
                             TOverviewWindowView *Window)
{
    int HalfProjectedX;
    HalfProjectedX = (PixelX + Window->MapScrollPixelX) / 2;
    /* biased by 1000 so negative halves round down */
    *CellY = (UNFOLDED(PixelY + Window->MapScrollPixelY - HalfProjectedX + 250) + 1000) / 2 - 500;
    *PixelRemainderY = (PixelY + Window->MapScrollPixelY - HalfProjectedX + 250) % 2;
    *CellX = (UNFOLDED(PixelY + Window->MapScrollPixelY + HalfProjectedX - 250) + 1000) / 2 - 500;
    *PixelRemainderX = (PixelX + Window->MapScrollPixelX) % 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170422 */
uint16_t ProjectOverviewPixelX(uint16_t CellX, uint16_t CellY, TOverviewWindowView *Window)
{
    uint16_t Result;
    Result = (CellX - CellY + 250) * 2 - Window->MapScrollPixelX;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170443 */
uint16_t ProjectOverviewPixelY(uint16_t CellX, uint16_t CellY, TOverviewWindowView *Window)
{
    uint16_t Result;
    Result = CellX + CellY - Window->MapScrollPixelY;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017045f */
/* FRAME 2 */
uint16_t GetOwnershipReliefAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN &&
        IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = 50;
    else
        Result = 48;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001704b1 */
/* FRAME 2 */
uint16_t GetOwnershipReliefAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY]))
        Result = 24;
    else if (IS_RIVER(TerrainBaseKindMap[CellX][CellY]))
        Result = 26;
    else if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = (OwnerPaletteIndices[TileOwnerIdMap[CellX][CellY]] - 1) * 2;
    else if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
        Result = (uint16_t)MinInt32((TerrainHeightMap[CellX][CellY] - 3) * 2, 36);
    else
        Result = TerrainHeightMap[CellX][CellY] * 2 + 26;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001705f8 */
/* FRAME 2 */
uint16_t GetOwnershipSlopeAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY])) {
        if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
            Result = 54;
        else if (TerrainBaseKindMap[CellX][CellY] == 0 || TerrainBaseKindMap[CellX][CellY] == 4)
            Result = 52;
        else
            Result = 48;
    } else
        Result = 48;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170684 */
/* FRAME 2 */
uint16_t GetOwnershipSlopeAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY]))
        Result = 24;
    else if (IS_RIVER(TerrainBaseKindMap[CellX][CellY]))
        Result = 26;
    else if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = (OwnerPaletteIndices[TileOwnerIdMap[CellX][CellY]] - 1) * 2;
    else
        Result = TerrainSlopeKindMap[CellX][CellY] * 2;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170786 */
/* FRAME 2 */
uint16_t GetTerrainReliefAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (TerrainBaseKindMap[CellX][CellY] == 1 ||
        (TerrainBaseKindMap[CellX][CellY] >= 0x19 && TerrainBaseKindMap[CellX][CellY] <= 0x27))
        Result = 50;
    else
        Result = 48;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001707df */
/* FRAME 2 */
uint16_t GetTerrainReliefAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (TerrainBaseKindMap[CellX][CellY] >= 55 && TerrainBaseKindMap[CellX][CellY] <= 94)
        Result = 26;
    else if (TerrainBaseKindMap[CellX][CellY] == 1 ||
             (TerrainBaseKindMap[CellX][CellY] >= 25 && TerrainBaseKindMap[CellX][CellY] <= 39))
        Result = MinInt32(((int)TerrainHeightMap[CellX][CellY] - 3) * 2, 36);
    else
        Result = TerrainHeightMap[CellX][CellY] * 2 + 26;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001708a8 */
/* FRAME 2 */
uint16_t GetTerrainSlopeAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (TerrainBaseKindMap[CellX][CellY] >= 0x37 && TerrainBaseKindMap[CellX][CellY] <= 0x5E)
        Result = 48;
    else if (TerrainBaseKindMap[CellX][CellY] == 1 ||
             (TerrainBaseKindMap[CellX][CellY] >= 0x19 && TerrainBaseKindMap[CellX][CellY] <= 0x27))
        Result = 54;
    else
        Result = 52;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170934 */
/* FRAME 2 */
uint16_t GetTerrainSlopeAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (TerrainBaseKindMap[CellX][CellY] >= 0x37 && TerrainBaseKindMap[CellX][CellY] <= 0x5E)
        Result = 26;
    else
        Result = TerrainSlopeKindMap[CellX][CellY] * 2;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017098c */
/* FRAME 2 */
uint16_t GetStructureReliefAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (!IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = 56;
    else if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN &&
             IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = 50;
    else
        Result = 48;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170a0a */
/* FRAME 2 */
uint16_t GetStructureReliefAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY])) {
        Result = 24;
        return Result;
    }
    if (IS_RIVER(TerrainBaseKindMap[CellX][CellY])) {
        Result = 26;
        return Result;
    }
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = (PlacementRules[StructureTileKindMap[CellX][CellY]].ClassID << 1) + 2;
    else if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
        Result = (uint16_t)MinInt32((TerrainHeightMap[CellX][CellY] - 3) * 2, 36);
    else
        Result = TerrainHeightMap[CellX][CellY] * 2 + 26;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170b57 */
/* FRAME 2 */
uint16_t GetStructureSlopeAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (!IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = 56;
    else if (IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY])) {
        if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
            Result = 54;
        else if (TerrainBaseKindMap[CellX][CellY] == 0 || TerrainBaseKindMap[CellX][CellY] == 4)
            Result = 52;
        else
            Result = 48;
    } else
        Result = 48;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170c10 */
/* FRAME 2 */
uint16_t GetStructureSlopeAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY])) {
        Result = 24;
        return Result;
    }
    if (IS_RIVER(TerrainBaseKindMap[CellX][CellY])) {
        Result = 26;
        return Result;
    }
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        Result = (PlacementRules[StructureTileKindMap[CellX][CellY]].ClassID << 1) + 2;
    else
        Result = TerrainSlopeKindMap[CellX][CellY] * 2;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d18 */
uint16_t GetCoarseValuesAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    Result = 58;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d28 */
/* FRAME 2 */
uint16_t GetCoarseValuesAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    _AX = GetCoarseMapValue(CellX, CellY) * 36;
    _CX = 255;
    _DX = (int)_AX / (int)_CX;
    Result = 36 - _DX;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d53 */
uint16_t GetTileRatingAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    Result = 60;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d63 */
/* FRAME 2 */
uint16_t GetTileRatingAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY])) {
        Result = 36;
    } else {
        _DX = CellY;
        _DX = (int)(TileRatingMap[CellX][_DX] << 5) / 100;
        Result = 32 - _DX;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170dc2 */
uint16_t GetStructureClassesAtlasX(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    Result = 56;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00170dd2 */
/* FRAME 2 */
uint16_t GetStructureClassesAtlasY(uint16_t CellX, uint16_t CellY)
{
    uint16_t Result;
    if (StructureTileKindMap[CellX][CellY] == PALM_TREE_TILE_KIND) {
        Result = 30;
        return Result;
    }
    if (!IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY])) {
        if (PlacementRules[StructureTileKindMap[CellX][CellY]].ClassID == 6)
            Result = 32;
        else
            Result = 34;
    } else {
        if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY])) {
            Result = 34;
            return Result;
        }
        if (IN_RANGE(TerrainBaseKindMap[CellX][CellY], FIRST_RIVER_BRIDGE_TERRAIN, LAST_RIVER_TERRAIN))
            Result = 32;
        else
            Result = 36;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00170eeb */
#define BACKDROP_WIDTH 48
#define BACKDROP_HEIGHT 38
#define COLUMNS ((int)(Right - Left) / BACKDROP_WIDTH)
#define ROWS ((int)(Bottom - Top) / BACKDROP_HEIGHT)
/* the part the whole backdrop tiles leave at the right and at the bottom */
#define REST_LEFT ((int)(COLUMNS * BACKDROP_WIDTH + Left))
#define REST_TOP ((int)(ROWS * BACKDROP_HEIGHT + Top))
#define REST_WIDTH RIGHT_FIRST(_DX, (int)Right, -, REST_LEFT)
#define REST_HEIGHT RIGHT_FIRST(_DX, (int)Bottom, -, REST_TOP)
#define TILE_LEFT ((int)(L.PixelX * BACKDROP_WIDTH + Left))
#define TILE_TOP ((int)(L.PixelY * BACKDROP_HEIGHT + Top))
/* FRAME 28 */
void BlitOverviewTiles(uint16_t Left, uint16_t Top, uint16_t Right, uint16_t Bottom, TAtlasCoordinate AtlasX,
                       TAtlasCoordinate AtlasY, void *Window)
{
    struct {
        int LastColumn, Last;
        uint16_t SourceDC, DestinationDC;
        int PixelRemainderX, PixelRemainderY, CellX, CellY;
        int Unused[4];
        int PixelY, PixelX;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(((TOverviewWindowView *)Window)->MapImage));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(((TOverviewWindowView *)Window)->MapTileAtlas));
    L.Last = ROWS - 1;
    L.PixelY = 0;
    if (L.PixelY <= L.Last) {
        for (;; L.PixelY++) {
            L.LastColumn = COLUMNS - 1;
            L.PixelX = 0;
            if (L.PixelX <= L.LastColumn) {
                for (;; L.PixelX++) {
                    BitBlt(L.DestinationDC, TILE_LEFT, TILE_TOP, BACKDROP_WIDTH, BACKDROP_HEIGHT, L.SourceDC, 0, 0,
                           SRCCOPY);
                    if (L.PixelX == L.LastColumn)
                        break;
                }
            }
            if (L.PixelY == L.Last)
                break;
        }
    }
    L.Last = ROWS - 1;
    L.PixelY = 0;
    if (L.PixelY <= L.Last) {
        for (;; L.PixelY++) {
            BitBlt(L.DestinationDC, REST_LEFT, TILE_TOP, REST_WIDTH, BACKDROP_HEIGHT, L.SourceDC, 0, 0, SRCCOPY);
            if (L.PixelY == L.Last)
                break;
        }
    }
    L.Last = COLUMNS - 1;
    L.PixelX = 0;
    if (L.PixelX <= L.Last) {
        for (;; L.PixelX++) {
            BitBlt(L.DestinationDC, TILE_LEFT, REST_TOP, BACKDROP_WIDTH, REST_HEIGHT, L.SourceDC, 0, 0, SRCCOPY);
            if (L.PixelX == L.Last)
                break;
        }
    }
    BitBlt(L.DestinationDC, REST_LEFT, REST_TOP, REST_WIDTH, REST_HEIGHT, L.SourceDC, 0, 0, SRCCOPY);
    L.PixelY = Top - 2;
    ARM_ENDS();
    for (;;) {
        if (L.PixelY > (int)(Bottom + 2))
            break;
        L.PixelX = Left - 1;
        ARM_ENDS();
        for (;;) {
            if (L.PixelX > (int)(Right + 1))
                break;
            OverviewPixelsToMapCell(L.PixelX, L.PixelY, &L.CellX, &L.CellY, &L.PixelRemainderX, &L.PixelRemainderY,
                                    Window);
            if (IsValidPackedMapPoint(*(int32_t *)&L.CellX) &&
                MAP_CELL(TerrainBaseKindMap, L.CellX, L.CellY) != WATER_TERRAIN)
                BitBlt(L.DestinationDC, L.PixelX - L.PixelRemainderX, L.PixelY - L.PixelRemainderY - 2, 2, 2,
                       L.SourceDC, AtlasX(L.CellX, L.CellY), AtlasY(L.CellX, L.CellY), SRCCOPY);
            L.PixelX = L.PixelX + 2;
        }
        L.PixelY = L.PixelY + 2;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001711b4 */
void DrawOverviewOwnershipRelief(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                                 TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetOwnershipReliefAtlasX, GetOwnershipReliefAtlasY,
                      Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001711e1 */
void DrawOverviewStructureRelief(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                                 TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureReliefAtlasX, GetStructureReliefAtlasY,
                      Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017120e */
void DrawOverviewCoarseValues(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                              TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetCoarseValuesAtlasX, GetCoarseValuesAtlasY,
                      Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017123b */
void DrawOverviewStructureClasses(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                                  TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureClassesAtlasX,
                      GetStructureClassesAtlasY, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171268 */
void DrawOverviewTileRatings(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                             TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTileRatingAtlasX, GetTileRatingAtlasY, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171295 */
void DrawOverviewTerrainRelief(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                               TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTerrainReliefAtlasX, GetTerrainReliefAtlasY,
                      Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001712c2 */
void DrawOverviewStructureSlopes(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                                 TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureSlopeAtlasX, GetStructureSlopeAtlasY,
                      Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001712ef */
void DrawOverviewOwnershipSlopes(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                                 TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetOwnershipSlopeAtlasX, GetOwnershipSlopeAtlasY,
                      Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017131c */
void DrawOverviewTerrainSlopes(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                               TOverviewWindowView *Window)
{
    BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTerrainSlopeAtlasX, GetTerrainSlopeAtlasY,
                      Window);
}
#endif

#ifdef __BORLANDC__
#define OUTLINE_X(Window)                                                                                              \
    (_DX = OutlineGeometry[MapFacing][6], MainScreenFormPtr->ScrollCoordinateX * 2 - 1 - Window->MapScrollPixelX - _DX)
#define OUTLINE_Y(Window)                                                                                              \
    (_DX = OutlineGeometry[MapFacing][7], MainScreenFormPtr->ScrollCoordinateY - Window->MapScrollPixelY - _DX)
#else
#define OUTLINE_X(Window)                                                                                              \
    (MainScreenFormPtr->ScrollCoordinateX * 2 - 1 - Window->MapScrollPixelX - OutlineGeometry[MapFacing][6])
#define OUTLINE_Y(Window)                                                                                              \
    (MainScreenFormPtr->ScrollCoordinateY - Window->MapScrollPixelY - OutlineGeometry[MapFacing][7])
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171349 */
/* FRAME 4 */
void DrawOverviewViewportOutline(TOverviewWindowView *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->MapImage));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->ViewportOutlineBitmap));
    BitBlt(L.DestinationDC, OUTLINE_X(Window), OUTLINE_Y(Window), OutlineGeometry[MapFacing][0],
           OutlineGeometry[MapFacing][1], L.SourceDC, OutlineGeometry[MapFacing][2], OutlineGeometry[MapFacing][3],
           0x008800C6L);
    BitBlt(L.DestinationDC, OUTLINE_X(Window), OUTLINE_Y(Window), OutlineGeometry[MapFacing][0],
           OutlineGeometry[MapFacing][1], L.SourceDC, OutlineGeometry[MapFacing][4], OutlineGeometry[MapFacing][5],
           0x00660046L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171485 */
/* FRAME 4 */
void EraseOverviewViewportOutline(TOverviewWindowView *Window)
{
    struct {
        int OutlineY;
        int OutlineX;
    } L;
    L.OutlineX = OUTLINE_X(Window);
    L.OutlineY = OUTLINE_Y(Window);
    DrawOverviewPixels(L.OutlineX - 1, L.OutlineY - 1, OutlineGeometry[MapFacing][0] + L.OutlineX,
                       OutlineGeometry[MapFacing][1] + L.OutlineY, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171504 */
void RefreshOverviewMapArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                            TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(63, FirstCellX, FirstCellY, LastCellX, LastCellY, 0, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171534 */
void RefreshOverviewTileRatingArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                   TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(16, FirstCellX, FirstCellY, LastCellX, LastCellY, 0, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171564 */
void RefreshOverviewPlacementArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                  TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171594 */
void RefreshOverviewRemovalArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001715c4 */
void RefreshOverviewCoarseValueArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                    TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(4, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001715f4 */
void RefreshOverviewRouteArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                              TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171624 */
void RefreshOverviewChangedArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171654 */
void RefreshOverviewLayers1To4Area(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                   TOverviewWindowView *Window)
{
    RedrawOverviewMapCellRect(30, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171684 */
void RedrawOverviewMapCellRect(uint8_t LayerMask, uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX,
                               uint16_t LastCellY, uint8_t ExpandLayerBounds, void *Window)
{
    RedrawOverviewPixelRect(
        LayerMask, WORD_DIFFERENCE((LastCellY - FirstCellY) * 2, ProjectOverviewPixelX(FirstCellX, FirstCellY, Window)),
        ProjectOverviewPixelY(FirstCellX, FirstCellY, Window),
        WORD_RIGHT_FIRST(_DX, (LastCellY - FirstCellY) * 2, +, ProjectOverviewPixelX(LastCellX, LastCellY, Window)),
        ProjectOverviewPixelY(LastCellX, LastCellY, Window) + 1, ExpandLayerBounds, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001716fa */
void DrawOverviewPixels(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                        TOverviewWindowView *Window)
{
    DrawOverviewPixelsForActiveLayer(0x3F, LeftPixel, TopPixel, RightPixel, BottomPixel, 0, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017171b */
void DrawOverviewExposedPixels(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                               TOverviewWindowView *Window)
{
    RedrawOverviewPixelsWithOutline(0x3F, LeftPixel, TopPixel, RightPixel, BottomPixel, 0, 0, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017173e */
void RedrawOverviewPixelRect(uint8_t LayerMask, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                             uint16_t BottomPixel, uint8_t ExpandLayerBounds, TOverviewWindowView *Window)
{
    RedrawOverviewPixelsWithOutline(LayerMask, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds, 1,
                                    Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171765 */
void RedrawOverviewPixelsWithOutline(uint8_t Layers, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                                     uint16_t BottomPixel, uint8_t ExpandLayerBounds, uint8_t EraseOldOutline,
                                     TOverviewWindowView *Window)
{
    _CL = Window->LayerIndex;
    if (IN_SMALL_SET(Layers, _CL)) {
        if (EraseOldOutline != 0)
            EraseOverviewViewportOutline(Window);
        DrawOverviewPixelsForActiveLayer(Layers, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds,
                                         Window);
        DrawOverviewViewportOutline(Window);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001717cf */
#define EXPANDED(Extent)                                                                                               \
    WORD_RIGHT_FIRST(_DX, LeftPixel, -, Extent), WORD_RIGHT_FIRST(_DX, TopPixel, -, Extent), Extent + RightPixel,      \
        Extent + BottomPixel, Window
void DrawOverviewPixelsForActiveLayer(uint8_t Layers, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                                      uint16_t BottomPixel, uint8_t ExpandLayerBounds, void *Window)
{
    _CL = ((TOverviewWindowView *)Window)->LayerIndex;
    if (IN_SMALL_SET(Layers, _CL)) {
        if (((TOverviewWindowView *)Window)->ReliefEnabled == 1) {
            switch (((TOverviewWindowView *)Window)->LayerIndex) {
                case 0:
                    DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
                case 1:
                    DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
                case 2:
                    if (ExpandLayerBounds != 0) {
                        DrawOverviewCoarseValues(EXPANDED(CoarseMapEffectExtent));
                        ARM_ENDS();
                    } else {
                        DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                        ARM_ENDS();
                    }
                    ARM_ENDS();
                    break;
                case 3:
                    if (ExpandLayerBounds != 0) {
                        DrawOverviewStructureClasses(EXPANDED(StructureClassEffectExtent));
                        ARM_ENDS();
                    } else {
                        DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                        ARM_ENDS();
                    }
                    ARM_ENDS();
                    break;
                case 4:
                    DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
                case 5:
                    DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
            }
        } else {
            switch (((TOverviewWindowView *)Window)->LayerIndex) {
                case 0:
                    DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
                case 1:
                    DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
                case 2:
                    if (ExpandLayerBounds != 0) {
                        DrawOverviewCoarseValues(EXPANDED(CoarseMapEffectExtent));
                        ARM_ENDS();
                    } else {
                        DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                        ARM_ENDS();
                    }
                    ARM_ENDS();
                    break;
                case 3:
                    if (ExpandLayerBounds != 0) {
                        DrawOverviewStructureClasses(EXPANDED(StructureClassEffectExtent));
                        ARM_ENDS();
                    } else {
                        DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                        ARM_ENDS();
                    }
                    ARM_ENDS();
                    break;
                case 4:
                    DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
                case 5:
                    DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    ARM_ENDS();
                    break;
            }
        }
    }
}
#undef EXPANDED
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171a49 */
void RedrawWholeOverview(TOverviewWindowView *Window)
{
    RedrawOverviewPixelsWithOutline(0x3F, 0, 0, Window->MapImageWidth, Window->MapImageHeight, 0, 0, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171a6e */
/* WIDE SUB */
/* FRAME 2 */
void PanOverviewMap(int DeltaX, int DeltaY, TOverviewWindowView *Window)
{
    uint16_t DestinationDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->MapImage));
    if (Window->MapScrollPixelX + DeltaX > Window->HorizontalScrollMaximum)
        DeltaX = Window->HorizontalScrollMaximum - Window->MapScrollPixelX;
    else if (Window->MapScrollPixelX + DeltaX < Window->HorizontalScrollMinimum)
        DeltaX = Window->HorizontalScrollMinimum - Window->MapScrollPixelX;
    if (Window->MapScrollPixelY + DeltaY > Window->VerticalScrollMaximum)
        DeltaY = Window->VerticalScrollMaximum - Window->MapScrollPixelY;
    else if (Window->MapScrollPixelY + DeltaY < Window->VerticalScrollMinimum)
        DeltaY = Window->VerticalScrollMinimum - Window->MapScrollPixelY;
    BitBlt(DestinationDC, (uint16_t)ClampNonNegative(-DeltaX), (uint16_t)ClampNonNegative(-DeltaY),
           DISTANCE(__abs__(DeltaX), Window->MapImageWidth), DISTANCE(__abs__(DeltaY), Window->MapImageHeight),
           DestinationDC, (uint16_t)ClampNonNegative(DeltaX), (uint16_t)ClampNonNegative(DeltaY), 0x00CC0020L);
    Window->MapScrollPixelX = (_AX = Window->MapScrollPixelX, _AX + DeltaX);
    Window->MapScrollPixelY = (_AX = Window->MapScrollPixelY, _AX + DeltaY);
    if (DeltaX > 0)
        DrawOverviewExposedPixels(Window->MapImageWidth - DeltaX, 0, Window->MapImageWidth, Window->MapImageHeight,
                                  Window);
    if (DeltaX < 0)
        DrawOverviewExposedPixels(0, 0, -DeltaX, Window->MapImageHeight, Window);
    if (DeltaY > 0)
        DrawOverviewExposedPixels((uint16_t)ClampNonNegative(-DeltaX), Window->MapImageHeight - DeltaY,
                                  (uint16_t)((int32_t)Window->MapImageWidth - ClampNonNegative(DeltaX)),
                                  Window->MapImageHeight, Window);
    if (DeltaY < 0)
        DrawOverviewExposedPixels((uint16_t)ClampNonNegative(-DeltaX), 0,
                                  (uint16_t)((int32_t)Window->MapImageWidth - ClampNonNegative(DeltaX)), -DeltaY,
                                  Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171c74 */
/* FRAME 4 */
/* Delphi TUebersichtsmap2.UmschaltbildMouseDown; shortened (Borland keeps 31 characters) */
void TUebersichtsmap2__UmschaltDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                    TOverviewWindowView *Self)
{
    struct {
        uint16_t DestinationDC, SourceDC;
    } L;
    if (Button == 0) { /* mbLeft */
        if (Self->ReliefEnabled == 1)
            L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->PressedReliefToggleBitmap));
        else
            L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->PressedSlopeToggleBitmap));
        L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->ReliefToggleImage));
        Self->PressedControl = 4;
        BitBlt(L.DestinationDC, 0, 0, 16, 16, L.SourceDC, 0, 0, SRCCOPY);
        TControl__Refresh(Self->ReliefToggleImage);
        PlaySoundEffect(8);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171d21 */
/* FRAME 4 */
/* Delphi TUebersichtsmap2.UmschaltbildMouseUp; shortened (Borland keeps 31 characters) */
void TUebersichtsmap2__UmschaltUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                  TOverviewWindowView *Self)
{
    struct {
        uint16_t DestinationDC, SourceDC;
    } L;
    if (Button == 0) { /* mbLeft */
        if (Self->PressedControl == 4 && PointWithinBounds(X, Y, 0, 0, 16, 16)) {
            if (Self->ReliefEnabled == 1)
                Self->ReliefEnabled = 0;
            else
                Self->ReliefEnabled = 1;
            RedrawWholeOverview(Self);
            TControl__Refresh(Self->MapImage);
        }
        if (Self->ReliefEnabled == 1)
            L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->ReliefToggleBitmap));
        else
            L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->SlopeToggleBitmap));
        L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->ReliefToggleImage));
        BitBlt(L.DestinationDC, 0, 0, 16, 16, L.SourceDC, 0, 0, SRCCOPY);
        TControl__Refresh(Self->ReliefToggleImage);
        PlaySoundEffect(10);
        Self->PressedControl = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171e25 */
void SyncOverviewScrollThumbs(TOverviewWindowView *Window)
{
    SetOverviewVerticalThumb(Window->MapScrollPixelY, Window);
    SetOverviewHorizontalThumb(Window->MapScrollPixelX, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171e4a */
void InitializeOverviewVerticalScroll(uint16_t MinimumScrollValue, uint16_t MaximumScrollValue, uint16_t ScrollValue,
                                      TOverviewWindowView *Window)
{
    Window->VerticalScrollMinimum = MinimumScrollValue;
    Window->VerticalScrollMaximum = MaximumScrollValue;
    Window->VerticalScrollValue = ScrollValue;
    DrawOverviewVerticalThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171e73 */
void SetOverviewVerticalThumb(uint16_t Value, TOverviewWindowView *Window)
{
    EraseOverviewVerticalThumb(Window);
    Window->VerticalScrollValue = Value;
    DrawOverviewVerticalThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171e96 */
/* FRAME 28 */
int32_t GetOverviewVerticalThumbY(TOverviewWindowView *Window)
{
    int32_t Result, Minimum, Maximum, ScrollValue, TrackStartY, TrackEndY, ThumbY;
    Minimum = Window->VerticalScrollMinimum;
    Maximum = Window->VerticalScrollMaximum;
    ScrollValue = Window->VerticalScrollValue;
    TrackStartY = SCROLL_ARROW_PIXELS;
    TrackEndY =
        UNFOLDED(((TControlFields *)Window->VerticalScrollImage)->Height - SCROLL_ARROW_PIXELS) - THUMB_TRAVEL_INSET;
    ThumbY = LONG_QUOTIENT(Maximum - Minimum, LONG_SUM(LONG_PRODUCT(TrackStartY, Maximum - Minimum),
                                                       LONG_PRODUCT(TrackEndY - TrackStartY, ScrollValue - Minimum)));
    Result = ThumbY;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171f52 */
/* FRAME 28 */
int32_t OverviewVerticalThumbYToScrollValue(int32_t ThumbY, TOverviewWindowView *Window)
{
    int32_t Result, Minimum, Maximum, ScrollValue, TrackStartY, TrackEndY, ThumbPixelY;
    Minimum = Window->VerticalScrollMinimum;
    Maximum = Window->VerticalScrollMaximum;
    ThumbPixelY = ThumbY;
    TrackStartY = SCROLL_ARROW_PIXELS;
    TrackEndY =
        UNFOLDED(((TControlFields *)Window->VerticalScrollImage)->Height - SCROLL_ARROW_PIXELS) - THUMB_TRAVEL_INSET;
    ScrollValue =
        LONG_QUOTIENT(TrackEndY - TrackStartY, LONG_SUM(LONG_PRODUCT(Minimum, TrackEndY - TrackStartY),
                                                        LONG_PRODUCT(Maximum - Minimum, ThumbPixelY - TrackStartY)));
    Result = ScrollValue;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017200e */
/* FRAME 4 */
void DrawOverviewVerticalThumb(TOverviewWindowView *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->VerticalScrollImage));
    BitBlt(L.DestinationDC, 0, GetOverviewVerticalThumbY(Window), 16, 19, L.SourceDC, 0, 16, 0x008800C6L); /* SRCAND */
    BitBlt(L.DestinationDC, 0, GetOverviewVerticalThumbY(Window), 16, 19, L.SourceDC, 16, 16,
           0x00660046L); /* SRCINVERT */
    TControl__Refresh(Window->VerticalScrollImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001720a5 */
void EraseOverviewVerticalThumb(TOverviewWindowView *Window)
{
    if (Window->LayoutIndex == 0)
        RestoreOverviewControlBitmap(&Window->VerticalScrollImage, 7, &Window->LargeVerticalScrollBitmap, Window);
    else
        RestoreOverviewControlBitmap(&Window->VerticalScrollImage, 7, &Window->SmallVerticalScrollBitmap, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001720f2 */
/* FRAME 2 */
void StepOverviewVerticalScroll(int ScrollDelta, TOverviewWindowView *Window)
{
    int NewScrollValue;
    NewScrollValue = Window->VerticalScrollValue + ScrollDelta;
    _AX = NewScrollValue;
    if ((int)_AX < Window->VerticalScrollMinimum)
        NewScrollValue = Window->VerticalScrollMinimum;
    else {
        _AX = NewScrollValue;
        if ((int)_AX > Window->VerticalScrollMaximum)
            NewScrollValue = Window->VerticalScrollMaximum;
    }
    EraseOverviewVerticalThumb(Window);
    Window->VerticalScrollValue = NewScrollValue;
    DrawOverviewVerticalThumb(Window);
    PanOverviewMap(0, Window->VerticalScrollValue - Window->MapScrollPixelY, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017216e */
void TUebersichtsmap2__NSScrolltimerTimer(TObject Sender, TOverviewWindowView *Self)
{
    switch ((uint16_t)COMPONENT_TAG(Self->ScrollTimers[0])) { /* NSScrolltimer direction */
        case 0:
            break;
        case 1:
            StepOverviewVerticalScroll(-5, Self);
            break;
        case 2:
            StepOverviewVerticalScroll(-30, Self);
            break;
        case 3:
            StepOverviewVerticalScroll(30, Self);
            break;
        case 4:
            StepOverviewVerticalScroll(5, Self);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001721c7 */
void StartOverviewVerticalScroll(int Direction, TObject UnusedWindow)
{
    COMPONENT_TAG(OverviewMapFormPtr->ScrollTimers[0]) = Direction;
    TTimer__SetEnabled(1, OverviewMapFormPtr->ScrollTimers[0]);
    ActorFrameEnabled = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001721fa */
void StopOverviewVerticalScroll(void *UnusedWindow)
{
    COMPONENT_TAG(OverviewMapFormPtr->ScrollTimers[0]) = 0;
    TTimer__SetEnabled(0, OverviewMapFormPtr->ScrollTimers[0]);
    ActorFrameEnabled = 1;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0017222b */
/* Delphi TUebersichtsmap2.NSScrollBildMouseDown; shortened like NSScrollMove */
#define SCROLLBAR ((TControlFields *)Self->VerticalScrollImage)
#define DRAW_PRESSED_ARROW(Bitmap, Top)                                                                                \
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap));                                                         \
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->VerticalScrollImage));                                  \
    BitBlt(DestinationDC, 0, Top, 16, 16, SourceDC, 0, 0, SRCCOPY)
/* FRAME 4 */
void TUebersichtsmap2__NSScrollDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                    TOverviewWindowView *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Y < 16) {
        DRAW_PRESSED_ARROW(UpPressedBitmap, 0);
        Self->ScrollUpPressed = 1;
        TControl__Refresh(Self->VerticalScrollImage);
        PlaySoundEffect(9);
        StepOverviewVerticalScroll(-5, Self);
        StartOverviewVerticalScroll(1, *(TObject *)&Self);
    } else if (SCROLLBAR->Height - 16 <= Y) {
        DRAW_PRESSED_ARROW(DownPressedBitmap, SCROLLBAR->Height - 16);
        Self->ScrollDownPressed = 1;
        TControl__Refresh(Self->VerticalScrollImage);
        PlaySoundEffect(9);
        StepOverviewVerticalScroll(5, Self);
        StartOverviewVerticalScroll(4, *(TObject *)&Self);
    } else if (LONG_LESS(GetOverviewVerticalThumbY(Self), (int32_t)Y)) {
        StepOverviewVerticalScroll(-30, Self);
        PlaySoundEffect(9);
        StartOverviewVerticalScroll(2, *(TObject *)&Self);
    } else if (LONG_GREATER(GetOverviewVerticalThumbY(Self) + 15, (int32_t)Y)) {
        StepOverviewVerticalScroll(30, Self);
        PlaySoundEffect(9);
        StartOverviewVerticalScroll(3, *(TObject *)&Self);
    } else {
        Self->VerticalThumbGrabY = (uint16_t)LONG_DIFFERENCE(GetOverviewVerticalThumbY(Self), (int32_t)Y);
        PlaySoundEffect(9);
        Self->DraggingVerticalThumb = 1;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172421 */
/* Delphi TUebersichtsmap2.NSScrollbildMouseMove; shortened (Borland keeps 31 characters) */
/* FRAME 2 */
void TUebersichtsmap2__NSScrollMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    int ThumbPixelY;
    if ((Shift & 8) != 0 && Self->DraggingVerticalThumb != 0) { /* ssLeft */
        ThumbPixelY = Y - (int)Self->VerticalThumbGrabY;
        if (ThumbPixelY < 0)
            ThumbPixelY = 0;
        else if (((TControlFields *)Self->VerticalScrollImage)->Height - THUMB_SIZE < ThumbPixelY)
            ThumbPixelY = ((TControlFields *)Self->VerticalScrollImage)->Height - THUMB_SIZE;
        StepOverviewVerticalScroll((int)LONG_DIFFERENCE((int32_t)Self->MapScrollPixelY,
                                                        OverviewVerticalThumbYToScrollValue(ThumbPixelY, Self)),
                                   Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001724a1 */
/* Delphi TUebersichtsmap2.NSScrollBildMouseUp; shortened like NSScrollMove */
/* FRAME 4 */
/* ARM CALLS */
void TUebersichtsmap2__NSScrollUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                  TOverviewWindowView *Self)
{
    int32_t Unused; /* never used in the original */
    (void)Unused;
    if (Self->ScrollDownPressed != 0) {
        if (Self->LayoutIndex == 0)
            RestoreOverviewControlBitmap(&Self->VerticalScrollImage, 8, &Self->LargeVerticalScrollBitmap, Self);
        else
            RestoreOverviewControlBitmap(&Self->VerticalScrollImage, 8, &Self->SmallVerticalScrollBitmap, Self);
        Self->ScrollDownPressed = 0;
        TControl__Refresh(Self->VerticalScrollImage);
    }
    if (Self->ScrollUpPressed != 0) {
        if (Self->LayoutIndex == 0)
            RestoreOverviewControlBitmap(&Self->VerticalScrollImage, 6, &Self->LargeVerticalScrollBitmap, Self);
        else
            RestoreOverviewControlBitmap(&Self->VerticalScrollImage, 6, &Self->SmallVerticalScrollBitmap, Self);
        Self->ScrollUpPressed = 0;
        TControl__Refresh(Self->VerticalScrollImage);
    }
    Self->DraggingVerticalThumb = 0;
    StopOverviewVerticalScroll(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017257f */
void InitializeOverviewHorizontalScroll(int MinimumScrollValue, int MaximumScrollValue, int ScrollValue,
                                        TOverviewWindowView *Window)
{
    Window->HorizontalScrollMinimum = MinimumScrollValue;
    Window->HorizontalScrollMaximum = MaximumScrollValue;
    Window->HorizontalScrollValue = ScrollValue;
    DrawOverviewHorizontalThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001725a8 */
void SetOverviewHorizontalThumb(int Value, TOverviewWindowView *Window)
{
    EraseOverviewHorizontalThumb(Window);
    Window->HorizontalScrollValue = Value;
    DrawOverviewHorizontalThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001725cb */
/* FRAME 28 */
int32_t GetOverviewHorizontalThumbX(TOverviewWindowView *Window)
{
    int32_t Result, MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbX;
    MinimumScrollValue = Window->HorizontalScrollMinimum;
    MaximumScrollValue = Window->HorizontalScrollMaximum;
    ScrollValue = Window->HorizontalScrollValue;
    TrackStartX = 16;
    TrackEndX = (int)EXTENT(OVERVIEW_BOUND(Window, 13).Left, OVERVIEW_BOUND(Window, 13).Right);
    ThumbX = LONG_QUOTIENT(LONG_DIFFERENCE(MinimumScrollValue, MaximumScrollValue),
                           LONG_SUM(LONG_PRODUCT(TrackStartX, LONG_DIFFERENCE(MinimumScrollValue, MaximumScrollValue)),
                                    LONG_PRODUCT(LONG_DIFFERENCE(TrackStartX, TrackEndX),
                                                 LONG_DIFFERENCE(MinimumScrollValue, ScrollValue))));
    Result = ThumbX;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001726a8 */
/* FRAME 28 */
int32_t OverviewHorizontalThumbXToScrollValue(int32_t ThumbX, TOverviewWindowView *Window)
{
    int32_t Result, MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbPixelX;
    MinimumScrollValue = Window->HorizontalScrollMinimum;
    MaximumScrollValue = Window->HorizontalScrollMaximum;
    ThumbPixelX = ThumbX;
    TrackStartX = 16;
    TrackEndX = (int)EXTENT(OVERVIEW_BOUND(Window, 13).Left, OVERVIEW_BOUND(Window, 13).Right);
    ScrollValue = LONG_QUOTIENT(LONG_DIFFERENCE(TrackStartX, TrackEndX),
                                LONG_SUM(LONG_PRODUCT(MinimumScrollValue, LONG_DIFFERENCE(TrackStartX, TrackEndX)),
                                         LONG_PRODUCT(LONG_DIFFERENCE(MinimumScrollValue, MaximumScrollValue),
                                                      LONG_DIFFERENCE(TrackStartX, ThumbPixelX))));
    Result = ScrollValue;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172785 */
/* FRAME 4 */
void DrawOverviewHorizontalThumb(TOverviewWindowView *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->MenuImage));
    BitBlt(L.DestinationDC, (int)GetOverviewHorizontalThumbX(Window), 0, 20, 16, L.SourceDC, 0, 0,
           0x008800C6L); /* SRCAND */
    BitBlt(L.DestinationDC, (int)GetOverviewHorizontalThumbX(Window), 0, 20, 16, L.SourceDC, 20, 0,
           0x00660046L); /* SRCINVERT */
    TControl__Refresh(Window->MenuImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017281c */
void EraseOverviewHorizontalThumb(TOverviewWindowView *Window)
{
    if (Window->LayoutIndex == 0)
        RestoreOverviewControlBitmap(&Window->MenuImage, 13, &Window->LargeMenuBitmap, Window);
    else
        RestoreOverviewControlBitmap(&Window->MenuImage, 13, &Window->SmallMenuBitmap, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172869 */
/* FRAME 2 */
void StepOverviewHorizontalScroll(int ScrollDelta, TOverviewWindowView *Window)
{
    int NewScrollValue;
    NewScrollValue = Window->HorizontalScrollValue + ScrollDelta;
    _AX = NewScrollValue;
    if ((int)_AX < Window->HorizontalScrollMinimum)
        NewScrollValue = Window->HorizontalScrollMinimum;
    else {
        _AX = NewScrollValue;
        if ((int)_AX > Window->HorizontalScrollMaximum)
            NewScrollValue = Window->HorizontalScrollMaximum;
    }
    EraseOverviewHorizontalThumb(Window);
    Window->HorizontalScrollValue = NewScrollValue;
    DrawOverviewHorizontalThumb(Window);
    PanOverviewMap(Window->HorizontalScrollValue - Window->MapScrollPixelX, 0, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001728e5 */
void TUebersichtsmap2__WOScrolltimerTimer(TObject Sender, TOverviewWindowView *Self)
{
    switch ((uint16_t)COMPONENT_TAG(Self->ScrollTimers[1])) { /* WOScrolltimer direction */
        case 0:
            break;
        case 1:
            StepOverviewHorizontalScroll(-5, Self);
            break;
        case 2:
            StepOverviewHorizontalScroll(-30, Self);
            break;
        case 3:
            StepOverviewHorizontalScroll(30, Self);
            break;
        case 4:
            StepOverviewHorizontalScroll(5, Self);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017293e */
void StartOverviewHorizontalScroll(int Direction, TObject UnusedWindow)
{
    COMPONENT_TAG(OverviewMapFormPtr->ScrollTimers[1]) = Direction;
    TTimer__SetEnabled(1, OverviewMapFormPtr->ScrollTimers[1]);
    ActorFrameEnabled = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172971 */
void StopOverviewHorizontalScroll(void *UnusedWindow)
{
    COMPONENT_TAG(OverviewMapFormPtr->ScrollTimers[1]) = 0;
    TTimer__SetEnabled(0, OverviewMapFormPtr->ScrollTimers[1]);
    ActorFrameEnabled = 1;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001729a2 */
#define DRAW_PRESSED_MENU_ARROW(Bitmap, Left)                                                                          \
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap));                                                         \
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->MenuImage));                                            \
    BitBlt(DestinationDC, Left, 0, 16, 16, SourceDC, 0, 0, SRCCOPY)
#define CONTROL_HIT(Control) (HitTestOverviewControl(X, Y, Control, Self) != 0)
#define PRESS_CONTROL(Control)                                                                                         \
    Self->PressedControl = Control;                                                                                    \
    PlaySoundEffect(9)
/* FRAME 4 */
void TUebersichtsmap2__MenubildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                         TOverviewWindowView *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Button != 0) /* mbLeft */
        return;
    if (CONTROL_HIT(12)) {
        DRAW_PRESSED_MENU_ARROW(LeftScrollPressedBitmap, 0);
        Self->PressedControl = 12;
        TControl__Refresh(Self->MenuImage);
        PlaySoundEffect(9);
        StepOverviewHorizontalScroll(-5, Self);
        StartOverviewHorizontalScroll(1, *(TObject *)&Self);
    } else if (CONTROL_HIT(14)) {
        DRAW_PRESSED_MENU_ARROW(RightScrollPressedBitmap, OVERVIEW_BOUND(Self, 14).Left);
        Self->PressedControl = 14;
        TControl__Refresh(Self->MenuImage);
        PlaySoundEffect(9);
        StepOverviewHorizontalScroll(5, Self);
        StartOverviewHorizontalScroll(4, *(TObject *)&Self);
    } else if (CONTROL_HIT(13)) {
        if (LONG_LESS(GetOverviewHorizontalThumbX(Self), (int32_t)X)) {
            StepOverviewHorizontalScroll(-30, Self);
            PlaySoundEffect(9);
            StartOverviewHorizontalScroll(2, *(TObject *)&Self);
        } else if (LONG_GREATER(GetOverviewHorizontalThumbX(Self) + 15, (int32_t)X)) {
            StepOverviewHorizontalScroll(30, Self);
            PlaySoundEffect(9);
            StartOverviewHorizontalScroll(3, *(TObject *)&Self);
        } else {
            Self->HorizontalThumbGrabX = (int)LONG_DIFFERENCE(GetOverviewHorizontalThumbX(Self), (int32_t)X);
            PlaySoundEffect(9);
            Self->PressedControl = 13;
        }
    } else if (CONTROL_HIT(16)) {
        PRESS_CONTROL(16);
    } else if (CONTROL_HIT(17)) {
        PRESS_CONTROL(17);
    } else if (CONTROL_HIT(18)) {
        PRESS_CONTROL(18);
    } else if (CONTROL_HIT(19)) {
        PRESS_CONTROL(19);
    } else if (CONTROL_HIT(20)) {
        PRESS_CONTROL(20);
    } else if (CONTROL_HIT(21)) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->PressedMenuAtlas));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->MenuImage));
        BitBlt(DestinationDC, OVERVIEW_BOUND(Self, 21).Left, OVERVIEW_BOUND(Self, 21).Top,
               DISTANCE(OVERVIEW_BOUND(Self, 21).Left, OVERVIEW_BOUND(Self, 21).Right),
               EXTENT(OVERVIEW_BOUND(Self, 21).Top, OVERVIEW_BOUND(Self, 21).Bottom), SourceDC,
               DISTANCE(OVERVIEW_BOUND(Self, 16).Left, OVERVIEW_BOUND(Self, 21).Left), 0, SRCCOPY);
        DrawOverviewCloseCaption(Self);
        Self->PressedControl = 21;
        TControl__Refresh(Self->MenuImage);
        PlaySoundEffect(8);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172e01 */
/* Delphi TUebersichtsmap2.MenubildMouseMove; shortened like NSScrollMove */
#define THUMB_BOUNDS Self->LayoutControlBounds[Self->LayoutIndex][13]
/* FRAME 6 */
void TUebersichtsmap2__MenubildMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    struct {
        int UnusedWord, NewScrollValue, ThumbPixelX;
    } L;
    if ((Shift & 8) != 0 && Self->PressedControl == 13) { /* ssLeft */
        L.ThumbPixelX = X - Self->HorizontalThumbGrabX;
        if (L.ThumbPixelX < 0)
            L.ThumbPixelX = 0;
        else if (THUMB_BOUNDS.Right - THUMB_SIZE < L.ThumbPixelX)
            L.ThumbPixelX = THUMB_BOUNDS.Right - THUMB_SIZE;
        L.NewScrollValue = (int)OverviewHorizontalThumbXToScrollValue(L.ThumbPixelX, Self);
        StepOverviewHorizontalScroll(L.NewScrollValue - Self->MapScrollPixelX, Self);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00172e99 */
/* Delphi TUebersichtsmap2.MenubildMouseUp; shortened like NSScrollMove */
#define RESTORE_MENU_CONTROL(Index)                                                                                    \
    if (Self->LayoutIndex == 0)                                                                                        \
        RestoreOverviewControlBitmap(&Self->MenuImage, Index, &Self->LargeMenuBitmap, Self);                           \
    else                                                                                                               \
        RestoreOverviewControlBitmap(&Self->MenuImage, Index, &Self->SmallMenuBitmap, Self)
/* FRAME 4 */
/* ARM CALLS */
void TUebersichtsmap2__MenubildUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                  TOverviewWindowView *Self)
{
    int32_t Unused; /* never used in the original */
    (void)Unused;
    _AL = Self->PressedControl;
    if (_AL == 12) {
        RESTORE_MENU_CONTROL(12);
        TControl__Refresh(Self->MenuImage);
    } else if (_AL == 14) {
        RESTORE_MENU_CONTROL(14);
        TControl__Refresh(Self->MenuImage);
    } else if (IN_RANGE(_AL, 16, 20)) {
        if (HitTestOverviewControl(X, Y, Self->PressedControl, Self) != 0)
            SelectOverviewLayer(Self->PressedControl, Self);
    } else if (_AL == 21) {
        RESTORE_MENU_CONTROL(21);
        DrawOverviewCloseCaption(Self);
        TControl__Refresh(Self->MenuImage);
        PlaySoundEffect(10);
        if (HitTestOverviewControl(X, Y, Self->PressedControl, Self) != 0)
            CloseOverviewWindow(Self);
    }
    Self->PressedControl = 0;
    StopOverviewHorizontalScroll(Self);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017303e */
#define SELECTED_ATLAS_BOUNDS ((TRect *)Window->PressedLayerAtlasBounds - 16)[Window->SelectedLayerControl]
#define SELECTED_BOUNDS                                                                                                \
    FAR_CELL(TRect, Window->LayoutControlBounds, Window->LayoutIndex, Window->SelectedLayerControl, _DX)
/* FRAME 4 */
/* ARM CALLS */
void SelectOverviewLayer(int8_t ControlIndex, TOverviewWindowView *Window)
{
    struct {
        uint16_t SourceDC, DestinationDC;
    } L;
    if (ControlIndex != 10) {
        if (Window->SelectedLayerControl == ControlIndex) {
            Window->SelectedLayerControl = 10;
            Window->LayerIndex = 5;
        } else {
            Window->SelectedLayerControl = ControlIndex;
            switch (ControlIndex) {
                case 16:
                    Window->LayerIndex = 0;
                    break;
                case 17:
                    Window->LayerIndex = 1;
                    break;
                case 18:
                    Window->LayerIndex = 2;
                    break;
                case 19:
                    Window->LayerIndex = 3;
                    break;
                case 20:
                    Window->LayerIndex = 4;
                    break;
            }
        }
    }
    if (Window->LayoutIndex == 0)
        RestoreOverviewControlBitmap(&Window->MenuImage, 15, &Window->LargeMenuBitmap, Window);
    else
        RestoreOverviewControlBitmap(&Window->MenuImage, 15, &Window->SmallMenuBitmap, Window);
    if (Window->SelectedLayerControl != 10) {
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->PressedMenuAtlas));
        L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->MenuImage));
        BitBlt(L.DestinationDC, SELECTED_BOUNDS.Left, SELECTED_BOUNDS.Top, 32, 32, L.SourceDC,
               SELECTED_ATLAS_BOUNDS.Left, SELECTED_ATLAS_BOUNDS.Top, SRCCOPY);
    }
    TControl__Refresh(Window->MenuImage);
    RedrawWholeOverview(Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001731f8 */
/* FRAME 4 */
void RestoreOverviewControlBitmap(void *Image, int8_t ControlIndex, void *Bitmap, TOverviewWindowView *Window)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(*(void **)Image));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*(void **)Bitmap));
    BitBlt(L.DestinationDC, CONTROL_BOUNDS(Window, ControlIndex)->Left, CONTROL_BOUNDS(Window, ControlIndex)->Top,
           EXTENT_CX(CONTROL_BOUNDS(Window, ControlIndex)->Left, CONTROL_BOUNDS(Window, ControlIndex)->Right),
           EXTENT_CX(CONTROL_BOUNDS(Window, ControlIndex)->Top, CONTROL_BOUNDS(Window, ControlIndex)->Bottom),
           L.SourceDC, CONTROL_BOUNDS(Window, ControlIndex)->Left, CONTROL_BOUNDS(Window, ControlIndex)->Top,
           0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173363 */
void SetOverviewImageBounds(void *Image, int8_t ControlIndex, TOverviewWindowView *Window)
{
    TControl__SetWidth(
        EXTENT_CX(CONTROL_BOUNDS(Window, ControlIndex)->Left, CONTROL_BOUNDS(Window, ControlIndex)->Right), Image);
    TControl__SetHeight(
        EXTENT_CX(CONTROL_BOUNDS(Window, ControlIndex)->Top, CONTROL_BOUNDS(Window, ControlIndex)->Bottom), Image);
    TControl__SetLeft(CONTROL_BOUNDS(Window, ControlIndex)->Left, Image);
    TControl__SetTop(CONTROL_BOUNDS(Window, ControlIndex)->Top, Image);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017346a */
/* FRAME 4 */
void CopyOverviewImageBackground(void **Image, int8_t ControlIndex, void **Bitmap, TOverviewWindowView *Window)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(*Image));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Bitmap));
    BitBlt(L.DestinationDC, 0, 0,
           EXTENT_CX(CONTROL_BOUNDS(Window, ControlIndex)->Left, CONTROL_BOUNDS(Window, ControlIndex)->Right),
           EXTENT_CX(CONTROL_BOUNDS(Window, ControlIndex)->Top, CONTROL_BOUNDS(Window, ControlIndex)->Bottom),
           L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173553 */
/* ARM CALLS */
void LayoutOverviewControls(TOverviewWindowView *Window)
{
    SetOverviewImageBounds(Window->MapImage, 9, Window);
    SetOverviewImageBounds(Window->HeadingImage, 1, Window);
    SetOverviewImageBounds(Window->VerticalScrollImage, 5, Window);
    SetOverviewImageBounds(Window->ReliefToggleImage, 4, Window);
    SetOverviewImageBounds(Window->MenuImage, 10, Window);
    Window->MapImageHeight =
        EXTENT(OVERVIEW_BOUND(Window, 9).Top, OVERVIEW_BOUND(Window, 9).Bottom); /* MapImageHeight: control 9 */
    Window->MapImageWidth = EXTENT(OVERVIEW_BOUND(Window, 9).Left, OVERVIEW_BOUND(Window, 9).Right);
    Window->MapScrollPixelY = (int)MinInt32(Window->MapScrollPixelY, 502 - Window->MapImageHeight);
    Window->MapScrollPixelX = (int)MinInt32(Window->MapScrollPixelX, 1002 - Window->MapImageWidth);
    InitializeOverviewVerticalScroll(0, 502 - Window->MapImageHeight, Window->MapScrollPixelY, Window);
    InitializeOverviewHorizontalScroll(0, 1002 - Window->MapImageWidth, Window->MapScrollPixelX, Window);
    if (Window->LayoutIndex == 0) {
        CopyOverviewImageBackground(&Window->HeadingImage, 1, &Window->LargeHeadingBitmap, Window);
        CopyOverviewImageBackground(&Window->VerticalScrollImage, 5, &Window->LargeVerticalScrollBitmap, Window);
        CopyOverviewImageBackground(&Window->MenuImage, 10, &Window->LargeMenuBitmap, Window);
    } else {
        CopyOverviewImageBackground(&Window->HeadingImage, 1, &Window->SmallHeadingBitmap, Window);
        CopyOverviewImageBackground(&Window->VerticalScrollImage, 5, &Window->SmallVerticalScrollBitmap, Window);
        CopyOverviewImageBackground(&Window->MenuImage, 10, &Window->SmallMenuBitmap, Window);
    }
    if (Window->ReliefEnabled == 1)
        CopyOverviewImageBackground(&Window->ReliefToggleImage, 4, &Window->ReliefToggleBitmap, Window);
    else
        CopyOverviewImageBackground(&Window->ReliefToggleImage, 4, &Window->SlopeToggleBitmap, Window);
    DrawOverviewCloseCaption(Window);
    DrawBitmapText(*(TObject *)&Window->HeadingImage, 9, 0, 2, OVERVIEW_BOUND(Window, 1).Right, 1, 1,
                   Window->HeadingCaption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001737f5 */
#define MAP_BOUNDS OVERVIEW_BOUND(Self, 9)
#define MAP_IMAGE ((TControlFields *)Self->MapImage)
/* IF CHAIN */
/* FRAME 8 */
void TUebersichtsmap2__MapBildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                        TOverviewWindowView *Self)
{
    struct {
        TPoint CursorPos;
        int32_t Unused;
    } L;
    if (Shift == 8) { /* only ssLeft */
        EraseOverviewViewportOutline(Self);
        X = RIGHT_FIRST(_DX, X, -, OutlineGeometry[MapFacing][8]);
        Y = RIGHT_FIRST(_DX, Y, -, OutlineGeometry[MapFacing][9]);
        MainScreenFormPtr->ScrollCoordinateX = (X + Self->MapScrollPixelX) / 2;
        MainScreenFormPtr->ScrollCoordinateY = Y + Self->MapScrollPixelY;
        X = OutlineGeometry[MapFacing][8] + X; /* not read again */
        Y = OutlineGeometry[MapFacing][9] + Y;
        DrawOverviewViewportOutline(Self);
        TControl__Refresh(Self->MapImage);
        RefreshMainMapScrollbars(MainScreenFormPtr);
        RedrawMainMap(MainScreenFormPtr);
    } else if (Shift == 16) { /* only ssRight */
        Self->PanAnchorX = RIGHT_FIRST(_DX, OverviewMapFormPtr->Form.Left + MAP_IMAGE->Left, +,
                                       (int)DISTANCE(MAP_BOUNDS.Left, MAP_BOUNDS.Right) / 2);
        Self->PanAnchorY = RIGHT_FIRST(_DX, OverviewMapFormPtr->Form.Top + MAP_IMAGE->Top, +,
                                       (int)DISTANCE(MAP_BOUNDS.Top, MAP_BOUNDS.Bottom) / 2);
        GetCursorPos(&L.CursorPos);
        PanOverviewMap(-Self->PanAnchorX + L.CursorPos.X, -Self->PanAnchorY + L.CursorPos.Y, Self);
        SyncOverviewScrollThumbs(Self);
        TControl__Refresh(Self->MapImage);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001739b1 */
/* FRAME 8 */
void TUebersichtsmap2__MapBildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    uint8_t Unused[8]; /* never used in the original */
    (void)Unused;
    if (X < 0)
        return;
    _AX = X;
    if ((int)_AX > ((TFormFields *)Self->MapImage)->Width)
        return;
    if (Y < 0)
        return;
    _AX = Y;
    if ((int)_AX > ((TFormFields *)Self->MapImage)->Height)
        return;
    if (Shift != 8) /* only ssLeft */
        return;
    EraseOverviewViewportOutline(Self);
    X = RIGHT_FIRST(_DX, X, -, OutlineGeometry[MapFacing][8]);
    Y = RIGHT_FIRST(_DX, Y, -, OutlineGeometry[MapFacing][9]);
    MainScreenFormPtr->ScrollCoordinateX = (X + Self->MapScrollPixelX) / 2;
    MainScreenFormPtr->ScrollCoordinateY = Y + Self->MapScrollPixelY;
    X = OutlineGeometry[MapFacing][8] + X; /* not read again */
    Y = OutlineGeometry[MapFacing][9] + Y;
    DrawOverviewViewportOutline(Self);
    TControl__Refresh(Self->MapImage);
    RefreshMainMapScrollbars(MainScreenFormPtr);
    RedrawMainMap(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173aab */
void TUebersichtsmap2__MapBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                      TOverviewWindowView *Self)
{
    if (Button == 0)
        RedrawMainMap(MainScreenFormPtr);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00173ac3 */
/* Delphi TUebersichtsmap2.UeberschriftbildMouseDown */
/* FRAME 4 */
void TUebersichtsmap2__HeadingDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                   TOverviewWindowView *Self)
{
    struct {
        uint16_t SourceDC, DestinationDC;
    } L;
    if (OVERVIEW_BOUND(Self, 2).Right >= X) {
        if ((Shift & 8) != 0) { /* ssLeft */
            Self->PressedControl = 2;
            L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
            L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->HeadingImage));
            BitBlt(L.DestinationDC, 0, 0, 16, 16, L.SourceDC, 0, 0, SRCCOPY);
            TControl__Refresh(Self->HeadingImage);
            PlaySoundEffect(8);
        }
    } else if (OVERVIEW_BOUND(Self, 3).Left <= X) {
        if ((Shift & 8) != 0) {
            Self->PressedControl = 3;
            if (Self->LayoutIndex == 0)
                L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->SmallPressedHeadingBitmap));
            else
                L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->LargePressedHeadingBitmap));
            L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->HeadingImage));
            BitBlt(L.DestinationDC, OVERVIEW_BOUND(Self, 3).Left, 0, 16, 16, L.SourceDC, 0, 0, SRCCOPY);
            TControl__Refresh(Self->HeadingImage);
            PlaySoundEffect(8);
        }
    } else {
        Self->PressedControl = 1;
        GetCursorPos(&Self->HeadingDragOffset);
        Self->HeadingDragOffset.X = Self->HeadingDragOffset.X - OverviewMapFormPtr->Form.Left;
        Self->HeadingDragOffset.Y = Self->HeadingDragOffset.Y - OverviewMapFormPtr->Form.Top;
        TForm__SetClientHeight(16, OverviewMapFormPtr);
        Self->HeadingDoubleClick = (Shift & 0x40) != 0; /* ssDouble */
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173c9b */
/* Delphi TUebersichtsmap2.UeberschriftbildMouseMove; shortened like NSScrollMove */
void TUebersichtsmap2__HeadingMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    if ((Shift & 8) != 0 && Self->PressedControl == 1) { /* ssLeft */
        GetCursorPos(&Self->HeadingDragCursor);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->HeadingDragCursor.X - Self->HeadingDragOffset.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->HeadingDragCursor.Y - Self->HeadingDragOffset.Y))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173d2b */
/* Delphi TUebersichtsmap2.UeberschriftbildMouseUp */
/* ARM CALLS */
void TUebersichtsmap2__HeadingUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    if (Self->PressedControl == 2) {
        RestoreOverviewControlBitmap(&Self->HeadingImage, 2, &Self->SmallHeadingBitmap, Self);
        TControl__Refresh(Self->HeadingImage);
        PlaySoundEffect(10);
        if (HitTestOverviewControl(X, Y, 2, Self) != 0)
            CloseOverviewWindow(Self);
    } else if (Self->PressedControl == 3) {
        if (Self->LayoutIndex == 0)
            RestoreOverviewControlBitmap(&Self->HeadingImage, 3, &Self->LargeHeadingBitmap, Self);
        else
            RestoreOverviewControlBitmap(&Self->HeadingImage, 3, &Self->SmallHeadingBitmap, Self);
        TControl__Refresh(Self->HeadingImage);
        PlaySoundEffect(10);
        if (HitTestOverviewControl(X, Y, 3, Self) != 0) {
            if (Self->LayoutIndex == 0)
                Self->LayoutIndex = 1;
            else
                Self->LayoutIndex = 0;
            ResizeOverviewForLayout(Self);
        }
    } else if (Self->PressedControl == 1 && Self->HeadingDoubleClick == 0)
        TControl__SetHeight(OVERVIEW_BOUND(Self, 0).Bottom + 1, Self);
    Self->PressedControl = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173e73 */
void ResizeOverviewForLayout(TOverviewWindowView *Window)
{
    TControl__SetHeight(0, Window);
    TControl__SetWidth(OVERVIEW_BOUND(Window, 0).Right + 1, Window);
    LayoutOverviewControls(Window);
    SelectOverviewLayer(10, Window);
    SyncOverviewScrollThumbs(Window);
    TControl__SetHeight(OVERVIEW_BOUND(Window, 0).Bottom + 1, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173eee */
void DrawOverviewCloseCaption(TOverviewWindowView *Window)
{
    DrawBitmapText(*(TObject *)&Window->MenuImage, 9, Window->LayoutControlBounds[Window->LayoutIndex][21].Left,
                   Window->LayoutControlBounds[Window->LayoutIndex][21].Top + 8,
                   DISTANCE(Window->LayoutControlBounds[Window->LayoutIndex][21].Left,
                            Window->LayoutControlBounds[Window->LayoutIndex][21].Right),
                   0, 1, CommonCaptionsPtr[13]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173f7f */
void CloseOverviewWindow(TOverviewWindowView *Window)
{
    PlaySoundEffect(14);
    TControl__SetHeight(0, Window);
    DeactivateModeButton(5);
    TControl__BringToFront(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173fab */
void ResetOverviewToLargeLayout(TOverviewWindowView *Window)
{
    Window->LayoutIndex = 0;
    if (Window->Form.Height > 0) {
        TControl__SetHeight(0, Window);
        TControl__SetWidth(Window->LayoutControlBounds[Window->LayoutIndex][0].Right + 1, Window);
        LayoutOverviewControls(Window);
        SelectOverviewLayer(10, Window);
        SyncOverviewScrollThumbs(Window);
        TControl__SetHeight(Window->LayoutControlBounds[Window->LayoutIndex][0].Bottom + 1, Window);
    } else {
        TControl__SetWidth(Window->LayoutControlBounds[Window->LayoutIndex][0].Right + 1, Window);
        LayoutOverviewControls(Window);
        SelectOverviewLayer(10, Window);
        SyncOverviewScrollThumbs(Window);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174079 */
/* a scroll position kept between 0 and Highest */
#define CLAMP_SCROLL(Position, Highest) ((int)MaxInt32(MinInt32(Position, Highest), 0))
void ActivateOverviewWindow(TOverviewWindowView *Window)
{
    Window->MapScrollPixelX =
        CLAMP_SCROLL(RIGHT_FIRST(_DX, (MainScreenFormPtr->ScrollCoordinateX + 10) * 2, -, Window->MapImageWidth / 2),
                     1002 - Window->MapImageWidth);
    Window->MapScrollPixelY =
        CLAMP_SCROLL(RIGHT_FIRST(_DX, MainScreenFormPtr->ScrollCoordinateY + 13, -, Window->MapImageHeight / 2),
                     502 - Window->MapImageHeight);
    InitializeOverviewVerticalScroll(0, 502 - Window->MapImageHeight, Window->MapScrollPixelY, Window);
    InitializeOverviewHorizontalScroll(0, 1002 - Window->MapImageWidth, Window->MapScrollPixelX, Window);
    SelectOverviewLayer(10, Window);
    TControl__BringToFront(Window);
    SyncOverviewScrollThumbs(Window);
    DrawOverviewCloseCaption(Window);
    TControl__SetHeight(OVERVIEW_BOUND(Window, 0).Bottom + 1, Window);
    PlaySoundEffect(13);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001741ad */
#define NEXT_NUMBER() (int)StrToInt((SysCopy(L.Temp, L.DataLine, 1, 5), L.Temp))
#define DROP_NUMBER() SysDelete(L.DataLine, 1, 5)
/* a bound's offset is formed before its row's */
#define PRESSED_BOUND(Control, Bound)                                                                                  \
    *(_DX = (Bound) << 1, (int *)((uint8_t *)&((TRect *)Window->PressedLayerAtlasBounds - 16)[Control] + _DX))
/* FRAME 772 */
#define LAYOUT_BOUND(Layout, Control, Bound)                                                                           \
    *(_CX = (Bound) << 1, _DX = (Control) << 3, (int *)((uint8_t *)Window->LayoutControlBounds[Layout] + _DX + _CX))
void LoadOverviewCaptionsAndBounds(TOverviewWindowView *Window)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t BoundIndex, ControlIndex, Layout;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x4193)), L.Temp)); /* Uebermap.txt */
    ResetText(L.DataFile);
    READ_LINE_OR_HALT(L.DataFile, L.DataLine);
    for (L.ControlIndex = 1;; L.ControlIndex++) { /* one pass, as in the original */
        READ_LINE_OR_HALT(L.DataFile, L.DataLine);
        PStrStore(L.DataLine, ((TCaption *)Window->HeadingCaption - 1)[L.ControlIndex], 255);
        if (L.ControlIndex == 1)
            break;
    }
    CloseText(L.DataFile);
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x41A0)), L.Temp)); /* Uebermap.dat */
    ResetText(L.DataFile);
    READ_LINE_OR_HALT(L.DataFile, L.DataLine);
    for (L.ControlIndex = 16;; L.ControlIndex++) {
        READ_LINE_OR_HALT(L.DataFile, L.DataLine);
        for (L.BoundIndex = 0;; L.BoundIndex++) {
            _CX = NEXT_NUMBER();
            PRESSED_BOUND(L.ControlIndex, L.BoundIndex) = _CX;
            DROP_NUMBER();
            if (L.BoundIndex == 3)
                break;
        }
        if (L.ControlIndex == 21)
            break;
    }
    READ_LINE_OR_HALT(L.DataFile, L.DataLine);
    for (L.Layout = 0;; L.Layout++) {
        for (L.ControlIndex = 0;; L.ControlIndex++) {
            READ_LINE_OR_HALT(L.DataFile, L.DataLine);
            for (L.BoundIndex = 0;; L.BoundIndex++) {
                _SI = NEXT_NUMBER();
                LAYOUT_BOUND(L.Layout, L.ControlIndex, L.BoundIndex) = _SI;
                DROP_NUMBER();
                if (L.BoundIndex == 3)
                    break;
            }
            if (L.ControlIndex == 21)
                break;
        }
        if (L.Layout == 1)
            break;
    }
    CloseText(L.DataFile);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174538 */
/* FRAME 256 */
void InitializeOverviewWindow(TOverviewWindowView *Window)
{
    uint8_t Temp[256];
    CREATE_BITMAP(Window->MapTileAtlas);
    CREATE_BITMAP(Window->ViewportOutlineBitmap);
    CREATE_BITMAP(Window->LargeHeadingBitmap);
    CREATE_BITMAP(Window->SmallHeadingBitmap);
    CREATE_BITMAP(Window->LargePressedHeadingBitmap);
    CREATE_BITMAP(Window->SmallPressedHeadingBitmap);
    CREATE_BITMAP(Window->SlopeToggleBitmap);
    CREATE_BITMAP(Window->ReliefToggleBitmap);
    CREATE_BITMAP(Window->PressedSlopeToggleBitmap);
    CREATE_BITMAP(Window->PressedReliefToggleBitmap);
    CREATE_BITMAP(Window->LargeMenuBitmap);
    CREATE_BITMAP(Window->SmallMenuBitmap);
    CREATE_BITMAP(Window->PressedMenuAtlas);
    CREATE_BITMAP(Window->LargeVerticalScrollBitmap);
    CREATE_BITMAP(Window->SmallVerticalScrollBitmap);
    LOAD_BITMAP(Temp, CODE_LITERAL(0x4478), Window->MapTileAtlas);              /* Ueberma2.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x4485), Window->ViewportOutlineBitmap);     /* UeRecht.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x4491), Window->LargeHeadingBitmap);        /* uebigueb.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x449E), Window->SmallHeadingBitmap);        /* uesmaueb.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44AB), Window->LargePressedHeadingBitmap); /* uebigpre.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44B8), Window->SmallPressedHeadingBitmap); /* uesmapre.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44C5), Window->SlopeToggleBitmap);         /* uehoebut.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44D2), Window->ReliefToggleBitmap);        /* ueschbut.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44DF), Window->PressedSlopeToggleBitmap);  /* uehoepre.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44EC), Window->PressedReliefToggleBitmap); /* ueschpre.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x44F9), Window->LargeMenuBitmap);           /* uebigmen.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x4506), Window->SmallMenuBitmap);           /* uesmamen.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x4513), Window->PressedMenuAtlas);          /* uemenpre.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x4520), Window->LargeVerticalScrollBitmap); /* uebigns.BMP */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x452C), Window->SmallVerticalScrollBitmap); /* uesmans.BMP */
    Window->PressedLayerAtlasBounds = GetMem(LAYER_ATLAS_BOUNDS_BYTES);
    *(void **)&Window->LayoutControlBounds = GetMem(2 * sizeof(*Window->LayoutControlBounds));
    Window->HeadingCaption = GetMem(256);
    LoadOverviewCaptionsAndBounds(Window);
    Window->MapImageWidth = 0;
    Window->MapImageHeight = 0;
    Window->SavedOnlyFirstWord = 0;
    Window->SavedOnlySecondWord = 0;
    Window->LayoutIndex = 0;
    Window->SavedOnlyByte = 0;
    Window->DraggingVerticalThumb = 0;
    Window->ScrollUpPressed = 0;
    Window->ScrollDownPressed = 0;
    Window->ReliefEnabled = 1;
    Window->SelectedLayerControl = 10;
    Window->PressedControl = 0;
    Window->LayerIndex = 5;
    LayoutOverviewControls(Window);
    TControl__SetHeight(0, Window);
    TControl__SetWidth(Window->LayoutControlBounds[Window->LayoutIndex][0].Right + 1, Window);
    TControl__SetTop(0, Window);
    TControl__SetLeft(0, Window);
    Window->MapScrollPixelX =
        CLAMP_SCROLL(RIGHT_FIRST(_DX, (MainScreenFormPtr->ScrollCoordinateX + 10) * 2, -, Window->MapImageWidth / 2),
                     1002 - Window->MapImageWidth);
    Window->MapScrollPixelY =
        CLAMP_SCROLL(RIGHT_FIRST(_DX, MainScreenFormPtr->ScrollCoordinateY + 13, -, Window->MapImageHeight / 2),
                     502 - Window->MapImageHeight);
    InitializeOverviewVerticalScroll(0, 502 - Window->MapImageHeight, Window->MapScrollPixelY, Window);
    InitializeOverviewHorizontalScroll(0, 1002 - Window->MapImageWidth, Window->MapScrollPixelX, Window);
    TForm__Show(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174b29 */
void ReleaseOverviewWindowAssets(TOverviewWindowView *Window)
{
    TForm__Hide(Window);
    TObject__Free(Window->MapTileAtlas);
    TObject__Free(Window->ViewportOutlineBitmap);
    TObject__Free(Window->LargeHeadingBitmap);
    TObject__Free(Window->SmallHeadingBitmap);
    TObject__Free(Window->LargePressedHeadingBitmap);
    TObject__Free(Window->SmallPressedHeadingBitmap);
    TObject__Free(Window->SlopeToggleBitmap);
    TObject__Free(Window->ReliefToggleBitmap);
    TObject__Free(Window->PressedSlopeToggleBitmap);
    TObject__Free(Window->PressedReliefToggleBitmap);
    TObject__Free(Window->LargeMenuBitmap);
    TObject__Free(Window->SmallMenuBitmap);
    TObject__Free(Window->PressedMenuAtlas);
    TObject__Free(Window->LargeVerticalScrollBitmap);
    TObject__Free(Window->SmallVerticalScrollBitmap);
    FreeMem(*(TObject *)&Window->PressedLayerAtlasBounds, LAYER_ATLAS_BOUNDS_BYTES);
    FreeMem(*(TObject *)&Window->LayoutControlBounds, 2 * sizeof(*Window->LayoutControlBounds));
    FreeMem(*(TObject *)&Window->HeadingCaption, 256);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174c59 */
/* Nested in TUebersichtsmap2.FormKeyDown. */
void NEAR PanOverviewFromKeyboard(int DeltaX, int DeltaY, uint16_t Enclosing)
{
    PanOverviewMap(DeltaX, DeltaY, ENCLOSING_SELF(TOverviewWindowView, Enclosing));
    SyncOverviewScrollThumbs(ENCLOSING_SELF(TOverviewWindowView, Enclosing));
    TControl__Refresh(ENCLOSING_SELF(TOverviewWindowView, Enclosing)->MapImage);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00174c95 */
#define PAN(DeltaX, DeltaY) PanOverviewFromKeyboard(DeltaX, DeltaY, ENCLOSING_FRAME)
void TUebersichtsmap2__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TOverviewWindowView *Self)
{
    if (Shift == 0 || Shift == SHIFT_KEY) {
        _AX = *Key;
        if (_AX == '1' || _AX == VK_F1)
            SelectOverviewLayer(16, Self);
        else if (_AX == '2' || _AX == VK_F2)
            SelectOverviewLayer(17, Self);
        else if (_AX == '3' || _AX == VK_F3)
            SelectOverviewLayer(18, Self);
        else if (_AX == '4' || _AX == VK_F4)
            SelectOverviewLayer(19, Self);
        else if (_AX == '5' || _AX == VK_F5)
            SelectOverviewLayer(20, Self);
        else if (_AX == VK_END || _AX == VK_NUMPAD1)
            PAN(-20, 20);
        else if (_AX == VK_DOWN || _AX == VK_NUMPAD2)
            PAN(0, 20);
        else if (_AX == VK_NEXT || _AX == VK_NUMPAD3)
            PAN(20, 20);
        else if (_AX == VK_LEFT || _AX == VK_NUMPAD4)
            PAN(-20, 0);
        else if (_AX == VK_RIGHT || _AX == VK_NUMPAD6)
            PAN(20, 0);
        else if (_AX == VK_HOME || _AX == VK_NUMPAD7)
            PAN(-20, -20);
        else if (_AX == VK_UP || _AX == VK_NUMPAD8)
            PAN(0, -20);
        else if (_AX == VK_PRIOR || _AX == VK_NUMPAD9)
            PAN(20, -20);
        else if (_AX == VK_RETURN || _AX == VK_ESCAPE)
            CloseOverviewWindow(Self);
        else if (_AX == VK_SPACE)
            TControl__BringToFront(MainScreenFormPtr);
        else
            THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            CloseOverviewWindow(Self);
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174e34 */
void WriteOverviewWindowState(void *Stream, TOverviewWindowView *Window)
{
    BlockWrite(Stream, &Window->SelectedLayerControl, 1, 0);
    BlockWrite(Stream, &Window->LayerIndex, 1, 0);
    BlockWrite(Stream, &Window->PressedControl, 1, 0);
    BlockWrite(Stream, &Window->MapImageWidth, 2, 0);
    BlockWrite(Stream, &Window->MapImageHeight, 2, 0);
    BlockWrite(Stream, &Window->ReliefEnabled, 1, 0);
    BlockWrite(Stream, &Window->SavedOnlyFirstWord, 2, 0);
    BlockWrite(Stream, &Window->SavedOnlySecondWord, 2, 0);
    BlockWrite(Stream, &Window->LayoutIndex, 1, 0);
    BlockWrite(Stream, &Window->SavedOnlyByte, 1, 0);
    BlockWrite(Stream, &Window->DraggingVerticalThumb, 1, 0);
    BlockWrite(Stream, &Window->ScrollUpPressed, 1, 0);
    BlockWrite(Stream, &Window->ScrollDownPressed, 1, 0);
    BlockWrite(Stream, &Window->MapScrollPixelX, 4, 0);
    BlockWrite(Stream, &Window->HeadingDragOffset, 4, 0);
    BlockWrite(Stream, &Window->HeadingDragCursor, 4, 0);
    BlockWrite(Stream, &Window->HorizontalThumbGrabX, 2, 0);
    BlockWrite(Stream, &Window->VerticalThumbGrabY, 2, 0);
    BlockWrite(Stream, &Window->VerticalScrollMaximum, 2, 0);
    BlockWrite(Stream, &Window->VerticalScrollMinimum, 2, 0);
    BlockWrite(Stream, &Window->VerticalScrollValue, 2, 0);
    BlockWrite(Stream, &Window->HorizontalScrollMaximum, 2, 0);
    BlockWrite(Stream, &Window->HorizontalScrollMinimum, 2, 0);
    BlockWrite(Stream, &Window->HorizontalScrollValue, 2, 0);
    BlockWrite(Stream, &Window->PanAnchorX, 4, 0);
    BlockWrite(Stream, &Window->SavedOnlyTailWord, 2, 0);
    BlockWrite(Stream, &Window->HeadingDoubleClick, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001750de */
void ReadOverviewWindowState(void *Stream, TOverviewWindowView *Window)
{
    BlockRead(Stream, &Window->SelectedLayerControl, 1, 0);
    BlockRead(Stream, &Window->LayerIndex, 1, 0);
    BlockRead(Stream, &Window->PressedControl, 1, 0);
    BlockRead(Stream, &Window->MapImageWidth, 2, 0);
    BlockRead(Stream, &Window->MapImageHeight, 2, 0);
    BlockRead(Stream, &Window->ReliefEnabled, 1, 0);
    BlockRead(Stream, &Window->SavedOnlyFirstWord, 2, 0);
    BlockRead(Stream, &Window->SavedOnlySecondWord, 2, 0);
    BlockRead(Stream, &Window->LayoutIndex, 1, 0);
    BlockRead(Stream, &Window->SavedOnlyByte, 1, 0);
    BlockRead(Stream, &Window->DraggingVerticalThumb, 1, 0);
    BlockRead(Stream, &Window->ScrollUpPressed, 1, 0);
    BlockRead(Stream, &Window->ScrollDownPressed, 1, 0);
    BlockRead(Stream, &Window->MapScrollPixelX, 4, 0);
    BlockRead(Stream, &Window->HeadingDragOffset, 4, 0);
    BlockRead(Stream, &Window->HeadingDragCursor, 4, 0);
    BlockRead(Stream, &Window->HorizontalThumbGrabX, 2, 0);
    BlockRead(Stream, &Window->VerticalThumbGrabY, 2, 0);
    BlockRead(Stream, &Window->VerticalScrollMaximum, 2, 0);
    BlockRead(Stream, &Window->VerticalScrollMinimum, 2, 0);
    BlockRead(Stream, &Window->VerticalScrollValue, 2, 0);
    BlockRead(Stream, &Window->HorizontalScrollMaximum, 2, 0);
    BlockRead(Stream, &Window->HorizontalScrollMinimum, 2, 0);
    BlockRead(Stream, &Window->HorizontalScrollValue, 2, 0);
    BlockRead(Stream, &Window->PanAnchorX, 4, 0);
    BlockRead(Stream, &Window->SavedOnlyTailWord, 2, 0);
    BlockRead(Stream, &Window->HeadingDoubleClick, 1, 0);
}
#endif
