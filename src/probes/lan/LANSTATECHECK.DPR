program LANSTATECHECK;

{$APPTYPE CONSOLE}

uses Windows, SysUtils, LANSTATE;

procedure Require(Condition: Boolean; const Description: string);
begin
  if not Condition then raise Exception.Create(Description);
end;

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
  WriteLn('LAN save envelope and victory rules passed.');
end.
