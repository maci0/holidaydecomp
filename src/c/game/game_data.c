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
#include "ui/finance_menu.h"
#include "ui/game_over.h"
#include "game/accounting.h"
#include "game/world_objects.h"
#include "render/bitmap_controls.h"
#include "ui/background.h"
#include "ui/compass.h"
#include "ui/news_tv.h"
#include "ui/top_menu.h"
#include "ui/start_screen.h"
#include "ui/pause.h"
#include "ui/options.h"
#include "ui/auction.h"
#include "game/map_queries.h"
#include "game/game_data.h"

/* What a loaded game or changed audio settings redraw; `Temp` is the date's string temporary. */
#define REFRESH_OPEN_WINDOWS                                                                                           \
    ResetOverviewToLargeLayout(OverviewMapFormPtr);                                                                    \
    if (BuildMenuFormPtr->ActiveToolLayoutShown != 0)                                                                  \
        RefreshBuildMenuForActiveTool(BuildMenuFormPtr);                                                               \
    if (CompassFormPtr->Form.Height > 0)                                                                               \
        RefreshCompassModeSelection(CompassFormPtr);                                                                   \
    if (FinanceMenuFormPtr->ValueToggle.Selected != EndingFinanceColorState[FINANCE_AUTO_COMPENSATION_FLAG])                                        \
        ToggleBitmapSelection(FinanceMenuFormPtr->Image, &FinanceMenuFormPtr->ValueToggle);                            \
    RefreshFinanceSelection(FinanceMenuFormPtr);                                                                       \
    SetScrollCoordinatesFromViewportOrigin(MainScreenFormPtr);                                                         \
    RefreshMainMapScrollbars(MainScreenFormPtr);                                                                       \
    RedrawMainMap(MainScreenFormPtr);                                                                                  \
    AdjustActorBalance(0, 1);                                                                                          \
    DrawRightInfoText((FormatCalendarDate(Temp, GameCalendar), Temp));                                                 \
    DeactivateModeButton(MODE_BUTTON_NEWS_MONITOR);                                                                                           \
    RefreshModeButtonBar()

#define SPEEDUP_PRICE 5000L

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002000e */
#define READ_ITEM(Variable, Type)                                                                                      \
    Variable = (Type)ReadInteger(DataFile);                                                                            \
    ReadLnEnd(DataFile)
/* a line that names the value, and the value */
#define READ_NAMED(Variable, Type)                                                                                     \
    ReadLnEnd(DataFile);                                                                                               \
    READ_ITEM(Variable, Type)
void NEAR LoadEconomyModelData(void)
{
    uint8_t DataFile[256];
    uint8_t LocaleLetter;
    int EntryIndex, ColumnIndex;
    int8_t DecayIndex;
    uint8_t Temp[256];
    AssignText(DataFile, (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_TEXT("MoDatyp.dat")), Temp));
    ResetText(DataFile);
    ReadLnEnd(DataFile);
    LocaleLetter = ReadChar(DataFile);
    ReadLnEnd(DataFile);
    switch (LocaleLetter) {
        case 'E':
            LocaleMode = 2;
            break;
        case 'A':
            LocaleMode = 1;
            break;
        case 'F':
            LocaleMode = 3;
            break;
        default:
            LocaleMode = 0;
            break;
    }
    READ_NAMED(CoarseMapEffectExtent, uint8_t);
    READ_NAMED(StructureClassEffectExtent, uint8_t);
    READ_NAMED(RepairCostFactor, int32_t);
    READ_NAMED(CompanyChargeMultiplier, int32_t);
    READ_NAMED(AILoanStep, int32_t);
    READ_NAMED(LoanLimit, int32_t);
    READ_NAMED(LoanChargeFactor, int32_t);
    READ_NAMED(InitialFunds, int32_t);
    READ_NAMED(TerrainRaiseToOneCost, int32_t);
    READ_NAMED(TerrainRaiseAboveOneCost, int32_t);
    READ_NAMED(TerrainLowerToZeroCost, int32_t);
    READ_NAMED(TerrainLowerAboveZeroCost, int32_t);
    READ_NAMED(DemolitionCostPerTile, int32_t);
    READ_NAMED(LinePlacementCost, int32_t);
    READ_NAMED(PalmRemovalCost, int32_t);
    READ_NAMED(UnevenGroundCost, int32_t);
    READ_NAMED(AnnualFixedCharge, int32_t);
    READ_NAMED(StatisticsDivisor, int32_t);
    ReadLnEnd(DataFile);
    for (EntryIndex = 0; EntryIndex <= 9; EntryIndex++) {
        for (ColumnIndex = 0; ColumnIndex <= 9; ColumnIndex++) {
            StatisticsWeights[EntryIndex][ColumnIndex] = ReadInteger(DataFile);
            ReadEnd(DataFile);
        }
        ReadLnEnd(DataFile);
    }
    READ_NAMED(RoadConnectionDivisor, uint8_t);
    ReadLnEnd(DataFile);
    for (EntryIndex = -1; EntryIndex <= 4; EntryIndex++) {
        RoadConnectionConversions[EntryIndex + 1] = ReadInteger(DataFile);
        ReadEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    ReadLnEnd(DataFile);
    for (DecayIndex = 0; DecayIndex <= 2; DecayIndex++) {
        DecayProbabilities[DecayIndex] = ReadInteger(DataFile);
        ReadEnd(DataFile);
    }
    ReadLnEnd(DataFile);
    CloseText(DataFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00020414 */
/* one line of DataFile, kept in Dest */
#define READ_CAPTION(Dest)                                                                                             \
    READ_LINE(DataFile, Line);                                                                                         \
    PStrStore(Line, Dest, 255)
void LoadEconomyLabelsAndPlayerNames(void)
{
    TText DataFile;
    int EntryIndex, NameCount;
    uint8_t Names[51][13], Line[256];
    int ActorIndex, Step;
    uint8_t Temp[256];
    AssignText(DataFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_TEXT("MoDatyp.txt")), Temp));
    ResetText(DataFile);
    ReadLnEnd(DataFile);
    for (EntryIndex = 0; EntryIndex <= 7; EntryIndex++) {
        ReadLnEnd((ReadString(DataFile, AdvertisingCaptionsPtr[EntryIndex], 20), DataFile));
    }
    ReadLnEnd(DataFile);
    for (EntryIndex = 0; EntryIndex <= 5; EntryIndex++) {
        ReadLnEnd((ReadString(DataFile, RenovationCaptionsPtr[EntryIndex], 20), DataFile));
    }
    CloseText(DataFile);
    AssignText(DataFile, (PStrLoad(Temp, TextDirectory), PStrCat(Temp, CODE_TEXT("Namen.txt")), Temp));
    ResetText(DataFile);
    READ_CAPTION(TileOwnerDisplayNames[0]);
    READ_CAPTION(TileOwnerDisplayNames[1]);
    EntryIndex = 0;
    do {
        READ_LINE(DataFile, Line);
        PStrStore(Line, Names[EntryIndex], 12);
        EntryIndex++;
    } while (Line[0] != 0);
    NameCount = EntryIndex - 1;
    CloseText(DataFile);
    Step = PlayerNameSelectionStrides[Random(10)];
    EntryIndex = Random(NameCount);
    for (ActorIndex = 2; ActorIndex <= 8; ActorIndex++) {
        PStrStore(Names[EntryIndex], TileOwnerDisplayNames[ActorIndex], 255);
        EntryIndex = (EntryIndex + Step) % NameCount;
    }
    for (EntryIndex = 0; EntryIndex <= 7; EntryIndex++) {
        PStrStore(TileOwnerDisplayNames[EntryIndex + 1], PlayerNames[EntryIndex], 255);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002064a */
void InitializeEconomyAndWindowTable(void)
{
    *(void *NEAR *)&StatisticsMatrix = GetMem(200);
    *(void *NEAR *)&AdvertisingCaptionsPtr = GetMem(168);
    *(void *NEAR *)&RenovationCaptionsPtr = GetMem(126);
    LoadEconomyModelData();
    LoadEconomyLabelsAndPlayerNames();
    SessionControls[WINDOW_INDEX_AUCTION] = AuctionForm;
    SessionControls[WINDOW_INDEX_BUILD_MENU] = BuildMenuFormPtr;
    SessionControls[WINDOW_INDEX_FILE_MENU] = FileMenuForm;
    SessionControls[WINDOW_INDEX_END_MENU] = EndFormPtr;
    SessionControls[WINDOW_INDEX_FINANCE_MENU] = FinanceMenuFormPtr;
    SessionControls[WINDOW_INDEX_CONTEXT_HINT] = ContextHintFormPointer;
    SessionControls[WINDOW_INDEX_HIGH_SCORE] = HighscoreFormPtr;
    SessionControls[WINDOW_INDEX_INFO_BOX] = InfoBoxFormPtr;
    SessionControls[WINDOW_INDEX_COMPASS] = CompassFormPtr;
    SessionControls[WINDOW_INDEX_MONITOR] = MonitorFormPtr;
    SessionControls[WINDOW_INDEX_OPTIONS] = 0;
    SessionControls[WINDOW_INDEX_PAUSE] = 0;
    SessionControls[WINDOW_INDEX_SABOTAGE] = SabotageFormPtr;
    SessionControls[WINDOW_INDEX_MAIN_SCREEN] = MainScreenFormPtr;
    SessionControls[WINDOW_INDEX_ENDING] = EndingFormPtr;
    SessionControls[WINDOW_INDEX_MENU] = MenuWindowOffset;
    SessionControls[WINDOW_INDEX_OVERVIEW_MAP] = OverviewMapFormPtr;
}
#endif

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
/* ADDRESS: MAIN 0x00020799 */
/* windows 10 and 11 have no saved geometry */
#define HAS_GEOMETRY(Index) (Index != 11 && Index != 10)
#define SAVE_UNSCALED(MainScreenSize)
#define LOAD_SCALED
#define RESTORES_GEOMETRY !IN_SET(WindowGeometryRestoreExclusions, WindowIndex)
#define WRITE_GEOMETRY(Field, Unscale)                                                                                 \
    if (HAS_GEOMETRY(WindowIndex))                                                                                     \
        GeometryValue = With->Field;                                                                                   \
    Unscale;                                                                                                           \
    BlockWrite(StateFile, &GeometryValue, 2, 0)
#define WRITE_FLAG(Field)                                                                                              \
    if (HAS_GEOMETRY(WindowIndex))                                                                                     \
        SavedFlag = With->Field;                                                                                       \
    BlockWrite(StateFile, &SavedFlag, 1, 0)
void NEAR WriteWindowStates(void *StateFile)
{
    int8_t WindowIndex;
    int GeometryValue;
    uint8_t SavedFlag;
    for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
        if (WindowIndex != WINDOW_INDEX_FILE_MENU) {
            const TFormFields *With; /* with SessionControls[WindowIndex]^ */
            With = SessionControls[WindowIndex];
            GeometryValue = 0;
            SavedFlag = 0;
            WRITE_GEOMETRY(Top, );
            WRITE_GEOMETRY(Left, );
            WRITE_GEOMETRY(Width, SAVE_UNSCALED(640));
            WRITE_GEOMETRY(Height, SAVE_UNSCALED(479));
            WRITE_FLAG(Visible);
            WRITE_FLAG(Enabled);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000208d7 */
#define READ_GEOMETRY(SetProperty, Scale)                                                                              \
    BlockRead(StateFile, &GeometryValue, 2, 0);                                                                        \
    Scale;                                                                                                             \
    if (RESTORES_GEOMETRY)                                                                                             \
    SetProperty(GeometryValue, With)
/* IF CHAIN */
void NEAR RestoreWindowStates(void *StateFile)
{
    int8_t WindowIndex;
    uint8_t SavedFlag;
    int GeometryValue;
    void *UnusedPointer;
    TFormFields *With; /* with SessionControls[WindowIndex]^ */
    (void)UnusedPointer;
    for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
        if (WindowIndex != WINDOW_INDEX_FILE_MENU) {
            With = (TFormFields *)SessionControls[WindowIndex];
            READ_GEOMETRY(TControl__SetTop, );
            READ_GEOMETRY(TControl__SetLeft, );
            READ_GEOMETRY(TControl__SetWidth, LOAD_SCALED);
            READ_GEOMETRY(TControl__SetHeight, LOAD_SCALED);
            if (HAS_GEOMETRY(WindowIndex)) {
                TControl__SetTop(MinInt32(With->Top, DisplayHeight - MaxInt32(With->Height, 16)), With);
                TControl__SetLeft(MinInt32(With->Left, DisplayWidth - With->Width), With);
            }
            BlockRead(StateFile, &SavedFlag, 1, 0);
            if (HAS_GEOMETRY(WindowIndex)) {
                if (SavedFlag != 0 && WindowIndex != WINDOW_INDEX_FILE_MENU && WindowIndex != WINDOW_INDEX_MONITOR && WindowIndex != WINDOW_INDEX_MENU)
                    TForm__Show(With);
                else if (WindowIndex == WINDOW_INDEX_MENU) {
                    if (With->Visible != 0) {
                        HideMenu(MenuWindowOffset);
                        ReleaseMenuResources(MenuWindowOffset);
                    }
                } else if (WindowIndex == WINDOW_INDEX_MONITOR) {
                    if (With->Visible != 0)
                        CloseNewsMonitor();
                }
            }
            BlockRead(StateFile, &SavedFlag, 1, 0);
            if (HAS_GEOMETRY(WindowIndex))
                TControl__SetEnabled(SavedFlag, With);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00020b02 */
/* the save file's economy block: Transfer is BlockWrite or BlockRead */
#define TRANSFER_ECONOMY(Transfer)                                                                                     \
    Transfer(StateFile, &PlayerRatingPenaltyFlag, 1, 0);                                                               \
    Transfer(StateFile, &ActorCountBytes[0], 1, 0); /* ComputerOpponentCountIndex */                                   \
    Transfer(StateFile, &ActorCountBytes[1], 1, 0); /* LastConfiguredActorIndex */                                     \
    Transfer(StateFile, RenovationPeriods, 8, 0);                                                                      \
    Transfer(StateFile, &CoarseMapEffectExtent, 1, 0);                                                                 \
    Transfer(StateFile, &StructureClassEffectExtent, 1, 0);                                                            \
    Transfer(StateFile, &RepairCostFactor, 4, 0);                                                                      \
    Transfer(StateFile, &CompanyChargeMultiplier, 4, 0);                                                               \
    Transfer(StateFile, &AILoanStep, 4, 0);                                                                            \
    Transfer(StateFile, &LoanLimit, 4, 0);                                                                             \
    Transfer(StateFile, &LoanChargeFactor, 4, 0);                                                                      \
    Transfer(StateFile, &InitialFunds, 4, 0);                                                                          \
    Transfer(StateFile, &TerrainRaiseToOneCost, 4, 0);                                                                 \
    Transfer(StateFile, &TerrainRaiseAboveOneCost, 4, 0);                                                              \
    Transfer(StateFile, &TerrainLowerToZeroCost, 4, 0);                                                                \
    Transfer(StateFile, &TerrainLowerAboveZeroCost, 4, 0);                                                             \
    Transfer(StateFile, &DemolitionCostPerTile, 4, 0);                                                                 \
    Transfer(StateFile, &PalmRemovalCost, 4, 0);                                                                       \
    Transfer(StateFile, &UnevenGroundCost, 4, 0);                                                                      \
    Transfer(StateFile, &AnnualFixedCharge, 4, 0);                                                                     \
    Transfer(StateFile, &StatisticsDivisor, 4, 0);                                                                     \
    Transfer(StateFile, StatisticsWeights, 200, 0);                                                                    \
    Transfer(StateFile, &RoadConnectionDivisor, 1, 0);                                                                 \
    Transfer(StateFile, RoadConnectionConversions, 6, 0);                                                              \
    Transfer(StateFile, DecayProbabilities, 3, 0);                                                                     \
    Transfer(StateFile, ActorCategoryCapacities, 7 * 13 * sizeof(int32_t), 0);                                         \
    Transfer(StateFile, WindowEnabledStates, 17, 0)
void WriteEconomyAndWindowStates(void *StateFile)
{
    TRANSFER_ECONOMY(BlockWrite);
    WriteWindowStates(StateFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00020d4c */
void ReadEconomyAndWindowStates(void *StateFile)
{
    TRANSFER_ECONOMY(BlockRead);
    RestoreWindowStates(StateFile);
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
/* ADDRESS: MAIN 0x00020faa */
#define CLAMP_PERCENT(Value) MinInt32(100, MaxInt32(0, Value))
#define LOWER_SCORE(Points) Score = MaxInt32(Score / 2, MaxInt32(0, Score - (Points)))
int32_t ComputePlayerRatingScore(uint16_t UnusedActor)
{
    int32_t Score;
    Score = CLAMP_PERCENT((CLAMP_PERCENT((uint16_t)ActorStatusPtr->Ratings[PLAYER - 1]) +
                           CLAMP_PERCENT(SumRecentFinanceHistory(PLAYER, FinanceMenuFormPtr) / 1800) +
                           CLAMP_PERCENT(ComputeActorNetWorth(PLAYER) / 90000)) /
                          3);
    if (PlayerRatingPenaltyFlag != 0)
        LOWER_SCORE(10);
    switch (EconomyDifficulty) {
        case ECONOMY_DIFFICULTY_EASY:
            LOWER_SCORE(20);
            break;
        case ECONOMY_DIFFICULTY_NORMAL:
            LOWER_SCORE(10);
            break;
    }
    return Score;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021129 */
void PlacePalmTree(uint16_t TileY, uint16_t TileX)
{
    TRegionState *Region;
    Region = FindRegionById(GetRegionIdAtCell(TileX, TileY));
    Region->PalmAndFootprintCount++;
    StructureTileKindMap[TileX][TileY] = PALM_TREE_TILE_KIND;
    ApplyTileCoarseMapEffect(TileX, TileY, PALM_TREE_TILE_KIND, 0);
    TileVisualVariantMap[TileX][TileY] =
        TileVisualVariantMap[TileX][TileY] * Footprints[PALM_TREE_TILE_KIND].FramePeriod + 8;
    RedrawMapRect(TileX, TileY, 1, 1);
    RefreshOverviewChangedArea(TileX, TileY, 1, 1, OverviewMapFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000211cd */
void PlaceTouristTile(uint16_t TileY, uint16_t TileX, uint8_t UnusedOwner)
{
    StructureTileKindMap[TileX][TileY] = TOURIST_TILE_KIND;
    TileVisualVariantMap[TileX][TileY] = Random(TileRenderDefinitionsPtr[TOURIST_TILE_KIND].VariantCount);
    RedrawMapRect(TileX, TileY, 1, 1);
    RefreshOverviewChangedArea(TileX, TileY, 1, 1, OverviewMapFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002122f */
#define AT (*(TPoint *)&Position)
void ClearTouristTileAtPosition(int32_t Position)
{
    StructureTileKindMap[AT.X][AT.Y] = 255;
    TileVisualVariantMap[AT.X][AT.Y] = Random(1);
    TileOwnerIdMap[AT.X][AT.Y] = 0;
    RedrawMapRect(AT.X, AT.Y, 1, 1);
    RefreshOverviewPlacementArea(AT.X, AT.Y, 1, 1, OverviewMapFormPtr);
}
#undef AT
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002129e */
void UpdatePalmTreeGrowth(void)
{
    int TileX, TileY, SampleIndex;
    TPoint PalmTile;
    for (SampleIndex = 1; SampleIndex <= 30; SampleIndex++) {
        TileX = Random(LAST_MAP_TILE);
        TileY = Random(LAST_MAP_TILE);
        if (StructureTileKindMap[TileX][TileY] == PALM_TREE_TILE_KIND) {
            switch (TileVisualVariantMap[TileX][TileY] % Footprints[PALM_TREE_TILE_KIND].FramePeriod) {
                case 8:
                    TileVisualVariantMap[TileX][TileY]++;
                    break;
                case 9:
                    TileVisualVariantMap[TileX][TileY] = TileVisualVariantMap[TileX][TileY] - 9 + Random(8);
                    break;
                default:
                    if (Random(100) < 60) {
                        TileVisualVariantMap[TileX][TileY] =
                            TileVisualVariantMap[TileX][TileY] / Footprints[PALM_TREE_TILE_KIND].FramePeriod;
                        StructureTileKindMap[TileX][TileY] = 255;
                        ApplyTileCoarseMapEffectAndRedraw(TileX, TileY, PALM_TREE_TILE_KIND, 1);
                    }
                    break;
            }
            RedrawMapRect(TileX, TileY, 1, 1);
        } else if (StructureTileKindMap[TileX][TileY] == 255)
            if (IN_SET(PalmGrowthTerrainKinds, TerrainBaseKindMap[TileX][TileY]))
                if (Random(100) < 30) {
                    PalmTile.X = TileX;
                    PalmTile.Y = TileY;
                    PlacePalmTree(PalmTile.Y, PalmTile.X);
                }
    }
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
    if (TBitmapControl__HandleMouseDown(PointerX, PointerY, C, Self)) {
        PlaySoundEffect(SOUND_BUTTON_HIGH);
        return 1;
    }
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000214f7 */
uint8_t TButtonCallbacks__HandleMouseUp(uint16_t PointerX, uint16_t PointerY, TObject C, TBitmapButton *Self)
{
    if (TBitmapControl__HandleMouseUp(PointerX, PointerY, C, Self)) {
        PlaySoundEffect(SOUND_BUTTON_LOW);
        return 1;
    }
    return 0;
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
    PlaySoundEffect(SOUND_BUTTON_MID);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000215ea */
/* a toggle with its text Indent pixels right of the button */
#define DRAW_EXTENDED_TOGGLE(FontIndex, Indent)                                                                        \
    DrawBitmapText(C, FontIndex, Self->Toggle.Label.Control.Left + Self->Toggle.Label.Control.Height + Indent,         \
                   (Self->Toggle.Label.Control.Height - 12) / 2 + Self->Toggle.Label.Control.Top,                      \
                   Self->Toggle.Label.Control.Width - Self->Toggle.Label.Control.Height - 3, 0,                        \
                   Self->Toggle.Label.TextAlignment, Self->Toggle.Label.Text)
void TExtendedToggleCallbacks__Draw(TObject C, TExtendedBitmapToggle *Self)
{
    TBitmapToggle__Draw((void *)C, &Self->Toggle); /* inherited: TExtendedBitmapToggle keeps TBitmapToggle.Draw */
    if (Self->Toggle.Selected != 0)
        DRAW_EXTENDED_TOGGLE(Self->SelectedFontIndex, 16);
    else
        DRAW_EXTENDED_TOGGLE(Self->Toggle.Label.FontIndex, 16);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002169d */
void TExtendedToggleCallbacks__OnStateChange(TExtendedBitmapToggle *Self)
{
    TBitmapToggle__OnStateChange(&Self->Toggle); /* inherited: TExtendedBitmapToggle does not override it */
    PlaySoundEffect(SOUND_BUTTON_MID);
}
#endif

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x00022511 */
void TScenarioToggleCallbacks__Draw(TObject C, TExtendedBitmapToggle *Self)
{
    TBitmapToggle__Draw((void *)C, &Self->Toggle);
    if (Self->Toggle.Selected != 0)
        DRAW_EXTENDED_TOGGLE(Self->SelectedFontIndex, 5);
    else
        DRAW_EXTENDED_TOGGLE(Self->Toggle.Label.FontIndex, 5);
}
#endif

#if defined(SPLICE) && defined(ENGLISH)
/* ADDRESS: ENGLISH 0x000225c4 */
void TScenarioToggleCallbacks__OnStateChange(TExtendedBitmapToggle *Self)
{
    TBitmapToggle__OnStateChange(&Self->Toggle);
    PlaySoundEffect(SOUND_BUTTON_MID);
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
    PlaySoundEffect(SOUND_BUTTON_MID);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0002172f */
void TTextInputCallbacks__Draw(TObject C, TTextInput *Self)
{
    uint8_t DisplayText[256];
    TTextInput__Draw(C, Self);
    if (Self->Focused != 0) {
        PStrStore(Self->Text, DisplayText, 0xFF); /* DisplayText := Text */
        SysInsert(CODE_TEXT("|"), DisplayText, 0xFF, Self->Cursor + 1);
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
    PlaySoundEffect(SOUND_BUTTON_HIGH);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021808 */
void TSliderCallbacks__OnRelease(TBitmapSlider *Self)
{
    TBitmapSlider__OnRelease(Self);
    PlaySoundEffect(SOUND_BUTTON_LOW);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021820 */
void TSliderCallbacks__OnPageStep(TBitmapSlider *Self)
{
    TBitmapSlider__OnPageStep(Self);
    PlaySoundEffect(SOUND_BUTTON_MID);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021838 */
#define DRAW_ROW(FontIndex)                                                                                            \
    DrawBitmapText(C, FontIndex, Self->Control.Left, VisibleRow * Self->RowHeight + Self->Control.Top,                 \
                   Self->Control.Width, 0, 1, Self->Items[ItemIndex - 1])
void TListCallbacks__Draw(TObject C, TBitmapList *Self)
{
    int ItemIndex;
    uint16_t VisibleRow;
    int Last;
    TBitmapList__Draw(C, Self);
    VisibleRow = 0;
    Last = MinInt32(Self->FirstVisibleIndex + Self->VisibleCapacity - 1, Self->ItemCount);
    for (ItemIndex = Self->FirstVisibleIndex; ItemIndex <= Last; ItemIndex++) {
        if (ItemIndex == Self->SelectedIndex)
            DRAW_ROW(Self->SelectedFontIndex);
        else
            DRAW_ROW(Self->NormalFontIndex);
        VisibleRow++;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021919 */
void TListCallbacks__OnSelectionChange(TBitmapList *Self)
{
    TBitmapList__OnSelectionChange(Self);
    PlaySoundEffect(SOUND_BUTTON_MID);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021c86 */
int32_t StepPriceDown(int32_t Price)
{
    if (Price > 163840L)
        return Price - 40960L;
    else if (Price > 40960L)
        return Price - 10240;
    else if (Price > 10240)
        return Price - 2560;
    else if (Price > 2560)
        return Price - 640;
    else if (Price > 640)
        return Price - 160;
    return MaxInt32(0, Price - 40);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021931 */
void RepairBuilding(TObject Item, uint8_t Actor)
{
    TRepairItemView *With; /* with Item^ */
    With = (TRepairItemView *)Item;
    if (GetActorBalance(Actor) >= ComputeBuildingRepairCost(With->Kind, With->Condition)) {
        AdjustActorBalance(-ComputeBuildingRepairCost(With->Kind, With->Condition), Actor);
        if (Actor == 1) {
            AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -ComputeBuildingRepairCost(With->Kind, With->Condition),
                                   FinanceMenuFormPtr);
            SpawnFloatingValueIndicator(With->Position, ComputeBuildingRepairCost(With->Kind, With->Condition));
        }
        With->Condition = FULL_BUILDING_CONDITION;
    } else if (Actor == 1)
        ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000219f1 */
void PayForConstructionSpeedup(void *ConstructionItem, uint8_t Actor)
{
    TPlacementNode *With; /* with PPlacementNode(ConstructionItem)^ */
    if (GetActorBalance(Actor) >= SPEEDUP_PRICE) {
        With = (TPlacementNode *)ConstructionItem;
        With->TicksRemaining =
            MinInt32(With->TicksRemaining,
                     MaxInt32(With->TicksRemaining - 10,
                              (PlacementRules[With->Kind].InitialCountdown / 4) +
                                  ClampNonNegative(
                                      (With->TicksRemaining - (PlacementRules[With->Kind].InitialCountdown / 4)) / 2)));
        AdjustActorBalance(-SPEEDUP_PRICE, Actor);
        if (Actor == 1) {
            AddFinanceAccountValue(LAST_PERIOD_ACCOUNT, -SPEEDUP_PRICE, FinanceMenuFormPtr);
            SpawnFloatingValueIndicator(MAKE_LONG(With->CellX, With->CellY), SPEEDUP_PRICE);
        }
    } else if (Actor == 1)
        ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021ae2 */
int32_t StepPriceUp(int32_t Price, uint8_t Kind)
{
    int32_t SteppedPrice;
    if (Price < 640)
        SteppedPrice = Price + 40;
    else if (Price < 2560)
        SteppedPrice = Price + 160;
    else if (Price < 10240)
        SteppedPrice = Price + 640;
    else if (Price < 40960L)
        SteppedPrice = Price + 2560;
    else if (Price < 163840L)
        SteppedPrice = Price + 10240;
    else
        SteppedPrice = MinInt32(1000000, Price + 40960L);
    switch (PlacementRules[Kind].ClassID) {
        case 9:
        case 10:
        case 11:
            SteppedPrice = MinInt32(SteppedPrice, BuildingPrices[Kind].RevenueRate);
            break;
        default:
            if (IN_SET(RevenueRateCappedBuildingKinds, Kind))
                SteppedPrice = MinInt32(SteppedPrice, BuildingPrices[Kind].RevenueRate);
            else
                SteppedPrice = MinInt32(SteppedPrice, BuildingPrices[Kind].RevenueRate * 3);
            break;
    }
    return SteppedPrice;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021d62 */
int32_t StepFeeUp(int32_t Fee)
{
    if (Fee < 80)
        return Fee + 4;
    else if (Fee < 200)
        return Fee + 8;
    else if (Fee < 400)
        return Fee + 20;
    else if (Fee <= 1560)
        return Fee + 40;
    return 1600;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021e05 */
int32_t StepFeeDown(int32_t Fee)
{
    if (Fee > 400)
        return Fee - 40;
    else if (Fee > 200)
        return Fee - 20;
    else if (Fee > 80)
        return Fee - 8;
    else if (Fee >= 4)
        return Fee - 4;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021ea5 */
uint8_t NEAR AreMapTileLayersClear(uint16_t TileX, uint16_t TileY)
{
    if (IsValidMapPoint(TileX, TileY))
        return PrimaryActorTileStateMap[TileX][TileY] == 255 && SecondaryActorTileStateMap[TileX][TileY] == 255;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021efa */
uint8_t NEAR IsClearRegionRoadTile(uint16_t RegionId, uint16_t TileX, uint16_t TileY)
{
    return GetRegionRoadOrBridgeFlag(RegionId, TileX, TileY) && AreMapTileLayersClear(TileX, TileY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021f2d */
uint8_t NEAR IsClearFlatWaterTile(uint16_t TileX, uint16_t TileY)
{
    if (IsValidMapPoint(TileX, TileY))
        return TerrainBaseKindMap[TileX][TileY] == 2 && TerrainSlopeKindMap[TileX][TileY] == 16 &&
               AreMapTileLayersClear(TileX, TileY);
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00021f8f */
#define CHECK_RING_TILE(IsClear)                                                                                       \
    if (IsClear) {                                                                                                     \
        Found = 1;                                                                                                     \
        Result = Radius;                                                                                               \
    }
uint16_t FindClearRegionRoadTileDistance(int MaxRadius, int MinX, int MinY, int MaxX, int MaxY, uint16_t *FoundX,
                                         uint16_t *FoundY)
{ /* the nearest matching tile on rings around the rectangle */
    uint16_t Result;
    int RegionId, TileX, TileY, Radius;
    uint8_t Found;
    RegionId = GetRegionIdAtCell(MinX, MinY);
    Found = 0;
    Radius = 1;
    while (Found == 0 && Radius <= MaxRadius) {
        TileX = MinX - Radius;
        while (Found == 0 && MaxX + Radius >= TileX) { /* the ring's top and bottom rows */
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
        while (Found == 0 && MaxY + Radius - 1 >= TileY) { /* its left and right columns */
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
    while (Found == 0 && Radius <= MaxRadius) {
        TileX = MinX - Radius;
        while (Found == 0 && MaxX + Radius >= TileX) { /* the ring's top and bottom rows */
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
        while (Found == 0 && MaxY + Radius - 1 >= TileY) { /* its left and right columns */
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
/* STRING RESULT */
void AddRegionStatistics(TRegionStatistics *Result, TRegionStatistics *LeftArg, TRegionStatistics *RightArg)
{
    TRegionStatistics Left, Right;
    uint8_t Cell;
    int8_t Row;
    RecordParam(&Left, LeftArg, sizeof Left);
    RecordParam(&Right, RightArg, sizeof Right);
    Left.Total = Left.Total + Right.Total;
    for (Cell = 0; Cell <= 9; Cell++) {
        Left.Bands[Cell] = Left.Bands[Cell] + Right.Bands[Cell];
    }
    for (Row = 0; Row <= 2; Row++) {
        Left.CategoryRows[Row].Total = Left.CategoryRows[Row].Total + Right.CategoryRows[Row].Total;
        for (Cell = 0; Cell <= 9; Cell++) {
            Left.CategoryRows[Row].Bands[Cell] =
                Left.CategoryRows[Row].Bands[Cell] + Right.CategoryRows[Row].Bands[Cell];
        }
    }
    for (Row = 3; Row <= 9; Row++) {
        Left.CategoryValues[Row - 3] = Left.CategoryValues[Row - 3] + Right.CategoryValues[Row - 3];
    }
    RecordStore(&Left, Result, sizeof Left);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000223d6 */
void ClearRegionStatistics(TRegionStatistics *Statistics)
{
    uint8_t BandIndex;
    int8_t CategoryIndex;
    TRegionStatistics *With; /* with Statistics^ */
    With = Statistics;
    With->Total = 0;
    for (BandIndex = 0; BandIndex <= 9; BandIndex++) {
        With->Bands[BandIndex] = 0;
    }
    for (CategoryIndex = 0; CategoryIndex <= 2; CategoryIndex++) {
        With->CategoryRows[CategoryIndex].Total = 0;
        for (BandIndex = 0; BandIndex <= 9; BandIndex++) {
            With->CategoryRows[CategoryIndex].Bands[BandIndex] = 0;
        }
    }
    for (CategoryIndex = 3; CategoryIndex <= 9; CategoryIndex++) {
        With->CategoryValues[CategoryIndex - 3] = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022493 */
int8_t GetTileStatisticsCategory(uint8_t TileKind)
{
    uint8_t Result;
    switch (ClassCategories[PlacementRules[TileKind].ClassID + 1]) {
        case 1 ... 2:
            if ((int)PlacementRules[TileKind].ClassID >= 2 && (int)PlacementRules[TileKind].ClassID <= 10)
                Result = ClassSlotIndices[PlacementRules[TileKind].ClassID];
            else if (PlacementRules[TileKind].ClassID == 11) {
                switch (TileKind) {
                    case 28:
                        Result = 9;
                        break;
                    case 32:
                        Result = 7;
                        break;
                    case 33:
                        Result = 8;
                        break;
                    default:
                        Result = 10;
                        break;
                }
            } else
                Result = 10;
            break;
        default:
            Result = 10;
            break;
    }
    return Result;
}
#endif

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
/* ADDRESS: MAIN 0x000225dc */
void ReturnToStartMenu(void)
{
    int8_t WindowIndex;
#ifdef ENGLISH
    uint8_t RequiredMediaPresent, MessageText[256];
#endif
    uint8_t Path[256];
    SaveGameToFile((PStrLoad(Path, MapDirectory), PStrCat(Path, CODE_TEXT("Last.map")), Path));
    for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
        if (WindowIndex != WINDOW_INDEX_PAUSE && WindowIndex != WINDOW_INDEX_OPTIONS)
            TForm__Hide(SessionControls[WindowIndex]);
    }
    ReleaseGameSession();
    TControl__Refresh(BackgroundFormPtr);
#ifdef ENGLISH
    do { /* the disc has the movies */
        RequiredMediaPresent = 1;
        if (FileExists((PStrLoad(Path, MovieDirectory), PStrCat(Path, CODE_TEXT("surfwm.avi")), Path)) == 0) {
            RequiredMediaPresent = 0;
            switch ((uint8_t)1) {
                case 0:
                    PStrStore(CODE_TEXT("Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk."), MessageText,
                              255);
                    break;
                case 3:
                    PStrStore(CODE_TEXT("Please put the HOLIDAY ISLAND CD in the CD-Rom Drive."), MessageText, 255);
                    break;
                case 1:
                case 2:
                    PStrStore(CODE_TEXT("Please put the HOLIDAY ISLAND CD in the CD-Rom Drive."), MessageText, 255);
                    break;
            }
            if (MessageDlg(MessageText, MT_INFORMATION, MB_OK_CANCEL_SET, 0) == MR_CANCEL)
                Halt(0);
        }
    } while (RequiredMediaPresent == 0);
#endif
    InitializeSessionOptions();
    InitializeGameResources();
    PStrStore((PStrLoad(Path, MusicDirectory), PStrCat(Path, CODE_TEXT("holiday.mid")), Path),
              MEDIA_FILE_NAME(BackgroundFormPtr->MusikMediaPlayer), 255);
    TMediaPlayer__Open(BackgroundFormPtr->MusikMediaPlayer);
    TMediaPlayer__Play(BackgroundFormPtr->MusikMediaPlayer);
#ifdef ENGLISH
    TControl__SetEnabled(0, BackgroundFormPtr);
    TControl__SetEnabled(0, BackgroundFormPtr->backgroundimage);
#else
    TControl__SetEnabled(1, BackgroundFormPtr);
#endif
    StartFormPtr = TForm__Create(ApplicationObject, NEW_INSTANCE, TStartform_VMT);
    InitializeStartWindow(StartFormPtr);
    ShowStartWindow(StartFormPtr);
    TControl__SetEnabled(1, StartFormPtr);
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
/* ADDRESS: MAIN 0x000226fa */
void RefreshGameWindowState(void)
{
    uint8_t Temp[256];
    if (MusicEnabled == 0)
        TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
    else
        TMediaPlayer__Open(BackgroundFormPtr->MusikMediaPlayer);
    REFRESH_OPEN_WINDOWS;
    TControl__Refresh(MainScreenFormPtr->Hauptbild);
    VMT_METHOD(TDrawMethod, MainScreenFormPtr->MainCompassToggle.Label.Control,
               0x14)(MainScreenFormPtr->eckimage, &MainScreenFormPtr->MainCompassToggle); /* Draw */
    TControl__BringToFront(MainScreenFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022820 */
void ApplyAudioAndRefreshWindows(void)
{
    uint8_t Temp[256];
    SetMidiOutputVolume(MidiVolumePercent);
    SetWaveOutputVolume(WaveEffectsVolume);
    if (MusicEnabled == 0) {
        TMediaPlayer__Stop(BackgroundFormPtr->MusikMediaPlayer);
        TMediaPlayer__Close(BackgroundFormPtr->MusikMediaPlayer);
    }
    REFRESH_OPEN_WINDOWS;
    TControl__Refresh(MainScreenFormPtr->Hauptbild);
    TControl__SetEnabled(1, MainScreenFormPtr);
    VMT_METHOD(TDrawMethod, MainScreenFormPtr->MainCompassToggle.Label.Control,
               0x14)(MainScreenFormPtr->eckimage, &MainScreenFormPtr->MainCompassToggle); /* Draw */
    TControl__BringToFront(MainScreenFormPtr);
    RestoreWindowEnabledStates();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022970 */
void SaveAndDisableOtherWindows(uint16_t KeepEnabledIndex)
{
    int8_t WindowIndex;
    for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
        if (WindowIndex != WINDOW_INDEX_PAUSE && WindowIndex != WINDOW_INDEX_OPTIONS) {
            WindowEnabledStates[WindowIndex] = ((uint8_t *)SessionControls[WindowIndex])[0x2A];
            if (WindowIndex != (int8_t)KeepEnabledIndex)
                TControl__SetEnabled(0, SessionControls[WindowIndex]);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000229cc */
void RestoreWindowEnabledStates(void)
{
    int8_t WindowIndex;
    for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
        if (WindowIndex != WINDOW_INDEX_PAUSE && WindowIndex != WINDOW_INDEX_OPTIONS)
            TControl__SetEnabled(WindowEnabledStates[WindowIndex], SessionControls[WindowIndex]);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022a0c */
void EnableGameWindowsIfUnblocked(void)
{
    if (InfoBoxFormPtr->InfoBoxActive == 0 && EndingFormPtr->Form.Visible == 0) {
        int8_t WindowIndex;
        for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
            if (WindowIndex != WINDOW_INDEX_PAUSE && WindowIndex != WINDOW_INDEX_OPTIONS)
                TControl__SetEnabled(1, SessionControls[WindowIndex]);
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022a5a */
void RestoreAndFocusGameWindows(void)
{
    if (InfoBoxFormPtr->InfoBoxActive == 0 && EndingFormPtr->Form.Visible == 0) {
        int8_t WindowIndex;
        TApplication__Restore(Application);
        TApplication__ProcessMessages(Application);
        for (WindowIndex = 0; WindowIndex <= 16; WindowIndex++) {
            if (WindowIndex != WINDOW_INDEX_PAUSE && WindowIndex != WINDOW_INDEX_OPTIONS)
                TControl__BringToFront(SessionControls[WindowIndex]);
        }
        TControl__BringToFront(SessionControls[WINDOW_INDEX_MAIN_SCREEN]);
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
void RefreshModeButtonBar(void)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0; ButtonIndex <= 22; ButtonIndex++) {
        if (ModeButtonStates[ButtonIndex] != 0)
            DrawActiveModeButton(ButtonIndex);
        else
            DrawInactiveModeButtons(ButtonIndex);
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
    ActivateModeButton(ModeActivationButtonIndexBytes[ModeIndex - 6]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022b60 */
void RestoreBuildOrDefaultMode(void)
{
    _AL = ActiveMapToolMode;
    if (_AL >= 9 && (_AL <= 15 || (_AL >= 17 && _AL <= 20))) {
        if (BuildMenuFormPtr->ActiveToolLayoutShown != 0) {
            ActiveMapToolMode = MAP_TOOL_POINTER;
            ActivateModeButton(MAP_TOOL_POINTER);
            TBaumenue__CollapseBuildMenu(BuildMenuFormPtr);
        } else {
            ShowBuildMenuForActiveTool(BuildMenuFormPtr);
            ActivateMappedModeButton(ActiveMapToolMode);
        }
    } else {
        ActiveMapToolMode = MAP_TOOL_POINTER;
        ActivateModeButton(MAP_TOOL_POINTER);
    }
    DragPreviewActiveFlag = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022bc4 */
void DeactivateModeAndSelectDefault(uint8_t PreviousButtonIndex)
{
    ActiveMapToolMode = MAP_TOOL_POINTER;
    DeactivateModeButton(PreviousButtonIndex);
    ActivateModeButton(MAP_TOOL_POINTER);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022be1 */
void NEAR DeactivateMappedModeButton(uint16_t ModeIndex)
{
    DeactivateModeButton(ModeDeactivationButtonIndices[ModeIndex]);
    if (ModeDeactivationButtonIndices[ModeIndex] == MAP_TOOL_SABOTAGE)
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
/* ADDRESS: MAIN 0x00022c8b */
#define SHOW_BUILD_MENU(Mode)                                                                                          \
    ActiveMapToolMode = Mode;                                                                                          \
    ShowBuildMenuForActiveTool(BuildMenuFormPtr)
void ToggleSelectedModeButton(void)
{
    if (MainMenuItemIndex != 23) { /* NoMainMenuItem */
        PlaySoundEffect(SOUND_BUTTON_MID);
        if (ModeButtonStates[MainMenuItemIndex] == 1) {
            DeactivateModeButton(MainMenuItemIndex);
            switch (MainMenuItemIndex) {
                case MODE_BUTTON_FILE_MENU:
                    TForm__Hide(FileMenuForm);
                    break;
                case MODE_BUTTON_PAUSE:
                    ClosePauseWindow(PauseFormPtr);
                    break;
                case MODE_BUTTON_OPTIONS:
                    TOptionenform__CloseOptionsWindow(OptionsFormPtr);
                    break;
                case MODE_BUTTON_NEWS_MONITOR:
                    CloseNewsMonitor();
                    break;
                case MODE_BUTTON_FINANCES:
                    CloseFinanceWindow(FinanceMenuFormPtr);
                    break;
                case MODE_BUTTON_OVERVIEW_MAP:
                    CloseOverviewWindow(OverviewMapFormPtr);
                    break;
                case MAP_TOOL_RAISE_TERRAIN:
                    RestoreBuildOrDefaultMode();
                    break;
                case MAP_TOOL_LOWER_TERRAIN:
                    RestoreBuildOrDefaultMode();
                    break;
                case MAP_TOOL_DEMOLISH:
                    RestoreBuildOrDefaultMode();
                    break;
                case 9:
                    RestoreBuildOrDefaultMode();
                    break;
                case 10:
                    RestoreBuildOrDefaultMode();
                    break;
                case 11:
                    RestoreBuildOrDefaultMode();
                    break;
                case 12:
                    RestoreBuildOrDefaultMode();
                    break;
                case 13:
                    RestoreBuildOrDefaultMode();
                    break;
                case 14:
                    RestoreBuildOrDefaultMode();
                    break;
                case 15:
                    RestoreBuildOrDefaultMode();
                    break;
                case MAP_TOOL_CONSTRUCTION_LINE:
                    RestoreBuildOrDefaultMode();
                    break;
                case 17:
                    RestoreBuildOrDefaultMode();
                    DragPreviewActiveFlag = 0;
                    break;
                case 18:
                    RestoreBuildOrDefaultMode();
                    break;
                case 19:
                    RestoreBuildOrDefaultMode();
                    break;
                case 20:
                    RestoreBuildOrDefaultMode();
                    break;
                case MAP_TOOL_SABOTAGE:
                    TForm__Hide(SabotageFormPtr);
                    RestoreBuildOrDefaultMode();
                    break;
                case MAP_TOOL_POINTER:
                    ActivateModeButton(MAP_TOOL_POINTER);
                    ActiveMapToolMode = MAP_TOOL_POINTER;
                    break;
            }
        } else {
            ActivateModeButton(MainMenuItemIndex);
            if (MainMenuItemIndex >= MAP_TOOL_RAISE_TERRAIN && MainMenuItemIndex <= MAP_TOOL_POINTER)
                DeactivateMappedModeButton(ActiveMapToolMode);
            switch (MainMenuItemIndex) {
                case MODE_BUTTON_FILE_MENU:
                    TForm__Show(FileMenuForm);
                    break;
                case MODE_BUTTON_PAUSE:
                    PauseFormPtr = TForm__Create(ApplicationObject, NEW_INSTANCE, TPauseform_VMT);
                    ShowPauseWindow(PauseFormPtr);
                    break;
                case MODE_BUTTON_OPTIONS:
                    OptionsFormPtr = TForm__Create(ApplicationObject, NEW_INSTANCE, TOptionenform_VMT);
                    TOptionenform__ShowOptionsWindow(OptionsFormPtr);
                    break;
                case MODE_BUTTON_NEWS_MONITOR:
                    NewsCenterOnEvent = 0;
                    ShowNewsEntry(SelectedNewsIndex);
                    break;
                case MODE_BUTTON_FINANCES:
                    OpenFinanceView(0, FinanceMenuFormPtr);
                    break;
                case MODE_BUTTON_OVERVIEW_MAP:
                    ActivateOverviewWindow(OverviewMapFormPtr);
                    break;
                case MAP_TOOL_RAISE_TERRAIN:
                    ActiveMapToolMode = MAP_TOOL_RAISE_TERRAIN;
                    break;
                case MAP_TOOL_LOWER_TERRAIN:
                    ActiveMapToolMode = MAP_TOOL_LOWER_TERRAIN;
                    break;
                case MAP_TOOL_DEMOLISH:
                    ActiveMapToolMode = MAP_TOOL_DEMOLISH;
                    break;
                case 9:
                    SHOW_BUILD_MENU(9);
                    break;
                case 10:
                    SHOW_BUILD_MENU(10);
                    break;
                case 11:
                    SHOW_BUILD_MENU(11);
                    break;
                case 12:
                    SHOW_BUILD_MENU(12);
                    break;
                case 13:
                    SHOW_BUILD_MENU(13);
                    break;
                case 14:
                    SHOW_BUILD_MENU(14);
                    break;
                case 15:
                    SHOW_BUILD_MENU(15);
                    break;
                case MAP_TOOL_CONSTRUCTION_LINE:
                    ActiveMapToolMode = MAP_TOOL_CONSTRUCTION_LINE;
                    DragPreviewStartX = HoveredTileX;
                    DragPreviewStartY = HoveredTileY;
                    DragPreviewEndX = HoveredTileX;
                    DragPreviewEndY = HoveredTileY;
                    SelectedConstructionKindWord = 1;
                    break;
                case 17:
                    SHOW_BUILD_MENU(17);
                    break;
                case 18:
                    SHOW_BUILD_MENU(18);
                    break;
                case 19:
                    SHOW_BUILD_MENU(19);
                    break;
                case 20:
                    SHOW_BUILD_MENU(20);
                    break;
                case MAP_TOOL_SABOTAGE:
                    ActiveMapToolMode = MAP_TOOL_SABOTAGE;
                    TForm__Show(SabotageFormPtr);
                    break;
                case 22:
                    ActiveMapToolMode = 22;
                    break;
            }
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00022fa9 */
void ResetModeButtonStates(void)
{
    int8_t ButtonIndex;
    for (ButtonIndex = 0; ButtonIndex <= 23; ButtonIndex++) {
        ModeButtonStates[ButtonIndex] = 0;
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
void ArmTimedEvent(int8_t EventIndex, int32_t FirstNamePair, int32_t Unused2, int32_t Amount, int32_t Unused4,
                   uint16_t PositionY, uint16_t PositionX)
{
    TimedEventTable[EventIndex].StartThreshold = 0x3FFFC; /* armed */
    TimedEventTable[EventIndex].Amount = Amount;
    TimedEventTable[EventIndex].FirstNamePair = FirstNamePair;
    TimedEventTable[EventIndex].PackedPosition = MAKE_LONG(PositionX, PositionY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023084 */
#define EVENT TimedEventTable[EventIndex]
#define QUEUE_START_NEWS(CenterOnEvent)                                                                                \
    QueueNewsMessage(EVENT.StartMessage, EVENT.FirstNamePair, 0, EVENT.Amount, 0, Position, CenterOnEvent)
#define QUEUE_END_NEWS() QueueNewsMessage(EVENT.EndMessage, 0, 0, 0, 0, PackedViewportOrigin, 0)
void AdvanceTimedEvents(void)
{
    int8_t EventIndex;
    int32_t Position;
    EventClock++;
    for (EventIndex = 0; EventIndex <= TIMED_EVENT_COUNT - 1; EventIndex++) {
        if (EVENT.ElapsedTicks == 0) {
            if (EVENT.FirstStartTick <= EventClock && EVENT.LastStartTick >= EventClock)
                if (RandomRollBelowThreshold(EVENT.StartThreshold) == 1) {
                    EVENT.StartThreshold = 0;
                    Position = PackedViewportOrigin;
                    switch (EVENT.Kind) {
                        case TIMED_EVENT_IMMEDIATE_AUCTION:
                            QUEUE_START_NEWS(0);
                            ScheduleAuction(EVENT.StartMessage, EVENT.Amount);
                            break;
                        case TIMED_EVENT_DELAYED_AUCTION:
                            QUEUE_START_NEWS(0);
                            EVENT.ElapsedTicks = 1;
                            break;
                        case TIMED_EVENT_DISASTER:
                            if (GameFeatureFlags[FEATURE_DISASTERS] != 0) {
                                EVENT.ElapsedTicks = 1;
                                switch ((uint16_t)EVENT.StartMessage) {
                                    case NEWS_STORM_SURGE:
                                        StormSurgeActive = 1;
                                        ApplyStormSurge();
                                        RedrawMainMap(MainScreenFormPtr);
                                        break;
                                    case NEWS_EARTHQUAKE:
                                        EarthquakeActive = 1;
                                        BeginEarthquake();
                                        MainWindowPositionBeforeEarthquake.X = MainScreenFormPtr->Form.Left;
                                        MainWindowPositionBeforeEarthquake.Y = MainScreenFormPtr->Form.Top;
                                        break;
                                    case NEWS_OIL_SPILL:
                                        OilSpillActive = 1;
                                        BeginOilSpill((TPoint *)&Position);
                                        break;
                                }
                                QUEUE_START_NEWS(0);
                            }
                            break;
                        case TIMED_EVENT_REPEATING_AUCTION:
                            Position = EVENT.PackedPosition;
                            QUEUE_START_NEWS(0);
                            EVENT.ElapsedTicks = 1;
                            break;
                        case TIMED_EVENT_NEWS_ONLY:
                            QUEUE_START_NEWS(0);
                            break;
                        case TIMED_EVENT_REPEATING_URGENT_AUCTION:
                            Position = EVENT.PackedPosition;
                            QUEUE_START_NEWS(1);
                            EVENT.ElapsedTicks = 1;
                            break;
                        case TIMED_EVENT_UNLOCK_BUILDING:
                            QueueNewsMessage(EVENT.StartMessage, 0, 0, 0, 0, Position, 0);
                            DispatchBuildingChoiceForActor(EVENT.BuildingKind, 0);
                            break;
                    }
                }
        } else {
            EVENT.ElapsedTicks++;
            if (EVENT.ElapsedTicks == EVENT.CompletionTick) {
                switch (EVENT.Kind) {
                    case TIMED_EVENT_DELAYED_AUCTION:
                        QUEUE_END_NEWS();
                        ScheduleAuction(EVENT.EndMessage, EVENT.Amount);
                        break;
                    case TIMED_EVENT_DISASTER:
                        if (StormSurgeActive != 0 || EarthquakeActive != 0 || OilSpillActive != 0) {
                            QUEUE_END_NEWS();
                            switch ((uint16_t)EVENT.StartMessage) {
                                case NEWS_STORM_SURGE:
                                    StormSurgeActive = 0;
                                    CreditStormSurgeCompensation();
                                    RedrawMainMap(MainScreenFormPtr);
                                    break;
                                case NEWS_EARTHQUAKE:
                                    EarthquakeActive = 0;
                                    CreditEarthquakeCompensation();
                                    TControl__SetLeft(MainWindowPositionBeforeEarthquake.X, MainScreenFormPtr);
                                    TControl__SetTop(MainWindowPositionBeforeEarthquake.Y, MainScreenFormPtr);
                                    TControl__SetTop(NewsWindowTop, MonitorFormPtr);
                                    TControl__SetLeft(NewsWindowLeft, MonitorFormPtr);
                                    break;
                                case NEWS_OIL_SPILL:
                                    OilSpillActive = 0;
                                    FinishOilSpill();
                                    break;
                            }
                        }
                        break;
                    case TIMED_EVENT_REPEATING_AUCTION:
                        ScheduleAuction(EVENT.StartMessage, EVENT.Amount);
                        EVENT.ElapsedTicks = 0;
                        break;
                    case TIMED_EVENT_REPEATING_URGENT_AUCTION:
                        ScheduleAuction(EVENT.StartMessage, EVENT.Amount);
                        EVENT.ElapsedTicks = 0;
                        break;
                }
            }
        }
    }
}
#undef EVENT
#undef QUEUE_START_NEWS
#undef QUEUE_END_NEWS
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000236f8 */
#define READ_NUMBER(Field)                                                                                             \
    *(int32_t *)&TimedEventTable[EventIndex].Field = StrToInt((SysCopy(Temp, RowText, 1, 10), Temp));                  \
    SysDelete(RowText, 1, 10)
void LoadTimedEventsFromFile(uint8_t *FilePathArg)
{
    uint8_t FilePath[256];
    TText EventFile;
    int8_t EventIndex;
    uint8_t RowText[256], Temp[256];
    StrParam(FilePath, FilePathArg);
    AssignText(EventFile, FilePath);
    ResetText(EventFile);
    for (EventIndex = 0; EventIndex <= TIMED_EVENT_COUNT - 1; EventIndex++) {
        if (Eof(EventFile) == 0) {
            READ_LINE(EventFile, RowText);
        } else
            Halt(0);
        READ_NUMBER(StartThreshold);
        READ_NUMBER(FirstStartTick);
        READ_NUMBER(LastStartTick);
        READ_NUMBER(ElapsedTicks);
        READ_NUMBER(CompletionTick);
        READ_NUMBER(Amount);
        READ_NUMBER(StartMessage);
        READ_NUMBER(EndMessage);
        READ_NUMBER(UnusedMessage);
        READ_NUMBER(BuildingKind); /* the byte and its padding */
        READ_NUMBER(Kind);         /* both words */
        READ_NUMBER(FirstNamePair);
    }
    CloseText(EventFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023ab4 */
/* the row's next field, ten characters wide */
#define READ_EVENT_FIELD(Field)                                                                                        \
    *(int32_t *)&TimedEventTable[EventIndex].Field = StrToInt((SysCopy(Temp, RowText, 1, 10), Temp));                  \
    SysDelete(RowText, 1, 10)
void AllocateAndLoadTimedEvents(void)
{
    uint8_t EventFile[256];
    int8_t EventIndex;
    uint8_t RowText[256];
    uint8_t Temp[256];
    EventClockStorage = 0;
    TimedEventTablePtr = GetMem((TIMED_EVENT_COUNT) * sizeof(TTimedEventRow));
    AssignText(EventFile, (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_TEXT("ereignis.dat")), Temp));
    ResetText(EventFile);
    for (EventIndex = 0; EventIndex <= TIMED_EVENT_COUNT - 1; EventIndex++) {
        if (Eof(EventFile) == 0)
            READ_LINE(EventFile, RowText);
        else
            Halt(0);
        READ_EVENT_FIELD(StartThreshold);
        READ_EVENT_FIELD(FirstStartTick);
        READ_EVENT_FIELD(LastStartTick);
        READ_EVENT_FIELD(ElapsedTicks);
        READ_EVENT_FIELD(CompletionTick);
        READ_EVENT_FIELD(Amount);
        READ_EVENT_FIELD(StartMessage);
        READ_EVENT_FIELD(EndMessage);
        READ_EVENT_FIELD(UnusedMessage);
        READ_EVENT_FIELD(BuildingKind);
        READ_EVENT_FIELD(Kind);
        READ_EVENT_FIELD(FirstNamePair);
    }
    CloseText(EventFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023e75 */
void FreeTimedEventsTable(void)
{
    FreeMem(TimedEventTablePtr, 0x854);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023e8a */
void ReadTimedEventsState(void *StateFile)
{
    BlockRead(StateFile, TimedEventTablePtr, 0x854, 0);
    BlockRead(StateFile, &EventClockStorage, 4, 0);
    BlockRead(StateFile, &SavedOnlyEventWord, 2, 0);
    BlockRead(StateFile, SavedMainWindowPosition, 4, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00023ee7 */
void WriteTimedEventsState(void *StateFile)
{
    BlockWrite(StateFile, TimedEventTablePtr, 0x854, 0);
    BlockWrite(StateFile, &EventClockStorage, 4, 0);
    BlockWrite(StateFile, &SavedOnlyEventWord, 2, 0);
    BlockWrite(StateFile, SavedMainWindowPosition, 4, 0);
}
#endif
