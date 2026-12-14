unit LANSTATE;

interface

const
  LanSaveTag: array[1..6] of Char = ('H', 'I', 'L', 'A', 'N', '1');
  LanInProgress = 0;
  LanDraw = 3;

type
  TLanSavedTurn = packed record
    Company, Outcome: Byte;
  end;

function DecideLanOutcome(Year: Word; FirstWorth, SecondWorth, LoanLimit,
  FirstPreviousTotal, SecondPreviousTotal: LongInt): Byte;
function CheckLanSave(var Data: file): Boolean;
procedure FinishLanSave(var Data: file);

implementation

uses SysUtils;

const
  FirstVictoryYear = 2056;
  MaxSaveBytes = 64 * 1024 * 1024;

function DecideLanOutcome(Year: Word; FirstWorth, SecondWorth, LoanLimit,
  FirstPreviousTotal, SecondPreviousTotal: LongInt): Byte;
var
  FirstBankrupt, SecondBankrupt: Boolean;
begin
  if Year >= FirstVictoryYear then
    if FirstWorth > SecondWorth then Result := 1
    else if SecondWorth > FirstWorth then Result := 2
    else Result := LanDraw
  else
  begin
    FirstBankrupt := (FirstWorth < -LoanLimit) and (FirstPreviousTotal < 0);
    SecondBankrupt := (SecondWorth < -LoanLimit) and (SecondPreviousTotal < 0);
    if FirstBankrupt and SecondBankrupt then Result := LanDraw
    else if FirstBankrupt then Result := 2
    else if SecondBankrupt then Result := 1
    else Result := LanInProgress;
  end;
end;

{$Q-}
function SaveChecksum(var Data: file; Bytes: LongInt): LongWord;
var
  Chunk: array[0..16383] of Byte;
  Count, I: Integer;
begin
  Seek(Data, 0);
  Result := $811C9DC5;
  while Bytes > 0 do
  begin
    Count := SizeOf(Chunk);
    if Bytes < Count then Count := Bytes;
    BlockRead(Data, Chunk, Count);
    for I := 0 to Count - 1 do Result := (Result xor Chunk[I]) * $01000193;
    Dec(Bytes, Count);
  end;
end;

function CheckLanSave(var Data: file): Boolean;
var
  Header: array[1..SizeOf(LanSaveTag)] of Char;
  Turn: TLanSavedTurn;
  Size: LongInt;
  SavedChecksum, ActualChecksum: LongWord;
begin
  Result := False;
  Size := FileSize(Data);
  if (Size <= SizeOf(Header) + SizeOf(Turn) + SizeOf(SavedChecksum)) or (Size > MaxSaveBytes) then Exit;
  Seek(Data, 0);
  BlockRead(Data, Header, SizeOf(Header));
  if not CompareMem(@Header, @LanSaveTag, SizeOf(Header)) then Exit;
  Seek(Data, Size - SizeOf(Turn) - SizeOf(SavedChecksum));
  BlockRead(Data, Turn, SizeOf(Turn));
  BlockRead(Data, SavedChecksum, SizeOf(SavedChecksum));
  if (Turn.Company < 1) or (Turn.Company > 2) or (Turn.Outcome > LanDraw) then Exit;
  ActualChecksum := SaveChecksum(Data, Size - SizeOf(SavedChecksum));
  Seek(Data, 0);
  Result := ActualChecksum = SavedChecksum;
end;

procedure FinishLanSave(var Data: file);
var
  Checksum: LongWord;
begin
  Checksum := SaveChecksum(Data, FileSize(Data));
  BlockWrite(Data, Checksum, SizeOf(Checksum));
end;

end.
