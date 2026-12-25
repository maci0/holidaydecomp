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
extern void RedrawBottomMapRows(int RowCount);
extern void RedrawTopMapRows(int RowCount);
extern void RedrawMapColumnRange(int FirstColumn, int LastColumn);
extern uint8_t NEAR IsProjectedMapRangeVisible(int FirstColumn, int LastColumn, int LowerRow, int UpperRow,
                                               int LowerBoundHeight, int UpperBoundHeight);
extern uint8_t IsMapTileVisible(int TileX, int TileY);
/* the renderer's working state, saved with a game (MAP) */
extern uint16_t NEAR RenderSpanWidth,
    NEAR RenderHalfWidth; /* the sprite's part in the column; its gap to the tile's edge */
extern int16_t NEAR RenderObjectElevation;
extern uint16_t NEAR RenderRowParity; /* 1: the row shows the right halves of its tiles in this column */
extern int16_t NEAR RenderColumnParity, NEAR RenderExtraRowIndex, NEAR RenderColumnIndex;
extern uint16_t NEAR RenderScreenX;
extern int16_t NEAR RenderScreenY, NEAR RenderDestinationY, NEAR RenderLimitY;
extern int16_t NEAR RenderWorldX, NEAR RenderWorldY;
extern uint8_t NEAR RenderGroundMaskPending, NEAR RenderTerrainElevation, NEAR RenderSlopeKind;
extern uint8_t NEAR RenderGroundKind, NEAR RenderStructureKind, NEAR RenderTileVariant;
extern void ReadRenderState(void *StateFile);
extern void WriteRenderState(void *StateFile);

extern uint8_t RotateTileKindAndFrame(uint8_t *Kind, uint8_t Frame);

#ifdef HD
extern int NEAR HDMapWidth, NEAR HDMapHeight, NEAR HDColumnInset, NEAR HDRowInset, NEAR HDLastColumn;
extern void HDColumnOrigin(int Column, int Parity, int16_t *X, int16_t *Y);
extern void RefreshMapAtlasHandles(void);
#endif

#endif
