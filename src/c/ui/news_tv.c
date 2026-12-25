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
#include "render/hd_view.h"

/* The data files hold numbers in columns of this width; NEXT_NUMBER reads the first one left in the line. */
#define NUMBER_WIDTH 5
#define NEXT_NUMBER StrToInt((SysCopy(Temp, DataLine, 1, NUMBER_WIDTH), Temp))

/* the message texts, one table per wording */
#define NEWS_TEMPLATES(Variant) ((uint8_t (*)[256])NewsTemplateTablePtrs[Variant])

#ifdef SPLICE
/* ADDRESS: MAIN 0x000901bd */
void NEAR PlayMonitorVideo(uint8_t *FileNameArg)
{
    uint8_t FileName[256];
    uint8_t SavedTimerEnabled, SavedMainEnabled;
#ifdef HD
    TRect VideoDestination;
#endif
    uint8_t Temp[256];
    StrParam(FileName, FileNameArg);
    if (MonitorFormPtr->Form.Visible != 0) {
        DeactivateWaveMixer();
        SavedTimerEnabled = TIMER_ENABLED(MainScreenFormPtr->AnimationsTimer);
        TTimer__SetEnabled(0, MainScreenFormPtr->AnimationsTimer);
        SavedMainEnabled = MainScreenFormPtr->Form.Enabled;
        TControl__SetEnabled(1, MainScreenFormPtr);
        TWinControl__SetFocus(MainScreenFormPtr);
        TControl__SetEnabled(SavedMainEnabled, MainScreenFormPtr);
        TApplication__ProcessMessages(Application);
        *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 1; /* Playback.Phase */
        TControl__SetHeight(0, MonitorFormPtr->Panel1);
        TControl__Show(MonitorFormPtr->Panel1);
        TWinControl__SetFocus(InfoBoxFormPtr);
        TControl__SetLeft(UI_PIXELS(9), MonitorFormPtr->Panel1);
        TControl__SetTop(UI_PIXELS(25), MonitorFormPtr->Panel1);
        TControl__SetWidth(UI_PIXELS(332), MonitorFormPtr->Panel1);
        NewsVideoPlaying = 1;
        PStrStore((PStrLoad(Temp, MovieDirectory), PStrCat(Temp, FileName), Temp),
                  MEDIA_FILE_NAME(MonitorFormPtr->MediaPlayer1), 255);
        TMediaPlayer__Open(MonitorFormPtr->MediaPlayer1);
#ifdef HD
        SetRect(&VideoDestination, 0, 0, ((TControlFields *)MonitorFormPtr->Panel1)->Width, 256 * UIScale);
        TMediaPlayer__SetDisplayRect(&VideoDestination, MonitorFormPtr->MediaPlayer1);
#endif
        TMediaPlayer__Play(MonitorFormPtr->MediaPlayer1);
        TApplication__ProcessMessages(Application);
        TControl__SetHeight(UI_PIXELS(256), MonitorFormPtr->Panel1);
        TTimer__SetEnabled(SavedTimerEnabled, MainScreenFormPtr->AnimationsTimer);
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
#define TEMPLATE_CHAR NEWS_TEMPLATES(TEMPLATE_CODE % 3)[TEMPLATE_CODE / 3][CharIndex]
#define APPEND(Text) PStrStore((PStrLoad(Temp, Message), PStrCat(Temp, Text), Temp), Message, 255)
#define APPEND_RESULT(Text) PStrStore((PStrLoad(Joined, Message), PStrCat(Joined, Text), Joined), Message, 255)
#define SPACE CODE_LITERAL(0x03C3)
/* STRING RESULT */
void NEAR FormatNewsMessage(uint8_t *Result, uint16_t NewsIndex)
{
    uint8_t Message[256];
    int CharIndex;
    uint8_t PadE[2], UnusedLast, PadA[3];
    uint16_t UnusedSecond;
    uint8_t Pad6[2];
    uint16_t UnusedFirst;
    uint8_t Pad0[4], Temp[256], Joined[256];
    (void)PadE;
    (void)UnusedLast;
    (void)PadA;
    (void)UnusedSecond;
    (void)Pad6;
    (void)UnusedFirst;
    (void)Pad0;
    CharIndex = 1;
    UnusedLast = 0;
    Message[0] = 0;
    UnusedSecond = 0;
    UnusedFirst = 0;
    do {
        switch (TEMPLATE_CHAR) {
            case '&':
                /* a hotelier's name */
                CharIndex++;
                switch (TEMPLATE_CHAR) {
                    case '1':
                        APPEND(TileOwnerDisplayNames[NewsQueuePtr[NewsIndex].FirstNameIndex]);
                        CharIndex++;
                        break;
                    case '2':
                        APPEND(TileOwnerDisplayNames[NewsQueuePtr[NewsIndex].SecondNameIndex]);
                        CharIndex++;
                        break;
                }
                APPEND(SPACE);
                break;
            case '}':
                /* an amount */
                CharIndex++;
                switch (TEMPLATE_CHAR) {
                    case '1':
                        APPEND_RESULT((FormatScaledInteger(Temp, NewsQueuePtr[NewsIndex].FirstAmount), Temp));
                        CharIndex++;
                        break;
                    case '2':
                        APPEND_RESULT((FormatScaledInteger(Temp, NewsQueuePtr[NewsIndex].SecondAmount), Temp));
                        CharIndex++;
                        break;
                }
                APPEND(SPACE);
                break;
            case '$':
                /* the currency */
                CharIndex++;
                APPEND(CurrencyTextPtr);
                APPEND(SPACE);
                break;
            default:
                APPEND_RESULT((SysCharStr(Temp, TEMPLATE_CHAR), Temp));
                break;
        }
        CharIndex++;
    } while (TEMPLATE_CHAR != '*');
    PStrStore(Message, Result, 255);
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
void NEAR DrawNewsEntry(uint16_t NewsIndex)
{
    uint8_t Temp[256];
    NewsQueueEmptyFlag = 0;
    NewsBackDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsWindowBackgroundBitmap));
    NewsTitleDestDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvimage));
    BitBlt(NewsTitleDestDC, 0, 0, 352, 319, NewsBackDC, 0, 0, SRCCOPY);
    NewsEntryPhoto = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    TGraphic__LoadFromFile(
        (PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, NewsMediaNames[NEWS_ENTRY.Kind].Image), Temp), NewsEntryPhoto);
    NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsEntryPhoto));
    NewsTitleDestDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvimage));
    BitBlt(NewsTitleDestDC, 54, 72, 125, 125, NewsTitleSourceDC, 0, 0, SRCCOPY);
    TObject__Free(NewsEntryPhoto);
    if (NewsCenterOnEvent == 1) {
        NewsButtonStripCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(NewsButtonStripBitmap));
        BitBlt(NewsTitleDestDC, MonitorControlBounds[1][0], MonitorControlBounds[1][1], 32, 32,
               NewsButtonStripCanvasHandle, 0, 0, SRCCOPY);
    }
    DrawBitmapText(MonitorFormPtr->tvimage, 9, 192, 38, 135, 0, 1, NEWS_ENTRY.DateText);
    DrawBitmapText(MonitorFormPtr->tvimage, 10, 24, 214, 305, 0, 1, (FormatNewsMessage(Temp, NewsIndex), Temp));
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
        PStrStore((PStrLoad(Temp, SpeechDirectoryPaths[SELECTED_NEWS.TemplateCode % 3]),                               \
                   PStrCat(Temp, NewsMediaNames[SELECTED_NEWS.Kind].Sound), Temp),                                     \
                  MEDIA_FILE_NAME(MonitorFormPtr->MediaPlayer2), 255);                                                 \
        TMediaPlayer__Open(MonitorFormPtr->MediaPlayer2);                                                              \
        NewsSpeechOpen = 1;                                                                                            \
    } else                                                                                                             \
        NewsSpeechOpen = 0
#define START_NEWS_PLAYBACK()                                                                                          \
    PlaySoundEffect(36);                                                                                               \
    NewsPlaybackStartTick = GetTickCount()
void QueueNewsMessage(uint16_t MessageKind, uint16_t FirstNameIndex, uint16_t SecondNameIndex, int32_t FirstAmount,
                      int32_t SecondAmount, int32_t EventPoint, uint8_t CenterOnEvent)
{
    int Unused, ShiftIndex, SlotIndex;
    uint8_t Temp[256];
    (void)Unused;
    NewsQueueEmptyFlag = 0;
    for (SlotIndex = 0; SlotIndex <= NEWS_SLOTS - 1; SlotIndex++) {
        if (NewsQueuePtr[SlotIndex].Stamp == -1 || SlotIndex == NEWS_SLOTS - 1) {
            SelectedNewsIndex = SlotIndex;
            LatestNewsSlotIndex = SlotIndex;
            if (SlotIndex == NEWS_SLOTS - 1) { /* full: the oldest message goes */
                for (ShiftIndex = 0; ShiftIndex <= NEWS_SLOTS - 2; ShiftIndex++) {
                    NewsQueuePtr[ShiftIndex].Stamp = NewsQueuePtr[ShiftIndex + 1].Stamp;
                    NewsQueuePtr[ShiftIndex].FirstNameIndex = NewsQueuePtr[ShiftIndex + 1].FirstNameIndex;
                    NewsQueuePtr[ShiftIndex].SecondNameIndex = NewsQueuePtr[ShiftIndex + 1].SecondNameIndex;
                    NewsQueuePtr[ShiftIndex].FirstAmount = NewsQueuePtr[ShiftIndex + 1].FirstAmount;
                    NewsQueuePtr[ShiftIndex].SecondAmount = NewsQueuePtr[ShiftIndex + 1].SecondAmount;
                    NewsQueuePtr[ShiftIndex].TemplateCode = NewsQueuePtr[ShiftIndex + 1].TemplateCode;
                    NewsQueuePtr[ShiftIndex].Kind = NewsQueuePtr[ShiftIndex + 1].Kind;
                    PStrStore(NewsQueuePtr[ShiftIndex + 1].DateText, NewsQueuePtr[ShiftIndex].DateText, 255);
                    EVENT_POINT(NewsQueuePtr[ShiftIndex]) = EVENT_POINT(NewsQueuePtr[ShiftIndex + 1]);
                    PREVIOUS_VIEWPORT(NewsQueuePtr[ShiftIndex]) = PREVIOUS_VIEWPORT(NewsQueuePtr[ShiftIndex + 1]);
                }
            }
            SlotIndex = NEWS_SLOTS - 1;
        }
    }
    NewsCenterOnEvent = CenterOnEvent;
    SELECTED_NEWS.Stamp = EventClock;
    SELECTED_NEWS.FirstNameIndex = FirstNameIndex;
    SELECTED_NEWS.SecondNameIndex = SecondNameIndex;
    SELECTED_NEWS.FirstAmount = FirstAmount;
    SELECTED_NEWS.SecondAmount = SecondAmount;
    SELECTED_NEWS.TemplateCode = (int)(MessageKind * 3) + (uint32_t)Random(3);
    SELECTED_NEWS.Kind = MessageKind;
    PStrStore((FormatCalendarDate(Temp, GameCalendar), Temp), SELECTED_NEWS.DateText, 255);
    PREVIOUS_VIEWPORT(SELECTED_NEWS) = PackedViewportOrigin;
    EVENT_POINT(SELECTED_NEWS) = EventPoint;
    switch (NewsCategoryByMessageKind[MessageKind]) {
        case 0:
            if (NewsCategoryFlags01[0] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            break;
        case 1:
            if (NewsCategoryFlags01[1] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            break;
        case 2:
            if (NewsCategoryFlags23[0] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            break;
        case 3:
            if (NewsCategoryFlags23[1] != 0) {
                CENTER_MAP_ON_EVENT();
                SHOW_SELECTED_NEWS();
                START_NEWS_PLAYBACK();
            }
            break;
        case 4:
            SHOW_SELECTED_NEWS();
            START_NEWS_PLAYBACK();
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000912e9 */
void ShowNewsEntry(uint16_t NewsIndex)
{
    TPoint Base, FootprintTile;
    int StructureKind, OffsetX, OffsetY, LastOffsetX, LastOffsetY;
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
            NormalizeMapPoint(POINT_BITS(NewsQueuePtr[NewsIndex].EventX), &Base);
            StructureKind = ReadBoundedStructureTileKind(Base.X, Base.Y);
            LastOffsetX = Footprints[StructureKind].Width - 1;
            for (OffsetX = 0; OffsetX <= LastOffsetX; OffsetX++) {
                LastOffsetY = Footprints[StructureKind].Height - 1;
                for (OffsetY = 0; OffsetY <= LastOffsetY; OffsetY++) {
                    FootprintTile.X = Base.X + OffsetX;
                    FootprintTile.Y = Base.Y + OffsetY;
                    SpawnActorAtPosition(POINT_BITS(FootprintTile), 70);
                }
            }
            TControl__SetLeft(0, MonitorFormPtr);
        }
        TForm__SetClientWidth(UI_PIXELS(352), MonitorFormPtr);
        TForm__SetClientHeight(UI_PIXELS(335), MonitorFormPtr);
        TControl__SetTop(16, MonitorFormPtr->tvimage);
        TControl__SetLeft(0, MonitorFormPtr->tvimage);
        TControl__SetWidth(352, MonitorFormPtr->tvleiimage);
        TControl__SetHeight(16, MonitorFormPtr->tvleiimage);
        TControl__SetTop(0, MonitorFormPtr->tvleiimage);
        TControl__SetLeft(0, MonitorFormPtr->tvleiimage);
        TControl__SetWidth(352, MonitorFormPtr->tvimage);
        TControl__SetHeight(319, MonitorFormPtr->tvimage);
        FIT_CHILD(MonitorFormPtr->tvleiimage)
        FIT_CHILD(MonitorFormPtr->tvimage)
        DrawNewsEntry(NewsIndex);
        NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsTitleBackgroundBitmap));
        NewsTitleDestDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvleiimage));
        BitBlt(NewsTitleDestDC, 0, 0, 352, 16, NewsTitleSourceDC, 0, 0, SRCCOPY);
        DrawBitmapText(MonitorFormPtr->tvleiimage, 10, 0, 0, MonitorControlBounds[6][2] - MonitorControlBounds[6][0], 0,
                       1, NewsTitleTextPtr);
        NewsButtonStripCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(NewsButtonStripBitmap));
        HideInfoBox(InfoBoxFormPtr);
        TControl__SetEnabled(1, MonitorFormPtr);
        TForm__Show(MonitorFormPtr);
#ifdef HD
        RaiseGamePanel(MonitorFormPtr, MainScreenFormPtr);
#endif
        PlaySoundEffect(13);
        NewsPlaybackStartTick = GetTickCount();
    } else
        DeactivateModeButton(3);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091599 */
uint8_t NEAR IsMonitorControlHit(int X, int Y, int8_t RegionIndex)
{
    return PointWithinBounds(X, Y, MonitorControlBounds[RegionIndex][0], MonitorControlBounds[RegionIndex][1],
                             MonitorControlBounds[RegionIndex][2], MonitorControlBounds[RegionIndex][3]);
}
#endif

#define PRESS_STRIP(Region, SourceX)                                                                                   \
    {                                                                                                                  \
        NewsPressedRegion = (Region);                                                                                  \
        BitBlt(NewsTitleDestDC, MonitorControlBounds[Region][0], MonitorControlBounds[Region][1], 32, 32,              \
               NewsButtonStripCanvasHandle, (SourceX), 0, SRCCOPY);                                                    \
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
    NewsTitleDestDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvimage)); /* Handles.Dest */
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
void HandleMonitorImageMouseUp(int X, int Y)
{
    if (IsMonitorControlHit(X, Y, 2) && NewsMonitorInputReady == 0 && NewsPressedRegion == 2) {
        if (SelectedNewsIndex > 0)
            SelectedNewsIndex--;
        else
            SelectedNewsIndex = 0;
        *(int32_t NEAR *)(NewsPlaybackStateBytes + 2) = 3; /* Playback.Phase */
        DrawNewsEntry(SelectedNewsIndex);
        PlaySoundEffect(10);
    }
    if (IsMonitorControlHit(X, Y, 3) && NewsMonitorInputReady == 0 && NewsPressedRegion == 3) {
        if (SelectedNewsIndex < LatestNewsSlotIndex)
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
        NewsTitleDestDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvleiimage));
        BitBlt(NewsTitleDestDC, 0, 0, 16, 16, NewsTitleSourceDC, 0, 0, SRCCOPY);
        TControl__Refresh(MonitorFormPtr->tvleiimage);
    }
    if (IsMonitorControlHit(X, Y, 6) && NewsMonitorInputReady == 1) {
        NewsPressedRegion = 6;
        GetCursorPos(&WindowDragOffset);
        WindowDragOffset.X = WindowDragOffset.X - MonitorFormPtr->Form.Left; /* - TV.Left */
        WindowDragOffset.Y = WindowDragOffset.Y - MonitorFormPtr->Form.Top;  /* - TV.Top */
        TForm__SetClientHeight(COLLAPSED_HEIGHT, MonitorFormPtr);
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
        TForm__SetClientHeight(UI_PIXELS(335), MonitorFormPtr);
    if (NewsMonitorCloseRequested == 1)
        CloseNewsMonitor();
    NewsTitleSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsTitleBackgroundBitmap));
    NewsTitleDestDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvleiimage));
    BitBlt(NewsTitleDestDC, 0, 0, 352, 16, NewsTitleSourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(MonitorFormPtr->tvleiimage, 10, 0, 0, MonitorControlBounds[6][2] - MonitorControlBounds[6][0], 0, 1,
                   NewsTitleTextPtr);
    TControl__Refresh(MonitorFormPtr->tvleiimage);
    if (NewsMonitorCloseRequested == 0)
        DrawNewsEntry(SelectedNewsIndex);
    NewsMonitorInputReady = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091b3e */
#define SELECTED_MEDIA NewsMediaNames[NewsQueuePtr[SelectedNewsIndex].Kind]
#define NO_FILE CODE_LITERAL(0x1B39) /* 'kein' */
#define SPEECH_DELAY 3000            /* milliseconds */
#define SILENT_NEWS_TIME 6000
#define PLAYBACK_ENDED(Player) (TMediaPlayer__GetLength(Player) == TMediaPlayer__GetPosition(Player))
#define DRAW_MOUTH(SourceX) BitBlt(NewsBackDC, 242, 117, 40, 16, NewsSpriteDC, SourceX, 0, SRCCOPY)
#define DRAW_EYES(SourceX) BitBlt(NewsBackDC, 243, 91, 40, 20, NewsSpriteDC, SourceX, 16, SRCCOPY)
#define DRAW_SILENT_SPEAKER()                                                                                          \
    {                                                                                                                  \
        DRAW_MOUTH(0);                                                                                                 \
        DRAW_EYES(0);                                                                                                  \
        TControl__Refresh(MonitorFormPtr->tvimage);                                                                    \
    }
#ifdef HD
#define FILM_ENDED (NewsVideoPlaying == 1 && AVIPlaybackFinished(MonitorFormPtr->MediaPlayer1))
#else
#define FILM_ENDED (PLAYBACK_ENDED(MonitorFormPtr->MediaPlayer1) && NewsVideoPlaying == 1)
#endif
/* The news film, if there is one, then the end of the message. */
#define PLAY_FILM_OR_CLOSE()                                                                                           \
    if (PStrDiffer(SELECTED_MEDIA.Video, NO_FILE)) {                                                                   \
        if (NewsPlaybackPhase == 0)                                                                                    \
            PlayMonitorVideo(SELECTED_MEDIA.Video);                                                                    \
        if (NewsPlaybackPhase != 2 && NewsPlaybackPhase != 3 && NewsVideoPlaying == 1)                                 \
            if (FILM_ENDED) {                                                                                          \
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
        NewsBackDC = TCanvas__GetHandle(IMAGE_CANVAS(MonitorFormPtr->tvimage));
        NewsSpriteDC = TCanvas__GetHandle(TBitmap__GetCanvas(NewsAnimationBitmap));
        if (NewsSpeechOpen == 1) {
            if (NewsSpeechStartStateBytes[0] != 0) {
                if (PLAYBACK_ENDED(MonitorFormPtr->MediaPlayer2) == 0) {
                    DRAW_MOUTH(Random(5) * 40);
                    DRAW_EYES(0);
                    if (Random(20) == 1)
                        DRAW_EYES((Random(3) + 1) * 40);
                    TControl__Refresh(MonitorFormPtr->tvimage);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00091ffd */
#define NEWS_KINDS 90
#define NEWS_TEMPLATE_BYTES 0x5A00 /* 90 strings */
#define NEWS_MEDIA_ROWS ((TNewsMediaName *)NewsMediaNamesPtr)
#define OPEN_DATA(File, Name)                                                                                          \
    AssignText(File, (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, Name), Temp));                                  \
    ResetText(File)
#define LOAD_MEDIA_NAMES(Name, Field)                                                                                  \
    OPEN_DATA(DataFile, Name);                                                                                         \
    for (EntryIndex = 0; EntryIndex <= NEWS_KINDS - 1; EntryIndex++) {                                                 \
        READ_LINE(DataFile, Line);                                                                                     \
        PStrStore(Line, NewsMediaNames[EntryIndex].Field, 12);                                                         \
    }                                                                                                                  \
    CloseText(DataFile)
#define LOAD_NEWS_BITMAP(Bitmap, Name)                                                                                 \
    Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);                                                               \
    TGraphic__LoadFromFile((PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, Name), Temp), Bitmap)
void LoadNewsMonitorResources(void)
{
    uint8_t Unused[128];
    uint16_t EntryIndex, TemplateIndex;
    uint8_t Line[256];
    uint8_t DataFile[256];
    uint8_t Temp[256];
    (void)Unused;
    for (EntryIndex = 0; EntryIndex <= 2; EntryIndex++) {
        NewsTemplateTablePtrs[EntryIndex] = GetMem(NEWS_TEMPLATE_BYTES);
    }
    NewsTitleTextPtr = GetMem(31);
    AssignText(DataFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_LITERAL(0x1F91)), Temp)); /* nachrich.txt */
    ResetText(DataFile);
    READ_LINE(DataFile, Line);
    PStrStore(Line, NewsTitleTextPtr, 30);
    for (EntryIndex = 0; EntryIndex <= NEWS_KINDS - 1; EntryIndex++) {
        for (TemplateIndex = 0; TemplateIndex <= 2; TemplateIndex++) {
            READ_LINE(DataFile, Line);
            PStrStore(Line, NEWS_TEMPLATES(TemplateIndex)[EntryIndex], 255);
        }
    }
    CloseText(DataFile);
    NewsMediaNames = GetMem(NEWS_KINDS * sizeof(TNewsMediaName));
    NewsQueuePtr = GetMem(26 * sizeof(TNewsQueueEntry));
    LOAD_MEDIA_NAMES(CODE_LITERAL(0x1F9E), Image); /* filename.dat */
    LOAD_MEDIA_NAMES(CODE_LITERAL(0x1FAB), Video); /* filmname.dat */
    LOAD_MEDIA_NAMES(CODE_LITERAL(0x1FB8), Sound); /* sounname.dat */
    for (EntryIndex = 0; EntryIndex <= 25; EntryIndex++) {
        NewsQueuePtr[EntryIndex].Stamp = -1;
        NewsQueuePtr[EntryIndex].FirstNameIndex = 0;
        NewsQueuePtr[EntryIndex].SecondNameIndex = 0;
        NewsQueuePtr[EntryIndex].FirstAmount = 0;
        NewsQueuePtr[EntryIndex].SecondAmount = 0;
        NewsQueuePtr[EntryIndex].TemplateCode = 0;
        NewsQueuePtr[EntryIndex].Kind = 0;
        PStrStore(CODE_LITERAL(0x1FC5), NewsQueuePtr[EntryIndex].DateText, 255);
    }
    NewsWindowTop = (DisplayHeight - 334) / 2;
    NewsWindowLeft = (DisplayWidth - 352) / 2;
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
void FreeNewsMonitorResources(void)
{
    uint16_t TemplateIndex;
    for (TemplateIndex = 0; TemplateIndex <= 2; TemplateIndex++) {
        FreeMem(NewsTemplateTablePtrs[TemplateIndex], 0x5A00);
    }
    FreeMem(NewsMediaNamesPtr, 0xDB6);
    FreeMem(NewsQueuePtr, 26 * sizeof(TNewsQueueEntry));
    FreeMem(NewsTitleTextPtr, 0x1F);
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
        switch (*Key) {
            case VK_ESCAPE:
            case VK_SPACE:
                StopNewsPlayback(ENCLOSING_FRAME);
                CloseNewsMonitor();
                break;
            case VK_LEFT:
                StopNewsPlayback(ENCLOSING_FRAME);
                if (SelectedNewsIndex > 0)
                    SelectedNewsIndex--;
                else
                    SelectedNewsIndex = 0;
                SHOW_SELECTED_ENTRY();
                break;
            case VK_RIGHT:
                StopNewsPlayback(ENCLOSING_FRAME);
                if (SelectedNewsIndex < LatestNewsSlotIndex)
                    SelectedNewsIndex++;
                else
                    SelectedNewsIndex = LatestNewsSlotIndex;
                SHOW_SELECTED_ENTRY();
                break;
            case VK_RETURN:
                StopNewsPlayback(ENCLOSING_FRAME);
                if (NewsCenterOnEvent == 1) {
                    NewsCenterOnEvent = 0;
                    CENTER_MAP(PreviousViewportX, PreviousViewportY);
                } else {
                    NewsCenterOnEvent = 1;
                    CENTER_MAP(EventX, EventY);
                }
                break;
        }
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            CloseNewsMonitor();
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009288f */
void TFernseher__tvleiimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TFernseher *Self)
{
    Self->TitleDragging = 0;
    if (X >= 16 && X <= Self->Form.Width && Y >= 0 && Y < 16) {
        Self->TitleDragging = 1;
        GetCursorPos(&Self->TitleDragAnchor);
        Self->TitleDragAnchor.X = Self->TitleDragAnchor.X - Self->Form.Left;
        Self->TitleDragAnchor.Y = Self->TitleDragAnchor.Y - Self->Form.Top;
        if (Self->TitleCollapsed == 0) {
            Self->TitleExpandedHeight = Self->Form.Height;
            TControl__SetHeight(COLLAPSED_HEIGHT, Self);
        }
        Self->TitleCollapsed = (Shift & 0x40) != 0;
    } /* ssDouble */
    else
        HandleMonitorTitleMouseDown(X, Y);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092922 */
void TFernseher__tvleiimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TFernseher *Self)
{
    if (Self->TitleDragging != 0) {
        if (Self->TitleCollapsed == 0)
            TControl__SetHeight(Self->TitleExpandedHeight, Self);
    } else
        HandleMonitorTitleMouseUp(X, Y);
}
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
        TControl__SetLeft(
            MinInt32(DisplayWidth - Self->Form.Width, MaxInt32(0, Self->TitleDragCursor.X - Self->TitleDragAnchor.X)),
            Self);
        TControl__SetTop(
            MinInt32(DisplayHeight - Self->Form.Height, MaxInt32(0, Self->TitleDragCursor.Y - Self->TitleDragAnchor.Y)),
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
void LoadSavedGame(uint8_t *FileNameArg)
{
    uint8_t FileName[256];
    TFile StateFile;
    uint8_t Header[256];
    StrParam(FileName, FileNameArg);
    AssignFile(StateFile, FileName);
    ResetFile(StateFile, 1);
    BlockRead(StateFile, Header, 6, 0);
    ReadCoreGameState(StateFile);
    ReadRegionState(StateFile);
    ReadEconomyAndWindowStates(StateFile);
    ReadAccountingStateFromFile(StateFile);
    ReadAnimationState(StateFile);
    ReadAuctionState(StateFile);
    ReadBuildMenuState(StateFile, BuildMenuFormPtr);
    SabotageReadStateHook(StateFile);
    ReadModeButtonStates(StateFile);
    ReadBuildState(StateFile);
    ReadRenderState(StateFile);
    FileMenuReadStateHook(StateFile);
    ReadTimedEventsState(StateFile);
    ReadFinanceWindowState(StateFile, FinanceMenuFormPtr);
    ReadGameCalendar(StateFile);
    ReadCursorState(StateFile);
    BuildMenuReadStateHook(StateFile);
    ReadNewsMonitorState(StateFile);
    BackgroundReadStateHook(StateFile);
    ReadMainWindowState(StateFile, MainScreenFormPtr);
    SoundReadStateHook(StateFile);
    ReadFinanceAndStatisticsState(StateFile);
    ReadConstructionDragState(StateFile);
    EndMenuReadStateHook(StateFile);
    ReadOverviewWindowState(StateFile, OverviewMapFormPtr);
    ReadSabotageAndBuildingEventState(StateFile);
    CloseFile(StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092bae */
void SaveGameToFile(uint8_t *FileNameArg)
{
    uint8_t FileName[256];
    TFile StateFile;
    StrParam(FileName, FileNameArg);
    AssignFile(StateFile, FileName);
    RewriteFile(StateFile, 1);
    BlockWrite(StateFile, GameSaveVersionBytes, 6, 0);
    WriteCoreGameState(StateFile);
    WriteRegionState(StateFile);
    WriteEconomyAndWindowStates(StateFile);
    WriteAccountingStateToFile(StateFile);
    WriteAnimationState(StateFile);
    WriteAuctionState(StateFile);
    WriteBuildMenuState(StateFile, BuildMenuFormPtr);
    SabotageWriteStateHook(StateFile);
    WriteModeButtonStates(StateFile);
    WriteBuildState(StateFile);
    WriteRenderState(StateFile);
    FileMenuWriteStateHook(StateFile);
    CloseFile(StateFile);
    ResetFile(StateFile, 1);
    SeekFile(StateFile, FileSize(StateFile));
    WriteTimedEventsState(StateFile);
    WriteFinanceWindowState(StateFile, FinanceMenuFormPtr);
    WriteGameCalendar(StateFile);
    WriteCursorState(StateFile);
    BuildMenuWriteStateHook(StateFile);
    WriteNewsMonitorState(StateFile);
    BackgroundWriteStateHook(StateFile);
    WriteMainWindowState(StateFile, MainScreenFormPtr);
    SoundWriteStateHook(StateFile);
    WriteFinanceAndStatisticsState(StateFile);
    WriteConstructionDragState(StateFile);
    EndMenuWriteStateHook(StateFile);
    WriteOverviewWindowState(StateFile, OverviewMapFormPtr);
    WriteSabotageAndBuildingEventState(StateFile);
    CloseFile(StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092d72 */
void SaveTerrainMapToFile(uint8_t *FileNameArg)
{
    uint8_t FileName[256];
    TFile StateFile;
    StrParam(FileName, FileNameArg);
    AssignFile(StateFile, FileName);
    RewriteFile(StateFile, 1);
    BlockWrite(StateFile, TerrainMapHeader, 256, 0);
    WriteTerrainSnapshot(StateFile);
    BlockWrite(StateFile, TerrainMapTrailer, 256, 0);
    CloseFile(StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092dff */
void LoadBuildingPositions(void)
{
    int RowIndex;
    int8_t FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x2DF3)), Temp)); /* Hauspos.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 672; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        for (FieldIndex = 0; FieldIndex <= 11; FieldIndex++) {
            BuildingPositionRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092ed8 */
void LoadBuildingNumbers(void)
{
    int RowIndex;
    int8_t FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x2ECD)), Temp)); /* HausNr.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 126; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        else
            Halt(0);
        for (FieldIndex = 0; FieldIndex <= 7; FieldIndex++) {
            FootprintRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00092fbd */
void LoadGroundPositions(void)
{
    int RowIndex;
    int FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x2FB0)), Temp)); /* grounpos.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 140; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        for (FieldIndex = 0; FieldIndex <= 5; FieldIndex++) {
            GroundPositionRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093098 */
void LoadGroundNumbers(void)
{
    int RowIndex;
    int8_t FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x308B)), Temp)); /* groundNr.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 94; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        for (FieldIndex = 0; FieldIndex <= 1; FieldIndex++) {
            GroundNumberRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093172 */
void LoadGraphicPositions(void)
{
    int RowIndex;
    int FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x3167)), Temp)); /* gfxpos.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 132; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        else
            Halt(0);
        for (FieldIndex = 0; FieldIndex <= 5; FieldIndex++) {
            GraphicPositionRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093256 */
void LoadRoadPositions(void)
{
    int RowIndex;
    int FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x3249)), Temp)); /* straspos.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 44; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        else
            Halt(0);
        for (FieldIndex = 0; FieldIndex <= 5; FieldIndex++) {
            RoadPositionRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00093339 */
void LoadRiverPositions(void)
{
    int RowIndex;
    int FieldIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x332C)), Temp)); /* Flusspos.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 39; RowIndex++) {
        if (Eof(DataFile) == 0)
            READ_LINE(DataFile, DataLine);
        else
            Halt(0);
        for (FieldIndex = 0; FieldIndex <= 5; FieldIndex++) {
            RiverPositionRows[RowIndex][FieldIndex] = NEXT_NUMBER;
            SysDelete(DataLine, 1, NUMBER_WIDTH);
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009341c */
#ifdef ENGLISH
#define PRICE_DIRECTORY UpgradeDirectoryPath
#else
#define PRICE_DIRECTORY GameDataDirectory
#endif
void LoadBuildingPrices(void)
{
    int RowIndex;
    int8_t FieldIndex;
    TText DataFile;
    uint8_t Unused[256], Path[256];
    (void)Unused;
    AssignText(DataFile,
               (PStrLoad(Path, PRICE_DIRECTORY), PStrCat(Path, CODE_LITERAL(0x340F)), Path)); /* Hausprei.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 126; RowIndex++) {
        for (FieldIndex = 0; FieldIndex <= 2; FieldIndex++) {
            BuildingPriceRows[RowIndex][FieldIndex] = ReadInteger(DataFile);
            ReadEnd(DataFile);
        }
        BuildingPrices[RowIndex].InitialRevenueRate = BuildingPrices[RowIndex].RevenueRate;
        ReadLnEnd(DataFile);
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000934ee */
void LoadBuildingData(void)
{
    int RowIndex;
    int8_t FieldIndex;
    TText DataFile;
    uint8_t Unused[256], Path[256];
    (void)Unused;
    AssignText(DataFile,
               (PStrLoad(Path, GameDataDirectory), PStrCat(Path, CODE_LITERAL(0x34E1)), Path)); /* Hausdata.dat */
    ResetText(DataFile);
    for (RowIndex = 0; RowIndex <= 126; RowIndex++) {
        for (FieldIndex = 0; FieldIndex <= 9; FieldIndex++) {
            BuildingAttributeRows[RowIndex][FieldIndex] = ReadInteger(DataFile);
            ReadEnd(DataFile);
        }
        ReadLnEnd(DataFile);
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009358f */
#define END_OF_LIST (DataLine[1] == '*' && DataLine[2] == '*' && DataLine[3] == '*')
void LoadBuildingNames(void)
{
    int NameIndex;
    TText DataFile;
    uint8_t DataLine[256], Done, Path[256];
    AssignText(DataFile, (PStrLoad(Path, TextDirectory), PStrCat(Path, CODE_LITERAL(0x3582)), Path)); /* HausName.txt */
    ResetText(DataFile);
    NameIndex = 0;
    Done = 0;
    do {
        READ_LINE(DataFile, DataLine);
        if (END_OF_LIST)
            Done = 1;
        else if (NameIndex <= 126) {
            PStrStore(DataLine, BuildingShortNames[NameIndex], 255);
            NameIndex++;
        }
    } while (Done == 0);
    NameIndex = 0;
    Done = 0;
    do {
        READ_LINE(DataFile, DataLine);
        if (END_OF_LIST || NameIndex > 126)
            Done = 1;
        else {
            PStrStore(DataLine, BuildingLongNames[NameIndex], 255);
            NameIndex++;
        }
    } while (Done == 0);
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000936b2 */
void LoadBuildingCategoryNames(void)
{
    int CategoryIndex;
    TText DataFile;
    uint8_t DataLine[256], Path[256];
    AssignText(DataFile, (PStrLoad(Path, TextDirectory), PStrCat(Path, CODE_LITERAL(0x36A6)), Path)); /* Auswahl.txt */
    ResetText(DataFile);
    READ_LINE(DataFile, DataLine);
    for (CategoryIndex = 0; CategoryIndex <= 7; CategoryIndex++) {
        READ_LINE(DataFile, DataLine);
        PStrStore(DataLine, BuildingCategoryNames[CategoryIndex], 255);
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009375e */
void LoadSabotageText(void)
{
    TText DataFile;
    uint8_t DataLine[256], Path[256];
    AssignText(DataFile, (PStrLoad(Path, TextDirectory), PStrCat(Path, CODE_LITERAL(0x3751)), Path)); /* Sabotext.txt */
    ResetText(DataFile);
    READ_LINE(DataFile, DataLine);
    READ_LINE(DataFile, DataLine);
    PStrStore(DataLine, SabotageHeadingPtr, 255);
    READ_LINE(DataFile, DataLine);
    READ_LINE(DataFile, DataLine);
    PStrStore(DataLine, SabotageCancelPtr, 255);
    READ_LINE(DataFile, DataLine);
    READ_LINE(DataFile, DataLine);
    PStrStore(DataLine, SabotageApplyPtr, 255);
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0009387c */
void LoadErrorMessages(void)
{
    int MessageIndex;
    TText DataFile;
    uint8_t DataLine[256], Temp[256];
    AssignText(DataFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_LITERAL(0x3871)), Temp)); /* Fehler.txt */
    ResetText(DataFile);
    for (MessageIndex = 1; MessageIndex <= 31; MessageIndex++) {
        if (Eof(DataFile) == 0) {
            READ_LINE(DataFile, DataLine);
            SysDelete(DataLine, 1, 3); /* the number */
            PStrStore(DataLine, StatusMessagesPtr[MessageIndex - 1], 255);
        } else
            Halt(0);
    }
    CloseText(DataFile);
}
#endif
