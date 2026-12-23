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

extern void WriteHighScoreFiles(void *UnusedWindow);
extern void SortAndSaveHighScoreTables(void *UnusedWindow);
extern void HideHighScoreWindow(Thighscoreform *Window);
extern void RedrawHighScoreRows(Thighscoreform *Window);
extern void ReadHighScoreFiles(void *Window);
extern void ShowHighScoreWindow(void *View);
extern void LoadHighScoreCaptions(void *Window);
extern void ReleaseHighScoreWindowBitmaps(Thighscoreform *View);
extern void ReleaseHighScoreResources(void *UnusedWindow);
extern void InitializeHighScoreResources(void *Window);

#endif
