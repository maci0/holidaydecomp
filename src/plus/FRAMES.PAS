unit FRAMES;
{ Draws the map more often than the game advances. The game still advances and draws into the map
  bitmap ten times a second. Between those ticks figures glide between their last two positions.
  Every extra frame works on copies, so the game never sees it. }
interface

{ The game's own tick has drawn a frame. False if it must show that frame itself. }
function SmoothFrames: Boolean;
{ A frame between ticks shows the map soon. The game need not. }
function ShowsNextFrame: Boolean;
procedure BeginTick;
procedure EndTick;
{ During a tick, or a frame between two. }
function IsBusy: Boolean;
{ The figures stand elsewhere than the last tick left them. }
procedure MoveFigures;
{ Something new need not wait for the next frame. }
procedure DrawSoon;

implementation
uses Windows, Messages, Classes, ExtCtrls, Forms, Math, MMSystem, SysUtils,
  ANIM, DARSTELL, DATEN, EREIGN, PLUSVIEW, LANCURS, LANPLAY, MAP, PERFVIEW, SCHIRM;

const
  FrameMessage = WM_USER;
  SoonMessage = WM_USER + 1;
  OriginalRate = 10;
  FallbackRefreshRate = 60;
  LongestGlide = 96; { pixels in one tick; anything further is a new place }
  FirstFigure = LastReservedActorSlot + 1;

type
  TFrameThread = class(TThread)
  private
    Window: HWND;
    Drawn: THandle;
    FDwmModule: HMODULE;
    Flush: function: HRESULT; stdcall;
    ClockRate, RefreshPeriod, Period: Int64;
    procedure WaitForFrame(var Due: Int64);
    procedure HandleMessage(var Message: TMessage);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
  end;

  TFigure = record
    Kind: Byte; { 0: not in view }
    Left, Top: SmallInt; { in the view }
    BehindX, BehindY: SmallInt; { from there to where the glide started }
  end;
  TFigures = array[FirstFigure..LastActorSlotIndex] of TFigure;

var
  Thread: TFrameThread;
  InTick, HaveTick, DrawsSoon: Boolean;
  GlideStart, GlideTime: Extended; { milliseconds }
  TickFacing: ShortInt;
  TickOriginX, TickOriginY, TickParity: Word;
  TickSlots, SavedSlots: TActorStates;
  Figures: TFigures;
  Painted: array[1..LastActorSlotIndex + 2] of TRect; { what the last frame drew over the map }
  PaintedCount: Integer;

function Clock: Int64;
begin
  QueryPerformanceCounter(Result);
end;

function ToolPreviewActive: Boolean;
begin
  Result := Integer(MAP.ActiveMapToolMode) in [MapToolRaiseTerrain..MapToolSabotage];
end;

function SameView: Boolean;
begin
  Result := (MapFacing = TickFacing) and (ViewportOriginX = TickOriginX) and (ViewportOriginY = TickOriginY) and
    (ViewportParityBias = TickParity);
end;

{ The part of the glide still to come: 1 at its start, 0 at its end. }
function GlideLeft: Extended;
begin
  Result := 0;
  if GlideTime > 0 then Result := Max(0, 1 - (Milliseconds - GlideStart) / GlideTime);
end;

{ Repaints the window only where figures were or are, unless the map itself changed. }
procedure ShowFrame(MapImage: TImage; const OtherCursor: TRect);
var
  I: Integer;
  Part: TRect;

  procedure Invalidate(const Area: TRect);
  var
    Part: TRect;
  begin
    Part := Rect(MapImage.Left + Area.Left * MapImage.Width div HDMapWidth - 1,
      MapImage.Top + Area.Top * MapImage.Height div HDMapHeight - 1,
      MapImage.Left + Area.Right * MapImage.Width div HDMapWidth + 1,
      MapImage.Top + Area.Bottom * MapImage.Height div HDMapHeight + 1);
    if IntersectRect(Part, Part, MapImage.BoundsRect) then InvalidateRect(MapImage.Parent.Handle, @Part, False);
  end;

  procedure AddArea(const Area: TRect);
  begin
    if PaintedCount >= High(Painted) then Exit;
    Inc(PaintedCount);
    Painted[PaintedCount] := Area;
    if not DARSTELL.MapRedrawn then Invalidate(Area);
  end;

  procedure Add(Slot: Integer);
  begin
    with Slots^[Slot] do
      AddArea(Rect(SmallInt(ScreenLeft), SmallInt(ScreenTop), SmallInt(ScreenLeft) + ScreenWidth,
        SmallInt(ScreenTop) + ScreenHeight));
  end;

begin
  if not DARSTELL.MapRedrawn then
    for I := 1 to PaintedCount do Invalidate(Painted[I]);
  PaintedCount := 0;
  for I := 1 to VisibleActorCount do Add(VisibleActorsPtr^[I].ActorIndex);
  if ToolPreviewActive then
  begin
    if Slots^[0].Kind <> 0 then Add(0);
    for I := 1 to MAP.ToolPreviewState.ActorCount do Add(I);
  end;
  if not IsRectEmpty(OtherCursor) then AddArea(OtherCursor);
  if DARSTELL.MapRedrawn then
  begin
    { Repaint would clear the window first, which shows as flicker. }
    Part := MapImage.BoundsRect;
    InvalidateRect(MapImage.Parent.Handle, @Part, False);
  end;
  MapImage.Parent.Update;
  DARSTELL.MapRedrawn := False;
end;

function ShowsNextFrame: Boolean;
var
  Main: THauptschirm;
begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  Result := SmoothFrames and HaveTick and Main.Visible and Main.AnimationsTimer.Enabled and
    not IsIconic(Application.Handle) and (DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0) and
    (DATEN.ActorFrameEnabled = 1);
end;

procedure DrawFrame;
var
  Main: THauptschirm;
  Slot: Integer;
  Remaining, Started: Extended;
  OtherCursor: TRect;
  SavedPreview: array[1..SizeOf(MAP.ToolPreviewStorage)] of Byte;
begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if InTick or not ShowsNextFrame then Exit;
  if LanMatch then LANCURS.ShareCursor(Main.Hauptbild);
  if LanGuest and LANPLAY.GuestTickDue then Main.AnimationsTimerTimer(nil);
  Started := Milliseconds;
  Remaining := GlideLeft;
  if not SameView then DARSTELL.MapRedrawn := True;
  InTick := True;
  SavedSlots := Slots^;
  Move(MAP.ToolPreviewStorage, SavedPreview, SizeOf(SavedPreview));
  try
    if MapFacing = TickFacing then
    begin
      Slots^ := TickSlots;
      for Slot := FirstFigure to LastActorSlotIndex do
        with ANIM.PSignedActorSlots(Slots)^[Slot], Figures[Slot] do
        begin
          PixelOffsetX := PixelOffsetX + Round(BehindX * Remaining);
          PixelOffsetY := PixelOffsetY + Round(BehindY * Remaining);
        end;
    end;
    ANIM.CollectAndSortVisibleActors;
    if ToolPreviewActive then EREIGN.UpdateMapToolPreview;
    ANIM.RenderSortedVisibleActors;
    if ToolPreviewActive then EREIGN.RenderMapToolPreview;
    LANCURS.DrawOtherCursor(Main.Hauptbild, OtherCursor);
    ShowFrame(Main.Hauptbild, OtherCursor);
    LANCURS.EraseOtherCursor(Main.Hauptbild);
    if ToolPreviewActive then EREIGN.RestoreObjectBackgroundRects;
    EREIGN.RestoreSortedObjectBackgroundRects;
    PERFVIEW.CountFrame(Milliseconds - Started);
  finally
    Slots^ := SavedSlots;
    Move(SavedPreview, MAP.ToolPreviewStorage, SizeOf(SavedPreview));
    InTick := False;
  end;
end;

function SmoothFrames: Boolean;
begin
  Result := (FrameLimit = 0) or (FrameLimit > OriginalRate);
end;

procedure BeginTick;
begin
  InTick := True;
end;

{ Reads the figures' new places, which CollectAndSortVisibleActors left in the slots. A figure that moved glides on
  from where it is now shown. }
procedure TakePositions(Glide: Extended);
var
  Old: TFigures;
  I, Slot: Integer;
  Remaining: Extended;
  Moved, Comparable: Boolean;
begin
  Old := Figures;
  Remaining := GlideLeft;
  Comparable := SameView;
  if not Comparable then DARSTELL.MapRedrawn := True;
  Moved := False;
  FillChar(Figures, SizeOf(Figures), 0);
  for I := 1 to VisibleActorCount do
  begin
    Slot := VisibleActorsPtr^[I].ActorIndex;
    Figures[Slot].Kind := Slots^[Slot].Kind;
    Figures[Slot].Left := SmallInt(Slots^[Slot].ScreenLeft);
    Figures[Slot].Top := SmallInt(Slots^[Slot].ScreenTop);
    if (Figures[Slot].Kind <> Old[Slot].Kind) or (Figures[Slot].Left <> Old[Slot].Left) or
      (Figures[Slot].Top <> Old[Slot].Top) then Moved := True;
  end;
  if Moved and Comparable then
  begin
    for I := 1 to VisibleActorCount do
    begin
      Slot := VisibleActorsPtr^[I].ActorIndex;
      with Figures[Slot] do
        if Old[Slot].Kind = Kind then
        begin
          BehindX := Old[Slot].Left + Round(Old[Slot].BehindX * Remaining) - Figures[Slot].Left;
          BehindY := Old[Slot].Top + Round(Old[Slot].BehindY * Remaining) - Figures[Slot].Top;
          if (Abs(BehindX) > LongestGlide) or (Abs(BehindY) > LongestGlide) then
          begin
            BehindX := 0;
            BehindY := 0;
          end;
        end;
    end;
    GlideStart := Milliseconds;
    GlideTime := Glide;
  end
  else if Moved then GlideTime := 0
  else Figures := Old;
  TickSlots := Slots^;
  TickFacing := MapFacing;
  TickOriginX := ViewportOriginX;
  TickOriginY := ViewportOriginY;
  TickParity := ViewportParityBias;
  HaveTick := True;
  if Thread = nil then Thread := TFrameThread.Create;
end;

procedure EndTick;
begin
  InTick := False;
  if not SmoothFrames then Exit;
  if LanGuest then TakePositions(LANPLAY.GuestTickLeft)
  else TakePositions(THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Interval);
end;

function IsBusy: Boolean;
begin
  Result := InTick;
end;

procedure MoveFigures;
begin
  if InTick or not ShowsNextFrame then Exit;
  ANIM.CollectAndSortVisibleActors;
  EndTick;
end;

procedure DrawSoon;
begin
  if (Thread <> nil) and not DrawsSoon then DrawsSoon := PostMessage(Thread.Window, SoonMessage, 0, 0);
end;

constructor TFrameThread.Create;
var
  Screen: HDC;
  Rate: Integer;
begin
  inherited Create(True);
  Window := Classes.AllocateHWnd(HandleMessage);
  Drawn := CreateEvent(nil, False, False, nil);
  QueryPerformanceFrequency(ClockRate);
  Screen := GetDC(0);
  Rate := GetDeviceCaps(Screen, VREFRESH);
  ReleaseDC(0, Screen);
  if Rate < 2 then Rate := FallbackRefreshRate; { 0 and 1 mean the driver's default }
  RefreshPeriod := ClockRate div Rate;
  if FrameLimit > 0 then Period := ClockRate div FrameLimit;
  if VSync then
  begin
    if Period < RefreshPeriod then Period := RefreshPeriod;
    FDwmModule := LoadLibrary('dwmapi.dll'); { absent before Windows Vista }
    if FDwmModule <> 0 then @Flush := GetProcAddress(FDwmModule, 'DwmFlush');
  end;
  timeBeginPeriod(1);
  Resume;
end;

destructor TFrameThread.Destroy;
begin
  Terminate;
  SetEvent(Drawn);
  while WaitForSingleObject(Handle, 10) = WAIT_TIMEOUT do
    SetEvent(Drawn);
  inherited Destroy;
  timeEndPeriod(1);
  CloseHandle(Drawn);
  Classes.DeallocateHWnd(Window);
  if FDwmModule <> 0 then
  begin
    FreeLibrary(FDwmModule);
    FDwmModule := 0;
  end;
end;

{ DwmFlush returns at the next screen refresh. Without it, or if it does not wait, the clock paces frames. }
procedure TFrameThread.WaitForFrame(var Due: Int64);
const
  MinFlushDeltaDivisor = 10000;
var
  Started: Int64;
begin
  Inc(Due, Period);
  if Due < Clock then Due := Clock;
  if Assigned(Flush) then
    repeat
      Started := Clock;
      if (Flush <> S_OK) or (Clock - Started < ClockRate div MinFlushDeltaDivisor) then
      begin
        @Flush := nil;
        Break;
      end;
    until Terminated or (Clock + RefreshPeriod div 2 >= Due);
  { A sleep may last a millisecond too long, so the last one only yields. }
  while not Terminated and (Clock < Due) and not Assigned(Flush) do
    Sleep(Max(0, (Due - Clock) * 1000 div ClockRate - 1));
end;

procedure TFrameThread.Execute;
var
  Due: Int64;
begin
  Due := Clock;
  while not Terminated do
  begin
    WaitForFrame(Due);
    if Terminated then Break;
    if PostMessage(Window, FrameMessage, 0, 0) then WaitForSingleObject(Drawn, INFINITE);
    Sleep(1); { Windows delivers timers only while no message waits }
  end;
end;

procedure TFrameThread.HandleMessage(var Message: TMessage);
begin
  if Message.Msg = FrameMessage then
    try
      DrawFrame;
    finally
      SetEvent(Drawn);
    end
  else if Message.Msg = SoonMessage then
  begin
    DrawsSoon := False;
    DrawFrame;
  end
  else Message.Result := DefWindowProc(Window, Message.Msg, Message.WParam, Message.LParam);
end;

initialization
finalization
  FreeAndNil(Thread);
end.
