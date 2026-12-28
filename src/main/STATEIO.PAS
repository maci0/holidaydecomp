unit STATEIO;
{ Reconstruction name; native code 0:0243..1FCD has no recovered unit name. }
{$F+}
interface
procedure WriteTerrainSnapshot(var StateFile: file);
procedure WriteCoreGameState(var StateFile: file);
procedure ReadCoreGameState(var StateFile: file);
{$IFDEF PLUS}
procedure ConfigureBilingualLaunch;
{$ENDIF}
procedure LoadAndValidateInstallationPaths;
procedure GameResourceShutdownHook;
procedure InitializeGameOptions;
implementation
{$IFDEF EXPANDED}
uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs, SESSION,
  HELP, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ,
  UBERMENU, SOUND, BAUEN, MAP, UEMAP2, UIBASE{$IFDEF PLUS}, PLUSVIEW{$ENDIF};
{$ELSE}
uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs, BACKGROU,
  DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR,
  DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP,
  SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}
{ ADDRESS: ENGLISH 0x00000257 }
{ ADDRESS: ERWEITERT 0x00000257 }
{ ADDRESS: MAIN 0x00000243 }
procedure WriteTerrainSnapshot(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.TerrainHeightMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.TerrainBaseKindMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.StructureTileKindMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.TerrainSlopeKindMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.TileVisualVariantMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.TileOwnerIdMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.TileRatingMap^, TerrainGridBytes);
  BlockWrite(StateFile, MAP.CoarseMapValues^, CoarseMapBytes);
  BlockWrite(StateFile, MAP.TileRegionIdHalfMap^, RegionIdGridBytes);
  BlockWrite(StateFile, MAP.HighestRegionId, 2);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00000342 }
{ ADDRESS: ERWEITERT 0x00000342 }
{ ADDRESS: MAIN 0x0000032e }
procedure WriteCoreGameState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, NewsAudioAndPauseFlags[GamePausedForNewsFlag], 1);
  BlockWrite(StateFile, ScheduledEventPhase, 2);
  BlockWrite(StateFile, MidiVolumePercent, 4);
  BlockWrite(StateFile, WaveEffectsVolume, 4);
  BlockWrite(StateFile, NewsVolume, 4);
  BlockWrite(StateFile, DATEN.ActorProcessingOptions.ActorUpdatesEnabled, 1);
  BlockWrite(StateFile, DATEN.ActorProcessingOptions.AnimationsEnabled, 1);
  BlockWrite(StateFile, ActorUpdateFlags[1], 1);
  BlockWrite(StateFile, MapOverlayFlags[MapOverlayOwnership], 1);
  BlockWrite(StateFile, MapOverlayFlags[MapOverlayRating], 1);
  BlockWrite(StateFile, DATEN.MusicOptionsView.SavedOnlyByte, 1);
  BlockWrite(StateFile, DATEN.MusicOptionsView.Enabled, 1);
  BlockWrite(StateFile, GameFeatureFlags[FeatureSoundEffects], 1);
  BlockWrite(StateFile, GameFeatureFlags[FeatureContextHints], 1);
  BlockWrite(StateFile, NewsCategoryFlags01[0], 1);
  BlockWrite(StateFile, NewsCategoryFlags01[1], 1);
  BlockWrite(StateFile, NewsCategoryFlags23[0], 1);
  BlockWrite(StateFile, NewsCategoryFlags23[1], 1);
  BlockWrite(StateFile, GameFeatureFlags[FeatureAuctionStartPrompt], 1);
  BlockWrite(StateFile, GameFeatureFlags[FeatureAutoFinanceDisplay], 1);
  BlockWrite(StateFile, GameFeatureFlags[FeatureDisasters], 1);
  BlockWrite(StateFile, NewsAudioAndPauseFlags[NewsAudioEnabledFlag], 1);
  BlockWrite(StateFile, DATEN.OwnerColorState.PlayerColorOrder, SizeOf(DATEN.OwnerColorState.PlayerColorOrder));
  BlockWrite(StateFile, MapFacing, 1);
  BlockWrite(StateFile, DATEN.TerrainEventFlags.StormSurgeActive, 1);
  BlockWrite(StateFile, DATEN.TerrainEventFlags.EarthquakeActive, 1);
  BlockWrite(StateFile, DATEN.TerrainGeneratorMode, 2);
  BlockWrite(StateFile, DATEN.TerrainPresetRow, 2);
  BlockWrite(StateFile, DATEN.TerrainPresetColumn, 2);
  BlockWrite(StateFile, DATEN.GeneratedRiverCount, 2);
  BlockWrite(StateFile, DATEN.InitialPalmTreeChance, 2);
  BlockWrite(StateFile, DATEN.GameSpeedPeriod, 4);
  BlockWrite(StateFile, StatusMessageTicks, 2);
  BlockWrite(StateFile, DATEN.LevelingMinHeightSeedSaveWord, 2);
  BlockWrite(StateFile, DATEN.TerrainSlopeHeights.LeadWord, 2);
  BlockWrite(StateFile, DATEN.TerrainSlopeHeights.ThirdByte, 1);
  BlockWrite(StateFile, DATEN.PlayerNames, SizeOf(DATEN.PlayerNames));
  BlockWrite(StateFile, DATEN.TileOwnerDisplayNames, SizeOf(DATEN.TileOwnerDisplayNames));
  BlockWrite(StateFile, SabotageTargetSelectionFlag, 1);
  BlockWrite(StateFile, TerrainHeightMap^, TerrainGridBytes);
  BlockWrite(StateFile, TerrainBaseKindMap^, TerrainGridBytes);
  BlockWrite(StateFile, StructureTileKindMap^, TerrainGridBytes);
  BlockWrite(StateFile, TerrainSlopeKindMap^, TerrainGridBytes);
  BlockWrite(StateFile, TileVisualVariantMap^, TerrainGridBytes);
  BlockWrite(StateFile, TileOwnerIdMap^, TerrainGridBytes);
  BlockWrite(StateFile, TileRatingMap^, TerrainGridBytes);
  BlockWrite(StateFile, PrimaryActorTileStateMap^, TerrainGridBytes);
  BlockWrite(StateFile, SecondaryActorTileStateMap^, TerrainGridBytes);
  BlockWrite(StateFile, CoarseMapValues^, CoarseMapBytes);
  BlockWrite(StateFile, TileRegionIdHalfMap^, RegionIdGridBytes);
  BlockWrite(StateFile, HighestRegionId, 2);
  BlockWrite(StateFile, SavedOnlyWord1, 1);
  BlockWrite(StateFile, PackedViewportOrigin, 4);
  BlockWrite(StateFile, ViewportParityBias, 2);
  BlockWrite(StateFile, IsometricGrid, SizeOf(TIsometricCoordinateGrid));
  BlockWrite(StateFile, SavedOnlyWord2, 1);
  BlockWrite(StateFile, SavedOnlyWord3, 2);
  BlockWrite(StateFile, SavedOnlyWord4, 2);
  BlockWrite(StateFile, SavedOnlyWord5, 2);
  BlockWrite(StateFile, SavedOnlyWord6, 2);
  BlockWrite(StateFile, SavedOnlyWord7, 2);
  BlockWrite(StateFile, MainMenuItemWord, 1);
{$IFDEF WIN32}
  WriteSavedPoint(StateFile, WindowDragCursor);
  WriteSavedPoint(StateFile, WindowDragOffset);
{$ELSE}
  BlockWrite(StateFile, WindowDragCursor, 4);
  BlockWrite(StateFile, WindowDragOffset, 4);
{$ENDIF}
  BlockWrite(StateFile, SavedMapPointBits, 4);
  BlockWrite(StateFile, SavedOnlyCell, 4);
  BlockWrite(StateFile, HoldMouseHistory, 1);
  BlockWrite(StateFile, ActiveMapToolMode, 2);
  BlockWrite(StateFile, SelectedConstructionKindStorage, 2);
  BlockWrite(StateFile, HoveredTilePosition, 4);
  BlockWrite(StateFile, SavedOnlyWord8, 2);
  BlockWrite(StateFile, ProjectedPixelX, 2);
  BlockWrite(StateFile, ProjectedPixelY, 2);
  BlockWrite(StateFile, SavedOnlyWord9, 2);
  BlockWrite(StateFile, SavedOnlyWord10, 2);
  BlockWrite(StateFile, SavedOnlyWord11, 2);
  BlockWrite(StateFile, SavedOnlyWord12, 2);
  BlockWrite(StateFile, SavedOnlyWord13, 2);
  BlockWrite(StateFile, SavedOnlyWord14, 2);
  BlockWrite(StateFile, SavedOnlyWord15, 2);
  BlockWrite(StateFile, SavedOnlyWord16, 2);
  BlockWrite(StateFile, SpriteDescriptorIndex, 2);
  BlockWrite(StateFile, SavedOnlyWord17, 2);
  BlockWrite(StateFile, SavedOnlyWord18, 2);
  BlockWrite(StateFile, SavedOnlyWord19, 2);
  BlockWrite(StateFile, SavedOnlyWord20, 2);
  BlockWrite(StateFile, ProjectedCornerHeight, 1);
  BlockWrite(StateFile, ProjectedSlopeKind, 1);
  BlockWrite(StateFile, SavedOnlyWord21, 1);
  BlockWrite(StateFile, ElevationPixelOffset, 2);
  BlockWrite(StateFile, RenderedTileImageHeightStorage, 2);
  BlockWrite(StateFile, RenderedObjectSheet, 2);
  BlockWrite(StateFile, RenderedTilePaintedStorage, 1);
  BlockWrite(StateFile, SavedOnlyWord22, 2);
  BlockWrite(StateFile, SavedOnlyWord23, 2);
  BlockWrite(StateFile, SavedOnlySpan, SizeOf(SavedOnlySpan));
  BlockWrite(StateFile, ActorUpdateFlags[0], 1);
  BlockWrite(StateFile, DATEN.MapImageWidthWord, 2);
  BlockWrite(StateFile, DATEN.MapImageHeightWord, 2);
  BlockWrite(StateFile, DATEN.EconomyDifficulty, 2);
  BlockWrite(StateFile, DragPreviewStartX, 4);
  BlockWrite(StateFile, DragPreviewEnd, 4);
  BlockWrite(StateFile, DragPreviewActiveFlag, 1);
  BlockWrite(StateFile, PackedViewportOrigin, 4);
  BlockWrite(StateFile, ViewportParityBias, 2);
  BlockWrite(StateFile, SavedOnlyWord6, 2);
  BlockWrite(StateFile, SavedOnlyWord7, 2);
  BlockWrite(StateFile, ScenarioIndex, 1);
  BlockWrite(StateFile, ScenarioStateFlags[ScenarioCheatUsedFlag], 1);
  BlockWrite(StateFile, EndingFinanceColorState[ScenarioWonFlag], 1);
  BlockWrite(StateFile, EndingFinanceColorState[FinanceAutoCompensationFlag], 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00000c7e }
{ ADDRESS: ERWEITERT 0x00000c7e }
{ ADDRESS: MAIN 0x00000c6a }
procedure ReadCoreGameState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, DATEN.NewsAudioAndPauseFlags[GamePausedForNewsFlag], 1);
  BlockRead(StateFile, DATEN.ScheduledEventPhase, 2);
  BlockRead(StateFile, MAP.MidiVolumePercent, 4);
  BlockRead(StateFile, MAP.WaveEffectsVolume, 4);
  BlockRead(StateFile, MAP.NewsVolume, 4);
  BlockRead(StateFile, DATEN.ActorProcessingOptions.ActorUpdatesEnabled, 1);
  BlockRead(StateFile, DATEN.ActorProcessingOptions.AnimationsEnabled, 1);
  BlockRead(StateFile, DATEN.ActorUpdateFlags[1], 1);
  BlockRead(StateFile, DATEN.MapOverlayFlags[MapOverlayOwnership], 1);
  BlockRead(StateFile, DATEN.MapOverlayFlags[MapOverlayRating], 1);
  BlockRead(StateFile, DATEN.MusicOptionsView.SavedOnlyByte, 1);
  BlockRead(StateFile, DATEN.MusicOptionsView.Enabled, 1);
  BlockRead(StateFile, DATEN.GameFeatureFlags[FeatureSoundEffects], 1);
  BlockRead(StateFile, DATEN.GameFeatureFlags[FeatureContextHints], 1);
  BlockRead(StateFile, DATEN.NewsCategoryFlags01[0], 1);
  BlockRead(StateFile, DATEN.NewsCategoryFlags01[1], 1);
  BlockRead(StateFile, DATEN.NewsCategoryFlags23[0], 1);
  BlockRead(StateFile, DATEN.NewsCategoryFlags23[1], 1);
  BlockRead(StateFile, DATEN.GameFeatureFlags[FeatureAuctionStartPrompt], 1);
  BlockRead(StateFile, DATEN.GameFeatureFlags[FeatureAutoFinanceDisplay], 1);
  BlockRead(StateFile, DATEN.GameFeatureFlags[FeatureDisasters], 1);
  BlockRead(StateFile, DATEN.NewsAudioAndPauseFlags[NewsAudioEnabledFlag], 1);
  BlockRead(StateFile, DATEN.OwnerColorState.PlayerColorOrder, SizeOf(DATEN.OwnerColorState.PlayerColorOrder));
  BlockRead(StateFile, DATEN.MapFacing, 1);
  BlockRead(StateFile, DATEN.TerrainEventFlags.StormSurgeActive, 1);
  BlockRead(StateFile, DATEN.TerrainEventFlags.EarthquakeActive, 1);
  BlockRead(StateFile, DATEN.TerrainGeneratorMode, 2);
  BlockRead(StateFile, DATEN.TerrainPresetRow, 2);
  BlockRead(StateFile, DATEN.TerrainPresetColumn, 2);
  BlockRead(StateFile, DATEN.GeneratedRiverCount, 2);
  BlockRead(StateFile, DATEN.InitialPalmTreeChance, 2);
  BlockRead(StateFile, DATEN.GameSpeedPeriod, 4);
  BlockRead(StateFile, DATEN.StatusMessageTicks, 2);
  BlockRead(StateFile, DATEN.LevelingMinHeightSeedSaveWord, 2);
  BlockRead(StateFile, DATEN.TerrainSlopeHeights.LeadWord, 2);
  BlockRead(StateFile, DATEN.TerrainSlopeHeights.ThirdByte, 1);
  BlockRead(StateFile, DATEN.PlayerNames, SizeOf(DATEN.PlayerNames));
  BlockRead(StateFile, DATEN.TileOwnerDisplayNames, SizeOf(DATEN.TileOwnerDisplayNames));
  BlockRead(StateFile, MAP.SabotageTargetSelectionFlag, 1);
  BlockRead(StateFile, MAP.TerrainHeightMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.TerrainBaseKindMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.StructureTileKindMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.TerrainSlopeKindMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.TileVisualVariantMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.TileOwnerIdMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.TileRatingMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.PrimaryActorTileStateMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.SecondaryActorTileStateMap^, TerrainGridBytes);
  BlockRead(StateFile, MAP.CoarseMapValues^, CoarseMapBytes);
  BlockRead(StateFile, MAP.TileRegionIdHalfMap^, RegionIdGridBytes);
  BlockRead(StateFile, MAP.HighestRegionId, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord1, 1);
  BlockRead(StateFile, MAP.PackedViewportOrigin, 4);
  BlockRead(StateFile, MAP.ViewportParityBias, 2);
  BlockRead(StateFile, MAP.IsometricGrid, SizeOf(TIsometricCoordinateGrid));
  BlockRead(StateFile, MAP.SavedOnlyWord2, 1);
  BlockRead(StateFile, MAP.SavedOnlyWord3, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord4, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord5, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord6, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord7, 2);
  BlockRead(StateFile, MAP.MainMenuItemWord, 1);
{$IFDEF WIN32}
  ReadSavedPoint(StateFile, MAP.WindowDragCursor);
  ReadSavedPoint(StateFile, MAP.WindowDragOffset);
{$ELSE}
  BlockRead(StateFile, MAP.WindowDragCursor, 4);
  BlockRead(StateFile, MAP.WindowDragOffset, 4);
{$ENDIF}
  BlockRead(StateFile, MAP.SavedMapPointBits, 4);
  BlockRead(StateFile, MAP.SavedOnlyCell, 4);
  BlockRead(StateFile, MAP.HoldMouseHistory, 1);
  BlockRead(StateFile, MAP.ActiveMapToolMode, 2);
  BlockRead(StateFile, MAP.SelectedConstructionKindStorage, 2);
  BlockRead(StateFile, MAP.HoveredTilePosition, 4);
  BlockRead(StateFile, MAP.SavedOnlyWord8, 2);
  BlockRead(StateFile, MAP.ProjectedPixelX, 2);
  BlockRead(StateFile, MAP.ProjectedPixelY, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord9, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord10, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord11, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord12, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord13, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord14, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord15, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord16, 2);
  BlockRead(StateFile, MAP.SpriteDescriptorIndex, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord17, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord18, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord19, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord20, 2);
  BlockRead(StateFile, MAP.ProjectedCornerHeight, 1);
  BlockRead(StateFile, MAP.ProjectedSlopeKind, 1);
  BlockRead(StateFile, MAP.SavedOnlyWord21, 1);
  BlockRead(StateFile, MAP.ElevationPixelOffset, 2);
  BlockRead(StateFile, MAP.RenderedTileImageHeightStorage, 2);
  BlockRead(StateFile, MAP.RenderedObjectSheet, 2);
  BlockRead(StateFile, MAP.RenderedTilePaintedStorage, 1);
  BlockRead(StateFile, MAP.SavedOnlyWord22, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord23, 2);
  BlockRead(StateFile, MAP.SavedOnlySpan, SizeOf(MAP.SavedOnlySpan));
  BlockRead(StateFile, DATEN.ActorUpdateFlags[0], 1);
  BlockRead(StateFile, DATEN.MapImageWidthWord, 2);
  BlockRead(StateFile, DATEN.MapImageHeightWord, 2);
  BlockRead(StateFile, DATEN.EconomyDifficulty, 2);
  BlockRead(StateFile, MAP.DragPreviewStartX, 4);
  BlockRead(StateFile, MAP.DragPreviewEnd, 4);
  BlockRead(StateFile, MAP.DragPreviewActiveFlag, 1);
  BlockRead(StateFile, MAP.PackedViewportOrigin, 4);
  BlockRead(StateFile, MAP.ViewportParityBias, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord6, 2);
  BlockRead(StateFile, MAP.SavedOnlyWord7, 2);
  BlockRead(StateFile, DATEN.ScenarioIndex, 1);
  BlockRead(StateFile, DATEN.ScenarioStateFlags[ScenarioCheatUsedFlag], 1);
  BlockRead(StateFile, DATEN.EndingFinanceColorState[ScenarioWonFlag], 1);
  BlockRead(StateFile, DATEN.EndingFinanceColorState[FinanceAutoCompensationFlag], 1);
  {$I+}
end;

{$IFDEF PLUS}
procedure ConfigureBilingualLaunch;
begin
  MAP.LocaleMode := ReadLaunchOptions;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x0000196d }
{ ADDRESS: ERWEITERT 0x0000196d }
{ ADDRESS: MAIN 0x000017bc }
procedure LoadAndValidateInstallationPaths;
const
  MissingSetupMessage = 'Bitte starten Sie zun'#228'chst SETUP.EXE von der HOLIDAY ISLAND CD.';
  MissingMediaMessage = 'Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk und starten Sie HOLIDAY ISLAND neu.';
var
  SetupFile: Text;
  SetupLine: string;
{$IFDEF EXPANDED}
  MessageText: string;
  AdditionalEndingMoviesAvailable: Boolean;
{$ENDIF}
begin
  if not FileExists('setup.dat') then
  begin
    THintergrund(MAP.BackgroundFormPtr).Timer1.Enabled := False;
{$IFDEF EXPANDED}
    case {$IFDEF PLUS}MAP.LocaleMode{$ELSE}Byte(MAP.BuildLocale){$ENDIF} of
      MAP.LocaleGerman: MessageText := MissingSetupMessage;
      MAP.LocaleFrench: MessageText := 'D''abord commencez SETUP.EXE de la CD HOLIDAY ISLAND s''il vous pla'#238't.';
      MAP.LocaleAmerican, MAP.LocaleBritish: MessageText := 'Please start first SETUP.EXE on the HOLIDAY ISLAND CD.';
    end;
{$ENDIF}
    { The original tests the dialog result although both branches halt. }
    if MessageDlg({$IFDEF EXPANDED}MessageText{$ELSE}MissingSetupMessage{$ENDIF},
      mtInformation, [mbOK], 0) = mrOK then
      Halt(0)
    else
      Halt(0);
  end;
  {$I-}
  AssignFile(SetupFile, 'setup.dat');
  Reset(SetupFile);
  ReadLn(SetupFile, SetupLine);
  MAP.InstallationDirectory := SetupLine;
  MAP.GameDataDirectory := MAP.InstallationDirectory + 'Data\';
  MAP.TextDirectory := MAP.InstallationDirectory + 'Texte\';
  MAP.MapScenarioSoundPaths.MapDirectory := 'Maps\';
{$IFDEF EXPANDED}
  MAP.UpgradeDirectoryPath := 'Upgrade\';
{$IFDEF PLUS}
  if MAP.LocaleMode = MAP.LocaleGerman then
  begin
    MAP.GermanRetailMedia :=
      FileExists(MAP.InstallationDirectory + 'Texte\Start.txt') and
      not FileExists(MAP.InstallationDirectory + 'Deutsch\Start.txt') and
      not FileExists(MAP.UpgradeDirectoryPath + 'Szenario.txt');
    if MAP.GermanRetailMedia then
      MAP.UpgradeDirectoryPath := MAP.InstallationDirectory + 'Texte\'
    { The German expanded CD has all scenarios in the folders of the English one. }
    else if FileExists(MAP.InstallationDirectory + 'Deutsch\Start.txt') then
    begin
      MAP.TextDirectory := MAP.InstallationDirectory + 'Deutsch\';
      MAP.UpgradeDirectoryPath := 'Deutsch\';
    end;
  end;
{$ENDIF}
{$ENDIF}
  MAP.MapScenarioSoundPaths.ScenarioDirectory := MAP.InstallationDirectory + 'Szenario\';
  MAP.MapScenarioSoundPaths.SoundDirectory := 'Sound\';
  MAP.MusicDirectoryView.Directory := 'Musik\';
  ReadLn(SetupFile, SetupLine);
{$IFDEF EXPANDED}
  case {$IFDEF PLUS}MAP.LocaleMode{$ELSE}Byte(MAP.BuildLocale){$ENDIF} of
    MAP.LocaleGerman:
      if SetupLine = '0' then
      begin
        MAP.SpeechDirectoryPaths[0] := 'spradeu1\';
        MAP.SpeechDirectoryPaths[1] := 'spradeu2\';
        MAP.SpeechDirectoryPaths[2] := 'spradeu3\';
      end
      else
      begin
        MAP.SpeechDirectoryPaths[0] := MAP.InstallationDirectory + 'spradeu1\';
        MAP.SpeechDirectoryPaths[1] := MAP.InstallationDirectory + 'spradeu2\';
        MAP.SpeechDirectoryPaths[2] := MAP.InstallationDirectory + 'spradeu3\';
      end;
  else
    if SetupLine = '0' then
    begin
      MAP.SpeechDirectoryPaths[0] := 'sprache1\';
      MAP.SpeechDirectoryPaths[1] := 'sprache2\';
      MAP.SpeechDirectoryPaths[2] := 'sprache3\';
    end
    else
    begin
      MAP.SpeechDirectoryPaths[0] := MAP.InstallationDirectory + 'sprache1\';
      MAP.SpeechDirectoryPaths[1] := MAP.InstallationDirectory + 'sprache2\';
      MAP.SpeechDirectoryPaths[2] := MAP.InstallationDirectory + 'sprache3\';
    end;
  end;
{$ELSE}
  if SetupLine = '0' then
  begin
    MAP.SpeechDirectoryPaths[0] := 'spradeu1\';
    MAP.SpeechDirectoryPaths[1] := 'spradeu2\';
    MAP.SpeechDirectoryPaths[2] := 'spradeu3\';
  end
  else
  begin
    MAP.SpeechDirectoryPaths[0] := MAP.InstallationDirectory + 'spradeu1\';
    MAP.SpeechDirectoryPaths[1] := MAP.InstallationDirectory + 'spradeu2\';
    MAP.SpeechDirectoryPaths[2] := MAP.InstallationDirectory + 'spradeu3\';
  end;
{$ENDIF}
  ReadLn(SetupFile, SetupLine);
  if SetupLine = '0' then
    MAP.BitmapDirectory := 'Grafik\'
  else
    MAP.BitmapDirectory := MAP.InstallationDirectory + 'Grafik\';
  ReadLn(SetupFile, SetupLine);
  if SetupLine = 'L' then
    MAP.MovieDirectoryView.Directory := MAP.InstallationDirectory + 'Filmlo\'
  else
    MAP.MovieDirectoryView.Directory := MAP.InstallationDirectory + 'Filmhi\';
  ReadLn(SetupFile, SetupLine);
  DATEN.GameFeatureFlags[FeatureWaveAudioAvailable] := Ord(SetupLine <> 'N');
  MAP.GraphicResources.LowQualitySound := 0;
  if DATEN.GameFeatureFlags[FeatureWaveAudioAvailable] <> 0 then
    if SetupLine = 'L' then
    begin
      MAP.MapScenarioSoundPaths.SoundDirectory := 'SoundLo\';
      MAP.GraphicResources.LowQualitySound := 1;
    end;
  CloseFile(SetupFile);
  {$I+}
{$IFDEF EXPANDED}
  { The repeated store is kept: dropping it changes the generated code. }
  AdditionalEndingMoviesAvailable := True;
  AdditionalEndingMoviesAvailable :=
{$IFDEF PLUS}
    MAP.GermanRetailMedia or
{$ENDIF}
    (FileExists(MAP.MovieDirectoryView.Directory + 'ABFries.avi') and
    FileExists(MAP.MovieDirectoryView.Directory + 'ABCamper.avi') and
    FileExists(MAP.MovieDirectoryView.Directory + 'ABBBonly.avi') and
    FileExists(MAP.MovieDirectoryView.Directory + 'ABPRWund.avi') and
    FileExists(MAP.MovieDirectoryView.Directory + 'ABHurry.avi') and
    FileExists(MAP.MovieDirectoryView.Directory + 'ABChalle.avi'));
  if not (AdditionalEndingMoviesAvailable and
{$ELSE}
  if not (
{$ENDIF}
      FileExists(MAP.GameDataDirectory + 'Modatyp.dat') and
      FileExists(MAP.MovieDirectoryView.Directory + 'abende.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'abgeld.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'abking.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'ableute.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'abluxus.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'aboeko.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'abpleite.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'absurfer.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'haitauch.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'miss.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'oel.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'piranhas.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'pleite.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'ratten.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'saufbier.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'spreng.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'stink.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'surfwm.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'tennis.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'tuschel.avi') and
      FileExists(MAP.MovieDirectoryView.Directory + 'abrente.avi')) then
  begin
    THintergrund(MAP.BackgroundFormPtr).Timer1.Enabled := False;
{$IFDEF EXPANDED}
    case {$IFDEF PLUS}MAP.LocaleMode{$ELSE}Byte(MAP.BuildLocale){$ENDIF} of
      MAP.LocaleGerman: MessageText := MissingMediaMessage;
      MAP.LocaleFrench:
        MessageText := 'Mettre le CDROM HOLIDAY ISLAND dans le lecteur de CD et relancer le jeu s''il vous pla'#238't.';
      MAP.LocaleAmerican, MAP.LocaleBritish:
        MessageText := 'Please put the HOLIDAY ISLAND CD in the CD-Rom Drive and start HOLIDAY ISLAND again.';
    end;
    MessageDlg(MessageText, mtInformation, [mbOK], 0);
    Halt(0);
{$ELSE}
    { The original tests the dialog result although both branches halt. }
    if MessageDlg(MissingMediaMessage, mtInformation, [mbOK], 0) = mrOK then
      Halt(0)
    else
      Halt(0);
{$ENDIF}
  end;
  MAP.SelectedConstructionKindWord := 0;
end;

{ ADDRESS: ENGLISH 0x000022af }
{ ADDRESS: ERWEITERT 0x000022af }
{ ADDRESS: MAIN 0x00001e9b }
procedure GameResourceShutdownHook;
begin
end;

{ ADDRESS: ENGLISH 0x000022b4 }
{ ADDRESS: ERWEITERT 0x000022b4 }
{ ADDRESS: MAIN 0x00001ea0 }
procedure InitializeGameOptions;
var
  Score: DATEN.TEndingScoreStateView absolute EndingScoreState;
begin
  DATEN.ActorProcessingOptions.ActorUpdatesEnabled := 1;
  DATEN.ActorProcessingOptions.AnimationsEnabled := 1;
  ActorFrameEnabled := 1;
  ActorUpdateFlags[1] := 1;
  MapOverlayFlags[MapOverlayOwnership] := 0;
  MapOverlayFlags[MapOverlayRating] := 1;
  DATEN.MusicOptionsView.SavedOnlyByte := 0;
  DATEN.MusicOptionsView.Enabled := 1;
  NewsCategory0Flag := 1;
  NewsCategoryFlags01[1] := 1;
  NewsCategory2Flag := 1;
  NewsCategoryFlags23[1] := 1;
  GameFeatureFlags[FeatureContextHints] := 1;
  GameFeatureFlags[FeatureSoundEffects] := 1;
  GameFeatureFlags[FeatureAuctionStartPrompt] := 1;
  GameFeatureFlags[FeatureAutoFinanceDisplay] := 1;
  GameFeatureFlags[FeatureDisasters] := 1;
  NewsAudioAndPauseFlags[GamePausedForNewsFlag] := 0;
  Score.RatingScore := 0;
  Score.HasRecordedHighScore := 0;
  ScenarioIndex := ScenarioRetirement;
  ScenarioStateFlags[ScenarioCheatUsedFlag] := 0;
  EndingFinanceColorState[FreeBuildModeFlag] := 0;
  EndingFinanceColorState[ScenarioWonFlag] := 0;
  EndingFinanceColorState[FinanceAutoCompensationFlag] := 0;
  DATEN.OwnerColorState.PlayerColorOrder[0] := 1;
  DATEN.OwnerColorState.PlayerColorOrder[1] := 2;
  DATEN.OwnerColorState.PlayerColorOrder[2] := 3;
  DATEN.OwnerColorState.PlayerColorOrder[3] := 4;
  DATEN.OwnerColorState.PlayerColorOrder[4] := 5;
  DATEN.OwnerColorState.PlayerColorOrder[5] := 6;
  DATEN.OwnerColorState.PlayerColorOrder[6] := 7;
  DATEN.OwnerColorState.PlayerColorOrder[7] := 8;
  MapFacing := 0;
  DATEN.TerrainEventFlags.StormSurgeActive := 0;
  DATEN.TerrainEventFlags.EarthquakeActive := 0;
  DATEN.TerrainEventFlags.OilSpillActive := 0;
  TerrainGeneratorMode := MAP.TerrainGeneratorScattered;
  TerrainPresetRow := 2;
  TerrainPresetColumn := 2;
  GeneratedRiverCount := 5;
  DATEN.EconomyDifficulty := DATEN.EconomyDifficultyEasy;
  DATEN.InitialPalmTreeChance := 20;
  DATEN.GameSpeedPeriod := 4;
  DATEN.StatusMessageTicks := 0;
  DATEN.UnusedHelpSetting := 0;
  ScheduledEventPhase := 0;
  DATEN.RestoreGameWindowsOnActivate := 0;
  DATEN.LevelingMinHeightSeedSaveWord := MAP.MaxTerrainHeight;
  DATEN.TerrainSlopeHeights.LeadWord := 1;
  DATEN.TerrainSlopeHeights.ThirdByte := 0;
  DATEN.TerrainSlopeHeights.MidLongInt := 8;
{$IFDEF WIN32}
  DATEN.MapImageWidthWord := MAP.DefaultMapViewportWidth;
  DATEN.MapImageHeightWord := MAP.DefaultMapViewportHeight;
{$ELSE}
  DATEN.PackedMapImageDimensions := (LongInt(MAP.DefaultMapViewportHeight) shl 16) or MAP.DefaultMapViewportWidth;
{$ENDIF}
end;
end.
