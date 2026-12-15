/* game_data.h: routines of DATEN.PAS the C calls. */
#ifndef GAME_DATA_H
#define GAME_DATA_H

#include "types.h"

extern void InitializeEconomyAndWindowTable(void);
extern void FreeEconomyModelBuffers(void);
extern void ResetSessionFlags(void);
extern void ClearTouristTileAtPosition(int32_t Position);
extern void RepairBuilding(TObject Entry, uint8_t Mode);
extern int32_t StepPriceUp(int32_t Price, uint8_t Kind);
extern int32_t StepPriceDown(int32_t Price);
extern int32_t StepFeeUp(int32_t Fee);
extern int32_t StepFeeDown(int32_t Fee);
extern uint8_t GetTileStatisticsCategory(uint8_t Kind);
extern void SetMapOrientation(uint8_t Orientation);
extern void ReturnToStartMenu(void);
extern void SaveAndDisableOtherWindows(uint16_t KeepEnabledIndex);
extern void RestoreWindowEnabledStates(void);
extern void RestoreAndFocusGameWindows(void);
extern void ActivateModeButton(int8_t ButtonIndex);
extern void DeactivateModeButton(int8_t ButtonIndex);
extern void RefreshModeButtonBar(void);
extern void HandleModeButtonClick(void);
extern void ToggleSelectedModeButton(void);
extern void ResetModeButtonStates(void);
extern void AllocateAndLoadTimedEvents(void);
extern void FreeTimedEventsTable(void);
extern void NEAR ActivateMappedModeButton(uint16_t ModeIndex);

#endif
