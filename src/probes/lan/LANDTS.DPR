program LANDTS;
{ Deterministic Simulation Testing (DTS) runner for Holiday Island's LAN state and coder layer.
  Exercises HostCoder, HostMirror (CopyForesightFrom), and GuestCoder over a virtual FIFO network
  with deterministic jitter, stalls, burst delivery, reconnects, fault injection, calendar rollovers,
  palm growth (including > 10,000 late-game rounds), seeded islands, and LANSTATE checks. }

{$APPTYPE CONSOLE}
{$R-}{$Q-}

uses Windows, SysUtils, LANCODE, LANSTATE;

const
  MapAt = LanHeaderBytes;
  ListsAt = MapAt + LanMapBytes;
  CountsAt = LanHeaderBytes - SizeOf(TLanCounts);
  GameVersion = 7;
  MaxTicksPerPacket = 6;
  MaxQueuePackets = 64;
  MaxHostChanges = 1024;
  FnvOffsetBasis = LongWord($811C9DC5);
  FnvPrime = LongWord($01000193);
  ListRecordBytes: array[TLanList] of Integer = (8, 15, 15, 9);
  MonthDays: array[0..3, 1..12] of Byte = (
    (31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31));

type
  TRng = record
    State: LongWord;
  end;

  TTickedFigures = record
    Figures: TLanFigures;
    Tick: TLanTick;
  end;
  PTickedFigures = ^TTickedFigures;

  TQueuedPacket = record
    Active: Boolean;
    SendAtMs: Int64;
    DeliverAtMs: Int64;
    Seq: Integer;
    EncodedStep: Integer;
    Body: AnsiString;
    TickCount: Integer;
    RunLen: Integer;
    Ticks: array[0..MaxTicksPerPacket - 1] of PTickedFigures;
    ExpectedReport: TLanReport;
    ExpectedFinalFigures: TLanFigures;
    ExpectedWorld: AnsiString;
    ExpectedGrowths: Integer;
    ExpectedWorldNumber: Integer;
    ExpectedWorldHash: LongWord;
    CheckCalendarDate: Boolean;
    ExpectedDay: Byte;
    ExpectedMonth: Byte;
    ExpectedYear: Word;
  end;
  PQueuedPacket = ^TQueuedPacket;

  TSimConfig = record
    BaseSeed: LongWord;
    SeedCount: Integer;
    Steps: Integer;
    Verbose: Boolean;
    VerifyAllDeterminism: Boolean;
  end;

  TSimStats = record
    Digest: LongWord;
    PacketsSent: Integer;
    PacketsDecoded: Integer;
    TicksCoded: Integer;
    ExpectsHits: Integer;
    WorldsSent: Integer;
    Reconnects: Integer;
    FaultsTested: Integer;
    Stalls: Integer;
    MaxQueueDepth: Integer;
    CalendarChecks: Integer;
    SaveChecks: Integer;
    OutcomeChecks: Integer;
  end;

var
  CurSeed: LongWord;
  CurSteps: Integer;
  CurStep: Integer;

procedure Fail(const Msg: string);
begin
  WriteLn('LANDTS FAILURE [seed=', CurSeed, ' step=', CurStep, ']: ', Msg);
  WriteLn('Reproduce with: LANDTS.exe --seed ', CurSeed, ' --seeds 1 --steps ', CurSteps);
  Halt(1);
end;

procedure Require(Condition: Boolean; const Msg: string);
begin
  if not Condition then Fail(Msg);
end;

procedure RngInit(var Rng: TRng; Seed: LongWord);
begin
  if Seed = 0 then Seed := $9E3779B9;
  Rng.State := Seed;
end;

function RngNext(var Rng: TRng): LongWord;
var
  X: LongWord;
begin
  X := Rng.State;
  X := X xor (X shl 13);
  X := X xor (X shr 17);
  X := X xor (X shl 5);
  Rng.State := X;
  Result := X;
end;

function RngRange(var Rng: TRng; Limit: Integer): Integer;
begin
  if Limit <= 1 then Result := 0
  else Result := Integer(RngNext(Rng) mod LongWord(Limit));
end;

function RngBool(var Rng: TRng; Numerator, Denominator: Integer): Boolean;
begin
  Result := RngRange(Rng, Denominator) < Numerator;
end;

procedure HashByte(var Digest: LongWord; B: Byte);
begin
  Digest := (Digest xor B) * FnvPrime;
end;

procedure HashInt(var Digest: LongWord; Value: Integer);
var
  U: LongWord;
begin
  U := LongWord(Value);
  HashByte(Digest, Byte(U and $FF));
  HashByte(Digest, Byte((U shr 8) and $FF));
  HashByte(Digest, Byte((U shr 16) and $FF));
  HashByte(Digest, Byte((U shr 24) and $FF));
end;

procedure HashBytes(var Digest: LongWord; Data: Pointer; Len: Integer);
var
  P: PByte;
  I: Integer;
begin
  if (Data = nil) or (Len <= 0) then Exit;
  P := PByte(Data);
  for I := 0 to Len - 1 do
  begin
    Digest := (Digest xor P^) * FnvPrime;
    Inc(P);
  end;
end;

procedure HashString(var Digest: LongWord; const S: AnsiString);
begin
  HashInt(Digest, Length(S));
  if Length(S) > 0 then HashBytes(Digest, @S[1], Length(S));
end;

procedure HashFigures(var Digest: LongWord; const Figures: TLanFigures);
begin
  HashInt(Digest, Figures.Count);
  if Figures.Count > 0 then
    HashBytes(Digest, @Figures.Items[0], Figures.Count * SizeOf(TLanFigure));
end;

procedure HashReport(var Digest: LongWord; const Report: TLanReport);
begin
  HashInt(Digest, Report.Turn);
  HashInt(Digest, Report.Answered);
  HashInt(Digest, Report.Ping);
  HashInt(Digest, Report.TickTime);
  HashInt(Digest, Report.Clock.DayTicks);
  HashInt(Digest, Report.Clock.DayLength);
  HashInt(Digest, Report.Clock.SeaTicks);
  HashByte(Digest, Ord(Report.HasWorld));
  HashByte(Digest, Ord(Report.Moved));
  HashByte(Digest, Ord(Report.OnTime));
  HashByte(Digest, Ord(Report.Stands));
end;

function MakeStartHeader(var Rng: TRng): AnsiString;
var
  I: Integer;
begin
  Result := StringOfChar(#0, LanHeaderBytes);
  PWord(@Result[1])^ := GameVersion;
  for I := LanRulesAt to LanRulesAt + LanRulesBytes - 1 do
    if RngBool(Rng, 1, 5) then Result[1 + I] := Char(RngRange(Rng, 256));
  Result[1 + LanHeaderDayAt] := Char(15);
  Result[1 + LanHeaderMonthAt] := Char(6);
  PWord(@Result[1 + LanHeaderYearAt])^ := 1996;
end;

procedure SetWorldDate(var World: AnsiString; Day, Month: Byte; Year: Word);
begin
  PWord(@World[1])^ := GameVersion;
  World[1 + LanHeaderDayAt] := Char(Day);
  World[1 + LanHeaderMonthAt] := Char(Month);
  PWord(@World[1 + LanHeaderYearAt])^ := Year;
end;

procedure AdvanceDate(var Day, Month: Byte; var Year: Word);
begin
  Inc(Day);
  if MonthDays[Year and 3, Month] < Day then
  begin
    Day := 1;
    Inc(Month);
    if Month > 12 then
    begin
      Month := 1;
      Inc(Year);
    end;
  end;
end;

function MakeIslandWorld(var Rng: TRng; const StartHdr: AnsiString): AnsiString;
var
  X, Y, Cell, I: Integer;
  Counts: TLanCounts;

  procedure Put(Grid: TLanGrid; Value: Integer);
  begin
    Result[1 + MapAt + Ord(Grid) * LanCells + Cell] := Char(Value);
  end;

begin
  for I := 0 to 3 do Counts[TLanList(I)] := RngRange(Rng, 48);
  Result := StringOfChar(#0, ListsAt + Counts[llPlacements] * 8 +
    (Counts[llLodgings] + Counts[llFacilities]) * 15 + Counts[llRegions] * 9);
  Move(StartHdr[1], Result[1], LanHeaderBytes);
  for I := 0 to 120 do
  begin
    Cell := RngRange(Rng, CountsAt);
    if (Cell <> 0) and (Cell <> 1) and (Cell <> LanHeaderDayAt) and
       (Cell <> LanHeaderMonthAt) and (Cell <> LanHeaderYearAt) and (Cell <> LanHeaderYearAt + 1) then
      Result[1 + Cell] := Char(RngRange(Rng, 256));
  end;
  Move(Counts, Result[1 + CountsAt], SizeOf(Counts));
  for X := 0 to LanSide - 1 do
    for Y := 0 to LanSide - 1 do
    begin
      Cell := X * LanSide + Y;
      Put(lgStructure, 255);
      if Sqr(X - 125) + Sqr(Y - 125) > 5800 + RngRange(Rng, 400) then
      begin
        Put(lgGround, 2);
        Put(lgSlope, 16);
      end
      else
      begin
        Put(lgHeight, 1 + RngRange(Rng, 4));
        Put(lgGround, RngRange(Rng, 5));
        if (Result[1 + MapAt + Ord(lgGround) * LanCells + Cell] = #2) then
          Put(lgGround, 1);
        Put(lgSlope, RngRange(Rng, 17));
        if RngBool(Rng, 1, 6) then
        begin
          if RngBool(Rng, 1, 3) then
          begin
            Put(lgStructure, 12);
            Put(lgVariant, RngRange(Rng, 4) * 10 + RngRange(Rng, 10));
          end
          else
          begin
            Put(lgStructure, RngRange(Rng, 100));
            Put(lgVariant, RngRange(Rng, 4));
          end;
        end
        else Put(lgVariant, RngRange(Rng, 4));
        Put(lgOwner, RngRange(Rng, 3));
        if RngBool(Rng, 1, 8) then Put(lgRating, RngRange(Rng, 128));
      end;
    end;
  for I := 1 + MapAt + LanGridBytes to Length(Result) do
    if RngBool(Rng, 1, 12) then Result[I] := Char(RngRange(Rng, 256));
end;

function MakeIslandSeed(var Rng: TRng; Mode: Byte): TLanIslandSeed;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Mode := Mode;
  if Mode = 0 then Exit;
  Result.PalmChance := 15 + RngRange(Rng, 25);
  Result.TerrainSeed := Integer(RngNext(Rng) and $7FFFFFFF);
  Result.PalmSeed := Integer(RngNext(Rng) and $7FFFFFFF);
  Result.Rivers := RngRange(Rng, 4);
  case Mode of
    1:
      begin
        Result.Params[0] := 8 + RngRange(Rng, 6);
        Result.Params[1] := 8 + RngRange(Rng, 6);
        Result.Params[2] := 6 + RngRange(Rng, 5);
        Result.Params[3] := 5 + RngRange(Rng, 5);
        Result.Params[4] := 8 + RngRange(Rng, 6);
        Result.Params[5] := 5 + RngRange(Rng, 5);
      end;
    2:
      begin
        Result.Params[0] := 8 + RngRange(Rng, 6);
        Result.Params[1] := 18 + RngRange(Rng, 14);
      end;
    3:
      begin
        Result.Params[0] := 70 + RngRange(Rng, 25);
        Result.Params[1] := 90 + RngRange(Rng, 20);
        Result.Params[2] := 50 + RngRange(Rng, 20);
      end;
  end;
end;

procedure MutateWorld(var Rng: TRng; var World: AnsiString; var Changes: TLanChanges; NoteAll: Boolean);
var
  I, N, At, Cell, Grid, Pos: Integer;
  ChangedList, List: TLanList;
  Counts: TLanCounts;
begin
  N := 1 + RngRange(Rng, 45);
  for I := 1 to N do
  begin
    At := RngRange(Rng, Length(World));
    { Keep game version and date/counts intact except via explicit helpers. }
    if (At = 0) or (At = 1) or (At = LanHeaderDayAt) or (At = LanHeaderMonthAt) or
       (At = LanHeaderYearAt) or (At = LanHeaderYearAt + 1) or
       ((At >= CountsAt) and (At < LanHeaderBytes)) then Continue;
    World[1 + At] := Char(RngRange(Rng, 256));
    if NoteAll and (At >= MapAt) and (At < MapAt + LanGridBytes) then
    begin
      Pos := At - MapAt;
      Grid := Pos div LanCells;
      Cell := Pos - Grid * LanCells;
      NoteChange(Changes, Cell);
    end;
  end;
  if NoteAll and RngBool(Rng, 1, 20) then NoteManyChanges(Changes);
  if RngBool(Rng, 1, 3) then
  begin
    Move(World[1 + CountsAt], Counts, SizeOf(Counts));
    ChangedList := TLanList(RngRange(Rng, 4));
    At := 1 + ListsAt;
    for List := Low(TLanList) to ChangedList do
      if List < ChangedList then Inc(At, Counts[List] * ListRecordBytes[List]);
    if (Counts[ChangedList] > 0) and RngBool(Rng, 1, 2) then
    begin
      I := 1 + RngRange(Rng, Counts[ChangedList]);
      Dec(Counts[ChangedList], I);
      Delete(World, At + RngRange(Rng, Counts[ChangedList] + 1) * ListRecordBytes[ChangedList],
        I * ListRecordBytes[ChangedList]);
    end
    else if Counts[ChangedList] < 200 then
    begin
      I := 1 + RngRange(Rng, 3);
      Insert(StringOfChar(Char(RngRange(Rng, 256)), I * ListRecordBytes[ChangedList]),
        World, At + RngRange(Rng, Counts[ChangedList] + 1) * ListRecordBytes[ChangedList]);
      Inc(Counts[ChangedList], I);
    end;
    Move(Counts, World[1 + CountsAt], SizeOf(Counts));
  end;
end;

procedure InitFigures(var Rng: TRng; var Figures: TLanFigures);
var
  I: Integer;
begin
  FillChar(Figures, SizeOf(Figures), 0);
  Figures.Count := 4;
  { Seed realistic actor kinds: FloatingValue (1), Tennis (4), PowerPlant (26), SewagePlant (27). }
  Figures.Items[0].Slot := 50; Figures.Items[0].Kind := 1; Figures.Items[0].Value := 10;
  Figures.Items[0].Parts[fpTileX] := 100; Figures.Items[0].Parts[fpTileY] := 100;
  Figures.Items[0].Parts[fpSprite] := 100;
  Figures.Items[1].Slot := 51; Figures.Items[1].Kind := 4; Figures.Items[1].Value := 50;
  Figures.Items[1].Parts[fpTileX] := 110; Figures.Items[1].Parts[fpTileY] := 110;
  Figures.Items[1].Parts[fpSprite] := 24;
  Figures.Items[2].Slot := 52; Figures.Items[2].Kind := 26; Figures.Items[2].Value := 20;
  Figures.Items[2].Parts[fpTileX] := 120; Figures.Items[2].Parts[fpTileY] := 120;
  Figures.Items[2].Parts[fpState] := 6; Figures.Items[2].Parts[fpSprite] := 233;
  Figures.Items[3].Slot := 53; Figures.Items[3].Kind := 27; Figures.Items[3].Value := 20;
  Figures.Items[3].Parts[fpTileX] := 130; Figures.Items[3].Parts[fpTileY] := 130;
  Figures.Items[3].Parts[fpState] := 4; Figures.Items[3].Parts[fpSprite] := 241;
  for I := 0 to Figures.Count - 1 do
    Figures.Items[I].Parts[fpSelector] := 1 + RngRange(Rng, 3);
end;

procedure MutateFigures(var Rng: TRng; var Figures: TLanFigures);
var
  Old: PLanFigures;
  Slot, I: Integer;
  Part: TLanFigurePart;
begin
  New(Old);
  try
    Old^ := Figures;
    Figures.Count := 0;
    I := 0;
    for Slot := 0 to LastLanSlot do
    begin
      if (I < Old^.Count) and (Old^.Items[I].Slot = Slot) then
      begin
        Figures.Items[Figures.Count] := Old^.Items[I];
        Inc(I);
        if RngBool(Rng, 1, 90) then Continue;
        with Figures.Items[Figures.Count] do
        begin
          Value := (Value + 1) and 7;
          Inc(Parts[fpPixelX], Parts[fpSelector]);
          if RngBool(Rng, 1, 50) then Kind := RngRange(Rng, LastLanKind + 1);
          if RngBool(Rng, 1, 50) then SkipOcclusion := SkipOcclusion xor 1;
          if RngBool(Rng, 1, 35) then
            if RngBool(Rng, 1, 6) then
            begin
              if RngBool(Rng, 1, 2) then Value := -2147483647 - 1
              else Value := 2147483647;
            end
            else Value := Integer(RngNext(Rng));
          if RngBool(Rng, 1, 20) then
            Parts[TLanFigurePart(RngRange(Rng, Ord(High(TLanFigurePart)) + 1))] := SmallInt(RngRange(Rng, 65536));
        end;
        Inc(Figures.Count);
      end
      else if (Figures.Count < 48) and RngBool(Rng, 1, 650) then
      begin
        FillChar(Figures.Items[Figures.Count], SizeOf(TLanFigure), 0);
        Figures.Items[Figures.Count].Slot := Slot;
        Figures.Items[Figures.Count].Kind := RngRange(Rng, LastLanKind + 1);
        for Part := Low(TLanFigurePart) to High(TLanFigurePart) do
          Figures.Items[Figures.Count].Parts[Part] := RngRange(Rng, 16);
        Figures.Items[Figures.Count].Parts[fpTileX] := 80 + RngRange(Rng, 90);
        Figures.Items[Figures.Count].Parts[fpTileY] := 80 + RngRange(Rng, 90);
        Inc(Figures.Count);
      end;
    end;
    Require((Figures.Count >= 0) and (Figures.Count <= LastLanSlot + 1), 'Mutated figures count out of bounds');
  finally
    Dispose(Old);
  end;
end;

function MakeTick(var Rng: TRng; ForceNewDay: Boolean): TLanTick;
var
  I: Integer;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.NewDay := ForceNewDay or RngBool(Rng, 1, 6);
  if RngBool(Rng, 1, 3) then Result.SoundCount := RngRange(Rng, MaxTickSounds + 1);
  for I := 0 to Result.SoundCount - 1 do
  begin
    Result.Sounds[I].Effect := RngRange(Rng, 256);
    Result.Sounds[I].TileX := RngRange(Rng, 256);
    Result.Sounds[I].TileY := RngRange(Rng, 256);
  end;
end;

procedure FaultInject(var Rng: TRng; const ValidBody, BaseBody: AnsiString; Stateful: Boolean; var Stats: TSimStats);
var
  Victim: TLanCoder;
  Mutated: AnsiString;
  Tick: TLanTick;
  Report: TLanReport;
  None: TLanWorld;
  I, Flips, Mode: Integer;
begin
  Mutated := ValidBody;
  Mode := RngRange(Rng, 3);
  if (Mutated <> '') and (Mode = 0) then
  begin
    Flips := 1 + RngRange(Rng, 5);
    for I := 1 to Flips do
      Mutated[1 + RngRange(Rng, Length(Mutated))] := Char(RngRange(Rng, 256));
  end
  else if (Mutated <> '') and (Mode = 1) then
  begin
    SetLength(Mutated, RngRange(Rng, Length(Mutated)));
  end
  else
  begin
    Mutated := Mutated + StringOfChar(Char(1 + RngRange(Rng, 255)), 1 + RngRange(Rng, 8));
  end;

  FillChar(None, SizeOf(None), 0);
  Victim := TLanCoder.Create;
  try
    try
      if Stateful and (BaseBody <> '') then
      begin
        Victim.StartDecoding(BaseBody);
        I := 0;
        while (I < 64) and Victim.CodeTick(nil, Tick) do
        begin
          Require((Victim.Figures^.Count >= 0) and (Victim.Figures^.Count <= LastLanSlot + 1),
            'Fault victim baseline figure count out of bounds');
          Require((Tick.SoundCount >= 0) and (Tick.SoundCount <= MaxTickSounds),
            'Fault victim baseline sound count out of bounds');
          Inc(I);
        end;
        Victim.CodeReport(Report, None, nil);
        Victim.FinishDecoding;
      end;

      Victim.StartDecoding(Mutated);
      I := 0;
      while (I < 128) and Victim.CodeTick(nil, Tick) do
      begin
        Require((Victim.Figures^.Count >= 0) and (Victim.Figures^.Count <= LastLanSlot + 1),
          'Fault victim figure count out of bounds');
        Require((Tick.SoundCount >= 0) and (Tick.SoundCount <= MaxTickSounds),
          'Fault victim sound count out of bounds');
        Inc(I);
      end;
      Victim.CodeReport(Report, None, nil);
      if Victim.HasWorld then
        Require(Length(Victim.CopyWorld) = Victim.WorldBytes, 'Fault victim world length mismatch');
      Victim.FinishDecoding;
      HashByte(Stats.Digest, 1);
    except
      on ELanData do HashByte(Stats.Digest, 2);
    end;
  finally
    Victim.Free;
  end;
  Inc(Stats.FaultsTested);
end;

procedure CheckOutcomes(var Rng: TRng; Step: Integer; var Stats: TSimStats);
var
  Year: Word;
  FirstWorth, SecondWorth, Rival, Loan, FirstPrevTotal, SecondPrevTotal: LongInt;
  VersusOutcome, CoopOutcome: Byte;
begin
  case Step mod 6 of
    0: begin Year := 2055; FirstWorth := 100; SecondWorth := -50; Rival := 900; Loan := 100; FirstPrevTotal := -1;
      SecondPrevTotal := -1; end;
    1: begin Year := 2055; FirstWorth := 50; SecondWorth := -150; Rival := 200; Loan := 100; FirstPrevTotal := 0;
      SecondPrevTotal := -1; end;
    2: begin Year := 2055; FirstWorth := -150; SecondWorth := 50; Rival := 200; Loan := 100; FirstPrevTotal := -1;
      SecondPrevTotal := 0; end;
    3: begin Year := 2055; FirstWorth := -150; SecondWorth := -150; Rival := -50; Loan := 100; FirstPrevTotal := -1;
      SecondPrevTotal := -1; end;
    4: begin Year := 2056; FirstWorth := RngRange(Rng, 200) - 50; SecondWorth := RngRange(Rng, 200) - 50; Rival := 80;
      Loan := 100; FirstPrevTotal := 0; SecondPrevTotal := 0; end;
  else
    begin Year := 2056 + RngRange(Rng, 5); FirstWorth := 50; SecondWorth := 50; Rival := 50; Loan := 100;
      FirstPrevTotal := 0; SecondPrevTotal := 0; end;
  end;
  VersusOutcome := DecideLanOutcome(Year, FirstWorth, SecondWorth, Loan, FirstPrevTotal, SecondPrevTotal);
  CoopOutcome := DecideCoopOutcome(Year, FirstWorth, Rival, Loan, FirstPrevTotal);
  case Step mod 6 of
    0:
      begin
        Require(VersusOutcome = LanInProgress, 'DecideLanOutcome early year should be in progress');
        Require(CoopOutcome = LanInProgress, 'DecideCoopOutcome early year should be in progress');
      end;
    1: Require(VersusOutcome = LanHostWon, 'DecideLanOutcome guest bankruptcy should award host');
    2: Require(VersusOutcome = LanGuestWon, 'DecideLanOutcome host bankruptcy should award guest');
    3:
      begin
        Require(VersusOutcome = LanDraw, 'DecideLanOutcome dual bankruptcy should draw');
        Require(CoopOutcome = LanCoopLost, 'DecideCoopOutcome bankruptcy should lose');
      end;
    4:
      begin
        if FirstWorth > SecondWorth then Require(VersusOutcome = LanHostWon, 'DecideLanOutcome deadline host win')
        else if SecondWorth > FirstWorth then Require(VersusOutcome = LanGuestWon,
          'DecideLanOutcome deadline guest win')
        else Require(VersusOutcome = LanDraw, 'DecideLanOutcome deadline draw');
        if FirstWorth >= Rival then Require(CoopOutcome = LanCoopWon, 'DecideCoopOutcome deadline win')
        else Require(CoopOutcome = LanCoopLost, 'DecideCoopOutcome deadline loss');
      end;
    5:
      begin
        Require(VersusOutcome = LanDraw, 'DecideLanOutcome tie at deadline should draw');
        Require(CoopOutcome = LanCoopWon, 'DecideCoopOutcome tie with rival should win');
      end;
  end;
  HashByte(Stats.Digest, VersusOutcome);
  HashByte(Stats.Digest, CoopOutcome);
  Inc(Stats.OutcomeChecks);
end;

procedure CheckSaveEnvelope(Seed: LongWord; Step: Integer; const Payload: AnsiString; var Stats: TSimStats);
var
  TempPath, TempFile: array[0..MAX_PATH - 1] of Char;
  Data: file;
  Turn: TLanSavedTurn;
  OrigSize, FlipAt, SampleLen: Integer;
  Marker: Byte;
begin
  if GetTempPath(Length(TempPath), TempPath) = 0 then Fail('GetTempPath failed');
  if GetTempFileName(TempPath, 'DTS', 0, TempFile) = 0 then Fail('GetTempFileName failed');
  try
    AssignFile(Data, TempFile);
    Rewrite(Data, 1);
    try
      SampleLen := Length(Payload);
      if SampleLen > 512 then SampleLen := 512;
      if (Seed and 1) = 0 then Turn.Mode := SavedVersus else Turn.Mode := SavedCoop;
      Turn.Outcome := Step mod 4;
      BlockWrite(Data, LanSaveTag, SizeOf(LanSaveTag));
      if SampleLen > 0 then BlockWrite(Data, Payload[1], SampleLen);
      BlockWrite(Data, Turn, SizeOf(Turn));
      FinishLanSave(Data);
      OrigSize := FileSize(Data);
      Require(CheckLanSave(Data), 'Intact LAN save envelope rejected');

      FlipAt := SizeOf(LanSaveTag) + (Step mod (1 + SampleLen));
      if FlipAt >= SizeOf(LanSaveTag) + SampleLen then FlipAt := SizeOf(LanSaveTag);
      Seek(Data, FlipAt);
      BlockRead(Data, Marker, 1);
      Marker := Marker xor $5A;
      Seek(Data, FlipAt);
      BlockWrite(Data, Marker, 1);
      Require(not CheckLanSave(Data), 'Corrupted LAN save payload accepted');

      Seek(Data, OrigSize - 1);
      Truncate(Data);
      Require(not CheckLanSave(Data), 'Truncated LAN save accepted');
      HashInt(Stats.Digest, OrigSize);
      Inc(Stats.SaveChecks);
    finally
      CloseFile(Data);
    end;
  finally
    Windows.DeleteFile(TempFile);
  end;
end;

procedure ResetPacket(var Pkt: TQueuedPacket);
begin
  Pkt.Active := False;
  Pkt.SendAtMs := 0;
  Pkt.DeliverAtMs := 0;
  Pkt.Seq := 0;
  Pkt.EncodedStep := 0;
  Pkt.Body := '';
  Pkt.TickCount := 0;
  Pkt.RunLen := 0;
  FillChar(Pkt.ExpectedReport, SizeOf(Pkt.ExpectedReport), 0);
  Pkt.ExpectedFinalFigures.Count := 0;
  Pkt.ExpectedWorld := '';
  Pkt.ExpectedGrowths := 0;
  Pkt.CheckCalendarDate := False;
  Pkt.ExpectedDay := 0;
  Pkt.ExpectedMonth := 0;
  Pkt.ExpectedYear := 0;
end;

function RunSimulation(Seed: LongWord; Steps: Integer; Verbose: Boolean): TSimStats;
var
  Rng: TRng;
  HostCoder, HostMirror, GuestCoder: TLanCoder;
  StartHdr, HostWorldStr, GuestBaseBody: AnsiString;
  HostChanges: TLanChanges;
  HostFigures: PLanFigures;
  HostGrowths, HostSeaTicks, HostDayTicks, HostDayLength: Integer;
  HostTickTime, HostTurn, HostSeq: Integer;
  HostSeedMode: Byte;
  HostIslandSeed: TLanIslandSeed;
  UseKnowStart, Connected, NeedsBaseline, PendingCalendarCheck: Boolean;
  CalDay, CalMonth: Byte;
  CalYear: Word;
  CalPendingTicks: Integer;
  NowMs, LastDeliverAt, StallUntilMs: Int64;
  Queue: array[0..MaxQueuePackets - 1] of PQueuedPacket;
  QHead, QTail, QCount: Integer;
  Step, I, TickCount, RunLen, Ahead, Days, ReconnectAt: Integer;
  SaveCheckAt, LateGrowthSeed: Integer;
  Tick, GotTick: TLanTick;
  Report, GotReport: TLanReport;
  World, None: TLanWorld;
  Pkt: PQueuedPacket;
  NoteAll, OverrideClock: Boolean;

  procedure DecodeOnePacket(var Packet: TQueuedPacket);
  var
    J: Integer;
    Day, Month: Byte;
    Year: Word;
  begin
    Ahead := GuestCoder.Foreseen;
    if Ahead > Packet.RunLen then Ahead := 0;
    Days := 0;
    GuestCoder.StartDecoding(Packet.Body);
    for J := 0 to Packet.TickCount - 1 do
    begin
      Require(GuestCoder.CodeTick(nil, GotTick), 'Expected tick missing on decode');
      Require((GuestCoder.Figures^.Count >= 0) and (GuestCoder.Figures^.Count <= LastLanSlot + 1),
        'Guest figure count out of bounds after tick');
      Require((GotTick.SoundCount >= 0) and (GotTick.SoundCount <= MaxTickSounds),
        'Guest sound count out of bounds after tick');
      Require((J < Ahead) or SameLanFigures(GuestCoder.Figures^, Packet.Ticks[J]^.Figures),
        'Guest figures diverged from host at tick ' + IntToStr(J));
      Inc(Days, Ord(GotTick.NewDay) - Ord(Packet.Ticks[J]^.Tick.NewDay));
      Require(((J < Ahead) or (Days = 0)) and
        (GotTick.SoundCount = Packet.Ticks[J]^.Tick.SoundCount) and
        CompareMem(@GotTick.Sounds, @Packet.Ticks[J]^.Tick.Sounds, GotTick.SoundCount * SizeOf(TLanSound)),
        'Guest day/sound diverged at tick ' + IntToStr(J));
    end;
    Require(not GuestCoder.CodeTick(nil, GotTick), 'Unexpected extra tick on decode');
    GuestCoder.CodeReport(GotReport, None, nil);
    GuestCoder.FinishDecoding;

    Require((GotReport.Turn = Packet.ExpectedReport.Turn) and
      (GotReport.Answered = Packet.ExpectedReport.Answered) and
      (GotReport.Ping = Packet.ExpectedReport.Ping) and
      (GotReport.TickTime = Packet.ExpectedReport.TickTime) and
      (GotReport.HasWorld = Packet.ExpectedReport.HasWorld) and
      (GotReport.Moved = Packet.ExpectedReport.Moved) and
      (GotReport.OnTime = Packet.ExpectedReport.OnTime) and
      (GotReport.Stands = Packet.ExpectedReport.Stands) and
      CompareMem(@GotReport.Clock, @Packet.ExpectedReport.Clock, SizeOf(TLanClock)),
      'Decoded report mismatch for packet seq=' + IntToStr(Packet.Seq));
    Require((GuestCoder.Figures^.Count >= 0) and (GuestCoder.Figures^.Count <= LastLanSlot + 1),
      'Guest final figure count out of bounds');
    Require(SameLanFigures(GuestCoder.Figures^, Packet.ExpectedFinalFigures),
      'Guest final figures diverged from host for packet seq=' + IntToStr(Packet.Seq));

    if Packet.ExpectedReport.HasWorld then
    begin
      Require(GuestCoder.HasWorld, 'Guest missing HasWorld after world packet');
      Require(GuestCoder.CopyWorld = Packet.ExpectedWorld,
        'Bit-exact world convergence failed for packet seq=' + IntToStr(Packet.Seq));
      Require(GuestCoder.World.Growths = Packet.ExpectedGrowths,
        'Growths mismatch: guest=' + IntToStr(GuestCoder.World.Growths) +
        ' host=' + IntToStr(Packet.ExpectedGrowths));
    end;
    { Check confirmed world-state hash on every packet, including tick-only growth/date advances. }
    Require(GuestCoder.World.Number = Packet.ExpectedWorldNumber,
      'World number mismatch for packet seq=' + IntToStr(Packet.Seq) +
      ': guest=' + IntToStr(GuestCoder.World.Number) +
      ' host=' + IntToStr(Packet.ExpectedWorldNumber));
    Require(GuestCoder.WorldHash = Packet.ExpectedWorldHash,
      'World hash mismatch for packet seq=' + IntToStr(Packet.Seq) +
      ': guest=$' + IntToHex(GuestCoder.WorldHash, 8) +
      ' host=$' + IntToHex(Packet.ExpectedWorldHash, 8));

    if Packet.CheckCalendarDate then
    begin
      Day := Ord(GuestCoder.World.Header[LanHeaderDayAt]);
      Month := Ord(GuestCoder.World.Header[LanHeaderMonthAt]);
      Year := PWord(GuestCoder.World.Header + LanHeaderYearAt)^;
      Require((Day = Packet.ExpectedDay) and (Month = Packet.ExpectedMonth) and (Year = Packet.ExpectedYear),
        'Calendar rollover mismatch: got ' + IntToStr(Day) + '/' + IntToStr(Month) + '/' + IntToStr(Year) +
        ' expected ' + IntToStr(Packet.ExpectedDay) + '/' + IntToStr(Packet.ExpectedMonth) + '/' +
          IntToStr(Packet.ExpectedYear));
      Inc(Result.CalendarChecks);
    end;

    HashInt(Result.Digest, Packet.Seq);
    HashReport(Result.Digest, GotReport);
    HashFigures(Result.Digest, GuestCoder.Figures^);
    HashInt(Result.Digest, Integer(GuestCoder.WorldHash));
    if Packet.ExpectedReport.HasWorld then
    begin
      HashInt(Result.Digest, GuestCoder.World.Growths);
      HashInt(Result.Digest, Length(Packet.ExpectedWorld));
    end;
    if GuestBaseBody = '' then GuestBaseBody := Packet.Body;
    Inc(Result.PacketsDecoded);
  end;

  procedure DrainReady(ForceAll: Boolean);
  var
    FSteps, F: Integer;
  begin
    while (QCount > 0) and (ForceAll or ((NowMs >= StallUntilMs) and (NowMs >= Queue[QHead]^.DeliverAtMs))) do
    begin
      if (not ForceAll) and GuestCoder.HasWorld and RngBool(Rng, 2, 3) then
      begin
        FSteps := 1 + RngRange(Rng, 3);
        for F := 1 to FSteps do GuestCoder.Foresee;
      end;
      DecodeOnePacket(Queue[QHead]^);
      ResetPacket(Queue[QHead]^);
      QHead := (QHead + 1) mod MaxQueuePackets;
      Dec(QCount);
    end;
  end;

  procedure OpenConnection(SeedMode: Byte; KnowIt: Boolean);
  begin
    if HostCoder <> nil then HostCoder.Free;
    if HostMirror <> nil then HostMirror.Free;
    if GuestCoder <> nil then GuestCoder.Free;
    HostCoder := TLanCoder.Create;
    HostMirror := TLanCoder.Create;
    GuestCoder := TLanCoder.Create;
    if KnowIt then
    begin
      HostCoder.KnowStart(@StartHdr[1]);
      GuestCoder.KnowStart(@StartHdr[1]);
    end
    else
    begin
      HostCoder.ForgetStart;
      GuestCoder.ForgetStart;
    end;
    HostSeedMode := SeedMode;
    HostIslandSeed := MakeIslandSeed(Rng, SeedMode);
    if (SeedMode <> 0) and (HostSeaTicks < 0) then HostSeaTicks := 0;
    if (SeedMode <> 0) and (HostSeaTicks > 200) then HostSeaTicks := HostSeaTicks mod 200;
    GuestBaseBody := '';
    NeedsBaseline := True;
    Connected := True;
    HashByte(Result.Digest, SeedMode);
    HashByte(Result.Digest, Ord(KnowIt));
  end;

begin
  CurSeed := Seed;
  CurSteps := Steps;
  CurStep := 0;
  FillChar(Result, SizeOf(Result), 0);
  Result.Digest := FnvOffsetBasis;
  FillChar(None, SizeOf(None), 0);
  FillChar(HostChanges, SizeOf(HostChanges), 0);
  RandSeed := Integer(Seed);
  RngInit(Rng, Seed);

  New(HostFigures);
  for I := 0 to MaxQueuePackets - 1 do
  begin
    New(Queue[I]);
    FillChar(Queue[I]^, SizeOf(TQueuedPacket), 0);
    for TickCount := 0 to MaxTicksPerPacket - 1 do New(Queue[I]^.Ticks[TickCount]);
  end;

  HostCoder := nil;
  HostMirror := nil;
  GuestCoder := nil;
  try
    StartHdr := MakeStartHeader(Rng);
    HostWorldStr := MakeIslandWorld(Rng, StartHdr);
    InitFigures(Rng, HostFigures^);
    { Ensure every 4 consecutive seeds cover normal and high-growth (> 10,000) late-game starts. }
    LateGrowthSeed := Integer(Seed and 3);
    if LateGrowthSeed = 1 then HostGrowths := 15000 + RngRange(Rng, 20000)
    else HostGrowths := RngRange(Rng, 40);
    HostDayLength := 24;
    HostDayTicks := RngRange(Rng, 8);
    if RngBool(Rng, 1, 2) then HostSeaTicks := NoSea else HostSeaTicks := RngRange(Rng, 120);
    HostTickTime := 1600;
    HostTurn := 0;
    HostSeq := 0;
    NowMs := 0;
    LastDeliverAt := 0;
    StallUntilMs := 0;
    QHead := 0;
    QTail := 0;
    QCount := 0;
    PendingCalendarCheck := False;
    CalDay := 1; CalMonth := 1; CalYear := 1996; CalPendingTicks := 0;
    ReconnectAt := (Steps div 3) + RngRange(Rng, (Steps div 4) + 1);
    if ReconnectAt < 8 then ReconnectAt := 8;
    SaveCheckAt := Steps div 2;
    if SaveCheckAt < 2 then SaveCheckAt := 2;

    UseKnowStart := (Seed and 1) = 0;
    HostSeedMode := Byte(Seed and 3);
    OpenConnection(HostSeedMode, UseKnowStart);

    for Step := 1 to Steps do
    begin
      CurStep := Step;
      Inc(NowMs, 20 + RngRange(Rng, 100));

      { Trigger a deterministic temporary network stall to exercise burst FIFO delivery. }
      if Connected and (StallUntilMs <= NowMs) and RngBool(Rng, 1, 35) then
      begin
        StallUntilMs := NowMs + 150 + RngRange(Rng, 350);
        Inc(Result.Stalls);
      end;

      { Deliver any ready packets from the virtual FIFO queue. }
      if Connected then DrainReady(False);

      { Disconnect mid-run, advance host with mutations + growths, then reconnect with fresh coders. }
      if (Step = ReconnectAt) or ((Steps >= 120) and (Step = (Steps * 3) div 4)) then
      begin
        if Connected then
        begin
          DrainReady(True);
          Connected := False;
        end;
        for I := 1 to 6 do
        begin
          MutateWorld(Rng, HostWorldStr, HostChanges, True);
          MutateFigures(Rng, HostFigures^);
        end;
        Inc(HostGrowths, 3 + RngRange(Rng, 10));
        UseKnowStart := not UseKnowStart;
        HostSeedMode := (HostSeedMode + 1) mod 4;
        PendingCalendarCheck := False;
        OpenConnection(HostSeedMode, UseKnowStart);
        Inc(Result.Reconnects);
      end;

      { Exercise calendar edge dates deterministically: leap year, non-leap Feb, month-end, year-end. }
      if (not NeedsBaseline) and (not PendingCalendarCheck) and ((Step = 20) or (Step = 60) or (Step = 100) or
        (Step = 140)) then
      begin
        case Step of
          20: begin CalDay := 28; CalMonth := 2; CalYear := 1996; end;
          60: begin CalDay := 28; CalMonth := 2; CalYear := 1997; end;
          100: begin CalDay := 30; CalMonth := 4; CalYear := 1998; end;
        else
          begin CalDay := 31; CalMonth := 12; CalYear := 1999; end;
        end;
        SetWorldDate(HostWorldStr, CalDay, CalMonth, CalYear);
        PendingCalendarCheck := True;
        CalPendingTicks := 2;
      end;

      if QCount = MaxQueuePackets then DrainReady(True);

      Pkt := Queue[QTail];
      ResetPacket(Pkt^);
      Inc(HostSeq);
      Pkt^.Seq := HostSeq;
      Pkt^.EncodedStep := Step;
      Pkt^.SendAtMs := NowMs;
      Pkt^.DeliverAtMs := NowMs + RngRange(Rng, 180) + RngRange(Rng, 60);
      if Pkt^.DeliverAtMs < LastDeliverAt then Pkt^.DeliverAtMs := LastDeliverAt;
      LastDeliverAt := Pkt^.DeliverAtMs;

      if NeedsBaseline then TickCount := 0
      else if PendingCalendarCheck and (CalPendingTicks = 0) then TickCount := 2
      else TickCount := RngRange(Rng, MaxTicksPerPacket + 1);
      Pkt^.TickCount := TickCount;

      HostCoder.StartEncoding;
      RunLen := 0;
      for I := 0 to TickCount - 1 do
      begin
        if PendingCalendarCheck and (CalPendingTicks = 0) then
        begin
          Tick := MakeTick(Rng, True);
          Tick.SoundCount := 0;
          AdvanceDate(CalDay, CalMonth, CalYear);
          SetWorldDate(HostWorldStr, CalDay, CalMonth, CalYear);
        end
        else if RngBool(Rng, 2, 3) then
        begin
          { Exercise CopyForesightFrom + Foresee + Expects soundness. }
          HostMirror.CopyForesightFrom(HostCoder);
          HostMirror.Foresee;
          HostFigures^ := HostMirror.Figures^;
          FillChar(Tick, SizeOf(Tick), 0);
          Tick.NewDay := HostMirror.ForeseenDays = 1;
          Require(HostCoder.Expects(HostFigures, Tick),
            'Expects returned False for HostMirror foreseen tick');
          Inc(Result.ExpectsHits);
          if RunLen = I then RunLen := I + 1;
        end
        else
        begin
          MutateFigures(Rng, HostFigures^);
          Tick := MakeTick(Rng, False);
        end;
        Pkt^.Ticks[I]^.Figures := HostFigures^;
        Pkt^.Ticks[I]^.Tick := Tick;
        Require(HostCoder.CodeTick(@Pkt^.Ticks[I]^.Figures, Pkt^.Ticks[I]^.Tick),
          'Host CodeTick returned False prematurely');
        Inc(Result.TicksCoded);
      end;
      Require(not HostCoder.CodeTick(nil, Tick), 'Host terminator CodeTick returned True');
      Pkt^.RunLen := RunLen;

      { Build report. }
      FillChar(Report, SizeOf(Report), 0);
      if RngBool(Rng, 1, 3) then HostTurn := RngRange(Rng, 3) * 1000000;
      Report.Turn := HostTurn;
      Report.Answered := RngRange(Rng, 2) * RngRange(Rng, 64);
      Report.Ping := RngRange(Rng, 2) * RngRange(Rng, 50000);
      if NeedsBaseline or RngBool(Rng, 1, 5) then HostTickTime := 400 + RngRange(Rng, 4000);
      Report.TickTime := HostTickTime;
      Report.OnTime := RngBool(Rng, 1, 2);
      Report.Stands := RngBool(Rng, 1, 4);
      OverrideClock := NeedsBaseline or RngBool(Rng, 1, 6);
      if OverrideClock then
      begin
        HostDayLength := RngRange(Rng, 3) * (6 + RngRange(Rng, 24));
        HostDayTicks := RngRange(Rng, 8);
        if (HostSeedMode <> 0) and NeedsBaseline then HostSeaTicks := RngRange(Rng, 120)
        else if RngBool(Rng, 1, 4) then HostSeaTicks := NoSea
        else HostSeaTicks := RngRange(Rng, 1000);
      end
      else
      begin
        HostDayTicks := (HostDayTicks + TickCount) mod 24;
        if HostSeaTicks >= 0 then Inc(HostSeaTicks, TickCount);
      end;
      Report.Clock.DayLength := HostDayLength;
      Report.Clock.DayTicks := HostDayTicks;
      Report.Clock.SeaTicks := HostSeaTicks;

      if NeedsBaseline then
      begin
        Report.HasWorld := True;
      end
      else if PendingCalendarCheck and (CalPendingTicks = 2) then
      begin
        Report.HasWorld := True;
        CalPendingTicks := 0;
      end
      else if PendingCalendarCheck and (CalPendingTicks = 0) then
      begin
        Report.HasWorld := False;
        Pkt^.CheckCalendarDate := True;
        Pkt^.ExpectedDay := CalDay;
        Pkt^.ExpectedMonth := CalMonth;
        Pkt^.ExpectedYear := CalYear;
        PendingCalendarCheck := False;
      end
      else
      begin
        Report.HasWorld := RngBool(Rng, 1, 3);
      end;

      if (not NeedsBaseline) and RngBool(Rng, 1, 3) then
      begin
        Report.Moved := True;
        MutateFigures(Rng, HostFigures^);
      end;

      NoteAll := RngBool(Rng, 3, 4);
      World := WorldIn(HostWorldStr, HostGrowths);
      if NoteAll then
      begin
        World.Changes := @HostChanges;
        World.NotesRatings := True;
      end;
      if NeedsBaseline then World.IslandSeed := HostIslandSeed;

      if (not NeedsBaseline) and Report.HasWorld then
      begin
        Require(HostCoder.Differs(World) = (HostCoder.CopyWorld <> HostWorldStr),
          'HostCoder.Differs disagreed with CopyWorld comparison');
      end;

      HostCoder.CodeReport(Report, World, HostFigures);
      Pkt^.Body := HostCoder.FinishEncoding;
      Pkt^.ExpectedReport := Report;
      Pkt^.ExpectedFinalFigures := HostFigures^;
      if Report.HasWorld then
      begin
        Pkt^.ExpectedWorld := HostWorldStr;
        Pkt^.ExpectedGrowths := HostGrowths;
        Require(HostCoder.CopyWorld = HostWorldStr, 'HostCoder.CopyWorld diverged after CodeReport');
        Require(HostCoder.World.Growths = HostGrowths, 'HostCoder.World.Growths diverged after CodeReport');
        Inc(Result.WorldsSent);
      end
      else
      begin
        { Sync growths from encoder so tick-driven GrowPalms never causes unexpected regressions. }
        HostGrowths := HostCoder.World.Growths;
      end;
      Pkt^.ExpectedWorldNumber := HostCoder.World.Number;
      Pkt^.ExpectedWorldHash := HostCoder.WorldHash;

      HashInt(Result.Digest, Length(Pkt^.Body));
      HashString(Result.Digest, Pkt^.Body);
      Inc(Result.PacketsSent);

      if RngBool(Rng, 1, 5) then
        FaultInject(Rng, Pkt^.Body, GuestBaseBody, (GuestBaseBody <> '') and RngBool(Rng, 1, 2), Result);

      QTail := (QTail + 1) mod MaxQueuePackets;
      Inc(QCount);
      if QCount > Result.MaxQueueDepth then Result.MaxQueueDepth := QCount;

      if NeedsBaseline then
      begin
        DrainReady(True);
        NeedsBaseline := False;
      end;

      if (Step mod 40) = 0 then CheckOutcomes(Rng, Step, Result);
      if Step = SaveCheckAt then CheckSaveEnvelope(Seed, Step, Pkt^.Body, Result);

      if (not PendingCalendarCheck) and RngBool(Rng, 2, 3) then
      begin
        MutateWorld(Rng, HostWorldStr, HostChanges, True);
        if RngBool(Rng, 1, 4) then Inc(HostGrowths, 1 + RngRange(Rng, 4));
      end;

      if Verbose then
        WriteLn('  [seed=', Seed, ' step=', Step, ' t=', NowMs, 'ms q=', QCount,
          ' ticks=', TickCount, ' world=', Ord(Report.HasWorld), ' bytes=', Length(Pkt^.Body),
          ' growths=', HostGrowths, ' digest=$', IntToHex(Result.Digest, 8), ']');
    end;

    DrainReady(True);
  finally
    if GuestCoder <> nil then GuestCoder.Free;
    if HostMirror <> nil then HostMirror.Free;
    if HostCoder <> nil then HostCoder.Free;
      for I := 0 to MaxQueuePackets - 1 do
    begin
      for TickCount := 0 to MaxTicksPerPacket - 1 do Dispose(Queue[I]^.Ticks[TickCount]);
      Dispose(Queue[I]);
    end;
    Dispose(HostFigures);
  end;
end;

function ParseArgs(var Cfg: TSimConfig): Boolean;
var
  I: Integer;
  Arg, ValStr: string;
  ValInt: LongWord;
  Code: Integer;
begin
  Cfg.BaseSeed := 1996;
  Cfg.SeedCount := 10;
  Cfg.Steps := 400;
  Cfg.Verbose := False;
  Cfg.VerifyAllDeterminism := False;
  I := 1;
  while I <= ParamCount do
  begin
    Arg := ParamStr(I);
    if Arg = '--verbose' then
    begin
      Cfg.Verbose := True;
      Inc(I);
    end
    else if Arg = '--verify-determinism' then
    begin
      Cfg.VerifyAllDeterminism := True;
      Inc(I);
    end
    else if (Arg = '--seed') or (Arg = '--seeds') or (Arg = '--steps') then
    begin
      if I + 1 > ParamCount then
      begin
        Result := False;
        Exit;
      end;
      ValStr := ParamStr(I + 1);
      Val(ValStr, ValInt, Code);
      if Code <> 0 then
      begin
        Result := False;
        Exit;
      end;
      if Arg = '--seed' then Cfg.BaseSeed := ValInt
      else if Arg = '--seeds' then Cfg.SeedCount := Integer(ValInt)
      else Cfg.Steps := Integer(ValInt);
      Inc(I, 2);
    end
    else
    begin
      Result := False;
      Exit;
    end;
  end;
  Result := (Cfg.SeedCount >= 1) and (Cfg.Steps >= 1);
end;

var
  Cfg: TSimConfig;
  I: Integer;
  Seed: LongWord;
  Run1, Run2: TSimStats;
  TotalDigest: LongWord;
  TotalPackets, TotalFaults, TotalReconnects: Integer;
begin
  if not ParseArgs(Cfg) then
  begin
    WriteLn('Usage: LANDTS.exe [--seed N] [--seeds K] [--steps M] [--verbose] [--verify-determinism]');
    Halt(2);
  end;

  TotalDigest := FnvOffsetBasis;
  TotalPackets := 0;
  TotalFaults := 0;
  TotalReconnects := 0;
  try
    for I := 0 to Cfg.SeedCount - 1 do
    begin
      Seed := Cfg.BaseSeed + LongWord(I);
      Run1 := RunSimulation(Seed, Cfg.Steps, Cfg.Verbose);
      if (I = 0) or Cfg.VerifyAllDeterminism then
      begin
        Run2 := RunSimulation(Seed, Cfg.Steps, False);
        if Run1.Digest <> Run2.Digest then
        begin
          WriteLn('LANDTS FAILURE [seed=', Seed, ']: Replay determinism violated: $',
            IntToHex(Run1.Digest, 8), ' <> $', IntToHex(Run2.Digest, 8));
          WriteLn('Reproduce with: LANDTS.exe --seed ', Seed, ' --seeds 1 --steps ', Cfg.Steps);
          Halt(1);
        end;
      end;
      HashInt(TotalDigest, Integer(Run1.Digest));
      Inc(TotalPackets, Run1.PacketsDecoded);
      Inc(TotalFaults, Run1.FaultsTested);
      Inc(TotalReconnects, Run1.Reconnects);
      WriteLn('Seed ', Seed, ': OK packets=', Run1.PacketsDecoded, ' ticks=', Run1.TicksCoded,
        ' expects=', Run1.ExpectsHits, ' worlds=', Run1.WorldsSent, ' reconnects=', Run1.Reconnects,
        ' faults=', Run1.FaultsTested, ' stalls=', Run1.Stalls, ' maxq=', Run1.MaxQueueDepth,
        ' cal=', Run1.CalendarChecks, ' saves=', Run1.SaveChecks, ' outcomes=', Run1.OutcomeChecks,
        ' digest=$', IntToHex(Run1.Digest, 8));
    end;
    WriteLn('LANDTS PASSED: seeds=', Cfg.SeedCount, ' steps=', Cfg.Steps,
      ' packets=', TotalPackets, ' reconnects=', TotalReconnects, ' faults=', TotalFaults,
      ' digest=$', IntToHex(TotalDigest, 8));
  except
    on E: Exception do
    begin
      WriteLn('LANDTS EXCEPTION [seed=', CurSeed, ' step=', CurStep, ']: ', E.ClassName, ': ', E.Message);
      WriteLn('Reproduce with: LANDTS.exe --seed ', CurSeed, ' --seeds 1 --steps ', CurSteps);
      Halt(1);
    end;
  end;
end.
