/* BAUMENU.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "ui/build_menu.h"

/* Obj->ControlBounds^[Obj->LayoutIndex, Control], LayoutIndex from 1 */
#define MENU_BOUND(Obj, Control) (((Obj)->ControlBounds - 1)[(Obj)->LayoutIndex][Control])

#ifdef __BORLANDC__ /* the control offset is formed first, in DX */
#define CONTROL_BOUNDS(Obj, Control)                                                                                   \
    (_DX = (int)(Control) << 3,                                                                                        \
     (TRect *)((uint8_t *)(Obj)->ControlBounds + ((uint16_t)(Obj)->LayoutIndex << 8) + _DX - 0x100))
#else
#define CONTROL_BOUNDS(Obj, Control) (&MENU_BOUND(Obj, Control))
#endif

/* Obj.ChoiceVariants^[Obj.BuildMode, Choice, Variant]: a building kind */
#ifdef __BORLANDC__ /* the variant's offset is formed first, in CX, then the choice's, in DX */
#define CHOICE_VARIANT(Obj, Choice, Variant)                                                                           \
    (_DX = (Choice) << 3, ((int *)((uint8_t *)((Obj)->ChoiceVariants - 9)[(Obj)->BuildMode] + _DX))[Variant])
#define ROTATED_CHOICE_KIND(Obj, Choice, Rotation)                                                                     \
    (_CX = (Rotation) << 1, _DX = (Choice) << 3,                                                                       \
     *(int *)((uint8_t *)((Obj)->ChoiceVariants - 9)[(Obj)->BuildMode] + _DX + _CX))
#else
#define CHOICE_VARIANT(Obj, Choice, Variant) (((Obj)->ChoiceVariants - 9)[(Obj)->BuildMode][Choice][Variant])
#define ROTATED_CHOICE_KIND CHOICE_VARIANT
#endif
#define CHOICE_KIND(Obj, Choice) CHOICE_VARIANT(Obj, Choice, 0)

/* the variant of the choice after the mode's last */
#ifdef __BORLANDC__ /* the choice's offset is formed first, in DX */
#define NEW_CHOICE(Obj, Mode, Variant)                                                                                 \
    (*(int *)(_DX = ((Obj)->ChoiceCounts - 9)[Mode] << 3,                                                              \
              (uint8_t *)((Obj)->ChoiceVariants - 9)[Mode] + _DX + (Variant) * 2))
#else
#define NEW_CHOICE(Obj, Mode, Variant) (((Obj)->ChoiceVariants - 9)[Mode][((Obj)->ChoiceCounts - 9)[Mode]][Variant])
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003015f */
/* FRAME 2 */
uint8_t HitTestBuildMenuControl(int X, int Y, int8_t ControlIndex, TBuildMenuState *Obj)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, CONTROL_BOUNDS(Obj, ControlIndex)->Left, CONTROL_BOUNDS(Obj, ControlIndex)->Top,
                               CONTROL_BOUNDS(Obj, ControlIndex)->Right, CONTROL_BOUNDS(Obj, ControlIndex)->Bottom);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030461 */
void TBaumenue__BaumenuebildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TBuildMenuState *Self)
{
    if (Self->PressedControl == 2 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(WindowDragCursor.X - WindowDragOffset.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(WindowDragCursor.Y - WindowDragOffset.Y))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031374 */
/* FRAME 4 */
void RestoreBuildRotationButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.RotationButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Top,
           EXTENT(MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Right),
           EXTENT(MENU_BOUND(Obj, 10).Top, MENU_BOUND(Obj, 10).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031468 */
/* FRAME 4 */
void RestoreBuildMenuRect(int X0, int Y0, int X1, int Y1, TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    _AL = Obj->LayoutIndex;
    if (_AL == 1)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.FirstLayoutBackground));
    else if (_AL == 2)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SecondLayoutBackground));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, L.SourceDC, X0, Y0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031502 */
/* FRAME 256 */
void DrawBuildMenuControlText(int8_t ControlIndex, uint16_t Alignment, uint16_t FontIndex, uint8_t *TextArg,
                              TBuildMenuState *Obj)
{
    uint8_t Text[256];
    StrParam(Text, TextArg);
    RestoreBuildMenuControlBitmap(ControlIndex, Obj);
    DrawBitmapText(
        *(TObject *)&Obj->MenuImage, FontIndex, CONTROL_BOUNDS(Obj, ControlIndex)->Left,
        CONTROL_BOUNDS(Obj, ControlIndex)->Top - 1,
        RIGHT_FIRST(_CX, CONTROL_BOUNDS(Obj, ControlIndex)->Right, -, CONTROL_BOUNDS(Obj, ControlIndex)->Left), 0,
        Alignment, Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000315e1 */
/* FRAME 256 */
void DrawBuildMenuButtonLabel(int8_t ControlIndex, uint8_t *CaptionArg, TBuildMenuState *Obj)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(
        *(TObject *)&Obj->MenuImage, 9, CONTROL_BOUNDS(Obj, ControlIndex)->Left,
        CONTROL_BOUNDS(Obj, ControlIndex)->Top + 1,
        RIGHT_FIRST(_CX, CONTROL_BOUNDS(Obj, ControlIndex)->Right, -, CONTROL_BOUNDS(Obj, ControlIndex)->Left), 0, 1,
        Caption);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000316c8 */
#define SELECTED_CHOICE(Obj) (((Obj)->SelectedChoice - 9)[(Obj)->BuildMode])
#define CHOICE_ROTATION(Obj) (((Obj)->ChoiceRotation - 9)[(Obj)->BuildMode])
#define SELECTED_RULE PlacementRules[SelectedConstructionKind]
#define SELECTED_PRICE BuildingPrices[SelectedConstructionKind]
/* a detail line from a string function, evaluated between the arguments */
#define DRAW_DETAIL(Control, Function, Value)                                                                          \
    DrawBuildMenuControlText(Control, 2, 9, (Function(Temp, Value), Temp), Obj)
/* FRAME 256 */
void DrawSelectedBuildingDetails(TBuildMenuState *Obj)
{
    uint8_t Temp[256];
    Obj->CanRotateChoice = 0;
    switch (Obj->BuildMode) {
        case 9:
        case 10:
        case 11:
        case 12:
        case 13:
        case 14:
        case 15:
        case 17:
        case 18:
        case 19:
        case 20:
            if (CHOICE_VARIANT(Obj, SELECTED_CHOICE(Obj), 1) != -1)
                Obj->CanRotateChoice = 1;
            if (Obj->CanRotateChoice != 0)
                SelectedConstructionKind = ROTATED_CHOICE_KIND(Obj, SELECTED_CHOICE(Obj), CHOICE_ROTATION(Obj));
            else
                SelectedConstructionKind = CHOICE_KIND(Obj, SELECTED_CHOICE(Obj));
            break;
    }
    DrawBuildMenuControlText(11, 1, 10, BuildingLongNames[SelectedConstructionKind], Obj);
    DRAW_DETAIL(14, FormatScaledInteger, SELECTED_PRICE.BasePrice);
    DRAW_DETAIL(17, IntToStr, SELECTED_RULE.BuildTime);
    DrawBuildMenuControlText(18, 0, 9, BuildingCategoryNames[SELECTED_RULE.Category], Obj);
    DRAW_DETAIL(20, FormatScaledInteger, SELECTED_PRICE.MaintenanceCost);
    DRAW_DETAIL(26, FormatScaledInteger, SELECTED_PRICE.RevenueRate);
    DRAW_DETAIL(23, IntToStr, SELECTED_RULE.Capacity);
    DrawBuildingPreviewBackground(Obj);
    DrawBuildingPreview(Obj);
    if (Obj->CanRotateChoice != 0)
        RestoreBuildRotationButton(Obj);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031917 */
/* FRAME 258 */
void DrawBuildChoiceRow(int Row, uint8_t Selected, uint8_t *TextArg, TBuildMenuState *Obj)
{
    struct {
        int RowTop;
        uint8_t Text[256];
    } L;
    StrParam(L.Text, TextArg);
    L.RowTop = RIGHT_FIRST(_DX, MENU_BOUND(Obj, 8).Top + 2, +, Row * 15);
    RestoreBuildMenuRect(MENU_BOUND(Obj, 8).Left, L.RowTop + 1, MENU_BOUND(Obj, 8).Right, L.RowTop + 15, Obj);
    if (Selected != 0)
        DrawBitmapText(*(TObject *)&Obj->MenuImage, 10, MENU_BOUND(Obj, 8).Left + 2, L.RowTop, 200, 0, 0, L.Text);
    else
        DrawBitmapText(*(TObject *)&Obj->MenuImage, 9, MENU_BOUND(Obj, 8).Left + 2, L.RowTop, 200, 0, 0, L.Text);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00031a43 */
/* FRAME 4 */
/* ARM CALLS */
void DrawBuildMenuChoiceList(TBuildMenuState *Obj)
{
    int ChoiceIndex, Row;
    switch (Obj->BuildMode) {
        case 9:
        case 10:
        case 11:
        case 12:
        case 13:
        case 14:
        case 15:
        case 17:
        case 18:
        case 19:
        case 20:
            Row = 0;
            ChoiceIndex = (Obj->FirstVisibleChoice - 9)[Obj->BuildMode];
            for (;;) {
                if (!((BuildMenuVisibleRows - 1)[Obj->LayoutIndex] > Row &&
                      (int)(Obj->ChoiceCounts - 9)[Obj->BuildMode] > ChoiceIndex))
                    break;
                if ((Obj->SelectedChoice - 9)[Obj->BuildMode] == ChoiceIndex)
                    DrawBuildChoiceRow(Row, 1, BuildingShortNames[CHOICE_KIND(Obj, ChoiceIndex)], Obj);
                else
                    DrawBuildChoiceRow(Row, 0, BuildingShortNames[CHOICE_KIND(Obj, ChoiceIndex)], Obj);
                Row++;
                ChoiceIndex++;
            }
            break;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031cff */
void RestoreBuildMenuCloseButton(void *Menu)
{
    RestoreBuildMenuControlBitmap(1, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d12 */
void ReleaseBuildRotationButton(void *Menu)
{
    RestoreBuildRotationButton(Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d23 */
void RestoreBuildMenuKeepToolButton(TBuildMenuState *Obj)
{
    RestoreBuildMenuControlBitmap(30, Obj);
    DrawBuildMenuButtonLabel(30, Obj->ControlCaptions + 0x900, Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d50 */
void RestoreBuildMenuCancelButton(TBuildMenuState *Obj)
{
    RestoreBuildMenuControlBitmap(28, Obj);
    DrawBuildMenuButtonLabel(28, Obj->ControlCaptions + 0x800, Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031e6d */
/* FRAME 4 */
void DrawPressedBuildRotationButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedRotationButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Top,
           EXTENT(MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Right),
           EXTENT(MENU_BOUND(Obj, 10).Top, MENU_BOUND(Obj, 10).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031f61 */
/* FRAME 4 */
void DrawPressedBuildMenuKeepToolButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 30).Left, MENU_BOUND(Obj, 30).Top,
           EXTENT(MENU_BOUND(Obj, 30).Left, MENU_BOUND(Obj, 30).Right),
           EXTENT(MENU_BOUND(Obj, 30).Top, MENU_BOUND(Obj, 30).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
    DrawBuildMenuButtonLabel(31, Obj->ControlCaptions + 0x900, Obj);
} /* ControlCaptions^[9] */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032069 */
/* FRAME 4 */
void DrawPressedBuildMenuCancelButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedButton));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 28).Left, MENU_BOUND(Obj, 28).Top,
           EXTENT(MENU_BOUND(Obj, 28).Left, MENU_BOUND(Obj, 28).Right),
           EXTENT(MENU_BOUND(Obj, 28).Top, MENU_BOUND(Obj, 28).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
    DrawBuildMenuButtonLabel(29, Obj->ControlCaptions + 0x800, Obj);
} /* ControlCaptions^[8] */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032171 */
/* FRAME 4 */
void DrawPressedBuildScrollUpButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedScrollUp));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 4).Left, MENU_BOUND(Obj, 4).Top,
           EXTENT(MENU_BOUND(Obj, 4).Left, MENU_BOUND(Obj, 4).Right),
           EXTENT(MENU_BOUND(Obj, 4).Top, MENU_BOUND(Obj, 4).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032265 */
void RestoreBuildScrollUpButton(void *Menu)
{
    RestoreBuildMenuControlBitmap(4, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032278 */
/* FRAME 4 */
void DrawPressedBuildScrollDownButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedScrollDown));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 6).Left, MENU_BOUND(Obj, 6).Top,
           EXTENT(MENU_BOUND(Obj, 6).Left, MENU_BOUND(Obj, 6).Right),
           EXTENT(MENU_BOUND(Obj, 6).Top, MENU_BOUND(Obj, 6).Bottom), L.SourceDC, 0, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003236c */
void RestoreBuildScrollDownButton(void *Menu)
{
    RestoreBuildMenuControlBitmap(6, Menu);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003237f */
void SelectBuildChoiceAtListY(int ListY, TBuildMenuState *Obj)
{
    ListY = ListY / 15; /* ChoiceRowHeight */
    /* the choice arrays are Pascal array[9..20]: index from BuildMode 9 */
    ListY = (Obj->FirstVisibleChoice - 9)[Obj->BuildMode] + ListY;
    if (ListY >= 0 && (Obj->SelectableCount - 9)[Obj->BuildMode] - 1 >= ListY) {
        _DX = ListY;
        (Obj->SelectedChoice - 9)[Obj->BuildMode] = _DX;
        DrawBuildMenuChoiceList(Obj);
        DrawSelectedBuildingDetails(Obj);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000323f8 */
/* FRAME 2 */
void AddBuildMenuChoice(uint8_t BuildingKind, TBuildMenuState *Obj)
{
    int Mode;
    Mode = ClassBuildModes[PlacementRules[BuildingKind].ClassID];
    if ((Obj->ChoiceCounts - 9)[Mode] < 20) {
        _CX = BuildingKind;
        NEW_CHOICE(Obj, Mode, 0) = _CX;
        _AL = BuildingKind;
        if (_AL == 113 || _AL == 117 || _AL == 88 || _AL == 92 || _AL == 96 || _AL == 100 || _AL == 104) {
            _CX = BuildingKind + 1;
            NEW_CHOICE(Obj, Mode, 1) = _CX;
            _CX = BuildingKind + 2;
            NEW_CHOICE(Obj, Mode, 2) = _CX;
            _CX = BuildingKind + 3;
            NEW_CHOICE(Obj, Mode, 3) = _CX;
        } else if (WORD_RIGHT_FIRST(_DX, Footprints[BuildingKind].QuarterTurnKind, !=, BuildingKind)) {
            _CX = Footprints[BuildingKind].QuarterTurnKind;
            NEW_CHOICE(Obj, Mode, 1) = _CX;
            _CX = BuildingKind;
            NEW_CHOICE(Obj, Mode, 2) = _CX;
            _CX = Footprints[BuildingKind].QuarterTurnKind;
            NEW_CHOICE(Obj, Mode, 3) = _CX;
        } else {
            NEW_CHOICE(Obj, Mode, 1) = -1;
            NEW_CHOICE(Obj, Mode, 2) = -1;
            NEW_CHOICE(Obj, Mode, 3) = -1;
        }
        (Obj->ChoiceCounts - 9)[Mode]++;
        (Obj->SelectableCount - 9)[Mode]++;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000326b9 */
/* a choice's variant of any mode; the choice's offset is formed first, in DX */
#ifdef __BORLANDC__
#define MODE_CHOICE(Mode, Choice, Variant)                                                                             \
    (*(int *)(_DX = (Choice) << 3, (uint8_t *)(Obj->ChoiceVariants - 9)[Mode] + _DX + (Variant) * 2))
#else
#define MODE_CHOICE(Mode, Choice, Variant) ((Obj->ChoiceVariants - 9)[Mode][Choice][Variant])
#endif
#define CHOICE_COUNT (Obj->ChoiceCounts - 9)[Mode]
#define IS_CHOICE(Variant) WORD_RIGHT_FIRST(_DX, BuildingKind, ==, MODE_CHOICE(Mode, ChoiceIndex, Variant))
#define MOVE_CHOICE_DOWN(Variant)                                                                                      \
    _CX = MODE_CHOICE(Mode, ChoiceIndex + 1, Variant);                                                                 \
    MODE_CHOICE(Mode, ChoiceIndex, Variant) = _CX
/* FRAME 8 */
void RemoveBuildMenuChoice(uint8_t BuildingKind, TBuildMenuState *Obj)
{
    int Mode, FoundIndex, ChoiceIndex, Last;
    FoundIndex = 255;
    Mode = ClassBuildModes[PlacementRules[BuildingKind].ClassID];
    Last = CHOICE_COUNT - 1;
    ChoiceIndex = 0;
    if (ChoiceIndex <= Last) {
        for (;; ChoiceIndex++) {
            if (IS_CHOICE(0) || IS_CHOICE(1) || IS_CHOICE(2) || IS_CHOICE(3)) {
                FoundIndex = ChoiceIndex;
                ChoiceIndex = CHOICE_COUNT - 1;
            }
            if (ChoiceIndex == Last)
                break;
        }
    }
    if (FoundIndex != 255) {
        Last = CHOICE_COUNT - 2;
        ChoiceIndex = FoundIndex;
        if (ChoiceIndex <= Last) {
            for (;; ChoiceIndex++) {
                MOVE_CHOICE_DOWN(0);
                MOVE_CHOICE_DOWN(1);
                MOVE_CHOICE_DOWN(2);
                MOVE_CHOICE_DOWN(3);
                if (ChoiceIndex == Last)
                    break;
            }
        }
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 0) = -1;
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 1) = -1;
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 2) = -1;
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 3) = -1;
        CHOICE_COUNT--;
        (Obj->SelectableCount - 9)[Mode]--;
        (Obj->SelectedChoice - 9)[Mode] = 0;
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000329f7 */
void RefreshSelectedBuildingPreview(TBuildMenuState *Menu)
{
    DrawSelectedBuildingDetails(Menu);
    TControl__Refresh(Menu->MenuImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032c71 */
void TBaumenue__CollapseBuildMenu(TBuildMenuState *Self)
{
    PlaySoundEffect(14);
    TControl__SetHeight(0, Self);
    Self->ActiveToolLayoutShown = 0;
    TControl__BringToFront(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033175 */
void TBaumenue__FormDestroy(void *Sender, TBuildMenuState *Self)
{
    TObject__Free(Self->MenuBitmaps.GrassBackground);
    TObject__Free(Self->MenuBitmaps.SandBackground);
    TObject__Free(Self->MenuBitmaps.FirstLayoutBackground);
    TObject__Free(Self->MenuBitmaps.SecondLayoutBackground);
    TObject__Free(Self->MenuBitmaps.PressedButton);
    TObject__Free(Self->MenuBitmaps.RotationButton);
    TObject__Free(Self->MenuBitmaps.PressedRotationButton);
    TObject__Free(Self->MenuBitmaps.PressedScrollUp);
    TObject__Free(Self->MenuBitmaps.PressedScrollDown);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033203 */
void ReleaseBuildMenuTables(TBuildMenuState *Obj)
{
    FreeMem(*(TObject *)&Obj->FirstVisibleChoice, 0x18);
    FreeMem(*(TObject *)&Obj->ChoiceCounts, 0xC);
    FreeMem(*(TObject *)&Obj->ChoiceVariants, 0x780);
    FreeMem(*(TObject *)&Obj->ControlCaptions, 0xA00);
    FreeMem(*(TObject *)&Obj->ModeCaptions, 0xC00);
    FreeMem(*(TObject *)&Obj->ControlBounds, 0x200);
    TForm__Hide(Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033350 */
void WriteBuildMenuState(void *StateFile, TBuildMenuState *Menu)
{
    BlockWrite(StateFile, Menu->ChoiceCounts, 12, 0);
    BlockWrite(StateFile, Menu->ChoiceVariants, 12 * 20 * 4 * sizeof(int), 0);
    BlockWrite(StateFile, &Menu->BuildMode, 1, 0);
    BlockWrite(StateFile, &Menu->MainMenuItem, 1, 0);
    BlockWrite(StateFile, Menu->SelectedChoice, sizeof Menu->SelectedChoice, 0);
    BlockWrite(StateFile, Menu->SelectableCount, sizeof Menu->SelectableCount, 0);
    BlockWrite(StateFile, Menu->ChoiceRotation, sizeof Menu->ChoiceRotation, 0);
    BlockWrite(StateFile, &Menu->CanRotateChoice, 1, 0);
    BlockWrite(StateFile, &Menu->PressedControl, 1, 0);
    BlockWrite(StateFile, &Menu->LayoutIndex, 1, 0);
    BlockWrite(StateFile, Menu->FirstVisibleChoice, 12 * sizeof(int), 0);
    BlockWrite(StateFile, &Menu->TitleDoubleClick, 1, 0);
    BlockWrite(StateFile, &Menu->ActiveToolLayoutShown, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000334a0 */
void ReadBuildMenuState(void *StateFile, TBuildMenuState *Menu)
{
    BlockRead(StateFile, Menu->ChoiceCounts, 12, 0);
    BlockRead(StateFile, Menu->ChoiceVariants, 12 * 20 * 4 * sizeof(int), 0);
    BlockRead(StateFile, &Menu->BuildMode, 1, 0);
    BlockRead(StateFile, &Menu->MainMenuItem, 1, 0);
    BlockRead(StateFile, Menu->SelectedChoice, sizeof Menu->SelectedChoice, 0);
    BlockRead(StateFile, Menu->SelectableCount, sizeof Menu->SelectableCount, 0);
    BlockRead(StateFile, Menu->ChoiceRotation, sizeof Menu->ChoiceRotation, 0);
    BlockRead(StateFile, &Menu->CanRotateChoice, 1, 0);
    BlockRead(StateFile, &Menu->PressedControl, 1, 0);
    BlockRead(StateFile, &Menu->LayoutIndex, 1, 0);
    BlockRead(StateFile, Menu->FirstVisibleChoice, 12 * sizeof(int), 0);
    BlockRead(StateFile, &Menu->TitleDoubleClick, 1, 0);
    BlockRead(StateFile, &Menu->ActiveToolLayoutShown, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000335f0 */
/* FRAME 2 */
void SetMidiOutputVolume(int32_t VolumePercent)
{
    uint16_t MidiResultCode;
    MidiVolumePercent = VolumePercent;
    ScaledMidiVolume = LONG_SUM(LONG_PRODUCT(RIGHT_CHANNEL, LONG_PRODUCT(VOLUME_STEP, MidiVolumePercent)),
                                LONG_PRODUCT(VOLUME_STEP, MidiVolumePercent));
    MidiResultCode = midiOutSetVolume(MEDIA_DEVICE_ID(BackgroundFormPtr->MusikMediaPlayer), ScaledMidiVolume);
    (void)MidiResultCode;
    MidiResultCode = midiOutSetVolume(MEDIA_DEVICE_ID(BackgroundFormPtr->MusikMediaPlayer) + 1, ScaledMidiVolume);
    (void)MidiResultCode;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000337de */
/* FRAME 2 */
void ResetMidiPlaylist(void)
{
    int TrackIndex;
    for (TrackIndex = 0;; TrackIndex++) {
        MusicTrackEnabledFlags[TrackIndex] = 1;
        if (TrackIndex == 6)
            break;
    }
    SelectedMusicTrack = 0;
    SavedMusicPosition = 12345;
    if (MusicEnabled != 0) { /* an empty statement in the original */
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033814 */
void CloseMidiPlayer(void)
{
    if (MusicEnabled != 0) {
        TMediaPlayer__Stop(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Eject(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033850 */
void StartMusicPlayback(void)
{
    uint8_t Temp[256];
    if (MusicEnabled == 0) {
        SavedMusicPosition = 12345;
        PStrLoad(Temp, MusicDirectory);
        PStrCat(Temp, TrackFileNames[SelectedMusicTrack]);
        PStrStore(Temp, (uint8_t *)BackgroundFormPtr->MusikMediaPlayer + 0x1CB, 0xFF); /* MusikMediaPlayer.FileName */
        TMediaPlayer__Open(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Play(BackgroundFormPtr->MusikMediaPlayer);
        MusicEnabled = 1;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000338c5 */
void StopMusicPlayback(void)
{
    if (MusicEnabled != 0) {
        TMediaPlayer__Stop(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
        MusicEnabled = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000338f6 */
void BuildMenuWriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x000338fd */
void BuildMenuReadStateHook(void *StateFile)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033904 */
/* FRAME 2 */
void UpdateHoveredMainMenuItem(void)
{
    int8_t ItemIndex;
    MainMenuItemIndex = 23;
    for (ItemIndex = 0;; ItemIndex++) {
        if (ModeBarBounds[ItemIndex][0] <= PointerMouseX && ModeBarBounds[ItemIndex][1] >= PointerMouseX) {
            MainMenuItemIndex = ItemIndex;
            ItemIndex = 22;
        }
        if (ItemIndex == 22)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003394e */
/* FRAME 2 */
int8_t GetMainMenuItemUnderCursor(void)
{
    struct {
        int8_t ItemIndex;
        int8_t Result;
    } L; /* Delphi frame: ItemIndex [bp-2], Result [bp-1] */
    L.Result = 0x17;
    for (L.ItemIndex = 0;; L.ItemIndex++) { /* NoMainMenuItem */
        if (ModeBarBounds[L.ItemIndex][0] <= PointerMouseX && ModeBarBounds[L.ItemIndex][1] >= PointerMouseX) {
            L.Result = L.ItemIndex;
            L.ItemIndex = 22;
        }
        if (L.ItemIndex == 22)
            break;
    }
    return L.Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003399a */
/* The original tests for the auction tool and then does nothing. */
void ClearMouseHistoryHold(void)
{
    HoldMouseHistory = 0;
    if (PointerShiftBits & 8) {
        switch (ActiveMapToolMode) {
            case 16:
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000339b3 */
void UpdateHoveredMapTile(void)
{
    ReadCursorMapCell(&HoveredTileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033d8d */
/* FRAME 4 */
void ReadCursorMapCell(void *OutputPoint)
{
    TPoint CursorPos;
    GetCursorPos(&CursorPos);
    ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033dad */
/* FRAME 4 */
void ReadCursorMapCellAbovePointer(void *OutputPoint)
{
    TPoint CursorPos;
    GetCursorPos(&CursorPos);
    CursorPos.Y = CursorPos.Y - 16;
    ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033dd6 */
void WriteCursorState(void *StateFile)
{
    BlockWrite(StateFile, &PointerMouseX, 2, 0);
    BlockWrite(StateFile, &PointerMouseY, 2, 0);
    BlockWrite(StateFile, &PointerPreviousMouseX, 2, 0);
    BlockWrite(StateFile, &PointerPreviousMouseY, 2, 0);
    BlockWrite(StateFile, &PointerShiftBits, 1, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033e46 */
void ReadCursorState(void *StateFile)
{
    BlockRead(StateFile, &PointerMouseX, 2, 0);
    BlockRead(StateFile, &PointerMouseY, 2, 0);
    BlockRead(StateFile, &PointerPreviousMouseX, 2, 0);
    BlockRead(StateFile, &PointerPreviousMouseY, 2, 0);
    BlockRead(StateFile, &PointerShiftBits, 1, 0);
}
#endif
