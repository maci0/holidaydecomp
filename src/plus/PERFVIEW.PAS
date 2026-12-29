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
uses Windows,
  Classes, Controls, Graphics, Messages, SysUtils,
  DATEN, LANPLAY, PLUSVIEW;

const
  SampleCount = 260;
  TrafficInterval = 250;
  TrafficRate = 1000 div TrafficInterval;
  RateSeconds = 6; { a LAN host may have nothing to tell for three seconds }
  MinPaintInterval = 33; { ms: smooth ~30 Hz HUD refresh without blocking frame pacing }
  TextUpdateInterval = 100; { ms: steady numeric readout while graphs scroll at frame rate }
  MaxPaintDtMs = 250;
  RefreshIdleMarginMs = 20;
  DefaultFrameMs = 16.67;
  TargetFpsReferenceMs = 1000.0 / 60.0;
  RefLineVisibilityRatio = 0.94;
  SmoothTau = 200.0;
  ScaleDecayTau = 250.0;
  DefaultGraphCount = 3;
  LanGraphCount = 9;
  LanExtraLineCount = 1;
  FontPixelHeight = 11;
  RightTextReserve = 54;
  GraphWidth = SampleCount;
  GraphHeight = 26;
  TextHeight = 14;
  GraphGap = 2;
  Margin = 4;
  FrameScaleMinMs = 20;
  JitterScaleMinMs = 5;
  DrawScaleMinMs = 5;
  NetRateScaleMinBps = 512;
  NetJitterScaleMinMs = 20;
  ProcScaleMinUs = 100;
  RttScaleMinMs = 10;
  DelayScaleMinMs = 10;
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
  NetLineColor = $00F0D840;
  NetFillColor = $004A441A;
  ProcLineColor = $003890FF;
  ProcFillColor = $00183052;
  DelayLineColor = $00F088E8;
  DelayFillColor = $004A2848;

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
    BrushPanelBg, BrushTrackBg: HBRUSH;
    BrushFrameFill, BrushJitterFill, BrushDrawFill, BrushNetFill, BrushProcFill, BrushDelayFill: HBRUSH;
    PenBorder, PenGrid, PenRef60: HPEN;
    PenFrameLine, PenJitterLine, PenDrawLine, PenNetLine, PenProcLine, PenDelayLine: HPEN;
    Points: array[0..SampleCount + 1] of TPoint;
    FrameTimes, Jitter, Drawing: TSamples;
    LastFrame, LastFrameTime, LastPaint, LastTextUpdate: Extended;
    SmoothFrameTime, SmoothJitter, SmoothDrawing: Extended;
    HaveFrameText, FDirty: Boolean;
    FrameText, FpsText, JitterText, DrawingText: string;
    SentRate, ReceivedRate, NetworkJitter, Processing, RoundTrip, OwnDelay: TSamples;
    FirstChange: Extended; { that no frame shows yet, or 0 }
    LastTraffic: TLanTraffic;
    SentText, RecvText, NetJitterText, ProcText, RttText, DelayText, WorldText: string;
    procedure SampleTraffic;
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
  ClockFrequency: Int64;

function Milliseconds: Extended;
var
  Now: Int64;
begin
  if ClockFrequency = 0 then QueryPerformanceFrequency(ClockFrequency);
  QueryPerformanceCounter(Now);
  if ClockFrequency > 0 then Milliseconds := (Now * 1000.0) / ClockFrequency
  else Milliseconds := GetTickCount;
end;

function OverlayHeight: Integer;
var
  Graphs, ExtraLines: Integer;
begin
  Graphs := DefaultGraphCount;
  ExtraLines := 0;
  if DATEN.LanMatch then
  begin
    Graphs := LanGraphCount;
    ExtraLines := LanExtraLineCount;
  end;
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

procedure FillSolidRectBrush(DC: HDC; Left, Top, Right, Bottom: Integer; Brush: HBRUSH);
var
  R: TRect;
begin
  if Brush = 0 then Exit;
  R.Left := Left;
  R.Top := Top;
  R.Right := Right;
  R.Bottom := Bottom;
  FillRect(DC, R, Brush);
end;

procedure DrawSegmentPen(DC: HDC; X1, Y1, X2, Y2: Integer; Pen: HPEN);
var
  Seg: array[0..1] of TPoint;
  OldPen: HPEN;
begin
  if Pen = 0 then Exit;
  Seg[0].X := X1;
  Seg[0].Y := Y1;
  Seg[1].X := X2;
  Seg[1].Y := Y2;
  OldPen := SelectObject(DC, Pen);
  Polyline(DC, Seg[0], 2);
  SelectObject(DC, OldPen);
end;

destructor TPerformanceView.Destroy;
  procedure FreeObj(var H: HGDIOBJ);
  begin
    if H <> 0 then
    begin
      DeleteObject(H);
      H := 0;
    end;
  end;
begin
  if View = Self then View := nil;
  FreeObj(HGDIOBJ(FontRegular));
  FreeObj(HGDIOBJ(FontBold));
  FreeObj(HGDIOBJ(BrushPanelBg));
  FreeObj(HGDIOBJ(BrushTrackBg));
  FreeObj(HGDIOBJ(BrushFrameFill));
  FreeObj(HGDIOBJ(BrushJitterFill));
  FreeObj(HGDIOBJ(BrushDrawFill));
  FreeObj(HGDIOBJ(BrushNetFill));
  FreeObj(HGDIOBJ(BrushProcFill));
  FreeObj(HGDIOBJ(BrushDelayFill));
  FreeObj(HGDIOBJ(PenBorder));
  FreeObj(HGDIOBJ(PenGrid));
  FreeObj(HGDIOBJ(PenRef60));
  FreeObj(HGDIOBJ(PenFrameLine));
  FreeObj(HGDIOBJ(PenJitterLine));
  FreeObj(HGDIOBJ(PenDrawLine));
  FreeObj(HGDIOBJ(PenNetLine));
  FreeObj(HGDIOBJ(PenProcLine));
  FreeObj(HGDIOBJ(PenDelayLine));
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
  Clear(SentRate);
  Clear(ReceivedRate);
  Clear(NetworkJitter);
  Clear(Processing);
  Clear(RoundTrip);
  Clear(OwnDelay);
  FirstChange := 0;
  LastTraffic := LANPLAY.Traffic;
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
    FontRegular := CreateFont(-FontPixelHeight * UIScale, 0, 0, 0, FW_NORMAL, 0, 0, 0, ANSI_CHARSET,
      OUT_TT_ONLY_PRECIS, CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY, DEFAULT_PITCH, 'Arial');
  if FontBold = 0 then
    FontBold := CreateFont(-FontPixelHeight * UIScale, 0, 0, 0, FW_BOLD, 0, 0, 0, ANSI_CHARSET,
      OUT_TT_ONLY_PRECIS, CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY, DEFAULT_PITCH, 'Arial');
  if BrushPanelBg = 0 then BrushPanelBg := CreateSolidBrush(PanelBg);
  if BrushTrackBg = 0 then BrushTrackBg := CreateSolidBrush(TrackBg);
  if BrushFrameFill = 0 then BrushFrameFill := CreateSolidBrush(FrameFillColor);
  if BrushJitterFill = 0 then BrushJitterFill := CreateSolidBrush(JitterFillColor);
  if BrushDrawFill = 0 then BrushDrawFill := CreateSolidBrush(DrawFillColor);
  if BrushNetFill = 0 then BrushNetFill := CreateSolidBrush(NetFillColor);
  if BrushProcFill = 0 then BrushProcFill := CreateSolidBrush(ProcFillColor);
  if BrushDelayFill = 0 then BrushDelayFill := CreateSolidBrush(DelayFillColor);
  if PenBorder = 0 then PenBorder := CreatePen(PS_SOLID, 1, PanelBorder);
  if PenGrid = 0 then PenGrid := CreatePen(PS_SOLID, 1, GridColor);
  if PenRef60 = 0 then PenRef60 := CreatePen(PS_SOLID, 1, Ref60Color);
  if PenFrameLine = 0 then PenFrameLine := CreatePen(PS_SOLID, UIScale, FrameLineColor);
  if PenJitterLine = 0 then PenJitterLine := CreatePen(PS_SOLID, UIScale, JitterLineColor);
  if PenDrawLine = 0 then PenDrawLine := CreatePen(PS_SOLID, UIScale, DrawLineColor);
  if PenNetLine = 0 then PenNetLine := CreatePen(PS_SOLID, UIScale, NetLineColor);
  if PenProcLine = 0 then PenProcLine := CreatePen(PS_SOLID, UIScale, ProcLineColor);
  if PenDelayLine = 0 then PenDelayLine := CreatePen(PS_SOLID, UIScale, DelayLineColor);
end;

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

procedure TPerformanceView.UpdateReadout(Now: Extended; Force: Boolean);
var
  Mean, Highest, ShownMean: Extended;
  function Rate(const Samples: TSamples): string;
  begin
    Measure(Samples, RateSeconds * TrafficRate, Mean, Highest);
    if Mean < 1024 then Rate := Format('%.0f B/s', [Mean]) else Rate := Format('%.1f KB/s', [Mean / 1024]);
  end;
begin
  if not Force and (LastTextUpdate > 0) and (Now - LastTextUpdate < TextUpdateInterval) then Exit;
  LastTextUpdate := Now;
  Measure(FrameTimes, SampleCount, Mean, Highest);
  if SmoothFrameTime > 0 then ShownMean := SmoothFrameTime else ShownMean := Mean;
  if ShownMean > 0 then
  begin
    FrameText := Format('%s %.1f ms, max %.1f', [PLUSVIEW.LocalText('Frame time', 'Bildzeit'), ShownMean, Highest]);
    FpsText := Format('%.0f FPS', [1000 / ShownMean]);
  end
  else
  begin
    FrameText := PLUSVIEW.LocalText('Frame time', 'Bildzeit') + ' ...';
    FpsText := '';
  end;
  Measure(Jitter, SampleCount, Mean, Highest);
  if SmoothJitter >= 0 then ShownMean := SmoothJitter else ShownMean := Mean;
  JitterText :=
    Format('%s %.1f ms, max %.1f', [PLUSVIEW.LocalText('Frame jitter', 'Bildschwankung'), ShownMean, Highest]);
  Measure(Drawing, SampleCount, Mean, Highest);
  if SmoothDrawing >= 0 then ShownMean := SmoothDrawing else ShownMean := Mean;
  DrawingText := Format('%s %.2f ms, max %.2f', [PLUSVIEW.LocalText('Drawing', 'Zeichnen'), ShownMean, Highest]);
  if DATEN.LanMatch then
  begin
    SentText :=
      Format('%s %s, %d %s, %.1f KB', [PLUSVIEW.LocalText('Sent', 'Gesendet'), Rate(SentRate), LastTraffic.Sent.Packets,
      PLUSVIEW.LocalText('packets', 'Pakete'), LastTraffic.Sent.Bytes / 1024]);
    RecvText := Format('%s %s, %d %s, %.1f KB', [PLUSVIEW.LocalText('Received', 'Empfangen'), Rate(ReceivedRate),
      LastTraffic.Received.Packets, PLUSVIEW.LocalText('packets', 'Pakete'), LastTraffic.Received.Bytes / 1024]);
    Measure(NetworkJitter, SampleCount, Mean, Highest);
    NetJitterText :=
      Format('%s %.1f ms, max %.1f', [PLUSVIEW.LocalText('Network jitter', 'Netzschwankung'), Mean, Highest]);
    Measure(Processing, SampleCount, Mean, Highest);
    ProcText :=
      Format('%s %.0f '#181's, max %.0f', [PLUSVIEW.LocalText('Work per tick', 'Arbeit je Tick'), Mean, Highest]);
    Measure(RoundTrip, SampleCount, Mean, Highest);
    RttText :=
      Format('%s %.1f ms, max %.1f', [PLUSVIEW.LocalText('There and back', 'Hin und zur'#252'ck'), Mean, Highest]);
    Measure(OwnDelay, SampleCount, Mean, Highest);
    DelayText :=
      Format('%s %.1f ms, max %.1f', [PLUSVIEW.LocalText('From line to picture', 'Von Leitung bis Bild'), Mean,
        Highest]);
    if LANPLAY.Connected then
    begin
      WorldText :=
        Format('%s %.1f KB, %s %d B', [PLUSVIEW.LocalText('World', 'Spielstand'), LastTraffic.WorldBytes / 1024,
        PLUSVIEW.LocalText('last update', 'zuletzt'), LastTraffic.UpdateBytes]);
      if LastTraffic.Desyncs > 0 then
        WorldText := WorldText + Format(', %d %s', [LastTraffic.Desyncs, PLUSVIEW.LocalText('desync', 'Abweichung')]);
    end
    else WorldText := PLUSVIEW.LocalText('Not connected', 'Nicht verbunden');
  end;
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
    if RightStr <> '' then RightReserve := RightTextReserve * UIScale;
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
  procedure Graph(var Samples: TSamples; LinePen: HPEN; FillBrush: HBRUSH; Smallest, Reference: Extended);
  var
    I, Count, Bottom, SpanX, SpanY, Py, RefY: Integer;
    TargetScale, Scale, Value, Mean, Decay: Extended;
    OldBrush: HBRUSH;
    OldPen: HPEN;
  begin
    Measure(Samples, SampleCount, Mean, TargetScale);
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
    FillSolidRectBrush(DC, GraphLeft, Y, GraphRight, Bottom, BrushTrackBg);
    DrawSegmentPen(DC, GraphLeft, Y + (GraphHeight * UIScale) div 2, GraphRight, Y + (GraphHeight * UIScale) div 2,
      PenGrid);
    if (Reference > 0) and (Reference < Scale * RefLineVisibilityRatio) then
    begin
      RefY := Bottom - 1 - Round(Reference / Scale * SpanY);
      if (RefY > Y + 1) and (RefY < Bottom - 1) then
        DrawSegmentPen(DC, GraphLeft, RefY, GraphRight, RefY, PenRef60);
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
      if FillBrush <> 0 then
      begin
        OldBrush := SelectObject(DC, FillBrush);
        OldPen := SelectObject(DC, GetStockObject(NULL_PEN));
        Polygon(DC, Points[0], Count + 2);
        SelectObject(DC, OldPen);
        SelectObject(DC, OldBrush);
      end;
      if LinePen <> 0 then
      begin
        OldPen := SelectObject(DC, LinePen);
        Polyline(DC, Points[0], Count);
        SelectObject(DC, OldPen);
      end;
    end
    else if Count = 1 then
      DrawSegmentPen(DC, Points[0].X, Points[0].Y, Points[0].X, Bottom, LinePen);
    Y := Bottom + GraphGap * UIScale;
  end;

begin
  if (LastPaint = 0) or (Now <= LastPaint) then Dt := DefaultFrameMs
  else
  begin
    Dt := Now - LastPaint;
    if Dt > MaxPaintDtMs then Dt := MaxPaintDtMs;
  end;
  LastPaint := Now;
  UpdateReadout(Now, False);
  DC := Buffer.Canvas.Handle;
  SavedDC := SaveDC(DC);
  try
    FillSolidRectBrush(DC, 0, 0, Width, Height, BrushPanelBg);
    DrawSegmentPen(DC, 0, 0, Width - 1, 0, PenBorder);
    DrawSegmentPen(DC, Width - 1, 0, Width - 1, Height - 1, PenBorder);
    DrawSegmentPen(DC, Width - 1, Height - 1, 0, Height - 1, PenBorder);
    DrawSegmentPen(DC, 0, Height - 1, 0, 0, PenBorder);
    SetBkMode(DC, TRANSPARENT);
    GraphLeft := Margin * UIScale;
    GraphRight := (Margin + GraphWidth) * UIScale;
    Y := Margin * UIScale;
    DrawTextLine(FrameText, FpsText);
    Graph(FrameTimes, PenFrameLine, BrushFrameFill, FrameScaleMinMs, TargetFpsReferenceMs);
    DrawTextLine(JitterText, '');
    Graph(Jitter, PenJitterLine, BrushJitterFill, JitterScaleMinMs, 0);
    DrawTextLine(DrawingText, '');
    Graph(Drawing, PenDrawLine, BrushDrawFill, DrawScaleMinMs, 0);
    if DATEN.LanMatch then
    begin
      DrawTextLine(SentText, '');
      Graph(SentRate, PenNetLine, BrushNetFill, NetRateScaleMinBps, 0);
      DrawTextLine(RecvText, '');
      Graph(ReceivedRate, PenNetLine, BrushNetFill, NetRateScaleMinBps, 0);
      DrawTextLine(NetJitterText, '');
      Graph(NetworkJitter, PenJitterLine, BrushJitterFill, NetJitterScaleMinMs, 0);
      DrawTextLine(ProcText, '');
      Graph(Processing, PenProcLine, BrushProcFill, ProcScaleMinUs, 0);
      DrawTextLine(RttText, '');
      Graph(RoundTrip, PenDelayLine, BrushDelayFill, RttScaleMinMs, 0);
      DrawTextLine(DelayText, '');
      Graph(OwnDelay, PenDelayLine, BrushDelayFill, DelayScaleMinMs, 0);
      DrawTextLine(WorldText, '');
    end;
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
  if DATEN.LanMatch then
  begin
    SampleTraffic;
    UpdateReadout(Now, True);
    FDirty := True;
  end;
  if HandleAllocated and ((LastPaint = 0) or (Now - LastPaint >= TrafficInterval - RefreshIdleMarginMs)) then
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
  Now, FrameTime, FrameJitter: Extended;
begin
  if (View = nil) or not View.Visible then Exit;
  Now := Milliseconds;
  if DrawingTime < 0 then DrawingTime := 0;
  Add(View.Drawing, DrawingTime);
  if DATEN.LanMatch and (View.FirstChange > 0) then Add(View.OwnDelay, Now - View.FirstChange);
  View.FirstChange := 0;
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
    SmoothInto(View.SmoothDrawing, DrawingTime, DefaultFrameMs);
  View.LastFrame := Now;
  View.FDirty := True;
  if View.HandleAllocated and ((View.LastPaint = 0) or (Now - View.LastPaint >= MinPaintInterval)) then
    InvalidateRect(View.Handle, nil, False);
end;

procedure CountChange(ArrivedAt: Extended);
begin
  if (View <> nil) and View.Visible and DATEN.LanMatch and (View.FirstChange = 0) then
    View.FirstChange := ArrivedAt;
end;

end.
