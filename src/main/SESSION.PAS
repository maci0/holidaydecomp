unit SESSION;
{$F+}
interface
procedure LoadEconomyLabelsAndPlayerNames;
procedure InitializeEconomyAndWindowTable;
procedure FreeEconomyModelBuffers;
procedure WriteEconomyAndWindowStates(var StateFile: file);
procedure ReadEconomyAndWindowStates(var StateFile: file);
procedure ResetSessionFlags;
procedure ActivateModeButton(ButtonIndex: ShortInt);
procedure DeactivateModeButton(ButtonIndex: ShortInt);
procedure RefreshModeButtonBar;
procedure RedrawModeButtons;
procedure RestoreBuildOrDefaultMode;
procedure DeactivateModeAndSelectDefault(PreviousButtonIndex: Byte);
procedure HandleModeButtonClick;
procedure ToggleSelectedModeButton;
procedure ResetModeButtonStates;
procedure WriteModeButtonStates(var StateFile: file);
procedure ReadModeButtonStates(var StateFile: file);
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);

implementation
{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}{$IFDEF MULTIPLAYER}LANGAME, {$ENDIF}
  MPLAYER, CONTROLS, FORMS, SYSUTILS, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM,
  ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND,
  MAP, UEMAP2, UIBASE;
{$ELSE}
uses DATEN, MPlayer, Controls, Forms, SysUtils, UIBASE, BACKGROU, DUMMY, ABRECHNE, BAUMENU, SCHIRM,
  ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP,
  UEMAP2;
{$ENDIF}
{$F-}
procedure LoadEconomyModelData;
var
  DataFile: Text;
  LocaleLetter: Char;
  EntryIndex, ColumnIndex: Integer;
  DecayIndex: ShortInt;
begin
  {$I-}
  AssignFile(DataFile, MAP.GameDataDirectory + 'MoDatyp.dat');
  Reset(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile, LocaleLetter);
{$IFNDEF BILINGUAL}
  case LocaleLetter of
    'E': MAP.LocaleMode := MAP.LocaleBritish;
    'A': MAP.LocaleMode := MAP.LocaleAmerican;
    'F': MAP.LocaleMode := MAP.LocaleFrench;
  else
    MAP.LocaleMode := MAP.LocaleGerman;
  end;
{$ENDIF}
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.CoarseMapEffectExtent);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.PByteValue(@MAP.StructureClassEffectExtent)^);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.RepairCostFactor);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.CompanyChargeMultiplier);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.AILoanStep);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.LoanLimit);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.LoanChargeFactor);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.InitialFunds);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainRaiseToOneCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainRaiseAboveOneCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainLowerToZeroCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainLowerAboveZeroCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.ConstructionCosts.DemolitionPerTile);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.ConstructionCosts.LinePlacementPerTile);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.PalmRemovalCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.Statistics.UnevenGroundCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.Statistics.FixedCharge);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.Statistics.StatisticsDivisor);
  ReadLn(DataFile);
  for EntryIndex := 0 to 9 do
  begin
    for ColumnIndex := 0 to 9 do Read(DataFile, MAP.EconomyModelState.Statistics.StatisticsMatrix^[EntryIndex, ColumnIndex]);
    ReadLn(DataFile);
  end;
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.RoadConnectionDivisor);
  ReadLn(DataFile);
  for EntryIndex := -1 to 4 do Read(DataFile, MAP.EconomyModelState.RoadConnectionConversions[EntryIndex]);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for DecayIndex := 0 to 2 do Read(DataFile, MAP.EconomyModelState.DecayProbabilities[DecayIndex]);
  ReadLn(DataFile);
  CloseFile(DataFile);
  {$I+}
end;
{$F+}

procedure LoadEconomyLabelsAndPlayerNames;
type
  TAdvertisingCaptions = MAP.TAdvertisingCaptions;
  PAdvertisingCaptions = ^TAdvertisingCaptions;
  TRenovationCaptions = MAP.TRenovationCaptions;
  PRenovationCaptions = ^TRenovationCaptions;
var
  DataFile: Text;
  EntryIndex, NameCount: Integer;
  Names: array[0..50] of string[12];
  Line: string;
  ActorIndex, Step: Integer;
begin
  {$I-}
  AssignFile(DataFile, MAP.TextDirectory + 'MoDatyp.txt');
  Reset(DataFile);
  ReadLn(DataFile);
  for EntryIndex := 0 to 7 do
    ReadLn(DataFile, PAdvertisingCaptions(MAP.WindowUiState.AdvertisingCaptionsPtr)^[EntryIndex]);
  ReadLn(DataFile);
  for EntryIndex := 0 to 5 do
    ReadLn(DataFile, PRenovationCaptions(MAP.WindowUiState.RenovationCaptionsPtr)^[EntryIndex]);
  CloseFile(DataFile);
  AssignFile(DataFile, MAP.TextDirectory + 'Namen.txt');
  Reset(DataFile);
  ReadLn(DataFile, Line);
  TileOwnerDisplayNames[0] := Line;
  ReadLn(DataFile, Line);
  TileOwnerDisplayNames[1] := Line;
  EntryIndex := 0;
  repeat
    ReadLn(DataFile, Line);
    Names[EntryIndex] := Line;
    Inc(EntryIndex);
  until Line = '';
  NameCount := EntryIndex - 1;
  CloseFile(DataFile);
  Step := PlayerNameSelectionStrides[Random(10)];
  EntryIndex := Random(NameCount);
  for ActorIndex := 2 to 8 do
  begin
    TileOwnerDisplayNames[ActorIndex] := Names[EntryIndex];
    EntryIndex := (EntryIndex + Step) mod NameCount;
  end;
  for EntryIndex := 0 to 7 do PlayerNames[EntryIndex] := TileOwnerDisplayNames[EntryIndex + 1];
  {$I+}
end;

procedure InitializeEconomyAndWindowTable;
begin
  GetMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  GetMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  GetMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
  LoadEconomyModelData;
  LoadEconomyLabelsAndPlayerNames;
  MAP.WindowUiState.References[WindowIndexAuction] := MAP.AuctionDecisions.FormPtr;
  MAP.WindowUiState.References[WindowIndexBuildMenu] := MAP.BuildMenuFormPtr;
  MAP.WindowUiState.References[WindowIndexFileMenu] := MAP.FileMenuState.FormPtr;
  MAP.WindowUiState.References[WindowIndexEndMenu] := MAP.EndFormPtr;
  MAP.WindowUiState.References[WindowIndexFinanceMenu] := MAP.FinanceMenuFormPtr;
  MAP.WindowUiState.References[WindowIndexContextHint] := MAP.ContextHintFormSlot.FormPointer;
  MAP.WindowUiState.References[WindowIndexHighScore] := MAP.HighscoreFormPtr;
  MAP.WindowUiState.References[WindowIndexInfoBox] := MAP.InfoBoxFormPtr;
  MAP.WindowUiState.References[WindowIndexCompass] := MAP.CompassFormPtr;
  MAP.WindowUiState.References[WindowIndexMonitor] := MAP.MonitorFormPtr;
  MAP.WindowUiState.References[WindowIndexOptions] := nil;
  MAP.WindowUiState.References[WindowIndexPause] := nil;
  MAP.WindowUiState.References[WindowIndexSabotage] := MAP.SabotageFormPtr;
  MAP.WindowUiState.References[WindowIndexMainScreen] := MAP.MainScreenFormPtr;
  MAP.WindowUiState.References[WindowIndexEnding] := MAP.EndingFormPtr;
  MAP.WindowUiState.References[WindowIndexMenu] := MAP.MenuFormPtr;
  MAP.WindowUiState.References[WindowIndexOverviewMap] := MAP.OverviewMapFormPtr;
end;

procedure FreeEconomyModelBuffers;
begin
  FreeMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  FreeMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  FreeMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
end;

{$IFDEF HD}
const
  ScaledWindows = [WindowIndexAuction, WindowIndexBuildMenu, WindowIndexEndMenu..WindowIndexMonitor,
    WindowIndexSabotage, WindowIndexMenu, WindowIndexOverviewMap];
{$ENDIF}

{$F-}
procedure WriteWindowStates(var StateFile: file);
type
{$IFDEF HD_WIN32}
  TWindowStateTable = array[0..16] of TForm;
{$ELSE}
  TWindowStateView = packed record
    LeadingFormFields: array[0..29] of Byte;
    Left, Top, Width, Height: Integer;
    FieldsBeforeVisible: array[0..2] of Byte;
    Visible, Enabled: Byte;
  end;
  PWindowStateView = ^TWindowStateView;
  TWindowStateTable = array[0..16] of PWindowStateView;
{$ENDIF}
  PWindowStateTable = ^TWindowStateTable;
var
  WindowIndex: ShortInt;
  GeometryValue: Integer;
  SavedFlag: Byte;
begin
  {$I-}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if WindowIndex <> WindowIndexFileMenu then
      with PWindowStateTable(@MAP.WindowUiState.References)^[WindowIndex]{$IFNDEF HD_WIN32}^{$ENDIF} do
      begin
        GeometryValue := 0;
        SavedFlag := 0;
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Top;
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Left;
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Width;
{$IFDEF HD}
        if WindowIndex = WindowIndexMainScreen then GeometryValue := 640;
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue div UIScale;
{$ENDIF}
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Height;
{$IFDEF HD}
        if WindowIndex = WindowIndexMainScreen then GeometryValue := 479;
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue div UIScale;
{$ENDIF}
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then SavedFlag := Ord(Visible);
        BlockWrite(StateFile, SavedFlag, 1);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then SavedFlag := Ord(Enabled);
        BlockWrite(StateFile, SavedFlag, 1);
      end;
  {$I+}
end;

procedure RestoreWindowStates(var StateFile: file);
type
  TStateWindows = array[0..16] of TForm;
  PStateWindows = ^TStateWindows;
var
  WindowIndex: ShortInt;
  SavedFlag: Byte;
  GeometryValue: {$IFDEF HD_WIN32}SmallInt{$ELSE}Integer{$ENDIF};
  UnusedFramePointer: Pointer;
{$IFDEF HD}
  RestoreGeometry: Boolean;
{$ENDIF}
begin
  {$I-}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if WindowIndex <> WindowIndexFileMenu then
      with PStateWindows(@MAP.WindowUiState.References)^[WindowIndex] do
      begin
{$IFDEF HD}
        RestoreGeometry := (WindowIndex <> WindowIndexMainScreen) and
          not (WindowIndex in WindowGeometryRestoreExclusions);
{$ENDIF}
        BlockRead(StateFile, GeometryValue, 2);
        if {$IFDEF HD}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Top := GeometryValue;
        BlockRead(StateFile, GeometryValue, 2);
        if {$IFDEF HD}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Left := GeometryValue;
        BlockRead(StateFile, GeometryValue, 2);
{$IFDEF HD}
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue * UIScale;
{$ENDIF}
        if {$IFDEF HD}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Width := GeometryValue;
        BlockRead(StateFile, GeometryValue, 2);
{$IFDEF HD}
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue * UIScale;
{$ENDIF}
        if {$IFDEF HD}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Height := GeometryValue;
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
        begin
          Top := GFX.MinInt32(LongInt(Top), LongInt(Integer(MAP.DisplayHeight)) - GFX.MaxInt32(LongInt(Height), 16));
          Left := GFX.MinInt32(LongInt(Left), LongInt(Integer(MAP.DisplayWidth) - Width));
        end;
        BlockRead(StateFile, SavedFlag, 1);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
          { kept: the enclosing test already excludes window 2; dropping this check changes the generated code. }
          if (SavedFlag <> 0) and (WindowIndex <> WindowIndexFileMenu) and
            (WindowIndex <> WindowIndexMonitor) and (WindowIndex <> WindowIndexMenu) then
            Show
          else if WindowIndex = WindowIndexMenu then
          begin
            if Visible then
            begin
              UBERMENU.Tumenuform(MAP.MenuFormPtr).HideMenu;
              UBERMENU.Tumenuform(MAP.MenuFormPtr).ReleaseMenuResources;
            end;
          end
          else if WindowIndex = WindowIndexMonitor then
            if Visible then CloseNewsMonitor;
        BlockRead(StateFile, SavedFlag, 1);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then Enabled := Boolean(SavedFlag);
      end;
  {$I+}
end;
{$F+}

procedure WriteEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockWrite(StateFile, DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex], 1);
  BlockWrite(StateFile, DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex], 1);
  BlockWrite(StateFile, RenovationPeriods, 8);
  BlockWrite(StateFile, MAP.CoarseMapEffectExtent, 1);
  BlockWrite(StateFile, MAP.StructureClassEffectExtent, 1);
  BlockWrite(StateFile, MAP.FinanceTerms.RepairCostFactor, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.CompanyChargeMultiplier, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.AILoanStep, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.LoanLimit, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.LoanChargeFactor, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.InitialFunds, 4);
  BlockWrite(StateFile, MAP.TerrainRaiseToOneCost, 4);
  BlockWrite(StateFile, MAP.TerrainRaiseAboveOneCost, 4);
  BlockWrite(StateFile, MAP.TerrainLowerToZeroCost, 4);
  BlockWrite(StateFile, MAP.TerrainLowerAboveZeroCost, 4);
  BlockWrite(StateFile, MAP.ConstructionCosts.DemolitionPerTile, 4);
  BlockWrite(StateFile, MAP.PalmRemovalCost, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.UnevenGroundCost, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.FixedCharge, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.StatisticsDivisor, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.StatisticsMatrix^, SizeOf(MAP.TEconomyStatisticsMatrix));
  BlockWrite(StateFile, MAP.EconomyModelState.RoadConnectionDivisor, 1);
  BlockWrite(StateFile, MAP.EconomyModelState.RoadConnectionConversions, 6);
  BlockWrite(StateFile, MAP.EconomyModelState.DecayProbabilities, 3);
  BlockWrite(StateFile, MAP.EconomyModelState.CategoryCapacities^, SizeOf(MAP.TAICategoryCapacityTable));
  BlockWrite(StateFile, MAP.WindowUiState.EnabledStates, SizeOf(MAP.WindowUiState.EnabledStates));
  WriteWindowStates(StateFile);
  {$I+}
end;

procedure ReadEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockRead(StateFile, DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex], 1);
  BlockRead(StateFile, DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex], 1);
  BlockRead(StateFile, RenovationPeriods, 8);
  BlockRead(StateFile, MAP.CoarseMapEffectExtent, 1);
  BlockRead(StateFile, MAP.StructureClassEffectExtent, 1);
  BlockRead(StateFile, MAP.FinanceTerms.RepairCostFactor, 4);
  BlockRead(StateFile, MAP.FinanceTerms.CompanyChargeMultiplier, 4);
  BlockRead(StateFile, MAP.FinanceTerms.AILoanStep, 4);
  BlockRead(StateFile, MAP.FinanceTerms.LoanLimit, 4);
  BlockRead(StateFile, MAP.FinanceTerms.LoanChargeFactor, 4);
  BlockRead(StateFile, MAP.FinanceTerms.InitialFunds, 4);
  BlockRead(StateFile, MAP.TerrainRaiseToOneCost, 4);
  BlockRead(StateFile, MAP.TerrainRaiseAboveOneCost, 4);
  BlockRead(StateFile, MAP.TerrainLowerToZeroCost, 4);
  BlockRead(StateFile, MAP.TerrainLowerAboveZeroCost, 4);
  BlockRead(StateFile, MAP.ConstructionCosts.DemolitionPerTile, 4);
  BlockRead(StateFile, MAP.PalmRemovalCost, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.UnevenGroundCost, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.FixedCharge, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.StatisticsDivisor, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.StatisticsMatrix^, SizeOf(MAP.TEconomyStatisticsMatrix));
  BlockRead(StateFile, MAP.EconomyModelState.RoadConnectionDivisor, 1);
  BlockRead(StateFile, MAP.EconomyModelState.RoadConnectionConversions, 6);
  BlockRead(StateFile, MAP.EconomyModelState.DecayProbabilities, 3);
  BlockRead(StateFile, MAP.EconomyModelState.CategoryCapacities^, SizeOf(MAP.TAICategoryCapacityTable));
  BlockRead(StateFile, MAP.WindowUiState.EnabledStates, SizeOf(MAP.WindowUiState.EnabledStates));
  RestoreWindowStates(StateFile);
  {$I+}
end;

procedure ResetSessionFlags;
begin
  RenovationPeriods[0] := 0;
  PlayerRatingPenaltyFlag := 0;
  MapOrientationSetFlag := 0;
end;

procedure ActivateModeButton(ButtonIndex: ShortInt);
begin
  MAP.ModeButtonStates[ButtonIndex] := 1;
  RefreshModeButtonBar;
end;

procedure DeactivateModeButton(ButtonIndex: ShortInt);
begin
  MAP.ModeButtonStates[ButtonIndex] := 0;
  RefreshModeButtonBar;
end;

procedure RefreshModeButtonBar;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 22 do
    if MAP.ModeButtonStates[ButtonIndex] <> 0 then
      DARSTELL.DrawActiveModeButton(ButtonIndex)
    else
      DARSTELL.DrawInactiveModeButtons(ButtonIndex);
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Refresh;
end;

procedure RedrawModeButtons;
begin
  DARSTELL.DrawInactiveModeButtons(DARSTELL.AllModeButtons);
  RefreshModeButtonBar;
end;

{$F-}
procedure ActivateMappedModeButton(ModeIndex: Word);
begin
  ActivateModeButton(ModeActivationButtonIndices[ModeIndex]);
end;
{$F+}

procedure RestoreBuildOrDefaultMode;
begin
  if Byte(MAP.ActiveMapToolMode) in [9..15, 17..20] then
  begin
    if BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ActiveToolLayoutShown <> 0 then
    begin
      MAP.ActiveMapToolMode := MapToolPointer;
      ActivateModeButton(MapToolPointer);
      BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else
    begin
      BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
      ActivateMappedModeButton(MAP.ActiveMapToolMode);
    end;
  end
  else
  begin
    MAP.ActiveMapToolMode := MapToolPointer;
    ActivateModeButton(MapToolPointer);
  end;
  MAP.DragPreviewActiveFlag := 0;
end;

procedure DeactivateModeAndSelectDefault(PreviousButtonIndex: Byte);
begin
  MAP.ActiveMapToolMode := MapToolPointer;
  DeactivateModeButton(ShortInt(PreviousButtonIndex));
  ActivateModeButton(MapToolPointer);
end;

{$F-}
procedure DeactivateMappedModeButton(ModeIndex: Word);
begin
  DeactivateModeButton(ModeDeactivationButtonIndices[ModeIndex]);
  if ModeDeactivationButtonIndices[ModeIndex] = 21 then
    TForm(MAP.SabotageFormPtr).Hide;
  if TControl(MAP.BuildMenuFormPtr).Visible then
    BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
end;
{$F+}

procedure HandleModeButtonClick;
begin
  BAUMENU.UpdateHoveredMainMenuItem;
  ToggleSelectedModeButton;
end;

procedure ToggleSelectedModeButton;
begin
{$IFDEF MULTIPLAYER}
  if LanMatch and (MAP.MainMenuItemIndex = 0) then
  begin
    LANGAME.SaveOrExplain;
    Exit;
  end;
  if LanMatch and (MAP.MainMenuItemIndex = 1) then
  begin
    if MAP.LocaleMode = MAP.LocaleGerman then GFX.DrawStatusText('LAN-Spiele haben keine Pause')
    else GFX.DrawStatusText('LAN games have no pause');
    DATEN.StatusMessageTicks := 30;
    Exit;
  end;
{$ENDIF}
  if MAP.MainMenuItemIndex <> BAUMENU.NoMainMenuItem then
  begin
    PlaySoundEffect(SoundButtonMid);
    if MAP.ModeButtonStates[ShortInt(MAP.MainMenuItemIndex)] = 1 then
    begin
      DeactivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      case ShortInt(MAP.MainMenuItemIndex) of
        0: TForm(MAP.FileMenuState.FormPtr).Hide;
        1: PAUSE.TPauseform(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]).ClosePauseWindow;
        2: OPTIONEN.TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;
        3: MONITOR.CloseNewsMonitor;
        4: GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).CloseFinanceWindow;
        5: UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).CloseOverviewWindow;
        6: RestoreBuildOrDefaultMode;
        7: RestoreBuildOrDefaultMode;
        8: RestoreBuildOrDefaultMode;
        9: RestoreBuildOrDefaultMode;
        10: RestoreBuildOrDefaultMode;
        11: RestoreBuildOrDefaultMode;
        12: RestoreBuildOrDefaultMode;
        13: RestoreBuildOrDefaultMode;
        14: RestoreBuildOrDefaultMode;
        15: RestoreBuildOrDefaultMode;
        16: RestoreBuildOrDefaultMode;
        17:
          begin
            RestoreBuildOrDefaultMode;
            MAP.DragPreviewActiveFlag := 0;
          end;
        18: RestoreBuildOrDefaultMode;
        19: RestoreBuildOrDefaultMode;
        20: RestoreBuildOrDefaultMode;
        21:
          begin
            TForm(MAP.SabotageFormPtr).Hide;
            RestoreBuildOrDefaultMode;
          end;
        22:
          begin
            ActivateModeButton(MapToolPointer);
            MAP.ActiveMapToolMode := MapToolPointer;
          end;
      end;
    end
    else
    begin
      ActivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      if (ShortInt(MAP.MainMenuItemIndex) >= 6) and (ShortInt(MAP.MainMenuItemIndex) <= 22) then
        DeactivateMappedModeButton(MAP.ActiveMapToolMode);
      case ShortInt(MAP.MainMenuItemIndex) of
        ModeButtonFileMenu: TForm(MAP.FileMenuState.FormPtr).Show;
        ModeButtonPause:
          begin
            MAP.MapWorkspacePointers[MAP.PauseWindowSlot] := Pointer(PAUSE.TPauseform.Create(Application));
            PAUSE.TPauseform(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]).ShowPauseWindow;
          end;
        ModeButtonOptions:
          begin
            MAP.OptionsFormSlot.FormPtr := Pointer(OPTIONEN.TOptionenform.Create(Application));
            OPTIONEN.TOptionenform(MAP.OptionsFormSlot.FormPtr).ShowOptionsWindow;
          end;
        ModeButtonNewsMonitor:
          begin
            MAP.NewsCenterOnEvent := 0;
            MONITOR.ShowNewsEntry(MAP.SelectedNewsIndex);
          end;
        ModeButtonFinances: GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).OpenFinanceView(0);
        ModeButtonOverviewMap: UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).ActivateOverviewWindow;
        MapToolRaiseTerrain: MAP.ActiveMapToolMode := MapToolRaiseTerrain;
        MapToolLowerTerrain: MAP.ActiveMapToolMode := MapToolLowerTerrain;
        MapToolDemolish: MAP.ActiveMapToolMode := MapToolDemolish;
        9:
          begin
            MAP.ActiveMapToolMode := 9;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        10:
          begin
            MAP.ActiveMapToolMode := 10;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        11:
          begin
            MAP.ActiveMapToolMode := 11;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        12:
          begin
            MAP.ActiveMapToolMode := 12;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        13:
          begin
            MAP.ActiveMapToolMode := 13;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        14:
          begin
            MAP.ActiveMapToolMode := 14;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        15:
          begin
            MAP.ActiveMapToolMode := 15;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        MapToolConstructionLine:
          begin
            MAP.ActiveMapToolMode := MapToolConstructionLine;
            MAP.DragPreviewStartX := MAP.HoveredTileX;
            MAP.DragPreviewStartY := MAP.HoveredTileY;
            MAP.DragPreviewEnd.X := MAP.HoveredTileX;
            MAP.DragPreviewEnd.Y := MAP.HoveredTileY;
            MAP.SelectedConstructionKindWord := 1;
          end;
        17:
          begin
            MAP.ActiveMapToolMode := 17;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        18:
          begin
            MAP.ActiveMapToolMode := 18;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        19:
          begin
            MAP.ActiveMapToolMode := 19;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        20:
          begin
            MAP.ActiveMapToolMode := 20;
            BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ShowBuildMenuForActiveTool;
          end;
        MapToolSabotage:
          begin
            MAP.ActiveMapToolMode := MapToolSabotage;
            TForm(MAP.SabotageFormPtr).Show;
          end;
        MapToolPointer: MAP.ActiveMapToolMode := MapToolPointer;
      end;
    end;
  end;
end;

procedure ResetModeButtonStates;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 23 do MAP.ModeButtonStates[ButtonIndex] := 0;
  MAP.ModeButtonStates[MapToolPointer] := 1;
end;

procedure WriteModeButtonStates(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.ModeButtonStates, SizeOf(MAP.ModeButtonStates));
  {$I+}
end;

procedure ReadModeButtonStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.ModeButtonStates, SizeOf(MAP.ModeButtonStates));
  {$I+}
end;

procedure WriteStateHook(var StateFile: file);
begin
end;

procedure ReadStateHook(var StateFile: file);
begin
end;
end.
