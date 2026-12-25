/* PAUSE.PAS: pause window. */
#include "render/hd_view.h"
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "ui/help.h"
#include "ui/main_window.h"
#include "ui/pause.h"

/* ADDRESS: MAIN 0x00083bac */
void ClosePauseWindow(TPauseform *PauseWindow)
{
    TForm__Hide(PauseWindow);
    DeactivateModeButton(1);
    RestoreWindowEnabledStates();
    TObject__Free(PauseWindow->PauseBitmap);
    TWinControl__SetFocus(MainScreenFormPtr);
    ResumeMainAnimationTimer();
    TForm__Close(PauseWindow);
}

/* ADDRESS: MAIN 0x00083bf4 */
void TPauseform__PausebildClick(void *Sender, TPauseform *Self)
{
    ClosePauseWindow(Self);
}

/* ADDRESS: MAIN 0x00083c05 */
void TPauseform__FormKeyDown(void *Sender, uint16_t *Key, uint8_t Shift, TPauseform *Self)
{
    ClosePauseWindow(Self);
}

/* ADDRESS: MAIN 0x00083c16 */
void TPauseform__FormClose(void *Sender, uint8_t *Action, uint8_t *Self)
{
    *Action = 2;
} /* caFree */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083a45 */
void ShowPauseWindow(TPauseform *PauseWindow)
{
    uint16_t SourceDC, DestinationDC;
    uint8_t Temp[256];
    PauseMainAnimationTimer();
    CollapseControlHeight(ContextHintFormPointer);
    SaveAndDisableOtherWindows(11);
    TForm__SetClientHeight(PAUSE_HEIGHT, PauseWindow);
    TForm__SetClientWidth(PAUSE_WIDTH, PauseWindow);
    TControl__SetTop(DisplayHeight / 2 - PAUSE_HEIGHT / 2, PauseWindow);
    TControl__SetLeft(DisplayWidth / 2 - PAUSE_WIDTH / 2, PauseWindow);
    TControl__SetTop(0, PauseWindow->Pausebild);
    TControl__SetLeft(0, PauseWindow->Pausebild);
    TControl__SetHeight(PAUSE_HEIGHT, PauseWindow->Pausebild);
    TControl__SetWidth(PAUSE_WIDTH, PauseWindow->Pausebild);
    PauseWindow->PauseBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    TGraphic__LoadFromFile(
        (PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, CODE_LITERAL(0x3A3A)), Temp), /* Pause1.BMP */
        PauseWindow->PauseBitmap);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(PauseWindow->PauseBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(PauseWindow->Pausebild));
    BitBlt(DestinationDC, 0, 0, TControl__GetClientWidth(PauseWindow), TControl__GetClientHeight(PauseWindow), SourceDC,
           0, 0, SRCCOPY);
#ifdef HD
    ScalePanel(PauseWindow, PauseWindow->Pausebild);
#endif
    TForm__Show(PauseWindow);
}
#endif
