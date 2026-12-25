/* OPTIONEN.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/animation.h"
#include "ui/background.h"
#include "ui/build_menu.h"
#include "ui/credits.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/help.h"
#include "ui/high_scores.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "render/bitmap_controls.h"
#include "ui/options.h"
#include "render/hd_view.h"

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
        MusicTrackEnabledFlags[TrackNumber - 1] = *Enabled;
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
/* ADDRESS: MAIN 0x000c02b7 */
#define CLEAR_OTHER_TRACK(Number)                                                                                      \
    if (TrackNumber != (Number))                                                                                       \
    TBitmapToggle__ClearSelection(Shared.Tail.With->Bild, &Shared.Tail.With->Track##Number##SelectionToggle)
void NEAR SelectMusicTrack(uint16_t TrackNumber, uint8_t *Selected)
{
    union { /* the original reuses the string's frame bytes */
        uint8_t Temp[256];
        struct {
            uint8_t Fill[252];
            TOptionenform *With; /* with OptionsFormPtr */
        } Tail;
    } Shared;
    if (MusicTrackEnabledFlags[TrackNumber - 1] != 0) {
        Shared.Tail.With = OptionsFormPtr;
        CLEAR_OTHER_TRACK(1);
        CLEAR_OTHER_TRACK(2);
        CLEAR_OTHER_TRACK(3);
        CLEAR_OTHER_TRACK(4);
        CLEAR_OTHER_TRACK(5);
        CLEAR_OTHER_TRACK(6);
        CLEAR_OTHER_TRACK(7);
        if (MusicEnabled != 0) {
            TMediaPlayer__Stop(BackgroundFormPtr->MusikMediaPlayer);
            TMediaPlayer__Eject(BackgroundFormPtr->MusikMediaPlayer);
            TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
        }
        SelectedMusicTrack = TrackNumber - 1;
        PStrStore(
            (PStrLoad(Shared.Temp, MusicDirectory), PStrCat(Shared.Temp, TrackFileNames[TrackNumber - 1]), Shared.Temp),
            MEDIA_FILE_NAME(BackgroundFormPtr->MusikMediaPlayer), 255);
        if (MusicEnabled != 0) {
            TMediaPlayer__Open(BackgroundFormPtr->MusikMediaPlayer);
            TMediaPlayer__Play(BackgroundFormPtr->MusikMediaPlayer);
        }
    } else
        *Selected = 0;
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
    TBitmapToggle__ClearSelection(W->Bild, &W->RatingOverlayToggle);
    TBitmapToggle__ClearSelection(W->Bild, &W->NoOverlayToggle);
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
    TBitmapToggle__ClearSelection(W->Bild, &W->OwnershipOverlayToggle);
    TBitmapToggle__ClearSelection(W->Bild, &W->NoOverlayToggle);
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
    TBitmapToggle__ClearSelection(W->Bild, &W->OwnershipOverlayToggle);
    TBitmapToggle__ClearSelection(W->Bild, &W->RatingOverlayToggle);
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
/* ADDRESS: MAIN 0x000c0789 */
#define ENABLE(Field) VMT_METHOD(TDrawMethod, Self->Field.Control, VMT_ENABLE)(Self->Bild, &Self->Field)
void TOptionenform__ShowOptionsWindow(TOptionenform *Self)
{
    SaveAndDisableOtherWindows(10);
    CollapseControlHeight(ContextHintFormPointer);
    PauseMainAnimationTimer();
    TOptionenform__InitializeOptionsWindow(Self);
    Self->MusicEnabledToggle.Selected = MusicEnabled;
    Self->Track1EnabledToggle.Selected = MusicTrackEnabledFlags[0];
    Self->Track2EnabledToggle.Selected = MusicTrackEnabledFlags[1];
    Self->Track3EnabledToggle.Selected = MusicTrackEnabledFlags[2];
    Self->Track4EnabledToggle.Selected = MusicTrackEnabledFlags[3];
    Self->Track5EnabledToggle.Selected = MusicTrackEnabledFlags[4];
    Self->Track6EnabledToggle.Selected = MusicTrackEnabledFlags[5];
    Self->Track7EnabledToggle.Selected = MusicTrackEnabledFlags[6];
    Self->Track1SelectionToggle.Selected = SelectedTrack == 0;
    Self->Track2SelectionToggle.Selected = SelectedTrack == 1;
    Self->Track3SelectionToggle.Selected = SelectedTrack == 2;
    Self->Track4SelectionToggle.Selected = SelectedTrack == 3;
    Self->Track5SelectionToggle.Selected = SelectedTrack == 4;
    Self->Track6SelectionToggle.Selected = SelectedTrack == 5;
    Self->Track7SelectionToggle.Selected = SelectedTrack == 6;
    Self->MidiVolumeSlider.Minimum = 0;
    Self->MidiVolumeSlider.Maximum = 100;
    Self->MidiVolumeSlider.Value = MidiVolumePercent;
    Self->SoundEffectsEnabledToggle.Selected = GameFeatureFlags[1];
    Self->WaveVolumeSlider.Minimum = 0;
    Self->WaveVolumeSlider.Maximum = 100;
    if (GameFeatureFlags[2] != 0)
        Self->WaveVolumeSlider.Value = WaveEffectsVolume;
    else
        Self->WaveVolumeSlider.Value = Self->WaveVolumeSlider.Minimum;
    Self->NewsAudioEnabledToggle.Selected = NewsAudioAndPauseFlags[0];
    Self->NewsVolumeSlider.Minimum = 0;
    Self->NewsVolumeSlider.Maximum = 100;
    Self->NewsVolumeSlider.Value = NewsVolume;
    Self->NewsCategory0EnabledToggle.Selected = NewsCategoryFlags01[0];
    Self->NewsCategory1EnabledToggle.Selected = NewsCategoryFlags01[1];
    Self->NewsCategory2EnabledToggle.Selected = NewsCategoryFlags23[0];
    Self->NewsCategory3EnabledToggle.Selected = NewsCategoryFlags23[1];
    Self->AutoFinanceDisplayToggle.Selected = GameFeatureFlags[4];
    Self->AuctionStartPromptToggle.Selected = GameFeatureFlags[3];
    Self->ContextHintsEnabledToggle.Selected = GameFeatureFlags[0];
    Self->AnimationsEnabledToggle.Selected = ActorProcessingOptionBytes[1];
    Self->GameSpeedSlider.Value = 100L - GameSpeedPeriod;
    Self->GameSpeedSlider.Minimum = 80;
    Self->GameSpeedSlider.Maximum = 99;
    Self->DisastersEnabledToggle.Selected = GameFeatureFlags[5];
    Self->OwnershipOverlayToggle.Selected = MapOverlayFlags[0];
    Self->RatingOverlayToggle.Selected = MapOverlayFlags[1];
    Self->NoOverlayToggle.Selected = MapOverlayFlags[0] != 0 || MapOverlayFlags[1] != 0 ? 0 : 1;
    TCanvas__Draw(0, 0, Self->BackgroundBitmap, IMAGE_CANVAS(Self->Bild));
    ENABLE(CloseButton);
    ENABLE(DoneButton);
    ENABLE(ScoresButton);
    ENABLE(CreditsButton);
    ENABLE(MusicEnabledToggle.Label);
    ENABLE(Track1EnabledToggle.Label);
    ENABLE(Track2EnabledToggle.Label);
    ENABLE(Track3EnabledToggle.Label);
    ENABLE(Track4EnabledToggle.Label);
    ENABLE(Track5EnabledToggle.Label);
    ENABLE(Track6EnabledToggle.Label);
    ENABLE(Track7EnabledToggle.Label);
    ENABLE(Track1SelectionToggle.Label);
    ENABLE(Track2SelectionToggle.Label);
    ENABLE(Track3SelectionToggle.Label);
    ENABLE(Track4SelectionToggle.Label);
    ENABLE(Track5SelectionToggle.Label);
    ENABLE(Track6SelectionToggle.Label);
    ENABLE(Track7SelectionToggle.Label);
    ENABLE(MidiVolumeSlider);
    ENABLE(SoundEffectsEnabledToggle.Label);
    ENABLE(WaveVolumeSlider);
    ENABLE(NewsAudioEnabledToggle.Label);
    ENABLE(NewsVolumeSlider);
    ENABLE(NewsCategory0EnabledToggle.Label);
    ENABLE(NewsCategory1EnabledToggle.Label);
    ENABLE(NewsCategory2EnabledToggle.Label);
    ENABLE(NewsCategory3EnabledToggle.Label);
    ENABLE(AutoFinanceDisplayToggle.Label);
    ENABLE(AuctionStartPromptToggle.Label);
    ENABLE(ContextHintsEnabledToggle.Label);
    ENABLE(AnimationsEnabledToggle.Label);
    ENABLE(GameSpeedSlider);
    ENABLE(DisastersEnabledToggle.Label);
    ENABLE(OwnershipOverlayToggle.Label);
    ENABLE(RatingOverlayToggle.Label);
    ENABLE(NoOverlayToggle.Label);
    ENABLE(HeaderLabel);
    ENABLE(MusicVolumeLabel);
    ENABLE(WaveVolumeLabel);
    ENABLE(NewsVolumeLabel);
    ENABLE(GameSpeedLabel);
    ENABLE(NewsCategoryLabel);
    ENABLE(OverlayLabel);
    ENABLE(AutomaticActionsLabel);
    TForm__Show(Self);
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
/* ADDRESS: MAIN 0x000c0ed0 */
#define READ_CAPTION(Control)                                                                                          \
    READ_LINE(OptionsFile, CaptionText);                                                                               \
    PStrStore(CaptionText, Self->Control.Text, 255)
void TOptionenform__LoadOptionsText(TOptionenform *Self)
{
    TText OptionsFile;
    uint8_t CaptionText[256], Temp[256];
    AssignText(OptionsFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_TEXT("Optionen.txt")), Temp));
    ResetText(OptionsFile);
    READ_CAPTION(HeaderLabel);
    READ_CAPTION(MusicEnabledToggle.Label);
    READ_CAPTION(MusicVolumeLabel);
    READ_CAPTION(SoundEffectsEnabledToggle.Label);
    READ_CAPTION(WaveVolumeLabel);
    READ_CAPTION(NewsAudioEnabledToggle.Label);
    READ_CAPTION(NewsVolumeLabel);
    READ_CAPTION(GameSpeedLabel);
    READ_CAPTION(NewsCategoryLabel);
    READ_CAPTION(NewsCategory0EnabledToggle.Label);
    READ_CAPTION(NewsCategory1EnabledToggle.Label);
    READ_CAPTION(NewsCategory2EnabledToggle.Label);
    READ_CAPTION(NewsCategory3EnabledToggle.Label);
    READ_CAPTION(OverlayLabel);
    READ_CAPTION(OwnershipOverlayToggle.Label);
    READ_CAPTION(RatingOverlayToggle.Label);
    READ_CAPTION(NoOverlayToggle.Label);
    READ_CAPTION(AutomaticActionsLabel);
    READ_CAPTION(AutoFinanceDisplayToggle.Label);
    READ_CAPTION(AuctionStartPromptToggle.Label);
    READ_CAPTION(ContextHintsEnabledToggle.Label);
    READ_CAPTION(AnimationsEnabledToggle.Label);
    READ_CAPTION(DisastersEnabledToggle.Label);
    READ_CAPTION(DoneButton);
    READ_CAPTION(ScoresButton);
    READ_CAPTION(CreditsButton);
#ifdef HD
    /* Free-data Optionen.txt appends exactly 7 non-empty track names after line 26;
       retail German Optionen.txt has leftover dev text after a blank line 27. */
    {
        uint8_t TrackNames[7][256];
        int TrackIndex, CharIndex;
        int ValidTracks = 1;
        for (TrackIndex = 0; TrackIndex < 7; TrackIndex++) {
            if (Eof(OptionsFile) != 0) {
                ValidTracks = 0;
            } else {
                int HasVisible = 0;
                READ_LINE(OptionsFile, TrackNames[TrackIndex]);
                for (CharIndex = 1; CharIndex <= TrackNames[TrackIndex][0]; CharIndex++)
                    if (TrackNames[TrackIndex][CharIndex] > ' ')
                        HasVisible = 1;
                if (!HasVisible)
                    ValidTracks = 0;
            }
        }
        while (ValidTracks && Eof(OptionsFile) == 0) {
            READ_LINE(OptionsFile, CaptionText);
            for (CharIndex = 1; CharIndex <= CaptionText[0]; CharIndex++)
                if (CaptionText[CharIndex] > ' ')
                    ValidTracks = 0;
        }
        if (ValidTracks) {
            PStrStore(TrackNames[0], Self->Track1EnabledToggle.Label.Text, 255);
            PStrStore(TrackNames[1], Self->Track2EnabledToggle.Label.Text, 255);
            PStrStore(TrackNames[2], Self->Track3EnabledToggle.Label.Text, 255);
            PStrStore(TrackNames[3], Self->Track4EnabledToggle.Label.Text, 255);
            PStrStore(TrackNames[4], Self->Track5EnabledToggle.Label.Text, 255);
            PStrStore(TrackNames[5], Self->Track6EnabledToggle.Label.Text, 255);
            PStrStore(TrackNames[6], Self->Track7EnabledToggle.Label.Text, 255);
        }
    }
#endif
    CloseText(OptionsFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c14f1 */
#define NO_CAPTION CODE_TEXT("")
void TOptionenform__InitializeOptionsWindow(TOptionenform *Self)
{
    uint8_t Temp[256];
    CREATE_BITMAP(Self->BackgroundBitmap);
    CREATE_BITMAP(Self->ToggleBitmap);
    CREATE_BITMAP(Self->ToggleSelectedBitmap);
    CREATE_BITMAP(Self->SelectionBitmap);
    CREATE_BITMAP(Self->SelectedSelectionBitmap);
    CREATE_BITMAP(Self->ButtonBitmap);
    CREATE_BITMAP(Self->ButtonPressedBitmap);
    CREATE_BITMAP(Self->SmallButtonBitmap);
    CREATE_BITMAP(Self->SmallButtonPressedBitmap);
    CREATE_BITMAP(Self->SliderDecreaseBitmap);
    CREATE_BITMAP(Self->SliderDecreasePressedBitmap);
    CREATE_BITMAP(Self->SliderIncreaseBitmap);
    CREATE_BITMAP(Self->SliderIncreasePressedBitmap);
    CREATE_BITMAP(Self->SliderThumbBitmap);
    CREATE_BITMAP(Self->SliderTrackBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optionen.bmp"), Self->BackgroundBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optch.bmp"), Self->ToggleBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optchpr.bmp"), Self->ToggleSelectedBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optra.bmp"), Self->SelectionBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optrapr.bmp"), Self->SelectedSelectionBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optkn.bmp"), Self->ButtonBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optknpr.bmp"), Self->ButtonPressedBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("opttop.bmp"), Self->SmallButtonBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("opttoppr.bmp"), Self->SmallButtonPressedBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optli.bmp"), Self->SliderDecreaseBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optlipr.bmp"), Self->SliderDecreasePressedBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optre.bmp"), Self->SliderIncreaseBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optrepr.bmp"), Self->SliderIncreasePressedBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optscrol.bmp"), Self->SliderThumbBitmap);
    LOAD_BITMAP(Temp, CODE_TEXT("optpanel.bmp"), Self->SliderTrackBitmap);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TOptionsCloseButton_VMT), &Self->CloseButton);
    TBitmapButton__Initialize(&Self->ButtonBitmap, &Self->ButtonPressedBitmap, NO_CAPTION, 9, 179, 344, 150, 22,
                              VMT_OFFSET(TOptionsDoneButton_VMT), &Self->DoneButton);
    TBitmapButton__Initialize(&Self->SmallButtonBitmap, &Self->SmallButtonPressedBitmap, NO_CAPTION, 9, 179, 318, 70,
                              22, VMT_OFFSET(TOptionsScoresButton_VMT), &Self->ScoresButton);
    TBitmapButton__Initialize(&Self->SmallButtonBitmap, &Self->SmallButtonPressedBitmap, NO_CAPTION, 9, 259, 318, 70,
                              22, VMT_OFFSET(TOptionsCreditsButton_VMT), &Self->CreditsButton);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 12, 24, 122, 16,
                              VMT_OFFSET(TOptionsMusicEnabledToggle_VMT), &Self->MusicEnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Anotrian"), 0, 9, 12, 44,
                              122, 16, VMT_OFFSET(TOptionsTrack1EnabledToggle_VMT),
                              &Self->Track1EnabledToggle); /* Anotrian */
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Dub'o'What?"), 0, 9, 12, 62,
                              122, 16, VMT_OFFSET(TOptionsTrack2EnabledToggle_VMT),
                              &Self->Track2EnabledToggle); /* Dub'o'What? */
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Floatin'"), 0, 9, 12, 80,
                              122, 16, VMT_OFFSET(TOptionsTrack3EnabledToggle_VMT),
                              &Self->Track3EnabledToggle); /* Floatin' */
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Samba do..."), 0, 9, 12, 98,
                              122, 16, VMT_OFFSET(TOptionsTrack4EnabledToggle_VMT),
                              &Self->Track4EnabledToggle); /* Samba do... */
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Ukanchi"), 0, 9, 12, 116,
                              122, 16, VMT_OFFSET(TOptionsTrack5EnabledToggle_VMT),
                              &Self->Track5EnabledToggle); /* Ukanchi */
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Cuban Memories"), 0, 9, 12,
                              134, 122, 16, VMT_OFFSET(TOptionsTrack6EnabledToggle_VMT),
                              &Self->Track6EnabledToggle); /* Cuban Memories */
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, CODE_TEXT("Holiday Island"), 0, 9, 12,
                              152, 122, 16, VMT_OFFSET(TOptionsTrack7EnabledToggle_VMT),
                              &Self->Track7EnabledToggle); /* Holiday Island */
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 44, 16, 16,
                              VMT_OFFSET(TOptionsTrack1Selection_VMT), &Self->Track1SelectionToggle);
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 62, 16, 16,
                              VMT_OFFSET(TOptionsTrack2Selection_VMT), &Self->Track2SelectionToggle);
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 80, 16, 16,
                              VMT_OFFSET(TOptionsTrack3Selection_VMT), &Self->Track3SelectionToggle);
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 98, 16, 16,
                              VMT_OFFSET(TOptionsTrack4Selection_VMT), &Self->Track4SelectionToggle);
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 116, 16,
                              16, VMT_OFFSET(TOptionsTrack5Selection_VMT), &Self->Track5SelectionToggle);
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 134, 16,
                              16, VMT_OFFSET(TOptionsTrack6Selection_VMT), &Self->Track6SelectionToggle);
    TBitmapToggle__Initialize(&Self->SelectionBitmap, &Self->SelectedSelectionBitmap, NO_CAPTION, 0, 9, 146, 152, 16,
                              16, VMT_OFFSET(TOptionsTrack7Selection_VMT), &Self->Track7SelectionToggle);
    TBitmapSlider__Initialize(&Self->SliderDecreaseBitmap, &Self->SliderIncreaseBitmap,
                              &Self->SliderDecreasePressedBitmap, &Self->SliderIncreasePressedBitmap,
                              &Self->SliderThumbBitmap, &Self->SliderTrackBitmap, 12, 190, 151, 16,
                              VMT_OFFSET(TOptionsMidiVolumeSlider_VMT), &Self->MidiVolumeSlider);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 12, 215, 122, 16,
                              VMT_OFFSET(TOptionsSoundEffectsEnabled_VMT), &Self->SoundEffectsEnabledToggle);
    TBitmapSlider__Initialize(&Self->SliderDecreaseBitmap, &Self->SliderIncreaseBitmap,
                              &Self->SliderDecreasePressedBitmap, &Self->SliderIncreasePressedBitmap,
                              &Self->SliderThumbBitmap, &Self->SliderTrackBitmap, 12, 251, 151, 16,
                              VMT_OFFSET(TOptionsWaveVolumeSlider_VMT), &Self->WaveVolumeSlider);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 12, 275, 122, 16,
                              VMT_OFFSET(TOptionsNewsAudioEnabled_VMT), &Self->NewsAudioEnabledToggle);
    TBitmapSlider__Initialize(&Self->SliderDecreaseBitmap, &Self->SliderIncreaseBitmap,
                              &Self->SliderDecreasePressedBitmap, &Self->SliderIncreasePressedBitmap,
                              &Self->SliderThumbBitmap, &Self->SliderTrackBitmap, 12, 311, 151, 16,
                              VMT_OFFSET(TOptionsNewsVolumeSlider_VMT), &Self->NewsVolumeSlider);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 42, 122, 16,
                              VMT_OFFSET(TOptionsNewsCategory0_VMT), &Self->NewsCategory0EnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 60, 122, 16,
                              VMT_OFFSET(TOptionsNewsCategory1_VMT), &Self->NewsCategory1EnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 78, 122, 16,
                              VMT_OFFSET(TOptionsNewsCategory2_VMT), &Self->NewsCategory2EnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 96, 122, 16,
                              VMT_OFFSET(TOptionsNewsCategory3_VMT), &Self->NewsCategory3EnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 217, 122, 16,
                              VMT_OFFSET(TOptionsAutoFinanceDisplay_VMT), &Self->AutoFinanceDisplayToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 235, 122, 16,
                              VMT_OFFSET(TOptionsAuctionStartPrompt_VMT), &Self->AuctionStartPromptToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 253, 122, 16,
                              VMT_OFFSET(TOptionsContextHintsEnabled_VMT), &Self->ContextHintsEnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 271, 122, 16,
                              VMT_OFFSET(TOptionsAnimationsEnabled_VMT), &Self->AnimationsEnabledToggle);
    TBitmapSlider__Initialize(&Self->SliderDecreaseBitmap, &Self->SliderIncreaseBitmap,
                              &Self->SliderDecreasePressedBitmap, &Self->SliderIncreasePressedBitmap,
                              &Self->SliderThumbBitmap, &Self->SliderTrackBitmap, 12, 353, 151, 16,
                              VMT_OFFSET(TOptionsGameSpeedSlider_VMT), &Self->GameSpeedSlider);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 295, 122, 16,
                              VMT_OFFSET(TOptionsDisastersEnabled_VMT), &Self->DisastersEnabledToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 139, 122, 16,
                              VMT_OFFSET(TOptionsOwnershipOverlay_VMT), &Self->OwnershipOverlayToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 157, 122, 16,
                              VMT_OFFSET(TOptionsRatingOverlayToggle_VMT), &Self->RatingOverlayToggle);
    TBitmapToggle__Initialize(&Self->ToggleBitmap, &Self->ToggleSelectedBitmap, NO_CAPTION, 0, 9, 179, 175, 122, 16,
                              VMT_OFFSET(TOptionsNoOverlayToggle_VMT), &Self->NoOverlayToggle);
    TTextLabel__Initialize(NO_CAPTION, 1, 1, 16, 0, 326, 16, VMT_OFFSET(TNativeTextLabel_VMT), &Self->HeaderLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 24, 172, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Self->MusicVolumeLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 24, 233, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Self->WaveVolumeLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 24, 293, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Self->NewsVolumeLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 24, 335, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT), &Self->GameSpeedLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 179, 23, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Self->NewsCategoryLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 179, 120, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT), &Self->OverlayLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 179, 198, 150, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Self->AutomaticActionsLabel);
    TControl__SetHeight(377, Self);
    TControl__SetWidth(342, Self);
    TControl__SetHeight(377, Self->Bild);
    TControl__SetWidth(342, Self->Bild);
    TControl__SetTop(0, Self->Bild);
    TControl__SetLeft(0, Self->Bild);
#ifdef HD
    TControl__SetTop((DisplayHeight - Self->Form.Height) / 2, Self);
#else
    TControl__SetTop(0, Self);
#endif
    TControl__SetLeft((DisplayWidth - Self->Form.Width) / 2, Self);
    FIT_PANEL(Self, Self->Bild)
    TOptionenform__LoadOptionsText(Self);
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

#define OPTIONEN_BILD(Self) ((Self)->Bild)
/* Button.HandleMouseUp, VMT slot 0x20, on the button Self->Field */
#define BUTTON_UP(Self, Field)                                                                                         \
    VMT_METHOD(TPointerMethod, (Self)->Field.Control, VMT_MOUSE_UP)(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)
#define SLIDER_UP(Self, Field) HandleSliderMouseUp(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)

#define SLIDER_MOVE(Self, Field) HandleSliderMouseMove(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)

#define BUTTON_DOWN(Self, Field)                                                                                       \
    VMT_METHOD(TPointerMethod, (Self)->Field.Control, VMT_MOUSE_DOWN)(X, Y, OPTIONEN_BILD(Self), &(Self)->Field)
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
    else if (X >= 16 && X <= Self->Form.Width && Y >= 0 && Y < 16) {
        Self->Drag.Active = 1;
        GetCursorPos(&Self->Drag.Origin);
        Self->Drag.Origin.X = (Self->Drag.Origin.X - Self->Form.Left);
        Self->Drag.Origin.Y = (Self->Drag.Origin.Y - Self->Form.Top);
        if (Self->Drag.Latched == 0) {
            Self->Drag.SavedHeight = Self->Form.Height;
            TControl__SetHeight(COLLAPSED_HEIGHT, Self);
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
        GetCursorPos(&Self->Drag.Current);
        TControl__SetLeft(
            MinInt32(DisplayWidth - Self->Form.Width, MaxInt32(0, Self->Drag.Current.X - Self->Drag.Origin.X)), Self);
        TControl__SetTop(
            MinInt32(DisplayHeight - Self->Form.Height, MaxInt32(0, Self->Drag.Current.Y - Self->Drag.Origin.Y)), Self);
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
/* ADDRESS: MAIN 0x000c2c72 */
#define PRESS(Button) VMT_METHOD(TPlainMethod, Self->Button.Control, VMT_ACTIVATE)(&Self->Button)
#define TOGGLE_OPTION(Toggle) ToggleBitmapSelection(OPTIONEN_BILD(Self), &Self->Toggle)
#define SELECT_OPTION(Toggle) SelectBitmapToggle(OPTIONEN_BILD(Self), &Self->Toggle)
#define SET_SLIDER(Slider, NewValue)                                                                                   \
    Self->Slider.Value = NewValue;                                                                                     \
    PRESS(Slider);                                                                                                     \
    VMT_METHOD(TDrawMethod, Self->Slider.Control, VMT_DRAW)(OPTIONEN_BILD(Self), &Self->Slider)
#define LOWER(Slider) SET_SLIDER(Slider, MaxInt32(Self->Slider.Value - 1, Self->Slider.Minimum))
#define RAISE(Slider) SET_SLIDER(Slider, MinInt32(Self->Slider.Value + 1, Self->Slider.Maximum))
/* IF CHAIN */
void TOptionenform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TOptionenform *Self)
{
    if (Shift == 0 || Shift == SHIFT_KEY) {
        switch (*Key) {
            case VK_ESCAPE:
            case VK_RETURN:
                PRESS(CloseButton);
                break;
            case VK_SPACE:
                PRESS(CreditsButton);
                break;
            case 'T':
                PRESS(ScoresButton);
                break;
            case 'M':
                TOGGLE_OPTION(MusicEnabledToggle);
                break;
            case '1':
                TOGGLE_OPTION(Track1EnabledToggle);
                break;
            case '2':
                TOGGLE_OPTION(Track2EnabledToggle);
                break;
            case '3':
                TOGGLE_OPTION(Track3EnabledToggle);
                break;
            case '4':
                TOGGLE_OPTION(Track4EnabledToggle);
                break;
            case '5':
                TOGGLE_OPTION(Track5EnabledToggle);
                break;
            case '6':
                TOGGLE_OPTION(Track6EnabledToggle);
                break;
            case '7':
                TOGGLE_OPTION(Track7EnabledToggle);
                break;
            case VK_NUMPAD1:
                SELECT_OPTION(Track1SelectionToggle);
                break;
            case VK_NUMPAD2:
                SELECT_OPTION(Track2SelectionToggle);
                break;
            case VK_NUMPAD3:
                SELECT_OPTION(Track3SelectionToggle);
                break;
            case VK_NUMPAD4:
                SELECT_OPTION(Track4SelectionToggle);
                break;
            case VK_NUMPAD5:
                SELECT_OPTION(Track5SelectionToggle);
                break;
            case VK_NUMPAD6:
                SELECT_OPTION(Track6SelectionToggle);
                break;
            case VK_NUMPAD7:
                SELECT_OPTION(Track7SelectionToggle);
                break;
            case VK_LEFT:
                LOWER(MidiVolumeSlider);
                break;
            case VK_RIGHT:
                RAISE(MidiVolumeSlider);
                break;
            case 'G':
                TOGGLE_OPTION(SoundEffectsEnabledToggle);
                break;
            case 'S':
                TOGGLE_OPTION(NewsAudioEnabledToggle);
                break;
            case VK_F1:
                TOGGLE_OPTION(NewsCategory0EnabledToggle);
                break;
            case VK_F2:
                TOGGLE_OPTION(NewsCategory1EnabledToggle);
                break;
            case VK_F3:
                TOGGLE_OPTION(NewsCategory2EnabledToggle);
                break;
            case VK_F4:
                TOGGLE_OPTION(NewsCategory3EnabledToggle);
                break;
            case VK_F5:
                SELECT_OPTION(OwnershipOverlayToggle);
                break;
            case VK_F6:
                SELECT_OPTION(RatingOverlayToggle);
                break;
            case VK_F7:
                SELECT_OPTION(NoOverlayToggle);
                break;
            case VK_F9:
                TOGGLE_OPTION(AutoFinanceDisplayToggle);
                break;
            case VK_F10:
                TOGGLE_OPTION(AuctionStartPromptToggle);
                break;
            case VK_F11:
                TOGGLE_OPTION(ContextHintsEnabledToggle);
                break;
            case VK_F12:
                TOGGLE_OPTION(AnimationsEnabledToggle);
                break;
            case VK_MINUS:
            case VK_SUBTRACT:
                LOWER(GameSpeedSlider);
                break;
            case VK_PLUS:
            case VK_ADD:
                RAISE(GameSpeedSlider);
                break;
            case 'K':
                TOGGLE_OPTION(DisastersEnabledToggle);
                break;
        }
    } else if (Shift == CTRL_KEY) {
        switch (*Key) {
            case VK_LEFT:
                LOWER(WaveVolumeSlider);
                break;
            case VK_RIGHT:
                RAISE(WaveVolumeSlider);
                break;
        }
    } else if (Shift == ALT_KEY) {
        switch (*Key) {
            case VK_LEFT:
                LOWER(NewsVolumeSlider);
                break;
            case VK_RIGHT:
                RAISE(NewsVolumeSlider);
                break;
            case VK_F4:
                *Key = 255;
                PRESS(CloseButton);
                break;
        }
    }
    TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000c33cb */
void TOptionenform__FormClose(TObject Sender, uint8_t *Action, void *Self)
{
    *Action = 2;
} /* caFree */
#endif
