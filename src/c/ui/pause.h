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

#endif
