/* info_box.h: routines of INFOBOXU.PAS the C calls. */
#ifndef INFO_BOX_H
#define INFO_BOX_H

#include "types.h"
#include "vcl.h"

/* INFOBOXU.TInfoBoxButton, one MAP.InfoBoxTables button row. */
typedef struct TInfoBoxButton {
    int Left, Width, Height;
    uint8_t Text[31]; /* string[30] */
    int8_t ReleasedBitmapIndex, PressedBitmapIndex;
    uint8_t Visible, Pressed;
    int Top;
} TInfoBoxButton;

/* INFOBOXU.TInfoGroupLayout. */
typedef struct TInfoGroupLayout {
    int MinimumWindowWidth, HeightAdvance;
    uint8_t HasHeader;
    uint8_t Text[51]; /* string[50] */
    int HeaderLeft, HeaderWidth;
    uint8_t HasFooter;
    int FooterLeft, FooterWidth;
} TInfoGroupLayout;

/* INFOBOXU.TInfoBoxTextRowLayout. */
typedef struct TInfoBoxTextRow {
    int HeightAdvance, LeadingTextLeft, LeadingTextRight, ValueTextLeft, ValueTextRight;
    int TrailingTextLeft, TrailingTextRight, Spare, MinimumWindowWidth;
} TInfoBoxTextRow;

/* INFOBOXU.TInfoBoxState, the TInfobox2 form's fields. */
typedef struct TInfoBoxState {
    TFormFields Form;
    void *Image; /* TImage */
    uint8_t UseStoredScreenPosition;
    uint8_t (*RowVisibilityMasks)[17]; /* by DisplayMode: one flag per text row */
    TInfoBoxTextRow *TextRows;
    int *WidthRef, *HeightRef;
    uint8_t (*TextPairs)[2][256];  /* leading and trailing string by row */
    uint16_t (*TextAlignments)[3]; /* leading, trailing, value */
    TCaption *Labels;              /* terrain names */
    int LayoutHeight, LayoutWidth;
    uint8_t Kind, MaxTerrainCornerHeight, BaseTerrainKind;
    int8_t DisplayMode;
    uint8_t DistanceLookupValue, Condition;
    int32_t Money;
    int32_t UnitValue;
    int CountOrPercent;
    uint8_t ValueRatioScore;
    struct TPlacementNode *Placement;
    uint8_t *Building;
    struct TRegionState *Region;
    void *Bitmaps[9]; /* TBitmap */
    int32_t PackedMapPoint;
    uint8_t InfoBoxActive;
} TInfoBoxState;

#ifdef HD
#define UNTRACKED_BUILDING_MODE -1 /* a building without a node: its name and the close button */
#endif
extern void DrawInfoBoxReleasedButton(int8_t ButtonIndex, TInfoBoxState *Info);
extern void DrawInfoGroupHeader(int8_t Group, TInfoBoxState *Info);
extern void DrawInfoGroupFooter(int8_t Group, TInfoBoxState *Info);
extern void UpdateInfoBoxDescriptor(TInfoBoxState *Info);
extern void DrawInfoBoxTextRow(int8_t RowIndex, TInfoBoxState *Info);
extern void DrawInfoGroup(int8_t Group, TInfoBoxState *Info);
extern void DrawVisibleInfoBoxSections(TInfoBoxState *Info);
/* REF ARGS */ extern void PositionAndShowInfoBox(int AnchorX, int AnchorY, int32_t MapPoint, TInfoBoxState *Info);
extern void ShowInfoBoxByCursor(int AnchorX, int AnchorY, int32_t MapPoint, TInfoBoxState *Info);
extern void RedrawInfoBox(TInfoBoxState *Info);
extern void TInfoBoxState__ShowAtStoredPosition(TInfoBoxState *Self);
extern void HideInfoBox(TInfoBoxState *Info);
extern void LoadInfoBoxData(TInfoBoxState *Info);
extern void InitializeInfoBoxEntryBitmaps(void *UnusedWindow);
extern void InitializeInfoBox(TInfoBoxState *Info);
extern void FreeInfoBoxResources(TInfoBoxState *Window);
extern void DispatchInfoBoxAction(int8_t Action, TInfoBoxState *State);

#endif
