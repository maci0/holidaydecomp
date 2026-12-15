/* WASNUN.PAS: progress window. */
#include "rtl.h"
#include "vcl.h"
#include "ui/progress.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008372c */
void FreeProgressMessageBuffer(TWasNunForm *Window)
{
    FreeMem(*(TObject *)&Window->ProgressMessageBuffer, 0x400);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00083748 */
void ShowProgressMessage(int8_t MessageIndex, TWasNunForm *Window)
{
    DrawProgressWindow(Window->ProgressMessageBuffer[MessageIndex], 0, Window);
}
#endif

/* ADDRESS: MAIN 0x0008390f */
void HideProgressWindow(void *Window)
{
    TForm__Hide(Window);
    FreeProgressMessageBuffer(Window);
}
