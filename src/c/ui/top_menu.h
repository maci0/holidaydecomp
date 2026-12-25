/* top_menu.h: routines of UBERMENU.PAS the C calls. */
#ifndef TOP_MENU_H
#define TOP_MENU_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* UBERMENU.TMenuEntryView: one row of the menu table. */
typedef struct TMenuEntryView {
    uint8_t BuildingKind, WeightedTargetPercent, DistanceLookupValue;
    int TileX, TileY;
    uint8_t Condition;
    struct TMenuEntryView *Next;
    union {
        struct {
            int32_t RequestedQuantity;
            int ClassZeroCount;
            int32_t UnitFee;
        } Building; /* case 0 */
        struct {
            int32_t AllocatedQuantity, CategoryRequestedQuantity;
            uint8_t ValueBand, AllocatedPercent;
            int32_t CategoryPrice;
        } Category; /* case 1 */
    } u;
} TMenuEntryView;

/* UBERMENU.Tumenuform. */
typedef struct Tumenuform {
    TFormFields Form;
    void *bild;                                                                                /* TImage */
    void *ScrollUpBitmap, *ScrollUpPressedBitmap, *ScrollDownBitmap, *ScrollDownPressedBitmap; /* TBitmap */
    void *DecreaseBitmap, *DecreasePressedBitmap, *IncreaseBitmap, *IncreasePressedBitmap;
    void *ScrollThumbBitmap, *ScrollTrackBitmap, *MenuButtonBitmap, *MenuButtonPressedBitmap;
    void *CloseBitmap, *ClosePressedBitmap, *PercentGaugeBitmap;
    TBitmapButton RepairButton, LocateButton, DecreaseButton, IncreaseButton, CloseButton;
    uint8_t TitleDragging;
    TPoint TitleDragOffset, TitleDragPosition;
    uint16_t TitleExpandedHeight;
    uint8_t TitleCollapsed;
    void *BackgroundBitmap; /* TBitmap */
    TBitmapSlider ScrollBar;
} Tumenuform;
extern void RefreshMenu(void);
extern uint8_t NEAR TNativeMenuScrollBar_VMT[], NEAR TNativeMenuRepairButton_VMT[], NEAR TNativeMenuLocateButton_VMT[],
    NEAR TNativeMenuDecreaseButton_VMT[], NEAR TNativeMenuIncreaseButton_VMT[], NEAR TNativeMenuCloseButton_VMT[];
extern void MenuControlNoOp(void *UnusedReceiver);

extern void DrawMenuRows(uint16_t UnusedMode);
extern void NEAR DrawMenuModeHeader(int SelectedMode);
extern void LoadMenuText(void *UnusedReceiver);
extern void HideMenu(void *Window);
extern void ShowMenu(Tumenuform *Menu);
/* REF ARGS */ extern void InitializeMenu(Tumenuform *Menu);
#define MENU_ENTRIES_BYTES (501 * 4) /* a far pointer each */
#define MENU_TEXT_LINES_BYTES (11 * 256)
extern void ReleaseMenuResources(Tumenuform *Menu);
extern void Tumenuform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, Tumenuform *Self);
extern uint16_t NEAR GetConstructionBankOffset(uint16_t TileX, uint16_t TileY);
extern uint8_t CanExtendConstructionDragLine(uint16_t TileX, uint16_t TileY);
extern void PlaceSelectedConstructionLine(void);
extern uint8_t CanPlaceConstructionGroundTile(uint16_t TileX, uint16_t TileY);
extern uint8_t TryPlaceOwnedTileLine(uint8_t Owner, uint8_t StartX, uint8_t StartY, uint8_t EndX, uint8_t EndY,
                                     uint8_t *LastX, uint8_t *LastY, int32_t *NewlyOwnedTileCount);
extern uint8_t CanPlaceConstructionCrossingTile(uint16_t TileX, uint16_t TileY);
extern uint16_t NEAR SelectConnectedConstructionTile(uint16_t TileX, uint16_t TileY);
extern uint16_t NEAR SelectConstructionCrossingTile(uint16_t TileX, uint16_t TileY);
extern void PlaceConstructionGroundTile(uint16_t TileX, uint16_t TileY);
extern void NEAR PlaceConstructionCrossingTile(uint16_t TileX, uint16_t TileY);
extern void RefreshAdjacentConstructionTiles(uint16_t TileX, uint16_t TileY);
extern void ReadConstructionDragState(void *StateFile);
extern void WriteConstructionDragState(void *StateFile);

extern void BeginConstructionLineDrag(void);
#endif
