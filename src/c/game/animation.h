/* animation.h: routines of ANIM.PAS the C calls. */
#ifndef ANIMATION_H
#define ANIMATION_H

#include "types.h"

extern void ClearMissHolidayActorSpawned(void);
extern uint8_t GetRotatedSlopeKind(uint16_t TileX, uint16_t TileY);
extern void UpdateActorNegativeYOffsets(uint16_t ActorIndex); /* OBJEKT, with the next three */
extern void UpdateActorNegativeXOffsets(uint16_t ActorIndex);
extern void UpdateActorTwoStepNegativeYOffsets(uint16_t ActorIndex);
extern void UpdateActorTwoStepNegativeXOffsets(uint16_t ActorIndex);
extern uint8_t IsPackedPositionVisible(int32_t Position);
extern void SaveActorBackgroundForDrawing(uint16_t ActorIndex);
extern void NEAR SortVisibleActorSlots(void);
extern void SpawnFloatingValueIndicator(int32_t Position, int32_t Value);
extern void SpawnActorAtPosition(int32_t Position, uint16_t Kind);
extern void ClearToolPreviewActors(void);
extern void HideFilteredActorKinds(void);
extern void ShowFilteredActorKinds(void);
extern void RenderAnimationFrame(void);
extern void InitializeAnimationSubsystem(void);
extern void ReleaseAnimationSubsystem(void);
extern uint8_t TrySpawnOriginLinkedActor(int32_t OriginPosition, uint16_t SpawnY, uint16_t SpawnX, uint16_t ActorKind);
extern uint8_t RemoveFirstOriginLinkedActor(uint16_t OriginY, uint16_t OriginX);
extern void ClearToolPreviewActorSlots(uint16_t UnusedFirst, uint16_t UnusedSecond);
extern void RemoveActorSlot(uint16_t ActorIndex);
extern uint8_t RemoveOriginLinkedActors(uint16_t OriginY, uint16_t OriginX);
extern void ClearActorTransitionTileLayers(uint16_t ActorIndex);
extern void ClearActorTileLayers(uint16_t ActorIndex);
extern void PlaceActorStateInTileLayer(uint16_t ActorIndex);
extern uint8_t MatchesActorStepTerrain(uint8_t Direction, uint16_t ActorIndex);
extern void UpdateActorMotionForTerrain(uint16_t ActorIndex, uint16_t MotionState, uint16_t Direction);
extern void ClearTileActorsAndSpawnDemolition(int TileY, int TileX);
extern void DrawSceneSprite(uint16_t SpriteOrActorIndex, int TileX, int TileY, uint8_t DrawTerrainOcclusion,
                            uint16_t UnusedSpriteWord, uint8_t SpriteSourceMode, uint8_t FirstOcclusionIndex);
extern uint8_t HasAnyActorAtTile(uint16_t TileY, uint16_t TileX);
extern uint8_t HasActorSpawnConflict(uint16_t TileY, uint16_t TileX, uint16_t Kind, uint16_t Unused);
extern void ReadAnimationState(void *StateFile);
extern void WriteAnimationState(void *StateFile);

#endif
