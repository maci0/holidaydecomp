unit Schirm;
{ Pascal reconstruction of German code segment 4 (16212 bytes).
  Role: form THauptschirm (component count 11).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses {$IFDEF HD}{$IFDEF HD_WIN32}Messages, {$ENDIF}{$ENDIF}ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE;

type
  TMainCompassToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TMainCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMainMinimizeButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  { The background form's startup timer Tag is cleared across Application.ProcessMessages, then restored. }
  TBackgroundStartupTimerView = packed record
    SkippedBeforeStartupTimer: array[0..387] of Byte;
    StartupTimer: Pointer;
  end;
  PBackgroundStartupTimerView = ^TBackgroundStartupTimerView;
  TStartupTimerTagView = packed record
    SkippedBeforeTag: array[0..11] of Byte;
    Tag: Pointer;
  end;
  PStartupTimerTagView = ^TStartupTimerTagView;
  { What MAP.EndFormPtr points at: ENDE.TEndeform, whose private QuitInProgress (+0x180, after EndeImage) is not
    visible here. FormKeyDown, TMainCloseButton.Activate and CloseButtonDblClick read it; nothing here is allocated. }
  TEndMenuQuitStateView = packed record
{$IFDEF HD_WIN32}
    FormAndEndeImageFields: array[1..VclFormBytes + 4] of Byte;
{$ELSE}
    FormAndEndeImageFields: array[0..383] of Byte; { 0x000 .. 0x17f }
{$ENDIF}
    QuitInProgress: Byte;       { 0x180 }
  end;
  PEndMenuQuitStateView = ^TEndMenuQuitStateView;
  TMapPanAnchor = packed record
    case Byte of
      0: (Bits: LongInt);
      1: (X, Y: Integer);
  end;
  { THauptschirm's fields from 0x1b8, for routines that take the form as a record;
    WriteMainWindowState and ReadMainWindowState stream twenty-two of them, ScrollCoordinateX and Y as one 4-byte block.
    Each pad lands on the offset the call site adds to the record base. }
  TMainWindowStateView = packed record
{$IFDEF HD_WIN32}
    SkippedBeforeScrollState: array[1..VclFormBytes + 60] of Byte;
{$ELSE}
    SkippedBeforeScrollState: array[0..439] of Byte;                                           { 0x000 .. 0x1b7 }
{$ENDIF}
    HorizontalThumbGrabOffset: SmallInt;                                                        { 0x1b8 .. 0x1b9 }
    VerticalThumbGrabOffset: SmallInt;                                                          { 0x1ba .. 0x1bb }
    VerticalMaximum, VerticalMinimum, VerticalPosition: SmallInt;                               { 0x1bc .. 0x1c1 }
    HorizontalMaximum, HorizontalMinimum, HorizontalPosition: SmallInt;                         { 0x1c2 .. 0x1c7 }
    PreviousThumbOffset: LongInt;                                                              { 0x1c8 .. 0x1cb }
    HorizontalThumbDragging, VerticalThumbDragging, LeftArrowPressed, RightArrowPressed: Byte; { 0x1cc .. 0x1cf }
    UpArrowPressed, DownArrowPressed: Byte;                                                    { 0x1d0 .. 0x1d1 }
    MapPanAnchor: TMapPanAnchor;                                                               { 0x1d2 .. 0x1d5 }
    AccountingTicks, CalendarTicks: Word;                                                      { 0x1d6 .. 0x1d9 }
    TitleDoubleClick: Byte;                                                                    { 0x1da }
{$IFDEF HD_WIN32}
    MinimizeButtonStorage: array[1..SizeOf(TMainMinimizeButton)] of Byte;
{$ELSE}
    MinimizeButtonStorage: array[0..277] of Byte;                                              { 0x1db .. 0x2f0 }
{$ENDIF}
{$IFDEF HD_WIN32}
    CloseButtonStorage: array[1..SizeOf(TMainCloseButton)] of Byte;
{$ELSE}
    CloseButtonStorage: array[0..277] of Byte;                                                 { 0x2f1 .. 0x406 }
{$ENDIF}
    HasPointerShiftState: Byte;                                                                { 0x407 }
    ScrollCoordinateX: SmallInt;                                                                { 0x408 .. 0x409 }
    ScrollCoordinateY: SmallInt;                                                                { 0x40a .. 0x40b }
{$IFDEF HD_WIN32}
    SkippedCompassTogglePrefix: array[1..SizeOf(UIBASE.TTextLabel)] of Byte;
{$ELSE}
    SkippedCompassTogglePrefix: array[0..270] of Byte;                                         { 0x40c .. 0x51a }
{$ENDIF}
    CompassToggleSelected: Byte;                                                               { 0x51b }
  end;
  PMainWindowStateView = ^TMainWindowStateView;

procedure RedrawMainMap(UnusedWindow: Pointer);
procedure ShowInfoBoxAtCursor(UnusedWindow: Pointer);
procedure HideMainInfoBox(var UnusedWindow);
procedure IslandInfoButtonHook(var UnusedWindow);
procedure GlobalInfoButtonHook(var UnusedWindow);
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
procedure DrawMainWindowHeading(UnusedWindow: Pointer);
procedure PauseMainAnimationTimer;
procedure ResumeMainAnimationTimer;
procedure InitializeMainWindowControls(var Window: TMainWindowStateView);
procedure ActivateMainWindowAfterStartup(Window: Pointer);
procedure WriteMainWindowState(var Stream: file; var Window: TMainWindowStateView);
procedure ReadMainWindowState(var Stream: file; var Window: TMainWindowStateView);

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
    CompassBitmap, PressedCompassBitmap, MinimizeBitmap, PressedMinimizeBitmap: TObject;
    HorizontalThumbGrabOffset, VerticalThumbGrabOffset: SmallInt;
    VerticalMaximum, VerticalMinimum, VerticalPosition: SmallInt;
    HorizontalMaximum, HorizontalMinimum, HorizontalPosition: SmallInt;
    PreviousThumbOffset: LongInt;
    HorizontalThumbDragging, VerticalThumbDragging, LeftArrowPressed, RightArrowPressed: Byte;
    UpArrowPressed, DownArrowPressed: Byte;
    MapPanAnchor: TMapPanAnchor;
    AccountingTicks, CalendarTicks: Word;
    TitleDoubleClick: Byte;
    MainMinimizeButton: TMainMinimizeButton;
    MainCloseButton: TMainCloseButton;
    HasPointerShiftState: Byte;
    ScrollCoordinateX, ScrollCoordinateY: SmallInt;
    MainCompassToggle: TMainCompassToggle;
{$IFDEF HD_WIN32}
  public
    procedure ClearCompassSelection;
    procedure DrawCompassSelection;
{$IFDEF HD}
    procedure WndProc(var Message: TMessage); override;
    procedure ScrollByWheel(Up, Sideways: Boolean);
    procedure ScrollMap(DeltaX, DeltaY: Integer);
    { True if it is a key that the HD game adds. The panels ask first, but keep Enter, which closes them. }
    function HandleAddedKey(Key: Word; Shift: TShiftState): Boolean;
{$ENDIF}
{$ENDIF}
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
uses {$IFDEF MULTIPLAYER}LANGAME, LANCMD, LANCURS, LANPLAY, LANSOUND, LANWORLD, {$ENDIF}{$IFDEF HD}HDVIEW, {$ENDIF}
  {$IFDEF HD}{$IFDEF HD_WIN32}FRAMES, HDKEYS, LANCHAT, {$ENDIF}PERFVIEW, {$ENDIF}
  WINPROCS, {$IFDEF HD_WIN32}BACKGROU, {$ELSE}WINTYPES, {$ENDIF}
  SESSION, HELP, ABRECHNE, MIDIPLAY, BAUMENU, MAPTOOLS, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN,
  HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses {$IFDEF MULTIPLAYER}LANCMD, LANPLAY, {$ENDIF}
  WinProcs, {$IFDEF HD_WIN32}BACKGROU, {$ELSE}WinTypes, {$ENDIF}
  ABRECHNE, BAUMENU, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN,
  PAUSE, HELP, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

{$IFDEF HD_WIN32}
procedure THauptschirm.ClearCompassSelection;
begin
  MainCompassToggle.ClearSelection(eckimage);
  eckimage.Refresh;
end;

procedure THauptschirm.DrawCompassSelection;
begin
  MainCompassToggle.Draw(eckimage);
end;
{$ENDIF}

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
procedure RedrawMainMap(UnusedWindow: Pointer);
begin
  RenderFullMapView;
end;

{ ADDRESS: MAIN 0x000404bc }
procedure ShowInfoBoxAtCursor(UnusedWindow: Pointer);
var
  CursorPos: TPoint;
  CellAndAnchor: array[0..3] of SmallInt;
  { The native call pushes CellAndAnchor[1]:CellAndAnchor[0] as one LongInt. }
  PackedTile: LongInt absolute CellAndAnchor;
begin
  WinProcs.GetCursorPos(CursorPos);
  BAUMENU.ReadCursorMapCell(CellAndAnchor);
  CellAndAnchor[3] := CursorPos.X - TControl(MAP.MainScreenFormPtr).Left;
  CellAndAnchor[2] := CursorPos.Y - TControl(MAP.MainScreenFormPtr).Top;
  INFOBOXU.ShowInfoBoxByCursor(CellAndAnchor[3], CellAndAnchor[2], PackedTile, INFOBOXU.TInfoBoxState(MAP.InfoBoxFormPtr^));
end;

{ ADDRESS: MAIN 0x0004050b }
procedure HideMainInfoBox(var UnusedWindow);
begin
  INFOBOXU.HideInfoBox(@GFX.PByteValue(MAP.InfoBoxFormPtr)^);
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
procedure IslandInfoButtonHook(var UnusedWindow);
var
  UnusedFrameLong: LongInt;
begin
end;

{ ADDRESS: MAIN 0x00040558 }
procedure THauptschirm.GlobalboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x0004055f }
procedure GlobalInfoButtonHook(var UnusedWindow);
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
  if DATEN.MapOrientationSetFlag <> 0 then
    SetRoundedViewportOriginFromScrollCoordinates(Window)
  else
    SetViewportOriginFromScrollCoordinates(Window);
  RestoreVerticalMapScrollbarBackground(@Window);
  RestoreHorizontalMapScrollbarBackground(@Window);
  case DATEN.MapFacing of
    0:
      begin
        Window.VerticalPosition := Window.ScrollCoordinateY;
        Window.HorizontalPosition := Window.ScrollCoordinateX;
      end;
    1:
      begin
        Window.VerticalPosition := Window.VerticalMaximum - Window.ScrollCoordinateX;
        Window.HorizontalPosition := Window.ScrollCoordinateY;
      end;
    2:
      begin
        Window.VerticalPosition := Window.VerticalMaximum - Window.ScrollCoordinateY;
        Window.HorizontalPosition := Window.HorizontalMaximum - Window.ScrollCoordinateX;
      end;
    3:
      begin
        Window.VerticalPosition := Window.ScrollCoordinateX;
        Window.HorizontalPosition := Window.HorizontalMaximum - Window.ScrollCoordinateY;
      end;
  end;
  DrawVerticalMapScrollbarThumb(Window);
  DrawHorizontalMapScrollbarThumb(Window);
end;

{ ADDRESS: MAIN 0x0004067c }
procedure RestoreMapScrollbarBackgrounds(Window: Pointer);
begin
  RestoreVerticalMapScrollbarBackground(@GFX.PByteValue(Window)^);
  RestoreHorizontalMapScrollbarBackground(@GFX.PByteValue(Window)^);
end;

{ ADDRESS: MAIN 0x00040697 }
procedure SetViewportOriginFromScrollCoordinates(var Window: TMainWindowStateView);
begin
  MAP.ViewportOriginY := ((Window.ScrollCoordinateY + 1000 - Window.ScrollCoordinateX) div 2) + 125 - 500;
  MAP.ViewportOriginX := ((Window.ScrollCoordinateX + 1000 + Window.ScrollCoordinateY + 1) div 2) + (-126) - 500;
  MAP.ViewportParityBias := (Window.ScrollCoordinateX + MAP.LastMapTileIndex + Window.ScrollCoordinateY) mod 2;
end;

{ ADDRESS: MAIN 0x000406f1 }
procedure SetRoundedViewportOriginFromScrollCoordinates(var Window: TMainWindowStateView);
begin
  MAP.ViewportOriginY := ((Window.ScrollCoordinateY + 1000 - Window.ScrollCoordinateX + 1) div 2) + 125 - 500;
  MAP.ViewportOriginX := ((Window.ScrollCoordinateX + 1000 + Window.ScrollCoordinateY + 2) div 2) + (-126) - 500;
  MAP.ViewportParityBias := (Window.ScrollCoordinateX + MAP.LastMapTileIndex + Window.ScrollCoordinateY) mod 2;
end;

{ ADDRESS: MAIN 0x0004074d }
procedure SetScrollCoordinatesFromViewportOrigin(var Window: TMainWindowStateView);
begin
  Window.ScrollCoordinateX := LongInt(MAP.ViewportOriginXSigned) + MAP.LastMapTileIndex -
    LongInt(MAP.ViewportOriginYSigned);
  Window.ScrollCoordinateY := LongInt(MAP.ViewportOriginXSigned) + LongInt(MAP.ViewportOriginYSigned);
end;

{ ADDRESS: MAIN 0x00040787 }
procedure RecenterMainMapViewport(MapX, MapY: Integer; Window: Pointer);
begin
  UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  MAP.ViewportOriginXSigned := MapX - 10;
  MAP.ViewportOriginYSigned := MapY;
  SetScrollCoordinatesFromViewportOrigin(PMainWindowStateView(Window)^);
  RefreshMainMapScrollbars(PMainWindowStateView(Window)^);
  DARSTELL.RenderFullMapView;
  UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild.Refresh;
end;

{ ADDRESS: MAIN 0x000407dc }
procedure ScrollMainMapViewport(DeltaX, DeltaY: Integer; var Window: TMainWindowStateView);
{$IFDEF HD}
var
  OldX, OldY: Integer;
{$ENDIF}
begin
{$IFDEF HD}
  OldX := Window.ScrollCoordinateX;
  OldY := Window.ScrollCoordinateY;
{$ENDIF}
  ANIM.ClearToolPreviewActors;
  case DATEN.MapFacing of
    0:
      begin
        Window.ScrollCoordinateX := Window.ScrollCoordinateX + DeltaX;
        Window.ScrollCoordinateY := Window.ScrollCoordinateY + DeltaY;
        Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.HorizontalMinimum),
          Window.HorizontalMaximum));
        Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.VerticalMinimum),
          Window.VerticalMaximum));
        SetViewportOriginFromScrollCoordinates(Window);
{$IFNDEF HD}
        DARSTELL.ScrollMapView(DeltaX, DeltaY);
{$ENDIF}
      end;
    1:
      begin
        Window.ScrollCoordinateX := Window.ScrollCoordinateX - DeltaY;
        Window.ScrollCoordinateY := Window.ScrollCoordinateY + DeltaX;
        Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.VerticalMinimum),
          Window.VerticalMaximum));
        Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.HorizontalMinimum),
          Window.HorizontalMaximum));
        SetViewportOriginFromScrollCoordinates(Window);
{$IFNDEF HD}
        DARSTELL.ScrollMapView(-DeltaY, DeltaX);
{$ENDIF}
      end;
    2:
      begin
        Window.ScrollCoordinateX := Window.ScrollCoordinateX - DeltaX;
        Window.ScrollCoordinateY := Window.ScrollCoordinateY - DeltaY;
        Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.HorizontalMinimum),
          Window.HorizontalMaximum));
        Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.VerticalMinimum),
          Window.VerticalMaximum));
        SetViewportOriginFromScrollCoordinates(Window);
{$IFNDEF HD}
        DARSTELL.ScrollMapView(-DeltaX, -DeltaY);
{$ENDIF}
      end;
    3:
      begin
        Window.ScrollCoordinateX := Window.ScrollCoordinateX + DeltaY;
        Window.ScrollCoordinateY := Window.ScrollCoordinateY - DeltaX;
        Window.ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateX, Window.VerticalMinimum),
          Window.VerticalMaximum));
        Window.ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(Window.ScrollCoordinateY, Window.HorizontalMinimum),
          Window.HorizontalMaximum));
        SetViewportOriginFromScrollCoordinates(Window);
{$IFNDEF HD}
        DARSTELL.ScrollMapView(DeltaY, -DeltaX);
{$ENDIF}
      end;
  end;
{$IFDEF HD}
  DARSTELL.ScrollMapView(Window.ScrollCoordinateX - OldX, Window.ScrollCoordinateY - OldY);
{$ENDIF}
  ANIM.RenderAnimationFrame;
end;

{$IFDEF HD}
const
  HDArrow = 16;
  HDThumb = 20;
  HDInset = 2 * HDArrow + HDThumb;

function HDDragDelta(Offset, TrackLength, Minimum, Maximum, Position: Integer): Integer;
var
  Travel, Pixel: LongInt;
begin
  Travel := TrackLength - HDInset;
  Pixel := GFX.MaxInt32(0, GFX.MinInt32(Travel, Offset - HDArrow));
  HDDragDelta := Minimum + (Pixel * (Maximum - Minimum) + Travel div 2) div Travel - Position;
end;

procedure FitVerticalTrack(Track: Graphics.TBitmap; Width, Height: Integer);
var
  SizedTrack: Graphics.TBitmap;
  SourceDC, DestinationDC: HDC;
begin
  if (Track.Height = Height) and (Track.Width = Width) then Exit;
  SizedTrack := Graphics.TBitmap.Create;
  try
{$IFDEF HD_WIN32}
    if Track.PixelFormat = pf24bit then SizedTrack.PixelFormat := pf24bit;
{$ENDIF}
    SizedTrack.Width := Width;
    SizedTrack.Height := Height;
    SourceDC := Track.Canvas.Handle;
    DestinationDC := SizedTrack.Canvas.Handle;
{$IFDEF HD_WIN32}
    SetStretchBltMode(DestinationDC, HALFTONE);
    SetBrushOrgEx(DestinationDC, 0, 0, nil);
{$ENDIF}
    BitBlt(DestinationDC, 0, 0, Width, HDArrow, SourceDC, 0, 0, SRCCOPY);
    StretchBlt(DestinationDC, 0, HDArrow, Width, Height - 2 * HDArrow,
      SourceDC, 0, HDArrow, Track.Width, Track.Height - 2 * HDArrow, SRCCOPY);
    BitBlt(DestinationDC, 0, Height - HDArrow, Width, HDArrow, SourceDC, 0, Track.Height - HDArrow, SRCCOPY);
{$IFDEF HD_WIN32}
    Track.Handle := SizedTrack.ReleaseHandle;
{$ELSE}
    Track.Assign(SizedTrack);
{$ENDIF}
  finally
    SizedTrack.Free;
  end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00040a55 }
procedure InitializeVerticalMapScrollbar(Left, Top, Width, Height: Integer; Window: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
  THauptschirm(MAP.MainScreenFormPtr).NSScrollbild.Left := Left;
  THauptschirm(MAP.MainScreenFormPtr).NSScrollbild.Top := Top;
  THauptschirm(MAP.MainScreenFormPtr).NSScrollbild.Width := Width;
  THauptschirm(MAP.MainScreenFormPtr).NSScrollbild.Height := Height;
{$IFDEF HD}
  FitVerticalTrack(Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap), Width, Height);
{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
  DestinationDC := THauptschirm(Window).NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0, THauptschirm(Window).NSScrollbild.Width,
    THauptschirm(Window).NSScrollbild.Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00040b0f }
procedure SetVerticalMapScrollbarRange(Minimum, Maximum, Position: Word; var Window: TMainWindowStateView);
begin
  Window.VerticalMinimum := Minimum;
  Window.VerticalMaximum := Maximum;
  Window.VerticalPosition := Position;
  DrawVerticalMapScrollbarThumb(Window);
end;

{ ADDRESS: MAIN 0x00040b38 }
function VerticalMapScrollbarThumbY(var Window: TMainWindowStateView): LongInt;
const
  ScrollArrowPixels = 16;
  ThumbTravelInset = 19;
var
  Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition: LongInt;
begin
  Minimum := Window.VerticalMinimum;
  Maximum := Window.VerticalMaximum;
  Position := Window.VerticalPosition;
  ArrowSize := ScrollArrowPixels;
{$IFDEF HD}
  TravelExtent := THauptschirm(@Window).NSScrollbild.Picture.Height - HDInset + ArrowSize;
{$ELSE}
  TravelExtent := THauptschirm(@Window).NSScrollbild.Height - ScrollArrowPixels - ThumbTravelInset;
{$ENDIF}
  ThumbPosition := ((Position - Minimum) * (TravelExtent - ArrowSize) +
      (Maximum - Minimum) * ArrowSize) div (Maximum - Minimum);
  VerticalMapScrollbarThumbY := ThumbPosition;
end;

{ ADDRESS: MAIN 0x00040bf4 }
procedure DrawVerticalMapScrollbarThumb(var Window: TMainWindowStateView);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
  DestinationDC := THauptschirm(@Window).NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, Integer(VerticalMapScrollbarThumbY(Window)), 16, 20, SourceDC, 0, 16, SRCAND);
  WinProcs.BitBlt(DestinationDC, 0, Integer(VerticalMapScrollbarThumbY(Window)), 16, 20, SourceDC, 16, 16, SRCINVERT);
  THauptschirm(@Window).NSScrollbild.Refresh;
end;

{ ADDRESS: MAIN 0x00040c8b }
procedure RestoreVerticalMapScrollbarBackground(Window: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
  DestinationDC := THauptschirm(Window).NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, Integer(VerticalMapScrollbarThumbY(PMainWindowStateView(Window)^)), 16, 20,
    SourceDC, 0, Integer(VerticalMapScrollbarThumbY(PMainWindowStateView(Window)^)), SRCCOPY);
end;

{ ADDRESS: MAIN 0x00040cf7 }
procedure StepVerticalMapScrollbar(Delta: Integer; var Window: TMainWindowStateView);
var
  NewPosition, ScrollDelta: Integer;
begin
  NewPosition := Window.VerticalPosition + Delta;
  if NewPosition < Window.VerticalMinimum then
    NewPosition := Window.VerticalMinimum
  else if NewPosition > Window.VerticalMaximum then
    NewPosition := Window.VerticalMaximum;
  ScrollDelta := NewPosition - Window.VerticalPosition;
{$IFDEF HD}
  if ScrollDelta = 0 then Exit;
{$ENDIF}
  RestoreVerticalMapScrollbarBackground(@Window);
  Window.VerticalPosition := NewPosition;
  DrawVerticalMapScrollbarThumb(Window);
  EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(0, ScrollDelta, Window);
  DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild.Refresh;
end;

{ ADDRESS: MAIN 0x00040d92 }
procedure THauptschirm.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Shift = [ssLeft] then
    if Y {$IFDEF HD}<{$ELSE}<={$ENDIF} 16 then
    begin
      SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).Canvas.Handle;
      DestinationDC := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      UpArrowPressed := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(-1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 1;
    end
    else if NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 16 <= Y then
    begin
      SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).Canvas.Handle;
      DestinationDC := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, 0, NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 16, 16, 16, SourceDC, 0, 0, SRCCOPY);
      DownArrowPressed := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 4;
    end
    else if LongInt(Y) < VerticalMapScrollbarThumbY(PMainWindowStateView(Self)^) then
    begin
      StepVerticalMapScrollbar(-16, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 2;
    end
    else if LongInt(Y) > VerticalMapScrollbarThumbY(PMainWindowStateView(Self)^) +
      {$IFDEF HD}HDThumb - 1{$ELSE}15{$ENDIF} then
    begin
      StepVerticalMapScrollbar(16, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 3;
    end
    else
    begin
      VerticalThumbGrabOffset := LongInt(Y) - VerticalMapScrollbarThumbY(PMainWindowStateView(Self)^);
      VerticalThumbDragging := 1;
      PreviousThumbOffset := Y - VerticalThumbGrabOffset;
    end;
end;

{ ADDRESS: MAIN 0x00040fa2 }
procedure THauptschirm.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbOffset: LongInt;
begin
{$IFDEF HD}
  if (ssLeft in Shift) and (VerticalThumbDragging <> 0) then
    StepVerticalMapScrollbar(HDDragDelta(Y - VerticalThumbGrabOffset, NSScrollbild.Picture.Height,
      VerticalMinimum, VerticalMaximum, VerticalPosition), PMainWindowStateView(Self)^);
{$ELSE}
  if (ssLeft in Shift) and (VerticalThumbDragging <> 0) and (Y > 16) and (NSScrollbild.Height - 16 > Y) then
  begin
    ThumbOffset := Y - VerticalThumbGrabOffset;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > NSScrollbild.Height - 14 then
      ThumbOffset := NSScrollbild.Height - 14;
    StepVerticalMapScrollbar(Integer(((ThumbOffset - PreviousThumbOffset) * LongInt(VerticalMaximum - VerticalMinimum) +
        LongInt((NSScrollbild.Height - 47) div 2)) div LongInt(NSScrollbild.Height - 48)), PMainWindowStateView(Self)^);
    PreviousThumbOffset := ThumbOffset;
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000410b6 }
procedure THauptschirm.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if DownArrowPressed <> 0 then
  begin
    SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
    DestinationDC := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 16, 16, 16,
      SourceDC, 0, NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 16, SRCCOPY);
    DownArrowPressed := 0;
    NSScrollbild.Refresh;
  end;
  if UpArrowPressed <> 0 then
  begin
    SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
    DestinationDC := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    UpArrowPressed := 0;
    NSScrollbild.Refresh;
  end;
  VerticalThumbDragging := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;
end;

{ ADDRESS: MAIN 0x000411dd }
procedure InitializeHorizontalMapScrollbar(Left, Top, Width, Height: Integer; Window: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
  THauptschirm(MAP.MainScreenFormPtr).WOScrollbild.Left := Left;
  THauptschirm(MAP.MainScreenFormPtr).WOScrollbild.Top := Top;
  THauptschirm(MAP.MainScreenFormPtr).WOScrollbild.Width := Width;
  THauptschirm(MAP.MainScreenFormPtr).WOScrollbild.Height := Height;
{$IFDEF HD}
  FitStrip(Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap), Width, HDArrow, HDArrow);
{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
  DestinationDC := THauptschirm(Window).WOScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0, THauptschirm(Window).WOScrollbild.Width,
    THauptschirm(Window).WOScrollbild.Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00041297 }
procedure SetHorizontalMapScrollbarRange(Minimum, Maximum, Position: Word; var Window: TMainWindowStateView);
begin
  Window.HorizontalMinimum := Minimum;
  Window.HorizontalMaximum := Maximum;
  Window.HorizontalPosition := Position;
  DrawHorizontalMapScrollbarThumb(Window);
end;

{ ADDRESS: MAIN 0x000412c0 }
function HorizontalMapScrollbarThumbX(var Window: TMainWindowStateView): LongInt;
const
  ScrollArrowPixels = 16;
  ThumbTravelInset = 19;
var
  Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition: LongInt;
begin
  Minimum := Window.HorizontalMinimum;
  Maximum := Window.HorizontalMaximum;
  Position := Window.HorizontalPosition;
  ArrowSize := ScrollArrowPixels;
{$IFDEF HD}
  TravelExtent := THauptschirm(@Window).WOScrollbild.Picture.Width - HDInset + ArrowSize;
{$ELSE}
  TravelExtent := THauptschirm(@Window).WOScrollbild.Width - ScrollArrowPixels - ThumbTravelInset;
{$ENDIF}
  ThumbPosition := ((Position - Minimum) * (TravelExtent - ArrowSize) +
      (Maximum - Minimum) * ArrowSize) div (Maximum - Minimum);
  HorizontalMapScrollbarThumbX := ThumbPosition;
end;

{ ADDRESS: MAIN 0x0004137c }
procedure DrawHorizontalMapScrollbarThumb(var Window: TMainWindowStateView);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
  DestinationDC := THauptschirm(@Window).WOScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Integer(HorizontalMapScrollbarThumbX(Window)), 0, 20, 16, SourceDC, 0, 0, SRCAND);
  WinProcs.BitBlt(DestinationDC, Integer(HorizontalMapScrollbarThumbX(Window)), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
  THauptschirm(@Window).WOScrollbild.Refresh;
end;

{ ADDRESS: MAIN 0x00041413 }
procedure RestoreHorizontalMapScrollbarBackground(Window: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
  DestinationDC := THauptschirm(Window).WOScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Integer(HorizontalMapScrollbarThumbX(PMainWindowStateView(Window)^)), 0, 20, 16,
    SourceDC, Integer(HorizontalMapScrollbarThumbX(PMainWindowStateView(Window)^)), 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x0004147f }
procedure StepHorizontalMapScrollbar(Delta: Integer; var Window: TMainWindowStateView);
var
  NewPosition, ScrollDelta: Integer;
begin
  NewPosition := Window.HorizontalPosition + Delta;
  if NewPosition < Window.HorizontalMinimum then
    NewPosition := Window.HorizontalMinimum
  else if NewPosition > Window.HorizontalMaximum then
    NewPosition := Window.HorizontalMaximum;
  ScrollDelta := NewPosition - Window.HorizontalPosition;
{$IFDEF HD}
  if ScrollDelta = 0 then Exit;
{$ENDIF}
  RestoreHorizontalMapScrollbarBackground(@Window);
  Window.HorizontalPosition := NewPosition;
  DrawHorizontalMapScrollbarThumb(Window);
  EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(ScrollDelta, 0, Window);
  DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild.Refresh;
end;

{ ADDRESS: MAIN 0x0004151a }
procedure THauptschirm.WOScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Shift = [ssLeft] then
    if X {$IFDEF HD}<{$ELSE}<={$ENDIF} 16 then
    begin
      SourceDC := Graphics.TBitmap(MAP.LeftScrollPressedBitmap).Canvas.Handle;
      DestinationDC := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      LeftArrowPressed := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(-1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 5;
    end
    else if WOScrollbild.{$IFDEF HD}Picture.{$ENDIF}Width - 16 <= X then
    begin
      SourceDC := Graphics.TBitmap(MAP.RightScrollPressedBitmap).Canvas.Handle;
      DestinationDC := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, WOScrollbild.{$IFDEF HD}Picture.{$ENDIF}Width - 16, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      RightArrowPressed := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 8;
    end
    else if LongInt(X) < HorizontalMapScrollbarThumbX(PMainWindowStateView(Self)^) then
    begin
      StepHorizontalMapScrollbar(-18, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 6;
    end
    else if LongInt(X) > HorizontalMapScrollbarThumbX(PMainWindowStateView(Self)^) +
      {$IFDEF HD}HDThumb - 1{$ELSE}15{$ENDIF} then
    begin
      StepHorizontalMapScrollbar(18, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 7;
    end
    else
    begin
      HorizontalThumbGrabOffset := LongInt(X) - HorizontalMapScrollbarThumbX(PMainWindowStateView(Self)^);
      HorizontalThumbDragging := 1;
      PreviousThumbOffset := X - HorizontalThumbGrabOffset;
    end;
end;

{ ADDRESS: MAIN 0x0004172a }
procedure THauptschirm.WOScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbOffset: Integer;
  UnusedFrameWord: Word;
begin
{$IFDEF HD}
  if (ssLeft in Shift) and (HorizontalThumbDragging <> 0) then
    StepHorizontalMapScrollbar(HDDragDelta(X - HorizontalThumbGrabOffset, WOScrollbild.Picture.Width,
      HorizontalMinimum, HorizontalMaximum, HorizontalPosition), PMainWindowStateView(Self)^);
{$ELSE}
  if (ssLeft in Shift) and (HorizontalThumbDragging <> 0) and (X > 16) and (WOScrollbild.Width - 16 > X) then
  begin
    ThumbOffset := X - HorizontalThumbGrabOffset;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > WOScrollbild.Width - 14 then
      ThumbOffset := WOScrollbild.Width - 14;
    StepHorizontalMapScrollbar(Integer(((LongInt(ThumbOffset) - PreviousThumbOffset) *
        LongInt(HorizontalMaximum - HorizontalMinimum) +
        LongInt((WOScrollbild.Width - 47) div 2)) div LongInt(WOScrollbild.Width - 48)), PMainWindowStateView(Self)^);
    PreviousThumbOffset := ThumbOffset;
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0004181f }
procedure THauptschirm.WOScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if RightArrowPressed <> 0 then
  begin
    SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
    DestinationDC := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, WOScrollbild.{$IFDEF HD}Picture.{$ENDIF}Width - 16, 0, 16, 16,
      SourceDC, WOScrollbild.{$IFDEF HD}Picture.{$ENDIF}Width - 16, 0, SRCCOPY);
    RightArrowPressed := 0;
    WOScrollbild.Refresh;
  end;
  if LeftArrowPressed <> 0 then
  begin
    SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
    DestinationDC := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    LeftArrowPressed := 0;
    WOScrollbild.Refresh;
  end;
  HorizontalThumbDragging := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;
end;

{ ADDRESS: MAIN 0x00041946 }
procedure THauptschirm.ButtonImageClick(Sender: TObject);
begin
  HandleModeButtonClick;
end;

{ ADDRESS: MAIN 0x00041952 }
procedure THauptschirm.ButtonImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameWord: Word;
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
var
  CursorPos: TPoint;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  LANCHAT.CloseChat;
{$ENDIF}{$ENDIF}
  if Shift = [] then
    HasPointerShiftState := 0
  else
    HasPointerShiftState := 1;
  MAP.PointerInput.MouseX := X{$IFDEF HD} div MapScale{$ENDIF};
  MAP.PointerInput.MouseY := Y{$IFDEF HD} div MapScale{$ENDIF};
  if Shift = [ssLeft] then
  begin
{$IFDEF MULTIPLAYER}
    if LANPLAY.IsGuest then LANCMD.QueueMapTool
    else if LanMatch then LANGAME.ShareAction(MAPTOOLS.ApplySelectedMapTool)
    else
{$ENDIF}
    {$IFDEF ENGLISH}MAPTOOLS{$ELSE}SABOTAGE{$ENDIF}.ApplySelectedMapTool;
    case MAP.ActiveMapToolMode of
      MapToolConstructionLine: BeginConstructionLineDrag;
      MapToolPointer:
        begin
          MAP.WindowUiState.InfoBoxLatched := 0;
          ShowInfoBoxAtCursor(@PMainWindowStateView(Self)^);
        end;
    end;
  end
  else if Shift = [ssLeft, ssDouble] then
    { kept: a one-label case; an if test changes the generated code. }
    case MAP.ActiveMapToolMode of
      MapToolPointer:
        begin
          MAP.WindowUiState.InfoBoxLatched := 1;
          ShowInfoBoxAtCursor(@PMainWindowStateView(Self)^);
        end;
    end
  else if Shift = [ssRight] then
  begin
    MapPanAnchor.X := TControl(MAP.MainScreenFormPtr).Left + Hauptbild.Left + Hauptbild.Width div 2;
    MapPanAnchor.Y := TControl(MAP.MainScreenFormPtr).Top + Hauptbild.Top + Hauptbild.Height div 2;
    WinProcs.GetCursorPos(CursorPos);
    UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
{$IFDEF HD}
    ScrollMainMapViewport(Round((CursorPos.X - MapPanAnchor.X) / (32 * MapScale)),
      Round((CursorPos.Y - MapPanAnchor.Y) / (16 * MapScale)), PMainWindowStateView(Self)^);
{$ELSE}
    ScrollMainMapViewport((-MapPanAnchor.X + CursorPos.X) div 32,
      (-MapPanAnchor.Y + CursorPos.Y) div 18, PMainWindowStateView(Self)^);
{$ENDIF}
    UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild.Refresh;
    RefreshMainMapScrollbars(PMainWindowStateView(Self)^);
  end
  else
    Hauptbild.Cursor := crDefault;
end;

{ ADDRESS: MAIN 0x00041ae6 }
procedure THauptschirm.HauptbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [] then
    HasPointerShiftState := 0
  else
    HasPointerShiftState := 1;
  MAP.PointerInput.ShiftBits := Byte(Shift);
  if MAP.HoldMouseHistory = 0 then
  begin
    MAP.PointerInput.PreviousMouseX := MAP.PointerInput.MouseX;
    MAP.PointerInput.PreviousMouseY := MAP.PointerInput.MouseY;
  end;
  MAP.PointerInput.MouseX := X{$IFDEF HD} div MapScale{$ENDIF};
  MAP.PointerInput.MouseY := Y{$IFDEF HD} div MapScale{$ENDIF};
  BAUMENU.ClearMouseHistoryHold;
{$IFDEF MULTIPLAYER}
  if LanMatch then LANCURS.ShareCursor(Hauptbild);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00041b31 }
procedure THauptschirm.HauptbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [] then
    HasPointerShiftState := 0
  else
    HasPointerShiftState := 1;
  Hauptbild.Cursor := crDefault;
{$IFDEF HD}
  if (MapScale > 1) and (MAP.ActiveMapToolMode = MapToolConstructionLine) and (Button = mbLeft) and
    (MAP.DragPreviewActiveFlag <> 0) then
    BAUMENU.ReadCursorMapCell(MAP.DragPreviewEnd);
{$ENDIF}
  case MAP.ActiveMapToolMode of
    MapToolConstructionLine: if Button = mbLeft then
{$IFDEF MULTIPLAYER}
          if LANPLAY.IsGuest then LANCMD.QueueConstructionLine
          else if LanMatch then LANGAME.ShareAction(PlaceSelectedConstructionLine)
          else
{$ENDIF}
          PlaceSelectedConstructionLine;
    22: if MAP.WindowUiState.InfoBoxLatched = 0 then HideMainInfoBox(PMainWindowStateView(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x00041b8e }
procedure THauptschirm.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  TitleDoubleClick := Byte(ssDouble in Shift);
  WinProcs.GetCursorPos(PPoint(@MAP.WindowDragOffset)^);
  PPoint(@MAP.WindowDragOffset)^.X := PPoint(@MAP.WindowDragOffset)^.X - TControl(MAP.MainScreenFormPtr).Left;
  PPoint(@MAP.WindowDragOffset)^.Y := PPoint(@MAP.WindowDragOffset)^.Y - TControl(MAP.MainScreenFormPtr).Top;
{$IFDEF HD}
  TForm(MAP.MainScreenFormPtr).ClientHeight := 16 * UIScale;
{$ELSE}
  TForm(MAP.MainScreenFormPtr).ClientHeight := 16;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00041bd9 }
procedure THauptschirm.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if ssLeft in Shift then
  begin
    WinProcs.GetCursorPos(PPoint(@MAP.WindowDragCursor)^);
    TControl(MAP.MainScreenFormPtr).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - TControl(MAP.MainScreenFormPtr).Width),
      GFX.MaxInt32(0, LongInt(PPoint(@MAP.WindowDragCursor)^.X - PPoint(@MAP.WindowDragOffset)^.X))));
    TControl(MAP.MainScreenFormPtr).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - TControl(MAP.MainScreenFormPtr).Height),
      GFX.MaxInt32(0, LongInt(PPoint(@MAP.WindowDragCursor)^.Y - PPoint(@MAP.WindowDragOffset)^.Y))));
  end;
end;

const
  { MainControlLayoutRows indexes. }
  WindowRow = 0;
  HeadingImageRow = 2;
  InfoStripRow = 4;
  ButtonImageRow = 5;
  MainMapImageRow = 6;
  VerticalScrollbarRow = 7;
  StatusStripRow = 8;
  HorizontalScrollbarRow = 9;
  CompassButtonRow = 10;

{ ADDRESS: MAIN 0x00041c58 }
procedure THauptschirm.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if TitleDoubleClick = 0 then
    TForm(MAP.MainScreenFormPtr).ClientHeight := MainControlLayoutRows[WindowRow].Height;
end;

{$F-}
{ ADDRESS: MAIN 0x00041c79 }
procedure ApplyMainControlLayoutRow(Control: Pointer; RowIndex: Integer);
begin
  TControl(Control).Left := MainControlLayoutRows[RowIndex].Left;
  TControl(Control).Top := MainControlLayoutRows[RowIndex].Top;
  TControl(Control).Width := MainControlLayoutRows[RowIndex].Width;
  TControl(Control).Height := MainControlLayoutRows[RowIndex].Height;
  if MainControlLayoutRows[RowIndex].HideControl = 0 then
    TControl(Control).Show
  else
    TControl(Control).Hide;
end;
{$F+}

{$IFDEF HD}
function ViewportInset(Delta, PairSize: Integer): Integer;
begin
  if Delta < 0 then
    ViewportInset := -((PairSize div 2 - 1 - Delta) div PairSize) * 2
  else
    ViewportInset := ((Delta + PairSize div 2) div PairSize) * 2;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00041ce9 }
procedure ApplyMainWindowLayout(Window: Pointer);
{$IFDEF HD}
var
  W, H, MapPixelWidth, MapPixelHeight: Integer;
{$ENDIF}
begin
{$IFDEF HD}
  W := HDVIEW.WindowWidth;
  H := HDVIEW.WindowHeight;
  MapPixelWidth := W - 16 * UIScale;
  MapPixelHeight := H - 75 * UIScale;
  HDMapWidth := (MapPixelWidth + MapScale - 1) div MapScale;
  HDMapHeight := (MapPixelHeight + MapScale - 1) div MapScale;
  HDLastColumn := (HDMapWidth - 1) div 32;
  HDColumnInset := ViewportInset(HDMapWidth - 624, 128);
  HDRowInset := ViewportInset(HDMapHeight - 404, 64);
  MainControlLayoutRows[WindowRow].Width := W;
  MainControlLayoutRows[WindowRow].Height := H;
  MainControlLayoutRows[HeadingImageRow].Left := 16 * UIScale;
  MainControlLayoutRows[HeadingImageRow].Width := W div UIScale - 32;
  MainControlLayoutRows[InfoStripRow].Top := 16 * UIScale;
  MainControlLayoutRows[InfoStripRow].Width := W div UIScale;
  MainControlLayoutRows[ButtonImageRow].Left := (W - 640 * UIScale) div 2;
  MainControlLayoutRows[ButtonImageRow].Top := 34 * UIScale;
  MainControlLayoutRows[MainMapImageRow].Top := 59 * UIScale;
  MainControlLayoutRows[MainMapImageRow].Width := MapPixelWidth;
  MainControlLayoutRows[MainMapImageRow].Height := MapPixelHeight;
  MainControlLayoutRows[VerticalScrollbarRow].Top := 59 * UIScale;
  MainControlLayoutRows[VerticalScrollbarRow].Left := MapPixelWidth;
  MainControlLayoutRows[VerticalScrollbarRow].Height := MapPixelHeight div UIScale;
  MainControlLayoutRows[StatusStripRow].Top := H - 16 * UIScale;
  MainControlLayoutRows[HorizontalScrollbarRow].Top := H - 16 * UIScale;
  MainControlLayoutRows[HorizontalScrollbarRow].Left := MainControlLayoutRows[StatusStripRow].Width * UIScale;
  MainControlLayoutRows[HorizontalScrollbarRow].Width := MapPixelWidth div UIScale -
    MainControlLayoutRows[StatusStripRow].Width;
  MainControlLayoutRows[CompassButtonRow].Left := MapPixelWidth;
  MainControlLayoutRows[CompassButtonRow].Top := H - 16 * UIScale;
  LayBoard(TForm(Window), Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap),
    MainControlLayoutRows[ButtonImageRow].Left, MainControlLayoutRows[ButtonImageRow].Top, W);
{$ENDIF}
  TControl(Window).Width := MainControlLayoutRows[WindowRow].Width;
{$IFDEF HD}
  TControl(Window).Left := (Integer(MAP.DisplayWidth) - W) div 2;
  TControl(Window).Top := (Integer(MAP.DisplayHeight) - H) div 2;
{$ELSE}
  TControl(Window).Left := Integer(MAP.DisplayWidth) div 2 - MainControlLayoutRows[WindowRow].Width div 2;
  TControl(Window).Top := Integer(MAP.DisplayHeight) div 2 - MainControlLayoutRows[WindowRow].Height div 2;
{$ENDIF}
  ApplyMainControlLayoutRow(THauptschirm(MAP.MainScreenFormPtr).Ueberschriftbild, HeadingImageRow);
  ApplyMainControlLayoutRow(THauptschirm(MAP.MainScreenFormPtr).InfoImage, InfoStripRow);
  ApplyMainControlLayoutRow(THauptschirm(MAP.MainScreenFormPtr).ButtonImage, ButtonImageRow);
  ApplyMainControlLayoutRow(THauptschirm(MAP.MainScreenFormPtr).Hauptbild, MainMapImageRow);
{$IFDEF HD}
  try
    BindMapImage(THauptschirm(Window).Hauptbild);
    with Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap) do
    begin
{$IFDEF HD_WIN32}
      { It holds map pixels, which the palette of an indexed second.bmp may lack. }
      PixelFormat := pf24bit;
{$ENDIF}
      Width := HDMapWidth * MapScale;
      Height := HDMapHeight * MapScale;
      MAP.SharedBitmapSlots.BackgroundCanvasDC := Canvas.Handle;
    end;
    with THauptschirm(Window).Hauptbild do
    begin
      { Canvas creates the bitmap at the control's current size. }
      if MapScale > 1 then
        SetBounds(Left, Top, HDMapWidth * MapScale, HDMapHeight * MapScale);
      MAP.MainMapCanvasHandle := Canvas.Handle;
      if MapScale > 1 then
        SetBounds(Left, Top, MapPixelWidth, MapPixelHeight);
    end;
  except
    MessageBox(0, 'Windows could not allocate the map bitmaps. Try a smaller /size.', 'Holiday Island Plus', MB_OK);
    Halt(1);
  end;
{$ENDIF}
  InitializeVerticalMapScrollbar(MainControlLayoutRows[VerticalScrollbarRow].Left,
    MainControlLayoutRows[VerticalScrollbarRow].Top,
    MainControlLayoutRows[VerticalScrollbarRow].Width,
    MainControlLayoutRows[VerticalScrollbarRow].Height, @Window^);
  ApplyMainControlLayoutRow(THauptschirm(MAP.MainScreenFormPtr).Statusimage, StatusStripRow);
  InitializeHorizontalMapScrollbar(MainControlLayoutRows[HorizontalScrollbarRow].Left,
    MainControlLayoutRows[HorizontalScrollbarRow].Top,
    MainControlLayoutRows[HorizontalScrollbarRow].Width,
    MainControlLayoutRows[HorizontalScrollbarRow].Height, @Window^);
  ApplyMainControlLayoutRow(THauptschirm(MAP.MainScreenFormPtr).eckimage, CompassButtonRow);
end;

{ ADDRESS: MAIN 0x00041df3 }
procedure RestoreMainWindowImageStrips(Window: Pointer);
begin
{$IFDEF HD}
  FitStrip(Graphics.TBitmap(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap),
    THauptschirm(Window).InfoImage.Width, 128, 128);
{$ENDIF}
  GFX.RestoreInfoImageStrip(0, THauptschirm(Window).InfoImage.Width);
  GFX.RestoreStatusImageStrip(0, THauptschirm(Window).Statusimage.Width);
  THauptschirm(Window).Ueberschriftbild.Picture.LoadFromFile(MAP.BitmapDirectory + 'menulei3.bmp');
{$IFDEF HD_WIN32}
  THauptschirm(Window).Ueberschriftbild.Picture.Bitmap.PixelFormat := pf24bit;
{$ENDIF}
{$IFDEF HD}
  with THauptschirm(Window).Ueberschriftbild do FitStrip(Graphics.TBitmap(Picture.Graphic), Width, 84, 84);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00041e4f }
procedure DrawMainWindowHeading(UnusedWindow: Pointer);
begin
{$IFDEF HD}
  GFX.DrawBitmapText(THauptschirm(MAP.MainScreenFormPtr).Ueberschriftbild, 1, 0, 1,
    MainControlLayoutRows[HeadingImageRow].Width, 1, TextAlignCenter, Application.Title);
{$ELSE}
  GFX.DrawBitmapText(THauptschirm(MAP.MainScreenFormPtr).Ueberschriftbild, 1, 0, 1,
    MainControlLayoutRows[HeadingImageRow].Width, 1, TextAlignCenter,
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[0]);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00041e9b }
procedure THauptschirm.AnimationsTimerTimer(Sender: TObject);
type
{$IFDEF HD_WIN32}
  TTimerRects = GELDMENU.TFinanceByteIndexedItemBounds;
{$ELSE}
  TTimerRects = array[0..255] of TRect;
{$ENDIF}
  PTimerRects = ^TTimerRects;
  TTimerMoney = packed record
    Prefix: array[0..VclFormBytes + 7] of Byte;
    Menu: TImage;
    Gap: array[0..1289 + GELDMENU.FinanceControlExtraBytes] of Byte;
    ItemBounds: PTimerRects;
    TitleDoubleClick: Byte;
  end;
  PTimerMoney = ^TTimerMoney;
{$IFDEF HD_WIN32}
  TTimerOverview = UEMAP2.TOverviewWindowView;
{$ELSE}
  TTimerOverview = packed record
    FormFields: array[1..392] of Byte;
    MenuImage: TImage;
    Gap: array[0..129] of Byte;
    LayoutControlBounds: UEMAP2.POverviewLayoutBounds;
    HeadingDoubleClick: Byte;
    LayoutIndex: ShortInt;
  end;
{$ENDIF}
  PTimerOverview = ^TTimerOverview;
  TTimerHints = packed record
    case Byte of
      0: (Prefix26: array[0..37] of Byte; Overview: array[0..255] of Byte);
      1: (Prefix27: array[0..38] of Byte; Money: array[0..255] of Byte);
      2: (Prefix3C: array[0..59] of Byte; Main: array[0..255] of Byte);
  end;
var
  UnusedFrameWord: Word;
  FinanceItem, OverviewItem, MainMenuItem: ShortInt;
  CursorPos: TPoint;
  Found: Boolean;
  Hints: TTimerHints absolute Data1600;
  StatusTicks: SmallInt absolute DATEN.StatusMessageTicksBytes;
  FramePhase: SmallInt absolute DATEN.ScheduledEventPhaseBytes;
{$IFDEF HD}
  TickStarted: Extended;
{$ENDIF}
{$IFDEF MULTIPLAYER}
  GuestHasTick: Boolean;
{$ENDIF}
begin
{$IFDEF MULTIPLAYER}
  if not LanGuest and LanSimulationPaused then Exit;
  if LanGuest and not LANPLAY.GuestTickDue then Exit;
  GuestHasTick := LanGuest;
{$ENDIF}
{$IFDEF HD}
  TickStarted := Milliseconds;
{$IFDEF HD_WIN32}
  BeginTick;
{$ENDIF}
{$ENDIF}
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
      if (TWinControl(@Prefix[0]).Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and
        TControl(@Prefix[0]).Enabled and (PTimerMoney(MAP.FinanceMenuFormPtr)^.TitleDoubleClick = 0) then
      begin
        WinProcs.GetCursorPos(CursorPos);
        for FinanceItem := 9 to 14 do
{$IFDEF HD}
          if GELDMENU.HitTestFinanceItem((CursorPos.X - (Menu.Left + TControl(@Prefix[0]).Left)) div UIScale,
            (CursorPos.Y - (TControl(@Prefix[0]).Top + Menu.Top)) div UIScale,
{$ELSE}
          if GELDMENU.HitTestFinanceItem(CursorPos.X - (Menu.Left + TControl(@Prefix[0]).Left),
            CursorPos.Y - (TControl(@Prefix[0]).Top + Menu.Top),
{$ENDIF}
            FinanceItem, GELDMENU.PFinanceItemTableView(@Prefix[0])^) <> 0 then
          begin
            HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
              ItemBounds^[FinanceItem].Left{$IFDEF HD} * UIScale{$ENDIF} +
                 Menu.Left + TControl(@Prefix[0]).Left,
              ItemBounds^[FinanceItem].Bottom{$IFDEF HD} * UIScale{$ENDIF} +
                 TControl(@Prefix[0]).Top + Menu.Top, Hints.Money[FinanceItem]);
            TWinControl(@Prefix[0]).SetFocus;
            Found := True;
            Break;
          end;
      end;
    with PTimerOverview(MAP.OverviewMapFormPtr)^ do
      if (TWinControl(@FormFields[1]).Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and
        TControl(@FormFields[1]).Enabled and (PTimerOverview(MAP.OverviewMapFormPtr)^.HeadingDoubleClick = 0) then
      begin
        WinProcs.GetCursorPos(CursorPos);
        for OverviewItem := 16 to 20 do
{$IFDEF HD}
          if UEMAP2.HitTestOverviewControl(
            (CursorPos.X - (TImage(MenuImage).Left + TControl(@FormFields[1]).Left)) div UIScale,
            (CursorPos.Y - (TControl(@FormFields[1]).Top + TImage(MenuImage).Top)) div UIScale,
{$ELSE}
          if UEMAP2.HitTestOverviewControl(CursorPos.X - (TImage(MenuImage).Left + TControl(@FormFields[1]).Left),
            CursorPos.Y - (TControl(@FormFields[1]).Top + TImage(MenuImage).Top),
{$ENDIF}
            OverviewItem, UEMAP2.POverviewWindowView(@FormFields[1])^) <> 0 then
          begin
            HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
              Integer(LayoutControlBounds^[LayoutIndex, OverviewItem].Left){$IFDEF HD} * UIScale{$ENDIF} +
                 TImage(MenuImage).Left + TControl(@FormFields[1]).Left,
              Integer(LayoutControlBounds^[LayoutIndex, OverviewItem].Bottom){$IFDEF HD} * UIScale{$ENDIF} +
                 TControl(@FormFields[1]).Top + TImage(MenuImage).Top,
              Hints.Overview[OverviewItem]);
            TWinControl(@FormFields[1]).SetFocus;
            Found := True;
            Break;
          end;
      end;
    if (Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and Enabled and
      (PMainWindowStateView(Self)^.TitleDoubleClick = 0) then
    begin
      WinProcs.GetCursorPos(CursorPos);
      { 34 and 59: top and bottom of the ButtonImageRow strip in MainControlLayoutRows. }
{$IFDEF HD}
      if (CursorPos.Y >= Top + ButtonImage.Top) and (CursorPos.Y < Top + Hauptbild.Top) and
        (CursorPos.X >= Left + ButtonImage.Left) and (CursorPos.X < Left + ButtonImage.Left + ButtonImage.Width) then
{$ELSE}
      if (Top + 34 <= CursorPos.Y) and (Top + 59 >= CursorPos.Y) and
        (CursorPos.X >= Left) and (Left + Width >= CursorPos.X) then
{$ENDIF}
      begin
        MainMenuItem := BAUMENU.GetMainMenuItemUnderCursor;
        if MainMenuItem <> BAUMENU.NoMainMenuItem then
        begin
{$IFDEF HD}
          HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
            DATEN.ModeBarGeometry.Bounds[MainMenuItem].Left * UIScale + Left + ButtonImage.Left,
            Top + Hauptbild.Top,
{$ELSE}
          HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
            DATEN.ModeBarGeometry.Bounds[MainMenuItem].Left + Left, Top + 59,
{$ENDIF}
            Hints.Main[MainMenuItem]);
          SetFocus;
          Found := True;
        end;
      end;
    end;
    if not Found then
      HELP.CollapseControlHeight(TControl(@GFX.PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
  end;
  if {$IFDEF MULTIPLAYER}not LanGuest and (LanMatch or {$ENDIF}(DATEN.NewsAudioAndPauseFlags[1] = 0)
    {$IFDEF MULTIPLAYER}){$ENDIF} then
  begin
    Inc(AccountingTicks);
    Inc(CalendarTicks);
    case CalendarTicks of
      1: {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.AdvanceTimedEvents;
      2: SOUND.AdvanceSabotageAndBuildingEvents;
      3, 5: {$IFDEF MULTIPLAYER}if LanMatch then LANWORLD.GrowPalms else {$ENDIF}DATEN.UpdatePalmTreeGrowth;
      4: ABRECHNE.UpdateClassZeroNodeTouristTiles;
    end;
    if LongInt(CalendarTicks) >= DATEN.GameSpeedPeriod * 6 then
    begin
      CalendarTicks := 0;
      GFX.AdvanceCalendarDay(GFX.PCalendarFieldsView(MAP.GameCalendar)^);
      GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
      {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.UpdateMidiPlayback;
    end;
    { The "* 1" is kept: dropping it changes the generated code. }
    if LongInt(AccountingTicks) >= DATEN.GameSpeedPeriod * 1 then
    begin
      AccountingTicks := 0;
      ABRECHNE.DispatchAccountingTick;
    end;
  end;
{$IFDEF MULTIPLAYER}
  if not LanGuest then
  begin
{$ENDIF}
  Inc(FramePhase);
  FramePhase := FramePhase mod 30;
  WORLDOBJ.TriggerPhaseScheduledNodeEvents(FramePhase);
{$IFDEF MULTIPLAYER}
  end;
{$ENDIF}
  case Word(THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag) of
    0: ;
    1: StepVerticalMapScrollbar(-1, PMainWindowStateView(Self)^);
    2: StepVerticalMapScrollbar(-16, PMainWindowStateView(Self)^);
    3: StepVerticalMapScrollbar(16, PMainWindowStateView(Self)^);
    4: StepVerticalMapScrollbar(1, PMainWindowStateView(Self)^);
    5: StepHorizontalMapScrollbar(-1, PMainWindowStateView(Self)^);
    6: StepHorizontalMapScrollbar(-18, PMainWindowStateView(Self)^);
    7: StepHorizontalMapScrollbar(18, PMainWindowStateView(Self)^);
    8: StepHorizontalMapScrollbar(1, PMainWindowStateView(Self)^);
  end;
  if {$IFDEF MULTIPLAYER}not LanGuest and {$ENDIF}(DATEN.TerrainEventFlags.EarthquakeActive = 1) then
  begin
    TControl(MAP.MainScreenFormPtr).Left := LongInt(TControl(MAP.MainScreenFormPtr).Left) + LongInt(Random(7)) - 3;
    TControl(MAP.MainScreenFormPtr).Top := LongInt(TControl(MAP.MainScreenFormPtr).Top) + LongInt(Random(7)) - 3;
    if AccountingTicks = 1 then SOUND.ApplyEarthquakeDamageBatch;
  end;
  if Byte(TControl(MAP.MonitorFormPtr).Visible) = 1 then UpdateNewsMonitorPlayback;
  if DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0 then
  begin
    {$IFDEF MULTIPLAYER}if LanGuest then LANGAME.PlayGuestTick else {$ENDIF}EREIGN.AdvanceEventActors;
    if DATEN.ActorFrameEnabled = 1 then
    begin
      {$IFDEF MULTIPLAYER}if not LanGuest then {$ENDIF}EREIGN.SpawnWorldAndViewportActors;
{$IFDEF MULTIPLAYER}
      { Not after this computer has drawn. }
      if not GuestHasTick then LANSOUND.EndHostTick(CalendarTicks = 0, AnimationsTimer.Interval);
      GuestHasTick := True;
{$ENDIF}
      ANIM.CollectAndSortVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= MapToolSabotage) and (Integer(MAP.ActiveMapToolMode) >= MapToolDemolish)) or
        (MAP.ActiveMapToolMode = MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MapToolLowerTerrain) then
        EREIGN.UpdateMapToolPreview;
      ANIM.RenderSortedVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= MapToolSabotage) and (Integer(MAP.ActiveMapToolMode) >= MapToolDemolish)) or
        (MAP.ActiveMapToolMode = MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MapToolLowerTerrain) then
        EREIGN.RenderMapToolPreview;
{$IFDEF HD}{$IFDEF HD_WIN32}
      if not SmoothFrames then
{$ENDIF}{$ENDIF}
      THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
      if ((Integer(MAP.ActiveMapToolMode) <= MapToolSabotage) and (Integer(MAP.ActiveMapToolMode) >= MapToolDemolish)) or
        (MAP.ActiveMapToolMode = MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MapToolLowerTerrain) then
        EREIGN.RestoreObjectBackgroundRects;
      EREIGN.RestoreSortedObjectBackgroundRects;
    end;
  end
  else
    THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
{$IFDEF HD}
{$IFDEF HD_WIN32}
  EndTick;
  MIDIPLAY.KeepMusicPlaying;
{$IFDEF MULTIPLAYER}
  if not GuestHasTick then LANSOUND.EndHostTick(CalendarTicks = 0, AnimationsTimer.Interval);
  if not LanGuest and (CalendarTicks = 0) then AutoSave;
{$ENDIF}
  if not SmoothFrames or (DATEN.ActorProcessingOptions.ActorUpdatesEnabled = 0) then
{$ENDIF}
  CountFrame(Milliseconds - TickStarted);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000424a0 }
procedure PauseMainAnimationTimer;
begin
{$IFDEF MULTIPLAYER}
  if LanGameRuns then Exit; { nothing one player opens stops the other }
{$ENDIF}
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Enabled := False;
end;

{ ADDRESS: MAIN 0x000424b7 }
procedure ResumeMainAnimationTimer;
begin
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Enabled := True;
end;

{ ADDRESS: MAIN 0x00042501 }
procedure InitializeMainWindowControls(var Window: TMainWindowStateView);
const
  MainMinimizeButtonSizeCheck = 1 div Ord(SizeOf(TMainMinimizeButton) = 278 + ControlExtraBytes);
  MainCloseButtonSizeCheck = 1 div Ord(SizeOf(TMainCloseButton) = 278 + ControlExtraBytes);
  MainCompassToggleSizeCheck = 1 div Ord(SizeOf(TMainCompassToggle) = 280 + ControlExtraBytes);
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
{$IFDEF HD}
  with THauptschirm(@Window) do
  begin
    PrepareScaledBitmap(Ueberschriftbild);
    PrepareScaledBitmap(InfoImage);
    PrepareScaledBitmap(Statusimage);
  end;
{$ENDIF}
  DrawMainWindowHeading(@Window);
  Window.ScrollCoordinateX := 240;
  Window.ScrollCoordinateY := 237;
  SetViewportOriginFromScrollCoordinates(Window);
  SetVerticalMapScrollbarRange(0, 476, Window.ScrollCoordinateY, Window);
  SetHorizontalMapScrollbarRange(0, 481, Window.ScrollCoordinateX, Window);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.RedrawModeButtons;
  THauptschirm(@Window).CompassBitmap := Graphics.TBitmap.Create;
  THauptschirm(@Window).PressedCompassBitmap := Graphics.TBitmap.Create;
  Graphics.TBitmap(THauptschirm(@Window).CompassBitmap).LoadFromFile(MAP.BitmapDirectory + 'kompkn.bmp');
  Graphics.TBitmap(THauptschirm(@Window).PressedCompassBitmap).LoadFromFile(MAP.BitmapDirectory + 'kompknpr.bmp');
  THauptschirm(@Window).MainCompassToggle.Initialize(
    @THauptschirm(@Window).CompassBitmap, @THauptschirm(@Window).PressedCompassBitmap, '', 0, 9, 0, 0, 16, 16);
  THauptschirm(@Window).MainCompassToggle.Enable(THauptschirm(@Window).eckimage);
  with TControl(Pointer(THauptschirm(@Window).CloseBild)) do
  begin
    Height := 16;
    Width := 16;
    Left := 0;
    Top := 0;
  end;
  with TControl(Pointer(THauptschirm(@Window).Kleinbild)) do
  begin
    Height := 16;
    Width := 16;
{$IFDEF HD}
    Left := MainControlLayoutRows[CompassButtonRow].Left;
{$ELSE}
    Left := 624;
{$ENDIF}
    Top := 0;
  end;
  THauptschirm(@Window).MinimizeBitmap := Graphics.TBitmap.Create;
  THauptschirm(@Window).PressedMinimizeBitmap := Graphics.TBitmap.Create;
  Graphics.TBitmap(THauptschirm(@Window).MinimizeBitmap).LoadFromFile(MAP.BitmapDirectory + 'minimize.bmp');
  Graphics.TBitmap(THauptschirm(@Window).PressedMinimizeBitmap).LoadFromFile(MAP.BitmapDirectory + 'minimizp.bmp');
  THauptschirm(@Window).MainCloseButton.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  THauptschirm(@Window).MainCloseButton.Enable(THauptschirm(@Window).CloseBild);
  THauptschirm(@Window).MainMinimizeButton.Initialize(
    @THauptschirm(@Window).MinimizeBitmap, @THauptschirm(@Window).PressedMinimizeBitmap, '', 9, 0, 0, 16, 16);
  THauptschirm(@Window).MainMinimizeButton.Enable(THauptschirm(@Window).Kleinbild);
{$IFDEF HD}
  with THauptschirm(@Window) do
  begin
    ScaleImage(Ueberschriftbild);
    ScaleImage(InfoImage);
    ScaleImage(ButtonImage);
    ScaleImage(Statusimage);
    ScaleImage(NSScrollbild);
    ScaleImage(WOScrollbild);
    ScaleImage(eckimage);
    ScaleImage(CloseBild);
    ScaleImage(Kleinbild);
  end;
{$ENDIF}
{$IFNDEF HD_WIN32}
  TForm(@Window).Show;
  TControl(@Window).Repaint;
  THauptschirm(@Window).Hauptbild.Repaint;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0004283b }
procedure ActivateMainWindowAfterStartup(Window: Pointer);
begin
{$IFDEF HD}
  TControl(MAP.BackgroundFormPtr).Hide;
  with THauptschirm(Window) do
  begin
    SetBounds(Left, Top, MainControlLayoutRows[WindowRow].Width, MainControlLayoutRows[WindowRow].Height);
    TControl(MAP.CompassFormPtr).Left := Left + Width - TControl(MAP.CompassFormPtr).Width;
    TControl(MAP.CompassFormPtr).Top := Top;
    TControl(MAP.BuildMenuFormPtr).Left := Left + Width - TControl(MAP.BuildMenuFormPtr).Width - 1;
    TControl(MAP.BuildMenuFormPtr).Top := Top + Hauptbild.Top;
  end;
{$ENDIF}
  DATEN.RestoreGameWindowsOnActivate := 1;
{$IFDEF HD_WIN32}
  THauptschirm(Window).AnimationsTimer.Enabled := False;
{$ELSE}
  THauptschirm(Window).AnimationsTimer.Enabled := True;
{$ENDIF}
{$IFNDEF HD}
  TControl(Window).Height := MainControlLayoutRows[WindowRow].Height;
{$ENDIF}
{$IFDEF HD_WIN32}
  WORLDOBJ.AdjustActorBalance(0, ActiveCompany);
  GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
{$IFDEF MULTIPLAYER}
  if LanGuest then StartLanGame;
{$ENDIF}
  with THauptschirm(Window) do
  begin
    Show;
    SetWindowPos(Handle, HWND_TOP, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
    SetForegroundWindow(Handle);
    AnimationsTimer.Enabled := True;
  end;
{$IFDEF MULTIPLAYER}
  MONITOR.RestartAutoSave;
  if not LanGuest then StartLanGame;
{$ENDIF}
{$ELSE}
{$IFDEF HD}
  TControl(Window).BringToFront;
{$ENDIF}
{$ENDIF}
end;

{$IFDEF HD_WIN32}
procedure ProcessStartupMessages;
var
  Timer: TTimer;
  SavedTag: Integer;
begin
  Timer := THintergrund(MAP.BackgroundFormPtr).Timer1;
  SavedTag := Timer.Tag;
  Timer.Tag := 0;
  try
    Application.ProcessMessages;
  finally
    Timer.Tag := SavedTag;
  end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00042866 }
procedure THauptschirm.FormShow(Sender: TObject);
var
  SavedTag: Pointer;
begin
{$IFDEF HD_WIN32}
  ProcessStartupMessages;
{$ELSE}
  SavedTag := PStartupTimerTagView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag;
  PStartupTimerTagView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag := nil;
  Application.ProcessMessages;
  PStartupTimerTagView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag := SavedTag;
{$ENDIF}
  DARSTELL.RenderFullMapView;
end;

{ ADDRESS: MAIN 0x000428bf }
procedure THauptschirm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  CompassBitmap.Free;
  PressedCompassBitmap.Free;
  MinimizeBitmap.Free;
  PressedMinimizeBitmap.Free;
  Action := caFree;
end;

{ ADDRESS: MAIN 0x00042909 }
procedure WriteMainWindowState(var Stream: file; var Window: TMainWindowStateView);
begin
  {$I-}
  BlockWrite(Stream, THauptschirm(@Window).ScrollCoordinateX, 4);
  BlockWrite(Stream, THauptschirm(@Window).HorizontalThumbGrabOffset, 2);
  BlockWrite(Stream, THauptschirm(@Window).VerticalThumbGrabOffset, 2);
  BlockWrite(Stream, THauptschirm(@Window).VerticalMaximum, 2);
  BlockWrite(Stream, THauptschirm(@Window).VerticalMinimum, 2);
  BlockWrite(Stream, THauptschirm(@Window).VerticalPosition, 2);
  BlockWrite(Stream, THauptschirm(@Window).HorizontalMaximum, 2);
  BlockWrite(Stream, THauptschirm(@Window).HorizontalMinimum, 2);
  BlockWrite(Stream, THauptschirm(@Window).HorizontalPosition, 2);
  BlockWrite(Stream, THauptschirm(@Window).PreviousThumbOffset, 4);
  BlockWrite(Stream, THauptschirm(@Window).HorizontalThumbDragging, 1);
  BlockWrite(Stream, THauptschirm(@Window).VerticalThumbDragging, 1);
  BlockWrite(Stream, THauptschirm(@Window).LeftArrowPressed, 1);
  BlockWrite(Stream, THauptschirm(@Window).RightArrowPressed, 1);
  BlockWrite(Stream, THauptschirm(@Window).UpArrowPressed, 1);
  BlockWrite(Stream, THauptschirm(@Window).DownArrowPressed, 1);
  BlockWrite(Stream, THauptschirm(@Window).MapPanAnchor.Bits, 4);
  BlockWrite(Stream, THauptschirm(@Window).AccountingTicks, 2);
  BlockWrite(Stream, THauptschirm(@Window).CalendarTicks, 2);
  BlockWrite(Stream, THauptschirm(@Window).TitleDoubleClick, 1);
  BlockWrite(Stream, THauptschirm(@Window).MainCompassToggle.Selected, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00042b1d }
procedure ReadMainWindowState(var Stream: file; var Window: TMainWindowStateView);
begin
  {$I-}
  BlockRead(Stream, THauptschirm(@Window).ScrollCoordinateX, 4);
  BlockRead(Stream, THauptschirm(@Window).HorizontalThumbGrabOffset, 2);
  BlockRead(Stream, THauptschirm(@Window).VerticalThumbGrabOffset, 2);
  BlockRead(Stream, THauptschirm(@Window).VerticalMaximum, 2);
  BlockRead(Stream, THauptschirm(@Window).VerticalMinimum, 2);
  BlockRead(Stream, THauptschirm(@Window).VerticalPosition, 2);
  BlockRead(Stream, THauptschirm(@Window).HorizontalMaximum, 2);
  BlockRead(Stream, THauptschirm(@Window).HorizontalMinimum, 2);
  BlockRead(Stream, THauptschirm(@Window).HorizontalPosition, 2);
  BlockRead(Stream, THauptschirm(@Window).PreviousThumbOffset, 4);
  BlockRead(Stream, THauptschirm(@Window).HorizontalThumbDragging, 1);
  BlockRead(Stream, THauptschirm(@Window).VerticalThumbDragging, 1);
  BlockRead(Stream, THauptschirm(@Window).LeftArrowPressed, 1);
  BlockRead(Stream, THauptschirm(@Window).RightArrowPressed, 1);
  BlockRead(Stream, THauptschirm(@Window).UpArrowPressed, 1);
  BlockRead(Stream, THauptschirm(@Window).DownArrowPressed, 1);
  BlockRead(Stream, THauptschirm(@Window).MapPanAnchor.Bits, 4);
  BlockRead(Stream, THauptschirm(@Window).AccountingTicks, 2);
  BlockRead(Stream, THauptschirm(@Window).CalendarTicks, 2);
  BlockRead(Stream, THauptschirm(@Window).TitleDoubleClick, 1);
  BlockRead(Stream, THauptschirm(@Window).MainCompassToggle.Selected, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00042e09 }
procedure THauptschirm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  UnusedFrameWord: Word;

{$F-}
  { ADDRESS: MAIN 0x00042d31 }
  procedure RotateMapAndRefreshCompass(Orientation: Byte);
  begin
    DATEN.SetMapOrientation(Orientation);
    KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
  end;

  { ADDRESS: MAIN 0x00042d4c }
  procedure ScrollMapFromKeyboard(DeltaX, DeltaY: Integer);
  begin
    if HasPointerShiftState = 0 then
    begin
      UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
      ScrollMainMapViewport(DeltaX, DeltaY, PMainWindowStateView(Self)^);
      UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
      TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild.Refresh;
      RefreshMainMapScrollbars(PMainWindowStateView(Self)^);
    end;
  end;

  { ADDRESS: MAIN 0x00042daa }
  procedure ToggleModeButtonFromKeyboard(ModeIndex: Byte);
  var
    SavedTag: Pointer;
  begin
    MAP.MainMenuItemIndex := ModeIndex;
{$IFDEF HD_WIN32}
    ProcessStartupMessages;
{$ELSE}
    SavedTag := PStartupTimerTagView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag;
    PStartupTimerTagView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag := nil;
    Application.ProcessMessages;
    PStartupTimerTagView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag := SavedTag;
{$ENDIF}
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton;
  end;
{$F+}

begin
{$IFDEF HD}
{$IFDEF HD_WIN32}
  if HandleAddedKey(Key, Shift) then Exit;
{$ELSE}
  if (Shift = [ssCtrl]) and (Key = VK_F8) then
  begin
    TogglePerformanceView(Hauptbild);
    Exit;
  end;
{$ENDIF}
{$ENDIF}
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_ESCAPE, Ord('Q'):
        if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
          TForm(MAP.EndFormPtr).Show;
      Ord('1'), Ord('D'): ToggleModeButtonFromKeyboard(0);
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      Ord('2'), VK_PAUSE, Ord('P'): ToggleModeButtonFromKeyboard(1);
      Ord('3'), Ord('O'): ToggleModeButtonFromKeyboard(2);
      Ord('4'), Ord('N'): ToggleModeButtonFromKeyboard(3);
      Ord('5'), Ord('G'): ToggleModeButtonFromKeyboard(4);
      Ord('6'), Ord('U'), 186: ToggleModeButtonFromKeyboard(5); { 186 is the German-layout U-umlaut key }
      Ord('7'), Ord('H'): ToggleModeButtonFromKeyboard(6);
      Ord('8'), Ord('S'): ToggleModeButtonFromKeyboard(7);
      Ord('9'), Ord('A'): ToggleModeButtonFromKeyboard(8);
      Ord('0'), Ord('Y'): ToggleModeButtonFromKeyboard(21);
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      219, Ord('I'): ToggleModeButtonFromKeyboard(22); { 219 is the German-layout sharp-s key }
      VK_F1: ToggleModeButtonFromKeyboard(9);
      VK_F2:
{$IFDEF ENGLISH}
        if DATEN.ScenarioIndex <> 10 then
{$ENDIF}
          ToggleModeButtonFromKeyboard(10);
      VK_F3: ToggleModeButtonFromKeyboard(11);
      VK_F4: ToggleModeButtonFromKeyboard(12);
      VK_F5: ToggleModeButtonFromKeyboard(13);
      VK_F6: ToggleModeButtonFromKeyboard(14);
      VK_F7: ToggleModeButtonFromKeyboard(15);
      VK_F8: ToggleModeButtonFromKeyboard(16);
      VK_F9: ToggleModeButtonFromKeyboard(17);
      VK_F10: ToggleModeButtonFromKeyboard(18);
      VK_F11: ToggleModeButtonFromKeyboard(19);
      VK_F12: ToggleModeButtonFromKeyboard(20);
      VK_END, VK_NUMPAD1: ScrollMapFromKeyboard(-2, 2);
      VK_DOWN, VK_NUMPAD2: ScrollMapFromKeyboard(0, 2);
      VK_NEXT, VK_NUMPAD3: ScrollMapFromKeyboard(2, 2);
      VK_LEFT, VK_NUMPAD4: ScrollMapFromKeyboard(-2, 0);
      VK_RIGHT, VK_NUMPAD6: ScrollMapFromKeyboard(2, 0);
      VK_HOME, VK_NUMPAD7: ScrollMapFromKeyboard(-2, -2);
      VK_UP, VK_NUMPAD8: ScrollMapFromKeyboard(0, -2);
      VK_PRIOR, VK_NUMPAD9: ScrollMapFromKeyboard(2, -2);
      VK_INSERT, VK_NUMPAD0: RotateMapAndRefreshCompass(DATEN.FacingRotationTables.NextFacing[DATEN.MapFacing]);
      VK_DELETE, VK_DECIMAL: RotateMapAndRefreshCompass(DATEN.FacingRotationTables.PreviousFacing[DATEN.MapFacing]);
{$IFDEF HD}{$IFDEF HD_WIN32}
      Ord('R'):
        if Byte(MAP.ActiveMapToolMode) in [9..15, 17..20] then
          BAUMENU.RotateSelectedBuildingChoice(BAUMENU.PBuildMenuState(MAP.BuildMenuFormPtr)^);
{$ENDIF}{$ENDIF}
    end
  else if Shift = [ssCtrl] then
    case Key of
      VK_END, VK_NUMPAD1: ScrollMapFromKeyboard(-6, 6);
      VK_DOWN, VK_NUMPAD2: ScrollMapFromKeyboard(0, 6);
      VK_NEXT, VK_NUMPAD3: ScrollMapFromKeyboard(6, 6);
      VK_LEFT, VK_NUMPAD4: ScrollMapFromKeyboard(-6, 0);
      VK_RIGHT, VK_NUMPAD6: ScrollMapFromKeyboard(6, 0);
      VK_HOME, VK_NUMPAD7: ScrollMapFromKeyboard(-6, -6);
      VK_UP, VK_NUMPAD8: ScrollMapFromKeyboard(0, -6);
      VK_PRIOR, VK_NUMPAD9: ScrollMapFromKeyboard(6, -6);
    end
  else if Shift = [ssAlt] then
  begin
    if Key = VK_F4 then
    begin
      Key := 255;
      if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
        TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if Shift = [ssShift, ssAlt, ssCtrl] then
    case Key of
      Ord('G'):
        begin
{$IFDEF MULTIPLAYER}
          if LanMatch then Exit;
{$ENDIF}
          WORLDOBJ.AdjustActorBalance(1000000000, 1);
          DATEN.ScenarioStateFlags[1] := 1;
        end;
{$IFNDEF ENGLISH}
      Ord('N'): AnimationsTimer.Interval := Word(GFX.MaxInt32(10, LongInt(Word(AnimationsTimer.Interval - 10))));
      Ord('M'): AnimationsTimer.Interval := Word(GFX.MinInt32(200, LongInt(Word(AnimationsTimer.Interval + 10))));
{$ENDIF}
    end;
end;

{$IFDEF HD}{$IFDEF HD_WIN32}
{ Scrolls the map up and down, with Shift left and right. }
procedure THauptschirm.ScrollByWheel(Up, Sideways: Boolean);
var
  Step: Integer;
begin
  if Up then Step := -4 else Step := 4;
  if Sideways then ScrollMap(Step, 0) else ScrollMap(0, Step);
end;

procedure THauptschirm.ScrollMap(DeltaX, DeltaY: Integer);
begin
  if HasPointerShiftState <> 0 then Exit;
  UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(DeltaX, DeltaY, PMainWindowStateView(Self)^);
  UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TUebersichtsmap2(MAP.OverviewMapFormPtr).MapBild.Refresh;
  RefreshMainMapScrollbars(PMainWindowStateView(Self)^);
end;

function THauptschirm.HandleAddedKey(Key: Word; Shift: TShiftState): Boolean;
var
  DeltaX, DeltaY: Integer;
begin
  Result := (Shift = [ssCtrl]) and (Key = VK_F8);
  if Result then
  begin
    TogglePerformanceView(Hauptbild);
    Exit;
  end;
  Result := HandleHDKey(Key, Shift, DeltaX, DeltaY);
  if (DeltaX <> 0) or (DeltaY <> 0) then ScrollMap(DeltaX, DeltaY);
end;

{ The VCL would give a wheel message to the image under the pointer. }
procedure THauptschirm.WndProc(var Message: TMessage);
const
  WM_MOUSEWHEEL = $020A;
begin
  if Message.Msg = WM_MOUSEWHEEL then
  begin
    Message.Result := 0;
    ScrollByWheel(SmallInt(Message.WParam shr 16) > 0, Message.WParam and MK_SHIFT <> 0);
  end
  else inherited WndProc(Message);
end;
{$ENDIF}{$ENDIF}

{ ADDRESS: MAIN 0x00043214 }
procedure THauptschirm.eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ToggleSelectionAtPoint(X, Y, eckimage, MainCompassToggle) <> 0 then
    eckimage.Refresh;
end;

{ ADDRESS: MAIN 0x0004324c }
procedure THauptschirm.CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainCloseButton.HandleMouseDown(X, Y, CloseBild) then
    CloseBild.Refresh;
end;

{ ADDRESS: MAIN 0x00043286 }
procedure THauptschirm.CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainCloseButton.HandleMouseUp(X, Y, CloseBild) then
    CloseBild.Refresh;
end;

{ ADDRESS: MAIN 0x000432c0 }
procedure THauptschirm.KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainMinimizeButton.HandleMouseDown(X, Y, Kleinbild) then
    Kleinbild.Refresh;
end;

{ ADDRESS: MAIN 0x000432fa }
procedure THauptschirm.KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainMinimizeButton.HandleMouseUp(X, Y, Kleinbild) then
    Kleinbild.Refresh;
end;
end.
