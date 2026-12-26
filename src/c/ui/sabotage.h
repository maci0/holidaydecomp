/* sabotage.h: routines of SABOTAGE.PAS the C calls. */
#ifndef SABOTAGE_H
#define SABOTAGE_H

#include "types.h"
#include "vcl.h"

/* SABOTAGE.TSabowin. */
typedef struct TSabowin {
    TFormFields Form;
    void *Saboimage; /* TImage */
} TSabowin;

extern void TSabowin__Malbuttonunpressed(int8_t ControlIndex, TSabowin *Self);
extern void TSabowin__Textefestlegen(TSabowin *Self);
extern void TSabowin__ErneuerFenster(int8_t ControlIndex, TSabowin *Self);
extern void LoadSabotageData(void);
extern void FreeSabotageData(void);
extern void SabotageReadStateHook(void *StateFile);  /* ReadMapToolsStateHook */
extern void SabotageWriteStateHook(void *StateFile); /* WriteMapToolsStateHook */

extern void ApplySelectedMapTool(void);
#endif
