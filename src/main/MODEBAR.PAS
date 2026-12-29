unit MODEBAR;
{ Main-screen mode-bar button state machine and tool switching. }
{$F+}
interface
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
{$IFDEF EXPANDED}
procedure WriteSessionStateHook(var StateFile: file);
procedure ReadSessionStateHook(var StateFile: file);
{$ENDIF}

implementation
{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANGAME, {$ENDIF}
  Controls, Forms, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, MAPCURS, SCHIRM, ENDE, AUKTION,
  WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, WAVEFX,
  OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND, MAP, UEMAP2, UIBASE;
{$ELSE}
uses Controls, Forms, BACKGROU, DUMMY, ABRECHNE, DATEN, TIMEEVNT, BAUMENU, MAPCURS, SCHIRM, ENDE,
  AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN,
  HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, WAVEFX, MAP,
  UEMAP2, UIBASE;
{$ENDIF}

var
  BuildMenuForm: BAUMENU.TBaumenue absolute MAP.BuildMenuFormPtr;
  MainScreenForm: SCHIRM.THauptschirm absolute MAP.MainScreenFormPtr;
  FinanceMenuForm: GELDMENU.TGeldmenuform absolute MAP.FinanceMenuFormPtr;
  OverviewMapForm: UEMAP2.TUebersichtsmap2 absolute MAP.OverviewMapFormPtr;

{ ADDRESS: ENGLISH 0x00003389 }
{ ADDRESS: ERWEITERT 0x00003389 }
{ ADDRESS: MAIN 0x00022ac7 }
procedure ActivateModeButton(ButtonIndex: ShortInt);
begin
  MAP.ModeButtonStates[ButtonIndex] := 1;
  RefreshModeButtonBar;
end;

{ ADDRESS: ENGLISH 0x000033a0 }
{ ADDRESS: ERWEITERT 0x000033a0 }
{ ADDRESS: MAIN 0x00022ade }
procedure DeactivateModeButton(ButtonIndex: ShortInt);
begin
  MAP.ModeButtonStates[ButtonIndex] := 0;
  RefreshModeButtonBar;
end;

{ ADDRESS: ENGLISH 0x000033b7 }
{ ADDRESS: ERWEITERT 0x000033b7 }
{ ADDRESS: MAIN 0x00022af5 }
procedure RefreshModeButtonBar;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := ModeButtonFileMenu to MapToolPointer do
    if MAP.ModeButtonStates[ButtonIndex] <> 0 then
      DARSTELL.DrawActiveModeButton(ButtonIndex)
    else
      DARSTELL.DrawInactiveModeButtons(ButtonIndex);
  MainScreenForm.ButtonImage.Refresh;
end;

{ ADDRESS: ENGLISH 0x000033fd }
{ ADDRESS: ERWEITERT 0x000033fd }
{ ADDRESS: MAIN 0x00022b3b }
procedure RedrawModeButtons;
begin
  DARSTELL.DrawInactiveModeButtons(DARSTELL.AllModeButtons);
  RefreshModeButtonBar;
end;

{$F-}
{ ADDRESS: ENGLISH 0x0000340e }
{ ADDRESS: ERWEITERT 0x0000340e }
{ ADDRESS: MAIN 0x00022b4c }
procedure ActivateMappedModeButton(ModeIndex: Word);
begin
  ActivateModeButton(ModeActivationButtonIndices[ModeIndex]);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00003422 }
{ ADDRESS: ERWEITERT 0x00003422 }
{ ADDRESS: MAIN 0x00022b60 }
procedure RestoreBuildOrDefaultMode;
begin
  if Byte(MAP.ActiveMapToolMode) in [MAP.MapToolFirstBuild..MAP.MapToolConstructionLine - 1,
    MAP.MapToolConstructionLine + 1..MAP.MapToolLastBuild] then
  begin
    if BuildMenuForm.ActiveToolLayoutShown <> 0 then
    begin
      MAP.ActiveMapToolMode := MapToolPointer;
      ActivateModeButton(MapToolPointer);
      BuildMenuForm.CollapseBuildMenu;
    end
    else
    begin
      BuildMenuForm.ShowBuildMenuForActiveTool;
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

{ ADDRESS: ENGLISH 0x00003486 }
{ ADDRESS: ERWEITERT 0x00003486 }
{ ADDRESS: MAIN 0x00022bc4 }
procedure DeactivateModeAndSelectDefault(PreviousButtonIndex: Byte);
begin
  MAP.ActiveMapToolMode := MapToolPointer;
  DeactivateModeButton(ShortInt(PreviousButtonIndex));
  ActivateModeButton(MapToolPointer);
end;

{$F-}
{ ADDRESS: ENGLISH 0x000034a3 }
{ ADDRESS: ERWEITERT 0x000034a3 }
{ ADDRESS: MAIN 0x00022be1 }
procedure DeactivateMappedModeButton(ModeIndex: Word);
begin
  DeactivateModeButton(ModeDeactivationButtonIndices[ModeIndex]);
  if ModeDeactivationButtonIndices[ModeIndex] = MapToolSabotage then
    TForm(MAP.SabotageFormPtr).Hide;
  if TControl(MAP.BuildMenuFormPtr).Visible then
    BuildMenuForm.CollapseBuildMenu;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000034e2 }
{ ADDRESS: ERWEITERT 0x000034e2 }
{ ADDRESS: MAIN 0x00022c20 }
procedure HandleModeButtonClick;
begin
  MAPCURS.UpdateHoveredMainMenuItem;
  ToggleSelectedModeButton;
end;

{ ADDRESS: ENGLISH 0x0000354d }
{ ADDRESS: ERWEITERT 0x0000354d }
{ ADDRESS: MAIN 0x00022c8b }
procedure ToggleSelectedModeButton;
begin
{$IFDEF PLUS}
  if LanMatch and (MAP.MainMenuItemIndex = ModeButtonFileMenu) then
  begin
    LANGAME.SaveOrExplain;
    Exit;
  end;
  if LanMatch and (MAP.MainMenuItemIndex = ModeButtonPause) then
  begin
    if MAP.LocaleMode = MAP.LocaleGerman then GFX.DrawStatusText('LAN-Spiele haben keine Pause')
    else GFX.DrawStatusText('LAN games have no pause');
    DATEN.StatusMessageTicks := 30;
    Exit;
  end;
{$ENDIF}
  if MAP.MainMenuItemIndex <> MAPCURS.NoMainMenuItem then
  begin
    PlaySoundEffect(SoundButtonMid);
    if MAP.ModeButtonStates[ShortInt(MAP.MainMenuItemIndex)] = 1 then
    begin
      DeactivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      case ShortInt(MAP.MainMenuItemIndex) of
        ModeButtonFileMenu: TForm(MAP.FileMenuState.FormPtr).Hide;
        ModeButtonPause: PAUSE.TPauseform(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]).ClosePauseWindow;
        ModeButtonOptions: OPTIONEN.TOptionenform(MAP.OptionsFormPtr).CloseOptionsWindow;
        ModeButtonNewsMonitor: MONITOR.CloseNewsMonitor;
        ModeButtonFinances: FinanceMenuForm.CloseFinanceWindow;
        ModeButtonOverviewMap: OverviewMapForm.CloseOverviewWindow;
        MapToolRaiseTerrain: RestoreBuildOrDefaultMode;
        MapToolLowerTerrain: RestoreBuildOrDefaultMode;
        MapToolDemolish: RestoreBuildOrDefaultMode;
        MapToolFirstBuild: RestoreBuildOrDefaultMode;
        10: RestoreBuildOrDefaultMode;
        11: RestoreBuildOrDefaultMode;
        12: RestoreBuildOrDefaultMode;
        13: RestoreBuildOrDefaultMode;
        14: RestoreBuildOrDefaultMode;
        15: RestoreBuildOrDefaultMode;
        MapToolConstructionLine: RestoreBuildOrDefaultMode;
        17:
          begin
            RestoreBuildOrDefaultMode;
            MAP.DragPreviewActiveFlag := 0;
          end;
        MapToolAirport: RestoreBuildOrDefaultMode;
        MapToolHarbor: RestoreBuildOrDefaultMode;
        MapToolUtility: RestoreBuildOrDefaultMode;
        MapToolSabotage:
          begin
            TForm(MAP.SabotageFormPtr).Hide;
            RestoreBuildOrDefaultMode;
          end;
        MapToolPointer:
          begin
            ActivateModeButton(MapToolPointer);
            MAP.ActiveMapToolMode := MapToolPointer;
          end;
      end;
    end
    else
    begin
      ActivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      if (ShortInt(MAP.MainMenuItemIndex) >= MapToolRaiseTerrain) and
        (ShortInt(MAP.MainMenuItemIndex) <= MapToolPointer) then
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
            MAP.OptionsFormPtr := Pointer(OPTIONEN.TOptionenform.Create(Application));
            OPTIONEN.TOptionenform(MAP.OptionsFormPtr).ShowOptionsWindow;
          end;
        ModeButtonNewsMonitor:
          begin
            MAP.NewsCenterOnEvent := 0;
            MONITOR.ShowNewsEntry(MAP.SelectedNewsIndex);
          end;
        ModeButtonFinances: FinanceMenuForm.OpenFinanceView(0);
        ModeButtonOverviewMap: OverviewMapForm.ActivateOverviewWindow;
        MapToolRaiseTerrain: MAP.ActiveMapToolMode := MapToolRaiseTerrain;
        MapToolLowerTerrain: MAP.ActiveMapToolMode := MapToolLowerTerrain;
        MapToolDemolish: MAP.ActiveMapToolMode := MapToolDemolish;
        MapToolFirstBuild:
          begin
            MAP.ActiveMapToolMode := MapToolFirstBuild;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        10:
          begin
            MAP.ActiveMapToolMode := 10;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        11:
          begin
            MAP.ActiveMapToolMode := 11;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        12:
          begin
            MAP.ActiveMapToolMode := 12;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        13:
          begin
            MAP.ActiveMapToolMode := 13;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        14:
          begin
            MAP.ActiveMapToolMode := 14;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        15:
          begin
            MAP.ActiveMapToolMode := 15;
            BuildMenuForm.ShowBuildMenuForActiveTool;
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
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        MapToolAirport:
          begin
            MAP.ActiveMapToolMode := MapToolAirport;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        MapToolHarbor:
          begin
            MAP.ActiveMapToolMode := MapToolHarbor;
            BuildMenuForm.ShowBuildMenuForActiveTool;
          end;
        MapToolUtility:
          begin
            MAP.ActiveMapToolMode := MapToolUtility;
            BuildMenuForm.ShowBuildMenuForActiveTool;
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

{ ADDRESS: ENGLISH 0x0000386b }
{ ADDRESS: ERWEITERT 0x0000386b }
{ ADDRESS: MAIN 0x00022fa9 }
procedure ResetModeButtonStates;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to MAPCURS.NoMainMenuItem do MAP.ModeButtonStates[ButtonIndex] := 0;
  MAP.ModeButtonStates[MapToolPointer] := 1;
end;

{ ADDRESS: ENGLISH 0x00003890 }
{ ADDRESS: ERWEITERT 0x00003890 }
{ ADDRESS: MAIN 0x00022fce }
procedure WriteModeButtonStates(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.ModeButtonStates, SizeOf(MAP.ModeButtonStates));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000038ac }
{ ADDRESS: ERWEITERT 0x000038ac }
{ ADDRESS: MAIN 0x00022fea }
procedure ReadModeButtonStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.ModeButtonStates, SizeOf(MAP.ModeButtonStates));
  {$I+}
end;

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x000038c8 }
{ ADDRESS: ERWEITERT 0x000038c8 }
procedure WriteSessionStateHook(var StateFile: file);
begin
end;

{ ADDRESS: ENGLISH 0x000038cf }
{ ADDRESS: ERWEITERT 0x000038cf }
procedure ReadSessionStateHook(var StateFile: file);
begin
end;
{$ENDIF}

end.
