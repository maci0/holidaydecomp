/* UBERMENU.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/build_menu.h"
#include "game/game_data.h"
#include "game/map_queries.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "game/world_objects.h"
#include "ui/top_menu.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100123 */
void RefreshMenu(void)
{
    if (MenuState->Form.Visible != 0) {
        DrawMenuRows(MenuMode);
        TControl__Refresh(MenuState->bild);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010014c */
void TMenuRepairButton__Activate(void *Self)
{
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        RepairBuilding((TObject)MenuEntries[MenuSelectedIndex], 1);
        DrawMenuRows(MenuMode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010017f */
/* FRAME 4 */
void TMenuLocateButton__Activate(void *Self)
{
    if (MenuSelectedIndex <= MenuLastEntryIndex)
        RecenterMainMapViewport(MenuEntries[MenuSelectedIndex]->TileX, MenuEntries[MenuSelectedIndex]->TileY,
                                MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001001b2 */
/* FRAME 4 */
void TMenuDecreaseButton__Activate(void *Self)
{
    struct {
        TMenuEntryView *Entry;
    } L; /* with Entries^[Selected]^ */
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        _AX = MenuMode;
        if (_AX == 0 || _AX == 1) {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Building.UnitFee = StepFeeDown(L.Entry->u.Building.UnitFee);
        } else {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Category.CategoryPrice = StepPriceDown(L.Entry->u.Category.CategoryPrice);
        }
        DrawMenuRows(MenuMode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100235 */
/* FRAME 4 */
void TMenuIncreaseButton__Activate(void *Self)
{
    struct {
        TMenuEntryView *Entry;
    } L; /* with Entries^[Selected]^ */
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        _AX = MenuMode;
        if (_AX == 0 || _AX == 1) {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Building.UnitFee = StepFeeUp(L.Entry->u.Building.UnitFee);
        } else {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Category.CategoryPrice = StepPriceUp(L.Entry->u.Category.CategoryPrice, L.Entry->BuildingKind);
        }
        DrawMenuRows(MenuMode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001002bc */
void TMenuCloseButton__Activate(void *Self)
{
    HideMenu(MenuWindowOffset);
    ReleaseMenuResources(MenuWindowOffset);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100be9 */
void TMenuScrollBar__Activate(void *Self)
{
    DrawMenuRows(MenuMode);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100e8b */
void MenuControlNoOp(void *UnusedReceiver)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100e92 */
void HideMenu(void *Window)
{
    TForm__Hide(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00102a82 */
uint8_t CanPlaceConstructionCrossingTile(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if (ReadBoundedTerrainBaseKind(TileX, TileY) == 3 || ReadBoundedTerrainBaseKind(TileX, TileY) == 2) /* Water */
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 0 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 1 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 2 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 3)
            Result = 1;
        else
            Result = 0;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103195 */
void BeginConstructionLineDrag(void)
{
    UpdateHoveredMapTile();
    if (IsValidPackedMapPoint(HoveredTilePosition)) {
        DragPreviewStartX = HoveredTileX;
        DragPreviewStartY = HoveredTileY;
        DragPreviewEndX = HoveredTileX;
        DragPreviewEndY = HoveredTileY;
        DragPreviewActiveFlag = 1;
        DragStartTerrainKind = ReadBoundedTerrainBaseKind(HoveredTileX, HoveredTileY);
        DragStartSlopeKind = ReadBoundedTerrainSlopeKind(HoveredTileX, HoveredTileY);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001031ed */
/* FRAME 4 */
void PlaceSelectedConstructionLine(void)
{
    int32_t LastPoint;
    if (DragPreviewActiveFlag != 0)
        TryPlaceConstructionLine(DragPreviewStartY, DragPreviewStartX, DragPreviewEndY, DragPreviewEndX,
                                 (uint8_t *)&LastPoint, 1);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103c3c */
void WriteConstructionDragState(void *Stream)
{
    BlockWrite(Stream, &DragStartTerrainKind, 1, 0);
    BlockWrite(Stream, &DragStartSlopeKind, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103c6d */
void ReadConstructionDragState(void *Stream)
{
    BlockRead(Stream, &DragStartTerrainKind, 1, 0);
    BlockRead(Stream, &DragStartSlopeKind, 1, 0);
}
#endif
