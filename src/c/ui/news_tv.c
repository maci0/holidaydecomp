/* MONITOR.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/animation.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "game/state_io.h"
#include "ui/news_tv.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009034f */
void NEAR StopMonitorVideo(void)
{
    *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 2;
    TControl__Hide(MonitorFormPtr->Panel1);
    TMediaPlayer__Eject(MonitorFormPtr->MediaPlayer1);
    NewsVideoPlaying = 0;
    TMediaPlayer__Close(MonitorFormPtr->MediaPlayer1);
    if (NewsSpeechOpen == 1) {
        TMediaPlayer__Close(MonitorFormPtr->MediaPlayer2);
        ActivateWaveMixer();
        SetWaveOutputVolume(WaveEffectsVolume);
        NewsSpeechOpen = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091599 */
/* FRAME 2 */
uint8_t NEAR IsMonitorControlHit(int X, int Y, int8_t RegionIndex)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, MonitorControlBounds[RegionIndex][0], MonitorControlBounds[RegionIndex][1],
                               MonitorControlBounds[RegionIndex][2], MonitorControlBounds[RegionIndex][3]);
    return Result;
}
#endif

#define PRESS_STRIP(Region, SourceX)                                                                                   \
    {                                                                                                                  \
        NewsPressedRegion = (Region);                                                                                  \
        BitBlt(NewsTitleDestDC, MonitorControlBounds[Region][0], MonitorControlBounds[Region][1], 32, 32,              \
               NewsButtonStripCanvasHandle, (SourceX), 0, 0x00CC0020L);                                                \
        TControl__Refresh(MonitorFormPtr->tvimage);                                                                    \
        PlaySoundEffect(8);                                                                                            \
    }

#ifdef SPLICE
/* ADDRESS: MAIN 0x000915e6 */
void HandleMonitorImageMouseDown(int X, int Y)
{
    if (NewsVideoPlaying == 1)
        StopMonitorVideo();
    if (NewsSpeechOpen == 1) {
        TMediaPlayer__Close(MonitorFormPtr->MediaPlayer2);
        ActivateWaveMixer();
        SetWaveOutputVolume(WaveEffectsVolume);
        NewsSpeechOpen = 0;
    }
    NewsButtonStripCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(NewsButtonStripBitmap));
    NewsTitleDestDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvimage)); /* Handles.Dest */
    NewsMonitorCloseRequested = 0;
    if (IsMonitorControlHit(X, Y, 2) && NewsMonitorInputReady == 1)
        PRESS_STRIP(2, 36)
    if (IsMonitorControlHit(X, Y, 3) && NewsMonitorInputReady == 1)
        PRESS_STRIP(3, 72)
    if (IsMonitorControlHit(X, Y, 1) && NewsMonitorInputReady == 1) {
        NewsPressedRegion = 1;
        TControl__Refresh(MonitorFormPtr->tvimage);
        PlaySoundEffect(8);
    }
    if (IsMonitorControlHit(X, Y, 4) && NewsMonitorInputReady == 1)
        PRESS_STRIP(4, 108)
    NewsMonitorInputReady = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091794 */
/* ARM CALLS */
void HandleMonitorImageMouseUp(int X, int Y)
{
    if (IsMonitorControlHit(X, Y, 2) && NewsMonitorInputReady == 0 && NewsPressedRegion == 2) {
        if ((int)SelectedNewsIndex > 0)
            SelectedNewsIndex--;
        else
            SelectedNewsIndex = (_AX = 0, _AX);
        *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 3; /* Playback.Phase */
        DrawNewsEntry(SelectedNewsIndex);
        PlaySoundEffect(10);
    }
    if (IsMonitorControlHit(X, Y, 3) && NewsMonitorInputReady == 0 && NewsPressedRegion == 3) {
        if ((int)SelectedNewsIndex < (int)LatestNewsSlotIndex)
            SelectedNewsIndex++;
        else
            SelectedNewsIndex = LatestNewsSlotIndex;
        *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 3;
        DrawNewsEntry(SelectedNewsIndex);
        PlaySoundEffect(10);
    }
    if (IsMonitorControlHit(X, Y, 1) && NewsMonitorInputReady == 0 && NewsPressedRegion == 1) {
        if (NewsCenterOnEvent == 1) {
            NewsCenterOnEvent = 0;
            RecenterMainMapViewport(NewsQueuePtr[SelectedNewsIndex].PreviousViewportX,
                                    NewsQueuePtr[SelectedNewsIndex].PreviousViewportY, MainScreenFormPtr);
            TControl__Refresh(MainScreenFormPtr->Hauptbild);
            PlaySoundEffect(10);
        } else {
            NewsCenterOnEvent = 1;
            RecenterMainMapViewport(NewsQueuePtr[SelectedNewsIndex].EventX, NewsQueuePtr[SelectedNewsIndex].EventY,
                                    MainScreenFormPtr);
            TControl__Refresh(MainScreenFormPtr->Hauptbild);
            PlaySoundEffect(10);
        }
    }
    if (IsMonitorControlHit(X, Y, 4) && NewsMonitorInputReady == 0 && NewsPressedRegion == 4) {
        NewsMonitorCloseRequested = 1;
        PlaySoundEffect(10);
    }
    NewsMonitorInputReady = 1;
    if (NewsMonitorCloseRequested == 1)
        CloseNewsMonitor();
    if (NewsMonitorCloseRequested == 0)
        DrawNewsEntry(SelectedNewsIndex);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091939 */
void HandleMonitorTitleMouseDown(int X, int Y)
{
    if (NewsVideoPlaying == 1)
        StopMonitorVideo();
    if (NewsSpeechOpen == 1) {
        TMediaPlayer__Close(MonitorFormPtr->MediaPlayer2);
        ActivateWaveMixer();
        SetWaveOutputVolume(WaveEffectsVolume);
        NewsSpeechOpen = 0;
    }
    if (IsMonitorControlHit(X, Y, 5) && NewsMonitorInputReady == 1) {
        NewsPressedRegion = 5;
        NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
        NewsTitleDestDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvleiimage));
        BitBlt(NewsTitleDestDC, 0, 0, 16, 16, NewsTitleSourceDC, 0, 0, 0x00CC0020L);
        TControl__Refresh(MonitorFormPtr->tvleiimage);
    }
    if (IsMonitorControlHit(X, Y, 6) && NewsMonitorInputReady == 1) {
        NewsPressedRegion = 6;
        GetCursorPos(&WindowDragOffset);
        WindowDragOffset.X = WindowDragOffset.X - MonitorFormPtr->Form.Left; /* - TV.Left */
        WindowDragOffset.Y = WindowDragOffset.Y - MonitorFormPtr->Form.Top;  /* - TV.Top */
        TForm__SetClientHeight(16, MonitorFormPtr);
    }
    NewsMonitorInputReady = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091a4b */
void HandleMonitorTitleMouseUp(int X, int Y)
{
    if (IsMonitorControlHit(X, Y, 5) && NewsMonitorInputReady == 0 && NewsPressedRegion == 5)
        NewsMonitorCloseRequested = 1;
    if (NewsPressedRegion == 6)
        TForm__SetClientHeight(335, MonitorFormPtr);
    if (NewsMonitorCloseRequested == 1)
        CloseNewsMonitor();
    NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsTitleBackgroundBitmap));
    NewsTitleDestDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvleiimage));
    BitBlt(NewsTitleDestDC, 0, 0, 352, 16, NewsTitleSourceDC, 0, 0, 0x00CC0020L);
    DrawBitmapText(*(TObject *)&MonitorFormPtr->tvleiimage, 10, 0, 0,
                   MonitorControlBounds[6][2] - MonitorControlBounds[6][0], 0, 1, NewsTitleTextPtr);
    TControl__Refresh(MonitorFormPtr->tvleiimage);
    if (NewsMonitorCloseRequested == 0)
        DrawNewsEntry(SelectedNewsIndex);
    NewsMonitorInputReady = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009249d */
/* FRAME 2 */
void FreeNewsMonitorResources(void)
{
    uint16_t TemplateIndex;
    for (TemplateIndex = 0;; TemplateIndex++) {
        FreeMem(NewsTemplateTablePtrs[TemplateIndex], 0x5A00);
        if (TemplateIndex == 2)
            break;
    }
    FreeMem(NewsMediaNamesPtr, 0xDB6);
    FreeMem((TObject)NewsQueuePtr, 26 * sizeof(TNewsQueueEntry));
    FreeMem((TObject)NewsTitleTextPtr, 0x1F);
    TObject__Free(NewsWindowBackgroundBitmap);
    TObject__Free(NewsTitleBackgroundBitmap);
    TObject__Free(NewsButtonStripBitmap);
    TObject__Free(NewsAnimationBitmap);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000926b0 */
void TFernseher__FormShow(void *Sender, void *Self)
{
}

/* ADDRESS: MAIN 0x0009286b */
void TFernseher__tvimageMouseDown(void *Sender, uint8_t Button, uint8_t Shift, int X, int Y, void *Self)
{
    HandleMonitorImageMouseDown(X, Y);
}

/* ADDRESS: MAIN 0x0009287d */
void TFernseher__tvimageMouseUp(void *Sender, uint8_t Button, uint8_t Shift, int X, int Y, void *Self)
{
    HandleMonitorImageMouseUp(X, Y);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009288f */
void TFernseher__tvleiimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TFernseher *Self)
{
    Self->TitleDragging = 0;
    if (X >= 16 && (int)(_AX = X) <= Self->Form.Width && Y >= 0 && Y < 16) {
        Self->TitleDragging = 1;
        GetCursorPos(&Self->TitleDragAnchor);
        Self->TitleDragAnchor.X = Self->TitleDragAnchor.X - Self->Form.Left;
        Self->TitleDragAnchor.Y = Self->TitleDragAnchor.Y - Self->Form.Top;
        if (Self->TitleCollapsed == 0) {
            Self->TitleExpandedHeight = Self->Form.Height;
            TControl__SetHeight(16, Self);
        }
        Self->TitleCollapsed = (Shift & 0x40) != 0;
    } /* ssDouble */
    else
        HandleMonitorTitleMouseDown(X, Y);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092922 */
#pragma option -O-  /* Delphi's inner jne targets the then-arm's jmp; -O threads it */
void TFernseher__tvleiimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TFernseher *Self)
{
    if (Self->TitleDragging != 0) {
        if (Self->TitleCollapsed == 0)
            TControl__SetHeight(Self->TitleExpandedHeight, Self);
    } else
        HandleMonitorTitleMouseUp(X, Y);
}
#pragma option -O
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000929e2 */
void TFernseher__FormHide(TObject Sender, void *Self)
{
    if (NewsVideoPlaying != 0)
        StopMonitorVideo();
    ActivateWaveMixer();
    SetWaveOutputVolume(WaveEffectsVolume);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092955 */
void TFernseher__tvleiimageMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TFernseher *Self)
{
    if (Self->TitleDragging != 0 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&Self->TitleDragCursor);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->TitleDragCursor.X - Self->TitleDragAnchor.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->TitleDragCursor.Y - Self->TitleDragAnchor.Y))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092a05 */
void InitializeSessionOptions(void)
{
    InitializeGameOptions();
    ResetSessionFlags();
    ClearMissHolidayActorSpawned();
}
#endif
