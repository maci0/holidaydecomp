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
#include "render/hd_view.h"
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00120014 */
#define DEEP_WATER_TERRAIN 3
#define PREVIEW_ACTOR 6
#define INVALID_SPRITE 380 /* the first, by slope kind */
#define DRAG_END_X DragPreviewEndX
#define DRAG_END_Y DragPreviewEndY
#define DRAG_START_X DragPreviewStartX
#define DRAG_START_Y DragPreviewStartY
#define SELECTED_ACTION SabotageActionTable[SelectedSabotageItem]
#define ORIGIN_CELL(Map) Map[PreviewOrigin.X][PreviewOrigin.Y]
#define ON_BUILDING (!IN_SET(TerrainLikeStructureKinds, ORIGIN_CELL(StructureTileKindMap)))
#define SHOW_PREVIEW(ShownX, ShownY, FirstSprite)                                                                      \
    Slots[SlotIndex].TileX = ShownX;                                                                                   \
    Slots[SlotIndex].TileY = ShownY;                                                                                   \
    Slots[SlotIndex].PixelOffsetX = 0;                                                                                 \
    Slots[SlotIndex].PixelOffsetY = 0;                                                                                 \
    Slots[SlotIndex].UnusedSlotFlag = 1;                                                                               \
    Slots[SlotIndex].SkipOcclusionAndTileCleanup = 1;                                                                  \
    Slots[SlotIndex].SpriteIndex = FirstSprite(GetRotatedSlopeKind(ShownX, ShownY));                                   \
    ToolPreviewTile.X = Slots[SlotIndex].TileX;                                                                        \
    ToolPreviewTile.Y = Slots[SlotIndex].TileY;                                                                        \
    Slots[SlotIndex].Visible = 1;                                                                                      \
    Slots[SlotIndex].Kind = PREVIEW_ACTOR;                                                                             \
    SaveActorBackgroundForDrawing(SlotIndex);                                                                          \
    ToolPreviewActorCount++
#define VALID_SPRITE(Slope) RIGHT_FIRST(_DX, ConstructionPreviewSprites, +, Slope)
#define BLOCKED_SPRITE(Slope) ((Slope) + INVALID_SPRITE)
#define EVERY_TILE(X, Y) 1
#define FREE_TILE(X, Y)                                                                                                \
    (ReadBoundedStructureTileKind(X, Y) == 255 || ReadBoundedStructureTileKind(X, Y) == PALM_TREE_TILE_KIND)
/* the tiles from the drag's start on, Step along the axis until Passed or a tile that cannot take the line */
#define PREVIEW_LINE(CanPlace, Shown, Scan, Start, X, Y, Within, Step)                                                 \
    Scan = Start;                                                                                                      \
    while (CanPlace(X, Y) == 1 && Scan Within) {                                                                       \
        if (Shown(X, Y)) {                                                                                             \
            SlotIndex = ToolPreviewActorCount + 1;                                                                     \
            SHOW_PREVIEW(X, Y, VALID_SPRITE);                                                                          \
        }                                                                                                              \
        Scan Step;                                                                                                     \
    }
#define PREVIEW_DRAG(CanPlace, Shown)                                                                                  \
    if (INT_ABS(DRAG_END_X - DRAG_START_X) > INT_ABS(DRAG_END_Y - DRAG_START_Y)) {                                     \
        if (DRAG_START_X < DRAG_END_X) {                                                                               \
            PREVIEW_LINE(CanPlace, Shown, ScanX, DRAG_START_X, ScanX, DRAG_START_Y, <= DRAG_END_X, ++)                 \
        } else {                                                                                                       \
            PREVIEW_LINE(CanPlace, Shown, ScanX, DRAG_START_X, ScanX, DRAG_START_Y, >= DRAG_END_X, --)                 \
        }                                                                                                              \
    } else if (DRAG_START_Y < DRAG_END_Y) {                                                                            \
        PREVIEW_LINE(CanPlace, Shown, ScanY, DRAG_START_Y, DRAG_START_X, ScanY, <= DRAG_END_Y, ++)                     \
    } else {                                                                                                           \
        PREVIEW_LINE(CanPlace, Shown, ScanY, DRAG_START_Y, DRAG_START_X, ScanY, >= DRAG_END_Y, --)                     \
    }
#define PREVIEW_FOOTPRINT_TILE                                                                                         \
    if (Invalid == 0) {                                                                                                \
        SHOW_PREVIEW(PreviewOrigin.X + ScanX, PreviewOrigin.Y + ScanY, VALID_SPRITE);                                  \
    } else {                                                                                                           \
        SHOW_PREVIEW(PreviewOrigin.X + ScanX, PreviewOrigin.Y + ScanY, BLOCKED_SPRITE);                                \
    }
/* NEGATED COMPARE */
/* IF CHAIN */
void UpdateConstructionPreview(void)
{
    int ScanX, ScanY, SlotIndex;
    int32_t Cost;
    uint8_t Invalid;
    int AllowedKindIndex, LastX, LastY;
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
    Invalid = 0;
    if (ActiveMapToolMode != TOOL_FIRST_PLACED && ActiveMapToolMode != LINE_TOOL &&
        ActiveMapToolMode != SABOTAGE_TOOL) {
        PreviewKindStorage = SelectedConstructionKindWord;
        if (ValidateTilePlacement(PreviewOrigin.X, PreviewOrigin.Y, PreviewKindStorage, 1, &Cost) == 0)
            Invalid = 0;
        else
            Invalid = 1;
    } else if (ActiveMapToolMode == LINE_TOOL) {
        PreviewKindStorage = 0;
        if (IsValidPackedMapPoint(POINT_BITS(PreviewOrigin))) {
            if ((CanPlaceConstructionCrossingTile(PreviewOrigin.X, PreviewOrigin.Y) ||
                 CanPlaceConstructionGroundTile(PreviewOrigin.X, PreviewOrigin.Y)) &&
                GetActorBalance(1) >= LinePlacementCost) {
                if (ORIGIN_CELL(TerrainBaseKindMap) >= FIRST_RIVER_BRIDGE_TERRAIN &&
                    ORIGIN_CELL(TerrainBaseKindMap) <= LAST_RIVER_TERRAIN)
                    Invalid = !IN_SET(RestrictedLineTerrainKinds, ORIGIN_CELL(TerrainBaseKindMap));
                else
                    Invalid = 0;
            } else
                Invalid = 1;
        } else
            Invalid = 1;
    } else if (ActiveMapToolMode == SABOTAGE_TOOL) {
        Invalid = 1;
        if (IsValidPackedMapPoint(POINT_BITS(PreviewOrigin)))
            if (ORIGIN_CELL(TileOwnerIdMap) != 1) {
                if ((_AL = 1, _AL) /* as in the original */ && SELECTED_ACTION.Cost > GetActorBalance(1))
                    goto ShowFootprint;
                switch (SelectedSabotageItem) {
                    case SABOTAGE_PIRANHAS:
                        if (ON_BUILDING) {
                            AllowedKindIndex = 0;
                            while (AllowedKindIndex <= 5) {
                                if (ORIGIN_CELL(StructureTileKindMap) ==
                                    SELECTED_ACTION.AllowedBuildingKinds[AllowedKindIndex]) {
                                    AllowedKindIndex = 5;
                                    Invalid = 0;
                                }
                                AllowedKindIndex++;
                            }
                        }
                        break;
                    case SABOTAGE_SHARK_DIVER:
                        if (ORIGIN_CELL(TerrainSlopeKindMap) == FLAT_SLOPE &&
                            ORIGIN_CELL(TerrainBaseKindMap) == WATER_TERRAIN)
                            Invalid = 0;
                        break;
                    case SABOTAGE_BOMB:
                        if (ON_BUILDING)
                            Invalid = 0;
                        break;
                    case SABOTAGE_STINK_BOMB:
                        if (ON_BUILDING)
                            Invalid = 0;
                        break;
                    case SABOTAGE_RATS:
                        if (ON_BUILDING)
                            Invalid = 0;
                        break;
                    case SABOTAGE_RUNWAY_SOAP:
                        if (ON_BUILDING && PlacementRules[ORIGIN_CELL(StructureTileKindMap)].ClassID == 9)
                            Invalid = 0;
                        break;
                    case SABOTAGE_CONSTRUCTION_DELAY:
                        if (ORIGIN_CELL(StructureTileKindMap) == CONSTRUCTION_SITE)
                            Invalid = 0;
                        break;
                    case SABOTAGE_SMEAR_CAMPAIGN:
                        if (ON_BUILDING)
                            Invalid = 0;
                        break;
                    case SABOTAGE_ROAD:
                        if (ORIGIN_CELL(TerrainBaseKindMap) >= FIRST_ROAD_TERRAIN &&
                            ORIGIN_CELL(TerrainBaseKindMap) <= LAST_RIVER_BRIDGE_TERRAIN)
                            Invalid = 0;
                        break;
                }
            }
    }
ShowFootprint:
    LastX = Footprints[PreviewKindStorage].Width - 1;
    for (ScanX = 0; ScanX <= LastX; ScanX++) {
        LastY = Footprints[PreviewKindStorage].Height - 1;
        for (ScanY = 0; ScanY <= LastY; ScanY++) {
            SlotIndex = ScanY + 1 + Footprints[PreviewKindStorage].Height * ScanX;
            switch (ActiveMapToolMode) {
                case TOOL_FIRST_PLACED:
                case SABOTAGE_TOOL:
                    if (ON_BUILDING) {
                        PREVIEW_FOOTPRINT_TILE
                    } else {
                        /* leaves both loops */
                        ScanX = Footprints[PreviewKindStorage].Width - 1;
                        ScanY = Footprints[PreviewKindStorage].Height - 1;
                    }
                    break;
                default:
                    PREVIEW_FOOTPRINT_TILE
                    break;
            }
        }
    }
}
#undef DRAG_END_X
#undef DRAG_END_Y
#undef DRAG_START_X
#undef DRAG_START_Y
#undef SELECTED_ACTION
#undef SHOW_PREVIEW
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0012124f */
#define COLUMN_BIAS 1000 /* keeps the halved column positive */
#define SLOT_VIEW_X(Index) (Slots[Index].TileX - ViewportOriginX)
#define SLOT_VIEW_Y(Index) (Slots[Index].TileY - ViewportOriginY)
#define PROJECT_PREVIEW(Index, Bias)                                                                                   \
    ProjectedTileColumn = (int)(SLOT_VIEW_X(Index) - SLOT_VIEW_Y(Index) + (Bias)) / 2 - 500;                           \
    ProjectedTileRow = SLOT_VIEW_X(Index) + SLOT_VIEW_Y(Index);                                                        \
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
void UpdateMapToolPreview(void)
{
    switch (ActiveMapToolMode) {
        case TOOL_POINTER_6:
        case TOOL_POINTER_7:
            ReadCursorMapCellAbovePointer(&HoveredTileX);
            Slots[0].Kind = 0;
            ToolPreviewActorCount = 0;
            PLACE_POINTER(25, 6);
            if (ToolPreviewFrame > 7)
                ToolPreviewFrame = 0;
            switch (ActiveMapToolMode) {
                case TOOL_POINTER_6:
                    Slots[0].SpriteIndex = ToolPreviewFrame + 16;
                    Slots[0].Kind = 14;
                    break;
                case TOOL_POINTER_7:
                    Slots[0].SpriteIndex = ToolPreviewFrame + 8;
                    Slots[0].Kind = 15;
                    break;
            }
            PROJECT_PREVIEW(0, COLUMN_BIAS);
            SaveActorBackgroundForDrawing(0);
            break;
        case TOOL_FIRST_PLACED ... TOOL_LAST_PLACED:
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
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0012155b */
#define DRAW_PREVIEW(Index, UnusedWord, SourceMode, FirstOcclusion)                                                    \
    DrawSceneSprite(Index, ToolPreviewTile.X, ToolPreviewTile.Y, 0, UnusedWord, SourceMode, FirstOcclusion)
void RenderMapToolPreview(void)
{
    int ActorIndex, Last;
    switch (ActiveMapToolMode) {
        case TOOL_POINTER_6:
        case TOOL_POINTER_7:
            switch (ActiveMapToolMode) {
                case TOOL_POINTER_6:
                    Slots[0].SpriteIndex = ToolPreviewFrame + 16;
                    break;
                case TOOL_POINTER_7:
                    Slots[0].SpriteIndex = ToolPreviewFrame + 8;
                    break;
            }
            PROJECT_PREVIEW(0, COLUMN_BIAS);
            DRAW_PREVIEW(0, 5, 2, 1);
            break;
        case TOOL_FIRST_PLACED ... TOOL_LAST_PLACED:
            if (ToolPreviewActorCount != 0) {
                Last = ToolPreviewActorCount + 1 - 1;
                for (ActorIndex = 1; ActorIndex <= Last; ActorIndex++) {
                    PROJECT_PREVIEW(ActorIndex, COLUMN_BIAS);
                    DRAW_PREVIEW(ActorIndex, 7, 4, 0);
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
            break;
    }
}
#undef DRAW_PREVIEW
#undef PROJECT_PREVIEW
#undef PLACE_POINTER
#endif

#if defined(SPLICE) && defined(HD)
void RestoreMapActorBackground(uint16_t SlotIndex)
{
    int X, Y;
    X = Slots[SlotIndex].ScreenLeft;
    Y = Slots[SlotIndex].ScreenTop;
    MapSurfaceBlt(MainMapCanvasHandle, X, Y, Slots[SlotIndex].ScreenWidth, Slots[SlotIndex].ScreenHeight,
                  MapBackgroundDC, X, Y, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00121836 */
#ifdef HD
#define RESTORE_ACTOR_BACKGROUND(Index) RestoreMapActorBackground(Index)
#else
#define RESTORE_ACTOR_BACKGROUND(Index)                                                                                \
    BitBlt(MainMapCanvasHandle, Slots[Index].ScreenLeft, Slots[Index].ScreenTop, Slots[Index].ScreenWidth,             \
           Slots[Index].ScreenHeight, MapBackgroundDC, Slots[Index].ScreenLeft, Slots[Index].ScreenTop, SRCCOPY)
#endif
void RestoreObjectBackgroundRects(void)
{
    int SlotIndex, Last;
    if (Slots[0].Kind != 0)
        RESTORE_ACTOR_BACKGROUND(0);
    if (ToolPreviewActorCount == 0)
        return;
    Last = ToolPreviewActorCount + 1 - 1;
    for (SlotIndex = 1; SlotIndex <= Last; SlotIndex++) {
        RESTORE_ACTOR_BACKGROUND(SlotIndex);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00121919 */
void RestoreSortedObjectBackgroundRects(void)
{
    int SortedIndex, Last;
    if (VisibleActorCount > 0) {
        Last = VisibleActorCount;
        for (SortedIndex = 1; SortedIndex <= Last; SortedIndex++) {
            RESTORE_ACTOR_BACKGROUND(VisibleActorsPtr[SortedIndex].ActorIndex);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00121a25 */
#define STRUCTURE ReadBoundedStructureTileKind(Tile.X, Tile.Y)
#define VARIANT ReadBoundedTileVisualVariant(Tile.X, Tile.Y)
#define SPAWN_UNLESS_NEAR(NearY, NearX, Kind)                                                                          \
    if (HasActorSpawnConflict(NearY, NearX, Kind, 0) == 0)                                                             \
    SpawnActorAtPosition(POINT_BITS(Tile), Kind)
#define SPAWN_ON_FREE_TILE(Kind)                                                                                       \
    if (HasAnyActorAtTile(Tile.Y, Tile.X) == 0)                                                                        \
    SpawnActorAtPosition(POINT_BITS(Tile), Kind)
#define SET_OFFSET(Column)                                                                                             \
    Offset.X = FacingOffsets[MapFacing][Column].X + Tile.X;                                                            \
    Offset.Y = FacingOffsets[MapFacing][Column].Y + Tile.Y
/* FRAME 18 */
void SpawnActorsForTileKind(int32_t Position)
{
    int32_t UnusedLong2;
    TPoint Tile, Offset;
    (void)UnusedLong2;
    POINT_BITS(Tile) = Position;
    switch (ReadBoundedStructureTileKind(((TPoint *)&Position)->X, ((TPoint *)&Position)->Y)) {
        case 7:
            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, TENNIS_ACTOR);
            break;
        case 58:
            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 66);
            break;
        case 6:
            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 67);
            break;
        case 73:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                if (Random(2) == 1) {
                    SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 68);
                } else
                    SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 69);
            }
            break;
        case 87:
            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 48);
            break;
        case 78:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 49);
            }
            break;
        case 80:
            if (VARIANT == 0) {
                SET_OFFSET(1);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 50);
            }
            break;
        case 70:
            if (VARIANT == 0) {
                SET_OFFSET(1);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 52);
            }
            break;
        case 65:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                switch (Random(6)) {
                    case 0:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 71);
                        break;
                    case 1:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 72);
                        break;
                    case 2:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 73);
                        break;
                    case 3:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 74);
                        break;
                    case 4:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 75);
                        break;
                    case 5:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 76);
                        break;
                }
            }
            break;
        case 74:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 59);
            }
            break;
        case 55:
            if (VARIANT == 0) {
                SET_OFFSET(1);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 60);
            }
            break;
        case 38:
            if (VARIANT == 0) {
                SET_OFFSET(1);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 61);
            }
            break;
        case 56:
            if (VARIANT == 0) {
                SET_OFFSET(2);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 62);
            }
            break;
        case 39:
            if (VARIANT == 0) {
                SET_OFFSET(1);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 64);
            }
            break;
        case 64:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 63);
            }
            break;
        case 32:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 26);
            }
            break;
        case 33:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 27);
            }
            break;
        case 20:
            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 39);
            break;
        case 23:
            if (ReadBoundedActorTileState(0, Tile.Y, Tile.X) == 255)
                SpawnActorAtPosition(POINT_BITS(Tile), HELICOPTER_ACTOR);
            break;
        case 72:
            if (VARIANT == 0) {
                SET_OFFSET(0);
                SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 40);
            }
            break;
        case 57:
            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 41);
            break;
        case 69:
            if (VARIANT == 0) {
                SET_OFFSET(1);
                switch (Random(4)) {
                    case 0:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 28);
                        break;
                    case 1:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 29);
                        break;
                    case 2:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 30);
                        break;
                    case 3:
                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 31);
                        break;
                }
            }
            break;
        case 40 ... 51:
            if (Random(35) == 12)
                if (VARIANT == 0) {
                    switch (Random(3)) {
                        case 0:
                            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 7);
                            break;
                        case 1:
                            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 8);
                            break;
                        case 2:
                            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 9);
                            break;
                    }
                }
            break;
        case 88 ... 107:
            if (Random(30) < 1)
                if (VARIANT == 0) {
                    switch (Random(3)) {
                        case 0:
                            SPAWN_ON_FREE_TILE(34);
                            break;
                        case 1:
                            SPAWN_ON_FREE_TILE(35);
                            break;
                        case 2:
                            SPAWN_ON_FREE_TILE(36);
                            break;
                    }
                }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00122373 */
#define TERRAIN(TileX, TileY) ReadBoundedTerrainBaseKind(TileX, TileY)
#define SPAWN_AT_VARIANT(Variant, TravelCount, Kind)                                                                   \
    if (VARIANT == (Variant)) {                                                                                        \
        InitialEffectTileTravelCount = TravelCount;                                                                    \
        SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, Kind);                                                                       \
    }
#define SPAWN_AT_EITHER_VARIANT(First, Second, TravelCount, Kind)                                                      \
    if (Random(2) == 1) {                                                                                              \
        SPAWN_AT_VARIANT(First, TravelCount, Kind)                                                                     \
    } else                                                                                                             \
        SPAWN_AT_VARIANT(Second, TravelCount, Kind)
/* FRAME 18 */
void SpawnWorldAndViewportActors(void)
{
    int GridRow, GridColumn;
    TPoint Tile;
    TPoint Offset;
    if (ActorProcessingOptionBytes[1] == 0)
        return;
    Tile.X = Random(LAST_MAP_TILE);
    Tile.Y = Random(LAST_MAP_TILE);
    if (ReadBoundedTerrainSlopeKind(Tile.X, Tile.Y) == FLAT_SLOPE && TERRAIN(Tile.X, Tile.Y) == WATER_TERRAIN &&
        SpawnedSharkCount < 10 && HasActorSpawnConflict(Tile.Y, Tile.X, SHARK_ACTOR, 0) == 0) {
        SpawnActorAtPosition(POINT_BITS(Tile), SHARK_ACTOR);
        SpawnedSharkCount++;
        /* no use: the tile is drawn again below */
        if ((TERRAIN(Tile.X + 2, Tile.Y) == SAND_TERRAIN || TERRAIN(Tile.X - 2, Tile.Y) == SAND_TERRAIN ||
             TERRAIN(Tile.X, Tile.Y + 2) == SAND_TERRAIN || TERRAIN(Tile.X, Tile.Y - 2) == SAND_TERRAIN) &&
            Tile.X > 3)
            Tile.X = Tile.X - 3;
    }
    Tile.X = Random(LAST_MAP_TILE);
    Tile.Y = Random(LAST_MAP_TILE);
    if (ReadBoundedTerrainSlopeKind(Tile.X, Tile.Y) == FLAT_SLOPE && TERRAIN(Tile.X, Tile.Y) == WATER_TERRAIN &&
        SpawnedWhaleCount < 10 && HasActorSpawnConflict(Tile.Y, Tile.X, WHALE_ACTOR, 0) == 0) {
        SpawnActorAtPosition(POINT_BITS(Tile), WHALE_ACTOR);
        SpawnedWhaleCount++;
    }
    for (GridRow = 0; GridRow <= 60; GridRow++) {
        for (GridColumn = 0; GridColumn <= 10; GridColumn++) {
            Tile.X = IsometricGrid[GridColumn][GridRow].X + ViewportOriginX;
            Tile.Y = IsometricGrid[GridColumn][GridRow].Y + ViewportOriginY;
            if (Tile.X < LAST_MAP_TILE && Tile.X > 0 && Tile.Y < LAST_MAP_TILE && Tile.Y > 0) {
                switch (STRUCTURE) {
                    case 112:
                        if (VARIANT == 0) {
                            Offset.X = FacingOffsets[MapFacing][1].X + Tile.X;
                            Offset.Y = FacingOffsets[MapFacing][1].Y + Tile.Y;
                            SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 77);
                            SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 78);
                            SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 79);
                            SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 80);
                        }
                        break;
                    case 124:
                    case 123:
                        if (VARIANT == 0) {
                            /* Offset is not used, as in the original */
                            Offset.X = MissHolidayOffsets[MapFacing][STRUCTURE - 123].X + Tile.X;
                            Offset.Y = MissHolidayOffsets[MapFacing][STRUCTURE - 123].Y + Tile.Y;
                            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, 65);
                        }
                        break;
                    case CONSTRUCTION_SITE:
                        if (VARIANT == 0 && Random(50) == 1)
                            SPAWN_UNLESS_NEAR(Tile.Y, Tile.X, CONSTRUCTION_SITE_ACTOR);
                        break;
                    case 40 ... 51:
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
                        break;
                    case 88 ... 107:
                        if (Random(500) == 1 && IsMapTileVisible(Tile.X, Tile.Y)) {
                            switch (Random(2)) {
                                case 0:
                                    PlaySoundEffect(34);
                                    break;
                                case 1:
                                    PlaySoundEffect(16);
                                    break;
                            }
                        }
                        switch (STRUCTURE) {
                            case 104 ... 107:
                                if (VARIANT == 0) {
                                    Offset.X = StructureOffsets[MapFacing][STRUCTURE - 104].X + Tile.X;
                                    Offset.Y = StructureOffsets[MapFacing][STRUCTURE - 104].Y + Tile.Y;
                                    if (Random(10) == 1)
                                        SPAWN_UNLESS_NEAR(Offset.Y, Offset.X, 51);
                                }
                                break;
                        }
                        break;
                }
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00122c1f */
#define SITE EventSites[StructureKind - 40]
uint8_t NEAR MatchesActorEventSite(uint16_t ActorIndex)
{
    uint8_t Result;
    int StructureKind;
    TPoint BuildingOrigin;
    const TObjectSlotView *With; /* with Slots^[ActorIndex] */
    With = &Slots[ActorIndex];
    StructureKind = ReadBoundedStructureTileKind(With->OriginTileX, With->OriginTileY);
    if (StructureKind >= 40 && StructureKind <= 51) {
        NormalizeMapPoint(MAKE_LONG(With->OriginTileX, With->OriginTileY), &BuildingOrigin);
        if ((SITE.X + BuildingOrigin.X == With->OriginTileX && SITE.Y + BuildingOrigin.Y == With->OriginTileY) ||
            SITE.AlternateX + BuildingOrigin.X == With->OriginTileX ||
            SITE.AlternateY + BuildingOrigin.Y == With->OriginTileY)
            Result = 1;
        else
            Result = 0;
    } else
        Result = 0;
    return Result;
}
#endif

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
#define PLANE_FRAME(Row) CoordinateFrames[Row][(uint16_t)SLOT.KindSpecificValue]
#define VIEWED_FRAME CoordinateFrames[MotionRows[MapFacing][SLOT.KindSpecificState]][(uint16_t)SLOT.KindSpecificValue]
#define SHOW_HEADING(Slot, FirstSprite, Heading)                                                                       \
    Slot.SpriteIndex = (SLOT.Kind - 7) * 8 + (FirstSprite) + SpriteOffsets[MapFacing][Heading]
#define FACE_MOTION SHOW_HEADING(SLOT, 107, SLOT.KindSpecificState)
#define FACE_FRAME SHOW_HEADING(SLOT, 107, PLANE_FRAME(SLOT.KindSpecificState).Direction)
#define SET_STATE(State)                                                                                               \
    SLOT.KindSpecificSelector = State;                                                                                 \
    SLOT.KindSpecificValue = 0
#define SET_MOTION(Motion)                                                                                             \
    SLOT.KindSpecificState = Motion;                                                                                   \
    SLOT.KindSpecificValue = CoordinateFrameRanges[SLOT.KindSpecificState].InitialFrame
#define SET_STATE_AND_MOTION(State, Motion)                                                                            \
    SET_STATE(State);                                                                                                  \
    SLOT.KindSpecificState = Motion;                                                                                   \
    FACE_FRAME
#define HEAD_FOR_MAP_CORNER POINT_BITS(SLOT.KindSpecificFirstWord) = GetNearestMapCorner(POINT_BITS(SLOT.TileX))
#define SITE_TILE_STATE PrimaryActorTileStateMap[SLOT.OriginTileX][SLOT.OriginTileY]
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
    ((ReadBoundedMaxCellHeight(SLOT.TileX, SLOT.TileY) - 1) * 9 +                                                      \
     TerrainSlopeHeights[ReadBoundedTerrainSlopeKind(SLOT.TileX, SLOT.TileY)])
#define ABOVE_GROUND (SLOT.KindSpecificTailWord - 3 > (int)GROUND_HEIGHT)
#define CHANGE_ALTITUDE(Op) SLOT.KindSpecificTailWord = SLOT.KindSpecificTailWord Op 3
#define TOUCH_DOWN                                                                                                     \
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                          \
        PlaySoundEffect(TOUCHDOWN_SOUND);                                                                              \
    SLOT.SkipOcclusionAndTileCleanup = 0;                                                                              \
    SHADOW.SkipOcclusionAndTileCleanup = 0;                                                                            \
    SLOT.KindSpecificTailWord = GROUND_HEIGHT
#define STRUCTURE_BELOW ReadBoundedStructureTileKind(SLOT.TileX, SLOT.TileY)
#define ABOVE_AIRFIELD (STRUCTURE_BELOW >= 40 && STRUCTURE_BELOW <= 51)
#define AT_VARIANT(Field)                                                                                              \
    (ReadBoundedTileVisualVariant(SLOT.TileX, SLOT.TileY) == EventSites[STRUCTURE_BELOW - 40].Field)
#define LIFT_OFF                                                                                                       \
    SLOT.SkipOcclusionAndTileCleanup = 1;                                                                              \
    SHADOW.SkipOcclusionAndTileCleanup = 1;                                                                            \
    CHANGE_ALTITUDE(+);                                                                                                \
    if (IsPackedPositionVisible(POINT_BITS(SLOT.TileX)) != 0)                                                          \
    PlaySoundEffect(TAKE_OFF_SOUND)
#define CLIMB                                                                                                          \
    CHANGE_ALTITUDE(+);                                                                                                \
    if (SLOT.KindSpecificTailWord >= CRUISING_ALTITUDE) {                                                              \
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
    SLOT.PixelOffsetX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    SLOT.PixelOffsetY = VIEWED_FRAME.Y - SLOT.KindSpecificTailWord - 5 +
                        (GetViewCornerHeightOrZero(SLOT.TileX, SLOT.TileY) - 1) * 9 +
                        TerrainSlopeHeights[GetRotatedSlopeKind(SLOT.TileX, SLOT.TileY)] - SpriteHalfHeight;
    SHOW_HEADING(SHADOW, 131, PLANE_FRAME(SLOT.KindSpecificState).Direction);
    SHADOW.PixelOffsetX = VIEWED_FRAME.X - ActorSpriteHalfWidth;
    SHADOW.PixelOffsetY = VIEWED_FRAME.Y - SpriteHalfHeight;
}
void AdvanceActorEventState(uint16_t ActorIndex)
{
    int Unused3, RouteMask, Unused2[2];
    uint8_t MotionEnded; /* or the plane is gone */
    (void)Unused3;
    (void)Unused2;
    MotionEnded = 0;
    if (ActorProcessingOptionBytes[1] == 0)
        return;
    switch (SLOT.Kind) {
        case 7:
        case 8:
        case 9:
            SLOT.KindSpecificValue++;
            if (SLOT.KindSpecificSelector != PARKED_X && SLOT.KindSpecificSelector != PARKED_Y) {
                switch (SLOT.KindSpecificSelector) {
                    case ARRIVING_X:
                    case LANDING_X:
                    case 0 ... LAST_CIRCLING_X:
                    case TAKING_OFF_X:
                    case LEAVING:
                    case ARRIVING_Y:
                    case LANDING_Y:
                    case CIRCLING_Y ... LAST_CIRCLING_Y:
                    case TAKING_OFF_Y:
                        if (SLOT.KindSpecificValue > CoordinateFrameRanges[SLOT.KindSpecificState].LastFrame) {
                            SLOT.KindSpecificValue = 0;
                            SLOT.TileX = SLOT.TileX + MotionDeltas[SLOT.KindSpecificState].X;
                            SLOT.TileY = SLOT.TileY + MotionDeltas[SLOT.KindSpecificState].Y;
                            SHADOW.TileX = SLOT.TileX;
                            SHADOW.TileY = SLOT.TileY;
                        }
                        break;
                    case SKIDDING_X:
                        if (SLOT.KindSpecificValue > CoordinateFrameRanges[0].LastFrame)
                            MotionEnded = 1;
                        break;
                    case SKIDDING_Y:
                        if (SLOT.KindSpecificValue > CoordinateFrameRanges[4].LastFrame)
                            MotionEnded = 1;
                        break;
                    case BRAKING_X:
                        if (SLOT.KindSpecificValue > CoordinateFrameRanges[9].LastFrame) {
                            SET_STATE(PARKED_X);
                        }
                        break;
                    case BRAKING_Y:
                        if (SLOT.KindSpecificValue > CoordinateFrameRanges[12].LastFrame) {
                            SET_STATE(PARKED_Y);
                        }
                        break;
                }
                if (PLANE_FRAME(SLOT.KindSpecificState).X == 31 && PLANE_FRAME(SLOT.KindSpecificState).Y == 15) {
                    switch (SLOT.KindSpecificSelector) {
                        case 0 ... LAST_CIRCLING_X:
                            SLOT.KindSpecificSelector++;
                            if (SLOT.KindSpecificSelector == LAST_CIRCLING_X) {
                                /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                                if (MatchesActorEventSite(ActorIndex)) {
                                    if (SITE_TILE_STATE == 255) {
                                        LAND(LANDING_X, 0);
                                        FACE_MOTION;
                                    } else {
                                        SLOT.KindSpecificSelector = 0;
                                        SET_MOTION(CirclingMotions[SLOT.KindSpecificSelector]);
                                        FACE_MOTION;
                                    }
                                } else {
                                    LEAVE_FOR_MAP_CORNER;
                                }
                            } else {
                                SET_MOTION(CirclingMotions[SLOT.KindSpecificSelector]);
                                FACE_MOTION;
                            }
                            break;
                        case CIRCLING_Y ... LAST_CIRCLING_Y:
                            SLOT.KindSpecificSelector++;
                            if (SLOT.KindSpecificSelector == LAST_CIRCLING_Y) {
                                /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                                if (MatchesActorEventSite(ActorIndex)) {
                                    if (SITE_TILE_STATE == 255) {
                                        LAND(LANDING_Y, 2);
                                        FACE_MOTION;
                                    } else {
                                        SLOT.KindSpecificSelector = CIRCLING_Y;
                                        SET_MOTION(CirclingMotions[SLOT.KindSpecificSelector - CIRCLING_Y]);
                                        FACE_MOTION;
                                    }
                                } else {
                                    LEAVE_FOR_MAP_CORNER;
                                }
                            } else {
                                SET_MOTION(CirclingMotions[SLOT.KindSpecificSelector - CIRCLING_Y]);
                                FACE_MOTION;
                            }
                            break;
                        case ARRIVING_X:
                        case LEAVING:
                        case ARRIVING_Y:
                            RouteMask = 0;
                            if (SLOT.TileX > SLOT.KindSpecificFirstWord)
                                RouteMask = RouteMask + 1;
                            if (SLOT.TileX < SLOT.KindSpecificFirstWord)
                                RouteMask = RouteMask + 2;
                            if (SLOT.TileY > SLOT.KindSpecificSecondWord)
                                RouteMask = RouteMask + 4;
                            if (SLOT.TileY < SLOT.KindSpecificSecondWord)
                                RouteMask = RouteMask + 8;
                            if (RouteMotions[RouteMask] == 255) { /* there */
                                switch (SLOT.KindSpecificSelector) {
                                    case ARRIVING_X:
                                        /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                                        if (MatchesActorEventSite(ActorIndex)) {
                                            if (SITE_TILE_STATE == 255) {
                                                LAND(LANDING_X, 0);
                                                FACE_FRAME;
                                            } else {
                                                CIRCLE(0, 2);
                                            }
                                        } else {
                                            LEAVE_FOR_MAP_CORNER;
                                        }
                                        break;
                                    case LEAVING:
                                        RemoveActorSlot(ActorIndex);
                                        break;
                                    case ARRIVING_Y:
                                        /* land when the airfield is there and free, circle when it is taken, leave when it is gone */
                                        if (MatchesActorEventSite(ActorIndex)) {
                                            if (SITE_TILE_STATE == 255) {
                                                LAND(LANDING_Y, 2);
                                                FACE_FRAME;
                                            } else {
                                                CIRCLE(CIRCLING_Y, 2);
                                            }
                                        } else {
                                            LEAVE_FOR_MAP_CORNER;
                                        }
                                        break;
                                }
                            } else if ((SLOT.KindSpecificSelector < 0 || SLOT.KindSpecificSelector > LAST_CIRCLING_X) &&
                                       (SLOT.KindSpecificSelector < CIRCLING_Y ||
                                        SLOT.KindSpecificSelector > LAST_CIRCLING_Y)) {
                                SET_MOTION(RouteMotions[RouteMask]);
                                FACE_MOTION;
                            }
                            break;
                        case LANDING_X:
                        case LANDING_Y:
                            if (ABOVE_GROUND) {
                                CHANGE_ALTITUDE(-);
                            } else {
                                TOUCH_DOWN;
                            }
                            break;
                        case TAKING_OFF_X:
                        case TAKING_OFF_Y:
                            if (!(ABOVE_GROUND)) {
                                if (ABOVE_AIRFIELD) {
                                    if (AT_VARIANT(PrimaryAscentVariant) || AT_VARIANT(AlternateAscentVariant)) {
                                        SITE_TILE_STATE = 255;
                                        PrimaryActorTileStateMap[SLOT.TileX][SLOT.TileY] = 255;
                                        LIFT_OFF;
                                    }
                                } else {
                                    SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);
                                    RemoveActorSlot(ActorIndex);
                                    MotionEnded = 1;
                                }
                            } else {
                                CLIMB
                            }
                            break;
                        case SKIDDING_X:
                            break;
                        case SKIDDING_Y:
                            break;
                        case BRAKING_X:
                            SET_STATE(PARKED_X);
                            break;
                        case BRAKING_Y:
                            SET_STATE(PARKED_Y);
                            break;
                    }
                } else {
                    switch (SLOT.KindSpecificSelector) {
                        case LANDING_X:
                        case LANDING_Y:
                            if (ABOVE_GROUND) {
                                CHANGE_ALTITUDE(-);
                            } else if (ABOVE_AIRFIELD) {
                                TOUCH_DOWN;
                                if (AT_VARIANT(PrimaryDescentVariant) || AT_VARIANT(AlternateDescentVariant)) {
                                    switch (SLOT.KindSpecificSelector) {
                                        case LANDING_X:
                                            if (HasSabotageKindAtPosition(POINT_BITS(SLOT.TileX),
                                                                          SABOTAGE_RUNWAY_SOAP)) {
                                                SET_STATE_AND_MOTION(SKIDDING_X, 0);
                                            } else {
                                                SET_STATE_AND_MOTION(BRAKING_X, 9);
                                            }
                                            break;
                                        case LANDING_Y:
                                            if (HasSabotageKindAtPosition(POINT_BITS(SLOT.TileX),
                                                                          SABOTAGE_RUNWAY_SOAP)) {
                                                SET_STATE_AND_MOTION(SKIDDING_Y, 2);
                                            } else {
                                                SET_STATE_AND_MOTION(BRAKING_Y, 12);
                                            }
                                            break;
                                    }
                                }
                            } else {
                                SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);
                                MotionEnded = 1;
                                RemoveActorSlot(ActorIndex);
                            }
                            break;
                        case SKIDDING_X:
                            break;
                        case SKIDDING_Y:
                            break;
                        case BRAKING_X:
                            SLOT.KindSpecificState = 9;
                            FACE_FRAME;
                            break;
                        case BRAKING_Y:
                            SLOT.KindSpecificState = 12;
                            FACE_FRAME;
                            break;
                        case TAKING_OFF_X:
                        case TAKING_OFF_Y:
                            if (!(ABOVE_GROUND)) {
                                if (AT_VARIANT(PrimaryAscentVariant) || AT_VARIANT(AlternateAscentVariant)) {
                                    PrimaryActorTileStateMap[SLOT.TileX][SLOT.TileY] = 255;
                                    SITE_TILE_STATE = 255;
                                    LIFT_OFF;
                                }
                            } else {
                                CLIMB
                            }
                            break;
                    }
                }
            } else if (SLOT.KindSpecificValue > 100) {
                switch (SLOT.KindSpecificSelector) {
                    case PARKED_X:
                        TAKE_OFF(TAKING_OFF_X, 10);
                        break;
                    case PARKED_Y:
                        TAKE_OFF(TAKING_OFF_Y, 13);
                        break;
                }
            }
            if (SLOT.KindSpecificSelector != PARKED_X && SLOT.KindSpecificSelector != PARKED_Y && MotionEnded == 0) {
                PlacePlaneSprites(ActorIndex);
            } else if (MotionEnded != 0) {
                switch (SLOT.KindSpecificSelector) {
                    case SKIDDING_X:
                        SKID_OFF_RUNWAY(TileX);
                        break;
                    case SKIDDING_Y:
                        SKID_OFF_RUNWAY(TileY);
                        break;
                }
            }
            break;
    }
}
#undef SLOT
#undef VIEWED_FRAME
#endif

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
        SLOT.KindSpecificState =                                                                                       \
            NextPathStates[ReadBoundedTerrainBaseKind(NextX, NextY) - FIRST_ROAD_TERRAIN][Direction];                  \
        SLOT.Axis = Next;                                                                                              \
    } else {                                                                                                           \
        SpawnActorAtPosition(POINT_BITS(SLOT.TileX), EXPLOSION_ACTOR);                                                 \
        RemoveActorSlot(ActorIndex);                                                                                   \
    }                                                                                                                  \
    SLOT.KindSpecificValue = 0
/* FRAME 10 */
void AdvanceEventActors(void)
{
    uint16_t ActorIndex;
    int RoadPiece;
    for (ActorIndex = 1; ActorIndex <= SOUND_EFFECTS; ActorIndex++) {
        if (SoundReplayCountdowns[ActorIndex - 1] > 0)
            SoundReplayCountdowns[ActorIndex - 1]--;
    }
    for (ActorIndex = FIRST_UPDATED_SLOT; ActorIndex <= LAST_SLOT; ActorIndex++) {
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
                    switch (ROAD_FRAME(SLOT.KindSpecificState).StepAction) {
                        case 0:
                            UpdateRoadTrafficSpriteOffsets(ActorIndex);
                            break;
                        case 1:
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
                            break;
                        case 2:
                            TURN_OFF((2, 3, 6, 17, 18, 21), 3, 7, 0);
                            break;
                        case 3:
                            TURN_ACROSS((2, 5, 6, 17, 20, 21), 0, 2, 4, 0);
                            break;
                        case 4:
                            TURN_OFF((4, 5, 6, 19, 20, 21), 2, 11, 1);
                            break;
                        case 5:
                            TURN_ACROSS((3, 4, 6, 18, 19, 21), 1, 3, 8, 1);
                            break;
                        case 6:
                            TURN_OFF((4, 3, 6, 19, 18, 21), 0, 9, 2);
                            break;
                        case 7:
                            TURN_ACROSS((3, 2, 6, 18, 17, 21), 2, 1, 6, 2);
                            break;
                        case 8:
                            TURN_OFF((2, 5, 6, 17, 20, 21), 1, 5, 3);
                            break;
                        case 9:
                            TURN_ACROSS((4, 5, 6, 19, 20, 21), 3, 0, 10, 3);
                            break;
                        case 10:
                            UpdateRoadTrafficSpriteOffsets(ActorIndex);
                            break;
                        case 11:
                            UpdateRoadTrafficSpriteOffsets(ActorIndex);
                            break;
                        case 12:
                            UpdateRoadTrafficSpriteOffsets(ActorIndex);
                            break;
                        case 13:
                            UpdateRoadTrafficSpriteOffsets(ActorIndex);
                            break;
                        case 255:
                            switch (ROAD_FRAME(SLOT.KindSpecificState).Direction) {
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
                            break;
                    }
                    break;
            }
    }
}
#undef SLOT
#endif
