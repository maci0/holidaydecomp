/* animation.h: routines of ANIM.PAS the C calls. */
#ifndef ANIMATION_H
#define ANIMATION_H

#include "types.h"

extern void ClearMissHolidayActorSpawned(void);
extern void SpawnFloatingValueIndicator(int32_t Position, int32_t Value);
extern void SpawnActorAtPosition(int32_t Position, uint16_t Kind);
extern void ClearToolPreviewActors(void);
extern void HideFilteredActorKinds(void);
extern void ShowFilteredActorKinds(void);
extern void RenderAnimationFrame(void);
extern void InitializeAnimationSubsystem(void);
extern void ReleaseAnimationSubsystem(void);

#endif
