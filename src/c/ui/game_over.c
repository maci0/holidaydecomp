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
/* FRAME 4 */
void NEAR SkipEndingTextLines(void *Stream, uint16_t LineCount, uint16_t Enclosing)
{
    struct {
        uint16_t LastLine, LineIndex;
    } L;
    L.LastLine = LineCount;
    L.LineIndex = 1;
    if (L.LineIndex <= L.LastLine) {
        for (;; L.LineIndex++) {
            ReadLnEnd(Stream);
            if (L.LineIndex == L.LastLine)
                break;
        }
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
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
#define A_SPACE CODE_LITERAL(0x286)
#define READ_TEXT(Text)                                                                                                \
    READ_LINE(L.CaptionFile, L.TextLine);                                                                              \
    PStrStore(L.TextLine, Text, 255)
#define SKIP_LINES(Count) SkipEndingTextLines(L.CaptionFile, Count, ENCLOSING_FRAME)
/* FRAME 1024 */
void LoadEndingText(TEndingWindowView *Window)
{
    struct {
        uint8_t NumberText[256], Temp[256], TextLine[256];
        TText CaptionFile;
    } L;
    AssignText(L.CaptionFile, (PStrLoad(L.Temp, ENDING_TEXT_DIRECTORY), PStrCat(L.Temp, CODE_LITERAL(0x26A)),
                               L.Temp)); /* Schluss.txt */
    ResetText(L.CaptionFile);
    READ_TEXT(SUMMARY_LABEL(1));
    READ_TEXT(SUMMARY_LABEL(2));
    if (EndingFinanceColorState[1] != 0 && ScenarioStateFlags[1] == 0) {
        READ_TEXT(SUMMARY_LABEL(3));
        ReadLnEnd(L.CaptionFile);
    } else {
        ReadLnEnd(L.CaptionFile);
        READ_TEXT(SUMMARY_LABEL(3));
    }
    if (ScenarioStateFlags[1] != 0) {
        READ_TEXT(SUMMARY_LABEL(4));
        SKIP_LINES(2 * ENDING_COUNT);
    } else {
        ReadLnEnd(L.CaptionFile);
        if (EndingFinanceColorState[1] == 0)
            SKIP_LINES(ENDING_COUNT);
        switch (ScenarioStateFlags[0]) {
#ifdef ENGLISH
            case 0:
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(13);
                break;
            case 7:
                ReadLnEnd(L.CaptionFile);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(12);
                break;
            case 1:
                SKIP_LINES(2);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(11);
                break;
            case 2:
                SKIP_LINES(3);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(10);
                break;
            case 3:
                SKIP_LINES(4);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(9);
                break;
            case 4:
                SKIP_LINES(5);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(8);
                break;
            case 5:
                SKIP_LINES(6);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(7);
                break;
            case 6:
                SKIP_LINES(7);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(6);
                break;
            case 8:
                SKIP_LINES(8);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(5);
                break;
            case 9:
                SKIP_LINES(9);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(4);
                break;
            case 10:
                SKIP_LINES(10);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(3);
                break;
            case 11:
                SKIP_LINES(11);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(2);
                break;
            case 12:
                SKIP_LINES(12);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(1);
                break;
            case 13:
                SKIP_LINES(13);
                READ_TEXT(SUMMARY_LABEL(4));
                break;
#else
            case 0:
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(7);
                break;
            case 7:
                ReadLnEnd(L.CaptionFile);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(6);
                break;
            case 1:
                SKIP_LINES(2);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(5);
                break;
            case 2:
                SKIP_LINES(3);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(4);
                break;
            case 3:
                SKIP_LINES(4);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(3);
                break;
            case 4:
                SKIP_LINES(5);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(2);
                break;
            case 5:
                SKIP_LINES(6);
                READ_TEXT(SUMMARY_LABEL(4));
                SKIP_LINES(1);
                break;
            case 6:
                SKIP_LINES(7);
                READ_TEXT(SUMMARY_LABEL(4));
                break;
#endif
        }
        if (EndingFinanceColorState[1] != 0)
            SKIP_LINES(ENDING_COUNT);
    }
    READ_LINE(L.CaptionFile, L.TextLine);
    PStrStore((PStrLoad(L.Temp, L.TextLine), PStrCat(L.Temp, A_SPACE),
               PStrCat(L.Temp, (FormatScaledInteger(L.NumberText, ComputeActorNetWorth(1)), L.NumberText)), L.Temp),
              SUMMARY_LABEL(5), 255);
    READ_LINE(L.CaptionFile, L.TextLine);
    PStrStore((PStrLoad(L.Temp, SUMMARY_LABEL(5)), PStrCat(L.Temp, A_SPACE), PStrCat(L.Temp, L.TextLine), L.Temp),
              SUMMARY_LABEL(5), 255);
    READ_LINE(L.CaptionFile, L.TextLine);
    PStrStore((PStrLoad(L.Temp, L.TextLine), PStrCat(L.Temp, A_SPACE),
               PStrCat(L.Temp, (IntToStr(L.NumberText, SumRecentFinanceHistory(1, FinanceMenuFormPtr)), L.NumberText)),
               L.Temp),
              SUMMARY_LABEL(6), 255);
    READ_LINE(L.CaptionFile, L.TextLine);
    PStrStore((PStrLoad(L.Temp, SUMMARY_LABEL(6)), PStrCat(L.Temp, A_SPACE), PStrCat(L.Temp, L.TextLine), L.Temp),
              SUMMARY_LABEL(6), 255);
    READ_LINE(L.CaptionFile, L.TextLine);
    PStrStore((PStrLoad(L.Temp, L.TextLine), PStrCat(L.Temp, A_SPACE),
               PStrCat(L.Temp, (IntToStr(L.NumberText, EndingRatingScore), L.NumberText)), L.Temp),
              SUMMARY_LABEL(7), 255);
    READ_LINE(L.CaptionFile, L.TextLine);
    PStrStore((PStrLoad(L.Temp, SUMMARY_LABEL(7)), PStrCat(L.Temp, A_SPACE), PStrCat(L.Temp, L.TextLine), L.Temp),
              SUMMARY_LABEL(7), 255);
    READ_TEXT(SUMMARY_LABEL(8));
    READ_TEXT(Window->SummaryButtons[0].Text);
    READ_TEXT(Window->SummaryButtons[1].Text);
    READ_TEXT(Window->SummaryButtons[2].Text);
    READ_TEXT(Window->SummaryButtons[3].Text);
    CloseText(L.CaptionFile);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d09a5 */
#define NO_CAPTION CODE_LITERAL(0x9A4)
#define INITIALIZE_BUTTON(Index, Left, Type)                                                                           \
    TBitmapButton__Initialize(&Window->Bitmaps[2], &Window->Bitmaps[3], NO_CAPTION, 9, Left, 294, 90, 22,              \
                              VMT_OFFSET(Type##_VMT), &Window->SummaryButtons[Index])
#define INITIALIZE_LABEL(Index, FontIndex, Top, Width, Height)                                                         \
    TTextLabel__Initialize(NO_CAPTION, 1, FontIndex, 16, Top, Width, Height, VMT_OFFSET(TNativeTextLabel_VMT),         \
                           &Window->SummaryLabels[Index])
/* FRAME 256 */
void InitializeEndingWindow(TEndingWindowView *Window)
{
    struct {
        uint8_t Temp[252];
        void *With;
    } L;
    Window->MusicActive = 0;
    CREATE_BITMAP(Window->Bitmaps[0]);
    CREATE_BITMAP(Window->Bitmaps[1]);
    CREATE_BITMAP(Window->Bitmaps[2]);
    CREATE_BITMAP(Window->Bitmaps[3]);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x97F), Window->Bitmaps[1]); /* schlrahm.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x98C), Window->Bitmaps[2]); /* schlkn.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x997), Window->Bitmaps[3]); /* schlknpr.bmp */
    INITIALIZE_BUTTON(0, 15, TNativeEndingResumeButton);
    INITIALIZE_BUTTON(1, 119, TNativeEndingScoresButton);
    INITIALIZE_BUTTON(2, 223, TNativeEndingQuitButton);
    INITIALIZE_BUTTON(3, 327, TEndingStartMenuButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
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
    L.With = (void *)Window->Bild;
    TControl__SetHeight(320, L.With);
    TControl__SetWidth(432, L.With);
    TControl__SetLeft(0, L.With);
    TControl__SetTop(0, L.With);
    L.With = (void *)Window->Image1;
    TControl__SetHeight(330, L.With);
    TControl__SetWidth(442, L.With);
    TControl__SetLeft(0, L.With);
    TControl__SetTop(0, L.With);
    TCanvas__Draw(0, 0, *(TObject *)&Window->Bitmaps[1], TImage__GetCanvas(L.With));
    L.With = (void *)Window->Panel1;
    TControl__SetHeight(320, L.With);
    TControl__SetWidth(432, L.With);
    TControl__SetLeft(5, L.With);
    TControl__SetTop(5, L.With);
    TControl__SetTop((int)(DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((int)(DisplayWidth - Window->Form.Width) / 2, Window);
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
/* FRAME 256 */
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
    PStrStore((PStrLoad(Temp, MovieDirectory), PStrCat(Temp, CODE_LITERAL(0x0E5D)), Temp), /* ABEnde.avi */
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
    SaveAndDisableOtherWindows(14);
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
/* FRAME 256 */
void ShowGameOutcomeMovie(TEndingWindowView *Window)
{
    uint8_t Temp[256];
    TControl__Show(Window->Image1);
    Window->FilmPlaying = 0;
    Window->MovieExitMode = MOVIE_EXIT_SUMMARY;
    PauseMainAnimationTimer();
    Window->MusicWasEnabled = MusicEnabled;
    StopMusicPlayback();
    CollapseControlHeight((TControlFields *)ContextHintFormPointer);
    CloseNewsMonitor();
    SaveAndDisableOtherWindows(14);
    InitializeEndingWindow(Window);
    TForm__Show(Window);
    TApplication__ProcessMessages(Application);
    TWinControl__SetFocus(DummyFormPtr);
    TControl__SetEnabled(1, DummyFormPtr);
    if (EndingFinanceColorState[1] != 0 && ScenarioStateFlags[1] == 0) {
        PLAY_FILE(MusikPlayer, MusicDirectory, CODE_LITERAL(0xF93)); /* gewonn.mid */
        switch (ScenarioStateFlags[0]) {
            case 0:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xF9E)); /* ABrente.avi */
                break;
            case 1:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xFAA)); /* ABgeld.avi */
                break;
            case 3:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xFB5)); /* ABking.avi */
                break;
            case 2:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xFC0)); /* ABleute.avi */
                break;
            case 6:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xFCC)); /* ABoeko.avi */
                break;
            case 5:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xFD7)); /* ABsurfer.avi */
                break;
            case 4:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0xFE4)); /* ABluxus.avi */
                break;
#ifdef ENGLISH
            case 8:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0)); /* ABFries.avi */
                break;
            case 9:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0)); /* ABCamper.avi */
                break;
            case 10:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0)); /* ABBBonly.avi */
                break;
            case 11:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0)); /* ABPRWund.avi */
                break;
            case 12:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0)); /* ABHurry.avi */
                break;
            case 13:
                PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0)); /* ABChalle.avi */
                break;
#endif
        }
    } else {
        PLAY_FILE(MusikPlayer, MusicDirectory, CODE_LITERAL(0xFFE)); /* pleite.mid */
        PLAY_FILE(Filmplayer, MovieDirectory, CODE_LITERAL(0x1009)); /* ABPleite.avi */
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
    (*(TObject *)&Window->Bild, &Window->SummaryLabels[Index])
#define ENABLE_SUMMARY_BUTTON(Index)                                                                                   \
    VMT_METHOD(TDrawMethod, Window->SummaryButtons[Index].Control, VMT_ENABLE)                                         \
    (*(TObject *)&Window->Bild, &Window->SummaryButtons[Index])
/* FRAME 256 */
void ShowEndingSummary(TEndingWindowView *Window)
{
    uint8_t Temp[256];
    TControl__Hide(Window->Image1);
    TControl__SetHeight(320, Window);
    TControl__SetWidth(432, Window);
    TControl__SetTop((int)(DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((int)(DisplayWidth - Window->Form.Width) / 2, Window);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x1334)); /* schluss.bmp */
    TGraphic__LoadFromFile(Temp, Window->Bitmaps[0]);
    TCanvas__Draw(0, 0, *(TObject *)&Window->Bitmaps[0], TImage__GetCanvas(Window->Bild));
    if (EndingFinanceColorState[1] != 0 && ScenarioStateFlags[1] == 0)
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
    (X, Y, *(TObject *)&Self->Bild, &Self->SummaryButtons[Index])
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
        _AL = Window->MovieExitMode;
        if (_AL == MOVIE_EXIT_SUMMARY) {
            TMediaPlayer__Stop(Window->Filmplayer);
            TMediaPlayer__Eject(Window->Filmplayer);
            TMediaPlayer__Close(Window->Filmplayer);
            TControl__Hide(Window->Panel1);
            ShowEndingSummary(Window);
        } else if (_AL == MOVIE_EXIT_QUIT) {
            TMediaPlayer__Stop(Window->Filmplayer);
            TMediaPlayer__Eject(Window->Filmplayer);
            TMediaPlayer__Close(Window->Filmplayer);
            TControl__Hide(Window->Panel1);
            CloseEndingWindow(EndingFormPtr);
            ReleaseGameSession();
            Halt(0);
        }
        ActivateWaveMixer();
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d187f */
#define ENDING_LOOP(Temp) (PStrLoad(Temp, MusicDirectory), PStrCat(Temp, CODE_LITERAL(0x1872)), Temp) /* endeloop.mid */
#define FINISHED(Player) LONG_EQUAL(TMediaPlayer__GetPosition(Player), TMediaPlayer__GetLength(Player))
/* FRAME 512 */
void TSchlussform__Timer1Timer(TObject Sender, TEndingWindowView *Self)
{
    struct {
        uint8_t NewName[256], Name[256];
    } L;
    if (Self->FilmPlaying != 0 && FINISHED(Self->Filmplayer))
        FinishEndingMovie(Self);
    if (Self->MusicActive != 0 && FINISHED(Self->MusikPlayer)) {
        if (PStrDiffer(MEDIA_FILE_NAME(Self->MusikPlayer), ENDING_LOOP(L.Name)) != 0) {
            TMediaPlayer__Eject(Self->MusikPlayer);
            PStrStore(ENDING_LOOP(L.NewName), MEDIA_FILE_NAME(Self->MusikPlayer), 255);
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
void ResetFirstRegionChildList(void)
{
    FirstRegionChildHeadOffset = 0;
    FirstRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19be */
void ResetSecondRegionChildList(void)
{
    SecondRegionChildHeadOffset = 0;
    SecondRegionChildCount = 0;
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
void ResetFirstRegionChildReferences(TRegionChildReference **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19f5 */
void ResetSecondRegionChildReferences(TRegionChildReference **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1a08 */
/* FRAME 12 */
void AddFirstRegionChild(uint8_t TileX, uint8_t TileY, uint8_t StructureKind)
{
    TFirstRegionChild *Node;
    TRegionState *Parent;
    TFirstRegionChild *With; /* with Node^ */
    *(void **)&Node = GetMem(FIRST_REGION_CHILD_NODE_BYTES);
    With = Node;
    With->Node.X = TileX;
    With->Node.Y = TileY;
    With->Node.Condition = 127;
    With->Node.StructureKind = StructureKind;
    With->Fee = BuildingPrices[With->Node.StructureKind].RevenueRate;
    With->ValueRatioScore = 80;
    With->TouristTileCount = 0;
    With->Node.WeightedTargetPercent = (uint8_t)PlacementRules[With->Node.StructureKind].BaseScore;
    With->ClassZeroCount = 0;
    With->RequestedCount = 0;
    With->Node.DistanceLookupValue = (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
        With->Node.X, With->Node.Y, Footprints[With->Node.StructureKind].Width + With->Node.X - 1,
        Footprints[With->Node.StructureKind].Height + With->Node.Y - 1)];
    With->Node.Next = FirstRegionChildHead;
    FirstRegionChildHead = &Node->Node;
    FirstRegionChildCount++;
    Parent = FindRegionById(GetRegionIdAtCell(FirstRegionChildHead->X, FirstRegionChildHead->Y));
    PrependFirstRegionChildReference(&Parent->FirstChildReferences, FirstRegionChildHead);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1b3e */
/* FRAME 12 */
void AddSecondRegionChild(uint8_t TileX, uint8_t TileY, uint8_t StructureKind)
{
    TSecondRegionChild *Node;
    TRegionState *Parent;
    TSecondRegionChild *With; /* with Node^ */
    *(void **)&Node = GetMem(SECOND_REGION_CHILD_NODE_BYTES);
    With = Node;
    With->Node.StructureKind = StructureKind;
    With->Node.X = TileX;
    With->Node.Y = TileY;
    With->Node.DistanceLookupValue = (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
        With->Node.X, With->Node.Y, Footprints[With->Node.StructureKind].Width + With->Node.X - 1,
        Footprints[With->Node.StructureKind].Height + With->Node.Y - 1)];
    With->Node.Condition = 127;
    With->Node.Next = SecondRegionChildHead;
    With->Node.WeightedTargetPercent = (uint8_t)PlacementRules[With->Node.StructureKind].BaseScore;
    With->AllocatedCount = 0;
    With->RequestedCount = 0;
    With->ValueBand = 0;
    With->AllocatedPercent = 0;
    With->Price = BuildingPrices[With->Node.StructureKind].RevenueRate;
    With->ValueRatioScore = 0;
    SecondRegionChildHead = &Node->Node;
    SecondRegionChildCount++;
    Parent = FindRegionById(GetRegionIdAtCell(SecondRegionChildHead->X, SecondRegionChildHead->Y));
    PrependSecondRegionChildReference(&Parent->SecondChildReferences, SecondRegionChildHead);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1c7d */
/* FRAME 8 */
void AddPlacementNode(uint8_t TileX, uint8_t TileY, uint8_t StructureKind, uint8_t PlacementCategoryIndex)
{
    TPlacementNode *Node;
    TPlacementNode *With; /* with Node^ */
    *(void **)&Node = GetMem(sizeof(TPlacementNode));
    With = Node;
    With->CellX = TileX;
    With->CellY = TileY;
    if (EndingFinanceColorState[0] != 0)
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
/* FRAME 8 */
void PrependFirstRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node;
    TRegionChildReference *With;
    *(void **)&Node = GetMem(sizeof(TRegionChildReference));
    With = Node;
    With->Child = ChildNode;
    With->Next = *Head;
    *Head = Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1d55 */
/* FRAME 8 */
void PrependSecondRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node;
    TRegionChildReference *With;
    *(void **)&Node = GetMem(sizeof(TRegionChildReference));
    With = Node;
    With->Child = ChildNode;
    With->Next = *Head;
    *Head = Node;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1da5 */
/* FRAME 4 */
void AppendFirstRegionChildReferences(TRegionChildReference **Head, TRegionChildReference *SourceHead)
{
    TRegionChildReference *Tail;
    if (*Head == 0)
        *Head = SourceHead;
    else {
        Tail = *Head;
        for (;;) {
            if (Tail->Next == 0)
                break;
            Tail = Tail->Next;
        }
        Tail->Next = SourceHead;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1e09 */
/* FRAME 4 */
void AppendSecondRegionChildReferences(TRegionChildReference **Head, TRegionChildReference *SourceHead)
{
    TRegionChildReference *Tail;
    if (*Head == 0)
        *Head = SourceHead;
    else {
        Tail = *Head;
        for (;;) {
            if (Tail->Next == 0)
                break;
            Tail = Tail->Next;
        }
        Tail->Next = SourceHead;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1e6d */
/* FRAME 14 */
void RemoveFirstRegionChildAtTile(uint8_t TileX, uint8_t TileY)
{
    TRegionChildNode *Current, *Previous;
    uint8_t Found;
    TRegionState *Parent;
    if (FirstRegionChildHead == 0)
        return;
    Current = FirstRegionChildHead;
    Previous = FirstRegionChildHead;
    Found = 0;
    if (TileX == FirstRegionChildHead->X && TileY == FirstRegionChildHead->Y) {
        Parent = FindRegionById(GetRegionIdAtCell(FirstRegionChildHead->X, FirstRegionChildHead->Y));
        RemoveFirstRegionChildReference(&Parent->FirstChildReferences, FirstRegionChildHead);
        FirstRegionChildHead = FirstRegionChildHead->Next;
        FreeMem(*(TObject *)&Current, FIRST_REGION_CHILD_NODE_BYTES);
        Found = 1;
        FirstRegionChildCount--;
    } else {
        Current = FirstRegionChildHead->Next;
        for (;;) {
            if (Current == 0 || Found != 0)
                break;
            if (TileX == Current->X && TileY == Current->Y)
                Found = 1;
            else {
                Previous = Current;
                Current = Current->Next;
            }
        }
        if (Found) {
            Parent = FindRegionById(GetRegionIdAtCell(Current->X, Current->Y));
            RemoveFirstRegionChildReference(&Parent->FirstChildReferences, Current);
            Previous->Next = Current->Next;
            FreeMem(*(TObject *)&Current, FIRST_REGION_CHILD_NODE_BYTES);
            FirstRegionChildCount--;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1fe0 */
/* FRAME 14 */
void RemoveSecondRegionChildAtTile(uint8_t TileX, uint8_t TileY)
{
    TRegionChildNode *Current, *Previous;
    uint8_t Found;
    TRegionState *Parent;
    if (SecondRegionChildHead == 0)
        return;
    Current = SecondRegionChildHead;
    Previous = SecondRegionChildHead;
    Found = 0;
    if (TileX == SecondRegionChildHead->X && TileY == SecondRegionChildHead->Y) {
        Parent = FindRegionById(GetRegionIdAtCell(SecondRegionChildHead->X, SecondRegionChildHead->Y));
        RemoveSecondRegionChildReference(&Parent->SecondChildReferences, SecondRegionChildHead);
        SecondRegionChildHead = SecondRegionChildHead->Next;
        FreeMem(*(TObject *)&Current, SECOND_REGION_CHILD_NODE_BYTES);
        Found = 1;
        SecondRegionChildCount--;
    } else {
        Current = SecondRegionChildHead->Next;
        for (;;) {
            if (Current == 0 || Found != 0)
                break;
            if (TileX == Current->X && TileY == Current->Y)
                Found = 1;
            else {
                Previous = Current;
                Current = Current->Next;
            }
        }
        if (Found) {
            Parent = FindRegionById(GetRegionIdAtCell(Current->X, Current->Y));
            RemoveSecondRegionChildReference(&Parent->SecondChildReferences, Current);
            Previous->Next = Current->Next;
            FreeMem(*(TObject *)&Current, SECOND_REGION_CHILD_NODE_BYTES);
            SecondRegionChildCount--;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2153 */
/* FRAME 10 */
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
            FreeMem(*(TObject *)&Current, sizeof(TPlacementNode));
            Found = 1;
            PlacementNodeCount--;
        } else {
            Current = PlacementHead->Next;
            for (;;) {
                if (Current == 0 || Found != 0)
                    break;
                if (Current == Placement)
                    Found = 1;
                else {
                    Previous = Current;
                    Current = Current->Next;
                }
            }
            if (Found) {
                Previous->Next = Current->Next;
                FreeMem(*(TObject *)&Current, sizeof(TPlacementNode));
                PlacementNodeCount--;
            }
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2243 */
/* FRAME 10 */
void RemoveFirstRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node, *Previous;
    uint8_t Found;
    if (*Head != 0) {
        Node = *Head;
        Previous = *Head;
        Found = 0;
        if ((*Head)->Child == ChildNode) {
            *Head = (*Head)->Next;
            FreeMem(*(TObject *)&Node, 8);
            Found = 1;
        } else {
            Node = (*Head)->Next;
            for (;;) {
                if (Node == 0 || Found != 0)
                    break;
                if (Node->Child == ChildNode)
                    Found = 1;
                else {
                    Previous = Node;
                    Node = Node->Next;
                }
            }
            if (Found) {
                Previous->Next = Node->Next;
                FreeMem(*(TObject *)&Node, 8);
            }
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d233c */
/* FRAME 10 */
void RemoveSecondRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node, *Previous;
    uint8_t Found;
    if (*Head != 0) {
        Node = *Head;
        Previous = *Head;
        Found = 0;
        if ((*Head)->Child == ChildNode) {
            *Head = (*Head)->Next;
            FreeMem(*(TObject *)&Node, 8);
            Found = 1;
        } else {
            Node = (*Head)->Next;
            for (;;) {
                if (Node == 0 || Found != 0)
                    break;
                if (Node->Child == ChildNode)
                    Found = 1;
                else {
                    Previous = Node;
                    Node = Node->Next;
                }
            }
            if (Found) {
                Previous->Next = Node->Next;
                FreeMem(*(TObject *)&Node, 8);
            }
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2435 */
/* FRAME 4 */
void FreeFirstRegionChildList(void)
{
    for (;;) {
        TObject Next;
        if (FirstRegionChildHead == 0)
            break;
        Next = *(TObject *)&FirstRegionChildHead->Next;
        FreeMem(*(TObject NEAR *)&FirstRegionChildHead, FIRST_REGION_CHILD_NODE_BYTES);
        *(TObject NEAR *)&FirstRegionChildHead = Next;
    }
    FirstRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2479 */
/* FRAME 4 */
void FreeSecondRegionChildList(void)
{
    for (;;) {
        TObject Next;
        if (SecondRegionChildHead == 0)
            break;
        Next = *(TObject *)&SecondRegionChildHead->Next;
        FreeMem(*(TObject NEAR *)&SecondRegionChildHead, SECOND_REGION_CHILD_NODE_BYTES);
        *(TObject NEAR *)&SecondRegionChildHead = Next;
    }
    SecondRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d24bd */
/* FRAME 4 */
void FreePlacementList(void)
{
    for (;;) {
        TObject Next;
        if (PlacementHead == 0)
            break;
        Next = *(TObject *)&PlacementHead->Next;
        FreeMem(*(TObject NEAR *)&PlacementHead, sizeof(TPlacementNode));
        *(TObject NEAR *)&PlacementHead = Next;
    }
    PlacementCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2501 */
/* FRAME 4 */
void FreeFirstRegionChildReferences(TRegionChildReference **Head)
{
    for (;;) {
        TObject Next;
        if (*Head == 0)
            break;
        Next = *(TObject *)&(*Head)->Next;
        FreeMem(*(TObject *)Head, sizeof(TRegionChildReference));
        *(TObject *)Head = Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2549 */
/* FRAME 4 */
void FreeSecondRegionChildReferences(TRegionChildReference **Head)
{
    for (;;) {
        TObject Next;
        if (*Head == 0)
            break;
        Next = *(TObject *)&(*Head)->Next;
        FreeMem(*(TObject *)Head, sizeof(TRegionChildReference));
        *(TObject *)Head = Next;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2591 */
/* FRAME 10 */
TRegionState *FindRegionById(uint16_t RegionId)
{
    TRegionState *Result, *Current;
    uint8_t Found;
    Found = 0;
    Current = RegionHead;
    for (;;) {
        if (Found != 0 || Current == 0)
            break;
        if ((int32_t)Current->RegionId == (int32_t)RegionId)
            Found = 1;
        else
            Current = Current->Next;
    }
    Result = Current;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d25fd */
/* FRAME 8 */
void NEAR CountRegionLandAndPalmTiles(void)
{
    uint8_t TileX, TileY;
    uint16_t RegionId;
    TRegionState *Region;
    for (TileY = 0;; TileY++) {
        for (TileX = 0;; TileX++) {
            RegionId = GetRegionIdAtCell(TileX, TileY);
            if (RegionId > 0 && TerrainHeightMap[TileX][TileY] > 0) {
                Region = FindRegionById(RegionId);
                Region->LandTileCount++;
                if (StructureTileKindMap[TileX][TileY] == 12)
                    Region->PalmAndFootprintCount++;
            }
            if (TileX == 250)
                break;
        }
        if (TileY == 250)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2698 */
/* FRAME 12 */
uint16_t CreateRegion(void)
{
    uint16_t Result, BandIndex;
    TRegionState *Node, *With;
    HighestRegionId++;
    *(void **)&Node = GetMem(sizeof(TRegionState));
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
    _AX = 0;
    With->SecondaryRegionCount = _AX;
    _AX = 0;
    With->PalmAndFootprintCount = _AX;
    With->LandTileCount = 1;
    ResetFirstRegionChildReferences(&With->FirstChildReferences);
    ResetSecondRegionChildReferences(&With->SecondChildReferences);
    With->TileCountBalancePercent = 50;
    With->CompositePercent = 50;
    With->WeightedMeanPercent = 50;
    for (BandIndex = 0;; BandIndex++) {
        With->BandCompositePercents[BandIndex] = 50;
        With->BandScoreInputs[BandIndex] = 50;
        if (BandIndex == 9)
            break;
    }
    Result = HighestRegionId;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d27a5 */
#define ADD_BOARD(Index)                                                                                               \
    RecordStore((AddRegionStatistics(&Sum, &With->Boards[Index], &Source->Boards[Index]), &Sum), &With->Boards[Index], \
                sizeof Sum)
/* FRAME 222 */
uint16_t MergeRegions(uint16_t TargetId, uint16_t SourceId)
{
    uint16_t Result;
    uint8_t HalfX, TileY;
    TRegionState *Source, *Target;
    uint16_t BandIndex;
    TRegionState *With; /* with Target^ */
    TRegionStatistics Sum;
    if (TargetId == 0)
        Result = SourceId;
    else if (SourceId == 0 || SourceId == TargetId)
        Result = TargetId;
    else {
        Source = FindRegionById(SourceId);
        Target = FindRegionById(TargetId);
        With = Target;
        _DX = Source->ClassNineOrTenTileCount;
        _AX = With->ClassNineOrTenTileCount;
        _AX += _DX;
        With->ClassNineOrTenTileCount = _AL;
        With->RequestedTotal = With->RequestedTotal + Source->RequestedTotal;
        With->AllowedTotal = With->AllowedTotal + Source->AllowedTotal;
        ADD_BOARD(1);
        ADD_BOARD(0);
        ADD_BOARD(2);
        ADD_BOARD(3);
        With->SecondaryRegionCount = With->SecondaryRegionCount + Source->SecondaryRegionCount;
        With->PalmAndFootprintCount = With->PalmAndFootprintCount + Source->PalmAndFootprintCount;
        With->LandTileCount = With->LandTileCount + Source->LandTileCount;
        AppendFirstRegionChildReferences(&With->FirstChildReferences, Source->FirstChildReferences);
        AppendSecondRegionChildReferences(&With->SecondChildReferences, Source->SecondChildReferences);
        With->TileCountBalancePercent = 50;
        With->CompositePercent = 50;
        With->WeightedMeanPercent = 50;
        for (BandIndex = 0;; BandIndex++) {
            With->BandCompositePercents[BandIndex] = 50;
            With->BandScoreInputs[BandIndex] = 50;
            if (BandIndex == 9)
                break;
        }
        for (HalfX = 0;; HalfX++) {
            for (TileY = 0;; TileY++) {
                if (FAR_CELL(uint16_t, TileRegionIdHalfMap, HalfX, TileY, _DX) == SourceId) {
                    _CX = TargetId;
                    FAR_CELL(uint16_t, TileRegionIdHalfMap, HalfX, TileY, _DX) = _CX;
                }
                if (TileY == 250)
                    break;
            }
            if (HalfX == 125)
                break;
        }
        RemoveRegionAndCompactIds(SourceId);
        Result = Target->RegionId;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2a2b */
/* FRAME 20 */
void RemoveRegionAndCompactIds(uint16_t RegionId)
{
    TRegionState *Node, *Previous, *Next, *NewHead;
    uint16_t HalfX, TileY;
    if (HighestRegionId == RegionId) {
        Node = RegionHead->Next;
        FreeMem(*(TObject NEAR *)&RegionHead, sizeof(TRegionState));
        RegionHead = Node;
    } else {
        if (RegionId + 1 == HighestRegionId) {
            Node = RegionHead->Next;
            RegionHead->Next = Node->Next;
            FreeMem(*(TObject *)&Node, sizeof(TRegionState));
            RegionHead->RegionId = RegionId;
        } else {
            Previous = FindRegionById(RegionId + 1);
            Node = Previous->Next;
            Next = Node->Next;
            NewHead = RegionHead->Next;
            Previous->Next = RegionHead;
            RegionHead->Next = Next;
            RegionHead = NewHead;
            FreeMem(*(TObject *)&Node, sizeof(TRegionState));
            Previous->Next->RegionId = RegionId;
        }
        for (HalfX = 0;; HalfX++) {
            for (TileY = 0;; TileY++) {
                if (TileRegionIdHalfMap[HalfX][TileY] == HighestRegionId)
                    TileRegionIdHalfMap[HalfX][TileY] = RegionId;
                if (TileY == 250)
                    break;
            }
            if (HalfX == 125)
                break;
        }
    }
    HighestRegionId--;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2bba */
/* FRAME 14 */
void InitializeRegionList(void)
{
    int RegionIndex, BandIndex;
    TRegionState *Node;
    int Last;
    TRegionState *With;
    RegionHead = 0;
    Last = HighestRegionId;
    RegionIndex = 1;
    if (RegionIndex <= Last) {
        for (;; RegionIndex++) {
            *(void **)&Node = GetMem(sizeof(TRegionState));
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
            _AX = 0;
            With->SecondaryRegionCount = _AX;
            _AX = 0;
            With->PalmAndFootprintCount = _AX;
            _AX = 0;
            With->LandTileCount = _AX;
            ResetFirstRegionChildReferences(&With->FirstChildReferences);
            ResetSecondRegionChildReferences(&With->SecondChildReferences);
            With->TileCountBalancePercent = 50;
            With->CompositePercent = 50;
            With->WeightedMeanPercent = 50;
            for (BandIndex = 0;; BandIndex++) {
                With->BandCompositePercents[BandIndex] = 50;
                With->BandScoreInputs[BandIndex] = 50;
                if (BandIndex == 9)
                    break;
            }
            if (RegionIndex == Last)
                break;
        }
    }
    CountRegionLandAndPalmTiles();
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2ce9 */
/* FRAME 4 */
void FreeRegionList(void)
{
    for (;;) {
        TRegionState *Next;
        if (RegionHead == 0)
            break;
        Next = RegionHead->Next;
        FreeFirstRegionChildReferences(&RegionHead->FirstChildReferences);
        FreeSecondRegionChildReferences(&RegionHead->SecondChildReferences);
        FreeMem(*(TObject NEAR *)&RegionHead, sizeof(TRegionState));
        RegionHead = Next;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2d49 */
/* FRAME 12 */
void NEAR RebuildRegionChildReferences(void)
{
    TRegionChildNode *FirstChild, *SecondChild;
    TRegionState *Parent;
    FirstChild = FirstRegionChildHead;
    for (;;) {
        if (FirstChild == 0)
            break;
        Parent = FindRegionById(GetRegionIdAtCell(FirstChild->X, FirstChild->Y));
        PrependFirstRegionChildReference(&Parent->FirstChildReferences, FirstChild);
        FirstChild = FirstChild->Next;
    }
    SecondChild = SecondRegionChildHead;
    for (;;) {
        if (SecondChild == 0)
            break;
        Parent = FindRegionById(GetRegionIdAtCell(SecondChild->X, SecondChild->Y));
        PrependSecondRegionChildReference(&Parent->SecondChildReferences, SecondChild);
        SecondChild = SecondChild->Next;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2e05 */
/* FRAME 12 */
void NEAR ReadFirstRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Node, *Current;
    uint16_t Last;
    FreeFirstRegionChildList();
    BlockRead(StateFile, &FirstRegionChildCount, 2, 0);
    if (FirstRegionChildCount > 0) {
        *(void *NEAR *)&FirstRegionChildHead = GetMem(FIRST_REGION_CHILD_NODE_BYTES);
        BlockRead(StateFile, FirstRegionChildHead, FIRST_REGION_CHILD_NODE_BYTES, 0);
    }
    Current = FirstRegionChildHead;
    Last = FirstRegionChildCount;
    NodeIndex = 2;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(FIRST_REGION_CHILD_NODE_BYTES);
            BlockRead(StateFile, Node, FIRST_REGION_CHILD_NODE_BYTES, 0);
            Current->Next = Node;
            Current = Node;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2ebc */
/* FRAME 12 */
void NEAR ReadSecondRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Node, *Current;
    uint16_t Last;
    FreeSecondRegionChildList();
    BlockRead(StateFile, &SecondRegionChildCount, 2, 0);
    if (SecondRegionChildCount > 0) {
        *(void *NEAR *)&SecondRegionChildHead = GetMem(SECOND_REGION_CHILD_NODE_BYTES);
        BlockRead(StateFile, SecondRegionChildHead, SECOND_REGION_CHILD_NODE_BYTES, 0);
    }
    Current = SecondRegionChildHead;
    Last = SecondRegionChildCount;
    NodeIndex = 2;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(SECOND_REGION_CHILD_NODE_BYTES);
            BlockRead(StateFile, Node, SECOND_REGION_CHILD_NODE_BYTES, 0);
            Current->Next = Node;
            Current = Node;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2f73 */
/* FRAME 8 */
void NEAR WriteFirstRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Current;
    uint16_t Last;
    Current = FirstRegionChildHead;
    BlockWrite(StateFile, &FirstRegionChildCount, 2, 0);
    Last = FirstRegionChildCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, FIRST_REGION_CHILD_NODE_BYTES, 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2fe1 */
/* FRAME 8 */
void NEAR WriteSecondRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Current;
    uint16_t Last;
    Current = SecondRegionChildHead;
    BlockWrite(StateFile, &SecondRegionChildCount, 2, 0);
    Last = SecondRegionChildCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, SECOND_REGION_CHILD_NODE_BYTES, 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d304f */
/* FRAME 8 */
void NEAR ReadPlacementNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TPlacementNode *Node;
    uint16_t Last;
    FreePlacementList();
    BlockRead(StateFile, &PlacementNodeCount, 2, 0);
    Last = PlacementNodeCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(sizeof(TPlacementNode));
            BlockRead(StateFile, Node, sizeof(TPlacementNode), 0);
            Node->Next = PlacementHead;
            PlacementHead = Node;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d30d0 */
/* FRAME 8 */
void NEAR WritePlacementNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TPlacementNode *Current;
    uint16_t Last;
    Current = PlacementHead;
    BlockWrite(StateFile, &PlacementNodeCount, 2, 0);
    Last = PlacementNodeCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, sizeof(TPlacementNode), 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d313e */
/* FRAME 12 */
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
        ResetFirstRegionChildReferences(&RegionHead->FirstChildReferences);
        ResetSecondRegionChildReferences(&RegionHead->SecondChildReferences);
    }
    Current = RegionHead;
    Last = HighestRegionId;
    NodeIndex = 2;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(sizeof(TRegionState));
            BlockRead(StateFile, Node, sizeof(TRegionState), 0);
            ResetFirstRegionChildReferences(&Node->FirstChildReferences);
            ResetSecondRegionChildReferences(&Node->SecondChildReferences);
            Current->Next = Node;
            Current = Node;
            if (NodeIndex == Last)
                break;
        }
    }
    Current->Next = 0;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d3244 */
/* FRAME 8 */
void NEAR WriteRegionNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionState *Current;
    uint16_t Last;
    BlockWrite(StateFile, &HighestRegionId, 2, 0);
    Current = RegionHead;
    Last = HighestRegionId;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, sizeof(TRegionState), 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d32b5 */
void ReadRegionState(void *StateFile)
{
    ReadRegionNodes(StateFile);
    ReadFirstRegionChildren(StateFile);
    ReadSecondRegionChildren(StateFile);
    ReadPlacementNodes(StateFile);
    RebuildRegionChildReferences();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d32df */
void WriteRegionState(void *StateFile)
{
    WriteRegionNodes(StateFile);
    WriteFirstRegionChildren(StateFile);
    WriteSecondRegionChildren(StateFile);
    WritePlacementNodes(StateFile);
}
#endif
