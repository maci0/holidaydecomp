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

#ifdef SPLICE
/* ADDRESS: MAIN 0x0004347d */
/* FRAME 2 */
uint8_t NEAR PointInEndMenuRegion(int X, int Y, int8_t RegionIndex)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, EndMenuBounds[RegionIndex][0], EndMenuBounds[RegionIndex][1],
                               EndMenuBounds[RegionIndex][2], EndMenuBounds[RegionIndex][3]);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000434ca */
/* FRAME 4 */
void RestoreEndMenuButtonBackground(int8_t ButtonIndex, void *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(EndBackgroundBitmapPtr));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(((TEndeform *)Window)->EndeImage));
    BitBlt(L.DestinationDC, EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][1],
           EXTENT(EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][2]),
           EXTENT(EndMenuBounds[ButtonIndex][1], EndMenuBounds[ButtonIndex][3]), L.SourceDC,
           EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][1], 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043588 */
void DrawPressedEndMenuButtonCaption(int8_t ButtonIndex, uint8_t *CaptionArg, TEndeform *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(*(TObject *)&Window->EndeImage, 9, EndMenuBounds[ButtonIndex][0] + 3,
                   EndMenuBounds[ButtonIndex][1] + 2, EndMenuBounds[ButtonIndex][2] - EndMenuBounds[ButtonIndex][0], 1,
                   1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043603 */
void DrawReleasedEndMenuButtonCaption(int8_t ButtonIndex, uint8_t *CaptionArg, TEndeform *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(*(TObject *)&Window->EndeImage, 9, EndMenuBounds[ButtonIndex][0] + 2,
                   EndMenuBounds[ButtonIndex][1] + 1, EndMenuBounds[ButtonIndex][2] - EndMenuBounds[ButtonIndex][0], 1,
                   1, Caption);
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
/* FRAME 4 */
void DrawPressedEndMenuButton(int8_t ButtonIndex, TEndeform *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->EndeImage));
    _AL = ButtonIndex; /* callers pass 1, 4 or 6; other source handles are undefined */
    if (_AL == 1)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
    else if (_AL == 6 || _AL == 4)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(EndPressedButtonsBitmapPtr));
    BitBlt(L.DestinationDC, EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][1],
           EXTENT(EndMenuBounds[ButtonIndex][0], EndMenuBounds[ButtonIndex][2]),
           EXTENT(EndMenuBounds[ButtonIndex][1], EndMenuBounds[ButtonIndex][3]), L.SourceDC, 0, 0, 0x00CC0020L);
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
            TControl__SetHeight(16, Self);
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
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(WindowDragCursor.X - WindowDragOffset.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(WindowDragCursor.Y - WindowDragOffset.Y))),
                         Self);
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
/* FRAME 256 */
/* ARM CALLS */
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
            TControl__SetHeight(EndMenuBounds[0][3] + 1, Self); /* region 0 Bottom */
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
    DrawBitmapText(*(TObject *)&Window->EndeImage, 1, EndMenuBounds[2][0], EndMenuBounds[2][1] + 1,
                   EndMenuBounds[2][2] - EndMenuBounds[2][0], 1, 1, CommonCaptionsPtr[1]);
    DrawBitmapText(*(TObject *)&Window->EndeImage, 7, EndMenuBounds[3][0], EndMenuBounds[3][1],
                   EndMenuBounds[3][2] - EndMenuBounds[3][0], 1, 1, CommonCaptionsPtr[2]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043b5f */
/* FRAME 260 */
void TEndeform__FormShow(TObject Sender, TEndeform *Self)
{
    struct {
        uint8_t Temp[256];
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    PauseMainAnimationTimer();
    SaveAndDisableOtherWindows(3);
    TControl__SetEnabled(1, Self);
    /* EndMenuBounds[0] is the whole window: [2] Right, [3] Bottom */
    _AX = DisplayHeight;
    _AX -= EndMenuBounds[0][3];
    _CX = 2;
    TControl__SetTop((int)_AX / (int)_CX, Self);
    _AX = DisplayWidth;
    _AX -= EndMenuBounds[0][2];
    _CX = 2;
    TControl__SetLeft((int)_AX / (int)_CX, Self);
    TControl__SetWidth(EndMenuBounds[0][2] + 1, Self);
    TControl__SetHeight(EndMenuBounds[0][3] + 1, Self);
    TControl__SetTop(0, Self->EndeImage);
    TControl__SetLeft(0, Self->EndeImage);
    TControl__SetWidth(EndMenuBounds[0][2] + 1, Self->EndeImage);
    TControl__SetHeight(EndMenuBounds[0][3] + 1, Self->EndeImage);
    EndBackgroundBitmapPtr = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x3B45)); /* Exitform.BMP; offset copied from the original */
    TGraphic__LoadFromFile(L.Temp, EndBackgroundBitmapPtr);
    EndPressedButtonsBitmapPtr = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x3B52)); /* BilButPr.BMP */
    TGraphic__LoadFromFile(L.Temp, EndPressedButtonsBitmapPtr);
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(EndBackgroundBitmapPtr));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->EndeImage));
    BitBlt(L.DestinationDC, 0, 0, Self->Form.Width, Self->Form.Height, L.SourceDC, 0, 0,
           0x00CC0020L); /* Width, Height */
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
/* FRAME 256 */
void TEndeform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TEndeform *Self)
{
    uint8_t Temp[256];
    _AX = *Key;
    if (_AX == 32 || _AX == 27) { /* VK_SPACE, VK_ESCAPE */
        if (Self->QuitInProgress == 0) {
            TForm__Hide(Self);
            ResumeMainAnimationTimer();
        }
    } else if (_AX == 13) { /* VK_RETURN */
        TForm__Hide(Self);
        Self->QuitInProgress = 1;
        TApplication__ProcessMessages(Application);
        SaveGameToFile((PStrLoad(Temp, MapDirectory), PStrCat(Temp, CODE_LITERAL(0x3D27)), Temp)); /* Last.map */
        ShowQuitMovie(EndingFormPtr);
        Self->QuitInProgress = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043dc4 */
/* FRAME 516 */
void NEAR LoadCommonTextResources(void)
{
    struct {
        uint8_t Path[256], UnusedByte0;
        int8_t HintIndex;
        uint8_t UnusedByte;
        int8_t CaptionIndex;
        TText CaptionFile;
    } L;
    AssignText(L.CaptionFile,
               (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(0x3DB7)), L.Path)); /* Sonstige.txt */
    ResetText(L.CaptionFile);
    ReadLnEnd(L.CaptionFile);
    CurrencyFactor = ReadInteger(L.CaptionFile);
    ReadLnEnd(L.CaptionFile);
    for (L.CaptionIndex = 0;; L.CaptionIndex++) {
        ReadLnEnd(L.CaptionFile);
        READ_LINE(L.CaptionFile, CommonCaptionsPtr[L.CaptionIndex]);
        if (L.CaptionIndex == 23)
            break;
    }
    ReadLnEnd(L.CaptionFile);
    for (L.HintIndex = 0;; L.HintIndex++) {
        ReadLnEnd((ReadString(L.CaptionFile, ContextHintRows[L.HintIndex], 30), L.CaptionFile));
        if (L.HintIndex == 34)
            break;
    }
    CloseText(L.CaptionFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00043ea6 */
void InitializeCommonTextResources(void)
{
    CommonCaptionsPtr = GetMem(0x1800); /* SizeOf(TCommonMenuCaptions) */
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
    FreeMem(*(TObject NEAR *)&CommonCaptionsPtr, 0x1800);
    FreeMem(*(TObject NEAR *)&CurrencyTextPtr, 0x100);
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
