/* map_render.h: routines of DARSTELL.PAS the C calls. */
#ifndef MAP_RENDER_H
#define MAP_RENDER_H

#include "types.h"

extern void DrawActiveModeButton(int8_t ButtonIndex);
extern void DrawInactiveModeButtons(int8_t ButtonIndex);
extern uint8_t GetViewCornerHeight(int X, int Y);
extern void NEAR RenderMapColumns(int First, int Last, int Shift);
extern void RedrawMapRect(uint16_t X, uint16_t Y, uint16_t W, uint16_t H);
extern uint8_t IsMapPointVisible(int X, int Y);
extern void RenderFullMapView(void);
extern void LoadRenderTablesFromFile(void);
extern void AllocateAndLoadRenderTables(void);
extern void FreeRenderTables(void);

#endif
