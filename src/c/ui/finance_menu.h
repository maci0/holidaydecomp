/* finance_menu.h: routines of GELDMENU.PAS the C calls. */
#ifndef FINANCE_MENU_H
#define FINANCE_MENU_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* GELDMENU.TFinanceWindowStateView: the finance window (TGeldmenuform) through its private fields. Offsets
   up to ItemBounds come from the routines here; the four embedded controls' sizes are not separated. */
#define FIRST_FINANCE_ACCOUNT 0x52
/* W->AccountValues[I - FIRST_FINANCE_ACCOUNT] with the base folded into the offset, as Delphi computes it */
#define ACCOUNT_VALUE(W, I) (*(int32_t *)((uint8_t *)(W) + (I) * 4 + 0x49))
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
    void *Bitmaps[15];      /* TBitmap */
    uint8_t *HistoryGraphs; /* ^array[2..5] of TFinanceHistory */
    TBitmapButton MenuButton;
    TTextLabel PrimaryCaption, SecondaryCaption, ValueCaption;
    TItemBounds *ItemBounds;
    uint8_t TitleDoubleClick;
    TBitmapToggle ValueToggle; /* TFinanceValueToggle */
} TFinanceWindowState;

extern void *SelectFinanceItemImage(uint8_t ItemIndex, void *Window);
extern void RestoreFinanceItemBackground(uint8_t ItemIndex, void *Window);
extern void DrawFinanceText(uint8_t A, uint8_t B, void *Text, void *Window);
extern void RestoreFinanceReleasedItem(uint8_t ItemIndex, void *Window);
extern void DrawFinancePressedItem(int8_t ItemIndex, void *Window);
extern void AddFinanceAccountValue(int8_t AccountIndex, int32_t Amount, TFinanceWindowState *Window);
extern void RefreshFinanceAccountTotals(void *Window);
extern void DrawFinanceHistoryGraphs(void *Window);
extern void HideFinanceValueControls(void *Window);
extern void RefreshFinanceValueCaptions(void *Window);
extern void RedrawFinanceWindow(TFinanceWindowState *Window);
extern void DrawFinanceMenuSelection(void *Window);
extern void SetFinanceViewMode(uint8_t Mode, TFinanceWindowState *Window);
extern void RefreshFinanceTotalsIfVisible(TFinanceWindowState *Window);
extern void DrawFinanceAccountValues(void *Window);
extern void DrawFinanceViewLabels(void *Window);
extern void ShowFinanceWindow(TFinanceWindowState *Window);
extern void CloseFinanceWindow(void *Window);
extern void InitializeFinanceWindow(void *Window);
extern void ReleaseFinanceWindowResources(TFinanceWindowState *Window);
extern void *TFinanceBackgroundBitmapView__SelectBitmap(uint8_t ItemIndex, void *Self);

#endif
