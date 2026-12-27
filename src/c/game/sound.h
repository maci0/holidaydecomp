/* sound.h: routines of SOUND.PAS the C calls. */
#ifndef SOUND_H
#define SOUND_H

#include "types.h"

/* Sound effects are numbered 1..SOUND_EFFECT_COUNT (MAP.Sound*).
 * Aliases 43 and 44 play as effects 3 and 2. */
#define SOUND_WHALE 1
#define SOUND_CHIKLI 2
#define SOUND_HORN 3
#define SOUND_HORN3 4
#define SOUND_DEMOLITION 5
#define SOUND_ELECTRICITY 6
#define SOUND_LION 7
#define SOUND_BUTTON_HIGH 8
#define SOUND_BUTTON_MID 9
#define SOUND_BUTTON_LOW 10
#define SOUND_CLICK_CLACK 11
#define SOUND_DUCK 12
#define SOUND_WINDOW_OPEN 13
#define SOUND_WINDOW_CLOSE 14
#define SOUND_BICYCLE 15
#define SOUND_SURF 16
#define SOUND_ROAD_BUILD 17
#define SOUND_BRAKES 18
#define SOUND_HAMMER 19
#define SOUND_AUCTION_GAVEL 20
#define SOUND_CRASH 21
#define SOUND_EXPLOSION1 22
#define SOUND_EXPLOSION2 23
#define SOUND_PLANE_TAKEOFF 24
#define SOUND_ELEPHANT 25
#define SOUND_AUCTION_GOING_ONCE 26
#define SOUND_AUCTION_GOING_TWICE 27
#define SOUND_AUCTION_SOLD 28
#define SOUND_HELICOPTER 29
#define SOUND_SEWAGE_PLANT 30
#define SOUND_KLONG 31
#define SOUND_CRANE 32
#define SOUND_CIRCULAR_SAW 33
#define SOUND_SEAGULL 34
#define SOUND_FOGHORN 35
#define SOUND_NEWS 36
#define SOUND_PAYMENT 37
#define SOUND_JACKHAMMER 38
#define SOUND_SAW 39
#define SOUND_GOLF_PUTT 40
#define SOUND_GOLF_HOLE_IN_ONE 41
#define SOUND_DISCO 42
#define SOUND_EFFECT_COUNT 42
#define SOUND_EFFECT_3_ALIAS 43
#define SOUND_EFFECT_2_ALIAS 44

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
