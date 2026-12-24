unit LANGAME;

interface

procedure StartLanGame;
procedure StopLanGame;
procedure ShowLanOutcome;
function LanSimulationPaused: Boolean;

implementation

uses Windows, Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, Messages, StdCtrls, SysUtils,
  BAUMENU, DARSTELL, DATEN, FRAMES, GELDMENU, GFX, HDVIEW, INFOBOXU, LANCMD, LANCODE, LANINFO, LANPLAY, LANSOUND, LANSTATE, LANWORLD,
  MAP, MONITOR, SCHIRM, SESSION, UBERMENU, UEMAP2, WORLDOBJ;

const
  AllOverviewLayers = 63;
  NameAction = 'N'; { followed by the guest's name; the other actions are in LANCMD }
  MaxOverviewTiles = 128; { changed tiles worth redrawing one by one in the overview }

type
  TLanGame = class(TComponent)
  private
    StateButton, SaveButton: TButton;
    ConnectionPanel: TPanel;
    ConnectionLabel: TLabel;
    OutcomeBanner: TImage;
    Saving, WasConnected, OverviewOutdated: Boolean;
    PollTimer: TTimer;
    PreviousMessageHandler: TMessageEvent;
    LastWorldStatusSerial: LongWord;
    procedure ReturnKeyboardFocus;
    procedure ConnectGuest(Sender: TObject);
    procedure LeaveGuest(Sender: TObject);
    procedure UpdateStateButton;
    procedure Poll(Sender: TObject);
    procedure StateButtonClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FilterHostInput(var Msg: TMsg; var Handled: Boolean);
  end;

  TGameWindows = array[0..7] of TForm;
  TNews = packed record
    Outcome: Byte;
    Status: LongWord;
    FirstBalance, SecondBalance: LongInt;
  end;

var
  Game: TLanGame;
  LastNews: TNews; { as last sent }

function LanSimulationPaused: Boolean;
begin
  Result := LanGuest or (LanMatch and ((LanOutcome <> LanInProgress) or
    ((Game <> nil) and Game.Saving)));
end;

procedure TLanGame.UpdateStateButton;
var
  ConnectedNow: Boolean;

  function Local(const English, German: string): string;
  begin
    if MAP.LocaleMode = 0 then Result := German else Result := English;
  end;

begin
  if Saving then Exit;
  ConnectedNow := LANPLAY.Connected;
  if ConnectedNow and not WasConnected then
  begin
    TForm(MAP.BackgroundFormPtr).Hide;
    TForm(Owner).BringToFront;
  end;
  if LanGuest then
  begin
    if WorldError = '' then ConnectionLabel.Caption := LANPLAY.GuestStatus
    else ConnectionLabel.Caption := Local('Game state rejected (', 'Spielstand abgelehnt (') + WorldError + ')';
    if not ConnectedNow and WasConnected then LastWorldStatusSerial := 0;
    ConnectionPanel.Visible := not ConnectedNow;
  end;
  WasConnected := ConnectedNow;
  StateButton.Enabled := LanOutcome <> LanInProgress;
  StateButton.Visible := StateButton.Enabled or not ConnectedNow;
  if StateButton.Enabled then StateButton.Caption := Local('Leave LAN game', 'LAN-Spiel verlassen')
  else if LanGuest then StateButton.Caption := Local('LAN connection', 'LAN-Verbindung')
  else StateButton.Caption := Local('Waiting for player 2', 'Warte auf Spieler 2');
end;

procedure TLanGame.Poll(Sender: TObject);
begin
  UpdateStateButton;
  RefreshNetworkStatus;
  { Until the host's world has it. }
  if LANPLAY.GuestTurn and (LanPlayerName <> '') and (TileOwnerDisplayNames[2] <> LanPlayerName) then
    LANPLAY.SendAction(NameAction + LanPlayerName);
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
  if Saving then Exit;
  Saving := True;
  LANPLAY.InvalidateGuestTurn;
  Dialog := TSaveDialog.Create(nil);
  try
    Dialog.Title := SaveButton.Caption;
    Dialog.Filter := 'Holiday Island LAN (*.lan)|*.lan';
    Dialog.DefaultExt := 'lan';
    Dialog.InitialDir := MAP.MapScenarioSoundPaths.MapDirectory;
    Dialog.FileName := 'Holiday.lan';
    Dialog.Options := [ofOverwritePrompt, ofPathMustExist, ofNoChangeDir];
    if Dialog.Execute then
      try
        SaveLanGame(Dialog.FileName);
        DATEN.StatusMessageTicks := 30;
        if MAP.LocaleMode = 0 then GFX.DrawStatusText('LAN-Spiel gespeichert')
        else GFX.DrawStatusText('LAN game saved');
      except
        on E: Exception do MessageDlg(E.Message, mtError, [mbOK], 0);
      end;
  finally
    Dialog.Free;
    Saving := False;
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
  if MAP.LocaleMode = 0 then
    if LanOutcome = LanDraw then Text := 'LAN-Spiel beendet - unentschieden'
    else Text := TileOwnerDisplayNames[LanOutcome] + ' gewinnt das LAN-Spiel'
  else
    if LanOutcome = LanDraw then Text := 'LAN match ended in a draw'
    else Text := TileOwnerDisplayNames[LanOutcome] + ' wins the LAN match';
  Banner := Game.OutcomeBanner;
  Banner.Width := GFX.MinInt32(448 * UIScale, Main.ClientWidth - 16 * UIScale);
  Banner.Height := 40 * UIScale;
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
end;

procedure ListGameWindows(var GameForms: TGameWindows);
begin
  GameForms[0] := TForm(MAP.MainScreenFormPtr);
  GameForms[1] := TForm(MAP.BuildMenuFormPtr);
  GameForms[2] := TForm(MAP.FinanceMenuFormPtr);
  GameForms[3] := TForm(MAP.OverviewMapFormPtr);
  GameForms[4] := TForm(MAP.InfoBoxFormPtr);
  GameForms[5] := TForm(MAP.CompassFormPtr);
  GameForms[6] := TForm(GFX.PPointerSlot(@MAP.SabotageWindowStorage)^);
  GameForms[7] := TForm(GFX.PPointerSlot(@MAP.MenuWindowOffset)^);
end;

function ApplyGuestState(const State, Previous: AnsiString; Changes: TLanCoder): Boolean; forward;

procedure TLanGame.ConnectGuest(Sender: TObject);
begin
  LANPLAY.StopGuest;
  WorldError := '';
  LANPLAY.StartGuest(LanJoinAddress, ApplyGuestState, LANWORLD.ShowFigures, LANSOUND.PlayFromHost, MAP.LocaleMode = 0);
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
        if (Msg.lParam and $40000000) = 0 then SaveButtonClick(nil);
        Handled := True;
      end
      else if (Msg.message = WM_KEYDOWN) and (Msg.wParam = VK_F8) and (GetKeyState(VK_CONTROL) < 0) then
        Exit { the performance display changes nothing in the game }
      else if IsNetworkControlClick(Msg) then Exit
      else if LanOutcome <> LanInProgress then Handled := True;
      Exit;
    end;
end;

procedure CaptureNews(var News: TNews);
begin
  FillChar(News, SizeOf(News), 0);
  News.Outcome := LanOutcome;
  News.Status := GFX.LanCompanyStatusSerial;
  News.FirstBalance := ActorLedgerAndWave.Balances[1];
  News.SecondBalance := ActorLedgerAndWave.Balances[2];
end;

procedure CaptureGameState(var State: AnsiString; var GuestMayAct: Boolean);
begin
  LANWORLD.CaptureWorld(State);
  GuestMayAct := LANPLAY.Connected and not LanSimulationPaused;
  CaptureNews(LastNews);
end;

{ Money moved, the game ended or a message came up. The rest may wait for the next full message. }
function NewsIsUrgent: Boolean;
var
  News: TNews;
begin
  CaptureNews(News);
  Result := not CompareMem(@News, @LastNews, SizeOf(News));
end;

function ApplyGuestState(const State, Previous: AnsiString; Changes: TLanCoder): Boolean;
var
  PreviousOutcome: Byte;
  Info: ^INFOBOXU.TInfoBoxState;
  Overview: UEMAP2.POverviewWindowView;
  BuildMenu: BAUMENU.PBuildMenuState;
  Main: THauptschirm;
  I: Integer;
begin
  PreviousOutcome := LanOutcome;
  Result := LANWORLD.ApplyWorld(State, Previous, Changes);
  if not Result then
  begin
    OutputDebugString(PChar(AnsiString('Holiday Island LAN: game state rejected (' + WorldError + ')')));
    Exit;
  end;
  if WorldStatusSerial <> Game.LastWorldStatusSerial then
  begin
    Game.LastWorldStatusSerial := WorldStatusSerial;
    if WorldStatusSerial <> 0 then
      case WorldStatusCode of
        0:
          if ((WorldStatusLocale = 0) = (MAP.LocaleMode = 0)) or (WorldStatus = '') then
          begin
            GFX.DrawStatusText(WorldStatus);
            DATEN.StatusMessageTicks := 20;
          end;
        $FFFF: GFX.ShowTileStatusMessage(WorldStatusTileY, WorldStatusTileX);
      else
        GFX.ShowStatusMessage(WorldStatusCode);
      end;
  end;
  if WorldBalanceChanged then WORLDOBJ.AdjustActorBalance(0, ActiveCompany);
  if WorldDateChanged then
    GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
  Main := THauptschirm(MAP.MainScreenFormPtr);
  Overview := MAP.OverviewMapFormPtr;
  Game.OverviewOutdated := Game.OverviewOutdated or WorldMapChanged or
    ((WorldTileCount > 0) and not TForm(Overview).Visible);
  if WorldMapChanged then RedrawMainMap(nil)
  else
  begin
    if WorldTileCount > MaxOverviewTiles then Game.OverviewOutdated := True;
    DARSTELL.HoldMapColumns;
    for I := 0 to WorldTileCount - 1 do
      with WorldTiles[I] do
      begin
        if Terrain then
        begin
          DARSTELL.RedrawMapBetweenPoints(GFX.MaxInt32(X - 1, 0), GFX.MaxInt32(Y - 1, 0),
            GFX.MinInt32(X + 1, LanSide - 1), GFX.MinInt32(Y + 1, LanSide - 1));
          Game.OverviewOutdated := True;
        end
        else if not RatingOnly or (DATEN.MapOverlayFlags[1] <> 0) then DARSTELL.RedrawMapRect(X, Y, 1, 1);
        if not Game.OverviewOutdated then
          UEMAP2.RedrawOverviewMapCellRect(AllOverviewLayers, X, Y, X, Y, 1, Overview);
      end;
    DARSTELL.DrawHeldMapColumns;
  end;
  if TForm(Overview).Visible and (Game.OverviewOutdated or (WorldTileCount > 0)) then
  begin
    if Game.OverviewOutdated then UEMAP2.RedrawWholeOverview(Overview^);
    Game.OverviewOutdated := False;
    TImage(Overview^.MapImage).Invalidate;
  end;
  { The next frame or tick draws the map with its figures. }
  if (WorldMapChanged or (WorldTileCount > 0)) and not (SmoothFrames and Main.AnimationsTimer.Enabled) then
    Main.Hauptbild.Invalidate;
  UBERMENU.RefreshMenu;
  BuildMenu := MAP.BuildMenuFormPtr;
  if WorldRulesChanged and (BuildMenu^.ActiveToolLayoutShown <> 0) then
  begin
    BAUMENU.DrawSelectedBuildingDetails(BuildMenu^);
    BuildMenu^.MenuImage.Refresh;
  end;
  Info := MAP.InfoBoxFormPtr;
  if Info^.InfoBoxActive <> 0 then
    if LanOutcome <> LanInProgress then INFOBOXU.HideInfoBox(Info)
    else INFOBOXU.RefreshLanInfoBox(Info^);
  if LanOutcome <> PreviousOutcome then
  begin
    Game.OutcomeBanner.Visible := False;
    ShowLanOutcome;
  end;
end;

{ Both players act at any time. The host acts as company 2 while it carries out what the guest did, and must not lose
  what its own player is doing. }
function ApplyGuestAction(const Action: AnsiString): Boolean;
var
  SavedInput: MAP.TPointerInputState;
  SavedDrag: Byte;
  Name: string;
begin
  Result := True;
  if (Action <> '') and (Action[1] = NameAction) then
  begin
    Name := CleanPlayerName(Copy(Action, 2, 255));
    if Name = '' then Exit;
    TileOwnerDisplayNames[2] := Name;
    PlayerNames[1] := Name;
    Exit;
  end;
  if (Game = nil) or not LANPLAY.Connected or LanSimulationPaused then Exit;
  SavedInput := MAP.PointerInput;
  SavedDrag := MAP.DragPreviewActiveFlag;
  ActiveCompany := 2;
  try
    Result := LANCMD.ApplyLanCommand(Action);
  finally
    ActiveCompany := 1;
    MAP.PointerInput := SavedInput;
    MAP.DragPreviewActiveFlag := SavedDrag;
  end;
end;

procedure StartLanGame;
var
  Main: THauptschirm;
  RetryButton, LeaveButton: TButton;
  CenterX, CenterY: Integer;
begin
  if not LanMatch or (Game <> nil) then Exit;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  Game := TLanGame.Create(Main);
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
    if MAP.LocaleMode = 0 then
    begin
      RetryButton.Caption := 'Erneut verbinden';
      LeaveButton.Caption := 'Verlassen';
    end
    else
    begin
      RetryButton.Caption := 'Reconnect';
      LeaveButton.Caption := 'Leave';
    end;
  end
  else
  begin
    Game.SaveButton := TButton.Create(Game);
    Game.SaveButton.Parent := Main;
    Game.SaveButton.SetBounds(Main.ClientWidth - 174 * UIScale, 0, 150 * UIScale, 16 * UIScale);
    if MAP.LocaleMode = 0 then Game.SaveButton.Caption := 'LAN-Spiel speichern'
    else Game.SaveButton.Caption := 'Save LAN game';
    Game.SaveButton.OnClick := Game.SaveButtonClick;
    Game.SaveButton.TabStop := False;
  end;
  Game.OutcomeBanner := TImage.Create(Game);
  Game.OutcomeBanner.Parent := Main;
  Game.OutcomeBanner.Visible := False;
  Game.PollTimer := TTimer.Create(Game);
  Game.PollTimer.Interval := 250;
  Game.PollTimer.OnTimer := Game.Poll;
  CreateNetworkStatus(Game);
  if LanGuest then Game.ConnectGuest(nil)
  else
  begin
    GFX.LanCompanyStatus := '';
    GFX.LanCompanyStatusCode := 0;
    GFX.LanCompanyStatusSerial := 0;
    Game.PreviousMessageHandler := Application.OnMessage;
    Application.OnMessage := Game.FilterHostInput;
    LANPLAY.StartHost(LanHostAddress, Main.Handle, CaptureGameState, LANWORLD.CaptureFigures, NewsIsUrgent, ApplyGuestAction,
      MAP.LocaleMode = 0);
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
end;

end.
