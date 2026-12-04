unit Schirm;
{ Reconstructed scaffold, holiday.exe code segment 4 (16212 bytes).
  This is form unit for THauptschirm; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form THauptschirm, 11 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, SEG24;

type
  TMainCompassToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TMainCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMainMinimizeButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
type
  TUnusedByteBitSet = set of 0..7;
  TVerticalScrollbarImageView = packed record
    Pad: array[0..35] of Byte;      { 0x00 .. 0x23 }
    ImageHeight: Integer;                   { 0x24 .. 0x25 }
  end;
  PVerticalScrollbarImageView = ^TVerticalScrollbarImageView;
  THorizontalScrollbarImageView = packed record
    Pad: array[0..33] of Byte;      { 0x00 .. 0x21 }
    ImageWidth: Integer;                   { 0x22 .. 0x23 }
  end;
  PHorizontalScrollbarImageView = ^THorizontalScrollbarImageView;
  { What TMainWindowStateView.AnimationTimer points at: only the word at +0x1c is read, by
    4:0x2e09 before its MaxInt32 and MinInt32 calls; extent unknown. }
  TAnimationTimerIntervalView = packed record
    Pad: array[0..27] of Byte;      { 0x00 .. 0x1b }
    IntervalWord: Word;                      { 0x1c .. 0x1d }
  end;
  PAnimationTimerIntervalView = ^TAnimationTimerIntervalView;
  { What MAP.EndFormPtr points at, read by 4:0x2e09 (Byte at +0x180) and by
    the mode-2 arm of that ladder; extent unknown, nothing allocated. }
  TEndMenuQuitStateView = packed record
    Pad: array[0..383] of Byte;     { 0x000 .. 0x17f }
    QuitInProgress: Byte;                     { 0x180 }
  end;
  PEndMenuQuitStateView = ^TEndMenuQuitStateView;
  { The dispatch key object behind 4:0x2e09's A2: only the first word is
    read, as the case selector; extent unknown. }
  TKeyWordView = packed record
    KeyCode: Word;                       { 0x00 .. 0x01 }
  end;
  PKeyWordView = ^TKeyWordView;  { What MAP.OverviewMapFormPtr points at. Only the far pointer at +0x18c is read,
    by 4:0x0cf7 before its Far22C6 call, so the object's own extent is
    not established and nothing here is allocated. }
  TOverviewRefreshTarget = packed record
    Pad: array[0..0] of Byte;
  end;
  POverviewRefreshTarget = ^TOverviewRefreshTarget;
  TOverviewRefreshTargetView = packed record
    Pad: array[0..395] of Byte;      { 0x00 .. 0x18b }
    RefreshControl: POverviewRefreshTarget;                 { 0x18c .. 0x18f }
  end;
  POverviewRefreshTargetView = ^TOverviewRefreshTargetView;
  { Borrowed main-form view for the observed timer reference at +0x190. }
  TMainWindowTimerView = packed record
    Pad: array[0..399] of Byte;      { 0x000 .. 0x18f }
    AnimationTimer: Pointer;                   { 0x190 .. 0x193 }
  end;
  PMainWindowTimerView = ^TMainWindowTimerView;
  { Four object references released by the close wrapper. }
  TMainWindowBitmapView = packed record
    SkippedBeforeButtonBitmaps: array[0..423] of Byte;    { 0x000 .. 0x1a7 }
    CompassBitmap, PressedCompassBitmap, MinimizeBitmap, PressedMinimizeBitmap: TObject;  { 0x1a8 .. 0x1b7 }
  end;
  { The twenty-one BlockRead/BlockWrite field addresses of 4:0x2909 and 4:0x2b1d. }
  { Each pad lands on the offset the call site adds to the record base. }
  TMainWindowStateView = packed record
    SkippedBeforeUnresolvedFormByte: array[0..270] of Byte;      { 0x000 .. 0x10e }
    UnresolvedFormByte: Byte;                       { 0x10f }
    SkippedBeforeScrollImages: array[0..119] of Byte;    { 0x110 .. 0x187 }
    VerticalScrollbarImage: PVerticalScrollbarImageView;                  { 0x188 .. 0x18b }
    HorizontalScrollbarImage: PHorizontalScrollbarImageView;                  { 0x18c .. 0x18f }
    AnimationTimer: PAnimationTimerIntervalView;               { 0x190 .. 0x193 }
    SkippedInfoAndStatusImages: array[0..7] of Byte;      { 0x194 .. 0x19b }
    CompassButtonImage: Pointer;                  { 0x19c .. 0x19f }
    CloseButtonImage: Pointer;                  { 0x1a0 .. 0x1a3 }
    MinimizeButtonImage: Pointer;                  { 0x1a4 .. 0x1a7 }
    ButtonBitmapBytes: array[0..15] of Byte;     { 0x1a8 .. 0x1b7 }
    HorizontalThumbGrabOffset: Integer;                    { 0x1b8 .. 0x1b9 }
    VerticalThumbGrabOffset: Integer;                    { 0x1ba .. 0x1bb }
    VerticalMaximum, VerticalMinimum, VerticalPosition: Integer;        { 0x1bc .. 0x1c1 }
    HorizontalMaximum, HorizontalMinimum, HorizontalPosition: Integer;        { 0x1c2 .. 0x1c7 }
    PreviousThumbOffset: LongInt;                    { 0x1c8 .. 0x1cb }
    HorizontalThumbDragging, VerticalThumbDragging, LeftArrowPressed, RightArrowPressed: Byte;     { 0x1cc .. 0x1cf }
    UpArrowPressed, DownArrowPressed: Byte;                 { 0x1d0 .. 0x1d1 }
    MapPanAnchorBits: LongInt;                    { 0x1d2 .. 0x1d5 }
    AccountingTicks, CalendarTicks: Word;                 { 0x1d6 .. 0x1d9 }
    TitleDoubleClick: Byte;                       { 0x1da }
    MinimizeButtonStorage: array[0..277] of Byte;    { 0x1db .. 0x2f0 }
    CloseButtonStorage: array[0..277] of Byte;    { 0x2f1 .. 0x406 }
    HasPointerShiftState: Byte;                       { 0x407 }
    ScrollCoordinateX: Integer;                    { 0x408 .. 0x409 }
    ScrollCoordinateY: Integer;                    { 0x40a .. 0x40b }
    CompassToggleStorage: array[0..270] of Byte;    { 0x40c .. 0x51a }
    UnresolvedSavedTailByte: Byte;                       { 0x51b }
  end;
  { Reconstruction-only opaque view for 4:0x32C0 KleinbildMouseDown,
    never allocated in our build: prefix 420B to the stored far
    pointer at +0x1A4, pointer 4B, gap 51B (0x1DB-0x1A8) to the
    receiver at +0x1DB. Total before Disp = 420+4+51 = 475
    = 0x1DB. Receiver is a synthetic nine-byte nonvirtual
    ancestor (Activate to RestoreBackground plus Hit as the sixth virtual) so
    the call emits VMT+9 and slot 0x1C; original class/ancestor/
    VMT slot identity is unknown, and extent beyond receiver
    plus Hit read is unestablished. No VMT install, constructor
    or storage is created. Tail 29:22C6 proven as Controls Refresh
    (19 bytes, 9 instructions, VMT slot 48, retf4); the actual
    declaring base is TControl, the lowest VCL base checked. }
  TMainButtonDispatchBase = object
    TopLowByte, TopHighByte, LeftLowByte, LeftHighByte: Byte;
    WidthLowByte, WidthHighByte, HeightLowByte, HeightHighByte, Enabled: Byte;
  end;
  TMainButtonDispatch = object(TMainButtonDispatchBase)
    procedure Activate; virtual;
    procedure Enable(Component: Pointer); virtual;
    procedure Disable; virtual;
    procedure Draw; virtual;
    procedure RestoreBackground; virtual;
    function HandleMouseDown(X, Y: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(X, Y: Word; Image: Pointer): Boolean; virtual;
  end;
  TMainMinimizeControlView = packed record
    SkippedBeforeMinimizeImage: array[0..419] of Byte;      { 0x000 .. 0x1A3 }
    MinimizeImage: Pointer;        { 0x1A4 .. 0x1A7 }
    SkippedBeforeMinimizeButton: array[0..50] of Byte;     { 0x1A8 .. 0x1DA }
    MinimizeButton: TMainButtonDispatch;           { 0x1DB }
  end;
  PMainMinimizeControlView = ^TMainMinimizeControlView;

  { Non-owning close-button view: stored pointer $1A0, inline receiver $2F1. }
  TMainCloseControlView = packed record
    SkippedBeforeCloseImage: array[0..415] of Byte;
    CloseImage: Pointer;
    SkippedBeforeCloseButton: array[0..332] of Byte;
    CloseButton: TMainButtonDispatch;
  end;
  PMainCloseControlView = ^TMainCloseControlView;

procedure RedrawMainMap(Window: Pointer);
procedure ShowInfoBoxAtCursor(Window: Pointer);
procedure HideMainInfoBox(var Sender);
procedure IslandInfoButtonHook(var Window);
procedure GlobalInfoButtonHook(var Window);
procedure RefreshMainMapScrollbars(var Window: TMainWindowStateView);
procedure RestoreMapScrollbarBackgrounds(Window: Pointer);
procedure SetViewportOriginFromScrollCoordinates(var Window: TMainWindowStateView);
procedure SetRoundedViewportOriginFromScrollCoordinates(var Window: TMainWindowStateView);
procedure SetScrollCoordinatesFromViewportOrigin(var Window: TMainWindowStateView);
procedure RecenterMainMapViewport(MapX, MapY: Integer; Window: Pointer);
procedure ScrollMainMapViewport(DeltaX, DeltaY: Integer; var Window: TMainWindowStateView);
procedure InitializeVerticalMapScrollbar(Left, Top, Width, Height: Integer; Window: Pointer);
procedure SetVerticalMapScrollbarRange(Minimum, Maximum, Position: Word; var Window: TMainWindowStateView);
function VerticalMapScrollbarThumbY(var Window: TMainWindowStateView): LongInt;
procedure DrawVerticalMapScrollbarThumb(var Window: TMainWindowStateView);
procedure RestoreVerticalMapScrollbarBackground(Window: Pointer);
procedure StepVerticalMapScrollbar(Delta: Integer; var Window: TMainWindowStateView);
procedure InitializeHorizontalMapScrollbar(Left, Top, Width, Height: Integer; Window: Pointer);
procedure SetHorizontalMapScrollbarRange(Minimum, Maximum, Position: Word; var Window: TMainWindowStateView);
function HorizontalMapScrollbarThumbX(var Window: TMainWindowStateView): LongInt;
procedure DrawHorizontalMapScrollbarThumb(var Window: TMainWindowStateView);
procedure RestoreHorizontalMapScrollbarBackground(Window: Pointer);
procedure StepHorizontalMapScrollbar(Delta: Integer; var Window: TMainWindowStateView);
procedure ApplyMainWindowLayout(Window: Pointer);
procedure RestoreMainWindowImageStrips(Window: Pointer);
procedure DrawMainWindowHeading(Window: Pointer);
procedure PauseMainAnimationTimer;
procedure ResumeMainAnimationTimer;
procedure InitializeMainWindowControls(var Window: TMainWindowStateView);
procedure ActivateMainWindowAfterStartup(Window: Pointer);
procedure WriteMainWindowState(var Stream: File; var Window: TMainWindowStateView);
procedure ReadMainWindowState(var Stream: File; var Window: TMainWindowStateView);


type
  THauptschirm = class(TForm)
    Ueberschriftbild: TImage;
    ButtonImage: TImage;
    Hauptbild: TImage;
    NSScrollbild: TImage;
    WOScrollbild: TImage;
    AnimationsTimer: TTimer;
    InfoImage: TImage;
    Statusimage: TImage;
    eckimage: TImage;
    CloseBild: TImage;
    Kleinbild: TImage;
  private
    { Observed private references; original field names and subclasses are unresolved. }
    CloseObjects: array[0..3] of TObject;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..875] of Byte;
  published
    procedure InfoboxOKButtonClick(Sender: TObject);
    procedure InfoboxInselbuttonClick(Sender: TObject);
    procedure InselboxOkbuttonClick(Sender: TObject);
    procedure GlobalboxOkbuttonClick(Sender: TObject);
    procedure InfoboxGlobalbuttonClick(Sender: TObject);
    procedure CloseButtonDblClick(Sender: TObject);
    procedure MinimizeButtonClick(Sender: TObject);
    procedure NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure WOScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure WOScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure WOScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ButtonImageClick(Sender: TObject);
    procedure ButtonImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HauptbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HauptbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HauptbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure AnimationsTimerTimer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  end;

{$I SCHIRM.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, SESSION, HELP, ABRECHNE, MIDIPLAY, BAUMENU, MAPTOOLS, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN,
  HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses WinProcs, WinTypes, ABRECHNE, BAUMENU, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE,
  HELP, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

procedure TMainButtonDispatch.Activate;
begin
end;

procedure TMainButtonDispatch.Enable(Component: Pointer);
begin
end;

procedure TMainButtonDispatch.Disable;
begin
end;

procedure TMainButtonDispatch.Draw;
begin
end;

procedure TMainButtonDispatch.RestoreBackground;
begin
end;

function TMainButtonDispatch.HandleMouseDown(X, Y: Word; Image: Pointer): Boolean;
begin
  HandleMouseDown := False;
end;

function TMainButtonDispatch.HandleMouseUp(X, Y: Word; Image: Pointer): Boolean;
begin
  HandleMouseUp := False;
end;

{ ADDRESS: MAIN 0x00040456 }
procedure TMainCompassToggle.Activate;
begin
  if Selected <> 0 then
    ExpandCompass(MAP.CompassFormPtr^)
  else
    CollapseCompass(MAP.CompassFormPtr^);
end;

{ ADDRESS: MAIN 0x00040480 }
procedure TMainCloseButton.Activate;
begin
  if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
    TForm(MAP.EndFormPtr).Show;
end;

{ ADDRESS: MAIN 0x0004049e }
procedure TMainMinimizeButton.Activate;
begin
  Application.Minimize;
end;

{ ADDRESS: MAIN 0x000404b0 }
procedure RedrawMainMap(Window: Pointer);
begin
  RenderFullMapView;
end;

{ ADDRESS: MAIN 0x000404bc }
procedure ShowInfoBoxAtCursor(Window: Pointer);
var
  Cursor: TPoint;
  R: array[0..3] of Integer;
  { The native call pushes R[1]:R[0] as one LongInt. }
  PackedTile: LongInt absolute R;
begin
  WinProcs.GetCursorPos(Cursor);
  BAUMENU.ReadCursorMapCell(R);
  R[3] := Cursor.X - TControl(MAP.MainScreenFormPtr).Left;
  R[2] := Cursor.Y - TControl(MAP.MainScreenFormPtr).Top;
  INFOBOXU.ShowInfoBoxByCursor(R[3], R[2], PackedTile, INFOBOXU.TInfoBoxState(MAP.InfoBoxFormPtr^));
end;

{ ADDRESS: MAIN 0x0004050b }
procedure HideMainInfoBox;
begin
  INFOBOXU.HideInfoBox(@GFX.PByte6(MAP.InfoBoxFormPtr)^);
end;

{ ADDRESS: MAIN 0x0004051d }
procedure THauptschirm.InfoboxOKButtonClick(Sender: TObject);
begin
  HideMainInfoBox(Pointer(Self)^);
end;

{ ADDRESS: MAIN 0x0004052e }
procedure THauptschirm.InfoboxInselbuttonClick(Sender: TObject);
begin
  HideMainInfoBox(Pointer(Self)^);
  IslandInfoButtonHook(Pointer(Self)^);
end;

{ ADDRESS: MAIN 0x00040549 }
procedure THauptschirm.InselboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x00040550 }
procedure IslandInfoButtonHook;
var
  ReservedFrame: LongInt;
begin
end;

{ ADDRESS: MAIN 0x00040558 }
procedure THauptschirm.GlobalboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x0004055f }
procedure GlobalInfoButtonHook;
begin
end;

{ ADDRESS: MAIN 0x00040566 }
procedure THauptschirm.InfoboxGlobalbuttonClick(Sender: TObject);
begin
  GlobalInfoButtonHook(Pointer(Self)^);
end;

{ ADDRESS: MAIN 0x00040577 }
procedure THauptschirm.CloseButtonDblClick(Sender: TObject);
begin
  if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
    TForm(MAP.EndFormPtr).Show;
end;

{ ADDRESS: MAIN 0x00040595 }
procedure THauptschirm.MinimizeButtonClick(Sender: TObject);
begin
  Application.Minimize;
end;

{ ADDRESS: MAIN 0x000405a7 }
procedure RefreshMainMapScrollbars(var Window: TMainWindowStateView);
begin
  if DATEN.PadData1200_00CA[$74] <> 0 then
    SetRoundedViewportOriginFromScrollCoordinates(Window)
  else
    SetViewportOriginFromScrollCoordinates(Window);
  RestoreVerticalMapScrollbarBackground(@Window);
  RestoreHorizontalMapScrollbarBackground(@Window);
  case DATEN.MapFacing of
      0: begin
        Window.VerticalPosition := Window.ScrollCoordinateY;
        Window.HorizontalPosition := Window.ScrollCoordinateX;
      end;
      1: begin
        Window.VerticalPosition := Window.VerticalMaximum - Window.ScrollCoordinateX;
        Window.HorizontalPosition := Window.ScrollCoordinateY;
      end;
      2: begin
        Window.VerticalPosition := Window.VerticalMaximum - Window.ScrollCoordinateY;
        Window.HorizontalPosition := Window.HorizontalMaximum - Window.ScrollCoordinateX;
      end;
      3: begin
        Window.VerticalPosition := Window.ScrollCoordinateX;
        Window.HorizontalPosition := Window.HorizontalMaximum - Window.ScrollCoordinateY;
      end;
    end;
  DrawVerticalMapScrollbarThumb(Window);
  DrawHorizontalMapScrollbarThumb(Window);
end;

{ ADDRESS: MAIN 0x0004067c }
procedure RestoreMapScrollbarBackgrounds;
begin
  RestoreVerticalMapScrollbarBackground(@GFX.PByte6(Window)^);
  RestoreHorizontalMapScrollbarBackground(@GFX.PByte6(Window)^);
end;

{ ADDRESS: MAIN 0x00040697 }
procedure SetViewportOriginFromScrollCoordinates(var Window: TMainWindowStateView);
begin
  MAP.ViewportOriginY := ((Window.ScrollCoordinateY + $3E8 - Window.ScrollCoordinateX) div 2) + $7D - $1F4;
  MAP.ViewportOriginX := ((Window.ScrollCoordinateX + $3E8 + Window.ScrollCoordinateY + 1) div 2) + (-$7E) - $1F4;
  MAP.ViewportParityBias := (Window.ScrollCoordinateX + $FA + Window.ScrollCoordinateY) mod 2;
end;

{ ADDRESS: MAIN 0x000406f1 }
procedure SetRoundedViewportOriginFromScrollCoordinates(var Window: TMainWindowStateView);
begin
  MAP.ViewportOriginY := ((Window.ScrollCoordinateY + $3E8 - Window.ScrollCoordinateX + 1) div 2) + $7D - $1F4;
  MAP.ViewportOriginX := ((Window.ScrollCoordinateX + $3E8 + Window.ScrollCoordinateY + 2) div 2) + (-$7E) - $1F4;
  MAP.ViewportParityBias := (Window.ScrollCoordinateX + $FA + Window.ScrollCoordinateY) mod 2;
end;

{ ADDRESS: MAIN 0x0004074d }
procedure SetScrollCoordinatesFromViewportOrigin(var Window: TMainWindowStateView);
begin
  Window.ScrollCoordinateX := LongInt(MAP.ViewportOriginXSigned) + $FA - LongInt(MAP.ViewportOriginYSigned);
  Window.ScrollCoordinateY := LongInt(MAP.ViewportOriginXSigned) + LongInt(MAP.ViewportOriginYSigned);
end;

{ ADDRESS: MAIN 0x00040787 }
procedure RecenterMainMapViewport(MapX, MapY: Integer; Window: Pointer);
type
  PWindowState = ^TMainWindowStateView;
begin
  UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  MAP.ViewportOriginXSigned := MapX - 10;
  MAP.ViewportOriginYSigned := MapY;
  SetScrollCoordinatesFromViewportOrigin(PWindowState(Window)^);
  RefreshMainMapScrollbars(PWindowState(Window)^);
  DARSTELL.RenderFullMapView;
  UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TControl(POverviewRefreshTargetView(MAP.OverviewMapFormPtr)^.RefreshControl).Refresh;
end;

{ ADDRESS: MAIN 0x000407dc }
procedure ScrollMainMapViewport(DeltaX, DeltaY: Integer; var Window: TMainWindowStateView);
begin
  ANIM.ClearInitialActorSlotKinds;
  case DATEN.MapFacing of
    0: begin
      Window.ScrollCoordinateX := Window.ScrollCoordinateX + DeltaX;
      Window.ScrollCoordinateY := Window.ScrollCoordinateY + DeltaY;
      Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.HorizontalMinimum),
        Window.HorizontalMaximum));
      Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.VerticalMinimum),
        Window.VerticalMaximum));
      SetViewportOriginFromScrollCoordinates(Window);
      DARSTELL.ScrollMapView(DeltaX, DeltaY);
    end;
    1: begin
      Window.ScrollCoordinateX := Window.ScrollCoordinateX - DeltaY;
      Window.ScrollCoordinateY := Window.ScrollCoordinateY + DeltaX;
      Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.VerticalMinimum),
        Window.VerticalMaximum));
      Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.HorizontalMinimum),
        Window.HorizontalMaximum));
      SetViewportOriginFromScrollCoordinates(Window);
      DARSTELL.ScrollMapView(-DeltaY, DeltaX);
    end;
    2: begin
      Window.ScrollCoordinateX := Window.ScrollCoordinateX - DeltaX;
      Window.ScrollCoordinateY := Window.ScrollCoordinateY - DeltaY;
      Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.HorizontalMinimum),
        Window.HorizontalMaximum));
      Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.VerticalMinimum),
        Window.VerticalMaximum));
      SetViewportOriginFromScrollCoordinates(Window);
      DARSTELL.ScrollMapView(-DeltaX, -DeltaY);
    end;
    3: begin
      Window.ScrollCoordinateX := Window.ScrollCoordinateX + DeltaY;
      Window.ScrollCoordinateY := Window.ScrollCoordinateY - DeltaX;
      Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.VerticalMinimum),
        Window.VerticalMaximum));
      Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.HorizontalMinimum),
        Window.HorizontalMaximum));
      SetViewportOriginFromScrollCoordinates(Window);
      DARSTELL.ScrollMapView(DeltaY, -DeltaX);
    end;
  end;
  ANIM.RenderAnimationFrame;
end;

{ ADDRESS: MAIN 0x00040a55 }
procedure InitializeVerticalMapScrollbar(Left, Top, Width, Height: Integer; Window: Pointer);
type
  PWindowState = ^TMainWindowStateView;
  PBitmapSlot = ^Pointer;
var
  Src, Dest: Word;
begin
  TImage(PWindowState(MAP.MainScreenFormPtr)^.VerticalScrollbarImage).Left := Left;
  TImage(PWindowState(MAP.MainScreenFormPtr)^.VerticalScrollbarImage).Top := Top;
  TImage(PWindowState(MAP.MainScreenFormPtr)^.VerticalScrollbarImage).Width := Width;
  TImage(PWindowState(MAP.MainScreenFormPtr)^.VerticalScrollbarImage).Height := Height;
  Src := Graphics.TBitmap(PBitmapSlot(@MAP.Pad5FE4[$36])^).Canvas.Handle;
  Dest := TImage(PWindowState(Window)^.VerticalScrollbarImage).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, TImage(PWindowState(Window)^.VerticalScrollbarImage).Width,
    TImage(PWindowState(Window)^.VerticalScrollbarImage).Height, Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00040b0f }
procedure SetVerticalMapScrollbarRange;
begin
  Window.VerticalMinimum := Minimum;
  Window.VerticalMaximum := Maximum;
  Window.VerticalPosition := Position;
  DrawVerticalMapScrollbarThumb(Window);
end;

{ ADDRESS: MAIN 0x00040b38 }
function VerticalMapScrollbarThumbY(var Window: TMainWindowStateView): LongInt;
const ScrollArrowPixels = 16; ThumbTravelInset = 19;
var
  Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition: LongInt;
begin
  Minimum := Window.VerticalMinimum;
  Maximum := Window.VerticalMaximum;
  Position := Window.VerticalPosition;
  ArrowSize := ScrollArrowPixels;
  TravelExtent := Window.VerticalScrollbarImage^.ImageHeight - ScrollArrowPixels - ThumbTravelInset;
  ThumbPosition := ((Position - Minimum) * (TravelExtent - ArrowSize) +
    (Maximum - Minimum) * ArrowSize) div (Maximum - Minimum);
  Result := ThumbPosition;
end;

{ ADDRESS: MAIN 0x00040bf4 }
procedure DrawVerticalMapScrollbarThumb(var Window: TMainWindowStateView);
type
  PBitmapSlot = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PBitmapSlot(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(Window.VerticalScrollbarImage).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Integer(VerticalMapScrollbarThumbY(Window)), 16, 20,
    Src, 0, 16, $008800C6);
  WinProcs.BitBlt(Dest, 0, Integer(VerticalMapScrollbarThumbY(Window)), 16, 20,
    Src, 16, 16, $00660046);
  TImage(Window.VerticalScrollbarImage).Refresh;
end;

{ ADDRESS: MAIN 0x00040c8b }
procedure RestoreVerticalMapScrollbarBackground(Window: Pointer);
type
  PWindowState = ^TMainWindowStateView;
  PBitmapSlot = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PBitmapSlot(@MAP.Pad5FE4[$36])^).Canvas.Handle;
  Dest := TImage(PWindowState(Window)^.VerticalScrollbarImage).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Integer(VerticalMapScrollbarThumbY(PWindowState(Window)^)), 16, 20,
    Src, 0, Integer(VerticalMapScrollbarThumbY(PWindowState(Window)^)), $00CC0020);
end;

{ ADDRESS: MAIN 0x00040cf7 }
procedure StepVerticalMapScrollbar;
var
  NewPosition, ScrollDelta: Integer;
begin
  NewPosition := Window.VerticalPosition + Delta;
  if NewPosition < Window.VerticalMinimum then
    NewPosition := Window.VerticalMinimum
  else if NewPosition > Window.VerticalMaximum then
    NewPosition := Window.VerticalMaximum;
  ScrollDelta := NewPosition - Window.VerticalPosition;
  RestoreVerticalMapScrollbarBackground(@Window);
  Window.VerticalPosition := NewPosition;
  DrawVerticalMapScrollbarThumb(Window);
  EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(0, ScrollDelta, Window);
  DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TControl(@Byte(POverviewRefreshTargetView(MAP.OverviewMapFormPtr)^.RefreshControl^)).Refresh;
end;

{ ADDRESS: MAIN 0x00040d92 }
procedure THauptschirm.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PThumbGrabOffset = ^Integer;
  PPreviousThumbOffset = ^LongInt;
  PScrollBitmapSlot = ^Pointer;
var Src, Dest: Word;
begin
  if Shift = [ssLeft] then
  begin
    if Y <= 16 then
    begin
      Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$3E])^).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$18] := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(-1, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 1;
    end
    else if NSScrollbild.Height - 16 <= Y then
    begin
      Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$42])^).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$19] := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(1, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 4;
    end
    else if LongInt(Y) < VerticalMapScrollbarThumbY(PWindowState(Self)^) then
    begin
      StepVerticalMapScrollbar(-16, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 2;
    end
    else if LongInt(Y) > VerticalMapScrollbarThumbY(PWindowState(Self)^) + 15 then
    begin
      StepVerticalMapScrollbar(16, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 3;
    end
    else
    begin
      PThumbGrabOffset(@UnrecoveredState[2])^ := LongInt(Y) - VerticalMapScrollbarThumbY(PWindowState(Self)^);
      UnrecoveredState[$15] := 1;
      PPreviousThumbOffset(@UnrecoveredState[$10])^ := Y - PThumbGrabOffset(@UnrecoveredState[2])^;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00040fa2 }
procedure THauptschirm.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PScrollWord = ^Integer;
  PScrollLong = ^LongInt;
var ThumbOffset: LongInt;
begin
  if (ssLeft in Shift) and (UnrecoveredState[$15] <> 0) and
     (Y > 16) and (NSScrollbild.Height - 16 > Y) then
  begin
    ThumbOffset := Y - PScrollWord(@UnrecoveredState[2])^;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > NSScrollbild.Height - 14 then
      ThumbOffset := NSScrollbild.Height - 14;
    StepVerticalMapScrollbar(Integer(((ThumbOffset - PScrollLong(@UnrecoveredState[$10])^) *
      LongInt(PScrollWord(@UnrecoveredState[4])^ - PScrollWord(@UnrecoveredState[6])^) +
      LongInt((NSScrollbild.Height - 47) div 2)) div LongInt(NSScrollbild.Height - 48)), PWindowState(Self)^);
    PScrollLong(@UnrecoveredState[$10])^ := ThumbOffset;
  end;
end;

{ ADDRESS: MAIN 0x000410b6 }
procedure THauptschirm.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PScrollBitmapSlot = ^Pointer;
var Src, Dest: Word;
begin
  if UnrecoveredState[$19] <> 0 then
  begin
    Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$36])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16,
      Src, 0, NSScrollbild.Height - 16, $00CC0020);
    UnrecoveredState[$19] := 0;
    NSScrollbild.Refresh;
  end;
  if UnrecoveredState[$18] <> 0 then
  begin
    Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$36])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
    UnrecoveredState[$18] := 0;
    NSScrollbild.Refresh;
  end;
  UnrecoveredState[$15] := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;
end;

{ ADDRESS: MAIN 0x000411dd }
procedure InitializeHorizontalMapScrollbar(Left, Top, Width, Height: Integer; Window: Pointer);
type
  PWindowState = ^TMainWindowStateView;
  PScrollBitmapSlot = ^Pointer;
var
  Src, Dest: Word;
begin
  TImage(PWindowState(MAP.MainScreenFormPtr)^.HorizontalScrollbarImage).Left := Left;
  TImage(PWindowState(MAP.MainScreenFormPtr)^.HorizontalScrollbarImage).Top := Top;
  TImage(PWindowState(MAP.MainScreenFormPtr)^.HorizontalScrollbarImage).Width := Width;
  TImage(PWindowState(MAP.MainScreenFormPtr)^.HorizontalScrollbarImage).Height := Height;
  Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
  Dest := TImage(PWindowState(Window)^.HorizontalScrollbarImage).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, TImage(PWindowState(Window)^.HorizontalScrollbarImage).Width,
    TImage(PWindowState(Window)^.HorizontalScrollbarImage).Height, Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00041297 }
procedure SetHorizontalMapScrollbarRange;
begin
  Window.HorizontalMinimum := Minimum;
  Window.HorizontalMaximum := Maximum;
  Window.HorizontalPosition := Position;
  DrawHorizontalMapScrollbarThumb(Window);
end;

{ ADDRESS: MAIN 0x000412c0 }
function HorizontalMapScrollbarThumbX(var Window: TMainWindowStateView): LongInt;
const ScrollArrowPixels = 16; ThumbTravelInset = 19;
var
  Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition: LongInt;
begin
  Minimum := Window.HorizontalMinimum;
  Maximum := Window.HorizontalMaximum;
  Position := Window.HorizontalPosition;
  ArrowSize := ScrollArrowPixels;
  TravelExtent := Window.HorizontalScrollbarImage^.ImageWidth - ScrollArrowPixels - ThumbTravelInset;
  ThumbPosition := ((Position - Minimum) * (TravelExtent - ArrowSize) +
    (Maximum - Minimum) * ArrowSize) div (Maximum - Minimum);
  Result := ThumbPosition;
end;

{ ADDRESS: MAIN 0x0004137c }
procedure DrawHorizontalMapScrollbarThumb(var Window: TMainWindowStateView);
type
  PScrollBitmapSlot = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(Window.HorizontalScrollbarImage).Canvas.Handle;
  WinProcs.BitBlt(Dest, Integer(HorizontalMapScrollbarThumbX(Window)), 0, 20, 16,
    Src, 0, 0, $008800C6);
  WinProcs.BitBlt(Dest, Integer(HorizontalMapScrollbarThumbX(Window)), 0, 20, 16,
    Src, 20, 0, $00660046);
  TImage(Window.HorizontalScrollbarImage).Refresh;
end;

{ ADDRESS: MAIN 0x00041413 }
procedure RestoreHorizontalMapScrollbarBackground(Window: Pointer);
type
  PWindowState = ^TMainWindowStateView;
  PScrollBitmapSlot = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
  Dest := TImage(PWindowState(Window)^.HorizontalScrollbarImage).Canvas.Handle;
  WinProcs.BitBlt(Dest, Integer(HorizontalMapScrollbarThumbX(PWindowState(Window)^)), 0, 20, 16,
    Src, Integer(HorizontalMapScrollbarThumbX(PWindowState(Window)^)), 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x0004147f }
procedure StepHorizontalMapScrollbar;
var
  NewPosition, ScrollDelta: Integer;
begin
  NewPosition := Window.HorizontalPosition + Delta;
  if NewPosition < Window.HorizontalMinimum then
    NewPosition := Window.HorizontalMinimum
  else if NewPosition > Window.HorizontalMaximum then
    NewPosition := Window.HorizontalMaximum;
  ScrollDelta := NewPosition - Window.HorizontalPosition;
  RestoreHorizontalMapScrollbarBackground(@Window);
  Window.HorizontalPosition := NewPosition;
  DrawHorizontalMapScrollbarThumb(Window);
  EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(ScrollDelta, 0, Window);
  DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TControl(@Byte(POverviewRefreshTargetView(MAP.OverviewMapFormPtr)^.RefreshControl^)).Refresh;
end;

{ ADDRESS: MAIN 0x0004151a }
procedure THauptschirm.WOScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PThumbGrabOffset = ^Integer;
  PPreviousThumbOffset = ^LongInt;
var Src, Dest: Word;
begin
  if Shift = [ssLeft] then
  begin
    if X <= 16 then
    begin
      Src := Graphics.TBitmap(MAP.LeftScrollPressedBitmap).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$16] := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(-1, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 5;
    end
    else if WOScrollbild.Width - 16 <= X then
    begin
      Src := Graphics.TBitmap(MAP.RightScrollPressedBitmap).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$17] := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(1, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 8;
    end
    else if LongInt(X) < HorizontalMapScrollbarThumbX(PWindowState(Self)^) then
    begin
      StepHorizontalMapScrollbar(-18, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 6;
    end
    else if LongInt(X) > HorizontalMapScrollbarThumbX(PWindowState(Self)^) + 15 then
    begin
      StepHorizontalMapScrollbar(18, PWindowState(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 7;
    end
    else
    begin
      PThumbGrabOffset(@UnrecoveredState[0])^ := LongInt(X) - HorizontalMapScrollbarThumbX(PWindowState(Self)^);
      UnrecoveredState[$14] := 1;
      PPreviousThumbOffset(@UnrecoveredState[$10])^ := X - PThumbGrabOffset(@UnrecoveredState[0])^;
    end;
  end;
end;

{ ADDRESS: MAIN 0x0004172a }
procedure THauptschirm.WOScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PScrollWord = ^Integer;
  PScrollLong = ^LongInt;
var ThumbOffset: Integer; Reserved: Word;
begin
  if (ssLeft in Shift) and (UnrecoveredState[$14] <> 0) and
     (X > 16) and (WOScrollbild.Width - 16 > X) then
  begin
    ThumbOffset := X - PScrollWord(@UnrecoveredState[0])^;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > WOScrollbild.Width - 14 then
      ThumbOffset := WOScrollbild.Width - 14;
    StepHorizontalMapScrollbar(Integer(((LongInt(ThumbOffset) - PScrollLong(@UnrecoveredState[$10])^) *
      LongInt(PScrollWord(@UnrecoveredState[$A])^ - PScrollWord(@UnrecoveredState[$C])^) +
      LongInt((WOScrollbild.Width - 47) div 2)) div LongInt(WOScrollbild.Width - 48)), PWindowState(Self)^);
    PScrollLong(@UnrecoveredState[$10])^ := ThumbOffset;
  end;
end;

{ ADDRESS: MAIN 0x0004181f }
procedure THauptschirm.WOScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PScrollBitmapSlot = ^Pointer;
var Src, Dest: Word;
begin
  if UnrecoveredState[$17] <> 0 then
  begin
    Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
    Dest := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16,
      Src, WOScrollbild.Width - 16, 0, $00CC0020);
    UnrecoveredState[$17] := 0;
    WOScrollbild.Refresh;
  end;
  if UnrecoveredState[$16] <> 0 then
  begin
    Src := Graphics.TBitmap(PScrollBitmapSlot(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
    Dest := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
    UnrecoveredState[$16] := 0;
    WOScrollbild.Refresh;
  end;
  UnrecoveredState[$14] := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;
end;

{ ADDRESS: MAIN 0x00041946 }
procedure THauptschirm.ButtonImageClick(Sender: TObject);
begin
  HandleModeButtonClick;
end;

{ ADDRESS: MAIN 0x00041952 }
procedure THauptschirm.ButtonImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var Reserved: Word; { Preserve the native two-byte frame. }
begin
  MAP.PointerInput.ShiftBits := Byte(Shift);
  if MAP.HoldMouseHistory = 0 then
  begin
    MAP.PointerInput.PreviousMouseX := MAP.PointerInput.MouseX;
    MAP.PointerInput.PreviousMouseY := MAP.PointerInput.MouseY;
  end;
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
  BAUMENU.ClearMouseHistoryHold;
end;

{ ADDRESS: MAIN 0x00041984 }
procedure THauptschirm.HauptbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PMapPanAnchorCoordinate = ^Integer;
var Cursor: TPoint;
begin
  if Shift = [] then UnrecoveredState[$24F] := 0
  else UnrecoveredState[$24F] := 1;
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
  if Shift = [ssLeft] then
  begin

{$IFDEF ENGLISH}
MAPTOOLS.ApplySelectedMapTool
{$ELSE}
SABOTAGE.ApplySelectedMapTool
{$ENDIF}
;
    case MAP.ActiveMapToolMode of
      $10: BeginConstructionLineDrag;
      $16: begin
        MAP.Pad645A[$5E] := 0;
        ShowInfoBoxAtCursor(@PWindowState(Self)^);
      end;
    end;
  end
  else if Shift = [ssLeft, ssDouble] then
  begin
    case MAP.ActiveMapToolMode of
      $16: begin
        MAP.Pad645A[$5E] := 1;
        ShowInfoBoxAtCursor(@PWindowState(Self)^);
      end;
    end;
  end
  else if Shift = [ssRight] then
  begin
    PMapPanAnchorCoordinate(@UnrecoveredState[$1A])^ := TControl(MAP.MainScreenFormPtr).Left + Hauptbild.Left +
      Hauptbild.Width div 2;
    PMapPanAnchorCoordinate(@UnrecoveredState[$1C])^ := TControl(MAP.MainScreenFormPtr).Top + Hauptbild.Top +
      Hauptbild.Height div 2;
    WinProcs.GetCursorPos(Cursor);
    UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    ScrollMainMapViewport((-PMapPanAnchorCoordinate(@UnrecoveredState[$1A])^ + Cursor.X) div 32,
      (-PMapPanAnchorCoordinate(@UnrecoveredState[$1C])^ + Cursor.Y) div 18, PWindowState(Self)^);
    UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    TControl(POverviewRefreshTargetView(MAP.OverviewMapFormPtr)^.RefreshControl).Refresh;
    RefreshMainMapScrollbars(PWindowState(Self)^);
  end
  else Hauptbild.Cursor := 0;
end;

{ ADDRESS: MAIN 0x00041ae6 }
procedure THauptschirm.HauptbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
begin
  if Byte(Shift) = 0 then
    PWindowState(Self)^.HasPointerShiftState := 0
  else
    PWindowState(Self)^.HasPointerShiftState := 1;
  MAP.PointerInput.ShiftBits := Byte(Shift);
  if MAP.HoldMouseHistory = 0 then
  begin
    MAP.PointerInput.PreviousMouseX := MAP.PointerInput.MouseX;
    MAP.PointerInput.PreviousMouseY := MAP.PointerInput.MouseY;
  end;
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
  BAUMENU.ClearMouseHistoryHold;
end;

{ ADDRESS: MAIN 0x00041b31 }
procedure THauptschirm.HauptbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
begin
  if Shift = [] then
    PWindowState(Self)^.HasPointerShiftState := 0
  else
    PWindowState(Self)^.HasPointerShiftState := 1;
  Hauptbild.Cursor := 0;
  case MAP.ActiveMapToolMode of
    $10: if Button = mbLeft then PlaceSelectedConstructionLine;
    $16: if MAP.Pad645A[$5E] = 0 then HideMainInfoBox(PWindowState(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x00041b8e }
procedure THauptschirm.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PDragOffsetPoint = ^TPoint;
begin
  PWindowState(Self)^.TitleDoubleClick := Byte(ssDouble in Shift);
  WinProcs.GetCursorPos(PDragOffsetPoint(@MAP.WindowDragOffset)^);
  PDragOffsetPoint(@MAP.WindowDragOffset)^.X := PDragOffsetPoint(@MAP.WindowDragOffset)^.X -
    TControl(MAP.MainScreenFormPtr).Left;
  PDragOffsetPoint(@MAP.WindowDragOffset)^.Y := PDragOffsetPoint(@MAP.WindowDragOffset)^.Y -
    TControl(MAP.MainScreenFormPtr).Top;
  TForm(MAP.MainScreenFormPtr).ClientHeight := $10;
end;

{ ADDRESS: MAIN 0x00041bd9 }
procedure THauptschirm.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PDragPoint = ^TPoint;
begin
  if ssLeft in Shift then
  begin
    WinProcs.GetCursorPos(PDragPoint(@MAP.WindowDragCursor)^);
    TControl(MAP.MainScreenFormPtr).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - TControl(MAP.MainScreenFormPtr).Width),
      GFX.MaxInt32(0, LongInt(PDragPoint(@MAP.WindowDragCursor)^.X - PDragPoint(@MAP.WindowDragOffset)^.X))));
    TControl(MAP.MainScreenFormPtr).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - TControl(MAP.MainScreenFormPtr).Height),
      GFX.MaxInt32(0, LongInt(PDragPoint(@MAP.WindowDragCursor)^.Y - PDragPoint(@MAP.WindowDragOffset)^.Y))));
  end;
end;

{ ADDRESS: MAIN 0x00041c58 }
procedure THauptschirm.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
  PMainWindowClientHeight = ^Integer;
begin
  if PWindowState(Self)^.TitleDoubleClick = 0 then
    TForm(MAP.MainScreenFormPtr).ClientHeight := PMainWindowClientHeight(@Data1400[$17A])^;
end;

{$F-}
{ ADDRESS: MAIN 0x00041c79 }
procedure ApplyMainControlLayoutRow(Control: Pointer; RowIndex: Integer);
type
  TControlLayoutRow = packed record
    HideControl, Left, Top, Width, Height: Integer;
  end;
  TControlLayoutRows = array[0..10] of TControlLayoutRow;
  PControlLayoutRows = ^TControlLayoutRows;
begin
  TControl(Control).Left := PControlLayoutRows(@DATEN.Data1400[$172])^[RowIndex].Left;
  TControl(Control).Top := PControlLayoutRows(@DATEN.Data1400[$172])^[RowIndex].Top;
  TControl(Control).Width := PControlLayoutRows(@DATEN.Data1400[$172])^[RowIndex].Width;
  TControl(Control).Height := PControlLayoutRows(@DATEN.Data1400[$172])^[RowIndex].Height;
  if PControlLayoutRows(@DATEN.Data1400[$172])^[RowIndex].HideControl = 0 then
    TControl(Control).Show
  else
    TControl(Control).Hide;
end;
{$F+}

{ ADDRESS: MAIN 0x00041ce9 }
procedure ApplyMainWindowLayout(Window: Pointer);
const
  WindowRow = 0;
  HeadingImageRow = 2;
  InfoStripRow = 4;
  ButtonImageRow = 5;
  MainMapImageRow = 6;
  VerticalScrollbarRow = 7;
  StatusStripRow = 8;
  HorizontalScrollbarRow = 9;
  CompassButtonRow = 10;
type
  TMainControlGeometry = packed record
    HideControl, Left, Top, Width, Height: Integer;
  end;
  TMainControlGeometryRows = array[0..10] of TMainControlGeometry;
  PMainControlGeometryRows = ^TMainControlGeometryRows;
  TMainLayoutView = packed record
    Pad: array[0..$17B] of Byte;
    HeadingImage, ButtonImage, MainMapImage: Pointer;
    SkippedScrollbarImagesAndTimer: array[0..11] of Byte;
    InfoStripControl, StatusStripControl, CompassButtonImage: Pointer;
  end;
  PMainLayoutView = ^TMainLayoutView;
begin
  TControl(Window).Width := PMainControlGeometryRows(@DATEN.Data1400[$172])^[WindowRow].Width;
  TControl(Window).Left := Integer(MAP.DisplayWidth) div 2 - PMainControlGeometryRows(
    @DATEN.Data1400[$172])^[WindowRow].Width div 2;
  TControl(Window).Top := Integer(MAP.DisplayHeight) div 2 - PMainControlGeometryRows(
    @DATEN.Data1400[$172])^[WindowRow].Height div 2;
  ApplyMainControlLayoutRow(PMainLayoutView(MAP.MainScreenFormPtr)^.HeadingImage, HeadingImageRow);
  ApplyMainControlLayoutRow(PMainLayoutView(MAP.MainScreenFormPtr)^.InfoStripControl, InfoStripRow);
  ApplyMainControlLayoutRow(PMainLayoutView(MAP.MainScreenFormPtr)^.ButtonImage, ButtonImageRow);
  ApplyMainControlLayoutRow(PMainLayoutView(MAP.MainScreenFormPtr)^.MainMapImage, MainMapImageRow);
  InitializeVerticalMapScrollbar(PMainControlGeometryRows(@DATEN.Data1400[$172])^[VerticalScrollbarRow].Left,
    PMainControlGeometryRows(@DATEN.Data1400[$172])^[VerticalScrollbarRow].Top,
    PMainControlGeometryRows(@DATEN.Data1400[$172])^[VerticalScrollbarRow].Width,
    PMainControlGeometryRows(@DATEN.Data1400[$172])^[VerticalScrollbarRow].Height, @Window^);
  ApplyMainControlLayoutRow(PMainLayoutView(MAP.MainScreenFormPtr)^.StatusStripControl, StatusStripRow);
  InitializeHorizontalMapScrollbar(PMainControlGeometryRows(@DATEN.Data1400[$172])^[HorizontalScrollbarRow].Left,
    PMainControlGeometryRows(@DATEN.Data1400[$172])^[HorizontalScrollbarRow].Top,
    PMainControlGeometryRows(@DATEN.Data1400[$172])^[HorizontalScrollbarRow].Width,
    PMainControlGeometryRows(@DATEN.Data1400[$172])^[HorizontalScrollbarRow].Height, @Window^);
  ApplyMainControlLayoutRow(PMainLayoutView(MAP.MainScreenFormPtr)^.CompassButtonImage, CompassButtonRow);
end;

{ ADDRESS: MAIN 0x00041df3 }
procedure RestoreMainWindowImageStrips(Window: Pointer);
type
  TMainImageStripView = packed record
    SkippedBeforeHeading: array[0..$17B] of Byte;
    Heading: TImage;
    SkippedBeforeInfoStrip: array[0..$13] of Byte;
    InfoStripControl, StatusStripControl: TControl;
  end;
  PMainImageStripView = ^TMainImageStripView;
  TUnusedImageStripString = string;
  PUnusedImageStripString = ^TUnusedImageStripString;
begin
  GFX.RestoreInfoImageStrip(0, PMainImageStripView(Window)^.InfoStripControl.Width);
  GFX.RestoreStatusImageStrip(0, PMainImageStripView(Window)^.StatusStripControl.Width);
  PMainImageStripView(Window)^.Heading.Picture.LoadFromFile(MAP.BitmapDirectory + 'menulei3.bmp');
end;

{ ADDRESS: MAIN 0x00041e4f }
procedure DrawMainWindowHeading(Window: Pointer);
type
  TMainHeadingImageView = packed record
    SkippedBeforeImage: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PMainHeadingImageView = ^TMainHeadingImageView;
  TMainHeadingText = string;
  PMainHeadingText = ^TMainHeadingText;
  PMainHeadingWidth = ^Integer;
  PHeadingCaptionSlot = ^Pointer;
begin
  GFX.DrawBitmapText(PMainHeadingImageView(MAP.MainScreenFormPtr)^.Image, 1, 0, 1,
    PMainHeadingWidth(@Data1400[$18C])^, 1, 1, PMainHeadingText(PHeadingCaptionSlot(@MAP.Pad734E[0])^)^);
end;

{ ADDRESS: MAIN 0x00041e9b }
procedure THauptschirm.AnimationsTimerTimer(Sender: TObject);
type
  PTimerState = ^TMainWindowStateView;
  TTimerHintRoot = packed record
    Prefix: array[0..$FB] of Byte;
    Window: TWinControl;
    Tail: array[0..3] of Byte;
  end;
  TTimerRect = packed record Left, Top, Right, Bottom: Integer; end;
  TTimerRects = array[0..255] of TTimerRect;
  PTimerRects = ^TTimerRects;
  TTimerMoney = packed record
    Prefix: array[0..$183] of Byte;
    Image: TImage;
    Gap: array[0..$509] of Byte;
    Rects: PTimerRects;
    Busy: Byte;
  end;
  PTimerMoney = ^TTimerMoney;
  TTimerOverview = packed record
    Prefix: array[0..$187] of Byte;
    Image: TImage;
    Gap: array[0..$81] of Byte;
    Rects: UEMAP2.POverviewLayoutBounds;
    Busy: Byte;
    Mode: ShortInt;
  end;
  PTimerOverview = ^TTimerOverview;
  TTimerMenuData = packed record
    Prefix: array[0..$15] of Byte;
    Bounds: array[0..22] of packed record Left, Right: Integer; end;
  end;
  TTimerHints = packed record
    case Byte of
      0: (Prefix26: array[0..$25] of Byte; Overview: array[0..255] of Byte);
      1: (Prefix27: array[0..$26] of Byte; Money: array[0..255] of Byte);
      2: (Prefix3C: array[0..$3B] of Byte; Main: array[0..255] of Byte);
  end;
var
  Reserved: Word;
  FinanceItem, OverviewItem, MainMenuItem: ShortInt;
  Cursor: TPoint;
  Found: Boolean;
  HintRoot: TTimerHintRoot absolute MAP.TileAnchorB;
  MenuData: TTimerMenuData absolute DATEN.SlopeAndDisplayStorage;
  Hints: TTimerHints absolute Data1600;
  Period: LongInt absolute DATEN.GameSpeedPeriodLowBytes;
  StatusTicks: Integer absolute DATEN.StatusMessageTicksBytes;
  FrameTick: Integer absolute DATEN.ScheduledEventPhaseBytes;
begin
  DATEN.EnableGameWindowsIfUnblocked;
  if StatusTicks > 0 then
  begin
    Dec(StatusTicks);
    if StatusTicks = 0 then GFX.DrawStatusText(' ');
  end;
  if DATEN.GameFeatureFlags[0] <> 0 then
  begin
    Found := False;
    with PTimerMoney(MAP.FinanceMenuFormPtr)^ do
    begin
    if (TWinControl(@Prefix[0]).Focused or HintRoot.Window.Focused)
        and TControl(@Prefix[0]).Enabled and (PTimerMoney(MAP.FinanceMenuFormPtr)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for FinanceItem := 9 to 14 do
        if GELDMENU.HitTestFinanceItem(Cursor.X - (Image.Left + TControl(@Prefix[0]).Left),
            Cursor.Y - (TControl(@Prefix[0]).Top + Image.Top),
            FinanceItem, GELDMENU.PFinanceItemTableView(@Prefix[0])^) <> 0 then
        begin
          HELP.ShowContextHint(Rects^[FinanceItem].Left + Image.Left
              + TControl(@Prefix[0]).Left,
            Rects^[FinanceItem].Bottom + TControl(@Prefix[0]).Top
              + Image.Top,
            Hints.Money[FinanceItem], DATMENU.PBitmapForm8(HintRoot.Window)^);
          TWinControl(@Prefix[0]).SetFocus;
          Found := True;
          Break;
        end;
    end;
    end;
    with PTimerOverview(MAP.OverviewMapFormPtr)^ do
    begin
    if (TWinControl(@Prefix[0]).Focused or HintRoot.Window.Focused)
        and TControl(@Prefix[0]).Enabled and (PTimerOverview(MAP.OverviewMapFormPtr)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for OverviewItem := 16 to 20 do
        if UEMAP2.HitTestOverviewControl(Cursor.X - (Image.Left + TControl(@Prefix[0]).Left),
            Cursor.Y - (TControl(@Prefix[0]).Top + Image.Top),
            OverviewItem, UEMAP2.POverviewWindowView(@Prefix[0])^) <> 0 then
        begin
          HELP.ShowContextHint(Integer(Rects^[Mode, OverviewItem].Left)
              + Image.Left + TControl(@Prefix[0]).Left,
            Integer(Rects^[Mode, OverviewItem].Bottom)
              + TControl(@Prefix[0]).Top + Image.Top,
            Hints.Overview[OverviewItem], DATMENU.PBitmapForm8(HintRoot.Window)^);
          TWinControl(@Prefix[0]).SetFocus;
          Found := True;
          Break;
        end;
    end;
    end;
    if (Focused or HintRoot.Window.Focused) and Enabled and (UnrecoveredState[$22] = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      if (Top + 34 <= Cursor.Y) and (Top + 59 >= Cursor.Y)
          and (Cursor.X >= Left) and (Left + Width >= Cursor.X) then
      begin
        MainMenuItem := BAUMENU.GetMainMenuItemUnderCursor;
        if MainMenuItem <> 23 then
        begin
          HELP.ShowContextHint(MenuData.Bounds[MainMenuItem].Left + Left, Top + 59,
            Hints.Main[MainMenuItem], DATMENU.PBitmapForm8(HintRoot.Window)^);
          SetFocus;
          Found := True;
        end;
      end;
    end;
    if not Found then
      HELP.CollapseControlHeight(TControl(@PTimerState(HintRoot.Window)^));
  end;
  if DATEN.NewsAudioAndPauseFlags[1] = 0 then
  begin
    Inc(PTimerState(Self)^.AccountingTicks);
    Inc(PTimerState(Self)^.CalendarTicks);
    case PTimerState(Self)^.CalendarTicks of
      1:
{$IFDEF ENGLISH}
TIMEEVNT.AdvanceTimedEvents
{$ELSE}
DATEN.AdvanceTimedEvents
{$ENDIF}
;
      2: SOUND.AdvanceSabotageAndBuildingEvents;
      3, 5: DATEN.UpdateRandomType12Tiles;
      4: ABRECHNE.UpdateClassZeroNodeKind36Tiles;
    end;
    if LongInt(PTimerState(Self)^.CalendarTicks) >= Period * 6 then
    begin
      PTimerState(Self)^.CalendarTicks := 0;
      GFX.AdvanceCalendarDay(GFX.PCalendarFieldsView(MAP.GameCalendar)^);
      GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));

{$IFDEF ENGLISH}
MIDIPLAY.UpdateMidiPlayback
{$ELSE}
BAUMENU.UpdateMidiPlayback
{$ENDIF}
;
    end;
    if LongInt(PTimerState(Self)^.AccountingTicks) >= Period * 1 then
    begin
      PTimerState(Self)^.AccountingTicks := 0;
      ABRECHNE.DispatchAccountingTick;
    end;
  end;
  Inc(FrameTick);
  FrameTick := FrameTick mod 30;
  SEG15.TriggerPhaseScheduledNodeEvents(FrameTick);
  case Word(THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag) of
    0: ;
    1: StepVerticalMapScrollbar(-1, PTimerState(Self)^);
    2: StepVerticalMapScrollbar(-16, PTimerState(Self)^);
    3: StepVerticalMapScrollbar(16, PTimerState(Self)^);
    4: StepVerticalMapScrollbar(1, PTimerState(Self)^);
    5: StepHorizontalMapScrollbar(-1, PTimerState(Self)^);
    6: StepHorizontalMapScrollbar(-18, PTimerState(Self)^);
    7: StepHorizontalMapScrollbar(18, PTimerState(Self)^);
    8: StepHorizontalMapScrollbar(1, PTimerState(Self)^);
  end;
  if DATEN.TerrainEventFlagBytes[1] = 1 then
  begin
    TControl(MAP.MainScreenFormPtr).Left := LongInt(TControl(MAP.MainScreenFormPtr).Left) +
      LongInt(Word(Random(7))) - 3;
    TControl(MAP.MainScreenFormPtr).Top := LongInt(TControl(MAP.MainScreenFormPtr).Top) + LongInt(Word(Random(7))) - 3;
    if PTimerState(Self)^.AccountingTicks = 1 then SOUND.ApplyRandomTileDamageBatch;
  end;
  if Byte(TControl(MAP.MonitorFormPtr).Visible) = 1 then MONITOR.UpdateNewsMonitorPlayback;
  if DATEN.Data0000_004E[6] <> 0 then
  begin
    EREIGN.AdvanceEventActors;
    if DATEN.ActorFrameEnabled = 1 then
    begin
      EREIGN.SpawnWorldAndViewportActors;
      ANIM.CollectAndSortVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.UpdateMapToolPreview;
      ANIM.RenderSortedVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.RenderConstructionPreview;
      THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.RestoreObjectBackgroundRects;
      EREIGN.RestoreSortedObjectBackgroundRects;
    end;
  end
  else THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
end;

{ ADDRESS: MAIN 0x000424a0 }
procedure PauseMainAnimationTimer;
begin
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Enabled := False;
end;

{ ADDRESS: MAIN 0x000424b7 }
procedure ResumeMainAnimationTimer;
begin
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Enabled := True;
end;

{ ADDRESS: MAIN 0x00042501 }
procedure InitializeMainWindowControls(var Window: TMainWindowStateView);
type
  PMainWindowBitmaps = ^TMainWindowBitmapView;
  TAssetRoot = string;
  PAssetRoot = ^TAssetRoot;

begin
  Window.HorizontalThumbDragging := 0;
  Window.VerticalThumbDragging := 0;
  Window.LeftArrowPressed := 0;
  Window.RightArrowPressed := 0;
  Window.UpArrowPressed := 0;
  Window.DownArrowPressed := 0;
  TControl(@Window).Height := 0;
  ApplyMainWindowLayout(@Window);
  RestoreMainWindowImageStrips(@Window);
  DrawMainWindowHeading(@Window);
  Window.ScrollCoordinateX := $F0;
  Window.ScrollCoordinateY := $ED;
  SetViewportOriginFromScrollCoordinates(Window);
  SetVerticalMapScrollbarRange(0, $1DC, Window.ScrollCoordinateY, Window);
  SetHorizontalMapScrollbarRange(0, $1E1, Window.ScrollCoordinateX, Window);

{$IFDEF ENGLISH}
SESSION.RedrawModeButtons
{$ELSE}
DATEN.RedrawModeButtons
{$ENDIF}
;
  PMainWindowBitmaps(@Window)^.CompassBitmap := Graphics.TBitmap.Create;
  PMainWindowBitmaps(@Window)^.PressedCompassBitmap := Graphics.TBitmap.Create;
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.CompassBitmap).LoadFromFile(MAP.BitmapDirectory + 'kompkn.bmp');
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.PressedCompassBitmap).LoadFromFile(MAP.BitmapDirectory + 'kompknpr.bmp');
  PNativeMainCompassToggle(@Window.CompassToggleStorage[0])^.Initialize(
    @PMainWindowBitmaps(@Window)^.CompassBitmap, @PMainWindowBitmaps(@Window)^.PressedCompassBitmap, '', 0, 9, 0, 0, 16,
      16);
  SEG24.PBitmapControlCallView(@Window.CompassToggleStorage[0])^.Enable(Window.CompassButtonImage);
  with TControl(Window.CloseButtonImage) do
  begin
    Height := 16;
    Width := 16;
    Left := 0;
    Top := 0;
  end;
  with TControl(Window.MinimizeButtonImage) do
  begin
    Height := 16;
    Width := 16;
    Left := $270;
    Top := 0;
  end;
  PMainWindowBitmaps(@Window)^.MinimizeBitmap := Graphics.TBitmap.Create;
  PMainWindowBitmaps(@Window)^.PressedMinimizeBitmap := Graphics.TBitmap.Create;
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.MinimizeBitmap).LoadFromFile(MAP.BitmapDirectory + 'minimize.bmp');
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.PressedMinimizeBitmap).LoadFromFile(MAP.BitmapDirectory + 'minimizp.bmp');
  PNativeMainCloseButton(@Window.CloseButtonStorage[0])^.Initialize(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '', 9, 0, 0, 16, 16);
  SEG24.PBitmapControlCallView(@Window.CloseButtonStorage[0])^.Enable(Window.CloseButtonImage);
  PNativeMainMinimizeButton(@Window.MinimizeButtonStorage[0])^.Initialize(
    @PMainWindowBitmaps(@Window)^.MinimizeBitmap, @PMainWindowBitmaps(@Window)^.PressedMinimizeBitmap, '', 9, 0, 0, 16,
      16);
  SEG24.PBitmapControlCallView(@Window.MinimizeButtonStorage[0])^.Enable(Window.MinimizeButtonImage);
  TForm(@Window).Show;
  TControl(@Window).Repaint;
  THauptschirm(@Window).Hauptbild.Repaint;
end;

{ ADDRESS: MAIN 0x0004283b }
procedure ActivateMainWindowAfterStartup(Window: Pointer);
type PMainWindowHeight = ^Integer;
begin
  Data0000_00A0[0] := 1;
  TTimer(PMainWindowTimerView(Window)^.AnimationTimer).Enabled := True;
  TControl(Window).Height := PMainWindowHeight(@Data1400[$17A])^;
end;

{ ADDRESS: MAIN 0x00042866 }
procedure THauptschirm.FormShow;
type
  TBackgroundStartupTimerView = packed record
    SkippedBeforeStartupTimer: array[0..$183] of Byte;
    StartupTimer: Pointer;
  end;
  PBackgroundStartupTimerView = ^TBackgroundStartupTimerView;
  TStartupTimerTagBitsView = packed record
    SkippedBeforeTag: array[0..$B] of Byte;
    TagBits: Pointer;
  end;
  PStartupTimerTagBitsView = ^TStartupTimerTagBitsView;
var SavedTagBits: Pointer;
begin
  SavedTagBits := PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits;
  PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits := nil;
  Application.ProcessMessages;
  PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits := SavedTagBits;
  DARSTELL.RenderFullMapView;
end;

{ ADDRESS: MAIN 0x000428bf }
procedure THauptschirm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  CloseObjects[0].Free;
  CloseObjects[1].Free;
  CloseObjects[2].Free;
  CloseObjects[3].Free;
  Action := caFree;
end;

{ ADDRESS: MAIN 0x00042909 }
procedure WriteMainWindowState(var Stream: File; var Window: TMainWindowStateView);
begin
  {$I-}
  BlockWrite(Stream, Window.ScrollCoordinateX, 4);
  BlockWrite(Stream, Window.HorizontalThumbGrabOffset, 2);
  BlockWrite(Stream, Window.VerticalThumbGrabOffset, 2);
  BlockWrite(Stream, Window.VerticalMaximum, 2);
  BlockWrite(Stream, Window.VerticalMinimum, 2);
  BlockWrite(Stream, Window.VerticalPosition, 2);
  BlockWrite(Stream, Window.HorizontalMaximum, 2);
  BlockWrite(Stream, Window.HorizontalMinimum, 2);
  BlockWrite(Stream, Window.HorizontalPosition, 2);
  BlockWrite(Stream, Window.PreviousThumbOffset, 4);
  BlockWrite(Stream, Window.HorizontalThumbDragging, 1);
  BlockWrite(Stream, Window.VerticalThumbDragging, 1);
  BlockWrite(Stream, Window.LeftArrowPressed, 1);
  BlockWrite(Stream, Window.RightArrowPressed, 1);
  BlockWrite(Stream, Window.UpArrowPressed, 1);
  BlockWrite(Stream, Window.DownArrowPressed, 1);
  BlockWrite(Stream, Window.MapPanAnchorBits, 4);
  BlockWrite(Stream, Window.AccountingTicks, 2);
  BlockWrite(Stream, Window.CalendarTicks, 2);
  BlockWrite(Stream, Window.TitleDoubleClick, 1);
  BlockWrite(Stream, Window.UnresolvedSavedTailByte, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00042b1d }
procedure ReadMainWindowState(var Stream: File; var Window: TMainWindowStateView);
begin
  {$I-}
  BlockRead(Stream, Window.ScrollCoordinateX, 4);
  BlockRead(Stream, Window.HorizontalThumbGrabOffset, 2);
  BlockRead(Stream, Window.VerticalThumbGrabOffset, 2);
  BlockRead(Stream, Window.VerticalMaximum, 2);
  BlockRead(Stream, Window.VerticalMinimum, 2);
  BlockRead(Stream, Window.VerticalPosition, 2);
  BlockRead(Stream, Window.HorizontalMaximum, 2);
  BlockRead(Stream, Window.HorizontalMinimum, 2);
  BlockRead(Stream, Window.HorizontalPosition, 2);
  BlockRead(Stream, Window.PreviousThumbOffset, 4);
  BlockRead(Stream, Window.HorizontalThumbDragging, 1);
  BlockRead(Stream, Window.VerticalThumbDragging, 1);
  BlockRead(Stream, Window.LeftArrowPressed, 1);
  BlockRead(Stream, Window.RightArrowPressed, 1);
  BlockRead(Stream, Window.UpArrowPressed, 1);
  BlockRead(Stream, Window.DownArrowPressed, 1);
  BlockRead(Stream, Window.MapPanAnchorBits, 4);
  BlockRead(Stream, Window.AccountingTicks, 2);
  BlockRead(Stream, Window.CalendarTicks, 2);
  BlockRead(Stream, Window.TitleDoubleClick, 1);
  BlockRead(Stream, Window.UnresolvedSavedTailByte, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00042e09 }
procedure THauptschirm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TFacingRotationKeys = array[0..3] of Byte;
  PFacingRotationKeys = ^TFacingRotationKeys;
var Reserved: Word;

{$F-}
{ ADDRESS: MAIN 0x00042d31 }
procedure RotateMapAndRefreshCompass(Orientation: Byte);
begin
  DATEN.SetMapOrientation(Byte(Orientation));
  KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00042d4c }
procedure ScrollMapFromKeyboard(DeltaX, DeltaY: Integer);
type
  PWindowState = ^TMainWindowStateView;
begin
  if Self.UnrecoveredState[$24F] = 0 then
  begin
    UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    ScrollMainMapViewport(DeltaX, DeltaY, PWindowState(Self)^);
    UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    TControl(POverviewRefreshTargetView(MAP.OverviewMapFormPtr)^.RefreshControl).Refresh;
    RefreshMainMapScrollbars(PWindowState(Self)^);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00042daa }
procedure ToggleModeButtonFromKeyboard(ModeIndex: Byte);
type
  TBackgroundStartupTimerView = packed record
    SkippedBeforeStartupTimer: array[0..$183] of Byte;
    StartupTimer: Pointer;
  end;
  PBackgroundStartupTimerView = ^TBackgroundStartupTimerView;
  TStartupTimerTagBitsView = packed record
    SkippedBeforeTag: array[0..$B] of Byte;
    TagBits: Pointer;
  end;
  PStartupTimerTagBitsView = ^TStartupTimerTagBitsView;
var SavedTagBits: Pointer;
begin
  MAP.MainMenuItemIndex := Byte(ModeIndex);
  SavedTagBits := PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits;
  PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits := nil;
  Application.ProcessMessages;
  PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits := SavedTagBits;

{$IFDEF ENGLISH}
SESSION.ToggleSelectedModeButton
{$ELSE}
DATEN.ToggleSelectedModeButton
{$ENDIF}
;
end;
{$F+}
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $51: if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
        TForm(MAP.EndFormPtr).Show;
      $31, $44: ToggleModeButtonFromKeyboard(0);
      $32, $13, $50: ToggleModeButtonFromKeyboard(1);
      $33, $4F: ToggleModeButtonFromKeyboard(2);
      $34, $4E: ToggleModeButtonFromKeyboard(3);
      $35, $47: ToggleModeButtonFromKeyboard(4);
      $36, $55, $BA: ToggleModeButtonFromKeyboard(5);
      $37, $48: ToggleModeButtonFromKeyboard(6);
      $38, $53: ToggleModeButtonFromKeyboard(7);
      $39, $41: ToggleModeButtonFromKeyboard(8);
      $30, $59: ToggleModeButtonFromKeyboard(21);
      $DB, $49: ToggleModeButtonFromKeyboard(22);
      $70: ToggleModeButtonFromKeyboard(9);
      $71:
{$IFDEF ENGLISH}
        if DATEN.ScenarioStateFlags[0] <> 10 then
{$ENDIF}
          ToggleModeButtonFromKeyboard(10);
      $72: ToggleModeButtonFromKeyboard(11);
      $73: ToggleModeButtonFromKeyboard(12);
      $74: ToggleModeButtonFromKeyboard(13);
      $75: ToggleModeButtonFromKeyboard(14);
      $76: ToggleModeButtonFromKeyboard(15);
      $77: ToggleModeButtonFromKeyboard(16);
      $78: ToggleModeButtonFromKeyboard(17);
      $79: ToggleModeButtonFromKeyboard(18);
      $7A: ToggleModeButtonFromKeyboard(19);
      $7B: ToggleModeButtonFromKeyboard(20);
      $23, $61: ScrollMapFromKeyboard(-2, 2);
      $28, $62: ScrollMapFromKeyboard(0, 2);
      $22, $63: ScrollMapFromKeyboard(2, 2);
      $25, $64: ScrollMapFromKeyboard(-2, 0);
      $27, $66: ScrollMapFromKeyboard(2, 0);
      $24, $67: ScrollMapFromKeyboard(-2, -2);
      $26, $68: ScrollMapFromKeyboard(0, -2);
      $21, $69: ScrollMapFromKeyboard(2, -2);
      $2D, $60: RotateMapAndRefreshCompass(PFacingRotationKeys(@DATEN.FacingRotationKeyBytes[0])^[DATEN.MapFacing]);
      $2E, $6E: RotateMapAndRefreshCompass(PFacingRotationKeys(@DATEN.FacingRotationKeyBytes[4])^[DATEN.MapFacing]);
    end
  else if Shift = [ssCtrl] then
    case Key of
      $23, $61: ScrollMapFromKeyboard(-6, 6);
      $28, $62: ScrollMapFromKeyboard(0, 6);
      $22, $63: ScrollMapFromKeyboard(6, 6);
      $25, $64: ScrollMapFromKeyboard(-6, 0);
      $27, $66: ScrollMapFromKeyboard(6, 0);
      $24, $67: ScrollMapFromKeyboard(-6, -6);
      $26, $68: ScrollMapFromKeyboard(0, -6);
      $21, $69: ScrollMapFromKeyboard(6, -6);
    end
  else if Shift = [ssAlt] then
  begin
    if Key = $73 then
    begin
      Key := $FF;
      if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
        TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if Shift = [ssShift, ssAlt, ssCtrl] then
    case Key of
      $47: begin
        SEG15.AdjustActorBalance(1000000000, 1);
        DATEN.ScenarioStateFlags[1] := 1;
      end;
{$IFNDEF ENGLISH}
      $4E: AnimationsTimer.Interval := Word(GFX.MaxInt32(10, LongInt(Word(AnimationsTimer.Interval - 10))));
      $4D: AnimationsTimer.Interval := Word(GFX.MinInt32(200, LongInt(Word(AnimationsTimer.Interval + 10))));
{$ENDIF}
    end;
end;

{ ADDRESS: MAIN 0x00043214 }
procedure THauptschirm.eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PWindowState = ^TMainWindowStateView;
begin
  if ToggleSelectionAtPoint(X, Y, PWindowState(Self)^.CompassButtonImage, PWindowState(Self)^.CompassToggleStorage) <> 0 then
    TControl(PWindowState(Self)^.CompassButtonImage).Refresh;
end;

{ ADDRESS: MAIN 0x0004324c }
procedure THauptschirm.CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PMainCloseControlView(Self)^.CloseButton.HandleMouseDown(X, Y, PMainCloseControlView(Self)^.CloseImage) then
    TControl(PMainCloseControlView(Self)^.CloseImage).Refresh;
end;

{ ADDRESS: MAIN 0x00043286 }
procedure THauptschirm.CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PMainCloseControlView(Self)^.CloseButton.HandleMouseUp(X, Y, PMainCloseControlView(Self)^.CloseImage) then
    TControl(PMainCloseControlView(Self)^.CloseImage).Refresh;
end;

{ ADDRESS: MAIN 0x000432c0 }
procedure THauptschirm.KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PMainMinimizeControlView(Self)^.MinimizeButton.HandleMouseDown(X, Y, PMainMinimizeControlView(Self)^.MinimizeImage) then
    TControl(PMainMinimizeControlView(Self)^.MinimizeImage).Refresh;
end;

{ ADDRESS: MAIN 0x000432fa }
procedure THauptschirm.KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PMainMinimizeControlView(Self)^.MinimizeButton.HandleMouseUp(X, Y, PMainMinimizeControlView(Self)^.MinimizeImage) then
    TControl(PMainMinimizeControlView(Self)^.MinimizeImage).Refresh;
end;
end.
