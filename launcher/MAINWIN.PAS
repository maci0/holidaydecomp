unit MAINWIN;
{ The launcher's window. Changing the language rebuilds the pages. }

interface

uses Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, StdCtrls, ExtCtrls, Menus, ASSETS, FLAT, GAMES, LOBBY;

const
  WM_REBUILD = WM_USER + 1;

type
  TPage = (pgPlay, pgLan, pgSettings, pgInstall);
  TChosen = procedure(Index: Integer) of object;
  TMainForm = class(TForm)
  private
    FBase, FIniName: string;
    FSettings: TSettings;
    FAdded, FFolders: TStringList;
    FLobby: TLobby;
    FInstaller: TInstaller;
    FOriginal: TAssetTypes;
    FTarget: string;
    FPage: TPage;
    FTimer: TTimer;
    FTicks: Integer;
    FGame: THandle;
    FMode: TMode;
    FOpened, FInstalling, FStop: Boolean;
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
    FName, FAddress, FSay: TEdit;
    FGames, FChat: TListBox;
    FCreateGame, FJoinGame, FJoinAddress, FReadyButton, FStart: TFlat;
    FHostLine, FGuestLine, FRoomNote, FFindNote: TLabel;
    FChatLines: TStringList;
    { Settings }
    FSize, FScale, FMapScale, FFrames: TFlat;
    FVSync, FFixes, FIntro: TFlat;
    { Install }
    FSourceLines: array[TSourceKind] of TLabel;
    FAssets: array[TAssetType, Boolean] of TFlat;
    FTargetLine, FInstallNote: TLabel;
    FInstallButton, FCancel: TFlat;
    FProgress: TProgress;
    { First start: the Install page asks one question instead. }
    FWelcome: TPanel;
    FDownload: TFlat;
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
    procedure ShowPage(Page: TPage);
    procedure Refresh_;
    procedure RefreshInstall;
    procedure Redraw;
    procedure RefreshLobby(Sender: TObject);
    procedure Scan;
    procedure UnpackPrograms(const Folder: string; Existing: Boolean);
    procedure UpdateGames;
    function PickFolder(const Title: string; var Folder: string): Boolean;
    procedure Offer(Button: TFlat; const Items: array of string; Selected: Integer; Handler: TChosen);
    procedure MenuClick(Sender: TObject);
    procedure MeasureMenu(Sender: TObject; Canvas: TCanvas; var Width, Height: Integer);
    procedure DrawMenu(Sender: TObject; Canvas: TCanvas; Area: TRect; Selected: Boolean);
    function ShortPath(const Path: string): string;
    function SoloBuild: TBuild;
    function LanFolder: string;
    procedure Launch(const Folder: string; Build: TBuild; Mode: TMode; const Address: string);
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
    procedure JoinHost(const Address: string);
    procedure ReadyClick(Sender: TObject);
    procedure StartClick(Sender: TObject);
    procedure LeaveClick(Sender: TObject);
    procedure SayKey(Sender: TObject; var Key: Char);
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
    procedure InstallFirst;
    procedure OptionsClick(Sender: TObject);
    procedure ArchiveClick(Sender: TObject);
    procedure ArchiveChosen(Index: Integer);
    procedure DownloadClick(Sender: TObject);
    function DownloadProgress(Done, Total: Int64): Boolean;
    procedure DropFiles(var Msg: TWMDropFiles); message WM_DROPFILES;
    procedure AssetClick(Sender: TObject);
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

uses ActiveX, Dialogs, JPEG, ShellAPI, ShlObj, FETCH;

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
  InstallToo = 1; { WM_REBUILD }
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
  Font.Size := 10;
  Font.Color := clText;
  FBase := ExtractFilePath(ParamStr(0));
  FIniName := FBase + 'LAUNCHER.INI';
  Test := FileOpen(FIniName, fmOpenReadWrite or fmShareDenyNone);
  if Test < 0 then Test := FileCreate(FIniName);
  if Test >= 0 then FileClose(Test)
  else
  begin
    { Beside a launcher in a protected folder nothing can be saved. }
    FIniName := GetEnvironmentVariable('APPDATA') + '\Holiday Island';
    ForceDirectories(FIniName);
    FIniName := FIniName + '\LAUNCHER.INI';
  end;
  FAdded := TStringList.Create;
  FFolders := TStringList.Create;
  FChatLines := TStringList.Create;
  FInstaller := TInstaller.Create;
  FLobby := TLobby.Create;
  LoadSettings(FIniName, FSettings, FAdded);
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
  UnpackPrograms(FBase, False);
  Scan;
  UpdateGames;
  if FFolders.Count = 0 then FPage := pgInstall;
  FLobby.OnChange := RefreshLobby;
  FLobby.OnChat := LobbyChat;
  FLobby.OnLeft := LobbyLeft;
  FLobby.OnLaunch := LobbyLaunch;
  FTarget := FBase + 'play\holiday';
  BuildPages;
  { Images and folders dropped on the launcher's icon arrive as arguments. }
  if ParamCount > 0 then ShowPage(pgInstall);
  for I := 1 to ParamCount do AddSource(ParamStr(I));
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 1000 div TicksPerSecond;
  FTimer.OnTimer := Tick;
end;

destructor TMainForm.Destroy;
begin
  if FGame <> 0 then CloseHandle(FGame);
  FLobby.Free;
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
  Result := not FInstalling;
  if not Result then CancelClick(nil);
  Save;
end;

procedure TMainForm.Save;
begin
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
  if FSettings.German then Result := German else Result := English;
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
  Result.Font.Size := Size;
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
  Result := TListBox.Create(Frame);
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
    if (odFocused in State) and (Control <> FChat) and (Index < Items.Count) then Canvas.DrawFocusRect(Area);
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
  Titles[pgLan] := T('LAN game', 'LAN-Spiel');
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
  if Msg.WParam = InstallToo then InstallClick(nil);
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
  FReady := AddLabel(Page, Left_, 34, 370, '', 18, clGoldLight, True);
  FSummary := AddLabel(Page, Left_, 76, 370, '', 10, clMuted);
  FSummary.Height := 40;
  FPlay := AddFlat(Page, fkPrimary, Left_, 134, 300, 66, T('Play', 'Spielen'), PlayClick);
  FPlay.Font.Size := 16;
  FPlay.Font.Style := [fsBold];
  FPlayNote := AddLabel(Page, Left_, 220, 370, '', 10, clMuted);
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
begin
  FFind := AddPanel(Page, 0, 0, WindowWide, PageHigh);
  AddLabel(FFind, Left_, 24, 200, T('Your name', 'Ihr Name'), 10, clText, True);
  FName := AddEdit(FFind, Left_, 48, 340, MaxName, FSettings.PlayerName);
  FName.OnChange := NameChange;
  FCreateGame := AddFlat(FFind, fkPrimary, Left_, 94, 340, 46, T('Open a lobby', 'Lobby er'#246'ffnen'), CreateClick);
  FCreateGame.Font.Style := [fsBold];
  AddLabel(FFind, Left_, 160, 340, T('Or enter the host''s IPv4 address', 'Oder IPv4-Adresse des Gastgebers eingeben'), 10,
    clText, True);
  FAddress := AddEdit(FFind, Left_, 184, 200, 15, FSettings.HostAddress);
  FJoinAddress := AddFlat(FFind, fkPlain, Left_ + 208, 184, 132, 30, T('Join', 'Beitreten'), AddressClick);
  FFindNote := AddLabel(FFind, Left_, 234, 340, '', 9, clMuted);
  FFindNote.Height := 110;
  AddLabel(FFind, Middle, 24, 340, T('Lobbies on this network', 'Lobbys in diesem Netzwerk'), 10, clText, True);
  FGames := AddList(FFind, Middle, 48, 348, 240);
  FGames.OnClick := GameSelect;
  FGames.OnDblClick := JoinClick;
  FJoinGame := AddFlat(FFind, fkPlain, Middle, 298, 348, 36, T('Join the selected lobby', 'Ausgew'#228'hlter Lobby beitreten'),
    JoinClick);

  FRoom := AddPanel(Page, 0, 0, WindowWide, PageHigh);
  AddLabel(FRoom, Left_, 24, 300, T('Players', 'Spieler'), 10, clText, True);
  FHostLine := AddLabel(FRoom, Left_, 52, 340, '', 11);
  FGuestLine := AddLabel(FRoom, Left_, 82, 340, '', 11);
  FReadyButton := AddFlat(FRoom, fkPrimary, Left_, 128, 340, 46, '', ReadyClick);
  FReadyButton.Font.Style := [fsBold];
  FStart := AddFlat(FRoom, fkPrimary, Left_, 128, 340, 46, T('Start the game', 'Spiel starten'), StartClick);
  FStart.Font.Style := [fsBold];
  AddFlat(FRoom, fkPlain, Left_, 184, 340, 34, T('Leave the lobby', 'Lobby verlassen'), LeaveClick);
  FRoomNote := AddLabel(FRoom, Left_, 234, 340, '', 9, clMuted);
  FRoomNote.Height := 110;
  AddLabel(FRoom, Middle, 24, 340, 'Chat', 10, clText, True);
  FChat := AddList(FRoom, Middle, 48, 348, 240);
  FChat.Items := FChatLines;
  FSay := AddEdit(FRoom, Middle, 298, 348, MaxChat, '');
  FSay.OnKeyPress := SayKey;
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
  Names: array[TAssetType] of string;
  X, Y: Integer;
begin
  Titles[skGerman] := T('Original, German', 'Original, deutsch');
  Titles[skEnglish] := T('Original, English', 'Original, englisch');
  Titles[skFree] := T('Free assets', 'Freie Daten');
  AddFlat(Page, fkPlain, 560, 14, 100, 30, 'ISO...', ImageClick);
  AddFlat(Page, fkPlain, 668, 14, 100, 30, T('Folder...', 'Ordner...'), SourceClick);
  AddLabel(Page, Left_, 19, 520, T('Add your original CD, its ISO image, or a folder with the free assets',
    'Original-CD, ISO-Abbild oder freie Daten hinzuf'#252'gen'), 10, clText, True);
  for Kind := Low(TSourceKind) to High(TSourceKind) do
  begin
    Y := 52 + Ord(Kind) * 22;
    AddLabel(Page, Left_, Y, 140, Titles[Kind], 9, clMuted);
    FSourceLines[Kind] := AddLabel(Page, 176, Y, 592, '', 9);
    FSourceLines[Kind].WordWrap := False;
  end;
  Names[atGraphics] := T('Graphics', 'Grafik');
  Names[atMovies] := T('Movies', 'Filme');
  Names[atSound] := T('Sound effects', 'Ger'#228'usche');
  Names[atMusic] := T('Music', 'Musik');
  Names[atSpeech] := T('News speech', 'Nachrichtensprecher');
  Names[atRules] := T('Rules and texts', 'Regeln und Texte');
  for Asset := Low(TAssetType) to High(TAssetType) do
  begin
    X := Left_ + (Ord(Asset) div 3) * Half;
    Y := 130 + (Ord(Asset) mod 3) * 36;
    AddLabel(Page, X, Y + 6, 150, Names[Asset]);
    FAssets[Asset, True] := AddFlat(Page, fkChoice, X + 152, Y, 96, 30, 'Original', AssetClick, Ord(Asset) * 2 + 1);
    FAssets[Asset, False] := AddFlat(Page, fkChoice, X + 254, Y, 96, 30, T('Free', 'Frei'), AssetClick, Ord(Asset) * 2);
  end;
  AddLabel(Page, Left_, 249, 90, T('Install to', 'Ziel'), 10, clText, True);
  FTargetLine := AddLabel(Page, Left_ + 90, 249, 540, '', 10);
  FTargetLine.WordWrap := False;
  AddFlat(Page, fkPlain, 668, 244, 100, 30, T('Change...', #196'ndern...'), TargetClick);
  FInstallButton := AddFlat(Page, fkPrimary, 588, 288, 180, 46, T('Install', 'Installieren'), InstallClick);
  FInstallButton.Font.Style := [fsBold];
  FCancel := AddFlat(Page, fkPlain, 588, 288, 180, 46, T('Cancel', 'Abbrechen'), CancelClick);
  FCancel.Visible := False;
  FInstallNote := AddLabel(Page, Left_, 288, 540, '', 10, clMuted);
  FInstallNote.Height := 44;
  FProgress := TProgress.Create(Page);
  FProgress.Parent := Page;
  FProgress.SetBounds(Left_, 338, 540, 6);
  FProgress.Visible := False;
  FDownload := AddFlat(Page, fkPlain, 668, 94, 100, 26, T('Download', 'Laden'), DownloadClick);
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
  AddLabel(FWelcome, Left_, 320, 736, T('You can also drop an ISO image or a folder on this window.',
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
  if CompareText(Copy(Path, 1, Length(FBase)), FBase) = 0 then Result := Copy(Path, Length(FBase) + 1, MaxInt)
  else if CompareText(WithSlash(Path), FBase) = 0 then Result := T('This folder', 'Dieser Ordner');
end;

procedure TMainForm.Scan;
begin
  FindFolders(FBase, FAdded, FFolders);
  if FFolders.IndexOf(FSettings.Folder) < 0 then
    if FFolders.Count > 0 then FSettings.Folder := FFolders[0] else FSettings.Folder := '';
end;

{ The launcher carries the programs. Existing: only replace what Folder has. A program newer than the launcher, such as a
  fresh build, stays. }
procedure TMainForm.UnpackPrograms(const Folder: string; Existing: Boolean);
const
  Names: array[0..2] of string = ('HOLIDAY32HD.EXE', 'HOLIDAY32MP.EXE', 'WAVEMIX.DLL');
var
  I: Integer;
  Name: string;
  Program_: TResourceStream;
  Current: TMemoryStream;
begin
  for I := Low(Names) to High(Names) do
  begin
    Name := WithSlash(Folder) + Names[I];
    if FileExists(Name) then
    begin
      if FileAge(Name) > FileAge(ParamStr(0)) then Continue;
    end
    else if Existing then Continue;
    Program_ := TResourceStream.CreateFromID(HInstance, I + 1, RT_RCDATA);
    Current := TMemoryStream.Create;
    try
      try
        if FileExists(Name) then Current.LoadFromFile(Name);
        if (Current.Size <> Program_.Size) or not CompareMem(Current.Memory, Program_.Memory, Current.Size) then
          Program_.SaveToFile(Name);
      except
        { A protected folder or a running game: Install and the LAN page say what is missing. }
        on EStreamError do;
      end;
    finally
      Current.Free;
      Program_.Free;
    end;
  end;
end;

{ Both LAN players need the same program, so games installed here follow the launcher. }
procedure TMainForm.UpdateGames;
var
  I: Integer;
begin
  for I := 0 to FFolders.Count - 1 do
    if CompareText(Copy(FFolders[I], 1, Length(FBase) + 5), FBase + 'play\') = 0 then UnpackPrograms(FFolders[I], True);
end;

function TMainForm.SoloBuild: TBuild;
begin
  Result := FSettings.Build;
  if (Result <> gbLan) and HasBuild(FSettings.Folder, Result) then Exit;
  for Result := Low(TBuild) to High(TBuild) do
    if (Result <> gbLan) and HasBuild(FSettings.Folder, Result) then Exit;
  { The LAN game also plays alone. }
  Result := gbLan;
end;

function TMainForm.LanFolder: string;
var
  I: Integer;
begin
  Result := FSettings.Folder;
  if MissingPart(Result, gbLan) = '' then Exit;
  for I := 0 to FFolders.Count - 1 do
    if MissingPart(FFolders[I], gbLan) = '' then
    begin
      Result := FFolders[I];
      Exit;
    end;
  Result := '';
end;

procedure TMainForm.Refresh_;
var
  Build: TBuild;
  Missing, Display: string;
  German, HD: Boolean;
  Busy: Boolean;
begin
  Busy := FGame <> 0;
  Build := SoloBuild;
  HD := Builds[Build].HD;
  if FSettings.Width = 0 then Display := T('full desktop', 'ganzer Desktop')
  else Display := Format('%d x %d', [FSettings.Width, FSettings.Height]);
  FSize.Caption := Display;
  if FSettings.Folder = '' then
  begin
    FReady.Caption := T('No game yet', 'Noch kein Spiel');
    FSummary.Caption := T('Install it from your original CD, an ISO image or the free assets.',
      'Installieren Sie es von Ihrer Original-CD, einem ISO-Abbild oder mit den freien Daten.');
    FPlay.Caption := T('Install...', 'Installieren...');
    FPlayNote.Caption := '';
    FFolderDrop.Caption := T('Add a folder...', 'Ordner hinzuf'#252'gen...');
    FBuildDrop.Caption := '';
  end
  else
  begin
    Missing := MissingPart(FSettings.Folder, Build);
    FReady.Caption := T('Ready to play', 'Bereit');
    FSummary.Caption := Builds[Build].Title;
    if HD then FSummary.Caption := FSummary.Caption + ', ' + Display;
    FPlay.Caption := T('Play', 'Spielen');
    if Busy then
    begin
      FReady.Caption := T('The game is running', 'Das Spiel l'#228'uft');
    end
    else if Missing <> '' then
    begin
      FReady.Caption := T('Not complete', 'Unvollst'#228'ndig');
      FSummary.Caption := T('Missing: ', 'Es fehlt: ') + Missing;
    end
    else if not HasLanguage(FSettings.Folder, Build, FSettings.German) then
      FSummary.Caption := FSummary.Caption + #13#10 +
        T('This installation has no English.', 'Diese Installation hat kein Deutsch.');
    FFolderDrop.Caption := ShortPath(FSettings.Folder);
    FBuildDrop.Caption := Builds[Build].Title;
  end;
  FBuildDrop.Enabled := FSettings.Folder <> '';
  FPlay.Enabled := not Busy and not FInstalling and ((FSettings.Folder = '') or
    ((MissingPart(FSettings.Folder, Build) = '') and HasLanguage(FSettings.Folder, Build, FSettings.German)));
  for German := False to True do FLanguages[German].Checked := FSettings.German = German;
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

procedure TMainForm.Launch(const Folder: string; Build: TBuild; Mode: TMode; const Address: string);
const
  { 16-bit programs need a 32-bit Windows. }
  ERROR_EXE_MACHINE_TYPE_MISMATCH = 216;
var
  Startup: TStartupInfo;
  Process: TProcessInformation;
  Command, Text: string;
  Error: DWORD;
begin
  Save;
  Command := '"' + WithSlash(Folder) + Builds[Build].FileName + '" ' + Arguments(FSettings, Build, Mode, Address);
  FillChar(Startup, SizeOf(Startup), 0);
  Startup.cb := SizeOf(Startup);
  if not CreateProcess(nil, PChar(Command), nil, nil, False, 0, nil, PChar(Folder), Startup, Process) then
  begin
    Error := GetLastError;
    Text := SysErrorMessage(Error);
    if not Builds[Build].Win32 and (Error in [ERROR_BAD_EXE_FORMAT, ERROR_EXE_MACHINE_TYPE_MISMATCH]) then
      Text := T('This Windows cannot run 16-bit programs. Choose a 32-bit version.',
        'Dieses Windows kann keine 16-Bit-Programme starten. W'#228'hlen Sie eine 32-Bit-Version.');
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
begin
  GetExitCodeProcess(FGame, Code);
  CloseHandle(FGame);
  FGame := 0;
  if FMode <> gmSolo then FLobby.GameEnded;
  ShowWindow(Handle, SW_RESTORE);
  Refresh_;
  RefreshLobby(nil);
  FPlayNote.Caption := '';
  if Code <> 0 then FPlayNote.Caption := Format(T('The game ended with error %d.', 'Das Spiel endete mit Fehler %d.'), [Code]);
end;

procedure TMainForm.Tick(Sender: TObject);
begin
  Inc(FTicks);
  FLobby.Tick;
  if FGame = 0 then Exit;
  if WaitForSingleObject(FGame, 0) = WAIT_OBJECT_0 then GameOver
  else if (FMode = gmHost) and not FOpened and (FTicks mod TicksPerSecond = 0) and IsListening(GamePort) then
  begin
    FOpened := True;
    FLobby.GameOpened;
  end;
end;

procedure TMainForm.PlayClick(Sender: TObject);
begin
  if FSettings.Folder = '' then
  begin
    ShowPage(pgInstall);
    Exit;
  end;
  try
    Launch(FSettings.Folder, SoloBuild, gmSolo, '');
  except
    on E: Exception do Fail(E.Message);
  end;
end;

procedure TMainForm.FolderClick(Sender: TObject);
var
  Items: array of string;
  I: Integer;
begin
  Scan;
  SetLength(Items, FFolders.Count + 1);
  for I := 0 to FFolders.Count - 1 do Items[I] := ShortPath(FFolders[I]);
  Items[FFolders.Count] := T('Add a folder...', 'Ordner hinzuf'#252'gen...');
  Offer(FFolderDrop, Items, FFolders.IndexOf(FSettings.Folder), FolderChosen);
end;

procedure TMainForm.FolderChosen(Index: Integer);
var
  Folder: string;
begin
  if Index < FFolders.Count then FSettings.Folder := FFolders[Index]
  else
  begin
    if not PickFolder(T('Folder with an installed game', 'Ordner mit einem installierten Spiel'), Folder) then Exit;
    FAdded.Add(Folder);
    Scan;
    if FFolders.IndexOf(Folder) < 0 then
    begin
      FAdded.Delete(FAdded.Count - 1);
      Fail(T('There is no Holiday Island game in ', 'Kein Holiday-Island-Spiel in ') + Folder);
      Exit;
    end;
    FSettings.Folder := Folder;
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
    if (Build <> gbLan) and HasBuild(FSettings.Folder, Build) then
    begin
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)] := Builds[Build].Title;
      if Build = SoloBuild then Selected := High(Items);
    end;
  if Length(Items) > 0 then Offer(FBuildDrop, Items, Selected, BuildChosen);
end;

procedure TMainForm.BuildChosen(Index: Integer);
var
  Build: TBuild;
begin
  for Build := Low(TBuild) to High(TBuild) do
    if (Build <> gbLan) and HasBuild(FSettings.Folder, Build) then
    begin
      if Index = 0 then FSettings.Build := Build;
      Dec(Index);
    end;
  Refresh_;
end;

procedure TMainForm.LanguageClick(Sender: TObject);
begin
  if FSettings.German = (TFlat(Sender).Tag = 1) then Exit;
  FSettings.German := not FSettings.German;
  { The clicked button is about to be replaced. }
  PostMessage(Handle, WM_REBUILD, 0, 0);
end;

procedure TMainForm.NameChange(Sender: TObject);
begin
  FSettings.PlayerName := CleanText(FName.Text, MaxName);
end;

procedure TMainForm.RefreshLobby(Sender: TObject);
var
  I, Selected: Integer;
  Line, Address: string;
  Addresses: TStringList;
  Hosting, Browsing: Boolean;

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
    if FLobby.State = lsJoining then FFindNote.Caption := T('Connecting to ', 'Verbinde mit ') + FLobby.Address + '...';
    if (FFindNote.Caption = '') and (LanFolder = '') then
      FFindNote.Caption := T('LAN games need the English CD or the free assets. Add one on the Install page and install to a new folder.',
        'LAN-Spiele brauchen die englische CD oder die freien Daten. F'#252'gen Sie sie unter Installieren hinzu und ' +
        'installieren Sie in einen neuen Ordner.');
    FCreateGame.Enabled := (LanFolder <> '') and (FLobby.State = lsBrowsing) and (FGame = 0);
    FJoinAddress.Enabled := FCreateGame.Enabled;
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
  FStart.Visible := Hosting;
  FStart.Enabled := FLobby.CanStart and (FGame = 0);
  FReadyButton.Visible := not Hosting;
  FReadyButton.Enabled := FLobby.SameGame and (FGame = 0);
  if FLobby.Ready then FReadyButton.Caption := T('Not ready', 'Nicht bereit')
  else FReadyButton.Caption := T('I am ready', 'Ich bin bereit');
  if FLobby.HasPeer and not FLobby.SameGame then
    FRoomNote.Caption := T('The two computers have different versions of HOLIDAY32MP.EXE. Install the same one on both.',
      'Die beiden Computer haben verschiedene Versionen von HOLIDAY32MP.EXE. Installieren Sie auf beiden dieselbe.')
  else if FLobby.HostStarted and Hosting then
    FRoomNote.Caption := T('Choose 2 players or load a LAN game. When the map opens, the other player joins: select Allow Guest.',
      'W'#228'hlen Sie 2 Spieler oder laden Sie ein LAN-Spiel. '#214'ffnet sich die Karte, tritt der andere Spieler bei: ' +
      'w'#228'hlen Sie Gast zulassen.')
  else if FLobby.HostStarted then
    FRoomNote.Caption := T('The host is setting up the island. Your game starts by itself once you are ready.',
      'Der Gastgeber bereitet die Insel vor. Ihr Spiel startet von selbst, sobald Sie bereit sind.')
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
    FRoomNote.Caption := T('Others on this network see the lobby in their list. Your address: ',
      'Andere in diesem Netzwerk sehen die Lobby in ihrer Liste. Ihre Adresse: ') + Line;
  end
  else FRoomNote.Caption := T('The host starts when you are ready.', 'Der Gastgeber startet, sobald Sie bereit sind.');
end;

function TMainForm.LobbyReady: Boolean;
begin
  Result := LanFolder <> '';
  if FSettings.PlayerName = '' then
  begin
    FFindNote.Caption := T('Enter your name.', 'Geben Sie Ihren Namen ein.');
    Result := False;
  end
  else if Result and not HasLanguage(LanFolder, gbLan, FSettings.German) then
  begin
    FFindNote.Caption := T('The LAN installation has no English.', 'Die LAN-Installation hat kein Deutsch.');
    Result := False;
  end
  else if Result then FFindNote.Caption := '';
  FChatLines.Clear;
  FChat.Items.Clear;
end;

procedure TMainForm.CreateClick(Sender: TObject);
begin
  if not LobbyReady then Exit;
  try
    FLobby.Host(FSettings.PlayerName, FileChecksum(WithSlash(LanFolder) + Builds[gbLan].FileName));
  except
    on E: Exception do FFindNote.Caption := E.Message;
  end;
end;

procedure TMainForm.JoinHost(const Address: string);
begin
  if not LobbyReady then Exit;
  try
    FLobby.Join(Address, FSettings.PlayerName, FileChecksum(WithSlash(LanFolder) + Builds[gbLan].FileName));
  except
    on E: Exception do FFindNote.Caption := E.Message;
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
var
  Address: string;
begin
  Address := Trim(FAddress.Text);
  if not IsAddress(Address) then
  begin
    FFindNote.Caption := T('Enter an address such as 192.168.1.20.', 'Geben Sie eine Adresse wie 192.168.1.20 ein.');
    Exit;
  end;
  FSettings.HostAddress := Address;
  JoinHost(Address);
end;

procedure TMainForm.ReadyClick(Sender: TObject);
begin
  FLobby.SetReady(not FLobby.Ready);
end;

procedure TMainForm.StartClick(Sender: TObject);
begin
  if not FLobby.CanStart then Exit;
  try
    if IsListening(GamePort) then
      raise Exception.CreateFmt(T('TCP port %d is in use. Close the other game first.',
        'TCP-Port %d ist belegt. Schlie'#223'en Sie zuerst das andere Spiel.'), [GamePort]);
    Launch(LanFolder, gbLan, gmHost, '');
    FLobby.GameStarted;
  except
    on E: Exception do Fail(E.Message);
  end;
end;

procedure TMainForm.LeaveClick(Sender: TObject);
begin
  FFindNote.Caption := '';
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
  if not FLobby.HasPeer or (CleanText(FSay.Text, MaxChat) = '') then Exit;
  FLobby.Say(FSay.Text);
  Note(FSettings.PlayerName + ': ' + CleanText(FSay.Text, MaxChat));
  FSay.Text := '';
end;

procedure TMainForm.LobbyLeft(const Text: string);
var
  Reason: string;
begin
  Reason := Text;
  if FSettings.German then
    if Text = 'left' then Reason := 'hat die Lobby verlassen'
    else if Text = 'connection lost' then Reason := 'Verbindung verloren'
    else if Text = 'the game is full' then Reason := 'die Lobby ist voll'
    else if Text = 'no launcher is hosting there' then Reason := 'dort ist keine Lobby offen'
    else if Text = 'no answer' then Reason := 'keine Antwort'
    else if Text = 'not a compatible launcher' then Reason := 'kein passender Launcher';
  if FLobby.State = lsHosting then Note(T('The other player: ', 'Der andere Spieler: ') + Reason)
  else FFindNote.Caption := T('Lobby closed: ', 'Lobby geschlossen: ') + Reason;
end;

procedure TMainForm.LobbyLaunch(Sender: TObject);
begin
  if FGame <> 0 then Exit;
  try
    Launch(LanFolder, gbLan, gmJoin, FLobby.Address);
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
  if TFlat(Sender).Tag = 0 then Offer(FScale, ['1x', T('2x (from 1280 x 960)', '2x (ab 1280 x 960)')], FSettings.Scale - 1, ScaleChosen)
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
  HasOriginal, HasFree: Boolean;
  Problem: string;
begin
  HasOriginal := (FInstaller.SourcePath(skGerman) <> '') or (FInstaller.SourcePath(skEnglish) <> '');
  HasFree := FInstaller.SourcePath(skFree) <> '';
  for Kind := Low(TSourceKind) to High(TSourceKind) do
  begin
    FSourceLines[Kind].Caption := FInstaller.SourcePath(Kind);
    FSourceLines[Kind].Font.Color := clText;
    if FSourceLines[Kind].Caption = '' then
    begin
      FSourceLines[Kind].Caption := T('not added', 'nicht hinzugef'#252'gt');
      FSourceLines[Kind].Font.Color := clMuted;
    end;
  end;
  for Asset := Low(TAssetType) to High(TAssetType) do
  begin
    FAssets[Asset, True].Enabled := HasOriginal and not FInstalling;
    FAssets[Asset, False].Enabled := HasFree and not FInstalling;
    FAssets[Asset, True].Checked := HasOriginal and (Asset in FOriginal);
    FAssets[Asset, False].Checked := HasFree and not (Asset in FOriginal);
  end;
  FTargetLine.Caption := ShortPath(FTarget);
  FInstallButton.Visible := not FInstalling;
  FCancel.Visible := FInstalling;
  FProgress.Visible := FInstalling;
  FDownload.Visible := not HasFree and not FInstalling;
  FWelcome.Visible := (FFolders.Count = 0) and not (HasOriginal or HasFree or FInstalling or FOptions);
  if FInstalling then Exit;
  FInstallButton.Enabled := False;
  if not HasOriginal and not HasFree then
  begin
    FInstallNote.Caption := T('Add at least one source first.', 'F'#252'gen Sie zuerst eine Quelle hinzu.');
    Exit;
  end;
  Problem := FInstaller.Problem(FBase, FOriginal);
  if (Problem = '') and (DirectoryExists(FTarget) or FileExists(FTarget)) then
    Problem := T('The target folder exists. Choose a new one.', 'Der Zielordner ist vorhanden. W'#228'hlen Sie einen neuen.');
  FInstallButton.Enabled := Problem = '';
  if Problem <> '' then FInstallNote.Caption := Problem
  else
  begin
    FInstallNote.Caption := T('Languages: ', 'Sprachen: ') + FInstaller.Languages(FOriginal);
    if FInstaller.AllowsLan(FOriginal) then FInstallNote.Caption := FInstallNote.Caption + T('. LAN games: yes.', '. LAN-Spiele: ja.')
    else FInstallNote.Caption := FInstallNote.Caption + T('. LAN games need the English CD or free rules.',
      '. LAN-Spiele brauchen die englische CD oder freie Regeln.');
  end;
end;

function TMainForm.AddSource(const Path: string): Boolean;
var
  Kind: TSourceKind;
begin
  Result := False;
  Screen.Cursor := crHourGlass;
  try
    try
      Kind := FInstaller.Add(Path);
      { The first source of a sort sets the choices; later ones leave them alone. }
      if (Kind <> skFree) and (FInstaller.SourcePath(skFree) = '') then FOriginal := [Low(TAssetType)..High(TAssetType)];
      if (Kind = skFree) and (FInstaller.SourcePath(skGerman) = '') and (FInstaller.SourcePath(skEnglish) = '') then
        FOriginal := [];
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
  if AddSource(Path) and First then InstallFirst;
end;

procedure TMainForm.InstallFirst;
var
  German: Boolean;
begin
  German := FSettings.German;
  { A CD decides the language; the free assets have both. }
  if FInstaller.SourcePath(skFree) = '' then
    if FInstaller.SourcePath(skGerman) = '' then FSettings.German := False
    else if FInstaller.SourcePath(skEnglish) = '' then FSettings.German := True;
  if FSettings.German = German then InstallClick(nil)
  { The clicked button is about to be replaced. }
  else PostMessage(Handle, WM_REBUILD, InstallToo, 0);
end;

procedure TMainForm.OptionsClick(Sender: TObject);
begin
  FOptions := True;
  RefreshInstall;
end;

procedure TMainForm.ArchiveClick(Sender: TObject);
begin
  Offer(TFlat(Sender), [T('English CD', 'Englische CD'), T('German CD', 'Deutsche CD')], -1, ArchiveChosen);
end;

procedure TMainForm.ArchiveChosen(Index: Integer);
const
  Pages: array[0..1] of string = ('holiday_island_iso_eng', 'Holiday_Island_1996_Bomico_DE');
var
  Url: string;
begin
  Url := 'https://archive.org/details/' + Pages[Index];
  if ShellExecute(Handle, 'open', PChar(Url), nil, nil, SW_SHOWNORMAL) <= 32 then Fail(Url);
end;

function TMainForm.DownloadProgress(Done, Total: Int64): Boolean;
const
  MB = 1024 * 1024;
begin
  if Total > 0 then FProgress.Percent := Done * 100 div Total;
  FInstallNote.Caption := Format(T('Downloading the free assets: %d of %d MB', 'Freie Daten werden geladen: %d von %d MB'),
    [Done div MB, Total div MB]);
  Application.ProcessMessages;
  Result := not FStop;
end;

procedure TMainForm.DownloadClick(Sender: TObject);
var
  Target, Url, Text: string;
  First: Boolean;
begin
  if FInstalling then Exit;
  First := FWelcome.Visible;
  Target := FBase + 'play\' + FreeImage;
  Url := GetEnvironmentVariable('HOLIDAY_FREE_URL');
  if Url = '' then Url := FreeUrl;
  Text := '';
  if not FileExists(Target) then
  begin
    FInstalling := True;
    FStop := False;
    RefreshInstall;
    Refresh_;
    Redraw;
    try
      try
        ForceDirectories(FBase + 'play');
        Download(Url, Target, DownloadProgress);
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
  end;
  if Text <> '' then FInstallNote.Caption := Text
  else if AddSource(Target) and First then InstallFirst;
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
    if First and not FWelcome.Visible then InstallFirst;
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
    Dialog.Filter := T('CD images', 'CD-Abbilder') + ' (*.iso, *.bin, *.img, *.mdf)|*.iso;*.bin;*.img;*.mdf';
    Dialog.Options := [ofFileMustExist, ofHideReadOnly, ofNoChangeDir];
    Dialog.InitialDir := GetEnvironmentVariable('USERPROFILE') + '\Downloads';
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

procedure TMainForm.TargetClick(Sender: TObject);
var
  Folder: string;
begin
  if FInstalling then Exit;
  Folder := FTarget;
  if InputQuery('Holiday Island', T('New folder for the game:', 'Neuer Ordner f'#252'r das Spiel:'), Folder) and (Trim(Folder) <> '') then
  begin
    Folder := Trim(Folder);
    if (ExtractFileDrive(Folder) = '') and (Folder[1] <> '\') then Folder := FBase + Folder;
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
  Text: string;
begin
  if FInstalling then Exit;
  FInstalling := True;
  FStop := False;
  RefreshInstall;
  Refresh_;
  Redraw;
  Text := '';
  try
    try
      FInstaller.Install(FBase, FTarget, FOriginal, InstallProgress);
      if not FInstaller.AllowsLan(FOriginal) then FSettings.Build := gbHD32;
      Scan;
      if FFolders.IndexOf(FTarget) < 0 then FAdded.Add(FTarget);
      Scan;
      FSettings.Folder := FTarget;
    finally
      FInstalling := False;
    end;
  except
    on EAbort do Text := T('Installation cancelled.', 'Installation abgebrochen.');
    on E: Exception do Text := E.Message;
  end;
  Refresh_;
  RefreshInstall;
  FFindNote.Caption := '';
  RefreshLobby(nil);
  if Text = '' then ShowPage(pgPlay)
  else FInstallNote.Caption := Text;
end;

procedure TMainForm.CancelClick(Sender: TObject);
begin
  FStop := True;
end;

end.
