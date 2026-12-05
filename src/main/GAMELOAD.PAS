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
  WAVEFX, OPTIONEN, HIGHSCOR, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses GFX, MAP, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE, WinProcs,
  WinTypes, STATEIO, SESSION, BACKGROU, MIDIPLAY, DUMMY, ABRECHNE, BAUMENU, SCHIRM, ENDE, TIMEEVNT,
  AUKTION, SABOTAGE, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, OPTIONEN, HIGHSCOR,
  GELDMENU, WORLDOBJ, WASNUN, PAUSE, HELP, ANIM, SOUND, BAUEN, UEMAP2;
{$ENDIF}

{$F-}
procedure InitializeIsometricCoordinateGrid;
type
  PSignedMapPoint = ^TSignedMapPoint;
{ Preserve the native 24-byte frame and counters at bp-12 and bp-14. }
var
  ReservedBefore: array[0..9] of Byte;
  Col, Row: Integer;
  ReservedAfter: array[0..9] of Byte;
begin
  MAP.ViewportOriginX := 20;
  MAP.ViewportOriginY := 20;
  PSignedMapPoint(@MAP.SavedMapPointBits)^.X := 20;
  PSignedMapPoint(@MAP.SavedMapPointBits)^.Y := 20;
  for Row := 0 to 60 do
    for Col := 0 to 10 do
    begin
      MAP.IsometricGrid[Col, Row].X := (Row + 1) div 2 + Col;
      MAP.IsometricGrid[Col, Row].Y := -Col + Row div 2;
    end;
end;
{$F+}

{$F-}
procedure AllocateMapLayers;
const
  TerrainGridBytes = 251 * 251;
  CoarseMapBytes = 126 * 126;
  RegionIdGridBytes = 126 * 251 * 2;
begin
  GetMem(MAP.TerrainHeightMap, TerrainGridBytes);
  GetMem(MAP.TerrainSlopeKindMap, TerrainGridBytes);
  GetMem(MAP.TerrainBaseKindMap, TerrainGridBytes);
  GetMem(MAP.StructureTileKindMap, TerrainGridBytes);
  GetMem(MAP.TileVisualVariantMap, TerrainGridBytes);
  GetMem(MAP.TileOwnerIdMap, TerrainGridBytes);
  GetMem(MAP.TileRatingMap, TerrainGridBytes);
  GetMem(MAP.TileRegionIdHalfMap, RegionIdGridBytes);
  GetMem(MAP.CoarseMapValues, CoarseMapBytes);
end;
{$F+}

{$F-}
procedure ReleaseMapLayers;
const
  TerrainGridBytes = 251 * 251;
  CoarseMapBytes = 126 * 126;
  RegionIdGridBytes = 126 * 251 * 2;
begin
  FreeMem(MAP.TerrainHeightMap, TerrainGridBytes);
  FreeMem(MAP.TerrainSlopeKindMap, TerrainGridBytes);
  FreeMem(MAP.TerrainBaseKindMap, TerrainGridBytes);
  FreeMem(MAP.StructureTileKindMap, TerrainGridBytes);
  FreeMem(MAP.TileVisualVariantMap, TerrainGridBytes);
  FreeMem(MAP.TileOwnerIdMap, TerrainGridBytes);
  FreeMem(MAP.TileRatingMap, TerrainGridBytes);
  FreeMem(MAP.TileRegionIdHalfMap, RegionIdGridBytes);
  FreeMem(MAP.CoarseMapValues, CoarseMapBytes);
end;
{$F+}

{$F-}
procedure AllocateGameDataTables;
type
  TBuildingPositionTable = array[0..672, 0..11] of Word;
  TBuildingNameTable = array[0..126] of string[255];
  TClosedFootprintTable = array[0..126] of TFootprintView;
  TClosedBuildingPriceTable = array[0..126] of TBuildingPriceView;
  TClosedPlacementAttributeTable = array[0..126] of TPlacementTileRuleView;
  TBuildingCategoryNameTable = array[0..7] of string[255];
  TGroupPositionRows = array[0..140, 0..5] of Word;
  TGroundNumberRows = array[0..94, 0..1] of Word;
  TGraphicPositionRows = array[0..132, 0..5] of Word;
  TRoadPositionRows = array[0..44, 0..5] of Word;
  TRiverPositionRows = array[0..39, 0..5] of Word;
begin
  GetMem(MAP.BuildingPositionsPtr, SizeOf(TBuildingPositionTable));
  GetMem(MAP.TileRenderDefinitionsPtr, SizeOf(TClosedFootprintTable));
  GetMem(MAP.GraphicResources.GroupPositionsPtr, SizeOf(TGroupPositionRows));
  GetMem(MAP.GroundNumberTablePtr, SizeOf(TGroundNumberRows));
  GetMem(MAP.GraphicResources.GraphicPositionsPtr, SizeOf(TGraphicPositionRows));
  GetMem(MAP.TerrainPositionTables.RoadPositionsPtr, SizeOf(TRoadPositionRows));
  GetMem(MAP.TerrainPositionTables.RiverPositionsPtr, SizeOf(TRiverPositionRows));
  GetMem(MAP.BuildingPricesPtr, SizeOf(TClosedBuildingPriceTable));
  GetMem(MAP.BuildingAttributesPtr, SizeOf(TClosedPlacementAttributeTable));
  GetMem(MAP.StatusMessagesPtr, SizeOf(TStatusMessageTable));
  GetMem(MAP.BuildingShortNamesPtr, SizeOf(TBuildingNameTable));
  GetMem(MAP.BuildingLongNamesPtr, SizeOf(TBuildingNameTable));
  GetMem(MAP.BuildingCategoryNamesPtr, SizeOf(TBuildingCategoryNameTable));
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
type
  TBuildingPositionTable = array[0..672, 0..11] of Word;
  TBuildingNameTable = array[0..126] of string[255];
  TClosedFootprintTable = array[0..126] of TFootprintView;
  TClosedBuildingPriceTable = array[0..126] of TBuildingPriceView;
  TClosedPlacementAttributeTable = array[0..126] of TPlacementTileRuleView;
  TBuildingCategoryNameTable = array[0..7] of string[255];
  TGroupPositionRows = array[0..140, 0..5] of Word;
  TGroundNumberRows = array[0..94, 0..1] of Word;
  TGraphicPositionRows = array[0..132, 0..5] of Word;
  TRoadPositionRows = array[0..44, 0..5] of Word;
  TRiverPositionRows = array[0..39, 0..5] of Word;
begin
  FreeMem(MAP.BuildingPositionsPtr, SizeOf(TBuildingPositionTable));
  FreeMem(PPointerSlot(@MAP.TileRenderDefinitionsPtr)^, SizeOf(TClosedFootprintTable));
  FreeMem(MAP.GraphicResources.GroupPositionsPtr, SizeOf(TGroupPositionRows));
  FreeMem(PPointerSlot(@MAP.GroundNumberTablePtr)^, SizeOf(TGroundNumberRows));
  FreeMem(MAP.GraphicResources.GraphicPositionsPtr, SizeOf(TGraphicPositionRows));
  FreeMem(MAP.TerrainPositionTables.RoadPositionsPtr, SizeOf(TRoadPositionRows));
  FreeMem(MAP.TerrainPositionTables.RiverPositionsPtr, SizeOf(TRiverPositionRows));
  FreeMem(MAP.BuildingShortNamesPtr, SizeOf(TBuildingNameTable));
  FreeMem(MAP.BuildingLongNamesPtr, SizeOf(TBuildingNameTable));
  FreeMem(MAP.BuildingCategoryNamesPtr, SizeOf(TBuildingCategoryNameTable));
  FreeMem(MAP.BuildingPricesPtr, SizeOf(TClosedBuildingPriceTable));
  FreeMem(MAP.BuildingAttributesPtr, SizeOf(TClosedPlacementAttributeTable));
  FreeMem(MAP.StatusMessagesPtr, SizeOf(TStatusMessageTable));
end;
{$F+}

{$F-}
procedure LoadGameBitmaps;
type PShortString = ^String;
begin
  MAP.SharedBitmapSlots.SceneBackgroundBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.AdditionalBitmapSlots.AutoBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.InfoStripBackgroundBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.StatusStripBackgroundBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.DisabledButtonBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.ButtonBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.VerticalTrackBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.HorizontalTrackBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.ThumbBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.UpPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.DownPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.LeftScrollPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.RightScrollPressedBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.AdditionalBitmapSlots.GroundAnimationBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.PalmAtlasBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.AircraftAtlasBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.GroundAtlasBitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas1Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas6Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas5Bitmap := Pointer(Graphics.TBitmap.Create);
  MAP.SharedBitmapSlots.BuildingAtlas9Bitmap := Pointer(Graphics.TBitmap.Create);
  WASNUN.UpdateProgressPercent(9, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'second.bmp');
  WASNUN.UpdateProgressPercent(11, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.AutoBitmap).LoadFromFile(MAP.BitmapDirectory + 'auto.bmp');
  WASNUN.UpdateProgressPercent(13, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'statusle.bmp');
  WASNUN.UpdateProgressPercent(15, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'infolei.bmp');
  WASNUN.UpdateProgressPercent(16, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).LoadFromFile(MAP.BitmapDirectory + 'buttoff.bmp');
  WASNUN.UpdateProgressPercent(18, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.ButtonBitmap).LoadFromFile(MAP.BitmapDirectory + 'button.bmp');
  Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).LoadFromFile(MAP.BitmapDirectory + 'scronosu.BMP');
  WASNUN.UpdateProgressPercent(20, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).LoadFromFile(MAP.BitmapDirectory + 'scroweos.BMP');
  WASNUN.UpdateProgressPercent(22, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).LoadFromFile(MAP.BitmapDirectory + 'scroll1.BMP');
  WASNUN.UpdateProgressPercent(24, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutno.BMP');
  WASNUN.UpdateProgressPercent(25, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutsu.BMP');
  WASNUN.UpdateProgressPercent(26, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.LeftScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutwe.BMP');
  WASNUN.UpdateProgressPercent(27, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.RightScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutos.BMP');
  WASNUN.UpdateProgressPercent(28, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimationBitmap).LoadFromFile(MAP.BitmapDirectory + 'groundan.BMP');
  WASNUN.UpdateProgressPercent(30, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap).LoadFromFile(MAP.BitmapDirectory + 'granim2.BMP');
  WASNUN.UpdateProgressPercent(33, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.PalmAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxPalm2.BMP');
  WASNUN.UpdateProgressPercent(35, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.AircraftAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxflug.BMP');
  WASNUN.UpdateProgressPercent(37, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.GroundAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxgroun.BMP');
  WASNUN.UpdateProgressPercent(40, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus1.BMP');
  WASNUN.UpdateProgressPercent(42, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus6.BMP');
  WASNUN.UpdateProgressPercent(45, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus5.BMP');
  WASNUN.UpdateProgressPercent(47, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus9.BMP');
end;
{$F+}

{$F-}
procedure InitializeGameSubsystems;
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
  WASNUN.UpdateProgressPercent(55, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  ABRECHNE.InitializeAccountingTables;
  WASNUN.UpdateProgressPercent(57, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  ANIM.InitializeAnimationSubsystem;
  WASNUN.UpdateProgressPercent(60, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUEN.InitializeBuildState;
  WASNUN.UpdateProgressPercent(62, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SABOTAGE.LoadSabotageData;
  WASNUN.UpdateProgressPercent(65, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DATMENU.ResetFileMenuState;
  WASNUN.UpdateProgressPercent(67, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  WORLDOBJ.InitializeFinanceAndRegionState;
  WASNUN.UpdateProgressPercent(70, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  MONITOR.LoadNewsMonitorResources;
  WASNUN.UpdateProgressPercent(72, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  AUKTION.LoadAuctionTextResources;
  WASNUN.UpdateProgressPercent(75, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  BAUMENU.InitializeBuildMenu(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
  WASNUN.UpdateProgressPercent(77, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  UEMAP2.InitializeOverviewWindow(UEMAP2.POverviewWindowView(@PByteValue(MAP.OverviewMapFormPtr)^)^);
  WASNUN.UpdateProgressPercent(80, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  INFOBOXU.InitializeInfoBox(PByteValue(MAP.InfoBoxFormPtr)^);
  WASNUN.UpdateProgressPercent(82, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  GELDMENU.InitializeFinanceWindow(PByteValue(PPointerSlot(@MAP.FinanceMenuFormPtr)^)^);
  WASNUN.UpdateProgressPercent(85, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);

{$IFDEF ENGLISH}
TIMEEVNT.AllocateAndLoadTimedEvents
{$ELSE}
DATEN.AllocateAndLoadTimedEvents
{$ENDIF}
;
  WASNUN.UpdateProgressPercent(90, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  DARSTELL.AllocateAndLoadRenderTables;
  WASNUN.UpdateProgressPercent(92, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  SOUND.AllocateSabotageAndBuildingEventBuffers;
  WASNUN.UpdateProgressPercent(94, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);

{$IFDEF ENGLISH}
MIDIPLAY.ResetMidiPlaylist
{$ELSE}
BAUMENU.ResetMidiPlaylist
{$ENDIF}
;
  WASNUN.UpdateProgressPercent(96, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  HELP.InitializeContextHintWindow(@DATMENU.TImageBitmapFormView(MAP.ContextHintFormSlot.FormPointer^));
  WASNUN.UpdateProgressPercent(98, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  HIGHSCOR.InitializeHighScoreResources(@Byte(PPointerSlot(@MAP.HighscoreFormPtr)^^));
  WASNUN.UpdateProgressPercent(99, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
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
  WASNUN.UpdateProgressPercent(1, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  LoadGameDataTables;
  WASNUN.UpdateProgressPercent(7, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  LoadGameBitmaps;
  WASNUN.UpdateProgressPercent(50, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
  InitializeGameSubsystems;
  WASNUN.UpdateProgressPercent(100, @PByteValue(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot])^);
end;

procedure ReleaseGameSession;
begin
  DATEN.ActorFrameEnabled := 0;
  SCHIRM.PauseMainAnimationTimer;
  TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
  SABOTAGE.FreeSabotageData;
  BAUMENU.ReleaseBuildMenuTables(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
  WORLDOBJ.ReleaseRegionAndActorState;
  ANIM.ReleaseAnimationSubsystem;
  BAUEN.ReleaseBuildState;
  MONITOR.FreeNewsMonitorResources;
  AUKTION.FreeAuctionTextResources;
  UEMAP2.ReleaseOverviewWindowAssets(UEMAP2.TOverviewWindowView(MAP.OverviewMapFormPtr^));
  INFOBOXU.FreeInfoBoxResources(TForm(@PByteValue(MAP.InfoBoxFormPtr)^));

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
  HELP.ReleaseContextHintBitmap(@DATMENU.TScoreBitmapView(MAP.ContextHintFormSlot.FormPointer^));
  HIGHSCOR.ReleaseHighScoreResources(@PByteValue(MAP.HighscoreFormPtr)^);
  KOMPASS.ReleaseCompassWindowResources(MAP.CompassFormPtr^);
  FreeMem(MAP.GameCalendar, SizeOf(TCalendarState));
  TObject(MAP.SharedBitmapSlots.PalmAtlasBitmap).Free;
  TObject(MAP.SharedBitmapSlots.AircraftAtlasBitmap).Free;
  TObject(MAP.SharedBitmapSlots.GroundAtlasBitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap).Free;
  TObject(MAP.SharedBitmapSlots.UpPressedBitmap).Free;
  TObject(MAP.SharedBitmapSlots.DownPressedBitmap).Free;
  TObject(MAP.LeftScrollPressedBitmap).Free;
  TObject(MAP.RightScrollPressedBitmap).Free;
  TObject(MAP.SharedBitmapSlots.SceneBackgroundBitmap).Free;
  TObject(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap).Free;
  TObject(MAP.SharedBitmapSlots.DisabledButtonBitmap).Free;
  TObject(MAP.SharedBitmapSlots.ButtonBitmap).Free;
  TObject(MAP.SharedBitmapSlots.VerticalTrackBitmap).Free;
  TObject(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Free;
  TObject(MAP.SharedBitmapSlots.ThumbBitmap).Free;
  TObject(MAP.AdditionalBitmapSlots.AutoBitmap).Free;
  TObject(MAP.AdditionalBitmapSlots.GroundAnimationBitmap).Free;
  ReleaseGameResources;
end;
end.
