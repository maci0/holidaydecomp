/* INFOBOXU.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "ui/info_box.h"
#include "ui/news_tv.h"
#include "ui/game_over.h"
#include "game/world_objects.h"
#include "ui/top_menu.h"
#include "ui/main_window.h"

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0007014b */
#define SET_VALUE(String) PStrStore(String, L.ValueText, 255)
#define FORMAT(Function, Value) SET_VALUE((Function(L.T.Row.Text, Value), L.T.Row.Text))
#define APPEND(String) PStrCat(L.T.Row.Text, String)
#define APPEND_NUMBER(Value) APPEND((IntToStr(L.T.Row.Number, Value), L.T.Row.Number))
#define CAPACITY ((int32_t)PlacementRules[Info->Kind].Capacity)
#define TILE (*(TPoint *)&Info->PackedMapPoint)
#define ROW Info->TextRows[RowIndex]
#define DRAW_PART(Part, Alignment, Text)                                                                               \
    DrawBitmapText(*(TObject *)&Info->Image, 9, ROW.Part##TextLeft, Info->LayoutHeight,                                \
                   RIGHT_FIRST(_DX, ROW.Part##TextRight, -, ROW.Part##TextLeft), 0,                                    \
                   Info->TextAlignments[RowIndex][Alignment], Text)
/* FRAME 768 */
void DrawInfoBoxTextRow(int8_t RowIndex, TInfoBoxState *Info)
{
    struct {
        union {
            struct {
                uint8_t Number[256], Text[256];
            } Row;
            struct {
                uint8_t Unused[252], Text[256];
                TSecondRegionChild *With;
            } Rate;
        } T;
        uint8_t ValueText[256];
    } L;
    L.ValueText[0] = 0;
    switch (RowIndex) {
        case 0:
            _AX = PlacementRules[Info->Kind].ClassID;
            if (_AX == 0 || _AX == 1 || _AX == 2) {
                SET_VALUE((PStrLoad(L.T.Row.Text, BuildingLongNames[Info->Kind]), APPEND(CODE_LITERAL(0x011E)),
                           APPEND_NUMBER((uint32_t)Info->Building[1]), APPEND(CODE_LITERAL(0x0122)), L.T.Row.Text));
                ARM_ENDS();
            } else {
                SET_VALUE(BuildingLongNames[Info->Kind]);
                ARM_ENDS();
            }
            break;
        case 1:
            if (Info->Kind == CONSTRUCTION_SITE_TILE_KIND) {
                SET_VALUE(BuildingLongNames[((TPlacementNode *)Info->Placement)->Kind]);
                ARM_ENDS();
            } else {
                _AL = Info->BaseTerrainKind;
                if (_AL == WATER_TERRAIN) {
                    if (Info->MaxTerrainCornerHeight == 0) {
                        SET_VALUE(Info->Labels[0]);
                        ARM_ENDS();
                    } else {
                        SET_VALUE(Info->Labels[1]);
                        ARM_ENDS();
                    }
                } else if (_AL == GRASS_TERRAIN) {
                    SET_VALUE(Info->Labels[2]);
                    ARM_ENDS();
                } else if (_AL == SAND_TERRAIN) {
                    SET_VALUE(Info->Labels[3]);
                    ARM_ENDS();
                } else if (_AL == GRASS_SAND_TERRAIN) {
                    SET_VALUE(Info->Labels[4]);
                    ARM_ENDS();
                } else if (_AL >= FIRST_ROAD_TERRAIN && _AL <= FIRST_GRASS_ROAD_TERRAIN - 1) {
                    SET_VALUE(Info->Labels[5]);
                    ARM_ENDS();
                } else if (_AL >= FIRST_GRASS_ROAD_TERRAIN && _AL <= LAST_GRASS_ROAD_TERRAIN) {
                    SET_VALUE(Info->Labels[6]);
                    ARM_ENDS();
                } else if (_AL >= LAST_GRASS_ROAD_TERRAIN + 1 && _AL <= FIRST_RIVER_BRIDGE_TERRAIN - 1) {
                    SET_VALUE(Info->Labels[7]);
                    ARM_ENDS();
                } else if ((_AL >= FIRST_RIVER_BRIDGE_TERRAIN && _AL <= LAST_RIVER_BRIDGE_TERRAIN) ||
                           (_AL >= FIRST_BRIDGE_SPAN_TERRAIN && _AL <= LAST_BRIDGE_SPAN_TERRAIN)) {
                    SET_VALUE(Info->Labels[8]);
                    ARM_ENDS();
                } else if (_AL >= LAST_RIVER_BRIDGE_TERRAIN + 1 && _AL <= LAST_RIVER_TERRAIN) {
                    SET_VALUE(Info->Labels[9]);
                }
            }
            break;
        case 2:
            break;
        case 3:
            SET_VALUE(TileOwnerDisplayNames[MAP_CELL(TileOwnerIdMap, TILE.X, TILE.Y)]);
            ARM_ENDS();
            break;
        case 4:
            FORMAT(FormatScaledInteger, Info->Money);
            ARM_ENDS();
            break;
        case 5:
            FORMAT(FormatScaledInteger, BuildingPrices[Info->Kind].MaintenanceCost);
            ARM_ENDS();
            break;
        case 6:
            SET_VALUE((IntToStr(L.T.Row.Text, (int32_t)Info->CountOrPercent), APPEND(CODE_LITERAL(0x0125)),
                       APPEND_NUMBER(CAPACITY), L.T.Row.Text));
            ARM_ENDS();
            break;
        case 7:
            SET_VALUE(
                (IntToStr(L.T.Row.Text, LONG_QUOTIENT(100L, LONG_PRODUCT(CAPACITY, (int32_t)Info->CountOrPercent))),
                 APPEND(CODE_LITERAL(0x0125)), APPEND_NUMBER(CAPACITY), L.T.Row.Text));
            ARM_ENDS();
            break;
        case 8:
            FORMAT(FormatScaledInteger, ((TFirstRegionChild *)Info->Building)->Fee / 4);
            ARM_ENDS();
            break;
        case 9: /* with Info.Building^ */
            L.T.Rate.With = (TSecondRegionChild *)Info->Building;
            SET_VALUE(
                (FormatScaledHundredths(
                     L.T.Rate.Text, LONG_QUOTIENT((int32_t)PlacementRules[L.T.Rate.With->Node.StructureKind].Capacity,
                                                  L.T.Rate.With->Price * 100 / 30)),
                 L.T.Rate.Text));
            PStrStore(InfoBoxCategoryNames[(int8_t)GetTileStatisticsCategory(L.T.Rate.With->Node.StructureKind)],
                      Info->TextPairs[9][0], 255);
            ARM_ENDS();
            break;
        case 10:
            FORMAT(IntToStr, (int32_t)(Info->Condition * 100 / 127));
            ARM_ENDS();
            break;
        case 11:
            SET_VALUE((PStrLoad(L.T.Row.Text, CommonCaptionsPtr[19]), APPEND(CODE_LITERAL(0x0127)),
                       APPEND_NUMBER((int32_t)(int)((TPlacementNode *)Info->Placement)->TicksRemaining),
                       APPEND(CODE_LITERAL(0x0127)), APPEND(CommonCaptionsPtr[20]), L.T.Row.Text));
            ARM_ENDS();
            break;
        case 12:
            FORMAT(IntToStr, (int32_t)(Info->MaxTerrainCornerHeight * 3));
            ARM_ENDS();
            break;
        case 14:
            FORMAT(IntToStr, (uint32_t)((TRegionState *)Info->Region)->CompositePercent);
            ARM_ENDS();
            break;
        case 15:
            FORMAT(IntToStr, ((TRegionState *)Info->Region)->Boards[1].Total);
            ARM_ENDS();
            break;
        case 16:
            FORMAT(IntToStr, (uint32_t)((TRegionState *)Info->Region)->LandTileCount);
            ARM_ENDS();
            break;
    }
    if (ROW.LeadingTextRight != 0)
        DRAW_PART(Leading, 0, Info->TextPairs[RowIndex][0]);
    if (ROW.ValueTextRight != 0)
        DRAW_PART(Value, 2, L.ValueText);
    if (ROW.TrailingTextRight != 0)
        DRAW_PART(Trailing, 1, Info->TextPairs[RowIndex][1]);
    Info->LayoutHeight = ROW.HeightAdvance + Info->LayoutHeight;
    Info->LayoutWidth = MaxInt32((int32_t)Info->LayoutWidth, (int32_t)ROW.MinimumWindowWidth);
}
#undef ROW
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007098d */
/* FRAME 8 */
void DrawInfoBoxReleasedButton(int8_t ButtonIndex, TInfoBoxState *Info)
{
    struct {
        TInfoBoxButton *With;
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L; /* with InfoBoxButtonTable^[ButtonIndex] */
    L.With = &InfoBoxButtonTable[ButtonIndex];
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Info->Image));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[L.With->ReleasedBitmapIndex]));
    BitBlt(L.DestinationDC, L.With->Left, L.With->Top, L.With->Width, L.With->Height, L.SourceDC, 0, 0, 0x00CC0020L);
    DrawBitmapText(*(TObject *)&Info->Image, 9, L.With->Left, L.With->Top + 2, L.With->Width, 0, 1, L.With->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070a44 */
/* FRAME 8 */
void DrawInfoBoxPressedButton(int8_t ButtonIndex, TInfoBoxState *Info)
{
    struct {
        TInfoBoxButton *With;
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L; /* with InfoBoxButtonTable^[ButtonIndex] */
    L.With = &InfoBoxButtonTable[ButtonIndex];
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Info->Image));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[L.With->PressedBitmapIndex]));
    BitBlt(L.DestinationDC, L.With->Left, L.With->Top, L.With->Width, L.With->Height, L.SourceDC, 0, 0, 0x00CC0020L);
    DrawBitmapText(*(TObject *)&Info->Image, 9, L.With->Left + 1, L.With->Top + 3, L.With->Width, 0, 1, L.With->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070afe */
/* FRAME 4 */
void PlaceInfoBoxButton(int8_t ButtonIndex, TInfoBoxState *Info)
{
    TInfoBoxButton *With;
    With = &InfoBoxButtonTable[ButtonIndex];
    With->Top = Info->LayoutHeight;
    With->Visible = 1;
    With->Pressed = 0;
    DrawInfoBoxReleasedButton(ButtonIndex, Info);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070b40 */
/* FRAME 8 */
void DrawInfoGroupHeader(int8_t Group, TInfoBoxState *Info)
{
    struct {
        uint8_t *Building;
        TInfoGroupLayout *Layout;
    } L; /* with Info.Building^, with GroupLayouts^[Group] */
    if (Group == 2) {
        L.Layout = &InfoBoxGroupLayouts[Group];
        L.Building = Info->Building;
        DrawBitmapText(*(TObject *)&Info->Image, 9, L.Layout->HeaderLeft, Info->LayoutHeight, L.Layout->HeaderWidth, 0,
                       0, InfoBoxCategoryNames[(int8_t)GetTileStatisticsCategory(*L.Building)]);
    } else {
        L.Layout = &InfoBoxGroupLayouts[Group];
        DrawBitmapText(*(TObject *)&Info->Image, 9, L.Layout->HeaderLeft, Info->LayoutHeight, L.Layout->HeaderWidth, 0,
                       0, L.Layout->Text);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00070c00 */
/* Value, a space and the caption for money per period, evaluated between the arguments */
#define DRAW_FOOTER(Temp, Function, Value)                                                                             \
    DrawBitmapText(                                                                                                    \
        *(TObject *)&Info->Image, 9, Layout->FooterLeft, Info->LayoutHeight, Layout->FooterWidth, 0, 1,                \
        (Function(Temp, Value), PStrCat(Temp, CODE_LITERAL(0x0BFE)), PStrCat(Temp, CommonCaptionsPtr[5]), Temp))
/* FRAME 264 */
/* IF CHAIN */
void DrawInfoGroupFooter(int8_t Group, TInfoBoxState *Info)
{
    TInfoGroupLayout *Layout; /* with GroupLayouts^[Group] */
    Layout = &InfoBoxGroupLayouts[Group];
    _AL = Group;
    if (_AL == 1) {
        uint8_t Text[256];
        DRAW_FOOTER(Text, FormatScaledInteger, ((TFirstRegionChild *)Info->Building)->Fee / 4);
    } else if (_AL == 2) {
        struct {
            uint8_t Text[256];
            const TSecondRegionChild *With;
        } L; /* with Info.Building^ */
        L.With = (TSecondRegionChild *)Info->Building;
        DRAW_FOOTER(
            L.Text, FormatScaledHundredths,
            LONG_QUOTIENT((int32_t)PlacementRules[L.With->Node.StructureKind].Capacity, L.With->Price * 100 / 30));
    }
}
#undef DRAW_FOOTER
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070d3a */
/* FRAME 6 */
void DrawInfoGroup(int8_t Group, TInfoBoxState *Info)
{
    struct {
        TInfoGroupLayout *With;
        uint8_t Unused;
        int8_t ButtonIndex;
    } L;
    for (L.ButtonIndex = 0;; L.ButtonIndex++) {
        _DX = (int)L.ButtonIndex;
        if (InfoBoxGroupButtonMasks[Group][_DX] != 0)
            PlaceInfoBoxButton(L.ButtonIndex, Info); /* [Group, ButtonIndex] */
        if (L.ButtonIndex == 8)
            break;
    }
    L.With = &InfoBoxGroupLayouts[Group];
    if (L.With->HasHeader != 0)
        DrawInfoGroupHeader(Group, Info);
    if (L.With->HasFooter != 0)
        DrawInfoGroupFooter(Group, Info);
    Info->LayoutHeight = Info->LayoutHeight + L.With->HeightAdvance;
    Info->LayoutWidth = (int)MaxInt32(Info->LayoutWidth, L.With->MinimumWindowWidth);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00070e13 */
#define READ_VALUE(Variable)                                                                                           \
    Variable = (int)ReadInteger(L.DataFile);                                                                           \
    ReadEnd(L.DataFile)
#define READ_TWO_LINES_OR_HALT() /* a heading and the line after it */                                                 \
    if (Eof(L.DataFile) == 0) {                                                                                        \
        READ_LINE(L.DataFile, L.Line);                                                                                 \
        READ_LINE(L.DataFile, L.Line);                                                                                 \
    } else                                                                                                             \
        Halt(0)
#define LINE_START(Temp, Length) (SysCopy(Temp, L.Line, 1, Length), Temp)
/* FRAME 1038 */
void LoadInfoBoxData(TInfoBoxState *Info)
{
    struct {
        uint8_t SecondTemp[256];
        union {
            uint8_t Temp[256];
            struct {
                uint8_t Unused[252];
                union {
                    TInfoGroupLayout *Group;
                    TInfoBoxButton *Button;
                } With;
            } W;
        } S;
        int FlagValue;
        uint16_t UnusedWord;
        uint8_t Line[256];
        TText DataFile;
        uint8_t UnusedByte;
        int8_t NameIndex, ButtonIndex, LayoutIndex, LabelIndex, AlignmentColumn, Pair, Column, ModeIndex, RowIndex;
    } L;
    AssignText(L.DataFile, (PStrLoad(L.S.Temp, GameDataDirectory), PStrCat(L.S.Temp, CODE_LITERAL(0xDEF)),
                            L.S.Temp)); /* Infobox.dat */
    ResetText(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.ModeIndex = 0;; L.ModeIndex++) {
        for (L.RowIndex = 0;; L.RowIndex++) {
            READ_VALUE(L.FlagValue);
            if (L.FlagValue == 0)
                FAR_CELL(uint8_t, Info->RowVisibilityMasks, L.ModeIndex, L.RowIndex, _DX) = 0;
            else
                FAR_CELL(uint8_t, Info->RowVisibilityMasks, L.ModeIndex, L.RowIndex, _DX) = 1;
            if (L.RowIndex == 16)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.ModeIndex == 14)
            break;
    }
    READ_TWO_LINES_OR_HALT();
    for (L.RowIndex = 0;; L.RowIndex++) {
        READ_LINE_OR_HALT(L.DataFile, L.Line);
        for (L.Column = 0;; L.Column++) {
            _CX = (int)StrToInt(LINE_START(L.S.Temp, 5));
            FAR_CELL(int, (int (*)[9])Info->TextRows, L.RowIndex, L.Column, _DX) = _CX;
            SysDelete(L.Line, 1, 5);
            if (L.Column == 8)
                break;
        }
        if (L.RowIndex == 16)
            break;
    }
    READ_TWO_LINES_OR_HALT();
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    *Info->WidthRef = (int)StrToInt(LINE_START(L.S.Temp, 5));
    READ_TWO_LINES_OR_HALT();
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    *Info->HeightRef = (int)StrToInt(LINE_START(L.S.Temp, 5));
    READ_TWO_LINES_OR_HALT();
    for (L.RowIndex = 0;; L.RowIndex++) {
        READ_LINE_OR_HALT(L.DataFile, L.Line);
        for (L.AlignmentColumn = 0;; L.AlignmentColumn++) {
            if (PStrDiffer(LINE_START(L.S.Temp, 5), CODE_LITERAL(0xDFB)) == 0) /* cente */
                FAR_CELL(int, (int (*)[3])Info->TextAlignments, L.RowIndex, L.AlignmentColumn, _DX) = 1;
            else if (PStrDiffer(LINE_START(L.SecondTemp, 5), CODE_LITERAL(0xE01)) == 0) /*  left */
                FAR_CELL(int, (int (*)[3])Info->TextAlignments, L.RowIndex, L.AlignmentColumn, _DX) = 0;
            else /* right */
                FAR_CELL(int, (int (*)[3])Info->TextAlignments, L.RowIndex, L.AlignmentColumn, _DX) = 2;
            SysDelete(L.Line, 1, 6);
            if (L.AlignmentColumn == 2)
                break;
        }
        if (L.RowIndex == 16)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.LayoutIndex = 0;; L.LayoutIndex++) {
        L.S.W.With.Group = &InfoBoxGroupLayouts[L.LayoutIndex];
        READ_VALUE(L.S.W.With.Group->MinimumWindowWidth);
        READ_VALUE(L.S.W.With.Group->HeightAdvance);
        READ_VALUE(L.FlagValue);
        if (L.FlagValue == 0)
            L.S.W.With.Group->HasHeader = 0;
        else
            L.S.W.With.Group->HasHeader = 1;
        READ_VALUE(L.S.W.With.Group->HeaderLeft);
        READ_VALUE(L.S.W.With.Group->HeaderWidth);
        READ_VALUE(L.FlagValue);
        if (L.FlagValue == 0)
            L.S.W.With.Group->HasFooter = 0;
        else
            L.S.W.With.Group->HasFooter = 1;
        READ_VALUE(L.S.W.With.Group->FooterLeft);
        READ_VALUE(L.S.W.With.Group->FooterWidth);
        ReadLnEnd(L.DataFile);
        if (L.LayoutIndex == 7)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.ButtonIndex = 0;; L.ButtonIndex++) {
        L.S.W.With.Button = &InfoBoxButtonTable[L.ButtonIndex];
        READ_VALUE(L.S.W.With.Button->Left);
        READ_VALUE(L.S.W.With.Button->Width);
        READ_VALUE(L.S.W.With.Button->Height);
        ReadLnEnd(L.DataFile);
        if (L.ButtonIndex == 8)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.LayoutIndex = 0;; L.LayoutIndex++) {
        for (L.ButtonIndex = 0;; L.ButtonIndex++) {
            READ_VALUE(L.FlagValue);
            if (L.FlagValue == 0)
                FAR_CELL(uint8_t, InfoBoxGroupButtonMasks, L.LayoutIndex, L.ButtonIndex, _DX) = 0;
            else
                FAR_CELL(uint8_t, InfoBoxGroupButtonMasks, L.LayoutIndex, L.ButtonIndex, _DX) = 1;
            if (L.ButtonIndex == 8)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.LayoutIndex == 7)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.ModeIndex = 0;; L.ModeIndex++) {
        for (L.LayoutIndex = 0;; L.LayoutIndex++) {
            READ_VALUE(L.FlagValue);
            if (L.FlagValue == 0)
                FAR_CELL(uint8_t, InfoBoxModeGroups, L.ModeIndex, L.LayoutIndex, _DX) = 0;
            else
                FAR_CELL(uint8_t, InfoBoxModeGroups, L.ModeIndex, L.LayoutIndex, _DX) = 1;
            if (L.LayoutIndex == 7)
                break;
        }
        ReadLnEnd(L.DataFile);
        if (L.ModeIndex == 14)
            break;
    }
    CloseText(L.DataFile);
    AssignText(L.DataFile,
               (PStrLoad(L.S.Temp, TextDirectory), PStrCat(L.S.Temp, CODE_LITERAL(0xE07)), L.S.Temp)); /* Infobox.txt */
    ResetText(L.DataFile);
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    for (L.RowIndex = 0;; L.RowIndex++) {
        for (L.Pair = 0;; L.Pair++) {
            READ_LINE_OR_HALT(L.DataFile, L.Line);
            PStrStore(L.Line, Info->TextPairs[L.RowIndex][L.Pair], 255);
            if (L.Pair == 1)
                break;
        }
        if (L.RowIndex == 16)
            break;
    }
    READ_LINE_OR_HALT(L.DataFile, L.Line);
    for (L.LabelIndex = 0;; L.LabelIndex++) {
        READ_LINE_OR_HALT(L.DataFile, L.Line);
        PStrStore(L.Line, ((TCaption *)Info->Labels)[L.LabelIndex], 255);
        if (L.LabelIndex == 9)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.LayoutIndex = 0;; L.LayoutIndex++) {
        L.S.W.With.Group = &InfoBoxGroupLayouts[L.LayoutIndex];
        ReadString(L.DataFile, L.S.W.With.Group->Text, 50);
        ReadEnd(L.DataFile);
        ReadLnEnd(L.DataFile);
        if (L.LayoutIndex == 7)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.ButtonIndex = 0;; L.ButtonIndex++) {
        L.S.W.With.Button = &InfoBoxButtonTable[L.ButtonIndex];
        ReadString(L.DataFile, L.S.W.With.Button->Text, 30);
        ReadEnd(L.DataFile);
        ReadLnEnd(L.DataFile);
        if (L.ButtonIndex == 8)
            break;
    }
    ReadLnEnd(L.DataFile);
    ReadLnEnd(L.DataFile);
    for (L.NameIndex = 0;; L.NameIndex++) {
        ReadLnEnd((ReadString(L.DataFile, InfoBoxCategoryNames[L.NameIndex], 25), L.DataFile));
        if (L.NameIndex == 9)
            break;
    }
    CloseText(L.DataFile);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000717f3 */
/* FRAME 4 */
void InitializeInfoBoxEntryBitmaps(void *UnusedWindow)
{
    struct {
        TInfoBoxButton *With;
    } L; /* with InfoBoxButtonTable^[n] */
    L.With = InfoBoxButtonTable;
    L.With->ReleasedBitmapIndex = 0;
    L.With->PressedBitmapIndex = 1;
    L.With = &InfoBoxButtonTable[1];
    L.With->ReleasedBitmapIndex = 2;
    L.With->PressedBitmapIndex = 3;
    L.With = &InfoBoxButtonTable[2];
    L.With->ReleasedBitmapIndex = 4;
    L.With->PressedBitmapIndex = 5;
    L.With = &InfoBoxButtonTable[3];
    L.With->ReleasedBitmapIndex = 0;
    L.With->PressedBitmapIndex = 1;
    L.With = &InfoBoxButtonTable[4];
    L.With->ReleasedBitmapIndex = 0;
    L.With->PressedBitmapIndex = 1;
    L.With = &InfoBoxButtonTable[5];
    L.With->ReleasedBitmapIndex = 6;
    L.With->PressedBitmapIndex = 7;
    L.With = &InfoBoxButtonTable[6];
    L.With->ReleasedBitmapIndex = 6;
    L.With->PressedBitmapIndex = 7;
    L.With = &InfoBoxButtonTable[7];
    L.With->ReleasedBitmapIndex = 6;
    L.With->PressedBitmapIndex = 7;
    L.With = &InfoBoxButtonTable[8];
    L.With->ReleasedBitmapIndex = 6;
    L.With->PressedBitmapIndex = 7;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00071899 */
void UpdateInfoBoxDescriptor(TInfoBoxState *Info)
{
    if (IsValidPackedMapPoint(Info->PackedMapPoint) != 0) {
        if (Info->UseStoredScreenPosition != 0 && GetRegionIdAtCell(TILE.X, TILE.Y) != 0) {
            Info->Region = (uint8_t *)FindRegionById(GetRegionIdAtCell(TILE.X, TILE.Y));
            Info->DisplayMode = 14;
        } else {
            Info->Kind = MAP_CELL(StructureTileKindMap, TILE.X, TILE.Y);
            Info->BaseTerrainKind = MAP_CELL(TerrainBaseKindMap, TILE.X, TILE.Y);
            Info->MaxTerrainCornerHeight = GetMaxCellHeight(TILE.X, TILE.Y);
            if (IN_SET(TerrainDisplayStructureKinds, Info->Kind)) {
                if (IN_RANGE(Info->BaseTerrainKind, 10, 58) || IN_RANGE(Info->BaseTerrainKind, 95, 100))
                    Info->DisplayMode = 11; /* a road, a river or a bridge */
                else
                    Info->DisplayMode = 12;
            } else {
                Info->DisplayMode = InfoBoxModesByClass[BuildingAttributeRows[Info->Kind][5]]; /* ClassID */
                if (Info->Kind != 31) {                                                        /* a construction site */
                    QueryClassifiedNodeValues(TILE.Y, TILE.X, &Info->Condition, &Info->Money,
                                              (int32_t *)Info->UnitValue, &Info->CountOrPercent,
                                              &Info->DistanceLookupValue, &Info->ValueRatioScore);
                    Info->Building = (uint8_t *)FindClassifiedNodeAtPoint(TILE.Y, TILE.X);
                } else
                    Info->Placement = (uint8_t *)FindPlacementContainingPoint(TILE.Y, TILE.X);
            }
        }
    } else {
        Info->DisplayMode = 12;
        Info->BaseTerrainKind = 2; /* water */
        Info->MaxTerrainCornerHeight = 0;
    }
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00071a75 */
/* FRAME 4 */
void DrawVisibleInfoBoxSections(TInfoBoxState *Info)
{
    int8_t RowIndex, GroupIndex, ButtonIndex;
    for (ButtonIndex = 0;; ButtonIndex++) {
        InfoBoxButtonTable[ButtonIndex].Visible = 0;
        if (ButtonIndex == 8)
            break;
    }
    for (RowIndex = 0;; RowIndex++) {
        if (MAP_CELL(Info->RowVisibilityMasks, (int8_t)Info->DisplayMode, RowIndex) != 0)
            DrawInfoBoxTextRow(RowIndex, Info);
        if (RowIndex == 16)
            break;
    }
    if (InfoBoxLatched != 0) {
        if (IsValidPackedMapPoint(Info->PackedMapPoint)) {
            if (MAP_CELL(TileOwnerIdMap, LOW_INT(Info->PackedMapPoint), HIGH_INT(Info->PackedMapPoint)) <= 1 &&
                MAP_CELL(TerrainBaseKindMap, LOW_INT(Info->PackedMapPoint), HIGH_INT(Info->PackedMapPoint)) !=
                    WATER_TERRAIN) {
                for (GroupIndex = 0;; GroupIndex++) {
                    if (MAP_CELL(InfoBoxModeGroups, (int8_t)Info->DisplayMode, GroupIndex) != 0)
                        DrawInfoGroup(GroupIndex, Info);
                    if (GroupIndex == 7)
                        break;
                }
            } else
                DrawInfoGroup(7, Info);
        } else
            DrawInfoGroup(7, Info);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071b92 */
/* FRAME 4 */
void RedrawInfoBox(TInfoBoxState *Info)
{
    struct {
        uint16_t SourceDC;
        uint16_t DestinationDC;
    } L;
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[8])); /* Bitmaps[background] */
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Info->Image));
    BitBlt(L.DestinationDC, 0, 0, *Info->WidthRef, *Info->HeightRef, L.SourceDC, 0, 0, 0x00CC0020L);
    UpdateInfoBoxDescriptor(Info);
    _AX = 0;
    Info->LayoutWidth = _AX;
    Info->LayoutHeight = 3; /* LayoutWidth, LayoutHeight */
    DrawVisibleInfoBoxSections(Info);
    Info->LayoutHeight += 2;
    L.DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(Info->Image));
    L.SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[8]));
    BitBlt(L.DestinationDC, Info->LayoutWidth - 3, 0, 4, Info->LayoutHeight, L.SourceDC, 283, 0, 0x00CC0020L);
    BitBlt(L.DestinationDC, 0, Info->LayoutHeight - 3, Info->LayoutWidth - 1, 4, L.SourceDC, 0, 203, 0x00CC0020L);
    TControl__Refresh(Info->Image);
}
#endif

#ifdef SPLICE
/* asmopt.py reads this routine's statement layout (Borland's listing marks a label
   followed by a new source line as a statement join), so the joins stay on one line */
/* clang-format off */
/* ADDRESS: MAIN 0x00071ccf */
/* ARM CALLS */
void PositionAndShowInfoBox(int AnchorX, int AnchorY, int32_t MapPoint, TInfoBoxState *Info)
{ Info->InfoBoxActive = 1;
  Info->PackedMapPoint = MapPoint;
  TControl__SetHeight(0, Info);
  TControl__SetTop(0, Info->Image);
  TControl__SetLeft(0, Info->Image);
  TControl__SetWidth(*Info->WidthRef, Info->Image);  /* WidthRef^ */
  TControl__SetHeight(*Info->HeightRef, Info->Image);  /* HeightRef^ */
  RedrawInfoBox(Info);
  TControl__SetWidth(Info->LayoutWidth, Info);
  TControl__SetWidth(Info->LayoutWidth, Info->Image);
  TControl__SetHeight(Info->LayoutHeight, Info->Image);
  if (Info->UseStoredScreenPosition != 0) {
    TControl__SetLeft(AnchorX, Info);
    TControl__SetTop(AnchorY, Info); }
  else {
    _DX = TControl__GetClientWidth(MainScreenFormPtr);  /* InfoBoxCursorClearance 20, InfoBoxCursorGap 10 */
    _AX = AnchorX; _AX += 20; _AX += Info->LayoutWidth;
    if ((int)_AX >= (int)_DX) goto left;
    _AX = AnchorX; _AX += 10; _AX += MainScreenFormPtr->Form.Left; TControl__SetLeft(_AX, Info); goto top;
left: _AX = AnchorX; _AX -= 10; _AX -= Info->LayoutWidth; _AX += MainScreenFormPtr->Form.Left; TControl__SetLeft(_AX, Info);
top: _DX = TControl__GetClientHeight(MainScreenFormPtr);
    _AX = AnchorY; _AX += 20; _AX += Info->LayoutHeight;
    if ((int)_AX >= (int)_DX) goto up;
    _AX = AnchorY; _AX += 10; _AX += MainScreenFormPtr->Form.Top; TControl__SetTop(_AX, Info); goto shown;
up: _AX = AnchorY; _AX -= 10; _AX -= Info->LayoutHeight; _AX += MainScreenFormPtr->Form.Top; TControl__SetTop(_AX, Info); }
shown:
  TControl__BringToFront(Info);
  TControl__SetHeight(Info->LayoutHeight, Info); }
/* clang-format on */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071e83 */
void TInfoBoxState__ShowAtStoredPosition(TInfoBoxState *Self)
{
    Self->UseStoredScreenPosition = 1;
    PositionAndShowInfoBox(Self->Form.Left, Self->Form.Top, Self->PackedMapPoint, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071eac */
void ShowInfoBoxByCursor(int AnchorX, int AnchorY, int32_t MapPoint, TInfoBoxState *Info)
{
    Info->UseStoredScreenPosition = 0;
    if (InfoBoxLatched != 0)
        SaveAndDisableOtherWindows(7);
    PositionAndShowInfoBox(AnchorX, AnchorY, MapPoint, Info);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071ee0 */
void HideInfoBox(TInfoBoxState *Info)
{
    TControl__SetHeight(0, Info);
    Info->InfoBoxActive = 0;
    if (InfoBoxLatched != 0)
        RestoreWindowEnabledStates();
    TControl__BringToFront(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071f69 */
/* FRAME 256 */
void InitializeInfoBox(TInfoBoxState *Info)
{
    uint8_t Temp[256];
    CREATE_BITMAP(Info->Bitmaps[8]);
    CREATE_BITMAP(Info->Bitmaps[0]);
    CREATE_BITMAP(Info->Bitmaps[1]);
    CREATE_BITMAP(Info->Bitmaps[2]);
    CREATE_BITMAP(Info->Bitmaps[3]);
    CREATE_BITMAP(Info->Bitmaps[4]);
    CREATE_BITMAP(Info->Bitmaps[5]);
    CREATE_BITMAP(Info->Bitmaps[6]);
    CREATE_BITMAP(Info->Bitmaps[7]);
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F13), Info->Bitmaps[8]); /* Infobox.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F1F), Info->Bitmaps[0]); /* IBButton.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F2C), Info->Bitmaps[1]); /* IBButpre.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F39), Info->Bitmaps[2]); /* IBBlnk.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F44), Info->Bitmaps[3]); /* IBBlnkpr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F51), Info->Bitmaps[4]); /* IBBrts.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F5C), Info->Bitmaps[5]); /* IBBrtspr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F1F), Info->Bitmaps[6]); /* IBButton.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x1F2C), Info->Bitmaps[7]); /* IBButpre.bmp */
    *(void *NEAR *)&InfoBoxGroupLayouts = GetMem(0x208);
    *(void *NEAR *)&InfoBoxButtonTable = GetMem(0x183);
    *(void *NEAR *)&InfoBoxGroupButtonMasks = GetMem(0x48);
    *(void *NEAR *)&InfoBoxModeGroups = GetMem(0x78);
    *(void **)&Info->RowVisibilityMasks = GetMem(0xFF);
    *(void **)&Info->TextRows = GetMem(0x132);
    *(void **)&Info->WidthRef = GetMem(2);
    *(void **)&Info->HeightRef = GetMem(2);
    *(void **)&Info->TextPairs = GetMem(0x2200);
    *(void **)&Info->TextAlignments = GetMem(0x66);
    *(void **)&Info->Labels = GetMem(0xA00);
    *(void *NEAR *)&InfoBoxCategoryNames = GetMem(0x11E);
    LoadInfoBoxData(Info);
    InitializeInfoBoxEntryBitmaps(Info);
    TControl__SetHeight(0, Info);
    Info->InfoBoxActive = 0;
    TForm__Show(Info);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072302 */
#define FREE_INFO_FIELD(Field, Size) FreeMem(*(TObject *)&Window->Field, Size)
#define FREE_INFO_BITMAP(Index) TObject__Free(Window->Bitmaps[Index])
void FreeInfoBoxResources(TInfoBoxState *Window)
{
    TForm__Hide(Window);
    FREE_INFO_FIELD(RowVisibilityMasks, 0xFF);
    FREE_INFO_FIELD(TextRows, 0x132);
    FREE_INFO_FIELD(WidthRef, 2);
    FREE_INFO_FIELD(HeightRef, 2);
    FREE_INFO_FIELD(TextPairs, 0x2200);
    FREE_INFO_FIELD(TextAlignments, 0x66);
    FREE_INFO_FIELD(Labels, 0xA00);
    FreeMem(*(TObject NEAR *)&InfoBoxGroupLayouts, 0x208);
    FreeMem(*(TObject NEAR *)&InfoBoxButtonTable, 0x183);
    FreeMem(*(TObject NEAR *)&InfoBoxGroupButtonMasks, 0x48);
    FreeMem(InfoBoxModeGroupMasks, 0x78);
    FreeMem(*(TObject NEAR *)&InfoBoxCategoryNames, 0x11E);
    FREE_INFO_BITMAP(8);
    FREE_INFO_BITMAP(0);
    FREE_INFO_BITMAP(1);
    FREE_INFO_BITMAP(2);
    FREE_INFO_BITMAP(3);
    FREE_INFO_BITMAP(4);
    FREE_INFO_BITMAP(5);
    FREE_INFO_BITMAP(6);
    FREE_INFO_BITMAP(7);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072478 */
/* FRAME 6 */
uint8_t NEAR PointInInfoBoxButton(int X, int Y, int8_t ButtonIndex)
{
    uint8_t Result;
    const TInfoBoxButton *B;
    B = &InfoBoxButtonTable[ButtonIndex];
    if (!(!(B->Left <= X)) && !(!(B->Top <= Y)) && !(!(B->Left + B->Width >= X)) && !(!(B->Top + B->Height >= Y)))
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000724d6 */
#define FEE_BUILDING ((TFirstRegionChild *)State->Building)
#define WITH_PRICE ((TSecondRegionChild *)L.With)
#define EARNS_FEE() (ClassCategories[PlacementRules[State->Building[0]].ClassID + 1] == 0)
#define PRICES_BY_KIND BuildingPrices[State->Kind]
#define PUT_UP_FOR_AUCTION(Amount)                                                                                     \
    ArmTimedEvent(BUILDING_AUCTION_EVENT, 1, 0, Amount, 0, L.With->Node.Y, L.With->Node.X)
/* FRAME 12 */
void DispatchInfoBoxAction(int8_t Action, TInfoBoxState *State)
{
    struct {
        TFirstRegionChild *With;
        uint8_t Unused[8];
    } L;
    switch (Action) {
        case 0:
            RepairBuilding(*(TObject *)&State->Building, PLAYER);
            RedrawInfoBox(State);
            break;
        case 1:
            if (EARNS_FEE()) {
                L.With = FEE_BUILDING;
                L.With->Fee = StepFeeDown(L.With->Fee);
            } else {
                L.With = FEE_BUILDING;
                WITH_PRICE->Price = StepPriceDown(WITH_PRICE->Price);
            }
            RedrawInfoBox(State);
            break;
        case 2:
            if (EARNS_FEE()) {
                L.With = FEE_BUILDING;
                L.With->Fee = StepFeeUp(L.With->Fee);
            } else {
                L.With = FEE_BUILDING;
                WITH_PRICE->Price = StepPriceUp(WITH_PRICE->Price, WITH_PRICE->Node.StructureKind);
            }
            RedrawInfoBox(State);
            break;
        case 4:
            L.With = FEE_BUILDING;
            if (TimedEventTable[BUILDING_AUCTION_EVENT].ElapsedTicks == 0) {
                if (PRICES_BY_KIND.BasePrice <= 10) {
                    PUT_UP_FOR_AUCTION(LONG_PRODUCT(2, PRICES_BY_KIND.RevenueRate));
                    ARM_ENDS();
                } else
                    PUT_UP_FOR_AUCTION(LONG_QUOTIENT(4, PRICES_BY_KIND.BasePrice));
                RedrawInfoBox(State);
            }
            break;
        case 3:
            PayForConstructionSpeedup(State->Placement, PLAYER);
            RedrawInfoBox(State);
            break;
        case 5:
            HideInfoBox(State);
            ARM_ENDS();
            break;
        case 6:
            HideInfoBox(State);
            ARM_ENDS();
            break;
        case 7:
            TInfoBoxState__ShowAtStoredPosition(State);
            break;
        case 8:
            HideInfoBox(State);
            ShowMenu(MenuState);
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072742 */
/* FRAME 2 */
void TInfobox2__InfoimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TInfoBoxState *Self)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0;; ButtonIndex++) {
        if (InfoBoxButtonTable[ButtonIndex].Visible != 0 && PointInInfoBoxButton(X, Y, ButtonIndex)) {
            DrawInfoBoxPressedButton(ButtonIndex, Self);
            TControl__Refresh(Self->Image); /* Infoimage */
            PlaySoundEffect(8);
            InfoBoxButtonTable[ButtonIndex].Pressed = 1;
        }
        if (ButtonIndex == 8)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000727b4 */
/* FRAME 2 */
void TInfobox2__InfoimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TInfoBoxState *Self)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0;; ButtonIndex++) {
        if (InfoBoxButtonTable[ButtonIndex].Visible != 0 && InfoBoxButtonTable[ButtonIndex].Pressed != 0) {
            DrawInfoBoxReleasedButton(ButtonIndex, Self);
            TControl__Refresh(Self->Image);
            PlaySoundEffect(10);
            if (PointInInfoBoxButton(X, Y, ButtonIndex))
                DispatchInfoBoxAction(ButtonIndex, Self);
            InfoBoxButtonTable[ButtonIndex].Pressed = 0;
        }
        if (ButtonIndex == 8)
            break;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0007284b */
/* IF CHAIN */
void TInfobox2__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TInfoBoxState *Self)
{
    if (MonitorFormPtr->Form.Visible != 0)
        TFernseher__FormKeyDown(Sender, Key, Shift, MonitorFormPtr);
    else if (Shift == 0 || Shift == SHIFT_KEY) {
        _AX = *Key;
        if (_AX == VK_RETURN || _AX == VK_ESCAPE)
            HideInfoBox(Self);
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            HideInfoBox(Self);
        }
    }
}
#endif
#pragma option -O
