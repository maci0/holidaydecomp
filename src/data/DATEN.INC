{ Canonical initializers and views for the owning game unit. }

const
  GameModuleNameChars: array[0..11] of Char = 'HOLIDAY.EXE'#0;
  AccountingScoreBytes: array[0..1] of Byte = (80, 0);
  GameSaveVersionBytes: string[5] = {$IFDEF EXPANDED}'1.100'{$ELSE}'1.000'{$ENDIF};
  ActorProcessingOptionBytes: array[0..1] of Byte = (1, 1);
  ActorUpdateFlags: array[0..1] of Byte = (1, 1);
  MapOverlayFlags: array[0..1] of Byte = (0, 1);
  MusicOptionBytes: array[0..1] of Byte = (0, 1);
  NewsCategoryFlags01: array[0..1] of Byte = (1, 1);
  NewsCategoryFlags23: array[0..1] of Byte = (1, 1);
  GameFeatureFlags: array[0..5] of Byte = (1, 1, 1, 1, 1, 1);
  NewsAudioAndPauseFlags: array[0..1] of Byte = (1, 0);
  EndingScoreState: array[0..5] of Byte = (0, 0, 0, 0, 0, 0);
  ScenarioStateFlags: array[0..1] of Byte = (0, 0);
  EndingFinanceColorState: array[0..11] of Byte = (0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8);
  MapFacing: ShortInt = 0;
  FacingRotationTables: TFacingRotationTables = (
    NextFacing: (1, 2, 3, 0);
    PreviousFacing: (3, 0, 1, 2));
  TerrainEventFlagBytes: array[0..3] of Byte = (0, 0, 0, 0);
  TerrainGeneratorMode: Word = 1;
  EconomyDifficulty: Word = 0;
  TerrainPresetRow: Word = 2;
  TerrainPresetColumn: Word = 2;
  GeneratedRiverCount: Word = 5;
  InitialPalmTreeChance: Word = 20;
  GameSpeedPeriod: LongInt = 4;
  StatusMessageTicksBytes: array[0..1] of Byte = (0, 0);
  UnusedHelpSetting: Word = 0;
  ScheduledEventPhaseBytes: array[0..1] of Byte = (0, 0);
  RestoreGameWindowsOnActivate: Byte = 0;
  LevelingMinHeightSeedBytes: array[0..1] of Byte = (20, 0);
  RenderOptionStorage: array[0..46] of SmallInt = (
    1, 0, 8, 0,
    9, -9, -9, 9, 9, 0, -9, 0, 18, 0, -18, 0, 9, 0, -9, 0, 0, 0, 0,
    0, 1, 2, 3, 4, 5, 6, -1, 8, 9, 10, 11,
    9, 10, 11, 12, 13, 14, 15, -1, 17, 18, 19, 20);
  PlayerNames: array[0..7] of string[255] = (
    'Holiday', 'Moritz', 'Rainer', 'Gum', 'Ozark', 'Martin', 'Niels', 'Lisa');
  TileOwnerDisplayNames: array[0..8] of string[255] = (
    'keiner', 'Holiday', 'Moritz', 'Rainer', 'Gum', 'Ozark', 'Martin', 'Niels', 'Lisa');
  TerrainSlopeTableOffsets: array[0..33] of Byte = (
    0, 19, 38, 38, 57, 57, 0, 0, 0, 76, 25, 0, 62, 0, 186, 0, 70, 0,
    124, 0, 70, 0, 240, 255, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  SlopeCornerHeightDeltas: array[0..18, 0..3] of SmallInt = (
    (0, 0, 1, 1), (0, -1, -1, 0), (0, 0, -1, -1), (0, 1, 1, 0),
    (0, 0, 1, 0), (0, 0, 0, 1), (0, -1, -1, -1), (0, 1, 0, 0),
    (0, 1, 2, 1), (0, -1, 0, 1), (0, -1, -2, -1), (0, 1, 0, -1),
    (0, 1, 1, 1), (0, -1, 0, 0), (0, 0, -1, 0), (0, 0, 0, -1),
    (0, 0, 0, 0), (0, -1, 0, -1), (0, 1, 0, 1));
  MapImageWidthWord: Word = 624;
  ModeBarGeometry: UIBASE.TModeBarGeometry = (
    ImageHeight: 405;
    Bounds: (
      (Left: 0; Right: 24), (Left: 25; Right: 49), (Left: 50; Right: 74),
      (Left: 88; Right: 112), (Left: 113; Right: 137), (Left: 138; Right: 162),
      (Left: 176; Right: 200), (Left: 201; Right: 225), (Left: 226; Right: 250),
      (Left: 264; Right: 288), (Left: 289; Right: 313), (Left: 314; Right: 338),
      (Left: 339; Right: 363), (Left: 364; Right: 388), (Left: 389; Right: 413),
      (Left: 414; Right: 438), (Left: 439; Right: 463), (Left: 464; Right: 488),
      (Left: 489; Right: 513), (Left: 514; Right: 538), (Left: 539; Right: 563),
      (Left: 577; Right: 601), (Left: 615; Right: 639)));
  UnusedModeBarTailWords: array[0..1] of Word = (0, 0);
  DeferBackgroundShowToTimer: Byte = 1;
  SelectedMapFileName: string[12] = 'Last.map';
  StartMenuEconomyLevelSnapshot: UIBASE.TOptionWords = (EconomyDifficulty: 0; UnusedOptionWord: 0);
  RenovationPeriods: array[0..7] of Byte = (0, 1, 1, 1, 1, 1, 1, 1);
  PlayerRatingPenaltyFlag: Byte = 0;
  PlayerRatingPenaltyFlagPad: Byte = 0;
  MapOrientationSetFlag: Byte = 0;
{$IFDEF WIN32}
  { Class 11 has no category of its own on Win16: it reads the first class slot index. }
  ClassCategories: array[-1..11] of Byte = (3, 0, 0, 1, 1, 2, 2, 2, 3, 1, 2, 2, 2);
{$ELSE}
  ClassCategoriesStorage: array[-1..10] of Byte = (3, 0, 0, 1, 1, 2, 2, 2, 3, 1, 2, 2);
{$ENDIF}
  ClassSlotIndices: array[0..11] of ShortInt = (2, 0, 0, 1, 3, 4, 5, 10, 2, 6, 6, 0);
  TerrainLikeStructureKinds: UIBASE.TByteSet = [12, 36, 255];
  TerrainDisplayStructureKinds: UIBASE.TByteSet = [11, 12, 36, 52, 255];
  UnusedTerrainKindSet: UIBASE.TByteSet = [0, 1, 4];
  PalmGrowthTerrainKinds: UIBASE.TByteSet = [0, 1, 4];
  BuildRouteSlopeKinds: UIBASE.TByteSet = [0..3, 16];
  RestrictedLineTerrainKinds: UIBASE.TByteSet = [59..62];
  RevenueRateCappedBuildingKinds: UIBASE.TByteSet = [112, 117..120, 123, 124];
  ResetAmountBuildingKinds: UIBASE.TByteSet = [111, 113..116, 121, 122];
  Scenario11ObjectKinds: UIBASE.TByteSet = [29, 30, 35, 37, 60, 108, 110, 125, 126];
  ActorCountBytes: array[0..1] of Byte = (7, 8);
  PlayerNameSelectionStrides: array[0..9] of SmallInt = (53, 59, 61, 67, 71, 73, 79, 83, 87, 89);
  WindowGeometryRestoreExclusions: set of 0..16 = [2, 3, 8, 10, 11, 14];
  LabelVMT2Anchor: packed record end = ();
type
  PNativeTextLabel = ^TNativeTextLabel;
  TNativeTextLabel = object(TLabelCallbacks) end;
const
  StartTextInputVMTAnchor: packed record end = ();
type
  PNativeStartTextInput = ^TNativeStartTextInput;
  TNativeStartTextInput = object(TTextInputCallbacks) end;
const
  BuildMenuCycleKeys: UIBASE.TBuildMenuCycleKeys = (
    VisibleRows: (7, 11);
    PreviousMode: (20, 9, 10, 11, 12, 13, 14, 15, 15, 17, 18, 19);
    NextMode: (10, 11, 12, 13, 14, 15, 17, 17, 18, 19, 20, 9));
  ModeActivationButtonIndices: array[6..22] of ShortInt = (
    6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22);
  ModeDeactivationButtonIndices: array[6..22] of ShortInt = (
    6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22);

const
  ComputerOpponentCountIndex = 0;
  LastConfiguredActorIndex = 1;

var
  AccountingScoreInput: ShortInt absolute AccountingScoreBytes;
  ActorFrameEnabled: ShortInt absolute ActorUpdateFlags;
  OwnershipOverlayFlag: ShortInt absolute MapOverlayFlags;
  NewsCategory0Flag: ShortInt absolute NewsCategoryFlags01;
  NewsCategory2Flag: ShortInt absolute NewsCategoryFlags23;
{$IFNDEF WIN32}
  GameOptionSaveBytes: array[0..31] of Byte absolute ActorProcessingOptionBytes;
  ClassCategories: array[-1..11] of Byte absolute ClassCategoriesStorage;
  PackedMapImageDimensions: LongInt absolute MapImageWidthWord;
{$ENDIF}
  ScenarioIndex: ShortInt absolute ScenarioStateFlags;
  OwnerColorState: TOwnerColorState absolute EndingFinanceColorState;
  StormSurgeActive: ShortInt absolute TerrainEventFlagBytes;
  StatusMessageTicks: Word absolute StatusMessageTicksBytes;
  ScheduledEventPhase: Word absolute ScheduledEventPhaseBytes;
  LabelVMT2: UIBASE.TControlVMT5 absolute LabelVMT2Anchor;
  BytesLabelVMT2: array[0..27] of Byte absolute LabelVMT2Anchor;
  StartTextInputVMT: UIBASE.TControlVMT5 absolute StartTextInputVMTAnchor;
  BytesStartTextInputVMT: array[0..27] of Byte absolute StartTextInputVMTAnchor;
  LevelingMinHeightSeedSaveWord: Word absolute LevelingMinHeightSeedBytes;
  MapImageHeightWord: Word absolute ModeBarGeometry;
  TerrainEventFlags: TTerrainEventFlags absolute TerrainEventFlagBytes;
  MusicOptionsView: TMusicOptionsState absolute MusicOptionBytes;
  ConstructionPreviewSprites: UIBASE.TConstructionPreviewSprites absolute TerrainSlopeTableOffsets;
  ActorProcessingOptions: packed record ActorUpdatesEnabled, AnimationsEnabled: Byte; end absolute ActorProcessingOptionBytes;
  StockInitializedBuildingKinds: UIBASE.TByteSet absolute RevenueRateCappedBuildingKinds;

type
  TTerrainSlopeHeightTable = array[0..18] of SmallInt;
  TTerrainSlopeHeightView = packed record
    LeadWord: Word;
    ThirdByte: Byte;
    GapByte: Byte;
    MidLongInt: LongInt;
    Values: TTerrainSlopeHeightTable;
  end;
const
  TerrainSlopeHeightViewSizeCheck = 1 div Ord(SizeOf(TTerrainSlopeHeightView) = 46);
var
  TerrainSlopeHeights: TTerrainSlopeHeightView absolute RenderOptionStorage;
