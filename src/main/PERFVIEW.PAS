unit PERFVIEW;
{ Ctrl+F8 display: graphs of the time between frames, its jitter and the drawing time and, in LAN games, of the
  network. }
interface
uses ExtCtrls;

procedure TogglePerformanceView(MapImage: TImage);
function Milliseconds: Extended;
procedure CountFrame(DrawingTime: Extended);
{ Something arrived then which the next frame shows. }
procedure CountChange(ArrivedAt: Extended);

implementation
uses {$IFDEF HD_WIN32}Windows, {$ELSE}WinTypes, WinProcs, {$ENDIF}
  Classes, Controls, Graphics, Messages, SysUtils,
  {$IFDEF MULTIPLAYER}LANPLAY, {$ENDIF}HDVIEW, MAP;

const
  SampleCount = 120;
  UpdateInterval = 250;
  UpdatesPerSecond = 1000 div UpdateInterval;
  RateSeconds = 6; { a LAN host may have nothing to tell for three seconds }
  GraphWidth = 2 * SampleCount;
  GraphHeight = 26;
  TextHeight = 14;
  Margin = 4;

type
  TSamples = record
    Values: array[0..SampleCount - 1] of Single;
    Next: Integer;
  end;

  TPerformanceView = class(TCustomControl)
  private
    Timer: TTimer;
    FrameTimes, Jitter, Drawing: TSamples;
    LastFrame, LastFrameTime: Extended;
{$IFDEF MULTIPLAYER}
    SentRate, ReceivedRate, NetworkJitter, Processing, RoundTrip, OwnDelay: TSamples;
    FirstChange: Extended; { that no frame shows yet, or 0 }
    LastTraffic: TLanTraffic;
    procedure SampleTraffic;
{$ENDIF}
    procedure Restart;
    procedure Refresh(Sender: TObject);
    procedure WMNCHitTest(var Message: TWMNCHitTest); message WM_NCHITTEST;
  protected
    procedure Paint; override;
  end;

var
  View: TPerformanceView;

function Milliseconds: Extended;
{$IFDEF HD_WIN32}
var
  Now, Frequency: Int64;
begin
  QueryPerformanceCounter(Now);
  QueryPerformanceFrequency(Frequency);
  Milliseconds := Now * 1000 / Frequency;
end;
{$ELSE}
begin
  Milliseconds := GetTickCount;
end;
{$ENDIF}

function Local(const English, German: string): string;
begin
  if MAP.LocaleMode = 0 then Local := German else Local := English;
end;

procedure Add(var Samples: TSamples; Value: Extended);
begin
  Samples.Values[Samples.Next] := Value;
  Samples.Next := (Samples.Next + 1) mod SampleCount;
end;

{ Samples are negative until they are taken. }
procedure Clear(var Samples: TSamples);
var
  I: Integer;
begin
  for I := 0 to SampleCount - 1 do Samples.Values[I] := -1;
  Samples.Next := 0;
end;

procedure Measure(const Samples: TSamples; Newest: Integer; var Mean, Highest: Extended);
var
  I, Count: Integer;
  Value: Extended;
begin
  Mean := 0;
  Highest := 0;
  Count := 0;
  for I := 1 to Newest do
  begin
    Value := Samples.Values[(Samples.Next - I + SampleCount) mod SampleCount];
    if Value >= 0 then
    begin
      Mean := Mean + Value;
      if Value > Highest then Highest := Value;
      Inc(Count);
    end;
  end;
  if Count > 0 then Mean := Mean / Count;
end;

{ Clicks go to the map below. }
procedure TPerformanceView.WMNCHitTest(var Message: TWMNCHitTest);
begin
  Message.Result := HTTRANSPARENT;
end;

procedure TPerformanceView.Restart;
begin
  Clear(FrameTimes);
  Clear(Jitter);
  Clear(Drawing);
  LastFrame := 0;
  LastFrameTime := 0;
{$IFDEF MULTIPLAYER}
  Clear(SentRate);
  Clear(ReceivedRate);
  Clear(NetworkJitter);
  Clear(Processing);
  Clear(RoundTrip);
  Clear(OwnDelay);
  FirstChange := 0;
  LastTraffic := LANPLAY.Traffic;
{$ENDIF}
end;

{$IFDEF MULTIPLAYER}
procedure TPerformanceView.SampleTraffic;
var
  Traffic: TLanTraffic;
begin
  Traffic := LANPLAY.Traffic;
  Add(SentRate, (Traffic.Sent.Bytes - LastTraffic.Sent.Bytes) * UpdatesPerSecond);
  Add(ReceivedRate, (Traffic.Received.Bytes - LastTraffic.Received.Bytes) * UpdatesPerSecond);
  if Traffic.Deviations <> LastTraffic.Deviations then
    Add(NetworkJitter, (Traffic.JitterMicroseconds - LastTraffic.JitterMicroseconds) / 1000 /
      (Traffic.Deviations - LastTraffic.Deviations));
  if Traffic.Ticks <> LastTraffic.Ticks then
    Add(Processing, (Traffic.TickMicroseconds - LastTraffic.TickMicroseconds) / (Traffic.Ticks - LastTraffic.Ticks));
  if Traffic.Pings <> LastTraffic.Pings then Add(RoundTrip, Traffic.PingMicroseconds / 1000);
  LastTraffic := Traffic;
end;
{$ENDIF}

procedure TPerformanceView.Refresh(Sender: TObject);
begin
{$IFDEF MULTIPLAYER}
  SampleTraffic;
{$ENDIF}
  Invalidate;
end;

procedure TPerformanceView.Paint;
var
  Buffer: Graphics.TBitmap;
  Y: Integer;
  Mean, Highest: Extended;

  procedure Line(const S: string);
  begin
    Buffer.Canvas.TextOut(Margin * UIScale, Y, S);
    Inc(Y, TextHeight * UIScale);
  end;

  { The scale is the highest sample on show, but at least Smallest. }
  procedure Graph(const Samples: TSamples; Color: TColor; Smallest: Extended);
  var
    I, X, Bottom: Integer;
    Scale, Value, Unused: Extended;
  begin
    Measure(Samples, SampleCount, Unused, Scale);
    if Scale < Smallest then Scale := Smallest;
    Bottom := Y + GraphHeight * UIScale;
    Buffer.Canvas.Brush.Color := $00303030;
    Buffer.Canvas.FillRect(Rect(Margin * UIScale, Y, (Margin + GraphWidth) * UIScale, Bottom));
    Buffer.Canvas.Brush.Color := Color;
    for I := 0 to SampleCount - 1 do
    begin
      Value := Samples.Values[(Samples.Next + I) mod SampleCount];
      X := (Margin + 2 * I) * UIScale;
      if Value > 0 then
        Buffer.Canvas.FillRect(Rect(X, Bottom - Round(Value / Scale * GraphHeight * UIScale), X + 2 * UIScale, Bottom));
    end;
    Buffer.Canvas.Brush.Color := clBlack;
    Y := Bottom + 2 * UIScale;
  end;

  function Rate(const Samples: TSamples): string;
  begin
    Measure(Samples, RateSeconds * UpdatesPerSecond, Mean, Highest);
    if Mean < 1024 then Rate := Format('%.0f B/s', [Mean]) else Rate := Format('%.1f KB/s', [Mean / 1024]);
  end;

begin
  Buffer := Graphics.TBitmap.Create;
  try
    Buffer.Width := Width;
    Buffer.Height := Height;
    Buffer.Canvas.Brush.Color := clBlack;
    Buffer.Canvas.FillRect(ClientRect);
    Buffer.Canvas.Font := Font;
    Y := Margin * UIScale;
    Measure(FrameTimes, SampleCount, Mean, Highest);
    if Mean > 0 then
      Line(Format('%s %.1f ms, max %.1f  (%.0f FPS)', [Local('Frame time', 'Bildzeit'), Mean, Highest, 1000 / Mean]))
    else Line(Local('Frame time', 'Bildzeit') + ' ...');
    Graph(FrameTimes, clLime, 20);
    Measure(Jitter, SampleCount, Mean, Highest);
    Line(Format('%s %.1f ms, max %.1f', [Local('Frame jitter', 'Bildschwankung'), Mean, Highest]));
    Graph(Jitter, clYellow, 5);
    Measure(Drawing, SampleCount, Mean, Highest);
    Line(Format('%s %.2f ms, max %.2f', [Local('Drawing', 'Zeichnen'), Mean, Highest]));
    Graph(Drawing, clLime, 5);
{$IFDEF MULTIPLAYER}
    Line(Format('%s %s, %d %s, %.1f KB', [Local('Sent', 'Gesendet'), Rate(SentRate), LastTraffic.Sent.Packets,
      Local('packets', 'Pakete'), LastTraffic.Sent.Bytes / 1024]));
    Graph(SentRate, clAqua, 512);
    Line(Format('%s %s, %d %s, %.1f KB', [Local('Received', 'Empfangen'), Rate(ReceivedRate), LastTraffic.Received.Packets,
      Local('packets', 'Pakete'), LastTraffic.Received.Bytes / 1024]));
    Graph(ReceivedRate, clAqua, 512);
    Measure(NetworkJitter, SampleCount, Mean, Highest);
    Line(Format('%s %.1f ms, max %.1f', [Local('Network jitter', 'Netzschwankung'), Mean, Highest]));
    Graph(NetworkJitter, clYellow, 20);
    Measure(Processing, SampleCount, Mean, Highest);
    Line(Format('%s %.0f '#181's, max %.0f', [Local('Work per tick', 'Arbeit je Tick'), Mean, Highest]));
    Graph(Processing, $000080FF, 100);
    Measure(RoundTrip, SampleCount, Mean, Highest);
    Line(Format('%s %.1f ms, max %.1f', [Local('There and back', 'Hin und zur'#252'ck'), Mean, Highest]));
    Graph(RoundTrip, $00FF80FF, 10);
    Measure(OwnDelay, SampleCount, Mean, Highest);
    Line(Format('%s %.1f ms, max %.1f', [Local('From line to picture', 'Von Leitung bis Bild'), Mean, Highest]));
    Graph(OwnDelay, $00FF80FF, 10);
    if LANPLAY.Connected then
      Line(Format('%s %.1f KB, %s %d B', [Local('World', 'Spielstand'), LastTraffic.WorldBytes / 1024,
        Local('last update', 'zuletzt'), LastTraffic.UpdateBytes]))
    else Line(Local('Not connected', 'Nicht verbunden'));
{$ENDIF}
    Canvas.Draw(0, 0, Buffer);
    Inc(Y, Margin * UIScale);
  finally
    Buffer.Free;
  end;
  if Height <> Y then Height := Y;
end;

procedure TogglePerformanceView(MapImage: TImage);
begin
  if View = nil then
  begin
    View := TPerformanceView.Create(MapImage.Owner);
    View.Visible := False;
    View.ControlStyle := View.ControlStyle + [csOpaque];
    View.SetBounds(MapImage.Left + Margin * UIScale, MapImage.Top + Margin * UIScale,
      (GraphWidth + 2 * Margin) * UIScale, 2 * (TextHeight + GraphHeight) * UIScale);
    View.Font.Name := 'Arial';
    View.Font.Height := -11 * UIScale;
    View.Font.Color := clWhite;
    View.Parent := MapImage.Parent;
    View.Timer := TTimer.Create(View);
    View.Timer.Enabled := False;
    View.Timer.Interval := UpdateInterval;
    View.Timer.OnTimer := View.Refresh;
  end;
  View.Restart;
  View.Visible := not View.Visible;
  View.Timer.Enabled := View.Visible;
  if View.Visible then View.BringToFront;
end;

procedure CountFrame(DrawingTime: Extended);
var
  Now, FrameTime: Extended;
begin
  if (View = nil) or not View.Visible then Exit;
  Now := Milliseconds;
  Add(View.Drawing, DrawingTime);
{$IFDEF MULTIPLAYER}
  if View.FirstChange > 0 then Add(View.OwnDelay, Now - View.FirstChange);
  View.FirstChange := 0;
{$ENDIF}
  if View.LastFrame > 0 then
  begin
    FrameTime := Now - View.LastFrame;
    Add(View.FrameTimes, FrameTime);
    if View.LastFrameTime > 0 then Add(View.Jitter, Abs(FrameTime - View.LastFrameTime));
    View.LastFrameTime := FrameTime;
  end;
  View.LastFrame := Now;
end;

procedure CountChange(ArrivedAt: Extended);
begin
{$IFDEF MULTIPLAYER}
  if (View <> nil) and View.Visible and (View.FirstChange = 0) then View.FirstChange := ArrivedAt;
{$ENDIF}
end;

end.
