/* STATEIO.PAS: spliced routines. */
#include "rtl.h"
#include "data.h"
#include "game/state_io.h"

#define TERRAIN_GRID_BYTES (251 * sizeof(TMapRow))
#define REGION_ID_GRID_BYTES (126 * sizeof(TRegionIdRow))

#ifdef SPLICE
/* ADDRESS: MAIN 0x00000243 */
void WriteTerrainSnapshot(void *StateFile)
{
    BlockWrite(StateFile, TerrainHeightMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TerrainBaseKindMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, StructureTileKindMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TerrainSlopeKindMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TileVisualVariantMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TileOwnerIdMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TileRatingMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, CoarseMapValues, 126 * 126, 0);
    BlockWrite(StateFile, TileRegionIdHalfMap, REGION_ID_GRID_BYTES, 0);
    BlockWrite(StateFile, &HighestRegionId, 2, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00001e9b */
void GameResourceShutdownHook(void)
{
}
#endif
