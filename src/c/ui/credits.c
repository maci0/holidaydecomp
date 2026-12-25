/* CREDIT.PAS: spliced routines. */
#include "render/hd_view.h"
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
/* ADDRESS: MAIN 0x00063c42 */
#ifdef ENGLISH
#define CREDITS_DIRECTORY UpgradeDirectoryPath
#else
#define CREDITS_DIRECTORY BitmapDirectory
#endif
void ShowCredits(TCreditform *Window)
{
    uint8_t Temp[256];
    CREATE_BITMAP(Window->CreditBackgroundBitmap);
    CREATE_BITMAP(Window->CreditButtonBitmap);
    CREATE_BITMAP(Window->CreditPressedButtonBitmap);
    TGraphic__LoadFromFile((PStrLoad(Temp, CREDITS_DIRECTORY), PStrCat(Temp, CODE_LITERAL(0x3C21)), Temp),
                           Window->CreditBackgroundBitmap);                     /* credits.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x3C2D), Window->CreditButtonBitmap);        /* stkn.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x3C36), Window->CreditPressedButtonBitmap); /* stknpr.bmp */
    TBitmapButton__Initialize(&Window->CreditButtonBitmap, &Window->CreditPressedButtonBitmap, CommonCaptionsPtr[13], 9,
                              248, 452, 144, 22, VMT_OFFSET(TNativeCreditCloseButton_VMT), &Window->CreditCloseButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], CODE_LITERAL(0x3C41), 9, 0, 0, 16, 16,
                              VMT_OFFSET(TNativeCreditCloseButton_VMT), &Window->CreditCornerCloseButton);
    TControl__SetHeight(480, Window->Bild);
    TControl__SetWidth(640, Window->Bild);
    TControl__SetTop(0, Window->Bild);
    TControl__SetLeft(0, Window->Bild);
    TCanvas__Draw(0, 0, Window->CreditBackgroundBitmap, TImage__GetCanvas(Window->Bild));
    TControl__SetHeight(480, Window);
    TControl__SetWidth(640, Window);
    TControl__SetTop((DisplayHeight - 480) / 2, Window);
    TControl__SetLeft((DisplayWidth - 640) / 2, Window);
    VMT_METHOD(TDrawMethod, Window->CreditCornerCloseButton.Control, VMT_ENABLE)(Window->Bild,
                                                                                 &Window->CreditCornerCloseButton);
#ifdef HD
    ScalePanel(Window, Window->Bild);
#endif
    TControl__SetEnabled(0, OptionsFormPtr);
    TForm__Show(Window);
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
    if (VMT_METHOD(TPointerMethod, Self->CreditCornerCloseButton.Control,
                   VMT_MOUSE_DOWN)(X, Y, Self->Bild, &Self->CreditCornerCloseButton) ||
        VMT_METHOD(TPointerMethod, Self->CreditCloseButton.Control, VMT_MOUSE_DOWN)(X, Y, Self->Bild,
                                                                                    &Self->CreditCloseButton))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063f22 */
void TCreditform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TCreditform *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->CreditCornerCloseButton.Control,
                   VMT_MOUSE_UP)(X, Y, Self->Bild, &Self->CreditCornerCloseButton) ||
        VMT_METHOD(TPointerMethod, Self->CreditCloseButton.Control, VMT_MOUSE_UP)(X, Y, Self->Bild,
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
