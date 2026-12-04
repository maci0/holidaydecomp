unit GAMELOAD;
{$F+}
interface
procedure InitializeGameResources;
procedure ReleaseGameResources;
procedure GenerateMapWithBusyCursor;
procedure LoadGameResources;
procedure ReleaseGameSession;

implementation
{$IFDEF ENGLISH}
uses EXTCTRLS, GRAPHICS, CONTROLS, FORMS, CLASSES, SYSUTILS, WINPROCS, WINTYPES, STATEIO, SESSION,
  DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX, BAUMENU, SCHIRM, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN,
  WAVEFX, OPTIONEN, HIGHSCOR, GELDMENU, SEG15, ANIM, SOUND, BAUEN, MAP, UEMAP2, SEG24;
{$ELSE}
uses GFX, MAP, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24, WinProcs,
  WinTypes, STATEIO, SESSION, BACKGROU, MIDIPLAY, DUMMY, ABRECHNE, BAUMENU, SCHIRM, ENDE, TIMEEVNT,
  AUKTION, SABOTAGE, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, OPTIONEN, HIGHSCOR,
  GELDMENU, SEG15, WASNUN, PAUSE, HELP, ANIM, SOUND, BAUEN, UEMAP2;
{$ENDIF}

{$F-}
procedure InitializeIsometricCoordinateGrid;
type
  PPair2_6 = ^TPair2;
  TCoordGrid6 = array[0..10, 0..60] of TPair2;
  PCoordGrid6 = ^TCoordGrid6;
{ Preserve the native $18-byte frame and counters at bp-$C and bp-$E. }
var
  ReservedBefore: array[0..9] of Byte;
  Col, Row: Integer;
  ReservedAfter: array[0..9] of Byte;
begin
  MAP.ViewportOriginX := $14;
  MAP.ViewportOriginY := $14;
  PPair2_6(@MAP.P604C)^.X := $14;
  PPair2_6(@MAP.P604C)^.Y := $14;
  for Row := 0 to 60 do
    for Col := 0 to 10 do
    begin
      PCoordGrid6(@MAP.Pad5536)^[Col, Row].X := (Row + 1) div 2 + Col;
      PCoordGrid6(@MAP.Pad5536)^[Col, Row].Y := -Col + Row div 2;
    end;
end;
{$F+}

{$F-}
procedure AllocateMapLayers;
begin
  GetMem(MAP.TerrainHeightMap, $F619);
  GetMem(MAP.TerrainSlopeKindMap, $F619);
  GetMem(MAP.TerrainBaseKindMap, $F619);
  GetMem(MAP.StructureTileKindMap, $F619);
  GetMem(MAP.TileVisualVariantMap, $F619);
  GetMem(MAP.TileOwnerIdMap, $F619);
  GetMem(MAP.TileRatingMap, $F619);
  GetMem(MAP.TileRegionIdHalfMap, $F714);
  GetMem(MAP.CoarseMapValues, $3E04);
end;
{$F+}

{$F-}
procedure ReleaseMapLayers;
begin
  FreeMem(MAP.TerrainHeightMap, $F619);
  FreeMem(MAP.TerrainSlopeKindMap, $F619);
  FreeMem(MAP.TerrainBaseKindMap, $F619);
  FreeMem(MAP.StructureTileKindMap, $F619);
  FreeMem(MAP.TileVisualVariantMap, $F619);
  FreeMem(MAP.TileOwnerIdMap, $F619);
  FreeMem(MAP.TileRatingMap, $F619);
  FreeMem(MAP.TileRegionIdHalfMap, $F714);
  FreeMem(MAP.CoarseMapValues, $3E04);
end;
{$F+}

{$F-}
procedure AllocateGameDataTables;
begin
  GetMem(PPtr6(@MAP.Pad54F6)^, $3F18);
  GetMem(MAP.Sel10Board, $7F0);
  GetMem(PPtr6(@MAP.Pad54DC[6])^, $69C);
  GetMem(MAP.Tbl54E6, $17C);
  GetMem(PPtr6(@MAP.Pad54DC[2])^, $63C);
  GetMem(PPtr6(@MAP.Pad54EA)^, $21C);
  GetMem(PPtr6(@MAP.Pad54EA[4])^, $1E0);
  GetMem(MAP.BuildingPricesPtr, $7F0);
  GetMem(MAP.BuildingAttributesPtr, $9EC);
  GetMem(MAP.StatusMessagesPtr, $1F00);
  GetMem(MAP.BuildingShortNamesPtr, $7F00);
  GetMem(MAP.BuildingLongNamesPtr, $7F00);
  GetMem(MAP.BuildingCategoryNamesPtr, $800);
end;
{$F+}

{$F-}
procedure LoadGameDataTables;
begin
  MONITOR.LoadBuildingPositions;
  MONITOR.LoadBuildingNumbers;
  MONITOR.LoadGroupPositions;
  MONITOR.LoadGroundNumbers;
  MONITOR.LoadGraphicPositions;
  MONITOR.LoadRoadPositions;
  MONITOR.LoadRiverPositions;
  MONITOR.LoadBuildingPrices;
  MONITOR.LoadBuildingData;
  MONITOR.LoadErrorMessages;
  MONITOR.LoadBuildingNames;
  MONITOR.LoadBuildingCategoryNames;
end;
{$F+}

{$F-}
procedure InitializeGameDataTables;
begin
  AllocateGameDataTables;
  LoadGameDataTables;
end;
{$F+}

{$F-}
procedure ReleaseGameDataTables;
begin
  FreeMem(PPtr6(@MAP.Pad54F6)^, $3F18);
  FreeMem(PPtr6(@MAP.Sel10Board)^, $7F0);
  FreeMem(PPtr6(@MAP.Pad54DC[6])^, $69C);
  FreeMem(PPtr6(@MAP.Tbl54E6)^, $17C);
  FreeMem(PPtr6(@MAP.Pad54DC[2])^, $63C);
  FreeMem(PPtr6(@MAP.Pad54EA)^, $21C);
  FreeMem(PPtr6(@MAP.Pad54EA[4])^, $1E0);
  FreeMem(MAP.BuildingShortNamesPtr, $7F00);
  FreeMem(MAP.BuildingLongNamesPtr, $7F00);
  FreeMem(MAP.BuildingCategoryNamesPtr, $800);
  FreeMem(MAP.BuildingPricesPtr, $7F0);
  FreeMem(MAP.BuildingAttributesPtr, $9EC);
  FreeMem(MAP.StatusMessagesPtr, $1F00);
end;
{$F+}

{$F-}
procedure LoadGameBitmaps;
type PString6 = ^String;
begin
  PPtr6(@MAP.Pad5FE4[$1E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$C])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$26])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$22])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$36])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$3A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$32])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$3E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$42])^ := Pointer(Graphics.TBitmap.Create);
  MAP.LeftScrollPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.RightScrollPressedBitmap := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$4])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$8])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$6])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$12])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$16])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$1A])^ := Pointer(Graphics.TBitmap.Create);
  WASNUN.UpdateProgressPercent(9, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1E])^).LoadFromFile(MAP.BitmapDirectory + 'second.bmp');
  WASNUN.UpdateProgressPercent(11, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$C])^).LoadFromFile(MAP.BitmapDirectory + 'auto.bmp');
  WASNUN.UpdateProgressPercent(13, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2A])^).LoadFromFile(MAP.BitmapDirectory + 'statusle.bmp');
  WASNUN.UpdateProgressPercent(15, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2E])^).LoadFromFile(MAP.BitmapDirectory + 'infolei.bmp');
  WASNUN.UpdateProgressPercent(16, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$26])^).LoadFromFile(MAP.BitmapDirectory + 'buttoff.bmp');
  WASNUN.UpdateProgressPercent(18, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$22])^).LoadFromFile(MAP.BitmapDirectory + 'button.bmp');
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$36])^).LoadFromFile(MAP.BitmapDirectory + 'scronosu.BMP');
  WASNUN.UpdateProgressPercent(20, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$3A])^).LoadFromFile(MAP.BitmapDirectory + 'scroweos.BMP');
  WASNUN.UpdateProgressPercent(22, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$32])^).LoadFromFile(MAP.BitmapDirectory + 'scroll1.BMP');
  WASNUN.UpdateProgressPercent(24, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$3E])^).LoadFromFile(MAP.BitmapDirectory + 'scrbutno.BMP');
  WASNUN.UpdateProgressPercent(25, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$42])^).LoadFromFile(MAP.BitmapDirectory + 'scrbutsu.BMP');
  WASNUN.UpdateProgressPercent(26, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.LeftScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutwe.BMP');
  WASNUN.UpdateProgressPercent(27, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.RightScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutos.BMP');
  WASNUN.UpdateProgressPercent(28, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$4])^).LoadFromFile(MAP.BitmapDirectory + 'groundan.BMP');
  WASNUN.UpdateProgressPercent(30, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$8])^).LoadFromFile(MAP.BitmapDirectory + 'granim2.BMP');
  WASNUN.UpdateProgressPercent(33, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2])^).LoadFromFile(MAP.BitmapDirectory + 'gfxPalm2.BMP');
  WASNUN.UpdateProgressPercent(35, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$6])^).LoadFromFile(MAP.BitmapDirectory + 'gfxflug.BMP');
  WASNUN.UpdateProgressPercent(37, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$A])^).LoadFromFile(MAP.BitmapDirectory + 'gfxgroun.BMP');
  WASNUN.UpdateProgressPercent(40, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$E])^).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus1.BMP');
  WASNUN.UpdateProgressPercent(42, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$12])^).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus6.BMP');
  WASNUN.UpdateProgressPercent(45, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$16])^).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus5.BMP');
  WASNUN.UpdateProgressPercent(47, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1A])^).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus9.BMP');
end;
{$F+}

{$F-}
procedure InitializeGameSubsystems;
type
  TPair6 = packed record Lo, Hi: Word; end;
  PPair6 = ^TPair6;
begin
  Screen.Cursor := -13;
  MAP.ActiveMapToolMode := 22;

{$IFDEF ENGLISH}
SESSION.ResetModeButtonStates
{$ELSE}
DATEN.ResetModeButtonStates
{$ENDIF}
;
  MAP.GameCalendar := New(PNativeCalendarState, Initialize);
  WASNUN.UpdateProgressPercent(55, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  ABRECHNE.InitializeAccountingTables;
  WASNUN.UpdateProgressPercent(57, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  ANIM.InitializeAnimationSubsystem;
  WASNUN.UpdateProgressPercent(60, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUEN.InitializeBuildState;
  WASNUN.UpdateProgressPercent(62, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SABOTAGE.LoadSabotageData;
  WASNUN.UpdateProgressPercent(65, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DATMENU.ResetFileMenuState;
  WASNUN.UpdateProgressPercent(67, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SEG15.InitializeFinanceAndRegionState;
  WASNUN.UpdateProgressPercent(70, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  MONITOR.LoadNewsMonitorResources;
  WASNUN.UpdateProgressPercent(72, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  AUKTION.LoadAuctionTextResources;
  WASNUN.UpdateProgressPercent(75, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUMENU.InitializeBuildMenu(BAUMENU.TBuildHit3(MAP.BuildMenuFormPtr^));
  WASNUN.UpdateProgressPercent(77, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  UEMAP2.InitializeOverviewWindow(UEMAP2.POverviewWindowView(@PByte6(MAP.OverviewMapFormPtr)^)^);
  WASNUN.UpdateProgressPercent(80, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  INFOBOXU.InitializeInfoBox(PByte6(MAP.InfoBoxFormPtr)^);
  WASNUN.UpdateProgressPercent(82, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  GELDMENU.InitializeFinanceWindow(PByte6(PPtr6(@MAP.FinanceMenuFormPtr)^)^);
  WASNUN.UpdateProgressPercent(85, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);

{$IFDEF ENGLISH}
TIMEEVNT.AllocateAndLoadTimedEvents
{$ELSE}
DATEN.AllocateAndLoadTimedEvents
{$ENDIF}
;
  WASNUN.UpdateProgressPercent(90, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DARSTELL.AllocateAndLoadRenderTables;
  WASNUN.UpdateProgressPercent(92, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SOUND.AllocateSabotageAndBuildingEventBuffers;
  WASNUN.UpdateProgressPercent(94, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);

{$IFDEF ENGLISH}
MIDIPLAY.ResetMidiPlaylist
{$ELSE}
BAUMENU.ResetMidiPlaylist
{$ENDIF}
;
  WASNUN.UpdateProgressPercent(96, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  HELP.InitializeContextHintWindow(@DATMENU.TBitmapForm8(PPtr6(@MAP.TileAnchorB[$FC])^^));
  WASNUN.UpdateProgressPercent(98, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  HIGHSCOR.InitializeHighScoreResources(@Byte(PPtr6(@MAP.HighscoreFormPtr)^^));
  WASNUN.UpdateProgressPercent(99, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  KOMPASS.TKompassform(MAP.CompassFormPtr).InitializeCompass;
  Screen.Cursor := crDefault;
end;
{$F+}

procedure InitializeGameResources;
begin
  Randomize;
  DUMMY.InitializeDummyCloseImage(DummyFormPtr^);

{$IFDEF ENGLISH}
SESSION.InitializeEconomyAndWindowTable
{$ELSE}
DATEN.InitializeEconomyAndWindowTable
{$ENDIF}
;
  InitializeMapDataGrids;
  AllocateMapLayers;
  InitializeGameDataTables;
  InitializeIsometricCoordinateGrid;
  InitializeFontResources;

{$IFDEF ENGLISH}
WAVEFX.InitializeWaveMixer
{$ELSE}
SOUND.InitializeWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
COMMONTX.InitializeCommonTextResources
{$ELSE}
ENDE.InitializeCommonTextResources
{$ENDIF}
;
end;

procedure ReleaseGameResources;
begin
  ReleaseGameDataTables;
  ReleaseMapDataGrids;
  ReleaseMapLayers;

{$IFDEF ENGLISH}
SESSION.FreeEconomyModelBuffers
{$ELSE}
DATEN.FreeEconomyModelBuffers
{$ENDIF}
;
  STATEIO.GameResourceShutdownHook;
  ReleaseFontResources;

{$IFDEF ENGLISH}
WAVEFX.ShutdownWaveMixer
{$ELSE}
SOUND.ShutdownWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
COMMONTX.ReleaseCommonTextResources
{$ELSE}
ENDE.ReleaseCommonTextResources
{$ENDIF}
;
  DUMMY.ReleaseDummyCloseImage(DummyFormPtr^);
end;

procedure GenerateMapWithBusyCursor;
begin
  Screen.Cursor := -13;
  MAP.InitializeMapTerrain;
  Screen.Cursor := crDefault;
end;

procedure LoadGameResources;
begin
  WASNUN.UpdateProgressPercent(1, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  LoadGameDataTables;
  WASNUN.UpdateProgressPercent(7, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  LoadGameBitmaps;
  WASNUN.UpdateProgressPercent($32, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  InitializeGameSubsystems;
  WASNUN.UpdateProgressPercent($64, @PByte6(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
end;

procedure ReleaseGameSession;
begin
  DATEN.ActorFrameEnabled := 0;
  SCHIRM.PauseMainAnimationTimer;
  TForm(PPtr6(@MAP.Pad6600[0])^).Hide;
  SABOTAGE.FreeSabotageData;
  BAUMENU.ReleaseBuildMenuTables(BAUMENU.TBuildHit3(MAP.BuildMenuFormPtr^));
  SEG15.ReleaseRegionAndActorState;
  ANIM.ReleaseAnimationSubsystem;
  BAUEN.ReleaseBuildState;
  MONITOR.FreeNewsMonitorResources;
  AUKTION.FreeAuctionTextResources;
  UEMAP2.ReleaseOverviewWindowAssets(UEMAP2.TOverviewWindowView(MAP.OverviewMapFormPtr^));
  INFOBOXU.FreeInfoBoxResources(TForm(@PByte6(MAP.InfoBoxFormPtr)^));

{$IFDEF ENGLISH}
MIDIPLAY.CloseMidiPlayer
{$ELSE}
BAUMENU.CloseMidiPlayer
{$ENDIF}
;
  GELDMENU.ReleaseFinanceWindowResources(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  ABRECHNE.FreeAccountingTables;

{$IFDEF ENGLISH}
TIMEEVNT.FreeTimedEventsTable
{$ELSE}
DATEN.FreeTimedEventsTable
{$ENDIF}
;
  SOUND.FreeSabotageBuffer;
  DARSTELL.FreeRenderTables;
  HELP.ReleaseContextHintBitmap(@DATMENU.TScoreBitmapView(PPtr6(@MAP.TileAnchorB[$FC])^^));
  HIGHSCOR.ReleaseHighScoreResources(@PByte6(MAP.HighscoreFormPtr)^);
  KOMPASS.ReleaseCompassWindowResources(MAP.CompassFormPtr^);
  FreeMem(MAP.GameCalendar, SizeOf(TCalendarState));
  TObject(PPtr6(@MAP.Pad5FE4[$2])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$6])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$12])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$16])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$1A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$3E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$42])^).Free;
  TObject(MAP.LeftScrollPressedBitmap).Free;
  TObject(MAP.RightScrollPressedBitmap).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$1E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$2A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$26])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$22])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$36])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$3A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$32])^).Free;
  TObject(PPtr6(@MAP.Pad6032[$C])^).Free;
  TObject(PPtr6(@MAP.Pad6032[$4])^).Free;
  ReleaseGameResources;
end;
end.
