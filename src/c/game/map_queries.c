/* DUMMY.PAS: bounded map readers. Maps are 251 x 251 byte grids indexed [X][Y];
   valid tiles are 1..249 (LastMapTileIndex = 250).
   RandomRollBelowThreshold calls System.Random, which `{$L}` cannot link
   ("Invalid EXTRN definition"), so it and ReadBoundedActorTileState before it are spliced. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "ui/game_over.h"
#include "game/map_queries.h"

#define IN_MAP(X, Y) ((X) > 0 && (X) < 250 && (Y) > 0 && (Y) < 250)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003c01 */
/* FRAME 256 */
void InitializeDummyCloseImage(TDummyForm *FormStorage)
{
    struct {
        uint8_t Temp[252];
        uint8_t *Bild;
    } L; /* Delphi frame: string temporary [bp-0x100], with-temporary [bp-4] inside it */
    FormStorage->CloseBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT); /* CloseBitmap */
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x3BF7)); /* close.bmp; offset copied from the original */
    TGraphic__LoadFromFile(L.Temp, FormStorage->CloseBitmap);
    L.Bild = FormStorage->Bild;
    TControl__SetHeight(16, L.Bild);
    TControl__SetWidth(16, L.Bild);
    TControl__SetTop(0, L.Bild);
    TControl__SetLeft(0, L.Bild);
    TCanvas__Draw(0, 0, *(TObject *)&FormStorage->CloseBitmap, TImage__GetCanvas(L.Bild));
    TControl__SetHeight(0, FormStorage);
    TControl__SetWidth(16, FormStorage);
    TControl__SetTop(0, FormStorage);
    TControl__SetLeft(0, FormStorage);
    TForm__Show(FormStorage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003cec */
void ReleaseDummyCloseImage(TDummyForm *FormStorage)
{
    TObject__Free(FormStorage->CloseBitmap);
    TForm__Hide(FormStorage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003d0c */
void TDummyForm__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self)
{
    if (EndingFormPtr->Form.Visible != 0)
        TSchlussform__FormKeyDown(Sender, Key, Shift, EndingFormPtr);
    else
        THintergrund__FormKeyDown(Sender, Key, Shift, BackgroundFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003d54 */
uint16_t ReadBoundedActorTileState(uint16_t LayerIndex, int TileY, int TileX)
{
    uint16_t Result;
    if (IN_MAP(TileX, TileY)) {
        _DX = TileY;
        _AX = TileX * 251;
        Result = *(ActorTileStateMaps[LayerIndex] + _AX + _DX);
    } else {
        Result = 0;
    }
    return Result;
}

/* ADDRESS: MAIN 0x00003d9e */
/* FRAME 10 */
uint8_t RandomRollBelowThreshold(int32_t Threshold)
{
    uint8_t Result;
    if ((int32_t)(uint16_t)(Random(65000) + 1) >= Threshold)
        _AL = 0;
    else
        _AL = 1;
    Result = _AL;
    return Result;
}
#endif

/* ADDRESS: MAIN 0x00003dc9 */
int ReadBoundedStructureTileKind(int TileX, int TileY)
{
    int Result;
    if (IN_MAP(TileX, TileY)) {
        Result = StructureTileKindMap[TileX][TileY];
    } else
        Result = 255;
    return Result;
}

/* ADDRESS: MAIN 0x00003e0d */
int ReadBoundedTerrainBaseKind(int TileX, int TileY)
{
    int Result;
    if (IN_MAP(TileX, TileY)) {
        Result = TerrainBaseKindMap[TileX][TileY];
    } else
        Result = 2;
    return Result;
}

/* ADDRESS: MAIN 0x00003e51 */
uint16_t ReadBoundedMaxCellHeight(int TileX, int TileY)
{
    uint16_t Result;
    if (IN_MAP(TileX, TileY))
        Result = GetMaxCellHeight(TileX, TileY);
    else {
        Result = 0;
    }
    return Result;
}

/* ADDRESS: MAIN 0x00003e8d */
int ReadBoundedTerrainSlopeKind(int TileX, int TileY)
{
    int Result;
    if (IN_MAP(TileX, TileY)) {
        Result = TerrainSlopeKindMap[TileX][TileY];
    } else
        Result = 16;
    return Result;
}

/* ADDRESS: MAIN 0x00003ed1 */
int ReadBoundedTileVisualVariant(int TileX, int TileY)
{
    int Result;
    if (IN_MAP(TileX, TileY)) {
        Result = TileVisualVariantMap[TileX][TileY];
    } else {
        Result = 0;
    }
    return Result;
}

/* ADDRESS: MAIN 0x00003f15 */
int ReadBoundedTileOwnerId(int TileX, int TileY)
{
    int Result;
    if (IN_MAP(TileX, TileY)) {
        Result = TileOwnerIdMap[TileX][TileY];
    } else {
        Result = 0;
    }
    return Result;
}
