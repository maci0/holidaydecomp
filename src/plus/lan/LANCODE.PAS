unit LANCODE;
{ Codes the worlds and figures a LAN host sends. Both sides keep the last world, the last figures and the same
  statistics, so a message holds only what those do not predict. One routine codes and decodes each part: a decoder
  ignores the value it is given and returns the one that was sent. Both sides must code the same messages in the same
  order. The coder's world changes in place, so a message costs as much time as it has changes, and the search for them.
  }

{$R-}{$Q-}

interface

uses Windows, SysUtils;

const
  LanSide = 251;
  LanCells = LanSide * LanSide;
  LanCoarseSide = 126;
  LanCoarseBytes = LanCoarseSide * LanCoarseSide;
  LanRegionBytes = LanCoarseSide * LanSide * SizeOf(Word);
  LanHeaderBytes = 21216; { ends with the lengths of the four lists }
  LastLanSlot = 1600;
  LastLanKind = 80;
  MaxTickSounds = 8;
  AheadTicks = 12;
  ScanParts = 24; { see ListChangedCells }
  { Exposed header offsets for compile-time layout assertions in LANWORLD. }
  LanHeaderDayAt = 7;
  LanHeaderMonthAt = 8;
  LanHeaderYearAt = 275;
  LanRulesAt = 16332;
  LanRulesBytes = 4842;
  NoSea = -1;

type
  TLanGrid = (lgHeight, lgGround, lgStructure, lgSlope, lgVariant, lgOwner, lgRating);
  TLanList = (llPlacements, llLodgings, llFacilities, llRegions);
  TLanCounts = array[TLanList] of Word;
  TLanGrids = array[TLanGrid] of PChar;

  { Procedural parameters of a freshly generated island; Mode = 0 means unseeded. }
  TLanIslandSeed = packed record
    Mode: Byte; { 0 = none, 1 = ClosedPath, 2 = Scattered, 3 = Central }
    PalmChance: Byte;
    TerrainSeed, PalmSeed: LongInt;
    Params: array[0..5] of SmallInt;
    Rivers: Byte;
  end;

  { The cells in which a map has changed: change number N is at N mod (High(Cells) + 1). }
  TLanChanges = record
    Count: Integer;
    Cells: array[0..1023] of Word;
  end;
  PLanChanges = ^TLanChanges;

  { Where the parts of a world lie: in the game's own tables or in a coder. }
  TLanWorld = record
    Header, Coarse, Regions: PChar;
    Grids: TLanGrids;
    Lists: array[TLanList] of PChar;
    Growths: Integer; { rounds of palm growth so far }
    Changes: PLanChanges; { nil if nobody notes them }
    NotesRatings: Boolean; { else these change without notes }
    { Of a coder's world: how many changes it and the world last coded had when they were alike, and how many worlds
      came before it. }
    AlikeChanges, AlikeOtherChanges, Number: Integer;
    IslandSeed: TLanIslandSeed;
  end;

  TLanFigurePart = (fpTileX, fpTileY, fpSelector, fpState, fpSprite, fpPixelX, fpPixelY, fpSecond, fpTail);
  TLanFigure = packed record
    Slot: Word;
    Kind, SkipOcclusion: Byte;
    Value: LongInt;
    Parts: array[TLanFigurePart] of SmallInt;
  end;
  { By rising slot. }
  TLanFigures = record
    Count: Integer;
    Items: array[0..LastLanSlot] of TLanFigure;
  end;
  PLanFigures = ^TLanFigures;

  TLanSound = packed record
    Effect, TileX, TileY: Byte;
  end;
  { What a player sees: the tile in the middle, and how far the sum and the difference of X and Y may be from its own. }
  TLanView = packed record
    TileX, TileY: Byte;
    Sum, Difference: Word;
    { The marks on buildings, the overview of the island, or a window with amounts. }
    Ratings, WholeMap, Everything: Boolean;
  end;
  { What one tick of the host's game brings besides the new places of the figures. }
  TLanTick = record
    NewDay: Boolean;
    SoundCount: Integer;
    Sounds: array[0..MaxTickSounds - 1] of TLanSound;
  end;
  { What the next ticks depend on besides the world and the figures. }
  TLanClock = record
    DayTicks, DayLength: Integer; { ticks since the day began, and those of a whole day }
    SeaTicks: Integer; { how often the host's game has drawn places for sea animals, or NoSea while it does not }
  end;
  { What follows the ticks of a state message. }
  TLanReport = record
    Turn: Integer; { the number for the guest's actions, 0 while it may not act }
    Answered: Integer; { how many more of them the host has handled }
    Ping: Integer; { of a new measurement, in tenths of a millisecond, or 0 }
    TickTime: Integer; { how long the host's ticks take, in 16ths of a millisecond }
    Clock: TLanClock;
    HasWorld: Boolean;
    Moved: Boolean; { figures between two ticks; the coder finds out }
    OnTime: Boolean; { sent as soon as the last tick was over }
    Stands: Boolean; { the host's game makes no ticks for now }
  end;

const
  LanGridBytes = LanCells * (Ord(High(TLanGrid)) + 1);
  LanMapBytes = LanGridBytes + LanCoarseBytes + LanRegionBytes;
  LanCountsAt = LanHeaderBytes - SizeOf(TLanCounts);
  MostRecordBytes = 15;
  ConditionAt = 7; { in the record of a building }
  FullCondition = 127;
  LanRecordBytes: array[TLanList] of Integer = (8, 15, 15, 9);
  PlaceCount = 8;
  ViewMargin = 6; { tiles beyond a view that a tall building or figure may still show in }

type
  ELanData = class(Exception);

  TLanStep = packed record
    Value: LongInt;
    Parts: array[TLanFigurePart] of SmallInt;
  end;

  TLanSteps = array[0..LastLanSlot] of TLanStep;
  TLanStoredStep = packed record
    Tag: Word;
    Step: TLanStep;
  end;

  TLanGuess = packed record
    Value, Hits: Byte;
  end;

  TLanDoubt = record
    Sure: Integer;
    Key, Habit: LongWord;
  end;

  TLanFlag = (lfTick, lfHit, lfDay, lfSound, lfTurn, lfAnswered, lfPing, lfTickTime, lfCalendar, lfSea, lfWorld,
    lfMoved,
    lfOnTime, lfStands);
  TLanNumber = (lnTurn, lnAnswered, lnPing, lnTickTime, lnDayTicks, lnDayLength, lnSea, lnTileX, lnTileY);

  TLanCells = array[0..LanCells - 1] of Word;
  TLanCellClass = (ccDecoration, ccPalm, ccStructure, ccSand, ccLand, ccWater);

  PByteBuf = ^TByteBuf;
  TByteBuf = array[0..MaxInt - 1] of Byte;

  TLanAhead = record
    First: Integer; { of its figures }
    NewDay, Grows: Boolean;
  end;

  TLanCoder = class
  private
    { What every tick needs, close together: by the next tick little of it is still in the cache. }
    FFigures, FNext: PLanFigures;
    FGroundPtr, FSlopePtr: PChar;
    FBirthCount: Integer;
    { The next tick has been predicted, and whether its figures, its day and its silence are right. }
    FPredicted, FHit, FPlain: Boolean;
    FLooked: Boolean; { Expects has compared the next tick }
    FAhead, FAheadUsed: Integer; { ticks that LookAhead worked out, and how many of them came }
    FAheads: array[0..AheadTicks] of TLanAhead;
    FAheadItems: array of TLanFigure; { their figures }
    FDecoding, FHasWorld, FIsGameWorld, FKnowsStart, FSeeded: Boolean;
    FRun: Integer; { ticks as expected: not written yet, or still to be returned }
    FClock: TLanClock;
    { The state after the last message, while the ticks after it are foreseen. }
    FForeseen, FForeseenDays, FForeseenGrowths: Integer;
    FWorld: TLanWorld; { where the parts of the last world lie }
    FBirths: array[0..1] of TLanFigure; { sea animals that the next tick should add }
    FLastSteps: TLanSteps;
    FDoubts: array[0..LastLanSlot] of TLanDoubt; { how the next figures were predicted }

    { Compact L2-resident 16-bit probability models: P in [15..65520], Shift = 4. }
    FHashModels: array[0..65535] of Word;
    FFlagModels: array[Boolean, TLanFlag] of Word;
      { by whether many ticks came as expected, as in a message without news }
    FHitModels: array[0..LastLanKind, 0..15] of Word;
    FGoneModels: array[0..LastLanKind] of Word;
    FSkipModels: array[0..LastLanKind] of Word;
    FGuesses: array[0..4095] of TLanGuess;
    FSteps: array of TLanStoredStep;
    FSyncSteps: array[0..16383] of Word;
    FSyncStepCount: Integer;
    FSyncStepFull: Boolean;
    FNewValues: array[0..LastLanKind] of TLanStep;
    FRecentKinds: array[0..3] of Byte;
    FPlaces: array[0..LastLanKind, 0..PlaceCount - 1] of LongInt; { where figures of a kind last appeared }
    FRunRead, FLaterRun, FLongRun: Boolean;
    FTurn, FLastTurn, FTickTime: Integer;
    FNewPlace: Integer; { of the last new figure: X and, in the high word, Y }
    FLastEffect: Byte;
    FKnown: PLanFigures;
    FKnownSteps: TLanSteps; { by figure }
    FKnownClock: TLanClock;
    FKept, FKeptDays: Integer; { foreseen ticks that a message proved right, still to be returned }
    FReplaced: array of record Index: Integer; Before: TLanStoredStep; end;
    FReplacedCount: Integer;
    FOutBuf: PByteBuf;
    FOutCap: Integer;
    FInPtr: PByteBuf;
    FInLen: Integer;
    FInHold: AnsiString;
    FAt: Integer;
    FLow, FHigh, FCode: LongWord;
    FHeader: array[0..LanHeaderBytes - 1] of Char;
    FMap: array[0..LanMapBytes - 1] of Char;
    FLists: array[TLanList] of AnsiString;
    FGrowths: Integer;
    FChanges: TLanChanges;
    FWorlds: Integer; { coded so far }
    FClass: array[0..LanCells - 1] of TLanCellClass;
    FClassCounts: array[0..LanSide - 1, TLanCellClass] of Integer; { by columns of cells }
    FClassTotals: array[TLanCellClass] of Integer;
    FRated: array[0..LanCells - 1] of Boolean; { cells whose rating this message changed }
    FCells: TLanCells;
    FSites: array[0..63] of Integer; { the cells of this message where a building is new }
    FSiteCount: Integer;
    FLand: array[Word] of Word;
    procedure GrowOutBuf(Need: Integer);
    function BitState(var Model: Word; Value: Boolean): Boolean;
    function Bit(Context: LongWord; Value: Boolean): Boolean;
    function ByteValue(Context: LongWord; Value: Byte): Byte;
    function Digits(Context, Value: LongWord): LongWord;
    function Signed(Context: LongWord; Value: Integer): Integer;
    function Guess(Kind: Integer; Context: LongWord; Value: Byte): Byte;
    procedure CodeFirstHeader(New: PChar);
    procedure RecordSample(New: PChar);
    procedure CloseYear;
    procedure BookMonth;
    function NextBooking(New: PChar): Integer;
    procedure CodeHeaderChanges(New: PChar; At, EndAt: Integer);
    procedure CodeFirstMap(const New: TLanWorld);
    procedure GenerateSeededIsland(var Seed: TLanIslandSeed);
    procedure GenerateRivers(Count: Integer);
    procedure SetClass(Cell: Integer);
    procedure DescribeWorld;
    procedure SetClasses;
    function CountMembers(Kind: TLanCellClass; var Cell: Integer; Target: Integer): Integer;
    function SkipMembers(Kind: TLanCellClass; var Cell: Integer; Count: Integer): Integer;
    procedure GrowPalms;
    procedure AdvanceHeaderDay;
    procedure CodeCells(const New: TLanWorld);
    procedure CodeRuns(Context: LongWord; Old, New: PChar; Size: Integer);
    procedure CountLand;
    procedure BeginRecord(List: TLanList; Item, New, Neighbor: PChar; Id: Integer; var LastSite: Integer);
    procedure CodeList(List: TLanList; New: PChar; OldCount, NewCount: Integer);
    procedure CodeWorld(const New: TLanWorld);
    function Flag(Kind: TLanFlag; Value: Boolean): Boolean;
    function Number(Kind: TLanNumber; Value: Integer): Integer;
    procedure CodeFigures(New: PLanFigures; Ticked: Boolean);
    function GroundAt(X, Y: Integer): Integer;
    function SlopeAt(X, Y: Integer): Integer;
    function GroundKey(Key: LongWord; const Figure: TLanFigure; const Step: TLanStep): LongWord;
    procedure StoreStep(Key: LongWord; const Step: TLanStep);
    procedure LearnStep(const Figure: TLanFigure; const Doubt: TLanDoubt; const Step: TLanStep);
    function SeaTaken(Index, X, Y: Integer): Boolean;
    procedure PredictFigures;
    procedure PredictBirths;
    procedure PredictTick;
    function IsPredicted(const New: TLanFigures): Boolean;
    procedure LearnSteps;
    procedure DropGone;
    procedure AddBirth(const Figure: TLanFigure);
    procedure UsePredicted;
    procedure TakePredicted;
    function DayExpected: Boolean;
    procedure CountTick(NewDay: Boolean);
    procedure EndTick(NewDay: Boolean);
    procedure ReplaySea;
    procedure CodeRun;
    procedure KeepForeseen;
    procedure NoteStep(Index: Integer);
    function GrowsAfter(DayTicks: Integer): Boolean;
    procedure ForeseeTick;
    procedure LookAhead;
    procedure TakeAhead;
    procedure StepBack;
    function GetFigures: PLanFigures;
    procedure CodeOld(New: PLanFigures);
    function CodePlace(Kind, Place: Integer): Integer;
    procedure CodeNew(New: PLanFigures; Count: Integer);
  public
    constructor Create;
    destructor Destroy; override;
    procedure StartEncoding;
    procedure StartDecoding(const Body: AnsiString);
    procedure StartDecodingBuf(Data: Pointer; Bytes: Integer);
    { Copies only the foresight state from an encoder, replacing full mirror decode on the host. }
    procedure CopyForesightFrom(Source: TLanCoder);
    { Both games have these prices and building data, so the first world need not bring them. }
    procedure KnowStart(Start: PChar);
    procedure ForgetStart;
    { See Fetch: for Expects and CodeTick. }
    procedure FetchTick;
    { True if the guest works this tick out by itself. The next call must be CodeTick with the same values. }
    function Expects(New: PLanFigures; const Tick: TLanTick): Boolean;
    { New holds the figures after another tick, or is nil after the last one. False then. }
    function CodeTick(New: PLanFigures; var Tick: TLanTick): Boolean;
    { Moves the figures on by one tick that brings nothing the coder does not expect. The next message takes that back
      if the host's ticks were others. }
    procedure Foresee;
    procedure ForgetForeseen;
    property Foreseen: Integer read FForeseen;
    property ForeseenDays: Integer read FForeseenDays;
    { Rounds of palm growth, with those in foreseen ticks. }
    function ShownGrowths: Integer;
    { New becomes the coder's world, and Moved its figures. }
    procedure CodeReport(var Report: TLanReport; const New: TLanWorld; Moved: PLanFigures);
    property World: TLanWorld read FWorld;
    property HasWorld: Boolean read FHasWorld;
    property Turn: Integer read FTurn;
    function Differs(const New: TLanWorld): Boolean;
    function WorldBytes: Integer;
    { FNV-1a digest of confirmed header, map, length-prefixed lists and palm growths. }
    function WorldHash: LongWord;
    { Its parts one after the other. }
    function CopyWorld: AnsiString;
    { The last ones coded. }
    property Figures: PLanFigures read GetFigures;
    function FinishEncoding: AnsiString;
    { Returns pointer and length into internal buffer without allocating an AnsiString. }
    procedure FinishEncodingBuf(var Data: Pointer; var Bytes: Integer);
    procedure FinishDecoding;
  end;

function SameLanFigures(const A, B: TLanFigures): Boolean;
{ True if a player with this view sees the place, or nearly. }
function Sees(const View: TLanView; X, Y: Integer): Boolean;
{ Whether a player with this view sees the same in both. }
function LookAlike(const A, B: TLanFigures; const View: TLanView): Boolean;
{ Bytes before the first difference, or Size. }
function SameBytes(A, B: PChar; Size: Integer): Integer;
procedure NoteChange(var Changes: TLanChanges; Cell: Integer);
procedure NoteManyChanges(var Changes: TLanChanges);
{ Loads code or data into the caches without waiting for it. Between two ticks the game does so much else that little of
  what a tick needs is left there, and the processor gets many lines at once almost as fast as one. }
procedure Fetch(P: Pointer; Bytes: Integer);
{ Whether the changes since then are still there. }
function HasChanges(Changes: PLanChanges; Since: Integer): Boolean;
{ Lists the cells in which the grids differ, by rising number. When Old had so many changes and New so many, they were
  alike. World number 0 has no such notes. The later ones each compare another part of the map as well, so that a change
  which nobody noted does not last. }
function ListChangedCells(const Old, New: TLanWorld; OldChanges, NewChanges, Number: Integer;
  var Cells: TLanCells): Integer;
{ Data holds a world's parts one after the other. }
function WorldIn(const Data: AnsiString; Growths: Integer = 0): TLanWorld;
{ The random numbers for one round of palm growth. Both games draw them, so most palms grow without being sent. }
function GrowthSeed(Round: Integer): Integer;
{ The same for the places where a tick of the host's game may add a shark and a whale. }
function SeaSeed(Tick: Integer): Integer;

implementation

const
  ModelMask = 65535;
  InitialModelWord = Word($8000); { P = 32768 / 65536 (50%) }
  UnlikelyModelWord = 2048;
  { The low bits of a model count what it has seen. The more it has seen, the less the next bit moves it. }
  AgeMask = 7;
  Paces: array[0..AgeMask] of Byte = (1, 2, 2, 3, 3, 3, 4, 4);
  NextAges: array[0..AgeMask] of Byte = (1, 2, 3, 4, 5, 6, 7, 7);
  StepBits = 16;
  CodeBytes = SizeOf(LongWord);
  MaxRangeWord = LongWord($FFFFFFFF);
  Multiplier: LongWord = $2F0B4C47;
  Spreader: LongWord = $9E3779B1;
  KeyFactor = Integer($9E3779B1);
  CountsAt = LanHeaderBytes - SizeOf(TLanCounts);
  CoarseAt = LanGridBytes;
  RegionAt = CoarseAt + LanCoarseBytes;
  Water = 2;
  Sand = 0;
  Grass = 1;
  GrassSand = 4;
  WaterSlope = 16;
  MaxSlopeKind = 18;
  MaxTerrainHeight = 20;
  Empty = 255;
  Palm = 12;
  PalmFrames = 10; { a palm's variant is ten times that of the tile below, plus its age }
  PalmGrounds = [0, 1, 4];
  Decoration = 36;
  Bridges = 55; { ground kinds from here on }
  MaxGrowths = 10000; { max palm growth rounds replayed synchronously per message }
  MaxTotalGrowths = 1000000000; { absolute palm growth counter over a full multi-decade match }
  MaxTickRun = 2000000; { upper bound for a single decoded tick run }
  GrowthTicks = [3, 5]; { of a day; see SCHIRM.AnimationsTimerTimer }
  LongestDay = 100000; { ticks }
  UsualDay = 24; { ticks }
  UsualTickTime = 1600; { in the units of TLanReport }
  MostStartDays = 1000;
  LongRun = 32; { ticks }
  SteadyRun = 3; { after so many ticks as expected the encoder looks ahead }
  { Actor kinds (MAP.PAS) used by deterministic rule prediction. }
  Whale = 2;
  Shark = 3;
  Tennis = 4;
  PowerPlant = 26;
  SewagePlant = 27;
  Elephant = 28;
  Lion = 29;
  ConstructionSite = 38;
  Disco = 59;
  MostOfAKind = 10;
  FirstSlot = 47;
  LastCommonSlot = 1399;
  WhaleSteps = 28; { then it swims on by a tile }
  NewWhale = 48; { its first picture }
  LongestReplay = 30000; { ticks }
  MaxSeaTicks = 1000000000;
  WorldVersion = 7;
  HeaderDayAt = LanHeaderDayAt;
  HeaderMonthAt = LanHeaderMonthAt;
  HeaderYearAt = LanHeaderYearAt;
  StatusAt = 265; { the serial number, code and place of the status text, and the year }
  StatusBytes = 12;
  LedgerAt = 550;
  LedgerFields = 33;
  StandingAt = LedgerAt + LedgerFields * SizeOf(LongInt); { advertising, ratings and renovation }
  AccountsAt = 700;
  AccountsField = LedgerFields + (AccountsAt - StandingAt + SizeOf(LongInt) - 1) div SizeOf(LongInt);
  AccountsBytes = 116; { of each of the two companies }
  HistoryAt = AccountsAt + 2 * AccountsBytes;
  { Of GELDMENU.TFinanceHistoryTable and TFinanceAccountValues. }
  Samples = 120;
  SampleBytes = 32; { an amount for each company }
  GraphBytes = Samples * SampleBytes + 10; { and MaxValue, MinValue, Count and First }
  CashGraph = 0;
  WorthGraph = 1;
  GuestGraph = 2;
  RatingGraph = 3;
  YearAccounts = 13; { of the last year, then as many of this one, which end with the total }
  InterestAccount = 23;
  ChargeAccount = 24;
  FixedChargeAt = LanRulesAt + 4572 + 24 + 16 + 8 + 8;
    { behind the prices, buildings and other costs of LANWORLD.TWorldRules }
  DayField = AccountsField + (HistoryAt - AccountsAt) div SizeOf(LongInt);
  LastField = DayField + StatusBytes div SizeOf(LongInt);
  Bookings = 251; { from here on: what the game books at once }
  YearClosed = 251;
  MonthBooked = 252;
  SampleRecorded = 253;
  NoField = 254;
  OtherField = 255;
  MostStartChanges = 200;
  MostBookings = 3; { in one message }
  GuestCompanyAt = 2;
  CompanyCountAt = 4;
  MaxCompanies = 8;
  RatingsAt = 690;
  RulesPricesAt = LanRulesAt;
  RulesBuildingCount = 127;
  RulesPriceStride = 16;
  RulesBuildingsAt = RulesPricesAt + RulesBuildingCount * RulesPriceStride;
  RulesBuildingStride = 20;
  RulesRestAt = RulesBuildingsAt + RulesBuildingCount * RulesBuildingStride;
  RulesStatsAt = RulesRestAt + 64; { Finance(24)+4*LongInt(16)+Construction(8)+4*LongInt(16) }
  RulesStatsCount = 100;
  RulesStatsEnd = RulesStatsAt + RulesStatsCount * SizeOf(SmallInt);
  { Their place on the tile and picture follow the step count, their pace does not depend on their state. }
  Movers = [7..12, 17..22, 32..36, 46, 47];
  { Their picture and place on the tile come from their state. }
  Placed = [17..22, 32..36, 46];
  PlaneShadows = [10..12];
  { How sure a figure's next step is. }
  Unknown = 0;
  Habitual = 1;
  Known = 2;
  KnownGround = 3;
  Resting = 4;
  RuleStay = 5;
  RuleGone = 6;
  Missed = 8;
  Gone = 16;

  SlopeCornerDeltas: array[0..MaxSlopeKind, 0..2] of SmallInt = (
    (0, 1, 1), (-1, -1, 0), (0, -1, -1), (1, 1, 0),
    (0, 1, 0), (0, 0, 1), (-1, -1, -1), (1, 0, 0),
    (1, 2, 1), (-1, 0, 1), (-1, -2, -1), (1, 0, -1),
    (1, 1, 1), (-1, 0, 0), (0, -1, 0), (0, 0, -1),
    (0, 0, 0), (-1, 0, -1), (1, 0, 1));

  TerrainPathBounds: array[0..12, 0..3] of SmallInt = (
    (180, 180, 220, 220), (190, 125, 249, 180), (190, 70, 249, 125),
    (180, 30, 220, 70), (125, 1, 180, 60), (70, 1, 125, 60),
    (30, 30, 70, 70), (1, 70, 60, 125), (1, 125, 60, 180),
    (30, 180, 70, 220), (70, 190, 125, 249), (125, 190, 180, 249),
    (55, 55, 195, 195));

  WhaleSprites: array[0..27] of SmallInt = (
    48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59,
    53, 53, 53, 53, 53, 52, 51, 50, 49, 48,
    47, 47, 47, 47, 47, 47);

  MonthLengths: array[0..3, 1..12] of Byte = (
    (31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31));

type
  TContext = (cxFlag, cxNumber, cxHeadField, cxHeadGap, cxHeadValue, cxHeadSpent, cxHeadText, cxHeadSample, cxCounts,
    cxCount, cxOcean, cxHeight, cxCell,
    cxCoarse, cxRegion, cxMap, cxChanged, cxGap, cxNext, cxMask, cxCellValue, cxList, cxWhere, cxRecord, cxColumn,
      cxColumnValue, cxColumnSame, cxSite, cxSound,
    cxGuess, cxAllHit, cxHit, cxGone, cxSkip, cxWrong, cxPart, cxNewCount, cxNewSlot, cxNewKind, cxNewSkip, cxNewSame,
    cxNewPart, cxGrowth, cxPlace, cxRun, cxSeed, cxLz, cxBirth);
  PLanCounts = ^TLanCounts;
  TSeedBytes = array[0..3] of Byte;
  PLanStep = ^TLanStep;

var
  HasSSE2: Boolean;
  SlopeLut: array[-1..1, -1..1, -1..1] of Byte;
  { Always False between calls. }
  Marks: array[0..LanCells - 1] of Boolean;
  MarkedColumns: array[0..LanSide - 1] of Boolean;

procedure Fetch(P: Pointer; Bytes: Integer);
asm
  cmp HasSSE2, 0
  jz @done
@next:
  db $0F, $18, $08              { prefetcht0 [eax] }
  add eax, 64
  sub edx, 64
  jg @next
@done:
end;

function Mix(Hash: LongWord; Value: Integer): LongWord;
begin
  Hash := LongWord(Hash + LongWord(Value) + 1) * Multiplier;
  Result := Hash xor (Hash shr 15);
end;

function Hash1(Kind: TContext; A: Integer): LongWord;
begin
  Result := (LongWord(Ord(Kind) + 1) * Multiplier + LongWord(A) + 1) * Spreader;
end;

function Hash2(Kind: TContext; A, B: Integer): LongWord;
begin
  Result := ((LongWord(Ord(Kind) + 1) * Multiplier + LongWord(A) + 1) * Multiplier + LongWord(B) + 1) * Spreader;
end;

function Hash3(Kind: TContext; A, B, C: Integer): LongWord;
begin
  Result := (((LongWord(Ord(Kind) + 1) * Multiplier + LongWord(A) + 1) * Multiplier + LongWord(B) + 1) *
    Multiplier + LongWord(C) + 1) * Spreader;
end;

function Hash4(Kind: TContext; A, B, C, D: Integer): LongWord;
begin
  Result := ((((LongWord(Ord(Kind) + 1) * Multiplier + LongWord(A) + 1) * Multiplier + LongWord(B) + 1) *
    Multiplier + LongWord(C) + 1) * Multiplier + LongWord(D) + 1) * Spreader;
end;

procedure Damaged;
begin
  raise ELanData.Create('Damaged LAN message');
end;

function MinInt(A, B: Integer): Integer;
begin
  if A < B then Result := A else Result := B;
end;

function MaxInt32(A, B: Integer): Integer;
begin
  if A > B then Result := A else Result := B;
end;

function DetectSSE2: Boolean;
const
  PF_XMMI64_INSTRUCTIONS_AVAILABLE = 10;

  function HasCpuSSE2: Boolean;
  asm
    push ebx
    pushfd
    pop eax
    mov ecx, eax
    xor eax, $00200000
    push eax
    popfd
    pushfd
    pop eax
    push ecx
    popfd { restore original EFLAGS ID bit }
    xor eax, ecx
    jz @no
    mov eax, 1
    db $0F, $A2 { cpuid }
    test edx, $04000000 { bit 26 = SSE2 }
    setnz al
    pop ebx
    ret
  @no:
    xor al, al
    pop ebx
  end;

begin
  Result := HasCpuSSE2 and IsProcessorFeaturePresent(PF_XMMI64_INSTRUCTIONS_AVAILABLE);
end;

function SameBytes(A, B: PChar; Size: Integer): Integer;
asm
  test ecx, ecx
  jle @zero
  push ebx
  push esi
  push edi
  mov esi, eax
  mov edi, edx
  mov eax, ecx
  cmp HasSSE2, 0
  jz @no_sse2
  cmp ecx, 64
  jl @loop32_check
@sse64:
  db $F3, $0F, $6F, $06         { movdqu xmm0, [esi] }
  db $F3, $0F, $6F, $0F         { movdqu xmm1, [edi] }
  db $66, $0F, $74, $C1         { pcmpeqb xmm0, xmm1 }
  db $F3, $0F, $6F, $56, $10    { movdqu xmm2, [esi+16] }
  db $F3, $0F, $6F, $5F, $10    { movdqu xmm3, [edi+16] }
  db $66, $0F, $74, $D3         { pcmpeqb xmm2, xmm3 }
  db $66, $0F, $DB, $C2         { pand xmm0, xmm2 }
  db $F3, $0F, $6F, $66, $20    { movdqu xmm4, [esi+32] }
  db $F3, $0F, $6F, $6F, $20    { movdqu xmm5, [edi+32] }
  db $66, $0F, $74, $E5         { pcmpeqb xmm4, xmm5 }
  db $66, $0F, $DB, $C4         { pand xmm0, xmm4 }
  db $F3, $0F, $6F, $76, $30    { movdqu xmm6, [esi+48] }
  db $F3, $0F, $6F, $7F, $30    { movdqu xmm7, [edi+48] }
  db $66, $0F, $74, $F7         { pcmpeqb xmm6, xmm7 }
  db $66, $0F, $DB, $C6         { pand xmm0, xmm6 }
  db $66, $0F, $D7, $D0         { pmovmskb edx, xmm0 }
  cmp edx, $FFFF
  jne @loop32_check
  add esi, 64
  add edi, 64
  sub ecx, 64
  cmp ecx, 64
  jge @sse64
@no_sse2:
@loop32_check:
  cmp ecx, 32
  jl @dwords
@loop32:
  mov ebx, [esi]
  xor ebx, [edi]
  mov edx, [esi + 4]
  xor edx, [edi + 4]
  or ebx, edx
  mov edx, [esi + 8]
  xor edx, [edi + 8]
  or ebx, edx
  mov edx, [esi + 12]
  xor edx, [edi + 12]
  or ebx, edx
  jnz @dwords
  mov ebx, [esi + 16]
  xor ebx, [edi + 16]
  mov edx, [esi + 20]
  xor edx, [edi + 20]
  or ebx, edx
  mov edx, [esi + 24]
  xor edx, [edi + 24]
  or ebx, edx
  mov edx, [esi + 28]
  xor edx, [edi + 28]
  or ebx, edx
  jnz @second16
  add esi, 32
  add edi, 32
  sub ecx, 32
  cmp ecx, 32
  jge @loop32
  jmp @dwords
@second16:
  add esi, 16
  add edi, 16
  sub ecx, 16
@dwords:
  cmp ecx, 4
  jl @bytes
@loop4:
  mov edx, [esi]
  cmp edx, [edi]
  jne @bytes
  add esi, 4
  add edi, 4
  sub ecx, 4
  cmp ecx, 4
  jge @loop4
@bytes:
  test ecx, ecx
  jz @done
@loop1:
  mov dl, [esi]
  cmp dl, [edi]
  jne @done
  inc esi
  inc edi
  dec ecx
  jnz @loop1
@done:
  sub eax, ecx
  pop edi
  pop esi
  pop ebx
  ret
@zero:
  xor eax, eax
end;

function SameLanFigures(const A, B: TLanFigures): Boolean;
begin
  Result := (A.Count = B.Count) and
    (SameBytes(@A.Items, @B.Items, A.Count * SizeOf(TLanFigure)) = A.Count * SizeOf(TLanFigure));
end;

function Sees(const View: TLanView; X, Y: Integer): Boolean;
begin
  Dec(X, View.TileX);
  Dec(Y, View.TileY);
  Result := (Abs(X + Y) <= View.Sum + ViewMargin) and (Abs(X - Y) <= View.Difference + ViewMargin);
end;

function LookAlike(const A, B: TLanFigures; const View: TLanView): Boolean;
var
  I, J: Integer;

  function Seen(const Figure: TLanFigure): Boolean;
  begin
    Result := Sees(View, Figure.Parts[fpTileX], Figure.Parts[fpTileY]);
  end;

  function Alike(const A, B: TLanFigure): Boolean;
  begin
    Result := (A.Kind = B.Kind) and (PLongInt(@A.Parts)^ = PLongInt(@B.Parts)^) and
      (A.Parts[fpSprite] = B.Parts[fpSprite]) and (A.Parts[fpPixelX] = B.Parts[fpPixelX]) and
      (A.Parts[fpPixelY] = B.Parts[fpPixelY]) and (A.Parts[fpSecond] = B.Parts[fpSecond]) and
      (A.Parts[fpTail] = B.Parts[fpTail]) and
      (not (A.Kind in Placed) or (A.Value = B.Value) and (A.Parts[fpSelector] = B.Parts[fpSelector]) and
        (A.Parts[fpState] = B.Parts[fpState]));
  end;

begin
  Result := False;
  I := 0;
  J := 0;
  while (I < A.Count) or (J < B.Count) do
    if (J = B.Count) or (I < A.Count) and (A.Items[I].Slot < B.Items[J].Slot) then
    begin
      if Seen(A.Items[I]) then Exit;
      Inc(I);
    end
    else if (I = A.Count) or (B.Items[J].Slot < A.Items[I].Slot) then
    begin
      if Seen(B.Items[J]) then Exit;
      Inc(J);
    end
    else
    begin
      if not Alike(A.Items[I], B.Items[J]) and (Seen(A.Items[I]) or Seen(B.Items[J])) then Exit;
      Inc(I);
      Inc(J);
    end;
  Result := True;
end;

procedure NoteChange(var Changes: TLanChanges; Cell: Integer);
begin
  Changes.Cells[Changes.Count and High(Changes.Cells)] := Cell;
  Inc(Changes.Count);
end;

procedure NoteManyChanges(var Changes: TLanChanges);
begin
  Inc(Changes.Count, High(Changes.Cells) + 2);
end;

function HasChanges(Changes: PLanChanges; Since: Integer): Boolean;
begin
  Result := (Changes <> nil) and (Changes^.Count >= Since) and (Changes^.Count - Since <= High(Changes^.Cells) + 1);
end;

function ListChangedCells(const Old, New: TLanWorld; OldChanges, NewChanges, Number: Integer;
  var Cells: TLanCells): Integer;
var
  X, Cell, First, Count: Integer;
  Grid: TLanGrid;

  procedure MarkCell(Cell: Integer);
  begin
    Marks[Cell] := True;
    MarkedColumns[Cell div LanSide] := True;
  end;

  procedure MarkGrid(Grid: TLanGrid);
  var
    Cell, Last: Integer;
  begin
    Last := First + Count;
    Cell := First;
    repeat
      Inc(Cell, SameBytes(Old.Grids[Grid] + Cell, New.Grids[Grid] + Cell, Last - Cell));
      if Cell = Last then Exit;
      MarkCell(Cell);
      Inc(Cell);
    until Cell = Last;
  end;

  procedure MarkNoted(const Changes: TLanChanges; Since: Integer);
  var
    I, Cell: Integer;
    Grid: TLanGrid;
  begin
    for I := Since to Changes.Count - 1 do
    begin
      Cell := Changes.Cells[I and High(Changes.Cells)];
      for Grid := Low(Grid) to High(Grid) do
        if Old.Grids[Grid][Cell] <> New.Grids[Grid][Cell] then MarkCell(Cell);
    end;
  end;

begin
  First := 0;
  Count := LanCells;
  if (Number > 0) and HasChanges(Old.Changes, OldChanges) and HasChanges(New.Changes, NewChanges) then
  begin
    MarkNoted(Old.Changes^, OldChanges);
    MarkNoted(New.Changes^, NewChanges);
    First := Number mod ScanParts * LanCells div ScanParts;
    Count := (Number mod ScanParts + 1) * LanCells div ScanParts - First;
  end;
  for Grid := Low(Grid) to Pred(lgRating) do MarkGrid(Grid);
  if not Old.NotesRatings or not New.NotesRatings then
  begin
    First := 0;
    Count := LanCells;
  end;
  MarkGrid(lgRating);
  Result := 0;
  for X := 0 to LanSide - 1 do
    if MarkedColumns[X] then
    begin
      MarkedColumns[X] := False;
      for Cell := X * LanSide to X * LanSide + LanSide - 1 do
        if Marks[Cell] then
        begin
          Marks[Cell] := False;
          Cells[Result] := Cell;
          Inc(Result);
        end;
    end;
end;

function GridsIn(Map: PChar): TLanGrids;
var
  Grid: TLanGrid;
begin
  for Grid := Low(Grid) to High(Grid) do Result[Grid] := Map + Ord(Grid) * LanCells;
end;

function WorldIn(const Data: AnsiString; Growths: Integer): TLanWorld;
var
  List: TLanList;
  At: PChar;
begin
  Result.Header := PChar(Data);
  Result.Grids := GridsIn(Result.Header + LanHeaderBytes);
  Result.Coarse := Result.Header + LanHeaderBytes + CoarseAt;
  Result.Regions := Result.Header + LanHeaderBytes + RegionAt;
  Result.Growths := Growths;
  Result.Changes := nil;
  Result.NotesRatings := False;
  Result.Number := 0;
  FillChar(Result.IslandSeed, SizeOf(Result.IslandSeed), 0);
  At := Result.Header + LanHeaderBytes + LanMapBytes;
  for List := Low(List) to High(List) do
  begin
    Result.Lists[List] := At;
    Inc(At, PLanCounts(Result.Header + CountsAt)^[List] * LanRecordBytes[List]);
  end;
end;

function GrowthSeed(Round: Integer): Integer;
begin
  Result := Integer(LongWord(Round) * Spreader);
end;

function SeaSeed(Tick: Integer): Integer;
begin
  Result := Integer(LongWord(Tick) * Multiplier);
end;

{ Deterministic sprite for simple counter-driven actor kinds (OBJEKT.AdvanceActorSlotState). }
function RuleActorSprite(Kind, TileX, TileY, Counter: Integer; var Sprite: SmallInt): Boolean;
begin
  Result := True;
  case Kind of
    Tennis: Sprite := ((Counter + TileX + TileY) mod 10) + 24;
    Whale: Sprite := WhaleSprites[Counter mod 28];
    Shark: Sprite := ((Counter + TileX + TileY) mod 12) + 35;
    PowerPlant: Sprite := Counter + 227;
    SewagePlant: Sprite := Counter div 2 + 239;
    Elephant: Sprite := Counter + 259;
    Lion: Sprite := Counter + 267;
    30: Sprite := Counter + 275;
    31: Sprite := Counter + 283;
    ConstructionSite: Sprite := Counter + 339;
    39: Sprite := Counter div 2 + 359;
    40: Sprite := Counter mod 8 + 364;
    41: Sprite := Counter + 372;
    48: Sprite := Counter + 432;
    49: Sprite := Counter + 438;
    50: Sprite := Counter + 447;
    51: Sprite := Counter + 454;
    52: Sprite := Counter + 461;
    Disco: Sprite := Counter mod 2 + 502;
  else
    Result := False;
  end;
end;

procedure FillWords(Dst: Pointer; Count: Integer; Value: Word);
var
  V32: LongWord;
begin
  V32 := LongWord(Value) or (LongWord(Value) shl 16);
  asm
    push edi
    mov edi, Dst
    mov eax, V32
    mov ecx, Count
    shr ecx, 1
    rep stosd
    test Count, 1
    jz @done
    stosw
  @done:
    pop edi
  end;
end;

constructor TLanCoder.Create;
var
  Long: Boolean;
begin
  inherited Create;
  FillWords(@FHashModels, Length(FHashModels), InitialModelWord);
  FillWords(@FFlagModels, SizeOf(FFlagModels) div 2, UnlikelyModelWord);
  for Long := False to True do
  begin
    FFlagModels[Long, lfHit] := InitialModelWord;
    FFlagModels[Long, lfOnTime] := InitialModelWord;
  end;
  FillWords(@FHitModels, SizeOf(FHitModels) div 2, InitialModelWord);
  FillWords(@FGoneModels, Length(FGoneModels), InitialModelWord);
  FillWords(@FSkipModels, Length(FSkipModels), InitialModelWord);
  SetLength(FSteps, 1 shl StepBits);
  FFigures := AllocMem(SizeOf(TLanFigures));
  FKnown := AllocMem(SizeOf(TLanFigures));
  FNext := AllocMem(SizeOf(TLanFigures));
  FOutCap := 4096;
  GetMem(FOutBuf, FOutCap);
  FGroundPtr := @FMap[Ord(lgGround) * LanCells];
  FSlopePtr := @FMap[Ord(lgSlope) * LanCells];
  FSyncStepFull := True;
  DescribeWorld;
end;

destructor TLanCoder.Destroy;
begin
  if FOutBuf <> nil then FreeMem(FOutBuf);
  FreeMem(FFigures);
  FreeMem(FKnown);
  FreeMem(FNext);
  inherited Destroy;
end;

procedure TLanCoder.GrowOutBuf(Need: Integer);
var
  NewCap: Integer;
begin
  if Need < 0 then raise EOutOfMemory.Create('LAN output buffer overflow');
  NewCap := FOutCap;
  while NewCap < Need do
    if NewCap > MaxInt div 2 then NewCap := Need
    else NewCap := NewCap * 2;
  ReallocMem(FOutBuf, NewCap);
  FOutCap := NewCap;
end;

procedure TLanCoder.DescribeWorld;
var
  List: TLanList;
begin
  FWorld.Header := FHeader;
  FWorld.Grids := GridsIn(FMap);
  FWorld.Coarse := @FMap[CoarseAt];
  FWorld.Regions := @FMap[RegionAt];
  for List := Low(List) to High(List) do FWorld.Lists[List] := PChar(FLists[List]);
  FWorld.Growths := FGrowths;
  FWorld.Changes := @FChanges;
  FWorld.NotesRatings := True;
  FWorld.Number := FWorlds - 1;
end;

function TLanCoder.WorldBytes: Integer;
var
  List: TLanList;
begin
  Result := SizeOf(FHeader) + SizeOf(FMap);
  for List := Low(List) to High(List) do Inc(Result, Length(FLists[List]));
end;

function TLanCoder.WorldHash: LongWord;
const
  FnvOffsetBasis = LongWord($811C9DC5);
  FnvPrime = LongWord($01000193);
var
  List: TLanList;
  Len: LongWord;

  procedure MixBytes(Data: PChar; Bytes: Integer);
  var
    I: Integer;
    P: PByteBuf;
  begin
    if Bytes <= 0 then Exit;
    P := PByteBuf(Data);
    for I := 0 to Bytes - 1 do
      Result := (Result xor P^[I]) * FnvPrime;
  end;

begin
  Result := FnvOffsetBasis;
  MixBytes(@FHeader, SizeOf(FHeader));
  MixBytes(@FMap, SizeOf(FMap));
  for List := Low(List) to High(List) do
  begin
    Len := Length(FLists[List]);
    MixBytes(PChar(@Len), SizeOf(Len));
    if Len > 0 then MixBytes(PChar(FLists[List]), Len);
  end;
  MixBytes(PChar(@FGrowths), SizeOf(FGrowths));
end;

function TLanCoder.CopyWorld: AnsiString;
var
  List: TLanList;
  At: Integer;
begin
  SetLength(Result, WorldBytes);
  Move(FHeader, Result[1], SizeOf(FHeader));
  Move(FMap, Result[1 + SizeOf(FHeader)], SizeOf(FMap));
  At := 1 + SizeOf(FHeader) + SizeOf(FMap);
  for List := Low(List) to High(List) do
    if Length(FLists[List]) > 0 then
    begin
      Move(FLists[List][1], Result[At], Length(FLists[List]));
      Inc(At, Length(FLists[List]));
    end;
end;

procedure TLanCoder.StartEncoding;
begin
  FDecoding := False;
  FAt := 0;
  FLow := 0;
  FHigh := MaxRangeWord;
  FRun := 0;
  FLaterRun := False;
  FLongRun := False;
end;

procedure TLanCoder.StartDecodingBuf(Data: Pointer; Bytes: Integer);
var
  I: Integer;
  B: Byte;
begin
  FRunRead := False;
  FKept := 0;
  FLaterRun := False;
  FLongRun := False;
  FDecoding := True;
  FInPtr := PByteBuf(Data);
  FInLen := Bytes;
  FAt := 0;
  FLow := 0;
  FHigh := MaxRangeWord;
  FCode := 0;
  for I := 1 to CodeBytes do
  begin
    if FAt < FInLen then B := FInPtr^[FAt] else B := 0;
    Inc(FAt);
    FCode := (FCode shl 8) or B;
  end;
end;

procedure TLanCoder.StartDecoding(const Body: AnsiString);
begin
  FInHold := Body;
  if Length(FInHold) > 0 then StartDecodingBuf(@FInHold[1], Length(FInHold))
  else StartDecodingBuf(nil, 0);
end;

{ The encoder works several ticks out while what that needs is in the cache, and later only compares them. The world
  changes when they come. What does not come was for nothing, so it is no more ticks than have come as expected. }
procedure TLanCoder.LookAhead;
var
  Count: Integer;
begin
  FAheadUsed := 0;
  Count := 0;
  while FAhead < MinInt(AheadTicks, FRun) do
  begin
    FAheads[FAhead].First := Count;
    FAheads[FAhead].NewDay := DayExpected;
    ForeseeTick;
    FAheads[FAhead].Grows := GrowsAfter(FClock.DayTicks);
    if Length(FAheadItems) < Count + FFigures^.Count then SetLength(FAheadItems, 2 * (Count + FFigures^.Count));
    Move(FFigures^.Items, FAheadItems[Count], FFigures^.Count * SizeOf(TLanFigure));
    Inc(Count, FFigures^.Count);
    Inc(FAhead);
  end;
  FAheads[FAhead].First := Count;
end;

procedure TLanCoder.TakeAhead;
var
  I: Integer;
begin
  with FAheads[FAheadUsed] do
  begin
    if NewDay then AdvanceHeaderDay;
    if Grows then GrowPalms;
  end;
  Inc(FAheadUsed);
  if FAheadUsed < FAhead then Exit;
  for I := 0 to FReplacedCount - 1 do NoteStep(FReplaced[I].Index);
  FReplacedCount := 0;
  FForeseen := 0;
  FForeseenDays := 0;
  FForeseenGrowths := 0;
  FAhead := 0;
end;

{ To the last tick that came. }
procedure TLanCoder.StepBack;
var
  I: Integer;
begin
  if FAhead = 0 then Exit;
  FAhead := 0;
  ForgetForeseen;
  for I := 0 to FAheadUsed - 1 do
  begin
    PredictTick;
    TakePredicted;
    CountTick(FAheads[I].NewDay);
  end;
end;

function TLanCoder.GetFigures: PLanFigures;
begin
  StepBack;
  Result := FFigures;
end;

procedure TLanCoder.CopyForesightFrom(Source: TLanCoder);
var
  I, Idx: Integer;
  Slot: Word;
begin
  Source.StepBack;
  ForgetForeseen;
  FPredicted := False;
  FHasWorld := Source.FHasWorld;
  FIsGameWorld := Source.FIsGameWorld;
  FGroundPtr := @Source.FMap[Ord(lgGround) * LanCells];
  FSlopePtr := @Source.FMap[Ord(lgSlope) * LanCells];
  FFigures^.Count := Source.FFigures^.Count;
  if FFigures^.Count > 0 then
  begin
    Move(Source.FFigures^.Items[0], FFigures^.Items[0], FFigures^.Count * SizeOf(TLanFigure));
    for I := 0 to FFigures^.Count - 1 do
    begin
      Slot := FFigures^.Items[I].Slot;
      FLastSteps[Slot] := Source.FLastSteps[Slot];
    end;
  end;
  FClock := Source.FClock;
  if Source.FSyncStepFull then
  begin
    Move(Source.FSteps[0], FSteps[0], Length(FSteps) * SizeOf(TLanStoredStep));
    Source.FSyncStepFull := False;
    Source.FSyncStepCount := 0;
  end
  else
  begin
    for I := 0 to Source.FSyncStepCount - 1 do
    begin
      Idx := Source.FSyncSteps[I];
      FSteps[Idx] := Source.FSteps[Idx];
    end;
    Source.FSyncStepCount := 0;
  end;
end;

function TLanCoder.BitState(var Model: Word; Value: Boolean): Boolean;
var
  P, Low, High, Middle, Code: LongWord;
  At: Integer;
begin
  P := Model;
  Low := FLow;
  High := FHigh;
  Middle := Low + ((High - Low) shr 16) * P;
  if FDecoding then
  begin
    Code := FCode;
    Result := Code <= Middle;
    if Result then
    begin
      High := Middle;
      Model := Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
    end
    else
    begin
      Low := Middle + 1;
      Model := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
    end;
    if (Low xor High) < $01000000 then
    begin
      At := FAt;
      repeat
        if At < FInLen then Code := (Code shl 8) or FInPtr^[At] else Code := Code shl 8;
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      until (Low xor High) >= $01000000;
      FAt := At;
      FCode := Code;
    end;
  end
  else
  begin
    Result := Value;
    if Result then
    begin
      High := Middle;
      Model := Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
    end
    else
    begin
      Low := Middle + 1;
      Model := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
    end;
    if (Low xor High) < $01000000 then
    begin
      At := FAt;
      repeat
        if At >= FOutCap then GrowOutBuf(At + 4);
        FOutBuf^[At] := Byte(Low shr 24);
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      until (Low xor High) >= $01000000;
      FAt := At;
    end;
  end;
  FLow := Low;
  FHigh := High;
end;

function TLanCoder.Bit(Context: LongWord; Value: Boolean): Boolean;
begin
  Result := BitState(FHashModels[((Context xor (Context shr 16)) * Spreader) shr 16], Value);
end;

function TLanCoder.ByteValue(Context: LongWord; Value: Byte): Byte;
var
  Bits, Base, P, Low, High, Middle, Code: LongWord;
  I, At, Idx: Integer;
begin
  Base := ((Context xor (Context shr 16)) * Multiplier) shr 16;
  Low := FLow;
  High := FHigh;
  At := FAt;
  Bits := 1;
  if FDecoding then
  begin
    Code := FCode;
    for I := 7 downto 0 do
    begin
      Idx := (Base + Bits) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      if Code <= Middle then
      begin
        High := Middle;
        FHashModels[Idx] :=
          Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Bits := Bits * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Bits := Bits * 2;
      end;
      while (Low xor High) < $01000000 do
      begin
        if At < FInLen then Code := (Code shl 8) or FInPtr^[At] else Code := Code shl 8;
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      end;
    end;
    FCode := Code;
  end
  else
  begin
    if At + 32 > FOutCap then GrowOutBuf(At + 32);
    for I := 7 downto 0 do
    begin
      Idx := (Base + Bits) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      if Odd(Value shr I) then
      begin
        High := Middle;
        FHashModels[Idx] :=
          Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Bits := Bits * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Bits := Bits * 2;
      end;
      while (Low xor High) < $01000000 do
      begin
        FOutBuf^[At] := Byte(Low shr 24);
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      end;
    end;
  end;
  FLow := Low;
  FHigh := High;
  FAt := At;
  Result := Byte(Bits);
end;

{ The length of the number, then its digits. }
function TLanCoder.Digits(Context, Value: LongWord): LongWord;
var
  Count, I, At, Idx: Integer;
  Digit, Shifted, Base, SubBase, P, Low, High, Middle, Code: LongWord;
  More: Boolean;
begin
  Base := ((Context xor (Context shr 16)) * Multiplier) shr 16;
  Low := FLow;
  High := FHigh;
  At := FAt;
  Count := 0;
  if FDecoding then
  begin
    Code := FCode;
    while Count < 32 do
    begin
      Idx := (Base + LongWord(Count)) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      More := Code <= Middle;
      if More then
      begin
        High := Middle;
        FHashModels[Idx] :=
          Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
      end;
      while (Low xor High) < $01000000 do
      begin
        if At < FInLen then Code := (Code shl 8) or FInPtr^[At] else Code := Code shl 8;
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      end;
      if not More then Break;
      Inc(Count);
    end;
    if Count = 32 then
    begin
      FLow := Low; FHigh := High; FAt := At; FCode := Code;
      Result := MaxRangeWord;
      Exit;
    end;
    SubBase := (Base + LongWord(Count + 1) * 67) and ModelMask;
    Result := 1;
    for I := Count - 1 downto 0 do
    begin
      if Result < 32 then Digit := Result else Digit := 32 + I;
      Idx := (SubBase + Digit) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      if Code <= Middle then
      begin
        High := Middle;
        FHashModels[Idx] :=
          Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Result := Result * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Result := Result * 2;
      end;
      while (Low xor High) < $01000000 do
      begin
        if At < FInLen then Code := (Code shl 8) or FInPtr^[At] else Code := Code shl 8;
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      end;
    end;
    FCode := Code;
  end
  else
  begin
    if At + 256 > FOutCap then GrowOutBuf(At + 256);
    if Value = MaxRangeWord then Shifted := 0 else Shifted := Value + 1;
    while Count < 32 do
    begin
      if Value = MaxRangeWord then More := True
      else More := (Count < 31) and (Shifted shr (Count + 1) <> 0);
      Idx := (Base + LongWord(Count)) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      if More then
      begin
        High := Middle;
        FHashModels[Idx] :=
          Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
      end;
      while (Low xor High) < $01000000 do
      begin
        FOutBuf^[At] := Byte(Low shr 24);
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      end;
      if not More then Break;
      Inc(Count);
    end;
    if Count = 32 then
    begin
      FLow := Low; FHigh := High; FAt := At;
      Result := MaxRangeWord;
      Exit;
    end;
    SubBase := (Base + LongWord(Count + 1) * 67) and ModelMask;
    Result := 1;
    for I := Count - 1 downto 0 do
    begin
      if Result < 32 then Digit := Result else Digit := 32 + I;
      Idx := (SubBase + Digit) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      if Odd(Shifted shr I) then
      begin
        High := Middle;
        FHashModels[Idx] :=
          Word((P + (($FFFF - P) shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Result := Result * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word((P - (P shr Paces[P and AgeMask])) and not AgeMask or NextAges[P and AgeMask]);
        Result := Result * 2;
      end;
      while (Low xor High) < $01000000 do
      begin
        FOutBuf^[At] := Byte(Low shr 24);
        Inc(At);
        Low := Low shl 8;
        High := (High shl 8) or 255;
      end;
    end;
  end;
  FLow := Low;
  FHigh := High;
  FAt := At;
  Dec(Result);
end;

function TLanCoder.Signed(Context: LongWord; Value: Integer): Integer;
var
  Folded: LongWord;
begin
  if Value < 0 then Folded := LongWord(not Value) * 2 + 1 else Folded := LongWord(Value) * 2;
  Folded := Digits(Context, Folded);
  if Odd(Folded) then Result := not Integer(Folded shr 1) else Result := Folded shr 1;
end;

function TLanCoder.Guess(Kind: Integer; Context: LongWord; Value: Byte): Byte;
var
  Entry: ^TLanGuess;
begin
  Entry := @FGuesses[LongWord(Context * Spreader) shr 20];
  if Bit(Hash2(cxGuess, Kind, Entry^.Hits), Value = Entry^.Value) then
  begin
    if Entry^.Hits < 3 then Inc(Entry^.Hits);
  end
  else
  begin
    Entry^.Value := ByteValue(Hash2(cxGuess, Kind, -1), Value);
    Entry^.Hits := 1;
  end;
  Result := Entry^.Value;
end;

function TLanCoder.Flag(Kind: TLanFlag; Value: Boolean): Boolean;
begin
  Result := BitState(FFlagModels[FLongRun, Kind], Value);
end;

function TLanCoder.Number(Kind: TLanNumber; Value: Integer): Integer;
begin
  Result := Signed(Hash1(cxNumber, Ord(Kind)), Value);
end;

procedure TLanCoder.KnowStart(Start: PChar);
begin
  Move(Start^, FHeader, LanHeaderBytes);
  FKnowsStart := True;
end;

procedure TLanCoder.ForgetStart;
begin
  FKnowsStart := False;
end;

{ Whether the header is so close to that of a new match that its changes are shorter than its runs. }
function IsNewMatch(Start, New: PChar): Boolean;
var
  I, Changed: Integer;
begin
  Changed := 0;
  for I := 0 to LanRulesAt - 1 do Inc(Changed, Ord(Start[I] <> New[I]));
  Result := Changed <= MostStartChanges;
end;

{ Structured first-header coder: exploits TWorldRules column structure (Prices, Buildings, StatisticsMatrix) and
  zero/4-byte-repeat runs in History, falling back to zero/4-byte RLE for non-game headers. }
procedure TLanCoder.CodeFirstHeader(New: PChar);
var
  Structured: Boolean;
  PVal: array[0..3] of LongInt;
  BVal: array[0..9] of SmallInt;
  Prev32, Cur32, Delta32: LongInt;
  Prev16, Cur16, Delta16, PrevDelta16: Integer;
  R, C: Integer;

  procedure CodeSpanRle(StartAt, EndAt: Integer);
  var
    I, Z, RLen: Integer;
    RawLen: LongWord;
    B: Byte;
  begin
    I := StartAt;
    while I < EndAt do
    begin
      Z := 0;
      if not FDecoding then
        while (I + Z < EndAt) and (New[I + Z] = #0) do Inc(Z);
      if Bit(Hash1(cxLz, 1), Z > 0) then
      begin
        RawLen := Digits(Hash1(cxLz, 2), Z - 1);
        if RawLen >= LongWord(EndAt - I) then Damaged;
        Z := 1 + Integer(RawLen);
        FillChar(FHeader[I], Z, 0);
        Inc(I, Z);
        Continue;
      end;
      RLen := 0;
      if not FDecoding and (I >= StartAt + 4) and (I + 4 <= EndAt) and
        (PLongInt(New + I)^ = PLongInt(New + I - 4)^) then
      begin
        RLen := 4;
        while (I + RLen < EndAt) and (New[I + RLen] = New[I + RLen - 4]) do Inc(RLen);
      end;
      if (I >= StartAt + 4) and (I + 4 <= EndAt) and Bit(Hash1(cxLz, 3), RLen >= 4) then
      begin
        RawLen := Digits(Hash1(cxLz, 4), RLen - 4);
        if RawLen > LongWord(EndAt - I - 4) then Damaged;
        RLen := 4 + Integer(RawLen);
        for Z := 0 to RLen - 1 do FHeader[I + Z] := FHeader[I + Z - 4];
        Inc(I, RLen);
        Continue;
      end;
      if FDecoding then B := 0 else B := Ord(New[I]);
      FHeader[I] := Char(ByteValue(Hash1(cxLz, 50 + (I and 3)), B));
      Inc(I);
    end;
  end;

begin
  Structured := Bit(Hash1(cxLz, 0), not FDecoding and (PWord(New)^ = WorldVersion));
  if not Structured then
  begin
    CodeSpanRle(0, CountsAt);
    Exit;
  end;
  if Bit(Hash1(cxLz, 6), not FDecoding and FKnowsStart) then
  begin
    { As many days as the sea has moved. }
    FIsGameWorld := True;
    if FClock.SeaTicks < MostStartDays * UsualDay then
      for R := 1 to FClock.SeaTicks div UsualDay do AdvanceHeaderDay;
    if Bit(Hash1(cxLz, 7), not FDecoding and IsNewMatch(FHeader, New)) then CodeHeaderChanges(New, 0, CountsAt)
    else
    begin
      CodeSpanRle(0, LanRulesAt);
      CodeHeaderChanges(New, LanRulesAt, CountsAt);
    end;
    Exit;
  end;
  CodeSpanRle(0, RulesPricesAt);
  { Prices: 127 x 4 LongInts, col 3 relative to col 2, 1st-order row deltas. }
  for C := 0 to 3 do
  begin
    Prev32 := 0;
    for R := 0 to RulesBuildingCount - 1 do
    begin
      if not FDecoding then
      begin
        Move((New + RulesPricesAt + R * RulesPriceStride)^, PVal, 16);
        Cur32 := PVal[C];
        if C = 3 then Dec(Cur32, PVal[2]);
        Delta32 := Cur32 - Prev32;
      end
      else
        Delta32 := 0;
      if Bit(Hash2(cxLz, 10, C), Delta32 = 0) then
        Cur32 := Prev32
      else
        Cur32 := Prev32 + Signed(Hash2(cxLz, 11, C), Delta32);
      Prev32 := Cur32;
      if FDecoding then
      begin
        if C = 3 then Inc(Cur32, PLongInt(@FHeader[RulesPricesAt + R * RulesPriceStride + 8])^);
        PLongInt(@FHeader[RulesPricesAt + R * RulesPriceStride + C * 4])^ := Cur32;
      end
      else
      begin
        if C = 3 then Inc(Cur32, PVal[2]);
        PLongInt(@FHeader[RulesPricesAt + R * RulesPriceStride + C * 4])^ := Cur32;
      end;
    end;
  end;
  { Buildings: 127 x 10 SmallInts, col 1 relative to col 0, 2nd-order delta check. }
  for C := 0 to 9 do
  begin
    Prev16 := 0;
    PrevDelta16 := 0;
    for R := 0 to RulesBuildingCount - 1 do
    begin
      if not FDecoding then
      begin
        Move((New + RulesBuildingsAt + R * RulesBuildingStride)^, BVal, 20);
        Cur16 := BVal[C];
        if C = 1 then Dec(Cur16, BVal[0]);
        Delta16 := Cur16 - Prev16;
      end
      else
        Delta16 := 0;
      if Bit(Hash2(cxLz, 20, C), Delta16 = 0) then
        Delta16 := 0
      else if Bit(Hash2(cxLz, 21, C), Delta16 = PrevDelta16) then
        Delta16 := PrevDelta16
      else
        Delta16 := Signed(Hash2(cxLz, 22, C), Delta16);
      Cur16 := SmallInt(Prev16 + Delta16);
      Prev16 := Cur16;
      PrevDelta16 := Delta16;
      if C = 1 then Inc(Cur16, PSmallInt(@FHeader[RulesBuildingsAt + R * RulesBuildingStride])^);
      PSmallInt(@FHeader[RulesBuildingsAt + R * RulesBuildingStride + C * 2])^ := SmallInt(Cur16);
    end;
  end;
  { FinanceTerms + ConstructionCosts + scalar costs. }
  CodeSpanRle(RulesRestAt, RulesStatsAt);
  { StatisticsMatrix: 100 SmallInts, 1st-order delta. }
  Prev16 := 0;
  for R := 0 to RulesStatsCount - 1 do
  begin
    if not FDecoding then
      Delta16 := PSmallInt(New + RulesStatsAt + R * 2)^ - Prev16
    else
      Delta16 := 0;
    if Bit(Hash1(cxLz, 30), Delta16 = 0) then Delta16 := 0
    else Delta16 := Signed(Hash1(cxLz, 31), Delta16);
    Cur16 := SmallInt(Prev16 + Delta16);
    Prev16 := Cur16;
    PSmallInt(@FHeader[RulesStatsAt + R * 2])^ := SmallInt(Cur16);
  end;
  CodeSpanRle(RulesStatsEnd, CountsAt);
end;

{ The amounts and other fields that change in play have numbers. }
function HeaderFieldAt(Field: Integer): Integer;
begin
  case Field of
    0..LedgerFields - 1: Result := LedgerAt + Field * SizeOf(LongInt);
    LedgerFields..AccountsField - 1: Result := StandingAt + (Field - LedgerFields) * SizeOf(LongInt);
    AccountsField..DayField - 1: Result := AccountsAt + (Field - AccountsField) * SizeOf(LongInt);
    DayField: Result := HeaderDayAt;
    DayField + 1..LastField: Result := StatusAt + (Field - DayField - 1) * SizeOf(LongInt);
  else
    Result := -1;
  end;
end;

function HeaderFieldOf(At: Integer): Integer;
begin
  if (At >= AccountsAt) and (At < HistoryAt) then Result := AccountsField + (At - AccountsAt) div SizeOf(LongInt)
  else if (At >= StandingAt) and (At < AccountsAt) then Result := LedgerFields + (At - StandingAt) div SizeOf(LongInt)
  else if (At >= LedgerAt) and (At < StandingAt) then Result := (At - LedgerAt) div SizeOf(LongInt)
  else if (At >= StatusAt) and (At < StatusAt + StatusBytes) then
    Result := DayField + 1 + (At - StatusAt) div SizeOf(LongInt)
  else if (At = HeaderDayAt) or (At = HeaderMonthAt) then Result := DayField
  else Result := OtherField;
end;

{ GELDMENU.RecordFinanceHistorySample }
procedure TLanCoder.RecordSample(New: PChar);
var
  Graph, Company, Value: Integer;
  Data, Sample, Last: PChar;
  Most, Least: PLongInt;

  function Amount(Row: PChar; Company: Integer): PLongInt;
  begin
    Result := PLongInt(Row + Company * SizeOf(LongInt));
  end;

begin
  for Graph := CashGraph to RatingGraph do
  begin
    Data := @FHeader[HistoryAt + Graph * GraphBytes];
    Most := PLongInt(Data + Samples * SampleBytes);
    Least := PLongInt(Data + Samples * SampleBytes + 4);
    Value := Ord(Data[GraphBytes - 2]) + Ord(Data[GraphBytes - 1]);
    Sample := Data + Value mod Samples * SampleBytes;
    Last := Data + (Value + Samples - 1) mod Samples * SampleBytes;
    for Company := 0 to MinInt(Ord(FHeader[CompanyCountAt]), MaxCompanies) - 1 do
    begin
      case Graph of
        CashGraph: Value := Amount(@FHeader[LedgerAt], Company)^ - Amount(@FHeader[LedgerAt + SampleBytes], Company)^;
        { What the buildings are worth changes little in a month. }
        WorthGraph:
          Value := Amount(Sample - GraphBytes, Company)^ + Amount(Last, Company)^ - Amount(Last - GraphBytes, Company)^;
        GuestGraph: Value := Amount(@FHeader[LedgerAt + 3 * SampleBytes], Company)^;
      else
        Value := Ord(FHeader[RatingsAt + Company]);
      end;
      if not FDecoding then Amount(Sample, Company)^ := Amount(New + (Sample - PChar(@FHeader)), Company)^;
      Inc(Value, Signed(Hash1(cxHeadSample, Graph), Amount(Sample, Company)^ - Value));
      Amount(Sample, Company)^ := Value;
      if Graph = RatingGraph then Continue;
      Most^ := MaxInt32(Value, Most^);
      if Graph = GuestGraph then Most^ := (Most^ + 1) div 2 * 2
      else
      begin
        Least^ := MinInt(Value, Least^);
        Most^ := MaxInt32(-Least^, Most^);
        Least^ := MinInt(Least^, -Most^);
      end;
    end;
    if Ord(Data[GraphBytes - 2]) < Samples then Inc(Data[GraphBytes - 2])
    else Data[GraphBytes - 1] := Char((Ord(Data[GraphBytes - 1]) + 1) mod Samples);
  end;
end;

{ GELDMENU.RollFinanceAccountValues }
procedure TLanCoder.CloseYear;
var
  Company, I, Total: Integer;
  Accounts: PChar;
begin
  for Company := 0 to MinInt(Ord(FHeader[GuestCompanyAt]), 2) - 1 do
  begin
    Accounts := @FHeader[AccountsAt + Company * AccountsBytes];
    Total := 0;
    for I := YearAccounts to 2 * YearAccounts - 2 do Inc(Total, PLongInt(Accounts + I * SizeOf(LongInt))^);
    PLongInt(Accounts + (2 * YearAccounts - 1) * SizeOf(LongInt))^ := Total;
    Move(Accounts[YearAccounts * SizeOf(LongInt)], Accounts^, YearAccounts * SizeOf(LongInt));
    FillChar(Accounts[YearAccounts * SizeOf(LongInt)], YearAccounts * SizeOf(LongInt), 0);
  end;
end;

{ ABRECHNE.RunMonthlyAccountingPhase 4, without what depends on the buildings. }
procedure TLanCoder.BookMonth;
var
  Company, Interest, Fixed: Integer;
  Accounts: PChar;
begin
  Fixed := PLongInt(@FHeader[FixedChargeAt])^;
  for Company := 0 to MinInt(Ord(FHeader[CompanyCountAt]), MaxCompanies) - 1 do
  begin
    Interest := PLongInt(@FHeader[LedgerAt + 2 * SampleBytes + Company * SizeOf(LongInt)])^;
    if Company < MinInt(Ord(FHeader[GuestCompanyAt]), 2) then
    begin
      Accounts := @FHeader[AccountsAt + Company * AccountsBytes];
      Dec(PLongInt(Accounts + InterestAccount * SizeOf(LongInt))^, Interest);
      Dec(PLongInt(Accounts + ChargeAccount * SizeOf(LongInt))^, Fixed);
      Inc(Interest, Fixed);
    end
    else Interest := Interest div 6;
    Dec(PLongInt(@FHeader[LedgerAt + Company * SizeOf(LongInt)])^, Interest);
  end;
end;

{ What the game has booked and the header does not have yet. }
function TLanCoder.NextBooking(New: PChar): Integer;
const
  FirstCount = HistoryAt + GraphBytes - 2;
  Interest = AccountsAt + InterestAccount * SizeOf(LongInt);
var
  Booked: Integer;
begin
  Result := NoField;
  if PWord(New)^ <> WorldVersion then Exit;
  if PWord(New + FirstCount)^ <> PWord(@FHeader[FirstCount])^ then Result := SampleRecorded
  else if not CompareMem(New + AccountsAt, @FHeader[AccountsAt], YearAccounts * SizeOf(LongInt)) then Result :=
    YearClosed
  else
  begin
    Booked := PLongInt(@FHeader[Interest])^ - PLongInt(New + Interest)^;
    if (Booked > 0) and (Booked = PLongInt(@FHeader[LedgerAt + 2 * SampleBytes])^) then Result := MonthBooked;
  end;
end;

{ What changed between two places: fields as differences, everything else as bytes after the number of unchanged ones.
  An account mostly changes by as much as the balance of its company. }
procedure TLanCoder.CodeHeaderChanges(New: PChar; At, EndAt: Integer);
var
  Field, Last, Next, Size, Same, Company, I, Delta: Integer;
  RawSkip, RawSize: LongWord;
  Spent: array[0..1] of Integer;
  Before: Byte;
begin
  Last := OtherField;
  Spent[0] := 0;
  Spent[1] := 0;
  if FHasWorld then
    for I := 1 to MostBookings do
    begin
      if FDecoding then Field := NoField else Field := NextBooking(New);
      if not Bit(Hash1(cxHeadField, -I), Field <> NoField) then Break;
      Field := Bookings + ByteValue(Hash1(cxHeadField, NoField), Field - Bookings);
      case Field of
        SampleRecorded: RecordSample(New);
        YearClosed: CloseYear;
        MonthBooked: BookMonth;
      else
        Damaged;
      end;
    end;
  repeat
    Field := NoField;
    Next := At;
    if not FDecoding then
    begin
      Inc(Next, SameBytes(@FHeader[At], New + At, EndAt - At));
      if Next < EndAt then
      begin
        Field := HeaderFieldOf(Next);
        if (Field <> OtherField) and
          ((HeaderFieldAt(Field) < At) or (HeaderFieldAt(Field) + SizeOf(LongInt) > EndAt)) then Field := OtherField;
      end;
    end;
    Field := ByteValue(Hash1(cxHeadField, Last), Field);
    if Field = NoField then Break;
    if Field = OtherField then
    begin
      Size := 1;
      if not FDecoding then
      begin
        Same := 0;
        I := Next;
        while (I < EndAt) and (Same < SizeOf(LongInt)) do
        begin
          if FHeader[I] = New[I] then Inc(Same) else Same := 0;
          Inc(I);
          if Same = 0 then Size := I - Next;
        end;
      end;
      RawSkip := Digits(Hash1(cxHeadGap, Last), Next - At);
      if RawSkip >= LongWord(EndAt - At) then Damaged;
      Next := At + Integer(RawSkip);
      RawSize := Digits(Hash1(cxHeadGap, NoField), Size - 1);
      if RawSize >= LongWord(EndAt - Next) then Damaged;
      Size := 1 + Integer(RawSize);
      Before := 0;
      for I := Next to Next + Size - 1 do
      begin
        if not FDecoding then FHeader[I] := New[I];
        Before := ByteValue(Hash1(cxHeadText, Before shr 5), Ord(FHeader[I]));
        FHeader[I] := Char(Before);
      end;
      At := Next + Size;
    end
    else
    begin
      Next := HeaderFieldAt(Field);
      if (Next < At) or (Next + SizeOf(LongInt) > EndAt) then Damaged;
      Delta := 0;
      if not FDecoding then Delta := PLongInt(New + Next)^ - PLongInt(@FHeader[Next])^;
      Company := -1;
      if (Field >= AccountsField) and (Field < DayField) then Company := Ord(Next >= AccountsAt + AccountsBytes);
      if (Company >= 0) and (Spent[Company] <> 0) and
        Bit(Hash1(cxHeadSpent, 0), Delta = Spent[Company]) then Delta := Spent[Company]
      else Delta := Signed(Hash1(cxHeadValue, Field), Delta);
      if Company >= 0 then Dec(Spent[Company], Delta)
      else if Field <= High(Spent) then Spent[Field] := Delta;
      Inc(PLongInt(@FHeader[Next])^, Delta);
      At := Next + SizeOf(LongInt);
    end;
    Last := Field;
  until False;
end;

{ Deterministic terrain slope lookup from 4 corner heights (MAP.UpdateAllTerrainSlopes). }
function ComputeSlopeFromCorners(HeightNW, HeightW, HeightN, HeightCenter: Integer): Byte;
var
  DeltaNorth, DeltaNorthWest, DeltaWest: Integer;
begin
  if (HeightNW or HeightW or HeightN or HeightCenter) = 0 then
  begin
    Result := WaterSlope;
    Exit;
  end;
  DeltaNorth := HeightN - HeightCenter; { [X, Y-1] - [X, Y] }
  DeltaNorthWest := HeightNW - HeightCenter; { [X-1, Y-1] - [X, Y] }
  DeltaWest := HeightW - HeightCenter; { [X-1, Y] - [X, Y] }
  if (DeltaNorth >= -1) and (DeltaNorth <= 1) and
     (DeltaNorthWest >= -1) and (DeltaNorthWest <= 1) and
     (DeltaWest >= -1) and (DeltaWest <= 1) then
  begin
    Result := SlopeLut[DeltaNorth, DeltaNorthWest, DeltaWest];
    Exit;
  end;
  if (DeltaNorth = 1) and (DeltaNorthWest = 2) and (DeltaWest = 1) then Result := 8
  else if (DeltaNorth = -1) and (DeltaNorthWest = -2) and (DeltaWest = -1) then Result := 10
  else Result := MaxSlopeKind + 1;
end;

{ What MAP.ApplyInitialCoarseMapEffects makes of an untouched island. }
procedure DeriveCoarse(Map, Coarse: PChar);
var
  X, Y, Cell, Percent, CenterX, CenterY, I, J, Distance, Value, Scale, Idx: Integer;
  Grounds, Slopes: PChar;
begin
  FillChar(Coarse^, LanCoarseBytes, 127);
  Grounds := Map + Ord(lgGround) * LanCells;
  Slopes := Map + Ord(lgSlope) * LanCells;
  for X := 0 to LanSide - 1 do
  begin
    CenterX := X shr 1;
    Cell := X * LanSide;
    for Y := 0 to LanSide - 1 do
    begin
      Percent := 100;
      case Ord(Grounds[Cell]) of
        0: if Map[Cell] <= #1 then Percent := 101;
        Water: if Ord(Slopes[Cell]) <> WaterSlope then Percent := 108;
        Bridges..255: Percent := 112;
      end;
      if Percent = 101 then
      begin
        { For Percent=101, distances 1..3 yield (1*(4-d) div 4)=0 -> no change; only distance 0 updates. }
        Idx := CenterX * LanCoarseSide + (Y shr 1);
        Value := (Ord(Coarse[Idx]) * 101 + 50) div 100;
        if Value > 255 then Value := 255;
        Coarse[Idx] := Char(Value);
      end
      else if Percent <> 100 then
      begin
        CenterY := Y shr 1;
        for I := MaxInt32(0, CenterX - 3) to MinInt(LanCoarseSide - 1, CenterX + 3) do
          for J := MaxInt32(0, CenterY - 3) to MinInt(LanCoarseSide - 1, CenterY + 3) do
          begin
            Distance := Abs(I - CenterX) + Abs(J - CenterY);
            if Distance > 3 then Continue;
            Scale := (Percent - 100) * (4 - Distance) div 4 + 100;
            Idx := I * LanCoarseSide + J;
            Value := (Ord(Coarse[Idx]) * Scale + 50) div 100;
            if Value < 2 then Value := 2 else if Value > 255 then Value := 255;
            Coarse[Idx] := Char(Value);
          end;
      end;
      Inc(Cell);
    end;
  end;
end;

{ Exact match to MAP.RebuildLandRegions: deterministic half-width flood-fill from lgHeight. }
procedure DeriveRegions(Heights: PChar; RegionsOut: PChar);
const
  UnassignedId = $FFFF;
type
  TWordGrid = array[0..LanCoarseSide - 1, 0..LanSide - 1] of Word;
  PWordGrid = ^TWordGrid;
var
  Regions: PWordGrid;
  PendingX, PendingY, PendingStep: array[0..LanCells - 1] of Byte;
  NextRegionId: Word;
  ScanCol, ScanRow: Integer;

  function H(X, Y: Integer): Byte;
  begin
    Result := Ord(Heights[X * LanSide + Y]);
  end;

  procedure FloodFill(StartX, StartY: Byte);
  var
    TX, TY, Step: Byte;
    PendingCount: Integer;
  begin
    PendingCount := 0;
    TX := StartX;
    TY := StartY;
    Step := 0;
    while True do
    begin
      case Step of
        0:
          begin
            Regions^[TX shr 1, TY] := NextRegionId;
            Step := 1;
          end;
        1:
          if (TX and 1) = 0 then
          begin
            if (TY > 0) and (H(TX, TY - 1) > 0) and (Regions^[TX shr 1, TY - 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2;
                Inc(PendingCount);
              Dec(TY); Step := 0;
            end
            else if (TY > 0) and (TX + 1 < LanSide) and (H(TX + 1, TY) > 0) and (H(TX + 1, TY - 1) > 0) and
              (Regions^[TX shr 1, TY - 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2;
                Inc(PendingCount);
              Inc(TX); Dec(TY); Step := 0;
            end
            else Step := 2;
          end
          else if (TY > 0) and (H(TX, TY - 1) > 0) and (Regions^[TX shr 1, TY - 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2;
              Inc(PendingCount);
            Dec(TY); Step := 0;
          end
          else if (TY > 0) and (H(TX - 1, TY) > 0) and (H(TX - 1, TY - 1) > 0) and
            (Regions^[TX shr 1, TY - 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2;
              Inc(PendingCount);
            Dec(TX); Dec(TY); Step := 0;
          end
          else Step := 2;
        2:
          if (TX and 1) = 0 then
          begin
            if (TY + 1 < LanSide) and (H(TX, TY + 1) > 0) and (Regions^[TX shr 1, TY + 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3;
                Inc(PendingCount);
              Inc(TY); Step := 0;
            end
            else if (TY + 1 < LanSide) and (TX + 1 < LanSide) and (H(TX + 1, TY) > 0) and (H(TX + 1, TY + 1) > 0) and
              (Regions^[TX shr 1, TY + 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3;
                Inc(PendingCount);
              Inc(TX); Inc(TY); Step := 0;
            end
            else Step := 3;
          end
          else if (TY + 1 < LanSide) and (H(TX, TY + 1) > 0) and (Regions^[TX shr 1, TY + 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3;
              Inc(PendingCount);
            Inc(TY); Step := 0;
          end
          else if (TY + 1 < LanSide) and (H(TX - 1, TY) > 0) and (H(TX - 1, TY + 1) > 0) and
            (Regions^[TX shr 1, TY + 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3;
              Inc(PendingCount);
            Dec(TX); Inc(TY); Step := 0;
          end
          else Step := 3;
        3:
          if (TX and 1) = 0 then
          begin
            if (TX > 0) and (H(TX - 1, TY) > 0) and (Regions^[(TX shr 1) - 1, TY] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 4;
                Inc(PendingCount);
              Dec(TX); Step := 0;
            end
            else Step := 4;
          end
          else if (TX >= 2) and (H(TX - 1, TY) > 0) and (H(TX - 2, TY) > 0) and
            (Regions^[(TX shr 1) - 1, TY] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 4;
              Inc(PendingCount);
            Dec(TX, 2); Step := 0;
          end
          else Step := 4;
        4:
          if (TX and 1) = 0 then
          begin
            if (TX + 2 < LanSide) and (H(TX + 1, TY) > 0) and (H(TX + 2, TY) > 0) and
              (Regions^[(TX shr 1) + 1, TY] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 5;
                Inc(PendingCount);
              Inc(TX, 2); Step := 0;
            end
            else Step := 5;
          end
          else if (TX + 1 < LanSide) and (H(TX + 1, TY) > 0) and
            (Regions^[(TX shr 1) + 1, TY] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 5;
              Inc(PendingCount);
            Inc(TX); Step := 0;
          end
          else Step := 5;
        5:
          begin
            if PendingCount = 0 then Break;
            Dec(PendingCount);
            TX := PendingX[PendingCount];
            TY := PendingY[PendingCount];
            Step := PendingStep[PendingCount];
          end;
      end;
    end;
  end;

begin
  Regions := PWordGrid(RegionsOut);
  FillChar(Regions^, LanRegionBytes, $FF);
  NextRegionId := 1;
  for ScanRow := 0 to LanSide - 1 do
    for ScanCol := 0 to LanSide - 1 do
      if (ScanCol and 1) = 0 then
      begin
        if (H(ScanCol, ScanRow) = 0) and (Regions^[ScanCol shr 1, ScanRow] = UnassignedId) then
          Regions^[ScanCol shr 1, ScanRow] := 0;
        if (H(ScanCol, ScanRow) > 0) and (Regions^[ScanCol shr 1, ScanRow] = UnassignedId) then
        begin
          FloodFill(ScanCol, ScanRow);
          Inc(NextRegionId);
        end;
      end
      else if (H(ScanCol, ScanRow) > 0) and (Regions^[ScanCol shr 1, ScanRow] = 0) then
      begin
        FloodFill(ScanCol, ScanRow);
        Inc(NextRegionId);
      end;
end;

{ Reproduces MAP.InitializeMapTerrain up through PopulateTerrainVariantsAndPalmTrees. }
procedure TLanCoder.GenerateSeededIsland(var Seed: TLanIslandSeed);
type
  TLocalWordGrid = array[-50..50, -50..50] of Word;
  TPoint2 = record X, Y: Integer; end;
var
  Heights, Grounds, Structures, Slopes, Variants, Owners, Ratings: PChar;
  PolyMask, PolyBackup: TLocalWordGrid;
  SavedSeed: LongInt;
  X, Y, Cell, MinH, MaxH, Diff, I, J, SegPct, PolyX, PolyY, ExtraCount: Integer;
  PathPts: array[0..12] of TPoint2;

  procedure RaiseRec(RX, RY: Integer);
  var
    C: Integer;
  begin
    C := RX * LanSide + RY;
    Inc(Heights[C]);
    if Ord(Heights[C]) - Ord(Heights[(RX + 1) * LanSide + RY]) = 2 then RaiseRec(RX + 1, RY);
    if Ord(Heights[C]) - Ord(Heights[RX * LanSide + RY + 1]) = 2 then RaiseRec(RX, RY + 1);
    if Ord(Heights[C]) - Ord(Heights[(RX - 1) * LanSide + RY]) = 2 then RaiseRec(RX - 1, RY);
    if Ord(Heights[C]) - Ord(Heights[RX * LanSide + RY - 1]) = 2 then RaiseRec(RX, RY - 1);
  end;

  function RaiseWithinBounds(VX, VY: Integer): Word;
  var
    HV: Integer;
  begin
    HV := Ord(Heights[VX * LanSide + VY]);
    if (HV < MaxTerrainHeight) and (HV <= 250 - VX - 2) and (HV <= VY - 2) and
       (HV <= VX - 2) and (HV <= 250 - VY - 2) then
    begin
      RaiseRec(VX, VY);
      Result := 0;
    end
    else Result := 1;
  end;

  procedure LowerRec(RX, RY: Integer);
  var
    C: Integer;
  begin
    C := RX * LanSide + RY;
    Dec(Heights[C]);
    if Ord(Heights[(RX + 1) * LanSide + RY]) - Ord(Heights[C]) = 2 then LowerRec(RX + 1, RY);
    if Ord(Heights[RX * LanSide + RY + 1]) - Ord(Heights[C]) = 2 then LowerRec(RX, RY + 1);
    if Ord(Heights[(RX - 1) * LanSide + RY]) - Ord(Heights[C]) = 2 then LowerRec(RX - 1, RY);
    if Ord(Heights[RX * LanSide + RY - 1]) - Ord(Heights[C]) = 2 then LowerRec(RX, RY - 1);
  end;

  procedure LowerAboveZero(VX, VY: Integer);
  begin
    if Heights[VX * LanSide + VY] > #0 then LowerRec(VX, VY);
  end;

  procedure RasterEdge(A, B: TPoint2);
  var
    Tmp: TPoint2;
    Axis: Integer;
    Slope, Cross, Num: Double;
  begin
    if Abs(B.Y - A.Y) > Abs(B.X - A.X) then
    begin
      if A.Y > B.Y then begin Tmp := A; A := B; B := Tmp; end;
      Num := B.X - A.X;
      Slope := Num / (B.Y - A.Y);
      Cross := A.X;
      PolyMask[A.X, A.Y] := 1;
      for Axis := A.Y + 1 to B.Y do
      begin
        Cross := Cross + Slope;
        PolyMask[Round(Cross), Axis] := 1;
      end;
    end
    else
    begin
      if A.X > B.X then begin Tmp := A; A := B; B := Tmp; end;
      Num := B.Y - A.Y;
      Slope := Num / (B.X - A.X);
      Cross := A.Y;
      PolyMask[A.X, A.Y] := 1;
      for Axis := A.X + 1 to B.X do
      begin
        Cross := Cross + Slope;
        PolyMask[Axis, Round(Cross)] := 1;
      end;
    end;
  end;

  procedure RaisePolygon(CX, CY, Radius: Integer);
  var
    C00, C10, C01, C11: TPoint2;
    OX, OY, FirstX, LastX, ColBase: Integer;
  begin
    Radius := MinInt(Radius, 50);
    if (CX <= Radius) or (CY <= Radius) or (250 - Radius <= CX) or (250 - Radius <= CY) then Exit;
    for OX := -Radius to Radius do
    begin
      ColBase := (OX + CX) * LanSide + CY;
      for OY := -Radius to Radius do
      begin
        PolyMask[OX, OY] := 0;
        PolyBackup[OX, OY] := Ord(Heights[ColBase + OY]);
      end;
    end;
    C00.X := -(Random(Radius) + 1); C00.Y := -(Random(Radius) + 1);
    C10.X := Random(Radius) + 1;    C10.Y := -(Random(Radius) + 1);
    C01.X := -(Random(Radius) + 1); C01.Y := Random(Radius) + 1;
    C11.X := Random(Radius) + 1;    C11.Y := Random(Radius) + 1;
    RasterEdge(C00, C01);
    RasterEdge(C10, C11);
    RasterEdge(C00, C10);
    RasterEdge(C01, C11);
    for OY := -Radius to Radius do
    begin
      OX := -Radius;
      while (OX <= Radius) and (PolyMask[OX, OY] = 0) do Inc(OX);
      if OX < Radius then
      begin
        FirstX := OX;
        OX := Radius;
        while (OX > FirstX) and (PolyMask[OX, OY] = 0) do Dec(OX);
        LastX := OX;
        for OX := FirstX to LastX do PolyMask[OX, OY] := 1;
      end;
    end;
    for OX := -Radius to Radius do
    begin
      ColBase := (OX + CX) * LanSide + CY;
      for OY := -Radius to Radius do
        if PolyMask[OX, OY] <> 0 then
          repeat
          until (Integer(1 + PolyBackup[OX, OY]) <= Ord(Heights[ColBase + OY])) or
            (Ord(Heights[ColBase + OY]) >= MaxTerrainHeight) or
            (RaiseWithinBounds(OX + CX, OY + CY) <> 0);
    end;
  end;

  procedure ScatterCircle(CX, CY, CircleR, Odds, PolyLimit: Integer);
  var
    RSq, TX, TY, PR: Integer;
  begin
    RSq := CircleR * CircleR;
    PolyLimit := MinInt(39, PolyLimit);
    if (Odds <= 0) or (PolyLimit <= 4) then Exit;
    for TX := CX - CircleR to CX + CircleR do
      for TY := CY - CircleR to CY + CircleR do
        if ((TX - CX) * (TX - CX) + (TY - CY) * (TY - CY) <= RSq) and (Random(Odds) = 0) then
        begin
          PR := Random(PolyLimit - 4) + 4;
          if (PR >= 1) and (PR <= 49) then RaisePolygon(TX, TY, PR);
        end;
  end;

begin
  Heights := @FMap[Ord(lgHeight) * LanCells];
  Grounds := @FMap[Ord(lgGround) * LanCells];
  Structures := @FMap[Ord(lgStructure) * LanCells];
  Slopes := @FMap[Ord(lgSlope) * LanCells];
  Variants := @FMap[Ord(lgVariant) * LanCells];
  Owners := @FMap[Ord(lgOwner) * LanCells];
  Ratings := @FMap[Ord(lgRating) * LanCells];
  FillChar(Heights^, LanCells, 0);
  FillChar(Grounds^, LanCells, Water);
  FillChar(Structures^, LanCells, Empty);
  FillChar(Slopes^, LanCells, WaterSlope);
  FillChar(Variants^, LanCells, 0);
  FillChar(Owners^, LanCells, 0);
  FillChar(Ratings^, LanCells, 0);

  SavedSeed := RandSeed;
  try
    RandSeed := Seed.TerrainSeed;
    case Seed.Mode of
      1: { ClosedPath }
        begin
          for I := 0 to 11 do
          begin
            PathPts[I].X := TerrainPathBounds[I, 0] + Random(TerrainPathBounds[I, 2] - TerrainPathBounds[I, 0]);
            PathPts[I].Y := TerrainPathBounds[I, 1] + Random(TerrainPathBounds[I, 3] - TerrainPathBounds[I, 1]);
          end;
          PathPts[12] := PathPts[0];
          for I := 0 to 11 do
          begin
            for J := 1 to Seed.Params[0] do
            begin
              SegPct := Random(101);
              PolyX := (PathPts[I + 1].X - PathPts[I].X) * SegPct div 100 + PathPts[I].X +
                Random(Seed.Params[1]) - (Seed.Params[1] div 2);
              PolyY := (PathPts[I + 1].Y - PathPts[I].Y) * SegPct div 100 + PathPts[I].Y +
                Random(Seed.Params[1]) - (Seed.Params[1] div 2);
              RaisePolygon(PolyX, PolyY, Random(Seed.Params[2]) + 1);
            end;
            for J := 1 to Seed.Params[3] do
            begin
              SegPct := Random(101);
              PolyX := (PathPts[I + 1].X - PathPts[I].X) * SegPct div 100 + PathPts[I].X +
                Random(Seed.Params[4]) - (Seed.Params[1] div 2);
              PolyY := (PathPts[I + 1].Y - PathPts[I].Y) * SegPct div 100 + PathPts[I].Y +
                Random(Seed.Params[4]) - (Seed.Params[1] div 2);
              RaisePolygon(PolyX, PolyY, Random(Seed.Params[5]) + 1);
            end;
          end;
          ExtraCount := Random(30) + 20;
          for I := 1 to ExtraCount do
            RaisePolygon((TerrainPathBounds[12, 2] - TerrainPathBounds[12, 0]) * Random(101) div
              100 + TerrainPathBounds[12, 0],
              (TerrainPathBounds[12, 3] - TerrainPathBounds[12, 1]) * Random(101) div 100 + TerrainPathBounds[12, 1],
              Random(3) + 2);
        end;
      2: { Scattered }
        for I := 1 to 20 do
          ScatterCircle(Random(200) + 25, Random(200) + 25,
            Random(10) + Seed.Params[0], Random(15) + Seed.Params[1], 15);
      3: { Central }
        begin
          ScatterCircle(125, 125, Seed.Params[0], Seed.Params[1], 35);
          ScatterCircle(Random(50) + 100, Random(50) + 100, Seed.Params[0] - 30, Seed.Params[2], 20);
        end;
    end;

    { SmoothTerrainHeights }
    for X := 1 to 249 do
      for Y := 1 to 249 do
      begin
        Diff := Ord(Heights[X * LanSide + Y]) * 4 - Ord(Heights[(X - 1) * LanSide + Y]) -
          Ord(Heights[X * LanSide + Y - 1]) - Ord(Heights[(X + 1) * LanSide + Y]) - Ord(Heights[X * LanSide + Y + 1]);
        if Diff >= 3 then LowerAboveZero(X, Y)
        else if Diff <= -3 then RaiseWithinBounds(X, Y);
      end;
    for X := 249 downto 1 do
      for Y := 249 downto 1 do
      begin
        Diff := Ord(Heights[X * LanSide + Y]) * 4 - Ord(Heights[(X - 1) * LanSide + Y]) -
          Ord(Heights[X * LanSide + Y - 1]) - Ord(Heights[(X + 1) * LanSide + Y]) - Ord(Heights[X * LanSide + Y + 1]);
        if Diff >= 3 then LowerAboveZero(X, Y)
        else if Diff <= -3 then RaiseWithinBounds(X, Y);
      end;

    { UpdateAllTerrainSlopes + RefreshTerrainTile }
    for Y := 1 to 249 do
      for X := 1 to 249 do
      begin
        Cell := X * LanSide + Y;
        MaxH := MaxInt32(MaxInt32(Ord(Heights[Cell]), Ord(Heights[Cell - 1])),
          MaxInt32(Ord(Heights[Cell - LanSide]), Ord(Heights[Cell - LanSide - 1])));
        if MaxH = 0 then
        begin
          Slopes[Cell] := Char(WaterSlope);
          Grounds[Cell] := Char(Water);
        end
        else
        begin
          Slopes[Cell] := Char(ComputeSlopeFromCorners(Ord(Heights[Cell - LanSide - 1]),
            Ord(Heights[Cell - LanSide]), Ord(Heights[Cell - 1]), Ord(Heights[Cell])));
          MinH := MinInt(MinInt(Ord(Heights[Cell]), Ord(Heights[Cell - 1])),
            MinInt(Ord(Heights[Cell - LanSide]), Ord(Heights[Cell - LanSide - 1])));
          case MinH of
            0: Grounds[Cell] := Char(Water);
            1: if MaxH >= 3 then begin Grounds[Cell] := Char(GrassSand); Variants[Cell] := #1; end
               else Grounds[Cell] := Char(Sand);
            2: if MaxH >= 3 then begin Grounds[Cell] := Char(GrassSand); Variants[Cell] := #0; end
               else Grounds[Cell] := Char(Sand);
          else
            Grounds[Cell] := Char(Grass);
          end;
        end;
      end;

    { PopulateTerrainVariantsAndPalmTrees. The host's game goes on with the same random numbers. }
    if not Bit(Hash1(cxSeed, 4), Seed.PalmSeed = RandSeed) then RandSeed := Signed(Hash1(cxSeed, 7), Seed.PalmSeed);
    for Y := 1 to 249 do
      for X := 1 to 249 do
      begin
        Cell := X * LanSide + Y;
        if Ord(Grounds[Cell]) in PalmGrounds then
        begin
          if Ord(Grounds[Cell]) <> GrassSand then
            if Ord(Slopes[Cell]) = WaterSlope then
              case Random(6) of
                0..2: Variants[Cell] := #0;
                3: Variants[Cell] := #1;
                4: Variants[Cell] := #2;
                5: Variants[Cell] := #3;
              end
            else
              Variants[Cell] := Char(Random(2));
          if Ord(Structures[Cell]) = Empty then
            if Random(100) < Seed.PalmChance then
            begin
              Structures[Cell] := Char(Palm);
              Variants[Cell] := Char(Ord(Variants[Cell]) * PalmFrames + Random(PalmFrames));
            end;
        end;
      end;
    GenerateRivers(Seed.Rivers);
  finally
    RandSeed := SavedSeed;
  end;
end;

{ What MAP.GenerateRivers does, with the random numbers that follow the palms. Moving ground fails, and changes nothing,
  if it would touch a river or reach too far. }
procedure TLanCoder.GenerateRivers(Count: Integer);
const
  EditRadius = 36;
  MostTries = 1500;
  LastInterior = LanSide - 2;
  LastRiver = 94;
  LowestSource = 4;
  Sources = 87;
  Blocked = $FFFF;
var
  Heights, Grounds, Structures, Slopes, Variants: PChar;
  Undo: array of Integer; { cells raised or lowered, and those that lost a palm, as not Cell }
  UndoCount, MiddleX, MiddleY, MinX, MinY, MaxX, MaxY: Integer;
  X, Y, Way: Integer;
  Failed: Boolean;

  function HeightAt(X, Y: Integer): Integer;
  begin
    if (X < 0) or (Y < 0) or (X >= LanSide) or (Y >= LanSide) then Result := 0
    else Result := Ord(Heights[X * LanSide + Y]);
  end;

  function Lowest(X, Y: Integer): Integer;
  begin
    Result := MinInt(MinInt(HeightAt(X, Y), HeightAt(X, Y - 1)), MinInt(HeightAt(X - 1, Y), HeightAt(X - 1, Y - 1)));
  end;

  function Highest(X, Y: Integer): Integer;
  begin
    Result :=
      MaxInt32(MaxInt32(HeightAt(X, Y), HeightAt(X, Y - 1)), MaxInt32(HeightAt(X - 1, Y), HeightAt(X - 1, Y - 1)));
  end;

  function IsRiver(X, Y: Integer): Boolean;
  begin
    Result := GroundAt(X, Y) >= Bridges;
  end;

  procedure Note(Entry: Integer);
  begin
    if UndoCount = Length(Undo) then SetLength(Undo, 2 * UndoCount + 256);
    Undo[UndoCount] := Entry;
    Inc(UndoCount);
  end;

  { The kind of ground that the heights make, unless a palm stands there. }
  procedure Refresh(X, Y: Integer);
  var
    Cell, Frames: Integer;
  begin
    Cell := X * LanSide + Y;
    if Ord(Structures[Cell]) <> Empty then Exit;
    case Lowest(X, Y) of
      0: Grounds[Cell] := Char(Water);
      1, 2:
        if Highest(X, Y) >= 3 then
        begin
          Grounds[Cell] := Char(GrassSand);
          Variants[Cell] := Char(2 - Lowest(X, Y));
          Exit;
        end
        else Grounds[Cell] := Char(Sand);
    else
      Grounds[Cell] := Char(Grass);
    end;
    if Ord(Grounds[Cell]) = Water then Frames := 1
    else if Ord(Slopes[Cell]) = WaterSlope then Frames := 4
    else Frames := 2;
    if Ord(Variants[Cell]) >= Frames then Variants[Cell] := #0;
  end;

  { Up is 1 or -1. The neighbors follow if they would lie two steps away. }
  procedure MoveVertex(X, Y, Up: Integer);
  var
    AtX, AtY, Cell: Integer;
  begin
    if Failed then Exit;
    Failed := (Abs(X - MiddleX) >= EditRadius) or (Abs(Y - MiddleY) >= EditRadius) or
      (X < 1) or (Y < 1) or (X > LastInterior) or (Y > LastInterior);
    if Failed then Exit;
    for AtY := Y to Y + 1 do
      for AtX := X to X + 1 do
      begin
        Cell := AtX * LanSide + AtY;
        if Ord(Structures[Cell]) = Palm then
        begin
          Structures[Cell] := Char(Empty);
          Note(not Cell);
        end;
        Failed := Failed or (Ord(Grounds[Cell]) in [Bridges..LastRiver]);
      end;
    if Failed then Exit;
    Cell := X * LanSide + Y;
    Inc(Heights[Cell], Up);
    Note(Cell);
    MinX := MinInt(MinX, X);
    MinY := MinInt(MinY, Y);
    MaxX := MaxInt32(MaxX, X);
    MaxY := MaxInt32(MaxY, Y);
    if (Ord(Heights[Cell]) - HeightAt(X + 1, Y)) * Up = 2 then MoveVertex(X + 1, Y, Up);
    if (Ord(Heights[Cell]) - HeightAt(X, Y + 1)) * Up = 2 then MoveVertex(X, Y + 1, Up);
    if (Ord(Heights[Cell]) - HeightAt(X - 1, Y)) * Up = 2 then MoveVertex(X - 1, Y, Up);
    if (Ord(Heights[Cell]) - HeightAt(X, Y - 1)) * Up = 2 then MoveVertex(X, Y - 1, Up);
  end;

  procedure LevelVertex(X, Y, Target: Integer);
  var
    Up, I, AtX, AtY, Cell, Height: Integer;
  begin
    if Failed then Exit;
    Failed := (X < 1) or (Y < 1) or (X > LastInterior) or (Y > LastInterior);
    while not Failed and (HeightAt(X, Y) <> Target) do
    begin
      Height := HeightAt(X, Y);
      if Height < Target then Up := 1 else Up := -1;
      Failed := (Up = 1) and ((Height >= MaxTerrainHeight) or
        (Height > MinInt(MinInt(X, LanSide - 1 - X), MinInt(Y, LanSide - 1 - Y)) - 2));
      if Failed then Exit;
      MiddleX := X;
      MiddleY := Y;
      MinX := X;
      MaxX := X;
      MinY := Y;
      MaxY := Y;
      UndoCount := 0;
      MoveVertex(X, Y, Up);
      if Failed then
      begin
        for I := UndoCount - 1 downto 0 do
          if Undo[I] < 0 then Structures[not Undo[I]] := Char(Palm) else Dec(Heights[Undo[I]], Up);
        Exit;
      end;
      for AtY := MinY to MaxY + 1 do
        for AtX := MinX to MaxX + 1 do
        begin
          Cell := AtX * LanSide + AtY;
          Slopes[Cell] := Char(ComputeSlopeFromCorners(HeightAt(AtX - 1, AtY - 1), HeightAt(AtX - 1, AtY),
            HeightAt(AtX, AtY - 1), HeightAt(AtX, AtY)));
          if (Ord(Grounds[Cell]) < Bridges) and (AtX < LanSide) and (AtY < LanSide) then Refresh(AtX, AtY);
        end;
    end;
  end;

  { The heights of the sides that the river comes from (In the way it flows) and goes to. }
  procedure LevelCell(X, Y, Way, From, Into: Integer);
  var
    Corner, AtX, AtY, Target: Integer;
  begin
    for Corner := 0 to 3 do
    begin
      AtX := X - Corner and 1;
      AtY := Y - Corner shr 1;
      case Way of
        0: if AtY = Y then Target := Into else Target := From;
        1: if AtX = X then Target := Into else Target := From;
        2: if AtY = Y then Target := From else Target := Into;
      else
        if AtX = X then Target := From else Target := Into;
      end;
      LevelVertex(AtX, AtY, Target);
    end;
  end;

  procedure Step(var X, Y: Integer; Way: Integer);
  begin
    case Way of
      0: Inc(Y);
      1: Inc(X);
      2: Dec(Y);
    else
      Dec(X);
    end;
  end;

  { The way downhill. Those that are equally low are followed farther. }
  function ChooseWay(X, Y, From: Integer): Integer;
  var
    Scores: array[0..3] of Integer;
    Way, Distance, Best, Left, AtX, AtY: Integer;
    Open: array[0..3] of Boolean;
  begin
    for Way := 0 to 3 do Open[Way] := Way <> (From + 2) and 3;
    Distance := 0;
    repeat
      Inc(Distance);
      if Distance > LanSide then Damaged;
      Best := Blocked;
      for Way := 0 to 3 do
      begin
        Scores[Way] := Blocked;
        if not Open[Way] then Continue;
        AtX := X;
        AtY := Y;
        case Way of
          0: Inc(AtY, Distance);
          1: Inc(AtX, Distance);
          2: Dec(AtY, Distance);
          3: Dec(AtX, Distance);
        end;
        if (AtX >= 1) and (AtY >= 1) and (AtX <= LastInterior) and (AtY <= LastInterior) and
          not (IsRiver(AtX - 1, AtY) or IsRiver(AtX + 1, AtY) or IsRiver(AtX, AtY - 1) or IsRiver(AtX, AtY + 1)) then
          Scores[Way] :=
            HeightAt(AtX, AtY) + HeightAt(AtX, AtY - 1) + HeightAt(AtX - 1, AtY) + HeightAt(AtX - 1, AtY - 1);
        Best := MinInt(Best, Scores[Way]);
      end;
      Left := 0;
      for Way := 0 to 3 do
      begin
        if Scores[Way] > Best then Open[Way] := False;
        Inc(Left, Ord(Open[Way]));
      end;
    until Left <= 1;
    Result := 0;
    for Way := 0 to 3 do
      if Open[Way] then Result := Way;
  end;

  { MAP.AssignRiverTileGraphic. }
  procedure DrawRiver(X, Y, From, Into: Integer);
  const
    { Beside the kind for sand: straight on by the way in, and around a corner by both ways. }
    Straight: array[0..3] of Byte = (4, 6, 4, 6);
    Down: array[0..3] of Byte = (25, 16, 19, 22);
    DownWater: array[0..3] of Byte = (31, 28, 29, 30);
    DownSlopes: array[0..3] of Byte = (3, 0, 1, 2);
    Corners: array[0..3, 0..3] of Byte = ((0, 12, 0, 10), (8, 0, 10, 0), (0, 14, 0, 8), (14, 0, 12, 0));
  var
    Cell, Ground, Slope, Picture: Integer;
  begin
    Cell := X * LanSide + Y;
    Ground := Ord(Grounds[Cell]);
    Slope := Ord(Slopes[Cell]);
    Picture := 0;
    if From <> Into then
    begin
      if (Ground in [Sand, Grass]) and (Corners[From, Into] > 0) then Picture := Corners[From, Into] + Ground;
    end
    else if Slope = WaterSlope then
    begin
      if Ground in [Sand, Grass] then Picture := Straight[From] + Ground;
    end
    else if Slope = DownSlopes[From] then
      case Ground of
        Sand, Grass: Picture := Down[From] + Ground;
        GrassSand: Picture := Down[From] + 2;
        Water: Picture := DownWater[From];
      end;
    if Picture = 0 then Exit;
    Structures[Cell] := Char(Empty);
    Grounds[Cell] := Char(Bridges + Picture);
  end;

  { One tile of a river that comes this way. }
  procedure Flow(var X, Y, Way: Integer);
  var
    Height, Next: Integer;
  begin
    if Way < 2 then Height := HeightAt(X - 1, Y - 1) else Height := HeightAt(X, Y);
    Next := Way;
    if (Highest(X, Y) > Height) or (Height = 0) then
    begin
      LevelCell(X, Y, 0, Height, Height);
      if not Failed then Next := ChooseWay(X, Y, Way);
    end
    else LevelCell(X, Y, Way, Height, Height - 1);
    Failed := Failed or
      (Ord(IsRiver(X - 1, Y)) + Ord(IsRiver(X + 1, Y)) + Ord(IsRiver(X, Y - 1)) + Ord(IsRiver(X, Y + 1)) > 1);
    if Failed then Exit;
    DrawRiver(X, Y, Way, Next);
    Step(X, Y, Next);
    Way := Next;
  end;

  procedure Erase(X, Y, Way: Integer);
  begin
    Step(X, Y, (Way + 2) and 3);
    if IsRiver(X, Y) then Refresh(X, Y);
    repeat
      if IsRiver(X, Y - 1) then Dec(Y)
      else if IsRiver(X - 1, Y) then Dec(X)
      else if IsRiver(X, Y + 1) then Inc(Y)
      else if IsRiver(X + 1, Y) then Inc(X)
      else Break;
      if Ord(Structures[X * LanSide + Y]) <> Empty then Damaged;
      Refresh(X, Y);
    until False;
  end;

  { Two tiles of the same height on a hill. }
  function PlaceSource: Boolean;
  var
    Tries, NextX, NextY, Height: Integer;
  begin
    Tries := 0;
    repeat
      Inc(Tries);
      X := Random(LastInterior) + 1;
      Y := Random(LastInterior) + 1;
    until (Tries >= MostTries) or (Lowest(X, Y) >= LowestSource);
    Way := Random(4);
    NextX := X;
    NextY := Y;
    Step(NextX, NextY, Way);
    Height := MinInt(Lowest(X, Y), Lowest(NextX, NextY));
    Failed := Height < 3;
    LevelCell(X, Y, 0, Height, Height);
    LevelCell(NextX, NextY, 0, Height, Height);
    Result := not Failed;
    if Failed then Exit;
    Structures[X * LanSide + Y] := Char(Empty);
    Structures[NextX * LanSide + NextY] := Char(Empty);
    Grounds[X * LanSide + Y] := Char(Sources + 2 * Way);
    Grounds[NextX * LanSide + NextY] := Char(Sources + 2 * Way + 1);
    X := NextX;
    Y := NextY;
    Step(X, Y, Way);
  end;

begin
  Heights := @FMap[Ord(lgHeight) * LanCells];
  Grounds := @FMap[Ord(lgGround) * LanCells];
  Structures := @FMap[Ord(lgStructure) * LanCells];
  Slopes := @FMap[Ord(lgSlope) * LanCells];
  Variants := @FMap[Ord(lgVariant) * LanCells];
  for Count := Count downto 1 do
  begin
    if not PlaceSource then Continue;
    repeat
      Flow(X, Y, Way);
    until Failed or (Highest(X, Y) = 0);
    if Failed then Erase(X, Y, Way);
  end;
end;

procedure TLanCoder.CodeFirstMap(const New: TLanWorld);
const
  MaxSeedRivers = 20;
var
  Grid: TLanGrids;
  Kind: TLanGrid;
  Seed: TLanIslandSeed;
  X, Y, Cell, West, North, Lowest, RunLen, I, ParamCount, ParamVal: Integer;
  HeightHere, HeightWest, HeightNorth, HeightNorthWest, HeightSouthWest, PredH, DiffH: Integer;
  SlopeHere, PredSlope, GroundHere, StructureHere, WestValue, NorthValue: Integer;
  HasSeed, HasOwner, HasRating, Same: Boolean;
  Place, RawRun: LongWord;

  function SeedParamCount(Mode: Byte): Integer;
  begin
    case Mode of
      1: Result := 6;
      2: Result := 2;
      3: Result := 3;
    else
      Result := 0;
    end;
  end;

  function ValidSeedParam(Mode: Byte; Index, Value: Integer): Boolean;
  begin
    Result := False;
    case Mode of
      1: { ClosedPath: count, jitter, radius for primary (0..2) and secondary (3..5) }
        case Index of
          0, 3: Result := (Value >= 0) and (Value <= 120);
          1, 4: Result := (Value >= 0) and (Value <= 64);
          2, 5: Result := (Value >= 0) and (Value <= 49);
        end;
      2: { Scattered: radius (0), odds (1) }
        case Index of
          0: Result := (Value >= 0) and (Value <= 32);
          1: Result := (Value >= 1) and (Value <= 200);
        end;
      3: { Central: radius (0), odds (1), offset odds (2) }
        case Index of
          0: Result := (Value >= 0) and (Value <= 115);
          1, 2: Result := (Value >= 1) and (Value <= 200);
        end;
    end;
  end;

  function ValidIslandSeed(const S: TLanIslandSeed): Boolean;
  var
    K: Integer;
  begin
    Result := (S.Mode in [1..3]) and (S.PalmChance <= 100) and (S.Rivers <= MaxSeedRivers);
    if not Result then Exit;
    for K := 0 to SeedParamCount(S.Mode) - 1 do
      if not ValidSeedParam(S.Mode, K, S.Params[K]) then
      begin
        Result := False;
        Exit;
      end;
  end;

  function At(Kind: TLanGrid; Neighbor: Integer): Integer;
  begin
    if Neighbor < 0 then Result := 0 else Result := Ord(Grid[Kind][Neighbor]);
  end;

  function IsOceanCell(C: Integer): Boolean;
  begin
    Result := (Grid[lgHeight][C] = #0) and (Ord(Grid[lgGround][C]) = Water) and
      (Ord(Grid[lgStructure][C]) = Empty) and (Ord(Grid[lgSlope][C]) = WaterSlope) and
      (Grid[lgVariant][C] = #0) and (Grid[lgOwner][C] = #0) and (Grid[lgRating][C] = #0);
  end;

  procedure SetOceanCell(C: Integer);
  begin
    Grid[lgHeight][C] := #0;
    Grid[lgGround][C] := Char(Water);
    Grid[lgStructure][C] := Char(Empty);
    Grid[lgSlope][C] := Char(WaterSlope);
    Grid[lgVariant][C] := #0;
    Grid[lgOwner][C] := #0;
    Grid[lgRating][C] := #0;
  end;

  function AnyNonZero(P: PChar; Size: Integer): Boolean;
  var
    K: Integer;
  begin
    for K := 0 to Size - 1 do
      if P[K] <> #0 then begin Result := True; Exit; end;
    Result := False;
  end;

begin
  HasSeed := Bit(Hash1(cxSeed, 0), not FDecoding and (FGrowths <= MaxGrowths) and ValidIslandSeed(New.IslandSeed));
  FSeeded := HasSeed;
  if HasSeed then
  begin
    if FGrowths > MaxGrowths then Damaged;
    if not FDecoding then Seed := New.IslandSeed else FillChar(Seed, SizeOf(Seed), 0);
    Seed.Mode := ByteValue(Hash1(cxSeed, 1), Seed.Mode);
    if not (Seed.Mode in [1..3]) then Damaged;
    Seed.PalmChance := ByteValue(Hash1(cxSeed, 2), Seed.PalmChance);
    if Seed.PalmChance > 100 then Damaged;
    { Any of its bits is as likely as another. }
    for I := 0 to SizeOf(Seed.TerrainSeed) - 1 do
      TSeedBytes(Seed.TerrainSeed)[I] := ByteValue(Hash2(cxSeed, 3, I), TSeedBytes(Seed.TerrainSeed)[I]);
    Seed.Rivers := ByteValue(Hash1(cxSeed, 6), Seed.Rivers);
    if Seed.Rivers > MaxSeedRivers then Damaged;
    ParamCount := SeedParamCount(Seed.Mode);
    for I := 0 to ParamCount - 1 do
    begin
      ParamVal := Signed(Hash2(cxSeed, 5, I), Seed.Params[I]);
      if not ValidSeedParam(Seed.Mode, I, ParamVal) then Damaged;
      Seed.Params[I] := SmallInt(ParamVal);
    end;
    GenerateSeededIsland(Seed);
    SetClasses;
    { Replay palm growth rounds that happened before the guest joined. }
    I := FGrowths;
    FGrowths := 0;
    while FGrowths < I do GrowPalms;
    CodeCells(New);
    DeriveCoarse(FMap, @FMap[CoarseAt]);
    CodeRuns(Hash1(cxCoarse, 0), @FMap[CoarseAt], New.Coarse, LanCoarseBytes);
    DeriveRegions(@FMap[0], @FMap[RegionAt]);
    CodeRuns(Hash1(cxRegion, 0), @FMap[RegionAt], New.Regions, LanRegionBytes);
    Exit;
  end;

  Grid := GridsIn(FMap);
  if not FDecoding then
  begin
    for Kind := Low(Kind) to High(Kind) do Move(New.Grids[Kind]^, Grid[Kind]^, LanCells);
  end
  else
  begin
    FillChar(FMap[0], LanGridBytes, 0);
  end;
  HasOwner := Bit(Hash1(cxCell, 100), not FDecoding and AnyNonZero(Grid[lgOwner], LanCells));
  HasRating := Bit(Hash1(cxCell, 101), not FDecoding and AnyNonZero(Grid[lgRating], LanCells));

  Cell := 0;
  while Cell < LanCells do
  begin
    { Run-length skip contiguous open-ocean cells in one coding step. }
    if not FDecoding then Same := IsOceanCell(Cell) else Same := False;
    if Bit(Hash1(cxOcean, 0), Same) then
    begin
      RunLen := 1;
      if not FDecoding then
        while (Cell + RunLen < LanCells) and IsOceanCell(Cell + RunLen) do Inc(RunLen);
      RawRun := Digits(Hash1(cxOcean, 1), RunLen - 1);
      if RawRun >= LongWord(LanCells - Cell) then Damaged;
      RunLen := 1 + Integer(RawRun);
      if FDecoding then
        for I := Cell to Cell + RunLen - 1 do SetOceanCell(I);
      Inc(Cell, RunLen);
      Continue;
    end;

    X := Cell div LanSide;
    Y := Cell mod LanSide;
    if X > 0 then West := Cell - LanSide else West := -1;
    if Y > 0 then North := Cell - 1 else North := -1;
    HeightWest := At(lgHeight, West);
    HeightNorth := At(lgHeight, North);
    HeightNorthWest := 0;
    HeightSouthWest := 0;
    if (X > 0) and (Y > 0) then HeightNorthWest := At(lgHeight, West - 1);
    if (X > 0) and (Y < LanSide - 1) then HeightSouthWest := At(lgHeight, West + 1);
    PredH := HeightWest;
    DiffH := (At(lgHeight, Cell) - PredH) and 255;
    if Bit(Hash4(cxHeight, 0, HeightWest - HeightNorthWest, HeightWest - HeightSouthWest, HeightWest - HeightNorth),
      DiffH = 0) then
      HeightHere := PredH
    else
      HeightHere := Byte(PredH + Signed(Hash2(cxHeight, 1, HeightWest - HeightNorth), ShortInt(DiffH)));
    Grid[lgHeight][Cell] := Char(HeightHere);

    PredSlope := ComputeSlopeFromCorners(HeightNorthWest, HeightWest, HeightNorth, HeightHere);
    if Bit(Hash2(cxCell, 10, PredSlope), At(lgSlope, Cell) = PredSlope) then
      SlopeHere := PredSlope
    else
      SlopeHere := Guess(1, Hash4(cxCell, 1, HeightHere - HeightWest, HeightHere - HeightNorth,
        HeightHere - HeightNorthWest), At(lgSlope, Cell));
    Grid[lgSlope][Cell] := Char(SlopeHere);

    Lowest := MinInt(MinInt(HeightHere, HeightWest), MinInt(MinInt(HeightNorth, HeightNorthWest), 3));
    WestValue := 0;
    NorthValue := 0;
    if Lowest = 0 then
    begin
      WestValue := MinInt(At(lgGround, West), 5);
      NorthValue := MinInt(At(lgGround, North), 5);
    end;
    GroundHere := Guess(2, Hash4(cxCell, 2, Lowest * 2 + Ord(MaxInt32(MaxInt32(HeightHere, HeightWest),
      MaxInt32(HeightNorth, HeightNorthWest)) >= 3), WestValue, NorthValue), At(lgGround, Cell));
    Grid[lgGround][Cell] := Char(GroundHere);

    StructureHere := ByteValue(Hash4(cxCell, 3, MinInt(GroundHere, 5), Ord(SlopeHere = WaterSlope), Lowest),
      At(lgStructure, Cell));
    Grid[lgStructure][Cell] := Char(StructureHere);

    case StructureHere of
      Empty: Place := Hash3(cxCell, 4, GroundHere, Lowest);
      Palm: Place := Hash1(cxCell, 5);
    else
      Place := Hash3(cxCell, 6, StructureHere, At(lgVariant, North));
    end;
    Grid[lgVariant][Cell] := Char(ByteValue(Place, At(lgVariant, Cell)));

    if HasOwner then
      Grid[lgOwner][Cell] := Char(Guess(3, Hash4(cxCell, 7, At(lgOwner, West), At(lgOwner, North),
        Ord(StructureHere = Empty)), At(lgOwner, Cell)))
    else
      Grid[lgOwner][Cell] := #0;

    if HasRating then
    begin
      NorthValue := 0;
      if StructureHere <> Empty then NorthValue := At(lgRating, North);
      Grid[lgRating][Cell] := Char(Guess(4, Hash4(cxCell, 8, At(lgRating, West), NorthValue,
        Ord(StructureHere = Empty)), At(lgRating, Cell)));
    end
    else
      Grid[lgRating][Cell] := #0;

    Inc(Cell);
  end;

  DeriveCoarse(FMap, @FMap[CoarseAt]);
  CodeRuns(Hash1(cxCoarse, 0), @FMap[CoarseAt], New.Coarse, LanCoarseBytes);
  DeriveRegions(@FMap[0], @FMap[RegionAt]);
  CodeRuns(Hash1(cxRegion, 0), @FMap[RegionAt], New.Regions, LanRegionBytes);
  SetClasses;
end;

{ Changed bytes of a block that seldom changes. }
procedure TLanCoder.CodeRuns(Context: LongWord; Old, New: PChar; Size: Integer);
var
  At, Next, Last: Integer;
  RawSkip: LongWord;
  Value: Byte;
begin
  Next := 0;
  if not FDecoding then Next := SameBytes(Old, New, Size);
  if not Bit(Context, Next < Size) then Exit;
  At := 0;
  Last := 0;
  Value := 0;
  repeat
    Next := At;
    if not FDecoding then Inc(Next, SameBytes(Old + At, New + At, Size - At));
    if not Bit(Mix(Context, 1), Next < Size) then Break;
    RawSkip := Digits(Mix(Context, 2 + Last), Next - At);
    if RawSkip >= LongWord(Size - At) then Damaged;
    Next := At + Integer(RawSkip);
    if not FDecoding then Value := Ord(New[Next]);
    Old[Next] := Char(ByteValue(Mix(Context, 5 + Ord(Old[Next])), Value));
    Last := 1 + Ord(Next = At);
    At := Next + 1;
  until False;
end;

procedure TLanCoder.SetClass(Cell: Integer);
var
  Kind: TLanCellClass;
begin
  case Ord(FMap[Ord(lgStructure) * LanCells + Cell]) of
    Decoration: Kind := ccDecoration;
    Palm: Kind := ccPalm;
  else
    if Ord(FMap[Ord(lgGround) * LanCells + Cell]) = Water then Kind := ccWater
    else if Ord(FMap[Ord(lgStructure) * LanCells + Cell]) <> Empty then Kind := ccStructure
    else if FMap[Ord(lgGround) * LanCells + Cell] = #0 then Kind := ccSand
    else Kind := ccLand;
  end;
  if Kind = FClass[Cell] then Exit;
  Dec(FClassTotals[FClass[Cell]]);
  Dec(FClassCounts[Cell div LanSide, FClass[Cell]]);
  FClass[Cell] := Kind;
  Inc(FClassTotals[Kind]);
  Inc(FClassCounts[Cell div LanSide, Kind]);
end;

procedure TLanCoder.SetClasses;
var
  X, Y, Cell: Integer;
  Structures, Grounds: PChar;
  Kind: TLanCellClass;
begin
  FillChar(FClassCounts, SizeOf(FClassCounts), 0);
  FillChar(FClassTotals, SizeOf(FClassTotals), 0);
  Structures := @FMap[Ord(lgStructure) * LanCells];
  Grounds := @FMap[Ord(lgGround) * LanCells];
  Cell := 0;
  for X := 0 to LanSide - 1 do
    for Y := 0 to LanSide - 1 do
    begin
      case Ord(Structures[Cell]) of
        Decoration: Kind := ccDecoration;
        Palm: Kind := ccPalm;
      else
        if Ord(Grounds[Cell]) = Water then Kind := ccWater
        else if Ord(Structures[Cell]) <> Empty then Kind := ccStructure
        else if Grounds[Cell] = #0 then Kind := ccSand
        else Kind := ccLand;
      end;
      FClass[Cell] := Kind;
      Inc(FClassCounts[X, Kind]);
      Inc(FClassTotals[Kind]);
      Inc(Cell);
    end;
end;

function TLanCoder.CountMembers(Kind: TLanCellClass; var Cell: Integer; Target: Integer): Integer;
var
  Column, ColumnEnd: Integer;
begin
  Result := 0;
  while Cell < Target do
  begin
    Column := Cell div LanSide;
    ColumnEnd := (Column + 1) * LanSide;
    if (Cell = ColumnEnd - LanSide) and (ColumnEnd <= Target) then
    begin
      Inc(Result, FClassCounts[Column, Kind]);
      Cell := ColumnEnd;
      Continue;
    end;
    if ColumnEnd > Target then ColumnEnd := Target;
    while Cell < ColumnEnd do
    begin
      if FClass[Cell] = Kind then Inc(Result);
      Inc(Cell);
    end;
  end;
end;

function TLanCoder.SkipMembers(Kind: TLanCellClass; var Cell: Integer; Count: Integer): Integer;
var
  Column, ColumnEnd: Integer;
begin
  while Cell < LanCells do
  begin
    Column := Cell div LanSide;
    ColumnEnd := (Column + 1) * LanSide;
    if (Cell = ColumnEnd - LanSide) and (FClassCounts[Column, Kind] <= Count) then
    begin
      Dec(Count, FClassCounts[Column, Kind]);
      Cell := ColumnEnd;
      Continue;
    end;
    while Cell < ColumnEnd do
    begin
      Inc(Cell);
      if FClass[Cell - 1] <> Kind then Continue;
      if Count = 0 then
      begin
        Result := Cell - 1;
        Exit;
      end;
      Dec(Count);
    end;
  end;
  Damaged;
  Result := 0;
end;

{ What DATEN.UpdatePalmTreeGrowth does. }
procedure TLanCoder.GrowPalms;
var
  Saved, Sample, Cell, Before: Integer;
  Structures, Variants, Grounds: PChar;
begin
  Inc(FGrowths);
  Saved := RandSeed;
  FWorld.Growths := FGrowths;
  RandSeed := GrowthSeed(FGrowths);
  Structures := @FMap[Ord(lgStructure) * LanCells];
  Variants := @FMap[Ord(lgVariant) * LanCells];
  Grounds := @FMap[Ord(lgGround) * LanCells];
  for Sample := 1 to 30 do
  begin
    Cell := Random(LanSide - 1) * LanSide;
    Inc(Cell, Random(LanSide - 1));
    Before := Ord(Structures[Cell]) shl 8 + Ord(Variants[Cell]);
    case Ord(Structures[Cell]) of
      Palm:
        case Ord(Variants[Cell]) mod PalmFrames of
          8: Inc(Variants[Cell]);
          9: Variants[Cell] := Char(Ord(Variants[Cell]) - 9 + Random(8));
        else
          if Random(100) < 60 then
          begin
            Variants[Cell] := Char(Ord(Variants[Cell]) div PalmFrames);
            Structures[Cell] := Char(Empty);
            SetClass(Cell);
          end;
        end;
      Empty:
        if (Ord(Grounds[Cell]) in PalmGrounds) and (Random(100) < 30) then
        begin
          Structures[Cell] := Char(Palm);
          Variants[Cell] := Char(Ord(Variants[Cell]) * PalmFrames + 8);
          SetClass(Cell);
        end;
    end;
    if Ord(Structures[Cell]) shl 8 + Ord(Variants[Cell]) = Before then Continue;
    NoteChange(FChanges, Cell);
  end;
  RandSeed := Saved;
end;

{ Keeps FHeader's calendar in sync with NewDay ticks so day-only changes need no world update. }
procedure TLanCoder.AdvanceHeaderDay;
var
  Day, Month: Byte;
  Year: Word;
begin
  if not FIsGameWorld then Exit;
  Day := Ord(FHeader[HeaderDayAt]);
  Month := Ord(FHeader[HeaderMonthAt]);
  Year := PWord(@FHeader[HeaderYearAt])^;
  if (Month < 1) or (Month > 12) or (Day < 1) or (Day > 31) then Exit;
  Inc(Day);
  if MonthLengths[Year and 3, Month] < Day then
  begin
    Day := 1;
    Inc(Month);
    if Month > 12 then
    begin
      Inc(Year);
      Month := 1;
    end;
  end;
  FHeader[HeaderDayAt] := Char(Day);
  FHeader[HeaderMonthAt] := Char(Month);
  PWord(@FHeader[HeaderYearAt])^ := Year;
end;

{ The changed cells, by class: palms grow, decorations come and go and buildings wear at their own rates. }
procedure TLanCoder.CodeCells(const New: TLanWorld);
const
  Order: array[0..6] of TLanGrid = (lgStructure, lgGround, lgHeight, lgSlope, lgVariant, lgOwner, lgRating);
var
  Grids: TLanGrids;
  Counts: array[TLanCellClass] of Integer;
  Coded: TLanCells;
  Kind: TLanCellClass;
  Grid: TLanGrid;
  Cell, Previous, Next, I, J, CodedCount, Listed, At, Members, Gap, Spread, Last, Mask, OldStructure, Neighbor: Integer;
  Place, RawVal: LongWord;
  Changed, Across: Boolean;

  function Target(Grid: TLanGrid): Byte;
  begin
    if FDecoding then Result := 0 else Result := Ord(New.Grids[Grid][Cell]);
  end;

  function RatedNeighbor(Offset: Integer): Boolean;
  begin
    Neighbor := Cell - Offset;
    Result := (Neighbor >= 0) and FRated[Neighbor] and (FClass[Neighbor] = ccStructure) and
      (Ord(Grids[lgStructure][Neighbor]) = OldStructure);
  end;

begin
  Grids := GridsIn(FMap);
  FillChar(Counts, SizeOf(Counts), 0);
  Listed := 0;
  if not FDecoding then
    Listed := ListChangedCells(FWorld, New, FWorld.AlikeChanges, FWorld.AlikeOtherChanges, FWorlds, FCells);
  if not Bit(Hash1(cxMap, 0), Listed > 0) then Exit;
  for I := 0 to Listed - 1 do Inc(Counts[FClass[FCells[I]]]);
  CodedCount := 0;
  for Kind := Low(Kind) to High(Kind) do
  begin
    RawVal := Digits(Hash1(cxChanged, Ord(Kind)), Counts[Kind]);
    Members := FClassTotals[Kind];
    if RawVal > LongWord(Members) then Damaged;
    Counts[Kind] := Integer(RawVal);
    At := 0;
    Last := 0;
    Previous := 0;
    J := 0;
    for I := Counts[Kind] downto 1 do
    begin
      Gap := 0;
      if not FDecoding then
      begin
        while FClass[FCells[J]] <> Kind do Inc(J);
        Cell := FCells[J];
        Inc(J);
        Gap := CountMembers(Kind, At, Cell);
        At := Cell + 1;
      end;
      Spread := Members div I;
      if Kind = ccStructure then Place := Hash1(cxGap, 1 + Last) else Place := Hash1(cxGap, 0);
      while Spread > 0 do
      begin
        Place := Mix(Place, 0);
        Spread := Spread shr 1;
      end;
      { Roads and buildings go on in the next column. }
      Next := Previous + LanSide;
      Across := (Last > 0) and (Next < LanCells) and (FClass[Next] = Kind) and
        Bit(Hash1(cxNext, Ord(Kind)), not FDecoding and (Cell = Next));
      if not Across then
      begin
        RawVal := Digits(Place, Gap);
        if RawVal >= LongWord(Members) then Damaged;
        Gap := Integer(RawVal);
      end
      else if FDecoding then
      begin
        Gap := CountMembers(Kind, At, Next);
        Cell := Next;
        At := Next + 1;
        if (Gap < 0) or (Gap >= Members) then Damaged;
      end;
      if FDecoding and not Across then Cell := SkipMembers(Kind, At, Gap);
      Previous := Cell;
      Last := 1 + Ord(Gap = 0);
      Dec(Members, Gap + 1);
      Coded[CodedCount] := Cell;
      Inc(CodedCount);
      OldStructure := Ord(Grids[lgStructure][Cell]);
      Mask := 1;
      for Gap := Low(Order) to High(Order) do
      begin
        Grid := Order[Gap];
        if (Kind = ccStructure) and (Grid = lgRating) and (RatedNeighbor(LanSide) or RatedNeighbor(1)) and
          Bit(Hash1(cxMask, -1), Target(lgRating) = Ord(Grids[lgRating][Neighbor])) then
        begin
          Grids[lgRating][Cell] := Grids[lgRating][Neighbor];
          FRated[Cell] := True;
          Continue;
        end;
        Spread := Ord(Grids[lgStructure][Cell]);
        if Grid = lgStructure then Spread := 0;
        Changed := Bit(Hash4(cxMask, Ord(Grid), Mask, OldStructure, Spread), Target(Grid) <> Ord(Grids[Grid][Cell]));
        Mask := Mask * 2 + Ord(Changed);
        if not Changed then Continue;
        case Grid of
          lgStructure, lgGround: Place := Hash2(cxCellValue, Ord(Grid), OldStructure);
          lgVariant: Place := Hash3(cxCellValue, Ord(Grid), Spread, Ord(Grids[Grid][Cell]));
        else
          Place := Hash2(cxCellValue, Ord(Grid), Spread);
        end;
        Grids[Grid][Cell] := Char(ByteValue(Place, Target(Grid)));
        if Grid = lgRating then FRated[Cell] := True;
        if (Grid = lgStructure) and (FSiteCount < Length(FSites)) and
          not (Ord(Grids[lgStructure][Cell]) in [Palm, Decoration, Empty]) then
        begin
          FSites[FSiteCount] := Cell;
          Inc(FSiteCount);
        end;
      end;
    end;
  end;
  for I := 0 to CodedCount - 1 do
  begin
    FRated[Coded[I]] := False;
    SetClass(Coded[I]);
    NoteChange(FChanges, Coded[I]);
  end;
end;

{ Of each region: its tiles above the sea (SCHLUSS.CountRegionLandAndPalmTiles). }
procedure TLanCoder.CountLand;
var
  X, Y: Integer;
  Regions: PWord;
begin
  FillChar(FLand, SizeOf(FLand), 0);
  for X := 0 to LanSide - 1 do
  begin
    Regions := @FMap[RegionAt + X div 2 * LanSide * SizeOf(Word)];
    for Y := 0 to LanSide - 1 do
    begin
      if FMap[Ord(lgHeight) * LanCells + X * LanSide + Y] <> #0 then Inc(FLand[Regions^]);
      Inc(Regions);
    end;
  end;
end;

{ How a new record may begin: like the one before it, at a new building, or as the map has the region. }
procedure TLanCoder.BeginRecord(List: TLanList; Item, New, Neighbor: PChar; Id: Integer; var LastSite: Integer);
var
  Site: Integer;
begin
  if Neighbor <> nil then Move(Neighbor^, Item^, LanRecordBytes[List])
  else
  begin
    FillChar(Item^, LanRecordBytes[List], 0);
    if List in [llLodgings, llFacilities] then Item[ConditionAt] := Char(FullCondition);
  end;
  if List = llRegions then
  begin
    if FHasWorld then Exit;
    if Neighbor = nil then CountLand;
    PWord(Item)^ := Id;
    PWord(Item + SizeOf(Word))^ := FLand[Id and High(Word)];
    Exit;
  end;
  if FSiteCount = 0 then Exit;
  Site := FSiteCount - 1;
  if not FDecoding then
    while (Site >= 0) and ((PWord(New)^ <> FSites[Site] div LanSide) or
      (PWord(New + SizeOf(Word))^ <> FSites[Site] mod LanSide)) do Dec(Site);
  if not Bit(Hash1(cxSite, Ord(List)), Site >= 0) then Exit;
  { The latest building comes first in the list. }
  Site := LastSite - 1 - Signed(Hash1(cxSite, 4), LastSite - 1 - Site);
  if (Site < 0) or (Site >= FSiteCount) then Damaged;
  LastSite := Site;
  PWord(Item)^ := FSites[Site] div LanSide;
  PWord(Item + SizeOf(Word))^ := FSites[Site] mod LanSide;
  if List in [llLodgings, llFacilities] then Item[2 * SizeOf(Word)] := FMap[Ord(lgStructure) * LanCells + FSites[Site]];
end;

procedure TLanCoder.CodeList(List: TLanList; New: PChar; OldCount, NewCount: Integer);
const
  KeyBytes: array[TLanList] of Integer = (4, 5, 5, 2); { what tells one record from another }
var
  Size, Kept, Shorter, I, Column, Last, Pattern, LastSite: Integer;
  RawDiff: LongWord;
  Steps: array[0..MostRecordBytes - 1] of Byte; { by which each column last changed }
  Before: AnsiString;
  Old, From, Neighbor: PChar;
  Changed, Fresh: Boolean;
  Step: Byte;
begin
  Size := LanRecordBytes[List];
  Old := PChar(FLists[List]);
  if not Bit(Hash1(cxList, Ord(List)), not FDecoding and
    ((OldCount <> NewCount) or (SameBytes(Old, New, NewCount * Size) < NewCount * Size))) then
  begin
    if OldCount <> NewCount then Damaged;
    Exit;
  end;
  Kept := NewCount;
  if NewCount <> OldCount then
  begin
    Shorter := MinInt(OldCount, NewCount);
    Kept := 0;
    if not FDecoding then
      while (Kept < Shorter) and CompareMem(Old + Kept * Size, New + Kept * Size, KeyBytes[List]) do Inc(Kept);
    RawDiff := Digits(Hash1(cxWhere, Ord(List)), Shorter - Kept);
    if RawDiff > LongWord(Shorter) then Damaged;
    Kept := Shorter - Integer(RawDiff);
  end;
  Before := StringOfChar(#0, NewCount * Size);
  if Before <> '' then
  begin
    Move(Old^, Before[1], Kept * Size);
    if NewCount > OldCount then
      Move(Old[Kept * Size], Before[1 + (Kept + NewCount - OldCount) * Size], (OldCount - Kept) * Size)
    else if NewCount < OldCount then
      Move(Old[(Kept + OldCount - NewCount) * Size], Before[1 + Kept * Size], (NewCount - Kept) * Size);
  end;
  From := PChar(Before);
  Last := 0;
  LastSite := FSiteCount;
  FillChar(Steps, SizeOf(Steps), 0);
  for I := 0 to NewCount - 1 do
  begin
    Fresh := (NewCount > OldCount) and (I >= Kept) and (I < Kept + NewCount - OldCount);
    if Fresh then
    begin
      Neighbor := nil;
      if I > 0 then Neighbor := From - Size
      else if OldCount > 0 then Neighbor := Old;
      BeginRecord(List, From, New, Neighbor, NewCount - I, LastSite);
    end;
    Changed := Bit(Hash3(cxRecord, Ord(List), Last, Ord(Fresh)), not FDecoding and not CompareMem(From, New, Size));
    Last := (Last * 2 + Ord(Changed)) and 3;
    if Changed then
    begin
      Pattern := 1;
      for Column := 0 to Size - 1 do
      begin
        Changed := Bit(Hash4(cxColumn, Ord(List), Column, Pattern and 15, Ord(Fresh)),
          not FDecoding and (From[Column] <> New[Column]));
        Pattern := Pattern * 2 + Ord(Changed);
        if not Changed then Continue;
        if FDecoding then Step := 0 else Step := Byte(Ord(New[Column]) - Ord(From[Column]));
        if (Steps[Column] = 0) or not Bit(Hash1(cxColumnSame, Ord(List)), Step = Steps[Column]) then
          Steps[Column] := ByteValue(Hash3(cxColumnValue, Ord(List), Column, Ord(Fresh)), Step);
        Inc(From[Column], Steps[Column]);
      end;
    end;
    Inc(From, Size);
    Inc(New, Size);
  end;
  FLists[List] := Before;
end;

procedure TLanCoder.CodeWorld(const New: TLanWorld);
var
  Counts, OldCounts: TLanCounts;
  List: TLanList;
  Rounds, NewCount, I: Integer;
  NextGrowths: Int64;
begin
  if FHasWorld then CodeHeaderChanges(New.Header, 0, CountsAt) else CodeFirstHeader(New.Header);
  OldCounts := PLanCounts(@FHeader[CountsAt])^;
  if FDecoding then Counts := OldCounts else Counts := PLanCounts(New.Header + CountsAt)^;
  if Bit(Hash1(cxCounts, 0), not CompareMem(@Counts, @OldCounts, SizeOf(Counts))) then
    for List := Low(List) to High(List) do
    begin
      NewCount := Integer(OldCounts[List]) +
        Signed(Hash1(cxCount, Ord(List)), Integer(Counts[List]) - Integer(OldCounts[List]));
      if (NewCount < 0) or (NewCount > High(Word)) then Damaged;
      Counts[List] := Word(NewCount);
    end;
  PLanCounts(@FHeader[CountsAt])^ := Counts;
  Rounds := New.Growths - FGrowths;
  FSiteCount := 0;
  if not FHasWorld then
  begin
    FGrowths := Signed(Hash1(cxGrowth, 0), Rounds);
    if (FGrowths < 0) or (FGrowths > MaxTotalGrowths) then Damaged;
    CodeFirstMap(New);
  end
  else
  begin
    { The ticks brought them already, unless the host's days were not as known. }
    if Bit(Hash1(cxGrowth, 1), Rounds <> 0) then
    begin
      Rounds := Signed(Hash1(cxGrowth, 2), Rounds);
      NextGrowths := Int64(FGrowths) + Rounds;
      if (NextGrowths < 0) or (NextGrowths > MaxTotalGrowths) or (Rounds > MaxGrowths) then Damaged;
      if Rounds < 0 then Inc(FGrowths, Rounds)
      else for I := 1 to Rounds do GrowPalms;
    end;
    CodeCells(New);
    CodeRuns(Hash1(cxCoarse, 1), @FMap[CoarseAt], New.Coarse, LanCoarseBytes);
    CodeRuns(Hash1(cxRegion, 2), @FMap[RegionAt], New.Regions, LanRegionBytes);
  end;
  for List := Low(List) to High(List) do CodeList(List, New.Lists[List], OldCounts[List], Counts[List]);
  FHasWorld := True;
  FIsGameWorld := PWord(@FHeader[0])^ = WorldVersion;
  Inc(FWorlds);
  FWorld.AlikeChanges := FChanges.Count;
  if New.Changes <> nil then FWorld.AlikeOtherChanges := New.Changes^.Count;
  DescribeWorld;
end;

function TLanCoder.Differs(const New: TLanWorld): Boolean;
var
  Grid: TLanGrid;
  List: TLanList;
  Grids: TLanGrids;
begin
  Result := True;
  if not FHasWorld or (SameBytes(FHeader, New.Header, LanHeaderBytes) < LanHeaderBytes) then Exit;
  for List := Low(List) to High(List) do
    if SameBytes(PChar(FLists[List]), New.Lists[List], Length(FLists[List])) < Length(FLists[List]) then Exit;
  Grids := GridsIn(FMap);
  for Grid := Low(Grid) to High(Grid) do
    if SameBytes(Grids[Grid], New.Grids[Grid], LanCells) < LanCells then Exit;
  if SameBytes(@FMap[CoarseAt], New.Coarse, LanCoarseBytes) < LanCoarseBytes then Exit;
  if SameBytes(@FMap[RegionAt], New.Regions, LanRegionBytes) < LanRegionBytes then Exit;
  Result := False;
end;

procedure AddStep(const From: TLanFigure; const Step: TLanStep; var Into: TLanFigure);
var
  Part: TLanFigurePart;
begin
  Into.Slot := From.Slot;
  Into.Kind := From.Kind;
  Into.SkipOcclusion := From.SkipOcclusion;
  Into.Value := From.Value + Step.Value;
  for Part := Low(Part) to High(Part) do Into.Parts[Part] := From.Parts[Part] + Step.Parts[Part];
end;

procedure TakeStep(const From, Into: TLanFigure; var Step: TLanStep);
var
  Part: TLanFigurePart;
begin
  Step.Value := Into.Value - From.Value;
  for Part := Low(Part) to High(Part) do Step.Parts[Part] := Into.Parts[Part] - From.Parts[Part];
end;

function SameFigure(const A, B: TLanFigure): Boolean;
type
  TWhole = packed record
    Longs: array[0..5] of LongInt;
    Rest: Word;
  end;
var
  First: TWhole absolute A;
  Second: TWhole absolute B;
begin
  Result := ((First.Longs[0] xor Second.Longs[0]) or (First.Longs[1] xor Second.Longs[1]) or
    (First.Longs[2] xor Second.Longs[2]) or (First.Longs[3] xor Second.Longs[3]) or
    (First.Longs[4] xor Second.Longs[4]) or (First.Longs[5] xor Second.Longs[5]) = 0) and (First.Rest = Second.Rest);
end;

function TLanCoder.GroundAt(X, Y: Integer): Integer;
begin
  if (X < 0) or (Y < 0) or (X >= LanSide) or (Y >= LanSide) then Result := Water
  else Result := Ord(FGroundPtr[X * LanSide + Y]);
end;

function TLanCoder.SlopeAt(X, Y: Integer): Integer;
begin
  if (X < 0) or (Y < 0) or (X >= LanSide) or (Y >= LanSide) then Result := WaterSlope
  else Result := Ord(FSlopePtr[X * LanSide + Y]);
end;

function TLanCoder.GroundKey(Key: LongWord; const Figure: TLanFigure; const Step: TLanStep): LongWord;
begin
  Result :=
    Mix(Key, GroundAt(Figure.Parts[fpTileX] + Step.Parts[fpTileX], Figure.Parts[fpTileY] + Step.Parts[fpTileY]));
end;

function StateKey(const Figure: TLanFigure): LongWord;
var
  Key: Integer;
begin
  with Figure do
  begin
    Key := ((Kind * KeyFactor + Parts[fpSelector]) * KeyFactor + Parts[fpSprite]) * KeyFactor + Parts[fpState];
    if Kind in Movers then
    begin
      Key := Key * KeyFactor + Value;
      if Kind in PlaneShadows then Key := (Key * KeyFactor + Parts[fpPixelX]) * KeyFactor + Parts[fpPixelY];
    end;
  end;
  Result := Mix(0, Key);
end;

function HabitKey(const Figure: TLanFigure; const Last: TLanStep): LongWord;
var
  Key: Integer;
  Part: TLanFigurePart;
begin
  with Figure do
  begin
    Key := (Kind * KeyFactor + Parts[fpSelector]) * KeyFactor + Parts[fpSprite];
    if Kind in Movers then Key := Key * KeyFactor + Value;
  end;
  Key := Key * KeyFactor + Last.Value;
  for Part := Low(Part) to High(Part) do Key := Key * KeyFactor + Last.Parts[Part];
  Result := Mix(1, Key);
end;

{ For CopyForesightFrom. }
procedure TLanCoder.NoteStep(Index: Integer);
begin
  if FSyncStepFull then Exit;
  if FSyncStepCount <= High(FSyncSteps) then
  begin
    FSyncSteps[FSyncStepCount] := Word(Index);
    Inc(FSyncStepCount);
  end
  else FSyncStepFull := True;
end;

procedure TLanCoder.StoreStep(Key: LongWord; const Step: TLanStep);
var
  Index: Integer;
begin
  Index := Key shr (32 - StepBits);
  if FForeseen > 0 then
  begin
    if FReplacedCount = Length(FReplaced) then SetLength(FReplaced, 2 * FReplacedCount + 64);
    FReplaced[FReplacedCount].Index := Index;
    FReplaced[FReplacedCount].Before := FSteps[Index];
    Inc(FReplacedCount);
  end
  else NoteStep(Index);
  FSteps[Index].Tag := Word(Key) or 1;
  FSteps[Index].Step := Step;
end;

procedure TLanCoder.LearnStep(const Figure: TLanFigure; const Doubt: TLanDoubt; const Step: TLanStep);
begin
  if Doubt.Sure < Known then StoreStep(Doubt.Habit, Step);
  StoreStep(Doubt.Key, Step);
  if PLongInt(@Step.Parts)^ <> 0 then StoreStep(GroundKey(Doubt.Key, Figure, Step), Step);
end;

{ Whether another shark or whale is there when it is this figure's turn. Those before it have moved already. }
function TLanCoder.SeaTaken(Index, X, Y: Integer): Boolean;
var
  I: Integer;
  Figure: ^TLanFigure;
begin
  Result := False;
  for I := 0 to FFigures^.Count - 1 do
  begin
    if I < Index then Figure := @FNext^.Items[I] else Figure := @FFigures^.Items[I];
    if (I = Index) or not (Figure^.Kind in [Whale, Shark]) or (I < Index) and (FDoubts[I].Sure = RuleGone) then
      Continue;
    Result := (Figure^.Parts[fpTileX] = X) and (Figure^.Parts[fpTileY] = Y);
    if Result then Exit;
  end;
end;

{ Exact game-rule prediction for counter-driven actors, falling back to learned step table. }
procedure TLanCoder.PredictFigures;
var
  I, J, NextState, NX, NY: Integer;
  Figure, Target: ^TLanFigure;
  Step: PLanStep;
  Doubt: ^TLanDoubt;
  Key: LongWord;
  CurSprite, NextSprite: SmallInt;
begin
  Figure := @FFigures^.Items;
  Target := @FNext^.Items;
  Doubt := @FDoubts;
  for I := 0 to FFigures^.Count - 1 do
  begin
    if FIsGameWorld and (Figure^.Parts[fpState] >= 0) and
      RuleActorSprite(Figure^.Kind, Figure^.Parts[fpTileX], Figure^.Parts[fpTileY],
        Figure^.Parts[fpState], CurSprite) and
      ((Figure^.Parts[fpSprite] = CurSprite) or (Figure^.Kind = Whale) and (Figure^.Parts[fpSprite] = NewWhale)) then
    begin
      Target^ := Figure^;
      NextState := Figure^.Parts[fpState] + 1;
      if NextState >= Figure^.Value then
        Doubt^.Sure := RuleGone
      else
      begin
        Target^.Parts[fpState] := NextState;
        RuleActorSprite(Figure^.Kind, Target^.Parts[fpTileX], Target^.Parts[fpTileY], NextState, NextSprite);
        Target^.Parts[fpSprite] := NextSprite;
        if (Figure^.Kind = PowerPlant) and (NextState = 7) then
        begin
          Target^.Parts[fpPixelX] := -11;
          Target^.Parts[fpPixelY] := -13;
        end
        else if (Figure^.Kind = 52) and (NextState = 6) then
        begin
          Target^.Parts[fpPixelX] := 8;
          Target^.Parts[fpPixelY] := 3;
        end;
        if (Figure^.Kind = Whale) and (NextState mod WhaleSteps = 0) then
        begin
          NX := Target^.Parts[fpTileX] - 1;
          NY := Target^.Parts[fpTileY] + 1;
          if (NX > 0) and (NX < LanSide - 1) and (NY > 0) and (NY < LanSide - 1) and
            (GroundAt(NX, NY) = Water) and (SlopeAt(NX, NY) = WaterSlope) and not SeaTaken(I, NX, NY) then
          begin
            Target^.Parts[fpTileX] := NX;
            Target^.Parts[fpTileY] := NY;
            Doubt^.Sure := RuleStay;
          end
          else
            Doubt^.Sure := RuleGone;
        end
        else
          Doubt^.Sure := RuleStay;
      end;
      Inc(Figure);
      Inc(Target);
      Inc(Doubt);
      Continue;
    end;

    { The known steps lie all over a table that is larger than most caches. }
    Doubt^.Key := StateKey(Figure^);
    Doubt^.Sure := Unknown;
    Fetch(@FSteps[Doubt^.Key shr (32 - StepBits)], 1);
    Inc(Figure);
    Inc(Target);
    Inc(Doubt);
  end;

  Figure := @FFigures^.Items;
  Target := @FNext^.Items;
  Doubt := @FDoubts;
  for J := 1 to FFigures^.Count do
  begin
    if Doubt^.Sure <> Unknown then
    begin
      Inc(Figure);
      Inc(Target);
      Inc(Doubt);
      Continue;
    end;
    Key := Doubt^.Key;
    if FSteps[Key shr (32 - StepBits)].Tag = Word(Key) or 1 then
    begin
      Doubt^.Sure := Known;
      Step := @FSteps[Key shr (32 - StepBits)].Step;
      if PLongInt(@Step^.Parts)^ <> 0 then Key := GroundKey(Key, Figure^, Step^);
    end
    else
    begin
      Doubt^.Sure := Unknown;
      Step := @FLastSteps[Figure^.Slot];
      Key := HabitKey(Figure^, Step^);
      Doubt^.Habit := Key;
    end;
    if (Key <> Doubt^.Key) and (FSteps[Key shr (32 - StepBits)].Tag = Word(Key) or 1) then
    begin
      Inc(Doubt^.Sure);
      Step := @FSteps[Key shr (32 - StepBits)].Step;
    end;
    AddStep(Figure^, Step^, Target^);
    Inc(Figure);
    Inc(Target);
    Inc(Doubt);
  end;
end;

{ The next shark and whale. The host's game draws their places after the figures have moved, and by SeaSeed. }
procedure TLanCoder.PredictBirths;
var
  Saved, Kind, X, Y, I, Count, NextSlot: Integer;
  Taken: Boolean;

  procedure TakeSlot;
  begin
    Inc(NextSlot);
    if (FBirthCount > 0) and (NextSlot = FBirths[0].Slot) then Inc(NextSlot);
  end;

begin
  FBirthCount := 0;
  if not FIsGameWorld or (FClock.SeaTicks < 0) then Exit;
  Saved := RandSeed;
  RandSeed := SeaSeed(FClock.SeaTicks);
  for Kind := Shark downto Whale do
  begin
    X := Random(LanSide - 1);
    Y := Random(LanSide - 1);
    if (GroundAt(X, Y) <> Water) or (SlopeAt(X, Y) <> WaterSlope) then Continue;
    Count := 0;
    Taken := False;
    NextSlot := FirstSlot - 1;
    TakeSlot;
    for I := 0 to FNext^.Count - 1 do
      if FDoubts[I].Sure <> RuleGone then
      begin
        if FNext^.Items[I].Slot = NextSlot then TakeSlot;
        if FNext^.Items[I].Kind <> Kind then Continue;
        Inc(Count);
        Taken := Taken or (FNext^.Items[I].Parts[fpTileX] = X) and (FNext^.Items[I].Parts[fpTileY] = Y);
      end;
    if Taken or (Count >= MostOfAKind) or (NextSlot > LastCommonSlot) then Continue;
    FillChar(FBirths[FBirthCount], SizeOf(TLanFigure), 0);
    FBirths[FBirthCount].Slot := NextSlot;
    FBirths[FBirthCount].Kind := Kind;
    FBirths[FBirthCount].Value := 255;
    FBirths[FBirthCount].Parts[fpTileX] := X;
    FBirths[FBirthCount].Parts[fpTileY] := Y;
    if Kind = Whale then
    begin
      FBirths[FBirthCount].Parts[fpState] := WhaleSteps - (X + Y) mod WhaleSteps;
      FBirths[FBirthCount].Value := FBirths[FBirthCount].Parts[fpState] + 700;
      FBirths[FBirthCount].Parts[fpSprite] := NewWhale;
    end
    else RuleActorSprite(Kind, X, Y, 0, FBirths[FBirthCount].Parts[fpSprite]);
    Inc(FBirthCount);
  end;
  RandSeed := Saved;
end;

{ FNext, FDoubts and FBirths become what the next tick should bring. }
procedure TLanCoder.PredictTick;
begin
  if FPredicted then Exit;
  FNext^.Count := FFigures^.Count;
  PredictFigures;
  PredictBirths;
  FPredicted := True;
end;

function TLanCoder.IsPredicted(const New: TLanFigures): Boolean;
var
  I, At, Birth: Integer;
begin
  Result := False;
  At := 0;
  Birth := 0;
  for I := 0 to FNext^.Count do
  begin
    while (Birth < FBirthCount) and ((I = FNext^.Count) or (FBirths[Birth].Slot < FNext^.Items[I].Slot)) do
    begin
      if (At = New.Count) or not SameFigure(New.Items[At], FBirths[Birth]) then Exit;
      Inc(At);
      Inc(Birth);
    end;
    if (I = FNext^.Count) or (FDoubts[I].Sure = RuleGone) then Continue;
    if (At = New.Count) or not SameFigure(New.Items[At], FNext^.Items[I]) then Exit;
    Inc(At);
  end;
  Result := At = New.Count;
end;

procedure TLanCoder.CodeOld(New: PLanFigures);
var
  I, J, Wrong, Delta, Expected, Ground, Birth: Integer;
  Before, After, Now: ^TLanFigure;
  Part: TLanFigurePart;
  Miss, IsRuleGone: Boolean;
begin
  J := 0;
  Now := nil;
  for I := 0 to FFigures^.Count - 1 do
  begin
    Before := @FFigures^.Items[I];
    After := @FNext^.Items[I];
    if New <> nil then
    begin
      while (J < New^.Count) and (New^.Items[J].Slot < Before^.Slot) do Inc(J);
      Now := @New^.Items[J];
      if (J = New^.Count) or (Now^.Slot <> Before^.Slot) or (Now^.Kind <> Before^.Kind) then Now := nil;
    end;
    with Before^ do
    begin
      IsRuleGone := FDoubts[I].Sure = RuleGone;
      if IsRuleGone then
      begin
        { A predicted one that takes the slot at once is coded later. }
        for Birth := 0 to FBirthCount - 1 do
          if (Now <> nil) and SameFigure(Now^, FBirths[Birth]) then Now := nil;
        if BitState(FHitModels[Kind, 15], (New <> nil) and (Now = nil)) then
        begin
          FillChar(FLastSteps[Slot], SizeOf(TLanStep), 0);
          FDoubts[I].Sure := Gone;
          Continue;
        end;
        { Fast same-slot respawn for sea actors (whales/sharks) and counter-driven actors. }
        if New = nil then Now := After;
        if Bit(Hash1(cxWrong, 200 + Kind), (Now^.SkipOcclusion = 0) and (Now^.Parts[fpSelector] = 0) and
          (Now^.Parts[fpPixelX] = 0) and (Now^.Parts[fpPixelY] = 0) and (Now^.Parts[fpSecond] = 0) and
          (Now^.Parts[fpTail] = 0) and (Word(Now^.Parts[fpTileX]) < LanSide) and
            (Word(Now^.Parts[fpTileY]) < LanSide)) then
        begin
          After^.SkipOcclusion := 0;
          if Bit(Hash1(cxWrong, 250 + Kind), Now^.Value = Value) then After^.Value := Value
          else After^.Value := Value + Signed(Hash2(cxPart, Kind, -1), Now^.Value - Value);
          After^.Parts[fpTileX] := ByteValue(Hash2(cxPart, Kind, 100), Byte(Now^.Parts[fpTileX]));
          After^.Parts[fpTileY] := ByteValue(Hash2(cxPart, Kind, 101), Byte(Now^.Parts[fpTileY]));
          if (After^.Parts[fpTileX] >= LanSide) or (After^.Parts[fpTileY] >= LanSide) then Damaged;
          After^.Parts[fpSelector] := 0;
          if Bit(Hash1(cxWrong, 280 + Kind), Now^.Parts[fpState] = 0) then After^.Parts[fpState] := 0
          else After^.Parts[fpState] := Signed(Hash2(cxPart, Kind, 102), Now^.Parts[fpState]);
          if (After^.Parts[fpState] >= 0) and
            RuleActorSprite(Kind, After^.Parts[fpTileX], After^.Parts[fpTileY], After^.Parts[fpState],
              After^.Parts[fpSprite]) then
          begin
            if not Bit(Hash2(cxWrong, Kind, 99), Now^.Parts[fpSprite] = After^.Parts[fpSprite]) then
              After^.Parts[fpSprite] := Signed(Hash2(cxPart, Kind, 103), Now^.Parts[fpSprite]);
          end
          else
            After^.Parts[fpSprite] := Signed(Hash2(cxPart, Kind, 103), Now^.Parts[fpSprite]);
          After^.Parts[fpPixelX] := 0;
          After^.Parts[fpPixelY] := 0;
          After^.Parts[fpSecond] := 0;
          After^.Parts[fpTail] := 0;
          FDoubts[I].Sure := RuleStay or Missed;
          Continue;
        end;
      end
      else if BitState(FHitModels[Kind, (FDoubts[I].Sure * 2 + Ord((After^.Value = 0) or
        (After^.Parts[fpState] = 0))) and 15],
        (Now <> nil) and SameFigure(Now^, After^)) then
        Continue
      else if BitState(FGoneModels[Kind], (New <> nil) and (Now = nil)) then
      begin
        FillChar(FLastSteps[Slot], SizeOf(TLanStep), 0);
        FDoubts[I].Sure := Gone;
        Continue;
      end;

      if New = nil then Now := After;
      Miss := BitState(FSkipModels[Kind], Now^.SkipOcclusion <> SkipOcclusion);
      After^.SkipOcclusion := SkipOcclusion xor Byte(Ord(Miss));
      Wrong := 0;
      Expected := After^.Value - Value;
      Delta := Now^.Value - Value;
      if Bit(Hash4(cxWrong, Kind, -1, 0, FDoubts[I].Sure), Delta <> Expected) then
      begin
        After^.Value := Value + Signed(Hash2(cxPart, Kind, -1), Delta);
        Inc(Wrong);
      end;
      for Part := Low(Part) to High(Part) do
      begin
        Expected := SmallInt(After^.Parts[Part] - Parts[Part]);
        Delta := SmallInt(Now^.Parts[Part] - Parts[Part]);
        if not Bit(Hash4(cxWrong, Kind, Ord(Part), MinInt(Wrong, 3), FDoubts[I].Sure), Delta <> Expected) then Continue;
        Ground := 0;
        if Part in [fpSelector, fpState] then Ground := GroundAt(After^.Parts[fpTileX], After^.Parts[fpTileY]);
        After^.Parts[Part] := Parts[Part] + Signed(Hash3(cxPart, Kind, Ord(Part), Ground), Delta);
        Inc(Wrong);
      end;
      if IsRuleGone then FDoubts[I].Sure := RuleStay or Missed
      else FDoubts[I].Sure := FDoubts[I].Sure or Missed;
    end;
  end;
end;

function TLanCoder.CodePlace(Kind, Place: Integer): Integer;
var
  I, J: Integer;
  RawIdx: LongWord;
begin
  for I := 0 to PlaceCount - 1 do
    if Bit(Hash2(cxPlace, Kind, I), Place = FPlaces[Kind, I]) then
    begin
      Result := FPlaces[Kind, I];
      for J := I downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
      FPlaces[Kind, 0] := Result;
      Exit;
    end;
  { Builders appear where the game builds. }
  J := Length(FLists[llPlacements]) div LanRecordBytes[llPlacements];
  if J > 0 then
  begin
    I := J - 1;
    if not FDecoding then
      while (I >= 0) and (PLongInt(@FLists[llPlacements][1 + I * LanRecordBytes[llPlacements]])^ <> Place) do Dec(I);
    if Bit(Hash2(cxPlace, Kind, PlaceCount), I >= 0) then
    begin
      RawIdx := Digits(Hash2(cxPlace, Kind, PlaceCount + 1), I);
      if RawIdx >= LongWord(J) then Damaged;
      I := Integer(RawIdx);
      Result := PLongInt(@FLists[llPlacements][1 + I * LanRecordBytes[llPlacements]])^;
      for J := PlaceCount - 1 downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
      FPlaces[Kind, 0] := Result;
      Exit;
    end;
  end;
  I := FPlaces[Kind, 0];
  Result := Word(I + Signed(Hash2(cxNewPart, Kind, 0), SmallInt(Place - I)));
  Result :=
    Result or (Word((I shr 16) + Signed(Hash2(cxNewPart, Kind, 1), SmallInt((Place shr 16) - (I shr 16)))) shl 16);
  for J := PlaceCount - 1 downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
  FPlaces[Kind, 0] := Result;
end;

procedure TLanCoder.CodeNew(New: PLanFigures; Count: Integer);
var
  I, J, K, Slot, Free, RK, RJ: Integer;
  RawFree: LongWord;
  Figure: TLanFigure;
  Last: PLanStep;
  Part: TLanFigurePart;
  RuleSprite: SmallInt;
  KindHit: Boolean;

  procedure Add(const Figure: TLanFigure);
  begin
    FFigures^.Items[FFigures^.Count] := Figure;
    Inc(FFigures^.Count);
  end;

begin
  FFigures^.Count := 0;
  I := 0;
  J := 0;
  K := 0;
  Slot := 0;
  Free := 0;
  FillChar(Figure, SizeOf(Figure), 0);
  for Count := Count downto 1 do
  begin
    if New <> nil then
    begin
      repeat
        Figure := New^.Items[I];
        Inc(I);
        while (K < FNext^.Count) and (FNext^.Items[K].Slot < Figure.Slot) do Inc(K);
      until (K = FNext^.Count) or (FNext^.Items[K].Slot <> Figure.Slot);
      Free := Figure.Slot - Slot - (K - J);
    end;
    KindHit := False;
    for RK := 0 to 3 do
      if Bit(Hash1(cxNewKind, 1 + RK), (New <> nil) and (Figure.Kind = FRecentKinds[RK])) then
      begin
        Figure.Kind := FRecentKinds[RK];
        for RJ := RK downto 1 do FRecentKinds[RJ] := FRecentKinds[RJ - 1];
        FRecentKinds[0] := Figure.Kind;
        KindHit := True;
        Break;
      end;
    if not KindHit then
    begin
      Figure.Kind := ByteValue(Hash1(cxNewKind, 0), Figure.Kind);
      for RJ := 3 downto 1 do FRecentKinds[RJ] := FRecentKinds[RJ - 1];
      FRecentKinds[0] := Figure.Kind;
    end;
    if Figure.Kind > LastLanKind then Damaged;
    RawFree := Digits(Hash1(cxNewSlot, Figure.Kind), Free);
    if RawFree > LongWord(LastLanSlot) then Damaged;
    Free := Integer(RawFree);
    while (Free > 0) or ((J < FNext^.Count) and (FNext^.Items[J].Slot = Slot)) do
    begin
      if (J < FNext^.Count) and (FNext^.Items[J].Slot = Slot) then
      begin
        Add(FNext^.Items[J]);
        Inc(J);
      end
      else Dec(Free);
      Inc(Slot);
    end;
    if Slot > LastLanSlot then Damaged;
    Figure.Slot := Slot;
    Inc(Slot);
    Last := @FNewValues[Figure.Kind];
    if FIsGameWorld and (Figure.Kind in [2, 3]) and
      Bit(Hash1(cxNewSkip, 100 + Figure.Kind), (Figure.SkipOcclusion = 0) and (Figure.Parts[fpSelector] = 0) and
        (Figure.Parts[fpPixelX] = 0) and (Figure.Parts[fpPixelY] = 0) and (Figure.Parts[fpSecond] = 0) and
        (Figure.Parts[fpTail] = 0) and (Word(Figure.Parts[fpTileX]) < LanSide) and
          (Word(Figure.Parts[fpTileY]) < LanSide)) then
    begin
      Figure.SkipOcclusion := 0;
      if Bit(Hash2(cxNewSame, Figure.Kind, -1), Figure.Value = Last^.Value) then Figure.Value := Last^.Value
      else Figure.Value := Last^.Value + Signed(Hash2(cxNewPart, Figure.Kind, -1), Figure.Value - Last^.Value);
      Last^.Value := Figure.Value;
      Figure.Parts[fpTileX] := ByteValue(Hash2(cxNewPart, Figure.Kind, 100), Byte(Figure.Parts[fpTileX]));
      Figure.Parts[fpTileY] := ByteValue(Hash2(cxNewPart, Figure.Kind, 101), Byte(Figure.Parts[fpTileY]));
      if (Figure.Parts[fpTileX] >= LanSide) or (Figure.Parts[fpTileY] >= LanSide) then Damaged;
      Figure.Parts[fpSelector] := 0;
      if Bit(Hash2(cxNewSame, Figure.Kind, Ord(fpState)), Figure.Parts[fpState] = Last^.Parts[fpState]) then
        Figure.Parts[fpState] := Last^.Parts[fpState]
      else
        Figure.Parts[fpState] := Last^.Parts[fpState] + Signed(Hash2(cxNewPart, Figure.Kind, Ord(fpState)),
          SmallInt(Figure.Parts[fpState] - Last^.Parts[fpState]));
      Last^.Parts[fpState] := Figure.Parts[fpState];
      if (Figure.Parts[fpState] >= 0) and
        RuleActorSprite(Figure.Kind, Figure.Parts[fpTileX], Figure.Parts[fpTileY], Figure.Parts[fpState],
          RuleSprite) and
        Bit(Hash2(cxNewSame, Figure.Kind, 99), Figure.Parts[fpSprite] = RuleSprite) then
        Figure.Parts[fpSprite] := RuleSprite
      else
        Figure.Parts[fpSprite] := Last^.Parts[fpSprite] + Signed(Hash2(cxNewPart, Figure.Kind, Ord(fpSprite)),
          SmallInt(Figure.Parts[fpSprite] - Last^.Parts[fpSprite]));
      Last^.Parts[fpSprite] := Figure.Parts[fpSprite];
      Figure.Parts[fpPixelX] := 0;
      Figure.Parts[fpPixelY] := 0;
      Figure.Parts[fpSecond] := 0;
      Figure.Parts[fpTail] := 0;
    end
    else
    begin
      Figure.SkipOcclusion := Ord(Bit(Hash1(cxNewSkip, Figure.Kind), Figure.SkipOcclusion <> 0));
      if Bit(Hash2(cxNewSame, Figure.Kind, -1), Figure.Value = Last^.Value) then Figure.Value := Last^.Value
      else Figure.Value := Last^.Value + Signed(Hash2(cxNewPart, Figure.Kind, -1), Figure.Value - Last^.Value);
      Last^.Value := Figure.Value;
      PLongInt(@Figure.Parts)^ := CodePlace(Figure.Kind, PLongInt(@Figure.Parts)^);
      for Part := fpSelector to High(Part) do
      begin
        if (Part = fpSprite) and FIsGameWorld and (Figure.Parts[fpState] >= 0) and
          RuleActorSprite(Figure.Kind, Figure.Parts[fpTileX], Figure.Parts[fpTileY], Figure.Parts[fpState],
            RuleSprite) then
        begin
          if Bit(Hash2(cxNewSame, Figure.Kind, 99), Figure.Parts[fpSprite] = RuleSprite) then
          begin
            Figure.Parts[fpSprite] := RuleSprite;
            Last^.Parts[fpSprite] := RuleSprite;
            Continue;
          end;
        end;
        if Bit(Hash2(cxNewSame, Figure.Kind, Ord(Part)), Figure.Parts[Part] = Last^.Parts[Part]) then
          Figure.Parts[Part] := Last^.Parts[Part]
        else
          Figure.Parts[Part] := Last^.Parts[Part] + Signed(Hash2(cxNewPart, Figure.Kind, Ord(Part)),
            SmallInt(Figure.Parts[Part] - Last^.Parts[Part]));
        Last^.Parts[Part] := Figure.Parts[Part];
      end;
    end;
    FillChar(FLastSteps[Figure.Slot], SizeOf(TLanStep), 0);
    FNewPlace := PLongInt(@Figure.Parts)^;
    Add(Figure);
  end;
  for J := J to FNext^.Count - 1 do Add(FNext^.Items[J]);
end;

procedure TLanCoder.LearnSteps;
var
  I, Sure: Integer;
  Last: PLanStep;
begin
  for I := 0 to FNext^.Count - 1 do
  begin
    Sure := FDoubts[I].Sure;
    if (Sure >= Gone) or (Sure and not Missed in [RuleStay, RuleGone]) then Continue;
    Last := @FLastSteps[FNext^.Items[I].Slot];
    TakeStep(FFigures^.Items[I], FNext^.Items[I], Last^);
    if (Sure < Known) or (Sure >= Missed) then LearnStep(FFigures^.Items[I], FDoubts[I], Last^);
  end;
end;

procedure TLanCoder.DropGone;
var
  I, Left: Integer;
begin
  Left := 0;
  for I := 0 to FNext^.Count - 1 do
  begin
    if FDoubts[I].Sure = RuleGone then FillChar(FLastSteps[FNext^.Items[I].Slot], SizeOf(TLanStep), 0);
    if (FDoubts[I].Sure = RuleGone) or (FDoubts[I].Sure >= Gone) then Continue;
    if Left < I then FNext^.Items[Left] := FNext^.Items[I];
    Inc(Left);
  end;
  FNext^.Count := Left;
end;

procedure TLanCoder.AddBirth(const Figure: TLanFigure);
var
  At: Integer;
begin
  At := FNext^.Count;
  if At > LastLanSlot then Damaged;
  while (At > 0) and (FNext^.Items[At - 1].Slot > Figure.Slot) do
  begin
    FNext^.Items[At] := FNext^.Items[At - 1];
    Dec(At);
  end;
  if (At > 0) and (FNext^.Items[At - 1].Slot = Figure.Slot) then Damaged;
  FNext^.Items[At] := Figure;
  Inc(FNext^.Count);
  FillChar(FLastSteps[Figure.Slot], SizeOf(TLanStep), 0);
end;

procedure TLanCoder.UsePredicted;
var
  Predicted: PLanFigures;
begin
  Predicted := FNext;
  FNext := FFigures;
  FFigures := Predicted;
  FPredicted := False;
end;

procedure TLanCoder.TakePredicted;
var
  I: Integer;
begin
  LearnSteps;
  DropGone;
  for I := 0 to FBirthCount - 1 do AddBirth(FBirths[I]);
  UsePredicted;
end;

{ Figures that are not as predicted, or not as before if no tick has passed. }
procedure TLanCoder.CodeFigures(New: PLanFigures; Ticked: Boolean);
var
  I, Count: Integer;
  RawCount: LongWord;

  function Holds(const Figure: TLanFigure): Boolean;
  var
    I: Integer;
  begin
    I := 0;
    while (I < New^.Count) and (New^.Items[I].Slot < Figure.Slot) do Inc(I);
    Result := (I < New^.Count) and SameFigure(New^.Items[I], Figure);
  end;

begin
  if FDecoding then New := nil;
  if Ticked then PredictTick
  else
  begin
    FBirthCount := 0;
    FNext^.Count := FFigures^.Count;
    Move(FFigures^.Items, FNext^.Items, FNext^.Count * SizeOf(TLanFigure));
    for I := 0 to FNext^.Count - 1 do FDoubts[I].Sure := Resting;
  end;
  CodeOld(New);
  if Ticked then LearnSteps;
  DropGone;
  for I := 0 to FBirthCount - 1 do
    if Bit(Hash1(cxBirth, FBirths[I].Kind), (New <> nil) and Holds(FBirths[I])) then AddBirth(FBirths[I]);
  Count := 0;
  if New <> nil then Count := New^.Count - FNext^.Count;
  if FNext^.Count > LastLanSlot then Damaged;
  RawCount := Digits(Hash1(cxNewCount, Ord(Ticked)), Count);
  if RawCount > LongWord(LastLanSlot - FNext^.Count) then Damaged;
  Count := Integer(RawCount);
  if Count > 0 then
  begin
    CodeNew(New, Count);
    FPredicted := False;
  end
  else UsePredicted;
end;

function TLanCoder.DayExpected: Boolean;
begin
  Result := (FClock.DayLength > 0) and (FClock.DayTicks + 1 >= FClock.DayLength);
end;

procedure TLanCoder.CountTick(NewDay: Boolean);
begin
  if NewDay then FClock.DayTicks := 0 else FClock.DayTicks := MinInt(FClock.DayTicks + 1, LongestDay);
  if FClock.SeaTicks >= 0 then Inc(FClock.SeaTicks);
end;

{ What else a tick changes. }
function TLanCoder.GrowsAfter(DayTicks: Integer): Boolean;
begin
  Result := (FClock.DayLength > 0) and (DayTicks <= High(Byte)) and (DayTicks in GrowthTicks);
end;

procedure TLanCoder.EndTick(NewDay: Boolean);
begin
  CountTick(NewDay);
  if NewDay and (FForeseen = 0) then AdvanceHeaderDay;
  if not GrowsAfter(FClock.DayTicks) then Exit;
  if FForeseen > 0 then Inc(FForeseenGrowths) else GrowPalms;
end;

procedure TLanCoder.Foresee;
begin
  StepBack;
  ForeseeTick;
end;

procedure TLanCoder.ForeseeTick;
var
  I: Integer;
  NewDay: Boolean;
begin
  if FForeseen = 0 then
  begin
    Move(FFigures^, FKnown^, SizeOf(FFigures^.Count) + FFigures^.Count * SizeOf(TLanFigure));
    for I := 0 to FFigures^.Count - 1 do
      FKnownSteps[I] := FLastSteps[FFigures^.Items[I].Slot];
    FKnownClock := FClock;
  end;
  Inc(FForeseen);
  PredictTick;
  TakePredicted;
  NewDay := DayExpected;
  Inc(FForeseenDays, Ord(NewDay));
  EndTick(NewDay);
end;

{ The host's ticks were as foreseen. }
procedure TLanCoder.KeepForeseen;
var
  I: Integer;
begin
  FKept := FForeseen;
  FKeptDays := FForeseenDays;
  Dec(FRun, FForeseen);
  for I := 1 to FForeseenGrowths do GrowPalms;
  for I := 1 to FForeseenDays do AdvanceHeaderDay;
  FForeseenGrowths := 0;
  FForeseenDays := 0;
  FForeseen := 0;
  FReplacedCount := 0;
end;

function TLanCoder.ShownGrowths: Integer;
begin
  Result := FGrowths + FForeseenGrowths;
end;

procedure TLanCoder.ForgetForeseen;
var
  I: Integer;
begin
  if FForeseen = 0 then Exit;
  FForeseen := 0;
  FForeseenDays := 0;
  FForeseenGrowths := 0;
  FPredicted := False;
  Move(FKnown^, FFigures^, SizeOf(FKnown^.Count) + FKnown^.Count * SizeOf(TLanFigure));
  for I := 0 to FKnown^.Count - 1 do
    FLastSteps[FKnown^.Items[I].Slot] := FKnownSteps[I];
  FClock := FKnownClock;
  for I := FReplacedCount - 1 downto 0 do FSteps[FReplaced[I].Index] := FReplaced[I].Before;
  FReplacedCount := 0;
end;

{ Ticks as expected, before another one or the end. }
procedure TLanCoder.CodeRun;
var
  RawRun: LongWord;
begin
  RawRun := Digits(Hash1(cxRun, Ord(FLaterRun)), FRun);
  if RawRun > LongWord(MaxTickRun) then Damaged;
  FRun := Integer(RawRun);
  if not FLaterRun then FLongRun := FRun >= LongRun;
  FLaterRun := True;
end;

procedure TLanCoder.FetchTick;
begin
  Fetch(@TLanCoder.Expects, 512); { and CodeTick, which follows it }
  Fetch(@TLanCoder.TakeAhead, 128);
  Fetch(@SameBytes, 256);
  if FAhead > 0 then
    with FAheads[FAheadUsed] do Fetch(@FAheadItems[First],
      (FAheads[FAheadUsed + 1].First - First) * SizeOf(TLanFigure));
end;

function TLanCoder.Expects(New: PLanFigures; const Tick: TLanTick): Boolean;
var
  First, Count, Bytes: Integer;
begin
  FLooked := True;
  if FAhead > 0 then
  begin
    First := FAheads[FAheadUsed].First;
    Count := FAheads[FAheadUsed + 1].First - First;
    Bytes := Count * SizeOf(TLanFigure);
    FPlain := (Tick.NewDay = FAheads[FAheadUsed].NewDay) and (Tick.SoundCount = 0) and (New^.Count = Count) and
      (SameBytes(@New^.Items, @FAheadItems[First], Bytes) = Bytes);
    Result := FPlain;
    if Result then Exit;
    StepBack;
  end;
  PredictTick;
  FHit := IsPredicted(New^);
  FPlain := FHit and (Tick.NewDay = DayExpected) and (Tick.SoundCount = 0);
  Result := FPlain;
end;

function TLanCoder.CodeTick(New: PLanFigures; var Tick: TLanTick): Boolean;
var
  I: Integer;

  procedure TakeExpected;
  begin
    PredictTick;
    TakePredicted;
    EndTick(Tick.NewDay);
  end;

begin
  Result := True;
  if FDecoding then
  begin
    Tick.SoundCount := 0;
    if not FRunRead then
    begin
      CodeRun;
      FRunRead := True;
      if FRun >= FForeseen then KeepForeseen else ForgetForeseen;
    end;
    if FKept > 0 then
    begin
      Dec(FKept);
      Tick.NewDay := FKeptDays > 0;
      Dec(FKeptDays, Ord(Tick.NewDay));
      Exit;
    end;
    if FRun > 0 then
    begin
      Dec(FRun);
      Tick.NewDay := DayExpected;
      TakeExpected;
      Exit;
    end;
    FRunRead := False;
  end
  else
  begin
    if (New <> nil) and not FLooked then Expects(New, Tick);
    FLooked := False;
    if (New <> nil) and FPlain then
    begin
      Inc(FRun);
      if FAhead > 0 then TakeAhead else TakeExpected;
      if (FAhead = 0) and (FRun >= SteadyRun) then LookAhead;
      Exit;
    end;
    StepBack;
    CodeRun;
    FRun := 0;
  end;
  Result := Flag(lfTick, New <> nil);
  if not Result then Exit;
  if Flag(lfHit, FHit) then
  begin
    PredictTick;
    TakePredicted;
  end
  else CodeFigures(New, True);
  Tick.NewDay := DayExpected xor Flag(lfDay, Tick.NewDay <> DayExpected);
  EndTick(Tick.NewDay);
  I := 0;
  while Flag(lfSound, I < Tick.SoundCount) do
  begin
    if I = MaxTickSounds then Damaged;
    with Tick.Sounds[I] do
    begin
      if Bit(Hash1(cxSound, 0), Effect = FLastEffect) then Effect := FLastEffect
      else Effect := ByteValue(Hash1(cxSound, 1), Effect);
      FLastEffect := Effect;
      { Most come from the figure that has just appeared. }
      if Bit(Hash1(cxSound, 2), TileX + TileY shl 16 = FNewPlace) then
      begin
        TileX := FNewPlace and High(Byte);
        TileY := FNewPlace shr 16 and High(Byte);
      end
      else
      begin
        TileX := Number(lnTileX, TileX);
        TileY := Number(lnTileY, TileY);
      end;
    end;
    Inc(I);
    if FDecoding then Tick.SoundCount := I;
  end;
end;

{ The sharks and whales of an island as old as FClock.SeaTicks. }
procedure TLanCoder.ReplaySea;
var
  Ticks: Integer;
begin
  Ticks := FClock.SeaTicks;
  FClock.SeaTicks := 0;
  while FClock.SeaTicks < Ticks do
  begin
    PredictTick;
    TakePredicted;
    Inc(FClock.SeaTicks);
  end;
end;

procedure TLanCoder.CodeReport(var Report: TLanReport; const New: TLanWorld; Moved: PLanFigures);
var
  First: Boolean;
  NextTurn, Delta, DeltaLen: Integer;
  NextSea, NextDayTicks, NextDayLen: Int64;
begin
  First := not FHasWorld;
  FPredicted := False;
  if First then
  begin
    FTickTime := UsualTickTime;
    FClock.DayLength := UsualDay;
  end;
  if Flag(lfTurn, Report.Turn <> FTurn) then
  begin
    if FTurn = 0 then NextTurn := FLastTurn + 1 else NextTurn := 0;
    FTurn := NextTurn + Number(lnTurn, Report.Turn - NextTurn);
    if FTurn <> 0 then FLastTurn := FTurn;
  end;
  if FDecoding then
  begin
    Report.Turn := FTurn;
    Report.Answered := 0;
    Report.Ping := 0;
  end;
  if Flag(lfAnswered, Report.Answered <> 0) then Report.Answered := Number(lnAnswered, Report.Answered);
  if Flag(lfPing, Report.Ping <> 0) then Report.Ping := Number(lnPing, Report.Ping);
  if Flag(lfTickTime, Report.TickTime <> FTickTime) then
    Inc(FTickTime, Number(lnTickTime, Report.TickTime - FTickTime));
  Report.TickTime := FTickTime;
  if Flag(lfSea, Report.Clock.SeaTicks <> FClock.SeaTicks) then
  begin
    Delta := Number(lnSea, Report.Clock.SeaTicks - FClock.SeaTicks);
    NextSea := Int64(FClock.SeaTicks) + Delta;
    if (NextSea < NoSea) or (NextSea > MaxSeaTicks) then Damaged;
    FClock.SeaTicks := Integer(NextSea);
  end;
  if First and (FClock.SeaTicks > 0) then FClock.DayTicks := FClock.SeaTicks mod UsualDay;
  if Flag(lfCalendar, (Report.Clock.DayTicks <> FClock.DayTicks) or (Report.Clock.DayLength <> FClock.DayLength)) then
  begin
    Delta := Number(lnDayTicks, Report.Clock.DayTicks - FClock.DayTicks);
    DeltaLen := Number(lnDayLength, Report.Clock.DayLength - FClock.DayLength);
    NextDayTicks := Int64(FClock.DayTicks) + Delta;
    NextDayLen := Int64(FClock.DayLength) + DeltaLen;
    if (NextDayTicks < 0) or (NextDayTicks > LongestDay) or (NextDayLen < 0) or (NextDayLen > LongestDay) then Damaged;
    FClock.DayTicks := Integer(NextDayTicks);
    FClock.DayLength := Integer(NextDayLen);
  end;
  Report.Clock := FClock;
  Report.HasWorld := Flag(lfWorld, Report.HasWorld);
  if Report.HasWorld then CodeWorld(New);
  if First and FSeeded and (FClock.SeaTicks <= LongestReplay) then ReplaySea;
  Report.Moved := Flag(lfMoved, (Moved <> nil) and not SameLanFigures(Moved^, FFigures^));
  if Report.Moved then CodeFigures(Moved, False);
  Report.OnTime := Flag(lfOnTime, Report.OnTime);
  Report.Stands := Flag(lfStands, Report.Stands);
end;

procedure TLanCoder.FinishEncodingBuf(var Data: Pointer; var Bytes: Integer);
var
  Tail, I: Integer;
  Mask, Value: LongWord;
begin
  Value := 0;
  for Tail := 0 to CodeBytes do
  begin
    if Tail = 0 then Mask := MaxRangeWord
    else if Tail = CodeBytes then Mask := 0
    else Mask := MaxRangeWord shr (8 * Tail);
    if FLow = 0 then Value := 0
    else if FLow > MaxRangeWord - Mask then Continue
    else Value := (FLow + Mask) and not Mask;
    if Value > FHigh then Continue;
    if FAt + Tail > FOutCap then GrowOutBuf(FAt + Tail);
    for I := 1 to Tail do
    begin
      FOutBuf^[FAt] := Byte(Value shr (32 - 8 * I));
      Inc(FAt);
    end;
    Break;
  end;
  while (FAt > 0) and (FOutBuf^[FAt - 1] = 0) do Dec(FAt);
  Data := FOutBuf;
  Bytes := FAt;
end;

function TLanCoder.FinishEncoding: AnsiString;
var
  Data: Pointer;
  Bytes: Integer;
begin
  FinishEncodingBuf(Data, Bytes);
  SetLength(Result, Bytes);
  if Bytes > 0 then Move(Data^, Result[1], Bytes);
end;

procedure TLanCoder.FinishDecoding;
begin
  if FAt < FInLen then Damaged;
end;

procedure InitTables;
var
  DeltaNorth, DeltaNorthWest, DeltaWest: Integer;
  K: Byte;
begin
  HasSSE2 := DetectSSE2;
  for DeltaNorth := -1 to 1 do
    for DeltaNorthWest := -1 to 1 do
      for DeltaWest := -1 to 1 do
        SlopeLut[DeltaNorth, DeltaNorthWest, DeltaWest] := MaxSlopeKind + 1;
  for K := 0 to MaxSlopeKind do
    if (SlopeCornerDeltas[K, 0] >= -1) and (SlopeCornerDeltas[K, 0] <= 1) and
       (SlopeCornerDeltas[K, 1] >= -1) and (SlopeCornerDeltas[K, 1] <= 1) and
       (SlopeCornerDeltas[K, 2] >= -1) and (SlopeCornerDeltas[K, 2] <= 1) then
      SlopeLut[SlopeCornerDeltas[K, 0], SlopeCornerDeltas[K, 1], SlopeCornerDeltas[K, 2]] := K;
end;

initialization
  InitTables;
end.
