/* accounting.h: routines of ABRECHNE.PAS the C calls. */
#ifndef ACCOUNTING_H
#define ACCOUNTING_H

#include "types.h"

/* ABRECHNE.TTouristTileStorageView. */
typedef struct {
    uint8_t Pad0[3];
    int AnchorTileX, AnchorTileY;
    uint8_t Pad7[12];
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

extern int32_t ComputeActorPropertyValue(uint8_t ActorIndex);
extern int32_t NEAR InterpolateCategoryTargetValue(uint8_t Percent, int8_t CategoryIndex);
extern int32_t NEAR InterpolateBaseTargetValue(uint8_t Percent);
extern void LoadAccountingTablesFromFile(void);
extern void InitializeAccountingTables(void);
extern void FreeAccountingTables(void);
extern void NEAR AddTouristTileNearNode(void);
extern void NEAR RemoveLastStoredTouristTile(void);
extern void NEAR RandomizeStoredTouristTileVariant(void);

#endif
