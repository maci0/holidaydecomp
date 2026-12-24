/* world_objects.h: routines of WORLDOBJ.PAS the C calls. */
#ifndef WORLD_OBJECTS_H
#define WORLD_OBJECTS_H

#include "types.h"
#include "game/game_data.h"

/* WORLDOBJ.TGlobalStatisticsView. */
typedef struct TGlobalStatisticsView {
    uint16_t ClassNineOrTenRegionCount;
    TRegionStatistics FirstBoard, SecondBoard;
    uint8_t WaveValue;
} TGlobalStatisticsView;

extern int32_t GetActorBalance(uint8_t Actor);
extern int32_t GetActorLoanInterestCharge(uint8_t Actor);
extern int32_t GetActorLoanBalance(uint8_t Actor);
extern int32_t GetActorClassZeroCount(uint8_t Actor);
extern void AdjustActorBalance(int32_t Amount, uint8_t Actor);
extern void NEAR SubtractTileFromRegionStatistics(uint8_t TileX, uint8_t TileY, uint8_t TileKind);
extern void PlaceConstruction(int32_t Position, uint8_t Kind, uint8_t Actor, uint8_t CategoryIndex, int32_t Amount);
extern uint8_t TryPlaceConstructionLine(int StartY, int StartX, int EndY, int EndX, TPoint *LastPoint, uint8_t Actor);
extern void NEAR RefreshNodeDistancesAroundLine(int StartX, int StartY, int EndX,
                                                int EndY); /* RefreshRegionNodeDistanceLookupsAroundLine */
extern void DemolishTileOrBuilding(int32_t Position, uint8_t Actor);
extern void SetActorClassZeroCount(int32_t Count, uint8_t Actor);
extern void SetActorLoanBalance(int32_t Amount, uint8_t Actor);
extern uint8_t ComputeCompositeSineWave(int32_t WaveInput);
extern void NEAR RandomizeSineWaveDivisors(void);
extern void NEAR AllocateGlobalStatisticsState(void);
extern void NEAR AllocateActorStatusTable(void);
extern void InitializeFinanceAndRegionState(void);
extern void ReleaseRegionAndActorState(void);
extern void SpawnActorsForTileKind(int32_t Position); /* EREIGN */
extern void TriggerPhaseScheduledNodeEvents(int FramePhase);
extern void NEAR RegisterPendingPlacement(uint8_t TileX, uint8_t TileY, uint8_t TileKind, int8_t CategoryIndex);
extern struct TRegionChildNode *FindClassifiedNodeAtPoint(int TileY, int TileX);
extern void NEAR SetClassifiedNodeDistanceLookupAtPoint(int TileY, int TileX, uint8_t DistanceLookupValue);
extern void NEAR InitializeConstructionFootprint(uint8_t Kind, int OriginY, int OriginX, uint8_t Actor,
                                                 int8_t CategoryIndex);
extern void NEAR RemoveLinkedActorsForSelectedKinds(uint16_t TileY, uint16_t TileX);
extern struct TPlacementNode *FindPlacementContainingPoint(int TileY, int TileX);

extern void TransformStatisticsVector(void *Vector);
extern void UpdateCellRegionMembership(uint8_t TileX, uint8_t TileY);
extern void RemoveCellFromRegion(uint8_t TileX, uint8_t TileY);
extern void CompleteTimedPlacement(TObject Placement);
extern void ReadFinanceAndStatisticsState(void *StateFile);
extern void WriteFinanceAndStatisticsState(void *StateFile);
extern void NEAR ApplyCompletedPlacementTiles(TObject Placement);

extern void QueryClassifiedNodeValues(int TileY, int TileX, uint8_t *Condition, int32_t *TotalValue, int32_t *UnitValue,
                                      int *CountOrPercent, uint8_t *DistanceValue, uint8_t *ValueScore);
#endif
