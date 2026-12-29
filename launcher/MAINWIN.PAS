unit MAINWIN;
{ The launcher's window: a poster with a boarding pass on it. The pass has a page for each tab, and its stub always
  holds the one main action of that page. Refresh_ brings the items and the picture in line with the state. No click,
  key or drawing asks the disk or starts a program: that is for the jobs of WORK, which report here. }

interface

uses Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, ExtCtrls, ASSETS, FLAT, GAMES, LOBBY, PAINT,
  TUNNEL,
  WORK;

const
  WM_DPICHANGED = $02E0;
  WM_LISTEN = WM_USER + 11;

type
  TPage = (pgPlay, pgLan, pgSettings, pgInstall);
  { What the stub does. }
  TAction = (acNone, acPlay, acPlayExisting, acGet, acLocate, acInstallPage, acInstall, acBuild, acSource, acOpenLobby,
    acCopyCode, acStart, acReady);
  TChosen = procedure(Index: Integer) of object;
  TKey128 = record
    A, B, C, D: Cardinal;
  end;
  TStageSnap = record
    Key: TKey128;
    Wide: Boolean;
    Sheet: TSheet;
  end;
  TMainForm = class(TPoster)
  private
    FBase, FOwnIni, FUserIni: string;
    FHome: string; { for games and downloads: FBase if it can be written }
    FSettings: TSettings;
    FAdded, FKnown: TStringList;
    FLobby: TLobby;
    FTunnel: TTunnel; { for a lobby over the internet }
    FDialing: Boolean; { joins once the tunnel is open }
    FCopied: Boolean; { the invite code of this lobby }
    FHasTailcat: Boolean;
    FThen: TNotifyEvent; { after tailcat is there }
    { Jobs report to FJobs, which lives as long as the program. }
    FJobs: HWND;
    FRunning: TList; { every job }
    FFinding: TFindGames;
    FSearch: TFindSources;
    FSearched: Boolean; { at least once }
    FSearchStart: DWORD;
    FImpatient: Boolean; { it takes long, and the page has been told }
    FWork: TJob; { the download or installation that is running }
    FStarting: TStart;
    FSaving: TJob;
    FGlance: TGlance;
    FWatch: TWatch;
    FSharing: TShareCode;
    FPicking: TPickGame;
    FRemovedPaths: TStringList;
    FQuietOpen: Boolean;
    { The installed games. }
    FGames: TGames;
    FOffered: TGames; { those in the open list, which stays when a survey ends }
    FSurveyed: Boolean; { FGames is complete }
    FLost: string; { the chosen folder, if no game is there and none elsewhere }
    FInstaller: TInstaller;
    FOriginal: TAssetTypes;
    FMix: Boolean; { choose by type }
    FEdition: TEdition; { chosen on the Install page, or edAll for the best one }
    FPreferOriginal: Boolean; { no source was chosen before the search }
    FWantOriginal, FChoseKind: Boolean; { the choice of the first start }
    FThenPlay: Boolean; { after the installation }
    FTarget: string; { chosen for the next installation, else '' }
    FDefaultTarget, FProblem, FPlanProblem, FProblemKey: string;
    FTaken: TStringList; { names in FHome\play }
    { What the last glance was at and saw. }
    FSeen, FAddresses: string;
    FSeenExists, FAddressesChecked: Boolean;
    { The files to play with, chosen on the Play page. }
    FWish: TAssetTypes;
    FUnfolded: Boolean; { the choice by type is open }
    FNew: Boolean; { no installed game has these files; Play installs it }
    FChoice: TChoice; { what that takes }
    FLack, FNewFolder: string;
    FNewBytes: Int64;
    FNote, FFindText: string; { a failure to show on the page, or '' }
    FNoteIsError: Boolean;
    FGame: THandle;
    FMode: TMode;
    FLanFolder: string; { of the lobby }
    FOpened, FClosing, FOtherSize: Boolean;
    { The window. }
    FPage: TPage;
    FAction: TAction;
    FPainter: TPainter; { at work on a new size }
    FScene: TSheet; { the picture and the title }
    FBoards: array[Boolean] of TSheet; { the same with an empty pass, narrow or wide }
    FStageCache: array[0..11] of TStageSnap;
    FStageNext: Integer;
    FPassCache: array[0..15] of TStageSnap;
    FPassNext: Integer;
    FShownPageSig: TKey128;
    FCurPageSig: TKey128;
    FLastStubKey: TKey128;
    FHasShownSig, FHasCurSig, FHasStubKey: Boolean;
    FPlayShown, FLanShown, FSettingsShown, FInstallShown: Boolean;
    FShownWide, FShownTorn: Boolean;
    FStageSynced: Boolean;
    FChoicesForInstall: Boolean;
    FTabZoom: Double;
    FTabGerman: Boolean;
    FTabWidths: array[Boolean, TPage] of Double;
    FDirty: Boolean; { the settings are not saved }
    FTimer, FTearTimer: TTimer;
    FTicks: Integer;
    FTear: Double; { 0 with the stub on the pass, 1 once it is off }
    FTearStart: DWORD;
    FTornText: string;
    FMenu: TRoll;
    FMenuHandler: TChosen;
    FTabs: array[TPage] of TFlat;
    FLanguages: array[Boolean] of TFlat;
    FStub: TFlat;
    { Play }
    FGameDrop, FBuildDrop, FLook, FAgain: TFlat;
    FKinds: array[Boolean] of TFlat;
    FHelpers: array[0..2] of TFlat;
    FCancel: TFlat;
    { Multiplayer }
    FName, FAddress, FCode, FSay: TField;
    FLobbies, FChat: TRoll;
    FNets: array[Boolean] of TFlat;
    FLanGame, FJoinAddress, FJoinCode, FLeave, FUnready, FSend: TFlat;
    { Settings }
    FSize, FFrames: TFlat;
    FSizeText: TField;
    FScales, FMapScales: array[1..2] of TFlat;
    FChecks: array[0..3] of TFlat;
    { Install }
    FSourceButtons: array[TSourceKind] of TFlat;
    FAdders: array[0..1] of TFlat;
    FEditionDrop: TFlat;
    FUses: array[0..2] of TFlat;
    FAssets: array[TAssetType, Boolean] of TFlat;
    FTargetText: TField;
    FBrowse: TFlat;
    function T(const English, German: string): string;
    procedure AddFlat(var Control: TFlat; Kind: TFlatKind; Click: TNotifyEvent; Tag: Integer = 0);
    procedure AddField(var Field: TField; MaxLength: Integer; Change, Enter: TNotifyEvent);
    procedure AddRoll(var Roll: TRoll; Kind: TRollKind; Pick: TNotifyEvent);
    procedure CreateControls;
    procedure SetZoom(Dpi: Integer; TargetRect: PRect = nil);
    procedure TakePicture;
    procedure ClearStageCache;
    function PageSignature: TKey128;
    function StubSignature: TKey128;
    function PassSignature(const PageSig, StubSig: TKey128): TKey128;
    function PassRect(Wide: Boolean): TRect;
    procedure ComposeStage;
    procedure Arrange;
    procedure Refresh_;
    function Busy: Boolean;
    procedure KeepTicking;
    procedure FocusStub;
    procedure RefreshStub;
    procedure RefreshPlay;
    procedure RefreshLan;
    procedure RefreshSettings;
    procedure RefreshInstall;
    procedure RefreshChoices(Page, Mix: Boolean; Left, Top, Wide, RowTop, RowStep: Double; Original: TAssetTypes);
    procedure ComposePlay;
    procedure ComposeWork;
    procedure ComposeFirst;
    procedure ComposeLan;
    procedure ComposeRoom;
    procedure ComposeSettings;
    procedure ComposeInstall;
    procedure ShowPage(Page: TPage);
    function PassWide: Double;
    procedure Say_(const Text: string; IsError: Boolean = True);
    procedure SayAsync(const Text: string; PreferPlay: Boolean; IsError: Boolean = True);
    procedure Changed;
    procedure NoteSources;
    procedure Save;
    { Jobs }
    procedure Run(Job: TJob);
    procedure JobMessage(var Msg: TMessage);
    procedure FindGames(const Only: string = '');
    procedure GamesFound(Sender: TObject);
    procedure Glance;
    procedure GlanceDone(Sender: TObject);
    procedure SearchSources;
    procedure SearchDone(Sender: TObject);
    procedure SourceFound(Source: TAssetSource);
    procedure OpenSources(Paths: TStrings; Go: Boolean);
    procedure OpenSource(const Path: string; Go: Boolean);
    procedure SourcesOpened(Sender: TObject);
    procedure GoOn(Sender: TObject);
    procedure InstallDone(Sender: TObject);
    procedure TunnelSetUp(Sender: TObject);
    procedure Started(Sender: TObject);
    procedure BrowserOpened(Sender: TObject);
    procedure CodeShared(Sender: TObject);
    { Games }
    function Current: Integer;
    function SameInstall: Integer;
    function ExistingInstall: Integer;
    function LanGame: Integer;
    function GameLanguage(const Game: TGame; Build: TBuild; var German: Boolean): Boolean;
    function HasOriginal: Boolean;
    function Editions: TEditions;
    function InstallEdition: TEdition;
    function FirstStart: Boolean;
    function PlayJob: Boolean;
    function Searching: Boolean;
    function MixTop: Double;
    function MixRow: Double;
    procedure Wish(Original: TAssetTypes);
    procedure Decide;
    function NewFolder(Original: TAssetTypes): string;
    function ShortPath(const Path: string): string;
    function PickFolder(const Title: string; var Folder: string): Boolean;
    procedure PickGame;
    procedure GamePicked(Sender: TObject);
    procedure Launch(Index: Integer; Build: TBuild; Mode: TMode; const Address: string; const Guest: string = '');
    procedure GameOver(Sender: TObject);
    procedure Tear(Sender: TObject);
    procedure Tick(Sender: TObject);
    procedure Offer(Button: TFlat; Items: array of string; Selected: Integer; Handler: TChosen);
    procedure MenuPick(Sender: TObject);
    { Clicks }
    procedure StubClick(Sender: TObject);
    procedure TabClick(Sender: TObject);
    procedure LanguageClick(Sender: TObject);
    procedure GameClick(Sender: TObject);
    function TakeGame(Index: Integer): Boolean;
    procedure GameChosen(Index: Integer);
    procedure LanGameClick(Sender: TObject);
    procedure LanGameChosen(Index: Integer);
    procedure BuildClick(Sender: TObject);
    procedure BuildChosen(Index: Integer);
    procedure LookClick(Sender: TObject);
    procedure AgainClick(Sender: TObject);
    procedure KindClick(Sender: TObject);
    procedure NameChange(Sender: TObject);
    procedure NetClick(Sender: TObject);
    procedure LobbyPick(Sender: TObject);
    procedure AddressChange(Sender: TObject);
    procedure AddressEnter(Sender: TObject);
    procedure AddressClick(Sender: TObject);
    procedure CodeEnter(Sender: TObject);
    procedure CodeClick(Sender: TObject);
    procedure SayClick(Sender: TObject);
    procedure LeaveClick(Sender: TObject);
    procedure UnreadyClick(Sender: TObject);
    procedure SizeClick(Sender: TObject);
    procedure SizeChosen(Index: Integer);
    procedure SizeChange(Sender: TObject);
    procedure ScaleClick(Sender: TObject);
    procedure FramesClick(Sender: TObject);
    procedure FramesChosen(Index: Integer);
    procedure CheckClick(Sender: TObject);
    procedure ImageClick(Sender: TObject);
    procedure SourceClick(Sender: TObject);
    procedure SourceButtonClick(Sender: TObject);
    procedure ArchiveClick(Sender: TObject);
    procedure ArchiveChosen(Index: Integer);
    procedure EditionClick(Sender: TObject);
    procedure EditionChosen(Index: Integer);
    procedure UseClick(Sender: TObject);
    procedure AssetClick(Sender: TObject);
    procedure TargetChange(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure Download(Play: Boolean);
    procedure Install(Original: TAssetTypes; const Into: string; Play: Boolean);
    { Lobby }
    function LobbyReady: Boolean;
    procedure CreateLobby(Sender: TObject);
    procedure JoinHost(const Address: string; Patience: DWORD = GreetingTimeout);
    procedure Connect(Sender: TObject);
    function SetUpTunnel(Next: TNotifyEvent): Boolean;
    procedure TunnelChange(Sender: TObject);
    procedure LobbyChange(Sender: TObject);
    procedure LobbyChat(const Text: string);
    procedure LobbyLeft(const Text: string);
    procedure LobbyLaunch(Sender: TObject);
    { Messages }
    procedure DropFiles(var Msg: TWMDropFiles); message WM_DROPFILES;
    procedure DeviceChange(var Msg: TMessage); message WM_DEVICECHANGE;
    procedure DpiChanged(var Msg: TMessage); message WM_DPICHANGED;
    procedure Listen(var Msg: TMessage); message WM_LISTEN;
    procedure Activated(Sender: TObject);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure Compose; override;
    function TryFastPage(var FastArea: TRect): Boolean; override;
    procedure AfterPageRender(const Area: TRect); override;
    procedure EnsureStage(const Area: TRect); override;
    function UseKey(Key: Word): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function CloseQuery: Boolean; override;
    function AtRest: Boolean; { no job is running }
  end;

implementation

uses ActiveX, Dialogs, MultiMon, ShellAPI, ShlObj;

const
  UnitsWide = 1200;
  UnitsHigh = 648;
  Inner = PassLeft + Padding; { left end of what is printed }
  MixStep = 45; { between the types of files on the Play page }
  SourceStep = 44; { between the sources on the Install page }
  Sizes: array[0..9] of string = ('', '1024x768', '1280x720', '1280x960', '1600x1000', '1920x1080', '2560x1440',
    '3440x1440', '3840x2160', '7680x4320');
  FrameChoices: array[0..6] of Integer = (0, 10, 30, 60, 120, 144, 240);
  TicksPerSecond = 10;
  TearTime = 420; { ms }
  { A CD drive can take long to spin up. Then the first start offers the download, too. }
  SearchPatience = 3000;
  SearchAgain = 3000;
  SavePatience = 2000;
  { tailcat gives up on a host after 10 seconds. }
  InternetPatience = 20000;
  FreeImage = 'holiday-free.iso';
  FreeUrl = 'https://github.com/maci0/holidaydecomp/releases/download/v0.23.0/' + FreeImage;
  FreeSize = '540'#160'MB';
  { For the chosen game, before the window opens without it. }
  OpeningPatience = 80;

constructor TMainForm.Create(AOwner: TComponent);
var
  I: Integer;
  Paths: TStringList;
  Opening: TOpening;
  Done: TMsg;
begin
  { No form resource: every item is created here. }
  inherited CreateNew(AOwner);
  Caption := 'Holiday Island';
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu, biMinimize];
  Position := poDesigned;
  { An empty CD drive is no reason for a message. }
  SetErrorMode(SEM_FAILCRITICALERRORS);
  FRunning := TList.Create;
  FAdded := TStringList.Create;
  FKnown := TStringList.Create;
  FTaken := TStringList.Create;
  FRemovedPaths := TStringList.Create;
  FInstaller := TInstaller.Create;
  FJobs := AllocateHWnd(JobMessage);
  { One thread reads the settings and the game, one prepares the picture, and this one creates the window. }
  FBase := ExtractFilePath(ParamStr(0));
  Opening := TOpening.Create(FJobs, GamesFound);
  Opening.Base := FBase;
  FFinding := Opening;
  Run(Opening);
  Font.Name := LoadFont;
  if Font.Name = '' then Font.Name := 'Tahoma';
  Font.Color := TColor(InkToColorRef(ikInk));
  CreateControls;
  FPlayShown := True;
  FLanShown := True;
  FSettingsShown := True;
  FInstallShown := True;
  SetZoom(0);
  Left := Screen.WorkAreaLeft + (Screen.WorkAreaWidth - Width) div 2;
  Top := Screen.WorkAreaTop + (Screen.WorkAreaHeight - Height) div 2;
  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.OnTimer := Tick;
  FTearTimer := TTimer.Create(Self);
  FTearTimer.Enabled := False;
  FTearTimer.Interval := 10;
  FTearTimer.OnTimer := Tear;
  FLobby := TLobby.Create;
  FLobby.OnChange := LobbyChange;
  FLobby.OnChat := LobbyChat;
  FLobby.OnLeft := LobbyLeft;
  FLobby.OnLaunch := LobbyLaunch;
  Opening.WaitForSettings;
  FHome := Opening.Home;
  FOwnIni := Opening.OwnIni;
  FUserIni := Opening.UserIni;
  FSettings := Opening.Settings;
  FAdded.Assign(Opening.Added);
  FKnown.Assign(Opening.Known);
  FTunnel := Opening.Tunnel;
  if FTunnel <> nil then FTunnel.OnChange := TunnelChange;
  FHasTailcat := Opening.HasTailcat;
  FDirty := Opening.Moves;
  if FSettings.PlayerName = '' then FSettings.PlayerName := CleanText(GetEnvironmentVariable('USERNAME'), MaxName);
  if FSettings.PlayerName = '' then FSettings.PlayerName := T('Player', 'Spieler');
  FName.Text := FSettings.PlayerName;
  FAddress.Text := FSettings.HostAddress;
  TakePicture;
  Application.OnActivate := Activated;
  { Usually it takes a few milliseconds to find the game, so the window opens with it. }
  if (WaitForSingleObject(Opening.Handle, OpeningPatience) = WAIT_OBJECT_0) and
    PeekMessage(Done, FJobs, WM_JOB, WM_JOB, PM_REMOVE) then DispatchMessage(Done);
  Refresh_;
  { Images and folders dropped on the launcher's icon arrive as arguments. }
  if ParamCount = 0 then Exit;
  ShowPage(pgInstall);
  Paths := TStringList.Create;
  try
    for I := 1 to ParamCount do Paths.Add(ParamStr(I));
    OpenSources(Paths, False);
  finally
    Paths.Free;
  end;
end;

destructor TMainForm.Destroy;
var
  I: Integer;
  Stuck: Boolean;
  Msg: TMsg;
begin
  Application.OnActivate := nil;
  if FLobby <> nil then FLobby.OnChange := nil;
  if FTunnel <> nil then FTunnel.OnChange := nil;
  Stuck := False;
  if FRunning <> nil then
  begin
    for I := 0 to FRunning.Count - 1 do TJob(FRunning[I]).Cancel;
    for I := 0 to FRunning.Count - 1 do
      Stuck := Stuck or (WaitForSingleObject(TJob(FRunning[I]).Handle, 1000) <> WAIT_OBJECT_0);
  end;
  if FGame <> 0 then
  begin
    CloseHandle(FGame);
    FGame := 0;
  end;
  FLobby.Free;
  { A thread that waits for a dead drive cannot be stopped. Everything is saved; avoid freeing FTunnel under it. }
  if Stuck then TerminateProcess(GetCurrentProcess, 0);
  FTunnel.Free;
  if FJobs <> 0 then
  begin
    while PeekMessage(Msg, FJobs, WM_SOURCE, WM_SOURCE, PM_REMOVE) do TAssetSource(Msg.LParam).Free;
    DeallocateHWnd(FJobs);
    FJobs := 0;
  end;
  if FRunning <> nil then
  begin
    for I := 0 to FRunning.Count - 1 do TJob(FRunning[I]).Free;
    FRunning.Free;
  end;
  FInstaller.Free;
  FAdded.Free;
  FKnown.Free;
  FTaken.Free;
  FRemovedPaths.Free;
  FPainter.Free;
  ClearStageCache;
  FScene.Free;
  FBoards[False].Free;
  FBoards[True].Free;
  inherited Destroy;
end;

procedure TMainForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WinClassName := 'HolidayLauncher';
  { Without the hidden application window as owner: under Wine 11 it kept the keyboard focus with some window
    managers. }
  Params.WndParent := 0;
  Params.ExStyle := Params.ExStyle or WS_EX_APPWINDOW;
end;

procedure TMainForm.CreateWnd;
const
  DWMWA_CAPTION_COLOR = 35;
  DWMWA_TEXT_COLOR = 36;
var
  Lib: HMODULE;
  SetAttribute: function(Window: HWND; Attribute: DWORD; Value: Pointer; Bytes: DWORD): HRESULT; stdcall;
  Color: TColorRef;
begin
  inherited CreateWnd;
  DragAcceptFiles(Handle, True);
  { Windows 11 paints the title bar in the sand header's colour. Older ones refuse. }
  Lib := LoadLibrary('dwmapi.dll');
  if Lib = 0 then Exit;
  try
    @SetAttribute := GetProcAddress(Lib, 'DwmSetWindowAttribute');
    if not Assigned(SetAttribute) then Exit;
    Color := InkToColorRef(ikSand);
    SetAttribute(Handle, DWMWA_CAPTION_COLOR, @Color, SizeOf(Color));
    Color := InkToColorRef(ikInk);
    SetAttribute(Handle, DWMWA_TEXT_COLOR, @Color, SizeOf(Color));
  finally
    FreeLibrary(Lib);
  end;
end;

function TMainForm.CloseQuery: Boolean;
var
  Saved: Integer;
  SaveDone: Boolean;
begin
  if not FClosing and (FGame <> 0) and (FMode <> gmSolo) and (FTunnel <> nil) and (FTunnel.State <> tsOff) then
  begin
    Saved := BeginModal;
    try
      Result := MessageBox(Handle, PChar(T(
        'The game is connected through the launcher. Closing the launcher disconnects the players.',
        'Das Spiel ist '#252'ber den Launcher verbunden. Wenn Sie ihn schlie'#223'en, werden die Spieler getrennt.')),
        'Holiday Island', MB_OKCANCEL or MB_ICONWARNING) = IDOK;
    finally
      EndModal(Saved);
    end;
    if not Result then Exit;
  end;
  SaveDone := True;
  if FSaving <> nil then SaveDone := WaitForSingleObject(FSaving.Handle, SavePatience) = WAIT_OBJECT_0;
  if FDirty and SaveDone then
  begin
    NoteSources;
    Remember(FUserIni, FOwnIni, FSettings, FAdded, FKnown);
  end;
  Result := (FWork = nil) and (FStarting = nil);
  if Result then Exit;
  { The window closes once the job has cleaned up. }
  FClosing := True;
  if FLobby <> nil then FLobby.Leave;
  if FWork <> nil then FWork.Cancel;
  Refresh_;
end;

function TMainForm.AtRest: Boolean;
begin
  Result := FRunning.Count = 0;
end;

{ Tick saves a moment later, so that ten quick clicks write one file. }
procedure TMainForm.Changed;
begin
  FDirty := True;
  KeepTicking;
end;

{ A source that a search has not reached yet stays. }
procedure TMainForm.NoteSources;
var
  Kind: TSourceKind;
begin
  FDirty := False;
  for Kind := Low(TSourceKind) to High(TSourceKind) do
    if (FInstaller.SourcePath(Kind) <> '') or FSearched and (FSearch = nil) then
      FSettings.Sources[Ord(Kind)] := FInstaller.SourcePath(Kind);
end;

procedure TMainForm.Save;
begin
  { One at a time: Tick comes back. }
  if FSaving <> nil then Exit;
  NoteSources;
  FSaving := TSave.Create(FJobs, nil);
  with TSave(FSaving) do
  begin
    UserIni := FUserIni;
    OwnIni := FOwnIni;
    Settings := FSettings;
    Added.Assign(FAdded);
    Known.Assign(FKnown);
  end;
  Run(FSaving);
end;

function TMainForm.T(const English, German: string): string;
begin
  Result := Local(English, German);
end;

procedure TMainForm.AddFlat(var Control: TFlat; Kind: TFlatKind; Click: TNotifyEvent; Tag: Integer);
begin
  Control := TFlat.Create(Self);
  Control.Kind := Kind;
  Control.OnClick := Click;
  Control.Tag := Tag;
end;

procedure TMainForm.AddField(var Field: TField; MaxLength: Integer; Change, Enter: TNotifyEvent);
begin
  Field := TField.Create(Self);
  Field.MaxLength := MaxLength;
  Field.OnChange := Change;
  Field.OnEnter := Enter;
end;

procedure TMainForm.AddRoll(var Roll: TRoll; Kind: TRollKind; Pick: TNotifyEvent);
begin
  Roll := TRoll.Create(Self);
  Roll.Kind := Kind;
  Roll.OnPick := Pick;
end;

{ In the order of the Tab key. }
procedure TMainForm.CreateControls;
var
  Page: TPage;
  Kind: TSourceKind;
  Asset: TAssetType;
  Second: Boolean;
  I: Integer;
begin
  AddFlat(FStub, fkStub, StubClick);
  AddFlat(FCancel, fkQuiet, CancelClick);
  for Second := True downto False do AddFlat(FKinds[Second], fkPick, KindClick, Ord(Second));
  for I := 0 to High(FUses) do AddFlat(FUses[I], fkChoice, UseClick, I);
  FUses[0].Segment := sgLeft;
  FUses[1].Segment := sgMiddle;
  FUses[2].Segment := sgRight;
  for Asset := Low(TAssetType) to High(TAssetType) do
    for Second := True downto False do
    begin
      AddFlat(FAssets[Asset, Second], fkChoice, AssetClick, Ord(Asset) * 2 + Ord(Second));
      if Second then FAssets[Asset, Second].Segment := sgLeft else FAssets[Asset, Second].Segment := sgRight;
    end;

  AddFlat(FGameDrop, fkDrop, GameClick);
  AddFlat(FBuildDrop, fkDrop, BuildClick);
  AddFlat(FHelpers[0], fkQuiet, ImageClick);
  AddFlat(FHelpers[1], fkQuiet, SourceClick);
  AddFlat(FHelpers[2], fkQuiet, ArchiveClick);
  AddFlat(FLook, fkQuiet, LookClick);
  AddFlat(FAgain, fkQuiet, AgainClick);

  AddField(FName, MaxName, NameChange, nil);
  AddFlat(FLanGame, fkDrop, LanGameClick);
  for Second := False to True do AddFlat(FNets[Second], fkChoice, NetClick, Ord(Second));
  FNets[False].Segment := sgLeft;
  FNets[True].Segment := sgRight;
  AddRoll(FLobbies, rkRows, LobbyPick);
  FLobbies.RowHigh := 42;
  AddField(FAddress, 64, AddressChange, AddressEnter);
  FAddress.Cue := '192.168.1.20';
  AddFlat(FJoinAddress, fkPlain, AddressClick);
  AddField(FCode, 1200, nil, CodeEnter);
  { Pasting then replaces the code of an earlier lobby. }
  FCode.Whole := True;
  FCode.Cue := 'tc...';
  AddFlat(FJoinCode, fkPlain, CodeClick);
  AddRoll(FChat, rkTalk, nil);
  FChat.RowHigh := 22;
  AddField(FSay, MaxChat, nil, SayClick);
  AddFlat(FSend, fkPlain, SayClick);
  AddFlat(FLeave, fkQuiet, LeaveClick);
  AddFlat(FUnready, fkQuiet, UnreadyClick);

  AddFlat(FSize, fkDrop, SizeClick);
  AddField(FSizeText, 24, SizeChange, nil);
  for I := 1 to 2 do AddFlat(FScales[I], fkChoice, ScaleClick, I);
  for I := 1 to 2 do AddFlat(FMapScales[I], fkChoice, ScaleClick, 2 + I);
  FScales[1].Segment := sgLeft;
  FScales[2].Segment := sgRight;
  FMapScales[1].Segment := sgLeft;
  FMapScales[2].Segment := sgRight;
  AddFlat(FFrames, fkDrop, FramesClick);
  for I := 0 to High(FChecks) do AddFlat(FChecks[I], fkCheck, CheckClick, I);

  for Kind := Low(TSourceKind) to High(TSourceKind) do
    AddFlat(FSourceButtons[Kind], fkQuiet, SourceButtonClick, Ord(Kind));
  AddFlat(FEditionDrop, fkDrop, EditionClick);
  AddFlat(FAdders[0], fkPlain, ImageClick);
  AddFlat(FAdders[1], fkPlain, SourceClick);
  AddField(FTargetText, MAX_PATH, TargetChange, nil);
  FTargetText.Path := True;
  AddFlat(FBrowse, fkQuiet, BrowseClick);
  for Page := Low(TPage) to High(TPage) do AddFlat(FTabs[Page], fkTab, TabClick, Ord(Page));
  for Second := False to True do AddFlat(FLanguages[Second], fkLang, LanguageClick, Ord(Second));
  FLanguages[False].Segment := sgLeft;
  FLanguages[True].Segment := sgRight;
  FLanguages[False].Caption := 'English';
  FLanguages[True].Caption := 'Deutsch';
  AddRoll(FMenu, rkMenu, MenuPick);
end;

{ How large a unit is: by the dots per inch of the screen, and so that the window fits on it. Dpi is 0 at the start. The
  picture for the new size follows with TakePicture. }
procedure TMainForm.SetZoom(Dpi: Integer; TargetRect: PRect);
const
  Style = WS_CAPTION or WS_SYSMENU or WS_MINIMIZEBOX;
var
  Room, Now: TRect;
  Limit: Double;
  Mon: HMONITOR;
  Info: TMonitorInfo;
begin
  if FPainter <> nil then
  begin
    FPainter.Finish;
    FreeAndNil(FPainter);
  end;
  if Dpi = 0 then Dpi := Screen.PixelsPerInch;
  Zoom := Dpi / 96;
  { Wine reports 96 on every screen. }
  if (HostSystem <> '') and (Dpi = 96) and (Screen.Height >= 1440) then Zoom := Trunc(Screen.Height / 270) / 4;
  Room := Rect(0, 0, 0, 0);
  if TargetRect <> nil then
  begin
    Mon := MonitorFromRect(TargetRect, MONITOR_DEFAULTTONEAREST);
    if Mon <> 0 then
    begin
      FillChar(Info, SizeOf(Info), 0);
      Info.cbSize := SizeOf(Info);
      if GetMonitorInfo(Mon, @Info) then Room := Info.rcWork;
    end;
  end;
  if IsRectEmpty(Room) then SystemParametersInfo(SPI_GETWORKAREA, 0, @Room, 0);
  Now := Rect(0, 0, 1000, 1000);
  AdjustWindowRectEx(Now, Style, False, 0);
  Limit := (Room.Bottom - Room.Top - (Now.Bottom - Now.Top - 1000)) / UnitsHigh;
  if Zoom > Limit then Zoom := Limit;
  Limit := (Room.Right - Room.Left - (Now.Right - Now.Left - 1000)) / UnitsWide;
  if Zoom > Limit then Zoom := Limit;
  if Zoom < 0.5 then Zoom := 0.5;
  FPainter := TPainter.Create(Px(UnitsWide), Px(UnitsHigh));
  ClientWidth := Px(UnitsWide);
  ClientHeight := Px(UnitsHigh);
  { The pass, its shadow and the stub that falls off. }
  PageArea := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(UnitsHigh));
  Arrange;
end;

procedure TMainForm.TakePicture;
var
  Wide: Boolean;
begin
  FPainter.Finish;
  FScene.Free;
  FScene := FPainter.Scene;
  for Wide := False to True do
  begin
    FBoards[Wide].Free;
    FBoards[Wide] := FPainter.Boards[Wide];
  end;
  FreeAndNil(FPainter);
  ClearStageCache;
  Resized(FScene.Width, FScene.Height);
  Stage.Take(FScene, Rect(0, 0, Stage.Width, Stage.Height));
  FShownWide := False;
end;

const
  ZeroKey: TKey128 = (A: 0; B: 0; C: 0; D: 0);
  KeySeedA = $811C9DC5;
  KeySeedB = $9E3779B9;
  KeySeedC = $85EBCA6B;
  KeySeedD = $C2B2AE35;
  KeyPrimeA = 16777619;
  KeyPrimeB = 2246822519;
  KeyPrimeC = 3266489917;
  KeyPrimeD = 668265263;
  DragQueryFileCount = $FFFFFFFF;

procedure KeyInit(out K: TKey128);
begin
  K.A := KeySeedA;
  K.B := KeySeedB;
  K.C := KeySeedC;
  K.D := KeySeedD;
end;

procedure KeyInt(var K: TKey128; V: Integer);
begin
  K.A := (K.A xor Cardinal(V)) * KeyPrimeA;
  K.B := (K.B xor (Cardinal(V) + KeySeedB)) * KeyPrimeB;
  K.C := (K.C xor K.A) * KeyPrimeC;
  K.D := (K.D xor K.B) * KeyPrimeD;
end;

procedure KeyStr(var K: TKey128; const S: string);
var
  I, N: Integer;
begin
  N := Length(S);
  KeyInt(K, N);
  for I := 1 to N do
  begin
    K.A := (K.A xor Ord(S[I])) * KeyPrimeA;
    K.B := (K.B xor (Ord(S[I]) + Cardinal(I))) * KeyPrimeB;
  end;
  K.C := (K.C xor K.A) * KeyPrimeC;
  K.D := (K.D xor K.B) * KeyPrimeD;
end;

function KeyEqual(const X, Y: TKey128): Boolean;
begin
  Result := (X.A = Y.A) and (X.B = Y.B) and (X.C = Y.C) and (X.D = Y.D);
end;

procedure TMainForm.ClearStageCache;
var
  I: Integer;
begin
  for I := Low(FStageCache) to High(FStageCache) do
  begin
    FStageCache[I].Key := ZeroKey;
    FreeAndNil(FStageCache[I].Sheet);
  end;
  FStageNext := 0;
  for I := Low(FPassCache) to High(FPassCache) do
  begin
    FPassCache[I].Key := ZeroKey;
    FreeAndNil(FPassCache[I].Sheet);
  end;
  FPassNext := 0;
  FShownPageSig := ZeroKey;
  FCurPageSig := ZeroKey;
  FLastStubKey := ZeroKey;
  FHasShownSig := False;
  FHasCurSig := False;
  FHasStubKey := False;
  FStageSynced := False;
  FTabZoom := 0;
end;

function TMainForm.StubSignature: TKey128;
begin
  KeyInit(Result);
  KeyStr(Result, FStub.Caption);
  KeyStr(Result, FStub.Detail);
  KeyStr(Result, FStub.Code);
  KeyInt(Result, FStub.Percent);
  KeyInt(Result, Ord(FStub.Enabled) or (Ord(FStub.Visible) shl 1));
end;

function TMainForm.PassRect(Wide: Boolean): TRect;
begin
  if Wide then Result := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(PassBottom + 14))
  else Result := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + NarrowPass + 14), Px(PassBottom + 14));
  Result := Common(Result, Rect(0, 0, Stage.Width, Stage.Height));
end;

function TMainForm.PassSignature(const PageSig, StubSig: TKey128): TKey128;
var
  Kind: TSourceKind;
  Asset: TAssetType;
  I: Integer;
begin
  Result := PageSig;
  KeyInt(Result, Integer(StubSig.A));
  KeyInt(Result, Integer(StubSig.B));
  KeyInt(Result, Integer(StubSig.C));
  KeyInt(Result, Integer(StubSig.D));
  case FPage of
    pgPlay:
      begin
        KeyStr(Result, FGameDrop.Caption);
        KeyStr(Result, FGameDrop.Detail);
        KeyStr(Result, FBuildDrop.Caption);
        KeyInt(Result, Ord(FGameDrop.Enabled) or (Ord(FBuildDrop.Enabled) shl 1) or
          (Ord(FUses[0].Checked) shl 2) or (Ord(FUses[1].Checked) shl 3) or (Ord(FUses[2].Checked) shl 4) or
          (Ord(FUses[0].Enabled) shl 5) or (Ord(FCancel.Visible) shl 6) or (Byte(FWish) shl 8));
        if FKinds[True].Visible then
        begin
          KeyInt(Result, 1 or (Ord(FKinds[True].Checked) shl 1) or (Ord(FKinds[False].Checked) shl 2));
          KeyStr(Result, FKinds[True].Detail);
          KeyStr(Result, FKinds[False].Detail);
        end;
        if FHelpers[0].Visible then KeyStr(Result, FHelpers[2].Caption);
      end;
    pgLan:
      begin
        KeyStr(Result, FName.Text);
        KeyStr(Result, FLanGame.Caption);
        KeyStr(Result, FLanGame.Detail);
        KeyStr(Result, FAddress.Text);
        KeyStr(Result, FCode.Text);
        KeyStr(Result, FSay.Text);
        KeyInt(Result, FLobbies.Version);
        KeyInt(Result, FLobbies.Top);
        KeyInt(Result, FLobbies.Selected);
        KeyInt(Result, FChat.Version);
        KeyInt(Result, FChat.Top);
        KeyStr(Result, FJoinAddress.Caption);
        KeyStr(Result, FJoinCode.Caption);
        KeyInt(Result, Ord(FLanGame.Enabled) or (Ord(FJoinAddress.Enabled) shl 1) or (Ord(FJoinCode.Enabled) shl 2) or
          (Ord(FSay.Enabled) shl 3) or (Ord(FSend.Enabled) shl 4) or (Ord(FLeave.Enabled) shl 5) or
          (Ord(FUnready.Visible) shl 6) or (Ord(FUnready.Enabled) shl 7));
      end;
    pgSettings:
      begin
        KeyStr(Result, FSize.Caption);
        KeyStr(Result, FSizeText.Text);
        KeyInt(Result, FSettings.Scale or (FSettings.MapScale shl 3) or (FSettings.FrameLimit shl 8));
        KeyInt(Result, Ord(FSettings.VSync) or (Ord(FSettings.Fixes) shl 1) or
          (Ord(FSettings.SkipIntro) shl 2) or (Ord(FSettings.Achievements) shl 3));
      end;
    pgInstall:
      begin
        KeyStr(Result, FTargetText.Text);
        KeyInt(Result, Ord(FTargetText.Enabled) or (Ord(FBrowse.Visible) shl 1) or (Ord(FCancel.Visible) shl 2) or
          (Ord(FUses[0].Enabled) shl 3) or (Ord(FUses[1].Enabled) shl 4) or (Ord(FUses[2].Enabled) shl 5) or
          (Ord(FUses[0].Checked) shl 6) or (Ord(FUses[1].Checked) shl 7) or (Ord(FUses[2].Checked) shl 8));
        KeyInt(Result, Ord(FEditionDrop.Visible) or (Ord(FEditionDrop.Enabled) shl 1));
        KeyStr(Result, FEditionDrop.Caption);
        for Kind := Low(TSourceKind) to High(TSourceKind) do
        begin
          KeyInt(Result, Ord(FSourceButtons[Kind].Enabled));
          KeyStr(Result, FSourceButtons[Kind].Caption);
        end;
        I := 0;
        for Asset := Low(TAssetType) to High(TAssetType) do
          I := (I shl 2) or Ord(FAssets[Asset, True].Checked) or (Ord(FAssets[Asset, False].Checked) shl 1);
        KeyInt(Result, I);
      end;
  end;
end;

function TMainForm.TryFastPage(var FastArea: TRect): Boolean;
var
  Wide: Boolean;
  Key, StubKey: TKey128;
  I, Slot, CW, CH: Integer;
  Target, BodyOnly, NarrowRect, WideRect, RightStrip: TRect;
begin
  Result := False;
  if (FTear > 0) or (Opened <> nil) or Keyboard or (Focus is TField) then Exit;
  Wide := PassWide > NarrowPass;
  Target := PassRect(Wide);
  CW := Target.Right - Target.Left;
  CH := Target.Bottom - Target.Top;
  if (CW <= 0) or (CH <= 0) then Exit;
  StubKey := StubSignature;
  if not FHasCurSig then
  begin
    FCurPageSig := PageSignature;
    FHasCurSig := True;
  end;
  Key := PassSignature(FCurPageSig, StubKey);
  Slot := -1;
  for I := Low(FPassCache) to High(FPassCache) do
    if (FPassCache[I].Sheet <> nil) and KeyEqual(FPassCache[I].Key, Key) and
      (FPassCache[I].Sheet.Width = CW) and (FPassCache[I].Sheet.Height = CH) then
    begin
      Slot := I;
      Break;
    end;
  if Slot < 0 then Exit;
  if (Wide = FShownWide) and not FShownTorn and FHasStubKey and KeyEqual(StubKey, FLastStubKey) then
  begin
    { Same pass width and identical stub: only copy and blit the interior body above the perforation. }
    BodyOnly := Common(Rect(Px(PassLeft) + Thin, Px(PassTop + PassStripe) + Thin,
      Px(PassLeft + PassWide) - Thin, Px(Perforation)), Target);
    Desk.TakeFrom(FPassCache[Slot].Sheet,
      Rect(BodyOnly.Left - Target.Left, BodyOnly.Top - Target.Top,
        BodyOnly.Right - Target.Left, BodyOnly.Bottom - Target.Top),
      BodyOnly.Left, BodyOnly.Top);
    FastArea := BodyOnly;
  end
  else
  begin
    Desk.TakeFrom(FPassCache[Slot].Sheet, Rect(0, 0, CW, CH), Target.Left, Target.Top);
    FastArea := Target;
    if FShownWide and not Wide then
    begin
      { Restore the ocean background where the wide pass used to sit. }
      NarrowRect := Target;
      WideRect := PassRect(True);
      RightStrip := Rect(NarrowRect.Right, WideRect.Top, WideRect.Right, WideRect.Bottom);
      Desk.Take(FBoards[False], RightStrip);
      FastArea := WideRect;
    end;
    if FShownTorn then
    begin
      { Clear any fallen/rotated stub pixels left below Target.Bottom or left of Target.Left by the tear animation. }
      WideRect := Common(Rect(Px(PassLeft - 10), Target.Bottom, Px(PassLeft + WidePass + 14), Desk.Height),
        Rect(0, 0, Desk.Width, Desk.Height));
      if not IsRectEmpty(WideRect) then
      begin
        Desk.Take(FBoards[Wide], WideRect);
        UnionRect(FastArea, FastArea, WideRect);
      end;
      WideRect := Common(Rect(Px(PassLeft - 10), Px(Perforation), Target.Left, Target.Bottom),
        Rect(0, 0, Desk.Width, Desk.Height));
      if not IsRectEmpty(WideRect) then
      begin
        Desk.Take(FBoards[Wide], WideRect);
        UnionRect(FastArea, FastArea, WideRect);
      end;
      FShownTorn := False;
    end;
  end;
  FShownPageSig := FCurPageSig;
  FHasShownSig := True;
  FLastStubKey := StubKey;
  FHasStubKey := True;
  FShownWide := Wide;
  FStageSynced := False;
  Result := True;
end;

procedure TMainForm.AfterPageRender(const Area: TRect);
var
  Wide: Boolean;
  Target: TRect;
  CW, CH, I, Slot: Integer;
  Key: TKey128;
begin
  if (FTear > 0) or FShownTorn or (Opened <> nil) or Keyboard or (Focus is TField) then Exit;
  Wide := PassWide > NarrowPass;
  Target := PassRect(Wide);
  { Only capture when the entire pass (including stub) is currently rendered on Desk. }
  if (Area.Left > Target.Left) or (Area.Top > Target.Top) or (Area.Right < Target.Right) then Exit;
  CW := Target.Right - Target.Left;
  CH := Target.Bottom - Target.Top;
  if (CW <= 0) or (CH <= 0) then Exit;
  if not FHasCurSig then
  begin
    FCurPageSig := PageSignature;
    FHasCurSig := True;
  end;
  Key := PassSignature(FCurPageSig, StubSignature);
  Slot := -1;
  for I := Low(FPassCache) to High(FPassCache) do
    if (FPassCache[I].Sheet <> nil) and KeyEqual(FPassCache[I].Key, Key) then
    begin
      Slot := I;
      Break;
    end;
  if Slot < 0 then
  begin
    Slot := FPassNext;
    FPassNext := (FPassNext + 1) mod Length(FPassCache);
  end;
  if (FPassCache[Slot].Sheet = nil) or (FPassCache[Slot].Sheet.Width <> CW) or
    (FPassCache[Slot].Sheet.Height <> CH) then
  begin
    FPassCache[Slot].Sheet.Free;
    FPassCache[Slot].Sheet := TSheet.CreateRaw(CW, CH);
  end;
  CaptureAreaClean(FPassCache[Slot].Sheet, Target);
  FPassCache[Slot].Key := Key;
  FPassCache[Slot].Wide := Wide;
end;

procedure TMainForm.EnsureStage(const Area: TRect);
var
  Wide: Boolean;
  Sig: TKey128;
  BodyRect, SyncArea, StubArea, Part, Overlap: TRect;
  I, Slot, CW, CH: Integer;
begin
  if FStageSynced or (Stage = nil) or (FBoards[False] = nil) then Exit;
  { Top navigation bar and static resort margins above the pass never change in Stage. }
  if Area.Bottom <= Px(PassTop - 4) then Exit;
  Wide := PassWide > NarrowPass;
  if Wide then BodyRect := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(Perforation) + 2)
  else BodyRect := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + NarrowPass + 14), Px(Perforation) + 2);
  BodyRect := Common(BodyRect, Rect(0, 0, Stage.Width, Stage.Height));
  CW := BodyRect.Right - BodyRect.Left;
  CH := BodyRect.Bottom - BodyRect.Top;
  if FTear = 0 then
  begin
    if FHasCurSig then Sig := FCurPageSig else Sig := PageSignature;
    Slot := -1;
    for I := Low(FStageCache) to High(FStageCache) do
      if (FStageCache[I].Sheet <> nil) and KeyEqual(FStageCache[I].Key, Sig) and
        (FStageCache[I].Sheet.Width = CW) and (FStageCache[I].Sheet.Height = CH) then
      begin
        Slot := I;
        Break;
      end;
    if Slot >= 0 then
    begin
      { Sync only the requested sub-rect, expanding to the full stub rect if touched so PrintStub never caches stale
        Stage. }
      SyncArea := Area;
      StubArea := Rect(Px(PassLeft - 2), Px(Perforation - 2), Px(PassLeft + PassWide + 12), Px(PassBottom + 14) + 2);
      if (FStub <> nil) and FStub.Visible and IntersectRect(Overlap, SyncArea, StubArea) then
        UnionRect(SyncArea, SyncArea, StubArea);
      SyncArea := Common(SyncArea, Rect(0, 0, Stage.Width, Stage.Height));
      Part := Common(SyncArea, BodyRect);
      if not IsRectEmpty(Part) then
        Stage.TakeFrom(FStageCache[Slot].Sheet,
          Rect(Part.Left - BodyRect.Left, Part.Top - BodyRect.Top, Part.Right - BodyRect.Left,
            Part.Bottom - BodyRect.Top),
          Part.Left, Part.Top);
      if SyncArea.Bottom > BodyRect.Bottom then
        Stage.Take(FBoards[Wide], Rect(SyncArea.Left, BodyRect.Bottom, SyncArea.Right, SyncArea.Bottom));
      if SyncArea.Left < BodyRect.Left then
        Stage.Take(FBoards[Wide], Rect(SyncArea.Left, SyncArea.Top, BodyRect.Left, SyncArea.Bottom));
      if SyncArea.Right > BodyRect.Right then
        Stage.Take(FBoards[Wide], Rect(BodyRect.Right, SyncArea.Top, SyncArea.Right, SyncArea.Bottom));
      Exit;
    end;
  end;
  FStageSynced := True;
  Stage.Take(FBoards[Wide], Common(Rect(Px(PassLeft - 10), Px(PassTop - 4), Px(PassLeft + WidePass + 14),
    Px(UnitsHigh)),
    Rect(0, 0, Stage.Width, Stage.Height)));
  if FTear = 0 then ComposeStage;
end;

{ Every item has one place, whatever page it is on. }
procedure TMainForm.Arrange;
const
  Column = 416; { the second one of the wide pages }
var
  Kind: TSourceKind;
  I: Integer;
  Edge: Double;
begin
  Edge := UnitsWide - 24;
  FLanguages[False].Place(Edge - 174, 10, 88, 40);
  FLanguages[True].Place(Edge - 88, 10, 88, 40);

  FKinds[True].Place(Inner, 216, 412, 68);
  FKinds[False].Place(Inner, 296, 412, 68);
  FCancel.Place(Inner, 408, 132, FieldHigh);
  FGameDrop.Place(Inner, 326, 412, FieldHigh);
  FBuildDrop.Place(Inner, 404, 200, FieldHigh);
  FLook.Place(Inner, 408, 200, FieldHigh);
  FAgain.Place(Inner + 212, 408, 200, FieldHigh);

  FName.Place(Inner, 152, 316);
  FLanGame.Place(Inner, 232, 316, FieldHigh);
  FNets[False].Place(Inner, 312, 159, FieldHigh);
  FNets[True].Place(Inner + 157, 312, 159, FieldHigh);
  FLobbies.Place(Column, 152, 356, 2 * 4 + 5 * 42);
  FAddress.Place(Column, 410, 234);
  FJoinAddress.Place(Column + 244, 410, 112, FieldHigh);
  FCode.Place(Column, 152, 234);
  FJoinCode.Place(Column + 244, 152, 112, FieldHigh);
  FChat.Place(Column, 152, 356, 2 * 4 + 10 * 22);
  FSay.Place(Column, 410, 234);
  FSend.Place(Column + 244, 410, 112, FieldHigh);
  FLeave.Place(Inner, 410, 178, FieldHigh);
  FUnready.Place(Inner + 188, 410, 128, FieldHigh);

  FSizeText.Place(Inner + 260, 152, 152);
  for I := 1 to 2 do
  begin
    FScales[I].Place(Inner + (I - 1) * 98, 232, 100, FieldHigh);
    FMapScales[I].Place(Inner + 214 + (I - 1) * 98, 232, 100, FieldHigh);
  end;
  FFrames.Place(Inner, 312, 198, FieldHigh);
  for I := 0 to High(FChecks) do FChecks[I].Place(Inner, 362 + I * 26, 412, 24);

  for Kind := Low(TSourceKind) to High(TSourceKind) do
    FSourceButtons[Kind].Place(Inner + 262, 156 + Ord(Kind) * SourceStep, 158, 36);
  FEditionDrop.Place(Inner + 448, 200, 256, 36);
  FAdders[0].Place(Inner, 334, 205, 36);
  FAdders[1].Place(Inner + 215, 334, 205, 36);
  FTargetText.Place(Inner, 410, 278);
  FBrowse.Place(Inner + 288, 410, 132, FieldHigh);
end;

{ The widest pages need more paper. }
function TMainForm.PassWide: Double;
begin
  if (FPage in [pgLan, pgInstall]) or (FPage = pgPlay) and FUnfolded and (not FirstStart or FNew) then Result :=
    WidePass
  else Result := NarrowPass;
end;

procedure Show_(Item: TItem; Visible: Boolean);
begin
  Item.Visible := Visible;
end;

function TMainForm.PageSignature: TKey128;
var
  Index, Percent, W_, H_: Integer;
  Build: TBuild;
  Kind: TSourceKind;
  WorkText: string;
  Wide, SizeBad: Boolean;
begin
  Wide := PassWide > NarrowPass;
  KeyInit(Result);
  KeyInt(Result, Ord(FPage) or (Ord(FSettings.German) shl 3) or (Ord(Wide) shl 4) or (Ord(FNoteIsError) shl 5));
  KeyStr(Result, FNote);
  case FPage of
    pgPlay:
      if PlayJob then
      begin
        KeyInt(Result, 1 or (Ord(FWork is TInstall) shl 1) or (Ord(FWork is TDownload) shl 2) or
          (Ord(FThenPlay) shl 3) or (Ord(FUnfolded) shl 4));
        if FWork is TInstall then KeyStr(Result, TInstall(FWork).Into);
      end
      else if FirstStart and not FNew then
      begin
        if FWork <> nil then
        begin
          KeyInt(Result, 2 or (Ord(FWork is TInstall) shl 2) or (Ord(FWork is TDownload) shl 3) or
            (Ord(FThenPlay) shl 4) or (Ord(FUnfolded) shl 5));
          if FWork is TInstall then KeyStr(Result, TInstall(FWork).Into);
        end
        else
        begin
          KeyInt(Result, 3);
          KeyStr(Result, FLost);
        end;
      end
      else
      begin
        Index := Current;
        KeyInt(Result, 4 or (Ord(FNew) shl 3) or (Ord(FUnfolded) shl 4) or (Ord(FGameDrop.Visible) shl 5) or
          (Ord(FBuildDrop.Visible) shl 6) or (Ord(FHelpers[0].Visible) shl 7));
        KeyInt(Result, FSettings.Width or (FSettings.Height shl 16));
        if FNew then
        begin
          KeyInt(Result, Byte(FWish) or (Ord(FChoice) shl 8) or (Ord(Searching) shl 12) or
            (Ord(FInstaller.Speaks(FWish, FSettings.German)) shl 13));
          KeyStr(Result, FLack);
          KeyStr(Result, FNewFolder);
        end
        else if Index >= 0 then
        begin
          Build := BuildOf(FGames[Index], FSettings.Build);
          KeyStr(Result, FGames[Index].Folder);
          KeyStr(Result, FGames[Index].Missing[Build]);
          KeyStr(Result, FGames[Index].Titles[Build]);
          KeyInt(Result, Ord(Build) or (Ord(FGame <> 0) shl 4) or (Ord(FStarting <> nil) shl 5) or
            (Byte(FGames[Index].Data.Original) shl 8) or (Byte(FGames[Index].Data.Free) shl 16) or
            (Ord(FGames[Index].Data.English) shl 24) or (Ord(FGames[Index].Data.German) shl 25) or
            (Ord(Build in FGames[Index].English) shl 26) or (Ord(Build in FGames[Index].German) shl 27));
        end
        else KeyInt(Result, -1);
      end;
    pgLan:
      if FLobby.State in [lsBrowsing, lsJoining] then
      begin
        WorkText := '';
        if FWork is TSetUpTunnel then FWork.Progress(Percent, WorkText);
        KeyInt(Result, 10 or (Ord(FLobby.State) shl 4) or (Ord(FSettings.Internet) shl 8) or (Ord(FDialing) shl 9) or
          (Ord(FSurveyed) shl 10) or (Ord(LanGame >= 0) shl 11) or (Ord(FHasTailcat) shl 12) or
          (Ord(FWork is TSetUpTunnel) shl 13) or (Ord(FGame <> 0) shl 14) or (Ord(FWork <> nil) shl 15));
        KeyStr(Result, WorkText);
        KeyStr(Result, FLobby.Address);
        KeyStr(Result, FFindText);
      end
      else
      begin
        KeyInt(Result, 11 or (Ord(FLobby.State) shl 4) or (Ord(FLobby.HasPeer) shl 8) or (Ord(FLobby.SameGame) shl 9) or
          (Ord(FLobby.Ready) shl 10) or (Ord(FLobby.HostStarted) shl 11) or (Ord(FLobby.CanStart) shl 12) or
          (Ord(FTunnel.State) shl 13) or (Ord(FCopied) shl 16) or (Ord(FGame <> 0) shl 17));
        KeyStr(Result, FSettings.PlayerName);
        KeyStr(Result, FLobby.PeerName);
        KeyStr(Result, FTunnel.Error);
        KeyStr(Result, FAddresses);
      end;
    pgSettings:
      begin
        Index := Current;
        SizeBad := FOtherSize and not ParseSize(FSizeText.Text, W_, H_);
        KeyInt(Result, 20 or (Ord(FOtherSize) shl 5) or (FSettings.Scale shl 6) or (Ord(SizeBad) shl 9));
        if Index >= 0 then KeyInt(Result, 1 + Ord(Builds[BuildOf(FGames[Index], FSettings.Build)].Retail));
      end;
    pgInstall:
      begin
        KeyStr(Result, FProblem);
        KeyInt(Result, 30 or (Ord(FWork <> nil) shl 5) or (Ord(FSearch <> nil) shl 6) or (Ord(FMix) shl 7) or
          (Ord(FOriginal = []) shl 8) or (Ord(HasOriginal) shl 9) or (Ord(FWork is TSetUpTunnel) shl 10) or
          (Ord(FEditionDrop.Visible) shl 11));
        KeyStr(Result, FInstaller.Languages(FOriginal));
        for Kind := Low(TSourceKind) to High(TSourceKind) do KeyStr(Result, FInstaller.SourcePath(Kind));
        if not FMix then
        begin
          Index := SameInstall;
          if Index >= 0 then KeyStr(Result, FGames[Index].Folder);
        end;
      end;
  end;
end;

procedure TMainForm.Refresh_;
var
  Page: TPage;
  German, Wide: Boolean;
  W, At: Double;
  Titles: array[TPage] of string;
  Sig: TKey128;
begin
  { Not while the window is created or destroyed. }
  if (Stage = nil) or (FStub = nil) then Exit;
  if (FTabZoom <> Zoom) or (FTabGerman <> FSettings.German) then
  begin
    if FTabZoom <> Zoom then
    begin
      FTabZoom := Zoom;
      FTabWidths[False, pgPlay] := TextWide(tsTab, 'Play') + 32;
      FTabWidths[False, pgLan] := TextWide(tsTab, 'Multiplayer') + 32;
      FTabWidths[False, pgSettings] := TextWide(tsTab, 'Settings') + 32;
      FTabWidths[False, pgInstall] := TextWide(tsTab, 'Install') + 32;
      FTabWidths[True, pgPlay] := TextWide(tsTab, 'Spielen') + 32;
      FTabWidths[True, pgLan] := TextWide(tsTab, 'Mehrspieler') + 32;
      FTabWidths[True, pgSettings] := TextWide(tsTab, 'Einstellungen') + 32;
      FTabWidths[True, pgInstall] := TextWide(tsTab, 'Installieren') + 32;
    end;
    FTabGerman := FSettings.German;
    Titles[pgPlay] := T('Play', 'Spielen');
    Titles[pgLan] := T('Multiplayer', 'Mehrspieler');
    Titles[pgSettings] := T('Settings', 'Einstellungen');
    Titles[pgInstall] := T('Install', 'Installieren');
    { The tabs sit in the sand top bar beside the wordmark, as in the state machine atlas. }
    At := 304;
    for Page := Low(TPage) to High(TPage) do
    begin
      W := FTabWidths[FSettings.German, Page];
      FTabs[Page].Caption := Titles[Page];
      FTabs[Page].Place(At, 0, W, HeaderHigh - 2);
      Show_(FTabs[Page], True);
      At := At + W + 4;
    end;
  end;
  for Page := Low(TPage) to High(TPage) do FTabs[Page].Checked := Page = FPage;
  for German := False to True do
  begin
    FLanguages[German].Checked := FSettings.German = German;
    Show_(FLanguages[German], True);
  end;
  RefreshPlay;
  RefreshLan;
  RefreshSettings;
  RefreshInstall;
  { The same cancel button serves both Play and Install while a job runs. }
  Show_(FCancel, not FClosing and (FWork <> nil) and not (FWork is TSetUpTunnel) and
    ((FPage = pgInstall) or ((FPage = pgPlay) and (PlayJob or (FirstStart and not FNew)))));
  if FCancel.Visible then FCancel.Caption := T('Cancel', 'Abbrechen');
  RefreshStub;
  Wide := PassWide > NarrowPass;
  Sig := PageSignature;
  FCurPageSig := Sig;
  FHasCurSig := True;
  if (FTear > 0) or FShownTorn or not FHasShownSig or not KeyEqual(Sig, FShownPageSig) or (Wide <> FShownWide) then
  begin
    if (FTear > 0) or FShownTorn then
      PageArea := Rect(Px(PassLeft - 10), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(UnitsHigh))
    else if (Wide <> FShownWide) or not FHasShownSig then
      PageArea := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(PassBottom + 14))
    else if Wide then
      PageArea := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(Perforation) + 2)
    else
      PageArea := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + NarrowPass + 14), Px(Perforation) + 2);
    Redraw;
  end;
  KeepTicking;
  FocusStub;
end;

{ Enter does what the stub says at the start and after a click on a tab. }
procedure TMainForm.FocusStub;
var
  Cur: TItem;
begin
  Cur := Focus;
  if FStub.CanFocus and ((Cur = nil) or not Keyboard and (Cur is TFlat) and (TFlat(Cur).Kind = fkTab)) then
    Focus := FStub;
end;

{ Something needs Tick. }
function TMainForm.Busy: Boolean;
begin
  Result := FDirty or (FWork <> nil) or (FSearch <> nil) and not FImpatient or (FTunnel.State <> tsOff) or
    (FLobby.State <> lsBrowsing) or FLobby.Searching or (FGame <> 0) and (FMode <> gmSolo);
end;

procedure TMainForm.KeepTicking;
var
  Pause: Integer;
begin
  Pause := 1000 div TicksPerSecond;
  if not FDirty and (FWork = nil) and (FSearch = nil) and (FTunnel.State = tsOff) then Pause := FLobby.Pause;
  if FTimer.Interval <> DWORD(Pause) then FTimer.Interval := Pause;
  FTimer.Enabled := Busy;
end;

procedure TMainForm.ComposeStage;
begin
  case FPage of
    pgPlay:
      if PlayJob then ComposeWork
      else if FirstStart and not FNew then
      begin
        if FWork <> nil then ComposeWork else ComposeFirst;
      end
      else ComposePlay;
    pgLan: if FLobby.State in [lsBrowsing, lsJoining] then ComposeLan else ComposeRoom;
    pgSettings: ComposeSettings;
    pgInstall: ComposeInstall;
  end;
end;

procedure TMainForm.Compose;
var
  Angle, Far: Double;
  Wide: Boolean;
  Sig: TKey128;
  I, Slot, CW, CH: Integer;
  BodyRect, FullRect: TRect;
begin
  Wide := PassWide > NarrowPass;
  if FTear > 0 then
  begin
    FShownPageSig := ZeroKey;
    FLastStubKey := ZeroKey;
    FHasShownSig := False;
    FHasStubKey := False;
    FShownWide := Wide;
    FShownTorn := True;
    FStageSynced := True;
    Stage.Take(FScene, PageArea);
    PrintPass(Stage, PassWide, True);
    ComposeStage;
    { Fast at first. The right end falls further. }
    Far := 1 - Sqr(1 - FTear);
    Angle := ArcTan(26 * Far / PassWide) * 180 / Pi;
    PrintStub(Stage, PassWide, 12 * Far, Angle, ikCoral, ikInk, FTornText, '', FStub.Code, -1, False);
    Exit;
  end;
  if FHasCurSig then Sig := FCurPageSig else Sig := PageSignature;
  if Wide then BodyRect := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(Perforation) + 2)
  else BodyRect := Rect(Px(PassLeft - 4), Px(PassTop - 4), Px(PassLeft + NarrowPass + 14), Px(Perforation) + 2);
  BodyRect := Common(BodyRect, Rect(0, 0, Stage.Width, Stage.Height));
  CW := BodyRect.Right - BodyRect.Left;
  CH := BodyRect.Bottom - BodyRect.Top;
  Slot := -1;
  for I := Low(FStageCache) to High(FStageCache) do
    if (FStageCache[I].Sheet <> nil) and KeyEqual(FStageCache[I].Key, Sig) and
      (FStageCache[I].Sheet.Width = CW) and (FStageCache[I].Sheet.Height = CH) then
    begin
      Slot := I;
      Break;
    end;
  if Slot >= 0 then
  begin
    if (Wide <> FShownWide) or FShownTorn or not FStageSynced then
    begin
      { Sync Stage everywhere outside BodyRect (stub background, shadows, wider/torn margins) before setting
        FStageSynced. }
      FullRect := Common(Rect(Px(PassLeft - 10), Px(PassTop - 4), Px(PassLeft + WidePass + 14), Px(UnitsHigh)),
        Rect(0, 0, Stage.Width, Stage.Height));
      Stage.Take(FBoards[Wide], Rect(FullRect.Left, BodyRect.Bottom, FullRect.Right, FullRect.Bottom));
      if FullRect.Left < BodyRect.Left then
        Stage.Take(FBoards[Wide], Rect(FullRect.Left, FullRect.Top, BodyRect.Left, BodyRect.Bottom));
      if FullRect.Right > BodyRect.Right then
        Stage.Take(FBoards[Wide], Rect(BodyRect.Right, FullRect.Top, FullRect.Right, BodyRect.Bottom));
    end;
    Stage.TakeFrom(FStageCache[Slot].Sheet, Rect(0, 0, CW, CH), BodyRect.Left, BodyRect.Top);
  end
  else
  begin
    if (Wide <> FShownWide) or FShownTorn or not FStageSynced then
      Stage.Take(FBoards[Wide], Common(Rect(Px(PassLeft - 10), Px(PassTop - 4), Px(PassLeft + WidePass + 14),
        Px(UnitsHigh)),
        Rect(0, 0, Stage.Width, Stage.Height)))
    else Stage.Take(FBoards[Wide], BodyRect);
    ComposeStage;
    if (CW > 0) and (CH > 0) then
    begin
      Slot := FStageNext;
      FStageNext := (FStageNext + 1) mod Length(FStageCache);
      if (FStageCache[Slot].Sheet = nil) or (FStageCache[Slot].Sheet.Width <> CW) or
        (FStageCache[Slot].Sheet.Height <> CH) then
      begin
        FStageCache[Slot].Sheet.Free;
        FStageCache[Slot].Sheet := TSheet.CreateRaw(CW, CH);
      end;
      FStageCache[Slot].Sheet.TakeFrom(Stage, BodyRect, 0, 0);
      FStageCache[Slot].Key := Sig;
      FStageCache[Slot].Wide := Wide;
    end;
  end;
  FShownPageSig := Sig;
  FHasShownSig := True;
  FLastStubKey := StubSignature;
  FHasStubKey := True;
  FShownWide := Wide;
  FShownTorn := False;
  FStageSynced := True;
end;

procedure TMainForm.ShowPage(Page: TPage);
var
  I: Integer;
  Next: TItem;
  Asset: TAssetType;
  Original: Boolean;
  OldPage: TPage;
begin
  if Opened <> nil then LeaveMenu;
  OldPage := FPage;
  if Page <> FPage then FNote := '';
  { The choice of files comes first on the Play page and last on the Install page. }
  if (Page in [pgPlay, pgInstall]) and ((Page = pgInstall) <> FChoicesForInstall) then
  begin
    FChoicesForInstall := Page = pgInstall;
    if Page = pgPlay then Next := FGameDrop else Next := FTabs[Low(TPage)];
    for I := 0 to High(FUses) do Reorder(FUses[I], Next);
    for Asset := Low(TAssetType) to High(TAssetType) do
      for Original := True downto False do Reorder(FAssets[Asset, Original], Next);
  end;
  FPage := Page;
  { They may have changed there. }
  if FNew then Decide;
  Refresh_;
  if (Page = pgLan) or (OldPage = pgLan) or ((Page = pgInstall) and (not FSearched or (FTarget <> ''))) then
    PostMessage(Handle, WM_LISTEN, 0, 0);
end;

{ Opens and closes the ports of the search once the page is there, and starts deferred source search on Install. }
procedure TMainForm.Listen(var Msg: TMessage);
var
  WasSearching: Boolean;
begin
  if (FPage = pgInstall) and not FSearched then
  begin
    WasSearching := FSearch <> nil;
    SearchSources;
    if not WasSearching and (FSearch <> nil) then Refresh_;
  end;
  if ((FPage = pgInstall) and (FTarget <> '')) or ((FPage = pgLan) and not FAddressesChecked) then Glance;
  FLobby.Searching := (FPage = pgLan) and not FSettings.Internet;
  { Close the UDP discovery socket immediately when leaving the LAN page before KeepTicking stops the timer. }
  if not FLobby.Searching then FLobby.Tick;
  KeepTicking;
end;

procedure TMainForm.TabClick(Sender: TObject);
var
  Target: TPage;
begin
  Target := TPage(TFlat(Sender).Tag);
  if Target = FPage then
  begin
    FocusStub;
    Exit;
  end;
  ShowPage(Target);
end;

procedure TMainForm.Say_(const Text: string; IsError: Boolean);
begin
  FNote := Text;
  FNoteIsError := IsError;
end;

{ Reports an async outcome on a visible page without ripping a player out of an active lobby. }
procedure TMainForm.SayAsync(const Text: string; PreferPlay, IsError: Boolean);
begin
  if Text = '' then Exit;
  if (FPage = pgLan) and (FLobby.State in [lsHosting, lsJoined]) then FChat.Add(Text)
  else
  begin
    if not (FPage in [pgPlay, pgInstall]) then
      if PreferPlay then ShowPage(pgPlay) else ShowPage(pgInstall);
    Say_(Text, IsError);
  end;
end;

procedure TMainForm.LanguageClick(Sender: TObject);
var
  I, Index: Integer;
  Build: TBuild;
begin
  if FSettings.German = (TFlat(Sender).Tag = 1) then Exit;
  FSettings.German := not FSettings.German;
  GermanMessages := FSettings.German;
  FFindText := '';
  FNote := '';
  FProblemKey := '';
  { Re-translate cached missing-file labels in memory instead of rescanning disk. }
  for I := 0 to High(FGames) do
    for Build := Low(TBuild) to High(TBuild) do
      if (FGames[I].Missing[Build] = 'German game files') or (FGames[I].Missing[Build] = 'deutsche Spieldateien') then
        FGames[I].Missing[Build] := T('German game files', 'deutsche Spieldateien')
      else if (FGames[I].Missing[Build] = 'English game files') or
        (FGames[I].Missing[Build] = 'englische Spieldateien') then
        FGames[I].Missing[Build] := T('English game files', 'englische Spieldateien')
      else if (FGames[I].Missing[Build] = 'German expanded game files') or
        (FGames[I].Missing[Build] = 'Spieldateien der Erweiterten Version') then
        FGames[I].Missing[Build] := T('German expanded game files', 'Spieldateien der Erweiterten Version');
  Changed;
  { The same files in the new language may be installed, too. }
  if FNew then Decide
  else if Current >= 0 then
  begin
    Index := FindMix(FGames, Current, FGames[Current].Data.Original, FSettings.Build, FSettings.German);
    if Index >= 0 then FSettings.Folder := FGames[Index].Folder;
  end;
  Refresh_;
end;

{ The keys of the window as a whole. Text fields and lists have their own use for Enter. }
function TMainForm.UseKey(Key: Word): Boolean;
begin
  Result := True;
  if (Key = VK_TAB) and (GetKeyState(VK_CONTROL) < 0) and (Opened = nil) then
  begin
    if GetKeyState(VK_SHIFT) < 0 then ShowPage(TPage((Ord(FPage) + 3) mod 4)) else ShowPage(TPage((Ord(FPage) + 1) mod
      4));
    Exit;
  end;
  if (GetKeyState(VK_MENU) < 0) and (Opened = nil) and (Key >= Ord('1')) and (Key <= Ord('4')) then
  begin
    ShowPage(TPage(Key - Ord('1')));
    Exit;
  end;
  Result := inherited UseKey(Key);
  if Result or (Key <> VK_RETURN) or not FStub.CanFocus then Exit;
  Result := True;
  StubClick(FStub);
end;

procedure TMainForm.Offer(Button: TFlat; Items: array of string; Selected: Integer; Handler: TChosen);
const
  Border = 8;
var
  I, Rows: Integer;
  Wide, Item, Left_, Top: Double;
  List: TStringList;
  Tab: Integer;
begin
  List := TStringList.Create;
  try
    Wide := Button.W;
    for I := Low(Items) to High(Items) do
    begin
      List.Add(Items[I]);
      Tab := Pos(#9, Items[I]);
      if Tab = 0 then Item := TextWide(tsText, Items[I])
      else Item :=
        TextWide(tsText, Copy(Items[I], 1, Tab - 1)) + TextWide(tsSmall, Copy(Items[I], Tab + 1, MaxInt)) + 24;
      if Item + 60 > Wide then Wide := Item + 60;
    end;
    if Wide > 700 then Wide := 700;
    Rows := List.Count;
    Top := Button.Y + Button.H + 4;
    if Top + Rows * FMenu.RowHigh + Border > UnitsHigh - 12 then
    begin
      { No room below: as high as needed, and else with a scroll bar. }
      Top := UnitsHigh - 12 - Rows * FMenu.RowHigh - Border;
      if Top < HeaderHigh + 8 then
      begin
        Rows := Trunc((UnitsHigh - HeaderHigh - 20 - Border) / FMenu.RowHigh);
        Top := HeaderHigh + 8;
      end;
    end;
    Left_ := Button.X;
    if Left_ + Wide > UnitsWide - 12 then Left_ := UnitsWide - 12 - Wide;
    if Left_ < 12 then Left_ := 12;
    FMenu.Clear;
    FMenu.Place(Left_, Top, Wide, Rows * FMenu.RowHigh + Border);
    FMenu.SetItems(List);
    FMenu.Checked := Selected;
    FMenu.Choose(Selected);
  finally
    List.Free;
  end;
  FMenuHandler := Handler;
  FMenu.Visible := True;
  Opened := FMenu;
  Opener := Button;
end;

{ Sender is nil if the menu was left. }
procedure TMainForm.MenuPick(Sender: TObject);
var
  Index: Integer;
begin
  Index := FMenu.Selected;
  FMenu.Visible := False;
  Opened := nil;
  Opener := nil;
  if Sender <> nil then FMenuHandler(Index);
end;

function TMainForm.PickFolder(const Title: string; var Folder: string): Boolean;
const
  { FileCtrl's dialog is small and cannot be resized. }
  BIF_NEWDIALOGSTYLE = $40;
var
  Info: TBrowseInfo;
  Item: PItemIDList;
  Path: array[0..MAX_PATH] of Char;
  Saved: Integer;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.hwndOwner := Handle;
  Info.lpszTitle := PChar(Title);
  Info.pszDisplayName := Path;
  Info.ulFlags := BIF_RETURNONLYFSDIRS or BIF_NEWDIALOGSTYLE;
  { The button that opens it is up again, and background repaints stay live while the dialog runs. }
  Saved := BeginModal;
  try
    OleInitialize(nil);
    try
      Item := SHBrowseForFolder(Info);
      Result := (Item <> nil) and SHGetPathFromIDList(Item, Path);
      CoTaskMemFree(Item);
    finally
      OleUninitialize;
    end;
  finally
    EndModal(Saved);
  end;
  if Result then Folder := StripSlash(Path);
end;

function TMainForm.ShortPath(const Path: string): string;
begin
  Result := Path;
  if CompareText(WithSlash(Path), FBase) = 0 then Result := T('This folder', 'Dieser Ordner')
  else if CompareText(Copy(Path, 1, Length(FBase)), FBase) = 0 then Result := Copy(Path, Length(FBase) + 1, MaxInt);
end;

procedure TMainForm.Run(Job: TJob);
begin
  FRunning.Add(Job);
  Job.Resume;
end;

procedure TMainForm.JobMessage(var Msg: TMessage);
var
  Job: TJob;
begin
  case Msg.Msg of
    WM_JOB:
      begin
        Job := TJob(Msg.LParam);
        FRunning.Remove(Job);
        if Job = FFinding then FFinding := nil;
        if Job = FSearch then FSearch := nil;
        if Job = FWork then FWork := nil;
        if Job = FStarting then FStarting := nil;
        if Job = FSaving then FSaving := nil;
        if Job = FGlance then FGlance := nil;
        if Job = FWatch then FWatch := nil;
        if Job = FSharing then FSharing := nil;
        if Job = FPicking then FPicking := nil;
        try
          if not (csDestroying in ComponentState) then
          begin
            if FClosing or not Assigned(Job.OnDone) then KeepTicking else Job.OnDone(Job);
            if FClosing then PostMessage(Handle, WM_CLOSE, 0, 0);
          end;
        finally
          Job.Free;
        end;
      end;
    WM_SOURCE:
      if csDestroying in ComponentState then TAssetSource(Msg.LParam).Free
      else SourceFound(TAssetSource(Msg.LParam));
  else
    Msg.Result := DefWindowProc(FJobs, Msg.Msg, Msg.WParam, Msg.LParam);
  end;
end;

procedure TMainForm.FindGames(const Only: string);
begin
  FFinding := TFindGames.Create(FJobs, GamesFound);
  FFinding.Only := Only;
  FFinding.Base := FBase;
  FFinding.Home := FHome;
  FFinding.Added.Assign(FAdded);
  FFinding.Known.Assign(FKnown);
  Run(FFinding);
end;

{ Looks whether FTarget exists, and for this computer's addresses. }
procedure TMainForm.Glance;
begin
  if FGlance <> nil then Exit;
  FGlance := TGlance.Create(FJobs, GlanceDone);
  FGlance.Path := FTarget;
  FGlance.NeedAddresses := (FPage = pgLan) or (FLobby.State = lsHosting) or (FAddresses = '');
  Run(FGlance);
end;

procedure TMainForm.GlanceDone(Sender: TObject);
var
  Changed_: Boolean;
begin
  if TJob(Sender).Cancelled then Exit;
  with TGlance(Sender) do
  begin
    Changed_ := (FSeen <> Path) or (FSeenExists <> Exists) or NeedAddresses and (FAddresses <> Addresses);
    FSeen := Path;
    FSeenExists := Exists;
    if NeedAddresses then
    begin
      FAddresses := Addresses;
      FAddressesChecked := True;
    end;
  end;
  { The player has typed on. }
  if FSeen <> FTarget then Glance;
  if Changed_ then Refresh_;
end;

procedure TMainForm.GamesFound(Sender: TObject);
var
  I: Integer;
begin
  if TJob(Sender).Cancelled then Exit;
  if Sender is TOpening then
  begin
    FAddresses := TOpening(Sender).Addresses;
    FAddressesChecked := True;
  end;
  with TFindGames(Sender) do
  begin
    FGames := Games;
    FTaken.Assign(Taken);
    FProblemKey := '';
    if Only <> '' then
    begin
      Self.FindGames;
      if FGames <> nil then Refresh_;
      Exit;
    end;
  end;
  FSurveyed := True;
  FLost := '';
  if (FGames = nil) and (FSettings.Folder <> '') then FLost := FSettings.Folder;
  for I := 0 to High(FGames) do
    if FKnown.IndexOf(FGames[I].Folder) < 0 then
    begin
      FKnown.Add(FGames[I].Folder);
      Changed;
    end;
  { The first start and another choice of files need something to install from. }
  if not FSearched then SearchSources;
  if FNew then Decide;
  Refresh_;
end;

{ The game to play, or -1. The choice stays while its drive is away. }
function TMainForm.Current: Integer;
begin
  Result := BestGame(FGames, FSettings.Folder, FSettings.Build);
end;

{ The editions that the added CDs can give, once there is a choice. }
function TMainForm.Editions: TEditions;
begin
  Result := [];
  if FInstaller.SourcePath(skGerman) <> '' then Include(Result, edGerman);
  if FInstaller.SourcePath(skExpanded) <> '' then Include(Result, edExpanded);
  if FInstaller.SourcePath(skEnglish) <> '' then Include(Result, edEnglish);
  if (edEnglish in Result) and (Result <> [edEnglish]) then Include(Result, edAll)
  else if Result <> [edGerman, edExpanded] then Result := [];
end;

{ The one to install: with one CD, or without a choice, whatever there is. }
function TMainForm.InstallEdition: TEdition;
var
  Offered: TEditions;
begin
  Offered := Editions;
  if FEdition in Offered then Result := FEdition
  else if (Offered = []) or (edAll in Offered) then Result := edAll
  else Result := edExpanded;
end;

{ An installed game that the choices of the Install page would only repeat, or -1. }
function TMainForm.SameInstall: Integer;
var
  Edition: TEdition;
begin
  Edition := edAll;
  if atRules in FOriginal then Edition := InstallEdition;
  if (Edition = edAll) and (atRules in FOriginal) and (edAll in Editions) then
  begin
    { Both languages were chosen. }
    for Result := 0 to High(FGames) do
      if FGames[Result].Data.English and FGames[Result].Data.German and
        (FindMix(Copy(FGames, Result, 1), -1, FOriginal, FSettings.Build, FSettings.German, True) = 0) then Exit;
    Result := -1;
  end
  else Result := FindMix(FGames, -1, FOriginal, FSettings.Build, FSettings.German, False, Edition);
end;

{ An already-installed game matching the Install page's selection when the player did not type a custom folder, or -1. }
function TMainForm.ExistingInstall: Integer;
begin
  if (FTarget <> '') or (FProblem <> '') then Result := -1
  else Result := SameInstall;
end;

{ The one for the lobby, or -1. }
function TMainForm.LanGame: Integer;
begin
  Result := Current;
  if (Result >= 0) and (FGames[Result].Protocol <> '') then Exit;
  for Result := 0 to High(FGames) do
    if FGames[Result].Protocol <> '' then Exit;
  Result := -1;
end;

{ The chosen language if the game has it, else the other one. False if this build can use neither. }
function TMainForm.GameLanguage(const Game: TGame; Build: TBuild; var German: Boolean): Boolean;
begin
  German := FSettings.German;
  Result := Build in Game.English + Game.German;
  if Result then German := (Build in Game.German) and (German or not (Build in Game.English));
end;

function TMainForm.FirstStart: Boolean;
begin
  Result := FSurveyed and (FGames = nil);
end;

{ Installs or downloads for the Play page, which shows it and starts the game after it. }
function TMainForm.PlayJob: Boolean;
begin
  Result := (FWork <> nil) and FThenPlay and not (FWork is TSetUpTunnel);
end;

{ For so long that the page need not offer something else. }
function TMainForm.Searching: Boolean;
begin
  Result := (FSearch <> nil) and (GetTickCount - FSearchStart < SearchPatience);
end;

{ The files to play with: switches to a game that has them, or offers to install one. }
procedure TMainForm.Wish(Original: TAssetTypes);
begin
  FWish := Original;
  FNote := '';
  Decide;
  Refresh_;
end;

procedure TMainForm.Decide;
var
  Game: Integer;
begin
  { The installer belongs to the job. }
  if FWork is TInstall then Exit;
  FInstaller.Edition := edAll;
  FChoice := FInstaller.Choose(FGames, Current, FWish, FSettings.Build, FSettings.German, Game, FLack);
  FNew := FChoice <> chInstalled;
  if FChoice = chNew then
  begin
    FNewBytes := FInstaller.Bytes;
    FNewFolder := NewFolder(FWish);
  end
  else FNewFolder := '';
  if FNew or (Game = Current) then Exit;
  FSettings.Folder := FGames[Game].Folder;
  Changed;
end;

{ A folder for these files that is not there yet, such as play\holiday-german. }
function TMainForm.NewFolder(Original: TAssetTypes): string;
var
  Name: string;
  Number: Integer;
begin
  Name := 'holiday-' + FInstaller.ShortName(Original);
  Result := Name;
  Number := 1;
  while FTaken.IndexOf(Result) >= 0 do
  begin
    Inc(Number);
    Result := Name + '-' + IntToStr(Number);
  end;
  Result := FHome + 'play\' + Result;
end;

{ The choice of files, on the Play page and on the Install page. }
procedure TMainForm.RefreshChoices(Page, Mix: Boolean; Left, Top, Wide, RowTop, RowStep: Double; Original: TAssetTypes);
var
  I: Integer;
  Asset: TAssetType;
  Second: Boolean;
  High_: Double;
begin
  High_ := 30;
  if RowStep < 38 then High_ := 28;
  FUses[0].Caption := 'Original';
  FUses[1].Caption := T('Free', 'Frei');
  FUses[2].Caption := T('Mix', 'Mischen');
  FUses[0].Checked := not Mix and (Original = AllAssets);
  FUses[1].Checked := not Mix and (Original = []);
  FUses[2].Checked := Mix;
  for I := 0 to High(FUses) do
  begin
    FUses[I].Place(Left + I * Wide, Top, Wide + 2, FieldHigh);
    Show_(FUses[I], Page);
  end;
  for Asset := Low(TAssetType) to High(TAssetType) do
    for Second := False to True do
    begin
      if Page and Mix then
      begin
        if Second then FAssets[Asset, Second].Place(Inner + 448 + 124, RowTop + Ord(Asset) * RowStep, 76, High_)
        else FAssets[Asset, Second].Place(Inner + 448 + 198, RowTop + Ord(Asset) * RowStep, 58, High_);
        if Second then FAssets[Asset, Second].Caption := 'Original' else FAssets[Asset, Second].Caption :=
          T('Free', 'Frei');
        FAssets[Asset, Second].Checked := (Asset in Original) = Second;
      end;
      Show_(FAssets[Asset, Second], Page and Mix);
    end;
end;

procedure TMainForm.RefreshPlay;
var
  Page, First, Kind, Working, Choosing, Lacking: Boolean;
  Index: Integer;
  Build: TBuild;
  Asset: TAssetType;
  GermanCD: string;
begin
  Page := FPage = pgPlay;
  if not Page and not FPlayShown and ((FPage = pgInstall) or
    (not FUses[0].Visible and not FAssets[Low(TAssetType), False].Visible)) then Exit;
  FPlayShown := Page;
  Working := FWork <> nil;
  if Page and not (FWork is TInstall) then FInstaller.Edition := edAll;
  Index := Current;
  { With both kinds of files at hand the first start offers a mix, too. }
  if FirstStart and not FNew and not Working and (FLost = '') and HasOriginal and
    (FInstaller.SourcePath(skFree) <> '') then
  begin
    if FChoseKind and not FWantOriginal then FWish := [] else FWish := AllAssets;
    Decide;
  end;
  if not FNew and (Index >= 0) then
  begin
    { What an incomplete game lacks counts as original. }
    with FGames[Index].Data do
      if Original = [] then FWish := [] else FWish := AllAssets - Free;
    if (FWish <> []) and (FWish <> AllAssets) then FUnfolded := True;
  end;
  if FirstStart and not FNew then FUnfolded := False;
  First := Page and FirstStart and not FNew;
  Choosing := Page and not PlayJob and ((Index >= 0) or FNew);
  if FPage <> pgInstall then
  begin
    if Page or FUses[0].Visible or FAssets[Low(TAssetType), False].Visible then
    begin
      RefreshChoices(Choosing or Page and PlayJob and FUnfolded and (not FirstStart or FNew), FUnfolded, Inner, 250,
        410 / 3,
        156, MixStep, FWish);
      for Index := 0 to High(FUses) do
      begin
        if PlayJob then Show_(FUses[Index], False);
        FUses[Index].Enabled := not Working and (FGame = 0) and (FStarting = nil);
      end;
      for Asset := Low(TAssetType) to High(TAssetType) do
        for Kind := False to True do FAssets[Asset, Kind].Enabled := FUses[0].Enabled;
      Index := Current;
    end;
  end;
  Show_(FGameDrop, Choosing and (Index >= 0));
  Show_(FBuildDrop, False);
  if Index >= 0 then
    with FGames[Index] do
    begin
      Build := BuildOf(FGames[Index], FSettings.Build);
      FGameDrop.Caption := GameName(FGames[Index]);
      FGameDrop.Detail := ShortPath(Folder);
      FBuildDrop.Caption := Titles[Build];
      { Show the version dropdown only when more than one selectable build exists. }
      Show_(FBuildDrop, False);
      if Choosing and not FNew then
      begin
        { Count usable builds (or all builds if none are complete). }
        Kind := False;
        for Build := Low(TBuild) to High(TBuild) do
          if (Build in Builds) and (Missing[Build] = '') then Kind := True;
        Index := 0;
        for Build := Low(TBuild) to High(TBuild) do
          if (Build in Builds) and (not Kind or (Missing[Build] = '')) then Inc(Index);
        Show_(FBuildDrop, Index > 1);
      end;
      FGameDrop.Enabled := (FGame = 0) and (FStarting = nil);
      FBuildDrop.Enabled := (FGame = 0) and (FStarting = nil);
    end;
  if FNew then
  begin
    FGameDrop.Caption := T('None has these files', 'Keines hat diese Dateien');
    FGameDrop.Detail := '';
    if FChoice = chNew then
    begin
      FGameDrop.Caption := T('New', 'Neu');
      FGameDrop.Detail := ShortPath(FNewFolder);
    end;
  end;
  Show_(FLook, First and (FLost <> '') and not Working);
  Show_(FAgain, FLook.Visible);
  FLook.Caption := T('Look again', 'Noch einmal suchen');
  FAgain.Caption := T('Install again', 'Neu installieren');
  for Kind := False to True do
  begin
    Show_(FKinds[Kind], First and (FLost = '') and not Working);
    FKinds[Kind].Checked := FWantOriginal = Kind;
  end;
  FKinds[True].Caption := T('The original game', 'Das Originalspiel');
  FKinds[False].Caption := T('The free version', 'Die freie Fassung');
  if HasOriginal then
  begin
    GermanCD := FInstaller.SourcePath(skExpanded);
    if GermanCD = '' then GermanCD := FInstaller.SourcePath(skGerman);
    if GermanCD = '' then FKinds[True].Detail := T('English CD: ', 'Englische CD: ')
    else if FInstaller.SourcePath(skEnglish) = '' then FKinds[True].Detail := T('German CD: ', 'Deutsche CD: ')
    else FKinds[True].Detail := T('Both CDs: ', 'Beide CDs: ') + ShortPath(FInstaller.SourcePath(skEnglish)) + ', ';
    if GermanCD <> '' then FKinds[True].Detail := FKinds[True].Detail + ShortPath(GermanCD)
    else FKinds[True].Detail := FKinds[True].Detail + ShortPath(FInstaller.SourcePath(skEnglish));
  end
  else if FSearch <> nil then FKinds[True].Detail :=
    T('Looking for a CD or its ISO image...', 'CD oder ISO-Abbild wird gesucht...')
  else FKinds[True].Detail := T('Needs your CD or its ISO image. Choose it here.',
    'Braucht Ihre CD oder ihr ISO-Abbild. Hier w'#228'hlen.');
  if FInstaller.SourcePath(skFree) <> '' then FKinds[False].Detail := ShortPath(FInstaller.SourcePath(skFree))
  else FKinds[False].Detail :=
    T('New graphics, films and sound. Download, ', 'Neue Grafik, Filme, T'#246'ne. Download, ') + FreeSize;
  { Beside the choice of files they stand where the version is told. }
  Lacking := Choosing and FNew and not Working and not Searching and
    ((FChoice <> chNew) or not FInstaller.Speaks(FWish, FSettings.German));
  for Index := 0 to High(FHelpers) do
  begin
    if First then FHelpers[Index].Place(Inner + Index * 140, 408, 132, 36)
    else FHelpers[Index].Place(Inner + Index * 140, 404, 132, 38);
    Show_(FHelpers[Index], Lacking or First and (FLost = '') and not Working);
  end;
  FHelpers[0].Caption := T('ISO image...', 'ISO-Abbild...');
  if FNew and (FChoice = chNoFree) then
  begin
    FHelpers[1].Caption := T('Folder...', 'Ordner...');
    FHelpers[2].Caption := T('Get ', 'Laden, ') + FreeSize;
  end
  else
  begin
    FHelpers[1].Caption := T('CD or folder...', 'CD, Ordner...');
    FHelpers[2].Caption := 'archive.org...';
  end;
end;

procedure TMainForm.ComposePlay;
var
  Index: Integer;
  Game: TGame;
  Build: TBuild;
  Asset: TAssetType;
  Speaks, InGerman, Error, Lacking: Boolean;
  Title, Line, Lack: string;
begin
  Index := Current;
  if (Index < 0) and not FNew then
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, T('One moment', 'Einen Moment'));
    PrintLine(Stage, tsText, ikDeep, Inner, 180, T('Looking for your game...', 'Ihr Spiel wird gesucht...'), 412);
    Exit;
  end;
  Error := False;
  Speaks := True;
  Build := gbPlus;
  if FNew then
  begin
    if FWish = [] then Title := T('The free version', 'Die freie Fassung')
    else if FWish = AllAssets then Title := T('The original game', 'Das Originalspiel')
    else Title := T('Your own mix', 'Ihre eigene Mischung');
    case FChoice of
      chNew:
        if FInstaller.Speaks(FWish, FSettings.German) then
          Line := T('Not installed yet. In English.', 'Noch nicht installiert. Auf Deutsch.')
        else Line :=
          T('Without the English CD it speaks only German.', 'Ohne die deutsche CD spricht es nur Englisch.');
      chNoOriginal, chNoFree:
        if Searching then Line := T('Looking for the files it needs...', 'Die Dateien daf'#252'r werden gesucht...')
        else if FChoice = chNoFree then
          Line := T('The files of the free version are missing.', 'Die Dateien der freien Fassung fehlen.')
        else Line := T('A CD is missing, English or German.', 'Es fehlt eine CD, deutsch oder englisch.');
    else
      Line := FLack;
      Error := True;
    end;
  end
  else
  begin
    Game := FGames[Index];
    Build := BuildOf(Game, FSettings.Build);
    Speaks := GameLanguage(Game, Build, InGerman);
    Lack := Game.Missing[Build];
    if FGame <> 0 then Title := T('The game is running', 'Das Spiel l'#228'uft')
    else if FStarting <> nil then Title := T('Off you go', 'Gute Reise')
    else if (Lack <> '') or not Speaks then Title := T('Not complete', 'Unvollst'#228'ndig')
    else Title := T('Ready to play', 'Bereit zum Spielen');
    Line := DataTitle(Game.Data);
    Line := AnsiUpperCase(Copy(Line, 1, 1)) + Copy(Line, 2, MaxInt) + '. ';
    if Lack <> '' then
    begin
      Error := True;
      Line := T('Missing: ', 'Es fehlt: ') + Lack + '. ';
      if (Length(Lack) > 2) and (Lack[2] = ':') then
        Line := Line + T('This copy reads files from the CD. Insert it, or install the whole game.',
          'Diese Kopie liest Dateien von der CD. Legen Sie sie ein oder installieren Sie das ganze Spiel.')
      else if (Build in Classic32) and (Game.Missing[gbPlus] = '') then
        Line := T('32-bit Classic needs game files of its edition. Choose Plus.',
          '32-bit Classic braucht Spieldateien seiner Ausgabe. W'#228'hlen Sie Plus.')
      else Line := Line + T('This copy is incomplete. Install the game again.',
        'Diese Kopie ist unvollst'#228'ndig. Installieren Sie das Spiel noch einmal.');
    end
    else if not Speaks then Line := Line + T('This version cannot use it.', 'Diese Version kann sie nicht nutzen.')
    else if InGerman <> FSettings.German then Line := Line + T('It speaks only German.', 'Es spricht nur Englisch.')
    else if (Build in Game.English) and (Build in Game.German) then
      Line := Line + T('In English, also in German.', 'Auf Deutsch, auch auf Englisch.')
    else Line := Line + T('In English.', 'Auf Deutsch.');
  end;
  if FNote <> '' then
  begin
    Line := FNote;
    Error := FNoteIsError;
  end;
  if not FNew and (FNote = '') then
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 330, Title);
    if Error then PrintBox(Stage, tsSmall, ikCoralDeep, Inner, 178, 330, Line, 2)
    else if TextWide(tsText, Line) <= 330 then PrintLine(Stage, tsText, ikDeep, Inner, 178, Line, 330)
    else PrintBox(Stage, tsSmall, ikDeep, Inner, 178, 330, Line, 2);
    if (FGame <> 0) or (FStarting <> nil) then
      PrintStamp(Stage, Inner + 376, 160, 34, ikLagoonDeep, 'ISLAND', T('LIVE', 'AKTIV'), '1996')
    else if Error or (Lack <> '') or not Speaks then
      PrintStamp(Stage, Inner + 376, 160, 34, ikCoralDeep, 'ISLAND', T('CHECK', 'PR'#220'FEN'), '1996')
    else
      PrintStamp(Stage, Inner + 376, 160, 34, ikLagoonDeep, 'ISLAND', T('READY', 'BEREIT'), '1996');
  end
  else
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, Title);
    if Error then PrintBox(Stage, tsSmall, ikCoralDeep, Inner, 178, 412, Line, 2)
    else if TextWide(tsText, Line) <= 412 then PrintLine(Stage, tsText, ikDeep, Inner, 178, Line, 412)
    else PrintBox(Stage, tsSmall, ikDeep, Inner, 178, 412, Line, 2);
  end;
  PrintLine(Stage, tsSection, ikInk, Inner, 224, T('Original or free files', 'Originale oder freie Dateien'));
  if FUnfolded then
  begin
    PrintBlock(Stage, ikInk, Inner + 430, 126, 1, 326, 0);
    PrintLine(Stage, tsSection, ikInk, Inner + 448, 126, T('Your mix', 'Ihre Mischung'));
    for Asset := Low(TAssetType) to High(TAssetType) do
      PrintLine(Stage, tsSmall, ikInk, Inner + 448, 162 + Ord(Asset) * MixStep, AssetTitle(Asset), 120);
  end;
  PrintLine(Stage, tsSection, ikInk, Inner, 300, T('Game', 'Spiel'));
  if not FGameDrop.Visible then
    if FChoice = chNew then PrintLine(Stage, tsValue, ikInk, Inner, 328, ShortPath(FNewFolder), 412, True)
    else PrintLine(Stage, tsValue, ikSoft, Inner, 328, T('None has these files', 'Keines hat diese Dateien'), 412);
  Lacking := FHelpers[0].Visible;
  if Lacking then
  begin
    if FChoice = chNoFree then Line := T('Where is the free version?', 'Wo ist die freie Fassung?')
    else if FChoice = chNew then Line := T('Where is the English CD?', 'Wo ist die deutsche CD?')
    else Line := T('Where is the original game?', 'Wo ist das Originalspiel?');
    PrintLine(Stage, tsSection, ikInk, Inner, 378, Line, 412);
    Exit;
  end;
  PrintBlock(Stage, ikLine, Inner, 371, 412, 1, 0);
  PrintBlock(Stage, ikLine, Inner + 206, 382, 1, 52, 0);
  PrintLine(Stage, tsSection, ikInk, Inner, 378, 'Version');
  if not FBuildDrop.Visible then
  begin
    if FNew then Line := 'Plus' else Line := FGames[Index].Titles[Build];
    PrintLine(Stage, tsValue, ikInk, Inner, 408, Line, 200);
  end;
  PrintLine(Stage, tsSection, ikInk, Inner + 216, 378, T('Screen', 'Bildschirm'));
  if Builds[Build].Retail then Line := T('As on the CD', 'Wie auf der CD')
  else if FSettings.Width = 0 then Line := T('Full desktop', 'Ganzer Desktop')
  else Line := Format('%d x %d', [FSettings.Width, FSettings.Height]);
  PrintLine(Stage, tsValue, ikInk, Inner + 216, 408, Line, 196);
end;

{ A download or an installation. }
procedure TMainForm.ComposeWork;
var
  Percent: Integer;
  Text: string;
  Asset: TAssetType;
  Y: Double;
begin
  FWork.Progress(Percent, Text);
  if FWork is TInstall then
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, T('Installing', 'Wird installiert'));
    Text := T('Copying the game to ', 'Das Spiel wird kopiert nach ') + ShortPath(TInstall(FWork).Into) + '.';
  end
  else if FWork is TDownload then
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, T('Downloading', 'Download l'#228'uft'));
    Text := T('The free version is on its way. You can do something else in the meantime.',
      'Die freie Fassung ist unterwegs. Sie k'#246'nnen inzwischen etwas anderes tun.');
  end
  else
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, T('One moment', 'Einen Moment'));
    Text := T('Reading the files...', 'Die Dateien werden gelesen...');
  end;
  Y := 196 + PrintBox(Stage, tsText, ikDeep, Inner, 186, 412, Text, 3);
  if FThenPlay and (FWork is TDownload) then
    Y := Y + 10 + PrintBox(Stage, tsText, ikDeep, Inner, Y, 412, T('Then the launcher installs the game and starts it.',
      'Danach installiert und startet der Launcher das Spiel.'), 2)
  else if FThenPlay then
    Y := Y + 10 + PrintBox(Stage, tsText, ikDeep, Inner, Y, 412, T('Then the game starts.',
      'Danach startet das Spiel.'), 2);
  if FNote <> '' then
    if FNoteIsError then PrintBox(Stage, tsSmall, ikCoralDeep, Inner, Y, 412, FNote, 2)
    else PrintBox(Stage, tsSmall, ikInk, Inner, Y, 412, FNote, 2);
  if not FUnfolded or (FirstStart and not FNew) then Exit;
  PrintBlock(Stage, ikInk, Inner + 430, 126, 1, 326, 0);
  PrintLine(Stage, tsSection, ikInk, Inner + 448, 126, T('Your mix', 'Ihre Mischung'));
  for Asset := Low(TAssetType) to High(TAssetType) do
    PrintLine(Stage, tsSmall, ikInk, Inner + 448, 162 + Ord(Asset) * MixStep, AssetTitle(Asset), 120);
end;

{ Nothing is installed. }
procedure TMainForm.ComposeFirst;
var
  Y: Double;
begin
  if FLost <> '' then
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, T('Where is the game?', 'Wo ist das Spiel?'));
    PrintBox(Stage, tsText, ikInk, Inner, 186, 412, T('It is no longer in this folder:',
      'Es ist nicht mehr in diesem Ordner:'));
    PrintLine(Stage, tsStrong, ikInk, Inner, 212, FLost, 412, True);
    PrintBox(Stage, tsText, ikDeep, Inner, 246, 412,
      T('Connect its drive, or show the launcher where you have moved it. ' +
      'You can also install the game again.',
        'Schlie'#223'en Sie das Laufwerk an oder zeigen Sie dem Launcher den neuen Ordner. ' +
      'Sie k'#246'nnen das Spiel auch neu installieren.'), 3);
  end
  else
  begin
    PrintTitle(Stage, ikInk, Inner, 122, 412, T('Install the game', 'Spiel installieren'));
    PrintLine(Stage, tsText, ikDeep, Inner, 180, T('Which one would you like to play?',
      'Was m'#246'chten Sie spielen?'), 412);
    PrintLine(Stage, tsSection, ikInk, Inner, 382, T('Where is the original game?', 'Wo ist das Originalspiel?'), 412);
  end;
  { In the place of the line above. }
  if (FNote <> '') and (FLost = '') then
  begin
    PrintBlock(Stage, ikSand, Inner, 174, 412, 36, 0);
    Y := 174;
    if TextWide(tsSmall, FNote) <= 412 then Y := 182;
    if FNoteIsError then PrintBox(Stage, tsSmall, ikCoralDeep, Inner, Y, 412, FNote, 2)
    else PrintBox(Stage, tsSmall, ikInk, Inner, Y, 412, FNote, 2);
  end
  else if FNote <> '' then PrintBox(Stage, tsSmall, ikCoralDeep, Inner, 356, 412, FNote, 2);
end;

procedure TMainForm.RefreshStub;
var
  Index, Percent: Integer;
  Build: TBuild;
  Text, Detail: string;
  German, Possible: Boolean;

  procedure Take(Action: TAction; const English, German: string; Enabled: Boolean = True; const Detail_: string = '');
  begin
    FAction := Action;
    Text := T(English, German);
    Detail := Detail_;
    Possible := Enabled;
  end;

  procedure TakePlay;
  begin
    if FGame <> 0 then Take(acNone, 'Play', 'Spielen', False)
    else if FLobby.State in [lsHosting, lsJoined] then
      Take(acNone, 'Play', 'Spielen', False, T('Leave the lobby first', 'Zuerst die Lobby verlassen'))
    else if (FLobby.State = lsJoining) or FDialing then
      Take(acNone, 'Play', 'Spielen', False, T('Cancel joining first', 'Zuerst den Beitritt abbrechen'))
    else if FNew then
      if FWork <> nil then Take(acNone, 'Play', 'Spielen', False, T('Another job is running',
        'Ein anderer Vorgang l'#228'uft'))
      else if FChoice = chNew then
        Take(acBuild, 'Play', 'Spielen', True, T('Installs it first, ', 'Installiert zuerst, ') +
          IntToStr((FNewBytes + 1024 * 1024 - 1) div (1024 * 1024)) + #160'MB')
      else if Searching then Take(acNone, 'Searching', 'Suche', False)
      else if FChoice = chNoFree then Take(acSource, 'Download and play', 'Laden und spielen', True, FreeSize)
      else Take(acSource, 'Choose the ISO...', 'ISO w'#228'hlen...')
    else if Index < 0 then
    begin
      if not FSurveyed then Take(acNone, 'Play', 'Spielen', False)
      else if FLost <> '' then Take(acLocate, 'Choose folder', 'Ordner w'#228'hlen')
      else if FWantOriginal and not HasOriginal then
        if Searching then Take(acNone, 'Searching', 'Suche', False)
        else Take(acGet, 'Choose the ISO...', 'ISO w'#228'hlen...')
      else if FWantOriginal or (FInstaller.SourcePath(skFree) <> '') then
        Take(acGet, 'Install and play', 'Installieren und spielen')
      else if Searching then Take(acNone, 'Searching', 'Suche', False)
      else Take(acGet, 'Download and play', 'Laden und spielen', True, FreeSize);
    end
    else if (FGames[Index].Missing[Build] <> '') or not GameLanguage(FGames[Index], Build, German) then
      Take(acInstallPage, 'Install again', 'Neu installieren')
    else Take(acPlay, 'Play', 'Spielen', FStarting = nil);
  end;

begin
  Index := Current;
  Build := gbPlus;
  if Index >= 0 then Build := BuildOf(FGames[Index], FSettings.Build);
  Percent := -1;
  Text := '';
  if FClosing then Take(acNone, 'Closing...', 'Schlie'#223't...', False)
  else if (FWork <> nil) and
    (((FWork is TSetUpTunnel) and (FPage = pgLan)) or
    (not (FWork is TSetUpTunnel) and ((Index < 0) or (FPage = pgInstall) or FThenPlay and (FPage in [pgPlay,
      pgSettings])))) then
  begin
    FWork.Progress(Percent, Detail);
    if Percent < 0 then Percent := 0;
    FAction := acNone;
    Text := IntToStr(Percent) + ' %';
    if Detail = '' then Detail := T('Starting...', 'Beginnt...');
    Possible := False;
  end
  else
    case FPage of
      pgPlay, pgSettings: TakePlay;
      pgInstall:
        if FWork is TSetUpTunnel then
          Take(acNone, 'Install', 'Installieren', False, T('Another job is running', 'Ein anderer Vorgang l'#228'uft'))
        else if ExistingInstall >= 0 then
        begin
          if FLobby.State in [lsHosting, lsJoined] then
            Take(acNone, 'Play existing', 'Vorhandenes spielen', False, T('Leave the lobby first',
              'Zuerst die Lobby verlassen'))
          else if (FLobby.State = lsJoining) or FDialing then
            Take(acNone, 'Play existing', 'Vorhandenes spielen', False, T('Cancel joining first',
              'Zuerst den Beitritt abbrechen'))
          else
            Take(acPlayExisting, 'Play existing', 'Vorhandenes spielen', (FGame = 0) and (FStarting = nil) and
              (FWork = nil),
              ShortPath(FGames[ExistingInstall].Folder));
        end
        else Take(acInstall, 'Install', 'Installieren', FWork = nil);
      pgLan:
        if FSurveyed and (LanGame < 0) then Take(acInstallPage, 'Install the game', 'Spiel installieren')
        else if FLobby.State in [lsBrowsing, lsJoining] then
          Take(acOpenLobby, 'Open a lobby', 'Lobby '#246'ffnen', (FLobby.State = lsBrowsing) and not FDialing and
            (FWork = nil) and
            (LanGame >= 0) and (FGame = 0))
        else if FLobby.State = lsJoined then
          if FLobby.Ready then Take(acNone, 'Waiting for the host', 'Warten auf Gastgeber', False)
          else Take(acReady, 'I am ready', 'Ich bin bereit', FLobby.SameGame and (FGame = 0))
        else if (FTunnel.State <> tsOff) and not FLobby.HasPeer then
          if FCopied then Take(acCopyCode, 'Copy it again', 'Noch einmal kopieren', FTunnel.State = tsOpen)
          else Take(acCopyCode, 'Copy the invite code', 'Einladungscode kopieren', FTunnel.State = tsOpen)
        else Take(acStart, 'Start the game', 'Spiel starten', FLobby.CanStart and (FGame = 0) and (FStarting = nil));
    end;
  if FAction = acInstall then Possible := Possible and (FProblem = '');
  FStub.Place(PassLeft, Perforation, PassWide, PassBottom - Perforation);
  FStub.Caption := Text;
  FStub.Detail := Detail;
  FStub.Percent := Percent;
  FStub.Enabled := Possible;
  { The bars name the version that will start. }
  if (FAction = acPlayExisting) and (ExistingInstall >= 0) then
  begin
    Index := ExistingInstall;
    Build := BuildOf(FGames[Index], FSettings.Build);
  end
  else if (FPage = pgLan) or ((FPage = pgInstall) and (FAction = acInstall)) or
    ((FPage in [pgPlay, pgSettings]) and FNew) then Build := gbPlus;
  case Build of
    gbEnglish32: FStub.Code := '32EN';
    gbExpanded32: FStub.Code := '32DX';
    gbGerman32: FStub.Code := '32DE';
    gbEnglish16: FStub.Code := '16EN';
    gbExpanded16: FStub.Code := '16DX';
    gbGerman16:
      if (Index >= 0) and (gbGerman16 in FGames[Index].English) then FStub.Code := '16EN'
      else FStub.Code := '16DE';
  else
    FStub.Code := 'PLUS';
  end;
  Show_(FStub, FTear = 0);
end;

procedure TMainForm.CodeShared(Sender: TObject);
begin
  if TJob(Sender).Error <> '' then FChat.Add(TJob(Sender).Error);
end;

procedure TMainForm.StubClick(Sender: TObject);
var
  Index: Integer;
  Address: string;
begin
  case FAction of
    acPlay:
      begin
        FNote := '';
        Index := Current;
        if Index < 0 then Exit;
        Launch(Index, BuildOf(FGames[Index], FSettings.Build), gmSolo, '');
      end;
    acPlayExisting:
      begin
        Index := ExistingInstall;
        if Index < 0 then Exit;
        FSettings.Folder := FGames[Index].Folder;
        FNote := '';
        FNew := False;
        with FGames[Index].Data do FUnfolded := (Original <> []) and (Original <> AllAssets);
        Changed;
        ShowPage(pgPlay);
        Launch(Index, BuildOf(FGames[Index], FSettings.Build), gmSolo, '');
      end;
    acGet:
      begin
        if FPage <> pgPlay then ShowPage(pgPlay);
        if FWantOriginal and not HasOriginal then ImageClick(nil)
        else if not FWantOriginal and (FInstaller.SourcePath(skFree) = '') then Download(True)
        else
        begin
          if FWantOriginal then FOriginal := AllAssets else FOriginal := [];
          Install(FOriginal, NewFolder(FOriginal), True);
        end;
      end;
    acBuild:
      begin
        if FPage <> pgPlay then ShowPage(pgPlay);
        Install(FWish, FNewFolder, True);
      end;
    acSource:
      begin
        if FPage <> pgPlay then ShowPage(pgPlay);
        if FChoice = chNoFree then Download(True) else ImageClick(nil);
      end;
    acLocate:
      begin
        if FPage <> pgPlay then ShowPage(pgPlay);
        PickGame;
      end;
    acInstallPage: ShowPage(pgInstall);
    acInstall: if FTarget <> '' then Install(FOriginal, FTarget, False) else Install(FOriginal, FDefaultTarget, False);
    acOpenLobby: CreateLobby(nil);
    acCopyCode:
      begin
        FCopied := False;
        try
          FTunnel.CopyCode;
          FCopied := True;
        except
          { Another program holds the clipboard. }
          on E: Exception do FChat.Add(E.Message);
        end;
        if FCopied and (HostSystem <> '') and (FSharing = nil) then
        begin
          FSharing := TShareCode.Create(FJobs, CodeShared);
          FSharing.Tunnel := FTunnel;
          FSharing.Code := FTunnel.Code;
          Run(FSharing);
        end;
        Refresh_;
      end;
    acStart:
      begin
        Index := BestGame(FGames, FLanFolder, gbPlus);
        if Index < 0 then Exit;
        Address := '';
        if FTunnel.State <> tsOff then Address := Loopback;
        Launch(Index, gbPlus, gmHost, Address, FLobby.PeerAddress);
      end;
    acReady: FLobby.SetReady(True);
  end;
end;

procedure TMainForm.Launch(Index: Integer; Build: TBuild; Mode: TMode; const Address, Guest: string);
var
  Settings: TSettings;
  Smooth: BOOL;
const
  SPI_GETCLIENTAREAANIMATION = $1042;
begin
  if FClosing or (FStarting <> nil) or (FGame <> 0) then Exit;
  Settings := FSettings;
  GameLanguage(FGames[Index], Build, Settings.German);
  FMode := Mode;
  FStarting := TStart.Create(FJobs, Started);
  FStarting.Folder := FGames[Index].Folder;
  FStarting.Build := Build;
  FStarting.Arguments := Arguments(Settings, Build, Mode, Address, Guest);
  FStarting.Hosts := Mode = gmHost;
  Run(FStarting);
  { Meanwhile the stub comes off the pass. }
  FTornText := FStub.Caption;
  if Mode = gmJoin then FTornText := T('Play', 'Spielen');
  Smooth := True;
  if not SystemParametersInfo(SPI_GETCLIENTAREAANIMATION, 0, @Smooth, 0) then Smooth := True;
  FTearStart := GetTickCount;
  if not Smooth then Dec(FTearStart, TearTime);
  FTear := 0.01;
  Refresh_;
  FTearTimer.Enabled := True;
end;

procedure TMainForm.Tear(Sender: TObject);
begin
  FTear := (GetTickCount - FTearStart) / TearTime;
  if FTear <= 0 then FTear := 0.01;
  if FTear > 1 then FTear := 1;
  Redraw;
  if (FTear < 1) or (FStarting <> nil) then Exit;
  FTearTimer.Enabled := False;
  if FGame <> 0 then ShowWindow(Handle, SW_MINIMIZE);
  { Restore normal stub layout once animation ends so other tabs and Copy it again remain usable. }
  FTear := 0;
  Refresh_;
end;

procedure TMainForm.Started(Sender: TObject);
begin
  with TStart(Sender) do
    if Error = '' then
    begin
      FGame := Process;
      Process := 0;
      FWatch := TWatch.Create(FJobs, GameOver);
      FWatch.Process := FGame;
      Run(FWatch);
      FOpened := False;
      if FMode = gmHost then FLobby.GameStarted;
    end
    else
    begin
      { Perhaps deleted since the list was made. }
      if FFinding = nil then FindGames;
      if FMode = gmSolo then SayAsync(Error, True)
      else if FLobby.State = lsBrowsing then FFindText := Error
      else FChat.Add(Error);
      if not Builds[Build].Win32 and (FWork = nil) then
      begin
        FQuietOpen := True;
        OpenSource(Folder, False);
      end;
    end;
  Refresh_;
end;

procedure TMainForm.GameOver(Sender: TObject);
var
  Code: DWORD;
  Text: string;
begin
  GetExitCodeProcess(FGame, Code);
  CloseHandle(FGame);
  FGame := 0;
  FTear := 0;
  FTearTimer.Enabled := False;
  if FMode <> gmSolo then FLobby.GameEnded;
  if (FTunnel.State <> tsOff) and (FLobby.State = lsBrowsing) and (FStarting = nil) and not FDialing then
    FTunnel.Stop;
  if IsIconic(Handle) then ShowWindow(Handle, SW_RESTORE);
  Text := '';
  if Code <> 0 then Text := Format(T('The game ended with error %d.', 'Das Spiel endete mit Fehler %d.'), [Code]);
  if Text <> '' then
    if FMode = gmSolo then SayAsync(Text, True)
    else if FLobby.State = lsBrowsing then FFindText := Text
    else FChat.Add(Text);
  Refresh_;
end;

{ Runs only while something needs it. }
procedure TMainForm.Tick(Sender: TObject);
begin
  Inc(FTicks);
  if FDirty then Save;
  if not FClosing then FLobby.Tick;
  FTunnel.Tick;
  { A running game keeps its connection when the lobby closes. }
  if (FTunnel.State <> tsOff) and (FLobby.State = lsBrowsing) and ((FGame = 0) or (FMode = gmSolo)) and
    (FStarting = nil) and not FDialing then
    FTunnel.Stop;
  if not FClosing and (FGame <> 0) and (FMode = gmHost) and not FOpened and (FTicks mod TicksPerSecond = 0) and
    IsListening(GamePort) then
  begin
    FOpened := True;
    FLobby.GameOpened;
  end;
  if (FSearch <> nil) and not FImpatient and not Searching then
  begin
    { The page offers something else now. }
    FImpatient := True;
    if FNew or FirstStart or (FPage = pgInstall) then Refresh_ else KeepTicking;
  end
  else if (FWork <> nil) and not IsIconic(Handle) then Refresh_
  else KeepTicking;
end;

procedure TMainForm.GameClick(Sender: TObject);
var
  Items: array of string;
  I: Integer;
begin
  FOffered := FGames;
  SetLength(Items, Length(FGames) + 2);
  for I := 0 to High(FGames) do Items[I] := GameName(FGames[I]) + #9 + ShortPath(FGames[I].Folder);
  Items[High(Items) - 1] := T('Add a folder with a game...', 'Ordner mit einem Spiel hinzuf'#252'gen...');
  Items[High(Items)] := T('Install another game...', 'Weiteres Spiel installieren...');
  Offer(FGameDrop, Items, Current, GameChosen);
end;

{ From the open list. False if Index is below the games. }
function TMainForm.TakeGame(Index: Integer): Boolean;
begin
  Result := (Index >= 0) and (Index <= High(FOffered));
  if not Result then Exit;
  FSettings.Folder := FOffered[Index].Folder;
  FNote := '';
  FNew := False;
  FUnfolded := False;
  Changed;
  Refresh_;
end;

procedure TMainForm.GameChosen(Index: Integer);
begin
  if TakeGame(Index) then Exit;
  if Index = Length(FOffered) then PickGame else ShowPage(pgInstall);
end;

{ Adds a game that is installed already, or a CD. }
procedure TMainForm.PickGame;
var
  Folder: string;
begin
  if FPicking <> nil then Exit;
  if not PickFolder(T('Folder with an installed game', 'Ordner mit einem installierten Spiel'), Folder) then Exit;
  FPicking := TPickGame.Create(FJobs, GamePicked);
  FPicking.Folder := Folder;
  Run(FPicking);
end;

procedure TMainForm.GamePicked(Sender: TObject);
begin
  with TPickGame(Sender) do
  begin
    if Game = '' then
    begin
      if FWork <> nil then
      begin
        SayAsync(T('Wait for the running job to finish first.',
          'Warten Sie zuerst, bis der laufende Vorgang beendet ist.'),
          True, False);
        Refresh_;
        Exit;
      end;
      { Perhaps a CD or its copy. }
      if (FirstStart or FNew) and (FPage <> pgInstall) then
      begin
        if FPage <> pgPlay then ShowPage(pgPlay);
        OpenSource(Folder, True);
      end
      else OpenSource(Folder, False);
      Exit;
    end;
    FSettings.Folder := Game;
    if FAdded.IndexOf(Folder) < 0 then FAdded.Add(Folder);
  end;
  FNote := '';
  FNew := False;
  FUnfolded := False;
  Changed;
  if FFinding <> nil then FFinding.Cancel;
  FindGames(FSettings.Folder);
end;

procedure TMainForm.LookClick(Sender: TObject);
begin
  FNote := '';
  if FFinding = nil then FindGames;
end;

procedure TMainForm.AgainClick(Sender: TObject);
begin
  ShowPage(pgInstall);
end;

procedure TMainForm.LanGameClick(Sender: TObject);
var
  Items: array of string;
  I, Selected: Integer;
begin
  Items := nil;
  FOffered := nil;
  Selected := -1;
  for I := 0 to High(FGames) do
    if FGames[I].Protocol <> '' then
    begin
      if I = LanGame then Selected := Length(Items);
      SetLength(FOffered, Length(FOffered) + 1);
      FOffered[High(FOffered)] := FGames[I];
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)] := GameName(FGames[I]) + #9 + ShortPath(FGames[I].Folder);
    end;
  SetLength(Items, Length(Items) + 1);
  Items[High(Items)] := T('Install another game...', 'Weiteres Spiel installieren...');
  Offer(FLanGame, Items, Selected, LanGameChosen);
end;

procedure TMainForm.LanGameChosen(Index: Integer);
begin
  if not TakeGame(Index) then ShowPage(pgInstall);
end;

procedure TMainForm.BuildClick(Sender: TObject);
var
  Items: array of string;
  Build: TBuild;
  Selected, Index: Integer;
  UsableOnly: Boolean;
begin
  Index := Current;
  if Index < 0 then Exit;
  Selected := -1;
  Items := nil;
  FOffered := Copy(FGames, Index, 1);
  UsableOnly := False;
  with FOffered[0] do
  begin
    for Build := Low(TBuild) to High(TBuild) do
      if (Build in Builds) and (Missing[Build] = '') then UsableOnly := True;
    for Build := Low(TBuild) to High(TBuild) do
      if (Build in Builds) and (not UsableOnly or (Missing[Build] = '')) then
      begin
        SetLength(Items, Length(Items) + 1);
        Items[High(Items)] := Titles[Build];
        if Build = BuildOf(FOffered[0], FSettings.Build) then Selected := High(Items);
      end;
  end;
  Offer(FBuildDrop, Items, Selected, BuildChosen);
end;

procedure TMainForm.BuildChosen(Index: Integer);
var
  Build: TBuild;
  UsableOnly: Boolean;
begin
  if Length(FOffered) = 0 then Exit;
  UsableOnly := False;
  for Build := Low(TBuild) to High(TBuild) do
    if (Build in FOffered[0].Builds) and (FOffered[0].Missing[Build] = '') then UsableOnly := True;
  for Build := Low(TBuild) to High(TBuild) do
    if (Build in FOffered[0].Builds) and (not UsableOnly or (FOffered[0].Missing[Build] = '')) then
    begin
      if Index = 0 then FSettings.Build := Build;
      Dec(Index);
    end;
  FNote := '';
  Changed;
  Refresh_;
end;

procedure TMainForm.KindClick(Sender: TObject);
begin
  FWantOriginal := TFlat(Sender).Tag = 1;
  FChoseKind := True;
  FNote := '';
  Refresh_;
  if FWantOriginal and not HasOriginal and (FSearch = nil) then ImageClick(nil);
end;

procedure TMainForm.NameChange(Sender: TObject);
begin
  FSettings.PlayerName := CleanText(FName.Text, MaxName);
  Changed;
end;

procedure TMainForm.AddressChange(Sender: TObject);
begin
  FSettings.HostAddress := Trim(FAddress.Text);
  Changed;
end;

procedure TMainForm.AddressEnter(Sender: TObject);
begin
  if FJoinAddress.Enabled and (FLobby.State = lsBrowsing) then AddressClick(nil);
end;

procedure TMainForm.RefreshLan;
var
  Page, Browsing, Free, Joining, Internet: Boolean;
  I: Integer;
  List: TStringList;
begin
  Page := FPage = pgLan;
  if not Page and not FLanShown then Exit;
  FLanShown := Page;
  Browsing := Page and (FLobby.State in [lsBrowsing, lsJoining]);
  Show_(FName, Browsing);
  Show_(FLanGame, Browsing);
  for Internet := False to True do
  begin
    Show_(FNets[Internet], Browsing);
    FNets[Internet].Checked := FSettings.Internet = Internet;
    FNets[Internet].Enabled := (FLobby.State = lsBrowsing) and not FDialing and (FWork = nil);
  end;
  FNets[False].Caption := T('This network', 'Dieses Netzwerk');
  FNets[True].Caption := 'Internet';
  Show_(FLobbies, Browsing and not FSettings.Internet);
  Show_(FAddress, Browsing and not FSettings.Internet);
  Show_(FJoinAddress, Browsing and not FSettings.Internet);
  Show_(FCode, Browsing and FSettings.Internet);
  Show_(FJoinCode, Browsing and FSettings.Internet);
  Show_(FChat, Page and not Browsing);
  Show_(FSay, Page and not Browsing);
  Show_(FSend, Page and not Browsing);
  Show_(FLeave, Page and not Browsing);
  Show_(FUnready, Page and (FLobby.State = lsJoined) and FLobby.Ready);
  if not Page then Exit;
  if not Browsing then
  begin
    FSay.Enabled := FLobby.HasPeer;
    if FLobby.HasPeer then FSay.Cue := T('Write a message...', 'Nachricht schreiben...')
    else FSay.Cue := T('Waiting for a player...', 'Warte auf einen Spieler...');
    FSend.Caption := T('Send', 'Senden');
    FSend.Enabled := FLobby.HasPeer;
    FLeave.Caption := T('Leave the lobby', 'Lobby verlassen');
    FLeave.Enabled := FStarting = nil;
    FUnready.Caption := T('Not ready', 'Nicht bereit');
    FUnready.Enabled := (FGame = 0) and (FStarting = nil);
    FChat.Cue := T('Messages appear here.', 'Hier erscheinen die Nachrichten.');
    Exit;
  end;
  if (Length(FLobby.Found) > 0) or (FLobbies.Items.Count > 0) then
  begin
    List := TStringList.Create;
    try
      for I := 0 to High(FLobby.Found) do
        if FLobby.Found[I].Full then List.Add(FLobby.Found[I].Name + T(' (full)',
          ' (voll)') + #9 + FLobby.Found[I].Address + #9)
        else List.Add(FLobby.Found[I].Name + #9 + FLobby.Found[I].Address);
      FLobbies.SetItems(List);
    finally
      List.Free;
    end;
  end;
  FLobbies.Action := T('Join', 'Beitreten');
  FLobbies.Cue := T('Looking for lobbies on this network...', 'Lobbys in diesem Netzwerk werden gesucht...');
  I := LanGame;
  FLanGame.Caption := T('None yet', 'Noch keins');
  FLanGame.Detail := '';
  if I >= 0 then
  begin
    FLanGame.Caption := GameName(FGames[I]);
    FLanGame.Detail := ShortPath(FGames[I].Folder);
  end;
  Free := (I >= 0) and (FGame = 0) and (FStarting = nil) and (FWork = nil) and not FDialing;
  Joining := FLobby.State = lsJoining;
  FName.Enabled := not Joining and not FDialing;
  FLanGame.Enabled := not Joining and (FGame = 0) and (FStarting = nil) and (FWork = nil) and not FDialing;
  FLobbies.Enabled := Free and not Joining;
  FJoinAddress.Enabled := not FClosing and (Free or Joining);
  if Joining then FJoinAddress.Caption := T('Cancel', 'Abbrechen') else FJoinAddress.Caption := T('Join', 'Beitreten');
  FJoinCode.Enabled := not FClosing and (Free or FDialing or Joining or (FWork is TSetUpTunnel));
  if FDialing or Joining or (FWork is TSetUpTunnel) then FJoinCode.Caption := T('Cancel', 'Abbrechen')
  else FJoinCode.Caption := T('Join', 'Beitreten');
end;

procedure TMainForm.ComposeLan;
const
  Column = 416;
var
  Line: string;
  Percent: Integer;
  Y: Double;
  Error: Boolean;
begin
  PrintBlock(Stage, ikInk, Column - 16, 126, 1, 326, 0);
  PrintLine(Stage, tsSection, ikInk, Inner, 126, T('Your name', 'Ihr Name'));
  PrintLine(Stage, tsSection, ikInk, Inner, 206, T('Your game. The other player''s data may differ.',
    'Ihr Spiel. Die Daten d'#252'rfen verschieden sein.'), 324);
  PrintLine(Stage, tsSection, ikInk, Inner, 286, T('Play with someone on', 'Mitspieler in'));
  Error := FFindText <> '';
  if FWork is TSetUpTunnel then
  begin
    FWork.Progress(Percent, Line);
    Line := T('Downloading tailcat: ', 'tailcat wird geladen: ') + Line;
    Error := False;
  end
  else if FDialing or (FLobby.State = lsJoining) and FSettings.Internet then
    Line := T('Connecting over the internet...', 'Verbinde '#252'ber das Internet...')
  else if FLobby.State = lsJoining then Line := T('Connecting to ', 'Verbinde mit ') + FLobby.Address + '...'
  else if Error then Line := FFindText
  else if FGame <> 0 then
    Line := T('Close the running game before starting multiplayer.',
      'Schlie'#223'en Sie zuerst das laufende Spiel, um im Mehrspieler zu starten.')
  else if FWork <> nil then
    Line := T('Wait for the running download or installation to finish.',
      'Warten Sie, bis der laufende Download oder die Installation beendet ist.')
  else if FSurveyed and (LanGame < 0) then
    Line := T('First install the game. A CD or the free version will do.',
      'Installieren Sie zuerst das Spiel. Eine CD oder die freie Fassung gen'#252'gt.')
  else if FSettings.Internet then Line := T('Open a lobby and send its invite code to the other player.',
    #214'ffnen Sie eine Lobby und schicken Sie dem Mitspieler ihren Einladungscode.')
  else Line :=
    T('Open a lobby, or join one from the list.', #214'ffnen Sie eine Lobby oder treten Sie einer aus der Liste bei.');
  if Error then PrintBox(Stage, tsSmall, ikCoralDeep, Inner, 364, 316, Line, 4)
  else PrintBox(Stage, tsSmall, ikDeep, Inner, 364, 316, Line, 4);
  if not FSettings.Internet then
  begin
    PrintLine(Stage, tsSection, ikInk, Column, 126, T('Open lobbies', 'Offene Lobbys'));
    PrintLine(Stage, tsSection, ikInk, Column, 384, T('Not in the list? Enter the host''s address.',
      'Nicht in der Liste? Adresse des Gastgebers eingeben.'), 356);
    Exit;
  end;
  PrintLine(Stage, tsSection, ikInk, Column, 126, T('Invite code from the host', 'Einladungscode des Gastgebers'));
  Y := 208;
  Y := Y + PrintBox(Stage, tsText, ikInk, Column, Y, 356,
    T('One player opens a lobby, copies the invite code and sends it ' +
    'to the other, who pastes it here.',
      'Ein Spieler '#246'ffnet eine Lobby, kopiert den Einladungscode und schickt ihn ' +
    'dem anderen, der ihn hier einf'#252'gt.')) + 12;
  Y := Y + PrintBox(Stage, tsSmall, ikDeep, Column, Y, 356,
    T('The connection is encrypted and needs no account and no open ' +
    'port. Whoever has the code can enter, so send it privately. It works until the host leaves.',
    'Die Verbindung ist verschl'#252'sselt und braucht weder Konto noch offenen Port. ' +
    'Wer den Code hat, kann beitreten: ' +
    'Schicken Sie ihn privat. Er gilt, bis der Gastgeber geht.')) + 10;
  if not FHasTailcat then
    PrintBox(Stage, tsSmall, ikDeep, Column, Y, 356, T('The first time, the launcher downloads tailcat by Tailscale ' +
      '(7'#160'MB), which makes the connection.',
        'Beim ersten Mal l'#228'dt der Launcher tailcat von Tailscale (7'#160'MB), ' +
      'das die Verbindung herstellt.'), 3);
end;

procedure TMainForm.ComposeRoom;
const
  Column = 416;
var
  Hosting, Inviting: Boolean;
  Line: string;

  procedure Player(Y: Double; const Role, Name, State: string; Ready: Boolean);
  var
    Wide: Double;
  begin
    PrintLine(Stage, tsSection, ikInk, Inner, Y, Role);
    Wide := TextWide(tsStrong, State);
    PrintLine(Stage, tsValue, ikInk, Inner, Y + 22, Name, 316 - Wide - 40);
    if State = '' then Exit;
    if Ready then Framed(Stage, Inner + 316 - Wide - 20, Y + 20, Wide + 20, 28, 4, ikLagoon, ikInk, Thin);
    PrintLine(Stage, tsStrong, ikInk, Inner + 316 - Wide - 10, Y + 22, State);
  end;

begin
  PrintBlock(Stage, ikInk, Column - 16, 126, 1, 326, 0);
  Hosting := FLobby.State = lsHosting;
  if Hosting then
  begin
    Player(126, T('Host', 'Gastgeber'), FSettings.PlayerName, T('ready', 'bereit'), True);
    if FLobby.HasPeer then
    begin
      if FLobby.Ready then Player(194, T('Guest', 'Gast'), FLobby.PeerName, T('ready', 'bereit'), True)
      else Player(194, T('Guest', 'Gast'), FLobby.PeerName, T('not ready', 'nicht bereit'), False);
    end
    else
    begin
      PrintLine(Stage, tsSection, ikInk, Inner, 194, T('Guest', 'Gast'));
      PrintLine(Stage, tsValue, ikDeep, Inner, 216, T('Waiting for a player...', 'Warte auf einen Spieler...'), 316);
    end;
  end
  else
  begin
    Player(126, T('Host', 'Gastgeber'), FLobby.PeerName, T('ready', 'bereit'), True);
    if FLobby.Ready then Player(194, T('Guest', 'Gast'), FSettings.PlayerName, T('ready', 'bereit'), True)
    else Player(194, T('Guest', 'Gast'), FSettings.PlayerName, T('not ready', 'nicht bereit'), False);
  end;
  PrintLine(Stage, tsSection, ikInk, Column, 126, 'Chat');
  Inviting := Hosting and (FTunnel.State <> tsOff) and not FLobby.HasPeer;
  if FLobby.HasPeer and not FLobby.SameGame then
    Line := T('The two games have different LAN versions and cannot play together. Get the same release on both ' +
      'computers and start it once.',
        'Die beiden Spiele haben verschiedene LAN-Versionen und k'#246'nnen nicht zusammen ' +
      'spielen. Laden Sie auf beiden Computern dieselbe Version und starten Sie sie einmal.')
  else if FLobby.HostStarted and Hosting then
    Line := T('Choose 2 players or load a LAN game. When the map opens, the other player joins automatically.',
      'W'#228'hlen Sie 2 Spieler oder laden Sie ein LAN-Spiel. '#214'ffnet sich die Karte, ' +
      'tritt der andere Spieler von selbst bei.')
  else if FLobby.HostStarted and FLobby.Ready then
    Line := T('The host is setting up the island. Your game starts by itself.',
      'Der Gastgeber bereitet die Insel vor. Ihr Spiel startet von selbst.')
  else if FLobby.HostStarted then
    Line := T('The host is setting up the island. Your game starts by itself once you are ready.',
      'Der Gastgeber bereitet die Insel vor. Ihr Spiel startet von selbst, sobald Sie bereit sind.')
  else if FLobby.CanStart then
    if FGame <> 0 then Line :=
      T('Close the running game before starting.', 'Schlie'#223'en Sie zuerst das laufende Spiel.')
    else Line := T('Both players are ready. Start the game.', 'Beide Spieler sind bereit. Starten Sie das Spiel.')
  else if Hosting and FLobby.HasPeer then
    Line := T('You can start the game once the other player is ready.',
      'Sie k'#246'nnen das Spiel starten, sobald der andere Spieler bereit ist.')
  else if Inviting and (FTunnel.State = tsStarting) then Line :=
    T('Getting an invite code...', 'Einladungscode wird erstellt...')
  else if Inviting and (FTunnel.State = tsFailed) then
    Line := FTunnel.Error + #13#10 + T('Leave the lobby and open a new one.',
      'Verlassen Sie die Lobby und '#246'ffnen Sie eine neue.')
  else if Inviting then
  begin
    if FCopied then Line := T('Copied. ', 'Kopiert. ') else Line := '';
    Line := Line + T('Send the invite code to the other player privately: whoever has it can enter. It works until ' +
      'you leave the lobby.',
        'Schicken Sie den Einladungscode dem anderen Spieler privat: Wer ihn hat, kann beitreten. ' +
      'Er gilt, bis Sie die Lobby verlassen.');
  end
  else if Hosting then
  begin
    Line := FAddresses;
    if Line = '' then Line := T('none, this computer has no network', 'keine, dieser Computer hat kein Netzwerk');
    Line := T('Others on this network see the lobby in their list. Your address: ',
      'Andere in diesem Netzwerk sehen die Lobby in ihrer Liste. Ihre Adresse: ') + Line + #13#10 +
      T('Nobody comes? The firewall must allow the launcher and the game.',
      'Niemand kommt? Die Firewall muss den Launcher und das Spiel zulassen.');
  end
  else if FLobby.Ready then
    Line := T('Waiting for the host to start the game.', 'Warte darauf, dass der Gastgeber das Spiel startet.')
  else Line := T('The host can start once you are ready.', 'Der Gastgeber kann starten, sobald Sie bereit sind.');
  PrintBox(Stage, tsSmall, ikInk, Inner, 268, 316, Line, 6);
end;

procedure TMainForm.LobbyChange(Sender: TObject);
begin
  Refresh_;
end;

{ A lobby can be opened or joined: there is a game and a name. }
function TMainForm.LobbyReady: Boolean;
begin
  FFindText := '';
  FLanFolder := '';
  if LanGame >= 0 then FLanFolder := FGames[LanGame].Folder;
  if FSettings.PlayerName = '' then
  begin
    FFindText := T('Enter your name.', 'Geben Sie Ihren Namen ein.');
    if FName.CanFocus then FName.SetFocus;
  end;
  Result := (FLanFolder <> '') and (FFindText = '');
  FChat.Clear;
  Refresh_;
end;

procedure TMainForm.CreateLobby(Sender: TObject);
var
  Address: string;
begin
  if (FGame <> 0) or (FStarting <> nil) or not LobbyReady or FSettings.Internet and not SetUpTunnel(CreateLobby) then
    Exit;
  FCopied := False;
  Address := '';
  if not FSettings.Internet then FTunnel.Stop else Address := Loopback; { only through the tunnel }
  try
    FLobby.Host(FSettings.PlayerName, FGames[LanGame].Protocol, Address);
    if FSettings.Internet then
    try
      FTunnel.Serve;
    except
      FLobby.Leave;
      raise;
    end
    else if FAddresses = '' then Glance;
  except
    on E: Exception do
    begin
      FFindText := E.Message;
      Refresh_;
    end;
  end;
end;

procedure TMainForm.JoinHost(const Address: string; Patience: DWORD);
begin
  if FClosing or (FGame <> 0) or (FStarting <> nil) or not LobbyReady then Exit;
  if not FSettings.Internet then FTunnel.Stop;
  try
    FLobby.Join(Address, FSettings.PlayerName, FGames[LanGame].Protocol, Patience);
  except
    on E: Exception do
    begin
      FFindText := E.Message;
      Refresh_;
    end;
  end;
end;

procedure TMainForm.LobbyPick(Sender: TObject);
begin
  if (Sender = nil) or (FLobbies.Selected < 0) or (FLobbies.Selected > High(FLobby.Found)) then Exit;
  if FLobby.Found[FLobbies.Selected].Full then
  begin
    FFindText := T('This lobby has two players already.', 'Diese Lobby hat schon zwei Spieler.');
    Refresh_;
  end
  else JoinHost(FLobby.Found[FLobbies.Selected].Address);
end;

procedure TMainForm.AddressClick(Sender: TObject);
begin
  if FLobby.State = lsJoining then
  begin
    FFindText := '';
    FLobby.Leave;
  end
  else if IsAddress(FSettings.HostAddress) and (FSettings.HostAddress <> '0.0.0.0') and
    (FSettings.HostAddress <> '255.255.255.255') then
    JoinHost(FSettings.HostAddress)
  else
  begin
    FFindText := T('Enter an address such as 192.168.1.20.', 'Geben Sie eine Adresse wie 192.168.1.20 ein.');
    if FAddress.CanFocus then FAddress.SetFocus;
    Refresh_;
  end;
end;

procedure TMainForm.NetClick(Sender: TObject);
begin
  if FSettings.Internet = (TFlat(Sender).Tag = 1) then Exit;
  FSettings.Internet := TFlat(Sender).Tag = 1;
  FFindText := '';
  Changed;
  Refresh_;
  PostMessage(Handle, WM_LISTEN, 0, 0);
end;

procedure TMainForm.CodeEnter(Sender: TObject);
begin
  if FJoinCode.Enabled and (FLobby.State = lsBrowsing) and not FDialing and (FWork = nil) then CodeClick(nil);
end;

procedure TMainForm.CodeClick(Sender: TObject);
begin
  if FWork is TSetUpTunnel then
  begin
    FWork.Cancel;
    Exit;
  end;
  if FDialing or (FLobby.State = lsJoining) then
  begin
    FDialing := False;
    FFindText := '';
    FLobby.Leave;
    if (FGame = 0) and (FStarting = nil) then FTunnel.Stop;
    Refresh_;
  end
  else if InviteCode(FCode.Text) = '' then
  begin
    FFindText := T('Paste the whole invite code. It starts with tc.',
      'F'#252'gen Sie den ganzen Einladungscode ein. Er beginnt mit tc.');
    if FCode.CanFocus then FCode.SetFocus;
    Refresh_;
  end
  else Connect(nil);
end;

procedure TMainForm.Connect(Sender: TObject);
begin
  if (FGame <> 0) or (FStarting <> nil) or not LobbyReady then Exit;
  if InviteCode(FCode.Text) = '' then
  begin
    FFindText := T('Paste the whole invite code. It starts with tc.',
      'F'#252'gen Sie den ganzen Einladungscode ein. Er beginnt mit tc.');
    if FCode.CanFocus then FCode.SetFocus;
    Refresh_;
    Exit;
  end;
  if not SetUpTunnel(Connect) then Exit;
  FDialing := True;
  try
    FTunnel.Connect(FCode.Text);
  except
    on E: Exception do
    begin
      FDialing := False;
      FFindText := E.Message;
    end;
  end;
  Refresh_;
end;

{ True if tailcat is there. Else downloads it and then calls Next. }
function TMainForm.SetUpTunnel(Next: TNotifyEvent): Boolean;
begin
  Result := FHasTailcat;
  if Result or (FWork <> nil) then Exit;
  FThen := Next;
  FWork := TSetUpTunnel.Create(FJobs, TunnelSetUp);
  TSetUpTunnel(FWork).Tunnel := FTunnel;
  Run(FWork);
  Refresh_;
end;

procedure TMainForm.TunnelSetUp(Sender: TObject);
begin
  FNote := '';
  if TJob(Sender).Cancelled then FFindText := T('Download cancelled.', 'Download abgebrochen.')
  else FFindText := TJob(Sender).Error;
  FHasTailcat := FFindText = '';
  if FHasTailcat then FThen(nil);
  Refresh_;
end;

procedure TMainForm.TunnelChange(Sender: TObject);
begin
  if FTunnel.State = tsFailed then FHasTailcat := FTunnel.Installed;
  if FDialing and (FTunnel.State in [tsOpen, tsFailed]) then
  begin
    FDialing := False;
    if FTunnel.State = tsOpen then JoinHost(Loopback, InternetPatience) else FFindText := FTunnel.Error;
  end
  else if (FTunnel.State = tsFailed) and (FLobby.State = lsJoining) then
  begin
    FLobby.Leave;
    FFindText := FTunnel.Error;
  end
  else if (FTunnel.State = tsFailed) and (FLobby.State in [lsHosting, lsJoined]) then FChat.Add(FTunnel.Error);
  Refresh_;
end;

procedure TMainForm.LeaveClick(Sender: TObject);
begin
  if FStarting <> nil then Exit;
  FFindText := '';
  FLobby.Leave;
  if FGame = 0 then FTunnel.Stop;
end;

procedure TMainForm.UnreadyClick(Sender: TObject);
begin
  FLobby.SetReady(False);
end;

procedure TMainForm.LobbyChat(const Text: string);
begin
  FChat.Add(FLobby.PeerName + ': ' + Text);
end;

procedure TMainForm.SayClick(Sender: TObject);
var
  Text: string;
begin
  Text := CleanText(FSay.Text, MaxChat);
  if not FLobby.HasPeer or (Text = '') then Exit;
  FLobby.Say(Text);
  if FLobby.HasPeer then FChat.Add(FSettings.PlayerName + ': ' + Text);
  FSay.Text := '';
  if FLobby.HasPeer and FSay.CanFocus then FSay.SetFocus;
end;

procedure TMainForm.LobbyLeft(const Text: string);
var
  End_, Peer: string;
begin
  if (Text <> '') and (Text[Length(Text)] = '.') then End_ := '' else End_ := '.';
  if FLobby.State = lsHosting then
  begin
    Peer := FLobby.LastPeerName;
    if Peer = '' then Peer := T('The other player', 'Der andere Spieler');
    if (Text = 'left') or (Text = 'hat die Lobby verlassen') then FChat.Add(Peer + ' ' + Text + End_)
    else FChat.Add(Peer + ': ' + Text + End_);
  end
  else
  begin
    if FLobby.LastWasJoining then
      FFindText := T('Could not join: ', 'Beitritt fehlgeschlagen: ') + Text + End_
    else
      FFindText := T('Lobby closed: ', 'Lobby geschlossen: ') + Text + End_;
    if FTunnel.State <> tsOff then
      FFindText := FFindText + T(' An invite code works only while its lobby is open.',
        ' Ein Einladungscode gilt nur, solange die Lobby offen ist.');
    Refresh_;
  end;
end;

procedure TMainForm.LobbyLaunch(Sender: TObject);
var
  Index: Integer;
begin
  if FClosing then Exit;
  if (FGame <> 0) or (FStarting <> nil) then
  begin
    FChat.Add(T('The host opened the map, but a game is already running here.',
      'Der Gastgeber hat die Karte ge'#246'ffnet, aber hier l'#228'uft bereits ein Spiel.'));
    Exit;
  end;
  Index := BestGame(FGames, FLanFolder, gbPlus);
  if Index >= 0 then Launch(Index, gbPlus, gmJoin, FLobby.Address);
end;

procedure TMainForm.RefreshSettings;
var
  Page: Boolean;
  I: Integer;
begin
  Page := FPage = pgSettings;
  if not Page and not FSettingsShown then Exit;
  FSettingsShown := Page;
  Show_(FSize, Page);
  Show_(FSizeText, Page and FOtherSize);
  for I := 1 to 2 do
  begin
    Show_(FScales[I], Page);
    Show_(FMapScales[I], Page);
    FScales[I].Caption := IntToStr(I) + 'x';
    FMapScales[I].Caption := IntToStr(I) + 'x';
    FScales[I].Checked := FSettings.Scale = I;
    FMapScales[I].Checked := FSettings.MapScale = I;
  end;
  Show_(FFrames, Page);
  for I := 0 to High(FChecks) do Show_(FChecks[I], Page);
  if not Page then Exit;
  if FOtherSize then FSize.Place(Inner, 152, 250, FieldHigh) else FSize.Place(Inner, 152, 412, FieldHigh);
  if FOtherSize then FSize.Caption := T('Other size', 'Andere Gr'#246#223'e')
  else if FSettings.Width = 0 then FSize.Caption := T('Full desktop', 'Ganzer Desktop')
  else FSize.Caption := Format('%d x %d', [FSettings.Width, FSettings.Height]);
  if FSettings.FrameLimit = 0 then FFrames.Caption := T('None', 'Keine')
  else FFrames.Caption := IntToStr(FSettings.FrameLimit);
  FChecks[0].Caption := T('Wait for the screen (vsync)', 'Auf den Bildschirm warten (VSync)');
  FChecks[1].Caption := T('Smooth terrain edges', 'Glatte Gel'#228'ndekanten');
  FChecks[2].Caption := T('Skip the intro', 'Vorspann '#252'berspringen');
  FChecks[3].Caption := T('Track achievements (E in game)', 'Erfolge sammeln (Taste E im Spiel)');
  FChecks[0].Checked := FSettings.VSync;
  FChecks[1].Checked := FSettings.Fixes;
  FChecks[2].Checked := FSettings.SkipIntro;
  FChecks[3].Checked := FSettings.Achievements;
end;

procedure TMainForm.ComposeSettings;
var
  Index, W_, H_: Integer;
begin
  PrintLine(Stage, tsSection, ikInk, Inner, 126, T('Window size', 'Fenstergr'#246#223'e'));
  if FOtherSize then
  begin
    if ParseSize(FSizeText.Text, W_, H_) then
      PrintLine(Stage, tsSection, ikInk, Inner + 260, 126, T('Width x height', 'Breite x H'#246'he'))
    else PrintLine(Stage, tsSmall, ikCoralDeep, Inner + 260, 128, T('e.g. 1600x900', 'z.B. 1600x900'), 152);
  end;
  PrintLine(Stage, tsSection, ikInk, Inner, 206, T('Menus and buttons', 'Men'#252's und Kn'#246'pfe'));
  PrintLine(Stage, tsSection, ikInk, Inner + 214, 206, T('Map', 'Karte'));
  PrintLine(Stage, tsSection, ikInk, Inner, 286, T('Frame limit', 'Bildratengrenze'));
  Index := Current;
  if (Index >= 0) and Builds[BuildOf(FGames[Index], FSettings.Build)].Retail then
    PrintBox(Stage, tsSmall, ikCoralDeep, Inner + 214, 312, 198, T('Only Plus uses these settings.',
      'Nur Plus nutzt diese Einstellungen.'), 2)
  else if FSettings.Scale = 2 then
    PrintBox(Stage, tsSmall, ikDeep, Inner + 214, 312, 198, T('2x menus need a window of 1280 x 960 or more.',
      'Men'#252's in 2x brauchen ein Fenster ab 1280 x 960.'), 2)
  else PrintBox(Stage, tsSmall, ikDeep, Inner + 214, 312, 198, T('In the game, Ctrl+F8 shows the frame rate.',
    'Im Spiel zeigt Strg+F8 die Bildrate.'), 2);
end;

procedure TMainForm.SizeClick(Sender: TObject);
var
  Items: array[0..High(Sizes) + 1] of string;
  I, Selected: Integer;
begin
  Selected := High(Items);
  for I := 0 to High(Sizes) do
  begin
    Items[I] := StringReplace(Sizes[I], 'x', ' x ', []);
    if Sizes[I] = Format('%dx%d', [FSettings.Width, FSettings.Height]) then Selected := I;
  end;
  Items[0] := T('Full desktop', 'Ganzer Desktop');
  if FSettings.Width = 0 then Selected := 0;
  if FOtherSize then Selected := High(Items);
  Items[High(Items)] := T('Other size', 'Andere Gr'#246#223'e');
  Offer(FSize, Items, Selected, SizeChosen);
end;

procedure TMainForm.SizeChosen(Index: Integer);
begin
  FNote := '';
  FOtherSize := Index > High(Sizes);
  if FOtherSize then
  begin
    if FSettings.Width = 0 then ParseSize('1600x900', FSettings.Width, FSettings.Height);
    FSizeText.Text := Format('%dx%d', [FSettings.Width, FSettings.Height]);
  end
  else if not ParseSize(Sizes[Index], FSettings.Width, FSettings.Height) then
  begin
    FSettings.Width := 0;
    FSettings.Height := 0;
  end;
  Changed;
  Refresh_;
  if FOtherSize then FSizeText.SetFocus;
end;

procedure TMainForm.SizeChange(Sender: TObject);
var
  Width, Height: Integer;
begin
  { Half a size is no size yet: the last whole one stays. }
  if ParseSize(FSizeText.Text, Width, Height) then
  begin
    FSettings.Width := Width;
    FSettings.Height := Height;
    Changed;
  end;
  Refresh_;
end;

procedure TMainForm.ScaleClick(Sender: TObject);
var
  Value: Integer;
begin
  if TFlat(Sender).Tag > 2 then
  begin
    Value := TFlat(Sender).Tag - 2;
    if FSettings.MapScale = Value then Exit;
    FSettings.MapScale := Value;
    FMapScales[1].Checked := Value = 1;
    FMapScales[2].Checked := Value = 2;
    Changed;
    Exit;
  end
  else
  begin
    Value := TFlat(Sender).Tag;
    if FSettings.Scale = Value then Exit;
    FSettings.Scale := Value;
  end;
  Changed;
  Refresh_;
end;

procedure TMainForm.FramesClick(Sender: TObject);
var
  Items: array[0..High(FrameChoices)] of string;
  I, Selected: Integer;
begin
  Selected := -1;
  for I := 0 to High(FrameChoices) do
  begin
    Items[I] := IntToStr(FrameChoices[I]);
    if FrameChoices[I] = FSettings.FrameLimit then Selected := I;
  end;
  Items[0] := T('None', 'Keine');
  Items[1] := T('10 (original motion)', '10 (Bewegung wie im Original)');
  Offer(FFrames, Items, Selected, FramesChosen);
end;

procedure TMainForm.FramesChosen(Index: Integer);
begin
  FSettings.FrameLimit := FrameChoices[Index];
  Changed;
  Refresh_;
end;

procedure TMainForm.CheckClick(Sender: TObject);
begin
  case TFlat(Sender).Tag of
    0:
      begin
        FSettings.VSync := not FSettings.VSync;
        FChecks[0].Checked := FSettings.VSync;
      end;
    1:
      begin
        FSettings.Fixes := not FSettings.Fixes;
        FChecks[1].Checked := FSettings.Fixes;
      end;
    2:
      begin
        FSettings.SkipIntro := not FSettings.SkipIntro;
        FChecks[2].Checked := FSettings.SkipIntro;
      end;
    3:
      begin
        FSettings.Achievements := not FSettings.Achievements;
        FChecks[3].Checked := FSettings.Achievements;
      end;
  end;
  Changed;
end;

{ Brings the plan in line with the sources and the choices, when one of them has changed. }
procedure TMainForm.RefreshInstall;
var
  Page, HasFree, Original, Possible, Working: Boolean;
  Kind: TSourceKind;
  Asset: TAssetType;
  I: Integer;
  Key: string;

  procedure RefreshEdition;
  begin
    { In a mix it stays, so that the first original type does not move the rows. }
    Show_(FEditionDrop, (Editions <> []) and (FMix or (FOriginal <> [])));
    FEditionDrop.Caption := EditionTitle(FInstaller.Edition);
    FEditionDrop.Enabled := not Working;
  end;

begin
  Page := FPage = pgInstall;
  if not Page and not FInstallShown then Exit;
  FInstallShown := Page;
  Working := FWork <> nil;
  if Page and not (FWork is TInstall) then FInstaller.Edition := InstallEdition;
  FProblem := FPlanProblem;
  for Kind := Low(TSourceKind) to High(TSourceKind) do Show_(FSourceButtons[Kind], Page);
  for I := 0 to High(FAdders) do Show_(FAdders[I], Page);
  if not Page then Show_(FEditionDrop, False);
  Show_(FTargetText, Page);
  Show_(FBrowse, Page and (not Working or (FWork is TSetUpTunnel)));
  if Page then FCancel.Place(Inner + 288, 410, 132, FieldHigh) else FCancel.Place(Inner, 408, 132, FieldHigh);
  if Page then
  begin
    for Kind := Low(TSourceKind) to High(TSourceKind) do
      if FInstaller.SourcePath(Kind) <> '' then FSourceButtons[Kind].Caption := T('Remove', 'Entfernen')
      else if Kind = skFree then FSourceButtons[Kind].Caption := T('Download, ', 'Laden, ') + FreeSize
      else if Kind = skExpanded then FSourceButtons[Kind].Caption := T('ISO image...', 'ISO-Abbild...')
      else FSourceButtons[Kind].Caption := T('Find on archive.org', 'Auf archive.org');
    FAdders[0].Caption := T('ISO image...', 'ISO-Abbild...');
    FAdders[1].Caption := T('CD or folder...', 'CD oder Ordner...');
    FBrowse.Caption := T('Browse...', 'Durchsuchen...');
  end;
  if not Page or Working then
  begin
    { The installer belongs to the job. }
    for I := 0 to High(FAdders) do FAdders[I].Enabled := False;
    for Kind := Low(TSourceKind) to High(TSourceKind) do FSourceButtons[Kind].Enabled := False;
    FBrowse.Enabled := False;
    if Page then
    begin
      HasFree := FInstaller.SourcePath(skFree) <> '';
      RefreshEdition;
      RefreshChoices(True, FMix, Inner + 448, 152, 254 / 3, MixTop, MixRow, FOriginal);
      FUses[0].Checked := HasOriginal and not FMix and (FOriginal = AllAssets);
      FUses[1].Checked := HasFree and not FMix and (FOriginal = []);
      FUses[2].Checked := HasOriginal and HasFree and FMix;
      for I := 0 to High(FUses) do FUses[I].Enabled := False;
      for Asset := Low(TAssetType) to High(TAssetType) do
        for Original := False to True do
        begin
          FAssets[Asset, Original].Checked := ((Original and HasOriginal) or (not Original and HasFree)) and
            ((Asset in FOriginal) = Original);
          FAssets[Asset, Original].Enabled := False;
        end;
      if FWork is TInstall then FTargetText.Text := TInstall(FWork).Into
      else if (FTarget = '') and (FTargetText.Text = '') then
      begin
        FDefaultTarget := NewFolder(FOriginal);
        FTargetText.Text := FDefaultTarget;
        FTargetText.Cue := FDefaultTarget;
      end;
    end;
    FTargetText.Enabled := False;
    Exit;
  end;
  FBrowse.Enabled := True;
  HasFree := FInstaller.SourcePath(skFree) <> '';
  if not HasOriginal then FOriginal := []
  else if not HasFree then FOriginal := AllAssets;
  if not (HasOriginal and HasFree) then FMix := False;
  for Kind := Low(TSourceKind) to High(TSourceKind) do
    { The search could find a source again that is removed before its end. }
    FSourceButtons[Kind].Enabled := (FSearch = nil) or (FInstaller.SourcePath(Kind) = '');
  for I := 0 to High(FAdders) do FAdders[I].Enabled := True;
  RefreshEdition;
  RefreshChoices(True, FMix, Inner + 448, 152, 254 / 3, MixTop, MixRow, FOriginal);
  FUses[0].Enabled := HasOriginal;
  FUses[1].Enabled := HasFree;
  FUses[2].Enabled := HasOriginal and HasFree;
  FUses[0].Checked := HasOriginal and not FMix and (FOriginal = AllAssets);
  FUses[1].Checked := HasFree and not FMix and (FOriginal = []);
  FUses[2].Checked := FMix;
  for Asset := Low(TAssetType) to High(TAssetType) do
    for Original := False to True do
    begin
      if Original then Possible := HasOriginal else Possible := HasFree;
      FAssets[Asset, Original].Enabled := Possible;
      FAssets[Asset, Original].Checked := Possible and ((Asset in FOriginal) = Original);
    end;
  FTargetText.Enabled := True;
  Key := IntToStr(Ord(FInstaller.Edition));
  for Kind := Low(TSourceKind) to High(TSourceKind) do Key := Key + '|' + FInstaller.SourcePath(Kind);
  for Asset := Low(TAssetType) to High(TAssetType) do Key := Key + Char(Ord('0') + Ord(Asset in FOriginal));
  if Key <> FProblemKey then
  begin
    FProblemKey := Key;
    if not HasOriginal and not HasFree then
    begin
      FDefaultTarget := FHome + 'play\holiday';
      FPlanProblem := T('Add a CD, an ISO image or the free assets first.',
        'F'#252'gen Sie zuerst eine CD, ein ISO-Abbild oder die freien Daten hinzu.');
    end
    else
    begin
      FDefaultTarget := NewFolder(FOriginal);
      FPlanProblem := FInstaller.Problem('', FOriginal);
    end;
  end;
  FProblem := FPlanProblem;
  FTargetText.Cue := FDefaultTarget;
  if not FTargetText.Focused then
    if FTarget <> '' then FTargetText.Text := FTarget else FTargetText.Text := FDefaultTarget;
  if (FTarget <> '') and (FProblem = '') and (FTarget = FSeen) and FSeenExists then
    FProblem :=
      T('The target folder exists. Choose a new one.', 'Der Zielordner ist vorhanden. W'#228'hlen Sie einen neuen.');
end;

{ The choice of an edition takes some of the room of the choice by type. }
function TMainForm.MixTop: Double;
begin
  if FEditionDrop.Visible then Result := 244 else Result := 206;
end;

function TMainForm.MixRow: Double;
begin
  if FEditionDrop.Visible then Result := 30 else Result := 36;
end;

procedure TMainForm.ComposeInstall;
const
  Column = Inner + 448;
var
  Kind: TSourceKind;
  Asset: TAssetType;
  Titles: array[TSourceKind] of string;
  Line: string;
  I: Integer;
  Y: Double;
  Working, Plain: Boolean;
begin
  Working := FWork <> nil;
  Titles[skGerman] := T('Original, German', 'Original, deutsch');
  Titles[skExpanded] := T('Original, German expanded', 'Original, deutsch erweitert');
  Titles[skEnglish] := T('Original, English', 'Original, englisch');
  Titles[skFree] := T('Free assets', 'Freie Daten');
  PrintBlock(Stage, ikInk, Column - 14, 126, 1, 326, 0);
  PrintLine(Stage, tsSection, ikInk, Inner, 126, T('Take the game from', 'Quellen f'#252'r das Spiel'));
  for Kind := Low(TSourceKind) to High(TSourceKind) do
  begin
    Y := 154 + Ord(Kind) * SourceStep;
    PrintLine(Stage, tsStrong, ikInk, Inner, Y + 1, Titles[Kind], 250);
    if FInstaller.SourcePath(Kind) <> '' then
      PrintLine(Stage, tsSmall, ikDeep, Inner, Y + 23, ShortPath(FInstaller.SourcePath(Kind)), 250, True)
    else if FSearch <> nil then PrintLine(Stage, tsSmall, ikDeep, Inner, Y + 23, T('Searching...', 'Wird gesucht...'))
    else PrintLine(Stage, tsSmall, ikSoft, Inner, Y + 23, T('Not added', 'Nicht hinzugef'#252'gt'));
  end;
  PrintLine(Stage, tsSection, ikInk, Inner, 384, T('Install to', 'Ziel'));
  PrintLine(Stage, tsSection, ikInk, Column, 126, T('Use', 'Verwenden'));
  if FMix then
    for Asset := Low(TAssetType) to High(TAssetType) do
      PrintLine(Stage, tsSmall, ikInk, Column, MixTop + 5 + Ord(Asset) * MixRow, AssetTitle(Asset), 120);
  Line := FNote;
  Plain := not FNoteIsError;
  if Working and (Line = '') and (FWork is TSetUpTunnel) then
  begin
    Line := T('Waiting for the multiplayer download to finish...',
      'Warte, bis der Mehrspieler-Download beendet ist.');
    Plain := True;
  end
  else if not Working and (Line = '') and (FProblem <> '') then
  begin
    Line := FProblem;
    { Nobody has done anything wrong yet. }
    Plain := not HasOriginal and (FInstaller.SourcePath(skFree) = '');
  end;
  Y := 210;
  if FEditionDrop.Visible then Y := 250;
  if FMix then Y := 426;
  if Line <> '' then
  begin
    if FMix then
    begin
      if Plain then PrintBox(Stage, tsSmall, ikInk, Column, Y, 256, Line, 3)
      else PrintBox(Stage, tsSmall, ikCoralDeep, Column, Y, 256, Line, 3);
    end
    else if Plain then PrintBox(Stage, tsSmall, ikInk, Column, Y, 256, Line, 7)
    else PrintBox(Stage, tsSmall, ikCoralDeep, Column, Y, 256, Line, 7);
    Exit;
  end;
  if Working then Exit;
  Line := T('Languages: ', 'Sprachen: ') + FInstaller.Languages(FOriginal) + '.';
  if FMix then PrintLine(Stage, tsSmall, ikDeep, Column, Y, Line, 256)
  else
  begin
    if FOriginal = [] then
      Line := T('New graphics, films, sound, speech and texts. ',
        'Neue Grafik, Filme, T'#246'ne, Sprache und Texte. ') + Line
    else Line := T('The game as it was on the CD, with the Plus version. ',
      'Das Spiel wie auf der CD, dazu die Version Plus. ') + Line;
    Y := Y + 10 + PrintBox(Stage, tsSmall, ikDeep, Column, Y, 256, Line, 5);
    I := SameInstall;
    if I >= 0 then
    begin
      PrintLine(Stage, tsSmall, ikInk, Column, Y, T('You already have this game:', 'Dieses Spiel haben Sie schon:'),
        256);
      PrintLine(Stage, tsSmall, ikInk, Column, Y + 18, ShortPath(FGames[I].Folder), 256, True);
    end;
  end;
end;

function Downloads: string;
begin
  Result := GetEnvironmentVariable('USERPROFILE') + '\Downloads\';
end;

{ Fills the source lines without being asked: from the last session, images beside the launcher and its games and in
  Downloads, the installed games and CD drives. }
procedure TMainForm.SearchSources;
var
  I: Integer;
begin
  if (FSearch <> nil) or FInstaller.Complete or (FWork <> nil) then Exit;
  FPreferOriginal := not HasOriginal and (FInstaller.SourcePath(skFree) = '');
  FSearched := True;
  FSearchStart := GetTickCount;
  FImpatient := False;
  FSearch := TFindSources.Create(FJobs, SearchDone);
  for I := Low(FSettings.Sources) to High(FSettings.Sources) do
    if FSettings.Sources[I] <> '' then FSearch.First.Add(FSettings.Sources[I]);
  FSearch.Folders.Add(FHome + 'play\');
  FSearch.Folders.Add(FHome);
  if FBase <> FHome then
  begin
    FSearch.Folders.Add(FBase + 'play\');
    FSearch.Folders.Add(FBase);
  end;
  FSearch.Folders.Add(Downloads);
  for I := 0 to High(FGames) do FSearch.Last.Add(FGames[I].Folder);
  { At the start it runs beside the first clicks. }
  FSearch.Priority := tpLower;
  Run(FSearch);
  KeepTicking;
end;

procedure TMainForm.SourceFound(Source: TAssetSource);
var
  Had: Boolean;
begin
  { The installer has its sources, or the player explicitly removed this path. }
  if (FWork is TInstall) or (FRemovedPaths.IndexOf(AnsiLowerCase(StripSlash(Source.Path))) >= 0) then
  begin
    Source.Free;
    Exit;
  end;
  Had := HasOriginal;
  if not FInstaller.Accept(Source) then Exit;
  FProblemKey := '';
  if FPreferOriginal and not Had and HasOriginal then FOriginal := AllAssets;
  if not FChoseKind and HasOriginal then FWantOriginal := True;
  if FInstaller.Complete and (FSearch <> nil) then FSearch.Cancel;
  SearchDone(nil);
end;

procedure TMainForm.SearchDone(Sender: TObject);
begin
  if FNew then Decide;
  { The other pages do not show the sources. }
  if FNew or FirstStart or (FPage = pgInstall) then Refresh_ else KeepTicking;
end;

function TMainForm.HasOriginal: Boolean;
begin
  Result := (FInstaller.SourcePath(skGerman) <> '') or (FInstaller.SourcePath(skExpanded) <> '') or
    (FInstaller.SourcePath(skEnglish) <> '');
end;

{ Go installs what is found and starts the game. }
procedure TMainForm.OpenSources(Paths: TStrings; Go: Boolean);
begin
  if FWork <> nil then Exit;
  FThenPlay := Go;
  if not FQuietOpen then FNote := '';
  if Go then FWork := TOpenSources.Create(FJobs, GoOn) else FWork := TOpenSources.Create(FJobs, SourcesOpened);
  TOpenSources(FWork).Paths.Assign(Paths);
  Run(FWork);
  Refresh_;
end;

procedure TMainForm.OpenSource(const Path: string; Go: Boolean);
var
  Paths: TStringList;
begin
  Paths := TStringList.Create;
  try
    Paths.Add(Path);
    OpenSources(Paths, Go);
  finally
    Paths.Free;
  end;
end;

procedure TMainForm.SourcesOpened(Sender: TObject);
var
  Had, Quiet: Boolean;
  Source: TAssetSource;
  Idx: Integer;
begin
  Quiet := FQuietOpen;
  FQuietOpen := False;
  Had := HasOriginal;
  with TOpenSources(Sender) do
  begin
    if Cancelled then
    begin
      if Sender is TDownload then SayAsync(T('Download cancelled.', 'Download abgebrochen.'), FThenPlay, False)
      else SayAsync(T('Cancelled.', 'Abgebrochen.'), FThenPlay, False);
      Refresh_;
      Exit;
    end;
    while Found.Count > 0 do
    begin
      Source := TAssetSource(Found[0]);
      Found.Delete(0);
      Idx := FRemovedPaths.IndexOf(AnsiLowerCase(StripSlash(Source.Path)));
      if Idx >= 0 then FRemovedPaths.Delete(Idx);
      FWantOriginal := Source.Kind <> skFree;
      FChoseKind := True;
      { Who adds the first CD wants to use it. }
      if FWantOriginal and not Had then FOriginal := AllAssets;
      FInstaller.Accept(Source, True);
      FProblemKey := '';
    end;
    if not Quiet then
      if Error <> '' then SayAsync(Error, FThenPlay) else FNote := '';
  end;
  Changed;
  if FNew then Decide;
  if not FSearched and (FirstStart or FNew or (FPage = pgInstall)) then SearchSources;
  if not Quiet and not FirstStart and (TOpenSources(Sender).Error = '') and
    not (FPage in [pgInstall, pgLan]) and (FNote = '') and not FThenPlay then ShowPage(pgInstall)
  else Refresh_;
end;

{ The first source answers the question of the first start, or brings what the chosen files needed. }
procedure TMainForm.GoOn(Sender: TObject);
var
  Chosen: Boolean;
  Before: TChoice;
begin
  Chosen := FNew;
  Before := FChoice;
  SourcesOpened(Sender);
  if TJob(Sender).Cancelled or (TJob(Sender).Error <> '') then Exit;
  if Chosen then
  begin
    if not FNew then Exit;
    { It may still need another one. }
    if (FChoice = chNew) and FInstaller.Speaks(FWish, FSettings.German) then Install(FWish, FNewFolder, True)
    else if FChoice = Before then
    begin
      SayAsync(T('These are not the missing files.', 'Das sind nicht die fehlenden Dateien.'), True);
      Refresh_;
    end;
    Exit;
  end;
  if FWantOriginal then FOriginal := AllAssets else FOriginal := [];
  FInstaller.Edition := edAll;
  Install(FOriginal, NewFolder(FOriginal), True);
end;

procedure TMainForm.SourceButtonClick(Sender: TObject);
var
  Kind: TSourceKind;
  RemovedPath: string;
begin
  Kind := TSourceKind(TFlat(Sender).Tag);
  if FInstaller.SourcePath(Kind) <> '' then
  begin
    RemovedPath := AnsiLowerCase(StripSlash(FInstaller.SourcePath(Kind)));
    if (RemovedPath <> '') and (FRemovedPaths.IndexOf(RemovedPath) < 0) then FRemovedPaths.Add(RemovedPath);
    FInstaller.Remove(Kind);
    FSettings.Sources[Ord(Kind)] := '';
    FNote := '';
    Changed;
    Refresh_;
  end
  else if Kind = skFree then Download(False)
  { archive.org does not have this CD. }
  else if Kind = skExpanded then ImageClick(nil)
  else ArchiveChosen(Ord(Kind = skEnglish));
end;

procedure TMainForm.EditionClick(Sender: TObject);
var
  Items: array of string;
  Edition: TEdition;
  Offered: TEditions;
  Selected: Integer;
begin
  Offered := Editions;
  Selected := -1;
  for Edition := Low(TEdition) to High(TEdition) do
    if Edition in Offered then
    begin
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)] := EditionTitle(Edition);
      if Edition = InstallEdition then Selected := High(Items);
    end;
  if Items <> nil then Offer(FEditionDrop, Items, Selected, EditionChosen);
end;

procedure TMainForm.EditionChosen(Index: Integer);
var
  Edition: TEdition;
begin
  for Edition := Low(TEdition) to High(TEdition) do
    if Edition in Editions then
    begin
      if Index = 0 then FEdition := Edition;
      Dec(Index);
    end;
  FNote := '';
  Refresh_;
end;

procedure TMainForm.ArchiveClick(Sender: TObject);
begin
  if FNew and (FChoice = chNoFree) then
  begin
    Download(True);
    Exit;
  end;
  Offer(TFlat(Sender), [T('German CD', 'Deutsche CD') + #9'210 MB', T('English CD', 'Englische CD') + #9'347 MB'], -1,
    ArchiveChosen);
end;

procedure TMainForm.ArchiveChosen(Index: Integer);
const
  Pages: array[0..1] of string = ('Holiday_Island_1996_Bomico_DE', 'holiday_island_iso_eng');
var
  Browse: TBrowse;
begin
  Browse := TBrowse.Create(FJobs, BrowserOpened);
  Browse.Url := 'https://archive.org/details/' + Pages[Index];
  Run(Browse);
  Say_(T('Download the ISO image in your browser. The launcher finds it in Downloads.',
    'Laden Sie das ISO-Abbild im Browser. Der Launcher findet es in Downloads.'), False);
  Refresh_;
end;

procedure TMainForm.BrowserOpened(Sender: TObject);
begin
  if TJob(Sender).Error = '' then Exit;
  SayAsync(TJob(Sender).Error, FPage <> pgInstall, False);
  Refresh_;
end;

procedure TMainForm.Download(Play: Boolean);
begin
  if FWork <> nil then Exit;
  FNote := '';
  FThenPlay := Play;
  if Play then FWork := TDownload.Create(FJobs, GoOn) else FWork := TDownload.Create(FJobs, SourcesOpened);
  with TDownload(FWork) do
  begin
    Target := FHome + 'play\' + FreeImage;
    Url := GetEnvironmentVariable('HOLIDAY_FREE_URL');
    if Url = '' then Url := FreeUrl;
  end;
  Run(FWork);
  Refresh_;
end;

procedure TMainForm.DropFiles(var Msg: TWMDropFiles);
var
  I: Integer;
  Path: array[0..MAX_PATH] of Char;
  Paths: TStringList;
  Play: Boolean;
begin
  Paths := TStringList.Create;
  try
    for I := 0 to Integer(DragQueryFile(Msg.Drop, DragQueryFileCount, nil, 0)) - 1 do
    begin
      DragQueryFile(Msg.Drop, I, Path, SizeOf(Path));
      Paths.Add(Path);
    end;
    if (FWork <> nil) or (FPicking <> nil) then
    begin
      if FPage in [pgPlay, pgInstall] then
      begin
        Say_(T('Wait for the running job to finish first.', 'Warten Sie zuerst, bis der laufende Vorgang beendet ist.'),
          False);
        Refresh_;
      end
      else MessageBeep(MB_OK);
    end
    else if FirstStart and not FNew and (FPage = pgPlay) and (Paths.Count = 1) and
      (GetFileAttributes(PChar(Paths[0])) <> DWORD(-1)) and
      (GetFileAttributes(PChar(Paths[0])) and FILE_ATTRIBUTE_DIRECTORY <> 0) then
    begin
      { On first start / lost-folder screen, adopt an existing game folder instead of copying it. }
      FPicking := TPickGame.Create(FJobs, GamePicked);
      FPicking.Folder := Paths[0];
      Run(FPicking);
    end
    else if Paths.Count > 0 then
    begin
      Play := (FirstStart or FNew) and (FPage = pgPlay);
      if not Play then ShowPage(pgInstall);
      OpenSources(Paths, Play);
    end;
  finally
    Paths.Free;
    DragFinish(Msg.Drop);
  end;
end;

{ A CD or a drive has come: it may have the game, or something to install from. }
procedure TMainForm.DeviceChange(var Msg: TMessage);
const
  DBT_DEVICEARRIVAL = $8000;
var
  WasSearching: Boolean;
begin
  Msg.Result := 1;
  if (Msg.WParam <> DBT_DEVICEARRIVAL) or not FSurveyed then Exit;
  FRemovedPaths.Clear;
  if FFinding = nil then FindGames;
  if FirstStart or FNew or (FPage = pgInstall) then
  begin
    WasSearching := FSearch <> nil;
    SearchSources;
    if not WasSearching and (FSearch <> nil) then Refresh_;
  end;
end;

{ Back from the browser there may be an image in Downloads. }
procedure TMainForm.Activated(Sender: TObject);
var
  WasSearching: Boolean;
begin
  if (FPage = pgInstall) and (FTarget <> '') then Glance;
  if FSurveyed and (FirstStart or FNew or (FPage = pgInstall)) and FSearched and
    (GetTickCount - FSearchStart > SearchAgain) then
  begin
    WasSearching := FSearch <> nil;
    SearchSources;
    if (FLost <> '') and (FFinding = nil) then FindGames;
    if not WasSearching and (FSearch <> nil) then Refresh_;
  end;
end;

procedure TMainForm.DpiChanged(var Msg: TMessage);
begin
  if Opened <> nil then LeaveMenu;
  SetZoom(HiWord(Msg.WParam), PRect(Msg.LParam));
  TakePicture;
  with PRect(Msg.LParam)^ do SetWindowPos(Handle, 0, Left, Top, 0, 0, SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE);
  Refresh_;
end;

procedure TMainForm.ImageClick(Sender: TObject);
var
  Dialog: TOpenDialog;
  Saved: Integer;
begin
  if FWork <> nil then Exit;
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Filter := T('CD images', 'CD-Abbilder') + ' (*.iso, *.bin, *.cue, *.img, *.ccd, *.mdf, *.mds)|' +
      '*.iso;*.bin;*.cue;*.img;*.ccd;*.mdf;*.mds';
    Dialog.Options := [ofFileMustExist, ofHideReadOnly, ofNoChangeDir];
    Dialog.InitialDir := Downloads;
    Saved := BeginModal;
    try
      if Dialog.Execute then OpenSource(Dialog.FileName, (FirstStart or FNew) and (FPage <> pgInstall));
    finally
      EndModal(Saved);
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TMainForm.SourceClick(Sender: TObject);
var
  Folder: string;
begin
  if (FWork <> nil) or (FPicking <> nil) then Exit;
  if not PickFolder(T('Installed game folder, CD drive or free assets',
    'Spielordner, CD-Laufwerk oder freie Daten'), Folder) then Exit;
  if FirstStart and not FNew and (FPage <> pgInstall) then
  begin
    { Use an already-installed or writable data folder directly instead of copying it into a new folder. }
    FPicking := TPickGame.Create(FJobs, GamePicked);
    FPicking.Folder := Folder;
    Run(FPicking);
    Exit;
  end;
  OpenSource(Folder, (FirstStart or FNew) and (FPage <> pgInstall));
end;

procedure TMainForm.UseClick(Sender: TObject);
var
  I: Integer;
begin
  if FPage = pgInstall then
  begin
    if (FMix = (TFlat(Sender).Tag = 2)) and
      (((TFlat(Sender).Tag = 0) and (FOriginal = AllAssets)) or
       ((TFlat(Sender).Tag = 1) and (FOriginal = [])) or
       (TFlat(Sender).Tag = 2)) then Exit;
    FMix := TFlat(Sender).Tag = 2;
    case TFlat(Sender).Tag of
      0: FOriginal := AllAssets;
      1: FOriginal := [];
    end;
    FNote := '';
    Refresh_;
    Exit;
  end;
  if (FUnfolded = (TFlat(Sender).Tag = 2)) and
    (((TFlat(Sender).Tag = 0) and (FWish = AllAssets) and not FNew) or
     ((TFlat(Sender).Tag = 1) and (FWish = []) and not FNew) or
     (TFlat(Sender).Tag = 2)) then Exit;
  FUnfolded := TFlat(Sender).Tag = 2;
  case TFlat(Sender).Tag of
    0: Wish(AllAssets);
    1: Wish([]);
  else
    { One that is installed, else the choice begins with the files of now. }
    if (FWish = []) or (FWish = AllAssets) then
      for I := 0 to High(FGames) do
        with FGames[I].Data do
          if (Original <> []) and (Original <> AllAssets) and
            (FindMix(FGames, I, Original, FSettings.Build, FSettings.German, True) >= 0) then
          begin
            Wish(Original);
            Exit;
          end;
    Refresh_;
  end;
end;

procedure TMainForm.AssetClick(Sender: TObject);
var
  Asset: TAssetType;
  Original: TAssetTypes;
begin
  if FPage = pgInstall then Original := FOriginal else Original := FWish;
  Asset := TAssetType(TFlat(Sender).Tag div 2);
  if Odd(TFlat(Sender).Tag) then Include(Original, Asset) else Exclude(Original, Asset);
  if FPage <> pgInstall then
  begin
    Wish(Original);
    Exit;
  end;
  if Original = FOriginal then Exit;
  FOriginal := Original;
  FNote := '';
  Refresh_;
end;

procedure TMainForm.TargetChange(Sender: TObject);
var
  Folder: string;
begin
  Folder := Trim(FTargetText.Text);
  FTarget := '';
  FNote := '';
  if Folder <> '' then
  begin
    if (ExtractFileDrive(Folder) = '') and (Folder[1] <> '\') then Folder := FHome + Folder;
    FTarget := StripSlash(ExpandFileName(Folder));
    Glance;
  end;
  Refresh_;
end;

procedure TMainForm.BrowseClick(Sender: TObject);
var
  Folder: string;
begin
  if not PickFolder(T('The game gets a new folder in this one', 'Das Spiel bekommt hierin einen neuen Ordner'),
    Folder) then Exit;
  FTargetText.Text := WithSlash(Folder) + ExtractFileName(FDefaultTarget);
  TargetChange(nil);
end;

procedure TMainForm.Install(Original: TAssetTypes; const Into: string; Play: Boolean);
var
  Problem: string;
begin
  if FWork <> nil then Exit;
  Problem := FInstaller.Problem('', Original);
  if Problem <> '' then
  begin
    SayAsync(Problem, Play);
    Refresh_;
    Exit;
  end;
  if FSearch <> nil then FSearch.Cancel;
  FNote := '';
  FThenPlay := Play;
  FWork := TInstall.Create(FJobs, InstallDone);
  TInstall(FWork).Installer := FInstaller;
  TInstall(FWork).Original := Original;
  TInstall(FWork).Into := Into;
  TInstall(FWork).MayNumber := Into <> FTarget;
  Run(FWork);
  Refresh_;
end;

procedure TMainForm.InstallDone(Sender: TObject);
var
  NeedSurvey: Boolean;
begin
  FProblemKey := '';
  NeedSurvey := not FSurveyed;
  with TInstall(Sender) do
  begin
    if Cancelled or (Error <> '') then
    begin
      if Cancelled then SayAsync(T('Installation cancelled.', 'Installation abgebrochen.'), FThenPlay, False)
      else SayAsync(Error, FThenPlay);
      Refresh_;
      Exit;
    end;
    if FFinding <> nil then
    begin
      FFinding.Cancel;
      NeedSurvey := True;
    end;
    FNote := '';
    FTarget := '';
    FLost := '';
    SetLength(FGames, Length(FGames) + 1);
    FGames[High(FGames)] := Game;
    FKnown.Insert(0, Game.Folder);
    FTaken.Add(ExtractFileName(Game.Folder));
    FSettings.Folder := Game.Folder;
    if not (FSettings.Build in Game.Builds) then FSettings.Build := gbPlus;
    with Game.Data do FUnfolded := (Original <> []) and (Original <> AllAssets);
    FFindText := '';
    FNew := False;
  end;
  Changed;
  if NeedSurvey then FindGames;
  if not FSearched then SearchSources;
  { A game that takes the whole screen must not interrupt what the player does meanwhile. }
  if FPage = pgLan then
  begin
    Refresh_;
    Exit;
  end;
  ShowPage(pgPlay);
  if not FThenPlay then Exit;
  if GetForegroundWindow = Handle then StubClick(nil) else FlashWindow(Handle, True);
end;

procedure TMainForm.CancelClick(Sender: TObject);
begin
  if FWork <> nil then FWork.Cancel;
end;

end.
