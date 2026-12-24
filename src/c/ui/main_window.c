/* SCHIRM.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "ui/background.h"
#include "ui/build_menu.h"
#include "render/map_render.h"
#include "game/animation.h"
#include "game/game_data.h"
#include "game/world_objects.h"
#include "render/graphics.h"
#include "ui/info_box.h"
#include "ui/sabotage.h"
#include "ui/compass.h"
#include "ui/end_menu.h"
#include "ui/top_menu.h"
#include "ui/overview_map.h"
#include "render/bitmap_controls.h"
#include "ui/finance_menu.h"
#include "ui/help.h"
#include "ui/news_tv.h"
#include "game/sound.h"
#include "game/accounting.h"
#include "game/events.h"
#include "ui/main_window.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040456 */
void TMainCompassToggle__Activate(TBitmapToggle *Self)
{
    if (Self->Selected != 0)
        ExpandCompass(CompassFormPtr);
    else
        CollapseCompass(CompassFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040480 */
void TMainCloseButton__Activate(void *Self)
{
    if (EndFormPtr->QuitInProgress == 0)
        TForm__Show(EndFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004049e */
void TMainMinimizeButton__Activate(void *Self)
{
    TApplication__Minimize(Application);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000404b0 */
void RedrawMainMap(void *UnusedWindow)
{
    RenderFullMapView();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000404bc */
/* TYPECASTS */
/* FRAME 12 */
void ShowInfoBoxAtCursor(void *UnusedWindow)
{
    struct {
        TPoint Cell;
        int Y, X;
        TPoint Cursor;
    } L;
    GetCursorPos(&L.Cursor);
    ReadCursorMapCell(&L.Cell);
    L.X = L.Cursor.X - MainScreenFormPtr->Form.Left;
    L.Y = L.Cursor.Y - MainScreenFormPtr->Form.Top;
    ShowInfoBoxByCursor(L.X, L.Y, POINT_BITS(L.Cell), InfoBoxFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004050b */
void HideMainInfoBox(void *UnusedWindow)
{
    HideInfoBox(InfoBoxFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004051d */
void THauptschirm__InfoboxOKButtonClick(TObject Sender, THauptschirm *Self)
{
    HideMainInfoBox(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004052e */
void THauptschirm__InfoboxInselbuttonClick(TObject Sender, THauptschirm *Self)
{
    HideMainInfoBox(Self);
    IslandInfoButtonHook(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040549 */
void THauptschirm__InselboxOkbuttonClick(TObject Sender, THauptschirm *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040550 */
/* FRAME 4 */
void IslandInfoButtonHook(void *UnusedWindow)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040558 */
void THauptschirm__GlobalboxOkbuttonClick(TObject Sender, THauptschirm *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004055f */
void GlobalInfoButtonHook(void *UnusedWindow)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040566 */
void THauptschirm__InfoboxGlobalbuttonClick(TObject Sender, THauptschirm *Self)
{
    GlobalInfoButtonHook(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040577 */
void THauptschirm__CloseButtonDblClick(TObject Sender, THauptschirm *Self)
{
    if (EndFormPtr->QuitInProgress == 0)
        TForm__Show(EndFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040595 */
void THauptschirm__MinimizeButtonClick(TObject Sender, THauptschirm *Self)
{
    TApplication__Minimize(Application);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000405a7 */
void RefreshMainMapScrollbars(THauptschirm *Window)
{
    if (MapOrientationSetFlag != 0)
        SetRoundedViewportOriginFromScrollCoordinates(Window);
    else
        SetViewportOriginFromScrollCoordinates(Window);
    RestoreVerticalMapScrollbarBackground(Window);
    RestoreHorizontalMapScrollbarBackground(Window);
    _AL = MapFacing;
    if (_AL == 0) {
        Window->VerticalPosition = Window->ScrollCoordinateY;
        Window->HorizontalPosition = Window->ScrollCoordinateX;
    } else if (_AL == 1) {
        Window->VerticalPosition = Window->VerticalMaximum - Window->ScrollCoordinateX;
        Window->HorizontalPosition = Window->ScrollCoordinateY;
    } else if (_AL == 2) {
        Window->VerticalPosition = Window->VerticalMaximum - Window->ScrollCoordinateY;
        Window->HorizontalPosition = Window->HorizontalMaximum - Window->ScrollCoordinateX;
    } else if (_AL == 3) {
        Window->VerticalPosition = Window->ScrollCoordinateX;
        Window->HorizontalPosition = Window->HorizontalMaximum - Window->ScrollCoordinateY;
    }
    DrawVerticalMapScrollbarThumb(Window);
    DrawHorizontalMapScrollbarThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004067c */
void RestoreMapScrollbarBackgrounds(THauptschirm *Window)
{
    RestoreVerticalMapScrollbarBackground(Window);
    RestoreHorizontalMapScrollbarBackground(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040697 */
/* ADD NEGATIVE 126 */
void SetViewportOriginFromScrollCoordinates(THauptschirm *Window)
{
    ViewportOriginY =
        UNFOLDED((UNFOLDED(Window->ScrollCoordinateY + 1000) - Window->ScrollCoordinateX) / 2 + 125) - 500;
    ViewportOriginX =
        UNFOLDED((UNFOLDED(UNFOLDED(Window->ScrollCoordinateX + 1000) + Window->ScrollCoordinateY) + 1) / 2 + (-126)) -
        500;
    ViewportParityBias = (UNFOLDED(Window->ScrollCoordinateX + 250) + Window->ScrollCoordinateY) % 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000406f1 */
/* ADD NEGATIVE 126 */
void SetRoundedViewportOriginFromScrollCoordinates(THauptschirm *Window)
{
    ViewportOriginY =
        UNFOLDED((UNFOLDED(UNFOLDED(Window->ScrollCoordinateY + 1000) - Window->ScrollCoordinateX) + 1) / 2 + 125) -
        500;
    ViewportOriginX =
        UNFOLDED((UNFOLDED(UNFOLDED(Window->ScrollCoordinateX + 1000) + Window->ScrollCoordinateY) + 2) / 2 + (-126)) -
        500;
    ViewportParityBias = (UNFOLDED(Window->ScrollCoordinateX + 250) + Window->ScrollCoordinateY) % 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004074d */
void SetScrollCoordinatesFromViewportOrigin(THauptschirm *Window)
{
    Window->ScrollCoordinateX =
        LONG_DIFFERENCE((int32_t)ViewportOriginYSigned, LONG_SUM(250, (int32_t)ViewportOriginXSigned));
    Window->ScrollCoordinateY = LONG_SUM((int32_t)ViewportOriginYSigned, (int32_t)ViewportOriginXSigned);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040787 */
void RecenterMainMapViewport(int MapX, int MapY, THauptschirm *Window)
{
    EraseOverviewViewportOutline(OverviewMapFormPtr);
    ViewportOriginXSigned = MapX - 10;
    ViewportOriginYSigned = MapY;
    SetScrollCoordinatesFromViewportOrigin(Window);
    RefreshMainMapScrollbars(Window);
    RenderFullMapView();
    DrawOverviewViewportOutline(OverviewMapFormPtr);
    TControl__Refresh(OverviewMapFormPtr->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000407dc */
void ScrollMainMapViewport(int DeltaX, int DeltaY, THauptschirm *Window)
{
    ClearToolPreviewActors();
    _AL = MapFacing;
    if (_AL == 0) {
        Window->ScrollCoordinateX = Window->ScrollCoordinateX + DeltaX;
        Window->ScrollCoordinateY = Window->ScrollCoordinateY + DeltaY;
        Window->ScrollCoordinateX =
            MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->HorizontalMinimum), Window->HorizontalMaximum);
        Window->ScrollCoordinateY =
            MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->VerticalMinimum), Window->VerticalMaximum);
        SetViewportOriginFromScrollCoordinates(Window);
        ScrollMapView(DeltaX, DeltaY);
    } else if (_AL == 1) {
        Window->ScrollCoordinateX = Window->ScrollCoordinateX - DeltaY;
        Window->ScrollCoordinateY = Window->ScrollCoordinateY + DeltaX;
        Window->ScrollCoordinateX =
            MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->VerticalMinimum), Window->VerticalMaximum);
        Window->ScrollCoordinateY =
            MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->HorizontalMinimum), Window->HorizontalMaximum);
        SetViewportOriginFromScrollCoordinates(Window);
        ScrollMapView(-DeltaY, DeltaX);
    } else if (_AL == 2) {
        Window->ScrollCoordinateX = Window->ScrollCoordinateX - DeltaX;
        Window->ScrollCoordinateY = Window->ScrollCoordinateY - DeltaY;
        Window->ScrollCoordinateX =
            MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->HorizontalMinimum), Window->HorizontalMaximum);
        Window->ScrollCoordinateY =
            MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->VerticalMinimum), Window->VerticalMaximum);
        SetViewportOriginFromScrollCoordinates(Window);
        ScrollMapView(-DeltaX, -DeltaY);
    } else if (_AL == 3) {
        Window->ScrollCoordinateX = Window->ScrollCoordinateX + DeltaY;
        Window->ScrollCoordinateY = Window->ScrollCoordinateY - DeltaX;
        Window->ScrollCoordinateX =
            MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->VerticalMinimum), Window->VerticalMaximum);
        Window->ScrollCoordinateY =
            MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->HorizontalMinimum), Window->HorizontalMaximum);
        SetViewportOriginFromScrollCoordinates(Window);
        ScrollMapView(DeltaY, -DeltaX);
    }
    RenderAnimationFrame();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040a55 */
/* TYPECASTS */
/* FRAME 4 */
void InitializeVerticalMapScrollbar(int Left, int Top, int Width, int Height, THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    TControl__SetLeft(Left, MainScreenFormPtr->NSScrollbild);
    TControl__SetTop(Top, MainScreenFormPtr->NSScrollbild);
    TControl__SetWidth(Width, MainScreenFormPtr->NSScrollbild);
    TControl__SetHeight(Height, MainScreenFormPtr->NSScrollbild);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(VerticalTrackBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->NSScrollbild));
    BitBlt(DestinationDC, 0, 0, Window->NSScrollbild->Control.Width, Window->NSScrollbild->Control.Height, SourceDC, 0,
           0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040b0f */
void SetVerticalMapScrollbarRange(uint16_t Minimum, uint16_t Maximum, uint16_t Position, THauptschirm *Window)
{
    Window->VerticalMinimum = Minimum;
    Window->VerticalMaximum = Maximum;
    Window->VerticalPosition = Position;
    DrawVerticalMapScrollbarThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040b38 */
/* FRAME 28 */
int32_t VerticalMapScrollbarThumbY(THauptschirm *Window)
{
    int32_t Result, Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition;
    Minimum = Window->VerticalMinimum;
    Maximum = Window->VerticalMaximum;
    Position = Window->VerticalPosition;
    ArrowSize = SCROLL_ARROW_PIXELS;
    TravelExtent = UNFOLDED(Window->NSScrollbild->Control.Height - SCROLL_ARROW_PIXELS) - THUMB_TRAVEL_INSET;
    ThumbPosition =
        LONG_QUOTIENT(Maximum - Minimum, LONG_SUM(LONG_PRODUCT(ArrowSize, Maximum - Minimum),
                                                  LONG_PRODUCT(TravelExtent - ArrowSize, Position - Minimum)));
    Result = ThumbPosition;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040bf4 */
/* FRAME 4 */
void DrawVerticalMapScrollbarThumb(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->NSScrollbild));
    BitBlt(DestinationDC, 0, (int)VerticalMapScrollbarThumbY(Window), 16, 20, SourceDC, 0, 16, SRCAND);
    BitBlt(DestinationDC, 0, (int)VerticalMapScrollbarThumbY(Window), 16, 20, SourceDC, 16, 16, SRCINVERT);
    TControl__Refresh(Window->NSScrollbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040c8b */
/* FRAME 4 */
void RestoreVerticalMapScrollbarBackground(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(VerticalTrackBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->NSScrollbild));
    BitBlt(DestinationDC, 0, (int)VerticalMapScrollbarThumbY(Window), 16, 20, SourceDC, 0,
           (int)VerticalMapScrollbarThumbY(Window), SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040cf7 */
/* FRAME 4 */
void StepVerticalMapScrollbar(int Delta, THauptschirm *Window)
{
    int NewPosition, ScrollDelta;
    NewPosition = Window->VerticalPosition + Delta;
    if (UNFOLDED(NewPosition) < Window->VerticalMinimum)
        NewPosition = Window->VerticalMinimum;
    else if (UNFOLDED(NewPosition) > Window->VerticalMaximum)
        NewPosition = Window->VerticalMaximum;
    ScrollDelta = NewPosition - Window->VerticalPosition;
    RestoreVerticalMapScrollbarBackground(Window);
    Window->VerticalPosition = NewPosition;
    DrawVerticalMapScrollbarThumb(Window);
    EraseOverviewViewportOutline(OverviewMapFormPtr);
    ScrollMainMapViewport(0, ScrollDelta, Window);
    DrawOverviewViewportOutline(OverviewMapFormPtr);
    TControl__Refresh(OverviewMapFormPtr->MapImage);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00040d92 */
/* the pressed arrow on the scrollbar image, at its near or far end */
#define DRAW_PRESSED_ARROW(Bitmap, Scrollbar, Left, Top)                                                               \
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap));                                                         \
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Scrollbar));                                                  \
    BitBlt(DestinationDC, Left, Top, SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS, SourceDC, 0, 0, SRCCOPY)
/* AnimationsTimer.Tag: the scroll the timer repeats */
#define REPEAT_SCROLL(Direction) COMPONENT_TAG(MainScreenFormPtr->AnimationsTimer) = Direction
/* FRAME 4 */
void THauptschirm__NSScrollMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Shift == 8) { /* only ssLeft */
        if (Y <= SCROLL_ARROW_PIXELS) {
            DRAW_PRESSED_ARROW(UpPressedBitmap, Self->NSScrollbild, 0, 0);
            Self->UpArrowPressed = 1;
            TControl__Refresh(Self->NSScrollbild);
            StepVerticalMapScrollbar(-1, Self);
            REPEAT_SCROLL(1);
        } else if (Self->NSScrollbild->Control.Height - SCROLL_ARROW_PIXELS <= Y) {
            DRAW_PRESSED_ARROW(DownPressedBitmap, Self->NSScrollbild, 0,
                               Self->NSScrollbild->Control.Height - SCROLL_ARROW_PIXELS);
            Self->DownArrowPressed = 1;
            TControl__Refresh(Self->NSScrollbild);
            StepVerticalMapScrollbar(1, Self);
            REPEAT_SCROLL(4);
        } else if (LONG_LESS(VerticalMapScrollbarThumbY(Self), (int32_t)Y)) {
            StepVerticalMapScrollbar(-16, Self);
            REPEAT_SCROLL(2);
        } else if (LONG_GREATER(VerticalMapScrollbarThumbY(Self) + 15, (int32_t)Y)) {
            StepVerticalMapScrollbar(16, Self);
            REPEAT_SCROLL(3);
        } else {
            Self->VerticalThumbGrabOffset = (int)LONG_DIFFERENCE(VerticalMapScrollbarThumbY(Self), (int32_t)Y);
            Self->VerticalThumbDragging = 1;
            Self->PreviousThumbOffset = Y - Self->VerticalThumbGrabOffset;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040fa2 */
/* Delphi THauptschirm.NSScrollbildMouseMove; shortened like UeberschriftMove */
#define TRACK_HEIGHT Self->NSScrollbild->Control.Height
/* FRAME 4 */
void THauptschirm__NSScrollbildMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    int32_t ThumbOffset;
    if ((Shift & 8) != 0 && Self->VerticalThumbDragging != 0 && Y > 16 && TRACK_HEIGHT - 16 > Y) { /* ssLeft */
        ThumbOffset = Y - Self->VerticalThumbGrabOffset;
        if (ThumbOffset < 0)
            ThumbOffset = 0;
        else if (ThumbOffset > TRACK_HEIGHT - 14)
            ThumbOffset = TRACK_HEIGHT - 14;
        StepVerticalMapScrollbar(
            (int)LONG_QUOTIENT(TRACK_HEIGHT - 48, LONG_SUM(LONG_PRODUCT(Self->VerticalMaximum - Self->VerticalMinimum,
                                                                        ThumbOffset - Self->PreviousThumbOffset),
                                                           (int32_t)((TRACK_HEIGHT - 47) / 2))),
            Self);
        Self->PreviousThumbOffset = ThumbOffset;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000410b6 */
/* FRAME 4 */
void THauptschirm__NSScrollBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Self->DownArrowPressed != 0) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(VerticalTrackBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->NSScrollbild));
        BitBlt(DestinationDC, 0, Self->NSScrollbild->Control.Height - SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS,
               SCROLL_ARROW_PIXELS, SourceDC, 0, Self->NSScrollbild->Control.Height - SCROLL_ARROW_PIXELS, SRCCOPY);
        Self->DownArrowPressed = 0;
        TControl__Refresh(Self->NSScrollbild);
    }
    if (Self->UpArrowPressed != 0) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(VerticalTrackBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->NSScrollbild));
        BitBlt(DestinationDC, 0, 0, SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS, SourceDC, 0, 0, SRCCOPY);
        Self->UpArrowPressed = 0;
        TControl__Refresh(Self->NSScrollbild);
    }
    Self->VerticalThumbDragging = 0;
    COMPONENT_TAG(MainScreenFormPtr->AnimationsTimer) = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000411dd */
/* TYPECASTS */
/* FRAME 4 */
void InitializeHorizontalMapScrollbar(int Left, int Top, int Width, int Height, THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    TControl__SetLeft(Left, MainScreenFormPtr->WOScrollbild);
    TControl__SetTop(Top, MainScreenFormPtr->WOScrollbild);
    TControl__SetWidth(Width, MainScreenFormPtr->WOScrollbild);
    TControl__SetHeight(Height, MainScreenFormPtr->WOScrollbild);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(HorizontalTrackBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->WOScrollbild));
    BitBlt(DestinationDC, 0, 0, Window->WOScrollbild->Control.Width, Window->WOScrollbild->Control.Height, SourceDC, 0,
           0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041297 */
void SetHorizontalMapScrollbarRange(uint16_t Minimum, uint16_t Maximum, uint16_t Position, THauptschirm *Window)
{
    Window->HorizontalMinimum = Minimum;
    Window->HorizontalMaximum = Maximum;
    Window->HorizontalPosition = Position;
    DrawHorizontalMapScrollbarThumb(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000412c0 */
/* FRAME 28 */
int32_t HorizontalMapScrollbarThumbX(THauptschirm *Window)
{
    int32_t Result, Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition;
    Minimum = Window->HorizontalMinimum;
    Maximum = Window->HorizontalMaximum;
    Position = Window->HorizontalPosition;
    ArrowSize = SCROLL_ARROW_PIXELS;
    TravelExtent = UNFOLDED(Window->WOScrollbild->Control.Width - SCROLL_ARROW_PIXELS) - THUMB_TRAVEL_INSET;
    ThumbPosition =
        LONG_QUOTIENT(Maximum - Minimum, LONG_SUM(LONG_PRODUCT(ArrowSize, Maximum - Minimum),
                                                  LONG_PRODUCT(TravelExtent - ArrowSize, Position - Minimum)));
    Result = ThumbPosition;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004137c */
/* FRAME 4 */
void DrawHorizontalMapScrollbarThumb(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->WOScrollbild));
    BitBlt(DestinationDC, (int)HorizontalMapScrollbarThumbX(Window), 0, 20, 16, SourceDC, 0, 0, SRCAND);
    BitBlt(DestinationDC, (int)HorizontalMapScrollbarThumbX(Window), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
    TControl__Refresh(Window->WOScrollbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041413 */
/* FRAME 4 */
void RestoreHorizontalMapScrollbarBackground(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(HorizontalTrackBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->WOScrollbild));
    BitBlt(DestinationDC, (int)HorizontalMapScrollbarThumbX(Window), 0, 20, 16, SourceDC,
           (int)HorizontalMapScrollbarThumbX(Window), 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004147f */
/* FRAME 4 */
void StepHorizontalMapScrollbar(int Delta, THauptschirm *Window)
{
    int NewPosition, ScrollDelta;
    NewPosition = Window->HorizontalPosition + Delta;
    if (UNFOLDED(NewPosition) < Window->HorizontalMinimum)
        NewPosition = Window->HorizontalMinimum;
    else if (UNFOLDED(NewPosition) > Window->HorizontalMaximum)
        NewPosition = Window->HorizontalMaximum;
    ScrollDelta = NewPosition - Window->HorizontalPosition;
    RestoreHorizontalMapScrollbarBackground(Window);
    Window->HorizontalPosition = NewPosition;
    DrawHorizontalMapScrollbarThumb(Window);
    EraseOverviewViewportOutline(OverviewMapFormPtr);
    ScrollMainMapViewport(ScrollDelta, 0, Window);
    DrawOverviewViewportOutline(OverviewMapFormPtr);
    TControl__Refresh(OverviewMapFormPtr->MapImage);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0004151a */
/* FRAME 4 */
void THauptschirm__WOScrollMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Shift == 8) { /* only ssLeft */
        if (X <= SCROLL_ARROW_PIXELS) {
            DRAW_PRESSED_ARROW(LeftScrollPressedBitmap, Self->WOScrollbild, 0, 0);
            Self->LeftArrowPressed = 1;
            TControl__Refresh(Self->WOScrollbild);
            StepHorizontalMapScrollbar(-1, Self);
            REPEAT_SCROLL(5);
        } else if (Self->WOScrollbild->Control.Width - SCROLL_ARROW_PIXELS <= X) {
            DRAW_PRESSED_ARROW(RightScrollPressedBitmap, Self->WOScrollbild,
                               Self->WOScrollbild->Control.Width - SCROLL_ARROW_PIXELS, 0);
            Self->RightArrowPressed = 1;
            TControl__Refresh(Self->WOScrollbild);
            StepHorizontalMapScrollbar(1, Self);
            REPEAT_SCROLL(8);
        } else if (LONG_LESS(HorizontalMapScrollbarThumbX(Self), (int32_t)X)) {
            StepHorizontalMapScrollbar(-18, Self);
            REPEAT_SCROLL(6);
        } else if (LONG_GREATER(HorizontalMapScrollbarThumbX(Self) + 15, (int32_t)X)) {
            StepHorizontalMapScrollbar(18, Self);
            REPEAT_SCROLL(7);
        } else {
            Self->HorizontalThumbGrabOffset = (int)LONG_DIFFERENCE(HorizontalMapScrollbarThumbX(Self), (int32_t)X);
            Self->HorizontalThumbDragging = 1;
            Self->PreviousThumbOffset = X - Self->HorizontalThumbGrabOffset;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004172a */
/* Delphi THauptschirm.WOScrollbildMouseMove; shortened like UeberschriftMove */
#define TRACK_WIDTH Self->WOScrollbild->Control.Width
/* FRAME 4 */
void THauptschirm__WOScrollbildMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    int ThumbOffset;
    if ((Shift & 8) != 0 && Self->HorizontalThumbDragging != 0 && X > 16 && TRACK_WIDTH - 16 > X) { /* ssLeft */
        ThumbOffset = X - Self->HorizontalThumbGrabOffset;
        if (ThumbOffset < 0)
            ThumbOffset = 0;
        else if (ThumbOffset > TRACK_WIDTH - 14)
            ThumbOffset = TRACK_WIDTH - 14;
        StepHorizontalMapScrollbar(
            (int)LONG_QUOTIENT(TRACK_WIDTH - 48,
                               LONG_SUM(LONG_PRODUCT(Self->HorizontalMaximum - Self->HorizontalMinimum,
                                                     ThumbOffset - Self->PreviousThumbOffset),
                                        (int32_t)((TRACK_WIDTH - 47) / 2))),
            Self);
        Self->PreviousThumbOffset = ThumbOffset;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004181f */
/* FRAME 4 */
void THauptschirm__WOScrollBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Self->RightArrowPressed != 0) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(HorizontalTrackBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->WOScrollbild));
        BitBlt(DestinationDC, Self->WOScrollbild->Control.Width - SCROLL_ARROW_PIXELS, 0, SCROLL_ARROW_PIXELS,
               SCROLL_ARROW_PIXELS, SourceDC, Self->WOScrollbild->Control.Width - SCROLL_ARROW_PIXELS, 0, SRCCOPY);
        Self->RightArrowPressed = 0;
        TControl__Refresh(Self->WOScrollbild);
    }
    if (Self->LeftArrowPressed != 0) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(HorizontalTrackBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->WOScrollbild));
        BitBlt(DestinationDC, 0, 0, SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS, SourceDC, 0, 0, SRCCOPY);
        Self->LeftArrowPressed = 0;
        TControl__Refresh(Self->WOScrollbild);
    }
    Self->HorizontalThumbDragging = 0;
    COMPONENT_TAG(MainScreenFormPtr->AnimationsTimer) = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041946 */
void THauptschirm__ButtonImageClick(TObject Sender, THauptschirm *Self)
{
    HandleModeButtonClick();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041952 */
/* FRAME 2 */
void THauptschirm__ButtonImageMouseMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    PointerShiftBits = Shift;
    if (HoldMouseHistory == 0) {
        PreviousMouseX = MouseX;
        PreviousMouseY = MouseY;
    }
    MouseX = X;
    MouseY = Y;
    ClearMouseHistoryHold();
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00041984 */
/* FRAME 4 */
/* IF CHAIN */
void THauptschirm__HauptbildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    TPoint CursorPos;
    if (Shift == 0)
        Self->HasPointerShiftState = 0;
    else
        Self->HasPointerShiftState = 1;
    PointerMouseX = X;
    PointerMouseY = Y;
    if (Shift == 8) { /* only ssLeft */
        ApplySelectedMapTool();
        _AX = ActiveMapToolMode;
        if (_AX == 16)
            BeginConstructionLineDrag();
        else if (_AX == 22) {
            InfoBoxLatched = 0;
            ShowInfoBoxAtCursor(Self);
        }
    } else if (Shift == 72) { /* ssLeft, ssDouble */
        _AX = ActiveMapToolMode;
        if (_AX == 22) {
            InfoBoxLatched = 1;
            ShowInfoBoxAtCursor(Self);
        }
    } else if (Shift == 16) { /* only ssRight */
        Self->MapPanAnchor.X = RIGHT_FIRST(_DX, MainScreenFormPtr->Form.Left + Self->Hauptbild->Control.Left, +,
                                           Self->Hauptbild->Control.Width / 2);
        Self->MapPanAnchor.Y = RIGHT_FIRST(_DX, MainScreenFormPtr->Form.Top + Self->Hauptbild->Control.Top, +,
                                           Self->Hauptbild->Control.Height / 2);
        GetCursorPos(&CursorPos);
        EraseOverviewViewportOutline(OverviewMapFormPtr);
        ScrollMainMapViewport((-Self->MapPanAnchor.X + CursorPos.X) / 32, (-Self->MapPanAnchor.Y + CursorPos.Y) / 18,
                              Self);
        DrawOverviewViewportOutline(OverviewMapFormPtr);
        TControl__Refresh(OverviewMapFormPtr->MapImage);
        RefreshMainMapScrollbars(Self);
    } else
        TControl__SetCursor(0, Self->Hauptbild); /* crDefault */
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041ae6 */
void THauptschirm__HauptbildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (Shift == 0)
        Self->HasPointerShiftState = 0;
    else
        Self->HasPointerShiftState = 1;
    PointerShiftBits = Shift;
    if (HoldMouseHistory == 0) {
        PreviousMouseX = MouseX;
        PreviousMouseY = MouseY;
    }
    MouseX = X;
    MouseY = Y;
    ClearMouseHistoryHold();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041b31 */
void THauptschirm__HauptbildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (Shift == 0)
        Self->HasPointerShiftState = 0;
    else
        Self->HasPointerShiftState = 1;
    TControl__SetCursor(0, Self->Hauptbild);
    _AX = ActiveMapToolMode;
    if (_AX == 16) {
        if (Button == 0)
            PlaceSelectedConstructionLine();
    } else if (_AX == 22) {
        if (InfoBoxLatched == 0)
            HideMainInfoBox(Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041b8e */
/* Delphi THauptschirm.UeberschriftbildMouseDown; Borland keeps 31 characters, which collide with ...MouseUp */
void THauptschirm__UeberschriftDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    Self->TitleDoubleClick = (Shift & 0x40) != 0;
    GetCursorPos(&WindowDragOffset);
    WindowDragOffset.X = WindowDragOffset.X - MainScreenFormPtr->Form.Left;
    WindowDragOffset.Y = WindowDragOffset.Y - MainScreenFormPtr->Form.Top;
    TForm__SetClientHeight(16, MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041bd9 */
/* Delphi THauptschirm.UeberschriftbildMouseMove; shortened like ...MouseDown (Borland keeps 31 characters) */
void THauptschirm__UeberschriftMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if ((Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - MainScreenFormPtr->Form.Width),
                                        MaxInt32(0, (int32_t)(WindowDragCursor.X - WindowDragOffset.X))),
                          MainScreenFormPtr);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - MainScreenFormPtr->Form.Height),
                                       MaxInt32(0, (int32_t)(WindowDragCursor.Y - WindowDragOffset.Y))),
                         MainScreenFormPtr);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041c58 */
void THauptschirm__UeberschriftbildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                           THauptschirm *Self)
{
    if (Self->TitleDoubleClick == 0)
        TForm__SetClientHeight(TitleRowHeight, MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041c79 */
/* VALUE ARGS */ extern void NEAR ApplyMainControlLayoutRow(void *Control, int RowIndex);
void NEAR ApplyMainControlLayoutRow(void *Control, int RowIndex)
{
    TControl__SetLeft(MainControlLayoutRows[RowIndex].Left, Control);
    TControl__SetTop(MainControlLayoutRows[RowIndex].Top, Control);
    TControl__SetWidth(MainControlLayoutRows[RowIndex].Width, Control);
    TControl__SetHeight(MainControlLayoutRows[RowIndex].Height, Control);
    if (MainControlLayoutRows[RowIndex].HideControl == 0)
        TControl__Show(Control);
    else
        TControl__Hide(Control);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041ce9 */
/* the middle of the screen, less half the window */
#define CENTERED(ScreenSize, WindowSize) RIGHT_FIRST(_BX, (int)(ScreenSize) / 2, -, (WindowSize) / 2)
void ApplyMainWindowLayout(void *Window)
{
    TControl__SetWidth(MainControlLayoutRows[WINDOW_ROW].Width, Window);
    TControl__SetLeft(CENTERED(DisplayWidth, MainControlLayoutRows[WINDOW_ROW].Width), Window);
    TControl__SetTop(CENTERED(DisplayHeight, MainControlLayoutRows[WINDOW_ROW].Height), Window);
    ApplyMainControlLayoutRow(MainScreenFormPtr->Ueberschriftbild, HEADING_IMAGE_ROW);
    ApplyMainControlLayoutRow(MainScreenFormPtr->InfoImage, INFO_STRIP_ROW);
    ApplyMainControlLayoutRow(MainScreenFormPtr->ButtonImage, BUTTON_IMAGE_ROW);
    ApplyMainControlLayoutRow(MainScreenFormPtr->Hauptbild, MAIN_MAP_IMAGE_ROW);
    InitializeVerticalMapScrollbar(MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Left,
                                   MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Top,
                                   MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Width,
                                   MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Height, Window);
    ApplyMainControlLayoutRow(MainScreenFormPtr->Statusimage, STATUS_STRIP_ROW);
    InitializeHorizontalMapScrollbar(MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Left,
                                     MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Top,
                                     MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Width,
                                     MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Height, Window);
    ApplyMainControlLayoutRow(MainScreenFormPtr->eckimage, COMPASS_BUTTON_ROW);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041df3 */
/* FRAME 256 */
void RestoreMainWindowImageStrips(THauptschirm *Window)
{
    uint8_t Temp[256];
    RestoreInfoImageStrip(0, Window->InfoImage->Control.Width);
    RestoreStatusImageStrip(0, Window->Statusimage->Control.Width);
    PStrLoad(Temp, BitmapDirectory);
    /* menulei3.bmp, a literal Delphi stores in the code segment; offset copied from the original */
    PStrCat(Temp, CODE_LITERAL(0x1DE6));
    TPicture__LoadFromFile(Temp, Window->Ueberschriftbild->Picture);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041e4f */
void DrawMainWindowHeading(TObject UnusedWindow)
{
    DrawBitmapText(*(TObject *)&MainScreenFormPtr->Ueberschriftbild, 1, 0, 1, HeadingRowWidth, 1, 1,
                   CommonCaptionsPtr[0]);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00041e9b */
/* a control's edges on the screen: the window's place plus the panel image's place in it */
#define PANEL_LEFT(Panel) (Panel)->Control.Left + L.F.Tail.With->Left
#define PANEL_TOP(Panel) L.F.Tail.With->Top + (Panel)->Control.Top
#define FINANCE_PANEL ((TImageFields *)((TFinanceWindowState *)L.F.Tail.With)->Menu)
#define FINANCE_BOUNDS ((TFinanceWindowState *)L.F.Tail.With)->ItemBounds[L.FinanceItem]
#define OVERVIEW_PANEL ((TImageFields *)((TOverviewWindowView *)L.F.Tail.With)->MenuImage)
#define OVERVIEW_BOUNDS                                                                                                \
    FAR_CELL(TRect, ((TOverviewWindowView *)L.F.Tail.With)->LayoutControlBounds,                                       \
             ((TOverviewWindowView *)L.F.Tail.With)->LayoutIndex, L.OverviewItem, _DX)
#define HAS_FOCUS(Window) (TWinControl__Focused(Window) || TWinControl__Focused(ContextHintFormPointer))
#define IS_PREVIEW_MODE                                                                                                \
    (((int)ActiveMapToolMode <= 21 && (int)ActiveMapToolMode >= 8) || ActiveMapToolMode == 6 || ActiveMapToolMode == 7)
#define SHAKE(Edge) LONG_DIFFERENCE(3, LONG_SUM((uint32_t)Random(7), (int32_t)MainScreenControl->Edge))
/* FRAME 268 */
void THauptschirm__AnimationsTimerTimer(TObject Sender, THauptschirm *Self)
{
    struct {
        union { /* the original reuses the string's frame bytes */
            uint8_t Temp[256];
            struct {
                uint8_t Fill[252];
                TControlFields *With; /* with FinanceMenuFormPtr^, then with OverviewMapFormPtr^ */
            } Tail;
        } F;
        uint8_t Unused1, Found;
        TPoint CursorPos;
        uint8_t Unused2;
        int8_t MainMenuItem, OverviewItem, FinanceItem;
        uint16_t Unused3;
    } L;
    EnableGameWindowsIfUnblocked();
    if ((int)StatusMessageTicks > 0) {
        StatusMessageTicks--;
        if (StatusMessageTicks == 0)
            DrawStatusText(CODE_LITERAL(0x1E7D)); /* ' ' */
    }
    if (GameFeatureFlags[0] != 0) {
        L.Found = 0;
        L.F.Tail.With = (TControlFields *)FinanceMenuFormPtr;
        if (HAS_FOCUS(L.F.Tail.With) && ((TFormFields *)L.F.Tail.With)->Enabled != 0 &&
            FinanceMenuFormPtr->TitleDoubleClick == 0) {
            GetCursorPos(&L.CursorPos);
            for (L.FinanceItem = 9;; L.FinanceItem++) {
                if (HitTestFinanceItem(RIGHT_FIRST(_DX, L.CursorPos.X, -, PANEL_LEFT(FINANCE_PANEL)),
                                       RIGHT_FIRST(_DX, L.CursorPos.Y, -, PANEL_TOP(FINANCE_PANEL)), L.FinanceItem,
                                       (TFinanceWindowState *)L.F.Tail.With) != 0) {
                    ShowContextHint(FINANCE_BOUNDS.Left + PANEL_LEFT(FINANCE_PANEL),
                                    FINANCE_BOUNDS.Bottom + PANEL_TOP(FINANCE_PANEL), FinanceItemHints[L.FinanceItem],
                                    ContextHintFormPointer);
                    TWinControl__SetFocus(L.F.Tail.With);
                    L.Found = 1;
                    break;
                }
                if (L.FinanceItem == 14)
                    break;
            }
        }
        L.F.Tail.With = (TControlFields *)OverviewMapFormPtr;
        if (HAS_FOCUS(L.F.Tail.With) && ((TFormFields *)L.F.Tail.With)->Enabled != 0 &&
            OverviewMapFormPtr->HeadingDoubleClick == 0) {
            GetCursorPos(&L.CursorPos);
            for (L.OverviewItem = 16;; L.OverviewItem++) {
                if (HitTestOverviewControl(RIGHT_FIRST(_DX, L.CursorPos.X, -, PANEL_LEFT(OVERVIEW_PANEL)),
                                           RIGHT_FIRST(_DX, L.CursorPos.Y, -, PANEL_TOP(OVERVIEW_PANEL)),
                                           L.OverviewItem, (TOverviewWindowView *)L.F.Tail.With) != 0) {
                    ShowContextHint(OVERVIEW_BOUNDS.Left + PANEL_LEFT(OVERVIEW_PANEL),
                                    OVERVIEW_BOUNDS.Bottom + PANEL_TOP(OVERVIEW_PANEL),
                                    OverviewItemHints[L.OverviewItem], ContextHintFormPointer);
                    TWinControl__SetFocus(L.F.Tail.With);
                    L.Found = 1;
                    break;
                }
                if (L.OverviewItem == 20)
                    break;
            }
        }
        if (HAS_FOCUS(Self) && Self->Form.Enabled != 0 && Self->TitleDoubleClick == 0) {
            GetCursorPos(&L.CursorPos);
            /* 34 and 59: the top and bottom of the button row */
            if (Self->Form.Top + 34 <= L.CursorPos.Y && Self->Form.Top + 59 >= L.CursorPos.Y) {
                _AX = L.CursorPos.X;
                if ((int)_AX >= Self->Form.Left && Self->Form.Left + Self->Form.Width >= L.CursorPos.X) {
                    L.MainMenuItem = GetMainMenuItemUnderCursor();
                    if (L.MainMenuItem != NO_MAIN_MENU_ITEM) {
                        ShowContextHint(ModeBarBounds[L.MainMenuItem][0] + Self->Form.Left, Self->Form.Top + 59,
                                        MainMenuItemHints[L.MainMenuItem], ContextHintFormPointer);
                        TWinControl__SetFocus(Self);
                        L.Found = 1;
                    }
                }
            }
        }
        if (L.Found == 0)
            CollapseControlHeight((TControlFields *)ContextHintFormPointer);
    }
    if (NewsAudioAndPauseFlags[1] == 0) {
        Self->AccountingTicks++;
        Self->CalendarTicks++;
        switch (Self->CalendarTicks) {
            case 1:
                AdvanceTimedEvents();
                break;
            case 2:
                AdvanceSabotageAndBuildingEvents();
                break;
            case 3:
            case 5:
                UpdatePalmTreeGrowth();
                break;
            case 4:
                UpdateClassZeroNodeTouristTiles();
                break;
        }
        if (LONG_AT_LEAST(GameSpeedPeriod * 6, (int32_t)Self->CalendarTicks)) {
            Self->CalendarTicks = 0;
            AdvanceCalendarDay(GameCalendar);
            DrawRightInfoText((FormatCalendarDate(L.F.Temp, GameCalendar), L.F.Temp));
            UpdateMidiPlayback();
        }
        if (LONG_AT_LEAST(LONG_PRODUCT(1, GameSpeedPeriod), (int32_t)Self->AccountingTicks)) {
            Self->AccountingTicks = 0;
            DispatchAccountingTick();
        }
    }
    ScheduledEventPhase++;
    ScheduledEventPhase = (int)ScheduledEventPhase % 30;
    TriggerPhaseScheduledNodeEvents(ScheduledEventPhase);
    switch ((uint16_t)COMPONENT_TAG(MainScreenFormPtr->AnimationsTimer)) { /* the scroll arrow held down */
        case 0:
            break;
        case 1:
            StepVerticalMapScrollbar(-1, Self);
            break;
        case 2:
            StepVerticalMapScrollbar(-16, Self);
            break;
        case 3:
            StepVerticalMapScrollbar(16, Self);
            break;
        case 4:
            StepVerticalMapScrollbar(1, Self);
            break;
        case 5:
            StepHorizontalMapScrollbar(-1, Self);
            break;
        case 6:
            StepHorizontalMapScrollbar(-18, Self);
            break;
        case 7:
            StepHorizontalMapScrollbar(18, Self);
            break;
        case 8:
            StepHorizontalMapScrollbar(1, Self);
            break;
    }
    if (EarthquakeActive == 1) {
        TControl__SetLeft(SHAKE(Left), MainScreenFormPtr);
        TControl__SetTop(SHAKE(Top), MainScreenFormPtr);
        if (Self->AccountingTicks == 1)
            ApplyEarthquakeDamageBatch();
    }
    if (MonitorFormPtr->Form.Visible == 1)
        UpdateNewsMonitorPlayback();
    if (ActorUpdatesEnabled != 0) {
        AdvanceEventActors();
        if (ActorFrameEnabled == 1) {
            SpawnWorldAndViewportActors();
            CollectAndSortVisibleActors();
            if (IS_PREVIEW_MODE)
                UpdateMapToolPreview();
            RenderSortedVisibleActors();
            if (IS_PREVIEW_MODE)
                RenderMapToolPreview();
            TControl__Repaint(MainScreenFormPtr->Hauptbild);
            if (IS_PREVIEW_MODE)
                RestoreObjectBackgroundRects();
            RestoreSortedObjectBackgroundRects();
        }
    } else
        TControl__Repaint(MainScreenFormPtr->Hauptbild);
}
#undef PANEL_LEFT
#undef PANEL_TOP
#undef FINANCE_PANEL
#undef FINANCE_BOUNDS
#undef OVERVIEW_PANEL
#undef OVERVIEW_BOUNDS
#undef HAS_FOCUS
#undef IS_PREVIEW_MODE
#undef SHAKE
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000424a0 */
void PauseMainAnimationTimer(void)
{
    TTimer__SetEnabled(0, MainScreenFormPtr->AnimationsTimer);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000424b7 */
void ResumeMainAnimationTimer(void)
{
    TTimer__SetEnabled(1, MainScreenFormPtr->AnimationsTimer);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042501 */
#define NO_CAPTION CODE_LITERAL(0x24E6)
/* FRAME 256 */
void InitializeMainWindowControls(THauptschirm *Window)
{
    struct {
        uint8_t Temp[252];
        void *With;
    } L;
    Window->HorizontalThumbDragging = 0;
    Window->VerticalThumbDragging = 0;
    Window->LeftArrowPressed = 0;
    Window->RightArrowPressed = 0;
    Window->UpArrowPressed = 0;
    Window->DownArrowPressed = 0;
    TControl__SetHeight(0, Window);
    ApplyMainWindowLayout(Window);
    RestoreMainWindowImageStrips(Window);
    DrawMainWindowHeading((TObject)Window);
    Window->ScrollCoordinateX = 240;
    Window->ScrollCoordinateY = 237;
    SetViewportOriginFromScrollCoordinates(Window);
    SetVerticalMapScrollbarRange(0, 476, Window->ScrollCoordinateY, Window);
    SetHorizontalMapScrollbarRange(0, 481, Window->ScrollCoordinateX, Window);
    RedrawModeButtons();
    CREATE_BITMAP(Window->CompassBitmap);
    CREATE_BITMAP(Window->PressedCompassBitmap);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x24CE), Window->CompassBitmap);        /* kompkn.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x24D9), Window->PressedCompassBitmap); /* kompknpr.bmp */
    TBitmapToggle__Initialize(&Window->CompassBitmap, &Window->PressedCompassBitmap, NO_CAPTION, 0, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TMainCompassToggle_VMT), &Window->MainCompassToggle);
    VMT_METHOD(TDrawMethod, Window->MainCompassToggle.Label.Control, VMT_ENABLE)(*(TObject *)&Window->eckimage,
                                                                                 &Window->MainCompassToggle);
    L.With = (void *)Window->CloseBild;
    TControl__SetHeight(16, L.With);
    TControl__SetWidth(16, L.With);
    TControl__SetLeft(0, L.With);
    TControl__SetTop(0, L.With);
    L.With = (void *)Window->Kleinbild;
    TControl__SetHeight(16, L.With);
    TControl__SetWidth(16, L.With);
    TControl__SetLeft(624, L.With);
    TControl__SetTop(0, L.With);
    CREATE_BITMAP(Window->MinimizeBitmap);
    CREATE_BITMAP(Window->PressedMinimizeBitmap);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x24E7), Window->MinimizeBitmap);        /* minimize.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x24F4), Window->PressedMinimizeBitmap); /* minimizp.bmp */
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TMainCloseButton_VMT), &Window->MainCloseButton);
    VMT_METHOD(TDrawMethod, Window->MainCloseButton.Control, VMT_ENABLE)(*(TObject *)&Window->CloseBild,
                                                                         &Window->MainCloseButton);
    TBitmapButton__Initialize(&Window->MinimizeBitmap, &Window->PressedMinimizeBitmap, NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TMainMinimizeButton_VMT), &Window->MainMinimizeButton);
    VMT_METHOD(TDrawMethod, Window->MainMinimizeButton.Control, VMT_ENABLE)(*(TObject *)&Window->Kleinbild,
                                                                            &Window->MainMinimizeButton);
    TForm__Show(Window);
    TControl__Repaint(Window);
    TControl__Repaint(Window->Hauptbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004283b */
void ActivateMainWindowAfterStartup(THauptschirm *Window)
{
    RestoreGameWindowsOnActivate = 1;
    TTimer__SetEnabled(1, Window->AnimationsTimer);
    TControl__SetHeight(TitleRowHeight, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042866 */
/* FRAME 4 */
void THauptschirm__FormShow(TObject Sender, THauptschirm *Self)
{
    TObject SavedTag;
    SavedTag = COMPONENT_TAG(BackgroundFormPtr->Timer1);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = 0;
    TApplication__ProcessMessages(Application);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = SavedTag;
    RenderFullMapView();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000428bf */
void THauptschirm__FormClose(void *Sender, uint8_t *Action, THauptschirm *Self)
{
    TObject__Free(Self->CompassBitmap);
    TObject__Free(Self->PressedCompassBitmap);
    TObject__Free(Self->MinimizeBitmap);
    TObject__Free(Self->PressedMinimizeBitmap);
    *Action = 2;
} /* caFree */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042909 */
void WriteMainWindowState(void *Stream, THauptschirm *Window)
{
    BlockWrite(Stream, &Window->ScrollCoordinateX, 4, 0);
    BlockWrite(Stream, &Window->HorizontalThumbGrabOffset, 2, 0);
    BlockWrite(Stream, &Window->VerticalThumbGrabOffset, 2, 0);
    BlockWrite(Stream, &Window->VerticalMaximum, 2, 0);
    BlockWrite(Stream, &Window->VerticalMinimum, 2, 0);
    BlockWrite(Stream, &Window->VerticalPosition, 2, 0);
    BlockWrite(Stream, &Window->HorizontalMaximum, 2, 0);
    BlockWrite(Stream, &Window->HorizontalMinimum, 2, 0);
    BlockWrite(Stream, &Window->HorizontalPosition, 2, 0);
    BlockWrite(Stream, &Window->PreviousThumbOffset, 4, 0);
    BlockWrite(Stream, &Window->HorizontalThumbDragging, 1, 0);
    BlockWrite(Stream, &Window->VerticalThumbDragging, 1, 0);
    BlockWrite(Stream, &Window->LeftArrowPressed, 1, 0);
    BlockWrite(Stream, &Window->RightArrowPressed, 1, 0);
    BlockWrite(Stream, &Window->UpArrowPressed, 1, 0);
    BlockWrite(Stream, &Window->DownArrowPressed, 1, 0);
    BlockWrite(Stream, &Window->MapPanAnchor, 4, 0);
    BlockWrite(Stream, &Window->AccountingTicks, 2, 0);
    BlockWrite(Stream, &Window->CalendarTicks, 2, 0);
    BlockWrite(Stream, &Window->TitleDoubleClick, 1, 0);
    BlockWrite(Stream, &Window->MainCompassToggle.Selected, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042b1d */
void ReadMainWindowState(void *Stream, THauptschirm *Window)
{
    BlockRead(Stream, &Window->ScrollCoordinateX, 4, 0);
    BlockRead(Stream, &Window->HorizontalThumbGrabOffset, 2, 0);
    BlockRead(Stream, &Window->VerticalThumbGrabOffset, 2, 0);
    BlockRead(Stream, &Window->VerticalMaximum, 2, 0);
    BlockRead(Stream, &Window->VerticalMinimum, 2, 0);
    BlockRead(Stream, &Window->VerticalPosition, 2, 0);
    BlockRead(Stream, &Window->HorizontalMaximum, 2, 0);
    BlockRead(Stream, &Window->HorizontalMinimum, 2, 0);
    BlockRead(Stream, &Window->HorizontalPosition, 2, 0);
    BlockRead(Stream, &Window->PreviousThumbOffset, 4, 0);
    BlockRead(Stream, &Window->HorizontalThumbDragging, 1, 0);
    BlockRead(Stream, &Window->VerticalThumbDragging, 1, 0);
    BlockRead(Stream, &Window->LeftArrowPressed, 1, 0);
    BlockRead(Stream, &Window->RightArrowPressed, 1, 0);
    BlockRead(Stream, &Window->UpArrowPressed, 1, 0);
    BlockRead(Stream, &Window->DownArrowPressed, 1, 0);
    BlockRead(Stream, &Window->MapPanAnchor, 4, 0);
    BlockRead(Stream, &Window->AccountingTicks, 2, 0);
    BlockRead(Stream, &Window->CalendarTicks, 2, 0);
    BlockRead(Stream, &Window->TitleDoubleClick, 1, 0);
    BlockRead(Stream, &Window->MainCompassToggle.Selected, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042d31 */
void NEAR RotateMapAndRefreshCompass(uint8_t Orientation, uint16_t Enclosing)
{
    SetMapOrientation(Orientation);
    RefreshCompassModeSelection(CompassFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042d4c */
void NEAR ScrollMapFromKeyboard(int DeltaX, int DeltaY, uint16_t Enclosing)
{
    if (ENCLOSING_SELF(THauptschirm, Enclosing)->HasPointerShiftState == 0) {
        EraseOverviewViewportOutline(OverviewMapFormPtr);
        ScrollMainMapViewport(DeltaX, DeltaY, ENCLOSING_SELF(THauptschirm, Enclosing));
        DrawOverviewViewportOutline(OverviewMapFormPtr);
        TControl__Refresh(OverviewMapFormPtr->MapImage);
        RefreshMainMapScrollbars(ENCLOSING_SELF(THauptschirm, Enclosing));
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042daa */
/* FRAME 4 */
void NEAR ToggleModeButtonFromKeyboard(uint8_t ModeIndex, uint16_t Enclosing)
{
    int32_t SavedTag;
    MainMenuItemIndex = ModeIndex;
    SavedTag = COMPONENT_TAG(BackgroundFormPtr->Timer1);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = 0;
    TApplication__ProcessMessages(Application);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = SavedTag;
    ToggleSelectedModeButton();
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00042e09 */
#define TOGGLE(ModeIndex) ToggleModeButtonFromKeyboard(ModeIndex, ENCLOSING_FRAME)
#define SCROLL(DeltaX, DeltaY) ScrollMapFromKeyboard(DeltaX, DeltaY, ENCLOSING_FRAME)
#define ROTATE(Facings) RotateMapAndRefreshCompass((Facings)[MapFacing], ENCLOSING_FRAME)
#define SHORTEST_ANIMATION_INTERVAL 10
#define LONGEST_ANIMATION_INTERVAL 200
/* FRAME 2 */
/* IF CHAIN */
void THauptschirm__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, THauptschirm *Self)
{
    if (Shift == 0 || Shift == SHIFT_KEY) {
        _AX = *Key;
        if (_AX == VK_ESCAPE || _AX == 'Q') {
            if (EndFormPtr->QuitInProgress == 0)
                TForm__Show(EndFormPtr);
        } else if (_AX == '1' || _AX == 'D') {
            TOGGLE(0);
        } else if (_AX == '2' || _AX == VK_PAUSE || _AX == 'P') {
            TOGGLE(1);
        } else if (_AX == '3' || _AX == 'O') {
            TOGGLE(2);
        } else if (_AX == '4' || _AX == 'N') {
            TOGGLE(3);
        } else if (_AX == '5' || _AX == 'G') {
            TOGGLE(4);
        } else if (_AX == '6' || _AX == 'U' || _AX == VK_U_UMLAUT) {
            TOGGLE(5);
        } else if (_AX == '7' || _AX == 'H') {
            TOGGLE(6);
        } else if (_AX == '8' || _AX == 'S') {
            TOGGLE(7);
        } else if (_AX == '9' || _AX == 'A') {
            TOGGLE(8);
        } else if (_AX == '0' || _AX == 'Y') {
            TOGGLE(21);
        } else if (_AX == VK_SHARP_S || _AX == 'I') {
            TOGGLE(22);
        } else if (_AX == VK_F1) {
            TOGGLE(9);
        } else if (_AX == VK_F2) {
#ifdef ENGLISH
            if (ScenarioIndex != 10)
#endif
                TOGGLE(10);
        } else if (_AX == VK_F3) {
            TOGGLE(11);
        } else if (_AX == VK_F4) {
            TOGGLE(12);
        } else if (_AX == VK_F5) {
            TOGGLE(13);
        } else if (_AX == VK_F6) {
            TOGGLE(14);
        } else if (_AX == VK_F7) {
            TOGGLE(15);
        } else if (_AX == VK_F8) {
            TOGGLE(16);
        } else if (_AX == VK_F9) {
            TOGGLE(17);
        } else if (_AX == VK_F10) {
            TOGGLE(18);
        } else if (_AX == VK_F11) {
            TOGGLE(19);
        } else if (_AX == VK_F12) {
            TOGGLE(20);
        } else if (_AX == VK_END || _AX == VK_NUMPAD1) {
            SCROLL(-2, 2);
        } else if (_AX == VK_DOWN || _AX == VK_NUMPAD2) {
            SCROLL(0, 2);
        } else if (_AX == VK_NEXT || _AX == VK_NUMPAD3) {
            SCROLL(2, 2);
        } else if (_AX == VK_LEFT || _AX == VK_NUMPAD4) {
            SCROLL(-2, 0);
        } else if (_AX == VK_RIGHT || _AX == VK_NUMPAD6) {
            SCROLL(2, 0);
        } else if (_AX == VK_HOME || _AX == VK_NUMPAD7) {
            SCROLL(-2, -2);
        } else if (_AX == VK_UP || _AX == VK_NUMPAD8) {
            SCROLL(0, -2);
        } else if (_AX == VK_PRIOR || _AX == VK_NUMPAD9) {
            SCROLL(2, -2);
        } else if (_AX == VK_INSERT || _AX == VK_NUMPAD0) {
            ROTATE(NextFacing);
        } else if (_AX == VK_DELETE || _AX == VK_DECIMAL) {
            ROTATE(PreviousFacing);
        }
    } else if (Shift == CTRL_KEY) {
        _AX = *Key;
        if (_AX == VK_END || _AX == VK_NUMPAD1) {
            SCROLL(-6, 6);
        } else if (_AX == VK_DOWN || _AX == VK_NUMPAD2) {
            SCROLL(0, 6);
        } else if (_AX == VK_NEXT || _AX == VK_NUMPAD3) {
            SCROLL(6, 6);
        } else if (_AX == VK_LEFT || _AX == VK_NUMPAD4) {
            SCROLL(-6, 0);
        } else if (_AX == VK_RIGHT || _AX == VK_NUMPAD6) {
            SCROLL(6, 0);
        } else if (_AX == VK_HOME || _AX == VK_NUMPAD7) {
            SCROLL(-6, -6);
        } else if (_AX == VK_UP || _AX == VK_NUMPAD8) {
            SCROLL(0, -6);
        } else if (_AX == VK_PRIOR || _AX == VK_NUMPAD9) {
            SCROLL(6, -6);
        }
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            if (EndFormPtr->QuitInProgress == 0)
                TForm__Show(EndFormPtr);
        }
    } else if (Shift == (SHIFT_KEY | ALT_KEY | CTRL_KEY)) {
        _AX = *Key;
        if (_AX == 'G') {
            AdjustActorBalance(1000000000, 1);
            ScenarioStateFlags[1] = 1;
        }
#ifndef ENGLISH
        else if (_AX == 'N')
            TTimer__SetInterval(
                (uint16_t)MaxInt32(SHORTEST_ANIMATION_INTERVAL, (uint16_t)(TIMER_INTERVAL(Self->AnimationsTimer) - 10)),
                Self->AnimationsTimer);
        else if (_AX == 'M')
            TTimer__SetInterval(
                (uint16_t)MinInt32(LONGEST_ANIMATION_INTERVAL, (uint16_t)(TIMER_INTERVAL(Self->AnimationsTimer) + 10)),
                Self->AnimationsTimer);
#endif
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043214 */
void THauptschirm__eckimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (ToggleSelectionAtPoint(X, Y, *(TObject *)&Self->eckimage, &Self->MainCompassToggle) != 0)
        TControl__Refresh(Self->eckimage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004324c */
void THauptschirm__CloseBildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainCloseButton.Control, VMT_MOUSE_DOWN)(X, Y, *(TObject *)&Self->CloseBild,
                                                                                  &Self->MainCloseButton))
        TControl__Refresh(Self->CloseBild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043286 */
void THauptschirm__CloseBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainCloseButton.Control, VMT_MOUSE_UP)(X, Y, *(TObject *)&Self->CloseBild,
                                                                                &Self->MainCloseButton))
        TControl__Refresh(Self->CloseBild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000432c0 */
void THauptschirm__KleinbildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainMinimizeButton.Control, VMT_MOUSE_DOWN)(X, Y, *(TObject *)&Self->Kleinbild,
                                                                                     &Self->MainMinimizeButton))
        TControl__Refresh(Self->Kleinbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000432fa */
void THauptschirm__KleinbildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainMinimizeButton.Control, VMT_MOUSE_UP)(X, Y, *(TObject *)&Self->Kleinbild,
                                                                                   &Self->MainMinimizeButton))
        TControl__Refresh(Self->Kleinbild);
}
#endif
