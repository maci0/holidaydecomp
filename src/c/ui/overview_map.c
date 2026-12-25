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
#include "render/hd_view.h"
#include "render/map_render.h"

#ifdef HD
#define SCROLL_HEIGHT(Image) TPicture__GetHeight(((TImageFields *)(Image))->Picture) /* in the original's pixels */
#else
#define SCROLL_HEIGHT(Image) ((Image)->Height)
#endif

#define THUMB_SIZE 14 /* pixels, along the scroll bar */

#define OVERVIEW_BOUND(Window, Control) (Window->LayoutControlBounds[Window->LayoutIndex][Control])
#define CONTROL_BOUND(Window, Index)                                                                                   \
    (Window->LayoutControlBounds[Window->LayoutIndex][Index]) /* of a variable control */
#define IS_ROAD_OR_BRIDGE(Kind)                                                                                        \
    (IN_RANGE(Kind, FIRST_ROAD_TERRAIN, LAST_RIVER_BRIDGE_TERRAIN) ||                                                  \
     IN_RANGE(Kind, FIRST_BRIDGE_SPAN_TERRAIN, LAST_BRIDGE_SPAN_TERRAIN))
#define IS_RIVER(Kind) ((Kind) > LAST_RIVER_BRIDGE_TERRAIN && (Kind) <= LAST_RIVER_TERRAIN)

#ifdef SPLICE
/* ADDRESS: MAIN 0x001702e9 */
uint8_t HitTestOverviewControl(uint16_t PixelX, uint16_t PixelY, int8_t ControlIndex, TOverviewWindowView *Window)
{
    return PointWithinBounds(PixelX, PixelY, CONTROL_BOUND(Window, ControlIndex).Left,
                             CONTROL_BOUND(Window, ControlIndex).Top, CONTROL_BOUND(Window, ControlIndex).Right,
                             CONTROL_BOUND(Window, ControlIndex).Bottom);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017038d */
void OverviewPixelsToMapCell(int PixelX, int PixelY, int *CellX, int *CellY, int *PixelRemainderX, int *PixelRemainderY,
                             TOverviewWindowView *Window)
{
    int HalfProjectedX;
    HalfProjectedX = (PixelX + Window->MapScrollPixelX) / 2;
    /* biased by 1000 so negative halves round down */
    *CellY = (PixelY + Window->MapScrollPixelY - HalfProjectedX + 250 + 1000) / 2 - 500;
    *PixelRemainderY = (PixelY + Window->MapScrollPixelY - HalfProjectedX + 250) % 2;
    *CellX = (PixelY + Window->MapScrollPixelY + HalfProjectedX - 250 + 1000) / 2 - 500;
    *PixelRemainderX = (PixelX + Window->MapScrollPixelX) % 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170422 */
uint16_t ProjectOverviewPixelX(uint16_t CellX, uint16_t CellY, TOverviewWindowView *Window)
{
    return (CellX - CellY + 250) * 2 - Window->MapScrollPixelX;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170443 */
uint16_t ProjectOverviewPixelY(uint16_t CellX, uint16_t CellY, TOverviewWindowView *Window)
{
    return CellX + CellY - Window->MapScrollPixelY;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017045f */
uint16_t GetOwnershipReliefAtlasX(uint16_t CellX, uint16_t CellY)
{
    if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN &&
        IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        return 50;
    return 48;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001704b1 */
uint16_t GetOwnershipReliefAtlasY(uint16_t CellX, uint16_t CellY)
{
    if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY]))
        return 24;
    else if (IS_RIVER(TerrainBaseKindMap[CellX][CellY]))
        return 26;
    else if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        return (OwnerPaletteIndices[TileOwnerIdMap[CellX][CellY]] - 1) * 2;
    else if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
        return MinInt32((TerrainHeightMap[CellX][CellY] - 3) * 2, 36);
    return TerrainHeightMap[CellX][CellY] * 2 + 26;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001705f8 */
uint16_t GetOwnershipSlopeAtlasX(uint16_t CellX, uint16_t CellY)
{
    if (IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY])) {
        if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
            return 54;
        else if (TerrainBaseKindMap[CellX][CellY] == 0 || TerrainBaseKindMap[CellX][CellY] == 4)
            return 52;
        return 48;
    }
    return 48;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170684 */
uint16_t GetOwnershipSlopeAtlasY(uint16_t CellX, uint16_t CellY)
{
    if (IS_ROAD_OR_BRIDGE(TerrainBaseKindMap[CellX][CellY]))
        return 24;
    else if (IS_RIVER(TerrainBaseKindMap[CellX][CellY]))
        return 26;
    else if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        return (OwnerPaletteIndices[TileOwnerIdMap[CellX][CellY]] - 1) * 2;
    return TerrainSlopeKindMap[CellX][CellY] * 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170786 */
uint16_t GetTerrainReliefAtlasX(uint16_t CellX, uint16_t CellY)
{
    if (TerrainBaseKindMap[CellX][CellY] == 1 ||
        (TerrainBaseKindMap[CellX][CellY] >= 0x19 && TerrainBaseKindMap[CellX][CellY] <= 0x27))
        return 50;
    return 48;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001707df */
uint16_t GetTerrainReliefAtlasY(uint16_t CellX, uint16_t CellY)
{
    if (TerrainBaseKindMap[CellX][CellY] >= 55 && TerrainBaseKindMap[CellX][CellY] <= 94)
        return 26;
    else if (TerrainBaseKindMap[CellX][CellY] == 1 ||
             (TerrainBaseKindMap[CellX][CellY] >= 25 && TerrainBaseKindMap[CellX][CellY] <= 39))
        return MinInt32((TerrainHeightMap[CellX][CellY] - 3) * 2, 36);
    return TerrainHeightMap[CellX][CellY] * 2 + 26;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001708a8 */
uint16_t GetTerrainSlopeAtlasX(uint16_t CellX, uint16_t CellY)
{
    if (TerrainBaseKindMap[CellX][CellY] >= 0x37 && TerrainBaseKindMap[CellX][CellY] <= 0x5E)
        return 48;
    else if (TerrainBaseKindMap[CellX][CellY] == 1 ||
             (TerrainBaseKindMap[CellX][CellY] >= 0x19 && TerrainBaseKindMap[CellX][CellY] <= 0x27))
        return 54;
    return 52;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170934 */
uint16_t GetTerrainSlopeAtlasY(uint16_t CellX, uint16_t CellY)
{
    if (TerrainBaseKindMap[CellX][CellY] >= 0x37 && TerrainBaseKindMap[CellX][CellY] <= 0x5E)
        return 26;
    return TerrainSlopeKindMap[CellX][CellY] * 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017098c */
uint16_t GetStructureReliefAtlasX(uint16_t CellX, uint16_t CellY)
{
    if (!IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY]))
        return 56;
    else if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN &&
             IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY]))
        return 50;
    return 48;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170a0a */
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
        Result = MinInt32((TerrainHeightMap[CellX][CellY] - 3) * 2, 36);
    else
        Result = TerrainHeightMap[CellX][CellY] * 2 + 26;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170b57 */
uint16_t GetStructureSlopeAtlasX(uint16_t CellX, uint16_t CellY)
{
    if (!IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY]))
        return 56;
    else if (IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[CellX][CellY])) {
        if (TerrainBaseKindMap[CellX][CellY] == GRASS_TERRAIN)
            return 54;
        else if (TerrainBaseKindMap[CellX][CellY] == 0 || TerrainBaseKindMap[CellX][CellY] == 4)
            return 52;
        return 48;
    }
    return 48;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170c10 */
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
    return 58;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d28 */
uint16_t GetCoarseValuesAtlasY(uint16_t CellX, uint16_t CellY)
{
    return 36 - (GetCoarseMapValue(CellX, CellY) * 36) / 255;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d53 */
uint16_t GetTileRatingAtlasX(uint16_t CellX, uint16_t CellY)
{
    return 60;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170d63 */
uint16_t GetTileRatingAtlasY(uint16_t CellX, uint16_t CellY)
{
    if (IN_SET(TerrainDisplayStructureKinds, StructureTileKindMap[CellX][CellY])) {
        return 36;
    }
    return 32 - (TileRatingMap[CellX][CellY] << 5) / 100;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170dc2 */
uint16_t GetStructureClassesAtlasX(uint16_t CellX, uint16_t CellY)
{
    return 56;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170dd2 */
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00170eeb */
#define BACKDROP_WIDTH 48
#define BACKDROP_HEIGHT 38
#define COLUMNS ((int)(Right - Left) / BACKDROP_WIDTH)
#define ROWS ((int)(Bottom - Top) / BACKDROP_HEIGHT)
/* the part the whole backdrop tiles leave at the right and at the bottom */
#define REST_LEFT (COLUMNS * BACKDROP_WIDTH + Left)
#define REST_TOP (ROWS * BACKDROP_HEIGHT + Top)
#define REST_WIDTH (Right - REST_LEFT)
#define REST_HEIGHT (Bottom - REST_TOP)
#define TILE_LEFT (PixelX * BACKDROP_WIDTH + Left)
#define TILE_TOP (PixelY * BACKDROP_HEIGHT + Top)
void BlitOverviewTiles(uint16_t Left, uint16_t Top, uint16_t Right, uint16_t Bottom, TAtlasCoordinate AtlasX,
                       TAtlasCoordinate AtlasY, void *Window)
{
    int PixelX, PixelY;
    int Unused[4];
    int CellY, CellX, PixelRemainderY, PixelRemainderX;
    uint16_t DestinationDC, SourceDC;
    int Last, LastColumn;
    (void)Unused;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(((TOverviewWindowView *)Window)->MapImage));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(((TOverviewWindowView *)Window)->MapTileAtlas));
    Last = ROWS - 1;
    for (PixelY = 0; PixelY <= Last; PixelY++) {
        LastColumn = COLUMNS - 1;
        for (PixelX = 0; PixelX <= LastColumn; PixelX++) {
            BitBlt(DestinationDC, TILE_LEFT, TILE_TOP, BACKDROP_WIDTH, BACKDROP_HEIGHT, SourceDC, 0, 0, SRCCOPY);
        }
    }
    Last = ROWS - 1;
    for (PixelY = 0; PixelY <= Last; PixelY++) {
        BitBlt(DestinationDC, REST_LEFT, TILE_TOP, REST_WIDTH, BACKDROP_HEIGHT, SourceDC, 0, 0, SRCCOPY);
    }
    Last = COLUMNS - 1;
    for (PixelX = 0; PixelX <= Last; PixelX++) {
        BitBlt(DestinationDC, TILE_LEFT, REST_TOP, BACKDROP_WIDTH, REST_HEIGHT, SourceDC, 0, 0, SRCCOPY);
    }
    BitBlt(DestinationDC, REST_LEFT, REST_TOP, REST_WIDTH, REST_HEIGHT, SourceDC, 0, 0, SRCCOPY);
    PixelY = Top - 2;
    while (PixelY <= (int)(Bottom + 2)) {
        PixelX = Left - 1;
        while (PixelX <= (int)(Right + 1)) {
            OverviewPixelsToMapCell(PixelX, PixelY, &CellX, &CellY, &PixelRemainderX, &PixelRemainderY, Window);
            if (IsValidPackedMapPoint(POINT_BITS(CellX)) && TerrainBaseKindMap[CellX][CellY] != WATER_TERRAIN)
                BitBlt(DestinationDC, PixelX - PixelRemainderX, PixelY - PixelRemainderY - 2, 2, 2, SourceDC,
                       AtlasX(CellX, CellY), AtlasY(CellX, CellY), SRCCOPY);
            PixelX = PixelX + 2;
        }
        PixelY = PixelY + 2;
    }
}
#endif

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

#define OUTLINE_X(Window)                                                                                              \
    (MainScreenFormPtr->ScrollCoordinateX * 2 - 1 - Window->MapScrollPixelX - OutlineGeometry[MapFacing][6])
#define OUTLINE_Y(Window)                                                                                              \
    (MainScreenFormPtr->ScrollCoordinateY - Window->MapScrollPixelY - OutlineGeometry[MapFacing][7])

#if defined(SPLICE) && defined(HD)
/* The outline's place on the overview: as large as the map's window shows. */
/* STRING RESULT */
void HDOverviewOutline(TRect *Result, TOverviewWindowView *Window)
{
    int HorizontalGrowth, VerticalGrowth, HorizontalInset, VerticalInset;
    TRect *With; /* with Result */
    if (MapFacing % 2 == 0) {
        HorizontalGrowth = (HDMapWidth - 624) / 16;
        VerticalGrowth = (HDMapHeight - 404) / 16;
    } else {
        HorizontalGrowth = (HDMapHeight - 404) / 8;
        VerticalGrowth = (HDMapWidth - 624) / 32;
    }
    HorizontalInset = HorizontalGrowth / 2;
    VerticalInset = VerticalGrowth / 2;
    /* quarter turns swap or reverse the window's offsets on the overview */
    if (MapScale > 1)
        switch (MapFacing) {
            case 0:
                HorizontalInset = HDColumnInset * 2;
                VerticalInset = HDRowInset;
                break;
            case 1:
                HorizontalInset = HorizontalGrowth - HDRowInset * 2;
                VerticalInset = HDColumnInset;
                break;
            case 2:
                HorizontalInset = HorizontalGrowth - HDColumnInset * 2;
                VerticalInset = VerticalGrowth - HDRowInset;
                break;
            case 3:
                HorizontalInset = HDRowInset * 2;
                VerticalInset = VerticalGrowth - HDColumnInset;
                break;
        }
    With = Result;
    With->Left = OUTLINE_X(Window) - HorizontalInset;
    With->Top = OUTLINE_Y(Window) - VerticalInset;
    With->Right = OutlineGeometry[MapFacing][0] + With->Left + HorizontalGrowth;
    With->Bottom = OutlineGeometry[MapFacing][1] + With->Top + VerticalGrowth;
}

void CenterMainMapFromOverview(int X, int Y, TOverviewWindowView *Window)
{
    TRect Bounds;
    THauptschirm *With; /* with MainScreenFormPtr^ */
    TRect Outline;
    With = MainScreenFormPtr;
    if (MapScale > 1) {
        RecordStore((HDOverviewOutline(&Outline, Window), &Outline), &Bounds, sizeof(TRect));
        With->ScrollCoordinateX =
            (With->ScrollCoordinateX * 2 + X - Bounds.Left - (Bounds.Right - Bounds.Left) / 2) / 2;
        With->ScrollCoordinateY = With->ScrollCoordinateY + Y - Bounds.Top - (Bounds.Bottom - Bounds.Top) / 2;
    } else {
        With->ScrollCoordinateX = (X - OutlineGeometry[MapFacing][8] + Window->MapScrollPixelX) / 2;
        With->ScrollCoordinateY = Y - OutlineGeometry[MapFacing][9] + Window->MapScrollPixelY;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171349 */
#ifdef HD
void DrawOverviewViewportOutline(TOverviewWindowView *Window)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    TRect Bounds;
    int PreviousMode;
    TRect Outline;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->MapImage));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->ViewportOutlineBitmap));
    RecordStore((HDOverviewOutline(&Outline, Window), &Outline), &Bounds, sizeof(TRect));
    PreviousMode = SetStretchBltMode(DestinationDC, COLORONCOLOR);
    StretchBlt(DestinationDC, Bounds.Left, Bounds.Top, Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top, SourceDC,
               OutlineGeometry[MapFacing][2], OutlineGeometry[MapFacing][3], OutlineGeometry[MapFacing][0],
               OutlineGeometry[MapFacing][1], SRCAND);
    StretchBlt(DestinationDC, Bounds.Left, Bounds.Top, Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top, SourceDC,
               OutlineGeometry[MapFacing][4], OutlineGeometry[MapFacing][5], OutlineGeometry[MapFacing][0],
               OutlineGeometry[MapFacing][1], SRCINVERT);
    SetStretchBltMode(DestinationDC, PreviousMode);
}
#else
void DrawOverviewViewportOutline(TOverviewWindowView *Window)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->MapImage));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->ViewportOutlineBitmap));
    BitBlt(DestinationDC, OUTLINE_X(Window), OUTLINE_Y(Window), OutlineGeometry[MapFacing][0],
           OutlineGeometry[MapFacing][1], SourceDC, OutlineGeometry[MapFacing][2], OutlineGeometry[MapFacing][3],
           SRCAND);
    BitBlt(DestinationDC, OUTLINE_X(Window), OUTLINE_Y(Window), OutlineGeometry[MapFacing][0],
           OutlineGeometry[MapFacing][1], SourceDC, OutlineGeometry[MapFacing][4], OutlineGeometry[MapFacing][5],
           SRCINVERT);
}
#endif
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171485 */
#ifdef HD
void EraseOverviewViewportOutline(TOverviewWindowView *Window)
{
    TRect Bounds;
    TRect Outline;
    if (Window->Form.Height == 0)
        return;
    RecordStore((HDOverviewOutline(&Outline, Window), &Outline), &Bounds, sizeof(TRect));
    if (Bounds.Right > 0 && Bounds.Bottom > 0 && Bounds.Left < Window->MapImageWidth &&
        Bounds.Top < Window->MapImageHeight)
        DrawOverviewPixels(MaxInt32(0, Bounds.Left - 1), MaxInt32(0, Bounds.Top - 1),
                           MinInt32(Bounds.Right, Window->MapImageWidth),
                           MinInt32(Bounds.Bottom, Window->MapImageHeight), Window);
}
#else
void EraseOverviewViewportOutline(TOverviewWindowView *Window)
{
    int OutlineX;
    int OutlineY;
    OutlineX = OUTLINE_X(Window);
    OutlineY = OUTLINE_Y(Window);
    DrawOverviewPixels(OutlineX - 1, OutlineY - 1, OutlineGeometry[MapFacing][0] + OutlineX,
                       OutlineGeometry[MapFacing][1] + OutlineY, Window);
}
#endif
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
    RedrawOverviewPixelRect(LayerMask,
                            ProjectOverviewPixelX(FirstCellX, FirstCellY, Window) - (LastCellY - FirstCellY) * 2,
                            ProjectOverviewPixelY(FirstCellX, FirstCellY, Window),
                            (LastCellY - FirstCellY) * 2 + ProjectOverviewPixelX(LastCellX, LastCellY, Window),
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
    if (IN_SMALL_SET(Layers, Window->LayerIndex)) {
        if (EraseOldOutline != 0)
            EraseOverviewViewportOutline(Window);
        DrawOverviewPixelsForActiveLayer(Layers, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds,
                                         Window);
        DrawOverviewViewportOutline(Window);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001717cf */
#define EXPANDED(Extent)                                                                                               \
    WORD_RIGHT_FIRST(_DX, LeftPixel, -, Extent), WORD_RIGHT_FIRST(_DX, TopPixel, -, Extent), Extent + RightPixel,      \
        Extent + BottomPixel, Window
void DrawOverviewPixelsForActiveLayer(uint8_t Layers, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                                      uint16_t BottomPixel, uint8_t ExpandLayerBounds, void *Window)
{
    if (IN_SMALL_SET(Layers, ((TOverviewWindowView *)Window)->LayerIndex)) {
        if (((TOverviewWindowView *)Window)->ReliefEnabled == 1) {
            switch (((TOverviewWindowView *)Window)->LayerIndex) {
                case 0:
                    DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
                case 1:
                    DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
                case 2:
                    if (ExpandLayerBounds != 0)
                        DrawOverviewCoarseValues(EXPANDED(CoarseMapEffectExtent));
                    else {
                        DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    }
                    break;
                case 3:
                    if (ExpandLayerBounds != 0)
                        DrawOverviewStructureClasses(EXPANDED(StructureClassEffectExtent));
                    else {
                        DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    }
                    break;
                case 4:
                    DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
                case 5:
                    DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
            }
        } else {
            switch (((TOverviewWindowView *)Window)->LayerIndex) {
                case 0:
                    DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
                case 1:
                    DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
                case 2:
                    if (ExpandLayerBounds != 0)
                        DrawOverviewCoarseValues(EXPANDED(CoarseMapEffectExtent));
                    else {
                        DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    }
                    break;
                case 3:
                    if (ExpandLayerBounds != 0)
                        DrawOverviewStructureClasses(EXPANDED(StructureClassEffectExtent));
                    else {
                        DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    }
                    break;
                case 4:
                    DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
                case 5:
                    DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, Window);
                    break;
            }
        }
    }
}
#undef EXPANDED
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
    BitBlt(DestinationDC, ClampNonNegative(-DeltaX), ClampNonNegative(-DeltaY), Window->MapImageWidth - __abs__(DeltaX),
           Window->MapImageHeight - __abs__(DeltaY), DestinationDC, ClampNonNegative(DeltaX), ClampNonNegative(DeltaY),
           SRCCOPY);
    Window->MapScrollPixelX = (Window->MapScrollPixelX + DeltaX);
    Window->MapScrollPixelY = (Window->MapScrollPixelY + DeltaY);
    if (DeltaX > 0)
        DrawOverviewExposedPixels(Window->MapImageWidth - DeltaX, 0, Window->MapImageWidth, Window->MapImageHeight,
                                  Window);
    if (DeltaX < 0)
        DrawOverviewExposedPixels(0, 0, -DeltaX, Window->MapImageHeight, Window);
    if (DeltaY > 0)
        DrawOverviewExposedPixels(ClampNonNegative(-DeltaX), Window->MapImageHeight - DeltaY,
                                  Window->MapImageWidth - ClampNonNegative(DeltaX), Window->MapImageHeight, Window);
    if (DeltaY < 0)
        DrawOverviewExposedPixels(ClampNonNegative(-DeltaX), 0, Window->MapImageWidth - ClampNonNegative(DeltaX),
                                  -DeltaY, Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171c74 */
/* Delphi TUebersichtsmap2.UmschaltbildMouseDown; shortened (Borland keeps 31 characters) */
void TUebersichtsmap2__UmschaltDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                    TOverviewWindowView *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Button == 0) { /* mbLeft */
        if (Self->ReliefEnabled == 1)
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->PressedReliefToggleBitmap));
        else
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->PressedSlopeToggleBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->ReliefToggleImage));
        Self->PressedControl = 4;
        BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
        TControl__Refresh(Self->ReliefToggleImage);
        PlaySoundEffect(8);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171d21 */
/* Delphi TUebersichtsmap2.UmschaltbildMouseUp; shortened (Borland keeps 31 characters) */
void TUebersichtsmap2__UmschaltUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                  TOverviewWindowView *Self)
{
    uint16_t SourceDC, DestinationDC;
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
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->ReliefToggleBitmap));
        else
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->SlopeToggleBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->ReliefToggleImage));
        BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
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
int32_t GetOverviewVerticalThumbY(TOverviewWindowView *Window)
{
    int32_t Minimum, Maximum, ScrollValue, TrackStartY, TrackEndY, ThumbY;
    Minimum = Window->VerticalScrollMinimum;
    Maximum = Window->VerticalScrollMaximum;
    ScrollValue = Window->VerticalScrollValue;
    TrackStartY = SCROLL_ARROW_PIXELS;
    TrackEndY = SCROLL_HEIGHT(Window->VerticalScrollImage) - SCROLL_ARROW_PIXELS - THUMB_TRAVEL_INSET;
    ThumbY =
        ((ScrollValue - Minimum) * (TrackEndY - TrackStartY) + (Maximum - Minimum) * TrackStartY) / (Maximum - Minimum);
    return ThumbY;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00171f52 */
int32_t OverviewVerticalThumbYToScrollValue(int32_t ThumbY, TOverviewWindowView *Window)
{
    int32_t Minimum, Maximum, ScrollValue, TrackStartY, TrackEndY, ThumbPixelY;
    Minimum = Window->VerticalScrollMinimum;
    Maximum = Window->VerticalScrollMaximum;
    ThumbPixelY = ThumbY;
    TrackStartY = SCROLL_ARROW_PIXELS;
    TrackEndY = SCROLL_HEIGHT(Window->VerticalScrollImage) - SCROLL_ARROW_PIXELS - THUMB_TRAVEL_INSET;
    ScrollValue = ((ThumbPixelY - TrackStartY) * (Maximum - Minimum) + (TrackEndY - TrackStartY) * Minimum) /
                  (TrackEndY - TrackStartY);
    return ScrollValue;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017200e */
void DrawOverviewVerticalThumb(TOverviewWindowView *Window)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->VerticalScrollImage));
    BitBlt(DestinationDC, 0, GetOverviewVerticalThumbY(Window), 16, 19, SourceDC, 0, 16, SRCAND);
    BitBlt(DestinationDC, 0, GetOverviewVerticalThumbY(Window), 16, 19, SourceDC, 16, 16, SRCINVERT);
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
void StepOverviewVerticalScroll(int ScrollDelta, TOverviewWindowView *Window)
{
    int NewScrollValue;
    NewScrollValue = Window->VerticalScrollValue + ScrollDelta;
    if (NewScrollValue < Window->VerticalScrollMinimum)
        NewScrollValue = Window->VerticalScrollMinimum;
    else {
        if (NewScrollValue > Window->VerticalScrollMaximum)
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
/* ADDRESS: MAIN 0x0017222b */
/* Delphi TUebersichtsmap2.NSScrollBildMouseDown; shortened like NSScrollMove */
#define SCROLLBAR Self->VerticalScrollImage
#define DRAW_PRESSED_ARROW(Bitmap, Top)                                                                                \
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap));                                                         \
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->VerticalScrollImage));                                  \
    BitBlt(DestinationDC, 0, Top, 16, 16, SourceDC, 0, 0, SRCCOPY)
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
        StartOverviewVerticalScroll(1, Self);
    } else if (SCROLL_HEIGHT(SCROLLBAR) - 16 <= Y) {
        DRAW_PRESSED_ARROW(DownPressedBitmap, SCROLL_HEIGHT(SCROLLBAR) - 16);
        Self->ScrollDownPressed = 1;
        TControl__Refresh(Self->VerticalScrollImage);
        PlaySoundEffect(9);
        StepOverviewVerticalScroll(5, Self);
        StartOverviewVerticalScroll(4, Self);
    } else if (Y < GetOverviewVerticalThumbY(Self)) {
        StepOverviewVerticalScroll(-30, Self);
        PlaySoundEffect(9);
        StartOverviewVerticalScroll(2, Self);
    } else if (Y > GetOverviewVerticalThumbY(Self) + 15) {
        StepOverviewVerticalScroll(30, Self);
        PlaySoundEffect(9);
        StartOverviewVerticalScroll(3, Self);
    } else {
        Self->VerticalThumbGrabY = Y - GetOverviewVerticalThumbY(Self);
        PlaySoundEffect(9);
        Self->DraggingVerticalThumb = 1;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172421 */
/* Delphi TUebersichtsmap2.NSScrollbildMouseMove; shortened (Borland keeps 31 characters) */
void TUebersichtsmap2__NSScrollMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    int ThumbPixelY;
    if ((Shift & 8) != 0 && Self->DraggingVerticalThumb != 0) { /* ssLeft */
        ThumbPixelY = Y - Self->VerticalThumbGrabY;
        if (ThumbPixelY < 0)
            ThumbPixelY = 0;
        else if (SCROLL_HEIGHT(Self->VerticalScrollImage) - THUMB_SIZE < ThumbPixelY)
            ThumbPixelY = SCROLL_HEIGHT(Self->VerticalScrollImage) - THUMB_SIZE;
        StepOverviewVerticalScroll(OverviewVerticalThumbYToScrollValue(ThumbPixelY, Self) - Self->MapScrollPixelY,
                                   Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001724a1 */
/* Delphi TUebersichtsmap2.NSScrollBildMouseUp; shortened like NSScrollMove */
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
int32_t GetOverviewHorizontalThumbX(TOverviewWindowView *Window)
{
    int32_t MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbX;
    MinimumScrollValue = Window->HorizontalScrollMinimum;
    MaximumScrollValue = Window->HorizontalScrollMaximum;
    ScrollValue = Window->HorizontalScrollValue;
    TrackStartX = 16;
    TrackEndX = OVERVIEW_BOUND(Window, 13).Right - OVERVIEW_BOUND(Window, 13).Left + 1;
    ThumbX = ((ScrollValue - MinimumScrollValue) * (TrackEndX - TrackStartX) +
              (MaximumScrollValue - MinimumScrollValue) * TrackStartX) /
             (MaximumScrollValue - MinimumScrollValue);
    return ThumbX;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001726a8 */
int32_t OverviewHorizontalThumbXToScrollValue(int32_t ThumbX, TOverviewWindowView *Window)
{
    int32_t MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbPixelX;
    MinimumScrollValue = Window->HorizontalScrollMinimum;
    MaximumScrollValue = Window->HorizontalScrollMaximum;
    ThumbPixelX = ThumbX;
    TrackStartX = 16;
    TrackEndX = OVERVIEW_BOUND(Window, 13).Right - OVERVIEW_BOUND(Window, 13).Left + 1;
    ScrollValue = ((ThumbPixelX - TrackStartX) * (MaximumScrollValue - MinimumScrollValue) +
                   (TrackEndX - TrackStartX) * MinimumScrollValue) /
                  (TrackEndX - TrackStartX);
    return ScrollValue;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172785 */
void DrawOverviewHorizontalThumb(TOverviewWindowView *Window)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->MenuImage));
    BitBlt(DestinationDC, GetOverviewHorizontalThumbX(Window), 0, 20, 16, SourceDC, 0, 0, SRCAND);
    BitBlt(DestinationDC, GetOverviewHorizontalThumbX(Window), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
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
void StepOverviewHorizontalScroll(int ScrollDelta, TOverviewWindowView *Window)
{
    int NewScrollValue;
    NewScrollValue = Window->HorizontalScrollValue + ScrollDelta;
    if (NewScrollValue < Window->HorizontalScrollMinimum)
        NewScrollValue = Window->HorizontalScrollMinimum;
    else {
        if (NewScrollValue > Window->HorizontalScrollMaximum)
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
/* ADDRESS: MAIN 0x001729a2 */
#define DRAW_PRESSED_MENU_ARROW(Bitmap, Left)                                                                          \
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap));                                                         \
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Self->MenuImage));                                                 \
    BitBlt(DestinationDC, Left, 0, 16, 16, SourceDC, 0, 0, SRCCOPY)
#define CONTROL_HIT(Control) (HitTestOverviewControl(X, Y, Control, Self) != 0)
#define PRESS_CONTROL(Control)                                                                                         \
    Self->PressedControl = Control;                                                                                    \
    PlaySoundEffect(9)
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
        StartOverviewHorizontalScroll(1, Self);
    } else if (CONTROL_HIT(14)) {
        DRAW_PRESSED_MENU_ARROW(RightScrollPressedBitmap, OVERVIEW_BOUND(Self, 14).Left);
        Self->PressedControl = 14;
        TControl__Refresh(Self->MenuImage);
        PlaySoundEffect(9);
        StepOverviewHorizontalScroll(5, Self);
        StartOverviewHorizontalScroll(4, Self);
    } else if (CONTROL_HIT(13)) {
        if (X < GetOverviewHorizontalThumbX(Self)) {
            StepOverviewHorizontalScroll(-30, Self);
            PlaySoundEffect(9);
            StartOverviewHorizontalScroll(2, Self);
        } else if (X > GetOverviewHorizontalThumbX(Self) + 15) {
            StepOverviewHorizontalScroll(30, Self);
            PlaySoundEffect(9);
            StartOverviewHorizontalScroll(3, Self);
        } else {
            Self->HorizontalThumbGrabX = X - GetOverviewHorizontalThumbX(Self);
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
        DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Self->MenuImage));
        BitBlt(DestinationDC, OVERVIEW_BOUND(Self, 21).Left, OVERVIEW_BOUND(Self, 21).Top,
               OVERVIEW_BOUND(Self, 21).Right - OVERVIEW_BOUND(Self, 21).Left,
               OVERVIEW_BOUND(Self, 21).Bottom - OVERVIEW_BOUND(Self, 21).Top + 1, SourceDC,
               OVERVIEW_BOUND(Self, 21).Left - OVERVIEW_BOUND(Self, 16).Left, 0, SRCCOPY);
        DrawOverviewCloseCaption(Self);
        Self->PressedControl = 21;
        TControl__Refresh(Self->MenuImage);
        PlaySoundEffect(8);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172e01 */
/* Delphi TUebersichtsmap2.MenubildMouseMove; shortened like NSScrollMove */
#define THUMB_BOUNDS Self->LayoutControlBounds[Self->LayoutIndex][13]
/* FRAME 6 */
void TUebersichtsmap2__MenubildMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    int ThumbPixelX, NewScrollValue;
    if ((Shift & 8) != 0 && Self->PressedControl == 13) { /* ssLeft */
        ThumbPixelX = X - Self->HorizontalThumbGrabX;
        if (ThumbPixelX < 0)
            ThumbPixelX = 0;
        else if (THUMB_BOUNDS.Right - THUMB_SIZE < ThumbPixelX)
            ThumbPixelX = THUMB_BOUNDS.Right - THUMB_SIZE;
        NewScrollValue = OverviewHorizontalThumbXToScrollValue(ThumbPixelX, Self);
        StepOverviewHorizontalScroll(NewScrollValue - Self->MapScrollPixelX, Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00172e99 */
/* Delphi TUebersichtsmap2.MenubildMouseUp; shortened like NSScrollMove */
#define RESTORE_MENU_CONTROL(Index)                                                                                    \
    if (Self->LayoutIndex == 0)                                                                                        \
        RestoreOverviewControlBitmap(&Self->MenuImage, Index, &Self->LargeMenuBitmap, Self);                           \
    else                                                                                                               \
        RestoreOverviewControlBitmap(&Self->MenuImage, Index, &Self->SmallMenuBitmap, Self)
void TUebersichtsmap2__MenubildUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                  TOverviewWindowView *Self)
{
    int32_t Unused; /* never used in the original */
    (void)Unused;
    switch (Self->PressedControl) {
        case 12:
            RESTORE_MENU_CONTROL(12);
            TControl__Refresh(Self->MenuImage);
            break;
        case 14:
            RESTORE_MENU_CONTROL(14);
            TControl__Refresh(Self->MenuImage);
            break;
        case 16 ... 20:
            if (HitTestOverviewControl(X, Y, Self->PressedControl, Self) != 0)
                SelectOverviewLayer(Self->PressedControl, Self);
            break;
        case 21:
            RESTORE_MENU_CONTROL(21);
            DrawOverviewCloseCaption(Self);
            TControl__Refresh(Self->MenuImage);
            PlaySoundEffect(10);
            if (HitTestOverviewControl(X, Y, Self->PressedControl, Self) != 0)
                CloseOverviewWindow(Self);
            break;
    }
    Self->PressedControl = 0;
    StopOverviewHorizontalScroll(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017303e */
#define SELECTED_ATLAS_BOUNDS ((TRect *)Window->PressedLayerAtlasBounds)[Window->SelectedLayerControl - 16]
#define SELECTED_BOUNDS Window->LayoutControlBounds[Window->LayoutIndex][Window->SelectedLayerControl]
void SelectOverviewLayer(int8_t ControlIndex, TOverviewWindowView *Window)
{
    uint16_t DestinationDC, SourceDC;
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
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->PressedMenuAtlas));
        DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->MenuImage));
        BitBlt(DestinationDC, SELECTED_BOUNDS.Left, SELECTED_BOUNDS.Top, 32, 32, SourceDC, SELECTED_ATLAS_BOUNDS.Left,
               SELECTED_ATLAS_BOUNDS.Top, SRCCOPY);
    }
    TControl__Refresh(Window->MenuImage);
    RedrawWholeOverview(Window);
    TControl__Refresh(Window->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001731f8 */
void RestoreOverviewControlBitmap(void *Image, int8_t ControlIndex, void *Bitmap, TOverviewWindowView *Window)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(*(void **)Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*(void **)Bitmap));
    BitBlt(DestinationDC, CONTROL_BOUND(Window, ControlIndex).Left, CONTROL_BOUND(Window, ControlIndex).Top,
           CONTROL_BOUND(Window, ControlIndex).Right - CONTROL_BOUND(Window, ControlIndex).Left + 1,
           CONTROL_BOUND(Window, ControlIndex).Bottom - CONTROL_BOUND(Window, ControlIndex).Top + 1, SourceDC,
           CONTROL_BOUND(Window, ControlIndex).Left, CONTROL_BOUND(Window, ControlIndex).Top, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173363 */
void SetOverviewImageBounds(void *Image, int8_t ControlIndex, TOverviewWindowView *Window)
{
    TControl__SetWidth(CONTROL_BOUND(Window, ControlIndex).Right - CONTROL_BOUND(Window, ControlIndex).Left + 1, Image);
    TControl__SetHeight(CONTROL_BOUND(Window, ControlIndex).Bottom - CONTROL_BOUND(Window, ControlIndex).Top + 1,
                        Image);
    TControl__SetLeft(CONTROL_BOUND(Window, ControlIndex).Left, Image);
    TControl__SetTop(CONTROL_BOUND(Window, ControlIndex).Top, Image);
#ifdef HD
    if (Image == Window->HeadingImage || Image == Window->MenuImage)
        PrepareScaledBitmap(Image);
    ScaleChild(Image);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0017346a */
void CopyOverviewImageBackground(TControlFields **Image, int8_t ControlIndex, void **Bitmap,
                                 TOverviewWindowView *Window)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(*Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Bitmap));
    BitBlt(DestinationDC, 0, 0,
           CONTROL_BOUND(Window, ControlIndex).Right - CONTROL_BOUND(Window, ControlIndex).Left + 1,
           CONTROL_BOUND(Window, ControlIndex).Bottom - CONTROL_BOUND(Window, ControlIndex).Top + 1, SourceDC, 0, 0,
           SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173553 */
void LayoutOverviewControls(TOverviewWindowView *Window)
{
    SetOverviewImageBounds(Window->MapImage, 9, Window);
    SetOverviewImageBounds(Window->HeadingImage, 1, Window);
    SetOverviewImageBounds(Window->VerticalScrollImage, 5, Window);
    SetOverviewImageBounds(Window->ReliefToggleImage, 4, Window);
    SetOverviewImageBounds(Window->MenuImage, 10, Window);
    Window->MapImageHeight =
        OVERVIEW_BOUND(Window, 9).Bottom - OVERVIEW_BOUND(Window, 9).Top + 1; /* MapImageHeight: control 9 */
    Window->MapImageWidth = OVERVIEW_BOUND(Window, 9).Right - OVERVIEW_BOUND(Window, 9).Left + 1;
    Window->MapScrollPixelY = MinInt32(Window->MapScrollPixelY, 502 - Window->MapImageHeight);
    Window->MapScrollPixelX = MinInt32(Window->MapScrollPixelX, 1002 - Window->MapImageWidth);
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
    DrawBitmapText(Window->HeadingImage, 9, 0, 2, OVERVIEW_BOUND(Window, 1).Right, 1, 1, Window->HeadingCaption[0]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001737f5 */
#define MAP_BOUNDS OVERVIEW_BOUND(Self, 9)
#define MAP_IMAGE Self->MapImage
/* IF CHAIN */
#ifdef HD
/* FRAME 12 */
#endif
void TUebersichtsmap2__MapBildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                        TOverviewWindowView *Self)
{
    int32_t Unused;
    TPoint CursorPos;
#ifdef HD
    int32_t Unused2;
    TOverviewWindowView *With; /* with Self */
    (void)Unused2;
    (void)CursorPos;
#endif
    (void)Unused;
    if (Shift == 8) { /* only ssLeft */
        EraseOverviewViewportOutline(Self);
#ifdef HD
        CenterMainMapFromOverview(X, Y, Self);
#else
        X = X - OutlineGeometry[MapFacing][8];
        Y = Y - OutlineGeometry[MapFacing][9];
        MainScreenFormPtr->ScrollCoordinateX = (X + Self->MapScrollPixelX) / 2;
        MainScreenFormPtr->ScrollCoordinateY = Y + Self->MapScrollPixelY;
        X = OutlineGeometry[MapFacing][8] + X; /* not read again */
        Y = OutlineGeometry[MapFacing][9] + Y;
#endif
        DrawOverviewViewportOutline(Self);
        TControl__Refresh(Self->MapImage);
        RefreshMainMapScrollbars(MainScreenFormPtr);
        RedrawMainMap(MainScreenFormPtr);
    } else if (Shift == 16) { /* only ssRight */
#ifdef HD
        With = Self;
        PanOverviewMap(X - With->MapImageWidth / 2, Y - With->MapImageHeight / 2, Self);
#else
        Self->PanAnchorX = OverviewMapFormPtr->Form.Left + MAP_IMAGE->Left + (MAP_BOUNDS.Right - MAP_BOUNDS.Left) / 2;
        Self->PanAnchorY = OverviewMapFormPtr->Form.Top + MAP_IMAGE->Top + (MAP_BOUNDS.Bottom - MAP_BOUNDS.Top) / 2;
        GetCursorPos(&CursorPos);
        PanOverviewMap(-Self->PanAnchorX + CursorPos.X, -Self->PanAnchorY + CursorPos.Y, Self);
#endif
        SyncOverviewScrollThumbs(Self);
        TControl__Refresh(Self->MapImage);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001739b1 */
#ifdef HD
#define MAP_WIDTH Self->MapImageWidth
#define MAP_HEIGHT Self->MapImageHeight
#else
#define MAP_WIDTH Self->MapImage->Width
#define MAP_HEIGHT Self->MapImage->Height
#endif
void TUebersichtsmap2__MapBildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    uint8_t Unused[8]; /* never used in the original */
    (void)Unused;
    if (X < 0)
        return;
    if (X > MAP_WIDTH)
        return;
    if (Y < 0)
        return;
    if (Y > MAP_HEIGHT)
        return;
    if (Shift != 8) /* only ssLeft */
        return;
    EraseOverviewViewportOutline(Self);
#ifdef HD
    CenterMainMapFromOverview(X, Y, Self);
#else
    X = X - OutlineGeometry[MapFacing][8];
    Y = Y - OutlineGeometry[MapFacing][9];
    MainScreenFormPtr->ScrollCoordinateX = (X + Self->MapScrollPixelX) / 2;
    MainScreenFormPtr->ScrollCoordinateY = Y + Self->MapScrollPixelY;
    X = OutlineGeometry[MapFacing][8] + X; /* not read again */
    Y = OutlineGeometry[MapFacing][9] + Y;
#endif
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173ac3 */
/* Delphi TUebersichtsmap2.UeberschriftbildMouseDown */
void TUebersichtsmap2__HeadingDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                   TOverviewWindowView *Self)
{
    uint16_t DestinationDC, SourceDC;
    if (OVERVIEW_BOUND(Self, 2).Right >= X) {
        if ((Shift & 8) != 0) { /* ssLeft */
            Self->PressedControl = 2;
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
            DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Self->HeadingImage));
            BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
            TControl__Refresh(Self->HeadingImage);
            PlaySoundEffect(8);
        }
    } else if (OVERVIEW_BOUND(Self, 3).Left <= X) {
        if ((Shift & 8) != 0) {
            Self->PressedControl = 3;
            if (Self->LayoutIndex == 0)
                SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->SmallPressedHeadingBitmap));
            else
                SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Self->LargePressedHeadingBitmap));
            DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Self->HeadingImage));
            BitBlt(DestinationDC, OVERVIEW_BOUND(Self, 3).Left, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
            TControl__Refresh(Self->HeadingImage);
            PlaySoundEffect(8);
        }
    } else {
        Self->PressedControl = 1;
        GetCursorPos(&Self->HeadingDragOffset);
        Self->HeadingDragOffset.X = Self->HeadingDragOffset.X - OverviewMapFormPtr->Form.Left;
        Self->HeadingDragOffset.Y = Self->HeadingDragOffset.Y - OverviewMapFormPtr->Form.Top;
        TForm__SetClientHeight(COLLAPSED_HEIGHT, OverviewMapFormPtr);
        Self->HeadingDoubleClick = (Shift & 0x40) != 0; /* ssDouble */
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173c9b */
/* Delphi TUebersichtsmap2.UeberschriftbildMouseMove; shortened like NSScrollMove */
void TUebersichtsmap2__HeadingMove(TObject Sender, uint8_t Shift, int X, int Y, TOverviewWindowView *Self)
{
    if ((Shift & 8) != 0 && Self->PressedControl == 1) { /* ssLeft */
        GetCursorPos(&Self->HeadingDragCursor);
        TControl__SetLeft(MinInt32(DisplayWidth - Self->Form.Width,
                                   MaxInt32(0, Self->HeadingDragCursor.X - Self->HeadingDragOffset.X)),
                          Self);
        TControl__SetTop(MinInt32(DisplayHeight - Self->Form.Height,
                                  MaxInt32(0, Self->HeadingDragCursor.Y - Self->HeadingDragOffset.Y)),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173d2b */
/* Delphi TUebersichtsmap2.UeberschriftbildMouseUp */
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
        TControl__SetHeight(UI_PIXELS(OVERVIEW_BOUND(Self, 0).Bottom + 1), Self);
    Self->PressedControl = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173e73 */
void ResizeOverviewForLayout(TOverviewWindowView *Window)
{
    TControl__SetHeight(0, Window);
    TControl__SetWidth(UI_PIXELS(OVERVIEW_BOUND(Window, 0).Right + 1), Window);
    LayoutOverviewControls(Window);
    SelectOverviewLayer(10, Window);
    SyncOverviewScrollThumbs(Window);
    TControl__SetHeight(UI_PIXELS(OVERVIEW_BOUND(Window, 0).Bottom + 1), Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00173eee */
void DrawOverviewCloseCaption(TOverviewWindowView *Window)
{
    DrawBitmapText(Window->MenuImage, 9, Window->LayoutControlBounds[Window->LayoutIndex][21].Left,
                   Window->LayoutControlBounds[Window->LayoutIndex][21].Top + 8,
                   Window->LayoutControlBounds[Window->LayoutIndex][21].Right -
                       Window->LayoutControlBounds[Window->LayoutIndex][21].Left,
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
        TControl__SetWidth(UI_PIXELS(Window->LayoutControlBounds[Window->LayoutIndex][0].Right + 1), Window);
        LayoutOverviewControls(Window);
        SelectOverviewLayer(10, Window);
        SyncOverviewScrollThumbs(Window);
        TControl__SetHeight(UI_PIXELS(Window->LayoutControlBounds[Window->LayoutIndex][0].Bottom + 1), Window);
    } else {
        TControl__SetWidth(UI_PIXELS(Window->LayoutControlBounds[Window->LayoutIndex][0].Right + 1), Window);
        LayoutOverviewControls(Window);
        SelectOverviewLayer(10, Window);
        SyncOverviewScrollThumbs(Window);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174079 */
/* a scroll position kept between 0 and Highest */
#define CLAMP_SCROLL(Position, Highest) (MaxInt32(MinInt32(Position, Highest), 0))
void ActivateOverviewWindow(TOverviewWindowView *Window)
{
    Window->MapScrollPixelX = CLAMP_SCROLL((MainScreenFormPtr->ScrollCoordinateX + 10) * 2 - Window->MapImageWidth / 2,
                                           1002 - Window->MapImageWidth);
    Window->MapScrollPixelY = CLAMP_SCROLL(MainScreenFormPtr->ScrollCoordinateY + 13 - Window->MapImageHeight / 2,
                                           502 - Window->MapImageHeight);
    InitializeOverviewVerticalScroll(0, 502 - Window->MapImageHeight, Window->MapScrollPixelY, Window);
    InitializeOverviewHorizontalScroll(0, 1002 - Window->MapImageWidth, Window->MapScrollPixelX, Window);
    SelectOverviewLayer(10, Window);
    TControl__BringToFront(Window);
    SyncOverviewScrollThumbs(Window);
    DrawOverviewCloseCaption(Window);
    TControl__SetHeight(UI_PIXELS_WORD(OVERVIEW_BOUND(Window, 0).Bottom + 1), Window);
#ifdef HD
    RaiseGamePanel(Window, MainScreenFormPtr);
#endif
    PlaySoundEffect(13);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001741ad */
#define NEXT_NUMBER() StrToInt((SysCopy(Temp, DataLine, 1, 5), Temp))
#define DROP_NUMBER() SysDelete(DataLine, 1, 5)
/* a bound's offset is formed before its row's */
#define PRESSED_BOUND(Control, Bound) (((int (*)[4])Window->PressedLayerAtlasBounds)[Control - 16][Bound])
#define LAYOUT_BOUND(Layout, Control, Bound) (((int (*)[22][4])Window->LayoutControlBounds)[Layout][Control][Bound])
void LoadOverviewCaptionsAndBounds(TOverviewWindowView *Window)
{
    int8_t Layout, ControlIndex, BoundIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_LITERAL(0x4193)), Temp)); /* Uebermap.txt */
    ResetText(DataFile);
    READ_LINE_OR_HALT(DataFile, DataLine);
    for (ControlIndex = 1; ControlIndex <= 1; ControlIndex++) { /* one pass, as in the original */
        READ_LINE_OR_HALT(DataFile, DataLine);
        PStrStore(DataLine, Window->HeadingCaption[ControlIndex - 1], 255);
    }
    CloseText(DataFile);
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x41A0)), Temp)); /* Uebermap.dat */
    ResetText(DataFile);
    READ_LINE_OR_HALT(DataFile, DataLine);
    for (ControlIndex = 16; ControlIndex <= 21; ControlIndex++) {
        READ_LINE_OR_HALT(DataFile, DataLine);
        for (BoundIndex = 0; BoundIndex <= 3; BoundIndex++) {
            PRESSED_BOUND(ControlIndex, BoundIndex) = NEXT_NUMBER();
            DROP_NUMBER();
        }
    }
    READ_LINE_OR_HALT(DataFile, DataLine);
    for (Layout = 0; Layout <= 1; Layout++) {
        for (ControlIndex = 0; ControlIndex <= 21; ControlIndex++) {
            READ_LINE_OR_HALT(DataFile, DataLine);
            for (BoundIndex = 0; BoundIndex <= 3; BoundIndex++) {
                LAYOUT_BOUND(Layout, ControlIndex, BoundIndex) = NEXT_NUMBER();
                DROP_NUMBER();
            }
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174538 */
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
    Window->LayoutControlBounds = GetMem(2 * sizeof(*Window->LayoutControlBounds));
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
    TControl__SetWidth(UI_PIXELS_WORD(Window->LayoutControlBounds[Window->LayoutIndex][0].Right + 1), Window);
    TControl__SetTop(0, Window);
    TControl__SetLeft(0, Window);
    Window->MapScrollPixelX = CLAMP_SCROLL((MainScreenFormPtr->ScrollCoordinateX + 10) * 2 - Window->MapImageWidth / 2,
                                           1002 - Window->MapImageWidth);
    Window->MapScrollPixelY = CLAMP_SCROLL(MainScreenFormPtr->ScrollCoordinateY + 13 - Window->MapImageHeight / 2,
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
    FreeMem(Window->PressedLayerAtlasBounds, LAYER_ATLAS_BOUNDS_BYTES);
    FreeMem(Window->LayoutControlBounds, 2 * sizeof(*Window->LayoutControlBounds));
    FreeMem(Window->HeadingCaption, 256);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00174c95 */
#define PAN(DeltaX, DeltaY) PanOverviewFromKeyboard(DeltaX, DeltaY, ENCLOSING_FRAME)
void TUebersichtsmap2__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TOverviewWindowView *Self)
{
    if (Shift == 0 || Shift == SHIFT_KEY) {
        switch (*Key) {
            case '1':
            case VK_F1:
                SelectOverviewLayer(16, Self);
                break;
            case '2':
            case VK_F2:
                SelectOverviewLayer(17, Self);
                break;
            case '3':
            case VK_F3:
                SelectOverviewLayer(18, Self);
                break;
            case '4':
            case VK_F4:
                SelectOverviewLayer(19, Self);
                break;
            case '5':
            case VK_F5:
                SelectOverviewLayer(20, Self);
                break;
            case VK_END:
            case VK_NUMPAD1:
                PAN(-20, 20);
                break;
            case VK_DOWN:
            case VK_NUMPAD2:
                PAN(0, 20);
                break;
            case VK_NEXT:
            case VK_NUMPAD3:
                PAN(20, 20);
                break;
            case VK_LEFT:
            case VK_NUMPAD4:
                PAN(-20, 0);
                break;
            case VK_RIGHT:
            case VK_NUMPAD6:
                PAN(20, 0);
                break;
            case VK_HOME:
            case VK_NUMPAD7:
                PAN(-20, -20);
                break;
            case VK_UP:
            case VK_NUMPAD8:
                PAN(0, -20);
                break;
            case VK_PRIOR:
            case VK_NUMPAD9:
                PAN(20, -20);
                break;
            case VK_RETURN:
            case VK_ESCAPE:
                CloseOverviewWindow(Self);
                break;
            case VK_SPACE:
                TControl__BringToFront(MainScreenFormPtr);
                break;
            default:
                THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
                break;
        }
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            CloseOverviewWindow(Self);
        }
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
