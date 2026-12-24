/* START.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "ui/map_loader.h"
#include "render/bitmap_controls.h"
#include "win16.h"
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
    VMT_METHOD(TRestoreMethod, StartFormPtr->OpponentCountLabel.Control, VMT_RESTORE_BACKGROUND)(
        *(TObject *)&StartFormPtr->Bild, &StartFormPtr->BackgroundBitmap,
        &StartFormPtr->OpponentCountLabel); /* OpponentCountLabel.RestoreBackground(Bild, BackgroundBitmap) */
    IntToStr(Temp, (int32_t)ActorCountBytes[0]);
    PStrStore(Temp, StartFormPtr->OpponentCountLabel.Text, 0xFF); /* OpponentCountLabel.Text */
    VMT_METHOD(TDrawMethod, StartFormPtr->OpponentCountLabel.Control, VMT_DRAW)(*(TObject *)&StartFormPtr->Bild,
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
    EconomyDifficulty = LOW_WORD(Self->Value);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b021a */
void TStartGameButton__Activate(TBitmapButton *Self)
{
    PStrStore(StartFormPtr->PlayerNameInput.Text, PlayerNames[0], 255);
    PStrStore(StartFormPtr->PlayerNameInput.Text, FirstOwnerDisplayName, 255);
    TForm__Hide(StartFormPtr);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = 1000;
    BackgroundFormPtr->LoadMapFlag = 0;
    BackgroundFormPtr->ScenarioModeFlag = StartScenarioModeActive == 1;
    TTimer__SetInterval(1, BackgroundFormPtr->Timer1);
    TTimer__SetEnabled(1, BackgroundFormPtr->Timer1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b02b0 */
void TStartAuxiliaryButton__Activate(void *Self)
{
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000b02cf */
#define ENABLE(Field)                                                                                                  \
    VMT_METHOD(TDrawMethod, L.With->Field.Control, VMT_ENABLE)(*(TObject *)&L.With->Bild, &L.With->Field)
#define DRAW(Field) VMT_METHOD(TDrawMethod, L.With->Field.Control, VMT_DRAW)(*(TObject *)&L.With->Bild, &L.With->Field)
#define DISABLE(Field)                                                                                                 \
    VMT_METHOD(TRestoreMethod, L.With->Field.Control, VMT_DISABLE)(*(TObject *)&L.With->Bild,                          \
                                                                   &L.With->BackgroundBitmap, &L.With->Field)
/* FRAME 264 */
void TStartScenarioModeButton__Activate(void *Self)
{
    struct {
        uint8_t Temp[256];
        TStartform *With;
        int32_t UnusedLong;
    } L;
    L.With = (TStartform *)StartFormPtr;
    if (StartScenarioModeActive == 0) {
        StartScenarioModeActive = 1;
        ScenarioIndex = 1;
        DISABLE(OpponentCountRowMiddleLabel);
        DISABLE(OpponentCountLabel);
        DISABLE(TerrainPresetRowLeftLabel);
        DISABLE(TerrainPresetRowCenterLabel);
        DISABLE(TerrainPresetRowRightLabel);
        DISABLE(TerrainPresetColumnLeftLabel);
        DISABLE(TerrainPresetColumnCenterLabel);
        DISABLE(TerrainPresetColumnRightLabel);
        DISABLE(RiverCountLeftLabel);
        DISABLE(RiverCountCenterLabel);
        DISABLE(RiverCountRightLabel);
        DISABLE(TerrainGeneratorModeLabel);
        DISABLE(Mode0Toggle.Toggle.Label);
        DISABLE(Mode2Toggle.Toggle.Label);
        DISABLE(Mode1Toggle.Toggle.Label);
        DISABLE(TerrainPresetRowSlider);
        DISABLE(TerrainPresetColumnSlider);
        DISABLE(OpponentCountSlider);
        DISABLE(RiverCountSlider);
        PStrStore(StartScenarioModeCaption, L.With->ScenarioModeButton.Text, 255);
        TObject__Free(L.With->BackgroundBitmap);
        CREATE_BITMAP(L.With->BackgroundBitmap);
#ifdef ENGLISH
        TGraphic__LoadFromFile((PStrLoad(L.Temp, UpgradeDirectoryPath), PStrCat(L.Temp, "startsz1.bmp"), L.Temp),
                               L.With->BackgroundBitmap);
#else
        LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2B7), L.With->BackgroundBitmap); /* startsze.bmp */
#endif
        TCanvas__Draw(0, 0, *(TObject *)&L.With->BackgroundBitmap, TImage__GetCanvas(L.With->Bild));
        ENABLE(ScenarioDescriptionLabel);
        ENABLE(ScenarioToggles[0].Toggle.Label);
        ENABLE(ScenarioToggles[1].Toggle.Label);
        ENABLE(ScenarioToggles[2].Toggle.Label);
        ENABLE(ScenarioToggles[3].Toggle.Label);
        ENABLE(ScenarioToggles[4].Toggle.Label);
        ENABLE(ScenarioToggles[5].Toggle.Label);
#ifdef ENGLISH
        ENABLE(ScenarioToggles[6].Toggle.Label);
        ENABLE(ScenarioToggles[7].Toggle.Label);
        ENABLE(ScenarioToggles[8].Toggle.Label);
        ENABLE(ScenarioToggles[9].Toggle.Label);
        ENABLE(ScenarioToggles[10].Toggle.Label);
        ENABLE(ScenarioToggles[11].Toggle.Label);
#endif
        ARM_ENDS();
    } else {
        StartScenarioModeActive = 0;
        ScenarioIndex = 0;
        DISABLE(ScenarioDescriptionLabel);
        DISABLE(ScenarioToggles[0].Toggle.Label);
        DISABLE(ScenarioToggles[1].Toggle.Label);
        DISABLE(ScenarioToggles[2].Toggle.Label);
        DISABLE(ScenarioToggles[3].Toggle.Label);
        DISABLE(ScenarioToggles[4].Toggle.Label);
        DISABLE(ScenarioToggles[5].Toggle.Label);
#ifdef ENGLISH
        DISABLE(ScenarioToggles[6].Toggle.Label);
        DISABLE(ScenarioToggles[7].Toggle.Label);
        DISABLE(ScenarioToggles[8].Toggle.Label);
        DISABLE(ScenarioToggles[9].Toggle.Label);
        DISABLE(ScenarioToggles[10].Toggle.Label);
        DISABLE(ScenarioToggles[11].Toggle.Label);
#endif
        TObject__Free(L.With->BackgroundBitmap);
        CREATE_BITMAP(L.With->BackgroundBitmap);
        LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2C4), L.With->BackgroundBitmap); /* start1.bmp */
        TCanvas__Draw(0, 0, *(TObject *)&L.With->BackgroundBitmap, TImage__GetCanvas(L.With->Bild));
        ENABLE(OpponentCountRowMiddleLabel);
        ENABLE(OpponentCountLabel);
        ENABLE(TerrainPresetRowLeftLabel);
        ENABLE(TerrainPresetRowCenterLabel);
        ENABLE(TerrainPresetRowRightLabel);
        ENABLE(TerrainPresetColumnLeftLabel);
        ENABLE(TerrainPresetColumnCenterLabel);
        ENABLE(TerrainPresetColumnRightLabel);
        ENABLE(RiverCountLeftLabel);
        ENABLE(RiverCountCenterLabel);
        ENABLE(RiverCountRightLabel);
        ENABLE(TerrainGeneratorModeLabel);
        ENABLE(Mode0Toggle.Toggle.Label);
        ENABLE(Mode2Toggle.Toggle.Label);
        ENABLE(Mode1Toggle.Toggle.Label);
        ENABLE(TerrainPresetRowSlider);
        ENABLE(TerrainPresetColumnSlider);
        ENABLE(OpponentCountSlider);
        ENABLE(RiverCountSlider);
        PStrStore(StartNormalModeCaption, L.With->ScenarioModeButton.Text, 255);
        ARM_ENDS();
    }
    DRAW(StartGameButton);
    DRAW(ScenarioModeButton);
    DRAW(LoadGameButton);
    DRAW(ExitButton);
    DRAW(FullWidthLabel);
    DRAW(CreditHeaderLabel);
    DRAW(ColorRowLeftLabel);
    DRAW(PlayerNameLabel);
    DRAW(PlayerNameInput);
    DRAW(EconomyLevelSlider);
    DRAW(EconomyLevelCaptionLabel);
    DRAW(EconomyLevelCenterLabel);
    DRAW(EconomyLevelRightLabel);
    DRAW(ColorToggles[0].Label);
    DRAW(ColorToggles[1].Label);
    DRAW(ColorToggles[2].Label);
    DRAW(ColorToggles[3].Label);
    DRAW(ColorToggles[4].Label);
    DRAW(ColorToggles[5].Label);
    DRAW(ColorToggles[6].Label);
    DRAW(ColorToggles[7].Label);
}
#endif
#pragma option -O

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
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, VMT_DRAW)(*(TObject *)&L.Form->Bild,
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
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, VMT_DRAW)(*(TObject *)&L.Form->Bild,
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
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, VMT_DRAW)(*(TObject *)&L.Form->Bild,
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
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, VMT_DRAW)(*(TObject *)&L.Form->Bild,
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
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, VMT_DRAW)(*(TObject *)&L.Form->Bild,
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
    VMT_METHOD(TDrawMethod, L.Form->ScenarioDescriptionLabel.Control, VMT_DRAW)(*(TObject *)&L.Form->Bild,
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1a30 */
#define ENABLE_CONTROL(Field)                                                                                          \
    VMT_METHOD(TDrawMethod, Window->Field.Control, VMT_ENABLE)(*(TObject *)&Window->Bild, &Window->Field)
void ShowStartWindow(TStartform *Window)
{
    TControl__SetTop((int)(DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((int)(DisplayWidth - Window->Form.Width) / 2, Window);
    TCanvas__Draw(0, 0, *(TObject *)&Window->BackgroundBitmap, TImage__GetCanvas(Window->Bild));
    ENABLE_CONTROL(TerrainPresetRowSlider);
    ENABLE_CONTROL(TerrainPresetColumnSlider);
    ENABLE_CONTROL(OpponentCountSlider);
    ENABLE_CONTROL(RiverCountSlider);
    ENABLE_CONTROL(StartGameButton);
    ENABLE_CONTROL(EconomyLevelSlider);
    ENABLE_CONTROL(EconomyLevelCaptionLabel);
    ENABLE_CONTROL(EconomyLevelCenterLabel);
    ENABLE_CONTROL(EconomyLevelRightLabel);
    ENABLE_CONTROL(ScenarioModeButton);
    ENABLE_CONTROL(LoadGameButton);
    ENABLE_CONTROL(ExitButton);
    ENABLE_CONTROL(FullWidthLabel);
    ENABLE_CONTROL(CreditHeaderLabel);
    ENABLE_CONTROL(ColorRowLeftLabel);
    ENABLE_CONTROL(PlayerNameLabel);
    ENABLE_CONTROL(OpponentCountRowMiddleLabel);
    ENABLE_CONTROL(OpponentCountLabel);
    ENABLE_CONTROL(TerrainPresetRowLeftLabel);
    ENABLE_CONTROL(TerrainPresetRowCenterLabel);
    ENABLE_CONTROL(TerrainPresetRowRightLabel);
    ENABLE_CONTROL(TerrainPresetColumnLeftLabel);
    ENABLE_CONTROL(TerrainPresetColumnCenterLabel);
    ENABLE_CONTROL(TerrainPresetColumnRightLabel);
    ENABLE_CONTROL(RiverCountLeftLabel);
    ENABLE_CONTROL(RiverCountCenterLabel);
    ENABLE_CONTROL(RiverCountRightLabel);
    ENABLE_CONTROL(TerrainGeneratorModeLabel);
    ENABLE_CONTROL(Mode0Toggle.Toggle.Label);
    ENABLE_CONTROL(Mode2Toggle.Toggle.Label);
    ENABLE_CONTROL(Mode1Toggle.Toggle.Label);
    ENABLE_CONTROL(PlayerNameInput);
    ENABLE_CONTROL(ColorToggles[0].Label);
    ENABLE_CONTROL(ColorToggles[1].Label);
    ENABLE_CONTROL(ColorToggles[2].Label);
    ENABLE_CONTROL(ColorToggles[3].Label);
    ENABLE_CONTROL(ColorToggles[4].Label);
    ENABLE_CONTROL(ColorToggles[5].Label);
    ENABLE_CONTROL(ColorToggles[6].Label);
    ENABLE_CONTROL(ColorToggles[7].Label);
    TControl__Refresh(Window->Bild);
    TForm__Show(StartFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b1ed0 */
#define READ_TEXT(Text)                                                                                                \
    READ_LINE(L.CaptionFile, L.Line);                                                                                  \
    PStrStore(L.Line, Text, 255)
#define READ_SCENARIO(Index) /* the button's caption and the description */                                            \
    READ_TEXT(Window->ScenarioToggles[Index].Toggle.Label.Text);                                                       \
    READ_TEXT(StartScenarioDescriptions[Index])
#ifdef ENGLISH
#define SCENARIO_DIRECTORY UpgradeDirectoryPath
#else
#define SCENARIO_DIRECTORY TextDirectory
#endif
/* FRAME 768 */
void LoadStartWindowText(TStartform *Window)
{
    struct {
        uint8_t Temp[256], Line[256];
        TText CaptionFile;
    } L;
    AssignText(L.CaptionFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x1EB9)), L.Temp)); /* Start.txt */
    ResetText(L.CaptionFile);
    READ_TEXT(Window->FullWidthLabel.Text);
    READ_TEXT(Window->CreditHeaderLabel.Text);
    READ_TEXT(Window->StartGameButton.Text);
    READ_TEXT(Window->ColorRowLeftLabel.Text);
    READ_TEXT(Window->OpponentCountRowMiddleLabel.Text);
    READ_TEXT(Window->TerrainGeneratorModeLabel.Text);
    READ_TEXT(Window->Mode0Toggle.Toggle.Label.Text);
    READ_TEXT(Window->Mode1Toggle.Toggle.Label.Text);
    READ_TEXT(Window->Mode2Toggle.Toggle.Label.Text);
    READ_TEXT(Window->TerrainPresetRowLeftLabel.Text);
    READ_TEXT(Window->TerrainPresetRowCenterLabel.Text);
    READ_TEXT(Window->TerrainPresetRowRightLabel.Text);
    READ_TEXT(Window->TerrainPresetColumnLeftLabel.Text);
    READ_TEXT(Window->TerrainPresetColumnCenterLabel.Text);
    READ_TEXT(Window->TerrainPresetColumnRightLabel.Text);
    READ_TEXT(Window->RiverCountLeftLabel.Text);
    READ_TEXT(Window->RiverCountCenterLabel.Text);
    READ_TEXT(Window->RiverCountRightLabel.Text);
    READ_TEXT(Window->PlayerNameLabel.Text);
    READ_LINE(L.CaptionFile, L.Line);
    READ_TEXT(Window->AuxiliaryButton.Text);
    READ_TEXT(Window->LoadGameButton.Text);
    READ_LINE(L.CaptionFile, L.Line);
    READ_TEXT(StartNormalModeCaption);
    READ_TEXT(Window->EconomyLevelCaptionLabel.Text);
    READ_TEXT(Window->EconomyLevelCenterLabel.Text);
    READ_TEXT(Window->EconomyLevelRightLabel.Text);
    CloseText(L.CaptionFile);
    AssignText(L.CaptionFile, (PStrLoad(L.Temp, SCENARIO_DIRECTORY), PStrCat(L.Temp, CODE_LITERAL(0x1EC3)),
                               L.Temp)); /* szenario.txt */
    ResetText(L.CaptionFile);
    READ_SCENARIO(0);
    READ_SCENARIO(1);
    READ_SCENARIO(2);
    READ_SCENARIO(3);
    READ_SCENARIO(4);
    READ_SCENARIO(5);
    READ_TEXT(StartScenarioModeCaption);
#ifdef ENGLISH
    READ_SCENARIO(6);
    READ_SCENARIO(7);
    READ_SCENARIO(8);
    READ_SCENARIO(9);
    READ_SCENARIO(10);
    READ_SCENARIO(11);
#endif
    CloseText(L.CaptionFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b27e6 */
#define NO_CAPTION CODE_LITERAL(0x27BA)
#define SET_SLIDER(Field, Last, Position)                                                                              \
    With = &Window->Field;                                                                                             \
    With->Minimum = 0;                                                                                                 \
    With->Maximum = Last;                                                                                              \
    With->Value = Position
/* FRAME 256 */
void InitializeStartWindow(TStartform *Window)
{
    TBitmapSlider *With;
    struct {
        uint8_t Temp[256];
    } L;
    CREATE_BITMAP(Window->BackgroundBitmap);
    CREATE_BITMAP(Window->SliderDecreaseBitmap);
    CREATE_BITMAP(Window->SliderIncreaseBitmap);
    CREATE_BITMAP(Window->SliderDecreasePressedBitmap);
    CREATE_BITMAP(Window->SliderIncreasePressedBitmap);
    CREATE_BITMAP(Window->SliderThumbBitmap);
    CREATE_BITMAP(Window->SliderTrackBitmap);
    CREATE_BITMAP(Window->ButtonBitmap);
    CREATE_BITMAP(Window->ButtonPressedBitmap);
    CREATE_BITMAP(Window->ModeToggleBitmap);
    CREATE_BITMAP(Window->ModeToggleSelectedBitmap);
    CREATE_BITMAP(Window->ToggleBitmaps[0]);
    CREATE_BITMAP(Window->ToggleBitmaps[1]);
    CREATE_BITMAP(Window->ToggleBitmaps[2]);
    CREATE_BITMAP(Window->ToggleBitmaps[3]);
    CREATE_BITMAP(Window->ToggleBitmaps[4]);
    CREATE_BITMAP(Window->ToggleBitmaps[5]);
    CREATE_BITMAP(Window->ToggleBitmaps[6]);
    CREATE_BITMAP(Window->ToggleBitmaps[7]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[0]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[1]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[2]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[3]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[4]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[5]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[6]);
    CREATE_BITMAP(Window->ToggleSelectedBitmaps[7]);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2680), Window->BackgroundBitmap);            /* start1.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x268B), Window->SliderDecreaseBitmap);        /* scrli.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2695), Window->SliderIncreaseBitmap);        /* scrre.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x269F), Window->SliderDecreasePressedBitmap); /* scrlipr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26AB), Window->SliderIncreasePressedBitmap); /* scrrepr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26B7), Window->SliderThumbBitmap);           /* scrolli.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26C3), Window->SliderTrackBitmap);           /* scrpanel.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26D0), Window->ButtonBitmap);                /* stkn.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26D9), Window->ButtonPressedBitmap);         /* stknpr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26E4), Window->ModeToggleBitmap);            /* strakn.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26EF), Window->ModeToggleSelectedBitmap);    /* straknpr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x26FC), Window->ToggleBitmaps[0]);            /* stgelb.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2707), Window->ToggleBitmaps[1]);            /* storan.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2712), Window->ToggleBitmaps[2]);            /* strot.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x271C), Window->ToggleBitmaps[3]);            /* stlila.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2727), Window->ToggleBitmaps[4]);            /* strosa.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2732), Window->ToggleBitmaps[5]);            /* stcyan.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x273D), Window->ToggleBitmaps[6]);            /* stblau.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2748), Window->ToggleBitmaps[7]);            /* stgrue.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2753), Window->ToggleSelectedBitmaps[0]);    /* stgelbpr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2760), Window->ToggleSelectedBitmaps[1]);    /* storanpr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x276D), Window->ToggleSelectedBitmaps[2]);    /* strotpr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2779), Window->ToggleSelectedBitmaps[3]);    /* stlilapr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2786), Window->ToggleSelectedBitmaps[4]);    /* strosapr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2793), Window->ToggleSelectedBitmaps[5]);    /* stcyanpr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x27A0), Window->ToggleSelectedBitmaps[6]);    /* stblaupr.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x27AD), Window->ToggleSelectedBitmaps[7]);    /* stgruepr.bmp */
    TBitmapSlider__Initialize(&Window->SliderDecreaseBitmap, &Window->SliderIncreaseBitmap,
                              &Window->SliderDecreasePressedBitmap, &Window->SliderIncreasePressedBitmap,
                              &Window->SliderThumbBitmap, &Window->SliderTrackBitmap, 322, 194, 96, 16,
                              VMT_OFFSET(TStartEconomyLevelSlider_VMT), &Window->EconomyLevelSlider);
    TBitmapSlider__Initialize(&Window->SliderDecreaseBitmap, &Window->SliderIncreaseBitmap,
                              &Window->SliderDecreasePressedBitmap, &Window->SliderIncreasePressedBitmap,
                              &Window->SliderThumbBitmap, &Window->SliderTrackBitmap, 322, 280, 96, 16,
                              VMT_OFFSET(TStartRiverCountSlider_VMT), &Window->RiverCountSlider);
    TBitmapSlider__Initialize(&Window->SliderDecreaseBitmap, &Window->SliderIncreaseBitmap,
                              &Window->SliderDecreasePressedBitmap, &Window->SliderIncreasePressedBitmap,
                              &Window->SliderThumbBitmap, &Window->SliderTrackBitmap, 322, 260, 96, 16,
                              VMT_OFFSET(TStartTerrainPresetColumn_VMT), &Window->TerrainPresetColumnSlider);
    TBitmapSlider__Initialize(&Window->SliderDecreaseBitmap, &Window->SliderIncreaseBitmap,
                              &Window->SliderDecreasePressedBitmap, &Window->SliderIncreasePressedBitmap,
                              &Window->SliderThumbBitmap, &Window->SliderTrackBitmap, 322, 240, 96, 16,
                              VMT_OFFSET(TStartTerrainPresetRow_VMT), &Window->TerrainPresetRowSlider);
    TBitmapSlider__Initialize(&Window->SliderDecreaseBitmap, &Window->SliderIncreaseBitmap,
                              &Window->SliderDecreasePressedBitmap, &Window->SliderIncreasePressedBitmap,
                              &Window->SliderThumbBitmap, &Window->SliderTrackBitmap, 322, 220, 96, 16,
                              VMT_OFFSET(TStartOpponentCountSlider_VMT), &Window->OpponentCountSlider);
    TBitmapButton__Initialize(&Window->ButtonBitmap, &Window->ButtonPressedBitmap, NO_CAPTION, 9, 338, 306, 144, 22,
                              VMT_OFFSET(TStartGameButton_VMT), &Window->StartGameButton);
    TBitmapButton__Initialize(&Window->ButtonBitmap, &Window->ButtonPressedBitmap, NO_CAPTION, 9, 18, 306, 144, 22,
                              VMT_OFFSET(TStartScenarioModeButton_VMT), &Window->ScenarioModeButton);
    TBitmapButton__Initialize(&Window->ButtonBitmap, &Window->ButtonPressedBitmap, NO_CAPTION, 9, 178, 306, 144, 22,
                              VMT_OFFSET(TStartLoadButton_VMT), &Window->LoadGameButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TStartExitButton_VMT), &Window->ExitButton);
    TTextLabel__Initialize(NO_CAPTION, 1, 1, 0, 60, 500, 16, VMT_OFFSET(TNativeTextLabel_VMT), &Window->FullWidthLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 10, 18, 85, 140, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->CreditHeaderLabel);
    TTextLabel__Initialize(CODE_LITERAL(0x27BB), 0, 9, 172, 28, 140, 24, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->FirstCreditNameLabel); /* Moritz Baer */
    TTextLabel__Initialize(CODE_LITERAL(0x27C7), 0, 9, 172, 52, 140, 24, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->SecondCreditNameLabel); /* Niels Kokkelink */
    TTextLabel__Initialize(CODE_LITERAL(0x27D7), 0, 9, 172, 76, 140, 24, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->ThirdCreditNameLabel); /* Rainer Michael */
    TTextLabel__Initialize(NO_CAPTION, 1, 9, 0, 104, 425, 15, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->SecondaryWideLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 170, 220, 180, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->OpponentCountRowMiddleLabel);
    TTextLabel__Initialize((IntToStr(L.Temp, (uint32_t)ActorCountBytes[0]), L.Temp), 1, 9, 304, 220, 16, 16,
                           VMT_OFFSET(TNativeTextLabel_VMT), &Window->OpponentCountLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 170, 240, 85, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainPresetRowLeftLabel);
    TTextLabel__Initialize(NO_CAPTION, 2, 9, 260, 240, 52, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainPresetRowCenterLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 428, 240, 60, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainPresetRowRightLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 170, 260, 85, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainPresetColumnLeftLabel);
    TTextLabel__Initialize(NO_CAPTION, 2, 9, 260, 260, 52, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainPresetColumnCenterLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 428, 260, 60, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainPresetColumnRightLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 170, 280, 85, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->RiverCountLeftLabel);
    TTextLabel__Initialize(NO_CAPTION, 2, 9, 260, 280, 52, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->RiverCountCenterLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 428, 280, 60, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->RiverCountRightLabel);
    TTextLabel__Initialize(NO_CAPTION, 1, 9, 300, 174, 140, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->EconomyLevelCaptionLabel);
    TTextLabel__Initialize(NO_CAPTION, 2, 9, 260, 194, 52, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->EconomyLevelCenterLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 428, 194, 60, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->EconomyLevelRightLabel);
    TTextLabel__Initialize(NO_CAPTION, 0, 9, 18, 220, 118, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->TerrainGeneratorModeLabel);
    TTextLabel__Initialize(NO_CAPTION, 2, 9, 4, 194, 65, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->ColorRowLeftLabel);
    TTextLabel__Initialize(NO_CAPTION, 2, 9, 4, 174, 65, 16, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->PlayerNameLabel);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 18, 240, 118, 16, VMT_OFFSET(TStartMode0Toggle_VMT), &Window->Mode0Toggle);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 18, 280, 118, 16, VMT_OFFSET(TStartMode2Toggle_VMT), &Window->Mode2Toggle);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 18, 260, 118, 16, VMT_OFFSET(TStartMode1Toggle_VMT), &Window->Mode1Toggle);
    TTextInput__Initialize(12, FirstOwnerDisplayName, 9, 11, 74, 174, 156, 16, VMT_OFFSET(TStartTextInput_VMT),
                           &Window->PlayerNameInput);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[0], &Window->ToggleSelectedBitmaps[0], NO_CAPTION, 0, 9, 74, 194,
                              16, 16, VMT_OFFSET(TStartYellowToggle_VMT), &Window->ColorToggles[0]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[1], &Window->ToggleSelectedBitmaps[1], NO_CAPTION, 0, 9, 94, 194,
                              16, 16, VMT_OFFSET(TStartOrangeToggle_VMT), &Window->ColorToggles[1]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[2], &Window->ToggleSelectedBitmaps[2], NO_CAPTION, 0, 9, 114, 194,
                              16, 16, VMT_OFFSET(TStartRedToggle_VMT), &Window->ColorToggles[2]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[3], &Window->ToggleSelectedBitmaps[3], NO_CAPTION, 0, 9, 134, 194,
                              16, 16, VMT_OFFSET(TStartPurpleToggle_VMT), &Window->ColorToggles[3]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[4], &Window->ToggleSelectedBitmaps[4], NO_CAPTION, 0, 9, 154, 194,
                              16, 16, VMT_OFFSET(TStartPinkToggle_VMT), &Window->ColorToggles[4]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[5], &Window->ToggleSelectedBitmaps[5], NO_CAPTION, 0, 9, 174, 194,
                              16, 16, VMT_OFFSET(TStartCyanToggle_VMT), &Window->ColorToggles[5]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[6], &Window->ToggleSelectedBitmaps[6], NO_CAPTION, 0, 9, 194, 194,
                              16, 16, VMT_OFFSET(TStartBlueToggle_VMT), &Window->ColorToggles[6]);
    TBitmapToggle__Initialize(&Window->ToggleBitmaps[7], &Window->ToggleSelectedBitmaps[7], NO_CAPTION, 0, 9, 214, 194,
                              16, 16, VMT_OFFSET(TStartGreenToggle_VMT), &Window->ColorToggles[7]);
    TTextLabel__Initialize(NO_CAPTION, 1, 10, 16, 260, 468, 37, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->ScenarioDescriptionLabel);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 18, 220, 130, 16, VMT_OFFSET(TStartScenario1Toggle_VMT),
                                      &Window->ScenarioToggles[0]);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 18, 240, 130, 16, VMT_OFFSET(TStartScenario2Toggle_VMT),
                                      &Window->ScenarioToggles[1]);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 179, 220, 130, 16, VMT_OFFSET(TStartScenario3Toggle_VMT),
                                      &Window->ScenarioToggles[2]);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 179, 240, 130, 16, VMT_OFFSET(TStartScenario4Toggle_VMT),
                                      &Window->ScenarioToggles[3]);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 339, 220, 130, 16, VMT_OFFSET(TStartScenario5Toggle_VMT),
                                      &Window->ScenarioToggles[4]);
    TExtendedBitmapToggle__Initialize(&Window->ModeToggleBitmap, &Window->ModeToggleSelectedBitmap, NO_CAPTION, 0, 9,
                                      10, 339, 240, 130, 16, VMT_OFFSET(TStartScenario6Toggle_VMT),
                                      &Window->ScenarioToggles[5]);
    TBitmapButton__Initialize(&Window->ButtonBitmap, &Window->ButtonPressedBitmap, NO_CAPTION, 9, 8, 142, 144, 22,
                              VMT_OFFSET(TStartAuxiliaryButton_VMT), &Window->AuxiliaryButton);
    TControl__SetHeight(334, Window);
    TControl__SetWidth(500, Window);
    TControl__SetHeight(334, Window->Bild);
    TControl__SetWidth(500, Window->Bild);
    TControl__SetTop(0, Window->Bild);
    TControl__SetLeft(0, Window->Bild);
    TControl__SetTop((int)(DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((int)(DisplayWidth - Window->Form.Width) / 2, Window);
    StartScenarioModeActive = 0;
    LoadStartWindowText(Window);
    PStrStore(StartNormalModeCaption, Window->ScenarioModeButton.Text, 255);
    SET_SLIDER(EconomyLevelSlider, 2, EconomyDifficulty);
    SET_SLIDER(RiverCountSlider, 10, GeneratedRiverCount);
    SET_SLIDER(TerrainPresetColumnSlider, 4, TerrainPresetColumn);
    SET_SLIDER(TerrainPresetRowSlider, 4, TerrainPresetRow);
    SET_SLIDER(OpponentCountSlider, 7, (uint32_t)ActorCountBytes[0]);
    _AX = TerrainGeneratorMode;
    if (_AX == 0)
        Window->Mode0Toggle.Toggle.Selected = 1;
    else if (_AX == 1)
        Window->Mode1Toggle.Toggle.Selected = 1;
    else if (_AX == 2)
        Window->Mode2Toggle.Toggle.Selected = 1;
    Window->ColorToggles[0].Selected = 1;
    Window->ScenarioToggles[0].Toggle.Selected = 1;
    PStrStore(StartScenarioDescriptions[0], Window->ScenarioDescriptionLabel.Text, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b3b61 */
void ReleaseStartWindowBitmaps(TStartform *Window)
{
    TObject__Free(Window->BackgroundBitmap);
    TObject__Free(Window->SliderDecreaseBitmap);
    TObject__Free(Window->SliderIncreaseBitmap);
    TObject__Free(Window->SliderDecreasePressedBitmap);
    TObject__Free(Window->SliderIncreasePressedBitmap);
    TObject__Free(Window->SliderThumbBitmap);
    TObject__Free(Window->SliderTrackBitmap);
    TObject__Free(Window->ButtonBitmap);
    TObject__Free(Window->ButtonPressedBitmap);
    TObject__Free(Window->ModeToggleBitmap);
    TObject__Free(Window->ModeToggleSelectedBitmap);
    TObject__Free(Window->ToggleBitmaps[0]);
    TObject__Free(Window->ToggleBitmaps[1]);
    TObject__Free(Window->ToggleBitmaps[2]);
    TObject__Free(Window->ToggleBitmaps[3]);
    TObject__Free(Window->ToggleBitmaps[4]);
    TObject__Free(Window->ToggleBitmaps[5]);
    TObject__Free(Window->ToggleBitmaps[6]);
    TObject__Free(Window->ToggleBitmaps[7]);
    TObject__Free(Window->ToggleSelectedBitmaps[0]);
    TObject__Free(Window->ToggleSelectedBitmaps[1]);
    TObject__Free(Window->ToggleSelectedBitmaps[2]);
    TObject__Free(Window->ToggleSelectedBitmaps[3]);
    TObject__Free(Window->ToggleSelectedBitmaps[4]);
    TObject__Free(Window->ToggleSelectedBitmaps[5]);
    TObject__Free(Window->ToggleSelectedBitmaps[6]);
    TObject__Free(Window->ToggleSelectedBitmaps[7]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b3cfd */
#define SLIDER_PRESSED(Slider) HandleSliderMouseDown(X, Y, *(TObject *)&Self->Bild, &Self->Slider)
#define BUTTON_PRESSED(Button)                                                                                         \
    VMT_METHOD(TPointerMethod, Self->Button.Control, VMT_MOUSE_DOWN)(X, Y, *(TObject *)&Self->Bild, &Self->Button)
#define TOGGLE_SELECTED(Toggle) SelectBitmapToggleAtPoint(X, Y, *(TObject *)&Self->Bild, &Self->Toggle)
void TStartform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TStartform *Self)
{
    if (Shift & 8) { /* ssLeft */
        if (SLIDER_PRESSED(TerrainPresetColumnSlider) || SLIDER_PRESSED(TerrainPresetRowSlider) ||
            SLIDER_PRESSED(OpponentCountSlider) || SLIDER_PRESSED(EconomyLevelSlider) ||
            SLIDER_PRESSED(RiverCountSlider) || BUTTON_PRESSED(StartGameButton) || BUTTON_PRESSED(AuxiliaryButton) ||
            BUTTON_PRESSED(ScenarioModeButton) || BUTTON_PRESSED(LoadGameButton) || BUTTON_PRESSED(ExitButton) ||
            TOGGLE_SELECTED(Mode2Toggle.Toggle) || TOGGLE_SELECTED(Mode0Toggle.Toggle) ||
            TOGGLE_SELECTED(Mode1Toggle.Toggle) || TOGGLE_SELECTED(ColorToggles[0]) ||
            TOGGLE_SELECTED(ColorToggles[1]) || TOGGLE_SELECTED(ColorToggles[2]) || TOGGLE_SELECTED(ColorToggles[3]) ||
            TOGGLE_SELECTED(ColorToggles[4]) || TOGGLE_SELECTED(ColorToggles[5]) || TOGGLE_SELECTED(ColorToggles[6]) ||
            TOGGLE_SELECTED(ColorToggles[7]) || TOGGLE_SELECTED(ScenarioToggles[0].Toggle) ||
            TOGGLE_SELECTED(ScenarioToggles[1].Toggle) || TOGGLE_SELECTED(ScenarioToggles[2].Toggle) ||
            TOGGLE_SELECTED(ScenarioToggles[3].Toggle) || TOGGLE_SELECTED(ScenarioToggles[4].Toggle) ||
            TOGGLE_SELECTED(ScenarioToggles[5].Toggle) ||
#ifdef ENGLISH
            TOGGLE_SELECTED(ScenarioToggles[6].Toggle) || TOGGLE_SELECTED(ScenarioToggles[7].Toggle) ||
            TOGGLE_SELECTED(ScenarioToggles[8].Toggle) || TOGGLE_SELECTED(ScenarioToggles[9].Toggle) ||
            TOGGLE_SELECTED(ScenarioToggles[10].Toggle) || TOGGLE_SELECTED(ScenarioToggles[11].Toggle) ||
#endif
            HandleTextInputPointer(X, Y, *(TObject *)&Self->Bild, &Self->BackgroundBitmap, &Self->PlayerNameInput))
            TControl__Refresh(Self->Bild);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b412f */
void TStartform__BildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TStartform *Self)
{
    if (Shift == 8) /* only ssLeft */
        if (HandleSliderMouseMove(X, Y, *(TObject *)&Self->Bild, &Self->TerrainPresetColumnSlider) ||
            HandleSliderMouseMove(X, Y, *(TObject *)&Self->Bild, &Self->TerrainPresetRowSlider) ||
            HandleSliderMouseMove(X, Y, *(TObject *)&Self->Bild, &Self->OpponentCountSlider) ||
            HandleSliderMouseMove(X, Y, *(TObject *)&Self->Bild, &Self->RiverCountSlider) ||
            HandleSliderMouseMove(X, Y, *(TObject *)&Self->Bild, &Self->EconomyLevelSlider))
            TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b41fb */
#define SLIDER_RELEASED(Slider) HandleSliderMouseUp(X, Y, *(TObject *)&Self->Bild, &Self->Slider)
#define BUTTON_RELEASED(Button)                                                                                        \
    VMT_METHOD(TPointerMethod, Self->Button.Control, VMT_MOUSE_UP)(X, Y, *(TObject *)&Self->Bild, &Self->Button)
void TStartform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TStartform *Self)
{
    if (SLIDER_RELEASED(TerrainPresetColumnSlider) || SLIDER_RELEASED(TerrainPresetRowSlider) ||
        SLIDER_RELEASED(OpponentCountSlider) || SLIDER_RELEASED(EconomyLevelSlider) ||
        SLIDER_RELEASED(RiverCountSlider) || BUTTON_RELEASED(StartGameButton) || BUTTON_RELEASED(AuxiliaryButton) ||
        BUTTON_RELEASED(ScenarioModeButton) || BUTTON_RELEASED(LoadGameButton) || BUTTON_RELEASED(ExitButton))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000b4381 */
void TStartform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TStartform *Self)
{
    if (Shift == ALT_KEY && *Key == VK_F4) {
        *Key = 255;
        ReleaseGameResources();
        TApplication__Terminate(Application);
    } else if (HandleTextInputKeyDown(*Key, Shift, *(TObject *)&Self->Bild, &Self->BackgroundBitmap,
                                      &Self->PlayerNameInput))
        TControl__Refresh(Self->Bild);
}
#endif
