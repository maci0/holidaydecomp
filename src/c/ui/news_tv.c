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
#include "ui/news_tv.h"

/* The data files hold numbers in columns of this width; NEXT_NUMBER reads the first one left in the line. */
#define NUMBER_WIDTH 5
#define NEXT_NUMBER StrToInt((SysCopy(L.Temp, L.DataLine, 1, NUMBER_WIDTH), L.Temp))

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
