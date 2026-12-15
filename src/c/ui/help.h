/* help.h: routines of HELP.PAS the C calls. */
#ifndef HELP_H
#define HELP_H

#include "types.h"
#include "vcl.h"

/* HELP.THelpform. */
typedef struct THelpform {
    TFormFields Form;
    void *Bild;       /* TImage */
    void *HintBitmap; /* TBitmap */
    int8_t HintKind;
} THelpform;

extern void InitializeContextHintWindow(THelpform *HintForm);
extern void ReleaseContextHintBitmap(THelpform *HintForm);

#endif
