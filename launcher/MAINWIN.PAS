unit MAINWIN;
{ The launcher's window. Changing the language rebuilds the pages. }

interface

uses Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls, ExtCtrls, Menus, ASSETS, FLAT, GAMES, LOBBY,
  TUNNEL;

const
  WM_REBUILD = WM_USER + 1;
  WM_FINDSOURCES = WM_USER + 2;

type
  TPage = (pgPlay, pgLan, pgSettings, pgInstall);
  TChosen = procedure(Index: Integer) of object;
  TMainForm = class(TForm)
  private
    FBase, FIniName: string;
    FHome: string; { for programs, games and downloads: FBase if it can be written }
    FSettings: TSettings;
    FAdded, FFolders: TStringList;
    FLobby: TLobby;
    FTunnel: TTunnel; { for a lobby over the internet }
    FSettingUp: Boolean; { downloading tailcat for it }
    FDialing: Boolean; { joins once the tunnel is open }
    FCopied: Boolean; { the invite code of this lobby }
    FInvite: string; { typed by the guest }
    FLoading: string; { what DownloadProgress names }
    FInstaller: TInstaller;
    FCandidates: TStringList; { sources still to try }
    FSearching: Boolean;
    FStatus: string; { the last text of RefreshInstall }
    FPreferOriginal: Boolean; { no source was chosen before the search }
    FOriginal: TAssetTypes;
    FTarget: string; { chosen for the next installation, else '' }
    FLanFolder: string; { of the lobby }
    FFindText: string; { why there is no lobby, or '' }
    FPage: TPage;
    FTimer: TTimer;
    FTicks: Integer;
    FGame: THandle;
    FMode: TMode;
    FOpened, FInstalling, FStop, FClosing: Boolean;
    FMenu: TPopupMenu;
    FMenuHandler: TChosen;
    FMenuWidth: Integer;
    FTabs: array[TPage] of TFlat;
    FPages: array[TPage] of TPanel;
    { Play }
    FReady, FSummary, FPlayNote: TLabel;
    FPlay, FFolderDrop, FBuildDrop: TFlat;
    FLanguages: array[Boolean] of TFlat;
    { LAN }
    FFind, FRoom: TPanel;
    FSides, FLists: array[Boolean] of TPanel; { on a network, over the internet }
    FName, FAddress, FCode, FSay: TEdit;
    FGames, FChat: TListBox;
    FInternet, FLanGame, FCreateGame, FJoinGame, FJoinAddress, FJoinCode, FReadyButton, FStart, FCopy, FSend: TFlat;
    FHostLine, FGuestLine, FRoomNote, FFindNote: TLabel;
    FChatLines: TStringList;
    { Settings }
    FSize, FScale, FMapScale, FFrames: TFlat;
    FVSync, FFixes, FIntro: TFlat;
    { Install }
    FSourceLines: array[TSourceKind] of TLabel;
    FSourceButtons: array[TSourceKind] of TFlat;
    FAdders: array[0..2] of TFlat;
    FAssets: array[TAssetType, Boolean] of TFlat;
    FAll: array[Boolean] of TFlat;
    FTargetLine, FInstallNote: TLabel;
    FInstallButton, FCancel: TFlat;
    FProgress: TProgress;
    { First start: the Install page asks one question instead. }
    FWelcome: TPanel;
    FWelcomeNote: TLabel;
    FOptions: Boolean;
    function T(const English, German: string): string;
    function AddLabel(Parent: TWinControl; X, Y, W: Integer; const Text: string; Size: Integer = 10;
      Color: TColor = clText; Bold: Boolean = False): TLabel;
    function AddFlat(Parent: TWinControl; Kind: TFlatKind; X, Y, W, H: Integer; const Text: string; Click: TNotifyEvent;
      Tag: Integer = 0): TFlat;
    function AddEdit(Parent: TWinControl; X, Y, W, MaxLength: Integer; const Text: string): TEdit;
    function AddList(Parent: TWinControl; X, Y, W, H: Integer): TListBox;
    function AddPanel(Parent: TWinControl; X, Y, W, H: Integer): TPanel;
    procedure BuildInstall(Page: TPanel);
    procedure BuildWelcome(Page: TPanel);
    procedure BuildLan(Page: TPanel);
    procedure BuildPages;
    procedure BuildPlay(Page: TPanel);
    procedure BuildSettings(Page: TPanel);
    procedure Rebuild(var Msg: TMessage); message WM_REBUILD;
    procedure FindSources(var Msg: TMessage); message WM_FINDSOURCES;
    procedure TrySource(Sender: TObject; var Done: Boolean);
    function HasOriginal: Boolean;
    procedure ShowPage(Page: TPage);
    procedure Refresh_;
    procedure RefreshInstall;
    procedure Redraw;
    procedure RefreshLobby(Sender: TObject);
    procedure Scan;
    procedure UnpackPrograms(const Folder: string);
    procedure UpdateGames;
    function PickFolder(const Title: string; var Folder: string): Boolean;
    procedure Offer(Button: TFlat; const Items: array of string; Selected: Integer; Handler: TChosen);
    procedure MenuClick(Sender: TObject);
    procedure MeasureMenu(Sender: TObject; Canvas: TCanvas; var Width, Height: Integer);
    procedure DrawMenu(Sender: TObject; Canvas: TCanvas; Area: TRect; Selected: Boolean);
    function ShortPath(const Path: string): string;
    procedure ShowPath(Where: TLabel; const Path: string);
    function SoloBuild: TBuild;
    function LanFolder: string;
    function LanFolders: TStringList;
    procedure LanGameClick(Sender: TObject);
    procedure LanGameChosen(Index: Integer);
    function Target: string;
    function GameLanguage(const Folder: string; Build: TBuild; var German: Boolean): Boolean;
    procedure Launch(const Folder: string; Build: TBuild; Mode: TMode; const Address: string; const Guest: string = '');
    procedure GameOver;
    procedure Fail(const Text: string);
    procedure Note(const Text: string);
    procedure Tick(Sender: TObject);
    procedure TabClick(Sender: TObject);
    procedure PlayClick(Sender: TObject);
    procedure FolderClick(Sender: TObject);
    procedure FolderChosen(Index: Integer);
    procedure BuildClick(Sender: TObject);
    procedure BuildChosen(Index: Integer);
    procedure LanguageClick(Sender: TObject);
    procedure CreateClick(Sender: TObject);
    procedure JoinClick(Sender: TObject);
    procedure AddressClick(Sender: TObject);
    procedure JoinHost(const Address: string; Patience: DWORD = GreetingTimeout);
    procedure InternetClick(Sender: TObject);
    procedure CodeChange(Sender: TObject);
    procedure CodeSelect(Sender: TObject);
    procedure CodeKey(Sender: TObject; var Key: Char);
    procedure CodeClick(Sender: TObject);
    procedure CopyClick(Sender: TObject);
    function SetUpTunnel: Boolean;
    procedure TunnelChange(Sender: TObject);
    procedure ReadyClick(Sender: TObject);
    procedure StartClick(Sender: TObject);
    procedure LeaveClick(Sender: TObject);
    procedure SayKey(Sender: TObject; var Key: Char);
    procedure SayClick(Sender: TObject);
    procedure AddressKey(Sender: TObject; var Key: Char);
    procedure AddressChange(Sender: TObject);
    procedure GameSelect(Sender: TObject);
    procedure NameChange(Sender: TObject);
    function LobbyReady: Boolean;
    procedure LobbyChat(const Text: string);
    procedure LobbyLeft(const Text: string);
    procedure LobbyLaunch(Sender: TObject);
    procedure SizeClick(Sender: TObject);
    procedure SizeChosen(Index: Integer);
    procedure ScaleClick(Sender: TObject);
    procedure ScaleChosen(Index: Integer);
    procedure MapScaleChosen(Index: Integer);
    procedure FramesClick(Sender: TObject);
    procedure FramesChosen(Index: Integer);
    procedure CheckClick(Sender: TObject);
    procedure ImageClick(Sender: TObject);
    procedure SourceClick(Sender: TObject);
    function AddSource(const Path: string): Boolean;
    procedure AddFirst(const Path: string);
    procedure OptionsClick(Sender: TObject);
    procedure SourceButtonClick(Sender: TObject);
    procedure ArchiveClick(Sender: TObject);
    procedure ArchiveChosen(Index: Integer);
    procedure DownloadClick(Sender: TObject);
    function DownloadProgress(Done, Total: Int64): Boolean;
    procedure DropFiles(var Msg: TWMDropFiles); message WM_DROPFILES;
    procedure AssetClick(Sender: TObject);
    procedure AllClick(Sender: TObject);
    procedure TargetClick(Sender: TObject);
    procedure InstallClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    function InstallProgress(Percent: Integer; const FileName: string): Boolean;
    procedure DrawListItem(Control: TWinControl; Index: Integer; Area: TRect; State: TOwnerDrawState);
    procedure Save;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function CloseQuery: Boolean; override;
  end;

implementation

uses ActiveX, Dialogs, JPEG, ShellAPI, ShlObj, FileCtrl, FETCH;

const
  WindowWide = 800;
  HeroHigh = 232;
  TabHigh = 46;
  PageHigh = 364;
  Left_ = 32;
  Sizes: array[0..9] of string = ('', '1024x768', '1280x720', '1280x960', '1600x1000', '1920x1080', '2560x1440',
    '3440x1440', '3840x2160', '7680x4320');
  FrameChoices: array[0..6] of Integer = (0, 10, 30, 60, 120, 144, 240);
  TicksPerSecond = 10;
  { tailcat gives up on a host after 10 seconds. }
  InternetPatience = 20000;
  FreeImage = 'holiday-free.iso';
  FreeUrl = 'https://github.com/maci0/holidaydecomp/releases/download/v0.23.0/' + FreeImage;

constructor TMainForm.Create(AOwner: TComponent);
var
  I, Test: Integer;
  Text: string;
  Image: TImage;
  Picture: TJPEGImage;
  Stream: TResourceStream;

  function Installed(const Names: array of string): string;
  var
    I: Integer;
  begin
    for I := Low(Names) to High(Names) do
    begin
      Result := Names[I];
      if Screen.Fonts.IndexOf(Result) >= 0 then Exit;
    end;
  end;

begin
  { No form resource: every control is created here. }
  inherited CreateNew(AOwner);
  Caption := 'Holiday Island';
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu, biMinimize];
  Position := poScreenCenter;
  Color := clBack;
  ClientWidth := WindowWide;
  ClientHeight := HeroHigh + TabHigh + PageHigh;
  Text := LoadFont;
  if Text = '' then Text := Installed(['Segoe UI', 'Tahoma', 'DejaVu Sans', 'Arial']);
  Font.Name := Text;
  Font.Height := FontHeight(10);
  Font.Color := clText;
  { An empty CD drive is no reason for a message. }
  SetErrorMode(SEM_FAILCRITICALERRORS);
  FBase := ExtractFilePath(ParamStr(0));
  FHome := FBase;
  FIniName := FBase + 'LAUNCHER.INI';
  Test := FileOpen(FIniName, fmOpenReadWrite or fmShareDenyNone);
  if Test < 0 then Test := FileCreate(FIniName);
  if Test >= 0 then FileClose(Test)
  else
  begin
    { The launcher is in a protected folder. }
    FIniName := GetEnvironmentVariable('APPDATA') + '\Holiday Island';
    ForceDirectories(FIniName);
    FIniName := FIniName + '\LAUNCHER.INI';
    FHome := GetEnvironmentVariable('LOCALAPPDATA');
    if FHome = '' then FHome := GetEnvironmentVariable('APPDATA');
    FHome := FHome + '\Holiday Island\';
    ForceDirectories(FHome);
  end;
  { The 16-bit game in this folder needs its own WAVEMIX.DLL. }
  if (FHome = FBase) and DirectoryExists(FBase + 'DATA') and (HasBuild(FBase, gbHD16) or HasBuild(FBase, gbEnglish16) or
    HasBuild(FBase, gbGerman16)) and not HasBuild(FBase, gbHD32) then
  begin
    FHome := FBase + 'Launcher\';
    ForceDirectories(FHome);
  end;
  FAdded := TStringList.Create;
  FFolders := TStringList.Create;
  FChatLines := TStringList.Create;
  FInstaller := TInstaller.Create;
  FCandidates := TStringList.Create;
  FLobby := TLobby.Create;
  FTunnel := TTunnel.Create(FHome + 'tailcat');
  FTunnel.OnChange := TunnelChange;
  LoadSettings(FIniName, FSettings, FAdded);
  GermanMessages := FSettings.German;
  if FSettings.PlayerName = '' then FSettings.PlayerName := CleanText(GetEnvironmentVariable('USERNAME'), MaxName);
  if FSettings.PlayerName = '' then FSettings.PlayerName := T('Player', 'Spieler');
  FMenu := TPopupMenu.Create(Self);
  FMenu.OwnerDraw := True;
  Image := TImage.Create(Self);
  Image.Parent := Self;
  Image.SetBounds(0, 0, WindowWide, HeroHigh);
  Picture := TJPEGImage.Create;
  Stream := TResourceStream.Create(HInstance, 'BANNER', RT_RCDATA);
  try
    Picture.LoadFromStream(Stream);
    Image.Picture.Bitmap.Assign(Picture);
  finally
    Stream.Free;
    Picture.Free;
  end;
  UnpackPrograms(FHome);
  Scan;
  UpdateGames;
  if FFolders.Count = 0 then FPage := pgInstall;
  FLobby.OnChange := RefreshLobby;
  FLobby.OnChat := LobbyChat;
  FLobby.OnLeft := LobbyLeft;
  FLobby.OnLaunch := LobbyLaunch;
  BuildPages;
  { Images and folders dropped on the launcher's icon arrive as arguments. }
  if ParamCount > 0 then ShowPage(pgInstall);
  for I := 1 to ParamCount do AddSource(ParamStr(I));
  FSearching := True;
  PostMessage(Handle, WM_FINDSOURCES, 0, 0);
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 1000 div TicksPerSecond;
  FTimer.OnTimer := Tick;
end;

destructor TMainForm.Destroy;
begin
  if FGame <> 0 then CloseHandle(FGame);
  FLobby.Free;
  FTunnel.Free;
  FCandidates.Free;
  FInstaller.Free;
  FChatLines.Free;
  FAdded.Free;
  FFolders.Free;
  inherited Destroy;
end;

procedure TMainForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WinClassName := 'HolidayLauncher';
  { Without the hidden application window as owner: under Wine 11 it kept the keyboard focus with some window managers. }
  Params.WndParent := 0;
  Params.ExStyle := Params.ExStyle or WS_EX_APPWINDOW;
end;

procedure TMainForm.CreateWnd;
begin
  inherited CreateWnd;
  DragAcceptFiles(Handle, True);
end;

function TMainForm.CloseQuery: Boolean;
begin
  Result := (FGame = 0) or (FTunnel.State = tsOff) or (MessageBox(Handle, PChar(T(
    'The game is connected through the launcher. Closing the launcher disconnects the players.',
    'Das Spiel ist '#252'ber den Launcher verbunden. Wenn Sie ihn schlie'#223'en, werden die Spieler getrennt.')),
    'Holiday Island', MB_OKCANCEL or MB_ICONWARNING) = IDOK);
  if not Result then Exit;
  Result := not FInstalling;
  { The window closes once the installation has cleaned up. }
  FClosing := not Result;
  if not Result then CancelClick(nil);
  Save;
end;

procedure TMainForm.Save;
var
  Kind: TSourceKind;
begin
  for Kind := Low(TSourceKind) to High(TSourceKind) do
    if not FSearching or (FInstaller.SourcePath(Kind) <> '') then
      FSettings.Sources[Ord(Kind)] := FInstaller.SourcePath(Kind);
  try
    SaveSettings(FIniName, FSettings, FAdded);
  except
    { The game still starts; only the choices are lost. }
    on EInOutError do;
    on EStreamError do;
  end;
end;

function TMainForm.T(const English, German: string): string;
begin
  Result := Local(English, German);
end;

function TMainForm.AddLabel(Parent: TWinControl; X, Y, W: Integer; const Text: string; Size: Integer; Color: TColor;
  Bold: Boolean): TLabel;
begin
  Result := TLabel.Create(Parent);
  Result.Parent := Parent;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.ShowAccelChar := False;
  Result.Transparent := True;
  Result.Font.Height := FontHeight(Size);
  Result.Font.Color := Color;
  if Bold then Result.Font.Style := [fsBold];
  Result.SetBounds(X, Y, W, Size * 2 + 5);
  Result.Caption := Text;
end;

function TMainForm.AddFlat(Parent: TWinControl; Kind: TFlatKind; X, Y, W, H: Integer; const Text: string;
  Click: TNotifyEvent; Tag: Integer): TFlat;
begin
  Result := TFlat.Create(Parent);
  Result.Kind := Kind;
  Result.Parent := Parent;
  Result.SetBounds(X, Y, W, H);
  Result.Caption := Text;
  Result.OnClick := Click;
  Result.Tag := Tag;
end;

function TMainForm.AddPanel(Parent: TWinControl; X, Y, W, H: Integer): TPanel;
begin
  Result := TPanel.Create(Self);
  Result.BevelOuter := bvNone;
  Result.Color := clBack;
  Result.SetBounds(X, Y, W, H);
  Result.Parent := Parent;
end;

function TMainForm.AddEdit(Parent: TWinControl; X, Y, W, MaxLength: Integer; const Text: string): TEdit;
var
  Frame: TFrameBox;
begin
  Frame := TFrameBox.Create(Parent);
  Frame.Parent := Parent;
  Frame.SetBounds(X, Y, W, 30);
  Result := TEdit.Create(Frame);
  Result.Parent := Frame;
  Result.BorderStyle := bsNone;
  Result.Color := clPanel;
  Result.Font.Color := clText;
  Result.MaxLength := MaxLength;
  Result.Font.Height := FontHeight(10);
  Result.SetBounds(10, 6, W - 20, 19);
  Result.Text := Text;
end;

function TMainForm.AddList(Parent: TWinControl; X, Y, W, H: Integer): TListBox;
var
  Frame: TFrameBox;
begin
  Frame := TFrameBox.Create(Parent);
  Frame.Parent := Parent;
  Frame.SetBounds(X, Y, W, H);
  Result := TPlainList.Create(Frame);
  Result.Parent := Frame;
  Result.BorderStyle := bsNone;
  Result.Color := clPanel;
  Result.Style := lbOwnerDrawFixed;
  Result.ItemHeight := 24;
  Result.OnDrawItem := DrawListItem;
  Result.SetBounds(5, 5, W - 10, H - 10);
end;

procedure TMainForm.DrawListItem(Control: TWinControl; Index: Integer; Area: TRect; State: TOwnerDrawState);
begin
  with TListBox(Control) do
  begin
    Canvas.Brush.Color := clPanel;
    Canvas.Font.Color := clText;
    if (odSelected in State) and (Control = FGames) then
    begin
      Canvas.Brush.Color := clChosen;
      Canvas.Font.Color := clGoldLight;
    end;
    Canvas.FillRect(Area);
    Canvas.TextOut(Area.Left + 6, Area.Top + 3, Items[Index]);
  end;
end;

procedure TMainForm.BuildPages;
const
  TabWide = 128;
var
  Page: TPage;
  Strip: TPanel;
  Titles: array[TPage] of string;
begin
  Titles[pgPlay] := T('Play', 'Spielen');
  Titles[pgLan] := T('Multiplayer', 'Mehrspieler');
  Titles[pgSettings] := T('Settings', 'Einstellungen');
  Titles[pgInstall] := T('Install', 'Installieren');
  Strip := AddPanel(Self, 0, HeroHigh, WindowWide, TabHigh);
  Strip.Color := clStrip;
  for Page := Low(TPage) to High(TPage) do
  begin
    FTabs[Page] := AddFlat(Strip, fkTab, 20 + Ord(Page) * TabWide, 0, TabWide, TabHigh, Titles[Page], TabClick, Ord(Page));
    FTabs[Page].Font.Style := [fsBold];
    FPages[Page] := AddPanel(Self, 0, HeroHigh + TabHigh, WindowWide, PageHigh);
  end;
  BuildPlay(FPages[pgPlay]);
  BuildLan(FPages[pgLan]);
  BuildSettings(FPages[pgSettings]);
  BuildInstall(FPages[pgInstall]);
  Refresh_;
  RefreshInstall;
  RefreshLobby(nil);
  ShowPage(FPage);
end;

procedure TMainForm.Rebuild(var Msg: TMessage);
var
  Page: TPage;
  Strip: TWinControl;
begin
  Strip := FTabs[pgPlay].Parent;
  for Page := Low(TPage) to High(TPage) do FPages[Page].Free;
  Strip.Free;
  BuildPages;
  Redraw;
end;

procedure TMainForm.ShowPage(Page: TPage);
var
  Other: TPage;
begin
  FPage := Page;
  for Other := Low(TPage) to High(TPage) do
  begin
    FTabs[Other].Checked := Other = Page;
    FPages[Other].Visible := Other = Page;
  end;
  FLobby.Searching := (Page = pgLan) and not FSettings.Internet;
end;

procedure TMainForm.TabClick(Sender: TObject);
begin
  ShowPage(TPage(TFlat(Sender).Tag));
  { The target folder may have come or gone since the last visit. }
  if FPage = pgInstall then RefreshInstall;
end;

procedure TMainForm.BuildPlay(Page: TPanel);
const
  Right = 440;
begin
  FReady := AddLabel(Page, Left_, 28, 370, '', 18, clGoldLight, True);
  FSummary := AddLabel(Page, Left_, 68, 390, '', 10, clMuted);
  FSummary.Height := 60;
  FPlay := AddFlat(Page, fkPrimary, Left_, 142, 300, 66, T('Play', 'Spielen'), PlayClick);
  FPlay.Font.Height := FontHeight(16);
  FPlay.Font.Style := [fsBold];
  FPlayNote := AddLabel(Page, Left_, 226, 370, '', 10, clMuted);
  FPlayNote.Height := 80;
  AddLabel(Page, Right, 36, 320, T('Language', 'Sprache'), 10, clText, True);
  FLanguages[False] := AddFlat(Page, fkChoice, Right, 60, 158, 36, 'English', LanguageClick, 0);
  FLanguages[True] := AddFlat(Page, fkChoice, Right + 166, 60, 158, 36, 'Deutsch', LanguageClick, 1);
  AddLabel(Page, Right, 114, 320, T('Installed game', 'Installiertes Spiel'), 10, clText, True);
  FFolderDrop := AddFlat(Page, fkDrop, Right, 138, 324, 36, '', FolderClick);
  AddLabel(Page, Right, 192, 320, T('Version', 'Version'), 10, clText, True);
  FBuildDrop := AddFlat(Page, fkDrop, Right, 216, 324, 36, '', BuildClick);
end;

procedure TMainForm.BuildLan(Page: TPanel);
const
  Middle = 420;
var
  Internet: Boolean;
begin
  FFind := AddPanel(Page, 0, 0, WindowWide, PageHigh);
  AddLabel(FFind, Left_, 24, 200, T('Your name', 'Ihr Name'), 10, clText, True);
  FName := AddEdit(FFind, Left_, 48, 340, MaxName, FSettings.PlayerName);
  FName.OnChange := NameChange;
  FInternet := AddFlat(FFind, fkCheck, Left_, 90, 340, 28, T('Play over the internet', #220'ber das Internet spielen'),
    InternetClick);
  FCreateGame := AddFlat(FFind, fkPrimary, Left_, 126, 340, 46, T('Open a lobby', 'Lobby er'#246'ffnen'), CreateClick);
  FCreateGame.Font.Style := [fsBold];
  for Internet := False to True do
  begin
    FSides[Internet] := AddPanel(FFind, Left_, 190, 348, 56);
    FLists[Internet] := AddPanel(FFind, Middle, 24, 348, 312);
  end;
  FFindNote := AddLabel(FFind, Left_, 252, 348, '', 9, clSoft);
  FFindNote.Height := 48;
  AddLabel(FFind, Left_, 302, 348, T('Your game. The other player''s data may differ.',
    'Ihr Spiel. Der andere Spieler darf andere Daten haben.'), 9, clMuted);
  FLanGame := AddFlat(FFind, fkDrop, Left_, 320, 340, 32, '', LanGameClick);

  AddLabel(FSides[False], 0, 0, 340, T('Or enter the host''s IPv4 address', 'Oder IPv4-Adresse des Gastgebers eingeben'), 10,
    clText, True);
  FAddress := AddEdit(FSides[False], 0, 24, 200, 15, FSettings.HostAddress);
  FAddress.OnChange := AddressChange;
  FAddress.OnKeyPress := AddressKey;
  FJoinAddress := AddFlat(FSides[False], fkPlain, 208, 24, 132, 30, T('Join', 'Beitreten'), AddressClick);
  AddLabel(FLists[False], 0, 0, 340, T('Lobbies on your networks', 'Lobbys in Ihren Netzwerken'), 10, clText, True);
  FGames := AddList(FLists[False], 0, 24, 348, 240);
  FGames.OnClick := GameSelect;
  FGames.OnDblClick := JoinClick;
  FJoinGame := AddFlat(FLists[False], fkPlain, 0, 274, 348, 36, T('Join the selected lobby', 'Ausgew'#228'hlter Lobby beitreten'),
    JoinClick);

  AddLabel(FSides[True], 0, 0, 340, T('Or paste the host''s invite code', 'Oder Einladungscode des Gastgebers einf'#252'gen'), 10,
    clText, True);
  FCode := AddEdit(FSides[True], 0, 24, 200, 1200, FInvite);
  FCode.OnChange := CodeChange;
  FCode.OnKeyPress := CodeKey;
  FCode.OnClick := CodeSelect;
  FJoinCode := AddFlat(FSides[True], fkPlain, 208, 24, 132, 30, T('Join', 'Beitreten'), CodeClick);
  AddLabel(FLists[True], 0, 0, 340, T('How it works', 'So geht es'), 10, clText, True);
  AddLabel(FLists[True], 0, 28, 348, T('1.  One player opens a lobby, copies the invite code and sends it to the other.'#13#10 +
    '2.  The other player pastes it here and selects Join.',
    '1.  Ein Spieler er'#246'ffnet eine Lobby, kopiert den Einladungscode und schickt ihn dem anderen.'#13#10 +
    '2.  Der andere Spieler f'#252'gt ihn hier ein und w'#228'hlt Beitreten.')).Height := 90;
  AddLabel(FLists[True], 0, 124, 348, T('The connection is encrypted and needs no account and no open port. Send the code ' +
    'privately: whoever has it can enter the lobby. It works until the host leaves.'#13#10#13#10 +
    'The first time, the launcher downloads tailcat by Tailscale (7'#160'MB), which makes the connection.',
    'Die Verbindung ist verschl'#252'sselt und braucht weder Konto noch offenen Port. Schicken Sie den Code privat: Wer ihn ' +
    'hat, kann beitreten. Er gilt, bis der Gastgeber geht.'#13#10#13#10 +
    'Beim ersten Mal l'#228'dt der Launcher tailcat von Tailscale (7'#160'MB), das die Verbindung herstellt.'), 9,
    clMuted).Height := 180;

  FRoom := AddPanel(Page, 0, 0, WindowWide, PageHigh);
  AddLabel(FRoom, Left_, 24, 300, T('Players', 'Spieler'), 10, clText, True);
  FHostLine := AddLabel(FRoom, Left_, 52, 340, '', 11);
  FGuestLine := AddLabel(FRoom, Left_, 82, 340, '', 11);
  FReadyButton := AddFlat(FRoom, fkPrimary, Left_, 128, 340, 46, '', ReadyClick);
  FReadyButton.Font.Style := [fsBold];
  FStart := AddFlat(FRoom, fkPrimary, Left_, 128, 340, 46, T('Start the game', 'Spiel starten'), StartClick);
  FStart.Font.Style := [fsBold];
  FCopy := AddFlat(FRoom, fkPrimary, Left_, 128, 340, 46, T('Copy the invite code', 'Einladungscode kopieren'), CopyClick);
  FCopy.Font.Style := [fsBold];
  AddFlat(FRoom, fkPlain, Left_, 184, 340, 34, T('Leave the lobby', 'Lobby verlassen'), LeaveClick);
  FRoomNote := AddLabel(FRoom, Left_, 234, 340, '', 9, clMuted);
  FRoomNote.Height := 110;
  AddLabel(FRoom, Middle, 24, 340, 'Chat', 10, clText, True);
  FChat := AddList(FRoom, Middle, 48, 348, 240);
  FChat.Items := FChatLines;
  FChat.TopIndex := FChat.Items.Count - 1;
  FSay := AddEdit(FRoom, Middle, 298, 244, MaxChat, '');
  FSay.OnKeyPress := SayKey;
  FSend := AddFlat(FRoom, fkPlain, Middle + 252, 298, 96, 30, T('Send', 'Senden'), SayClick);
end;

procedure TMainForm.BuildSettings(Page: TPanel);
const
  Right = 440;
begin
  AddLabel(Page, Left_, 28, 320, T('Window size', 'Fenstergr'#246#223'e'), 10, clText, True);
  FSize := AddFlat(Page, fkDrop, Left_, 52, 340, 36, '', SizeClick);
  AddLabel(Page, Left_, 104, 160, T('Menus and buttons', 'Men'#252's und Tasten'), 10, clText, True);
  FScale := AddFlat(Page, fkDrop, Left_, 128, 164, 36, '', ScaleClick, 0);
  AddLabel(Page, Left_ + 176, 104, 160, T('Map', 'Karte'), 10, clText, True);
  FMapScale := AddFlat(Page, fkDrop, Left_ + 176, 128, 164, 36, '', ScaleClick, 1);
  AddLabel(Page, Left_, 180, 320, T('Frame limit', 'Bildratengrenze'), 10, clText, True);
  FFrames := AddFlat(Page, fkDrop, Left_, 204, 340, 36, '', FramesClick);
  FVSync := AddFlat(Page, fkCheck, Right, 52, 320, 28, T('Wait for the screen (vsync)', 'Auf den Bildschirm warten (VSync)'),
    CheckClick, 0);
  FFixes := AddFlat(Page, fkCheck, Right, 92, 320, 28, T('Smooth terrain edges', 'Glatte Gel'#228'ndekanten'), CheckClick, 1);
  FIntro := AddFlat(Page, fkCheck, Right, 132, 320, 28, T('Skip the intro', 'Vorspann '#252'berspringen'), CheckClick, 2);
  AddLabel(Page, Left_, 266, 730, T('These settings apply to the HD versions. In the game, Ctrl+F8 shows the frame rate.',
    'Diese Einstellungen gelten f'#252'r die HD-Versionen. Im Spiel zeigt Strg+F8 die Bildrate.'), 9, clMuted);
end;

procedure TMainForm.BuildInstall(Page: TPanel);
const
  Half = 384;
var
  Kind: TSourceKind;
  Asset: TAssetType;
  Titles: array[TSourceKind] of string;
  X, Y, Row: Integer;

  procedure Choice(const Name: string; var Original, Free: TFlat; Click: TNotifyEvent; Tag: Integer);
  begin
    X := Left_ + (Row div 4) * Half;
    Y := 142 + (Row mod 4) * 30;
    AddLabel(Page, X, Y + 5, 150, Name);
    Original := AddFlat(Page, fkChoice, X + 152, Y, 96, 26, 'Original', Click, Tag + 1);
    Free := AddFlat(Page, fkChoice, X + 254, Y, 96, 26, T('Free', 'Frei'), Click, Tag);
    Inc(Row);
  end;

begin
  Titles[skGerman] := T('Original, German', 'Original, deutsch');
  Titles[skEnglish] := T('Original, English', 'Original, englisch');
  Titles[skFree] := T('Free assets', 'Freie Daten');
  AddLabel(Page, Left_, 17, 440, T('Take the game from', 'Quellen f'#252'r das Spiel'), 10, clText, True);
  FAdders[0] := AddFlat(Page, fkPlain, 480, 12, 136, 28, T('ISO image...', 'ISO-Abbild...'), ImageClick);
  FAdders[1] := AddFlat(Page, fkPlain, 624, 12, 144, 28, T('CD or folder...', 'CD oder Ordner...'), SourceClick);
  for Kind := Low(TSourceKind) to High(TSourceKind) do
  begin
    Y := 46 + Ord(Kind) * 30;
    AddLabel(Page, Left_, Y + 5, 140, Titles[Kind], 9, clMuted);
    FSourceLines[Kind] := AddLabel(Page, 176, Y + 5, 440, '', 9);
    FSourceLines[Kind].WordWrap := False;
    FSourceButtons[Kind] := AddFlat(Page, fkPlain, 624, Y, 144, 26, '', SourceButtonClick, Ord(Kind));
  end;
  Row := 0;
  Choice(T('Everything', 'Alles'), FAll[True], FAll[False], AllClick, 0);
  for Asset := Low(TAssetType) to High(TAssetType) do
    Choice(AssetTitle(Asset), FAssets[Asset, True], FAssets[Asset, False], AssetClick, Ord(Asset) * 2);
  AddLabel(Page, Left_, 273, 90, T('Install to', 'Ziel'), 10, clText, True);
  FTargetLine := AddLabel(Page, Left_ + 90, 273, 490, '', 10);
  FTargetLine.WordWrap := False;
  FAdders[2] := AddFlat(Page, fkPlain, 624, 268, 144, 28, T('Change...', #196'ndern...'), TargetClick);
  FInstallButton := AddFlat(Page, fkPrimary, 588, 306, 180, 44, T('Install', 'Installieren'), InstallClick);
  FInstallButton.Font.Style := [fsBold];
  FCancel := AddFlat(Page, fkPlain, 588, 306, 180, 44, T('Cancel', 'Abbrechen'), CancelClick);
  FCancel.Visible := False;
  FInstallNote := AddLabel(Page, Left_, 304, 540, '', 10, clMuted);
  FInstallNote.Height := 38;
  FProgress := TProgress.Create(Page);
  FProgress.Parent := Page;
  FProgress.SetBounds(Left_, 346, 540, 6);
  FProgress.Visible := False;
  BuildWelcome(Page);
end;

procedure TMainForm.BuildWelcome(Page: TPanel);
const
  Right = 440;
begin
  FWelcome := AddPanel(Page, 0, 0, WindowWide, PageHigh);
  AddLabel(FWelcome, Left_, 28, 736, T('Install the game', 'Spiel installieren'), 18, clGoldLight, True);
  AddLabel(FWelcome, Left_, 68, 736, T('Use the ISO image of your original CD, or download the free replacement assets.',
    'Nehmen Sie das ISO-Abbild Ihrer Original-CD oder laden Sie die freien Ersatzdaten.'), 10, clMuted);
  AddFlat(FWelcome, fkPrimary, Left_, 108, 340, 56, T('Choose the ISO image...', 'ISO-Abbild w'#228'hlen...'),
    ImageClick).Font.Style := [fsBold];
  AddLabel(FWelcome, Left_, 176, 340, T('The launcher finds the language and installs the game.',
    'Der Launcher erkennt die Sprache und installiert das Spiel.'), 9, clMuted).Height := 36;
  AddFlat(FWelcome, fkPlain, Left_, 220, 340, 36, T('CD drive or folder...', 'CD-Laufwerk oder Ordner...'), SourceClick);
  AddFlat(FWelcome, fkPlain, Left_, 266, 340, 36, T('Find an ISO on archive.org...', 'ISO auf archive.org suchen...'),
    ArchiveClick);
  AddFlat(FWelcome, fkPrimary, Right, 108, 328, 56, T('Download the free assets', 'Freie Daten laden'),
    DownloadClick).Font.Style := [fsBold];
  AddLabel(FWelcome, Right, 176, 328, T('New graphics, films, sounds, speech and texts in English and German. 540 MB.',
    'Neue Grafik, Filme, Ger'#228'usche, Sprache und Texte auf Deutsch und Englisch. 540 MB.'), 9, clMuted).Height := 36;
  AddFlat(FWelcome, fkPlain, Right, 220, 328, 36, T('Mix original and free assets...', 'Original und freie Daten mischen...'),
    OptionsClick);
  FWelcomeNote := AddLabel(FWelcome, Left_, 320, 736, T('You can also drop an ISO image or a folder on this window.',
    'Sie k'#246'nnen ein ISO-Abbild oder einen Ordner auch auf dieses Fenster ziehen.'), 9, clMuted);
end;

procedure TMainForm.MenuClick(Sender: TObject);
begin
  FMenuHandler(TMenuItem(Sender).Tag);
end;

procedure TMainForm.MeasureMenu(Sender: TObject; Canvas: TCanvas; var Width, Height: Integer);
begin
  Canvas.Font := Font;
  Width := Canvas.TextWidth(TMenuItem(Sender).Hint) + 24;
  if Width < FMenuWidth then Width := FMenuWidth;
  Height := 30;
end;

procedure TMainForm.DrawMenu(Sender: TObject; Canvas: TCanvas; Area: TRect; Selected: Boolean);
begin
  Canvas.Font := Font;
  Canvas.Brush.Color := clPanel;
  if Selected then Canvas.Brush.Color := clHover;
  if TMenuItem(Sender).Checked then Canvas.Font.Color := clGoldLight;
  Canvas.FillRect(Area);
  Canvas.TextOut(Area.Left + 12, Area.Top + 6, TMenuItem(Sender).Hint);
end;

procedure TMainForm.Offer(Button: TFlat; const Items: array of string; Selected: Integer; Handler: TChosen);
var
  I: Integer;
  Item: TMenuItem;
  At: TPoint;
begin
  FMenu.Items.Clear;
  FMenu.AutoHotkeys := maManual;
  for I := Low(Items) to High(Items) do
  begin
    Item := TMenuItem.Create(FMenu);
    Item.Hint := Items[I];
    Item.Tag := I;
    Item.RadioItem := True;
    Item.Checked := I = Selected;
    Item.OnClick := MenuClick;
    Item.OnMeasureItem := MeasureMenu;
    Item.OnDrawItem := DrawMenu;
    FMenu.Items.Add(Item);
  end;
  FMenuHandler := Handler;
  { Windows adds the width of a check mark. }
  FMenuWidth := Button.Width - GetSystemMetrics(SM_CXMENUCHECK) - 6;
  At := Button.ClientToScreen(Point(0, Button.Height));
  FMenu.Popup(At.X, At.Y);
end;

function TMainForm.PickFolder(const Title: string; var Folder: string): Boolean;
const
  { FileCtrl's dialog is small and cannot be resized. }
  BIF_NEWDIALOGSTYLE = $40;
var
  Info: TBrowseInfo;
  Item: PItemIDList;
  Path: array[0..MAX_PATH] of Char;
begin
  FillChar(Info, SizeOf(Info), 0);
  Info.hwndOwner := Handle;
  Info.lpszTitle := PChar(Title);
  Info.pszDisplayName := Path;
  Info.ulFlags := BIF_RETURNONLYFSDIRS or BIF_NEWDIALOGSTYLE;
  OleInitialize(nil);
  try
    Item := SHBrowseForFolder(Info);
    Result := (Item <> nil) and SHGetPathFromIDList(Item, Path);
    CoTaskMemFree(Item);
  finally
    OleUninitialize;
  end;
  if Result then Folder := Path;
end;

function TMainForm.ShortPath(const Path: string): string;
begin
  Result := Path;
  if CompareText(WithSlash(Path), FBase) = 0 then Result := T('This folder', 'Dieser Ordner')
  else if CompareText(Copy(Path, 1, Length(FHome)), FHome) = 0 then Result := Copy(Path, Length(FHome) + 1, MaxInt)
  else if CompareText(Copy(Path, 1, Length(FBase)), FBase) = 0 then Result := Copy(Path, Length(FBase) + 1, MaxInt);
end;

{ Leaves out folders in the middle of a path that is too long. }
procedure TMainForm.ShowPath(Where: TLabel; const Path: string);
begin
  Canvas.Font := Where.Font;
  Where.Caption := MinimizeName(Path, Canvas, Where.Width);
end;

procedure TMainForm.Scan;
var
  I: Integer;
begin
  FindFolders(FBase, FHome, FAdded, FFolders);
  if FFolders.IndexOf(FSettings.Folder) >= 0 then Exit;
  { The first complete game, or else the first. }
  for I := 0 to FFolders.Count - 1 do
  begin
    FSettings.Folder := FFolders[I];
    if MissingPart(FSettings.Folder, SoloBuild) = '' then Exit;
  end;
  if FFolders.Count > 0 then FSettings.Folder := FFolders[0] else FSettings.Folder := '';
end;

{ The launcher carries the programs. One that was built later, such as a fresh build, stays. A game gets only the
  32-bit Classic that its data fits. }
procedure TMainForm.UnpackPrograms(const Folder: string);
const
  Names: array[0..3] of string = ('HOLIDAY32HD.EXE', 'HOLIDAY32E.EXE', 'HOLIDAY32.EXE', 'WAVEMIX.DLL');
  Builds32: array[0..2] of TBuild = (gbHD32, gbEnglish32, gbGerman32);
var
  I: Integer;
  Name: string;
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
        { Part of HOLIDAY32HD.EXE since 0.27.0. }
        if (I = 0) and HasOldLan(Folder) then
        begin
          Current.LoadFromFile(WithSlash(Folder) + OldLanProgram);
          if BuildTime(Current) <= BuildTime(Program_) then SysUtils.DeleteFile(WithSlash(Folder) + OldLanProgram);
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
procedure TMainForm.UpdateGames;
var
  I: Integer;
begin
  for I := 0 to FFolders.Count - 1 do
    if HasBuild(FFolders[I], gbHD32) or HasOldLan(FFolders[I]) then UnpackPrograms(FFolders[I]);
end;

{ The chosen language if Folder has it, else the other one. False if this build can use neither. }
function TMainForm.GameLanguage(const Folder: string; Build: TBuild; var German: Boolean): Boolean;
begin
  German := FSettings.German;
  Result := HasLanguage(Folder, Build, German);
  if Result then Exit;
  Result := HasLanguage(Folder, Build, not German);
  if Result then German := not German;
end;

{ The folder for the next installation, such as play\holiday-german. }
function TMainForm.Target: string;
var
  Number: Integer;
  Name: string;
begin
  Result := FTarget;
  if Result <> '' then Exit;
  Name := FHome + 'play\holiday-' + FInstaller.ShortName(FOriginal);
  Result := Name;
  Number := 1;
  while DirectoryExists(Result) or FileExists(Result) do
  begin
    Inc(Number);
    Result := Name + '-' + IntToStr(Number);
  end;
end;

function TMainForm.SoloBuild: TBuild;
begin
  Result := FSettings.Build;
  if HasBuild(FSettings.Folder, Result) then Exit;
  for Result := Low(TBuild) to High(TBuild) do
    if HasBuild(FSettings.Folder, Result) then Exit;
  Result := gbHD32;
end;

function TMainForm.LanFolder: string;
var
  Folders: TStringList;
begin
  Folders := LanFolders;
  try
    if Folders.IndexOf(FSettings.Folder) >= 0 then Result := FSettings.Folder
    else if Folders.Count > 0 then Result := Folders[0]
    else Result := '';
  finally
    Folders.Free;
  end;
end;

{ The complete installed games that can play together. }
function TMainForm.LanFolders: TStringList;
var
  I: Integer;
  German: Boolean;
begin
  Result := TStringList.Create;
  for I := 0 to FFolders.Count - 1 do
    if (MissingPart(FFolders[I], gbHD32) = '') and GameLanguage(FFolders[I], gbHD32, German) then Result.Add(FFolders[I]);
end;

procedure TMainForm.LanGameClick(Sender: TObject);
var
  Folders: TStringList;
  Items: array of string;
  I: Integer;
begin
  Scan;
  Folders := LanFolders;
  try
    SetLength(Items, Folders.Count + 1);
    for I := 0 to Folders.Count - 1 do Items[I] := ShortPath(Folders[I]) + '  -  ' + DataTitle(GameData(Folders[I]));
    Items[Folders.Count] := T('Install another, for example with the free assets...',
      'Ein weiteres installieren, zum Beispiel mit den freien Daten...');
    Offer(FLanGame, Items, Folders.IndexOf(LanFolder), LanGameChosen);
  finally
    Folders.Free;
  end;
end;

procedure TMainForm.LanGameChosen(Index: Integer);
var
  Folders: TStringList;
begin
  Folders := LanFolders;
  try
    if Index < Folders.Count then FSettings.Folder := Folders[Index] else ShowPage(pgInstall);
  finally
    Folders.Free;
  end;
  Refresh_;
  RefreshLobby(nil);
end;

procedure TMainForm.Refresh_;
var
  Build, Other: TBuild;
  Missing, Display, Languages: string;
  German, Speaks, Busy: Boolean;
  Data: TGameData;
  Count: Integer;
begin
  Busy := FGame <> 0;
  Build := SoloBuild;
  if FSettings.Width = 0 then Display := T('full desktop', 'ganzer Desktop')
  else Display := Format('%d x %d', [FSettings.Width, FSettings.Height]);
  if FSettings.Width = 0 then FSize.Caption := T('Full desktop', 'Ganzer Desktop') else FSize.Caption := Display;
  Missing := '';
  Speaks := False;
  Count := 0;
  FPlayNote.Caption := '';
  if FSettings.Folder = '' then
  begin
    FReady.Caption := T('No game yet', 'Noch kein Spiel');
    FSummary.Caption := T('Install it from your original CD, an ISO image or the free assets.',
      'Installieren Sie es von Ihrer Original-CD, einem ISO-Abbild oder mit den freien Daten.');
    FPlay.Caption := T('Install...', 'Installieren...');
    FFolderDrop.Caption := T('Add a folder...', 'Ordner hinzuf'#252'gen...');
    FBuildDrop.Caption := '';
  end
  else
  begin
    for Other := Low(TBuild) to High(TBuild) do
      if HasBuild(FSettings.Folder, Other) then Inc(Count);
    Missing := MissingPart(FSettings.Folder, Build);
    Speaks := GameLanguage(FSettings.Folder, Build, German);
    Data := GameData(FSettings.Folder);
    FPlay.Caption := T('Play', 'Spielen');
    if Busy then FReady.Caption := T('The game is running', 'Das Spiel l'#228'uft')
    else if (Missing <> '') or not Speaks then FReady.Caption := T('Not complete', 'Unvollst'#228'ndig')
    else FReady.Caption := T('Ready to play', 'Bereit');
    FSummary.Caption := BuildTitle(FSettings.Folder, Build);
    if Builds[Build].HD then FSummary.Caption := FSummary.Caption + ', ' + Display
    else FSummary.Caption := FSummary.Caption + ', ' + T('as on the CD, without the settings', 'wie auf der CD, ohne die Einstellungen');
    if Missing <> '' then
    begin
      FSummary.Caption := FSummary.Caption + #13#10 + T('Missing: ', 'Es fehlt: ') + Missing;
      if (Length(Missing) > 2) and (Missing[2] = ':') then
        FPlayNote.Caption := T('This copy reads files from the CD. Insert it, or install the whole game on the Install page.',
          'Diese Kopie liest Dateien von der CD. Legen Sie sie ein oder installieren Sie das ganze Spiel unter Installieren.')
      else if (Build in [gbEnglish32, gbGerman32]) and (MissingPart(FSettings.Folder, gbHD32) = '') then
        FPlayNote.Caption := T('32-bit Classic is the original game and needs the CD of its language. Choose 32-bit HD.',
          '32-bit Classic ist das Originalspiel und braucht die CD seiner Sprache. W'#228'hlen Sie 32-bit HD.')
      else FPlayNote.Caption := T('This copy is incomplete. Install the game again on the Install page.',
        'Diese Kopie ist unvollst'#228'ndig. Installieren Sie das Spiel unter Installieren noch einmal.');
    end
    else
    begin
      FSummary.Caption := FSummary.Caption + #13#10 + T('Data: ', 'Daten: ') + DataTitle(Data);
      if not Speaks then Languages := T('This version cannot use the German CD. Choose 32-bit HD.',
        'Diese Version kann die deutsche CD nicht nutzen. W'#228'hlen Sie 32-bit HD.')
      else if Builds[Build].Retail then
      begin
        if German then Languages := T('Language: German', 'Sprache: Deutsch')
        else Languages := T('Language: English', 'Sprache: Englisch');
      end
      else if German <> FSettings.German then
        Languages := T('In German: this installation has no English.', 'Auf Englisch: diese Installation hat kein Deutsch.')
      else if HasLanguage(FSettings.Folder, Build, not German) then
        Languages := T('Languages: ', 'Sprachen: ') + 'English, Deutsch'
      else Languages := T('Language: English', 'Sprache: Deutsch');
      FSummary.Caption := FSummary.Caption + #13#10 + Languages;
      FPlayNote.Caption := DataDetails(Data);
    end;
    FFolderDrop.Caption := ShortPath(FSettings.Folder);
    FBuildDrop.Caption := BuildTitle(FSettings.Folder, Build);
  end;
  FFolderDrop.Enabled := not Busy and not FInstalling;
  FBuildDrop.Enabled := FFolderDrop.Enabled and (Count > 1);
  FPlay.Enabled := not Busy and not FInstalling and ((FSettings.Folder = '') or ((Missing = '') and Speaks));
  for German := False to True do
  begin
    FLanguages[German].Checked := FSettings.German = German;
    FLanguages[German].Enabled := not FInstalling;
  end;
  FScale.Caption := IntToStr(FSettings.Scale) + 'x';
  FMapScale.Caption := IntToStr(FSettings.MapScale) + 'x';
  if FSettings.FrameLimit = 0 then FFrames.Caption := T('None', 'Keine')
  else FFrames.Caption := IntToStr(FSettings.FrameLimit);
  FVSync.Checked := FSettings.VSync;
  FFixes.Checked := FSettings.Fixes;
  FIntro.Checked := FSettings.SkipIntro;
end;

procedure TMainForm.Fail(const Text: string);
begin
  MessageBox(Handle, PChar(Text), 'Holiday Island', MB_OK or MB_ICONWARNING);
end;

procedure TMainForm.Launch(const Folder: string; Build: TBuild; Mode: TMode; const Address, Guest: string);
const
  { 16-bit programs need a 32-bit Windows. }
  ERROR_EXE_MACHINE_TYPE_MISMATCH = 216;
var
  Startup: TStartupInfo;
  Process: TProcessInformation;
  Command, Text: string;
  Error: DWORD;
  Settings: TSettings;
begin
  Save;
  PrepareFolder(Folder);
  Settings := FSettings;
  GameLanguage(Folder, Build, Settings.German);
  Command := '"' + WithSlash(Folder) + Builds[Build].FileName + '" ' + Arguments(Settings, Build, Mode, Address, Guest);
  FillChar(Startup, SizeOf(Startup), 0);
  Startup.cb := SizeOf(Startup);
  if not CreateProcess(nil, PChar(Command), nil, nil, False, CREATE_DEFAULT_ERROR_MODE, nil, PChar(Folder), Startup, Process) then
  begin
    Error := GetLastError;
    Text := SysErrorMessage(Error);
    if not Builds[Build].Win32 and (Error in [ERROR_BAD_EXE_FORMAT, ERROR_EXE_MACHINE_TYPE_MISMATCH]) then
      Text := T('This Windows cannot run 16-bit programs. Choose a 32-bit version, or install one from this folder.',
        'Dieses Windows kann keine 16-Bit-Programme starten. W'#228'hlen Sie eine 32-Bit-Version oder installieren Sie ' +
        'eine aus diesem Ordner.');
    raise Exception.Create(Builds[Build].FileName + ': ' + Text);
  end;
  CloseHandle(Process.hThread);
  FGame := Process.hProcess;
  FMode := Mode;
  FOpened := False;
  Refresh_;
  RefreshLobby(nil);
  ShowWindow(Handle, SW_MINIMIZE);
end;

procedure TMainForm.GameOver;
var
  Code: DWORD;
  Text: string;
begin
  GetExitCodeProcess(FGame, Code);
  CloseHandle(FGame);
  FGame := 0;
  if FMode <> gmSolo then FLobby.GameEnded;
  ShowWindow(Handle, SW_RESTORE);
  Text := '';
  if Code <> 0 then Text := Format(T('The game ended with error %d.', 'Das Spiel endete mit Fehler %d.'), [Code]);
  if (FMode <> gmSolo) and (Text <> '') then
    if FLobby.State = lsBrowsing then FFindText := Text else Note(Text);
  Refresh_;
  RefreshLobby(nil);
  if (FMode = gmSolo) and (Text <> '') then FPlayNote.Caption := Text;
end;

procedure TMainForm.Tick(Sender: TObject);
begin
  Inc(FTicks);
  FLobby.Tick;
  FTunnel.Tick;
  { A running game keeps its connection when the lobby closes. }
  if (FTunnel.State <> tsOff) and (FLobby.State = lsBrowsing) and (FGame = 0) and not FDialing then FTunnel.Stop;
  if FGame = 0 then Exit;
  if WaitForSingleObject(FGame, 0) = WAIT_OBJECT_0 then GameOver
  else if (FMode = gmHost) and not FOpened and (FTicks mod TicksPerSecond = 0) and IsListening(GamePort) then
  begin
    FOpened := True;
    FLobby.GameOpened;
  end;
end;

procedure TMainForm.PlayClick(Sender: TObject);
var
  Build: TBuild;
begin
  if FSettings.Folder = '' then
  begin
    ShowPage(pgInstall);
    Exit;
  end;
  Build := SoloBuild;
  try
    Launch(FSettings.Folder, Build, gmSolo, '');
  except
    on E: Exception do
    begin
      Fail(E.Message);
      if not HasBuild(FSettings.Folder, Build) then
      begin
        { Deleted since the list was made. }
        Scan;
        Refresh_;
        RefreshLobby(nil);
      end
      else if not Builds[Build].Win32 and not HasBuild(FSettings.Folder, gbHD32) and AddSource(FSettings.Folder) then
        ShowPage(pgInstall);
    end;
  end;
end;

procedure TMainForm.FolderClick(Sender: TObject);
var
  Items: array of string;
  I: Integer;
begin
  Scan;
  Refresh_;
  SetLength(Items, FFolders.Count + 1);
  for I := 0 to FFolders.Count - 1 do
    Items[I] := ShortPath(FFolders[I]) + '  -  ' + DataTitle(GameData(FFolders[I]));
  Items[FFolders.Count] := T('Add a folder...', 'Ordner hinzuf'#252'gen...');
  Offer(FFolderDrop, Items, FFolders.IndexOf(FSettings.Folder), FolderChosen);
end;

procedure TMainForm.FolderChosen(Index: Integer);
var
  Folder: string;
  I, Known, Chosen: Integer;
begin
  if Index < FFolders.Count then FSettings.Folder := FFolders[Index]
  else
  begin
    if not PickFolder(T('Folder with an installed game', 'Ordner mit einem installierten Spiel'), Folder) then Exit;
    Folder := ExcludeTrailingPathDelimiter(Folder);
    Known := FFolders.IndexOf(Folder);
    if Known < 0 then
    begin
      if FAdded.IndexOf(Folder) < 0 then FAdded.Add(Folder);
      Scan;
      { The game itself, or the first one in a subfolder. }
      Known := FFolders.IndexOf(Folder);
      for I := FFolders.Count - 1 downto 0 do
        if (FFolders.IndexOf(Folder) < 0) and (CompareText(Copy(FFolders[I], 1, Length(Folder) + 1), Folder + '\') = 0) then
          Known := I;
    end;
    if Known < 0 then
    begin
      Chosen := FAdded.IndexOf(Folder);
      if Chosen >= 0 then FAdded.Delete(Chosen);
      { Perhaps a CD or its copy. }
      if AddSource(Folder) then ShowPage(pgInstall);
      Exit;
    end;
    FSettings.Folder := FFolders[Known];
    UpdateGames;
  end;
  Refresh_;
  RefreshLobby(nil);
end;

procedure TMainForm.BuildClick(Sender: TObject);
var
  Items: array of string;
  Build: TBuild;
  Selected: Integer;
begin
  Selected := -1;
  for Build := Low(TBuild) to High(TBuild) do
    if HasBuild(FSettings.Folder, Build) then
    begin
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)] := BuildTitle(FSettings.Folder, Build);
      if Build = SoloBuild then Selected := High(Items);
    end;
  if Length(Items) > 0 then Offer(FBuildDrop, Items, Selected, BuildChosen);
end;

procedure TMainForm.BuildChosen(Index: Integer);
var
  Build: TBuild;
begin
  for Build := Low(TBuild) to High(TBuild) do
    if HasBuild(FSettings.Folder, Build) then
    begin
      if Index = 0 then FSettings.Build := Build;
      Dec(Index);
    end;
  Refresh_;
end;

procedure TMainForm.LanguageClick(Sender: TObject);
begin
  if FInstalling or (FSettings.German = (TFlat(Sender).Tag = 1)) then Exit;
  FSettings.German := not FSettings.German;
  GermanMessages := FSettings.German;
  FFindText := '';
  { The clicked button is about to be replaced. }
  PostMessage(Handle, WM_REBUILD, 0, 0);
end;

procedure TMainForm.NameChange(Sender: TObject);
begin
  FSettings.PlayerName := CleanText(FName.Text, MaxName);
end;

procedure TMainForm.AddressChange(Sender: TObject);
begin
  FSettings.HostAddress := Trim(FAddress.Text);
end;

procedure TMainForm.AddressKey(Sender: TObject; var Key: Char);
begin
  if Key <> #13 then Exit;
  Key := #0;
  if FJoinAddress.Enabled and (FLobby.State = lsBrowsing) then AddressClick(nil);
end;

procedure TMainForm.RefreshLobby(Sender: TObject);
var
  I, Selected: Integer;
  Line, Address, Folder: string;
  Addresses: TStringList;
  Hosting, Browsing, Free, Inviting, Internet: Boolean;

  function Player(const Name: string; Ready: Boolean): string;
  begin
    Result := Name;
    if Ready then Result := Result + '  -  ' + T('ready', 'bereit');
  end;

begin
  Browsing := FLobby.State in [lsBrowsing, lsJoining];
  Hosting := FLobby.State = lsHosting;
  FFind.Visible := Browsing;
  FRoom.Visible := not Browsing;
  if Browsing then
  begin
    FInternet.Checked := FSettings.Internet;
    FInternet.Enabled := (FLobby.State = lsBrowsing) and not FDialing and not FInstalling;
    for Internet := False to True do
    begin
      FSides[Internet].Visible := Internet = FSettings.Internet;
      FLists[Internet].Visible := Internet = FSettings.Internet;
    end;
    Address := '';
    if FGames.ItemIndex >= 0 then
    begin
      Address := FGames.Items[FGames.ItemIndex];
      Address := Copy(Address, LastDelimiter(' ', Address) + 1, MaxInt);
    end;
    Selected := -1;
    FGames.Items.BeginUpdate;
    FGames.Items.Clear;
    for I := 0 to High(FLobby.Found) do
    begin
      Line := FLobby.Found[I].Name;
      if FLobby.Found[I].Full then Line := Line + T(' (full)', ' (voll)');
      FGames.Items.Add(Line + '   ' + FLobby.Found[I].Address);
      if FLobby.Found[I].Address = Address then Selected := I;
    end;
    FGames.ItemIndex := Selected;
    FGames.Items.EndUpdate;
    Folder := LanFolder;
    if FSettingUp then { DownloadProgress writes here }
    else if FDialing or (FLobby.State = lsJoining) and FSettings.Internet then
      FFindNote.Caption := T('Connecting over the internet...', 'Verbinde '#252'ber das Internet...')
    else if FLobby.State = lsJoining then FFindNote.Caption := T('Connecting to ', 'Verbinde mit ') + FLobby.Address + '...'
    else if FFindText <> '' then FFindNote.Caption := FFindText
    else if Folder = '' then
      FFindNote.Caption := T('First install the game on the Install page. A CD or the free assets will do.',
        'Installieren Sie zuerst das Spiel unter Installieren. Eine CD oder die freien Daten gen'#252'gen.')
    else if (Length(FLobby.Found) = 0) and not FSettings.Internet then
      FFindNote.Caption := T('Searching all networks of this computer. A lobby is missing? The firewall of its host must allow ' +
        'the launcher and the game.', 'Alle Netzwerke dieses Computers werden durchsucht. Fehlt eine Lobby? Die Firewall ' +
        'ihres Gastgebers muss den Launcher und das Spiel zulassen.')
    else FFindNote.Caption := '';
    if Folder <> '' then FLanGame.Caption := ShortPath(Folder) + '  -  ' + DataTitle(GameData(Folder))
    else FLanGame.Caption := T('None yet', 'Noch keins');
    Free := (Folder <> '') and (FGame = 0) and not FInstalling and not FDialing;
    FCreateGame.Enabled := Free and (FLobby.State = lsBrowsing);
    FLanGame.Enabled := (FLobby.State = lsBrowsing) and (FGame = 0) and not FInstalling and not FDialing;
    FJoinAddress.Enabled := Free;
    if FLobby.State = lsJoining then FJoinAddress.Caption := T('Cancel', 'Abbrechen')
    else FJoinAddress.Caption := T('Join', 'Beitreten');
    FJoinCode.Enabled := Free or FDialing or FSettingUp;
    if FDialing or FSettingUp or (FLobby.State = lsJoining) then FJoinCode.Caption := T('Cancel', 'Abbrechen')
    else FJoinCode.Caption := T('Join', 'Beitreten');
    GameSelect(nil);
    Exit;
  end;
  if Hosting then
  begin
    FHostLine.Caption := '1   ' + Player(FSettings.PlayerName, True);
    if FLobby.HasPeer then FGuestLine.Caption := '2   ' + Player(FLobby.PeerName, FLobby.Ready)
    else FGuestLine.Caption := '2   ' + T('waiting for a player...', 'warte auf einen Spieler...');
  end
  else
  begin
    FHostLine.Caption := '1   ' + Player(FLobby.PeerName, True);
    FGuestLine.Caption := '2   ' + Player(FSettings.PlayerName, FLobby.Ready);
  end;
  FSend.Enabled := FLobby.HasPeer;
  Inviting := Hosting and (FTunnel.State <> tsOff) and not FLobby.HasPeer;
  FCopy.Visible := Inviting;
  FCopy.Enabled := FTunnel.State = tsOpen;
  FStart.Visible := Hosting and not Inviting;
  FStart.Enabled := FLobby.CanStart and (FGame = 0);
  FReadyButton.Visible := not Hosting;
  FReadyButton.Enabled := FLobby.SameGame and (FGame = 0);
  if FLobby.Ready then FReadyButton.Caption := T('I am not ready', 'Ich bin nicht bereit')
  else FReadyButton.Caption := T('I am ready', 'Ich bin bereit');
  if FLobby.HasPeer and not FLobby.SameGame then
    FRoomNote.Caption := T('The two games have different LAN versions and cannot play together. Get the same release on both ' +
      'computers and start it once.', 'Die beiden Spiele haben verschiedene LAN-Versionen und k'#246'nnen nicht zusammen ' +
      'spielen. Laden Sie auf beiden Computern dieselbe Version und starten Sie sie einmal.')
  else if FLobby.HostStarted and Hosting then
    FRoomNote.Caption := T('Choose 2 players or load a LAN game. When the map opens, the other player joins: select Allow Guest.',
      'W'#228'hlen Sie 2 Spieler oder laden Sie ein LAN-Spiel. '#214'ffnet sich die Karte, tritt der andere Spieler bei: ' +
      'w'#228'hlen Sie Gast zulassen.')
  else if FLobby.HostStarted then
    FRoomNote.Caption := T('The host is setting up the island. Your game starts by itself once you are ready.',
      'Der Gastgeber bereitet die Insel vor. Ihr Spiel startet von selbst, sobald Sie bereit sind.')
  else if FLobby.CanStart then
    FRoomNote.Caption := T('Both players are ready. Start the game.', 'Beide Spieler sind bereit. Starten Sie das Spiel.')
  else if Hosting and FLobby.HasPeer then
    FRoomNote.Caption := T('You can start the game once the other player is ready.',
      'Sie k'#246'nnen das Spiel starten, sobald der andere Spieler bereit ist.')
  else if Inviting and (FTunnel.State = tsStarting) then
    FRoomNote.Caption := T('Getting an invite code...', 'Einladungscode wird erstellt...')
  else if Inviting and (FTunnel.State = tsFailed) then
    FRoomNote.Caption := FTunnel.Error + #13#10 + T('Leave the lobby and open a new one.',
      'Verlassen Sie die Lobby und '#246'ffnen Sie eine neue.')
  else if Inviting then
  begin
    if FCopied then Line := T('Copied. ', 'Kopiert. ') else Line := '';
    FRoomNote.Caption := Line + T('Send the invite code to the other player privately: whoever has it can enter. It works until ' +
      'you leave the lobby.', 'Schicken Sie den Einladungscode dem anderen Spieler privat: Wer ihn hat, kann beitreten. ' +
      'Er gilt, bis Sie die Lobby verlassen.');
  end
  else if Hosting then
  begin
    Addresses := TStringList.Create;
    try
      LocalAddresses(Addresses);
      Line := '';
      for I := 0 to Addresses.Count - 1 do
        if I < 4 then
        begin
          if I > 0 then Line := Line + ', ';
          Line := Line + Addresses[I];
        end;
    finally
      Addresses.Free;
    end;
    if Line = '' then Line := T('none, this computer has no network', 'keine, dieser Computer hat kein Netzwerk');
    FRoomNote.Caption := T('Others on this network see the lobby in their list. Your address: ',
      'Andere in diesem Netzwerk sehen die Lobby in ihrer Liste. Ihre Adresse: ') + Line;
  end
  else if FLobby.Ready then
    FRoomNote.Caption := T('Waiting for the host to start the game.', 'Warte darauf, dass der Gastgeber das Spiel startet.')
  else FRoomNote.Caption := T('The host can start once you are ready.', 'Der Gastgeber kann starten, sobald Sie bereit sind.');
end;

function TMainForm.LobbyReady: Boolean;
begin
  FLanFolder := LanFolder;
  FFindText := '';
  if FSettings.PlayerName = '' then FFindText := T('Enter your name.', 'Geben Sie Ihren Namen ein.');
  Result := (FLanFolder <> '') and (FFindText = '');
  FChatLines.Clear;
  FChat.Items.Clear;
  RefreshLobby(nil);
end;

procedure TMainForm.CreateClick(Sender: TObject);
var
  Address: string;
begin
  if not LobbyReady or FSettings.Internet and not SetUpTunnel then Exit;
  FCopied := False;
  Address := '';
  try
    if FSettings.Internet then
    begin
      Address := Loopback; { only through the tunnel }
      FTunnel.Serve;
    end;
    FLobby.Host(FSettings.PlayerName, LanProtocol(WithSlash(FLanFolder) + Builds[gbHD32].FileName), Address);
  except
    on E: Exception do
    begin
      FFindText := E.Message;
      RefreshLobby(nil);
    end;
  end;
end;

procedure TMainForm.JoinHost(const Address: string; Patience: DWORD);
begin
  if not LobbyReady then Exit;
  try
    FLobby.Join(Address, FSettings.PlayerName, LanProtocol(WithSlash(FLanFolder) + Builds[gbHD32].FileName), Patience);
  except
    on E: Exception do
    begin
      FFindText := E.Message;
      RefreshLobby(nil);
    end;
  end;
end;

procedure TMainForm.GameSelect(Sender: TObject);
begin
  FJoinGame.Enabled := FCreateGame.Enabled and (FGames.ItemIndex >= 0) and (FGames.ItemIndex <= High(FLobby.Found)) and
    not FLobby.Found[FGames.ItemIndex].Full;
end;

procedure TMainForm.JoinClick(Sender: TObject);
begin
  GameSelect(nil);
  if FJoinGame.Enabled then JoinHost(FLobby.Found[FGames.ItemIndex].Address);
end;

procedure TMainForm.AddressClick(Sender: TObject);
begin
  if FLobby.State = lsJoining then
  begin
    FFindText := '';
    FLobby.Leave;
  end
  else if IsAddress(FSettings.HostAddress) then JoinHost(FSettings.HostAddress)
  else
  begin
    FFindText := T('Enter an address such as 192.168.1.20.', 'Geben Sie eine Adresse wie 192.168.1.20 ein.');
    RefreshLobby(nil);
  end;
end;

procedure TMainForm.InternetClick(Sender: TObject);
begin
  FSettings.Internet := not FSettings.Internet;
  FLobby.Searching := not FSettings.Internet;
  FFindText := '';
  RefreshLobby(nil);
end;

procedure TMainForm.CodeChange(Sender: TObject);
begin
  FInvite := FCode.Text;
end;

{ Pasting then replaces the code of an earlier lobby. }
procedure TMainForm.CodeSelect(Sender: TObject);
begin
  FCode.SelectAll;
end;

procedure TMainForm.CodeKey(Sender: TObject; var Key: Char);
begin
  if Key <> #13 then Exit;
  Key := #0;
  if FJoinCode.Enabled and (FLobby.State = lsBrowsing) and not FDialing and not FSettingUp then CodeClick(nil);
end;

procedure TMainForm.CodeClick(Sender: TObject);
begin
  if FSettingUp then
  begin
    FStop := True;
    Exit;
  end;
  if FDialing or (FLobby.State = lsJoining) then
  begin
    FDialing := False;
    FFindText := '';
    FLobby.Leave;
    FTunnel.Stop;
  end
  else if InviteCode(FInvite) = '' then
    FFindText := T('Paste the whole invite code. It starts with tc.',
      'F'#252'gen Sie den ganzen Einladungscode ein. Er beginnt mit tc.')
  else if LobbyReady and SetUpTunnel then
  try
    FDialing := True;
    FTunnel.Connect(FInvite);
  except
    on E: Exception do
    begin
      FDialing := False;
      FFindText := E.Message;
    end;
  end;
  RefreshLobby(nil);
end;

procedure TMainForm.CopyClick(Sender: TObject);
begin
  try
    FTunnel.CopyCode;
    FCopied := True;
  except
    { Another program holds the clipboard. }
    on E: Exception do Fail(E.Message);
  end;
  RefreshLobby(nil);
end;

{ False if there is no tailcat after this; FFindText then says why. }
function TMainForm.SetUpTunnel: Boolean;
begin
  Result := FTunnel.Installed;
  if Result or FInstalling then Exit;
  FInstalling := True;
  FSettingUp := True;
  FStop := False;
  FLoading := 'tailcat';
  RefreshInstall;
  Refresh_;
  RefreshLobby(nil);
  try
    try
      FTunnel.Install(DownloadProgress);
      Result := not FClosing;
    finally
      FInstalling := False;
      FSettingUp := False;
    end;
  except
    on EAbort do FFindText := T('Download cancelled.', 'Download abgebrochen.');
    on E: Exception do FFindText := E.Message;
  end;
  Refresh_;
  RefreshInstall;
  RefreshLobby(nil);
  if FClosing then PostMessage(Handle, WM_CLOSE, 0, 0);
end;

procedure TMainForm.TunnelChange(Sender: TObject);
begin
  if FDialing and (FTunnel.State in [tsOpen, tsFailed]) then
  begin
    FDialing := False;
    if FTunnel.State = tsOpen then JoinHost(Loopback, InternetPatience) else FFindText := FTunnel.Error;
  end
  else if (FTunnel.State = tsFailed) and (FLobby.State <> lsBrowsing) then Note(FTunnel.Error);
  RefreshLobby(nil);
end;

procedure TMainForm.ReadyClick(Sender: TObject);
begin
  FLobby.SetReady(not FLobby.Ready);
end;

procedure TMainForm.StartClick(Sender: TObject);
var
  Address: string;
begin
  if not FLobby.CanStart then Exit;
  try
    if IsListening(GamePort) then
      raise Exception.CreateFmt(T('TCP port %d is in use. Close the other game first.',
        'TCP-Port %d ist belegt. Schlie'#223'en Sie zuerst das andere Spiel.'), [GamePort]);
    Address := '';
    if FTunnel.State <> tsOff then Address := Loopback;
    Launch(FLanFolder, gbHD32, gmHost, Address, FLobby.PeerAddress);
    FLobby.GameStarted;
  except
    on E: Exception do Fail(E.Message);
  end;
end;

procedure TMainForm.LeaveClick(Sender: TObject);
begin
  FFindText := '';
  FLobby.Leave;
end;

procedure TMainForm.Note(const Text: string);
var
  Rest: string;
  Fits, Space: Integer;
begin
  { The list has no word wrap. }
  Rest := Text;
  FChat.Canvas.Font := FChat.Font;
  repeat
    if FChatLines.Count > 500 then
    begin
      FChatLines.Delete(0);
      FChat.Items.Delete(0);
    end;
    Fits := Length(Rest);
    while (Fits > 1) and (FChat.Canvas.TextWidth(Copy(Rest, 1, Fits)) > FChat.ClientWidth - 12) do Dec(Fits);
    Space := LastDelimiter(' ', Copy(Rest, 1, Fits));
    if (Fits < Length(Rest)) and (Space > 1) then Fits := Space;
    FChatLines.Add(Copy(Rest, 1, Fits));
    FChat.Items.Add(Copy(Rest, 1, Fits));
    Delete(Rest, 1, Fits);
  until Rest = '';
  FChat.TopIndex := FChat.Items.Count - 1;
end;

procedure TMainForm.LobbyChat(const Text: string);
begin
  Note(FLobby.PeerName + ': ' + Text);
end;

procedure TMainForm.SayKey(Sender: TObject; var Key: Char);
begin
  if Key <> #13 then Exit;
  Key := #0;
  SayClick(nil);
end;

procedure TMainForm.SayClick(Sender: TObject);
begin
  if not FLobby.HasPeer or (CleanText(FSay.Text, MaxChat) = '') then Exit;
  FLobby.Say(FSay.Text);
  Note(FSettings.PlayerName + ': ' + CleanText(FSay.Text, MaxChat));
  FSay.Text := '';
end;

procedure TMainForm.LobbyLeft(const Text: string);
begin
  if FLobby.State = lsHosting then Note(T('The other player: ', 'Der andere Spieler: ') + Text)
  else
  begin
    FFindText := T('Lobby closed: ', 'Lobby geschlossen: ') + Text;
    if FTunnel.State <> tsOff then
      FFindText := FFindText + T('. An invite code works only while its lobby is open.',
        '. Ein Einladungscode gilt nur, solange die Lobby offen ist.');
    RefreshLobby(nil);
  end;
end;

procedure TMainForm.LobbyLaunch(Sender: TObject);
begin
  if FGame <> 0 then Exit;
  try
    Launch(FLanFolder, gbHD32, gmJoin, FLobby.Address);
  except
    on E: Exception do Fail(E.Message);
  end;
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
  Items[High(Items)] := T('Other...', 'Andere...');
  Offer(FSize, Items, Selected, SizeChosen);
end;

procedure TMainForm.SizeChosen(Index: Integer);
var
  Text: string;
  Width, Height: Integer;
begin
  if Index = 0 then
  begin
    FSettings.Width := 0;
    FSettings.Height := 0;
  end
  else
  begin
    if Index <= High(Sizes) then Text := Sizes[Index]
    else
    begin
      Text := '1600x900';
      if FSettings.Width > 0 then Text := Format('%dx%d', [FSettings.Width, FSettings.Height]);
      if not InputQuery('Holiday Island', T('Width x height, from 640x480:', 'Breite x H'#246'he, ab 640x480:'), Text) then Exit;
    end;
    if not ParseSize(Text, Width, Height) then
    begin
      Fail(T('Enter a size such as 1280x720, up to 8192 pixels per side.',
        'Geben Sie eine Gr'#246#223'e wie 1280x720 ein, h'#246'chstens 8192 Pixel je Seite.'));
      Exit;
    end;
    FSettings.Width := Width;
    FSettings.Height := Height;
  end;
  Refresh_;
end;

procedure TMainForm.ScaleClick(Sender: TObject);
begin
  if TFlat(Sender).Tag = 0 then
    Offer(FScale, ['1x', T('2x (from 1280 x 960)', '2x (ab 1280 x 960)')], FSettings.Scale - 1, ScaleChosen)
  else Offer(FMapScale, ['1x', '2x'], FSettings.MapScale - 1, MapScaleChosen);
end;

procedure TMainForm.ScaleChosen(Index: Integer);
begin
  FSettings.Scale := Index + 1;
  Refresh_;
end;

procedure TMainForm.MapScaleChosen(Index: Integer);
begin
  FSettings.MapScale := Index + 1;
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
  Refresh_;
end;

procedure TMainForm.CheckClick(Sender: TObject);
begin
  case TFlat(Sender).Tag of
    0: FSettings.VSync := not FSettings.VSync;
    1: FSettings.Fixes := not FSettings.Fixes;
    2: FSettings.SkipIntro := not FSettings.SkipIntro;
  end;
  Refresh_;
end;

{ Copying and downloading start right away; Update would leave out the controls. }
procedure TMainForm.Redraw;
begin
  RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_ALLCHILDREN or RDW_UPDATENOW);
end;

procedure TMainForm.RefreshInstall;
var
  Kind: TSourceKind;
  Asset: TAssetType;
  HasFree, Original, Possible: Boolean;
  Problem: string;
  I: Integer;
begin
  HasFree := FInstaller.SourcePath(skFree) <> '';
  if not HasOriginal then FOriginal := []
  else if not HasFree then FOriginal := AllAssets;
  for Kind := Low(TSourceKind) to High(TSourceKind) do
  begin
    if FInstaller.SourcePath(Kind) <> '' then
    begin
      ShowPath(FSourceLines[Kind], ShortPath(FInstaller.SourcePath(Kind)));
      FSourceLines[Kind].Font.Color := clText;
      FSourceButtons[Kind].Caption := T('Remove', 'Entfernen');
    end
    else
    begin
      if FSearching then FSourceLines[Kind].Caption := T('searching...', 'wird gesucht...')
      else FSourceLines[Kind].Caption := T('not added', 'nicht hinzugef'#252'gt');
      FSourceLines[Kind].Font.Color := clMuted;
      if Kind = skFree then FSourceButtons[Kind].Caption := T('Download', 'Herunterladen')
      else FSourceButtons[Kind].Caption := T('Find on archive.org', 'archive.org '#246'ffnen');
    end;
    { The search could find a source again that is removed before its end. }
    FSourceButtons[Kind].Enabled := not FInstalling and not (FSearching and (FInstaller.SourcePath(Kind) <> ''));
  end;
  for I := Low(FAdders) to High(FAdders) do FAdders[I].Enabled := not FInstalling;
  for Original := False to True do
  begin
    if Original then Possible := HasOriginal else Possible := HasFree;
    for Asset := Low(TAssetType) to High(TAssetType) do
    begin
      FAssets[Asset, Original].Enabled := Possible and not FInstalling;
      FAssets[Asset, Original].Checked := Possible and ((Asset in FOriginal) = Original);
    end;
    FAll[Original].Enabled := Possible and not FInstalling;
    if Original then FAll[Original].Checked := Possible and (FOriginal = AllAssets)
    else FAll[Original].Checked := Possible and (FOriginal = []);
  end;
  FInstallButton.Visible := not FInstalling;
  FCancel.Visible := FInstalling;
  FProgress.Visible := FInstalling;
  FWelcome.Visible := (FFolders.Count = 0) and not (HasOriginal or HasFree or FInstalling or FOptions);
  if FInstalling then Exit;
  ShowPath(FTargetLine, ShortPath(Target));
  FInstallButton.Enabled := False;
  if not HasOriginal and not HasFree then
  begin
    FStatus := T('Add a CD, an ISO image or the free assets first.',
      'F'#252'gen Sie zuerst eine CD, ein ISO-Abbild oder die freien Daten hinzu.');
    FInstallNote.Caption := FStatus;
    Exit;
  end;
  Problem := FInstaller.Problem(FHome, FOriginal);
  if (Problem = '') and (DirectoryExists(Target) or FileExists(Target)) then
    Problem := T('The target folder exists. Choose a new one.', 'Der Zielordner ist vorhanden. W'#228'hlen Sie einen neuen.');
  FInstallButton.Enabled := Problem = '';
  if Problem <> '' then FStatus := Problem
  else FStatus := T('Languages: ', 'Sprachen: ') + FInstaller.Languages(FOriginal) +
    T('. For one or two players.', '. F'#252'r einen oder zwei Spieler.');
  FInstallNote.Caption := FStatus;
end;

function Downloads: string;
begin
  Result := GetEnvironmentVariable('USERPROFILE') + '\Downloads';
end;

{ Fills the source lines without being asked: from the last session, images beside the launcher and its games and in
  Downloads, the installed games and CD drives. }
procedure TMainForm.FindSources(var Msg: TMessage);
var
  I: Integer;
  Drive: Char;

  procedure AddImages(const Folder: string);
  var
    Search: TSearchRec;
    Extension: string;
  begin
    if FindFirst(Folder + '*', 0, Search) <> 0 then Exit;
    repeat
      Extension := '|' + LowerCase(ExtractFileExt(Search.Name)) + '|';
      if Pos(Extension, '|.iso|.mdf|.img|.bin|') > 0 then FCandidates.Add(Folder + Search.Name);
    until FindNext(Search) <> 0;
    SysUtils.FindClose(Search);
  end;

begin
  FPreferOriginal := not HasOriginal and (FInstaller.SourcePath(skFree) = '');
  for I := Low(FSettings.Sources) to High(FSettings.Sources) do
    if FSettings.Sources[I] <> '' then FCandidates.Add(FSettings.Sources[I]);
  AddImages(FHome + 'play\');
  AddImages(FHome);
  AddImages(FBase);
  AddImages(Downloads + '\');
  for I := 0 to FFolders.Count - 1 do FCandidates.Add(FFolders[I]);
  for Drive := 'A' to 'Z' do
    if GetDriveType(PChar(Drive + ':\')) = DRIVE_CDROM then FCandidates.Add(Drive + ':\');
  Application.OnIdle := TrySource;
end;

{ One at a time while there is nothing else to do: on a slow disk or a CD the window still answers. }
procedure TMainForm.TrySource(Sender: TObject; var Done: Boolean);
var
  Had: Boolean;
  Count: Integer;
  Note: string;
begin
  if FInstalling or not FSearching then Exit;
  Had := HasOriginal;
  Count := FInstaller.Count;
  if FCandidates.Count > 0 then
  begin
    FInstaller.Offer(FCandidates[0]);
    FCandidates.Delete(0);
  end;
  if FPreferOriginal and not Had and HasOriginal then FOriginal := AllAssets;
  FSearching := (FCandidates.Count > 0) and not FInstaller.Complete;
  Done := not FSearching;
  if not Done and (FInstaller.Count = Count) then Exit;
  Note := '';
  if (FInstaller.Count = Count) and (FInstallNote.Caption <> FStatus) then Note := FInstallNote.Caption;
  RefreshInstall;
  { A hint or an error outlasts the search. }
  if Note <> '' then FInstallNote.Caption := Note;
end;

function TMainForm.HasOriginal: Boolean;
begin
  Result := (FInstaller.SourcePath(skGerman) <> '') or (FInstaller.SourcePath(skEnglish) <> '');
end;

function TMainForm.AddSource(const Path: string): Boolean;
var
  Kind: TSourceKind;
  HadOriginal: Boolean;
begin
  Result := False;
  HadOriginal := HasOriginal;
  Screen.Cursor := crHourGlass;
  try
    try
      Kind := FInstaller.Add(Path);
      { Who adds the first CD wants to use it. }
      if (Kind <> skFree) and not HadOriginal then FOriginal := AllAssets;
      Result := True;
    finally
      Screen.Cursor := crDefault;
    end;
  except
    on E: Exception do Fail(E.Message);
  end;
  RefreshInstall;
end;

{ The first source answers the welcome page's question; later ones only join the list. }
procedure TMainForm.AddFirst(const Path: string);
var
  First: Boolean;
begin
  First := FWelcome.Visible;
  if AddSource(Path) and First then InstallClick(nil);
end;

procedure TMainForm.OptionsClick(Sender: TObject);
begin
  FOptions := True;
  RefreshInstall;
end;

procedure TMainForm.SourceButtonClick(Sender: TObject);
var
  Kind: TSourceKind;
begin
  if FInstalling then Exit;
  Kind := TSourceKind(TFlat(Sender).Tag);
  if FInstaller.SourcePath(Kind) <> '' then
  begin
    FInstaller.Remove(Kind);
    FOptions := True;
    RefreshInstall;
  end
  else if Kind = skFree then DownloadClick(Sender)
  else ArchiveChosen(Ord(Kind));
end;

procedure TMainForm.ArchiveClick(Sender: TObject);
begin
  Offer(TFlat(Sender), [T('German CD', 'Deutsche CD'), T('English CD', 'Englische CD')], -1, ArchiveChosen);
end;

procedure TMainForm.ArchiveChosen(Index: Integer);
const
  Pages: array[0..1] of string = ('Holiday_Island_1996_Bomico_DE', 'holiday_island_iso_eng'); { as in TSourceKind }
var
  Url: string;
begin
  Url := 'https://archive.org/details/' + Pages[Index];
  if ShellExecute(Handle, 'open', PChar(Url), nil, nil, SW_SHOWNORMAL) <= 32 then
    Fail(T('Open this page in your browser: ', #214'ffnen Sie diese Seite in Ihrem Browser: ') + Url);
  FInstallNote.Caption := T('Download the ISO image from the page in your browser, then add it here with ISO image.',
    'Laden Sie das ISO-Abbild von der Seite in Ihrem Browser und f'#252'gen Sie es hier mit ISO-Abbild hinzu.');
  FWelcomeNote.Caption := T('Download the ISO image from the page in your browser, then select Choose the ISO image.',
    'Laden Sie das ISO-Abbild von der Seite in Ihrem Browser und w'#228'hlen Sie dann ISO-Abbild w'#228'hlen.');
end;

function TMainForm.DownloadProgress(Done, Total: Int64): Boolean;
const
  MB = 1024 * 1024;
begin
  if Total > 0 then
  begin
    FProgress.Percent := Done * 100 div Total;
    FInstallNote.Caption := Format(T('Downloading %s: %d of %d MB', '%s: %d von %d MB geladen'),
      [FLoading, Done div MB, Total div MB]);
  end
  else FInstallNote.Caption := Format(T('Downloading %s: %d MB', '%s: %d MB geladen'), [FLoading, Done div MB]);
  if FSettingUp then FFindNote.Caption := FInstallNote.Caption;
  Application.ProcessMessages;
  Result := not FStop;
end;

procedure TMainForm.DownloadClick(Sender: TObject);
var
  Image, Url, Text: string;
  First: Boolean;
begin
  if FInstalling then Exit;
  First := FWelcome.Visible;
  Image := FHome + 'play\' + FreeImage;
  Url := GetEnvironmentVariable('HOLIDAY_FREE_URL');
  if Url = '' then Url := FreeUrl;
  Text := '';
  if not IsSource(Image) then
  begin
    FInstalling := True;
    FStop := False;
    FLoading := T('the free assets', 'Freie Daten');
    RefreshInstall;
    Refresh_;
    Redraw;
    try
      try
        ForceDirectories(FHome + 'play');
        Download(Url, Image, DownloadProgress);
      finally
        FInstalling := False;
      end;
    except
      on EAbort do Text := T('Download cancelled.', 'Download abgebrochen.');
      on E: Exception do
      begin
        Text := E.Message;
        Fail(Text);
      end;
    end;
    Refresh_;
    RefreshInstall;
    RefreshLobby(nil);
  end;
  if FClosing then PostMessage(Handle, WM_CLOSE, 0, 0)
  else if Text <> '' then FInstallNote.Caption := Text
  else if AddSource(Image) and First then InstallClick(nil);
end;

procedure TMainForm.DropFiles(var Msg: TWMDropFiles);
var
  I: Integer;
  Path: array[0..MAX_PATH] of Char;
  First: Boolean;
begin
  if not FInstalling then
  begin
    First := FWelcome.Visible;
    ShowPage(pgInstall);
    for I := 0 to Integer(DragQueryFile(Msg.Drop, $FFFFFFFF, nil, 0)) - 1 do
    begin
      DragQueryFile(Msg.Drop, I, Path, SizeOf(Path));
      AddSource(Path);
    end;
    if First and not FWelcome.Visible then InstallClick(nil);
  end;
  DragFinish(Msg.Drop);
end;

procedure TMainForm.ImageClick(Sender: TObject);
var
  Dialog: TOpenDialog;
begin
  if FInstalling then Exit;
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Filter := T('CD images', 'CD-Abbilder') + ' (*.iso, *.bin, *.cue, *.img, *.ccd, *.mdf, *.mds)|' +
      '*.iso;*.bin;*.cue;*.img;*.ccd;*.mdf;*.mds';
    Dialog.Options := [ofFileMustExist, ofHideReadOnly, ofNoChangeDir];
    Dialog.InitialDir := Downloads;
    if Dialog.Execute then AddFirst(Dialog.FileName);
  finally
    Dialog.Free;
  end;
end;

procedure TMainForm.SourceClick(Sender: TObject);
var
  Folder: string;
begin
  if FInstalling then Exit;
  if PickFolder(T('CD drive, copied CD or free assets', 'CD-Laufwerk, kopierte CD oder freie Daten'), Folder) then
    AddFirst(Folder);
end;

procedure TMainForm.AssetClick(Sender: TObject);
var
  Asset: TAssetType;
begin
  Asset := TAssetType(TFlat(Sender).Tag div 2);
  if Odd(TFlat(Sender).Tag) then Include(FOriginal, Asset) else Exclude(FOriginal, Asset);
  RefreshInstall;
end;

procedure TMainForm.AllClick(Sender: TObject);
begin
  if TFlat(Sender).Tag = 1 then FOriginal := AllAssets else FOriginal := [];
  RefreshInstall;
end;

procedure TMainForm.TargetClick(Sender: TObject);
var
  Folder: string;
begin
  if FInstalling then Exit;
  Folder := Target;
  if InputQuery('Holiday Island', T('New folder for the game:', 'Neuer Ordner f'#252'r das Spiel:'), Folder) and
    (Trim(Folder) <> '') then
  begin
    Folder := Trim(Folder);
    if (ExtractFileDrive(Folder) = '') and (Folder[1] <> '\') then Folder := FHome + Folder;
    FTarget := ExcludeTrailingPathDelimiter(ExpandFileName(Folder));
  end;
  RefreshInstall;
end;

function TMainForm.InstallProgress(Percent: Integer; const FileName: string): Boolean;
begin
  FProgress.Percent := Percent;
  FInstallNote.Caption := FileName;
  Application.ProcessMessages;
  Result := not FStop;
end;

procedure TMainForm.InstallClick(Sender: TObject);
var
  Text, Into: string;
begin
  if FInstalling then Exit;
  Into := Target;
  FInstalling := True;
  FStop := False;
  RefreshInstall;
  Refresh_;
  RefreshLobby(nil);
  Redraw;
  Text := '';
  try
    try
      UnpackPrograms(FHome);
      FInstaller.Install(FHome, Into, FOriginal, InstallProgress);
      FTarget := '';
      Scan;
      if FFolders.IndexOf(Into) < 0 then FAdded.Add(Into);
      Scan;
      FSettings.Folder := Into;
    finally
      FInstalling := False;
    end;
  except
    on EAbort do Text := T('Installation cancelled.', 'Installation abgebrochen.');
    on E: Exception do
    begin
      Text := E.Message;
      Fail(Text);
    end;
  end;
  FFindText := '';
  Refresh_;
  RefreshInstall;
  RefreshLobby(nil);
  Save;
  if FClosing then PostMessage(Handle, WM_CLOSE, 0, 0)
  else if Text = '' then ShowPage(pgPlay)
  else FInstallNote.Caption := Text;
end;

procedure TMainForm.CancelClick(Sender: TObject);
begin
  FStop := True;
end;

end.
