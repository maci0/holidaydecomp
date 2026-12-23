/* GELDMENU.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "game/accounting.h"
#include "render/graphics.h"
#include "ui/info_box.h"
#include "game/sound.h"
#include "ui/top_menu.h"
#include "render/bitmap_controls.h"
#include "game/world_objects.h"
#include "ui/finance_menu.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e01e8 */
void TFinanceMenuButton__Activate(void *Self)
{
    ShowMenu(MenuWindowOffset);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0294 */
/* FRAME 2 */
uint8_t HitTestFinanceItem(uint16_t X, uint16_t Y, int8_t ItemIndex, TFinanceWindowState *Window)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top,
                               Window->ItemBounds[ItemIndex].Right, Window->ItemBounds[ItemIndex].Bottom);
    return Result;
}
#endif

#define PRESS_ITEM(Item)                                                                                               \
    {                                                                                                                  \
        Self->PressedButton = (Item);                                                                                  \
        DrawFinancePressedItem((Item), Self);                                                                          \
        TControl__Refresh(Self->Image);                                                                                \
        PlaySoundEffect(8);                                                                                            \
    }

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0300 */
/* ARM CALLS */
#pragma option -O-  /* -O cross-jumps the six arm tails */
void TGeldmenuform__BildimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                       TFinanceWindowState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (ToggleSelectionAtPoint(X, Y, *(TObject *)&Self->Image, &Self->ValueToggle) != 0)
            TControl__Refresh(Self->Image);
        else
            switch (Self->ViewMode) { /* a one-label case as in Delphi */
                case 0:
                    if (HitTestFinanceItem(X, Y, 23, Self) != 0)
                        PRESS_ITEM(23)
                    else if (HitTestFinanceItem(X, Y, 24, Self) != 0)
                        PRESS_ITEM(24)
                    else if (HitTestFinanceItem(X, Y, 18, Self) != 0)
                        PRESS_ITEM(18)
                    else if (HitTestFinanceItem(X, Y, 19, Self) != 0)
                        PRESS_ITEM(19)
                    else if (HitTestFinanceItem(X, Y, 20, Self) != 0)
                        PRESS_ITEM(20)
                    else if (HitTestFinanceItem(X, Y, 21, Self) != 0)
                        PRESS_ITEM(21)
            }
    }
}
#pragma option -O
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0820 */
/* Delphi TGeldmenuform.UeberschriftImageMouseDown; shortened because Borland keeps 32 significant characters */
void TGeldmenuform__UeberschriftDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                     TFinanceWindowState *Self)
{
    if (Button == 0 && HitTestFinanceItem(X, Y, 5, Self) != 0) { /* mbLeft */
        Self->PressedButton = 5;
        DrawFinancePressedItem(5, Self);
        TControl__Refresh(Self->Heading);
        PlaySoundEffect(8);
    }
    if (HitTestFinanceItem(X, Y, 6, Self) != 0) {
        Self->PressedButton = 6;
        GetCursorPos(&Self->DragOffset);
        Self->DragOffset.X = Self->DragOffset.X - FinanceMenuFormPtr->Form.Left;
        Self->DragOffset.Y = Self->DragOffset.Y - FinanceMenuFormPtr->Form.Top;
        TControl__SetHeight(16, FinanceMenuFormPtr);
        Self->TitleDoubleClick = (Shift & 0x40) != 0;
    }
} /* FinanceTitleDoubleClick := ssDouble in Shift */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e08e0 */
/* Delphi TGeldmenuform.UeberschriftImageMouseMove; shortened because Borland keeps 32 significant characters */
void TGeldmenuform__UeberschriftMove(TObject Sender, uint8_t Shift, int X, int Y, TFinanceWindowState *Self)
{
    if (Self->PressedButton == 6 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&Self->DragPosition);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->DragPosition.X - Self->DragOffset.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->DragPosition.Y - Self->DragOffset.Y))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e096d */
/* Delphi TGeldmenuform.UeberschriftImageMouseUp; shortened because Borland keeps 32 significant characters */
void TGeldmenuform__UeberschriftUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                   TFinanceWindowState *Self)
{
    if (Button == 0 && Self->PressedButton == 5) {
        RestoreFinanceReleasedItem(5, Self);
        TControl__Refresh(Self->Heading);
        PlaySoundEffect(10);
        if (HitTestFinanceItem(X, Y, 5, Self) != 0)
            CloseFinanceWindow(FinanceMenuFormPtr);
    }
    if (Self->PressedButton == 6 && Self->TitleDoubleClick == 0)
        TControl__SetHeight(Self->ItemBounds[0].Bottom + 1, FinanceMenuFormPtr);
    Self->PressedButton = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e09f7 */
/* FRAME 2 */
void TGeldmenuform__MenuImageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                       TFinanceWindowState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (VMT_METHOD(TPointerMethod, Self->MenuButton.Control, 0x1C)(
                X, Y, *(TObject *)&Self->Menu, &Self->MenuButton)) /* FinanceMenuButton.HandleMouseDown(MenuImage) */
            TControl__Refresh(Self->Menu);
        else if (HitTestFinanceItem(X, Y, 15, Self) != 0) {
            Self->PressedButton = 15;
            DrawFinancePressedItem(15, Self);
            TControl__Refresh(Self->Menu);
            PlaySoundEffect(8);
        } else {
            struct {
                uint8_t Pad;
                int8_t ItemIndex;
            } L; /* Delphi frame: ItemIndex [bp-1] */
            for (L.ItemIndex = 9;; L.ItemIndex++) {
                if (HitTestFinanceItem(X, Y, L.ItemIndex, Self) != 0 &&
                    FinanceModeByItem[L.ItemIndex] != Self->ViewMode) {
                    SetFinanceViewMode(FinanceModeByItem[L.ItemIndex], Self);
                    PlaySoundEffect(9);
                }
                if (L.ItemIndex == 14)
                    break;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0ad5 */
/* FRAME 2 */
void TGeldmenuform__MenuImageMouseMove(TObject Sender, uint8_t Shift, int X, int Y, void *Self)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0add */
void TGeldmenuform__MenuImageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                     TFinanceWindowState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (VMT_METHOD(TPointerMethod, Self->MenuButton.Control, 0x20)(
                X, Y, *(TObject *)&Self->Menu, &Self->MenuButton)) /* FinanceMenuButton.HandleMouseUp(MenuImage) */
            TControl__Refresh(Self->Menu);
        else if (Self->PressedButton == 15) {
            RestoreFinanceReleasedItem(15, Self);
            TControl__Refresh(Self->Menu);
            PlaySoundEffect(10);
            if (HitTestFinanceItem(X, Y, 15, Self) != 0)
                CloseFinanceWindow(FinanceMenuFormPtr);
        }
        Self->PressedButton = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0b76 */
/* FRAME 4 */
void *SelectFinanceItemImage(int8_t ItemIndex, TFinanceWindowState *Window)
{
    void *Result;
    if (IN_RANGE(ItemIndex, 17, 117))
        Result = Window->Image;
    else if (IN_RANGE(ItemIndex, 8, 16))
        Result = Window->Menu;
    else if (IN_RANGE(ItemIndex, 4, 7))
        Result = Window->Heading;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0c8b */
uint16_t GetFinanceItemImageDC(uint8_t ItemIndex, void *Window)
{
    uint16_t Result;
    Result = TCanvas__GetHandle(TImage__GetCanvas(SelectFinanceItemImage(ItemIndex, Window)));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0cbd */
uint16_t GetFinanceItemBackgroundDC(uint8_t ItemIndex, void *Window)
{
    uint16_t Result;
    Result = TCanvas__GetHandle(TBitmap__GetCanvas(TFinanceBackgroundBitmapView__SelectBitmap(ItemIndex, Window)));
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1100 */
void RestoreFinanceReleasedItem(uint8_t ItemIndex, TFinanceWindowState *Window)
{
    RestoreFinanceItemBackground(ItemIndex, Window);
    _AL = ItemIndex;
    if (_AL == 23)
        DrawFinanceText(32, 9, Window->WindowLabels + 0x400, Window);
    else if (_AL == 24)
        DrawFinanceText(33, 9, Window->WindowLabels + 0x500, Window);
    else if (_AL == 15)
        DrawFinanceText(16, 9, Window->CloseLabelBank, Window);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1345 */
/* FRAME 16 */
int32_t SumRecentFinanceHistory(uint8_t SeriesIndex, TFinanceWindowState *Window)
{
    int32_t Result;
    struct {
        int32_t Total;
        uint8_t Unused, SampleIndex;
    } L;
    TFinanceHistory *With; /* with Window->HistoryGraphs[4] */
    uint8_t LastSample;
    With = &Window->HistoryGraphs[4 - 2];
    L.Total = 0;
    LastSample = MinInt32((uint16_t)With->Count, 12);
    L.SampleIndex = 1;
    if (L.SampleIndex <= LastSample) {
        for (;; L.SampleIndex++) {
            _SI = SeriesIndex << 2;
            _CX = L.SampleIndex;
            _DX = With->First;
            L.Total = LONG_SUM(
                L.Total, *(int32_t *)((uint8_t *)With->Rows[(With->Count + (int)_DX - (int)_CX) % 120] + _SI - 4));
            if (L.SampleIndex == LastSample)
                break;
        }
    }
    Result = L.Total;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e13f1 */
int32_t GetFinanceAccountValue(int8_t AccountIndex, TFinanceWindowState *Window)
{
    int32_t Result;
    Result = ACCOUNT_VALUE(Window, AccountIndex);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1419 */
void AddFinanceAccountValue(int8_t AccountIndex, int32_t Amount, TFinanceWindowState *Window)
{
    ACCOUNT_VALUE(Window, AccountIndex) = ACCOUNT_VALUE(Window, AccountIndex) + Amount;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1452 */
/* FRAME 2 */
void RefreshFinanceAccountTotals(TFinanceWindowState *Window)
{
    int8_t AccountIndex;
    ACCOUNT_VALUE(Window, PERIOD_TOTAL_ACCOUNT) = 0;
    for (AccountIndex = FIRST_PERIOD_ACCOUNT;; AccountIndex++) {
        ACCOUNT_VALUE(Window, PERIOD_TOTAL_ACCOUNT) =
            ACCOUNT_VALUE(Window, AccountIndex) + ACCOUNT_VALUE(Window, PERIOD_TOTAL_ACCOUNT);
        if (AccountIndex == LAST_PERIOD_ACCOUNT)
            break;
    }
    RefreshFinanceAccountSummary(Window);
    RedrawFinanceWindow(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e14b4 */
/* FRAME 4 */
void DrawFinanceGraphPoint(uint8_t ColorIndex, uint16_t X, uint16_t Y, TFinanceWindowState *Window)
{
    uint16_t DestinationDC, SourceDC;
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[0])); /* Bitmaps[FinanceGraphColorsBitmap] */
    BitBlt(DestinationDC, X, Y, 2, 2, SourceDC, (ColorIndex - 1) * 2, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1eeb */
void RedrawFinanceWindow(TFinanceWindowState *Window)
{
    HideFinanceValueControls(Window);
    RestoreFinanceItemBackground(17, Window);
    DrawFinanceViewLabels(Window);
    DrawFinanceAccountValues(Window);
    DrawFinanceHistoryGraphs(Window);
    RefreshFinanceValueCaptions(Window);
    TControl__Refresh(Window->Image);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1f3f */
void DrawFinanceHeading(TFinanceWindowState *Window)
{
    RestoreFinanceItemBackground(4, Window);
    DrawFinanceText(7, 3, CommonCaptionsPtr[14], Window);
    TControl__Refresh(Window->Image);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e20e7 */
void SetFinanceViewMode(uint8_t Mode, TFinanceWindowState *Window)
{
    Window->ViewMode = Mode;
    RedrawFinanceWindow(Window);
    DrawFinanceMenuSelection(Window);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e210a */
/* the current sample of Actor's series */
#define SAMPLE                                                                                                         \
    (*(int32_t *)(_SI = ActorIndex << 2,                                                                               \
                  (uint8_t *)With->Rows[RIGHT_FIRST(_DX, With->First, +, With->Count) % 120] + _SI - 4))
#define ADVANCE_SAMPLE                                                                                                 \
    if (With->Count < 120)                                                                                             \
        With->Count++;                                                                                                 \
    else                                                                                                               \
        With->First = (With->First + 1) % 120
/* a scale around zero */
#define WIDEN_SCALE                                                                                                    \
    With->MaxValue = MaxInt32(SAMPLE, With->MaxValue);                                                                 \
    With->MinValue = MinInt32(SAMPLE, With->MinValue);                                                                 \
    With->MaxValue = MaxInt32(-With->MinValue, With->MaxValue);                                                        \
    With->MinValue = MinInt32(With->MinValue, -With->MaxValue)
/* FRAME 8 */
void RecordFinanceHistorySample(TFinanceWindowState *Window)
{
    uint8_t ActorIndex;
    TFinanceHistory *With; /* with Window->HistoryGraphs^[K] */
    uint8_t LastActor;
    /* HistoryGraphs^[2]: the balances without the loans */
    With = &Window->HistoryGraphs[0];
    LastActor = ActorCountBytes[1];
    ActorIndex = 1;
    if (ActorIndex <= LastActor) {
        for (;; ActorIndex++) {
            LONG_STORE(LONG_DIFFERENCE(GetActorLoanBalance(ActorIndex), GetActorBalance(ActorIndex)), &SAMPLE);
            WIDEN_SCALE;
            if (ActorIndex == LastActor)
                break;
        }
    }
    ADVANCE_SAMPLE;
    /* [3]: the net worths */
    With = &Window->HistoryGraphs[1];
    LastActor = ActorCountBytes[1];
    ActorIndex = 1;
    if (ActorIndex <= LastActor) {
        for (;; ActorIndex++) {
            LONG_STORE(ComputeActorNetWorth(ActorIndex), &SAMPLE);
            WIDEN_SCALE;
            if (ActorIndex == LastActor)
                break;
        }
    }
    ADVANCE_SAMPLE;
    /* [4]: the class zero counts, under an even maximum */
    With = &Window->HistoryGraphs[2];
    LastActor = ActorCountBytes[1];
    ActorIndex = 1;
    if (ActorIndex <= LastActor) {
        for (;; ActorIndex++) {
            LONG_STORE(GetActorClassZeroCount(ActorIndex), &SAMPLE);
            With->MaxValue = LONG_PRODUCT(2, (MaxInt32(SAMPLE, With->MaxValue) + 1) / 2);
            if (ActorIndex == LastActor)
                break;
        }
    }
    ADVANCE_SAMPLE;
    /* [5]: the ratings */
    With = &Window->HistoryGraphs[3];
    LastActor = ActorCountBytes[1];
    ActorIndex = 1;
    if (ActorIndex <= LastActor) {
        for (;; ActorIndex++) {
            LONG_STORE((uint16_t)ActorStatusPtr->Ratings[ActorIndex - 1], &SAMPLE);
            if (ActorIndex == LastActor)
                break;
        }
    }
    ADVANCE_SAMPLE;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2617 */
/* FRAME 2 */
void RefreshFinanceTotalsIfVisible(TFinanceWindowState *Window)
{
    if (Window->Form.Height > 0)
        RefreshFinanceAccountTotals(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2630 */
/* FRAME 2 */
void RefreshFinanceSelection(TFinanceWindowState *Window)
{
    if (Window->Form.Height > 0)
        RefreshFinanceAccountTotals(Window);
    DrawFinanceMenuSelection(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2653 */
/* FRAME 2 */
void ClearFinanceAccountValues(TFinanceWindowState *Window)
{
    int8_t PreviousIndex, CurrentIndex;
    PreviousIndex = 0x52;
    CurrentIndex = 0x5F;
    for (;;) {
        if (PreviousIndex > 0x5E)
            break;
        ACCOUNT_VALUE(Window, PreviousIndex) = 0;
        ACCOUNT_VALUE(Window, CurrentIndex) = 0;
        PreviousIndex++;
        CurrentIndex++;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e269d */
/* FRAME 2 */
void RollFinanceAccountValues(TFinanceWindowState *Window)
{
    int8_t PreviousIndex, CurrentIndex;
    RefreshFinanceAccountTotals(Window);
    PreviousIndex = FIRST_FINANCE_ACCOUNT;
    CurrentIndex = FIRST_PERIOD_ACCOUNT;
    for (;;) {
        if (PreviousIndex > PREVIOUS_TOTAL_ACCOUNT)
            break;
        ACCOUNT_VALUE(Window, PreviousIndex) = ACCOUNT_VALUE(Window, CurrentIndex);
        ACCOUNT_VALUE(Window, CurrentIndex) = 0;
        PreviousIndex++;
        CurrentIndex++;
    }
    RefreshFinanceTotalsIfVisible(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2ab8 */
void RefreshFinanceAccountSummary(TFinanceWindowState *Window)
{
    ACCOUNT_VALUE(Window, 0x6C) = GetActorBalance(1);
    ACCOUNT_VALUE(Window, 0x6D) = -GetActorLoanBalance(1);
    ACCOUNT_VALUE(Window, 0x6E) = LONG_DIFFERENCE(GetActorLoanBalance(1), GetActorBalance(1));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2b11 */
void OpenFinanceView(uint8_t Mode, TFinanceWindowState *Window)
{
    _AL = Mode;
    if (_AL != Window->ViewMode)
        SetFinanceViewMode(Mode, Window);
    ShowFinanceWindow(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2b3a */
void ShowFinanceWindow(TFinanceWindowState *Window)
{
    HideInfoBox(InfoBoxFormPtr);
    TControl__SetEnabled(1, Window);
    Window->SavedMainMenuItemIndex = MainMenuItemIndex;
    Window->PressedButton = 17;
    RefreshFinanceAccountTotals(Window);
    TControl__BringToFront(Window);
    TControl__SetHeight(Window->ItemBounds[0].Bottom - 1, Window);
    PlaySoundEffect(13);
    if (Window->ViewMode == 1)
        PlaySoundEffect(37);
    else
        PlaySoundEffect(13);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2bb4 */
void CloseFinanceWindow(void *Window)
{
    PlaySoundEffect(14);
    DeactivateModeButton(4);
    TControl__SetHeight(0, Window);
    TControl__BringToFront(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e38d2 */
/* FRAME 2 */
void ReleaseFinanceWindowResources(TFinanceWindowState *Window)
{
    TForm__Hide(Window);
    FreeMem(*(TObject *)&Window->CloseLabelBank, 0x100);
    FreeMem(*(TObject *)&Window->WindowLabels, 0x1900);
    FreeMem(*(TObject *)&Window->ItemBounds, 0x3B0);
    FreeMem(*(TObject *)&Window->HistoryGraphs, 0x3C28);
    TObject__Free(Window->Bitmaps[0]);
    TObject__Free(Window->Bitmaps[1]);
    TObject__Free(Window->Bitmaps[2]);
    TObject__Free(Window->Bitmaps[3]);
    TObject__Free(Window->Bitmaps[6]);
    TObject__Free(Window->Bitmaps[7]);
    TObject__Free(Window->Bitmaps[8]);
    TObject__Free(Window->Bitmaps[9]);
    TObject__Free(Window->Bitmaps[10]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e3b27 */
void WriteFinanceWindowState(void *Stream, TFinanceWindowState *Window)
{
    BlockWrite(Stream, &Window->ViewMode, 1, 0);
    BlockWrite(Stream, Window->AccountValues, sizeof Window->AccountValues, 0);
    BlockWrite(Stream, &Window->PressedButton, 1, 0);
    BlockWrite(Stream, &Window->DragOffset, 4, 0);
    BlockWrite(Stream, &Window->DragPosition, 4, 0);
    BlockWrite(Stream, &Window->SavedMainMenuItemIndex, 1, 0);
    BlockWrite(Stream, &Window->TitleDoubleClick, 1, 0);
    BlockWrite(Stream, Window->HistoryGraphs, 0x3C28, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e3bf8 */
void ReadFinanceWindowState(void *Stream, TFinanceWindowState *Window)
{
    BlockRead(Stream, &Window->ViewMode, 1, 0);
    BlockRead(Stream, Window->AccountValues, sizeof Window->AccountValues, 0);
    BlockRead(Stream, &Window->PressedButton, 1, 0);
    BlockRead(Stream, &Window->DragOffset, 4, 0);
    BlockRead(Stream, &Window->DragPosition, 4, 0);
    BlockRead(Stream, &Window->SavedMainMenuItemIndex, 1, 0);
    BlockRead(Stream, &Window->TitleDoubleClick, 1, 0);
    BlockRead(Stream, Window->HistoryGraphs, 0x3C28, 0);
}
#endif
