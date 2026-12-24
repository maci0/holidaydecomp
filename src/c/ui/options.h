/* options.h: routines of OPTIONEN.PAS the C calls. */
#ifndef OPTIONS_H
#define OPTIONS_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* OPTIONEN.TOptionenform. */
typedef struct TOptionenform {
    TFormFields Form;
    void *Bild; /* TImage */
    struct {
        uint8_t Active;
        int OriginX, OriginY, CurrentX, CurrentY, SavedHeight;
        uint8_t Latched;
    } Drag;
    void *BackgroundBitmap, *ToggleBitmap, *ToggleSelectedBitmap, *SelectionBitmap, *SelectedSelectionBitmap,
        *SmallButtonBitmap, *SmallButtonPressedBitmap, *ButtonBitmap, *ButtonPressedBitmap, *SliderDecreaseBitmap,
        *SliderDecreasePressedBitmap, *SliderIncreaseBitmap, *SliderIncreasePressedBitmap, *SliderThumbBitmap,
        *SliderTrackBitmap;      /* TBitmap */
    TBitmapButton CloseButton;   /* TOptionsCloseButton */
    TBitmapButton DoneButton;    /* TOptionsDoneButton */
    TBitmapButton ScoresButton;  /* TOptionsScoresButton */
    TBitmapButton CreditsButton; /* TOptionsCreditsButton */
    TBitmapToggle MusicEnabledToggle;
    TBitmapToggle Track1EnabledToggle;
    TBitmapToggle Track2EnabledToggle;
    TBitmapToggle Track3EnabledToggle;
    TBitmapToggle Track4EnabledToggle;
    TBitmapToggle Track5EnabledToggle;
    TBitmapToggle Track6EnabledToggle;
    TBitmapToggle Track7EnabledToggle;
    TBitmapToggle Track1SelectionToggle;
    TBitmapToggle Track2SelectionToggle;
    TBitmapToggle Track3SelectionToggle;
    TBitmapToggle Track4SelectionToggle;
    TBitmapToggle Track5SelectionToggle;
    TBitmapToggle Track6SelectionToggle;
    TBitmapToggle Track7SelectionToggle;
    TBitmapSlider MidiVolumeSlider;
    TBitmapToggle SoundEffectsEnabledToggle;
    TBitmapSlider WaveVolumeSlider;
    TBitmapToggle NewsAudioEnabledToggle;
    TBitmapSlider NewsVolumeSlider;
    TBitmapToggle NewsCategory0EnabledToggle;
    TBitmapToggle NewsCategory1EnabledToggle;
    TBitmapToggle NewsCategory2EnabledToggle;
    TBitmapToggle NewsCategory3EnabledToggle;
    TBitmapToggle AutoFinanceDisplayToggle;
    TBitmapToggle AuctionStartPromptToggle;
    TBitmapToggle ContextHintsEnabledToggle;
    TBitmapToggle AnimationsEnabledToggle;
    TBitmapSlider GameSpeedSlider;
    TBitmapToggle DisastersEnabledToggle;
    TTextLabel HeaderLabel;
    TTextLabel MusicVolumeLabel;
    TTextLabel WaveVolumeLabel;
    TTextLabel NewsVolumeLabel;
    TTextLabel GameSpeedLabel;
    TTextLabel NewsCategoryLabel;
    TTextLabel OverlayLabel;
    TTextLabel AutomaticActionsLabel;
    TBitmapToggle OwnershipOverlayToggle;
    TBitmapToggle RatingOverlayToggle;
    TBitmapToggle NoOverlayToggle;
} TOptionenform;

extern void NEAR SelectMusicTrack(uint16_t TrackNumber, uint8_t *Selected);
extern void ReleaseOptionsBitmaps(void *Window);
extern void TOptionenform__CloseOptionsWindow(void *Self);
extern void TOptionenform__InitializeOptionsWindow(TOptionenform *Self);
extern void TOptionenform__ShowOptionsWindow(TOptionenform *Self);
extern uint8_t FAR CDECL TOptionenform_VMT[]; /* class reference: far pointer to the VMT */
extern void NEAR UpdateMusicTrackEnabled(uint16_t TrackNumber, uint8_t *Enabled);

extern void TOptionenform__LoadOptionsText(TOptionenform *Self);
extern uint8_t NEAR TOptionsCloseButton_VMT[], NEAR TOptionsDoneButton_VMT[], NEAR TOptionsScoresButton_VMT[],
    NEAR TOptionsCreditsButton_VMT[], NEAR TOptionsMusicEnabledToggle_VMT[], NEAR TOptionsTrack1EnabledToggle_VMT[],
    NEAR TOptionsTrack2EnabledToggle_VMT[], NEAR TOptionsTrack3EnabledToggle_VMT[],
    NEAR TOptionsTrack4EnabledToggle_VMT[], NEAR TOptionsTrack5EnabledToggle_VMT[],
    NEAR TOptionsTrack6EnabledToggle_VMT[], NEAR TOptionsTrack7EnabledToggle_VMT[], NEAR TOptionsTrack1Selection_VMT[],
    NEAR TOptionsTrack2Selection_VMT[], NEAR TOptionsTrack3Selection_VMT[], NEAR TOptionsTrack4Selection_VMT[],
    NEAR TOptionsTrack5Selection_VMT[], NEAR TOptionsTrack6Selection_VMT[], NEAR TOptionsTrack7Selection_VMT[],
    NEAR TOptionsMidiVolumeSlider_VMT[], NEAR TOptionsSoundEffectsEnabled_VMT[], NEAR TOptionsWaveVolumeSlider_VMT[],
    NEAR TOptionsNewsAudioEnabled_VMT[], NEAR TOptionsNewsVolumeSlider_VMT[], NEAR TOptionsNewsCategory0_VMT[],
    NEAR TOptionsNewsCategory1_VMT[], NEAR TOptionsNewsCategory2_VMT[], NEAR TOptionsNewsCategory3_VMT[],
    NEAR TOptionsAutoFinanceDisplay_VMT[], NEAR TOptionsAuctionStartPrompt_VMT[],
    NEAR TOptionsContextHintsEnabled_VMT[], NEAR TOptionsAnimationsEnabled_VMT[], NEAR TOptionsGameSpeedSlider_VMT[],
    NEAR TOptionsDisastersEnabled_VMT[], NEAR TOptionsOwnershipOverlay_VMT[], NEAR TOptionsRatingOverlayToggle_VMT[],
    NEAR TOptionsNoOverlayToggle_VMT[]; /* DATEN.TNative..., some shortened */
#endif
