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
uses MPLAYER, CONTROLS, FORMS, SYSUTILS, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM,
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
type
  PByteValue = ^Byte;
var
  DataFile: Text;
  C: Char;
  EntryIndex, ColumnIndex: Integer;
  DecayIndex: ShortInt;
begin
  {$I-}
  AssignFile(DataFile, MAP.GameDataDirectory+'MoDatyp.dat');
  Reset(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile, C);
  case C of
    'E':MAP.LocaleMode := 2;
    'A':MAP.LocaleMode := 1;
    'F':MAP.LocaleMode := 3;
  else MAP.LocaleMode := 0;
  end;
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.CoarseMapEffectExtent);
  ReadLn(DataFile);
  ReadLn(DataFile, PByteValue(@MAP.StructureOverviewPadding)^);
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
  TSessionPath = string[144];
  PSessionPath = ^TSessionPath;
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
  AssignFile(DataFile, PSessionPath(@MAP.TextFilesDirectory)^+'MoDatyp.txt');
  Reset(DataFile);
  ReadLn(DataFile);
  for EntryIndex := 0 to 7 do
    ReadLn(DataFile, PAdvertisingCaptions(MAP.WindowUiState.AdvertisingCaptionsPtr)^[EntryIndex]);
  ReadLn(DataFile);
  for EntryIndex := 0 to 5 do
    ReadLn(DataFile, PRenovationCaptions(MAP.WindowUiState.RenovationCaptionsPtr)^[EntryIndex]);
  CloseFile(DataFile);
  AssignFile(DataFile, PSessionPath(@MAP.TextFilesDirectory)^+'Namen.txt');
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
  until Line='';
  NameCount := EntryIndex-1;
  CloseFile(DataFile);
  Step := PlayerNameSelectionStrides[Random(10)];
  EntryIndex := Random(NameCount);
  for ActorIndex := 2 to 8 do
  begin
    TileOwnerDisplayNames[ActorIndex] := Names[EntryIndex];
    EntryIndex := (EntryIndex+Step) mod NameCount;
  end;
  for EntryIndex := 0 to 7 do PlayerNames[EntryIndex] := TileOwnerDisplayNames[EntryIndex+1];
  {$I+}
end;

type
  PPointerSlot = ^Pointer;

procedure InitializeEconomyAndWindowTable;
begin
  GetMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  GetMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  GetMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
  LoadEconomyModelData;
  LoadEconomyLabelsAndPlayerNames;
  MAP.WindowUiState.References[0] := MAP.AuctionDecisions.FormPtr;
  MAP.WindowUiState.References[1] := PPointerSlot(@MAP.BuildMenuFormPtr)^;
  MAP.WindowUiState.References[2] := PPointerSlot(@MAP.FileMenuState.FormPtr)^;
  MAP.WindowUiState.References[3] := PPointerSlot(@MAP.EndFormPtr)^;
  MAP.WindowUiState.References[4] := PPointerSlot(@MAP.FinanceMenuFormPtr)^;
  MAP.WindowUiState.References[5] := MAP.ContextHintFormSlot.FormPointer;
  MAP.WindowUiState.References[6] := PPointerSlot(@MAP.HighscoreFormPtr)^;
  MAP.WindowUiState.References[7] := PPointerSlot(@MAP.InfoBoxFormPtr)^;
  MAP.WindowUiState.References[8] := PPointerSlot(@MAP.CompassFormPtr)^;
  MAP.WindowUiState.References[9] := PPointerSlot(@MAP.MonitorFormPtr)^;
  MAP.WindowUiState.References[10] := nil;
  MAP.WindowUiState.References[11] := nil;
  MAP.WindowUiState.References[12] := PPointerSlot(@MAP.SabotageWindowStorage[0])^;
  MAP.WindowUiState.References[13] := PPointerSlot(@MAP.MainScreenFormPtr)^;
  MAP.WindowUiState.References[14] := MAP.EndingFormPtr;
  MAP.WindowUiState.References[15] := PPointerSlot(@MAP.MenuWindowOffset)^;
  MAP.WindowUiState.References[16] := PPointerSlot(@MAP.OverviewMapFormPtr)^;
end;

procedure FreeEconomyModelBuffers;
begin
  FreeMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  FreeMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  FreeMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
end;

{$F-}
procedure WriteWindowStates(var StateFile: file);
type
  TWindowStateView = packed record
    Pad: array[0..29] of Byte;
    Left, Top, Width, Height: Integer;
    Pad26: array[0..2] of Byte;
    Visible, Enabled: Byte;
  end;
  PWindowStateView = ^TWindowStateView;
  TWindowStateTable = array[0..16] of PWindowStateView;
  PWindowStateTable = ^TWindowStateTable;
var
  WindowIndex: ShortInt;
  GeometryValue: Integer;
  SavedFlag: Byte;
begin
  for WindowIndex := 0 to 16 do
    if WindowIndex <> 2 then
    begin
      with PWindowStateTable(@MAP.WindowUiState.References)^[WindowIndex]^ do
      begin
        GeometryValue := 0;
        SavedFlag := 0;
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Top;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Left;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Width;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Height;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then SavedFlag := Visible;
        {$I-} BlockWrite(StateFile, SavedFlag, 1); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then SavedFlag := Enabled;
        {$I-} BlockWrite(StateFile, SavedFlag, 1); {$I+}
      end;
    end;
end;

procedure RestoreWindowStates(var StateFile: file);
type
  TStateWindows = array[0..16] of TForm;
  PStateWindows = ^TStateWindows;
  PWindowPointer = ^Pointer;
var
  WindowIndex: ShortInt;
  SavedFlag: Byte;
  GeometryValue: Integer;
  UnusedFramePointer: Pointer;
begin
  for WindowIndex := 0 to 16 do
    if WindowIndex <> 2 then
    begin
      with PStateWindows(@MAP.WindowUiState.References)^[WindowIndex] do
      begin
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Top := GeometryValue;
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Left := GeometryValue;
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Width := GeometryValue;
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Height := GeometryValue;
        if (WindowIndex <> 11) and (WindowIndex <> 10) then
        begin
          Top := GFX.MinInt32(LongInt(Top), LongInt(Integer(MAP.DisplayHeight))-
              GFX.MaxInt32(LongInt(Height), 16));
          Left := GFX.MinInt32(LongInt(Left), LongInt(Integer(MAP.DisplayWidth)-Width));
        end;
        {$I-} BlockRead(StateFile, SavedFlag, 1); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then
          if (SavedFlag <> 0) and (WindowIndex <> 2) and (WindowIndex <> 9) and (WindowIndex <> 15) then Show
          else if WindowIndex = 15 then
          begin
            if Visible then
            begin
              UBERMENU.HideMenu(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
              UBERMENU.ReleaseMenuResources(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
            end;
          end
          else if WindowIndex = 9 then
            if Visible then MONITOR.CloseNewsMonitor;
        {$I-} BlockRead(StateFile, SavedFlag, 1); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then Enabled := Boolean(SavedFlag);
      end;
    end;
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
  BlockWrite(StateFile, MAP.StructureOverviewPadding, 1);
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
  BlockWrite(StateFile, MAP.EconomyModelState.CategoryCosts^, SizeOf(MAP.TAICategoryCostTable));
  BlockWrite(StateFile, MAP.WindowUiStateStorage, SizeOf(MAP.WindowUiState.EnabledStates));
  {$I+}
  WriteWindowStates(StateFile);
end;

procedure ReadEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockRead(StateFile, DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex], 1);
  BlockRead(StateFile, DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex], 1);
  BlockRead(StateFile, RenovationPeriods, 8);
  BlockRead(StateFile, MAP.CoarseMapEffectExtent, 1);
  BlockRead(StateFile, MAP.StructureOverviewPadding, 1);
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
  BlockRead(StateFile, MAP.EconomyModelState.CategoryCosts^, SizeOf(MAP.TAICategoryCostTable));
  BlockRead(StateFile, MAP.WindowUiStateStorage, SizeOf(MAP.WindowUiState.EnabledStates));
  {$I+}
  RestoreWindowStates(StateFile);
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
    else DARSTELL.DrawInactiveModeButtons(ButtonIndex);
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
    if BAUMENU.PBuildMenuState(MAP.BuildMenuFormPtr)^.ActiveToolLayoutShown <> 0 then
    begin
      MAP.ActiveMapToolMode := 22;
      ActivateModeButton(22);
      BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else
    begin
      BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
      ActivateMappedModeButton(MAP.ActiveMapToolMode);
    end;
  end
  else
  begin
    MAP.ActiveMapToolMode := 22;
    ActivateModeButton(22);
  end;
  MAP.DragPreviewActiveFlag := 0;
end;

procedure DeactivateModeAndSelectDefault(PreviousButtonIndex: Byte);
begin
  MAP.ActiveMapToolMode := 22;
  DeactivateModeButton(ShortInt(PreviousButtonIndex));
  ActivateModeButton(22);
end;

{$F-}
procedure DeactivateMappedModeButton(ModeIndex: Word);
begin
  DeactivateModeButton(ModeDeactivationButtonIndices[ModeIndex]);
  if ModeDeactivationButtonIndices[ModeIndex] = 21 then
    TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Hide;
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
  if MAP.MainMenuItemIndex <> 23 then
  begin
    {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(9);
    if MAP.ModeButtonStates[ShortInt(MAP.MainMenuItemIndex)] = 1 then
    begin
      DeactivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      case ShortInt(MAP.MainMenuItemIndex) of
        0: TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        1: PAUSE.ClosePauseWindow(@MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^);
        2: OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).CloseOptionsWindow;
        3: MONITOR.CloseNewsMonitor;
        4: GELDMENU.CloseFinanceWindow(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
        5: UEMAP2.CloseOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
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
            TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Hide;
            RestoreBuildOrDefaultMode;
          end;
        22:
          begin
            ActivateModeButton(22);
            MAP.ActiveMapToolMode := 22;
          end;
      end;
    end
    else
    begin
      ActivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      if (ShortInt(MAP.MainMenuItemIndex) >= 6) and (ShortInt(MAP.MainMenuItemIndex) <= 22) then
        DeactivateMappedModeButton(MAP.ActiveMapToolMode);
      case ShortInt(MAP.MainMenuItemIndex) of
        0: TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Show;
        1:
          begin
            MAP.MapWorkspacePointers[MAP.PauseWindowSlot] := Pointer(PAUSE.TPauseform.Create(Application));
            PAUSE.ShowPauseWindow(@Byte(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^));
          end;
        2:
          begin
            PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^ := Pointer(OPTIONEN.TOptionenform.Create(Application));
            OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).ShowOptionsWindow;
          end;
        3:
          begin
            MAP.NewsCenterOnEvent := 0;
            MONITOR.ShowNewsEntry(MAP.SelectedNewsIndex);
          end;
        4: GELDMENU.OpenFinanceView(0, GELDMENU.PFinanceInteractionView(MAP.FinanceMenuFormPtr)^);
        5: UEMAP2.ActivateOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
        6: MAP.ActiveMapToolMode := 6;
        7: MAP.ActiveMapToolMode := 7;
        8: MAP.ActiveMapToolMode := 8;
        9:
          begin
            MAP.ActiveMapToolMode := 9;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        10:
          begin
            MAP.ActiveMapToolMode := 10;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        11:
          begin
            MAP.ActiveMapToolMode := 11;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        12:
          begin
            MAP.ActiveMapToolMode := 12;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        13:
          begin
            MAP.ActiveMapToolMode := 13;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        14:
          begin
            MAP.ActiveMapToolMode := 14;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        15:
          begin
            MAP.ActiveMapToolMode := 15;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        16:
          begin
            MAP.ActiveMapToolMode := 16;
            MAP.DragPreviewStartX := MAP.HoveredTileX;
            MAP.DragPreviewStartY := MAP.HoveredTileY;
            MAP.DragPreviewEnd.X := MAP.HoveredTileX;
            MAP.DragPreviewEnd.Y := MAP.HoveredTileY;
            MAP.SelectedConstructionKindWord := 1;
          end;
        17:
          begin
            MAP.ActiveMapToolMode := 17;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        18:
          begin
            MAP.ActiveMapToolMode := 18;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        19:
          begin
            MAP.ActiveMapToolMode := 19;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        20:
          begin
            MAP.ActiveMapToolMode := 20;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        21:
          begin
            MAP.ActiveMapToolMode := 21;
            TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Show;
          end;
        22: MAP.ActiveMapToolMode := 22;
      end;
    end;
  end;
end;

procedure ResetModeButtonStates;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 23 do MAP.ModeButtonStates[ButtonIndex] := 0;
  MAP.ModeButtonStates[22] := 1;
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
