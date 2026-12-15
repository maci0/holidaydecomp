/* OPTIONEN.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/animation.h"
#include "ui/build_menu.h"
#include "ui/credits.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/high_scores.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "render/bitmap_controls.h"
#include "ui/options.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0151 */
void TOptionsCloseButton__Activate(void *Self)
{
    TOptionenform__CloseOptionsWindow(OptionsFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0163 */
void TOptionsDoneButton__Activate(void *Self)
{
    TOptionenform__CloseOptionsWindow(OptionsFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0175 */
void TOptionsScoresButton__Activate(void *Self)
{
    ShowHighScoreWindow(HighscoreFormPtr);
    HighscoreFormPtr->ReturnToOptions = 1;
    TControl__SetEnabled(1, HighscoreFormPtr);
    TControl__SetEnabled(0, OptionsFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c01ab */
void TOptionsCreditsButton__Activate(void *Self)
{
    MapWorkspacePointers[16] = TForm__Create(ApplicationObject, NEW_INSTANCE, TCreditform_VMT); /* CreditWindowSlot */
    ShowCredits(MapWorkspacePointers[16]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c01dc */
void TOptionsMusicEnabledToggle__Activate(TBitmapToggle *Self)
{
    if (Self->Selected != 0)
        StartMusicPlayback();
    else
        StopMusicPlayback();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c01fa */
void NEAR UpdateMusicTrackEnabled(uint16_t TrackNumber, uint8_t *Enabled)
{
    if (TrackNumber - 1 == SelectedTrack)
        *Enabled = 1;
    else {
        _DL = *Enabled;
        _AX = TrackNumber - 1;
        MusicTrackEnabledFlags[_AX] = _DL;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0224 */
void TOptionsTrack1EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(1, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0239 */
void TOptionsTrack2EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(2, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c024e */
void TOptionsTrack3EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(3, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0263 */
void TOptionsTrack4EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(4, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0278 */
void TOptionsTrack5EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(5, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c028d */
void TOptionsTrack6EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(6, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c02a2 */
void TOptionsTrack7EnabledToggle__Activate(TBitmapToggle *Self)
{
    UpdateMusicTrackEnabled(7, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c044f */
void TOptionsTrack1SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(1, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0464 */
void TOptionsTrack2SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(2, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0479 */
void TOptionsTrack3SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(3, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c048e */
void TOptionsTrack4SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(4, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c04a3 */
void TOptionsTrack5SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(5, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c04b8 */
void TOptionsTrack6SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(6, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c04cd */
void TOptionsTrack7SelectionToggle__Activate(TBitmapToggle *Self)
{
    SelectMusicTrack(7, &Self->Selected);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c04e2 */
void TOptionsMidiVolumeSlider__Activate(TBitmapSlider *Self)
{
    SetMidiOutputVolume(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c04f9 */
void TOptionsSoundEffectsEnabledToggle__Activate(TBitmapToggle *Self)
{
    GameFeatureFlags_L0000[1] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c050b */
void TOptionsWaveVolumeSlider__Activate(TBitmapSlider *Self)
{
    SetWaveOutputVolume(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0522 */
void TOptionsNewsAudioEnabledToggle__Activate(TBitmapToggle *Self)
{
    NewsAudioAndPauseFlags[0] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0534 */
void TOptionsNewsVolumeSlider__Activate(TBitmapSlider *Self)
{
    NewsVolume = Self->Value;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c054d */
void TOptionsNewsCategory0EnabledToggle__Activate(TBitmapToggle *Self)
{
    NewsCategoryFlags01[0] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c055f */
void TOptionsNewsCategory1EnabledToggle__Activate(TBitmapToggle *Self)
{
    NewsCategoryFlags01[1] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0571 */
void TOptionsNewsCategory2EnabledToggle__Activate(TBitmapToggle *Self)
{
    NewsCategoryFlags23[0] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0583 */
void TOptionsNewsCategory3EnabledToggle__Activate(TBitmapToggle *Self)
{
    NewsCategoryFlags23[1] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0595 */
void TOptionsAutoFinanceDisplayToggle__Activate(TBitmapToggle *Self)
{
    GameFeatureFlags_L0002[2] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c05a7 */
void TOptionsAuctionStartPromptToggle__Activate(TBitmapToggle *Self)
{
    GameFeatureFlags_L0002[1] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c05b9 */
void TOptionsContextHintsEnabledToggle__Activate(TBitmapToggle *Self)
{
    GameFeatureFlags_L0000[0] = Self->Selected;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c05cb */
void TOptionsAnimationsEnabledToggle__Activate(TBitmapToggle *Self)
{
    ActorProcessingOptionBytes[1] = Self->Selected;
    if (ActorProcessingOptionBytes[1] != 0)
        ShowFilteredActorKinds();
    else
        HideFilteredActorKinds();
    if (ActorProcessingOptionBytes[1] != 0)
        RenderAnimationFrame();
    else {
        RedrawMainMap(MainScreenFormPtr);
        TControl__Refresh(MainScreenFormPtr->Hauptbild);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0619 */
void TOptionsGameSpeedSlider__Activate(TBitmapSlider *Self)
{
    GameSpeedPeriod = 100L - Self->Value;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0637 */
void TOptionsDisastersEnabledToggle__Activate(TBitmapToggle *Self)
{
    GameFeatureFlags_L0002[3] = Self->Selected;
    if (Self->Selected == 0)
        PlayerRatingPenaltyFlag = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0656 */
void TOptionsOwnershipOverlayToggle__Activate(void *Self)
{
    TOptionenform *W;
    MapOverlayFlags[0] = 1;
    MapOverlayFlags[1] = 0;
    W = OptionsFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->RatingOverlayToggle);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->NoOverlayToggle);
    RedrawMainMap(MainScreenFormPtr);
    TControl__Refresh(MainScreenFormPtr->Hauptbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c06ba */
void TOptionsRatingOverlayToggle__Activate(void *Self)
{
    TOptionenform *W;
    MapOverlayFlags[0] = 0;
    MapOverlayFlags[1] = 1;
    W = OptionsFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->OwnershipOverlayToggle);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->NoOverlayToggle);
    RedrawMainMap(MainScreenFormPtr);
    TControl__Refresh(MainScreenFormPtr->Hauptbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c071e */
void TOptionsNoOverlayToggle__Activate(void *Self)
{
    TOptionenform *W;
    MapOverlayFlags[0] = 0;
    MapOverlayFlags[1] = 0;
    W = OptionsFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->OwnershipOverlayToggle);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->RatingOverlayToggle);
    RedrawMainMap(MainScreenFormPtr);
    TControl__Refresh(MainScreenFormPtr->Hauptbild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0782 */
void TOptionenform__FormShow(TObject Sender, void *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0e79 */
void TOptionenform__FormHide(TObject Sender, void *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c0e80 */
void TOptionenform__CloseOptionsWindow(void *Self)
{
    TForm__Hide(Self);
    RestoreWindowEnabledStates();
    DeactivateModeButton(2);
    ReleaseOptionsBitmaps(Self);
    ResumeMainAnimationTimer();
    TWinControl__SetFocus(MainScreenFormPtr);
    TForm__Close(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c231c */
void TOptionenform__ReleaseOptionsBitmaps(TOptionenform *Self)
{
    TObject__Free(Self->BackgroundBitmap);
    TObject__Free(Self->SmallButtonBitmap);
    TObject__Free(Self->SmallButtonPressedBitmap);
    TObject__Free(Self->ToggleBitmap);
    TObject__Free(Self->ToggleSelectedBitmap);
    TObject__Free(Self->SelectionBitmap);
    TObject__Free(Self->SelectedSelectionBitmap);
    TObject__Free(Self->ButtonBitmap);
    TObject__Free(Self->ButtonPressedBitmap);
    TObject__Free(Self->SliderDecreaseBitmap);
    TObject__Free(Self->SliderDecreasePressedBitmap);
    TObject__Free(Self->SliderIncreaseBitmap);
    TObject__Free(Self->SliderIncreasePressedBitmap);
    TObject__Free(Self->SliderThumbBitmap);
    TObject__Free(Self->SliderTrackBitmap);
}
#endif

#define OPTIONEN_BILD(Self) (*(TObject *)&(Self)->Bild)
/* Button.HandleMouseUp, VMT slot 0x20, on the button Self->Field */
#define BUTTON_UP(Self, Field)                                                                                         \
    VMT_METHOD(TPointerMethod, (Self)->Field.Control, 0x20)(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)
#define SLIDER_UP(Self, Field) HandleSliderMouseUp(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)

#define SLIDER_MOVE(Self, Field) HandleSliderMouseMove(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)

#define BUTTON_DOWN(Self, Field)                                                                                       \
    VMT_METHOD(TPointerMethod, (Self)->Field.Control, 0x1C)(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)
#define TOGGLE_AT(Self, Field) ToggleSelectionAtPoint(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)
#define SELECT_AT(Self, Field) SelectBitmapToggleAtPoint(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)
#define SLIDER_DOWN(Self, Field) HandleSliderMouseDown(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c2404 */
void TOptionenform__bildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TOptionenform *Self)
{
    Self->Drag.Active = 0;
    if (BUTTON_DOWN(Self, CloseButton) || BUTTON_DOWN(Self, DoneButton) || BUTTON_DOWN(Self, ScoresButton) ||
        BUTTON_DOWN(Self, CreditsButton) /* Close, Done, Scores, Credits */
        || TOGGLE_AT(Self, MusicEnabledToggle) || TOGGLE_AT(Self, Track1EnabledToggle) ||
        TOGGLE_AT(Self, Track2EnabledToggle) || TOGGLE_AT(Self, Track3EnabledToggle) /* Music, Track1..3Enabled */
        || TOGGLE_AT(Self, Track4EnabledToggle) || TOGGLE_AT(Self, Track5EnabledToggle) ||
        TOGGLE_AT(Self, Track6EnabledToggle) || TOGGLE_AT(Self, Track7EnabledToggle) /* Track4..7Enabled */
        || SELECT_AT(Self, Track1SelectionToggle) || SELECT_AT(Self, Track2SelectionToggle) ||
        SELECT_AT(Self, Track3SelectionToggle) || SELECT_AT(Self, Track4SelectionToggle) /* Track1..4Selection */
        || SELECT_AT(Self, Track5SelectionToggle) || SELECT_AT(Self, Track6SelectionToggle) ||
        SELECT_AT(Self, Track7SelectionToggle) /* Track5..7Selection */
        || SLIDER_DOWN(Self, MidiVolumeSlider) || TOGGLE_AT(Self, SoundEffectsEnabledToggle) ||
        SLIDER_DOWN(Self, WaveVolumeSlider) ||
        TOGGLE_AT(Self, NewsAudioEnabledToggle) /* MidiVolume, SoundEffects, WaveVolume, NewsAudio */
        || SLIDER_DOWN(Self, NewsVolumeSlider) || TOGGLE_AT(Self, NewsCategory0EnabledToggle) ||
        TOGGLE_AT(Self, NewsCategory1EnabledToggle) ||
        TOGGLE_AT(Self, NewsCategory2EnabledToggle) /* NewsVolume, NewsCategory0..2 */
        || TOGGLE_AT(Self, NewsCategory3EnabledToggle) || TOGGLE_AT(Self, AutoFinanceDisplayToggle) ||
        TOGGLE_AT(Self, AuctionStartPromptToggle) ||
        TOGGLE_AT(Self, ContextHintsEnabledToggle) /* NewsCategory3, AutoFinance, AuctionPrompt, ContextHints */
        || TOGGLE_AT(Self, AnimationsEnabledToggle) || SLIDER_DOWN(Self, GameSpeedSlider) ||
        TOGGLE_AT(Self, DisastersEnabledToggle) /* Animations, GameSpeed, Disasters */
        || SELECT_AT(Self, OwnershipOverlayToggle) || SELECT_AT(Self, RatingOverlayToggle) ||
        SELECT_AT(Self, NoOverlayToggle)) /* Ownership, Rating, NoOverlay */
        TControl__Refresh(Self->Bild);
    else if (X >= 16 && (int)(_AX = X) <= Self->Form.Width && Y >= 0 && Y < 16) {
        Self->Drag.Active = 1;
        GetCursorPos((TPoint *)&Self->Drag.OriginX);
        Self->Drag.OriginX = (_AX = Self->Drag.OriginX, _AX - Self->Form.Left);
        Self->Drag.OriginY = (_AX = Self->Drag.OriginY, _AX - Self->Form.Top);
        if (Self->Drag.Latched == 0) {
            Self->Drag.SavedHeight = Self->Form.Height;
            TControl__SetHeight(16, Self);
        }
        Self->Drag.Latched = (Shift & 0x40) != 0;
    }
} /* ssDouble */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c29f0 */
void TOptionenform__bildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TOptionenform *Self)
{
    if (SLIDER_MOVE(Self, MidiVolumeSlider) || SLIDER_MOVE(Self, WaveVolumeSlider) ||
        SLIDER_MOVE(Self, NewsVolumeSlider) || SLIDER_MOVE(Self, GameSpeedSlider))
        TControl__Refresh(Self->Bild);
    else if (Self->Drag.Active != 0 && (Shift & 8)) { /* ssLeft */
        GetCursorPos((TPoint *)&Self->Drag.CurrentX);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->Drag.CurrentX - Self->Drag.OriginX))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->Drag.CurrentY - Self->Drag.OriginY))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c2b17 */
void TOptionenform__bildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TOptionenform *Self)
{
    if (BUTTON_UP(Self, CloseButton) || BUTTON_UP(Self, DoneButton) || BUTTON_UP(Self, ScoresButton) ||
        BUTTON_UP(Self, CreditsButton) /* Close, Done, Scores, Credits */
        || SLIDER_UP(Self, MidiVolumeSlider) || SLIDER_UP(Self, WaveVolumeSlider) ||
        SLIDER_UP(Self, NewsVolumeSlider) || SLIDER_UP(Self, GameSpeedSlider)) /* Midi, Wave, News, GameSpeed */
        TControl__Refresh(Self->Bild);
    else if (Self->Drag.Active != 0 && Self->Drag.Latched == 0)
        TControl__SetHeight(Self->Drag.SavedHeight, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c33cb */
void TOptionenform__FormClose(TObject Sender, uint8_t *Action, void *Self)
{
    *Action = 2;
} /* caFree */
#endif
