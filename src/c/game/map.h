/* map.h: routines of MAP.PAS the C calls. */
#ifndef MAP_H
#define MAP_H

#include "types.h"

extern uint16_t RaiseTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost);
extern uint16_t LowerTerrainVertexWithCost(int X, int Y, uint8_t ActorIndex, int32_t *EditCost);
extern uint16_t LevelVertexToHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *EditCost);
extern void RefreshTerrainTile(uint8_t X, uint8_t Y);
extern uint8_t NEAR ChooseRiverSourceCandidate(TPoint *RiverCell);
extern uint16_t NEAR PlaceRiverSourcePair(TPoint *RiverCell, uint8_t *Direction);
extern uint16_t NEAR AdvanceRiverOneTile(TPoint *RiverCell, uint8_t *Direction);
extern void NEAR EraseFailedRiver(TPoint RiverCell, uint8_t Direction);
extern void NEAR StepCellInCardinalDirection(TPoint *Cell, uint8_t Direction);
extern int8_t NEAR GetOppositeCardinalDirection(uint8_t Direction);
extern void NEAR GenerateSingleRiver(void);
extern void InitializeMapTerrain(void);
extern void NEAR ResetMapLayers(void);
extern void NEAR GenerateClosedPathTerrain(void);
extern void NEAR RaiseRandomTerrainPolygon(int CenterX, int CenterY, int Radius);
extern void NEAR GenerateScatteredTerrain(int CircleCount);
extern void NEAR GenerateCentralTerrain(void);
extern void NEAR SmoothTerrainHeights(void);
extern void NEAR UpdateAllTerrainSlopes(void);
extern void NEAR PopulateTerrainVariantsAndPalmTrees(void);
extern void NEAR GenerateRivers(uint16_t RiverCount);
extern void NEAR RebuildLandRegions(void);
extern void NEAR ApplyInitialCoarseMapEffects(void);
extern void InitializeMapDataGrids(void);
extern void ReleaseMapDataGrids(void);
extern void UpdateTerrainSlopesInRect(uint8_t FirstTileX, uint8_t FirstTileY, uint8_t LastTileX, uint8_t LastTileY);
extern uint16_t NEAR RaiseTerrainVertexFree(int VertexX, int VertexY);
extern uint16_t NEAR LowerTerrainVertexFree(int VertexX, int VertexY);
extern uint16_t NEAR RaiseHeightWithinBounds(int VertexX, int VertexY);
extern uint16_t NEAR LowerHeightAboveZero(uint16_t VertexX, uint16_t VertexY);
extern uint16_t NEAR LevelVertexToHeightFree(int VertexX, int VertexY, int TargetHeight);
extern void NEAR ScatterTerrainPolygonsInCircle(int CenterX, int CenterY, int CircleRadius, int ScatterOdds,
                                                int PolygonRadiusLimit);
extern void NEAR LoadMapDataGrids(void);

extern uint8_t TryLevelTerrainEdge(int Y, int X, uint8_t Direction, uint8_t Actor);
extern uint16_t NEAR LevelCellCornersToHeight(int CellY, int CellX, int TargetHeight);
extern uint16_t NEAR SetDirectionalCellSlope(int CellY, int CellX, uint8_t UpperHeight, uint8_t Direction);
extern uint8_t NEAR ChooseRiverDirectionByHeight(int TileY, int TileX, uint8_t IncomingDirection);
extern int NEAR CountAdjacentRiverTiles(int TileY, int TileX);
extern void NEAR AssignRiverTileGraphic(uint16_t TileY, uint16_t TileX, uint8_t IncomingDirection,
                                        uint8_t OutgoingDirection);
extern uint16_t StepVertexTowardHeightWithCost(int X, int Y, int TargetHeight, uint8_t ActorIndex, int32_t *TotalCost);

#endif
