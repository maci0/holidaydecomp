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
#include "render/hd_view.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e01e8 */
void TFinanceMenuButton__Activate(void *Self)
{
    ShowMenu(MenuWindowOffset);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e01fc */
void TFinanceValueToggle__Activate(TBitmapToggle *Self)
{
    uint8_t Temp[256];
    EndingFinanceColorState[2] = Self->Selected;
    PStrStore((FormatScaledInteger(Temp, ComputeSelectedPropertyValueCharge()), PStrCat(Temp, CODE_TEXT("_")),
               PStrCat(Temp, CommonCaptionsPtr[5]), Temp),
              FinanceMenuFormPtr->ValueCaption.Text, 255);
    VMT_METHOD(TRestoreMethod, FinanceMenuFormPtr->ValueCaption.Control, VMT_RESTORE_BACKGROUND)
    (FinanceMenuFormPtr->Image, &FinanceMenuFormPtr->Bitmaps[1], /* FinanceMode0Bitmap */
     &FinanceMenuFormPtr->ValueCaption);
    VMT_METHOD(TDrawMethod, FinanceMenuFormPtr->ValueCaption.Control, VMT_DRAW)
    (FinanceMenuFormPtr->Image, &FinanceMenuFormPtr->ValueCaption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0294 */
uint8_t HitTestFinanceItem(uint16_t X, uint16_t Y, int8_t ItemIndex, TFinanceWindowState *Window)
{
    return PointWithinBounds(X, Y, Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top,
                             Window->ItemBounds[ItemIndex].Right, Window->ItemBounds[ItemIndex].Bottom);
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
void TGeldmenuform__BildimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                       TFinanceWindowState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (ToggleSelectionAtPoint(X, Y, Self->Image, &Self->ValueToggle) != 0)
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
#endif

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
    ActorStatusPtr->AdvertisingLevels[0] = Level;                                                                      \
    DrawFinanceText(25, 5, AdvertisingCaptionsPtr[ActorStatusPtr->AdvertisingLevels[0]], Self);                        \
    DrawFinanceText(26, 4,                                                                                             \
                    (FormatScaledInteger(Temp, ComputeActorCompanyCharge(PLAYER)), PStrCat(Temp, CODE_TEXT(" ")),      \
                     PStrCat(Temp, CommonCaptionsPtr[5]), Temp),                                                       \
                    Self)
void TGeldmenuform__BildimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                     TFinanceWindowState *Self)
{
    uint8_t Temp[256];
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
                    RELEASE_ITEM(20, SET_ADVERTISING_LEVEL(MaxInt32(0, ActorStatusPtr->AdvertisingLevels[0] - 1)))
                else if (Self->PressedButton == 21)
                    RELEASE_ITEM(21, SET_ADVERTISING_LEVEL(MinInt32(7, ActorStatusPtr->AdvertisingLevels[0] + 1)))
        }
        Self->PressedButton = 0;
    }
}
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
        TControl__SetHeight(COLLAPSED_HEIGHT, FinanceMenuFormPtr);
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
        TControl__SetLeft(
            MinInt32(DisplayWidth - Self->Form.Width, MaxInt32(0, Self->DragPosition.X - Self->DragOffset.X)), Self);
        TControl__SetTop(
            MinInt32(DisplayHeight - Self->Form.Height, MaxInt32(0, Self->DragPosition.Y - Self->DragOffset.Y)), Self);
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
        TControl__SetHeight(UI_PIXELS_WORD(Self->ItemBounds[0].Bottom + 1), FinanceMenuFormPtr);
    Self->PressedButton = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e09f7 */
void TGeldmenuform__MenuImageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y,
                                       TFinanceWindowState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (VMT_METHOD(TPointerMethod, Self->MenuButton.Control, VMT_MOUSE_DOWN)(
                X, Y, Self->Menu, &Self->MenuButton)) /* FinanceMenuButton.HandleMouseDown(MenuImage) */
            TControl__Refresh(Self->Menu);
        else if (HitTestFinanceItem(X, Y, 15, Self) != 0) {
            Self->PressedButton = 15;
            DrawFinancePressedItem(15, Self);
            TControl__Refresh(Self->Menu);
            PlaySoundEffect(8);
        } else {
            int8_t ItemIndex;
            for (ItemIndex = 9; ItemIndex <= 14; ItemIndex++) {
                if (HitTestFinanceItem(X, Y, ItemIndex, Self) != 0 && FinanceModeByItem[ItemIndex] != Self->ViewMode) {
                    SetFinanceViewMode(FinanceModeByItem[ItemIndex], Self);
                    PlaySoundEffect(9);
                }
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
                X, Y, Self->Menu, &Self->MenuButton)) /* FinanceMenuButton.HandleMouseUp(MenuImage) */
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
void *TFinanceBackgroundBitmapView__SelectBitmap(int8_t ItemIndex, TFinanceWindowState *Self)
{
    void *Result;
    if (IN_RANGE(ItemIndex, 17, 117)) {
        switch (Self->ViewMode) {
            case 0:
                Result = Self->Bitmaps[1];
                break;
            case 1:
                Result = Self->Bitmaps[2];
                break;
            default:
                Result = Self->Bitmaps[3];
                break;
        }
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
    return TCanvas__GetHandle(IMAGE_CANVAS(SelectFinanceItemImage(ItemIndex, Window)));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0cbd */
uint16_t GetFinanceItemBackgroundDC(uint8_t ItemIndex, TFinanceWindowState *Window)
{
    return TCanvas__GetHandle(TBitmap__GetCanvas(TFinanceBackgroundBitmapView__SelectBitmap(ItemIndex, Window)));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0cef */
void RestoreFinanceItemBackground(int8_t ItemIndex, TFinanceWindowState *Window)
{
    HDC SourceDC, DestinationDC;
    SourceDC = GetFinanceItemBackgroundDC(ItemIndex, Window);
    DestinationDC = GetFinanceItemImageDC(ItemIndex, Window);
    BitBlt(DestinationDC, Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top,
           Window->ItemBounds[ItemIndex].Right - Window->ItemBounds[ItemIndex].Left + 1,
           Window->ItemBounds[ItemIndex].Bottom - Window->ItemBounds[ItemIndex].Top + 1, SourceDC,
           Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e0dea */
/* Style: 0 and 4 to 7 write a number; 4 to 7 first restore the background under it. */
#define TEXT_BOUNDS Window->ItemBounds[ItemIndex]
#define DRAW_ITEM_TEXT(Font, X, Y, Alignment)                                                                          \
    DrawBitmapText(Image, Font, X, Y, TEXT_BOUNDS.Right - TEXT_BOUNDS.Left + 1, 0, Alignment, Text)
void DrawFinanceText(int8_t ItemIndex, int8_t Style, uint8_t *TextArg, TFinanceWindowState *Window)
{
    uint8_t Text[256];
    TObject Image;
    StrParam(Text, TextArg);
    switch (Style) {
        case 4:
        case 7:
        case 5:
        case 6:
            RestoreFinanceItemBackground(ItemIndex, Window);
            break;
    }
    Image = SelectFinanceItemImage(ItemIndex, Window);
    switch (Style) {
        case 2:
        case 6:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 0);
            break;
        case 1:
        case 5:
        case 9:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 1);
            break;
        case 3:
            DRAW_ITEM_TEXT(1, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 1);
            break;
        case 0:
        case 4:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 2);
            break;
        case 7:
            DRAW_ITEM_TEXT(11, TEXT_BOUNDS.Left, TEXT_BOUNDS.Top, 2);
            break;
        case 8:
            DRAW_ITEM_TEXT(9, TEXT_BOUNDS.Left + 1, TEXT_BOUNDS.Top + 1, 1);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1100 */
void RestoreFinanceReleasedItem(uint8_t ItemIndex, TFinanceWindowState *Window)
{
    RestoreFinanceItemBackground(ItemIndex, Window);
    switch (ItemIndex) {
        case 23:
            DrawFinanceText(32, 9, Window->WindowLabels[4], Window);
            break;
        case 24:
            DrawFinanceText(33, 9, Window->WindowLabels[5], Window);
            break;
        case 15:
            DrawFinanceText(16, 9, Window->CloseLabelBank, Window);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1178 */
void DrawFinancePressedItem(int8_t ItemIndex, TFinanceWindowState *Window)
{
    HDC SourceDC, DestinationDC;
    DestinationDC = GetFinanceItemImageDC(ItemIndex, Window);
    switch (ItemIndex) {
        case 5:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
            break;
        case 23:
        case 24:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[FINANCE_PRESSED_LOAN_BITMAP]));
            break;
        case 20:
        case 18:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[8]));
            break;
        case 21:
        case 19:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[10]));
            break;
        case 15:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[FINANCE_PRESSED_CLOSE_BITMAP]));
            break;
    }
    BitBlt(DestinationDC, Window->ItemBounds[ItemIndex].Left, Window->ItemBounds[ItemIndex].Top,
           Window->ItemBounds[ItemIndex].Right - Window->ItemBounds[ItemIndex].Left + 1,
           Window->ItemBounds[ItemIndex].Bottom - Window->ItemBounds[ItemIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
    switch (ItemIndex) {
        case 23:
            DrawFinanceText(32, 8, Window->WindowLabels[4], Window);
            break;
        case 24:
            DrawFinanceText(33, 8, Window->WindowLabels[5], Window);
            break;
        case 15:
            DrawFinanceText(16, 8, Window->CloseLabelBank, Window);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1345 */
int32_t SumRecentFinanceHistory(uint8_t SeriesIndex, TFinanceWindowState *Window)
{
    uint8_t SampleIndex;
    int32_t Total;
    const TFinanceHistory *With; /* with Window->HistoryGraphs[4] */
    uint8_t LastSample;
    With = &Window->HistoryGraphs[4 - 2];
    Total = 0;
    LastSample = MinInt32((uint16_t)With->Count, 12);
    for (SampleIndex = 1; SampleIndex <= LastSample; SampleIndex++) {
        Total = With->Rows[(With->Count + With->First - SampleIndex) % 120][SeriesIndex - 1] + Total;
    }
    return Total;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e13f1 */
int32_t GetFinanceAccountValue(int8_t AccountIndex, TFinanceWindowState *Window)
{
    return ACCOUNT_VALUE(Window, AccountIndex);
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
void RefreshFinanceAccountTotals(TFinanceWindowState *Window)
{
    int8_t AccountIndex;
    ACCOUNT_VALUE(Window, PERIOD_TOTAL_ACCOUNT) = 0;
    for (AccountIndex = FIRST_PERIOD_ACCOUNT; AccountIndex <= LAST_PERIOD_ACCOUNT; AccountIndex++) {
        ACCOUNT_VALUE(Window, PERIOD_TOTAL_ACCOUNT) =
            ACCOUNT_VALUE(Window, AccountIndex) + ACCOUNT_VALUE(Window, PERIOD_TOTAL_ACCOUNT);
    }
    RefreshFinanceAccountSummary(Window);
    RedrawFinanceWindow(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e14b4 */
void DrawFinanceGraphPoint(uint8_t ColorIndex, uint16_t X, uint16_t Y, TFinanceWindowState *Window)
{
    HDC DestinationDC, SourceDC;
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[0])); /* Bitmaps[FinanceGraphColorsBitmap] */
    BitBlt(DestinationDC, X, Y, 2, 2, SourceDC, (ColorIndex - 1) * 2, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e151b */
/* FRAME 32 */
void DrawFinanceGraphLine(uint8_t ColorIndex, int X1, int Y1, int X2, int Y2, TFinanceWindowState *Window)
{
    int Coordinate, SwapCoordinate;
    double Step, Interpolated, Delta;
    int Last;
    if (INT_ABS(Y1 - Y2) > INT_ABS(X1 - X2)) {
        if (Y1 > Y2) {
            SwapCoordinate = Y1;
            Y1 = Y2;
            Y2 = SwapCoordinate;
            SwapCoordinate = X1;
            X1 = X2;
            X2 = SwapCoordinate;
        }
        Delta = (int32_t)(X2 - X1);
        Step = Delta / (int32_t)(Y2 - Y1);
        Interpolated = X1;
        DrawFinanceGraphPoint(ColorIndex, X1, Y1, Window);
        Last = Y2;
        for (Coordinate = Y1 + 1; Coordinate <= Last; Coordinate++) {
            Interpolated = Interpolated + Step;
            DrawFinanceGraphPoint(ColorIndex, ROUND(Interpolated), Coordinate, Window);
        }
    } else {
        Delta = (int32_t)(Y2 - Y1);
        Step = Delta / (int32_t)(X2 - X1);
        Interpolated = Y1;
        DrawFinanceGraphPoint(ColorIndex, X1, Y1, Window);
        Last = X2;
        for (Coordinate = X1 + 1; Coordinate <= Last; Coordinate++) {
            Interpolated = Interpolated + Step;
            DrawFinanceGraphPoint(ColorIndex, Coordinate, ROUND(Interpolated), Window);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e16b7 */
/* STRING RESULT */ extern void GetEarlierCalendarMonthName(uint8_t *Result, int32_t Months, void *Calendar);
/* STRING RESULT */ extern void FormatEarlierCalendarYear(uint8_t *Result, int32_t Years, void *Calendar);
/* STRING RESULT */ extern void GetCalendarMonthName(uint8_t *Result, void *Calendar);
/* STRING RESULT */ extern void FormatCalendarYear(uint8_t *Result, void *Calendar);
#define GRAPH_BOUNDS (Window->ItemBounds[111])
/* the graph's X at sample Number, and its Y for the history row at Sample */
#define GRAPH_X(Number) (GRAPH_BOUNDS.Left + ((Number) * Width) / (With->Count - 1))
#define GRAPH_Y(Sample) ROUND((With->Rows[(Sample) % 120] - 1)[Series] * Scale + Origin)
#define DRAW_AMOUNT(Item, Amount)                                                                                      \
    DrawFinanceText(Item, 2,                                                                                           \
                    (FormatScaledInteger(Shared.Text.First, Amount), PStrCat(Shared.Text.First, CODE_TEXT("_")),       \
                     PStrCat(Shared.Text.First, CommonCaptionsPtr[5]), Shared.Text.First),                             \
                    Window)
#define DRAW_NUMBER(Item, Amount)                                                                                      \
    DrawFinanceText(Item, 0, (IntToStr(Shared.Text.First, Amount), Shared.Text.First), Window)
/* FRAME 568 */
void DrawFinanceHistoryGraphs(TFinanceWindowState *Window)
{
    double Scale, Origin, Span, Bottom, Top;
    int32_t Width, Series, Sample;
    const TFinanceHistory *With; /* with Window->HistoryGraphs^[ViewMode] */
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
    switch (Window->ViewMode) {
        case 2 ... 5:
            With = &Window->HistoryGraphs[(int8_t)Window->ViewMode - 2];
            Shared.Wide.Difference = With->MaxValue / 2 - With->MinValue / 2;
            Span = Shared.Wide.Difference;
            if (Span != CODE_SINGLE(0x16AB, 0)) {
                Shared.Loop.Last = GRAPH_BOUNDS.Bottom - 1;
                Bottom = Shared.Loop.Last;
                Top = GRAPH_BOUNDS.Top;
                Scale = (Top - Bottom) / Span / CODE_SINGLE(0x16AF, 2);
                Origin = (With->MaxValue * Bottom - With->MinValue * Top) / Span / CODE_SINGLE(0x16AF, 2);
                Width = GRAPH_BOUNDS.Right - 1 - GRAPH_BOUNDS.Left;
                for (Series = (uint16_t)ActorCountBytes[1]; Series >= 1; Series--) {
                    Shared.Loop.Last = With->Count - 1;
                    for (Sample = 1; Sample <= Shared.Loop.Last; Sample++) {
                        DrawFinanceGraphLine(OwnerPaletteIndices[Series], GRAPH_X(Sample - 1),
                                             GRAPH_Y((uint16_t)With->First + Sample - 1), GRAPH_X(Sample),
                                             GRAPH_Y((uint16_t)With->First + Sample), Window);
                    }
                }
            }
            DrawFinanceText(
                116, 2,
                (GetEarlierCalendarMonthName(Shared.Text.First, 120, GameCalendar),
                 PStrCat(Shared.Text.First, CODE_TEXT(" ")),
                 PStrCat(Shared.Text.First,
                         (FormatEarlierCalendarYear(Shared.Text.Second, 10, GameCalendar), Shared.Text.Second)),
                 Shared.Text.First),
                Window);
            DrawFinanceText(
                117, 0,
                (GetCalendarMonthName(Shared.Text.First, GameCalendar), PStrCat(Shared.Text.First, CODE_TEXT(" ")),
                 PStrCat(Shared.Text.First, (FormatCalendarYear(Shared.Text.Second, GameCalendar), Shared.Text.Second)),
                 Shared.Text.First),
                Window);
            switch (Window->ViewMode) {
                case 2:
                case 3:
                    DRAW_AMOUNT(113, With->MaxValue);
                    DRAW_AMOUNT(114, (With->MaxValue + With->MinValue) / 2);
                    DRAW_AMOUNT(115, With->MinValue);
                    break;
                case 4:
                case 5:
                    DRAW_NUMBER(113, With->MaxValue);
                    DRAW_NUMBER(114, (With->MaxValue + With->MinValue) / 2);
                    DRAW_NUMBER(115, With->MinValue);
                    break;
            }
            break;
    }
}
#undef GRAPH_BOUNDS
#undef GRAPH_X
#undef GRAPH_Y
#undef DRAW_AMOUNT
#undef DRAW_NUMBER
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1ba5 */
#define HIDE_CONTROL(Name, Background)                                                                                 \
    if (Window->Name.Enabled != 0)                                                                                     \
        VMT_METHOD(TRestoreMethod, Window->Name, VMT_DISABLE)                                                          \
    (Window->Image, &Window->Bitmaps[Background], &Window->Name)
#define HIDE_VALUE_CONTROLS(Background)                                                                                \
    HIDE_CONTROL(ValueToggle.Label.Control, Background);                                                               \
    HIDE_CONTROL(PrimaryCaption.Control, Background);                                                                  \
    HIDE_CONTROL(SecondaryCaption.Control, Background);                                                                \
    HIDE_CONTROL(ValueCaption.Control, Background)
void HideFinanceValueControls(TFinanceWindowState *Window)
{
    switch (Window->ViewMode) {
        case 0:

            break;
        case 1:
            HIDE_VALUE_CONTROLS(FINANCE_MODE_1_BITMAP);
            break;
        default:
            HIDE_VALUE_CONTROLS(FINANCE_OTHER_MODE_BITMAP);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e1d1f */
#define DRAW_CONTROL(Name)                                                                                             \
    if (Window->Name.Enabled == 0)                                                                                     \
        VMT_METHOD(TDrawMethod, Window->Name, VMT_ENABLE)(Window->Image, &Window->Name);                               \
    VMT_METHOD(TRestoreMethod, Window->Name, VMT_RESTORE_BACKGROUND)                                                   \
    (Window->Image, &Window->Bitmaps[FINANCE_MODE_0_BITMAP], &Window->Name);                                           \
    VMT_METHOD(TDrawMethod, Window->Name, VMT_DRAW)(Window->Image, &Window->Name)
void RefreshFinanceValueCaptions(TFinanceWindowState *Window)
{
    uint8_t Temp[256];
    switch (Window->ViewMode) { /* a one-label case as in Delphi */
        case 0:
            DRAW_CONTROL(ValueToggle.Label.Control);
            DRAW_CONTROL(PrimaryCaption.Control);
            DRAW_CONTROL(SecondaryCaption.Control);
            PStrStore((FormatScaledInteger(Temp, ComputeSelectedPropertyValueCharge()), PStrCat(Temp, CODE_TEXT("_")),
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
void DrawFinanceMenuSelection(TFinanceWindowState *Window)
{
    HDC SourceDC, DestinationDC;
    int8_t SelectedItemIndex;
    RestoreFinanceItemBackground(8, Window);
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Window->Bitmaps[FINANCE_PRESSED_MENU_BITMAP]));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Window->Menu));
    SelectedItemIndex = FinanceSelectedItems[(int8_t)Window->ViewMode];
    BitBlt(DestinationDC, Window->ItemBounds[SelectedItemIndex].Left, Window->ItemBounds[SelectedItemIndex].Top,
           Window->ItemBounds[SelectedItemIndex].Right - Window->ItemBounds[SelectedItemIndex].Left + 1,
           Window->ItemBounds[SelectedItemIndex].Bottom - Window->ItemBounds[SelectedItemIndex].Top + 1, SourceDC,
           Window->ItemBounds[SelectedItemIndex].Left - Window->ItemBounds[9].Left,
           Window->ItemBounds[SelectedItemIndex].Top - Window->ItemBounds[9].Top, SRCCOPY);
    RestoreFinanceReleasedItem(15, Window);
    VMT_METHOD(TDrawMethod, Window->MenuButton.Control, VMT_DRAW)(Window->Menu, &Window->MenuButton);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e210a */
/* the current sample of Actor's series */
#define SAMPLE With->Rows[(With->First + With->Count) % 120][ActorIndex - 1]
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
void RecordFinanceHistorySample(TFinanceWindowState *Window)
{
    uint8_t ActorIndex;
    TFinanceHistory *With; /* with Window->HistoryGraphs^[K] */
    uint8_t LastActor;
    /* HistoryGraphs^[2]: the balances without the loans */
    With = &Window->HistoryGraphs[0];
    LastActor = ActorCountBytes[1];
    for (ActorIndex = 1; ActorIndex <= LastActor; ActorIndex++) {
        SAMPLE = GetActorBalance(ActorIndex) - GetActorLoanBalance(ActorIndex);
        WIDEN_SCALE;
    }
    ADVANCE_SAMPLE;
    /* [3]: the net worths */
    With = &Window->HistoryGraphs[1];
    LastActor = ActorCountBytes[1];
    for (ActorIndex = 1; ActorIndex <= LastActor; ActorIndex++) {
        SAMPLE = ComputeActorNetWorth(ActorIndex);
        WIDEN_SCALE;
    }
    ADVANCE_SAMPLE;
    /* [4]: the class zero counts, under an even maximum */
    With = &Window->HistoryGraphs[2];
    LastActor = ActorCountBytes[1];
    for (ActorIndex = 1; ActorIndex <= LastActor; ActorIndex++) {
        SAMPLE = GetActorClassZeroCount(ActorIndex);
        With->MaxValue = (MaxInt32(SAMPLE, With->MaxValue) + 1) / 2 * 2;
    }
    ADVANCE_SAMPLE;
    /* [5]: the ratings */
    With = &Window->HistoryGraphs[3];
    LastActor = ActorCountBytes[1];
    for (ActorIndex = 1; ActorIndex <= LastActor; ActorIndex++) {
        SAMPLE = (uint16_t)ActorStatusPtr->Ratings[ActorIndex - 1];
    }
    ADVANCE_SAMPLE;
}
#endif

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e270f */
/* the account's value, in the warning color when it is negative */
#define DRAW_ACCOUNT(Index)                                                                                            \
    if (ACCOUNT_VALUE(Window, Index) >= 0) {                                                                           \
        DrawFinanceText(Index, 4, (FormatScaledInteger(Temp, ACCOUNT_VALUE(Window, Index)), Temp), Window);            \
    } else                                                                                                             \
        DrawFinanceText(Index, 7, (FormatScaledInteger(Temp, ACCOUNT_VALUE(Window, Index)), Temp), Window)
void DrawFinanceAccountValues(TFinanceWindowState *Window)
{
    int8_t ItemIndex;
    uint8_t Temp[256];
    switch (Window->ViewMode) {
        case 0:
            DrawFinanceText(25, 5, AdvertisingCaptionsPtr[ActorStatusPtr->AdvertisingLevels[0]], Window);
            DrawFinanceText(26, 4,
                            (FormatScaledInteger(Temp, ComputeActorCompanyCharge(1)), PStrCat(Temp, CODE_TEXT(" ")),
                             PStrCat(Temp, CommonCaptionsPtr[5]), Temp),
                            Window);
            DrawFinanceText(27, 5, RenovationCaptionsPtr[RenovationPeriods[0]], Window);
            for (ItemIndex = BALANCE_ACCOUNT; ItemIndex <= NET_ACCOUNT; ItemIndex++) {
                DRAW_ACCOUNT(ItemIndex);
            }
            break;
        case 1:
            for (ItemIndex = FIRST_FINANCE_ACCOUNT; ItemIndex <= NET_ACCOUNT; ItemIndex++) {
                DRAW_ACCOUNT(ItemIndex);
            }
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e28d3 */
#define DRAW_LABELS(First, Last, Style, Text)                                                                          \
    for (ItemIndex = First;; ItemIndex++) {                                                                            \
        DrawFinanceText(ItemIndex, Style, Text, Window);                                                               \
        if (ItemIndex == (Last))                                                                                       \
            break;                                                                                                     \
    }
#define ITEM_LABEL Window->WindowLabels[ItemIndex - 28]
#ifdef HD
static void DrawFinanceNetLabel(TFinanceWindowState *Window)
{
    const uint8_t *BalanceLabel = Window->WindowLabels[51 - 28];
    uint8_t NetLabel[16];
#ifdef ENGLISH
    PStrStore(CODE_TEXT("Total"), NetLabel, 15);
#else
    PStrStore(CODE_TEXT("Gesamt"), NetLabel, 15);
#endif
    if (BalanceLabel[0] > 0 && BalanceLabel[BalanceLabel[0]] == ':')
        PStrCat(NetLabel, CODE_TEXT(":"));
    DrawBitmapText(SelectFinanceItemImage(51, Window), 9, Window->ItemBounds[51].Left,
                   Window->ItemBounds[NET_ACCOUNT].Top, Window->ItemBounds[51].Right - Window->ItemBounds[51].Left + 1,
                   0, 0, NetLabel);
}
#endif
void DrawFinanceViewLabels(TFinanceWindowState *Window)
{
    int8_t ItemIndex;
    switch ((int8_t)Window->ViewMode) {
        case 0: /* the one-pass loops are the original's */
            DRAW_LABELS(28, 28, 2, ITEM_LABEL)
            DRAW_LABELS(30, 30, 2, ITEM_LABEL)
            DRAW_LABELS(29, 29, 2, ITEM_LABEL)
            DRAW_LABELS(51, 52, 2, ITEM_LABEL)
#ifdef HD
            DrawFinanceNetLabel(Window);
#endif
            DRAW_LABELS(79, 81, 2, CommonCaptionsPtr[5])
            DRAW_LABELS(32, 33, 1, ITEM_LABEL)
            break;
        case 1:
            DRAW_LABELS(34, 52, 2, ITEM_LABEL)
#ifdef HD
            DrawFinanceNetLabel(Window);
#endif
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2ab8 */
void RefreshFinanceAccountSummary(TFinanceWindowState *Window)
{
    ACCOUNT_VALUE(Window, 0x6C) = GetActorBalance(1);
    ACCOUNT_VALUE(Window, 0x6D) = -GetActorLoanBalance(1);
    ACCOUNT_VALUE(Window, 0x6E) = GetActorBalance(1) - GetActorLoanBalance(1);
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
#ifdef HD
    TControl__SetHeight(UI_PIXELS_WORD(Window->ItemBounds[0].Bottom + 1), Window);
    RaiseGamePanel(Window, MainScreenFormPtr);
#else
    TControl__SetHeight(UI_PIXELS_WORD(Window->ItemBounds[0].Bottom - 1), Window);
#endif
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
void LoadFinanceWindowData(TFinanceWindowState *Finance)
{
    int8_t ItemIndex, CoordinateIndex;
    uint8_t InputFile[256];
    uint8_t LineText[256];
    uint8_t Temp[256];
    AssignText(InputFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_TEXT("Geldmenu.txt")), Temp));
    ResetText(InputFile);
    READ_LINE_OR_HALT(InputFile, LineText);
    for (ItemIndex = FIRST_FINANCE_LABEL; ItemIndex <= LAST_FINANCE_LABEL; ItemIndex++) {
        READ_LINE_OR_HALT(InputFile, LineText);
        PStrStore(LineText, Finance->WindowLabels[ItemIndex - FIRST_FINANCE_LABEL], 255);
    }
    READ_LINE(InputFile, LineText);
    PStrStore(LineText, Finance->CloseLabelBank, 255);
    CloseText(InputFile);
    AssignText(InputFile, (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_TEXT("Geldmenu.dat")), Temp));
    ResetText(InputFile);
    for (ItemIndex = 0; ItemIndex <= 117; ItemIndex++) {
        if (Eof(InputFile) == 0)
            ReadLnEnd(InputFile);
        else
            Halt(0);
        for (CoordinateIndex = 0; CoordinateIndex <= 3; CoordinateIndex++) {
            ((uint16_t (*)[4])Finance->ItemBounds)[ItemIndex][CoordinateIndex] = ReadInteger(InputFile);
            ReadEnd(InputFile);
        }
    }
    CloseText(InputFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e2e6c */
#define HISTORY Window->HistoryGraphs[GraphIndex - 2]
#define HISTORY_SAMPLE HISTORY.Rows[SampleIndex][SeriesIndex - 1]
#define FILL_HISTORY(Value)                                                                                            \
    for (SeriesIndex = 1; SeriesIndex <= 8; SeriesIndex++) {                                                           \
        for (SampleIndex = 0; SampleIndex <= 119; SampleIndex++) {                                                     \
            HISTORY_SAMPLE = Value;                                                                                    \
        }                                                                                                              \
    }
void InitializeFinanceWindow(TFinanceWindowState *Window)
{
    int8_t AccountIndex, GraphIndex;
    int SampleIndex, SeriesIndex;
    uint8_t Temp[256];
    Window->ViewMode = 0;
    Window->ItemBounds = GetMem(0x3B0);
    Window->WindowLabels = GetMem(0x1900);
    Window->CloseLabelBank = GetMem(0x100);
    Window->HistoryGraphs = GetMem(0x3C28);
    for (GraphIndex = 2; GraphIndex <= 5; GraphIndex++) {
        switch (GraphIndex) {
            case 2:
            case 3:
                HISTORY.MinValue = -1;
                HISTORY.MaxValue = 1;
                HISTORY.Count = 1;
                HISTORY.First = 0;
                FILL_HISTORY(0);
                break;
            case 4:
                HISTORY.MinValue = 0;
                HISTORY.MaxValue = 2;
                HISTORY.Count = 1;
                HISTORY.First = 0;
                FILL_HISTORY(0);
                break;
            case 5:
                HISTORY.MinValue = 1;
                HISTORY.MaxValue = 100;
                HISTORY.Count = 1;
                HISTORY.First = 0;
                FILL_HISTORY(50);
                break;
        }
    }
    LoadFinanceWindowData(Window);
    for (AccountIndex = FIRST_FINANCE_ACCOUNT; AccountIndex <= PERIOD_TOTAL_ACCOUNT; AccountIndex++) {
        ACCOUNT_VALUE(Window, AccountIndex) = 0;
    }
    ACCOUNT_VALUE(Window, BALANCE_ACCOUNT) = GetActorBalance(PLAYER);
    ACCOUNT_VALUE(Window, LOAN_ACCOUNT) = -GetActorLoanBalance(PLAYER);
    ACCOUNT_VALUE(Window, NET_ACCOUNT) = GetActorBalance(PLAYER) - GetActorLoanBalance(PLAYER);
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
    LOAD_BITMAP(Temp, CODE_TEXT("spieler.bmp"), Window->Bitmaps[0]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldfin.bmp"), Window->Bitmaps[1]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldbil.bmp"), Window->Bitmaps[2]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldstat.bmp"), Window->Bitmaps[3]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldmenu.BMP"), Window->Bitmaps[4]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldueb.BMP"), Window->Bitmaps[5]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldb1pr.BMP"), Window->Bitmaps[7]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldb7pr.BMP"), Window->Bitmaps[8]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldb3pr.BMP"), Window->Bitmaps[9]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldb2pr.BMP"), Window->Bitmaps[10]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldmepr.BMP"), Window->Bitmaps[6]);
    CREATE_BITMAP(Window->Bitmaps[13]);
    CREATE_BITMAP(Window->Bitmaps[14]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldb5.BMP"), Window->Bitmaps[13]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldb5pr.BMP"), Window->Bitmaps[14]);
    TBitmapButton__Initialize(&Window->Bitmaps[13], &Window->Bitmaps[14], CommonCaptionsPtr[21], 9, 8, 5, 112, 32,
                              VMT_OFFSET(TNativeFinanceMenuButton_VMT), &Window->MenuButton);
    CREATE_BITMAP(Window->Bitmaps[11]);
    CREATE_BITMAP(Window->Bitmaps[12]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldch.BMP"), Window->Bitmaps[11]);
    LOAD_BITMAP(Temp, CODE_TEXT("geldchpr.BMP"), Window->Bitmaps[12]);
    TBitmapToggle__Initialize(&Window->Bitmaps[11], &Window->Bitmaps[12],
                              Window->WindowLabels[31 - FIRST_FINANCE_LABEL], 0, 9, 242, 124, 130, 18,
                              VMT_OFFSET(TNativeFinanceValueToggle_VMT), &Window->ValueToggle);
    TTextLabel__Initialize(CommonCaptionsPtr[22], 0, 9, 10, 124, 200, 18, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->PrimaryCaption);
    TTextLabel__Initialize(CommonCaptionsPtr[23], 0, 9, 20, 145, 190, 18, VMT_OFFSET(TNativeTextLabel_VMT),
                           &Window->SecondaryCaption);
    TTextLabel__Initialize(CODE_TEXT(""), 2, 9, 266, 145, 104, 18, VMT_OFFSET(TNativeTextLabel_VMT),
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
    FIT_CHILD(Window->Heading)
    FIT_CHILD(Window->Image)
    FIT_CHILD(Window->Menu)
#ifdef HD
    TControl__SetWidth(Window->Form.Width * UIScale, Window);
    TControl__SetLeft((TScreen__GetWidth(Screen) + WindowWidth) / 2 - Window->Form.Width, Window);
    TControl__SetTop((TScreen__GetHeight(Screen) - WindowHeight) / 2, Window);
#endif
    DrawFinanceHeading(Window);
    RedrawFinanceWindow(Window);
    VMT_METHOD(TDrawMethod, Window->MenuButton.Control, VMT_ENABLE)(Window->Menu, &Window->MenuButton);
    DrawFinanceMenuSelection(Window);
    TControl__SetHeight(0, Window);
    TForm__Show(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000e38d2 */
/* FRAME 2 */
void ReleaseFinanceWindowResources(TFinanceWindowState *Window)
{
    TForm__Hide(Window);
    FreeMem(Window->CloseLabelBank, 0x100);
    FreeMem(Window->WindowLabels, 0x1900);
    FreeMem(Window->ItemBounds, 0x3B0);
    FreeMem(Window->HistoryGraphs, 0x3C28);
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
/* ADDRESS: MAIN 0x000e39bf */
#define SELECT_MODE(Mode)                                                                                              \
    {                                                                                                                  \
        if (Self->ViewMode != (Mode))                                                                                  \
            SetFinanceViewMode(Mode, Self);                                                                            \
    }
void TGeldmenuform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TFinanceWindowState *Self)
{
    if (Shift == 0 || Shift == 1) { /* ssShift */
        switch (*Key) {
            case VK_RETURN:
            case VK_ESCAPE:
                CloseFinanceWindow(Self);
                break;
            case VK_SPACE:
                TControl__BringToFront(MainScreenFormPtr);
                break;
            case VK_LEFT:
                SetFinanceViewMode(FinancePreviousMode[(int8_t)Self->ViewMode], Self);
                break;
            case VK_RIGHT:
                SetFinanceViewMode(FinanceNextMode[(int8_t)Self->ViewMode], Self);
                break;
            case '1':
                SELECT_MODE(0)
                break;
            case '2':
                SELECT_MODE(1)
                break;
            case '3':
                SELECT_MODE(2)
                break;
            case '4':
                SELECT_MODE(3)
                break;
            case '5':
                SELECT_MODE(4)
                break;
            case '6':
                SELECT_MODE(5)
                break;
            default:
                THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
                break;
        }
    } else if (Shift == 2) { /* ssAlt */
        if (*Key == 115) {   /* VK_F4 */
            *Key = 255;
            CloseFinanceWindow(Self);
        }
    }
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
