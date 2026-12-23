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
/* ADDRESS: MAIN 0x00173aab */
void TUebersichtsmap2__MapBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                      TOverviewWindowView *Self)
{
    if (Button == 0)
        RedrawMainMap(MainScreenFormPtr);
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
    BlockWrite(Stream, &Window->HeadingDragOffsetBytes[0], 4, 0);
    BlockWrite(Stream, &Window->HeadingDragOffsetBytes[4], 4, 0);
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
    BlockRead(Stream, &Window->HeadingDragOffsetBytes[0], 4, 0);
    BlockRead(Stream, &Window->HeadingDragOffsetBytes[4], 4, 0);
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
