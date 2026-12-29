program LANSTATECHECK;

{$APPTYPE CONSOLE}

uses Windows, SysUtils, LANCODE, LANSTATE;

procedure Require(Condition: Boolean; const Description: string);
begin
  if not Condition then raise Exception.Create(Description);
end;

const
  MapAt = LanHeaderBytes;
  ListsAt = MapAt + LanMapBytes;
  CountsAt = LanHeaderBytes - SizeOf(TLanCounts);

{ An island with a shore, some buildings and records. }
function FirstWorld: AnsiString;
var
  X, Y, Cell, I: Integer;
  Counts: TLanCounts;

  procedure Put(Grid: TLanGrid; Value: Integer);
  begin
    Result[1 + MapAt + Ord(Grid) * LanCells + Cell] := Char(Value);
  end;

begin
  for I := 0 to 3 do Counts[TLanList(I)] := Random(60);
  Result := StringOfChar(#0, ListsAt + Counts[llPlacements] * 8 + (Counts[llLodgings] + Counts[llFacilities]) * 15 +
    Counts[llRegions] * 9);
  for I := 1 to 600 do Result[1 + Random(CountsAt)] := Char(Random(256));
  Move(Counts, Result[1 + CountsAt], SizeOf(Counts));
  for X := 0 to LanSide - 1 do
    for Y := 0 to LanSide - 1 do
    begin
      Cell := X * LanSide + Y;
      Put(lgStructure, 255);
      if Sqr(X - 125) + Sqr(Y - 125) > 6000 + Random(300) then
      begin
        Put(lgGround, 2);
        Put(lgSlope, 16);
      end
      else
      begin
        Put(lgHeight, 1 + Random(4));
        Put(lgSlope, Random(17));
        if Random(5) = 0 then Put(lgStructure, Random(100));
        Put(lgVariant, Random(4));
        Put(lgOwner, Random(3));
      end;
    end;
  for I := 1 + MapAt + 7 * LanCells to Length(Result) do if Random(9) = 0 then Result[I] := Char(Random(256));
end;

{ Changes single bytes anywhere, and sometimes the number of records. }
procedure ChangeWorld(var World: AnsiString);
const
  Bytes: array[TLanList] of Integer = (8, 15, 15, 9);
var
  I, At: Integer;
  List, Changed: TLanList;
  Counts: TLanCounts;
begin
  for I := 1 to Random(60) do
  begin
    At := Random(Length(World));
    if (At < CountsAt) or (At >= LanHeaderBytes) then World[1 + At] := Char(Random(256));
  end;
  if Random(3) <> 0 then Exit;
  Move(World[1 + CountsAt], Counts, SizeOf(Counts));
  Changed := TLanList(Random(4));
  At := 1 + ListsAt;
  for List := Low(List) to Changed do
    if List < Changed then Inc(At, Counts[List] * Bytes[List]);
  if (Counts[Changed] > 0) and (Random(2) = 0) then
  begin
    I := 1 + Random(Counts[Changed]);
    Dec(Counts[Changed], I);
    Delete(World, At + Random(Counts[Changed] + 1) * Bytes[Changed], I * Bytes[Changed]);
  end
  else
  begin
    I := 1 + Random(3);
    Insert(StringOfChar(Char(Random(256)), I * Bytes[Changed]), World,
      At + Random(Counts[Changed] + 1) * Bytes[Changed]);
    Inc(Counts[Changed], I);
  end;
  Move(Counts, World[1 + CountsAt], SizeOf(Counts));
end;

{ Figures come, go, change kind, walk regular steps and sometimes jump. }
procedure ChangeFigures(var Figures: TLanFigures);
var
  Old: TLanFigures;
  Slot, I: Integer;
  Part: TLanFigurePart;
begin
  Old := Figures;
  Figures.Count := 0;
  I := 0;
  for Slot := 0 to LastLanSlot do
  begin
    if (I < Old.Count) and (Old.Items[I].Slot = Slot) then
    begin
      Figures.Items[Figures.Count] := Old.Items[I];
      Inc(I);
      if Random(100) = 0 then Continue;
      with Figures.Items[Figures.Count] do
      begin
        Value := (Value + 1) mod 8;
        Inc(Parts[fpPixelX], Parts[fpSelector]);
        if Random(50) = 0 then Kind := Random(LastLanKind + 1);
        if Random(50) = 0 then SkipOcclusion := SkipOcclusion xor 1;
        if Random(30) = 0 then Value := Random(MaxInt) - Random(MaxInt);
        if Random(20) = 0 then Parts[TLanFigurePart(Random(9))] := SmallInt(Random(65536));
      end;
      Inc(Figures.Count);
    end
    else if Random(1200) = 0 then
    begin
      FillChar(Figures.Items[Figures.Count], SizeOf(TLanFigure), 0);
      Figures.Items[Figures.Count].Slot := Slot;
      Figures.Items[Figures.Count].Kind := Random(LastLanKind + 1);
      for Part := Low(Part) to High(Part) do Figures.Items[Figures.Count].Parts[Part] := Random(8);
      Inc(Figures.Count);
    end;
  end;
end;

const
  LongestGroup = 5;

type
  TTickedFigures = record
    Figures: TLanFigures;
    Tick: TLanTick;
  end;

function SomeTick: TLanTick;
var
  I: Integer;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.NewDay := Random(6) = 0;
  if Random(3) = 0 then Result.SoundCount := Random(MaxTickSounds + 1);
  for I := 0 to Result.SoundCount - 1 do
    with Result.Sounds[I] do
    begin
      Effect := Random(256);
      TileX := Random(256);
      TileY := Random(256);
    end;
end;

{ Damaged messages may decode to something, but must only fail with ELanData. }
procedure CheckDamaged(Body: AnsiString);
var
  Victim: TLanCoder;
  Tick: TLanTick;
  Report: TLanReport;
  None: TLanWorld;
  I: Integer;
begin
  for I := 0 to Random(4) do if Body <> '' then Body[1 + Random(Length(Body))] := Char(Random(256));
  if (Body <> '') and (Random(2) = 0) then SetLength(Body, Random(Length(Body)));
  FillChar(None, SizeOf(None), 0);
  Victim := TLanCoder.Create;
  try
    try
      Victim.StartDecoding(Body);
      I := 0;
      while (I < 100) and Victim.CodeTick(nil, Tick) do
      begin
        Require((Victim.Figures^.Count >= 0) and (Victim.Figures^.Count <= LastLanSlot + 1),
          'Figures stay inside the limits');
        Require(Tick.SoundCount <= MaxTickSounds, 'Sounds stay inside the limits');
        Inc(I);
      end;
      Victim.CodeReport(Report, None, nil);
      if Victim.HasWorld then
        Require(Length(Victim.CopyWorld) = Victim.WorldBytes, 'A damaged world is a whole one');
      Victim.FinishDecoding;
    except
      on ELanData do;
    end;
  finally
    Victim.Free;
  end;
end;

procedure CheckChangedCells(const Old, New: AnsiString);
var
  Cells: ^TLanCells;
  Listed, Cell, Grid, Count, Noted, I: Integer;
  Changed: Boolean;
  OldWorld, NewWorld: TLanWorld;
  OldChanges, NewChanges: TLanChanges;
  Edges: AnsiString;
begin
  System.New(Cells);
  try
    OldWorld := WorldIn(Old);
    Edges := Old;
    Edges[1 + MapAt] := Succ(Edges[1 + MapAt]);
    Edges[MapAt + 7 * LanCells] := Succ(Edges[MapAt + 7 * LanCells]);
    NewWorld := WorldIn(Edges);
    OldChanges.Count := 0;
    NewChanges.Count := 0;
    OldWorld.Changes := @OldChanges;
    NewWorld.Changes := @NewChanges;
    OldWorld.NotesRatings := True;
    NewWorld.NotesRatings := True;
    Noted := 0;
    for I := 1 to ScanParts do Inc(Noted, ListChangedCells(OldWorld, NewWorld, 0, 0, I, Cells^));
    Require(Noted = 2, 'The parts reach both ends of the map');
    NewWorld := WorldIn(New);
    { Without notes each world finds the changes of its part. }
    OldChanges.Count := 0;
    NewChanges.Count := 0;
    OldWorld.Changes := @OldChanges;
    NewWorld.Changes := @NewChanges;
    OldWorld.NotesRatings := True;
    NewWorld.NotesRatings := True;
    Noted := 0;
    for I := 1 to ScanParts do Inc(Noted, ListChangedCells(OldWorld, NewWorld, 0, 0, I, Cells^));
    Listed := ListChangedCells(OldWorld, NewWorld, 0, 0, 0, Cells^);
    Require(Noted = Listed, 'As many worlds as parts compare the whole map');
    { The same by notes, which may name a cell twice or for nothing. }
    OldChanges.Count := 5000;
    NewChanges.Count := 7000;
    NoteChange(NewChanges, 77);
    NoteChange(OldChanges, 77);
    for I := 0 to Listed - 1 do
    begin
      if I mod 3 <> 0 then NoteChange(OldChanges, Cells^[I]);
      if I mod 3 <> 1 then NoteChange(NewChanges, Cells^[I]);
    end;
    Noted := ListChangedCells(OldWorld, NewWorld, 5000, 7000, 1, Cells^);
    Require(Noted = Listed, 'Noted cells are found');
    Require(HasChanges(@OldChanges, 5000) = (OldChanges.Count - 5000 <= 1024), 'Notes are kept for a while');
    Require(not HasChanges(@OldChanges, OldChanges.Count + 1) and not HasChanges(nil, 0),
      'Notes of another world do not count');
    NoteManyChanges(OldChanges);
    Require(not HasChanges(@OldChanges, OldChanges.Count - 1025), 'Too many changes to note');
    Count := 0;
    for Cell := 0 to LanCells - 1 do
    begin
      Changed := False;
      for Grid := 0 to 6 do
        Changed := Changed or (Old[1 + MapAt + Grid * LanCells + Cell] <> New[1 + MapAt + Grid * LanCells + Cell]);
      if not Changed then Continue;
      Require((Count < Listed) and (Cells^[Count] = Cell), 'Changed cells are listed');
      Inc(Count);
    end;
    Require(Count = Listed, 'Only changed cells are listed');
  finally
    Dispose(Cells);
  end;
end;

{ Makes the header one of the game's, with a date near the end of a month. }
procedure SetDate(var World: AnsiString);
const
  GameVersion = 7;
  DayAt = 7;
  MonthAt = 8;
  YearAt = 275;
begin
  PWord(@World[1])^ := GameVersion;
  World[1 + DayAt] := Char(24 + Random(5));
  World[1 + MonthAt] := Char(1 + Random(12));
  PWord(@World[1 + YearAt])^ := 1996 + Random(4);
end;

{ An encoder that looks ahead must write what one writes that never does. Asking for the figures takes it back. }
procedure CheckLookAhead(IsGame: Boolean);
var
  Ahead, Plain, AheadMirror, PlainMirror: TLanCoder;
  Figures: TLanFigures;
  Tick, Same: TLanTick;
  Report: TLanReport;
  World: AnsiString;
  Round, I: Integer;
begin
  Ahead := TLanCoder.Create;
  Plain := TLanCoder.Create;
  AheadMirror := TLanCoder.Create;
  PlainMirror := TLanCoder.Create;
  try
    World := FirstWorld;
    if IsGame then SetDate(World);
    FillChar(Report, SizeOf(Report), 0);
    Figures.Count := 0;
    for Round := 1 to 300 do
    begin
      Ahead.StartEncoding;
      Plain.StartEncoding;
      if Round > 1 then
        for I := 1 to Random(60) do
        begin
          FillChar(Tick, SizeOf(Tick), 0);
          if Random(12) = 0 then
          begin
            Figures := Plain.Figures^;
            ChangeFigures(Figures);
            Tick := SomeTick;
          end
          else
          begin
            Plain.Foresee;
            Figures := Plain.Figures^;
            Tick.NewDay := Plain.ForeseenDays = 1;
            Plain.ForgetForeseen;
          end;
          Same := Tick;
          Require(Ahead.Expects(@Figures, Tick) = Plain.Expects(@Figures, Same), 'Looking ahead expects the same');
          Ahead.CodeTick(@Figures, Tick);
          Plain.CodeTick(@Figures, Same);
          Require(SameLanFigures(Plain.Figures^, Figures), 'The figures are coded');
          if Random(20) = 0 then Require(Ahead.CopyWorld = Plain.CopyWorld, 'Looking ahead changes the world in time');
          if Random(50) = 0 then Require(SameLanFigures(Ahead.Figures^, Figures), 'Looking ahead can be taken back');
        end;
      Ahead.CodeTick(nil, Tick);
      Plain.CodeTick(nil, Same);
      Report.HasWorld := (Round = 1) or (Random(4) = 0);
      if (Round = 1) or (Random(20) = 0) then
      begin
        Report.Clock.DayLength := Random(3) * (6 + Random(20));
        Report.Clock.DayTicks := Random(8);
        Report.Clock.SeaTicks := Random(1000) - 1;
      end;
      Ahead.CodeReport(Report, WorldIn(World), @Figures);
      Plain.CodeReport(Report, WorldIn(World), @Figures);
      Require(Ahead.FinishEncoding = Plain.FinishEncoding, 'Looking ahead writes the same');
      Require(Ahead.CopyWorld = Plain.CopyWorld, 'Looking ahead keeps the world');
      if Report.HasWorld then ChangeWorld(World);
      if Report.HasWorld and IsGame then SetDate(World);
      AheadMirror.CopyForesightFrom(Ahead);
      PlainMirror.CopyForesightFrom(Plain);
      for I := 1 to 5 do
      begin
        AheadMirror.Foresee;
        PlainMirror.Foresee;
        Require(SameLanFigures(AheadMirror.Figures^, PlainMirror.Figures^), 'Looking ahead teaches a mirror the same');
      end;
    end;
  finally
    Ahead.Free;
    Plain.Free;
    AheadMirror.Free;
    PlainMirror.Free;
  end;
end;

{ One figure walks on in regular steps. }
procedure CheckForesight;
const
  Near: TLanView = (TileX: 100; TileY: 100; Sum: 20; Difference: 20; Ratings: False; WholeMap: False;
    Everything: False);
  Far: TLanView = (TileX: 200; TileY: 30; Sum: 20; Difference: 20; Ratings: False; WholeMap: False; Everything: False);
var
  Coder: TLanCoder;
  Figures, Moved: PLanFigures;
  Tick: TLanTick;
  I: Integer;

  procedure Walk;
  begin
    with Figures^.Items[0] do
    begin
      Value := (Value + 1) mod 8;
      Inc(Parts[fpPixelX], 2);
    end;
  end;

begin
  Coder := TLanCoder.Create;
  New(Figures);
  New(Moved);
  try
    FillChar(Figures^, SizeOf(Figures^), 0);
    FillChar(Tick, SizeOf(Tick), 0);
    Figures^.Count := 1;
    Figures^.Items[0].Kind := 1;
    Figures^.Items[0].Parts[fpTileX] := 100;
    Figures^.Items[0].Parts[fpTileY] := 100;
    Coder.StartEncoding;
    for I := 1 to 60 do
    begin
      Walk;
      Coder.CodeTick(Figures, Tick);
    end;
    for I := 1 to 5 do
    begin
      Walk;
      Coder.Foresee;
      Require(LookAlike(Coder.Figures^, Figures^, Near), 'A regular walk is foreseen');
    end;
    Require((Coder.Foreseen = 5) and (Coder.ForeseenDays = 0), 'Foreseen ticks are counted');
    Moved^ := Figures^;
    Inc(Moved^.Items[0].Parts[fpPixelX]);
    Require(not LookAlike(Moved^, Figures^, Near), 'A player sees another step');
    Require(LookAlike(Moved^, Figures^, Far), 'A player far away does not');
    Moved^.Count := 0;
    Require(not LookAlike(Moved^, Figures^, Near) and not LookAlike(Figures^, Moved^, Near),
      'A player sees a figure come and go');
    Require(Sees(Near, 100, 100) and not Sees(Near, 200, 30), 'A view has its limits');
    Coder.ForgetForeseen;
    Require((Coder.Foreseen = 0) and not LookAlike(Coder.Figures^, Figures^, Near), 'Foreseen ticks are taken back');
  finally
    Dispose(Moved);
    Dispose(Figures);
    Coder.Free;
  end;
end;

{ One coder pair carries many messages, as a connection does. The receiver foresees ticks between them, and a second one
  others. }
procedure CheckCoder;
var
  Round, I, Steps, Growths, Run, Ahead, Days: Integer;
  World, Before, Body: AnsiString;
  Sender, Receiver, Mirror, FastMirror: TLanCoder;
  Ticks: array[1..LongestGroup] of ^TTickedFigures;
  Figures: TLanFigures;
  Tick: TLanTick;
  Report, Got: TLanReport;
  None: TLanWorld;
begin
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  Mirror := TLanCoder.Create;
  FastMirror := TLanCoder.Create;
  FillChar(None, SizeOf(None), 0);
  for I := 1 to LongestGroup do New(Ticks[I]);
  try
    World := FirstWorld;
    Before := '';
    Growths := 0;
    Figures.Count := 0;
    for Round := 1 to 400 do
    begin
      Steps := Random(LongestGroup + 1);
      Run := 0;
      Sender.StartEncoding;
      for I := 1 to Steps do
      begin
        if Random(3) = 0 then
        begin
          ChangeFigures(Figures);
          Ticks[I]^.Tick := SomeTick;
        end
        else
        begin
          FastMirror.CopyForesightFrom(Sender);
          FastMirror.Foresee;
          Figures := FastMirror.Figures^;
          FillChar(Ticks[I]^.Tick, SizeOf(TLanTick), 0);
          Ticks[I]^.Tick.NewDay := FastMirror.ForeseenDays = 1;
          Require(Sender.Expects(@Figures, Ticks[I]^.Tick), 'A foreseen tick is expected');
          if Run = I - 1 then Run := I;
        end;
        Ticks[I]^.Figures := Figures;
        Require(Sender.CodeTick(@Ticks[I]^.Figures, Ticks[I]^.Tick), 'A tick is coded');
      end;
      Require(not Sender.CodeTick(nil, Tick), 'The last tick is coded');
      Report.Turn := Random(3) * 5000000;
      Report.Answered := Random(2) * Random(100);
      Report.Ping := Random(2) * Random(100000);
      if (Round = 1) or (Random(5) = 0) then Report.TickTime := Random(5000);
      Report.OnTime := Random(2) = 0;
      Report.Stands := Random(2) = 0;
      if (Round = 1) or (Random(5) = 0) then
      begin
        Report.Clock.DayLength := Random(3) * (6 + Random(20));
        Report.Clock.DayTicks := Random(8);
        Report.Clock.SeaTicks := Random(1000) - 1;
      end;
      Report.HasWorld := (Round = 1) or (Random(4) <> 0);
      Report.Moved := Random(3) = 0;
      if Report.Moved then ChangeFigures(Figures);
      Require((Round = 1) or (Sender.Differs(WorldIn(World)) = (Sender.CopyWorld <> World)),
        'A changed world is noticed');
      Sender.CodeReport(Report, WorldIn(World, Growths), @Figures);
      Body := Sender.FinishEncoding;

      if Round > 1 then
      begin
        for I := 1 to Random(4) do Receiver.Foresee;
        for I := 1 to Random(4) do Mirror.Foresee;
        for I := 1 to Random(4) do FastMirror.Foresee;
      end;
      Mirror.StartDecoding(Body);
      while Mirror.CodeTick(nil, Tick) do;
      Mirror.CodeReport(Got, None, nil);
      Mirror.FinishDecoding;
      FastMirror.CopyForesightFrom(Sender);

      { Ticks that were foreseen right are there at once. }
      Ahead := Receiver.Foreseen;
      if Ahead > Run then Ahead := 0;
      Days := 0;
      Receiver.StartDecoding(Body);
      for I := 1 to Steps do
      begin
        Require(Receiver.CodeTick(nil, Tick), 'Every tick arrives');
        Require((I < Ahead) or SameLanFigures(Receiver.Figures^, Ticks[I]^.Figures), 'The figures arrive');
        Inc(Days, Ord(Tick.NewDay) - Ord(Ticks[I]^.Tick.NewDay));
        Require(((I < Ahead) or (Days = 0)) and (Tick.SoundCount = Ticks[I]^.Tick.SoundCount) and
          CompareMem(@Tick.Sounds, @Ticks[I]^.Tick.Sounds, Tick.SoundCount * SizeOf(TLanSound)),
            'Days and sounds arrive');
      end;
      Require(not Receiver.CodeTick(nil, Tick), 'No other tick arrives');
      Receiver.CodeReport(Got, None, nil);
      Receiver.FinishDecoding;
      Require((Got.Turn = Report.Turn) and (Got.Answered = Report.Answered) and (Got.Ping = Report.Ping) and
        (Got.HasWorld = Report.HasWorld) and (Got.Moved = Report.Moved) and
        (Got.TickTime = Report.TickTime) and (Got.OnTime = Report.OnTime) and
        (Got.Stands = Report.Stands) and CompareMem(@Got.Clock, @Report.Clock, SizeOf(TLanClock)),
          'The report arrives');
      Require(SameLanFigures(Receiver.Figures^, Figures), 'The last figures arrive');
      Receiver.Foresee;
      Mirror.Foresee;
      FastMirror.Foresee;
      Require(SameLanFigures(Receiver.Figures^, Mirror.Figures^) and (Receiver.ForeseenDays = Mirror.ForeseenDays),
        'Both foresee the same');
      Require(SameLanFigures(Receiver.Figures^, FastMirror.Figures^) and
        (Receiver.ForeseenDays = FastMirror.ForeseenDays),
        'CopyForesightFrom foresees the same');
      if Report.HasWorld then
      begin
        Require((Receiver.CopyWorld = World) and (Receiver.World.Growths = Growths), 'The world arrives');
        Require((Receiver.WorldHash = Sender.WorldHash) and (Receiver.World.Number = Sender.World.Number),
          'World hash and number match');
        if Before <> '' then CheckChangedCells(Before, World);
        Before := World;
      end;
      CheckDamaged(Body);
      if Round mod 4 <> 0 then ChangeWorld(World);
      if Random(4) = 0 then Inc(Growths, Random(3));
    end;

    { Bytes after the end mean that the sides disagree. }
    Sender.StartEncoding;
    Sender.CodeTick(nil, Tick);
    FillChar(Report, SizeOf(Report), 0);
    Sender.CodeReport(Report, None, nil);
    Body := Sender.FinishEncoding + StringOfChar(#1, 8);
    Receiver.StartDecoding(Body);
    Receiver.CodeTick(nil, Tick);
    Receiver.CodeReport(Got, None, nil);
    try
      Receiver.FinishDecoding;
      Require(False, 'Extra bytes rejected');
    except
      on ELanData do;
    end;
  finally
    for I := 1 to LongestGroup do Dispose(Ticks[I]);
    FastMirror.Free;
    Mirror.Free;
    Receiver.Free;
    Sender.Free;
  end;
end;

procedure CheckAll;
var
  TempPath, TempFile: array[0..MAX_PATH - 1] of Char;
  Data: file;
  Turn: TLanSavedTurn;
  Marker: Byte;
  OriginalSize: Integer;
begin
  Require(DecideLanOutcome(2055, 50, 1, 100, -1, -1) = LanInProgress, 'No early wealth victory');
  Require(DecideLanOutcome(2055, 50, -101, 100, 0, -1) = 1, 'Player 1 bankruptcy victory');
  Require(DecideLanOutcome(2055, -101, 50, 100, -1, 0) = 2, 'Player 2 bankruptcy victory');
  Require(DecideLanOutcome(2055, -101, -101, 100, -1, -1) = LanDraw, 'Simultaneous bankruptcy');
  Require(DecideLanOutcome(2055, -101, 50, 100, 0, 0) = LanInProgress, 'Bankruptcy requires annual loss');
  Require(DecideLanOutcome(2056, 50, 1, 100, 0, 0) = 1, 'Player 1 deadline victory');
  Require(DecideLanOutcome(2056, 1, 50, 100, 0, 0) = 2, 'Player 2 deadline victory');
  Require(DecideLanOutcome(2056, 50, 50, 100, 0, 0) = LanDraw, 'Equal net worth at deadline');
  Require(DecideCoopOutcome(2055, 50, 900, 100, -1) = LanInProgress,
    'Together, a richer rival changes nothing before the end');
  Require(DecideCoopOutcome(2055, -101, -500, 100, -1) = LanCoopLost, 'Together bankrupt');
  Require(DecideCoopOutcome(2055, -101, -500, 100, 0) = LanInProgress, 'Together, bankruptcy requires annual loss');
  Require(DecideCoopOutcome(2056, 50, 50, 100, 0) = LanCoopWon, 'Together as rich as the richest rival');
  Require(DecideCoopOutcome(2056, 50, 51, 100, 0) = LanCoopLost, 'Together poorer than a rival');

  RandSeed := 1996;
  CheckCoder;
  CheckLookAhead(False);
  CheckLookAhead(True);
  CheckForesight;

  if GetTempPath(Length(TempPath), TempPath) = 0 then RaiseLastOSError;
  if GetTempFileName(TempPath, 'HLC', 0, TempFile) = 0 then RaiseLastOSError;
  try
    AssignFile(Data, TempFile);
    Rewrite(Data, 1);
    try
      Marker := 5;
      Turn.Mode := SavedCoop;
      Turn.Outcome := LanDraw;
      BlockWrite(Data, LanSaveTag, SizeOf(LanSaveTag));
      BlockWrite(Data, Marker, SizeOf(Marker));
      BlockWrite(Data, Turn, SizeOf(Turn));
      FinishLanSave(Data);
      OriginalSize := FileSize(Data);
      Require(CheckLanSave(Data), 'Intact LAN save envelope');
      Seek(Data, SizeOf(LanSaveTag));
      Marker := 8;
      BlockWrite(Data, Marker, SizeOf(Marker));
      Require(not CheckLanSave(Data), 'Changed payload rejected');
      Seek(Data, OriginalSize - 1);
      Truncate(Data);
      Require(not CheckLanSave(Data), 'Truncated save rejected');
    finally
      CloseFile(Data);
    end;
  finally
    Windows.DeleteFile(TempFile);
  end;
  WriteLn('LAN save envelope, victory rules and state coding passed.');
end;

procedure CheckExtremeSignedValues;
const
  Samples: array[0..5] of Integer = (0, -2147483647 - 1, 2147483647, -1, 1, -2147483647);
var
  Sender, Receiver: TLanCoder;
  Figures: TLanFigures;
  Tick: TLanTick;
  Body: AnsiString;
  I: Integer;
begin
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  try
    FillChar(Figures, SizeOf(Figures), 0);
    FillChar(Tick, SizeOf(Tick), 0);
    Figures.Count := 1;
    Figures.Items[0].Kind := 1;
    Sender.StartEncoding;
    for I := Low(Samples) to High(Samples) do
    begin
      Figures.Items[0].Value := Samples[I];
      Sender.CodeTick(@Figures, Tick);
    end;
    Body := Sender.FinishEncoding;
    Receiver.StartDecoding(Body);
    for I := Low(Samples) to High(Samples) do
    begin
      Require(Receiver.CodeTick(nil, Tick), 'Extreme signed tick decoded');
      Require((Receiver.Figures^.Count = 1) and (Receiver.Figures^.Items[0].Value = Samples[I]),
        'Extreme signed value preserved: ' + IntToStr(Samples[I]));
    end;
    Receiver.FinishDecoding;
  finally
    Receiver.Free;
    Sender.Free;
  end;
end;

procedure CheckLateGameGrowthAndSeeds;
var
  Sender, Receiver: TLanCoder;
  WorldStr: AnsiString;
  World: TLanWorld;
  Figures: TLanFigures;
  Tick: TLanTick;
  Report, Got: TLanReport;
  None: TLanWorld;
  Body: AnsiString;
  Mode, SavedSeed: Integer;
begin
  { Verify high absolute growth counts (> 10,000, i.e. 14+ game years) round-trip cleanly. }
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  FillChar(None, SizeOf(None), 0);
  FillChar(Figures, SizeOf(Figures), 0);
  FillChar(Tick, SizeOf(Tick), 0);
  FillChar(Report, SizeOf(Report), 0);
  try
    WorldStr := FirstWorld;
    SetDate(WorldStr);
    World := WorldIn(WorldStr, 25000);
    World.IslandSeed.Mode := 3;
    World.IslandSeed.PalmChance := 30;
    World.IslandSeed.TerrainSeed := 424242;
    World.IslandSeed.Rivers := 3;
    World.IslandSeed.Params[0] := 84;
    World.IslandSeed.Params[1] := 100;
    World.IslandSeed.Params[2] := 60;
    Report.HasWorld := True;
    Report.TickTime := 1600;
    Sender.StartEncoding;
    Sender.CodeTick(nil, Tick);
    Sender.CodeReport(Report, World, @Figures);
    Body := Sender.FinishEncoding;
    Receiver.StartDecoding(Body);
    Require(not Receiver.CodeTick(nil, Tick), 'No ticks in late-game baseline');
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;
    Require(Receiver.World.Growths = 25000, 'Absolute growths > 10000 preserved on fresh join');
    Require(Receiver.CopyWorld = WorldStr, 'Late-game unseeded fallback reproduces exact world');

    { Incremental growth delta from 25000 to 25005. }
    World := WorldIn(WorldStr, 25005);
    Sender.StartEncoding;
    Sender.CodeTick(nil, Tick);
    Sender.CodeReport(Report, World, @Figures);
    Body := Sender.FinishEncoding;
    Receiver.StartDecoding(Body);
    Require(not Receiver.CodeTick(nil, Tick), 'No ticks in incremental growth update');
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;
    Require(Receiver.World.Growths = 25005, 'Incremental growth delta applied above 10000');
  finally
    Receiver.Free;
    Sender.Free;
  end;

  { Verify seeded island reconstruction for all 3 generator modes and RandSeed preservation. }
  for Mode := 1 to 3 do
  begin
    Sender := TLanCoder.Create;
    Receiver := TLanCoder.Create;
    try
      WorldStr := FirstWorld;
      SetDate(WorldStr);
      World := WorldIn(WorldStr, 12);
      World.IslandSeed.Mode := Mode;
      World.IslandSeed.PalmChance := 25;
      World.IslandSeed.TerrainSeed := 1000 + Mode * 77;
      World.IslandSeed.Rivers := 2;
      case Mode of
        1:
          begin
            World.IslandSeed.Params[0] := 10;
            World.IslandSeed.Params[1] := 12;
            World.IslandSeed.Params[2] := 8;
            World.IslandSeed.Params[3] := 6;
            World.IslandSeed.Params[4] := 10;
            World.IslandSeed.Params[5] := 6;
          end;
        2:
          begin
            World.IslandSeed.Params[0] := 10;
            World.IslandSeed.Params[1] := 25;
          end;
        3:
          begin
            World.IslandSeed.Params[0] := 80;
            World.IslandSeed.Params[1] := 100;
            World.IslandSeed.Params[2] := 60;
          end;
      end;
      SavedSeed := 987654321;
      RandSeed := SavedSeed;
      Report.HasWorld := True;
      Report.TickTime := 1600;
      Sender.StartEncoding;
      Sender.CodeTick(nil, Tick);
      Sender.CodeReport(Report, World, @Figures);
      Body := Sender.FinishEncoding;
      Require(RandSeed = SavedSeed, 'Seeded encoding preserves RandSeed');
      Receiver.StartDecoding(Body);
      Require(not Receiver.CodeTick(nil, Tick), 'No ticks in seeded baseline');
      Receiver.CodeReport(Got, None, nil);
      Receiver.FinishDecoding;
      Require(RandSeed = SavedSeed, 'Seeded decoding preserves RandSeed');
      Require(Receiver.CopyWorld = WorldStr, 'Seeded mode ' + IntToStr(Mode) + ' round-trips exact world');
      Require(Receiver.World.Growths = 12, 'Seeded mode ' + IntToStr(Mode) + ' preserves growths');
    finally
      Receiver.Free;
      Sender.Free;
    end;
  end;
end;

procedure CheckActorRulesAndCalendar;
var
  Sender, Receiver: TLanCoder;
  WorldStr: AnsiString;
  World: TLanWorld;
  Figures: TLanFigures;
  Tick: TLanTick;
  Report, Got: TLanReport;
  None: TLanWorld;
  Body: AnsiString;
  Day, Month: Byte;
  Year: Word;
begin
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  FillChar(None, SizeOf(None), 0);
  FillChar(Figures, SizeOf(Figures), 0);
  FillChar(Tick, SizeOf(Tick), 0);
  FillChar(Report, SizeOf(Report), 0);
  try
    { Leap-year rollover: Feb 28 1996 -> Feb 29 1996 -> Mar 1 1996. }
    WorldStr := FirstWorld;
    PWord(@WorldStr[1])^ := 7;
    WorldStr[1 + LanHeaderDayAt] := Char(28);
    WorldStr[1 + LanHeaderMonthAt] := Char(2);
    PWord(@WorldStr[1 + LanHeaderYearAt])^ := 1996;
    World := WorldIn(WorldStr, 0);

    { Include Tennis (4), PowerPlant (26), SewagePlant (27), and FloatingValue (1). }
    Figures.Count := 4;
    Figures.Items[0].Slot := 50; Figures.Items[0].Kind := 1; Figures.Items[0].Value := 50;
    Figures.Items[0].Parts[fpTileX] := 10; Figures.Items[0].Parts[fpTileY] := 10;
    Figures.Items[0].Parts[fpState] := 0; Figures.Items[0].Parts[fpSprite] := 100;
    Figures.Items[1].Slot := 51; Figures.Items[1].Kind := 4; Figures.Items[1].Value := 50;
    Figures.Items[1].Parts[fpTileX] := 20; Figures.Items[1].Parts[fpTileY] := 20;
    Figures.Items[1].Parts[fpState] := 0; Figures.Items[1].Parts[fpSprite] := 24;
    Figures.Items[2].Slot := 52; Figures.Items[2].Kind := 26; Figures.Items[2].Value := 20;
    Figures.Items[2].Parts[fpTileX] := 30; Figures.Items[2].Parts[fpTileY] := 30;
    Figures.Items[2].Parts[fpState] := 6; Figures.Items[2].Parts[fpSprite] := 233;
    Figures.Items[3].Slot := 53; Figures.Items[3].Kind := 27; Figures.Items[3].Value := 20;
    Figures.Items[3].Parts[fpTileX] := 40; Figures.Items[3].Parts[fpTileY] := 40;
    Figures.Items[3].Parts[fpState] := 4; Figures.Items[3].Parts[fpSprite] := 241;

    Report.HasWorld := True;
    Report.TickTime := 1600;
    Report.Clock.DayLength := 24;
    Report.Clock.SeaTicks := NoSea;
    Sender.StartEncoding;
    Sender.CodeTick(nil, Tick);
    Sender.CodeReport(Report, World, @Figures);
    Body := Sender.FinishEncoding;
    Receiver.StartDecoding(Body);
    Require(not Receiver.CodeTick(nil, Tick), 'Baseline tick list empty');
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;

    { Foresee one tick: PowerPlant (26) advances to counter 7 with (-11, -13) offset; Tennis (4) advances sprite. }
    Receiver.Foresee;
    Require(Receiver.Figures^.Items[1].Parts[fpSprite] = ((1 + 20 + 20) mod 10) + 24,
      'Tennis (kind 4) sprite rule exact');
    Require((Receiver.Figures^.Items[2].Parts[fpSprite] = 234) and
      (Receiver.Figures^.Items[2].Parts[fpPixelX] = -11) and
      (Receiver.Figures^.Items[2].Parts[fpPixelY] = -13), 'PowerPlant (kind 26) sprite and offset rule exact');
    Require(Receiver.Figures^.Items[3].Parts[fpSprite] = 241, 'SewagePlant (kind 27) sprite rule exact');
    Require(Receiver.Figures^.Items[0].Parts[fpSprite] = 100, 'FloatingValue (kind 1) not mistaken for Tennis');
    Receiver.ForgetForeseen;

    { Two NewDay ticks advance header Feb 28 1996 -> Feb 29 1996 -> Mar 1 1996. }
    Tick.NewDay := True;
    Sender.StartEncoding;
    Sender.CodeTick(@Figures, Tick);
    Sender.CodeTick(@Figures, Tick);
    Sender.CodeTick(nil, Tick);
    Report.HasWorld := False;
    Sender.CodeReport(Report, None, @Figures);
    Body := Sender.FinishEncoding;
    Receiver.StartDecoding(Body);
    Require(Receiver.CodeTick(nil, Tick) and Tick.NewDay, 'First NewDay received');
    Require(Receiver.CodeTick(nil, Tick) and Tick.NewDay, 'Second NewDay received');
    Require(not Receiver.CodeTick(nil, Tick), 'Tick list ends');
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;
    Day := Ord(Receiver.World.Header[LanHeaderDayAt]);
    Month := Ord(Receiver.World.Header[LanHeaderMonthAt]);
    Year := PWord(Receiver.World.Header + LanHeaderYearAt)^;
    Require((Day = 1) and (Month = 3) and (Year = 1996), 'Calendar auto-advance handles leap day Feb 29 1996');
  finally
    Receiver.Free;
    Sender.Free;
  end;
end;

procedure CheckStatefulDamagedAndAllocBounds;
var
  Sender, Receiver, Victim: TLanCoder;
  WorldStr, BaseBody, IncBody, Mutated: AnsiString;
  Figures: TLanFigures;
  Tick: TLanTick;
  Report, Got: TLanReport;
  None: TLanWorld;
  I, J: Integer;
begin
  { Exercise encoder buffer growth across 4K/8K boundaries with extreme values. }
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  FillChar(None, SizeOf(None), 0);
  FillChar(Figures, SizeOf(Figures), 0);
  FillChar(Tick, SizeOf(Tick), 0);
  FillChar(Report, SizeOf(Report), 0);
  try
    WorldStr := FirstWorld;
    SetDate(WorldStr);
    Figures.Count := 1;
    Figures.Items[0].Slot := 50;
    Figures.Items[0].Kind := 1;
    Report.HasWorld := True;
    Report.TickTime := 1600;
    Sender.StartEncoding;
    Sender.CodeTick(nil, Tick);
    Sender.CodeReport(Report, WorldIn(WorldStr, 0), @Figures);
    BaseBody := Sender.FinishEncoding;

    { Encode 600 ticks of alternating MinInt / MaxInt values to cross multiple output buffer doublings. }
    Sender.StartEncoding;
    for I := 0 to 599 do
    begin
      if Odd(I) then Figures.Items[0].Value := -2147483647 - 1
      else Figures.Items[0].Value := 2147483647;
      Figures.Items[0].Parts[fpTileX] := I and 255;
      Sender.CodeTick(@Figures, Tick);
    end;
    Sender.CodeTick(nil, Tick);
    Report.HasWorld := False;
    Sender.CodeReport(Report, None, @Figures);
    IncBody := Sender.FinishEncoding;

    Receiver.StartDecoding(BaseBody);
    while Receiver.CodeTick(nil, Tick) do;
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;
    Receiver.StartDecoding(IncBody);
    for I := 0 to 599 do
    begin
      Require(Receiver.CodeTick(nil, Tick), 'Alloc-boundary tick decoded');
      if Odd(I) then Require(Receiver.Figures^.Items[0].Value = -2147483647 - 1, 'MinInt preserved')
      else Require(Receiver.Figures^.Items[0].Value = 2147483647, 'MaxInt preserved');
    end;
    Require(not Receiver.CodeTick(nil, Tick), 'Alloc-boundary tick list ended');
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;

    { Stateful malformed-stream fuzzing: decode valid baseline, then corrupt incremental packet. }
    for I := 1 to 60 do
    begin
      Victim := TLanCoder.Create;
      try
        Victim.StartDecoding(BaseBody);
        while Victim.CodeTick(nil, Tick) do;
        Victim.CodeReport(Got, None, nil);
        Victim.FinishDecoding;
        Mutated := IncBody;
        for J := 1 to 1 + Random(6) do
          if Mutated <> '' then Mutated[1 + Random(Length(Mutated))] := Char(Random(256));
        if (Mutated <> '') and (Random(2) = 0) then SetLength(Mutated, Random(Length(Mutated)));
        try
          Victim.StartDecoding(Mutated);
          J := 0;
          while (J < 2000) and Victim.CodeTick(nil, Tick) do
          begin
            Require((Victim.Figures^.Count >= 0) and (Victim.Figures^.Count <= LastLanSlot + 1),
              'Stateful damaged figure bounds');
            Inc(J);
          end;
          Victim.CodeReport(Got, None, nil);
          Victim.FinishDecoding;
        except
          on ELanData do;
        end;
      finally
        Victim.Free;
      end;
    end;
  finally
    Receiver.Free;
    Sender.Free;
  end;
end;

procedure CheckWorldHash;
var
  Sender, Receiver: TLanCoder;
  BaseWorld, Mutated: AnsiString;
  None: TLanWorld;
  Figures: TLanFigures;
  Tick: TLanTick;
  Report, Got: TLanReport;
  BaseHash: LongWord;

  procedure EncodeDecode(const WorldStr: AnsiString; Growths: Integer);
  var
    Body: AnsiString;
  begin
    Report.HasWorld := True;
    Sender.StartEncoding;
    Sender.CodeTick(nil, Tick);
    Sender.CodeReport(Report, WorldIn(WorldStr, Growths), @Figures);
    Body := Sender.FinishEncoding;
    Receiver.StartDecoding(Body);
    while Receiver.CodeTick(nil, Tick) do;
    Receiver.CodeReport(Got, None, nil);
    Receiver.FinishDecoding;
  end;

begin
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  FillChar(None, SizeOf(None), 0);
  FillChar(Figures, SizeOf(Figures), 0);
  FillChar(Tick, SizeOf(Tick), 0);
  FillChar(Report, SizeOf(Report), 0);
  try
    BaseWorld := FirstWorld;
    SetDate(BaseWorld);
    EncodeDecode(BaseWorld, 10);
    BaseHash := Sender.WorldHash;
    Require((BaseHash = Receiver.WorldHash) and (Sender.World.Number = Receiver.World.Number),
      'Initial world hash agrees');

    { Mutating header, map, list tail, or palm growths must change WorldHash. }
    Mutated := BaseWorld;
    Mutated[1 + LanHeaderDayAt] := Char(Ord(Mutated[1 + LanHeaderDayAt]) xor 1);
    EncodeDecode(Mutated, 10);
    Require((Sender.WorldHash = Receiver.WorldHash) and (Sender.WorldHash <> BaseHash), 'Header mutation changes hash');
    BaseHash := Sender.WorldHash;

    Mutated[1 + MapAt + 1234] := Char(Ord(Mutated[1 + MapAt + 1234]) xor 1);
    EncodeDecode(Mutated, 10);
    Require((Sender.WorldHash = Receiver.WorldHash) and (Sender.WorldHash <> BaseHash), 'Map mutation changes hash');
    BaseHash := Sender.WorldHash;

    if Length(Mutated) > ListsAt then
    begin
      Mutated[Length(Mutated)] := Char(Ord(Mutated[Length(Mutated)]) xor 1);
      EncodeDecode(Mutated, 10);
      Require((Sender.WorldHash = Receiver.WorldHash) and (Sender.WorldHash <> BaseHash), 'List mutation changes hash');
      BaseHash := Sender.WorldHash;
    end;

    EncodeDecode(Mutated, 11);
    Require((Sender.WorldHash = Receiver.WorldHash) and (Sender.WorldHash <> BaseHash), 'Growth mutation changes hash');
  finally
    Receiver.Free;
    Sender.Free;
  end;
end;

begin
  try
    CheckExtremeSignedValues;
    CheckLateGameGrowthAndSeeds;
    CheckActorRulesAndCalendar;
    CheckStatefulDamagedAndAllocBounds;
    CheckWorldHash;
    CheckAll;
  except
    on E: Exception do
    begin
      WriteLn('LAN state check failed: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
