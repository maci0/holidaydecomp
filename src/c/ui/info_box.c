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
#include "render/hd_view.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007014b */
#define SET_VALUE(String) PStrStore(String, ValueText, 255)
#define FORMAT(Function, Value) SET_VALUE((Function(T.Row.Text, Value), T.Row.Text))
#define APPEND(String) PStrCat(T.Row.Text, String)
#define APPEND_NUMBER(Value) APPEND((IntToStr(T.Row.Number, Value), T.Row.Number))
#define CAPACITY ((int32_t)PlacementRules[Info->Kind].Capacity)
#define TILE (*(TPoint *)&Info->PackedMapPoint)
#define ROW Info->TextRows[RowIndex]
#define DRAW_PART(Part, Alignment, Text)                                                                               \
    DrawBitmapText(Info->Image, 9, ROW.Part##TextLeft, Info->LayoutHeight,                                             \
                   RIGHT_FIRST(_DX, ROW.Part##TextRight, -, ROW.Part##TextLeft), 0,                                    \
                   Info->TextAlignments[RowIndex][Alignment], Text)
void DrawInfoBoxTextRow(int8_t RowIndex, TInfoBoxState *Info)
{
    uint8_t ValueText[256];
    union {
        struct {
            uint8_t Number[256], Text[256];
        } Row;
        struct {
            uint8_t Unused[252], Text[256];
            TSecondRegionChild *With;
        } Rate;
    } T;
    ValueText[0] = 0;
    switch (RowIndex) {
        case 0:
#ifdef HD
            if (Info->Building == 0) {
                SET_VALUE(BuildingLongNames[Info->Kind]);
            } else
#endif
                switch (PlacementRules[Info->Kind].ClassID) {
                    case 0:
                    case 1:
                    case 2:
                        SET_VALUE((PStrLoad(T.Row.Text, BuildingLongNames[Info->Kind]), APPEND(CODE_LITERAL(0x011E)),
                                   APPEND_NUMBER((uint32_t)Info->Building[1]), APPEND(CODE_LITERAL(0x0122)),
                                   T.Row.Text));
                        break;
                    default:
                        SET_VALUE(BuildingLongNames[Info->Kind]);
                        break;
                }
            break;
        case 1:
            if (Info->Kind == CONSTRUCTION_SITE_TILE_KIND) {
                SET_VALUE(BuildingLongNames[Info->Placement->Kind]);
            } else {
                switch (Info->BaseTerrainKind) {
                    case WATER_TERRAIN:
                        if (Info->MaxTerrainCornerHeight == 0) {
                            SET_VALUE(Info->Labels[0]);
                        } else {
                            SET_VALUE(Info->Labels[1]);
                        }
                        break;
                    case GRASS_TERRAIN:
                        SET_VALUE(Info->Labels[2]);
                        break;
                    case SAND_TERRAIN:
                        SET_VALUE(Info->Labels[3]);
                        break;
                    case GRASS_SAND_TERRAIN:
                        SET_VALUE(Info->Labels[4]);
                        break;
                    case FIRST_ROAD_TERRAIN ... FIRST_GRASS_ROAD_TERRAIN - 1:
                        SET_VALUE(Info->Labels[5]);
                        break;
                    case FIRST_GRASS_ROAD_TERRAIN ... LAST_GRASS_ROAD_TERRAIN:
                        SET_VALUE(Info->Labels[6]);
                        break;
                    case LAST_GRASS_ROAD_TERRAIN + 1 ... FIRST_RIVER_BRIDGE_TERRAIN - 1:
                        SET_VALUE(Info->Labels[7]);
                        break;
                    case FIRST_RIVER_BRIDGE_TERRAIN ... LAST_RIVER_BRIDGE_TERRAIN:
                    case FIRST_BRIDGE_SPAN_TERRAIN ... LAST_BRIDGE_SPAN_TERRAIN:
                        SET_VALUE(Info->Labels[8]);
                        break;
                    case LAST_RIVER_BRIDGE_TERRAIN + 1 ... LAST_RIVER_TERRAIN:
                        SET_VALUE(Info->Labels[9]);
                        break;
                }
            }
            break;
        case 2:
            break;
        case 3:
            SET_VALUE(TileOwnerDisplayNames[TileOwnerIdMap[TILE.X][TILE.Y]]);
            break;
        case 4:
            FORMAT(FormatScaledInteger, Info->Money);
            break;
        case 5:
            FORMAT(FormatScaledInteger, BuildingPrices[Info->Kind].MaintenanceCost);
            break;
        case 6:
            SET_VALUE((IntToStr(T.Row.Text, Info->CountOrPercent), APPEND(CODE_LITERAL(0x0125)),
                       APPEND_NUMBER(CAPACITY), T.Row.Text));
            break;
        case 7:
            SET_VALUE((IntToStr(T.Row.Text, Info->CountOrPercent * CAPACITY / 100L), APPEND(CODE_LITERAL(0x0125)),
                       APPEND_NUMBER(CAPACITY), T.Row.Text));
            break;
        case 8:
            FORMAT(FormatScaledInteger, ((TFirstRegionChild *)Info->Building)->Fee / 4);
            break;
        case 9: /* with Info.Building^ */
            T.Rate.With = (TSecondRegionChild *)Info->Building;
            SET_VALUE(
                (FormatScaledHundredths(T.Rate.Text, T.Rate.With->Price * 100 / 30 /
                                                         PlacementRules[T.Rate.With->Node.StructureKind].Capacity),
                 T.Rate.Text));
            PStrStore(InfoBoxCategoryNames[GetTileStatisticsCategory(T.Rate.With->Node.StructureKind)],
                      Info->TextPairs[9][0], 255);
            break;
        case 10:
            FORMAT(IntToStr, Info->Condition * 100 / 127);
            break;
        case 11:
            SET_VALUE((PStrLoad(T.Row.Text, CommonCaptionsPtr[19]), APPEND(CODE_LITERAL(0x0127)),
                       APPEND_NUMBER(Info->Placement->TicksRemaining), APPEND(CODE_LITERAL(0x0127)),
                       APPEND(CommonCaptionsPtr[20]), T.Row.Text));
            break;
        case 12:
            FORMAT(IntToStr, Info->MaxTerrainCornerHeight * 3);
            break;
        case 14:
            FORMAT(IntToStr, (uint32_t)Info->Region->CompositePercent);
            break;
        case 15:
            FORMAT(IntToStr, Info->Region->Boards[1].Total);
            break;
        case 16:
            FORMAT(IntToStr, Info->Region->LandTileCount);
            break;
    }
    if (ROW.LeadingTextRight != 0)
        DRAW_PART(Leading, 0, Info->TextPairs[RowIndex][0]);
    if (ROW.ValueTextRight != 0)
        DRAW_PART(Value, 2, ValueText);
    if (ROW.TrailingTextRight != 0)
        DRAW_PART(Trailing, 1, Info->TextPairs[RowIndex][1]);
    Info->LayoutHeight = ROW.HeightAdvance + Info->LayoutHeight;
    Info->LayoutWidth = MaxInt32(Info->LayoutWidth, ROW.MinimumWindowWidth);
}
#undef ROW
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007098d */
void DrawInfoBoxReleasedButton(int8_t ButtonIndex, TInfoBoxState *Info)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    TInfoBoxButton *With; /* with InfoBoxButtonTable^[ButtonIndex] */
    With = &InfoBoxButtonTable[ButtonIndex];
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Info->Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[With->ReleasedBitmapIndex]));
    BitBlt(DestinationDC, With->Left, With->Top, With->Width, With->Height, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Info->Image, 9, With->Left, With->Top + 2, With->Width, 0, 1, With->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070a44 */
void DrawInfoBoxPressedButton(int8_t ButtonIndex, TInfoBoxState *Info)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    TInfoBoxButton *With; /* with InfoBoxButtonTable^[ButtonIndex] */
    With = &InfoBoxButtonTable[ButtonIndex];
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Info->Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[With->PressedBitmapIndex]));
    BitBlt(DestinationDC, With->Left, With->Top, With->Width, With->Height, SourceDC, 0, 0, SRCCOPY);
    DrawBitmapText(Info->Image, 9, With->Left + 1, With->Top + 3, With->Width, 0, 1, With->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070afe */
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
void DrawInfoGroupHeader(int8_t Group, TInfoBoxState *Info)
{
    TInfoGroupLayout *WithLayout;
    const uint8_t *WithBuilding; /* with Info.Building^, with GroupLayouts^[Group] */
    if (Group == 2) {
        WithLayout = &InfoBoxGroupLayouts[Group];
        WithBuilding = Info->Building;
        DrawBitmapText(Info->Image, 9, WithLayout->HeaderLeft, Info->LayoutHeight, WithLayout->HeaderWidth, 0, 0,
                       InfoBoxCategoryNames[GetTileStatisticsCategory(*WithBuilding)]);
    } else {
        WithLayout = &InfoBoxGroupLayouts[Group];
        DrawBitmapText(Info->Image, 9, WithLayout->HeaderLeft, Info->LayoutHeight, WithLayout->HeaderWidth, 0, 0,
                       WithLayout->Text);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070c00 */
/* Value, a space and the caption for money per period, evaluated between the arguments */
#define DRAW_FOOTER(Temp, Function, Value)                                                                             \
    DrawBitmapText(                                                                                                    \
        Info->Image, 9, Layout->FooterLeft, Info->LayoutHeight, Layout->FooterWidth, 0, 1,                             \
        (Function(Temp, Value), PStrCat(Temp, CODE_LITERAL(0x0BFE)), PStrCat(Temp, CommonCaptionsPtr[5]), Temp))
void DrawInfoGroupFooter(int8_t Group, TInfoBoxState *Info)
{
    TInfoGroupLayout *Layout; /* with GroupLayouts^[Group] */
    Layout = &InfoBoxGroupLayouts[Group];
    switch (Group) {
        case 1: {
            uint8_t Text[256];
            DRAW_FOOTER(Text, FormatScaledInteger, ((TFirstRegionChild *)Info->Building)->Fee / 4);
        } break;
        case 2: {
            struct {
                uint8_t Text[256];
                const TSecondRegionChild *With; /* with Info.Building^ */
            } Shared;                           /* its place in the frame is that of the other Text */
            Shared.With = (TSecondRegionChild *)Info->Building;
            DRAW_FOOTER(Shared.Text, FormatScaledHundredths,
                        Shared.With->Price * 100 / 30 / PlacementRules[Shared.With->Node.StructureKind].Capacity);
        } break;
    }
}
#undef DRAW_FOOTER
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070d3a */
void DrawInfoGroup(int8_t Group, TInfoBoxState *Info)
{
    int8_t ButtonIndex;
    const TInfoGroupLayout *With;
    for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
        if (InfoBoxGroupButtonMasks[Group][ButtonIndex] != 0)
            PlaceInfoBoxButton(ButtonIndex, Info);
    }
    With = &InfoBoxGroupLayouts[Group];
    if (With->HasHeader != 0)
        DrawInfoGroupHeader(Group, Info);
    if (With->HasFooter != 0)
        DrawInfoGroupFooter(Group, Info);
    Info->LayoutHeight = Info->LayoutHeight + With->HeightAdvance;
    Info->LayoutWidth = MaxInt32(Info->LayoutWidth, With->MinimumWindowWidth);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00070e13 */
#define READ_VALUE(Variable)                                                                                           \
    Variable = ReadInteger(DataFile);                                                                                  \
    ReadEnd(DataFile)
#define READ_TWO_LINES_OR_HALT() /* a heading and the line after it */                                                 \
    if (Eof(DataFile) == 0) {                                                                                          \
        READ_LINE(DataFile, Line);                                                                                     \
        READ_LINE(DataFile, Line);                                                                                     \
    } else                                                                                                             \
        Halt(0)
#define LINE_START(Temp, Length) (SysCopy(Temp, Line, 1, Length), Temp)
void LoadInfoBoxData(TInfoBoxState *Info)
{
    int8_t RowIndex, ModeIndex, Column, Pair, AlignmentColumn, LabelIndex, LayoutIndex, ButtonIndex, NameIndex;
    TText DataFile;
    uint8_t Line[256];
    uint16_t UnusedWord;
    int FlagValue;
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
    uint8_t SecondTemp[256];
    (void)UnusedWord;
    AssignText(DataFile,
               (PStrLoad(S.Temp, GameDataDirectory), PStrCat(S.Temp, CODE_LITERAL(0xDEF)), S.Temp)); /* Infobox.dat */
    ResetText(DataFile);
    ReadLnEnd(DataFile);
    for (ModeIndex = 0; ModeIndex <= 14; ModeIndex++) {
        for (RowIndex = 0; RowIndex <= 16; RowIndex++) {
            READ_VALUE(FlagValue);
            if (FlagValue == 0)
                Info->RowVisibilityMasks[ModeIndex][RowIndex] = 0;
            else
                Info->RowVisibilityMasks[ModeIndex][RowIndex] = 1;
        }
        ReadLnEnd(DataFile);
    }
    READ_TWO_LINES_OR_HALT();
    for (RowIndex = 0; RowIndex <= 16; RowIndex++) {
        READ_LINE_OR_HALT(DataFile, Line);
        for (Column = 0; Column <= 8; Column++) {
            ((int (*)[9])Info->TextRows)[RowIndex][Column] = StrToInt(LINE_START(S.Temp, 5));
            SysDelete(Line, 1, 5);
        }
    }
    READ_TWO_LINES_OR_HALT();
    READ_LINE_OR_HALT(DataFile, Line);
    *Info->WidthRef = StrToInt(LINE_START(S.Temp, 5));
    READ_TWO_LINES_OR_HALT();
    READ_LINE_OR_HALT(DataFile, Line);
    *Info->HeightRef = StrToInt(LINE_START(S.Temp, 5));
    READ_TWO_LINES_OR_HALT();
    for (RowIndex = 0; RowIndex <= 16; RowIndex++) {
        READ_LINE_OR_HALT(DataFile, Line);
        for (AlignmentColumn = 0; AlignmentColumn <= 2; AlignmentColumn++) {
            if (PStrDiffer(LINE_START(S.Temp, 5), CODE_LITERAL(0xDFB)) == 0) /* cente */
                ((int (*)[3])Info->TextAlignments)[RowIndex][AlignmentColumn] = 1;
            else if (PStrDiffer(LINE_START(SecondTemp, 5), CODE_LITERAL(0xE01)) == 0) /*  left */
                ((int (*)[3])Info->TextAlignments)[RowIndex][AlignmentColumn] = 0;
            else /* right */
                ((int (*)[3])Info->TextAlignments)[RowIndex][AlignmentColumn] = 2;
            SysDelete(Line, 1, 6);
        }
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (LayoutIndex = 0; LayoutIndex <= 7; LayoutIndex++) {
        S.W.With.Group = &InfoBoxGroupLayouts[LayoutIndex];
        READ_VALUE(S.W.With.Group->MinimumWindowWidth);
        READ_VALUE(S.W.With.Group->HeightAdvance);
        READ_VALUE(FlagValue);
        if (FlagValue == 0)
            S.W.With.Group->HasHeader = 0;
        else
            S.W.With.Group->HasHeader = 1;
        READ_VALUE(S.W.With.Group->HeaderLeft);
        READ_VALUE(S.W.With.Group->HeaderWidth);
        READ_VALUE(FlagValue);
        if (FlagValue == 0)
            S.W.With.Group->HasFooter = 0;
        else
            S.W.With.Group->HasFooter = 1;
        READ_VALUE(S.W.With.Group->FooterLeft);
        READ_VALUE(S.W.With.Group->FooterWidth);
        ReadLnEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
        S.W.With.Button = &InfoBoxButtonTable[ButtonIndex];
        READ_VALUE(S.W.With.Button->Left);
        READ_VALUE(S.W.With.Button->Width);
        READ_VALUE(S.W.With.Button->Height);
        ReadLnEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (LayoutIndex = 0; LayoutIndex <= 7; LayoutIndex++) {
        for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
            READ_VALUE(FlagValue);
            if (FlagValue == 0)
                InfoBoxGroupButtonMasks[LayoutIndex][ButtonIndex] = 0;
            else
                InfoBoxGroupButtonMasks[LayoutIndex][ButtonIndex] = 1;
        }
        ReadLnEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (ModeIndex = 0; ModeIndex <= 14; ModeIndex++) {
        for (LayoutIndex = 0; LayoutIndex <= 7; LayoutIndex++) {
            READ_VALUE(FlagValue);
            if (FlagValue == 0)
                InfoBoxModeGroups[ModeIndex][LayoutIndex] = 0;
            else
                InfoBoxModeGroups[ModeIndex][LayoutIndex] = 1;
        }
        ReadLnEnd(DataFile);
    }
    CloseText(DataFile);
    AssignText(DataFile,
               (PStrLoad(S.Temp, TextDirectory), PStrCat(S.Temp, CODE_LITERAL(0xE07)), S.Temp)); /* Infobox.txt */
    ResetText(DataFile);
    READ_LINE_OR_HALT(DataFile, Line);
    for (RowIndex = 0; RowIndex <= 16; RowIndex++) {
        for (Pair = 0; Pair <= 1; Pair++) {
            READ_LINE_OR_HALT(DataFile, Line);
            PStrStore(Line, Info->TextPairs[RowIndex][Pair], 255);
        }
    }
    READ_LINE_OR_HALT(DataFile, Line);
    for (LabelIndex = 0; LabelIndex <= 9; LabelIndex++) {
        READ_LINE_OR_HALT(DataFile, Line);
        PStrStore(Line, Info->Labels[LabelIndex], 255);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (LayoutIndex = 0; LayoutIndex <= 7; LayoutIndex++) {
        S.W.With.Group = &InfoBoxGroupLayouts[LayoutIndex];
        ReadString(DataFile, S.W.With.Group->Text, 50);
        ReadEnd(DataFile);
        ReadLnEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
        S.W.With.Button = &InfoBoxButtonTable[ButtonIndex];
        ReadString(DataFile, S.W.With.Button->Text, 30);
        ReadEnd(DataFile);
        ReadLnEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (NameIndex = 0; NameIndex <= 9; NameIndex++) {
        ReadLnEnd((ReadString(DataFile, InfoBoxCategoryNames[NameIndex], 25), DataFile));
    }
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000717f3 */
void InitializeInfoBoxEntryBitmaps(void *UnusedWindow)
{
    TInfoBoxButton *With; /* with InfoBoxButtonTable^[n] */
    With = InfoBoxButtonTable + 0;
    With->ReleasedBitmapIndex = 0;
    With->PressedBitmapIndex = 1;
    With = InfoBoxButtonTable + 1;
    With->ReleasedBitmapIndex = 2;
    With->PressedBitmapIndex = 3;
    With = InfoBoxButtonTable + 2;
    With->ReleasedBitmapIndex = 4;
    With->PressedBitmapIndex = 5;
    With = InfoBoxButtonTable + 3;
    With->ReleasedBitmapIndex = 0;
    With->PressedBitmapIndex = 1;
    With = InfoBoxButtonTable + 4;
    With->ReleasedBitmapIndex = 0;
    With->PressedBitmapIndex = 1;
    With = InfoBoxButtonTable + 5;
    With->ReleasedBitmapIndex = 6;
    With->PressedBitmapIndex = 7;
    With = InfoBoxButtonTable + 6;
    With->ReleasedBitmapIndex = 6;
    With->PressedBitmapIndex = 7;
    With = InfoBoxButtonTable + 7;
    With->ReleasedBitmapIndex = 6;
    With->PressedBitmapIndex = 7;
    With = InfoBoxButtonTable + 8;
    With->ReleasedBitmapIndex = 6;
    With->PressedBitmapIndex = 7;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071899 */
void UpdateInfoBoxDescriptor(TInfoBoxState *Info)
{
    if (IsValidPackedMapPoint(Info->PackedMapPoint) != 0) {
        if (Info->UseStoredScreenPosition != 0 && GetRegionIdAtCell(TILE.X, TILE.Y) != 0) {
            Info->Region = FindRegionById(GetRegionIdAtCell(TILE.X, TILE.Y));
            Info->DisplayMode = 14;
        } else {
            Info->Kind = StructureTileKindMap[TILE.X][TILE.Y];
            Info->BaseTerrainKind = TerrainBaseKindMap[TILE.X][TILE.Y];
            Info->MaxTerrainCornerHeight = GetMaxCellHeight(TILE.X, TILE.Y);
            if (IN_SET(TerrainDisplayStructureKinds, Info->Kind)) {
                if (IN_RANGE(Info->BaseTerrainKind, 10, 58) || IN_RANGE(Info->BaseTerrainKind, 95, 100))
                    Info->DisplayMode = 11; /* a road, a river or a bridge */
                else
                    Info->DisplayMode = 12;
            } else {
                Info->DisplayMode = InfoBoxModesByClass[BuildingAttributeRows[Info->Kind][5]]; /* ClassID */
                if (Info->Kind != 31) {                                                        /* a construction site */
#ifdef HD
                    Info->Building = (uint8_t *)FindClassifiedNodeAtPoint(TILE.Y, TILE.X);
                    if (Info->Building == 0) {
                        Info->DisplayMode = UNTRACKED_BUILDING_MODE;
                        return;
                    }
#endif
                    QueryClassifiedNodeValues(TILE.Y, TILE.X, &Info->Condition, &Info->Money, &Info->UnitValue,
                                              &Info->CountOrPercent, &Info->DistanceLookupValue,
                                              &Info->ValueRatioScore);
#ifndef HD
                    Info->Building = (uint8_t *)FindClassifiedNodeAtPoint(TILE.Y, TILE.X);
#endif
                } else
                    Info->Placement = FindPlacementContainingPoint(TILE.Y, TILE.X);
            }
        }
    } else {
        Info->DisplayMode = 12;
        Info->BaseTerrainKind = 2; /* water */
        Info->MaxTerrainCornerHeight = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071a75 */
void DrawVisibleInfoBoxSections(TInfoBoxState *Info)
{
    int8_t RowIndex, GroupIndex, ButtonIndex;
    for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
        InfoBoxButtonTable[ButtonIndex].Visible = 0;
    }
#ifdef HD
    if (Info->DisplayMode == UNTRACKED_BUILDING_MODE) {
        DrawInfoBoxTextRow(0, Info);
        if (InfoBoxLatched != 0)
            DrawInfoGroup(7, Info);
        return;
    }
#endif
    for (RowIndex = 0; RowIndex <= 16; RowIndex++) {
        if (Info->RowVisibilityMasks[Info->DisplayMode][RowIndex] != 0)
            DrawInfoBoxTextRow(RowIndex, Info);
    }
    if (InfoBoxLatched != 0) {
        if (IsValidPackedMapPoint(Info->PackedMapPoint)) {
            if (TileOwnerIdMap[LOW_INT(Info->PackedMapPoint)][HIGH_INT(Info->PackedMapPoint)] <= 1 &&
                TerrainBaseKindMap[LOW_INT(Info->PackedMapPoint)][HIGH_INT(Info->PackedMapPoint)] != WATER_TERRAIN) {
                for (GroupIndex = 0; GroupIndex <= 7; GroupIndex++) {
                    if (InfoBoxModeGroups[Info->DisplayMode][GroupIndex] != 0)
                        DrawInfoGroup(GroupIndex, Info);
                }
            } else
                DrawInfoGroup(7, Info);
        } else
            DrawInfoGroup(7, Info);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071b92 */
void RedrawInfoBox(TInfoBoxState *Info)
{
    uint16_t DestinationDC;
    uint16_t SourceDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[8])); /* Bitmaps[background] */
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Info->Image));
    BitBlt(DestinationDC, 0, 0, *Info->WidthRef, *Info->HeightRef, SourceDC, 0, 0, SRCCOPY);
    UpdateInfoBoxDescriptor(Info);
    _AX = 0;
    Info->LayoutWidth = _AX;
    Info->LayoutHeight = 3; /* LayoutWidth, LayoutHeight */
    DrawVisibleInfoBoxSections(Info);
    Info->LayoutHeight += 2;
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(Info->Image));
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(Info->Bitmaps[8]));
    BitBlt(DestinationDC, Info->LayoutWidth - 3, 0, 4, Info->LayoutHeight, SourceDC, 283, 0, SRCCOPY);
    BitBlt(DestinationDC, 0, Info->LayoutHeight - 3, Info->LayoutWidth - 1, 4, SourceDC, 0, 203, SRCCOPY);
    TControl__Refresh(Info->Image);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00071ccf */
#define CURSOR_CLEARANCE 20
#define CURSOR_GAP 10
void PositionAndShowInfoBox(int AnchorX, int AnchorY, int32_t MapPoint, TInfoBoxState *Info)
{
    Info->InfoBoxActive = 1;
    Info->PackedMapPoint = MapPoint;
    TControl__SetHeight(0, Info);
    TControl__SetTop(0, Info->Image);
    TControl__SetLeft(0, Info->Image);
    TControl__SetWidth(*Info->WidthRef, Info->Image);
    TControl__SetHeight(*Info->HeightRef, Info->Image);
#ifdef HD
    if (UIScale > 1)
        TPicture__SetGraphic(0, ((TImageFields *)Info->Image)->Picture);
    PrepareScaledBitmap(Info->Image);
#endif
    RedrawInfoBox(Info);
    TControl__SetWidth(Info->LayoutWidth, Info);
    TControl__SetWidth(Info->LayoutWidth, Info->Image);
    TControl__SetHeight(Info->LayoutHeight, Info->Image);
#ifdef HD
    PrepareScaledBitmap(Info->Image);
    ScaleImage(Info->Image);
    TControl__SetWidth(((TControlFields *)Info->Image)->Width, Info);
#endif
    if (Info->UseStoredScreenPosition != 0) {
        TControl__SetLeft(AnchorX, Info);
        TControl__SetTop(AnchorY, Info);
    } else {
        if (AnchorX + CURSOR_CLEARANCE + UI_PIXELS(Info->LayoutWidth) < TControl__GetClientWidth(MainScreenFormPtr))
            TControl__SetLeft(AnchorX + CURSOR_GAP + MainScreenFormPtr->Form.Left, Info);
        else
            TControl__SetLeft(AnchorX - CURSOR_GAP - UI_PIXELS(Info->LayoutWidth) + MainScreenFormPtr->Form.Left, Info);
        if (AnchorY + CURSOR_CLEARANCE + UI_PIXELS(Info->LayoutHeight) < TControl__GetClientHeight(MainScreenFormPtr))
            TControl__SetTop(AnchorY + CURSOR_GAP + MainScreenFormPtr->Form.Top, Info);
        else
            TControl__SetTop(AnchorY - CURSOR_GAP - UI_PIXELS(Info->LayoutHeight) + MainScreenFormPtr->Form.Top, Info);
    }
    TControl__BringToFront(Info);
    TControl__SetHeight(UI_PIXELS(Info->LayoutHeight), Info);
}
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
    Info->RowVisibilityMasks = GetMem(0xFF);
    Info->TextRows = GetMem(0x132);
    Info->WidthRef = GetMem(2);
    Info->HeightRef = GetMem(2);
    Info->TextPairs = GetMem(0x2200);
    Info->TextAlignments = GetMem(0x66);
    Info->Labels = GetMem(0xA00);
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
#define FREE_INFO_FIELD(Field, Size) FreeMem(Window->Field, Size)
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
    FreeMem(InfoBoxGroupLayouts, 0x208);
    FreeMem(InfoBoxButtonTable, 0x183);
    FreeMem(InfoBoxGroupButtonMasks, 0x48);
    FreeMem(InfoBoxModeGroupMasks, 0x78);
    FreeMem(InfoBoxCategoryNames, 0x11E);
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
uint8_t NEAR PointInInfoBoxButton(int X, int Y, int8_t ButtonIndex)
{
    const TInfoBoxButton *B;
    B = &InfoBoxButtonTable[ButtonIndex];
    if (!(!(B->Left <= X)) && !(!(B->Top <= Y)) && !(!(B->Left + B->Width >= X)) && !(!(B->Top + B->Height >= Y)))
        return 1;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000724d6 */
#define FEE_BUILDING ((TFirstRegionChild *)State->Building)
#define WITH_PRICE ((TSecondRegionChild *)With)
#define EARNS_FEE() (ClassCategories[PlacementRules[State->Building[0]].ClassID + 1] == 0)
#define PRICES_BY_KIND BuildingPrices[State->Kind]
#define PUT_UP_FOR_AUCTION(Amount) ArmTimedEvent(BUILDING_AUCTION_EVENT, 1, 0, Amount, 0, With->Node.Y, With->Node.X)
void DispatchInfoBoxAction(int8_t Action, TInfoBoxState *State)
{
    uint8_t Unused[8];
    TFirstRegionChild *With;
    (void)Unused;
    switch (Action) {
        case 0:
            RepairBuilding(State->Building, PLAYER);
            RedrawInfoBox(State);
            break;
        case 1:
            if (EARNS_FEE()) {
                With = FEE_BUILDING;
                With->Fee = StepFeeDown(With->Fee);
            } else {
                With = FEE_BUILDING;
                WITH_PRICE->Price = StepPriceDown(WITH_PRICE->Price);
            }
            RedrawInfoBox(State);
            break;
        case 2:
            if (EARNS_FEE()) {
                With = FEE_BUILDING;
                With->Fee = StepFeeUp(With->Fee);
            } else {
                With = FEE_BUILDING;
                WITH_PRICE->Price = StepPriceUp(WITH_PRICE->Price, WITH_PRICE->Node.StructureKind);
            }
            RedrawInfoBox(State);
            break;
        case 4:
            With = FEE_BUILDING;
            if (TimedEventTable[BUILDING_AUCTION_EVENT].ElapsedTicks == 0) {
                if (PRICES_BY_KIND.BasePrice <= 10) {
                    PUT_UP_FOR_AUCTION(PRICES_BY_KIND.RevenueRate * 2);
                } else
                    PUT_UP_FOR_AUCTION(PRICES_BY_KIND.BasePrice / 4);
                RedrawInfoBox(State);
            }
            break;
        case 3:
            PayForConstructionSpeedup(State->Placement, PLAYER);
            RedrawInfoBox(State);
            break;
        case 5:
            HideInfoBox(State);
            break;
        case 6:
            HideInfoBox(State);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072742 */
void TInfobox2__InfoimageMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TInfoBoxState *Self)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
        if (InfoBoxButtonTable[ButtonIndex].Visible != 0 && PointInInfoBoxButton(X, Y, ButtonIndex)) {
            DrawInfoBoxPressedButton(ButtonIndex, Self);
            TControl__Refresh(Self->Image); /* Infoimage */
            PlaySoundEffect(8);
            InfoBoxButtonTable[ButtonIndex].Pressed = 1;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000727b4 */
void TInfobox2__InfoimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TInfoBoxState *Self)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0; ButtonIndex <= 8; ButtonIndex++) {
        if (InfoBoxButtonTable[ButtonIndex].Visible != 0 && InfoBoxButtonTable[ButtonIndex].Pressed != 0) {
            DrawInfoBoxReleasedButton(ButtonIndex, Self);
            TControl__Refresh(Self->Image);
            PlaySoundEffect(10);
            if (PointInInfoBoxButton(X, Y, ButtonIndex))
                DispatchInfoBoxAction(ButtonIndex, Self);
            InfoBoxButtonTable[ButtonIndex].Pressed = 0;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007284b */
/* IF CHAIN */
void TInfobox2__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TInfoBoxState *Self)
{
    if (MonitorFormPtr->Form.Visible != 0)
        TFernseher__FormKeyDown(Sender, Key, Shift, MonitorFormPtr);
    else if (Shift == 0 || Shift == SHIFT_KEY) {
        switch (*Key) {
            case VK_RETURN:
            case VK_ESCAPE:
                HideInfoBox(Self);
                break;
        }
    } else if (Shift == ALT_KEY) {
        if (*Key == VK_F4) {
            *Key = 255;
            HideInfoBox(Self);
        }
    }
}
#endif
