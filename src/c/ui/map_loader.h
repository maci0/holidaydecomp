/* map_loader.h: routines of LADEN.PAS the C calls. */
#ifndef MAP_LOADER_H
#define MAP_LOADER_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* LADEN.TLadenForm. */
typedef struct TLadenForm {
    TFormFields Form;
    void *Bild; /* TImage */
    TBitmapList MapList;
    TBitmapButton UpButton, DownButton, LoadButton, CancelButton;
    void *BackgroundBitmap; /* TBitmap */
} TLadenForm;

extern uint8_t FAR CDECL TLadenForm_VMT[]; /* class reference: far pointer to the VMT */
extern void QueueSelectedMapLoad(void *State);
extern void TLadenForm__InitializeMapLoader(void *Self);
extern void NEAR ScanMapFiles(void);
extern void PopulateMapLoaderList(TLadenForm *Loader);
extern void CloseMapLoader(TLadenForm *Loader);

#endif
