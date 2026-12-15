/* progress.h: routines of WASNUN.PAS the C calls. */
#ifndef PROGRESS_H
#define PROGRESS_H

#include "types.h"
#include "vcl.h"

/* WASNUN.TWasNunForm. */
typedef struct TWasNunForm {
    TFormFields Form;
    void *Bild; /* TImage */
    uint16_t ProgressPercent;
    uint8_t ProgressMessageText[256];                                                          /* string */
    uint8_t (*ProgressMessageBuffer)[256];                                                     /* 4 messages */
    void *ProgressBackgroundBitmap, *ProgressPercentBaseBitmap, *ProgressPercentOverlayBitmap; /* TBitmap */
} TWasNunForm;

extern void FreeProgressMessageBuffer(TWasNunForm *Window);
extern void UpdateProgressPercent(uint8_t Percent, void *Window);
extern void DrawProgressWindow(uint8_t *MessageText, uint16_t Percent, TWasNunForm *Window);

#endif
