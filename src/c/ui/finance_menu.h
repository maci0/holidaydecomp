/* finance_menu.h: routines of GELDMENU.PAS the C calls. */
#ifndef FINANCE_MENU_H
#define FINANCE_MENU_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* GELDMENU.TFinanceWindowStateView: the finance window (TGeldmenuform) through its private fields. Offsets
   up to ItemBounds come from the routines here; the four embedded controls' sizes are not separated. */
#define ACCOUNT_INVESTMENTS 0x67
#define FIRST_FINANCE_ACCOUNT 0x52
#define PREVIOUS_TOTAL_ACCOUNT 0x5E
#define FIRST_PERIOD_ACCOUNT 0x5F
#define LAST_PERIOD_ACCOUNT 0x6A
#define PERIOD_TOTAL_ACCOUNT 0x6B
/* W->AccountValues[I - FIRST_FINANCE_ACCOUNT] with the base folded into the offset, as Delphi computes it */
#define ACCOUNT_VALUE(W, I) (*(int32_t *)((uint8_t *)(W) + (I) * 4 + 0x49))
typedef struct {
    int32_t Rows[120][8]; /* by sample, series from 1 */
    int32_t MaxValue, MinValue;
    uint8_t Count, First;
} TFinanceHistory;
typedef struct TFinanceWindowState {
    TFormFields Form;
    void *Heading, *Image, *Menu; /* TImage */
    uint8_t ViewMode;
    uint8_t *WindowLabels;     /* ^TFinanceWindowLabels */
    uint8_t *CloseLabelBank;   /* ^TFinanceCloseLabelView */
    int32_t AccountValues[29]; /* accounts FIRST_FINANCE_ACCOUNT..0x6E */
    uint8_t PressedButton;
    TPoint DragOffset, DragPosition;
    uint8_t SavedMainMenuItemIndex;
    void *Bitmaps[15];              /* TBitmap */
    TFinanceHistory *HistoryGraphs; /* ^array[2..5] */
    TBitmapButton MenuButton;
    TTextLabel PrimaryCaption, SecondaryCaption, ValueCaption;
    TItemBounds *ItemBounds;
    uint8_t TitleDoubleClick;
    TBitmapToggle ValueToggle; /* TFinanceValueToggle */
} TFinanceWindowState;

extern void *SelectFinanceItemImage(int8_t ItemIndex, TFinanceWindowState *Window);
extern void RestoreFinanceItemBackground(uint8_t ItemIndex, void *Window);
extern void DrawFinanceText(uint8_t A, uint8_t B, void *Text, void *Window);
extern void RestoreFinanceReleasedItem(uint8_t ItemIndex, TFinanceWindowState *Window);
extern void DrawFinancePressedItem(int8_t ItemIndex, void *Window);
extern void AddFinanceAccountValue(int8_t AccountIndex, int32_t Amount, TFinanceWindowState *Window);
extern int32_t GetFinanceAccountValue(int8_t AccountIndex, TFinanceWindowState *Window);
extern void RefreshFinanceAccountSummary(TFinanceWindowState *Window);
extern void RefreshFinanceAccountTotals(TFinanceWindowState *Window);
extern void DrawFinanceHistoryGraphs(void *Window);
extern void HideFinanceValueControls(void *Window);
extern void RefreshFinanceValueCaptions(void *Window);
extern void RedrawFinanceWindow(TFinanceWindowState *Window);
extern void DrawFinanceMenuSelection(void *Window);
extern int32_t SumRecentFinanceHistory(uint8_t SeriesIndex, TFinanceWindowState *Window);
extern void SetFinanceViewMode(uint8_t Mode, TFinanceWindowState *Window);
extern void RefreshFinanceTotalsIfVisible(TFinanceWindowState *Window);
extern void DrawFinanceAccountValues(void *Window);
extern void DrawFinanceViewLabels(void *Window);
extern void ShowFinanceWindow(TFinanceWindowState *Window);
extern void CloseFinanceWindow(void *Window);
extern void InitializeFinanceWindow(void *Window);
extern void ReleaseFinanceWindowResources(TFinanceWindowState *Window);
extern void *TFinanceBackgroundBitmapView__SelectBitmap(uint8_t ItemIndex, void *Self);
extern void ReadFinanceWindowState(void *Stream, TFinanceWindowState *Window);
extern void WriteFinanceWindowState(void *Stream, TFinanceWindowState *Window);

#endif
