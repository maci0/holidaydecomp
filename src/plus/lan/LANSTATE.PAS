unit LANSTATE;

interface

const
  LanSaveTag: array[1..6] of Char = ('H', 'I', 'L', 'A', 'N', '1');
  LanInProgress = 0;
  LanHostWon = 1;
  LanGuestWon = 2;
  LanDraw = 3;
  LanCoopWon = 1;
  LanCoopLost = 2;
  SavedVersus = 1;
  SavedCoop = 3; { games with turns had 2 for the guest's turn }

type
  TLanSavedTurn = packed record
    Mode, Outcome: Byte;
  end;

function DecideLanOutcome(Year: Word; FirstWorth, SecondWorth, LoanLimit,
  FirstPreviousTotal, SecondPreviousTotal: LongInt): Byte;
{ Together the players win if no rival is richer at the end. }
function DecideCoopOutcome(Year: Word; Worth, RichestRival, LoanLimit, PreviousTotal: LongInt): Byte;
function CheckLanSave(var Data: file): Boolean;
procedure FinishLanSave(var Data: file);

implementation

uses SysUtils;

const
  FirstVictoryYear = 2056;
  MaxSaveBytes = 64 * 1024 * 1024;
  FnvOffsetBasis = $811C9DC5;
  FnvPrime = $01000193;

function DecideLanOutcome(Year: Word; FirstWorth, SecondWorth, LoanLimit,
  FirstPreviousTotal, SecondPreviousTotal: LongInt): Byte;
var
  FirstBankrupt, SecondBankrupt: Boolean;
begin
  if Year >= FirstVictoryYear then
    if FirstWorth > SecondWorth then Result := LanHostWon
    else if SecondWorth > FirstWorth then Result := LanGuestWon
    else Result := LanDraw
  else
  begin
    FirstBankrupt := (FirstWorth < -LoanLimit) and (FirstPreviousTotal < 0);
    SecondBankrupt := (SecondWorth < -LoanLimit) and (SecondPreviousTotal < 0);
    if FirstBankrupt and SecondBankrupt then Result := LanDraw
    else if FirstBankrupt then Result := LanGuestWon
    else if SecondBankrupt then Result := LanHostWon
    else Result := LanInProgress;
  end;
end;

function DecideCoopOutcome(Year: Word; Worth, RichestRival, LoanLimit, PreviousTotal: LongInt): Byte;
begin
  if (Worth < -LoanLimit) and (PreviousTotal < 0) then Result := LanCoopLost
  else if Year < FirstVictoryYear then Result := LanInProgress
  else if Worth >= RichestRival then Result := LanCoopWon
  else Result := LanCoopLost;
end;

{$Q-}
function SaveChecksum(var Data: file; Bytes: LongInt): LongWord;
var
  Chunk: array[0..16383] of Byte;
  Count, I: Integer;
begin
  Seek(Data, 0);
  Result := FnvOffsetBasis;
  while Bytes > 0 do
  begin
    Count := SizeOf(Chunk);
    if Bytes < Count then Count := Bytes;
    BlockRead(Data, Chunk, Count);
    for I := 0 to Count - 1 do Result := (Result xor Chunk[I]) * FnvPrime;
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
  if (Turn.Mode < SavedVersus) or (Turn.Mode > SavedCoop) or (Turn.Outcome > LanDraw) then Exit;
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
