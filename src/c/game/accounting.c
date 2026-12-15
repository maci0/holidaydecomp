/* ABRECHNE.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/game_data.h"
#include "game/accounting.h"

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
    _AX = 0;
    ((uint16_t NEAR *)&AccountingTick)[0] = _AX;
    ((uint16_t NEAR *)&AccountingTick)[1] = _AX;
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
