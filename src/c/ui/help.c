/* HELP.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "render/graphics.h"
#include "ui/help.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083d02 */
/* FRAME 256 */
void InitializeContextHintWindow(THelpform *HintForm)
{
    struct {
        uint8_t Temp[252];
        uint8_t *Bild;
    } L; /* Delphi frame: string temporary [bp-0x100], with-temporary [bp-4] inside it */
    HintForm->HintBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT); /* HintBitmap */
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x3CF9)); /* Help.bmp; offset copied from the original */
    TGraphic__LoadFromFile(L.Temp, HintForm->HintBitmap);
    L.Bild = HintForm->Bild;
    TControl__SetTop(0, L.Bild);
    TControl__SetLeft(0, L.Bild);
    TControl__SetWidth(150, L.Bild);
    TControl__SetHeight(16, L.Bild);
    TControl__SetWidth(150, HintForm);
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
        TCanvas__Draw(0, 0, *(TObject *)&HintForm->HintBitmap, TImage__GetCanvas(HintForm->Bild));
        DrawBitmapText(*(TObject *)&HintForm->Bild, 9, 0, 1, 150, 1, 1, ContextHintRows[Kind]);
        TControl__SetTop((int)MinInt32((int32_t)Y, (int32_t)((int)DisplayHeight - 16)), HintForm);
        TControl__SetLeft((int)MinInt32((int32_t)X, (int32_t)((int)DisplayWidth - HintForm->Form.Width)), HintForm);
        TControl__SetEnabled(0, HintForm);
        TControl__SetHeight(16, HintForm);
        TControl__BringToFront(HintForm);
    }
    UnusedHelpSetting = 10;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083ead */
void CollapseControlHeight(TControlFields *Control)
{
    if (Control->Height != 0)
        TControl__SetHeight(0, Control);
}
#endif
