/* START.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "ui/map_loader.h"
#include "render/bitmap_controls.h"
#include "ui/start_screen.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b014d */
void TStartTerrainPresetRowSlider__Activate(TBitmapSlider *Self)
{
    *(uint16_t *)TerrainPresetRowBytes = LOW_WORD(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b015e */
void TStartTerrainPresetColumnSlider__Activate(TBitmapSlider *Self)
{
    *(uint16_t *)TerrainPresetColumnBytes = LOW_WORD(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b016f */
/* FRAME 256 */
void TStartOpponentCountSlider__Activate(TBitmapSlider *Self)
{
    uint8_t Temp[256];
    ActorCountBytes[0] = LOW_BYTE(Self->Value);
    ActorCountBytes[1] = ActorCountBytes[0] + 1;
    VMT_METHOD(TRestoreMethod, StartFormPtr->OpponentCountLabel.Control, 0x18)(
        *(TObject *)&StartFormPtr->Bild, &StartFormPtr->BackgroundBitmap,
        &StartFormPtr->OpponentCountLabel); /* OpponentCountLabel.RestoreBackground(Bild, BackgroundBitmap) */
    IntToStr(Temp, (int32_t)ActorCountBytes[0]);
    PStrStore(Temp, StartFormPtr->OpponentCountLabel.Text, 0xFF); /* OpponentCountLabel.Text */
    VMT_METHOD(TDrawMethod, StartFormPtr->OpponentCountLabel.Control, 0x14)(*(TObject *)&StartFormPtr->Bild,
                                                                            &StartFormPtr->OpponentCountLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b01f8 */
void TStartRiverCountSlider__Activate(TBitmapSlider *Self)
{
    *(uint16_t *)GeneratedRiverCountBytes = LOW_WORD(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0209 */
void TStartEconomyLevelSlider__Activate(TBitmapSlider *Self)
{
    *(uint16_t *)EconomyDifficultyBytes = LOW_WORD(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b02b0 */
void TStartAuxiliaryButton__Activate(void *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0c7d */
void TStartLoadButton__Activate(void *Self)
{
    TControl__SetEnabled(0, StartFormPtr);
    LoadGameFormPtr = TForm__Create(ApplicationObject, NEW_INSTANCE, TLadenForm_VMT);
    TLadenForm__InitializeMapLoader(LoadGameFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0cbb */
void TStartExitButton__Activate(void *Self)
{
    TForm__Hide(StartFormPtr);
    ReleaseGameResources();
    TApplication__Terminate(Application);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0cdd */
void TStartMode0Toggle__Activate(void *Self)
{
    TerrainGeneratorMode = 0;
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->Mode1Toggle.Toggle);
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->Mode2Toggle.Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0d23 */
void TStartMode1Toggle__Activate(void *Self)
{
    TerrainGeneratorMode = 1;
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->Mode0Toggle.Toggle);
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->Mode2Toggle.Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0d6a */
void TStartMode2Toggle__Activate(void *Self)
{
    TerrainGeneratorMode = 2;
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->Mode1Toggle.Toggle);
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->Mode0Toggle.Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0db1 */
/* FRAME 2 */
void NEAR SelectStartColor(uint8_t SelectedColor)
{
    uint8_t OwnerIndex;
    for (OwnerIndex = 2;; OwnerIndex++) {
        if (OwnerPaletteIndices[OwnerIndex] == SelectedColor) {
            _DL = PlayerColorOrder[0];
            OwnerPaletteIndices[OwnerIndex] = _DL;
            PlayerColorOrder[0] = SelectedColor;
        }
        if (OwnerIndex == 8)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0ded */
/* ColorToggles[Color].ClearSelection(Bild) */
#define START_TOGGLE_CLEAR(Color)                                                                                      \
    TBitmapToggle__ClearSelection(*(TObject *)&StartFormPtr->Bild, &StartFormPtr->ColorToggles[Color])
void TStartYellowToggle__Activate(void *Self)
{
    SelectStartColor(1);
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0ec4 */
void TStartOrangeToggle__Activate(void *Self)
{
    SelectStartColor(2);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b0f9b */
void TStartRedToggle__Activate(void *Self)
{
    SelectStartColor(3);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1072 */
void TStartPurpleToggle__Activate(void *Self)
{
    SelectStartColor(4);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1149 */
void TStartPinkToggle__Activate(void *Self)
{
    SelectStartColor(5);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1220 */
void TStartCyanToggle__Activate(void *Self)
{
    SelectStartColor(6);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b12f7 */
void TStartBlueToggle__Activate(void *Self)
{
    SelectStartColor(7);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(7); /* GreenToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b13ce */
void TStartGreenToggle__Activate(void *Self)
{
    SelectStartColor(8);
    START_TOGGLE_CLEAR(0); /* YellowToggle */
    START_TOGGLE_CLEAR(1); /* OrangeToggle */
    START_TOGGLE_CLEAR(2); /* RedToggle */
    START_TOGGLE_CLEAR(3); /* PurpleToggle */
    START_TOGGLE_CLEAR(4); /* PinkToggle */
    START_TOGGLE_CLEAR(5); /* CyanToggle */
    START_TOGGLE_CLEAR(6); /* BlueToggle */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b14a5 */
/* FRAME 4 */
void TStartScenario1Toggle__Activate(void *Self)
{
    struct {
        TStartform *Form;
    } L; /* with PStartModeControlsView(MAP.StartFormPtr)^ */
    ScenarioIndex = 1;
    L.Form = StartFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[1].Toggle); /* Scenario2Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[2].Toggle); /* Scenario3Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[3].Toggle); /* Scenario4Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[4].Toggle); /* Scenario5Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[5].Toggle); /* Scenario6Toggle.ClearSelection(StartImage) */
    PStrStore(StartScenarioDescriptions[0], L.Form->ScenarioDescriptionLabel.Text,
              0xFF); /* ScenarioDescriptionLabel.Text */
    VMT_METHOD(TRestoreMethod, L.Form->ScenarioDescriptionLabel.Control,
               0x18)(*(TObject *)&L.Form->Bild, &L.Form->BackgroundBitmap,
                     &L.Form->ScenarioDescriptionLabel); /* RestoreBackground(StartImage, @BackgroundBitmap) */
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, 0x14)(*(TObject *)&L.Form->Bild,
                                                                            &L.Form->ScenarioDescriptionLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1584 */
/* FRAME 4 */
void TStartScenario2Toggle__Activate(void *Self)
{
    struct {
        TStartform *Form;
    } L; /* with PStartModeControlsView(MAP.StartFormPtr)^ */
    ScenarioIndex = 2;
    L.Form = StartFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[0].Toggle); /* Scenario1Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[2].Toggle); /* Scenario3Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[3].Toggle); /* Scenario4Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[4].Toggle); /* Scenario5Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[5].Toggle); /* Scenario6Toggle.ClearSelection(StartImage) */
    PStrStore(StartScenarioDescriptions[1], L.Form->ScenarioDescriptionLabel.Text,
              0xFF); /* ScenarioDescriptionLabel.Text */
    VMT_METHOD(TRestoreMethod, L.Form->ScenarioDescriptionLabel.Control,
               0x18)(*(TObject *)&L.Form->Bild, &L.Form->BackgroundBitmap,
                     &L.Form->ScenarioDescriptionLabel); /* RestoreBackground(StartImage, @BackgroundBitmap) */
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, 0x14)(*(TObject *)&L.Form->Bild,
                                                                            &L.Form->ScenarioDescriptionLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1663 */
/* FRAME 4 */
void TStartScenario3Toggle__Activate(void *Self)
{
    struct {
        TStartform *Form;
    } L; /* with PStartModeControlsView(MAP.StartFormPtr)^ */
    ScenarioIndex = 3;
    L.Form = StartFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[0].Toggle); /* Scenario1Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[1].Toggle); /* Scenario2Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[3].Toggle); /* Scenario4Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[4].Toggle); /* Scenario5Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[5].Toggle); /* Scenario6Toggle.ClearSelection(StartImage) */
    PStrStore(StartScenarioDescriptions[2], L.Form->ScenarioDescriptionLabel.Text,
              0xFF); /* ScenarioDescriptionLabel.Text */
    VMT_METHOD(TRestoreMethod, L.Form->ScenarioDescriptionLabel.Control,
               0x18)(*(TObject *)&L.Form->Bild, &L.Form->BackgroundBitmap,
                     &L.Form->ScenarioDescriptionLabel); /* RestoreBackground(StartImage, @BackgroundBitmap) */
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, 0x14)(*(TObject *)&L.Form->Bild,
                                                                            &L.Form->ScenarioDescriptionLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1742 */
/* FRAME 4 */
void TStartScenario4Toggle__Activate(void *Self)
{
    struct {
        TStartform *Form;
    } L; /* with PStartModeControlsView(MAP.StartFormPtr)^ */
    ScenarioIndex = 4;
    L.Form = StartFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[0].Toggle); /* Scenario1Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[1].Toggle); /* Scenario2Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[2].Toggle); /* Scenario3Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[4].Toggle); /* Scenario5Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[5].Toggle); /* Scenario6Toggle.ClearSelection(StartImage) */
    PStrStore(StartScenarioDescriptions[3], L.Form->ScenarioDescriptionLabel.Text,
              0xFF); /* ScenarioDescriptionLabel.Text */
    VMT_METHOD(TRestoreMethod, L.Form->ScenarioDescriptionLabel.Control,
               0x18)(*(TObject *)&L.Form->Bild, &L.Form->BackgroundBitmap,
                     &L.Form->ScenarioDescriptionLabel); /* RestoreBackground(StartImage, @BackgroundBitmap) */
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, 0x14)(*(TObject *)&L.Form->Bild,
                                                                            &L.Form->ScenarioDescriptionLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1821 */
/* FRAME 4 */
void TStartScenario5Toggle__Activate(void *Self)
{
    struct {
        TStartform *Form;
    } L; /* with PStartModeControlsView(MAP.StartFormPtr)^ */
    ScenarioIndex = 5;
    L.Form = StartFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[0].Toggle); /* Scenario1Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[1].Toggle); /* Scenario2Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[2].Toggle); /* Scenario3Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[3].Toggle); /* Scenario4Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[5].Toggle); /* Scenario6Toggle.ClearSelection(StartImage) */
    PStrStore(StartScenarioDescriptions[4], L.Form->ScenarioDescriptionLabel.Text,
              0xFF); /* ScenarioDescriptionLabel.Text */
    VMT_METHOD(TRestoreMethod, L.Form->ScenarioDescriptionLabel.Control,
               0x18)(*(TObject *)&L.Form->Bild, &L.Form->BackgroundBitmap,
                     &L.Form->ScenarioDescriptionLabel); /* RestoreBackground(StartImage, @BackgroundBitmap) */
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, 0x14)(*(TObject *)&L.Form->Bild,
                                                                            &L.Form->ScenarioDescriptionLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1900 */
/* FRAME 4 */
void TStartScenario6Toggle__Activate(void *Self)
{
    struct {
        TStartform *Form;
    } L; /* with PStartModeControlsView(MAP.StartFormPtr)^ */
    ScenarioIndex = 6;
    L.Form = StartFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[0].Toggle); /* Scenario1Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[1].Toggle); /* Scenario2Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[2].Toggle); /* Scenario3Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[3].Toggle); /* Scenario4Toggle.ClearSelection(StartImage) */
    TBitmapToggle__ClearSelection(*(TObject *)&L.Form->Bild,
                                  &L.Form->ScenarioToggles[4].Toggle); /* Scenario5Toggle.ClearSelection(StartImage) */
    PStrStore(StartScenarioDescriptions[5], L.Form->ScenarioDescriptionLabel.Text,
              0xFF); /* ScenarioDescriptionLabel.Text */
    VMT_METHOD(TRestoreMethod, L.Form->ScenarioDescriptionLabel.Control,
               0x18)(*(TObject *)&L.Form->Bild, &L.Form->BackgroundBitmap,
                     &L.Form->ScenarioDescriptionLabel); /* RestoreBackground(StartImage, @BackgroundBitmap) */
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, 0x14)(*(TObject *)&L.Form->Bild,
                                                                            &L.Form->ScenarioDescriptionLabel);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b19df */
void TStartform__MaperstButtonClick(TObject Sender, void *Self)
{
    TForm__Hide(Self);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = 700;
    TTimer__SetInterval(1, BackgroundFormPtr->Timer1);
    TTimer__SetEnabled(1, BackgroundFormPtr->Timer1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1a29 */
void TStartform__SprachButtonClick(TObject Sender, void *Self)
{
}
#endif
