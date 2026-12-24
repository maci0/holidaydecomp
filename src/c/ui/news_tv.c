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
#include "game/accounting.h"
#include "ui/auction.h"
#include "ui/background.h"
#include "ui/build_menu.h"
#include "game/construction.h"
#include "ui/end_menu.h"
#include "ui/file_menu.h"
#include "ui/finance_menu.h"
#include "ui/game_over.h"
#include "render/map_render.h"
#include "ui/overview_map.h"
#include "ui/sabotage.h"
#include "ui/top_menu.h"
#include "game/world_objects.h"
#include "game/map_queries.h"
#include "ui/info_box.h"
#include "ui/news_tv.h"

/* The data files hold numbers in columns of this width; NEXT_NUMBER reads the first one left in the line. */
#define NUMBER_WIDTH 5
#define NEXT_NUMBER StrToInt((SysCopy(L.Temp, L.DataLine, 1, NUMBER_WIDTH), L.Temp))

/* the message texts, one table per wording */
#define NEWS_TEMPLATES(Variant) ((uint8_t (*)[256])NewsTemplateTablePtrs[Variant])

#ifdef SPLICE
/* ADDRESS: MAIN 0x000901bd */
/* FRAME 514 */
void NEAR PlayMonitorVideo(uint8_t *FileNameArg)
{
    struct {
        uint8_t Temp[256];
        uint8_t SavedMainEnabled, SavedTimerEnabled;
        uint8_t FileName[256];
    } L;
    StrParam(L.FileName, FileNameArg);
    if (MonitorFormPtr->Form.Visible != 0) {
        DeactivateWaveMixer();
        L.SavedTimerEnabled = TIMER_ENABLED(MainScreenFormPtr->AnimationsTimer);
        TTimer__SetEnabled(0, MainScreenFormPtr->AnimationsTimer);
        L.SavedMainEnabled = MainScreenFormPtr->Form.Enabled;
        TControl__SetEnabled(1, MainScreenFormPtr);
        TWinControl__SetFocus(MainScreenFormPtr);
        TControl__SetEnabled(L.SavedMainEnabled, MainScreenFormPtr);
        TApplication__ProcessMessages(Application);
        *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 1; /* Playback.Phase */
        TControl__SetHeight(0, MonitorFormPtr->Panel1);
        TControl__Show(MonitorFormPtr->Panel1);
        TWinControl__SetFocus(InfoBoxFormPtr);
        TControl__SetLeft(9, MonitorFormPtr->Panel1);
        TControl__SetTop(25, MonitorFormPtr->Panel1);
        TControl__SetWidth(332, MonitorFormPtr->Panel1);
        NewsVideoPlaying = 1;
        PStrStore((PStrLoad(L.Temp, MovieDirectory), PStrCat(L.Temp, L.FileName), L.Temp),
                  MEDIA_FILE_NAME(MonitorFormPtr->MediaPlayer1), 255);
        TMediaPlayer__Open(MonitorFormPtr->MediaPlayer1);
        TMediaPlayer__Play(MonitorFormPtr->MediaPlayer1);
        TApplication__ProcessMessages(Application);
        TControl__SetHeight(256, MonitorFormPtr->Panel1);
        TTimer__SetEnabled(L.SavedTimerEnabled, MainScreenFormPtr->AnimationsTimer);
    }
}
#endif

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
/* ADDRESS: MAIN 0x000903c5 */
#define TEMPLATE_CODE NewsQueuePtr[NewsIndex].TemplateCode
#define TEMPLATE_CHAR NEWS_TEMPLATES(TEMPLATE_CODE % 3)[TEMPLATE_CODE / 3][L.CharIndex]
#define APPEND(Text) PStrStore((PStrLoad(L.Temp, L.Message), PStrCat(L.Temp, Text), L.Temp), L.Message, 255)
#define APPEND_RESULT(Text)                                                                                            \
    PStrStore((PStrLoad(L.Joined, L.Message), PStrCat(L.Joined, Text), L.Joined), L.Message, 255)
#define SPACE CODE_LITERAL(0x03C3)
/* FRAME 786 */
/* STRING RESULT */
void NEAR FormatNewsMessage(uint8_t *Result, uint16_t NewsIndex)
{
    struct {
        uint8_t Joined[256], Temp[256], Pad0[4];
        uint16_t UnusedFirst;
        uint8_t Pad6[2];
        uint16_t UnusedSecond;
        uint8_t PadA[3], UnusedLast, PadE[2];
        int CharIndex;
        uint8_t Message[256];
    } L;
    L.CharIndex = 1;
    L.UnusedLast = 0;
    L.Message[0] = 0;
    L.UnusedSecond = 0;
    L.UnusedFirst = 0;
    do {
        _AL = TEMPLATE_CHAR;
        if (_AL == '&') { /* a hotelier's name */
            L.CharIndex++;
            _AL = TEMPLATE_CHAR;
            if (_AL == '1') {
                APPEND(TileOwnerDisplayNames[NewsQueuePtr[NewsIndex].FirstNameIndex]);
                L.CharIndex++;
                ARM_ENDS();
            } else if (_AL == '2') {
                APPEND(TileOwnerDisplayNames[NewsQueuePtr[NewsIndex].SecondNameIndex]);
                L.CharIndex++;
                ARM_ENDS();
            }
            APPEND(SPACE);
            ARM_ENDS();
        } else if (_AL == '}') { /* an amount */
            L.CharIndex++;
            _AL = TEMPLATE_CHAR;
            if (_AL == '1') {
                APPEND_RESULT((FormatScaledInteger(L.Temp, NewsQueuePtr[NewsIndex].FirstAmount), L.Temp));
                L.CharIndex++;
                ARM_ENDS();
            } else if (_AL == '2') {
                APPEND_RESULT((FormatScaledInteger(L.Temp, NewsQueuePtr[NewsIndex].SecondAmount), L.Temp));
                L.CharIndex++;
                ARM_ENDS();
            }
            APPEND(SPACE);
            ARM_ENDS();
        } else if (_AL == '$') { /* the currency */
            L.CharIndex++;
            APPEND(CurrencyTextPtr);
            APPEND(SPACE);
            ARM_ENDS();
        } else {
            APPEND_RESULT((SysCharStr(L.Temp, TEMPLATE_CHAR), L.Temp));
            ARM_ENDS();
        }
        L.CharIndex++;
    } while (TEMPLATE_CHAR != '*');
    PStrStore(L.Message, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009077a */
void CloseNewsMonitor(void)
{
    if (MonitorFormPtr->Form.Visible) {
        NewsWindowLeft = MonitorFormPtr->Form.Left;
        NewsWindowTop = MonitorFormPtr->Form.Top;
        TForm__SetClientWidth(0, MonitorFormPtr);
        TForm__SetClientHeight(0, MonitorFormPtr);
        TControl__SetHeight(0, MonitorFormPtr->tvleiimage);
        TControl__SetWidth(0, MonitorFormPtr->tvleiimage);
        TControl__SetHeight(0, MonitorFormPtr->tvimage);
        TControl__SetWidth(0, MonitorFormPtr->tvimage);
        DeactivateModeButton(3);
        if (NewsVideoPlaying != 0)
            StopMonitorVideo();
        if (NewsSpeechOpen == 1) {
            TMediaPlayer__Close(MonitorFormPtr->MediaPlayer2);
            ActivateWaveMixer();
            SetWaveOutputVolume(WaveEffectsVolume);
            NewsSpeechOpen = 0;
        }
        TForm__Hide(MonitorFormPtr);
        PlaySoundEffect(14);
        TForm__Show(MainScreenFormPtr);
    }
    NewsAudioAndPauseFlags[1] = 0;
    if (GameFeatureFlags[1] != 0) {
        ActivateWaveMixer();
        SetWaveOutputVolume(WaveEffectsVolume);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009087f */
#define NEWS_ENTRY NewsQueuePtr[NewsIndex]
/* FRAME 256 */
void NEAR DrawNewsEntry(uint16_t NewsIndex)
{
    uint8_t Temp[256];
    NewsQueueEmptyFlag = 0;
    NewsBackDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsWindowBackgroundBitmap));
    NewsTitleDestDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvimage));
    BitBlt(NewsTitleDestDC, 0, 0, 352, 319, NewsBackDC, 0, 0, SRCCOPY);
    NewsEntryPhoto = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    TGraphic__LoadFromFile(
        (PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, NewsMediaNames[NEWS_ENTRY.Kind].Image), Temp), NewsEntryPhoto);
    NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsEntryPhoto));
    NewsTitleDestDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvimage));
    BitBlt(NewsTitleDestDC, 54, 72, 125, 125, NewsTitleSourceDC, 0, 0, SRCCOPY);
    TObject__Free(NewsEntryPhoto);
    if (NewsCenterOnEvent == 1) {
        NewsButtonStripCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(NewsButtonStripBitmap));
        BitBlt(NewsTitleDestDC, MonitorControlBounds[1][0], MonitorControlBounds[1][1], 32, 32,
               NewsButtonStripCanvasHandle, 0, 0, SRCCOPY);
    }
    DrawBitmapText(*(TObject *)&MonitorFormPtr->tvimage, 9, 192, 38, 135, 0, 1, NEWS_ENTRY.DateText);
    DrawBitmapText(*(TObject *)&MonitorFormPtr->tvimage, 10, 24, 214, 305, 0, 1,
                   (FormatNewsMessage(Temp, NewsIndex), Temp));
    TControl__Refresh(MonitorFormPtr->tvimage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00090a54 */
#define NEWS_SLOTS 26
#define NO_SPEECH CODE_LITERAL(0x0A45) /* 'kein' */
#define SELECTED_NEWS NewsQueuePtr[SelectedNewsIndex]
#define CENTER_MAP_ON_EVENT()                                                                                          \
    if (CenterOnEvent != 0) {                                                                                          \
        RecenterMainMapViewport(SELECTED_NEWS.EventX, SELECTED_NEWS.EventY, MainScreenFormPtr);                        \
        TControl__Refresh(MainScreenFormPtr->Hauptbild);                                                               \
    }
#define SHOW_SELECTED_NEWS()                                                                                           \
    ShowNewsEntry(SelectedNewsIndex);                                                                                  \
    NewsAutoPlaybackActive = 1;                                                                                        \
    if (NewsAudioAndPauseFlags[0] != 0 && PStrDiffer(NewsMediaNames[SELECTED_NEWS.Kind].Sound, NO_SPEECH)) {           \
        PStrStore((PStrLoad(L.Temp, SpeechDirectoryPaths[SELECTED_NEWS.TemplateCode % 3]),                             \
                   PStrCat(L.Temp, NewsMediaNames[SELECTED_NEWS.Kind].Sound), L.Temp),                                 \
                  MEDIA_FILE_NAME(MonitorFormPtr->MediaPlayer2), 255);                                                 \
        TMediaPlayer__Open(MonitorFormPtr->MediaPlayer2);                                                              \
        NewsSpeechOpen = 1;                                                                                            \
    } else                                                                                                             \
        NewsSpeechOpen = 0
#define START_NEWS_PLAYBACK()                                                                                          \
    PlaySoundEffect(36);                                                                                               \
    NewsPlaybackStartTick = GetTickCount()
/* FRAME 262 */
void QueueNewsMessage(uint16_t MessageKind, uint16_t FirstNameIndex, uint16_t SecondNameIndex, int32_t FirstAmount,
                      int32_t SecondAmount, int32_t EventPoint, uint8_t CenterOnEvent)
{
    struct {
        uint8_t Temp[256];
        int SlotIndex, ShiftIndex, Unused;
    } L;
    NewsQueueEmptyFlag = 0;
    for (L.SlotIndex = 0;; L.SlotIndex++) {
        if (NewsQueuePtr[L.SlotIndex].Stamp == -1 || L.SlotIndex == NEWS_SLOTS - 1) {
            SelectedNewsIndex = L.SlotIndex;
            LatestNewsSlotIndex = L.SlotIndex;
            if (L.SlotIndex == NEWS_SLOTS - 1) { /* full: the oldest message goes */
                for (L.ShiftIndex = 0;; L.ShiftIndex++) {
                    NewsQueuePtr[L.ShiftIndex].Stamp = NewsQueuePtr[L.ShiftIndex + 1].Stamp;
                    NewsQueuePtr[L.ShiftIndex].FirstNameIndex = NewsQueuePtr[L.ShiftIndex + 1].FirstNameIndex;
                    NewsQueuePtr[L.ShiftIndex].SecondNameIndex = NewsQueuePtr[L.ShiftIndex + 1].SecondNameIndex;
                    NewsQueuePtr[L.ShiftIndex].FirstAmount = NewsQueuePtr[L.ShiftIndex + 1].FirstAmount;
                    NewsQueuePtr[L.ShiftIndex].SecondAmount = NewsQueuePtr[L.ShiftIndex + 1].SecondAmount;
                    NewsQueuePtr[L.ShiftIndex].TemplateCode = NewsQueuePtr[L.ShiftIndex + 1].TemplateCode;
                    NewsQueuePtr[L.ShiftIndex].Kind = NewsQueuePtr[L.ShiftIndex + 1].Kind;
                    PStrStore(NewsQueuePtr[L.ShiftIndex + 1].DateText, NewsQueuePtr[L.ShiftIndex].DateText, 255);
                    EVENT_POINT(NewsQueuePtr[L.ShiftIndex]) = EVENT_POINT(NewsQueuePtr[L.ShiftIndex + 1]);
                    PREVIOUS_VIEWPORT(NewsQueuePtr[L.ShiftIndex]) = PREVIOUS_VIEWPORT(NewsQueuePtr[L.ShiftIndex + 1]);
                    if (L.ShiftIndex == NEWS_SLOTS - 2)
                        break;
                }
            }
            L.SlotIndex = NEWS_SLOTS - 1;
        }
        if (L.SlotIndex == NEWS_SLOTS - 1)
            break;
    }
    NewsCenterOnEvent = CenterOnEvent;
    SELECTED_NEWS.Stamp = EventClock;
    SELECTED_NEWS.FirstNameIndex = FirstNameIndex;
    SELECTED_NEWS.SecondNameIndex = SecondNameIndex;
    SELECTED_NEWS.FirstAmount = FirstAmount;
    SELECTED_NEWS.SecondAmount = SecondAmount;
    SELECTED_NEWS.TemplateCode = (int)LONG_SUM((uint32_t)Random(3), (int32_t)(int)(MessageKind * 3));
    SELECTED_NEWS.Kind = MessageKind;
    PStrStore((FormatCalendarDate(L.Temp, GameCalendar), L.Temp), SELECTED_NEWS.DateText, 255);
    PREVIOUS_VIEWPORT(SELECTED_NEWS) = PackedViewportOrigin;
    EVENT_POINT(SELECTED_NEWS) = EventPoint;
    switch (NewsCategoryByMessageKind[MessageKind]) {
        case 0:
            if (NewsCategoryFlags01[0] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            ARM_ENDS();
            break;
        case 1:
            if (NewsCategoryFlags01[1] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            ARM_ENDS();
            break;
        case 2:
            if (NewsCategoryFlags23[0] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            ARM_ENDS();
            break;
        case 3:
            if (NewsCategoryFlags23[1] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            ARM_ENDS();
            break;
        case 4:
            SHOW_SELECTED_NEWS();
            START_NEWS_PLAYBACK();
            ARM_ENDS();
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000912e9 */
/* FRAME 18 */
void ShowNewsEntry(uint16_t NewsIndex)
{
    struct {
        int LastOffsetY, LastOffsetX, OffsetY, OffsetX, StructureKind;
        TPoint FootprintTile, Base;
    } L;
    if (NewsQueueEmptyFlag == 0) {
        TControl__Hide(MonitorFormPtr->Panel1);
        NewsAudioAndPauseFlags[1] = 1;
        NewsAutoPlaybackActive = 0;
        ActivateModeButton(3);
        NewsSpeechStartState = 0;
        *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 0; /* Playback.Phase */
        TControl__SetTop(NewsWindowTop, MonitorFormPtr);
        TControl__SetLeft(NewsWindowLeft, MonitorFormPtr);
        if (NewsQueuePtr[NewsIndex].Kind == 21) {
            NormalizeMapPoint(*(int32_t *)&NewsQueuePtr[NewsIndex].EventX, &L.Base);
            L.StructureKind = ReadBoundedStructureTileKind(L.Base.X, L.Base.Y);
            L.LastOffsetX = Footprints[L.StructureKind].Width - 1;
            L.OffsetX = 0;
            if (L.OffsetX <= L.LastOffsetX) {
                for (;; L.OffsetX++) {
                    L.LastOffsetY = Footprints[L.StructureKind].Height - 1;
                    L.OffsetY = 0;
                    if (L.OffsetY <= L.LastOffsetY) {
                        for (;; L.OffsetY++) {
                            L.FootprintTile.X = L.Base.X + L.OffsetX;
                            L.FootprintTile.Y = L.Base.Y + L.OffsetY;
                            SpawnActorAtPosition(*(int32_t *)&L.FootprintTile, 70);
                            if (L.OffsetY == L.LastOffsetY)
                                break;
                        }
                    }
                    if (L.OffsetX == L.LastOffsetX)
                        break;
                }
            }
            TControl__SetLeft(0, MonitorFormPtr);
        }
        TForm__SetClientWidth(352, MonitorFormPtr);
        TForm__SetClientHeight(335, MonitorFormPtr);
        TControl__SetTop(16, MonitorFormPtr->tvimage);
        TControl__SetLeft(0, MonitorFormPtr->tvimage);
        TControl__SetWidth(352, MonitorFormPtr->tvleiimage);
        TControl__SetHeight(16, MonitorFormPtr->tvleiimage);
        TControl__SetTop(0, MonitorFormPtr->tvleiimage);
        TControl__SetLeft(0, MonitorFormPtr->tvleiimage);
        TControl__SetWidth(352, MonitorFormPtr->tvimage);
        TControl__SetHeight(319, MonitorFormPtr->tvimage);
        DrawNewsEntry(NewsIndex);
        NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsTitleBackgroundBitmap));
        NewsTitleDestDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvleiimage));
        BitBlt(NewsTitleDestDC, 0, 0, 352, 16, NewsTitleSourceDC, 0, 0, SRCCOPY);
        DrawBitmapText(*(TObject *)&MonitorFormPtr->tvleiimage, 10, 0, 0,
                       MonitorControlBounds[6][2] - MonitorControlBounds[6][0], 0, 1, NewsTitleTextPtr);
        NewsButtonStripCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(NewsButtonStripBitmap));
        HideInfoBox(InfoBoxFormPtr);
        TControl__SetEnabled(1, MonitorFormPtr);
        TForm__Show(MonitorFormPtr);
        PlaySoundEffect(13);
        NewsPlaybackStartTick = GetTickCount();
    } else
        DeactivateModeButton(3);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00091b3e */
#define SELECTED_MEDIA NewsMediaNames[NewsQueuePtr[SelectedNewsIndex].Kind]
#define NO_FILE CODE_LITERAL(0x1B39) /* 'kein' */
#define SPEECH_DELAY 3000            /* milliseconds */
#define SILENT_NEWS_TIME 6000
#define PLAYBACK_ENDED(Player) LONG_EQUAL(TMediaPlayer__GetPosition(Player), TMediaPlayer__GetLength(Player))
#define DRAW_MOUTH(SourceX) BitBlt(NewsBackDC, 242, 117, 40, 16, NewsSpriteDC, SourceX, 0, SRCCOPY)
#define DRAW_EYES(SourceX) BitBlt(NewsBackDC, 243, 91, 40, 20, NewsSpriteDC, SourceX, 16, SRCCOPY)
#define DRAW_SILENT_SPEAKER()                                                                                          \
    {                                                                                                                  \
        DRAW_MOUTH(0);                                                                                                 \
        DRAW_EYES(0);                                                                                                  \
        TControl__Refresh(MonitorFormPtr->tvimage);                                                                    \
    }
/* The news film, if there is one, then the end of the message. */
#define PLAY_FILM_OR_CLOSE()                                                                                           \
    if (PStrDiffer(SELECTED_MEDIA.Video, NO_FILE)) {                                                                   \
        if (NewsPlaybackPhase == 0)                                                                                    \
            PlayMonitorVideo(SELECTED_MEDIA.Video);                                                                    \
        if (NewsPlaybackPhase != 2 && NewsPlaybackPhase != 3 && NewsVideoPlaying == 1)                                 \
            if (PLAYBACK_ENDED(MonitorFormPtr->MediaPlayer1) && NewsVideoPlaying == 1) {                               \
                StopMonitorVideo();                                                                                    \
                CloseNewsMonitor();                                                                                    \
            }                                                                                                          \
    } else                                                                                                             \
        CloseNewsMonitor();
void UpdateNewsMonitorPlayback(void)
{
    if (NewsAutoPlaybackActive == 1) {
        if (GetTickCount() - NewsPlaybackStartTick >= SPEECH_DELAY && NewsSpeechStartStateBytes[0] == 0)
            if (PStrDiffer(SELECTED_MEDIA.Sound, NO_FILE)) {
                if (NewsSpeechOpen == 1) {
                    DeactivateWaveMixer();
                    ApplyNewsVolume(HIGH_WORD(NewsVolume), LOW_WORD(NewsVolume));
                    TMediaPlayer__Play(MonitorFormPtr->MediaPlayer2);
                }
                NewsSpeechStartStateBytes[0] = 1;
                NewsSpeechStartStateBytes[1] = 0;
            }
        NewsBackDC = TCanvas__GetHandle(TImage__GetCanvas(MonitorFormPtr->tvimage));
        NewsSpriteDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsAnimationBitmap));
        if (NewsSpeechOpen == 1) {
            if (NewsSpeechStartStateBytes[0] != 0) {
                if (PLAYBACK_ENDED(MonitorFormPtr->MediaPlayer2) == 0) {
                    DRAW_MOUTH(Random(5) * 40);
                    DRAW_EYES(0);
                    if (Random(20) == 1)
                        DRAW_EYES((Random(3) + 1) * 40);
                    TControl__Refresh(MonitorFormPtr->tvimage);
                    ARM_ENDS();
                } else
                    DRAW_SILENT_SPEAKER()
            } else
                DRAW_SILENT_SPEAKER()
        } else
            DRAW_SILENT_SPEAKER()
        if (NewsSpeechOpen == 1) {
            if (PLAYBACK_ENDED(MonitorFormPtr->MediaPlayer2)) {
                PLAY_FILM_OR_CLOSE()
            }
        } else if (GetTickCount() - NewsPlaybackStartTick >= SILENT_NEWS_TIME) {
            PLAY_FILM_OR_CLOSE()
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091ffd */
#define NEWS_KINDS 90
#define NEWS_TEMPLATE_BYTES 0x5A00 /* 90 strings */
#define NEWS_MEDIA_ROWS ((TNewsMediaName *)NewsMediaNamesPtr)
#define OPEN_DATA(File, Name)                                                                                          \
    AssignText(File, (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, Name), L.Temp));                            \
    ResetText(File)
#define LOAD_MEDIA_NAMES(Name, Field)                                                                                  \
    OPEN_DATA(L.DataFile, Name);                                                                                       \
    for (L.EntryIndex = 0;; L.EntryIndex++) {                                                                          \
        READ_LINE(L.DataFile, L.Line);                                                                                 \
        PStrStore(L.Line, NewsMediaNames[L.EntryIndex].Field, 12);                                                     \
        if (L.EntryIndex == NEWS_KINDS - 1)                                                                            \
            break;                                                                                                     \
    }                                                                                                                  \
    CloseText(L.DataFile)
#define LOAD_NEWS_BITMAP(Bitmap, Name)                                                                                 \
    Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);                                                               \
    TGraphic__LoadFromFile((PStrLoad(L.Temp, BitmapDirectory), PStrCat(L.Temp, Name), L.Temp), Bitmap)
/* FRAME 900 */
void LoadNewsMonitorResources(void)
{
    struct {
        uint8_t Temp[256];
        uint8_t DataFile[256];
        uint8_t Line[256];
        uint16_t TemplateIndex, EntryIndex;
        uint8_t Unused[128];
    } L;
    for (L.EntryIndex = 0;; L.EntryIndex++) {
        NewsTemplateTablePtrs[L.EntryIndex] = (TObject)GetMem(NEWS_TEMPLATE_BYTES);
        if (L.EntryIndex == 2)
            break;
    }
    NewsTitleTextPtr = GetMem(31);
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x1F91)), L.Temp)); /* nachrich.txt */
    ResetText(L.DataFile);
    READ_LINE(L.DataFile, L.Line);
    PStrStore(L.Line, NewsTitleTextPtr, 30);
    for (L.EntryIndex = 0;; L.EntryIndex++) {
        for (L.TemplateIndex = 0;; L.TemplateIndex++) {
            READ_LINE(L.DataFile, L.Line);
            PStrStore(L.Line, NEWS_TEMPLATES(L.TemplateIndex)[L.EntryIndex], 255);
            if (L.TemplateIndex == 2)
                break;
        }
        if (L.EntryIndex == NEWS_KINDS - 1)
            break;
    }
    CloseText(L.DataFile);
    NewsMediaNames = GetMem(NEWS_KINDS * sizeof(TNewsMediaName));
    NewsQueuePtr = GetMem(26 * sizeof(TNewsQueueEntry));
    LOAD_MEDIA_NAMES(CODE_LITERAL(0x1F9E), Image); /* filename.dat */
    LOAD_MEDIA_NAMES(CODE_LITERAL(0x1FAB), Video); /* filmname.dat */
    LOAD_MEDIA_NAMES(CODE_LITERAL(0x1FB8), Sound); /* sounname.dat */
    for (L.EntryIndex = 0;; L.EntryIndex++) {
        NewsQueuePtr[L.EntryIndex].Stamp = -1;
        NewsQueuePtr[L.EntryIndex].FirstNameIndex = 0;
        NewsQueuePtr[L.EntryIndex].SecondNameIndex = 0;
        NewsQueuePtr[L.EntryIndex].FirstAmount = 0;
        NewsQueuePtr[L.EntryIndex].SecondAmount = 0;
        NewsQueuePtr[L.EntryIndex].TemplateCode = 0;
        NewsQueuePtr[L.EntryIndex].Kind = 0;
        PStrStore(CODE_LITERAL(0x1FC5), NewsQueuePtr[L.EntryIndex].DateText, 255); /* kein Datum */
        if (L.EntryIndex == 25)
            break;
    }
    NewsWindowTop = ((int)DisplayHeight - 334) / 2;
    NewsWindowLeft = ((int)DisplayWidth - 352) / 2;
    NewsQueueEmptyFlag = 1;
    NewsMonitorInputReady = 1;
    NewsMonitorCloseRequested = 0;
    LatestNewsSlotIndex = 0;
    SelectedNewsIndex = 0;
    LOAD_NEWS_BITMAP(NewsWindowBackgroundBitmap, CODE_LITERAL(0x1FD0)); /* tvbild.BMP */
    LOAD_NEWS_BITMAP(NewsAnimationBitmap, CODE_LITERAL(0x1FDB));        /* tvanim.BMP */
    LOAD_NEWS_BITMAP(NewsButtonStripBitmap, CODE_LITERAL(0x1FE6));      /* tvknopf.BMP */
    LOAD_NEWS_BITMAP(NewsTitleBackgroundBitmap, CODE_LITERAL(0x1FF2));  /* tvleis.BMP */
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
/* ADDRESS: MAIN 0x00092524 */
void WriteNewsMonitorState(void *StateFile)
{
    BlockWrite(StateFile, &LatestNewsSlotIndex, 2, 0);
    BlockWrite(StateFile, &NewsQueueEmptyFlag, 1, 0);
    BlockWrite(StateFile, &SelectedNewsIndex, 2, 0);
    BlockWrite(StateFile, NewsQueuePtr, 26 * sizeof(TNewsQueueEntry), 0);
    BlockWrite(StateFile, &NewsWindowLeft, 4, 0);
    BlockWrite(StateFile, &NewsCenterOnEvent, 1, 0);
    BlockWrite(StateFile, &NewsPressedRegion, 1, 0);
    BlockWrite(StateFile, &NewsMonitorCloseRequested, 1, 0);
    BlockWrite(StateFile, &NewsMonitorInputReady, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000925ea */
void ReadNewsMonitorState(void *StateFile)
{
    BlockRead(StateFile, &LatestNewsSlotIndex, 2, 0);
    BlockRead(StateFile, &NewsQueueEmptyFlag, 1, 0);
    BlockRead(StateFile, &SelectedNewsIndex, 2, 0);
    BlockRead(StateFile, NewsQueuePtr, 26 * sizeof(TNewsQueueEntry), 0);
    BlockRead(StateFile, &NewsWindowLeft, 4, 0);
    BlockRead(StateFile, &NewsCenterOnEvent, 1, 0);
    BlockRead(StateFile, &NewsPressedRegion, 1, 0);
    BlockRead(StateFile, &NewsMonitorCloseRequested, 1, 0);
    BlockRead(StateFile, &NewsMonitorInputReady, 1, 0);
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
/* ADDRESS: MAIN 0x000926b7 */
/* Nested in TFernseher.FormKeyDown. */
void NEAR StopNewsPlayback(uint16_t Enclosing)
{
    if (NewsVideoPlaying == 1) {
        StopMonitorVideo();
        if (NewsSpeechOpen == 1) {
            TMediaPlayer__Close(MonitorFormPtr->MediaPlayer2);
            ActivateWaveMixer();
            SetWaveOutputVolume(WaveEffectsVolume);
            NewsSpeechOpen = 0;
        }
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000926f6 */
#define SHOW_SELECTED_ENTRY()                                                                                          \
    *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 3; /* Playback.Phase */                                            \
    DrawNewsEntry(SelectedNewsIndex);                                                                                  \
    PlaySoundEffect(9)
#define CENTER_MAP(X, Y)                                                                                               \
    DrawNewsEntry(SelectedNewsIndex);                                                                                  \
    RecenterMainMapViewport(NewsQueuePtr[SelectedNewsIndex].X, NewsQueuePtr[SelectedNewsIndex].Y, MainScreenFormPtr);  \
    TControl__Refresh(MainScreenFormPtr->Hauptbild);                                                                   \
    PlaySoundEffect(9)
void TFernseher__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self)
{
    if (Shift == 0 || Shift == SHIFT_KEY) {
        _AX = *Key;
        if (_AX == VK_ESCAPE || _AX == VK_SPACE) {
            StopNewsPlayback(ENCLOSING_FRAME);
            CloseNewsMonitor();
        } else if (_AX == VK_LEFT) {
            StopNewsPlayback(ENCLOSING_FRAME);
            if ((int)SelectedNewsIndex > 0)
                SelectedNewsIndex--;
            else
                SelectedNewsIndex = 0;
            SHOW_SELECTED_ENTRY();
        } else if (_AX == VK_RIGHT) {
            StopNewsPlayback(ENCLOSING_FRAME);
            if ((int)SelectedNewsIndex < (int)LatestNewsSlotIndex)
                SelectedNewsIndex++;
            else
                SelectedNewsIndex = LatestNewsSlotIndex;
            SHOW_SELECTED_ENTRY();
        } else if (_AX == VK_RETURN) {
            StopNewsPlayback(ENCLOSING_FRAME);
            if (NewsCenterOnEvent == 1) {
                NewsCenterOnEvent = 0;
                CENTER_MAP(PreviousViewportX, PreviousViewportY);
            } else {
                NewsCenterOnEvent = 1;
                CENTER_MAP(EventX, EventY);
            }
        }
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            CloseNewsMonitor();
        }
    }
}
#endif
#pragma option -O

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092a19 */
/* FRAME 640 */
void LoadSavedGame(uint8_t *FileNameArg)
{
    struct {
        uint8_t Header[256];
        TFile StateFile;
        uint8_t FileName[256];
    } L;
    StrParam(L.FileName, FileNameArg);
    AssignFile(L.StateFile, L.FileName);
    ResetFile(L.StateFile, 1);
    BlockRead(L.StateFile, L.Header, 6, 0);
    ReadCoreGameState(L.StateFile);
    ReadRegionState(L.StateFile);
    ReadEconomyAndWindowStates(L.StateFile);
    ReadAccountingStateFromFile(L.StateFile);
    ReadAnimationState(L.StateFile);
    ReadAuctionState(L.StateFile);
    ReadBuildMenuState(L.StateFile, BuildMenuFormPtr);
    SabotageReadStateHook(L.StateFile);
    ReadModeButtonStates(L.StateFile);
    ReadBuildState(L.StateFile);
    ReadRenderState(L.StateFile);
    FileMenuReadStateHook(L.StateFile);
    ReadTimedEventsState(L.StateFile);
    ReadFinanceWindowState(L.StateFile, FinanceMenuFormPtr);
    ReadGameCalendar(L.StateFile);
    ReadCursorState(L.StateFile);
    BuildMenuReadStateHook(L.StateFile);
    ReadNewsMonitorState(L.StateFile);
    BackgroundReadStateHook(L.StateFile);
    ReadMainWindowState(L.StateFile, MainScreenFormPtr);
    SoundReadStateHook(L.StateFile);
    ReadFinanceAndStatisticsState(L.StateFile);
    ReadConstructionDragState(L.StateFile);
    EndMenuReadStateHook(L.StateFile);
    ReadOverviewWindowState(L.StateFile, OverviewMapFormPtr);
    ReadSabotageAndBuildingEventState(L.StateFile);
    CloseFile(L.StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092bae */
/* FRAME 384 */
void SaveGameToFile(uint8_t *FileNameArg)
{
    struct {
        TFile StateFile;
        uint8_t FileName[256];
    } L;
    StrParam(L.FileName, FileNameArg);
    AssignFile(L.StateFile, L.FileName);
    RewriteFile(L.StateFile, 1);
    BlockWrite(L.StateFile, GameSaveVersionBytes, 6, 0);
    WriteCoreGameState(L.StateFile);
    WriteRegionState(L.StateFile);
    WriteEconomyAndWindowStates(L.StateFile);
    WriteAccountingStateToFile(L.StateFile);
    WriteAnimationState(L.StateFile);
    WriteAuctionState(L.StateFile);
    WriteBuildMenuState(L.StateFile, BuildMenuFormPtr);
    SabotageWriteStateHook(L.StateFile);
    WriteModeButtonStates(L.StateFile);
    WriteBuildState(L.StateFile);
    WriteRenderState(L.StateFile);
    FileMenuWriteStateHook(L.StateFile);
    CloseFile(L.StateFile);
    ResetFile(L.StateFile, 1);
    SeekFile(L.StateFile, FileSize(L.StateFile));
    WriteTimedEventsState(L.StateFile);
    WriteFinanceWindowState(L.StateFile, FinanceMenuFormPtr);
    WriteGameCalendar(L.StateFile);
    WriteCursorState(L.StateFile);
    BuildMenuWriteStateHook(L.StateFile);
    WriteNewsMonitorState(L.StateFile);
    BackgroundWriteStateHook(L.StateFile);
    WriteMainWindowState(L.StateFile, MainScreenFormPtr);
    SoundWriteStateHook(L.StateFile);
    WriteFinanceAndStatisticsState(L.StateFile);
    WriteConstructionDragState(L.StateFile);
    EndMenuWriteStateHook(L.StateFile);
    WriteOverviewWindowState(L.StateFile, OverviewMapFormPtr);
    WriteSabotageAndBuildingEventState(L.StateFile);
    CloseFile(L.StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092d72 */
/* FRAME 384 */
void SaveTerrainMapToFile(uint8_t *FileNameArg)
{
    struct {
        TFile StateFile;
        uint8_t FileName[256];
    } L;
    StrParam(L.FileName, FileNameArg);
    AssignFile(L.StateFile, L.FileName);
    RewriteFile(L.StateFile, 1);
    BlockWrite(L.StateFile, TerrainMapHeader, 256, 0);
    WriteTerrainSnapshot(L.StateFile);
    BlockWrite(L.StateFile, TerrainMapTrailer, 256, 0);
    CloseFile(L.StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092dff */
/* FRAME 772 */
void LoadBuildingPositions(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2DF3)), L.Temp)); /* Hauspos.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, BuildingPositionRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 11)
                break;
        }
        if (L.RowIndex == 672)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092ed8 */
/* FRAME 772 */
void LoadBuildingNumbers(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2ECD)), L.Temp)); /* HausNr.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        else
            Halt(0);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, FootprintRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 7)
                break;
        }
        if (L.RowIndex == 126)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092fbd */
/* FRAME 772 */
void LoadGroundPositions(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        int FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2FB0)), L.Temp)); /* grounpos.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, GroundPositionRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 5)
                break;
        }
        if (L.RowIndex == 140)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093098 */
/* FRAME 772 */
void LoadGroundNumbers(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x308B)), L.Temp)); /* groundNr.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, GroundNumberRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 1)
                break;
        }
        if (L.RowIndex == 94)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093172 */
/* FRAME 772 */
void LoadGraphicPositions(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        int FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x3167)), L.Temp)); /* gfxpos.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        else
            Halt(0);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, GraphicPositionRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 5)
                break;
        }
        if (L.RowIndex == 132)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093256 */
/* FRAME 772 */
void LoadRoadPositions(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        int FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x3249)), L.Temp)); /* straspos.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        else
            Halt(0);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, RoadPositionRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 5)
                break;
        }
        if (L.RowIndex == 44)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093339 */
/* FRAME 772 */
void LoadRiverPositions(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        int FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x332C)), L.Temp)); /* Flusspos.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        if (Eof(L.DataFile) == 0)
            READ_LINE(L.DataFile, L.DataLine);
        else
            Halt(0);
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)NEXT_NUMBER;
            FAR_CELL(uint16_t, RiverPositionRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            SysDelete(L.DataLine, 1, NUMBER_WIDTH);
            if (L.FieldIndex == 5)
                break;
        }
        if (L.RowIndex == 39)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009341c */
/* FRAME 772 */
void LoadBuildingPrices(void)
{
    struct {
        uint8_t Path[256], Unused[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Path, GameDataDirectory), PStrCat(L.Path, CODE_LITERAL(0x340F)), L.Path)); /* Hausprei.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            FAR_CELL(int32_t, BuildingPriceRows, L.RowIndex, L.FieldIndex, _CX) = ReadInteger(L.DataFile);
            ReadEnd(L.DataFile);
            if (L.FieldIndex == 2)
                break;
        }
        BuildingPrices[L.RowIndex].InitialRevenueRate = BuildingPrices[L.RowIndex].RevenueRate;
        ReadLnEnd(L.DataFile);
        if (L.RowIndex == 126)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000934ee */
/* FRAME 772 */
void LoadBuildingData(void)
{
    struct {
        uint8_t Path[256], Unused[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t FieldIndex;
        int RowIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Path, GameDataDirectory), PStrCat(L.Path, CODE_LITERAL(0x34E1)), L.Path)); /* Hausdata.dat */
    ResetText(L.DataFile);
    for (L.RowIndex = 0;; L.RowIndex++) {
        for (L.FieldIndex = 0;; L.FieldIndex++) {
            _CX = (uint16_t)ReadInteger(L.DataFile);
            FAR_CELL(uint16_t, BuildingAttributeRows, L.RowIndex, L.FieldIndex, _DX) = _CX;
            ReadEnd(L.DataFile);
            if (L.FieldIndex == 9)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.RowIndex == 126)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0009358f */
#define END_OF_LIST (L.DataLine[1] == '*' && L.DataLine[2] == '*' && L.DataLine[3] == '*')
/* FRAME 772 */
void LoadBuildingNames(void)
{
    struct {
        uint8_t Path[256], UnusedByte, Done, DataLine[256];
        TText DataFile;
        int NameIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(0x3582)), L.Path)); /* HausName.txt */
    ResetText(L.DataFile);
    L.NameIndex = 0;
    L.Done = 0;
    do {
        READ_LINE(L.DataFile, L.DataLine);
        if (END_OF_LIST)
            L.Done = 1;
        else if (L.NameIndex <= 126) {
            PStrStore(L.DataLine, BuildingShortNames[L.NameIndex], 255);
            L.NameIndex++;
        }
    } while (L.Done == 0);
    L.NameIndex = 0;
    L.Done = 0;
    do {
        READ_LINE(L.DataFile, L.DataLine);
        if (END_OF_LIST || L.NameIndex > 126)
            L.Done = 1;
        else {
            PStrStore(L.DataLine, BuildingLongNames[L.NameIndex], 255);
            L.NameIndex++;
        }
    } while (L.Done == 0);
    CloseText(L.DataFile);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000936b2 */
/* FRAME 770 */
void LoadBuildingCategoryNames(void)
{
    struct {
        uint8_t Path[256], DataLine[256];
        TText DataFile;
        int CategoryIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(0x36A6)), L.Path)); /* Auswahl.txt */
    ResetText(L.DataFile);
    READ_LINE(L.DataFile, L.DataLine);
    for (L.CategoryIndex = 0;; L.CategoryIndex++) {
        READ_LINE(L.DataFile, L.DataLine);
        PStrStore(L.DataLine, BuildingCategoryNames[L.CategoryIndex], 255);
        if (L.CategoryIndex == 7)
            break;
    }
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009375e */
/* FRAME 768 */
void LoadSabotageText(void)
{
    struct {
        uint8_t Path[256], DataLine[256];
        TText DataFile;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(0x3751)), L.Path)); /* Sabotext.txt */
    ResetText(L.DataFile);
    READ_LINE(L.DataFile, L.DataLine);
    READ_LINE(L.DataFile, L.DataLine);
    PStrStore(L.DataLine, SabotageHeadingPtr, 255);
    READ_LINE(L.DataFile, L.DataLine);
    READ_LINE(L.DataFile, L.DataLine);
    PStrStore(L.DataLine, SabotageCancelPtr, 255);
    READ_LINE(L.DataFile, L.DataLine);
    READ_LINE(L.DataFile, L.DataLine);
    PStrStore(L.DataLine, SabotageApplyPtr, 255);
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009387c */
/* FRAME 770 */
void LoadErrorMessages(void)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
        int MessageIndex;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x3871)), L.Temp)); /* Fehler.txt */
    ResetText(L.DataFile);
    for (L.MessageIndex = 1;; L.MessageIndex++) {
        if (Eof(L.DataFile) == 0) {
            READ_LINE(L.DataFile, L.DataLine);
            SysDelete(L.DataLine, 1, 3); /* the number */
            PStrStore(L.DataLine, (StatusMessagesPtr - 1)[L.MessageIndex], 255);
        } else
            Halt(0);
        if (L.MessageIndex == 31)
            break;
    }
    CloseText(L.DataFile);
}
#endif
