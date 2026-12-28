program LANREAD;
{ Decodes a host's state messages for wire.py. Reads a size and that many bytes from standard input, or -1 and the header
  of a new match before a new connection. Answers each message with a TReply and the world. A size of -1 means a damaged
  message. }

{$APPTYPE CONSOLE}

uses Windows, SysUtils, LANCODE;

const
  MaxStateBytes = 1024 * 1024;
  MaxTicks = 2000;
  TurnMask = 127;

type
  TReply = packed record
    Bytes, Turn, Figures: LongInt; { of the world, the guest's turn, and how many figures there are }
    Ticks, Sounds: LongInt; { in this message }
    Ping: LongInt; { in tenths of a millisecond, or 0 }
  end;

var
  Coder: TLanCoder;
  CoderBroken: Boolean;
  Reply: TReply;

function ReadExactly(var Buffer; Bytes: DWORD): Boolean;
var
  At: PChar;
  Got: DWORD;
begin
  At := @Buffer;
  Result := False;
  while Bytes > 0 do
  begin
    if not ReadFile(GetStdHandle(STD_INPUT_HANDLE), At^, Bytes, Got, nil) or (Got = 0) then Exit;
    Inc(At, Got);
    Dec(Bytes, Got);
  end;
  Result := True;
end;

procedure WriteExactly(const Buffer; Bytes: DWORD);
var
  At: PChar;
  Done: DWORD;
begin
  At := @Buffer;
  while Bytes > 0 do
  begin
    if not WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), At^, Bytes, Done, nil) then RaiseLastOSError;
    Inc(At, Done);
    Dec(Bytes, Done);
  end;
end;

procedure Decode(const Body: AnsiString);
var
  Tick: TLanTick;
  Report: TLanReport;
  World: TLanWorld;
begin
  FillChar(Reply, SizeOf(Reply), 0);
  FillChar(World, SizeOf(World), 0);
  if CoderBroken then raise ELanData.Create('Decoder requires reset');
  Coder.StartDecoding(Body);
  while Coder.CodeTick(nil, Tick) do
  begin
    if Reply.Ticks = MaxTicks then raise ELanData.Create('Too many ticks');
    Inc(Reply.Ticks);
    Inc(Reply.Sounds, Tick.SoundCount);
  end;
  Coder.CodeReport(Report, World, nil);
  Coder.FinishDecoding;
  if not Coder.HasWorld or (Report.Turn < 0) or (Report.Turn > TurnMask) or
    (Report.Answered < 0) or (Report.Ping < 0) then raise ELanData.Create('Invalid state report');
  Reply.Bytes := Coder.WorldBytes;
  Reply.Turn := Report.Turn;
  Reply.Figures := Coder.Figures^.Count;
  Reply.Ping := Report.Ping;
end;

var
  Size: LongInt;
  Body: AnsiString;
  Start: array[0..LanHeaderBytes - 1] of Char;
begin
  Coder := TLanCoder.Create;
  CoderBroken := False;
  while ReadExactly(Size, SizeOf(Size)) do
    if Size = -1 then
    begin
      if not ReadExactly(Start, SizeOf(Start)) then Break;
      Coder.Free;
      Coder := TLanCoder.Create;
      Coder.KnowStart(Start);
      CoderBroken := False;
    end
    else if (Size < 0) or (Size > MaxStateBytes) then
    begin
      CoderBroken := True;
      FillChar(Reply, SizeOf(Reply), 0);
      Reply.Bytes := -1;
      WriteExactly(Reply, SizeOf(Reply));
      Break;
    end
    else
    begin
      SetLength(Body, Size);
      if (Size > 0) and not ReadExactly(Body[1], Size) then Break;
      try
        Decode(Body);
      except
        on ELanData do
        begin
          CoderBroken := True;
          Reply.Bytes := -1;
        end;
      end;
      WriteExactly(Reply, SizeOf(Reply));
      if Reply.Bytes > 0 then WriteExactly(PChar(Coder.CopyWorld)^, Reply.Bytes);
    end;
end.
