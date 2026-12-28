unit MAP;
{ Pascal reconstruction of German code segment 22 (22740 bytes).
  Role: shared game globals, terrain raise/lower/level, island and river generation,
  the land-region flood fill and the Maperste.dat grids.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses Classes, UIBASE, {$IFDEF WIN32}Windows{$ELSE}WinTypes{$ENDIF};

const
  { Map grids index tiles 0..LastMapTileIndex on both axes. }
  LastMapTileIndex = 250;
  LastInteriorTileIndex = LastMapTileIndex - 1;
  { Half-resolution grids (tile-pair region ids, the coarse map) index 0..LastHalfTileIndex. }
  LastHalfTileIndex = LastMapTileIndex div 2;
  { Actor slots are 0..LastActorSlotIndex. Slots 1..LastReservedActorSlot start as kind 6;
    run-time actors are scanned from ActorSlotHighWaterStart up to the high-water mark. }
  LastActorSlotIndex = 1600;
  LastReservedActorSlot = 35;
  ActorSlotHighWaterStart = 47;
  FirstAirActorSlot = 1400;
  LastAirActorSlot = 1500;
  AirShadowActorSlotOffset = 100;
  AirActorCruiseElevation = 220;
  RedTileOverlaySpriteBase = 380;
  FullBuildingCondition = 127;
  NeutralCoarseMapValue = 127;
  EmptyActorTileState = 255;
  KeyConsumed = 255;
  { Sound effects are numbered 1..SoundEffectCount. PlaySoundEffect plays the two aliases
    past that range as effects 3 and 2; they have no wave of their own. }
  SoundWhale = 1;
  SoundChikli = 2;
  SoundHorn = 3;
  SoundHorn3 = 4;
  SoundDemolition = 5;
  SoundElectricity = 6;
  SoundLion = 7;
  SoundButtonHigh = 8;
  SoundButtonMid = 9;
  SoundButtonLow = 10;
  SoundClickClack = 11;
  SoundDuck = 12;
  SoundWindowOpen = 13;
  SoundWindowClose = 14;
  SoundBicycle = 15;
  SoundSurf = 16;
  SoundRoadBuild = 17;
  SoundBrakes = 18;
  SoundHammer = 19;
  SoundAuctionGavel = 20;
  SoundCrash = 21;
  SoundExplosion1 = 22;
  SoundExplosion2 = 23;
  SoundPlaneTakeoff = 24;
  SoundElephant = 25;
  SoundAuctionGoingOnce = 26;
  SoundAuctionGoingTwice = 27;
  SoundAuctionSold = 28;
  SoundHelicopter = 29;
  SoundSewagePlant = 30;
  SoundKlong = 31;
  SoundCrane = 32;
  SoundCircularSaw = 33;
  SoundSeagull = 34;
  SoundFoghorn = 35;
  SoundNews = 36;
  SoundPayment = 37;
  SoundJackhammer = 38;
  SoundSaw = 39;
  SoundGolfPutt = 40;
  SoundGolfHoleInOne = 41;
  SoundDisco = 42;
  SoundEffectCount = 42;
  SoundEffect3Alias = 43;
  SoundEffect2Alias = 44;
  StereoVolumeHighWordScale = $10000;
  VolumePercentToWordScale = 655;
  LastMidiTrack = 6;
  DefaultMapViewportWidth = 624;
  DefaultMapViewportHeight = 405;
  AccountingHeaderBytes = 108;
  AccountingBlockBytes = 384;
  { Locale modes parsed from MODATYP.DAT ('D', 'A', 'E', 'F'). }
  LocaleGerman = 0;
  LocaleAmerican = 1;
  LocaleBritish = 2;
  LocaleFrench = 3;
  { The language the 1997 builds are compiled for. }
  BuildLocale = {$IFDEF ENGLISH}LocaleAmerican{$ELSE}LocaleGerman{$ENDIF};
  { Main-screen mode bar buttons (0..5 dialogs, 6..21 map tools, 22 default pointer). }
  ModeButtonFileMenu = 0;
  ModeButtonPause = 1;
  ModeButtonOptions = 2;
  ModeButtonNewsMonitor = 3;
  ModeButtonFinances = 4;
  ModeButtonOverviewMap = 5;
  MapToolRaiseTerrain = 6;
  MapToolLowerTerrain = 7;
  MapToolDemolish = 8;
  MapToolFirstBuild = 9;
  MapToolConstructionLine = 16;
  MapToolLastBuild = 20;
  MapToolSabotage = 21;
  MapToolPointer = 22;
  { Indices into SharedButtonBitmaps (DS:0x54B8), loaded by BACKGROU at startup. }
  SharedBitmapClose = 0;
  SharedBitmapClosePressed = 1;
  SharedBitmapButton = 2;
  SharedBitmapButtonPressed = 3;
  SharedBitmapList = 4;
  SharedBitmapScrollDown = 5;
  SharedBitmapScrollDownPressed = 6;
  SharedBitmapScrollUp = 7;
  SharedBitmapScrollUpPressed = 8;

type
{$IFDEF WIN32}
  { Game data and file paths use length-prefixed strings. }
  PString = ^ShortString;
{$ENDIF}
  TGroundFrameEntry = packed record
    FrameCount: Word;
    FirstSprite: Word;
  end;
  TMapTilePoint = packed record
    X: Word;
    Y: Word;
  end;
  PMapTilePoint = ^TMapTilePoint;
  TAccountingBoundValues = array[0..37] of LongInt;
  PAccountingBoundValues = ^TAccountingBoundValues;
  TAccountingBoundStorageView = packed record
    SavedTail: array[0..59] of Byte;
    WeightNumerators, WeightDenominators, PercentLower, PercentUpper: PAccountingBoundValues;
  end;
  TMapByteValues = array[0..35000] of Byte;
  PMapByteValues = ^TMapByteValues;
  TTileByteGrid = array[0..LastMapTileIndex, 0..LastMapTileIndex] of Byte;
  PTileByteGrid = ^TTileByteGrid;
  TTileWordGrid = array[0..LastHalfTileIndex, 0..LastMapTileIndex] of Word;
  PTileWordGrid = ^TTileWordGrid;
  TCoarseMapValues = array[0..LastHalfTileIndex, 0..LastHalfTileIndex] of Byte;
  PCoarseMapValues = ^TCoarseMapValues;
const
  TerrainGridBytes = SizeOf(TTileByteGrid);
  CoarseMapBytes = SizeOf(TCoarseMapValues);
  RegionIdGridBytes = SizeOf(TTileWordGrid);
type
  TByteAnimationFrame = packed record
    case Boolean of
      False: (PixelOffsetX, PixelOffsetY, Direction, StepAction: Byte);
      True: (Values: array[0..3] of Byte);
  end;
  TByteAnimationFrameRow = array[0..46] of TByteAnimationFrame;
  TByteAnimationFrameTable = array[0..39] of TByteAnimationFrameRow;
  PByteAnimationFrameTable = ^TByteAnimationFrameTable;
  TTerrainTransition = packed record
    case Boolean of
      False: (NextPathPositiveX, NextPathNegativeX, NextPathNegativeY, NextPathPositiveY: Byte);
      True: (Values: array[0..3] of Byte);
  end;
  TTerrainTransitions = array[0..100] of TTerrainTransition;
  PTerrainTransitions = ^TTerrainTransitions;
  TActorRuntimeStateView = packed record
    case Byte of
      0: (TileX, TileY: Word; PixelOffsetX, PixelOffsetY: SmallInt; KindSpecificSelector, SpriteIndex: Word;
        ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
        { UnusedSlotFlag is set during actor setup and cleared during drawing; no direct reads are recovered. }
        UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
        KindSpecificState: Word;
        KindSpecificValue: LongInt;
        KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word);
      1: (Position: LongInt);
      2: (SpawnTargetPrefix: array[0..29] of Byte; SpawnTargetPosition: LongInt);
      3: (SpawnOriginPrefix: array[0..33] of Byte; SpawnOriginPosition: LongInt);
      4: (LayerPrefix: array[0..23] of Byte; LayerValue: Byte);
  end;
  TActorStates = array[0..LastActorSlotIndex] of TActorRuntimeStateView;
  PActorStates = ^TActorStates;
  TActorStatusTable = packed record
    AdvertisingLevels: array[1..8] of Byte;
    WeightedValueRatioAverages: array[1..8] of LongInt;
    ClassCapacityRatioScores, Ratings, UnusedActorValues: array[1..8] of Byte;
    { Lodging and facility capacity totals; field names kept for pas2bcc 1-based array folding. }
    ClassZeroValueTotals, ClassOneOrTwoValueTotals: array[1..8] of LongInt;
    case Boolean of
      False: (BankruptcyEventIssued: array[1..8] of Boolean);
      True: (BankruptcyEventIssuedBytes: array[1..8] of Byte);
  end;
  PActorStatusTable = ^TActorStatusTable;
  TTimedEventWordPair = packed record
    case Boolean of
      False: (Lo, Hi: Word);
      True: (Value: LongInt);
  end;
  TTimedEventRow = packed record
    case Byte of
      0: (Values: array[0..12] of LongInt);
      1: (StartThreshold, FirstStartTick, LastStartTick, ElapsedTicks, CompletionTick: LongInt;
        Amount: LongInt;
        StartMessage, EndMessage, UnusedMessage: TTimedEventWordPair;
        BuildingKind: Byte;
        BuildingKindUnusedBytes: array[0..2] of Byte;
        Kind, KindHighWord: Word;
        case Boolean of
          False: (FirstNameIndex, FirstNameIndexHighWord: Word; Position: TTimedEventWordPair);
          True: (FirstNamePair, PackedPosition: LongInt));
      2: (ReservedValues: array[0..8] of LongInt; BuildingKindValue, KindValue: LongInt);
  end;
const
  { Structure tile kinds: rows of DATA/HAUSDATA.DAT, named as in TEXTE/HAUSNAME.TXT. }
  CampingSiteTileKind = 0;
  BicycleRentalTileKind = 10;
  RiverBridgeTileKind = 11;
  PalmTreeTileKind = 12;
  KioskTileKind = 21;
  EasterStatuesTileKind = 29;
  StonehengeTileKind = 30;
  ConstructionSiteTileKind = 31;
  PowerPlantTileKind = 32;
  SewagePlantTileKind = 33;
  StatueOfLibertyTileKind = 35;
  TouristTileKind = 36;
  LeaningTowerTileKind = 37;
  FirstAirportTileKind = 40;
  LastAirportTileKind = 51;
  BridgeSpanTileKind = 52;
  EiffelTowerTileKind = 60;
  GolfCourseTileKind = 65;
  DiscoTileKind = 74;
  FirstHarborTileKind = 88;
  LastHarborTileKind = 107;
  SphinxTileKind = 108;
  SurfRentalTileKind = 109;
  BigBenTileKind = 110;
  TennisArenaIdleTileKind = 111;
  TennisArenaActiveTileKind = 112;
  FirstSurfVenueIdleTileKind = 113;
  LastSurfVenueIdleTileKind = 116;
  FirstSurfVenueActiveTileKind = 117;
  LastSurfVenueActiveTileKind = 120;
  FirstMissHolidayIdleTileKind = 121;
  LastMissHolidayIdleTileKind = 122;
  FirstMissHolidayActiveTileKind = 123;
  LastMissHolidayActiveTileKind = 124;
  PyramidTileKind = 125;
  BrandenburgGateTileKind = 126;
  EmptyStructureTileKind = 255;
  AirportBuildingClassId = 9;
  HarborBuildingClassId = 10;
  UtilityBuildingClassId = 11;
  { Actor kinds: named from DATA/ANIMDAT1.DAT sprite rows, spawning sites, and sound effects. }
  EmptyActorKind = 0;
  FloatingValueActorKind = 1;
  WhaleActorKind = 2;
  SharkActorKind = 3;
  TennisActorKind = 4;
  ConstructionPreviewActorKind = 6;
  Airplane1ActorKind = 7;
  Airplane2ActorKind = 8;
  Airplane3ActorKind = 9;
  AirplaneShadow1ActorKind = 10;
  AirplaneShadow2ActorKind = 11;
  AirplaneShadow3ActorKind = 12;
  DemolishPreviewActorKind = 13;
  RaiseTerrainPreviewActorKind = 14;
  LowerTerrainPreviewActorKind = 15;
  SabotagePreviewActorKind = 16;
  FirstRoadTrafficActorKind = 17;
  LastRoadTrafficActorKind = 22;
  Bicycle1ActorKind = 21;
  Bicycle2ActorKind = 22;
  ExplosionActorKind = 25;
  PowerPlantActorKind = 26;
  SewagePlantActorKind = 27;
  ElephantActorKind = 28;
  LionActorKind = 29;
  Surfer1ActorKind = 32;
  Surfer2ActorKind = 33;
  HarborShip1ActorKind = 34;
  HarborShip2ActorKind = 35;
  HarborShip3ActorKind = 36;
  DemolitionActorKind = 37;
  ConstructionSiteActorKind = 38;
  ShortTileHighlightActorKind = 42;
  OilSpill1ActorKind = 43;
  OilSpill2ActorKind = 44;
  OilSpill3ActorKind = 45;
  HelicopterActorKind = 46;
  HelicopterShadowActorKind = 47;
  DiscoActorKind = 59;
  MissHolidayActorKind = 65;
  LongTileHighlightActorKind = 70;
  FirstGolfActorKind = 71;
  LastGolfActorKind = 76;
  FirstTennisEventActorKind = 77;
  LastTennisEventActorKind = 80;
  { Sabotage kinds: 6-line blocks of TEXTE/SABOTAGE.TXT, counted from 0. }
  SabotagePiranhas = 0;
  SabotageBomb = 1;
  SabotageStinkBomb = 2;
  SabotageSharkDiver = 3;
  SabotageRats = 4;
  SabotageRunwaySoap = 5;
  SabotageConstructionDelay = 6;
  SabotageSmearCampaign = 7;
  SabotageRoad = 8;
  { News message kinds: template groups of TEXTE/NACHRICH.TXT (lines Kind * 3 + 2 to + 4), named from the German text. }
  NewsEasterStatuesAuction = 1;
  NewsEasterStatuesAuctioned = 2;
  NewsKillerSharksSighted = 4;
  NewsOilSpill = 5;
  NewsEarthquake = 6;
  NewsSurfChampionshipAuction = 7;
  NewsIslandOpenAuction = 8;
  NewsStonehengeAuction = 10;
  NewsStonehengeHandedOver = 11;
  NewsEiffelTowerAuction = 13;
  NewsEiffelTowerDismantling = 14;
  NewsStatueOfLibertyAuction = 16;
  NewsStatueOfLibertySold = 17;
  NewsLeaningTowerAuction = 19;
  NewsLeaningTowerSold = 20;
  NewsBuildingAuction = 21;
  NewsActorLiquidationAuction = 22;
  NewsGasExplosion = 23;
  NewsConstructionStrike = 24;
  NewsResortOwnerCriticized = 25;
  NewsPiranhaSabotageThwarted = 27;
  NewsSaboteurLeftIsland = 28;
  NewsBombAttackThwarted = 29;
  NewsBriberyUncovered = 30;
  NewsHotelierSuspected = 31;
  NewsHotelierBehindSabotage = 32;
  NewsPoolAccidents = 33;
  NewsSurfChampionshipSponsored = 37;
  NewsEarthquakeOver = 39;
  NewsIslandOpenSigned = 40;
  NewsResortChangedOwner = 41;
  NewsResortBoughtOut = 42;
  NewsStormSurge = 43;
  NewsStenchAttack = 47;
  NewsRatPlague = 48;
  NewsSphinxAuction = 51;
  NewsSphinxSold = 52;
  NewsPyramidAuction = 54;
  NewsPyramidSold = 55;
  NewsBrandenburgGateAuction = 57;
  NewsBrandenburgGateSold = 58;
  NewsBigBenAuction = 60;
  NewsBigBenSold = 61;
  NewsStinkBombsSolved = 62;
  NewsSaboteurArrested = 63;
  NewsRunwaySoapRemoved = 64;
  NewsRoadSabotageThwarted = 65;
  NewsPlaneCrash = 66;
  NewsMissHolidayAuction = 85;
  NewsMissHolidaySponsored = 86;
  NewsSurfChampionshipRunning = 87;
  NewsTennisEventCrowds = 88;
  NewsMissHolidayContestRunning = 89;
  { Terrain base kinds, by the INFOBOXU description each range selects: sand, grassland, water (ocean or shore),
    grass-sand transition, roads (on sand, grass, grass-sand), river bridges, river and bridge spans. }
  SandTerrainKind = 0;
  GrassTerrainKind = 1;
  WaterTerrainKind = 2;
  ShoreTerrainKind = 3;
  GrassSandTerrainKind = 4;
  FirstRoadTerrainKind = 10;
  FirstGrassRoadTerrainKind = 25;
  LastGrassRoadTerrainKind = 39;
  FirstRiverBridgeTerrainKind = 55;
  LastRiverBridgeTerrainKind = 58;
  LastRiverTerrainKind = 94;
  FirstBridgeSpanTerrainKind = 95;
  LastBridgeSpanTerrainKind = 100;
  FlatTerrainSlopeKind = 16;
  MaxTerrainHeight = 20;
  TerrainGeneratorClosedPath = 0;
  TerrainGeneratorScattered = 1;
  TerrainGeneratorCentral = 2;
  { Status message indices: 0 is success; positive values are line numbers of TEXTE/FEHLER.TXT,
    loaded by MONITOR.LoadErrorMessages. }
  StatusSuccess = 0;
  StatusBuildingInWay = 1;
  StatusRoadInWay = 2;
  StatusAlreadyDeep = 3;
  StatusMaximumHeight = 4;
  StatusNearSouthEastEdge = 5;
  StatusNearNorthEastEdge = 6;
  StatusNearNorthWestEdge = 7;
  StatusNearSouthWestEdge = 8;
  StatusTerrainTooSteep = 10;
  StatusWaterNotBuildable = 11;
  StatusTerrainTooUneven = 12;
  StatusWaterTooDeep = 13;
  StatusPlayerCannotAfford = 14;
  StatusBridgeInWay = 15;
  StatusRiverInWay = 16;
  StatusSandOnly = 17;
  StatusGrassOnly = 18;
  StatusShoreOnly = 19;
  StatusLevelGroundRequired = 20;
  StatusCannotBuildHere = 21;
  StatusOutsideMap = 22;
  StatusNotYourProperty = 23;
  StatusNotPossible = 24;
  StatusAlreadyYours = 25;
  StatusSabotageNotPossible = 26;
  StatusPalmAlreadyHere = 27;
  StatusActorInWay = 28;
  StatusSpectatorsProtest = 29;
  StatusInTheWay = 30;
  StatusBridgeNotPossible = 31;
{$IFDEF PLUS}
  { A 35-level replacement island can propagate an edit 35 tiles before the neighbor check. }
  EditRadius = 36;
{$ELSE}
  EditRadius = 20;
{$ENDIF}
  TimedEventCount = 41;
  BuildingAuctionEventIndex = 9;
  ActorLiquidationEventIndex = 10;
  NetWorth100kEventIndex = 12;
  NetWorth1MEventIndex = 16;
  NetWorth10MEventIndex = 18;
type
  TTimedEventRows = array[0..TimedEventCount - 1] of TTimedEventRow;
  PTimedEventRows = ^TTimedEventRows;
const
  TimedEventTableBytes = SizeOf(TTimedEventRows);
type
  TSabotageAction = packed record
    Name: string[20];
    ImageName: string[12];
    Description, UsableOnText: string;
    Cost: LongInt;
    AllowedBuildingKinds: array[0..5] of Word;
  end;
  TSabotageActions = array[0..8] of TSabotageAction;
  PSabotageActions = ^TSabotageActions;
  PLongIntValue = ^LongInt;
  TMapDataGrid = array[0..4, 0..4] of Word;
  PMapDataGrid = ^TMapDataGrid;
  PByteValue = ^Byte;
  TViewportColumnOffsets = array[0..3, 0..1, 0..19] of SmallInt;
  PViewportColumnOffsets = ^TViewportColumnOffsets;
  TViewportRowOffsets = array[0..3, 0..1, 0..26] of SmallInt;
  PViewportRowOffsets = ^TViewportRowOffsets;
  TViewportSteps = array[0..3, 0..1] of SmallInt;
  PViewportSteps = ^TViewportSteps;
  TBuildingNameRows = array[0..126] of string[255];
  PBuildingNameRows = ^TBuildingNameRows;
  TBuildingCategoryNameRows = array[0..7] of string[255];
  PBuildingCategoryNameRows = ^TBuildingCategoryNameRows;
  TBuildingPositionWords = array[0..672, 0..11] of Word;
  PBuildingPositionWords = ^TBuildingPositionWords;
  TGroundPositionTable = array[0..140, 0..5] of Word;
  PGroundPositionTable = ^TGroundPositionTable;
  TGraphicPositionTable = array[0..132, 0..5] of Word;
  PGraphicPositionTable = ^TGraphicPositionTable;
  TRoadPositionTable = array[0..44, 0..5] of Word;
  PRoadPositionTable = ^TRoadPositionTable;
  TRiverPositionTable = array[0..39, 0..5] of Word;
  PRiverPositionTable = ^TRiverPositionTable;
  TGroundNumberWords = array[0..94, 0..1] of Word;
  PGroundNumberWords = ^TGroundNumberWords;
  TGroundFrameEntries = array[0..94] of TGroundFrameEntry;
  PGroundFrameEntries = ^TGroundFrameEntries;
  TLocalWordGrid = array[-50..50, -50..50] of Word;
  PLocalWordGrid = ^TLocalWordGrid;
  TLocalByteGrid = record
    Cells: array[-EditRadius..EditRadius, -EditRadius..EditRadius] of Byte;
  end;
  PLocalByteGrid = ^TLocalByteGrid;
  PWordValue = ^Word;
  TByteTilePoint = packed record
    CellX: Byte;
    CellY: Byte;
  end;
  TBackgroundStartupModeView = packed record
    FormAndLeadingControls: array[0..VclFormBytes + 19] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Byte;
  end;
  PBackgroundStartupModeView = ^TBackgroundStartupModeView;
  TActorSortEntry = packed record
    ActorIndex: Word;
    UnusedWord: Word;
    Key: SmallInt;
  end;
  TActorSortEntries = array[0..1601] of TActorSortEntry;
  PActorSortEntries = ^TActorSortEntries;
  TGameDirectoryPath = string[144];
  TMapScenarioSoundPaths = packed record
    Prefix: array[0..43] of Byte;
    MapDirectory: TGameDirectoryPath;
    MapDirectoryTail: Byte;
    ScenarioDirectory: TGameDirectoryPath;
    ScenarioDirectoryTail: Byte;
    SoundDirectory: TGameDirectoryPath;
    SoundDirectoryTail: Byte;
  end;
  TMusicDirectoryView = packed record
    Prefix: array[0..121] of Byte;
    Directory: TGameDirectoryPath;
  end;
  { The movie path crosses into the prefix of MapScenarioSoundPathStorage. }
  TMovieDirectoryView = packed record
    Prefix: array[0..145] of Byte;
    Directory: TGameDirectoryPath;
  end;
  TAdvertisingCaptions = array[0..7] of string[20];
  PAdvertisingCaptions = ^TAdvertisingCaptions;
  TRenovationCaptions = array[0..5] of string[20];
  PRenovationCaptions = ^TRenovationCaptions;
  TWindowUiStateView = packed record
    EnabledStates: array[0..16] of Byte;
    UnusedAfterEnabledStates: Byte;
    References: array[0..16] of Pointer;
    AdvertisingCaptionsPtr: PAdvertisingCaptions;
    RenovationCaptionsPtr: PRenovationCaptions;
    InfoBoxLatched, UnusedTail: Byte;
  end;

function RaiseTerrainVertexWithCost(X, Y: Integer; ActorIndex: Byte; var EditCost: LongInt): Word;
function LowerTerrainVertexWithCost(X, Y: Integer; ActorIndex: Byte; var EditCost: LongInt): Word;
function LevelVertexToHeightWithCost(X, Y, TargetHeight: Integer; ActorIndex: Byte; var TotalCost: LongInt): Word;
function StepVertexTowardHeightWithCost(X, Y, TargetHeight: Integer; ActorIndex: Byte; var TotalCost: LongInt): Word;
procedure RefreshTerrainTile(X, Y: Byte);
procedure UpdateTerrainSlopesInRect(FirstTileX, FirstTileY, LastTileX, LastTileY: Byte);
procedure InitializeMapTerrain;
function TryLevelTerrainEdge(Y, X: Integer; Direction, Actor: Byte): Byte;
procedure InitializeMapDataGrids;
procedure ReleaseMapDataGrids;
{$IFDEF PLUS}
var
  LanIslandSeedMode: Byte;
  LanIslandPalmChance: Byte;
  LanIslandTerrainSeed: LongInt;
  LanIslandPalmSeed: LongInt;
  LanIslandParams: array[0..5] of SmallInt;
  LanIslandRivers: Word;
  LanSeaTicks: LongInt; { how often a LAN game has drawn places for sea animals on this island }
{$ENDIF}
type
  TPointerInputState = packed record
    MouseX, MouseY, PreviousMouseX, PreviousMouseY: SmallInt;
    ShiftBits, UnusedAfterShiftBits: Byte;
    DragStartTerrainKind, DragStartSlopeKind: Byte;
  end;
  TAIConstructionView = packed record
    Prefix: array[0..33] of Byte;
    CandidatePoints, SearchSeedPoints: Pointer;
    RouteStartPoints, RouteStartDirections: Pointer;
    ConstructionActorWordTables: array[0..3] of Pointer;
    TaskIteration: LongInt;
  end;
  TConstructionCosts = packed record
    DemolitionPerTile, LinePlacementPerTile: LongInt;
  end;
  TFinanceTerms = packed record
    RepairCostFactor, CompanyChargeMultiplier, AILoanStep: LongInt;
    LoanLimit, LoanChargeFactor, InitialFunds: LongInt;
  end;
  TEconomyStatisticsMatrix = array[0..9, 0..9] of SmallInt;
  PEconomyStatisticsMatrix = ^TEconomyStatisticsMatrix;
  TEconomyStatisticsView = packed record
    UnevenGroundCost, FixedCharge, StatisticsDivisor: LongInt;
    StatisticsMatrix: PEconomyStatisticsMatrix;
  end;
  TAICategoryCapacityTable = array[2..8, 0..12] of LongInt;
  PAICategoryCapacityTable = ^TAICategoryCapacityTable;
  TLoanRequestFlags = array[1..8] of Byte;
  TEconomyModelStateView = packed record
    Statistics: TEconomyStatisticsView;
    RoadConnectionDivisor, UnusedBeforeConversions: Byte;
    RoadConnectionConversions: array[-1..4] of Byte;
    DecayProbabilities: array[0..2] of Byte;
    UnusedBeforeCategoryCosts: Byte;
    CategoryCapacities: PAICategoryCapacityTable;
  end;
  TAIQueueView = packed record
    FootprintRouteQueues, RouteCandidateQueues, BuildingChoiceBuckets: Pointer;
  end;
  TInfoBoxTablePointers = packed record
    GroupLayouts: Pointer;
    Buttons: Pointer;
    GroupButtonMasks: Pointer;
    ModeGroupMasks: Pointer;
    CategoryNames: Pointer;
  end;
const
  PointerInputStateSizeCheck = 1 div Ord(SizeOf(TPointerInputState) = 12);
  AIConstructionViewSizeCheck = 1 div Ord(SizeOf(TAIConstructionView) = 70);
  AIQueueViewSizeCheck = 1 div Ord(SizeOf(TAIQueueView) = 12);
  InfoBoxTablePointersSizeCheck = 1 div Ord(SizeOf(TInfoBoxTablePointers) = 20);
  ScatterOddsSlot = 0;
  ScatterRadiusSlot = 1;
  CentralRadiusSlot = 2;
  CentralOddsSlot = 3;
  OffsetCentralOddsSlot = 4;
  PrimaryPolygonCountSlot = 5;
  SecondaryPolygonCountSlot = 6;
  PrimaryPolygonRadiusSlot = 7;
  SecondaryPolygonRadiusSlot = 8;
  PrimaryPolygonJitterSlot = 9;
  SecondaryPolygonJitterSlot = 10;
  TerrainEditHeightSlot = 11;
  TerrainEditStructureSlot = 12;
  TerrainPolygonMaskSlot = 13;
  TerrainPolygonBackupSlot = 14;
  TerrainProgressSlot = 15;
  CreditWindowSlot = 16;
  PauseWindowSlot = 17;
type
  TSpriteRenderStateView = packed record
    Prefix: array[0..5] of Byte;
    SourceX, SourceY, Width, MaskX, MaskY, Top, Left, BaseY, Height, DrawHeight: SmallInt;
    Sheet, Pattern, OffsetX, Elevation: SmallInt;
    UnusedBeforeKind: array[0..3] of Byte;
    Kind: Byte;
    UnusedAfterKind: Byte;
    ClipHeight, ClipWidth, ClipSourceX, ClipSourceY, ClipMaskX, ClipMaskY: SmallInt;
    UnusedBeforeClipPosition: array[0..1] of Byte;
    ClipX, ClipY: SmallInt;
  end;
  TSpriteBackgroundScratchView = packed record
    Prefix: array[0..39] of Byte;
    ClipHeight, ClipWidth, ClipSourceX, ClipSourceY: Word;
    SkippedBeforeScreen: array[0..5] of Byte;
    ScreenX, ScreenY: SmallInt;
    UnusedTail: array[0..1] of Byte;
  end;
  TBitmapCanvasHandles = packed record
    case Byte of
      0: (PalmCanvas, HouseCanvas, Building6Canvas, GroundAnimation2Canvas: HDC;
          Building5Canvas, AutoCanvas, UnusedBeforeGroundCanvas, GroundCanvas: HDC;
          UnusedBeforeBuilding9Canvas, Building9Canvas, UnusedAfterBuilding9Canvas: HDC;
          GroundAnimationCanvas: HDC;
          UnusedBeforeFlightCanvas: array[0..2] of HDC;
          FlightCanvas, UnusedBeforeMainCanvas, MainCanvas: HDC);
      1: (Values: array[0..17] of HDC);
  end;
  TEndMenuResourceState = packed record
    BackgroundBitmapPtr, PressedButtonsBitmapPtr: Pointer;
    PressedControlId, UnusedTail: Byte;
  end;
  TSavedWindowPosition = packed record
    Left, Top: SmallInt;
  end;
  TAuctionDecisionView = packed record
    SavedOnlyEventWord: Word;
    SavedMainWindowPosition: TSavedWindowPosition;
    FormPtr: Pointer;
    SkippedBeforeBidLimits: array[0..5] of Byte;
    BidLimits: array[1..8] of LongInt;
    Selector: Word;
    SkippedBeforeSabotageItem: array[0..73 + 7 * (SizeOf(HDC) - SizeOf(Word))] of Byte;
    SelectedSabotageItem: ShortInt;
    SkippedTailByte: Byte;
  end;
  TWaveOutputStateView = packed record
    UnusedPrefix: array[0..3] of Byte;
    SavedOutputVolume: LongInt;
  end;
  TPlayerSetupSnapshotView = packed record
    PlayerColorOrder: array[0..7] of Byte;
    PlayerDisplayName: string[255];
  end;
  TGraphicResourceStateView = packed record
    LowQualitySound, UnusedAfterSoundQuality: Byte;
    GraphicPositionsPtr: PGraphicPositionTable;
    GroundPositionsPtr: PGroundPositionTable;
  end;
  TTerrainPositionPointers = packed record
    RoadPositionsPtr: PRoadPositionTable;
    RiverPositionsPtr: PRiverPositionTable;
  end;
  TActorLedgerAndWaveView = packed record
    Balances, LoanBalances, LoanCharges, GuestCounts: array[1..8] of LongInt;
    PrimaryWaveDivisor, SecondaryWaveDivisor: SmallInt;
  end;
  TIsometricGridPoint = packed record
    X, Y: SmallInt;
  end;
  TIsometricCoordinateGrid = array[0..10, 0..60] of TIsometricGridPoint;
const
  { Mirrors DATEN.CommonMenuCaptionCount; MAP interface cannot use DATEN. }
  CommonMenuCaptionCount = {$IFDEF EXPANDED}25{$ELSE}24{$ENDIF};
  CommonCaptionMainHeading = 0;
  CommonCaptionEndTitle = 1;
  CommonCaptionEndPrompt = 2;
  CommonCaptionConfirm = 3;
  CommonCaptionCancel = 4;
  CommonCaptionCurrency = 5;
  CommonCaptionFileMenuTitle = 6;
  CommonCaptionLoad = 7;
  CommonCaptionSave = 8;
  CommonCaptionNewGame = 9;
  CommonCaptionQuit = 10;
  CommonCaptionClose = 13;
  CommonCaptionFinanceHeading = 14;
  CommonCaptionRemainingPrefix = 19;
  CommonCaptionRemainingSuffix = 20;
  CommonCaptionFinanceMenu = 21;
  CommonCaptionFinancePrimary = 22;
  CommonCaptionFinanceSecondary = 23;
  CommonCaptionDelete = 24;
type
  PShortString = ^string;
  TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;
  PCommonMenuCaptions = ^TCommonMenuCaptions;
  TUnusedTextBuffer = array[0..1223] of Byte;
  TSharedTextPointerView = packed record
    CommonCaptionsPtr: PCommonMenuCaptions;
    CurrencyTextPtr, SabotageHeadingPtr, SabotageCancelPtr, SabotageApplyPtr: PShortString;
  end;
  TSharedBitmapSlots = packed record
    BackgroundCanvasDC: HDC;
    PalmAtlasBitmap, AircraftAtlasBitmap, GroundAtlasBitmap: Pointer;
    BuildingAtlas1Bitmap, BuildingAtlas6Bitmap, BuildingAtlas5Bitmap, BuildingAtlas9Bitmap: Pointer;
    SceneBackgroundBitmap, ButtonBitmap, DisabledButtonBitmap: Pointer;
    InfoStripBackgroundBitmap, StatusStripBackgroundBitmap: Pointer;
    ThumbBitmap, VerticalTrackBitmap, HorizontalTrackBitmap: Pointer;
    UpPressedBitmap, DownPressedBitmap: Pointer;
  end;
  TAdditionalBitmapSlots = packed record
    UnusedPrefix: array[0..3] of Byte;
    GroundAnimationBitmap, GroundAnimation2Bitmap, AutoBitmap: Pointer;
  end;
  TCurrencyDisplayState = packed record
    Prefix: array[0..255] of Byte;
    Factor: LongInt;
  end;
  TContextHintFormSlot = packed record
    SkippedBeforeForm: array[0..251] of Byte;
    FormPointer: Pointer;
  end;
  TFileMenuStorageView = packed record
    FormPtr, BackgroundBitmapPtr: Pointer;
    NameEntryAction, PressedRegion: Byte;
    MapNameHead: Pointer;
    MapCount: Word;
    MapListCached, UnusedTailByte: Byte;
  end;
  TToolPreviewStorageView = packed record
    ActorCount, TileX, TileY: Word;
    AnimationFrame, UnusedTailByte: Byte;
  end;
  TOptionsFormSlotView = packed record
    Prefix: array[0..7] of Byte;
    FormPtr: Pointer;
  end;
const
  AuctionDecisionViewSizeCheck = 1 div Ord(SizeOf(TAuctionDecisionView) = 126 + 7 * (SizeOf(HDC) - SizeOf(Word)));
  ActorLedgerAndWaveSizeCheck = 1 div Ord(SizeOf(TActorLedgerAndWaveView) = 132);
  PlayerSetupSnapshotSizeCheck = 1 div Ord(SizeOf(TPlayerSetupSnapshotView) = 264);
  WaveOutputStateSizeCheck = 1 div Ord(SizeOf(TWaveOutputStateView) = 8);
  GraphicResourceStateSizeCheck = 1 div Ord(SizeOf(TGraphicResourceStateView) = 10);
  TerrainPositionPointersSizeCheck = 1 div Ord(SizeOf(TTerrainPositionPointers) = 8);
  ViewportColumnOffsetsSizeCheck = 1 div Ord(SizeOf(TViewportColumnOffsets) = 320);
  ViewportRowOffsetsSizeCheck = 1 div Ord(SizeOf(TViewportRowOffsets) = 432);
  ViewportStepsSizeCheck = 1 div Ord(SizeOf(TViewportSteps) = 16);
  BuildingNameRowsSizeCheck = 1 div Ord(SizeOf(TBuildingNameRows) = 32512);
  BuildingCategoryNameRowsSizeCheck = 1 div Ord(SizeOf(TBuildingCategoryNameRows) = 2048);
  BuildingPositionWordsSizeCheck = 1 div Ord(SizeOf(TBuildingPositionWords) = 16152);
  GroundPositionTableSizeCheck = 1 div Ord(SizeOf(TGroundPositionTable) = 1692);
  GraphicPositionTableSizeCheck = 1 div Ord(SizeOf(TGraphicPositionTable) = 1596);
  RoadPositionTableSizeCheck = 1 div Ord(SizeOf(TRoadPositionTable) = 540);
  RiverPositionTableSizeCheck = 1 div Ord(SizeOf(TRiverPositionTable) = 480);
  ActorSortEntriesSizeCheck = 1 div Ord(SizeOf(TActorSortEntries) = 9612);
  GroundNumberWordsSizeCheck = 1 div Ord(SizeOf(TGroundNumberWords) = 380);
  GroundFrameEntriesSizeCheck = 1 div Ord(SizeOf(TGroundFrameEntries) = SizeOf(TGroundNumberWords));
  IsometricCoordinateGridSizeCheck = 1 div Ord(SizeOf(TIsometricCoordinateGrid) = 2684);
  FileMenuStorageSizeCheck = 1 div Ord(SizeOf(TFileMenuStorageView) = 18);
  SharedBitmapStorageSizeCheck = 1 div Ord(SizeOf(TSharedBitmapSlots) = 70 + (SizeOf(HDC) - SizeOf(Word)));
  SpriteRenderStateSizeCheck = 1 div Ord(SizeOf(TSpriteRenderStateView) = 58);
  WindowUiStateSizeCheck = 1 div Ord(SizeOf(TWindowUiStateView) = 96);
  BitmapCanvasHandlesSizeCheck = 1 div Ord(SizeOf(TBitmapCanvasHandles) = 18 * SizeOf(HDC));
  EndMenuResourceStateSizeCheck = 1 div Ord(SizeOf(TEndMenuResourceState) = 10);
  ConstructionCostsSizeCheck = 1 div Ord(SizeOf(TConstructionCosts) = 8);
  EconomyModelStateSizeCheck = 1 div Ord(SizeOf(TEconomyModelStateView) = 32);
  SpriteBackgroundScratchSizeCheck = 1 div Ord(SizeOf(TSpriteBackgroundScratchView) = 60);
  AdditionalBitmapStorageSizeCheck = 1 div Ord(SizeOf(TAdditionalBitmapSlots) = 16);
  UnassignedSpawnOrigin = $FFFF;

var
{$IFDEF EXPANDED}
  ModuleHandleWord: Word;
{$ENDIF}
{$IFDEF WIN32}
  ProgramAndAccountingStorage: array[0..AccountingHeaderBytes + AccountingBlockBytes - 1] of Byte;
{$ELSE}
  ProgramAndAccountingStorage: array[0..AccountingHeaderBytes - 1] of Byte;
  { The remaining 15 saved values overlap AccountingSaveTailAndBoundStorage. }
  AccountingSaveBlockHead: array[0..80] of LongInt;
{$ENDIF}
  AccountingSaveTailAndBoundStorage: TAccountingBoundStorageView;
  RegionAccountingCursor: Pointer;
  LodgingReferenceCursor: Pointer;
  FacilityReferenceCursor: Pointer;
  LodgingAccountingCursor: Pointer;
  FacilityAccountingCursor: Pointer;
  PlacementValueCursor: Pointer;
  AccountingTotal: LongInt;
  UnusedAfterAccountingTotal: array[0..3] of Byte;
  AccountingRemainder: LongInt;
  UnusedAfterAccountingRemainder: array[0..3] of Byte;
  AccountingValueBandIndex: Byte;
  UnusedAfterAccountingValueBandIndex: Byte;
  AccountingLoopIndex: SmallInt;
  AccountingFootprintX: SmallInt;
  AccountingFootprintY: SmallInt;
  AccountingCategoryIndex: ShortInt;
  CategoryBandRemainders: array[0..2, 0..9] of LongInt;
  CategoryRemainders: array[3..9] of LongInt;
  AccountingTileRating: SmallInt;
  AccountingRatingBandChanged: Boolean;
  UnusedAfterAccountingRatingBandChanged: Byte;
  FirstWeightedScore: LongInt;
  SecondWeightedScore: LongInt;
  InstallationDirectoryStorage: array[0..145] of Byte;
  InstallationDirectory: string[144] absolute InstallationDirectoryStorage;
{$IFNDEF WIN32}
  GameDataPathHead: array[0..0] of Char;
  GameDataPathTail: array[0..143] of Byte;
{$ELSE}
  GameDataPathHead: array[0..145] of Char;
{$ENDIF}
  GameDataDirectory: string[144] absolute GameDataPathHead;
{$IFNDEF WIN32}
  TextFilesDirectory: array[0..22] of Char;
  TextFilesPathTail: Byte;
{$ELSE}
  TextFilesDirectory: array[0..144] of Char;
{$ENDIF}
  TextDirectory: string[144] absolute TextFilesDirectory;
  MusicDirectoryStorage: array[0..267] of Byte;
  MusicDirectoryView: TMusicDirectoryView absolute MusicDirectoryStorage;
{$IFNDEF WIN32}
  BitmapPathHead: array[0..3] of Char;
  BitmapPathTail: array[0..243] of Byte;
{$ELSE}
  BitmapPathHead: array[0..247] of Char;
{$ENDIF}
  BitmapDirectory: string[144] absolute BitmapPathHead;
  MovieDirectoryView: TMovieDirectoryView absolute BitmapPathHead;
  MapScenarioSoundPathStorage: array[0..481] of Byte;
  MapScenarioSoundPaths: TMapScenarioSoundPaths absolute MapScenarioSoundPathStorage;
{$IFDEF EXPANDED}
  UpgradeDirectoryPath: string[144];
{$IFDEF PLUS}
  GermanRetailMedia: Boolean;
{$ENDIF}
{$ENDIF}
  PendingGeneratedMapFileName: string[144];
  SpeechDirectoryPaths: array[0..2] of string[144];
  SharedButtonBitmaps: array[0..8] of TObject;
  GraphicResourceStorage: array[0..9] of Byte;
  GraphicResources: TGraphicResourceStateView absolute GraphicResourceStorage;
  GroundNumberTablePtr: PGroundNumberWords;
  TerrainPositionPointerStorage: array[0..7] of Byte;
  TerrainPositionTables: TTerrainPositionPointers absolute TerrainPositionPointerStorage;
  TileRenderDefinitionsPtr: Pointer;
  BuildingPositionPointerStorage: array[0..3] of Byte;
  BuildingPositionsPtr: PBuildingPositionWords absolute BuildingPositionPointerStorage;
  SabotageTargetSelectionFlag: Byte;
  UnusedByteAfterSabotageFlag: Byte;
  DisplayWidth: Word;
  DisplayHeight: Word;
  TerrainHeightMap: PTileByteGrid;
  TerrainBaseKindMap: PTileByteGrid;
  StructureTileKindMap: PTileByteGrid;
  TerrainSlopeKindMap: PTileByteGrid;
  TileVisualVariantMap: PTileByteGrid;
  TileOwnerIdMap: PTileByteGrid;
  TileRatingMap: PTileByteGrid;
  PrimaryActorTileStateMap: PTileByteGrid;
  SecondaryActorTileStateMap: PTileByteGrid;
  CoarseMapValues: PCoarseMapValues;
  TileRegionIdHalfMap: PTileWordGrid;
  HighestRegionId: Word;
  SavedOnlyWord1: array[0..1] of Byte;
  ViewportOriginX: Word;
  ViewportOriginXSigned: SmallInt absolute ViewportOriginX;
  ViewportOriginY: Word;
  ViewportOriginYSigned: SmallInt absolute ViewportOriginY;
  PackedViewportOrigin: LongInt absolute ViewportOriginX;
  ViewportParityBias: Word;
{$IFDEF WIN32}
  IsometricGrid: TIsometricCoordinateGrid;
{$ELSE}
  IsometricGridHead: array[0..609] of Byte;
  IsometricGridTail: array[0..2073] of Byte;
  IsometricGrid: TIsometricCoordinateGrid absolute IsometricGridHead;
{$ENDIF}
  SavedOnlyWord2: Word;
  SavedOnlyWord3: Word;
  SavedOnlyWord4: Word;
  SavedOnlyWord5: Word;
  SavedOnlyWord6: Word;
  SavedOnlyWord7: Word;
  MainMenuItemWord: Word;
  MainMenuItemIndex: Byte absolute MainMenuItemWord;
{$IFNDEF WIN32}
  PalmAtlasDC: Word;
  HouseAtlasDC: Word;
  CanvasHandlesBeforeGround: array[0..9] of Byte;
  GroundAtlasDC: Word;
  CanvasHandlesBeforeMain: array[0..17] of Byte;
  MainMapCanvasHandle: Word;
  BitmapCanvases: TBitmapCanvasHandles absolute PalmAtlasDC;
  SharedBitmapStorage: array[0..69] of Byte;
{$ELSE}
  BitmapCanvases: TBitmapCanvasHandles;
  PalmAtlasDC: Windows.HDC absolute BitmapCanvases;
  HouseAtlasDC, GroundAtlasDC, MainMapCanvasHandle: Windows.HDC;
  SharedBitmapStorage: array[1..SizeOf(TSharedBitmapSlots)] of Byte;
{$ENDIF}
  SharedBitmapSlots: TSharedBitmapSlots absolute SharedBitmapStorage;
  LeftScrollPressedBitmap: Pointer;
  RightScrollPressedBitmap: Pointer;
  AdditionalBitmapStorage: array[0..15] of Byte;
  AdditionalBitmapSlots: TAdditionalBitmapSlots absolute AdditionalBitmapStorage;
{$IFDEF WIN32}
  WindowDragCursor, WindowDragOffset: Windows.TPoint;
  ModeButtonCanvasHandle: Windows.HDC;
{$ELSE}
  WindowDragCursor: Pointer;
  WindowDragOffset: Pointer;
  ModeButtonCanvasStorage: array[0..1] of Byte;
  ModeButtonCanvasHandle: Word absolute ModeButtonCanvasStorage;
{$ENDIF}
  SavedMapPointBits: Pointer;
  SavedMapPoint: TIsometricGridPoint absolute SavedMapPointBits;
  SavedOnlyCell: Pointer;
  HoldMouseHistory: Byte;
  UnusedAfterMouseHistory: Byte;
  ActiveMapToolMode: Word;
  SelectedConstructionKindStorage: array[0..1] of Byte;
  SelectedConstructionKindWord: Word absolute SelectedConstructionKindStorage;
  SelectedConstructionKindByte: Byte absolute SelectedConstructionKindStorage;
  HoveredTileX: Word;
  HoveredTileY: Word;
  HoveredTilePosition: LongInt absolute HoveredTileX;
  SavedOnlyWord8: Word;
  UnusedBeforeProjectedPixelX: array[0..1] of Byte;
  ProjectedPixelX: Word;
  ProjectedPixelY: Word;
  SavedOnlyWord9: Word;
  SavedOnlyWord10: Word;
  SavedOnlyWord11: Word;
  SavedOnlyWord12: Word;
  SavedOnlyWord13: Word;
  SavedOnlyWord14: Word;
  SavedOnlyWord15: Word;
  SavedOnlyWord16: Word;
  SpriteDescriptorIndex: Word;
  SavedOnlyWord17: array[0..1] of Byte;
  SavedOnlyWord18: Word;
  SavedOnlyWord19: Word;
  SavedOnlyWord20: Word;
  ProjectedCornerHeight: Byte;
  ProjectedSlopeKind: Byte;
  SavedOnlyWord21: array[0..1] of Byte;
  ElevationPixelOffset: Word;
  RenderedTileImageHeightStorage: Word;
  RenderedObjectSheet: Word;
  RenderedTilePaintedStorage: Word;
  SavedOnlyWord22: array[0..1] of Byte;
  SavedOnlyWord23: Word;
  SavedOnlySpan: array[0..670] of Byte;
  UnusedByteAfterSavedOnlySpan: Byte;
  MidiVolumePercent: LongInt;
  WaveEffectsVolume: LongInt;
  NewsVolume: LongInt;
  WaveOutputStateStorage: array[0..7] of Byte;
  WaveOutputState: TWaveOutputStateView absolute WaveOutputStateStorage;
  DragPreviewStartX: Word;
  DragPreviewStartY: Word;
  DragPreviewEnd: TMapTilePoint;
  DragPreviewActiveFlag: Byte;
  PlayerSetupSnapshotStorage: array[0..263] of Byte;
  PlayerSetupSnapshot: TPlayerSetupSnapshotView absolute PlayerSetupSnapshotStorage;
  BackgroundFormPtr: Pointer;
  WindowUiStateStorage: array[0..95] of Byte;
  WindowUiState: TWindowUiStateView absolute WindowUiStateStorage;
  BlockedTileX: Word;
  BlockedTileY: Word;
  PackedBlockedTile: LongInt absolute BlockedTileX;
  LocaleModeStorage: array[0..0] of Byte;
  LocaleMode: Byte absolute LocaleModeStorage;
  CoarseMapEffectExtent: Byte;
  StructureClassEffectExtent: Word;
  FinanceParametersStorage: array[0..23] of Byte;
  FinanceTerms: TFinanceTerms absolute FinanceParametersStorage;
  TerrainRaiseToOneCost: LongInt;
  TerrainRaiseAboveOneCost: LongInt;
  TerrainLowerToZeroCost: LongInt;
  TerrainLowerAboveZeroCost: LongInt;
  DemolitionAndLineCostStorage: array[0..7] of Byte;
  ConstructionCosts: TConstructionCosts absolute DemolitionAndLineCostStorage;
  PalmRemovalCost: LongInt;
  EconomyModelStorage: array[0..31] of Byte;
  EconomyModelState: TEconomyModelStateView absolute EconomyModelStorage;
  BuildMenuFormPtr: Pointer;
  ModeButtonStates: array[0..23] of Byte;
  MainScreenFormPtr: Pointer;
  TimedEventTableStorage: array[0..3] of Byte;
  TimedEventTablePtr: PTimedEventRows absolute TimedEventTableStorage;
  EventClockStorage: LongInt;
  AuctionStateStorage: array[0..SizeOf(TAuctionDecisionView) - 1] of Byte;
  AuctionDecisions: TAuctionDecisionView absolute AuctionStateStorage;
  SabotageActionsPtr: Pointer;
  SabotageWindowStorage: array[0..21] of Byte;
  SabotageFormPtr: Pointer absolute SabotageWindowStorage;
  GameCalendar: Pointer;
  FontGlyphColumns: Pointer;
  FontGlyphAdvances: Pointer;
  FontBitmap: Pointer;
  FontCanvasHandle: HDC;
  InfoBoxTablesStorage: array[0..19] of Byte;
  InfoBoxTables: TInfoBoxTablePointers absolute InfoBoxTablesStorage;
  InfoBoxFormPtr: Pointer;
  FileMenuStorage: array[0..17] of Byte;
  FileMenuState: TFileMenuStorageView absolute FileMenuStorage;
  EndFormPtr: Pointer;
  EndMenuResourceStorage: array[0..9] of Byte;
  EndMenuResources: TEndMenuResourceState absolute EndMenuResourceStorage;
  CompassFormPtr: Pointer;
  DummyFormPtr: Pointer;
  MonitorFormPtr: Pointer;
  NewsVideoPlaying: Byte;
  NewsSpeechOpen: Byte;
  NewsCenterOnEvent: Byte;
  UnusedAfterNewsCenterOnEvent: Byte;
  NewsMediaNamesPtr: Pointer;
  NewsTitleTextPtr: Pointer;
  SelectedNewsIndex: Word;
  NewsQueuePtr: Pointer;
  NewsTemplateTablePtrs: array[0..2] of Pointer;
  NewsWindowLeft, NewsWindowTop: {$IFDEF WIN32}SmallInt{$ELSE}Word{$ENDIF};
  NewsPressedRegionStorage: array[0..1] of Byte;
  NewsWindowBackgroundBitmap: Pointer;
  NewsEntryPhotoPtrStorage: array[0..3] of Byte;
  NewsTitleBackgroundBitmap: Pointer;
  NewsCanvasHandleBytes: array[0..3 * SizeOf(HDC) - 1] of Byte;
  NewsMonitorCloseRequested: Byte;
  NewsMonitorInputReady: Byte;
  LatestNewsSlotIndex: Word;
  NewsButtonStripBitmap: Pointer;
  NewsButtonStripCanvasHandleStorage: array[0..SizeOf(HDC) - 1] of Byte;
  NewsAnimationBitmap: Pointer;
  NewsPlaybackStateBytes: array[0..SizeOf(HDC) + SizeOf(LongInt) - 1] of Byte;
  NewsPlaybackStartTick: {$IFDEF WIN32}DWORD{$ELSE}LongInt{$ENDIF};
  NewsSpeechStartStateBytes: array[0..1] of Byte;
  NewsQueueEmptyFlag: Byte;
  NewsAutoPlaybackActive: Byte;
  SlopeRotationTablePtr: Pointer;
  RotatedRiverTilesPtr: Pointer;
  RotatedRoadTilesPtr: Pointer;
  RowStepXTablePtr: Pointer;
  RowStepYTablePtr: Pointer;
  ColumnTileXOffsetsPtr: Pointer;
  RowTileXOffsetsPtr: Pointer;
  ColumnTileYOffsetsPtr: Pointer;
  RowTileYOffsetsPtr: Pointer;
  RenderSpanWidth: Word;
  RenderHalfWidth: Word;
  RenderObjectElevation: Word;
  RenderRowParity: Word;
  RenderColumnParity: Word;
  RenderExtraRowIndex: Word;
  RenderColumnIndex: Word;
  RenderScreenX: Word;
  RenderScreenY: Word;
  RenderDestinationY: Word;
  RenderLimitY: Word;
  RenderWorldX: Word;
  RenderWorldY: Word;
  RenderGroundMaskPending: Byte;
  RenderTerrainElevation: Byte;
  RenderSlopeKind: Byte;
  RenderGroundKind: Byte;
  RenderStructureKind: Byte;
  RenderTileVariant: Byte;
  RenderRatingMarkRectsPtr: Pointer;
  RenderOwnerMarkRectsPtr: Pointer;
  StartFormPtr: Pointer;
  StartNormalModeCaption: string;
  StartScenarioModeCaption: string;
{$IFDEF EXPANDED}
  StartScenarioDescriptions: array[0..11] of string;
{$ELSE}
  StartScenarioDescriptions: array[0..5] of string;
{$ENDIF}
  StartScenarioModeActive: Byte;
  LoadGameFormPtr: Pointer;
  MapFileCacheAndOptionsStorage: array[0..11] of Byte;
  OptionsFormSlot: TOptionsFormSlotView absolute MapFileCacheAndOptionsStorage;
  HighscoreFormPtr: Pointer;
  HighScoreTablePtr: Pointer;
{$IFDEF EXPANDED}
  LegacyHighScoreTablePtr: Pointer;
{$ENDIF}
  SelectedHighScoreCategory: Byte;
  HighScoreCaptionsPtr: Pointer;
{$IFDEF EXPANDED}
  AdditionalHighScoreCaptionsPtr: Pointer;
{$ENDIF}
  EndingFormPtr: Pointer;
  MusicTrackEnabledFlags: array[0..6] of Byte;
  SelectedMusicTrack: Integer;
  SavedMusicPosition: LongInt;
  ScaledMidiVolume: LongInt;
  { Compatibility view spanning caption, ending-form and music storage. }
{$IFDEF EXPANDED}
  EndingMusicStateView: array[0..25] of Byte absolute AdditionalHighScoreCaptionsPtr;
{$ELSE}
  EndingMusicStateView: array[0..25] of Byte absolute HighScoreCaptionsPtr;
{$ENDIF}
  FinanceMenuFormPtr: Pointer;
{$IFDEF WIN32}
  PlacementHeadOffset, RegionHeadOffset, LodgingHeadOffset, FacilityHeadOffset: Pointer;
{$ELSE}
  PlacementHeadOffset: Word;
  PlacementHeadSelector: Word;
  RegionHeadOffset: Word;
  RegionHeadSelector: Word;
  LodgingHeadOffset: Word;
  LodgingHeadSelector: Word;
  FacilityHeadOffset: Word;
  FacilityHeadSelector: Word;
{$ENDIF}
  PlacementNodeCount: Word;
  LodgingCount: Word;
  FacilityCount: Word;
  GlobalStatisticsSlotStorage: array[0..5] of Byte;
  ActorStatusPtr: PActorStatusTable;
  ActorLoanRequestFlags: array[0..7] of Byte;
  ActorLedgerAndWaveStorage: array[0..131] of Byte;
  ActorLedgerAndWave: TActorLedgerAndWaveView absolute ActorLedgerAndWaveStorage;
{$IFDEF WIN32}
  MenuWindowOffset: Pointer;
{$ELSE}
  MenuWindowOffset: Word;
  MenuWindowSelector: array[0..1] of Byte;
{$ENDIF}
  MenuFormPtr: Pointer absolute MenuWindowOffset;
  MenuMode: Word;
  MenuTextTablePointer: array[0..3] of Byte;
  MenuSelectedIndex: Word;
{$IFDEF WIN32}
  MenuEntriesOffset: Pointer;
{$ELSE}
  MenuEntriesOffset: Word;
  MenuEntriesSelector: array[0..1] of Byte;
{$ENDIF}
  MenuLastEntryIndex: Word;
  CompactActorFrameTablePtr: Pointer;
  ActorRouteMask: Word;
  InitialEffectTileTravelCount: Word;
  ToolPreviewStorage: array[0..7] of Byte;
  ToolPreviewState: TToolPreviewStorageView absolute ToolPreviewStorage;
  Slots: PActorStates;
  ActorFrameTable: PByteAnimationFrameTable;
  TransitionRowsStorage: array[0..3] of Byte;
  TerrainTransitionsPtr: PTerrainTransitions absolute TransitionRowsStorage;
  ActorCoordinateFrameTablePtr: Pointer;
  ActorSpriteHalfWidth: Word;
  SpriteHalfHeightStorage: array[0..1] of Byte;
  SpriteHalfHeight: SmallInt absolute SpriteHalfHeightStorage;
  ActorSpriteMetricsTablePtr: Pointer;
  SpawnedWhaleCount: Word;
  SpawnedSharkCount: Word;
  PreviewKindStorage: array[0..1] of Byte;
  ActorSlotHighWater: Word;
  PreviewOriginStorage: array[0..3] of Byte;
  ProjectedTileRow: Word;
  ProjectedTileColumn: Word;
  VisibleActorCount: SmallInt;
  VisibleActorsPtr: PActorSortEntries;
  SpriteRenderScratchStorage: array[0..59] of Byte;
  SpriteBackgroundScratch: TSpriteBackgroundScratchView absolute SpriteRenderScratchStorage;
{$IFDEF WIN32}
  SpawnOriginPosition: LongInt;
  SpawnOriginLowWord: Word absolute SpawnOriginPosition;
{$ELSE}
  SpawnOriginLowWord: Word;
  SpawnOriginHighWord: Word;
  SpawnOriginPosition: LongInt absolute SpawnOriginLowWord;
{$ENDIF}
  PointerInputStorage: array[0..11] of Byte;
  PointerInput: TPointerInputState absolute PointerInputStorage;
  EventCompensationAmount: LongInt;
  EventCompensationEnabled: Byte;
  UnusedByteAfterCompensationFlag: Byte;
  OilSpillCenterX: Word;
  OilSpillCenterY: Word;
{$IFDEF WIN32}
  SabotageEventSlotsOffset, BuildingEventSlotsOffset: Pointer;
{$ELSE}
  SabotageEventSlotsOffset: Word;
  SabotageEventSlotsSelector: Word;
  { SOUND reads this word and the next as one far pointer, so its selector is AIWaitTicks[0]. }
  BuildingEventSlotsOffset: Word;
{$ENDIF}
  AIWaitTicks: array[0..7] of Word;
  AIRedevelopmentTicks: array[0..7] of Word;
  AIConstructionStorage: array[0..69] of Byte;
  AIConstruction: TAIConstructionView absolute AIConstructionStorage;
  AIBuildStateTablePtr: Pointer;
  AITaskStateTablePtr: Pointer;
  AIChosenCategoryTablePtr: Pointer;
  AIBuildBeforeCoverageFlags: Pointer;
  AIInitialRouteFlags: Pointer;
  AIChosenBuildingTablePtr: Pointer;
  AIBuildStepStateTablePtr: Pointer;
  AIQueueAndChoiceStorage: array[0..11] of Byte;
  AIQueues: TAIQueueView absolute AIQueueAndChoiceStorage;
  AIBuildingRulesTablePtr: Pointer;
  AIBuildStateText: string[255];
  MapWorkspacePointers: array[0..17] of Pointer;
  OverviewMapFormPtr: Pointer;
  SoundReplayCountdownAnchor: TMapTilePoint;
  { Countdown slots 3..4 following SoundReplayCountdownAnchor (1..2). }
  SoundReplayCountdown34: TMapTilePoint;
  WaveMixerHintAndCurrencyStorage: array[0..259] of Byte;
  ContextHintFormSlot: TContextHintFormSlot absolute WaveMixerHintAndCurrencyStorage;
  CurrencyDisplayState: TCurrencyDisplayState absolute WaveMixerHintAndCurrencyStorage;
  StatusMessagesPtr: Pointer;
  SharedTextPointerStorage: array[0..19] of Byte;
  SharedTextPointers: TSharedTextPointerView absolute SharedTextPointerStorage;
  BuildingCategoryNamesPtr: PBuildingCategoryNameRows;
  BuildingShortNamesPtr: PBuildingNameRows;
  BuildingLongNamesPtr: PBuildingNameRows;
  BuildingPricesPtr: Pointer;
  BuildingAttributesPtr: Pointer;
  { ADDRESS: MAIN 0x00227376 }
  UnusedTextBuffer: Pointer;
  { ADDRESS: MAIN 0x0022737a }
  ContextHints: Pointer;

implementation

{$IFDEF EXPANDED}
uses HELP, DATEN, WASNUN, PAUSE, GFX, DATMENU, DARSTELL, HIGHSCOR, WORLDOBJ, ANIM, OBJEKT, UEMAP2;
{$ELSE}
uses DATEN, GFX, DATMENU, DARSTELL, HIGHSCOR, WORLDOBJ, WASNUN, PAUSE, HELP, ANIM, OBJEKT, UEMAP2;
{$ENDIF}

const
  RaisedCellQueueCapacity = 80;
type
  TRaisedCellQueue = packed record
    Count: Word;
    Entries: array[1..RaisedCellQueueCapacity] of TByteTilePoint;
  end;
  PRaisedCellQueue = ^TRaisedCellQueue;
  TTerrainPresetSignedGrid = array[0..4, 0..4] of SmallInt;
  PTerrainPresetSignedGrid = ^TTerrainPresetSignedGrid;
  TMapWorkspaceView = packed record
    case Byte of
      0: (ScatterOdds, ScatterRadius, CentralRadius, CentralOdds, OffsetCentralOdds: PMapDataGrid;
        PrimaryPolygonCount, SecondaryPolygonCount, PrimaryPolygonRadius, SecondaryPolygonRadius: PMapDataGrid;
        PrimaryPolygonJitter, SecondaryPolygonJitter: PTerrainPresetSignedGrid;
        TerrainEditHeight, TerrainEditStructure: PLocalByteGrid;
        TerrainPolygonMask, TerrainPolygonBackup: PLocalWordGrid;
        TerrainProgress, CreditWindow, PauseWindow: Pointer);
      1: (SignedPrefix: array[0..4] of Pointer;
        SignedPrimaryPolygonCount, SignedSecondaryPolygonCount: PTerrainPresetSignedGrid;
        SignedPrimaryPolygonRadius, SignedSecondaryPolygonRadius: PTerrainPresetSignedGrid);
  end;

var
  Workspace: TMapWorkspaceView absolute MapWorkspacePointers;

{$F-}
{ ADDRESS: ENGLISH 0x00170130 }
{ ADDRESS: ERWEITERT 0x00170130 }
{ ADDRESS: MAIN 0x00160130 }
function RaiseHeightWithinBounds(VertexX, VertexY: Integer): Word;
  { ADDRESS: ENGLISH 0x00170002 }
  { ADDRESS: ERWEITERT 0x00170002 }
  { ADDRESS: MAIN 0x00160002 }
  procedure RaiseHeightRecursive(X, Y: Word);
  begin
    Inc(TerrainHeightMap^[X, Y]);
    if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X + 1, Y] = 2 then
      RaiseHeightRecursive(X + 1, Y);
    if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X, Y + 1] = 2 then
      RaiseHeightRecursive(X, Y + 1);
    if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X - 1, Y] = 2 then
      RaiseHeightRecursive(X - 1, Y);
    if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X, Y - 1] = 2 then
      RaiseHeightRecursive(X, Y - 1);
  end;
begin
  if (TerrainHeightMap^[VertexX, VertexY] < MaxTerrainHeight) and
    (TerrainHeightMap^[VertexX, VertexY] <= LastMapTileIndex - VertexX - 2) and
    (TerrainHeightMap^[VertexX, VertexY] <= VertexY - 2) and (TerrainHeightMap^[VertexX, VertexY] <= VertexX - 2) and
    (TerrainHeightMap^[VertexX, VertexY] <= LastMapTileIndex - VertexY - 2) then
  begin
    RaiseHeightRecursive(VertexX, VertexY);
    RaiseHeightWithinBounds := 0;
  end
  else
    RaiseHeightWithinBounds := 1;
end;
{$F+}

{$IFDEF PLUS}
function TerrainEditCrossesProperty(X, Y: Integer; Actor: Byte): Boolean;
var
  ScanX, ScanY, CornerX, CornerY: Integer;
  Owner: Byte;
begin
  Result := False;
  for ScanX := Integer(GFX.MaxInt32(0, X - EditRadius)) to Integer(GFX.MinInt32(LastMapTileIndex, X + EditRadius)) do
    for ScanY := Integer(GFX.MaxInt32(0, Y - EditRadius)) to Integer(GFX.MinInt32(LastMapTileIndex, Y + EditRadius)) do
    begin
      Owner := TileOwnerIdMap^[ScanX, ScanY];
      if (Owner <> 0) and (Owner <> Actor) and
        (StructureTileKindMap^[ScanX, ScanY] <>
          Workspace.TerrainEditStructure^.Cells[ScanX - X, ScanY - Y]) then
      begin
        Result := True;
        Exit;
      end;
      if TerrainHeightMap^[ScanX, ScanY] <>
        Workspace.TerrainEditHeight^.Cells[ScanX - X, ScanY - Y] then
        for CornerX := ScanX to Integer(GFX.MinInt32(LastMapTileIndex, ScanX + 1)) do
          for CornerY := ScanY to Integer(GFX.MinInt32(LastMapTileIndex, ScanY + 1)) do
          begin
            Owner := TileOwnerIdMap^[CornerX, CornerY];
            if (Owner <> 0) and (Owner <> Actor) then
            begin
              Result := True;
              Exit;
            end;
          end;
    end;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x0017069f }
{ ADDRESS: ERWEITERT 0x0017069f }
{ ADDRESS: MAIN 0x0016069f }
function RaiseTerrainVertexWithCost(X, Y: Integer; ActorIndex: Byte; var EditCost: LongInt): Word;
var
  EditResult: Word;
  FailureY: Word;
  FailureX: Word;
  PackedFailurePosition: LongInt{$IFNDEF WIN32} absolute FailureX{$ENDIF};
  RaisedCells: PWordValue;
  DirtyMinX: Byte;
  DirtyMaxX: Byte;
  DirtyMinY: Byte;
  DirtyMaxY: Byte;
  ScanX: Integer;
  ScanY: Integer;
{$F-}
  { ADDRESS: ENGLISH 0x001701f0 }
  { ADDRESS: ERWEITERT 0x001701f0 }
  { ADDRESS: MAIN 0x001601f0 }
  function IsRaisedTerrainCellQueued(CellX, CellY: Byte): Byte;
  var
    QueueIndex: Word;
    Found: Byte;
  begin
    QueueIndex := 1;
    Found := 0;
    while (QueueIndex <= RaisedCells^) and (Found = 0) do
      if (PRaisedCellQueue(RaisedCells)^.Entries[QueueIndex].CellX = CellX) and
        (PRaisedCellQueue(RaisedCells)^.Entries[QueueIndex].CellY = CellY) then
      begin
        { The repeated store is kept: dropping it changes the generated code. }
        IsRaisedTerrainCellQueued := 1;
        Found := 1;
      end
      else
        Inc(QueueIndex);
    IsRaisedTerrainCellQueued := Found;
  end;
  { ADDRESS: ENGLISH 0x0017025b }
  { ADDRESS: ERWEITERT 0x0017025b }
  { ADDRESS: MAIN 0x0016025b }
  procedure EnqueueRaisedTerrainCell(CellX, CellY: Word);
  begin
    with PRaisedCellQueue(RaisedCells)^ do
    begin
      Inc(Count);
      Entries[Count].CellX := CellX;
      Entries[Count].CellY := CellY;
    end;
  end;
  { ADDRESS: ENGLISH 0x001703fa }
  { ADDRESS: ERWEITERT 0x001703fa }
  { ADDRESS: MAIN 0x001603fa }
  procedure PropagateTerrainRaise(OffsetX, OffsetY: Integer);
    { ADDRESS: ENGLISH 0x00170291 }
    { ADDRESS: ERWEITERT 0x00170291 }
    { ADDRESS: MAIN 0x00160291 }
    function ValidateRaiseTerrainCell(OffsetX, OffsetY: Integer): Word;
    var
      CellStatus: Word;
    begin
      CellStatus := StatusSuccess;
      if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] <> EmptyStructureTileKind then
        if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
        begin
          Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] := EmptyStructureTileKind;
          EditCost := EditCost + PalmRemovalCost;
        end
        else
          CellStatus := StatusBuildingInWay;
      if CellStatus = StatusSuccess then
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRoadTerrainKind then
          if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] < FirstRiverBridgeTerrainKind then
            CellStatus := StatusRoadInWay;
      if CellStatus = StatusSuccess then
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRiverBridgeTerrainKind then
          CellStatus := StatusRiverInWay;
      if CellStatus = StatusSuccess then
        if PrimaryActorTileStateMap^[OffsetX + X, OffsetY + Y] <> EmptyActorTileState then
          CellStatus := StatusActorInWay;
      if CellStatus <> StatusSuccess then
      begin
        FailureX := OffsetX + X;
        FailureY := OffsetY + Y;
      end;
      ValidateRaiseTerrainCell := CellStatus;
    end;
  begin
{$IFDEF PLUS}
    if (Abs(OffsetX) >= EditRadius) or (Abs(OffsetY) >= EditRadius) then
    begin
      EditResult := StatusTerrainTooSteep;
      Exit;
    end;
{$ENDIF}
    if EditResult = StatusSuccess then
      EditResult := ValidateRaiseTerrainCell(OffsetX, OffsetY);
    if EditResult = StatusSuccess then
      EditResult := ValidateRaiseTerrainCell(OffsetX + 1, OffsetY);
    if EditResult = StatusSuccess then
      EditResult := ValidateRaiseTerrainCell(OffsetX, OffsetY + 1);
    if EditResult = StatusSuccess then
      EditResult := ValidateRaiseTerrainCell(OffsetX + 1, OffsetY + 1);
    if EditResult = StatusSuccess then
    begin
      Inc(Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, X + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, Y + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, X + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, Y + OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 1 then
      begin
        EditCost := EditCost + TerrainRaiseToOneCost;
        EnqueueRaisedTerrainCell(OffsetX + X, OffsetY + Y);
      end
      else
        EditCost := EditCost + TerrainRaiseAboveOneCost;
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX + 1, OffsetY] = 2 then
        PropagateTerrainRaise(OffsetX + 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY + 1] = 2 then
        PropagateTerrainRaise(OffsetX, OffsetY + 1);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX - 1, OffsetY] = 2 then
        PropagateTerrainRaise(OffsetX - 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY - 1] = 2 then
        PropagateTerrainRaise(OffsetX, OffsetY - 1);
    end;
  end;
{$F+}
begin
  GetMem(RaisedCells, SizeOf(TRaisedCellQueue));
  RaisedCells^ := 0;
  FailureX := X;
  FailureY := Y;
  EditResult := StatusSuccess;
  EditCost := 0;
  if IsValidMapPoint(X, Y) then
  begin
    if TerrainHeightMap^[X, Y] >= MaxTerrainHeight then
      EditResult := StatusMaximumHeight
    else if TerrainHeightMap^[X, Y] > Pred(Pred(LastMapTileIndex - X)) then
      EditResult := StatusNearSouthEastEdge
    else if TerrainHeightMap^[X, Y] > Pred(Pred(Y)) then
      EditResult := StatusNearNorthEastEdge
    else if TerrainHeightMap^[X, Y] > Pred(Pred(X)) then
      EditResult := StatusNearNorthWestEdge
    else if TerrainHeightMap^[X, Y] > Pred(Pred(LastMapTileIndex - Y)) then
      EditResult := StatusNearSouthWestEdge
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
      for ScanX := -EditRadius to EditRadius do
        for ScanY := -EditRadius to EditRadius do
          if (X + ScanX >= 0) and (X + ScanX <= LastMapTileIndex) and
            (Y + ScanY >= 0) and (Y + ScanY <= LastMapTileIndex) then
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[X + ScanX, Y + ScanY];
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[X + ScanX, Y + ScanY];
          end
          else
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] := 0;
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] := EmptyStructureTileKind;
          end;
      DirtyMinX := X;
      DirtyMaxX := X;
      DirtyMinY := Y;
      DirtyMaxY := Y;
      PropagateTerrainRaise(0, 0);
{$IFDEF PLUS}
      if DATEN.LanMatch and DATEN.IsHumanCompany(ActorIndex) and (EditResult = StatusSuccess) then
        if TerrainEditCrossesProperty(X, Y, ActorIndex) then EditResult := StatusNotYourProperty;
{$ENDIF}
      if ActorIndex = DATEN.ActiveCompany then
        if WORLDOBJ.GetActorBalance(ActorIndex) < EditCost then
          EditResult := StatusPlayerCannotAfford;
      if EditResult = StatusSuccess then
      begin
        for ScanX := Integer(MaxInt32(0, X - EditRadius)) to Integer(MinInt32(LastMapTileIndex, X + EditRadius)) do
          for ScanY := Integer(MaxInt32(0, Y - EditRadius)) to Integer(MinInt32(LastMapTileIndex, Y + EditRadius)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              Workspace.TerrainEditHeight^.Cells[ScanX - X, ScanY - Y];
            StructureTileKindMap^[ScanX, ScanY] :=
              Workspace.TerrainEditStructure^.Cells[ScanX - X, ScanY - Y];
            if TerrainHeightMap^[ScanX, ScanY] = 1 then
              if IsRaisedTerrainCellQueued(Byte(ScanX), Byte(ScanY)) <> 0 then
                WORLDOBJ.UpdateCellRegionMembership(Byte(ScanX), Byte(ScanY));
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
        RedrawMapBetweenPoints(DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1);
        UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewMapArea(
          DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
    end;
  end
  else
    EditResult := StatusWaterTooDeep;
  if EditResult <> StatusSuccess then
  begin
{$IFDEF WIN32}
    PackedFailurePosition := GFX.PackTile(FailureX, FailureY);
{$ENDIF}
    SpawnActorAtPosition(PackedFailurePosition, ShortTileHighlightActorKind);
    PackedBlockedTile := PackedFailurePosition;
  end;
  RaiseTerrainVertexWithCost := EditResult;
  FreeMem(RaisedCells, SizeOf(TRaisedCellQueue));
end;

{$F-}
{ ADDRESS: ENGLISH 0x00170e0c }
{ ADDRESS: ERWEITERT 0x00170e0c }
{ ADDRESS: MAIN 0x00160e0c }
function RaiseTerrainVertexFree(VertexX, VertexY: Integer): Word;
var
  EditResult: Word;
  RaisedCells: PWordValue;
  DirtyMinX: Byte;
  DirtyMaxX: Byte;
  DirtyMinY: Byte;
  DirtyMaxY: Byte;
  ScanX: Integer;
  ScanY: Integer;
  { ADDRESS: ENGLISH 0x00170ace }
  { ADDRESS: ERWEITERT 0x00170ace }
  { ADDRESS: MAIN 0x00160ace }
  procedure EnqueueFreeRaisedTerrainCell(CellX, CellY: Word);
  begin
    with PRaisedCellQueue(RaisedCells)^ do
    begin
      Inc(Count);
      Entries[Count].CellX := CellX;
      Entries[Count].CellY := CellY;
    end;
  end;
  { ADDRESS: ENGLISH 0x00170ba3 }
  { ADDRESS: ERWEITERT 0x00170ba3 }
  { ADDRESS: MAIN 0x00160ba3 }
  procedure PropagateFreeTerrainRaise(OffsetX, OffsetY: Integer);
    { ADDRESS: ENGLISH 0x00170b04 }
    { ADDRESS: ERWEITERT 0x00170b04 }
    { ADDRESS: MAIN 0x00160b04 }
    function ValidateFreeRaiseTerrainCell(OffsetX, OffsetY: Integer): Word;
    var
      CellStatus: Word;
    begin
      CellStatus := StatusSuccess;
      if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
        Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] := EmptyStructureTileKind;
      { kept: CellStatus is still 0 here, but dropping the test changes the generated code. }
      if CellStatus = StatusSuccess then
        if (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] >= FirstRiverBridgeTerrainKind) and
          (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] <= LastRiverTerrainKind) then
          CellStatus := StatusRiverInWay;
      ValidateFreeRaiseTerrainCell := CellStatus;
    end;
  begin
{$IFDEF PLUS}
    if (Abs(OffsetX) >= EditRadius) or (Abs(OffsetY) >= EditRadius) then
    begin
      EditResult := StatusTerrainTooSteep;
      Exit;
    end;
{$ENDIF}
    if EditResult = StatusSuccess then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX, OffsetY);
    if EditResult = StatusSuccess then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX + 1, OffsetY);
    if EditResult = StatusSuccess then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX, OffsetY + 1);
    if EditResult = StatusSuccess then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX + 1, OffsetY + 1);
    if EditResult = StatusSuccess then
    begin
      Inc(Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, VertexX + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, VertexY + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, VertexX + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, VertexY + OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 1 then
        EnqueueFreeRaisedTerrainCell(OffsetX + VertexX, OffsetY + VertexY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX + 1, OffsetY] = 2 then
        PropagateFreeTerrainRaise(OffsetX + 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY + 1] = 2 then
        PropagateFreeTerrainRaise(OffsetX, OffsetY + 1);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX - 1, OffsetY] = 2 then
        PropagateFreeTerrainRaise(OffsetX - 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY - 1] = 2 then
        PropagateFreeTerrainRaise(OffsetX, OffsetY - 1);
    end;
  end;
begin
  GetMem(RaisedCells, SizeOf(TRaisedCellQueue));
  RaisedCells^ := 0;
  EditResult := StatusSuccess;
  if GFX.IsValidMapPoint(VertexX, VertexY) then
  begin
    if TerrainHeightMap^[VertexX, VertexY] >= MaxTerrainHeight then
      EditResult := StatusMaximumHeight
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(LastMapTileIndex - VertexX)) then
      EditResult := StatusNearSouthEastEdge
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(VertexY)) then
      EditResult := StatusNearNorthEastEdge
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(VertexX)) then
      EditResult := StatusNearNorthWestEdge
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(LastMapTileIndex - VertexY)) then
      EditResult := StatusNearSouthWestEdge
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
      for ScanX := -EditRadius to EditRadius do
        for ScanY := -EditRadius to EditRadius do
          if (VertexX + ScanX >= 0) and (VertexX + ScanX <= LastMapTileIndex) and (VertexY + ScanY >= 0) and
            (VertexY + ScanY <= LastMapTileIndex) then
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[VertexX + ScanX, VertexY + ScanY];
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[VertexX + ScanX, VertexY + ScanY];
          end
          else
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] := 0;
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] := EmptyStructureTileKind;
          end;
      DirtyMinX := VertexX;
      DirtyMaxX := VertexX;
      DirtyMinY := VertexY;
      DirtyMaxY := VertexY;
      PropagateFreeTerrainRaise(0, 0);
      if EditResult = StatusSuccess then
      begin
        for ScanX := Integer(GFX.MaxInt32(0, VertexX - EditRadius)) to
          Integer(GFX.MinInt32(LastMapTileIndex, VertexX + EditRadius)) do
          for ScanY := Integer(GFX.MaxInt32(0, VertexY - EditRadius)) to
            Integer(GFX.MinInt32(LastMapTileIndex, VertexY + EditRadius)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              Workspace.TerrainEditHeight^.Cells[ScanX - VertexX, ScanY - VertexY];
            StructureTileKindMap^[ScanX, ScanY] :=
              Workspace.TerrainEditStructure^.Cells[ScanX - VertexX, ScanY - VertexY];
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
    end;
  end
  else
    EditResult := StatusWaterTooDeep;
  RaiseTerrainVertexFree := EditResult;
  FreeMem(RaisedCells, SizeOf(TRaisedCellQueue));
end;

{ ADDRESS: ENGLISH 0x00171290 }
{ ADDRESS: ERWEITERT 0x00171290 }
{ ADDRESS: MAIN 0x00161290 }
function LowerHeightAboveZero(VertexX, VertexY: Word): Word;
  { ADDRESS: ENGLISH 0x00171162 }
  { ADDRESS: ERWEITERT 0x00171162 }
  { ADDRESS: MAIN 0x00161162 }
  procedure LowerHeightRecursive(X, Y: Word);
  begin
    Dec(TerrainHeightMap^[X, Y]);
    if TerrainHeightMap^[X + 1, Y] - TerrainHeightMap^[X, Y] = 2 then
      LowerHeightRecursive(X + 1, Y);
    if TerrainHeightMap^[X, Y + 1] - TerrainHeightMap^[X, Y] = 2 then
      LowerHeightRecursive(X, Y + 1);
    if TerrainHeightMap^[X - 1, Y] - TerrainHeightMap^[X, Y] = 2 then
      LowerHeightRecursive(X - 1, Y);
    if TerrainHeightMap^[X, Y - 1] - TerrainHeightMap^[X, Y] = 2 then
      LowerHeightRecursive(X, Y - 1);
  end;
begin
  if TerrainHeightMap^[VertexX, VertexY] > 0 then
  begin
    LowerHeightRecursive(VertexX, VertexY);
    LowerHeightAboveZero := 0;
  end
  else
    LowerHeightAboveZero := 1;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00171907 }
{ ADDRESS: ERWEITERT 0x00171907 }
{ ADDRESS: MAIN 0x00161907 }
function LowerTerrainVertexWithCost(X, Y: Integer; ActorIndex: Byte; var EditCost: LongInt): Word;
var
  EditResult: Word;
  FailureY: Word;
  FailureX: Word;
  PackedFailurePosition: LongInt{$IFNDEF WIN32} absolute FailureX{$ENDIF};
  DirtyMinX: Byte;
  DirtyMaxX: Byte;
  DirtyMinY: Byte;
  DirtyMaxY: Byte;
  ScanX: Integer;
  ScanY: Integer;
{$F-}
  { ADDRESS: ENGLISH 0x001712c7 }
  { ADDRESS: ERWEITERT 0x001712c7 }
  { ADDRESS: MAIN 0x001612c7 }
  procedure PropagateTerrainLower(OffsetX, OffsetY: Integer);
  begin
{$IFDEF PLUS}
    if (Abs(OffsetX) >= EditRadius) or (Abs(OffsetY) >= EditRadius) then
    begin
      EditResult := StatusTerrainTooSteep;
      Exit;
    end;
{$ENDIF}
    if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] <> EmptyStructureTileKind then
      if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
      begin
        Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] := EmptyStructureTileKind;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        FailureX := OffsetX + X;
        FailureY := OffsetY + Y;
      end;
    if Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY] <> EmptyStructureTileKind then
      if Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY] = PalmTreeTileKind then
      begin
        Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY] := EmptyStructureTileKind;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        FailureX := OffsetX + X + 1;
        FailureY := OffsetY + Y;
      end;
    if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY + 1] <> EmptyStructureTileKind then
      if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY + 1] = PalmTreeTileKind then
      begin
        Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY + 1] := EmptyStructureTileKind;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        FailureX := OffsetX + X;
        FailureY := OffsetY + Y + 1;
      end;
    if Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY + 1] <> EmptyStructureTileKind then
      if Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY + 1] =
        PalmTreeTileKind then
      begin
        Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY + 1] := EmptyStructureTileKind;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        FailureX := OffsetX + X + 1;
        FailureY := OffsetY + Y + 1;
      end;
    if EditResult = StatusSuccess then
      if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        FailureX := OffsetX + X;
        FailureY := OffsetY + Y;
      end
      else if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        FailureX := OffsetX + X + 1;
        FailureY := OffsetY + Y;
      end
      else if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y + 1] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y + 1] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        FailureX := OffsetX + X;
        FailureY := OffsetY + Y + 1;
      end
      else if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y + 1] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y + 1] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        FailureX := OffsetX + X + 1;
        FailureY := OffsetY + Y + 1;
      end;
    if EditResult = StatusSuccess then
    begin
      Dec(Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, X + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, Y + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, X + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, Y + OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 0 then
        EditCost := EditCost + TerrainLowerToZeroCost
      else
        EditCost := EditCost + TerrainLowerAboveZeroCost;
      if Workspace.TerrainEditHeight^.Cells[OffsetX + 1, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX + 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY + 1] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX, OffsetY + 1);
      if Workspace.TerrainEditHeight^.Cells[OffsetX - 1, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX - 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY - 1] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX, OffsetY - 1);
    end;
  end;
{$F+}
begin
  FailureX := X;
  FailureY := Y;
  EditResult := StatusSuccess;
  EditCost := 0;
  if (X >= 0) and (X <= LastMapTileIndex) and (Y >= 0) and (Y <= LastMapTileIndex) then
  begin
    if TerrainHeightMap^[X, Y] <= 0 then
      EditResult := StatusAlreadyDeep
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
      for ScanX := -EditRadius to EditRadius do
        for ScanY := -EditRadius to EditRadius do
          if GFX.IsValidMapPoint(X + ScanX, Y + ScanY) then
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[X + ScanX, Y + ScanY];
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[X + ScanX, Y + ScanY];
          end
          else
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] := 0;
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] := EmptyStructureTileKind;
          end;
      DirtyMinX := X;
      DirtyMaxX := X;
      DirtyMinY := Y;
      DirtyMaxY := Y;
      PropagateTerrainLower(0, 0);
{$IFDEF PLUS}
      if DATEN.LanMatch and DATEN.IsHumanCompany(ActorIndex) and (EditResult = StatusSuccess) then
        if TerrainEditCrossesProperty(X, Y, ActorIndex) then EditResult := StatusNotYourProperty;
{$ENDIF}
      if ActorIndex = DATEN.ActiveCompany then
        if WORLDOBJ.GetActorBalance(ActorIndex) < EditCost then
          EditResult := StatusPlayerCannotAfford;
      if EditResult = StatusSuccess then
      begin
        for ScanX := Integer(GFX.MaxInt32(0, X - EditRadius)) to Integer(GFX.MinInt32(LastMapTileIndex, X + EditRadius)) do
          for ScanY := Integer(GFX.MaxInt32(0, Y - EditRadius)) to Integer(GFX.MinInt32(LastMapTileIndex, Y + EditRadius)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              Workspace.TerrainEditHeight^.Cells[ScanX - X, ScanY - Y];
            StructureTileKindMap^[ScanX, ScanY] :=
              Workspace.TerrainEditStructure^.Cells[ScanX - X, ScanY - Y];
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
        RedrawMapBetweenPoints(DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1);
        UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewMapArea(
          DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1);
        if TerrainHeightMap^[X, Y] = 0 then
          RemoveCellFromRegion(Byte(X), Byte(Y));
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
    end;
  end
  else
    EditResult := StatusAlreadyDeep;
  if EditResult <> StatusSuccess then
  begin
{$IFDEF WIN32}
    PackedFailurePosition := GFX.PackTile(FailureX, FailureY);
{$ENDIF}
    SpawnActorAtPosition(PackedFailurePosition, ShortTileHighlightActorKind);
    PackedBlockedTile := PackedFailurePosition;
  end;
  LowerTerrainVertexWithCost := EditResult;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00172053 }
{ ADDRESS: ERWEITERT 0x00172053 }
{ ADDRESS: MAIN 0x00162053 }
function LowerTerrainVertexFree(VertexX, VertexY: Integer): Word;
var
  EditResult: Word;
  DirtyMinX: Byte;
  DirtyMaxX: Byte;
  DirtyMinY: Byte;
  DirtyMaxY: Byte;
  ScanX: Integer;
  ScanY: Integer;
  { ADDRESS: ENGLISH 0x00171c54 }
  { ADDRESS: ERWEITERT 0x00171c54 }
  { ADDRESS: MAIN 0x00161c54 }
  procedure PropagateFreeTerrainLower(OffsetX, OffsetY: Integer);
  begin
{$IFDEF PLUS}
    if (Abs(OffsetX) >= EditRadius) or (Abs(OffsetY) >= EditRadius) then
    begin
      EditResult := StatusTerrainTooSteep;
      Exit;
    end;
{$ENDIF}
    if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
      Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY] := EmptyStructureTileKind;
    if Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY] = PalmTreeTileKind then
      Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY] := EmptyStructureTileKind;
    if Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY + 1] = PalmTreeTileKind then
      Workspace.TerrainEditStructure^.Cells[OffsetX, OffsetY + 1] := EmptyStructureTileKind;
    if Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY + 1] = PalmTreeTileKind then
      Workspace.TerrainEditStructure^.Cells[OffsetX + 1, OffsetY + 1] := EmptyStructureTileKind;
    if EditResult = StatusSuccess then
      if (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] >= FirstRiverBridgeTerrainKind) and
        (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = StatusSuccess then
      if (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY] >= FirstRiverBridgeTerrainKind) and
        (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = StatusSuccess then
      if (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY + 1] >= FirstRiverBridgeTerrainKind) and
        (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY + 1] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = StatusSuccess then
      if (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY + 1] >= FirstRiverBridgeTerrainKind) and
        (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY + 1] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = StatusSuccess then
    begin
      Dec(Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, VertexX + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, VertexY + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, VertexX + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, VertexY + OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX + 1, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX + 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY + 1] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX, OffsetY + 1);
      if Workspace.TerrainEditHeight^.Cells[OffsetX - 1, OffsetY] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX - 1, OffsetY);
      if Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY - 1] -
        Workspace.TerrainEditHeight^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX, OffsetY - 1);
    end;
  end;
begin
  EditResult := StatusSuccess;
  if (VertexX >= 0) and (VertexX <= LastMapTileIndex) and (VertexY >= 0) and (VertexY <= LastMapTileIndex) then
  begin
    if TerrainHeightMap^[VertexX, VertexY] <= 0 then
      EditResult := StatusAlreadyDeep
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
      for ScanX := -EditRadius to EditRadius do
        for ScanY := -EditRadius to EditRadius do
          if GFX.IsValidMapPoint(VertexX + ScanX, VertexY + ScanY) then
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[VertexX + ScanX, VertexY + ScanY];
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[VertexX + ScanX, VertexY + ScanY];
          end
          else
          begin
            Workspace.TerrainEditHeight^.Cells[ScanX, ScanY] := 0;
            Workspace.TerrainEditStructure^.Cells[ScanX, ScanY] := EmptyStructureTileKind;
          end;
      DirtyMinX := VertexX;
      DirtyMaxX := VertexX;
      DirtyMinY := VertexY;
      DirtyMaxY := VertexY;
      PropagateFreeTerrainLower(0, 0);
      if EditResult = StatusSuccess then
      begin
        for ScanX := Integer(GFX.MaxInt32(0, VertexX - EditRadius)) to
          Integer(GFX.MinInt32(LastMapTileIndex, VertexX + EditRadius)) do
          for ScanY := Integer(GFX.MaxInt32(0, VertexY - EditRadius)) to
            Integer(GFX.MinInt32(LastMapTileIndex, VertexY + EditRadius)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              Workspace.TerrainEditHeight^.Cells[ScanX - VertexX, ScanY - VertexY];
            StructureTileKindMap^[ScanX, ScanY] :=
              Workspace.TerrainEditStructure^.Cells[ScanX - VertexX, ScanY - VertexY];
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteGrid));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteGrid));
    end;
  end
  else
    EditResult := StatusAlreadyDeep;
  LowerTerrainVertexFree := EditResult;
end;

{ ADDRESS: ENGLISH 0x001729c0 }
{ ADDRESS: ERWEITERT 0x001729c0 }
{ ADDRESS: MAIN 0x001629c0 }
procedure RebuildLandRegions;
const
  PendingBufferBytes = SizeOf(TMapByteValues);
  UnassignedRegionId = $FFFF;
var
  NextRegionId: Word;
  PendingTileXs: Pointer;
  PendingTileYs: Pointer;
  PendingSteps: Pointer;
  ScanColumn: Byte;
  ScanRow: Byte;
  { ADDRESS: ENGLISH 0x001723c3 }
  { ADDRESS: ERWEITERT 0x001723c3 }
  { ADDRESS: MAIN 0x001623c3 }
  procedure FloodFillLandRegion(StartTileX, StartTileY: Byte);
  var
    FillFinished: Byte;
    ResumeStep: Byte;
    TileY: Byte;
    TileX: Byte;
    PendingCount: Word;
    CurrentStep: Byte;
    { PushState, PopState and EnterCell reach TileX, TileY, ResumeStep, PendingCount and the
      Pending* lists through the static link instead of parameters. }
    { ADDRESS: ENGLISH 0x001722dd }
    { ADDRESS: ERWEITERT 0x001722dd }
    { ADDRESS: MAIN 0x001622dd }
    procedure PushState(NextStep: Byte);
    begin
      PMapByteValues(PendingTileXs)^[PendingCount] := TileX;
      PMapByteValues(PendingTileYs)^[PendingCount] := TileY;
      PMapByteValues(PendingSteps)^[PendingCount] := NextStep;
      Inc(PendingCount);
    end;
    { ADDRESS: ENGLISH 0x0017233b }
    { ADDRESS: ERWEITERT 0x0017233b }
    { ADDRESS: MAIN 0x0016233b }
    procedure PopState;
    begin
      Dec(PendingCount);
      TileX := PMapByteValues(PendingTileXs)^[PendingCount];
      TileY := PMapByteValues(PendingTileYs)^[PendingCount];
      ResumeStep := PMapByteValues(PendingSteps)^[PendingCount];
    end;
    { ADDRESS: ENGLISH 0x0017239a }
    { ADDRESS: ERWEITERT 0x0017239a }
    { ADDRESS: MAIN 0x0016239a }
    procedure EnterCell(NextTileX, NextTileY: Byte);
    begin
      TileX := NextTileX;
      TileY := NextTileY;
      ResumeStep := 0;
    end;
  begin
    PendingCount := 0;
    FillFinished := 0;
    EnterCell(StartTileX, StartTileY);
    while FillFinished = 0 do
    begin
      CurrentStep := ResumeStep;
      case CurrentStep of
      0:
        begin
          TileRegionIdHalfMap^[TileX div 2, TileY] := NextRegionId;
          ResumeStep := 1;
        end;
      1:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX, TileY - 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
          begin
            PushState(2);
            EnterCell(TileX, TileY - 1);
          end
          else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and
            (TerrainHeightMap^[TileX + 1, TileY - 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
          begin
            PushState(2);
            EnterCell(TileX + 1, TileY - 1);
          end
          else
            ResumeStep := 2;
        end
        else if (TerrainHeightMap^[TileX, TileY - 1] > 0) and
          (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
        begin
          PushState(2);
          EnterCell(TileX, TileY - 1);
        end
        else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and
          (TerrainHeightMap^[TileX - 1, TileY - 1] > 0) and
          (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
        begin
          PushState(2);
          EnterCell(TileX - 1, TileY - 1);
        end
        else
          ResumeStep := 2;
      2:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX, TileY + 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
          begin
            PushState(3);
            EnterCell(TileX, TileY + 1);
          end
          else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and
            (TerrainHeightMap^[TileX + 1, TileY + 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
          begin
            PushState(3);
            EnterCell(TileX + 1, TileY + 1);
          end
          else
            ResumeStep := 3;
        end
        else if (TerrainHeightMap^[TileX, TileY + 1] > 0) and
          (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
        begin
          PushState(3);
          EnterCell(TileX, TileY + 1);
        end
        else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and
          (TerrainHeightMap^[TileX - 1, TileY + 1] > 0) and
          (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
        begin
          PushState(3);
          EnterCell(TileX - 1, TileY + 1);
        end
        else
          ResumeStep := 3;
      3:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX - 1, TileY] > 0) and
            (TileRegionIdHalfMap^[TileX div 2 - 1, TileY] = UnassignedRegionId) then
          begin
            PushState(4);
            EnterCell(TileX - 1, TileY);
          end
          else
            ResumeStep := 4;
        end
        else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TerrainHeightMap^[TileX - 2, TileY] > 0) and
          (TileRegionIdHalfMap^[TileX div 2 - 1, TileY] = UnassignedRegionId) then
        begin
          PushState(4);
          EnterCell(TileX - 2, TileY);
        end
        else
          ResumeStep := 4;
      4:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TerrainHeightMap^[TileX + 2, TileY] > 0) and
            (TileRegionIdHalfMap^[TileX div 2 + 1, TileY] = UnassignedRegionId) then
          begin
            PushState(5);
            EnterCell(TileX + 2, TileY);
          end
          else
            ResumeStep := 5;
        end
        else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and
          (TileRegionIdHalfMap^[TileX div 2 + 1, TileY] = UnassignedRegionId) then
        begin
          PushState(5);
          EnterCell(TileX + 1, TileY);
        end
        else
          ResumeStep := 5;
      5:
        if PendingCount = 0 then
          FillFinished := 1
        else
          PopState;
      end;
    end;
  end;
begin
  GetMem(PendingTileXs, PendingBufferBytes);
  GetMem(PendingTileYs, PendingBufferBytes);
  GetMem(PendingSteps, PendingBufferBytes);
  NextRegionId := 1;
  for ScanRow := 0 to LastMapTileIndex do
    for ScanColumn := 0 to LastHalfTileIndex do
      TileRegionIdHalfMap^[ScanColumn, ScanRow] := UnassignedRegionId;
  for ScanRow := 0 to LastMapTileIndex do
    for ScanColumn := 0 to LastMapTileIndex do
      if ScanColumn mod 2 = 0 then
      begin
        if (TerrainHeightMap^[ScanColumn, ScanRow] = 0) and
          (TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] = UnassignedRegionId) then
          TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] := 0;
        if (TerrainHeightMap^[ScanColumn, ScanRow] > 0) and
          (TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] = UnassignedRegionId) then
        begin
          FloodFillLandRegion(ScanColumn, ScanRow);
          Inc(NextRegionId);
        end;
      end
      else if (TerrainHeightMap^[ScanColumn, ScanRow] > 0) and (TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] = 0) then
      begin
        FloodFillLandRegion(ScanColumn, ScanRow);
        Inc(NextRegionId);
      end;
  HighestRegionId := NextRegionId - 1;
  FreeMem(PendingTileXs, PendingBufferBytes);
  FreeMem(PendingTileYs, PendingBufferBytes);
  FreeMem(PendingSteps, PendingBufferBytes);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00172b9b }
{ ADDRESS: ERWEITERT 0x00172b9b }
{ ADDRESS: MAIN 0x00162b9b }
function LevelVertexToHeightWithCost(X, Y, TargetHeight: Integer; ActorIndex: Byte; var TotalCost: LongInt): Word;
var
  EditResult: Word;
  StepCost: LongInt;
begin
  TotalCost := 0;
  if (X > 0) and (Y > 0) and (X < LastMapTileIndex) and (Y < LastMapTileIndex) then
  begin
    EditResult := StatusSuccess;
    while (TerrainHeightMap^[X, Y] < TargetHeight) and (EditResult = StatusSuccess) do
    begin
      EditResult := RaiseTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end;
    while (TerrainHeightMap^[X, Y] > TargetHeight) and (EditResult = StatusSuccess) do
    begin
      EditResult := LowerTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end;
  end;
  { The original leaves EditResult unset for border and out-of-map vertices; every caller ignores the result. }
  LevelVertexToHeightWithCost := EditResult;
end;

{ ADDRESS: ENGLISH 0x00172c83 }
{ ADDRESS: ERWEITERT 0x00172c83 }
{ ADDRESS: MAIN 0x00162c83 }
function StepVertexTowardHeightWithCost(X, Y, TargetHeight: Integer; ActorIndex: Byte; var TotalCost: LongInt): Word;
var
  EditResult: Word;
  StepCost: LongInt;
begin
  TotalCost := 0;
  if (X > 0) and (Y > 0) and (X < LastMapTileIndex) and (Y < LastMapTileIndex) then
  begin
    EditResult := StatusSuccess;
    { kept: EditResult is still 0 in both tests below, but dropping them changes the generated code. }
    if (TerrainHeightMap^[X, Y] < TargetHeight) and (EditResult = StatusSuccess) then
    begin
      EditResult := RaiseTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end
    else if (TerrainHeightMap^[X, Y] > TargetHeight) and (EditResult = StatusSuccess) then
    begin
      EditResult := LowerTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end;
  end
  else
    EditResult := StatusOutsideMap;
  StepVertexTowardHeightWithCost := EditResult;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00172d70 }
{ ADDRESS: ERWEITERT 0x00172d70 }
{ ADDRESS: MAIN 0x00162d70 }
function LevelVertexToHeightFree(VertexX, VertexY, TargetHeight: Integer): Word;
var
  EditResult: Word;
begin
  EditResult := StatusSuccess;
  if (VertexX > 0) and (VertexY > 0) and (VertexX < LastMapTileIndex) and (VertexY < LastMapTileIndex) then
  begin
    while (TerrainHeightMap^[VertexX, VertexY] < TargetHeight) and (EditResult = StatusSuccess) do
      EditResult := RaiseTerrainVertexFree(VertexX, VertexY);
    while (TerrainHeightMap^[VertexX, VertexY] > TargetHeight) and (EditResult = StatusSuccess) do
      EditResult := LowerTerrainVertexFree(VertexX, VertexY);
  end
  else
    EditResult := StatusOutsideMap;
  LevelVertexToHeightFree := EditResult;
end;

{ ADDRESS: ENGLISH 0x00172e03 }
{ ADDRESS: ERWEITERT 0x00172e03 }
{ ADDRESS: MAIN 0x00162e03 }
function LevelCellCornersToHeight(CellY, CellX, TargetHeight: Integer): Word;
var
  EditResult: Word;
begin
  { The repeated store is kept: dropping it changes the generated code. }
  EditResult := StatusSuccess;
  EditResult := LevelVertexToHeightFree(CellX, CellY, TargetHeight);
  if EditResult = StatusSuccess then
    EditResult := LevelVertexToHeightFree(CellX - 1, CellY, TargetHeight);
  if EditResult = StatusSuccess then
    EditResult := LevelVertexToHeightFree(CellX, CellY - 1, TargetHeight);
  if EditResult = StatusSuccess then
    EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, TargetHeight);
  LevelCellCornersToHeight := EditResult;
end;

{ ADDRESS: ENGLISH 0x00172e6f }
{ ADDRESS: ERWEITERT 0x00172e6f }
{ ADDRESS: MAIN 0x00162e6f }
function SetDirectionalCellSlope(CellY, CellX: Integer; UpperHeight, Direction: Byte): Word;
var
  EditResult: Word;
begin
  EditResult := StatusSuccess;
  case Direction of
    0:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight - 1);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight - 1);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight);
      end;
    1:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight - 1);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight - 1);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight);
      end;
    2:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight - 1);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight - 1);
      end;
    3:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight - 1);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight);
        if EditResult = StatusSuccess then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight - 1);
      end;
  end;
  SetDirectionalCellSlope := EditResult;
end;

{ ADDRESS: ENGLISH 0x00173030 }
{ ADDRESS: ERWEITERT 0x00173030 }
{ ADDRESS: MAIN 0x00163030 }
procedure ResetMapLayers;
var
  Col, Row: Byte;
begin
  for Row := 0 to LastMapTileIndex do
    for Col := 0 to LastMapTileIndex do
    begin
      TerrainHeightMap^[Col, Row] := 0;
      TerrainSlopeKindMap^[Col, Row] := FlatTerrainSlopeKind;
      StructureTileKindMap^[Col, Row] := EmptyStructureTileKind;
      TerrainBaseKindMap^[Col, Row] := WaterTerrainKind;
      TileVisualVariantMap^[Col, Row] := 0;
      TileOwnerIdMap^[Col, Row] := 0;
      TileRatingMap^[Col, Row] := 0;
    end;
  for Row := 0 to LastMapTileIndex do
    for Col := 0 to LastHalfTileIndex do
      TileRegionIdHalfMap^[Col, Row] := 0;
  HighestRegionId := 0;
  for Row := 0 to LastHalfTileIndex do
    for Col := 0 to LastHalfTileIndex do
      CoarseMapValues^[Col, Row] := NeutralCoarseMapValue;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00173199 }
{ ADDRESS: ERWEITERT 0x00173199 }
{ ADDRESS: MAIN 0x00163199 }
procedure RefreshTerrainTile(X, Y: Byte);
begin
  if GFX.IsValidMapPoint(X, Y) then
    if StructureTileKindMap^[X, Y] = EmptyStructureTileKind then
    begin
      case GetMinCellHeight(X, Y) of
        0: TerrainBaseKindMap^[X, Y] := WaterTerrainKind;
        1:
          if GetMaxCellHeight(X, Y) >= 3 then
          begin
            TerrainBaseKindMap^[X, Y] := GrassSandTerrainKind;
            TileVisualVariantMap^[X, Y] := 1;
          end
          else
            TerrainBaseKindMap^[X, Y] := SandTerrainKind;
        2:
          if GetMaxCellHeight(X, Y) >= 3 then
          begin
            TerrainBaseKindMap^[X, Y] := GrassSandTerrainKind;
            TileVisualVariantMap^[X, Y] := 0;
          end
          else
            TerrainBaseKindMap^[X, Y] := SandTerrainKind;
      else
        TerrainBaseKindMap^[X, Y] := GrassTerrainKind;
      end;
      if TerrainBaseKindMap^[X, Y] <> GrassSandTerrainKind then
        if TileVisualVariantMap^[X, Y] >=
          Integer(PGroundFrameEntries(GroundNumberTablePtr)^[TerrainSlopeTableOffsets[TerrainBaseKindMap^[X, Y]] +
                TerrainSlopeKindMap^[X, Y]].FrameCount) then
          TileVisualVariantMap^[X, Y] := 0;
    end;
end;

const
  LastSupportedSlopeKind = 18;

{ ADDRESS: ENGLISH 0x001733bc }
{ ADDRESS: ERWEITERT 0x001733bc }
{ ADDRESS: MAIN 0x001633bc }
procedure UpdateTerrainSlopesInRect(FirstTileX, FirstTileY, LastTileX, LastTileY: Byte);
var
  SlopeKind: Byte;
  TileX: Integer;
  TileY: Integer;
begin
  for TileY := FirstTileY to LastTileY + 1 do
    for TileX := FirstTileX to LastTileX + 1 do
    begin
      SlopeKind := 0;
      while not ((TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][0] =
            TerrainHeightMap^[TileX, TileY - 1]) and
          (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][1] =
            TerrainHeightMap^[TileX - 1, TileY - 1]) and
          (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][2] =
            TerrainHeightMap^[TileX - 1, TileY])) and
        (SlopeKind <= LastSupportedSlopeKind) do
        Inc(SlopeKind);
      { kept: both branches store SlopeKind, but merging them changes the generated code. }
      if SlopeKind > LastSupportedSlopeKind then
        TerrainSlopeKindMap^[TileX, TileY] := SlopeKind
      else
        TerrainSlopeKindMap^[TileX, TileY] := SlopeKind;
      if TerrainBaseKindMap^[TileX, TileY] < FirstRoadTerrainKind then
        RefreshTerrainTile(Byte(TileX), Byte(TileY));
    end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x0017354c }
{ ADDRESS: ERWEITERT 0x0017354c }
{ ADDRESS: MAIN 0x0016354c }
procedure UpdateAllTerrainSlopes;
var
  SlopeKind: Byte;
  TileX: Byte;
  TileY: Byte;
begin
  for TileY := 1 to LastInteriorTileIndex do
    for TileX := 1 to LastInteriorTileIndex do
      if GetMaxCellHeight(TileX, TileY) = 0 then
      begin
        TerrainSlopeKindMap^[TileX, TileY] := FlatTerrainSlopeKind;
        TerrainBaseKindMap^[TileX, TileY] := WaterTerrainKind;
      end
      else
      begin
        SlopeKind := 0;
        while not ((TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][0] =
              TerrainHeightMap^[TileX, TileY - 1]) and
            (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][1] =
              TerrainHeightMap^[TileX - 1, TileY - 1]) and
            (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][2] =
              TerrainHeightMap^[TileX - 1, TileY])) and
          (SlopeKind <= LastSupportedSlopeKind) do
          Inc(SlopeKind);
        { kept: both branches store SlopeKind, but merging them changes the generated code. }
        if SlopeKind > LastSupportedSlopeKind then
          TerrainSlopeKindMap^[TileX, TileY] := SlopeKind
        else
          TerrainSlopeKindMap^[TileX, TileY] := SlopeKind;
        RefreshTerrainTile(TileX, TileY);
      end;
end;

{ ADDRESS: ENGLISH 0x0017371e }
{ ADDRESS: ERWEITERT 0x0017371e }
{ ADDRESS: MAIN 0x0016371e }
procedure SwapMapCells(var FirstCell, SecondCell: TMapTilePoint);
var
  SavedCell: TMapTilePoint;
begin
  SavedCell := FirstCell;
  FirstCell := SecondCell;
  SecondCell := SavedCell;
end;

{ ADDRESS: ENGLISH 0x00173904 }
{ ADDRESS: ERWEITERT 0x00173904 }
{ ADDRESS: MAIN 0x00163904 }
procedure RaiseRandomTerrainPolygon(CenterX, CenterY, Radius: Integer);
const
  PolygonRadiusLimit = 50;
var
  CornerMinusXMinusY: GFX.TSignedMapPoint;
  CornerPlusXMinusY: GFX.TSignedMapPoint;
  CornerMinusXPlusY: GFX.TSignedMapPoint;
  CornerPlusXPlusY: GFX.TSignedMapPoint;
  FirstEdgeX: Integer;
  LastEdgeX: Integer;
  OffsetX: Integer;
  OffsetY: Integer;
  { ADDRESS: ENGLISH 0x0017375a }
  { ADDRESS: ERWEITERT 0x0017375a }
  { ADDRESS: MAIN 0x0016375a }
  procedure RasterizeTerrainPolygonEdge(EdgeStart, EdgeEnd: GFX.TSignedMapPoint);
  var
    AxisIndex: Integer;
    Slope: Double;
    CrossAxis: Double;
    Numerator: Double;
  begin
    if Abs(EdgeEnd.Y - EdgeStart.Y) > Abs(EdgeEnd.X - EdgeStart.X) then
    begin
      if EdgeStart.Y > EdgeEnd.Y then
        SwapMapCells(TMapTilePoint(EdgeStart), TMapTilePoint(EdgeEnd));
      Numerator := EdgeEnd.X - EdgeStart.X;
      Slope := Numerator / (EdgeEnd.Y - EdgeStart.Y);
      CrossAxis := EdgeStart.X;
      Workspace.TerrainPolygonMask^[EdgeStart.X, EdgeStart.Y] := 1;
      for AxisIndex := EdgeStart.Y + 1 to EdgeEnd.Y do
      begin
        CrossAxis := CrossAxis + Slope;
        Workspace.TerrainPolygonMask^[Round(CrossAxis), AxisIndex] := 1;
      end;
    end
    else
    begin
      if EdgeStart.X > EdgeEnd.X then
        SwapMapCells(TMapTilePoint(EdgeStart), TMapTilePoint(EdgeEnd));
      Numerator := EdgeEnd.Y - EdgeStart.Y;
      Slope := Numerator / (EdgeEnd.X - EdgeStart.X);
      CrossAxis := EdgeStart.Y;
      Workspace.TerrainPolygonMask^[EdgeStart.X, EdgeStart.Y] := 1;
      for AxisIndex := EdgeStart.X + 1 to EdgeEnd.X do
      begin
        CrossAxis := CrossAxis + Slope;
        Workspace.TerrainPolygonMask^[AxisIndex, Round(CrossAxis)] := 1;
      end;
    end;
  end;
begin
  Radius := GFX.MinInt32(Radius, PolygonRadiusLimit);
  if (CenterX > Radius) and (CenterY > Radius) and (LastMapTileIndex - Radius > CenterX) and
    (LastMapTileIndex - Radius > CenterY) then
  begin
    for OffsetX := -Radius to Radius do
      for OffsetY := -Radius to Radius do
      begin
        Workspace.TerrainPolygonMask^[OffsetX, OffsetY] := 0;
        Workspace.TerrainPolygonBackup^[OffsetX, OffsetY] :=
          TerrainHeightMap^[OffsetX + CenterX, OffsetY + CenterY];
      end;
    CornerMinusXMinusY.X := -(LongInt(Random(Radius) + 1));
    CornerMinusXMinusY.Y := -(LongInt(Random(Radius) + 1));
    CornerPlusXMinusY.X := Random(Radius) + 1;
    CornerPlusXMinusY.Y := -(LongInt(Random(Radius) + 1));
    CornerMinusXPlusY.X := -(LongInt(Random(Radius) + 1));
    CornerMinusXPlusY.Y := Random(Radius) + 1;
    CornerPlusXPlusY.X := Random(Radius) + 1;
    CornerPlusXPlusY.Y := Random(Radius) + 1;
    RasterizeTerrainPolygonEdge(CornerMinusXMinusY, CornerMinusXPlusY);
    RasterizeTerrainPolygonEdge(CornerPlusXMinusY, CornerPlusXPlusY);
    RasterizeTerrainPolygonEdge(CornerMinusXMinusY, CornerPlusXMinusY);
    RasterizeTerrainPolygonEdge(CornerMinusXPlusY, CornerPlusXPlusY);
    for OffsetY := -Radius to Radius do
    begin
      OffsetX := -Radius;
      while (Workspace.TerrainPolygonMask^[OffsetX, OffsetY] = 0) and (OffsetX <= Radius) do
        Inc(OffsetX);
      if OffsetX < Radius then
      begin
        FirstEdgeX := OffsetX;
        OffsetX := Radius;
        while (Workspace.TerrainPolygonMask^[OffsetX, OffsetY] = 0) and
          (OffsetX > FirstEdgeX) do
          Dec(OffsetX);
        LastEdgeX := OffsetX;
        for OffsetX := FirstEdgeX to LastEdgeX do
          Workspace.TerrainPolygonMask^[OffsetX, OffsetY] := 1;
      end;
    end;
    for OffsetX := -Radius to Radius do
      for OffsetY := -Radius to Radius do
        repeat
        until (Integer(Workspace.TerrainPolygonMask^[OffsetX, OffsetY] +
              Workspace.TerrainPolygonBackup^[OffsetX, OffsetY]) <=
            TerrainHeightMap^[OffsetX + CenterX, OffsetY + CenterY]) or
          (TerrainHeightMap^[OffsetX + CenterX, OffsetY + CenterY] >= MaxTerrainHeight) or
          (RaiseHeightWithinBounds(OffsetX + CenterX, OffsetY + CenterY) <> 0);
  end;
end;

{ ADDRESS: ENGLISH 0x00173c5c }
{ ADDRESS: ERWEITERT 0x00173c5c }
{ ADDRESS: MAIN 0x00163c5c }
procedure GenerateClosedPathTerrain;
const
  PathSegmentCount = 12;
  PercentScale = 100;
type
  TTerrainPathPoint = packed record
    X, Y: Integer;
  end;
var
  PathPoints: array[0..PathSegmentCount] of TTerrainPathPoint;
  SegmentPercent: Integer;
  ExtraPolygonCount, PolygonX, PolygonY: Word;
  PathIndex: Integer;
  PolygonIndex: Integer;
begin
  for PathIndex := 0 to PathSegmentCount - 1 do
  begin
    PathPoints[PathIndex].X := TerrainPathPointBounds[PathIndex, 0] + Random(TerrainPathPointBounds[PathIndex, 2] -
        TerrainPathPointBounds[PathIndex, 0]);
    PathPoints[PathIndex].Y := TerrainPathPointBounds[PathIndex, 1] + Random(TerrainPathPointBounds[PathIndex, 3] -
        TerrainPathPointBounds[PathIndex, 1]);
  end;
  PathPoints[PathSegmentCount] := PathPoints[0];
  for PathIndex := 0 to PathSegmentCount - 1 do
  begin
    for PolygonIndex := 1 to Workspace.SignedPrimaryPolygonCount^[TerrainPresetRow,
      TerrainPresetColumn] do
    begin
      SegmentPercent := Random(PercentScale + 1);
      PolygonX := (PathPoints[PathIndex + 1].X - PathPoints[PathIndex].X) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].X +
        LongInt(Random(Workspace.PrimaryPolygonJitter^[
              TerrainPresetRow, TerrainPresetColumn])) -
        LongInt(Workspace.PrimaryPolygonJitter^[
            TerrainPresetRow, TerrainPresetColumn] div 2);
      PolygonY := (PathPoints[PathIndex + 1].Y - PathPoints[PathIndex].Y) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].Y +
        LongInt(Random(Workspace.PrimaryPolygonJitter^[
              TerrainPresetRow, TerrainPresetColumn])) -
        LongInt(Workspace.PrimaryPolygonJitter^[
            TerrainPresetRow, TerrainPresetColumn] div 2);
      RaiseRandomTerrainPolygon(PolygonX, PolygonY,
        Random(Workspace.SignedPrimaryPolygonRadius^[TerrainPresetRow,
            TerrainPresetColumn]) + 1);
    end;
    for PolygonIndex := 1 to Workspace.SignedSecondaryPolygonCount^[TerrainPresetRow,
      TerrainPresetColumn] do
    begin
      SegmentPercent := Random(PercentScale + 1);
      PolygonX := (PathPoints[PathIndex + 1].X - PathPoints[PathIndex].X) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].X +
        LongInt(Random(Workspace.SecondaryPolygonJitter^[
              TerrainPresetRow, TerrainPresetColumn])) -
        LongInt(Workspace.PrimaryPolygonJitter^[
            TerrainPresetRow, TerrainPresetColumn] div 2);
      PolygonY := (PathPoints[PathIndex + 1].Y - PathPoints[PathIndex].Y) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].Y +
        LongInt(Random(Workspace.SecondaryPolygonJitter^[
              TerrainPresetRow, TerrainPresetColumn])) -
        LongInt(Workspace.PrimaryPolygonJitter^[
            TerrainPresetRow, TerrainPresetColumn] div 2);
      RaiseRandomTerrainPolygon(PolygonX, PolygonY,
        Random(Workspace.SignedSecondaryPolygonRadius^[TerrainPresetRow,
            TerrainPresetColumn]) + 1);
    end;
  end;
  ExtraPolygonCount := Random(30) + 20;
  for PathIndex := 1 to ExtraPolygonCount do
    RaiseRandomTerrainPolygon(LongInt(TerrainPathPointBounds[PathSegmentCount, 2] -
          TerrainPathPointBounds[PathSegmentCount, 0]) * Random(PercentScale + 1) div PercentScale +
        TerrainPathPointBounds[PathSegmentCount, 0],
      LongInt(TerrainPathPointBounds[PathSegmentCount, 3] - TerrainPathPointBounds[PathSegmentCount, 1]) *
        Random(PercentScale + 1) div PercentScale + TerrainPathPointBounds[PathSegmentCount, 1],
      Random(3) + 2);
end;

{ ADDRESS: ENGLISH 0x0017404c }
{ ADDRESS: ERWEITERT 0x0017404c }
{ ADDRESS: MAIN 0x0016404c }
procedure ScatterTerrainPolygonsInCircle(CenterX, CenterY, CircleRadius, ScatterOdds, PolygonRadiusLimit: Integer);
var
  RadiusSquared: LongInt;
  TileX: Integer;
  TileY: Integer;
  PolygonRadius: Integer;
begin
  RadiusSquared := SquareInt32(CircleRadius);
  PolygonRadiusLimit := MinInt32(39, PolygonRadiusLimit);
  for TileX := CenterX - CircleRadius to CenterX + CircleRadius do
    for TileY := CenterY - CircleRadius to CenterY + CircleRadius do
      if (SquareInt32(TileX - CenterX) + SquareInt32(TileY - CenterY) <= RadiusSquared) and (Random(ScatterOdds) = 0) then
      begin
        PolygonRadius := Random(PolygonRadiusLimit - 4) + 4;
        case PolygonRadius of
          1..49: RaiseRandomTerrainPolygon(TileX, TileY, PolygonRadius);
        end;
      end;
end;

{ ADDRESS: ENGLISH 0x0017412c }
{ ADDRESS: ERWEITERT 0x0017412c }
{ ADDRESS: MAIN 0x0016412c }
procedure GenerateCentralTerrain;
begin
  ScatterTerrainPolygonsInCircle(LastHalfTileIndex, LastHalfTileIndex,
    Workspace.CentralRadius^[TerrainPresetRow, TerrainPresetColumn],
    Workspace.CentralOdds^[TerrainPresetRow, TerrainPresetColumn], 35);
  ScatterTerrainPolygonsInCircle(Random(50) + 100, Random(50) + 100,
    Workspace.CentralRadius^[TerrainPresetRow, TerrainPresetColumn] - 30,
    Workspace.OffsetCentralOdds^[TerrainPresetRow, TerrainPresetColumn], 20);
end;

{ ADDRESS: ENGLISH 0x001741b5 }
{ ADDRESS: ERWEITERT 0x001741b5 }
{ ADDRESS: MAIN 0x001641b5 }
procedure GenerateScatteredTerrain(CircleCount: Integer);
var
  CircleIndex: Integer;
begin
  for CircleIndex := 1 to CircleCount do
    ScatterTerrainPolygonsInCircle(Random(200) + 25, Random(200) + 25,
      Random(10) + Integer(Workspace.ScatterRadius^[TerrainPresetRow, TerrainPresetColumn]),
      Random(15) + Integer(Workspace.ScatterOdds^[TerrainPresetRow, TerrainPresetColumn]), 15);
end;

{ ADDRESS: ENGLISH 0x0017424f }
{ ADDRESS: ERWEITERT 0x0017424f }
{ ADDRESS: MAIN 0x0016424f }
procedure AssignRiverTileGraphic(TileY, TileX: Word; IncomingDirection, OutgoingDirection: Byte);
var
  BaseKind, SlopeKind, GraphicIndex: Byte;
begin
  BaseKind := TerrainBaseKindMap^[TileX, TileY];
  SlopeKind := TerrainSlopeKindMap^[TileX, TileY];
  GraphicIndex := 255;
  case IncomingDirection of
    0:
      case OutgoingDirection of
        0:
          case SlopeKind of
            FlatTerrainSlopeKind:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 4;
                GrassTerrainKind: GraphicIndex := 5;
              end;
            3:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 25;
                GrassTerrainKind: GraphicIndex := 26;
                GrassSandTerrainKind: GraphicIndex := 27;
                WaterTerrainKind: GraphicIndex := 31;
              end;
          end;
        1:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 12;
            GrassTerrainKind: GraphicIndex := 13;
          end;
        3:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 10;
            GrassTerrainKind: GraphicIndex := 11;
          end;
      end;
    1:
      case OutgoingDirection of
        0:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 8;
            GrassTerrainKind: GraphicIndex := 9;
          end;
        1:
          case SlopeKind of
            FlatTerrainSlopeKind:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 6;
                GrassTerrainKind: GraphicIndex := 7;
              end;
            0:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 16;
                GrassTerrainKind: GraphicIndex := 17;
                GrassSandTerrainKind: GraphicIndex := 18;
                WaterTerrainKind: GraphicIndex := 28;
              end;
          end;
        2:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 10;
            GrassTerrainKind: GraphicIndex := 11;
          end;
      end;
    2:
      case OutgoingDirection of
        1:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 14;
            GrassTerrainKind: GraphicIndex := 15;
          end;
        2:
          case SlopeKind of
            FlatTerrainSlopeKind:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 4;
                GrassTerrainKind: GraphicIndex := 5;
              end;
            1:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 19;
                GrassTerrainKind: GraphicIndex := 20;
                GrassSandTerrainKind: GraphicIndex := 21;
                WaterTerrainKind: GraphicIndex := 29;
              end;
          end;
        3:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 8;
            GrassTerrainKind: GraphicIndex := 9;
          end;
      end;
    3:
      case OutgoingDirection of
        0:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 14;
            GrassTerrainKind: GraphicIndex := 15;
          end;
        2:
          case BaseKind of
            SandTerrainKind: GraphicIndex := 12;
            GrassTerrainKind: GraphicIndex := 13;
          end;
        3:
          case SlopeKind of
            FlatTerrainSlopeKind:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 6;
                GrassTerrainKind: GraphicIndex := 7;
              end;
            2:
              case BaseKind of
                SandTerrainKind: GraphicIndex := 22;
                GrassTerrainKind: GraphicIndex := 23;
                GrassSandTerrainKind: GraphicIndex := 24;
                WaterTerrainKind: GraphicIndex := 30;
              end;
          end;
      end;
  end;
  if GraphicIndex <> 255 then
  begin
    StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
    TerrainBaseKindMap^[TileX, TileY] := GraphicIndex + FirstRiverBridgeTerrainKind;
  end;
end;

{ ADDRESS: ENGLISH 0x00174506 }
{ ADDRESS: ERWEITERT 0x00174506 }
{ ADDRESS: MAIN 0x00164506 }
function ChooseRiverSourceCandidate(var SourceCell: TMapTilePoint): Boolean;
const
  SourceSearchLimit = 1500;
var
  AttemptCount: Word;
begin
  AttemptCount := 0;
  repeat
    Inc(AttemptCount);
    SourceCell.X := Random(LastInteriorTileIndex) + 1;
    SourceCell.Y := Random(LastInteriorTileIndex) + 1;
  until (AttemptCount >= SourceSearchLimit) or (GetMinCellHeight(SourceCell.X, SourceCell.Y) >= 4);
  { The original test never passes: the loop exits at AttemptCount = SourceSearchLimit, so a failed search
    still returns True with the last random cell. }
  if AttemptCount > SourceSearchLimit then
    ChooseRiverSourceCandidate := False
  else
    ChooseRiverSourceCandidate := True;
end;

{ ADDRESS: ENGLISH 0x00174560 }
{ ADDRESS: ERWEITERT 0x00174560 }
{ ADDRESS: MAIN 0x00164560 }
procedure StepCellInCardinalDirection(Cell: PMapTilePoint; Direction: Byte);
begin
  case Direction of
    0: Inc(Cell^.Y);
    1: Inc(Cell^.X);
    2: Dec(Cell^.Y);
    3: Dec(Cell^.X);
  end;
end;

{ ADDRESS: ENGLISH 0x0017459a }
{ ADDRESS: ERWEITERT 0x0017459a }
{ ADDRESS: MAIN 0x0016459a }
function FlattenRiverSourcePair(SourceCell, AdjacentCell: TMapTilePoint; UnusedDirection: Byte): Word;
var
  SharedHeight: Byte;
  EditResult: Word;
begin
  SharedHeight := GFX.MinInt32(GetMinCellHeight(SourceCell.X, SourceCell.Y),
    GetMinCellHeight(AdjacentCell.X, AdjacentCell.Y));
  if SharedHeight >= 3 then
  begin
    EditResult := LevelCellCornersToHeight(SourceCell.Y, SourceCell.X, SharedHeight);
    if EditResult = StatusSuccess then
      EditResult := LevelCellCornersToHeight(AdjacentCell.Y, AdjacentCell.X, SharedHeight);
    if EditResult = StatusSuccess then
      FlattenRiverSourcePair := 0
    else
      FlattenRiverSourcePair := 1;
  end
  else
    FlattenRiverSourcePair := 1;
end;

{ ADDRESS: ENGLISH 0x00174618 }
{ ADDRESS: ERWEITERT 0x00174618 }
{ ADDRESS: MAIN 0x00164618 }
function PlaceRiverSourcePair(var RiverCell: TMapTilePoint; var Direction: Byte): Word;
const
  CardinalDirectionCount = 4;
var
  AdjacentCell: TMapTilePoint;
begin
  Direction := Random(CardinalDirectionCount);
  AdjacentCell := RiverCell;
  StepCellInCardinalDirection(@AdjacentCell, Direction);
  if FlattenRiverSourcePair(RiverCell, AdjacentCell, Direction) = 0 then
  begin
    StructureTileKindMap^[RiverCell.X, RiverCell.Y] := EmptyStructureTileKind;
    StructureTileKindMap^[AdjacentCell.X, AdjacentCell.Y] := EmptyStructureTileKind;
    TerrainBaseKindMap^[RiverCell.X, RiverCell.Y] := Direction * 2 + 87;
    TerrainBaseKindMap^[AdjacentCell.X, AdjacentCell.Y] := Direction * 2 + 88;
    RiverCell := AdjacentCell;
    StepCellInCardinalDirection(@RiverCell, Direction);
    PlaceRiverSourcePair := 0;
  end
  else
    PlaceRiverSourcePair := 1;
end;

{ ADDRESS: ENGLISH 0x0017470c }
{ ADDRESS: ERWEITERT 0x0017470c }
{ ADDRESS: MAIN 0x0016470c }
function SumCellCornerHeights(TileX, TileY: Integer): Word;
begin
  SumCellCornerHeights := TerrainHeightMap^[TileX, TileY] + TerrainHeightMap^[TileX, TileY - 1] +
    TerrainHeightMap^[TileX - 1, TileY] + TerrainHeightMap^[TileX - 1, TileY - 1];
end;

{ ADDRESS: ENGLISH 0x00174786 }
{ ADDRESS: ERWEITERT 0x00174786 }
{ ADDRESS: MAIN 0x00164786 }
function HasAdjacentRiverTile(TileX, TileY: Integer): Boolean;
begin
  if (TerrainBaseKindMap^[TileX - 1, TileY] >= FirstRiverBridgeTerrainKind) or
    (TerrainBaseKindMap^[TileX + 1, TileY] >= FirstRiverBridgeTerrainKind) or
    (TerrainBaseKindMap^[TileX, TileY - 1] >= FirstRiverBridgeTerrainKind) or
    (TerrainBaseKindMap^[TileX, TileY + 1] >= FirstRiverBridgeTerrainKind) then
    HasAdjacentRiverTile := True
  else
    HasAdjacentRiverTile := False;
end;

{ ADDRESS: ENGLISH 0x001747ff }
{ ADDRESS: ERWEITERT 0x001747ff }
{ ADDRESS: MAIN 0x001647ff }
function CountAdjacentRiverTiles(TileY, TileX: Integer): Integer;
var
  AdjacentCount: Word;
begin
  AdjacentCount := 0;
  if TerrainBaseKindMap^[TileX - 1, TileY] >= FirstRiverBridgeTerrainKind then Inc(AdjacentCount);
  if TerrainBaseKindMap^[TileX, TileY - 1] >= FirstRiverBridgeTerrainKind then Inc(AdjacentCount);
  if TerrainBaseKindMap^[TileX + 1, TileY] >= FirstRiverBridgeTerrainKind then Inc(AdjacentCount);
  if TerrainBaseKindMap^[TileX, TileY + 1] >= FirstRiverBridgeTerrainKind then Inc(AdjacentCount);
  CountAdjacentRiverTiles := AdjacentCount;
end;

{ ADDRESS: ENGLISH 0x001748d7 }
{ ADDRESS: ERWEITERT 0x001748d7 }
{ ADDRESS: MAIN 0x001648d7 }
function ChooseRiverDirectionByHeight(TileY, TileX: Integer; IncomingDirection: Byte): Byte;
const
  BlockedHeightScore = $FFFF;
var
  MinusYScore, MinusXScore, PlusYScore, PlusXScore: Word;
  TryMinusY, TryMinusX, TryPlusY, TryPlusX: Word;
  BestScore: Word;
  SampleDistance: Word;
  { ADDRESS: ENGLISH 0x00174885 }
  { ADDRESS: ERWEITERT 0x00174885 }
  { ADDRESS: MAIN 0x00164885 }
  function GetRiverCandidateHeightScore(CandidateX, CandidateY: Integer): Word;
  var
    HeightScore: Word;
  begin
    if (CandidateX >= 1) and (CandidateY >= 1) and (CandidateX <= LastInteriorTileIndex) and
      (CandidateY <= LastInteriorTileIndex) then
    begin
      if HasAdjacentRiverTile(CandidateX, CandidateY) then
        HeightScore := BlockedHeightScore
      else
        HeightScore := SumCellCornerHeights(CandidateX, CandidateY);
    end
    else
      HeightScore := BlockedHeightScore;
    GetRiverCandidateHeightScore := HeightScore;
  end;
begin
  TryMinusY := 1;
  TryMinusX := 1;
  TryPlusY := 1;
  TryPlusX := 1;
  case IncomingDirection of
    0:
      begin
        TryMinusY := 0;
        MinusYScore := BlockedHeightScore;
      end;
    1:
      begin
        TryMinusX := 0;
        MinusXScore := BlockedHeightScore;
      end;
    2:
      begin
        TryPlusY := 0;
        PlusYScore := BlockedHeightScore;
      end;
    3:
      begin
        TryPlusX := 0;
        PlusXScore := BlockedHeightScore;
      end;
  end;
  SampleDistance := 1;
  repeat
    if TryMinusY = 1 then
      MinusYScore := GetRiverCandidateHeightScore(TileX, TileY - SampleDistance);
    if TryMinusX = 1 then
      MinusXScore := GetRiverCandidateHeightScore(TileX - SampleDistance, TileY);
    if TryPlusY = 1 then
      PlusYScore := GetRiverCandidateHeightScore(TileX, TileY + SampleDistance);
    if TryPlusX = 1 then
      PlusXScore := GetRiverCandidateHeightScore(TileX + SampleDistance, TileY);
    BestScore := GFX.MinInt32(MinusYScore, GFX.MinInt32(MinusXScore, GFX.MinInt32(PlusYScore, PlusXScore)));
    if MinusYScore > BestScore then
    begin
      TryMinusY := 0;
      MinusYScore := BlockedHeightScore;
    end;
    if MinusXScore > BestScore then
    begin
      TryMinusX := 0;
      MinusXScore := BlockedHeightScore;
    end;
    if PlusXScore > BestScore then
    begin
      TryPlusX := 0;
      PlusXScore := BlockedHeightScore;
    end;
    if PlusYScore > BestScore then
    begin
      TryPlusY := 0;
      PlusYScore := BlockedHeightScore;
    end;
    Inc(SampleDistance);
  until (TryMinusX + TryMinusY + TryPlusY + TryPlusX) <= 1;
  if TryMinusX = 1 then
    ChooseRiverDirectionByHeight := 3;
  if TryMinusY = 1 then
    ChooseRiverDirectionByHeight := 2;
  if TryPlusY = 1 then
    ChooseRiverDirectionByHeight := 0;
  if TryPlusX = 1 then
    ChooseRiverDirectionByHeight := 1;
end;

{ ADDRESS: ENGLISH 0x00174a7d }
{ ADDRESS: ERWEITERT 0x00174a7d }
{ ADDRESS: MAIN 0x00164a7d }
function AdvanceRiverOneTile(var RiverCell: TMapTilePoint; var IncomingDirection: Byte): Word;
var
  EntryHeight: Byte;
  CandidateHeight: Byte;
  NextDirection: Byte;
  EditResult: Word;
begin
  case IncomingDirection of
    0, 1: EntryHeight := TerrainHeightMap^[RiverCell.X - 1, RiverCell.Y - 1];
    2, 3: EntryHeight := TerrainHeightMap^[RiverCell.X, RiverCell.Y];
  end;
  if GetMaxCellHeight(RiverCell.X, RiverCell.Y) > EntryHeight then
    CandidateHeight := EntryHeight
  else
    CandidateHeight := GFX.MaxInt32(0, EntryHeight - 1);
  { The repeated store is kept: dropping it changes the generated code. }
  EditResult := StatusSuccess;
  if CandidateHeight = EntryHeight then
  begin
    EditResult := LevelCellCornersToHeight(RiverCell.Y, RiverCell.X, EntryHeight);
    if EditResult = StatusSuccess then
      NextDirection := ChooseRiverDirectionByHeight(RiverCell.Y, RiverCell.X, IncomingDirection);
  end
  else
  begin
    EditResult := SetDirectionalCellSlope(RiverCell.Y, RiverCell.X, EntryHeight, IncomingDirection);
    NextDirection := IncomingDirection;
  end;
  if EditResult = StatusSuccess then
    if CountAdjacentRiverTiles(RiverCell.Y, RiverCell.X) > 1 then
      EditResult := 1
    else
    begin
      AssignRiverTileGraphic(RiverCell.Y, RiverCell.X, IncomingDirection, NextDirection);
      case NextDirection of
        0: Inc(RiverCell.Y);
        1: Inc(RiverCell.X);
        2: Dec(RiverCell.Y);
        3: Dec(RiverCell.X);
      end;
      IncomingDirection := NextDirection;
    end;
  AdvanceRiverOneTile := EditResult;
end;

{ ADDRESS: ENGLISH 0x00174bea }
{ ADDRESS: ERWEITERT 0x00174bea }
{ ADDRESS: MAIN 0x00164bea }
function GetOppositeCardinalDirection(Direction: Byte): ShortInt;
begin
  GetOppositeCardinalDirection := (Direction + 2) mod 4;
end;

{ ADDRESS: ENGLISH 0x00174cb1 }
{ ADDRESS: ERWEITERT 0x00174cb1 }
{ ADDRESS: MAIN 0x00164cb1 }
procedure EraseFailedRiver(RiverCell: TMapTilePoint; Direction: Byte);
var
  EraseResult: Word;
  { ADDRESS: ENGLISH 0x00174c06 }
  { ADDRESS: ERWEITERT 0x00174c06 }
  { ADDRESS: MAIN 0x00164c06 }
  function StepToAdjacentRiverTileForErasure(var CurrentCell: TMapTilePoint): Word;
  begin
    StepToAdjacentRiverTileForErasure := 0;
    if TerrainBaseKindMap^[CurrentCell.X, CurrentCell.Y - 1] >= FirstRiverBridgeTerrainKind then
      Dec(CurrentCell.Y)
    else if TerrainBaseKindMap^[CurrentCell.X - 1, CurrentCell.Y] >= FirstRiverBridgeTerrainKind then
      Dec(CurrentCell.X)
    else if TerrainBaseKindMap^[CurrentCell.X, CurrentCell.Y + 1] >= FirstRiverBridgeTerrainKind then
      Inc(CurrentCell.Y)
    else if TerrainBaseKindMap^[CurrentCell.X + 1, CurrentCell.Y] >= FirstRiverBridgeTerrainKind then
      Inc(CurrentCell.X)
    else
      StepToAdjacentRiverTileForErasure := 1;
  end;
begin
  StepCellInCardinalDirection(@RiverCell, GetOppositeCardinalDirection(Direction));
  if TerrainBaseKindMap^[RiverCell.X, RiverCell.Y] >= FirstRiverBridgeTerrainKind then
    RefreshTerrainTile(Byte(RiverCell.X), Byte(RiverCell.Y));
  EraseResult := StepToAdjacentRiverTileForErasure(RiverCell);
  while EraseResult = 0 do
  begin
    RefreshTerrainTile(Byte(RiverCell.X), Byte(RiverCell.Y));
    EraseResult := StepToAdjacentRiverTileForErasure(RiverCell);
  end;
end;

{ ADDRESS: ENGLISH 0x00174d19 }
{ ADDRESS: ERWEITERT 0x00174d19 }
{ ADDRESS: MAIN 0x00164d19 }
procedure GenerateSingleRiver;
var
  RiverCell: TMapTilePoint;
  Direction: Byte;
  RiverResult: Word;
begin
  if ChooseRiverSourceCandidate(RiverCell) then
  begin
    RiverResult := PlaceRiverSourcePair(RiverCell, Direction);
    if RiverResult = 0 then
    begin
      repeat
        RiverResult := AdvanceRiverOneTile(RiverCell, Direction);
      until (GetMaxCellHeight(RiverCell.X, RiverCell.Y) = 0) or (RiverResult <> 0);
      if RiverResult <> 0 then
        EraseFailedRiver(RiverCell, Direction);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00174d79 }
{ ADDRESS: ERWEITERT 0x00174d79 }
{ ADDRESS: MAIN 0x00164d79 }
procedure GenerateRivers(RiverCount: Word);
var
  RiverIndex: Word;
begin
  for RiverIndex := 1 to RiverCount do
    GenerateSingleRiver;
end;

{ ADDRESS: ENGLISH 0x00174dae }
{ ADDRESS: ERWEITERT 0x00174dae }
{ ADDRESS: MAIN 0x00164dae }
procedure PopulateTerrainVariantsAndPalmTrees;
var
  Col, Row: Byte;
begin
  for Row := 1 to LastInteriorTileIndex do
    for Col := 1 to LastInteriorTileIndex do
      if (TerrainBaseKindMap^[Col, Row] = GrassTerrainKind) or (TerrainBaseKindMap^[Col, Row] = SandTerrainKind) or
        (TerrainBaseKindMap^[Col, Row] = GrassSandTerrainKind) then
      begin
        if TerrainBaseKindMap^[Col, Row] <> GrassSandTerrainKind then
          if TerrainSlopeKindMap^[Col, Row] = FlatTerrainSlopeKind then
            case Random(6) of
              0..2: TileVisualVariantMap^[Col, Row] := 0;
              3: TileVisualVariantMap^[Col, Row] := 1;
              4: TileVisualVariantMap^[Col, Row] := 2;
              5: TileVisualVariantMap^[Col, Row] := 3;
            end
          else
            TileVisualVariantMap^[Col, Row] := Random(2);
        if StructureTileKindMap^[Col, Row] = EmptyStructureTileKind then
          if Random(100) < DATEN.InitialPalmTreeChance then
          begin
            StructureTileKindMap^[Col, Row] := PalmTreeTileKind;
            TileVisualVariantMap^[Col, Row] := Byte(TileVisualVariantMap^[Col, Row] *
                PTileRenderDefinitions(TileRenderDefinitionsPtr)^[PalmTreeTileKind].FramePeriod +
                Random(PTileRenderDefinitions(TileRenderDefinitionsPtr)^[PalmTreeTileKind].VariantCount));
          end;
      end;
end;

{ ADDRESS: ENGLISH 0x00174fd1 }
{ ADDRESS: ERWEITERT 0x00174fd1 }
{ ADDRESS: MAIN 0x00164fd1 }
procedure SmoothTerrainHeights;
var
  HeightDifferenceFromNeighbors: Integer;
  TileX: Word;
  TileY: Word;
begin
  for TileX := 1 to LastInteriorTileIndex do
    for TileY := 1 to LastInteriorTileIndex do
    begin
      HeightDifferenceFromNeighbors := TerrainHeightMap^[TileX, TileY] * 4 - TerrainHeightMap^[TileX - 1, TileY] -
        TerrainHeightMap^[TileX, TileY - 1] -
        TerrainHeightMap^[TileX + 1, TileY] - TerrainHeightMap^[TileX, TileY + 1];
      if HeightDifferenceFromNeighbors >= 3 then
        LowerHeightAboveZero(TileX, TileY)
      else if HeightDifferenceFromNeighbors <= -3 then
        RaiseHeightWithinBounds(TileX, TileY);
    end;
  for TileX := LastInteriorTileIndex downto 1 do
    for TileY := LastInteriorTileIndex downto 1 do
    begin
      HeightDifferenceFromNeighbors := TerrainHeightMap^[TileX, TileY] * 4 - TerrainHeightMap^[TileX - 1, TileY] -
        TerrainHeightMap^[TileX, TileY - 1] -
        TerrainHeightMap^[TileX + 1, TileY] - TerrainHeightMap^[TileX, TileY + 1];
      if HeightDifferenceFromNeighbors >= 3 then
        LowerHeightAboveZero(TileX, TileY)
      else if HeightDifferenceFromNeighbors <= -3 then
        RaiseHeightWithinBounds(TileX, TileY);
    end;
end;

{ ADDRESS: ENGLISH 0x001752a4 }
{ ADDRESS: ERWEITERT 0x001752a4 }
{ ADDRESS: MAIN 0x001652a4 }
procedure ApplyInitialCoarseMapEffects;
var
  ScanTileX: Byte;
  ScanTileY: Byte;
  { ADDRESS: ENGLISH 0x0017517b }
  { ADDRESS: ERWEITERT 0x0017517b }
  { ADDRESS: MAIN 0x0016517b }
  procedure ApplyInitialCoarseCellEffects(TileX, TileY: Byte);
  begin
    if TerrainBaseKindMap^[TileX, TileY] >= FirstRiverBridgeTerrainKind then
      GFX.ScaleCoarseMapAtPoint(TileX, TileY, 112);
    if TerrainBaseKindMap^[TileX, TileY] = WaterTerrainKind then
      if TerrainSlopeKindMap^[TileX, TileY] <> FlatTerrainSlopeKind then
        GFX.ScaleCoarseMapAtPoint(TileX, TileY, 108);
    if TerrainBaseKindMap^[TileX, TileY] = SandTerrainKind then
      if TerrainHeightMap^[TileX, TileY] <= 1 then
        GFX.ScaleCoarseMapAtPoint(TileX, TileY, 101);
    if StructureTileKindMap^[TileX, TileY] <> EmptyStructureTileKind then
      GFX.ApplyTileCoarseMapEffect(TileX, TileY, StructureTileKindMap^[TileX, TileY], 0);
  end;
begin
  for ScanTileX := 0 to LastMapTileIndex do
    for ScanTileY := 0 to LastMapTileIndex do
      ApplyInitialCoarseCellEffects(ScanTileX, ScanTileY);
end;
{$F+}

{ ADDRESS: ENGLISH 0x001752d4 }
{ ADDRESS: ERWEITERT 0x001752d4 }
{ ADDRESS: MAIN 0x001652d4 }
procedure InitializeMapTerrain;
begin
{$IFDEF PLUS}
  LanIslandSeedMode := 0;
  LanSeaTicks := 0;
{$ENDIF}
  if (PBackgroundStartupModeView(BackgroundFormPtr)^.LoadMapFlag <> 0) or
    (PBackgroundStartupModeView(BackgroundFormPtr)^.ScenarioModeFlag <> 0) then
  begin
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).ShowProgressMessage(3);
    ResetMapLayers;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(100);
  end
  else
  begin
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).ShowProgressMessage(1);
    ResetMapLayers;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(5);
    GetMem(MapWorkspacePointers[TerrainPolygonMaskSlot], SizeOf(TLocalWordGrid));
    GetMem(MapWorkspacePointers[TerrainPolygonBackupSlot], SizeOf(TLocalWordGrid));
{$IFDEF PLUS}
    LanIslandTerrainSeed := RandSeed;
    case TerrainGeneratorMode of
      TerrainGeneratorClosedPath:
        begin
          LanIslandSeedMode := 1;
          LanIslandParams[0] := Workspace.SignedPrimaryPolygonCount^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[1] := Workspace.PrimaryPolygonJitter^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[2] := Workspace.SignedPrimaryPolygonRadius^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[3] := Workspace.SignedSecondaryPolygonCount^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[4] := Workspace.SecondaryPolygonJitter^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[5] := Workspace.SignedSecondaryPolygonRadius^[TerrainPresetRow, TerrainPresetColumn];
        end;
      TerrainGeneratorScattered:
        begin
          LanIslandSeedMode := 2;
          LanIslandParams[0] := Workspace.ScatterRadius^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[1] := Workspace.ScatterOdds^[TerrainPresetRow, TerrainPresetColumn];
        end;
      TerrainGeneratorCentral:
        begin
          LanIslandSeedMode := 3;
          LanIslandParams[0] := Workspace.CentralRadius^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[1] := Workspace.CentralOdds^[TerrainPresetRow, TerrainPresetColumn];
          LanIslandParams[2] := Workspace.OffsetCentralOdds^[TerrainPresetRow, TerrainPresetColumn];
        end;
    end;
{$ENDIF}
    case TerrainGeneratorMode of
      TerrainGeneratorClosedPath: GenerateClosedPathTerrain;
      TerrainGeneratorScattered: GenerateScatteredTerrain(20);
      TerrainGeneratorCentral: GenerateCentralTerrain;
    end;
    FreeMem(MapWorkspacePointers[TerrainPolygonMaskSlot], SizeOf(TLocalWordGrid));
    FreeMem(MapWorkspacePointers[TerrainPolygonBackupSlot], SizeOf(TLocalWordGrid));
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(26);
    SmoothTerrainHeights;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(32);
    UpdateAllTerrainSlopes;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(48);
{$IFDEF PLUS}
    LanIslandPalmSeed := RandSeed;
    LanIslandPalmChance := DATEN.InitialPalmTreeChance;
    LanIslandRivers := GeneratedRiverCount;
{$ENDIF}
    PopulateTerrainVariantsAndPalmTrees;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(51);
    GenerateRivers(GeneratedRiverCount);
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(70);
    RebuildLandRegions;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(74);
    ApplyInitialCoarseMapEffects;
    WASNUN.TWasNunForm(MapWorkspacePointers[TerrainProgressSlot]).UpdateProgressPercent(100);
  end;
end;

{ ADDRESS: ENGLISH 0x001753fe }
{ ADDRESS: ERWEITERT 0x001753fe }
{ ADDRESS: MAIN 0x001653fe }
function TryLevelTerrainEdge(Y, X: Integer; Direction, Actor: Byte): Byte;
var
  FirstPoint, SecondPoint: WORLDOBJ.TConstructionPoint;
  BaseHeight: Byte;
  Cost: LongInt;
  Outcome: Byte;
  InputPoint: WORLDOBJ.TConstructionPoint{$IFNDEF WIN32} absolute X{$ENDIF};
begin
  if (X > 0) and (X < LastMapTileIndex) and (Y > 0) and (Y < LastMapTileIndex) then
  begin
{$IFDEF WIN32}
    InputPoint.X := X;
    InputPoint.Y := Y;
{$ENDIF}
    FirstPoint := InputPoint;
    SecondPoint := InputPoint;
    case Direction of
      1:
        begin
          BaseHeight := TerrainHeightMap^[X - 1, Y];
          Dec(SecondPoint.Y);
        end;
      0:
        begin
          BaseHeight := TerrainHeightMap^[X, Y - 1];
          Dec(FirstPoint.X);
        end;
      2:
        begin
          BaseHeight := TerrainHeightMap^[X, Y];
          Dec(FirstPoint.X);
          Dec(FirstPoint.Y);
          Dec(SecondPoint.Y);
        end;
      3:
        begin
          BaseHeight := TerrainHeightMap^[X, Y];
          Dec(FirstPoint.X);
          Dec(SecondPoint.X);
          Dec(SecondPoint.Y);
        end;
    end;
    LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, BaseHeight, Actor, Cost);
    LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, BaseHeight, Actor, Cost);
    if GetMaxCellHeight(X, Y) = GetMinCellHeight(X, Y) then
      Outcome := 1
    else if GetMinCellHeight(X, Y) < BaseHeight then
    begin
      LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, BaseHeight - 1, Actor, Cost);
      LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, BaseHeight - 1, Actor, Cost);
      if (TerrainHeightMap^[FirstPoint.X, FirstPoint.Y] = BaseHeight - 1) and
        (TerrainHeightMap^[SecondPoint.X, SecondPoint.Y] = BaseHeight - 1) then
        Outcome := 1
      else
        Outcome := 0;
    end
    else
    begin
      LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, BaseHeight + 1, Actor, Cost);
      LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, BaseHeight + 1, Actor, Cost);
      if (TerrainHeightMap^[FirstPoint.X, FirstPoint.Y] = BaseHeight + 1) and
        (TerrainHeightMap^[SecondPoint.X, SecondPoint.Y] = BaseHeight + 1) then
        Outcome := 1
      else
        Outcome := 0;
    end;
  end
  else
    Outcome := 0;
  TryLevelTerrainEdge := Outcome;
end;

{$F-}
{$I-}
{ ADDRESS: ENGLISH 0x001756ce }
{ ADDRESS: ERWEITERT 0x001756ce }
{ ADDRESS: MAIN 0x001656ce }
procedure LoadMapDataGrids;
var
  MapFile: Text;
  { ADDRESS: ENGLISH 0x00175653 }
  { ADDRESS: ERWEITERT 0x00175653 }
  { ADDRESS: MAIN 0x00165653 }
  procedure ReadMapDataGrid(var Grid: TMapDataGrid);
  var
    Row, Column: Word;
  begin
    for Row := 0 to 4 do
    begin
      for Column := 0 to 4 do
        Read(MapFile, Grid[Row, Column]);
      ReadLn(MapFile);
    end;
    ReadLn(MapFile);
  end;
begin
  Assign(MapFile, GameDataDirectory + 'Maperste.dat');
  Reset(MapFile);
  ReadLn(MapFile);
  ReadMapDataGrid(Workspace.ScatterOdds^);
  ReadMapDataGrid(Workspace.ScatterRadius^);
  ReadMapDataGrid(Workspace.CentralRadius^);
  ReadMapDataGrid(Workspace.CentralOdds^);
  ReadMapDataGrid(Workspace.OffsetCentralOdds^);
  ReadMapDataGrid(Workspace.PrimaryPolygonCount^);
  ReadMapDataGrid(Workspace.SecondaryPolygonCount^);
  ReadMapDataGrid(Workspace.PrimaryPolygonRadius^);
  ReadMapDataGrid(Workspace.SecondaryPolygonRadius^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[SecondaryPolygonJitterSlot])^);
  Close(MapFile);
end;
{$I+}
{$F+}

{ ADDRESS: ENGLISH 0x00175788 }
{ ADDRESS: ERWEITERT 0x00175788 }
{ ADDRESS: MAIN 0x00165788 }
procedure InitializeMapDataGrids;
begin
  GetMem(MapWorkspacePointers[ScatterOddsSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[ScatterRadiusSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[CentralRadiusSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[CentralOddsSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[OffsetCentralOddsSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[PrimaryPolygonCountSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[SecondaryPolygonCountSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[PrimaryPolygonRadiusSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[SecondaryPolygonRadiusSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[PrimaryPolygonJitterSlot], SizeOf(TMapDataGrid));
  GetMem(MapWorkspacePointers[SecondaryPolygonJitterSlot], SizeOf(TMapDataGrid));
  LoadMapDataGrids;
end;

{ ADDRESS: ENGLISH 0x0017582a }
{ ADDRESS: ERWEITERT 0x0017582a }
{ ADDRESS: MAIN 0x0016582a }
procedure ReleaseMapDataGrids;
begin
  FreeMem(MapWorkspacePointers[ScatterOddsSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[ScatterRadiusSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[CentralRadiusSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[CentralOddsSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[OffsetCentralOddsSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[PrimaryPolygonCountSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[SecondaryPolygonCountSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[PrimaryPolygonRadiusSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[SecondaryPolygonRadiusSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[PrimaryPolygonJitterSlot], SizeOf(TMapDataGrid));
  FreeMem(MapWorkspacePointers[SecondaryPolygonJitterSlot], SizeOf(TMapDataGrid));
end;
end.
