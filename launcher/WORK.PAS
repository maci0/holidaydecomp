unit WORK;
{ What can take longer than a blink runs in threads of its own: reading disks, copying, downloads and starting programs.
  The window only shows what they have found. }

interface

uses Windows, Messages, SysUtils, Classes, ASSETS, GAMES, TUNNEL;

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
    procedure Cancel;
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
    constructor Create(AWindow: HWND; OnDone: TNotifyEvent);
    destructor Destroy; override;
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
  protected
    procedure Work; override;
  public
    Url, Target: string;
  end;
  TInstall = class(TJob)
  protected
    procedure Work; override;
  public
    Installer: TInstaller; { the window leaves it alone until the job is done }
    Original: TAssetTypes;
    Into: string;
    Game: TGame;
  end;
  { Starts a game. }
  TStart = class(TJob)
  protected
    procedure Work; override;
  public
    Folder, Arguments: string;
    Build: TBuild;
    Process: THandle; { the window closes it }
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
  { Downloads tailcat. }
  TSetUpTunnel = class(TJob)
  protected
    procedure Work; override;
  public
    Tunnel: TTunnel;
  end;

{ The launcher carries the programs. One that was built later, such as a fresh build, stays. A game gets only the 32-bit
  Classic that its data fits. }
procedure UnpackPrograms(const Folder: string);

implementation

uses FETCH;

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
  FPercent := Percent;
  FText := Text;
  { The threads share no string. }
  UniqueString(FText);
  LeaveCriticalSection(FLock);
  Result := not FCancelled;
end;

procedure TJob.Progress(var Percent: Integer; var Text: string);
begin
  EnterCriticalSection(FLock);
  Percent := FPercent;
  Text := FText;
  UniqueString(Text);
  LeaveCriticalSection(FLock);
end;

function TJob.Fetched(Done, Total: Int64): Boolean;
const
  MB = 1024 * 1024;
begin
  if Total > 0 then
    Result := Report(Done * 100 div Total, Format(Local('%d of %d MB', '%d von %d MB'), [Done div MB, Total div MB]))
  else Result := Report(0, Format('%d MB', [Done div MB]));
end;

procedure UnpackPrograms(const Folder: string);
const
  Names: array[0..3] of string = ('HOLIDAYPLUS.EXE', 'HOLIDAY32E.EXE', 'HOLIDAY32.EXE', 'WAVEMIX.DLL');
  Builds32: array[0..2] of TBuild = (gbPlus, gbEnglish32, gbGerman32);
var
  I, J: Integer;
  Name, Old: string;
  Program_: TResourceStream;
  Current: TMemoryStream;
begin
  for I := Low(Names) to High(Names) do
  begin
    Name := WithSlash(Folder) + Names[I];
    if (I <= High(Builds32)) and DirectoryExists(WithSlash(Folder) + 'DATA') and
      not Fits(GameData(Folder), Builds32[I]) then Continue;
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

{ Games with a program of the launcher get the current one, which also keeps LAN players on one version. }
procedure Update(const Folder: string);
begin
  if HasBuild(Folder, gbPlus) or HasOldProgram(Folder) then UnpackPrograms(Folder);
end;

constructor TFindGames.Create(AWindow: HWND; OnDone: TNotifyEvent);
begin
  inherited Create(AWindow, OnDone);
  Added := TStringList.Create;
  Known := TStringList.Create;
end;

destructor TFindGames.Destroy;
begin
  inherited Destroy;
  Added.Free;
  Known.Free;
end;

procedure TFindGames.Work;
var
  Found: TStringList;
  I: Integer;
begin
  Found := TStringList.Create;
  try
    if Only <> '' then
    begin
      if IsGame(Only) then Found.Add(Only);
    end
    else
    begin
      { Data beside the launcher becomes a game. }
      if DirectoryExists(Home + 'DATA') then UnpackPrograms(Home);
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

  procedure AddImages(const Folder: string);
  var
    Search: TSearchRec;
  begin
    if FindFirst(Folder + '*', 0, Search) <> 0 then Exit;
    repeat
      if Pos('|' + LowerCase(ExtractFileExt(Search.Name)) + '|', '|.iso|.mdf|.img|.bin|') > 0 then
        First.Add(Folder + Search.Name);
    until FindNext(Search) <> 0;
    SysUtils.FindClose(Search);
  end;

begin
  for I := 0 to Folders.Count - 1 do AddImages(Folders[I]);
  First.AddStrings(Last);
  { A drive can take seconds to spin up. }
  for Drive := 'A' to 'Z' do
    if GetDriveType(PChar(Drive + ':\')) = DRIVE_CDROM then First.Add(Drive + ':\');
  for I := 0 to First.Count - 1 do
  begin
    if FCancelled then Exit;
    try
      PostMessage(Window, WM_SOURCE, 0, Integer(TAssetSource.Create(First[I])));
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
  try
    Found.Add(TAssetSource.Create(Paths[I]));
  except
    on E: Exception do Error := E.Message;
  end;
end;

procedure TDownload.Work;
begin
  if not IsSource(Target) then
  begin
    ForceDirectories(ExtractFileDir(Target));
    Download(Url, Target, Fetched);
  end;
  Paths.Add(Target);
  inherited Work;
end;

procedure TInstall.Work;
begin
  { UnpackPrograms brings the programs. }
  Installer.Install('', Into, Original, Report);
  UnpackPrograms(Into);
  Game := Survey(Into);
  if Game.Missing[gbPlus] = '' then Exit;
  RemoveTree(Into);
  raise Exception.Create(Local('Cannot write ', 'Nicht beschreibbar: ') + WithSlash(Into) + Game.Missing[gbPlus]);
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
  PrepareFolder(Folder);
  FillChar(Startup, SizeOf(Startup), 0);
  Startup.cb := SizeOf(Startup);
  if not CreateProcess(nil, PChar('"' + WithSlash(Folder) + Builds[Build].FileName + '" ' + Arguments), nil, nil, False,
    CREATE_DEFAULT_ERROR_MODE, nil, PChar(Folder), Startup, Info) then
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

procedure TSetUpTunnel.Work;
begin
  Tunnel.Install(Fetched);
end;

end.
