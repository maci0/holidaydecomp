unit LANCODE;
{ Codes the worlds and figures a LAN host sends. Both sides keep the last world, the last figures and the same statistics,
  so a message holds only what those do not predict. One routine codes and decodes each part: a decoder ignores the value
  it is given and returns the one that was sent. Both sides must code the same messages in the same order.
  The coder's world changes in place, so a message costs as much time as it has changes, and the search for them. }

{$R-}{$Q-}

interface

uses SysUtils;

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
  end;

  { Where the parts of a world lie: in the game's own tables or in a coder. }
  TLanWorld = record
    Header, Coarse, Regions: PChar;
    Grids: TLanGrids;
    Lists: array[TLanList] of PChar;
    Growths: Integer; { rounds of palm growth so far }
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
  { What follows the ticks of a state message. }
  TLanReport = record
    Turn: Integer; { the number for the guest's actions, 0 while it may not act }
    Answered: Integer; { how many more of them the host has handled }
    Ping: Integer; { of a new measurement, in tenths of a millisecond, or 0 }
    TickTime: Integer; { how long the host's ticks take, in 16ths of a millisecond }
    HasWorld: Boolean;
    Moved: Boolean; { figures between two ticks }
    OnTime: Boolean; { sent as soon as the last tick was over }
  end;

const
  LanGridBytes = LanCells * (Ord(High(TLanGrid)) + 1);
  LanMapBytes = LanGridBytes + LanCoarseBytes + LanRegionBytes;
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

  TLanFlag = (lfTick, lfSound, lfTurn, lfAnswered, lfPing, lfTickTime, lfWorld, lfMoved, lfOnTime);
  TLanNumber = (lnTurn, lnAnswered, lnPing, lnTickTime, lnEffect, lnTileX, lnTileY);

  TLanCells = array[0..LanCells - 1] of Word;
  TLanCellClass = (ccDecoration, ccPalm, ccStructure, ccSand, ccLand, ccWater);

  PByteBuf = ^TByteBuf;
  TByteBuf = array[0..MaxInt - 1] of Byte;

  TLanCoder = class
  private
    { Compact L2-resident 16-bit probability models: P in [15..65520], Shift = 4. }
    FHashModels: array[0..65535] of Word;
    FFlagModels: array[TLanFlag] of Word;
    FDayModels: array[0..1000] of Word;
    FAllHitModels: array[0..3] of Word;
    FHitModels: array[0..LastLanKind, 0..15] of Word;
    FGoneModels: array[0..LastLanKind] of Word;
    FSkipModels: array[0..LastLanKind] of Word;
    FGuesses: array[0..4095] of TLanGuess;
    FSteps: array of TLanStoredStep;
    FSyncSteps: array[0..2047] of Word;
    FSyncStepCount: Integer;
    FSyncStepFull: Boolean;
    FLastSteps: TLanSteps;
    FNewValues: array[0..LastLanKind] of TLanStep;
    FRecentKinds: array[0..3] of Byte;
    FPlaces: array[0..LastLanKind, 0..PlaceCount - 1] of LongInt; { where figures of a kind last appeared }
    FFigures, FNext: PLanFigures;
    FDoubts: array[0..LastLanSlot] of TLanDoubt; { how the next figures were predicted }
    FAllHit: Boolean;
    FTurn, FTickTime, FDayTicks: Integer;
    { The state after the last message, while the ticks after it are foreseen. }
    FForeseen, FForeseenDays: Integer;
    FKnown: PLanFigures;
    FKnownSteps: TLanSteps;
    FKnownDayTicks: Integer;
    FReplaced: array of record Index: Integer; Before: TLanStoredStep; end;
    FReplacedCount: Integer;
    FOutBuf: PByteBuf;
    FOutCap: Integer;
    FInPtr: PByteBuf;
    FInLen: Integer;
    FInHold: AnsiString;
    FAt: Integer;
    FLow, FHigh, FCode: LongWord;
    FDecoding: Boolean;
    FHasWorld: Boolean;
    FIsGameWorld: Boolean;
    FGroundPtr, FSlopePtr: PChar;
    FHeader: array[0..LanHeaderBytes - 1] of Char;
    FMap: array[0..LanMapBytes - 1] of Char;
    FLists: array[TLanList] of AnsiString;
    FGrowths: Integer;
    FClass: array[0..LanCells - 1] of TLanCellClass;
    FClassCounts: array[0..LanSide - 1, TLanCellClass] of Integer; { by columns of cells }
    FClassTotals: array[TLanCellClass] of Integer;
    FRated: array[0..LanCells - 1] of Boolean; { cells whose rating this message changed }
    FCells: TLanCells;
    procedure GrowOutBuf(Need: Integer);
    function BitState(var Model: Word; Value: Boolean): Boolean;
    function Bit(Context: LongWord; Value: Boolean): Boolean;
    function ByteValue(Context: LongWord; Value: Byte): Byte;
    function Digits(Context, Value: LongWord): LongWord;
    function Signed(Context: LongWord; Value: Integer): Integer;
    function Guess(Kind: Integer; Context: LongWord; Value: Byte): Byte;
    procedure CodeFirstHeader(New: PChar);
    procedure CodeHeader(New: PChar);
    procedure CodeFirstMap(const New: TLanWorld);
    procedure GenerateSeededIsland(const Seed: TLanIslandSeed);
    procedure SetClass(Cell: Integer);
    procedure SetClasses;
    function CountMembers(Kind: TLanCellClass; var Cell: Integer; Target: Integer): Integer;
    function SkipMembers(Kind: TLanCellClass; var Cell: Integer; Count: Integer): Integer;
    procedure GrowPalms;
    procedure AdvanceHeaderDay;
    procedure CodeCells(const New: TLanGrids);
    procedure CodeRuns(Context: LongWord; Old, New: PChar; Size: Integer);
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
    procedure PredictFigures;
    procedure LearnSteps;
    procedure UsePredicted;
    procedure CountDay(NewDay: Boolean);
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
    { New holds the figures after another tick, or is nil after the last one. False then. }
    function CodeTick(New: PLanFigures; var Tick: TLanTick): Boolean;
    { Moves the figures on by one tick that brings nothing the coder does not expect. The next message takes that back. }
    procedure Foresee;
    procedure ForgetForeseen;
    property Foreseen: Integer read FForeseen;
    property ForeseenDays: Integer read FForeseenDays;
    { New becomes the coder's world, and Moved its figures. }
    procedure CodeReport(var Report: TLanReport; const New: TLanWorld; Moved: PLanFigures);
    function World: TLanWorld;
    property HasWorld: Boolean read FHasWorld;
    property Turn: Integer read FTurn;
    function Differs(const New: TLanWorld): Boolean;
    function WorldBytes: Integer;
    { Its parts one after the other. }
    function CopyWorld: AnsiString;
    { The last ones coded. }
    property Figures: PLanFigures read FFigures;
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
{ Lists the cells in which the grids differ, by rising number. }
function ListChangedCells(const Old, New: TLanGrids; var Cells: TLanCells): Integer;
{ Data holds a world's parts one after the other. }
function WorldIn(const Data: AnsiString; Growths: Integer = 0): TLanWorld;
{ The random numbers for one round of palm growth. Both games draw them, so most palms grow without being sent. }
function GrowthSeed(Round: Integer): Integer;

implementation

const
  ModelMask = 65535;
  InitialModelWord = Word($8000); { P = 32768 / 65536 (50%) }
  ProbShift = 4;
  StepBits = 16;
  CodeBytes = SizeOf(LongWord);
  MaxRangeWord = LongWord($FFFFFFFF);
  Multiplier: LongWord = $2F0B4C47;
  Spreader: LongWord = $9E3779B1;
  KeyFactor = Integer($9E3779B1);
  CountsAt = LanHeaderBytes - SizeOf(TLanCounts);
  CoarseAt = LanGridBytes;
  RegionAt = CoarseAt + LanCoarseBytes;
  CompanyBytes = 32; { an amount for each company, followed by those of the next month }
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
  MaxGrowths = 10000;
  LongestDay = 1000; { ticks }
  WorldVersion = 7;
  HeaderDayAt = 7;
  HeaderMonthAt = 8;
  HeaderYearAt = 275;
  RulesPricesAt = 16332;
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
  TContext = (cxFlag, cxNumber, cxHeadMore, cxHeadGap, cxHeadValue, cxCounts, cxCount, cxOcean, cxHeight, cxCell,
    cxCoarse, cxRegion, cxMap, cxChanged, cxGap, cxMask, cxCellValue, cxList, cxWhere, cxRecord, cxColumn, cxColumnValue,
    cxGuess, cxAllHit, cxHit, cxGone, cxSkip, cxWrong, cxPart, cxNewCount, cxNewSlot, cxNewKind, cxNewSkip, cxNewSame,
    cxNewPart, cxGrowth, cxPlace, cxDay, cxSeed, cxLz);
  PLanCounts = ^TLanCounts;
  PLanStep = ^TLanStep;

var
  HasSSE2: Boolean;
  SlopeLut: array[-1..1, -1..1, -1..1] of Byte;
  { Always False between calls. }
  Marks: array[0..LanCells - 1] of Boolean;
  MarkedColumns: array[0..LanSide - 1] of Boolean;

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

function ListChangedCells(const Old, New: TLanGrids; var Cells: TLanCells): Integer;
var
  Grid: TLanGrid;
  X, Cell: Integer;
begin
  for Grid := Low(Grid) to High(Grid) do
  begin
    Cell := SameBytes(Old[Grid], New[Grid], LanCells);
    while Cell < LanCells do
    begin
      Marks[Cell] := True;
      MarkedColumns[Cell div LanSide] := True;
      Inc(Cell);
      Inc(Cell, SameBytes(Old[Grid] + Cell, New[Grid] + Cell, LanCells - Cell));
    end;
  end;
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

{ Deterministic sprite for simple counter-driven actor kinds (OBJEKT.AdvanceActorSlotState). }
function RuleActorSprite(Kind, TileX, TileY, Counter: Integer; var Sprite: SmallInt): Boolean;
begin
  Result := True;
  case Kind of
    1: Sprite := ((Counter + TileX + TileY) mod 10) + 24;
    2: Sprite := WhaleSprites[Counter mod 28];
    3: Sprite := ((Counter + TileX + TileY) mod 12) + 35;
    4: Sprite := Counter + 227;
    5: Sprite := Counter div 2 + 239;
    28: Sprite := Counter + 259;
    29: Sprite := Counter + 267;
    30: Sprite := Counter + 275;
    31: Sprite := Counter + 283;
    38: Sprite := Counter + 339;
    39: Sprite := Counter div 2 + 359;
    40: Sprite := Counter mod 8 + 364;
    41: Sprite := Counter + 372;
    48: Sprite := Counter + 432;
    49: Sprite := Counter + 438;
    50: Sprite := Counter + 447;
    51: Sprite := Counter + 454;
    52: Sprite := Counter + 461;
    59: Sprite := Counter mod 2 + 502;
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
begin
  inherited Create;
  FillWords(@FHashModels, Length(FHashModels), InitialModelWord);
  FillWords(@FFlagModels, Length(FFlagModels), InitialModelWord);
  FillWords(@FDayModels, Length(FDayModels), InitialModelWord);
  FillWords(@FAllHitModels, Length(FAllHitModels), InitialModelWord);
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
begin
  while FOutCap < Need do FOutCap := FOutCap * 2;
  ReallocMem(FOutBuf, FOutCap);
end;

function TLanCoder.World: TLanWorld;
var
  List: TLanList;
begin
  Result.Header := FHeader;
  Result.Grids := GridsIn(FMap);
  Result.Coarse := @FMap[CoarseAt];
  Result.Regions := @FMap[RegionAt];
  for List := Low(List) to High(List) do Result.Lists[List] := PChar(FLists[List]);
  Result.Growths := FGrowths;
  FillChar(Result.IslandSeed, SizeOf(Result.IslandSeed), 0);
end;

function TLanCoder.WorldBytes: Integer;
var
  List: TLanList;
begin
  Result := SizeOf(FHeader) + SizeOf(FMap);
  for List := Low(List) to High(List) do Inc(Result, Length(FLists[List]));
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
end;

procedure TLanCoder.StartDecodingBuf(Data: Pointer; Bytes: Integer);
var
  I: Integer;
  B: Byte;
begin
  ForgetForeseen;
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

procedure TLanCoder.CopyForesightFrom(Source: TLanCoder);
var
  I, Idx: Integer;
  Slot: Word;
begin
  ForgetForeseen;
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
  FDayTicks := Source.FDayTicks;
  FDayModels := Source.FDayModels;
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
      Model := Word(P + (($FFFF - P) shr ProbShift));
    end
    else
    begin
      Low := Middle + 1;
      Model := Word(P - (P shr ProbShift));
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
      Model := Word(P + (($FFFF - P) shr ProbShift));
    end
    else
    begin
      Low := Middle + 1;
      Model := Word(P - (P shr ProbShift));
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
        FHashModels[Idx] := Word(P + (($FFFF - P) shr ProbShift));
        Bits := Bits * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word(P - (P shr ProbShift));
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
    if At + 16 > FOutCap then GrowOutBuf(At + 16);
    for I := 7 downto 0 do
    begin
      Idx := (Base + Bits) and ModelMask;
      P := FHashModels[Idx];
      Middle := Low + ((High - Low) shr 16) * P;
      if Odd(Value shr I) then
      begin
        High := Middle;
        FHashModels[Idx] := Word(P + (($FFFF - P) shr ProbShift));
        Bits := Bits * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word(P - (P shr ProbShift));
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
        FHashModels[Idx] := Word(P + (($FFFF - P) shr ProbShift));
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word(P - (P shr ProbShift));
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
        FHashModels[Idx] := Word(P + (($FFFF - P) shr ProbShift));
        Result := Result * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word(P - (P shr ProbShift));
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
    if At + 40 > FOutCap then GrowOutBuf(At + 40);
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
        FHashModels[Idx] := Word(P + (($FFFF - P) shr ProbShift));
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word(P - (P shr ProbShift));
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
        FHashModels[Idx] := Word(P + (($FFFF - P) shr ProbShift));
        Result := Result * 2 + 1;
      end
      else
      begin
        Low := Middle + 1;
        FHashModels[Idx] := Word(P - (P shr ProbShift));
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
  Result := BitState(FFlagModels[Kind], Value);
end;

function TLanCoder.Number(Kind: TLanNumber; Value: Integer): Integer;
begin
  Result := Signed(Hash1(cxNumber, Ord(Kind)), Value);
end;

{ Structured first-header coder: exploits TWorldRules column structure (Prices, Buildings, StatisticsMatrix) and
  zero/4-byte-repeat runs in History, falling back to zero/4-byte RLE for non-game headers. }
procedure TLanCoder.CodeFirstHeader(New: PChar);
var
  Structured: Boolean;
  PVal: array[0..3] of LongInt;
  BVal: array[0..9] of SmallInt;
  Prev32, Cur32, D32: LongInt;
  Prev16, Cur16, D16, PrevD16: Integer;
  R, C: Integer;

  procedure CodeSpanRle(StartAt, EndAt: Integer);
  var
    I, Z, RLen: Integer;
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
        Z := 1 + Integer(Digits(Hash1(cxLz, 2), Z - 1));
        if (Z < 1) or (I + Z > EndAt) then Damaged;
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
        RLen := 4 + Integer(Digits(Hash1(cxLz, 4), RLen - 4));
        if (RLen < 4) or (I + RLen > EndAt) then Damaged;
        for Z := 0 to RLen - 1 do FHeader[I + Z] := FHeader[I + Z - 4];
        Inc(I, RLen);
        Continue;
      end;
      if FDecoding then B := 0 else B := Ord(New[I]);
      FHeader[I] := Char(ByteValue(Hash1(cxLz, 5 + (I and 3)), B));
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
        D32 := Cur32 - Prev32;
      end
      else
        D32 := 0;
      if Bit(Hash2(cxLz, 10, C), D32 = 0) then
        Cur32 := Prev32
      else
        Cur32 := Prev32 + Signed(Hash2(cxLz, 11, C), D32);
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
    PrevD16 := 0;
    for R := 0 to RulesBuildingCount - 1 do
    begin
      if not FDecoding then
      begin
        Move((New + RulesBuildingsAt + R * RulesBuildingStride)^, BVal, 20);
        Cur16 := BVal[C];
        if C = 1 then Dec(Cur16, BVal[0]);
        D16 := Cur16 - Prev16;
      end
      else
        D16 := 0;
      if Bit(Hash2(cxLz, 20, C), D16 = 0) then
        D16 := 0
      else if Bit(Hash2(cxLz, 21, C), D16 = PrevD16) then
        D16 := PrevD16
      else
        D16 := Signed(Hash2(cxLz, 22, C), D16);
      Cur16 := SmallInt(Prev16 + D16);
      Prev16 := Cur16;
      PrevD16 := D16;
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
      D16 := PSmallInt(New + RulesStatsAt + R * 2)^ - Prev16
    else
      D16 := 0;
    if Bit(Hash1(cxLz, 30), D16 = 0) then D16 := 0
    else D16 := Signed(Hash1(cxLz, 31), D16);
    Cur16 := SmallInt(Prev16 + D16);
    Prev16 := Cur16;
    PSmallInt(@FHeader[RulesStatsAt + R * 2])^ := SmallInt(Cur16);
  end;
  CodeSpanRle(RulesStatsEnd, CountsAt);
end;

{ The changed bytes, as differences, each after the number of unchanged ones before it. }
procedure TLanCoder.CodeHeader(New: PChar);
var
  At, Next, Last, Delta: Integer;
  Value: PLongInt;
begin
  if not FHasWorld then
  begin
    CodeFirstHeader(New);
    Exit;
  end;
  At := 0;
  Last := 0;
  repeat
    Next := At;
    if not FDecoding then Inc(Next, SameBytes(@FHeader[At], New + At, CountsAt - At));
    if not Bit(Hash1(cxHeadMore, Last), Next < CountsAt) then Break;
    Next := At + Integer(Digits(Hash1(cxHeadGap, Last), Next - At));
    if (Next < At) or (Next >= CountsAt) then Damaged;
    if Next > CountsAt - SizeOf(LongInt) then
    begin
      if FDecoding then At := 0 else At := Ord(New[Next]);
      Inc(FHeader[Next], ByteValue(Hash1(cxHeadValue, Next), (At - Ord(FHeader[Next])) and 255));
      At := Next + 1;
    end
    else
    begin
      Value := PLongInt(@FHeader[Next]);
      if (Value^ = 0) and (Next >= CompanyBytes) then Value^ := PLongInt(@FHeader[Next - CompanyBytes])^;
      Delta := 0;
      if not FDecoding then Delta := PLongInt(New + Next)^ - Value^;
      Inc(Value^, Signed(Hash1(cxHeadValue, Next), Delta));
      At := Next + SizeOf(LongInt);
    end;
    Last := At;
  until False;
end;

{ Deterministic terrain slope lookup from 4 corner heights (MAP.UpdateAllTerrainSlopes). }
function ComputeSlopeFromCorners(H00, H01, H10, H11: Integer): Byte;
var
  D0, D1, D2: Integer;
begin
  if (H00 or H01 or H10 or H11) = 0 then
  begin
    Result := WaterSlope;
    Exit;
  end;
  D0 := H10 - H11; { [X, Y-1] - [X, Y] }
  D1 := H00 - H11; { [X-1, Y-1] - [X, Y] }
  D2 := H01 - H11; { [X-1, Y] - [X, Y] }
  if (D0 >= -1) and (D0 <= 1) and (D1 >= -1) and (D1 <= 1) and (D2 >= -1) and (D2 <= 1) then
  begin
    Result := SlopeLut[D0, D1, D2];
    Exit;
  end;
  if (D0 = 1) and (D1 = 2) and (D2 = 1) then Result := 8
  else if (D0 = -1) and (D1 = -2) and (D2 = -1) then Result := 10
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
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2; Inc(PendingCount);
              Dec(TY); Step := 0;
            end
            else if (TY > 0) and (TX + 1 < LanSide) and (H(TX + 1, TY) > 0) and (H(TX + 1, TY - 1) > 0) and
              (Regions^[TX shr 1, TY - 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2; Inc(PendingCount);
              Inc(TX); Dec(TY); Step := 0;
            end
            else Step := 2;
          end
          else if (TY > 0) and (H(TX, TY - 1) > 0) and (Regions^[TX shr 1, TY - 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2; Inc(PendingCount);
            Dec(TY); Step := 0;
          end
          else if (TY > 0) and (H(TX - 1, TY) > 0) and (H(TX - 1, TY - 1) > 0) and
            (Regions^[TX shr 1, TY - 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 2; Inc(PendingCount);
            Dec(TX); Dec(TY); Step := 0;
          end
          else Step := 2;
        2:
          if (TX and 1) = 0 then
          begin
            if (TY + 1 < LanSide) and (H(TX, TY + 1) > 0) and (Regions^[TX shr 1, TY + 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3; Inc(PendingCount);
              Inc(TY); Step := 0;
            end
            else if (TY + 1 < LanSide) and (TX + 1 < LanSide) and (H(TX + 1, TY) > 0) and (H(TX + 1, TY + 1) > 0) and
              (Regions^[TX shr 1, TY + 1] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3; Inc(PendingCount);
              Inc(TX); Inc(TY); Step := 0;
            end
            else Step := 3;
          end
          else if (TY + 1 < LanSide) and (H(TX, TY + 1) > 0) and (Regions^[TX shr 1, TY + 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3; Inc(PendingCount);
            Inc(TY); Step := 0;
          end
          else if (TY + 1 < LanSide) and (H(TX - 1, TY) > 0) and (H(TX - 1, TY + 1) > 0) and
            (Regions^[TX shr 1, TY + 1] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 3; Inc(PendingCount);
            Dec(TX); Inc(TY); Step := 0;
          end
          else Step := 3;
        3:
          if (TX and 1) = 0 then
          begin
            if (TX > 0) and (H(TX - 1, TY) > 0) and (Regions^[(TX shr 1) - 1, TY] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 4; Inc(PendingCount);
              Dec(TX); Step := 0;
            end
            else Step := 4;
          end
          else if (TX >= 2) and (H(TX - 1, TY) > 0) and (H(TX - 2, TY) > 0) and
            (Regions^[(TX shr 1) - 1, TY] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 4; Inc(PendingCount);
            Dec(TX, 2); Step := 0;
          end
          else Step := 4;
        4:
          if (TX and 1) = 0 then
          begin
            if (TX + 2 < LanSide) and (H(TX + 1, TY) > 0) and (H(TX + 2, TY) > 0) and
              (Regions^[(TX shr 1) + 1, TY] = UnassignedId) then
            begin
              PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 5; Inc(PendingCount);
              Inc(TX, 2); Step := 0;
            end
            else Step := 5;
          end
          else if (TX + 1 < LanSide) and (H(TX + 1, TY) > 0) and
            (Regions^[(TX shr 1) + 1, TY] = UnassignedId) then
          begin
            PendingX[PendingCount] := TX; PendingY[PendingCount] := TY; PendingStep[PendingCount] := 5; Inc(PendingCount);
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
procedure TLanCoder.GenerateSeededIsland(const Seed: TLanIslandSeed);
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
            RaisePolygon((TerrainPathBounds[12, 2] - TerrainPathBounds[12, 0]) * Random(101) div 100 + TerrainPathBounds[12, 0],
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

    { PopulateTerrainVariantsAndPalmTrees }
    RandSeed := Seed.PalmSeed;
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
  finally
    RandSeed := SavedSeed;
  end;
end;

procedure TLanCoder.CodeFirstMap(const New: TLanWorld);
var
  Grid: TLanGrids;
  Kind: TLanGrid;
  Seed: TLanIslandSeed;
  X, Y, Cell, West, North, Lowest, RunLen, I, ParamCount: Integer;
  HeightHere, HeightWest, HeightNorth, HeightNorthWest, HeightSouthWest, PredH, DiffH: Integer;
  SlopeHere, PredSlope, GroundHere, StructureHere, WestValue, NorthValue: Integer;
  HasSeed, HasOwner, HasRating, Same: Boolean;
  Place: LongWord;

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
  HasSeed := Bit(Hash1(cxSeed, 0), not FDecoding and (New.IslandSeed.Mode in [1..3]));
  if HasSeed then
  begin
    if not FDecoding then Seed := New.IslandSeed else FillChar(Seed, SizeOf(Seed), 0);
    Seed.Mode := ByteValue(Hash1(cxSeed, 1), Seed.Mode);
    if not (Seed.Mode in [1..3]) then Damaged;
    Seed.PalmChance := ByteValue(Hash1(cxSeed, 2), Seed.PalmChance);
    Seed.TerrainSeed := Signed(Hash1(cxSeed, 3), Seed.TerrainSeed);
    Seed.PalmSeed := Signed(Hash1(cxSeed, 4), Seed.PalmSeed);
    case Seed.Mode of
      1: ParamCount := 6;
      2: ParamCount := 2;
    else
      ParamCount := 3;
    end;
    for I := 0 to ParamCount - 1 do
    begin
      Seed.Params[I] := Signed(Hash2(cxSeed, 5, I), Seed.Params[I]);
      if (Seed.Params[I] < 0) or (Seed.Params[I] > 500) then Damaged;
    end;
    GenerateSeededIsland(Seed);
    SetClasses;
    { Replay palm growth rounds that happened before the guest joined. }
    I := FGrowths;
    FGrowths := 0;
    while FGrowths < I do GrowPalms;
    CodeCells(New.Grids);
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
      RunLen := 1 + Integer(Digits(Hash1(cxOcean, 1), RunLen - 1));
      if (RunLen < 1) or (Cell + RunLen > LanCells) then Damaged;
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
    if Bit(Hash4(cxHeight, 0, HeightWest - HeightNorthWest, HeightWest - HeightSouthWest, HeightWest - HeightNorth), DiffH = 0) then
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
    Next := At + Integer(Digits(Mix(Context, 2 + Last), Next - At));
    if (Next < At) or (Next >= Size) then Damaged;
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
  Saved, Sample, Cell: Integer;
  Structures, Variants, Grounds: PChar;
begin
  Inc(FGrowths);
  Saved := RandSeed;
  RandSeed := GrowthSeed(FGrowths);
  Structures := @FMap[Ord(lgStructure) * LanCells];
  Variants := @FMap[Ord(lgVariant) * LanCells];
  Grounds := @FMap[Ord(lgGround) * LanCells];
  for Sample := 1 to 30 do
  begin
    Cell := Random(LanSide - 1) * LanSide;
    Inc(Cell, Random(LanSide - 1));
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
procedure TLanCoder.CodeCells(const New: TLanGrids);
const
  Order: array[0..6] of TLanGrid = (lgStructure, lgGround, lgHeight, lgSlope, lgVariant, lgOwner, lgRating);
var
  Grids: TLanGrids;
  Counts: array[TLanCellClass] of Integer;
  Coded: TLanCells;
  Kind: TLanCellClass;
  Grid: TLanGrid;
  Cell, I, J, CodedCount, Listed, At, Members, Gap, Spread, Last, Mask, OldStructure, Neighbor: Integer;
  Place: LongWord;
  Changed: Boolean;

  function Target(Grid: TLanGrid): Byte;
  begin
    if FDecoding then Result := 0 else Result := Ord(New[Grid][Cell]);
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
  if not FDecoding then Listed := ListChangedCells(Grids, New, FCells);
  if not Bit(Hash1(cxMap, 0), Listed > 0) then Exit;
  for I := 0 to Listed - 1 do Inc(Counts[FClass[FCells[I]]]);
  CodedCount := 0;
  for Kind := Low(Kind) to High(Kind) do
  begin
    Counts[Kind] := Digits(Hash1(cxChanged, Ord(Kind)), Counts[Kind]);
    Members := FClassTotals[Kind];
    if (Counts[Kind] < 0) or (Counts[Kind] > Members) then Damaged;
    At := 0;
    Last := 0;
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
      Gap := Digits(Place, Gap);
      if (Gap < 0) or (Gap >= Members) then Damaged;
      if FDecoding then Cell := SkipMembers(Kind, At, Gap);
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
      end;
    end;
  end;
  for I := 0 to CodedCount - 1 do
  begin
    FRated[Coded[I]] := False;
    SetClass(Coded[I]);
  end;
end;

procedure TLanCoder.CodeList(List: TLanList; New: PChar; OldCount, NewCount: Integer);
const
  KeyBytes: array[TLanList] of Integer = (4, 5, 5, 2); { what tells one record from another }
var
  Size, Kept, Shorter, I, Column, Last, Pattern: Integer;
  Before: AnsiString;
  Old, From: PChar;
  Changed, Fresh: Boolean;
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
    Kept := Shorter - Integer(Digits(Hash1(cxWhere, Ord(List)), Shorter - Kept));
    if (Kept < 0) or (Kept > Shorter) then Damaged;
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
  for I := 0 to NewCount - 1 do
  begin
    Fresh := (NewCount > OldCount) and (I >= Kept) and (I < Kept + NewCount - OldCount);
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
        if FDecoding then Shorter := 0 else Shorter := Ord(New[Column]) - Ord(From[Column]);
        Inc(From[Column], ByteValue(Hash3(cxColumnValue, Ord(List), Column, Ord(Fresh)), Shorter and 255));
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
  Rounds: Integer;
begin
  CodeHeader(New.Header);
  OldCounts := PLanCounts(@FHeader[CountsAt])^;
  if FDecoding then Counts := OldCounts else Counts := PLanCounts(New.Header + CountsAt)^;
  if Bit(Hash1(cxCounts, 0), not CompareMem(@Counts, @OldCounts, SizeOf(Counts))) then
    for List := Low(List) to High(List) do
      Counts[List] := OldCounts[List] + Signed(Hash1(cxCount, Ord(List)), Integer(Counts[List]) - OldCounts[List]);
  PLanCounts(@FHeader[CountsAt])^ := Counts;
  Rounds := New.Growths - FGrowths;
  if not FHasWorld then
  begin
    FGrowths := Signed(Hash1(cxGrowth, 0), Rounds);
    if (FGrowths < 0) or (FGrowths > MaxGrowths) then Damaged;
    CodeFirstMap(New);
  end
  else
  begin
    Rounds := Digits(Hash1(cxGrowth, 1), Rounds);
    if (Rounds < 0) or (Rounds > MaxGrowths) then Damaged;
    for Rounds := 1 to Rounds do GrowPalms;
    CodeCells(New.Grids);
    CodeRuns(Hash1(cxCoarse, 1), @FMap[CoarseAt], New.Coarse, LanCoarseBytes);
    CodeRuns(Hash1(cxRegion, 2), @FMap[RegionAt], New.Regions, LanRegionBytes);
  end;
  for List := Low(List) to High(List) do CodeList(List, New.Lists[List], OldCounts[List], Counts[List]);
  FHasWorld := True;
  FIsGameWorld := PWord(@FHeader[0])^ = WorldVersion;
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
  Result := Mix(Key, GroundAt(Figure.Parts[fpTileX] + Step.Parts[fpTileX], Figure.Parts[fpTileY] + Step.Parts[fpTileY]));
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
  else if not FSyncStepFull then
  begin
    if FSyncStepCount <= High(FSyncSteps) then
    begin
      FSyncSteps[FSyncStepCount] := Word(Index);
      Inc(FSyncStepCount);
    end
    else
      FSyncStepFull := True;
  end;
  FSteps[Index].Tag := Word(Key) or 1;
  FSteps[Index].Step := Step;
end;

procedure TLanCoder.LearnStep(const Figure: TLanFigure; const Doubt: TLanDoubt; const Step: TLanStep);
begin
  if Doubt.Sure < Known then StoreStep(Doubt.Habit, Step);
  StoreStep(Doubt.Key, Step);
  if PLongInt(@Step.Parts)^ <> 0 then StoreStep(GroundKey(Doubt.Key, Figure, Step), Step);
end;

{ Exact game-rule prediction for counter-driven actors, falling back to learned step table. }
procedure TLanCoder.PredictFigures;
var
  I, NextState, NX, NY: Integer;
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
        Figure^.Parts[fpState], CurSprite) and (Figure^.Parts[fpSprite] = CurSprite) then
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
        if (Figure^.Kind = 4) and (NextState = 7) then
        begin
          Target^.Parts[fpPixelX] := -11;
          Target^.Parts[fpPixelY] := -13;
        end
        else if (Figure^.Kind = 52) and (NextState = 6) then
        begin
          Target^.Parts[fpPixelX] := 8;
          Target^.Parts[fpPixelY] := 3;
        end;
        if (Figure^.Kind = 2) and (NextState mod 28 = 0) then
        begin
          NX := Target^.Parts[fpTileX] - 1;
          NY := Target^.Parts[fpTileY] + 1;
          if (NX > 0) and (NX < LanSide - 1) and (NY > 0) and (NY < LanSide - 1) and
            (GroundAt(NX, NY) = Water) and (SlopeAt(NX, NY) = WaterSlope) then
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

    Key := StateKey(Figure^);
    Doubt^.Key := Key;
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

procedure TLanCoder.CodeOld(New: PLanFigures);
var
  I, J, Wrong, Delta, Expected, Ground: Integer;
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
          (Now^.Parts[fpTail] = 0) and (Word(Now^.Parts[fpTileX]) < LanSide) and (Word(Now^.Parts[fpTileY]) < LanSide)) then
        begin
          After^.SkipOcclusion := 0;
          if Bit(Hash1(cxWrong, 250 + Kind), Now^.Value = Value) then After^.Value := Value
          else After^.Value := Value + Signed(Hash2(cxPart, Kind, -1), Now^.Value - Value);
          After^.Parts[fpTileX] := ByteValue(Hash2(cxPart, Kind, 100), Byte(Now^.Parts[fpTileX]));
          After^.Parts[fpTileY] := ByteValue(Hash2(cxPart, Kind, 101), Byte(Now^.Parts[fpTileY]));
          After^.Parts[fpSelector] := 0;
          if Bit(Hash1(cxWrong, 280 + Kind), Now^.Parts[fpState] = 0) then After^.Parts[fpState] := 0
          else After^.Parts[fpState] := Signed(Hash2(cxPart, Kind, 102), Now^.Parts[fpState]);
          RuleActorSprite(Kind, After^.Parts[fpTileX], After^.Parts[fpTileY], After^.Parts[fpState], After^.Parts[fpSprite]);
          if not Bit(Hash2(cxWrong, Kind, 99), Now^.Parts[fpSprite] = After^.Parts[fpSprite]) then
            After^.Parts[fpSprite] := Signed(Hash2(cxPart, Kind, 103), Now^.Parts[fpSprite]);
          After^.Parts[fpPixelX] := 0;
          After^.Parts[fpPixelY] := 0;
          After^.Parts[fpSecond] := 0;
          After^.Parts[fpTail] := 0;
          FDoubts[I].Sure := RuleStay or Missed;
          Continue;
        end;
      end
      else if BitState(FHitModels[Kind, (FDoubts[I].Sure * 2 + Ord((After^.Value = 0) or (After^.Parts[fpState] = 0))) and 15],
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
begin
  for I := 0 to PlaceCount - 1 do
    if Bit(Hash2(cxPlace, Kind, I), Place = FPlaces[Kind, I]) then
    begin
      Result := FPlaces[Kind, I];
      for J := I downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
      FPlaces[Kind, 0] := Result;
      Exit;
    end;
  I := FPlaces[Kind, 0];
  Result := Word(I + Signed(Hash2(cxNewPart, Kind, 0), SmallInt(Place - I)));
  Result := Result or (Word((I shr 16) + Signed(Hash2(cxNewPart, Kind, 1), SmallInt((Place shr 16) - (I shr 16)))) shl 16);
  for J := PlaceCount - 1 downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
  FPlaces[Kind, 0] := Result;
end;

procedure TLanCoder.CodeNew(New: PLanFigures; Count: Integer);
var
  I, J, K, Slot, Free, RK, RJ: Integer;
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
    Free := Digits(Hash1(cxNewSlot, Figure.Kind), Free);
    if (Free < 0) or (Free > LastLanSlot) then Damaged;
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
        (Figure.Parts[fpTail] = 0) and (Word(Figure.Parts[fpTileX]) < LanSide) and (Word(Figure.Parts[fpTileY]) < LanSide)) then
    begin
      Figure.SkipOcclusion := 0;
      if Bit(Hash2(cxNewSame, Figure.Kind, -1), Figure.Value = Last^.Value) then Figure.Value := Last^.Value
      else Figure.Value := Last^.Value + Signed(Hash2(cxNewPart, Figure.Kind, -1), Figure.Value - Last^.Value);
      Last^.Value := Figure.Value;
      Figure.Parts[fpTileX] := ByteValue(Hash2(cxNewPart, Figure.Kind, 100), Byte(Figure.Parts[fpTileX]));
      Figure.Parts[fpTileY] := ByteValue(Hash2(cxNewPart, Figure.Kind, 101), Byte(Figure.Parts[fpTileY]));
      Figure.Parts[fpSelector] := 0;
      if Bit(Hash2(cxNewSame, Figure.Kind, Ord(fpState)), Figure.Parts[fpState] = Last^.Parts[fpState]) then
        Figure.Parts[fpState] := Last^.Parts[fpState]
      else
        Figure.Parts[fpState] := Last^.Parts[fpState] + Signed(Hash2(cxNewPart, Figure.Kind, Ord(fpState)),
          SmallInt(Figure.Parts[fpState] - Last^.Parts[fpState]));
      Last^.Parts[fpState] := Figure.Parts[fpState];
      if (Figure.Parts[fpState] >= 0) and
        RuleActorSprite(Figure.Kind, Figure.Parts[fpTileX], Figure.Parts[fpTileY], Figure.Parts[fpState], RuleSprite) and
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
          RuleActorSprite(Figure.Kind, Figure.Parts[fpTileX], Figure.Parts[fpTileY], Figure.Parts[fpState], RuleSprite) then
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
    Add(Figure);
  end;
  for J := J to FNext^.Count - 1 do Add(FNext^.Items[J]);
end;

procedure TLanCoder.LearnSteps;
var
  I, Sure: Integer;
  Figure: ^TLanFigure;
  Last: PLanStep;
begin
  Figure := @FNext^.Items;
  for I := 0 to FNext^.Count - 1 do
  begin
    Sure := FDoubts[I].Sure;
    if (Sure < Gone) and (Sure <> RuleGone) then
    begin
      Last := @FLastSteps[Figure^.Slot];
      TakeStep(FFigures^.Items[I], Figure^, Last^);
      if (Sure <> RuleStay) and (Sure <> (RuleStay or Missed)) and
        ((Sure < Known) or (Sure >= Missed)) then
        LearnStep(FFigures^.Items[I], FDoubts[I], Last^);
    end;
    Inc(Figure);
  end;
end;

procedure TLanCoder.UsePredicted;
var
  Predicted: PLanFigures;
begin
  Predicted := FNext;
  FNext := FFigures;
  FFigures := Predicted;
end;

procedure TLanCoder.CodeFigures(New: PLanFigures; Ticked: Boolean);
var
  I, J, Count: Integer;
  Same, MatchAll: Boolean;
begin
  if FDecoding then New := nil;
  FNext^.Count := FFigures^.Count;
  if Ticked then PredictFigures
  else
  begin
    Move(FFigures^.Items, FNext^.Items, FNext^.Count * SizeOf(TLanFigure));
    for I := 0 to FNext^.Count - 1 do FDoubts[I].Sure := Resting;
  end;
  MatchAll := False;
  if New <> nil then
  begin
    J := 0;
    MatchAll := True;
    for I := 0 to FNext^.Count - 1 do
    begin
      if FDoubts[I].Sure = RuleGone then Continue;
      if (J >= New^.Count) or not SameFigure(New^.Items[J], FNext^.Items[I]) then
      begin
        MatchAll := False;
        Break;
      end;
      Inc(J);
    end;
    if MatchAll and (J <> New^.Count) then MatchAll := False;
  end;
  Same := BitState(FAllHitModels[Ord(Ticked) * 2 + Ord(FAllHit)], MatchAll);
  FAllHit := Same;
  if not Same then CodeOld(New);
  if Ticked then LearnSteps;
  Count := 0;
  for I := 0 to FNext^.Count - 1 do
  begin
    if (FDoubts[I].Sure >= Gone) or (FDoubts[I].Sure = RuleGone) then
    begin
      if FDoubts[I].Sure = RuleGone then FillChar(FLastSteps[FFigures^.Items[I].Slot], SizeOf(TLanStep), 0);
      Continue;
    end;
    if Count < I then FNext^.Items[Count] := FNext^.Items[I];
    Inc(Count);
  end;
  FNext^.Count := Count;
  if not Same then
  begin
    if New <> nil then Count := New^.Count - Count;
    Count := Digits(Hash1(cxNewCount, Ord(Ticked)), Count);
    if (Count < 0) or (FNext^.Count + Count > LastLanSlot) then Damaged;
    if Count > 0 then
    begin
      CodeNew(New, Count);
      Exit;
    end;
  end;
  UsePredicted;
end;

procedure TLanCoder.CountDay(NewDay: Boolean);
begin
  if NewDay then FDayTicks := 0 else FDayTicks := MinInt(FDayTicks + 1, LongestDay);
end;

procedure TLanCoder.Foresee;
var
  I, Count: Integer;
  NewDay: Boolean;
begin
  if FForeseen = 0 then
  begin
    Move(FFigures^, FKnown^, SizeOf(FFigures^.Count) + FFigures^.Count * SizeOf(TLanFigure));
    for I := 0 to FFigures^.Count - 1 do
      FKnownSteps[FFigures^.Items[I].Slot] := FLastSteps[FFigures^.Items[I].Slot];
    FKnownDayTicks := FDayTicks;
  end;
  Inc(FForeseen);
  FNext^.Count := FFigures^.Count;
  PredictFigures;
  LearnSteps;
  Count := 0;
  for I := 0 to FNext^.Count - 1 do
  begin
    if FDoubts[I].Sure = RuleGone then Continue;
    if Count < I then FNext^.Items[Count] := FNext^.Items[I];
    Inc(Count);
  end;
  FNext^.Count := Count;
  UsePredicted;
  NewDay := FDayModels[FDayTicks] > 32768;
  Inc(FForeseenDays, Ord(NewDay));
  CountDay(NewDay);
end;

procedure TLanCoder.ForgetForeseen;
var
  I: Integer;
begin
  if FForeseen = 0 then Exit;
  FForeseen := 0;
  FForeseenDays := 0;
  Move(FKnown^, FFigures^, SizeOf(FKnown^.Count) + FKnown^.Count * SizeOf(TLanFigure));
  for I := 0 to FKnown^.Count - 1 do
    FLastSteps[FKnown^.Items[I].Slot] := FKnownSteps[FKnown^.Items[I].Slot];
  FDayTicks := FKnownDayTicks;
  for I := FReplacedCount - 1 downto 0 do FSteps[FReplaced[I].Index] := FReplaced[I].Before;
  FReplacedCount := 0;
end;

function TLanCoder.CodeTick(New: PLanFigures; var Tick: TLanTick): Boolean;
var
  I: Integer;
begin
  Result := Flag(lfTick, New <> nil);
  if not Result then Exit;
  CodeFigures(New, True);
  Tick.NewDay := BitState(FDayModels[FDayTicks], Tick.NewDay);
  CountDay(Tick.NewDay);
  if Tick.NewDay then AdvanceHeaderDay;
  if FDecoding then Tick.SoundCount := 0;
  I := 0;
  while Flag(lfSound, I < Tick.SoundCount) do
  begin
    if I = MaxTickSounds then Damaged;
    with Tick.Sounds[I] do
    begin
      Effect := Number(lnEffect, Effect);
      TileX := Number(lnTileX, TileX);
      TileY := Number(lnTileY, TileY);
    end;
    Inc(I);
    if FDecoding then Tick.SoundCount := I;
  end;
end;

procedure TLanCoder.CodeReport(var Report: TLanReport; const New: TLanWorld; Moved: PLanFigures);
begin
  if Flag(lfTurn, Report.Turn <> FTurn) then FTurn := Number(lnTurn, Report.Turn);
  if FDecoding then
  begin
    Report.Turn := FTurn;
    Report.Answered := 0;
    Report.Ping := 0;
    Report.TickTime := FTickTime;
  end;
  if Flag(lfAnswered, Report.Answered <> 0) then Report.Answered := Number(lnAnswered, Report.Answered);
  if Flag(lfPing, Report.Ping <> 0) then Report.Ping := Number(lnPing, Report.Ping);
  if Flag(lfTickTime, Report.TickTime <> FTickTime) then
  begin
    FTickTime := Number(lnTickTime, Report.TickTime);
    Report.TickTime := FTickTime;
  end;
  Report.HasWorld := Flag(lfWorld, Report.HasWorld);
  if Report.HasWorld then CodeWorld(New);
  Report.Moved := Flag(lfMoved, Report.Moved);
  if Report.Moved then CodeFigures(Moved, False);
  Report.OnTime := Flag(lfOnTime, Report.OnTime);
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
  D0, D1, D2: Integer;
  K: Byte;
begin
  HasSSE2 := DetectSSE2;
  for D0 := -1 to 1 do
    for D1 := -1 to 1 do
      for D2 := -1 to 1 do
        SlopeLut[D0, D1, D2] := MaxSlopeKind + 1;
  for K := 0 to MaxSlopeKind do
    if (SlopeCornerDeltas[K, 0] >= -1) and (SlopeCornerDeltas[K, 0] <= 1) and
       (SlopeCornerDeltas[K, 1] >= -1) and (SlopeCornerDeltas[K, 1] <= 1) and
       (SlopeCornerDeltas[K, 2] >= -1) and (SlopeCornerDeltas[K, 2] <= 1) then
      SlopeLut[SlopeCornerDeltas[K, 0], SlopeCornerDeltas[K, 1], SlopeCornerDeltas[K, 2]] := K;
end;

initialization
  InitTables;
end.
