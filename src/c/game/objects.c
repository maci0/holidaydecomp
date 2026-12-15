/* OBJEKT.PAS: C routines. */
#include "game/map_queries.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x001301c0 */
/* FRAME 2 */
uint8_t IsActorNavigationTileClear(uint16_t TileY, uint16_t TileX, uint16_t UnusedActorIndex)
{
    uint8_t Result;
    if (ReadBoundedTerrainBaseKind(TileX, TileY) == 2 && ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 &&
        ReadBoundedActorTileState(0, TileY, TileX) == 255 && ReadBoundedStructureTileKind(TileX, TileY) == 255)
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00130497 */
/* FRAME 4 */
int NEAR AdjustOctantDirectionOnce(int Direction)
{
    struct {
        int Unused;
        int Result;
    } L; /* Delphi frame: Result [bp-2] */
    if (Direction > 7)
        L.Result = Direction - 8;
    else if (Direction < 0)
        L.Result = Direction + 8;
    else
        L.Result = Direction;
    return L.Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001304ca */
uint8_t NEAR IsOutsideInnerMapBounds(int UnusedActorIndex, int TileX, int TileY)
{
    uint8_t Result;
    if (TileX > 0 && TileX < 250 && TileY > 0 && TileY < 250)
        Result = 0;
    else
        Result = 1;
    return Result;
}
#endif
