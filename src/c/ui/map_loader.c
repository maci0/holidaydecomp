/* LADEN.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "render/bitmap_controls.h"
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
        VMT_METHOD(TDrawMethod, L.MapList->Control, 0x14)(LADEN_BILD(LoadGameFormPtr), L.MapList); /* Draw */
    }
    if (TBitmapList__CanScrollBackward(L.MapList) == 0) {
        VMT_METHOD(TRestoreMethod, Self->Control, 0x10)(LADEN_BILD(LoadGameFormPtr), &LoadGameFormPtr->BackgroundBitmap,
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
        VMT_METHOD(TDrawMethod, L.MapList->Control, 0x14)(LADEN_BILD(LoadGameFormPtr), L.MapList); /* Draw */
    }
    if (TBitmapList__CanScrollForward(L.MapList) == 0) {
        VMT_METHOD(TRestoreMethod, Self->Control, 0x10)(LADEN_BILD(LoadGameFormPtr), &LoadGameFormPtr->BackgroundBitmap,
                                                        Self); /* Disable(Bild, BackgroundBitmap) */
    }
    if (TBitmapList__CanScrollBackward(L.MapList) != 0) {
        VMT_METHOD(TDrawMethod, LoadGameFormPtr->UpButton.Control, 0xC)(LADEN_BILD(LoadGameFormPtr),
                                                                        &LoadGameFormPtr->UpButton); /* Enable(Bild) */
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
    if (VMT_METHOD(TListPointerMethod, Self->MapList.Control, 0x20)(X, Y, Shift, LADEN_BILD(Self),
                                                                    &Self->MapList) /* MapList.HandlePointerEvent */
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
