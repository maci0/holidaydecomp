/* map.h: routines of MAP.PAS the C calls. */
#ifndef MAP_H
#define MAP_H

#include "types.h"

extern uint16_t RaiseTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost);
extern uint16_t LowerTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost);
extern uint16_t LevelVertexToHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *EditCost);
extern void RefreshTerrainTile(uint8_t X, uint8_t Y);
extern void NEAR GenerateSingleRiver(void);
extern void InitializeMapTerrain(void);
extern void InitializeMapDataGrids(void);
extern void ReleaseMapDataGrids(void);
extern uint16_t NEAR RaiseTerrainVertexFree(int VertexX, int VertexY);
extern uint16_t NEAR LowerTerrainVertexFree(int VertexX, int VertexY);
extern uint16_t NEAR LevelVertexToHeightFree(int VertexX, int VertexY, int TargetHeight);
extern void NEAR ScatterTerrainPolygonsInCircle(int CenterX, int CenterY, int CircleRadius, int ScatterOdds,
                                                int PolygonRadiusLimit);
extern void NEAR LoadMapDataGrids(void);

extern uint8_t TryLevelTerrainEdge(int Y, int X, uint8_t Direction, uint8_t Actor);

#endif
