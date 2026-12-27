/* LADEN.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "render/bitmap_controls.h"
#include "ui/background.h"
#include "ui/map_loader.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073682 */
void TLoaderMapList__Activate(void *Self)
{
    if (HasValidListSelection(Self))
        QueueSelectedMapLoad(LoadGameFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000736a2 */
uint8_t TLoaderMapList__HandlePointerEvent(uint16_t PointerX, uint16_t PointerY, uint8_t ShiftState, TObject Image,
                                           void *Self)
{
    if (TBitmapList__HandlePointerEvent(PointerX, PointerY, ShiftState, Image, Self))
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000736d5 */
#define LADEN_BILD(Self) (Self->Bild) /* TLadenForm.Bild */
void TLoaderUpButton__Activate(TBitmapButton *Self)
{
    TBitmapList *MapList; /* with TLadenForm(LoadGameFormPtr).MapList */
    MapList = &LoadGameFormPtr->MapList;
    if (TBitmapList__CanScrollBackward(MapList) != 0) {
        MapList->FirstVisibleIndex--;
        VMT_METHOD(TDrawMethod, MapList->Control, VMT_DRAW)(LADEN_BILD(LoadGameFormPtr), MapList); /* Draw */
    }
    if (TBitmapList__CanScrollBackward(MapList) == 0) {
        VMT_METHOD(TRestoreMethod, Self->Control, VMT_DISABLE)(LADEN_BILD(LoadGameFormPtr),
                                                               &LoadGameFormPtr->BackgroundBitmap,
                                                               Self); /* Disable(Bild, BackgroundBitmap) */
    }
    if (TBitmapList__CanScrollForward(MapList) != 0) {
        VMT_METHOD(TDrawMethod, LoadGameFormPtr->DownButton.Control,
                   0xC)(LADEN_BILD(LoadGameFormPtr), &LoadGameFormPtr->DownButton); /* Enable(Bild) */
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073776 */
void TLoaderDownButton__Activate(TBitmapButton *Self)
{
    TBitmapList *MapList; /* with TLadenForm(LoadGameFormPtr).MapList */
    MapList = &LoadGameFormPtr->MapList;
    if (TBitmapList__CanScrollForward(MapList) != 0) {
        MapList->FirstVisibleIndex++;
        VMT_METHOD(TDrawMethod, MapList->Control, VMT_DRAW)(LADEN_BILD(LoadGameFormPtr), MapList); /* Draw */
    }
    if (TBitmapList__CanScrollForward(MapList) == 0) {
        VMT_METHOD(TRestoreMethod, Self->Control, VMT_DISABLE)(LADEN_BILD(LoadGameFormPtr),
                                                               &LoadGameFormPtr->BackgroundBitmap,
                                                               Self); /* Disable(Bild, BackgroundBitmap) */
    }
    if (TBitmapList__CanScrollBackward(MapList) != 0) {
        VMT_METHOD(TDrawMethod, LoadGameFormPtr->UpButton.Control,
                   VMT_ENABLE)(LADEN_BILD(LoadGameFormPtr), &LoadGameFormPtr->UpButton); /* Enable(Bild) */
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073817 */
void TLoaderCancelButton__Activate(void *Self)
{
    TControl__SetEnabled(1, StartFormPtr);
    CloseMapLoader(LoadGameFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073836 */
void TLoaderLoadButton__Activate(void *Self)
{
    if (HasValidListSelection(&LoadGameFormPtr->MapList))
        QueueSelectedMapLoad(LoadGameFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007385b */
void NEAR ClearMapFileList(void)
{
    while (MapFileHead != 0) {
        TMapFileNameNode *FollowingNode;
        FollowingNode = MapFileHead->Next;
        FreeMem(MapFileHead, sizeof(TMapFileNameNode));
        MapFileHead = FollowingNode;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007389d */
void NEAR PrependMapFileName(uint8_t *FileNameArg)
{
    uint8_t FileName[256];
    TMapFileNameNode *Node;
    StrParam(FileName, FileNameArg);
    Node = GetMem(sizeof(TMapFileNameNode));
    Node->Next = MapFileHead;
    PStrStore(FileName, Node->Text, 0xFF);
    MapFileHead = Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007390d */
/* STRING RESULT */
void NEAR GetMapFileNameAt(uint8_t *Result, int FileIndex)
{
    int NodeIndex;
    TMapFileNameNode *Node;
    NodeIndex = 0;
    Node = MapFileHead;
    while (NodeIndex < FileIndex && Node != 0) {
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
/* ADDRESS: MAIN 0x00073983 */
void NEAR ScanMapFiles(void)
{
    TSearchRec Search;
    int FileCount;
    uint8_t Mask[256];
    ClearMapFileList();
    FileCount = 0;
    if (FindFirst((PStrLoad(Mask, MapDirectory), PStrCat(Mask, CODE_TEXT("*.map")), Mask), ANY_FILE, &Search) == 0) {
        /* *.map */
        SysDelete(Search.Name, Search.Name[0] - 3, 4);
        PrependMapFileName(Search.Name);
        FileCount = 1;
        while (FindNext(&Search) == 0) {
            SysDelete(Search.Name, Search.Name[0] - 3, 4);
            PrependMapFileName(Search.Name);
            FileCount++;
        }
    }
    MapFileCount = FileCount;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073a13 */
void PopulateMapLoaderList(TLadenForm *Loader)
{
    int RowIndex;
    TBitmapList *With; /* with Loader->MapList */
    int LastRow;
    uint8_t Name[256];
    if (MapFileListCached == 0) {
        ScanMapFiles();
        MapFileListCached = 1;
    }
    With = &Loader->MapList;
    LastRow = MapFileCount;
    for (RowIndex = 1; RowIndex <= LastRow; RowIndex++) {
        GetMapFileNameAt(Name, RowIndex - 1);
        PStrStore(Name, With->Items[RowIndex - 1], 255);
    }
    With->ItemCount = MapFileCount;
    With->FirstVisibleIndex = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073a95 */
void QueueSelectedMapLoad(TLadenForm *State)
{
    uint8_t Temp[256];
    PStrStore((PStrLoad(Temp, State->MapList.Items[State->MapList.SelectedIndex - 1]), PStrCat(Temp, CODE_TEXT(".map")),
               Temp),
              SelectedMapFileName, 12);
    TForm__Hide(StartFormPtr);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = STARTUP_STAGE_FINISH_START_MENU;
    BackgroundFormPtr->LoadMapFlag = 1;
    BackgroundFormPtr->ScenarioModeFlag = 0;
    TTimer__SetInterval(1, BackgroundFormPtr->Timer1);
    TTimer__SetEnabled(1, BackgroundFormPtr->Timer1);
    CloseMapLoader(State);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073b46 */
#define ENABLE_CONTROL(Field) VMT_METHOD(TDrawMethod, Self->Field.Control, VMT_ENABLE)(Self->Bild, &Self->Field)
#define NO_CAPTION CODE_TEXT("")
void TLadenForm__InitializeMapLoader(TLadenForm *Self)
{
    uint8_t Temp[256];
    Self->BackgroundBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    TGraphic__LoadFromFile((PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, CODE_TEXT("datwin2a.bmp")), Temp),
                           Self->BackgroundBitmap);
    TBitmapButton__Initialize(&SharedButtonBitmaps[SHARED_BITMAP_CLOSE], &SharedButtonBitmaps[SHARED_BITMAP_CLOSE_PRESSED], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TNativeLoaderCancelButton_VMT), &Self->CancelButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[SHARED_BITMAP_BUTTON], &SharedButtonBitmaps[SHARED_BITMAP_BUTTON_PRESSED], CommonCaptionsPtr[7], 9, 34, 186, 78,
                              17, VMT_OFFSET(TNativeLoaderLoadButton_VMT), &Self->LoadButton);
    TBitmapList__Initialize(&SharedButtonBitmaps[SHARED_BITMAP_LIST], 9, 10, 15, 24, 46, 96, 108, VMT_OFFSET(TNativeLoaderMapList_VMT),
                            &Self->MapList);
    TBitmapButton__Initialize(&SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN], &SharedButtonBitmaps[SHARED_BITMAP_SCROLL_DOWN_PRESSED], NO_CAPTION, 9, 57, 159, 28, 17,
                              VMT_OFFSET(TNativeLoaderDownButton_VMT), &Self->DownButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP], &SharedButtonBitmaps[SHARED_BITMAP_SCROLL_UP_PRESSED], NO_CAPTION, 9, 57, 25, 28, 17,
                              VMT_OFFSET(TNativeLoaderUpButton_VMT), &Self->UpButton);
    MapFileListCached = 0;
    PopulateMapLoaderList(Self);
    TControl__SetHeight(210, Self);
    TControl__SetWidth(146, Self);
    TControl__SetHeight(Self->Form.Height, Self->Bild);
    TControl__SetWidth(Self->Form.Width, Self->Bild);
    TControl__SetTop(0, Self->Bild);
    TControl__SetLeft(0, Self->Bild);
    TControl__SetTop(DisplayHeight - Self->Form.Height, Self);
    TControl__SetLeft((DisplayWidth - Self->Form.Width) / 2, Self);
    TCanvas__Draw(0, 0, Self->BackgroundBitmap, TImage__GetCanvas(Self->Bild));
    ENABLE_CONTROL(MapList);
    if (TBitmapList__CanScrollBackward(&Self->MapList))
        ENABLE_CONTROL(UpButton);
    if (TBitmapList__CanScrollForward(&Self->MapList))
        ENABLE_CONTROL(DownButton);
    ENABLE_CONTROL(LoadButton);
    ENABLE_CONTROL(CancelButton);
    TControl__Refresh(Self->Bild);
    TForm__Show(Self);
    TControl__BringToFront(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073dfa */
void CloseMapLoader(TLadenForm *Loader)
{
    TForm__Hide(Loader);
    TObject__Free(Loader->BackgroundBitmap);
    TForm__Close(Loader);
}
#endif

/* Button.HandleMouseDown (VMT slot 0x1C) / HandleMouseUp (0x20) on the button Self->Button */
#define POINTER_CALL(Self, Button, Slot)                                                                               \
    VMT_METHOD(TPointerMethod, (Self)->Button.Control, Slot)(X, Y, LADEN_BILD(Self), &(Self)->Button)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073e24 */
void TLadenForm__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TLadenForm *Self)
{
    if (VMT_METHOD(TListPointerMethod, Self->MapList.Control,
                   VMT_POINTER_EVENT)(X, Y, Shift, LADEN_BILD(Self), &Self->MapList) /* MapList.HandlePointerEvent */
        || POINTER_CALL(Self, CancelButton, 0x1C) || POINTER_CALL(Self, LoadButton, 0x1C) ||
        POINTER_CALL(Self, DownButton, 0x1C) || POINTER_CALL(Self, UpButton, 0x1C))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073ef5 */
void TLadenForm__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TLadenForm *Self)
{
    if (POINTER_CALL(Self, LoadButton, 0x20) || POINTER_CALL(Self, CancelButton, 0x20) ||
        POINTER_CALL(Self, DownButton, 0x20) || POINTER_CALL(Self, UpButton, 0x20))
        TControl__Refresh(Self->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073f9b */
void TLadenForm__FormClose(void *Sender, uint8_t *Action, void *Self)
{
    *Action = 2;
} /* caFree */
#endif
