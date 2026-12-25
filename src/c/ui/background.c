/* BACKGROU.PAS: background form handlers and state hooks. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "game/construction.h"
#include "game/game_data.h"
#include "game/sound.h"
#include "game/world_objects.h"
#include "render/graphics.h"
#include "ui/build_menu.h"
#include "ui/finance_menu.h"
#include "ui/main_window.h"
#include "ui/news_tv.h"
#include "ui/progress.h"
#include "ui/start_screen.h"
#include "ui/background.h"
#include "render/hd_view.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000021a0 */
void NEAR RemoveScenarioBuildingChoices(void)
{
    RemoveBuildMenuChoice(111, BuildMenuFormPtr);
    RemoveBuildMenuChoice(113, BuildMenuFormPtr);
    RemoveBuildMenuChoice(121, BuildMenuFormPtr);
    RemoveBuildMenuChoice(126, BuildMenuFormPtr);
    RemoveBuildMenuChoice(37, BuildMenuFormPtr);
    RemoveBuildMenuChoice(60, BuildMenuFormPtr);
    RemoveBuildMenuChoice(30, BuildMenuFormPtr);
    RemoveBuildMenuChoice(29, BuildMenuFormPtr);
    RemoveBuildMenuChoice(125, BuildMenuFormPtr);
    RemoveBuildMenuChoice(35, BuildMenuFormPtr);
    RemoveBuildMenuChoice(108, BuildMenuFormPtr);
    RemoveBuildMenuChoice(110, BuildMenuFormPtr);
}
#endif

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x000201d5 */
void NEAR RemoveEventVenueBuildingChoices(void)
{
    RemoveBuildMenuChoice(111, BuildMenuFormPtr);
    RemoveBuildMenuChoice(113, BuildMenuFormPtr);
    RemoveBuildMenuChoice(121, BuildMenuFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00002241 */
void THintergrund__AppOnActivate(TObject Sender, void *Self)
{
    if (WindowActivationRestoreStorage[0] != 0)
        RestoreAndFocusGameWindows();
}
#endif

/* the timer's steps at the start: German loads the game's pictures before the logo film, English after it */
#ifdef ENGLISH
#define FIRST_STEP 110
#define STEP_AFTER_LOGO 100
#define STEP_AFTER_RESOURCES 422
#else
#define FIRST_STEP 100
#define STEP_AFTER_LOGO 422
#define STEP_AFTER_RESOURCES 110
#endif

#if defined(SPLICE) && defined(HD)
/* AVI drivers may stop at the last frame's index instead of the number of frames. */
uint8_t AVIPlaybackFinished(TObject Player)
{
    uint8_t Result;
    int32_t Position, MediaLength;
    Position = TMediaPlayer__GetPosition(REFERENCE(Player));
    MediaLength = TMediaPlayer__GetLength(REFERENCE(Player));
    Result = Position == MediaLength ||
             (Position == MediaLength - 1 && TMediaPlayer__GetMode(REFERENCE(Player)) == MP_STOPPED);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00002254 */
void THintergrund__FormShow(TObject Sender, THintergrund *Self)
{
    if (DeferBackgroundShowToTimer != 0) {
        TControl__Hide(Self->FilmPanel);
        TControl__Hide(Self->backgroundimage);
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = FIRST_STEP;
        TTimer__SetEnabled(1, Self->Timer1);
        DeferBackgroundShowToTimer = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00002466 */
/* Timer1.Tag is the step of the start-up and of a new game: these are the German edition's */
#define NEXT_STEP(Step) COMPONENT_TAG(Self->Timer1) = (Step)
#define NEXT_TICK(Milliseconds) TTimer__SetInterval(Milliseconds, Self->Timer1)
#define PROGRESS_FORM (*(TWasNunForm **)&MapWorkspacePointers[15]) /* TerrainProgressSlot */
#define PATH_IN(Directory, Name) (PStrLoad(Shared.Temp, Directory), PStrCat(Shared.Temp, Name), Shared.Temp)
#define DISPLAY_IS(Width, Height) (DisplayWidth == (Width) && DisplayHeight == (Height))
#define SHOW_BACKGROUND(Name) TPicture__LoadFromFile(PATH_IN(BitmapDirectory, Name), Self->backgroundimage->Picture)
#ifdef HD
#define FILM_ENDED AVIPlaybackFinished(Self->FilmMediaPlayer)
#else
#define FILM_ENDED (TMediaPlayer__GetPosition(Self->FilmMediaPlayer) == TMediaPlayer__GetLength(Self->FilmMediaPlayer))
#endif
void THintergrund__Timer1Timer(TObject Sender, THintergrund *Self)
{
    int ActorIndex;
    union { /* the original reuses the string's frame bytes */
        uint8_t Temp[256];
        struct {
            uint8_t Fill[254];
            int Last;
        } Loop;
    } Shared;
    switch ((uint16_t)COMPONENT_TAG(Self->Timer1)) {
        case 100:
            InitializeGameResources();
            CREATE_BITMAP(SharedButtonBitmaps[0]);
            CREATE_BITMAP(SharedButtonBitmaps[1]);
            CREATE_BITMAP(SharedButtonBitmaps[2]);
            CREATE_BITMAP(SharedButtonBitmaps[3]);
            CREATE_BITMAP(SharedButtonBitmaps[4]);
            CREATE_BITMAP(SharedButtonBitmaps[5]);
            CREATE_BITMAP(SharedButtonBitmaps[6]);
            CREATE_BITMAP(SharedButtonBitmaps[7]);
            CREATE_BITMAP(SharedButtonBitmaps[8]);
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x22BB), SharedButtonBitmaps[0]); /* close.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x22C5), SharedButtonBitmaps[1]); /* closepre.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x22D2), SharedButtonBitmaps[2]); /* datB1.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x22DC), SharedButtonBitmaps[3]); /* datB1pr.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x22E8), SharedButtonBitmaps[4]); /* datListe.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x22F5), SharedButtonBitmaps[5]); /* datDow.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x2300), SharedButtonBitmaps[6]); /* datDowPr.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x230D), SharedButtonBitmaps[7]); /* datUp.bmp */
            LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x2317), SharedButtonBitmaps[8]); /* datUpPr.bmp */
#ifndef ENGLISH
            DeactivateWaveMixer();
#endif
            NEXT_STEP(STEP_AFTER_RESOURCES);
            NEXT_TICK(1);
            break;
        case 110:
#ifdef ENGLISH
            DeactivateWaveMixer();
#endif
#ifdef HD
            TForm__SetWindowState(WS_NORMAL, Self);
            DisplayWidth = TScreen__GetWidth(Screen);
            DisplayHeight = TScreen__GetHeight(Screen);
            TControl__SetBounds((TScreen__GetWidth(Screen) - WindowWidth) / 2,
                                (TScreen__GetHeight(Screen) - WindowHeight) / 2, WindowWidth, WindowHeight, Self);
            TImage__SetStretch(1, Self->backgroundimage);
#endif
            TControl__SetHeight(320, Self->FilmPanel);
            TControl__SetWidth(432, Self->FilmPanel);
            TControl__SetTop((Self->Form.Height - Self->FilmPanel->Height) / 2, Self->FilmPanel);
            TControl__SetLeft((Self->Form.Width - Self->FilmPanel->Width) / 2, Self->FilmPanel);
#ifdef HD
            if ((int32_t)Self->Form.Width * 4 > (int32_t)Self->Form.Height * 5) { /* the pictures are 5 by 4 */
                TControl__SetHeight(Self->Form.Height, Self->backgroundimage);
                TControl__SetWidth((int32_t)Self->Form.Height * 5 / 4, Self->backgroundimage);
            } else {
                TControl__SetWidth(Self->Form.Width, Self->backgroundimage);
                TControl__SetHeight((int32_t)Self->Form.Width * 4 / 5, Self->backgroundimage);
            }
            TControl__SetLeft((Self->Form.Width - Self->backgroundimage->Control.Width) / 2, Self->backgroundimage);
            TControl__SetTop((Self->Form.Height - Self->backgroundimage->Control.Height) / 2, Self->backgroundimage);
            if (SkipIntro != 0) {
                TControl__Hide(Self->FilmPanel);
                TControl__SetEnabled(0, Self);
                TControl__SetEnabled(0, Self->backgroundimage);
                NEXT_STEP(100);
            } else
                NEXT_STEP(300);
#else
            if (Self->Form.Height >= 580 && Self->Form.Width >= 780 && Self->Form.Height <= 620 &&
                Self->Form.Width <= 820) {
                DisplayWidth = 800;
                DisplayHeight = 600;
            } else if (Self->Form.Height >= 460 && Self->Form.Width >= 620 && Self->Form.Height <= 500 &&
                       Self->Form.Width <= 660) {
                DisplayWidth = 640;
                DisplayHeight = 480;
            } else if (Self->Form.Width >= 1004 && Self->Form.Width <= 1044 && Self->Form.Height >= 748 &&
                       Self->Form.Height <= 788) {
                DisplayWidth = 1024;
                DisplayHeight = 768;
            } else if (Self->Form.Width >= 1132 && Self->Form.Width <= 1172 && Self->Form.Height >= 850 &&
                       Self->Form.Height <= 890) {
                DisplayWidth = 1152;
                DisplayHeight = 870;
            } else if (Self->Form.Width >= 1260 && Self->Form.Width <= 1300 && Self->Form.Height >= 1004 &&
                       Self->Form.Height <= 1044) {
                DisplayWidth = 1280;
                DisplayHeight = 1024;
            } else {
                DisplayWidth = Self->Form.Width;
                DisplayHeight = Self->Form.Height;
            }
            TControl__SetWidth(DisplayWidth, Self->backgroundimage);
            TControl__SetHeight(DisplayHeight, Self->backgroundimage);
            TControl__SetTop(0, Self->backgroundimage);
            TControl__SetLeft(0, Self->backgroundimage);
            NEXT_STEP(300);
#endif
            NEXT_TICK(1);
            break;
        case 300:
            NEXT_STEP(400);
            NEXT_TICK(1);
            break;
        case 400:
            NEXT_STEP(410);
            NEXT_TICK(200);
            TControl__SetEnabled(1, Self);
            TControl__SetEnabled(1, Self->backgroundimage);
            TControl__SetEnabled(1, Self->FilmPanel);
            TControl__Show(Self->FilmPanel);
            TControl__BringToFront(Self->FilmPanel);
            PStrStore(PATH_IN(MovieDirectory, CODE_LITERAL(0x2323)), MEDIA_FILE_NAME(Self->FilmMediaPlayer),
                      255); /* sunflow.avi */
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Open(Self->FilmMediaPlayer);
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Play(Self->FilmMediaPlayer);
            else
                NEXT_STEP(420);
            break;
        case 410:
            if (FILM_ENDED) {
                NEXT_STEP(420);
                NEXT_TICK(1);
            }
            break;
        case 420:
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Stop(Self->FilmMediaPlayer);
            TMediaPlayer__Close(Self->FilmMediaPlayer);
            TControl__Hide(Self->FilmPanel);
            TControl__SetEnabled(0, Self);
            TControl__SetEnabled(0, Self->backgroundimage);
#ifndef ENGLISH
            ReleaseFontResources();
            InitializeFontResources();
#endif
            NEXT_TICK(10);
            NEXT_STEP(STEP_AFTER_LOGO);
            break;
        case 422:
            PStrStore(PATH_IN(MusicDirectory, CODE_LITERAL(0x232F)), MEDIA_FILE_NAME(Self->MusikMediaPlayer),
                      255); /* holiday.mid */
            TMediaPlayer__Open(Self->MusikMediaPlayer);
            NEXT_TICK(1);
            NEXT_STEP(424);
            break;
        case 424:
            if (MEDIA_ERROR(Self->MusikMediaPlayer) == 0)
                TMediaPlayer__Play(Self->MusikMediaPlayer);
            NEXT_TICK(1000);
            NEXT_STEP(430);
#ifdef HD
            if (SkipIntro != 0) {
                NEXT_STEP(450);
                NEXT_TICK(1);
                TControl__Show(Self->backgroundimage);
            }
#endif
            break;
        case 430:
#ifdef HD
            SHOW_BACKGROUND(CODE_LITERAL(0x236F)); /* tit12x10.BMP */
#else
            if (DISPLAY_IS(800, 600)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x233B)); /* tit80x60.BMP */
            } else if (DISPLAY_IS(640, 480)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2348)); /* tit64x48.BMP */
            } else if (DISPLAY_IS(1024, 768)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2355)); /* tit10x76.BMP */
            } else if (DISPLAY_IS(1152, 870)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2362)); /* tit11x87.BMP */
            } else if (DISPLAY_IS(1280, 1024)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x236F)); /* tit12x10.BMP */
            }
#endif
            NEXT_TICK(1);
            NEXT_STEP(440);
            break;
        case 440:
            TControl__Show(Self->backgroundimage);
            NEXT_TICK(3000);
            NEXT_STEP(450);
            break;
        case 450:
#ifdef HD
            SHOW_BACKGROUND(CODE_LITERAL(0x23B0)); /* bck12x10.BMP */
#else
            if (DISPLAY_IS(800, 600)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x237C)); /* bck80x60.BMP */
            } else if (DISPLAY_IS(640, 480)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2389)); /* bck64x48.BMP */
            } else if (DISPLAY_IS(1024, 768)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2396)); /* bck10x76.BMP */
            } else if (DISPLAY_IS(1152, 870)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x23A3)); /* bck11x87.BMP */
            } else if (DISPLAY_IS(1280, 1024)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x23B0)); /* bck12x10.BMP */
            }
#endif
            NEXT_TICK(1);
            NEXT_STEP(500);
            break;
        case 500:
            TTimer__SetEnabled(0, Self->Timer1);
            TControl__SetEnabled(0, Self);
            StartFormPtr = TForm__Create(ApplicationObject, NEW_INSTANCE, TStartform_VMT);
            InitializeStartWindow(StartFormPtr);
            ActivateWaveMixer();
            ShowStartWindow(StartFormPtr);
            break;
        case 700:
            TTimer__SetEnabled(0, Self->Timer1);
            TControl__SetEnabled(0, Self);
            GenerateMapWithBusyCursor();
            SaveTerrainMapToFile(PendingGeneratedMapFileName);
            ShowStartWindow(StartFormPtr);
            break;
        case 1000:
            ReleaseStartWindowBitmaps(StartFormPtr);
            if (Self->ScenarioModeFlag != 0) {
                PStrStore(StartFormPtr->PlayerNameInput.Text, ScenarioPlayerName, 255);
                RecordStore(PlayerColorOrder, ScenarioPlayerColorOrder, 8);
                StartMenuEconomyLevel = StartFormPtr->EconomyLevelSlider.Value;
            }
            TObject__Free(StartFormPtr);
            NEXT_STEP(1111);
#ifdef HD
            if (SkipIntro != 0)
                NEXT_STEP(1200);
#endif
            NEXT_TICK(1);
            break;
        case 1111:
            NEXT_STEP(1113);
            NEXT_TICK(200);
            TControl__SetEnabled(1, Self);
            DeactivateWaveMixer();
            TControl__SetEnabled(1, Self->backgroundimage);
            TControl__SetEnabled(1, Self->FilmPanel);
            TWinControl__SetFocus(DummyFormPtr);
            PStrStore(PATH_IN(MovieDirectory, CODE_LITERAL(0x23BD)), MEDIA_FILE_NAME(Self->FilmMediaPlayer),
                      255); /* titel.avi */
            TMediaPlayer__Open(Self->FilmMediaPlayer);
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Play(Self->FilmMediaPlayer);
            else
                NEXT_STEP(1120);
            TApplication__ProcessMessages(Application);
            TControl__Show(Self->FilmPanel);
            TControl__BringToFront(Self->FilmPanel);
            break;
        case 1113:
            if (FILM_ENDED) {
                NEXT_STEP(1120);
                NEXT_TICK(1);
            }
            break;
        case 1120:
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Stop(Self->FilmMediaPlayer);
            TMediaPlayer__Close(Self->FilmMediaPlayer);
            TControl__Hide(Self->FilmPanel);
            TControl__SetEnabled(0, Self);
            TControl__SetEnabled(0, Self->backgroundimage);
            ActivateWaveMixer();
            ReleaseFontResources();
            InitializeFontResources();
            NEXT_TICK(10);
            NEXT_STEP(1200);
            break;
        case 1130:
#ifdef HD
            SHOW_BACKGROUND(CODE_LITERAL(0x23B0)); /* bck12x10.BMP */
#else
            if (DISPLAY_IS(800, 600)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x237C)); /* bck80x60.BMP */
            } else if (DISPLAY_IS(640, 480)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2389)); /* bck64x48.BMP */
            } else if (DISPLAY_IS(1024, 768)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x2396)); /* bck10x76.BMP */
            } else if (DISPLAY_IS(1152, 870)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x23A3)); /* bck11x87.BMP */
            } else if (DISPLAY_IS(1280, 1024)) {
                SHOW_BACKGROUND(CODE_LITERAL(0x23B0)); /* bck12x10.BMP */
            }
#endif
            NEXT_TICK(10);
            NEXT_STEP(1140);
            break;
        case 1140:
            TControl__Show(Self->backgroundimage);
            NEXT_TICK(10);
            NEXT_STEP(1200);
            break;
        case 1200:
            PROGRESS_FORM = TForm__Create(Self, NEW_INSTANCE, TWasNunForm_VMT);
            ShowProgressWindow(PROGRESS_FORM);
            TControl__SetEnabled(0, Self);
            NEXT_STEP(1210);
            NEXT_TICK(10);
            break;
        case 1210:
            TTimer__SetEnabled(0, Self->Timer1);
            NEXT_STEP(1220);
            NEXT_TICK(10);
            GenerateMapWithBusyCursor();
            TTimer__SetEnabled(1, Self->Timer1);
            break;
        case 1220:
            TTimer__SetEnabled(0, Self->Timer1);
            NEXT_STEP(1225);
            NEXT_TICK(200);
            ShowProgressMessage(2, PROGRESS_FORM);
            LoadGameResources();
            NEXT_STEP(1500);
            NEXT_TICK(2);
            TTimer__SetEnabled(1, Self->Timer1);
            break;
        case 1225:
            break;
        case 1500:
            InitializeMainWindowControls(MainScreenFormPtr);
            TTimer__SetEnabled(0, Self->Timer1);
            if (Self->LoadMapFlag != 0) {
                ShowProgressMessage(0, PROGRESS_FORM);
                UpdateProgressPercent(100, PROGRESS_FORM);
                RestoreMainMapScrollbarBackgrounds();
                UpdateProgressPercent(100, PROGRESS_FORM);
                LoadSavedGame(PATH_IN(MapDirectory, SelectedMapFileName));
                ApplyAudioAndRefreshWindows();
            }
            if (Self->ScenarioModeFlag != 0) {
                ShowProgressMessage(0, PROGRESS_FORM);
                UpdateProgressPercent(100, PROGRESS_FORM);
                RestoreMainMapScrollbarBackgrounds();
                switch (ScenarioStateFlags[0]) {
                    case 1:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_LITERAL(0x23C7))); /* Geld.his */
                        break;
                    case 2:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_LITERAL(0x23D0))); /* Urlauber.his */
                        break;
                    case 3:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_LITERAL(0x23DD))); /* Koenig.his */
                        break;
                    case 4:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_LITERAL(0x23E8))); /* Luxus.his */
                        break;
                    case 5:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_LITERAL(0x23F2))); /* Surfer.his */
                        break;
                    case 6:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_LITERAL(0x23FD))); /* Oeko.his */
                        break;
#ifdef ENGLISH
                    case 8:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Weltwund.his")));
                        break;
                    case 9:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Camper.his")));
                        break;
                    case 10:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("BBonly.his")));
                        break;
                    case 11:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("PRWunder.his")));
                        break;
                    case 12:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Hurryup.his")));
                        break;
                    case 13:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Challeng.his")));
                        break;
#endif
                }
                PStrStore(ScenarioPlayerName, FirstOwnerDisplayName, 255);
                RecordStore(ScenarioPlayerColorOrder, PlayerColorOrder, 8);
                EconomyDifficulty = *(uint16_t *)&StartMenuEconomyLevel;
                switch (EconomyDifficulty) {
                    case 0:
                        LoanLimit = LoanLimit * 2;
                        InitialFunds = LoanLimit / 2;
                        GameFeatureFlags[5] = 0;
                        PlayerRatingPenaltyFlag = 1;
                        break;
                    case 1:
                        LoanLimit = LoanLimit; /* in the original too */
                        InitialFunds = LoanLimit / 2;
                        GameFeatureFlags[5] = 1;
                        PlayerRatingPenaltyFlag = 0;
                        break;
                    case 2:
                        LoanLimit = LoanLimit / 2;
                        InitialFunds = LoanLimit / 2;
                        GameFeatureFlags[5] = 1;
                        PlayerRatingPenaltyFlag = 0;
                        break;
                }
                LoanChargeFactor = 6;
                ActorBalances[PLAYER] = InitialFunds;
                SetActorLoanBalance(InitialFunds, PLAYER);
                switch (ScenarioStateFlags[0]) {
                    case 1:
                        ActorCountBytes[0] = 1; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_LITERAL(0x2412))); /* ereign1.dat */
                        RemoveScenarioBuildingChoices();
                        break;
                    case 2:
                        ActorCountBytes[0] = 3; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_LITERAL(0x241E))); /* ereign2.dat */
                        break;
                    case 3:
                        ActorCountBytes[0] = 7; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_LITERAL(0x242A))); /* ereign3.dat */
                        break;
                    case 4:
                        ActorCountBytes[0] = 2; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_LITERAL(0x2436))); /* ereign4.dat */
                        RemoveScenarioBuildingChoices();
                        break;
                    case 5:
                        ActorCountBytes[0] = 3; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_LITERAL(0x2442))); /* ereign5.dat */
                        break;
                    case 6:
                        ActorCountBytes[0] = 0; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_LITERAL(0x244E))); /* ereign6.dat */
                        RemoveScenarioBuildingChoices();
                        break;
#ifdef ENGLISH
                    case 8:
                        ActorCountBytes[0] = 4; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign7.dat")));
                        RemoveScenarioBuildingChoices();
                        break;
                    case 9:
                        ActorCountBytes[0] = 3; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign8.dat")));
                        break;
                    case 10:
                        ActorCountBytes[0] = 7; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign9.dat")));
                        SetScenario10BuildingChoiceCount();
                        break;
                    case 11:
                        ActorCountBytes[0] = 4; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign10.dat")));
                        RemoveEventVenueBuildingChoices();
                        break;
                    case 12:
                        ActorCountBytes[0] = 0; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign11.dat")));
                        RemoveScenarioBuildingChoices();
                        ResetBuildMode14Scroll(BuildMenuFormPtr);
                        break;
                    case 13:
                        ActorCountBytes[0] = 5; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign12.dat")));
                        RemoveScenarioBuildingChoices();
                        break;
#endif
                }
                ActorCountBytes[1] = ActorCountBytes[0] + 1; /* LastConfiguredActorIndex */
                Shared.Loop.Last = ActorCountBytes[1];
                for (ActorIndex = 1; ActorIndex <= Shared.Loop.Last; ActorIndex++) {
                    ActorStatusPtr->BankruptcyEventIssued[ActorIndex - 1] = 0;
                }
                for (ActorIndex = ActorCountBytes[1] + 1; ActorIndex <= 8; ActorIndex++) {
                    ActorStatusPtr->BankruptcyEventIssued[ActorIndex - 1] = 1;
                }
                ClearFinanceAccountValues(FinanceMenuFormPtr);
                NewsAudioAndPauseFlags[0] = 1;
                MusicEnabled = 1;
#ifdef ENGLISH
                switch (ScenarioStateFlags[0]) {
                    case 1:
                    case 2:
                    case 3:
                    case 4:
                    case 5:
                    case 6:
                    case 7:
                    case 8:
                    case 11:
                    case 13:
                        InitializeActorBuildSeeds();
                        break;
                }
#else
                InitializeActorBuildSeeds();
#endif
                ApplyAudioAndRefreshWindows();
            }
            UpdateProgressPercent(100, PROGRESS_FORM);
            HideProgressWindow(PROGRESS_FORM);
            TObject__Free(PROGRESS_FORM);
            ActivateMainWindowAfterStartup(MainScreenFormPtr);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003938 */
void THintergrund__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, THintergrund *Self)
{
    TTimer__SetInterval(1, Self->Timer1);
    if (COMPONENT_TAG(Self->Timer1) == 1113)
        COMPONENT_TAG(Self->Timer1) = 1120;
    if (COMPONENT_TAG(Self->Timer1) == 410) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 420;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000039b7 */
void THintergrund__FilmPanelClick(TObject Sender, THintergrund *Self)
{
    if (COMPONENT_TAG(Self->Timer1) == 1113) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 1120;
    }
    if (COMPONENT_TAG(Self->Timer1) == 410) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 420;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a36 */
void THintergrund__backgroundimageClick(TObject Sender, void *Self)
{
    THintergrund__FilmPanelClick(Sender, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a4d */
void THintergrund__FormCreate(TObject Sender, THintergrund *Self)
{
    METHOD_STORE(&((TApplicationFields *)Application)->OnActivate, (void *)THintergrund__AppOnActivate, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a77 */
void THintergrund__FormActivate(TObject Sender, void *Self)
{
    THintergrund__AppOnActivate(Sender, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a8e */
void THintergrund__FormClose(TObject Sender, uint8_t *Action, void *Self)
{
    TObject__Free(SharedButtonBitmaps[0]);
    TObject__Free(SharedButtonBitmaps[1]);
    TObject__Free(SharedButtonBitmaps[2]);
    TObject__Free(SharedButtonBitmaps[3]);
    TObject__Free(SharedButtonBitmaps[4]);
    TObject__Free(SharedButtonBitmaps[5]);
    TObject__Free(SharedButtonBitmaps[6]);
    TObject__Free(SharedButtonBitmaps[7]);
    TObject__Free(SharedButtonBitmaps[8]);
    *Action = 2;
} /* caFree */
#endif

#ifdef SPLICE /* {$IFNDEF ENGLISH} in BACKGROU.PAS */
/* ADDRESS: MAIN 0x00003aff */
void BackgroundWriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x00003b06 */
void BackgroundReadStateHook(void *StateFile)
{
}
#endif
