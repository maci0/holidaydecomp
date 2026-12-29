unit FETCH;
{ Downloads one file with the system's own HTTPS. }

interface

uses Windows;

type
  { Total is 0 if the server does not say. False stops the download. }
  TFetchProgress = function(Done, Total: Int64): Boolean of object;
  { Lets another thread interrupt blocking WinINet calls immediately on cancel. }
  TFetchCancel = class
  private
    FLock: TRTLCriticalSection;
    FCancelled: Boolean;
    FSession, FRequest: Pointer;
    procedure SetSession(Handle: Pointer);
    procedure SetRequest(Handle: Pointer);
    procedure CloseSession;
    procedure CloseRequest;
    function IsCancelled: Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AbortNow;
  end;

{ Writes to Target.part, which replaces Target when complete, so Target is never half a file. Continues where a lost
  connection stopped. Raises Exception on failure and EAbort if stopped. }
procedure Download(const Url, Target: string; Progress: TFetchProgress; Cancel: TFetchCancel = nil);

implementation

uses SysUtils, Classes, WinInet, GAMES;

type
  ELost = class(Exception);
  ERangeReset = class(Exception);

constructor TFetchCancel.Create;
begin
  inherited Create;
  InitializeCriticalSection(FLock);
end;

destructor TFetchCancel.Destroy;
begin
  DeleteCriticalSection(FLock);
  inherited Destroy;
end;

procedure TFetchCancel.SetSession(Handle: Pointer);
var
  Drop: Boolean;
begin
  EnterCriticalSection(FLock);
  try
    Drop := FCancelled and (Handle <> nil);
    if not Drop then FSession := Handle;
  finally
    LeaveCriticalSection(FLock);
  end;
  if Drop then
  begin
    InternetCloseHandle(Handle);
    Abort;
  end;
end;

procedure TFetchCancel.SetRequest(Handle: Pointer);
var
  Drop: Boolean;
begin
  EnterCriticalSection(FLock);
  try
    Drop := FCancelled and (Handle <> nil);
    if not Drop then FRequest := Handle;
  finally
    LeaveCriticalSection(FLock);
  end;
  if Drop then
  begin
    InternetCloseHandle(Handle);
    Abort;
  end;
end;

procedure TFetchCancel.CloseRequest;
var
  Req: Pointer;
begin
  EnterCriticalSection(FLock);
  try
    Req := FRequest;
    FRequest := nil;
  finally
    LeaveCriticalSection(FLock);
  end;
  if Req <> nil then InternetCloseHandle(Req);
end;

procedure TFetchCancel.CloseSession;
var
  Sess: Pointer;
begin
  EnterCriticalSection(FLock);
  try
    Sess := FSession;
    FSession := nil;
  finally
    LeaveCriticalSection(FLock);
  end;
  if Sess <> nil then InternetCloseHandle(Sess);
end;

function TFetchCancel.IsCancelled: Boolean;
begin
  EnterCriticalSection(FLock);
  try
    Result := FCancelled;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

procedure TFetchCancel.AbortNow;
var
  Req, Sess: Pointer;
begin
  EnterCriticalSection(FLock);
  try
    FCancelled := True;
    Req := FRequest;
    Sess := FSession;
    FRequest := nil;
    FSession := nil;
  finally
    LeaveCriticalSection(FLock);
  end;
  if Req <> nil then InternetCloseHandle(Req);
  if Sess <> nil then InternetCloseHandle(Sess);
end;

function FetchErrorText(Code: DWORD): string;
const
  InternetErrTimeout = 12002;
  InternetErrNameNotResolved = 12007;
  InternetErrCannotConnect = 12029;
  InternetErrSecCertDateInvalid = 12037;
  InternetErrSecCertCnInvalid = 12038;
  InternetErrClientAuthCertNeeded = 12044;
  InternetErrInvalidCa = 12045;
  InternetErrSecCertErrors = 12055;
  InternetErrSecCertRevFailed = 12057;
  InternetErrSecurityChannelError = 12157;
  InternetErrSecCertNoRev = 12169;
  InternetErrSecCertRevoked = 12170;
begin
  case Code of
    InternetErrTimeout: Result := Local('The download timed out. Check the internet connection.',
      'Zeit'#252'berschreitung beim Download. Pr'#252'fen Sie die Internetverbindung.');
    InternetErrNameNotResolved: Result := Local('Could not find the download server. Check the internet connection.',
      'Der Download-Server wurde nicht gefunden. Pr'#252'fen Sie die Internetverbindung.');
    InternetErrCannotConnect: Result :=
      Local('Could not connect to the download server. Check the internet connection.',
      'Verbindung zum Download-Server fehlgeschlagen. Pr'#252'fen Sie die Internetverbindung.');
    InternetErrSecCertDateInvalid, InternetErrSecCertCnInvalid, InternetErrClientAuthCertNeeded,
    InternetErrInvalidCa, InternetErrSecCertErrors, InternetErrSecCertRevFailed,
    InternetErrSecurityChannelError, InternetErrSecCertNoRev, InternetErrSecCertRevoked:
      Result := Local('Secure connection failed (TLS error). Check the system date and certificates.',
        'Sichere Verbindung fehlgeschlagen (TLS-Fehler). Pr'#252'fen Sie Systemdatum und Zertifikate.');
  else
    Result := Format(Local('The download failed (error %d). Check the internet connection.',
      'Der Download ist fehlgeschlagen (Fehler %d). Pr'#252'fen Sie die Internetverbindung.'), [Code]);
  end;
end;

function ParseContentRange(const Header: string; out First, Total: Int64): Boolean;
var
  Rest: string;
  Dash, Slash: Integer;
begin
  Result := False;
  First := -1;
  Total := 0;
  Rest := Trim(Header);
  if CompareText(Copy(Rest, 1, 6), 'bytes ') <> 0 then Exit;
  Delete(Rest, 1, 6);
  Dash := Pos('-', Rest);
  Slash := Pos('/', Rest);
  if (Dash <= 1) or (Slash <= Dash + 1) then Exit;
  First := StrToInt64Def(Trim(Copy(Rest, 1, Dash - 1)), -1);
  if First < 0 then Exit;
  Rest := Trim(Copy(Rest, Slash + 1, MaxInt));
  if Rest = '*' then Total := 0
  else
  begin
    Total := StrToInt64Def(Rest, -1);
    if Total < 0 then Exit;
  end;
  Result := True;
end;

procedure Download(const Url, Target: string; Progress: TFetchProgress; Cancel: TFetchCancel);
const
  TimeoutMs = 20000;
  MaxFailures = 5; { in a row }
  MaxInitialRetries = 2; { for transient 5xx/429 before any byte arrived }
  MaxAttempts = 20;
  RetryMs = 2000;
  SpareBytes = 16 * 1024 * 1024;
  HTTP_QUERY_ETAG = 54;
var
  Session, Request: HINTERNET;
  Buffer: array[0..65535] of Char;
  Count, Timeout, Until_, Code, Attr: DWORD;
  Done, Total, HighWater, Free, Whole, RangeStart, RangeTotal, NewTotal: Int64;
  Output: TFileStream;
  Part, Headers_, Status, Validator, NewValidator: string;
  Failures, Attempts, I: Integer;
  RangeResetDone: Boolean;

  procedure Need(Success: Boolean);
  begin
    if Success then Exit;
    if (Cancel <> nil) and Cancel.IsCancelled then Abort;
    raise ELost.Create(FetchErrorText(GetLastError));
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
    Status := '';
    if (Cancel <> nil) and Cancel.IsCancelled then Abort;
    Headers_ := '';
    if Done > 0 then
    begin
      Headers_ := 'Range: bytes=' + IntToStr(Done) + '-'#13#10;
      if Validator <> '' then Headers_ := Headers_ + 'If-Range: ' + Validator + #13#10;
    end;
    Request := InternetOpenUrl(Session, PChar(Url), PChar(Headers_), Length(Headers_), INTERNET_FLAG_NO_CACHE_WRITE or
      INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_COOKIES or INTERNET_FLAG_NO_UI, 0);
    Need(Request <> nil);
    if Cancel <> nil then Cancel.SetRequest(Request);
    try
      Status := Header(HTTP_QUERY_STATUS_CODE);
      if (Cancel <> nil) and Cancel.IsCancelled then Abort;
      if Status = '200' then
      begin
        NewTotal := StrToInt64Def(Header(HTTP_QUERY_CONTENT_LENGTH), 0);
        if NewTotal < 0 then NewTotal := 0;
        { RFC 9110: weak ETags (W/...) are forbidden in If-Range; fall back to Last-Modified. }
        NewValidator := Trim(Header(HTTP_QUERY_ETAG));
        if (NewValidator <> '') and (CompareText(Copy(NewValidator, 1, 2), 'W/') = 0) then NewValidator := '';
        if NewValidator = '' then NewValidator := Trim(Header(HTTP_QUERY_LAST_MODIFIED));
        { Only reset HighWater once if a resumed 200 OK actually signals a changed file on the server. }
        if (Done > 0) and not RangeResetDone and
          (((NewValidator <> '') and (Validator <> '') and (NewValidator <> Validator)) or
           ((Total > 0) and (NewTotal > 0) and (NewTotal <> Total))) then
        begin
          RangeResetDone := True;
          HighWater := 0;
        end;
        Done := 0;
        Output.Size := 0;
        Total := NewTotal;
        Validator := NewValidator;
        if GetDiskFreeSpaceEx(PChar(ExtractFileDir(ExpandFileName(Part))), Free, Whole, nil) and
          (Free < Total + SpareBytes) then
          raise Exception.CreateFmt(Local('The download needs %d MB of free space.',
            'Der Download braucht %d MB freien Speicher.'),
            [(Total + SpareBytes + 1024 * 1024 - 1) div (1024 * 1024)]);
      end
      else if (Status = '206') and (Done > 0) then
      begin
        if not ParseContentRange(Header(HTTP_QUERY_CONTENT_RANGE), RangeStart, RangeTotal) or
          (RangeStart <> Done) or ((Total > 0) and (RangeTotal > 0) and (RangeTotal <> Total)) then
          raise ERangeReset.Create(Local('The download changed on the server.',
            'Die Datei auf dem Server hat sich ge'#228'ndert.'));
        if (Total = 0) and (RangeTotal > 0) then Total := RangeTotal;
      end
      else if (Status = '416') and (Done > 0) and not RangeResetDone then
        raise ERangeReset.Create('HTTP 416')
      else if (Status = '') or (Status[1] = '5') or (Status = '429') then
        raise ELost.Create(Local('The server does not answer. Try again later.',
          'Der Server antwortet nicht. Versuchen Sie es sp'#228'ter noch einmal.'))
      else
        raise Exception.Create(Local('The download is not available', 'Der Download ist nicht verf'#252'gbar') +
          ' (HTTP ' + Status + ').');
      Output.Position := Done;
      repeat
        if not Progress(Done, Total) then Abort;
        Need(InternetReadFile(Request, @Buffer, SizeOf(Buffer), Count));
        if Count > 0 then
        try
          Output.WriteBuffer(Buffer, Count);
        except
          on EWriteError do
            raise Exception.Create(Local('Cannot write the download. Check free disk space.',
              'Der Download konnte nicht geschrieben werden. Pr'#252'fen Sie den freien Speicherplatz.'));
        end;
        Inc(Done, Count);
      until Count = 0;
      if (Total > 0) and (Done < Total) then
        raise ELost.Create(Local('The download stopped early. Try again.',
          'Der Download brach ab. Versuchen Sie es noch einmal.'));
      if (Total > 0) and (Done > Total) then
        raise Exception.Create(Local('The download is damaged. Try again.',
          'Der Download ist besch'#228'digt. Versuchen Sie es noch einmal.'));
    finally
      if Cancel <> nil then Cancel.CloseRequest else InternetCloseHandle(Request);
    end;
  end;

begin
  Part := Target + '.part';
  if (Cancel <> nil) and Cancel.IsCancelled then Abort;
  Session := InternetOpen('HolidayLauncher', INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  Need(Session <> nil);
  if Cancel <> nil then Cancel.SetSession(Session);
  try
    Timeout := TimeoutMs;
    InternetSetOption(Session, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(Session, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(Session, INTERNET_OPTION_SEND_TIMEOUT, @Timeout, SizeOf(Timeout));
    Done := 0;
    Total := 0;
    HighWater := 0;
    Validator := '';
    RangeResetDone := False;
    { Open exclusively before entering the cleanup block so a concurrent download never deletes another's .part. }
    Output := TFileStream.Create(Part, fmCreate or fmShareExclusive);
    try
      try
        Failures := 0;
        Attempts := 0;
        while True do
        begin
          Inc(Attempts);
          try
            Fetch;
            Break;
          except
            on ERangeReset do
            begin
              if (Cancel <> nil) and Cancel.IsCancelled then Abort;
              if RangeResetDone or (Attempts >= MaxAttempts) then
                raise Exception.Create(Local('The download is damaged. Try again.',
                  'Der Download ist besch'#228'digt. Versuchen Sie es noch einmal.'));
              RangeResetDone := True;
              Done := 0;
              Total := 0;
              HighWater := 0;
              Validator := '';
              Output.Size := 0;
              Continue;
            end;
            on ELost do
            begin
              if (Cancel <> nil) and Cancel.IsCancelled then Abort;
              if Done > HighWater then
              begin
                HighWater := Done;
                Failures := 0;
              end;
              Inc(Failures);
              if (Attempts >= MaxAttempts) or (Failures >= MaxFailures) then raise;
              if (Done = 0) and (HighWater = 0) and not RangeResetDone and
                ((Failures > MaxInitialRetries) or (Status = '') or
                ((Status[1] <> '5') and (Status <> '429') and (Status <> '200'))) then raise;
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
      Attr := GetFileAttributes(PChar(Target));
      if (Attr <> DWORD(-1)) and (Attr and FILE_ATTRIBUTE_READONLY <> 0) then
        SetFileAttributes(PChar(Target), Attr and not FILE_ATTRIBUTE_READONLY);
      I := 0;
      while not MoveFileEx(PChar(Part), PChar(Target), MOVEFILE_REPLACE_EXISTING) do
      begin
        Code := GetLastError;
        if (I = 50) or not (Code in [ERROR_ACCESS_DENIED, ERROR_SHARING_VIOLATION]) then
          raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + Target);
        if not Progress(Done, Total) then Abort;
        Inc(I);
        Sleep(100);
      end;
    except
      SysUtils.DeleteFile(Part);
      raise;
    end;
  finally
    if Cancel <> nil then Cancel.CloseSession else InternetCloseHandle(Session);
  end;
end;

end.
