unit PERFVIEW;
{ Ctrl+F8 display: smooth graphs of frame time, jitter and drawing time and, in LAN games, of the network. }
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
  {$IFDEF MULTIPLAYER}DATEN, LANPLAY, {$ENDIF}HDVIEW, MAP;

const
  SampleCount = 260;
  TrafficInterval = 250;
  TrafficRate = 1000 div TrafficInterval;
  RateSeconds = 6; { a LAN host may have nothing to tell for three seconds }
  MinPaintInterval = 10; { ms: locks to 60-100 Hz frames, caps uncapped redraws }
  TextUpdateInterval = 100; { ms: steady numeric readout while graphs scroll at frame rate }
  SmoothTau = 200.0;
  ScaleDecayTau = 250.0;
  GraphWidth = SampleCount;
  GraphHeight = 26;
  TextHeight = 14;
  GraphGap = 2;
  Margin = 4;
  PreferTrueType = 7;
  AntialiasedQuality = 4;
  PanelBg = $001A1814;
  PanelBorder = $0046423C;
  TrackBg = $00262420;
  GridColor = $00363430;
  Ref60Color = $004C4438;
  TextColor = $00E8E8E8;
  FpsColor = $0070F080;
  FrameLineColor = $0058E868;
  FrameFillColor = $00204A24;
  JitterLineColor = $0040D8FF;
  JitterFillColor = $00184452;
  DrawLineColor = $0088E048;
  DrawFillColor = $002C481C;
{$IFDEF MULTIPLAYER}
  NetLineColor = $00F0D840;
  NetFillColor = $004A441A;
  ProcLineColor = $003890FF;
  ProcFillColor = $00183052;
  DelayLineColor = $00F088E8;
  DelayFillColor = $004A2848;
{$ENDIF}

type
  TSamples = record
    Values: array[0..SampleCount - 1] of Single;
    Next: Integer;
    DisplayScale: Extended;
  end;

  TPerformanceView = class(TCustomControl)
  private
    Timer: TTimer;
    Buffer: Graphics.TBitmap;
    FontRegular, FontBold: HFONT;
    Points: array[0..SampleCount + 1] of TPoint;
    FrameTimes, Jitter, Drawing: TSamples;
    LastFrame, LastFrameTime, LastPaint, LastTextUpdate: Extended;
    SmoothFrameTime, SmoothJitter, SmoothDrawing: Extended;
    HaveFrameText, FDirty: Boolean;
    FrameText, FpsText, JitterText, DrawingText: string;
{$IFDEF MULTIPLAYER}
    SentRate, ReceivedRate, NetworkJitter, Processing, RoundTrip, OwnDelay: TSamples;
    FirstChange: Extended; { that no frame shows yet, or 0 }
    LastTraffic: TLanTraffic;
    SentText, RecvText, NetJitterText, ProcText, RttText, DelayText, WorldText: string;
    procedure SampleTraffic;
{$ENDIF}
    procedure Restart;
    procedure EnsureResources;
    procedure UpdateReadout(Now: Extended; Force: Boolean);
    procedure RenderBuffer(Now: Extended);
    procedure Refresh(Sender: TObject);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMNCHitTest(var Message: TWMNCHitTest); message WM_NCHITTEST;
  protected
    procedure Paint; override;
  public
    destructor Destroy; override;
  end;

var
  View: TPerformanceView;
{$IFDEF HD_WIN32}
  ClockFrequency: Int64;
{$ENDIF}

function Milliseconds: Extended;
{$IFDEF HD_WIN32}
var
  Now: Int64;
begin
  if ClockFrequency = 0 then QueryPerformanceFrequency(ClockFrequency);
  QueryPerformanceCounter(Now);
  if ClockFrequency > 0 then Milliseconds := (Now * 1000.0) / ClockFrequency
  else Milliseconds := GetTickCount;
end;
{$ELSE}
begin
  Milliseconds := GetTickCount;
end;
{$ENDIF}

function Local(const English, German: string): string;
begin
  if MAP.LocaleMode = MAP.LocaleGerman then Local := German else Local := English;
end;

function OverlayHeight: Integer;
var
  Graphs, ExtraLines: Integer;
begin
  Graphs := 3;
  ExtraLines := 0;
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
  begin
    Graphs := 9;
    ExtraLines := 1;
  end;
{$ENDIF}
  OverlayHeight := (2 * Margin + Graphs * (TextHeight + GraphHeight + GraphGap) + ExtraLines * TextHeight) * UIScale;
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
  Samples.DisplayScale := 0;
end;

procedure SmoothInto(var Current: Extended; Sample, Dt: Extended);
var
  Alpha: Extended;
begin
  if Current < 0 then
    Current := Sample
  else
  begin
    if Dt < 1 then Dt := 1;
    Alpha := Dt / (Dt + SmoothTau);
    if Alpha > 0.5 then Alpha := 0.5;
    Current := Current + (Sample - Current) * Alpha;
  end;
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

procedure FillSolidRect(DC: HDC; Left, Top, Right, Bottom: Integer; Color: TColorRef);
var
  R: TRect;
  Brush: HBRUSH;
begin
  R.Left := Left;
  R.Top := Top;
  R.Right := Right;
  R.Bottom := Bottom;
  Brush := CreateSolidBrush(Color);
  if Brush <> 0 then
  begin
    FillRect(DC, R, Brush);
    DeleteObject(Brush);
  end;
end;

procedure DrawSegment(DC: HDC; X1, Y1, X2, Y2: Integer; Color: TColorRef; PenWidth: Integer);
var
  Seg: array[0..1] of TPoint;
  Pen, OldPen: HPEN;
begin
  Seg[0].X := X1;
  Seg[0].Y := Y1;
  Seg[1].X := X2;
  Seg[1].Y := Y2;
  Pen := CreatePen(PS_SOLID, PenWidth, Color);
  if Pen <> 0 then
  begin
    OldPen := SelectObject(DC, Pen);
    Polyline(DC, Seg[0], 2);
    SelectObject(DC, OldPen);
    DeleteObject(Pen);
  end;
end;

destructor TPerformanceView.Destroy;
begin
  if View = Self then View := nil;
  if FontRegular <> 0 then DeleteObject(FontRegular);
  if FontBold <> 0 then DeleteObject(FontBold);
  if Buffer <> nil then Buffer.Free;
  inherited Destroy;
end;

procedure TPerformanceView.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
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
  LastPaint := 0;
  LastTextUpdate := 0;
  SmoothFrameTime := -1;
  SmoothJitter := -1;
  SmoothDrawing := -1;
  HaveFrameText := False;
  FDirty := True;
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
  UpdateReadout(0, True);
end;

procedure TPerformanceView.EnsureResources;
begin
  if Buffer = nil then Buffer := Graphics.TBitmap.Create;
  if (Buffer.Width <> Width) or (Buffer.Height <> Height) then
  begin
    Buffer.Width := Width;
    Buffer.Height := Height;
    FDirty := True;
  end;
  if FontRegular = 0 then
    FontRegular := CreateFont(-11 * UIScale, 0, 0, 0, FW_NORMAL, 0, 0, 0, ANSI_CHARSET,
      PreferTrueType, CLIP_DEFAULT_PRECIS, AntialiasedQuality, DEFAULT_PITCH, 'Arial');
  if FontBold = 0 then
    FontBold := CreateFont(-11 * UIScale, 0, 0, 0, FW_BOLD, 0, 0, 0, ANSI_CHARSET,
      PreferTrueType, CLIP_DEFAULT_PRECIS, AntialiasedQuality, DEFAULT_PITCH, 'Arial');
end;

{$IFDEF MULTIPLAYER}
procedure TPerformanceView.SampleTraffic;
var
  Traffic: TLanTraffic;
begin
  Traffic := LANPLAY.Traffic;
  Add(SentRate, (Traffic.Sent.Bytes - LastTraffic.Sent.Bytes) * TrafficRate);
  Add(ReceivedRate, (Traffic.Received.Bytes - LastTraffic.Received.Bytes) * TrafficRate);
  if Traffic.Deviations <> LastTraffic.Deviations then
    Add(NetworkJitter, (Traffic.JitterMicroseconds - LastTraffic.JitterMicroseconds) / 1000 /
      (Traffic.Deviations - LastTraffic.Deviations));
  if Traffic.Ticks <> LastTraffic.Ticks then
    Add(Processing, (Traffic.TickMicroseconds - LastTraffic.TickMicroseconds) / (Traffic.Ticks - LastTraffic.Ticks));
  if Traffic.Pings <> LastTraffic.Pings then Add(RoundTrip, Traffic.PingMicroseconds / 1000);
  LastTraffic := Traffic;
end;
{$ENDIF}

procedure TPerformanceView.UpdateReadout(Now: Extended; Force: Boolean);
var
  Mean, Highest, ShownMean: Extended;
{$IFDEF MULTIPLAYER}
  function Rate(const Samples: TSamples): string;
  begin
    Measure(Samples, RateSeconds * TrafficRate, Mean, Highest);
    if Mean < 1024 then Rate := Format('%.0f B/s', [Mean]) else Rate := Format('%.1f KB/s', [Mean / 1024]);
  end;
{$ENDIF}
begin
  if not Force and (LastTextUpdate > 0) and (Now - LastTextUpdate < TextUpdateInterval) then Exit;
  LastTextUpdate := Now;
  Measure(FrameTimes, SampleCount, Mean, Highest);
  if SmoothFrameTime > 0 then ShownMean := SmoothFrameTime else ShownMean := Mean;
  if ShownMean > 0 then
  begin
    FrameText := Format('%s %.1f ms, max %.1f', [Local('Frame time', 'Bildzeit'), ShownMean, Highest]);
    FpsText := Format('%.0f FPS', [1000 / ShownMean]);
  end
  else
  begin
    FrameText := Local('Frame time', 'Bildzeit') + ' ...';
    FpsText := '';
  end;
  Measure(Jitter, SampleCount, Mean, Highest);
  if SmoothJitter >= 0 then ShownMean := SmoothJitter else ShownMean := Mean;
  JitterText := Format('%s %.1f ms, max %.1f', [Local('Frame jitter', 'Bildschwankung'), ShownMean, Highest]);
  Measure(Drawing, SampleCount, Mean, Highest);
  if SmoothDrawing >= 0 then ShownMean := SmoothDrawing else ShownMean := Mean;
  DrawingText := Format('%s %.2f ms, max %.2f', [Local('Drawing', 'Zeichnen'), ShownMean, Highest]);
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
  begin
    SentText := Format('%s %s, %d %s, %.1f KB', [Local('Sent', 'Gesendet'), Rate(SentRate), LastTraffic.Sent.Packets,
      Local('packets', 'Pakete'), LastTraffic.Sent.Bytes / 1024]);
    RecvText := Format('%s %s, %d %s, %.1f KB', [Local('Received', 'Empfangen'), Rate(ReceivedRate),
      LastTraffic.Received.Packets, Local('packets', 'Pakete'), LastTraffic.Received.Bytes / 1024]);
    Measure(NetworkJitter, SampleCount, Mean, Highest);
    NetJitterText := Format('%s %.1f ms, max %.1f', [Local('Network jitter', 'Netzschwankung'), Mean, Highest]);
    Measure(Processing, SampleCount, Mean, Highest);
    ProcText := Format('%s %.0f '#181's, max %.0f', [Local('Work per tick', 'Arbeit je Tick'), Mean, Highest]);
    Measure(RoundTrip, SampleCount, Mean, Highest);
    RttText := Format('%s %.1f ms, max %.1f', [Local('There and back', 'Hin und zur'#252'ck'), Mean, Highest]);
    Measure(OwnDelay, SampleCount, Mean, Highest);
    DelayText := Format('%s %.1f ms, max %.1f', [Local('From line to picture', 'Von Leitung bis Bild'), Mean, Highest]);
    if LANPLAY.Connected then
      WorldText := Format('%s %.1f KB, %s %d B', [Local('World', 'Spielstand'), LastTraffic.WorldBytes / 1024,
        Local('last update', 'zuletzt'), LastTraffic.UpdateBytes])
    else WorldText := Local('Not connected', 'Nicht verbunden');
  end;
{$ENDIF}
end;

procedure TPerformanceView.RenderBuffer(Now: Extended);
var
  DC: HDC;
  SavedDC, Y, GraphLeft, GraphRight: Integer;
  Dt: Extended;

  procedure DrawTextLine(const LeftStr, RightStr: string);
  var
    Clip: TRect;
    OldFont: HFONT;
    RightReserve: Integer;
  begin
    RightReserve := 0;
    if RightStr <> '' then RightReserve := 54 * UIScale;
    Clip.Left := GraphLeft;
    Clip.Top := Y;
    Clip.Right := GraphRight - RightReserve;
    Clip.Bottom := Y + TextHeight * UIScale;
    OldFont := SelectObject(DC, FontRegular);
    SetTextColor(DC, TextColor);
    SetTextAlign(DC, TA_LEFT or TA_TOP);
    if Length(LeftStr) > 0 then
      ExtTextOut(DC, GraphLeft, Y, ETO_CLIPPED, @Clip, PChar(@LeftStr[1]), Length(LeftStr), nil);
    if Length(RightStr) > 0 then
    begin
      Clip.Left := GraphRight - RightReserve;
      Clip.Right := GraphRight;
      SelectObject(DC, FontBold);
      SetTextColor(DC, FpsColor);
      SetTextAlign(DC, TA_RIGHT or TA_TOP);
      ExtTextOut(DC, GraphRight, Y, ETO_CLIPPED, @Clip, PChar(@RightStr[1]), Length(RightStr), nil);
      SetTextAlign(DC, TA_LEFT or TA_TOP);
    end;
    SelectObject(DC, OldFont);
    Inc(Y, TextHeight * UIScale);
  end;

  { Smoothly damped auto-scale with filled area and connected top curve. }
  procedure Graph(var Samples: TSamples; LineColor, FillColor: TColorRef; Smallest, Reference: Extended);
  var
    I, Count, Bottom, SpanX, SpanY, Py, RefY: Integer;
    TargetScale, Scale, Value, Unused, Decay: Extended;
    FillBrush, OldBrush: HBRUSH;
    LinePen, OldPen: HPEN;
  begin
    Measure(Samples, SampleCount, Unused, TargetScale);
    if TargetScale < Smallest then TargetScale := Smallest;
    if (Samples.DisplayScale <= 0) or (TargetScale > Samples.DisplayScale) then
      Samples.DisplayScale := TargetScale
    else
    begin
      Decay := Dt / (Dt + ScaleDecayTau);
      if Decay > 0.5 then Decay := 0.5;
      Samples.DisplayScale := Samples.DisplayScale + (TargetScale - Samples.DisplayScale) * Decay;
      if Samples.DisplayScale < TargetScale then Samples.DisplayScale := TargetScale;
    end;
    Scale := Samples.DisplayScale;
    Bottom := Y + GraphHeight * UIScale;
    SpanX := GraphRight - GraphLeft - 1;
    SpanY := GraphHeight * UIScale - 2;
    FillSolidRect(DC, GraphLeft, Y, GraphRight, Bottom, TrackBg);
    DrawSegment(DC, GraphLeft, Y + (GraphHeight * UIScale) div 2, GraphRight, Y + (GraphHeight * UIScale) div 2,
      GridColor, 1);
    if (Reference > 0) and (Reference < Scale * 0.94) then
    begin
      RefY := Bottom - 1 - Round(Reference / Scale * SpanY);
      if (RefY > Y + 1) and (RefY < Bottom - 1) then
        DrawSegment(DC, GraphLeft, RefY, GraphRight, RefY, Ref60Color, 1);
    end;
    Count := 0;
    for I := 0 to SampleCount - 1 do
    begin
      Value := Samples.Values[(Samples.Next + I) mod SampleCount];
      if Value >= 0 then
      begin
        if Value > Scale then Value := Scale;
        Py := Bottom - 1 - Round(Value / Scale * SpanY);
        if Py < Y + 1 then Py := Y + 1;
        if Py > Bottom - 1 then Py := Bottom - 1;
        Points[Count].X := GraphLeft + (LongInt(I) * SpanX) div (SampleCount - 1);
        Points[Count].Y := Py;
        Inc(Count);
      end;
    end;
    if Count >= 2 then
    begin
      Points[Count].X := Points[Count - 1].X;
      Points[Count].Y := Bottom;
      Points[Count + 1].X := Points[0].X;
      Points[Count + 1].Y := Bottom;
      FillBrush := CreateSolidBrush(FillColor);
      if FillBrush <> 0 then
      begin
        OldBrush := SelectObject(DC, FillBrush);
        OldPen := SelectObject(DC, GetStockObject(NULL_PEN));
        Polygon(DC, Points[0], Count + 2);
        SelectObject(DC, OldPen);
        SelectObject(DC, OldBrush);
        DeleteObject(FillBrush);
      end;
      LinePen := CreatePen(PS_SOLID, UIScale, LineColor);
      if LinePen <> 0 then
      begin
        OldPen := SelectObject(DC, LinePen);
        Polyline(DC, Points[0], Count);
        SelectObject(DC, OldPen);
        DeleteObject(LinePen);
      end;
    end
    else if Count = 1 then
      DrawSegment(DC, Points[0].X, Points[0].Y, Points[0].X, Bottom, LineColor, UIScale);
    Y := Bottom + GraphGap * UIScale;
  end;

begin
  if (LastPaint = 0) or (Now <= LastPaint) then Dt := 16.67
  else
  begin
    Dt := Now - LastPaint;
    if Dt > 250 then Dt := 250;
  end;
  LastPaint := Now;
  UpdateReadout(Now, False);
  DC := Buffer.Canvas.Handle;
  SavedDC := SaveDC(DC);
  try
    FillSolidRect(DC, 0, 0, Width, Height, PanelBg);
    DrawSegment(DC, 0, 0, Width - 1, 0, PanelBorder, 1);
    DrawSegment(DC, Width - 1, 0, Width - 1, Height - 1, PanelBorder, 1);
    DrawSegment(DC, Width - 1, Height - 1, 0, Height - 1, PanelBorder, 1);
    DrawSegment(DC, 0, Height - 1, 0, 0, PanelBorder, 1);
    SetBkMode(DC, TRANSPARENT);
    GraphLeft := Margin * UIScale;
    GraphRight := (Margin + GraphWidth) * UIScale;
    Y := Margin * UIScale;
    DrawTextLine(FrameText, FpsText);
    Graph(FrameTimes, FrameLineColor, FrameFillColor, 20, 1000.0 / 60.0);
    DrawTextLine(JitterText, '');
    Graph(Jitter, JitterLineColor, JitterFillColor, 5, 0);
    DrawTextLine(DrawingText, '');
    Graph(Drawing, DrawLineColor, DrawFillColor, 5, 0);
{$IFDEF MULTIPLAYER}
    if DATEN.LanMatch then
    begin
      DrawTextLine(SentText, '');
      Graph(SentRate, NetLineColor, NetFillColor, 512, 0);
      DrawTextLine(RecvText, '');
      Graph(ReceivedRate, NetLineColor, NetFillColor, 512, 0);
      DrawTextLine(NetJitterText, '');
      Graph(NetworkJitter, JitterLineColor, JitterFillColor, 20, 0);
      DrawTextLine(ProcText, '');
      Graph(Processing, ProcLineColor, ProcFillColor, 100, 0);
      DrawTextLine(RttText, '');
      Graph(RoundTrip, DelayLineColor, DelayFillColor, 10, 0);
      DrawTextLine(DelayText, '');
      Graph(OwnDelay, DelayLineColor, DelayFillColor, 10, 0);
      DrawTextLine(WorldText, '');
    end;
{$ENDIF}
  finally
    if SavedDC <> 0 then RestoreDC(DC, SavedDC);
  end;
  FDirty := False;
end;

procedure TPerformanceView.Refresh(Sender: TObject);
var
  Now: Extended;
begin
  Now := Milliseconds;
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
  begin
    SampleTraffic;
    UpdateReadout(Now, True);
    FDirty := True;
  end;
{$ENDIF}
  if HandleAllocated and ((LastPaint = 0) or (Now - LastPaint >= TrafficInterval - 20)) then
  begin
    FDirty := True;
    InvalidateRect(Handle, nil, False);
  end;
end;

procedure TPerformanceView.Paint;
begin
  EnsureResources;
  if FDirty then RenderBuffer(Milliseconds);
  BitBlt(Canvas.Handle, 0, 0, Width, Height, Buffer.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TogglePerformanceView(MapImage: TImage);
begin
  if View = nil then
  begin
    View := TPerformanceView.Create(MapImage.Owner);
    View.Visible := False;
    View.ControlStyle := View.ControlStyle + [csOpaque];
    View.SetBounds(MapImage.Left + Margin * UIScale, MapImage.Top + Margin * UIScale,
      (GraphWidth + 2 * Margin) * UIScale, OverlayHeight);
    View.Parent := MapImage.Parent;
    View.Timer := TTimer.Create(View);
    View.Timer.Enabled := False;
    View.Timer.Interval := TrafficInterval;
    View.Timer.OnTimer := View.Refresh;
  end
  else
    View.SetBounds(MapImage.Left + Margin * UIScale, MapImage.Top + Margin * UIScale,
      (GraphWidth + 2 * Margin) * UIScale, OverlayHeight);
  View.Restart;
  View.Visible := not View.Visible;
  View.Timer.Enabled := View.Visible;
  if View.Visible then View.BringToFront;
end;

procedure CountFrame(DrawingTime: Extended);
var
  Now, FrameTime, FrameJitter, MinInterval: Extended;
begin
  if (View = nil) or not View.Visible then Exit;
  Now := Milliseconds;
  if DrawingTime < 0 then DrawingTime := 0;
  Add(View.Drawing, DrawingTime);
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch and (View.FirstChange > 0) then Add(View.OwnDelay, Now - View.FirstChange);
  View.FirstChange := 0;
{$ENDIF}
  if (View.LastFrame > 0) and (Now >= View.LastFrame) then
  begin
    FrameTime := Now - View.LastFrame;
    Add(View.FrameTimes, FrameTime);
    SmoothInto(View.SmoothFrameTime, FrameTime, FrameTime);
    SmoothInto(View.SmoothDrawing, DrawingTime, FrameTime);
    if View.LastFrameTime > 0 then
    begin
      FrameJitter := Abs(FrameTime - View.LastFrameTime);
      Add(View.Jitter, FrameJitter);
      SmoothInto(View.SmoothJitter, FrameJitter, FrameTime);
    end;
    View.LastFrameTime := FrameTime;
    if not View.HaveFrameText then
    begin
      View.HaveFrameText := True;
      View.UpdateReadout(Now, True);
    end;
  end
  else
    SmoothInto(View.SmoothDrawing, DrawingTime, 16.67);
  View.LastFrame := Now;
  View.FDirty := True;
{$IFDEF HD_WIN32}
  MinInterval := MinPaintInterval;
{$ELSE}
  MinInterval := 0;
{$ENDIF}
  if View.HandleAllocated and ((View.LastPaint = 0) or (Now - View.LastPaint >= MinInterval)) then
  begin
    InvalidateRect(View.Handle, nil, False);
    UpdateWindow(View.Handle);
  end;
end;

procedure CountChange(ArrivedAt: Extended);
begin
{$IFDEF MULTIPLAYER}
  if (View <> nil) and View.Visible and DATEN.LanMatch and (View.FirstChange = 0) then
    View.FirstChange := ArrivedAt;
{$ENDIF}
end;

end.
