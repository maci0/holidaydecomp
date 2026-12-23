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
#include "game/sound.h"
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0010202b */
#define ACTIVATE(Button) VMT_METHOD(TPlainMethod, Self->Button.Control, 0x08)(&Self->Button)
#ifdef ENGLISH
#define RESET_MENU_SELECTION() (MenuState->ScrollBar.Value = 0, MenuSelectedIndex = 0)
#define MENU_SCROLL_VALUE(Left, Right) MaxInt32(0, MinInt32(Left, Right))
#else
#define RESET_MENU_SELECTION() ((void)0)
#define MENU_SCROLL_VALUE(Left, Right) MinInt32(Left, Right)
#endif
void Tumenuform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, Tumenuform *Self)
{
    if (Shift == 0 || Shift == 1) {
        _AX = *Key;
        if (_AX == 27 || _AX == 32) { /* Escape, Space */
            HideMenu(Self);
        } else if (_AX == 'R') {
            ACTIVATE(RepairButton);
            TControl__Refresh(Self->bild);
        } else if (_AX == 37) { /* Left */
            if (MenuMode == 0)
                MenuMode = 11;
            else
                MenuMode--;
            if (MenuMode == 7)
                MenuMode = 6;
            RESET_MENU_SELECTION();
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 39) { /* Right */
            if (MenuMode == 11)
                MenuMode = 0;
            else
                MenuMode++;
            if (MenuMode == 7)
                MenuMode = 8;
            RESET_MENU_SELECTION();
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 38) { /* Up */
            if (MenuSelectedIndex > 0)
                MenuSelectedIndex--;
            DrawMenuModeHeader(MenuMode);
            if ((int32_t)MenuSelectedIndex > MenuState->ScrollBar.Value) {
                MenuState->ScrollBar.Value =
                    MENU_SCROLL_VALUE((int32_t)MenuSelectedIndex, (int32_t)(MenuLastEntryIndex - 11));
                VMT_METHOD(TDrawMethod, MenuState->ScrollBar.Control, 0x14)(*(TObject *)&MenuState->bild,
                                                                            &MenuState->ScrollBar);
            }
            DrawMenuRows(MenuSelectedIndex);
            TControl__Refresh(Self->bild);
        } else if (_AX == 40) { /* Down */
            if (MenuSelectedIndex < MenuLastEntryIndex)
                MenuSelectedIndex++;
            DrawMenuModeHeader(MenuMode);
            if (MenuSelectedIndex >= 11) {
                MenuState->ScrollBar.Value =
                    MENU_SCROLL_VALUE((int32_t)(MenuSelectedIndex - 11), (int32_t)MenuLastEntryIndex);
                VMT_METHOD(TDrawMethod, MenuState->ScrollBar.Control, 0x14)(*(TObject *)&MenuState->bild,
                                                                            &MenuState->ScrollBar);
            }
            DrawMenuRows(MenuSelectedIndex);
            TControl__Refresh(Self->bild);
        } else if (_AX == 187 || _AX == 107) { /* plus, keypad plus */
            ACTIVATE(IncreaseButton);
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 189 || _AX == 109) { /* minus, keypad minus */
            ACTIVATE(DecreaseButton);
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 13) { /* Enter */
            ACTIVATE(LocateButton);
            TControl__Refresh(Self->bild);
        }
    } else if (Shift == 2 && *Key == 115) { /* Alt+F4 */
        *Key = 255;
        HideMenu(Self);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001022be */
/* FRAME 2 */
uint16_t NEAR GetConstructionBankOffset(uint16_t TileX, uint16_t TileY)
{
    uint16_t Result;
    switch (ReadBoundedTerrainBaseKind(TileX, TileY)) {
        case 0: /* sand */
            Result = 0;
            break;
        case 1: /* grass */
            Result = 15;
            break;
        case 2: /* water */
            Result = 95;
            break;
        case 3:
            Result = 95;
            break;
        case 4: /* grass and sand */
        case 5:
            Result = 30;
            break;
        default:
            Result = 0;
            break;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010261a */
/* FRAME 6 */
uint16_t NEAR SelectConstructionCrossingTile(uint16_t TileX, uint16_t TileY)
{
    uint16_t Result, UnusedFrameWord, TerrainKind;
    UnusedFrameWord = 0;
    (void)UnusedFrameWord;
    TerrainKind = ReadBoundedTerrainBaseKind(TileX, TileY);
    _AX = ReadBoundedTerrainSlopeKind(TileX, TileY);
    if (_AX == 16) {
        if (((ReadBoundedTileVisualVariant(TileX + 1, TileY) == 4 ||
              ReadBoundedTileVisualVariant(TileX + 1, TileY) == 0 ||
              ReadBoundedTileVisualVariant(TileX + 1, TileY) == 2) &&
             ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 95 &&
             ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 100) ||
            ((ReadBoundedTileVisualVariant(TileX - 1, TileY) == 4 ||
              ReadBoundedTileVisualVariant(TileX - 1, TileY) == 0 ||
              ReadBoundedTileVisualVariant(TileX - 1, TileY) == 2) &&
             ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 95 &&
             ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 100)) {
            TerrainKind = 99;
            StructureTileKindMap[TileX][TileY] = 52;
            TileVisualVariantMap[TileX][TileY] = 4;
        } else {
            TerrainKind = 100;
            StructureTileKindMap[TileX][TileY] = 52;
            TileVisualVariantMap[TileX][TileY] = 5;
        }
    } else if (_AX == 0) {
        TerrainKind = 95;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 0;
    } else if (_AX == 1) {
        TerrainKind = 96;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 1;
    } else if (_AX == 2) {
        TerrainKind = 97;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 2;
    } else if (_AX == 3) {
        TerrainKind = 98;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 3;
    }
    Result = TerrainKind;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00102831 */
#define KEEP_LINE(OnStartLine)                                                                                         \
    {                                                                                                                  \
        if (OnStartLine)                                                                                               \
            Result = 1;                                                                                                \
        else                                                                                                           \
            Result = 0;                                                                                                \
    }
/* FRAME 2 */
uint8_t CanExtendConstructionDragLine(uint16_t TileX, uint16_t TileY)
{ /* on a slope or a bridge the line keeps the row or column it started in */
    uint8_t Result;
    if ((ReadBoundedStructureTileKind(TileX, TileY) == 255 || ReadBoundedStructureTileKind(TileX, TileY) == 12) &&
        ReadBoundedTerrainBaseKind(TileX, TileY) != 3 && ReadBoundedTerrainBaseKind(TileX, TileY) != 2 &&
        (DragStartTerrainKind == 0 || DragStartTerrainKind == 1 || DragStartTerrainKind == 4 ||
         DragStartTerrainKind == 5 || (DragStartTerrainKind >= 10 && DragStartTerrainKind <= 58) ||
         (DragStartTerrainKind >= 59 && DragStartTerrainKind <= 62))) {
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) != 16) {
            _AX = ReadBoundedTerrainSlopeKind(TileX, TileY);
            if (_AX == 0)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 1)
                KEEP_LINE(DragPreviewStartX == TileX)
            else if (_AX == 2)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 3)
                KEEP_LINE(DragPreviewStartX == TileX)
            else
                Result = 0;
        } else if (ReadBoundedTerrainBaseKind(TileX, TileY) >= 58) {
            _AX = ReadBoundedTerrainBaseKind(TileX, TileY);
            if (_AX == 59)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 60)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 61)
                KEEP_LINE(DragPreviewStartX == TileX)
            else if (_AX == 62)
                KEEP_LINE(DragPreviewStartX == TileX)
            else
                Result = 0;
        } else
            Result = 1;
    } else
        Result = 0;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001029d8 */
/* FRAME 2 */
uint8_t CanPlaceConstructionGroundTile(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if ((ReadBoundedStructureTileKind(TileX, TileY) == 255 || ReadBoundedStructureTileKind(TileX, TileY) == 12) &&
        ReadBoundedTerrainBaseKind(TileX, TileY) != 3 && ReadBoundedTerrainBaseKind(TileX, TileY) != 2) {
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 0 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 1 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 2 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 3)
            Result = 1;
        else
            Result = 0;
    } else
        Result = 0;
    return Result;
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
/* ADDRESS: MAIN 0x00102b0c */
void PlaceConstructionGroundTile(uint16_t TileX, uint16_t TileY)
{
    if (CanPlaceConstructionGroundTile(TileX, TileY)) {
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 16) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _CL = SelectConnectedConstructionTile(TileX, TileY);
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 0) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 21;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 1) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 22;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 2) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 23;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 3) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 24;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX + 1, TileY);
            TerrainBaseKindMap[TileX + 1][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX - 1, TileY);
            TerrainBaseKindMap[TileX - 1][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX, TileY + 1);
            MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX, TileY - 1);
            MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) = _CL;
        }
        PrimaryActorTileStateMap[TileX][TileY] = 0xFF;
        SecondaryActorTileStateMap[TileX][TileY] = 0xFF;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00102e6a */
void NEAR PlaceConstructionCrossingTile(uint16_t TileX, uint16_t TileY)
{
    if (CanPlaceConstructionCrossingTile(TileX, TileY)) {
        _CL = SelectConstructionCrossingTile(TileX, TileY);
        TerrainBaseKindMap[TileX][TileY] = _CL;
        PrimaryActorTileStateMap[TileX][TileY] = 0xFF;
        SecondaryActorTileStateMap[TileX][TileY] = 0xFF;
    }
    if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX + 1, TileY);
        TerrainBaseKindMap[TileX + 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX - 1, TileY);
        TerrainBaseKindMap[TileX - 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY + 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY - 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) = _CL;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010302a */
void RefreshAdjacentConstructionTiles(uint16_t TileX, uint16_t TileY)
{
    if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX + 1, TileY);
        TerrainBaseKindMap[TileX + 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX - 1, TileY);
        TerrainBaseKindMap[TileX - 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY + 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY - 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) = _CL;
    }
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
    TPoint LastPoint;
    if (DragPreviewActiveFlag != 0)
        TryPlaceConstructionLine(DragPreviewStartY, DragPreviewStartX, DragPreviewEndY, DragPreviewEndX, &LastPoint, 1);
}
#endif

#define LINE_IS_WIDE() RIGHT_FIRST(_CX, __abs__(DISTANCE(StartX, EndX)), >, __abs__(DISTANCE(StartY, EndY)))
#define PLACE_LINE(CanPlace, Place, Tile, Last, Within, Step)                                                          \
    for (;;) {                                                                                                         \
        if (!(CanPlace(TileX, TileY) && (Within)))                                                                     \
            break;                                                                                                     \
        if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FIRST_ROAD_TERRAIN ||                                          \
             ReadBoundedTerrainBaseKind(TileX, TileY) > LAST_RIVER_BRIDGE_TERRAIN) &&                                  \
            (ReadBoundedTileOwnerId(TileX, TileY) == 0 ||                                                              \
             RIGHT_FIRST(_DX, Owner, ==, ReadBoundedTileOwnerId(TileX, TileY)))) {                                     \
            if (TileOwnerIdMap[TileX][TileY] == 0)                                                                     \
                (*NewlyOwnedTileCount)++;                                                                              \
            Place(TileX, TileY);                                                                                       \
            TileOwnerIdMap[TileX][TileY] = Owner;                                                                      \
            Changed = 1;                                                                                               \
        }                                                                                                              \
        *Last = Tile;                                                                                                  \
        Tile Step;                                                                                                     \
    }
#define FIND_CROSSING_END(Tile, Within, Step, Back)                                                                    \
    for (;;) {                                                                                                         \
        if (!(CanPlaceConstructionCrossingTile(TileX, TileY) && (Within)))                                             \
            break;                                                                                                     \
        Tile Step;                                                                                                     \
    }                                                                                                                  \
    Tile Back

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103216 */
/* FRAME 8 */
uint8_t TryPlaceOwnedTileLine(uint8_t Owner, uint8_t StartX, uint8_t StartY, uint8_t EndX, uint8_t EndY, uint8_t *LastX,
                              uint8_t *LastY, int32_t *NewlyOwnedTileCount)
{
    uint8_t Result, TileX, TileY, Changed;
    int StartSlopeKind, EndSlopeKind;
    *NewlyOwnedTileCount = 0;
    ActorFrameEnabled = 0;
    Changed = 0;
    DragPreviewStartX = StartX;
    DragPreviewStartY = StartY;
    if (DragStartTerrainKind != WATER_TERRAIN && DragStartTerrainKind != 3) {
        if (CanExtendConstructionDragLine(StartX, StartY)) {
            TileX = StartX;
            TileY = StartY;
            if (LINE_IS_WIDE()) {
                *LastY = StartY;
                if (StartX < EndX)
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileX, LastX, TileX <= EndX,
                               ++)
                else
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileX, LastX, TileX >= EndX,
                               --)
            } else {
                *LastX = StartX;
                if (StartY < EndY)
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileY, LastY, TileY <= EndY,
                               ++)
                else
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileY, LastY, TileY >= EndY,
                               --)
            }
        }
    } else {
        TileX = StartX;
        TileY = StartY;
        if (LINE_IS_WIDE()) {
            if (StartX < EndX) {
                FIND_CROSSING_END(TileX, TileX <= EndX, ++, --);
            } else {
                FIND_CROSSING_END(TileX, TileX >= EndX, --, ++);
            }
        } else if (StartY < EndY) {
            FIND_CROSSING_END(TileY, TileY <= EndY, ++, --);
        } else {
            FIND_CROSSING_END(TileY, TileY >= EndY, --, ++);
        }
        StartSlopeKind = ReadBoundedTerrainSlopeKind(StartX, StartY);
        EndSlopeKind = ReadBoundedTerrainSlopeKind(TileX, TileY);
        Changed = 0;
        if ((StartSlopeKind == 0 && EndSlopeKind == 2) || (StartSlopeKind == 2 && EndSlopeKind == 0) ||
            (StartSlopeKind == 1 && EndSlopeKind == 3) || (StartSlopeKind == 3 && EndSlopeKind == 1))
            if (CanPlaceConstructionCrossingTile(StartX, StartY)) {
                TileX = StartX;
                TileY = StartY;
                if (LINE_IS_WIDE()) {
                    *LastY = StartY;
                    if (StartX < EndX)
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileX, LastX,
                                   TileX <= EndX, ++)
                    else
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileX, LastX,
                                   TileX >= EndX, --)
                } else {
                    *LastX = StartX;
                    if (StartY < EndY)
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileY, LastY,
                                   TileY <= EndY, ++)
                    else
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileY, LastY,
                                   TileY >= EndY, --)
                }
            }
    }
    if (Owner == 1 && Changed)
        PlaySoundEffect(17);
    DragPreviewActiveFlag = 0;
    ActorFrameEnabled = 1;
    Result = Changed;
    return Result;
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
