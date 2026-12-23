/* DATMENU.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "render/bitmap_controls.h"
#include "ui/file_menu.h"
#include "ui/news_tv.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080180 */
void TFileList__Activate(void *Self)
{
    LoadSelectedFileMenuGame(FileMenuStateFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080244 */
void TFileListUpButton__Activate(void *Self)
{
    TBitmapList *L;
    L = &FileMenuForm->FileListState;
    if (TBitmapList__CanScrollBackward(L)) {
        L->FirstVisibleIndex--;
        VMT_METHOD(TDrawMethod, L->Control, 0x14)(*(TObject *)&FileMenuForm->Dateimenuebild, L);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080286 */
void TFileListDownButton__Activate(void *Self)
{
    TBitmapList *L;
    L = &FileMenuForm->FileListState;
    if (TBitmapList__CanScrollForward(L)) {
        L->FirstVisibleIndex++;
        VMT_METHOD(TDrawMethod, L->Control, 0x14)(*(TObject *)&FileMenuForm->Dateimenuebild, L);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000802c8 */
void TFileNameInput__Activate(void *Self)
{
    ActivateFileMenuSave(FileMenuStateFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000802da */
/* FRAME 2 */
uint8_t NEAR IsFileMenuRegionHit(int X, int Y, int8_t RegionIndex)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1],
                               FileMenuBounds[RegionIndex][2], FileMenuBounds[RegionIndex][3]);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080327 */
/* FRAME 4 */
void RestoreFileMenuRegionBackground(int8_t RegionIndex, TDateimenue *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(FileMenuBackgroundBitmapPtr));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->Dateimenuebild)); /* Window^.Image */
    BitBlt(L.DestinationDC, FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1],
           EXTENT(FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][2]),
           EXTENT(FileMenuBounds[RegionIndex][1], FileMenuBounds[RegionIndex][3]), L.SourceDC,
           FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1], 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000803e5 */
void DrawPressedFileMenuButtonCaption(int8_t Index, uint8_t *CaptionArg, TDateimenue *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(*(TObject *)&Window->Dateimenuebild, 9, FileMenuBounds[Index][0] + 3, FileMenuBounds[Index][1] + 2,
                   FileMenuBounds[Index][2] - FileMenuBounds[Index][0], 1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080460 */
void DrawFileMenuButtonCaption(int8_t Index, uint8_t *CaptionArg, TDateimenue *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(*(TObject *)&Window->Dateimenuebild, 9, FileMenuBounds[Index][0] + 2, FileMenuBounds[Index][1] + 1,
                   FileMenuBounds[Index][2] - FileMenuBounds[Index][0], 1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000804d9 */
void RestoreFileMenuButton(int8_t RegionIndex, TDateimenue *Window)
{
    RestoreFileMenuRegionBackground(RegionIndex, Window);
    if (RegionIndex == 8) /* German case order; the English build keeps its Pascal */
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[7], Window);
    else if (RegionIndex == 10)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[8], Window);
    else if (RegionIndex == 13)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[9], Window);
    else if (RegionIndex == 15)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[10], Window);
    else if (RegionIndex == 19)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[3], Window);
    else if (RegionIndex == 17)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[4], Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000805a4 */
/* FRAME 4 */
void DrawPressedFileMenuButton(int8_t RegionIndex, TDateimenue *Window)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->Dateimenuebild)); /* Window^.Image */
    _AL = RegionIndex; /* German case order; the English build keeps its Pascal */
    if (_AL == 1)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
    else if (_AL == 8 || _AL == 10 || _AL == 13 || _AL == 15 || _AL == 19 || _AL == 17)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap3));
    BitBlt(L.DestinationDC, FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1],
           EXTENT(FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][2]),
           EXTENT(FileMenuBounds[RegionIndex][1], FileMenuBounds[RegionIndex][3]), L.SourceDC, 0, 0, 0x00CC0020L);
    if (RegionIndex == 8)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[7], Window);
    else if (RegionIndex == 10)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[8], Window);
    else if (RegionIndex == 13)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[9], Window);
    else if (RegionIndex == 15)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[10], Window);
    else if (RegionIndex == 19)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[3], Window);
    else if (RegionIndex == 17)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[4], Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000809ca */
/* Delphi TDateimenue.DateimenuebildMouseMove; shortened because Borland keeps 32 significant characters */
void TDateimenue__BildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TDateimenue *Self)
{
    if (FileMenuPressedRegion == 2 && (Shift & 8)) { /* ssLeft */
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

#define BUTTON_UP(Self, Button)                                                                                        \
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, 0x20)(X, Y, *(TObject *)&(Self)->Dateimenuebild, &(Self)->Button)
#define RELEASE(Button)                                                                                                \
    {                                                                                                                  \
        RestoreFileMenuButton((Button), Self);                                                                         \
        TControl__Refresh(Self->Dateimenuebild);                                                                       \
        PlaySoundEffect(10);                                                                                           \
    }

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080a4c */
/* ARM CALLS */
/* Delphi TDateimenue.DateimenuebildMouseUp; shortened because Borland keeps 32 significant characters */
#pragma option -O-  /* -O cross-jumps the arm tails */
void TDateimenue__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TDateimenue *Self)
{
    if (Button == 0) { /* mbLeft; German region order, the English build keeps its Pascal */
        if (FileMenuPressedRegion == 1) {
            RELEASE(1)
            if (IsFileMenuRegionHit(X, Y, 1)) {
                TForm__Hide(FileMenuStateFormPtr);
                ResumeMainAnimationTimer();
            }
        } else if (FileMenuPressedRegion == 18) {
            RELEASE(17)
            if (IsFileMenuRegionHit(X, Y, 18)) {
                TForm__Hide(FileMenuStateFormPtr);
                ResumeMainAnimationTimer();
            }
        } else if (FileMenuPressedRegion == 20) {
            RELEASE(19)
            if (IsFileMenuRegionHit(X, Y, 20)) {
                TForm__Hide(FileMenuStateFormPtr);
                ResumeMainAnimationTimer();
            }
        } else if (FileMenuPressedRegion == 16) {
            RELEASE(15)
            if (IsFileMenuRegionHit(X, Y, 16)) {
                TForm__Hide(FileMenuStateFormPtr);
                TForm__Show(EndFormPtr);
            }
        } else if (FileMenuPressedRegion == 9) {
            RELEASE(8)
            if (IsFileMenuRegionHit(X, Y, 9))
                LoadSelectedFileMenuGame(Self);
            FileMenuNameEntryAction = 0;
        } else if (FileMenuPressedRegion == 11) {
            RELEASE(10)
            if (IsFileMenuRegionHit(X, Y, 11))
                ActivateFileMenuSave(Self);
            FileMenuNameEntryAction = 1;
        } else if (FileMenuPressedRegion == 14) {
            RELEASE(13)
            if (IsFileMenuRegionHit(X, Y, 14))
                ReturnToStartMenu();
        } else if (FileMenuPressedRegion == 2)
            TForm__SetClientHeight(FileEndMenuBounds[0][3] + 1, FileMenuStateFormPtr);
        FileMenuPressedRegion = 0;
    }
    if (BUTTON_UP(Self, FileListDownButton) || BUTTON_UP(Self, FileListUpButton))
        TControl__Refresh(Self->Dateimenuebild);
}
#pragma option -O
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080cd3 */
void TDateimenue__EditierfensterKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self)
{
    if (*Key == 13) {
        if (FileMenuNameEntryAction == 1)
            ActivateFileMenuSave(Self);
        else if (FileMenuNameEntryAction == 0)
            LoadSelectedFileMenuGame(Self);
        *Key = 255;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00080d0f */
#define IN_CHARS(C, First, Last) ((C) >= (First) && (C) <= (Last))
/* FRAME 262 */
uint8_t NEAR IsValidSaveFileBaseName(uint8_t *BaseNameArg)
{
    struct {
        int Last, CharacterIndex;
        uint8_t BaseName[257];
        uint8_t Result;
    } L; /* the first field is the lowest */
    StrParam(L.BaseName, BaseNameArg);
    L.Result = 1;
    if (L.BaseName[0] < 1)
        L.Result = 0;
    else if (L.BaseName[0] > 8)
        L.Result = 0;
    else if (!(IN_CHARS(L.BaseName[1], 'a', 'z') || IN_CHARS(L.BaseName[1], 'A', 'Z')))
        L.Result = 0;
    else {
        L.Last = L.BaseName[0];
        L.CharacterIndex = 2;
        if (L.CharacterIndex <= L.Last) {
            for (;; L.CharacterIndex++) {
                if (!(IN_CHARS(L.BaseName[L.CharacterIndex], 'a', 'z') ||
                      IN_CHARS(L.BaseName[L.CharacterIndex], 'A', 'Z') ||
                      IN_CHARS(L.BaseName[L.CharacterIndex], '0', '9') || L.BaseName[L.CharacterIndex] == '_'))
                    L.Result = 0;
                if (L.CharacterIndex == L.Last)
                    break;
            }
        }
    }
    return L.Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080f27 */
/* FRAME 256 */
void LoadSelectedFileMenuGame(TDateimenue *Window)
{
    uint8_t FileName[256];
    if (Window->FileListState.SelectedIndex <= Window->FileListState.ItemCount &&
        Window->FileListState.SelectedIndex >= 1) {
        TScreen__SetCursor(CURSOR_HOURGLASS, Screen);
        RestoreMainMapScrollbarBackgrounds();
        LoadSavedGame(
            (PStrLoad(FileName, MapDirectory),
             PStrCat(FileName, ((TCaption *)Window->FileListState.Items - 1)[Window->FileListState.SelectedIndex]),
             PStrCat(FileName, CODE_LITERAL(0xF22)), FileName)); /* .map */
        TScreen__SetCursor(CURSOR_DEFAULT, Screen);
        RefreshGameWindowState();
        TControl__BringToFront(Window);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080fb0 */
void NEAR ClearFileMenuListHead(void)
{
    FileMenuMapNameHead = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080fbd */
/* FRAME 4 */
void NEAR ClearFileMenuMapCache(void)
{
    for (;;) {
        TObject FollowingNode;
        if (FileMenuMapNameHead == 0)
            break;
        FollowingNode = *(TObject *)&FileMenuMapNameHead->Next;
        FreeMem(*(TObject NEAR *)&FileMenuMapNameHead, sizeof(TMapFileNameNode));
        *(TObject NEAR *)&FileMenuMapNameHead = FollowingNode;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080fff */
void NEAR PrependFileMenuMapName(uint8_t *FileNameArg)
{
    struct {
        TMapFileNameNode *Node;
        uint8_t FileName[256];
    } L; /* Delphi's frame: FileName at [bp-0x100], Node at [bp-0x104] */
    StrParam(L.FileName, FileNameArg);
    L.Node = GetMem(sizeof(TMapFileNameNode));
    L.Node->Next = FileMenuMapNameHead;
    PStrStore(L.FileName, L.Node->Text, 0xFF);
    FileMenuMapNameHead = L.Node;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0008106f */
/* FRAME 6 */
/* STRING RESULT */
void NEAR GetFileMenuMapNameAt(uint8_t *Result, int Index)
{
    int NodeIndex;
    TMapFileNameNode *Node;
    NodeIndex = 0;
    Node = FileMenuMapNameHead;
    for (;;) {
        if (NodeIndex >= Index || Node == 0)
            break;
        NodeIndex++;
        Node = Node->Next;
    }
    if (Node != 0)
        PStrStore(Node->Text, Result, 255);
    else
        PStrStore(CODE_LITERAL(0x1066), Result, 255); /* Fehler!! */
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000810e5 */
/* FRAME 302 */
void NEAR ScanFileMenuMaps(void)
{
    struct {
        uint8_t Mask[256];
        int FileCount;
        TSearchRec Search;
    } L;
    ClearFileMenuMapCache();
    L.FileCount = 0;
    if (FindFirst((PStrLoad(L.Mask, MapDirectory), PStrCat(L.Mask, CODE_LITERAL(0x10DF)), L.Mask), ANY_FILE,
                  &L.Search) == 0) {
        /* *.map */
        SysDelete(L.Search.Name, L.Search.Name[0] - 3, 4);
        PrependFileMenuMapName(L.Search.Name);
        L.FileCount = 1;
        for (;;) {
            if (FindNext(&L.Search) != 0)
                break;
            SysDelete(L.Search.Name, L.Search.Name[0] - 3, 4);
            PrependFileMenuMapName(L.Search.Name);
            L.FileCount++;
        }
    }
    FileMenuMapCount = L.FileCount;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00081175 */
/* FRAME 264 */
void PopulateFileMenuMapList(TDateimenue *Window)
{
    int RowIndex;
    TBitmapList *With; /* with Window->FileListState */
    int LastRow;
    uint8_t Name[256];
    if (FileMenuMapListCached == 0) {
        ScanFileMenuMaps();
        FileMenuMapListCached = 1;
    }
    With = &Window->FileListState;
    LastRow = FileMenuMapCount;
    RowIndex = 1;
    if (RowIndex <= LastRow) {
        for (;; RowIndex++) {
            GetFileMenuMapNameAt(Name, RowIndex - 1);
            PStrStore(Name, ((uint8_t (*)[256])With->Items - 1)[RowIndex], 255);
            if (RowIndex == LastRow)
                break;
        }
    }
    With->ItemCount = FileMenuMapCount;
    With->FirstVisibleIndex = 1;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000811f2 */
void DrawFileMenuCaptions(TDateimenue *Window)
{
    DrawFileMenuButtonCaption(8, CommonCaptionsPtr[7],
                              Window); /* German captions; the English build keeps its Pascal */
    DrawFileMenuButtonCaption(10, CommonCaptionsPtr[8], Window);
    DrawFileMenuButtonCaption(13, CommonCaptionsPtr[9], Window);
    DrawFileMenuButtonCaption(15, CommonCaptionsPtr[10], Window);
    DrawFileMenuButtonCaption(19, CommonCaptionsPtr[3], Window);
    DrawFileMenuButtonCaption(17, CommonCaptionsPtr[4], Window);
    DrawBitmapText(*(TObject *)&Window->Dateimenuebild, 1, FileMenuBounds[2][0], FileMenuBounds[2][1] + 1,
                   FileMenuBounds[2][2] - FileMenuBounds[2][0], 1, 1, CommonCaptionsPtr[6]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081525 */
void TDateimenue__FormHide(void *Sender, TDateimenue *Self)
{
    _AX = 0;
    TBitmapList__Destroy(_AX, &Self->FileListState);
    TObject__Free(FileMenuBackgroundBitmapPtr);
    RestoreWindowEnabledStates();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008154d */
void ResetFileMenuState(void)
{
    FileMenuPressedRegion = 0;
    FileMenuNameEntryAction = 2;
    FileMenuMapListCount = 0;
    ClearFileMenuListHead();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081564 */
void FileMenuReadStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x0008156b */
void FileMenuWriteStateHook(void *StateFile)
{
}
#endif
