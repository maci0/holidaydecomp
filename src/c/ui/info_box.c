/* INFOBOXU.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "ui/info_box.h"
#include "ui/game_over.h"
#include "ui/main_window.h"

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
