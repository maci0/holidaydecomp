/* hd_view.h: HDVIEW.PAS, the scaling and window layout of the HD build. Without HD the macros name the original's call. */
#ifndef HD_VIEW_H
#define HD_VIEW_H

#include "vcl.h"
#include "win16.h"

#ifdef HD
extern int NEAR WindowWidth, NEAR WindowHeight, NEAR UIScale, NEAR MapScale;
extern uint8_t ReadLaunchOptions(void); /* the command line and HOLHD.INI; the language */
extern uint8_t NEAR SkipIntro, NEAR FixTerrainMasks;

/* VALUE ARGS */ extern void BindMapImage(TObject Image);
/* VALUE ARGS */ extern void FitStrip(TObject Strip, int Width, int LeftEnd,
                                      int RightEnd); /* the ends keep their width */
/* VALUE ARGS */ extern int BitmapScale(TObject Image);
/* VALUE ARGS */ extern void LayBoard(TObject Window, TObject Icons, int IconsLeft, int IconsTop,
                                      int WindowWidth); /* wood beside the row of icons */
/* VALUE ARGS */ extern void *LogicalCanvas(void *Image);
/* VALUE ARGS */ extern void PrepareScaledBitmap(TObject Image);
/* VALUE ARGS */ extern void ScaleImage(TObject Image);
/* VALUE ARGS */ extern void ScaleChild(TObject Image);
/* VALUE ARGS */ extern void ScalePanel(TObject Window, TObject Image);
/* the map's bitmaps at MapScale: HDVIEW.TMapAtlasKind */
enum {
    GROUND_ATLAS,
    PALM_ATLAS,
    HOUSE_1_ATLAS,
    HOUSE_5_ATLAS,
    HOUSE_6_ATLAS,
    HOUSE_9_ATLAS,
    GROUND_ANIMATION_ATLAS,
    GROUND_ANIMATION_2_ATLAS,
    AUTO_ATLAS,
    FLIGHT_ATLAS
};
/* REF ARGS 2 */ extern void LoadMapAtlas(uint8_t Kind, TObject Original, uint8_t *FileName);
extern void BindMapAtlasHandle(uint8_t Kind, uint16_t SourceDC);
extern void ReleaseMapAtlases(void);
/* HDTEXT.PAS */
typedef struct {
    uint16_t Target, Atlas;
    int Scale, Band, SavedDC, AverageWidth;
    uint8_t FirstChar, LastChar, HasOutline;
} TTextRender;
extern void LoadOutlineInks(uint16_t Atlas, uint8_t SampleGlyph);
extern void ReleaseOutlineFonts(void);
extern void BeginTextRender(TTextRender *Render, uint16_t Target, uint16_t Atlas, int Scale, int Band);
extern void RenderGlyph(TTextRender *Render, int X, int Y, uint8_t Advance, uint8_t Glyph, char Character);
extern void EndTextRender(TTextRender *Render);
/* PERFVIEW.PAS */
/* VALUE ARGS */ extern void TogglePerformanceView(TObject MapImage);
extern long double Milliseconds(void);
extern void CountFrame(long double DrawingTime);
/* VALUE ARGS */ extern void RaiseGamePanel(TObject Panel, TObject Main);
extern void MapSurfaceBlt(uint16_t DestDC, int X, int Y, int Width, int Height, uint16_t SourceDC, int SourceX,
                          int SourceY, int32_t RasterOp);
extern void MapSpriteBlt(uint16_t DestDC, int X, int Y, int Width, int Height, uint16_t SourceDC, int SourceX,
                         int SourceY, int32_t RasterOp);
#define COLLAPSED_HEIGHT (16 * UIScale)    /* a panel rolled up to its title bar */
#define UI_PIXELS(Size) ((Size) * UIScale) /* a window's size on the screen */
#define UI_PIXELS_WORD(Size) ((int)((uint32_t)(uint16_t)(Size) * UIScale))
#define IMAGE_CANVAS(Image) LogicalCanvas(Image) /* in the original's pixels, whatever the image's scale */
/* a form with one image, or an image among others in its form */
#define FIT_PANEL(Window, Image)                                                                                       \
    PrepareScaledBitmap(Image);                                                                                        \
    ScalePanel(Window, Image);
#define CENTER_PANEL(Window)                                                                                           \
    TControl__SetLeft((TScreen__GetWidth(Screen) - (Window)->Form.Width) / 2, Window);                                 \
    TControl__SetTop((TScreen__GetHeight(Screen) - (Window)->Form.Height) / 2, Window);
#define FIT_CHILD(Image)                                                                                               \
    PrepareScaledBitmap(Image);                                                                                        \
    ScaleChild(Image);
#define MAP_PIXELS(Size) ((Size) * MapScale) /* on the map, which has a scale of its own */
#define MAP_POSITION(Pixel) ((Pixel) / MapScale)
#define MAP_BLT MapSurfaceBlt
#define SPRITE_BLT MapSpriteBlt
#else
#define COLLAPSED_HEIGHT 16
#define UI_PIXELS(Size) (Size)
#define UI_PIXELS_WORD(Size) (Size)
#define FIT_PANEL(Window, Image)
#define CENTER_PANEL(Window)
#define FIT_CHILD(Image)
#define IMAGE_CANVAS(Image) TImage__GetCanvas(Image)
#define MAP_PIXELS(Size) (Size)
#define MAP_POSITION(Pixel) (Pixel)
#define MAP_BLT BitBlt
#define SPRITE_BLT BitBlt
#endif

#endif
