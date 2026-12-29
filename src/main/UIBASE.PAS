unit UIBASE;
{ Pascal reconstruction of German code segment 24 (7430 bytes).
  Role: shared bitmap controls and input dispatch.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics;

const
{$IFDEF WIN32}
  { Four wider coordinates and a four-byte virtual method table pointer. }
  ControlExtraBytes = 10;
{$ELSE}
  ControlExtraBytes = 0;
{$ENDIF}
  ContextHintCount = 35;
  ControlButtonBytes = 278 + ControlExtraBytes;
  VkGermanUUmlaut = 186;
  VkOemPlus = 187;
  VkOemMinus = 189;
  VkGermanOUmlaut = 192;
  VkGermanSharpS = 219;
  VkGermanAUmlaut = 222;

type
  TWindowDragState = packed record
    Active: Byte;
    OriginX, OriginY, CurrentX, CurrentY, SavedHeight: Integer;
    Latched: Byte;
  end;
  TRegionStatisticsRow = packed record
    Total: LongInt;
    Bands: array[0..9] of LongInt;
  end;
  PRegionStatisticsRow = ^TRegionStatisticsRow;
  TRegionStatistics = packed record
    case Boolean of
      False: (Total: LongInt; Bands: array[0..9] of LongInt;
        CategoryRows: array[0..2] of TRegionStatisticsRow; CategoryValues: array[3..9] of LongInt);
      True: (Groups: array[-1..2] of TRegionStatisticsRow; Details: array[3..9] of LongInt);
  end;
  PRegionStatistics = ^TRegionStatistics;
  TGlobalStatistics = packed record
    ClassNineOrTenRegionCount: Word;
    CapacityBoard, GuestBoard: TRegionStatistics;
    WaveValue: Byte;
  end;
  PGlobalStatistics = ^TGlobalStatistics;
  PRegionChildCoordinatesView = ^TRegionChildCoordinatesView;
  TRegionChildCoordinatesView = packed record
    StructureKind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (X, Y: Word; Condition: Byte; Next: PRegionChildCoordinatesView);
      1: (SignedX, SignedY: SmallInt);
      2: (PackedPosition: LongInt);
  end;
  TRegionTilePoint = packed record
    TileX, TileY: SmallInt;
  end;
  PLodgingNode = ^TLodgingNode;
  TLodgingNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (TileX, TileY: SmallInt; Condition: Byte; Next: PLodgingNode;
          RequestedQuantity: LongInt;
          OccupiedGuests: SmallInt;
          Fee: LongInt;
          ValueRatioScore: Byte;
          TilePositions: array[1..5] of LongInt;
          TileCount: Byte);
      1: (UnsignedX, UnsignedY: Word;
          ConditionUnsigned: Byte;
          NextUnsigned: PLodgingNode;
          RequestedQuantityUnsigned: LongInt;
          UnsignedOccupiedGuests: Word;
          FeeUnsigned: LongInt;
          ValueRatioScoreUnsigned: Byte;
          TileCoordinates: array[1..5] of TRegionTilePoint);
      2: (PackedPosition: LongInt);
  end;
  PFacilityNode = ^TFacilityNode;
  TFacilityNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (TileX, TileY: SmallInt; Condition: Byte; Next: PFacilityNode;
          AllocatedQuantity, RequestedQuantity: LongInt;
          ValueBand, AllocatedPercent: Byte;
          Price: LongInt;
          ValueRatioScore: Byte);
      1: (UnsignedX, UnsignedY: Word);
      2: (PackedPosition: LongInt);
  end;
  PPlacementNode = ^TPlacementNode;
  TPlacementNode = packed record
    UnreadPrefixByte: Byte;
    case Boolean of
      False:
        (CellX, CellY: SmallInt;
          case Boolean of
            False: (TicksRemaining: Word; Kind, CategoryIndex: Byte; Next: PPlacementNode);
            True: (SignedTicksRemaining: SmallInt; ReservedKind: Byte; SignedCategoryIndex: ShortInt));
      True: (PackedPosition: LongInt);
  end;
  PRegionChildReference = ^TRegionChildReference;
  TRegionChildReference = packed record
    case Byte of
      0: (Child: PRegionChildCoordinatesView; Next: PRegionChildReference);
      1: (LodgingNode: PLodgingNode);
      2: (FacilityNode: PFacilityNode);
  end;
  PRegionState = ^TRegionState;
  TRegionState = packed record
    RegionId: SmallInt;
    ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent: Byte;
    BandCompositePercents: array[0..9] of Byte;
    WeightedMeanPercent: Byte;
    BandScoreInputs: array[0..9] of Byte;
    RequestedTotal, AllowedTotal: LongInt;
    case Boolean of
      False:
        (CapacityBoard: TRegionStatistics;
          GuestBoard: TRegionStatistics;
          DemandBoard: TRegionStatistics;
          AllocatedDemandBoard: TRegionStatistics;
          LandTileCount, PalmAndFootprintCount, SecondaryRegionCount: Word;
          LodgingReferences: PRegionChildReference;
          FacilityReferences: PRegionChildReference;
          Next: PRegionState);
      True:
        (Boards: array[0..3] of TRegionStatistics);
  end;
const
  LodgingNodeBytes = 44;
  FacilityNodeBytes = 27;
  PlacementNodeBytes = 13;
  GlobalStatisticsSizeCheck = 1 div Ord(SizeOf(TGlobalStatistics) = 411);
  LodgingNodeSizeCheck = 1 div Ord(SizeOf(TLodgingNode) = LodgingNodeBytes);
  FacilityNodeSizeCheck = 1 div Ord(SizeOf(TFacilityNode) = FacilityNodeBytes);
  PlacementNodeSizeCheck = 1 div Ord(SizeOf(TPlacementNode) = PlacementNodeBytes);
  RegionStateSizeCheck = 1 div Ord(SizeOf(TRegionState) = 868);
type
  TByteBuffer = array[0..255] of Byte;
  PByteBuffer = ^TByteBuffer;
  TCoordinateQueue = packed record
    Values: PByteBuffer;
    XCoordinates: PByteBuffer;
    YCoordinates: PByteBuffer;
  end;
  THighScoreEntry = packed record
    EntryLabelText, RecordedDateText: string[20];
    RatingScore: LongInt;
    NetWorthText: string[20];
  end;
{$IFDEF EXPANDED}
  TLegacyHighScoreTable = array[0..9, 0..6] of THighScoreEntry;
  PLegacyHighScoreTable = ^TLegacyHighScoreTable;
  TAdditionalHighScoreCaptions = array[0..5] of string;
  PAdditionalHighScoreCaptions = ^TAdditionalHighScoreCaptions;
  THighScoreTable = array[0..9, 0..13] of THighScoreEntry;
{$ELSE}
  THighScoreTable = array[0..9, 0..6] of THighScoreEntry;
{$ENDIF}
  PHighScoreTable = ^THighScoreTable;
  TScoreCaptionRows = array[0..15] of string;
  PScoreCaptionRows = ^TScoreCaptionRows;
  PMapFileNameNode = ^TMapFileNameNode;
  TMapFileNameNode = packed record
    Text: string[255];
    Next: PMapFileNameNode;
  end;
  TSabotageDetailLabels = array[0..1] of string[20];
  PSabotageDetailLabels = ^TSabotageDetailLabels;
  TInfoBoxButton = packed record
    Left, Width, Height: Integer;
    Text: string[30];
    ReleasedBitmapIndex, PressedBitmapIndex: ShortInt;
    Visible, Pressed: Byte;
    Top: Integer;
  end;
  TInfoBoxButtonTable = array[0..8] of TInfoBoxButton;
  PInfoBoxButtonTable = ^TInfoBoxButtonTable;
  TInfoGroupLayout = packed record
    MinimumWindowWidth, HeightAdvance: Integer;
    HasHeader: Byte;
    Text: string[50];
    HeaderLeft, HeaderWidth: Integer;
    HasFooter: Byte;
    FooterLeft, FooterWidth: Integer;
  end;
  TInfoGroupLayouts = array[0..7] of TInfoGroupLayout;
  PInfoGroupLayouts = ^TInfoGroupLayouts;
  TInfoBoxCategoryTable = array[0..10] of string[25];
  PInfoBoxCategoryTable = ^TInfoBoxCategoryTable;
  TInfoBoxGroupButtonMaskTable = array[0..7, 0..8] of Byte;
  PInfoBoxGroupButtonFlags = ^TInfoBoxGroupButtonMaskTable;
  TInfoBoxModeGroupMaskTable = array[0..14, 0..7] of Byte;
  PInfoBoxModeGroupFlags = ^TInfoBoxModeGroupMaskTable;
  TInfoBoxTableView = packed record
    GroupLayouts: PInfoGroupLayouts;
    Buttons: PInfoBoxButtonTable;
    GroupButtonMasks: PInfoBoxGroupButtonFlags;
    ModeGroupMasks: PInfoBoxModeGroupFlags;
    CategoryNames: PInfoBoxCategoryTable;
  end;
  TBuildCoordinate = packed record
    X, Y: SmallInt;
  end;
  TActorByteTable = array[2..384] of Byte;
  PActorByteTable = ^TActorByteTable;
  TActorWordTable = array[2..8] of Word;
  PActorWordTable = ^TActorWordTable;
  TBuildStepCounters = packed record
    case Byte of
      0: (UnreadPrefix: array[0..1] of Byte;
          SeedAttempts: Byte;
          UnreadAfterSeedAttempts: Byte;
          ConstructionAttempts: Byte;
          UnreadBeforeIslandFailures: array[0..2] of Byte;
          IslandSearchFailures: Byte;
          UnreadBeforeRoadSearchAttempts: Byte;
          RoadPointSearchAttempts: Byte;
          UnreadSuffix: Byte);
      1: (Bytes: array[0..11] of Byte);
  end;
  TActorBuildStepCounters = array[2..257] of TBuildStepCounters;
  PActorBuildStepCounters = ^TActorBuildStepCounters;
  TPlayerCoordinateQueues = array[2..8] of TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  TBuildingChoiceBucket = packed record
    Count: Byte;
    Items: array[1..40] of Byte;
  end;
  TConstructionChoices = array[0..12] of TBuildingChoiceBucket;
  PConstructionChoices = ^TConstructionChoices;
  TPlayerColorOrder = array[0..7] of Byte;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  PConstructionActorPoints = ^TConstructionActorPoints;
  TBuildingChoiceRuleView = packed record
    case Byte of
      0: (RequiredBaseScore, AllowedClass1, AllowedClass2, AllowedBuilding1, AllowedBuilding2,
            AllowedBuilding3, AllowedBuilding4: Byte);
      1: (Values: array[0..6] of Byte);
  end;
  TBuildingChoiceRuleTable = array[0..12] of TBuildingChoiceRuleView;
  PBuildingChoiceRuleTable = ^TBuildingChoiceRuleTable;
  TAIConstructionPointers = packed record
    CandidatePoints, SearchSeedPoints, RouteStartPoints: PConstructionActorPoints;
    RouteStartDirections: PActorByteTable;
    ConstructionActorWordTables: array[0..3] of PActorWordTable;
    TaskIteration: LongInt;
  end;
  TAIQueuePointers = packed record
    FootprintRouteQueues, RouteCandidateQueues: PPlayerCoordinateQueues;
    BuildingChoiceBuckets: PConstructionChoices;
  end;
  TAnimationSpriteMetrics = packed record
    case Byte of
      0: (Height, Width, SourceX, SourceY, MaskX, MaskY: SmallInt;
        UnusedBytes: array[0..7] of Byte; SheetIndex: SmallInt);
      1: (UnsignedHeight, UnsignedWidth, UnsignedSourceX, UnsignedSourceY: Word);
      2: (Values: array[0..10] of SmallInt);
  end;
  TAnimationSpriteMetricsTable = array[0..682] of TAnimationSpriteMetrics;
  PAnimationSpriteMetricsTable = ^TAnimationSpriteMetricsTable;
  TAnimationFrame = packed record
    case Boolean of
      False: (X, Y, Direction: SmallInt);
      True: (UnsignedX, UnsignedY, UnsignedDirection: Word);
  end;
  TAnimationFrames = array[0..7, 0..15] of TAnimationFrame;
  PAnimationFrames = ^TAnimationFrames;
  TCoordinateFrameBanks = array[0..15, 0..30] of TAnimationFrame;
  PCoordinateFrameBanks = ^TCoordinateFrameBanks;
const
  SabotageEventSlotCount = 5;
  BuildingEventSlotCount = 3;
type
  TBuildingEventSlot = packed record
    Kind: Byte;
    case Byte of
      0: (Location: LongInt; Delay: Word; Used: Byte);
      1: (LocationLowWord, LocationHighWord: Word);
      2: (X, Y: SmallInt);
  end;
  TBuildingEventSlots = array[1..BuildingEventSlotCount] of TBuildingEventSlot;
  PBuildingEventSlots = ^TBuildingEventSlots;
  TSabotageEventSlot = packed record
    InitiatingActor, TargetOwner: Byte;
    case Byte of
      0: (Kind: Byte; Location: LongInt; Delay: Word; Used: Byte);
      1: (SignedKind: ShortInt; X, Y: SmallInt);
  end;
  TSabotageEventSlots = array[1..SabotageEventSlotCount] of TSabotageEventSlot;
  PSabotageEventSlots = ^TSabotageEventSlots;
  TSharedMonitorMediaName = packed record Image, Video, Sound: string[12]; end;
  TSharedMonitorMediaNames = array[0..89] of TSharedMonitorMediaName;
  PSharedMonitorMediaNames = ^TSharedMonitorMediaNames;
  TSharedMonitorHeader = string[30];
  PSharedMonitorHeader = ^TSharedMonitorHeader;
  TSharedMonitorTemplateTable = array[0..89] of string;
  PSharedMonitorTemplateTable = ^TSharedMonitorTemplateTable;
  TNewsQueueEntry = packed record
    Stamp: LongInt;
    FirstNameIndex, SecondNameIndex: Word;
    FirstAmount, SecondAmount: LongInt;
    TemplateCode: SmallInt;
    Kind: Word;
    DateText: string;
    case Boolean of
      False: (EventPoint, PreviousViewportOrigin: LongInt);
      True: (EventX, EventY, PreviousViewportX, PreviousViewportY: Word);
  end;
  TNewsQueueStorage = array[0..25] of TNewsQueueEntry;
  PNewsQueueStorage = ^TNewsQueueStorage;
const
  NewsQueueEntrySizeCheck = 1 div Ord(SizeOf(TNewsQueueEntry) = 284);
type
  TStatusMessageTable = array[1..31] of string;
  PStatusMessageTable = ^TStatusMessageTable;
  TMultiTileFootprintView = packed record
    case Byte of
      0: (VariantCount, QuarterTurnKind: Word;
          FirstObjectIndex: SmallInt;
          Width, Height: SmallInt;
          VariantSpan, FramePeriod: SmallInt;
          ObjectSheetIndex: Word);
      1: (VariantCountByteView: Word;
          QuarterTurnKindByte, QuarterTurnKindHighByte: Byte;
          FirstObjectIndexByteView: SmallInt;
          FootprintWidth, FootprintWidthHighByte, FootprintHeight, FootprintHeightHighByte: Byte);
      2: (Words: array[0..7] of Word);
  end;
  TMultiTileFootprintTable = array[0..255] of TMultiTileFootprintView;
  PMultiTileFootprintTable = ^TMultiTileFootprintTable;
  TFootprintView = TMultiTileFootprintView;
  TFootprintViews = array[0..126] of TFootprintView;
  PFootprintViews = ^TFootprintViews;
  TByteIndexedFootprints = array[0..255] of TFootprintView;
  PByteIndexedFootprints = ^TByteIndexedFootprints;
  TPlacementBaseScore = packed record
    case Byte of
      0: (Value: SmallInt);
      1: (LowByte, HighByte: Byte);
  end;
  TPlacementTileRuleView = packed record
    case Byte of
      0: (InitialCountdown: SmallInt;
          BuildTime: SmallInt;
          Category: Word;
          Capacity: SmallInt;
          BaseScore: TPlacementBaseScore;
          ClassID: SmallInt;
          BuildChoiceExclusionCode: Word;
          TerrainPlacementRule, SlopePlacementRule: Word;
          CoarseMapScalePercent: SmallInt);
      1: (Words: array[0..9] of Word);
  end;
  TPlacementTileRuleTable = array[0..126] of TPlacementTileRuleView;
  PPlacementTileRuleTable = ^TPlacementTileRuleTable;
  TByteIndexedPlacementRules = array[0..255] of TPlacementTileRuleView;
  PByteIndexedPlacementRules = ^TByteIndexedPlacementRules;
  TBuildingPriceView = packed record
    case Byte of
      0: (BasePrice, MaintenanceCost, RevenueRate, InitialRevenueRate: LongInt);
      1: (Values: array[0..3] of LongInt);
  end;
  TBuildingPriceTable = array[0..126] of TBuildingPriceView;
  PBuildingPriceTable = ^TBuildingPriceTable;
  TByteIndexedBuildingPrices = array[0..255] of TBuildingPriceView;
  PByteIndexedBuildingPrices = ^TByteIndexedBuildingPrices;
  TBuildingSpritePosition = packed record
    case Byte of
      0: (Height, Width, XorX, XorY, AndX, AndY, Lift, ShiftX: SmallInt;
          OverlayIndex, Behind, GroundFlag, Occlusion: SmallInt);
      1: (HeightUnsignedView: SmallInt;
          UnsignedWidth, SourceX, SourceY, MaskX, MaskY: Word;
          Top: SmallInt; HalfWidth: Word; Overlay: SmallInt; Roof, Ground, Reserved: Word);
      2: (Words: array[0..11] of Word);
  end;
  TAllocatedBuildingSpritePositions = array[0..672] of TBuildingSpritePosition;
  PAllocatedBuildingSpritePositions = ^TAllocatedBuildingSpritePositions;
  TGroundSpritePosition = packed record
    case Byte of
      0: (Height, ImageX, ImageY, Width, MaskX, MaskY: SmallInt);
      1: (Words: array[0..5] of Word);
  end;
  TGroundSpritePositions = array[0..140] of TGroundSpritePosition;
  PGroundSpritePositions = ^TGroundSpritePositions;
  TGraphicSpritePositions = array[0..132] of TGroundSpritePosition;
  PGraphicSpritePositions = ^TGraphicSpritePositions;
  TRoadSpritePositions = array[0..44] of TGroundSpritePosition;
  PRoadSpritePositions = ^TRoadSpritePositions;
  TRiverSpritePositions = array[0..39] of TGroundSpritePosition;
  PRiverSpritePositions = ^TRiverSpritePositions;
  PMenuEntryView = ^TMenuEntryView;
  TMenuEntryView = packed record
    BuildingKind, WeightedTargetPercent, DistanceLookupValue: Byte;
    TileX, TileY: SmallInt;
    Condition: Byte;
    Next: PMenuEntryView;
    case Byte of
      0: (RequestedQuantity: LongInt; OccupiedGuests: SmallInt; UnitFee: LongInt);
      1: (AllocatedQuantity, CategoryRequestedQuantity: LongInt; ValueBand, AllocatedPercent: Byte;
        CategoryPrice: LongInt);
  end;
  TMenuEntryTable = array[0..500] of PMenuEntryView;
  PMenuEntryTable = ^TMenuEntryTable;
  TMenuTextLines = array[0..10] of string[255];
  PMenuTextLines = ^TMenuTextLines;
const
  AuctionCaptionCount = 12;
type
  TAuctionCaptions = array[0..AuctionCaptionCount - 1] of string[30];
  PAuctionCaptions = ^TAuctionCaptions;
  TSlopeRotationRows = array[0..3, 0..18] of Byte;
  TRiverRotations = array[0..3, 0..39] of Byte;
  TRoadRotations = array[0..3, 0..44] of Byte;
  TRatingMarkRectangleTableWords = array[1..3, 0..10] of TBuildingSpritePosition;
  TOwnerMarkRectangleTableWords = array[1..3, 1..8] of TBuildingSpritePosition;
  PSlopeRotationRows = ^TSlopeRotationRows;
  PRiverRotations = ^TRiverRotations;
  PRoadRotations = ^TRoadRotations;
  PRatingMarkRectangleWords = ^TRatingMarkRectangleTableWords;
  POwnerMarkRectangleWords = ^TOwnerMarkRectangleTableWords;
  POwnedBitmapReference = ^TBitmap;
  TBitmapControlBase = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
  end;
  TBitmapControl = object(TBitmapControlBase)
    procedure Enable(Image: TImage); virtual;
    procedure Disable(Image: TImage; var Back: TBitmap); virtual;
    procedure Draw(Image: TImage); virtual;
    procedure RestoreBackground(Image: TImage; var Back: TBitmap); virtual;
    destructor Destroy;
    constructor Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer; InitiallyEnabled: Byte);
    procedure MarkEnabled;
    procedure MarkDisabled;
    function ContainsPoint(PointerX, PointerY: SmallInt): Boolean;
  end;
  TTextLabel = object(TBitmapControl)
    Text: string;
    TextAlignment, FontIndex: Word;
    constructor Initialize(Caption: string; InitialTextAlignment, InitialFontIndex: Word;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  PBitmapPercentIndicator = ^TBitmapPercentIndicator;
  TBitmapPercentIndicator = object(TBitmapControl)
    BaseBitmap, OverlayBitmap: POwnedBitmapReference;
    Percent: LongInt;
    procedure Draw(Image: TImage); virtual;
    constructor Initialize(BaseBitmapRef, OverlayBitmapRef: POwnedBitmapReference;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  TBitmapToggle = object(TTextLabel)
    Selected: Byte;
    NormalBitmap, SelectedBitmap: POwnedBitmapReference;
    procedure Draw(Image: TImage); virtual;
    procedure OnStateChange; virtual;
    constructor Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
      InitialTextAlignment, InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
    function SelectAtPoint(PointerX, PointerY: Word; Image: TImage): Boolean;
    procedure Select(Image: TImage);
    procedure ClearSelection(Image: TImage);
    function ToggleAtPoint(PointerX, PointerY: Word; Image: TImage): Byte;
    procedure Toggle(Image: TImage);
  end;
  TExtendedBitmapToggle = object(TBitmapToggle)
    SelectedFontIndex: Word;
    constructor Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
      InitialTextAlignment, InitialFontIndex, InitialSelectedFontIndex: Word;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  TTextInput = object(TBitmapControl)
    InactiveFontIndex, ActiveFontIndex: Word;
    Focused, UnusedTextInputByte: Byte;
    Text: string;
    Cursor, MaxLength: Byte;
    procedure Draw(Image: TImage); virtual;
    constructor Initialize(MaximumLength: Byte; InitialText: string;
      InitialInactiveFontIndex, InitialActiveFontIndex: Word;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
    function HandleKeyDown(Key: Word; ShiftFlags: Byte; Image: TImage; var Background: TBitmap): Boolean;
    function HandlePointer(PointerX, PointerY: Word; Image: TImage; var Background: TBitmap): Boolean;
    procedure InsertCharacter(CharacterCode: ShortInt);
  end;
  TBitmapButton = object(TBitmapControl)
    Pressed: Byte;
    NormalBitmap, PressedBitmap: POwnedBitmapReference;
    Text: string;
    FontIndex: Word;
    procedure Draw(Image: TImage); virtual;
    function HandleMouseDown(PointerX, PointerY: Word; Image: TImage): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; Image: TImage): Boolean; virtual;
    constructor Initialize(NormalBitmapRef, PressedBitmapRef: POwnedBitmapReference; Caption: string;
      InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  TBitmapSlider = object(TBitmapControl)
    Horizontal: Byte;
    Images: array[0..5] of POwnedBitmapReference;
    Minimum, Maximum, Value, Step, Page: LongInt;
    InteractionState: Byte;
    PointerX, PointerY: Integer;
    Changed: Byte;
    procedure Draw(Image: TImage); virtual;
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
    constructor Initialize(DecreaseBitmapRef, IncreaseBitmapRef,
      DecreasePressedBitmapRef, IncreasePressedBitmapRef, ThumbBitmapRef, TrackBitmapRef: POwnedBitmapReference;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
    procedure BeginInteraction(HitPart: Byte);
    procedure FinishInteraction(HitPart: Byte);
    function HandleMouseDown(MouseX, MouseY: Integer; Image: TImage): Boolean;
    function HandleMouseMove(MouseX, MouseY: Integer; Image: TImage): Boolean;
    function HandleMouseUp(MouseX, MouseY: Integer; Image: TImage): Boolean;
  end;
  TContextHintRows = array[0..ContextHintCount - 1] of string[30];
  PContextHintRows = ^TContextHintRows;
  TProgressMessage = string;
  TProgressMessageTable = array[0..3] of TProgressMessage;
  PProgressMessageTable = ^TProgressMessageTable;
  TBitmapListItems = array[1..100] of string;
  PBitmapListItems = ^TBitmapListItems;
  TBitmapList = object(TBitmapControl)
    BackgroundBitmap: POwnedBitmapReference;
    NormalFontIndex, SelectedFontIndex, RowHeight, VisibleCapacity: Integer;
    Items: PBitmapListItems;
    SelectedIndex, ItemCount, FirstVisibleIndex: Integer;
    procedure Draw(Image: TImage); virtual;
    procedure OnSelectionChange; virtual;
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: TImage): Boolean; virtual;
    destructor Destroy;
    constructor Initialize(BackgroundBitmapRef: POwnedBitmapReference;
      InitialNormalFontIndex, InitialSelectedFontIndex, InitialRowHeight,
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
    function CanScrollBackward: Boolean;
    function CanScrollForward: Boolean;
    function HasValidSelection: Boolean;
  end;

{$I UIBASE.INC}

{$IFDEF WIN32}
procedure WriteSavedPoint(var Stream: file; const Point: TPoint);
procedure ReadSavedPoint(var Stream: file; var Point: TPoint);
{$ENDIF}

implementation

uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}WinProcs;

{$IFDEF WIN32}
{ Save files store signed 16-bit coordinates. Keep the caller's pending I/O error. }
{$I-}
procedure WriteSavedPoint(var Stream: file; const Point: TPoint);
begin
  BlockWrite(Stream, Point.X, 2);
  BlockWrite(Stream, Point.Y, 2);
end;

procedure ReadSavedPoint(var Stream: file; var Point: TPoint);
begin
  BlockRead(Stream, Point.X, 2);
  BlockRead(Stream, Point.Y, 2);
  Point.X := SmallInt(Point.X);
  Point.Y := SmallInt(Point.Y);
end;
{$I+}

type
  TBitmap = Graphics.TBitmap;
{$ENDIF}

const
  SliderDecreaseArrow = 0;
  SliderPageDecrease = 1;
  SliderThumb = 2;
  SliderPageIncrease = 3;
  SliderIncreaseArrow = 4;
  SliderIdle = 5;
  DecreaseImageSlot = 0;
  IncreaseImageSlot = 1;
  DecreasePressedImageSlot = 2;
  IncreasePressedImageSlot = 3;
  ThumbImageSlot = 4;
  TrackImageSlot = 5;
  ListSelectShift = 8;
  ListActivateShift = 72;

{ ADDRESS: ENGLISH 0x00190002 }
{ ADDRESS: ERWEITERT 0x00190002 }
{ ADDRESS: MAIN 0x00180002 }
constructor TBitmapControl.Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer;
  InitiallyEnabled: Byte);
begin
  Top := InitialTop;
  Left := InitialLeft;
  Width := InitialWidth;
  Height := InitialHeight;
  Enabled := InitiallyEnabled;
end;

{ ADDRESS: ENGLISH 0x0019003e }
{ ADDRESS: ERWEITERT 0x0019003e }
{ ADDRESS: MAIN 0x0018003e }
destructor TBitmapControl.Destroy;
begin
end;

{ ADDRESS: ENGLISH 0x0019004d }
{ ADDRESS: ERWEITERT 0x0019004d }
{ ADDRESS: MAIN 0x0018004d }
procedure TBitmapControl.MarkEnabled;
begin
  Enabled := 1;
end;

{ ADDRESS: ENGLISH 0x0019005c }
{ ADDRESS: ERWEITERT 0x0019005c }
{ ADDRESS: MAIN 0x0018005c }
procedure TBitmapControl.MarkDisabled;
begin
  Enabled := 0;
end;

{ ADDRESS: ENGLISH 0x0019006b }
{ ADDRESS: ERWEITERT 0x0019006b }
{ ADDRESS: MAIN 0x0018006b }
function TBitmapControl.ContainsPoint(PointerX, PointerY: SmallInt): Boolean;
begin
  ContainsPoint := (Enabled <> 0) and (PointerX >= Left) and (PointerY >= Top) and
    (Left + Width >= PointerX) and (Top + Height >= PointerY);
end;

{ ADDRESS: ENGLISH 0x001900b3 }
{ ADDRESS: ERWEITERT 0x001900b3 }
{ ADDRESS: MAIN 0x001800b3 }
procedure TBitmapControlBase.Activate;
begin
end;

{ ADDRESS: ENGLISH 0x001900ba }
{ ADDRESS: ERWEITERT 0x001900ba }
{ ADDRESS: MAIN 0x001800ba }
procedure TBitmapControl.Enable(Image: TImage);
begin
  if Enabled = 0 then
    Draw(Image);
  MarkEnabled;
end;

{ ADDRESS: ENGLISH 0x001900e4 }
{ ADDRESS: ERWEITERT 0x001900e4 }
{ ADDRESS: MAIN 0x001800e4 }
procedure TBitmapControl.Disable(Image: TImage; var Back: TBitmap);
begin
  if Enabled <> 0 then
    RestoreBackground(Image, Back);
  MarkDisabled;
end;

{ ADDRESS: ENGLISH 0x00190116 }
{ ADDRESS: ERWEITERT 0x00190116 }
{ ADDRESS: MAIN 0x00180116 }
procedure TBitmapControl.Draw(Image: TImage);
begin
end;

{ ADDRESS: ENGLISH 0x0019011d }
{ ADDRESS: ERWEITERT 0x0019011d }
{ ADDRESS: MAIN 0x0018011d }
procedure TBitmapControl.RestoreBackground(Image: TImage; var Back: TBitmap);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  SourceDC := Back.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, Left, Top, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190181 }
{ ADDRESS: ERWEITERT 0x00190181 }
{ ADDRESS: MAIN 0x00180181 }
constructor TBitmapPercentIndicator.Initialize(BaseBitmapRef, OverlayBitmapRef: POwnedBitmapReference;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  BaseBitmap := BaseBitmapRef;
  OverlayBitmap := OverlayBitmapRef;
  Percent := 0;
end;

{ ADDRESS: ENGLISH 0x001901dc }
{ ADDRESS: ERWEITERT 0x001901dc }
{ ADDRESS: MAIN 0x001801dc }
procedure TBitmapPercentIndicator.Draw(Image: TImage);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  SourceDC := BaseBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
  SourceDC := OverlayBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, LongInt(Width) * Percent div 100, Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x001902a2 }
{ ADDRESS: ERWEITERT 0x001902a2 }
{ ADDRESS: MAIN 0x001802a2 }
constructor TTextLabel.Initialize(Caption: string; InitialTextAlignment, InitialFontIndex: Word;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  Text := Caption;
  TextAlignment := InitialTextAlignment;
  FontIndex := InitialFontIndex;
end;

{ ADDRESS: ENGLISH 0x00190316 }
{ ADDRESS: ERWEITERT 0x00190316 }
{ ADDRESS: MAIN 0x00180316 }
constructor TBitmapList.Initialize(BackgroundBitmapRef: POwnedBitmapReference;
  InitialNormalFontIndex, InitialSelectedFontIndex, InitialRowHeight,
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  GetMem(Items, SizeOf(TBitmapListItems));
  NormalFontIndex := InitialNormalFontIndex;
  SelectedFontIndex := InitialSelectedFontIndex;
  RowHeight := InitialRowHeight;
  BackgroundBitmap := BackgroundBitmapRef;
  SelectedIndex := 0;
  ItemCount := 0;
  VisibleCapacity := Height div RowHeight;
  FirstVisibleIndex := 1;
end;

{ ADDRESS: ENGLISH 0x0019039d }
{ ADDRESS: ERWEITERT 0x0019039d }
{ ADDRESS: MAIN 0x0018039d }
destructor TBitmapList.Destroy;
begin
  inherited Destroy;
  FreeMem(Items, SizeOf(TBitmapListItems));
end;

{ ADDRESS: ENGLISH 0x001903cc }
{ ADDRESS: ERWEITERT 0x001903cc }
{ ADDRESS: MAIN 0x001803cc }
function TBitmapList.CanScrollBackward: Boolean;
begin
  CanScrollBackward := FirstVisibleIndex > 1;
end;

{ ADDRESS: ENGLISH 0x001903e7 }
{ ADDRESS: ERWEITERT 0x001903e7 }
{ ADDRESS: MAIN 0x001803e7 }
function TBitmapList.CanScrollForward: Boolean;
begin
  CanScrollForward := (ItemCount - VisibleCapacity) >= FirstVisibleIndex;
end;

{ ADDRESS: ENGLISH 0x00190409 }
{ ADDRESS: ERWEITERT 0x00190409 }
{ ADDRESS: MAIN 0x00180409 }
function TBitmapList.HasValidSelection: Boolean;
begin
  HasValidSelection := (SelectedIndex > 0) and (SelectedIndex <= ItemCount);
end;

{ ADDRESS: ENGLISH 0x00190431 }
{ ADDRESS: ERWEITERT 0x00190431 }
{ ADDRESS: MAIN 0x00180431 }
function TBitmapList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: TImage): Boolean;
var
  ClickedIndex: Integer;
begin
  HandlePointerEvent := False;
  if ContainsPoint(PointerX, PointerY) then
    if ShiftState = ListActivateShift then
    begin
      ClickedIndex := (Integer(PointerY) - Top) div RowHeight + FirstVisibleIndex;
      if ClickedIndex = SelectedIndex then
      begin
        OnSelectionChange;
        Activate;
      end;
    end
    else if ShiftState = ListSelectShift then
    begin
      ClickedIndex := (Integer(PointerY) - Top) div RowHeight + FirstVisibleIndex;
      if ClickedIndex > ItemCount then ClickedIndex := 0;
      if ClickedIndex <> SelectedIndex then
      begin
        HandlePointerEvent := True;
        SelectedIndex := ClickedIndex;
        Draw(Image);
        OnSelectionChange;
      end;
    end;
end;

{ ADDRESS: ENGLISH 0x001904ed }
{ ADDRESS: ERWEITERT 0x001904ed }
{ ADDRESS: MAIN 0x001804ed }
procedure TBitmapList.Draw(Image: TImage);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  SourceDC := BackgroundBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190552 }
{ ADDRESS: ERWEITERT 0x00190552 }
{ ADDRESS: MAIN 0x00180552 }
procedure TBitmapList.OnSelectionChange;
begin
end;

{ ADDRESS: ENGLISH 0x00190559 }
{ ADDRESS: ERWEITERT 0x00190559 }
{ ADDRESS: MAIN 0x00180559 }
constructor TBitmapToggle.Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
  InitialTextAlignment, InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(Caption, InitialTextAlignment, InitialFontIndex, InitialLeft, InitialTop,
    InitialWidth, InitialHeight);
  NormalBitmap := NormalBitmapRef;
  SelectedBitmap := SelectedBitmapRef;
  Selected := 0;
end;

{ ADDRESS: ENGLISH 0x001905d6 }
{ ADDRESS: ERWEITERT 0x001905d6 }
{ ADDRESS: MAIN 0x001805d6 }
procedure TBitmapToggle.Draw(Image: TImage);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  if Selected <> 0 then
    SourceDC := SelectedBitmap^.Canvas.Handle
  else
    SourceDC := NormalBitmap^.Canvas.Handle;
  { The original passes Height for both the blit width and height. }
  WinProcs.BitBlt(DestinationDC, Left, Top, Height, Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190666 }
{ ADDRESS: ERWEITERT 0x00190666 }
{ ADDRESS: MAIN 0x00180666 }
function TBitmapToggle.SelectAtPoint(PointerX, PointerY: Word; Image: TImage): Boolean;
begin
  if ContainsPoint(PointerX, PointerY) and (Selected = 0) then
  begin
    Selected := 1;
    OnStateChange;
    Activate;
    Draw(Image);
    SelectAtPoint := True;
  end
  else
    SelectAtPoint := False;
end;

{ ADDRESS: ENGLISH 0x001906c7 }
{ ADDRESS: ERWEITERT 0x001906c7 }
{ ADDRESS: MAIN 0x001806c7 }
procedure TBitmapToggle.Select(Image: TImage);
begin
  Selected := 1;
  OnStateChange;
  Activate;
  Draw(Image);
end;

{ ADDRESS: ENGLISH 0x001906fe }
{ ADDRESS: ERWEITERT 0x001906fe }
{ ADDRESS: MAIN 0x001806fe }
procedure TBitmapToggle.ClearSelection(Image: TImage);
begin
  if Selected <> 0 then
  begin
    Selected := 0;
    Draw(Image);
  end;
end;

{ ADDRESS: ENGLISH 0x00190725 }
{ ADDRESS: ERWEITERT 0x00190725 }
{ ADDRESS: MAIN 0x00180725 }
procedure TBitmapToggle.OnStateChange;
begin
end;

{ ADDRESS: ENGLISH 0x0019072c }
{ ADDRESS: ERWEITERT 0x0019072c }
{ ADDRESS: MAIN 0x0018072c }
constructor TExtendedBitmapToggle.Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
  InitialTextAlignment, InitialFontIndex, InitialSelectedFontIndex: Word;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(NormalBitmapRef, SelectedBitmapRef, Caption, InitialTextAlignment, InitialFontIndex, InitialLeft,
    InitialTop, InitialWidth, InitialHeight);
  SelectedFontIndex := InitialSelectedFontIndex;
end;

{ ADDRESS: ENGLISH 0x00190797 }
{ ADDRESS: ERWEITERT 0x00190797 }
{ ADDRESS: MAIN 0x00180797 }
function TBitmapToggle.ToggleAtPoint(PointerX, PointerY: Word; Image: TImage): Byte;
begin
  if ContainsPoint(PointerX, PointerY) then
  begin
    Selected := Byte(Selected = 0);
    OnStateChange;
    Activate;
    Draw(Image);
    ToggleAtPoint := 1;
  end
  else
    ToggleAtPoint := 0;
end;

{ ADDRESS: ENGLISH 0x001907fa }
{ ADDRESS: ERWEITERT 0x001907fa }
{ ADDRESS: MAIN 0x001807fa }
procedure TBitmapToggle.Toggle(Image: TImage);
begin
  Selected := Byte(Selected = 0);
  OnStateChange;
  Activate;
  Draw(Image);
end;

{ ADDRESS: ENGLISH 0x0019083b }
{ ADDRESS: ERWEITERT 0x0019083b }
{ ADDRESS: MAIN 0x0018083b }
constructor TBitmapButton.Initialize(NormalBitmapRef, PressedBitmapRef: POwnedBitmapReference; Caption: string;
  InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  NormalBitmap := NormalBitmapRef;
  PressedBitmap := PressedBitmapRef;
  Pressed := 0;
  Text := Caption;
  FontIndex := InitialFontIndex;
end;

{ ADDRESS: ENGLISH 0x001908cb }
{ ADDRESS: ERWEITERT 0x001908cb }
{ ADDRESS: MAIN 0x001808cb }
procedure TBitmapButton.Draw(Image: TImage);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  if Pressed <> 0 then
    SourceDC := PressedBitmap^.Canvas.Handle
  else
    SourceDC := NormalBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190958 }
{ ADDRESS: ERWEITERT 0x00190958 }
{ ADDRESS: MAIN 0x00180958 }
function TBitmapButton.HandleMouseDown(PointerX, PointerY: Word; Image: TImage): Boolean;
begin
  if ContainsPoint(PointerX, PointerY) then
  begin
    Pressed := 1;
    Draw(Image);
    HandleMouseDown := True;
  end
  else
    HandleMouseDown := False;
end;

{ ADDRESS: ENGLISH 0x00190998 }
{ ADDRESS: ERWEITERT 0x00190998 }
{ ADDRESS: MAIN 0x00180998 }
function TBitmapButton.HandleMouseUp(PointerX, PointerY: Word; Image: TImage): Boolean;
begin
  if Pressed <> 0 then
  begin
    Pressed := 0;
    Draw(Image);
    if ContainsPoint(PointerX, PointerY) then Activate;
    HandleMouseUp := True;
  end
  else
    HandleMouseUp := False;
end;

{ ADDRESS: ENGLISH 0x001909eb }
{ ADDRESS: ERWEITERT 0x001909eb }
{ ADDRESS: MAIN 0x001809eb }
constructor TBitmapSlider.Initialize(DecreaseBitmapRef, IncreaseBitmapRef,
  DecreasePressedBitmapRef, IncreasePressedBitmapRef, ThumbBitmapRef, TrackBitmapRef: POwnedBitmapReference;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  Horizontal := Byte(InitialWidth >= InitialHeight);
  Images[DecreaseImageSlot] := DecreaseBitmapRef;
  Images[IncreaseImageSlot] := IncreaseBitmapRef;
  Images[DecreasePressedImageSlot] := DecreasePressedBitmapRef;
  Images[IncreasePressedImageSlot] := IncreasePressedBitmapRef;
  Images[ThumbImageSlot] := ThumbBitmapRef;
  Images[TrackImageSlot] := TrackBitmapRef;
  { The repeated stores are kept: dropping them changes the generated code. }
  Top := InitialTop;
  Left := InitialLeft;
  Width := InitialWidth;
  Height := InitialHeight;
  Minimum := 0;
  Maximum := 100;
  Value := 1;
  Step := 1;
  Page := 10;
  InteractionState := SliderIdle;
  PointerX := 0;
  PointerY := 0;
end;

{ ADDRESS: ENGLISH 0x00190aec }
{ ADDRESS: ERWEITERT 0x00190aec }
{ ADDRESS: MAIN 0x00180aec }
procedure TBitmapSlider.Draw(Image: TImage);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  SourceDC := Images[TrackImageSlot]^.Canvas.Handle;
  if Horizontal <> 0 then
    WinProcs.BitBlt(DestinationDC, Left + Height, Top, Width - 2 * Height, Height, SourceDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(DestinationDC, Left, Top + Width, Width, Height - 2 * Width, SourceDC, 0, 0, SRCCOPY);
  if InteractionState = SliderDecreaseArrow then
    SourceDC := Images[DecreasePressedImageSlot]^.Canvas.Handle
  else
    SourceDC := Images[DecreaseImageSlot]^.Canvas.Handle;
  if Horizontal <> 0 then
    WinProcs.BitBlt(DestinationDC, Left, Top, Height, Height, SourceDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(DestinationDC, Left, Top, Width, Width, SourceDC, 0, 0, SRCCOPY);
  if InteractionState = SliderIncreaseArrow then
    SourceDC := Images[IncreasePressedImageSlot]^.Canvas.Handle
  else
    SourceDC := Images[IncreaseImageSlot]^.Canvas.Handle;
  if Horizontal <> 0 then
    WinProcs.BitBlt(DestinationDC, Left + Width - Height, Top, Height, Height, SourceDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(DestinationDC, Left, Top + Height - Width, Width, Width, SourceDC, 0, 0, SRCCOPY);
  if Maximum - Minimum <> 0 then
  begin
    SourceDC := Images[ThumbImageSlot]^.Canvas.Handle;
    if Horizontal <> 0 then
      WinProcs.BitBlt(DestinationDC,
        LongInt(Left + Height) + LongInt(Width - 3 * Height) * (Value - Minimum) div (Maximum - Minimum),
        Top, Height, Height, SourceDC, 0, 0, SRCCOPY)
    else
      WinProcs.BitBlt(DestinationDC, Left,
        LongInt(Top + Width) + LongInt(Height - 3 * Width) * (Value - Minimum) div (Maximum - Minimum),
        Width, Width, SourceDC, 0, 0, SRCCOPY);
  end;
end;

{ ADDRESS: ENGLISH 0x00190e21 }
{ ADDRESS: ERWEITERT 0x00190e21 }
{ ADDRESS: MAIN 0x00180e21 }
procedure TBitmapSlider.BeginInteraction(HitPart: Byte);
begin
  InteractionState := HitPart;
  case InteractionState of
    SliderDecreaseArrow, SliderIncreaseArrow:
      begin
        Changed := 1;
        OnArrowPress;
      end;
    SliderPageDecrease:
      begin
        Value := Value - Page;
        if Value < Minimum then Value := Minimum;
        InteractionState := SliderIdle;
        Changed := 1;
        OnPageStep;
      end;
    SliderPageIncrease:
      begin
        Value := Value + Page;
        if Value > Maximum then Value := Maximum;
        InteractionState := SliderIdle;
        Changed := 1;
        OnPageStep;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00190f10 }
{ ADDRESS: ERWEITERT 0x00190f10 }
{ ADDRESS: MAIN 0x00180f10 }
procedure TBitmapSlider.FinishInteraction(HitPart: Byte);
begin
  if InteractionState = HitPart then
    case InteractionState of
      SliderDecreaseArrow:
        begin
          Value := Value - Step;
          if Value < Minimum then Value := Minimum;
          Changed := 1;
          OnRelease;
        end;
      SliderIncreaseArrow:
        begin
          Value := Value + Step;
          if Value > Maximum then Value := Maximum;
          Changed := 1;
          OnRelease;
        end;
    end;
  InteractionState := SliderIdle;
end;

{ ADDRESS: ENGLISH 0x00190fe3 }
{ ADDRESS: ERWEITERT 0x00190fe3 }
{ ADDRESS: MAIN 0x00180fe3 }
function TBitmapSlider.HandleMouseDown(MouseX, MouseY: Integer; Image: TImage): Boolean;
begin
  Changed := 0;
  if ContainsPoint(MouseX, MouseY) and (Maximum - Minimum <> 0) then
  begin
    PointerX := MouseX - Left;
    PointerY := MouseY - Top;
    if Horizontal <> 0 then
    begin
      if PointerX <= Height then
        BeginInteraction(SliderDecreaseArrow)
      else if PointerX <= Height + LongInt(Width - 3 * Height) * (Value - Minimum) div (Maximum - Minimum) then
        BeginInteraction(SliderPageDecrease)
      else if PointerX <= 2 * Height + LongInt(Width - 3 * Height) * (Value - Minimum) div (Maximum - Minimum) then
        BeginInteraction(SliderThumb)
      else if PointerX <= Width - Height then
        BeginInteraction(SliderPageIncrease)
      else
        BeginInteraction(SliderIncreaseArrow);
      PointerX := PointerX - (Height + LongInt(Width - 3 * Height) * (Value - Minimum) div (Maximum - Minimum));
    end
    else
    begin
      if PointerY <= Width then
        BeginInteraction(SliderDecreaseArrow)
      else if PointerY <= Width + LongInt(Height - 3 * Width) * (Value - Minimum) div (Maximum - Minimum) then
        BeginInteraction(SliderPageDecrease)
      else if PointerY <= 2 * Width + LongInt(Height - 3 * Width) * (Value - Minimum) div (Maximum - Minimum) then
        BeginInteraction(SliderThumb)
      else if PointerY <= Height - Width then
        BeginInteraction(SliderPageIncrease)
      else
        BeginInteraction(SliderIncreaseArrow);
      PointerY := PointerY - (Width + LongInt(Height - 3 * Width) * (Value - Minimum) div (Maximum - Minimum));
    end;
  end;
  if Changed <> 0 then
  begin
    Draw(Image);
    Activate;
  end;
  HandleMouseDown := Boolean(Changed);
end;

{ ADDRESS: ENGLISH 0x001913b0 }
{ ADDRESS: ERWEITERT 0x001913b0 }
{ ADDRESS: MAIN 0x001813b0 }
function TBitmapSlider.HandleMouseMove(MouseX, MouseY: Integer; Image: TImage): Boolean;
var
  HorizontalTravel, VerticalTravel: Integer;
  PreviousValue: LongInt;
begin
  Changed := 0;
  if (InteractionState = SliderThumb) and ContainsPoint(MouseX, MouseY) and (Maximum - Minimum <> 0) then
  begin
    PreviousValue := Value;
    if Horizontal <> 0 then
    begin
      MouseX := MouseX - Left;
      HorizontalTravel := MouseX - PointerX - Height;
      if HorizontalTravel < 0 then
        HorizontalTravel := 0
      else if HorizontalTravel > Width - 3 * Height then
        HorizontalTravel := Width - 3 * Height;
      Value := (LongInt(HorizontalTravel) * (Maximum - Minimum) + (Width - 3 * Height) div 2) div
        (Width - 3 * Height) + Minimum;
    end
    else
    begin
      MouseY := MouseY - Top;
      VerticalTravel := MouseY - PointerY - Width;
      if VerticalTravel < 0 then
        VerticalTravel := 0
      else if VerticalTravel > Height - 3 * Width then
        VerticalTravel := Height - 3 * Width;
      Value := (LongInt(VerticalTravel) * (Maximum - Minimum) + (Height - 3 * Width) div 2) div
        (Height - 3 * Width) + Minimum;
    end;
    Changed := Byte(PreviousValue <> Value);
  end;
  if Changed <> 0 then
  begin
    Draw(Image);
    Activate;
  end;
  HandleMouseMove := Boolean(Changed);
end;

{ ADDRESS: ENGLISH 0x001915f7 }
{ ADDRESS: ERWEITERT 0x001915f7 }
{ ADDRESS: MAIN 0x001815f7 }
function TBitmapSlider.HandleMouseUp(MouseX, MouseY: Integer; Image: TImage): Boolean;
begin
  Changed := 0;
  if ContainsPoint(MouseX, MouseY) and (Maximum - Minimum <> 0) then
  begin
    PointerX := MouseX - Left;
    PointerY := MouseY - Top;
    if Horizontal <> 0 then
    begin
      if PointerX <= Height then
        FinishInteraction(SliderDecreaseArrow)
      else if PointerX <= Height + LongInt(Width - 3 * Height) * (Value - Minimum) div (Maximum - Minimum) then
        FinishInteraction(SliderPageDecrease)
      else if PointerX <= 2 * Height + LongInt(Width - 3 * Height) * (Value - Minimum) div (Maximum - Minimum) then
        FinishInteraction(SliderThumb)
      else if PointerX <= Width - Height then
        FinishInteraction(SliderPageIncrease)
      else
        FinishInteraction(SliderIncreaseArrow);
    end
    else if PointerY <= Width then
      FinishInteraction(SliderDecreaseArrow)
    else if PointerY <= Width + LongInt(Height - 3 * Width) * (Value - Minimum) div (Maximum - Minimum) then
      FinishInteraction(SliderPageDecrease)
    else if PointerY <= 2 * Width + LongInt(Height - 3 * Width) * (Value - Minimum) div (Maximum - Minimum) then
      FinishInteraction(SliderThumb)
    else if PointerY <= Height - Width then
      FinishInteraction(SliderPageIncrease)
    else
      FinishInteraction(SliderIncreaseArrow);
  end
  else if (Enabled <> 0) and (InteractionState <> SliderIdle) then
  begin
    InteractionState := SliderIdle;
    OnRelease;
    Changed := 1;
  end;
  if Changed <> 0 then
  begin
    Draw(Image);
    Activate;
  end;
  HandleMouseUp := Boolean(Changed);
end;

{ ADDRESS: ENGLISH 0x0019191b }
{ ADDRESS: ERWEITERT 0x0019191b }
{ ADDRESS: MAIN 0x0018191b }
procedure TBitmapSlider.OnArrowPress;
begin
end;

{ ADDRESS: ENGLISH 0x00191922 }
{ ADDRESS: ERWEITERT 0x00191922 }
{ ADDRESS: MAIN 0x00181922 }
procedure TBitmapSlider.OnRelease;
begin
end;

{ ADDRESS: ENGLISH 0x00191929 }
{ ADDRESS: ERWEITERT 0x00191929 }
{ ADDRESS: MAIN 0x00181929 }
procedure TBitmapSlider.OnPageStep;
begin
end;

{ ADDRESS: ENGLISH 0x00191930 }
{ ADDRESS: ERWEITERT 0x00191930 }
{ ADDRESS: MAIN 0x00181930 }
constructor TTextInput.Initialize(MaximumLength: Byte; InitialText: string;
  InitialInactiveFontIndex, InitialActiveFontIndex: Word;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  ActiveFontIndex := InitialActiveFontIndex;
  Focused := 0;
  InactiveFontIndex := InitialInactiveFontIndex;
  UnusedTextInputByte := 0;
  Text := InitialText;
  MaxLength := MaximumLength;
  Cursor := Length(Text);
end;

{ ADDRESS: ENGLISH 0x001919c0 }
{ ADDRESS: ERWEITERT 0x001919c0 }
{ ADDRESS: MAIN 0x001819c0 }
procedure TTextInput.Draw(Image: TImage);
begin
  inherited Draw(Image);
end;

{ ADDRESS: ENGLISH 0x001919d7 }
{ ADDRESS: ERWEITERT 0x001919d7 }
{ ADDRESS: MAIN 0x001819d7 }
function TTextInput.HandleKeyDown(Key: Word; ShiftFlags: Byte; Image: TImage; var Background: TBitmap): Boolean;
type
  TUiShift = set of 0..7;
var
  Handled: Boolean;
begin
  if Focused <> 0 then
  begin
    Handled := True;
    case Key of
      Ord('A')..Ord('Z'):
        if 0 in TUiShift(ShiftFlags) then
          InsertCharacter(ShortInt(Key))
        else
          InsertCharacter(ShortInt(Key - Ord('A') + Ord('a')));
      VkGermanAUmlaut: { German-layout key for A-umlaut (Latin-1 196 and 228) }
        if 0 in TUiShift(ShiftFlags) then
          InsertCharacter(-60)
        else
          InsertCharacter(-28);
      VkGermanOUmlaut: { German-layout key for O-umlaut (Latin-1 214 and 246) }
        if 0 in TUiShift(ShiftFlags) then
          InsertCharacter(-42)
        else
          InsertCharacter(-10);
      VkGermanUUmlaut: { German-layout key for U-umlaut (Latin-1 220 and 252) }
        if 0 in TUiShift(ShiftFlags) then
          InsertCharacter(-36)
        else
          InsertCharacter(-4);
      VkGermanSharpS: { German-layout key for sharp s (Latin-1 223); Shift gives '?' }
        if 0 in TUiShift(ShiftFlags) then
          InsertCharacter(Ord('?'))
        else
          InsertCharacter(-33);
      Ord('0')..Ord('9'), Ord(' '): InsertCharacter(ShortInt(Key));
      VK_NUMPAD0..VK_NUMPAD9: InsertCharacter(ShortInt(Key + Ord('0') - VK_NUMPAD0));
      VK_BACK:
        if Cursor > 0 then
        begin
          Delete(Text, Cursor, 1);
          Dec(Cursor);
        end;
      VK_HOME: Cursor := 0;
      VK_END: Cursor := Length(Text);
      VK_DELETE: if Cursor < Length(Text) then Delete(Text, Cursor + 1, 1);
      VK_LEFT: if Cursor > 0 then Dec(Cursor);
      VK_RIGHT: if Cursor < Length(Text) then Inc(Cursor);
      VK_RETURN:
        begin
          Activate;
          Focused := 0;
        end;
    else
      Handled := False;
    end;
    if Handled then
    begin
      RestoreBackground(Image, Background);
      Draw(Image);
    end;
    HandleKeyDown := Handled;
  end
  else
    HandleKeyDown := False;
end;

{ ADDRESS: ENGLISH 0x00191c1b }
{ ADDRESS: ERWEITERT 0x00191c1b }
{ ADDRESS: MAIN 0x00181c1b }
function TTextInput.HandlePointer(PointerX, PointerY: Word; Image: TImage; var Background: TBitmap): Boolean;
begin
  if ContainsPoint(PointerX, PointerY) and (Focused = 0) then
  begin
    Focused := 1;
    RestoreBackground(Image, Background);
    Draw(Image);
    HandlePointer := True;
  end
  else if (Focused <> 0) and (Enabled <> 0) then
  begin
    Focused := 0;
    RestoreBackground(Image, Background);
    Draw(Image);
    HandlePointer := True;
  end
  else
    HandlePointer := False;
end;

{ ADDRESS: ENGLISH 0x00191cc1 }
{ ADDRESS: ERWEITERT 0x00191cc1 }
{ ADDRESS: MAIN 0x00181cc1 }
procedure TTextInput.InsertCharacter(CharacterCode: ShortInt);
begin
  if Length(Text) < MaxLength then
  begin
    Inc(Cursor);
    Insert(Char(CharacterCode), Text, Cursor);
  end;
end;
end.
