/* BAUMENU.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "ui/build_menu.h"

/* Obj->ControlBounds^[Obj->LayoutIndex, Control], LayoutIndex from 1 */
#define MENU_BOUND(Obj, Control) (((Obj)->ControlBounds - 1)[(Obj)->LayoutIndex][Control])

#ifdef __BORLANDC__ /* the control offset is formed first, in DX */
#define CONTROL_BOUNDS(Obj, Control)                                                                                   \
    (_DX = (int)(Control) << 3,                                                                                        \
     (TRect *)((uint8_t *)(Obj)->ControlBounds + ((uint16_t)(Obj)->LayoutIndex << 8) + _DX - 0x100))
#else
#define CONTROL_BOUNDS(Obj, Control) (&MENU_BOUND(Obj, Control))
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003015f */
/* FRAME 2 */
uint8_t HitTestBuildMenuControl(int X, int Y, int8_t ControlIndex, TBuildMenuState *Obj)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, CONTROL_BOUNDS(Obj, ControlIndex)->Left, CONTROL_BOUNDS(Obj, ControlIndex)->Top,
                               CONTROL_BOUNDS(Obj, ControlIndex)->Right, CONTROL_BOUNDS(Obj, ControlIndex)->Bottom);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030461 */
void TBaumenue__BaumenuebildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TBuildMenuState *Self)
{
    if (Self->PressedControl == 2 && (Shift & 8) != 0) { /* ssLeft */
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031374 */
/* FRAME 4 */
void RestoreBuildRotationButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.RotationButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Top,
           EXTENT(MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Right),
           EXTENT(MENU_BOUND(Obj, 10).Top, MENU_BOUND(Obj, 10).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031468 */
/* FRAME 4 */
void RestoreBuildMenuRect(int X0, int Y0, int X1, int Y1, TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    _AL = Obj->LayoutIndex;
    if (_AL == 1)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.FirstLayoutBackground));
    else if (_AL == 2)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SecondLayoutBackground));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, L.SourceDC, X0, Y0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031cff */
void RestoreBuildMenuCloseButton(void *Menu)
{
    RestoreBuildMenuControlBitmap(1, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d12 */
void ReleaseBuildRotationButton(void *Menu)
{
    RestoreBuildRotationButton(Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d23 */
void RestoreBuildMenuKeepToolButton(TBuildMenuState *Obj)
{
    RestoreBuildMenuControlBitmap(30, Obj);
    DrawBuildMenuButtonLabel(30, Obj->ControlCaptions + 0x900, Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d50 */
void RestoreBuildMenuCancelButton(TBuildMenuState *Obj)
{
    RestoreBuildMenuControlBitmap(28, Obj);
    DrawBuildMenuButtonLabel(28, Obj->ControlCaptions + 0x800, Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031e6d */
/* FRAME 4 */
void DrawPressedBuildRotationButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedRotationButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Top,
           EXTENT(MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Right),
           EXTENT(MENU_BOUND(Obj, 10).Top, MENU_BOUND(Obj, 10).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031f61 */
/* FRAME 4 */
void DrawPressedBuildMenuKeepToolButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 30).Left, MENU_BOUND(Obj, 30).Top,
           EXTENT(MENU_BOUND(Obj, 30).Left, MENU_BOUND(Obj, 30).Right),
           EXTENT(MENU_BOUND(Obj, 30).Top, MENU_BOUND(Obj, 30).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
    DrawBuildMenuButtonLabel(31, Obj->ControlCaptions + 0x900, Obj);
} /* ControlCaptions^[9] */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032069 */
/* FRAME 4 */
void DrawPressedBuildMenuCancelButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 28).Left, MENU_BOUND(Obj, 28).Top,
           EXTENT(MENU_BOUND(Obj, 28).Left, MENU_BOUND(Obj, 28).Right),
           EXTENT(MENU_BOUND(Obj, 28).Top, MENU_BOUND(Obj, 28).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
    DrawBuildMenuButtonLabel(29, Obj->ControlCaptions + 0x800, Obj);
} /* ControlCaptions^[8] */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032171 */
/* FRAME 4 */
void DrawPressedBuildScrollUpButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedScrollUp));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 4).Left, MENU_BOUND(Obj, 4).Top,
           EXTENT(MENU_BOUND(Obj, 4).Left, MENU_BOUND(Obj, 4).Right),
           EXTENT(MENU_BOUND(Obj, 4).Top, MENU_BOUND(Obj, 4).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032265 */
void RestoreBuildScrollUpButton(void *Menu)
{
    RestoreBuildMenuControlBitmap(4, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032278 */
/* FRAME 4 */
void DrawPressedBuildScrollDownButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedScrollDown));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 6).Left, MENU_BOUND(Obj, 6).Top,
           EXTENT(MENU_BOUND(Obj, 6).Left, MENU_BOUND(Obj, 6).Right),
           EXTENT(MENU_BOUND(Obj, 6).Top, MENU_BOUND(Obj, 6).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003236c */
void RestoreBuildScrollDownButton(void *Menu)
{
    RestoreBuildMenuControlBitmap(6, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003237f */
void SelectBuildChoiceAtListY(int ListY, TBuildMenuState *Obj)
{
    ListY = ListY / 15; /* ChoiceRowHeight */
    /* the choice arrays are Pascal array[9..20]: index from BuildMode 9 */
    ListY = (Obj->FirstVisibleChoice - 9)[Obj->BuildMode] + ListY;
    if (ListY >= 0 && (Obj->SelectableCount - 9)[Obj->BuildMode] - 1 >= ListY) {
        _DX = ListY;
        (Obj->SelectedChoice - 9)[Obj->BuildMode] = _DX;
        DrawBuildMenuChoiceList(Obj);
        DrawSelectedBuildingDetails(Obj);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000329f7 */
void RefreshSelectedBuildingPreview(TBuildMenuState *Menu)
{
    DrawSelectedBuildingDetails(Menu);
    TControl__Refresh(Menu->MenuImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032c71 */
void TBaumenue__CollapseBuildMenu(TBuildMenuState *Self)
{
    PlaySoundEffect(14);
    TControl__SetHeight(0, Self);
    Self->ActiveToolLayoutShown = 0;
    TControl__BringToFront(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033175 */
void TBaumenue__FormDestroy(void *Sender, TBuildMenuState *Self)
{
    TObject__Free(Self->MenuBitmaps.GrassBackground);
    TObject__Free(Self->MenuBitmaps.SandBackground);
    TObject__Free(Self->MenuBitmaps.FirstLayoutBackground);
    TObject__Free(Self->MenuBitmaps.SecondLayoutBackground);
    TObject__Free(Self->MenuBitmaps.PressedButton);
    TObject__Free(Self->MenuBitmaps.RotationButton);
    TObject__Free(Self->MenuBitmaps.PressedRotationButton);
    TObject__Free(Self->MenuBitmaps.PressedScrollUp);
    TObject__Free(Self->MenuBitmaps.PressedScrollDown);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033203 */
void ReleaseBuildMenuTables(TBuildMenuState *Obj)
{
    FreeMem(*(TObject *)&Obj->FirstVisibleChoice, 0x18);
    FreeMem(*(TObject *)&Obj->ChoiceCounts, 0xC);
    FreeMem(*(TObject *)&Obj->ChoiceVariants, 0x780);
    FreeMem(*(TObject *)&Obj->ControlCaptions, 0xA00);
    FreeMem(*(TObject *)&Obj->ModeCaptions, 0xC00);
    FreeMem(*(TObject *)&Obj->ControlBounds, 0x200);
    TForm__Hide(Obj);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000337de */
/* FRAME 2 */
void ResetMidiPlaylist(void)
{
    int TrackIndex;
    for (TrackIndex = 0;; TrackIndex++) {
        MusicTrackEnabledFlags[TrackIndex] = 1;
        if (TrackIndex == 6)
            break;
    }
    SelectedMusicTrack = 0;
    SavedMusicPosition = 12345;
    if (MusicEnabled != 0) { /* an empty statement in the original */
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033814 */
void CloseMidiPlayer(void)
{
    if (MusicEnabled != 0) {
        TMediaPlayer__Stop(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Eject(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033850 */
void StartMusicPlayback(void)
{
    uint8_t Temp[256];
    if (MusicEnabled == 0) {
        SavedMusicPosition = 12345;
        PStrLoad(Temp, MusicDirectory);
        PStrCat(Temp, TrackFileNames[SelectedMusicTrack]);
        PStrStore(Temp, (uint8_t *)BackgroundFormPtr->MusikMediaPlayer + 0x1CB, 0xFF); /* MusikMediaPlayer.FileName */
        TMediaPlayer__Open(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Play(BackgroundFormPtr->MusikMediaPlayer);
        MusicEnabled = 1;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000338c5 */
void StopMusicPlayback(void)
{
    if (MusicEnabled != 0) {
        TMediaPlayer__Stop(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
        MusicEnabled = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000338f6 */
void WriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x000338fd */
void ReadStateHook(void *StateFile)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033904 */
/* FRAME 2 */
void UpdateHoveredMainMenuItem(void)
{
    int8_t ItemIndex;
    MainMenuItemIndex = 23;
    for (ItemIndex = 0;; ItemIndex++) {
        if (ModeBarBounds[ItemIndex][0] <= PointerMouseX && ModeBarBounds[ItemIndex][1] >= PointerMouseX) {
            MainMenuItemIndex = ItemIndex;
            ItemIndex = 22;
        }
        if (ItemIndex == 22)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003394e */
/* FRAME 2 */
int8_t GetMainMenuItemUnderCursor(void)
{
    struct {
        int8_t ItemIndex;
        int8_t Result;
    } L; /* Delphi frame: ItemIndex [bp-2], Result [bp-1] */
    L.Result = 0x17;
    for (L.ItemIndex = 0;; L.ItemIndex++) { /* NoMainMenuItem */
        if (ModeBarBounds[L.ItemIndex][0] <= PointerMouseX && ModeBarBounds[L.ItemIndex][1] >= PointerMouseX) {
            L.Result = L.ItemIndex;
            L.ItemIndex = 22;
        }
        if (L.ItemIndex == 22)
            break;
    }
    return L.Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000339b3 */
void UpdateHoveredMapTile(void)
{
    ReadCursorMapCell(&HoveredTileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033d8d */
/* FRAME 4 */
void ReadCursorMapCell(void *OutputPoint)
{
    TPoint CursorPos;
    GetCursorPos(&CursorPos);
    ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033dad */
/* FRAME 4 */
void ReadCursorMapCellAbovePointer(void *OutputPoint)
{
    TPoint CursorPos;
    GetCursorPos(&CursorPos);
    CursorPos.Y = CursorPos.Y - 16;
    ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033dd6 */
void WriteCursorState(void *StateFile)
{
    BlockWrite(StateFile, &PointerMouseX, 2, 0);
    BlockWrite(StateFile, &PointerMouseY, 2, 0);
    BlockWrite(StateFile, &PointerPreviousMouseX, 2, 0);
    BlockWrite(StateFile, &PointerPreviousMouseY, 2, 0);
    BlockWrite(StateFile, &PointerShiftBits, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033e46 */
void ReadCursorState(void *StateFile)
{
    BlockRead(StateFile, &PointerMouseX, 2, 0);
    BlockRead(StateFile, &PointerMouseY, 2, 0);
    BlockRead(StateFile, &PointerPreviousMouseX, 2, 0);
    BlockRead(StateFile, &PointerPreviousMouseY, 2, 0);
    BlockRead(StateFile, &PointerShiftBits, 1, 0);
}
#endif
