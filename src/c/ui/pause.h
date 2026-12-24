/* pause.h: the PAUSE.PAS form. */
#ifndef PAUSE_H
#define PAUSE_H

#include "types.h"
#include "vcl.h"

/* PAUSE.TPauseform. */
typedef struct TPauseform {
    TFormFields Form;
    void *Pausebild;   /* TImage */
    void *PauseBitmap; /* TBitmap */
} TPauseform;

extern void ClosePauseWindow(TPauseform *PauseWindow);
extern void ShowPauseWindow(TPauseform *PauseWindow);
extern uint8_t FAR CDECL TPauseform_VMT[]; /* class reference: far pointer to the VMT */
#define PAUSE_WIDTH 350
#define PAUSE_HEIGHT 210

#endif
