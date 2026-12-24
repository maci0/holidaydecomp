/* EREIGN.PAS: spliced routines. */
#include "rtl.h"
#include "win16.h"
#include "data.h"
#include "game/map_queries.h"
#include "game/objects.h"
#include "render/graphics.h"
#include "ui/build_menu.h"
#include "ui/top_menu.h"
#include "game/animation.h"
#include "render/map_render.h"
#include "game/sound.h"
#include "game/world_objects.h"
#include "game/events.h"

/* ActiveMapToolMode: 8 to 21 place something on the map, 8 and 21 with an animated pointer in slot 0 */
#define TOOL_POINTER_6 6
#define TOOL_POINTER_7 7
#define TOOL_FIRST_PLACED 8
#define TOOL_LAST_PLACED 21
#define LINE_TOOL 16
#define SABOTAGE_TOOL 21

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00120014 */
#define DEEP_WATER_TERRAIN 3
#define PREVIEW_ACTOR 6
#define INVALID_SPRITE 380 /* the first, by slope kind */
#define DRAG_END_X (int)DragPreviewEndX
#define DRAG_END_Y (int)DragPreviewEndY
#define DRAG_START_X (int)DragPreviewStartX
#define DRAG_START_Y (int)DragPreviewStartY
#define SELECTED_ACTION SabotageActionTable[(int8_t)SelectedSabotageItem]
#define ORIGIN_CELL(Map) Map[PreviewOrigin.X][PreviewOrigin.Y]
#define ON_BUILDING (!IN_SET(TerrainLikeStructureKinds, ORIGIN_CELL(StructureTileKindMap)))
#define SHOW_PREVIEW(ShownX, ShownY, FirstSprite)                                                                      \
    _DX = ShownX;                                                                                                      \
    Slots[L.SlotIndex].TileX = _DX;                                                                                    \
    _DX = ShownY;                                                                                                      \
    Slots[L.SlotIndex].TileY = _DX;                                                                                    \
    Slots[L.SlotIndex].PixelOffsetX = 0;                                                                               \
    Slots[L.SlotIndex].PixelOffsetY = 0;                                                                               \
    Slots[L.SlotIndex].UnusedSlotFlag = 1;                                                                             \
    Slots[L.SlotIndex].SkipOcclusionAndTileCleanup = 1;                                                                \
    _DX = FirstSprite(GetRotatedSlopeKind(ShownX, ShownY));                                                            \
    Slots[L.SlotIndex].SpriteIndex = _DX;                                                                              \
    ToolPreviewTile.X = Slots[L.SlotIndex].TileX;                                                                      \
    ToolPreviewTile.Y = Slots[L.SlotIndex].TileY;                                                                      \
    Slots[L.SlotIndex].Visible = 1;                                                                                    \
    Slots[L.SlotIndex].Kind = PREVIEW_ACTOR;                                                                           \
    SaveActorBackgroundForDrawing(L.SlotIndex);                                                                        \
    ToolPreviewActorCount++
#define VALID_SPRITE(Slope) RIGHT_FIRST(_DX, ConstructionPreviewSprites, +, Slope)
#define BLOCKED_SPRITE(Slope) ((Slope) + INVALID_SPRITE)
#define EVERY_TILE(X, Y) 1
#define FREE_TILE(X, Y)                                                                                                \
    (ReadBoundedStructureTileKind(X, Y) == 255 || ReadBoundedStructureTileKind(X, Y) == PALM_TREE_TILE_KIND)
/* the tiles from the drag's start on, Step along the axis until Passed or a tile that cannot take the line */
#define PREVIEW_LINE(CanPlace, Shown, Scan, Start, X, Y, Within, Step)                                                 \
    Scan = Start;                                                                                                      \
    for (;;) {                                                                                                         \
        if (!(CanPlace(X, Y) == 1 && Scan Within))                                                                     \
            break;                                                                                                     \
        if (Shown(X, Y)) {                                                                                             \
            L.SlotIndex = ToolPreviewActorCount + 1;                                                                   \
            SHOW_PREVIEW(X, Y, VALID_SPRITE);                                                                          \
        }                                                                                                              \
        Scan Step;                                                                                                     \
    }
#define PREVIEW_DRAG(CanPlace, Shown)                                                                                  \
    if (RIGHT_FIRST(_CX, INT_ABS(DRAG_END_X - DRAG_START_X), >, INT_ABS(DRAG_END_Y - DRAG_START_Y))) {                 \
        if (DRAG_START_X < DRAG_END_X) {                                                                               \
            PREVIEW_LINE(CanPlace, Shown, L.ScanX, DRAG_START_X, L.ScanX, DRAG_START_Y, <= DRAG_END_X, ++)             \
        } else {                                                                                                       \
            PREVIEW_LINE(CanPlace, Shown, L.ScanX, DRAG_START_X, L.ScanX, DRAG_START_Y, >= DRAG_END_X, --)             \
        }                                                                                                              \
    } else if (DRAG_START_Y < DRAG_END_Y) {                                                                            \
        PREVIEW_LINE(CanPlace, Shown, L.ScanY, DRAG_START_Y, DRAG_START_X, L.ScanY, <= DRAG_END_Y, ++)                 \
    } else {                                                                                                           \
        PREVIEW_LINE(CanPlace, Shown, L.ScanY, DRAG_START_Y, DRAG_START_X, L.ScanY, >= DRAG_END_Y, --)                 \
    }
#define PREVIEW_FOOTPRINT_TILE                                                                                         \
    if (L.Invalid == 0) {                                                                                              \
        SHOW_PREVIEW(PreviewOrigin.X + L.ScanX, PreviewOrigin.Y + L.ScanY, VALID_SPRITE);                              \
        ARM_ENDS();                                                                                                    \
    } else {                                                                                                           \
        SHOW_PREVIEW(PreviewOrigin.X + L.ScanX, PreviewOrigin.Y + L.ScanY, BLOCKED_SPRITE);                            \
    }
/* FRAME 18 */
/* NEGATED COMPARE */
/* IF CHAIN */
void UpdateConstructionPreview(void)
{
    struct {
        int LastY, LastX, AllowedKindIndex;
        uint8_t Unused, Invalid;
        int32_t Cost;
        int SlotIndex, ScanY, ScanX;
    } L;
    if (ActiveMapToolMode == LINE_TOOL && DragPreviewActiveFlag == 1) {
        ToolPreviewActorCount = 0;
        DragPreviewEndX = HoveredTileX;
        DragPreviewEndY = HoveredTileY;
        if (DragStartTerrainKind != WATER_TERRAIN && DragStartTerrainKind != DEEP_WATER_TERRAIN) {
            PREVIEW_DRAG(CanExtendConstructionDragLine, FREE_TILE)
        } else {
            PREVIEW_DRAG(CanPlaceConstructionCrossingTile, EVERY_TILE)
        }
        return;
    }
    PreviewOrigin.X = HoveredTileX;
    PreviewOrigin.Y = HoveredTileY;
    if (PreviewOrigin.X < 0)
        PreviewOrigin.X = 0;
    if (PreviewOrigin.Y < 0)
        PreviewOrigin.Y = 0;
    if (PreviewOrigin.X > LAST_MAP_TILE)
        PreviewOrigin.X = LAST_MAP_TILE;
    if (PreviewOrigin.Y > LAST_MAP_TILE)
        PreviewOrigin.Y = LAST_MAP_TILE;
    if (ActiveMapToolMode == TOOL_FIRST_PLACED || ActiveMapToolMode == SABOTAGE_TOOL)
        if (ReadBoundedStructureTileKind(HoveredTileX, HoveredTileY) < 255 &&
            ReadBoundedStructureTileKind(HoveredTileX, HoveredTileY) != PALM_TREE_TILE_KIND) {
            NormalizeMapPoint(HoveredTilePosition, &PreviewOrigin);
            PreviewKindStorage = ReadBoundedStructureTileKind(PreviewOrigin.X, PreviewOrigin.Y);
        }
    ToolPreviewActorCount = 0;
    L.Invalid = 0;
    if (ActiveMapToolMode != TOOL_FIRST_PLACED && ActiveMapToolMode != LINE_TOOL &&
        ActiveMapToolMode != SABOTAGE_TOOL) {
        PreviewKindStorage = SelectedConstructionKindWord;
        if (ValidateTilePlacement(PreviewOrigin.X, PreviewOrigin.Y, (uint8_t)PreviewKindStorage, 1, &L.Cost) == 0)
            L.Invalid = 0;
        else
            L.Invalid = 1;
    } else if (ActiveMapToolMode == LINE_TOOL) {
        PreviewKindStorage = 0;
        if (IsValidPackedMapPoint(POINT_BITS(PreviewOrigin))) {
            if ((CanPlaceConstructionCrossingTile(PreviewOrigin.X, PreviewOrigin.Y) ||
                 CanPlaceConstructionGroundTile(PreviewOrigin.X, PreviewOrigin.Y)) &&
                GetActorBalance(1) >= LinePlacementCost) {
                if (ORIGIN_CELL(TerrainBaseKindMap) >= FIRST_RIVER_BRIDGE_TERRAIN &&
                    ORIGIN_CELL(TerrainBaseKindMap) <= LAST_RIVER_TERRAIN)
                    L.Invalid = !IN_SET(RestrictedLineTerrainKinds, ORIGIN_CELL(TerrainBaseKindMap));
                else
                    L.Invalid = 0;
            } else
                L.Invalid = 1;
        } else
            L.Invalid = 1;
    } else if (ActiveMapToolMode == SABOTAGE_TOOL) {
        L.Invalid = 1;
        if (IsValidPackedMapPoint(POINT_BITS(PreviewOrigin)))
            if (ORIGIN_CELL(TileOwnerIdMap) != 1) {
                if ((_AL = 1, _AL) /* as in the original */ && LONG_GREATER(GetActorBalance(1), SELECTED_ACTION.Cost))
                    goto ShowFootprint;
                switch ((int8_t)SelectedSabotageItem) {
                    case SABOTAGE_PIRANHAS:
                        if (ON_BUILDING) {
                            L.AllowedKindIndex = 0;
                            for (;;) {
                                if (L.AllowedKindIndex > 5)
                                    break;
                                if (WORD_RIGHT_FIRST(_CX, ORIGIN_CELL(StructureTileKindMap), ==,
                                                     FAR_CELL(uint16_t, &SELECTED_ACTION.AllowedBuildingKinds, 0,
                                                              L.AllowedKindIndex, _DX))) {
                                    L.AllowedKindIndex = 5;
                                    L.Invalid = 0;
                                }
                                L.AllowedKindIndex++;
                            }
                        }
                        break;
                    case SABOTAGE_SHARK_DIVER:
                        if (ORIGIN_CELL(TerrainSlopeKindMap) == FLAT_SLOPE &&
                            ORIGIN_CELL(TerrainBaseKindMap) == WATER_TERRAIN)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_BOMB:
                        if (ON_BUILDING)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_STINK_BOMB:
                        if (ON_BUILDING)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_RATS:
                        if (ON_BUILDING)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_RUNWAY_SOAP:
                        if (ON_BUILDING && PlacementRules[ORIGIN_CELL(StructureTileKindMap)].ClassID == 9)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_CONSTRUCTION_DELAY:
                        if (ORIGIN_CELL(StructureTileKindMap) == CONSTRUCTION_SITE)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_SMEAR_CAMPAIGN:
                        if (ON_BUILDING)
                            L.Invalid = 0;
                        break;
                    case SABOTAGE_ROAD:
                        if (ORIGIN_CELL(TerrainBaseKindMap) >= FIRST_ROAD_TERRAIN &&
                            ORIGIN_CELL(TerrainBaseKindMap) <= LAST_RIVER_BRIDGE_TERRAIN)
                            L.Invalid = 0;
                        break;
                }
            }
    }
ShowFootprint:
    L.LastX = Footprints[PreviewKindStorage].Width - 1;
    L.ScanX = 0;
    if (L.ScanX <= L.LastX)
        for (;; L.ScanX++) {
            L.LastY = Footprints[PreviewKindStorage].Height - 1;
            L.ScanY = 0;
            if (L.ScanY <= L.LastY)
                for (;; L.ScanY++) {
                    L.SlotIndex = RIGHT_FIRST(_DX, L.ScanY + 1, +,
                                              (uint16_t)Footprints[PreviewKindStorage].Height * (uint16_t)L.ScanX);
                    _AX = ActiveMapToolMode;
                    if (_AX == TOOL_FIRST_PLACED || _AX == SABOTAGE_TOOL) {
                        if (ON_BUILDING) {
                            PREVIEW_FOOTPRINT_TILE
                        } else {
                            /* leaves both loops */
                            L.ScanX = Footprints[PreviewKindStorage].Width - 1;
                            L.ScanY = Footprints[PreviewKindStorage].Height - 1;
                        }
                    } else {
                        PREVIEW_FOOTPRINT_TILE
                    }
                    if (L.ScanY == L.LastY)
                        break;
                }
            if (L.ScanX == L.LastX)
                break;
        }
}
#undef DRAG_END_X
#undef DRAG_END_Y
#undef DRAG_START_X
#undef DRAG_START_Y
#undef SELECTED_ACTION
#undef SHOW_PREVIEW
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0012124f */
#define COLUMN_BIAS 1000 /* keeps the halved column positive */
#define SLOT_VIEW_X(Index) (Slots[Index].TileX - ViewportOriginX)
#define SLOT_VIEW_Y(Index) (Slots[Index].TileY - ViewportOriginY)
#define PROJECT_PREVIEW(Index, Bias)                                                                                   \
    ProjectedTileColumn = (int)(RIGHT_FIRST(_DX, SLOT_VIEW_X(Index), -, SLOT_VIEW_Y(Index)) + (Bias)) / 2 - 500;       \
    ProjectedTileRow = RIGHT_FIRST(_DX, SLOT_VIEW_X(Index), +, SLOT_VIEW_Y(Index));                                    \
    ToolPreviewTile.X = Slots[Index].TileX;                                                                            \
    ToolPreviewTile.Y = Slots[Index].TileY;                                                                            \
    Slots[Index].Visible = 1
#define PLACE_POINTER(OffsetX, OffsetY)                                                                                \
    Slots[0].TileX = HoveredTileX;                                                                                     \
    Slots[0].TileY = HoveredTileY;                                                                                     \
    Slots[0].PixelOffsetX = OffsetX;                                                                                   \
    Slots[0].PixelOffsetY = OffsetY;                                                                                   \
    Slots[0].UnusedSlotFlag = 1;                                                                                       \
    Slots[0].SkipOcclusionAndTileCleanup = 1;                                                                          \
    ToolPreviewFrame++
/* IF CHAIN */
void UpdateMapToolPreview(void)
{
    _AX = ActiveMapToolMode;
    if (_AX == TOOL_POINTER_6 || _AX == TOOL_POINTER_7) {
        ReadCursorMapCellAbovePointer(&HoveredTileX);
        Slots[0].Kind = 0;
        ToolPreviewActorCount = 0;
        PLACE_POINTER(25, 6);
        if (ToolPreviewFrame > 7)
            ToolPreviewFrame = 0;
        _AX = ActiveMapToolMode;
        if (_AX == TOOL_POINTER_6) {
            Slots[0].SpriteIndex = ToolPreviewFrame + 16;
            Slots[0].Kind = 14;
        } else if (_AX == TOOL_POINTER_7) {
            Slots[0].SpriteIndex = ToolPreviewFrame + 8;
            Slots[0].Kind = 15;
        }
        PROJECT_PREVIEW(0, COLUMN_BIAS);
        SaveActorBackgroundForDrawing(0);
    } else if ((int)_AX >= TOOL_FIRST_PLACED && (int)_AX <= TOOL_LAST_PLACED) {
        ReadCursorMapCell(&HoveredTileX);
        Slots[0].Kind = 0;
        ToolPreviewActorCount = 0;
        UpdateConstructionPreview();
        if (ActiveMapToolMode == TOOL_FIRST_PLACED) {
            Slots[0].Kind = 13;
            PLACE_POINTER(16, 0);
            if (ToolPreviewFrame > 7)
                ToolPreviewFrame = 0;
            Slots[0].SpriteIndex = ToolPreviewFrame + 60;
            PROJECT_PREVIEW(0, COLUMN_BIAS);
            SaveActorBackgroundForDrawing(0);
        }
        if (ActiveMapToolMode == TOOL_LAST_PLACED) {
            Slots[0].Kind = 16;
            PLACE_POINTER(22, 0);
            if (ToolPreviewFrame > 7)
                ToolPreviewFrame = 0;
            Slots[0].SpriteIndex = ToolPreviewFrame + 68;
            PROJECT_PREVIEW(0, -COLUMN_BIAS); /* as in the original */
            SaveActorBackgroundForDrawing(0);
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0012155b */
#define DRAW_PREVIEW(Index, UnusedWord, SourceMode, FirstOcclusion)                                                    \
    DrawSceneSprite(Index, ToolPreviewTile.X, ToolPreviewTile.Y, 0, UnusedWord, SourceMode, FirstOcclusion)
/* FRAME 4 */
/* IF CHAIN */
void RenderMapToolPreview(void)
{
    int ActorIndex, Last;
    _AX = ActiveMapToolMode;
    if (_AX == TOOL_POINTER_6 || _AX == TOOL_POINTER_7) {
        _AX = ActiveMapToolMode;
        if (_AX == TOOL_POINTER_6)
            Slots[0].SpriteIndex = ToolPreviewFrame + 16;
        else if (_AX == TOOL_POINTER_7)
            Slots[0].SpriteIndex = ToolPreviewFrame + 8;
        PROJECT_PREVIEW(0, COLUMN_BIAS);
        DRAW_PREVIEW(0, 5, 2, 1);
    } else if ((int)_AX >= TOOL_FIRST_PLACED && (int)_AX <= TOOL_LAST_PLACED) {
        if (ToolPreviewActorCount != 0) {
            Last = UNFOLDED(ToolPreviewActorCount + 1) - 1;
            ActorIndex = 1;
            if (ActorIndex <= Last) {
                for (;; ActorIndex++) {
                    PROJECT_PREVIEW(ActorIndex, COLUMN_BIAS);
                    DRAW_PREVIEW(ActorIndex, 7, 4, 0);
                    if (ActorIndex == Last)
                        break;
                }
            }
        }
        if (ActiveMapToolMode == TOOL_FIRST_PLACED) {
            Slots[0].SpriteIndex = ToolPreviewFrame + 60;
            PROJECT_PREVIEW(0, COLUMN_BIAS);
            DRAW_PREVIEW(0, 5, 2, 0);
        }
        if (ActiveMapToolMode == TOOL_LAST_PLACED) {
            Slots[0].SpriteIndex = ToolPreviewFrame + 68;
            PROJECT_PREVIEW(0, COLUMN_BIAS);
            DRAW_PREVIEW(0, 5, 2, 0);
        }
    }
}
#undef DRAW_PREVIEW
#undef PROJECT_PREVIEW
#undef PLACE_POINTER
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00121836 */
#define RESTORE_ACTOR_BACKGROUND(Index)                                                                                \
    BitBlt(MainMapCanvasHandle, Slots[Index].ScreenLeft, Slots[Index].ScreenTop, Slots[Index].ScreenWidth,             \
           Slots[Index].ScreenHeight, MapBackgroundDC, Slots[Index].ScreenLeft, Slots[Index].ScreenTop, SRCCOPY)
/* FRAME 4 */
void RestoreObjectBackgroundRects(void)
{
    int SlotIndex, Last;
    if (Slots[0].Kind != 0)
        RESTORE_ACTOR_BACKGROUND(0);
    if (ToolPreviewActorCount != 0) {
        Last = UNFOLDED(ToolPreviewActorCount + 1) - 1;
        SlotIndex = 1;
        if (SlotIndex <= Last) {
            for (;; SlotIndex++) {
                RESTORE_ACTOR_BACKGROUND(SlotIndex);
                if (SlotIndex == Last)
                    break;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00121919 */
/* FRAME 4 */
void RestoreSortedObjectBackgroundRects(void)
{
    int SortedIndex, Last;
    if ((int)VisibleActorCount > 0) {
        Last = VisibleActorCount;
        SortedIndex = 1;
        if (SortedIndex <= Last) {
            for (;; SortedIndex++) {
                RESTORE_ACTOR_BACKGROUND(VisibleActorsPtr[SortedIndex].ActorIndex);
                if (SortedIndex == Last)
                    break;
            }
        }
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00121a25 */
#define STRUCTURE ReadBoundedStructureTileKind(L.Tile.X, L.Tile.Y)
#define VARIANT ReadBoundedTileVisualVariant(L.Tile.X, L.Tile.Y)
#define SPAWN_UNLESS_NEAR(NearY, NearX, Kind)                                                                          \
    if (HasActorSpawnConflict(NearY, NearX, Kind, 0) == 0)                                                             \
    SpawnActorAtPosition(POINT_BITS(L.Tile), Kind)
#define SPAWN_ON_FREE_TILE(Kind)                                                                                       \
    if (HasAnyActorAtTile(L.Tile.Y, L.Tile.X) == 0)                                                                    \
    SpawnActorAtPosition(POINT_BITS(L.Tile), Kind)
#define SET_OFFSET(Column)                                                                                             \
    L.Offset.X = FacingOffsets[MapFacing][Column].X + L.Tile.X;                                                        \
    L.Offset.Y = FacingOffsets[MapFacing][Column].Y + L.Tile.Y
/* FRAME 18 */
/* IF CHAIN */
void SpawnActorsForTileKind(int32_t Position)
{
    struct {
        uint16_t UnusedWord;
        int32_t UnusedLong;
        TPoint Offset, Tile;
        int32_t UnusedLong2;
    } L;
    POINT_BITS(L.Tile) = Position;
    _AX = ReadBoundedStructureTileKind(((TPoint *)&Position)->X, ((TPoint *)&Position)->Y);
    if (_AX == 7) {
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, TENNIS_ACTOR);
    } else if (_AX == 58) {
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 66);
    } else if (_AX == 6) {
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 67);
    } else if (_AX == 73) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            if (Random(2) == 1) {
                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 68);
            } else
                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 69);
        }
    } else if (_AX == 87) {
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 48);
    } else if (_AX == 78) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 49);
        }
    } else if (_AX == 80) {
        if (VARIANT == 0) {
            SET_OFFSET(1);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 50);
        }
    } else if (_AX == 70) {
        if (VARIANT == 0) {
            SET_OFFSET(1);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 52);
        }
    } else if (_AX == 65) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            switch (Random(6)) {
                case 0:
                    SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 71);
                    break;
                case 1:
                    SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 72);
                    break;
                case 2:
                    SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 73);
                    break;
                case 3:
                    SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 74);
                    break;
                case 4:
                    SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 75);
                    break;
                case 5:
                    SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 76);
                    break;
            }
        }
    } else if (_AX == 74) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 59);
        }
    } else if (_AX == 55) {
        if (VARIANT == 0) {
            SET_OFFSET(1);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 60);
        }
    } else if (_AX == 38) {
        if (VARIANT == 0) {
            SET_OFFSET(1);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 61);
        }
    } else if (_AX == 56) {
        if (VARIANT == 0) {
            SET_OFFSET(2);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 62);
        }
    } else if (_AX == 39) {
        if (VARIANT == 0) {
            SET_OFFSET(1);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 64);
        }
    } else if (_AX == 64) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 63);
        }
    } else if (_AX == 32) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 26);
        }
    } else if (_AX == 33) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 27);
        }
    } else if (_AX == 20) {
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 39);
    } else if (_AX == 23) {
        if (ReadBoundedActorTileState(0, L.Tile.Y, L.Tile.X) == 255)
            SpawnActorAtPosition(POINT_BITS(L.Tile), HELICOPTER_ACTOR);
    } else if (_AX == 72) {
        if (VARIANT == 0) {
            SET_OFFSET(0);
            SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 40);
        }
    } else if (_AX == 57) {
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 41);
    } else if (_AX == 69) {
        if (VARIANT == 0) {
            SET_OFFSET(1);
            _AX = Random(4);
            if (_AX == 0) {
                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 28);
            } else if (_AX == 1) {
                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 29);
            } else if (_AX == 2) {
                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 30);
            } else if (_AX == 3) {
                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 31);
            }
        }
    } else if ((int)_AX >= 40 && (int)_AX <= 51) {
        if (Random(35) == 12)
            if (VARIANT == 0) {
                _AX = Random(3);
                if (_AX == 0) {
                    SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 7);
                } else if (_AX == 1) {
                    SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 8);
                } else if (_AX == 2) {
                    SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 9);
                }
            }
    } else if ((int)_AX >= 88 && (int)_AX <= 107) {
        if (Random(30) < 1)
            if (VARIANT == 0) {
                _AX = Random(3);
                if (_AX == 0) {
                    SPAWN_ON_FREE_TILE(34);
                } else if (_AX == 1) {
                    SPAWN_ON_FREE_TILE(35);
                } else if (_AX == 2) {
                    SPAWN_ON_FREE_TILE(36);
                }
            }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00122373 */
#define TERRAIN(TileX, TileY) ReadBoundedTerrainBaseKind(TileX, TileY)
#define SPAWN_AT_VARIANT(Variant, TravelCount, Kind)                                                                   \
    if (VARIANT == (Variant)) {                                                                                        \
        InitialEffectTileTravelCount = TravelCount;                                                                    \
        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, Kind);                                                                   \
    }
#define SPAWN_AT_EITHER_VARIANT(First, Second, TravelCount, Kind)                                                      \
    if (Random(2) == 1) {                                                                                              \
        SPAWN_AT_VARIANT(First, TravelCount, Kind)                                                                     \
    } else                                                                                                             \
        SPAWN_AT_VARIANT(Second, TravelCount, Kind)
/* FRAME 18 */
/* IF CHAIN */
void SpawnWorldAndViewportActors(void)
{
    struct {
        uint16_t Unused[3];
        TPoint Offset;
        TPoint Tile;
        int GridColumn, GridRow;
    } L;
    if (ActorProcessingOptionBytes[1] == 0)
        return;
    L.Tile.X = Random(LAST_MAP_TILE);
    L.Tile.Y = Random(LAST_MAP_TILE);
    if (ReadBoundedTerrainSlopeKind(L.Tile.X, L.Tile.Y) == FLAT_SLOPE && TERRAIN(L.Tile.X, L.Tile.Y) == WATER_TERRAIN &&
        (int)SpawnedSharkCount < 10 && HasActorSpawnConflict(L.Tile.Y, L.Tile.X, SHARK_ACTOR, 0) == 0) {
        SpawnActorAtPosition(POINT_BITS(L.Tile), SHARK_ACTOR);
        SpawnedSharkCount++;
        /* no use: the tile is drawn again below */
        if ((TERRAIN(L.Tile.X + 2, L.Tile.Y) == SAND_TERRAIN || TERRAIN(L.Tile.X - 2, L.Tile.Y) == SAND_TERRAIN ||
             TERRAIN(L.Tile.X, L.Tile.Y + 2) == SAND_TERRAIN || TERRAIN(L.Tile.X, L.Tile.Y - 2) == SAND_TERRAIN) &&
            L.Tile.X > 3)
            L.Tile.X = L.Tile.X - 3;
    }
    L.Tile.X = Random(LAST_MAP_TILE);
    L.Tile.Y = Random(LAST_MAP_TILE);
    if (ReadBoundedTerrainSlopeKind(L.Tile.X, L.Tile.Y) == FLAT_SLOPE && TERRAIN(L.Tile.X, L.Tile.Y) == WATER_TERRAIN &&
        (int)SpawnedWhaleCount < 10 && HasActorSpawnConflict(L.Tile.Y, L.Tile.X, WHALE_ACTOR, 0) == 0) {
        SpawnActorAtPosition(POINT_BITS(L.Tile), WHALE_ACTOR);
        SpawnedWhaleCount++;
    }
    for (L.GridRow = 0;; L.GridRow++) {
        for (L.GridColumn = 0;; L.GridColumn++) {
            L.Tile.X = IsometricGrid[L.GridColumn][L.GridRow].X + ViewportOriginX;
            L.Tile.Y = IsometricGrid[L.GridColumn][L.GridRow].Y + ViewportOriginY;
            if (L.Tile.X < LAST_MAP_TILE && L.Tile.X > 0 && L.Tile.Y < LAST_MAP_TILE && L.Tile.Y > 0) {
                _AX = STRUCTURE;
                if (_AX == 112) {
                    if (VARIANT == 0) {
                        L.Offset.X = FacingOffsets[MapFacing][1].X + L.Tile.X;
                        L.Offset.Y = FacingOffsets[MapFacing][1].Y + L.Tile.Y;
                        SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 77);
                        SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 78);
                        SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 79);
                        SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 80);
                    }
                } else if (_AX == 124 || _AX == 123) {
                    if (VARIANT == 0) {
                        /* Offset is not used, as in the original */
                        L.Offset.X = FACING_POINT(MissHolidayOffsets, STRUCTURE, 123).X + L.Tile.X;
                        L.Offset.Y = FACING_POINT(MissHolidayOffsets, STRUCTURE, 123).Y + L.Tile.Y;
                        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, 65);
                    }
                } else if (_AX == CONSTRUCTION_SITE) {
                    if (VARIANT == 0 && Random(50) == 1)
                        SPAWN_UNLESS_NEAR(L.Tile.Y, L.Tile.X, CONSTRUCTION_SITE_ACTOR);
                } else if ((int)_AX >= 40 && (int)_AX <= 51) {
                    if (Random(100) == 1)
                        switch (STRUCTURE) {
                            case 40:
                                SPAWN_AT_VARIANT(5, 3, 58) break;
                            case 41:
                                SPAWN_AT_VARIANT(5, 3, 57) break;
                            case 42:
                                SPAWN_AT_EITHER_VARIANT(3, 11, 4, 58) break;
                            case 43:
                                SPAWN_AT_EITHER_VARIANT(9, 11, 4, 57) break;
                            case 44:
                                SPAWN_AT_VARIANT(7, 4, 56) break;
                            case 45:
                                SPAWN_AT_VARIANT(7, 4, 55) break;
                            case 46:
                                SPAWN_AT_EITHER_VARIANT(5, 17, 6, 56) break;
                            case 47:
                                SPAWN_AT_EITHER_VARIANT(15, 17, 6, 55) break;
                            case 48:
                                SPAWN_AT_VARIANT(14, 5, 54) break;
                            case 49:
                                SPAWN_AT_VARIANT(14, 5, 53) break;
                            case 50:
                                SPAWN_AT_EITHER_VARIANT(6, 34, 7, 54) break;
                            case 51:
                                SPAWN_AT_EITHER_VARIANT(30, 34, 7, 53) break;
                        }
                } else if ((int)_AX >= 88 && (int)_AX <= 107) {
                    if (Random(500) == 1 && IsMapTileVisible(L.Tile.X, L.Tile.Y)) {
                        _AX = Random(2);
                        if (_AX == 0)
                            PlaySoundEffect(34);
                        else if (_AX == 1)
                            PlaySoundEffect(16);
                    }
                    _AX = STRUCTURE;
                    if ((int)_AX >= 104 && (int)_AX <= 107) {
                        if (VARIANT == 0) {
                            L.Offset.X = FACING_POINT(StructureOffsets, STRUCTURE, 104).X + L.Tile.X;
                            L.Offset.Y = FACING_POINT(StructureOffsets, STRUCTURE, 104).Y + L.Tile.Y;
                            if (Random(10) == 1)
                                SPAWN_UNLESS_NEAR(L.Offset.Y, L.Offset.X, 51);
                        }
                    }
                }
            }
            if (L.GridColumn == 10)
                break;
        }
        if (L.GridRow == 60)
            break;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00122c1f */
#define SITE EventSites[UNFOLDED(L.StructureKind - 40)]
/* FRAME 12 */
uint8_t NEAR MatchesActorEventSite(uint16_t ActorIndex)
{
    struct {
        TObjectSlotView *With; /* with Slots^[ActorIndex] */
        TPoint BuildingOrigin;
        int StructureKind;
        uint8_t Unused, Result;
    } L;
    L.With = &Slots[ActorIndex];
    L.StructureKind = ReadBoundedStructureTileKind(L.With->OriginTileX, L.With->OriginTileY);
    if (L.StructureKind >= 40 && L.StructureKind <= 51) {
        NormalizeMapPoint(MAKE_LONG(L.With->OriginTileX, L.With->OriginTileY), &L.BuildingOrigin);
        if ((SITE.X + L.BuildingOrigin.X == L.With->OriginTileX &&
             SITE.Y + L.BuildingOrigin.Y == L.With->OriginTileY) ||
            SITE.AlternateX + L.BuildingOrigin.X == L.With->OriginTileX ||
            SITE.AlternateY + L.BuildingOrigin.Y == L.With->OriginTileY)
            L.Result = 1;
        else
            L.Result = 0;
    } else
        L.Result = 0;
    return L.Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00122ce5 */
/* a plane's KindSpecificSelector: it circles its airfield in 25 legs, then lands along x or along y */
#define LAST_CIRCLING_X 24
#define ARRIVING_X 25
#define LANDING_X 26
#define PARKED_X 27
#define BRAKING_X 28
#define TAKING_OFF_X 29
#define LEAVING 30
#define ARRIVING_Y 31
#define LANDING_Y 32
#define BRAKING_Y 33
#define TAKING_OFF_Y 34
#define PARKED_Y 35
#define CIRCLING_Y 36
#define LAST_CIRCLING_Y 60
#define SKIDDING_X 61 /* on a soaped runway */
#define SKIDDING_Y 62
#define CRUISING_ALTITUDE 220
#define TOUCHDOWN_SOUND 18
#define TAKE_OFF_SOUND 24
#define SLOT Slots[ActorIndex]
#define SHADOW Slots[ActorIndex + 100]
#define PLANE_FRAME(Row, Register)                                                                                     \
    FAR_CELL(TAnimationFrame, CoordinateFrames, Row, (uint16_t)SLOT.KindSpecificValue, Register)
#define VIEWED_FRAME PLANE_FRAME(FACING_CELL(MotionRows, SLOT.KindSpecificState), _CX)
#define SHOW_HEADING(Slot, FirstSprite, Heading)                                                                       \
    _DX = RIGHT_FIRST(_DX, ((int)SLOT.Kind - 7) * 8 + (FirstSprite), +, FACING_CELL(SpriteOffsets, Heading));          \
    Slot.SpriteIndex = _DX
#define FACE_MOTION SHOW_HEADING(SLOT, 107, SLOT.KindSpecificState)
#define FACE_FRAME SHOW_HEADING(SLOT, 107, PLANE_FRAME(SLOT.KindSpecificState, _DX).Direction)
#define SET_STATE(State)                                                                                               \
    SLOT.KindSpecificSelector = State;                                                                                 \
    SLOT.KindSpecificValue = 0
#define SET_MOTION(Motion)                                                                                             \
    SLOT.KindSpecificState = Motion;                                                                                   \
    LONG_STORE(CoordinateFrameRanges[SLOT.KindSpecificState].InitialFrame, &SLOT.KindSpecificValue)
#define SET_STATE_AND_MOTION(State, Motion)                                                                            \
    SET_STATE(State);                                                                                                  \
    SLOT.KindSpecificState = Motion;                                                                                   \
    FACE_FRAME
#define HEAD_FOR_MAP_CORNER                                                                                            \
    LONG_STORE(GetNearestMapCorner(POINT_BITS(SLOT.TileX)), &POINT_BITS(SLOT.KindSpecificFirstWord))
#define SITE_TILE_STATE MAP_CELL(PrimaryActorTileStateMap, SLOT.OriginTileX, SLOT.OriginTileY)
#define LAND(Landing, Motion)                                                                                          \
    SITE_TILE_STATE = 0;                                                                                               \
    SLOT.KindSpecificSelector = Landing;                                                                               \
    SET_MOTION(Motion)
#define CIRCLE(Circling, Motion)                                                                                       \
    SLOT.KindSpecificSelector = Circling;                                                                              \
    SET_MOTION(Motion);                                                                                                \
    FACE_MOTION
#define LEAVE_FOR_MAP_CORNER                                                                                           \
    HEAD_FOR_MAP_CORNER;                                                                                               \
    SET_STATE_AND_MOTION(LEAVING, 3)
#define GROUND_HEIGHT                                                                                                  \
    WORD_SUM(TerrainSlopeHeights[ReadBoundedTerrainSlopeKind(SLOT.TileX, SLOT.TileY)],                                 \
             (ReadBoundedMaxCellHeight(SLOT.TileX, SLOT.TileY) - 1) * 9)
#define ABOVE_GROUND RIGHT_FIRST(_DX, (int)SLOT.KindSpecificTailWord - 3, >, GROUND_HEIGHT)
#define CHANGE_ALTITUDE(Op)                                                                                            \
    _DX = SLOT.KindSpecificTailWord Op 3;                                                                              \
    SLOT.KindSpecificTailWord = _DX
#define TOUCH_DOWN                                                                                                     \
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                          \
        PlaySoundEffect(TOUCHDOWN_SOUND);                                                                              \
    SLOT.SkipOcclusionAndTileCleanup = 0;                                                                              \
    SHADOW.SkipOcclusionAndTileCleanup = 0;                                                                            \
    _DX = GROUND_HEIGHT;                                                                                               \
    SLOT.KindSpecificTailWord = _DX
#define STRUCTURE_BELOW ReadBoundedStructureTileKind(SLOT.TileX, SLOT.TileY)
#define ABOVE_AIRFIELD (STRUCTURE_BELOW >= 40 && STRUCTURE_BELOW <= 51)
#define AT_VARIANT(Field)                                                                                              \
    WORD_EQUAL(EventSites[UNFOLDED(STRUCTURE_BELOW - 40)].Field, ReadBoundedTileVisualVariant(SLOT.TileX, SLOT.TileY))
#define LIFT_OFF                                                                                                       \
    SLOT.SkipOcclusionAndTileCleanup = 1;                                                                              \
    SHADOW.SkipOcclusionAndTileCleanup = 1;                                                                            \
    CHANGE_ALTITUDE(+);                                                                                                \
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                          \
    PlaySoundEffect(TAKE_OFF_SOUND)
#define CLIMB                                                                                                          \
    CHANGE_ALTITUDE(+);                                                                                                \
    if ((int)SLOT.KindSpecificTailWord >= CRUISING_ALTITUDE) {                                                         \
        SLOT.KindSpecificTailWord = CRUISING_ALTITUDE;                                                                 \
        SET_STATE_AND_MOTION(LEAVING, 3);                                                                              \
    }
#define TAKE_OFF(TakingOff, Motion)                                                                                    \
    SLOT.KindSpecificSelector = TakingOff;                                                                             \
    SET_MOTION(Motion);                                                                                                \
    HEAD_FOR_MAP_CORNER;                                                                                               \
    FACE_FRAME
#define SKID_OFF_RUNWAY(Axis)                                                                                          \
    ShortenRunwaySoapCountdown(POINT_BITS(SLOT.TileX));                                                                \
    SITE_TILE_STATE = 255;                                                                                             \
    SLOT.Axis--;                                                                                                       \
    SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);                                                     \
    DemolishTileOrBuilding(POINT_BITS(SLOT.TileX), 0);                                                                 \
    RemoveActorSlot(ActorIndex)
/* the plane and its shadow, centred on the frame's point */
static void PlacePlaneSprites(uint16_t ActorIndex)
{
    ActorSpriteHalfWidth = ActorSpriteMetrics[SLOT.SpriteIndex].Width / 2;
    SpriteHalfHeight = ActorSpriteMetrics[SLOT.SpriteIndex].Height / 2;
    _DX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    SLOT.PixelOffsetX = _DX;
    _DX = WORD_SUM(TerrainSlopeHeights[GetRotatedSlopeKind(SLOT.TileX, SLOT.TileY)],
                   WORD_SUM((GetViewCornerHeightOrZero(SLOT.TileX, SLOT.TileY) - 1) * 9,
                            (_SI = SLOT.KindSpecificTailWord, VIEWED_FRAME.Y - (int)_SI - 5))) -
          SpriteHalfHeight;
    SLOT.PixelOffsetY = _DX;
    SHOW_HEADING(SHADOW, 131, PLANE_FRAME(SLOT.KindSpecificState, _DX).Direction);
    _DX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    SHADOW.PixelOffsetX = _DX;
    _DX = VIEWED_FRAME.Y - SpriteHalfHeight;
    SHADOW.PixelOffsetY = _DX;
}
/* FRAME 10 */
/* IF CHAIN */
void AdvanceActorEventState(uint16_t ActorIndex)
{
    struct {
        uint8_t Unused, MotionEnded; /* or the plane is gone */
        int Unused2[2], RouteMask, Unused3;
    } L;
    L.MotionEnded = 0;
    if (ActorProcessingOptionBytes[1] == 0)
        return;
    _AL = SLOT.Kind;
    if (_AL == 7 || _AL == 8 || _AL == 9) {
        SLOT.KindSpecificValue++;
        if (SLOT.KindSpecificSelector != PARKED_X && SLOT.KindSpecificSelector != PARKED_Y) {
            _AX = SLOT.KindSpecificSelector;
            if (_AX == ARRIVING_X || _AX == LANDING_X || ((int)_AX >= 0 && (int)_AX <= LAST_CIRCLING_X) ||
                _AX == TAKING_OFF_X || _AX == LEAVING || _AX == ARRIVING_Y || _AX == LANDING_Y ||
                ((int)_AX >= CIRCLING_Y && (int)_AX <= LAST_CIRCLING_Y) || _AX == TAKING_OFF_Y) {
                if (LONG_GREATER((int32_t)CoordinateFrameRanges[SLOT.KindSpecificState].LastFrame,
                                 SLOT.KindSpecificValue)) {
                    SLOT.KindSpecificValue = 0;
                    _DX = RIGHT_FIRST(_DX, SLOT.TileX, +, MotionDeltas[SLOT.KindSpecificState].X);
                    SLOT.TileX = _DX;
                    _DX = RIGHT_FIRST(_DX, SLOT.TileY, +, MotionDeltas[SLOT.KindSpecificState].Y);
                    SLOT.TileY = _DX;
                    _DX = SLOT.TileX;
                    SHADOW.TileX = _DX;
                    _DX = SLOT.TileY;
                    SHADOW.TileY = _DX;
                }
            } else if (_AX == SKIDDING_X) {
                if (LONG_GREATER((int32_t)CoordinateFrameRanges[0].LastFrame, SLOT.KindSpecificValue))
                    L.MotionEnded = 1;
            } else if (_AX == SKIDDING_Y) {
                if (LONG_GREATER((int32_t)CoordinateFrameRanges[4].LastFrame, SLOT.KindSpecificValue))
                    L.MotionEnded = 1;
            } else if (_AX == BRAKING_X) {
                if (LONG_GREATER((int32_t)CoordinateFrameRanges[9].LastFrame, SLOT.KindSpecificValue)) {
                    SET_STATE(PARKED_X);
                }
            } else if (_AX == BRAKING_Y) {
                if (LONG_GREATER((int32_t)CoordinateFrameRanges[12].LastFrame, SLOT.KindSpecificValue)) {
                    SET_STATE(PARKED_Y);
                }
            }
            if (PLANE_FRAME(SLOT.KindSpecificState, _DX).X == 31 && PLANE_FRAME(SLOT.KindSpecificState, _DX).Y == 15) {
                _AX = SLOT.KindSpecificSelector;
                if ((int)_AX >= 0 && (int)_AX <= LAST_CIRCLING_X) {
                    SLOT.KindSpecificSelector++;
                    if (SLOT.KindSpecificSelector == LAST_CIRCLING_X) {
                        /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                        if (MatchesActorEventSite(ActorIndex)) {
                            if (SITE_TILE_STATE == 255) {
                                LAND(LANDING_X, 0);
                                FACE_MOTION;
                                ARM_ENDS();
                            } else {
                                SLOT.KindSpecificSelector = 0;
                                _DX = CirclingMotions[SLOT.KindSpecificSelector];
                                SET_MOTION(_DX);
                                FACE_MOTION;
                            }
                            ARM_ENDS();
                        } else {
                            LEAVE_FOR_MAP_CORNER;
                        }
                    } else {
                        _DX = CirclingMotions[SLOT.KindSpecificSelector];
                        SET_MOTION(_DX);
                        FACE_MOTION;
                    }
                } else if ((int)_AX >= CIRCLING_Y && (int)_AX <= LAST_CIRCLING_Y) {
                    SLOT.KindSpecificSelector++;
                    if (SLOT.KindSpecificSelector == LAST_CIRCLING_Y) {
                        /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                        if (MatchesActorEventSite(ActorIndex)) {
                            if (SITE_TILE_STATE == 255) {
                                LAND(LANDING_Y, 2);
                                FACE_MOTION;
                                ARM_ENDS();
                            } else {
                                SLOT.KindSpecificSelector = CIRCLING_Y;
                                _DX = CirclingMotions[UNFOLDED(SLOT.KindSpecificSelector - CIRCLING_Y)];
                                SET_MOTION(_DX);
                                FACE_MOTION;
                            }
                            ARM_ENDS();
                        } else {
                            LEAVE_FOR_MAP_CORNER;
                        }
                    } else {
                        _DX = CirclingMotions[UNFOLDED(SLOT.KindSpecificSelector - CIRCLING_Y)];
                        SET_MOTION(_DX);
                        FACE_MOTION;
                    }
                } else if (_AX == ARRIVING_X || _AX == LEAVING || _AX == ARRIVING_Y) {
                    L.RouteMask = 0;
                    if (RIGHT_FIRST(_DX, (int)SLOT.TileX, >, SLOT.KindSpecificFirstWord))
                        L.RouteMask = L.RouteMask + 1;
                    if (RIGHT_FIRST(_DX, (int)SLOT.TileX, <, SLOT.KindSpecificFirstWord))
                        L.RouteMask = L.RouteMask + 2;
                    if (RIGHT_FIRST(_DX, (int)SLOT.TileY, >, SLOT.KindSpecificSecondWord))
                        L.RouteMask = L.RouteMask + 4;
                    if (RIGHT_FIRST(_DX, (int)SLOT.TileY, <, SLOT.KindSpecificSecondWord))
                        L.RouteMask = L.RouteMask + 8;
                    if (RouteMotions[L.RouteMask] == 255) { /* there */
                        _AX = SLOT.KindSpecificSelector;
                        if (_AX == ARRIVING_X) {
                            /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                            if (MatchesActorEventSite(ActorIndex)) {
                                if (SITE_TILE_STATE == 255) {
                                    LAND(LANDING_X, 0);
                                    FACE_FRAME;
                                    ARM_ENDS();
                                } else {
                                    CIRCLE(0, 2);
                                }
                                ARM_ENDS();
                            } else {
                                LEAVE_FOR_MAP_CORNER;
                            }
                        } else if (_AX == LEAVING) {
                            RemoveActorSlot(ActorIndex);
                        } else if (_AX == ARRIVING_Y) {
                            /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                            if (MatchesActorEventSite(ActorIndex)) {
                                if (SITE_TILE_STATE == 255) {
                                    LAND(LANDING_Y, 2);
                                    FACE_FRAME;
                                    ARM_ENDS();
                                } else {
                                    CIRCLE(CIRCLING_Y, 2);
                                }
                                ARM_ENDS();
                            } else {
                                LEAVE_FOR_MAP_CORNER;
                            }
                        }
                    } else if (((int16_t)SLOT.KindSpecificSelector < 0 ||
                                (int)SLOT.KindSpecificSelector > LAST_CIRCLING_X) &&
                               ((int)SLOT.KindSpecificSelector < CIRCLING_Y ||
                                (int)SLOT.KindSpecificSelector > LAST_CIRCLING_Y)) {
                        _DX = RouteMotions[L.RouteMask];
                        SET_MOTION(_DX);
                        FACE_MOTION;
                    }
                } else if (_AX == LANDING_X || _AX == LANDING_Y) {
                    if (ABOVE_GROUND) {
                        CHANGE_ALTITUDE(-);
                        ARM_ENDS();
                    } else {
                        TOUCH_DOWN;
                    }
                } else if (_AX == TAKING_OFF_X || _AX == TAKING_OFF_Y) {
                    if (!(ABOVE_GROUND)) {
                        if (ABOVE_AIRFIELD) {
                            if (AT_VARIANT(PrimaryAscentVariant) || AT_VARIANT(AlternateAscentVariant)) {
                                SITE_TILE_STATE = 255;
                                MAP_CELL(PrimaryActorTileStateMap, SLOT.TileX, SLOT.TileY) = 255;
                                LIFT_OFF;
                            }
                        } else {
                            SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);
                            RemoveActorSlot(ActorIndex);
                            L.MotionEnded = 1;
                        }
                    } else {
                        CLIMB
                    }
                } else if (_AX == SKIDDING_X) {
                    ARM_ENDS();
                } else if (_AX == SKIDDING_Y) {
                    ARM_ENDS();
                } else if (_AX == BRAKING_X) {
                    SET_STATE(PARKED_X);
                } else if (_AX == BRAKING_Y) {
                    SET_STATE(PARKED_Y);
                }
            } else {
                _AX = SLOT.KindSpecificSelector;
                if (_AX == LANDING_X || _AX == LANDING_Y) {
                    if (ABOVE_GROUND) {
                        CHANGE_ALTITUDE(-);
                        ARM_ENDS();
                    } else if (ABOVE_AIRFIELD) {
                        TOUCH_DOWN;
                        if (AT_VARIANT(PrimaryDescentVariant) || AT_VARIANT(AlternateDescentVariant)) {
                            _AX = SLOT.KindSpecificSelector;
                            if (_AX == LANDING_X) {
                                if (HasSabotageKindAtPosition(POINT_BITS(SLOT.TileX), SABOTAGE_RUNWAY_SOAP)) {
                                    SET_STATE_AND_MOTION(SKIDDING_X, 0);
                                    ARM_ENDS();
                                } else {
                                    SET_STATE_AND_MOTION(BRAKING_X, 9);
                                }
                            } else if (_AX == LANDING_Y) {
                                if (HasSabotageKindAtPosition(POINT_BITS(SLOT.TileX), SABOTAGE_RUNWAY_SOAP)) {
                                    SET_STATE_AND_MOTION(SKIDDING_Y, 2);
                                    ARM_ENDS();
                                } else {
                                    SET_STATE_AND_MOTION(BRAKING_Y, 12);
                                }
                            }
                        }
                    } else {
                        SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);
                        L.MotionEnded = 1;
                        RemoveActorSlot(ActorIndex);
                    }
                } else if (_AX == SKIDDING_X) {
                    ARM_ENDS();
                } else if (_AX == SKIDDING_Y) {
                    ARM_ENDS();
                } else if (_AX == BRAKING_X) {
                    SLOT.KindSpecificState = 9;
                    FACE_FRAME;
                } else if (_AX == BRAKING_Y) {
                    SLOT.KindSpecificState = 12;
                    FACE_FRAME;
                } else if (_AX == TAKING_OFF_X || _AX == TAKING_OFF_Y) {
                    if (!(ABOVE_GROUND)) {
                        if (AT_VARIANT(PrimaryAscentVariant) || AT_VARIANT(AlternateAscentVariant)) {
                            MAP_CELL(PrimaryActorTileStateMap, SLOT.TileX, SLOT.TileY) = 255;
                            SITE_TILE_STATE = 255;
                            LIFT_OFF;
                        }
                    } else {
                        CLIMB
                    }
                }
            }
        } else if (SLOT.KindSpecificValue > 100) {
            _AX = SLOT.KindSpecificSelector;
            if (_AX == PARKED_X) {
                TAKE_OFF(TAKING_OFF_X, 10);
            } else if (_AX == PARKED_Y) {
                TAKE_OFF(TAKING_OFF_Y, 13);
            }
        }
        if (SLOT.KindSpecificSelector != PARKED_X && SLOT.KindSpecificSelector != PARKED_Y && L.MotionEnded == 0) {
            PlacePlaneSprites(ActorIndex);
        } else if (L.MotionEnded != 0) {
            _AX = SLOT.KindSpecificSelector;
            if (_AX == SKIDDING_X) {
                SKID_OFF_RUNWAY(TileX);
            } else if (_AX == SKIDDING_Y) {
                SKID_OFF_RUNWAY(TileY);
            }
        }
    }
}
#undef SLOT
#undef VIEWED_FRAME
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00125293 */
#define SOUND_EFFECTS 42
#define FIRST_UPDATED_SLOT 36
#define LAST_SLOT 1600
#define SLOT Slots[ActorIndex]
#define SET_ROAD_STATE(State, Step)                                                                                    \
    SLOT.KindSpecificState = State;                                                                                    \
    SLOT.KindSpecificValue = Step
#define ROAD_IS(A, B, C, D, E, F)                                                                                      \
    (RoadPiece == A || RoadPiece == B || RoadPiece == C || RoadPiece == D || RoadPiece == E || RoadPiece == F)
/* a road that ends ahead: State turns the vehicle round */
#define TURN_ROUND_UNLESS(Direction, State)                                                                            \
    if (MatchesActorStepTerrain(Direction, ActorIndex) == 0) {                                                         \
        ClearActorTileLayers(ActorIndex);                                                                              \
        SET_ROAD_STATE(State, 0);                                                                                      \
    }
/* take the next tile, or wait a step and sound the horn */
#define ENTER_NEXT_TILE(Direction)                                                                                     \
    if (IsNextActorStepBlocked(Direction, ActorIndex) == 0)                                                            \
        ReserveNextActorTileState(ActorIndex, Direction);                                                              \
    else if (SLOT.KindSpecificValue != 0) {                                                                            \
        SLOT.KindSpecificValue--;                                                                                      \
        if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                      \
            PlayActorSoundWithRemovalChance(ActorIndex);                                                               \
    }
#define TURN_OFF(Pieces, BlockedSide, State, Direction)                                                                \
    if (ROAD_IS Pieces)                                                                                                \
        if (IsNextActorStepBlocked(BlockedSide, ActorIndex) == 0)                                                      \
            UpdateActorMotionForTerrain(ActorIndex, State, Direction);                                                 \
    UpdateRoadTrafficSpriteOffsets(ActorIndex)
#define TURN_ACROSS(Pieces, Ahead, BlockedSide, State, Direction)                                                      \
    if (ROAD_IS Pieces)                                                                                                \
        if (MatchesActorStepTerrain(Ahead, ActorIndex) == 0 || IsNextActorStepBlocked(BlockedSide, ActorIndex) == 0)   \
            UpdateActorMotionForTerrain(ActorIndex, State, Direction);                                                 \
    UpdateRoadTrafficSpriteOffsets(ActorIndex)
/* onto the next tile, or off the road with a bang */
#define MOVE_ON(Direction, NextX, NextY, Axis, Next)                                                                   \
    if (MatchesActorStepTerrain(Direction, ActorIndex) == 1) {                                                         \
        _DX = NextPathStates[ReadBoundedTerrainBaseKind(NextX, NextY) - FIRST_ROAD_TERRAIN][Direction];                \
        SLOT.KindSpecificState = _DX;                                                                                  \
        _DX = Next;                                                                                                    \
        SLOT.Axis = _DX;                                                                                               \
    } else {                                                                                                           \
        SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);                                                 \
        RemoveActorSlot(ActorIndex);                                                                                   \
    }                                                                                                                  \
    SLOT.KindSpecificValue = 0
/* FRAME 10 */
/* IF CHAIN */
void AdvanceEventActors(void)
{
    uint16_t ActorIndex;
    int RoadPiece;
    for (ActorIndex = 1;; ActorIndex++) {
        if ((int)(SoundReplayCountdowns - 1)[ActorIndex] > 0)
            (SoundReplayCountdowns - 1)[ActorIndex]--;
        if (ActorIndex == SOUND_EFFECTS)
            break;
    }
    for (ActorIndex = FIRST_UPDATED_SLOT;; ActorIndex++) {
        AdvanceActorSlotState(ActorIndex);
        AdvanceActorEventState(ActorIndex);
        if (ActorProcessingOptionBytes[1] != 0)
            switch (SLOT.Kind) {
                case 17:
                case 18:
                case 19:
                case 20:
                case 21:
                case 22:
                    SLOT.KindSpecificValue++;
                    RoadPiece = ReadBoundedTerrainBaseKind(SLOT.TileX, SLOT.TileY) - FIRST_ROAD_TERRAIN;
                    _AL = ROAD_FRAME(SLOT.KindSpecificState, _DX).StepAction;
                    if (_AL == 0)
                        UpdateRoadTrafficSpriteOffsets(ActorIndex);
                    else if (_AL == 1) {
                        switch (SLOT.KindSpecificState) {
                            case 0:
                                TURN_ROUND_UNLESS(0, 24) break;
                            case 1:
                                TURN_ROUND_UNLESS(1, 25) break;
                            case 2:
                                TURN_ROUND_UNLESS(2, 26) break;
                            case 3:
                                TURN_ROUND_UNLESS(3, 27) break;
                            case 12:
                                TURN_ROUND_UNLESS(0, 28) break;
                            case 13:
                                TURN_ROUND_UNLESS(1, 29) break;
                            case 14:
                                TURN_ROUND_UNLESS(2, 30) break;
                            case 15:
                                TURN_ROUND_UNLESS(3, 31) break;
                            case 16:
                                TURN_ROUND_UNLESS(0, 32) break;
                            case 17:
                                TURN_ROUND_UNLESS(1, 33) break;
                            case 18:
                                TURN_ROUND_UNLESS(3, 34) break;
                            case 19:
                                TURN_ROUND_UNLESS(2, 35) break;
                            case 20:
                                TURN_ROUND_UNLESS(3, 36) break;
                            case 21:
                                TURN_ROUND_UNLESS(2, 37) break;
                            case 22:
                                TURN_ROUND_UNLESS(0, 38) break;
                            case 23:
                                TURN_ROUND_UNLESS(1, 39) break;
                        }
                        switch (SLOT.KindSpecificState) {
                            case 0:
                            case 9:
                            case 10:
                            case 12:
                            case 16:
                            case 22:
                                ENTER_NEXT_TILE(0)
                                break;
                            case 1:
                            case 5:
                            case 6:
                            case 13:
                            case 17:
                            case 23:
                                ENTER_NEXT_TILE(1)
                                break;
                            case 2:
                            case 4:
                            case 11:
                            case 14:
                            case 19:
                            case 21:
                                ENTER_NEXT_TILE(2)
                                break;
                            case 3:
                            case 7:
                            case 8:
                            case 15:
                            case 18:
                            case 20:
                                ENTER_NEXT_TILE(3)
                                break;
                        }
                    } else if (_AL == 2) {
                        TURN_OFF((2, 3, 6, 17, 18, 21), 3, 7, 0);
                    } else if (_AL == 3) {
                        TURN_ACROSS((2, 5, 6, 17, 20, 21), 0, 2, 4, 0);
                    } else if (_AL == 4) {
                        TURN_OFF((4, 5, 6, 19, 20, 21), 2, 11, 1);
                    } else if (_AL == 5) {
                        TURN_ACROSS((3, 4, 6, 18, 19, 21), 1, 3, 8, 1);
                    } else if (_AL == 6) {
                        TURN_OFF((4, 3, 6, 19, 18, 21), 0, 9, 2);
                    } else if (_AL == 7) {
                        TURN_ACROSS((3, 2, 6, 18, 17, 21), 2, 1, 6, 2);
                    } else if (_AL == 8) {
                        TURN_OFF((2, 5, 6, 17, 20, 21), 1, 5, 3);
                    } else if (_AL == 9) {
                        TURN_ACROSS((4, 5, 6, 19, 20, 21), 3, 0, 10, 3);
                    } else if (_AL == 10)
                        UpdateRoadTrafficSpriteOffsets(ActorIndex);
                    else if (_AL == 11)
                        UpdateRoadTrafficSpriteOffsets(ActorIndex);
                    else if (_AL == 12)
                        UpdateRoadTrafficSpriteOffsets(ActorIndex);
                    else if (_AL == 13)
                        UpdateRoadTrafficSpriteOffsets(ActorIndex);
                    else if (_AL == 255) {
                        switch (ROAD_FRAME(SLOT.KindSpecificState, _DX).Direction) {
                            case 0:
                                MOVE_ON(0, SLOT.TileX + 1, SLOT.TileY, TileX, SLOT.TileX + 1);
                                break;
                            case 1:
                                MOVE_ON(1, SLOT.TileX - 1, SLOT.TileY, TileX, SLOT.TileX - 1);
                                break;
                            case 2:
                                MOVE_ON(2, SLOT.TileX, SLOT.TileY - 1, TileY, SLOT.TileY - 1);
                                break;
                            case 3:
                                MOVE_ON(3, SLOT.TileX, SLOT.TileY + 1, TileY, SLOT.TileY + 1);
                                SLOT.KindSpecificValue = 0; /* as in the original */
                                break;
                            case 4:
                                SET_ROAD_STATE(1, 15);
                                break;
                            case 5:
                                SET_ROAD_STATE(0, 15);
                                break;
                            case 6:
                                SET_ROAD_STATE(3, 15);
                                break;
                            case 7:
                                SET_ROAD_STATE(2, 14);
                                break;
                            case 8:
                                SET_ROAD_STATE(13, 15);
                                break;
                            case 9:
                                SET_ROAD_STATE(12, 15);
                                break;
                            case 10:
                                SET_ROAD_STATE(15, 15);
                                break;
                            case 11:
                                SET_ROAD_STATE(14, 15);
                                break;
                            case 12:
                                SET_ROAD_STATE(17, 14);
                                break;
                            case 13:
                                SET_ROAD_STATE(16, 14);
                                break;
                            case 14:
                                SET_ROAD_STATE(19, 14);
                                break;
                            case 15:
                                SET_ROAD_STATE(18, 15);
                                break;
                            case 16:
                                SET_ROAD_STATE(21, 15);
                                break;
                            case 17:
                                SET_ROAD_STATE(20, 15);
                                break;
                            case 18:
                                SET_ROAD_STATE(23, 15);
                                break;
                            case 19:
                                SET_ROAD_STATE(22, 15);
                                break;
                        }
                        UpdateRoadTrafficSpriteOffsets(ActorIndex);
                    }
                    break;
            }
        if (ActorIndex == LAST_SLOT)
            break;
    }
}
#undef SLOT
#endif
#pragma option -O
