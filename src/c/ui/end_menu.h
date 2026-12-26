/* end_menu.h: routines of ENDE.PAS the C calls. */
#ifndef END_MENU_H
#define END_MENU_H

#include "types.h"
#include "vcl.h"

/* ENDE.TEndeform. */
typedef struct TEndeform {
    TFormFields Form;
    void *EndeImage; /* TImage */
    uint8_t QuitInProgress;
} TEndeform;

extern void RestoreEndMenuButtonBackground(int8_t ButtonIndex, TEndeform *Window);
extern void DrawReleasedEndMenuButtonCaption(int8_t ButtonIndex, uint8_t *CaptionArg, TEndeform *Window);
extern void NEAR LoadCommonTextResources(void);
extern void InitializeCommonTextResources(void);
extern void ReleaseCommonTextResources(void);
extern void EndMenuReadStateHook(void *StateFile);  /* ReadCommonTextStateHook */
extern void EndMenuWriteStateHook(void *StateFile); /* WriteCommonTextStateHook */

#endif
