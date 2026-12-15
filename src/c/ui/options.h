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
    uint8_t TextLabels[2168]; /* HeaderLabel .. AutomaticActionsLabel: eight TTextLabel */
    TBitmapToggle OwnershipOverlayToggle;
    TBitmapToggle RatingOverlayToggle;
    TBitmapToggle NoOverlayToggle;
} TOptionenform;

extern void NEAR SelectMusicTrack(uint16_t TrackNumber, uint8_t *Selected);
extern void ReleaseOptionsBitmaps(void *Window);
extern void TOptionenform__CloseOptionsWindow(void *Self);
extern void NEAR UpdateMusicTrackEnabled(uint16_t TrackNumber, uint8_t *Enabled);

#endif
