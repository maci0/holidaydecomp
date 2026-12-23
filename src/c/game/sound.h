/* sound.h: routines of SOUND.PAS the C calls. */
#ifndef SOUND_H
#define SOUND_H

#include "types.h"

extern void AllocateSabotageAndBuildingEventBuffers(void);
extern void FreeSabotageBuffer(void);
extern void RequestSabotageAtTile(uint8_t Actor, int8_t Kind, int Y, int X);
extern void SetWaveOutputVolume(int32_t Volume);
extern void ActivateWaveMixer(void);
extern void ShutdownWaveMixer(void);
extern void InitializeWaveMixer(void);
extern void PlaySoundEffect(uint16_t EffectIndex);
extern void ReplaceActorOwnershipGridValue(uint8_t OldOwner, uint8_t NewOwner);

#endif
