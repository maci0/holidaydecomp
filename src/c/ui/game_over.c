/* SCHLUSS.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/build_menu.h"
#include "game/game_data.h"
#include "ui/high_scores.h"
#include "ui/news_tv.h"
#include "ui/main_window.h"
#include "render/graphics.h"
#include "ui/game_over.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0180 */
void TEndingResumeButton__Activate(void *Self)
{
    CloseEndingWindow(EndingWindow);
    TControl__BringToFront(MainScreenFormPtr);
    ResumeMainAnimationTimer();
    if (EndingWindow->MusicWasEnabled != 0)
        StartMusicPlayback();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d01b3 */
void TEndingScoresButton__Activate(void *Self)
{
    TControl__SetEnabled(1, HighscoreFormPtr);
    TControl__SetEnabled(0, EndingWindow);
    ShowHighScoreWindow(HighscoreFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d01df */
void TEndingQuitButton__Activate(void *Self)
{
    TControl__Hide(EndingWindow->Bild);
    PlayQuitMovie(EndingWindow);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0201 */
void TEndingStartMenuButton__Activate(void *Self)
{
    CloseEndingWindow(EndingWindow);
    ReturnToStartMenu();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0218 */
void TEndingCloseButton__Activate(void *Self)
{
    TControl__Hide(EndingWindow->Bild);
    PlayQuitMovie(EndingWindow);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0e1a */
void FreeEndingWindowBitmaps(TEndingWindowView *BitmapView)
{
    TObject__Free(BitmapView->Bitmaps[2]);
    TObject__Free(BitmapView->Bitmaps[3]);
    TObject__Free(BitmapView->Bitmaps[0]);
    TObject__Free(BitmapView->Bitmaps[1]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d0f52 */
void ShowQuitMovie(void *EndingForm)
{
    PauseMainAnimationTimer();
    CloseNewsMonitor();
    SaveAndDisableOtherWindows(14);
    TApplication__ProcessMessages(Application);
    InitializeEndingWindow(EndingForm);
    TForm__Show(EndingForm);
    PlayQuitMovie(EndingForm);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1593 */
void CloseEndingWindow(TEndingWindowView *WindowView)
{
    TForm__Hide(WindowView);
    TTimer__SetEnabled(0, WindowView->Timer1);
    if (WindowView->MusicActive != 0) {
        TMediaPlayer__Stop(WindowView->MusikPlayer);
        TMediaPlayer__Eject(WindowView->MusikPlayer);
        TMediaPlayer__Close(WindowView->MusikPlayer);
        WindowView->MusicActive = 0;
    }
    RestoreWindowEnabledStates();
    TControl__Hide(EndingWindow->Bild);
    FreeEndingWindowBitmaps(EndingWindow);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d198a */
void TSchlussform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self)
{
    FinishEndingMovie(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d199b */
void TSchlussform__Panel1Click(TObject Sender, void *Self)
{
    FinishEndingMovie(Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19ac */
void ResetFirstRegionChildList(void)
{
    FirstRegionChildHeadOffset = 0;
    FirstRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19be */
void ResetSecondRegionChildList(void)
{
    SecondRegionChildHeadOffset = 0;
    SecondRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19d0 */
void ResetPlacementList(void)
{
    PlacementHeadOffset = 0;
    PlacementNodeCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19e2 */
void ResetFirstRegionChildReferences(void **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19f5 */
void ResetSecondRegionChildReferences(void **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1c7d */
/* FRAME 8 */
void AddPlacementNode(uint8_t TileX, uint8_t TileY, uint8_t StructureKind, uint8_t PlacementCategoryIndex)
{
    TPlacementNode *Node;
    TPlacementNode *With; /* with Node^ */
    *(void **)&Node = GetMem(sizeof(TPlacementNode));
    With = Node;
    With->CellX = TileX;
    With->CellY = TileY;
    if (EndingFinanceColorState[0] != 0)
        With->TicksRemaining = 1;
    else
        With->TicksRemaining = PlacementRules[StructureKind].InitialCountdown;
    With->Kind = StructureKind;
    With->CategoryIndex = PlacementCategoryIndex;
    With->Next = PlacementHead;
    PlacementHead = Node;
    PlacementNodeCount++;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1d05 */
/* FRAME 8 */
void PrependFirstRegionChildReference(TObject *Head, TObject ChildNode)
{
    TObject *Node;
    TObject *With;
    Node = GetMem(8);
    With = Node;
    With[0] = ChildNode;
    With[1] = *Head;
    *Head = (TObject)Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1d55 */
/* FRAME 8 */
void PrependSecondRegionChildReference(TObject *Head, TObject ChildNode)
{
    TObject *Node;
    TObject *With;
    Node = GetMem(8);
    With = Node;
    With[0] = ChildNode;
    With[1] = *Head;
    *Head = (TObject)Node;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1da5 */
/* FRAME 4 */
void AppendFirstRegionChildReferences(TRegionChildReference **Head, TRegionChildReference *SourceHead)
{
    TRegionChildReference *Tail;
    if (*Head == 0)
        *Head = SourceHead;
    else {
        Tail = *Head;
        for (;;) {
            if (Tail->Next == 0)
                break;
            Tail = Tail->Next;
        }
        Tail->Next = SourceHead;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1e09 */
/* FRAME 4 */
void AppendSecondRegionChildReferences(TRegionChildReference **Head, TRegionChildReference *SourceHead)
{
    TRegionChildReference *Tail;
    if (*Head == 0)
        *Head = SourceHead;
    else {
        Tail = *Head;
        for (;;) {
            if (Tail->Next == 0)
                break;
            Tail = Tail->Next;
        }
        Tail->Next = SourceHead;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2243 */
/* FRAME 10 */
void RemoveFirstRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node, *Previous;
    uint8_t Found;
    if (*Head != 0) {
        Node = *Head;
        Previous = *Head;
        Found = 0;
        if ((*Head)->Child == ChildNode) {
            *Head = (*Head)->Next;
            FreeMem(*(TObject *)&Node, 8);
            Found = 1;
        } else {
            Node = (*Head)->Next;
            for (;;) {
                if (Node == 0 || Found != 0)
                    break;
                if (Node->Child == ChildNode)
                    Found = 1;
                else {
                    Previous = Node;
                    Node = Node->Next;
                }
            }
            if (Found) {
                Previous->Next = Node->Next;
                FreeMem(*(TObject *)&Node, 8);
            }
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d233c */
/* FRAME 10 */
void RemoveSecondRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node, *Previous;
    uint8_t Found;
    if (*Head != 0) {
        Node = *Head;
        Previous = *Head;
        Found = 0;
        if ((*Head)->Child == ChildNode) {
            *Head = (*Head)->Next;
            FreeMem(*(TObject *)&Node, 8);
            Found = 1;
        } else {
            Node = (*Head)->Next;
            for (;;) {
                if (Node == 0 || Found != 0)
                    break;
                if (Node->Child == ChildNode)
                    Found = 1;
                else {
                    Previous = Node;
                    Node = Node->Next;
                }
            }
            if (Found) {
                Previous->Next = Node->Next;
                FreeMem(*(TObject *)&Node, 8);
            }
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2435 */
/* FRAME 4 */
void FreeFirstRegionChildList(void)
{
    for (;;) {
        TObject Next;
        if (FirstRegionChildHead == 0)
            break;
        Next = *(TObject *)&FirstRegionChildHead->Next;
        FreeMem(*(TObject NEAR *)&FirstRegionChildHead, FIRST_REGION_CHILD_NODE_BYTES);
        *(TObject NEAR *)&FirstRegionChildHead = Next;
    }
    FirstRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2479 */
/* FRAME 4 */
void FreeSecondRegionChildList(void)
{
    for (;;) {
        TObject Next;
        if (SecondRegionChildHead == 0)
            break;
        Next = *(TObject *)&SecondRegionChildHead->Next;
        FreeMem(*(TObject NEAR *)&SecondRegionChildHead, SECOND_REGION_CHILD_NODE_BYTES);
        *(TObject NEAR *)&SecondRegionChildHead = Next;
    }
    SecondRegionChildCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d24bd */
/* FRAME 4 */
void FreePlacementList(void)
{
    for (;;) {
        TObject Next;
        if (PlacementHead == 0)
            break;
        Next = *(TObject *)&PlacementHead->Next;
        FreeMem(*(TObject NEAR *)&PlacementHead, sizeof(TPlacementNode));
        *(TObject NEAR *)&PlacementHead = Next;
    }
    PlacementCount = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2501 */
/* FRAME 4 */
void FreeFirstRegionChildReferences(TRegionChildReference **Head)
{
    for (;;) {
        TObject Next;
        if (*Head == 0)
            break;
        Next = *(TObject *)&(*Head)->Next;
        FreeMem(*(TObject *)Head, sizeof(TRegionChildReference));
        *(TObject *)Head = Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2549 */
/* FRAME 4 */
void FreeSecondRegionChildReferences(TRegionChildReference **Head)
{
    for (;;) {
        TObject Next;
        if (*Head == 0)
            break;
        Next = *(TObject *)&(*Head)->Next;
        FreeMem(*(TObject *)Head, sizeof(TRegionChildReference));
        *(TObject *)Head = Next;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2591 */
/* FRAME 10 */
TRegionState *FindRegionById(uint16_t RegionId)
{
    TRegionState *Result, *Current;
    uint8_t Found;
    Found = 0;
    Current = RegionHead;
    for (;;) {
        if (Found != 0 || Current == 0)
            break;
        if ((int32_t)Current->RegionId == (int32_t)RegionId)
            Found = 1;
        else
            Current = Current->Next;
    }
    Result = Current;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d25fd */
/* FRAME 8 */
void NEAR CountRegionLandAndPalmTiles(void)
{
    uint8_t TileX, TileY;
    uint16_t RegionId;
    TRegionState *Region;
    for (TileY = 0;; TileY++) {
        for (TileX = 0;; TileX++) {
            RegionId = GetRegionIdAtCell(TileX, TileY);
            if (RegionId > 0 && TerrainHeightMap[TileX][TileY] > 0) {
                Region = FindRegionById(RegionId);
                Region->LandTileCount++;
                if (StructureTileKindMap[TileX][TileY] == 12)
                    Region->PalmAndFootprintCount++;
            }
            if (TileX == 250)
                break;
        }
        if (TileY == 250)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2ce9 */
/* FRAME 4 */
void FreeRegionList(void)
{
    for (;;) {
        TRegionState *Next;
        if (RegionHead == 0)
            break;
        Next = RegionHead->Next;
        FreeFirstRegionChildReferences(&RegionHead->FirstChildReferences);
        FreeSecondRegionChildReferences(&RegionHead->SecondChildReferences);
        FreeMem(*(TObject NEAR *)&RegionHead, sizeof(TRegionState));
        RegionHead = Next;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d32b5 */
void ReadRegionState(void *StateFile)
{
    ReadRegionNodes(StateFile);
    ReadFirstRegionChildren(StateFile);
    ReadSecondRegionChildren(StateFile);
    ReadPlacementNodes(StateFile);
    RebuildRegionChildReferences();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d32df */
void WriteRegionState(void *StateFile)
{
    WriteRegionNodes(StateFile);
    WriteFirstRegionChildren(StateFile);
    WriteSecondRegionChildren(StateFile);
    WritePlacementNodes(StateFile);
}
#endif
