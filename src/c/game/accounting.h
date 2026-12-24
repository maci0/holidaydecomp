/* accounting.h: routines of ABRECHNE.PAS the C calls. */
#ifndef ACCOUNTING_H
#define ACCOUNTING_H

#include "types.h"

/* ABRECHNE.TAccountingClassZeroNode: a first-list region child. */
typedef struct TAccountingClassZeroNode {
    uint8_t Kind, WeightedTargetPercent, DistanceLookupValue;
    int TileX, TileY;
    uint8_t Condition;
    struct TAccountingClassZeroNode *Next;
    int32_t RequestedQuantity;
    int ClassZeroCount;
    int32_t Fee;
    uint8_t ValueRatioScore;
} TAccountingClassZeroNode;

/* ABRECHNE.TAccountingCategoryNode: a second-list region child. */
typedef struct TAccountingCategoryNode {
    uint8_t Kind, WeightedTargetPercent, DistanceLookupValue;
    int TileX, TileY;
    uint8_t Condition;
    struct TAccountingCategoryNode *Next;
    int32_t AllocatedQuantity, RequestedQuantity;
    uint8_t ValueBand, CapacityPercent;
    int32_t Price;
    uint8_t ValueRatioScore;
} TAccountingCategoryNode;

extern TAccountingClassZeroNode *NEAR ClassZeroCursor; /* MAP.FirstChildAccountingCursor */
extern TAccountingClassZeroNode *NEAR ClassZeroHead;   /* MAP.FirstRegionChildHeadOffset */
extern TAccountingCategoryNode *NEAR CategoryCursor;   /* MAP.SecondChildAccountingCursor */
extern TAccountingCategoryNode *NEAR CategoryHead;     /* MAP.SecondRegionChildHeadOffset */

/* ABRECHNE.TTouristTileStorageView. */
typedef struct TTouristTileStorageView {
    uint8_t Pad0[3];
    int AnchorTileX, AnchorTileY;
    uint8_t Condition;
    struct TTouristTileStorageView *Next;
    uint8_t Unread[7];
    int32_t TilePositions[6];
    uint8_t TileCount;
} TTouristTileStorageView;

/* ABRECHNE.TOriginActorAllocationView. */
typedef struct {
    uint8_t Pad0[3];
    int OriginTileX, OriginTileY;
    uint8_t Pad7[14];
    uint8_t CapacityPercent;
} TOriginActorAllocationView;

extern int32_t NEAR ComputeBuildingCurrentValue(TObject Node); /* a first- or second-list region child */
extern int32_t ComputeSelectedPropertyValueCharge(void);
extern int32_t ComputeActorPropertyValue(uint8_t ActorIndex);
extern int32_t ComputeActorCompanyCharge(uint8_t ActorIndex);
extern int32_t NEAR InterpolateCategoryTargetValue(uint8_t Percent, int8_t CategoryIndex);
extern int32_t NEAR InterpolateBaseTargetValue(uint8_t Percent);
extern void LoadAccountingTablesFromFile(void);
extern void InitializeAccountingTables(void);
extern void FreeAccountingTables(void);
extern uint8_t NEAR FindClearGroundAroundFootprint(int TileY, int TileX, int32_t *Position);
extern void NEAR RunAnnualAccountingRollover(void);
extern void NEAR CheckScenarioOutcome(void);
extern void NEAR RunAccountingPhase(uint16_t Phase);
extern void NEAR AddTouristTileNearNode(void);
extern void NEAR RemoveLastStoredTouristTile(void);
extern void NEAR RandomizeStoredTouristTileVariant(void);
extern int32_t ComputeBuildingRepairCost(uint8_t TileKind, uint8_t Condition);
extern int32_t ComputeActorNetWorth(uint8_t ActorIndex);
extern void ReadAccountingStateFromFile(void *StateFile);
extern void WriteAccountingStateToFile(void *StateFile);
extern void UpdateClassZeroNodeTouristTiles(void);
extern void DispatchAccountingTick(void);

#endif
