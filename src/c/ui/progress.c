/* WASNUN.PAS: progress window. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "ui/progress.h"
#include "render/hd_view.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000834af */
void LoadProgressMessages(TWasNunForm *Window)
{
    int8_t MessageIndex;
    TText MessageFile;
    uint8_t MessageText[256], Path[256];
    AssignText(MessageFile,
               (PStrLoad(Path, TextDirectory), PStrCat(Path, CODE_LITERAL(0x34A4)), Path)); /* WasNun.txt */
    ResetText(MessageFile);
    for (MessageIndex = 0; MessageIndex <= 3; MessageIndex++) {
        ReadLnEnd((ReadString(MessageFile, MessageText, 255), MessageFile));
        PStrStore(MessageText, Window->ProgressMessageBuffer[MessageIndex], 255);
    }
    CloseText(MessageFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008355f */
void InitializeProgressWindow(TWasNunForm *Window)
{
    union { /* the original reuses the string's frame bytes */
        uint8_t Temp[256];
        struct {
            uint8_t Fill[252];
            void *With; /* with Window->Bild */
        } Tail;
    } Shared;
    Window->ProgressMessageBuffer = GetMem(4 * 256);
    LoadProgressMessages(Window);
    CREATE_BITMAP(Window->ProgressBackgroundBitmap);
    CREATE_BITMAP(Window->ProgressPercentBaseBitmap);
    CREATE_BITMAP(Window->ProgressPercentOverlayBitmap);
    LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x353B), Window->ProgressBackgroundBitmap);     /* WasNun.bmp */
    LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x3546), Window->ProgressPercentBaseBitmap);    /* Prozent.bmp */
    LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x3552), Window->ProgressPercentOverlayBitmap); /* Prozentp.bmp */
    TBitmapPercentIndicator__Initialize(&Window->ProgressPercentBaseBitmap, &Window->ProgressPercentOverlayBitmap, 50,
                                        60, 100, 20, VMT_OFFSET(TProgressPercentIndicator_VMT),
                                        (TBitmapPercentIndicator *)&Window->ProgressIndicator);
    Window->ProgressMessageText[0] = 0;
    Window->ProgressPercent = 0;
    Shared.Tail.With = Window->Bild;
    TControl__SetHeight(100, Shared.Tail.With);
    TControl__SetWidth(200, Shared.Tail.With);
    TControl__SetTop(0, Shared.Tail.With);
    TControl__SetLeft(0, Shared.Tail.With);
#ifdef HD
    TControl__SetText((TApplication__GetTitle(Shared.Temp, Application), Shared.Temp), Window);
    PrepareScaledBitmap(Window->Bild);
    ScaleImage(Window->Bild);
#endif
    TControl__SetHeight(Window->Bild->Height, Window);
    TControl__SetWidth(Window->Bild->Width, Window);
    TControl__SetTop((DisplayHeight - Window->Form.Height) / 2, Window);
    TControl__SetLeft((DisplayWidth - Window->Form.Width) / 2, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008372c */
void FreeProgressMessageBuffer(TWasNunForm *Window)
{
    FreeMem(Window->ProgressMessageBuffer, 0x400);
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
#ifdef HD
#define MESSAGE_WIDTH TGraphic__GetWidth(Window->ProgressBackgroundBitmap) /* the window is scaled */
#else
#define MESSAGE_WIDTH Window->Form.Width
#endif
void DrawProgressWindow(uint8_t *MessageTextArg, uint16_t Percent, TWasNunForm *Window)
{
    uint8_t MessageText[256];
    StrParam(MessageText, MessageTextArg);
    Window->ProgressPercent = Percent;
    PStrStore(MessageText, Window->ProgressMessageText, 255);
    TCanvas__Draw(0, 0, Window->ProgressBackgroundBitmap, IMAGE_CANVAS(Window->Bild));
    Window->ProgressIndicatorPercent = (int)Window->ProgressPercent;
    VMT_METHOD(TDrawMethod, Window->ProgressIndicator, VMT_DRAW)(Window->Bild, &Window->ProgressIndicator); /* Draw */
    DrawBitmapText(Window->Bild, 9, 0, 21, MESSAGE_WIDTH, 1, 1, Window->ProgressMessageText);
    TControl__Refresh(Window->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000838a1 */
void ShowProgressWindow(TWasNunForm *Window)
{
    InitializeProgressWindow(Window);
    TCanvas__Draw(0, 0, Window->ProgressBackgroundBitmap, IMAGE_CANVAS(Window->Bild));
    VMT_METHOD(TDrawMethod, Window->ProgressIndicator, VMT_ENABLE)(Window->Bild,
                                                                   &Window->ProgressIndicator); /* Enable */
    DrawProgressWindow(CODE_LITERAL(0x38A0), 0, Window);                                        /* '' */
    TForm__Show(Window);
}
#endif
