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
  Result := StringOfChar(#0, ListsAt + Counts[llPlacements] * 8 + (Counts[llFirst] + Counts[llSecond]) * 15 +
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
    Insert(StringOfChar(Char(Random(256)), I * Bytes[Changed]), World, At + Random(Counts[Changed] + 1) * Bytes[Changed]);
    Inc(Counts[Changed], I);
  end;
  Move(Counts, World[1 + CountsAt], SizeOf(Counts));
end;

{ Figures come, go, change kind, walk regular steps and sometimes jump. }
procedure ChangeFigures(var Figures: TLanFigures);
var
  Old: TLanFigures;
  Slot, I, Count: Integer;
  Part: TLanFigurePart;
begin
  Old := Figures;
  Figures := nil;
  SetLength(Figures, LastLanSlot + 1);
  Count := 0;
  I := 0;
  for Slot := 0 to LastLanSlot do
  begin
    if (I < Length(Old)) and (Old[I].Slot = Slot) then
    begin
      Figures[Count] := Old[I];
      Inc(I);
      if Random(100) = 0 then Continue;
      with Figures[Count] do
      begin
        Value := (Value + 1) mod 8;
        Inc(Parts[fpPixelX], Parts[fpSelector]);
        if Random(50) = 0 then Kind := Random(LastLanKind + 1);
        if Random(50) = 0 then SkipOcclusion := SkipOcclusion xor 1;
        if Random(30) = 0 then Value := Random(MaxInt) - Random(MaxInt);
        if Random(20) = 0 then Parts[TLanFigurePart(Random(9))] := SmallInt(Random(65536));
      end;
      Inc(Count);
    end
    else if Random(1200) = 0 then
    begin
      Figures[Count].Slot := Slot;
      Figures[Count].Kind := Random(LastLanKind + 1);
      for Part := Low(Part) to High(Part) do Figures[Count].Parts[Part] := Random(8);
      Inc(Count);
    end;
  end;
  SetLength(Figures, Count);
end;

{ Damaged messages may decode to something, but must only fail with ELanData. }
procedure CheckDamaged(Body: AnsiString; const Baseline: AnsiString);
var
  Victim: TLanCoder;
  World: AnsiString;
  Figures: TLanFigures;
  I: Integer;
begin
  for I := 0 to Random(4) do if Body <> '' then Body[1 + Random(Length(Body))] := Char(Random(256));
  if (Body <> '') and (Random(2) = 0) then SetLength(Body, Random(Length(Body)));
  Victim := TLanCoder.Create;
  try
    try
      Victim.StartDecoding(Body);
      Victim.CodeWorld(World, Baseline);
      Require((Length(World) >= ListsAt) and (PChar(World)[Length(World)] = #0), 'No write past the world');
      for I := 1 to 5 do
      begin
        Victim.CodeFigures(Figures, World, Odd(I));
        Require(Length(Figures) <= 2 * (LastLanSlot + 1), 'Figures stay inside the limits');
      end;
      Victim.FinishDecoding;
    except
      on ELanData do;
    end;
  finally
    Victim.Free;
  end;
end;

{ One coder pair carries many messages, as a connection does. }
procedure CheckCoder;
var
  Round, I, Steps, Count: Integer;
  World, Baseline, GuestBaseline, Decoded, Body: AnsiString;
  Sender, Receiver: TLanCoder;
  Ticks: array[1..4] of TLanFigures;
  Figures, Got: TLanFigures;
begin
  Sender := TLanCoder.Create;
  Receiver := TLanCoder.Create;
  try
    World := FirstWorld;
    for Round := 1 to 400 do
    begin
      Sender.StartEncoding;
      Sender.Serial(Round * 5000000);
      Sender.CodeWorld(World, Baseline);
      Steps := Random(5);
      for I := 1 to Steps do
      begin
        ChangeFigures(Figures);
        Ticks[I] := Copy(Figures);
        Sender.CodeFigures(Ticks[I], World, Sender.Flag(LanFiguresTicked, I < 4));
      end;
      Body := Sender.FinishEncoding;

      Receiver.StartDecoding(Body);
      Require(Receiver.Serial(0) = Round * 5000000, 'The turn arrives');
      Decoded := '';
      Receiver.CodeWorld(Decoded, GuestBaseline);
      Require(Decoded = World, 'The world arrives');
      if Baseline <> '' then
      begin
        Count := 0;
        for I := 0 to LanCells * 7 - 1 do
          if World[1 + MapAt + I] <> Baseline[1 + MapAt + I] then
            Inc(Count);
        Require((Count = 0) = (Receiver.ChangedCellCount = 0), 'Changed cells are listed');
      end;
      for I := 1 to Steps do
      begin
        Receiver.CodeFigures(Got, Decoded, Receiver.Flag(LanFiguresTicked, False));
        Require(SameLanFigures(Got, Ticks[I]), 'The figures arrive');
      end;
      Receiver.FinishDecoding;
      CheckDamaged(Body, GuestBaseline);
      Baseline := World;
      GuestBaseline := Decoded;
      if Round mod 4 <> 0 then ChangeWorld(World);
    end;

    { Bytes after the end mean that the sides disagree. }
    Sender.StartEncoding;
    Sender.Serial(1);
    Body := Sender.FinishEncoding + StringOfChar(#1, 8);
    Receiver.StartDecoding(Body);
    Receiver.Serial(0);
    try
      Receiver.FinishDecoding;
      Require(False, 'Extra bytes rejected');
    except
      on ELanData do;
    end;
  finally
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

  RandSeed := 1996;
  CheckCoder;

  if GetTempPath(Length(TempPath), TempPath) = 0 then RaiseLastOSError;
  if GetTempFileName(TempPath, 'HLC', 0, TempFile) = 0 then RaiseLastOSError;
  try
    AssignFile(Data, TempFile);
    Rewrite(Data, 1);
    try
      Marker := 5;
      Turn.Company := 2;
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

begin
  try
    CheckAll;
  except
    on E: Exception do
    begin
      WriteLn('LAN state check failed: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
