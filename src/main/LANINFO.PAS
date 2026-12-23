unit LANINFO;
{ What the main window shows of a LAN game: a line in the game's message strip while that is empty, and a network icon
  beside the tool buttons, where the window is wide enough. A click on either opens the Ctrl+F8 display. }
interface

{$IFDEF MULTIPLAYER}
uses Windows, Classes;

procedure CreateNetworkStatus(Owner: TComponent);
procedure RefreshNetworkStatus;
{ The two controls stay usable while the other player has the turn. }
function IsNetworkControlClick(const Msg: TMsg): Boolean;
{$ENDIF}

implementation

{$IFDEF MULTIPLAYER}
uses Controls, ExtCtrls, Graphics, Messages, SysUtils, DATEN, HDVIEW, LANPLAY, LANSTATE, MAP, PERFVIEW, SCHIRM;

const
  RateSamples = 8; { two seconds }
  IconSize = 24;
  LightSize = 8;
  Good = TColor($0030B030);
  Waiting = TColor($0020C0F0);
  Lost = TColor($003030E0);

type
  TNetworkControl = class(TGraphicControl)
  protected
    procedure Click; override;
  end;
  TStatusLine = class(TNetworkControl)
  protected
    procedure Paint; override;
  end;
  TNetworkIcon = class(TNetworkControl)
  protected
    procedure Paint; override;
  end;

var
  StatusLine, Icon: TNetworkControl;
  LightColor: TColor;
  Totals: array[0..RateSamples - 1] of Integer; { bytes in both directions at the last refreshes }
  NextTotal: Integer;

procedure TNetworkControl.Click;
begin
  inherited Click;
  TogglePerformanceView(THauptschirm(MainScreenFormPtr).Hauptbild);
end;

procedure TStatusLine.Paint;
var
  Top: Integer;
begin
  Top := (Height - LightSize * UIScale) div 2;
  Canvas.Pen.Color := clBlack;
  Canvas.Brush.Color := LightColor;
  Canvas.Ellipse(4 * UIScale, Top, (4 + LightSize) * UIScale, Top + LightSize * UIScale);
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut((8 + LightSize) * UIScale, (Height - Canvas.TextHeight(Caption)) div 2, Caption);
end;

{ Two joined screens. }
procedure TNetworkIcon.Paint;

  procedure Box(Left, Top, Right, Bottom: Integer; Color: TColor);
  begin
    Canvas.Brush.Color := Color;
    Canvas.FillRect(Rect(Left * UIScale, Top * UIScale, Right * UIScale, Bottom * UIScale));
  end;

  procedure ComputerAt(X, Y: Integer);
  begin
    Box(X, Y, X + 11, Y + 8, clBlack);
    Box(X + 1, Y + 1, X + 10, Y + 7, clWhite);
    Box(X + 2, Y + 2, X + 9, Y + 6, LightColor);
    Box(X + 4, Y + 8, X + 7, Y + 9, clBlack);
    Box(X + 2, Y + 9, X + 9, Y + 10, clBlack);
  end;

begin
  Box(0, 0, IconSize, IconSize, clBlack);
  Box(1, 1, IconSize - 1, IconSize - 1, TColor($00C8E0F0));
  Box(7, 12, 8, 18, clBlack);
  Box(7, 17, 12, 18, clBlack);
  ComputerAt(2, 2);
  ComputerAt(11, 12);
end;

procedure RefreshNetworkStatus;
var
  Total, Rate: Integer;
  Text: string;
  Color: TColor;

  function Local(const English, German: string): string;
  begin
    if LocaleMode = 0 then Result := German else Result := English;
  end;

begin
  if StatusLine = nil then Exit;
  Total := LANPLAY.Traffic.Sent.Bytes + LANPLAY.Traffic.Received.Bytes;
  Rate := (Total - Totals[NextTotal]) div 2;
  Totals[NextTotal] := Total;
  NextTotal := (NextTotal + 1) mod RateSamples;
  if LANPLAY.Connected then
  begin
    Color := Good;
    if Rate < 1024 then Text := IntToStr(Rate) + ' B/s' else Text := Format('%.1f KB/s', [Rate / 1024]);
    if LANPLAY.IsGuest and (LANPLAY.Traffic.Answers > 0) then
      Text := Text + Format(', %s %.1f ms', [Local('answer', 'Antwort'), LANPLAY.Traffic.AnswerMicroseconds / 1000]);
    Text := Local('Connected, ', 'Verbunden, ') + Text;
  end
  else if LANPLAY.IsGuest or (LanOutcome <> LanInProgress) then
  begin
    Color := Lost;
    Text := Local('Not connected', 'Nicht verbunden');
  end
  else
  begin
    Color := Waiting;
    Text := Local('Waiting for player 2', 'Warte auf Spieler 2');
  end;
  StatusLine.Visible := DATEN.StatusMessageTicks = 0;
  if (Text = StatusLine.Caption) and (Color = LightColor) then Exit;
  if (Icon <> nil) and (Color <> LightColor) then Icon.Invalidate;
  LightColor := Color;
  StatusLine.Caption := Text;
  StatusLine.Invalidate;
end;

procedure CreateNetworkStatus(Owner: TComponent);
var
  Main: THauptschirm;
  Left: Integer;
begin
  Main := THauptschirm(MainScreenFormPtr);
  StatusLine := TStatusLine.Create(Owner);
  StatusLine.Parent := Main;
  StatusLine.BoundsRect := Main.Statusimage.BoundsRect;
  StatusLine.Canvas.Font.Name := 'Arial';
  StatusLine.Canvas.Font.Height := -11 * UIScale;
  StatusLine.Cursor := crHandPoint;
  Icon := nil;
  Left := Main.ButtonImage.Left + Main.ButtonImage.Width + 4 * UIScale;
  if Left + IconSize * UIScale <= Main.ClientWidth then
  begin
    Icon := TNetworkIcon.Create(Owner);
    Icon.Parent := Main;
    Icon.SetBounds(Left, Main.ButtonImage.Top, IconSize * UIScale, IconSize * UIScale);
    Icon.Cursor := crHandPoint;
  end;
  RefreshNetworkStatus;
end;

function IsNetworkControlClick(const Msg: TMsg): Boolean;

  function Under(Control: TControl): Boolean;
  begin
    Result := (Control <> nil) and Control.Visible and
      PtInRect(Control.BoundsRect, Point(LoWord(Msg.lParam), HiWord(Msg.lParam)));
  end;

begin
  Result := ((Msg.message = WM_LBUTTONDOWN) or (Msg.message = WM_LBUTTONUP)) and
    (Msg.hwnd = THauptschirm(MainScreenFormPtr).Handle) and (Under(StatusLine) or Under(Icon));
end;
{$ENDIF}

end.
