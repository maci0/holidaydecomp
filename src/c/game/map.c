/* MAP.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "game/map.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016371e */
/* FRAME 4 */
void NEAR SwapMapCells(TObject *FirstCell, TObject *SecondCell)
{
    TObject SavedCell;
    SavedCell = *FirstCell;
    *FirstCell = *SecondCell;
    *SecondCell = SavedCell;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164560 */
void NEAR StepCellInCardinalDirection(uint16_t *Cell, uint8_t Direction)
{
    if (Direction == 0)
        Cell[1]++;
    else if (Direction == 1)
        Cell[0]++;
    else if (Direction == 2)
        Cell[1]--;
    else if (Direction == 3)
        Cell[0]--;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164786 */
uint8_t NEAR HasAdjacentRiverTile(int TileX, int TileY)
{
    uint8_t Result;
    /* Delphi loads each column index into DX first; 0x37 is FirstRiverBridgeTerrainKind */
    if ((_DX = TileY, TerrainBaseKindMap[TileX - 1][_DX]) >= 0x37 ||
        (_DX = TileY, TerrainBaseKindMap[TileX + 1][_DX]) >= 0x37 ||
        (_DX = TileY - 1, TerrainBaseKindMap[TileX][_DX]) >= 0x37 ||
        (_DX = TileY + 1, TerrainBaseKindMap[TileX][_DX]) >= 0x37)
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164bea */
int8_t NEAR GetOppositeCardinalDirection(uint8_t Direction)
{
    int8_t Result;
    Result = (Direction + 2) % 4;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00164d79 */
void NEAR GenerateRivers(uint16_t RiverCount)
{
    uint16_t RiverIndex;
    uint16_t Last;
    Last = RiverCount;
    RiverIndex = 1;
    if (RiverIndex > Last)
        return;
    for (;; RiverIndex++) {
        GenerateSingleRiver();
        if (RiverIndex == Last)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0016582a */
void ReleaseMapDataGrids(void)
{ /* ScatterOddsSlot (0) .. SecondaryPolygonJitterSlot (10), SizeOf(TMapDataGrid) = 50 */
    FreeMem(MapWorkspaceGrids[0], 50);
    FreeMem(MapWorkspaceGrids[1], 50);
    FreeMem(MapWorkspaceGrids[2], 50);
    FreeMem(MapWorkspaceGrids[3], 50);
    FreeMem(MapWorkspaceGrids[4], 50);
    FreeMem(MapWorkspaceGrids[5], 50);
    FreeMem(MapWorkspaceGrids[6], 50);
    FreeMem(MapWorkspaceGrids[7], 50);
    FreeMem(MapWorkspaceGrids[8], 50);
    FreeMem(MapWorkspaceGrids[9], 50);
    FreeMem(MapWorkspaceGrids[10], 50);
}
#endif
