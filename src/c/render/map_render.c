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
/* ADDRESS: MAIN 0x000a0144 */
#define VISIBLE_COLUMNS 21
#define COLUMN_PIXELS 32
#define ROW_PIXELS 16
#define BLT_MAP(ToX, ToY, Width, Height, FromX, FromY)                                                                 \
    BitBlt(MainMapCanvasHandle, ToX, ToY, Width, Height, MainMapCanvasHandle, FromX, FromY, SRCCOPY)
#define SHORTENED(Size, Pixels) RIGHT_FIRST(_DX, Size, -, (_AX = (Pixels)))
/* One facing's step along a map axis: the part of the picture that stays is moved, the uncovered edge is redrawn.
   Steps shifts the map toward the origin; a NEGATIVE one counts the other way. */
#define SHIFT_LEFT(Steps, FirstColumn)                                                                                 \
    BLT_MAP(0, 0, SHORTENED(MapImageWidth, Steps *COLUMN_PIXELS), MapImageHeight, Steps *COLUMN_PIXELS, 0);            \
    RedrawMapColumnRange(FirstColumn, VISIBLE_COLUMNS - 1)
#define SHIFT_LEFT_NEGATIVE(Steps, FirstColumn)                                                                        \
    BLT_MAP(0, 0, Steps *COLUMN_PIXELS + MapImageWidth, MapImageHeight, Steps * -COLUMN_PIXELS, 0);                    \
    RedrawMapColumnRange(FirstColumn, VISIBLE_COLUMNS - 1)
#define SHIFT_RIGHT(Steps)                                                                                             \
    BLT_MAP(Steps *COLUMN_PIXELS, 0, SHORTENED(MapImageWidth, Steps *COLUMN_PIXELS), MapImageHeight, 0, 0);            \
    RedrawMapColumnRange(0, Steps - 1)
#define SHIFT_RIGHT_NEGATIVE(Steps)                                                                                    \
    BLT_MAP(Steps * -COLUMN_PIXELS, 0, Steps * COLUMN_PIXELS + MapImageWidth, MapImageHeight, 0, 0);                   \
    RedrawMapColumnRange(0, -Steps - 1)
#define SHIFT_UP(Steps)                                                                                                \
    BLT_MAP(0, 0, MapImageWidth, SHORTENED(MapImageHeight, Steps *ROW_PIXELS), 0, Steps *ROW_PIXELS);                  \
    RedrawBottomMapRows(Steps + 1)
#define SHIFT_UP_NEGATIVE(Steps)                                                                                       \
    BLT_MAP(0, 0, MapImageWidth, Steps *ROW_PIXELS + MapImageHeight, 0, Steps * -ROW_PIXELS);                          \
    RedrawBottomMapRows(UNFOLDED(-Steps) + 1)
#define SHIFT_DOWN(Steps)                                                                                              \
    BLT_MAP(0, Steps *ROW_PIXELS, MapImageWidth, SHORTENED(MapImageHeight, Steps *ROW_PIXELS), 0, 0);                  \
    RedrawTopMapRows(Steps)
#define SHIFT_DOWN_NEGATIVE(Steps)                                                                                     \
    BLT_MAP(0, Steps * -ROW_PIXELS, MapImageWidth, Steps * ROW_PIXELS + MapImageHeight, 0, 0);                         \
    RedrawTopMapRows(-Steps)
#define ONLY(Along, Across, Limit) (Across == 0 && Along != 0 && INT_ABS(Along) < Limit)
#define GET_MAP_CANVAS() MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->Hauptbild))
void ScrollMapView(int X, int Y)
{
    if (MapOrientationSetFlag != 0) {
        MapOrientationSetFlag = 0;
        RenderFullMapView();
        ARM_ENDS();
    } else {
        _AL = MapFacing;
        if (_AL == 0) {
            if (ONLY(X, Y, 18)) {
                GET_MAP_CANVAS();
                if (X > 0) {
                    SHIFT_LEFT(X, UNFOLDED(VISIBLE_COLUMNS - X) - 2);
                    ARM_ENDS();
                } else {
                    SHIFT_RIGHT_NEGATIVE(X);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else if (ONLY(Y, X, 23)) {
                GET_MAP_CANVAS();
                if (Y > 0) {
                    SHIFT_UP(Y);
                    ARM_ENDS();
                } else {
                    SHIFT_DOWN_NEGATIVE(Y);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else {
                RenderFullMapView();
                ARM_ENDS();
            }
            ARM_ENDS();
        } else if (_AL == 1) {
            if (ONLY(Y, X, 23)) {
                GET_MAP_CANVAS();
                if (Y > 0) {
                    SHIFT_LEFT(Y, UNFOLDED(VISIBLE_COLUMNS - Y) - 2);
                    ARM_ENDS();
                } else {
                    SHIFT_RIGHT_NEGATIVE(Y);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else if (ONLY(X, Y, 18)) {
                GET_MAP_CANVAS();
                if (X < 0) {
                    SHIFT_UP_NEGATIVE(X);
                    ARM_ENDS();
                } else {
                    SHIFT_DOWN(X);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else {
                RenderFullMapView();
                ARM_ENDS();
            }
            ARM_ENDS();
        } else if (_AL == 2) {
            if (ONLY(X, Y, 18)) {
                GET_MAP_CANVAS();
                if (X < 0) {
                    SHIFT_LEFT_NEGATIVE(X, UNFOLDED(X + VISIBLE_COLUMNS) - 2);
                    ARM_ENDS();
                } else {
                    SHIFT_RIGHT(X);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else if (ONLY(Y, X, 23)) {
                GET_MAP_CANVAS();
                if (Y < 0) {
                    SHIFT_UP_NEGATIVE(Y);
                    ARM_ENDS();
                } else {
                    SHIFT_DOWN(Y);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else {
                RenderFullMapView();
                ARM_ENDS();
            }
            ARM_ENDS();
        } else if (_AL == 3) {
            if (ONLY(Y, X, 23)) {
                GET_MAP_CANVAS();
                if (Y < 0) {
                    SHIFT_LEFT_NEGATIVE(Y, UNFOLDED(Y + VISIBLE_COLUMNS) - 2);
                    ARM_ENDS();
                } else {
                    SHIFT_RIGHT(Y);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else if (ONLY(X, Y, 18)) {
                GET_MAP_CANVAS();
                if (X > 0) {
                    RenderFullMapView();
                    ARM_ENDS();
                } else {
                    SHIFT_DOWN_NEGATIVE(X);
                    ARM_ENDS();
                }
                ARM_ENDS();
            } else {
                RenderFullMapView();
                ARM_ENDS();
            }
        }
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0e68 */
#define OFF_MAP_SPRITE 54 /* GraphicSprites */
#define ON_THE_MAP(X, Y) (X >= 0 && Y >= 0 && X <= LAST_MAP_TILE && Y <= LAST_MAP_TILE)
#define TILE TileRenderDefinitionsPtr[RenderStructureKind]
#define OBJECT_SPRITE BuildingSpritePositions[SpriteDescriptorIndex]
/* the owner's or rating's mark for the object's overlay kind, from 1: Marks[Kind - 1][Index - First] */
#ifdef __BORLANDC__
#define MARK(Marks, Index, First)                                                                                      \
    ((TBuildingSpritePosition *)(_DX = (Index) * sizeof(TBuildingSpritePosition),                                      \
                                 (uint8_t *)Marks[OBJECT_SPRITE.OverlayIndex] +                                        \
                                     _DX))[-(int)(sizeof(Marks[0]) / sizeof(Marks[0][0])) - First]
#else
#define MARK(Marks, Index, First) Marks[OBJECT_SPRITE.OverlayIndex - 1][(Index) - First]
#endif
#define OWNER_MARK MARK(OwnerMarkRects, L.Color, 1)
#define RATING_MARK MARK(RatingMarkRects, L.RatingBand, 0)
/* how many of an image's rows are above the lower edge */
#define ROWS_LEFT (RenderLimitY - RenderDestinationY)
#define SLOPE_HEIGHT TerrainSlopeHeights[RenderSlopeKind]
#define STEP_TO_NEXT_ROW()                                                                                             \
    RenderScreenY = RenderScreenY + ROW_PIXELS;                                                                        \
    RenderWorldX = FAR_CELL(int, RowStepsX, MapFacing, RenderRowParity, _DX) + RenderWorldX;                           \
    RenderWorldY = FAR_CELL(int, RowStepsY, MapFacing, RenderRowParity, _DX) + RenderWorldY;                           \
    RenderRowParity = 1 - RenderRowParity
/* half a tile of terrain, from column FromX of the bitmap or, for the right half, 32 columns on */
#define BLT_TERRAIN(Rows, Sheet, FromX, FromY, Operation)                                                              \
    BitBlt(MainMapCanvasHandle, RenderScreenX, RenderDestinationY, HalfTileWidths[RenderRowParity], Rows, Sheet,       \
           FromX, FromY, Operation)
#define RIGHT_HALF_OF(FromX) RIGHT_FIRST(_DX, FromX, +, RenderRowParity << 5)
#define DRAW_TERRAIN(Sprite, Rows)                                                                                     \
    if (RenderGroundMaskPending != 0) {                                                                                \
        BLT_TERRAIN(Rows, GroundAtlasDC, RIGHT_HALF_OF(Sprite.MaskX), Sprite.MaskY, SRCAND);                           \
        RenderGroundMaskPending = 0;                                                                                   \
    }                                                                                                                  \
    BLT_TERRAIN(Rows, GroundAtlasDC, RIGHT_HALF_OF(Sprite.SourceX), Sprite.SourceY, SRCPAINT);                         \
    RenderedTilePainted = 1;                                                                                           \
    ARM_ENDS()
#define DRAW_ROAD(Sprite)                                                                                              \
    RenderDestinationY =                                                                                               \
        RIGHT_FIRST(_CX, RIGHT_FIRST(_DX, RenderScreenY, -, RenderTerrainElevation * 9), -, SLOPE_HEIGHT);             \
    if (RenderDestinationY <= RenderLimitY) {                                                                          \
        DRAW_TERRAIN(Sprite, MinInt32(ROWS_LEFT, Sprite.Height));                                                      \
    }
/* the part of an object's image that lies in this column */
#define CUT_OBJECT(Sprite)                                                                                             \
    RenderHalfWidth = Sprite.ShiftX;                                                                                   \
    RenderSpanWidth = WORD_RIGHT_FIRST(_CX, WORD_RIGHT_FIRST(_DX, 1, -, RenderRowParity << 1), *,                      \
                                       WORD_RIGHT_FIRST(_DX, 32 - RenderHalfWidth, -, Sprite.Width * RenderRowParity))
#define BLT_OBJECT(Rows, Sheet, FromX, FromY, Operation)                                                               \
    BitBlt(MainMapCanvasHandle, (1 - RenderRowParity) * RenderHalfWidth + RenderScreenX, RenderDestinationY,           \
           RenderSpanWidth, Rows, Sheet, FromX, FromY, Operation)
#define OBJECT_COLUMN(Register, FromX) WORD_RIGHT_FIRST(Register, FromX, +, (32 - RenderHalfWidth) * RenderRowParity)
#define DRAW_OBJECT(Rows, Operation)                                                                                   \
    BLT_OBJECT(Rows, BitmapCanvasDCs[RenderedObjectSheet], OBJECT_COLUMN(_DX, OBJECT_SPRITE.AndX), OBJECT_SPRITE.AndY, \
               SRCAND);                                                                                                \
    BLT_OBJECT(Rows, BitmapCanvasDCs[RenderedObjectSheet], OBJECT_COLUMN(_DX, OBJECT_SPRITE.XorX), OBJECT_SPRITE.XorY, \
               Operation)
#define DRAW_MARK(Mark)                                                                                                \
    ElevationPixelOffset = RIGHT_FIRST(_DX, RenderObjectElevation * 9, +, Mark.Lift);                                  \
    CUT_OBJECT(Mark);                                                                                                  \
    RenderedTileImageHeightStorage = Mark.Height;                                                                      \
    RenderDestinationY = RenderScreenY - ElevationPixelOffset;                                                         \
    if (RenderDestinationY <= RenderLimitY) {                                                                          \
        BLT_OBJECT(MinInt32(ROWS_LEFT, (int)RenderedTileImageHeightStorage), GroundAtlasDC,                            \
                   OBJECT_COLUMN(_CX, Mark.AndX), Mark.AndY, SRCAND);                                                  \
        BLT_OBJECT(MinInt32(ROWS_LEFT, (int)RenderedTileImageHeightStorage), GroundAtlasDC,                            \
                   OBJECT_COLUMN(_CX, Mark.XorX), Mark.XorY, SRCPAINT);                                                \
        RenderedTilePainted = 1;                                                                                       \
        ARM_ENDS();                                                                                                    \
    }
/* a structure in the storm surge: only palms stand */
#define FLOOD_STRUCTURE()                                                                                              \
    if (RenderStructureKind != PALM_TREE_TILE_KIND) {                                                                  \
        RenderTileVariant = 0;                                                                                         \
        RenderStructureKind = 255;                                                                                     \
        ARM_ENDS();                                                                                                    \
    } else                                                                                                             \
        RenderTileVariant = (_CX = TILE.FramePeriod, RenderTileVariant) % (int)_CX
/* Draws the picture's columns First to Last, half a tile wide each, from the back; a Shift above 0 draws only the
   lowest rows, one below 0 only the -Shift uppermost. */
/* FRAME 12 */
/* ADD NEGATIVE 16 */
void NEAR RenderMapColumns(int First, int Last, int Shift)
{
    struct {
        int LastColumn;
        uint8_t HasObject, AllowGround;
        int GroundIndex, ObjectIndex;
        uint8_t RatingBand, Color;
        int StartRow;
    } L;
    ActorFrameEnabled = 0;
    CacheBitmapCanvasHandles();
    GET_MAP_CANVAS();
    if (Shift < 0) {
        RenderLimitY = -Shift << 4;
        ARM_ENDS();
    } else
        RenderLimitY = MapImageHeight;
    if (Shift > 0)
        L.StartRow = 26 - Shift;
    else
        L.StartRow = 0;
    RenderScreenX = First << 5;
    RenderColumnParity = (UNFOLDED(First % 2) + (int)ViewportParityBias) % 2;
    if (Shift < 0) {
        BitBlt(MainMapCanvasHandle, RenderScreenX, 0, (Last + 1 - First) << 5, -Shift << 4, MainMapCanvasHandle, 0, 0,
               BLACKNESS);
        ARM_ENDS();
    } else if (Shift > 0) {
        BitBlt(MainMapCanvasHandle, RenderScreenX, L.StartRow << 4, (Last + 1 - First) << 5,
               RIGHT_FIRST(_DX, MapImageHeight, -, L.StartRow << 4), MainMapCanvasHandle, 0, 0, BLACKNESS);
        ARM_ENDS();
    } else
        BitBlt(MainMapCanvasHandle, RenderScreenX, 0, (Last + 1 - First) << 5, MapImageHeight, MainMapCanvasHandle, 0,
               0, BLACKNESS);
    L.LastColumn = Last;
    _AX = First;
    if ((int)_AX <= L.LastColumn)
        for (RenderColumnIndex = _AX;; RenderColumnIndex++) {
            RenderScreenY = (L.StartRow << 4) - ROW_PIXELS;
            RenderWorldX =
                RIGHT_FIRST(_SI,
                            FAR_CELL3(int, ColumnOffsetsX, MapFacing, RenderColumnParity, RenderColumnIndex) +
                                ViewportOriginXSigned,
                            +, FAR_CELL3(int, RowOffsetsX, MapFacing, RenderColumnParity, L.StartRow));
            RenderWorldY =
                RIGHT_FIRST(_SI,
                            FAR_CELL3(int, ColumnOffsetsY, MapFacing, RenderColumnParity, RenderColumnIndex) +
                                ViewportOriginYSigned,
                            +, FAR_CELL3(int, RowOffsetsY, MapFacing, RenderColumnParity, L.StartRow));
            RenderRowParity = (1 - RenderColumnParity + L.StartRow) % 2;
            RenderGroundMaskPending = 0;
            for (;;) {
                RenderedTilePainted = 0;
                if (ON_THE_MAP(RenderWorldX, RenderWorldY)) {
                    RenderTerrainElevation = GetViewCornerHeight(RenderWorldX, RenderWorldY);
                    RenderSlopeKind = FAR_CELL(uint8_t, SlopeRotationTablePtr, MapFacing,
                                               MAP_CELL(TerrainSlopeKindMap, RenderWorldX, RenderWorldY), _DX);
                    RenderGroundKind = MAP_CELL(TerrainBaseKindMap, RenderWorldX, RenderWorldY);
                    RenderStructureKind = MAP_CELL(StructureTileKindMap, RenderWorldX, RenderWorldY);
                    RenderTileVariant = MAP_CELL(TileVisualVariantMap, RenderWorldX, RenderWorldY);
                    if (StormSurgeActive != 0) {
                        _AL = GetMinCellHeight(RenderWorldX, RenderWorldY);
                        if (_AL == 0) {
                            if (RenderGroundKind >= FIRST_RIVER_BRIDGE_TERRAIN)
                                RenderGroundKind = WATER_TERRAIN;
                            RenderTerrainElevation = 1;
                            _AL = RenderSlopeKind;
                            if (_AL == 8 || _AL == 9 || _AL == 11)
                                RenderSlopeKind = (_AX = RenderSlopeKind, _AX -= 4);
                            else if (_AL == 10) {
                                RenderSlopeKind = 6;
                                RenderTerrainElevation++;
                            } else
                                RenderSlopeKind = FLAT_SLOPE;
                            FLOOD_STRUCTURE();
                            ARM_ENDS();
                        } else if (_AL == 1) {
                            _AL = RenderGroundKind;
                            if (_AL == 71)
                                RenderGroundKind = 83;
                            else if (_AL == 74)
                                RenderGroundKind = 84;
                            else if (_AL == 77)
                                RenderGroundKind = 85;
                            else if (_AL == 80)
                                RenderGroundKind = 86;
                            else
                                RenderGroundKind = WATER_TERRAIN;
                            FLOOD_STRUCTURE();
                        }
                    }
                    if (RenderStructureKind == 255) {
                        L.AllowGround = 1;
                        L.HasObject = 0;
                    } else {
                        L.HasObject = 1;
                        L.ObjectIndex =
                            RIGHT_FIRST(_DX, TILE.FirstObjectIndex, +,
                                        INT_REMAINDER(TILE.FramePeriod,
                                                      RotateTileKindAndFrame((TTileKindView *)&RenderStructureKind,
                                                                             RenderTileVariant)));
                        if (BuildingSpritePositions[L.ObjectIndex].GroundFlag == 1)
                            L.AllowGround = 1;
                        else
                            L.AllowGround = 0;
                    }
                    if (L.AllowGround != 0) {
                        if (RenderGroundKind >= FIRST_ROAD_TERRAIN) {
                            if (RenderGroundKind < FIRST_RIVER_BRIDGE_TERRAIN) {
                                SpriteDescriptorIndex =
                                    FAR_CELL(uint8_t, RoadRotationRows, MapFacing,
                                             WORD_SUM(0, RenderGroundKind - FIRST_ROAD_TERRAIN), _DX);
                                DRAW_ROAD(RoadSprites[SpriteDescriptorIndex]);
                                ARM_ENDS();
                            } else if (RenderGroundKind <= LAST_RIVER_TERRAIN) {
                                SpriteDescriptorIndex = FAR_CELL(uint8_t, RiverRotationRows, MapFacing,
                                                                 RenderGroundKind - FIRST_RIVER_BRIDGE_TERRAIN, _DX);
                                DRAW_ROAD(RiverSprites[SpriteDescriptorIndex]);
                            }
                            ARM_ENDS();
                        } else {
                            L.GroundIndex =
                                RIGHT_FIRST(_DX, TerrainSlopeTableOffsets[RenderGroundKind], +, RenderSlopeKind);
                            if (RenderStructureKind == 255) {
                                SpriteDescriptorIndex =
                                    RIGHT_FIRST(_DX, GroundFrames[L.GroundIndex].FirstSprite, +, RenderTileVariant);
                                ARM_ENDS();
                            } else
                                SpriteDescriptorIndex =
                                    RIGHT_FIRST(_DX, GroundFrames[L.GroundIndex].FirstSprite, +,
                                                (_CX = TILE.FramePeriod, RenderTileVariant) / (int)_CX);
                            ElevationPixelOffset = RIGHT_FIRST(_DX, RenderTerrainElevation * 9, +, SLOPE_HEIGHT);
                            RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                            if (RenderDestinationY <= RenderLimitY) {
                                DRAW_TERRAIN(GroundSprites[SpriteDescriptorIndex],
                                             MinInt32(GroundSprites[SpriteDescriptorIndex].Height, ROWS_LEFT));
                            }
                        }
                    }
                    if (L.HasObject != 0) {
                        RenderObjectElevation = GetMaxCellHeight(RenderWorldX, RenderWorldY);
                        if (RenderSlopeKind != FLAT_SLOPE && BuildingSpritePositions[L.ObjectIndex].Behind == 1) {
                            ElevationPixelOffset = RenderObjectElevation * 9 + CoverSlope.Lift;
                            if (RenderTerrainElevation == RenderObjectElevation) {
                                RenderedTileImageHeightStorage = CoverSlope.Height - 9;
                                ARM_ENDS();
                            } else
                                RenderedTileImageHeightStorage = CoverSlope.Height;
                            RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                            if (RenderDestinationY <= RenderLimitY) {
                                BLT_TERRAIN(MinInt32(ROWS_LEFT, (int)RenderedTileImageHeightStorage), HouseAtlasDC,
                                            (RenderRowParity << 5) + CoverSlope.MaskX, CoverSlope.MaskY, SRCAND);
                                BLT_TERRAIN(MinInt32(ROWS_LEFT, (int)RenderedTileImageHeightStorage), HouseAtlasDC,
                                            (RenderRowParity << 5) + CoverSlope.SourceX, CoverSlope.SourceY, SRCPAINT);
                                RenderGroundMaskPending = 1;
                                RenderedTilePainted = 1;
                            }
                        }
                        RenderedObjectSheet = TILE.ObjectSheetIndex;
                        SpriteDescriptorIndex = L.ObjectIndex;
                        ElevationPixelOffset = RIGHT_FIRST(_DX, RenderObjectElevation * 9, +, OBJECT_SPRITE.Lift);
                        CUT_OBJECT(OBJECT_SPRITE);
                        RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                        if (RenderDestinationY <= RenderLimitY) {
                            DRAW_OBJECT(MinInt32(ROWS_LEFT, OBJECT_SPRITE.Height), SRCINVERT);
                            RenderedTilePainted = 1;
                        }
                        if (OBJECT_SPRITE.OverlayIndex >= 1) {
                            if (MapOverlayFlags[0] != 0) {
                                L.Color = OwnerPaletteIndices[MAP_CELL(TileOwnerIdMap, RenderWorldX, RenderWorldY)];
                                DRAW_MARK(OWNER_MARK);
                                ARM_ENDS();
                            } else if (MapOverlayFlags[1] != 0) {
                                L.RatingBand = MinInt32(10, MAP_CELL(TileRatingMap, RenderWorldX, RenderWorldY) / 10);
                                DRAW_MARK(RATING_MARK);
                            }
                        }
                    }
                    ARM_ENDS();
                } else {
                    RenderDestinationY = RenderScreenY;
                    if (StormSurgeActive != 0)
                        RenderDestinationY = RenderDestinationY - 9;
                    if (RenderDestinationY <= RenderLimitY) {
                        BLT_TERRAIN(MinInt32(ROWS_LEFT, 32), GroundAtlasDC,
                                    (RenderRowParity << 5) + GraphicSprites[OFF_MAP_SPRITE].SourceX,
                                    GraphicSprites[OFF_MAP_SPRITE].SourceY, SRCPAINT);
                        RenderedTilePainted = 1;
                    }
                }
                STEP_TO_NEXT_ROW();
                if (RenderedTilePainted == 0)
                    break;
            }
            /* below the picture: only objects are high enough to show */
            for (RenderExtraRowIndex = 1;; RenderExtraRowIndex++) {
                if (ON_THE_MAP(RenderWorldX, RenderWorldY)) {
                    RenderTerrainElevation = MAP_CELL(TerrainHeightMap, RenderWorldX, RenderWorldY);
                    RenderStructureKind = MAP_CELL(StructureTileKindMap, RenderWorldX, RenderWorldY);
                    RenderTileVariant = MAP_CELL(TileVisualVariantMap, RenderWorldX, RenderWorldY);
                    if (RenderStructureKind != 255) {
                        RenderObjectElevation = GetMaxCellHeight(RenderWorldX, RenderWorldY);
                        SpriteDescriptorIndex =
                            RIGHT_FIRST(_DX, TILE.FirstObjectIndex, +,
                                        INT_REMAINDER(TILE.FramePeriod,
                                                      RotateTileKindAndFrame((TTileKindView *)&RenderStructureKind,
                                                                             RenderTileVariant)));
                        ElevationPixelOffset = RIGHT_FIRST(_DX, RenderObjectElevation * 9, +, OBJECT_SPRITE.Lift);
                        RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                        if (RenderDestinationY <= RenderLimitY) {
                            CUT_OBJECT(OBJECT_SPRITE);
                            RenderedObjectSheet = TILE.ObjectSheetIndex;
                            DRAW_OBJECT(ROWS_LEFT, SRCPAINT);
                        }
                    }
                }
                STEP_TO_NEXT_ROW();
                if (RenderExtraRowIndex == 15)
                    break;
            }
            RenderScreenX = RenderScreenX + COLUMN_PIXELS;
            RenderColumnParity = 1 - RenderColumnParity;
            if (RenderColumnIndex == L.LastColumn)
                break;
        }
    ActorFrameEnabled = 1;
}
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
/* ADDRESS: MAIN 0x000a271b */
#define READ_CELL(Variable, Type, Register, Cell)                                                                      \
    L.Variable = (Type)ReadInteger(L.DataFile);                                                                        \
    ReadEnd(L.DataFile);                                                                                               \
    Register = L.Variable;                                                                                             \
    Cell = Register
/* a word of a rating's mark rectangles: ratings from 1, owners from First */
#define MARK_WORD(Table, First)                                                                                        \
    (&FAR_CELL3(int, Table, L.TableRow, L.EntryIndex, L.WordIndex))[-(int)(sizeof((Table)[0]) / 2 + (First) * 12)]
/* FRAME 524 */
void LoadRenderTablesFromFile(void)
{
    struct {
        uint8_t Temp[256];
        int IntegerValue;
        uint8_t UnusedByte, ByteValue;
        TText DataFile;
        uint8_t UnusedByte2;
        int8_t WordIndex;
        int EntryIndex, TableRow;
        uint8_t UnusedByte3;
        int8_t Rotation;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x270E)), L.Temp)); /* darstell.dat */
    ResetText(L.DataFile);
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            READ_CELL(ByteValue, uint8_t, _CL, FAR_CELL(uint8_t, SlopeRotationTablePtr, L.Rotation, L.TableRow, _DX));
            if (L.TableRow == 18)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            READ_CELL(ByteValue, uint8_t, _CL, FAR_CELL(uint8_t, RiverRotationRows, L.Rotation, L.TableRow, _DX));
            if (L.TableRow == 39)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            READ_CELL(ByteValue, uint8_t, _CL, FAR_CELL(uint8_t, RoadRotationRows, L.Rotation, L.TableRow, _DX));
            if (L.TableRow == 44)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            READ_CELL(IntegerValue, int, _CX, FAR_CELL(int, RowStepsX, L.Rotation, L.TableRow, _DX));
            if (L.TableRow == 1)
                break;
        }
        if (L.Rotation == 3)
            break;
    }
    ReadLnEnd(L.DataFile);
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            READ_CELL(IntegerValue, int, _CX, FAR_CELL(int, RowStepsY, L.Rotation, L.TableRow, _DX));
            if (L.TableRow == 1)
                break;
        }
        if (L.Rotation == 3)
            break;
    }
    ReadLnEnd(L.DataFile);
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            for (L.EntryIndex = 0;; L.EntryIndex++) {
                READ_CELL(IntegerValue, int, _SI, FAR_CELL3(int, ColumnOffsetsX, L.Rotation, L.TableRow, L.EntryIndex));
                if (L.EntryIndex == LAST_VIEWPORT_COLUMN)
                    break;
            }
            ReadLnEnd(L.DataFile);
            if (L.TableRow == 1)
                break;
        }
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            for (L.EntryIndex = 0;; L.EntryIndex++) {
                READ_CELL(IntegerValue, int, _SI, FAR_CELL3(int, RowOffsetsX, L.Rotation, L.TableRow, L.EntryIndex));
                if (L.EntryIndex == 26)
                    break;
            }
            ReadLnEnd(L.DataFile);
            if (L.TableRow == 1)
                break;
        }
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            for (L.EntryIndex = 0;; L.EntryIndex++) {
                READ_CELL(IntegerValue, int, _SI, FAR_CELL3(int, ColumnOffsetsY, L.Rotation, L.TableRow, L.EntryIndex));
                if (L.EntryIndex == LAST_VIEWPORT_COLUMN)
                    break;
            }
            ReadLnEnd(L.DataFile);
            if (L.TableRow == 1)
                break;
        }
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.Rotation = 0;; L.Rotation++) {
        for (L.TableRow = 0;; L.TableRow++) {
            for (L.EntryIndex = 0;; L.EntryIndex++) {
                READ_CELL(IntegerValue, int, _SI, FAR_CELL3(int, RowOffsetsY, L.Rotation, L.TableRow, L.EntryIndex));
                if (L.EntryIndex == 26)
                    break;
            }
            ReadLnEnd(L.DataFile);
            if (L.TableRow == 1)
                break;
        }
        if (L.Rotation == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.TableRow = 1;; L.TableRow++) {
        for (L.EntryIndex = 0;; L.EntryIndex++) {
            for (L.WordIndex = 0;; L.WordIndex++) {
                READ_CELL(IntegerValue, int, _SI, MARK_WORD(RatingMarkRectWords, 0));
                if (L.WordIndex == 11)
                    break;
            }
            ReadLnEnd(L.DataFile);
            if (L.EntryIndex == 10)
                break;
        }
        if (L.TableRow == 3)
            break;
    }
    SKIP_LINE_OR_HALT(L.DataFile);
    for (L.TableRow = 1;; L.TableRow++) {
        for (L.EntryIndex = 1;; L.EntryIndex++) {
            for (L.WordIndex = 0;; L.WordIndex++) {
                READ_CELL(IntegerValue, int, _SI, MARK_WORD(OwnerMarkRectWords, 1));
                if (L.WordIndex == 11)
                    break;
            }
            ReadLnEnd(L.DataFile);
            if (L.EntryIndex == 8)
                break;
        }
        if (L.TableRow == 3)
            break;
    }
    CloseText(L.DataFile);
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
    FreeMem(*(TObject *)&RenderRatingMarkRectsPtr, 0x318);
    FreeMem(*(TObject *)&RenderOwnerMarkRectsPtr, 0x240);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a2eaa */
/* the save file's renderer block: Transfer is BlockWrite or BlockRead */
#define TARGET_OF(Pointer) (*(void *NEAR *)&(Pointer))
#define TRANSFER_RENDER_STATE(Transfer)                                                                                \
    Transfer(StateFile, SlopeRotationTablePtr, 76, 0);                                                                 \
    Transfer(StateFile, TARGET_OF(RotatedRiverTilesPtr), 160, 0);                                                      \
    Transfer(StateFile, TARGET_OF(RotatedRoadTilesPtr), 180, 0);                                                       \
    Transfer(StateFile, TARGET_OF(RowStepXTablePtr), 16, 0);                                                           \
    Transfer(StateFile, TARGET_OF(RowStepYTablePtr), 16, 0);                                                           \
    Transfer(StateFile, TARGET_OF(ColumnTileXOffsetsPtr), 320, 0);                                                     \
    Transfer(StateFile, TARGET_OF(RowTileXOffsetsPtr), 432, 0);                                                        \
    Transfer(StateFile, TARGET_OF(ColumnTileYOffsetsPtr), 320, 0);                                                     \
    Transfer(StateFile, TARGET_OF(RowTileYOffsetsPtr), 432, 0);                                                        \
    Transfer(StateFile, &RenderSpanWidth, 2, 0);                                                                       \
    Transfer(StateFile, &RenderHalfWidth, 2, 0);                                                                       \
    Transfer(StateFile, &RenderObjectElevation, 2, 0);                                                                 \
    Transfer(StateFile, &RenderRowParity, 2, 0);                                                                       \
    Transfer(StateFile, &RenderColumnParity, 2, 0);                                                                    \
    Transfer(StateFile, &RenderExtraRowIndex, 2, 0);                                                                   \
    Transfer(StateFile, &RenderColumnIndex, 2, 0);                                                                     \
    Transfer(StateFile, &RenderScreenX, 2, 0);                                                                         \
    Transfer(StateFile, &RenderScreenY, 2, 0);                                                                         \
    Transfer(StateFile, &RenderDestinationY, 2, 0);                                                                    \
    Transfer(StateFile, &RenderLimitY, 2, 0);                                                                          \
    Transfer(StateFile, &RenderWorldX, 2, 0);                                                                          \
    Transfer(StateFile, &RenderWorldY, 2, 0);                                                                          \
    Transfer(StateFile, &RenderGroundMaskPending, 1, 0);                                                               \
    Transfer(StateFile, &RenderTerrainElevation, 1, 0);                                                                \
    Transfer(StateFile, &RenderSlopeKind, 1, 0);                                                                       \
    Transfer(StateFile, &RenderGroundKind, 1, 0);                                                                      \
    Transfer(StateFile, &RenderStructureKind, 1, 0);                                                                   \
    Transfer(StateFile, &RenderTileVariant, 1, 0);                                                                     \
    Transfer(StateFile, RenderRatingMarkRectsPtr, 792, 0);                                                             \
    Transfer(StateFile, RenderOwnerMarkRectsPtr, 576, 0)
void WriteRenderState(void *StateFile)
{
    TRANSFER_RENDER_STATE(BlockWrite);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a313a */
void ReadRenderState(void *StateFile)
{
    TRANSFER_RENDER_STATE(BlockRead);
}
#endif
