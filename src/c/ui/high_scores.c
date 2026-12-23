/* HIGHSCOR.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "render/bitmap_controls.h"
#include "ui/high_scores.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081853 */
#define SORTED_ENTRY(Row, Register) FAR_CELL(THighScoreEntry, HighScoreTablePtr, Row, L.CategoryIndex, Register)
#define SWAP_TEXT(Field)                                                                                               \
    PStrStore(HighScoreTablePtr[L.RowIndex][L.CategoryIndex].Field, L.SwapText, 255);                                  \
    PStrStore(HighScoreTablePtr[L.RowIndex + 1][L.CategoryIndex].Field,                                                \
              HighScoreTablePtr[L.RowIndex][L.CategoryIndex].Field, 20);                                               \
    PStrStore(L.SwapText, HighScoreTablePtr[L.RowIndex + 1][L.CategoryIndex].Field, 20)
/* FRAME 266 */
void SortAndSaveHighScoreTables(void *UnusedWindow)
{
    struct {
        uint8_t Unused;
        int8_t CategoryIndex;
        int RowIndex, Pass;
        uint8_t SwapText[256];
        int32_t SwapScore;
    } L; /* the first field is the lowest */
    for (L.CategoryIndex = 0;; L.CategoryIndex++) {
        for (L.Pass = 0;; L.Pass++) {
            for (L.RowIndex = 0;; L.RowIndex++) {
                if (LONG_LESS(SORTED_ENTRY(L.RowIndex + 1, _DX).RatingScore,
                              SORTED_ENTRY(L.RowIndex, _DX).RatingScore)) {
                    L.SwapScore = SORTED_ENTRY(L.RowIndex, _DX).RatingScore;
                    LONG_STORE(SORTED_ENTRY(L.RowIndex + 1, _DX).RatingScore,
                               &SORTED_ENTRY(L.RowIndex, _CX).RatingScore);
                    LONG_STORE(L.SwapScore, &SORTED_ENTRY(L.RowIndex + 1, _CX).RatingScore);
                    SWAP_TEXT(EntryLabelText);
                    SWAP_TEXT(NetWorthText);
                    SWAP_TEXT(RecordedDateText);
                }
                if (L.RowIndex == 8)
                    break;
            }
            if (L.Pass == 9)
                break;
        }
        if (L.CategoryIndex == 6)
            break;
    }
    WriteHighScoreFiles(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081b5c */
void HideHighScoreWindow(Thighscoreform *Window)
{
    TControl__SetEnabled(1, EndingFormPtr);
    if (Window->ReturnToOptions != 0) {
        Window->ReturnToOptions = 0;
        TControl__SetEnabled(1, OptionsFormPtr);
    }
    TControl__SetEnabled(0, HighscoreFormPtr);
    TForm__Hide(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081ba5 */
void THighScoreBackButton__Activate(void *Self)
{
    HideHighScoreWindow(HighscoreFormPtr);
    ReleaseHighScoreWindowBitmaps(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081bc2 */
void THighScoreCloseButton__Activate(void *Self)
{
    HideHighScoreWindow(HighscoreFormPtr);
    ReleaseHighScoreWindowBitmaps(HighscoreFormPtr);
}
#endif

#define HIGHSCORE_ENTRY(Row) (HighScoreTablePtr[Row][(int8_t)SelectedHighScoreCategory])

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081bdf */
/* FRAME 768 */
void RecordCurrentHighScore(uint8_t *EntryLabelArg, uint8_t *RecordedDateArg, uint8_t *NetWorthTextArg, int32_t Score,
                            void *Window)
{
    uint8_t EntryLabel[256], RecordedDate[256], NetWorthText[256];
    StrParam(EntryLabel, EntryLabelArg);
    StrParam(RecordedDate, RecordedDateArg);
    StrParam(NetWorthText, NetWorthTextArg);
    SelectedHighScoreCategory = ScenarioIndex;
    HIGHSCORE_ENTRY(9).RatingScore = Score;
    PStrStore(EntryLabel, HIGHSCORE_ENTRY(9).EntryLabelText, 20);
    PStrStore(RecordedDate, HIGHSCORE_ENTRY(9).RecordedDateText, 20);
    PStrStore(NetWorthText, HIGHSCORE_ENTRY(9).NetWorthText, 20);
    SortAndSaveHighScoreTables(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081d49 */
/* ARM CALLS */
/* FRAME 260 */
void RedrawHighScoreRows(Thighscoreform *Window)
{
    struct {
        uint8_t Temp[256];
        int RowIndex;
        uint16_t UnusedFrameWord;
    } L;
    BitBlt(TCanvas__GetHandle(TImage__GetCanvas(Window->Bild)), 0, 48, 640, 160,
           TCanvas__GetHandle(TBitmap__GetCanvas(Window->HighScoreBackgroundBitmap)), 0, 48, 0x00CC0020L);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (L.RowIndex != 9) {
            DrawBitmapText(*(TObject *)&Window->Bild, 9, 0, L.RowIndex * 16 + 48, 128, 0, 1,
                           (IntToStr(L.Temp, (int32_t)(L.RowIndex + 1)), L.Temp));
        } else
            DrawBitmapText(*(TObject *)&Window->Bild, 9, 0, L.RowIndex * 16 + 48, 128, 0, 1,
                           CODE_LITERAL(0x1D45)); /* '...' */
        DrawBitmapText(*(TObject *)&Window->Bild, 9, 128, L.RowIndex * 16 + 48, 128, 0, 1,
                       HIGHSCORE_ENTRY(L.RowIndex).EntryLabelText);
        DrawBitmapText(*(TObject *)&Window->Bild, 9, 256, L.RowIndex * 16 + 48, 128, 0, 1,
                       HIGHSCORE_ENTRY(L.RowIndex).RecordedDateText);
        DrawBitmapText(*(TObject *)&Window->Bild, 9, 384, L.RowIndex * 16 + 48, 128, 0, 1,
                       (IntToStr(L.Temp, HIGHSCORE_ENTRY(L.RowIndex).RatingScore), L.Temp));
        DrawBitmapText(*(TObject *)&Window->Bild, 9, 512, L.RowIndex * 16 + 48, 128, 0, 1,
                       HIGHSCORE_ENTRY(L.RowIndex).NetWorthText);
        if (L.RowIndex == 9)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081f38 */
/* CategoryToggles[Index].ClearSelection(Bild) */
#define CLEAR_TOGGLE(Index)                                                                                            \
    TBitmapToggle__ClearSelection(*(TObject *)&HighscoreFormPtr->Bild, &HighscoreFormPtr->CategoryToggles[Index].Toggle)
void THighScoreCategory1Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
    SelectedHighScoreCategory = 1;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081ffd */
void THighScoreCategory2Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
    SelectedHighScoreCategory = 2;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000820c2 */
void THighScoreCategory3Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
    SelectedHighScoreCategory = 3;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00082187 */
void THighScoreCategory4Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
    SelectedHighScoreCategory = 4;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008224c */
void THighScoreCategory5Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
    SelectedHighScoreCategory = 5;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00082311 */
void THighScoreCategory6Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
    SelectedHighScoreCategory = 6;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000823d6 */
void THighScoreCategory0Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    SelectedHighScoreCategory = 0;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000824a8 */
/* FRAME 386 */
void ReadHighScoreFiles(void *UnusedWindow)
{
    struct {
        uint8_t Path[256];
        int IoStatus;
        TFile ScoreFile;
    } L;
    AssignFile(L.ScoreFile,
               (PStrLoad(L.Path, SoundDirectory), PStrCat(L.Path, CODE_LITERAL(0x249B)), L.Path)); /* highscor.wav */
    ResetFile(L.ScoreFile, 1);
    BlockRead(L.ScoreFile, HighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(THighScoreRow), 0);
    L.IoStatus = IOResult();
    (void)L.IoStatus;
    CloseFile(L.ScoreFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00082517 */
/* FRAME 386 */
void WriteHighScoreFiles(void *UnusedWindow)
{
    struct {
        uint8_t Path[256];
        int IoStatus;
        TFile ScoreFile;
    } L;
    AssignFile(L.ScoreFile,
               (PStrLoad(L.Path, SoundDirectory), PStrCat(L.Path, CODE_LITERAL(0x250A)), L.Path)); /* highscor.wav */
    RewriteFile(L.ScoreFile, 1);
    BlockWrite(L.ScoreFile, HighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(THighScoreRow), 0);
    L.IoStatus = IOResult();
    (void)L.IoStatus;
    CloseFile(L.ScoreFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008310a */
void ReleaseHighScoreWindowBitmaps(Thighscoreform *View)
{
    TObject__Free(View->HighScoreBackgroundBitmap);
    TObject__Free(View->ActionButtonBitmap);
    TObject__Free(View->PressedActionButtonBitmap);
    TObject__Free(View->CategoryToggleBitmap);
    TObject__Free(View->SelectedCategoryToggleBitmap);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008315c */
void ReleaseHighScoreResources(void *UnusedWindow)
{
    FreeMem(HighScoreCaptionsPtr, 0x1000);
    FreeMem(*(TObject NEAR *)&HighScoreTablePtr, 0x1252);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083183 */
void InitializeHighScoreResources(void *Window)
{
    HighScoreCaptionsPtr = (TObject)GetMem(0x1000);
    *(void *NEAR *)&HighScoreTablePtr = GetMem(0x1252);
    LoadHighScoreCaptions(Window);
    ReadHighScoreFiles(Window);
}
#endif

/* Control.HandleMouseUp (VMT slot 0x20) on an embedded control at Self + Offset */
#define MOUSE_UP(Self, Button)                                                                                         \
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, 0x20)(X, Y, *(TObject *)&(Self)->Bild, &(Self)->Button)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083347 */
void Thighscoreform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, Thighscoreform *Self)
{
    if (MOUSE_UP(Self, CloseButton) || MOUSE_UP(Self, BackButton) ||
        MOUSE_UP(Self, ClearButton)) /* CloseButton, BackButton, ClearButton */
        TControl__Refresh(Self->Bild);
} /* Bild */
#endif

#define MOUSE_DOWN(Self, Button)                                                                                       \
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, 0x1C)(X, Y, *(TObject *)&(Self)->Bild, &(Self)->Button)
#define SELECT_TOGGLE(Self, Index)                                                                                     \
    SelectBitmapToggleAtPoint(X, Y, *(TObject *)&(Self)->Bild, &(Self)->CategoryToggles[Index].Toggle)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000831bc */
void Thighscoreform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, Thighscoreform *Self)
{
    if ((Shift & 8) != 0 && /* ssLeft; German toggle set, the English build keeps its Pascal */
        (MOUSE_DOWN(Self, CloseButton) || MOUSE_DOWN(Self, BackButton) ||
         MOUSE_DOWN(Self, ClearButton) /* Close, Back, Clear buttons */
         || SELECT_TOGGLE(Self, 0) || SELECT_TOGGLE(Self, 1) || SELECT_TOGGLE(Self, 2) || SELECT_TOGGLE(Self, 3) ||
         SELECT_TOGGLE(Self, 4) || SELECT_TOGGLE(Self, 5) || SELECT_TOGGLE(Self, 6))) /* Category1..6, Category0 */
        TControl__Refresh(Self->Bild);
}
#endif
