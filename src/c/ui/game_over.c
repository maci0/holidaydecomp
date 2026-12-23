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
void ResetFirstRegionChildReferences(TRegionChildReference **Head)
{
    *Head = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d19f5 */
void ResetSecondRegionChildReferences(TRegionChildReference **Head)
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
void PrependFirstRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node;
    TRegionChildReference *With;
    *(void **)&Node = GetMem(sizeof(TRegionChildReference));
    With = Node;
    With->Child = ChildNode;
    With->Next = *Head;
    *Head = Node;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1d55 */
/* FRAME 8 */
void PrependSecondRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode)
{
    TRegionChildReference *Node;
    TRegionChildReference *With;
    *(void **)&Node = GetMem(sizeof(TRegionChildReference));
    With = Node;
    With->Child = ChildNode;
    With->Next = *Head;
    *Head = Node;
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
/* ADDRESS: MAIN 0x000d1e6d */
/* FRAME 14 */
void RemoveFirstRegionChildAtTile(uint8_t TileX, uint8_t TileY)
{
    TRegionChildNode *Current, *Previous;
    uint8_t Found;
    TRegionState *Parent;
    if (FirstRegionChildHead == 0)
        return;
    Current = FirstRegionChildHead;
    Previous = FirstRegionChildHead;
    Found = 0;
    if (TileX == FirstRegionChildHead->X && TileY == FirstRegionChildHead->Y) {
        Parent = FindRegionById(GetRegionIdAtCell(FirstRegionChildHead->X, FirstRegionChildHead->Y));
        RemoveFirstRegionChildReference(&Parent->FirstChildReferences, FirstRegionChildHead);
        FirstRegionChildHead = FirstRegionChildHead->Next;
        FreeMem(*(TObject *)&Current, FIRST_REGION_CHILD_NODE_BYTES);
        Found = 1;
        FirstRegionChildCount--;
    } else {
        Current = FirstRegionChildHead->Next;
        for (;;) {
            if (Current == 0 || Found != 0)
                break;
            if (TileX == Current->X && TileY == Current->Y)
                Found = 1;
            else {
                Previous = Current;
                Current = Current->Next;
            }
        }
        if (Found) {
            Parent = FindRegionById(GetRegionIdAtCell(Current->X, Current->Y));
            RemoveFirstRegionChildReference(&Parent->FirstChildReferences, Current);
            Previous->Next = Current->Next;
            FreeMem(*(TObject *)&Current, FIRST_REGION_CHILD_NODE_BYTES);
            FirstRegionChildCount--;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d1fe0 */
/* FRAME 14 */
void RemoveSecondRegionChildAtTile(uint8_t TileX, uint8_t TileY)
{
    TRegionChildNode *Current, *Previous;
    uint8_t Found;
    TRegionState *Parent;
    if (SecondRegionChildHead == 0)
        return;
    Current = SecondRegionChildHead;
    Previous = SecondRegionChildHead;
    Found = 0;
    if (TileX == SecondRegionChildHead->X && TileY == SecondRegionChildHead->Y) {
        Parent = FindRegionById(GetRegionIdAtCell(SecondRegionChildHead->X, SecondRegionChildHead->Y));
        RemoveSecondRegionChildReference(&Parent->SecondChildReferences, SecondRegionChildHead);
        SecondRegionChildHead = SecondRegionChildHead->Next;
        FreeMem(*(TObject *)&Current, SECOND_REGION_CHILD_NODE_BYTES);
        Found = 1;
        SecondRegionChildCount--;
    } else {
        Current = SecondRegionChildHead->Next;
        for (;;) {
            if (Current == 0 || Found != 0)
                break;
            if (TileX == Current->X && TileY == Current->Y)
                Found = 1;
            else {
                Previous = Current;
                Current = Current->Next;
            }
        }
        if (Found) {
            Parent = FindRegionById(GetRegionIdAtCell(Current->X, Current->Y));
            RemoveSecondRegionChildReference(&Parent->SecondChildReferences, Current);
            Previous->Next = Current->Next;
            FreeMem(*(TObject *)&Current, SECOND_REGION_CHILD_NODE_BYTES);
            SecondRegionChildCount--;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2153 */
/* FRAME 10 */
void RemovePlacementNode(TPlacementNode *Placement)
{
    TPlacementNode *Current, *Previous;
    uint8_t Found;
    if (PlacementHead != 0) {
        Current = PlacementHead;
        Previous = PlacementHead;
        Found = 0;
        if (PlacementHead == Placement) {
            PlacementHead = PlacementHead->Next;
            FreeMem(*(TObject *)&Current, sizeof(TPlacementNode));
            Found = 1;
            PlacementNodeCount--;
        } else {
            Current = PlacementHead->Next;
            for (;;) {
                if (Current == 0 || Found != 0)
                    break;
                if (Current == Placement)
                    Found = 1;
                else {
                    Previous = Current;
                    Current = Current->Next;
                }
            }
            if (Found) {
                Previous->Next = Current->Next;
                FreeMem(*(TObject *)&Current, sizeof(TPlacementNode));
                PlacementNodeCount--;
            }
        }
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
/* ADDRESS: MAIN 0x000d2698 */
/* FRAME 12 */
uint16_t CreateRegion(void)
{
    uint16_t Result, BandIndex;
    TRegionState *Node, *With;
    HighestRegionId++;
    *(void **)&Node = GetMem(sizeof(TRegionState));
    Node->Next = RegionHead;
    RegionHead = Node;
    With = RegionHead;
    With->RegionId = HighestRegionId;
    With->ClassNineOrTenTileCount = 0;
    With->RequestedTotal = 0;
    With->AllowedTotal = 0;
    ClearRegionStatistics((TRegionStatistics *)With->Boards[1]);
    ClearRegionStatistics((TRegionStatistics *)With->Boards[0]);
    ClearRegionStatistics((TRegionStatistics *)With->Boards[2]);
    ClearRegionStatistics((TRegionStatistics *)With->Boards[3]);
    _AX = 0;
    With->SecondaryRegionCount = _AX;
    _AX = 0;
    With->PalmAndFootprintCount = _AX;
    With->LandTileCount = 1;
    ResetFirstRegionChildReferences(&With->FirstChildReferences);
    ResetSecondRegionChildReferences(&With->SecondChildReferences);
    With->TileCountBalancePercent = 50;
    With->CompositePercent = 50;
    With->WeightedMeanPercent = 50;
    for (BandIndex = 0;; BandIndex++) {
        With->BandCompositePercents[BandIndex] = 50;
        With->BandScoreInputs[BandIndex] = 50;
        if (BandIndex == 9)
            break;
    }
    Result = HighestRegionId;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d27a5 */
#define ADD_BOARD(Index)                                                                                               \
    RecordStore((AddRegionStatistics(&Sum, &REGION_BOARDS(With)[Index], &REGION_BOARDS(Source)[Index]), &Sum),         \
                &REGION_BOARDS(With)[Index], sizeof Sum)
#define REGION_BOARDS(Region) ((TRegionStatistics *)(Region)->Boards)
/* FRAME 222 */
uint16_t MergeRegions(uint16_t TargetId, uint16_t SourceId)
{
    uint16_t Result;
    uint8_t HalfX, TileY;
    TRegionState *Source, *Target;
    uint16_t BandIndex;
    TRegionState *With; /* with Target^ */
    TRegionStatistics Sum;
    if (TargetId == 0)
        Result = SourceId;
    else if (SourceId == 0 || SourceId == TargetId)
        Result = TargetId;
    else {
        Source = FindRegionById(SourceId);
        Target = FindRegionById(TargetId);
        With = Target;
        _DX = Source->ClassNineOrTenTileCount;
        _AX = With->ClassNineOrTenTileCount;
        _AX += _DX;
        With->ClassNineOrTenTileCount = _AL;
        With->RequestedTotal = With->RequestedTotal + Source->RequestedTotal;
        With->AllowedTotal = With->AllowedTotal + Source->AllowedTotal;
        ADD_BOARD(1);
        ADD_BOARD(0);
        ADD_BOARD(2);
        ADD_BOARD(3);
        With->SecondaryRegionCount = With->SecondaryRegionCount + Source->SecondaryRegionCount;
        With->PalmAndFootprintCount = With->PalmAndFootprintCount + Source->PalmAndFootprintCount;
        With->LandTileCount = With->LandTileCount + Source->LandTileCount;
        AppendFirstRegionChildReferences(&With->FirstChildReferences, Source->FirstChildReferences);
        AppendSecondRegionChildReferences(&With->SecondChildReferences, Source->SecondChildReferences);
        With->TileCountBalancePercent = 50;
        With->CompositePercent = 50;
        With->WeightedMeanPercent = 50;
        for (BandIndex = 0;; BandIndex++) {
            With->BandCompositePercents[BandIndex] = 50;
            With->BandScoreInputs[BandIndex] = 50;
            if (BandIndex == 9)
                break;
        }
        for (HalfX = 0;; HalfX++) {
            for (TileY = 0;; TileY++) {
                if (FAR_CELL(uint16_t, TileRegionIdHalfMap, HalfX, TileY, _DX) == SourceId) {
                    _CX = TargetId;
                    FAR_CELL(uint16_t, TileRegionIdHalfMap, HalfX, TileY, _DX) = _CX;
                }
                if (TileY == 250)
                    break;
            }
            if (HalfX == 125)
                break;
        }
        RemoveRegionAndCompactIds(SourceId);
        Result = Target->RegionId;
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2a2b */
/* FRAME 20 */
void RemoveRegionAndCompactIds(uint16_t RegionId)
{
    TRegionState *Node, *Previous, *Next, *NewHead;
    uint16_t HalfX, TileY;
    if (HighestRegionId == RegionId) {
        Node = RegionHead->Next;
        FreeMem(*(TObject NEAR *)&RegionHead, sizeof(TRegionState));
        RegionHead = Node;
    } else {
        if (RegionId + 1 == HighestRegionId) {
            Node = RegionHead->Next;
            RegionHead->Next = Node->Next;
            FreeMem(*(TObject *)&Node, sizeof(TRegionState));
            RegionHead->RegionId = RegionId;
        } else {
            Previous = FindRegionById(RegionId + 1);
            Node = Previous->Next;
            Next = Node->Next;
            NewHead = RegionHead->Next;
            Previous->Next = RegionHead;
            RegionHead->Next = Next;
            RegionHead = NewHead;
            FreeMem(*(TObject *)&Node, sizeof(TRegionState));
            Previous->Next->RegionId = RegionId;
        }
        for (HalfX = 0;; HalfX++) {
            for (TileY = 0;; TileY++) {
                if (TileRegionIdHalfMap[HalfX][TileY] == HighestRegionId)
                    TileRegionIdHalfMap[HalfX][TileY] = RegionId;
                if (TileY == 250)
                    break;
            }
            if (HalfX == 125)
                break;
        }
    }
    HighestRegionId--;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2bba */
/* FRAME 14 */
void InitializeRegionList(void)
{
    int RegionIndex, BandIndex;
    TRegionState *Node;
    int Last;
    TRegionState *With;
    RegionHead = 0;
    Last = HighestRegionId;
    RegionIndex = 1;
    if (RegionIndex <= Last) {
        for (;; RegionIndex++) {
            *(void **)&Node = GetMem(sizeof(TRegionState));
            Node->Next = RegionHead;
            RegionHead = Node;
            With = RegionHead;
            With->RegionId = RegionIndex;
            With->ClassNineOrTenTileCount = 0;
            With->RequestedTotal = 0;
            With->AllowedTotal = 0;
            ClearRegionStatistics((TRegionStatistics *)With->Boards[1]);
            ClearRegionStatistics((TRegionStatistics *)With->Boards[0]);
            ClearRegionStatistics((TRegionStatistics *)With->Boards[2]);
            ClearRegionStatistics((TRegionStatistics *)With->Boards[3]);
            _AX = 0;
            With->SecondaryRegionCount = _AX;
            _AX = 0;
            With->PalmAndFootprintCount = _AX;
            _AX = 0;
            With->LandTileCount = _AX;
            ResetFirstRegionChildReferences(&With->FirstChildReferences);
            ResetSecondRegionChildReferences(&With->SecondChildReferences);
            With->TileCountBalancePercent = 50;
            With->CompositePercent = 50;
            With->WeightedMeanPercent = 50;
            for (BandIndex = 0;; BandIndex++) {
                With->BandCompositePercents[BandIndex] = 50;
                With->BandScoreInputs[BandIndex] = 50;
                if (BandIndex == 9)
                    break;
            }
            if (RegionIndex == Last)
                break;
        }
    }
    CountRegionLandAndPalmTiles();
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2d49 */
/* FRAME 12 */
void NEAR RebuildRegionChildReferences(void)
{
    TRegionChildNode *FirstChild, *SecondChild;
    TRegionState *Parent;
    FirstChild = FirstRegionChildHead;
    for (;;) {
        if (FirstChild == 0)
            break;
        Parent = FindRegionById(GetRegionIdAtCell(FirstChild->X, FirstChild->Y));
        PrependFirstRegionChildReference(&Parent->FirstChildReferences, FirstChild);
        FirstChild = FirstChild->Next;
    }
    SecondChild = SecondRegionChildHead;
    for (;;) {
        if (SecondChild == 0)
            break;
        Parent = FindRegionById(GetRegionIdAtCell(SecondChild->X, SecondChild->Y));
        PrependSecondRegionChildReference(&Parent->SecondChildReferences, SecondChild);
        SecondChild = SecondChild->Next;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2e05 */
/* FRAME 12 */
void NEAR ReadFirstRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Node, *Current;
    uint16_t Last;
    FreeFirstRegionChildList();
    BlockRead(StateFile, &FirstRegionChildCount, 2, 0);
    if (FirstRegionChildCount > 0) {
        *(void *NEAR *)&FirstRegionChildHead = GetMem(FIRST_REGION_CHILD_NODE_BYTES);
        BlockRead(StateFile, FirstRegionChildHead, FIRST_REGION_CHILD_NODE_BYTES, 0);
    }
    Current = FirstRegionChildHead;
    Last = FirstRegionChildCount;
    NodeIndex = 2;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(FIRST_REGION_CHILD_NODE_BYTES);
            BlockRead(StateFile, Node, FIRST_REGION_CHILD_NODE_BYTES, 0);
            Current->Next = Node;
            Current = Node;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2ebc */
/* FRAME 12 */
void NEAR ReadSecondRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Node, *Current;
    uint16_t Last;
    FreeSecondRegionChildList();
    BlockRead(StateFile, &SecondRegionChildCount, 2, 0);
    if (SecondRegionChildCount > 0) {
        *(void *NEAR *)&SecondRegionChildHead = GetMem(SECOND_REGION_CHILD_NODE_BYTES);
        BlockRead(StateFile, SecondRegionChildHead, SECOND_REGION_CHILD_NODE_BYTES, 0);
    }
    Current = SecondRegionChildHead;
    Last = SecondRegionChildCount;
    NodeIndex = 2;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(SECOND_REGION_CHILD_NODE_BYTES);
            BlockRead(StateFile, Node, SECOND_REGION_CHILD_NODE_BYTES, 0);
            Current->Next = Node;
            Current = Node;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2f73 */
/* FRAME 8 */
void NEAR WriteFirstRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Current;
    uint16_t Last;
    Current = FirstRegionChildHead;
    BlockWrite(StateFile, &FirstRegionChildCount, 2, 0);
    Last = FirstRegionChildCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, FIRST_REGION_CHILD_NODE_BYTES, 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d2fe1 */
/* FRAME 8 */
void NEAR WriteSecondRegionChildren(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionChildNode *Current;
    uint16_t Last;
    Current = SecondRegionChildHead;
    BlockWrite(StateFile, &SecondRegionChildCount, 2, 0);
    Last = SecondRegionChildCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, SECOND_REGION_CHILD_NODE_BYTES, 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d304f */
/* FRAME 8 */
void NEAR ReadPlacementNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TPlacementNode *Node;
    uint16_t Last;
    FreePlacementList();
    BlockRead(StateFile, &PlacementNodeCount, 2, 0);
    Last = PlacementNodeCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(sizeof(TPlacementNode));
            BlockRead(StateFile, Node, sizeof(TPlacementNode), 0);
            Node->Next = PlacementHead;
            PlacementHead = Node;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d30d0 */
/* FRAME 8 */
void NEAR WritePlacementNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TPlacementNode *Current;
    uint16_t Last;
    Current = PlacementHead;
    BlockWrite(StateFile, &PlacementNodeCount, 2, 0);
    Last = PlacementNodeCount;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, sizeof(TPlacementNode), 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d313e */
/* FRAME 12 */
void NEAR ReadRegionNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionState *Node, *Current;
    uint16_t Last;
    FreeRegionList();
    BlockRead(StateFile, &HighestRegionId, 2, 0);
    if (HighestRegionId > 0) {
        *(void *NEAR *)&RegionHead = GetMem(sizeof(TRegionState));
        BlockRead(StateFile, RegionHead, sizeof(TRegionState), 0);
        ResetFirstRegionChildReferences(&RegionHead->FirstChildReferences);
        ResetSecondRegionChildReferences(&RegionHead->SecondChildReferences);
    }
    Current = RegionHead;
    Last = HighestRegionId;
    NodeIndex = 2;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            *(void **)&Node = GetMem(sizeof(TRegionState));
            BlockRead(StateFile, Node, sizeof(TRegionState), 0);
            ResetFirstRegionChildReferences(&Node->FirstChildReferences);
            ResetSecondRegionChildReferences(&Node->SecondChildReferences);
            Current->Next = Node;
            Current = Node;
            if (NodeIndex == Last)
                break;
        }
    }
    Current->Next = 0;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000d3244 */
/* FRAME 8 */
void NEAR WriteRegionNodes(void *StateFile)
{
    uint16_t NodeIndex;
    TRegionState *Current;
    uint16_t Last;
    BlockWrite(StateFile, &HighestRegionId, 2, 0);
    Current = RegionHead;
    Last = HighestRegionId;
    NodeIndex = 1;
    if (NodeIndex <= Last) {
        for (;; NodeIndex++) {
            BlockWrite(StateFile, Current, sizeof(TRegionState), 0);
            Current = Current->Next;
            if (NodeIndex == Last)
                break;
        }
    }
}
#endif
#pragma option -O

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
