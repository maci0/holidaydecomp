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
/* FRAME 2 */
uint8_t TLoaderMapList__HandlePointerEvent(uint16_t PointerX, uint16_t PointerY, uint8_t ShiftState, TObject Image,
                                           void *Self)
{
    uint8_t Result;
    if (TBitmapList__HandlePointerEvent(PointerX, PointerY, ShiftState, Image, Self))
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000736d5 */
#define LADEN_BILD(Self) (*(TObject *)&Self->Bild) /* TLadenForm.Bild */
/* FRAME 4 */
void TLoaderUpButton__Activate(TBitmapButton *Self)
{
    struct {
        TBitmapList *MapList;
    } L; /* with TLadenForm(LoadGameFormPtr).MapList */
    L.MapList = &LoadGameFormPtr->MapList;
    if (TBitmapList__CanScrollBackward(L.MapList) != 0) {
        L.MapList->FirstVisibleIndex--;
        VMT_METHOD(TDrawMethod, L.MapList->Control, VMT_DRAW)(LADEN_BILD(LoadGameFormPtr), L.MapList); /* Draw */
    }
    if (TBitmapList__CanScrollBackward(L.MapList) == 0) {
        VMT_METHOD(TRestoreMethod, Self->Control, VMT_DISABLE)(LADEN_BILD(LoadGameFormPtr),
                                                               &LoadGameFormPtr->BackgroundBitmap,
                                                               Self); /* Disable(Bild, BackgroundBitmap) */
    }
    if (TBitmapList__CanScrollForward(L.MapList) != 0) {
        VMT_METHOD(TDrawMethod, LoadGameFormPtr->DownButton.Control,
                   0xC)(LADEN_BILD(LoadGameFormPtr), &LoadGameFormPtr->DownButton); /* Enable(Bild) */
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073776 */
/* FRAME 4 */
void TLoaderDownButton__Activate(TBitmapButton *Self)
{
    struct {
        TBitmapList *MapList;
    } L; /* with TLadenForm(LoadGameFormPtr).MapList */
    L.MapList = &LoadGameFormPtr->MapList;
    if (TBitmapList__CanScrollForward(L.MapList) != 0) {
        L.MapList->FirstVisibleIndex++;
        VMT_METHOD(TDrawMethod, L.MapList->Control, VMT_DRAW)(LADEN_BILD(LoadGameFormPtr), L.MapList); /* Draw */
    }
    if (TBitmapList__CanScrollForward(L.MapList) == 0) {
        VMT_METHOD(TRestoreMethod, Self->Control, VMT_DISABLE)(LADEN_BILD(LoadGameFormPtr),
                                                               &LoadGameFormPtr->BackgroundBitmap,
                                                               Self); /* Disable(Bild, BackgroundBitmap) */
    }
    if (TBitmapList__CanScrollBackward(L.MapList) != 0) {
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
/* FRAME 4 */
void NEAR ClearMapFileList(void)
{
    for (;;) {
        TObject FollowingNode;
        if (MapFileHead == 0)
            break;
        FollowingNode = *(TObject *)&MapFileHead->Next;
        FreeMem(*(TObject NEAR *)&MapFileHead, sizeof(TMapFileNameNode));
        *(TObject NEAR *)&MapFileHead = FollowingNode;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007389d */
void NEAR PrependMapFileName(uint8_t *FileNameArg)
{
    struct {
        TMapFileNameNode *Node;
        uint8_t FileName[256];
    } L; /* Delphi's frame: FileName at [bp-0x100], Node at [bp-0x104] */
    StrParam(L.FileName, FileNameArg);
    L.Node = GetMem(sizeof(TMapFileNameNode));
    L.Node->Next = MapFileHead;
    PStrStore(L.FileName, L.Node->Text, 0xFF);
    MapFileHead = L.Node;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0007390d */
/* FRAME 6 */
/* STRING RESULT */
void NEAR GetMapFileNameAt(uint8_t *Result, int FileIndex)
{
    int NodeIndex;
    TMapFileNameNode *Node;
    NodeIndex = 0;
    Node = MapFileHead;
    for (;;) {
        if (NodeIndex >= FileIndex || Node == 0)
            break;
        NodeIndex++;
        Node = Node->Next;
    }
    if (Node != 0)
        PStrStore(Node->Text, Result, 255);
    else
        PStrStore(CODE_LITERAL(0x3904), Result, 255); /* Fehler!! */
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073983 */
/* FRAME 302 */
void NEAR ScanMapFiles(void)
{
    struct {
        uint8_t Mask[256];
        int FileCount;
        TSearchRec Search;
    } L;
    ClearMapFileList();
    L.FileCount = 0;
    if (FindFirst((PStrLoad(L.Mask, MapDirectory), PStrCat(L.Mask, CODE_LITERAL(0x397D)), L.Mask), ANY_FILE,
                  &L.Search) == 0) {
        /* *.map */
        SysDelete(L.Search.Name, L.Search.Name[0] - 3, 4);
        PrependMapFileName(L.Search.Name);
        L.FileCount = 1;
        for (;;) {
            if (FindNext(&L.Search) != 0)
                break;
            SysDelete(L.Search.Name, L.Search.Name[0] - 3, 4);
            PrependMapFileName(L.Search.Name);
            L.FileCount++;
        }
    }
    MapFileCount = L.FileCount;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00073a13 */
/* FRAME 264 */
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
    RowIndex = 1;
    if (RowIndex <= LastRow) {
        for (;; RowIndex++) {
            GetMapFileNameAt(Name, RowIndex - 1);
            PStrStore(Name, ((uint8_t (*)[256])With->Items - 1)[RowIndex], 255);
            if (RowIndex == LastRow)
                break;
        }
    }
    With->ItemCount = MapFileCount;
    With->FirstVisibleIndex = 1;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073a95 */
/* FRAME 256 */
void QueueSelectedMapLoad(TLadenForm *State)
{
    uint8_t Temp[256];
    PStrStore((PStrLoad(Temp, ((TCaption *)State->MapList.Items - 1)[State->MapList.SelectedIndex]),
               PStrCat(Temp, CODE_LITERAL(0x3A90)), Temp), /* .map */
              SelectedMapFileName, 12);
    TForm__Hide(StartFormPtr);
    COMPONENT_TAG(BackgroundFormPtr->Timer1) = 1000;
    BackgroundFormPtr->LoadMapFlag = 1;
    BackgroundFormPtr->ScenarioModeFlag = 0;
    TTimer__SetInterval(1, BackgroundFormPtr->Timer1);
    TTimer__SetEnabled(1, BackgroundFormPtr->Timer1);
    CloseMapLoader(State);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073b46 */
#define ENABLE_CONTROL(Field)                                                                                          \
    VMT_METHOD(TDrawMethod, Self->Field.Control, VMT_ENABLE)(*(TObject *)&Self->Bild, &Self->Field)
#define NO_CAPTION CODE_LITERAL(0x3B45)
/* FRAME 256 */
void TLadenForm__InitializeMapLoader(TLadenForm *Self)
{
    uint8_t Temp[256];
    Self->BackgroundBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    TGraphic__LoadFromFile(
        (PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, CODE_LITERAL(0x3B38)), Temp), /* datwin2a.bmp */
        Self->BackgroundBitmap);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TNativeLoaderCancelButton_VMT), &Self->CancelButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[2], &SharedButtonBitmaps[3], CommonCaptionsPtr[7], 9, 34, 186, 78,
                              17, VMT_OFFSET(TNativeLoaderLoadButton_VMT), &Self->LoadButton);
    TBitmapList__Initialize(&SharedButtonBitmaps[4], 9, 10, 15, 24, 46, 96, 108, VMT_OFFSET(TNativeLoaderMapList_VMT),
                            &Self->MapList);
    TBitmapButton__Initialize(&SharedButtonBitmaps[5], &SharedButtonBitmaps[6], NO_CAPTION, 9, 57, 159, 28, 17,
                              VMT_OFFSET(TNativeLoaderDownButton_VMT), &Self->DownButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[7], &SharedButtonBitmaps[8], NO_CAPTION, 9, 57, 25, 28, 17,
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
    TControl__SetLeft((int)(DisplayWidth - Self->Form.Width) / 2, Self);
    TCanvas__Draw(0, 0, *(TObject *)&Self->BackgroundBitmap, TImage__GetCanvas(Self->Bild));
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
