/* DARSTELL.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "render/map_render.h"
#include "ui/main_window.h"

#define LAST_VIEWPORT_COLUMN 19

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0074 */
#define ALL_MODE_BUTTONS 23
void DrawInactiveModeButtons(int8_t ButtonIndex)
{
    if (ButtonIndex == ALL_MODE_BUTTONS) {
        ModeButtonCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(DisabledButtonBitmap));
        MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->ButtonImage));
        BitBlt(MainMapCanvasHandle, 0, 0, 640, 25, ModeButtonCanvasHandle, 0, 0, SRCCOPY);
    } else {
        ModeButtonCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(DisabledButtonBitmap));
        MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->ButtonImage));
        BitBlt(MainMapCanvasHandle, ModeBarBounds[ButtonIndex][0], 0, 25, 25, ModeButtonCanvasHandle,
               ModeBarBounds[ButtonIndex][0], 0, SRCCOPY);
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a075e */
/* FRAME 2 */
uint8_t GetViewCornerHeight(int X, int Y)
{
    uint8_t Result;
    _AL = MapFacingStorage[0];
    if (_AL == 0)
        Result = TerrainHeightMap[X][Y];
    else if (_AL == 1) {
        if (X >= 1)
            Result = TerrainHeightMap[X - 1][Y];
        else
            Result = 0;
    } else if (_AL == 2) {
        if (X >= 1 && Y >= 1)
            Result = TerrainHeightMap[X - 1][Y - 1];
        else
            Result = 0;
    } else if (_AL == 3) {
        if (Y >= 1)
            Result = TerrainHeightMap[X][Y - 1];
        else
            Result = 0;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0811 */
#define FRAME_ROW RIGHT_FIRST(_CX, Frame, /, Width)
#define FRAME_COLUMN RIGHT_FIRST(_CX, Frame, %, Width)
/* FRAME 4 */
uint8_t NEAR RotateTileFrameIndex(uint8_t Width, uint8_t Height, uint8_t Frame)
{ /* a footprint's frames, numbered row by row, turned with the map; Delphi evaluates right operands first */
    uint8_t Result;
    uint16_t RotatedFrame;
    _AL = MapFacing;
    if (_AL == 0)
        RotatedFrame = Frame;
    else if (_AL == 1)
        RotatedFrame =
            RIGHT_FIRST(_SI, FRAME_ROW, +,
                        WORD_RIGHT_FIRST(_DX, Height, *, RIGHT_FIRST(_DX, UNFOLDED(Width - 1), -, FRAME_COLUMN)));
    else if (_AL == 2)
        RotatedFrame = RIGHT_FIRST(_CX, UNFOLDED(WORD_RIGHT_FIRST(_DX, Width, *, Height) - 1), -, Frame);
    else if (_AL == 3)
        RotatedFrame = RIGHT_FIRST(_SI, UNFOLDED(RIGHT_FIRST(_DX, UNFOLDED(Height - 1), -, FRAME_ROW)), +,
                                   WORD_RIGHT_FIRST(_DX, Height, *, FRAME_COLUMN));
    Result = RotatedFrame;
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0997 */
/* DARSTELL.TTileKindView. */
typedef struct {
    uint8_t Kind;
} TTileKindView;
#define TILE_DEFINITION TileRenderDefinitionsPtr[Tile->Kind]
#define TURN(From, To)                                                                                                 \
    case From:                                                                                                         \
        Tile->Kind = To;                                                                                               \
        break;
/* FRAME 2 */
uint8_t RotateTileKindAndFrame(TTileKindView *Tile, uint8_t Frame)
{ /* the frame, and for tiles that have one the kind, that show Tile turned to the map facing */
    uint8_t Result;
    _AL = Tile->Kind;
    if (_AL == 11)
        Result = (_DX = Frame, FourColumnFrameRotations[MapFacing][_DX]);
    else if (_AL == 52)
        Result = (_DX = Frame, SixColumnFrameRotations[MapFacing][_DX]);
    else if (_AL == 0 || _AL == 21 || _AL == 12 || _AL == 31 || _AL == TOURIST_TILE_KIND)
        Result = Frame;
    else {
        Result = RotateTileFrameIndex(TILE_DEFINITION.FootprintWidth, TILE_DEFINITION.FootprintHeight,
                                      (_CX = TILE_DEFINITION.FramePeriod, Frame) % (int)_CX);
        _AL = MapFacing;
        if (_AL == 1 || _AL == 3)
            Tile->Kind = TILE_DEFINITION.QuarterTurnKind;
        _AL = MapFacing;
        if (_AL == 2 || _AL == 1) {
            _AL = Tile->Kind;
            if (_AL == 40)
                Tile->Kind = 81;
            else if (_AL == 44)
                Tile->Kind = 83;
            else if (_AL == 48)
                Tile->Kind = 85;
        }
        _AL = MapFacing;
        if (_AL == 2 || _AL == 3) {
            _AL = Tile->Kind;
            if (_AL == 41)
                Tile->Kind = 82;
            else if (_AL == 45)
                Tile->Kind = 84;
            else if (_AL == 49)
                Tile->Kind = 86;
        }
        _AL = MapFacing;
        if (_AL == 2) {
            switch (Tile->Kind) {
                TURN(88, 90)
                TURN(89, 91)
                TURN(90, 88)
                TURN(91, 89)
                TURN(92, 94)
                TURN(93, 95)
                TURN(94, 92)
                TURN(95, 93)
                TURN(96, 98)
                TURN(97, 99)
                TURN(98, 96)
                TURN(99, 97)
                TURN(100, 102)
                TURN(101, 103)
                TURN(102, 100)
                TURN(103, 101)
                TURN(104, 106)
                TURN(105, 107)
                TURN(106, 104)
                TURN(107, 105)
                TURN(113, 115)
                TURN(114, 116)
                TURN(115, 113)
                TURN(116, 114)
                TURN(117, 119)
                TURN(118, 120)
                TURN(119, 117)
                TURN(120, 118)
            }
        } else if (_AL == 3) {
            switch (Tile->Kind) {
                TURN(88, 91)
                TURN(89, 88)
                TURN(90, 89)
                TURN(91, 90)
                TURN(92, 95)
                TURN(93, 92)
                TURN(94, 93)
                TURN(95, 94)
                TURN(96, 99)
                TURN(97, 96)
                TURN(98, 97)
                TURN(99, 98)
                TURN(100, 103)
                TURN(101, 100)
                TURN(102, 101)
                TURN(103, 102)
                TURN(104, 107)
                TURN(105, 104)
                TURN(106, 105)
                TURN(107, 106)
                TURN(113, 116)
                TURN(114, 113)
                TURN(115, 114)
                TURN(116, 115)
                TURN(117, 120)
                TURN(118, 117)
                TURN(119, 118)
                TURN(120, 119)
            }
        } else if (_AL == 1) {
            switch (Tile->Kind) {
                TURN(88, 89)
                TURN(89, 90)
                TURN(90, 91)
                TURN(91, 88)
                TURN(92, 93)
                TURN(93, 94)
                TURN(94, 95)
                TURN(95, 92)
                TURN(96, 97)
                TURN(97, 98)
                TURN(98, 99)
                TURN(99, 96)
                TURN(100, 101)
                TURN(101, 102)
                TURN(102, 103)
                TURN(103, 100)
                TURN(104, 105)
                TURN(105, 106)
                TURN(106, 107)
                TURN(107, 104)
                TURN(113, 114)
                TURN(114, 115)
                TURN(115, 116)
                TURN(116, 113)
                TURN(117, 118)
                TURN(118, 119)
                TURN(119, 120)
                TURN(120, 117)
            }
        }
    }
    return Result;
}
#undef TURN
#undef TILE_DEFINITION
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a21f9 */
/* FRAME 14 */
void RedrawMapRect(int TileX, int TileY, int TileWidth, int TileHeight)
{
    int Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight;
    _AL = MapFacingStorage[0];
    if (_AL == 0) {
        FirstColumn = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                      (int)ViewportParityBias - TileHeight;
        LastColumn = FirstColumn + TileWidth + TileHeight - 1;
        LowerRow = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow = UNFOLDED(LowerRow + TileWidth + TileHeight - 1) - 1;
        LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
    } else if (_AL == 2) {
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                     (int)ViewportParityBias - TileHeight;
        FirstColumn = RIGHT_FIRST(_DX, 19, -, Projection + TileWidth + TileHeight - 1);
        LastColumn = 19 - Projection;
        Projection = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow = 26 - Projection;
        LowerRow = RIGHT_FIRST(_DX, 26, -, UNFOLDED(Projection + TileWidth + TileHeight - 1) - 1);
        LowerBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
    } else if (_AL == 1) {
        FirstColumn = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, +, TileY - ViewportOriginYSigned) - 1;
        LastColumn = FirstColumn + TileWidth + TileHeight - 1;
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                     (int)ViewportParityBias - TileHeight;
        UpperRow = 19 - Projection;
        LowerRow = UpperRow - TileWidth - TileHeight + 1;
        LowerBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY + TileHeight - 1);
    } else if (_AL == 3) {
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, +, TileY - ViewportOriginYSigned) - 1;
        FirstColumn = RIGHT_FIRST(_DX, 25, -, Projection + TileWidth + TileHeight - 1);
        LastColumn = 25 - Projection;
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                     (int)ViewportParityBias - TileHeight;
        LowerRow = Projection;
        UpperRow = Projection + TileWidth + TileHeight - 1;
        LowerBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY + TileHeight - 1);
    }
    if (IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight))
        RedrawMapColumnRange(FirstColumn, LastColumn);
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a245b */
/* FRAME 16 */
uint8_t IsMapTileVisible(int TileX, int TileY)
{
    uint8_t Result;
    int Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight;
    _AL = MapFacingStorage[0];
    if (_AL == 0) {
        FirstColumn = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                      (int)ViewportParityBias - 1;
        LastColumn = FirstColumn + 1;
        LowerRow = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow = LowerRow;
        LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
    } else if (_AL == 2) {
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                     (int)ViewportParityBias - 1;
        FirstColumn = RIGHT_FIRST(_DX, 19, -, Projection + 1);
        LastColumn = 19 - Projection;
        Projection = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow = 26 - Projection;
        LowerRow = 26 - Projection;
        LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
    } else if (_AL == 1) {
        FirstColumn = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, +, TileY - ViewportOriginYSigned) - 1;
        LastColumn = FirstColumn + 1;
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                     (int)ViewportParityBias - 1;
        UpperRow = 19 - Projection;
        LowerRow = UpperRow - 1;
        LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
    } else if (_AL == 3) {
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, +, TileY - ViewportOriginYSigned) - 1;
        FirstColumn = RIGHT_FIRST(_DX, 25, -, Projection + 1);
        LastColumn = 25 - Projection;
        Projection = RIGHT_FIRST(_DX, TileX - ViewportOriginXSigned, -, TileY - ViewportOriginYSigned) +
                     (int)ViewportParityBias - 1;
        LowerRow = Projection;
        UpperRow = Projection + 1;
        LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
    }
    if (IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight))
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif
#pragma option -O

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
