unit TUNNEL;
{ Connects two launchers over the internet with tailcat (https://github.com/tailscale/tailcat): an encrypted tunnel
  without an account or an open port. The host serves its lobby and game ports and gets an invite code,
    which works until
  the tunnel stops. For a guest with that code, the same ports open on its own computer and lead to the host.

  Wine lacks calls the Windows version needs, so under Wine on Linux the Linux version runs, through tunnel.sh. }

interface

uses Windows, SysUtils, Classes, FETCH;

const
  Loopback = '127.0.0.1';

type
  TTunnelState = (tsOff, tsStarting, tsOpen, tsFailed);
  TTunnel = class;
  { Starts tailcat, which can take seconds the first time. }
  TStarter = class(TThread)
  private
    FTunnel: TTunnel;
    FArguments, FFormerLog, FError: string;
    FCancelled: Boolean;
  protected
    procedure Execute; override;
  end;
  TTunnel = class
  private
    FFolder, FTemp, FLog, FPipeName: string;
    FRuns: Integer; { each has its own log and pipe }
    FFormerLog: string; { of a tailcat that may still hold the ports }
    FStarter: TStarter;
    FState: TTunnelState;
    FHosting: Boolean;
    FCode, FError, FLogTail, FLogPending: string;
    FProcess, FJob, FPipe: THandle;
    FLogOffset: Int64;
    FForwardCount: Integer;
    FChecked, FStartedAt: DWORD;
    FOnChange: TNotifyEvent;
    function Archive: string;
    function Program_: string;
    function Ended(const Log: string): Boolean;
    procedure ScanLogLine(const Line: string);
    function ReadLog: string;
    procedure Run(const Arguments: string);
    procedure RunLinux(const Arguments: string);
    procedure RunWindows(const Arguments: string);
    function Started: Boolean;
    procedure SetState(State: TTunnelState);
  public
    { Folder is for tailcat, which stays there. }
    constructor Create(const Folder: string);
    destructor Destroy; override;
    { False until Install has run once. }
    function Installed: Boolean;
    { Raises Exception and EAbort. Another thread can run it. }
    procedure Install(Progress: TFetchProgress; Cancel: TFetchCancel = nil);
    { These three do not wait. State tells how it goes. }
    procedure Serve;
    procedure Connect(const Code: string);
    procedure Stop;
    { For the player to send it to the guest. Raises Exception. }
    procedure CopyCode;
    { The same below Wine, some versions of which keep the text to themselves. Another thread can run it. }
    procedure ShareCode(const Code: string);
    { Call about ten times a second. }
    procedure Tick;
    property State: TTunnelState read FState;
    property Code: string read FCode; { for the guest, once the host's tunnel is open }
    property Error: string read FError;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

{ The invite code in Text, which may have other words around it, or ''. }
function InviteCode(const Text: string): string;
{ The last line without tailcat's time stamp. }
function LastLine(const Log: string): string;
function Sha256(const FileName: string): string;

var
  { The system below Wine, such as 'Linux'. '' on Windows. }
  HostSystem: string;

implementation

uses Clipbrd, GAMES, LOBBY;

const
  Version = '0.8.0';
  Site = 'https://github.com/tailscale/tailcat/releases/download/v' + Version + '/';
  Files: array[Boolean] of string = ('tailcat_' + Version + '_windows_amd64.zip',
    'tailcat_' + Version + '_linux_amd64.tar.gz');
  Hashes: array[Boolean] of string = ('55d8c33f474fb2ecac31bc433ab9d713844e2bf80605737b1de9448ada747243',
    '46a243659c28249f42702ecad4af136a388d5c8f7a77a7eaaa77f98495d5ba61');
  MinCode = 40;
  MaxCode = 1000;
  StartTimeout = 10000;
  ConnectTimeout = 30000;
  StopTimeout = 2000;
  UnpackTimeout = 60000;
  PollInterval = 10;
  CheckInterval = 1000;
  EndMark = '# ended';

var
  ShareCounter: Integer = 0;

{ Not in Delphi 6. Those of kernel32 are missing before Windows 2000, so they are looked up when needed. }
function CryptAcquireContextA(var Provider: DWORD; Container, Name: PChar; Kind, Flags: DWORD): BOOL; stdcall;
  external advapi32;
function CryptReleaseContext(Provider, Flags: DWORD): BOOL; stdcall; external advapi32;
function CryptCreateHash(Provider, Algorithm, Key, Flags: DWORD; var Hash: DWORD): BOOL; stdcall; external advapi32;
function CryptHashData(Hash: DWORD; Data: Pointer; Bytes, Flags: DWORD): BOOL; stdcall; external advapi32;
function CryptGetHashParam(Hash, Param: DWORD; Data: Pointer; var Bytes: DWORD; Flags: DWORD): BOOL; stdcall;
  external advapi32;
function CryptDestroyHash(Hash: DWORD): BOOL; stdcall; external advapi32;

function KernelCall(const Name: string): Pointer;
begin
  Result := GetProcAddress(GetModuleHandle(kernel32), PChar(Name));
end;

function FindHostSystem: string;
var
  GetHost: procedure(var System, Release: PChar); cdecl;
  System, Release: PChar;
begin
  Result := '';
  @GetHost := GetProcAddress(GetModuleHandle('ntdll.dll'), 'wine_get_host_version');
  if not Assigned(GetHost) then Exit;
  GetHost(System, Release);
  Result := System;
end;

function InviteCode(const Text: string): string;
var
  First, Last: Integer;
begin
  Result := '';
  First := 1;
  while First <= Length(Text) do
  begin
    Last := First;
    while (Last <= Length(Text)) and (Text[Last] in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_']) do Inc(Last);
    if (Copy(Text, First, 2) = 'tc') and (Last - First >= MinCode) and (Last - First <= MaxCode) then
    begin
      Result := Copy(Text, First, Last - First);
      Exit;
    end;
    First := Last + 1;
  end;
end;

function LastLine(const Log: string): string;
var
  Lines: TStringList;

  function HasTimestamp(const S: string): Boolean;
  begin
    Result := (Length(S) > 20) and (S[5] = '/') and (S[8] = '/') and (S[11] = ' ') and (S[14] = ':') and
      (S[17] = ':') and (S[20] = ' ') and (S[1] in ['0'..'9']) and (S[2] in ['0'..'9']) and
      (S[3] in ['0'..'9']) and (S[4] in ['0'..'9']);
  end;

begin
  Result := '';
  Lines := TStringList.Create;
  try
    Lines.Text := Log;
    while (Lines.Count > 0) and ((Trim(Lines[Lines.Count - 1]) = '') or (Lines[Lines.Count - 1] = EndMark)) do
      Lines.Delete(Lines.Count - 1);
    if Lines.Count > 0 then Result := Lines[Lines.Count - 1];
  finally
    Lines.Free;
  end;
  { 2026/12/24 12:17:55 }
  if HasTimestamp(Result) then Delete(Result, 1, 20);
  Result := CleanText(Result, 200);
end;

function Sha256(const FileName: string): string;
const
  PROV_RSA_AES = 24;
  CRYPT_VERIFYCONTEXT = $F0000000;
  CALG_SHA_256 = $800C;
  HP_HASHVAL = 2;
var
  Provider, Hash, Bytes: DWORD;
  Digest: array[0..31] of Byte;
  Input: TFileStream;
  Buffer: array[0..65535] of Char;
  Count, I: Integer;
begin
  Result := '';
  Input := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
  try
    Win32Check(CryptAcquireContextA(Provider, nil, nil, PROV_RSA_AES, CRYPT_VERIFYCONTEXT));
    try
      Win32Check(CryptCreateHash(Provider, CALG_SHA_256, 0, 0, Hash));
      try
        Count := Input.Read(Buffer, SizeOf(Buffer));
        while Count > 0 do
        begin
          Win32Check(CryptHashData(Hash, @Buffer, Count, 0));
          Count := Input.Read(Buffer, SizeOf(Buffer));
        end;
        Bytes := SizeOf(Digest);
        Win32Check(CryptGetHashParam(Hash, HP_HASHVAL, @Digest, Bytes, 0));
      finally
        CryptDestroyHash(Hash);
      end;
    finally
      CryptReleaseContext(Provider, 0);
    end;
  finally
    Input.Free;
  end;
  for I := 0 to High(Digest) do Result := Result + LowerCase(IntToHex(Digest[I], 2));
end;

{ Proper Win32 CommandLineToArgvW argument quoting (handles embedded quotes and trailing backslashes). }
function QuoteArg(const Text: WideString): WideString;
var
  I, Slashes: Integer;
begin
  Result := '"';
  Slashes := 0;
  for I := 1 to Length(Text) do
  begin
    if Text[I] = '\' then Inc(Slashes)
    else if Text[I] = '"' then
    begin
      Result := Result + StringOfChar('\', Slashes * 2 + 1) + '"';
      Slashes := 0;
    end
    else
    begin
      if Slashes > 0 then
      begin
        Result := Result + StringOfChar('\', Slashes);
        Slashes := 0;
      end;
      Result := Result + Text[I];
    end;
  end;
  if Slashes > 0 then Result := Result + StringOfChar('\', Slashes * 2);
  Result := Result + '"';
end;

{ The 64-bit tar of Windows 10 version 1803 and later, which also unpacks zip files. }
function Tar: string;
begin
  SetLength(Result, MAX_PATH);
  SetLength(Result, GetWindowsDirectory(PChar(Result), MAX_PATH));
  Result := Result + '\Sysnative\tar.exe';
end;

function ReadText(const FileName: string): string;
var
  Input: TFileStream;
begin
  Result := '';
  try
    Input := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Result, Input.Size);
      if Length(Result) > 0 then SetLength(Result, Input.Read(Pointer(Result)^, Length(Result)));
    finally
      Input.Free;
    end;
  except
    { Not there yet. }
    on EFOpenError do;
  end;
end;

{ Until the script of a former tunnel has ended and its ports are free. Only Linux needs it. }
procedure WaitForEnd(const Log: string);
var
  Started: DWORD;
begin
  if Log = '' then Exit;
  Started := GetTickCount;
  while (Pos(#10 + EndMark, #10 + ReadText(Log)) = 0) and (GetTickCount - Started < StopTimeout) do Sleep(10);
  SysUtils.DeleteFile(Log);
end;

procedure TStarter.Execute;
begin
  try
    WaitForEnd(FFormerLog);
    if FCancelled then Exit;
    if HostSystem = '' then FTunnel.RunWindows(FArguments) else FTunnel.RunLinux(FArguments);
  except
    on EAbort do;
    on E: Exception do FError := E.Message;
  end;
end;

constructor TTunnel.Create(const Folder: string);
var
  Temp: array[0..MAX_PATH] of Char;
  Len: DWORD;
begin
  FFolder := WithSlash(Folder);
  Temp[0] := #0;
  Len := GetTempPath(SizeOf(Temp), Temp);
  if (Len > 0) and (Len < SizeOf(Temp)) then FTemp := WithSlash(Temp) else FTemp := FFolder;
  FTemp := FTemp + 'holiday-tunnel-' + IntToStr(GetCurrentProcessId) + '-';
  FPipe := INVALID_HANDLE_VALUE;
end;

destructor TTunnel.Destroy;
begin
  FOnChange := nil;
  Stop;
  WaitForEnd(FFormerLog);
  inherited Destroy;
end;

procedure TTunnel.SetState(State: TTunnelState);
begin
  FState := State;
  if Assigned(FOnChange) then FOnChange(Self);
end;

function TTunnel.Archive: string;
begin
  Result := FFolder + Files[HostSystem <> ''];
end;

function TTunnel.Program_: string;
begin
  Result := FFolder + 'tailcat-' + Version;
  if HostSystem = '' then Result := Result + '.exe';
end;

function TTunnel.Installed: Boolean;
begin
  Result := FileExists(Program_) or FileExists(Archive);
end;

procedure TTunnel.Install(Progress: TFetchProgress; Cancel: TFetchCancel);
const
  UnverifiedSuffix = '.new';
var
  Fresh: string;
begin
  if (HostSystem <> '') and (HostSystem <> 'Linux') or (HostSystem = '') and not FileExists(Tar) then
    raise Exception.Create(Local('Playing over the internet needs a 64-bit Windows 10 or later, or Linux.',
      'Das Spiel '#252'ber das Internet braucht ein 64-Bit-Windows ab Version 10 oder Linux.'));
  if not ForceDirectories(FFolder) then
    raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + FFolder);
  Fresh := Archive + UnverifiedSuffix;
  try
    Download(Site + Files[HostSystem <> ''], Fresh, Progress, Cancel);
    if Sha256(Fresh) <> Hashes[HostSystem <> ''] then
      raise Exception.Create(Local('The download is damaged. Try again.',
        'Der Download ist besch'#228'digt. Versuchen Sie es noch einmal.'));
    if not MoveFileEx(PChar(Fresh), PChar(Archive), MOVEFILE_REPLACE_EXISTING) then
      raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + Archive);
  except
    SysUtils.DeleteFile(Fresh);
    raise;
  end;
end;

procedure TTunnel.Run(const Arguments: string);
begin
  Stop;
  FCode := '';
  FError := '';
  FLogTail := '';
  FLogPending := '';
  FLogOffset := 0;
  FForwardCount := 0;
  FStartedAt := GetTickCount;
  Inc(FRuns);
  FLog := FTemp + IntToStr(FRuns) + '.log';
  FPipeName := FTemp + IntToStr(FRuns) + '.pipe';
  FStarter := TStarter.Create(True);
  FStarter.FTunnel := Self;
  FStarter.FArguments := Arguments;
  FStarter.FFormerLog := FFormerLog;
  FFormerLog := '';
  FStarter.Resume;
  SetState(tsStarting);
end;

{ True once the starter has done its work. The caller then looks at FError. }
function TTunnel.Started: Boolean;
begin
  Result := FStarter = nil;
  if Result or (WaitForSingleObject(FStarter.Handle, 0) <> WAIT_OBJECT_0) then Exit;
  FError := FStarter.FError;
  FreeAndNil(FStarter);
  FStartedAt := GetTickCount;
  Result := True;
end;

procedure Start(const Command, Folder: WideString; Output: THandle; Flags: DWORD; var Process: TProcessInformation;
  const What: string = 'tailcat');
var
  Startup: TStartupInfo;
begin
  FillChar(Startup, SizeOf(Startup), 0);
  Startup.cb := SizeOf(Startup);
  if Output <> 0 then
  begin
    Startup.dwFlags := STARTF_USESTDHANDLES;
    Startup.hStdOutput := Output;
    Startup.hStdError := Output;
  end;
  if not CreateProcessW(nil, PWideChar(Command), nil, nil, Output <> 0, CREATE_NO_WINDOW or Flags, nil,
    PWideChar(Folder), Startup, Process) then
    raise Exception.Create(What + Local(' does not start. ', ' startet nicht. ') + SysErrorMessage(GetLastError));
end;

procedure TTunnel.RunWindows(const Arguments: string);
const
  JobObjectExtendedLimitInformation = 9;
  JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE = $2000;
var
  Process: TProcessInformation;
  Security: TSecurityAttributes;
  Output: THandle;
  Code, UnpackStart: DWORD;
  Limits: array[0..27] of DWORD; { JOBOBJECT_EXTENDED_LIMIT_INFORMATION; 4 is LimitFlags }
  CreateJob: function(Security: Pointer; Name: PChar): THandle; stdcall;
  SetJob: function(Job: THandle; Kind: DWORD; Data: Pointer; Bytes: DWORD): BOOL; stdcall;
  AssignJob: function(Job, Process: THandle): BOOL; stdcall;
  Done: Boolean;
begin
  if not FileExists(Program_) then
  begin
    { Relative names, because tar can misread others with umlauts. }
    Start(QuoteArg(Tar) + ' -xf ' + Files[False] + ' tailcat.exe', FFolder, 0, 0, Process, 'tar');
    CloseHandle(Process.hThread);
    UnpackStart := GetTickCount;
    while (GetTickCount - UnpackStart < UnpackTimeout) and not FStarter.FCancelled and
      (WaitForSingleObject(Process.hProcess, PollInterval) = WAIT_TIMEOUT) do;
    Done := (WaitForSingleObject(Process.hProcess, 0) = WAIT_OBJECT_0) and
      GetExitCodeProcess(Process.hProcess, Code) and (Code = 0);
    if not Done then
    begin
      TerminateProcess(Process.hProcess, 1);
      WaitForSingleObject(Process.hProcess, StopTimeout);
    end;
    CloseHandle(Process.hProcess);
    if FStarter.FCancelled then
    begin
      SysUtils.DeleteFile(FFolder + 'tailcat.exe');
      Abort;
    end;
    if not Done or not MoveFileEx(PChar(FFolder + 'tailcat.exe'), PChar(Program_), MOVEFILE_REPLACE_EXISTING) then
    begin
      SysUtils.DeleteFile(FFolder + 'tailcat.exe');
      SysUtils.DeleteFile(Archive);
      raise Exception.Create(Local('Cannot unpack ', 'Entpacken nicht m'#246'glich: ') + Archive);
    end;
    SysUtils.DeleteFile(Archive);
  end;
  if FStarter.FCancelled then Abort;
  @CreateJob := KernelCall('CreateJobObjectA');
  @SetJob := KernelCall('SetInformationJobObject');
  @AssignJob := KernelCall('AssignProcessToJobObject');
  Security.nLength := SizeOf(Security);
  Security.lpSecurityDescriptor := nil;
  Security.bInheritHandle := True;
  Output := CreateFile(PChar(FLog), GENERIC_WRITE, FILE_SHARE_READ or FILE_SHARE_DELETE, @Security, CREATE_ALWAYS,
    FILE_ATTRIBUTE_TEMPORARY, 0);
  if Output = INVALID_HANDLE_VALUE then raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + FLog);
  try
    { Windows ends tailcat with the job, also when the launcher crashes. }
    if Assigned(CreateJob) and Assigned(SetJob) and Assigned(AssignJob) then
    begin
      FJob := CreateJob(nil, nil);
      if FJob <> 0 then
      begin
        FillChar(Limits, SizeOf(Limits), 0);
        Limits[4] := JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
        SetJob(FJob, JobObjectExtendedLimitInformation, @Limits, SizeOf(Limits));
      end;
    end;
    try
      Start(QuoteArg(Program_) + ' ' + Arguments, FFolder, Output, CREATE_SUSPENDED, Process);
    except
      if FJob <> 0 then
      begin
        CloseHandle(FJob);
        FJob := 0;
      end;
      raise;
    end;
    if (FJob <> 0) and Assigned(AssignJob) then AssignJob(FJob, Process.hProcess);
    ResumeThread(Process.hThread);
    CloseHandle(Process.hThread);
    FProcess := Process.hProcess;
  finally
    CloseHandle(Output);
  end;
end;

{ A path as Linux knows it. }
function Native(const Path: string): WideString;
var
  GetUnixName: function(Path: PWideChar): PChar; cdecl;
  Name: PChar;
  Wide: WideString;
begin
  @GetUnixName := KernelCall('wine_get_unix_file_name');
  if not Assigned(GetUnixName) then
    raise Exception.Create(Local('Wine cannot map Linux paths here.',
      'Wine kann hier keine Linux-Pfade '#252'bersetzen.'));
  Wide := ExpandFileName(Path);
  Name := GetUnixName(PWideChar(Wide));
  if Name = nil then
    raise Exception.Create(Local('Cannot map path for Linux: ',
      'Pfad kann f'#252'r Linux nicht '#252'bersetzt werden: ') + Path);
  Result := UTF8Decode(Name);
  HeapFree(GetProcessHeap, 0, Name);
end;

{ Writes a script the launcher contains atomically and returns its path as Linux knows it. }
function SaveScript(const Resource, FileName: string): WideString;
var
  Script: TResourceStream;
  Temp: string;
begin
  Temp := Format('%s.%u.%u.tmp', [FileName, GetCurrentProcessId, GetTickCount]);
  Script := TResourceStream.Create(HInstance, Resource, RT_RCDATA);
  try
    Script.SaveToFile(Temp);
  finally
    Script.Free;
  end;
  if not MoveFileEx(PChar(Temp), PChar(FileName), MOVEFILE_REPLACE_EXISTING) then
  begin
    SysUtils.DeleteFile(Temp);
    if not FileExists(FileName) then
      raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + FileName);
  end;
  Result := Native(FileName);
end;

procedure TTunnel.RunLinux(const Arguments: string);
var
  Process: TProcessInformation;
  StartedAt: DWORD;
  Cmd: WideString;
begin
  Cmd := '"\\?\unix\bin\sh" ' + QuoteArg(SaveScript('TUNNEL', FFolder + 'tunnel.sh')) + ' ' +
    QuoteArg(Native(FPipeName)) + ' ' + QuoteArg(Native(FLog)) + ' ' +
    QuoteArg(Native(Archive)) + ' ' + QuoteArg(Native(Program_)) + ' ' + Arguments;
  Start(Cmd, FFolder, 0, 0, Process);
  CloseHandle(Process.hThread);
  CloseHandle(Process.hProcess);
  { The script creates the pipe and waits for the launcher at its other end. Until then it only writes errors. }
  StartedAt := GetTickCount;
  repeat
    FPipe := CreateFile(PChar(FPipeName), GENERIC_WRITE, FILE_SHARE_READ or FILE_SHARE_WRITE, nil, OPEN_EXISTING, 0, 0);
    if FPipe <> INVALID_HANDLE_VALUE then Exit;
    { Let tunnel.sh's own guard timeout abort before tar/tailcat ever run if cancelled early. }
    if FStarter.FCancelled then Abort;
    Sleep(10);
  until (ReadText(FLog) <> '') or (GetTickCount - StartedAt > StartTimeout);
  raise Exception.Create(Local('tailcat does not start. ', 'tailcat startet nicht. ') + LastLine(ReadText(FLog)));
end;

procedure TTunnel.CopyCode;
begin
  Clipboard.AsText := FCode;
end;

procedure TTunnel.ShareCode(const Code: string);
var
  Text: TFileStream;
  Process: TProcessInformation;
  CodeFile: string;
  Seq: Integer;
begin
  if HostSystem = '' then Exit;
  ForceDirectories(FFolder);
  Seq := InterlockedIncrement(ShareCounter);
  { Keep inside the private chmod-700 FFolder, not as a process argument or world-readable temp file. }
  CodeFile := Format('%scode-%u-%d', [FFolder, GetCurrentProcessId, Seq]);
  try
    Text := TFileStream.Create(CodeFile, fmCreate);
    try
      if Code <> '' then Text.WriteBuffer(Code[1], Length(Code));
    finally
      Text.Free;
    end;
    Start('"\\?\unix\usr\bin\env" python3 ' + QuoteArg(SaveScript('CLIPBOARD', FFolder + 'clipboard.py')) + ' ' +
      QuoteArg(Native(CodeFile)), FFolder, 0, 0, Process, 'clipboard');
    CloseHandle(Process.hThread);
    CloseHandle(Process.hProcess);
  except
    SysUtils.DeleteFile(CodeFile);
    raise;
  end;
end;

procedure TTunnel.Serve;
begin
  FHosting := True;
  Run(Format('serve --key=new %d,%d', [GamePort, LobbyPort]));
end;

procedure TTunnel.Connect(const Code: string);
var
  Clean: string;
begin
  Clean := InviteCode(Code);
  if Clean = '' then
    raise Exception.Create(Local('This invite code is not complete. Copy it again.',
      'Dieser Einladungscode ist unvollst'#228'ndig. Kopieren Sie ihn noch einmal.'));
  FHosting := False;
  Run(Format('forward --key=new --bind=%s %s %d %d', [Loopback, Clean, GamePort, LobbyPort]));
end;

procedure TTunnel.ScanLogLine(const Line: string);
var
  At: Integer;
  Candidate: string;
begin
  if Pos('# forwarding ', Line) > 0 then Inc(FForwardCount);
  if FHosting and (FCode = '') then
  begin
    At := Pos('# tailcat address: ', Line);
    if At = 0 then At := Pos(' address: ', Line);
    if At > 0 then
    begin
      Candidate := InviteCode(Copy(Line, At, MaxInt));
      if Candidate <> '' then FCode := Candidate;
    end;
  end;
end;

{ Reads only bytes appended to FLog since the last call, scanning every line before truncating FLogTail. }
function TTunnel.ReadLog: string;
const
  MaxTail = 16384;
  MaxLogReadBytes = 65536;
var
  Input: TFileStream;
  Avail, Got, LF: Integer;
  Chunk: string;
begin
  if FLog = '' then
  begin
    Result := FLogTail;
    Exit;
  end;
  try
    Input := TFileStream.Create(FLog, fmOpenRead or fmShareDenyNone);
    try
      while Input.Size > FLogOffset do
      begin
        Avail := Input.Size - FLogOffset;
        if Avail > MaxLogReadBytes then Avail := MaxLogReadBytes;
        Input.Seek(FLogOffset, soFromBeginning);
        SetLength(Chunk, Avail);
        Got := Input.Read(Chunk[1], Avail);
        if Got <= 0 then Break;
        SetLength(Chunk, Got);
        Inc(FLogOffset, Got);
        FLogPending := FLogPending + Chunk;
        LF := Pos(#10, FLogPending);
        while LF > 0 do
        begin
          ScanLogLine(Copy(FLogPending, 1, LF - 1));
          Delete(FLogPending, 1, LF);
          LF := Pos(#10, FLogPending);
        end;
        if Length(FLogPending) > MaxTail then Delete(FLogPending, 1, Length(FLogPending) - MaxTail);
        FLogTail := FLogTail + Chunk;
        if Length(FLogTail) > MaxTail then Delete(FLogTail, 1, Length(FLogTail) - MaxTail);
      end;
    finally
      Input.Free;
    end;
  except
    on EFOpenError do;
  end;
  Result := FLogTail;
end;

function TTunnel.Ended(const Log: string): Boolean;
begin
  if HostSystem <> '' then Result := Pos(#10 + EndMark, #10 + Log) > 0
  else Result := (FProcess = 0) or (WaitForSingleObject(FProcess, 0) = WAIT_OBJECT_0);
end;

procedure TTunnel.Stop;
begin
  if FState = tsOff then Exit;
  if FStarter <> nil then
  begin
    { It notices within PollInterval. }
    FStarter.FCancelled := True;
    FStarter.WaitFor;
    FreeAndNil(FStarter);
  end;
  if FProcess <> 0 then
  begin
    TerminateProcess(FProcess, 0);
    { Its ports must be free for the next tunnel. }
    WaitForSingleObject(FProcess, StopTimeout);
    CloseHandle(FProcess);
    FProcess := 0;
  end;
  if FJob <> 0 then
  begin
    CloseHandle(FJob);
    FJob := 0;
  end;
  if FPipe <> INVALID_HANDLE_VALUE then
  begin
    CloseHandle(FPipe);
    FPipe := INVALID_HANDLE_VALUE;
    FFormerLog := FLog;
  end
  else if FLog <> '' then SysUtils.DeleteFile(FLog);
  FLog := '';
  FCode := '';
  FLogTail := '';
  FLogPending := '';
  FLogOffset := 0;
  FForwardCount := 0;
  SetState(tsOff);
end;

procedure TTunnel.Tick;
var
  Log, Tail: string;
begin
  if not (FState in [tsStarting, tsOpen]) or not Started then Exit;
  if FError <> '' then
  begin
    SetState(tsFailed);
    Exit;
  end;
  if (FState = tsOpen) and (GetTickCount - FChecked < CheckInterval) then Exit;
  FChecked := GetTickCount;
  Log := ReadLog;
  if Ended(Log) then
  begin
    { Re-read once after observing exit so any final line flushed just before exit is captured. }
    Log := ReadLog;
    Tail := LastLine(Log);
    if not FHosting and (Pos('neither a valid', Log) > 0) then
      FError := Local('This invite code is not complete. Copy it again.',
        'Dieser Einladungscode ist unvollst'#228'ndig. Kopieren Sie ihn noch einmal.')
    else if not FHosting and (Pos('listen on ', Log) > 0) then
      FError := Format(Local('TCP port %d or %d is in use. Close the other launcher or game first.',
        'TCP-Port %d oder %d ist belegt. Schlie'#223'en Sie zuerst den anderen Launcher oder das andere Spiel.'),
        [GamePort, LobbyPort])
    else if (Tail = '') or (Copy(Tail, 1, 2) = '# ') then
      FError := Local('The internet tunnel stopped unexpectedly. Try again.',
        'Der Internettunnel wurde unerwartet beendet. Versuchen Sie es noch einmal.')
    else if (Pos('tar:', Tail) > 0) or (Pos('Exec format', Tail) > 0) or (Pos('not found', Tail) > 0) or
      (Pos('No such file or directory', Tail) > 0) or (Pos('Permission denied', Tail) > 0) then
      FError := Local('tailcat cannot run here: ', 'tailcat kann hier nicht starten: ') + Tail
    else
      FError := Local('No internet connection: ', 'Keine Internetverbindung: ') + Tail;
    SetState(tsFailed);
    Exit;
  end;
  if FState = tsOpen then Exit;
  if GetTickCount - FStartedAt > ConnectTimeout then
  begin
    Stop;
    FError := Local('Timed out connecting over the internet. Check your connection and try again.',
      'Zeit'#252'berschreitung bei der Internetverbindung. Pr'#252'fen Sie Ihre Verbindung ' +
      'und versuchen Sie es noch einmal.');
    SetState(tsFailed);
    Exit;
  end;
  if FHosting then
  begin
    if FCode <> '' then SetState(tsOpen);
  end
  else if FForwardCount >= 2 then SetState(tsOpen);
end;

initialization
  HostSystem := FindHostSystem;

end.
