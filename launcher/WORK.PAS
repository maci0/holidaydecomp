unit WORK;
{ What can take longer than a blink runs in threads of its own: reading disks, copying, downloads and starting programs.
  The window only shows what they have found. }

interface

uses Windows, Messages, SysUtils, Classes, ASSETS, FETCH, GAMES, TUNNEL;

const
  WM_JOB = WM_USER + 1; { a job is done: LParam is the TJob, which the window frees }
  WM_SOURCE = WM_USER + 2; { a search found something: LParam is a TAssetSource, which the window owns }

type
  { Fill in the fields, then call Resume. }
  TJob = class(TThread)
  private
    FLock: TRTLCriticalSection;
    FText: string;
    FPercent: Integer;
    FCancelled: Boolean;
    FOnDone: TNotifyEvent;
  protected
    Window: HWND;
    procedure Execute; override;
    procedure Work; virtual; abstract; { may raise exceptions }
    { For the window to read. False once the job is cancelled. }
    function Report(Percent: Integer; const Text: string): Boolean;
    function Fetched(Done, Total: Int64): Boolean;
  public
    Error: string; { why it failed, or '' }
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
    procedure Cancel; virtual;
    procedure Progress(var Percent: Integer; var Text: string);
    property Cancelled: Boolean read FCancelled;
    { Runs in the window's thread. }
    property OnDone: TNotifyEvent read FOnDone;
  end;
  { Brings the programs of installed games up to date and surveys the games. }
  TFindGames = class(TJob)
  protected
    procedure Work; override;
  public
    Only: string; { this game alone, or '' for all }
    Base, Home: string;
    Added, Known: TStringList;
    Games: TGames;
    Taken: TStringList; { the names in Home\play }
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
  end;
  { The first job: finds out where the launcher keeps things, reads the settings and then surveys the chosen game, or all
    if there is none. }
  TOpening = class(TFindGames)
  private
    FReady: THandle;
    procedure Prepare;
  protected
    procedure Work; override;
  public
    UserIni, OwnIni: string;
    Settings: TSettings;
    Tunnel: TTunnel; { the window takes it }
    HasTailcat: Boolean;
    Moves: Boolean; { the settings are only beside the program so far }
    Addresses: string; { of this computer }
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
    { Waits for everything but the games. }
    procedure WaitForSettings;
  end;
  { Looks for a game in a folder that the player chose: there, or in the first of its subfolders that has one. }
  TPickGame = class(TJob)
  protected
    procedure Work; override;
  public
    Folder: string;
    Game: string; { its folder, or '' }
  end;
  { Answers two small questions. }
  TGlance = class(TJob)
  protected
    procedure Work; override;
  public
    Path: string;
    NeedAddresses: Boolean;
    Exists: Boolean; { Path does }
    Addresses: string; { of this computer }
  end;
  { Looks for CDs, images and free assets. Every one it finds is a WM_SOURCE. }
  TFindSources = class(TJob)
  protected
    procedure Work; override;
  public
    First, Last: TStringList; { paths to try before and after the images }
    Folders: TStringList; { with images }
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
  end;
  { Opens what the player chose. }
  TOpenSources = class(TJob)
  protected
    procedure Work; override;
  public
    Paths: TStringList;
    Found: TList; { of TAssetSource; those the window does not take are freed }
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
  end;
  { Downloads the free assets and opens them. Found then has them. }
  TDownload = class(TOpenSources)
  private
    FFetchCancel: TFetchCancel;
  protected
    procedure Work; override;
  public
    Url, Target: string;
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
    procedure Cancel; override;
  end;
  TInstall = class(TJob)
  private
    FInto: string;
    function GetInto: string;
    procedure SetInto(const Value: string);
  protected
    procedure Work; override;
  public
    Installer: TInstaller; { the window leaves it alone until the job is done }
    Original: TAssetTypes;
    MayNumber: Boolean; { Into is a proposal: another folder of that name does not matter }
    Game: TGame;
    property Into: string read GetInto write SetInto;
  end;
  { Starts a game. }
  TStart = class(TJob)
  protected
    procedure Work; override;
  public
    Folder, Arguments: string;
    Build: TBuild;
    Hosts: Boolean; { needs the game's port }
    Process: THandle; { the window takes ownership and sets to 0 }
    destructor Destroy; override;
  end;
  { Waits for the end of a game. }
  TWatch = class(TJob)
  private
    FStop: THandle;
  protected
    procedure Work; override;
  public
    Process: THandle;
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
    procedure Cancel; override;
  end;
  { Opens a page in the browser, which can take seconds to appear. }
  TBrowse = class(TJob)
  protected
    procedure Work; override;
  public
    Url: string;
  end;
  { Saves the settings, which a busy disk can delay. }
  TSave = class(TJob)
  protected
    procedure Work; override;
  public
    UserIni, OwnIni: string;
    Settings: TSettings;
    Added, Known: TStringList;
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
  end;
  { Hands an invite code to the clipboard of the system below Wine. }
  TShareCode = class(TJob)
  protected
    procedure Work; override;
  public
    Tunnel: TTunnel;
    Code: string;
  end;
  { Downloads tailcat. }
  TSetUpTunnel = class(TJob)
  private
    FFetchCancel: TFetchCancel;
  protected
    procedure Work; override;
  public
    Tunnel: TTunnel;
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
    procedure Cancel; override;
  end;

const
  HomeFolder = 'Holiday Island'; { in the user's profile }

{ The launcher carries the programs. One that was built later, such as a fresh build, stays. A game gets only the 32-bit
  Classic that its data fits. }
procedure UnpackPrograms(const Folder: string);
{ Whether a program can create files in Folder. }
function CanWrite(const Folder: string): Boolean;
{ Writable folder with complete game data and no 16-bit retail program (whose 16-bit WAVEMIX.DLL must stay untouched). }
function IsWritableDataFolder(const Folder: string): Boolean;

implementation

uses ActiveX, FileCtrl, LOBBY, ShellAPI;

constructor TJob.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(True);
  Window := AWindow;
  FOnDone := OnDone;
  FPercent := -1;
  InitializeCriticalSection(FLock);
end;

destructor TJob.Destroy;
begin
  inherited Destroy;
  DeleteCriticalSection(FLock);
end;

procedure TJob.Execute;
begin
  try
    Work;
  except
    on EAbort do FCancelled := True;
    on E: Exception do Error := E.Message;
  end;
  PostMessage(Window, WM_JOB, 0, Integer(Self));
end;

procedure TJob.Cancel;
begin
  FCancelled := True;
end;

function TJob.Report(Percent: Integer; const Text: string): Boolean;
begin
  EnterCriticalSection(FLock);
  try
    FPercent := Percent;
    FText := Text;
    { The threads share no string. }
    UniqueString(FText);
  finally
    LeaveCriticalSection(FLock);
  end;
  Result := not FCancelled;
end;

procedure TJob.Progress(var Percent: Integer; var Text: string);
begin
  EnterCriticalSection(FLock);
  try
    Percent := FPercent;
    Text := FText;
    UniqueString(Text);
  finally
    LeaveCriticalSection(FLock);
  end;
end;

function TJob.Fetched(Done, Total: Int64): Boolean;
const
  MB = 1024 * 1024;
var
  Pct: Integer;
begin
  if Total > 0 then
  begin
    Pct := Done * 100 div Total;
    if Pct < 0 then Pct := 0 else if Pct > 100 then Pct := 100;
    Result := Report(Pct, Format(Local('%d of %d MB', '%d von %d MB'), [Done div MB, Total div MB]));
  end
  else Result := Report(0, Format('%d MB', [Done div MB]));
end;

procedure UnpackPrograms(const Folder: string);
const
  Names: array[0..3] of string = ('HOLIDAYPLUS.EXE', 'HOLIDAY32E.EXE', 'HOLIDAY32.EXE', 'WAVEMIX.DLL');
  Builds32: array[0..2] of TBuild = (gbPlus, gbEnglish32, gbGerman32);
var
  I, J: Integer;
  Name, Old: string;
  HasData, Keep16Bit: Boolean;
  Data: TGameData;
  Program_: TResourceStream;
  Current: TMemoryStream;
begin
  HasData := DirectoryExists(WithSlash(Folder) + 'DATA');
  if HasData then Data := GameData(Folder);
  Keep16Bit := HasBuild(Folder, gbGerman16) or HasBuild(Folder, gbEnglish16) or
    Is16BitNE(WithSlash(Folder) + 'WAVEMIX.DLL');
  if Keep16Bit then Exit;
  for I := Low(Names) to High(Names) do
  begin
    Name := WithSlash(Folder) + Names[I];
    if (I <= High(Builds32)) and HasData and not Fits(Data, Builds32[I]) then Continue;
    Program_ := TResourceStream.CreateFromID(HInstance, I + 1, RT_RCDATA);
    Current := TMemoryStream.Create;
    try
      try
        if FileExists(Name) then Current.LoadFromFile(Name);
        if ((Current.Size <> Program_.Size) or not CompareMem(Current.Memory, Program_.Memory, Current.Size)) and
          (BuildTime(Current) <= BuildTime(Program_)) then Program_.SaveToFile(Name);
        if I = 0 then
          for J := Low(OldPrograms) to High(OldPrograms) do
          begin
            Old := WithSlash(Folder) + OldPrograms[J];
            if not FileExists(Old) then Continue;
            Current.LoadFromFile(Old);
            if BuildTime(Current) <= BuildTime(Program_) then SysUtils.DeleteFile(Old);
          end;
      except
        { A protected folder or a running game: the pages say what is missing. }
        on EStreamError do;
      end;
    finally
      Current.Free;
      Program_.Free;
    end;
  end;
end;

{ Games with a Win32 program get the current ones, which also keeps LAN players on one version. }
procedure Update(const Folder: string);
begin
  if HasBuild(Folder, gbGerman16) or HasBuild(Folder, gbEnglish16) or
    Is16BitNE(WithSlash(Folder) + 'WAVEMIX.DLL') then Exit;
  if HasBuild(Folder, gbPlus) or HasBuild(Folder, gbEnglish32) or HasBuild(Folder, gbGerman32) or HasOldProgram(Folder) then
    UnpackPrograms(Folder);
end;

function IsWritableDataFolder(const Folder: string): Boolean;
var
  Drive: string;
begin
  Result := False;
  if not HasGameData(Folder) then Exit;
  if HasBuild(Folder, gbGerman16) or HasBuild(Folder, gbEnglish16) or
    Is16BitNE(WithSlash(Folder) + 'WAVEMIX.DLL') then Exit;
  Drive := ExtractFileDrive(ExpandFileName(Folder));
  if (Drive <> '') and (GetDriveType(PChar(Drive + '\')) = DRIVE_CDROM) then Exit;
  Result := CanWrite(Folder);
end;

procedure ActivateDataFolder(const Folder: string);
begin
  if not IsWritableDataFolder(Folder) then Exit;
  UnpackPrograms(Folder);
  try
    PrepareFolder(Folder);
  except
    on EStreamError do;
    on EInOutError do;
  end;
end;

procedure ActivateDataSubfolders(const Parent: string);
var
  Search: TSearchRec;
begin
  if FindFirst(WithSlash(Parent) + '*', faDirectory, Search) <> 0 then Exit;
  try
    repeat
      if (Search.Attr and faDirectory <> 0) and (Search.Name[1] <> '.') then
        ActivateDataFolder(WithSlash(Parent) + Search.Name);
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
end;

constructor TFindGames.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  Added := TStringList.Create;
  Known := TStringList.Create;
  Taken := TStringList.Create;
end;

destructor TFindGames.Destroy;
begin
  inherited Destroy;
  Taken.Free;
  Added.Free;
  Known.Free;
end;

procedure TFindGames.Work;
var
  Found: TStringList;
  I: Integer;
  Search: TSearchRec;
begin
  if FindFirst(Home + 'play\*', faAnyFile, Search) = 0 then
  begin
    repeat Taken.Add(Search.Name) until FindNext(Search) <> 0;
    SysUtils.FindClose(Search);
  end;
  Found := TStringList.Create;
  try
    if Only <> '' then
    begin
      if not IsGame(Only) then ActivateDataFolder(Only);
      if IsGame(Only) then Found.Add(Only);
    end
    else
    begin
      { Data beside the launcher, in play, or in added/known folders becomes playable without re-installing. }
      ActivateDataFolder(Base);
      if CompareText(WithSlash(Home), WithSlash(Base)) <> 0 then ActivateDataFolder(Home);
      if FCancelled then Exit;
      ActivateDataSubfolders(Home + 'play\');
      if CompareText(WithSlash(Home), WithSlash(Base)) <> 0 then ActivateDataSubfolders(Base + 'play\');
      ActivateDataSubfolders(ExtractFilePath(StripSlash(Base)) + 'play\');
      for I := 0 to Added.Count - 1 do
      begin
        if FCancelled then Exit;
        ActivateDataFolder(Added[I]);
        ActivateDataSubfolders(Added[I]);
      end;
      for I := 0 to Known.Count - 1 do
      begin
        if FCancelled then Exit;
        ActivateDataFolder(Known[I]);
      end;
      if FCancelled then Exit;
      FindFolders(Base, Home, Added, Known, Found);
    end;
    SetLength(Games, Found.Count);
    for I := 0 to Found.Count - 1 do
    begin
      if FCancelled then Exit;
      Update(Found[I]);
      Games[I] := Survey(Found[I]);
    end;
  finally
    Found.Free;
  end;
end;

{ Whether a program can create files there. }
function CanWrite(const Folder: string): Boolean;
const
  FILE_FLAG_DELETE_ON_CLOSE = $04000000;
var
  Test: THandle;
  Probe: string;
begin
  Result := False;
  if Folder = '' then Exit;
  Probe := WithSlash(Folder) + Format('.launcher-%u-%u-%u.tmp', [GetCurrentProcessId, GetCurrentThreadId, GetTickCount]);
  Test := CreateFile(PChar(Probe), GENERIC_WRITE, 0, nil, CREATE_NEW,
    FILE_ATTRIBUTE_TEMPORARY or FILE_FLAG_DELETE_ON_CLOSE, 0);
  Result := Test <> INVALID_HANDLE_VALUE;
  if Result then CloseHandle(Test);
end;

function GetLongPathName(Short, Long: PChar; Size: DWORD): DWORD; stdcall; external kernel32 name 'GetLongPathNameA';

{ In the folder for temporary files, where Windows runs a program opened from inside a zip file. }
function IsTemporary(const Folder: string): Boolean;
var
  Temp, Long_: array[0..MAX_PATH] of Char;
  Len: DWORD;
begin
  Result := False;
  Temp[0] := #0;
  Long_[0] := #0;
  Len := GetTempPath(SizeOf(Temp), Temp);
  if (Len = 0) or (Len >= SizeOf(Temp)) then Exit;
  Len := GetLongPathName(Temp, Long_, SizeOf(Long_));
  if (Len = 0) or (Len >= SizeOf(Long_)) then StrCopy(Long_, Temp);
  Result := (CompareText(Copy(Folder, 1, StrLen(Temp)), Temp) = 0) or (CompareText(Copy(Folder, 1, StrLen(Long_)), Long_) = 0);
end;

constructor TOpening.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  FReady := CreateEvent(nil, True, False, nil);
end;

destructor TOpening.Destroy;
begin
  inherited Destroy;
  CloseHandle(FReady);
end;

procedure TOpening.WaitForSettings;
begin
  WaitForSingleObject(FReady, INFINITE);
end;

procedure TOpening.Prepare;
var
  Candidate: string;
  Temp: array[0..MAX_PATH] of Char;
  Len: DWORD;

  function TryHome(const Root: string): Boolean;
  begin
    Result := False;
    if Root = '' then Exit;
    Candidate := WithSlash(Root) + HomeFolder + '\';
    if ForceDirectories(Candidate) and CanWrite(Candidate) then
    begin
      Home := Candidate;
      Result := True;
    end;
  end;

begin
  Home := Base;
  OwnIni := Base + 'LAUNCHER.INI';
  UserIni := GetEnvironmentVariable('APPDATA');
  if UserIni <> '' then
  begin
    UserIni := WithSlash(UserIni) + HomeFolder;
    ForceDirectories(UserIni);
    if CanWrite(UserIni) then UserIni := UserIni + '\LAUNCHER.INI' else UserIni := '';
  end;
  if IsTemporary(Base) or not CanWrite(Base) then
  begin
    { The launcher is in a protected folder, or in one that will be emptied. }
    if not TryHome(GetEnvironmentVariable('LOCALAPPDATA')) and
       not TryHome(GetEnvironmentVariable('APPDATA')) and
       not TryHome(GetEnvironmentVariable('USERPROFILE')) then
    begin
      Len := GetTempPath(SizeOf(Temp), Temp);
      if (Len > 0) and (Len < SizeOf(Temp)) then TryHome(Temp);
    end;
  end;
  { The 16-bit game in this folder needs its own WAVEMIX.DLL. }
  if (Home = Base) and DirectoryExists(Base + 'DATA') and (HasBuild(Base, gbEnglish16) or HasBuild(Base, gbGerman16)) and
    not HasBuild(Base, gbPlus) and not HasBuild(Base, gbEnglish32) and not HasBuild(Base, gbGerman32) and
    not HasOldProgram(Base) then Home := Base + 'Launcher\';
  Tunnel := TTunnel.Create(Home + 'tailcat');
  HasTailcat := Tunnel.Installed;
  Recall(UserIni, OwnIni, Settings, Added, Known);
  Moves := FileExists(OwnIni) and not FileExists(UserIni);
  GermanMessages := Settings.German;
end;

procedure TOpening.Work;
var
  List: TStringList;
  I: Integer;
begin
  try
    Prepare;
  finally
    SetEvent(FReady);
  end;
  { With the chosen game the window can already play. }
  Only := Settings.Folder;
  inherited Work;
  List := TStringList.Create;
  try
    LocalAddresses(List);
    for I := 0 to List.Count - 1 do
      if I < 4 then
      begin
        if I > 0 then Addresses := Addresses + ', ';
        Addresses := Addresses + List[I];
      end;
  finally
    List.Free;
  end;
end;

procedure TPickGame.Work;
var
  Search: TSearchRec;
  Candidate: string;
begin
  Folder := StripSlash(Folder);
  if IsGame(Folder) or IsWritableDataFolder(Folder) then Game := Folder
  else if FindFirst(WithSlash(Folder) + '*', faDirectory, Search) = 0 then
  try
    repeat
      if (Search.Attr and faDirectory <> 0) and (Search.Name[1] <> '.') then
      begin
        Candidate := WithSlash(Folder) + Search.Name;
        if IsGame(Candidate) or IsWritableDataFolder(Candidate) then Game := Candidate;
      end;
    until (Game <> '') or (FindNext(Search) <> 0);
  finally
    SysUtils.FindClose(Search);
  end;
end;

procedure TGlance.Work;
var
  List: TStringList;
  I: Integer;
begin
  Exists := (Path <> '') and (DirectoryExists(Path) or FileExists(Path));
  if not NeedAddresses then Exit;
  List := TStringList.Create;
  try
    LocalAddresses(List);
    for I := 0 to List.Count - 1 do
      if I < 4 then
      begin
        if I > 0 then Addresses := Addresses + ', ';
        Addresses := Addresses + List[I];
      end;
  finally
    List.Free;
  end;
end;

constructor TFindSources.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  First := TStringList.Create;
  Last := TStringList.Create;
  Folders := TStringList.Create;
end;

destructor TFindSources.Destroy;
begin
  inherited Destroy;
  First.Free;
  Last.Free;
  Folders.Free;
end;

procedure TFindSources.Work;
var
  I: Integer;
  Drive: Char;
  Seen: TStringList;
  Source: TAssetSource;

  procedure TryAdd(const Path: string);
  var
    Key: string;
  begin
    if Trim(Path) = '' then Exit;
    Key := StripSlash(ExpandFileName(Path));
    if (Key = '') or (Seen.IndexOf(Key) >= 0) then Exit;
    Seen.Add(Key);
    First.Add(Path);
  end;

  procedure AddImages(const Folder: string);
  var
    Search: TSearchRec;
    Dir: string;
  begin
    if Folder = '' then Exit;
    Dir := WithSlash(Folder);
    if FindFirst(Dir + '*', 0, Search) <> 0 then Exit;
    try
      repeat
        if Pos('|' + LowerCase(ExtractFileExt(Search.Name)) + '|', '|.iso|.mdf|.img|.bin|') > 0 then
          TryAdd(Dir + Search.Name);
      until FindNext(Search) <> 0;
    finally
      SysUtils.FindClose(Search);
    end;
  end;

begin
  Seen := TStringList.Create;
  try
    I := 0;
    while I < First.Count do
    begin
      if (Trim(First[I]) = '') or (Seen.IndexOf(StripSlash(ExpandFileName(First[I]))) >= 0) then First.Delete(I)
      else
      begin
        Seen.Add(StripSlash(ExpandFileName(First[I])));
        Inc(I);
      end;
    end;
    for I := 0 to Folders.Count - 1 do AddImages(Folders[I]);
    for I := 0 to Last.Count - 1 do TryAdd(Last[I]);
    { A drive can take seconds to spin up. }
    for Drive := 'A' to 'Z' do
      if GetDriveType(PChar(Drive + ':\')) = DRIVE_CDROM then TryAdd(Drive + ':\');
  finally
    Seen.Free;
  end;
  for I := 0 to First.Count - 1 do
  begin
    if FCancelled then Exit;
    try
      Source := TAssetSource.Create(First[I]);
      if not PostMessage(Window, WM_SOURCE, 0, Integer(Source)) then Source.Free;
    except
      on Exception do; { not a source }
    end;
  end;
end;

constructor TOpenSources.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  Paths := TStringList.Create;
  Found := TList.Create;
end;

destructor TOpenSources.Destroy;
var
  I: Integer;
begin
  inherited Destroy;
  for I := 0 to Found.Count - 1 do TObject(Found[I]).Free;
  Found.Free;
  Paths.Free;
end;

procedure TOpenSources.Work;
var
  I: Integer;
begin
  for I := 0 to Paths.Count - 1 do
  begin
    if FCancelled then Abort;
    try
      Found.Add(TAssetSource.Create(Paths[I]));
    except
      on E: Exception do Error := E.Message;
    end;
  end;
end;

constructor TDownload.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  FFetchCancel := TFetchCancel.Create;
end;

destructor TDownload.Destroy;
begin
  inherited Destroy;
  FFetchCancel.Free;
end;

procedure TDownload.Cancel;
begin
  inherited Cancel;
  FFetchCancel.AbortNow;
end;

procedure TDownload.Work;
begin
  if FileExists(Target) then
  try
    Found.Add(TAssetSource.Create(Target));
    Exit;
  except
    on Exception do; { damaged or partial: re-download }
  end;
  ForceDirectories(ExtractFileDir(Target));
  Download(Url, Target, Fetched, FFetchCancel);
  if FCancelled then Abort;
  Paths.Add(Target);
  inherited Work;
end;

function TInstall.GetInto: string;
begin
  EnterCriticalSection(FLock);
  try
    Result := FInto;
    UniqueString(Result);
  finally
    LeaveCriticalSection(FLock);
  end;
end;

procedure TInstall.SetInto(const Value: string);
begin
  EnterCriticalSection(FLock);
  try
    FInto := Value;
    UniqueString(FInto);
  finally
    LeaveCriticalSection(FLock);
  end;
end;

procedure TInstall.Work;
var
  Base_, Name: string;
  Number: Integer;
begin
  Base_ := StripSlash(Into);
  Name := Base_;
  Number := 1;
  while MayNumber and (DirectoryExists(Name) or FileExists(Name) or FileExists(Name + '.lock') or
    DirectoryExists(Name + Unfinished)) do
  begin
    Inc(Number);
    Name := Base_ + '-' + IntToStr(Number);
  end;
  Into := Name;
  Installer.AddPrograms := UnpackPrograms;
  Installer.Install('', Name, Original, Report);
  Game := Survey(Name);
end;

destructor TStart.Destroy;
begin
  inherited Destroy;
  if Process <> 0 then CloseHandle(Process);
end;

procedure TStart.Work;
const
  { 16-bit programs need a 32-bit Windows. }
  ERROR_EXE_MACHINE_TYPE_MISMATCH = 216;
var
  Startup: TStartupInfo;
  Info: TProcessInformation;
  Code: DWORD;
begin
  if Hosts and IsListening(GamePort) then
    raise Exception.CreateFmt(Local('TCP port %d is in use. Close the other game first.',
      'TCP-Port %d ist belegt. Schlie'#223'en Sie zuerst das andere Spiel.'), [GamePort]);
  try
    PrepareFolder(Folder);
  except
    on EStreamError do
      if Build <> gbPlus then
        raise Exception.Create(Folder + Local(' cannot be written to.', ' ist schreibgesch'#252'tzt.'));
  end;
  FillChar(Startup, SizeOf(Startup), 0);
  Startup.cb := SizeOf(Startup);
  if not CreateProcess(nil, PChar('"' + WithSlash(Folder) + Builds[Build].FileName + '" ' + Arguments), nil, nil, False,
    CREATE_DEFAULT_ERROR_MODE, nil, PChar(WithSlash(Folder)), Startup, Info) then
  begin
    Code := GetLastError;
    Error := SysErrorMessage(Code);
    if not Builds[Build].Win32 and (Code in [ERROR_BAD_EXE_FORMAT, ERROR_EXE_MACHINE_TYPE_MISMATCH]) then
      Error := Local('This Windows cannot run 16-bit programs. Choose a 32-bit version, or install one from this folder.',
        'Dieses Windows kann keine 16-Bit-Programme starten. W'#228'hlen Sie eine 32-Bit-Version oder installieren Sie ' +
        'eine aus diesem Ordner.');
    Error := Builds[Build].FileName + ': ' + Error;
    Exit;
  end;
  CloseHandle(Info.hThread);
  Process := Info.hProcess;
end;

constructor TWatch.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  FStop := CreateEvent(nil, True, False, nil);
end;

destructor TWatch.Destroy;
begin
  inherited Destroy;
  CloseHandle(FStop);
end;

procedure TWatch.Cancel;
begin
  inherited Cancel;
  SetEvent(FStop);
end;

procedure TWatch.Work;
var
  Handles: array[0..1] of THandle;
begin
  Handles[0] := Process;
  Handles[1] := FStop;
  WaitForMultipleObjects(2, @Handles, False, INFINITE);
end;

procedure TBrowse.Work;
begin
  CoInitialize(nil);
  try
    if ShellExecute(0, 'open', PChar(Url), nil, nil, SW_SHOWNORMAL) <= 32 then
      raise Exception.Create(Local('Open this page in your browser: ', #214'ffnen Sie diese Seite in Ihrem Browser: ') + Url);
  finally
    CoUninitialize;
  end;
end;

constructor TSave.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  Added := TStringList.Create;
  Known := TStringList.Create;
end;

destructor TSave.Destroy;
begin
  inherited Destroy;
  Added.Free;
  Known.Free;
end;

procedure TSave.Work;
begin
  Remember(UserIni, OwnIni, Settings, Added, Known);
end;

procedure TShareCode.Work;
begin
  Tunnel.ShareCode(Code);
end;

constructor TSetUpTunnel.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  FFetchCancel := TFetchCancel.Create;
end;

destructor TSetUpTunnel.Destroy;
begin
  inherited Destroy;
  FFetchCancel.Free;
end;

procedure TSetUpTunnel.Cancel;
begin
  inherited Cancel;
  FFetchCancel.AbortNow;
end;

procedure TSetUpTunnel.Work;
begin
  Tunnel.Install(Fetched, FFetchCancel);
end;

end.
