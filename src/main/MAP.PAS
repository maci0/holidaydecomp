unit MAP;
{ Reconstructed scaffold, holiday.exe code segment 22 (22740 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: Maperste.dat: map data.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses Classes;

type
  TThree22 = packed record
    A: Byte;
    B: Byte;
    C: Byte;
  end;

  PFar4 = ^TFar4;
  TFar4 = packed record
    Lo: Word;
    Hi: Word;
  end;
  TCell22 = packed record
    X: Word;
    Y: Word;
  end;
  PCell22 = ^TCell22;
  TBytes22 = array[0..0] of Byte;
  PBytes22 = ^TBytes22;
  TGrid22 = array[0..0, 0..250] of Byte;
  PGrid22 = ^TGrid22;
  THalfGrid22 = array[0..0, 0..250] of Word;
  PWords22 = ^THalfGrid22;
  TSlot22W = packed record
    W0, W1: Word;
    Pad: array[0..19] of Byte;
    W18: Word;
    Rest: array[0..13] of Byte;
  end;
  TSlotArr22W = array[0..0] of TSlot22W;
  PSlotArr22W = ^TSlotArr22W;
  TObjectSlotView = packed record
    Coordinate0, Coordinate1: Word;
    Prefix04: array[0..7] of Byte;
    ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
    Prefix14: array[0..2] of Byte;
    Kind, LayerValue: Byte;
    Tail: array[0..14] of Byte;
  end;
  TObjectSlotViews = array[0..0] of TObjectSlotView;
  PObjectSlotViews = ^TObjectSlotViews;
  TCoarseMapValues = array[0..0, 0..125] of Byte;
  PCoarseMapValues = ^TCoarseMapValues;
  TSlot22WA = packed record
    W0, W1: Word;
    Pad: array[0..19] of Byte;
    W18, W1A: Word;
    Rest: array[0..11] of Byte;
  end;
  PSlotArrWA22 = ^TSlotArr22WA;
  TSlotArr22WA = array[0..0] of TSlot22WA;
  TFour22 = packed record B0, B1, B2, B3: Byte; end;
  TTableRow22 = array[0..46] of TFour22;
  TTable22 = array[0..0] of TTableRow22;
  PTable22 = ^TTable22;
  TSlotF17 = packed record
    W0, W1, W2, W3, W4, W5: Word;
    Pad: array[0..7] of Byte;
    B14, B15, B16, B17: Byte;
    W18: Word;
    L1A: LongInt;
    W1E, W20, W22, W24, W26: Word;
  end;
  TSlotArrF17 = array[0..0] of TSlotF17;
  PSlotArrF17 = ^TSlotArrF17;
  PLong22 = ^LongInt;
  TMapDataGrid = array[0..4, 0..4] of Word;
  PMapDataGrid = ^TMapDataGrid;
  PByte22 = ^Byte;
  TFar4Arr22 = array[0..63] of TFar4;
  PFar4Arr22 = ^TFar4Arr22;
  TGridM50W22 = array[-50..50, -50..50] of Word;
  PTGridM50W22 = ^TGridM50W22;
  TMask20 = record
    Cells: array[-20..20, -20..20] of Byte;
  end;
  PMask20 = ^TMask20;
  PW22 = ^Word;
  TEnt2 = packed record
    F0: Byte;
    F1: Byte;
  end;
  TEntArr = array[0..0] of TEnt2;
  PTEntArr = ^TEntArr;
  TRec6456 = packed record
    Pad: array[0..399] of Byte;
    B190: Byte;
    B191: Byte;
  end;
  PTRec6456 = ^TRec6456;
  TRecLad22 = packed record
    Pad: array[0..279] of Byte;
  end;
  TLad22 = packed record
    Pad17C: array[0..$17B] of Byte;
    L17C: LongInt;
    Pad180: array[0..$23] of Byte;
    Items: array[0..3] of TRecLad22;
  end;
  PLad22 = ^TLad22;
  TCell17 = packed record
    W0: Word;
    Pad: Word;
    Key: SmallInt;
  end;
  TCellArr17 = array[0..0] of TCell17;
  PCell17 = ^TCellArr17;
  TFar22L = packed record
    Head: array[0..$23] of Byte;
    W24: SmallInt;
    Tail: array[0..34] of Byte;
    Items: array[0..255] of LongInt;
  end;
  PFar22L = ^TFar22L;
  TEventClockWordPair = array[0..1] of Word;
function RaiseTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
function LowerTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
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
  TAICategoryCostView = packed record
    Prefix: array[0..27] of Byte;
    Table: Pointer;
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
var
{$IFDEF ENGLISH}
  ModuleHandleWord: Word;
{$ENDIF}
  MapShift22: array[0..107] of Byte;
  G4AEE: Word;
  G4AF0: Word;
  Pad0C54: array[0..27] of Byte;
  G4B0E: Word;
  G4B10: Word;
  Pad0C74: array[0..27] of Byte;
  G4B2E: Word;
  G4B30: Word;
  Pad0C94: array[0..27] of Byte;
  G4B4E: Word;
  G4B50: Word;
  Pad0CB4: array[0..27] of Byte;
  G4B6E: Word;
  G4B70: Word;
  Pad0CD4: array[0..27] of Byte;
  G4B8E: Word;
  G4B90: Word;
  Pad0CF4: array[0..27] of Byte;
  G4BAE: Word;
  G4BB0: Word;
  Pad0D14: array[0..27] of Byte;
  G4BCE: Word;
  G4BD0: Word;
  Pad0D34: array[0..27] of Byte;
  G4BEE: Word;
  G4BF0: Word;
  Pad0D54: array[0..27] of Byte;
  G4C0E: Word;
  G4C10: Word;
  Pad0D74: array[0..27] of Byte;
  G4C2E: Word;
  G4C30: Word;
  Pad0D94: array[0..75] of Byte;
  G4C7E: Word;
  G4C80: Word;
  G4C82: Word;
  G4C84: Word;
  G4C86: Word;
  G4C88: Word;
  G4C8A: Word;
  G4C8C: Word;
  G4C8E: Word;
  G4C90: Word;
  Pad0DF4: array[0..3] of Byte;
  G4C96: Word;
  G4C98: Word;
  Pad0DFC: array[0..3] of Byte;
  G4C9E: Word;
  G4CA0: Word;
  Pad0E04: array[0..3] of Byte;
  G4CA6: Byte;
  Pad0E09: Byte;
  G4CA8: Word;
  G4CAA: Word;
  G4CAC: Word;
  G4CAE: Byte;
  G4CB0: array[0..2, 0..9] of LongInt;
  G4D28: array[3..9] of LongInt;
  G4D44: Word;
  G4D46: Word;
  G4D48: Word;
  G4D4A: Word;
  G4D4C: Word;
  G4D4E: Word;
  L4D48: LongInt absolute G4D48;
  L4D4C: LongInt absolute G4D4C;
  Pad4D50: array[0..145] of Byte;
  GameDataPathHead: array[0..0] of Char;
  GameDataPathTail: array[0..143] of Byte;
  GameDataPathSpan: array[0..145] of Byte absolute GameDataPathHead;
  GameDataDirectory: string[144] absolute GameDataPathHead;
  AuktionTxt: array[0..22] of Char;
  Pad4E8B: Byte;
  Pad4E8C: array[0..267] of Byte;
  BitmapPathHead: array[0..3] of Char;
  Pad4F9C: array[0..243] of Byte;
  GraphicsPathSpan: array[0..247] of Byte absolute BitmapPathHead;
  BitmapDirectory: string[144] absolute BitmapPathHead;
  TileAnchorA: array[0..481] of Byte;
{$IFDEF ENGLISH}
  UpgradeDirectoryPath: string[144];
{$ENDIF}
  PendingGeneratedMapFileName: string[144];
  SpeechDirectoryPaths: array[0..2] of string[144];
  ShutdownObjects: array[0..8] of TObject;
  Pad54DC: array[0..9] of Byte;
  Tbl54E6: Pointer;
  Pad54EA: array[0..7] of Byte;
  Sel10Board: Pointer;
  Pad54F6: array[0..3] of Byte;
  B54FA: Byte;
  B54FB: Byte;
  DisplayWidth: Word;
  DisplayHeight: Word;
  TerrainHeightMap: PGrid22;
  TerrainBaseKindMap: PGrid22;
  StructureTileKindMap: PGrid22;
  TerrainSlopeKindMap: PGrid22;
  TileVisualVariantMap: PGrid22;
  TileOwnerIdMap: PGrid22;
  TileRatingMap: PGrid22;
  PrimaryActorTileStateMap: PGrid22;
  SecondaryActorTileStateMap: PGrid22;
  CoarseMapValues: PCoarseMapValues;
  TileRegionIdHalfMap: PWords22;
  HighestRegionId: Word;
  Pad552E: array[0..1] of Byte;
  ViewportOriginX: Word;
  ViewportOriginXSigned: Integer absolute ViewportOriginX;
  ViewportOriginY: Word;
  ViewportOriginYSigned: Integer absolute ViewportOriginY;
  ViewportParityBias: Word;
  Pad5536: array[0..609] of Byte;
  Pad723E: array[0..2073] of Byte;
  W5FB2: Word;
  W5FB4: Word;
  W5FB6: Word;
  W5FB8: Word;
  W5FBA: Word;
  W5FBC: Word;
  MainMenuItemWord: Word;
  MainMenuItemIndex: Byte absolute MainMenuItemWord;
  W5FC0: Word;
  W5FC2: Word;
  Pad5FC4: array[0..9] of Byte;
  GroundAtlasDC: Word;
  Pad5FD0: array[0..17] of Byte;
  MainMapCanvasHandle: Word;
  Pad5FE4: array[0..69] of Byte;
  LeftScrollPressedBitmap: Pointer;
  RightScrollPressedBitmap: Pointer;
  Pad6032: array[0..15] of Byte;
  WindowDragCursor: Pointer;
  WindowDragOffset: Pointer;
  Pad604A: array[0..1] of Byte;
  P604C: Pointer;
  P6050: Pointer;
  HoldMouseHistory: Byte;
  B6055: Byte;
  ActiveMapToolMode: Word;
  SelectedConstructionKindStorage: array[0..1] of Byte;
  SelectedConstructionKindWord: Word absolute SelectedConstructionKindStorage;
  HoveredTileX: Word;
  HoveredTileY: Word;
  W605E: Word;
  Pad6060: array[0..1] of Byte;
  ProjectedPixelX: Word;
  ProjectedPixelY: Word;
  W6066: Word;
  W6068: Word;
  W606A: Word;
  W606C: Word;
  W606E: Word;
  W6070: Word;
  W6072: Word;
  W6074: Word;
  SpriteDescriptorIndex: Word;
  Pad6078: array[0..1] of Byte;
  W607A: Word;
  W607C: Word;
  W607E: Word;
  B6080: Byte;
  B6081: Byte;
  Pad6082: array[0..1] of Byte;
  ElevationPixelOffset: Word;
  W6086: Word;
  W6088: Word;
  W608A: Word;
  Pad608C: array[0..1] of Byte;
  W608E: Word;
  G6090: array[0..670] of Byte;
  B632F: Byte;
  MidiVolumeBits: Pointer;
  WaveEffectsVolume: LongInt;
  NewsVolume: LongInt;
  NewsVolumePointerView: Pointer absolute NewsVolume;
  Pad633C: array[0..7] of Byte;
  DragPreviewStartX: Word;
  DragPreviewStartY: Word;
  DragPreviewEndCoordBits: Pointer;
  DragPreviewActiveFlag: Byte;
  Pad634E: array[0..263] of Byte;
  BackgroundFormPtr: Pointer;
  Pad645A: array[0..95] of Byte;
  W64BA: Word;
  W64BC: Word;
  Pad64BE: array[0..0] of Byte;
  G64BF: Byte;
  G64C0: Word;
  Pad64C2: array[0..23] of Byte;
  L64DA: LongInt;
  L64DE: LongInt;
  L64E2: LongInt;
  L64E6: LongInt;
  Pad64EA: array[0..7] of Byte;
  L64F2: LongInt;
  Pad64F6: array[0..31] of Byte;
  AICategoryCosts: TAICategoryCostView absolute Pad64F6;
  BuildMenuFormPtr: Pointer;
  Pad651A: array[0..23] of Byte;
  MainScreenFormPtr: Pointer;
  Pad6536: array[0..3] of Byte;
  EventClockStorage: Pointer;
  EventClockWords: TEventClockWordPair absolute EventClockStorage;
  Pad653E: array[0..125] of Byte;
  SabotageActionsPtr: Pointer;
  Pad65C0: array[0..21] of Byte;
  GameCalendar: Pointer;
  FontGlyphColumns: Pointer;
  FontGlyphAdvances: Pointer;
  FontBitmap: Pointer;
  FontCanvasHandle: Word;
  InfoBoxTablesStorage: array[0..19] of Byte;
  InfoBoxTables: TInfoBoxTablePointers absolute InfoBoxTablesStorage;
  InfoBoxFormPtr: Pointer;
  Pad6600: array[0..17] of Byte;
  EndFormPtr: Pointer;
  Pad6616: array[0..9] of Byte;
  CompassFormPtr: PLad22;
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
  B6662: Byte;
  B6663: Byte;
  W6664: Word;
  NewsButtonStripBitmap: Pointer;
  NewsButtonStripCanvasHandleStorage: array[0..1] of Byte;
  NewsAnimationBitmap: Pointer;
  NewsPlaybackStateBytes: array[0..5] of Byte;
  NewsPlaybackStartTickLowWord: Word;
  W6678: Word;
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
  Pad6ED4: array[0..11] of Byte;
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
  { Compatibility view of ending/music storage; its first pointer is opaque. }
{$IFDEF ENGLISH}
  EndingMusicStateView: array[0..25] of Byte absolute AdditionalHighScoreCaptionsPtr;
{$ELSE}
  EndingMusicStateView: array[0..25] of Byte absolute HighScoreCaptionsPtr;
{$ENDIF}
  FinanceMenuFormPtr: PFar22L;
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
  ActorStatusPtr: Pointer;
  ActorLoanRequestFlags: array[0..7] of Byte;
  Pad6F30: array[0..131] of Byte;
  MenuWindowOffset: Word;
  MenuWindowSelector: array[0..1] of Byte;
  MenuMode: Word;
  MenuTextTablePointer: array[0..3] of Byte;
  MenuSelectedIndex: Word;
  MenuEntriesOffset: Word;
  Pad182E: array[0..1] of Byte;
  MenuLastEntryIndex: Word;
  CompactActorFrameTablePtr: Pointer;
  W6FCA: Word;
  W6FCC: Word;
  ToolPreviewStorage: array[0..7] of Byte;
  Slots: PObjectSlotViews;
  Table: PTable22;
  TransitionRowsStorage: array[0..3] of Byte;
  ActorCoordinateFrameTablePtr: Pointer;
  ActorSpriteHalfWidth: Word;
  SpriteHalfHeightStorage: array[0..1] of Byte;
  ActorSpriteMetricsTablePtr: Pointer;
  G6FEE: Word;
  G6FF0: Word;
  PreviewKindStorage: array[0..1] of Byte;
  ActorSlotHighWater: Word;
  PreviewOriginStorage: array[0..3] of Byte;
  ProjectedTileRow: Word;
  ProjectedTileColumn: Word;
  VisibleActorCount: SmallInt;
  VisibleActorsPtr: PCell17;
  Pad7004: array[0..59] of Byte;
  W7040: Word;
  W7042: Word;
  PointerInputStorage: array[0..11] of Byte;
  PointerInput: TPointerInputState absolute PointerInputStorage;
  G7050: Word;
  G7052: Word;
  G7054: Byte;
  G7055: Byte;
  G7056: Word;
  G7058: Word;
  G705A: Word;
  G705C: Word;
  G705E: Word;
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
  SwapP22A: TCell22;
  SwapP22B: TCell22;
  TileAnchorB: array[0..259] of Byte;
  StatusMessagesPtr: Pointer;
  Pad734E: array[0..19] of Byte;
  BuildingCategoryNamesPtr: Pointer;
  BuildingShortNamesPtr: Pointer;
  BuildingLongNamesPtr: Pointer;
  BuildingPricesPtr: Pointer;
  BuildingAttributesPtr: Pointer;
  { ADDRESS: MAIN 0x00227376 }
  UnresolvedBuffer: Pointer;
  { ADDRESS: MAIN 0x0022737A }
  ContextHints: Pointer;


implementation

{$IFDEF ENGLISH}
uses HELP, DATEN, WASNUN, PAUSE, GFX, DATMENU, DARSTELL, HIGHSCOR, SEG15, ANIM, OBJEKT, UEMAP2;
{$ELSE}
uses DATEN, GFX, DATMENU, DARSTELL, HIGHSCOR, SEG15, WASNUN, PAUSE, HELP, ANIM, OBJEKT, UEMAP2;
{$ENDIF}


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
  if (TerrainHeightMap^[VertexX, VertexY] < $14) and (TerrainHeightMap^[VertexX, VertexY] <= $FA - VertexX - 2) and
     (TerrainHeightMap^[VertexX, VertexY] <= VertexY - 2) and (TerrainHeightMap^[VertexX, VertexY] <= VertexX - 2) and
     (TerrainHeightMap^[VertexX, VertexY] <= $FA - VertexY - 2) then
  begin
    RaiseHeightRecursive(VertexX, VertexY);
    RaiseHeightWithinBounds := 0;
  end
  else
    RaiseHeightWithinBounds := 1;
end;
{$F+}

{ ADDRESS: MAIN 0x0016069f }
function RaiseTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
var
  Flag: Word;
  PosY: Word;
  PosX: Word;
  Q: PW22;
  V9: Byte;
  VA: Byte;
  VB: Byte;
  VC: Byte;
  o1: Integer;
  o2: Integer;
{$F-}
{ ADDRESS: MAIN 0x001601f0 }
  function IsRaisedTerrainCellQueued(A0, A1: Byte): Byte;
  var
    i: Word;
    Stopped: Byte;
  begin
    i := 1;
    Stopped := 0;
    while (i <= Q^) and (Stopped = 0) do
    begin
      if (PTEntArr(Q)^[i].F0 = A0) and (PTEntArr(Q)^[i].F1 = A1) then
      begin
        IsRaisedTerrainCellQueued := 1;
        Stopped := 1;
      end
      else
        Inc(i);
    end;
    IsRaisedTerrainCellQueued := Stopped;
  end;
{ ADDRESS: MAIN 0x0016025b }
  procedure EnqueueRaisedTerrainCell(A0, A1: Word);
  type
    TQueue = packed record
      Count: Word;
      Entries: array[1..80] of TEnt2;
    end;
    PQueue = ^TQueue;
  begin
    with PQueue(Q)^ do
    begin
      Inc(Count);
      Entries[Count].F0 := A0;
      Entries[Count].F1 := A1;
    end;
  end;
{ ADDRESS: MAIN 0x001603fa }
  procedure PropagateTerrainRaise(A0, A1: Integer);
{ ADDRESS: MAIN 0x00160291 }
  function ValidateRaiseTerrainCell(A0, A1: Integer): Word;
  var
    Flag2: Word;
  begin
    Flag2 := 0;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[A0, A1] <> $FF then
    begin
      if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[A0, A1] = $C then
      begin
        PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[A0, A1] := $FF;
        L := L + L64F2;
      end
      else
        Flag2 := 1;
    end;
    if Flag2 = 0 then
      if TerrainBaseKindMap^[A0 + X, A1 + Y] >= $0a then
        if TerrainBaseKindMap^[A0 + X, A1 + Y] < $37 then
          Flag2 := 2;
    if Flag2 = 0 then
      if TerrainBaseKindMap^[A0 + X, A1 + Y] >= $37 then
        Flag2 := $10;
    if Flag2 = 0 then
      if PrimaryActorTileStateMap^[A0 + X, A1 + Y] <> $FF then
        Flag2 := $1c;
    if Flag2 <> 0 then
    begin
      PosX := A0 + X;
      PosY := A1 + Y;
    end;
    ValidateRaiseTerrainCell := Flag2;
  end;
  begin
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0, A1);
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0 + 1, A1);
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0, A1 + 1);
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0 + 1, A1 + 1);
    if Flag = 0 then
    begin
      Inc(PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1]);
      V9 := GFX.MinInt32(V9, X + A0);
      VB := GFX.MinInt32(VB, Y + A1);
      VA := GFX.MaxInt32(VA, X + A0);
      VC := GFX.MaxInt32(VC, Y + A1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1] = 1 then
      begin
        L := L + L64DA;
        EnqueueRaisedTerrainCell(A0 + X, A1 + Y);
      end
      else
        L := L + L64DE;
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0 + 1, A1] = 2 then
        PropagateTerrainRaise(A0 + 1, A1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1 + 1] = 2 then
        PropagateTerrainRaise(A0, A1 + 1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0 - 1, A1] = 2 then
        PropagateTerrainRaise(A0 - 1, A1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[A0, A1 - 1] = 2 then
        PropagateTerrainRaise(A0, A1 - 1);
    end;
  end;
{$F+}
begin
  GetMem(Q, $A2);
  Q^ := 0;
  PosX := X;
  PosY := Y;
  Flag := 0;
  L := 0;
  if IsValidMapPoint(X, Y) then
  begin
    if TerrainHeightMap^[X, Y] >= $14 then Flag := 4
    else if TerrainHeightMap^[X, Y] > Pred(Pred(250 - X)) then Flag := 5
    else if TerrainHeightMap^[X, Y] > Pred(Pred(Y)) then Flag := 6
    else if TerrainHeightMap^[X, Y] > Pred(Pred(X)) then Flag := 7
    else if TerrainHeightMap^[X, Y] > Pred(Pred(250 - Y)) then Flag := 8
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if (X + o1 >= 0) and (X + o1 <= 250) and (Y + o2 >= 0)
             and (Y + o2 <= 250) then
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := TerrainHeightMap^[X + o1, Y + o2];
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] :=
              StructureTileKindMap^[X + o1, Y + o2];
          end
          else
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := 0;
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] := $FF;
          end;
      V9 := X;
      VA := X;
      VB := Y;
      VC := Y;
      PropagateTerrainRaise(0, 0);
      if B = 1 then
        if SEG15.GetActorBalance(B) < L then
          Flag := 14;
      if Flag = 0 then
      begin
        for o1 := Integer(MaxInt32(0, X - 20)) to Integer(MinInt32($FA, X + 20)) do
          for o2 := Integer(MaxInt32(0, Y - 20)) to Integer(MinInt32($FA, Y + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1 - X, o2 - Y];
            StructureTileKindMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1 - X, o2 - Y];
            if TerrainHeightMap^[o1, o2] = 1 then
              if IsRaisedTerrainCellQueued(Byte(o1), Byte(o2)) <> 0 then
                SEG15.UpdateCellRegionMembership(Byte(o1), Byte(o2));
          end;
        UpdateTerrainSlopesInRect(V9, VB, VA, VC);
        RedrawMapBetweenPoints(V9, VB, VA + 1, VC + 1);
        RefreshOverviewMapArea(V9, VB, VA + 1, VC + 1, @UEMAP2.POverviewWindowView(OverviewMapFormPtr)^);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
    end;
  end
  else
    Flag := 13;
  if Flag <> 0 then
  begin
    SpawnActorAtPosition(PLong22(@PosX)^, $2a);
    PLong22(@W64BA)^ := PLong22(@PosX)^;
  end;
  RaiseTerrainVertexWithCost := Flag;
  FreeMem(Q, $A2);
end;

{$F-}
{ ADDRESS: MAIN 0x00160e0c }
function RaiseTerrainVertexFree(A0, A1: Integer): Word;
var
  Flag: Word;
  Q: PW22;
  M1: Byte;
  M2: Byte;
  M3: Byte;
  M4: Byte;
  o1: Integer;
  o2: Integer;
{ ADDRESS: MAIN 0x00160ace }
  procedure EnqueueFreeRaisedTerrainCell(A0, A1: Word);
  type
    TQueue = packed record
      Count: Word;
      Entries: array[1..80] of TEnt2;
    end;
    PQueue = ^TQueue;
  begin
    with PQueue(Q)^ do
    begin
      Inc(Count);
      Entries[Count].F0 := A0;
      Entries[Count].F1 := A1;
    end;
  end;
{ ADDRESS: MAIN 0x00160ba3 }
  procedure PropagateFreeTerrainRaise(P1, P2: Integer);
{ ADDRESS: MAIN 0x00160b04 }
  function ValidateFreeRaiseTerrainCell(P1, P2: Integer): Word;
  var
    Flag2: Word;
  begin
    Flag2 := 0;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1, P2] = $C then
      PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1, P2] := $FF;
    if Flag2 = 0 then
      if (TerrainBaseKindMap^[P1 + A0, P2 + A1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0, P2 + A1] <= $5e) then
        Flag2 := $10;
    ValidateFreeRaiseTerrainCell := Flag2;
  end;
  begin
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1, P2);
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1 + 1, P2);
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1, P2 + 1);
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1 + 1, P2 + 1);
    if Flag = 0 then
    begin
      Inc(PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2]);
      M1 := GFX.MinInt32(M1, A0 + P1);
      M3 := GFX.MinInt32(M3, A1 + P2);
      M2 := GFX.MaxInt32(M2, A0 + P1);
      M4 := GFX.MaxInt32(M4, A1 + P2);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] = 1 then
        EnqueueFreeRaisedTerrainCell(P1 + A0, P2 + A1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1 + 1, P2] = 2 then
        PropagateFreeTerrainRaise(P1 + 1, P2);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2 + 1] = 2 then
        PropagateFreeTerrainRaise(P1, P2 + 1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1 - 1, P2] = 2 then
        PropagateFreeTerrainRaise(P1 - 1, P2);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2 - 1] = 2 then
        PropagateFreeTerrainRaise(P1, P2 - 1);
    end;
  end;
begin
  GetMem(Q, $A2);
  Q^ := 0;
  Flag := 0;
  if GFX.IsValidMapPoint(A0, A1) then
  begin
    if TerrainHeightMap^[A0, A1] >= $14 then Flag := 4
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(250 - A0)) then Flag := 5
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(A1)) then Flag := 6
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(A0)) then Flag := 7
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(250 - A1)) then Flag := 8
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if (A0 + o1 >= 0) and (A0 + o1 <= 250) and (A1 + o2 >= 0)
             and (A1 + o2 <= 250) then
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := TerrainHeightMap^[A0 + o1, A1 + o2];
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] :=
              StructureTileKindMap^[A0 + o1, A1 + o2];
          end
          else
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := 0;
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] := $FF;
          end;
      M1 := A0;
      M2 := A0;
      M3 := A1;
      M4 := A1;
      PropagateFreeTerrainRaise(0, 0);
      if Flag = 0 then
      begin
        for o1 := Integer(GFX.MaxInt32(0, A0 - 20)) to Integer(GFX.MinInt32($FA, A0 + 20)) do
          for o2 := Integer(GFX.MaxInt32(0, A1 - 20)) to Integer(GFX.MinInt32($FA, A1 + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1 - A0, o2 - A1];
            StructureTileKindMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1 - A0, o2 - A1];
          end;
        UpdateTerrainSlopesInRect(M1, M3, M2, M4);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
    end;
  end
  else
    Flag := 13;
  RaiseTerrainVertexFree := Flag;
  FreeMem(Q, $A2);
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
function LowerTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
type PLong22 = ^LongInt;
var
  Flag: Word;
  PosY: Word;
  PosX: Word;
  L9: Byte;
  LA: Byte;
  LB: Byte;
  LC: Byte;
  o1: Integer;
  o2: Integer;
{$F-}
{ ADDRESS: MAIN 0x001612c7 }
  procedure PropagateTerrainLower(dx, dy: Integer);
  begin
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx, dy] <> $FF then
    begin
      if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx, dy] = $C then
      begin
        PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx, dy] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X;
        PosY := dy + Y;
      end;
    end;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx + 1, dy] <> $FF then
    begin
      if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx + 1, dy] = $C then
      begin
        PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx + 1, dy] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X + 1;
        PosY := dy + Y;
      end;
    end;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx, dy + 1] <> $FF then
    begin
      if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx, dy + 1] = $C then
      begin
        PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx, dy + 1] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X;
        PosY := dy + Y + 1;
      end;
    end;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx + 1, dy + 1] <> $FF then
    begin
      if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx + 1, dy + 1] = $C then
      begin
        PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[dx + 1, dy + 1] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X + 1;
        PosY := dy + Y + 1;
      end;
    end;
    if Flag = 0 then
    begin
      if TerrainBaseKindMap^[dx + X, dy + Y] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X, dy + Y] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X;
        PosY := dy + Y;
      end
      else if TerrainBaseKindMap^[dx + X + 1, dy + Y] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X + 1, dy + Y] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X + 1;
        PosY := dy + Y;
      end
      else if TerrainBaseKindMap^[dx + X, dy + Y + 1] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X, dy + Y + 1] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X;
        PosY := dy + Y + 1;
      end
      else if TerrainBaseKindMap^[dx + X + 1, dy + Y + 1] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X + 1, dy + Y + 1] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X + 1;
        PosY := dy + Y + 1;
      end;
    end;
    if Flag = 0 then
    begin
      Dec(PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy]);
      L9 := GFX.MinInt32(L9, X + dx);
      LB := GFX.MinInt32(LB, Y + dy);
      LA := GFX.MaxInt32(LA, X + dx);
      LC := GFX.MaxInt32(LC, Y + dy);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy] = 0 then
        L := L + L64E2
      else
        L := L + L64E6;
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx + 1, dy] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx + 1, dy);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy + 1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx, dy + 1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx - 1, dy] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx - 1, dy);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy - 1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx, dy - 1);
    end;
  end;
{$F+}
begin
  PosX := X;
  PosY := Y;
  Flag := 0;
  L := 0;
  if (X >= 0) and (X <= 250) and (Y >= 0) and (Y <= 250) then
  begin
    if TerrainHeightMap^[X, Y] <= 0 then
      Flag := 3
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if GFX.IsValidMapPoint(X + o1, Y + o2) then
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := TerrainHeightMap^[X + o1, Y + o2];
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] :=
              StructureTileKindMap^[X + o1, Y + o2];
          end
          else
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := 0;
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] := $FF;
          end;
      L9 := X;
      LA := X;
      LB := Y;
      LC := Y;
      PropagateTerrainLower(0, 0);
      if B = 1 then
        if SEG15.GetActorBalance(B) < L then
          Flag := 14;
      if Flag = 0 then
      begin
        for o1 := Integer(GFX.MaxInt32(0, X - 20)) to
                  Integer(GFX.MinInt32($FA, X + 20)) do
          for o2 := Integer(GFX.MaxInt32(0, Y - 20)) to
                    Integer(GFX.MinInt32($FA, Y + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1 - X, o2 - Y];
            StructureTileKindMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1 - X, o2 - Y];
          end;
        UpdateTerrainSlopesInRect(L9, LB, LA, LC);
        RedrawMapBetweenPoints(L9, LB, LA + 1, LC + 1);
        RefreshOverviewMapArea(L9, LB, LA + 1, LC + 1, @UEMAP2.POverviewWindowView(OverviewMapFormPtr)^);
        if TerrainHeightMap^[X, Y] = 0 then
          RemoveCellFromRegion(Byte(X), Byte(Y));
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
    end;
  end
  else
    Flag := 3;
  if Flag <> 0 then
  begin
    SpawnActorAtPosition(PLong22(@PosX)^, $2a);
    PLong22(@W64BA)^ := PLong22(@PosX)^;
  end;
  LowerTerrainVertexWithCost := Flag;
end;

{$F-}
{ ADDRESS: MAIN 0x00162053 }
function LowerTerrainVertexFree(A0, A1: Integer): Word;
var
  Flag: Word;
  N1: Byte;
  N2: Byte;
  N3: Byte;
  N4: Byte;
  o1: Integer;
  o2: Integer;
{ ADDRESS: MAIN 0x00161c54 }
  procedure PropagateFreeTerrainLower(P1, P2: Integer);
  begin
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1, P2] = $C then
      PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1, P2] := $FF;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1 + 1, P2] = $C then
      PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1 + 1, P2] := $FF;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1, P2 + 1] = $C then
      PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1, P2 + 1] := $FF;
    if PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1 + 1, P2 + 1] = $C then
      PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[P1 + 1, P2 + 1] := $FF;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0, P2 + A1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0, P2 + A1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0, P2 + A1 + 1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0, P2 + A1 + 1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1 + 1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1 + 1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
    begin
      Dec(PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2]);
      N1 := GFX.MinInt32(N1, A0 + P1);
      N3 := GFX.MinInt32(N3, A1 + P2);
      N2 := GFX.MaxInt32(N2, A0 + P1);
      N4 := GFX.MaxInt32(N4, A1 + P2);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1 + 1, P2] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1 + 1, P2);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2 + 1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1, P2 + 1);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1 - 1, P2] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1 - 1, P2);
      if PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2 - 1] -
         PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1, P2 - 1);
    end;
  end;
begin
  Flag := 0;
  if (A0 >= 0) and (A0 <= 250) and (A1 >= 0) and (A1 <= 250) then
  begin
    if TerrainHeightMap^[A0, A1] <= 0 then
      Flag := 3
    else
    begin
      GetMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      GetMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if GFX.IsValidMapPoint(A0 + o1, A1 + o2) then
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := TerrainHeightMap^[A0 + o1, A1 + o2];
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] :=
              StructureTileKindMap^[A0 + o1, A1 + o2];
          end
          else
          begin
            PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1, o2] := 0;
            PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1, o2] := $FF;
          end;
      N1 := A0;
      N2 := A0;
      N3 := A1;
      N4 := A1;
      PropagateFreeTerrainLower(0, 0);
      if Flag = 0 then
      begin
        for o1 := Integer(GFX.MaxInt32(0, A0 - 20)) to Integer(GFX.MinInt32($FA, A0 + 20)) do
          for o2 := Integer(GFX.MaxInt32(0, A1 - 20)) to Integer(GFX.MinInt32($FA, A1 + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditHeightSlot])^.Cells[o1 - A0, o2 - A1];
            StructureTileKindMap^[o1, o2] :=
              PMask20(MapWorkspacePointers[TerrainEditStructureSlot])^.Cells[o1 - A0, o2 - A1];
          end;
        UpdateTerrainSlopesInRect(N1, N3, N2, N4);
      end;
      FreeMem(MapWorkspacePointers[TerrainEditHeightSlot], $691);
      FreeMem(MapWorkspacePointers[TerrainEditStructureSlot], $691);
    end;
  end
  else
    Flag := 3;
  LowerTerrainVertexFree := Flag;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001629c0 }
procedure RebuildLandRegions;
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
  { Nested helpers: discovery entries 22:0x239A / 22DD / 233B,
    pushed-BP static-link protocol (round 675). This whole procedure is the
    middle frame of RebuildLandRegions (round 680): Count and S1..S3 resolve through
    the static link instead of a parameter. }
{ ADDRESS: MAIN 0x001622dd }
  procedure PushState(NextStep: Byte);
  begin
    PBytes22(PendingTileXs)^[PendingCount] := TileX;
    PBytes22(PendingTileYs)^[PendingCount] := TileY;
    PBytes22(PendingSteps)^[PendingCount] := NextStep;
    Inc(PendingCount);
  end;
{ ADDRESS: MAIN 0x0016233b }
  procedure PopState;
  begin
    Dec(PendingCount);
    TileX := PBytes22(PendingTileXs)^[PendingCount];
    TileY := PBytes22(PendingTileYs)^[PendingCount];
    ResumeStep := PBytes22(PendingSteps)^[PendingCount];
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
        if (TerrainHeightMap^[TileX, TileY - 1] > 0) and (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(TileX, TileY - 1);
        end
        else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TerrainHeightMap^[TileX + 1, TileY - 1] > 0)
          and (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(TileX + 1, TileY - 1);
        end
        else
          ResumeStep := 2;
      end
      else
      begin
        if (TerrainHeightMap^[TileX, TileY - 1] > 0) and (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(TileX, TileY - 1);
        end
        else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TerrainHeightMap^[TileX - 1, TileY - 1] > 0)
          and (TileRegionIdHalfMap^[TileX div 2, TileY - 1] = $FFFF) then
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
        if (TerrainHeightMap^[TileX, TileY + 1] > 0) and (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(TileX, TileY + 1);
        end
        else if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TerrainHeightMap^[TileX + 1, TileY + 1] > 0)
          and (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(TileX + 1, TileY + 1);
        end
        else
          ResumeStep := 3;
      end
      else
      begin
        if (TerrainHeightMap^[TileX, TileY + 1] > 0) and (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(TileX, TileY + 1);
        end
        else if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TerrainHeightMap^[TileX - 1, TileY + 1] > 0)
          and (TileRegionIdHalfMap^[TileX div 2, TileY + 1] = $FFFF) then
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
        if (TerrainHeightMap^[TileX - 1, TileY] > 0) and (TileRegionIdHalfMap^[TileX div 2 - 1, TileY] = $FFFF) then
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
          and (TileRegionIdHalfMap^[TileX div 2 - 1, TileY] = $FFFF) then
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
          and (TileRegionIdHalfMap^[TileX div 2 + 1, TileY] = $FFFF) then
        begin
          PushState(5);
          SetCell(TileX + 2, TileY);
        end
        else
          ResumeStep := 5;
      end
      else
      begin
        if (TerrainHeightMap^[TileX + 1, TileY] > 0) and (TileRegionIdHalfMap^[TileX div 2 + 1, TileY] = $FFFF) then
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
  GetMem(PendingTileXs, $88B9);
  GetMem(PendingTileYs, $88B9);
  GetMem(PendingSteps, $88B9);
  NextRegionId := 1;
  for ScanRow := 0 to 250 do
    for ScanColumn := 0 to 125 do
      TileRegionIdHalfMap^[ScanColumn, ScanRow] := $FFFF;
  for ScanRow := 0 to 250 do
    for ScanColumn := 0 to 250 do
      if ScanColumn mod 2 = 0 then
      begin
        if (TerrainHeightMap^[ScanColumn, ScanRow] = 0) and (TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] = $FFFF) then
          TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] := 0;
        if (TerrainHeightMap^[ScanColumn, ScanRow] > 0) and (TileRegionIdHalfMap^[ScanColumn div 2, ScanRow] = $FFFF) then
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
  FreeMem(PendingTileXs, $88B9);
  FreeMem(PendingTileYs, $88B9);
  FreeMem(PendingSteps, $88B9);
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
    EditResult := 22;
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
    EditResult := 22;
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
      TerrainSlopeKindMap^[Col, Row] := $10;
      StructureTileKindMap^[Col, Row] := $ff;
      TerrainBaseKindMap^[Col, Row] := 2;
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
      CoarseMapValues^[Col, Row] := $7f;
end;
{$F+}

{ ADDRESS: MAIN 0x00163199 }
procedure RefreshTerrainTile(X, Y: Byte);
begin
  if GFX.IsValidMapPoint(X, Y) then
  begin
    if StructureTileKindMap^[X, Y] = $FF then
    begin
      case GetMinCellHeight(X, Y) of
        0: TerrainBaseKindMap^[X, Y] := 2;
        1:
          if GetMaxCellHeight(X, Y) >= 3 then
          begin
            TerrainBaseKindMap^[X, Y] := 4;
            TileVisualVariantMap^[X, Y] := 1;
          end
          else
            TerrainBaseKindMap^[X, Y] := 0;
        2:
          if GetMaxCellHeight(X, Y) >= 3 then
          begin
            TerrainBaseKindMap^[X, Y] := 4;
            TileVisualVariantMap^[X, Y] := 0;
          end
          else
            TerrainBaseKindMap^[X, Y] := 0;
      else
        TerrainBaseKindMap^[X, Y] := 1;
      end;
      if TerrainBaseKindMap^[X, Y] <> 4 then
      begin
        if TileVisualVariantMap^[X, Y] >=
          Integer(PFar4Arr22(Tbl54E6)^[TerrainSlopeTableOffsets[TerrainBaseKindMap^[X, Y]] + TerrainSlopeKindMap^[X,
    Y]].Lo) then
          TileVisualVariantMap^[X, Y] := 0;
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x001633bc }
procedure UpdateTerrainSlopesInRect(FirstTileX, FirstTileY, LastTileX, LastTileY: Byte);
const
  LastSupportedSlopeKind = 18;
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
          while not ((TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][0] = TerrainHeightMap^[TileX,
    TileY - 1]) and
            (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][1] = TerrainHeightMap^[TileX - 1, TileY -
    1]) and
            (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][2] = TerrainHeightMap^[TileX - 1, TileY]))
    and (SlopeKind <= LastSupportedSlopeKind) do
            Inc(SlopeKind);
          if SlopeKind > LastSupportedSlopeKind then
            TerrainSlopeKindMap^[TileX, TileY] := SlopeKind
          else
            TerrainSlopeKindMap^[TileX, TileY] := SlopeKind;
          if TerrainBaseKindMap^[TileX, TileY] < $0a then
            RefreshTerrainTile(Byte(TileX), Byte(TileY));
        end;
    end;
end;

{$F-}
{ ADDRESS: MAIN 0x0016354c }
procedure UpdateAllTerrainSlopes;
const
  LastSupportedSlopeKind = 18;
  LastInteriorTileIndex = 249;
var
  SlopeKind: Byte;
  TileX: Byte;
  TileY: Byte;
begin
  for TileY := 1 to LastInteriorTileIndex do
    for TileX := 1 to LastInteriorTileIndex do
      if GetMaxCellHeight(TileX, TileY) = 0 then
      begin
        TerrainSlopeKindMap^[TileX, TileY] := $10;
        TerrainBaseKindMap^[TileX, TileY] := 2;
      end
      else
      begin
        SlopeKind := 0;
          while not ((TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][0] = TerrainHeightMap^[TileX,
    TileY - 1]) and
            (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][1] = TerrainHeightMap^[TileX - 1, TileY -
    1]) and
            (TerrainHeightMap^[TileX, TileY] + SlopeCornerHeightDeltas[SlopeKind][2] = TerrainHeightMap^[TileX - 1, TileY]))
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
procedure SwapMapCells(var FirstCell, SecondCell: TCell22);
var
  SavedCell: TCell22;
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
        SwapMapCells(TCell22(EdgeStart), TCell22(EdgeEnd));
      Numerator := EdgeEnd.X - EdgeStart.X;
      Slope := Numerator / (EdgeEnd.Y - EdgeStart.Y);
      CrossAxis := EdgeStart.X;
      PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[EdgeStart.X, EdgeStart.Y] := 1;
      for AxisIndex := EdgeStart.Y + 1 to EdgeEnd.Y do
      begin
        CrossAxis := CrossAxis + Slope;
        PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[Round(CrossAxis), AxisIndex] := 1;
      end;
    end
    else
    begin
      if EdgeStart.X > EdgeEnd.X then
        SwapMapCells(TCell22(EdgeStart), TCell22(EdgeEnd));
      Numerator := EdgeEnd.Y - EdgeStart.Y;
      Slope := Numerator / (EdgeEnd.X - EdgeStart.X);
      CrossAxis := EdgeStart.Y;
      PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[EdgeStart.X, EdgeStart.Y] := 1;
      for AxisIndex := EdgeStart.X + 1 to EdgeEnd.X do
      begin
        CrossAxis := CrossAxis + Slope;
        PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[AxisIndex, Round(CrossAxis)] := 1;
      end;
    end;
  end;
begin
  Radius := GFX.MinInt32(Radius, PolygonRadiusLimit);
  if (CenterX > Radius) and (CenterY > Radius) and (LastTerrainIndex - Radius > CenterX) and (LastTerrainIndex - Radius >
    CenterY) then
  begin
    for OffsetX := -Radius to Radius do
      for OffsetY := -Radius to Radius do
      begin
        PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] := 0;
        PTGridM50W22(MapWorkspacePointers[TerrainPolygonBackupSlot])^[OffsetX, OffsetY] := TerrainHeightMap^[OffsetX +
    CenterX, OffsetY + CenterY];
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
      while (PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] = 0) and (OffsetX <= Radius) do
        Inc(OffsetX);
      if OffsetX < Radius then
      begin
        FirstEdgeX := OffsetX;
        OffsetX := Radius;
        while (PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] = 0) and (OffsetX > FirstEdgeX) do
          Dec(OffsetX);
        LastEdgeX := OffsetX;
        for OffsetX := FirstEdgeX to LastEdgeX do
            PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] := 1;
      end;
    end;
    for OffsetX := -Radius to Radius do
      for OffsetY := -Radius to Radius do
        repeat
        until (Integer(PTGridM50W22(MapWorkspacePointers[TerrainPolygonMaskSlot])^[OffsetX, OffsetY] +
                 PTGridM50W22(MapWorkspacePointers[TerrainPolygonBackupSlot])^[OffsetX, OffsetY]) <=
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
  PolygonRadiusLimit := MinInt32($27, PolygonRadiusLimit);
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
    ScatterTerrainPolygonsInCircle(Random(200) + $19, Random(200) + $19,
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
    GraphicIndex := $ff;
    case IncomingDirection of
      0:
        begin
          case OutgoingDirection of
            0:
              begin
                case SlopeKind of
                  $10:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := 4;
                          end;
                        1:
                          begin
                            GraphicIndex := 5;
                          end;
                      end;
                    end;
                  3:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := $19;
                          end;
                        1:
                          begin
                            GraphicIndex := $1a;
                          end;
                        4:
                          begin
                            GraphicIndex := $1b;
                          end;
                        2:
                          begin
                            GraphicIndex := $1f;
                          end;
                      end;
                    end;
                end;
              end;
            1:
              begin
                case BaseKind of
                  0:
                    begin
                      GraphicIndex := $c;
                    end;
                  1:
                    begin
                      GraphicIndex := $d;
                    end;
                end;
              end;
            3:
              begin
                case BaseKind of
                  0:
                    begin
                      GraphicIndex := $a;
                    end;
                  1:
                    begin
                      GraphicIndex := $b;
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
                  0:
                    begin
                      GraphicIndex := 8;
                    end;
                  1:
                    begin
                      GraphicIndex := 9;
                    end;
                end;
              end;
            1:
              begin
                case SlopeKind of
                  $10:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := 6;
                          end;
                        1:
                          begin
                            GraphicIndex := 7;
                          end;
                      end;
                    end;
                  0:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := $10;
                          end;
                        1:
                          begin
                            GraphicIndex := $11;
                          end;
                        4:
                          begin
                            GraphicIndex := $12;
                          end;
                        2:
                          begin
                            GraphicIndex := $1c;
                          end;
                      end;
                    end;
                end;
              end;
            2:
              begin
                case BaseKind of
                  0:
                    begin
                      GraphicIndex := $a;
                    end;
                  1:
                    begin
                      GraphicIndex := $b;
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
                  0:
                    begin
                      GraphicIndex := $e;
                    end;
                  1:
                    begin
                      GraphicIndex := $f;
                    end;
                end;
              end;
            2:
              begin
                case SlopeKind of
                  $10:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := 4;
                          end;
                        1:
                          begin
                            GraphicIndex := 5;
                          end;
                      end;
                    end;
                  1:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := $13;
                          end;
                        1:
                          begin
                            GraphicIndex := $14;
                          end;
                        4:
                          begin
                            GraphicIndex := $15;
                          end;
                        2:
                          begin
                            GraphicIndex := $1d;
                          end;
                      end;
                    end;
                end;
              end;
            3:
              begin
                case BaseKind of
                  0:
                    begin
                      GraphicIndex := 8;
                    end;
                  1:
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
                  0:
                    begin
                      GraphicIndex := $e;
                    end;
                  1:
                    begin
                      GraphicIndex := $f;
                    end;
                end;
              end;
            2:
              begin
                case BaseKind of
                  0:
                    begin
                      GraphicIndex := $c;
                    end;
                  1:
                    begin
                      GraphicIndex := $d;
                    end;
                end;
              end;
            3:
              begin
                case SlopeKind of
                  $10:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := 6;
                          end;
                        1:
                          begin
                            GraphicIndex := 7;
                          end;
                      end;
                    end;
                  2:
                    begin
                      case BaseKind of
                        0:
                          begin
                            GraphicIndex := $16;
                          end;
                        1:
                          begin
                            GraphicIndex := $17;
                          end;
                        4:
                          begin
                            GraphicIndex := $18;
                          end;
                        2:
                          begin
                            GraphicIndex := $1e;
                          end;
                      end;
                    end;
                end;
              end;
          end;
        end;
    end;
  { 40 leaves, 28 distinct values }
  if GraphicIndex <> $ff then
  begin
    StructureTileKindMap^[TileX, TileY] := $ff;
    TerrainBaseKindMap^[TileX, TileY] := GraphicIndex + $37;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164506 }
function ChooseRiverSourceCandidate(var SourceCell: TCell22): Boolean;
const
  SourceSearchLimit = 1500;
  LastInteriorTileIndex = 249;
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
procedure StepCellInCardinalDirection(Cell: PCell22; Direction: Byte);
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
function FlattenRiverSourcePair(SourceCell, AdjacentCell: TCell22; UnusedDirection: Byte): Word;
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
function PlaceRiverSourcePair(var RiverCell: TCell22; var Direction: Byte): Word;
var
  AdjacentCell: TCell22;
begin
  Direction := Random(4);
  AdjacentCell := RiverCell;
  StepCellInCardinalDirection(@AdjacentCell, Direction);
  if FlattenRiverSourcePair(RiverCell, AdjacentCell, Direction) = 0 then
  begin
    StructureTileKindMap^[RiverCell.X, RiverCell.Y] := $FF;
    StructureTileKindMap^[AdjacentCell.X, AdjacentCell.Y] := $FF;
    TerrainBaseKindMap^[RiverCell.X, RiverCell.Y] := Direction * 2 + $57;
    TerrainBaseKindMap^[AdjacentCell.X, AdjacentCell.Y] := Direction * 2 + $58;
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
function SumCellCornerHeights(X, Y: Integer): Word;
begin
  SumCellCornerHeights := TerrainHeightMap^[X, Y] + TerrainHeightMap^[X, Y - 1] + TerrainHeightMap^[X - 1, Y] +
    TerrainHeightMap^[X - 1, Y - 1];
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164786 }
function HasAdjacentRiverTile(TileX, TileY: Integer): Boolean;
const
  AdjacentThreshold = $37;
begin
  if (TerrainBaseKindMap^[TileX - 1][TileY] >= AdjacentThreshold) or
     (TerrainBaseKindMap^[TileX + 1][TileY] >= AdjacentThreshold) or
     (TerrainBaseKindMap^[TileX][TileY - 1] >= AdjacentThreshold) or
     (TerrainBaseKindMap^[TileX][TileY + 1] >= AdjacentThreshold) then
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
  if TerrainBaseKindMap^[TileX - 1, TileY] >= $37 then Inc(AdjacentCount);
  if TerrainBaseKindMap^[TileX, TileY - 1] >= $37 then Inc(AdjacentCount);
  if TerrainBaseKindMap^[TileX + 1, TileY] >= $37 then Inc(AdjacentCount);
  if TerrainBaseKindMap^[TileX, TileY + 1] >= $37 then Inc(AdjacentCount);
  CountAdjacentRiverTiles := AdjacentCount;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001648d7 }
function ChooseRiverDirectionByHeight(TileY, TileX: Integer; IncomingDirection: Byte): Byte;
const
  LastInteriorTileIndex = 249;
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
    if (CandidateX >= 1) and (CandidateY >= 1) and (CandidateX <= LastInteriorTileIndex) and (CandidateY <=
    LastInteriorTileIndex) then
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
function AdvanceRiverOneTile(var RiverCell: TCell22; var IncomingDirection: Byte): Word;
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
procedure EraseFailedRiver(RiverCell: TCell22; Direction: Byte);
var
  EraseResult: Word;
{ ADDRESS: MAIN 0x00164c06 }
  function StepToAdjacentRiverTileForErasure(var CurrentCell: TCell22): Word;
  begin
    StepToAdjacentRiverTileForErasure := 0;
    if TerrainBaseKindMap^[CurrentCell.X, CurrentCell.Y - 1] >= $37 then
      Dec(CurrentCell.Y)
    else if TerrainBaseKindMap^[CurrentCell.X - 1, CurrentCell.Y] >= $37 then
      Dec(CurrentCell.X)
    else if TerrainBaseKindMap^[CurrentCell.X, CurrentCell.Y + 1] >= $37 then
      Inc(CurrentCell.Y)
    else if TerrainBaseKindMap^[CurrentCell.X + 1, CurrentCell.Y] >= $37 then
      Inc(CurrentCell.X)
    else
      StepToAdjacentRiverTileForErasure := 1;
  end;
begin
  StepCellInCardinalDirection(@RiverCell, GetOppositeCardinalDirection(Direction));
  if TerrainBaseKindMap^[RiverCell.X, RiverCell.Y] >= $37 then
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
  RiverCell: TCell22;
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
procedure PopulateTerrainVariantsAndKind12;
var
  Col, Row: Byte;
begin
  for Row := 1 to $F9 do
    for Col := 1 to $F9 do
    begin
      if (TerrainBaseKindMap^[Col, Row] = 1) or (TerrainBaseKindMap^[Col, Row] = 0) or
         (TerrainBaseKindMap^[Col, Row] = 4) then
      begin
        if TerrainBaseKindMap^[Col, Row] <> 4 then
        begin
          if TerrainSlopeKindMap^[Col, Row] = $10 then
            case Random(6) of
              0..2: TileVisualVariantMap^[Col, Row] := 0;
              3: TileVisualVariantMap^[Col, Row] := 1;
              4: TileVisualVariantMap^[Col, Row] := 2;
              5: TileVisualVariantMap^[Col, Row] := 3;
            end
          else
            TileVisualVariantMap^[Col, Row] := Random(2);
        end;
      if StructureTileKindMap^[Col, Row] = $FF then
        if Random(100) < DATEN.InitialKind12Chance then
        begin
          StructureTileKindMap^[Col, Row] := $0C;
          TileVisualVariantMap^[Col, Row] := Byte(Integer(TileVisualVariantMap^[Col, Row] *
            PSel16(Sel10Board)^[12].W0C) + Random(PW22(@PSel16(Sel10Board)^[12].F0)^));
        end;
      end;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164fd1 }
procedure SmoothTerrainHeights;
const
  LastInteriorTileIndex = 249;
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
var
  i1: Byte;
  i2: Byte;
{ ADDRESS: MAIN 0x0016517b }
  procedure ApplyInitialCoarseCellEffects(A0, A1: Byte);
  begin
    if TerrainBaseKindMap^[A0, A1] >= $37 then
      GFX.ScaleCoarseMapAtPoint(A0, A1, $70);
    if TerrainBaseKindMap^[A0, A1] = 2 then
      if TerrainSlopeKindMap^[A0, A1] <> $10 then
        GFX.ScaleCoarseMapAtPoint(A0, A1, $6C);
    if TerrainBaseKindMap^[A0, A1] = 0 then
      if TerrainHeightMap^[A0, A1] <= 1 then
        GFX.ScaleCoarseMapAtPoint(A0, A1, $65);
    if StructureTileKindMap^[A0, A1] <> $FF then
      GFX.ApplyTileCoarseMapEffect(A0, A1, StructureTileKindMap^[A0, A1], 0);
  end;
begin
  for i1 := 0 to 250 do
    for i2 := 0 to 250 do
      ApplyInitialCoarseCellEffects(i1, i2);
end;
{$F+}

{ ADDRESS: MAIN 0x001652d4 }
procedure InitializeMapTerrain;
begin
  if (PTRec6456(BackgroundFormPtr)^.B190 <> 0) or (PTRec6456(BackgroundFormPtr)^.B191 <> 0) then
  begin
    WASNUN.ShowProgressMessage(3, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    ResetMapLayers;
    WASNUN.UpdateProgressPercent($64, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
  end
  else
  begin
    WASNUN.ShowProgressMessage(1, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    ResetMapLayers;
    WASNUN.UpdateProgressPercent(5, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    GetMem(MapWorkspacePointers[TerrainPolygonMaskSlot], $4FB2);
    GetMem(MapWorkspacePointers[TerrainPolygonBackupSlot], $4FB2);
    case TerrainGeneratorMode of
      0: GenerateClosedPathTerrain;
      1: GenerateScatteredTerrain($14);
      2: GenerateCentralTerrain;
    end;
    FreeMem(MapWorkspacePointers[TerrainPolygonMaskSlot], $4FB2);
    FreeMem(MapWorkspacePointers[TerrainPolygonBackupSlot], $4FB2);
    WASNUN.UpdateProgressPercent($1a, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    SmoothTerrainHeights;
    WASNUN.UpdateProgressPercent($20, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    UpdateAllTerrainSlopes;
    WASNUN.UpdateProgressPercent($30, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    PopulateTerrainVariantsAndKind12;
    WASNUN.UpdateProgressPercent($33, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    GenerateRivers(GeneratedRiverCount);
    WASNUN.UpdateProgressPercent($46, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    RebuildLandRegions;
    WASNUN.UpdateProgressPercent($4a, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
    ApplyInitialCoarseMapEffects;
    WASNUN.UpdateProgressPercent($64, @DATMENU.PRec8(MapWorkspacePointers[TerrainProgressSlot])^);
  end;
end;

{ ADDRESS: MAIN 0x001653fe }
function TryLevelTerrainEdge(Y, X: Integer; Direction, Actor: Byte): Byte;
var
  FirstPoint, SecondPoint: SEG15.TConstructionPoint;
  BaseHeight: Byte;
  Cost: LongInt;
  Outcome: Byte;
  InputPoint: SEG15.TConstructionPoint absolute X;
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
type
  PMapDataRoot = ^string;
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
  GetMem(MapWorkspacePointers[ScatterOddsSlot], 50);
  GetMem(MapWorkspacePointers[ScatterRadiusSlot], 50);
  GetMem(MapWorkspacePointers[CentralRadiusSlot], 50);
  GetMem(MapWorkspacePointers[CentralOddsSlot], 50);
  GetMem(MapWorkspacePointers[OffsetCentralOddsSlot], 50);
  GetMem(MapWorkspacePointers[PrimaryPolygonCountSlot], 50);
  GetMem(MapWorkspacePointers[SecondaryPolygonCountSlot], 50);
  GetMem(MapWorkspacePointers[PrimaryPolygonRadiusSlot], 50);
  GetMem(MapWorkspacePointers[SecondaryPolygonRadiusSlot], 50);
  GetMem(MapWorkspacePointers[PrimaryPolygonJitterSlot], 50);
  GetMem(MapWorkspacePointers[SecondaryPolygonJitterSlot], 50);
  LoadMapDataGrids;
end;

{ ADDRESS: MAIN 0x0016582a }
procedure ReleaseMapDataGrids;
begin
  FreeMem(MapWorkspacePointers[ScatterOddsSlot], 50);
  FreeMem(MapWorkspacePointers[ScatterRadiusSlot], 50);
  FreeMem(MapWorkspacePointers[CentralRadiusSlot], 50);
  FreeMem(MapWorkspacePointers[CentralOddsSlot], 50);
  FreeMem(MapWorkspacePointers[OffsetCentralOddsSlot], 50);
  FreeMem(MapWorkspacePointers[PrimaryPolygonCountSlot], 50);
  FreeMem(MapWorkspacePointers[SecondaryPolygonCountSlot], 50);
  FreeMem(MapWorkspacePointers[PrimaryPolygonRadiusSlot], 50);
  FreeMem(MapWorkspacePointers[SecondaryPolygonRadiusSlot], 50);
  FreeMem(MapWorkspacePointers[PrimaryPolygonJitterSlot], 50);
  FreeMem(MapWorkspacePointers[SecondaryPolygonJitterSlot], 50);
end;
end.
