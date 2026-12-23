/* DATEN.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "game/animation.h"
#include "ui/build_menu.h"
#include "render/map_render.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "ui/overview_map.h"
#include "ui/info_box.h"
#include "ui/game_over.h"
#include "render/bitmap_controls.h"
#include "game/game_data.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00020765 */
void FreeEconomyModelBuffers(void)
{
    FreeMem(StatisticsMatrix, 0xC8);
    FreeMem(AdvertisingCaptionsPtr, 0xA8);
    FreeMem(RenovationCaptionsPtr, 0x7E);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00020f96 */
void ResetSessionFlags(void)
{
    RenovationPeriods[0] = 0;
    PlayerRatingPenaltyFlag = 0;
    MapOrientationSetFlag = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000211cd */
void PlaceTouristTile(uint16_t TileY, uint16_t TileX, uint8_t UnusedOwner)
{
    StructureTileKindMap[TileX][TileY] = TOURIST_TILE_KIND;
    _CL = Random(TileRenderDefinitionsPtr[TOURIST_TILE_KIND].VariantCount);
    TileVisualVariantMap[TileX][TileY] = _CL;
    RedrawMapRect(TileX, TileY, 1, 1);
    RefreshOverviewChangedArea(TileX, TileY, 1, 1, OverviewMapFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021432 */
void TButtonCallbacks__Draw(TObject C, TBitmapButton *Self)
{
    TBitmapButton__Draw((void *)C, Self);
    if (Self->Pressed != 0)
        DrawBitmapText(C, Self->FontIndex, Self->Control.Left + 1,
                       (Self->Control.Height - 14) / 2 + Self->Control.Top + 1, Self->Control.Width, 0, 1, Self->Text);
    else
        DrawBitmapText(C, Self->FontIndex, Self->Control.Left, (Self->Control.Height - 14) / 2 + Self->Control.Top,
                       Self->Control.Width, 0, 1, Self->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000214c1 */
uint8_t TButtonCallbacks__HandleMouseDown(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    uint8_t Result;
    if (TBitmapControl__HandleMouseDown(PointerX, PointerY, C, Self)) {
        PlaySoundEffect(8);
        Result = 1;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000214f7 */
uint8_t TButtonCallbacks__HandleMouseUp(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    uint8_t Result;
    if (TBitmapControl__HandleMouseUp(PointerX, PointerY, C, Self)) {
        PlaySoundEffect(10);
        Result = 1;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002152d */
void TLabelCallbacks__Draw(TObject C, TTextLabel *Self)
{
    TTextLabel__Draw(C, Self);
    DrawBitmapText(C, Self->FontIndex, Self->Control.Left, Self->Control.Top + 2, Self->Control.Width, 0,
                   Self->TextAlignment, Self->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021572 */
void TToggleCallbacks__Draw(TObject C, TBitmapToggle *Self)
{
    TBitmapToggle__Draw((void *)C, Self);
    DrawBitmapText(C, Self->Label.FontIndex, Self->Label.Control.Left + Self->Label.Control.Height + 16,
                   (Self->Label.Control.Height - 12) / 2 + Self->Label.Control.Top,
                   Self->Label.Control.Width - Self->Label.Control.Height - 3, 0, Self->Label.TextAlignment,
                   Self->Label.Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000215d2 */
void TToggleCallbacks__OnStateChange(TBitmapToggle *Self)
{
    TBitmapToggle__OnStateChange(Self);
    PlaySoundEffect(9);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000215ea */
void TExtendedToggleCallbacks__Draw(TObject C, TExtendedBitmapToggle *Self)
{
    TBitmapToggle__Draw((void *)C, &Self->Toggle); /* inherited: TExtendedBitmapToggle keeps TBitmapToggle.Draw */
    if (Self->Toggle.Selected != 0)
        DrawBitmapText(C, Self->SelectedFontIndex,
                       Self->Toggle.Label.Control.Left + Self->Toggle.Label.Control.Height + 16,
                       (Self->Toggle.Label.Control.Height - 12) / 2 + Self->Toggle.Label.Control.Top,
                       Self->Toggle.Label.Control.Width - Self->Toggle.Label.Control.Height - 3, 0,
                       Self->Toggle.Label.TextAlignment, Self->Toggle.Label.Text);
    else
        DrawBitmapText(C, Self->Toggle.Label.FontIndex,
                       Self->Toggle.Label.Control.Left + Self->Toggle.Label.Control.Height + 16,
                       (Self->Toggle.Label.Control.Height - 12) / 2 + Self->Toggle.Label.Control.Top,
                       Self->Toggle.Label.Control.Width - Self->Toggle.Label.Control.Height - 3, 0,
                       Self->Toggle.Label.TextAlignment, Self->Toggle.Label.Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002169d */
void TExtendedToggleCallbacks__OnStateChange(TExtendedBitmapToggle *Self)
{
    TBitmapToggle__OnStateChange(&Self->Toggle); /* inherited: TExtendedBitmapToggle does not override it */
    PlaySoundEffect(9);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000216b5 */
void TAlternateToggleCallbacks__Draw(TObject C, TBitmapToggle *Self)
{
    TBitmapToggle__Draw((void *)C, Self);
    DrawBitmapText(C, Self->Label.FontIndex, Self->Label.Control.Left + Self->Label.Control.Height + 16,
                   (Self->Label.Control.Height - 12) / 2 + Self->Label.Control.Top,
                   Self->Label.Control.Width - Self->Label.Control.Height - 3, 0, Self->Label.TextAlignment,
                   Self->Label.Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021715 */
void TAlternateToggleCallbacks__OnStateChange(TBitmapToggle *Self)
{
    TBitmapToggle__OnStateChange(Self);
    PlaySoundEffect(9);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002172f */
/* FRAME 256 */
void TTextInputCallbacks__Draw(TObject C, TTextInput *Self)
{
    uint8_t DisplayText[256];
    TTextInput__Draw(C, Self);
    if (Self->Focused != 0) {
        PStrStore(Self->Text, DisplayText, 0xFF);                             /* DisplayText := Text */
        SysInsert(CODE_LITERAL(0x172D), DisplayText, 0xFF, Self->Cursor + 1); /* '|' at Cursor + 1 */
        DrawBitmapText(C, Self->ActiveFontIndex, Self->Control.Left,
                       (Self->Control.Height - 12) / 2 + Self->Control.Top, Self->Control.Width, 0, 1, DisplayText);
    } else
        DrawBitmapText(C, Self->InactiveFontIndex, Self->Control.Left,
                       (Self->Control.Height - 12) / 2 + Self->Control.Top, Self->Control.Width, 0, 1, Self->Text);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000217f0 */
void TSliderCallbacks__OnArrowPress(TBitmapSlider *Self)
{
    TBitmapSlider__OnArrowPress(Self);
    PlaySoundEffect(8);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021808 */
void TSliderCallbacks__OnRelease(TBitmapSlider *Self)
{
    TBitmapSlider__OnRelease(Self);
    PlaySoundEffect(10);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021820 */
void TSliderCallbacks__OnPageStep(TBitmapSlider *Self)
{
    TBitmapSlider__OnPageStep(Self);
    PlaySoundEffect(9);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021919 */
void TListCallbacks__OnSelectionChange(TBitmapList *Self)
{
    TBitmapList__OnSelectionChange(Self);
    PlaySoundEffect(9);
}
#endif

#ifdef SPLICE
#pragma option -O- /* -O cross-jumps the arm tails */
/* ADDRESS: MAIN 0x00021c86 */
/* FRAME 4 */
int32_t StepPriceDown(int32_t Price)
{
    int32_t Result;
    if (Price > 163840L)
        Result = Price - 40960L;
    else if (Price > 40960L)
        Result = Price - 10240;
    else if (Price > 10240)
        Result = Price - 2560;
    else if (Price > 2560)
        Result = Price - 640;
    else if (Price > 640)
        Result = Price - 160;
    else
        Result = MaxInt32(0, Price - 40);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021d62 */
/* FRAME 4 */
int32_t StepFeeUp(int32_t Fee)
{
    int32_t Result;
    if (Fee < 80)
        Result = Fee + 4;
    else if (Fee < 200)
        Result = Fee + 8;
    else if (Fee < 400)
        Result = Fee + 20;
    else if (Fee <= 1560)
        Result = Fee + 40;
    else
        Result = 1600;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021e05 */
/* FRAME 4 */
int32_t StepFeeDown(int32_t Fee)
{
    int32_t Result;
    if (Fee > 400)
        Result = Fee - 40;
    else if (Fee > 200)
        Result = Fee - 20;
    else if (Fee > 80)
        Result = Fee - 8;
    else if (Fee >= 4)
        Result = Fee - 4;
    else
        Result = 0;
    return Result;
}
#pragma option -O
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021ea5 */
/* FRAME 2 */
uint8_t NEAR AreMapTileLayersClear(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if (IsValidMapPoint(TileX, TileY)) {
        if (PrimaryActorTileStateMap[TileX][TileY] != 255 || SecondaryActorTileStateMap[TileX][TileY] != 255)
            _AL = 0;
        else
            _AL = 1;
        Result = _AL;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021efa */
/* FRAME 2 */
uint8_t NEAR IsClearRegionRoadTile(uint16_t RegionId, uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if (GetRegionRoadOrBridgeFlag(RegionId, TileX, TileY) == 0)
        goto f;
    if (AreMapTileLayersClear(TileX, TileY))
        goto t;
f:
    _AL = 0;
    goto e;
t:
    _AL = 1;
e:
    Result = _AL;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021f2d */
/* FRAME 2 */
uint8_t NEAR IsClearFlatWaterTile(uint16_t TileX, uint16_t TileY)
{
    uint8_t Result;
    if (IsValidMapPoint(TileX, TileY)) {
        if (TerrainBaseKindMap[TileX][TileY] != 2)
            goto f;
        if (TerrainSlopeKindMap[TileX][TileY] != 16)
            goto f;
        if (AreMapTileLayersClear(TileX, TileY))
            goto t;
    f:
        _AL = 0;
        goto e;
    t:
        _AL = 1;
    e:
        Result = _AL;
    } else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021f8f */
#define CHECK_RING_TILE(IsClear)                                                                                       \
    if (IsClear) {                                                                                                     \
        Found = 1;                                                                                                     \
        Result = Radius;                                                                                               \
    }
/* FRAME 12 */
uint16_t FindClearRegionRoadTileDistance(int MaxRadius, int MinX, int MinY, int MaxX, int MaxY, uint16_t *FoundX,
                                         uint16_t *FoundY)
{ /* the nearest matching tile on rings around the rectangle */
    uint16_t Result;
    int RegionId, TileX, TileY, Radius;
    uint8_t Found;
    RegionId = GetRegionIdAtCell(MinX, MinY);
    Found = 0;
    Radius = 1;
    for (;;) {
        if (Found != 0 || Radius > MaxRadius)
            break;
        TileX = MinX - Radius;
        for (;;) { /* the ring's top and bottom rows */
            if (Found != 0 || MaxX + Radius < TileX)
                break;
            if (Found == 0) {
                TileY = MinY - Radius;
                CHECK_RING_TILE(IsClearRegionRoadTile(RegionId, TileX, TileY))
            }
            if (Found == 0) {
                TileY = MaxY + Radius;
                CHECK_RING_TILE(IsClearRegionRoadTile(RegionId, TileX, TileY))
            }
            if (Found == 0)
                TileX++;
        }
        if (Found == 0)
            TileY = MinY - Radius + 1;
        for (;;) { /* its left and right columns */
            if (Found != 0 || MaxY + Radius - 1 < TileY)
                break;
            if (Found == 0) {
                TileX = MinX - Radius;
                CHECK_RING_TILE(IsClearRegionRoadTile(RegionId, TileX, TileY))
            }
            if (Found == 0) {
                TileX = MaxX + Radius;
                CHECK_RING_TILE(IsClearRegionRoadTile(RegionId, TileX, TileY))
            }
            if (Found == 0)
                TileY++;
        }
        Radius++;
    }
    if (Found == 0)
        Result = 0xFFFF;
    else {
        *FoundX = TileX;
        *FoundY = TileY;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000220e0 */
/* FRAME 12 */
uint16_t FindClearFlatWaterTileDistance(int MaxRadius, int MinX, int MinY, int MaxX, int MaxY, uint16_t *FoundX,
                                        uint16_t *FoundY)
{ /* as FindClearRegionRoadTileDistance; RegionId is not read */
    uint16_t Result;
    int RegionId, TileX, TileY, Radius;
    uint8_t Found;
    RegionId = GetRegionIdAtCell(MinX, MinY);
    (void)RegionId;
    Found = 0;
    Radius = 1;
    for (;;) {
        if (Found != 0 || Radius > MaxRadius)
            break;
        TileX = MinX - Radius;
        for (;;) { /* the ring's top and bottom rows */
            if (Found != 0 || MaxX + Radius < TileX)
                break;
            if (Found == 0) {
                TileY = MinY - Radius;
                CHECK_RING_TILE(IsClearFlatWaterTile(TileX, TileY))
            }
            if (Found == 0) {
                TileY = MaxY + Radius;
                CHECK_RING_TILE(IsClearFlatWaterTile(TileX, TileY))
            }
            if (Found == 0)
                TileX++;
        }
        if (Found == 0)
            TileY = MinY - Radius + 1;
        for (;;) { /* its left and right columns */
            if (Found != 0 || MaxY + Radius - 1 < TileY)
                break;
            if (Found == 0) {
                TileX = MinX - Radius;
                CHECK_RING_TILE(IsClearFlatWaterTile(TileX, TileY))
            }
            if (Found == 0) {
                TileX = MaxX + Radius;
                CHECK_RING_TILE(IsClearFlatWaterTile(TileX, TileY))
            }
            if (Found == 0)
                TileY++;
        }
        Radius++;
    }
    if (Found == 0)
        Result = 0xFFFF;
    else {
        *FoundX = TileX;
        *FoundY = TileY;
    }
    return Result;
}
#undef CHECK_RING_TILE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022225 */
/* FRAME 410 */
/* STRING RESULT */
void AddRegionStatistics(TRegionStatistics *Result, TRegionStatistics *LeftArg, TRegionStatistics *RightArg)
{
    struct {
        int8_t Row;
        uint8_t Cell;
        TRegionStatistics Right, Left;
    } L;
    RecordParam(&L.Left, LeftArg, sizeof L.Left);
    RecordParam(&L.Right, RightArg, sizeof L.Right);
    L.Left.Total = LONG_SUM(L.Right.Total, L.Left.Total);
    for (L.Cell = 0;; L.Cell++) {
        L.Left.Bands[L.Cell] = LONG_SUM(L.Right.Bands[L.Cell], L.Left.Bands[L.Cell]);
        if (L.Cell == 9)
            break;
    }
    for (L.Row = 0;; L.Row++) {
        L.Left.CategoryRows[L.Row].Total =
            LONG_SUM(L.Right.CategoryRows[L.Row].Total, L.Left.CategoryRows[L.Row].Total);
        for (L.Cell = 0;; L.Cell++) {
            L.Left.CategoryRows[L.Row].Bands[L.Cell] =
                LONG_SUM(L.Right.CategoryRows[L.Row].Bands[L.Cell], L.Left.CategoryRows[L.Row].Bands[L.Cell]);
            if (L.Cell == 9)
                break;
        }
        if (L.Row == 2)
            break;
    }
    for (L.Row = 3;; L.Row++) {
        L.Left.CategoryValues[L.Row - 3] =
            LONG_SUM(L.Right.CategoryValues[L.Row - 3], L.Left.CategoryValues[L.Row - 3]);
        if (L.Row == 9)
            break;
    }
    RecordStore(&L.Left, Result, sizeof L.Left);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000223d6 */
/* FRAME 6 */
void ClearRegionStatistics(TRegionStatistics *Statistics)
{
    uint8_t BandIndex;
    int8_t CategoryIndex;
    TRegionStatistics *With; /* with Statistics^ */
    With = Statistics;
    With->Total = 0;
    for (BandIndex = 0;; BandIndex++) {
        With->Bands[BandIndex] = 0;
        if (BandIndex == 9)
            break;
    }
    for (CategoryIndex = 0;; CategoryIndex++) {
        With->CategoryRows[CategoryIndex].Total = 0;
        for (BandIndex = 0;; BandIndex++) {
            With->CategoryRows[CategoryIndex].Bands[BandIndex] = 0;
            if (BandIndex == 9)
                break;
        }
        if (CategoryIndex == 2)
            break;
    }
    for (CategoryIndex = 3;; CategoryIndex++) {
        (With->CategoryValues - 3)[CategoryIndex] = 0;
        if (CategoryIndex == 9)
            break;
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00022493 */
/* FRAME 2 */
uint8_t GetTileStatisticsCategory(uint8_t TileKind)
{
    uint8_t Result;
    _AL = ClassCategories[(int)PlacementRules[TileKind].ClassID + 1];
    if (_AL >= 1 && _AL <= 2) {
        if ((int)PlacementRules[TileKind].ClassID >= 2 && (int)PlacementRules[TileKind].ClassID <= 10)
            Result = ClassSlotIndices[(int)PlacementRules[TileKind].ClassID];
        else if ((int)PlacementRules[TileKind].ClassID == 11) {
            _AL = TileKind;
            if (_AL == 28)
                Result = 9;
            else if (_AL == 32)
                Result = 7;
            else if (_AL == 33)
                Result = 8;
            else
                Result = 10;
        } else
            Result = 10;
    } else
        Result = 10;
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002254d */
void SetMapOrientation(uint8_t Orientation)
{
    ClearToolPreviewActors();
    EraseOverviewViewportOutline(OverviewMapFormPtr);
    MapFacing = Orientation;
    SetScrollCoordinatesFromViewportOrigin(MainScreenFormPtr);
    MapOrientationSetFlag = 1;
    RefreshMainMapScrollbars(MainScreenFormPtr);
    RedrawMainMap(MainScreenFormPtr);
    RenderAnimationFrame();
    DrawOverviewViewportOutline(OverviewMapFormPtr);
    TControl__Refresh(OverviewMapFormPtr->MapImage); /* MapBild */
    if (BuildMenuFormPtr->ActiveToolLayoutShown != 0)
        RefreshSelectedBuildingPreview(BuildMenuFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000226ea */
void RestoreMainMapScrollbarBackgrounds(void)
{
    RestoreMapScrollbarBackgrounds(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022970 */
/* FRAME 2 */
void SaveAndDisableOtherWindows(uint16_t KeepEnabledIndex)
{
    int8_t WindowIndex;
    for (WindowIndex = 0;; WindowIndex++) {
        if (WindowIndex != 11 && WindowIndex != 10) {
            WindowEnabledStates[WindowIndex] = ((uint8_t *)SessionControls[WindowIndex])[0x2A];
            if (WindowIndex != (int8_t)KeepEnabledIndex)
                TControl__SetEnabled(0, SessionControls[WindowIndex]);
        }
        if (WindowIndex == 16)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000229cc */
/* FRAME 2 */
void RestoreWindowEnabledStates(void)
{
    int8_t WindowIndex;
    for (WindowIndex = 0;; WindowIndex++) {
        if (WindowIndex != 11 && WindowIndex != 10)
            TControl__SetEnabled(WindowEnabledStates[WindowIndex], SessionControls[WindowIndex]);
        if (WindowIndex == 16)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022a0c */
/* FRAME 2 */
void EnableGameWindowsIfUnblocked(void)
{
    if (InfoBoxFormPtr->InfoBoxActive == 0 && EndingFormPtr->Form.Visible == 0) {
        int8_t WindowIndex;
        for (WindowIndex = 0;; WindowIndex++) {
            if (WindowIndex != 11 && WindowIndex != 10)
                TControl__SetEnabled(1, SessionControls[WindowIndex]);
            if (WindowIndex == 16)
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022a5a */
/* FRAME 2 */
void RestoreAndFocusGameWindows(void)
{
    if (InfoBoxFormPtr->InfoBoxActive == 0 && EndingFormPtr->Form.Visible == 0) {
        int8_t WindowIndex;
        TApplication__Restore(Application);
        TApplication__ProcessMessages(Application);
        for (WindowIndex = 0;; WindowIndex++) {
            if (WindowIndex != 11 && WindowIndex != 10)
                TControl__BringToFront(SessionControls[WindowIndex]);
            if (WindowIndex == 16)
                break;
        }
        TControl__BringToFront(SessionControls[13]);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022ac7 */
void ActivateModeButton(int8_t ButtonIndex)
{
    ModeButtonStates[ButtonIndex] = 1;
    RefreshModeButtonBar();
}

/* ADDRESS: MAIN 0x00022ade */
void DeactivateModeButton(int8_t ButtonIndex)
{
    ModeButtonStates[ButtonIndex] = 0;
    RefreshModeButtonBar();
}

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022af5 */
/* FRAME 2 */
void RefreshModeButtonBar(void)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0;; ButtonIndex++) {
        if (ModeButtonStates[ButtonIndex] != 0)
            DrawActiveModeButton(ButtonIndex);
        else
            DrawInactiveModeButtons(ButtonIndex);
        if (ButtonIndex == 22)
            break;
    }
    TControl__Refresh(MainScreenFormPtr->ButtonImage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022b3b */
void RedrawModeButtons(void)
{
    DrawInactiveModeButtons(23);
    RefreshModeButtonBar();
} /* AllModeButtons */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022b4c */
void NEAR ActivateMappedModeButton(uint16_t ModeIndex)
{
    ActivateModeButton((ModeActivationButtonIndexBytes - 6)[ModeIndex]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022b60 */
void RestoreBuildOrDefaultMode(void)
{
    _AL = (uint8_t)ActiveMapToolMode; /* in [9..15, 17..20] */
    if (_AL < 9)
        goto other;
    if (_AL <= 15)
        goto tool;
    if (_AL < 17)
        goto other;
    if (_AL > 20)
        goto other;
tool:
    if (BuildMenuFormPtr->ActiveToolLayoutShown != 0) {
        ActiveMapToolMode = 22;
        ActivateModeButton(22);
        TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
        goto x;
    }
    ShowBuildMenuForActiveTool(BuildMenuFormPtr);
    ActivateMappedModeButton(ActiveMapToolMode);
x:
    goto done;
other:
    ActiveMapToolMode = 22;
    ActivateModeButton(22);
done:
    DragPreviewActiveFlag = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022bc4 */
void DeactivateModeAndSelectDefault(uint8_t PreviousButtonIndex)
{
    ActiveMapToolMode = 22;
    DeactivateModeButton(PreviousButtonIndex);
    ActivateModeButton(22);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022be1 */
void NEAR DeactivateMappedModeButton(uint16_t ModeIndex)
{
    DeactivateModeButton(ModeDeactivationButtonIndices[ModeIndex]);
    if (ModeDeactivationButtonIndices[ModeIndex] == 21)
        TForm__Hide(SabotageFormPtr);
    if (BuildMenuFormPtr->Form.Visible != 0)
        TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
}
#endif

/* ADDRESS: MAIN 0x00022c20 */
void HandleModeButtonClick(void)
{
    UpdateHoveredMainMenuItem();
    ToggleSelectedModeButton();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022fa9 */
void ResetModeButtonStates(void)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0;; ButtonIndex++) {
        ModeButtonStates[ButtonIndex] = 0;
        if (ButtonIndex == 23)
            break;
    }
    ModeButtonBarDirty = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022fce */
void WriteModeButtonStates(void *StateFile)
{
    BlockWrite(StateFile, ModeButtonStates, 24, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022fea */
void ReadModeButtonStates(void *StateFile)
{
    BlockRead(StateFile, ModeButtonStates, 24, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023006 */
void ArmTimedEvent(uint16_t EventIndex, int32_t FirstNamePair, int32_t Unused2, int32_t Amount, int32_t Unused4,
                   uint16_t PositionY, uint16_t PositionX)
{
    TimedEventTable[(int8_t)EventIndex].StartThreshold = 0x3FFFC; /* armed */
    TimedEventTable[(int8_t)EventIndex].Amount = Amount;
    TimedEventTable[(int8_t)EventIndex].FirstNamePair = FirstNamePair;
    TimedEventTable[(int8_t)EventIndex].PackedPosition = MAKE_LONG(PositionX, PositionY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023e75 */
void FreeTimedEventsTable(void)
{
    FreeMem(*(TObject NEAR *)&TimedEventTablePtr, 0x854);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023e8a */
void ReadTimedEventsState(void *StateFile)
{
    BlockRead(StateFile, TimedEventTablePtr, 0x854, 0);
    BlockRead(StateFile, EventClockStorage, 4, 0);
    BlockRead(StateFile, &SavedOnlyEventWord, 2, 0);
    BlockRead(StateFile, SavedMainWindowPosition, 4, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023ee7 */
void WriteTimedEventsState(void *StateFile)
{
    BlockWrite(StateFile, TimedEventTablePtr, 0x854, 0);
    BlockWrite(StateFile, EventClockStorage, 4, 0);
    BlockWrite(StateFile, &SavedOnlyEventWord, 2, 0);
    BlockWrite(StateFile, SavedMainWindowPosition, 4, 0);
}
#endif
