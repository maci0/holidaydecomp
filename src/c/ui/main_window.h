/* main_window.h: routines of SCHIRM.PAS the C calls. */
#ifndef MAIN_WINDOW_H
#define MAIN_WINDOW_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* SCHIRM.THauptschirm. */
typedef struct THauptschirm {
    TFormFields Form;
    TImageFields *Ueberschriftbild, *ButtonImage, *Hauptbild, *NSScrollbild, *WOScrollbild;
    void *AnimationsTimer; /* TTimer */
    TImageFields *InfoImage, *Statusimage, *eckimage, *CloseBild, *Kleinbild;
    void *CompassBitmap, *PressedCompassBitmap, *MinimizeBitmap, *PressedMinimizeBitmap;
    int HorizontalThumbGrabOffset, VerticalThumbGrabOffset;
    int VerticalMaximum, VerticalMinimum, VerticalPosition;
    int HorizontalMaximum, HorizontalMinimum, HorizontalPosition;
    int32_t PreviousThumbOffset;
    uint8_t HorizontalThumbDragging, VerticalThumbDragging, LeftArrowPressed, RightArrowPressed;
    uint8_t UpArrowPressed, DownArrowPressed;
    TPoint MapPanAnchor; /* also read as one LongInt */
    uint16_t AccountingTicks, CalendarTicks;
    uint8_t TitleDoubleClick;
    TBitmapButton MainMinimizeButton; /* TMainMinimizeButton */
    TBitmapButton MainCloseButton;    /* TMainCloseButton */
    uint8_t HasPointerShiftState;
    int ScrollCoordinateX, ScrollCoordinateY;
    TBitmapToggle MainCompassToggle; /* TMainCompassToggle */
} THauptschirm;

extern void RedrawMainMap(void *UnusedWindow);
extern void HideMainInfoBox(void *UnusedWindow);
extern void IslandInfoButtonHook(void *UnusedWindow);
extern void GlobalInfoButtonHook(void *UnusedWindow);
extern void SetViewportOriginFromScrollCoordinates(THauptschirm *Window);
extern void SetRoundedViewportOriginFromScrollCoordinates(THauptschirm *Window);
extern void RefreshMainMapScrollbars(THauptschirm *Window);
extern void RestoreMapScrollbarBackgrounds(THauptschirm *Window);
extern void SetScrollCoordinatesFromViewportOrigin(THauptschirm *Window);
extern void RecenterMainMapViewport(int MapX, int MapY, THauptschirm *Window);
extern void DrawVerticalMapScrollbarThumb(void *Window);
extern void RestoreVerticalMapScrollbarBackground(void *Window);
extern void DrawHorizontalMapScrollbarThumb(void *Window);
extern void RestoreHorizontalMapScrollbarBackground(void *Window);
extern void PauseMainAnimationTimer(void);
extern void ResumeMainAnimationTimer(void);
extern void THauptschirm__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self);
extern void ScrollMainMapViewport(int DeltaX, int DeltaY, THauptschirm *Window);

#endif
