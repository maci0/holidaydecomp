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

extern void LoadAccountingTablesFromFile(void);
extern void InitializeAccountingTables(void);
extern void FreeAccountingTables(void);

#endif
