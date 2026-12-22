/* ABRECHNE.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "game/accounting.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001179f */
uint8_t NEAR IsClearGroundTileInRegion(uint16_t RegionId, int X, int Y)
{
    uint8_t Result, IsClear;
    IsClear = 0;
    /* base kind 0: sand */
    if (IsValidMapPoint(X, Y) && GetRegionIdAtCell(X, Y) == RegionId && TerrainBaseKindMap[X][Y] == 0 &&
        TerrainSlopeKindMap[X][Y] == 16 && StructureTileKindMap[X][Y] == 255 && TileOwnerIdMap[X][Y] == 0 &&
        TerrainHeightMap[X][Y] == 1)
        IsClear = 1;
    Result = IsClear;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00011a52 */
/* FRAME 4 */
void NEAR RemoveLastStoredTouristTile(void)
{
    TTouristTileStorageView *Node;
    Node = FirstChildAccountingCursor;
    ClearTouristTileAtPosition(Node->TilePositions[Node->TileCount]);
    Node->TileCount--;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000157dc */
void InitializeAccountingTables(void)
{
    BoundsLower = (TObject)GetMem(0x98);
    BoundsUpper = (TObject)GetMem(0x98);
    BoundsPercentLower = (TObject)GetMem(0x98);
    BoundsPercentUpper = (TObject)GetMem(0x98);
    LoadAccountingTablesFromFile();
    AccountingDayMark = 0;
    AccountingTick = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0001582f */
void FreeAccountingTables(void)
{
    FreeMem(BoundsLower, 0x98);
    FreeMem(BoundsUpper, 0x98);
    FreeMem(BoundsPercentLower, 0x98);
    FreeMem(BoundsPercentUpper, 0x98);
}
#endif
