/* world_objects.h: routines of WORLDOBJ.PAS the C calls. */
#ifndef WORLD_OBJECTS_H
#define WORLD_OBJECTS_H

#include "types.h"

extern int32_t GetActorBalance(uint8_t Actor);
extern int32_t GetActorLoanBalance(uint8_t Actor);
extern void AdjustActorBalance(int32_t Amount, uint8_t Actor);
extern void NEAR SubtractTileFromRegionStatistics(uint8_t TileX, uint8_t TileY, uint8_t TileKind);
extern void PlaceConstruction(int32_t Position, uint8_t Kind, uint8_t Actor, uint8_t CategoryIndex, int32_t Amount);
extern uint8_t TryPlaceConstructionLine(uint16_t StartY, uint16_t StartX, uint16_t EndY, uint16_t EndX,
                                        uint8_t *LastPoint, uint8_t Commit);
extern void DemolishTileOrBuilding(void *PackedPoint, uint8_t Actor);
extern void InitializeFinanceAndRegionState(void);
extern void ReleaseRegionAndActorState(void);
extern void NEAR RegisterPendingPlacement(uint8_t TileX, uint8_t TileY, uint8_t TileKind, int8_t CategoryIndex);
extern struct TRegionChildNode *FindClassifiedNodeAtPoint(int TileY, int TileX);
extern void NEAR SetClassifiedNodeDistanceLookupAtPoint(int TileY, int TileX, uint8_t DistanceLookupValue);
extern void NEAR InitializeConstructionFootprint(uint8_t Kind, int OriginY, int OriginX, uint8_t Actor,
                                                 int8_t CategoryIndex);
extern void NEAR RemoveLinkedActorsForSelectedKinds(uint16_t TileY, uint16_t TileX);

#endif
