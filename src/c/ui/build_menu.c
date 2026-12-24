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

/* a choice's variant of any mode; the choice's offset is formed first, in DX */
#ifdef __BORLANDC__
#define MODE_CHOICE(Mode, Choice, Variant)                                                                             \
    (*(int *)(_DX = (Choice) << 3, (uint8_t *)(Obj->ChoiceVariants - 9)[Mode] + _DX + (Variant) * 2))
#else
#define MODE_CHOICE(Mode, Choice, Variant) ((Obj->ChoiceVariants - 9)[Mode][Choice][Variant])
#endif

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

#pragma option -O- /* -O cross-jumps the arm tails */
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
            _DX = (Self->ControlBounds - 1)[Self->LayoutIndex][8].Top;
            SelectBuildChoiceAtListY(Y - _DX, Self);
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
        TForm__SetClientHeight(16, BuildMenuFormPtr);
        Self->TitleDoubleClick = (Shift & 0x40) != 0; /* ssDouble */
    }
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000304e7 */
#define RELEASE_CONTROL(Release)                                                                                       \
    Release(Self);                                                                                                     \
    TControl__Refresh(Self->MenuImage);                                                                                \
    PlaySoundEffect(10)
#define FIRST_VISIBLE_CHOICE (Self->FirstVisibleChoice - 9)[Self->BuildMode]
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
                _AX = ((Self->ChoiceRotation - 9)[Self->BuildMode] + 1) % 4;
                _DL = _AL;
                (Self->ChoiceRotation - 9)[Self->BuildMode] = _DL;
                DrawSelectedBuildingDetails(Self);
            }
            TControl__Refresh(Self->MenuImage);
        } else if (Self->PressedControl == 5) {
            RestoreBuildScrollUpButton(Self);
            PlaySoundEffect(10);
            if (HitTestBuildMenuControl(X, Y, 5, Self)) {
                _DX = (int)MaxInt32(0, FIRST_VISIBLE_CHOICE - 1);
                FIRST_VISIBLE_CHOICE = _DX;
                DrawBuildMenuChoiceList(Self);
            }
            TControl__Refresh(Self->MenuImage);
        } else if (Self->PressedControl == 7) {
            RestoreBuildScrollDownButton(Self);
            PlaySoundEffect(10);
            if (HitTestBuildMenuControl(X, Y, 7, Self)) {
                _DX = (int)MinInt32(MaxInt32(0, RIGHT_FIRST(_DX, (Self->ChoiceCounts - 9)[Self->BuildMode], -,
                                                            (BuildMenuVisibleRows - 1)[Self->LayoutIndex])),
                                    FIRST_VISIBLE_CHOICE + 1);
                FIRST_VISIBLE_CHOICE = _DX;
                DrawBuildMenuChoiceList(Self);
            }
            TControl__Refresh(Self->MenuImage);
        }
    }
    if (Self->PressedControl == 2 && Self->TitleDoubleClick == 0)
        TForm__SetClientHeight((Self->ControlBounds - 1)[Self->LayoutIndex][0].Bottom + 1, BuildMenuFormPtr);
    Self->PressedControl = 0;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0003080f */
/* the bounds' last index first, in CX, then the control's, in DX, as FAR_CELL3 */
#define BOUND_CELL(Layout, Control, Field)                                                                             \
    ((int *)(_CX = (Field) << 1, _DX = (Control) << 3, _AX = (Layout) << 8,                                            \
             (uint8_t *)Obj->ControlBounds + _AX + _DX + _CX))[-128]
/* FRAME 778 */
void LoadBuildMenuCaptionsAndBounds(TBuildMenuState *Obj)
{
    struct {
        uint8_t Temp[256], Line[256], DataFile[256];
        uint8_t UnusedByte;
        int8_t FieldIndex, ControlIndex, CaptionIndex;
        int VariantIndex, EntryIndex;
        uint8_t UnusedByte2;
        uint8_t Mode;
    } L;
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x7F7)), L.Temp)); /* Baumenu.txt */
    ResetText(L.DataFile);
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    for (L.EntryIndex = 9;; L.EntryIndex++) {
        READ_LINE_OR_HALT(L.DataFile, L.Line);
        PStrStore(L.Line, ((TCaption *)Obj->ModeCaptions - 9)[L.EntryIndex], 255);
        if (L.EntryIndex == 20)
            break;
    }
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    for (L.CaptionIndex = 0;; L.CaptionIndex++) {
        READ_LINE_OR_HALT(L.DataFile, L.Line);
        PStrStore(L.Line, ((TCaption *)Obj->ControlCaptions)[L.CaptionIndex], 255);
        if (L.CaptionIndex == 9)
            break;
    }
    CloseText(L.DataFile);
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x803)), L.Temp)); /* Baumenu.dat */
    ResetText(L.DataFile);
    for (L.Mode = 9;; L.Mode++) {
        READ_LINE_OR_HALT(L.DataFile, L.Line);
        (Obj->ChoiceCounts - 9)[L.Mode] = 0;
        for (L.EntryIndex = 0;; L.EntryIndex++) {
            for (L.VariantIndex = 0;; L.VariantIndex++) {
                _SI = (uint16_t)ReadInteger(L.DataFile);
                FAR_CELL3(int, Obj->ChoiceVariants - 9, L.Mode, L.EntryIndex, L.VariantIndex) = _SI;
                ReadEnd(L.DataFile);
                if (L.VariantIndex == 3)
                    break;
            }
            if (MODE_CHOICE(L.Mode, L.EntryIndex, 0) != -1)
                (Obj->ChoiceCounts - 9)[L.Mode]++;
            ReadLnEnd(L.DataFile);
            if (L.EntryIndex == 19)
                break;
        }
        if (L.Mode == 20)
            break;
    }
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    for (L.EntryIndex = 1;; L.EntryIndex++) {
        for (L.ControlIndex = 0;; L.ControlIndex++) {
            READ_LINE_OR_HALT(L.DataFile, L.Line);
            for (L.FieldIndex = 0;; L.FieldIndex++) {
                _SI = (int)StrToInt((SysCopy(L.Temp, L.Line, 1, 5), L.Temp));
                BOUND_CELL(L.EntryIndex, L.ControlIndex, L.FieldIndex) = _SI;
                SysDelete(L.Line, 1, 5);
                if (L.FieldIndex == 3)
                    break;
            }
            if (L.ControlIndex == 31)
                break;
        }
        if (L.EntryIndex == 2)
            break;
    }
    CloseText(L.DataFile);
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
    (_AX = (uint16_t)PREVIEW_MENU->LayoutIndex << 8, (TRect *)((uint8_t *)PREVIEW_MENU->ControlBounds + _AX - 0x100))[9]
#define SPRITE BuildingSpritePositions[Tile]
/* FRAME 12 */
void NEAR BlitBuildPreviewTile(uint16_t Tile, uint16_t Bank, int X, int Y, uint16_t Enclosing)
{
    struct {
        int BlitHeight, BlitWidth, BottomClip, TopClip, RightClip, LeftClip;
    } L;
    L.LeftClip = (int)ClampNonNegative(-X);
    L.TopClip = (int)ClampNonNegative(-Y);
    L.BlitWidth = SPRITE.Width;
    L.BlitHeight = SPRITE.Height;
    L.RightClip = (int)ClampNonNegative((_AX = X + L.BlitWidth, (int)_AX - CLIP_WIDTH));
    L.BottomClip = (int)ClampNonNegative((_AX = Y + L.BlitHeight, (int)_AX - CLIP_HEIGHT));
    X = PREVIEW_BOUNDS.Left + X + L.LeftClip;
    Y = PREVIEW_BOUNDS.Top + Y + L.TopClip;
    L.BlitWidth = L.BlitWidth - L.LeftClip - L.RightClip;
    L.BlitHeight = L.BlitHeight - L.TopClip - L.BottomClip;
    if (L.BlitWidth == 62) { /* two overlapping halves, each 32 wide */
        BitBlt(PREVIEW_DC, X, Y, 32, L.BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX, SPRITE.AndY + L.TopClip, SRCAND);
        BitBlt(PREVIEW_DC, X, Y, 32, L.BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX, SPRITE.XorY + L.TopClip,
               SRCINVERT);
        BitBlt(PREVIEW_DC, X + 30, Y, 32, L.BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX + 30,
               SPRITE.AndY + L.TopClip, SRCAND);
        BitBlt(PREVIEW_DC, X + 30, Y, 32, L.BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX + 30,
               SPRITE.XorY + L.TopClip, SRCINVERT);
    } else if (L.BlitWidth > 0 && L.BlitHeight > 0) {
        BitBlt(PREVIEW_DC, X, Y, L.BlitWidth, L.BlitHeight, BitmapCanvasDCs[Bank], SPRITE.AndX + L.LeftClip,
               SPRITE.AndY + L.TopClip, SRCAND);
        BitBlt(PREVIEW_DC, X, Y, L.BlitWidth, L.BlitHeight, BitmapCanvasDCs[Bank], SPRITE.XorX + L.LeftClip,
               SPRITE.XorY + L.TopClip, SRCINVERT);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00030e4d */
#define PREVIEW_AREA MENU_BOUND(Obj, 9)
#define KIND_FOOTPRINT Footprints[L.Kind]
/* FRAME 42 */
void DrawBuildingPreview(TBuildMenuState *Obj)
{
    struct {
        int LastRow, LastColumn;
        uint8_t UnusedByte;
        uint8_t Kind;
        uint16_t Tile;
        int YBase, XBase, WholeHeight, WholeWidth, Sum;
        uint16_t RowCount, ColumnCount;
        int Row, Column;
        uint16_t Unused, VariantSpan, FirstTile;
        int ClipHeight, ClipWidth, CenterY, CenterX;
        uint16_t DestinationDC;
    } L;
    CacheBitmapCanvasHandles();
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    L.Kind = SelectedConstructionKindStorage[0];
    RotateTileKindAndFrame((TTileKindView *)&L.Kind, 0);
    L.FirstTile = KIND_FOOTPRINT.FirstObjectIndex;
    L.VariantSpan = KIND_FOOTPRINT.VariantSpan; /* never read in the original, like CenterX and CenterY */
    L.ClipWidth = EXTENT(PREVIEW_AREA.Left, PREVIEW_AREA.Right);
    L.ClipHeight = EXTENT(PREVIEW_AREA.Top, PREVIEW_AREA.Bottom);
    L.CenterX = RIGHT_FIRST(_DX, PREVIEW_AREA.Left, +, L.ClipWidth / 2);
    L.CenterY = RIGHT_FIRST(_DX, PREVIEW_AREA.Top, +, L.ClipHeight / 2);
    L.ColumnCount = KIND_FOOTPRINT.Width;
    L.RowCount = KIND_FOOTPRINT.Height;
    L.Sum = L.ColumnCount + L.RowCount;
    L.WholeWidth = L.Sum * 31;
    L.WholeHeight = RIGHT_FIRST(_DX, L.Sum * 16, +, BuildingSpritePositions[L.FirstTile].Lift);
    L.XBase = (L.ClipWidth - L.WholeWidth) / 2;
    L.YBase = RIGHT_FIRST(_SI, (L.ClipHeight - L.WholeHeight) / 2, +, BuildingSpritePositions[L.FirstTile].Lift);
    L.LastColumn = L.ColumnCount - 1;
    L.Column = 0;
    if (L.Column <= L.LastColumn) {
        for (;; L.Column++) {
            L.LastRow = L.RowCount - 1;
            L.Row = 0;
            if (L.Row <= L.LastRow) {
                for (;; L.Row++) {
                    L.Tile = WORD_RIGHT_FIRST(_DX, L.FirstTile + L.Column, +, L.Row * L.ColumnCount);
                    BlitBuildPreviewTile(L.Tile, KIND_FOOTPRINT.ObjectSheetIndex,
                                         RIGHT_FIRST(_DX, (L.RowCount - 1 - L.Row + L.Column) * 31 + L.XBase, +,
                                                     BuildingSpritePositions[L.Tile].ShiftX),
                                         RIGHT_FIRST(_CX,
                                                     RIGHT_FIRST(_DX, L.YBase, -, BuildingSpritePositions[L.Tile].Lift),
                                                     +, (L.Column + L.Row) * 16),
                                         ENCLOSING_FRAME);
                    if (L.Row == L.LastRow)
                        break;
                }
            }
            if (L.Column == L.LastColumn)
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000310a9 */
/* FRAME 4 */
void DrawBuildingPreviewBackground(TBuildMenuState *Obj)
{
    uint16_t SourceDC, DestinationDC;
    /* the terrain placement rule also selects the preview background */
    if (PlacementRules[SelectedConstructionKind].TerrainPlacementRule == 0)
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SandBackground));
    else
        SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.GrassBackground));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(DestinationDC, MENU_BOUND(Obj, 9).Left, MENU_BOUND(Obj, 9).Top,
           EXTENT(MENU_BOUND(Obj, 9).Left, MENU_BOUND(Obj, 9).Right),
           EXTENT(MENU_BOUND(Obj, 9).Top, MENU_BOUND(Obj, 9).Bottom), SourceDC, 0, 0, SRCCOPY);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000311ce */
/* FRAME 4 */
void RestoreBuildMenuControlBitmap(int8_t ControlIndex, TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC, SourceDC;
    } L;
    _AL = Obj->LayoutIndex;
    if (_AL == 1)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.FirstLayoutBackground));
    else if (_AL == 2)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Obj->MenuBitmaps.SecondLayoutBackground));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, CONTROL_BOUNDS(Obj, ControlIndex)->Left, CONTROL_BOUNDS(Obj, ControlIndex)->Top,
           EXTENT_CX(CONTROL_BOUNDS(Obj, ControlIndex)->Left, CONTROL_BOUNDS(Obj, ControlIndex)->Right),
           EXTENT_CX(CONTROL_BOUNDS(Obj, ControlIndex)->Top, CONTROL_BOUNDS(Obj, ControlIndex)->Bottom), L.SourceDC,
           CONTROL_BOUNDS(Obj, ControlIndex)->Left, CONTROL_BOUNDS(Obj, ControlIndex)->Top, SRCCOPY);
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00031b5e */
#define CONTROL_CAPTION(Index) (Obj->ControlCaptions + ((Index) << 8))
/* ARM CALLS */
void DrawBuildMenuModeLabels(TBuildMenuState *Obj)
{
    DrawBuildMenuControlText(3, 1, 1, ((TCaption *)Obj->ModeCaptions - 9)[Obj->BuildMode], Obj);
    DrawBuildMenuControlText(13, 0, 9, CONTROL_CAPTION(0), Obj);
    DrawBuildMenuControlText(15, 0, 9, CurrencyTextPtr, Obj);
    DrawBuildMenuControlText(16, 0, 9, CONTROL_CAPTION(1), Obj);
    DrawBuildMenuControlText(19, 0, 9, CONTROL_CAPTION(2), Obj);
    DrawBuildMenuControlText(21, 0, 9, CONTROL_CAPTION(3), Obj);
    DrawBuildMenuControlText(22, 0, 9, CONTROL_CAPTION(4), Obj);
    DrawBuildMenuControlText(24, 0, 9, CONTROL_CAPTION(5), Obj);
    _AL = Obj->BuildMode;
    if (_AL == 9 || _AL == 10)
        DrawBuildMenuControlText(25, 0, 9, CONTROL_CAPTION(6), Obj);
    else
        DrawBuildMenuControlText(25, 0, 9, CONTROL_CAPTION(7), Obj);
    DrawBuildMenuControlText(27, 0, 9, CONTROL_CAPTION(3), Obj);
    DrawBuildMenuButtonLabel(30, CONTROL_CAPTION(9), Obj);
    DrawBuildMenuButtonLabel(28, CONTROL_CAPTION(8), Obj);
    DrawBuildMenuChoiceList(Obj);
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
/* ADDRESS: MAIN 0x00031d7d */
/* FRAME 4 */
void DrawPressedBuildMenuCloseButton(TBuildMenuState *Obj)
{
    struct {
        uint16_t DestinationDC, SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Obj->MenuImage));
    BitBlt(L.DestinationDC, MENU_BOUND(Obj, 1).Left, MENU_BOUND(Obj, 1).Top,
           EXTENT(MENU_BOUND(Obj, 1).Left, MENU_BOUND(Obj, 1).Right),
           EXTENT(MENU_BOUND(Obj, 1).Top, MENU_BOUND(Obj, 1).Bottom), L.SourceDC, 0, 0, SRCCOPY);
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
/* ADDRESS: MAIN 0x00032a17 */
void RefreshBuildMenuForActiveTool(TBuildMenuState *Obj)
{
    Obj->BuildMode = (uint8_t)ActiveMapToolMode;
    Obj->MainMenuItem = MainMenuItemIndex;
    _AL = Obj->BuildMode;
    if (_AL == 10 || _AL == 18 || _AL == 14)
        Obj->LayoutIndex = 2;
    else
        Obj->LayoutIndex = 1;
    Obj->PressedControl = 0;
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj->MenuImage);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj->MenuImage);
    TControl__SetLeft(0, Obj->MenuImage);
    TControl__SetTop(0, Obj->MenuImage);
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
    Obj->BuildMode = (uint8_t)ActiveMapToolMode;
    Obj->MainMenuItem = MainMenuItemIndex;
    _AL = Obj->BuildMode;
    if (_AL == 10 || _AL == 18 || _AL == 14)
        Obj->LayoutIndex = 2;
    else
        Obj->LayoutIndex = 1;
    Obj->PressedControl = 0;
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj);
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj->MenuImage);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj->MenuImage);
    TControl__SetLeft(0, Obj->MenuImage);
    TControl__SetTop(0, Obj->MenuImage);
    RestoreBuildMenuControlBitmap(0, Obj);
    DrawBuildMenuModeLabels(Obj);
    DrawSelectedBuildingDetails(Obj);
    TControl__Refresh(Obj->MenuImage);
    TControl__BringToFront(Obj);
    Obj->ActiveToolLayoutShown = 1;
    TControl__SetLeft((int)MinInt32(Obj->Form.Left, (int)DisplayWidth - Obj->Form.Width - 1), Obj);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj);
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
/* FRAME 256 */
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
/* FRAME 2 */
void InitializeBuildMenu(TBuildMenuState *Obj)
{
    struct {
        uint8_t Unused, Mode;
    } L;
    Obj->ChoiceCounts = GetMem(12);
    Obj->ChoiceVariants = GetMem(12 * 20 * 4 * 2);
    Obj->ControlCaptions = GetMem(10 * 256);
    Obj->ModeCaptions = GetMem(12 * 256);
    Obj->ControlBounds = GetMem(2 * 32 * 8);
    LoadBuildMenuCaptionsAndBounds(Obj);
    Obj->FirstVisibleChoice = GetMem(12 * 2);
    for (L.Mode = 9;; L.Mode++) {
        (Obj->SelectedChoice - 9)[L.Mode] = 0;
        (Obj->ChoiceRotation - 9)[L.Mode] = 0;
        _DX = (Obj->ChoiceCounts - 9)[L.Mode];
        (Obj->SelectableCount - 9)[L.Mode] = _DX;
        (Obj->FirstVisibleChoice - 9)[L.Mode] = 0;
        if (L.Mode == 20)
            break;
    }
    Obj->PressedControl = 0;
    TControl__SetHeight(0, Obj);
    TForm__Show(Obj);
    Obj->LayoutIndex = 2;
    TControl__SetWidth(MENU_BOUND(Obj, 0).Right + 1, Obj->MenuImage);
    TControl__SetHeight(MENU_BOUND(Obj, 0).Bottom + 1, Obj->MenuImage);
    TControl__SetLeft(0, Obj->MenuImage);
    TControl__SetTop(0, Obj->MenuImage);
    RestoreBuildMenuControlBitmap(0, Obj);
    Obj->ActiveToolLayoutShown = 0;
    TControl__SetTop((int)(DisplayHeight - 480) / 2 + 59, Obj);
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
    FreeMem(*(TObject *)&Obj->FirstVisibleChoice, 0x18);
    FreeMem(*(TObject *)&Obj->ChoiceCounts, 0xC);
    FreeMem(*(TObject *)&Obj->ChoiceVariants, 0x780);
    FreeMem(*(TObject *)&Obj->ControlCaptions, 0xA00);
    FreeMem(*(TObject *)&Obj->ModeCaptions, 0xC00);
    FreeMem(*(TObject *)&Obj->ControlBounds, 0x200);
    TForm__Hide(Obj);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00033290 */
void TBaumenue__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TBuildMenuState *Self)
{
    _AX = *Key;
    if (IN_RANGE(_AX, 0x70, 0x7B) || IN_RANGE(_AX, '1', '9') || _AX == 19) /* VK_F1 to VK_F12, VK_PAUSE */
        THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
    else if (_AX == 39) { /* VK_RIGHT */
        MainMenuItemIndex = BuildMenuNextMode[Self->BuildMode];
        ToggleSelectedModeButton();
    } else if (_AX == 37) { /* VK_LEFT */
        MainMenuItemIndex = BuildMenuPreviousMode[Self->BuildMode];
        ToggleSelectedModeButton();
    } else if (_AX == 27) { /* VK_ESCAPE */
        DeactivateModeAndSelectDefault(Self->MainMenuItem);
        TBaumenue__CollapseBuildMenu(Self);
    } else if (_AX == 13) /* VK_RETURN */
        TBaumenue__CollapseBuildMenu(Self);
    else if (_AX == 32) /* VK_SPACE */
        TControl__BringToFront(MainScreenFormPtr);
}
#endif
#pragma option -O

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
/* ADDRESS: MAIN 0x0003367e */
#define MUSIC_PLAYER BackgroundFormPtr->MusikMediaPlayer
#define NEXT_TRACK()                                                                                                   \
    SelectedMusicTrack++;                                                                                              \
    if ((int)SelectedMusicTrack > 6)                                                                                   \
    SelectedMusicTrack = 0
/* FRAME 258 */
void UpdateMidiPlayback(void)
{
    struct {
        uint8_t Temp[256];
        int PreviousTrackIndex;
    } L;
    if (MusicEnabled != 0) {
        if (TMediaPlayer__GetPosition(MUSIC_PLAYER) == SavedMusicPosition) {
            L.PreviousTrackIndex = SelectedMusicTrack;
            NEXT_TRACK();
            for (;;) {
                if (MusicTrackEnabledFlags[SelectedMusicTrack] != 0 || L.PreviousTrackIndex == SelectedMusicTrack)
                    break;
                NEXT_TRACK();
            }
            if (MEDIA_ERROR(MUSIC_PLAYER) == 0)
                TMediaPlayer__Stop(MUSIC_PLAYER);
            if (MEDIA_ERROR(MUSIC_PLAYER) == 0)
                TMediaPlayer__Eject(MUSIC_PLAYER);
            TMediaPlayer__Close(MUSIC_PLAYER);
            PStrStore((PStrLoad(L.Temp, MusicDirectory), PStrCat(L.Temp, TrackFileNames[SelectedMusicTrack]), L.Temp),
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
#pragma option -O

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
/* ADDRESS: MAIN 0x000339c2 */
typedef int TRowOffsets[27];
#define ON_MAP(X, Y) ((X) >= 0 && (Y) >= 0 && (X) <= LAST_MAP_TILE && (Y) <= LAST_MAP_TILE)
#define FIRST_ROW_OFFSET(Table) (*FAR_CELL(TRowOffsets, Table, MapFacing, L.Parity, _DX))
#define STEP(Table, Parity) FAR_CELL(int, Table, MapFacing, Parity, _DX)
/* the tile's top edge on the screen; off the map a flat tile at height 0 */
#define PROJECT_TILE()                                                                                                 \
    if (ON_MAP(L.WorldX, L.WorldY)) {                                                                                  \
        L.CornerHeight = GetViewCornerHeight(L.WorldX, L.WorldY);                                                      \
        L.SlopeVariant = FAR_CELL(uint8_t, SlopeRotationTablePtr, MapFacing,                                           \
                                  MAP_CELL(TerrainSlopeKindMap, L.WorldX, L.WorldY), _DX);                             \
    } else {                                                                                                           \
        L.CornerHeight = _AX = 0;                                                                                      \
        L.SlopeVariant = 16;                                                                                           \
    }                                                                                                                  \
    L.HeightPixels = L.CornerHeight * 9 + TerrainSlopeHeights[L.SlopeVariant];                                         \
    L.TileTop = L.YOffset - L.HeightPixels
/* FRAME 28 */
void NEAR ScreenPointToMapCell(int Y, int X, void *OutputPoint)
{
    struct {
        uint8_t Unused, Found;
        int HeightPixels, SlopeVariant, CornerHeight, WorldY, WorldX;
        int MouseY, Parity, NextParity, PixelX, PixelY, TileTop, YOffset, Column;
    } L;
    X = X - MainScreenControl->Left - MainScreenFormPtr->Hauptbild->Control.Left;
    X = MaxInt32(0L, (int32_t)X);
    X = MinInt32((int32_t)MainScreenFormPtr->Hauptbild->Control.Width, (int32_t)X);
    Y = Y - MainScreenControl->Top - MainScreenFormPtr->Hauptbild->Control.Top;
    Y = MaxInt32(0L, (int32_t)Y);
    Y = MinInt32((int32_t)MainScreenFormPtr->Hauptbild->Control.Height, (int32_t)Y);
    L.Column = X / 32;
    CacheBitmapCanvasHandles();
    L.MouseY = Y;
    _AX = L.Column % 2 + ViewportParityBias;
    L.Parity = (int)_AX % 2;
    L.Found = 0;
    L.YOffset = -16;
    L.WorldX = RIGHT_FIRST(_SI, FAR_CELL3(int, ColumnOffsetsX, MapFacing, L.Parity, L.Column) + ViewportOriginXSigned,
                           +, FIRST_ROW_OFFSET(RowOffsetsX));
    L.WorldY = RIGHT_FIRST(_SI, FAR_CELL3(int, ColumnOffsetsY, MapFacing, L.Parity, L.Column) + ViewportOriginYSigned,
                           +, FIRST_ROW_OFFSET(RowOffsetsY));
    L.NextParity = 1 - L.Parity;
    do {
        PROJECT_TILE();
        if (L.TileTop > L.MouseY) {
            L.Found = 1;
            L.YOffset = L.YOffset - 16;
            L.NextParity = 1 - L.NextParity;
            L.WorldX = RIGHT_FIRST(_DX, L.WorldX, -, STEP(RowStepsX, L.NextParity));
            L.WorldY = RIGHT_FIRST(_DX, L.WorldY, -, STEP(RowStepsY, L.NextParity));
            PROJECT_TILE();
            L.PixelY = L.MouseY - L.TileTop;
            L.PixelX = RIGHT_FIRST(_SI, X % 32, +, L.NextParity * 32);
            if (GetPixel(GroundAtlasDC, GraphicPositionRows[L.SlopeVariant][1] + L.PixelX,
                         GraphicPositionRows[L.SlopeVariant][2] + L.PixelY) ==
                0) { /* outside the tile's diamond: the row above */
                ((TPoint *)OutputPoint)->X = RIGHT_FIRST(_DX, L.WorldX, -, STEP(RowStepsX, 1 - L.NextParity));
                ((TPoint *)OutputPoint)->Y = RIGHT_FIRST(_DX, L.WorldY, -, STEP(RowStepsY, 1 - L.NextParity));
            } else {
                ((TPoint *)OutputPoint)->X = L.WorldX;
                ((TPoint *)OutputPoint)->Y = L.WorldY;
            }
        }
        L.YOffset = L.YOffset + 16;
        L.WorldX = STEP(RowStepsX, L.NextParity) + L.WorldX;
        L.WorldY = STEP(RowStepsY, L.NextParity) + L.WorldY;
        L.NextParity = 1 - L.NextParity;
    } while (L.Found == 0);
}
#undef STEP
#undef ON_MAP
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
