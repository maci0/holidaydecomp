/* map.h: routines of MAP.PAS the C calls. */
#ifndef MAP_H
#define MAP_H

#include "types.h"

extern uint16_t RaiseTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost);
extern uint16_t LowerTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost);
extern void NEAR GenerateSingleRiver(void);
extern void InitializeMapTerrain(void);
extern void InitializeMapDataGrids(void);
extern void ReleaseMapDataGrids(void);

#endif
