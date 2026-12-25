/* HIGHSCOR.PAS: C routines. */
#include "render/hd_view.h"
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "render/bitmap_controls.h"
#include "ui/high_scores.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081853 */
#define SWAP_TEXT(Field)                                                                                               \
    PStrStore(HighScoreTablePtr[RowIndex][CategoryIndex].Field, SwapText, 255);                                        \
    PStrStore(HighScoreTablePtr[RowIndex + 1][CategoryIndex].Field, HighScoreTablePtr[RowIndex][CategoryIndex].Field,  \
              20);                                                                                                     \
    PStrStore(SwapText, HighScoreTablePtr[RowIndex + 1][CategoryIndex].Field, 20)
void SortAndSaveHighScoreTables(void *UnusedWindow)
{
    int32_t SwapScore;
    uint8_t SwapText[256];
    int Pass, RowIndex;
    int8_t CategoryIndex;
    for (CategoryIndex = 0; CategoryIndex <= HIGH_SCORE_CATEGORIES - 1; CategoryIndex++) {
        for (Pass = 0; Pass <= 9; Pass++) {
            for (RowIndex = 0; RowIndex <= 8; RowIndex++) {
                if (HighScoreTablePtr[RowIndex][CategoryIndex].RatingScore <
                    HighScoreTablePtr[RowIndex + 1][CategoryIndex].RatingScore) {
                    SwapScore = HighScoreTablePtr[RowIndex][CategoryIndex].RatingScore;
                    HighScoreTablePtr[RowIndex][CategoryIndex].RatingScore =
                        HighScoreTablePtr[RowIndex + 1][CategoryIndex].RatingScore;
                    HighScoreTablePtr[RowIndex + 1][CategoryIndex].RatingScore = SwapScore;
                    SWAP_TEXT(EntryLabelText);
                    SWAP_TEXT(NetWorthText);
                    SWAP_TEXT(RecordedDateText);
                }
            }
        }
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

#define HIGHSCORE_ENTRY(Row) (HighScoreTablePtr[Row][SelectedHighScoreCategory])

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081bdf */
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
/* ADDRESS: MAIN 0x00081ca7 */
void THighScoreClearButton__Activate(TBitmapButton *Self)
{
    int Row;
    for (Row = 0; Row <= HIGH_SCORE_ROWS - 1; Row++) {
        HighScoreTablePtr[Row][SelectedHighScoreCategory].RatingScore = 0;
        HighScoreTablePtr[Row][SelectedHighScoreCategory].EntryLabelText[0] = 0;
        HighScoreTablePtr[Row][SelectedHighScoreCategory].RecordedDateText[0] = 0;
        HighScoreTablePtr[Row][SelectedHighScoreCategory].NetWorthText[0] = 0;
    }
    WriteHighScoreFiles(HighscoreFormPtr);
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081d49 */
void RedrawHighScoreRows(Thighscoreform *Window)
{
    uint16_t UnusedFrameWord;
    int RowIndex;
    uint8_t Temp[256];
    (void)UnusedFrameWord;
    BitBlt(TCanvas__GetHandle(IMAGE_CANVAS(Window->Bild)), 0, 48, 640, 160,
           TCanvas__GetHandle(TBitmap__GetCanvas(Window->HighScoreBackgroundBitmap)), 0, 48, SRCCOPY);
    for (RowIndex = 0; RowIndex <= 9; RowIndex++) {
        if (RowIndex != 9) {
            DrawBitmapText(Window->Bild, 9, 0, RowIndex * 16 + 48, 128, 0, 1, (IntToStr(Temp, RowIndex + 1), Temp));
        } else
            DrawBitmapText(Window->Bild, 9, 0, RowIndex * 16 + 48, 128, 0, 1, CODE_LITERAL(0x1D45)); /* '...' */
        DrawBitmapText(Window->Bild, 9, 128, RowIndex * 16 + 48, 128, 0, 1, HIGHSCORE_ENTRY(RowIndex).EntryLabelText);
        DrawBitmapText(Window->Bild, 9, 256, RowIndex * 16 + 48, 128, 0, 1, HIGHSCORE_ENTRY(RowIndex).RecordedDateText);
        DrawBitmapText(Window->Bild, 9, 384, RowIndex * 16 + 48, 128, 0, 1,
                       (IntToStr(Temp, HIGHSCORE_ENTRY(RowIndex).RatingScore), Temp));
        DrawBitmapText(Window->Bild, 9, 512, RowIndex * 16 + 48, 128, 0, 1, HIGHSCORE_ENTRY(RowIndex).NetWorthText);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081f38 */
/* CategoryToggles[Index].ClearSelection(Bild) */
#define CLEAR_TOGGLE(Index)                                                                                            \
    TBitmapToggle__ClearSelection(HighscoreFormPtr->Bild, &HighscoreFormPtr->CategoryToggles[Index].Toggle)
#ifdef ENGLISH
#define CLEAR_ORIGINAL_TOGGLES()                                                                                       \
    CLEAR_TOGGLE(0);                                                                                                   \
    CLEAR_TOGGLE(1);                                                                                                   \
    CLEAR_TOGGLE(2);                                                                                                   \
    CLEAR_TOGGLE(3);                                                                                                   \
    CLEAR_TOGGLE(4);                                                                                                   \
    CLEAR_TOGGLE(5)
#define CLEAR_ADDED_TOGGLES()                                                                                          \
    CLEAR_TOGGLE(7);                                                                                                   \
    CLEAR_TOGGLE(8);                                                                                                   \
    CLEAR_TOGGLE(9);                                                                                                   \
    CLEAR_TOGGLE(10);                                                                                                  \
    CLEAR_TOGGLE(11);                                                                                                  \
    CLEAR_TOGGLE(12)
#endif
void THighScoreCategory1Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
    CLEAR_TOGGLE(6); /* Category0Toggle */
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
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
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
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
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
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
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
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
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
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
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
    SelectedHighScoreCategory = 6;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
#ifdef ENGLISH
#define ADDED_CATEGORY(Category, First, Second, Third, Fourth, Fifth)                                                  \
    void THighScoreCategory##Category##Toggle__Activate(void *Self)                                                    \
    {                                                                                                                  \
        CLEAR_ORIGINAL_TOGGLES();                                                                                      \
        CLEAR_TOGGLE(First);                                                                                           \
        CLEAR_TOGGLE(Second);                                                                                          \
        CLEAR_TOGGLE(Third);                                                                                           \
        CLEAR_TOGGLE(Fourth);                                                                                          \
        CLEAR_TOGGLE(Fifth);                                                                                           \
        CLEAR_TOGGLE(6); /* Category0Toggle */                                                                         \
        SelectedHighScoreCategory = Category;                                                                          \
        RedrawHighScoreRows(HighscoreFormPtr);                                                                         \
    }
/* ADDRESS: ENGLISH 0x000d10a0 */
ADDED_CATEGORY(8, 8, 9, 10, 11, 12)
/* ADDRESS: ENGLISH 0x000d1213 */
ADDED_CATEGORY(9, 7, 9, 10, 11, 12)
/* ADDRESS: ENGLISH 0x000d1386 */
ADDED_CATEGORY(10, 7, 8, 10, 11, 12)
/* ADDRESS: ENGLISH 0x000d14f9 */
ADDED_CATEGORY(11, 7, 8, 9, 11, 12)
/* ADDRESS: ENGLISH 0x000d166c */
ADDED_CATEGORY(12, 7, 8, 9, 10, 12)
/* ADDRESS: ENGLISH 0x000d17df */
ADDED_CATEGORY(13, 7, 8, 9, 10, 11)
#endif

/* ADDRESS: MAIN 0x000823d6 */
void THighScoreCategory0Toggle__Activate(void *Self)
{
    CLEAR_TOGGLE(0); /* Category1Toggle */
    CLEAR_TOGGLE(1); /* Category2Toggle */
    CLEAR_TOGGLE(2); /* Category3Toggle */
    CLEAR_TOGGLE(3); /* Category4Toggle */
    CLEAR_TOGGLE(4); /* Category5Toggle */
    CLEAR_TOGGLE(5); /* Category6Toggle */
#ifdef ENGLISH
    CLEAR_ADDED_TOGGLES();
#endif
    SelectedHighScoreCategory = 0;
    RedrawHighScoreRows(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000824a8 */
#ifdef ENGLISH
/* one entry of row RowIndex, from the table of a score file and to it */
#define TAKE_COLUMN(Category, Column)                                                                                  \
    RecordStore(&LegacyHighScoreTablePtr[RowIndex][Column], &HighScoreTablePtr[RowIndex][Category],                    \
                sizeof(THighScoreEntry))
#define KEEP_COLUMN(Column, Category)                                                                                  \
    RecordStore(&HighScoreTablePtr[RowIndex][Category], &LegacyHighScoreTablePtr[RowIndex][Column],                    \
                sizeof(THighScoreEntry))
#endif
void ReadHighScoreFiles(void *UnusedWindow)
{
    TFile ScoreFile;
    int IoStatus;
#ifdef ENGLISH
    int RowIndex;
#endif
    uint8_t Path[256];
    AssignFile(ScoreFile,
               (PStrLoad(Path, SoundDirectory), PStrCat(Path, CODE_LITERAL(0x249B)), Path)); /* highscor.wav */
    ResetFile(ScoreFile, 1);
#ifdef ENGLISH
    /* the original's seven categories, then the six added ones in the columns 1 to 6 of a file of the same size */
    BlockRead(ScoreFile, LegacyHighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(TLegacyHighScoreRow), 0);
    IoStatus = IOResult();
    CloseFile(ScoreFile);
    for (RowIndex = 0; RowIndex <= HIGH_SCORE_ROWS - 1; RowIndex++) {
        TAKE_COLUMN(0, 0);
        TAKE_COLUMN(1, 1);
        TAKE_COLUMN(2, 2);
        TAKE_COLUMN(3, 3);
        TAKE_COLUMN(4, 4);
        TAKE_COLUMN(5, 5);
        TAKE_COLUMN(6, 6);
    }
    AssignFile(ScoreFile, (PStrLoad(Path, UpgradeDirectoryPath), PStrCat(Path, CODE_TEXT("highsco2.wav")), Path));
    ResetFile(ScoreFile, 1);
    BlockRead(ScoreFile, LegacyHighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(TLegacyHighScoreRow), 0);
    IoStatus = IOResult();
    CloseFile(ScoreFile);
    for (RowIndex = 0; RowIndex <= HIGH_SCORE_ROWS - 1; RowIndex++) {
        TAKE_COLUMN(8, 1);
        TAKE_COLUMN(9, 2);
        TAKE_COLUMN(10, 3);
        TAKE_COLUMN(11, 4);
        TAKE_COLUMN(12, 5);
        TAKE_COLUMN(13, 6);
    }
#else
    BlockRead(ScoreFile, HighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(THighScoreRow), 0);
    IoStatus = IOResult();
    CloseFile(ScoreFile);
#endif
    (void)IoStatus;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00082517 */
void WriteHighScoreFiles(void *UnusedWindow)
{
    TFile ScoreFile;
    int IoStatus;
#ifdef ENGLISH
    int RowIndex;
#endif
    uint8_t Path[256];
#ifdef ENGLISH
    for (RowIndex = 0; RowIndex <= HIGH_SCORE_ROWS - 1; RowIndex++) {
        KEEP_COLUMN(0, 0);
        KEEP_COLUMN(1, 1);
        KEEP_COLUMN(2, 2);
        KEEP_COLUMN(3, 3);
        KEEP_COLUMN(4, 4);
        KEEP_COLUMN(5, 5);
        KEEP_COLUMN(6, 6);
    }
#endif
    AssignFile(ScoreFile,
               (PStrLoad(Path, SoundDirectory), PStrCat(Path, CODE_LITERAL(0x250A)), Path)); /* highscor.wav */
    RewriteFile(ScoreFile, 1);
#ifdef ENGLISH
    BlockWrite(ScoreFile, LegacyHighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(TLegacyHighScoreRow), 0);
    IoStatus = IOResult();
    CloseFile(ScoreFile);
    for (RowIndex = 0; RowIndex <= HIGH_SCORE_ROWS - 1; RowIndex++) {
        KEEP_COLUMN(1, 8);
        KEEP_COLUMN(2, 9);
        KEEP_COLUMN(3, 10);
        KEEP_COLUMN(4, 11);
        KEEP_COLUMN(5, 12);
        KEEP_COLUMN(6, 13);
    }
    AssignFile(ScoreFile, (PStrLoad(Path, UpgradeDirectoryPath), PStrCat(Path, CODE_TEXT("highsco2.wav")), Path));
    RewriteFile(ScoreFile, 1);
    BlockWrite(ScoreFile, LegacyHighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(TLegacyHighScoreRow), 0);
#else
    BlockWrite(ScoreFile, HighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(THighScoreRow), 0);
#endif
    IoStatus = IOResult();
    (void)IoStatus;
    CloseFile(ScoreFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00082579 */
#define ENABLE(Button) VMT_METHOD(TDrawMethod, Window->Button, VMT_ENABLE)(Window->Bild, &Window->Button)
#define ENABLE_CATEGORY(Index) ENABLE(CategoryToggles[Index].Toggle.Label.Control)
#define DRAW_CAPTION(FontIndex, Left, Top, Width, Caption)                                                             \
    DrawBitmapText(Window->Bild, FontIndex, Left, Top, Width, 0, 1, HighScoreCaptions[Caption])
void ShowHighScoreWindow(Thighscoreform *Window)
{
    InitializeHighScoreWindow(Window);
    TControl__SetTop((DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((DisplayWidth - Window->Form.Width) / 2, Window);
    TCanvas__Draw(0, 0, Window->HighScoreBackgroundBitmap, IMAGE_CANVAS(Window->Bild));
    ENABLE(CloseButton.Control);
    ENABLE(BackButton.Control);
    ENABLE(ClearButton.Control);
    ENABLE_CATEGORY(0);
    ENABLE_CATEGORY(1);
    ENABLE_CATEGORY(2);
    ENABLE_CATEGORY(3);
    ENABLE_CATEGORY(4);
    ENABLE_CATEGORY(5);
    ENABLE_CATEGORY(6);
#ifdef ENGLISH
    ENABLE_CATEGORY(7);
    ENABLE_CATEGORY(8);
    ENABLE_CATEGORY(9);
    ENABLE_CATEGORY(10);
    ENABLE_CATEGORY(11);
    ENABLE_CATEGORY(12);
#define NAME_TOP 214
#else
#define NAME_TOP 220
#endif
    DRAW_CAPTION(1, 16, 0, 624, 0);
    DRAW_CAPTION(9, 0, NAME_TOP, 640, 3);
    DRAW_CAPTION(11, 0, 32, 128, 11);
    DRAW_CAPTION(11, 128, 32, 128, 12);
    DRAW_CAPTION(11, 256, 32, 128, 13);
    DRAW_CAPTION(11, 384, 32, 128, 14);
    DRAW_CAPTION(11, 512, 32, 128, 15);
    RedrawHighScoreRows(Window);
    TControl__Refresh(Window->Bild);
    TForm__Show(HighscoreFormPtr);
    TControl__SetEnabled(1, Window);
    Window->ReturnToOptions = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008284c */
#define READ_CAPTION(Index)                                                                                            \
    READ_LINE(CaptionFile, Line);                                                                                      \
    PStrStore(Line, HighScoreCaptions[Index], 255)
#define READ_ADDED_CAPTION(Index)                                                                                      \
    READ_LINE(CaptionFile, Line);                                                                                      \
    PStrStore(Line, AdditionalHighScoreCaptionsPtr[Index], 255)
void LoadHighScoreCaptions(void *UnusedWindow)
{
    TText CaptionFile;
    uint8_t Line[256];
    int IoStatus;
    uint8_t Temp[256];
    AssignText(CaptionFile,
               (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_LITERAL(0x283F)), Temp)); /* highscor.txt */
    ResetText(CaptionFile);
    READ_CAPTION(0);
    READ_CAPTION(1);
    READ_CAPTION(2);
    READ_CAPTION(3);
    READ_CAPTION(4);
    READ_CAPTION(5);
    READ_CAPTION(6);
    READ_CAPTION(7);
    READ_CAPTION(8);
    READ_CAPTION(9);
    READ_CAPTION(10);
    READ_CAPTION(11);
    READ_CAPTION(12);
    READ_CAPTION(13);
    READ_CAPTION(14);
    READ_CAPTION(15);
    IoStatus = IOResult();
    (void)IoStatus;
    CloseText(CaptionFile);
#ifdef ENGLISH
    AssignText(CaptionFile, (PStrLoad(Temp, UpgradeDirectoryPath), PStrCat(Temp, CODE_TEXT("highsco2.txt")), Temp));
    ResetText(CaptionFile);
    READ_ADDED_CAPTION(0);
    READ_ADDED_CAPTION(1);
    READ_ADDED_CAPTION(2);
    READ_ADDED_CAPTION(3);
    READ_ADDED_CAPTION(4);
    READ_ADDED_CAPTION(5);
    IoStatus = IOResult();
    CloseText(CaptionFile);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00082bf0 */
#define NO_CAPTION CODE_LITERAL(0x2BE1)
#ifdef ENGLISH
#define CATEGORY_WIDTH 126
#define CATEGORY_HEIGHT 13
#else
#define CATEGORY_WIDTH 160
#define CATEGORY_HEIGHT 16
#endif
#define INITIALIZE_CATEGORY(Index, Caption, Left, Top, Category)                                                       \
    TExtendedBitmapToggle__Initialize(&Window->CategoryToggleBitmap, &Window->SelectedCategoryToggleBitmap, Caption,   \
                                      0, 9, 10, Left, Top, CATEGORY_WIDTH, CATEGORY_HEIGHT,                            \
                                      VMT_OFFSET(THighScoreCategory##Category##Toggle_VMT),                            \
                                      &Window->CategoryToggles[Index])
#define SELECT_CATEGORY(Index)                                                                                         \
    Window->CategoryToggles[Index].Toggle.Selected = 1;                                                                \
    VMT_METHOD(TPlainMethod, Window->CategoryToggles[Index].Toggle.Label.Control,                                      \
               VMT_ACTIVATE)(&Window->CategoryToggles[Index])
#define INITIALIZE_ACTION_BUTTON(Button, Caption, Left, Type)                                                          \
    TBitmapButton__Initialize(&Window->ActionButtonBitmap, &Window->PressedActionButtonBitmap,                         \
                              HighScoreCaptions[Caption], 9, Left, 265, 100, 20, VMT_OFFSET(Type##_VMT),               \
                              &Window->Button)
void InitializeHighScoreWindow(Thighscoreform *Window)
{
    uint16_t UnusedFrameWords[3];
    uint8_t Temp[256];
    (void)UnusedFrameWords;
    SortAndSaveHighScoreTables(Window);
    CREATE_BITMAP(Window->HighScoreBackgroundBitmap);
    CREATE_BITMAP(Window->ActionButtonBitmap);
    CREATE_BITMAP(Window->PressedActionButtonBitmap);
    CREATE_BITMAP(Window->CategoryToggleBitmap);
    CREATE_BITMAP(Window->SelectedCategoryToggleBitmap);
#ifdef ENGLISH
#define LOAD_PICTURES()                                                                                                \
    LOAD_FILE(UpgradeDirectoryPath, CODE_TEXT("highsco2.bmp"), HighScoreBackgroundBitmap);                             \
    LOAD_FILE(BitmapDirectory, CODE_TEXT("highbu.bmp"), ActionButtonBitmap);                                           \
    LOAD_FILE(BitmapDirectory, CODE_TEXT("highbupr.bmp"), PressedActionButtonBitmap);                                  \
    LOAD_FILE(UpgradeDirectoryPath, CODE_TEXT("strakn2.bmp"), CategoryToggleBitmap);                                   \
    LOAD_FILE(UpgradeDirectoryPath, CODE_TEXT("strakn2p.bmp"), SelectedCategoryToggleBitmap)
#define LOAD_FILE(Directory, Name, Bitmap)                                                                             \
    TGraphic__LoadFromFile((PStrLoad(Temp, Directory), PStrCat(Temp, Name), Temp), Window->Bitmap)
    LOAD_PICTURES();
    LOAD_PICTURES(); /* the original loads all five twice */
#else
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BA4), Window->HighScoreBackgroundBitmap);    /* highscor.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BB1), Window->ActionButtonBitmap);           /* highbu.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BBC), Window->PressedActionButtonBitmap);    /* highbupr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BC9), Window->CategoryToggleBitmap);         /* strakn.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BD4), Window->SelectedCategoryToggleBitmap); /* straknpr.bmp */
#endif
    INITIALIZE_ACTION_BUTTON(CloseButton, 1, 528, TNativeHighScoreCloseButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TNativeHighScoreBackButton_VMT), &Window->BackButton);
    INITIALIZE_ACTION_BUTTON(ClearButton, 2, 421, TNativeHighScoreClearButton);
#ifdef ENGLISH
    INITIALIZE_CATEGORY(0, HighScoreCaptions[4], 3, 230, 1);
    INITIALIZE_CATEGORY(1, HighScoreCaptions[5], 3, 247, 2);
    INITIALIZE_CATEGORY(2, HighScoreCaptions[6], 3, 264, 3);
    INITIALIZE_CATEGORY(3, HighScoreCaptions[7], 3, 281, 4);
    INITIALIZE_CATEGORY(4, HighScoreCaptions[8], 129, 230, 5);
    INITIALIZE_CATEGORY(5, HighScoreCaptions[9], 129, 247, 6);
    INITIALIZE_CATEGORY(7, AdditionalHighScoreCaptionsPtr[0], 129, 264, 8);
    INITIALIZE_CATEGORY(8, AdditionalHighScoreCaptionsPtr[1], 129, 281, 9);
    INITIALIZE_CATEGORY(9, AdditionalHighScoreCaptionsPtr[2], 265, 230, 10);
    INITIALIZE_CATEGORY(10, AdditionalHighScoreCaptionsPtr[3], 265, 247, 11);
    INITIALIZE_CATEGORY(11, AdditionalHighScoreCaptionsPtr[4], 265, 264, 12);
    INITIALIZE_CATEGORY(12, AdditionalHighScoreCaptionsPtr[5], 265, 281, 13);
    INITIALIZE_CATEGORY(6, HighScoreCaptions[10], 421, 230, 0);
#else
    INITIALIZE_CATEGORY(0, HighScoreCaptions[4], 8, 237, 1);
    INITIALIZE_CATEGORY(1, HighScoreCaptions[5], 8, 257, 2);
    INITIALIZE_CATEGORY(2, HighScoreCaptions[6], 8, 277, 3);
    INITIALIZE_CATEGORY(3, HighScoreCaptions[7], 192, 237, 4);
    INITIALIZE_CATEGORY(4, HighScoreCaptions[8], 192, 257, 5);
    INITIALIZE_CATEGORY(5, HighScoreCaptions[9], 192, 277, 6);
    INITIALIZE_CATEGORY(6, HighScoreCaptions[10], 392, 237, 0);
#endif
    TControl__SetHeight(300, Window);
    TControl__SetWidth(640, Window);
    TControl__SetHeight(300, Window->Bild);
    TControl__SetWidth(640, Window->Bild);
    TControl__SetTop(0, Window->Bild);
    TControl__SetLeft(0, Window->Bild);
    FIT_PANEL(Window, Window->Bild)
    TControl__SetTop((DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((DisplayWidth - Window->Form.Width) / 2, Window);
    switch ((int8_t)ScenarioIndex) {
        case 0:
            SELECT_CATEGORY(6);
            break;
        case 1:
            SELECT_CATEGORY(0);
            break;
        case 2:
            SELECT_CATEGORY(1);
            break;
        case 3:
            SELECT_CATEGORY(2);
            break;
        case 4:
            SELECT_CATEGORY(3);
            break;
        case 5:
            SELECT_CATEGORY(4);
            break;
        case 6:
            SELECT_CATEGORY(5);
            break;
#ifdef ENGLISH
        case 8:
            SELECT_CATEGORY(7);
            break;
        case 9:
            SELECT_CATEGORY(8);
            break;
        case 10:
            SELECT_CATEGORY(9);
            break;
        case 11:
            SELECT_CATEGORY(10);
            break;
        case 12:
            SELECT_CATEGORY(11);
            break;
        case 13:
            SELECT_CATEGORY(12);
            break;
#endif
    }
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
    FreeMem(HighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(THighScoreRow));
#ifdef ENGLISH
    FreeMem(LegacyHighScoreTablePtr, HIGH_SCORE_ROWS * sizeof(TLegacyHighScoreRow));
    FreeMem(AdditionalHighScoreCaptionsPtr, 6 * sizeof(TCaption));
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083183 */
void InitializeHighScoreResources(void *Window)
{
    HighScoreCaptionsPtr = GetMem(0x1000);
    *(void *NEAR *)&HighScoreTablePtr = GetMem(HIGH_SCORE_ROWS * sizeof(THighScoreRow));
#ifdef ENGLISH
    *(void *NEAR *)&LegacyHighScoreTablePtr = GetMem(HIGH_SCORE_ROWS * sizeof(TLegacyHighScoreRow));
    *(void *NEAR *)&AdditionalHighScoreCaptionsPtr = GetMem(6 * sizeof(TCaption));
#endif
    LoadHighScoreCaptions(Window);
    ReadHighScoreFiles(Window);
}
#endif

/* Control.HandleMouseUp (VMT slot 0x20) on an embedded control at Self + Offset */
#define MOUSE_UP(Self, Button)                                                                                         \
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, VMT_MOUSE_UP)(X, Y, (Self)->Bild, &(Self)->Button)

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
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, VMT_MOUSE_DOWN)(X, Y, (Self)->Bild, &(Self)->Button)
#define SELECT_TOGGLE(Self, Index) SelectBitmapToggleAtPoint(X, Y, (Self)->Bild, &(Self)->CategoryToggles[Index].Toggle)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000831bc */
void Thighscoreform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, Thighscoreform *Self)
{
    if ((Shift & 8) != 0 && /* ssLeft */
        (MOUSE_DOWN(Self, CloseButton) || MOUSE_DOWN(Self, BackButton) ||
         MOUSE_DOWN(Self, ClearButton) /* Close, Back, Clear buttons */
         || SELECT_TOGGLE(Self, 0) || SELECT_TOGGLE(Self, 1) || SELECT_TOGGLE(Self, 2) || SELECT_TOGGLE(Self, 3) ||
         SELECT_TOGGLE(Self, 4) || SELECT_TOGGLE(Self, 5) ||
#ifdef ENGLISH
         SELECT_TOGGLE(Self, 7) || SELECT_TOGGLE(Self, 8) || SELECT_TOGGLE(Self, 9) || SELECT_TOGGLE(Self, 10) ||
         SELECT_TOGGLE(Self, 11) || SELECT_TOGGLE(Self, 12) ||
#endif
         SELECT_TOGGLE(Self, 6))) /* Category1..6, 8..13, 0 */
        TControl__Refresh(Self->Bild);
}
#endif
