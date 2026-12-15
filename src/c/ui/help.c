/* HELP.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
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
/* ADDRESS: MAIN 0x00083ead */
void CollapseControlHeight(TControlFields *Control)
{
    if (Control->Height != 0)
        TControl__SetHeight(0, Control);
}
#endif
