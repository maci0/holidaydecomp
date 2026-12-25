/* credits.h: routines of CREDIT.PAS the C calls. */
#ifndef CREDITS_H
#define CREDITS_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* CREDIT.TCreditform. */
typedef struct TCreditform {
    TFormFields Form;
    void *Bild;                                                                    /* TImage */
    void *CreditBackgroundBitmap, *CreditButtonBitmap, *CreditPressedButtonBitmap; /* TBitmap */
    TBitmapButton CreditCloseButton, CreditCornerCloseButton;                      /* TCreditCloseButton */
} TCreditform;

extern uint8_t FAR CDECL TCreditform_VMT[]; /* class reference: far pointer to the VMT */
extern uint8_t NEAR TNativeCreditCloseButton_VMT[];
/* REF ARGS */ extern void ShowCredits(TCreditform *Window);
extern void CloseCredits(TCreditform *Window);

#endif
