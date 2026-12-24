/* SABOTAGE.PAS: map tool dispatch (German build only). */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/animation.h"
#include "ui/build_menu.h"
#include "game/game_data.h"
#include "ui/finance_menu.h"
#include "render/graphics.h"
#include "game/map.h"
#include "game/sound.h"
#include "game/world_objects.h"
#include "ui/news_tv.h"
#include "ui/sabotage.h"

#define SELECTED (*(int8_t *)&AuctionStateStorage[124])
#define KEYBOARD_ORDER(I) PadData1600_0000_L0000[0x130 + (I)]

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052ad7 */
/* FRAME 2 */
uint8_t NEAR PointInSabotageControl(int X, int Y, int8_t ControlIndex)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, SaboButtonBounds[ControlIndex][0], SaboButtonBounds[ControlIndex][1],
                               SaboButtonBounds[ControlIndex][2], SaboButtonBounds[ControlIndex][3]);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052b24 */
void TSabowin__Schreibaufpressedbutton(int8_t Index, uint8_t *CaptionArg, TSabowin *Self)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(*(TObject *)&Self->Saboimage, 9, SaboButtonBounds[Index][0] + 3, SaboButtonBounds[Index][1] + 2,
                   SaboButtonBounds[Index][2] - SaboButtonBounds[Index][0], 1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052b9f */
void TSabowin__Schreibaufunpressedbutton(int8_t Index, uint8_t *CaptionArg, TSabowin *Self)
{
    uint8_t Caption[256];
    StrParam(Caption, CaptionArg);
    DrawBitmapText(*(TObject *)&Self->Saboimage, 9, SaboButtonBounds[Index][0] + 2, SaboButtonBounds[Index][1] + 1,
                   SaboButtonBounds[Index][2] - SaboButtonBounds[Index][0], 1, 1, Caption);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052c18 */
void TSabowin__Malbuttonunpressed(int8_t ControlIndex, TSabowin *Self)
{
    TSabowin__ErneuerFenster(ControlIndex, Self);
    if (ControlIndex == 4)
        TSabowin__Schreibaufunpressedbutton(ControlIndex, SabotageCancelPtr, Self);
    else if (ControlIndex == 6)
        TSabowin__Schreibaufunpressedbutton(ControlIndex, SabotageApplyPtr, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052c62 */
/* FRAME 4 */
void TSabowin__Malbuttonpressed(int8_t ControlIndex, TSabowin *Self)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->Saboimage)); /* Saboimage */
    _AL = ControlIndex;
    if (_AL == 2)
        L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1)); /* SabotageCloseRegion */
    else if (_AL == 4 || _AL == 6)
        L.SourceDC = TCanvas__GetHandle(
            TBitmap__GetCanvas(SaboPressedButtonBitmap)); /* SabotageCancelRegion, SabotageApplyRegion */
    BitBlt(L.DestinationDC, SabotageControlBounds[ControlIndex][0], SabotageControlBounds[ControlIndex][1],
           DISTANCE(SabotageControlBounds[ControlIndex][0], SabotageControlBounds[ControlIndex][2]),
           DISTANCE(SabotageControlBounds[ControlIndex][1], SabotageControlBounds[ControlIndex][3]), L.SourceDC, 0, 0,
           0x00CC0020L);
    if (ControlIndex == 4)
        TSabowin__Schreibaufpressedbutton(ControlIndex, SabotageCancelPtr, Self);
    else if (ControlIndex == 6)
        TSabowin__Schreibaufpressedbutton(ControlIndex, SabotageApplyPtr, Self);
}
#endif

#define SABO_PRESS(Region)                                                                                             \
    {                                                                                                                  \
        SabotagePressedControlIndex = (Region);                                                                        \
        TSabowin__Malbuttonpressed((Region), Self);                                                                    \
        TControl__Refresh(Self->Saboimage);                                                                            \
        PlaySoundEffect(8);                                                                                            \
    } /* Saboimage */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052d67 */
/* ARM CALLS */
void TSabowin__SaboimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TSabowin *Self)
{
    SabotagePressedControlIndex = 0;
    if (Button != 0)
        return; /* mbLeft only */
    if (PointInSabotageControl(X, Y, 2))
        SABO_PRESS(2) /* close */
    else if (PointInSabotageControl(X, Y, 4))
        SABO_PRESS(4) /* cancel */
    else if (PointInSabotageControl(X, Y, 6))
        SABO_PRESS(6)                           /* apply */
    else if (PointInSabotageControl(X, Y, 1)) { /* title */
        SabotagePressedControlIndex = 1;
        GetCursorPos(&WindowDragOffset);
        WindowDragOffset.X = WindowDragOffset.X - SaboForm->Form.Left;
        WindowDragOffset.Y = WindowDragOffset.Y - SaboForm->Form.Top;
        TForm__SetClientHeight(16, SaboForm);
    } else if (PointInSabotageControl(X, Y, 12)) { /* list */
        SabotagePressedControlIndex = 12;
        if ((Y - SabotageControlBounds[12][1]) / 14 <= 8) { /* SabotageActionCount - 1 */
            SELECTED = SabotageRowToItem[(Y - SabotageControlBounds[12][1]) / 14];
            TSabowin__Textefestlegen(Self);
            TControl__Refresh(Self->Saboimage);
        }
        PlaySoundEffect(9);
    }
}
#endif

#define SABO_RELEASE(Region)                                                                                           \
    {                                                                                                                  \
        TSabowin__Malbuttonunpressed((Region), Self);                                                                  \
        TControl__Refresh(Self->Saboimage);                                                                            \
        PlaySoundEffect(10);                                                                                           \
    } /* Saboimage */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052ecc */
void TSabowin__SaboimageMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TSabowin *Self)
{
    if (SabotagePressedControlIndex == 1 && (Shift & 8) != 0) { /* ssLeft */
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
/* ADDRESS: MAIN 0x00052f4e */
/* ARM CALLS */
void TSabowin__SaboimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TSabowin *Self)
{
    if (Button != 0)
        return; /* mbLeft only */
    if (SabotagePressedControlIndex == 2) {
        SABO_RELEASE(2)
        if (PointInSabotageControl(X, Y, 2)) {
            TForm__Hide(SaboForm);
            DeactivateModeButton(21);
            ActivateModeButton(22);
            ActiveMapToolMode = 22;
        }
    } else if (SabotagePressedControlIndex == 4) {
        SABO_RELEASE(4)
        if (PointInSabotageControl(X, Y, 4)) {
            TForm__Hide(SaboForm);
            DeactivateModeButton(21);
            ActivateModeButton(22);
            ActiveMapToolMode = 22;
        }
    } else if (SabotagePressedControlIndex == 6) {
        SABO_RELEASE(6)
        ActiveMapToolMode = 21;
        SabotageTargetSelectionFlag = 1;
        if (PointInSabotageControl(X, Y, 6))
            TForm__Hide(SaboForm);
    } else if (SabotagePressedControlIndex == 1)
        TForm__SetClientHeight(SabotageControlBounds[0][3], SaboForm);
} /* SabotageWindowRegion.Bottom */
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00053079 */
#define REGION(Index) SabotageControlBounds[Index]
#define SELECTED_ACTION SabotageActionTable[(int8_t)SelectedSabotageItem]
#define DRAW_IN_REGION(Font, Index, Top, Centered, Text)                                                               \
    DrawBitmapText(*(TObject *)&Self->Saboimage, Font, REGION(Index)[0], Top, REGION(Index)[2] - REGION(Index)[0], 0,  \
                   Centered, Text)
/* FRAME 264 */
void TSabowin__Textefestlegen(TSabowin *Self)
{
    struct {
        uint8_t Temp[256];
        uint16_t DestinationDC, SourceDC;
        int DisplayRow;
        uint8_t UnusedByte;
        int8_t ItemIndex;
    } L;
    TSabowin__Schreibaufunpressedbutton(4, SabotageCancelPtr, Self);
    TSabowin__Schreibaufunpressedbutton(6, SabotageApplyPtr, Self);
    DRAW_IN_REGION(1, 1, REGION(1)[1], 1, SabotageHeadingPtr);
    L.DisplayRow = 0;
    for (L.ItemIndex = 0;; L.ItemIndex++) {
        if (L.ItemIndex == (int8_t)SelectedSabotageItem) {
            DRAW_IN_REGION(11, 12, L.DisplayRow * 14 + REGION(12)[1], 0, SabotageActionTable[L.ItemIndex].Name);
            ARM_ENDS();
        } else
            DRAW_IN_REGION(9, 12, L.DisplayRow * 14 + REGION(12)[1], 0, SabotageActionTable[L.ItemIndex].Name);
        L.DisplayRow++;
        if (L.ItemIndex == 8)
            break;
    }
    TSabowin__ErneuerFenster(13, Self); /* the name */
    DRAW_IN_REGION(9, 13, REGION(13)[1], 1, SELECTED_ACTION.Name);
    TSabowin__ErneuerFenster(14, Self); /* the details */
    DRAW_IN_REGION(9, 14, REGION(14)[1], 1, SELECTED_ACTION.Description);
    DRAW_IN_REGION(9, 14, REGION(14)[3] - 56, 1, SabotageDetailTexts[0]);
    DRAW_IN_REGION(9, 14, REGION(14)[3] - 42, 1, SELECTED_ACTION.UsableOnText);
    DRAW_IN_REGION(9, 14, REGION(14)[3] - 28, 1, SabotageDetailTexts[1]);
    DRAW_IN_REGION(9, 14, REGION(14)[3] - 14, 1,
                   (FormatScaledInteger(L.Temp, SELECTED_ACTION.Cost), PStrCat(L.Temp, CODE_LITERAL(0x3077)),
                    PStrCat(L.Temp, CurrencyTextPtr), L.Temp));
    SaboPreviewBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, SELECTED_ACTION.ImageName);
    TGraphic__LoadFromFile(L.Temp, SaboPreviewBitmap);
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SaboPreviewBitmap));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->Saboimage));
    BitBlt(L.DestinationDC, REGION(3)[0], REGION(3)[1], REGION(3)[2] - REGION(3)[0], REGION(3)[3] - REGION(3)[1],
           L.SourceDC, 0, 0, SRCCOPY);
    TObject__Free(SaboPreviewBitmap);
    TControl__Refresh(SaboForm->Saboimage);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000533d0 */
/* FRAME 4 */
void TSabowin__ErneuerFenster(int8_t ControlIndex, TSabowin *Self)
{
    struct {
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SaboBackgroundBitmap));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->Saboimage)); /* Saboimage */
    BitBlt(L.DestinationDC, SabotageControlBounds[ControlIndex][0], SabotageControlBounds[ControlIndex][1],
           DISTANCE(SabotageControlBounds[ControlIndex][0], SabotageControlBounds[ControlIndex][2]),
           DISTANCE(SabotageControlBounds[ControlIndex][1], SabotageControlBounds[ControlIndex][3]), L.SourceDC,
           SabotageControlBounds[ControlIndex][0], SabotageControlBounds[ControlIndex][1], 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000534a2 */
/* FRAME 260 */
void TSabowin__FormShow(TObject Sender, TSabowin *Self)
{
    struct {
        uint8_t Temp[256];
        uint16_t DestinationDC;
        uint16_t SourceDC;
    } L;
    TControl__SetClientWidth(SabotageControlBounds[0][2], SaboForm->Saboimage); /* Saboimage, region 0 */
    TControl__SetClientHeight(SabotageControlBounds[0][3], SaboForm->Saboimage);
    TForm__SetClientWidth(SabotageControlBounds[0][2], SaboForm);
    TForm__SetClientHeight(SabotageControlBounds[0][3], SaboForm);
    SaboBackgroundBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x348C)); /* samenu.bmp; offset copied from the original */
    TGraphic__LoadFromFile(L.Temp, SaboBackgroundBitmap);
    SaboPressedButtonBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x3497)); /* sabupr.BMP */
    TGraphic__LoadFromFile(L.Temp, SaboPressedButtonBitmap);
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SaboBackgroundBitmap));
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Self->Saboimage));
    BitBlt(L.DestinationDC, SabotageControlBounds[0][0], SabotageControlBounds[0][1],
           SabotageControlBounds[0][2] - SabotageControlBounds[0][0],
           SabotageControlBounds[0][3] - SabotageControlBounds[0][1], L.SourceDC, 0, 0, 0x00CC0020L);
    TSabowin__Textefestlegen(Self);
    TControl__Refresh(Self->Saboimage);
    PlaySoundEffect(13);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000535ee */
void TSabowin__FormHide(TObject Sender, TSabowin *Self)
{
    PlaySoundEffect(14);
    TObject__Free(SaboBackgroundBitmap);
    TObject__Free(SaboPressedButtonBitmap);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0005361f */
#define ACTION SabotageActionTable[L.ActionIndex]
#define READ_TEXT(Field, MaxLength)                                                                                    \
    READ_LINE(L.DataFile, L.Line);                                                                                     \
    PStrStore(L.Line, Field, MaxLength)
/* ACTION.AllowedBuildingKinds[Index]; the kind's offset is formed first, in DX */
#ifdef __BORLANDC__
#define ALLOWED_KIND(Index) *(_DX = (Index) << 1, (uint16_t *)((uint8_t *)ACTION.AllowedBuildingKinds + _DX))
#else
#define ALLOWED_KIND(Index) ACTION.AllowedBuildingKinds[Index]
#endif
/* FRAME 774 */
void LoadSabotageData(void)
{
    struct {
        uint8_t Temp[256];
        int KindIndex;
        uint8_t Line[256], UnusedByte;
        int8_t ActionIndex;
        TText DataFile;
        int FlagIndex;
    } L;
    SabotageHeadingPtr = GetMem(256);
    SabotageCancelPtr = GetMem(256);
    SabotageApplyPtr = GetMem(256);
    SabotageActionTable = GetMem(9 * sizeof(TSabotageAction));
    SabotageDetailTexts = GetMem(2 * sizeof(TShortCaption));
    AssignText(L.DataFile,
               (PStrLoad(L.Temp, TextDirectory), PStrCat(L.Temp, CODE_LITERAL(0x3612)), L.Temp)); /* sabotage.txt */
    ResetText(L.DataFile);
    READ_TEXT(SabotageDetailTexts[0], 20);
    READ_TEXT(SabotageDetailTexts[1], 20);
    for (L.ActionIndex = 0;; L.ActionIndex++) {
        if (Eof(L.DataFile) == 0) {
            READ_TEXT(ACTION.Name, 20);
            READ_TEXT(ACTION.ImageName, 12);
            READ_TEXT(ACTION.Description, 255);
            READ_TEXT(ACTION.UsableOnText, 255);
            READ_LINE(L.DataFile, L.Line);
            LONG_STORE(StrToInt(L.Line), &ACTION.Cost);
            READ_LINE(L.DataFile, L.Line);
            for (L.KindIndex = 0;; L.KindIndex++) {
                _CX = (uint16_t)StrToInt((SysCopy(L.Temp, L.Line, 1, 5), L.Temp));
                ALLOWED_KIND(L.KindIndex) = _CX;
                SysDelete(L.Line, 1, 5);
                if (L.KindIndex == 5)
                    break;
            }
        } else
            Halt(0);
        if (L.ActionIndex == 8)
            break;
    }
    CloseText(L.DataFile);
    LoadSabotageText();
    for (L.FlagIndex = 0;; L.FlagIndex++) { /* one pass, as in the original */
        (&SabotageTargetSelectionFlag)[L.FlagIndex] = 0;
        if (L.FlagIndex == 0)
            break;
    }
    SelectedSabotageItem = 0;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000538f8 */
void FreeSabotageData(void)
{
    FreeMem(*(TObject NEAR *)&SabotageHeadingPtr, 0x100);
    FreeMem(*(TObject NEAR *)&SabotageCancelPtr, 0x100);
    FreeMem(*(TObject NEAR *)&SabotageApplyPtr, 0x100);
    FreeMem(SabotageActions, 0x13C2);
    FreeMem(SabotageDetailLabels, 0x2A);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0005394c */
#pragma option -O-
void TSabowin__FormKeyDown(void *Sender, uint16_t *Key, uint8_t Shift, TSabowin *Self)
{
    if (Shift == 0 || Shift == 1) {
        _AX = *Key;
        if (_AX == 27 || _AX == 32) {
            TForm__Hide(SabotageWindowStorage);
            DeactivateModeButton(21);
            ActivateModeButton(22);
            ActiveMapToolMode = 22;
        } else if (_AX == 38) {
            if (KEYBOARD_ORDER(SELECTED) > 0) {
                SELECTED--;
                TSabowin__Textefestlegen(Self);
                TControl__Refresh(Self->Saboimage);
            }
        } else if (_AX == 40) {
            if (KEYBOARD_ORDER(SELECTED) < 8) {
                SELECTED++;
                TSabowin__Textefestlegen(Self);
                TControl__Refresh(Self->Saboimage);
            }
        } else if (_AX == 13) {
            TSabowin__Malbuttonunpressed(6, Self);
            TControl__Refresh(Self->Saboimage);
            PlaySoundEffect(10);
            ActiveMapToolMode = 21;
            SabotageTargetSelectionFlag = 1;
            TForm__Hide(SabotageWindowStorage);
        }
    } else if (Shift == 2 && *Key == 0x73) {
        *Key = 255;
        TForm__Hide(SabotageWindowStorage);
        DeactivateModeButton(21);
        ActivateModeButton(22);
        ActiveMapToolMode = 22;
    }
}
#pragma option -O
#endif

#ifdef SPLICE /* the map-tool routines are {$IFNDEF ENGLISH} in SABOTAGE.PAS */
#define TERRAIN_EDIT(NAME, EDIT)                                                                                       \
    void NEAR NAME(uint8_t Actor)                                                                                      \
    {                                                                                                                  \
        int32_t Cost;                                                                                                  \
        uint16_t EditResult;                                                                                           \
        TPoint CursorCell;                                                                                             \
        ReadCursorMapCellAbovePointer(&CursorCell);                                                                    \
        _AL = MapFacingStorage[0];                                                                                     \
        if (_AL == 0)                                                                                                  \
            EditResult = EDIT(CursorCell.X, CursorCell.Y, Actor, &Cost);                                               \
        else if (_AL == 1)                                                                                             \
            EditResult = EDIT(CursorCell.X - 1, CursorCell.Y, Actor, &Cost);                                           \
        else if (_AL == 2)                                                                                             \
            EditResult = EDIT(CursorCell.X - 1, CursorCell.Y - 1, Actor, &Cost);                                       \
        else if (_AL == 3)                                                                                             \
            EditResult = EDIT(CursorCell.X, CursorCell.Y - 1, Actor, &Cost);                                           \
        Slots[0].Kind = 0;                                                                                             \
        if (EditResult == 0) {                                                                                         \
            AdjustActorBalance(-Cost, Actor);                                                                          \
            AddFinanceAccountValue(0x6A, -Cost, FinanceMenuFormPtr);                                                   \
            RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);                                                         \
            SpawnFloatingValueIndicator(MAKE_LONG(CursorCell.X, CursorCell.Y), Cost);                                  \
            PlaySoundEffect(31);                                                                                       \
        } else if (EditResult == 1)                                                                                    \
            ShowTileStatusMessage(BlockedTileY, BlockedTileX);                                                         \
        else                                                                                                           \
            ShowStatusMessage(EditResult);                                                                             \
    }

/* ADDRESS: MAIN 0x00053a68 */
TERRAIN_EDIT(TryLowerTerrainAtCursor, LowerTerrainVertexWithCost)

/* ADDRESS: MAIN 0x00053b7c */
TERRAIN_EDIT(TryRaiseTerrainAtCursor, RaiseTerrainVertexWithCost)

/* ADDRESS: MAIN 0x00053c90 */
void NEAR DemolishAtCursor(uint8_t Actor)
{
    int32_t CursorCell;
    ReadCursorMapCell(&CursorCell);
    DemolishTileOrBuilding(CursorCell, Actor);
}

/* ADDRESS: MAIN 0x00053cb1 */
void NEAR TryConstructionAtCursor(uint8_t Actor)
{
    TPoint CursorCell;
    uint16_t PlacementResult;
    int32_t Cost; /* Borland: first declared, highest address */
    ReadCursorMapCell(&CursorCell);
    PlacementResult =
        ValidateTilePlacement(CursorCell.X, CursorCell.Y, SelectedConstructionKindStorage[0], Actor, &Cost);
    if (PlacementResult == 0) {
        PlaySoundEffect(31);
        PlaceConstruction(MAKE_LONG(CursorCell.X, CursorCell.Y), SelectedConstructionKindStorage[0], Actor, 11, Cost);
    } else if (PlacementResult == 1)
        ShowTileStatusMessage(BlockedTileY, BlockedTileX);
    else
        ShowStatusMessage(PlacementResult);
}

#define TOOL(N)                                                                                                        \
    void NEAR TryConstructionForMapTool##N(void)                                                                       \
    {                                                                                                                  \
        TryConstructionAtCursor(1);                                                                                    \
    }

/* ADDRESS: MAIN 0x00053d25 */
TOOL(9)
/* ADDRESS: MAIN 0x00053d2f */
TOOL(10)
/* ADDRESS: MAIN 0x00053d39 */
TOOL(11)
/* ADDRESS: MAIN 0x00053d43 */
TOOL(12)
/* ADDRESS: MAIN 0x00053d4d */
TOOL(13)
/* ADDRESS: MAIN 0x00053d57 */
TOOL(14)
/* ADDRESS: MAIN 0x00053d61 */
TOOL(15)
/* ADDRESS: MAIN 0x00053d6b */
TOOL(17)
/* ADDRESS: MAIN 0x00053d75 */
TOOL(18)
/* ADDRESS: MAIN 0x00053d7f */
TOOL(19)
/* ADDRESS: MAIN 0x00053d89 */
TOOL(20)

/* ADDRESS: MAIN 0x00053d93 */
void NEAR RequestSelectedSabotageAtCursor(void)
{
    UpdateHoveredMapTile();
    RequestSabotageAtTile(1, AuctionStateStorage[124], HoveredTileY, HoveredTileX);
}

/* ADDRESS: MAIN 0x00053dd0 */
void ApplySelectedMapTool(void)
{
    switch (ActiveMapToolMode) {
        case 6:
            TryRaiseTerrainAtCursor(1);
            break;
        case 7:
            TryLowerTerrainAtCursor(1);
            break;
        case 8:
            DemolishAtCursor(1);
            break;
        case 9:
            TryConstructionForMapTool9();
            break;
        case 10:
            TryConstructionForMapTool10();
            break;
        case 11:
            TryConstructionForMapTool11();
            break;
        case 12:
            TryConstructionForMapTool12();
            break;
        case 13:
            TryConstructionForMapTool13();
            break;
        case 14:
            TryConstructionForMapTool14();
            break;
        case 15:
            TryConstructionForMapTool15();
            break;
        case 16:
            break;
        case 17:
            TryConstructionForMapTool17();
            break;
        case 18:
            TryConstructionForMapTool18();
            break;
        case 19:
            TryConstructionForMapTool19();
            break;
        case 20:
            TryConstructionForMapTool20();
            break;
        case 21:
            RequestSelectedSabotageAtCursor();
            break;
    }
}

/* ADDRESS: MAIN 0x00053e3a */
void SabotageWriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x00053e41 */
void SabotageReadStateHook(void *StateFile)
{
}
#endif
