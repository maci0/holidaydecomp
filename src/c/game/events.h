/* events.h: routines of EREIGN.PAS the C calls. */
#ifndef EVENTS_H
#define EVENTS_H

#include "types.h"

extern void UpdateConstructionPreview(void);
extern void UpdateMapToolPreview(void);
extern void RenderMapToolPreview(void);
extern void RestoreObjectBackgroundRects(void);
extern void RestoreSortedObjectBackgroundRects(void);
extern void SpawnWorldAndViewportActors(void);
extern void AdvanceActorEventState(uint16_t ActorIndex);
extern void AdvanceEventActors(void);

#endif
