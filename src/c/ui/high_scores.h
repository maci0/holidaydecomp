/* high_scores.h: routines of HIGHSCOR.PAS the C calls. */
#ifndef HIGH_SCORES_H
#define HIGH_SCORES_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* HIGHSCOR.Thighscoreform. */
typedef struct Thighscoreform {
    TFormFields Form;
    void *Bild; /* TImage */
    void *ActionButtonBitmap, *PressedActionButtonBitmap, *CategoryToggleBitmap, *SelectedCategoryToggleBitmap;
    TBitmapButton CloseButton, BackButton, ClearButton;
#ifdef ENGLISH
    TExtendedBitmapToggle CategoryToggles[13]; /* Category1 .. Category6, Category0, Category8 .. Category13 */
#else
    TExtendedBitmapToggle CategoryToggles[7]; /* Category1 .. Category6, Category0 */
#endif
    void *HighScoreBackgroundBitmap; /* TBitmap */
    uint8_t ReturnToOptions;
} Thighscoreform;
extern uint8_t NEAR TNativeHighScoreCloseButton_VMT[], NEAR TNativeHighScoreBackButton_VMT[],
    NEAR TNativeHighScoreClearButton_VMT[], NEAR THighScoreCategory0Toggle_VMT[], NEAR THighScoreCategory1Toggle_VMT[],
    NEAR THighScoreCategory2Toggle_VMT[], NEAR THighScoreCategory3Toggle_VMT[], NEAR THighScoreCategory4Toggle_VMT[],
    NEAR THighScoreCategory5Toggle_VMT[], NEAR THighScoreCategory6Toggle_VMT[];
#ifdef ENGLISH
extern uint8_t NEAR THighScoreCategory8Toggle_VMT[], NEAR THighScoreCategory9Toggle_VMT[],
    NEAR THighScoreCategory10Toggle_VMT[], NEAR THighScoreCategory11Toggle_VMT[], NEAR THighScoreCategory12Toggle_VMT[],
    NEAR THighScoreCategory13Toggle_VMT[];
#endif

extern void RecordCurrentHighScore(uint8_t *EntryLabelArg, uint8_t *RecordedDateArg, uint8_t *NetWorthTextArg,
                                   int32_t Score, void *Window);
extern void WriteHighScoreFiles(void *UnusedWindow);
extern void SortAndSaveHighScoreTables(void *UnusedWindow);
extern void HideHighScoreWindow(Thighscoreform *Window);
extern void RedrawHighScoreRows(Thighscoreform *Window);
extern void ReadHighScoreFiles(void *Window);
extern void ShowHighScoreWindow(Thighscoreform *Window);
/* REF ARGS */ extern void InitializeHighScoreWindow(Thighscoreform *Window);
extern void LoadHighScoreCaptions(void *Window);
extern void ReleaseHighScoreWindowBitmaps(Thighscoreform *View);
extern void ReleaseHighScoreResources(void *UnusedWindow);
extern void InitializeHighScoreResources(void *Window);

#endif
