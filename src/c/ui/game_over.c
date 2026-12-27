/* SCHLUSS.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/build_menu.h"
#include "game/game_data.h"
#include "ui/high_scores.h"
#include "game/map_queries.h"
#include "game/sound.h"
#include "game/accounting.h"
#include "ui/finance_menu.h"
#include "ui/help.h"
#include "ui/news_tv.h"
#include "ui/main_window.h"
#include "render/graphics.h"
#include "ui/game_over.h"
#include "ui/background.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0180 */
void TEndingResumeButton__Activate(void *Self)
{
    CloseEndingWindow(EndingWindow);
    TControl__BringToFront(MainScreenFormPtr);
    ResumeMainAnimationTimer();
    if (EndingWindow->MusicWasEnabled != 0)
        StartMusicPlayback();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d01b3 */
void TEndingScoresButton__Activate(void *Self)
{
    TControl__SetEnabled(1, HighscoreFormPtr);
    TControl__SetEnabled(0, EndingWindow);
    ShowHighScoreWindow(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d01df */
void TEndingQuitButton__Activate(void *Self)
{
    TControl__Hide(EndingWindow->Bild);
    PlayQuitMovie(EndingWindow);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0201 */
void TEndingStartMenuButton__Activate(void *Self)
{
    CloseEndingWindow(EndingWindow);
    ReturnToStartMenu();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0218 */
void TEndingCloseButton__Activate(void *Self)
{
    TControl__Hide(EndingWindow->Bild);
    PlayQuitMovie(EndingWindow);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d023a */
/* Nested in LoadEndingText. */
void NEAR SkipEndingTextLines(void *Stream, uint16_t LineCount, uint16_t Enclosing)
{
    uint16_t LineIndex, LastLine;
    LastLine = LineCount;
    for (LineIndex = 1; LineIndex <= LastLine; LineIndex++) {
        ReadLnEnd(Stream);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0288 */
#ifdef ENGLISH
#define ENDING_TEXT_DIRECTORY UpgradeDirectoryPath
#define ENDING_COUNT 14 /* outcomes with a line of their own */
#else
#define ENDING_TEXT_DIRECTORY TextDirectory
#define ENDING_COUNT 8
#endif
#define SUMMARY_LABEL(Number) Window->SummaryLabels[(Number) - 1].Text /* from 1 */
#define A_SPACE CODE_TEXT(" ")
#define READ_TEXT(Text)                                                                                                \
    READ_LINE(CaptionFile, TextLine);                                                                                  \
    PStrStore(TextLine, Text, 255)
#define SKIP_LINES(Count) SkipEndingTextLines(CaptionFile, Count, ENCLOSING_FRAME)
void LoadEndingText(TEndingWindowView *Window)
{
    TText CaptionFile;
    uint8_t TextLine[256], Temp[256], NumberText[256];
    AssignText(CaptionFile, (PStrLoad(Temp, ENDING_TEXT_DIRECTORY), PStrCat(Temp, CODE_TEXT("Schluss.txt")), Temp));
    ResetText(CaptionFile);
    READ_TEXT(SUMMARY_LABEL(1));
    READ_TEXT(SUMMARY_LABEL(2));
    if (EndingFinanceColorState[SCENARIO_WON_FLAG] != 0 && ScenarioStateFlags[SCENARIO_CHEAT_USED_FLAG] == 0) {
        READ_TEXT(SUMMARY_LABEL(3));
        ReadLnEnd(CaptionFile);
    } else {
        ReadLnEnd(CaptionFile);
        READ_TEXT(SUMMARY_LABEL(3));
    }
    if (ScenarioStateFlags[SCENARIO_CHEAT_USED_FLAG] != 0) {
        READ_TEXT(SUMMARY_LABEL(4));
        SKIP_LINES(2 * ENDING_COUNT);
    } else {
        ReadLnEnd(CaptionFile);
        if (EndingFinanceColorState[SCENARIO_WON_FLAG] == 0)
            SKIP_LINES(ENDING_COUNT);
        switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
#ifdef ENGLISH
            case SCENARIO_RETIREMENT:
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(13);
                break;
            case SCENARIO_TUTORIAL:
                ReadLnEnd(CaptionFile);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(12);
                break;
            case SCENARIO_MONEY:
                SKIP_LINES(2);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(11);
                break;
            case SCENARIO_GUESTS:
                SKIP_LINES(3);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(10);
                break;
            case SCENARIO_KING:
                SKIP_LINES(4);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(9);
                break;
            case SCENARIO_LUXURY:
                SKIP_LINES(5);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(8);
                break;
            case SCENARIO_SURFER:
                SKIP_LINES(6);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(7);
                break;
            case SCENARIO_ECO:
                SKIP_LINES(7);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(6);
                break;
            case SCENARIO_EAST_FRISIA:
                SKIP_LINES(8);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(5);
                break;
            case SCENARIO_CAMPER:
                SKIP_LINES(9);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(4);
                break;
            case SCENARIO_BED_AND_BREAKFAST:
                SKIP_LINES(10);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(3);
                break;
            case SCENARIO_PR_MIRACLE:
                SKIP_LINES(11);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(2);
                break;
            case SCENARIO_HURRY:
                SKIP_LINES(12);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(1);
                break;
            case SCENARIO_CHALLENGE:
                SKIP_LINES(13);
                READ_TEXT(SUMMARY_LABEL(4));
                break;
#else
            case SCENARIO_RETIREMENT:
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(7);
                break;
            case SCENARIO_TUTORIAL:
                ReadLnEnd(CaptionFile);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(6);
                break;
            case SCENARIO_MONEY:
                SKIP_LINES(2);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(5);
                break;
            case SCENARIO_GUESTS:
                SKIP_LINES(3);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(4);
                break;
            case SCENARIO_KING:
                SKIP_LINES(4);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(3);
                break;
            case SCENARIO_LUXURY:
                SKIP_LINES(5);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(2);
                break;
            case SCENARIO_SURFER:
                SKIP_LINES(6);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(1);
                break;
            case SCENARIO_ECO:
                SKIP_LINES(7);
                READ_TEXT(SUMMARY_LABEL(4));
                break;
#endif
        }
        if (EndingFinanceColorState[SCENARIO_WON_FLAG] != 0)
            SKIP_LINES(ENDING_COUNT);
    }
    READ_LINE(CaptionFile, TextLine);
    PStrStore((PStrLoad(Temp, TextLine), PStrCat(Temp, A_SPACE),
               PStrCat(Temp, (FormatScaledInteger(NumberText, ComputeActorNetWorth(1)), NumberText)), Temp),
              SUMMARY_LABEL(5), 255);
    READ_LINE(CaptionFile, TextLine);
    PStrStore((PStrLoad(Temp, SUMMARY_LABEL(5)), PStrCat(Temp, A_SPACE), PStrCat(Temp, TextLine), Temp),
              SUMMARY_LABEL(5), 255);
    READ_LINE(CaptionFile, TextLine);
    PStrStore((PStrLoad(Temp, TextLine), PStrCat(Temp, A_SPACE),
               PStrCat(Temp, (IntToStr(NumberText, SumRecentFinanceHistory(1, FinanceMenuFormPtr)), NumberText)), Temp),
              SUMMARY_LABEL(6), 255);
    READ_LINE(CaptionFile, TextLine);
    PStrStore((PStrLoad(Temp, SUMMARY_LABEL(6)), PStrCat(Temp, A_SPACE), PStrCat(Temp, TextLine), Temp),
              SUMMARY_LABEL(6), 255);
    READ_LINE(CaptionFile, TextLine);
    PStrStore((PStrLoad(Temp, TextLine), PStrCat(Temp, A_SPACE),
               PStrCat(Temp, (IntToStr(NumberText, EndingRatingScore), NumberText)), Temp),
              SUMMARY_LABEL(7), 255);
    READ_LINE(CaptionFile, TextLine);
    PStrStore((PStrLoad(Temp, SUMMARY_LABEL(7)), PStrCat(Temp, A_SPACE), PStrCat(Temp, TextLine), Temp),
              SUMMARY_LABEL(7), 255);
    READ_TEXT(SUMMARY_LABEL(8));
    READ_TEXT(Window->SummaryButtons[0].Text);
    READ_TEXT(Window->SummaryButtons[1].Text);
    READ_TEXT(Window->SummaryButtons[2].Text);
    READ_TEXT(Window->SummaryButtons[3].Text);
    CloseText(CaptionFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d09a5 */
#define NO_CAPTION CODE_TEXT("")
#define INITIALIZE_BUTTON(Index, Left, Type)                                                                           \
    TBitmapButton__Initialize(&Window->Bitmaps[2], &Window->Bitmaps[3], NO_CAPTION, 9, Left, 294, 90, 22,              \
                              VMT_OFFSET(Type##_VMT), &Window->SummaryButtons[Index])
#define INITIALIZE_LABEL(Index, FontIndex, Top, Width, Height)                                                         \
    TTextLabel__Initialize(NO_CAPTION, 1, FontIndex, 16, Top, Width, Height, VMT_OFFSET(TNativeTextLabel_VMT),         \
                           &Window->SummaryLabels[Index])
void InitializeEndingWindow(TEndingWindowView *Window)
{
    void *With;
    uint8_t Temp[252];
    Window->MusicActive = 0;
    CREATE_BITMAP(Window->Bitmaps[0]);
    CREATE_BITMAP(Window->Bitmaps[1]);
    CREATE_BITMAP(Window->Bitmaps[2]);
    CREATE_BITMAP(Window->Bitmaps[3]);
    LOAD_BITMAP(Temp, CODE_TEXT("schlrahm.bmp"), Window->Bitmaps[1]);
    LOAD_BITMAP(Temp, CODE_TEXT("schlkn.bmp"), Window->Bitmaps[2]);
    LOAD_BITMAP(Temp, CODE_TEXT("schlknpr.bmp"), Window->Bitmaps[3]);
    INITIALIZE_BUTTON(0, 15, TNativeEndingResumeButton);
    INITIALIZE_BUTTON(1, 119, TNativeEndingScoresButton);
    INITIALIZE_BUTTON(2, 223, TNativeEndingQuitButton);
    INITIALIZE_BUTTON(3, 327, TEndingStartMenuButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[SHARED_BITMAP_CLOSE], &SharedButtonBitmaps[SHARED_BITMAP_CLOSE_PRESSED], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TNativeEndingCloseButton_VMT), &Window->SummaryButtons[4]);
    INITIALIZE_LABEL(0, 1, 0, 416, 16);
    INITIALIZE_LABEL(1, 9, 32, 400, 32);
    INITIALIZE_LABEL(2, 9, 74, 400, 32);
    INITIALIZE_LABEL(3, 9, 116, 400, 32);
    INITIALIZE_LABEL(4, 9, 158, 400, 32);
    INITIALIZE_LABEL(5, 9, 200, 400, 32);
    INITIALIZE_LABEL(6, 9, 242, 400, 16);
    INITIALIZE_LABEL(7, 9, 268, 400, 16);
    TControl__SetHeight(330, Window);
    TControl__SetWidth(442, Window);
    With = (void *)Window->Bild;
    TControl__SetHeight(320, With);
    TControl__SetWidth(432, With);
    TControl__SetLeft(0, With);
    TControl__SetTop(0, With);
    With = (void *)Window->Image1;
    TControl__SetHeight(330, With);
    TControl__SetWidth(442, With);
    TControl__SetLeft(0, With);
    TControl__SetTop(0, With);
    TCanvas__Draw(0, 0, Window->Bitmaps[1], TImage__GetCanvas(With));
    With = (void *)Window->Panel1;
    TControl__SetHeight(320, With);
    TControl__SetWidth(432, With);
    TControl__SetLeft(5, With);
    TControl__SetTop(5, With);
    TControl__SetTop((DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((DisplayWidth - Window->Form.Width) / 2, Window);
    TControl__SetEnabled(1, Window);
    LoadEndingText(Window);
    TTimer__SetEnabled(1, Window->Timer1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0e1a */
void FreeEndingWindowBitmaps(TEndingWindowView *BitmapView)
{
    TObject__Free(BitmapView->Bitmaps[2]);
    TObject__Free(BitmapView->Bitmaps[3]);
    TObject__Free(BitmapView->Bitmaps[0]);
    TObject__Free(BitmapView->Bitmaps[1]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0e68 */
void PlayQuitMovie(TEndingWindowView *Window)
{
    uint8_t Temp[256];
    TControl__SetHeight(330, Window);
    TControl__SetWidth(442, Window);
    TControl__Show(Window->Image1);
    Window->FilmPlaying = 0;
    Window->MovieExitMode = MOVIE_EXIT_QUIT;
    TApplication__ProcessMessages(Application);
    TWinControl__SetFocus(DummyFormPtr);
    TControl__SetEnabled(1, DummyFormPtr);
    DeactivateWaveMixer();
    PStrStore((PStrLoad(Temp, MovieDirectory), PStrCat(Temp, CODE_TEXT("ABEnde.avi")), Temp),
              MEDIA_FILE_NAME(Window->Filmplayer), 255);
    TMediaPlayer__Open(Window->Filmplayer);
    TMediaPlayer__Play(Window->Filmplayer);
    Window->FilmPlaying = 1;
    TApplication__ProcessMessages(Application);
    TControl__Show(Window->Panel1);
    TControl__BringToFront(Window->Panel1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0f52 */
void ShowQuitMovie(void *EndingForm)
{
    PauseMainAnimationTimer();
    CloseNewsMonitor();
    SaveAndDisableOtherWindows(WINDOW_INDEX_ENDING);
    TApplication__ProcessMessages(Application);
    InitializeEndingWindow(EndingForm);
    TForm__Show(EndingForm);
    PlayQuitMovie(EndingForm);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1016 */
#define PLAY_FILE(Player, Directory, Name)                                                                             \
    PStrStore((PStrLoad(Temp, Directory), PStrCat(Temp, Name), Temp), MEDIA_FILE_NAME(Window->Player), 255)
void ShowGameOutcomeMovie(TEndingWindowView *Window)
{
    uint8_t Temp[256];
    TControl__Show(Window->Image1);
    Window->FilmPlaying = 0;
    Window->MovieExitMode = MOVIE_EXIT_SUMMARY;
    PauseMainAnimationTimer();
    Window->MusicWasEnabled = MusicEnabled;
    StopMusicPlayback();
    CollapseControlHeight(ContextHintFormPointer);
    CloseNewsMonitor();
    SaveAndDisableOtherWindows(WINDOW_INDEX_ENDING);
    InitializeEndingWindow(Window);
    TForm__Show(Window);
    TApplication__ProcessMessages(Application);
    TWinControl__SetFocus(DummyFormPtr);
    TControl__SetEnabled(1, DummyFormPtr);
    if (EndingFinanceColorState[SCENARIO_WON_FLAG] != 0 && ScenarioStateFlags[SCENARIO_CHEAT_USED_FLAG] == 0) {
        PLAY_FILE(MusikPlayer, MusicDirectory, CODE_TEXT("gewonn.mid"));
        switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
            case SCENARIO_RETIREMENT:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABrente.avi"));
                break;
            case SCENARIO_MONEY:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABgeld.avi"));
                break;
            case SCENARIO_KING:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABking.avi"));
                break;
            case SCENARIO_GUESTS:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABleute.avi"));
                break;
            case SCENARIO_ECO:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABoeko.avi"));
                break;
            case SCENARIO_SURFER:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABsurfer.avi"));
                break;
            case SCENARIO_LUXURY:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABluxus.avi"));
                break;
        }
#ifdef ENGLISH
        switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
            case SCENARIO_EAST_FRISIA:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABFries.avi"));
                break;
            case SCENARIO_CAMPER:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABCamper.avi"));
                break;
            case SCENARIO_BED_AND_BREAKFAST:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABBBonly.avi"));
                break;
            case SCENARIO_PR_MIRACLE:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABPRWund.avi"));
                break;
            case SCENARIO_HURRY:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABHurry.avi"));
                break;
            case SCENARIO_CHALLENGE:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABChalle.avi"));
                break;
        }
#endif
    } else {
        PLAY_FILE(MusikPlayer, MusicDirectory, CODE_TEXT("pleite.mid"));
        PLAY_FILE(Filmplayer, MovieDirectory, CODE_TEXT("ABPleite.avi"));
    }
    DeactivateWaveMixer();
    TMediaPlayer__Open(Window->MusikPlayer);
    TMediaPlayer__Play(Window->MusikPlayer);
    Window->MusicActive = 1;
    TMediaPlayer__Open(Window->Filmplayer);
    TMediaPlayer__Play(Window->Filmplayer);
    Window->FilmPlaying = 1;
    TApplication__ProcessMessages(Application);
    TControl__Show(Window->Panel1);
    TControl__BringToFront(Window->Panel1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1340 */
#define ENABLE_SUMMARY_LABEL(Index)                                                                                    \
    VMT_METHOD(TDrawMethod, Window->SummaryLabels[Index].Control, VMT_ENABLE)                                          \
    (Window->Bild, &Window->SummaryLabels[Index])
#define ENABLE_SUMMARY_BUTTON(Index)                                                                                   \
    VMT_METHOD(TDrawMethod, Window->SummaryButtons[Index].Control, VMT_ENABLE)                                         \
    (Window->Bild, &Window->SummaryButtons[Index])
void ShowEndingSummary(TEndingWindowView *Window)
{
    uint8_t Temp[256];
    TControl__Hide(Window->Image1);
    TControl__SetHeight(320, Window);
    TControl__SetWidth(432, Window);
    TControl__SetTop((DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((DisplayWidth - Window->Form.Width) / 2, Window);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_TEXT("schluss.bmp"));
    TGraphic__LoadFromFile(Temp, Window->Bitmaps[0]);
    TCanvas__Draw(0, 0, Window->Bitmaps[0], TImage__GetCanvas(Window->Bild));
    if (EndingFinanceColorState[SCENARIO_WON_FLAG] != 0 && ScenarioStateFlags[SCENARIO_CHEAT_USED_FLAG] == 0)
        ENABLE_SUMMARY_BUTTON(0);
    ENABLE_SUMMARY_BUTTON(1);
    ENABLE_SUMMARY_BUTTON(2);
    ENABLE_SUMMARY_BUTTON(3);
    ENABLE_SUMMARY_BUTTON(4);
    ENABLE_SUMMARY_LABEL(0);
    ENABLE_SUMMARY_LABEL(1);
    ENABLE_SUMMARY_LABEL(2);
    ENABLE_SUMMARY_LABEL(3);
    ENABLE_SUMMARY_LABEL(4);
    ENABLE_SUMMARY_LABEL(5);
    ENABLE_SUMMARY_LABEL(6);
    if (EndingHasRecordedHighScore != 0)
        ENABLE_SUMMARY_LABEL(7);
    TControl__Show(Window->Bild);
    TControl__SetEnabled(1, Window->Bild);
    TControl__SetEnabled(1, Window);
    TWinControl__SetFocus(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1593 */
void CloseEndingWindow(TEndingWindowView *WindowView)
{
    TForm__Hide(WindowView);
    TTimer__SetEnabled(0, WindowView->Timer1);
    if (WindowView->MusicActive != 0) {
        TMediaPlayer__Stop(WindowView->MusikPlayer);
        TMediaPlayer__Eject(WindowView->MusikPlayer);
        TMediaPlayer__Close(WindowView->MusikPlayer);
        WindowView->MusicActive = 0;
    }
    RestoreWindowEnabledStates();
    TControl__Hide(EndingWindow->Bild);
    FreeEndingWindowBitmaps(EndingWindow);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1613 */
/* VMT slots 0x1C and 0x20: HandleMouseDown and HandleMouseUp */
#define SUMMARY_BUTTON(Index, Slot)                                                                                    \
    VMT_METHOD(TPointerMethod, Self->SummaryButtons[Index].Control, Slot)                                              \
    (X, Y, Self->Bild, &Self->SummaryButtons[Index])
void TSchlussform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TEndingWindowView *Self)
{
    if (SUMMARY_BUTTON(0, 0x1C) || SUMMARY_BUTTON(1, 0x1C) || SUMMARY_BUTTON(2, 0x1C) || SUMMARY_BUTTON(3, 0x1C) ||
        SUMMARY_BUTTON(4, 0x1C))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d16e0 */
void TSchlussform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TEndingWindowView *Self)
{
    if (SUMMARY_BUTTON(0, 0x20) || SUMMARY_BUTTON(1, 0x20) || SUMMARY_BUTTON(2, 0x20) || SUMMARY_BUTTON(3, 0x20) ||
        SUMMARY_BUTTON(4, 0x20))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d17ad */
void FinishEndingMovie(TEndingWindowView *Window)
{
    if (Window->FilmPlaying != 0) {
        Window->FilmPlaying = 0;
        switch (Window->MovieExitMode) {
            case MOVIE_EXIT_SUMMARY:
                TMediaPlayer__Stop(Window->Filmplayer);
                TMediaPlayer__Eject(Window->Filmplayer);
                TMediaPlayer__Close(Window->Filmplayer);
                TControl__Hide(Window->Panel1);
                ShowEndingSummary(Window);
                break;
            case MOVIE_EXIT_QUIT:
                TMediaPlayer__Stop(Window->Filmplayer);
                TMediaPlayer__Eject(Window->Filmplayer);
                TMediaPlayer__Close(Window->Filmplayer);
                TControl__Hide(Window->Panel1);
                CloseEndingWindow(EndingFormPtr);
                ReleaseGameSession();
                Halt(0);
                break;
        }
        ActivateWaveMixer();
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d187f */
#define ENDING_LOOP(Temp) (PStrLoad(Temp, MusicDirectory), PStrCat(Temp, CODE_TEXT("endeloop.mid")), Temp)
#define FILM_FINISHED(Player) FINISHED(Player)
#define FINISHED(Player) (TMediaPlayer__GetLength(Player) == TMediaPlayer__GetPosition(Player))
void TSchlussform__Timer1Timer(TObject Sender, TEndingWindowView *Self)
{
    uint8_t Name[256], NewName[256];
    if (Self->FilmPlaying != 0 && FILM_FINISHED(Self->Filmplayer))
        FinishEndingMovie(Self);
    if (Self->MusicActive != 0 && FINISHED(Self->MusikPlayer)) {
        if (PStrDiffer(MEDIA_FILE_NAME(Self->MusikPlayer), ENDING_LOOP(Name)) != 0) {
            TMediaPlayer__Eject(Self->MusikPlayer);
            PStrStore(ENDING_LOOP(NewName), MEDIA_FILE_NAME(Self->MusikPlayer), 255);
            TMediaPlayer__Open(Self->MusikPlayer);
        }
        TMediaPlayer__Play(Self->MusikPlayer);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d198a */
void TSchlussform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self)
{
    FinishEndingMovie(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d199b */
void TSchlussform__Panel1Click(TObject Sender, void *Self)
{
    FinishEndingMovie(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19ac */
void ResetLodgingList(void)
{
    LodgingHeadOffset = 0;
    LodgingCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19be */
void ResetFacilityList(void)
{
    FacilityHeadOffset = 0;
    FacilityCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19d0 */
void ResetPlacementList(void)
{
    PlacementHeadOffset = 0;
    PlacementNodeCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19e2 */
void ResetLodgingReferences(TRegionChildReference **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19f5 */
void ResetFacilityReferences(TRegionChildReference **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1a08 */
void AddLodgingNode(uint8_t TileX, uint8_t TileY, uint8_t StructureKind)
{
    TLodgingNode *Node;
    TRegionState *Parent;
    TLodgingNode *With; /* with Node^ */
    Node = GetMem(LODGING_NODE_BYTES);
    With = Node;
    With->Node.X = TileX;
    With->Node.Y = TileY;
    With->Node.Condition = FULL_BUILDING_CONDITION;
    With->Node.StructureKind = StructureKind;
    With->Fee = BuildingPrices[With->Node.StructureKind].RevenueRate;
    With->ValueRatioScore = 80;
    With->TouristTileCount = 0;
    With->Node.WeightedTargetPercent = PlacementRules[With->Node.StructureKind].BaseScore;
    With->OccupiedGuests = 0;
    With->RequestedCount = 0;
    With->Node.DistanceLookupValue = (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
        With->Node.X, With->Node.Y, Footprints[With->Node.StructureKind].Width + With->Node.X - 1,
        Footprints[With->Node.StructureKind].Height + With->Node.Y - 1)];
    With->Node.Next = LodgingListHead;
    LodgingListHead = &Node->Node;
    LodgingCount++;
    Parent = FindRegionById(GetRegionIdAtCell(LodgingListHead->X, LodgingListHead->Y));
    PrependLodgingReference(&Parent->LodgingReferences, LodgingListHead);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1b3e */
void AddFacilityNode(uint8_t TileX, uint8_t TileY, uint8_t StructureKind)
{
    TFacilityNode *Node;
    TRegionState *Parent;
    TFacilityNode *With; /* with Node^ */
    Node = GetMem(FACILITY_NODE_BYTES);
    With = Node;
    With->Node.StructureKind = StructureKind;
    With->Node.X = TileX;
    With->Node.Y = TileY;
    With->Node.DistanceLookupValue = (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
        With->Node.X, With->Node.Y, Footprints[With->Node.StructureKind].Width + With->Node.X - 1,
        Footprints[With->Node.StructureKind].Height + With->Node.Y - 1)];
    With->Node.Condition = FULL_BUILDING_CONDITION;
    With->Node.Next = FacilityListHead;
    With->Node.WeightedTargetPercent = PlacementRules[With->Node.StructureKind].BaseScore;
    With->AllocatedCount = 0;
    With->RequestedCount = 0;
    With->ValueBand = 0;
    With->AllocatedPercent = 0;
    With->Price = BuildingPrices[With->Node.StructureKind].RevenueRate;
    With->ValueRatioScore = 0;
    FacilityListHead = &Node->Node;
    FacilityCount++;
    Parent = FindRegionById(GetRegionIdAtCell(FacilityListHead->X, FacilityListHead->Y));
    PrependFacilityReference(&Parent->FacilityReferences, FacilityListHead);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1c7d */
void AddPlacementNode(uint8_t TileX, uint8_t TileY, uint8_t StructureKind, uint8_t PlacementCategoryIndex)
{
    TPlacementNode *Node;
    TPlacementNode *With; /* with Node^ */
    Node = GetMem(sizeof(TPlacementNode));
    With = Node;
    With->CellX = TileX;
    With->CellY = TileY;
    if (EndingFinanceColorState[FREE_BUILD_MODE_FLAG] != 0)
        With->TicksRemaining = 1;
    else
        With->TicksRemaining = PlacementRules[StructureKind].InitialCountdown;
    With->Kind = StructureKind;
    With->CategoryIndex = PlacementCategoryIndex;
    With->Next = PlacementHead;
    PlacementHead = Node;
    PlacementNodeCount++;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1d05 */
void PrependLodgingReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node;
    TRegionChildReference *With;
    Node = GetMem(sizeof(TRegionChildReference));
    With = Node;
    With->Child = ChildNode;
    With->Next = *Head;
    *Head = Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1d55 */
void PrependFacilityReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node;
    TRegionChildReference *With;
    Node = GetMem(sizeof(TRegionChildReference));
    With = Node;
    With->Child = ChildNode;
    With->Next = *Head;
    *Head = Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1da5 */
void AppendLodgingReferences(TRegionChildReference **Head, TRegionChildReference *SourceHead)
{
    TRegionChildReference *Tail;
    if (*Head == 0)
        *Head = SourceHead;
    else {
        Tail = *Head;
        while (Tail->Next != 0) {
            Tail = Tail->Next;
        }
        Tail->Next = SourceHead;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1e09 */
void AppendFacilityReferences(TRegionChildReference **Head, TRegionChildReference *SourceHead)
{
    TRegionChildReference *Tail;
    if (*Head == 0)
        *Head = SourceHead;
    else {
        Tail = *Head;
        while (Tail->Next != 0) {
            Tail = Tail->Next;
        }
        Tail->Next = SourceHead;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1e6d */
void RemoveLodgingNodeAtTile(uint8_t TileX, uint8_t TileY)
{
    TRegionChildNode *Current, *Previous;
    uint8_t Found;
    TRegionState *Parent;
    if (LodgingListHead == 0)
        return;
    Current = LodgingListHead;
    Previous = LodgingListHead;
    Found = 0;
    if (TileX == LodgingListHead->X && TileY == LodgingListHead->Y) {
        Parent = FindRegionById(GetRegionIdAtCell(LodgingListHead->X, LodgingListHead->Y));
        RemoveLodgingReference(&Parent->LodgingReferences, LodgingListHead);
        LodgingListHead = LodgingListHead->Next;
        FreeMem(Current, LODGING_NODE_BYTES);
        Found = 1;
        LodgingCount--;
    } else {
        Current = LodgingListHead->Next;
        while (Current != 0 && Found == 0) {
            if (TileX == Current->X && TileY == Current->Y)
                Found = 1;
            else {
                Previous = Current;
                Current = Current->Next;
            }
        }
        if (Found) {
            Parent = FindRegionById(GetRegionIdAtCell(Current->X, Current->Y));
            RemoveLodgingReference(&Parent->LodgingReferences, Current);
            Previous->Next = Current->Next;
            FreeMem(Current, LODGING_NODE_BYTES);
            LodgingCount--;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1fe0 */
void RemoveFacilityNodeAtTile(uint8_t TileX, uint8_t TileY)
{
    TRegionChildNode *Current, *Previous;
    uint8_t Found;
    TRegionState *Parent;
    if (FacilityListHead == 0)
        return;
    Current = FacilityListHead;
    Previous = FacilityListHead;
    Found = 0;
    if (TileX == FacilityListHead->X && TileY == FacilityListHead->Y) {
        Parent = FindRegionById(GetRegionIdAtCell(FacilityListHead->X, FacilityListHead->Y));
        RemoveFacilityReference(&Parent->FacilityReferences, FacilityListHead);
        FacilityListHead = FacilityListHead->Next;
        FreeMem(Current, FACILITY_NODE_BYTES);
        Found = 1;
        FacilityCount--;
    } else {
        Current = FacilityListHead->Next;
        while (Current != 0 && Found == 0) {
            if (TileX == Current->X && TileY == Current->Y)
                Found = 1;
            else {
                Previous = Current;
                Current = Current->Next;
            }
        }
        if (Found) {
            Parent = FindRegionById(GetRegionIdAtCell(Current->X, Current->Y));
            RemoveFacilityReference(&Parent->FacilityReferences, Current);
            Previous->Next = Current->Next;
            FreeMem(Current, FACILITY_NODE_BYTES);
            FacilityCount--;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2153 */
void RemovePlacementNode(TPlacementNode *Placement)
{
    TPlacementNode *Current, *Previous;
    uint8_t Found;
    if (PlacementHead != 0) {
        Current = PlacementHead;
        Previous = PlacementHead;
        Found = 0;
        if (PlacementHead == Placement) {
            PlacementHead = PlacementHead->Next;
            FreeMem(Current, sizeof(TPlacementNode));
            Found = 1;
            PlacementNodeCount--;
        } else {
            Current = PlacementHead->Next;
            while (Current != 0 && Found == 0) {
                if (Current == Placement)
                    Found = 1;
                else {
                    Previous = Current;
                    Current = Current->Next;
                }
            }
            if (Found) {
                Previous->Next = Current->Next;
                FreeMem(Current, sizeof(TPlacementNode));
                PlacementNodeCount--;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2243 */
void RemoveLodgingReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node, *Previous;
    uint8_t Found;
    if (*Head != 0) {
        Node = *Head;
        Previous = *Head;
        Found = 0;
        if ((*Head)->Child == ChildNode) {
            *Head = (*Head)->Next;
            FreeMem(Node, 8);
            Found = 1;
        } else {
            Node = (*Head)->Next;
            while (Node != 0 && Found == 0) {
                if (Node->Child == ChildNode)
                    Found = 1;
                else {
                    Previous = Node;
                    Node = Node->Next;
                }
            }
            if (Found) {
                Previous->Next = Node->Next;
                FreeMem(Node, 8);
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d233c */
void RemoveFacilityReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node, *Previous;
    uint8_t Found;
    if (*Head != 0) {
        Node = *Head;
        Previous = *Head;
        Found = 0;
        if ((*Head)->Child == ChildNode) {
            *Head = (*Head)->Next;
            FreeMem(Node, 8);
            Found = 1;
        } else {
            Node = (*Head)->Next;
            while (Node != 0 && Found == 0) {
                if (Node->Child == ChildNode)
                    Found = 1;
                else {
                    Previous = Node;
                    Node = Node->Next;
                }
            }
            if (Found) {
                Previous->Next = Node->Next;
                FreeMem(Node, 8);
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2435 */
void FreeLodgingList(void)
{
    while (LodgingListHead != 0) {
        TRegionChildNode *Next;
        Next = LodgingListHead->Next;
        FreeMem(LodgingListHead, LODGING_NODE_BYTES);
        LodgingListHead = Next;
    }
    LodgingCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2479 */
void FreeFacilityList(void)
{
    while (FacilityListHead != 0) {
        TRegionChildNode *Next;
        Next = FacilityListHead->Next;
        FreeMem(FacilityListHead, FACILITY_NODE_BYTES);
        FacilityListHead = Next;
    }
    FacilityCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d24bd */
void FreePlacementList(void)
{
    while (PlacementHead != 0) {
        TPlacementNode *Next;
        Next = PlacementHead->Next;
        FreeMem(PlacementHead, sizeof(TPlacementNode));
        PlacementHead = Next;
    }
    PlacementCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2501 */
void FreeLodgingReferences(TRegionChildReference **Head)
{
    while (*Head != 0) {
        TRegionChildReference *Next;
        Next = (*Head)->Next;
        FreeMem(*Head, sizeof(TRegionChildReference));
        *Head = Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2549 */
void FreeFacilityReferences(TRegionChildReference **Head)
{
    while (*Head != 0) {
        TRegionChildReference *Next;
        Next = (*Head)->Next;
        FreeMem(*Head, sizeof(TRegionChildReference));
        *Head = Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2591 */
TRegionState *FindRegionById(uint16_t RegionId)
{
    TRegionState *Current;
    uint8_t Found;
    Found = 0;
    Current = RegionHead;
    while (Found == 0 && Current != 0) {
        if (Current->RegionId == (int32_t)RegionId)
            Found = 1;
        else
            Current = Current->Next;
    }
    return Current;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d25fd */
void NEAR CountRegionLandAndPalmTiles(void)
{
    uint8_t TileX, TileY;
    uint16_t RegionId;
    TRegionState *Region;
    for (TileY = 0; TileY <= 250; TileY++) {
        for (TileX = 0; TileX <= 250; TileX++) {
            RegionId = GetRegionIdAtCell(TileX, TileY);
            if (RegionId > 0 && TerrainHeightMap[TileX][TileY] > 0) {
                Region = FindRegionById(RegionId);
                Region->LandTileCount++;
                if (StructureTileKindMap[TileX][TileY] == 12)
                    Region->PalmAndFootprintCount++;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2698 */
uint16_t CreateRegion(void)
{
    uint16_t BandIndex;
    TRegionState *Node, *With;
    HighestRegionId++;
    Node = GetMem(sizeof(TRegionState));
    Node->Next = RegionHead;
    RegionHead = Node;
    With = RegionHead;
    With->RegionId = HighestRegionId;
    With->ClassNineOrTenTileCount = 0;
    With->RequestedTotal = 0;
    With->AllowedTotal = 0;
    ClearRegionStatistics(&With->Boards[1]);
    ClearRegionStatistics(&With->Boards[0]);
    ClearRegionStatistics(&With->Boards[2]);
    ClearRegionStatistics(&With->Boards[3]);
    With->SecondaryRegionCount = 0;
    _AX = 0;
    With->PalmAndFootprintCount = _AX;
    With->LandTileCount = 1;
    ResetLodgingReferences(&With->LodgingReferences);
    ResetFacilityReferences(&With->FacilityReferences);
    With->TileCountBalancePercent = 50;
    With->CompositePercent = 50;
    With->WeightedMeanPercent = 50;
    for (BandIndex = 0; BandIndex <= 9; BandIndex++) {
        With->BandCompositePercents[BandIndex] = 50;
        With->BandScoreInputs[BandIndex] = 50;
    }
    return HighestRegionId;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d27a5 */
#define ADD_BOARD(Index)                                                                                               \
    RecordStore((AddRegionStatistics(&Sum, &With->Boards[Index], &Source->Boards[Index]), &Sum), &With->Boards[Index], \
                sizeof Sum)
uint16_t MergeRegions(uint16_t TargetId, uint16_t SourceId)
{
    uint8_t HalfX, TileY;
    TRegionState *Source, *Target;
    uint16_t BandIndex;
    TRegionState *With; /* with Target^ */
    TRegionStatistics Sum;
    if (TargetId == 0)
        return SourceId;
    else if (SourceId == 0 || SourceId == TargetId)
        return TargetId;

    Source = FindRegionById(SourceId);
    Target = FindRegionById(TargetId);
    With = Target;
    With->ClassNineOrTenTileCount = With->ClassNineOrTenTileCount + Source->ClassNineOrTenTileCount;
    With->RequestedTotal = With->RequestedTotal + Source->RequestedTotal;
    With->AllowedTotal = With->AllowedTotal + Source->AllowedTotal;
    ADD_BOARD(1);
    ADD_BOARD(0);
    ADD_BOARD(2);
    ADD_BOARD(3);
    With->SecondaryRegionCount = With->SecondaryRegionCount + Source->SecondaryRegionCount;
    With->PalmAndFootprintCount = With->PalmAndFootprintCount + Source->PalmAndFootprintCount;
    With->LandTileCount = With->LandTileCount + Source->LandTileCount;
    AppendLodgingReferences(&With->LodgingReferences, Source->LodgingReferences);
    AppendFacilityReferences(&With->FacilityReferences, Source->FacilityReferences);
    With->TileCountBalancePercent = 50;
    With->CompositePercent = 50;
    With->WeightedMeanPercent = 50;
    for (BandIndex = 0; BandIndex <= 9; BandIndex++) {
        With->BandCompositePercents[BandIndex] = 50;
        With->BandScoreInputs[BandIndex] = 50;
    }
    for (HalfX = 0; HalfX <= 125; HalfX++) {
        for (TileY = 0; TileY <= 250; TileY++) {
            if (TileRegionIdHalfMap[HalfX][TileY] == SourceId) {
                TileRegionIdHalfMap[HalfX][TileY] = TargetId;
            }
        }
    }
    RemoveRegionAndCompactIds(SourceId);
    return Target->RegionId;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2a2b */
void RemoveRegionAndCompactIds(uint16_t RegionId)
{
    TRegionState *Node, *Previous, *Next, *NewHead;
    uint16_t HalfX, TileY;
    if (HighestRegionId == RegionId) {
        Node = RegionHead->Next;
        FreeMem(RegionHead, sizeof(TRegionState));
        RegionHead = Node;
    } else {
        if (RegionId + 1 == HighestRegionId) {
            Node = RegionHead->Next;
            RegionHead->Next = Node->Next;
            FreeMem(Node, sizeof(TRegionState));
            RegionHead->RegionId = RegionId;
        } else {
            Previous = FindRegionById(RegionId + 1);
            Node = Previous->Next;
            Next = Node->Next;
            NewHead = RegionHead->Next;
            Previous->Next = RegionHead;
            RegionHead->Next = Next;
            RegionHead = NewHead;
            FreeMem(Node, sizeof(TRegionState));
            Previous->Next->RegionId = RegionId;
        }
        for (HalfX = 0; HalfX <= 125; HalfX++) {
            for (TileY = 0; TileY <= 250; TileY++) {
                if (TileRegionIdHalfMap[HalfX][TileY] == HighestRegionId)
                    TileRegionIdHalfMap[HalfX][TileY] = RegionId;
            }
        }
    }
    HighestRegionId--;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2bba */
void InitializeRegionList(void)
{
    int RegionIndex, BandIndex;
    TRegionState *Node;
    int Last;
    TRegionState *With;
    RegionHead = 0;
    Last = HighestRegionId;
    for (RegionIndex = 1; RegionIndex <= Last; RegionIndex++) {
        Node = GetMem(sizeof(TRegionState));
        Node->Next = RegionHead;
        RegionHead = Node;
        With = RegionHead;
        With->RegionId = RegionIndex;
        With->ClassNineOrTenTileCount = 0;
        With->RequestedTotal = 0;
        With->AllowedTotal = 0;
        ClearRegionStatistics(&With->Boards[1]);
        ClearRegionStatistics(&With->Boards[0]);
        ClearRegionStatistics(&With->Boards[2]);
        ClearRegionStatistics(&With->Boards[3]);
        With->SecondaryRegionCount = 0;
        _AX = 0;
        With->PalmAndFootprintCount = _AX;
        With->LandTileCount = 0;
        ResetLodgingReferences(&With->LodgingReferences);
        ResetFacilityReferences(&With->FacilityReferences);
        With->TileCountBalancePercent = 50;
        With->CompositePercent = 50;
        With->WeightedMeanPercent = 50;
        for (BandIndex = 0; BandIndex <= 9; BandIndex++) {
            With->BandCompositePercents[BandIndex] = 50;
            With->BandScoreInputs[BandIndex] = 50;
        }
    }
    CountRegionLandAndPalmTiles();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2ce9 */
void FreeRegionList(void)
{
    while (RegionHead != 0) {
        TRegionState *Next;
        Next = RegionHead->Next;
        FreeLodgingReferences(&RegionHead->LodgingReferences);
        FreeFacilityReferences(&RegionHead->FacilityReferences);
        FreeMem(RegionHead, sizeof(TRegionState));
        RegionHead = Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2d49 */
void NEAR RebuildRegionChildReferences(void)
{
    TRegionChildNode *LodgingNode, *FacilityNode;
    TRegionState *Parent;
    for (LodgingNode = LodgingListHead; LodgingNode != 0; LodgingNode = LodgingNode->Next) {
        Parent = FindRegionById(GetRegionIdAtCell(LodgingNode->X, LodgingNode->Y));
        PrependLodgingReference(&Parent->LodgingReferences, LodgingNode);
    }
    for (FacilityNode = FacilityListHead; FacilityNode != 0; FacilityNode = FacilityNode->Next) {
        Parent = FindRegionById(GetRegionIdAtCell(FacilityNode->X, FacilityNode->Y));
        PrependFacilityReference(&Parent->FacilityReferences, FacilityNode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2e05 */
void NEAR ReadLodgingNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Node, *Current;
    uint16_t Last;
    FreeLodgingList();
    BlockRead(StateFile, &LodgingCount, 2, 0);
    if (LodgingCount > 0) {
        *(void *NEAR *)&LodgingListHead = GetMem(LODGING_NODE_BYTES);
        BlockRead(StateFile, LodgingListHead, LODGING_NODE_BYTES, 0);
    }
    Current = LodgingListHead;
    Last = LodgingCount;
    for (NodeIndex = 2; NodeIndex <= Last; NodeIndex++) {
        Node = GetMem(LODGING_NODE_BYTES);
        BlockRead(StateFile, Node, LODGING_NODE_BYTES, 0);
        Current->Next = Node;
        Current = Node;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2ebc */
void NEAR ReadFacilityNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Node, *Current;
    uint16_t Last;
    FreeFacilityList();
    BlockRead(StateFile, &FacilityCount, 2, 0);
    if (FacilityCount > 0) {
        *(void *NEAR *)&FacilityListHead = GetMem(FACILITY_NODE_BYTES);
        BlockRead(StateFile, FacilityListHead, FACILITY_NODE_BYTES, 0);
    }
    Current = FacilityListHead;
    Last = FacilityCount;
    for (NodeIndex = 2; NodeIndex <= Last; NodeIndex++) {
        Node = GetMem(FACILITY_NODE_BYTES);
        BlockRead(StateFile, Node, FACILITY_NODE_BYTES, 0);
        Current->Next = Node;
        Current = Node;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2f73 */
void NEAR WriteLodgingNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Current;
    uint16_t Last;
    Current = LodgingListHead;
    BlockWrite(StateFile, &LodgingCount, 2, 0);
    Last = LodgingCount;
    for (NodeIndex = 1; NodeIndex <= Last; NodeIndex++) {
        BlockWrite(StateFile, Current, LODGING_NODE_BYTES, 0);
        Current = Current->Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2fe1 */
void NEAR WriteFacilityNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Current;
    uint16_t Last;
    Current = FacilityListHead;
    BlockWrite(StateFile, &FacilityCount, 2, 0);
    Last = FacilityCount;
    for (NodeIndex = 1; NodeIndex <= Last; NodeIndex++) {
        BlockWrite(StateFile, Current, FACILITY_NODE_BYTES, 0);
        Current = Current->Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d304f */
void NEAR ReadPlacementNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TPlacementNode *Node;
    uint16_t Last;
    FreePlacementList();
    BlockRead(StateFile, &PlacementNodeCount, 2, 0);
    Last = PlacementNodeCount;
    for (NodeIndex = 1; NodeIndex <= Last; NodeIndex++) {
        Node = GetMem(sizeof(TPlacementNode));
        BlockRead(StateFile, Node, sizeof(TPlacementNode), 0);
        Node->Next = PlacementHead;
        PlacementHead = Node;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d30d0 */
void NEAR WritePlacementNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TPlacementNode *Current;
    uint16_t Last;
    Current = PlacementHead;
    BlockWrite(StateFile, &PlacementNodeCount, 2, 0);
    Last = PlacementNodeCount;
    for (NodeIndex = 1; NodeIndex <= Last; NodeIndex++) {
        BlockWrite(StateFile, Current, sizeof(TPlacementNode), 0);
        Current = Current->Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d313e */
void NEAR ReadRegionNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionState *Node, *Current;
    uint16_t Last;
    FreeRegionList();
    BlockRead(StateFile, &HighestRegionId, 2, 0);
    if (HighestRegionId > 0) {
        *(void *NEAR *)&RegionHead = GetMem(sizeof(TRegionState));
        BlockRead(StateFile, RegionHead, sizeof(TRegionState), 0);
        ResetLodgingReferences(&RegionHead->LodgingReferences);
        ResetFacilityReferences(&RegionHead->FacilityReferences);
    }
    Current = RegionHead;
    Last = HighestRegionId;
    for (NodeIndex = 2; NodeIndex <= Last; NodeIndex++) {
        Node = GetMem(sizeof(TRegionState));
        BlockRead(StateFile, Node, sizeof(TRegionState), 0);
        ResetLodgingReferences(&Node->LodgingReferences);
        ResetFacilityReferences(&Node->FacilityReferences);
        Current->Next = Node;
        Current = Node;
    }
    Current->Next = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d3244 */
void NEAR WriteRegionNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionState *Current;
    uint16_t Last;
    BlockWrite(StateFile, &HighestRegionId, 2, 0);
    Current = RegionHead;
    Last = HighestRegionId;
    for (NodeIndex = 1; NodeIndex <= Last; NodeIndex++) {
        BlockWrite(StateFile, Current, sizeof(TRegionState), 0);
        Current = Current->Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d32b5 */
void ReadRegionState(void *StateFile)
{
    ReadRegionNodes(StateFile);
    ReadLodgingNodes(StateFile);
    ReadFacilityNodes(StateFile);
    ReadPlacementNodes(StateFile);
    RebuildRegionChildReferences();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d32df */
void WriteRegionState(void *StateFile)
{
    WriteRegionNodes(StateFile);
    WriteLodgingNodes(StateFile);
    WriteFacilityNodes(StateFile);
    WritePlacementNodes(StateFile);
}
#endif
