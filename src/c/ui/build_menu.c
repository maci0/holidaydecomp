/* BAUMENU.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "ui/background.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "game/game_data.h"
#include "ui/main_window.h"
#include "render/map_render.h"
#include "ui/build_menu.h"
#include "render/hd_view.h"

/* The menu's image at the screen's scale; the window is as wide. */
#ifdef HD
#define FIT_MENU_IMAGE(Menu)                                                                                           \
    PrepareScaledBitmap((Menu)->MenuImage);                                                                            \
    ScaleImage((Menu)->MenuImage);                                                                                     \
    TControl__SetWidth(((TControlFields *)(Menu)->MenuImage)->Width, Menu);
#else
#define FIT_MENU_IMAGE(Menu)
#endif

/* Obj->ControlBounds^[Obj->LayoutIndex, Control], LayoutIndex from 1 */
#define MENU_BOUND(Obj, Control) ((Obj)->ControlBounds[(Obj)->LayoutIndex - 1][Control])
#define CONTROL_BOUND(Obj, Index) ((Obj)->ControlBounds[(Obj)->LayoutIndex - 1][Index]) /* of a variable control */

/* Obj.ChoiceVariants^[Obj.BuildMode, Choice, Variant]: a building kind */
#define CHOICE_VARIANT(Obj, Choice, Variant) ((Obj)->ChoiceVariants[(Obj)->BuildMode - 9][Choice][Variant])
#define ROTATED_CHOICE_KIND(Obj, Choice, Rotation) ((Obj)->ChoiceVariants[(Obj)->BuildMode - 9][Choice][Rotation])
#define CHOICE_KIND(Obj, Choice) CHOICE_VARIANT(Obj, Choice, 0)

/* a choice's variant of any mode */
#define MODE_CHOICE(Mode, Choice, Variant) (Obj->ChoiceVariants[Mode - 9][Choice][Variant])

/* the variant of the choice after the mode's last */
#define NEW_CHOICE(Obj, Mode, Variant) ((Obj)->ChoiceVariants[Mode - 9][(Obj)->ChoiceCounts[Mode - 9]][Variant])

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x0003015f */
void ResetBuildMode14Scroll(TBuildMenuState *Obj)
{
    Obj->FirstVisibleChoice[14 - 9] = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003015f */
uint8_t HitTestBuildMenuControl(int X, int Y, int8_t ControlIndex, TBuildMenuState *Obj)
{
    return PointWithinBounds(X, Y, CONTROL_BOUND(Obj, ControlIndex).Left, CONTROL_BOUND(Obj, ControlIndex).Top,
                             CONTROL_BOUND(Obj, ControlIndex).Right, CONTROL_BOUND(Obj, ControlIndex).Bottom);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030208 */
#define PRESS_CONTROL(Control, DrawPressed)                                                                            \
    {                                                                                                                  \
        Self->PressedControl = Control;                                                                                \
        DrawPressed(Self);                                                                                             \
        TControl__Refresh(Self->MenuImage);                                                                            \
        PlaySoundEffect(8);                                                                                            \
    }
/* Delphi TBaumenue.BaumenuebildMouseDown; shortened (Borland keeps 31 characters) */
void TBaumenue__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TBuildMenuState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (HitTestBuildMenuControl(X, Y, 1, Self))
            PRESS_CONTROL(1, DrawPressedBuildMenuCloseButton)
        else if (Self->CanRotateChoice != 0 && HitTestBuildMenuControl(X, Y, 10, Self))
            PRESS_CONTROL(10, DrawPressedBuildRotationButton)
        else if (HitTestBuildMenuControl(X, Y, 5, Self))
            PRESS_CONTROL(5, DrawPressedBuildScrollUpButton)
        else if (HitTestBuildMenuControl(X, Y, 7, Self))
            PRESS_CONTROL(7, DrawPressedBuildScrollDownButton)
        else if (HitTestBuildMenuControl(X, Y, 8, Self)) { /* the choice list */
            SelectBuildChoiceAtListY(Y - MENU_BOUND(Self, 8).Top, Self);
            TControl__Refresh(Self->MenuImage);
            PlaySoundEffect(8);
            if (Shift & 0x40) /* ssDouble */
                TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
        } else if (HitTestBuildMenuControl(X, Y, 31, Self))
            PRESS_CONTROL(31, DrawPressedBuildMenuKeepToolButton)
        else if (HitTestBuildMenuControl(X, Y, 29, Self))
            PRESS_CONTROL(29, DrawPressedBuildMenuCancelButton)
    }
    if (HitTestBuildMenuControl(X, Y, 2, Self)) { /* the title bar */
        Self->PressedControl = 2;
        GetCursorPos(&WindowDragOffset);
        WindowDragOffset.X = WindowDragOffset.X - BuildMenuFormPtr->Form.Left;
        WindowDragOffset.Y = WindowDragOffset.Y - BuildMenuFormPtr->Form.Top;
        TForm__SetClientHeight(COLLAPSED_HEIGHT, BuildMenuFormPtr);
        Self->TitleDoubleClick = (Shift & 0x40) != 0; /* ssDouble */
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030461 */
void TBaumenue__BaumenuebildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TBuildMenuState *Self)
{
    if (Self->PressedControl == 2 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft(
            MinInt32(DisplayWidth - Self->Form.Width, MaxInt32(0, WindowDragCursor.X - WindowDragOffset.X)), Self);
        TControl__SetTop(
            MinInt32(DisplayHeight - Self->Form.Height, MaxInt32(0, WindowDragCursor.Y - WindowDragOffset.Y)), Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000304e7 */
#ifdef HD
#define FULL_HEIGHT ((TControlFields *)Self->MenuImage)->Height
#else
#define FULL_HEIGHT Self->ControlBounds[Self->LayoutIndex - 1][0].Bottom + 1
#endif
#define RELEASE_CONTROL(Release)                                                                                       \
    Release(Self);                                                                                                     \
    TControl__Refresh(Self->MenuImage);                                                                                \
    PlaySoundEffect(10)
#define FIRST_VISIBLE_CHOICE Self->FirstVisibleChoice[Self->BuildMode - 9]
/* Delphi TBaumenue.BaumenuebildMouseUp; shortened (Borland keeps 31 characters) */
void TBaumenue__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TBuildMenuState *Self)
{
    if (Button == 0) { /* mbLeft */
        if (Self->PressedControl == 1) {
            RELEASE_CONTROL(RestoreBuildMenuCloseButton);
            if (HitTestBuildMenuControl(X, Y, 1, Self)) {
                DeactivateModeAndSelectDefault(Self->MainMenuItem);
                TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
            }
        } else if (Self->PressedControl == 29) {
            RELEASE_CONTROL(RestoreBuildMenuCancelButton);
            if (HitTestBuildMenuControl(X, Y, 29, Self)) {
                DeactivateModeAndSelectDefault(Self->MainMenuItem);
                TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
            }
        } else if (Self->PressedControl == 31) {
            RELEASE_CONTROL(RestoreBuildMenuKeepToolButton);
            if (HitTestBuildMenuControl(X, Y, 31, Self))
                TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
        } else if (Self->PressedControl == 10) {
            ReleaseBuildRotationButton(Self);
            PlaySoundEffect(10);
            if (HitTestBuildMenuControl(X, Y, 10, Self)) {
                Self->ChoiceRotation[Self->BuildMode - 9] = (Self->ChoiceRotation[Self->BuildMode - 9] + 1) % 4;
                DrawSelectedBuildingDetails(Self);
            }
            TControl__Refresh(Self->MenuImage);
        } else if (Self->PressedControl == 5) {
            RestoreBuildScrollUpButton(Self);
            PlaySoundEffect(10);
            if (HitTestBuildMenuControl(X, Y, 5, Self)) {
                FIRST_VISIBLE_CHOICE = MaxInt32(0, FIRST_VISIBLE_CHOICE - 1);
                DrawBuildMenuChoiceList(Self);
            }
            TControl__Refresh(Self->MenuImage);
        } else if (Self->PressedControl == 7) {
            RestoreBuildScrollDownButton(Self);
            PlaySoundEffect(10);
            if (HitTestBuildMenuControl(X, Y, 7, Self)) {
                FIRST_VISIBLE_CHOICE = MinInt32(
                    MaxInt32(0, Self->ChoiceCounts[Self->BuildMode - 9] - BuildMenuVisibleRows[Self->LayoutIndex - 1]),
                    FIRST_VISIBLE_CHOICE + 1);
                DrawBuildMenuChoiceList(Self);
            }
            TControl__Refresh(Self->MenuImage);
        }
    }
    if (Self->PressedControl == 2 && Self->TitleDoubleClick == 0)
        TForm__SetClientHeight(FULL_HEIGHT, BuildMenuFormPtr);
    Self->PressedControl = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003080f */
/* the bounds' last index first, in CX, then the control's, in DX, as FAR_CELL3 */
#define BOUND_CELL(Layout, Control, Field)                                                                             \
    ((int *)(_CX = (Field) << 1, _DX = (Control) << 3, _AX = (Layout) << 8,                                            \
             (uint8_t *)Obj->ControlBounds + _AX + _DX + _CX))[-128]
void LoadBuildMenuCaptionsAndBounds(TBuildMenuState *Obj)
{
    uint8_t Mode;
    int EntryIndex, VariantIndex;
    int8_t CaptionIndex, ControlIndex, FieldIndex;
    uint8_t DataFile[256], Line[256], Temp[256];
    AssignText(DataFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_LITERAL(0x7F7)), Temp)); /* Baumenu.txt */
    ResetText(DataFile);
    READ_LINE_OR_HALT(DataFile, Line);
    for (EntryIndex = 9; EntryIndex <= 20; EntryIndex++) {
        READ_LINE_OR_HALT(DataFile, Line);
        PStrStore(Line, Obj->ModeCaptions[EntryIndex - 9], 255);
    }
    READ_LINE_OR_HALT(DataFile, Line);
    for (CaptionIndex = 0; CaptionIndex <= 9; CaptionIndex++) {
        READ_LINE_OR_HALT(DataFile, Line);
        PStrStore(Line, Obj->ControlCaptions[CaptionIndex], 255);
    }
    CloseText(DataFile);
    AssignText(DataFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x803)), Temp)); /* Baumenu.dat */
    ResetText(DataFile);
    for (Mode = 9; Mode <= 20; Mode++) {
        READ_LINE_OR_HALT(DataFile, Line);
        Obj->ChoiceCounts[Mode - 9] = 0;
        for (EntryIndex = 0; EntryIndex <= 19; EntryIndex++) {
            for (VariantIndex = 0; VariantIndex <= 3; VariantIndex++) {
                Obj->ChoiceVariants[Mode - 9][EntryIndex][VariantIndex] = ReadInteger(DataFile);
                ReadEnd(DataFile);
            }
            if (MODE_CHOICE(Mode, EntryIndex, 0) != -1)
                Obj->ChoiceCounts[Mode - 9]++;
            ReadLnEnd(DataFile);
        }
    }
    READ_LINE_OR_HALT(DataFile, Line);
    for (EntryIndex = 1; EntryIndex <= 2; EntryIndex++) {
        for (ControlIndex = 0; ControlIndex <= 31; ControlIndex++) {
            READ_LINE_OR_HALT(DataFile, Line);
            for (FieldIndex = 0; FieldIndex <= 3; FieldIndex++) {
                _SI = StrToInt((SysCopy(Temp, Line, 1, 5), Temp));
                BOUND_CELL(EntryIndex, ControlIndex, FieldIndex) = _SI;
                SysDelete(Line, 1, 5);
            }
        }
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030b9a */
/* DrawBuildingPreview's locals and parameter */
#define PREVIEW_DC ENCLOSING_VALUE(uint16_t, Enclosing, -2)
#define CLIP_WIDTH ENCLOSING_VALUE(int, Enclosing, -8)
#define CLIP_HEIGHT ENCLOSING_VALUE(int, Enclosing, -10)
#define PREVIEW_MENU ENCLOSING_SELF(TBuildMenuState, Enclosing)
#define PREVIEW_BOUNDS                                                                                                 \
    (_AX = PREVIEW_MENU->LayoutIndex << 8, (TRect *)((uint8_t *)PREVIEW_MENU->ControlBounds + _AX - 0x100))[9]
#define SPRITE BuildingSpritePositions[Tile]
#ifdef HD
#define PREVIEW_SCALE ENCLOSING_VALUE(int, Enclosing, -36)
#define PREVIEW_LEFT ENCLOSING_VALUE(int, Enclosing, -38)
#define PREVIEW_TOP ENCLOSING_VALUE(int, Enclosing, -40)
#endif
void NEAR BlitBuildPreviewTile(uint16_t Tile, uint16_t Bank, int X, int Y, uint16_t Enclosing)
{
    int LeftClip, RightClip, TopClip, BottomClip, BlitWidth, BlitHeight;
#ifdef HD
    if (PREVIEW_SCALE < 100) { /* percent */
        BlitWidth = (X + SPRITE.Width) * PREVIEW_SCALE / 100 - X * PREVIEW_SCALE / 100;
        BlitHeight = (Y + SPRITE.Height) * PREVIEW_SCALE / 100 - Y * PREVIEW_SCALE / 100;
        X = X * PREVIEW_SCALE / 100 + PREVIEW_LEFT;
        Y = Y * PREVIEW_SCALE / 100 + PREVIEW_TOP;
        StretchBlt(PREVIEW_DC, X, Y, BlitWidth, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX, SPRITE.AndY,
                   SPRITE.Width, SPRITE.Height, SRCAND);
        StretchBlt(PREVIEW_DC, X, Y, BlitWidth, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX, SPRITE.XorY,
                   SPRITE.Width, SPRITE.Height, SRCINVERT);
        return;
    }
#endif
    LeftClip = ClampNonNegative(-X);
    TopClip = ClampNonNegative(-Y);
    BlitWidth = SPRITE.Width;
    BlitHeight = SPRITE.Height;
    RightClip = ClampNonNegative(UNFOLDED(X + BlitWidth) - CLIP_WIDTH);
    BottomClip = ClampNonNegative(UNFOLDED(Y + BlitHeight) - CLIP_HEIGHT);
    X = PREVIEW_BOUNDS.Left + X + LeftClip;
    Y = PREVIEW_BOUNDS.Top + Y + TopClip;
    BlitWidth = BlitWidth - LeftClip - RightClip;
    BlitHeight = BlitHeight - TopClip - BottomClip;
    if (BlitWidth == 62) { /* two overlapping halves, each 32 wide */
        BitBlt(PREVIEW_DC, X, Y, 32, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX, SPRITE.AndY + TopClip, SRCAND);
        BitBlt(PREVIEW_DC, X, Y, 32, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX, SPRITE.XorY + TopClip, SRCINVERT);
        BitBlt(PREVIEW_DC, X + 30, Y, 32, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX + 30, SPRITE.AndY + TopClip,
               SRCAND);
        BitBlt(PREVIEW_DC, X + 30, Y, 32, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX + 30, SPRITE.XorY + TopClip,
               SRCINVERT);
    } else if (BlitWidth > 0 && BlitHeight > 0) {
        BitBlt(PREVIEW_DC, X, Y, BlitWidth, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX + LeftClip,
               SPRITE.AndY + TopClip, SRCAND);
        BitBlt(PREVIEW_DC, X, Y, BlitWidth, BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX + LeftClip,
               SPRITE.XorY + TopClip, SRCINVERT);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030e4d */
#define PREVIEW_AREA MENU_BOUND(Obj, 9)
#define KIND_FOOTPRINT Footprints[Kind]
void DrawBuildingPreview(TBuildMenuState *Obj)
{
    uint16_t DestinationDC;
    int CenterX, CenterY, ClipWidth, ClipHeight;
    uint16_t FirstTile, VariantSpan, Unused;
    int Column, Row;
    uint16_t ColumnCount, RowCount;
    int Sum, WholeWidth, WholeHeight, XBase, YBase;
#ifdef HD
    int PreviewScale, PreviewLeft, PreviewTop, HeightScale, StretchMode; /* BlitBuildPreviewTile reads three */
#endif
    uint16_t Tile;
    uint8_t Kind;
    int LastColumn, LastRow;
    (void)Unused;
#ifdef HD
    (void)PreviewLeft;
    (void)PreviewTop;
#endif
    (void)DestinationDC; /* PREVIEW_DC */
    (void)CenterX;       /* this and the next two are never read in the original */
    (void)CenterY;
    (void)VariantSpan;
    CacheBitmapCanvasHandles();
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    Kind = SelectedConstructionKindStorage[0];
    RotateTileKindAndFrame(&Kind, 0);
    FirstTile = KIND_FOOTPRINT.FirstObjectIndex;
    VariantSpan = KIND_FOOTPRINT.VariantSpan;
    ClipWidth = PREVIEW_AREA.Right - PREVIEW_AREA.Left + 1;
    ClipHeight = PREVIEW_AREA.Bottom - PREVIEW_AREA.Top + 1;
    CenterX = PREVIEW_AREA.Left + ClipWidth / 2;
    CenterY = PREVIEW_AREA.Top + ClipHeight / 2;
    ColumnCount = KIND_FOOTPRINT.Width;
    RowCount = KIND_FOOTPRINT.Height;
    Sum = ColumnCount + RowCount;
    WholeWidth = Sum * 31;
    WholeHeight = Sum * 16 + BuildingSpritePositions[FirstTile].Lift;
    XBase = (ClipWidth - WholeWidth) / 2;
    YBase = (ClipHeight - WholeHeight) / 2 + BuildingSpritePositions[FirstTile].Lift;
#ifdef HD
    PreviewScale = 100;
    if (BuildingSpritePositions[FirstTile].GroundFlag == 0 && BuildingSpritePositions[FirstTile].Height == 48) {
        /* a drawing of the free data that is larger than the menu's field */
        WholeWidth = WholeWidth + 2;
        PreviewScale = (ClipWidth - 8) * 100 / WholeWidth;
        HeightScale = (ClipHeight - 8) * 100 / WholeHeight;
        if (HeightScale < PreviewScale)
            PreviewScale = HeightScale;
        if (PreviewScale < 100) {
            PreviewLeft = CenterX - WholeWidth * PreviewScale / 200;
            PreviewTop = CenterY - WholeHeight * PreviewScale / 200;
            XBase = 0;
            YBase = BuildingSpritePositions[FirstTile].Lift;
            StretchMode = SetStretchBltMode(DestinationDC, COLORONCOLOR);
        }
    }
#endif
    LastColumn = ColumnCount - 1;
    for (Column = 0; Column <= LastColumn; Column++) {
        LastRow = RowCount - 1;
        for (Row = 0; Row <= LastRow; Row++) {
            Tile = FirstTile + Column + Row * ColumnCount;
            BlitBuildPreviewTile(Tile, KIND_FOOTPRINT.ObjectSheetIndex,
                                 (RowCount - 1 - Row + Column) * 31 + XBase + BuildingSpritePositions[Tile].ShiftX,
                                 YBase - BuildingSpritePositions[Tile].Lift + (Column + Row) * 16, ENCLOSING_FRAME);
        }
    }
#ifdef HD
    if (PreviewScale < 100)
        SetStretchBltMode(DestinationDC, StretchMode);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000310a9 */
void DrawBuildingPreviewBackground(TBuildMenuState *Obj)
{
    uint16_t SourceDC, DestinationDC;
    /* the terrain placement rule also selects the preview background */
    if (PlacementRules[SelectedConstructionKind].TerrainPlacementRule == 0)
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SandBackground));
    else
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.GrassBackground));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 9).Left, MENU_BOUND(Obj, 9).Top,
           MENU_BOUND(Obj, 9).Right - MENU_BOUND(Obj, 9).Left + 1,
           MENU_BOUND(Obj, 9).Bottom - MENU_BOUND(Obj, 9).Top + 1, SourceDC, 0, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000311ce */
void RestoreBuildMenuControlBitmap(int8_t ControlIndex, TBuildMenuState *Obj)
{
    uint16_t SourceDC, DestinationDC;
    switch (Obj->LayoutIndex) {
        case 1:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.FirstLayoutBackground));
            break;
        case 2:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SecondLayoutBackground));
            break;
    }
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, CONTROL_BOUND(Obj, ControlIndex).Left, CONTROL_BOUND(Obj, ControlIndex).Top,
           CONTROL_BOUND(Obj, ControlIndex).Right - CONTROL_BOUND(Obj, ControlIndex).Left + 1,
           CONTROL_BOUND(Obj, ControlIndex).Bottom - CONTROL_BOUND(Obj, ControlIndex).Top + 1, SourceDC,
           CONTROL_BOUND(Obj, ControlIndex).Left, CONTROL_BOUND(Obj, ControlIndex).Top, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031374 */
void RestoreBuildRotationButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.RotationButton));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Top,
           MENU_BOUND(Obj, 10).Right - MENU_BOUND(Obj, 10).Left + 1,
           MENU_BOUND(Obj, 10).Bottom - MENU_BOUND(Obj, 10).Top + 1, SourceDC, 0, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031468 */
void RestoreBuildMenuRect(int X0, int Y0, int X1, int Y1, TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    switch (Obj->LayoutIndex) {
        case 1:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.FirstLayoutBackground));
            break;
        case 2:
            SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SecondLayoutBackground));
            break;
    }
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, SourceDC, X0, Y0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031502 */
void DrawBuildMenuControlText(int8_t ControlIndex, uint16_t Alignment, uint16_t FontIndex, uint8_t *TextArg,
                              TBuildMenuState *Obj)
{
    uint8_t Text[256];
    StrParam(Text, TextArg);
    RestoreBuildMenuControlBitmap(ControlIndex, Obj);
    DrawBitmapText(Obj->MenuImage, FontIndex, CONTROL_BOUND(Obj, ControlIndex).Left,
                   CONTROL_BOUND(Obj, ControlIndex).Top - 1,
                   CONTROL_BOUND(Obj, ControlIndex).Right - CONTROL_BOUND(Obj, ControlIndex).Left, 0, Alignment, Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000315e1 */
void DrawBuildMenuButtonLabel(int8_t ControlIndex, uint8_t *CaptionArg, TBuildMenuState *Obj)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(Obj->MenuImage, 9, CONTROL_BOUND(Obj, ControlIndex).Left, CONTROL_BOUND(Obj, ControlIndex).Top + 1,
                   CONTROL_BOUND(Obj, ControlIndex).Right - CONTROL_BOUND(Obj, ControlIndex).Left, 0, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000316c8 */
#define SELECTED_CHOICE(Obj) ((Obj)->SelectedChoice[(Obj)->BuildMode - 9])
#define CHOICE_ROTATION(Obj) ((Obj)->ChoiceRotation[(Obj)->BuildMode - 9])
#define SELECTED_RULE PlacementRules[SelectedConstructionKind]
#define SELECTED_PRICE BuildingPrices[SelectedConstructionKind]
/* a detail line from a string function, evaluated between the arguments */
#define DRAW_DETAIL(Control, Function, Value)                                                                          \
    DrawBuildMenuControlText(Control, 2, 9, (Function(Temp, Value), Temp), Obj)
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031917 */
void DrawBuildChoiceRow(int Row, uint8_t Selected, uint8_t *TextArg, TBuildMenuState *Obj)
{
    uint8_t Text[256];
    int RowTop;
    StrParam(Text, TextArg);
    RowTop = MENU_BOUND(Obj, 8).Top + 2 + Row * 15;
    RestoreBuildMenuRect(MENU_BOUND(Obj, 8).Left, RowTop + 1, MENU_BOUND(Obj, 8).Right, RowTop + 15, Obj);
    if (Selected != 0)
        DrawBitmapText(Obj->MenuImage, 10, MENU_BOUND(Obj, 8).Left + 2, RowTop, 200, 0, 0, Text);
    else
        DrawBitmapText(Obj->MenuImage, 9, MENU_BOUND(Obj, 8).Left + 2, RowTop, 200, 0, 0, Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031a43 */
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
            ChoiceIndex = Obj->FirstVisibleChoice[Obj->BuildMode - 9];
            while (BuildMenuVisibleRows[Obj->LayoutIndex - 1] > Row &&
                   Obj->ChoiceCounts[Obj->BuildMode - 9] > ChoiceIndex) {
                if (Obj->SelectedChoice[Obj->BuildMode - 9] == ChoiceIndex)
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031b5e */
#define CONTROL_CAPTION(Index) Obj->ControlCaptions[Index]
void DrawBuildMenuModeLabels(TBuildMenuState *Obj)
{
    DrawBuildMenuControlText(3, 1, 1, Obj->ModeCaptions[Obj->BuildMode - 9], Obj);
    DrawBuildMenuControlText(13, 0, 9, CONTROL_CAPTION(0), Obj);
    DrawBuildMenuControlText(15, 0, 9, CurrencyTextPtr, Obj);
    DrawBuildMenuControlText(16, 0, 9, CONTROL_CAPTION(1), Obj);
    DrawBuildMenuControlText(19, 0, 9, CONTROL_CAPTION(2), Obj);
    DrawBuildMenuControlText(21, 0, 9, CONTROL_CAPTION(3), Obj);
    DrawBuildMenuControlText(22, 0, 9, CONTROL_CAPTION(4), Obj);
    DrawBuildMenuControlText(24, 0, 9, CONTROL_CAPTION(5), Obj);
    switch (Obj->BuildMode) {
        case 9:
        case 10:
            DrawBuildMenuControlText(25, 0, 9, CONTROL_CAPTION(6), Obj);
            break;
        default:
            DrawBuildMenuControlText(25, 0, 9, CONTROL_CAPTION(7), Obj);
            break;
    }
    DrawBuildMenuControlText(27, 0, 9, CONTROL_CAPTION(3), Obj);
    DrawBuildMenuButtonLabel(30, CONTROL_CAPTION(9), Obj);
    DrawBuildMenuButtonLabel(28, CONTROL_CAPTION(8), Obj);
    DrawBuildMenuChoiceList(Obj);
}
#endif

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
    DrawBuildMenuButtonLabel(30, Obj->ControlCaptions[9], Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d50 */
void RestoreBuildMenuCancelButton(TBuildMenuState *Obj)
{
    RestoreBuildMenuControlBitmap(28, Obj);
    DrawBuildMenuButtonLabel(28, Obj->ControlCaptions[8], Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031d7d */
void DrawPressedBuildMenuCloseButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC, DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 1).Left, MENU_BOUND(Obj, 1).Top,
           MENU_BOUND(Obj, 1).Right - MENU_BOUND(Obj, 1).Left + 1,
           MENU_BOUND(Obj, 1).Bottom - MENU_BOUND(Obj, 1).Top + 1, SourceDC, 0, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031e6d */
void DrawPressedBuildRotationButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedRotationButton));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 10).Left, MENU_BOUND(Obj, 10).Top,
           MENU_BOUND(Obj, 10).Right - MENU_BOUND(Obj, 10).Left + 1,
           MENU_BOUND(Obj, 10).Bottom - MENU_BOUND(Obj, 10).Top + 1, SourceDC, 0, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00031f61 */
void DrawPressedBuildMenuKeepToolButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedButton));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 30).Left, MENU_BOUND(Obj, 30).Top,
           MENU_BOUND(Obj, 30).Right - MENU_BOUND(Obj, 30).Left + 1,
           MENU_BOUND(Obj, 30).Bottom - MENU_BOUND(Obj, 30).Top + 1, SourceDC, 0, 0, SRCCOPY);
    DrawBuildMenuButtonLabel(31, Obj->ControlCaptions[9], Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032069 */
void DrawPressedBuildMenuCancelButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedButton));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 28).Left, MENU_BOUND(Obj, 28).Top,
           MENU_BOUND(Obj, 28).Right - MENU_BOUND(Obj, 28).Left + 1,
           MENU_BOUND(Obj, 28).Bottom - MENU_BOUND(Obj, 28).Top + 1, SourceDC, 0, 0, SRCCOPY);
    DrawBuildMenuButtonLabel(29, Obj->ControlCaptions[8], Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032171 */
void DrawPressedBuildScrollUpButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedScrollUp));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 4).Left, MENU_BOUND(Obj, 4).Top,
           MENU_BOUND(Obj, 4).Right - MENU_BOUND(Obj, 4).Left + 1,
           MENU_BOUND(Obj, 4).Bottom - MENU_BOUND(Obj, 4).Top + 1, SourceDC, 0, 0, SRCCOPY);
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
void DrawPressedBuildScrollDownButton(TBuildMenuState *Obj)
{
    uint16_t SourceDC;
    uint16_t DestinationDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.PressedScrollDown));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 6).Left, MENU_BOUND(Obj, 6).Top,
           MENU_BOUND(Obj, 6).Right - MENU_BOUND(Obj, 6).Left + 1,
           MENU_BOUND(Obj, 6).Bottom - MENU_BOUND(Obj, 6).Top + 1, SourceDC, 0, 0, SRCCOPY);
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
    ListY = Obj->FirstVisibleChoice[Obj->BuildMode - 9] + ListY;
    if (ListY >= 0 && Obj->SelectableCount[Obj->BuildMode - 9] - 1 >= ListY) {
        Obj->SelectedChoice[Obj->BuildMode - 9] = ListY;
        DrawBuildMenuChoiceList(Obj);
        DrawSelectedBuildingDetails(Obj);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000323f8 */
void AddBuildMenuChoice(uint8_t BuildingKind, TBuildMenuState *Obj)
{
    int Mode;
    Mode = ClassBuildModes[PlacementRules[BuildingKind].ClassID];
    if (Obj->ChoiceCounts[Mode - 9] < 20) {
        NEW_CHOICE(Obj, Mode, 0) = BuildingKind;
        switch (BuildingKind) {
            case 113:
            case 117:
            case 88:
            case 92:
            case 96:
            case 100:
            case 104:
                NEW_CHOICE(Obj, Mode, 1) = BuildingKind + 1;
                NEW_CHOICE(Obj, Mode, 2) = BuildingKind + 2;
                NEW_CHOICE(Obj, Mode, 3) = BuildingKind + 3;
                break;
            default:
                if (Footprints[BuildingKind].QuarterTurnKind != BuildingKind) {
                    NEW_CHOICE(Obj, Mode, 1) = Footprints[BuildingKind].QuarterTurnKind;
                    NEW_CHOICE(Obj, Mode, 2) = BuildingKind;
                    NEW_CHOICE(Obj, Mode, 3) = Footprints[BuildingKind].QuarterTurnKind;
                } else {
                    NEW_CHOICE(Obj, Mode, 1) = -1;
                    NEW_CHOICE(Obj, Mode, 2) = -1;
                    NEW_CHOICE(Obj, Mode, 3) = -1;
                }
                break;
        }
        Obj->ChoiceCounts[Mode - 9]++;
        Obj->SelectableCount[Mode - 9]++;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000326b9 */
#define CHOICE_COUNT Obj->ChoiceCounts[Mode - 9]
#define IS_CHOICE(Variant) (BuildingKind == MODE_CHOICE(Mode, ChoiceIndex, Variant))
#define MOVE_CHOICE_DOWN(Variant) MODE_CHOICE(Mode, ChoiceIndex, Variant) = MODE_CHOICE(Mode, ChoiceIndex + 1, Variant)
void RemoveBuildMenuChoice(uint8_t BuildingKind, TBuildMenuState *Obj)
{
    int Mode, FoundIndex, ChoiceIndex, Last;
    FoundIndex = 255;
    Mode = ClassBuildModes[PlacementRules[BuildingKind].ClassID];
    Last = CHOICE_COUNT - 1;
    for (ChoiceIndex = 0; ChoiceIndex <= Last; ChoiceIndex++) {
        if (IS_CHOICE(0) || IS_CHOICE(1) || IS_CHOICE(2) || IS_CHOICE(3)) {
            FoundIndex = ChoiceIndex;
            ChoiceIndex = CHOICE_COUNT - 1;
        }
    }
    if (FoundIndex != 255) {
        Last = CHOICE_COUNT - 2;
        for (ChoiceIndex = FoundIndex; ChoiceIndex <= Last; ChoiceIndex++) {
            MOVE_CHOICE_DOWN(0);
            MOVE_CHOICE_DOWN(1);
            MOVE_CHOICE_DOWN(2);
            MOVE_CHOICE_DOWN(3);
        }
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 0) = -1;
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 1) = -1;
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 2) = -1;
        MODE_CHOICE(Mode, CHOICE_COUNT - 1, 3) = -1;
        CHOICE_COUNT--;
        Obj->SelectableCount[Mode - 9]--;
        Obj->SelectedChoice[Mode - 9] = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000329f7 */
void RefreshSelectedBuildingPreview(TBuildMenuState *Menu)
{
    DrawSelectedBuildingDetails(Menu);
    TControl__Refresh(Menu->MenuImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032a17 */
void RefreshBuildMenuForActiveTool(TBuildMenuState *Obj)
{
    Obj->BuildMode = ActiveMapToolMode;
    Obj->MainMenuItem = MainMenuItemIndex;
    switch (Obj->BuildMode) {
        case 10:
        case 18:
        case 14:
            Obj->LayoutIndex = 2;
            break;
        default:
            Obj->LayoutIndex = 1;
            break;
    }
    Obj->PressedControl = 0;
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj->MenuImage);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj->MenuImage);
    TControl__SetLeft(0, Obj->MenuImage);
    TControl__SetTop(0, Obj->MenuImage);
    FIT_MENU_IMAGE(Obj)
    RestoreBuildMenuControlBitmap(0, Obj);
    DrawBuildMenuModeLabels(Obj);
    DrawSelectedBuildingDetails(Obj);
    TControl__Refresh(Obj->MenuImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032b01 */
void ShowBuildMenuForActiveTool(TBuildMenuState *Obj)
{
    Obj->BuildMode = ActiveMapToolMode;
    Obj->MainMenuItem = MainMenuItemIndex;
    switch (Obj->BuildMode) {
        case 10:
        case 18:
        case 14:
            Obj->LayoutIndex = 2;
            break;
        default:
            Obj->LayoutIndex = 1;
            break;
    }
    Obj->PressedControl = 0;
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj);
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj->MenuImage);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj->MenuImage);
    TControl__SetLeft(0, Obj->MenuImage);
    TControl__SetTop(0, Obj->MenuImage);
    FIT_MENU_IMAGE(Obj)
    RestoreBuildMenuControlBitmap(0, Obj);
    DrawBuildMenuModeLabels(Obj);
    DrawSelectedBuildingDetails(Obj);
    TControl__Refresh(Obj->MenuImage);
    TControl__BringToFront(Obj);
    Obj->ActiveToolLayoutShown = 1;
#ifdef HD
    TControl__SetHeight(((TControlFields *)Obj->MenuImage)->Height, Obj);
    RaiseGamePanel(Obj, MainScreenFormPtr);
#else
    TControl__SetLeft(MinInt32(Obj->Form.Left, DisplayWidth - Obj->Form.Width - 1), Obj);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj);
#endif
    PlaySoundEffect(13);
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
/* ADDRESS: MAIN 0x00032d12 */
#define LOAD_MENU_BITMAP(Name, FileName)                                                                               \
    TGraphic__LoadFromFile((PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, FileName), Temp), Self->MenuBitmaps.Name)
void TBaumenue__FormCreate(TObject Sender, TBuildMenuState *Self)
{
    uint8_t Temp[256];
    Self->MenuBitmaps.GrassBackground = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.SandBackground = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.FirstLayoutBackground = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.SecondLayoutBackground = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.PressedButton = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.RotationButton = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.PressedRotationButton = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.PressedScrollUp = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    Self->MenuBitmaps.PressedScrollDown = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    LOAD_MENU_BITMAP(GrassBackground, CODE_LITERAL(0x2C9F));        /* backgras.BMP */
    LOAD_MENU_BITMAP(SandBackground, CODE_LITERAL(0x2CAC));         /* backsand.BMP */
    LOAD_MENU_BITMAP(FirstLayoutBackground, CODE_LITERAL(0x2CB9));  /* bauwin1.BMP */
    LOAD_MENU_BITMAP(SecondLayoutBackground, CODE_LITERAL(0x2CC5)); /* bauwin2.BMP */
    LOAD_MENU_BITMAP(PressedButton, CODE_LITERAL(0x2CD1));          /* bmbutpre.BMP */
    LOAD_MENU_BITMAP(RotationButton, CODE_LITERAL(0x2CDE));         /* bmdrehbu.BMP */
    LOAD_MENU_BITMAP(PressedRotationButton, CODE_LITERAL(0x2CEB));  /* bmdrbupr.BMP */
    LOAD_MENU_BITMAP(PressedScrollUp, CODE_LITERAL(0x2CF8));        /* bmuppres.BMP */
    LOAD_MENU_BITMAP(PressedScrollDown, CODE_LITERAL(0x2D05));      /* bmdownpr.BMP */
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00032fa2 */
void InitializeBuildMenu(TBuildMenuState *Obj)
{
    uint8_t Mode;
    Obj->ChoiceCounts = GetMem(12);
    Obj->ChoiceVariants = GetMem(12 * 20 * 4 * 2);
    Obj->ControlCaptions = GetMem(10 * 256);
    Obj->ModeCaptions = GetMem(12 * 256);
    Obj->ControlBounds = GetMem(2 * 32 * 8);
    LoadBuildMenuCaptionsAndBounds(Obj);
    Obj->FirstVisibleChoice = GetMem(12 * 2);
    for (Mode = 9; Mode <= 20; Mode++) {
        Obj->SelectedChoice[Mode - 9] = 0;
        Obj->ChoiceRotation[Mode - 9] = 0;
        Obj->SelectableCount[Mode - 9] = Obj->ChoiceCounts[Mode - 9];
        Obj->FirstVisibleChoice[Mode - 9] = 0;
    }
    Obj->PressedControl = 0;
    TControl__SetHeight(0, Obj);
    TForm__Show(Obj);
    Obj->LayoutIndex = 2;
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj->MenuImage);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj->MenuImage);
    TControl__SetLeft(0, Obj->MenuImage);
    TControl__SetTop(0, Obj->MenuImage);
    FIT_MENU_IMAGE(Obj)
    RestoreBuildMenuControlBitmap(0, Obj);
    Obj->ActiveToolLayoutShown = 0;
#ifdef HD
    TControl__SetTop(59 * UIScale + MainScreenFormPtr->Form.Top, Obj);
#else
    TControl__SetTop((DisplayHeight - 480) / 2 + 59, Obj);
#endif
    TControl__SetLeft(DisplayWidth - Obj->Form.Width - 1, Obj);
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
    FreeMem(Obj->FirstVisibleChoice, 0x18);
    FreeMem(Obj->ChoiceCounts, 0xC);
    FreeMem(Obj->ChoiceVariants, 0x780);
    FreeMem(Obj->ControlCaptions, 0xA00);
    FreeMem(Obj->ModeCaptions, 0xC00);
    FreeMem(Obj->ControlBounds, 0x200);
    TForm__Hide(Obj);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033290 */
void TBaumenue__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TBuildMenuState *Self)
{
    switch (*Key) {
        case VK_F1 ... VK_F12:
        case '1' ... '9':
        case VK_PAUSE:
            THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
            break;
        case VK_RIGHT:
            MainMenuItemIndex = BuildMenuNextMode[Self->BuildMode];
#ifdef ENGLISH
            if (ScenarioIndex == 10 && MainMenuItemIndex == 10) /* a scenario without this menu */
                MainMenuItemIndex = BuildMenuNextMode[10];
#endif
            ToggleSelectedModeButton();
            break;
        case VK_LEFT:
            MainMenuItemIndex = BuildMenuPreviousMode[Self->BuildMode];
#ifdef ENGLISH
            if (ScenarioIndex == 10 && MainMenuItemIndex == 10) /* a scenario without this menu */
                MainMenuItemIndex = BuildMenuPreviousMode[10];
#endif
            ToggleSelectedModeButton();
            break;
        case VK_ESCAPE:
            DeactivateModeAndSelectDefault(Self->MainMenuItem);
            TBaumenue__CollapseBuildMenu(Self);
            break;
        case VK_RETURN:
            TBaumenue__CollapseBuildMenu(Self);
            break;
        case VK_SPACE:
            TControl__BringToFront(MainScreenFormPtr);
            break;
    }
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
void SetMidiOutputVolume(int32_t VolumePercent)
{
    uint16_t MidiResultCode;
    MidiVolumePercent = VolumePercent;
    ScaledMidiVolume = MidiVolumePercent * VOLUME_STEP + MidiVolumePercent * VOLUME_STEP * RIGHT_CHANNEL;
    MidiResultCode = midiOutSetVolume(MEDIA_DEVICE_ID(BackgroundFormPtr->MusikMediaPlayer), ScaledMidiVolume);
    (void)MidiResultCode;
    MidiResultCode = midiOutSetVolume(MEDIA_DEVICE_ID(BackgroundFormPtr->MusikMediaPlayer) + 1, ScaledMidiVolume);
    (void)MidiResultCode;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003367e */
#define MUSIC_PLAYER BackgroundFormPtr->MusikMediaPlayer
#define NEXT_TRACK()                                                                                                   \
    SelectedMusicTrack++;                                                                                              \
    if ((int)SelectedMusicTrack > 6)                                                                                   \
    SelectedMusicTrack = 0
void UpdateMidiPlayback(void)
{
    int PreviousTrackIndex;
    uint8_t Temp[256];
    if (MusicEnabled != 0) {
        if (TMediaPlayer__GetPosition(MUSIC_PLAYER) == SavedMusicPosition) {
            PreviousTrackIndex = SelectedMusicTrack;
            NEXT_TRACK();
            while (MusicTrackEnabledFlags[SelectedMusicTrack] == 0 && PreviousTrackIndex != SelectedMusicTrack) {
                NEXT_TRACK();
            }
            if (MEDIA_ERROR(MUSIC_PLAYER) == 0)
                TMediaPlayer__Stop(MUSIC_PLAYER);
            if (MEDIA_ERROR(MUSIC_PLAYER) == 0)
                TMediaPlayer__Eject(MUSIC_PLAYER);
            TMediaPlayer__Close(MUSIC_PLAYER);
            PStrStore((PStrLoad(Temp, MusicDirectory), PStrCat(Temp, TrackFileNames[SelectedMusicTrack]), Temp),
                      MEDIA_FILE_NAME(MUSIC_PLAYER), 255);
            if (MEDIA_ERROR(MUSIC_PLAYER) == 0)
                TMediaPlayer__Open(MUSIC_PLAYER);
            if (MEDIA_ERROR(MUSIC_PLAYER) == 0)
                TMediaPlayer__Play(MUSIC_PLAYER);
        }
        SavedMusicPosition = TMediaPlayer__GetPosition(MUSIC_PLAYER);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000337de */
void ResetMidiPlaylist(void)
{
    int TrackIndex;
    for (TrackIndex = 0; TrackIndex <= 6; TrackIndex++) {
        MusicTrackEnabledFlags[TrackIndex] = 1;
    }
    SelectedMusicTrack = 0;
    SavedMusicPosition = 12345;
    if (MusicEnabled != 0) { /* an empty statement in the original */
    }
}
#endif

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
#ifdef ENGLISH
void UpdateHoveredMainMenuItem(void)
{
    int8_t UnusedIndex;
    (void)UnusedIndex;
    MainMenuItemIndex = GetMainMenuItemUnderCursor();
}
#else
void UpdateHoveredMainMenuItem(void)
{
    int8_t ItemIndex;
    MainMenuItemIndex = 23;
    for (ItemIndex = 0; ItemIndex <= 22; ItemIndex++) {
        if (ModeBarBounds[ItemIndex][0] <= PointerMouseX && ModeBarBounds[ItemIndex][1] >= PointerMouseX) {
            MainMenuItemIndex = ItemIndex;
            ItemIndex = 22;
        }
    }
}
#endif
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003394e */
#ifdef ENGLISH
int8_t GetMainMenuItemUnderCursor(void)
{
    int8_t Result, ItemIndex, MenuItem;
    MenuItem = 23;
    for (ItemIndex = 0; ItemIndex <= 22; ItemIndex++) { /* NoMainMenuItem */
        if (ModeBarBounds[ItemIndex][0] <= PointerMouseX && ModeBarBounds[ItemIndex][1] >= PointerMouseX) {
            MenuItem = ItemIndex;
            ItemIndex = 22;
        }
    }
    if (ScenarioIndex == 10 && MenuItem == 10)
        MenuItem = 23;
    Result = MenuItem;
    return Result;
}
#else
int8_t GetMainMenuItemUnderCursor(void)
{
    int8_t Result;
    int8_t ItemIndex;
    Result = 0x17;
    for (ItemIndex = 0; ItemIndex <= 22; ItemIndex++) { /* NoMainMenuItem */
        if (ModeBarBounds[ItemIndex][0] <= PointerMouseX && ModeBarBounds[ItemIndex][1] >= PointerMouseX) {
            Result = ItemIndex;
            ItemIndex = 22;
        }
    }
    return Result;
}
#endif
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
/* ADDRESS: MAIN 0x000339c2 */
#define ON_MAP(X, Y) ((X) >= 0 && (Y) >= 0 && (X) <= LAST_MAP_TILE && (Y) <= LAST_MAP_TILE)
#define FIRST_ROW_OFFSET(Table) Table[MapFacing][Parity][0]
#define STEP(Table, Parity) Table[MapFacing][Parity]
/* the tile's top edge on the screen; off the map a flat tile at height 0 */
#define PROJECT_TILE()                                                                                                 \
    if (ON_MAP(WorldX, WorldY)) {                                                                                      \
        CornerHeight = GetViewCornerHeight(WorldX, WorldY);                                                            \
        SlopeVariant = SlopeRotationTablePtr[MapFacing][TerrainSlopeKindMap[WorldX][WorldY]];                          \
    } else {                                                                                                           \
        CornerHeight = _AX = 0;                                                                                        \
        SlopeVariant = 16;                                                                                             \
    }                                                                                                                  \
    HeightPixels = CornerHeight * 9 + TerrainSlopeHeights[SlopeVariant];                                               \
    TileTop = YOffset - HeightPixels
void NEAR ScreenPointToMapCell(int Y, int X, void *OutputPoint)
{
    int Column, YOffset, TileTop, PixelY, PixelX, NextParity, Parity, ClickY;
    int WorldX, WorldY, CornerHeight, SlopeVariant, HeightPixels;
    uint8_t Found;
    X = X - MainScreenControl->Left - MainScreenFormPtr->Hauptbild->Control.Left;
    X = MaxInt32(0L, X);
#ifdef HD
    X = MinInt32(MainScreenFormPtr->Hauptbild->Control.Width - 1, X);
#else
    X = MinInt32(MainScreenFormPtr->Hauptbild->Control.Width, X);
#endif
    Y = Y - MainScreenControl->Top - MainScreenFormPtr->Hauptbild->Control.Top;
    Y = MaxInt32(0L, Y);
#ifdef HD
    Y = MinInt32(MainScreenFormPtr->Hauptbild->Control.Height - 1, Y);
    X = X / MapScale;
    Y = Y / MapScale;
#else
    Y = MinInt32(MainScreenFormPtr->Hauptbild->Control.Height, Y);
#endif
    Column = X / 32;
    CacheBitmapCanvasHandles();
    ClickY = Y;
    Parity = (Column % 2 + ViewportParityBias) % 2;
    Found = 0;
    YOffset = -16;
#ifdef HD
    HDColumnOrigin(Column, Parity, &WorldX, &WorldY);
#else
    WorldX = ColumnOffsetsX[MapFacing][Parity][Column] + ViewportOriginXSigned + FIRST_ROW_OFFSET(RowOffsetsX);
    WorldY = ColumnOffsetsY[MapFacing][Parity][Column] + ViewportOriginYSigned + FIRST_ROW_OFFSET(RowOffsetsY);
#endif
    NextParity = 1 - Parity;
    do {
        PROJECT_TILE();
        if (TileTop > ClickY) {
            Found = 1;
            YOffset = YOffset - 16;
            NextParity = 1 - NextParity;
            WorldX = WorldX - STEP(RowStepsX, NextParity);
            WorldY = WorldY - STEP(RowStepsY, NextParity);
            PROJECT_TILE();
            PixelY = ClickY - TileTop;
            PixelX = X % 32 + NextParity * 32;
            if (GetPixel(GroundAtlasDC, GraphicPositionRows[SlopeVariant][1] + PixelX,
                         GraphicPositionRows[SlopeVariant][2] + PixelY) ==
                0) { /* outside the tile's diamond: the row above */
                ((TPoint *)OutputPoint)->X = WorldX - STEP(RowStepsX, 1 - NextParity);
                ((TPoint *)OutputPoint)->Y = WorldY - STEP(RowStepsY, 1 - NextParity);
            } else {
                ((TPoint *)OutputPoint)->X = WorldX;
                ((TPoint *)OutputPoint)->Y = WorldY;
            }
        }
        YOffset = YOffset + 16;
        WorldX = STEP(RowStepsX, NextParity) + WorldX;
        WorldY = STEP(RowStepsY, NextParity) + WorldY;
        NextParity = 1 - NextParity;
    } while (Found == 0);
}
#undef STEP
#undef ON_MAP
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033d8d */
void ReadCursorMapCell(void *OutputPoint)
{
    TPoint CursorPos;
    GetCursorPos(&CursorPos);
    ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00033dad */
void ReadCursorMapCellAbovePointer(void *OutputPoint)
{
    TPoint CursorPos;
    GetCursorPos(&CursorPos);
    CursorPos.Y = CursorPos.Y - MAP_PIXELS(16);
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
