/* UIBASE.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "render/bitmap_controls.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180002 */
void *TBitmapControl__Initialize(int InitialLeft, int InitialTop, int InitialWidth, int InitialHeight,
                                 uint8_t InitiallyEnabled, uint16_t Vmt, TBitmapControl *Self)
{
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        Self->Top = InitialTop;
        Self->Left = InitialLeft;
        Self->Width = InitialWidth;
        Self->Height = InitialHeight;
        Self->Enabled = InitiallyEnabled;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018003e */
void TBitmapControl__Destroy(uint16_t Outermost, TBitmapControl *Self)
{
    ObjectDone(CONTROL_VMT_OFFSET);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018004d */
void MarkControlEnabled(TBitmapControl *Control)
{
    Control->Enabled = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018005c */
void MarkControlDisabled(TBitmapControl *Control)
{
    Control->Enabled = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018006b */
uint8_t ControlContainsPoint(int PointerX, int PointerY, TBitmapControl *Control)
{
    return Control->Enabled && PointerX >= Control->Left && PointerY >= Control->Top &&
           Control->Left + Control->Width >= PointerX && Control->Top + Control->Height >= PointerY;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001800b3 */
void TBitmapControlBase__Activate(TBitmapControl *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001800ba */
void TBitmapControl__Enable(TObject C, TBitmapControl *Self)
{
    if (Self->Enabled == 0)
        VMT_METHOD(TDrawMethod, *Self, VMT_DRAW)(C, Self);
    MarkControlEnabled(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001800e4 */
void TBitmapControl__Disable(TObject C, void *Back, TBitmapControl *Self)
{
    if (Self->Enabled != 0)
        VMT_METHOD(TRestoreMethod, *Self, VMT_RESTORE_BACKGROUND)(C, Back, Self);
    MarkControlDisabled(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180116 */
void TBitmapControl__Draw(TObject C, TBitmapControl *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018011d */
void TBitmapControl__RestoreBackground(void *C, void **Back, TBitmapControl *Self)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Back));
    BitBlt(DestinationDC, Self->Left, Self->Top, Self->Width, Self->Height, SourceDC, Self->Left, Self->Top, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180181 */
void *TBitmapPercentIndicator__Initialize(TOwnedBitmap *BaseBitmapRef, TOwnedBitmap *OverlayBitmapRef, int InitialLeft,
                                          int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt,
                                          TBitmapPercentIndicator *Self)
{
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapControl__Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0, INHERITED, &Self->Control);
        Self->BaseBitmap = BaseBitmapRef;
        Self->OverlayBitmap = OverlayBitmapRef;
        Self->Percent = 0;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001801dc */
void TBitmapPercentIndicator__Draw(void *C, TBitmapPercentIndicator *Self)
{
    uint16_t DestinationDC, SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->BaseBitmap));
    BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Width, Self->Control.Height, SourceDC, 0,
           0, SRCCOPY);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->OverlayBitmap));
    BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top,
           (int)((int32_t)Self->Control.Width * Self->Percent / 100), Self->Control.Height, SourceDC, 0, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001802a2 */
void *TTextLabel__Initialize(uint8_t *CaptionArg, uint16_t InitialTextAlignment, uint16_t InitialFontIndex,
                             int InitialLeft, int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt,
                             TTextLabel *Self)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapControl__Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0, INHERITED, &Self->Control);
        PStrStore(Caption, Self->Text, 255);
        Self->TextAlignment = InitialTextAlignment;
        Self->FontIndex = InitialFontIndex;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180316 */
void *TBitmapList__Initialize(TOwnedBitmap *BackgroundBitmapRef, int InitialNormalFontIndex,
                              int InitialSelectedFontIndex, int InitialRowHeight, int InitialLeft, int InitialTop,
                              int InitialWidth, int InitialHeight, uint16_t Vmt, TBitmapList *Self)
{
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapControl__Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0, INHERITED, &Self->Control);
        Self->Items = GetMem(LIST_ITEMS_BYTES);
        Self->NormalFontIndex = InitialNormalFontIndex;
        Self->SelectedFontIndex = InitialSelectedFontIndex;
        Self->RowHeight = InitialRowHeight;
        Self->BackgroundBitmap = BackgroundBitmapRef;
        Self->SelectedIndex = 0;
        Self->ItemCount = 0;
        Self->VisibleCapacity = Self->Control.Height / Self->RowHeight;
        Self->FirstVisibleIndex = 1;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018039d */
void TBitmapList__Destroy(uint16_t Outermost, TBitmapList *Self)
{
    TBitmapControl__Destroy(INHERITED, &Self->Control);
    FreeMem(Self->Items, LIST_ITEMS_BYTES);
    ObjectDone(CONTROL_VMT_OFFSET);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001803cc */
uint8_t TBitmapList__CanScrollBackward(TBitmapList *Self)
{
    return Self->FirstVisibleIndex > 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001803e7 */
uint8_t TBitmapList__CanScrollForward(TBitmapList *Self)
{
    return Self->ItemCount - Self->VisibleCapacity >= Self->FirstVisibleIndex;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180409 */
uint8_t HasValidListSelection(TBitmapList *Selection)
{
    return Selection->SelectedIndex > 0 && Selection->SelectedIndex <= Selection->ItemCount;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180431 */
/* IF CHAIN */
uint8_t TBitmapList__HandlePointerEvent(uint16_t PointerX, uint16_t PointerY, uint8_t ShiftState, TObject Image,
                                        TBitmapList *Self)
{
    uint8_t Result;
    int ClickedIndex;
    Result = 0;
    if (ControlContainsPoint(PointerX, PointerY, &Self->Control)) {
        if (ShiftState == LIST_ACTIVATE_SHIFT) {
            ClickedIndex = (int)(PointerY - Self->Control.Top) / Self->RowHeight + Self->FirstVisibleIndex;
            if (ClickedIndex == Self->SelectedIndex) {
                VMT_METHOD(TPlainMethod, Self->Control, VMT_ON_SELECTION_CHANGE)(Self);
                VMT_METHOD(TPlainMethod, Self->Control, VMT_ACTIVATE)(Self);
            }
        } else if (ShiftState == LIST_SELECT_SHIFT) {
            ClickedIndex = (int)(PointerY - Self->Control.Top) / Self->RowHeight + Self->FirstVisibleIndex;
            if (ClickedIndex > Self->ItemCount)
                ClickedIndex = 0;
            if (ClickedIndex != Self->SelectedIndex) {
                Result = 1;
                Self->SelectedIndex = ClickedIndex;
                VMT_METHOD(TDrawMethod, Self->Control, VMT_DRAW)(Image, Self);
                VMT_METHOD(TPlainMethod, Self->Control, VMT_ON_SELECTION_CHANGE)(Self);
            }
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001804ed */
void TBitmapList__Draw(void *C, TBitmapList *Self)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->BackgroundBitmap)); /* BackgroundBitmap^ */
    BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Width, Self->Control.Height, SourceDC, 0,
           0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180552 */
void TBitmapList__OnSelectionChange(TBitmapList *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180559 */
void *TBitmapToggle__Initialize(TOwnedBitmap *NormalBitmapRef, TOwnedBitmap *SelectedBitmapRef, uint8_t *CaptionArg,
                                uint16_t InitialTextAlignment, uint16_t InitialFontIndex, int InitialLeft,
                                int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt, TBitmapToggle *Self)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TTextLabel__Initialize(Caption, InitialTextAlignment, InitialFontIndex, InitialLeft, InitialTop, InitialWidth,
                               InitialHeight, INHERITED, &Self->Label);
        Self->NormalBitmap = NormalBitmapRef;
        Self->SelectedBitmap = SelectedBitmapRef;
        Self->Selected = 0;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001805d6 */
void TBitmapToggle__Draw(void *C, TBitmapToggle *Self)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    if (Self->Selected != 0)
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->SelectedBitmap));
    else
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->NormalBitmap));
    /* the original passes Height for both the blit width and height */
    BitBlt(DestinationDC, Self->Label.Control.Left, Self->Label.Control.Top, Self->Label.Control.Height,
           Self->Label.Control.Height, SourceDC, 0, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180666 */
uint8_t SelectBitmapToggleAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle)
{
    if (ControlContainsPoint(PointerX, PointerY, &Toggle->Label.Control) != 0 && Toggle->Selected == 0) {
        Toggle->Selected = 1;
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ON_STATE_CHANGE)(Toggle);
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ACTIVATE)(Toggle);
        VMT_METHOD(TDrawMethod, Toggle->Label.Control, VMT_DRAW)(Image, Toggle);
        return 1;
    }
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001806c7 */
void SelectBitmapToggle(TObject Image, TBitmapToggle *Toggle)
{
    Toggle->Selected = 1;
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ON_STATE_CHANGE)(Toggle);
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, 8)(Toggle);
    VMT_METHOD(TDrawMethod, Toggle->Label.Control, VMT_DRAW)(Image, Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001806fe */
void TBitmapToggle__ClearSelection(TObject C, TBitmapToggle *Self)
{
    if (Self->Selected != 0) {
        Self->Selected = 0;
        VMT_METHOD(TDrawMethod, Self->Label.Control, VMT_DRAW)(C, Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180725 */
void TBitmapToggle__OnStateChange(TBitmapToggle *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018072c */
void *TExtendedBitmapToggle__Initialize(TOwnedBitmap *NormalBitmapRef, TOwnedBitmap *SelectedBitmapRef,
                                        uint8_t *CaptionArg, uint16_t InitialTextAlignment, uint16_t InitialFontIndex,
                                        uint16_t InitialSelectedFontIndex, int InitialLeft, int InitialTop,
                                        int InitialWidth, int InitialHeight, uint16_t Vmt, TExtendedBitmapToggle *Self)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapToggle__Initialize(NormalBitmapRef, SelectedBitmapRef, Caption, InitialTextAlignment, InitialFontIndex,
                                  InitialLeft, InitialTop, InitialWidth, InitialHeight, INHERITED, &Self->Toggle);
        Self->SelectedFontIndex = InitialSelectedFontIndex;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180797 */
uint8_t ToggleSelectionAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle)
{
    if (ControlContainsPoint(PointerX, PointerY, &Toggle->Label.Control)) {
        Toggle->Selected = Toggle->Selected == 0;
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ON_STATE_CHANGE)(Toggle);
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ACTIVATE)(Toggle);
        VMT_METHOD(TDrawMethod, Toggle->Label.Control, VMT_DRAW)(Image, Toggle);
        return 1;
    }
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001807fa */
void ToggleBitmapSelection(TObject Image, TBitmapToggle *Toggle)
{
    Toggle->Selected = Toggle->Selected == 0;
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ON_STATE_CHANGE)(Toggle);
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, VMT_ACTIVATE)(Toggle);
    VMT_METHOD(TDrawMethod, Toggle->Label.Control, VMT_DRAW)(Image, Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018083b */
void *TBitmapButton__Initialize(TOwnedBitmap *NormalBitmapRef, TOwnedBitmap *PressedBitmapRef, uint8_t *CaptionArg,
                                uint16_t InitialFontIndex, int InitialLeft, int InitialTop, int InitialWidth,
                                int InitialHeight, uint16_t Vmt, TBitmapButton *Self)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapControl__Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0, INHERITED, &Self->Control);
        Self->NormalBitmap = NormalBitmapRef;
        Self->PressedBitmap = PressedBitmapRef;
        Self->Pressed = 0;
        PStrStore(Caption, Self->Text, 255);
        Self->FontIndex = InitialFontIndex;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001808cb */
void TBitmapButton__Draw(void *C, TBitmapButton *Self)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    if (Self->Pressed != 0)
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->PressedBitmap));
    else
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->NormalBitmap));
    BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Width, Self->Control.Height, SourceDC, 0,
           0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180958 */
uint8_t TBitmapButton__HandleMouseDown(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    if (ControlContainsPoint(PointerX, PointerY, &Self->Control)) {
        Self->Pressed = 1;
        VMT_METHOD(TDrawMethod, Self->Control, VMT_DRAW)(C, Self);
        return 1;
    }
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180998 */
uint8_t TBitmapButton__HandleMouseUp(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    if (Self->Pressed != 0) {
        Self->Pressed = 0;
        VMT_METHOD(TDrawMethod, Self->Control, VMT_DRAW)(C, Self);
        if (ControlContainsPoint(PointerX, PointerY, &Self->Control) != 0)
            VMT_METHOD(TPlainMethod, Self->Control, 8)(Self); /* Activate */
        return 1;
    }
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001809eb */
void *TBitmapSlider__Initialize(TOwnedBitmap *DecreaseBitmapRef, TOwnedBitmap *IncreaseBitmapRef,
                                TOwnedBitmap *DecreasePressedBitmapRef, TOwnedBitmap *IncreasePressedBitmapRef,
                                TOwnedBitmap *ThumbBitmapRef, TOwnedBitmap *TrackBitmapRef, int InitialLeft,
                                int InitialTop, int InitialWidth, int InitialHeight, uint16_t Vmt, TBitmapSlider *Self)
{
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapControl__Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0, INHERITED, &Self->Control);
        Self->Horizontal = InitialWidth >= InitialHeight;
        Self->Images[SLIDER_DECREASE_IMAGE] = DecreaseBitmapRef;
        Self->Images[SLIDER_INCREASE_IMAGE] = IncreaseBitmapRef;
        Self->Images[SLIDER_DECREASE_PRESSED_IMAGE] = DecreasePressedBitmapRef;
        Self->Images[SLIDER_INCREASE_PRESSED_IMAGE] = IncreasePressedBitmapRef;
        Self->Images[SLIDER_THUMB_IMAGE] = ThumbBitmapRef;
        Self->Images[SLIDER_TRACK_IMAGE] = TrackBitmapRef;
        Self->Control.Top = InitialTop; /* set again, as the original does */
        Self->Control.Left = InitialLeft;
        Self->Control.Width = InitialWidth;
        Self->Control.Height = InitialHeight;
        Self->Minimum = 0;
        Self->Maximum = 100;
        Self->Value = 1;
        Self->Step = 1;
        Self->Page = 10;
        Self->InteractionState = SLIDER_IDLE;
        Self->PointerX = 0;
        Self->PointerY = 0;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180aec */
/* The thumb moves over SLIDER_TRAVEL: the length less two arrows and the thumb, all as long as the slider is thick. */
#define SLIDER_TRAVEL(Length, Thickness) ((Length) - 3 * (Thickness))
#define THUMB_OFFSET(Slider, Length, Thickness)                                                                        \
    ((int32_t)((int32_t)SLIDER_TRAVEL(Length, Thickness) * ((Slider)->Value - (Slider)->Minimum)) /                    \
     ((Slider)->Maximum - (Slider)->Minimum))
#define SLIDER_IMAGE_DC(Slider, Image) TCanvas__GetHandle(TBitmap__GetCanvas(*(Slider)->Images[Image]))
void TBitmapSlider__Draw(void *C, TBitmapSlider *Self)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    SourceDC = SLIDER_IMAGE_DC(Self, SLIDER_TRACK_IMAGE);
    if (Self->Horizontal != 0) {
        BitBlt(DestinationDC, Self->Control.Left + Self->Control.Height, Self->Control.Top,
               Self->Control.Width - 2 * Self->Control.Height, Self->Control.Height, SourceDC, 0, 0, SRCCOPY);
    } else
        BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top + Self->Control.Width, Self->Control.Width,
               Self->Control.Height - 2 * Self->Control.Width, SourceDC, 0, 0, SRCCOPY);
    if (Self->InteractionState == SLIDER_DECREASE_ARROW)
        SourceDC = SLIDER_IMAGE_DC(Self, SLIDER_DECREASE_PRESSED_IMAGE);
    else
        SourceDC = SLIDER_IMAGE_DC(Self, SLIDER_DECREASE_IMAGE);
    if (Self->Horizontal != 0) {
        BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Height, Self->Control.Height,
               SourceDC, 0, 0, SRCCOPY);
    } else
        BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Width, Self->Control.Width, SourceDC,
               0, 0, SRCCOPY);
    if (Self->InteractionState == SLIDER_INCREASE_ARROW)
        SourceDC = SLIDER_IMAGE_DC(Self, SLIDER_INCREASE_PRESSED_IMAGE);
    else
        SourceDC = SLIDER_IMAGE_DC(Self, SLIDER_INCREASE_IMAGE);
    if (Self->Horizontal != 0) {
        BitBlt(DestinationDC, Self->Control.Left + Self->Control.Width - Self->Control.Height, Self->Control.Top,
               Self->Control.Height, Self->Control.Height, SourceDC, 0, 0, SRCCOPY);
    } else
        BitBlt(DestinationDC, Self->Control.Left, Self->Control.Top + Self->Control.Height - Self->Control.Width,
               Self->Control.Width, Self->Control.Width, SourceDC, 0, 0, SRCCOPY);
    if (Self->Maximum - Self->Minimum != 0) {
        SourceDC = SLIDER_IMAGE_DC(Self, SLIDER_THUMB_IMAGE);
        if (Self->Horizontal != 0) {
            BitBlt(DestinationDC,
                   (int)((int32_t)(Self->Control.Left + Self->Control.Height) +
                         THUMB_OFFSET(Self, Self->Control.Width, Self->Control.Height)),
                   Self->Control.Top, Self->Control.Height, Self->Control.Height, SourceDC, 0, 0, SRCCOPY);
        } else
            BitBlt(DestinationDC, Self->Control.Left,
                   (int)((int32_t)(Self->Control.Top + Self->Control.Width) +
                         THUMB_OFFSET(Self, Self->Control.Height, Self->Control.Width)),
                   Self->Control.Width, Self->Control.Width, SourceDC, 0, 0, SRCCOPY);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180e21 */
void BeginSliderInteraction(uint8_t HitPart, TBitmapSlider *Slider)
{
    Slider->InteractionState = HitPart;
    switch (Slider->InteractionState) {
        case SLIDER_DECREASE_ARROW:
        case SLIDER_INCREASE_ARROW:
            Slider->Changed = 1;
            VMT_METHOD(TPlainMethod, Slider->Control, VMT_ON_ARROW_PRESS)(Slider);
            break;
        case SLIDER_PAGE_DECREASE:
            Slider->Value = Slider->Value - Slider->Page;
            if (Slider->Value < Slider->Minimum)
                Slider->Value = Slider->Minimum;
            Slider->InteractionState = SLIDER_IDLE;
            Slider->Changed = 1;
            VMT_METHOD(TPlainMethod, Slider->Control, VMT_ON_PAGE_STEP)(Slider);
            break;
        case SLIDER_PAGE_INCREASE:
            Slider->Value = Slider->Value + Slider->Page;
            if (Slider->Value > Slider->Maximum)
                Slider->Value = Slider->Maximum;
            Slider->InteractionState = SLIDER_IDLE;
            Slider->Changed = 1;
            VMT_METHOD(TPlainMethod, Slider->Control, VMT_ON_PAGE_STEP)(Slider);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180f10 */
void FinishSliderInteraction(uint8_t HitPart, TBitmapSlider *Slider)
{
    if (Slider->InteractionState == HitPart) {
        switch (Slider->InteractionState) {
            case SLIDER_DECREASE_ARROW:
                Slider->Value = Slider->Value - Slider->Step;
                if (Slider->Value < Slider->Minimum)
                    Slider->Value = Slider->Minimum;
                Slider->Changed = 1;
                VMT_METHOD(TPlainMethod, Slider->Control, VMT_ON_RELEASE)(Slider);
                break;
            case SLIDER_INCREASE_ARROW:
                Slider->Value = Slider->Value + Slider->Step;
                if (Slider->Value > Slider->Maximum)
                    Slider->Value = Slider->Maximum;
                Slider->Changed = 1;
                VMT_METHOD(TPlainMethod, Slider->Control, VMT_ON_RELEASE)(Slider);
                break;
        }
    }
    Slider->InteractionState = SLIDER_IDLE;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180fe3 */
uint8_t HandleSliderMouseDown(int PointerX, int PointerY, TObject Image, TBitmapSlider *Slider)
{
    Slider->Changed = 0;
    if (ControlContainsPoint(PointerX, PointerY, &Slider->Control) && Slider->Maximum - Slider->Minimum != 0) {
        Slider->PointerX = PointerX - Slider->Control.Left;
        Slider->PointerY = PointerY - Slider->Control.Top;
        if (Slider->Horizontal != 0) {
            if (Slider->PointerX <= Slider->Control.Height)
                BeginSliderInteraction(SLIDER_DECREASE_ARROW, Slider);
            else if ((int32_t)Slider->PointerX <=
                     (int32_t)Slider->Control.Height +
                         THUMB_OFFSET(Slider, Slider->Control.Width, Slider->Control.Height))
                BeginSliderInteraction(SLIDER_PAGE_DECREASE, Slider);
            else if ((int32_t)Slider->PointerX <=
                     (int32_t)(2 * Slider->Control.Height) +
                         THUMB_OFFSET(Slider, Slider->Control.Width, Slider->Control.Height))
                BeginSliderInteraction(SLIDER_THUMB, Slider);
            else if (Slider->Control.Width - Slider->Control.Height >= Slider->PointerX)
                BeginSliderInteraction(SLIDER_PAGE_INCREASE, Slider);
            else
                BeginSliderInteraction(SLIDER_INCREASE_ARROW, Slider);
            Slider->PointerX = (int)((int32_t)Slider->PointerX -
                                     ((int32_t)Slider->Control.Height +
                                      THUMB_OFFSET(Slider, Slider->Control.Width, Slider->Control.Height)));
        } else {
            if (Slider->PointerY <= Slider->Control.Width)
                BeginSliderInteraction(SLIDER_DECREASE_ARROW, Slider);
            else if ((int32_t)Slider->PointerY <=
                     (int32_t)Slider->Control.Width +
                         THUMB_OFFSET(Slider, Slider->Control.Height, Slider->Control.Width))
                BeginSliderInteraction(SLIDER_PAGE_DECREASE, Slider);
            else if ((int32_t)Slider->PointerY <=
                     (int32_t)(2 * Slider->Control.Width) +
                         THUMB_OFFSET(Slider, Slider->Control.Height, Slider->Control.Width))
                BeginSliderInteraction(SLIDER_THUMB, Slider);
            else if (Slider->Control.Height - Slider->Control.Width >= Slider->PointerY)
                BeginSliderInteraction(SLIDER_PAGE_INCREASE, Slider);
            else
                BeginSliderInteraction(SLIDER_INCREASE_ARROW, Slider);
            Slider->PointerY = (int)((int32_t)Slider->PointerY -
                                     ((int32_t)Slider->Control.Width +
                                      THUMB_OFFSET(Slider, Slider->Control.Height, Slider->Control.Width)));
        }
    }
    if (Slider->Changed != 0) {
        VMT_METHOD(TDrawMethod, Slider->Control, VMT_DRAW)(Image, Slider);
        VMT_METHOD(TPlainMethod, Slider->Control, VMT_ACTIVATE)(Slider);
    }
    return Slider->Changed;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001813b0 */
uint8_t HandleSliderMouseMove(int PointerX, int PointerY, TObject Image, TBitmapSlider *Slider)
{
    uint8_t Result;
    int HorizontalTravel, VerticalTravel;
    int32_t PreviousValue;
    Slider->Changed = 0;
    if (Slider->InteractionState == SLIDER_THUMB && ControlContainsPoint(PointerX, PointerY, &Slider->Control) &&
        Slider->Maximum - Slider->Minimum != 0) {
        PreviousValue = Slider->Value;
        if (Slider->Horizontal != 0) {
            PointerX = PointerX - Slider->Control.Left;
            HorizontalTravel = PointerX - Slider->PointerX - Slider->Control.Height;
            if (HorizontalTravel < 0)
                HorizontalTravel = 0;
            else if (SLIDER_TRAVEL(Slider->Control.Width, Slider->Control.Height) < HorizontalTravel)
                HorizontalTravel = SLIDER_TRAVEL(Slider->Control.Width, Slider->Control.Height);
            Slider->Value = ((int32_t)(SLIDER_TRAVEL(Slider->Control.Width, Slider->Control.Height) / 2) +
                             (int32_t)HorizontalTravel * (Slider->Maximum - Slider->Minimum)) /
                                (int32_t)SLIDER_TRAVEL(Slider->Control.Width, Slider->Control.Height) +
                            Slider->Minimum;
        } else {
            PointerY = PointerY - Slider->Control.Top;
            VerticalTravel = PointerY - Slider->PointerY - Slider->Control.Width;
            if (VerticalTravel < 0)
                VerticalTravel = 0;
            else if (SLIDER_TRAVEL(Slider->Control.Height, Slider->Control.Width) < VerticalTravel)
                VerticalTravel = SLIDER_TRAVEL(Slider->Control.Height, Slider->Control.Width);
            Slider->Value = ((int32_t)(SLIDER_TRAVEL(Slider->Control.Height, Slider->Control.Width) / 2) +
                             (int32_t)VerticalTravel * (Slider->Maximum - Slider->Minimum)) /
                                (int32_t)SLIDER_TRAVEL(Slider->Control.Height, Slider->Control.Width) +
                            Slider->Minimum;
        }
        Slider->Changed = (PreviousValue == Slider->Value) ? 0 : 1;
    }
    if (Slider->Changed != 0) {
        VMT_METHOD(TDrawMethod, Slider->Control, VMT_DRAW)(Image, Slider);
        VMT_METHOD(TPlainMethod, Slider->Control, VMT_ACTIVATE)(Slider);
    }
    Result = Slider->Changed;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001815f7 */
uint8_t HandleSliderMouseUp(int PointerX, int PointerY, TObject Image, TBitmapSlider *Slider)
{
    Slider->Changed = 0;
    if (ControlContainsPoint(PointerX, PointerY, &Slider->Control) && Slider->Maximum - Slider->Minimum != 0) {
        Slider->PointerX = PointerX - Slider->Control.Left;
        Slider->PointerY = PointerY - Slider->Control.Top;
        if (Slider->Horizontal != 0) {
            if (Slider->PointerX <= Slider->Control.Height)
                FinishSliderInteraction(SLIDER_DECREASE_ARROW, Slider);
            else if ((int32_t)Slider->PointerX <=
                     (int32_t)Slider->Control.Height +
                         THUMB_OFFSET(Slider, Slider->Control.Width, Slider->Control.Height))
                FinishSliderInteraction(SLIDER_PAGE_DECREASE, Slider);
            else if ((int32_t)Slider->PointerX <=
                     (int32_t)(2 * Slider->Control.Height) +
                         THUMB_OFFSET(Slider, Slider->Control.Width, Slider->Control.Height))
                FinishSliderInteraction(SLIDER_THUMB, Slider);
            else if (Slider->Control.Width - Slider->Control.Height >= Slider->PointerX)
                FinishSliderInteraction(SLIDER_PAGE_INCREASE, Slider);
            else
                FinishSliderInteraction(SLIDER_INCREASE_ARROW, Slider);
        } else {
            if (Slider->PointerY <= Slider->Control.Width)
                FinishSliderInteraction(SLIDER_DECREASE_ARROW, Slider);
            else if ((int32_t)Slider->PointerY <=
                     (int32_t)Slider->Control.Width +
                         THUMB_OFFSET(Slider, Slider->Control.Height, Slider->Control.Width))
                FinishSliderInteraction(SLIDER_PAGE_DECREASE, Slider);
            else if ((int32_t)Slider->PointerY <=
                     (int32_t)(2 * Slider->Control.Width) +
                         THUMB_OFFSET(Slider, Slider->Control.Height, Slider->Control.Width))
                FinishSliderInteraction(SLIDER_THUMB, Slider);
            else if (Slider->Control.Height - Slider->Control.Width >= Slider->PointerY)
                FinishSliderInteraction(SLIDER_PAGE_INCREASE, Slider);
            else
                FinishSliderInteraction(SLIDER_INCREASE_ARROW, Slider);
        }
    } else if (Slider->Control.Enabled != 0 && Slider->InteractionState != SLIDER_IDLE) {
        Slider->InteractionState = SLIDER_IDLE;
        VMT_METHOD(TPlainMethod, Slider->Control, VMT_ON_RELEASE)(Slider);
        Slider->Changed = 1;
    }
    if (Slider->Changed != 0) {
        VMT_METHOD(TDrawMethod, Slider->Control, VMT_DRAW)(Image, Slider);
        VMT_METHOD(TPlainMethod, Slider->Control, VMT_ACTIVATE)(Slider);
    }
    return Slider->Changed;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0018191b */
void TBitmapSlider__OnArrowPress(TBitmapSlider *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00181922 */
void TBitmapSlider__OnRelease(TBitmapSlider *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00181929 */
void TBitmapSlider__OnPageStep(TBitmapSlider *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00181930 */
void *TTextInput__Initialize(uint8_t MaximumLength, uint8_t *InitialTextArg, uint16_t InitialInactiveFontIndex,
                             uint16_t InitialActiveFontIndex, int InitialLeft, int InitialTop, int InitialWidth,
                             int InitialHeight, uint16_t Vmt, TTextInput *Self)
{
    uint8_t InitialText[256];
    StrParam(InitialText, InitialTextArg);
    if (ObjectInit(CONTROL_VMT_OFFSET)) {
        TBitmapControl__Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0, INHERITED, &Self->Control);
        Self->ActiveFontIndex = InitialActiveFontIndex;
        Self->Focused = 0;
        Self->InactiveFontIndex = InitialInactiveFontIndex;
        Self->UnusedTextInputByte = 0;
        PStrStore(InitialText, Self->Text, 255);
        Self->MaxLength = MaximumLength;
        Self->Cursor = Self->Text[0];
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001819c0 */
void TTextInput__Draw(TObject C, TTextInput *Self)
{
    TBitmapControl__Draw(C, &Self->Control);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001819d7 */
/* The German keyboard's umlaut and sharp s keys, and their Latin-1 characters as signed bytes */
#define VK_A_UMLAUT 222
uint8_t HandleTextInputKeyDown(uint16_t Key, uint8_t ShiftFlags, TObject Image, void *BackgroundSlot, TTextInput *Input)
{
    uint8_t Result, Handled;
    if (Input->Focused != 0) {
        Handled = 1;
        switch (Key) {
            case 'A' ... 'Z':
                if (ShiftFlags & SHIFT_KEY)
                    InsertTextInputCharacter((int8_t)Key, Input);
                else
                    InsertTextInputCharacter((int8_t)(Key - 'A' + 'a'), Input);
                break;
            case VK_A_UMLAUT:
                if (ShiftFlags & SHIFT_KEY)
                    InsertTextInputCharacter(-60, Input);
                else
                    InsertTextInputCharacter(-28, Input);
                break;
            case VK_O_UMLAUT:
                if (ShiftFlags & SHIFT_KEY)
                    InsertTextInputCharacter(-42, Input);
                else
                    InsertTextInputCharacter(-10, Input);
                break;
            case VK_U_UMLAUT:
                if (ShiftFlags & SHIFT_KEY)
                    InsertTextInputCharacter(-36, Input);
                else
                    InsertTextInputCharacter(-4, Input);
                break;
            case VK_SHARP_S:
                if (ShiftFlags & SHIFT_KEY)
                    InsertTextInputCharacter('?', Input);
                else
                    InsertTextInputCharacter(-33, Input);
                break;
            case '0' ... '9':
            case ' ':
                InsertTextInputCharacter((int8_t)Key, Input);
                break;
            case VK_NUMPAD0 ... VK_NUMPAD9:
                InsertTextInputCharacter((int8_t)(Key + '0' - VK_NUMPAD0), Input);
                break;
            case VK_BACK:
                if (Input->Cursor > 0) {
                    SysDelete(Input->Text, Input->Cursor, 1);
                    Input->Cursor--;
                }
                break;
            case VK_HOME:
                Input->Cursor = 0;
                break;
            case VK_END:
                Input->Cursor = Input->Text[0];
                break;
            case VK_DELETE:
                if (Input->Cursor < Input->Text[0])
                    SysDelete(Input->Text, Input->Cursor + 1, 1);
                break;
            case VK_LEFT:
                if (Input->Cursor > 0)
                    Input->Cursor--;
                break;
            case VK_RIGHT:
                if (Input->Cursor < Input->Text[0])
                    Input->Cursor++;
                break;
            case VK_RETURN:
                VMT_METHOD(TPlainMethod, Input->Control, VMT_ACTIVATE)(Input);
                Input->Focused = 0;
                break;
            default:
                Handled = 0;
                break;
        }
        if (Handled) {
            VMT_METHOD(TRestoreMethod, Input->Control, VMT_RESTORE_BACKGROUND)(Image, BackgroundSlot, Input);
            VMT_METHOD(TDrawMethod, Input->Control, VMT_DRAW)(Image, Input);
        }
        Result = Handled;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00181c1b */
uint8_t HandleTextInputPointer(uint16_t PointerX, uint16_t PointerY, TObject Image, void *BackgroundSlot,
                               TTextInput *Input)
{
    if (ControlContainsPoint(PointerX, PointerY, &Input->Control) && Input->Focused == 0) {
        Input->Focused = 1;
        VMT_METHOD(TRestoreMethod, Input->Control, VMT_RESTORE_BACKGROUND)(Image, BackgroundSlot, Input);
        VMT_METHOD(TDrawMethod, Input->Control, VMT_DRAW)(Image, Input);
        return 1;
    } else if (Input->Focused != 0 && Input->Control.Enabled != 0) {
        Input->Focused = 0;
        VMT_METHOD(TRestoreMethod, Input->Control, VMT_RESTORE_BACKGROUND)(Image, BackgroundSlot, Input);
        VMT_METHOD(TDrawMethod, Input->Control, VMT_DRAW)(Image, Input);
        return 1;
    }
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00181cc1 */
void InsertTextInputCharacter(int8_t CharacterCode, TTextInput *Input)
{
    uint8_t Temp[256];
    if (Input->Text[0] < Input->MaxLength) { /* length byte */
        Input->Cursor++;
        SysCharStr(Temp, CharacterCode);
        SysInsert(Temp, Input->Text, 0xFF, Input->Cursor);
    }
}
#endif
