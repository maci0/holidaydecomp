/* map_render.h: routines of DARSTELL.PAS the C calls. */
#ifndef MAP_RENDER_H
#define MAP_RENDER_H

#include "types.h"

extern void DrawActiveModeButton(int8_t ButtonIndex);
extern void DrawInactiveModeButtons(int8_t ButtonIndex);
extern uint8_t GetViewCornerHeight(int X, int Y);
extern void NEAR RenderMapColumns(int First, int Last, int Shift);
extern void RedrawMapBetweenPoints(int FirstX, int FirstY, int LastX, int LastY);
extern void RedrawMapRect(int TileX, int TileY, int TileWidth, int TileHeight);
extern uint8_t IsMapPointVisible(int X, int Y);
extern void RenderFullMapView(void);
extern void LoadRenderTablesFromFile(void);
extern void AllocateAndLoadRenderTables(void);
extern void FreeRenderTables(void);
extern void ScrollMapView(int X, int Y);
extern void RedrawMapColumnRange(int FirstColumn, int LastColumn);
extern uint8_t NEAR IsProjectedMapRangeVisible(int FirstColumn, int LastColumn, int LowerRow, int UpperRow,
                                               int LowerBoundHeight, int UpperBoundHeight);
extern uint8_t IsMapTileVisible(int TileX, int TileY);
extern void ReadRenderState(void *StateFile);
extern void WriteRenderState(void *StateFile);

#endif
