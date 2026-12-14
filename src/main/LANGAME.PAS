unit LANGAME;

interface

uses Windows;

procedure StartLanGame;
procedure StopLanGame;
procedure ShowLanOutcome;
function LanSimulationPaused: Boolean;
function GetCursorPos(var Position: TPoint): BOOL;

implementation

uses Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, Messages, StdCtrls, SysUtils,
  DATEN, GELDMENU, GFX, HDVIEW, INFOBOXU, LANPLAY, LANSTATE, MAP, MONITOR, SCHIRM, SESSION,
  UBERMENU, UEMAP2, WORLDOBJ;

type
  TLanGame = class(TComponent)
  private
    TurnButton, SaveButton: TButton;
    OutcomeBanner: TImage;
    Saving, WasConnected: Boolean;
    PollTimer: TTimer;
    PressedImage: TImage;
    PressedButton: TMouseButton;
    RemotePointer: TPoint;
    FrameWidth, FrameHeight: Integer;
    procedure ChangeTurn(Company: Byte);
    procedure UpdateTurnButton(Sender: TObject);
    procedure TurnButtonClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FilterHostInput(var Msg: TMsg; var Handled: Boolean);
  end;

  TGameWindows = array[0..7] of TForm;

var
  Game: TLanGame;

function GetCursorPos(var Position: TPoint): BOOL;
begin
  if (Game <> nil) and (ActiveCompany = 2) then
  begin
    Position := Game.RemotePointer;
    Result := True;
  end
  else
    Result := Windows.GetCursorPos(Position);
end;

function LanSimulationPaused: Boolean;
begin
  Result := LanMatch and (LanWaitingForGuest or (LanOutcome <> LanInProgress) or
    ((Game <> nil) and Game.Saving));
end;

procedure TLanGame.UpdateTurnButton(Sender: TObject);
var
  ConnectedNow: Boolean;
begin
  if Saving then Exit;
  ConnectedNow := LANPLAY.Connected;
  if ConnectedNow and not WasConnected then
  begin
    LanWaitingForGuest := False;
    TForm(MAP.BackgroundFormPtr).Hide;
    TForm(Owner).BringToFront;
  end;
  WasConnected := ConnectedNow;
  if (ActiveCompany = 2) and not ConnectedNow and not LanWaitingForGuest and
    (LanOutcome = LanInProgress) then ChangeTurn(1);
  TurnButton.Enabled := ConnectedNow or LanWaitingForGuest or (LanOutcome <> LanInProgress);
  if MAP.LocaleMode = 0 then
    if LanOutcome <> LanInProgress then TurnButton.Caption := 'LAN-Spiel verlassen'
    else if LanWaitingForGuest then TurnButton.Caption := 'Warte | Zug zur'#$FC'ckholen'
    else if ActiveCompany = 2 then TurnButton.Caption := 'Spieler 2 | Zug zur'#$FC'ckholen'
    else if ConnectedNow then TurnButton.Caption := 'Spieler 1 | Zug abgeben'
    else TurnButton.Caption := 'Warte auf Spieler 2'
  else
    if LanOutcome <> LanInProgress then TurnButton.Caption := 'Leave LAN game'
    else if LanWaitingForGuest then TurnButton.Caption := 'Waiting | Reclaim turn'
    else if ActiveCompany = 2 then TurnButton.Caption := 'Player 2 | Reclaim turn'
    else if ConnectedNow then TurnButton.Caption := 'Player 1 | Pass turn'
    else TurnButton.Caption := 'Waiting for player 2';
end;

procedure TLanGame.ChangeTurn(Company: Byte);
var
  Main: THauptschirm;
  BusinessList: Pointer;
begin
  LANPLAY.InvalidateGuestTurn;
  LanWaitingForGuest := False;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  PressedImage := nil;
  MAP.DragPreviewActiveFlag := 0;
  Main.NSScrollBildMouseUp(Main.NSScrollbild, mbLeft, [], 0, 0);
  Main.WOScrollBildMouseUp(Main.WOScrollbild, mbLeft, [], 0, 0);
  if TInfoBoxState(MAP.InfoBoxFormPtr^).InfoBoxActive <> 0 then HideInfoBox(MAP.InfoBoxFormPtr);
  MAP.WindowUiState.InfoBoxLatched := 0;
  BusinessList := GFX.PPointerSlot(@MAP.MenuWindowOffset)^;
  if TForm(BusinessList).Visible then
  begin
    UBERMENU.HideMenu(BusinessList);
    UBERMENU.ReleaseMenuResources(BusinessList);
  end;
  MAP.MainMenuItemIndex := 22;
  SESSION.ToggleSelectedModeButton;
  RemotePointer := Main.Hauptbild.ClientToScreen(Point(Main.Hauptbild.Width div 2, Main.Hauptbild.Height div 2));
  ActiveCompany := Company;
  PFinanceInteractionView(MAP.FinanceMenuFormPtr)^.PressedButton := 17;
  GELDMENU.SelectLanFinanceCompany;
  WORLDOBJ.AdjustActorBalance(0, ActiveCompany);
  RedrawMainMap(nil);
  UpdateTurnButton(nil);
end;

procedure TLanGame.TurnButtonClick(Sender: TObject);
begin
  if LanOutcome <> LanInProgress then TForm(MAP.EndFormPtr).Show
  else if LANPLAY.Connected or LanWaitingForGuest then ChangeTurn(3 - ActiveCompany);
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
  LANPLAY.InvalidateGuestTurn;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if MAP.LocaleMode = 0 then
    if LanOutcome = LanDraw then Text := 'LAN-Spiel beendet - unentschieden'
    else Text := LanCompanyName(LanOutcome) + ' gewinnt das LAN-Spiel'
  else
    if LanOutcome = LanDraw then Text := 'LAN match ended in a draw'
    else Text := LanCompanyName(LanOutcome) + ' wins the LAN match';
  Banner := Game.OutcomeBanner;
  Banner.Width := 384 * UIScale;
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
  Game.UpdateTurnButton(nil);
end;

function VisibleGameWindows(var WindowsInOrder: TGameWindows): Integer;
var
  GameForms: TGameWindows;
  Window: HWND;
  I: Integer;
begin
  GameForms[0] := TForm(MAP.MainScreenFormPtr);
  GameForms[1] := TForm(MAP.BuildMenuFormPtr);
  GameForms[2] := TForm(MAP.FinanceMenuFormPtr);
  GameForms[3] := TForm(MAP.OverviewMapFormPtr);
  GameForms[4] := TForm(MAP.InfoBoxFormPtr);
  GameForms[5] := TForm(MAP.CompassFormPtr);
  GameForms[6] := TForm(GFX.PPointerSlot(@MAP.SabotageWindowStorage)^);
  GameForms[7] := TForm(GFX.PPointerSlot(@MAP.MenuWindowOffset)^);
  Result := 0;
  Window := GetTopWindow(0);
  while (Window <> 0) and (Result < Length(WindowsInOrder)) do
  begin
    for I := Low(GameForms) to High(GameForms) do
      if GameForms[I].Visible and (GameForms[I].ClientHeight > 0) and
        GameForms[I].HandleAllocated and (GameForms[I].Handle = Window) then
      begin
        WindowsInOrder[Result] := GameForms[I];
        Inc(Result);
        Break;
      end;
    Window := GetWindow(Window, GW_HWNDNEXT);
  end;
end;

procedure TLanGame.FilterHostInput(var Msg: TMsg; var Handled: Boolean);
var
  Window: HWND;
  GameForms: TGameWindows;
  I, Count: Integer;
begin
  if Saving or ((Msg.hwnd = SaveButton.Handle) or (Msg.hwnd = TurnButton.Handle)) then Exit;
  if not (((Msg.message >= WM_KEYDOWN) and (Msg.message <= WM_SYSDEADCHAR)) or
    ((Msg.message >= WM_MOUSEFIRST) and (Msg.message <= WM_MOUSELAST))) then Exit;
  Window := Msg.hwnd;
  while (Window <> 0) and ((GetWindowLong(Window, GWL_STYLE) and WS_CHILD) <> 0) do
    Window := GetParent(Window);
  Count := VisibleGameWindows(GameForms);
  for I := 0 to Count - 1 do
    if Window = GameForms[I].Handle then
    begin
      if (Msg.message = WM_KEYDOWN) and (Msg.wParam = Ord('S')) and (GetKeyState(VK_CONTROL) < 0) then
      begin
        if (Msg.lParam and $40000000) = 0 then SaveButtonClick(nil);
        Handled := True;
      end
      else if (ActiveCompany = 2) or (LanOutcome <> LanInProgress) then
      begin
        Handled := True;
        if (LanOutcome = LanInProgress) and (Msg.message = WM_KEYDOWN) and
          (Msg.wParam = VK_TAB) and (GetKeyState(VK_CONTROL) < 0) then ChangeTurn(1);
      end;
      Exit;
    end;
end;

procedure CaptureGameFrame(Frame: Graphics.TBitmap; var GuestTurn: Boolean);
var
  Main: THauptschirm;
  WindowsInOrder: TGameWindows;
  Form: TForm;
  Image: TImage;
  Origin, Offset: TPoint;
  FormIndex, ControlIndex: Integer;
  Scale: Extended;
  Target: TRect;

  function ScaleBounds(const Bounds: TRect): TRect;
  begin
    Result.Left := MulDiv(Bounds.Left, Frame.Width, Main.ClientWidth);
    Result.Right := MulDiv(Bounds.Right, Frame.Width, Main.ClientWidth);
    Result.Top := MulDiv(Bounds.Top, Frame.Height, Main.ClientHeight);
    Result.Bottom := MulDiv(Bounds.Bottom, Frame.Height, Main.ClientHeight);
  end;

begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  GuestTurn := False;
  if not Main.Visible or (Main.ClientHeight < 480) then
  begin
    Frame.Width := 0;
    Exit;
  end;
  Scale := 1;
  if Main.ClientWidth > LanMaxFrameWidth then Scale := LanMaxFrameWidth / Main.ClientWidth;
  if Main.ClientHeight * Scale > LanMaxFrameHeight then Scale := LanMaxFrameHeight / Main.ClientHeight;
  Frame.PixelFormat := pf24bit;
  Frame.Width := Trunc(Main.ClientWidth * Scale);
  Frame.Height := Trunc(Main.ClientHeight * Scale);
  Game.FrameWidth := Frame.Width;
  Game.FrameHeight := Frame.Height;
  Frame.Canvas.Brush.Color := Main.Color;
  Frame.Canvas.FillRect(Rect(0, 0, Frame.Width, Frame.Height));
  Origin := Main.ClientOrigin;
  for FormIndex := VisibleGameWindows(WindowsInOrder) - 1 downto 0 do
  begin
    Form := WindowsInOrder[FormIndex];
    Offset := Form.ClientOrigin;
    Dec(Offset.X, Origin.X);
    Dec(Offset.Y, Origin.Y);
    SaveDC(Frame.Canvas.Handle);
    try
      Target := ScaleBounds(Rect(Offset.X, Offset.Y, Offset.X + Form.ClientWidth, Offset.Y + Form.ClientHeight));
      IntersectClipRect(Frame.Canvas.Handle, Target.Left, Target.Top, Target.Right, Target.Bottom);
      for ControlIndex := 0 to Form.ControlCount - 1 do
        if (Form.Controls[ControlIndex] is TImage) and Form.Controls[ControlIndex].Visible then
        begin
          Image := TImage(Form.Controls[ControlIndex]);
          if (Image.Picture.Graphic = nil) or Image.Picture.Graphic.Empty then Continue;
          Target := Image.BoundsRect;
          OffsetRect(Target, Offset.X, Offset.Y);
          Frame.Canvas.StretchDraw(ScaleBounds(Target), Image.Picture.Graphic);
        end;
    finally
      RestoreDC(Frame.Canvas.Handle, -1);
    end;
  end;
  if Game.OutcomeBanner.Visible then
    Frame.Canvas.StretchDraw(ScaleBounds(Game.OutcomeBanner.BoundsRect), Game.OutcomeBanner.Picture.Bitmap);
  GuestTurn := (ActiveCompany = 2) and LANPLAY.Connected and not LanSimulationPaused;
end;

function GameImageAt(const DesktopPoint: TPoint): TImage;
var
  I: Integer;
  WindowsInOrder: TGameWindows;
  Form: TForm;
  Control: TControl;
  P: TPoint;
begin
  Result := nil;
  for I := 0 to VisibleGameWindows(WindowsInOrder) - 1 do
  begin
    Form := WindowsInOrder[I];
    P := Form.ScreenToClient(DesktopPoint);
    if not PtInRect(Form.ClientRect, P) then Continue;
    if not Form.Enabled then Exit;
    Control := Form.ControlAtPos(P, False);
    if not (Control is TImage) then Exit;
    if Form = TForm(MAP.MainScreenFormPtr) then
      with THauptschirm(Form) do
        if (Control <> Hauptbild) and (Control <> ButtonImage) and (Control <> NSScrollbild) and
          (Control <> WOScrollbild) and (Control <> eckimage) then Exit;
    if (Form = TForm(MAP.FinanceMenuFormPtr)) and (Control = TGeldmenuform(Form).UeberschriftImage) then Exit;
    if (Form = TForm(MAP.OverviewMapFormPtr)) and (Control = TUebersichtsmap2(Form).Ueberschriftbild) then Exit;
    Result := TImage(Control);
    Exit;
  end;
end;

procedure DeliverGameAction(Action, X, Y: Integer);
var
  Main: THauptschirm;
  Image, HitImage: TImage;
  Local: TPoint;
  Shift: TShiftState;
  Button: TMouseButton;
begin
  if (Game = nil) or (ActiveCompany <> 2) or not LANPLAY.Connected or LanSimulationPaused then Exit;
  if Action = LanEndTurn then
  begin
    Game.ChangeTurn(1);
    Exit;
  end;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if not Main.Visible or (X < 0) or (Y < 0) or (X >= Game.FrameWidth) or (Y >= Game.FrameHeight) then Exit;
  X := (X * Main.ClientWidth) div Game.FrameWidth;
  Y := (Y * Main.ClientHeight) div Game.FrameHeight;
  Game.RemotePointer := Main.ClientToScreen(Point(X, Y));
  HitImage := GameImageAt(Game.RemotePointer);
  Image := Game.PressedImage;
  if Image = nil then Image := HitImage;
  if Image = nil then Exit;
  Local := Image.ScreenToClient(Game.RemotePointer);
  Shift := [];
  case Action of
    LanMove:
      if Assigned(Image.OnMouseMove) then
      begin
        if Game.PressedImage <> nil then
          if Game.PressedButton = mbLeft then Shift := [ssLeft]
          else Shift := [ssRight];
        Image.OnMouseMove(Image, Shift, Local.X, Local.Y);
      end;
    LanLeftDown, LanRightDown, LanLeftDouble:
      begin
        if (Game.PressedImage <> nil) or (Image <> HitImage) then Exit;
        if Action = LanRightDown then
        begin
          if Image <> Main.Hauptbild then Exit;
          Button := mbRight;
          Shift := [ssRight];
        end
        else
        begin
          Button := mbLeft;
          Shift := [ssLeft];
          if Action = LanLeftDouble then Include(Shift, ssDouble);
        end;
        Game.PressedImage := Image;
        Game.PressedButton := Button;
        if Assigned(Image.OnMouseMove) then Image.OnMouseMove(Image, Shift, Local.X, Local.Y);
        if Assigned(Image.OnMouseDown) then Image.OnMouseDown(Image, Button, Shift, Local.X, Local.Y);
      end;
    LanLeftUp, LanRightUp:
      begin
        if Action = LanLeftUp then Button := mbLeft
        else Button := mbRight;
        if (Game.PressedImage = nil) or (Game.PressedButton <> Button) then Exit;
        Game.PressedImage := nil;
        if Assigned(Image.OnMouseUp) then Image.OnMouseUp(Image, Button, [], Local.X, Local.Y);
        if (Button = mbLeft) and (Image = HitImage) and Assigned(Image.OnClick) then Image.OnClick(Image);
      end;
  end;
end;

procedure StartLanGame;
var
  Main: THauptschirm;
begin
  if not LanMatch then Exit;
  Main := THauptschirm(MAP.MainScreenFormPtr);
  Game := TLanGame.Create(Main);
  Game.TurnButton := TButton.Create(Game);
  Game.TurnButton.Parent := Main;
  Game.TurnButton.SetBounds(24 * UIScale, 0, 216 * UIScale, 16 * UIScale);
  Game.TurnButton.OnClick := Game.TurnButtonClick;
  Game.TurnButton.TabStop := False;
  Game.TurnButton.Enabled := False;
  Game.SaveButton := TButton.Create(Game);
  Game.SaveButton.Parent := Main;
  Game.SaveButton.SetBounds(243 * UIScale, 0, 130 * UIScale, 16 * UIScale);
  if MAP.LocaleMode = 0 then Game.SaveButton.Caption := 'LAN-Spiel speichern'
  else Game.SaveButton.Caption := 'Save LAN game';
  Game.SaveButton.OnClick := Game.SaveButtonClick;
  Game.SaveButton.TabStop := False;
  Game.OutcomeBanner := TImage.Create(Game);
  Game.OutcomeBanner.Parent := Main;
  Game.OutcomeBanner.Visible := False;
  Game.PollTimer := TTimer.Create(Game);
  Game.PollTimer.Interval := 250;
  Game.PollTimer.OnTimer := Game.UpdateTurnButton;
  Application.OnMessage := Game.FilterHostInput;
  LANPLAY.StartHost(CaptureGameFrame, DeliverGameAction);
  Game.UpdateTurnButton(nil);
  ShowLanOutcome;
end;

procedure StopLanGame;
begin
  if Game = nil then Exit;
  LANPLAY.StopHost;
  Application.OnMessage := nil;
  FreeAndNil(Game);
end;

end.
