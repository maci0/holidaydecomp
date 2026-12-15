/* bitmap_controls.h: routines of UIBASE.PAS the C calls. */
#ifndef BITMAP_CONTROLS_H
#define BITMAP_CONTROLS_H

#include "types.h"

typedef void *TOwnedBitmap; /* a TBitmap; UIBASE.POwnedBitmapReference points at one */

/* UIBASE objects. Fields of a derived object follow its parent's; the near VMT offset sits after the
   TBitmapControlBase fields, the first object with virtual methods. */
typedef struct TBitmapControl {
    int Top, Left, Width, Height;
    uint8_t Enabled;
    uint16_t Vmt;
} TBitmapControl;

/* Method at byte Slot of a control's near VMT: VMT_METHOD(TDrawMethod, Toggle->Label.Control, 0x14)(Image, Toggle) */
#define VMT_METHOD(Type, Control, Slot) (*(Type NEAR *)((Control).Vmt + (Slot)))

typedef struct TTextLabel {
    TBitmapControl Control;
    uint8_t Text[256]; /* string */
    uint16_t TextAlignment, FontIndex;
} TTextLabel;

typedef struct TBitmapToggle {
    TTextLabel Label;
    uint8_t Selected;
    TOwnedBitmap *NormalBitmap, *SelectedBitmap;
} TBitmapToggle;

typedef struct TExtendedBitmapToggle {
    TBitmapToggle Toggle;
    uint16_t SelectedFontIndex;
} TExtendedBitmapToggle;

typedef struct TTextInput {
    TBitmapControl Control;
    uint16_t InactiveFontIndex, ActiveFontIndex;
    uint8_t Focused, UnusedTextInputByte;
    uint8_t Text[256]; /* string */
    uint8_t Cursor, MaxLength;
} TTextInput;

typedef struct TBitmapButton {
    TBitmapControl Control;
    uint8_t Pressed;
    TOwnedBitmap *NormalBitmap, *PressedBitmap;
    uint8_t Text[256]; /* string */
    uint16_t FontIndex;
} TBitmapButton;

typedef struct TBitmapSlider {
    TBitmapControl Control;
    uint8_t Horizontal;
    TOwnedBitmap *Images[6];
    int32_t Minimum, Maximum, Value, Step, Page;
    uint8_t InteractionState;
    int PointerX, PointerY;
    uint8_t Changed;
} TBitmapSlider;

typedef struct TBitmapList {
    TBitmapControl Control;
    TOwnedBitmap *BackgroundBitmap;
    int NormalFontIndex, SelectedFontIndex, RowHeight, VisibleCapacity;
    void *Items;
    int SelectedIndex, ItemCount, FirstVisibleIndex;
} TBitmapList;

extern void TTextLabel__Draw(TObject C, void *Self);
extern void TBitmapControl__Draw(TObject C, TBitmapControl *Self);
extern void TBitmapList__Destroy(uint16_t Outermost, void *Self);
extern uint8_t TBitmapList__CanScrollBackward(TBitmapList *Self);
extern uint8_t TBitmapList__CanScrollForward(TBitmapList *Self);
extern uint8_t HasValidListSelection(TBitmapList *Selection);
extern uint8_t TBitmapList__HandlePointerEvent(uint16_t PointerX, uint16_t PointerY, uint8_t ShiftState, TObject Image,
                                               void *Self);
extern void TBitmapList__OnSelectionChange(TBitmapList *Self);
extern void TBitmapToggle__Draw(void *C, TBitmapToggle *Self);
extern uint8_t SelectBitmapToggleAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle);
extern void TBitmapToggle__ClearSelection(TObject C, TBitmapToggle *Self);
extern void TBitmapToggle__OnStateChange(TBitmapToggle *Self);
extern uint8_t ToggleSelectionAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle);
extern void TBitmapButton__Draw(void *C, TBitmapButton *Self);
extern uint8_t TBitmapControl__HandleMouseDown(uint16_t X, uint16_t Y, TObject C, void *Self);
extern uint8_t TBitmapControl__HandleMouseUp(uint16_t X, uint16_t Y, TObject C, void *Self);
extern uint8_t HandleSliderMouseDown(uint16_t X, uint16_t Y, TObject Image, void *Slider);
extern uint8_t HandleSliderMouseMove(uint16_t X, uint16_t Y, TObject Image, void *Slider);
extern uint8_t HandleSliderMouseUp(uint16_t X, uint16_t Y, TObject Image, void *Slider);
extern void TBitmapSlider__OnArrowPress(TBitmapSlider *Self);
extern void TBitmapSlider__OnRelease(TBitmapSlider *Self);
extern void TBitmapSlider__OnPageStep(TBitmapSlider *Self);
extern void TTextInput__Draw(TObject C, TTextInput *Self);

#endif
