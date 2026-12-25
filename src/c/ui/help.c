/* HELP.PAS: C routines. */
#include "render/hd_view.h"
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "render/graphics.h"
#include "ui/help.h"

#ifdef HD
#define HINT_HEIGHT HintForm->Bild->Height
#else
#define HINT_HEIGHT 16
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083d02 */
void InitializeContextHintWindow(THelpform *HintForm)
{
    void *With;
    uint8_t Temp[252];
    HintForm->HintBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT); /* HintBitmap */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3CF9)); /* Help.bmp; offset copied from the original */
    TGraphic__LoadFromFile(Temp, HintForm->HintBitmap);
    With = HintForm->Bild;
    TControl__SetTop(0, With);
    TControl__SetLeft(0, With);
    TControl__SetWidth(150, With);
    TControl__SetHeight(16, With);
    TControl__SetWidth(150, HintForm);
#ifdef HD
    PrepareScaledBitmap(HintForm->Bild);
    ScaleImage(HintForm->Bild);
    TControl__SetWidth(HintForm->Bild->Width, HintForm);
#endif
    TControl__SetHeight(0, HintForm);
    TForm__Show(HintForm);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083db1 */
void ReleaseContextHintBitmap(THelpform *HintForm)
{
    TObject__Free(HintForm->HintBitmap);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083dc7 */
void ShowContextHint(int X, int Y, int8_t Kind, THelpform *HintForm)
{
    if (HintForm->Form.Height == 0 || HintForm->HintKind != Kind) {
        HintForm->HintKind = Kind;
        TCanvas__Draw(0, 0, HintForm->HintBitmap, IMAGE_CANVAS(HintForm->Bild));
        DrawBitmapText(HintForm->Bild, 9, 0, 1, 150, 1, 1, ContextHintRows[Kind]);
        TControl__SetTop(MinInt32(Y, DisplayHeight - HINT_HEIGHT), HintForm);
        TControl__SetLeft(MinInt32(X, DisplayWidth - HintForm->Form.Width), HintForm);
        TControl__SetEnabled(0, HintForm);
        TControl__SetHeight(HINT_HEIGHT, HintForm);
        TControl__BringToFront(HintForm);
    }
    UnusedHelpSetting = 10;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083ead */
void CollapseControlHeight(void *Control)
{
    if (((TControlFields *)Control)->Height != 0)
        TControl__SetHeight(0, Control);
}
#endif
