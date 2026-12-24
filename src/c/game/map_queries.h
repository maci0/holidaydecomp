/* map_queries.h: routines of DUMMY.PAS the C calls. */
#ifndef MAP_QUERIES_H
#define MAP_QUERIES_H

#include "types.h"
#include "vcl.h"

/* DUMMY.TDummyForm. */
typedef struct TDummyForm {
    TFormFields Form;
    void *Bild;        /* TImage */
    void *CloseBitmap; /* TBitmap */
} TDummyForm;

extern void InitializeDummyCloseImage(TDummyForm *FormStorage);
extern void ReleaseDummyCloseImage(TDummyForm *FormStorage);
extern uint16_t ReadBoundedActorTileState(uint16_t LayerIndex, int TileY, int TileX);
extern uint16_t ReadBoundedMaxCellHeight(int TileX, int TileY);
extern int ReadBoundedStructureTileKind(int TileX, int TileY);
extern int ReadBoundedTerrainBaseKind(int TileX, int TileY);
extern int ReadBoundedTerrainSlopeKind(int TileX, int TileY);
extern int ReadBoundedTileOwnerId(int TileX, int TileY);
extern int ReadBoundedTileVisualVariant(int TileX, int TileY);
extern uint8_t RandomRollBelowThreshold(int32_t Threshold);

#endif
