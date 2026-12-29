unit LANGAME;

interface

procedure StartLanGame;
procedure StopLanGame;
procedure ShowLanOutcome;
function LanGameRuns: Boolean;
{ What the disk button does: the host saves. }
procedure SaveOrExplain;
procedure TellBothPlayers(const English, German: string);
{ From the host's news monitor to the guest's. }
procedure PassNewsOn(Kind, FirstName, SecondName: Word; FirstAmount, SecondAmount, Point: LongInt);
function LanSimulationPaused: Boolean;
{ The guest's game shows what the host's does in the same tick. }
procedure PlayGuestTick;
type
  TAction = procedure;
{ What the host's own player does goes to the guest before this computer takes the time to show and play it. }
procedure ShareAction(Action: TAction);

implementation

uses Windows, Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, Messages, StdCtrls, SysUtils,
  ACHIEVE, BAUMENU, DARSTELL, DATEN, FRAMES, GELDMENU, GFX, PLUSVIEW, INFOBOXU, LANCHAT, LANCMD, LANCODE, LANCURS,
    LANINFO, LANPLAY, LANSOUND, LANSTATE, LANWORLD,
  MAP, MONITOR, SCHIRM, UBERMENU, UEMAP2, UIBASE, WORLDOBJ;

const
  AllOverviewLayers = 63;
  RatingLayer = 16;
  FewTiles = 40; { changed ones that the overview draws in several areas }
  NearTile = 4; { tiles between two that share one }
  MaxCompanyCount = 8;
  NameAction = 'N'; { followed by the guest's name; the other actions are in LANCMD }
  WelcomeDelay = 4; { polls, in which the guest's name arrives }
  PollIntervalMs = 250;
  GuestPollInterval = 15; { milliseconds; the guest's timer only looks whether a tick is due }
  KeyRepeatFlag = $40000000; { WM_KEYDOWN lParam bit 30: key was already down }
  GuestStatusMessageTicks = 20;
  ShortStatusMessageTicks = 30;
  LongStatusMessageTicks = 50;
  OutcomeBannerMaxWidth = 448;
  OutcomeBannerHeight = 40;
  OutcomeBannerMargin = 16;

type
  TLanGame = class(TComponent)
  private
    StateButton, SaveButton: TButton;
    ConnectionPanel: TPanel;
    ConnectionLabel: TLabel;
    OutcomeBanner: TImage;
    Saving, WasConnected, Welcomed: Boolean;
    PollsUntilWelcome: Integer;
    PollTimer: TTimer;
    PreviousMessageHandler: TMessageEvent;
    LastWorldStatusSerial: LongWord;
    procedure ReturnKeyboardFocus;
    procedure ConnectGuest(Sender: TObject);
    procedure LeaveGuest(Sender: TObject);
    procedure UpdateStateButton;
    procedure Welcome;
    procedure Poll(Sender: TObject);
    procedure StateButtonClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FilterHostInput(var Msg: TMsg; var Handled: Boolean);
  end;

  { What the connection needs of this game. }
  TGameSide = class(TLanSide)
  public
    procedure ShowText(const Text: AnsiString); override;
    procedure Capture(var World: TLanWorld); override;
    procedure FetchTick(const Known: TLanWorld); override;
    procedure CaptureFigures(var Figures: TLanFigures); override;
    function GuestMayAct: Boolean; override;
    function IsOutdated(const Known: TLanWorld; const View: TLanView): Boolean; override;
    function Act(const Action: TLanAction; var Done: Boolean): Boolean; override;
    function Apply(const World: TLanWorld; const Open: array of TLanAction; HasRead: Boolean): Boolean; override;
    function ShowFigures(const Figures: TLanFigures; Foreseen: Boolean): Boolean; override;
    procedure ShowDate(DaysAhead: Integer); override;
    procedure ShowPalms(Growths: Integer); override;
    procedure CopyStart(Start: PChar); override;
    function PlaySound(const Sound: TLanSound): Boolean; override;
    function ShowNews(const News: TLanNews): Boolean; override;
    procedure ShowChanges(Ticked: Boolean); override;
  end;

  TGameWindows = array[0..7] of TForm;

var
  Game: TLanGame;
  Side: TGameSide;

function LanSimulationPaused: Boolean;
begin
  Result := LanGuest or (LanMatch and (LanOutcome <> LanInProgress));
end;

function LanGameRuns: Boolean;
begin
  Result := Game <> nil;
end;

procedure SaveOrExplain;
begin
  if not LanGuest then
  begin
    if Game <> nil then Game.SaveButtonClick(nil);
    Exit;
  end;
  GFX.DrawStatusText(PLUSVIEW.LocalText('Only the host can save', 'Nur der Gastgeber kann speichern'));
  DATEN.StatusMessageTicks := ShortStatusMessageTicks;
end;

procedure TellBothPlayers(const English, German: string);
var
  Text: string;
begin
  Text := PLUSVIEW.LocalText(English, German);
  LanActsForGuest := True;
  GFX.DrawStatusText(Text);
  LanActsForGuest := False;
  GFX.DrawStatusText(Text);
  DATEN.StatusMessageTicks := LongStatusMessageTicks;
end;

procedure PassNewsOn(Kind, FirstName, SecondName: Word; FirstAmount, SecondAmount, Point: LongInt);
var
  News: TLanNews;
begin
  if LanGuest then Exit;
  News.Kind := Kind;
  News.FirstName := FirstName;
  News.SecondName := SecondName;
  News.FirstAmount := FirstAmount;
  News.SecondAmount := SecondAmount;
  News.Point := Point;
  LANPLAY.SendNews(News);
end;

function TGameSide.ShowNews(const News: TLanNews): Boolean;
begin
  Result := (News.Kind <= High(TSharedMonitorMediaNames)) and (News.FirstName <= MaxCompanyCount) and
    (News.SecondName <= MaxCompanyCount) and IsValidPackedMapPoint(News.Point);
  if Result then
    MONITOR.QueueNewsMessage(News.Kind, News.FirstName, News.SecondName, News.FirstAmount, News.SecondAmount,
      News.Point, False);
end;

function TGameSide.PlaySound(const Sound: TLanSound): Boolean;
begin
  Result := LANSOUND.HoldFromHost(Sound);
end;

procedure TGameSide.ShowText(const Text: AnsiString);
begin
  LANCHAT.ShowChatText(Text);
end;

function OtherPlayer: string;
var
  Color: TColor;
begin
  LANCURS.DescribePlayer(2 - Ord(LanGuest), Result, Color);
end;

procedure TLanGame.UpdateStateButton;
var
  ConnectedNow: Boolean;
begin
  if Saving then Exit;
  ConnectedNow := LANPLAY.Connected;
  if ConnectedNow and not WasConnected then
  begin
    TForm(MAP.BackgroundFormPtr).Hide;
    if not LanDialogOpen then TForm(Owner).BringToFront;
    PollsUntilWelcome := WelcomeDelay;
  end;
  if not ConnectedNow and WasConnected and not LanGuest then
    ShowNotice(OtherPlayer + ' is gone and can join again.', OtherPlayer + ' ist weg und kann wieder beitreten.');
  if LanGuest then
  begin
    if WorldError = '' then ConnectionLabel.Caption := LANPLAY.GuestStatus
    else ConnectionLabel.Caption :=
      PLUSVIEW.LocalText('Game state rejected (', 'Spielstand abgelehnt (') + WorldError + ')';
    if not ConnectedNow and WasConnected then LastWorldStatusSerial := 0;
    ConnectionPanel.Visible := not ConnectedNow;
  end;
  WasConnected := ConnectedNow;
  StateButton.Enabled := LanOutcome <> LanInProgress;
  StateButton.Visible := StateButton.Enabled or not ConnectedNow;
  if StateButton.Enabled then StateButton.Caption := PLUSVIEW.LocalText('Leave LAN game', 'LAN-Spiel verlassen')
  else if LanGuest then StateButton.Caption := PLUSVIEW.LocalText('LAN connection', 'LAN-Verbindung')
  else StateButton.Caption := PLUSVIEW.LocalText('Waiting for player 2', 'Warte auf Spieler 2');
end;

procedure TLanGame.Welcome;
begin
  if PollsUntilWelcome = 0 then Exit;
  Dec(PollsUntilWelcome);
  if (PollsUntilWelcome > 0) or not LANPLAY.Connected then Exit;
  if Welcomed then ShowNotice(OtherPlayer + ' is back.', OtherPlayer + ' ist wieder da.')
  else ShowNotice(OtherPlayer + ' plays with you. Enter: chat, J: other pointer, K: keys',
    OtherPlayer + ' spielt mit Ihnen. Eingabe: Chat, J: anderer Mauszeiger, K: Tasten');
  Welcomed := True;
end;

procedure TLanGame.Poll(Sender: TObject);
begin
  UpdateStateButton;
  RefreshNetworkStatus;
  Welcome;
  { Until the host's world has it. }
  if LANPLAY.GuestTurn and (LanPlayerName <> '') and (LanNames[2] <> LanPlayerName) then
    LANPLAY.SendAction(NameAction + LanPlayerName, False);
end;

{ A clicked button would keep the keyboard focus and with it every game shortcut. }
procedure TLanGame.ReturnKeyboardFocus;
begin
  TForm(Owner).ActiveControl := nil;
end;

procedure TLanGame.StateButtonClick(Sender: TObject);
begin
  TForm(MAP.EndFormPtr).Show;
  ReturnKeyboardFocus;
end;

procedure TLanGame.SaveButtonClick(Sender: TObject);
var
  Dialog: TSaveDialog;
begin
  if Saving or LanDialogOpen then Exit;
  Saving := True;
  LanDialogOpen := True;
  LANPLAY.InvalidateGuestTurn;
  Dialog := TSaveDialog.Create(nil);
  try
    Dialog.Title := SaveButton.Caption;
    Dialog.Filter := 'Holiday Island LAN (*.lan)|*.lan';
    Dialog.DefaultExt := 'lan';
    Dialog.InitialDir := LanSaveFolder;
    Dialog.FileName := 'Holiday.lan';
    Dialog.Options := [ofOverwritePrompt, ofPathMustExist, ofNoChangeDir];
    if Dialog.Execute then
      try
        SaveLanGame(Dialog.FileName);
        ShowNotice('LAN game saved as ' + ExtractFileName(Dialog.FileName),
          'LAN-Spiel gespeichert als ' + ExtractFileName(Dialog.FileName));
      except
        on E: Exception do MessageDlg(E.Message, mtError, [mbOK], 0);
      end;
  finally
    Dialog.Free;
    Saving := False;
    LanDialogOpen := False;
    LANPLAY.PublishSoon;
    ReturnKeyboardFocus;
  end;
end;

procedure ShowLanOutcome;
var
  Main: THauptschirm;
  Text: AnsiString;
  Banner: TImage;
  Bounds: TRect;
begin
  if (Game = nil) or (LanOutcome = LanInProgress) then Exit;
  if not LanGuest then LANPLAY.InvalidateGuestTurn;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if LanCoop then
    if LanOutcome = LanCoopWon then
      Text := PLUSVIEW.LocalText('You win together', 'Gemeinsam gewonnen')
    else
      Text := PLUSVIEW.LocalText('Your company has lost the LAN match', 'Ihre Firma hat das LAN-Spiel verloren')
  else if LanOutcome = LanDraw then
    Text := PLUSVIEW.LocalText('LAN match ended in a draw', 'LAN-Spiel beendet - unentschieden')
  else
    Text := TileOwnerDisplayNames[LanOutcome] +
      PLUSVIEW.LocalText(' wins the LAN match', ' gewinnt das LAN-Spiel');
  Banner := Game.OutcomeBanner;
  Banner.Width := GFX.MinInt32(OutcomeBannerMaxWidth * UIScale, Main.ClientWidth - OutcomeBannerMargin * UIScale);
  Banner.Height := OutcomeBannerHeight * UIScale;
  Banner.Left := (Main.ClientWidth - Banner.Width) div 2;
  Banner.Top := (Main.ClientHeight - Banner.Height) div 2;
  Banner.Picture.Bitmap.Width := Banner.Width;
  Banner.Picture.Bitmap.Height := Banner.Height;
  Bounds := Rect(0, 0, Banner.Width, Banner.Height);
  with Banner.Picture.Bitmap.Canvas do
  begin
    Brush.Color := clBlack;
    Font.Color := clWhite;
    Font.Size := 12 * UIScale;
    FillRect(Bounds);
    DrawText(Handle, PChar(Text), Length(Text), Bounds, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;
  Banner.Visible := True;
  Game.UpdateStateButton;
  ACHIEVE.OnLanOutcome(LanCoop, LanOutcome);
end;

procedure ListGameWindows(var GameForms: TGameWindows);
begin
  GameForms[0] := TForm(MAP.MainScreenFormPtr);
  GameForms[1] := TForm(MAP.BuildMenuFormPtr);
  GameForms[2] := TForm(MAP.FinanceMenuFormPtr);
  GameForms[3] := TForm(MAP.OverviewMapFormPtr);
  GameForms[4] := TForm(MAP.InfoBoxFormPtr);
  GameForms[5] := TForm(MAP.CompassFormPtr);
  GameForms[6] := TForm(MAP.SabotageFormPtr);
  GameForms[7] := TForm(MAP.MenuFormPtr);
end;

procedure TLanGame.ConnectGuest(Sender: TObject);
begin
  LANPLAY.StopGuest;
  WorldError := '';
  LANPLAY.StartGuest(LanJoinAddress, Side, MAP.LocaleMode = MAP.LocaleGerman);
  UpdateStateButton;
end;

procedure TLanGame.LeaveGuest(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TLanGame.FilterHostInput(var Msg: TMsg; var Handled: Boolean);
var
  Window: HWND;
  GameForms: TGameWindows;
  I: Integer;
begin
  if Assigned(PreviousMessageHandler) then PreviousMessageHandler(Msg, Handled);
  if Handled then Exit;
  if Saving or ((Msg.hwnd = SaveButton.Handle) or (Msg.hwnd = StateButton.Handle)) then Exit;
  if not (((Msg.message >= WM_KEYDOWN) and (Msg.message <= WM_SYSDEADCHAR)) or
    ((Msg.message >= WM_MOUSEFIRST) and (Msg.message <= WM_MOUSELAST))) then Exit;
  Window := Msg.hwnd;
  while (Window <> 0) and ((GetWindowLong(Window, GWL_STYLE) and WS_CHILD) <> 0) do
    Window := GetParent(Window);
  ListGameWindows(GameForms);
  for I := Low(GameForms) to High(GameForms) do
    if (GameForms[I] <> nil) and GameForms[I].HandleAllocated and (Window = GameForms[I].Handle) then
    begin
      if (Msg.message = WM_KEYDOWN) and (Msg.wParam = Ord('S')) and (GetKeyState(VK_CONTROL) < 0) then
      begin
        if (Msg.lParam and KeyRepeatFlag) = 0 then SaveButtonClick(nil);
        Handled := True;
      end
      else if (Msg.message = WM_KEYDOWN) and (Msg.wParam = VK_F8) and (GetKeyState(VK_CONTROL) < 0) then
        Exit { the performance display changes nothing in the game }
      else if IsNetworkControlClick(Msg) or IsChatInput(Msg) then Exit
      else if LanOutcome <> LanInProgress then Handled := True;
      { What the host's own player does need not wait for the next tick either. }
      if (Msg.message = WM_LBUTTONDOWN) or (Msg.message = WM_LBUTTONUP) then LANPLAY.PublishSoon;
      Exit;
    end;
end;

procedure TGameSide.Capture(var World: TLanWorld);
begin
  LANWORLD.CaptureWorld(World);
end;

function TGameSide.GuestMayAct: Boolean;
begin
  Result := LANPLAY.Connected and not LanSimulationPaused and ((Game = nil) or not Game.Saving);
end;

procedure TGameSide.FetchTick(const Known: TLanWorld);
begin
  LANWORLD.FetchTick(Known);
end;

procedure TGameSide.CaptureFigures(var Figures: TLanFigures);
begin
  LANWORLD.CaptureFigures(Figures);
end;

function TGameSide.IsOutdated(const Known: TLanWorld; const View: TLanView): Boolean;
begin
  Result := LANWORLD.IsOutdated(Known, View);
end;

procedure ReportRejection;
begin
  OutputDebugString(PChar(AnsiString('Holiday Island LAN: game state rejected (' + WorldError + ')')));
end;

function TGameSide.ShowFigures(const Figures: TLanFigures; Foreseen: Boolean): Boolean;
begin
  Result := LANWORLD.ShowFigures(Figures, Foreseen);
  if not Result then ReportRejection;
end;

procedure TGameSide.ShowDate(DaysAhead: Integer);
begin
  LANWORLD.ShowDate(DaysAhead);
end;

procedure TGameSide.ShowPalms(Growths: Integer);
begin
  LANWORLD.ShowPalms(Growths);
end;

procedure TGameSide.CopyStart(Start: PChar);
begin
  LANWORLD.CopyStart(Start);
end;

procedure TGameSide.ShowChanges(Ticked: Boolean);
var
  Main: THauptschirm;
begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if (Game <> nil) and not FRAMES.IsBusy then
  begin
    if Ticked and Main.AnimationsTimer.Enabled then Main.AnimationsTimerTimer(nil)
    else if LanGuest then FRAMES.MoveFigures;
    FRAMES.DrawSoon;
  end;
  LANSOUND.PlayHeldSounds;
end;

procedure PlayGuestTick;
begin
  LANSOUND.CountReplayDelays;
  LANWORLD.AdvanceOwnFigures;
  LANPLAY.PlayGuestTick;
end;

procedure ShareAction(Action: TAction);
begin
  DARSTELL.HoldMapColumns;
  GFX.HoldInfoText;
  LANSOUND.HoldSounds(True);
  try
    Action;
    LANPLAY.Publish;
  finally
    DARSTELL.DrawHeldMapColumns;
    GFX.DrawHeldInfoText;
    LANSOUND.PlayHeldSounds;
  end;
end;

function TGameSide.Apply(const World: TLanWorld; const Open: array of TLanAction; HasRead: Boolean): Boolean;
var
  PreviousOutcome: Byte;
  Info: INFOBOXU.TInfobox2;
  Overview: UEMAP2.TUebersichtsmap2;
  Changed: TRect; { tiles }
  Layers: Byte;
  BuildMenu: BAUMENU.TBaumenue;
  Main: THauptschirm;
  ShownBalance: LongInt;
  I: Integer;

  procedure StartArea;
  begin
    Changed := Rect(LanSide - 1, LanSide - 1, 0, 0);
    Layers := RatingLayer;
  end;

  procedure DrawArea;
  begin
    with Changed do Overview.RedrawOverviewMapCellRect(Layers, Left, Top, Right, Bottom, 1);
    StartArea;
  end;

begin
  PreviousOutcome := LanOutcome;
  ShownBalance := WORLDOBJ.GetActorBalance(ActiveCompany);
  Result := LANWORLD.ApplyWorld(World);
  if not Result then
  begin
    ReportRejection;
    Exit;
  end;
  DARSTELL.HoldMapColumns;
  LANCMD.RepeatLanCommands(Open);
  if LanCoop then LANWORLD.RemoveBuiltChoices;
  if WorldStatusSerial <> Game.LastWorldStatusSerial then
  begin
    Game.LastWorldStatusSerial := WorldStatusSerial;
    LANSOUND.HoldSounds(True); { until ShowChanges }
    { Only what comes of an action has a code. }
    if (WorldStatusSerial <> 0) and not (HasRead and (WorldStatusCode <> 0)) then
      case WorldStatusCode of
        0:
          if ((WorldStatusLocale = 0) = (MAP.LocaleMode = MAP.LocaleGerman)) or (WorldStatus = '') then
          begin
            GFX.DrawStatusText(WorldStatus);
            DATEN.StatusMessageTicks := GuestStatusMessageTicks;
          end;
        GFX.TileStatusCode: GFX.ShowTileStatusMessage(WorldStatusTileY, WorldStatusTileX);
      else
        GFX.ShowStatusMessage(WorldStatusCode);
      end;
    LANSOUND.HoldSounds(False);
  end;
  { Drawing the text takes longer than the rest. }
  if WorldRulesChanged or (WORLDOBJ.GetActorBalance(ActiveCompany) <> ShownBalance) then
    WORLDOBJ.AdjustActorBalance(0, ActiveCompany);
  Main := THauptschirm(MAP.MainScreenFormPtr);
  Overview := UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr);
  if WorldMapChanged then
  begin
    DARSTELL.DrawHeldMapColumns;
    Main.RedrawMainMap;
    { Opening it draws it too. }
    if Overview.Height > 0 then
    begin
      Overview.RedrawWholeOverview;
      Overview.MapBild.Invalidate;
    end;
  end
  else if WorldTileCount > 0 then
  begin
    StartArea;
    for I := 0 to WorldTileCount - 1 do
      with WorldTiles[I] do
      begin
        { A few tiles far from each other are drawn one by one, not with all that lies between. }
        if (I > 0) and (WorldTileCount <= FewTiles) and ((X > Changed.Right + NearTile) or
          (Y > Changed.Bottom + NearTile) or (Y < Changed.Top - NearTile)) then DrawArea;
        if not RatingOnly then Layers := AllOverviewLayers;
        Changed.Left := GFX.MinInt32(Changed.Left, GFX.MaxInt32(X - 1, 0));
        Changed.Top := GFX.MinInt32(Changed.Top, GFX.MaxInt32(Y - 1, 0));
        Changed.Right := GFX.MaxInt32(Changed.Right, GFX.MinInt32(X + 1, LanSide - 1));
        Changed.Bottom := GFX.MaxInt32(Changed.Bottom, GFX.MinInt32(Y + 1, LanSide - 1));
        if Height then
          DARSTELL.RedrawMapBetweenPoints(X, Y, GFX.MinInt32(X + 1, LanSide - 1), GFX.MinInt32(Y + 1, LanSide - 1))
        else if not RatingOnly or (DATEN.MapOverlayFlags.RatingOverlay <> 0) then
          DARSTELL.RedrawMapTile(X, Y, OldStructure, OldVariant);
      end;
    DARSTELL.DrawHeldMapColumns;
    DrawArea;
    Overview.MapBild.Invalidate;
  end
  else
    DARSTELL.DrawHeldMapColumns;
  { The next frame or tick draws the map with its figures. }
  if (WorldMapChanged or (WorldTileCount > 0)) and not (SmoothFrames and Main.AnimationsTimer.Enabled) then
    Main.Hauptbild.Invalidate;
  UBERMENU.RefreshMenu;
  BuildMenu := BAUMENU.TBaumenue(MAP.BuildMenuFormPtr);
  if WorldRulesChanged and (BuildMenu.ActiveToolLayoutShown <> 0) then
  begin
    BuildMenu.DrawSelectedBuildingDetails;
    BuildMenu.Baumenuebild.Refresh;
  end;
  Info := INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr);
  if Info.InfoBoxActive <> 0 then
    if LanOutcome <> LanInProgress then Info.HideInfoBox
    else Info.RefreshLanInfoBox;
  if LanOutcome <> PreviousOutcome then
  begin
    Game.OutcomeBanner.Visible := False;
    ShowLanOutcome;
  end;
end;

{ What the guest did shows in the host's windows. The building they show may be gone. }
procedure RefreshHostWindows;
var
  Info: INFOBOXU.TInfobox2;
begin
  if LanCoop then
  begin
    WORLDOBJ.AdjustActorBalance(0, 1);
    GELDMENU.SelectLanFinanceCompany;
    UBERMENU.RefreshMenu;
    LANWORLD.RemoveBuiltChoices;
  end;
  Info := INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr);
  if Info.InfoBoxActive <> 0 then Info.RefreshLanInfoBox;
end;

{ Both players act at any time. The host acts as the guest's company while it carries out what the guest did, and must
  not lose what its own player is doing. }
function TGameSide.Act(const Action: TLanAction; var Done: Boolean): Boolean;
var
  SavedInput: MAP.TPointerInputState;
  SavedDrag: Byte;
  Name: string;
  Refused: Boolean;
begin
  Result := True;
  Done := False;
  if (Game = nil) or Game.Saving then Exit;
  if (Action.Data <> '') and (Action.Data[1] = NameAction) then
  begin
    Name := CleanPlayerName(Copy(Action.Data, 2, 255));
    if Name = '' then Exit;
    LanNames[2] := Name;
    if LanCoop and (LanNames[1] <> '') then
      Name := Copy(LanNames[1] + ' & ' + Name, 1, SizeOf(TileOwnerDisplayNames[1]) - 1);
    TileOwnerDisplayNames[HumanCompanies] := Name;
    PlayerNames[HumanCompanies - 1] := Name;
    Exit;
  end;
  if not LANPLAY.Connected or LanSimulationPaused then Exit;
  SavedInput := MAP.PointerInput;
  SavedDrag := MAP.DragPreviewActiveFlag;
  ActiveCompany := HumanCompanies;
  LanActsForGuest := True;
  LANSOUND.GuestHeardIt := Action.Tried;
  try
    Result := LANCMD.ApplyLanCommand(Action.Data, Action.Number, Refused);
  finally
    LanActsForGuest := False;
    ActiveCompany := 1;
    MAP.PointerInput := SavedInput;
    MAP.DragPreviewActiveFlag := SavedDrag;
  end;
  Done := not Refused;
  RefreshHostWindows;
end;

procedure StartLanGame;
var
  Main: THauptschirm;
  RetryButton, LeaveButton: TButton;
  CenterX, CenterY: Integer;
begin
  if not LanMatch or (Game <> nil) then Exit;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  LanDialogOpen := False;
  Game := TLanGame.Create(Main);
  Side := TGameSide.Create;
  if LanGuest then Main.AnimationsTimer.Interval := GuestPollInterval;
  Game.StateButton := TButton.Create(Game);
  Game.StateButton.Parent := Main;
  Game.StateButton.SetBounds(24 * UIScale, 0, 216 * UIScale, 16 * UIScale);
  Game.StateButton.OnClick := Game.StateButtonClick;
  Game.StateButton.TabStop := False;
  Game.StateButton.Enabled := False;
  if LanGuest then
  begin
    Game.ConnectionPanel := TPanel.Create(Game);
    Game.ConnectionPanel.Parent := Main;
    Game.ConnectionPanel.Align := alClient;
    Game.ConnectionPanel.BevelOuter := bvNone;
    Game.ConnectionPanel.Color := clBtnFace;
    Game.ConnectionPanel.BringToFront;
    CenterX := Main.ClientWidth div 2;
    CenterY := Main.ClientHeight div 2;
    Game.ConnectionLabel := TLabel.Create(Game);
    Game.ConnectionLabel.Parent := Game.ConnectionPanel;
    Game.ConnectionLabel.Alignment := taCenter;
    Game.ConnectionLabel.Layout := tlCenter;
    Game.ConnectionLabel.AutoSize := False;
    Game.ConnectionLabel.WordWrap := True;
    Game.ConnectionLabel.Font.Size := 11 * UIScale;
    Game.ConnectionLabel.SetBounds(24 * UIScale, CenterY - 52 * UIScale,
      Main.ClientWidth - 48 * UIScale, 48 * UIScale);
    RetryButton := TButton.Create(Game);
    RetryButton.Parent := Game.ConnectionPanel;
    RetryButton.SetBounds(CenterX - 140 * UIScale, CenterY + 12 * UIScale, 132 * UIScale, 26 * UIScale);
    RetryButton.OnClick := Game.ConnectGuest;
    LeaveButton := TButton.Create(Game);
    LeaveButton.Parent := Game.ConnectionPanel;
    LeaveButton.SetBounds(CenterX + 8 * UIScale, CenterY + 12 * UIScale, 132 * UIScale, 26 * UIScale);
    LeaveButton.OnClick := Game.LeaveGuest;
    LeaveButton.Cancel := True;
    RetryButton.Caption := PLUSVIEW.LocalText('Reconnect', 'Erneut verbinden');
    LeaveButton.Caption := PLUSVIEW.LocalText('Leave', 'Verlassen');
  end
  else
  begin
    Game.SaveButton := TButton.Create(Game);
    Game.SaveButton.Parent := Main;
    Game.SaveButton.SetBounds(Main.ClientWidth - 174 * UIScale, 0, 150 * UIScale, 16 * UIScale);
    Game.SaveButton.Caption := PLUSVIEW.LocalText('Save LAN game', 'LAN-Spiel speichern');
    Game.SaveButton.OnClick := Game.SaveButtonClick;
    Game.SaveButton.TabStop := False;
  end;
  Game.OutcomeBanner := TImage.Create(Game);
  Game.OutcomeBanner.Parent := Main;
  Game.OutcomeBanner.Visible := False;
  Game.PollTimer := TTimer.Create(Game);
  Game.PollTimer.Interval := PollIntervalMs;
  Game.PollTimer.OnTimer := Game.Poll;
  CreateNetworkStatus(Game);
  CreateChat(Game);
  if LanGuest then Game.ConnectGuest(nil)
  else
  begin
    GFX.LanCompanyStatus := '';
    GFX.LanCompanyStatusCode := 0;
    GFX.LanCompanyStatusSerial := 0;
    Game.PreviousMessageHandler := Application.OnMessage;
    Application.OnMessage := Game.FilterHostInput;
    LANPLAY.StartHost(LanHostAddress, LanInvitedAddress, Main.Handle, Side, MAP.LocaleMode = MAP.LocaleGerman);
  end;
  Game.UpdateStateButton;
  ShowLanOutcome;
end;

procedure StopLanGame;
begin
  if Game = nil then Exit;
  LANPLAY.Stop;
  if not LanGuest then Application.OnMessage := Game.PreviousMessageHandler;
  FreeAndNil(Game);
  FreeAndNil(Side);
end;

end.
