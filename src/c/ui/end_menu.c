/* ENDE.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/news_tv.h"
#include "ui/main_window.h"
#include "ui/game_over.h"
#include "game/sound.h"
#include "ui/end_menu.h"
#include "render/hd_view.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004347d */
uint8_t NEAR PointInEndMenuRegion(int X, int Y, int8_t RegionIndex)
{
    return PointWithinBounds(X, Y, EndMenuBounds[RegionIndex][0], EndMenuBounds[RegionIndex][1],
                             EndMenuBounds[RegionIndex][2], EndMenuBounds[RegionIndex][3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000434ca */
void RestoreEndMenuButtonBackground(int8_t ButtonIndex, TEndeform *Window)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(EndBackgroundBitmapPtr));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->EndeImage));
    BitBlt(DestinationDC, EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][1],
           EndMenuBounds[ButtonIndex][2] - EndMenuBounds[ButtonIndex][0] + 1,
           EndMenuBounds[ButtonIndex][3] - EndMenuBounds[ButtonIndex][1] + 1, SourceDC, EndMenuBounds[ButtonIndex][0],
           EndMenuBounds[ButtonIndex][1], SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043588 */
void DrawPressedEndMenuButtonCaption(int8_t ButtonIndex, uint8_t *CaptionArg, TEndeform *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(Window->EndeImage, 9, EndMenuBounds[ButtonIndex][0] + 3, EndMenuBounds[ButtonIndex][1] + 2,
                   EndMenuBounds[ButtonIndex][2] - EndMenuBounds[ButtonIndex][0], 1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043603 */
void DrawReleasedEndMenuButtonCaption(int8_t ButtonIndex, uint8_t *CaptionArg, TEndeform *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(Window->EndeImage, 9, EndMenuBounds[ButtonIndex][0] + 2, EndMenuBounds[ButtonIndex][1] + 1,
                   EndMenuBounds[ButtonIndex][2] - EndMenuBounds[ButtonIndex][0], 1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004367c */
void RestoreReleasedEndMenuButton(int8_t ButtonIndex, void *Window)
{
    RestoreEndMenuButtonBackground(ButtonIndex, Window);
    if (ButtonIndex == 6)
        DrawReleasedEndMenuButtonCaption(ButtonIndex, CommonCaptionsPtr[3], Window);
    else if (ButtonIndex == 4)
        DrawReleasedEndMenuButtonCaption(ButtonIndex, CommonCaptionsPtr[4], Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000436ce */
void DrawPressedEndMenuButton(int8_t ButtonIndex, TEndeform *Window)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->EndeImage));
    /* callers pass 1, 4 or 6; other source handles are undefined */
    switch (ButtonIndex) {
        case 1:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
            break;
        case 6:
        case 4:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(EndPressedButtonsBitmapPtr));
            break;
    }
    BitBlt(DestinationDC, EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][1],
           EndMenuBounds[ButtonIndex][2] - EndMenuBounds[ButtonIndex][0] + 1,
           EndMenuBounds[ButtonIndex][3] - EndMenuBounds[ButtonIndex][1] + 1, SourceDC, 0, 0, SRCCOPY);
    if (ButtonIndex == 6)
        DrawPressedEndMenuButtonCaption(ButtonIndex, CommonCaptionsPtr[3], Window);
    else if (ButtonIndex == 4)
        DrawPressedEndMenuButtonCaption(ButtonIndex, CommonCaptionsPtr[4], Window);
}
#endif

#define PRESS_END_BUTTON(Id, Button)                                                                                   \
    {                                                                                                                  \
        EndMenuPressedControlId = (Id);                                                                                \
        DrawPressedEndMenuButton((Button), Self);                                                                      \
        TControl__Refresh(Self->EndeImage);                                                                            \
        PlaySoundEffect(8);                                                                                            \
    } /* EndeImage */

#ifdef SPLICE
/* ADDRESS: MAIN 0x000437dd */
/* ARM CALLS */
void TEndeform__EndeImageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TEndeform *Self)
{
    if (Button == 0) { /* mbLeft */
        if (PointInEndMenuRegion(X, Y, 1))
            PRESS_END_BUTTON(1, 1)
        else if (PointInEndMenuRegion(X, Y, 5))
            PRESS_END_BUTTON(5, 4)
        else if (PointInEndMenuRegion(X, Y, 7))
            PRESS_END_BUTTON(7, 6)
        else if (PointInEndMenuRegion(X, Y, 2)) {
            EndMenuPressedControlId = 2;
            GetCursorPos(&WindowDragOffset);
            WindowDragOffset.X = WindowDragOffset.X - Self->Form.Left; /* - Left */
            WindowDragOffset.Y = WindowDragOffset.Y - Self->Form.Top;  /* - Top */
            TControl__SetHeight(COLLAPSED_HEIGHT, Self);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000438d4 */
void TEndeform__EndeImageMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TEndeform *Self)
{
    if (EndMenuPressedControlId == 2 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft(
            MinInt32(DisplayWidth - Self->Form.Width, MaxInt32(0, WindowDragCursor.X - WindowDragOffset.X)), Self);
        TControl__SetTop(
            MinInt32(DisplayHeight - Self->Form.Height, MaxInt32(0, WindowDragCursor.Y - WindowDragOffset.Y)), Self);
    }
}
#endif

#define END_RELEASE(Button)                                                                                            \
    {                                                                                                                  \
        RestoreReleasedEndMenuButton((Button), Self);                                                                  \
        TControl__Refresh(Self->EndeImage);                                                                            \
        PlaySoundEffect(10);                                                                                           \
    } /* EndeImage */

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004395f */
void TEndeform__EndeImageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TEndeform *Self)
{
    uint8_t Temp[256];
    if (Button == 0) { /* mbLeft */
        if (EndMenuPressedControlId == 1) {
            END_RELEASE(1)
            if (PointInEndMenuRegion(X, Y, 1)) {
                TForm__Hide(Self);
                ResumeMainAnimationTimer();
            }
        } else if (EndMenuPressedControlId == 5) {
            END_RELEASE(4)
            if (PointInEndMenuRegion(X, Y, 5)) {
                TForm__Hide(Self);
                ResumeMainAnimationTimer();
            }
        } else if (EndMenuPressedControlId == 7) {
            END_RELEASE(6)
            if (PointInEndMenuRegion(X, Y, 7)) {
                TForm__Hide(Self);
                Self->QuitInProgress = 1;
                TApplication__ProcessMessages(Application);
                PStrLoad(Temp, MapDirectory);
                PStrCat(Temp, CODE_LITERAL(0x3956)); /* Last.map; offset copied from the original */
                SaveGameToFile(Temp);
                ShowQuitMovie(EndingFormPtr);
                Self->QuitInProgress = 0;
            }
        } else if (EndMenuPressedControlId == 2)
            TControl__SetHeight(UI_PIXELS(EndMenuBounds[0][3] + 1), Self); /* region 0 Bottom */
        EndMenuPressedControlId = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043aad */
void DrawEndMenuCaptions(TEndeform *Window)
{
    DrawReleasedEndMenuButtonCaption(6, CommonCaptionsPtr[3], Window);
    DrawReleasedEndMenuButtonCaption(4, CommonCaptionsPtr[4], Window);
    DrawBitmapText(Window->EndeImage, 1, EndMenuBounds[2][0], EndMenuBounds[2][1] + 1,
                   EndMenuBounds[2][2] - EndMenuBounds[2][0], 1, 1, CommonCaptionsPtr[1]);
    DrawBitmapText(Window->EndeImage, 7, EndMenuBounds[3][0], EndMenuBounds[3][1],
                   EndMenuBounds[3][2] - EndMenuBounds[3][0], 1, 1, CommonCaptionsPtr[2]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043b5f */
void TEndeform__FormShow(TObject Sender, TEndeform *Self)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    uint8_t Temp[256];
    PauseMainAnimationTimer();
    SaveAndDisableOtherWindows(3);
    TControl__SetEnabled(1, Self);
    /* EndMenuBounds[0] is the whole window: [2] Right, [3] Bottom */
    TControl__SetTop((DisplayHeight - EndMenuBounds[0][3]) / 2, Self);
    TControl__SetLeft((DisplayWidth - EndMenuBounds[0][2]) / 2, Self);
    TControl__SetWidth(EndMenuBounds[0][2] + 1, Self);
    TControl__SetHeight(EndMenuBounds[0][3] + 1, Self);
    TControl__SetTop(0, Self->EndeImage);
    TControl__SetLeft(0, Self->EndeImage);
    TControl__SetWidth(EndMenuBounds[0][2] + 1, Self->EndeImage);
    TControl__SetHeight(EndMenuBounds[0][3] + 1, Self->EndeImage);
    EndBackgroundBitmapPtr = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3B45)); /* Exitform.BMP; offset copied from the original */
    TGraphic__LoadFromFile(Temp, EndBackgroundBitmapPtr);
    EndPressedButtonsBitmapPtr = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3B52)); /* BilButPr.BMP */
    TGraphic__LoadFromFile(Temp, EndPressedButtonsBitmapPtr);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(EndBackgroundBitmapPtr));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Self->EndeImage));
    BitBlt(DestinationDC, 0, 0, Self->Form.Width, Self->Form.Height, SourceDC, 0, 0, SRCCOPY); /* Width, Height */
    FIT_PANEL(Self, Self->EndeImage)
    DrawEndMenuCaptions(Self);
    TControl__Refresh(Self->EndeImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043d05 */
void TEndeform__FormHide(TObject Sender, void *Self)
{
    TObject__Free(EndBackgroundBitmapPtr);
    TObject__Free(EndPressedButtonsBitmapPtr);
    RestoreWindowEnabledStates();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043d30 */
void TEndeform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TEndeform *Self)
{
    uint8_t Temp[256];
    switch (*Key) {
        case 32:
        case 27:
            /* VK_SPACE, VK_ESCAPE */
            if (Self->QuitInProgress == 0) {
                TForm__Hide(Self);
                ResumeMainAnimationTimer();
            }
            break;
        case 13:
            /* VK_RETURN */
            TForm__Hide(Self);
            Self->QuitInProgress = 1;
            TApplication__ProcessMessages(Application);
            SaveGameToFile((PStrLoad(Temp, MapDirectory), PStrCat(Temp, CODE_LITERAL(0x3D27)), Temp)); /* Last.map */
            ShowQuitMovie(EndingFormPtr);
            Self->QuitInProgress = 0;
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043dc4 */
#ifdef ENGLISH
#define COMMON_TEXT_DIRECTORY UpgradeDirectoryPath
#define COMMON_CAPTIONS 25
#else
#define COMMON_TEXT_DIRECTORY TextDirectory
#define COMMON_CAPTIONS 24
#endif
#define CONTEXT_HINTS 35
void NEAR LoadCommonTextResources(void)
{
    TText CaptionFile;
    int8_t CaptionIndex;
    uint8_t UnusedByte;
    int8_t HintIndex;
    uint8_t Path[256];
    (void)UnusedByte;
    AssignText(CaptionFile,
               (PStrLoad(Path, COMMON_TEXT_DIRECTORY), PStrCat(Path, CODE_LITERAL(0x3DB7)), Path)); /* Sonstige.txt */
    ResetText(CaptionFile);
    ReadLnEnd(CaptionFile);
    CurrencyFactor = ReadInteger(CaptionFile);
    ReadLnEnd(CaptionFile);
    for (CaptionIndex = 0; CaptionIndex <= COMMON_CAPTIONS - 1; CaptionIndex++) {
        ReadLnEnd(CaptionFile);
        READ_LINE(CaptionFile, CommonCaptionsPtr[CaptionIndex]);
    }
    ReadLnEnd(CaptionFile);
    for (HintIndex = 0; HintIndex <= CONTEXT_HINTS - 1; HintIndex++) {
        ReadLnEnd((ReadString(CaptionFile, ContextHintRows[HintIndex], 30), CaptionFile));
    }
    CloseText(CaptionFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043ea6 */
void InitializeCommonTextResources(void)
{
    CommonCaptionsPtr = GetMem(COMMON_CAPTIONS * sizeof(TCaption));
    CurrencyTextPtr = GetMem(0x100);
    *(void *NEAR *)&UnusedTextBuffer = GetMem(0x4C8);
    *(void *NEAR *)&ContextHints = GetMem(0x43D);
    LoadCommonTextResources();
    PStrStore(CommonCaptionsPtr[5], CurrencyTextPtr, 0xFF);
} /* Captions[5] */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043f02 */
void ReleaseCommonTextResources(void)
{
    FreeMem(UnusedTextBuffer, 0x4c8);
    FreeMem(CommonCaptionsPtr, COMMON_CAPTIONS * sizeof(TCaption));
    FreeMem(CurrencyTextPtr, 0x100);
    FreeMem(ContextHints, 0x43d);
}
#endif

#ifdef SPLICE /* {$IFNDEF ENGLISH} in ENDE.PAS */
/* ADDRESS: MAIN 0x00043f47 */
void EndMenuWriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x00043f4e */
void EndMenuReadStateHook(void *StateFile)
{
}
#endif
