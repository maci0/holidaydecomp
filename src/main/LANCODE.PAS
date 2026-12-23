unit LANCODE;
{ Codes the worlds and figures a LAN host sends. Both sides keep the last world, the last figures and the same statistics,
  so a message holds only what those do not predict. One routine codes and decodes each part: a decoder ignores the value
  it is given and returns the one that was sent. Both sides must code the same messages in the same order. }

{$R-}{$Q-}

interface

uses SysUtils;

const
  LanSide = 251;
  LanCells = LanSide * LanSide;
  LanCoarseSide = 126;
  LanCoarseBytes = LanCoarseSide * LanCoarseSide;
  LanRegionBytes = LanCoarseSide * LanSide * SizeOf(Word);
  LanHeaderBytes = 16340; { ends with the lengths of the four lists }
  LastLanSlot = 1600;
  LastLanKind = 80;
  MaxLanSteps = 64;
  { Yes-or-no parts of a state message. }
  LanHasTurn = 0;
  LanHasWorld = 1;
  LanHasFigures = 2;
  LanFiguresTicked = 3;

type
  TLanGrid = (lgHeight, lgGround, lgStructure, lgSlope, lgVariant, lgOwner, lgRating);
  TLanList = (llPlacements, llFirst, llSecond, llRegions);
  TLanCounts = array[TLanList] of Word;

  TLanFigurePart = (fpTileX, fpTileY, fpSelector, fpState, fpSprite, fpPixelX, fpPixelY, fpSecond, fpTail);
  TLanFigure = packed record
    Slot: Word;
    Kind, SkipOcclusion: Byte;
    Value: LongInt;
    Parts: array[TLanFigurePart] of SmallInt;
  end;
  TLanFigures = array of TLanFigure; { by rising slot }

const
  LanMapBytes = LanCells * (Ord(High(TLanGrid)) + 1) + LanCoarseBytes + LanRegionBytes;
  LanRecordBytes: array[TLanList] of Integer = (8, 15, 15, 9);

type
  ELanData = class(Exception);

  TLanStep = packed record
    Value: LongInt;
    Parts: array[TLanFigurePart] of SmallInt;
  end;

  TLanGuess = packed record
    Value, Hits: Byte;
  end;

  TLanCoder = class
  private
    FModels: array of LongWord; { chance of a one in the upper 22 bits, times seen in the lower 10 }
    FGuesses: array[0..4095] of TLanGuess;
    FSteps: array of packed record Tag: Word; Step: TLanStep; end;
    FLastSteps: array[0..LastLanSlot] of TLanStep;
    FNewValues: array[0..LastLanKind] of TLanStep;
    FFigures: TLanFigures;
    FAllHit: Boolean;
    FData: AnsiString;
    FAt: Integer;
    FLow, FHigh, FCode: LongWord;
    FDecoding: Boolean;
    FOrder, FPlace: array[0..LanCells - 1] of Word; { cells sorted by class, and where each is within its class }
    FClass: array[0..LanCells - 1] of Byte;
    FMarks: array[0..LanCells - 1] of Boolean;
    function NextByte: Byte;
    function Bit(Context: LongWord; Value: Boolean): Boolean;
    function ByteValue(Context: LongWord; Value: Byte): Byte;
    function Number(Context, Value: LongWord): LongWord;
    function Signed(Context: LongWord; Value: Integer): Integer;
    function Guess(Kind: Integer; Context: LongWord; Value: Byte): Byte;
    procedure CodeHeader(Old, New: PChar; First: Boolean);
    procedure CodeFirstMap(New: PChar);
    procedure CodeCells(Old, New: PChar);
    procedure CodeRuns(Context: LongWord; Old, New: PChar; Size: Integer);
    procedure CodeList(List: TLanList; Old, New: PChar; OldCount, NewCount: Integer);
    function PredictStep(const Figure: TLanFigure; Ground: PChar; out Step: TLanStep): Integer;
    procedure LearnStep(const Figure: TLanFigure; const Step: TLanStep; Ground: PChar);
  public
    { What the last world changed. }
    ChangedCells: array of Integer;
    ChangedCellCount: Integer;
    MapChanged, ListsChanged: Boolean;
    constructor Create;
    procedure StartEncoding;
    procedure StartDecoding(const Body: AnsiString);
    function Flag(Kind: Integer; Value: Boolean): Boolean;
    function Serial(Value: Integer): Integer;
    { World is the header, the grids, the coarse and region maps and the four lists. Baseline is the last one, or empty. }
    procedure CodeWorld(var World: AnsiString; const Baseline: AnsiString);
    { Ticked figures are predicted; without a tick they are expected to stay. World gives the ground. }
    procedure CodeFigures(var Figures: TLanFigures; const World: AnsiString; Ticked: Boolean);
    function FinishEncoding: AnsiString;
    procedure FinishDecoding;
  end;

function SameLanFigures(const A, B: TLanFigures): Boolean;

implementation

const
  ModelBits = 18;
  StepBits = 16;
  ConfidenceLimit = 250;
  CodeBytes = SizeOf(LongWord);
  Multiplier: LongWord = $2F0B4C47;
  Spreader: LongWord = $9E3779B1;
  CountsAt = LanHeaderBytes - SizeOf(TLanCounts);
  MapAt = LanHeaderBytes;
  CoarseAt = MapAt + LanCells * (Ord(High(TLanGrid)) + 1);
  RegionAt = CoarseAt + LanCoarseBytes;
  ListsAt = MapAt + LanMapBytes;
  Water = 2;
  WaterSlope = 16;
  Empty = 255;
  Palm = 12;
  Decoration = 36;
  Bridges = 55; { ground kinds from here on }
  { Their place on the tile and picture follow the step count, their pace does not depend on their state. }
  Movers = [7..12, 17..22, 32..36, 46, 47];
  PlaneShadows = [10..12];
  { How sure a figure's next step is. }
  Unknown = 0;
  Habit = 1;
  Known = 2;
  KnownGround = 3;
  Resting = 4;

type
  TContext = (cxFlag, cxSerial, cxHeadMore, cxHeadGap, cxHeadValue, cxCounts, cxCount, cxOcean, cxHeight, cxCell,
    cxCoarse, cxRegion, cxMap, cxChanged, cxGap, cxMask, cxCellValue, cxList, cxWhere, cxRecord, cxColumn, cxColumnValue,
    cxGuess, cxAllHit, cxHit, cxGone, cxSkip, cxWrong, cxPart, cxNewCount, cxNewSlot, cxNewKind, cxNewSkip, cxNewSame,
    cxNewPart);
  TCellClass = (ccDecoration, ccPalm, ccStructure, ccSand, ccLand, ccWater);
  PLanCounts = ^TLanCounts;

var
  Rates: array[0..1023] of LongWord;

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

function SameLanFigures(const A, B: TLanFigures): Boolean;
begin
  Result := (Length(A) = Length(B)) and
    ((Length(A) = 0) or CompareMem(@A[0], @B[0], Length(A) * SizeOf(TLanFigure)));
end;

constructor TLanCoder.Create;
var
  I: Integer;
begin
  inherited Create;
  SetLength(FModels, 1 shl ModelBits);
  for I := 0 to High(FModels) do FModels[I] := $80000000;
  SetLength(FSteps, 1 shl StepBits);
  SetLength(ChangedCells, LanCells);
end;

procedure TLanCoder.StartEncoding;
begin
  FDecoding := False;
  FData := '';
  FAt := 0;
  FLow := 0;
  FHigh := $FFFFFFFF;
end;

procedure TLanCoder.StartDecoding(const Body: AnsiString);
var
  I: Integer;
begin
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

{ An arithmetic coder over 32 bits. Each context learns fast at first and slower with every bit it sees. }
function TLanCoder.Bit(Context: LongWord; Value: Boolean): Boolean;
var
  Model: ^LongWord;
  Middle, Chance, Seen: LongWord;
begin
  Context := LongWord((Context xor (Context shr 13)) * Spreader) shr (32 - ModelBits);
  Model := @FModels[Context];
  Chance := Model^ shr 16;
  if Chance < 16 then Chance := 16
  else if Chance > 65520 then Chance := 65520;
  Middle := FLow + ((FHigh - FLow) shr 16) * Chance;
  if FDecoding then Result := FCode <= Middle else Result := Value;
  Seen := Model^ and 1023;
  if Result then
  begin
    FHigh := Middle;
    Inc(Model^, ((4194303 - (Model^ shr 10)) shr 3) * Rates[Seen]);
  end
  else
  begin
    FLow := Middle + 1;
    Dec(Model^, (Model^ shr 13) * Rates[Seen]);
  end;
  if Seen < ConfidenceLimit then Inc(Seen);
  Model^ := (Model^ and $FFFFFC00) or Seen;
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
function TLanCoder.Number(Context, Value: LongWord): LongWord;
var
  Digits, I: Integer;
  Digit: LongWord;
begin
  Context := Mix(Context, 11) shl 12;
  Inc(Value);
  Digits := 0;
  while Bit(Context + LongWord(Digits), (Digits < 31) and (Value shr (Digits + 1) <> 0)) do
  begin
    Inc(Digits);
    if Digits > 31 then Damaged;
  end;
  Result := 1;
  for I := Digits - 1 downto 0 do
  begin
    if Result < 64 then Digit := Result else Digit := 64 + I;
    Result := Result * 2 + LongWord(Ord(Bit(Context + LongWord((Digits + 1) shl 7) + Digit, Odd(Value shr I))));
  end;
  Dec(Result);
end;

function TLanCoder.Signed(Context: LongWord; Value: Integer): Integer;
var
  Folded: LongWord;
begin
  if Value < 0 then Folded := LongWord(not Value) * 2 + 1 else Folded := LongWord(Value) * 2;
  Folded := Number(Context, Folded);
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

function TLanCoder.Flag(Kind: Integer; Value: Boolean): Boolean;
begin
  Result := Bit(Context(cxFlag, [Kind]), Value);
end;

function TLanCoder.Serial(Value: Integer): Integer;
begin
  Result := Number(Context(cxSerial, []), Value);
end;

{ The changed bytes, as differences, each after the number of unchanged ones before it. }
procedure TLanCoder.CodeHeader(Old, New: PChar; First: Boolean);
var
  At, Next, Last, Place: Integer;
begin
  At := 0;
  Last := 0;
  repeat
    Next := At;
    if not FDecoding then while (Next < CountsAt) and (Old[Next] = New[Next]) do Inc(Next);
    if not Bit(Context(cxHeadMore, [Last]), Next < CountsAt) then Break;
    Next := At + Integer(Number(Context(cxHeadGap, [Last]), Next - At));
    if (Next < At) or (Next >= CountsAt) then Damaged;
    if not First then Place := Next
    else if Next = 0 then Place := -1
    else Place := $10000 + Ord(New[Next - 1]);
    New[Next] := Char(Ord(Old[Next]) +
      ByteValue(Context(cxHeadValue, [Place]), (Ord(New[Next]) - Ord(Old[Next])) and 255));
    At := Next + 1;
    if not First then Last := At;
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

procedure TLanCoder.CodeFirstMap(New: PChar);
type
  TWords = array[0..LanCoarseSide * LanSide - 1] of Word;
var
  Grid: array[TLanGrid] of PChar;
  Kind: TLanGrid;
  Derived: array[0..LanCoarseBytes - 1] of Char;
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
  for Kind := Low(Kind) to High(Kind) do Grid[Kind] := New + Ord(Kind) * LanCells;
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
  DeriveCoarse(New, Derived);
  if FDecoding then Move(Derived, New[CoarseAt - MapAt], LanCoarseBytes);
  CodeRuns(Context(cxCoarse, [0]), Derived, New + CoarseAt - MapAt, LanCoarseBytes);
  Regions := Pointer(New + RegionAt - MapAt);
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
      else Regions^[Cell] := Number(Context(cxRegion, [1]), Regions^[Cell]);
    end;
end;

{ Changed bytes of a block that seldom changes. }
procedure TLanCoder.CodeRuns(Context: LongWord; Old, New: PChar; Size: Integer);
var
  At, Next, Last: Integer;
begin
  if not Bit(Context, not FDecoding and not CompareMem(Old, New, Size)) then Exit;
  MapChanged := True;
  At := 0;
  Last := 0;
  repeat
    Next := At;
    if not FDecoding then while (Next < Size) and (Old[Next] = New[Next]) do Inc(Next);
    if not Bit(Mix(Context, 1), Next < Size) then Break;
    Next := At + Integer(Number(Mix(Context, 2 + Last), Next - At));
    if (Next < At) or (Next >= Size) then Damaged;
    New[Next] := Char(ByteValue(Mix(Context, 5 + Ord(Old[Next])), Ord(New[Next])));
    Last := 1 + Ord(Next = At);
    At := Next + 1;
  until False;
end;

{ The changed cells, by class: palms grow, decorations come and go and buildings wear at their own rates. }
procedure TLanCoder.CodeCells(Old, New: PChar);
const
  Order: array[0..6] of TLanGrid = (lgStructure, lgGround, lgHeight, lgSlope, lgVariant, lgOwner, lgRating);
var
  Starts: array[0..Ord(High(TCellClass)) + 1] of Integer;
  Counts: array[TCellClass] of Integer;
  Cells: array of Integer;
  Kind: TCellClass;
  Grid: TLanGrid;
  Cell, I, J, Count, Listed, At, Gap, Spread, Last, Mask, OldStructure, NewStructure, Start, Neighbor: Integer;
  Place: LongWord;
  Changed: Boolean;
  Structures, Grounds: PChar;
  Before, After: PChar;

  function Value(Map: PChar; Grid: TLanGrid; Cell: Integer): Integer;
  begin
    Result := Ord(Map[Ord(Grid) * LanCells + Cell]);
  end;

  { A building's parts are rated alike. }
  function RatedNeighbor(Offset: Integer): Boolean;
  begin
    Neighbor := Cell - Offset;
    Result := (Neighbor >= 0) and (TCellClass(FClass[Neighbor]) = ccStructure) and
      (Value(Old, lgStructure, Neighbor) = OldStructure) and
      (Value(Old, lgRating, Neighbor) <> Value(New, lgRating, Neighbor));
  end;

begin
  FillChar(Counts, SizeOf(Counts), 0);
  Structures := Old + Ord(lgStructure) * LanCells;
  Grounds := Old + Ord(lgGround) * LanCells;
  for Cell := 0 to LanCells - 1 do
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
    FClass[Cell] := Ord(Kind);
    FPlace[Cell] := Counts[Kind];
    Inc(Counts[Kind]);
  end;
  Starts[0] := 0;
  for I := 0 to Ord(High(TCellClass)) do Starts[I + 1] := Starts[I] + Counts[TCellClass(I)];
  for Cell := 0 to LanCells - 1 do FOrder[Starts[FClass[Cell]] + FPlace[Cell]] := Cell;
  Listed := 0;
  if not FDecoding then
  begin
    SetLength(Cells, LanCells);
    { Mark the cells grid by grid: most grids are equal over long stretches. }
    FillChar(FMarks, SizeOf(FMarks), 0);
    for Grid := Low(Grid) to High(Grid) do
    begin
      Before := Old + Ord(Grid) * LanCells;
      After := New + Ord(Grid) * LanCells;
      if CompareMem(Before, After, LanCells) then Continue;
      Cell := 0;
      while Cell < LanCells do
        if (Cell <= LanCells - SizeOf(Integer)) and (PInteger(Before + Cell)^ = PInteger(After + Cell)^) then
          Inc(Cell, SizeOf(Integer))
        else
        begin
          if Before[Cell] <> After[Cell] then FMarks[Cell] := True;
          Inc(Cell);
        end;
    end;
    for Cell := 0 to LanCells - 1 do
      if FMarks[Cell] then
      begin
        Cells[Listed] := Cell;
        Inc(Listed);
      end;
  end;
  for Kind := Low(Kind) to High(Kind) do
  begin
    Count := 0;
    for I := 0 to Listed - 1 do if TCellClass(FClass[Cells[I]]) = Kind then Inc(Count);
    Count := Number(Context(cxChanged, [Ord(Kind)]), Count);
    if (Count < 0) or (Count > Counts[Kind]) then Damaged;
    Start := Starts[Ord(Kind)];
    At := 0;
    Last := 0;
    J := 0;
    for I := Count downto 1 do
    begin
      Gap := 0;
      if not FDecoding then
      begin
        while TCellClass(FClass[Cells[J]]) <> Kind do Inc(J);
        Gap := FPlace[Cells[J]] - At;
        Inc(J);
      end;
      Spread := (Counts[Kind] - At) div I;
      Place := Context(cxGap, [0]);
      if Kind = ccStructure then Place := Context(cxGap, [1 + Last]);
      while Spread > 0 do
      begin
        Place := Mix(Place, 0);
        Spread := Spread shr 1;
      end;
      Gap := Number(Place, Gap);
      if (Gap < 0) or (Gap >= Counts[Kind] - At) then Damaged;
      Last := 1 + Ord(Gap = 0);
      Inc(At, Gap);
      Cell := FOrder[Start + At];
      Inc(At);
      ChangedCells[ChangedCellCount] := Cell;
      Inc(ChangedCellCount);
      OldStructure := Value(Old, lgStructure, Cell);
      NewStructure := 0;
      Mask := 1;
      for Gap := Low(Order) to High(Order) do
      begin
        Grid := Order[Gap];
        if (Kind = ccStructure) and (Grid = lgRating) and (RatedNeighbor(LanSide) or RatedNeighbor(1)) and
          Bit(Context(cxMask, [-1]), Value(New, lgRating, Cell) = Value(New, lgRating, Neighbor)) then
        begin
          New[Ord(lgRating) * LanCells + Cell] := New[Ord(lgRating) * LanCells + Neighbor];
          Continue;
        end;
        Changed := Bit(Context(cxMask, [Ord(Grid), Mask, OldStructure, NewStructure]),
          Value(Old, Grid, Cell) <> Value(New, Grid, Cell));
        Mask := Mask * 2 + Ord(Changed);
        if Changed then
        begin
          case Grid of
            lgStructure, lgGround: Place := Context(cxCellValue, [Ord(Grid), OldStructure]);
            lgVariant: Place := Context(cxCellValue, [Ord(Grid), NewStructure, Value(Old, Grid, Cell)]);
          else
            Place := Context(cxCellValue, [Ord(Grid), NewStructure]);
          end;
          New[Ord(Grid) * LanCells + Cell] := Char(ByteValue(Place, Value(New, Grid, Cell)));
        end;
        if Grid = lgStructure then NewStructure := Value(New, lgStructure, Cell);
      end;
    end;
  end;
end;

procedure TLanCoder.CodeList(List: TLanList; Old, New: PChar; OldCount, NewCount: Integer);
const
  KeyBytes: array[TLanList] of Integer = (4, 5, 5, 2); { what tells one record from another }
var
  Size, Kept, Shorter, I, Column, Last, Pattern: Integer;
  Before: AnsiString;
  From, Target: PChar;
  Changed, Fresh: Boolean;
begin
  Size := LanRecordBytes[List];
  if not Bit(Context(cxList, [Ord(List)]), not FDecoding and
    ((OldCount <> NewCount) or not CompareMem(Old, New, NewCount * Size))) then
  begin
    if OldCount <> NewCount then Damaged;
    if FDecoding then Move(Old^, New^, NewCount * Size);
    Exit;
  end;
  ListsChanged := True;
  Kept := NewCount;
  if NewCount <> OldCount then
  begin { one block of records came or went }
    Shorter := MinInt(OldCount, NewCount);
    Kept := 0;
    if not FDecoding then
      while (Kept < Shorter) and CompareMem(Old + Kept * Size, New + Kept * Size, KeyBytes[List]) do Inc(Kept);
    Kept := Shorter - Integer(Number(Context(cxWhere, [Ord(List)]), Shorter - Kept));
    if (Kept < 0) or (Kept > Shorter) then Damaged;
  end;
  Before := StringOfChar(#0, NewCount * Size);
  if Before = '' then Exit;
  Move(Old^, Before[1], Kept * Size);
  if NewCount > OldCount then
    Move(Old[Kept * Size], Before[1 + (Kept + NewCount - OldCount) * Size], (OldCount - Kept) * Size)
  else if NewCount < OldCount then
    Move(Old[(Kept + OldCount - NewCount) * Size], Before[1 + Kept * Size], (NewCount - Kept) * Size);
  From := PChar(Before);
  Target := New;
  if FDecoding then Move(From^, Target^, NewCount * Size);
  Last := 0;
  for I := 0 to NewCount - 1 do
  begin
    Fresh := (NewCount > OldCount) and (I >= Kept) and (I < Kept + NewCount - OldCount);
    Changed := Bit(Context(cxRecord, [Ord(List), Last, Ord(Fresh)]), not CompareMem(From, Target, Size));
    Last := (Last * 2 + Ord(Changed)) and 3;
    if Changed then
    begin
      Pattern := 1;
      for Column := 0 to Size - 1 do
      begin
        Changed := Bit(Context(cxColumn, [Ord(List), Column, Pattern and 15, Ord(Fresh)]), From[Column] <> Target[Column]);
        Pattern := Pattern * 2 + Ord(Changed);
        if Changed then
          Target[Column] := Char(Ord(From[Column]) + ByteValue(Context(cxColumnValue, [Ord(List), Column, Ord(Fresh)]),
            (Ord(Target[Column]) - Ord(From[Column])) and 255));
      end;
    end;
    Inc(From, Size);
    Inc(Target, Size);
  end;
end;

procedure TLanCoder.CodeWorld(var World: AnsiString; const Baseline: AnsiString);
var
  Header: array[0..LanHeaderBytes - 1] of Char;
  OldWorld: AnsiString;
  Old, New: PChar;
  First: Boolean;
  Counts, OldCounts: TLanCounts;
  List: TLanList;
  OldAt, NewAt, Size: Integer;
begin
  ChangedCellCount := 0;
  First := Baseline = '';
  MapChanged := First;
  ListsChanged := First;
  if First then OldWorld := StringOfChar(#0, ListsAt) else OldWorld := Baseline;
  Old := PChar(OldWorld);
  if not FDecoding then UniqueString(World);
  if FDecoding then Move(Old^, Header, SizeOf(Header)) else Move(World[1], Header, SizeOf(Header));
  CodeHeader(Old, Header, First);
  OldCounts := PLanCounts(Old + CountsAt)^;
  Counts := PLanCounts(@Header[CountsAt])^;
  if Bit(Context(cxCounts, []), not CompareMem(@Counts, @OldCounts, SizeOf(Counts))) then
    for List := Low(List) to High(List) do
      Counts[List] := OldCounts[List] + Signed(Context(cxCount, [Ord(List)]), Integer(Counts[List]) - OldCounts[List]);
  Size := ListsAt;
  for List := Low(List) to High(List) do Inc(Size, Counts[List] * LanRecordBytes[List]);
  if FDecoding then
  begin
    SetLength(World, Size);
    PLanCounts(@Header[CountsAt])^ := Counts;
    Move(Header, World[1], SizeOf(Header));
    Move(Old[MapAt], World[1 + MapAt], LanMapBytes);
  end;
  New := PChar(World);
  if First then CodeFirstMap(New + MapAt)
  else if Bit(Context(cxMap, []), not FDecoding and not CompareMem(Old + MapAt, New + MapAt, LanMapBytes)) then
  begin
    CodeCells(Old + MapAt, New + MapAt);
    CodeRuns(Context(cxCoarse, [1]), Old + CoarseAt, New + CoarseAt, LanCoarseBytes);
    CodeRuns(Context(cxRegion, [2]), Old + RegionAt, New + RegionAt, LanRegionBytes);
  end;
  OldAt := ListsAt;
  NewAt := ListsAt;
  for List := Low(List) to High(List) do
  begin
    CodeList(List, Old + OldAt, New + NewAt, OldCounts[List], Counts[List]);
    Inc(OldAt, OldCounts[List] * LanRecordBytes[List]);
    Inc(NewAt, Counts[List] * LanRecordBytes[List]);
  end;
end;

function GroundAt(Ground: PChar; X, Y: Integer): Integer;
begin
  if (X < 0) or (Y < 0) or (X >= LanSide) or (Y >= LanSide) then Result := Water
  else Result := Ord(Ground[X * LanSide + Y]);
end;

{ What drives this figure's next step. }
function StateKey(const Figure: TLanFigure): LongWord;
begin
  with Figure do
  begin
    Result := Mix(Mix(Mix(Mix(0, Kind), Parts[fpSelector]), Parts[fpSprite]), Parts[fpState]);
    if Kind in Movers then Result := Mix(Result, Value);
    if Kind in PlaneShadows then Result := Mix(Mix(Result, Parts[fpPixelX]), Parts[fpPixelY]);
  end;
end;

{ For a state not seen before: what followed the same picture and the same last step. }
function HabitKey(const Figure: TLanFigure; const Last: TLanStep): LongWord;
var
  Part: TLanFigurePart;
begin
  with Figure do
  begin
    Result := Mix(Mix(Mix(Mix(0, -1), Kind), Parts[fpSelector]), Parts[fpSprite]);
    if Kind in Movers then Result := Mix(Result, Value);
  end;
  Result := Mix(Result, Last.Value);
  for Part := Low(Part) to High(Part) do Result := Mix(Result, Last.Parts[Part]);
end;

{ Returns how sure the prediction is. A turn at a tile's edge also depends on the ground behind it. }
function TLanCoder.PredictStep(const Figure: TLanFigure; Ground: PChar; out Step: TLanStep): Integer;
var
  Key: LongWord;

  function Find(Key: LongWord): Boolean;
  begin
    Result := FSteps[Key shr (32 - StepBits)].Tag = Word(Key) or 1;
    if Result then Step := FSteps[Key shr (32 - StepBits)].Step;
  end;

begin
  Step := FLastSteps[Figure.Slot];
  Key := StateKey(Figure);
  Result := Unknown;
  if Find(Key) then Result := Known
  else if Find(HabitKey(Figure, Step)) then Result := Habit;
  if (Result = Known) and Find(Mix(Key, GroundAt(Ground, Figure.Parts[fpTileX] + Step.Parts[fpTileX],
    Figure.Parts[fpTileY] + Step.Parts[fpTileY]))) then Result := KnownGround;
end;

procedure TLanCoder.LearnStep(const Figure: TLanFigure; const Step: TLanStep; Ground: PChar);
var
  Key: LongWord;

  procedure Store(Key: LongWord);
  begin
    FSteps[Key shr (32 - StepBits)].Tag := Word(Key) or 1;
    FSteps[Key shr (32 - StepBits)].Step := Step;
  end;

begin
  Key := StateKey(Figure);
  Store(HabitKey(Figure, FLastSteps[Figure.Slot]));
  Store(Key);
  Store(Mix(Key, GroundAt(Ground, Figure.Parts[fpTileX] + Step.Parts[fpTileX],
    Figure.Parts[fpTileY] + Step.Parts[fpTileY])));
end;

procedure AddStep(var Figure: TLanFigure; const Step: TLanStep; Direction: Integer);
var
  Part: TLanFigurePart;
begin
  Inc(Figure.Value, Direction * Step.Value);
  for Part := Low(Part) to High(Part) do Inc(Figure.Parts[Part], Direction * Step.Parts[Part]);
end;

procedure TLanCoder.CodeFigures(var Figures: TLanFigures; const World: AnsiString; Ticked: Boolean);
var
  Ground: PChar;
  Predicted, Kept, Merged: TLanFigures;
  Steps: array of TLanStep;
  Sure: array of Integer;
  Count, Fresh, I, J, Wrong, Slot, Delta, FromSlot, Added: Integer;
  Same, Stays, Miss: Boolean;
  Part: TLanFigurePart;
  Step: TLanStep;
  New: TLanFigure;

  { The figure in this slot now, unless another kind took it. }
  procedure FindStill(const Old: TLanFigure);
  begin
    while (J < Length(Figures)) and (Figures[J].Slot < Old.Slot) do Inc(J);
    Stays := (J < Length(Figures)) and (Figures[J].Slot = Old.Slot) and (Figures[J].Kind = Old.Kind);
    if Stays then New := Figures[J];
  end;

  procedure AddKept;
  begin
    Merged[Added] := Kept[J];
    Inc(J);
    Inc(Added);
  end;

begin
  Ground := @World[1 + MapAt + Ord(lgGround) * LanCells];
  if FDecoding then Figures := nil;
  Count := Length(FFigures);
  SetLength(Predicted, Count);
  SetLength(Steps, Count);
  SetLength(Sure, Count);
  FillChar(Step, SizeOf(Step), 0);
  for I := 0 to Count - 1 do
  begin
    Predicted[I] := FFigures[I];
    if Ticked then Sure[I] := PredictStep(FFigures[I], Ground, Steps[I])
    else
    begin
      Steps[I] := Step;
      Sure[I] := Resting;
    end;
    AddStep(Predicted[I], Steps[I], 1);
  end;
  Same := Bit(Context(cxAllHit, [Ord(Ticked), Ord(FAllHit)]), not FDecoding and SameLanFigures(Figures, Predicted));
  FAllHit := Same;
  if Same then
  begin
    if Ticked then
      for I := 0 to Count - 1 do
      begin
        if Sure[I] < Known then LearnStep(FFigures[I], Steps[I], Ground);
        FLastSteps[FFigures[I].Slot] := Steps[I];
      end;
    FFigures := Predicted;
    Figures := Copy(Predicted);
    Exit;
  end;

  { The figures there before. }
  SetLength(Kept, Count);
  Fresh := 0;
  J := 0;
  Stays := False;
  for I := 0 to Count - 1 do
  begin
    New := FFigures[I];
    if not FDecoding then FindStill(FFigures[I]);
    if Bit(Context(cxHit, [New.Kind, Sure[I], Ord((Predicted[I].Value = 0) or (Predicted[I].Parts[fpState] = 0))]),
      not FDecoding and Stays and CompareMem(@New, @Predicted[I], SizeOf(New))) then New := Predicted[I]
    else
    begin
      if Bit(Context(cxGone, [New.Kind, Ord(Ticked)]), not Stays) then
      begin
        FillChar(FLastSteps[New.Slot], SizeOf(TLanStep), 0);
        Continue;
      end;
      Miss := Bit(Context(cxSkip, [New.Kind]), New.SkipOcclusion <> FFigures[I].SkipOcclusion);
      if FDecoding then New := Predicted[I];
      New.SkipOcclusion := FFigures[I].SkipOcclusion xor Byte(Ord(Miss));
      Wrong := 0;
      Delta := New.Value - FFigures[I].Value;
      if Bit(Context(cxWrong, [New.Kind, -1, 0, Sure[I]]), Delta <> Steps[I].Value) then
      begin
        Delta := Signed(Context(cxPart, [New.Kind, -1]), Delta);
        New.Value := FFigures[I].Value + Delta;
        Inc(Wrong);
      end;
      for Part := Low(Part) to High(Part) do
      begin
        Delta := SmallInt(New.Parts[Part] - FFigures[I].Parts[Part]);
        Miss := Bit(Context(cxWrong, [New.Kind, Ord(Part), MinInt(Wrong, 3), Sure[I]]), Delta <> Steps[I].Parts[Part]);
        if Miss then
        begin
          FromSlot := 0;
          if Part in [fpSelector, fpState] then FromSlot := GroundAt(Ground, New.Parts[fpTileX], New.Parts[fpTileY]);
          Delta := Signed(Context(cxPart, [New.Kind, Ord(Part), FromSlot]), Delta);
          New.Parts[Part] := FFigures[I].Parts[Part] + Delta;
          Inc(Wrong);
        end;
      end;
    end;
    if Ticked then
    begin
      Step.Value := New.Value - FFigures[I].Value;
      for Part := Low(Part) to High(Part) do Step.Parts[Part] := New.Parts[Part] - FFigures[I].Parts[Part];
      if (Sure[I] < Known) or not CompareMem(@Step, @Steps[I], SizeOf(Step)) then LearnStep(FFigures[I], Step, Ground);
      FLastSteps[New.Slot] := Step;
    end;
    Kept[Fresh] := New;
    Inc(Fresh);
  end;
  SetLength(Kept, Fresh);

  { The new ones, between them. }
  Count := Number(Context(cxNewCount, [Ord(Ticked)]), Length(Figures) - Fresh);
  if (Count < 0) or (Count > LastLanSlot) then Damaged;
  SetLength(Merged, Fresh + Count);
  Added := 0;
  I := 0;
  J := 0;
  FromSlot := 0;
  Fresh := 0;
  while Count > 0 do
  begin
    if not FDecoding then
    begin
      while (Fresh < Length(Kept)) and (Figures[I].Slot = Kept[Fresh].Slot) do
      begin
        Inc(I);
        Inc(Fresh);
      end;
      New := Figures[I];
      Inc(I);
    end
    else FillChar(New, SizeOf(New), 0);
    Slot := FromSlot + Integer(Number(Context(cxNewSlot, [Ord(FromSlot = 0)]), New.Slot - FromSlot));
    if (Slot < FromSlot) or (Slot > LastLanSlot) then Damaged;
    New.Slot := Slot;
    New.Kind := ByteValue(Context(cxNewKind, []), New.Kind);
    if New.Kind > LastLanKind then Damaged;
    New.SkipOcclusion := Ord(Bit(Context(cxNewSkip, [New.Kind]), New.SkipOcclusion <> 0));
    if not Bit(Context(cxNewSame, [New.Kind, -1]), New.Value = FNewValues[New.Kind].Value) then
      New.Value := FNewValues[New.Kind].Value + Signed(Context(cxNewPart, [New.Kind, -1]),
        New.Value - FNewValues[New.Kind].Value)
    else New.Value := FNewValues[New.Kind].Value;
    FNewValues[New.Kind].Value := New.Value;
    for Part := Low(Part) to High(Part) do
    begin
      if Bit(Context(cxNewSame, [New.Kind, Ord(Part)]), New.Parts[Part] = FNewValues[New.Kind].Parts[Part]) then
        New.Parts[Part] := FNewValues[New.Kind].Parts[Part]
      else
        New.Parts[Part] := FNewValues[New.Kind].Parts[Part] + Signed(Context(cxNewPart, [New.Kind, Ord(Part)]),
          SmallInt(New.Parts[Part] - FNewValues[New.Kind].Parts[Part]));
      FNewValues[New.Kind].Parts[Part] := New.Parts[Part];
    end;
    FillChar(FLastSteps[Slot], SizeOf(TLanStep), 0);
    while (J < Length(Kept)) and (Kept[J].Slot < Slot) do AddKept;
    if (J < Length(Kept)) and (Kept[J].Slot = Slot) then Damaged; { two figures in one slot }
    Merged[Added] := New;
    Inc(Added);
    FromSlot := Slot + 1;
    Dec(Count);
  end;
  while J < Length(Kept) do AddKept;
  FFigures := Merged;
  Figures := Copy(Merged);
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
    if Bytes = 0 then Mask := $FFFFFFFF
    else if Bytes = CodeBytes then Mask := 0
    else Mask := LongWord($FFFFFFFF) shr (8 * Bytes);
    if FLow = 0 then Value := 0
    else if FLow > $FFFFFFFF - Mask then Continue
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
var
  I: Integer;
begin
  for I := 0 to High(Rates) do Rates[I] := 16384 div (2 * I + 3);
end;

initialization
  SetRates;
end.
