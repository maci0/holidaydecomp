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
  { Where the parts of a world lie: in the game's own tables or in a coder. }
  TLanWorld = record
    Header, Coarse, Regions: PChar;
    Grids: TLanGrids;
    Lists: array[TLanList] of PChar;
    Growths: Integer; { rounds of palm growth so far }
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

  TLanCoder = class
  private
    FModels: array of LongWord; { chance of a one in the upper 22 bits, times seen in the lower 10 }
    FGuesses: array[0..4095] of TLanGuess;
    FSteps: array of TLanStoredStep;
    FLastSteps: TLanSteps;
    FNewValues: array[0..LastLanKind] of TLanStep;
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
    FData: AnsiString;
    FAt: Integer;
    FLow, FHigh, FCode: LongWord;
    FDecoding: Boolean;
    FHasWorld: Boolean;
    FHeader: array[0..LanHeaderBytes - 1] of Char;
    FMap: array[0..LanMapBytes - 1] of Char;
    FLists: array[TLanList] of AnsiString;
    FGrowths: Integer;
    FClass: array[0..LanCells - 1] of TLanCellClass;
    FClassCounts: array[0..LanSide - 1, TLanCellClass] of Integer; { by columns of cells }
    FClassTotals: array[TLanCellClass] of Integer;
    FRated: array[0..LanCells - 1] of Boolean; { cells whose rating this message changed }
    FCells: TLanCells;
    function NextByte: Byte;
    function Bit(Context: LongWord; Value: Boolean): Boolean;
    function ByteValue(Context: LongWord; Value: Byte): Byte;
    function Digits(Context, Value: LongWord): LongWord;
    function Signed(Context: LongWord; Value: Integer): Integer;
    function Guess(Kind: Integer; Context: LongWord; Value: Byte): Byte;
    procedure CodeHeader(New: PChar);
    procedure CodeFirstMap(const New: TLanWorld);
    procedure SetClass(Cell: Integer);
    procedure SetClasses;
    function CountMembers(Kind: TLanCellClass; var Cell: Integer; Target: Integer): Integer;
    function SkipMembers(Kind: TLanCellClass; var Cell: Integer; Count: Integer): Integer;
    procedure GrowPalms;
    procedure CodeCells(const New: TLanGrids);
    procedure CodeRuns(Context: LongWord; Old, New: PChar; Size: Integer);
    procedure CodeList(List: TLanList; New: PChar; OldCount, NewCount: Integer);
    procedure CodeWorld(const New: TLanWorld);
    function Flag(Kind: TLanFlag; Value: Boolean): Boolean;
    function Number(Kind: TLanNumber; Value: Integer): Integer;
    procedure CodeFigures(New: PLanFigures; Ticked: Boolean);
    function GroundAt(X, Y: Integer): Integer;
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
  ModelBits = 18;
  StepBits = 16;
  ConfidenceLimit = 250;
  CodeBytes = SizeOf(LongWord);
  InitialModelState = LongWord($80000000);
  MaxRangeWord = LongWord($FFFFFFFF);
  ModelSeenMask = $3FF;
  ModelProbMask = LongWord($FFFFFC00);
  MaxModelProb = $3FFFFF;
  MinProbChance = 16;
  MaxProbChance = 65520;
  HeaderPrevByteContextBase = $10000;
  Multiplier: LongWord = $2F0B4C47;
  Spreader: LongWord = $9E3779B1;
  KeyFactor = Integer($9E3779B1);
  CountsAt = LanHeaderBytes - SizeOf(TLanCounts);
  CoarseAt = LanGridBytes;
  RegionAt = CoarseAt + LanCoarseBytes;
  CompanyBytes = 32; { an amount for each company, followed by those of the next month }
  Water = 2;
  WaterSlope = 16;
  Empty = 255;
  Palm = 12;
  PalmFrames = 10; { a palm's variant is ten times that of the tile below, plus its age }
  PalmGrounds = [0, 1, 4];
  Decoration = 36;
  Bridges = 55; { ground kinds from here on }
  MaxGrowths = 10000;
  LongestDay = 1000; { ticks }
  { Their place on the tile and picture follow the step count, their pace does not depend on their state. }
  Movers = [7..12, 17..22, 32..36, 46, 47];
  { Their picture and place on the tile come from their state. }
  Placed = [17..22, 32..36, 46];
  PlaneShadows = [10..12];
  { How sure a figure's next step is. Habitual and KnownGround reserve contiguous levels 0..4. }
  Unknown = 0;
  Habitual = 1;
  Known = 2;
  KnownGround = 3;
  Resting = 4;
  Missed = 8;
  Gone = 16;

type
  TContext = (cxFlag, cxNumber, cxHeadMore, cxHeadGap, cxHeadValue, cxCounts, cxCount, cxOcean, cxHeight, cxCell,
    cxCoarse, cxRegion, cxMap, cxChanged, cxGap, cxMask, cxCellValue, cxList, cxWhere, cxRecord, cxColumn, cxColumnValue,
    cxGuess, cxAllHit, cxHit, cxGone, cxSkip, cxWrong, cxPart, cxNewCount, cxNewSlot, cxNewKind, cxNewSkip, cxNewSame,
    cxNewPart, cxGrowth, cxPlace, cxDay);
  PLanCounts = ^TLanCounts;
  PLanStep = ^TLanStep;

var
  Rates: array[0..1023] of LongWord;
  { Always False between calls. }
  Marks: array[0..LanCells - 1] of Boolean;
  MarkedColumns: array[0..LanSide - 1] of Boolean;

function Mix(Hash: LongWord; Value: Integer): LongWord;
begin
  Hash := LongWord(Hash + LongWord(Value) + 1) * Multiplier;
  Result := Hash xor (Hash shr 15);
end;

function Context(Kind: TContext; const Parts: array of Integer): LongWord;
var
  I: Integer;
begin
  Result := Mix(0, Ord(Kind));
  for I := 0 to High(Parts) do Result := Mix(Result, Parts[I]);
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

function SameBytes(A, B: PChar; Size: Integer): Integer;
type
  PBlock = ^TBlock;
  TBlock = array[0..7] of LongInt;
var
  First, Second: PBlock;
begin
  Result := 0;
  while Result <= Size - SizeOf(TBlock) do
  begin
    First := PBlock(A + Result);
    Second := PBlock(B + Result);
    if (First^[0] xor Second^[0]) or (First^[1] xor Second^[1]) or (First^[2] xor Second^[2]) or
      (First^[3] xor Second^[3]) or (First^[4] xor Second^[4]) or (First^[5] xor Second^[5]) or
      (First^[6] xor Second^[6]) or (First^[7] xor Second^[7]) <> 0 then Break;
    Inc(Result, SizeOf(TBlock));
  end;
  while (Result < Size) and (A[Result] = B[Result]) do Inc(Result);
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

constructor TLanCoder.Create;
var
  I: Integer;
begin
  inherited Create;
  SetLength(FModels, 1 shl ModelBits);
  for I := 0 to High(FModels) do FModels[I] := InitialModelState;
  SetLength(FSteps, 1 shl StepBits);
  FFigures := AllocMem(SizeOf(TLanFigures));
  FKnown := AllocMem(SizeOf(TLanFigures));
  FNext := AllocMem(SizeOf(TLanFigures));
end;

destructor TLanCoder.Destroy;
begin
  FreeMem(FFigures);
  FreeMem(FKnown);
  FreeMem(FNext);
  inherited Destroy;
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
begin
  SetLength(Result, SizeOf(FHeader) + SizeOf(FMap));
  Move(FHeader, Result[1], SizeOf(FHeader));
  Move(FMap, Result[1 + SizeOf(FHeader)], SizeOf(FMap));
  for List := Low(List) to High(List) do Result := Result + FLists[List];
end;

procedure TLanCoder.StartEncoding;
begin
  FDecoding := False;
  FData := '';
  FAt := 0;
  FLow := 0;
  FHigh := MaxRangeWord;
end;

procedure TLanCoder.StartDecoding(const Body: AnsiString);
var
  I: Integer;
begin
  ForgetForeseen;
  StartEncoding;
  FDecoding := True;
  FData := Body;
  FCode := 0;
  for I := 1 to CodeBytes do FCode := (FCode shl 8) or NextByte;
end;

{ The encoder drops final zeros, so the decoder reads zeros past the end. }
function TLanCoder.NextByte: Byte;
begin
  Inc(FAt);
  if FAt <= Length(FData) then Result := Ord(FData[FAt]) else Result := 0;
end;

{ Where the model of a context is. }
function ModelOf(Context: LongWord): LongWord;
begin
  Result := LongWord((Context xor (Context shr 13)) * Spreader) shr (32 - ModelBits);
end;

{ An arithmetic coder over 32 bits. Each context learns fast at first and slower with every bit it sees. }
function TLanCoder.Bit(Context: LongWord; Value: Boolean): Boolean;
var
  Model: ^LongWord;
  Middle, Chance, Seen: LongWord;
begin
  Model := @FModels[ModelOf(Context)];
  Chance := Model^ shr 16;
  if Chance < MinProbChance then Chance := MinProbChance
  else if Chance > MaxProbChance then Chance := MaxProbChance;
  Middle := FLow + ((FHigh - FLow) shr 16) * Chance;
  if FDecoding then Result := FCode <= Middle else Result := Value;
  Seen := Model^ and ModelSeenMask;
  if Result then
  begin
    FHigh := Middle;
    Inc(Model^, ((MaxModelProb - (Model^ shr 10)) shr 3) * Rates[Seen]);
  end
  else
  begin
    FLow := Middle + 1;
    Dec(Model^, (Model^ shr 13) * Rates[Seen]);
  end;
  if Seen < ConfidenceLimit then Inc(Seen);
  Model^ := (Model^ and ModelProbMask) or Seen;
  while (FLow xor FHigh) shr 24 = 0 do
  begin
    if FDecoding then FCode := (FCode shl 8) or NextByte
    else
    begin
      Inc(FAt);
      if FAt > Length(FData) then SetLength(FData, FAt * 2);
      FData[FAt] := Char(FLow shr 24);
    end;
    FLow := FLow shl 8;
    FHigh := (FHigh shl 8) or 255;
  end;
end;

function TLanCoder.ByteValue(Context: LongWord; Value: Byte): Byte;
var
  Bits: LongWord;
  I: Integer;
begin
  Context := Mix(Context, 7) shl 8;
  Bits := 1;
  for I := 7 downto 0 do Bits := Bits * 2 + LongWord(Ord(Bit(Context + Bits, Odd(Value shr I))));
  Result := Byte(Bits);
end;

{ The length of the number, then its digits. }
function TLanCoder.Digits(Context, Value: LongWord): LongWord;
var
  Count, I: Integer;
  Digit, Shifted: LongWord;
  More: Boolean;
begin
  Context := Mix(Context, 11) shl 12;
  if Value = MaxRangeWord then Shifted := 0 else Shifted := Value + 1;
  Count := 0;
  while Count < 32 do
  begin
    if Value = MaxRangeWord then More := True
    else More := (Count < 31) and (Shifted shr (Count + 1) <> 0);
    if not Bit(Context + LongWord(Count), More) then Break;
    Inc(Count);
  end;
  if Count = 32 then
  begin
    Result := MaxRangeWord;
    Exit;
  end;
  Result := 1;
  for I := Count - 1 downto 0 do
  begin
    if Result < 64 then Digit := Result else Digit := 64 + I;
    Result := Result * 2 + LongWord(Ord(Bit(Context + LongWord((Count + 1) shl 7) + Digit, Odd(Shifted shr I))));
  end;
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

{ A value that mostly follows from its context takes one bit while it does. }
function TLanCoder.Guess(Kind: Integer; Context: LongWord; Value: Byte): Byte;
var
  Entry: ^TLanGuess;
begin
  Entry := @FGuesses[LongWord(Context * Spreader) shr 20];
  if Bit(LANCODE.Context(cxGuess, [Kind, Entry^.Hits]), Value = Entry^.Value) then
  begin
    if Entry^.Hits < 3 then Inc(Entry^.Hits);
  end
  else
  begin
    Entry^.Value := ByteValue(LANCODE.Context(cxGuess, [Kind, -1]), Value);
    Entry^.Hits := 1;
  end;
  Result := Entry^.Value;
end;

function TLanCoder.Flag(Kind: TLanFlag; Value: Boolean): Boolean;
begin
  Result := Bit(Context(cxFlag, [Ord(Kind)]), Value);
end;

function TLanCoder.Number(Kind: TLanNumber; Value: Integer): Integer;
begin
  Result := Signed(Context(cxNumber, [Ord(Kind)]), Value);
end;

{ The changed bytes, as differences, each after the number of unchanged ones before it. }
procedure TLanCoder.CodeHeader(New: PChar);
var
  At, Next, Last, Place, Delta: Integer;
  Value: PLongInt;
begin
  At := 0;
  Last := 0;
  repeat
    Next := At;
    if not FDecoding then Inc(Next, SameBytes(@FHeader[At], New + At, CountsAt - At));
    if not Bit(Context(cxHeadMore, [Last]), Next < CountsAt) then Break;
    Next := At + Integer(Digits(Context(cxHeadGap, [Last]), Next - At));
    if (Next < At) or (Next >= CountsAt) then Damaged;
    if FHasWorld then Place := Next
    else if Next = 0 then Place := -1
    else Place := HeaderPrevByteContextBase + Ord(FHeader[Next - 1]);
    if not FHasWorld or (Next > CountsAt - SizeOf(LongInt)) then
    begin
      if FDecoding then At := 0 else At := Ord(New[Next]);
      Inc(FHeader[Next], ByteValue(Context(cxHeadValue, [Place]), (At - Ord(FHeader[Next])) and 255));
      At := Next + 1;
    end
    else
    begin
      Value := PLongInt(@FHeader[Next]);
      if (Value^ = 0) and (Next >= CompanyBytes) then Value^ := PLongInt(@FHeader[Next - CompanyBytes])^;
      Delta := 0;
      if not FDecoding then Delta := PLongInt(New + Next)^ - Value^;
      Inc(Value^, Signed(Context(cxHeadValue, [Place]), Delta));
      At := Next + SizeOf(LongInt);
    end;
    if FHasWorld then Last := At;
  until False;
end;

{ What MAP.ApplyInitialCoarseMapEffects makes of an untouched island. }
procedure DeriveCoarse(Map, Coarse: PChar);
var
  X, Y, Cell, Percent, CenterX, CenterY, I, J, Distance, Value: Integer;
begin
  FillChar(Coarse^, LanCoarseBytes, 127);
  for X := 0 to LanSide - 1 do
    for Y := 0 to LanSide - 1 do
    begin
      Cell := X * LanSide + Y;
      Percent := 100;
      case Ord(Map[Ord(lgGround) * LanCells + Cell]) of
        0: if Map[Cell] <= #1 then Percent := 101;
        Water: if Ord(Map[Ord(lgSlope) * LanCells + Cell]) <> WaterSlope then Percent := 108;
        Bridges..255: Percent := 112;
      end;
      if Percent = 100 then Continue;
      CenterX := X div 2;
      CenterY := Y div 2;
      for I := MaxInt32(0, CenterX - 3) to MinInt(LanCoarseSide - 1, CenterX + 3) do
        for J := MaxInt32(0, CenterY - 3) to MinInt(LanCoarseSide - 1, CenterY + 3) do
        begin
          Distance := Abs(I - CenterX) + Abs(J - CenterY);
          if Distance > 3 then Continue;
          Value := Ord(Coarse[I * LanCoarseSide + J]);
          Value := (Value * ((Percent - 100) * (4 - Distance) div 4 + 100) + 50) div 100;
          Coarse[I * LanCoarseSide + J] := Char(MaxInt32(2, MinInt(255, Value)));
        end;
    end;
end;

procedure TLanCoder.CodeFirstMap(const New: TLanWorld);
type
  TWords = array[0..LanCoarseSide * LanSide - 1] of Word;
var
  Grid: TLanGrids;
  Kind: TLanGrid;
  Regions: ^TWords;
  X, Y, Cell, West, North, Lowest: Integer;
  HeightHere, HeightWest, HeightNorth, HeightNorthWest, HeightSouthWest: Integer;
  SlopeHere, GroundHere, StructureHere, WestValue, NorthValue: Integer;
  Same, Shore: Boolean;
  Place: LongWord;

  function At(Kind: TLanGrid; Neighbor: Integer): Integer;
  begin
    if Neighbor < 0 then Result := 0 else Result := Ord(Grid[Kind][Neighbor]);
  end;

  function OpenSea: Boolean;
  var
    Kind: TLanGrid;
  begin
    Result := (X > 0) and (Y > 0) and (Y < LanSide - 1) and (At(lgGround, West) = Water) and
      (At(lgSlope, West) = WaterSlope);
    for Kind := Low(Kind) to High(Kind) do
      Result := Result and (Grid[Kind][North] = Grid[Kind][West]) and (Grid[Kind][West] = Grid[Kind][West + 1]);
  end;

begin
  Grid := GridsIn(FMap);
  if not FDecoding then
  begin
    for Kind := Low(Kind) to High(Kind) do Move(New.Grids[Kind]^, Grid[Kind]^, LanCells);
    Move(New.Regions^, FMap[RegionAt], LanRegionBytes);
  end;
  for X := 0 to LanSide - 1 do
    for Y := 0 to LanSide - 1 do
    begin
      Cell := X * LanSide + Y;
      if X > 0 then West := Cell - LanSide else West := -1;
      if Y > 0 then North := Cell - 1 else North := -1;
      if OpenSea then
      begin
        Same := not FDecoding;
        if Same then for Kind := Low(Kind) to High(Kind) do Same := Same and (Grid[Kind][Cell] = Grid[Kind][West]);
        if Bit(Context(cxOcean, []), Same) then
        begin
          for Kind := Low(Kind) to High(Kind) do Grid[Kind][Cell] := Grid[Kind][West];
          Continue;
        end;
      end;
      HeightWest := At(lgHeight, West);
      HeightNorth := At(lgHeight, North);
      HeightNorthWest := 0;
      HeightSouthWest := 0;
      if (X > 0) and (Y > 0) then HeightNorthWest := At(lgHeight, West - 1);
      if (X > 0) and (Y < LanSide - 1) then HeightSouthWest := At(lgHeight, West + 1);
      HeightHere := Byte(HeightWest + ByteValue(Context(cxHeight, [HeightWest - HeightNorthWest,
        HeightWest - HeightSouthWest, HeightWest - HeightNorth]), (At(lgHeight, Cell) - HeightWest) and 255));
      Grid[lgHeight][Cell] := Char(HeightHere);
      SlopeHere := Guess(1, Context(cxCell, [1, HeightHere - HeightWest, HeightHere - HeightNorth,
        HeightHere - HeightNorthWest]), At(lgSlope, Cell));
      Grid[lgSlope][Cell] := Char(SlopeHere);
      Lowest := MinInt(MinInt(HeightHere, HeightWest), MinInt(MinInt(HeightNorth, HeightNorthWest), 3));
      WestValue := 0;
      NorthValue := 0;
      if Lowest = 0 then
      begin
        WestValue := MinInt(At(lgGround, West), 5);
        NorthValue := MinInt(At(lgGround, North), 5);
      end;
      GroundHere := Guess(2, Context(cxCell, [2, Lowest, Ord(MaxInt32(MaxInt32(HeightHere, HeightWest),
        MaxInt32(HeightNorth, HeightNorthWest)) >= 3), WestValue, NorthValue]), At(lgGround, Cell));
      Grid[lgGround][Cell] := Char(GroundHere);
      StructureHere := ByteValue(Context(cxCell, [3, MinInt(GroundHere, 5), Ord(SlopeHere = WaterSlope), Lowest]),
        At(lgStructure, Cell));
      Grid[lgStructure][Cell] := Char(StructureHere);
      case StructureHere of
        Empty: Place := Context(cxCell, [4, GroundHere, Lowest]);
        Palm: Place := Context(cxCell, [5]);
      else
        Place := Context(cxCell, [6, StructureHere, At(lgVariant, North)]);
      end;
      Grid[lgVariant][Cell] := Char(ByteValue(Place, At(lgVariant, Cell)));
      Grid[lgOwner][Cell] := Char(Guess(3, Context(cxCell, [7, At(lgOwner, West), At(lgOwner, North),
        Ord(StructureHere = Empty)]), At(lgOwner, Cell)));
      NorthValue := 0;
      if StructureHere <> Empty then NorthValue := At(lgRating, North);
      Grid[lgRating][Cell] := Char(Guess(4, Context(cxCell, [8, At(lgRating, West), NorthValue,
        Ord(StructureHere = Empty)]), At(lgRating, Cell)));
    end;
  DeriveCoarse(FMap, @FMap[CoarseAt]);
  CodeRuns(Context(cxCoarse, [0]), @FMap[CoarseAt], New.Coarse, LanCoarseBytes);
  Regions := @FMap[RegionAt];
  for X := 0 to LanCoarseSide - 1 do
    for Y := 0 to LanSide - 1 do
    begin
      Cell := X * LanSide + Y;
      WestValue := 0;
      NorthValue := 0;
      if X > 0 then WestValue := Regions^[Cell - LanSide];
      if Y > 0 then NorthValue := Regions^[Cell - 1];
      Shore := (X < LanCoarseSide - 1) and (Grid[lgHeight][(2 * X + 1) * LanSide + Y] > #0);
      Place := Context(cxRegion, [0, Ord(Grid[lgHeight][2 * X * LanSide + Y] > #0), Ord(Shore),
        Ord(WestValue = NorthValue), Ord(WestValue = 0), Ord(NorthValue = 0)]);
      if Bit(Place, Regions^[Cell] = NorthValue) then Regions^[Cell] := NorthValue
      else if Bit(Mix(Place, 1), Regions^[Cell] = WestValue) then Regions^[Cell] := WestValue
      else Regions^[Cell] := Digits(Context(cxRegion, [1]), Regions^[Cell]);
    end;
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
  X, Cell: Integer;
begin
  FillChar(FClass, SizeOf(FClass), Ord(ccWater));
  FillChar(FClassCounts, SizeOf(FClassCounts), 0);
  FillChar(FClassTotals, SizeOf(FClassTotals), 0);
  FClassTotals[ccWater] := LanCells;
  for X := 0 to LanSide - 1 do FClassCounts[X, ccWater] := LanSide;
  for Cell := 0 to LanCells - 1 do SetClass(Cell);
end;

{ How many cells of the class lie from Cell on and before Target. Cell becomes Target. }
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

{ The cell of the class with Count others between it and Cell, which then follows it. }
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

  { The new value while encoding. }
  function Target(Grid: TLanGrid): Byte;
  begin
    if FDecoding then Result := 0 else Result := Ord(New[Grid][Cell]);
  end;

  { A building's parts are rated alike. }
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
  if not Bit(Context(cxMap, []), Listed > 0) then Exit;
  for I := 0 to Listed - 1 do Inc(Counts[FClass[FCells[I]]]);
  CodedCount := 0;
  for Kind := Low(Kind) to High(Kind) do
  begin
    Counts[Kind] := Digits(Context(cxChanged, [Ord(Kind)]), Counts[Kind]);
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
      Place := Context(cxGap, [0]);
      if Kind = ccStructure then Place := Context(cxGap, [1 + Last]);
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
          Bit(Context(cxMask, [-1]), Target(lgRating) = Ord(Grids[lgRating][Neighbor])) then
        begin
          Grids[lgRating][Cell] := Grids[lgRating][Neighbor];
          FRated[Cell] := True;
          Continue;
        end;
        Spread := Ord(Grids[lgStructure][Cell]);
        if Grid = lgStructure then Spread := 0;
        Changed := Bit(Context(cxMask, [Ord(Grid), Mask, OldStructure, Spread]), Target(Grid) <> Ord(Grids[Grid][Cell]));
        Mask := Mask * 2 + Ord(Changed);
        if not Changed then Continue;
        case Grid of
          lgStructure, lgGround: Place := Context(cxCellValue, [Ord(Grid), OldStructure]);
          lgVariant: Place := Context(cxCellValue, [Ord(Grid), Spread, Ord(Grids[Grid][Cell])]);
        else
          Place := Context(cxCellValue, [Ord(Grid), Spread]);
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
  if not Bit(Context(cxList, [Ord(List)]), not FDecoding and
    ((OldCount <> NewCount) or (SameBytes(Old, New, NewCount * Size) < NewCount * Size))) then
  begin
    if OldCount <> NewCount then Damaged;
    Exit;
  end;
  Kept := NewCount;
  if NewCount <> OldCount then
  begin { one block of records came or went }
    Shorter := MinInt(OldCount, NewCount);
    Kept := 0;
    if not FDecoding then
      while (Kept < Shorter) and CompareMem(Old + Kept * Size, New + Kept * Size, KeyBytes[List]) do Inc(Kept);
    Kept := Shorter - Integer(Digits(Context(cxWhere, [Ord(List)]), Shorter - Kept));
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
    Changed := Bit(Context(cxRecord, [Ord(List), Last, Ord(Fresh)]), not FDecoding and not CompareMem(From, New, Size));
    Last := (Last * 2 + Ord(Changed)) and 3;
    if Changed then
    begin
      Pattern := 1;
      for Column := 0 to Size - 1 do
      begin
        Changed := Bit(Context(cxColumn, [Ord(List), Column, Pattern and 15, Ord(Fresh)]),
          not FDecoding and (From[Column] <> New[Column]));
        Pattern := Pattern * 2 + Ord(Changed);
        if not Changed then Continue;
        if FDecoding then Shorter := 0 else Shorter := Ord(New[Column]) - Ord(From[Column]);
        Inc(From[Column], ByteValue(Context(cxColumnValue, [Ord(List), Column, Ord(Fresh)]), Shorter and 255));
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
  if Bit(Context(cxCounts, []), not CompareMem(@Counts, @OldCounts, SizeOf(Counts))) then
    for List := Low(List) to High(List) do
      Counts[List] := OldCounts[List] + Signed(Context(cxCount, [Ord(List)]), Integer(Counts[List]) - OldCounts[List]);
  PLanCounts(@FHeader[CountsAt])^ := Counts;
  Rounds := New.Growths - FGrowths;
  if not FHasWorld then
  begin
    FGrowths := Signed(Context(cxGrowth, [0]), Rounds);
    CodeFirstMap(New);
    SetClasses;
  end
  else
  begin
    Rounds := Digits(Context(cxGrowth, [1]), Rounds);
    if (Rounds < 0) or (Rounds > MaxGrowths) then Damaged;
    for Rounds := 1 to Rounds do GrowPalms;
    CodeCells(New.Grids);
    CodeRuns(Context(cxCoarse, [1]), @FMap[CoarseAt], New.Coarse, LanCoarseBytes);
    CodeRuns(Context(cxRegion, [2]), @FMap[RegionAt], New.Regions, LanRegionBytes);
  end;
  for List := Low(List) to High(List) do CodeList(List, New.Lists[List], OldCounts[List], Counts[List]);
  FHasWorld := True;
end;

function TLanCoder.Differs(const New: TLanWorld): Boolean;
var
  Grid: TLanGrid;
  List: TLanList;
  Grids: TLanGrids;
begin
  Result := not FHasWorld or (SameBytes(FHeader, New.Header, LanHeaderBytes) < LanHeaderBytes);
  Grids := GridsIn(FMap);
  for Grid := Low(Grid) to High(Grid) do
    Result := Result or (SameBytes(Grids[Grid], New.Grids[Grid], LanCells) < LanCells);
  Result := Result or (SameBytes(@FMap[CoarseAt], New.Coarse, LanCoarseBytes) < LanCoarseBytes) or
    (SameBytes(@FMap[RegionAt], New.Regions, LanRegionBytes) < LanRegionBytes);
  for List := Low(List) to High(List) do
    Result := Result or (SameBytes(PChar(FLists[List]), New.Lists[List], Length(FLists[List])) < Length(FLists[List]));
end;

{ Into becomes From after the step. }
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
  else Result := Ord(FMap[Ord(lgGround) * LanCells + X * LanSide + Y]);
end;

{ The ground where the step leads. }
function TLanCoder.GroundKey(Key: LongWord; const Figure: TLanFigure; const Step: TLanStep): LongWord;
begin
  Result := Mix(Key, GroundAt(Figure.Parts[fpTileX] + Step.Parts[fpTileX], Figure.Parts[fpTileY] + Step.Parts[fpTileY]));
end;

{ What drives this figure's next step. }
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

{ For a state not seen before: what followed the same picture and the same last step. }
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

{ A turn at a tile's edge also depends on the ground behind it. }
procedure TLanCoder.PredictFigures;
var
  I: Integer;
  Figure: ^TLanFigure;
  Step: PLanStep;
  Doubt: ^TLanDoubt;
  Key: LongWord;
begin
  for I := 0 to FFigures^.Count - 1 do
  begin
    Key := StateKey(FFigures^.Items[I]);
    FDoubts[I].Key := Key;
    { The memory brings many of these at once. }
    if FSteps[Key shr (32 - StepBits)].Tag = Word(Key) or 1 then FDoubts[I].Sure := Known
    else FDoubts[I].Sure := Unknown;
  end;
  Figure := @FFigures^.Items;
  Doubt := @FDoubts;
  for I := 0 to FFigures^.Count - 1 do
  begin
    Key := Doubt^.Key;
    if Doubt^.Sure = Known then
    begin
      Step := @FSteps[Key shr (32 - StepBits)].Step;
      if PLongInt(@Step^.Parts)^ <> 0 then Key := GroundKey(Key, Figure^, Step^);
    end
    else
    begin
      Step := @FLastSteps[Figure^.Slot];
      Key := HabitKey(Figure^, Step^);
      Doubt^.Habit := Key;
    end;
    if (Key <> Doubt^.Key) and (FSteps[Key shr (32 - StepBits)].Tag = Word(Key) or 1) then
    begin
      Inc(Doubt^.Sure);
      Step := @FSteps[Key shr (32 - StepBits)].Step;
    end;
    AddStep(Figure^, Step^, FNext^.Items[I]);
    Inc(Figure);
    Inc(Doubt);
  end;
end;

{ Turns the predictions for the figures there before into what became of them. }
procedure TLanCoder.CodeOld(New: PLanFigures);
var
  I, J, Wrong, Delta, Expected, Ground: Integer;
  Before, After, Now: ^TLanFigure;
  Part: TLanFigurePart;
  Miss: Boolean;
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
      if not Bit(Context(cxHit, [(Kind * 8 + FDoubts[I].Sure) * 2 + Ord((After^.Value = 0) or (After^.Parts[fpState] = 0))]),
        (Now <> nil) and SameFigure(Now^, After^)) then
      begin
        if Bit(Context(cxGone, [Kind]), (New <> nil) and (Now = nil)) then
        begin
          FillChar(FLastSteps[Slot], SizeOf(TLanStep), 0);
          FDoubts[I].Sure := Gone;
          Continue;
        end;
        if New = nil then Now := After;
        Miss := Bit(Context(cxSkip, [Kind]), Now^.SkipOcclusion <> SkipOcclusion);
        After^.SkipOcclusion := SkipOcclusion xor Byte(Ord(Miss));
        Wrong := 0;
        Expected := After^.Value - Value;
        Delta := Now^.Value - Value;
        if Bit(Context(cxWrong, [Kind, -1, 0, FDoubts[I].Sure]), Delta <> Expected) then
        begin
          After^.Value := Value + Signed(Context(cxPart, [Kind, -1]), Delta);
          Inc(Wrong);
        end;
        for Part := Low(Part) to High(Part) do
        begin
          Expected := SmallInt(After^.Parts[Part] - Parts[Part]);
          Delta := SmallInt(Now^.Parts[Part] - Parts[Part]);
          if not Bit(Context(cxWrong, [Kind, Ord(Part), MinInt(Wrong, 3), FDoubts[I].Sure]), Delta <> Expected) then Continue;
          Ground := 0;
          if Part in [fpSelector, fpState] then Ground := GroundAt(After^.Parts[fpTileX], After^.Parts[fpTileY]);
          After^.Parts[Part] := Parts[Part] + Signed(Context(cxPart, [Kind, Ord(Part), Ground]), Delta);
          Inc(Wrong);
        end;
        FDoubts[I].Sure := FDoubts[I].Sure or Missed;
      end;
  end;
end;

{ Buildings send their guests out at the same place again. }
function TLanCoder.CodePlace(Kind, Place: Integer): Integer;
var
  I, J: Integer;
begin
  for I := 0 to PlaceCount - 1 do
    if Bit(Context(cxPlace, [Kind, I]), Place = FPlaces[Kind, I]) then
    begin
      Result := FPlaces[Kind, I];
      for J := I downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
      FPlaces[Kind, 0] := Result;
      Exit;
    end;
  I := FPlaces[Kind, 0];
  Result := Word(I + Signed(Context(cxNewPart, [Kind, 0]), SmallInt(Place - I)));
  Result := Result or (Word((I shr 16) + Signed(Context(cxNewPart, [Kind, 1]), SmallInt((Place shr 16) - (I shr 16)))) shl 16);
  for J := PlaceCount - 1 downto 1 do FPlaces[Kind, J] := FPlaces[Kind, J - 1];
  FPlaces[Kind, 0] := Result;
end;

{ The new figures, between those kept in FNext. They take the lowest free slots. FFigures gets both. }
procedure TLanCoder.CodeNew(New: PLanFigures; Count: Integer);
var
  I, J, K, Slot, Free: Integer;
  Figure: TLanFigure;
  Last: PLanStep;
  Part: TLanFigurePart;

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
    Figure.Kind := ByteValue(Context(cxNewKind, []), Figure.Kind);
    if Figure.Kind > LastLanKind then Damaged;
    Free := Digits(Context(cxNewSlot, [Figure.Kind]), Free);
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
    Figure.SkipOcclusion := Ord(Bit(Context(cxNewSkip, [Figure.Kind]), Figure.SkipOcclusion <> 0));
    if Bit(Context(cxNewSame, [Figure.Kind, -1]), Figure.Value = Last^.Value) then Figure.Value := Last^.Value
    else Figure.Value := Last^.Value + Signed(Context(cxNewPart, [Figure.Kind, -1]), Figure.Value - Last^.Value);
    Last^.Value := Figure.Value;
    PLongInt(@Figure.Parts)^ := CodePlace(Figure.Kind, PLongInt(@Figure.Parts)^);
    for Part := fpSelector to High(Part) do
    begin
      if Bit(Context(cxNewSame, [Figure.Kind, Ord(Part)]), Figure.Parts[Part] = Last^.Parts[Part]) then
        Figure.Parts[Part] := Last^.Parts[Part]
      else
        Figure.Parts[Part] := Last^.Parts[Part] + Signed(Context(cxNewPart, [Figure.Kind, Ord(Part)]),
          SmallInt(Figure.Parts[Part] - Last^.Parts[Part]));
      Last^.Parts[Part] := Figure.Parts[Part];
    end;
    FillChar(FLastSteps[Figure.Slot], SizeOf(TLanStep), 0);
    Add(Figure);
  end;
  for J := J to FNext^.Count - 1 do Add(FNext^.Items[J]);
end;

{ The figures that stay take their steps, and the coder remembers those it did not know. }
procedure TLanCoder.LearnSteps;
var
  I: Integer;
  Figure: ^TLanFigure;
  Last: PLanStep;
begin
  Figure := @FNext^.Items;
  for I := 0 to FNext^.Count - 1 do
  begin
    if FDoubts[I].Sure < Gone then
    begin
      Last := @FLastSteps[Figure^.Slot];
      TakeStep(FFigures^.Items[I], Figure^, Last^);
      if (FDoubts[I].Sure < Known) or (FDoubts[I].Sure >= Missed) then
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
  I, Count: Integer;
  Same: Boolean;
begin
  if FDecoding then New := nil;
  FNext^.Count := FFigures^.Count;
  if Ticked then PredictFigures
  else
  begin
    Move(FFigures^.Items, FNext^.Items, FNext^.Count * SizeOf(TLanFigure));
    for I := 0 to FNext^.Count - 1 do FDoubts[I].Sure := Resting;
  end;
  Same := Bit(Context(cxAllHit, [Ord(Ticked) * 2 + Ord(FAllHit)]), (New <> nil) and SameLanFigures(New^, FNext^));
  FAllHit := Same;
  if not Same then CodeOld(New);
  if Ticked then LearnSteps;
  if not Same then
  begin
    Count := 0;
    for I := 0 to FNext^.Count - 1 do
    begin
      if FDoubts[I].Sure >= Gone then Continue;
      if Count < I then FNext^.Items[Count] := FNext^.Items[I];
      Inc(Count);
    end;
    FNext^.Count := Count;
    if New <> nil then Count := New^.Count - Count;
    Count := Digits(Context(cxNewCount, [Ord(Ticked)]), Count);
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
  NewDay: Boolean;
begin
  if FForeseen = 0 then
  begin
    Move(FFigures^, FKnown^, SizeOf(FFigures^.Count) + FFigures^.Count * SizeOf(TLanFigure));
    FKnownSteps := FLastSteps;
    FKnownDayTicks := FDayTicks;
  end;
  Inc(FForeseen);
  FNext^.Count := FFigures^.Count;
  PredictFigures;
  LearnSteps;
  UsePredicted;
  NewDay := FModels[ModelOf(Context(cxDay, [FDayTicks]))] > InitialModelState;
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
  FLastSteps := FKnownSteps;
  FDayTicks := FKnownDayTicks;
  for I := FReplacedCount - 1 downto 0 do FSteps[FReplaced[I].Index] := FReplaced[I].Before;
  FReplacedCount := 0;
end;

{ Days pass at regular ticks, so the number of ticks since the last one tells most of them. }
function TLanCoder.CodeTick(New: PLanFigures; var Tick: TLanTick): Boolean;
var
  I: Integer;
begin
  Result := Flag(lfTick, New <> nil);
  if not Result then Exit;
  CodeFigures(New, True);
  Tick.NewDay := Bit(Context(cxDay, [FDayTicks]), Tick.NewDay);
  CountDay(Tick.NewDay);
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

{ The shortest number in the final range, without its last zeros. }
function TLanCoder.FinishEncoding: AnsiString;
var
  Bytes, I: Integer;
  Mask, Value: LongWord;
begin
  Result := Copy(FData, 1, FAt);
  Value := 0;
  for Bytes := 0 to CodeBytes do
  begin
    if Bytes = 0 then Mask := MaxRangeWord
    else if Bytes = CodeBytes then Mask := 0
    else Mask := MaxRangeWord shr (8 * Bytes);
    if FLow = 0 then Value := 0
    else if FLow > MaxRangeWord - Mask then Continue
    else Value := (FLow + Mask) and not Mask;
    if Value > FHigh then Continue;
    for I := 1 to Bytes do Result := Result + Char(Value shr (32 - 8 * I));
    Break;
  end;
  I := Length(Result);
  while (I > 0) and (Result[I] = #0) do Dec(I);
  SetLength(Result, I);
end;

procedure TLanCoder.FinishDecoding;
begin
  if FAt < Length(FData) then Damaged;
end;

procedure SetRates;
const
  RangeCoderScale = 16384;
var
  I: Integer;
begin
  for I := 0 to High(Rates) do Rates[I] := RangeCoderScale div (2 * I + 3);
end;

initialization
  SetRates;
end.
