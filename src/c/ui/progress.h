/* progress.h: routines of WASNUN.PAS the C calls. */
#ifndef PROGRESS_H
#define PROGRESS_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* WASNUN.TWasNunForm. */
typedef struct TWasNunForm {
    TFormFields Form;
    TControlFields *Bild; /* TImage */
    uint16_t ProgressPercent;
    uint8_t ProgressMessageText[256];                                                          /* string */
    uint8_t (*ProgressMessageBuffer)[256];                                                     /* 4 messages */
    void *ProgressBackgroundBitmap, *ProgressPercentBaseBitmap, *ProgressPercentOverlayBitmap; /* TBitmap */
    TBitmapControl ProgressIndicator;
    uint8_t UnreadIndicatorBytes[8];
    int32_t ProgressIndicatorPercent;
} TWasNunForm;

extern uint8_t NEAR TProgressPercentIndicator_VMT[];
extern void InitializeProgressWindow(TWasNunForm *Window);
extern void ShowProgressWindow(TWasNunForm *Window);
extern void HideProgressWindow(void *Window);
extern uint8_t FAR CDECL TWasNunForm_VMT[]; /* class reference: far pointer to the VMT */
extern void FreeProgressMessageBuffer(TWasNunForm *Window);
extern void ShowProgressMessage(int8_t MessageIndex, TWasNunForm *Window);
extern void UpdateProgressPercent(uint16_t Percent, TWasNunForm *Window);
extern void DrawProgressWindow(uint8_t *MessageText, uint16_t Percent, TWasNunForm *Window);

#endif
