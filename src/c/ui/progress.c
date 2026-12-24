/* WASNUN.PAS: progress window. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "ui/progress.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000834af */
/* FRAME 770 */
void LoadProgressMessages(TWasNunForm *Window)
{
    struct {
        uint8_t Path[256], MessageText[256];
        TText MessageFile;
        uint8_t Unused;
        int8_t MessageIndex;
    } L;
    AssignText(L.MessageFile,
               (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(0x34A4)), L.Path)); /* WasNun.txt */
    ResetText(L.MessageFile);
    for (L.MessageIndex = 0;; L.MessageIndex++) {
        ReadLnEnd((ReadString(L.MessageFile, L.MessageText, 255), L.MessageFile));
        PStrStore(L.MessageText, Window->ProgressMessageBuffer[L.MessageIndex], 255);
        if (L.MessageIndex == 3)
            break;
    }
    CloseText(L.MessageFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008355f */
/* FRAME 256 */
void InitializeProgressWindow(TWasNunForm *Window)
{
    union { /* the original reuses the string's frame bytes */
        uint8_t Temp[256];
        struct {
            uint8_t Fill[252];
            void *With; /* with Window->Bild */
        } Tail;
    } L;
    Window->ProgressMessageBuffer = GetMem(4 * 256);
    LoadProgressMessages(Window);
    CREATE_BITMAP(Window->ProgressBackgroundBitmap);
    CREATE_BITMAP(Window->ProgressPercentBaseBitmap);
    CREATE_BITMAP(Window->ProgressPercentOverlayBitmap);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x353B), Window->ProgressBackgroundBitmap);     /* WasNun.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x3546), Window->ProgressPercentBaseBitmap);    /* Prozent.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x3552), Window->ProgressPercentOverlayBitmap); /* Prozentp.bmp */
    TBitmapPercentIndicator__Initialize(&Window->ProgressPercentBaseBitmap, &Window->ProgressPercentOverlayBitmap, 50,
                                        60, 100, 20, VMT_OFFSET(TProgressPercentIndicator_VMT),
                                        (TBitmapPercentIndicator *)&Window->ProgressIndicator);
    Window->ProgressMessageText[0] = 0;
    Window->ProgressPercent = 0;
    L.Tail.With = Window->Bild;
    TControl__SetHeight(100, L.Tail.With);
    TControl__SetWidth(200, L.Tail.With);
    TControl__SetTop(0, L.Tail.With);
    TControl__SetLeft(0, L.Tail.With);
    TControl__SetHeight(((TControlFields *)Window->Bild)->Height, Window);
    TControl__SetWidth(((TControlFields *)Window->Bild)->Width, Window);
    TControl__SetTop((int)(DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((int)(DisplayWidth - Window->Form.Width) / 2, Window);
}
#endif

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008376e */
/* FRAME 4 */
void UpdateProgressPercent(uint16_t Percent, TWasNunForm *Window)
{
    int32_t SavedTimerTag;
    DrawProgressWindow(Window->ProgressMessageText, Percent, Window);
    SavedTimerTag = COMPONENT_TAG(BackgroundFormPtr->Timer1);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = 0;
    TApplication__ProcessMessages(Application);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = SavedTimerTag;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000837d8 */
/* FRAME 256 */
void DrawProgressWindow(uint8_t *MessageTextArg, uint16_t Percent, TWasNunForm *Window)
{
    uint8_t MessageText[256];
    StrParam(MessageText, MessageTextArg);
    Window->ProgressPercent = Percent;
    PStrStore(MessageText, Window->ProgressMessageText, 255);
    TCanvas__Draw(0, 0, *(TObject *)&Window->ProgressBackgroundBitmap, TImage__GetCanvas(Window->Bild));
    Window->ProgressIndicatorPercent = (int)Window->ProgressPercent;
    VMT_METHOD(TDrawMethod, Window->ProgressIndicator, VMT_DRAW)(*(TObject *)&Window->Bild,
                                                                 &Window->ProgressIndicator); /* Draw */
    DrawBitmapText(*(TObject *)&Window->Bild, 9, 0, 21, Window->Form.Width, 1, 1, Window->ProgressMessageText);
    TControl__Refresh(Window->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000838a1 */
void ShowProgressWindow(TWasNunForm *Window)
{
    InitializeProgressWindow(Window);
    TCanvas__Draw(0, 0, *(TObject *)&Window->ProgressBackgroundBitmap, TImage__GetCanvas(Window->Bild));
    VMT_METHOD(TDrawMethod, Window->ProgressIndicator, VMT_ENABLE)(*(TObject *)&Window->Bild,
                                                                   &Window->ProgressIndicator); /* Enable */
    DrawProgressWindow(CODE_LITERAL(0x38A0), 0, Window);                                        /* '' */
    TForm__Show(Window);
}
#endif
