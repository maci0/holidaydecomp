/* compass.h: routines of KOMPASS.PAS the C calls. */
#ifndef COMPASS_H
#define COMPASS_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* KOMPASS.TKompassform. */
typedef struct TKompassform {
    TFormFields Form;
    void *Bild;                   /* TImage */
    void *Bitmaps[9];             /* TBitmap */
    TBitmapToggle ModeButtons[4]; /* south, west, north, east */
    TBitmapButton CollapseButton; /* TCompassCollapseButton */
    struct {
        uint8_t Active;
        int OriginX, OriginY, CurrentX, CurrentY;
        int SavedHeight;
        uint8_t Latched;
    } Drag;
} TKompassform;

extern void TKompassform__InitializeCompass(void *Self);
extern void ReleaseCompassWindowResources(TKompassform *Window);
extern void ExpandCompass(void *Window);
extern void CollapseCompass(void *Window);

#endif
