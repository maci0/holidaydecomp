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
#include "render/hd_view.h"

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
void ShowInfoBoxAtCursor(void *UnusedWindow)
{
    TPoint Cursor;
    int X, Y;
    TPoint Cell;
    GetCursorPos(&Cursor);
    ReadCursorMapCell(&Cell);
    X = Cursor.X - MainScreenFormPtr->Form.Left;
    Y = Cursor.Y - MainScreenFormPtr->Form.Top;
    ShowInfoBoxByCursor(X, Y, POINT_BITS(Cell), InfoBoxFormPtr);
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
    switch (MapFacing) {
        case 0:
            Window->VerticalPosition = Window->ScrollCoordinateY;
            Window->HorizontalPosition = Window->ScrollCoordinateX;
            break;
        case 1:
            Window->VerticalPosition = Window->VerticalMaximum - Window->ScrollCoordinateX;
            Window->HorizontalPosition = Window->ScrollCoordinateY;
            break;
        case 2:
            Window->VerticalPosition = Window->VerticalMaximum - Window->ScrollCoordinateY;
            Window->HorizontalPosition = Window->HorizontalMaximum - Window->ScrollCoordinateX;
            break;
        case 3:
            Window->VerticalPosition = Window->ScrollCoordinateX;
            Window->HorizontalPosition = Window->HorizontalMaximum - Window->ScrollCoordinateY;
            break;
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
    ViewportOriginY = (Window->ScrollCoordinateY + 1000 - Window->ScrollCoordinateX) / 2 + 125 - 500;
    ViewportOriginX = (Window->ScrollCoordinateX + 1000 + Window->ScrollCoordinateY + 1) / 2 + (-126) - 500;
    ViewportParityBias = (Window->ScrollCoordinateX + 250 + Window->ScrollCoordinateY) % 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000406f1 */
/* ADD NEGATIVE 126 */
void SetRoundedViewportOriginFromScrollCoordinates(THauptschirm *Window)
{
    ViewportOriginY = (Window->ScrollCoordinateY + 1000 - Window->ScrollCoordinateX + 1) / 2 + 125 - 500;
    ViewportOriginX = (Window->ScrollCoordinateX + 1000 + Window->ScrollCoordinateY + 2) / 2 + (-126) - 500;
    ViewportParityBias = (Window->ScrollCoordinateX + 250 + Window->ScrollCoordinateY) % 2;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004074d */
void SetScrollCoordinatesFromViewportOrigin(THauptschirm *Window)
{
    Window->ScrollCoordinateX = (int32_t)ViewportOriginXSigned + 250 - ViewportOriginYSigned;
    Window->ScrollCoordinateY = ViewportOriginXSigned + (int32_t)ViewportOriginYSigned;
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
#ifdef HD
#define SCROLL_TURNED(DeltaX, DeltaY) /* once, by the distance the limits left */
#else
#define SCROLL_TURNED ScrollMapView
#endif
void ScrollMainMapViewport(int DeltaX, int DeltaY, THauptschirm *Window)
{
#ifdef HD
    int OldX, OldY;
    OldX = Window->ScrollCoordinateX;
    OldY = Window->ScrollCoordinateY;
#endif
    ClearToolPreviewActors();
    switch (MapFacing) {
        case 0:
            Window->ScrollCoordinateX = Window->ScrollCoordinateX + DeltaX;
            Window->ScrollCoordinateY = Window->ScrollCoordinateY + DeltaY;
            Window->ScrollCoordinateX =
                MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->HorizontalMinimum), Window->HorizontalMaximum);
            Window->ScrollCoordinateY =
                MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->VerticalMinimum), Window->VerticalMaximum);
            SetViewportOriginFromScrollCoordinates(Window);
            SCROLL_TURNED(DeltaX, DeltaY);
            break;
        case 1:
            Window->ScrollCoordinateX = Window->ScrollCoordinateX - DeltaY;
            Window->ScrollCoordinateY = Window->ScrollCoordinateY + DeltaX;
            Window->ScrollCoordinateX =
                MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->VerticalMinimum), Window->VerticalMaximum);
            Window->ScrollCoordinateY =
                MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->HorizontalMinimum), Window->HorizontalMaximum);
            SetViewportOriginFromScrollCoordinates(Window);
            SCROLL_TURNED(-DeltaY, DeltaX);
            break;
        case 2:
            Window->ScrollCoordinateX = Window->ScrollCoordinateX - DeltaX;
            Window->ScrollCoordinateY = Window->ScrollCoordinateY - DeltaY;
            Window->ScrollCoordinateX =
                MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->HorizontalMinimum), Window->HorizontalMaximum);
            Window->ScrollCoordinateY =
                MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->VerticalMinimum), Window->VerticalMaximum);
            SetViewportOriginFromScrollCoordinates(Window);
            SCROLL_TURNED(-DeltaX, -DeltaY);
            break;
        case 3:
            Window->ScrollCoordinateX = Window->ScrollCoordinateX + DeltaY;
            Window->ScrollCoordinateY = Window->ScrollCoordinateY - DeltaX;
            Window->ScrollCoordinateX =
                MinInt32(MaxInt32(Window->ScrollCoordinateX, Window->VerticalMinimum), Window->VerticalMaximum);
            Window->ScrollCoordinateY =
                MinInt32(MaxInt32(Window->ScrollCoordinateY, Window->HorizontalMinimum), Window->HorizontalMaximum);
            SetViewportOriginFromScrollCoordinates(Window);
            SCROLL_TURNED(DeltaY, -DeltaX);
            break;
    }
#ifdef HD
    ScrollMapView(Window->ScrollCoordinateX - OldX, Window->ScrollCoordinateY - OldY);
#endif
    RenderAnimationFrame();
}
#endif

#if defined(SPLICE) && defined(HD)
#define THUMB_PIXELS 20
#define TRACK_INSET (2 * SCROLL_ARROW_PIXELS + THUMB_PIXELS)
/* how far to scroll for a thumb dragged to Offset */
int HDDragDelta(int Offset, int TrackLength, int Minimum, int Maximum, int Position)
{
    int Result;
    int32_t Travel, Pixel;
    Travel = TrackLength - TRACK_INSET;
    Pixel = MaxInt32(0, MinInt32(Travel, Offset - SCROLL_ARROW_PIXELS));
    Result = Minimum + (Pixel * (Maximum - Minimum) + Travel / 2) / Travel - Position;
    return Result;
}
#endif

#if defined(SPLICE) && defined(HD)
/* Stretches the scrollbar's track between its arrows. */
/* VALUE ARGS */ extern void FitVerticalTrack(void *Track, int Width, int Height);
void FitVerticalTrack(void *Track, int Width, int Height)
{
    void *SizedTrack;
    uint16_t SourceDC, DestinationDC;
    if (TGraphic__GetHeight(Track) == Height && TGraphic__GetWidth(Track) == Width)
        return;
    CREATE_BITMAP(SizedTrack);
    TRY
    {
        TGraphic__SetWidth(Width, SizedTrack);
        TGraphic__SetHeight(Height, SizedTrack);
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Track));
        DestinationDC = TCanvas__GetHandle(TBitmap__GetCanvas(SizedTrack));
        BitBlt(DestinationDC, 0, 0, Width, SCROLL_ARROW_PIXELS, SourceDC, 0, 0, SRCCOPY);
        StretchBlt(DestinationDC, 0, SCROLL_ARROW_PIXELS, Width, Height - 2 * SCROLL_ARROW_PIXELS, SourceDC, 0,
                   SCROLL_ARROW_PIXELS, TGraphic__GetWidth(Track), TGraphic__GetHeight(Track) - 2 * SCROLL_ARROW_PIXELS,
                   SRCCOPY);
        BitBlt(DestinationDC, 0, Height - SCROLL_ARROW_PIXELS, Width, SCROLL_ARROW_PIXELS, SourceDC, 0,
               TGraphic__GetHeight(Track) - SCROLL_ARROW_PIXELS, SRCCOPY);
        TPersistent__Assign(SizedTrack, Track);
    }
    FINALLY
    {
        TObject__Free(SizedTrack);
    }
    END_FINALLY
}
#endif

#ifdef HD
/* the bitmap keeps the original's pixels, the control has the screen's */
#define TRACK_LENGTH(Image, Side) TPicture__Get##Side((Image)->Picture)
#define LAST_THUMB_PIXEL THUMB_PIXELS - 1
#define FIRST_ARROW < SCROLL_ARROW_PIXELS
#else
#define TRACK_LENGTH(Image, Side) (Image)->Control.Side
#define LAST_THUMB_PIXEL 15
#define FIRST_ARROW <= SCROLL_ARROW_PIXELS
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040a55 */
/* TYPECASTS */
void InitializeVerticalMapScrollbar(int Left, int Top, int Width, int Height, THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    TControl__SetLeft(Left, MainScreenFormPtr->NSScrollbild);
    TControl__SetTop(Top, MainScreenFormPtr->NSScrollbild);
    TControl__SetWidth(Width, MainScreenFormPtr->NSScrollbild);
    TControl__SetHeight(Height, MainScreenFormPtr->NSScrollbild);
#ifdef HD
    FitVerticalTrack(VerticalTrackBitmap, Width, Height);
#endif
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
int32_t VerticalMapScrollbarThumbY(THauptschirm *Window)
{
    int32_t Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition;
    Minimum = Window->VerticalMinimum;
    Maximum = Window->VerticalMaximum;
    Position = Window->VerticalPosition;
    ArrowSize = SCROLL_ARROW_PIXELS;
#ifdef HD
    TravelExtent = TRACK_LENGTH(Window->NSScrollbild, Height) - TRACK_INSET + ArrowSize;
#else
    TravelExtent = Window->NSScrollbild->Control.Height - SCROLL_ARROW_PIXELS - THUMB_TRAVEL_INSET;
#endif
    ThumbPosition =
        ((Position - Minimum) * (TravelExtent - ArrowSize) + (Maximum - Minimum) * ArrowSize) / (Maximum - Minimum);
    return ThumbPosition;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040bf4 */
void DrawVerticalMapScrollbarThumb(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->NSScrollbild));
    BitBlt(DestinationDC, 0, VerticalMapScrollbarThumbY(Window), 16, 20, SourceDC, 0, 16, SRCAND);
    BitBlt(DestinationDC, 0, VerticalMapScrollbarThumbY(Window), 16, 20, SourceDC, 16, 16, SRCINVERT);
    TControl__Refresh(Window->NSScrollbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040c8b */
void RestoreVerticalMapScrollbarBackground(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(VerticalTrackBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->NSScrollbild));
    BitBlt(DestinationDC, 0, VerticalMapScrollbarThumbY(Window), 16, 20, SourceDC, 0,
           VerticalMapScrollbarThumbY(Window), SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040cf7 */
void StepVerticalMapScrollbar(int Delta, THauptschirm *Window)
{
    int NewPosition, ScrollDelta;
    NewPosition = Window->VerticalPosition + Delta;
    if (NewPosition < Window->VerticalMinimum)
        NewPosition = Window->VerticalMinimum;
    else if (NewPosition > Window->VerticalMaximum)
        NewPosition = Window->VerticalMaximum;
    ScrollDelta = NewPosition - Window->VerticalPosition;
#ifdef HD
    if (ScrollDelta == 0)
        return;
#endif
    RestoreVerticalMapScrollbarBackground(Window);
    Window->VerticalPosition = NewPosition;
    DrawVerticalMapScrollbarThumb(Window);
    EraseOverviewViewportOutline(OverviewMapFormPtr);
    ScrollMainMapViewport(0, ScrollDelta, Window);
    DrawOverviewViewportOutline(OverviewMapFormPtr);
    TControl__Refresh(OverviewMapFormPtr->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040d92 */
/* the pressed arrow on the scrollbar image, at its near or far end */
#define DRAW_PRESSED_ARROW(Bitmap, Scrollbar, Left, Top)                                                               \
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap));                                                         \
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Scrollbar));                                                  \
    BitBlt(DestinationDC, Left, Top, SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS, SourceDC, 0, 0, SRCCOPY)
/* AnimationsTimer.Tag: the scroll the timer repeats */
#define REPEAT_SCROLL(Direction) COMPONENT_TAG(MainScreenFormPtr->AnimationsTimer) = Direction
#ifdef HD
/* ADD 20 SUBTRACT 1 */
#endif
void THauptschirm__NSScrollMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Shift == 8) { /* only ssLeft */
        if (Y FIRST_ARROW) {
            DRAW_PRESSED_ARROW(UpPressedBitmap, Self->NSScrollbild, 0, 0);
            Self->UpArrowPressed = 1;
            TControl__Refresh(Self->NSScrollbild);
            StepVerticalMapScrollbar(-1, Self);
            REPEAT_SCROLL(1);
        } else if (TRACK_LENGTH(Self->NSScrollbild, Height) - SCROLL_ARROW_PIXELS <= Y) {
            DRAW_PRESSED_ARROW(DownPressedBitmap, Self->NSScrollbild, 0,
                               TRACK_LENGTH(Self->NSScrollbild, Height) - SCROLL_ARROW_PIXELS);
            Self->DownArrowPressed = 1;
            TControl__Refresh(Self->NSScrollbild);
            StepVerticalMapScrollbar(1, Self);
            REPEAT_SCROLL(4);
        } else if (Y < VerticalMapScrollbarThumbY(Self)) {
            StepVerticalMapScrollbar(-16, Self);
            REPEAT_SCROLL(2);
        } else if (Y > VerticalMapScrollbarThumbY(Self) + LAST_THUMB_PIXEL) {
            StepVerticalMapScrollbar(16, Self);
            REPEAT_SCROLL(3);
        } else {
            Self->VerticalThumbGrabOffset = Y - VerticalMapScrollbarThumbY(Self);
            Self->VerticalThumbDragging = 1;
            Self->PreviousThumbOffset = Y - Self->VerticalThumbGrabOffset;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00040fa2 */
/* Delphi THauptschirm.NSScrollbildMouseMove; shortened like UeberschriftMove */
#define TRACK_HEIGHT Self->NSScrollbild->Control.Height
void THauptschirm__NSScrollbildMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
#ifdef HD
    int32_t Unused;
    (void)Unused;
    if ((Shift & 8) != 0 && Self->VerticalThumbDragging != 0) /* ssLeft */
        StepVerticalMapScrollbar(HDDragDelta(Y - Self->VerticalThumbGrabOffset,
                                             TRACK_LENGTH(Self->NSScrollbild, Height), Self->VerticalMinimum,
                                             Self->VerticalMaximum, Self->VerticalPosition),
                                 Self);
#else
    int32_t ThumbOffset;
    if ((Shift & 8) != 0 && Self->VerticalThumbDragging != 0 && Y > 16 && TRACK_HEIGHT - 16 > Y) { /* ssLeft */
        ThumbOffset = Y - Self->VerticalThumbGrabOffset;
        if (ThumbOffset < 0)
            ThumbOffset = 0;
        else if (ThumbOffset > TRACK_HEIGHT - 14)
            ThumbOffset = TRACK_HEIGHT - 14;
        StepVerticalMapScrollbar((((TRACK_HEIGHT - 47) / 2) + (ThumbOffset - Self->PreviousThumbOffset) *
                                                                  (Self->VerticalMaximum - Self->VerticalMinimum)) /
                                     (TRACK_HEIGHT - 48),
                                 Self);
        Self->PreviousThumbOffset = ThumbOffset;
    }
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000410b6 */
void THauptschirm__NSScrollBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Self->DownArrowPressed != 0) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(VerticalTrackBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->NSScrollbild));
        BitBlt(DestinationDC, 0, TRACK_LENGTH(Self->NSScrollbild, Height) - SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS,
               SCROLL_ARROW_PIXELS, SourceDC, 0, TRACK_LENGTH(Self->NSScrollbild, Height) - SCROLL_ARROW_PIXELS,
               SRCCOPY);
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
void InitializeHorizontalMapScrollbar(int Left, int Top, int Width, int Height, THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    TControl__SetLeft(Left, MainScreenFormPtr->WOScrollbild);
    TControl__SetTop(Top, MainScreenFormPtr->WOScrollbild);
    TControl__SetWidth(Width, MainScreenFormPtr->WOScrollbild);
    TControl__SetHeight(Height, MainScreenFormPtr->WOScrollbild);
#ifdef HD
    FitStrip(HorizontalTrackBitmap, Width, SCROLL_ARROW_PIXELS, SCROLL_ARROW_PIXELS);
#endif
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
int32_t HorizontalMapScrollbarThumbX(THauptschirm *Window)
{
    int32_t Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition;
    Minimum = Window->HorizontalMinimum;
    Maximum = Window->HorizontalMaximum;
    Position = Window->HorizontalPosition;
    ArrowSize = SCROLL_ARROW_PIXELS;
#ifdef HD
    TravelExtent = TRACK_LENGTH(Window->WOScrollbild, Width) - TRACK_INSET + ArrowSize;
#else
    TravelExtent = Window->WOScrollbild->Control.Width - SCROLL_ARROW_PIXELS - THUMB_TRAVEL_INSET;
#endif
    ThumbPosition =
        ((Position - Minimum) * (TravelExtent - ArrowSize) + (Maximum - Minimum) * ArrowSize) / (Maximum - Minimum);
    return ThumbPosition;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004137c */
void DrawHorizontalMapScrollbarThumb(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ThumbBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->WOScrollbild));
    BitBlt(DestinationDC, HorizontalMapScrollbarThumbX(Window), 0, 20, 16, SourceDC, 0, 0, SRCAND);
    BitBlt(DestinationDC, HorizontalMapScrollbarThumbX(Window), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
    TControl__Refresh(Window->WOScrollbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041413 */
void RestoreHorizontalMapScrollbarBackground(THauptschirm *Window)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(HorizontalTrackBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->WOScrollbild));
    BitBlt(DestinationDC, HorizontalMapScrollbarThumbX(Window), 0, 20, 16, SourceDC,
           HorizontalMapScrollbarThumbX(Window), 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004147f */
void StepHorizontalMapScrollbar(int Delta, THauptschirm *Window)
{
    int NewPosition, ScrollDelta;
    NewPosition = Window->HorizontalPosition + Delta;
    if (NewPosition < Window->HorizontalMinimum)
        NewPosition = Window->HorizontalMinimum;
    else if (NewPosition > Window->HorizontalMaximum)
        NewPosition = Window->HorizontalMaximum;
    ScrollDelta = NewPosition - Window->HorizontalPosition;
#ifdef HD
    if (ScrollDelta == 0)
        return;
#endif
    RestoreHorizontalMapScrollbarBackground(Window);
    Window->HorizontalPosition = NewPosition;
    DrawHorizontalMapScrollbarThumb(Window);
    EraseOverviewViewportOutline(OverviewMapFormPtr);
    ScrollMainMapViewport(ScrollDelta, 0, Window);
    DrawOverviewViewportOutline(OverviewMapFormPtr);
    TControl__Refresh(OverviewMapFormPtr->MapImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004151a */
#ifdef HD
/* ADD 20 SUBTRACT 1 */
#endif
void THauptschirm__WOScrollMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Shift == 8) { /* only ssLeft */
        if (X FIRST_ARROW) {
            DRAW_PRESSED_ARROW(LeftScrollPressedBitmap, Self->WOScrollbild, 0, 0);
            Self->LeftArrowPressed = 1;
            TControl__Refresh(Self->WOScrollbild);
            StepHorizontalMapScrollbar(-1, Self);
            REPEAT_SCROLL(5);
        } else if (TRACK_LENGTH(Self->WOScrollbild, Width) - SCROLL_ARROW_PIXELS <= X) {
            DRAW_PRESSED_ARROW(RightScrollPressedBitmap, Self->WOScrollbild,
                               TRACK_LENGTH(Self->WOScrollbild, Width) - SCROLL_ARROW_PIXELS, 0);
            Self->RightArrowPressed = 1;
            TControl__Refresh(Self->WOScrollbild);
            StepHorizontalMapScrollbar(1, Self);
            REPEAT_SCROLL(8);
        } else if (X < HorizontalMapScrollbarThumbX(Self)) {
            StepHorizontalMapScrollbar(-18, Self);
            REPEAT_SCROLL(6);
        } else if (X > HorizontalMapScrollbarThumbX(Self) + LAST_THUMB_PIXEL) {
            StepHorizontalMapScrollbar(18, Self);
            REPEAT_SCROLL(7);
        } else {
            Self->HorizontalThumbGrabOffset = X - HorizontalMapScrollbarThumbX(Self);
            Self->HorizontalThumbDragging = 1;
            Self->PreviousThumbOffset = X - Self->HorizontalThumbGrabOffset;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004172a */
/* Delphi THauptschirm.WOScrollbildMouseMove; shortened like UeberschriftMove */
#define TRACK_WIDTH Self->WOScrollbild->Control.Width
#ifndef HD
/* FRAME 4 */
#endif
void THauptschirm__WOScrollbildMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
#ifdef HD
    int32_t Unused;
    (void)Unused;
    if ((Shift & 8) != 0 && Self->HorizontalThumbDragging != 0) /* ssLeft */
        StepHorizontalMapScrollbar(HDDragDelta(X - Self->HorizontalThumbGrabOffset,
                                               TRACK_LENGTH(Self->WOScrollbild, Width), Self->HorizontalMinimum,
                                               Self->HorizontalMaximum, Self->HorizontalPosition),
                                   Self);
#else
    int ThumbOffset;
    if ((Shift & 8) != 0 && Self->HorizontalThumbDragging != 0 && X > 16 && TRACK_WIDTH - 16 > X) { /* ssLeft */
        ThumbOffset = X - Self->HorizontalThumbGrabOffset;
        if (ThumbOffset < 0)
            ThumbOffset = 0;
        else if (ThumbOffset > TRACK_WIDTH - 14)
            ThumbOffset = TRACK_WIDTH - 14;
        StepHorizontalMapScrollbar(
            (((TRACK_WIDTH - 47) / 2) +
             (ThumbOffset - Self->PreviousThumbOffset) * (Self->HorizontalMaximum - Self->HorizontalMinimum)) /
                (TRACK_WIDTH - 48),
            Self);
        Self->PreviousThumbOffset = ThumbOffset;
    }
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004181f */
void THauptschirm__WOScrollBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    uint16_t SourceDC, DestinationDC;
    if (Self->RightArrowPressed != 0) {
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(HorizontalTrackBitmap));
        DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->WOScrollbild));
        BitBlt(DestinationDC, TRACK_LENGTH(Self->WOScrollbild, Width) - SCROLL_ARROW_PIXELS, 0, SCROLL_ARROW_PIXELS,
               SCROLL_ARROW_PIXELS, SourceDC, TRACK_LENGTH(Self->WOScrollbild, Width) - SCROLL_ARROW_PIXELS, 0,
               SRCCOPY);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041984 */
/* IF CHAIN */
#ifdef HD
/* FRAME 20 */
#endif
void THauptschirm__HauptbildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    TPoint CursorPos;
#ifdef HD
    int32_t PanX, StepX, PanY, StepY; /* what Delphi divides in its Extended format */
#endif
    if (Shift == 0)
        Self->HasPointerShiftState = 0;
    else
        Self->HasPointerShiftState = 1;
    PointerMouseX = MAP_POSITION(X);
    PointerMouseY = MAP_POSITION(Y);
    if (Shift == 8) { /* only ssLeft */
        ApplySelectedMapTool();
        switch (ActiveMapToolMode) {
            case 16:
                BeginConstructionLineDrag();
                break;
            case 22:
                InfoBoxLatched = 0;
                ShowInfoBoxAtCursor(Self);
                break;
        }
    } else if (Shift == 72) { /* ssLeft, ssDouble */
        switch (ActiveMapToolMode) {
            case 22:
                InfoBoxLatched = 1;
                ShowInfoBoxAtCursor(Self);
                break;
        }
    } else if (Shift == 16) { /* only ssRight */
        Self->MapPanAnchor.X =
            MainScreenFormPtr->Form.Left + Self->Hauptbild->Control.Left + Self->Hauptbild->Control.Width / 2;
        Self->MapPanAnchor.Y =
            MainScreenFormPtr->Form.Top + Self->Hauptbild->Control.Top + Self->Hauptbild->Control.Height / 2;
        GetCursorPos(&CursorPos);
        EraseOverviewViewportOutline(OverviewMapFormPtr);
#ifdef HD
        ScrollMainMapViewport(ROUND((double)(PanX = CursorPos.X - Self->MapPanAnchor.X) / (StepX = 32 * MapScale)),
                              ROUND((double)(PanY = CursorPos.Y - Self->MapPanAnchor.Y) / (StepY = 16 * MapScale)),
                              Self);
#else
        ScrollMainMapViewport((-Self->MapPanAnchor.X + CursorPos.X) / 32, (-Self->MapPanAnchor.Y + CursorPos.Y) / 18,
                              Self);
#endif
        DrawOverviewViewportOutline(OverviewMapFormPtr);
        TControl__Refresh(OverviewMapFormPtr->MapImage);
        RefreshMainMapScrollbars(Self);
    } else
        TControl__SetCursor(0, Self->Hauptbild); /* crDefault */
}
#endif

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
    MouseX = MAP_POSITION(X);
    MouseY = MAP_POSITION(Y);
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
#ifdef HD
    if (MapScale > 1 && ActiveMapToolMode == 16 && Button == 0 && DragPreviewActiveFlag != 0)
        ReadCursorMapCell(&DragPreviewEndX);
#endif
    switch (ActiveMapToolMode) {
        case 16:
            if (Button == 0)
                PlaceSelectedConstructionLine();
            break;
        case 22:
            if (InfoBoxLatched == 0)
                HideMainInfoBox(Self);
            break;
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
    TForm__SetClientHeight(COLLAPSED_HEIGHT, MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041bd9 */
/* Delphi THauptschirm.UeberschriftbildMouseMove; shortened like ...MouseDown (Borland keeps 31 characters) */
void THauptschirm__UeberschriftMove(TObject Sender, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if ((Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft(MinInt32(DisplayWidth - MainScreenFormPtr->Form.Width,
                                   MaxInt32(0, WindowDragCursor.X - WindowDragOffset.X)),
                          MainScreenFormPtr);
        TControl__SetTop(MinInt32(DisplayHeight - MainScreenFormPtr->Form.Height,
                                  MaxInt32(0, WindowDragCursor.Y - WindowDragOffset.Y)),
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
#endif

#ifdef HD
/* Windows could not allocate the map bitmaps. Try a smaller /size. */
extern char NEAR MapBitmapsMessage[];
extern char NEAR MapBitmapsTitle[]; /* Holiday Island Plus */
#endif

#if defined(SPLICE) && defined(HD)
/* the even number of cells a map larger or smaller than the original's shows more, on each side */
int ViewportInset(int Delta, int PairSize)
{
    int Result;
    if (Delta < 0)
        Result = -((PairSize / 2 - 1 - Delta) / PairSize) * 2;
    else
        Result = (PairSize / 2 + Delta) / PairSize * 2;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041ce9 */
/* the middle of the screen, less half the window */
#ifdef HD
#define CENTERED(ScreenSize, WindowSize) (((ScreenSize) - (WindowSize)) / 2)
#define WINDOW_WIDTH ScreenWidth
#define WINDOW_HEIGHT ScreenHeight
#else
#define CENTERED(ScreenSize, WindowSize) ((ScreenSize) / 2 - (WindowSize) / 2)
#define WINDOW_WIDTH MainControlLayoutRows[WINDOW_ROW].Width
#define WINDOW_HEIGHT MainControlLayoutRows[WINDOW_ROW].Height
#endif
void ApplyMainWindowLayout(void *Window)
{
#ifdef HD
    int ScreenWidth, ScreenHeight, MapPixelWidth, MapPixelHeight;
    void *With;
    ScreenWidth = WindowWidth;
    ScreenHeight = WindowHeight;
    MapPixelWidth = ScreenWidth - UI_PIXELS(16);
    MapPixelHeight = ScreenHeight - UI_PIXELS(75);
    HDMapWidth = (MapPixelWidth + MapScale - 1) / MapScale;
    HDMapHeight = (MapPixelHeight + MapScale - 1) / MapScale;
    HDLastColumn = (HDMapWidth - 1) / 32;
    HDColumnInset = ViewportInset(HDMapWidth - 624, 128);
    HDRowInset = ViewportInset(HDMapHeight - 404, 64);
    MainControlLayoutRows[WINDOW_ROW].Width = ScreenWidth;
    MainControlLayoutRows[WINDOW_ROW].Height = ScreenHeight;
    MainControlLayoutRows[HEADING_IMAGE_ROW].Left = UI_PIXELS(16);
    MainControlLayoutRows[HEADING_IMAGE_ROW].Width = ScreenWidth / UIScale - 32;
    MainControlLayoutRows[INFO_STRIP_ROW].Top = UI_PIXELS(16);
    MainControlLayoutRows[INFO_STRIP_ROW].Width = ScreenWidth / UIScale;
    MainControlLayoutRows[BUTTON_IMAGE_ROW].Left = (ScreenWidth - UI_PIXELS(640)) / 2;
    MainControlLayoutRows[BUTTON_IMAGE_ROW].Top = UI_PIXELS(34);
    MainControlLayoutRows[MAIN_MAP_IMAGE_ROW].Top = UI_PIXELS(59);
    MainControlLayoutRows[MAIN_MAP_IMAGE_ROW].Width = MapPixelWidth;
    MainControlLayoutRows[MAIN_MAP_IMAGE_ROW].Height = MapPixelHeight;
    MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Top = UI_PIXELS(59);
    MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Left = MapPixelWidth;
    MainControlLayoutRows[VERTICAL_SCROLLBAR_ROW].Height = MapPixelHeight / UIScale;
    MainControlLayoutRows[STATUS_STRIP_ROW].Top = ScreenHeight - UI_PIXELS(16);
    MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Top = ScreenHeight - UI_PIXELS(16);
    MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Left = UI_PIXELS(MainControlLayoutRows[STATUS_STRIP_ROW].Width);
    MainControlLayoutRows[HORIZONTAL_SCROLLBAR_ROW].Width =
        MapPixelWidth / UIScale - MainControlLayoutRows[STATUS_STRIP_ROW].Width;
    MainControlLayoutRows[COMPASS_BUTTON_ROW].Left = MapPixelWidth;
    MainControlLayoutRows[COMPASS_BUTTON_ROW].Top = ScreenHeight - UI_PIXELS(16);
    With = DisabledButtonBitmap;
    TControl__SetColor(GetPixel(TCanvas__GetHandle(TBitmap__GetCanvas(With)), TGraphic__GetWidth(With) - 1,
                                TGraphic__GetHeight(With) / 2),
                       Window);
#endif
    TControl__SetWidth(MainControlLayoutRows[WINDOW_ROW].Width, Window);
    TControl__SetLeft(CENTERED(DisplayWidth, WINDOW_WIDTH), Window);
    TControl__SetTop(CENTERED(DisplayHeight, WINDOW_HEIGHT), Window);
    ApplyMainControlLayoutRow(MainScreenFormPtr->Ueberschriftbild, HEADING_IMAGE_ROW);
    ApplyMainControlLayoutRow(MainScreenFormPtr->InfoImage, INFO_STRIP_ROW);
    ApplyMainControlLayoutRow(MainScreenFormPtr->ButtonImage, BUTTON_IMAGE_ROW);
    ApplyMainControlLayoutRow(MainScreenFormPtr->Hauptbild, MAIN_MAP_IMAGE_ROW);
#ifdef HD
    TRY
    {
        BindMapImage(((THauptschirm *)Window)->Hauptbild);
        With = SceneBackgroundBitmap;
        TGraphic__SetWidth(MAP_PIXELS(HDMapWidth), With);
        TGraphic__SetHeight(MAP_PIXELS(HDMapHeight), With);
        MapBackgroundDC = TCanvas__GetHandle(TBitmap__GetCanvas(With));
        With = (void *)((THauptschirm *)Window)->Hauptbild;
        /* TImage.Canvas creates the bitmap at the control's current size */
        if (MapScale > 1)
            TControl__SetBounds(((TControlFields *)With)->Left, ((TControlFields *)With)->Top, MAP_PIXELS(HDMapWidth),
                                MAP_PIXELS(HDMapHeight), With);
        MainMapCanvasHandle = TCanvas__GetHandle(TImage__GetCanvas(With));
        if (MapScale > 1)
            TControl__SetBounds(((TControlFields *)With)->Left, ((TControlFields *)With)->Top, MapPixelWidth,
                                MapPixelHeight, With);
    }
    EXCEPT
    {
        MessageBox(0, MapBitmapsMessage, MapBitmapsTitle, MB_OK);
        Halt(1);
    }
    END_EXCEPT
#endif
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
#ifdef HD
#define HEADING_FILE Shared.Temp
#else
#define HEADING_FILE Temp
#endif
void RestoreMainWindowImageStrips(THauptschirm *Window)
{
#ifdef HD
    union {
        uint8_t Temp[256];
        struct {
            uint8_t Fill[252];
            TImageFields *With; /* with Window.Ueberschriftbild */
        } Tail;
    } Shared;
    FitStrip(InfoStripBackgroundBitmap, Window->InfoImage->Control.Width, 128, 128);
#else
    uint8_t Temp[256];
#endif
    RestoreInfoImageStrip(0, Window->InfoImage->Control.Width);
    RestoreStatusImageStrip(0, Window->Statusimage->Control.Width);
    PStrLoad(HEADING_FILE, BitmapDirectory);
    /* menulei3.bmp, a literal Delphi stores in the code segment; offset copied from the original */
    PStrCat(HEADING_FILE, CODE_LITERAL(0x1DE6));
    TPicture__LoadFromFile(HEADING_FILE, Window->Ueberschriftbild->Picture);
#ifdef HD
    Shared.Tail.With = Window->Ueberschriftbild;
    FitStrip(PICTURE_GRAPHIC(Shared.Tail.With->Picture), Shared.Tail.With->Control.Width, 84, 84);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041e4f */
#ifdef HD
#define MAIN_WINDOW_TITLE (TApplication__GetTitle(Temp, Application), Temp)
#else
#define MAIN_WINDOW_TITLE CommonCaptionsPtr[0]
#endif
void DrawMainWindowHeading(TObject UnusedWindow)
{
#ifdef HD
    uint8_t Temp[256];
#endif
    DrawBitmapText(MainScreenFormPtr->Ueberschriftbild, 1, 0, 1, HeadingRowWidth, 1, 1, MAIN_WINDOW_TITLE);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00041e9b */
/* a control's edges on the screen: the window's place plus the panel image's place in it */
#define PANEL_LEFT(Panel) ((Panel)->Control.Left + F.Tail.With->Left)
#define PANEL_TOP(Panel) (F.Tail.With->Top + (Panel)->Control.Top)
#define FINANCE_PANEL ((TImageFields *)((TFinanceWindowState *)F.Tail.With)->Menu)
#define FINANCE_BOUNDS ((TFinanceWindowState *)F.Tail.With)->ItemBounds[FinanceItem]
#define OVERVIEW_PANEL ((TImageFields *)((TOverviewWindowView *)F.Tail.With)->MenuImage)
#define OVERVIEW_BOUNDS                                                                                                \
    ((TOverviewWindowView *)F.Tail.With)                                                                               \
        ->LayoutControlBounds[((TOverviewWindowView *)F.Tail.With)->LayoutIndex][OverviewItem]
#define HAS_FOCUS(Window) (TWinControl__Focused(Window) || TWinControl__Focused(ContextHintFormPointer))
#define IS_PREVIEW_MODE                                                                                                \
    ((ActiveMapToolMode <= 21 && ActiveMapToolMode >= 8) || ActiveMapToolMode == 6 || ActiveMapToolMode == 7)
#define SHAKE(Edge) (MainScreenControl->Edge + (uint32_t)Random(7) - 3)
#ifdef HD
#define PANEL_POSITION(Pixels) ((Pixels) / UIScale)
#define IN_BUTTON_ROW_HEIGHT                                                                                           \
    (CursorPos.Y >= Self->Form.Top + Self->ButtonImage->Control.Top &&                                                 \
     CursorPos.Y < Self->Form.Top + Self->Hauptbild->Control.Top)
#define IN_BUTTON_ROW_WIDTH                                                                                            \
    (CursorPos.X >= Self->Form.Left + Self->ButtonImage->Control.Left &&                                               \
     CursorPos.X < Self->Form.Left + Self->ButtonImage->Control.Left + Self->ButtonImage->Control.Width)
#define MODE_BUTTON_LEFT (UI_PIXELS(ModeBarBounds[MainMenuItem][0]) + Self->Form.Left + Self->ButtonImage->Control.Left)
#define MAP_TOP Self->Hauptbild->Control.Top
#else
#define PANEL_POSITION(Pixels) (Pixels)
/* 34 and 59: the top and bottom of the button row */
#define IN_BUTTON_ROW_HEIGHT (Self->Form.Top + 34 <= CursorPos.Y && Self->Form.Top + 59 >= CursorPos.Y)
#define IN_BUTTON_ROW_WIDTH (CursorPos.X >= Self->Form.Left && Self->Form.Left + Self->Form.Width >= CursorPos.X)
#define MODE_BUTTON_LEFT (ModeBarBounds[MainMenuItem][0] + Self->Form.Left)
#define MAP_TOP 59
#endif
void THauptschirm__AnimationsTimerTimer(TObject Sender, THauptschirm *Self)
{
    uint16_t Unused3;
    int8_t FinanceItem, OverviewItem, MainMenuItem;
    TPoint CursorPos;
    uint8_t Found;
#ifdef HD
    long double TickStarted;
#endif
    union { /* the original reuses the string's frame bytes */
        uint8_t Temp[256];
        struct {
            uint8_t Fill[252];
            TControlFields *With; /* with FinanceMenuFormPtr^, then with OverviewMapFormPtr^ */
        } Tail;
    } F;
#ifdef HD
    TickStarted = Milliseconds();
#endif
    (void)Unused3;
    EnableGameWindowsIfUnblocked();
    if ((int)StatusMessageTicks > 0) {
        StatusMessageTicks--;
        if (StatusMessageTicks == 0)
            DrawStatusText(CODE_LITERAL(0x1E7D)); /* ' ' */
    }
    if (GameFeatureFlags[0] != 0) {
        Found = 0;
        F.Tail.With = (TControlFields *)FinanceMenuFormPtr;
        if (HAS_FOCUS(F.Tail.With) && ((TFormFields *)F.Tail.With)->Enabled != 0 &&
            FinanceMenuFormPtr->TitleDoubleClick == 0) {
            GetCursorPos(&CursorPos);
            for (FinanceItem = 9; FinanceItem <= 14; FinanceItem++) {
                if (HitTestFinanceItem(PANEL_POSITION(CursorPos.X - PANEL_LEFT(FINANCE_PANEL)),
                                       PANEL_POSITION(CursorPos.Y - PANEL_TOP(FINANCE_PANEL)), FinanceItem,
                                       (TFinanceWindowState *)F.Tail.With) != 0) {
                    ShowContextHint(UI_PIXELS(FINANCE_BOUNDS.Left) + FINANCE_PANEL->Control.Left + F.Tail.With->Left,
                                    UI_PIXELS(FINANCE_BOUNDS.Bottom) + F.Tail.With->Top + FINANCE_PANEL->Control.Top,
                                    FinanceItemHints[FinanceItem], ContextHintFormPointer);
                    TWinControl__SetFocus(F.Tail.With);
                    Found = 1;
                    break;
                }
            }
        }
        F.Tail.With = (TControlFields *)OverviewMapFormPtr;
        if (HAS_FOCUS(F.Tail.With) && ((TFormFields *)F.Tail.With)->Enabled != 0 &&
            OverviewMapFormPtr->HeadingDoubleClick == 0) {
            GetCursorPos(&CursorPos);
            for (OverviewItem = 16; OverviewItem <= 20; OverviewItem++) {
                if (HitTestOverviewControl(PANEL_POSITION(CursorPos.X - PANEL_LEFT(OVERVIEW_PANEL)),
                                           PANEL_POSITION(CursorPos.Y - PANEL_TOP(OVERVIEW_PANEL)), OverviewItem,
                                           (TOverviewWindowView *)F.Tail.With) != 0) {
                    ShowContextHint(UI_PIXELS(OVERVIEW_BOUNDS.Left) + OVERVIEW_PANEL->Control.Left + F.Tail.With->Left,
                                    UI_PIXELS(OVERVIEW_BOUNDS.Bottom) + F.Tail.With->Top + OVERVIEW_PANEL->Control.Top,
                                    OverviewItemHints[OverviewItem], ContextHintFormPointer);
                    TWinControl__SetFocus(F.Tail.With);
                    Found = 1;
                    break;
                }
            }
        }
        if (HAS_FOCUS(Self) && Self->Form.Enabled != 0 && Self->TitleDoubleClick == 0) {
            GetCursorPos(&CursorPos);
            if (IN_BUTTON_ROW_HEIGHT) {
                if (IN_BUTTON_ROW_WIDTH) {
                    MainMenuItem = GetMainMenuItemUnderCursor();
                    if (MainMenuItem != NO_MAIN_MENU_ITEM) {
                        ShowContextHint(MODE_BUTTON_LEFT, Self->Form.Top + MAP_TOP, MainMenuItemHints[MainMenuItem],
                                        ContextHintFormPointer);
                        TWinControl__SetFocus(Self);
                        Found = 1;
                    }
                }
            }
        }
        if (Found == 0)
            CollapseControlHeight(ContextHintFormPointer);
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
        if (Self->CalendarTicks >= GameSpeedPeriod * 6) {
            Self->CalendarTicks = 0;
            AdvanceCalendarDay(GameCalendar);
            DrawRightInfoText((FormatCalendarDate(F.Temp, GameCalendar), F.Temp));
            UpdateMidiPlayback();
        }
        if (Self->AccountingTicks >= GameSpeedPeriod * 1) {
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
#ifdef HD
    CountFrame(Milliseconds() - TickStarted);
#endif
}
#undef PANEL_POSITION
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
void InitializeMainWindowControls(THauptschirm *Window)
{
    void *With;
    uint8_t Temp[252];
    Window->HorizontalThumbDragging = 0;
    Window->VerticalThumbDragging = 0;
    Window->LeftArrowPressed = 0;
    Window->RightArrowPressed = 0;
    Window->UpArrowPressed = 0;
    Window->DownArrowPressed = 0;
    TControl__SetHeight(0, Window);
    ApplyMainWindowLayout(Window);
    RestoreMainWindowImageStrips(Window);
#ifdef HD
    With = Window;
    PrepareScaledBitmap(((THauptschirm *)With)->Ueberschriftbild);
    PrepareScaledBitmap(((THauptschirm *)With)->InfoImage);
    PrepareScaledBitmap(((THauptschirm *)With)->Statusimage);
#endif
    DrawMainWindowHeading(Window);
    Window->ScrollCoordinateX = 240;
    Window->ScrollCoordinateY = 237;
    SetViewportOriginFromScrollCoordinates(Window);
    SetVerticalMapScrollbarRange(0, 476, Window->ScrollCoordinateY, Window);
    SetHorizontalMapScrollbarRange(0, 481, Window->ScrollCoordinateX, Window);
    RedrawModeButtons();
    CREATE_BITMAP(Window->CompassBitmap);
    CREATE_BITMAP(Window->PressedCompassBitmap);
    LOAD_BITMAP(Temp, CODE_LITERAL(0x24CE), Window->CompassBitmap);        /* kompkn.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x24D9), Window->PressedCompassBitmap); /* kompknpr.bmp */
    TBitmapToggle__Initialize(&Window->CompassBitmap, &Window->PressedCompassBitmap, NO_CAPTION, 0, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TMainCompassToggle_VMT), &Window->MainCompassToggle);
    VMT_METHOD(TDrawMethod, Window->MainCompassToggle.Label.Control, VMT_ENABLE)(Window->eckimage,
                                                                                 &Window->MainCompassToggle);
    With = (void *)Window->CloseBild;
    TControl__SetHeight(16, With);
    TControl__SetWidth(16, With);
    TControl__SetLeft(0, With);
    TControl__SetTop(0, With);
    With = (void *)Window->Kleinbild;
    TControl__SetHeight(16, With);
    TControl__SetWidth(16, With);
#ifdef HD
    TControl__SetLeft(MainControlLayoutRows[COMPASS_BUTTON_ROW].Left, With);
#else
    TControl__SetLeft(624, With);
#endif
    TControl__SetTop(0, With);
    CREATE_BITMAP(Window->MinimizeBitmap);
    CREATE_BITMAP(Window->PressedMinimizeBitmap);
    LOAD_BITMAP(Temp, CODE_LITERAL(0x24E7), Window->MinimizeBitmap);        /* minimize.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x24F4), Window->PressedMinimizeBitmap); /* minimizp.bmp */
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TMainCloseButton_VMT), &Window->MainCloseButton);
    VMT_METHOD(TDrawMethod, Window->MainCloseButton.Control, VMT_ENABLE)(Window->CloseBild, &Window->MainCloseButton);
    TBitmapButton__Initialize(&Window->MinimizeBitmap, &Window->PressedMinimizeBitmap, NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TMainMinimizeButton_VMT), &Window->MainMinimizeButton);
    VMT_METHOD(TDrawMethod, Window->MainMinimizeButton.Control, VMT_ENABLE)(Window->Kleinbild,
                                                                            &Window->MainMinimizeButton);
#ifdef HD
    With = Window;
    ScaleImage(((THauptschirm *)With)->Ueberschriftbild);
    ScaleImage(((THauptschirm *)With)->InfoImage);
    ScaleImage(((THauptschirm *)With)->ButtonImage);
    ScaleImage(((THauptschirm *)With)->Statusimage);
    ScaleImage(((THauptschirm *)With)->NSScrollbild);
    ScaleImage(((THauptschirm *)With)->WOScrollbild);
    ScaleImage(((THauptschirm *)With)->eckimage);
    ScaleImage(((THauptschirm *)With)->CloseBild);
    ScaleImage(((THauptschirm *)With)->Kleinbild);
#endif
    TForm__Show(Window);
    TControl__Repaint(Window);
    TControl__Repaint(Window->Hauptbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004283b */
void ActivateMainWindowAfterStartup(THauptschirm *Window)
{
#ifdef HD
    THauptschirm *With; /* with Window */
    TControl__Hide(BackgroundFormPtr);
    With = Window;
    TControl__SetBounds(With->Form.Left, With->Form.Top, MainControlLayoutRows[WINDOW_ROW].Width,
                        MainControlLayoutRows[WINDOW_ROW].Height, With);
    TControl__SetLeft(With->Form.Left + With->Form.Width - CompassFormPtr->Form.Width, CompassFormPtr);
    TControl__SetTop(With->Form.Top, CompassFormPtr);
    TControl__SetLeft(With->Form.Left + With->Form.Width - BuildMenuFormPtr->Form.Width - 1, BuildMenuFormPtr);
    TControl__SetTop(With->Form.Top + With->Hauptbild->Control.Top, BuildMenuFormPtr);
#endif
    RestoreGameWindowsOnActivate = 1;
    TTimer__SetEnabled(1, Window->AnimationsTimer);
#ifdef HD
    TControl__BringToFront(Window);
#else
    TControl__SetHeight(TitleRowHeight, Window);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00042866 */
void THauptschirm__FormShow(TObject Sender, THauptschirm *Self)
{
    int32_t SavedTag;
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
#ifdef HD
    if (Shift == CTRL_KEY && *Key == VK_F8) {
        TogglePerformanceView(Self->Hauptbild);
        return;
    }
#endif
    if (Shift == 0 || Shift == SHIFT_KEY) {
        switch (*Key) {
            case VK_ESCAPE:
            case 'Q':
                if (EndFormPtr->QuitInProgress == 0)
                    TForm__Show(EndFormPtr);
                break;
            case '1':
            case 'D':
                TOGGLE(0);
                break;
            case '2':
            case VK_PAUSE:
            case 'P':
                TOGGLE(1);
                break;
            case '3':
            case 'O':
                TOGGLE(2);
                break;
            case '4':
            case 'N':
                TOGGLE(3);
                break;
            case '5':
            case 'G':
                TOGGLE(4);
                break;
            case '6':
            case 'U':
            case VK_U_UMLAUT:
                TOGGLE(5);
                break;
            case '7':
            case 'H':
                TOGGLE(6);
                break;
            case '8':
            case 'S':
                TOGGLE(7);
                break;
            case '9':
            case 'A':
                TOGGLE(8);
                break;
            case '0':
            case 'Y':
                TOGGLE(21);
                break;
            case VK_SHARP_S:
            case 'I':
                TOGGLE(22);
                break;
            case VK_F1:
                TOGGLE(9);
                break;
            case VK_F2:
#ifdef ENGLISH
                if (ScenarioIndex != 10)
#endif
                    TOGGLE(10);
                break;
            case VK_F3:
                TOGGLE(11);
                break;
            case VK_F4:
                TOGGLE(12);
                break;
            case VK_F5:
                TOGGLE(13);
                break;
            case VK_F6:
                TOGGLE(14);
                break;
            case VK_F7:
                TOGGLE(15);
                break;
            case VK_F8:
                TOGGLE(16);
                break;
            case VK_F9:
                TOGGLE(17);
                break;
            case VK_F10:
                TOGGLE(18);
                break;
            case VK_F11:
                TOGGLE(19);
                break;
            case VK_F12:
                TOGGLE(20);
                break;
            case VK_END:
            case VK_NUMPAD1:
                SCROLL(-2, 2);
                break;
            case VK_DOWN:
            case VK_NUMPAD2:
                SCROLL(0, 2);
                break;
            case VK_NEXT:
            case VK_NUMPAD3:
                SCROLL(2, 2);
                break;
            case VK_LEFT:
            case VK_NUMPAD4:
                SCROLL(-2, 0);
                break;
            case VK_RIGHT:
            case VK_NUMPAD6:
                SCROLL(2, 0);
                break;
            case VK_HOME:
            case VK_NUMPAD7:
                SCROLL(-2, -2);
                break;
            case VK_UP:
            case VK_NUMPAD8:
                SCROLL(0, -2);
                break;
            case VK_PRIOR:
            case VK_NUMPAD9:
                SCROLL(2, -2);
                break;
            case VK_INSERT:
            case VK_NUMPAD0:
                ROTATE(NextFacing);
                break;
            case VK_DELETE:
            case VK_DECIMAL:
                ROTATE(PreviousFacing);
                break;
        }
    } else if (Shift == CTRL_KEY) {
        switch (*Key) {
            case VK_END:
            case VK_NUMPAD1:
                SCROLL(-6, 6);
                break;
            case VK_DOWN:
            case VK_NUMPAD2:
                SCROLL(0, 6);
                break;
            case VK_NEXT:
            case VK_NUMPAD3:
                SCROLL(6, 6);
                break;
            case VK_LEFT:
            case VK_NUMPAD4:
                SCROLL(-6, 0);
                break;
            case VK_RIGHT:
            case VK_NUMPAD6:
                SCROLL(6, 0);
                break;
            case VK_HOME:
            case VK_NUMPAD7:
                SCROLL(-6, -6);
                break;
            case VK_UP:
            case VK_NUMPAD8:
                SCROLL(0, -6);
                break;
            case VK_PRIOR:
            case VK_NUMPAD9:
                SCROLL(6, -6);
                break;
        }
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            if (EndFormPtr->QuitInProgress == 0)
                TForm__Show(EndFormPtr);
        }
    } else if (Shift == (SHIFT_KEY | ALT_KEY | CTRL_KEY)) {
        switch (*Key) {
            case 'G':
                AdjustActorBalance(1000000000, 1);
                ScenarioStateFlags[1] = 1;
                break;
#ifndef ENGLISH
            case 'N':
                TTimer__SetInterval(MaxInt32(SHORTEST_ANIMATION_INTERVAL, TIMER_INTERVAL(Self->AnimationsTimer) - 10),
                                    Self->AnimationsTimer);
                break;
            case 'M':
                TTimer__SetInterval(MinInt32(LONGEST_ANIMATION_INTERVAL, TIMER_INTERVAL(Self->AnimationsTimer) + 10),
                                    Self->AnimationsTimer);
                break;
#endif
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043214 */
void THauptschirm__eckimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (ToggleSelectionAtPoint(X, Y, Self->eckimage, &Self->MainCompassToggle) != 0)
        TControl__Refresh(Self->eckimage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004324c */
void THauptschirm__CloseBildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainCloseButton.Control, VMT_MOUSE_DOWN)(X, Y, Self->CloseBild,
                                                                                  &Self->MainCloseButton))
        TControl__Refresh(Self->CloseBild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043286 */
void THauptschirm__CloseBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainCloseButton.Control, VMT_MOUSE_UP)(X, Y, Self->CloseBild,
                                                                                &Self->MainCloseButton))
        TControl__Refresh(Self->CloseBild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000432c0 */
void THauptschirm__KleinbildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainMinimizeButton.Control, VMT_MOUSE_DOWN)(X, Y, Self->Kleinbild,
                                                                                     &Self->MainMinimizeButton))
        TControl__Refresh(Self->Kleinbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000432fa */
void THauptschirm__KleinbildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainMinimizeButton.Control, VMT_MOUSE_UP)(X, Y, Self->Kleinbild,
                                                                                   &Self->MainMinimizeButton))
        TControl__Refresh(Self->Kleinbild);
}
#endif
