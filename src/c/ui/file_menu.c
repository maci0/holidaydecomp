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
#include "ui/help.h"
#include "ui/news_tv.h"
#include "render/hd_view.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080180 */
void TFileList__Activate(void *Self)
{
    LoadSelectedFileMenuGame(FileMenuStateFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080192 */
uint8_t TFileList__HandlePointerEvent(uint16_t PointerX, uint16_t PointerY, uint8_t ShiftState, TObject Image,
                                      TBitmapList *Self)
{
    uint8_t Result;
    if (TBitmapList__HandlePointerEvent(PointerX, PointerY, ShiftState, Image, Self) != 0) {
        Result = 1;
        if (Self->SelectedIndex <= Self->ItemCount && Self->SelectedIndex >= 1)
            PStrStore(Self->Items[Self->SelectedIndex - 1], FileMenuStateFormPtr->FileNameInput.Text, 255);
        VMT_METHOD(TRestoreMethod, FileMenuStateFormPtr->FileNameInput.Control, VMT_RESTORE_BACKGROUND)
        (FileMenuStateFormPtr->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &FileMenuStateFormPtr->FileNameInput);
        VMT_METHOD(TDrawMethod, FileMenuStateFormPtr->FileNameInput.Control, VMT_DRAW)
        (FileMenuStateFormPtr->Dateimenuebild, &FileMenuStateFormPtr->FileNameInput);
    } else
        Result = 0;
    return Result;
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
        VMT_METHOD(TDrawMethod, L->Control, VMT_DRAW)(FileMenuForm->Dateimenuebild, L);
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
        VMT_METHOD(TDrawMethod, L->Control, VMT_DRAW)(FileMenuForm->Dateimenuebild, L);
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
uint8_t NEAR IsFileMenuRegionHit(int X, int Y, int8_t RegionIndex)
{
    return PointWithinBounds(X, Y, FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1],
                             FileMenuBounds[RegionIndex][2], FileMenuBounds[RegionIndex][3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080327 */
void RestoreFileMenuRegionBackground(int8_t RegionIndex, TDateimenue *Window)
{
    HDC SourceDC;
    HDC DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(FileMenuBackgroundBitmapPtr));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->Dateimenuebild)); /* Window^.Image */
    BitBlt(DestinationDC, FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1],
           FileMenuBounds[RegionIndex][2] - FileMenuBounds[RegionIndex][0] + 1,
           FileMenuBounds[RegionIndex][3] - FileMenuBounds[RegionIndex][1] + 1, SourceDC,
           FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1], SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000803e5 */
void DrawPressedFileMenuButtonCaption(int8_t Index, uint8_t *CaptionArg, TDateimenue *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(Window->Dateimenuebild, 9, FileMenuBounds[Index][0] + 3, FileMenuBounds[Index][1] + 2,
                   FileMenuBounds[Index][2] - FileMenuBounds[Index][0]
#ifdef HD
                       - 3
#endif
                   ,
                   1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080460 */
void DrawFileMenuButtonCaption(int8_t Index, uint8_t *CaptionArg, TDateimenue *Window)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(Window->Dateimenuebild, 9, FileMenuBounds[Index][0] + 2, FileMenuBounds[Index][1] + 1,
                   FileMenuBounds[Index][2] - FileMenuBounds[Index][0]
#ifdef HD
                       - 3
#endif
                   ,
                   1, 1, Caption);
}
#endif

/* The regions of the lower buttons' pictures, each before the region that takes the click. The English menu has one
   button more, which deletes a map. */
#ifdef ENGLISH
#define DELETE_BUTTON 13
#define NEW_GAME_BUTTON 15
#define QUIT_BUTTON 17
#define RESUME_BUTTON 19
#define RETURN_BUTTON 21
#else
#define NEW_GAME_BUTTON 13
#define QUIT_BUTTON 15
#define RESUME_BUTTON 17
#define RETURN_BUTTON 19
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000804d9 */
void RestoreFileMenuButton(int8_t RegionIndex, TDateimenue *Window)
{
    RestoreFileMenuRegionBackground(RegionIndex, Window);
    if (RegionIndex == 8)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[7], Window);
    else if (RegionIndex == 10)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[8], Window);
#ifdef ENGLISH
    else if (RegionIndex == DELETE_BUTTON)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[24], Window);
#endif
    else if (RegionIndex == NEW_GAME_BUTTON)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[9], Window);
    else if (RegionIndex == QUIT_BUTTON)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[10], Window);
    else if (RegionIndex == RETURN_BUTTON)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[3], Window);
    else if (RegionIndex == RESUME_BUTTON)
        DrawFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[4], Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000805a4 */
void DrawPressedFileMenuButton(int8_t RegionIndex, TDateimenue *Window)
{
    HDC SourceDC;
    HDC DestinationDC;
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->Dateimenuebild)); /* Window^.Image */
    switch (RegionIndex) {
        case 1:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
            break;
        case 8:
        case 10:
        case NEW_GAME_BUTTON:
        case QUIT_BUTTON:
        case RETURN_BUTTON:
        case RESUME_BUTTON:
#ifdef ENGLISH
        case DELETE_BUTTON:
#endif
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap3));
            break;
    }
    BitBlt(DestinationDC, FileMenuBounds[RegionIndex][0], FileMenuBounds[RegionIndex][1],
           FileMenuBounds[RegionIndex][2] - FileMenuBounds[RegionIndex][0] + 1,
           FileMenuBounds[RegionIndex][3] - FileMenuBounds[RegionIndex][1] + 1, SourceDC, 0, 0, SRCCOPY);
    if (RegionIndex == 8)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[7], Window);
    else if (RegionIndex == 10)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[8], Window);
#ifdef ENGLISH
    else if (RegionIndex == DELETE_BUTTON)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[24], Window);
#endif
    else if (RegionIndex == NEW_GAME_BUTTON)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[9], Window);
    else if (RegionIndex == QUIT_BUTTON)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[10], Window);
    else if (RegionIndex == RETURN_BUTTON)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[3], Window);
    else if (RegionIndex == RESUME_BUTTON)
        DrawPressedFileMenuButtonCaption(RegionIndex, CommonCaptionsPtr[4], Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008073c */
#define PRESS(Region, Button)                                                                                          \
    {                                                                                                                  \
        FileMenuPressedRegion = (Region);                                                                              \
        DrawPressedFileMenuButton((Button), Self);                                                                     \
        TControl__Refresh(Self->Dateimenuebild);                                                                       \
        PlaySoundEffect(8);                                                                                            \
    }
#define BUTTON_DOWN(Button)                                                                                            \
    VMT_METHOD(TPointerMethod, Self->Button.Control, VMT_MOUSE_DOWN)(X, Y, Self->Dateimenuebild, &Self->Button)
/* Delphi TDateimenue.DateimenuebildMouseDown; shortened like BildMouseMove */
void TDateimenue__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TDateimenue *Self)
{
    if (Button == 0) { /* mbLeft */
        if (IsFileMenuRegionHit(X, Y, 1))
            PRESS(1, 1)
        else if (IsFileMenuRegionHit(X, Y, RESUME_BUTTON + 1))
            PRESS(RESUME_BUTTON + 1, RESUME_BUTTON)
        else if (IsFileMenuRegionHit(X, Y, RETURN_BUTTON + 1))
            PRESS(RETURN_BUTTON + 1, RETURN_BUTTON)
        else if (IsFileMenuRegionHit(X, Y, QUIT_BUTTON + 1))
            PRESS(QUIT_BUTTON + 1, QUIT_BUTTON)
        else if (IsFileMenuRegionHit(X, Y, 9))
            PRESS(9, 8)
        else if (IsFileMenuRegionHit(X, Y, 11))
            PRESS(11, 10)
#ifdef ENGLISH
        else if (IsFileMenuRegionHit(X, Y, DELETE_BUTTON + 1))
            PRESS(DELETE_BUTTON + 1, DELETE_BUTTON)
#endif
        else if (IsFileMenuRegionHit(X, Y, NEW_GAME_BUTTON + 1))
            PRESS(NEW_GAME_BUTTON + 1, NEW_GAME_BUTTON)
        else if (IsFileMenuRegionHit(X, Y, 2)) {
            FileMenuPressedRegion = 2;
            GetCursorPos(&WindowDragOffset);
            WindowDragOffset.X = WindowDragOffset.X - FileMenuStateFormPtr->Form.Left;
            WindowDragOffset.Y = WindowDragOffset.Y - FileMenuStateFormPtr->Form.Top;
            TForm__SetClientHeight(COLLAPSED_HEIGHT, FileMenuStateFormPtr);
        }
    }
    if (VMT_METHOD(TListPointerMethod, Self->FileListState.Control,
                   VMT_POINTER_EVENT)(X, Y, Shift, Self->Dateimenuebild, &Self->FileListState) ||
        HandleTextInputPointer(X, Y, Self->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &Self->FileNameInput) ||
        BUTTON_DOWN(FileListDownButton) || BUTTON_DOWN(FileListUpButton))
        TControl__Refresh(Self->Dateimenuebild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000809ca */
/* Delphi TDateimenue.DateimenuebildMouseMove; shortened because Borland keeps 32 significant characters */
void TDateimenue__BildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TDateimenue *Self)
{
    if (FileMenuPressedRegion == 2 && (Shift & 8)) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft(
            MinInt32(DisplayWidth - Self->Form.Width, MaxInt32(0, WindowDragCursor.X - WindowDragOffset.X)), Self);
        TControl__SetTop(
            MinInt32(DisplayHeight - Self->Form.Height, MaxInt32(0, WindowDragCursor.Y - WindowDragOffset.Y)), Self);
    }
}
#endif

#define BUTTON_UP(Self, Button)                                                                                        \
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, VMT_MOUSE_UP)(X, Y, (Self)->Dateimenuebild, &(Self)->Button)
#define RELEASE(Button)                                                                                                \
    {                                                                                                                  \
        RestoreFileMenuButton((Button), Self);                                                                         \
        TControl__Refresh(Self->Dateimenuebild);                                                                       \
        PlaySoundEffect(10);                                                                                           \
    }

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080a4c */
/* Delphi TDateimenue.DateimenuebildMouseUp; shortened because Borland keeps 32 significant characters */
void TDateimenue__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TDateimenue *Self)
{
    if (Button == 0) { /* mbLeft */
        if (FileMenuPressedRegion == 1) {
            RELEASE(1)
            if (IsFileMenuRegionHit(X, Y, 1)) {
                TForm__Hide(FileMenuStateFormPtr);
                ResumeMainAnimationTimer();
            }
        } else if (FileMenuPressedRegion == RESUME_BUTTON + 1) {
            RELEASE(RESUME_BUTTON)
            if (IsFileMenuRegionHit(X, Y, RESUME_BUTTON + 1)) {
                TForm__Hide(FileMenuStateFormPtr);
                ResumeMainAnimationTimer();
            }
        } else if (FileMenuPressedRegion == RETURN_BUTTON + 1) {
            RELEASE(RETURN_BUTTON)
            if (IsFileMenuRegionHit(X, Y, RETURN_BUTTON + 1)) {
                TForm__Hide(FileMenuStateFormPtr);
                ResumeMainAnimationTimer();
            }
        } else if (FileMenuPressedRegion == QUIT_BUTTON + 1) {
            RELEASE(QUIT_BUTTON)
            if (IsFileMenuRegionHit(X, Y, QUIT_BUTTON + 1)) {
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
#ifdef ENGLISH
        } else if (FileMenuPressedRegion == DELETE_BUTTON + 1) {
            RELEASE(DELETE_BUTTON)
            if (IsFileMenuRegionHit(X, Y, DELETE_BUTTON + 1))
                DeleteSelectedMapFile(Self);
#endif
        } else if (FileMenuPressedRegion == NEW_GAME_BUTTON + 1) {
            RELEASE(NEW_GAME_BUTTON)
            if (IsFileMenuRegionHit(X, Y, NEW_GAME_BUTTON + 1))
                ReturnToStartMenu();
        } else if (FileMenuPressedRegion == 2)
            TForm__SetClientHeight(UI_PIXELS(FileEndMenuBounds[0][3] + 1), FileMenuStateFormPtr);
        FileMenuPressedRegion = 0;
    }
    if (BUTTON_UP(Self, FileListDownButton) || BUTTON_UP(Self, FileListUpButton))
        TControl__Refresh(Self->Dateimenuebild);
}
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080d0f */
#define IN_CHARS(C, First, Last) ((C) >= (First) && (C) <= (Last))
uint8_t NEAR IsValidSaveFileBaseName(uint8_t *BaseNameArg)
{
    uint8_t Result;
    uint8_t BaseName[256];
    int CharacterIndex, Last;
    StrParam(BaseName, BaseNameArg);
    Result = 1;
    if (BaseName[0] < 1)
        Result = 0;
    else if (BaseName[0] > 8)
        Result = 0;
    else if (!(IN_CHARS(BaseName[1], 'a', 'z') || IN_CHARS(BaseName[1], 'A', 'Z')))
        Result = 0;
    else {
        Last = BaseName[0];
        for (CharacterIndex = 2; CharacterIndex <= Last; CharacterIndex++) {
            if (!(IN_CHARS(BaseName[CharacterIndex], 'a', 'z') || IN_CHARS(BaseName[CharacterIndex], 'A', 'Z') ||
                  IN_CHARS(BaseName[CharacterIndex], '0', '9') || BaseName[CharacterIndex] == '_'))
                Result = 0;
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080e03 */
void ActivateFileMenuSave(TDateimenue *Window)
{
    uint8_t FileName[256];
    if (Window->FileNameInput.Focused != 0) {
        if (IsValidSaveFileBaseName(Window->FileNameInput.Text) != 0) {
            TScreen__SetCursor(CURSOR_HOURGLASS, Screen);
            SaveGameToFile((PStrLoad(FileName, MapDirectory), PStrCat(FileName, Window->FileNameInput.Text),
                            PStrCat(FileName, CODE_TEXT(".map")), FileName));
            FileMenuMapListCached = 0;
            VMT_METHOD(TRestoreMethod, Window->FileListState.Control, VMT_RESTORE_BACKGROUND)
            (Window->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &Window->FileListState);
            PopulateFileMenuMapList(Window);
            VMT_METHOD(TDrawMethod, Window->FileListState.Control, VMT_DRAW)
            (Window->Dateimenuebild, &Window->FileListState);
            TScreen__SetCursor(CURSOR_DEFAULT, Screen);
        } else
#ifdef ENGLISH
            switch (LocaleMode) {
                case 0:
                    MessageDlg(CODE_TEXT("Dateiname ung\374ltig"), MT_ERROR, MB_OK_SET, 0); /* invalid file name */
                    break;
                case 3:
                    MessageDlg(CODE_TEXT("Non valable nom de fichier"), MT_ERROR, MB_OK_SET, 0);
                    break;
                case 1:
                case 2:
                    MessageDlg(CODE_TEXT("Invalid Filename"), MT_ERROR, MB_OK_SET, 0);
                    break;
            }
#else
            MessageDlg(CODE_TEXT("Dateiname ung\374ltig"), MT_ERROR, MB_OK_SET, 0); /* invalid file name */
#endif
    } else {
        Window->FileNameInput.Focused = 1;
        VMT_METHOD(TRestoreMethod, Window->FileNameInput.Control, VMT_RESTORE_BACKGROUND)
        (Window->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &Window->FileNameInput);
        VMT_METHOD(TDrawMethod, Window->FileNameInput.Control, VMT_DRAW)
        (Window->Dateimenuebild, &Window->FileNameInput);
    }
    TControl__Refresh(Window->Dateimenuebild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080f27 */
void LoadSelectedFileMenuGame(TDateimenue *Window)
{
    uint8_t FileName[256];
    if (Window->FileListState.SelectedIndex <= Window->FileListState.ItemCount &&
        Window->FileListState.SelectedIndex >= 1) {
        TScreen__SetCursor(CURSOR_HOURGLASS, Screen);
        RestoreMainMapScrollbarBackgrounds();
        LoadSavedGame((PStrLoad(FileName, MapDirectory),
                       PStrCat(FileName, Window->FileListState.Items[Window->FileListState.SelectedIndex - 1]),
                       PStrCat(FileName, CODE_TEXT(".map")), FileName));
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
void NEAR ClearFileMenuMapCache(void)
{
    while (FileMenuMapNameHead != 0) {
        TMapFileNameNode *FollowingNode;
        FollowingNode = FileMenuMapNameHead->Next;
        FreeMem(FileMenuMapNameHead, sizeof(TMapFileNameNode));
        FileMenuMapNameHead = FollowingNode;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00080fff */
void NEAR PrependFileMenuMapName(uint8_t *FileNameArg)
{
    uint8_t FileName[256];
    TMapFileNameNode *Node;
    StrParam(FileName, FileNameArg);
    Node = GetMem(sizeof(TMapFileNameNode));
    Node->Next = FileMenuMapNameHead;
    PStrStore(FileName, Node->Text, 0xFF);
    FileMenuMapNameHead = Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0008106f */
/* STRING RESULT */
void NEAR GetFileMenuMapNameAt(uint8_t *Result, int Index)
{
    int NodeIndex;
    TMapFileNameNode *Node;
    NodeIndex = 0;
    Node = FileMenuMapNameHead;
    while (NodeIndex < Index && Node != 0) {
        NodeIndex++;
        Node = Node->Next;
    }
    if (Node != 0)
        PStrStore(Node->Text, Result, 255);
    else
        PStrStore(CODE_TEXT("Fehler!!"), Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000810e5 */
void NEAR ScanFileMenuMaps(void)
{
    TSearchRec Search;
    int FileCount;
    uint8_t Mask[256];
    ClearFileMenuMapCache();
    FileCount = 0;
    if (FindFirst((PStrLoad(Mask, MapDirectory), PStrCat(Mask, CODE_TEXT("*.map")), Mask), ANY_FILE, &Search) == 0) {
        /* *.map */
        SysDelete(Search.Name, Search.Name[0] - 3, 4);
        PrependFileMenuMapName(Search.Name);
        FileCount = 1;
        while (FindNext(&Search) == 0) {
            SysDelete(Search.Name, Search.Name[0] - 3, 4);
            PrependFileMenuMapName(Search.Name);
            FileCount++;
        }
    }
    FileMenuMapCount = FileCount;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081175 */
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
    for (RowIndex = 1; RowIndex <= LastRow; RowIndex++) {
        GetFileMenuMapNameAt(Name, RowIndex - 1);
        PStrStore(Name, With->Items[RowIndex - 1], 255);
    }
    With->ItemCount = FileMenuMapCount;
    With->FirstVisibleIndex = 1;
}
#endif

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x0008110c */
void DeleteSelectedMapFile(TDateimenue *Window)
{
    uint8_t Prompt[256], FileName[256];
    if (Window->FileListState.SelectedIndex <= Window->FileListState.ItemCount &&
        Window->FileListState.SelectedIndex >= 1) {
        switch (LocaleMode) {
            case 0:
                PStrStore(CODE_TEXT("Wirklich loeschen?"), Prompt, 255);
                break;
            case 3:
                PStrStore(CODE_TEXT("Vous \352tes s\373r?"), Prompt, 255);
                break;
            case 1:
            case 2:
                PStrStore(CODE_TEXT("Are you sure?"), Prompt, 255);
                break;
        }
        if (MessageDlg(Prompt, MT_CONFIRMATION, MB_OK_CANCEL_SET, 0) == MR_OK) {
            TScreen__SetCursor(CURSOR_HOURGLASS, Screen);
            DeleteFile((PStrLoad(FileName, MapDirectory),
                        PStrCat(FileName, Window->FileListState.Items[Window->FileListState.SelectedIndex - 1]),
                        PStrCat(FileName, CODE_TEXT(".map")), FileName));
            FileMenuMapListCached = 0;
            VMT_METHOD(TRestoreMethod, Window->FileListState.Control, VMT_RESTORE_BACKGROUND)
            (Window->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &Window->FileListState);
            PopulateFileMenuMapList(Window);
            VMT_METHOD(TDrawMethod, Window->FileListState.Control, VMT_DRAW)
            (Window->Dateimenuebild, &Window->FileListState);
            TScreen__SetCursor(CURSOR_DEFAULT, Screen);
            FileMenuForm->FileNameInput.Text[0] = 0;
            VMT_METHOD(TRestoreMethod, FileMenuForm->FileNameInput.Control, VMT_RESTORE_BACKGROUND)
            (FileMenuForm->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &FileMenuForm->FileNameInput);
            TControl__Refresh(Window->Dateimenuebild);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000811f2 */
void DrawFileMenuCaptions(TDateimenue *Window)
{
    DrawFileMenuButtonCaption(8, CommonCaptionsPtr[7], Window);
    DrawFileMenuButtonCaption(10, CommonCaptionsPtr[8], Window);
#ifdef ENGLISH
    DrawFileMenuButtonCaption(DELETE_BUTTON, CommonCaptionsPtr[24], Window);
#endif
    DrawFileMenuButtonCaption(NEW_GAME_BUTTON, CommonCaptionsPtr[9], Window);
    DrawFileMenuButtonCaption(QUIT_BUTTON, CommonCaptionsPtr[10], Window);
    DrawFileMenuButtonCaption(RETURN_BUTTON, CommonCaptionsPtr[3], Window);
    DrawFileMenuButtonCaption(RESUME_BUTTON, CommonCaptionsPtr[4], Window);
    DrawBitmapText(Window->Dateimenuebild, 1, FileMenuBounds[2][0], FileMenuBounds[2][1] + 1,
                   FileMenuBounds[2][2] - FileMenuBounds[2][0], 1, 1, CommonCaptionsPtr[6]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000812be */
#ifdef ENGLISH
#define FILE_MENU_DIRECTORY UpgradeDirectoryPath
#else
#define FILE_MENU_DIRECTORY BitmapDirectory
#endif
#define FILE_MENU_WIDTH (FileEndMenuBounds[0][2] + 1)
#define FILE_MENU_HEIGHT (FileEndMenuBounds[0][3] + 1)
#define ENABLE(Item) VMT_METHOD(TDrawMethod, Self->Item.Control, VMT_ENABLE)(Self->Dateimenuebild, &Self->Item)
#define NO_CAPTION CODE_TEXT("")
void TDateimenue__FormShow(TObject Sender, TDateimenue *Self)
{
    HDC SourceDC, DestinationDC;
    uint8_t Path[256];
    PauseMainAnimationTimer();
    CollapseControlHeight(ContextHintFormPointer);
    SaveAndDisableOtherWindows(2);
    TForm__SetClientWidth(FILE_MENU_WIDTH, FileMenuForm);
    TForm__SetClientHeight(FILE_MENU_HEIGHT, FileMenuForm);
    TControl__SetTop(0, Self->Dateimenuebild);
    TControl__SetLeft(0, Self->Dateimenuebild);
    TControl__SetWidth(FILE_MENU_WIDTH, Self->Dateimenuebild);
    TControl__SetHeight(FILE_MENU_HEIGHT, Self->Dateimenuebild);
    FileMenuBackgroundBitmapPtr = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(Path, FILE_MENU_DIRECTORY);
#ifdef ENGLISH
    PStrCat(Path, CODE_TEXT("datwin1d.BMP"));
#else
    PStrCat(Path, CODE_TEXT("datwin1c.BMP"));
#endif
    TGraphic__LoadFromFile(Path, FileMenuBackgroundBitmapPtr);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(FileMenuBackgroundBitmapPtr));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Self->Dateimenuebild));
    BitBlt(DestinationDC, 0, 0, TControl__GetClientWidth(FileMenuForm), TControl__GetClientHeight(FileMenuForm),
           SourceDC, 0, 0, SRCCOPY);
    FIT_PANEL(Self, Self->Dateimenuebild)
    CENTER_PANEL(Self)
    DrawFileMenuCaptions(Self);
    TBitmapList__Initialize(&SharedButtonBitmaps[4], 9, 10, 15, 97, 46, 96, 108, VMT_OFFSET(TNativeFileList_VMT),
                            &Self->FileListState);
    TBitmapButton__Initialize(&SharedButtonBitmaps[5], &SharedButtonBitmaps[6], NO_CAPTION, 9, 130, 159, 28, 17,
                              VMT_OFFSET(TNativeFileListDownButton_VMT), &Self->FileListDownButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[7], &SharedButtonBitmaps[8], NO_CAPTION, 9, 130, 25, 28, 17,
                              VMT_OFFSET(TNativeFileListUpButton_VMT), &Self->FileListUpButton);
    TTextInput__Initialize(8, NO_CAPTION, 9, 11, 8, 90, 79, 19, VMT_OFFSET(TNativeFileNameInput_VMT),
                           &Self->FileNameInput);
    ENABLE(FileNameInput);
    FileMenuMapListCached = 0;
    PopulateFileMenuMapList(Self);
    ENABLE(FileListState);
    ENABLE(FileListUpButton);
    ENABLE(FileListDownButton);
    DeactivateModeButton(0);
    TControl__Refresh(Self->Dateimenuebild);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00081572 */
#define DRAW_CONTROL(Item) VMT_METHOD(TDrawMethod, (Item)->Control, VMT_DRAW)
void TDateimenue__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TDateimenue *Self)
{
    TBitmapList *With;
    if (HandleTextInputKeyDown(*Key, Shift, Self->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &Self->FileNameInput))
        TControl__Refresh(Self->Dateimenuebild);
    else {
        if (Shift == 0 || Shift == SHIFT_KEY) {
            switch (*Key) {
                case VK_ESCAPE:
                case VK_SPACE:
                    TForm__Hide(Self);
                    ResumeMainAnimationTimer();
                    break;
                case VK_RETURN:
                    Self->FileNameInput.Focused = 1;
                    VMT_METHOD(TRestoreMethod, Self->FileNameInput.Control, VMT_RESTORE_BACKGROUND)
                    (Self->Dateimenuebild, &FileMenuBackgroundBitmapPtr, &Self->FileNameInput);
                    DRAW_CONTROL (&Self->FileNameInput)(Self->Dateimenuebild, &Self->FileNameInput);
                    break;
                case 'L':
                    LoadSelectedFileMenuGame(Self);
                    break;
                case 'S':
                    ActivateFileMenuSave(Self);
                    break;
                case 'Q':
                    TForm__Hide(Self);
                    TForm__Show(EndFormPtr);
                    break;
#ifdef ENGLISH
                case 'D':
                    DeleteSelectedMapFile(Self);
                    break;
#endif
                case 'N':
                    ReturnToStartMenu();
                    break;
                case VK_UP:
                    With = &FileMenuForm->FileListState;
                    if (With->SelectedIndex > 1) {
                        With->SelectedIndex--;
                        if (With->SelectedIndex < With->FirstVisibleIndex)
                            With->FirstVisibleIndex--;
                        DRAW_CONTROL(With)(FileMenuForm->Dateimenuebild, With);
                    }
                    break;
                case VK_DOWN:
                    With = &FileMenuForm->FileListState;
                    if (With->SelectedIndex < With->ItemCount) {
                        With->SelectedIndex++;
                        if (With->FirstVisibleIndex + With->VisibleCapacity <= With->SelectedIndex)
                            With->FirstVisibleIndex++;
                        DRAW_CONTROL(With)(FileMenuForm->Dateimenuebild, With);
                    }
                    break;
            }
        } else if (Shift == ALT_KEY && *Key == VK_F4) {
            *Key = 255;
            TForm__Hide(Self);
            ResumeMainAnimationTimer();
        }
    }
    TControl__Refresh(Self->Dateimenuebild);
}
#endif
