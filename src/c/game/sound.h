/* sound.h: routines of SOUND.PAS the C calls. */
#ifndef SOUND_H
#define SOUND_H

#include "types.h"

extern void QueueBuildingSpecialEvent(int32_t Position, uint8_t BuildingKind);
extern void BeginOilSpill(TPoint *OutputPosition);
extern void FinishOilSpill(void);
extern void ApplyStormSurge(void);
extern void CreditStormSurgeCompensation(void);
extern void BeginEarthquake(void);
extern void ApplyEarthquakeDamageBatch(void);
extern void CreditEarthquakeCompensation(void);
extern void AdvanceSabotageAndBuildingEvents(void);
extern void RequestSabotageAtTile(uint8_t Actor, int8_t Kind, int Y, int X);
extern void NEAR ChargeAndAttemptSabotage(uint8_t Actor, int8_t Kind, int Y, int X, uint16_t Delay);
extern void ShortenRunwaySoapCountdown(int32_t Location);
extern uint8_t HasSabotageKindAtPosition(int32_t Location, uint8_t Kind);
extern void AllocateSabotageAndBuildingEventBuffers(void);
extern void FreeSabotageBuffer(void);
extern void ClearActorOwnedMapObjects(uint8_t Actor);
extern void DispatchBuildingChoiceForActor(uint8_t BuildingKind, uint8_t Actor);
extern void SetBuildingFootprintOwner(int32_t Position, uint8_t Actor);
extern void NEAR ApplyDetectedSabotagePenalty(uint8_t Actor, int8_t Kind, int Y, int X);
extern void NEAR ApplySuccessfulSabotageEffects(uint8_t Actor, int8_t Kind, int Y, int X);
extern void SetWaveOutputVolume(int32_t Volume);
extern void ApplyNewsVolume(uint16_t UnusedFirstWord, uint16_t UnusedSecondWord);
extern void ActivateWaveMixer(void);
extern void DeactivateWaveMixer(void);
extern void ShutdownWaveMixer(void);
extern void InitializeWaveMixer(void);
extern void PlaySoundEffect(uint16_t EffectIndex);
extern void ReplaceActorOwnershipGridValue(uint8_t OldOwner, uint8_t NewOwner);
extern void SoundReadStateHook(void *StateFile);  /* ReadWaveFxStateHook */
extern void SoundWriteStateHook(void *StateFile); /* WriteWaveFxStateHook */
extern void ReadSabotageAndBuildingEventState(void *StateFile);
extern void WriteSabotageAndBuildingEventState(void *StateFile);

#endif
