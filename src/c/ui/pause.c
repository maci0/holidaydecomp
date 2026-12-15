/* PAUSE.PAS: pause window. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "game/game_data.h"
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
