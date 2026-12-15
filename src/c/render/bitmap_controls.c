/* UIBASE.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "render/bitmap_controls.h"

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
/* FRAME 2 */
uint8_t ControlContainsPoint(int PointerX, int PointerY, TBitmapControl *Control)
{
    uint8_t Result;
    if (Control->Enabled == 0)
        goto f;
    _AX = PointerX;
    if ((int)_AX < Control->Left)
        goto f;
    _AX = PointerY;
    if ((int)_AX < Control->Top)
        goto f;
    if (Control->Left + Control->Width < PointerX)
        goto f;
    if (Control->Top + Control->Height >= PointerY)
        goto t;
f:
    _AL = 0;
    goto e;
t:
    _AL = 1;
e:
    Result = _AL;
    return Result;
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
        VMT_METHOD(TDrawMethod, *Self, 0x14)(C, Self);
    MarkControlEnabled(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001800e4 */
void TBitmapControl__Disable(TObject C, void *Back, TBitmapControl *Self)
{
    if (Self->Enabled != 0)
        VMT_METHOD(TRestoreMethod, *Self, 0x18)(C, Back, Self);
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
/* FRAME 4 */
void TBitmapControl__RestoreBackground(void *C, void **Back, TBitmapControl *Self)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Back));
    BitBlt(L.DestinationDC, Self->Left, Self->Top, Self->Width, Self->Height, L.SourceDC, Self->Left, Self->Top,
           0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001803cc */
uint8_t TBitmapList__CanScrollBackward(TBitmapList *Self)
{
    uint8_t Result;
    Result = Self->FirstVisibleIndex > 1;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001803e7 */
uint8_t TBitmapList__CanScrollForward(TBitmapList *Self)
{
    uint8_t Result;
    Result = Self->ItemCount - Self->VisibleCapacity >= Self->FirstVisibleIndex;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180409 */
uint8_t HasValidListSelection(TBitmapList *Selection)
{
    uint8_t Result;
    if (Selection->SelectedIndex <= 0 || Selection->SelectedIndex > Selection->ItemCount)
        _AL = 0;
    else
        _AL = 1;
    Result = _AL;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001804ed */
/* FRAME 4 */
void TBitmapList__Draw(void *C, TBitmapList *Self)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->BackgroundBitmap)); /* BackgroundBitmap^ */
    BitBlt(L.DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Width, Self->Control.Height,
           L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180552 */
void TBitmapList__OnSelectionChange(TBitmapList *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001805d6 */
/* FRAME 4 */
void TBitmapToggle__Draw(void *C, TBitmapToggle *Self)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    if (Self->Selected != 0)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->SelectedBitmap));
    else
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->NormalBitmap));
    /* the original passes Height for both the blit width and height */
    BitBlt(L.DestinationDC, Self->Label.Control.Left, Self->Label.Control.Top, Self->Label.Control.Height,
           Self->Label.Control.Height, L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180666 */
/* FRAME 2 */
uint8_t SelectBitmapToggleAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle)
{
    uint8_t Result;
    if (ControlContainsPoint(PointerX, PointerY, &Toggle->Label.Control) != 0 && Toggle->Selected == 0) {
        Toggle->Selected = 1;
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x1C)(Toggle);
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x08)(Toggle);
        VMT_METHOD(TDrawMethod, Toggle->Label.Control, 0x14)(Image, Toggle);
        Result = 1;
    } else {
        Result = 0;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001806c7 */
void SelectBitmapToggle(TObject Image, TBitmapToggle *Toggle)
{
    Toggle->Selected = 1;
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x1C)(Toggle);
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, 8)(Toggle);
    VMT_METHOD(TDrawMethod, Toggle->Label.Control, 0x14)(Image, Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001806fe */
void TBitmapToggle__ClearSelection(TObject C, TBitmapToggle *Self)
{
    if (Self->Selected != 0) {
        Self->Selected = 0;
        VMT_METHOD(TDrawMethod, Self->Label.Control, 0x14)(C, Self);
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
/* ADDRESS: MAIN 0x00180797 */
/* FRAME 2 */
uint8_t ToggleSelectionAtPoint(uint16_t PointerX, uint16_t PointerY, TObject Image, TBitmapToggle *Toggle)
{
    uint8_t Result;
    if (ControlContainsPoint(PointerX, PointerY, &Toggle->Label.Control)) {
        Toggle->Selected = Toggle->Selected == 0;
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x1C)(Toggle);
        VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x08)(Toggle);
        VMT_METHOD(TDrawMethod, Toggle->Label.Control, 0x14)(Image, Toggle);
        Result = 1;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001807fa */
void ToggleBitmapSelection(TObject Image, TBitmapToggle *Toggle)
{
    Toggle->Selected = Toggle->Selected == 0;
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x1C)(Toggle);
    VMT_METHOD(TPlainMethod, Toggle->Label.Control, 0x08)(Toggle);
    VMT_METHOD(TDrawMethod, Toggle->Label.Control, 0x14)(Image, Toggle);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001808cb */
/* FRAME 4 */
void TBitmapButton__Draw(void *C, TBitmapButton *Self)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(C));
    if (Self->Pressed != 0)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->PressedBitmap));
    else
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(*Self->NormalBitmap));
    BitBlt(L.DestinationDC, Self->Control.Left, Self->Control.Top, Self->Control.Width, Self->Control.Height,
           L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180958 */
/* FRAME 2 */
uint8_t TBitmapButton__HandleMouseDown(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    uint8_t Result;
    if (ControlContainsPoint(PointerX, PointerY, &Self->Control)) {
        Self->Pressed = 1;
        VMT_METHOD(TDrawMethod, Self->Control, 0x14)(C, Self);
        Result = 1;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00180998 */
/* FRAME 2 */
uint8_t TBitmapButton__HandleMouseUp(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    uint8_t Result;
    if (Self->Pressed != 0) {
        Self->Pressed = 0;
        VMT_METHOD(TDrawMethod, Self->Control, 0x14)(C, Self);
        if (ControlContainsPoint(PointerX, PointerY, &Self->Control) != 0)
            VMT_METHOD(TPlainMethod, Self->Control, 8)(Self); /* Activate */
        Result = 1;
    } else
        Result = 0;
    return Result;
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
/* ADDRESS: MAIN 0x001819c0 */
void TTextInput__Draw(TObject C, TTextInput *Self)
{
    TBitmapControl__Draw(C, &Self->Control);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00181cc1 */
void InsertTextInputCharacter(int8_t CharacterCode, TTextInput *Input)
{
    uint8_t Temp[256];
    if (Input->Text[0] >= Input->MaxLength) /* length byte */
        return;
    Input->Cursor++;
    SysCharStr(Temp, CharacterCode);
    SysInsert(Temp, Input->Text, 0xFF, Input->Cursor);
}
#endif
