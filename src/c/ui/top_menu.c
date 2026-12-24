/* UBERMENU.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "ui/build_menu.h"
#include "game/game_data.h"
#include "game/map_queries.h"
#include "game/map.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "ui/game_over.h"
#include "game/world_objects.h"
#include "game/sound.h"
#include "ui/top_menu.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100123 */
void RefreshMenu(void)
{
    if (MenuState->Form.Visible != 0) {
        DrawMenuRows(MenuMode);
        TControl__Refresh(MenuState->bild);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010014c */
void TMenuRepairButton__Activate(void *Self)
{
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        RepairBuilding((TObject)MenuEntries[MenuSelectedIndex], 1);
        DrawMenuRows(MenuMode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010017f */
/* FRAME 4 */
void TMenuLocateButton__Activate(void *Self)
{
    if (MenuSelectedIndex <= MenuLastEntryIndex)
        RecenterMainMapViewport(MenuEntries[MenuSelectedIndex]->TileX, MenuEntries[MenuSelectedIndex]->TileY,
                                MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001001b2 */
/* FRAME 4 */
void TMenuDecreaseButton__Activate(void *Self)
{
    struct {
        TMenuEntryView *Entry;
    } L; /* with Entries^[Selected]^ */
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        _AX = MenuMode;
        if (_AX == 0 || _AX == 1) {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Building.UnitFee = StepFeeDown(L.Entry->u.Building.UnitFee);
        } else {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Category.CategoryPrice = StepPriceDown(L.Entry->u.Category.CategoryPrice);
        }
        DrawMenuRows(MenuMode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100235 */
/* FRAME 4 */
void TMenuIncreaseButton__Activate(void *Self)
{
    struct {
        TMenuEntryView *Entry;
    } L; /* with Entries^[Selected]^ */
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        _AX = MenuMode;
        if (_AX == 0 || _AX == 1) {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Building.UnitFee = StepFeeUp(L.Entry->u.Building.UnitFee);
        } else {
            L.Entry = MenuEntries[MenuSelectedIndex];
            L.Entry->u.Category.CategoryPrice = StepPriceUp(L.Entry->u.Category.CategoryPrice, L.Entry->BuildingKind);
        }
        DrawMenuRows(MenuMode);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001002bc */
void TMenuCloseButton__Activate(void *Self)
{
    HideMenu(MenuWindowOffset);
    ReleaseMenuResources(MenuWindowOffset);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001002d9 */
#define ROW_FONT MenuRowFonts[(int8_t)(L.Index == MenuSelectedIndex)]
#define MENU_DC TCanvas__GetHandle(TImage__GetCanvas(MenuState->bild))
#define MENU_BACKGROUND_DC TCanvas__GetHandle(TBitmap__GetCanvas(MenuState->BackgroundBitmap))
#define DRAW_GAUGE(Left, SourceX)                                                                                      \
    BitBlt(MENU_DC, Left, L.Count * 16 + 47, 32, 16,                                                                   \
           TCanvas__GetHandle(TBitmap__GetCanvas(MenuState->PercentGaugeBitmap)), SourceX, 0, SRCCOPY)
/* one of ten 32-pixel gauges, the fullest first */
#define GAUGE_X(Percent) (int)LONG_PRODUCT(32L, LONG_DIFFERENCE(LONG_QUOTIENT(10L, LONG_DIFFERENCE(1L, Percent)), 9L))
#define OCCUPANCY_PERCENT                                                                                              \
    LONG_QUOTIENT((int32_t)PlacementRules[L.With->BuildingKind].Capacity,                                              \
                  LONG_PRODUCT(100L, (int32_t)L.With->u.Building.ClassZeroCount))
#define CONDITION_PERCENT LONG_QUOTIENT(127L, LONG_PRODUCT(100L, (int32_t)L.With->Condition))
/* FRAME 274 */
void DrawMenuRows(uint16_t UnusedMode)
{
    struct {
        uint8_t Temp[256];
        TMenuEntryView *With; /* with Entries^[Index]^ */
        int Index, Count;
        TRegionChildNode *SecondChild, *FirstChild;
        int UnusedFrameWord;
    } L;
    L.UnusedFrameWord = 0;
    BitBlt(MENU_DC, 0, 47, 290, 201, MENU_BACKGROUND_DC, 0, 47, SRCCOPY);
    BitBlt(MENU_DC, 200, 265, 67, 16, MENU_BACKGROUND_DC, 200, 67, SRCCOPY);
    _AX = MenuMode;
    if (_AX == 0 || _AX == 1) {
        L.FirstChild = FirstRegionChildHead;
        L.Count = 0;
        for (;;) {
            if (L.FirstChild == 0)
                break;
            L.With = (TMenuEntryView *)L.FirstChild;
            if (L.Count <= 500 && FAR_CELL(uint8_t, TileOwnerIdMap, L.With->TileX, L.With->TileY, _DX) == 1 &&
                PlacementRules[L.With->BuildingKind].ClassID == MenuMode) {
                MenuEntries[L.Count] = (TMenuEntryView *)L.FirstChild;
                L.Count++;
            }
            L.FirstChild = L.FirstChild->Next;
        }
    } else {
        L.SecondChild = SecondRegionChildHead;
        L.Count = 0;
        for (;;) {
            if (L.SecondChild == 0)
                break;
            L.With = (TMenuEntryView *)L.SecondChild;
            if (L.Count <= 500 && FAR_CELL(uint8_t, TileOwnerIdMap, L.With->TileX, L.With->TileY, _DX) == 1 &&
                PlacementRules[L.With->BuildingKind].ClassID == MenuMode) {
                MenuEntries[L.Count] = (TMenuEntryView *)L.SecondChild;
                L.Count++;
            }
            L.SecondChild = L.SecondChild->Next;
        }
    }
    MenuLastEntryIndex = L.Count - 1;
    MenuState->ScrollBar.Maximum = MaxInt32(0, (int32_t)(MenuLastEntryIndex - 11));
    VMT_METHOD(TDrawMethod, MenuState->ScrollBar.Control, VMT_DRAW)(*(TObject *)&MenuState->bild,
                                                                    &MenuState->ScrollBar);
    for (L.Count = 0;; L.Count++) {
        L.Index = (int)LONG_SUM((int32_t)L.Count, MenuState->ScrollBar.Value);
        if (L.Index <= MenuLastEntryIndex) {
            _AX = MenuMode;
            if (_AX == 0 || _AX == 1) {
                L.With = MenuEntries[L.Index];
                DrawBitmapText(*(TObject *)&MenuState->bild, ROW_FONT, 8, L.Count * 16 + 48, 100, 0, 0,
                               BuildingShortNames[L.With->BuildingKind]);
                DRAW_GAUGE(108, GAUGE_X(OCCUPANCY_PERCENT));
                DrawBitmapText(*(TObject *)&MenuState->bild, ROW_FONT, 108, L.Count * 16 + 48, 32, 0, 1,
                               (IntToStr(L.Temp, OCCUPANCY_PERCENT), L.Temp));
                DRAW_GAUGE(180, GAUGE_X(CONDITION_PERCENT));
                DrawBitmapText(*(TObject *)&MenuState->bild, ROW_FONT, 180, L.Count * 16 + 48, 32, 0, 1,
                               (IntToStr(L.Temp, CONDITION_PERCENT), L.Temp));
                DrawBitmapText(
                    *(TObject *)&MenuState->bild, ROW_FONT, 190, L.Count * 16 + 48, 100, 0, 2,
                    (FormatScaledInteger(L.Temp, LONG_DIFFERENCE(BuildingPrices[L.With->BuildingKind].MaintenanceCost,
                                                                 (int32_t)L.With->u.Building.ClassZeroCount *
                                                                     L.With->u.Building.UnitFee)),
                     L.Temp));
            } else {
                L.With = MenuEntries[L.Index];
                DrawBitmapText(*(TObject *)&MenuState->bild, ROW_FONT, 8, L.Count * 16 + 48, 100, 0, 0,
                               BuildingShortNames[L.With->BuildingKind]);
                DRAW_GAUGE(108, RIGHT_FIRST(_DX, 9, -, ((int)L.With->u.Category.AllocatedPercent - 1) / 10) * 32);
                DrawBitmapText(*(TObject *)&MenuState->bild, ROW_FONT, 108, L.Count * 16 + 48, 32, 0, 1,
                               (IntToStr(L.Temp, (int32_t)L.With->u.Category.AllocatedPercent), L.Temp));
                DRAW_GAUGE(180, GAUGE_X(CONDITION_PERCENT));
                DrawBitmapText(*(TObject *)&MenuState->bild, ROW_FONT, 180, L.Count * 16 + 48, 32, 0, 1,
                               (IntToStr(L.Temp, CONDITION_PERCENT), L.Temp));
                DrawBitmapText(
                    *(TObject *)&MenuState->bild, ROW_FONT, 190, L.Count * 16 + 48, 100, 0, 2,
                    (FormatScaledInteger(
                         L.Temp,
                         LONG_DIFFERENCE(BuildingPrices[L.With->BuildingKind].MaintenanceCost,
                                         LONG_QUOTIENT(100L, LONG_PRODUCT((int32_t)L.With->u.Category.AllocatedPercent,
                                                                          L.With->u.Category.CategoryPrice)))),
                     L.Temp));
            }
        }
        if (L.Count == 11)
            break;
    }
    if (MenuSelectedIndex <= MenuLastEntryIndex) {
        _AX = MenuMode;
        if (_AX == 0 || _AX == 1) {
            L.With = MenuEntries[MenuSelectedIndex];
            DrawBitmapText(*(TObject *)&MenuState->bild, 9, 200, 265, 67, 0, 1,
                           (FormatScaledInteger(L.Temp, L.With->u.Building.UnitFee / 4), L.Temp));
        } else {
            L.With = MenuEntries[MenuSelectedIndex];
            DrawBitmapText(
                *(TObject *)&MenuState->bild, 9, 200, 265, 67, 0, 1,
                (FormatScaledHundredths(L.Temp, LONG_QUOTIENT((int32_t)PlacementRules[L.With->BuildingKind].Capacity,
                                                              L.With->u.Category.CategoryPrice * 100 / 30)),
                 L.Temp));
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100be9 */
void TMenuScrollBar__Activate(void *Self)
{
    DrawMenuRows(MenuMode);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00100bfb */
#define MENU_FORM ((Tumenuform *)MenuWindowOffset)
#define MENU_CANVAS_DC TCanvas__GetHandle(TImage__GetCanvas(MENU_FORM->bild))
#define DRAW_MODE_BUTTON(Slot, Mode)                                                                                   \
    BitBlt(MENU_CANVAS_DC, (Slot) * 25 + 8, 286, 25, 25, L.SourceDC, (Mode) * 25 + 264, 0, SRCCOPY)
#define DRAW_HEADING(Text, Second)                                                                                     \
    DrawBitmapText(*(TObject *)&MENU_FORM->bild, 9, 180, 249, 103, 0, 1,                                               \
                   (Text, PStrCat(L.Temp, CODE_LITERAL(0xBF9)), /* '_' */                                              \
                    PStrCat(L.Temp, Second), L.Temp))
/* FRAME 260 */
void NEAR DrawMenuModeHeader(int SelectedMode)
{
    struct {
        uint8_t Temp[256];
        uint16_t SourceDC;
        int ButtonIndex;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(DisabledButtonBitmap));
    for (L.ButtonIndex = 0;; L.ButtonIndex++) {
        if (L.ButtonIndex < 7) {
            DRAW_MODE_BUTTON(L.ButtonIndex, L.ButtonIndex);
            ARM_ENDS();
        } else
            DRAW_MODE_BUTTON(L.ButtonIndex, L.ButtonIndex + 1);
        if (L.ButtonIndex == 10)
            break;
    }
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(ButtonBitmap));
    BitBlt(MENU_CANVAS_DC, 184, 249, 99, 16, TCanvas__GetHandle(TBitmap__GetCanvas(MENU_FORM->BackgroundBitmap)), 184,
           249, SRCCOPY);
    _AX = SelectedMode;
    if (_AX == 0 || _AX == 1) {
        DRAW_HEADING(PStrLoad(L.Temp, MenuTextLines[6]), MenuTextLines[7]);
        ARM_ENDS();
    } else
        DRAW_HEADING(GetMappedCategoryName(L.Temp, (uint8_t)SelectedMode), CurrencyTextPtr);
    if (SelectedMode < 7) {
        DRAW_MODE_BUTTON(SelectedMode, SelectedMode);
        MENU_FORM->ScrollBar.Value = 0;
        DrawMenuRows(SelectedMode);
        ARM_ENDS();
    } else {
        DRAW_MODE_BUTTON(SelectedMode - 1, SelectedMode);
        MENU_FORM->ScrollBar.Value = 0;
        DrawMenuRows(SelectedMode);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100e8b */
void MenuControlNoOp(void *UnusedReceiver)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100e92 */
void HideMenu(void *Window)
{
    TForm__Hide(Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00100ea8 */
#define ENABLE(Button) VMT_METHOD(TDrawMethod, Menu->Button, VMT_ENABLE)(*(TObject *)&Menu->bild, &Menu->Button)
#define DRAW_LABEL(FontIndex, Left, Top, Width, Alignment, Text)                                                       \
    DrawBitmapText(*(TObject *)&Menu->bild, FontIndex, Left, Top, Width, 0, Alignment, Text)
#define JOIN(Text, Offset) (PStrLoad(Temp, Text), PStrCat(Temp, CODE_LITERAL(Offset)), Temp)
#define PERCENT_HEADING(Text) JOIN(Text, 0xEA3)                                  /* '_%' */
#define TWO_LINES(Text, Second) (JOIN(Text, 0xEA6), PStrCat(Temp, Second), Temp) /* '_' */
/* FRAME 256 */
void ShowMenu(Tumenuform *Menu)
{
    uint8_t Temp[256];
    InitializeMenu(Menu);
    TControl__SetTop((int)(DisplayHeight - Menu->Form.Height) / 2, Menu);
    TControl__SetLeft((int)(DisplayWidth - Menu->Form.Width) / 2, Menu);
    TCanvas__Draw(0, 0, *(TObject *)&Menu->BackgroundBitmap, TImage__GetCanvas(Menu->bild));
    ENABLE(ScrollBar.Control);
    ENABLE(RepairButton.Control);
    ENABLE(LocateButton.Control);
    ENABLE(DecreaseButton.Control);
    ENABLE(IncreaseButton.Control);
    ENABLE(CloseButton.Control);
    DrawMenuModeHeader(MenuMode);
    DRAW_LABEL(1, 16, 1, 320, 1, MenuTextLines[0]);
    DRAW_LABEL(9, 8, 32, 100, 0, MenuTextLines[1]);
    DRAW_LABEL(9, 80, 32, 70, 0, PERCENT_HEADING(MenuTextLines[2]));
    DRAW_LABEL(9, 170, 32, 60, 0, PERCENT_HEADING(MenuTextLines[3]));
    DRAW_LABEL(9, 205, 32, 100, 2, TWO_LINES(MenuTextLines[4], CurrencyTextPtr));
    DRAW_LABEL(9, 180, 249, 103, 1, TWO_LINES(MenuTextLines[6], MenuTextLines[7]));
    DrawMenuRows(MenuMode);
    TControl__Refresh(Menu->bild);
    TForm__Show(MenuWindowOffset);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00101141 */
#define READ_MENU_TEXT(Index)                                                                                          \
    READ_LINE(L.DataFile, L.DataLine);                                                                                 \
    PStrStore(L.DataLine, MenuTextLines[Index], 255)
/* FRAME 768 */
void LoadMenuText(void *UnusedReceiver)
{
    struct {
        uint8_t Temp[256], DataLine[256];
        TText DataFile;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x1137)), L.Temp)); /* umenu.txt */
    ResetText(L.DataFile);
    READ_MENU_TEXT(0);
    READ_MENU_TEXT(1);
    READ_MENU_TEXT(2);
    READ_MENU_TEXT(3);
    READ_MENU_TEXT(4);
    READ_MENU_TEXT(5);
    READ_MENU_TEXT(6);
    READ_MENU_TEXT(7);
    READ_MENU_TEXT(8);
    READ_MENU_TEXT(9);
    READ_MENU_TEXT(10);
    CloseText(L.DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010145f */
#define NO_CAPTION CODE_LITERAL(0x145E)
/* FRAME 256 */
void InitializeMenu(Tumenuform *Menu)
{
    uint8_t Temp[256];
    MenuMode = 0;
    MenuSelectedIndex = 0;
    *(void *NEAR *)&MenuTextLines = GetMem(MENU_TEXT_LINES_BYTES);
    *(void *NEAR *)&MenuEntries = GetMem(MENU_ENTRIES_BYTES);
    LoadMenuText(Menu);
    CREATE_BITMAP(Menu->ScrollUpBitmap);
    CREATE_BITMAP(Menu->ScrollUpPressedBitmap);
    CREATE_BITMAP(Menu->ScrollDownBitmap);
    CREATE_BITMAP(Menu->ScrollDownPressedBitmap);
    CREATE_BITMAP(Menu->DecreaseBitmap);
    CREATE_BITMAP(Menu->DecreasePressedBitmap);
    CREATE_BITMAP(Menu->IncreaseBitmap);
    CREATE_BITMAP(Menu->IncreasePressedBitmap);
    CREATE_BITMAP(Menu->ScrollThumbBitmap);
    CREATE_BITMAP(Menu->ScrollTrackBitmap);
    CREATE_BITMAP(Menu->MenuButtonBitmap);
    CREATE_BITMAP(Menu->MenuButtonPressedBitmap);
    CREATE_BITMAP(Menu->CloseBitmap);
    CREATE_BITMAP(Menu->ClosePressedBitmap);
    CREATE_BITMAP(Menu->PercentGaugeBitmap);
    CREATE_BITMAP(Menu->BackgroundBitmap);
    LOAD_BITMAP(Temp, CODE_LITERAL(0x139B), Menu->BackgroundBitmap);        /* menu.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13A4), Menu->ScrollUpBitmap);          /* menuscu.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13B0), Menu->ScrollUpPressedBitmap);   /* menuscup.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13BD), Menu->ScrollDownBitmap);        /* menuscd.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13C9), Menu->ScrollDownPressedBitmap); /* menuscdp.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13D6), Menu->DecreaseBitmap);          /* ibblnk.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13E1), Menu->DecreasePressedBitmap);   /* ibblnkpr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13EE), Menu->IncreaseBitmap);          /* ibbrts.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x13F9), Menu->IncreasePressedBitmap);   /* ibbrtspr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1406), Menu->ScrollThumbBitmap);       /* menuscli.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1413), Menu->ScrollTrackBitmap);       /* menuscrl.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1420), Menu->MenuButtonBitmap);        /* menubu.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x142B), Menu->MenuButtonPressedBitmap); /* menubupr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1438), Menu->CloseBitmap);             /* menuexit.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1445), Menu->ClosePressedBitmap);      /* menuexpr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1452), Menu->PercentGaugeBitmap);      /* menuaus.bmp */
    TBitmapSlider__Initialize(&Menu->ScrollUpBitmap, &Menu->ScrollDownBitmap, &Menu->ScrollUpPressedBitmap,
                              &Menu->ScrollDownPressedBitmap, &Menu->ScrollThumbBitmap, &Menu->ScrollTrackBitmap, 299,
                              49, 16, 197, VMT_OFFSET(TNativeMenuScrollBar_VMT), &Menu->ScrollBar);
    Menu->ScrollBar.Minimum = 0;
    Menu->ScrollBar.Value = 0;
    TBitmapButton__Initialize(&Menu->MenuButtonBitmap, &Menu->MenuButtonPressedBitmap, MenuTextLines[9], 9, 8, 261, 80,
                              20, VMT_OFFSET(TNativeMenuRepairButton_VMT), &Menu->RepairButton);
    TBitmapButton__Initialize(&Menu->MenuButtonBitmap, &Menu->MenuButtonPressedBitmap, MenuTextLines[10], 9, 96, 261,
                              80, 20, VMT_OFFSET(TNativeMenuLocateButton_VMT), &Menu->LocateButton);
    TBitmapButton__Initialize(&Menu->DecreaseBitmap, &Menu->DecreasePressedBitmap, NO_CAPTION, 9, 182, 265, 16, 16,
                              VMT_OFFSET(TNativeMenuDecreaseButton_VMT), &Menu->DecreaseButton);
    TBitmapButton__Initialize(&Menu->IncreaseBitmap, &Menu->IncreasePressedBitmap, NO_CAPTION, 9, 267, 265, 16, 16,
                              VMT_OFFSET(TNativeMenuIncreaseButton_VMT), &Menu->IncreaseButton);
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TNativeMenuCloseButton_VMT), &Menu->CloseButton);
    MenuControlNoOp(Menu);
    TControl__SetHeight(320, Menu);
    TControl__SetWidth(320, Menu);
    TControl__SetHeight(320, Menu->bild);
    TControl__SetWidth(320, Menu->bild);
    TControl__SetTop(0, Menu->bild);
    TControl__SetLeft(0, Menu->bild);
    TControl__SetTop((int)(DisplayHeight - Menu->Form.Height) / 2, Menu);
    TControl__SetLeft((int)(DisplayWidth - Menu->Form.Width) / 2, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00101b24 */
void ReleaseMenuResources(Tumenuform *Menu)
{
    FreeMem(MenuTextLinesPtr, MENU_TEXT_LINES_BYTES);
    FreeMem(MenuEntriesPtr, MENU_ENTRIES_BYTES);
    TObject__Free(Menu->ScrollUpBitmap);
    TObject__Free(Menu->ScrollUpPressedBitmap);
    TObject__Free(Menu->ScrollDownBitmap);
    TObject__Free(Menu->ScrollDownPressedBitmap);
    TObject__Free(Menu->DecreaseBitmap);
    TObject__Free(Menu->DecreasePressedBitmap);
    TObject__Free(Menu->IncreaseBitmap);
    TObject__Free(Menu->IncreasePressedBitmap);
    TObject__Free(Menu->ScrollThumbBitmap);
    TObject__Free(Menu->ScrollTrackBitmap);
    TObject__Free(Menu->MenuButtonBitmap);
    TObject__Free(Menu->MenuButtonPressedBitmap);
    TObject__Free(Menu->CloseBitmap);
    TObject__Free(Menu->ClosePressedBitmap);
    TObject__Free(Menu->PercentGaugeBitmap);
    TObject__Free(Menu->BackgroundBitmap);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00101c3b */
#define BUTTON_PRESSED(Button)                                                                                         \
    VMT_METHOD(TPointerMethod, Self->Button.Control, VMT_MOUSE_DOWN)(X, Y, *(TObject *)&Self->bild, &Self->Button)
void Tumenuform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, Tumenuform *Self)
{
    Self->TitleDragging = 0;
    if (Shift & 8) { /* ssLeft */
        if (X >= 8 && X <= 283 && Y >= 287 && Y <= 312) {
            MenuMode = (X - 8) / 25;
            if ((int)MenuMode >= 7)
                MenuMode++;
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        }
        if (X >= 8 && X <= 300 && Y >= 48 && Y <= 240) {
            MenuSelectedIndex = (int)LONG_SUM((int32_t)((Y - 48) / 16), Self->ScrollBar.Value);
            DrawMenuRows(MenuMode);
            TControl__Refresh(Self->bild);
        }
        if (HandleSliderMouseDown(X, Y, *(TObject *)&Self->bild, &Self->ScrollBar) || BUTTON_PRESSED(RepairButton) ||
            BUTTON_PRESSED(LocateButton) || BUTTON_PRESSED(DecreaseButton) || BUTTON_PRESSED(IncreaseButton) ||
            BUTTON_PRESSED(CloseButton))
            TControl__Refresh(Self->bild);
        else if (X >= 16) {
            _AX = X;
            if ((int)_AX <= Self->Form.Width && Y >= 0 && Y < 16) {
                Self->TitleDragging = 1;
                GetCursorPos(&Self->TitleDragOffset);
                Self->TitleDragOffset.X = Self->TitleDragOffset.X - Self->Form.Left;
                Self->TitleDragOffset.Y = Self->TitleDragOffset.Y - Self->Form.Top;
                if (Self->TitleCollapsed == 0) {
                    Self->TitleExpandedHeight = Self->Form.Height;
                    TControl__SetHeight(16, Self);
                }
                Self->TitleCollapsed = (Shift & 0x40) != 0; /* ssDouble */
            }
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00101e54 */
void Tumenuform__BildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, Tumenuform *Self)
{
    if (Shift == 8 && HandleSliderMouseMove(X, Y, *(TObject *)&Self->bild, &Self->ScrollBar)) /* only ssLeft */
        TControl__Refresh(Self->bild);
    if (Self->TitleDragging != 0 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&Self->TitleDragPosition);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->TitleDragPosition.X - Self->TitleDragOffset.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->TitleDragPosition.Y - Self->TitleDragOffset.Y))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00101f18 */
#define BUTTON_RELEASED(Button)                                                                                        \
    VMT_METHOD(TPointerMethod, Self->Button.Control, VMT_MOUSE_UP)(X, Y, *(TObject *)&Self->bild, &Self->Button)
void Tumenuform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, Tumenuform *Self)
{
    if (HandleSliderMouseUp(X, Y, *(TObject *)&Self->bild, &Self->ScrollBar) || BUTTON_RELEASED(RepairButton) ||
        BUTTON_RELEASED(LocateButton) || BUTTON_RELEASED(DecreaseButton) || BUTTON_RELEASED(IncreaseButton) ||
        BUTTON_RELEASED(CloseButton))
        TControl__Refresh(Self->bild);
    else if (Self->TitleDragging != 0 && Self->TitleCollapsed == 0)
        TControl__SetHeight(Self->TitleExpandedHeight, Self);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0010202b */
#define ACTIVATE(Button) VMT_METHOD(TPlainMethod, Self->Button.Control, VMT_ACTIVATE)(&Self->Button)
#ifdef ENGLISH
#define RESET_MENU_SELECTION() (MenuState->ScrollBar.Value = 0, MenuSelectedIndex = 0)
#define MENU_SCROLL_VALUE(Left, Right) MaxInt32(0, MinInt32(Left, Right))
#else
#define RESET_MENU_SELECTION() ((void)0)
#define MENU_SCROLL_VALUE(Left, Right) MinInt32(Left, Right)
#endif
void Tumenuform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, Tumenuform *Self)
{
    if (Shift == 0 || Shift == 1) {
        _AX = *Key;
        if (_AX == 27 || _AX == 32) { /* Escape, Space */
            HideMenu(Self);
        } else if (_AX == 'R') {
            ACTIVATE(RepairButton);
            TControl__Refresh(Self->bild);
        } else if (_AX == 37) { /* Left */
            if (MenuMode == 0)
                MenuMode = 11;
            else
                MenuMode--;
            if (MenuMode == 7)
                MenuMode = 6;
            RESET_MENU_SELECTION();
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 39) { /* Right */
            if (MenuMode == 11)
                MenuMode = 0;
            else
                MenuMode++;
            if (MenuMode == 7)
                MenuMode = 8;
            RESET_MENU_SELECTION();
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 38) { /* Up */
            if (MenuSelectedIndex > 0)
                MenuSelectedIndex--;
            DrawMenuModeHeader(MenuMode);
            if ((int32_t)MenuSelectedIndex > MenuState->ScrollBar.Value) {
                MenuState->ScrollBar.Value =
                    MENU_SCROLL_VALUE((int32_t)MenuSelectedIndex, (int32_t)(MenuLastEntryIndex - 11));
                VMT_METHOD(TDrawMethod, MenuState->ScrollBar.Control, VMT_DRAW)(*(TObject *)&MenuState->bild,
                                                                                &MenuState->ScrollBar);
            }
            DrawMenuRows(MenuSelectedIndex);
            TControl__Refresh(Self->bild);
        } else if (_AX == 40) { /* Down */
            if (MenuSelectedIndex < MenuLastEntryIndex)
                MenuSelectedIndex++;
            DrawMenuModeHeader(MenuMode);
            if (MenuSelectedIndex >= 11) {
                MenuState->ScrollBar.Value =
                    MENU_SCROLL_VALUE((int32_t)(MenuSelectedIndex - 11), (int32_t)MenuLastEntryIndex);
                VMT_METHOD(TDrawMethod, MenuState->ScrollBar.Control, VMT_DRAW)(*(TObject *)&MenuState->bild,
                                                                                &MenuState->ScrollBar);
            }
            DrawMenuRows(MenuSelectedIndex);
            TControl__Refresh(Self->bild);
        } else if (_AX == 187 || _AX == 107) { /* plus, keypad plus */
            ACTIVATE(IncreaseButton);
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 189 || _AX == 109) { /* minus, keypad minus */
            ACTIVATE(DecreaseButton);
            DrawMenuModeHeader(MenuMode);
            TControl__Refresh(Self->bild);
        } else if (_AX == 13) { /* Enter */
            ACTIVATE(LocateButton);
            TControl__Refresh(Self->bild);
        }
    } else if (Shift == 2 && *Key == 115) { /* Alt+F4 */
        *Key = 255;
        HideMenu(Self);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001022be */
/* FRAME 2 */
uint16_t NEAR GetConstructionBankOffset(uint16_t TileX, uint16_t TileY)
{
    uint16_t Result;
    switch (ReadBoundedTerrainBaseKind(TileX, TileY)) {
        case 0: /* sand */
            Result = 0;
            break;
        case 1: /* grass */
            Result = 15;
            break;
        case 2: /* water */
            Result = 95;
            break;
        case 3:
            Result = 95;
            break;
        case 4: /* grass and sand */
        case 5:
            Result = 30;
            break;
        default:
            Result = 0;
            break;
    }
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0010232a */
#define NEIGHBOR_KIND(OffsetX, OffsetY) ReadBoundedTerrainBaseKind(TileX OffsetX, TileY OffsetY)
#define ROAD_OR_BRIDGE_AT(OffsetX, OffsetY)                                                                            \
    ((NEIGHBOR_KIND(OffsetX, OffsetY) >= FIRST_ROAD_TERRAIN &&                                                         \
      NEIGHBOR_KIND(OffsetX, OffsetY) <= LAST_RIVER_BRIDGE_TERRAIN) ||                                                 \
     (NEIGHBOR_KIND(OffsetX, OffsetY) >= FIRST_BRIDGE_SPAN_TERRAIN &&                                                  \
      NEIGHBOR_KIND(OffsetX, OffsetY) <= LAST_BRIDGE_SPAN_TERRAIN))
#define PLACE_BRIDGE(Variant)                                                                                          \
    TerrainKind = FIRST_RIVER_BRIDGE_TERRAIN + Variant;                                                                \
    MAP_CELL(StructureTileKindMap, TileX, TileY) = 11;                                                                 \
    MAP_CELL(TileVisualVariantMap, TileX, TileY) = Variant
#define TERRAIN_FOR(Mask, Kind)                                                                                        \
    case Mask:                                                                                                         \
        TerrainKind = Kind;                                                                                            \
        ARM_ENDS();                                                                                                    \
        break
/* A river tile gets the bridge across it, land the road piece that joins its neighbors. */
/* FRAME 6 */
uint16_t NEAR SelectConnectedConstructionTile(uint16_t TileX, uint16_t TileY)
{
    uint16_t Result;
    uint16_t NeighborMask; /* 1 east, 2 south, 4 west, 8 north */
    uint16_t TerrainKind;
    NeighborMask = 0;
    if (ReadBoundedTerrainBaseKind(TileX, TileY) >= FIRST_RIVER_BRIDGE_TERRAIN) {
        TerrainKind = ReadBoundedTerrainBaseKind(TileX, TileY);
        _AX = ReadBoundedTerrainBaseKind(TileX, TileY);
        if (_AX == 59) {
            PLACE_BRIDGE(0);
            ARM_ENDS();
        } else if (_AX == 60) {
            PLACE_BRIDGE(2);
            ARM_ENDS();
        } else if (_AX == 61) {
            PLACE_BRIDGE(1);
            ARM_ENDS();
        } else if (_AX == 62) {
            PLACE_BRIDGE(3);
        }
        Result = TerrainKind;
        ARM_ENDS();
    } else {
        RefreshTerrainTile((uint8_t)TileX, (uint8_t)TileY);
        if (ROAD_OR_BRIDGE_AT(+1, +0))
            NeighborMask = NeighborMask + 1;
        if (ROAD_OR_BRIDGE_AT(+0, +1))
            NeighborMask = NeighborMask + 2;
        if (ROAD_OR_BRIDGE_AT(-1, +0))
            NeighborMask = NeighborMask + 4;
        if (ROAD_OR_BRIDGE_AT(+0, -1))
            NeighborMask = NeighborMask + 8;
        switch (NeighborMask) {
            TERRAIN_FOR(0, 10);
            TERRAIN_FOR(1, 11);
            TERRAIN_FOR(2, 10);
            TERRAIN_FOR(3, 19);
            TERRAIN_FOR(4, 11);
            TERRAIN_FOR(5, 11);
            TERRAIN_FOR(6, 18);
            TERRAIN_FOR(7, 13);
            TERRAIN_FOR(8, 10);
            TERRAIN_FOR(9, 20);
            TERRAIN_FOR(10, 10);
            TERRAIN_FOR(11, 14);
            TERRAIN_FOR(12, 17);
            TERRAIN_FOR(13, 15);
            TERRAIN_FOR(14, 12);
            TERRAIN_FOR(15, 16);
        }
        Result = GetConstructionBankOffset(TileX, TileY) + TerrainKind;
    }
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010261a */
/* FRAME 6 */
uint16_t NEAR SelectConstructionCrossingTile(uint16_t TileX, uint16_t TileY)
{
    uint16_t Result, UnusedFrameWord, TerrainKind;
    UnusedFrameWord = 0;
    (void)UnusedFrameWord;
    TerrainKind = ReadBoundedTerrainBaseKind(TileX, TileY);
    _AX = ReadBoundedTerrainSlopeKind(TileX, TileY);
    if (_AX == 16) {
        if (((ReadBoundedTileVisualVariant(TileX + 1, TileY) == 4 ||
              ReadBoundedTileVisualVariant(TileX + 1, TileY) == 0 ||
              ReadBoundedTileVisualVariant(TileX + 1, TileY) == 2) &&
             ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 95 &&
             ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 100) ||
            ((ReadBoundedTileVisualVariant(TileX - 1, TileY) == 4 ||
              ReadBoundedTileVisualVariant(TileX - 1, TileY) == 0 ||
              ReadBoundedTileVisualVariant(TileX - 1, TileY) == 2) &&
             ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 95 &&
             ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 100)) {
            TerrainKind = 99;
            StructureTileKindMap[TileX][TileY] = 52;
            TileVisualVariantMap[TileX][TileY] = 4;
        } else {
            TerrainKind = 100;
            StructureTileKindMap[TileX][TileY] = 52;
            TileVisualVariantMap[TileX][TileY] = 5;
        }
    } else if (_AX == 0) {
        TerrainKind = 95;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 0;
    } else if (_AX == 1) {
        TerrainKind = 96;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 1;
    } else if (_AX == 2) {
        TerrainKind = 97;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 2;
    } else if (_AX == 3) {
        TerrainKind = 98;
        StructureTileKindMap[TileX][TileY] = 52;
        TileVisualVariantMap[TileX][TileY] = 3;
    }
    Result = TerrainKind;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00102831 */
#define KEEP_LINE(OnStartLine)                                                                                         \
    {                                                                                                                  \
        if (OnStartLine)                                                                                               \
            Result = 1;                                                                                                \
        else                                                                                                           \
            Result = 0;                                                                                                \
    }
/* FRAME 2 */
uint8_t CanExtendConstructionDragLine(uint16_t TileX, uint16_t TileY)
{ /* on a slope or a bridge the line keeps the row or column it started in */
    uint8_t Result;
    if ((ReadBoundedStructureTileKind(TileX, TileY) == 255 || ReadBoundedStructureTileKind(TileX, TileY) == 12) &&
        ReadBoundedTerrainBaseKind(TileX, TileY) != 3 && ReadBoundedTerrainBaseKind(TileX, TileY) != 2 &&
        (DragStartTerrainKind == 0 || DragStartTerrainKind == 1 || DragStartTerrainKind == 4 ||
         DragStartTerrainKind == 5 || (DragStartTerrainKind >= 10 && DragStartTerrainKind <= 58) ||
         (DragStartTerrainKind >= 59 && DragStartTerrainKind <= 62))) {
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) != 16) {
            _AX = ReadBoundedTerrainSlopeKind(TileX, TileY);
            if (_AX == 0)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 1)
                KEEP_LINE(DragPreviewStartX == TileX)
            else if (_AX == 2)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 3)
                KEEP_LINE(DragPreviewStartX == TileX)
            else
                Result = 0;
        } else if (ReadBoundedTerrainBaseKind(TileX, TileY) >= 58) {
            _AX = ReadBoundedTerrainBaseKind(TileX, TileY);
            if (_AX == 59)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 60)
                KEEP_LINE(DragPreviewStartY == TileY)
            else if (_AX == 61)
                KEEP_LINE(DragPreviewStartX == TileX)
            else if (_AX == 62)
                KEEP_LINE(DragPreviewStartX == TileX)
            else
                Result = 0;
        } else
            Result = 1;
    } else
        Result = 0;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x001029d8 */
/* FRAME 2 */
uint8_t CanPlaceConstructionGroundTile(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if ((ReadBoundedStructureTileKind(TileX, TileY) == 255 || ReadBoundedStructureTileKind(TileX, TileY) == 12) &&
        ReadBoundedTerrainBaseKind(TileX, TileY) != 3 && ReadBoundedTerrainBaseKind(TileX, TileY) != 2) {
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 0 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 1 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 2 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 3)
            Result = 1;
        else
            Result = 0;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00102a82 */
uint8_t CanPlaceConstructionCrossingTile(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if (ReadBoundedTerrainBaseKind(TileX, TileY) == 3 || ReadBoundedTerrainBaseKind(TileX, TileY) == 2) /* Water */
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 16 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 0 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 1 || ReadBoundedTerrainSlopeKind(TileX, TileY) == 2 ||
            ReadBoundedTerrainSlopeKind(TileX, TileY) == 3)
            Result = 1;
        else
            Result = 0;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00102b0c */
void PlaceConstructionGroundTile(uint16_t TileX, uint16_t TileY)
{
    if (CanPlaceConstructionGroundTile(TileX, TileY)) {
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 16) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _CL = SelectConnectedConstructionTile(TileX, TileY);
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 0) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 21;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 1) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 22;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 2) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 23;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY) == 3) {
            TileVisualVariantMap[TileX][TileY] = 0;
            StructureTileKindMap[TileX][TileY] = 0xFF;
            _AX = GetConstructionBankOffset(TileX, TileY) + 24;
            _CL = _AL;
            TerrainBaseKindMap[TileX][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX + 1, TileY);
            TerrainBaseKindMap[TileX + 1][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX - 1, TileY);
            TerrainBaseKindMap[TileX - 1][TileY] = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX, TileY + 1);
            MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) = _CL;
        }
        if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= 10 &&
            ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= 58) {
            _CL = SelectConnectedConstructionTile(TileX, TileY - 1);
            MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) = _CL;
        }
        PrimaryActorTileStateMap[TileX][TileY] = 0xFF;
        SecondaryActorTileStateMap[TileX][TileY] = 0xFF;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00102e6a */
void NEAR PlaceConstructionCrossingTile(uint16_t TileX, uint16_t TileY)
{
    if (CanPlaceConstructionCrossingTile(TileX, TileY)) {
        _CL = SelectConstructionCrossingTile(TileX, TileY);
        TerrainBaseKindMap[TileX][TileY] = _CL;
        PrimaryActorTileStateMap[TileX][TileY] = 0xFF;
        SecondaryActorTileStateMap[TileX][TileY] = 0xFF;
    }
    if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX + 1, TileY);
        TerrainBaseKindMap[TileX + 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX - 1, TileY);
        TerrainBaseKindMap[TileX - 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY + 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY - 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) = _CL;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0010302a */
void RefreshAdjacentConstructionTiles(uint16_t TileX, uint16_t TileY)
{
    if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX + 1, TileY);
        TerrainBaseKindMap[TileX + 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) == 16 && ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX - 1, TileY);
        TerrainBaseKindMap[TileX - 1][TileY] = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY + 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY + 1) = _CL;
    }
    if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) == 16 && ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= 10 &&
        ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= 58) {
        _CL = SelectConnectedConstructionTile(TileX, TileY - 1);
        MAP_CELL(TerrainBaseKindMap, TileX, TileY - 1) = _CL;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103195 */
void BeginConstructionLineDrag(void)
{
    UpdateHoveredMapTile();
    if (IsValidPackedMapPoint(HoveredTilePosition)) {
        DragPreviewStartX = HoveredTileX;
        DragPreviewStartY = HoveredTileY;
        DragPreviewEndX = HoveredTileX;
        DragPreviewEndY = HoveredTileY;
        DragPreviewActiveFlag = 1;
        DragStartTerrainKind = ReadBoundedTerrainBaseKind(HoveredTileX, HoveredTileY);
        DragStartSlopeKind = ReadBoundedTerrainSlopeKind(HoveredTileX, HoveredTileY);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x001031ed */
/* FRAME 4 */
void PlaceSelectedConstructionLine(void)
{
    TPoint LastPoint;
    if (DragPreviewActiveFlag != 0)
        TryPlaceConstructionLine(DragPreviewStartY, DragPreviewStartX, DragPreviewEndY, DragPreviewEndX, &LastPoint, 1);
}
#endif

#define LINE_IS_WIDE() RIGHT_FIRST(_CX, __abs__(DISTANCE(StartX, EndX)), >, __abs__(DISTANCE(StartY, EndY)))
#define PLACE_LINE(CanPlace, Place, Tile, Last, Within, Step)                                                          \
    for (;;) {                                                                                                         \
        if (!(CanPlace(TileX, TileY) && (Within)))                                                                     \
            break;                                                                                                     \
        if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FIRST_ROAD_TERRAIN ||                                          \
             ReadBoundedTerrainBaseKind(TileX, TileY) > LAST_RIVER_BRIDGE_TERRAIN) &&                                  \
            (ReadBoundedTileOwnerId(TileX, TileY) == 0 ||                                                              \
             RIGHT_FIRST(_DX, Owner, ==, ReadBoundedTileOwnerId(TileX, TileY)))) {                                     \
            if (TileOwnerIdMap[TileX][TileY] == 0)                                                                     \
                (*NewlyOwnedTileCount)++;                                                                              \
            Place(TileX, TileY);                                                                                       \
            TileOwnerIdMap[TileX][TileY] = Owner;                                                                      \
            Changed = 1;                                                                                               \
        }                                                                                                              \
        *Last = Tile;                                                                                                  \
        Tile Step;                                                                                                     \
    }
#define FIND_CROSSING_END(Tile, Within, Step, Back)                                                                    \
    for (;;) {                                                                                                         \
        if (!(CanPlaceConstructionCrossingTile(TileX, TileY) && (Within)))                                             \
            break;                                                                                                     \
        Tile Step;                                                                                                     \
    }                                                                                                                  \
    Tile Back

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103216 */
/* FRAME 8 */
uint8_t TryPlaceOwnedTileLine(uint8_t Owner, uint8_t StartX, uint8_t StartY, uint8_t EndX, uint8_t EndY, uint8_t *LastX,
                              uint8_t *LastY, int32_t *NewlyOwnedTileCount)
{
    uint8_t Result, TileX, TileY, Changed;
    int StartSlopeKind, EndSlopeKind;
    *NewlyOwnedTileCount = 0;
    ActorFrameEnabled = 0;
    Changed = 0;
    DragPreviewStartX = StartX;
    DragPreviewStartY = StartY;
    if (DragStartTerrainKind != WATER_TERRAIN && DragStartTerrainKind != 3) {
        if (CanExtendConstructionDragLine(StartX, StartY)) {
            TileX = StartX;
            TileY = StartY;
            if (LINE_IS_WIDE()) {
                *LastY = StartY;
                if (StartX < EndX)
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileX, LastX, TileX <= EndX,
                               ++)
                else
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileX, LastX, TileX >= EndX,
                               --)
            } else {
                *LastX = StartX;
                if (StartY < EndY)
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileY, LastY, TileY <= EndY,
                               ++)
                else
                    PLACE_LINE(CanExtendConstructionDragLine, PlaceConstructionGroundTile, TileY, LastY, TileY >= EndY,
                               --)
            }
        }
    } else {
        TileX = StartX;
        TileY = StartY;
        if (LINE_IS_WIDE()) {
            if (StartX < EndX) {
                FIND_CROSSING_END(TileX, TileX <= EndX, ++, --);
            } else {
                FIND_CROSSING_END(TileX, TileX >= EndX, --, ++);
            }
        } else if (StartY < EndY) {
            FIND_CROSSING_END(TileY, TileY <= EndY, ++, --);
        } else {
            FIND_CROSSING_END(TileY, TileY >= EndY, --, ++);
        }
        StartSlopeKind = ReadBoundedTerrainSlopeKind(StartX, StartY);
        EndSlopeKind = ReadBoundedTerrainSlopeKind(TileX, TileY);
        Changed = 0;
        if ((StartSlopeKind == 0 && EndSlopeKind == 2) || (StartSlopeKind == 2 && EndSlopeKind == 0) ||
            (StartSlopeKind == 1 && EndSlopeKind == 3) || (StartSlopeKind == 3 && EndSlopeKind == 1))
            if (CanPlaceConstructionCrossingTile(StartX, StartY)) {
                TileX = StartX;
                TileY = StartY;
                if (LINE_IS_WIDE()) {
                    *LastY = StartY;
                    if (StartX < EndX)
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileX, LastX,
                                   TileX <= EndX, ++)
                    else
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileX, LastX,
                                   TileX >= EndX, --)
                } else {
                    *LastX = StartX;
                    if (StartY < EndY)
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileY, LastY,
                                   TileY <= EndY, ++)
                    else
                        PLACE_LINE(CanPlaceConstructionCrossingTile, PlaceConstructionCrossingTile, TileY, LastY,
                                   TileY >= EndY, --)
                }
            }
    }
    if (Owner == 1 && Changed)
        PlaySoundEffect(17);
    DragPreviewActiveFlag = 0;
    ActorFrameEnabled = 1;
    Result = Changed;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103c3c */
void WriteConstructionDragState(void *Stream)
{
    BlockWrite(Stream, &DragStartTerrainKind, 1, 0);
    BlockWrite(Stream, &DragStartSlopeKind, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00103c6d */
void ReadConstructionDragState(void *Stream)
{
    BlockRead(Stream, &DragStartTerrainKind, 1, 0);
    BlockRead(Stream, &DragStartSlopeKind, 1, 0);
}
#endif
