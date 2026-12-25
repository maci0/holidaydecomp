/* background.h: routines of BACKGROU.PAS the C calls. */
#ifndef BACKGROUND_H
#define BACKGROUND_H

#include "types.h"
#include "vcl.h"

/* BACKGROU.THintergrund. */
typedef struct THintergrund {
    TFormFields Form;
    void *FilmMediaPlayer;         /* TMediaPlayer */
    TImageFields *backgroundimage; /* TImage */
    void *Timer1;                  /* TTimer */
    void *MusikMediaPlayer;        /* TMediaPlayer */
    TControlFields *FilmPanel;     /* TPanel */
    uint8_t LoadMapFlag, ScenarioModeFlag;
} THintergrund;

/* REF ARGS */ extern void THintergrund__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, THintergrund *Self);
extern void THintergrund__FilmPanelClick(TObject Sender, THintergrund *Self);
extern void BackgroundReadStateHook(void *StateFile);  /* ReadStateHook */
extern void BackgroundWriteStateHook(void *StateFile); /* WriteStateHook */

#ifdef HD
/* VALUE ARGS */ extern uint8_t AVIPlaybackFinished(TObject Player);
#endif
#endif
