unit FETCH;
{ Downloads one file with the system's own HTTPS. }

interface

type
  { Total is 0 if the server does not say. False stops the download. }
  TFetchProgress = function(Done, Total: Int64): Boolean of object;

{ Writes to Target.part, which replaces Target when complete, so Target is never half a file. Continues where a lost
  connection stopped. Raises Exception on failure and EAbort if stopped. }
procedure Download(const Url, Target: string; Progress: TFetchProgress);

implementation

uses Windows, SysUtils, Classes, WinInet, GAMES;

type
  ELost = class(Exception);

procedure Download(const Url, Target: string; Progress: TFetchProgress);
const
  TimeoutMs = 20000;
  MaxFailures = 5; { in a row }
  RetryMs = 2000;
  SpareBytes = 16 * 1024 * 1024;
var
  Session, Request: HINTERNET;
  Buffer: array[0..65535] of Char;
  Count, Timeout, Until_: DWORD;
  Done, Total, Free, Whole, Before: Int64;
  Output: TFileStream;
  Part, Range, Status: string;
  Failures: Integer;

  procedure Need(Success: Boolean);
  var
    Code: DWORD;
  begin
    if Success then Exit;
    Code := GetLastError;
    raise ELost.CreateFmt(Local('The download failed (error %d). Check the internet connection.',
      'Der Download ist fehlgeschlagen (Fehler %d). Pr'#252'fen Sie die Internetverbindung.'), [Code]);
  end;

  function Header(Query: DWORD): string;
  var
    Bytes, Index: DWORD;
  begin
    Bytes := SizeOf(Buffer);
    Index := 0;
    if HttpQueryInfo(Request, Query, @Buffer, Bytes, Index) then SetString(Result, Buffer, Bytes) else Result := '';
  end;

  procedure Fetch;
  begin
    Range := '';
    if Done > 0 then Range := 'Range: bytes=' + IntToStr(Done) + '-'#13#10;
    Request := InternetOpenUrl(Session, PChar(Url), PChar(Range), Length(Range), INTERNET_FLAG_NO_CACHE_WRITE or
      INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_COOKIES or INTERNET_FLAG_NO_UI, 0);
    Need(Request <> nil);
    try
      Status := Header(HTTP_QUERY_STATUS_CODE);
      if Status = '200' then
      begin
        Done := 0;
        Output.Size := 0;
        Total := StrToInt64Def(Header(HTTP_QUERY_CONTENT_LENGTH), 0);
        if GetDiskFreeSpaceEx(PChar(ExtractFileDir(ExpandFileName(Part))), Free, Whole, nil) and (Free < Total + SpareBytes) then
          raise Exception.CreateFmt(Local('The download needs %d MB of free space.',
            'Der Download braucht %d MB freien Speicher.'),
            [(Total + SpareBytes) div (1024 * 1024)]);
      end
      else if (Status <> '206') or (Done = 0) then
        if (Status = '') or (Status[1] = '5') then
          raise ELost.Create(Local('The server does not answer. Try again later.',
            'Der Server antwortet nicht. Versuchen Sie es sp'#228'ter noch einmal.'))
        else raise Exception.Create(Local('The download is not available', 'Der Download ist nicht verf'#252'gbar') +
          ' (HTTP ' + Status + ').');
      Output.Position := Done;
      repeat
        if not Progress(Done, Total) then Abort;
        Need(InternetReadFile(Request, @Buffer, SizeOf(Buffer), Count));
        Output.WriteBuffer(Buffer, Count);
        Inc(Done, Count);
      until Count = 0;
      if (Total > 0) and (Done < Total) then
        raise ELost.Create(Local('The download stopped early. Try again.',
          'Der Download brach ab. Versuchen Sie es noch einmal.'));
      if (Total > 0) and (Done > Total) then
        raise Exception.Create(Local('The download is damaged. Try again.',
          'Der Download ist besch'#228'digt. Versuchen Sie es noch einmal.'));
    finally
      InternetCloseHandle(Request);
    end;
  end;

begin
  Part := Target + '.part';
  Session := InternetOpen('HolidayLauncher', INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  Need(Session <> nil);
  try
    Timeout := TimeoutMs;
    InternetSetOption(Session, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(Session, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
    Done := 0;
    Total := 0;
    try
      Output := TFileStream.Create(Part, fmCreate);
      try
        Failures := 0;
        while True do
        begin
          Before := Done;
          try
            Fetch;
            Break;
          except
            on ELost do
            begin
              if Done > Before then Failures := 0;
              Inc(Failures);
              { Without a first answer the computer is offline or the address is wrong. }
              if (Done = 0) or (Failures >= MaxFailures) then raise;
            end;
          end;
          Until_ := GetTickCount + RetryMs;
          while Integer(Until_ - GetTickCount) > 0 do
          begin
            if not Progress(Done, Total) then Abort;
            Sleep(50);
          end;
        end;
      finally
        Output.Free;
      end;
      if not MoveFileEx(PChar(Part), PChar(Target), MOVEFILE_REPLACE_EXISTING) then
        raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + Target);
    except
      SysUtils.DeleteFile(Part);
      raise;
    end;
  finally
    InternetCloseHandle(Session);
  end;
end;

end.
