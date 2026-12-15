/* DARSTELL.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "render/map_render.h"
#include "ui/main_window.h"

#define LAST_VIEWPORT_COLUMN 19

int CDECL __abs__(int);

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0002 */
void DrawActiveModeButton(int8_t ButtonIndex)
{
    ModeButtonCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(ButtonBitmap));
    MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->ButtonImage));
    BitBlt(MainMapCanvasHandle, ModeBarBounds[ButtonIndex][0], 0, 25, 25, ModeButtonCanvasHandle,
           ModeBarBounds[ButtonIndex][0], 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a21b7 */
/* FRAME 2 */
uint8_t NEAR IsProjectedMapRangeVisible(int FirstColumn, int LastColumn, int LowerRow, int UpperRow,
                                        int LowerBoundHeight, int UpperBoundHeight)
{
    uint8_t Result;
    if (FirstColumn > LAST_VIEWPORT_COLUMN || LastColumn < 0 || UpperBoundHeight * 9 / 32 + 1 > UpperRow ||
        LowerBoundHeight * 9 / 32 + 42 < LowerRow)
        _AL = 0;
    else
        _AL = 1;
    Result = _AL;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a264d */
void RedrawMapBetweenPoints(int FirstX, int FirstY, int LastX, int LastY)
{
    RedrawMapRect((uint16_t)MinInt32(FirstX, LastX), (uint16_t)MinInt32(FirstY, LastY), __abs__(FirstX - LastX) + 1,
                  __abs__(FirstY - LastY) + 1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a2697 */
void RedrawBottomMapRows(int RowCount)
{
    if (RowCount > 0)
        RenderMapColumns(0, LAST_VIEWPORT_COLUMN, RowCount);
}

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a26ae */
void RedrawTopMapRows(int RowCount)
{
    if (RowCount > 0)
        RenderMapColumns(0, LAST_VIEWPORT_COLUMN, -RowCount);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a26c8 */
void RedrawMapColumnRange(int FirstColumn, int LastColumn)
{
    if (LastColumn >= 0 && FirstColumn <= LAST_VIEWPORT_COLUMN)
        RenderMapColumns((uint16_t)MaxInt32(FirstColumn, 0), (uint16_t)MinInt32(LastColumn, LAST_VIEWPORT_COLUMN), 0);
}
#endif

/* ADDRESS: MAIN 0x000a2700 */
void RenderFullMapView(void)
{
    RenderMapColumns(0, LAST_VIEWPORT_COLUMN, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a2d4c */
#define ALLOCATE_RENDER(Table, Size) *(void *NEAR *)&Table = GetMem(Size)
void AllocateAndLoadRenderTables(void)
{
    ALLOCATE_RENDER(RenderRatingMarkRectsPtr, 0x318);
    ALLOCATE_RENDER(RenderOwnerMarkRectsPtr, 0x240);
    ALLOCATE_RENDER(SlopeRotationTablePtr, 0x4C);
    ALLOCATE_RENDER(RotatedRiverTilesPtr, 0xA0);
    ALLOCATE_RENDER(RotatedRoadTilesPtr, 0xB4);
    ALLOCATE_RENDER(RowStepXTablePtr, 0x10);
    ALLOCATE_RENDER(RowStepYTablePtr, 0x10);
    ALLOCATE_RENDER(ColumnTileXOffsetsPtr, 0x140);
    ALLOCATE_RENDER(RowTileXOffsetsPtr, 0x1B0);
    ALLOCATE_RENDER(ColumnTileYOffsetsPtr, 0x140);
    ALLOCATE_RENDER(RowTileYOffsetsPtr, 0x1B0);
    LoadRenderTablesFromFile();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a2df8 */
void FreeRenderTables(void)
{
    FreeMem(*(TObject NEAR *)&SlopeRotationTablePtr, 0x4C);
    FreeMem(RotatedRiverTilesPtr, 0xA0);
    FreeMem(RotatedRoadTilesPtr, 0xB4);
    FreeMem(RowStepXTablePtr, 0x10);
    FreeMem(RowStepYTablePtr, 0x10);
    FreeMem(ColumnTileXOffsetsPtr, 0x140);
    FreeMem(RowTileXOffsetsPtr, 0x1B0);
    FreeMem(ColumnTileYOffsetsPtr, 0x140);
    FreeMem(RowTileYOffsetsPtr, 0x1B0);
    FreeMem(RenderRatingMarkRectsPtr, 0x318);
    FreeMem(RenderOwnerMarkRectsPtr, 0x240);
}
#endif
