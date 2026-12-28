unit GAMELOAD;
{$F+}
interface
procedure InitializeGameResources;
procedure ReleaseGameResources;
procedure GenerateMapWithBusyCursor;
procedure LoadGameResources;
procedure ReleaseGameSession;

implementation
{$IFDEF EXPANDED}
uses {$IFDEF PLUS}ACHIEVE, LANGAME, {$ENDIF}
  ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, WinProcs, WinTypes, STATEIO, SESSION, MODEBAR,
  DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX, BAUMENU, SCHIRM, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN,
  WAVEFX, OPTIONEN, HIGHSCOR, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, WinProcs, WinTypes, STATEIO,
  BACKGROU, DUMMY, ABRECHNE, SESSION, DATEN, MODEBAR, TIMEEVNT, BAUMENU, MIDIPLAY, SCHIRM, ENDE, COMMONTX, AUKTION, SABOTAGE,
  GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, OPTIONEN, HIGHSCOR, GELDMENU,
  WORLDOBJ, WASNUN, PAUSE, HELP, ANIM, SOUND, WAVEFX, BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x000728bf }
{ ADDRESS: ERWEITERT 0x000728bf }
{ ADDRESS: MAIN 0x00062bdc }
procedure InitializeIsometricCoordinateGrid;
var
  { Preserve the native 24-byte frame and counters at bp-12 and bp-14. }
  UnusedFrameBytesA: array[0..9] of Byte;
  Col, Row: Integer;
  UnusedFrameBytesB: array[0..9] of Byte;
begin
  MAP.ViewportOriginX := 20;
  MAP.ViewportOriginY := 20;
  MAP.SavedMapPoint.X := 20;
  MAP.SavedMapPoint.Y := 20;
  for Row := 0 to 60 do
    for Col := 0 to 10 do
    begin
      MAP.IsometricGrid[Col, Row].X := (Row + 1) div 2 + Col;
      MAP.IsometricGrid[Col, Row].Y := -Col + Row div 2;
    end;
end;

{ ADDRESS: ENGLISH 0x00072942 }
{ ADDRESS: ERWEITERT 0x00072942 }
{ ADDRESS: MAIN 0x00062c5f }
procedure AllocateMapLayers;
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

{ ADDRESS: ENGLISH 0x000729ce }
{ ADDRESS: ERWEITERT 0x000729ce }
{ ADDRESS: MAIN 0x00062ceb }
procedure ReleaseMapLayers;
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

{ ADDRESS: ENGLISH 0x00072a63 }
{ ADDRESS: ERWEITERT 0x00072a63 }
{ ADDRESS: MAIN 0x00062d80 }
procedure AllocateGameDataTables;
begin
  GetMem(MAP.BuildingPositionsPtr, SizeOf(TAllocatedBuildingSpritePositions));
  GetMem(MAP.TileRenderDefinitionsPtr, SizeOf(TAllocatedFootprintTable));
  GetMem(MAP.GraphicResources.GroundPositionsPtr, SizeOf(MAP.TGroundPositionTable));
  GetMem(MAP.GroundNumberTablePtr, SizeOf(MAP.TGroundNumberWords));
  GetMem(MAP.GraphicResources.GraphicPositionsPtr, SizeOf(MAP.TGraphicPositionTable));
  GetMem(MAP.TerrainPositionTables.RoadPositionsPtr, SizeOf(MAP.TRoadPositionTable));
  GetMem(MAP.TerrainPositionTables.RiverPositionsPtr, SizeOf(MAP.TRiverPositionTable));
  GetMem(MAP.BuildingPricesPtr, SizeOf(TAllocatedBuildingPriceTable));
  GetMem(MAP.BuildingAttributesPtr, SizeOf(TAllocatedPlacementRuleTable));
  GetMem(MAP.StatusMessagesPtr, SizeOf(TStatusMessageTable));
  GetMem(MAP.BuildingShortNamesPtr, SizeOf(MAP.TBuildingNameRows));
  GetMem(MAP.BuildingLongNamesPtr, SizeOf(MAP.TBuildingNameRows));
  GetMem(MAP.BuildingCategoryNamesPtr, SizeOf(MAP.TBuildingCategoryNameRows));
end;

{ ADDRESS: ENGLISH 0x00072b2b }
{ ADDRESS: ERWEITERT 0x00072b2b }
{ ADDRESS: MAIN 0x00062e48 }
procedure LoadGameDataTables;
begin
  MONITOR.LoadBuildingPositions;
  MONITOR.LoadBuildingNumbers;
  MONITOR.LoadGroundPositions;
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

{ ADDRESS: ENGLISH 0x00072b6c }
{ ADDRESS: ERWEITERT 0x00072b6c }
{ ADDRESS: MAIN 0x00062e89 }
procedure InitializeGameDataTables;
begin
  AllocateGameDataTables;
  LoadGameDataTables;
end;

{ ADDRESS: ENGLISH 0x00072b77 }
{ ADDRESS: ERWEITERT 0x00072b77 }
{ ADDRESS: MAIN 0x00062e94 }
procedure ReleaseGameDataTables;
begin
  FreeMem(MAP.BuildingPositionsPtr, SizeOf(TAllocatedBuildingSpritePositions));
  FreeMem(MAP.TileRenderDefinitionsPtr, SizeOf(TAllocatedFootprintTable));
  FreeMem(MAP.GraphicResources.GroundPositionsPtr, SizeOf(MAP.TGroundPositionTable));
  FreeMem(MAP.GroundNumberTablePtr, SizeOf(MAP.TGroundNumberWords));
  FreeMem(MAP.GraphicResources.GraphicPositionsPtr, SizeOf(MAP.TGraphicPositionTable));
  FreeMem(MAP.TerrainPositionTables.RoadPositionsPtr, SizeOf(MAP.TRoadPositionTable));
  FreeMem(MAP.TerrainPositionTables.RiverPositionsPtr, SizeOf(MAP.TRiverPositionTable));
  FreeMem(MAP.BuildingShortNamesPtr, SizeOf(MAP.TBuildingNameRows));
  FreeMem(MAP.BuildingLongNamesPtr, SizeOf(MAP.TBuildingNameRows));
  FreeMem(MAP.BuildingCategoryNamesPtr, SizeOf(MAP.TBuildingCategoryNameRows));
  FreeMem(MAP.BuildingPricesPtr, SizeOf(TAllocatedBuildingPriceTable));
  FreeMem(MAP.BuildingAttributesPtr, SizeOf(TAllocatedPlacementRuleTable));
  FreeMem(MAP.StatusMessagesPtr, SizeOf(TStatusMessageTable));
end;

{ ADDRESS: ENGLISH 0x00072d5d }
{ ADDRESS: ERWEITERT 0x00072d5d }
{ ADDRESS: MAIN 0x0006307a }
procedure LoadGameBitmaps;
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
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(9);
  Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'second.bmp');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(11);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.AutoBitmap).LoadFromFile(MAP.BitmapDirectory + 'auto.bmp');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(13);
  Graphics.TBitmap(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'statusle.bmp');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(15);
  Graphics.TBitmap(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory + 'infolei.bmp');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(16);
  Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).LoadFromFile(MAP.BitmapDirectory + 'buttoff.bmp');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(18);
  Graphics.TBitmap(MAP.SharedBitmapSlots.ButtonBitmap).LoadFromFile(MAP.BitmapDirectory + 'button.bmp');
  Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).LoadFromFile(MAP.BitmapDirectory + 'scronosu.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(20);
  Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).LoadFromFile(MAP.BitmapDirectory + 'scroweos.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(22);
  Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).LoadFromFile(MAP.BitmapDirectory + 'scroll1.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(24);
  Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutno.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(25);
  Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutsu.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(26);
  Graphics.TBitmap(MAP.LeftScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutwe.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(27);
  Graphics.TBitmap(MAP.RightScrollPressedBitmap).LoadFromFile(MAP.BitmapDirectory + 'scrbutos.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(28);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimationBitmap).LoadFromFile(MAP.BitmapDirectory + 'groundan.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(30);
  Graphics.TBitmap(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap).LoadFromFile(MAP.BitmapDirectory + 'granim2.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(33);
  Graphics.TBitmap(MAP.SharedBitmapSlots.PalmAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxPalm2.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(35);
  Graphics.TBitmap(MAP.SharedBitmapSlots.AircraftAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxflug.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(37);
  Graphics.TBitmap(MAP.SharedBitmapSlots.GroundAtlasBitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxgroun.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(40);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus1.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(42);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus6.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(45);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus5.BMP');
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(47);
  Graphics.TBitmap(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap).LoadFromFile(MAP.BitmapDirectory + 'gfxhaus9.BMP');
end;

{ ADDRESS: ENGLISH 0x000733c8 }
{ ADDRESS: ERWEITERT 0x000733c8 }
{ ADDRESS: MAIN 0x000636e5 }
procedure InitializeGameSubsystems;
begin
  Screen.Cursor := crNoDrop;
  MAP.ActiveMapToolMode := MapToolPointer;
  ResetModeButtonStates;
  MAP.GameCalendar := New(PNativeCalendarState, Initialize);
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(55);
  ABRECHNE.InitializeAccountingTables;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(57);
  ANIM.InitializeAnimationSubsystem;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(60);
  BAUEN.InitializeBuildState;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(62);
  SABOTAGE.LoadSabotageData;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(65);
  DATMENU.ResetFileMenuState;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(67);
  WORLDOBJ.InitializeFinanceAndRegionState;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(70);
  MONITOR.LoadNewsMonitorResources;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(72);
  AUKTION.LoadAuctionTextResources;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(75);
  BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).InitializeBuildMenu;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(77);
  UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).InitializeOverviewWindow;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(80);
  INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).InitializeInfoBox;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(82);
  GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).InitializeFinanceWindow;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(85);
  TIMEEVNT.AllocateAndLoadTimedEvents;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(90);
  DARSTELL.AllocateAndLoadRenderTables;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(92);
  SOUND.AllocateSabotageAndBuildingEventBuffers;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(94);
  ResetMidiPlaylist;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(96);
  HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).InitializeContextHintWindow;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(98);
  HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).InitializeHighScoreResources;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(99);
  KOMPASS.TKompassform(MAP.CompassFormPtr).InitializeCompass;
  Screen.Cursor := crDefault;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00073586 }
{ ADDRESS: ERWEITERT 0x00073586 }
{ ADDRESS: MAIN 0x000638a3 }
procedure InitializeGameResources;
begin
  Randomize;
  DUMMY.TDummyForm(DummyFormPtr).InitializeDummyCloseImage;
  InitializeEconomyAndWindowTable;
  InitializeMapDataGrids;
  AllocateMapLayers;
  InitializeGameDataTables;
  InitializeIsometricCoordinateGrid;
  InitializeFontResources;
  InitializeWaveMixer;
  COMMONTX.InitializeCommonTextResources;
end;

{ ADDRESS: ENGLISH 0x000735bd }
{ ADDRESS: ERWEITERT 0x000735bd }
{ ADDRESS: MAIN 0x000638da }
procedure ReleaseGameResources;
begin
  ReleaseGameDataTables;
  ReleaseMapDataGrids;
  ReleaseMapLayers;
  FreeEconomyModelBuffers;
  STATEIO.GameResourceShutdownHook;
  ReleaseFontResources;
  ShutdownWaveMixer;
  COMMONTX.ReleaseCommonTextResources;
  DUMMY.TDummyForm(DummyFormPtr).ReleaseDummyCloseImage;
end;

{ ADDRESS: ENGLISH 0x000735f1 }
{ ADDRESS: ERWEITERT 0x000735f1 }
{ ADDRESS: MAIN 0x0006390e }
procedure GenerateMapWithBusyCursor;
begin
  Screen.Cursor := crNoDrop;
  MAP.InitializeMapTerrain;
  Screen.Cursor := crDefault;
end;

{ ADDRESS: ENGLISH 0x00073615 }
{ ADDRESS: ERWEITERT 0x00073615 }
{ ADDRESS: MAIN 0x00063932 }
procedure LoadGameResources;
begin
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(1);
  LoadGameDataTables;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(7);
  LoadGameBitmaps;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(50);
  InitializeGameSubsystems;
  WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(100);
end;

{ The original frees neither StatusStripBackgroundBitmap nor GroundAnimation2Bitmap here, although
  LoadGameBitmaps creates both; they stay allocated until the program exits. }
{ ADDRESS: ENGLISH 0x00073657 }
{ ADDRESS: ERWEITERT 0x00073657 }
{ ADDRESS: MAIN 0x00063974 }
procedure ReleaseGameSession;
begin
{$IFDEF PLUS}
  ACHIEVE.OnSessionRelease;
  StopLanGame;
{$ENDIF}
  DATEN.ActorFrameEnabled := 0;
  SCHIRM.PauseMainAnimationTimer;
  TForm(MAP.FileMenuState.FormPtr).Hide;
  SABOTAGE.FreeSabotageData;
  BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ReleaseBuildMenuTables;
  WORLDOBJ.ReleaseRegionAndActorState;
  ANIM.ReleaseAnimationSubsystem;
  BAUEN.ReleaseBuildState;
  MONITOR.FreeNewsMonitorResources;
  AUKTION.FreeAuctionTextResources;
  UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).ReleaseOverviewWindowAssets;
  INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).FreeInfoBoxResources;
  CloseMidiPlayer;
  GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).ReleaseFinanceWindowResources;
  ABRECHNE.FreeAccountingTables;
  TIMEEVNT.FreeTimedEventsTable;
  SOUND.FreeSabotageBuffer;
  DARSTELL.FreeRenderTables;
  HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ReleaseContextHintBitmap;
  HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ReleaseHighScoreResources;
  KOMPASS.TKompassform(MAP.CompassFormPtr).ReleaseCompassWindowResources;
  FreeMem(MAP.GameCalendar, SizeOf(TCalendarState));
{$IFDEF PLUS}
  MAP.GameCalendar := nil;
{$ENDIF}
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
{$IFDEF PLUS}
  TObject(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap).Free;
  TObject(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap).Free;
{$ENDIF}
  ReleaseGameResources;
end;
end.
