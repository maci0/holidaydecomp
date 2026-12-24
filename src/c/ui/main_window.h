/* main_window.h: routines of SCHIRM.PAS the C calls. */
#ifndef MAIN_WINDOW_H
#define MAIN_WINDOW_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

#define SCROLL_ARROW_PIXELS 16 /* the main and overview windows' scrollbars */
#define THUMB_TRAVEL_INSET 19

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

extern TControlFields *NEAR MainScreenControl; /* MAP.MainScreenFormPtr */
extern uint8_t NEAR TMainMinimizeButton_VMT[], NEAR TMainCloseButton_VMT[], NEAR TMainCompassToggle_VMT[];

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
extern void DrawVerticalMapScrollbarThumb(THauptschirm *Window);
extern void RestoreVerticalMapScrollbarBackground(THauptschirm *Window);
extern void DrawHorizontalMapScrollbarThumb(THauptschirm *Window);
extern void RestoreHorizontalMapScrollbarBackground(THauptschirm *Window);
extern int32_t VerticalMapScrollbarThumbY(THauptschirm *Window);
extern int32_t HorizontalMapScrollbarThumbX(THauptschirm *Window);
extern void PauseMainAnimationTimer(void);
extern void ResumeMainAnimationTimer(void);
extern void THauptschirm__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, THauptschirm *Self);
extern void ScrollMainMapViewport(int DeltaX, int DeltaY, THauptschirm *Window);
extern void ReadMainWindowState(void *Stream, struct THauptschirm *Window);
extern void WriteMainWindowState(void *Stream, struct THauptschirm *Window);
extern void StepVerticalMapScrollbar(int Delta, THauptschirm *Window);
extern void StepHorizontalMapScrollbar(int Delta, THauptschirm *Window);

extern void ShowInfoBoxAtCursor(void *UnusedWindow);
extern void InitializeMainWindowControls(THauptschirm *Window);
extern void ActivateMainWindowAfterStartup(THauptschirm *Window);
#endif
