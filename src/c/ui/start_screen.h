/* start_screen.h: routines of START.PAS the C calls. */
#ifndef START_SCREEN_H
#define START_SCREEN_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* START.TStartform: the controls are the DATEN callback objects, laid out as their UIBASE parents. */
typedef struct TStartform {
    TFormFields Form;
    void *Bild; /* TImage */
    void *SliderDecreaseBitmap, *SliderIncreaseBitmap, *SliderDecreasePressedBitmap, *SliderIncreasePressedBitmap;
    void *SliderThumbBitmap, *SliderTrackBitmap, *ButtonBitmap, *ButtonPressedBitmap;
    void *ModeToggleBitmap, *ModeToggleSelectedBitmap;
#ifdef ENGLISH
    void *ScenarioToggleBitmap, *ScenarioToggleSelectedBitmap;
#endif
    void *ToggleBitmaps[8];         /* yellow, orange, red, purple, pink, cyan, blue, green */
    void *ToggleSelectedBitmaps[8]; /* same order */
    TBitmapSlider TerrainPresetRowSlider, TerrainPresetColumnSlider, OpponentCountSlider, RiverCountSlider;
    TBitmapButton StartGameButton, ScenarioModeButton, LoadGameButton, ExitButton;
    TTextLabel FullWidthLabel, CreditHeaderLabel, FirstCreditNameLabel, SecondCreditNameLabel;
    TTextLabel ThirdCreditNameLabel, SecondaryWideLabel, OpponentCountRowMiddleLabel, OpponentCountLabel;
    TTextLabel TerrainPresetRowLeftLabel, TerrainPresetRowCenterLabel, TerrainPresetRowRightLabel;
    TTextLabel TerrainPresetColumnLeftLabel, TerrainPresetColumnCenterLabel, TerrainPresetColumnRightLabel;
    TTextLabel RiverCountLeftLabel, RiverCountCenterLabel, RiverCountRightLabel, TerrainGeneratorModeLabel;
    TTextLabel ColorRowLeftLabel, PlayerNameLabel, EconomyLevelCaptionLabel, EconomyLevelCenterLabel;
    TTextLabel EconomyLevelRightLabel;
    TExtendedBitmapToggle Mode0Toggle, Mode2Toggle, Mode1Toggle;
    TBitmapToggle ColorToggles[8]; /* yellow, orange, red, purple, pink, cyan, blue, green */
    TTextLabel ScenarioDescriptionLabel;
#ifdef ENGLISH
    TExtendedBitmapToggle ScenarioToggles[12]; /* Scenario1 .. Scenario6, Scenario8 .. Scenario13 */
#else
    TExtendedBitmapToggle ScenarioToggles[6]; /* Scenario1 .. Scenario6 */
#endif
    TBitmapButton AuxiliaryButton;
    void *BackgroundBitmap; /* TBitmap */
    TTextInput PlayerNameInput;
    TBitmapSlider EconomyLevelSlider;
} TStartform;

extern void NEAR SelectStartColor(uint8_t SelectedColor);
/* REF ARGS */ extern void InitializeStartWindow(TStartform *Window);
extern void ShowStartWindow(TStartform *Window);
extern void ReleaseStartWindowBitmaps(TStartform *Window);
extern uint8_t FAR CDECL TStartform_VMT[]; /* class reference: far pointer to the VMT */

extern uint8_t NEAR TStartEconomyLevelSlider_VMT[], NEAR TStartRiverCountSlider_VMT[],
    NEAR TStartTerrainPresetColumn_VMT[], NEAR TStartTerrainPresetRow_VMT[], NEAR TStartOpponentCountSlider_VMT[],
    NEAR TStartGameButton_VMT[], NEAR TStartScenarioModeButton_VMT[], NEAR TStartLoadButton_VMT[],
    NEAR TStartExitButton_VMT[], NEAR TStartMode0Toggle_VMT[], NEAR TStartMode2Toggle_VMT[],
    NEAR TStartMode1Toggle_VMT[], NEAR TStartTextInput_VMT[], NEAR TStartYellowToggle_VMT[],
    NEAR TStartOrangeToggle_VMT[], NEAR TStartRedToggle_VMT[], NEAR TStartPurpleToggle_VMT[],
    NEAR TStartPinkToggle_VMT[], NEAR TStartCyanToggle_VMT[], NEAR TStartBlueToggle_VMT[], NEAR TStartGreenToggle_VMT[],
    NEAR TStartScenario1Toggle_VMT[], NEAR TStartScenario2Toggle_VMT[], NEAR TStartScenario3Toggle_VMT[],
    NEAR TStartScenario4Toggle_VMT[], NEAR TStartScenario5Toggle_VMT[], NEAR TStartScenario6Toggle_VMT[],
    NEAR TStartAuxiliaryButton_VMT[]; /* DATEN.TNative..., some shortened */
#ifdef ENGLISH
extern uint8_t NEAR TStartScenario8Toggle_VMT[], NEAR TStartScenario9Toggle_VMT[], NEAR TStartScenario10Toggle_VMT[],
    NEAR TStartScenario11Toggle_VMT[], NEAR TStartScenario12Toggle_VMT[], NEAR TStartScenario13Toggle_VMT[];
#endif
#endif
