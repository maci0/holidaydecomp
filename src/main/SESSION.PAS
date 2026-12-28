unit SESSION;
{ Shared economy model setup and window geometry state persistence. }
{$F+}
interface
procedure LoadEconomyLabelsAndPlayerNames;
procedure InitializeEconomyAndWindowTable;
procedure FreeEconomyModelBuffers;
procedure WriteEconomyAndWindowStates(var StateFile: file);
procedure ReadEconomyAndWindowStates(var StateFile: file);
procedure ResetSessionFlags;

implementation
{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  Controls, Forms, SysUtils, MODEBAR, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM,
  ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND,
  MAP, UEMAP2, UIBASE;
{$ELSE}
uses Controls, Forms, SysUtils, BACKGROU, DUMMY, ABRECHNE, DATEN, MODEBAR, TIMEEVNT, BAUMENU,
  SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START,
  LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM,
  SOUND, WAVEFX, MAP, UEMAP2, UIBASE;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x000023ed }
{ ADDRESS: ERWEITERT 0x000023ed }
{ ADDRESS: MAIN 0x0002000e }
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
{$IFNDEF PLUS}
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

{ ADDRESS: ENGLISH 0x000027f3 }
{ ADDRESS: ERWEITERT 0x000027f3 }
{ ADDRESS: MAIN 0x00020414 }
procedure LoadEconomyLabelsAndPlayerNames;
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
    ReadLn(DataFile, MAP.WindowUiState.AdvertisingCaptionsPtr^[EntryIndex]);
  ReadLn(DataFile);
  for EntryIndex := 0 to 5 do
    ReadLn(DataFile, MAP.WindowUiState.RenovationCaptionsPtr^[EntryIndex]);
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

{ ADDRESS: ENGLISH 0x00002a29 }
{ ADDRESS: ERWEITERT 0x00002a29 }
{ ADDRESS: MAIN 0x0002064a }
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

{ ADDRESS: ENGLISH 0x00002b44 }
{ ADDRESS: ERWEITERT 0x00002b44 }
{ ADDRESS: MAIN 0x00020765 }
procedure FreeEconomyModelBuffers;
begin
  FreeMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  FreeMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  FreeMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
end;

{$IFDEF PLUS}
const
  ScaledWindows = [WindowIndexAuction, WindowIndexBuildMenu, WindowIndexEndMenu..WindowIndexMonitor,
    WindowIndexSabotage, WindowIndexMenu, WindowIndexOverviewMap];
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x00002b78 }
{ ADDRESS: ERWEITERT 0x00002b78 }
{ ADDRESS: MAIN 0x00020799 }
procedure WriteWindowStates(var StateFile: file);
var
  WindowIndex: ShortInt;
  GeometryValue: Integer;
  SavedFlag: Byte;
begin
  {$I-}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if WindowIndex <> WindowIndexFileMenu then
      with PWindowStateTable(@MAP.WindowUiState.References)^[WindowIndex]{$IFNDEF WIN32}^{$ENDIF} do
      begin
        GeometryValue := 0;
        SavedFlag := 0;
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Top;
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Left;
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Width;
{$IFDEF PLUS}
        if WindowIndex = WindowIndexMainScreen then GeometryValue := 640;
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue div UIScale;
{$ENDIF}
        BlockWrite(StateFile, GeometryValue, 2);
        if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then GeometryValue := Height;
{$IFDEF PLUS}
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

{ ADDRESS: ENGLISH 0x00002cb6 }
{ ADDRESS: ERWEITERT 0x00002cb6 }
{ ADDRESS: MAIN 0x000208d7 }
procedure RestoreWindowStates(var StateFile: file);
var
  WindowIndex: ShortInt;
  SavedFlag: Byte;
  GeometryValue: SmallInt;
  UnusedFramePointer: Pointer;
{$IFDEF PLUS}
  RestoreGeometry: Boolean;
{$ENDIF}
begin
  {$I-}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if WindowIndex <> WindowIndexFileMenu then
      with PStateWindows(@MAP.WindowUiState.References)^[WindowIndex] do
      begin
{$IFDEF PLUS}
        RestoreGeometry := (WindowIndex <> WindowIndexMainScreen) and
          not (WindowIndex in WindowGeometryRestoreExclusions);
{$ENDIF}
        BlockRead(StateFile, GeometryValue, 2);
        if {$IFDEF PLUS}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Top := GeometryValue;
        BlockRead(StateFile, GeometryValue, 2);
        if {$IFDEF PLUS}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Left := GeometryValue;
        BlockRead(StateFile, GeometryValue, 2);
{$IFDEF PLUS}
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue * UIScale;
{$ENDIF}
        if {$IFDEF PLUS}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
          Width := GeometryValue;
        BlockRead(StateFile, GeometryValue, 2);
{$IFDEF PLUS}
        if WindowIndex in ScaledWindows then GeometryValue := GeometryValue * UIScale;
{$ENDIF}
        if {$IFDEF PLUS}RestoreGeometry{$ELSE}not (WindowIndex in WindowGeometryRestoreExclusions){$ENDIF} then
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

{ ADDRESS: ENGLISH 0x00002ee1 }
{ ADDRESS: ERWEITERT 0x00002ee1 }
{ ADDRESS: MAIN 0x00020b02 }
procedure WriteEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockWrite(StateFile, ActorCountBytes[ComputerOpponentCountIndex], 1);
  BlockWrite(StateFile, ActorCountBytes[LastConfiguredActorIndex], 1);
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

{ ADDRESS: ENGLISH 0x0000312b }
{ ADDRESS: ERWEITERT 0x0000312b }
{ ADDRESS: MAIN 0x00020d4c }
procedure ReadEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockRead(StateFile, ActorCountBytes[ComputerOpponentCountIndex], 1);
  BlockRead(StateFile, ActorCountBytes[LastConfiguredActorIndex], 1);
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

{ ADDRESS: ENGLISH 0x00003375 }
{ ADDRESS: ERWEITERT 0x00003375 }
{ ADDRESS: MAIN 0x00020f96 }
procedure ResetSessionFlags;
begin
  RenovationPeriods[0] := 0;
  PlayerRatingPenaltyFlag := 0;
  MapOrientationSetFlag := 0;
end;

end.
