/* DARSTELL.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "render/map_render.h"
#include "ui/main_window.h"
#include "render/hd_view.h"

#ifdef HD
#define LAST_COLUMN HDLastColumn
#define MAP_HEIGHT HDMapHeight
#define NEEDS_MASK (RenderGroundMaskPending != 0 || FixTerrainMasks != 0)
#else
#define LAST_COLUMN LAST_VIEWPORT_COLUMN
#define MAP_HEIGHT MapImageHeight
#define NEEDS_MASK (RenderGroundMaskPending != 0)
#endif
#define LAST_VIEWPORT_COLUMN 19

#if defined(SPLICE) && defined(HD)
#define COLUMN ENCLOSING_VALUE(int, Enclosing, 16)
#define PARITY ENCLOSING_VALUE(int, Enclosing, 14)
/* every two columns repeat the original's parity pattern one tile farther along each axis */
int ColumnOrigin(int (*Columns)[2][20], int (*Steps)[2], uint16_t Enclosing)
{
    int Result;
    Result =
        Columns[MapFacing][PARITY][COLUMN % 2] +
        (COLUMN - COLUMN % 2 - HDColumnInset) / 2 * (Columns[MapFacing][PARITY][2] - Columns[MapFacing][PARITY][0]) -
        HDRowInset / 2 * (Steps[MapFacing][0] + Steps[MapFacing][1]);
    return Result;
}

void HDColumnOrigin(int Column, int Parity, int *X, int *Y)
{
    (void)Column; /* both read by ColumnOrigin */
    (void)Parity;
    *X = ColumnOrigin(ColumnOffsetsX, RowStepsX, ENCLOSING_FRAME) + ViewportOriginXSigned;
    *Y = ColumnOrigin(ColumnOffsetsY, RowStepsY, ENCLOSING_FRAME) + ViewportOriginYSigned;
}

/* REF ARGS 2 */ extern void LoadDoubledAtlas(uint8_t Kind, TObject Original, void *NameArg, uint16_t Enclosing);
void LoadDoubledAtlas(uint8_t Kind, TObject Original, void *NameArg, uint16_t Enclosing)
{
    uint8_t Name[256], Temp[256];
    StrParam(Name, NameArg);
    LoadMapAtlas(Kind, Original, (PStrLoad(Temp, ENCLOSING_LOCAL(Enclosing, 256)), PStrCat(Temp, Name), Temp));
}

/* the map's bitmaps at twice the size */
void LoadMapArt(void)
{
    uint8_t Directory[256], Temp[256];
    if (MapScale != 2)
        return;
    PStrStore((SysCopy(Temp, BitmapDirectory, 1, BitmapDirectory[0] - 1), PStrCat(Temp, CODE_TEXT("2\\")), Temp),
              Directory, 255);
    LoadDoubledAtlas(GROUND_ATLAS, GroundAtlasBitmap, CODE_TEXT("GFXGROUN.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(PALM_ATLAS, PalmAtlasBitmap, CODE_TEXT("GFXPALM2.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(HOUSE_1_ATLAS, BuildingAtlas1Bitmap, CODE_TEXT("GFXHAUS1.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(HOUSE_5_ATLAS, BuildingAtlas5Bitmap, CODE_TEXT("GFXHAUS5.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(HOUSE_6_ATLAS, BuildingAtlas6Bitmap, CODE_TEXT("GFXHAUS6.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(HOUSE_9_ATLAS, BuildingAtlas9Bitmap, CODE_TEXT("GFXHAUS9.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(GROUND_ANIMATION_ATLAS, GroundAnimationBitmap, CODE_TEXT("GROUNDAN.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(GROUND_ANIMATION_2_ATLAS, GroundAnimation2Bitmap, CODE_TEXT("GRANIM2.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(AUTO_ATLAS, AutoBitmap, CODE_TEXT("AUTO.BMP"), ENCLOSING_FRAME);
    LoadDoubledAtlas(FLIGHT_ATLAS, AircraftAtlasBitmap, CODE_TEXT("GFXFLUG.BMP"), ENCLOSING_FRAME);
}

void RefreshMapAtlasHandles(void)
{
    if (MapScale != 2)
        return;
    BindMapAtlasHandle(GROUND_ATLAS, GroundAtlasDC);
    BindMapAtlasHandle(PALM_ATLAS, PalmAtlasDC);
    BindMapAtlasHandle(HOUSE_1_ATLAS, HouseAtlasDC);
    BindMapAtlasHandle(HOUSE_5_ATLAS, Building5Canvas);
    BindMapAtlasHandle(HOUSE_6_ATLAS, Building6Canvas);
    BindMapAtlasHandle(HOUSE_9_ATLAS, Building9Canvas);
    BindMapAtlasHandle(GROUND_ANIMATION_ATLAS, GroundAnimationCanvas);
    BindMapAtlasHandle(GROUND_ANIMATION_2_ATLAS, GroundAnimation2Canvas);
    BindMapAtlasHandle(AUTO_ATLAS, AutoCanvas);
    BindMapAtlasHandle(FLIGHT_ATLAS, FlightCanvas);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0002 */
void DrawActiveModeButton(int8_t ButtonIndex)
{
    ModeButtonCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(ButtonBitmap));
    MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->ButtonImage));
    BitBlt(MainMapCanvasHandle, ModeBarBounds[ButtonIndex][0], 0, 25, 25, ModeButtonCanvasHandle,
           ModeBarBounds[ButtonIndex][0], 0, SRCCOPY);
}
#endif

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
    RedrawBottomMapRows(-Steps + 1)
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
#ifdef HD
    int Across, Down, Pixels;
    switch (MapFacing) {
        case 0:
            Across = X;
            Down = Y;
            break;
        case 1:
            Across = Y;
            Down = -X;
            break;
        case 2:
            Across = -X;
            Down = -Y;
            break;
        case 3:
            Across = -Y;
            Down = X;
            break;
    }
#endif
    if (MapOrientationSetFlag != 0) {
        MapOrientationSetFlag = 0;
        RenderFullMapView();
#ifdef HD
    } else if (Down != 0 || ODD(Across) || INT_ABS(Across) >= HDLastColumn)
        RenderFullMapView();
    else if (Across != 0) {
        /* an even number of columns keeps their alternating origins and the backing bitmap without actors */
        GET_MAP_CANVAS();
        Pixels = INT_ABS(Across) * COLUMN_PIXELS;
        if (Across > 0) {
            MapSurfaceBlt(MainMapCanvasHandle, 0, 0, HDMapWidth - Pixels, HDMapHeight, MainMapCanvasHandle, Pixels, 0,
                          SRCCOPY);
            RedrawMapColumnRange(HDLastColumn - Across - HDColumnInset, HDLastColumn - HDColumnInset);
        } else {
            MapSurfaceBlt(MainMapCanvasHandle, Pixels, 0, HDMapWidth - Pixels, HDMapHeight, MainMapCanvasHandle, 0, 0,
                          SRCCOPY);
            RedrawMapColumnRange(-HDColumnInset, -Across - 1 - HDColumnInset);
        }
    }
}
#else
    } else {
        switch (MapFacing) {
            case 0:
                if (ONLY(X, Y, 18)) {
                    GET_MAP_CANVAS();
                    if (X > 0) {
                        SHIFT_LEFT(X, VISIBLE_COLUMNS - X - 2);
                    } else {
                        SHIFT_RIGHT_NEGATIVE(X);
                    }
                } else if (ONLY(Y, X, 23)) {
                    GET_MAP_CANVAS();
                    if (Y > 0) {
                        SHIFT_UP(Y);
                    } else {
                        SHIFT_DOWN_NEGATIVE(Y);
                    }
                } else {
                    RenderFullMapView();
                }
                break;
            case 1:
                if (ONLY(Y, X, 23)) {
                    GET_MAP_CANVAS();
                    if (Y > 0) {
                        SHIFT_LEFT(Y, VISIBLE_COLUMNS - Y - 2);
                    } else {
                        SHIFT_RIGHT_NEGATIVE(Y);
                    }
                } else if (ONLY(X, Y, 18)) {
                    GET_MAP_CANVAS();
                    if (X < 0) {
                        SHIFT_UP_NEGATIVE(X);
                    } else {
                        SHIFT_DOWN(X);
                    }
                } else {
                    RenderFullMapView();
                }
                break;
            case 2:
                if (ONLY(X, Y, 18)) {
                    GET_MAP_CANVAS();
                    if (X < 0) {
                        SHIFT_LEFT_NEGATIVE(X, X + VISIBLE_COLUMNS - 2);
                    } else {
                        SHIFT_RIGHT(X);
                    }
                } else if (ONLY(Y, X, 23)) {
                    GET_MAP_CANVAS();
                    if (Y < 0) {
                        SHIFT_UP_NEGATIVE(Y);
                    } else {
                        SHIFT_DOWN(Y);
                    }
                } else {
                    RenderFullMapView();
                }
                break;
            case 3:
                if (ONLY(Y, X, 23)) {
                    GET_MAP_CANVAS();
                    if (Y < 0) {
                        SHIFT_LEFT_NEGATIVE(Y, Y + VISIBLE_COLUMNS - 2);
                    } else {
                        SHIFT_RIGHT(Y);
                    }
                } else if (ONLY(X, Y, 18)) {
                    GET_MAP_CANVAS();
                    if (X > 0)
                        RenderFullMapView();
                    else {
                        SHIFT_DOWN_NEGATIVE(X);
                    }
                } else {
                    RenderFullMapView();
                }
                break;
        }
    }
}
#endif
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a075e */
uint8_t GetViewCornerHeight(int X, int Y)
{
    uint8_t Result;
    switch (MapFacingStorage[0]) {
        case 0:
            Result = TerrainHeightMap[X][Y];
            break;
        case 1:
            if (X >= 1)
                Result = TerrainHeightMap[X - 1][Y];
            else
                Result = 0;
            break;
        case 2:
            if (X >= 1 && Y >= 1)
                Result = TerrainHeightMap[X - 1][Y - 1];
            else
                Result = 0;
            break;
        case 3:
            if (Y >= 1)
                Result = TerrainHeightMap[X][Y - 1];
            else
                Result = 0;
            break;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0811 */
#define FRAME_ROW (Frame / Width)
#define FRAME_COLUMN (Frame % Width)
uint8_t NEAR RotateTileFrameIndex(uint8_t Width, uint8_t Height, uint8_t Frame)
{ /* a footprint's frames, numbered row by row, turned with the map; Delphi evaluates right operands first */
    uint16_t RotatedFrame;
    switch (MapFacing) {
        case 0:
            RotatedFrame = Frame;
            break;
        case 1:
            RotatedFrame = FRAME_ROW + Height * (Width - 1 - FRAME_COLUMN);
            break;
        case 2:
            RotatedFrame = Width * Height - 1 - Frame;
            break;
        case 3:
            RotatedFrame = Height - 1 - FRAME_ROW + Height * FRAME_COLUMN;
            break;
    }
    return RotatedFrame;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0997 */
#define TILE_DEFINITION TileRenderDefinitionsPtr[*Kind]
#define TURN(From, To)                                                                                                 \
    case From:                                                                                                         \
        *Kind = To;                                                                                                    \
        break;
uint8_t RotateTileKindAndFrame(uint8_t *Kind, uint8_t Frame)
{ /* the frame, and for tiles that have one the kind, that show a tile turned to the map facing */
    uint8_t Result;
    switch (*Kind) {
        case 11:
            Result = FourColumnFrameRotations[MapFacing][Frame];
            break;
        case 52:
            Result = SixColumnFrameRotations[MapFacing][Frame];
            break;
        case 0:
        case 21:
        case 12:
        case 31:
        case TOURIST_TILE_KIND:
            Result = Frame;
            break;
        default:
            Result = RotateTileFrameIndex(TILE_DEFINITION.FootprintWidth, TILE_DEFINITION.FootprintHeight,
                                          Frame % TILE_DEFINITION.FramePeriod);
            switch (MapFacing) {
                case 1:
                case 3:
                    *Kind = TILE_DEFINITION.QuarterTurnKind;
                    break;
            }
            switch (MapFacing) {
                case 2:
                case 1:
                    switch (*Kind) {
                        case 40:
                            *Kind = 81;
                            break;
                        case 44:
                            *Kind = 83;
                            break;
                        case 48:
                            *Kind = 85;
                            break;
                    }
                    break;
            }
            switch (MapFacing) {
                case 2:
                case 3:
                    switch (*Kind) {
                        case 41:
                            *Kind = 82;
                            break;
                        case 45:
                            *Kind = 84;
                            break;
                        case 49:
                            *Kind = 86;
                            break;
                    }
                    break;
            }
            switch (MapFacing) {
                case 2:
                    switch (*Kind) {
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
                    break;
                case 3:
                    switch (*Kind) {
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
                    break;
                case 1:
                    switch (*Kind) {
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
                    break;
            }
            break;
    }
    return Result;
}
#undef TURN
#undef TILE_DEFINITION
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a0e68 */
#define OFF_MAP_SPRITE 54 /* GraphicSprites */
#define ON_THE_MAP(X, Y) (X >= 0 && Y >= 0 && X <= LAST_MAP_TILE && Y <= LAST_MAP_TILE)
#define TILE TileRenderDefinitionsPtr[RenderStructureKind]
#define OBJECT_SPRITE BuildingSpritePositions[SpriteDescriptorIndex]
/* the owner's or rating's mark for the object's overlay kind, from 1; colours also count from 1 */
#define OWNER_MARK (((TBuildingSpritePosition(*)[8]) & OwnerMarkRects[-1][-1])[OBJECT_SPRITE.OverlayIndex][Color])
#define RATING_MARK (RatingMarkRects[OBJECT_SPRITE.OverlayIndex - 1][RatingBand])
/* how many of an image's rows are above the lower edge */
#define ROWS_LEFT (RenderLimitY - RenderDestinationY)
#define SLOPE_HEIGHT TerrainSlopeHeights[RenderSlopeKind]
#define STEP_TO_NEXT_ROW()                                                                                             \
    RenderScreenY = RenderScreenY + ROW_PIXELS;                                                                        \
    RenderWorldX = RowStepsX[MapFacing][RenderRowParity] + RenderWorldX;                                               \
    RenderWorldY = RowStepsY[MapFacing][RenderRowParity] + RenderWorldY;                                               \
    RenderRowParity = 1 - RenderRowParity
/* half a tile of terrain, from column FromX of the bitmap or, for the right half, 32 columns on */
#define BLT_TERRAIN(Rows, Sheet, FromX, FromY, Operation)                                                              \
    SPRITE_BLT(MainMapCanvasHandle, RenderScreenX, RenderDestinationY, HalfTileWidths[RenderRowParity], Rows, Sheet,   \
               FromX, FromY, Operation)
#define RIGHT_HALF_OF(FromX) ((FromX) + (RenderRowParity << 5))
#define DRAW_TERRAIN(Sprite, Rows)                                                                                     \
    if (NEEDS_MASK) {                                                                                                  \
        BLT_TERRAIN(Rows, GroundAtlasDC, RIGHT_HALF_OF(Sprite.MaskX), Sprite.MaskY, SRCAND);                           \
        RenderGroundMaskPending = 0;                                                                                   \
    }                                                                                                                  \
    BLT_TERRAIN(Rows, GroundAtlasDC, RIGHT_HALF_OF(Sprite.SourceX), Sprite.SourceY, SRCPAINT);                         \
    RenderedTilePainted = 1
#define DRAW_ROAD(Sprite)                                                                                              \
    RenderDestinationY = RenderScreenY - RenderTerrainElevation * 9 - SLOPE_HEIGHT;                                    \
    if (RenderDestinationY <= RenderLimitY) {                                                                          \
        DRAW_TERRAIN(Sprite, MinInt32(ROWS_LEFT, Sprite.Height));                                                      \
    }
/* the part of an object's image that lies in this column */
#define CUT_OBJECT(Sprite)                                                                                             \
    RenderHalfWidth = Sprite.ShiftX;                                                                                   \
    RenderSpanWidth = (1 - (RenderRowParity << 1)) * (32 - RenderHalfWidth - Sprite.Width * RenderRowParity)
#define BLT_OBJECT(Rows, Sheet, FromX, FromY, Operation)                                                               \
    SPRITE_BLT(MainMapCanvasHandle, (1 - RenderRowParity) * RenderHalfWidth + RenderScreenX, RenderDestinationY,       \
               RenderSpanWidth, Rows, Sheet, FromX, FromY, Operation)
#define OBJECT_COLUMN(Register, FromX) WORD_RIGHT_FIRST(Register, FromX, +, (32 - RenderHalfWidth) * RenderRowParity)
#define DRAW_OBJECT(Rows, Operation)                                                                                   \
    BLT_OBJECT(Rows, BitmapCanvasDCs[RenderedObjectSheet], OBJECT_COLUMN(_DX, OBJECT_SPRITE.AndX), OBJECT_SPRITE.AndY, \
               SRCAND);                                                                                                \
    BLT_OBJECT(Rows, BitmapCanvasDCs[RenderedObjectSheet], OBJECT_COLUMN(_DX, OBJECT_SPRITE.XorX), OBJECT_SPRITE.XorY, \
               Operation)
#define DRAW_MARK(Mark)                                                                                                \
    ElevationPixelOffset = RenderObjectElevation * 9 + Mark.Lift;                                                      \
    CUT_OBJECT(Mark);                                                                                                  \
    RenderedTileImageHeightStorage = Mark.Height;                                                                      \
    RenderDestinationY = RenderScreenY - ElevationPixelOffset;                                                         \
    if (RenderDestinationY <= RenderLimitY) {                                                                          \
        BLT_OBJECT(MinInt32(ROWS_LEFT, RenderedTileImageHeightStorage), GroundAtlasDC, OBJECT_COLUMN(_CX, Mark.AndX),  \
                   Mark.AndY, SRCAND);                                                                                 \
        BLT_OBJECT(MinInt32(ROWS_LEFT, RenderedTileImageHeightStorage), GroundAtlasDC, OBJECT_COLUMN(_CX, Mark.XorX),  \
                   Mark.XorY, SRCPAINT);                                                                               \
        RenderedTilePainted = 1;                                                                                       \
    }
/* a structure in the storm surge: only palms stand */
#define FLOOD_STRUCTURE()                                                                                              \
    if (RenderStructureKind != PALM_TREE_TILE_KIND) {                                                                  \
        RenderTileVariant = 0;                                                                                         \
        RenderStructureKind = 255;                                                                                     \
    } else                                                                                                             \
        RenderTileVariant = RenderTileVariant % TILE.FramePeriod
#ifdef HD
#define EXTRA_ROWS MinInt32(ROWS_LEFT, OBJECT_SPRITE.Height)
#else
#define EXTRA_ROWS ROWS_LEFT
#endif
/* Draws the picture's columns First to Last, half a tile wide each, from the back; a Shift above 0 draws only the
   lowest rows, one below 0 only the -Shift uppermost. */
/* ADD NEGATIVE 16 */
void NEAR RenderMapColumns(int First, int Last, int Shift)
{
    int StartRow;
    uint8_t Color, RatingBand;
    int ObjectIndex, GroundIndex;
    uint8_t AllowGround, HasObject;
    int LastColumn;
    ActorFrameEnabled = 0;
    CacheBitmapCanvasHandles();
#ifdef HD
    RefreshMapAtlasHandles();
#endif
    GET_MAP_CANVAS();
    if (Shift < 0)
        RenderLimitY = -Shift << 4;
    else
        RenderLimitY = MAP_HEIGHT;
    if (Shift > 0)
        StartRow = 26 - Shift;
    else
        StartRow = 0;
    RenderScreenX = First << 5;
    RenderColumnParity = (First % 2 + ViewportParityBias) % 2;
#ifdef HD
    MapSurfaceBlt(MainMapCanvasHandle, RenderScreenX, StartRow << 4, (Last + 1 - First) << 5,
                  RenderLimitY - (StartRow << 4), MainMapCanvasHandle, 0, 0, BLACKNESS);
#else
    if (Shift < 0) {
        BitBlt(MainMapCanvasHandle, RenderScreenX, 0, (Last + 1 - First) << 5, -Shift << 4, MainMapCanvasHandle, 0, 0,
               BLACKNESS);
    } else if (Shift > 0) {
        BitBlt(MainMapCanvasHandle, RenderScreenX, StartRow << 4, (Last + 1 - First) << 5,
               MapImageHeight - (StartRow << 4), MainMapCanvasHandle, 0, 0, BLACKNESS);
    } else
        BitBlt(MainMapCanvasHandle, RenderScreenX, 0, (Last + 1 - First) << 5, MapImageHeight, MainMapCanvasHandle, 0,
               0, BLACKNESS);
#endif
    LastColumn = Last;
    for (RenderColumnIndex = First; RenderColumnIndex <= LastColumn; RenderColumnIndex++) {
        RenderScreenY = (StartRow << 4) - ROW_PIXELS;
#ifdef HD
        HDColumnOrigin(RenderColumnIndex, RenderColumnParity, &RenderWorldX, &RenderWorldY);
#else
        RenderWorldX = ColumnOffsetsX[MapFacing][RenderColumnParity][RenderColumnIndex] + ViewportOriginXSigned +
                       RowOffsetsX[MapFacing][RenderColumnParity][StartRow];
        RenderWorldY = ColumnOffsetsY[MapFacing][RenderColumnParity][RenderColumnIndex] + ViewportOriginYSigned +
                       RowOffsetsY[MapFacing][RenderColumnParity][StartRow];
#endif
        RenderRowParity = (1 - RenderColumnParity + StartRow) % 2;
        RenderGroundMaskPending = 0;
        for (;;) {
            RenderedTilePainted = 0;
            if (ON_THE_MAP(RenderWorldX, RenderWorldY)) {
                RenderTerrainElevation = GetViewCornerHeight(RenderWorldX, RenderWorldY);
                RenderSlopeKind = SlopeRotationTablePtr[MapFacing][TerrainSlopeKindMap[RenderWorldX][RenderWorldY]];
                RenderGroundKind = TerrainBaseKindMap[RenderWorldX][RenderWorldY];
                RenderStructureKind = StructureTileKindMap[RenderWorldX][RenderWorldY];
                RenderTileVariant = TileVisualVariantMap[RenderWorldX][RenderWorldY];
                if (StormSurgeActive != 0) {
                    switch (GetMinCellHeight(RenderWorldX, RenderWorldY)) {
                        case 0:
                            if (RenderGroundKind >= FIRST_RIVER_BRIDGE_TERRAIN)
                                RenderGroundKind = WATER_TERRAIN;
                            RenderTerrainElevation = 1;
                            switch (RenderSlopeKind) {
                                case 8:
                                case 9:
                                case 11:
                                    RenderSlopeKind = RenderSlopeKind - 4;
                                    break;
                                case 10:
                                    RenderSlopeKind = 6;
                                    RenderTerrainElevation++;
                                    break;
                                default:
                                    RenderSlopeKind = FLAT_SLOPE;
                                    break;
                            }
                            FLOOD_STRUCTURE();
                            break;
                        case 1:
                            switch (RenderGroundKind) {
                                case 71:
                                    RenderGroundKind = 83;
                                    break;
                                case 74:
                                    RenderGroundKind = 84;
                                    break;
                                case 77:
                                    RenderGroundKind = 85;
                                    break;
                                case 80:
                                    RenderGroundKind = 86;
                                    break;
                                default:
                                    RenderGroundKind = WATER_TERRAIN;
                                    break;
                            }
                            FLOOD_STRUCTURE();
                            break;
                    }
                }
#ifdef HD
                if (RenderGroundKind >= FIRST_BRIDGE_SPAN_TERRAIN && RenderGroundKind <= LAST_BRIDGE_SPAN_TERRAIN)
                    RenderGroundKind = WATER_TERRAIN;
#endif
                if (RenderStructureKind == 255) {
                    AllowGround = 1;
                    HasObject = 0;
                } else {
                    HasObject = 1;
                    ObjectIndex = TILE.FirstObjectIndex +
                                  RotateTileKindAndFrame(&RenderStructureKind, RenderTileVariant) % TILE.FramePeriod;
                    if (BuildingSpritePositions[ObjectIndex].GroundFlag == 1)
                        AllowGround = 1;
                    else
                        AllowGround = 0;
                }
                if (AllowGround != 0) {
                    if (RenderGroundKind >= FIRST_ROAD_TERRAIN) {
                        if (RenderGroundKind < FIRST_RIVER_BRIDGE_TERRAIN) {
                            SpriteDescriptorIndex =
                                RoadRotationRows[MapFacing][WORD_SUM(0, RenderGroundKind - FIRST_ROAD_TERRAIN)];
                            DRAW_ROAD(RoadSprites[SpriteDescriptorIndex]);
                        } else if (RenderGroundKind <= LAST_RIVER_TERRAIN) {
                            SpriteDescriptorIndex =
                                RiverRotationRows[MapFacing][RenderGroundKind - FIRST_RIVER_BRIDGE_TERRAIN];
                            DRAW_ROAD(RiverSprites[SpriteDescriptorIndex]);
                        }
                    } else {
                        GroundIndex = TerrainSlopeTableOffsets[RenderGroundKind] + RenderSlopeKind;
                        if (RenderStructureKind == 255)
                            SpriteDescriptorIndex = GroundFrames[GroundIndex].FirstSprite + RenderTileVariant;
                        else
                            SpriteDescriptorIndex =
                                GroundFrames[GroundIndex].FirstSprite + RenderTileVariant / TILE.FramePeriod;
                        ElevationPixelOffset = RenderTerrainElevation * 9 + SLOPE_HEIGHT;
                        RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                        if (RenderDestinationY <= RenderLimitY) {
                            DRAW_TERRAIN(GroundSprites[SpriteDescriptorIndex],
                                         MinInt32(GroundSprites[SpriteDescriptorIndex].Height, ROWS_LEFT));
                        }
                    }
                }
                if (HasObject != 0) {
                    RenderObjectElevation = GetMaxCellHeight(RenderWorldX, RenderWorldY);
                    if (RenderSlopeKind != FLAT_SLOPE && BuildingSpritePositions[ObjectIndex].Behind == 1) {
                        ElevationPixelOffset = RenderObjectElevation * 9 + CoverSlope.Lift;
                        if (RenderTerrainElevation == RenderObjectElevation)
                            RenderedTileImageHeightStorage = CoverSlope.Height - 9;
                        else
                            RenderedTileImageHeightStorage = CoverSlope.Height;
                        RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                        if (RenderDestinationY <= RenderLimitY) {
                            BLT_TERRAIN(MinInt32(ROWS_LEFT, RenderedTileImageHeightStorage), HouseAtlasDC,
                                        (RenderRowParity << 5) + CoverSlope.MaskX, CoverSlope.MaskY, SRCAND);
                            BLT_TERRAIN(MinInt32(ROWS_LEFT, RenderedTileImageHeightStorage), HouseAtlasDC,
                                        (RenderRowParity << 5) + CoverSlope.SourceX, CoverSlope.SourceY, SRCPAINT);
                            RenderGroundMaskPending = 1;
                            RenderedTilePainted = 1;
                        }
                    }
                    RenderedObjectSheet = TILE.ObjectSheetIndex;
                    SpriteDescriptorIndex = ObjectIndex;
                    ElevationPixelOffset = RenderObjectElevation * 9 + OBJECT_SPRITE.Lift;
                    CUT_OBJECT(OBJECT_SPRITE);
                    RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                    if (RenderDestinationY <= RenderLimitY) {
                        DRAW_OBJECT(MinInt32(ROWS_LEFT, OBJECT_SPRITE.Height), SRCINVERT);
                        RenderedTilePainted = 1;
                    }
                    if (OBJECT_SPRITE.OverlayIndex >= 1) {
                        if (MapOverlayFlags[0] != 0) {
                            Color = OwnerPaletteIndices[TileOwnerIdMap[RenderWorldX][RenderWorldY]];
                            DRAW_MARK(OWNER_MARK);
                        } else if (MapOverlayFlags[1] != 0) {
                            RatingBand = MinInt32(10, TileRatingMap[RenderWorldX][RenderWorldY] / 10);
                            DRAW_MARK(RATING_MARK);
                        }
                    }
                }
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
        for (RenderExtraRowIndex = 1; RenderExtraRowIndex <= 15; RenderExtraRowIndex++) {
            if (ON_THE_MAP(RenderWorldX, RenderWorldY)) {
                RenderTerrainElevation = TerrainHeightMap[RenderWorldX][RenderWorldY];
                RenderStructureKind = StructureTileKindMap[RenderWorldX][RenderWorldY];
                RenderTileVariant = TileVisualVariantMap[RenderWorldX][RenderWorldY];
                if (RenderStructureKind != 255) {
                    RenderObjectElevation = GetMaxCellHeight(RenderWorldX, RenderWorldY);
                    SpriteDescriptorIndex =
                        TILE.FirstObjectIndex +
                        RotateTileKindAndFrame(&RenderStructureKind, RenderTileVariant) % TILE.FramePeriod;
                    ElevationPixelOffset = RenderObjectElevation * 9 + OBJECT_SPRITE.Lift;
                    RenderDestinationY = RenderScreenY - ElevationPixelOffset;
                    if (RenderDestinationY <= RenderLimitY) {
                        CUT_OBJECT(OBJECT_SPRITE);
                        RenderedObjectSheet = TILE.ObjectSheetIndex;
                        DRAW_OBJECT(EXTRA_ROWS, SRCPAINT);
                    }
                }
            }
            STEP_TO_NEXT_ROW();
        }
        RenderScreenX = RenderScreenX + COLUMN_PIXELS;
        RenderColumnParity = 1 - RenderColumnParity;
    }
    ActorFrameEnabled = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a21b7 */
uint8_t NEAR IsProjectedMapRangeVisible(int FirstColumn, int LastColumn, int LowerRow, int UpperRow,
                                        int LowerBoundHeight, int UpperBoundHeight)
{
#ifdef HD
    return FirstColumn + HDColumnInset <= HDLastColumn && LastColumn + HDColumnInset >= 0 &&
           UpperRow + HDRowInset >= 0 && LowerRow + HDRowInset <= HDMapHeight / 16 + 17 + LowerBoundHeight;
#else
    return FirstColumn <= LAST_VIEWPORT_COLUMN && LastColumn >= 0 && UpperBoundHeight * 9 / 32 + 1 <= UpperRow &&
           LowerBoundHeight * 9 / 32 + 42 >= LowerRow;
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a21f9 */
void RedrawMapRect(int TileX, int TileY, int TileWidth, int TileHeight)
{
    int Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight;
    switch (MapFacingStorage[0]) {
        case 0:
            FirstColumn =
                TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - TileHeight;
            LastColumn = FirstColumn + TileWidth + TileHeight - 1;
            LowerRow = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
            UpperRow = LowerRow + TileWidth + TileHeight - 1 - 1;
            LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
            break;
        case 2:
            Projection =
                TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - TileHeight;
            FirstColumn = 19 - (Projection + TileWidth + TileHeight - 1);
            LastColumn = 19 - Projection;
            Projection = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
            UpperRow = 26 - Projection;
            LowerRow = 26 - (Projection + TileWidth + TileHeight - 1 - 1);
            LowerBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
            break;
        case 1:
            FirstColumn = TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
            LastColumn = FirstColumn + TileWidth + TileHeight - 1;
            Projection =
                TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - TileHeight;
            UpperRow = 19 - Projection;
            LowerRow = UpperRow - TileWidth - TileHeight + 1;
            LowerBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY + TileHeight - 1);
            break;
        case 3:
            Projection = TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
            FirstColumn = 25 - (Projection + TileWidth + TileHeight - 1);
            LastColumn = 25 - Projection;
            Projection =
                TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - TileHeight;
            LowerRow = Projection;
            UpperRow = Projection + TileWidth + TileHeight - 1;
            LowerBoundHeight = GetMaxCellHeight(TileX + TileWidth - 1, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY + TileHeight - 1);
            break;
    }
    if (IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight))
        RedrawMapColumnRange(FirstColumn, LastColumn);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a245b */
uint8_t IsMapTileVisible(int TileX, int TileY)
{
    int Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight;
    switch (MapFacingStorage[0]) {
        case 0:
            FirstColumn = TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
            LastColumn = FirstColumn + 1;
            LowerRow = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
            UpperRow = LowerRow;
            LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
            break;
        case 2:
            Projection = TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
            FirstColumn = 19 - (Projection + 1);
            LastColumn = 19 - Projection;
            Projection = TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
            UpperRow = 26 - Projection;
            LowerRow = 26 - Projection;
            LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
            break;
        case 1:
            FirstColumn = TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
            LastColumn = FirstColumn + 1;
            Projection = TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
            UpperRow = 19 - Projection;
            LowerRow = UpperRow - 1;
            LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
            break;
        case 3:
            Projection = TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
            FirstColumn = 25 - (Projection + 1);
            LastColumn = 25 - Projection;
            Projection = TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
            LowerRow = Projection;
            UpperRow = Projection + 1;
            LowerBoundHeight = GetMaxCellHeight(TileX, TileY);
            UpperBoundHeight = GetMaxCellHeight(TileX, TileY);
            break;
    }
    if (IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight))
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a264d */
void RedrawMapBetweenPoints(int FirstX, int FirstY, int LastX, int LastY)
{
    RedrawMapRect(MinInt32(FirstX, LastX), MinInt32(FirstY, LastY), __abs__(FirstX - LastX) + 1,
                  __abs__(FirstY - LastY) + 1);
}
#endif

#if defined(SPLICE) && !defined(HD)
/* ADDRESS: MAIN 0x000a2697 */
void RedrawBottomMapRows(int RowCount)
{
    if (RowCount > 0)
        RenderMapColumns(0, LAST_VIEWPORT_COLUMN, RowCount);
}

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
#ifdef HD
    FirstColumn += HDColumnInset;
    LastColumn += HDColumnInset;
#endif
    if (LastColumn >= 0 && FirstColumn <= LAST_COLUMN)
        RenderMapColumns(MaxInt32(FirstColumn, 0), MinInt32(LastColumn, LAST_COLUMN), 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a2700 */
void RenderFullMapView(void)
{
    RenderMapColumns(0, LAST_COLUMN, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a271b */
#define READ_VALUE(Variable, Type)                                                                                     \
    Variable = (Type)ReadInteger(DataFile);                                                                            \
    ReadEnd(DataFile)
void LoadRenderTablesFromFile(void)
{
    int8_t Rotation;
    int TableRow, EntryIndex;
    int8_t WordIndex;
    TText DataFile;
    uint8_t ByteValue;
    int IntegerValue;
    uint8_t Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x270E)), Temp)); /* darstell.dat */
    ResetText(DataFile);
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 18; TableRow++) {
            READ_VALUE(ByteValue, uint8_t);
            SlopeRotationTablePtr[Rotation][TableRow] = ByteValue;
        }
        ReadLnEnd(DataFile);
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 39; TableRow++) {
            READ_VALUE(ByteValue, uint8_t);
            RiverRotationRows[Rotation][TableRow] = ByteValue;
        }
        ReadLnEnd(DataFile);
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 44; TableRow++) {
            READ_VALUE(ByteValue, uint8_t);
            RoadRotationRows[Rotation][TableRow] = ByteValue;
        }
        ReadLnEnd(DataFile);
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 1; TableRow++) {
            READ_VALUE(IntegerValue, int);
            RowStepsX[Rotation][TableRow] = IntegerValue;
        }
    }
    ReadLnEnd(DataFile);
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 1; TableRow++) {
            READ_VALUE(IntegerValue, int);
            RowStepsY[Rotation][TableRow] = IntegerValue;
        }
    }
    ReadLnEnd(DataFile);
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 1; TableRow++) {
            for (EntryIndex = 0; EntryIndex <= LAST_VIEWPORT_COLUMN; EntryIndex++) {
                READ_VALUE(IntegerValue, int);
                ColumnOffsetsX[Rotation][TableRow][EntryIndex] = IntegerValue;
            }
            ReadLnEnd(DataFile);
        }
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 1; TableRow++) {
            for (EntryIndex = 0; EntryIndex <= 26; EntryIndex++) {
                READ_VALUE(IntegerValue, int);
                RowOffsetsX[Rotation][TableRow][EntryIndex] = IntegerValue;
            }
            ReadLnEnd(DataFile);
        }
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 1; TableRow++) {
            for (EntryIndex = 0; EntryIndex <= LAST_VIEWPORT_COLUMN; EntryIndex++) {
                READ_VALUE(IntegerValue, int);
                ColumnOffsetsY[Rotation][TableRow][EntryIndex] = IntegerValue;
            }
            ReadLnEnd(DataFile);
        }
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (Rotation = 0; Rotation <= 3; Rotation++) {
        for (TableRow = 0; TableRow <= 1; TableRow++) {
            for (EntryIndex = 0; EntryIndex <= 26; EntryIndex++) {
                READ_VALUE(IntegerValue, int);
                RowOffsetsY[Rotation][TableRow][EntryIndex] = IntegerValue;
            }
            ReadLnEnd(DataFile);
        }
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (TableRow = 1; TableRow <= 3; TableRow++) {
        for (EntryIndex = 0; EntryIndex <= 10; EntryIndex++) {
            for (WordIndex = 0; WordIndex <= 11; WordIndex++) {
                READ_VALUE(IntegerValue, int);
                RatingMarkRectWords[TableRow - 1][EntryIndex][WordIndex] = IntegerValue;
            }
            ReadLnEnd(DataFile);
        }
    }
    SKIP_LINE_OR_HALT(DataFile);
    for (TableRow = 1; TableRow <= 3; TableRow++) {
        for (EntryIndex = 1; EntryIndex <= 8; EntryIndex++) {
            for (WordIndex = 0; WordIndex <= 11; WordIndex++) {
                READ_VALUE(IntegerValue, int);
                OwnerMarkRectWords[TableRow - 1][EntryIndex - 1][WordIndex] = IntegerValue;
            }
            ReadLnEnd(DataFile);
        }
    }
    CloseText(DataFile);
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
#ifdef HD
    LoadMapArt();
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000a2df8 */
void FreeRenderTables(void)
{
#ifdef HD
    ReleaseMapAtlases();
#endif
    FreeMem(SlopeRotationTablePtr, 0x4C);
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
#ifdef HD
    LoadRenderTablesFromFile(); /* a saved map keeps the tables of the graphics it was made with */
#endif
}
#endif
