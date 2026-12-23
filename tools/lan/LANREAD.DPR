program LANREAD;
{ Decodes a host's state messages for wire.py. Reads a size and that many bytes from standard input, or -1 before a new
  connection. Answers each message with the size of the world, the guest's turn, the number of figures and the world.
  A size of -1 means a damaged message. }

{$APPTYPE CONSOLE}

uses Windows, SysUtils, LANCODE;

type
  TReply = packed record
    Bytes, Turn, Figures: LongInt;
  end;

var
  Coder: TLanCoder;
  World: AnsiString;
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

{ In the order of LANPLAY.DecodeState. }
procedure Decode(const Body: AnsiString);
var
  NewWorld: AnsiString;
  Figures: TLanFigures;
begin
  Coder.StartDecoding(Body);
  if Coder.Flag(LanHasTurn, False) then Reply.Turn := Coder.Serial(0);
  if Coder.Flag(LanHasWorld, False) then
  begin
    Coder.CodeWorld(NewWorld, World);
    World := NewWorld;
  end;
  if World = '' then raise ELanData.Create('No world');
  while Coder.Flag(LanHasFigures, False) do
  begin
    Coder.CodeFigures(Figures, World, Coder.Flag(LanFiguresTicked, False));
    Reply.Figures := Length(Figures);
  end;
  Coder.FinishDecoding;
  Reply.Bytes := Length(World);
end;

var
  Size: LongInt;
  Body: AnsiString;
begin
  Coder := TLanCoder.Create;
  while ReadExactly(Size, SizeOf(Size)) do
    if Size < 0 then
    begin
      Coder.Free;
      Coder := TLanCoder.Create;
      World := '';
      FillChar(Reply, SizeOf(Reply), 0);
    end
    else
    begin
      SetLength(Body, Size);
      if (Size > 0) and not ReadExactly(Body[1], Size) then Break;
      try
        Decode(Body);
      except
        on ELanData do Reply.Bytes := -1;
      end;
      WriteExactly(Reply, SizeOf(Reply));
      if Reply.Bytes > 0 then WriteExactly(World[1], Reply.Bytes);
    end;
end.
