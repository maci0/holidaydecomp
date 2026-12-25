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

/* UIBASE virtual methods: byte offsets in a control's near VMT. A derived object adds its own after the five
   that all controls share. */
#define VMT_ACTIVATE 0x08
#define VMT_ENABLE 0x0C
#define VMT_DISABLE 0x10
#define VMT_DRAW 0x14
#define VMT_RESTORE_BACKGROUND 0x18
#define VMT_ON_STATE_CHANGE 0x1C /* TBitmapToggle */
#define VMT_MOUSE_DOWN 0x1C      /* TBitmapButton */
#define VMT_MOUSE_UP 0x20
#define VMT_ON_ARROW_PRESS 0x1C /* TBitmapSlider */
#define VMT_ON_RELEASE 0x20
#define VMT_ON_PAGE_STEP 0x24
#define VMT_ON_SELECTION_CHANGE 0x1C /* TBitmapList */
#define VMT_POINTER_EVENT 0x20
/* A virtual method of a control: VMT_METHOD(TDrawMethod, Toggle->Label.Control, VMT_DRAW)(Image, Toggle) */
#define VMT_METHOD(Type, Control, Slot) (*(Type NEAR *)((Control).Vmt + (Slot)))

/* A constructor's Vmt argument: the near offset of an object's VMT. Delphi loads it as `mov ax, N; push ax`. */
#define VMT_OFFSET(Table) (_AX = (uint16_t)(Table), _AX)
#define CONTROL_VMT_OFFSET 9 /* of Vmt */

typedef struct TBitmapPercentIndicator {
    TBitmapControl Control;
    TOwnedBitmap *BaseBitmap, *OverlayBitmap;
    int32_t Percent;
} TBitmapPercentIndicator;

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

/* InteractionState: the pressed part of a slider, or none */
#define SLIDER_DECREASE_ARROW 0
#define SLIDER_PAGE_DECREASE 1
#define SLIDER_THUMB 2
#define SLIDER_PAGE_INCREASE 3
#define SLIDER_INCREASE_ARROW 4
#define SLIDER_IDLE 5
#define SLIDER_DECREASE_IMAGE 0
#define SLIDER_INCREASE_IMAGE 1
#define SLIDER_DECREASE_PRESSED_IMAGE 2
#define SLIDER_INCREASE_PRESSED_IMAGE 3
#define SLIDER_THUMB_IMAGE 4
#define SLIDER_TRACK_IMAGE 5
typedef struct TBitmapSlider {
    TBitmapControl Control;
    uint8_t Horizontal;
    TOwnedBitmap *Images[6]; /* SLIDER_*_IMAGE */
    int32_t Minimum, Maximum, Value, Step, Page;
    uint8_t InteractionState;
    int PointerX, PointerY;
    uint8_t Changed;
} TBitmapSlider;

#define LIST_ITEMS_BYTES 0x6400 /* 100 rows of string[255] */
typedef struct TBitmapList {
    TBitmapControl Control;
    TOwnedBitmap *BackgroundBitmap;
    int NormalFontIndex, SelectedFontIndex, RowHeight, VisibleCapacity;
    TCaption *Items;
    int SelectedIndex, ItemCount, FirstVisibleIndex;
} TBitmapList;

extern void *TBitmapControl__Initialize(int InitialLeft, int InitialTop, int InitialWidth, int InitialHeight,
                                        uint8_t InitiallyEnabled, uint16_t Vmt, TBitmapControl *Self);
extern void TBitmapControl__Destroy(uint16_t Outermost, TBitmapControl *Self);
extern void *TBitmapPercentIndicator__Initialize(TOwnedBitmap *BaseBitmapRef, TOwnedBitmap *OverlayBitmapRef,
                                                 int InitialLeft, int InitialTop, int InitialWidth, int InitialHeight,
                                                 uint16_t Vmt, TBitmapPercentIndicator *Self);
extern void *TTextLabel__Initialize(uint8_t *CaptionArg, uint16_t InitialTextAlignment, uint16_t InitialFontIndex,
                                    int InitialLeft, int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt,
                                    TTextLabel *Self);
extern uint8_t NEAR TNativeTextLabel_VMT[]; /* DATEN.TNativeTextLabel */
extern void *TBitmapList__Initialize(TOwnedBitmap *BackgroundBitmapRef, int InitialNormalFontIndex,
                                     int InitialSelectedFontIndex, int InitialRowHeight, int InitialLeft,
                                     int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt,
                                     TBitmapList *Self);
/* REF ARGS 3 4 */ extern void *TBitmapToggle__Initialize(TOwnedBitmap *NormalBitmapRef,
                                                          TOwnedBitmap *SelectedBitmapRef, uint8_t *CaptionArg,
                                                          uint16_t InitialTextAlignment, uint16_t InitialFontIndex,
                                                          int InitialLeft, int InitialTop, int InitialWidth,
                                                          int InitialHeight, uint16_t Vmt, TBitmapToggle *Self);
extern void *TExtendedBitmapToggle__Initialize(TOwnedBitmap *NormalBitmapRef, TOwnedBitmap *SelectedBitmapRef,
                                               uint8_t *CaptionArg, uint16_t InitialTextAlignment,
                                               uint16_t InitialFontIndex, uint16_t InitialSelectedFontIndex,
                                               int InitialLeft, int InitialTop, int InitialWidth, int InitialHeight,
                                               uint16_t Vmt, TExtendedBitmapToggle *Self);
extern void *TBitmapButton__Initialize(TOwnedBitmap *NormalBitmapRef, TOwnedBitmap *PressedBitmapRef,
                                       uint8_t *CaptionArg, uint16_t InitialFontIndex, int InitialLeft, int InitialTop,
                                       int InitialWidth, int InitialHeight, uint16_t Vmt, TBitmapButton *Self);
extern void *TBitmapSlider__Initialize(TOwnedBitmap *DecreaseBitmapRef, TOwnedBitmap *IncreaseBitmapRef,
                                       TOwnedBitmap *DecreasePressedBitmapRef, TOwnedBitmap *IncreasePressedBitmapRef,
                                       TOwnedBitmap *ThumbBitmapRef, TOwnedBitmap *TrackBitmapRef, int InitialLeft,
                                       int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt,
                                       TBitmapSlider *Self);
extern void *TTextInput__Initialize(uint8_t MaximumLength, uint8_t *InitialTextArg, uint16_t InitialInactiveFontIndex,
                                    uint16_t InitialActiveFontIndex, int InitialLeft, int InitialTop, int InitialWidth,
                                    int InitialHeight, uint16_t Vmt, TTextInput *Self);
extern void TTextLabel__Draw(TObject C, void *Self);
extern void TBitmapControl__Draw(TObject C, TBitmapControl *Self);
extern void TBitmapList__Destroy(uint16_t Outermost, TBitmapList *Self);
extern uint8_t TBitmapList__CanScrollBackward(TBitmapList *Self);
extern uint8_t TBitmapList__CanScrollForward(TBitmapList *Self);
extern uint8_t HasValidListSelection(TBitmapList *Selection);
/* ShiftState of a list's pointer event: ssLeft, and ssLeft with ssDouble */
#define LIST_SELECT_SHIFT 0x08
#define LIST_ACTIVATE_SHIFT 0x48
extern void TBitmapList__Draw(void *C, TBitmapList *Self);
extern uint8_t TBitmapList__HandlePointerEvent(uint16_t PointerX, uint16_t PointerY, uint8_t ShiftState, TObject Image,
                                               TBitmapList *Self);
extern void BeginSliderInteraction(uint8_t HitPart, TBitmapSlider *Slider);
extern void FinishSliderInteraction(uint8_t HitPart, TBitmapSlider *Slider);
extern uint8_t HandleTextInputKeyDown(uint16_t Key, uint8_t ShiftFlags, TObject Image, void *BackgroundSlot,
                                      TTextInput *Input);
extern void InsertTextInputCharacter(int8_t CharacterCode, TTextInput *Input);
extern uint8_t HandleTextInputPointer(uint16_t PointerX, uint16_t PointerY, TObject Image, void *BackgroundSlot,
                                      TTextInput *Input);
extern void TBitmapList__OnSelectionChange(TBitmapList *Self);
extern void TBitmapToggle__Draw(void *C, TBitmapToggle *Self);
extern uint8_t SelectBitmapToggleAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle);
extern void TBitmapToggle__ClearSelection(TObject C, TBitmapToggle *Self);
extern void TBitmapToggle__OnStateChange(TBitmapToggle *Self);
extern uint8_t ToggleSelectionAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle);
extern void TBitmapButton__Draw(void *C, TBitmapButton *Self);
extern uint8_t TBitmapControl__HandleMouseDown(uint16_t X, uint16_t Y, TObject C, void *Self);
extern uint8_t TBitmapControl__HandleMouseUp(uint16_t X, uint16_t Y, TObject C, void *Self);
extern uint8_t HandleSliderMouseDown(int PointerX, int PointerY, TObject Image, TBitmapSlider *Slider);
extern uint8_t HandleSliderMouseMove(int PointerX, int PointerY, TObject Image, TBitmapSlider *Slider);
extern uint8_t HandleSliderMouseUp(int PointerX, int PointerY, TObject Image, TBitmapSlider *Slider);
extern void TBitmapSlider__Draw(void *C, TBitmapSlider *Self);
extern void TBitmapSlider__OnArrowPress(TBitmapSlider *Self);
extern void TBitmapSlider__OnRelease(TBitmapSlider *Self);
extern void TBitmapSlider__OnPageStep(TBitmapSlider *Self);
extern void TTextInput__Draw(TObject C, TTextInput *Self);
extern void SelectBitmapToggle(TObject Image, TBitmapToggle *Toggle);
extern void ToggleBitmapSelection(TObject Image, TBitmapToggle *Toggle);

#endif
