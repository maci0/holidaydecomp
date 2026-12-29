unit LANINFO;
{ What the main window shows of a LAN game: a line in the game's message strip while that is empty, and a key with two
  joined computers after the tool buttons,
    where the window is wide enough. A click on either opens the Ctrl+F8 display. }
interface

uses Windows, Classes;

procedure CreateNetworkStatus(Owner: TComponent);
procedure RefreshNetworkStatus;
{ The two controls stay usable after the end of the game. }
function IsNetworkControlClick(const Msg: TMsg): Boolean;

implementation

uses Controls, Graphics, Messages, SysUtils, DATEN, PLUSVIEW, LANPLAY, LANSTATE, MAP, PERFVIEW, SCHIRM;

const
  RateSeconds = 10; { matches LANPLAY.StateInterval }
  RateSamples = 4 * RateSeconds;
  KeySize = 25;
  { A piece of wood between two groups of tool buttons in BUTTOFF.BMP. }
  GapLeft = 75;
  GapWidth = 13;
  LightSize = 8;
  Good = TColor($0030B030);
  Waiting = TColor($0020C0F0);
  Lost = TColor($003030E0);

type
  TNetworkControl = class(TGraphicControl)
  protected
    procedure Click; override;
  public
    destructor Destroy; override;
  end;
  TStatusLine = class(TNetworkControl)
  protected
    procedure Paint; override;
  end;
  { Wood as between the groups of tool buttons, then the key. }
  TNetworkKey = class(TNetworkControl)
  private
    FStates: TBitmap; { of tools/render_hd_art.py: Good, Waiting and Lost from the top, for each style of buttons }
  protected
    procedure Paint; override;
  public
    constructor Create(Owner: TComponent); override;
    destructor Destroy; override;
  end;

var
  StatusLine, Key: TNetworkControl;
  LightColor: TColor;
  Totals: array[0..RateSamples - 1] of Integer; { bytes in both directions at the last refreshes }
  NextTotal: Integer;

destructor TNetworkControl.Destroy;
begin
  if StatusLine = Self then StatusLine := nil;
  if Key = Self then Key := nil;
  inherited Destroy;
end;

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

constructor TNetworkKey.Create(Owner: TComponent);
const
  Names: array[1..2] of PChar = ('KEYS1', 'KEYS2');
begin
  inherited Create(Owner);
  ControlStyle := ControlStyle + [csOpaque];
  FStates := TBitmap.Create;
  FStates.LoadFromResourceName(HInstance, Names[UIScale]);
end;

destructor TNetworkKey.Destroy;
begin
  FStates.Free;
  inherited Destroy;
end;

procedure TNetworkKey.Paint;
var
  Buttons: HDC;
  Edge: TColorRef;
  Side, Style, State: Integer;
begin
  Side := KeySize * UIScale;
  Buttons := TBitmap(SharedBitmapSlots.DisabledButtonBitmap).Canvas.Handle;
  StretchBlt(Canvas.Handle, 0, 0, GapWidth * UIScale, Side, Buttons, GapLeft, 0, GapWidth, KeySize, SRCCOPY);
  { The original buttons are gray, those of the free graphics have a brass rim. }
  Edge := GetPixel(Buttons, 0, KeySize div 2);
  Style := Ord(GetRValue(Edge) = GetBValue(Edge));
  if LightColor = Good then State := 0
  else if LightColor = Waiting then State := 1
  else State := 2;
  BitBlt(Canvas.Handle, GapWidth * UIScale, 0, Side, Side, FStates.Canvas.Handle, Style * Side, State * Side, SRCCOPY);
end;

procedure RefreshNetworkStatus;
var
  Total, Rate: Integer;
  Text: string;
  Color: TColor;
begin
  if StatusLine = nil then Exit;
  Total := LANPLAY.Traffic.Sent.Bytes + LANPLAY.Traffic.Received.Bytes;
  Rate := (Total - Totals[NextTotal]) div RateSeconds;
  Totals[NextTotal] := Total;
  NextTotal := (NextTotal + 1) mod RateSamples;
  if LANPLAY.Connected then
  begin
    Color := Good;
    if Rate < 1024 then Text := IntToStr(Rate) + ' B/s' else Text := Format('%.1f KB/s', [Rate / 1024]);
    if LANPLAY.Traffic.Pings > 0 then Text := Text + Format(', %.0f ms', [LANPLAY.Traffic.PingMicroseconds / 1000]);
    Text := PLUSVIEW.LocalText('Connected, ', 'Verbunden, ') + Text;
    if LANPLAY.Silence > 0 then
    begin
      Color := Waiting;
      Text := PLUSVIEW.LocalText('No answer for ', 'Keine Antwort seit ') + IntToStr(LANPLAY.Silence div 1000) + ' s';
    end
    else if LANPLAY.Traffic.Desyncs > 0 then
    begin
      Color := Waiting;
      Text := Text + PLUSVIEW.LocalText(', desync (', ', Abweichung (') + IntToStr(LANPLAY.Traffic.Desyncs) + ')';
    end;
  end
  else if LANPLAY.IsGuest or (LanOutcome <> LanInProgress) then
  begin
    Color := Lost;
    Text := PLUSVIEW.LocalText('Not connected', 'Nicht verbunden');
  end
  else
  begin
    Color := Waiting;
    Text := PLUSVIEW.LocalText('Waiting for player 2', 'Warte auf Spieler 2');
  end;
  StatusLine.Visible := DATEN.StatusMessageTicks = 0;
  if (Text = StatusLine.Caption) and (Color = LightColor) then Exit;
  if (Key <> nil) and (Color <> LightColor) then Key.Invalidate;
  LightColor := Color;
  StatusLine.Caption := Text;
  StatusLine.Invalidate;
end;

procedure CreateNetworkStatus(Owner: TComponent);
var
  Main: THauptschirm;
  Left, I, InitialTotal: Integer;
begin
  Main := THauptschirm(MainScreenFormPtr);
  InitialTotal := LANPLAY.Traffic.Sent.Bytes + LANPLAY.Traffic.Received.Bytes;
  for I := Low(Totals) to High(Totals) do Totals[I] := InitialTotal;
  NextTotal := 0;
  StatusLine := TStatusLine.Create(Owner);
  StatusLine.Parent := Main;
  StatusLine.BoundsRect := Main.Statusimage.BoundsRect;
  StatusLine.Canvas.Font.Name := 'Arial';
  StatusLine.Canvas.Font.Height := -11 * UIScale;
  StatusLine.Cursor := crHandPoint;
  Key := nil;
  Left := Main.ButtonImage.Left + Main.ButtonImage.Width;
  if Left + (GapWidth + KeySize) * UIScale <= Main.ClientWidth then
  begin
    Key := TNetworkKey.Create(Owner);
    Key.Parent := Main;
    Key.SetBounds(Left, Main.ButtonImage.Top, (GapWidth + KeySize) * UIScale, KeySize * UIScale);
    Key.Cursor := crHandPoint;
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
    (Msg.hwnd = THauptschirm(MainScreenFormPtr).Handle) and (Under(StatusLine) or Under(Key));
end;

end.
