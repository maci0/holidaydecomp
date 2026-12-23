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
#include "render/graphics.h"
#include "ui/info_box.h"
#include "ui/compass.h"
#include "ui/end_menu.h"
#include "ui/top_menu.h"
#include "ui/overview_map.h"
#include "render/bitmap_controls.h"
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
    if (VMT_METHOD(TPointerMethod, Self->MainCloseButton.Control, 0x1C)(X, Y, *(TObject *)&Self->CloseBild,
                                                                        &Self->MainCloseButton))
        TControl__Refresh(Self->CloseBild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043286 */
void THauptschirm__CloseBildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainCloseButton.Control, 0x20)(X, Y, *(TObject *)&Self->CloseBild,
                                                                        &Self->MainCloseButton))
        TControl__Refresh(Self->CloseBild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000432c0 */
void THauptschirm__KleinbildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainMinimizeButton.Control, 0x1C)(X, Y, *(TObject *)&Self->Kleinbild,
                                                                           &Self->MainMinimizeButton))
        TControl__Refresh(Self->Kleinbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000432fa */
void THauptschirm__KleinbildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, THauptschirm *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->MainMinimizeButton.Control, 0x20)(X, Y, *(TObject *)&Self->Kleinbild,
                                                                           &Self->MainMinimizeButton))
        TControl__Refresh(Self->Kleinbild);
}
#endif
