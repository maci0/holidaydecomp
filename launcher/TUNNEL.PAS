unit TUNNEL;
{ Connects two launchers over the internet with tailcat (https://github.com/tailscale/tailcat): an encrypted tunnel
  without an account or an open port. The host serves its lobby and game ports and gets an invite code, which works until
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
    FCode, FError: string;
    FProcess, FJob, FPipe: THandle;
    FChecked: DWORD;
    FOnChange: TNotifyEvent;
    function Archive: string;
    function Program_: string;
    function Ended(const Log: string): Boolean;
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
    procedure Install(Progress: TFetchProgress);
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
  Files: array[Boolean] of string = ('tailcat_' + Version + '_windows_amd64.zip', 'tailcat_' + Version + '_linux_amd64.tar.gz');
  Hashes: array[Boolean] of string = ('55d8c33f474fb2ecac31bc433ab9d713844e2bf80605737b1de9448ada747243',
    '46a243659c28249f42702ecad4af136a388d5c8f7a77a7eaaa77f98495d5ba61');
  MinCode = 40;
  MaxCode = 1000;
  StartTimeout = 10000;
  StopTimeout = 2000;
  UnpackTimeout = 60000;
  PollInterval = 10;
  CheckInterval = 1000;
  EndMark = '# ended';

{ Not in Delphi 6. Those of kernel32 are missing before Windows 2000, so they are looked up when needed. }
function CryptAcquireContextA(var Provider: DWORD; Container, Name: PChar; Kind, Flags: DWORD): BOOL; stdcall; external advapi32;
function CryptReleaseContext(Provider, Flags: DWORD): BOOL; stdcall; external advapi32;
function CryptCreateHash(Provider, Algorithm, Key, Flags: DWORD; var Hash: DWORD): BOOL; stdcall; external advapi32;
function CryptHashData(Hash: DWORD; Data: Pointer; Bytes, Flags: DWORD): BOOL; stdcall; external advapi32;
function CryptGetHashParam(Hash, Param: DWORD; Data: Pointer; var Bytes: DWORD; Flags: DWORD): BOOL; stdcall; external advapi32;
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
  if (Length(Result) > 20) and (Result[5] = '/') and (Result[17] = ':') then Delete(Result, 1, 20);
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

function Quoted(const Text: string): string;
begin
  Result := '"' + Text + '"';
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
      SetLength(Result, Input.Read(Pointer(Result)^, Length(Result)));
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
    if HostSystem = '' then FTunnel.RunWindows(FArguments) else FTunnel.RunLinux(FArguments);
  except
    on EAbort do;
    on E: Exception do FError := E.Message;
  end;
end;

constructor TTunnel.Create(const Folder: string);
var
  Temp: array[0..MAX_PATH] of Char;
begin
  FFolder := WithSlash(Folder);
  GetTempPath(SizeOf(Temp), Temp);
  FTemp := WithSlash(Temp) + 'holiday-tunnel-' + IntToStr(GetCurrentProcessId) + '-';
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

procedure TTunnel.Install(Progress: TFetchProgress);
const
  UnverifiedSuffix = '.new';
var
  Fresh: string;
begin
  if (HostSystem <> '') and (HostSystem <> 'Linux') or (HostSystem = '') and not FileExists(Tar) then
    raise Exception.Create(Local('Playing over the internet needs a 64-bit Windows 10 or later, or Linux.',
      'Das Spiel '#252'ber das Internet braucht ein 64-Bit-Windows ab Version 10 oder Linux.'));
  ForceDirectories(FFolder);
  Fresh := Archive + UnverifiedSuffix;
  Download(Site + Files[HostSystem <> ''], Fresh, Progress);
  if Sha256(Fresh) <> Hashes[HostSystem <> ''] then
  begin
    SysUtils.DeleteFile(Fresh);
    raise Exception.Create(Local('The download is damaged. Try again.',
      'Der Download ist besch'#228'digt. Versuchen Sie es noch einmal.'));
  end;
  SysUtils.DeleteFile(Archive);
  if not RenameFile(Fresh, Archive) then raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + Archive);
end;

procedure TTunnel.Run(const Arguments: string);
begin
  Stop;
  FCode := '';
  FError := '';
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
  Result := True;
end;

procedure Start(const Command, Folder: WideString; Output: THandle; Flags: DWORD; var Process: TProcessInformation);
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
    raise Exception.Create(Local('tailcat does not start. ', 'tailcat startet nicht. ') + SysErrorMessage(GetLastError));
end;

procedure TTunnel.RunWindows(const Arguments: string);
const
  JobObjectExtendedLimitInformation = 9;
  JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE = $2000;
var
  Process: TProcessInformation;
  Security: TSecurityAttributes;
  Output: THandle;
  Code, Waited: DWORD;
  Limits: array[0..27] of DWORD; { JOBOBJECT_EXTENDED_LIMIT_INFORMATION; 4 is LimitFlags }
  CreateJob: function(Security: Pointer; Name: PChar): THandle; stdcall;
  SetJob: function(Job: THandle; Kind: DWORD; Data: Pointer; Bytes: DWORD): BOOL; stdcall;
  AssignJob: function(Job, Process: THandle): BOOL; stdcall;
  Done: Boolean;
begin
  if not FileExists(Program_) then
  begin
    { Relative names, because tar can misread others with umlauts. }
    Start(Quoted(Tar) + ' -xf ' + Files[False] + ' tailcat.exe', FFolder, 0, 0, Process);
    CloseHandle(Process.hThread);
    Waited := 0;
    while (Waited < UnpackTimeout) and not FStarter.FCancelled and
      (WaitForSingleObject(Process.hProcess, PollInterval) = WAIT_TIMEOUT) do Inc(Waited, PollInterval);
    Done := GetExitCodeProcess(Process.hProcess, Code) and (Code = 0);
    if FStarter.FCancelled and not Done then
    begin
      TerminateProcess(Process.hProcess, 1);
      WaitForSingleObject(Process.hProcess, StopTimeout);
      CloseHandle(Process.hProcess);
      SysUtils.DeleteFile(FFolder + 'tailcat.exe');
      Abort;
    end;
    CloseHandle(Process.hProcess);
    if not Done or not RenameFile(FFolder + 'tailcat.exe', Program_) then
    begin
      SysUtils.DeleteFile(Archive);
      raise Exception.Create(Local('Cannot unpack ', 'Entpacken nicht m'#246'glich: ') + Archive);
    end;
    SysUtils.DeleteFile(Archive);
  end;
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
    FJob := CreateJob(nil, nil);
    FillChar(Limits, SizeOf(Limits), 0);
    Limits[4] := JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
    SetJob(FJob, JobObjectExtendedLimitInformation, @Limits, SizeOf(Limits));
    Start(Quoted(Program_) + ' ' + Arguments, FFolder, Output, CREATE_SUSPENDED, Process);
    AssignJob(FJob, Process.hProcess);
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
  Result := '';
  @GetUnixName := KernelCall('wine_get_unix_file_name');
  if not Assigned(GetUnixName) then Exit;
  Wide := ExpandFileName(Path);
  Name := GetUnixName(PWideChar(Wide));
  if Name = nil then Exit;
  Result := UTF8Decode(Name);
  HeapFree(GetProcessHeap, 0, Name);
end;

{ Writes a script the launcher contains and returns its path as Linux knows it. }
function SaveScript(const Resource, FileName: string): WideString;
var
  Script: TResourceStream;
begin
  Script := TResourceStream.Create(HInstance, Resource, RT_RCDATA);
  try
    Script.SaveToFile(FileName);
  finally
    Script.Free;
  end;
  Result := Native(FileName);
end;

procedure TTunnel.RunLinux(const Arguments: string);
var
  Process: TProcessInformation;
  Started: DWORD;
begin
  Start('"\\?\unix\bin\sh" "' + SaveScript('TUNNEL', FFolder + 'tunnel.sh') + '" "' + Native(FPipeName) + '" "' + Native(FLog) + '" "' +
    Native(Archive) + '" "' + Native(Program_) + '" ' + Arguments, FFolder, 0, 0, Process);
  CloseHandle(Process.hThread);
  CloseHandle(Process.hProcess);
  { The script creates the pipe and waits for the launcher at its other end. Until then it only writes errors. }
  Started := GetTickCount;
  repeat
    FPipe := CreateFile(PChar(FPipeName), GENERIC_WRITE, FILE_SHARE_READ or FILE_SHARE_WRITE, nil, OPEN_EXISTING, 0, 0);
    if FPipe <> INVALID_HANDLE_VALUE then Exit;
    if FStarter.FCancelled then Abort;
    Sleep(10);
  until (ReadLog <> '') or (GetTickCount - Started > StartTimeout);
  raise Exception.Create(Local('tailcat does not start. ', 'tailcat startet nicht. ') + LastLine(ReadLog));
end;

procedure TTunnel.CopyCode;
begin
  Clipboard.AsText := FCode;
end;

procedure TTunnel.ShareCode(const Code: string);
var
  Text: TFileStream;
  Process: TProcessInformation;
begin
  if HostSystem = '' then Exit;
  { Not as an argument, which other users of the computer can see. }
  Text := TFileStream.Create(FFolder + 'code', fmCreate);
  try
    Text.WriteBuffer(PChar(Code)^, Length(Code));
  finally
    Text.Free;
  end;
  Start('"\\?\unix\usr\bin\env" python3 "' + SaveScript('CLIPBOARD', FFolder + 'clipboard.py') + '" "' +
    Native(FFolder + 'code') + '"', FFolder, 0, 0, Process);
  CloseHandle(Process.hThread);
  CloseHandle(Process.hProcess);
end;

procedure TTunnel.Serve;
begin
  FHosting := True;
  Run(Format('serve --key=new %d,%d', [GamePort, LobbyPort]));
end;

procedure TTunnel.Connect(const Code: string);
begin
  FHosting := False;
  Run(Format('forward --key=new --bind=%s %s %d %d', [Loopback, InviteCode(Code), GamePort, LobbyPort]));
end;

function TTunnel.ReadLog: string;
begin
  Result := ReadText(FLog);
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
    CloseHandle(FJob);
    FProcess := 0;
    FJob := 0;
  end;
  if FPipe <> INVALID_HANDLE_VALUE then
  begin
    CloseHandle(FPipe);
    FPipe := INVALID_HANDLE_VALUE;
    FFormerLog := FLog;
  end
  else SysUtils.DeleteFile(FLog);
  FCode := '';
  SetState(tsOff);
end;

procedure TTunnel.Tick;
var
  Log: string;

  function Count(const Text: string): Integer;
  var
    Rest: string;
  begin
    Result := 0;
    Rest := Log;
    while Pos(Text, Rest) > 0 do
    begin
      Inc(Result);
      Delete(Rest, 1, Pos(Text, Rest) + Length(Text) - 1);
    end;
  end;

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
    if not FHosting and (Pos('neither a valid', Log) > 0) then
      FError := Local('This invite code is not complete. Copy it again.',
        'Dieser Einladungscode ist unvollst'#228'ndig. Kopieren Sie ihn noch einmal.')
    else if not FHosting and (Pos('listen on ', Log) > 0) then
      FError := Format(Local('TCP port %d or %d is in use. Close the other launcher or game first.',
        'TCP-Port %d oder %d ist belegt. Schlie'#223'en Sie zuerst den anderen Launcher oder das andere Spiel.'),
        [GamePort, LobbyPort])
    else FError := Local('No internet connection: ', 'Keine Internetverbindung: ') + LastLine(Log);
    SetState(tsFailed);
    Exit;
  end;
  if FState = tsOpen then Exit;
  if FHosting then
  begin
    { Whole lines only. }
    if Pos(' address: ', Log) > 0 then
      FCode := InviteCode(Copy(Log, Pos(' address: ', Log), LastDelimiter(#10, Log) - Pos(' address: ', Log)));
    if FCode <> '' then SetState(tsOpen);
  end
  else if Count('# forwarding ') = 2 then SetState(tsOpen);
end;

initialization
  HostSystem := FindHostSystem;

end.
