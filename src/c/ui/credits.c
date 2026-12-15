/* CREDIT.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/credits.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063c0f */
void TCreditCloseButton__Activate(void *Self)
{
    CloseCredits(CreditWindowPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063e6f */
void CloseCredits(TCreditform *Window)
{
    TForm__Hide(Window);
    TControl__SetEnabled(1, OptionsFormPtr);
    TObject__Free(Window->CreditBackgroundBitmap);
    TObject__Free(Window->CreditButtonBitmap);
    TObject__Free(Window->CreditPressedButtonBitmap);
    TForm__Close(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063ec4 */
void TCreditform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TCreditform *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->CreditCornerCloseButton.Control, 0x1C)(X, Y, *(TObject *)&Self->Bild,
                                                                                &Self->CreditCornerCloseButton) ||
        VMT_METHOD(TPointerMethod, Self->CreditCloseButton.Control, 0x1C)(X, Y, *(TObject *)&Self->Bild,
                                                                          &Self->CreditCloseButton))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063f22 */
void TCreditform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TCreditform *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->CreditCornerCloseButton.Control, 0x20)(X, Y, *(TObject *)&Self->Bild,
                                                                                &Self->CreditCornerCloseButton) ||
        VMT_METHOD(TPointerMethod, Self->CreditCloseButton.Control, 0x20)(X, Y, *(TObject *)&Self->Bild,
                                                                          &Self->CreditCloseButton))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063f80 */
void TCreditform__FormClose(void *Sender, uint8_t *Action, void *Self)
{
    *Action = 2;
} /* caFree */
#endif
