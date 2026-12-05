unit SESSION;
{$F+}
interface
procedure LoadEconomyLabelsAndPlayerNames;
procedure InitializeEconomyAndWindowTable;
procedure FreeEconomyModelBuffers;
procedure WriteEconomyAndWindowStates(var StateFile:file);
procedure ReadEconomyAndWindowStates(var StateFile:file);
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
 PByteValue=^Byte;
 TGrid=array[0..9,0..9]of Integer;
 PGrid=^TGrid;
var F:Text;C:Char;I,J:Integer;K:ShortInt;
begin
 {$I-}
 AssignFile(F,MAP.GameDataDirectory+'MoDatyp.dat');
 Reset(F);
 ReadLn(F);
 ReadLn(F,C);
 case C of
  'E':MAP.LocaleMode:=2;
  'A':MAP.LocaleMode:=1;
  'F':MAP.LocaleMode:=3;
 else MAP.LocaleMode:=0;
 end;
 ReadLn(F);
 ReadLn(F,MAP.CoarseMapEffectExtent);
 ReadLn(F);
 ReadLn(F,PByteValue(@MAP.StructureOverviewPadding)^);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.RepairCostFactor);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.CompanyChargeMultiplier);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.AILoanStep);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.LoanLimit);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.LoanChargeFactor);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.InitialFunds);
 ReadLn(F);
 ReadLn(F,MAP.TerrainRaiseToOneCost);
 ReadLn(F);
 ReadLn(F,MAP.TerrainRaiseAboveOneCost);
 ReadLn(F);
 ReadLn(F,MAP.TerrainLowerToZeroCost);
 ReadLn(F);
 ReadLn(F,MAP.TerrainLowerAboveZeroCost);
 ReadLn(F);
 ReadLn(F,MAP.ConstructionCosts.DemolitionPerTile);
 ReadLn(F);
 ReadLn(F,MAP.ConstructionCosts.LinePlacementPerTile);
 ReadLn(F);
 ReadLn(F,MAP.TerrainEditKind12RemovalCost);
 ReadLn(F);
 ReadLn(F,MAP.EconomyStatistics.UnevenGroundCost);
 ReadLn(F);
 ReadLn(F,MAP.EconomyStatistics.FixedCharge);
 ReadLn(F);
 ReadLn(F,MAP.EconomyStatistics.StatisticsDivisor);
 ReadLn(F);
 for I:=0 to 9 do
 begin
  for J:=0 to 9 do Read(F,PGrid(MAP.EconomyStatistics.StatisticsMatrix)^[I,J]);
  ReadLn(F);
 end;
 ReadLn(F);
 ReadLn(F,MAP.EconomyModelState.RoadConnectionDivisor);
 ReadLn(F);
 for I:=-1 to 4 do Read(F,MAP.EconomyModelState.RoadConnectionConversions[I]);
 ReadLn(F);
 ReadLn(F);
 for K:=0 to 2 do Read(F,MAP.EconomyModelState.DecayProbabilities[K]);
 ReadLn(F);
 CloseFile(F);
 {$I+}
end;
{$F+}

procedure LoadEconomyLabelsAndPlayerNames;
type
 TSessionPath=string[144];PSessionPath=^TSessionPath;
 TSessionNames=array[0..0]of string[20];PSessionNames=^TSessionNames;
 PPointerSlot=^Pointer;
var F:Text;I,N:Integer;Names:array[0..50]of string[12];Line:string;J,Step:Integer;
begin
 {$I-}
 AssignFile(F,PSessionPath(@MAP.TextFilesDirectory)^+'MoDatyp.txt');
 Reset(F);
 ReadLn(F);
 for I:=0 to 7 do
  ReadLn(F,PSessionNames(MAP.WindowUiState.AdvertisingCaptionsPtr)^[I]);
 ReadLn(F);
 for I:=0 to 5 do
  ReadLn(F,PSessionNames(MAP.WindowUiState.RenovationCaptionsPtr)^[I]);
 CloseFile(F);
 AssignFile(F,PSessionPath(@MAP.TextFilesDirectory)^+'Namen.txt');
 Reset(F);
 ReadLn(F,Line);
 TileOwnerDisplayNames[0]:=Line;
 ReadLn(F,Line);
 TileOwnerDisplayNames[1]:=Line;
 I:=0;
 repeat
  ReadLn(F,Line);
  Names[I]:=Line;
  Inc(I);
 until Line='';
 N:=I-1;
 CloseFile(F);
 Step:=PlayerNameSelectionStrides[Random(10)];
 I:=Random(N);
 for J:=2 to 8 do
 begin
  TileOwnerDisplayNames[J]:=Names[I];
  I:=(I+Step)mod N;
 end;
 for I:=0 to 7 do PlayerNames[I]:=TileOwnerDisplayNames[I+1];
 {$I+}
end;

procedure InitializeEconomyAndWindowTable;
type
 PPointerSlot=^Pointer;
 TStatisticsMatrix = array[0..9, 0..9] of SmallInt;
 TAdvertisingCaptions = array[0..7] of String[20];
 TRenovationCaptions = array[0..5] of String[20];
begin
 GetMem(MAP.EconomyStatistics.StatisticsMatrix,SizeOf(TStatisticsMatrix));
 GetMem(MAP.WindowUiState.AdvertisingCaptionsPtr,SizeOf(TAdvertisingCaptions));
 GetMem(MAP.WindowUiState.RenovationCaptionsPtr,SizeOf(TRenovationCaptions));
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
type
  PPointerSlot = ^Pointer;
  TStatisticsMatrix = array[0..9, 0..9] of SmallInt;
  TAdvertisingCaptions = array[0..7] of String[20];
  TRenovationCaptions = array[0..5] of String[20];
begin
  FreeMem(MAP.EconomyStatistics.StatisticsMatrix, SizeOf(TStatisticsMatrix));
  FreeMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(TAdvertisingCaptions));
  FreeMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(TRenovationCaptions));
end;

{$F-}
procedure WriteWindowStates(var StateFile:file);
type TWindowStateView=packed record
 Pad:array[0..29]of Byte;
 Left,Top,Width,Height:Integer;
 Pad26:array[0..2]of Byte;
 Visible,Enabled:Byte;
 end;PWindowStateView=^TWindowStateView;
 TWindowStateTable=array[0..16]of PWindowStateView;PWindowStateTable=^TWindowStateTable;
var WindowIndex:ShortInt;GeometryValue:Integer;SavedFlag:Byte;
begin
 for WindowIndex:=0 to 16 do
  if WindowIndex<>2 then
  begin
   with PWindowStateTable(@MAP.WindowUiState.References)^[WindowIndex]^ do
   begin
   GeometryValue:=0;SavedFlag:=0;
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Top;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Left;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Width;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Height;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then SavedFlag:=Visible;
   {$I-} BlockWrite(StateFile,SavedFlag,1); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then SavedFlag:=Enabled;
   {$I-} BlockWrite(StateFile,SavedFlag,1); {$I+}
   end;
  end;
end;
{$F+}

{$F-}
procedure RestoreWindowStates(var StateFile:file);
type
 TStateWindows=array[0..16]of TForm;PStateWindows=^TStateWindows;
 PWindowPointer=^Pointer;
var WindowIndex:ShortInt;SavedFlag:Byte;GeometryValue:Integer;UnusedSlot:Pointer;
begin
 for WindowIndex:=0 to 16 do
  if WindowIndex<>2 then
  begin
   with PStateWindows(@MAP.WindowUiState.References)^[WindowIndex] do
   begin
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Top:=GeometryValue;
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Left:=GeometryValue;
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Width:=GeometryValue;
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Height:=GeometryValue;
   if(WindowIndex<>11)and(WindowIndex<>10)then
   begin
    Top:=GFX.MinInt32(LongInt(Top),LongInt(Integer(MAP.DisplayHeight))-
      GFX.MaxInt32(LongInt(Height),16));
    Left:=GFX.MinInt32(LongInt(Left),LongInt(Integer(MAP.DisplayWidth)-Width));
   end;
   {$I-} BlockRead(StateFile,SavedFlag,1); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then
    if(SavedFlag<>0)and(WindowIndex<>2)and(WindowIndex<>9)and(WindowIndex<>15)then Show
    else if WindowIndex=15 then
    begin
     if Visible then
     begin
      UBERMENU.HideMenu(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
      UBERMENU.ReleaseMenuResources(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
     end;
    end
    else if WindowIndex=9 then
     if Visible then MONITOR.CloseNewsMonitor;
   {$I-} BlockRead(StateFile,SavedFlag,1); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then Enabled:=Boolean(SavedFlag);
   end;
  end;
end;
{$F+}

procedure WriteEconomyAndWindowStates(var StateFile:file);
type
 PPointerSlot=^Pointer;
 TStatisticsMatrix=array[0..9,0..9]of SmallInt;
 TConstructionActorValues=array[2..8,0..12]of LongInt;
begin
 {$I-}
 BlockWrite(StateFile,PlayerRatingPenaltyFlag,1);
 BlockWrite(StateFile,DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex],1);
 BlockWrite(StateFile,DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex],1);
 BlockWrite(StateFile,UnresolvedEconomySaveBytes,8);
 BlockWrite(StateFile,MAP.CoarseMapEffectExtent,1);
 BlockWrite(StateFile,MAP.StructureOverviewPadding,1);
 BlockWrite(StateFile,MAP.FinanceTerms.RepairCostFactor,4);
 BlockWrite(StateFile,MAP.FinanceTerms.CompanyChargeMultiplier,4);
 BlockWrite(StateFile,MAP.FinanceTerms.AILoanStep,4);
 BlockWrite(StateFile,MAP.FinanceTerms.LoanLimit,4);
 BlockWrite(StateFile,MAP.FinanceTerms.LoanChargeFactor,4);
 BlockWrite(StateFile,MAP.FinanceTerms.InitialFunds,4);
 BlockWrite(StateFile,MAP.TerrainRaiseToOneCost,4);
 BlockWrite(StateFile,MAP.TerrainRaiseAboveOneCost,4);
 BlockWrite(StateFile,MAP.TerrainLowerToZeroCost,4);
 BlockWrite(StateFile,MAP.TerrainLowerAboveZeroCost,4);
 BlockWrite(StateFile,MAP.ConstructionCosts.DemolitionPerTile,4);
 BlockWrite(StateFile,MAP.TerrainEditKind12RemovalCost,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.UnevenGroundCost,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.FixedCharge,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.StatisticsDivisor,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.StatisticsMatrix^,SizeOf(TStatisticsMatrix));
 BlockWrite(StateFile,MAP.EconomyModelState.RoadConnectionDivisor,1);
 BlockWrite(StateFile,MAP.EconomyModelState.RoadConnectionConversions,6);
 BlockWrite(StateFile,MAP.EconomyModelState.DecayProbabilities,3);
 BlockWrite(StateFile,PPointerSlot(@MAP.AICategoryCosts.Table)^^,SizeOf(TConstructionActorValues));
 BlockWrite(StateFile,MAP.WindowUiStateStorage,SizeOf(MAP.WindowUiState.EnabledStates));
 {$I+}
 WriteWindowStates(StateFile);
end;

procedure ReadEconomyAndWindowStates(var StateFile:file);
type
 PPointerSlot=^Pointer;
 TStatisticsMatrix=array[0..9,0..9]of SmallInt;
 TConstructionActorValues=array[2..8,0..12]of LongInt;
begin
 {$I-}
 BlockRead(StateFile,PlayerRatingPenaltyFlag,1);
 BlockRead(StateFile,DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex],1);
 BlockRead(StateFile,DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex],1);
 BlockRead(StateFile,UnresolvedEconomySaveBytes,8);
 BlockRead(StateFile,MAP.CoarseMapEffectExtent,1);
 BlockRead(StateFile,MAP.StructureOverviewPadding,1);
 BlockRead(StateFile,MAP.FinanceTerms.RepairCostFactor,4);
 BlockRead(StateFile,MAP.FinanceTerms.CompanyChargeMultiplier,4);
 BlockRead(StateFile,MAP.FinanceTerms.AILoanStep,4);
 BlockRead(StateFile,MAP.FinanceTerms.LoanLimit,4);
 BlockRead(StateFile,MAP.FinanceTerms.LoanChargeFactor,4);
 BlockRead(StateFile,MAP.FinanceTerms.InitialFunds,4);
 BlockRead(StateFile,MAP.TerrainRaiseToOneCost,4);
 BlockRead(StateFile,MAP.TerrainRaiseAboveOneCost,4);
 BlockRead(StateFile,MAP.TerrainLowerToZeroCost,4);
 BlockRead(StateFile,MAP.TerrainLowerAboveZeroCost,4);
 BlockRead(StateFile,MAP.ConstructionCosts.DemolitionPerTile,4);
 BlockRead(StateFile,MAP.TerrainEditKind12RemovalCost,4);
 BlockRead(StateFile,MAP.EconomyStatistics.UnevenGroundCost,4);
 BlockRead(StateFile,MAP.EconomyStatistics.FixedCharge,4);
 BlockRead(StateFile,MAP.EconomyStatistics.StatisticsDivisor,4);
 BlockRead(StateFile,MAP.EconomyStatistics.StatisticsMatrix^,SizeOf(TStatisticsMatrix));
 BlockRead(StateFile,MAP.EconomyModelState.RoadConnectionDivisor,1);
 BlockRead(StateFile,MAP.EconomyModelState.RoadConnectionConversions,6);
 BlockRead(StateFile,MAP.EconomyModelState.DecayProbabilities,3);
 BlockRead(StateFile,PPointerSlot(@MAP.AICategoryCosts.Table)^^,SizeOf(TConstructionActorValues));
 BlockRead(StateFile,MAP.WindowUiStateStorage,SizeOf(MAP.WindowUiState.EnabledStates));
 {$I+}
 RestoreWindowStates(StateFile);
end;

procedure ResetSessionFlags;
begin
  UnresolvedEconomySaveBytes[0] := 0;
  PlayerRatingPenaltyFlag := 0;
  MapOrientationSetFlag := 0;
end;

procedure ActivateModeButton;
begin
  MAP.ModeButtonStates[ButtonIndex] := 1;
  RefreshModeButtonBar;
end;

procedure DeactivateModeButton;
begin
  MAP.ModeButtonStates[ButtonIndex] := 0;
  RefreshModeButtonBar;
end;

procedure RefreshModeButtonBar;
var I: ShortInt;
begin
  for I := 0 to 22 do
    if MAP.ModeButtonStates[I] <> 0 then
      DARSTELL.DrawActiveModeButton(I)
    else DARSTELL.DrawInactiveModeButtons(I);
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Refresh;
end;

procedure RedrawModeButtons;
begin
  DARSTELL.DrawInactiveModeButtons(23);
  RefreshModeButtonBar;
end;

{$F-}
procedure SetMappedModeFlag(ModeIndex: Word);
begin
  ActivateModeButton(ModeActivationButtonIndices[ModeIndex]);
end;
{$F+}

procedure RestoreBuildOrDefaultMode;
type
 TBuildMenuStatusByteView=packed record Pad:array[0..509]of Byte;BuildMenuOpenedFlag:Byte;end;
 PBuildMenuStatusByteView=^TBuildMenuStatusByteView;
begin
 if Byte(MAP.ActiveMapToolMode) in [9..15,17..20] then
 begin
   if PBuildMenuStatusByteView(MAP.BuildMenuFormPtr)^.BuildMenuOpenedFlag<>0 then
   begin
    MAP.ActiveMapToolMode:=22;
    ActivateModeButton(22);
    BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
   end
   else
   begin
    BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
    SetMappedModeFlag(MAP.ActiveMapToolMode);
   end;
 end
 else
  begin
   MAP.ActiveMapToolMode:=22;
   ActivateModeButton(22);
  end;
 MAP.DragPreviewActiveFlag:=0;
end;

procedure DeactivateModeAndSelectDefault;
begin
  MAP.ActiveMapToolMode := 22;
  DeactivateModeButton(ShortInt(PreviousButtonIndex));
  ActivateModeButton(22);
end;

{$F-}
procedure DeactivateMappedModeButton(ModeIndex: Word);
type
 PPointerSlot=^Pointer;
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
type
 PPointerSlot=^Pointer;
 TSessionBytes=array[0..0]of Byte;
 PSessionBytes=^TSessionBytes;
 TSessionWordPair=packed record Lo,Hi:Word;end;
 PSessionWordPair=^TSessionWordPair;
begin
 if MAP.MainMenuItemIndex<>23 then
 begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
  if MAP.ModeButtonStates[ShortInt(MAP.MainMenuItemIndex)]=1 then
  begin
   DeactivateModeButton(ShortInt(MAP.MainMenuItemIndex));
   case ShortInt(MAP.MainMenuItemIndex)of
    0:TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
    1:PAUSE.ClosePauseWindow(@MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^);
    2:OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).CloseOptionsWindow;
    3:MONITOR.CloseNewsMonitor;
    4:GELDMENU.CloseFinanceWindow(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    5:UEMAP2.CloseOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    6:RestoreBuildOrDefaultMode;
    7:RestoreBuildOrDefaultMode;
    8:RestoreBuildOrDefaultMode;
    9:RestoreBuildOrDefaultMode;
    10:RestoreBuildOrDefaultMode;
    11:RestoreBuildOrDefaultMode;
    12:RestoreBuildOrDefaultMode;
    13:RestoreBuildOrDefaultMode;
    14:RestoreBuildOrDefaultMode;
    15:RestoreBuildOrDefaultMode;
    16:RestoreBuildOrDefaultMode;
    17:begin RestoreBuildOrDefaultMode;
MAP.DragPreviewActiveFlag:=0;
end;
    18:RestoreBuildOrDefaultMode;
    19:RestoreBuildOrDefaultMode;
    20:RestoreBuildOrDefaultMode;
    21:begin TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Hide;
RestoreBuildOrDefaultMode;
end;
    22:begin ActivateModeButton(22);
MAP.ActiveMapToolMode:=22;
end;
   end;
  end
  else
  begin
   ActivateModeButton(ShortInt(MAP.MainMenuItemIndex));
   if (ShortInt(MAP.MainMenuItemIndex)>=6)and(ShortInt(MAP.MainMenuItemIndex)<=22)then DeactivateMappedModeButton(
    MAP.ActiveMapToolMode);
   case ShortInt(MAP.MainMenuItemIndex)of
    0:TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Show;
    1:begin MAP.MapWorkspacePointers[MAP.PauseWindowSlot]:=Pointer(PAUSE.TPauseform.Create(Application));
PAUSE.ShowPauseWindow(@Byte(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^));
end;
    2:begin PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^:=Pointer(OPTIONEN.TOptionenform.Create(Application));
OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).ShowOptionsWindow;
end;
    3:begin MAP.NewsCenterOnEvent:=0;
MONITOR.ShowNewsEntry(MAP.SelectedNewsIndex);
end;
    4:GELDMENU.OpenFinanceView(0,GELDMENU.PFinanceInteractionView(MAP.FinanceMenuFormPtr)^);
    5:UEMAP2.ActivateOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    6:MAP.ActiveMapToolMode:=6;
    7:MAP.ActiveMapToolMode:=7;
    8:MAP.ActiveMapToolMode:=8;
    9:begin MAP.ActiveMapToolMode:=9;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    10:begin MAP.ActiveMapToolMode:=10;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    11:begin MAP.ActiveMapToolMode:=11;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    12:begin MAP.ActiveMapToolMode:=12;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    13:begin MAP.ActiveMapToolMode:=13;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    14:begin MAP.ActiveMapToolMode:=14;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    15:begin MAP.ActiveMapToolMode:=15;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    16:begin MAP.ActiveMapToolMode:=16;
MAP.DragPreviewStartX:=MAP.HoveredTileX;
MAP.DragPreviewStartY:=MAP.HoveredTileY;
PSessionWordPair(@MAP.DragPreviewEndCoordBits)^.Lo:=MAP.HoveredTileX;
PSessionWordPair(@MAP.DragPreviewEndCoordBits)^.Hi:=MAP.HoveredTileY;
MAP.SelectedConstructionKindWord:=1;
end;
    17:begin MAP.ActiveMapToolMode:=17;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    18:begin MAP.ActiveMapToolMode:=18;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    19:begin MAP.ActiveMapToolMode:=19;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    20:begin MAP.ActiveMapToolMode:=20;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    21:begin MAP.ActiveMapToolMode:=21;
TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Show;
end;
    22:MAP.ActiveMapToolMode:=22;
   end;
  end;
 end;
end;

procedure ResetModeButtonStates;
var
  I: ShortInt;
begin
  for I := 0 to 23 do MAP.ModeButtonStates[I] := 0;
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

procedure WriteStateHook;
begin
end;

procedure ReadStateHook;
begin
end;











end.
