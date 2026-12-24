/* GELDMENU.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "game/accounting.h"
#include "render/graphics.h"
#include "ui/info_box.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "ui/top_menu.h"
#include "render/bitmap_controls.h"
#include "game/world_objects.h"
#include "game/construction.h"
#include "ui/finance_menu.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e01e8 */
void TFinanceMenuButton__Activate(void *Self)
{
    ShowMenu(MenuWindowOffset);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e01fc */
/* FRAME 256 */
void TFinanceValueToggle__Activate(TBitmapToggle *Self)
{
    uint8_t Temp[256];
    EndingFinanceColorState[2] = Self->Selected;
    PStrStore((FormatScaledInteger(Temp, ComputeSelectedPropertyValueCharge()),
               PStrCat(Temp, CODE_LITERAL(0x01FA)), /* _ */
               PStrCat(Temp, CommonCaptionsPtr[5]), Temp),
              FinanceMenuFormPtr->ValueCaption.Text, 255);
    VMT_METHOD(TRestoreMethod, FinanceMenuFormPtr->ValueCaption.Control, VMT_RESTORE_BACKGROUND)
    (*(TObject *)&FinanceMenuFormPtr->Image, &FinanceMenuFormPtr->Bitmaps[1], /* FinanceMode0Bitmap */
     &FinanceMenuFormPtr->ValueCaption);
    VMT_METHOD(TDrawMethod, FinanceMenuFormPtr->ValueCaption.Control, VMT_DRAW)
    (*(TObject *)&FinanceMenuFormPtr->Image, &FinanceMenuFormPtr->ValueCaption);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e04d3 */
#define RELEASE_ITEM(ItemIndex, Action)                                                                                \
    {                                                                                                                  \
        RestoreFinanceReleasedItem(ItemIndex, Self);                                                                   \
        if (HitTestFinanceItem(X, Y, ItemIndex, Self) != 0) {                                                          \
            Action;                                                                                                    \
        }                                                                                                              \
        TControl__Refresh(Self->Image);                                                                                \
        PlaySoundEffect(10);                                                                                           \
    }
#define SHOW_LOAN_CHANGE()                                                                                             \
    RefreshFinanceAccountSummary(Self);                                                                                \
    DrawFinanceAccountValues(Self)
#define SET_RENOVATION_PERIOD(Period)                                                                                  \
    RenovationPeriods[0] = Period;                                                                                     \
    DrawFinanceText(27, 5, RenovationCaptionsPtr[RenovationPeriods[0]], Self)
#define SET_ADVERTISING_LEVEL(Level)                                                                                   \
    ActorStatusPtr->AdvertisingLevels[0] = (uint8_t)Level;                                                             \
    DrawFinanceText(25, 5, AdvertisingCaptionsPtr[ActorStatusPtr->AdvertisingLevels[0]], Self);                        \
    DrawFinanceText(26, 4,                                                                                             \
                    (FormatScaledInteger(L.Temp, ComputeActorCompanyCharge(PLAYER)),                                   \
                     PStrCat(L.Temp, CODE_LITERAL(0x4D1)), /* a space */                                               \
                     PStrCat(L.Temp, CommonCaptionsPtr[5]), L.Temp),                                                   \
                    Self)
/* FRAME 256 */
void TGeldmenuform__BildimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                     TFinanceWindowState *Self)
{
    struct {
        uint8_t Temp[256];
    } L;
    if (Button == 0) {            /* mbLeft */
        switch (Self->ViewMode) { /* a one-label case as in Delphi */
            case 0:
                if (Self->PressedButton == 23)
                    RELEASE_ITEM(23, TryTakeActorLoan(AILoanStep, PLAYER); SHOW_LOAN_CHANGE())
                else if (Self->PressedButton == 24)
                    RELEASE_ITEM(24, TryRepayActorLoan(AILoanStep, PLAYER); SHOW_LOAN_CHANGE())
                else if (Self->PressedButton == 18)
                    RELEASE_ITEM(18, SET_RENOVATION_PERIOD(RenovationNextPeriod[RenovationPeriods[0]]))
                else if (Self->PressedButton == 19)
                    RELEASE_ITEM(19, SET_RENOVATION_PERIOD(RenovationPreviousPeriod[RenovationPeriods[0]]))
                else if (Self->PressedButton == 20)
                    RELEASE_ITEM(20, SET_ADVERTISING_LEVEL(MaxInt32(0, (int)ActorStatusPtr->AdvertisingLevels[0] - 1)))
                else if (Self->PressedButton == 21)
                    RELEASE_ITEM(21, SET_ADVERTISING_LEVEL(MinInt32(7, (int)ActorStatusPtr->AdvertisingLevels[0] + 1)))
        }
        Self->PressedButton = 0;
    }
}
#endif
#pragma option -O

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
        if (VMT_METHOD(TPointerMethod, Self->MenuButton.Control, VMT_MOUSE_DOWN)(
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
        if (VMT_METHOD(TPointerMethod, Self->MenuButton.Control, VMT_MOUSE_UP)(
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
/* ADDRESS: MAIN 0x000e0be5 */
/* the unscrolled picture behind an item; undefined for items below 4, as in the original */
/* FRAME 4 */
void *TFinanceBackgroundBitmapView__SelectBitmap(int8_t ItemIndex, TFinanceWindowState *Self)
{
    void *Result;
    if (IN_RANGE(ItemIndex, 17, 117)) {
        _AL = Self->ViewMode;
        if (_AL == 0)
            Result = Self->Bitmaps[1];
        else if (_AL == 1)
            Result = Self->Bitmaps[2];
        else
            Result = Self->Bitmaps[3];
    } else if (IN_RANGE(ItemIndex, 8, 16))
        Result = Self->Bitmaps[4];
    else if (IN_RANGE(ItemIndex, 4, 7))
        Result = Self->Bitmaps[5];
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
uint16_t GetFinanceItemBackgroundDC(uint8_t ItemIndex, TFinanceWindowState *Window)
{
    uint16_t Result;
    Result = TCanvas__GetHandle(TBitmap__GetCanvas(TFinanceBackgroundBitmapView__SelectBitmap(ItemIndex, Window)));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0cef */
/* FRAME 4 */
void RestoreFinanceItemBackground(int8_t ItemIndex, TFinanceWindowState *Window)
{
    struct {
        uint16_t DestinationDC, SourceDC;
    } L;
    L.SourceDC = GetFinanceItemBackgroundDC(ItemIndex, Window);
    L.DestinationDC = GetFinanceItemImageDC(ItemIndex, Window);
    BitBlt(L.DestinationDC, Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top,
           EXTENT(Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Right),
           EXTENT(Window->ItemBounds[ItemIndex].Top, Window->ItemBounds[ItemIndex].Bottom), L.SourceDC,
           Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top, SRCCOPY);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0dea */
/* Style: 0 and 4 to 7 write a number; 4 to 7 first restore the background under it. */
#define TEXT_BOUNDS Window->ItemBounds[ItemIndex]
#define DRAW_ITEM_TEXT(Font, X, Y, Alignment)                                                                          \
    DrawBitmapText(L.Image, Font, X, Y, EXTENT(TEXT_BOUNDS.Left, TEXT_BOUNDS.Right), 0, Alignment, L.Text)
/* FRAME 260 */
void DrawFinanceText(int8_t ItemIndex, int8_t Style, uint8_t *TextArg, TFinanceWindowState *Window)
{
    struct {
        TObject Image;
        uint8_t Text[256];
    } L;
    StrParam(L.Text, TextArg);
    _AL = Style;
    if (_AL == 4 || _AL == 7 || _AL == 5 || _AL == 6)
        RestoreFinanceItemBackground(ItemIndex, Window);
    *(void **)&L.Image = SelectFinanceItemImage(ItemIndex, Window);
    switch (Style) {
        case 2:
        case 6:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 0);
            ARM_ENDS();
            break;
        case 1:
        case 5:
        case 9:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 1);
            ARM_ENDS();
            break;
        case 3:
            DRAW_ITEM_TEXT(1, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 1);
            ARM_ENDS();
            break;
        case 0:
        case 4:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 2);
            ARM_ENDS();
            break;
        case 7:
            DRAW_ITEM_TEXT(11, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 2);
            ARM_ENDS();
            break;
        case 8:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left + 1, TEXT_BOUNDS.Top + 1, 1);
    }
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1178 */
/* FRAME 4 */
void DrawFinancePressedItem(int8_t ItemIndex, TFinanceWindowState *Window)
{
    struct {
        uint16_t DestinationDC, SourceDC;
    } L;
    L.DestinationDC = GetFinanceItemImageDC(ItemIndex, Window);
    _AL = ItemIndex;
    if (_AL == 5)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
    else if (_AL == 23 || _AL == 24)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[FINANCE_PRESSED_LOAN_BITMAP]));
    else if (_AL == 20 || _AL == 18)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[8]));
    else if (_AL == 21 || _AL == 19)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[10]));
    else if (_AL == 15)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[FINANCE_PRESSED_CLOSE_BITMAP]));
    BitBlt(L.DestinationDC, Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top,
           EXTENT(Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Right),
           EXTENT(Window->ItemBounds[ItemIndex].Top, Window->ItemBounds[ItemIndex].Bottom), L.SourceDC, 0, 0, SRCCOPY);
    _AL = ItemIndex;
    if (_AL == 23)
        DrawFinanceText(32, 8, Window->WindowLabels + 0x400, Window);
    else if (_AL == 24)
        DrawFinanceText(33, 8, Window->WindowLabels + 0x500, Window);
    else if (_AL == 15)
        DrawFinanceText(16, 8, Window->CloseLabelBank, Window);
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
    const TFinanceHistory *With; /* with Window->HistoryGraphs[4] */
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
    BitBlt(DestinationDC, X, Y, 2, 2, SourceDC, (ColorIndex - 1) * 2, 0, SRCCOPY);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e151b */
/* FRAME 32 */
void DrawFinanceGraphLine(uint8_t ColorIndex, int X1, int Y1, int X2, int Y2, TFinanceWindowState *Window)
{
    struct {
        int Last;
        double Delta, Interpolated, Step;
        int SwapCoordinate, Coordinate;
    } L;
    if (RIGHT_FIRST(_CX, INT_ABS(Y1 - Y2), >, INT_ABS(X1 - X2))) {
        if (Y1 > Y2) {
            L.SwapCoordinate = Y1;
            Y1 = Y2;
            Y2 = L.SwapCoordinate;
            L.SwapCoordinate = X1;
            X1 = X2;
            X2 = L.SwapCoordinate;
        }
        L.Delta = (int32_t)(X2 - X1);
        L.Step = L.Delta / (int32_t)(Y2 - Y1);
        L.Interpolated = X1;
        DrawFinanceGraphPoint(ColorIndex, X1, Y1, Window);
        L.Last = Y2;
        _AX = Y1 + 1;
        if ((int)_AX <= L.Last)
            for (L.Coordinate = _AX;; L.Coordinate++) {
                L.Interpolated = L.Interpolated + L.Step;
                DrawFinanceGraphPoint(ColorIndex, (int)ROUND(L.Interpolated), L.Coordinate, Window);
                if (L.Coordinate == L.Last)
                    break;
            }
    } else {
        L.Delta = (int32_t)(Y2 - Y1);
        L.Step = L.Delta / (int32_t)(X2 - X1);
        L.Interpolated = Y1;
        DrawFinanceGraphPoint(ColorIndex, X1, Y1, Window);
        L.Last = X2;
        _AX = X1 + 1;
        if ((int)_AX <= L.Last)
            for (L.Coordinate = _AX;; L.Coordinate++) {
                L.Interpolated = L.Interpolated + L.Step;
                DrawFinanceGraphPoint(ColorIndex, L.Coordinate, (int)ROUND(L.Interpolated), Window);
                if (L.Coordinate == L.Last)
                    break;
            }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e16b7 */
/* STRING RESULT */ extern void GetEarlierCalendarMonthName(uint8_t *Result, int32_t Months, void *Calendar);
/* STRING RESULT */ extern void FormatEarlierCalendarYear(uint8_t *Result, int32_t Years, void *Calendar);
/* STRING RESULT */ extern void GetCalendarMonthName(uint8_t *Result, void *Calendar);
/* STRING RESULT */ extern void FormatCalendarYear(uint8_t *Result, void *Calendar);
#define GRAPH_BOUNDS (Window->ItemBounds[111])
/* the graph's X at sample Number, and its Y for the history row at Sample */
#define GRAPH_X(Number)                                                                                                \
    (int)LONG_SUM(LONG_QUOTIENT(L.With->Count - 1, LONG_PRODUCT(L.Width, Number)), (int32_t)GRAPH_BOUNDS.Left)
#define GRAPH_Y(Sample) (int)ROUND((L.With->Rows[(int)((Sample) % 120)] - 1)[(int)L.Series] * L.Scale + L.Origin)
#define DRAW_AMOUNT(Item, Amount)                                                                                      \
    DrawFinanceText(Item, 2,                                                                                           \
                    (FormatScaledInteger(L.Shared.Text.First, Amount),                                                 \
                     PStrCat(L.Shared.Text.First, CODE_LITERAL(0x16B5)), /* _ */                                       \
                     PStrCat(L.Shared.Text.First, CommonCaptionsPtr[5]), L.Shared.Text.First),                         \
                    Window)
#define DRAW_NUMBER(Item, Amount)                                                                                      \
    DrawFinanceText(Item, 0, (IntToStr(L.Shared.Text.First, Amount), L.Shared.Text.First), Window)
/* FRAME 568 */
void DrawFinanceHistoryGraphs(TFinanceWindowState *Window)
{
    struct {
        union {
            struct {
                uint8_t Second[256], First[256];
            } Text;
            struct {
                uint8_t Unused[506];
                int32_t Last;
            } Loop;
            struct {
                uint8_t Unused[508];
                int32_t Difference;
            } Wide;
        } Shared;
        TFinanceHistory *With; /* with Window->HistoryGraphs^[ViewMode] */
        int32_t Sample, Series, Width;
        double Top, Bottom, Span, Origin, Scale;
    } L;
    _AL = Window->ViewMode;
    if (_AL >= 2 && _AL <= 5) {
        L.With = &(Window->HistoryGraphs - 2)[(int8_t)Window->ViewMode];
        L.Shared.Wide.Difference = LONG_DIFFERENCE(L.With->MinValue / 2, L.With->MaxValue / 2);
        L.Span = L.Shared.Wide.Difference;
        if (L.Span != CODE_SINGLE(0x16AB, 0)) {
            L.Shared.Loop.Last = GRAPH_BOUNDS.Bottom - 1;
            L.Bottom = L.Shared.Loop.Last;
            L.Top = GRAPH_BOUNDS.Top;
            L.Scale = (L.Top - L.Bottom) / L.Span / CODE_SINGLE(0x16AF, 2);
            L.Origin = (L.With->MaxValue * L.Bottom - L.With->MinValue * L.Top) / L.Span / CODE_SINGLE(0x16AF, 2);
            L.Width = GRAPH_BOUNDS.Right - 1 - GRAPH_BOUNDS.Left;
            L.Series = (uint16_t)ActorCountBytes[1];
            if (L.Series >= 1)
                for (;; L.Series--) {
                    L.Shared.Loop.Last = L.With->Count - 1;
                    L.Sample = 1;
                    if (L.Sample <= L.Shared.Loop.Last)
                        for (;; L.Sample++) {
                            DrawFinanceGraphLine(
                                OwnerPaletteIndices[(int)L.Series], GRAPH_X(LONG_DIFFERENCE(1, L.Sample)),
                                GRAPH_Y(LONG_DIFFERENCE(1, (int32_t)(uint16_t)L.With->First + L.Sample)),
                                GRAPH_X(L.Sample), GRAPH_Y((int32_t)(uint16_t)L.With->First + L.Sample), Window);
                            if (L.Sample == L.Shared.Loop.Last)
                                break;
                        }
                    if (L.Series == 1)
                        break;
                }
        }
        DrawFinanceText(
            116, 2,
            (GetEarlierCalendarMonthName(L.Shared.Text.First, 120, GameCalendar),
             PStrCat(L.Shared.Text.First, CODE_LITERAL(0x16B3)), /* a space */
             PStrCat(L.Shared.Text.First,
                     (FormatEarlierCalendarYear(L.Shared.Text.Second, 10, GameCalendar), L.Shared.Text.Second)),
             L.Shared.Text.First),
            Window);
        DrawFinanceText(117, 0,
                        (GetCalendarMonthName(L.Shared.Text.First, GameCalendar),
                         PStrCat(L.Shared.Text.First, CODE_LITERAL(0x16B3)), /* a space */
                         PStrCat(L.Shared.Text.First,
                                 (FormatCalendarYear(L.Shared.Text.Second, GameCalendar), L.Shared.Text.Second)),
                         L.Shared.Text.First),
                        Window);
        _AL = Window->ViewMode;
        if (_AL == 2 || _AL == 3) {
            DRAW_AMOUNT(113, L.With->MaxValue);
            DRAW_AMOUNT(114, (L.With->MaxValue + L.With->MinValue) / 2);
            DRAW_AMOUNT(115, L.With->MinValue);
        } else if (_AL == 4 || _AL == 5) {
            DRAW_NUMBER(113, L.With->MaxValue);
            DRAW_NUMBER(114, (L.With->MaxValue + L.With->MinValue) / 2);
            DRAW_NUMBER(115, L.With->MinValue);
        }
    }
}
#undef GRAPH_BOUNDS
#undef GRAPH_X
#undef GRAPH_Y
#undef DRAW_AMOUNT
#undef DRAW_NUMBER
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1ba5 */
#define HIDE_CONTROL(Name, Background)                                                                                 \
    if (Window->Name.Enabled != 0)                                                                                     \
        VMT_METHOD(TRestoreMethod, Window->Name, VMT_DISABLE)                                                          \
    (*(TObject *)&Window->Image, &Window->Bitmaps[Background], &Window->Name)
#define HIDE_VALUE_CONTROLS(Background)                                                                                \
    HIDE_CONTROL(ValueToggle.Label.Control, Background);                                                               \
    HIDE_CONTROL(PrimaryCaption.Control, Background);                                                                  \
    HIDE_CONTROL(SecondaryCaption.Control, Background);                                                                \
    HIDE_CONTROL(ValueCaption.Control, Background)
void HideFinanceValueControls(TFinanceWindowState *Window)
{
    _AL = Window->ViewMode;
    if (_AL == 0)
        ;
    else if (_AL == 1) {
        HIDE_VALUE_CONTROLS(FINANCE_MODE_1_BITMAP);
    } else {
        HIDE_VALUE_CONTROLS(FINANCE_OTHER_MODE_BITMAP);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1d1f */
#define DRAW_CONTROL(Name)                                                                                             \
    if (Window->Name.Enabled == 0)                                                                                     \
        VMT_METHOD(TDrawMethod, Window->Name, VMT_ENABLE)(*(TObject *)&Window->Image, &Window->Name);                  \
    VMT_METHOD(TRestoreMethod, Window->Name, VMT_RESTORE_BACKGROUND)                                                   \
    (*(TObject *)&Window->Image, &Window->Bitmaps[FINANCE_MODE_0_BITMAP], &Window->Name);                              \
    VMT_METHOD(TDrawMethod, Window->Name, VMT_DRAW)(*(TObject *)&Window->Image, &Window->Name)
/* FRAME 256 */
void RefreshFinanceValueCaptions(TFinanceWindowState *Window)
{
    uint8_t Temp[256];
    switch (Window->ViewMode) { /* a one-label case as in Delphi */
        case 0:
            DRAW_CONTROL(ValueToggle.Label.Control);
            DRAW_CONTROL(PrimaryCaption.Control);
            DRAW_CONTROL(SecondaryCaption.Control);
            PStrStore((FormatScaledInteger(Temp, ComputeSelectedPropertyValueCharge()),
                       PStrCat(Temp, CODE_LITERAL(0x1D1D)), /* _ */
                       PStrCat(Temp, CommonCaptionsPtr[5]), Temp),
                      Window->ValueCaption.Text, 255);
            DRAW_CONTROL(ValueCaption.Control);
    }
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
/* ADDRESS: MAIN 0x000e1f79 */
/* FRAME 6 */
void DrawFinanceMenuSelection(TFinanceWindowState *Window)
{
    struct {
        uint8_t Unused;
        int8_t SelectedItemIndex;
        uint16_t DestinationDC, SourceDC;
    } L;
    RestoreFinanceItemBackground(8, Window);
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[FINANCE_PRESSED_MENU_BITMAP]));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Window->Menu));
    L.SelectedItemIndex = FinanceSelectedItems[(int8_t)Window->ViewMode];
    BitBlt(L.DestinationDC, Window->ItemBounds[L.SelectedItemIndex].Left, Window->ItemBounds[L.SelectedItemIndex].Top,
           EXTENT(Window->ItemBounds[L.SelectedItemIndex].Left, Window->ItemBounds[L.SelectedItemIndex].Right),
           EXTENT(Window->ItemBounds[L.SelectedItemIndex].Top, Window->ItemBounds[L.SelectedItemIndex].Bottom),
           L.SourceDC, Window->ItemBounds[L.SelectedItemIndex].Left - Window->ItemBounds[9].Left,
           Window->ItemBounds[L.SelectedItemIndex].Top - Window->ItemBounds[9].Top, SRCCOPY);
    RestoreFinanceReleasedItem(15, Window);
    VMT_METHOD(TDrawMethod, Window->MenuButton.Control, VMT_DRAW)(*(TObject *)&Window->Menu, &Window->MenuButton);
    TControl__Repaint(Window->Menu);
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
    while (PreviousIndex <= 0x5E) {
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
    while (PreviousIndex <= PREVIOUS_TOTAL_ACCOUNT) {
        ACCOUNT_VALUE(Window, PreviousIndex) = ACCOUNT_VALUE(Window, CurrentIndex);
        ACCOUNT_VALUE(Window, CurrentIndex) = 0;
        PreviousIndex++;
        CurrentIndex++;
    }
    RefreshFinanceTotalsIfVisible(Window);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e270f */
/* the account's value, in the warning color when it is negative */
#define DRAW_ACCOUNT(Index)                                                                                            \
    if (ACCOUNT_VALUE(Window, Index) >= 0) {                                                                           \
        DrawFinanceText(Index, 4, (FormatScaledInteger(L.Temp, ACCOUNT_VALUE(Window, Index)), L.Temp), Window);        \
        ARM_ENDS();                                                                                                    \
    } else                                                                                                             \
        DrawFinanceText(Index, 7, (FormatScaledInteger(L.Temp, ACCOUNT_VALUE(Window, Index)), L.Temp), Window)
/* FRAME 258 */
void DrawFinanceAccountValues(TFinanceWindowState *Window)
{
    struct {
        uint8_t Temp[256];
        uint8_t Unused;
        int8_t ItemIndex;
    } L;
    _AL = Window->ViewMode;
    if (_AL == 0) {
        DrawFinanceText(25, 5, AdvertisingCaptionsPtr[ActorStatusPtr->AdvertisingLevels[0]], Window);
        DrawFinanceText(26, 4,
                        (FormatScaledInteger(L.Temp, ComputeActorCompanyCharge(1)),
                         PStrCat(L.Temp, CODE_LITERAL(0x270D)), /* a space */
                         PStrCat(L.Temp, CommonCaptionsPtr[5]), L.Temp),
                        Window);
        DrawFinanceText(27, 5, RenovationCaptionsPtr[RenovationPeriods[0]], Window);
        for (L.ItemIndex = BALANCE_ACCOUNT;; L.ItemIndex++) {
            DRAW_ACCOUNT(L.ItemIndex);
            if (L.ItemIndex == NET_ACCOUNT)
                break;
        }
    } else if (_AL == 1) {
        for (L.ItemIndex = FIRST_FINANCE_ACCOUNT;; L.ItemIndex++) {
            DRAW_ACCOUNT(L.ItemIndex);
            if (L.ItemIndex == NET_ACCOUNT)
                break;
        }
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e28d3 */
#define DRAW_LABELS(First, Last, Style, Text)                                                                          \
    for (L.ItemIndex = First;; L.ItemIndex++) {                                                                        \
        DrawFinanceText(L.ItemIndex, Style, Text, Window);                                                             \
        if (L.ItemIndex == (Last))                                                                                     \
            break;                                                                                                     \
    }
#define ITEM_LABEL ((TCaption *)Window->WindowLabels - 28)[L.ItemIndex]
/* FRAME 2 */
void DrawFinanceViewLabels(TFinanceWindowState *Window)
{
    struct {
        uint8_t Unused;
        int8_t ItemIndex;
    } L;
    switch ((int8_t)Window->ViewMode) {
        case 0: /* the one-pass loops are the original's */
            DRAW_LABELS(28, 28, 2, ITEM_LABEL)
            DRAW_LABELS(30, 30, 2, ITEM_LABEL)
            DRAW_LABELS(29, 29, 2, ITEM_LABEL)
            DRAW_LABELS(51, 52, 2, ITEM_LABEL)
            DRAW_LABELS(79, 81, 2, CommonCaptionsPtr[5])
            DRAW_LABELS(32, 33, 1, ITEM_LABEL)
            break;
        case 1:
            DRAW_LABELS(34, 52, 2, ITEM_LABEL)
            DRAW_LABELS(53, 81, 2, CommonCaptionsPtr[5])
            break;
        case 2:
        case 3:
        case 4:
        case 5:
            DrawFinanceText(112, 1, ContextHintRows[FinanceModeNameIndices[(int8_t)Window->ViewMode]], Window);
            break;
    }
}
#endif
#pragma option -O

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
/* ADDRESS: MAIN 0x000e2bfa */
#define FIRST_FINANCE_LABEL 28
#define LAST_FINANCE_LABEL 52
/* FRAME 770 */
void LoadFinanceWindowData(TFinanceWindowState *Finance)
{
    struct {
        uint8_t Temp[256];
        uint8_t LineText[256];
        uint8_t InputFile[256];
        int8_t CoordinateIndex, ItemIndex;
    } L;
    AssignText(L.InputFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2BE0)), L.Temp)); /* Geldmenu.txt */
    ResetText(L.InputFile);
    READ_LINE_OR_HALT(L.InputFile, L.LineText);
    for (L.ItemIndex = FIRST_FINANCE_LABEL;; L.ItemIndex++) {
        READ_LINE_OR_HALT(L.InputFile, L.LineText);
        PStrStore(L.LineText, ((TCaption *)Finance->WindowLabels - FIRST_FINANCE_LABEL)[L.ItemIndex], 255);
        if (L.ItemIndex == LAST_FINANCE_LABEL)
            break;
    }
    READ_LINE(L.InputFile, L.LineText);
    PStrStore(L.LineText, Finance->CloseLabelBank, 255);
    CloseText(L.InputFile);
    AssignText(L.InputFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2BED)), L.Temp)); /* Geldmenu.dat */
    ResetText(L.InputFile);
    for (L.ItemIndex = 0;; L.ItemIndex++) {
        if (Eof(L.InputFile) == 0) {
            ReadLnEnd(L.InputFile);
            ARM_ENDS();
        } else
            Halt(0);
        for (L.CoordinateIndex = 0;; L.CoordinateIndex++) {
            _CX = (uint16_t)ReadInteger(L.InputFile);
            FAR_CELL(uint16_t, (uint16_t (*)[4])Finance->ItemBounds, L.ItemIndex, L.CoordinateIndex, _DX) = _CX;
            ReadEnd(L.InputFile);
            if (L.CoordinateIndex == 3)
                break;
        }
        if (L.ItemIndex == 117)
            break;
    }
    CloseText(L.InputFile);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2e6c */
#define HISTORY (Window->HistoryGraphs - 2)[L.GraphIndex]
#ifdef __BORLANDC__
#define HISTORY_SAMPLE                                                                                                 \
    (*(int32_t *)(_CX = L.SeriesIndex * 4, _DX = L.SampleIndex * 32, (uint8_t *)&HISTORY + _DX + _CX - 4))
#else
#define HISTORY_SAMPLE HISTORY.Rows[L.SampleIndex][L.SeriesIndex - 1]
#endif
#define FILL_HISTORY(Value)                                                                                            \
    for (L.SeriesIndex = 1;; L.SeriesIndex++) {                                                                        \
        for (L.SampleIndex = 0;; L.SampleIndex++) {                                                                    \
            HISTORY_SAMPLE = Value;                                                                                    \
            if (L.SampleIndex == 119)                                                                                  \
                break;                                                                                                 \
        }                                                                                                              \
        if (L.SeriesIndex == 8)                                                                                        \
            break;                                                                                                     \
    }
/* FRAME 262 */
void InitializeFinanceWindow(TFinanceWindowState *Window)
{
    struct {
        uint8_t Temp[256];
        int SeriesIndex, SampleIndex;
        int8_t GraphIndex, AccountIndex;
    } L;
    Window->ViewMode = 0;
    *(void **)&Window->ItemBounds = GetMem(0x3B0);
    *(void **)&Window->WindowLabels = GetMem(0x1900);
    *(void **)&Window->CloseLabelBank = GetMem(0x100);
    *(void **)&Window->HistoryGraphs = GetMem(0x3C28);
    for (L.GraphIndex = 2;; L.GraphIndex++) {
        _AL = L.GraphIndex;
        if (_AL == 2 || _AL == 3) {
            HISTORY.MinValue = -1;
            HISTORY.MaxValue = 1;
            HISTORY.Count = 1;
            HISTORY.First = 0;
            FILL_HISTORY(0);
            ARM_ENDS();
        } else if (_AL == 4) {
            HISTORY.MinValue = 0;
            HISTORY.MaxValue = 2;
            HISTORY.Count = 1;
            HISTORY.First = 0;
            FILL_HISTORY(0);
            ARM_ENDS();
        } else if (_AL == 5) {
            HISTORY.MinValue = 1;
            HISTORY.MaxValue = 100;
            HISTORY.Count = 1;
            HISTORY.First = 0;
            FILL_HISTORY(50);
        }
        if (L.GraphIndex == 5)
            break;
    }
    LoadFinanceWindowData(Window);
    for (L.AccountIndex = FIRST_FINANCE_ACCOUNT;; L.AccountIndex++) {
        ACCOUNT_VALUE(Window, L.AccountIndex) = 0;
        if (L.AccountIndex == PERIOD_TOTAL_ACCOUNT)
            break;
    }
    ACCOUNT_VALUE(Window, BALANCE_ACCOUNT) = GetActorBalance(PLAYER);
    ACCOUNT_VALUE(Window, LOAN_ACCOUNT) = -GetActorLoanBalance(PLAYER);
    ACCOUNT_VALUE(Window, NET_ACCOUNT) = LONG_DIFFERENCE(GetActorLoanBalance(PLAYER), GetActorBalance(PLAYER));
    CREATE_BITMAP(Window->Bitmaps[0]);
    CREATE_BITMAP(Window->Bitmaps[1]);
    CREATE_BITMAP(Window->Bitmaps[2]);
    CREATE_BITMAP(Window->Bitmaps[3]);
    CREATE_BITMAP(Window->Bitmaps[4]);
    CREATE_BITMAP(Window->Bitmaps[5]);
    CREATE_BITMAP(Window->Bitmaps[7]);
    CREATE_BITMAP(Window->Bitmaps[8]);
    CREATE_BITMAP(Window->Bitmaps[9]);
    CREATE_BITMAP(Window->Bitmaps[10]);
    CREATE_BITMAP(Window->Bitmaps[6]);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DB0), Window->Bitmaps[0]);  /* spieler.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DBC), Window->Bitmaps[1]);  /* geldfin.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DC8), Window->Bitmaps[2]);  /* geldbil.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DD4), Window->Bitmaps[3]);  /* geldstat.bmp */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DE1), Window->Bitmaps[4]);  /* geldmenu.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DEE), Window->Bitmaps[5]);  /* geldueb.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2DFA), Window->Bitmaps[7]);  /* geldb1pr.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E07), Window->Bitmaps[8]);  /* geldb7pr.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E14), Window->Bitmaps[9]);  /* geldb3pr.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E21), Window->Bitmaps[10]); /* geldb2pr.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E2E), Window->Bitmaps[6]);  /* geldmepr.BMP */
    CREATE_BITMAP(Window->Bitmaps[13]);
    CREATE_BITMAP(Window->Bitmaps[14]);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E3B), Window->Bitmaps[13]); /* geldb5.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E46), Window->Bitmaps[14]); /* geldb5pr.BMP */
    TBitmapButton__Initialize(&Window->Bitmaps[13], &Window->Bitmaps[14], CommonCaptionsPtr[21], 9, 8, 5, 112, 32,
                              VMT_OFFSET(TNativeFinanceMenuButton_VMT), &Window->MenuButton);
    CREATE_BITMAP(Window->Bitmaps[11]);
    CREATE_BITMAP(Window->Bitmaps[12]);
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E53), Window->Bitmaps[11]); /* geldch.BMP */
    LOAD_BITMAP(L.Temp, CODE_LITERAL(0x2E5E), Window->Bitmaps[12]); /* geldchpr.BMP */
    TBitmapToggle__Initialize(&Window->Bitmaps[11], &Window->Bitmaps[12],
                              ((TCaption *)Window->WindowLabels)[31 - FIRST_FINANCE_LABEL], 0, 9, 242, 124, 130, 18,
                              VMT_OFFSET(TNativeFinanceValueToggle_VMT), &Window->ValueToggle);
    TTextLabel__Initialize(CommonCaptionsPtr[22], 0, 9, 10, 124, 200, 18, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->PrimaryCaption);
    TTextLabel__Initialize(CommonCaptionsPtr[23], 0, 9, 20, 145, 190, 18, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->SecondaryCaption);
    TTextLabel__Initialize(CODE_LITERAL(0x2E6B), 2, 9, 266, 145, 104, 18, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->ValueCaption);
    TControl__SetWidth(Window->ItemBounds[0].Right + 1, Window);
    TControl__SetTop(0, Window);
    TControl__SetLeft(DisplayWidth - Window->ItemBounds[0].Right, Window);
    TControl__SetWidth(Window->ItemBounds[4].Right + 1, Window->Heading);
    TControl__SetHeight(Window->ItemBounds[4].Bottom + 1, Window->Heading);
    TControl__SetLeft(Window->ItemBounds[1].Left, Window->Heading);
    TControl__SetTop(Window->ItemBounds[1].Top, Window->Heading);
    TControl__SetWidth(Window->ItemBounds[17].Right + 1, Window->Image);
    TControl__SetHeight(Window->ItemBounds[17].Bottom + 1, Window->Image);
    TControl__SetLeft(Window->ItemBounds[2].Left, Window->Image);
    TControl__SetTop(Window->ItemBounds[2].Top, Window->Image);
    TControl__SetWidth(Window->ItemBounds[8].Right + 1, Window->Menu);
    TControl__SetHeight(Window->ItemBounds[8].Bottom + 1, Window->Menu);
    TControl__SetLeft(Window->ItemBounds[3].Left, Window->Menu);
    TControl__SetTop(Window->ItemBounds[3].Top, Window->Menu);
    DrawFinanceHeading(Window);
    RedrawFinanceWindow(Window);
    VMT_METHOD(TDrawMethod, Window->MenuButton.Control, VMT_ENABLE)(*(TObject *)&Window->Menu, &Window->MenuButton);
    DrawFinanceMenuSelection(Window);
    TControl__SetHeight(0, Window);
    TForm__Show(Window);
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000e39bf */
#define SELECT_MODE(Mode)                                                                                              \
    {                                                                                                                  \
        if (Self->ViewMode != (Mode))                                                                                  \
            SetFinanceViewMode(Mode, Self);                                                                            \
    }
void TGeldmenuform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TFinanceWindowState *Self)
{
    if (Shift == 0 || Shift == 1) { /* ssShift */
        _AX = *Key;
        if (_AX == 13 || _AX == 27) /* VK_RETURN, VK_ESCAPE */
            CloseFinanceWindow(Self);
        else if (_AX == 32) /* VK_SPACE */
            TControl__BringToFront(MainScreenFormPtr);
        else if (_AX == 37) /* VK_LEFT */
            SetFinanceViewMode(FinancePreviousMode[(int8_t)Self->ViewMode], Self);
        else if (_AX == 39) /* VK_RIGHT */
            SetFinanceViewMode(FinanceNextMode[(int8_t)Self->ViewMode], Self);
        else if (_AX == '1')
            SELECT_MODE(0)
        else if (_AX == '2')
            SELECT_MODE(1)
        else if (_AX == '3')
            SELECT_MODE(2)
        else if (_AX == '4')
            SELECT_MODE(3)
        else if (_AX == '5')
            SELECT_MODE(4)
        else if (_AX == '6')
            SELECT_MODE(5)
        else
            THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
    } else if (Shift == 2) { /* ssAlt */
        if (*Key == 115) {   /* VK_F4 */
            *Key = 255;
            CloseFinanceWindow(Self);
        }
    }
}
#endif
#pragma option -O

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
