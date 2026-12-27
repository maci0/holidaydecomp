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
#define FIRST_STEP STARTUP_STAGE_CONFIGURE_DISPLAY
#define STEP_AFTER_LOGO STARTUP_STAGE_INIT_RESOURCES
#define STEP_AFTER_RESOURCES STARTUP_STAGE_OPEN_TITLE_MIDI
#else
#define FIRST_STEP STARTUP_STAGE_INIT_RESOURCES
#define STEP_AFTER_LOGO STARTUP_STAGE_OPEN_TITLE_MIDI
#define STEP_AFTER_RESOURCES STARTUP_STAGE_CONFIGURE_DISPLAY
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
#define FILM_ENDED (TMediaPlayer__GetPosition(Self->FilmMediaPlayer) == TMediaPlayer__GetLength(Self->FilmMediaPlayer))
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
        case STARTUP_STAGE_INIT_RESOURCES:
            InitializeGameResources();
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_CLOSE]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_CLOSE_PRESSED]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_BUTTON]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_BUTTON_PRESSED]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_LIST]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN_PRESSED]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP]);
            CREATE_BITMAP(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP_PRESSED]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("close.bmp"), SharedButtonBitmaps[SHARED_BITMAP_CLOSE]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("closepre.bmp"), SharedButtonBitmaps[SHARED_BITMAP_CLOSE_PRESSED]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datB1.bmp"), SharedButtonBitmaps[SHARED_BITMAP_BUTTON]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datB1pr.bmp"), SharedButtonBitmaps[SHARED_BITMAP_BUTTON_PRESSED]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datListe.bmp"), SharedButtonBitmaps[SHARED_BITMAP_LIST]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datDow.bmp"), SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datDowPr.bmp"), SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN_PRESSED]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datUp.bmp"), SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP]);
            LOAD_BITMAP(Shared.Temp, CODE_TEXT("datUpPr.bmp"), SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP_PRESSED]);
#ifndef ENGLISH
            DeactivateWaveMixer();
#endif
            NEXT_STEP(STEP_AFTER_RESOURCES);
            NEXT_TICK(1);
            break;
        case STARTUP_STAGE_CONFIGURE_DISPLAY:
#ifdef ENGLISH
            DeactivateWaveMixer();
#endif
            TControl__SetHeight(320, Self->FilmPanel);
            TControl__SetWidth(432, Self->FilmPanel);
            TControl__SetTop((Self->Form.Height - Self->FilmPanel->Height) / 2, Self->FilmPanel);
            TControl__SetLeft((Self->Form.Width - Self->FilmPanel->Width) / 2, Self->FilmPanel);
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
            NEXT_STEP(STARTUP_STAGE_BEFORE_INTRO);
            NEXT_TICK(1);
            break;
        case STARTUP_STAGE_BEFORE_INTRO:
            NEXT_STEP(STARTUP_STAGE_START_INTRO_MOVIE);
            NEXT_TICK(1);
            break;
        case STARTUP_STAGE_START_INTRO_MOVIE:
            NEXT_STEP(STARTUP_STAGE_POLL_INTRO_MOVIE);
            NEXT_TICK(200);
            TControl__SetEnabled(1, Self);
            TControl__SetEnabled(1, Self->backgroundimage);
            TControl__SetEnabled(1, Self->FilmPanel);
            TControl__Show(Self->FilmPanel);
            TControl__BringToFront(Self->FilmPanel);
            PStrStore(PATH_IN(MovieDirectory, CODE_TEXT("sunflow.avi")), MEDIA_FILE_NAME(Self->FilmMediaPlayer),
                      255); /* sunflow.avi */
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Open(Self->FilmMediaPlayer);
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Play(Self->FilmMediaPlayer);
            else
                NEXT_STEP(STARTUP_STAGE_STOP_INTRO_MOVIE);
            break;
        case STARTUP_STAGE_POLL_INTRO_MOVIE:
            if (FILM_ENDED) {
                NEXT_STEP(STARTUP_STAGE_STOP_INTRO_MOVIE);
                NEXT_TICK(1);
            }
            break;
        case STARTUP_STAGE_STOP_INTRO_MOVIE:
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
        case STARTUP_STAGE_OPEN_TITLE_MIDI:
            PStrStore(PATH_IN(MusicDirectory, CODE_TEXT("holiday.mid")), MEDIA_FILE_NAME(Self->MusikMediaPlayer),
                      255); /* holiday.mid */
            TMediaPlayer__Open(Self->MusikMediaPlayer);
            NEXT_TICK(1);
            NEXT_STEP(STARTUP_STAGE_PLAY_TITLE_MIDI);
            break;
        case STARTUP_STAGE_PLAY_TITLE_MIDI:
            if (MEDIA_ERROR(Self->MusikMediaPlayer) == 0)
                TMediaPlayer__Play(Self->MusikMediaPlayer);
            NEXT_TICK(1000);
            NEXT_STEP(STARTUP_STAGE_SHOW_TITLE_SPLASH);
            break;
        case STARTUP_STAGE_SHOW_TITLE_SPLASH:
            if (DISPLAY_IS(800, 600)) {
                SHOW_BACKGROUND(CODE_TEXT("tit80x60.BMP"));
            } else if (DISPLAY_IS(640, 480)) {
                SHOW_BACKGROUND(CODE_TEXT("tit64x48.BMP"));
            } else if (DISPLAY_IS(1024, 768)) {
                SHOW_BACKGROUND(CODE_TEXT("tit10x76.BMP"));
            } else if (DISPLAY_IS(1152, 870)) {
                SHOW_BACKGROUND(CODE_TEXT("tit11x87.BMP"));
            } else if (DISPLAY_IS(1280, 1024)) {
                SHOW_BACKGROUND(CODE_TEXT("tit12x10.BMP"));
            }
            NEXT_TICK(1);
            NEXT_STEP(STARTUP_STAGE_WAIT_TITLE_SPLASH);
            break;
        case STARTUP_STAGE_WAIT_TITLE_SPLASH:
            TControl__Show(Self->backgroundimage);
            NEXT_TICK(3000);
            NEXT_STEP(STARTUP_STAGE_LOAD_MENU_BACKDROP);
            break;
        case STARTUP_STAGE_LOAD_MENU_BACKDROP:
            if (DISPLAY_IS(800, 600)) {
                SHOW_BACKGROUND(CODE_TEXT("bck80x60.BMP"));
            } else if (DISPLAY_IS(640, 480)) {
                SHOW_BACKGROUND(CODE_TEXT("bck64x48.BMP"));
            } else if (DISPLAY_IS(1024, 768)) {
                SHOW_BACKGROUND(CODE_TEXT("bck10x76.BMP"));
            } else if (DISPLAY_IS(1152, 870)) {
                SHOW_BACKGROUND(CODE_TEXT("bck11x87.BMP"));
            } else if (DISPLAY_IS(1280, 1024)) {
                SHOW_BACKGROUND(CODE_TEXT("bck12x10.BMP"));
            }
            NEXT_TICK(1);
            NEXT_STEP(STARTUP_STAGE_OPEN_START_MENU);
            break;
        case STARTUP_STAGE_OPEN_START_MENU:
            TTimer__SetEnabled(0, Self->Timer1);
            TControl__SetEnabled(0, Self);
            StartFormPtr = TForm__Create(ApplicationObject, NEW_INSTANCE, TStartform_VMT);
            InitializeStartWindow(StartFormPtr);
            ActivateWaveMixer();
            ShowStartWindow(StartFormPtr);
            break;
        case STARTUP_STAGE_GENERATE_CUSTOM_MAP:
            TTimer__SetEnabled(0, Self->Timer1);
            TControl__SetEnabled(0, Self);
            GenerateMapWithBusyCursor();
            SaveTerrainMapToFile(PendingGeneratedMapFileName);
            ShowStartWindow(StartFormPtr);
            break;
        case STARTUP_STAGE_FINISH_START_MENU:
            ReleaseStartWindowBitmaps(StartFormPtr);
            if (Self->ScenarioModeFlag != 0) {
                PStrStore(StartFormPtr->PlayerNameInput.Text, ScenarioPlayerName, 255);
                RecordStore(PlayerColorOrder, ScenarioPlayerColorOrder, 8);
                StartMenuEconomyLevel = StartFormPtr->EconomyLevelSlider.Value;
            }
            TObject__Free(StartFormPtr);
            NEXT_STEP(STARTUP_STAGE_START_TITLE_MOVIE);
            NEXT_TICK(1);
            break;
        case STARTUP_STAGE_START_TITLE_MOVIE:
            NEXT_STEP(STARTUP_STAGE_POLL_TITLE_MOVIE);
            NEXT_TICK(200);
            TControl__SetEnabled(1, Self);
            DeactivateWaveMixer();
            TControl__SetEnabled(1, Self->backgroundimage);
            TControl__SetEnabled(1, Self->FilmPanel);
            TWinControl__SetFocus(DummyFormPtr);
            PStrStore(PATH_IN(MovieDirectory, CODE_TEXT("titel.avi")), MEDIA_FILE_NAME(Self->FilmMediaPlayer),
                      255); /* titel.avi */
            TMediaPlayer__Open(Self->FilmMediaPlayer);
            if (MEDIA_ERROR(Self->FilmMediaPlayer) == 0)
                TMediaPlayer__Play(Self->FilmMediaPlayer);
            else
                NEXT_STEP(STARTUP_STAGE_STOP_TITLE_MOVIE);
            TApplication__ProcessMessages(Application);
            TControl__Show(Self->FilmPanel);
            TControl__BringToFront(Self->FilmPanel);
            break;
        case STARTUP_STAGE_POLL_TITLE_MOVIE:
            if (FILM_ENDED) {
                NEXT_STEP(STARTUP_STAGE_STOP_TITLE_MOVIE);
                NEXT_TICK(1);
            }
            break;
        case STARTUP_STAGE_STOP_TITLE_MOVIE:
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
            NEXT_STEP(STARTUP_STAGE_SHOW_PROGRESS);
            break;
        case STARTUP_STAGE_RELOAD_MENU_BACKDROP:
            if (DISPLAY_IS(800, 600)) {
                SHOW_BACKGROUND(CODE_TEXT("bck80x60.BMP"));
            } else if (DISPLAY_IS(640, 480)) {
                SHOW_BACKGROUND(CODE_TEXT("bck64x48.BMP"));
            } else if (DISPLAY_IS(1024, 768)) {
                SHOW_BACKGROUND(CODE_TEXT("bck10x76.BMP"));
            } else if (DISPLAY_IS(1152, 870)) {
                SHOW_BACKGROUND(CODE_TEXT("bck11x87.BMP"));
            } else if (DISPLAY_IS(1280, 1024)) {
                SHOW_BACKGROUND(CODE_TEXT("bck12x10.BMP"));
            }
            NEXT_TICK(10);
            NEXT_STEP(STARTUP_STAGE_SHOW_MENU_BACKDROP);
            break;
        case STARTUP_STAGE_SHOW_MENU_BACKDROP:
            TControl__Show(Self->backgroundimage);
            NEXT_TICK(10);
            NEXT_STEP(STARTUP_STAGE_SHOW_PROGRESS);
            break;
        case STARTUP_STAGE_SHOW_PROGRESS:
            PROGRESS_FORM = TForm__Create(Self, NEW_INSTANCE, TWasNunForm_VMT);
            ShowProgressWindow(PROGRESS_FORM);
            TControl__SetEnabled(0, Self);
            NEXT_STEP(STARTUP_STAGE_GENERATE_TERRAIN);
            NEXT_TICK(10);
            break;
        case STARTUP_STAGE_GENERATE_TERRAIN:
            TTimer__SetEnabled(0, Self->Timer1);
            NEXT_STEP(STARTUP_STAGE_LOAD_GAME_RESOURCES);
            NEXT_TICK(10);
            GenerateMapWithBusyCursor();
            TTimer__SetEnabled(1, Self->Timer1);
            break;
        case STARTUP_STAGE_LOAD_GAME_RESOURCES:
            TTimer__SetEnabled(0, Self->Timer1);
            NEXT_STEP(STARTUP_STAGE_IDLE_BEFORE_SESSION);
            NEXT_TICK(200);
            ShowProgressMessage(2, PROGRESS_FORM);
            LoadGameResources();
            NEXT_STEP(STARTUP_STAGE_ENTER_GAME);
            NEXT_TICK(2);
            TTimer__SetEnabled(1, Self->Timer1);
            break;
        case STARTUP_STAGE_IDLE_BEFORE_SESSION:
            break;
        case STARTUP_STAGE_ENTER_GAME:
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
                switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
                    case SCENARIO_MONEY:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_TEXT("Geld.his")));
                        break;
                    case SCENARIO_GUESTS:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_TEXT("Urlauber.his")));
                        break;
                    case SCENARIO_KING:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_TEXT("Koenig.his")));
                        break;
                    case SCENARIO_LUXURY:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_TEXT("Luxus.his")));
                        break;
                    case SCENARIO_SURFER:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_TEXT("Surfer.his")));
                        break;
                    case SCENARIO_ECO:
                        LoadSavedGame(PATH_IN(ScenarioDirectory, CODE_TEXT("Oeko.his")));
                        break;
#ifdef ENGLISH
                    case SCENARIO_EAST_FRISIA:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Weltwund.his")));
                        break;
                    case SCENARIO_CAMPER:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Camper.his")));
                        break;
                    case SCENARIO_BED_AND_BREAKFAST:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("BBonly.his")));
                        break;
                    case SCENARIO_PR_MIRACLE:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("PRWunder.his")));
                        break;
                    case SCENARIO_HURRY:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Hurryup.his")));
                        break;
                    case SCENARIO_CHALLENGE:
                        LoadSavedGame(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("Challeng.his")));
                        break;
#endif
                }
                PStrStore(ScenarioPlayerName, FirstOwnerDisplayName, 255);
                RecordStore(ScenarioPlayerColorOrder, PlayerColorOrder, 8);
                EconomyDifficulty = *(uint16_t *)&StartMenuEconomyLevel;
                switch (EconomyDifficulty) {
                    case ECONOMY_DIFFICULTY_EASY:
                        LoanLimit = LoanLimit * 2;
                        InitialFunds = LoanLimit / 2;
                        GameFeatureFlags[FEATURE_DISASTERS] = 0;
                        PlayerRatingPenaltyFlag = 1;
                        break;
                    case ECONOMY_DIFFICULTY_NORMAL:
                        LoanLimit = LoanLimit; /* in the original too */
                        InitialFunds = LoanLimit / 2;
                        GameFeatureFlags[FEATURE_DISASTERS] = 1;
                        PlayerRatingPenaltyFlag = 0;
                        break;
                    case ECONOMY_DIFFICULTY_HARD:
                        LoanLimit = LoanLimit / 2;
                        InitialFunds = LoanLimit / 2;
                        GameFeatureFlags[FEATURE_DISASTERS] = 1;
                        PlayerRatingPenaltyFlag = 0;
                        break;
                }
                LoanChargeFactor = 6;
                ActorBalances[PLAYER] = InitialFunds;
                SetActorLoanBalance(InitialFunds, PLAYER);
                switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
                    case SCENARIO_MONEY:
                        ActorCountBytes[0] = 1; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_TEXT("ereign1.dat")));
                        RemoveScenarioBuildingChoices();
                        break;
                    case SCENARIO_GUESTS:
                        ActorCountBytes[0] = 3; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_TEXT("ereign2.dat")));
                        break;
                    case SCENARIO_KING:
                        ActorCountBytes[0] = 7; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_TEXT("ereign3.dat")));
                        break;
                    case SCENARIO_LUXURY:
                        ActorCountBytes[0] = 2; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_TEXT("ereign4.dat")));
                        RemoveScenarioBuildingChoices();
                        break;
                    case SCENARIO_SURFER:
                        ActorCountBytes[0] = 3; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_TEXT("ereign5.dat")));
                        break;
                    case SCENARIO_ECO:
                        ActorCountBytes[0] = 0; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(GameDataDirectory, CODE_TEXT("ereign6.dat")));
                        RemoveScenarioBuildingChoices();
                        break;
#ifdef ENGLISH
                    case SCENARIO_EAST_FRISIA:
                        ActorCountBytes[0] = 4; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign7.dat")));
                        RemoveScenarioBuildingChoices();
                        break;
                    case SCENARIO_CAMPER:
                        ActorCountBytes[0] = 3; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign8.dat")));
                        break;
                    case SCENARIO_BED_AND_BREAKFAST:
                        ActorCountBytes[0] = 7; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign9.dat")));
                        SetScenario10BuildingChoiceCount();
                        break;
                    case SCENARIO_PR_MIRACLE:
                        ActorCountBytes[0] = 4; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign10.dat")));
                        RemoveEventVenueBuildingChoices();
                        break;
                    case SCENARIO_HURRY:
                        ActorCountBytes[0] = 0; /* ComputerOpponentCountIndex */
                        LoadTimedEventsFromFile(PATH_IN(UpgradeDirectoryPath, CODE_TEXT("ereign11.dat")));
                        RemoveScenarioBuildingChoices();
                        ResetBuildMode14Scroll(BuildMenuFormPtr);
                        break;
                    case SCENARIO_CHALLENGE:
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
                NewsAudioAndPauseFlags[NEWS_AUDIO_ENABLED_FLAG] = 1;
                MusicEnabled = 1;
#ifdef ENGLISH
                switch (ScenarioStateFlags[ACTIVE_SCENARIO_INDEX_FLAG]) {
                    case SCENARIO_MONEY:
                    case SCENARIO_GUESTS:
                    case SCENARIO_KING:
                    case SCENARIO_LUXURY:
                    case SCENARIO_SURFER:
                    case SCENARIO_ECO:
                    case SCENARIO_TUTORIAL:
                    case SCENARIO_EAST_FRISIA:
                    case SCENARIO_PR_MIRACLE:
                    case SCENARIO_CHALLENGE:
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
    if (COMPONENT_TAG(Self->Timer1) == STARTUP_STAGE_POLL_TITLE_MOVIE)
        COMPONENT_TAG(Self->Timer1) = STARTUP_STAGE_STOP_TITLE_MOVIE;
    if (COMPONENT_TAG(Self->Timer1) == STARTUP_STAGE_POLL_INTRO_MOVIE) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = STARTUP_STAGE_STOP_INTRO_MOVIE;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000039b7 */
void THintergrund__FilmPanelClick(TObject Sender, THintergrund *Self)
{
    if (COMPONENT_TAG(Self->Timer1) == STARTUP_STAGE_POLL_TITLE_MOVIE) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = STARTUP_STAGE_STOP_TITLE_MOVIE;
    }
    if (COMPONENT_TAG(Self->Timer1) == STARTUP_STAGE_POLL_INTRO_MOVIE) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = STARTUP_STAGE_STOP_INTRO_MOVIE;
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
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_CLOSE]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_CLOSE_PRESSED]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_BUTTON]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_BUTTON_PRESSED]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_LIST]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN_PRESSED]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP]);
    TObject__Free(SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP_PRESSED]);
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
