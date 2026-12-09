unit MAP;
{ Pascal reconstruction of German code segment 22 (22740 bytes).
  Role: shared game globals, terrain raise/lower/level, island and river generation,
  the land-region flood fill and the Maperste.dat grids.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses Classes;

type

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
    Lower, Upper, PercentLower, PercentUpper: PAccountingBoundValues;
  end;
  TMapByteValues = array[0..$88B8] of Byte;
  PMapByteValues = ^TMapByteValues;
  TTileByteGrid = array[0..250, 0..250] of Byte;
  PTileByteGrid = ^TTileByteGrid;
  TTileWordGrid = array[0..125, 0..250] of Word;
  PTileWordGrid = ^TTileWordGrid;
  TObjectSlotView = packed record
    TileX, TileY, PixelOffsetX, PixelOffsetY, KindSpecificSelector, SpriteIndex: Word;
    ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
    UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible: Byte;
    Kind, LayerValue: Byte;
    Tail: array[0..14] of Byte;
  end;
  TObjectSlotViews = array[0..1600] of TObjectSlotView;
  PObjectSlotViews = ^TObjectSlotViews;
  TCoarseMapValues = array[0..125, 0..125] of Byte;
  PCoarseMapValues = ^TCoarseMapValues;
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
      0: (TileX, TileY, PixelOffsetX, PixelOffsetY, KindSpecificSelector, SpriteIndex: Word;
        ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
        { Set during actor setup and cleared during drawing; no direct reads are recovered. }
        UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
        KindSpecificState: Word;
        KindSpecificValue: LongInt;
        KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word);
      1: (Position: LongInt);
      2: (SpawnTargetPrefix: array[0..29] of Byte; SpawnTargetPosition: LongInt);
      3: (SpawnOriginPrefix: array[0..33] of Byte; SpawnOriginPosition: LongInt);
  end;
  TActorStates = array[0..1600] of TActorRuntimeStateView;
  PActorStates = ^TActorStates;
  TActorStatusTable = packed record
    AdvertisingLevels: array[1..8] of Byte;
    WeightedValueRatioAverages: array[1..8] of LongInt;
    ClassCapacityRatioScores, Ratings, UnresolvedActorValues: array[1..8] of Byte;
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
    case Boolean of
      False: (Values: array[0..12] of LongInt);
      True: (StartThreshold, FirstStartTick, LastStartTick, ElapsedTicks, CompletionTick: LongInt;
        Data: LongInt;
        StartMessage, EndMessage, UnresolvedMessage: TTimedEventWordPair;
        BuildingKind: Byte;
        Pad25: array[0..2] of Byte;
        Kind, Unknown2A: Word;
        case Boolean of
          False: (FirstNameIndex, Unknown2E: Word; Position: TTimedEventWordPair);
          True: (FirstNamePair, PackedPosition: LongInt));
  end;
const
  { Structure tile kinds: rows of DATA/HAUSDATA.DAT, named as in TEXTE/HAUSNAME.TXT. }
  CampingSiteTileKind = 0;
  PalmTreeTileKind = 12;
  KioskTileKind = 21;
  ConstructionSiteTileKind = 31;
  TouristTileKind = 36;
  FirstHarborTileKind = 88;
  LastHarborTileKind = 107;
  SurfRentalTileKind = 109;
  { Actor kinds: whale, shark, tennis and helicopter by their DATA/ANIMDAT1.DAT sprite rows, explosion, demolition and
    construction-site actors by the effects they play. }
  WhaleActorKind = 2;
  SharkActorKind = 3;
  TennisActorKind = 4;
  ExplosionActorKind = 25;
  DemolitionActorKind = 37;
  ConstructionSiteActorKind = 38;
  HelicopterActorKind = 46;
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
  NewsEasterStatuesAuctioned = 2;
  NewsKillerSharksSighted = 4;
  NewsOilSpill = 5;
  NewsEarthquake = 6;
  NewsStonehengeHandedOver = 11;
  NewsEiffelTowerDismantling = 14;
  NewsStatueOfLibertySold = 17;
  NewsLeaningTowerSold = 20;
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
  NewsSphinxSold = 52;
  NewsPyramidSold = 55;
  NewsBrandenburgGateSold = 58;
  NewsBigBenSold = 61;
  NewsStinkBombsSolved = 62;
  NewsSaboteurArrested = 63;
  NewsRunwaySoapRemoved = 64;
  NewsRoadSabotageThwarted = 65;
  NewsPlaneCrash = 66;
  NewsMissHolidaySponsored = 86;
  NewsSurfChampionshipRunning = 87;
  NewsTennisEventCrowds = 88;
  NewsMissHolidayContestRunning = 89;
  { Terrain base kinds, by the INFOBOXU description each range selects: sand, grassland, water (ocean or shore),
    grass-sand transition, roads (on sand, grass, grass-sand), river bridges, river and bridge spans. }
  SandTerrainKind = 0;
  GrassTerrainKind = 1;
  WaterTerrainKind = 2;
  GrassSandTerrainKind = 4;
  FirstRoadTerrainKind = 10;
  FirstGrassRoadTerrainKind = 25;
  LastGrassRoadTerrainKind = 39;
  FirstRiverBridgeTerrainKind = 55;
  LastRiverBridgeTerrainKind = 58;
  LastRiverTerrainKind = 94;
  FirstBridgeSpanTerrainKind = 95;
  LastBridgeSpanTerrainKind = 100;
  { Status message indices: line numbers of TEXTE/FEHLER.TXT, loaded by MONITOR.LoadErrorMessages. }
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
  StatusSpectatorsProtest = 29;
  StatusInTheWay = 30;
  StatusBridgeNotPossible = 31;
  TimedEventCount = 41;
  BuildingAuctionEventIndex = 9;
  ActorLiquidationEventIndex = 10;
type
  TTimedEventRows = array[0..TimedEventCount - 1] of TTimedEventRow;
  PTimedEventRows = ^TTimedEventRows;
  PLongIntValue = ^LongInt;
  TMapDataGrid = array[0..4, 0..4] of Word;
  PMapDataGrid = ^TMapDataGrid;
  PByteValue = ^Byte;
  TViewportColumnOffsets = array[0..3, 0..1, 0..19] of Integer;
  TViewportRowOffsets = array[0..3, 0..1, 0..26] of Integer;
  TViewportSteps = array[0..3, 0..1] of Integer;
  TBuildingNameRows = array[0..126] of string[255];
  PBuildingNameRows = ^TBuildingNameRows;
  TBuildingCategoryNameRows = array[0..7] of string[255];
  PBuildingCategoryNameRows = ^TBuildingCategoryNameRows;
  TBuildingPositionWords = array[0..672, 0..11] of Word;
  PBuildingPositionWords = ^TBuildingPositionWords;
  TGroupPositionTable = array[0..140, 0..5] of Word;
  PGroupPositionTable = ^TGroupPositionTable;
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
  TLocalByteMask = record
    Cells: array[-20..20, -20..20] of Byte;
  end;
  PLocalByteMask = ^TLocalByteMask;
  PWordValue = ^Word;
  TByteTilePoint = packed record
    CellX: Byte;
    CellY: Byte;
  end;
  TBackgroundStartupModeView = packed record
    Pad: array[0..399] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Byte;
  end;
  PBackgroundStartupModeView = ^TBackgroundStartupModeView;
  TCompassOpaqueItem = packed record
    Pad: array[0..279] of Byte;
  end;
  TCompassButtonArrayView = packed record
    Pad17C: array[0..379] of Byte;
    Image: Pointer;
    Pad180: array[0..35] of Byte;
    Items: array[0..3] of TCompassOpaqueItem;
  end;
  PCompassButtonArrayView = ^TCompassButtonArrayView;
  TActorSortEntry = packed record
    ActorIndex: Word;
    Pad: Word;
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
  TAdvertisingCaptions = array[0..7] of String[20];
  TRenovationCaptions = array[0..5] of String[20];
  TWindowUiStateView = packed record
    EnabledStates: array[0..16] of Byte;
    UnresolvedAfterEnabledStates: Byte;
    References: array[0..16] of Pointer;
    AdvertisingCaptionsPtr, RenovationCaptionsPtr: Pointer;
    InfoBoxLatched, UnresolvedTail: Byte;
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
type
  TPointerInputState = packed record
    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;
    ShiftBits, UnresolvedByte: Byte;
    DragStartTerrainKind, DragStartSlopeKind: Byte;
  end;
  TAIConstructionView = packed record
    Prefix: array[0..33] of Byte;
    CandidatePoints, SearchSeedPoints: Pointer;
    RouteStartPoints, RouteStartDirections: Pointer;
    UnresolvedActorWordTables: array[0..3] of Pointer;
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
  TAICategoryCostTable = array[2..8, 0..12] of LongInt;
  PAICategoryCostTable = ^TAICategoryCostTable;
  TEconomyModelStateView = packed record
    Statistics: TEconomyStatisticsView;
    RoadConnectionDivisor, UnresolvedBeforeConversions: Byte;
    RoadConnectionConversions: array[-1..4] of Byte;
    DecayProbabilities: array[0..2] of Byte;
    UnresolvedBeforeCategoryCosts: Byte;
    CategoryCosts: PAICategoryCostTable;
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
  PointerInputStateSize = 1 div Ord(SizeOf(TPointerInputState) = 12);
  AIConstructionViewSize = 1 div Ord(SizeOf(TAIConstructionView) = 70);
  AIQueueViewSize = 1 div Ord(SizeOf(TAIQueueView) = 12);
  InfoBoxTablePointersSize = 1 div Ord(SizeOf(TInfoBoxTablePointers) = 20);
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
    MaskX, MaskY, Width, SourceX, SourceY, Top, Left, BaseY, Height, DrawHeight: Integer;
    Sheet, Pattern, OffsetX, Elevation: Integer;
    UnresolvedBeforeKind: array[0..3] of Byte;
    Kind: Byte;
    UnresolvedAfterKind: Byte;
    ClipHeight, ClipWidth, ClipMaskX, ClipMaskY, ClipSourceX, ClipSourceY: Integer;
    UnresolvedBeforeClipPosition: array[0..1] of Byte;
    ClipX, ClipY: Integer;
  end;
  TSpriteBackgroundScratchView = packed record
    Prefix: array[0..39] of Byte;
    ClipHeight, ClipWidth, ClipMaskX, ClipMaskY: Word;
    SkippedBeforeScreen: array[0..5] of Byte;
    ScreenX, ScreenY: Integer;
    UnresolvedTail: array[0..1] of Byte;
  end;
  TBitmapCanvasHandles = packed record
    case Byte of
      0: (PalmCanvas, HouseCanvas, Building6Canvas, GroundAnimation2Canvas: Word;
          Building5Canvas, AutoCanvas, UnresolvedBeforeGroundCanvas, GroundCanvas: Word;
          UnresolvedBeforeBuilding9Canvas, Building9Canvas, UnresolvedAfterBuilding9Canvas: Word;
          GroundAnimationCanvas: Word;
          UnresolvedBeforeFlightCanvas: array[0..2] of Word;
          FlightCanvas, UnresolvedBeforeMainCanvas, MainCanvas: Word);
      1: (Values: array[0..17] of Word);
  end;
  TEndMenuResourceState = packed record
    BackgroundBitmapPtr, PressedButtonsBitmapPtr: Pointer;
    PressedControlId, UnresolvedTail: Byte;
  end;
  TSavedWindowPosition = packed record
    Left, Top: Integer;
  end;
  TAuctionDecisionView = packed record
    UnresolvedTimedEventWord: Word;
    SavedMainWindowPosition: TSavedWindowPosition;
    FormPtr: Pointer;
    SkippedBeforeBidLimits: array[0..5] of Byte;
    BidLimits: array[1..8] of LongInt;
    SelectorBits: Word;
    SkippedBeforeSabotageItem: array[0..73] of Byte;
    SelectedSabotageItem: ShortInt;
    SkippedTailByte: Byte;
  end;
  TWaveOutputStateView = packed record
    UnresolvedPrefix: array[0..3] of Byte;
    SavedOutputVolume: LongInt;
  end;
  TPlayerSetupSnapshotView = packed record
    PlayerColorOrder: array[0..7] of Byte;
    PlayerDisplayName: string[255];
  end;
  TGraphicResourceStateView = packed record
    LowQualitySound, UnresolvedAfterSoundQuality: Byte;
    GraphicPositionsPtr: PGraphicPositionTable;
    GroupPositionsPtr: PGroupPositionTable;
  end;
  TTerrainPositionPointers = packed record
    RoadPositionsPtr: PRoadPositionTable;
    RiverPositionsPtr: PRiverPositionTable;
  end;
  TActorLedgerAndWaveView = packed record
    Balances, LoanBalances, LoanCharges, ClassZeroCounts: array[1..8] of LongInt;
    PrimaryWaveDivisor, SecondaryWaveDivisor: Integer;
  end;
  TIsometricGridPoint = packed record
    X, Y: Integer;
  end;
  TIsometricCoordinateGrid = array[0..10, 0..60] of TIsometricGridPoint;
  TSharedTextPointerView = packed record
    CommonCaptionsPtr, CurrencyTextPtr: Pointer;
    SabotageHeadingPtr, SabotageCancelPtr, SabotageApplyPtr: Pointer;
  end;
  TSharedBitmapSlots = packed record
    BackgroundCanvasDC: Word;
    PalmAtlasBitmap, AircraftAtlasBitmap, GroundAtlasBitmap: Pointer;
    BuildingAtlas1Bitmap, BuildingAtlas6Bitmap, BuildingAtlas5Bitmap, BuildingAtlas9Bitmap: Pointer;
    SceneBackgroundBitmap, ButtonBitmap, DisabledButtonBitmap: Pointer;
    InfoStripBackgroundBitmap, StatusStripBackgroundBitmap: Pointer;
    ThumbBitmap, VerticalTrackBitmap, HorizontalTrackBitmap: Pointer;
    UpPressedBitmap, DownPressedBitmap: Pointer;
  end;
  TAdditionalBitmapSlots = packed record
    UnresolvedPrefix: array[0..3] of Byte;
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
    MapListCached, UnresolvedTailByte: Byte;
  end;
  TToolPreviewStorageView = packed record
    ActorCount, TileX, TileY: Word;
    AnimationFrame, UnresolvedTailByte: Byte;
  end;
  TOptionsFormSlotView = packed record
    Prefix: array[0..7] of Byte;
    FormPtr: Pointer;
  end;
const
  AuctionDecisionViewSizeCheck = 1 div Ord(SizeOf(TAuctionDecisionView) = 126);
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
  GroupPositionTableSizeCheck = 1 div Ord(SizeOf(TGroupPositionTable) = 1692);
  GraphicPositionTableSizeCheck = 1 div Ord(SizeOf(TGraphicPositionTable) = 1596);
  RoadPositionTableSizeCheck = 1 div Ord(SizeOf(TRoadPositionTable) = 540);
  RiverPositionTableSizeCheck = 1 div Ord(SizeOf(TRiverPositionTable) = 480);
  ActorSortEntriesSizeCheck = 1 div Ord(SizeOf(TActorSortEntries) = $258C);
  GroundNumberWordsSizeCheck = 1 div Ord(SizeOf(TGroundNumberWords) = 380);
  GroundFrameEntriesSizeCheck = 1 div Ord(SizeOf(TGroundFrameEntries) = SizeOf(TGroundNumberWords));
  IsometricCoordinateGridSizeCheck = 1 div Ord(SizeOf(TIsometricCoordinateGrid) = 2684);
  FileMenuStorageSizeCheck = 1 div Ord(SizeOf(TFileMenuStorageView) = 18);
  SharedBitmapStorageSizeCheck = 1 div Ord(SizeOf(TSharedBitmapSlots) = 70);
  SpriteRenderStateSizeCheck = 1 div Ord(SizeOf(TSpriteRenderStateView) = 58);
  WindowUiStateSizeCheck = 1 div Ord(SizeOf(TWindowUiStateView) = 96);
  BitmapCanvasHandlesSizeCheck = 1 div Ord(SizeOf(TBitmapCanvasHandles) = 36);
  EndMenuResourceStateSizeCheck = 1 div Ord(SizeOf(TEndMenuResourceState) = 10);
  ConstructionCostsSizeCheck = 1 div Ord(SizeOf(TConstructionCosts) = 8);
  EconomyModelStateSizeCheck = 1 div Ord(SizeOf(TEconomyModelStateView) = 32);
  SpriteBackgroundScratchSizeCheck = 1 div Ord(SizeOf(TSpriteBackgroundScratchView) = 60);
  AdditionalBitmapStorageSizeCheck = 1 div Ord(SizeOf(TAdditionalBitmapSlots) = 16);
  UnassignedSpawnOrigin = $FFFF;

var
{$IFDEF ENGLISH}
  ModuleHandleWord: Word;
{$ENDIF}
  ProgramAndAccountingStorage: array[0..107] of Byte;
  { The remaining 15 saved values overlap AccountingSaveTailAndBoundStorage. }
  AccountingSaveBlockHead: array[0..80] of LongInt;
  AccountingSaveTailAndBoundStorage: TAccountingBoundStorageView;
  RegionAccountingCursor: Pointer;
  FirstChildReferenceCursor: Pointer;
  RegionScoreLinkCursor: Pointer;
  FirstChildAccountingCursor: Pointer;
  SecondChildAccountingCursor: Pointer;
  PlacementValueCursor: Pointer;
  AccountingTotal: LongInt;
  Pad0DFC: array[0..3] of Byte;
  AccountingRemainder: LongInt;
  Pad0E04: array[0..3] of Byte;
  AccountingValueBandIndex: Byte;
  Pad0E09: Byte;
  AccountingLoopIndex: Integer;
  AccountingFootprintX: Integer;
  AccountingFootprintY: Integer;
  AccountingCategoryIndex: ShortInt;
  CategoryBandRemainders: array[0..2, 0..9] of LongInt;
  CategoryRemainders: array[3..9] of LongInt;
  AccountingTileRating: Integer;
  AccountingRatingBandChanged: Boolean;
  AccountingRatingBandReserved: Byte;
  FirstWeightedScore: LongInt;
  SecondWeightedScore: LongInt;
  InstallationDirectoryStorage: array[0..145] of Byte;
  InstallationDirectory: string[144] absolute InstallationDirectoryStorage;
  GameDataPathHead: array[0..0] of Char;
  GameDataPathTail: array[0..143] of Byte;
  GameDataPathSpan: array[0..145] of Byte absolute GameDataPathHead;
  GameDataDirectory: string[144] absolute GameDataPathHead;
  TextFilesDirectory: array[0..22] of Char;
  Pad4E8B: Byte;
  MusicDirectoryStorage: array[0..267] of Byte;
  MusicDirectoryView: TMusicDirectoryView absolute MusicDirectoryStorage;
  BitmapPathHead: array[0..3] of Char;
  BitmapPathTail: array[0..243] of Byte;
  GraphicsPathSpan: array[0..247] of Byte absolute BitmapPathHead;
  BitmapDirectory: string[144] absolute BitmapPathHead;
  MovieDirectoryView: TMovieDirectoryView absolute BitmapPathHead;
  MapScenarioSoundPathStorage: array[0..481] of Byte;
  MapScenarioSoundPaths: TMapScenarioSoundPaths absolute MapScenarioSoundPathStorage;
{$IFDEF ENGLISH}
  UpgradeDirectoryPath: string[144];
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
  UnresolvedByteAfterSabotageFlag: Byte;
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
  Pad552E: array[0..1] of Byte;
  ViewportOriginX: Word;
  ViewportOriginXSigned: Integer absolute ViewportOriginX;
  ViewportOriginY: Word;
  ViewportOriginYSigned: Integer absolute ViewportOriginY;
  PackedViewportOrigin: LongInt absolute ViewportOriginX;
  ViewportParityBias: Word;
  IsometricGridHead: array[0..609] of Byte;
  IsometricGridTail: array[0..2073] of Byte;
  IsometricGrid: TIsometricCoordinateGrid absolute IsometricGridHead;
  UnknownMapSaveWord5FB2: Word;
  UnknownMapSaveWord5FB4: Word;
  UnknownMapSaveWord5FB6: Word;
  UnknownMapSaveWord5FB8: Word;
  UnknownMapSaveWord5FBA: Word;
  UnknownMapSaveWord5FBC: Word;
  MainMenuItemWord: Word;
  MainMenuItemIndex: Byte absolute MainMenuItemWord;
  PalmAtlasDC: Word;
  HouseAtlasDC: Word;
  Pad5FC4: array[0..9] of Byte;
  GroundAtlasDC: Word;
  Pad5FD0: array[0..17] of Byte;
  MainMapCanvasHandle: Word;
  BitmapCanvases: TBitmapCanvasHandles absolute PalmAtlasDC;
  SharedBitmapStorage: array[0..69] of Byte;
  SharedBitmapSlots: TSharedBitmapSlots absolute SharedBitmapStorage;
  LeftScrollPressedBitmap: Pointer;
  RightScrollPressedBitmap: Pointer;
  AdditionalBitmapStorage: array[0..15] of Byte;
  AdditionalBitmapSlots: TAdditionalBitmapSlots absolute AdditionalBitmapStorage;
  WindowDragCursor: Pointer;
  WindowDragOffset: Pointer;
  ModeButtonCanvasStorage: array[0..1] of Byte;
  ModeButtonCanvasHandle: Word absolute ModeButtonCanvasStorage;
  SavedMapPointBits: Pointer;
  UnknownMapSaveCell6050: Pointer;
  HoldMouseHistory: Byte;
  UnresolvedByteAfterMouseHistory: Byte;
  ActiveMapToolMode: Word;
  SelectedConstructionKindStorage: array[0..1] of Byte;
  SelectedConstructionKindWord: Word absolute SelectedConstructionKindStorage;
  SelectedConstructionKindByte: Byte absolute SelectedConstructionKindStorage;
  HoveredTileX: Word;
  HoveredTileY: Word;
  HoveredTilePosition: LongInt absolute HoveredTileX;
  UnknownMapSaveWord605E: Word;
  Pad6060: array[0..1] of Byte;
  ProjectedPixelX: Word;
  ProjectedPixelY: Word;
  UnknownMapSaveWord6066: Word;
  UnknownMapSaveWord6068: Word;
  UnknownMapSaveWord606A: Word;
  UnknownMapSaveWord606C: Word;
  UnknownMapSaveWord606E: Word;
  UnknownMapSaveWord6070: Word;
  UnknownMapSaveWord6072: Word;
  UnknownMapSaveWord6074: Word;
  SpriteDescriptorIndex: Word;
  Pad6078: array[0..1] of Byte;
  UnknownMapSaveWord607A: Word;
  UnknownMapSaveWord607C: Word;
  UnknownMapSaveWord607E: Word;
  ProjectedCornerHeight: Byte;
  ProjectedTileVariant: Byte;
  Pad6082: array[0..1] of Byte;
  ElevationPixelOffset: Word;
  RenderedTileImageHeightStorage: Word;
  RenderedObjectSheet: Word;
  RenderedTilePaintedStorage: Word;
  Pad608C: array[0..1] of Byte;
  UnknownMapSaveWord608E: Word;
  UnknownMapSaveSpan6090: array[0..670] of Byte;
  UnresolvedByteAfterMapSaveSpan: Byte;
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
  LocaleModeStorage: array[0..0] of Byte;
  LocaleMode: Byte absolute LocaleModeStorage;
  CoarseMapEffectExtent: Byte;
  StructureOverviewPadding: Word;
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
  AuctionStateStorage: array[0..125] of Byte;
  AuctionDecisions: TAuctionDecisionView absolute AuctionStateStorage;
  SabotageActionsPtr: Pointer;
  SabotageWindowStorage: array[0..21] of Byte;
  GameCalendar: Pointer;
  FontGlyphColumns: Pointer;
  FontGlyphAdvances: Pointer;
  FontBitmap: Pointer;
  FontCanvasHandle: Word;
  InfoBoxTablesStorage: array[0..19] of Byte;
  InfoBoxTables: TInfoBoxTablePointers absolute InfoBoxTablesStorage;
  InfoBoxFormPtr: Pointer;
  FileMenuStorage: array[0..17] of Byte;
  FileMenuState: TFileMenuStorageView absolute FileMenuStorage;
  EndFormPtr: Pointer;
  EndMenuResourceStorage: array[0..9] of Byte;
  EndMenuResources: TEndMenuResourceState absolute EndMenuResourceStorage;
  CompassFormPtr: PCompassButtonArrayView;
  DummyFormPtr: Pointer;
  MonitorFormPtr: Pointer;
  NewsVideoPlaying: Byte;
  NewsSpeechOpen: Byte;
  NewsCenterOnEvent: Byte;
  Pad662F: Byte;
  NewsMediaNamesPtr: Pointer;
  NewsTitleTextPtr: Pointer;
  SelectedNewsIndex: Word;
  NewsQueuePtr: Pointer;
  NewsTemplateTablePtrs: array[0..2] of Pointer;
  NewsWindowLeft: Word;
  NewsWindowTop: Word;
  NewsPressedRegionStorage: array[0..1] of Byte;
  NewsWindowBackgroundBitmap: Pointer;
  NewsEntryPhotoPtrStorage: array[0..3] of Byte;
  NewsTitleBackgroundBitmap: Pointer;
  NewsCanvasHandleBytes: array[0..5] of Byte;
  NewsMonitorCloseRequested: Byte;
  NewsMonitorInputReady: Byte;
  LatestNewsSlotIndex: Word;
  NewsButtonStripBitmap: Pointer;
  NewsButtonStripCanvasHandleStorage: array[0..1] of Byte;
  NewsAnimationBitmap: Pointer;
  NewsPlaybackStateBytes: array[0..5] of Byte;
  NewsPlaybackStartTick: LongInt;
  NewsSpeechStartStateBytes: array[0..1] of Byte;
  NewsQueueEmptyFlag: Byte;
  NewsAutoPlaybackActive: Byte;
  SlopeRotationTablePtr: Pointer;
  RotatedUpperGroundTilesPtr: Pointer;
  RotatedLowerGroundTilesPtr: Pointer;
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
  RenderDamageRectsPtr: Pointer;
  RenderOwnerMarkRectsPtr: Pointer;
  StartFormPtr: Pointer;
  StartNormalModeCaption: string;
  StartScenarioModeCaption: string;
{$IFDEF ENGLISH}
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
{$IFDEF ENGLISH}
  LegacyHighScoreTablePtr: Pointer;
{$ENDIF}
  SelectedHighScoreCategory: Byte;
  HighScoreCaptionsPtr: Pointer;
{$IFDEF ENGLISH}
  AdditionalHighScoreCaptionsPtr: Pointer;
{$ENDIF}
  EndingFormPtr: Pointer;
  MusicTrackEnabledFlags: array[0..6] of Byte;
  SelectedMusicTrack: Integer;
  SavedMusicPosition: LongInt;
  ScaledMidiVolume: LongInt;
  { Compatibility view spanning caption, ending-form and music storage. }
{$IFDEF ENGLISH}
  EndingMusicStateView: array[0..25] of Byte absolute AdditionalHighScoreCaptionsPtr;
{$ELSE}
  EndingMusicStateView: array[0..25] of Byte absolute HighScoreCaptionsPtr;
{$ENDIF}
  FinanceMenuFormPtr: PByteValue;
  PlacementHeadOffset: Word;
  PlacementHeadSelector: Word;
  RegionHeadOffset: Word;
  RegionHeadSelector: Word;
  FirstRegionChildHeadOffset: Word;
  FirstRegionChildHeadSelector: Word;
  SecondRegionChildHeadOffset: Word;
  SecondRegionChildHeadSelector: Word;
  PlacementNodeCount: Word;
  FirstRegionChildCount: Word;
  SecondRegionChildCount: Word;
  GlobalStatisticsSlotStorage: array[0..5] of Byte;
  ActorStatusPtr: PActorStatusTable;
  ActorLoanRequestFlags: array[0..7] of Byte;
  ActorLedgerAndWaveStorage: array[0..131] of Byte;
  ActorLedgerAndWave: TActorLedgerAndWaveView absolute ActorLedgerAndWaveStorage;
  MenuWindowOffset: Word;
  MenuWindowSelector: array[0..1] of Byte;
  MenuMode: Word;
  MenuTextTablePointer: array[0..3] of Byte;
  MenuSelectedIndex: Word;
  MenuEntriesOffset: Word;
  Pad182E: array[0..1] of Byte;
  MenuLastEntryIndex: Word;
  CompactActorFrameTablePtr: Pointer;
  ActorRouteMask: Word;
  InitialEffectTileTravelCount: Word;
  ToolPreviewStorage: array[0..7] of Byte;
  ToolPreviewState: TToolPreviewStorageView absolute ToolPreviewStorage;
  Slots: PObjectSlotViews;
  ActorFrameTable: PByteAnimationFrameTable;
  TransitionRowsStorage: array[0..3] of Byte;
  TerrainTransitionsPtr: PTerrainTransitions absolute TransitionRowsStorage;
  ActorCoordinateFrameTablePtr: Pointer;
  ActorSpriteHalfWidth: Word;
  SpriteHalfHeightStorage: array[0..1] of Byte;
  SpriteHalfHeight: Integer absolute SpriteHalfHeightStorage;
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
  SpawnOriginLowWord: Word;
  SpawnOriginHighWord: Word;
  SpawnOriginPosition: LongInt absolute SpawnOriginLowWord;
  PointerInputStorage: array[0..11] of Byte;
  PointerInput: TPointerInputState absolute PointerInputStorage;
  EventCompensationAmount: LongInt;
  EventCompensationEnabled: Byte;
  UnresolvedByteAfterCompensationFlag: Byte;
  OilSpillCenterX: Word;
  OilSpillCenterY: Word;
  SabotageEventSlotsOffset: Word;
  SabotageEventSlotsSelector: Word;
  BuildingEventSlotsOffset: Word;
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
  SwapP22B: TMapTilePoint;
  TileAnchorB: array[0..259] of Byte;
  ContextHintFormSlot: TContextHintFormSlot absolute TileAnchorB;
  CurrencyDisplayState: TCurrencyDisplayState absolute TileAnchorB;
  StatusMessagesPtr: Pointer;
  SharedTextPointerStorage: array[0..19] of Byte;
  SharedTextPointers: TSharedTextPointerView absolute SharedTextPointerStorage;
  BuildingCategoryNamesPtr: PBuildingCategoryNameRows;
  BuildingShortNamesPtr: PBuildingNameRows;
  BuildingLongNamesPtr: PBuildingNameRows;
  BuildingPricesPtr: Pointer;
  BuildingAttributesPtr: Pointer;
  { ADDRESS: MAIN 0x00227376 }
  UnresolvedBuffer: Pointer;
  { ADDRESS: MAIN 0x0022737A }
  ContextHints: Pointer;

implementation

{$IFDEF ENGLISH}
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

{$F-}
{ ADDRESS: MAIN 0x00160130 }
function RaiseHeightWithinBounds(VertexX, VertexY: Integer): Word;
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
  if (TerrainHeightMap^[VertexX, VertexY] < 20) and (TerrainHeightMap^[VertexX, VertexY] <= 250 - VertexX - 2) and
     (TerrainHeightMap^[VertexX, VertexY] <= VertexY - 2) and (TerrainHeightMap^[VertexX, VertexY] <= VertexX - 2) and
     (TerrainHeightMap^[VertexX, VertexY] <= 250 - VertexY - 2) then
  begin
    RaiseHeightRecursive(VertexX, VertexY);
    RaiseHeightWithinBounds := 0;
  end
  else
    RaiseHeightWithinBounds := 1;
end;
{$F+}

{ ADDRESS: MAIN 0x0016069f }
function RaiseTerrainVertexWithCost(X, Y: Integer; ActorIndex: Byte; var EditCost: LongInt): Word;
var
  EditResult: Word;
  PosY: Word;
  PosX: Word;
  PackedPosition: LongInt absolute PosX;
  PackedBlockedTile: LongInt absolute BlockedTileX;
  RaisedCells: PWordValue;
  DirtyMinX: Byte;
  DirtyMaxX: Byte;
  DirtyMinY: Byte;
  DirtyMaxY: Byte;
  ScanX: Integer;
  ScanY: Integer;
{$F-}
{ ADDRESS: MAIN 0x001601f0 }
  function IsRaisedTerrainCellQueued(CellX, CellY: Byte): Byte;
  var
    QueueIndex: Word;
    Stopped: Byte;
  begin
    QueueIndex := 1;
    Stopped := 0;
    while (QueueIndex <= RaisedCells^) and (Stopped = 0) do
    begin
      if (PRaisedCellQueue(RaisedCells)^.Entries[QueueIndex].CellX = CellX) and
         (PRaisedCellQueue(RaisedCells)^.Entries[QueueIndex].CellY = CellY) then
      begin
        IsRaisedTerrainCellQueued := 1;
        Stopped := 1;
      end
      else
        Inc(QueueIndex);
    end;
    IsRaisedTerrainCellQueued := Stopped;
  end;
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
{ ADDRESS: MAIN 0x001603fa }
  procedure PropagateTerrainRaise(OffsetX, OffsetY: Integer);
{ ADDRESS: MAIN 0x00160291 }
  function ValidateRaiseTerrainCell(OffsetX, OffsetY: Integer): Word;
  var
    CellStatus: Word;
  begin
    CellStatus := 0;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] <> 255 then
    begin
      if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
      begin
        PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] := 255;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
        CellStatus := StatusBuildingInWay;
    end;
    if CellStatus = 0 then
      if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRoadTerrainKind then
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] < FirstRiverBridgeTerrainKind then
          CellStatus := StatusRoadInWay;
    if CellStatus = 0 then
      if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRiverBridgeTerrainKind then
        CellStatus := StatusRiverInWay;
    if CellStatus = 0 then
      if PrimaryActorTileStateMap^[OffsetX + X, OffsetY + Y] <> 255 then
        CellStatus := 28;
    if CellStatus <> 0 then
    begin
      PosX := OffsetX + X;
      PosY := OffsetY + Y;
    end;
    ValidateRaiseTerrainCell := CellStatus;
  end;
  begin
    if EditResult = 0 then
      EditResult := ValidateRaiseTerrainCell(OffsetX, OffsetY);
    if EditResult = 0 then
      EditResult := ValidateRaiseTerrainCell(OffsetX + 1, OffsetY);
    if EditResult = 0 then
      EditResult := ValidateRaiseTerrainCell(OffsetX, OffsetY + 1);
    if EditResult = 0 then
      EditResult := ValidateRaiseTerrainCell(OffsetX + 1, OffsetY + 1);
    if EditResult = 0 then
    begin
      Inc(PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, X + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, Y + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, X + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, Y + OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 1 then
      begin
        EditCost := EditCost + TerrainRaiseToOneCost;
        EnqueueRaisedTerrainCell(OffsetX + X, OffsetY + Y);
      end
      else
        EditCost := EditCost + TerrainRaiseAboveOneCost;
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX + 1, OffsetY] = 2 then
        PropagateTerrainRaise(OffsetX + 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY + 1] = 2 then
        PropagateTerrainRaise(OffsetX, OffsetY + 1);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX - 1, OffsetY] = 2 then
        PropagateTerrainRaise(OffsetX - 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY - 1] = 2 then
        PropagateTerrainRaise(OffsetX, OffsetY - 1);
    end;
  end;
{$F+}
begin
  GetMem(RaisedCells, SizeOf(TRaisedCellQueue));
  RaisedCells^ := 0;
  PosX := X;
  PosY := Y;
  EditResult := 0;
  EditCost := 0;
  if IsValidMapPoint(X, Y) then
  begin
    if TerrainHeightMap^[X, Y] >= 20 then EditResult := StatusMaximumHeight
    else if TerrainHeightMap^[X, Y] > Pred(Pred(250 - X)) then EditResult := StatusNearSouthEastEdge
    else if TerrainHeightMap^[X, Y] > Pred(Pred(Y)) then EditResult := StatusNearNorthEastEdge
    else if TerrainHeightMap^[X, Y] > Pred(Pred(X)) then EditResult := StatusNearNorthWestEdge
    else if TerrainHeightMap^[X, Y] > Pred(Pred(250 - Y)) then EditResult := StatusNearSouthWestEdge
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
      for ScanX := -20 to 20 do
        for ScanY := -20 to 20 do
          if (X + ScanX >= 0) and (X + ScanX <= 250) and (Y + ScanY >= 0)
             and (Y + ScanY <= 250) then
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[X + ScanX, Y + ScanY];
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[X + ScanX, Y + ScanY];
          end
          else
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] := 0;
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] := 255;
          end;
      DirtyMinX := X;
      DirtyMaxX := X;
      DirtyMinY := Y;
      DirtyMaxY := Y;
      PropagateTerrainRaise(0, 0);
      if ActorIndex = 1 then
        if WORLDOBJ.GetActorBalance(ActorIndex) < EditCost then
          EditResult := StatusPlayerCannotAfford;
      if EditResult = 0 then
      begin
        for ScanX := Integer(MaxInt32(0, X - 20)) to Integer(MinInt32(250, X + 20)) do
          for ScanY := Integer(MaxInt32(0, Y - 20)) to Integer(MinInt32(250, Y + 20)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX - X, ScanY - Y];
            StructureTileKindMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX - X, ScanY - Y];
            if TerrainHeightMap^[ScanX, ScanY] = 1 then
              if IsRaisedTerrainCellQueued(Byte(ScanX), Byte(ScanY)) <> 0 then
                WORLDOBJ.UpdateCellRegionMembership(Byte(ScanX), Byte(ScanY));
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
        RedrawMapBetweenPoints(DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1);
        RefreshOverviewMapArea(DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1,
          @UEMAP2.POverviewWindowView(OverviewMapFormPtr)^);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
    end;
  end
  else
    EditResult := StatusWaterTooDeep;
  if EditResult <> 0 then
  begin
    SpawnActorAtPosition(PackedPosition, 42);
    PackedBlockedTile := PackedPosition;
  end;
  RaiseTerrainVertexWithCost := EditResult;
  FreeMem(RaisedCells, SizeOf(TRaisedCellQueue));
end;

{$F-}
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
{ ADDRESS: MAIN 0x00160ba3 }
  procedure PropagateFreeTerrainRaise(OffsetX, OffsetY: Integer);
{ ADDRESS: MAIN 0x00160b04 }
  function ValidateFreeRaiseTerrainCell(OffsetX, OffsetY: Integer): Word;
  var
    CellStatus: Word;
  begin
    CellStatus := 0;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
      PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] := 255;
    if CellStatus = 0 then
      if (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] >= FirstRiverBridgeTerrainKind) and
         (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] <= LastRiverTerrainKind) then
        CellStatus := StatusRiverInWay;
    ValidateFreeRaiseTerrainCell := CellStatus;
  end;
  begin
    if EditResult = 0 then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX, OffsetY);
    if EditResult = 0 then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX + 1, OffsetY);
    if EditResult = 0 then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX, OffsetY + 1);
    if EditResult = 0 then
      EditResult := ValidateFreeRaiseTerrainCell(OffsetX + 1, OffsetY + 1);
    if EditResult = 0 then
    begin
      Inc(PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, VertexX + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, VertexY + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, VertexX + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, VertexY + OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 1 then
        EnqueueFreeRaisedTerrainCell(OffsetX + VertexX, OffsetY + VertexY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX + 1, OffsetY] = 2 then
        PropagateFreeTerrainRaise(OffsetX + 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY + 1] = 2 then
        PropagateFreeTerrainRaise(OffsetX, OffsetY + 1);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX - 1, OffsetY] = 2 then
        PropagateFreeTerrainRaise(OffsetX - 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY - 1] = 2 then
        PropagateFreeTerrainRaise(OffsetX, OffsetY - 1);
    end;
  end;
begin
  GetMem(RaisedCells, SizeOf(TRaisedCellQueue));
  RaisedCells^ := 0;
  EditResult := 0;
  if GFX.IsValidMapPoint(VertexX, VertexY) then
  begin
    if TerrainHeightMap^[VertexX, VertexY] >= 20 then EditResult := StatusMaximumHeight
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(250 - VertexX)) then EditResult := StatusNearSouthEastEdge
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(VertexY)) then EditResult := StatusNearNorthEastEdge
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(VertexX)) then EditResult := StatusNearNorthWestEdge
    else if TerrainHeightMap^[VertexX, VertexY] > Pred(Pred(250 - VertexY)) then EditResult := StatusNearSouthWestEdge
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
      for ScanX := -20 to 20 do
        for ScanY := -20 to 20 do
          if (VertexX + ScanX >= 0) and (VertexX + ScanX <= 250) and (VertexY + ScanY >= 0)
             and (VertexY + ScanY <= 250) then
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[VertexX + ScanX, VertexY + ScanY];
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[VertexX + ScanX, VertexY + ScanY];
          end
          else
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] := 0;
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] := 255;
          end;
      DirtyMinX := VertexX;
      DirtyMaxX := VertexX;
      DirtyMinY := VertexY;
      DirtyMaxY := VertexY;
      PropagateFreeTerrainRaise(0, 0);
      if EditResult = 0 then
      begin
        for ScanX := Integer(GFX.MaxInt32(0, VertexX - 20)) to Integer(GFX.MinInt32(250, VertexX + 20)) do
          for ScanY := Integer(GFX.MaxInt32(0, VertexY - 20)) to Integer(GFX.MinInt32(250, VertexY + 20)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX - VertexX, ScanY - VertexY];
            StructureTileKindMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX - VertexX, ScanY - VertexY];
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
    end;
  end
  else
    EditResult := StatusWaterTooDeep;
  RaiseTerrainVertexFree := EditResult;
  FreeMem(RaisedCells, SizeOf(TRaisedCellQueue));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00161290 }
function LowerHeightAboveZero(VertexX, VertexY: Word): Word;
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

{ ADDRESS: MAIN 0x00161907 }
function LowerTerrainVertexWithCost(X, Y: Integer; ActorIndex: Byte; var EditCost: LongInt): Word;
var
  EditResult: Word;
  PosY: Word;
  PosX: Word;
  PackedPosition: LongInt absolute PosX;
  PackedBlockedTile: LongInt absolute BlockedTileX;
  DirtyMinX: Byte;
  DirtyMaxX: Byte;
  DirtyMinY: Byte;
  DirtyMaxY: Byte;
  ScanX: Integer;
  ScanY: Integer;
{$F-}
{ ADDRESS: MAIN 0x001612c7 }
  procedure PropagateTerrainLower(OffsetX, OffsetY: Integer);
  begin
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] <> 255 then
    begin
      if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
      begin
        PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] := 255;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        PosX := OffsetX + X;
        PosY := OffsetY + Y;
      end;
    end;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY] <> 255 then
    begin
      if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY] = PalmTreeTileKind then
      begin
        PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY] := 255;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        PosX := OffsetX + X + 1;
        PosY := OffsetY + Y;
      end;
    end;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY + 1] <> 255 then
    begin
      if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY + 1] = PalmTreeTileKind then
      begin
        PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY + 1] := 255;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        PosX := OffsetX + X;
        PosY := OffsetY + Y + 1;
      end;
    end;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY + 1] <> 255 then
    begin
      if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY + 1]
        = PalmTreeTileKind then
      begin
        PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY + 1] := 255;
        EditCost := EditCost + PalmRemovalCost;
      end
      else
      begin
        EditResult := StatusBuildingInWay;
        PosX := OffsetX + X + 1;
        PosY := OffsetY + Y + 1;
      end;
    end;
    if EditResult = 0 then
    begin
      if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        PosX := OffsetX + X;
        PosY := OffsetY + Y;
      end
      else if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        PosX := OffsetX + X + 1;
        PosY := OffsetY + Y;
      end
      else if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y + 1] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X, OffsetY + Y + 1] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        PosX := OffsetX + X;
        PosY := OffsetY + Y + 1;
      end
      else if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y + 1] >= FirstRoadTerrainKind then
      begin
        if TerrainBaseKindMap^[OffsetX + X + 1, OffsetY + Y + 1] >= FirstRiverBridgeTerrainKind then
          EditResult := StatusRiverInWay
        else
          EditResult := StatusRoadInWay;
        PosX := OffsetX + X + 1;
        PosY := OffsetY + Y + 1;
      end;
    end;
    if EditResult = 0 then
    begin
      Dec(PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, X + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, Y + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, X + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, Y + OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 0 then
        EditCost := EditCost + TerrainLowerToZeroCost
      else
        EditCost := EditCost + TerrainLowerAboveZeroCost;
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX + 1, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX + 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY + 1] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX, OffsetY + 1);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX - 1, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX - 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY - 1] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateTerrainLower(OffsetX, OffsetY - 1);
    end;
  end;
{$F+}
begin
  PosX := X;
  PosY := Y;
  EditResult := 0;
  EditCost := 0;
  if (X >= 0) and (X <= 250) and (Y >= 0) and (Y <= 250) then
  begin
    if TerrainHeightMap^[X, Y] <= 0 then
      EditResult := StatusAlreadyDeep
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
      for ScanX := -20 to 20 do
        for ScanY := -20 to 20 do
          if GFX.IsValidMapPoint(X + ScanX, Y + ScanY) then
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[X + ScanX, Y + ScanY];
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[X + ScanX, Y + ScanY];
          end
          else
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] := 0;
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] := 255;
          end;
      DirtyMinX := X;
      DirtyMaxX := X;
      DirtyMinY := Y;
      DirtyMaxY := Y;
      PropagateTerrainLower(0, 0);
      if ActorIndex = 1 then
        if WORLDOBJ.GetActorBalance(ActorIndex) < EditCost then
          EditResult := StatusPlayerCannotAfford;
      if EditResult = 0 then
      begin
        for ScanX := Integer(GFX.MaxInt32(0, X - 20)) to
                  Integer(GFX.MinInt32(250, X + 20)) do
          for ScanY := Integer(GFX.MaxInt32(0, Y - 20)) to
                    Integer(GFX.MinInt32(250, Y + 20)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX - X, ScanY - Y];
            StructureTileKindMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX - X, ScanY - Y];
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
        RedrawMapBetweenPoints(DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1);
        RefreshOverviewMapArea(DirtyMinX, DirtyMinY, DirtyMaxX + 1, DirtyMaxY + 1,
          @UEMAP2.POverviewWindowView(OverviewMapFormPtr)^);
        if TerrainHeightMap^[X, Y] = 0 then
          RemoveCellFromRegion(Byte(X), Byte(Y));
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
    end;
  end
  else
    EditResult := StatusAlreadyDeep;
  if EditResult <> 0 then
  begin
    SpawnActorAtPosition(PackedPosition, 42);
    PackedBlockedTile := PackedPosition;
  end;
  LowerTerrainVertexWithCost := EditResult;
end;

{$F-}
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
{ ADDRESS: MAIN 0x00161c54 }
  procedure PropagateFreeTerrainLower(OffsetX, OffsetY: Integer);
  begin
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] = PalmTreeTileKind then
      PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY] := 255;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY] = PalmTreeTileKind then
      PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY] := 255;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY + 1] = PalmTreeTileKind then
      PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX, OffsetY + 1] := 255;
    if PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY + 1] = PalmTreeTileKind then
      PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[OffsetX + 1, OffsetY + 1] := 255;
    if EditResult = 0 then
      if (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] >= FirstRiverBridgeTerrainKind) and
         (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = 0 then
      if (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY] >= FirstRiverBridgeTerrainKind) and
         (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = 0 then
      if (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY + 1] >= FirstRiverBridgeTerrainKind) and
         (TerrainBaseKindMap^[OffsetX + VertexX, OffsetY + VertexY + 1] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = 0 then
      if (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY + 1] >= FirstRiverBridgeTerrainKind) and
         (TerrainBaseKindMap^[OffsetX + VertexX + 1, OffsetY + VertexY + 1] <= LastRiverTerrainKind) then
        EditResult := StatusRiverInWay;
    if EditResult = 0 then
    begin
      Dec(PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY]);
      DirtyMinX := GFX.MinInt32(DirtyMinX, VertexX + OffsetX);
      DirtyMinY := GFX.MinInt32(DirtyMinY, VertexY + OffsetY);
      DirtyMaxX := GFX.MaxInt32(DirtyMaxX, VertexX + OffsetX);
      DirtyMaxY := GFX.MaxInt32(DirtyMaxY, VertexY + OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX + 1, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX + 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY + 1] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX, OffsetY + 1);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX - 1, OffsetY] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX - 1, OffsetY);
      if PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY - 1] -
         PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[OffsetX, OffsetY] = 2 then
        PropagateFreeTerrainLower(OffsetX, OffsetY - 1);
    end;
  end;
begin
  EditResult := 0;
  if (VertexX >= 0) and (VertexX <= 250) and (VertexY >= 0) and (VertexY <= 250) then
  begin
    if TerrainHeightMap^[VertexX, VertexY] <= 0 then
      EditResult := StatusAlreadyDeep
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
      for ScanX := -20 to 20 do
        for ScanY := -20 to 20 do
          if GFX.IsValidMapPoint(VertexX + ScanX, VertexY + ScanY) then
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] :=
              TerrainHeightMap^[VertexX + ScanX, VertexY + ScanY];
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] :=
              StructureTileKindMap^[VertexX + ScanX, VertexY + ScanY];
          end
          else
          begin
            PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX, ScanY] := 0;
            PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX, ScanY] := 255;
          end;
      DirtyMinX := VertexX;
      DirtyMaxX := VertexX;
      DirtyMinY := VertexY;
      DirtyMaxY := VertexY;
      PropagateFreeTerrainLower(0, 0);
      if EditResult = 0 then
      begin
        for ScanX := Integer(GFX.MaxInt32(0, VertexX - 20)) to Integer(GFX.MinInt32(250, VertexX + 20)) do
          for ScanY := Integer(GFX.MaxInt32(0, VertexY - 20)) to Integer(GFX.MinInt32(250, VertexY + 20)) do
          begin
            TerrainHeightMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[ScanX - VertexX, ScanY - VertexY];
            StructureTileKindMap^[ScanX, ScanY] :=
              PLocalByteMask(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[ScanX - VertexX, ScanY - VertexY];
          end;
        UpdateTerrainSlopesInRect(DirtyMinX, DirtyMinY, DirtyMaxX, DirtyMaxY);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], SizeOf(TLocalByteMask));
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], SizeOf(TLocalByteMask));
    end;
  end
  else
    EditResult := StatusAlreadyDeep;
  LowerTerrainVertexFree := EditResult;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001629c0 }
procedure RebuildLandRegions;
const
  PendingBufferBytes = $88B9;
  UnassignedRegionId = $FFFF;
var
  NextRegionId: Word;
  PendingTileXs: Pointer;
  PendingTileYs: Pointer;
  PendingSteps: Pointer;
  ScanColumn: Byte;
  ScanRow: Byte;
  { ADDRESS: MAIN 0x001623c3 }
  procedure FloodFillLandRegion(StartTileX, StartTileY: Byte);
  label LoopTop;
  var
    FillFinished: Byte;
    ResumeStep: Byte;
    TileY: Byte;
    TileX: Byte;
    PendingCount: Word;
    CurrentStep: Byte;
    { Nested helpers (22:0x239A / 22DD / 233B) use the pushed-BP static link. This whole
      procedure is the middle frame of RebuildLandRegions: PendingCount and the Pending*
      lists resolve through the static link instead of a parameter. }
  { ADDRESS: MAIN 0x001622dd }
    procedure PushState(NextStep: Byte);
    begin
      PMapByteValues(PendingTileXs)^[PendingCount] := TileX;
      PMapByteValues(PendingTileYs)^[PendingCount] := TileY;
      PMapByteValues(PendingSteps)^[PendingCount] := NextStep;
      Inc(PendingCount);
    end;
  { ADDRESS: MAIN 0x0016233b }
    procedure PopState;
    begin
      Dec(PendingCount);
      TileX := PMapByteValues(PendingTileXs)^[PendingCount];
      TileY := PMapByteValues(PendingTileYs)^[PendingCount];
      ResumeStep := PMapByteValues(PendingSteps)^[PendingCount];
    end;
  { ADDRESS: MAIN 0x0016239a }
    procedure SetCell(NextTileX, NextTileY: Byte);
    begin
      TileX := NextTileX;
      TileY := NextTileY;
      ResumeStep := 0;
    end;

  begin
    PendingCount := 0;
    FillFinished := 0;
    SetCell(Byte(StartTileX), Byte(StartTileY));
  LoopTop:
    if FillFinished <> 0 then
      Exit;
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
            SetCell(TileX, TileY - 1);
          end
          else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TerrainHeightMap^[TileX + 1, TileY - 1] > 0)
            and (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
          begin
            PushState(2);
            SetCell(TileX + 1, TileY - 1);
          end
          else
            ResumeStep := 2;
        end
        else
        begin
          if (TerrainHeightMap^[TileX, TileY - 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
          begin
            PushState(2);
            SetCell(TileX, TileY - 1);
          end
          else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TerrainHeightMap^[TileX - 1, TileY - 1] > 0)
            and (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = UnassignedRegionId) then
          begin
            PushState(2);
            SetCell(TileX - 1, TileY - 1);
          end
          else
            ResumeStep := 2;
        end;
      2:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX, TileY + 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
          begin
            PushState(3);
            SetCell(TileX, TileY + 1);
          end
          else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TerrainHeightMap^[TileX + 1, TileY + 1] > 0)
            and (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
          begin
            PushState(3);
            SetCell(TileX + 1, TileY + 1);
          end
          else
            ResumeStep := 3;
        end
        else
        begin
          if (TerrainHeightMap^[TileX, TileY + 1] > 0) and
            (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
          begin
            PushState(3);
            SetCell(TileX, TileY + 1);
          end
          else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TerrainHeightMap^[TileX - 1, TileY + 1] > 0)
            and (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = UnassignedRegionId) then
          begin
            PushState(3);
            SetCell(TileX - 1, TileY + 1);
          end
          else
            ResumeStep := 3;
        end;
      3:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX - 1, TileY] > 0) and
            (TileRegionIdHalfMap^[TileX div 2 - 1, TileY] = UnassignedRegionId) then
          begin
            PushState(4);
            SetCell(TileX - 1, TileY);
          end
          else
            ResumeStep := 4;
        end
        else
        begin
          if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TerrainHeightMap^[TileX - 2, TileY] > 0)
            and (TileRegionIdHalfMap^[TileX div 2 - 1, TileY] = UnassignedRegionId) then
          begin
            PushState(4);
            SetCell(TileX - 2, TileY);
          end
          else
            ResumeStep := 4;
        end;
      4:
        if TileX mod 2 = 0 then
        begin
          if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TerrainHeightMap^[TileX + 2, TileY] > 0)
            and (TileRegionIdHalfMap^[TileX div 2 + 1, TileY] = UnassignedRegionId) then
          begin
            PushState(5);
            SetCell(TileX + 2, TileY);
          end
          else
            ResumeStep := 5;
        end
        else
        begin
          if (TerrainHeightMap^[TileX + 1, TileY] > 0) and
            (TileRegionIdHalfMap^[TileX div 2 + 1, TileY] = UnassignedRegionId) then
          begin
            PushState(5);
            SetCell(TileX + 1, TileY);
          end
          else
            ResumeStep := 5;
        end;
      5:
        if PendingCount = 0 then
          FillFinished := 1
        else
          PopState;
    end;
    goto LoopTop;
  end;
begin
  GetMem(PendingTileXs, PendingBufferBytes);
  GetMem(PendingTileYs, PendingBufferBytes);
  GetMem(PendingSteps, PendingBufferBytes);
  NextRegionId := 1;
  for ScanRow := 0 to 250 do
    for ScanColumn := 0 to 125 do
      TileRegionIdHalfMap^[ScanColumn, ScanRow] := UnassignedRegionId;
  for ScanRow := 0 to 250 do
    for ScanColumn := 0 to 250 do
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

{ ADDRESS: MAIN 0x00162b9b }
function LevelVertexToHeightWithCost(X, Y, TargetHeight: Integer; ActorIndex: Byte; var TotalCost: LongInt): Word;
var
  EditResult: Word;
  StepCost: LongInt;
begin
  TotalCost := 0;
  if (X > 0) and (Y > 0) and (X < 250) and (Y < 250) then
  begin
    EditResult := 0;
    while (TerrainHeightMap^[X, Y] < TargetHeight) and (EditResult = 0) do
    begin
      EditResult := RaiseTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end;
    while (TerrainHeightMap^[X, Y] > TargetHeight) and (EditResult = 0) do
    begin
      EditResult := LowerTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end;
  end;
  LevelVertexToHeightWithCost := EditResult;
end;

{ ADDRESS: MAIN 0x00162c83 }
function StepVertexTowardHeightWithCost(X, Y, TargetHeight: Integer; ActorIndex: Byte; var TotalCost: LongInt): Word;
var
  EditResult: Word;
  StepCost: LongInt;
begin
  TotalCost := 0;
  if (X > 0) and (Y > 0) and (X < 250) and (Y < 250) then
  begin
    EditResult := 0;
    if (TerrainHeightMap^[X, Y] < TargetHeight) and (EditResult = 0) then
    begin
      EditResult := RaiseTerrainVertexWithCost(X, Y, ActorIndex, StepCost);
      TotalCost := TotalCost + StepCost;
    end
    else if (TerrainHeightMap^[X, Y] > TargetHeight) and (EditResult = 0) then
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
{ ADDRESS: MAIN 0x00162d70 }
function LevelVertexToHeightFree(VertexX, VertexY, TargetHeight: Integer): Word;
var
  EditResult: Word;
begin
  EditResult := 0;
  if (VertexX > 0) and (VertexY > 0) and (VertexX < 250) and (VertexY < 250) then
  begin
    while (TerrainHeightMap^[VertexX, VertexY] < TargetHeight) and (EditResult = 0) do
      EditResult := RaiseTerrainVertexFree(VertexX, VertexY);
    while (TerrainHeightMap^[VertexX, VertexY] > TargetHeight) and (EditResult = 0) do
      EditResult := LowerTerrainVertexFree(VertexX, VertexY);
  end
  else
    EditResult := StatusOutsideMap;
  LevelVertexToHeightFree := EditResult;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00162e03 }
function LevelCellCornersToHeight(CellY, CellX, TargetHeight: Integer): Word;
var
  EditResult: Word;
begin
  EditResult := 0;
  EditResult := LevelVertexToHeightFree(CellX, CellY, TargetHeight);
  if EditResult = 0 then
    EditResult := LevelVertexToHeightFree(CellX - 1, CellY, TargetHeight);
  if EditResult = 0 then
    EditResult := LevelVertexToHeightFree(CellX, CellY - 1, TargetHeight);
  if EditResult = 0 then
    EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, TargetHeight);
  LevelCellCornersToHeight := EditResult;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00162e6f }
function SetDirectionalCellSlope(CellY, CellX: Integer; UpperHeight, Direction: Byte): Word;
var
  EditResult: Word;
begin
  EditResult := 0;
  case Direction of
    0:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight - 1);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight - 1);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight);
      end;
    1:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight - 1);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight - 1);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight);
      end;
    2:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight - 1);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight - 1);
      end;
    3:
      begin
        EditResult := LevelVertexToHeightFree(CellX, CellY, UpperHeight);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY, UpperHeight - 1);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX, CellY - 1, UpperHeight);
        if EditResult = 0 then
          EditResult := LevelVertexToHeightFree(CellX - 1, CellY - 1, UpperHeight - 1);
      end;
  end;
  SetDirectionalCellSlope := EditResult;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00163030 }
procedure ResetMapLayers;
var
  Col, Row: Byte;
begin
  for Row := 0 to 250 do
  begin
    for Col := 0 to 250 do
    begin
      TerrainHeightMap^[Col, Row] := 0;
      TerrainSlopeKindMap^[Col, Row] := 16;
      StructureTileKindMap^[Col, Row] := 255;
      TerrainBaseKindMap^[Col, Row] := WaterTerrainKind;
      TileVisualVariantMap^[Col, Row] := 0;
      TileOwnerIdMap^[Col, Row] := 0;
      TileRatingMap^[Col, Row] := 0;
    end;
  end;
  for Row := 0 to 250 do
    for Col := 0 to 125 do
      TileRegionIdHalfMap^[Col, Row] := 0;
  HighestRegionId := 0;
  for Row := 0 to 125 do
    for Col := 0 to 125 do
      CoarseMapValues^[Col, Row] := 127;
end;
{$F+}

{ ADDRESS: MAIN 0x00163199 }
procedure RefreshTerrainTile(X, Y: Byte);
begin
  if GFX.IsValidMapPoint(X, Y) then
  begin
    if StructureTileKindMap^[X, Y] = 255 then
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
      begin
        if TileVisualVariantMap^[X, Y]
          >= Integer(PGroundFrameEntries(GroundNumberTablePtr)^[TerrainSlopeTableOffsets[TerrainBaseKindMap^[X, Y]]
          + TerrainSlopeKindMap^[X, Y]].FrameCount) then
          TileVisualVariantMap^[X, Y] := 0;
      end;
    end;
  end;
end;

const
  LastSupportedSlopeKind = 18;
  LastInteriorTileIndex = 249;

{ ADDRESS: MAIN 0x001633bc }
procedure UpdateTerrainSlopesInRect(FirstTileX, FirstTileY, LastTileX, LastTileY: Byte);
var
  SlopeKind: Byte;
  TileX: Integer;
  TileY: Integer;
begin
  for TileY := FirstTileY to LastTileY + 1 do
  begin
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
      if SlopeKind > LastSupportedSlopeKind then
        TerrainSlopeKindMap^[TileX, TileY] := SlopeKind
      else
        TerrainSlopeKindMap^[TileX, TileY] := SlopeKind;
      if TerrainBaseKindMap^[TileX, TileY] < FirstRoadTerrainKind then
        RefreshTerrainTile(Byte(TileX), Byte(TileY));
    end;
  end;
end;

{$F-}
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
        TerrainSlopeKindMap^[TileX, TileY] := 16;
        TerrainBaseKindMap^[TileX, TileY] := WaterTerrainKind;
      end
      else
      begin
        SlopeKind := 0;
        while not ((TerrainHeightMap^[TileX, TileY]
          + SlopeCornerHeightDeltas[SlopeKind][0] = TerrainHeightMap^[TileX, TileY - 1])
          and (TerrainHeightMap^[TileX, TileY]
          + SlopeCornerHeightDeltas[SlopeKind][1] = TerrainHeightMap^[TileX - 1, TileY - 1])
          and (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][2] = TerrainHeightMap^[TileX - 1, TileY]))
          and (SlopeKind <= LastSupportedSlopeKind) do
          Inc(SlopeKind);
        if SlopeKind > LastSupportedSlopeKind then
          TerrainSlopeKindMap^[TileX, TileY] := SlopeKind
        else
          TerrainSlopeKindMap^[TileX, TileY] := SlopeKind;
        RefreshTerrainTile(TileX, TileY);
      end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016371e }
procedure SwapMapCells(var FirstCell, SecondCell: TMapTilePoint);
var
  SavedCell: TMapTilePoint;
begin
  SavedCell := FirstCell;
  FirstCell := SecondCell;
  SecondCell := SavedCell;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00163904 }
procedure RaiseRandomTerrainPolygon(CenterX, CenterY, Radius: Integer);
type
  TTerrainPolygonPoint = packed record X, Y: Integer; end;
const
  PolygonRadiusLimit = 50;
  LastTerrainIndex = 250;
  PolygonRaiseHeightLimit = 20;
var
  CornerMinusXMinusY: TTerrainPolygonPoint;
  CornerPlusXMinusY: TTerrainPolygonPoint;
  CornerMinusXPlusY: TTerrainPolygonPoint;
  CornerPlusXPlusY: TTerrainPolygonPoint;
  FirstEdgeX: Integer;
  LastEdgeX: Integer;
  OffsetX: Integer;
  OffsetY: Integer;
{ ADDRESS: MAIN 0x0016375a }
  procedure RasterizeTerrainPolygonEdge(EdgeStart, EdgeEnd: TTerrainPolygonPoint);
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
      PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[EdgeStart.X, EdgeStart.Y] := 1;
      for AxisIndex := EdgeStart.Y + 1 to EdgeEnd.Y do
      begin
        CrossAxis := CrossAxis + Slope;
        PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[Round(CrossAxis), AxisIndex] := 1;
      end;
    end
    else
    begin
      if EdgeStart.X > EdgeEnd.X then
        SwapMapCells(TMapTilePoint(EdgeStart), TMapTilePoint(EdgeEnd));
      Numerator := EdgeEnd.Y - EdgeStart.Y;
      Slope := Numerator / (EdgeEnd.X - EdgeStart.X);
      CrossAxis := EdgeStart.Y;
      PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[EdgeStart.X, EdgeStart.Y] := 1;
      for AxisIndex := EdgeStart.X + 1 to EdgeEnd.X do
      begin
        CrossAxis := CrossAxis + Slope;
        PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[AxisIndex, Round(CrossAxis)] := 1;
      end;
    end;
  end;
begin
  Radius := GFX.MinInt32(Radius, PolygonRadiusLimit);
  if (CenterX > Radius) and (CenterY > Radius) and (LastTerrainIndex - Radius > CenterX) and
    (LastTerrainIndex - Radius > CenterY) then
  begin
    for OffsetX := -Radius to Radius do
      for OffsetY := -Radius to Radius do
      begin
        PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] := 0;
        PLocalWordGrid(MapWorkspacePointers[TerrainPolygonBackupSlot])^[OffsetX, OffsetY] :=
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
      while (PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] = 0) and (OffsetX <= Radius) do
        Inc(OffsetX);
      if OffsetX < Radius then
      begin
        FirstEdgeX := OffsetX;
        OffsetX := Radius;
        while (PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] = 0) and
          (OffsetX > FirstEdgeX) do
          Dec(OffsetX);
        LastEdgeX := OffsetX;
        for OffsetX := FirstEdgeX to LastEdgeX do
          PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] := 1;
      end;
    end;
    for OffsetX := -Radius to Radius do
      for OffsetY := -Radius to Radius do
        repeat
        until (Integer(PLocalWordGrid(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] +
                 PLocalWordGrid(MapWorkspacePointers[TerrainPolygonBackupSlot])^[OffsetX, OffsetY]) <=
          TerrainHeightMap^[OffsetX + CenterX, OffsetY + CenterY]) or
              (TerrainHeightMap^[OffsetX + CenterX, OffsetY + CenterY] >= PolygonRaiseHeightLimit) or
              (RaiseHeightWithinBounds(OffsetX + CenterX, OffsetY + CenterY) <> 0);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00163c5c }
procedure GenerateClosedPathTerrain;
const
  PathSegmentCount = 12;
  PercentScale = 100;
type
  TTerrainPathPoint = packed record
    X, Y: Integer;
  end;
  PTerrainPresetSignedGrid = ^TTerrainPresetSignedGrid;
  TTerrainPresetSignedGrid = array[0..4, 0..4] of Integer;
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
    for PolygonIndex := 1 to PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonCountSlot])^[TerrainPresetRow,
      TerrainPresetColumn] do
    begin
      SegmentPercent := Random(PercentScale + 1);
      PolygonX := (PathPoints[PathIndex + 1].X - PathPoints[PathIndex].X) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].X
           + LongInt(Random(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn]))
           - LongInt(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn] div 2);
      PolygonY := (PathPoints[PathIndex + 1].Y - PathPoints[PathIndex].Y) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].Y
           + LongInt(Random(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn]))
           - LongInt(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn] div 2);
      RaiseRandomTerrainPolygon(PolygonX, PolygonY,
        Random(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonRadiusSlot])^[TerrainPresetRow,
        TerrainPresetColumn]) + 1);
    end;
    for PolygonIndex := 1 to PTerrainPresetSignedGrid(MapWorkspacePointers[SecondaryPolygonCountSlot])^[TerrainPresetRow,
      TerrainPresetColumn] do
    begin
      SegmentPercent := Random(PercentScale + 1);
      PolygonX := (PathPoints[PathIndex + 1].X - PathPoints[PathIndex].X) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].X
           + LongInt(Random(PTerrainPresetSignedGrid(MapWorkspacePointers[SecondaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn]))
           - LongInt(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn] div 2);
      PolygonY := (PathPoints[PathIndex + 1].Y - PathPoints[PathIndex].Y) * SegmentPercent div PercentScale +
        PathPoints[PathIndex].Y
           + LongInt(Random(PTerrainPresetSignedGrid(MapWorkspacePointers[SecondaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn]))
           - LongInt(PTerrainPresetSignedGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^[TerrainPresetRow,
        TerrainPresetColumn] div 2);
      RaiseRandomTerrainPolygon(PolygonX, PolygonY,
        Random(PTerrainPresetSignedGrid(MapWorkspacePointers[SecondaryPolygonRadiusSlot])^[TerrainPresetRow,
        TerrainPresetColumn]) + 1);
    end;
  end;
  ExtraPolygonCount := Random(30) + 20;
  for PathIndex := 1 to ExtraPolygonCount do
    RaiseRandomTerrainPolygon(LongInt(TerrainPathPointBounds[PathSegmentCount, 2] - TerrainPathPointBounds[PathSegmentCount,
      0]) * Random(PercentScale + 1) div
      PercentScale + TerrainPathPointBounds[PathSegmentCount, 0],
                LongInt(TerrainPathPointBounds[PathSegmentCount, 3] - TerrainPathPointBounds[PathSegmentCount, 1]) *
      Random(PercentScale + 1) div PercentScale +
      TerrainPathPointBounds[PathSegmentCount, 1],
                Random(3) + 2);
end;
{$F+}

{$F-}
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016412c }
procedure GenerateCentralTerrain;
begin
  ScatterTerrainPolygonsInCircle(125, 125,
    PMapDataGrid(MapWorkspacePointers[CentralRadiusSlot])^[TerrainPresetRow, TerrainPresetColumn],
    PMapDataGrid(MapWorkspacePointers[CentralOddsSlot])^[TerrainPresetRow, TerrainPresetColumn], 35);
  ScatterTerrainPolygonsInCircle(Random(50) + 100, Random(50) + 100,
    PMapDataGrid(MapWorkspacePointers[CentralRadiusSlot])^[TerrainPresetRow, TerrainPresetColumn] - 30,
    PMapDataGrid(MapWorkspacePointers[OffsetCentralOddsSlot])^[TerrainPresetRow, TerrainPresetColumn], 20);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001641b5 }
procedure GenerateScatteredTerrain(CircleCount: Integer);
var
  CircleIndex: Integer;
begin
  for CircleIndex := 1 to CircleCount do
  begin
    ScatterTerrainPolygonsInCircle(Random(200) + 25, Random(200) + 25,
      Random(10) + Integer(PMapDataGrid(MapWorkspacePointers[ScatterRadiusSlot])^[TerrainPresetRow, TerrainPresetColumn]),
      Random(15) + Integer(PMapDataGrid(MapWorkspacePointers[ScatterOddsSlot])^[TerrainPresetRow, TerrainPresetColumn]), 15);
  end;
end;
{$F+}

{$F-}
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
      begin
        case OutgoingDirection of
          0:
            begin
              case SlopeKind of
                16:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 4;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 5;
                        end;
                    end;
                  end;
                3:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 25;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 26;
                        end;
                      GrassSandTerrainKind:
                        begin
                          GraphicIndex := 27;
                        end;
                      WaterTerrainKind:
                        begin
                          GraphicIndex := 31;
                        end;
                    end;
                  end;
              end;
            end;
          1:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 12;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 13;
                  end;
              end;
            end;
          3:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 10;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 11;
                  end;
              end;
            end;
        end;
      end;
    1:
      begin
        case OutgoingDirection of
          0:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 8;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 9;
                  end;
              end;
            end;
          1:
            begin
              case SlopeKind of
                16:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 6;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 7;
                        end;
                    end;
                  end;
                0:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 16;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 17;
                        end;
                      GrassSandTerrainKind:
                        begin
                          GraphicIndex := 18;
                        end;
                      WaterTerrainKind:
                        begin
                          GraphicIndex := 28;
                        end;
                    end;
                  end;
              end;
            end;
          2:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 10;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 11;
                  end;
              end;
            end;
        end;
      end;
    2:
      begin
        case OutgoingDirection of
          1:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 14;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 15;
                  end;
              end;
            end;
          2:
            begin
              case SlopeKind of
                16:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 4;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 5;
                        end;
                    end;
                  end;
                1:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 19;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 20;
                        end;
                      GrassSandTerrainKind:
                        begin
                          GraphicIndex := 21;
                        end;
                      WaterTerrainKind:
                        begin
                          GraphicIndex := 29;
                        end;
                    end;
                  end;
              end;
            end;
          3:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 8;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 9;
                  end;
              end;
            end;
        end;
      end;
    3:
      begin
        case OutgoingDirection of
          0:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 14;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 15;
                  end;
              end;
            end;
          2:
            begin
              case BaseKind of
                SandTerrainKind:
                  begin
                    GraphicIndex := 12;
                  end;
                GrassTerrainKind:
                  begin
                    GraphicIndex := 13;
                  end;
              end;
            end;
          3:
            begin
              case SlopeKind of
                16:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 6;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 7;
                        end;
                    end;
                  end;
                2:
                  begin
                    case BaseKind of
                      SandTerrainKind:
                        begin
                          GraphicIndex := 22;
                        end;
                      GrassTerrainKind:
                        begin
                          GraphicIndex := 23;
                        end;
                      GrassSandTerrainKind:
                        begin
                          GraphicIndex := 24;
                        end;
                      WaterTerrainKind:
                        begin
                          GraphicIndex := 30;
                        end;
                    end;
                  end;
              end;
            end;
        end;
      end;
  end;
  { 40 leaves, 28 distinct values }
  if GraphicIndex <> 255 then
  begin
    StructureTileKindMap^[TileX, TileY] := 255;
    TerrainBaseKindMap^[TileX, TileY] := GraphicIndex + FirstRiverBridgeTerrainKind;
  end;
end;
{$F+}

{$F-}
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
  if AttemptCount > SourceSearchLimit then ChooseRiverSourceCandidate := False
  else ChooseRiverSourceCandidate := True;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164560 }
procedure StepCellInCardinalDirection(Cell: PMapTilePoint; Direction: Byte);
begin
  case Direction of
    0:
      Inc(Cell^.Y);
    1:
      Inc(Cell^.X);
    2:
      Dec(Cell^.Y);
    3:
      Dec(Cell^.X);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016459a }
function FlattenRiverSourcePair(SourceCell, AdjacentCell: TMapTilePoint; UnusedDirection: Byte): Word;
var
  SharedHeight: Byte;
  EditResult: Word;
begin
  SharedHeight := GFX.MinInt32(GetMinCellHeight(SourceCell.X, SourceCell.Y), GetMinCellHeight(AdjacentCell.X, AdjacentCell.Y));
  if SharedHeight >= 3 then
  begin
    EditResult := LevelCellCornersToHeight(SourceCell.Y, SourceCell.X, SharedHeight);
    if EditResult = 0 then
      EditResult := LevelCellCornersToHeight(AdjacentCell.Y, AdjacentCell.X, SharedHeight);
    if EditResult = 0 then
      FlattenRiverSourcePair := 0
    else
      FlattenRiverSourcePair := 1;
  end
  else
    FlattenRiverSourcePair := 1;
end;
{$F+}

{$F-}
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
    StructureTileKindMap^[RiverCell.X, RiverCell.Y] := 255;
    StructureTileKindMap^[AdjacentCell.X, AdjacentCell.Y] := 255;
    TerrainBaseKindMap^[RiverCell.X, RiverCell.Y] := Direction * 2 + 87;
    TerrainBaseKindMap^[AdjacentCell.X, AdjacentCell.Y] := Direction * 2 + 88;
    RiverCell := AdjacentCell;
    StepCellInCardinalDirection(@RiverCell, Direction);
    PlaceRiverSourcePair := 0;
  end
  else
    PlaceRiverSourcePair := 1;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016470c }
function SumCellCornerHeights(TileX, TileY: Integer): Word;
begin
  SumCellCornerHeights := TerrainHeightMap^[TileX, TileY] + TerrainHeightMap^[TileX, TileY - 1] +
    TerrainHeightMap^[TileX - 1, TileY] +
    TerrainHeightMap^[TileX - 1, TileY - 1];
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164786 }
function HasAdjacentRiverTile(TileX, TileY: Integer): Boolean;
begin
  if (TerrainBaseKindMap^[TileX - 1][TileY] >= FirstRiverBridgeTerrainKind) or
     (TerrainBaseKindMap^[TileX + 1][TileY] >= FirstRiverBridgeTerrainKind) or
     (TerrainBaseKindMap^[TileX][TileY - 1] >= FirstRiverBridgeTerrainKind) or
     (TerrainBaseKindMap^[TileX][TileY + 1] >= FirstRiverBridgeTerrainKind) then
    HasAdjacentRiverTile := True
  else
    HasAdjacentRiverTile := False;
end;
{$F+}

{$F-}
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001648d7 }
function ChooseRiverDirectionByHeight(TileY, TileX: Integer; IncomingDirection: Byte): Byte;
const
  BlockedHeightScore = $FFFF;
var
  MinusYScore, MinusXScore, PlusYScore, PlusXScore: Word;
  TryMinusY, TryMinusX, TryPlusY, TryPlusX: Word;
  BestScore: Word;
  SampleDistance: Word;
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
{$F+}

{$F-}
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
  EditResult := 0;
  if CandidateHeight = EntryHeight then
  begin
    EditResult := LevelCellCornersToHeight(RiverCell.Y, RiverCell.X, EntryHeight);
    if EditResult = 0 then
      NextDirection := ChooseRiverDirectionByHeight(RiverCell.Y, RiverCell.X, IncomingDirection);
  end
  else
  begin
    EditResult := SetDirectionalCellSlope(RiverCell.Y, RiverCell.X, EntryHeight, IncomingDirection);
    NextDirection := IncomingDirection;
  end;
  if EditResult = 0 then
  begin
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
  end;
  AdvanceRiverOneTile := EditResult;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164bea }
function GetOppositeCardinalDirection(Direction: Byte): ShortInt;
begin
  GetOppositeCardinalDirection := (Direction + 2) mod 4;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164cb1 }
procedure EraseFailedRiver(RiverCell: TMapTilePoint; Direction: Byte);
var
  EraseResult: Word;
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
{$F+}

{$F-}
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164d79 }
procedure GenerateRivers(RiverCount: Word);
var
  RiverIndex: Word;
begin
  for RiverIndex := 1 to RiverCount do
    GenerateSingleRiver;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164dae }
procedure PopulateTerrainVariantsAndPalmTrees;
var
  Col, Row: Byte;
begin
  for Row := 1 to LastInteriorTileIndex do
    for Col := 1 to LastInteriorTileIndex do
    begin
      if (TerrainBaseKindMap^[Col, Row] = GrassTerrainKind) or (TerrainBaseKindMap^[Col, Row] = SandTerrainKind) or
         (TerrainBaseKindMap^[Col, Row] = GrassSandTerrainKind) then
      begin
        if TerrainBaseKindMap^[Col, Row] <> GrassSandTerrainKind then
        begin
          if TerrainSlopeKindMap^[Col, Row] = 16 then
            case Random(6) of
              0..2: TileVisualVariantMap^[Col, Row] := 0;
              3: TileVisualVariantMap^[Col, Row] := 1;
              4: TileVisualVariantMap^[Col, Row] := 2;
              5: TileVisualVariantMap^[Col, Row] := 3;
            end
          else
            TileVisualVariantMap^[Col, Row] := Random(2);
        end;
        if StructureTileKindMap^[Col, Row] = 255 then
          if Random(100) < DATEN.InitialPalmTreeChance then
          begin
            StructureTileKindMap^[Col, Row] := PalmTreeTileKind;
            TileVisualVariantMap^[Col, Row] := Byte(Integer(TileVisualVariantMap^[Col, Row] *
              PTileRenderDefinitions(TileRenderDefinitionsPtr)^[PalmTreeTileKind].FramePeriod) + Random(
              PTileRenderDefinitions(TileRenderDefinitionsPtr)^[PalmTreeTileKind].VariantCount));
          end;
      end;
    end;
end;
{$F+}

{$F-}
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001652a4 }
procedure ApplyInitialCoarseMapEffects;
const
  LastGridIndex = 250;
var
  ScanTileX: Byte;
  ScanTileY: Byte;
{ ADDRESS: MAIN 0x0016517b }
  procedure ApplyInitialCoarseCellEffects(TileX, TileY: Byte);
  begin
    if TerrainBaseKindMap^[TileX, TileY] >= FirstRiverBridgeTerrainKind then
      GFX.ScaleCoarseMapAtPoint(TileX, TileY, 112);
    if TerrainBaseKindMap^[TileX, TileY] = WaterTerrainKind then
      if TerrainSlopeKindMap^[TileX, TileY] <> 16 then
        GFX.ScaleCoarseMapAtPoint(TileX, TileY, 108);
    if TerrainBaseKindMap^[TileX, TileY] = SandTerrainKind then
      if TerrainHeightMap^[TileX, TileY] <= 1 then
        GFX.ScaleCoarseMapAtPoint(TileX, TileY, 101);
    if StructureTileKindMap^[TileX, TileY] <> 255 then
      GFX.ApplyTileCoarseMapEffect(TileX, TileY, StructureTileKindMap^[TileX, TileY], 0);
  end;
begin
  for ScanTileX := 0 to LastGridIndex do
    for ScanTileY := 0 to LastGridIndex do
      ApplyInitialCoarseCellEffects(ScanTileX, ScanTileY);
end;
{$F+}

{ ADDRESS: MAIN 0x001652d4 }
procedure InitializeMapTerrain;
begin
  if (PBackgroundStartupModeView(BackgroundFormPtr)^.LoadMapFlag <> 0)
    or (PBackgroundStartupModeView(BackgroundFormPtr)^.ScenarioModeFlag <> 0) then
  begin
    WASNUN.ShowProgressMessage(3, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    ResetMapLayers;
    WASNUN.UpdateProgressPercent(100, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
  end
  else
  begin
    WASNUN.ShowProgressMessage(1, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    ResetMapLayers;
    WASNUN.UpdateProgressPercent(5, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    GetMem(MapWorkspacePointers[TerrainPolygonMaskSlot], SizeOf(TLocalWordGrid));
    GetMem(MapWorkspacePointers[TerrainPolygonBackupSlot], SizeOf(TLocalWordGrid));
    case TerrainGeneratorMode of
      0: GenerateClosedPathTerrain;
      1: GenerateScatteredTerrain(20);
      2: GenerateCentralTerrain;
    end;
    FreeMem(MapWorkspacePointers[TerrainPolygonMaskSlot], SizeOf(TLocalWordGrid));
    FreeMem(MapWorkspacePointers[TerrainPolygonBackupSlot], SizeOf(TLocalWordGrid));
    WASNUN.UpdateProgressPercent(26, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    SmoothTerrainHeights;
    WASNUN.UpdateProgressPercent(32, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    UpdateAllTerrainSlopes;
    WASNUN.UpdateProgressPercent(48, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    PopulateTerrainVariantsAndPalmTrees;
    WASNUN.UpdateProgressPercent(51, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    GenerateRivers(GeneratedRiverCount);
    WASNUN.UpdateProgressPercent(70, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    RebuildLandRegions;
    WASNUN.UpdateProgressPercent(74, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
    ApplyInitialCoarseMapEffects;
    WASNUN.UpdateProgressPercent(100, @DATMENU.PProgressWindowView(MapWorkspacePointers[TerrainProgressSlot])^);
  end;
end;

{ ADDRESS: MAIN 0x001653fe }
function TryLevelTerrainEdge(Y, X: Integer; Direction, Actor: Byte): Byte;
var
  FirstPoint, SecondPoint: WORLDOBJ.TConstructionPoint;
  BaseHeight: Byte;
  Cost: LongInt;
  Outcome: Byte;
  InputPoint: WORLDOBJ.TConstructionPoint absolute X;
begin
  if (X > 0) and (X < 250) and (Y > 0) and (Y < 250) then
  begin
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
{ ADDRESS: MAIN 0x001656ce }
procedure LoadMapDataGrids;
{$I-}
var
  MapFile: Text;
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
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[ScatterOddsSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[ScatterRadiusSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[CentralRadiusSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[CentralOddsSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[OffsetCentralOddsSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[PrimaryPolygonCountSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[SecondaryPolygonCountSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[PrimaryPolygonRadiusSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[SecondaryPolygonRadiusSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[PrimaryPolygonJitterSlot])^);
  ReadMapDataGrid(PMapDataGrid(MapWorkspacePointers[SecondaryPolygonJitterSlot])^);
  Close(MapFile);
end;
{$I+}
{$F+}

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
