unit Schirm;
{ Pascal reconstruction of German code segment 4 (16212 bytes).
  Role: form THauptschirm (component count 11).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses {$IFDEF PLUS}Messages, {$ENDIF}ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE;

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
  TMapPanAnchor = packed record
    case Byte of
      0: (Bits: LongInt);
      1: (X, Y: Integer);
  end;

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
  public
    ScrollCoordinateX, ScrollCoordinateY: SmallInt;
    MainCompassToggle: TMainCompassToggle;
    procedure RedrawMainMap;
    procedure ShowInfoBoxAtCursor;
    procedure HideMainInfoBox;
    procedure IslandInfoButtonHook;
    procedure GlobalInfoButtonHook;
    procedure RefreshMainMapScrollbars;
    procedure RestoreMapScrollbarBackgrounds;
    procedure SetViewportOriginFromScrollCoordinates;
    procedure SetRoundedViewportOriginFromScrollCoordinates;
    procedure SetScrollCoordinatesFromViewportOrigin;
    procedure RecenterMainMapViewport(MapX, MapY: Integer);
    procedure ScrollMainMapViewport(DeltaX, DeltaY: Integer);
    procedure InitializeVerticalMapScrollbar(Left, Top, Width, Height: Integer);
    procedure SetVerticalMapScrollbarRange(Minimum, Maximum, Position: Word);
    function VerticalMapScrollbarThumbY: LongInt;
    procedure DrawVerticalMapScrollbarThumb;
    procedure RestoreVerticalMapScrollbarBackground;
    procedure StepVerticalMapScrollbar(Delta: Integer);
    procedure InitializeHorizontalMapScrollbar(Left, Top, Width, Height: Integer);
    procedure SetHorizontalMapScrollbarRange(Minimum, Maximum, Position: Word);
    function HorizontalMapScrollbarThumbX: LongInt;
    procedure DrawHorizontalMapScrollbarThumb;
    procedure RestoreHorizontalMapScrollbarBackground;
    procedure StepHorizontalMapScrollbar(Delta: Integer);
    procedure ApplyMainWindowLayout;
    procedure RestoreMainWindowImageStrips;
    procedure DrawMainWindowHeading;
    procedure InitializeMainWindowControls;
    procedure ActivateMainWindowAfterStartup;
    procedure WriteMainWindowState(var Stream: file);
    procedure ReadMainWindowState(var Stream: file);
{$IFDEF PLUS}
    procedure WndProc(var Message: TMessage); override;
    procedure ScrollByWheel(Up, Sideways: Boolean);
    procedure ScrollMap(DeltaX, DeltaY: Integer);
    { True if it is a key that the HD game adds. The panels ask first, but keep Enter, which closes them. }
    function HandleAddedKey(Key: Word; Shift: TShiftState): Boolean;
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

procedure PauseMainAnimationTimer;
procedure ResumeMainAnimationTimer;

{$I SCHIRM.INC}

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANGAME, LANCMD, LANCURS, LANPLAY, LANSOUND, LANWORLD, MAPRENDER, PLUSVIEW, FRAMES,
  PLUSKEYS, LANCHAT, PERFVIEW, {$ENDIF}
  WinProcs, {$IFDEF WIN32}BACKGROU, {$ELSE}WinTypes, {$ENDIF}
  SESSION, MODEBAR, HELP, ABRECHNE, MIDIPLAY, BAUMENU, MAPCURS, MAPTOOLS, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN,
  HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses WinProcs, {$IFDEF WIN32}BACKGROU, {$ELSE}WinTypes, {$ENDIF}
  ABRECHNE, MODEBAR, TIMEEVNT, BAUMENU, MIDIPLAY, MAPCURS, ENDE, AUKTION, SABOTAGE, MAPTOOLS, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN,
  PAUSE, HELP, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

var
  MainScreenForm: THauptschirm absolute MAP.MainScreenFormPtr;
  OverviewMapForm: TUebersichtsmap2 absolute MAP.OverviewMapFormPtr;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
{$IFNDEF WIN32}
  BackgroundStartup: PBackgroundStartupTimerView absolute MAP.BackgroundFormPtr;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00040456 }
{ ADDRESS: ERWEITERT 0x00040456 }
{ ADDRESS: MAIN 0x00040456 }
procedure TMainCompassToggle.Activate;
begin
  if Selected <> 0 then
    KOMPASS.TKompassform(MAP.CompassFormPtr).ExpandCompass
  else
    KOMPASS.TKompassform(MAP.CompassFormPtr).CollapseCompass;
end;

{ ADDRESS: ENGLISH 0x00040480 }
{ ADDRESS: ERWEITERT 0x00040480 }
{ ADDRESS: MAIN 0x00040480 }
procedure TMainCloseButton.Activate;
begin
  if ENDE.TEndeform(MAP.EndFormPtr).QuitInProgress = 0 then
    TForm(MAP.EndFormPtr).Show;
end;

{ ADDRESS: ENGLISH 0x0004049e }
{ ADDRESS: ERWEITERT 0x0004049e }
{ ADDRESS: MAIN 0x0004049e }
procedure TMainMinimizeButton.Activate;
begin
  Application.Minimize;
end;

{ ADDRESS: ENGLISH 0x000404b0 }
{ ADDRESS: ERWEITERT 0x000404b0 }
{ ADDRESS: MAIN 0x000404b0 }
procedure THauptschirm.RedrawMainMap;
begin
  RenderFullMapView;
end;

{ ADDRESS: ENGLISH 0x000404bc }
{ ADDRESS: ERWEITERT 0x000404bc }
{ ADDRESS: MAIN 0x000404bc }
procedure THauptschirm.ShowInfoBoxAtCursor;
var
  CursorPos: TPoint;
  CellAndAnchor: array[0..3] of SmallInt;
  { The native call pushes CellAndAnchor[1]:CellAndAnchor[0] as one LongInt. }
  PackedTile: LongInt absolute CellAndAnchor;
begin
  WinProcs.GetCursorPos(CursorPos);
  MAPCURS.ReadCursorMapCell(CellAndAnchor);
  CellAndAnchor[3] := CursorPos.X - MainScreenForm.Left;
  CellAndAnchor[2] := CursorPos.Y - MainScreenForm.Top;
  INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).ShowInfoBoxByCursor(CellAndAnchor[3], CellAndAnchor[2], PackedTile);
end;

{ ADDRESS: ENGLISH 0x0004050b }
{ ADDRESS: ERWEITERT 0x0004050b }
{ ADDRESS: MAIN 0x0004050b }
procedure THauptschirm.HideMainInfoBox;
begin
  INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
end;

{ ADDRESS: ENGLISH 0x0004051d }
{ ADDRESS: ERWEITERT 0x0004051d }
{ ADDRESS: MAIN 0x0004051d }
procedure THauptschirm.InfoboxOKButtonClick(Sender: TObject);
begin
  HideMainInfoBox;
end;

{ ADDRESS: ENGLISH 0x0004052e }
{ ADDRESS: ERWEITERT 0x0004052e }
{ ADDRESS: MAIN 0x0004052e }
procedure THauptschirm.InfoboxInselbuttonClick(Sender: TObject);
begin
  HideMainInfoBox;
  IslandInfoButtonHook;
end;

{ ADDRESS: ENGLISH 0x00040549 }
{ ADDRESS: ERWEITERT 0x00040549 }
{ ADDRESS: MAIN 0x00040549 }
procedure THauptschirm.InselboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x00040550 }
{ ADDRESS: ERWEITERT 0x00040550 }
{ ADDRESS: MAIN 0x00040550 }
procedure THauptschirm.IslandInfoButtonHook;
var
  UnusedFrameLong: LongInt;
begin
end;

{ ADDRESS: ENGLISH 0x00040558 }
{ ADDRESS: ERWEITERT 0x00040558 }
{ ADDRESS: MAIN 0x00040558 }
procedure THauptschirm.GlobalboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x0004055f }
{ ADDRESS: ERWEITERT 0x0004055f }
{ ADDRESS: MAIN 0x0004055f }
procedure THauptschirm.GlobalInfoButtonHook;
begin
end;

{ ADDRESS: ENGLISH 0x00040566 }
{ ADDRESS: ERWEITERT 0x00040566 }
{ ADDRESS: MAIN 0x00040566 }
procedure THauptschirm.InfoboxGlobalbuttonClick(Sender: TObject);
begin
  GlobalInfoButtonHook;
end;

{ ADDRESS: ENGLISH 0x00040577 }
{ ADDRESS: ERWEITERT 0x00040577 }
{ ADDRESS: MAIN 0x00040577 }
procedure THauptschirm.CloseButtonDblClick(Sender: TObject);
begin
  if ENDE.TEndeform(MAP.EndFormPtr).QuitInProgress = 0 then
    TForm(MAP.EndFormPtr).Show;
end;

{ ADDRESS: ENGLISH 0x00040595 }
{ ADDRESS: ERWEITERT 0x00040595 }
{ ADDRESS: MAIN 0x00040595 }
procedure THauptschirm.MinimizeButtonClick(Sender: TObject);
begin
  Application.Minimize;
end;

{ ADDRESS: ENGLISH 0x000405a7 }
{ ADDRESS: ERWEITERT 0x000405a7 }
{ ADDRESS: MAIN 0x000405a7 }
procedure THauptschirm.RefreshMainMapScrollbars;
begin
  if DATEN.MapOrientationSetFlag <> 0 then
    SetRoundedViewportOriginFromScrollCoordinates
  else
    SetViewportOriginFromScrollCoordinates;
  RestoreVerticalMapScrollbarBackground;
  RestoreHorizontalMapScrollbarBackground;
  case DATEN.MapFacing of
    0:
      begin
        VerticalPosition := ScrollCoordinateY;
        HorizontalPosition := ScrollCoordinateX;
      end;
    1:
      begin
        VerticalPosition := VerticalMaximum - ScrollCoordinateX;
        HorizontalPosition := ScrollCoordinateY;
      end;
    2:
      begin
        VerticalPosition := VerticalMaximum - ScrollCoordinateY;
        HorizontalPosition := HorizontalMaximum - ScrollCoordinateX;
      end;
    3:
      begin
        VerticalPosition := ScrollCoordinateX;
        HorizontalPosition := HorizontalMaximum - ScrollCoordinateY;
      end;
  end;
  DrawVerticalMapScrollbarThumb;
  DrawHorizontalMapScrollbarThumb;
end;

{ ADDRESS: ENGLISH 0x0004067c }
{ ADDRESS: ERWEITERT 0x0004067c }
{ ADDRESS: MAIN 0x0004067c }
procedure THauptschirm.RestoreMapScrollbarBackgrounds;
begin
  RestoreVerticalMapScrollbarBackground;
  RestoreHorizontalMapScrollbarBackground;
end;

{ ADDRESS: ENGLISH 0x00040697 }
{ ADDRESS: ERWEITERT 0x00040697 }
{ ADDRESS: MAIN 0x00040697 }
procedure THauptschirm.SetViewportOriginFromScrollCoordinates;
begin
  MAP.ViewportOriginY := ((ScrollCoordinateY + 1000 - ScrollCoordinateX) div 2) + 125 - 500;
  MAP.ViewportOriginX := ((ScrollCoordinateX + 1000 + ScrollCoordinateY + 1) div 2) + (-126) - 500;
  MAP.ViewportParityBias := (ScrollCoordinateX + MAP.LastMapTileIndex + ScrollCoordinateY) mod 2;
end;

{ ADDRESS: ENGLISH 0x000406f1 }
{ ADDRESS: ERWEITERT 0x000406f1 }
{ ADDRESS: MAIN 0x000406f1 }
procedure THauptschirm.SetRoundedViewportOriginFromScrollCoordinates;
begin
  MAP.ViewportOriginY := ((ScrollCoordinateY + 1000 - ScrollCoordinateX + 1) div 2) + 125 - 500;
  MAP.ViewportOriginX := ((ScrollCoordinateX + 1000 + ScrollCoordinateY + 2) div 2) + (-126) - 500;
  MAP.ViewportParityBias := (ScrollCoordinateX + MAP.LastMapTileIndex + ScrollCoordinateY) mod 2;
end;

{ ADDRESS: ENGLISH 0x0004074d }
{ ADDRESS: ERWEITERT 0x0004074d }
{ ADDRESS: MAIN 0x0004074d }
procedure THauptschirm.SetScrollCoordinatesFromViewportOrigin;
begin
  ScrollCoordinateX := LongInt(MAP.ViewportOriginXSigned) + MAP.LastMapTileIndex -
    LongInt(MAP.ViewportOriginYSigned);
  ScrollCoordinateY := LongInt(MAP.ViewportOriginXSigned) + LongInt(MAP.ViewportOriginYSigned);
end;

{ ADDRESS: ENGLISH 0x00040787 }
{ ADDRESS: ERWEITERT 0x00040787 }
{ ADDRESS: MAIN 0x00040787 }
procedure THauptschirm.RecenterMainMapViewport(MapX, MapY: Integer);
begin
  OverviewMapForm.EraseOverviewViewportOutline;
  MAP.ViewportOriginXSigned := MapX - 10;
  MAP.ViewportOriginYSigned := MapY;
  SetScrollCoordinatesFromViewportOrigin;
  RefreshMainMapScrollbars;
  DARSTELL.RenderFullMapView;
  OverviewMapForm.DrawOverviewViewportOutline;
  OverviewMapForm.MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000407dc }
{ ADDRESS: ERWEITERT 0x000407dc }
{ ADDRESS: MAIN 0x000407dc }
procedure THauptschirm.ScrollMainMapViewport(DeltaX, DeltaY: Integer);
{$IFDEF PLUS}
var
  OldX, OldY: Integer;
{$ENDIF}
begin
{$IFDEF PLUS}
  OldX := ScrollCoordinateX;
  OldY := ScrollCoordinateY;
{$ENDIF}
  ANIM.ClearToolPreviewActors;
  case DATEN.MapFacing of
    0:
      begin
        ScrollCoordinateX := ScrollCoordinateX + DeltaX;
        ScrollCoordinateY := ScrollCoordinateY + DeltaY;
        ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateX, HorizontalMinimum),
          HorizontalMaximum));
        ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateY, VerticalMinimum),
          VerticalMaximum));
        SetViewportOriginFromScrollCoordinates;
{$IFNDEF PLUS}
        DARSTELL.ScrollMapView(DeltaX, DeltaY);
{$ENDIF}
      end;
    1:
      begin
        ScrollCoordinateX := ScrollCoordinateX - DeltaY;
        ScrollCoordinateY := ScrollCoordinateY + DeltaX;
        ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateX, VerticalMinimum),
          VerticalMaximum));
        ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateY, HorizontalMinimum),
          HorizontalMaximum));
        SetViewportOriginFromScrollCoordinates;
{$IFNDEF PLUS}
        DARSTELL.ScrollMapView(-DeltaY, DeltaX);
{$ENDIF}
      end;
    2:
      begin
        ScrollCoordinateX := ScrollCoordinateX - DeltaX;
        ScrollCoordinateY := ScrollCoordinateY - DeltaY;
        ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateX, HorizontalMinimum),
          HorizontalMaximum));
        ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateY, VerticalMinimum),
          VerticalMaximum));
        SetViewportOriginFromScrollCoordinates;
{$IFNDEF PLUS}
        DARSTELL.ScrollMapView(-DeltaX, -DeltaY);
{$ENDIF}
      end;
    3:
      begin
        ScrollCoordinateX := ScrollCoordinateX + DeltaY;
        ScrollCoordinateY := ScrollCoordinateY - DeltaX;
        ScrollCoordinateX := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateX, VerticalMinimum),
          VerticalMaximum));
        ScrollCoordinateY := Integer(GFX.MinInt32(GFX.MaxInt32(ScrollCoordinateY, HorizontalMinimum),
          HorizontalMaximum));
        SetViewportOriginFromScrollCoordinates;
{$IFNDEF PLUS}
        DARSTELL.ScrollMapView(DeltaY, -DeltaX);
{$ENDIF}
      end;
  end;
{$IFDEF PLUS}
  DARSTELL.ScrollMapView(ScrollCoordinateX - OldX, ScrollCoordinateY - OldY);
{$ENDIF}
  ANIM.RenderAnimationFrame;
end;

{$IFDEF PLUS}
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
    if Track.PixelFormat = pf24bit then SizedTrack.PixelFormat := pf24bit;
    SizedTrack.Width := Width;
    SizedTrack.Height := Height;
    SourceDC := Track.Canvas.Handle;
    DestinationDC := SizedTrack.Canvas.Handle;
    SetStretchBltMode(DestinationDC, HALFTONE);
    SetBrushOrgEx(DestinationDC, 0, 0, nil);
    BitBlt(DestinationDC, 0, 0, Width, HDArrow, SourceDC, 0, 0, SRCCOPY);
    StretchBlt(DestinationDC, 0, HDArrow, Width, Height - 2 * HDArrow,
      SourceDC, 0, HDArrow, Track.Width, Track.Height - 2 * HDArrow, SRCCOPY);
    BitBlt(DestinationDC, 0, Height - HDArrow, Width, HDArrow, SourceDC, 0, Track.Height - HDArrow, SRCCOPY);
    Track.Handle := SizedTrack.ReleaseHandle;
  finally
    SizedTrack.Free;
  end;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00040a55 }
{ ADDRESS: ERWEITERT 0x00040a55 }
{ ADDRESS: MAIN 0x00040a55 }
procedure THauptschirm.InitializeVerticalMapScrollbar(Left, Top, Width, Height: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  MainScreenForm.NSScrollbild.Left := Left;
  MainScreenForm.NSScrollbild.Top := Top;
  MainScreenForm.NSScrollbild.Width := Width;
  MainScreenForm.NSScrollbild.Height := Height;
{$IFDEF PLUS}
  FitVerticalTrack(Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap), Width, Height);
{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
  DestinationDC := NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0, NSScrollbild.Width, NSScrollbild.Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00040b0f }
{ ADDRESS: ERWEITERT 0x00040b0f }
{ ADDRESS: MAIN 0x00040b0f }
procedure THauptschirm.SetVerticalMapScrollbarRange(Minimum, Maximum, Position: Word);
begin
  VerticalMinimum := Minimum;
  VerticalMaximum := Maximum;
  VerticalPosition := Position;
  DrawVerticalMapScrollbarThumb;
end;

const
  ScrollArrowPixels = 16;
  ThumbTravelInset = 19;

{ ADDRESS: ENGLISH 0x00040b38 }
{ ADDRESS: ERWEITERT 0x00040b38 }
{ ADDRESS: MAIN 0x00040b38 }
function THauptschirm.VerticalMapScrollbarThumbY: LongInt;
var
  Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition: LongInt;
begin
  Minimum := VerticalMinimum;
  Maximum := VerticalMaximum;
  Position := VerticalPosition;
  ArrowSize := ScrollArrowPixels;
{$IFDEF PLUS}
  TravelExtent := NSScrollbild.Picture.Height - HDInset + ArrowSize;
{$ELSE}
  TravelExtent := NSScrollbild.Height - ScrollArrowPixels - ThumbTravelInset;
{$ENDIF}
  ThumbPosition := ((Position - Minimum) * (TravelExtent - ArrowSize) +
      (Maximum - Minimum) * ArrowSize) div (Maximum - Minimum);
  VerticalMapScrollbarThumbY := ThumbPosition;
end;

{ ADDRESS: ENGLISH 0x00040bf4 }
{ ADDRESS: ERWEITERT 0x00040bf4 }
{ ADDRESS: MAIN 0x00040bf4 }
procedure THauptschirm.DrawVerticalMapScrollbarThumb;
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
  DestinationDC := NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, Integer(VerticalMapScrollbarThumbY), 16, 20, SourceDC, 0, 16, SRCAND);
  WinProcs.BitBlt(DestinationDC, 0, Integer(VerticalMapScrollbarThumbY), 16, 20, SourceDC, 16, 16, SRCINVERT);
  NSScrollbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00040c8b }
{ ADDRESS: ERWEITERT 0x00040c8b }
{ ADDRESS: MAIN 0x00040c8b }
procedure THauptschirm.RestoreVerticalMapScrollbarBackground;
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
  DestinationDC := NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, Integer(VerticalMapScrollbarThumbY), 16, 20,
    SourceDC, 0, Integer(VerticalMapScrollbarThumbY), SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00040cf7 }
{ ADDRESS: ERWEITERT 0x00040cf7 }
{ ADDRESS: MAIN 0x00040cf7 }
procedure THauptschirm.StepVerticalMapScrollbar(Delta: Integer);
var
  NewPosition, ScrollDelta: Integer;
begin
  NewPosition := VerticalPosition + Delta;
  if NewPosition < VerticalMinimum then
    NewPosition := VerticalMinimum
  else if NewPosition > VerticalMaximum then
    NewPosition := VerticalMaximum;
  ScrollDelta := NewPosition - VerticalPosition;
{$IFDEF PLUS}
  if ScrollDelta = 0 then Exit;
{$ENDIF}
  RestoreVerticalMapScrollbarBackground;
  VerticalPosition := NewPosition;
  DrawVerticalMapScrollbarThumb;
  OverviewMapForm.EraseOverviewViewportOutline;
  ScrollMainMapViewport(0, ScrollDelta);
  OverviewMapForm.DrawOverviewViewportOutline;
  OverviewMapForm.MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00040d92 }
{ ADDRESS: ERWEITERT 0x00040d92 }
{ ADDRESS: MAIN 0x00040d92 }
procedure THauptschirm.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Shift = [ssLeft] then
    if Y {$IFDEF PLUS}<{$ELSE}<={$ENDIF} 16 then
    begin
      SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).Canvas.Handle;
      DestinationDC := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      UpArrowPressed := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(-1);
      MainScreenForm.AnimationsTimer.Tag := 1;
    end
    else if NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16 <= Y then
    begin
      SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).Canvas.Handle;
      DestinationDC := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, 0, NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16, 16, 16,
        SourceDC, 0, 0, SRCCOPY);
      DownArrowPressed := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(1);
      MainScreenForm.AnimationsTimer.Tag := 4;
    end
    else if LongInt(Y) < VerticalMapScrollbarThumbY then
    begin
      StepVerticalMapScrollbar(-16);
      MainScreenForm.AnimationsTimer.Tag := 2;
    end
    else if LongInt(Y) > VerticalMapScrollbarThumbY +
      {$IFDEF PLUS}HDThumb - 1{$ELSE}15{$ENDIF} then
    begin
      StepVerticalMapScrollbar(16);
      MainScreenForm.AnimationsTimer.Tag := 3;
    end
    else
    begin
      VerticalThumbGrabOffset := LongInt(Y) - VerticalMapScrollbarThumbY;
      VerticalThumbDragging := 1;
      PreviousThumbOffset := Y - VerticalThumbGrabOffset;
    end;
end;

{ ADDRESS: ENGLISH 0x00040fa2 }
{ ADDRESS: ERWEITERT 0x00040fa2 }
{ ADDRESS: MAIN 0x00040fa2 }
procedure THauptschirm.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbOffset: LongInt;
begin
{$IFDEF PLUS}
  if (ssLeft in Shift) and (VerticalThumbDragging <> 0) then
    StepVerticalMapScrollbar(HDDragDelta(Y - VerticalThumbGrabOffset, NSScrollbild.Picture.Height,
      VerticalMinimum, VerticalMaximum, VerticalPosition));
{$ELSE}
  if (ssLeft in Shift) and (VerticalThumbDragging <> 0) and (Y > 16) and (NSScrollbild.Height - 16 > Y) then
  begin
    ThumbOffset := Y - VerticalThumbGrabOffset;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > NSScrollbild.Height - 14 then
      ThumbOffset := NSScrollbild.Height - 14;
    StepVerticalMapScrollbar(Integer(((ThumbOffset - PreviousThumbOffset) * LongInt(VerticalMaximum - VerticalMinimum) +
        LongInt((NSScrollbild.Height - 47) div 2)) div LongInt(NSScrollbild.Height - 48)));
    PreviousThumbOffset := ThumbOffset;
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000410b6 }
{ ADDRESS: ERWEITERT 0x000410b6 }
{ ADDRESS: MAIN 0x000410b6 }
procedure THauptschirm.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if DownArrowPressed <> 0 then
  begin
    SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
    DestinationDC := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16, 16, 16,
      SourceDC, 0, NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16, SRCCOPY);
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
  MainScreenForm.AnimationsTimer.Tag := 0;
end;

{ ADDRESS: ENGLISH 0x000411dd }
{ ADDRESS: ERWEITERT 0x000411dd }
{ ADDRESS: MAIN 0x000411dd }
procedure THauptschirm.InitializeHorizontalMapScrollbar(Left, Top, Width, Height: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  MainScreenForm.WOScrollbild.Left := Left;
  MainScreenForm.WOScrollbild.Top := Top;
  MainScreenForm.WOScrollbild.Width := Width;
  MainScreenForm.WOScrollbild.Height := Height;
{$IFDEF PLUS}
  FitStrip(Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap), Width, HDArrow, HDArrow);
{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
  DestinationDC := WOScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0, WOScrollbild.Width, WOScrollbild.Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00041297 }
{ ADDRESS: ERWEITERT 0x00041297 }
{ ADDRESS: MAIN 0x00041297 }
procedure THauptschirm.SetHorizontalMapScrollbarRange(Minimum, Maximum, Position: Word);
begin
  HorizontalMinimum := Minimum;
  HorizontalMaximum := Maximum;
  HorizontalPosition := Position;
  DrawHorizontalMapScrollbarThumb;
end;

{ ADDRESS: ENGLISH 0x000412c0 }
{ ADDRESS: ERWEITERT 0x000412c0 }
{ ADDRESS: MAIN 0x000412c0 }
function THauptschirm.HorizontalMapScrollbarThumbX: LongInt;
var
  Minimum, Maximum, Position, ArrowSize, TravelExtent, ThumbPosition: LongInt;
begin
  Minimum := HorizontalMinimum;
  Maximum := HorizontalMaximum;
  Position := HorizontalPosition;
  ArrowSize := ScrollArrowPixels;
{$IFDEF PLUS}
  TravelExtent := WOScrollbild.Picture.Width - HDInset + ArrowSize;
{$ELSE}
  TravelExtent := WOScrollbild.Width - ScrollArrowPixels - ThumbTravelInset;
{$ENDIF}
  ThumbPosition := ((Position - Minimum) * (TravelExtent - ArrowSize) +
      (Maximum - Minimum) * ArrowSize) div (Maximum - Minimum);
  HorizontalMapScrollbarThumbX := ThumbPosition;
end;

{ ADDRESS: ENGLISH 0x0004137c }
{ ADDRESS: ERWEITERT 0x0004137c }
{ ADDRESS: MAIN 0x0004137c }
procedure THauptschirm.DrawHorizontalMapScrollbarThumb;
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
  DestinationDC := WOScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Integer(HorizontalMapScrollbarThumbX), 0, 20, 16, SourceDC, 0, 0, SRCAND);
  WinProcs.BitBlt(DestinationDC, Integer(HorizontalMapScrollbarThumbX), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
  WOScrollbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00041413 }
{ ADDRESS: ERWEITERT 0x00041413 }
{ ADDRESS: MAIN 0x00041413 }
procedure THauptschirm.RestoreHorizontalMapScrollbarBackground;
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
  DestinationDC := WOScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Integer(HorizontalMapScrollbarThumbX), 0, 20, 16,
    SourceDC, Integer(HorizontalMapScrollbarThumbX), 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x0004147f }
{ ADDRESS: ERWEITERT 0x0004147f }
{ ADDRESS: MAIN 0x0004147f }
procedure THauptschirm.StepHorizontalMapScrollbar(Delta: Integer);
var
  NewPosition, ScrollDelta: Integer;
begin
  NewPosition := HorizontalPosition + Delta;
  if NewPosition < HorizontalMinimum then
    NewPosition := HorizontalMinimum
  else if NewPosition > HorizontalMaximum then
    NewPosition := HorizontalMaximum;
  ScrollDelta := NewPosition - HorizontalPosition;
{$IFDEF PLUS}
  if ScrollDelta = 0 then Exit;
{$ENDIF}
  RestoreHorizontalMapScrollbarBackground;
  HorizontalPosition := NewPosition;
  DrawHorizontalMapScrollbarThumb;
  OverviewMapForm.EraseOverviewViewportOutline;
  ScrollMainMapViewport(ScrollDelta, 0);
  OverviewMapForm.DrawOverviewViewportOutline;
  OverviewMapForm.MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x0004151a }
{ ADDRESS: ERWEITERT 0x0004151a }
{ ADDRESS: MAIN 0x0004151a }
procedure THauptschirm.WOScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Shift = [ssLeft] then
    if X {$IFDEF PLUS}<{$ELSE}<={$ENDIF} 16 then
    begin
      SourceDC := Graphics.TBitmap(MAP.LeftScrollPressedBitmap).Canvas.Handle;
      DestinationDC := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      LeftArrowPressed := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(-1);
      MainScreenForm.AnimationsTimer.Tag := 5;
    end
    else if WOScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Width - 16 <= X then
    begin
      SourceDC := Graphics.TBitmap(MAP.RightScrollPressedBitmap).Canvas.Handle;
      DestinationDC := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(DestinationDC, WOScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Width - 16, 0,
        16, 16, SourceDC, 0, 0, SRCCOPY);
      RightArrowPressed := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(1);
      MainScreenForm.AnimationsTimer.Tag := 8;
    end
    else if LongInt(X) < HorizontalMapScrollbarThumbX then
    begin
      StepHorizontalMapScrollbar(-18);
      MainScreenForm.AnimationsTimer.Tag := 6;
    end
    else if LongInt(X) > HorizontalMapScrollbarThumbX +
      {$IFDEF PLUS}HDThumb - 1{$ELSE}15{$ENDIF} then
    begin
      StepHorizontalMapScrollbar(18);
      MainScreenForm.AnimationsTimer.Tag := 7;
    end
    else
    begin
      HorizontalThumbGrabOffset := LongInt(X) - HorizontalMapScrollbarThumbX;
      HorizontalThumbDragging := 1;
      PreviousThumbOffset := X - HorizontalThumbGrabOffset;
    end;
end;

{ ADDRESS: ENGLISH 0x0004172a }
{ ADDRESS: ERWEITERT 0x0004172a }
{ ADDRESS: MAIN 0x0004172a }
procedure THauptschirm.WOScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbOffset: Integer;
  UnusedFrameWord: Word;
begin
{$IFDEF PLUS}
  if (ssLeft in Shift) and (HorizontalThumbDragging <> 0) then
    StepHorizontalMapScrollbar(HDDragDelta(X - HorizontalThumbGrabOffset, WOScrollbild.Picture.Width,
      HorizontalMinimum, HorizontalMaximum, HorizontalPosition));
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
        LongInt((WOScrollbild.Width - 47) div 2)) div LongInt(WOScrollbild.Width - 48)));
    PreviousThumbOffset := ThumbOffset;
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0004181f }
{ ADDRESS: ERWEITERT 0x0004181f }
{ ADDRESS: MAIN 0x0004181f }
procedure THauptschirm.WOScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if RightArrowPressed <> 0 then
  begin
    SourceDC := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
    DestinationDC := WOScrollbild.Canvas.Handle;
{$IFDEF PLUS}
    WinProcs.BitBlt(DestinationDC, WOScrollbild.Picture.Width - 16, 0, 16, 16,
      SourceDC, WOScrollbild.Picture.Width - 16, 0, SRCCOPY);
{$ELSE}
    WinProcs.BitBlt(DestinationDC, WOScrollbild.Width - 16, 0, 16, 16,
      SourceDC, WOScrollbild.Width - 16, 0, SRCCOPY);
{$ENDIF}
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
  MainScreenForm.AnimationsTimer.Tag := 0;
end;

{ ADDRESS: ENGLISH 0x00041946 }
{ ADDRESS: ERWEITERT 0x00041946 }
{ ADDRESS: MAIN 0x00041946 }
procedure THauptschirm.ButtonImageClick(Sender: TObject);
begin
  HandleModeButtonClick;
end;

{ ADDRESS: ENGLISH 0x00041952 }
{ ADDRESS: ERWEITERT 0x00041952 }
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
  MAPCURS.ClearMouseHistoryHold;
end;

{ ADDRESS: ENGLISH 0x00041984 }
{ ADDRESS: ERWEITERT 0x00041984 }
{ ADDRESS: MAIN 0x00041984 }
procedure THauptschirm.HauptbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint;
begin
{$IFDEF PLUS}
  LANCHAT.CloseChat;
{$ENDIF}
  if Shift = [] then
    HasPointerShiftState := 0
  else
    HasPointerShiftState := 1;
{$IFDEF PLUS}
  MAP.PointerInput.MouseX := X div MapScale;
  MAP.PointerInput.MouseY := Y div MapScale;
{$ELSE}
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
{$ENDIF}
  if Shift = [ssLeft] then
  begin
{$IFDEF PLUS}
    if LANPLAY.IsGuest then LANCMD.QueueMapTool
    else if LanMatch then LANGAME.ShareAction(MAPTOOLS.ApplySelectedMapTool)
    else
{$ENDIF}
    ApplySelectedMapTool;
    case MAP.ActiveMapToolMode of
      MapToolConstructionLine: BeginConstructionLineDrag;
      MapToolPointer:
        begin
          MAP.WindowUiState.InfoBoxLatched := 0;
          ShowInfoBoxAtCursor;
        end;
    end;
  end
  else if Shift = [ssLeft, ssDouble] then
    { kept: a one-label case; an if test changes the generated code. }
    case MAP.ActiveMapToolMode of
      MapToolPointer:
        begin
          MAP.WindowUiState.InfoBoxLatched := 1;
          ShowInfoBoxAtCursor;
        end;
    end
  else if Shift = [ssRight] then
  begin
    MapPanAnchor.X := MainScreenForm.Left + Hauptbild.Left + Hauptbild.Width div 2;
    MapPanAnchor.Y := MainScreenForm.Top + Hauptbild.Top + Hauptbild.Height div 2;
    WinProcs.GetCursorPos(CursorPos);
    OverviewMapForm.EraseOverviewViewportOutline;
{$IFDEF PLUS}
    ScrollMainMapViewport(Round((CursorPos.X - MapPanAnchor.X) / (32 * MapScale)),
      Round((CursorPos.Y - MapPanAnchor.Y) / (16 * MapScale)));
{$ELSE}
    ScrollMainMapViewport((-MapPanAnchor.X + CursorPos.X) div 32,
      (-MapPanAnchor.Y + CursorPos.Y) div 18);
{$ENDIF}
    OverviewMapForm.DrawOverviewViewportOutline;
    OverviewMapForm.MapBild.Refresh;
    RefreshMainMapScrollbars;
  end
  else
    Hauptbild.Cursor := crDefault;
end;

{ ADDRESS: ENGLISH 0x00041ae6 }
{ ADDRESS: ERWEITERT 0x00041ae6 }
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
{$IFDEF PLUS}
  MAP.PointerInput.MouseX := X div MapScale;
  MAP.PointerInput.MouseY := Y div MapScale;
{$ELSE}
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
{$ENDIF}
  MAPCURS.ClearMouseHistoryHold;
{$IFDEF PLUS}
  if LanMatch then LANCURS.ShareCursor(Hauptbild);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00041b31 }
{ ADDRESS: ERWEITERT 0x00041b31 }
{ ADDRESS: MAIN 0x00041b31 }
procedure THauptschirm.HauptbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [] then
    HasPointerShiftState := 0
  else
    HasPointerShiftState := 1;
  Hauptbild.Cursor := crDefault;
{$IFDEF PLUS}
  if (MapScale > 1) and (MAP.ActiveMapToolMode = MapToolConstructionLine) and (Button = mbLeft) and
    (MAP.DragPreviewActiveFlag <> 0) then
    MAPCURS.ReadCursorMapCell(MAP.DragPreviewEnd);
{$ENDIF}
  case MAP.ActiveMapToolMode of
    MapToolConstructionLine: if Button = mbLeft then
{$IFDEF PLUS}
          if LANPLAY.IsGuest then LANCMD.QueueConstructionLine
          else if LanMatch then LANGAME.ShareAction(PlaceSelectedConstructionLine)
          else
{$ENDIF}
          PlaceSelectedConstructionLine;
    MAP.MapToolPointer: if MAP.WindowUiState.InfoBoxLatched = 0 then HideMainInfoBox;
  end;
end;

{ ADDRESS: ENGLISH 0x00041b8e }
{ ADDRESS: ERWEITERT 0x00041b8e }
{ ADDRESS: MAIN 0x00041b8e }
procedure THauptschirm.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  TitleDoubleClick := Byte(ssDouble in Shift);
  WinProcs.GetCursorPos(DragOffset);
  DragOffset.X := DragOffset.X - MainScreenForm.Left;
  DragOffset.Y := DragOffset.Y - MainScreenForm.Top;
{$IFDEF PLUS}
  MainScreenForm.ClientHeight := 16 * UIScale;
{$ELSE}
  MainScreenForm.ClientHeight := 16;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00041bd9 }
{ ADDRESS: ERWEITERT 0x00041bd9 }
{ ADDRESS: MAIN 0x00041bd9 }
procedure THauptschirm.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
begin
  if ssLeft in Shift then
  begin
    WinProcs.GetCursorPos(CursorPos);
    MainScreenForm.Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - MainScreenForm.Width),
      GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
    MainScreenForm.Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - MainScreenForm.Height),
      GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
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

{ ADDRESS: ENGLISH 0x00041c58 }
{ ADDRESS: ERWEITERT 0x00041c58 }
{ ADDRESS: MAIN 0x00041c58 }
procedure THauptschirm.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if TitleDoubleClick = 0 then
    MainScreenForm.ClientHeight := MainControlLayoutRows[WindowRow].Height;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00041c79 }
{ ADDRESS: ERWEITERT 0x00041c79 }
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

{$IFDEF PLUS}
function ViewportInset(Delta, PairSize: Integer): Integer;
begin
  if Delta < 0 then
    ViewportInset := -((PairSize div 2 - 1 - Delta) div PairSize) * 2
  else
    ViewportInset := ((Delta + PairSize div 2) div PairSize) * 2;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00041ce9 }
{ ADDRESS: ERWEITERT 0x00041ce9 }
{ ADDRESS: MAIN 0x00041ce9 }
procedure THauptschirm.ApplyMainWindowLayout;
{$IFDEF PLUS}
var
  W, H, MapPixelWidth, MapPixelHeight: Integer;
{$ENDIF}
begin
{$IFDEF PLUS}
  W := PLUSVIEW.WindowWidth;
  H := PLUSVIEW.WindowHeight;
  MapPixelWidth := W - 16 * UIScale;
  MapPixelHeight := H - 75 * UIScale;
  HDMapWidth := (MapPixelWidth + MapScale - 1) div MapScale;
  HDMapHeight := (MapPixelHeight + MapScale - 1) div MapScale;
  HDLastColumn := (HDMapWidth - 1) div 32;
  HDColumnInset := ViewportInset(HDMapWidth - MAP.DefaultMapViewportWidth, 128);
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
  LayBoard(Self, Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap),
    MainControlLayoutRows[ButtonImageRow].Left, MainControlLayoutRows[ButtonImageRow].Top, W);
{$ENDIF}
  Width := MainControlLayoutRows[WindowRow].Width;
{$IFDEF PLUS}
  Left := (Integer(MAP.DisplayWidth) - W) div 2;
  Top := (Integer(MAP.DisplayHeight) - H) div 2;
{$ELSE}
  Left := Integer(MAP.DisplayWidth) div 2 - MainControlLayoutRows[WindowRow].Width div 2;
  Top := Integer(MAP.DisplayHeight) div 2 - MainControlLayoutRows[WindowRow].Height div 2;
{$ENDIF}
  ApplyMainControlLayoutRow(MainScreenForm.Ueberschriftbild, HeadingImageRow);
  ApplyMainControlLayoutRow(MainScreenForm.InfoImage, InfoStripRow);
  ApplyMainControlLayoutRow(MainScreenForm.ButtonImage, ButtonImageRow);
  ApplyMainControlLayoutRow(MainScreenForm.Hauptbild, MainMapImageRow);
{$IFDEF PLUS}
  try
    BindMapImage(Hauptbild);
    MAPRENDER.BindMainMap(Hauptbild, HDMapWidth, HDMapHeight, MapScale);
    if MAPRENDER.MapReady then
    begin
      MAP.MainMapCanvasHandle := MAPRENDER.BackingDC;
      with Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap) do
      begin
        PixelFormat := pf24bit;
        Width := 1;
        Height := 1;
        MAP.SharedBitmapSlots.BackgroundCanvasDC := Canvas.Handle;
      end;
    end;
  except
    MAPRENDER.ReleaseMainMap;
  end;
  if not MAPRENDER.MapReady then
  begin
    MessageBox(0, 'Windows could not allocate the map bitmaps. Try a smaller /size.', 'Holiday Island Plus', MB_OK);
    Halt(1);
  end;
{$ENDIF}
  InitializeVerticalMapScrollbar(MainControlLayoutRows[VerticalScrollbarRow].Left,
    MainControlLayoutRows[VerticalScrollbarRow].Top,
    MainControlLayoutRows[VerticalScrollbarRow].Width,
    MainControlLayoutRows[VerticalScrollbarRow].Height);
  ApplyMainControlLayoutRow(MainScreenForm.Statusimage, StatusStripRow);
  InitializeHorizontalMapScrollbar(MainControlLayoutRows[HorizontalScrollbarRow].Left,
    MainControlLayoutRows[HorizontalScrollbarRow].Top,
    MainControlLayoutRows[HorizontalScrollbarRow].Width,
    MainControlLayoutRows[HorizontalScrollbarRow].Height);
  ApplyMainControlLayoutRow(MainScreenForm.eckimage, CompassButtonRow);
end;

{ ADDRESS: ENGLISH 0x00041df3 }
{ ADDRESS: ERWEITERT 0x00041df3 }
{ ADDRESS: MAIN 0x00041df3 }
procedure THauptschirm.RestoreMainWindowImageStrips;
begin
{$IFDEF PLUS}
  FitStrip(Graphics.TBitmap(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap), InfoImage.Width, 128, 128);
{$ENDIF}
  GFX.RestoreInfoImageStrip(0, InfoImage.Width);
  GFX.RestoreStatusImageStrip(0, Statusimage.Width);
  Ueberschriftbild.Picture.LoadFromFile(MAP.BitmapDirectory + 'menulei3.bmp');
{$IFDEF WIN32}
  Ueberschriftbild.Picture.Bitmap.PixelFormat := pf24bit;
{$ENDIF}
{$IFDEF PLUS}
  with Ueberschriftbild do FitStrip(Graphics.TBitmap(Picture.Graphic), Width, 84, 84);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00041e4f }
{ ADDRESS: ERWEITERT 0x00041e4f }
{ ADDRESS: MAIN 0x00041e4f }
procedure THauptschirm.DrawMainWindowHeading;
begin
  GFX.DrawBitmapText(MainScreenForm.Ueberschriftbild, GFX.FontTitle, 0, 1,
    MainControlLayoutRows[HeadingImageRow].Width, 1, TextAlignCenter,
    {$IFDEF PLUS}Application.Title{$ELSE}
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionMainHeading]{$ENDIF});
end;

{ ADDRESS: ENGLISH 0x00041e9b }
{ ADDRESS: ERWEITERT 0x00041e9b }
{ ADDRESS: MAIN 0x00041e9b }
procedure THauptschirm.AnimationsTimerTimer(Sender: TObject);
type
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
{$IFDEF PLUS}
  TickStarted: Extended;
  GuestHasTick: Boolean;
{$ENDIF}
begin
{$IFDEF PLUS}
  if not LanGuest and LanSimulationPaused then Exit;
  if LanGuest and not LANPLAY.GuestTickDue then Exit;
  GuestHasTick := LanGuest;
  TickStarted := Milliseconds;
  BeginTick;
{$ENDIF}
  DATEN.EnableGameWindowsIfUnblocked;
  if StatusTicks > 0 then
  begin
    Dec(StatusTicks);
    if StatusTicks = 0 then GFX.DrawStatusText(' ');
  end;
  if DATEN.GameFeatureFlags[DATEN.FeatureContextHints] <> 0 then
  begin
    Found := False;
    with GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr) do
      if (Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and
        Enabled and (GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).FinanceTitleDoubleClick = 0) then
      begin
        WinProcs.GetCursorPos(CursorPos);
        for FinanceItem := 9 to 14 do
          if HitTestFinanceItem(
            {$IFDEF PLUS}({$ENDIF}CursorPos.X - (MenuImage.Left + Left){$IFDEF PLUS}) div UIScale{$ENDIF},
            {$IFDEF PLUS}({$ENDIF}CursorPos.Y - (Top + MenuImage.Top){$IFDEF PLUS}) div UIScale{$ENDIF},
            FinanceItem) <> 0 then
          begin
            HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
              Integer(FinanceItemBounds^[FinanceItem].Left){$IFDEF PLUS} * UIScale{$ENDIF} + MenuImage.Left + Left,
              Integer(FinanceItemBounds^[FinanceItem].Bottom){$IFDEF PLUS} * UIScale{$ENDIF} + Top + MenuImage.Top,
              Hints.Money[FinanceItem]);
            SetFocus;
            Found := True;
            Break;
          end;
      end;
    with OverviewMapForm do
      if (Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and
        Enabled and (OverviewMapForm.HeadingDoubleClick = 0) then
      begin
        WinProcs.GetCursorPos(CursorPos);
        for OverviewItem := UEMAP2.OverviewCtrlLayerOwnership to UEMAP2.OverviewCtrlLayerTileRatings do
          if HitTestOverviewControl(
            {$IFDEF PLUS}({$ENDIF}CursorPos.X - (Menubild.Left + Left){$IFDEF PLUS}) div UIScale{$ENDIF},
            {$IFDEF PLUS}({$ENDIF}CursorPos.Y - (Top + Menubild.Top){$IFDEF PLUS}) div UIScale{$ENDIF},
            OverviewItem) <> 0 then
          begin
            HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
              Integer(LayoutControlBounds^[LayoutIndex, OverviewItem].Left){$IFDEF PLUS} * UIScale{$ENDIF} +
                 Menubild.Left + Left,
              Integer(LayoutControlBounds^[LayoutIndex, OverviewItem].Bottom){$IFDEF PLUS} * UIScale{$ENDIF} +
                 Top + Menubild.Top,
              Hints.Overview[OverviewItem]);
            SetFocus;
            Found := True;
            Break;
          end;
      end;
    if (Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and Enabled and
      (TitleDoubleClick = 0) then
    begin
      WinProcs.GetCursorPos(CursorPos);
      { 34 and 59: top and bottom of the ButtonImageRow strip in MainControlLayoutRows. }
{$IFDEF PLUS}
      if (CursorPos.Y >= Top + ButtonImage.Top) and (CursorPos.Y < Top + Hauptbild.Top) and
        (CursorPos.X >= Left + ButtonImage.Left) and (CursorPos.X < Left + ButtonImage.Left + ButtonImage.Width) then
{$ELSE}
      if (Top + 34 <= CursorPos.Y) and (Top + 59 >= CursorPos.Y) and
        (CursorPos.X >= Left) and (Left + Width >= CursorPos.X) then
{$ENDIF}
      begin
        MainMenuItem := MAPCURS.GetMainMenuItemUnderCursor;
        if MainMenuItem <> MAPCURS.NoMainMenuItem then
        begin
          HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).ShowContextHint(
{$IFDEF PLUS}
            DATEN.ModeBarGeometry.Bounds[MainMenuItem].Left * UIScale + Left + ButtonImage.Left,
            Top + Hauptbild.Top,
{$ELSE}
            DATEN.ModeBarGeometry.Bounds[MainMenuItem].Left + Left, Top + 59,
{$ENDIF}
            Hints.Main[MainMenuItem]);
          SetFocus;
          Found := True;
        end;
      end;
    end;
    if not Found then
      HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).CollapseControlHeight;
  end;
{$IFDEF PLUS}
  if not LanGuest and (LanMatch or (DATEN.NewsAudioAndPauseFlags[DATEN.GamePausedForNewsFlag] = 0)) then
{$ELSE}
  if (DATEN.NewsAudioAndPauseFlags[DATEN.GamePausedForNewsFlag] = 0)
    {$IFDEF ERWEITERT}or not TControl(MAP.MonitorFormPtr).Visible{$ENDIF} then
{$ENDIF}
  begin
    Inc(AccountingTicks);
    Inc(CalendarTicks);
    case CalendarTicks of
      1: AdvanceTimedEvents;
      2: SOUND.AdvanceSabotageAndBuildingEvents;
      3, 5: {$IFDEF PLUS}if LanMatch then LANWORLD.GrowPalms else {$ENDIF}DATEN.UpdatePalmTreeGrowth;
      4: ABRECHNE.UpdateLodgingNodeTouristTiles;
    end;
    if LongInt(CalendarTicks) >= DATEN.GameSpeedPeriod * 6 then
    begin
      CalendarTicks := 0;
      GFX.PCalendarState(MAP.GameCalendar)^.AdvanceDay;
      GFX.DrawRightInfoText(GFX.PCalendarState(MAP.GameCalendar)^.FormatDate);
      UpdateMidiPlayback;
    end;
    { The "* 1" is kept: dropping it changes the generated code. }
    if LongInt(AccountingTicks) >= DATEN.GameSpeedPeriod * 1 then
    begin
      AccountingTicks := 0;
      ABRECHNE.DispatchAccountingTick;
    end;
  end;
{$IFDEF PLUS}
  if not LanGuest then
{$ENDIF}
  begin
    Inc(FramePhase);
    FramePhase := FramePhase mod 30;
    WORLDOBJ.TriggerPhaseScheduledNodeEvents(FramePhase);
  end;
  case Word(MainScreenForm.AnimationsTimer.Tag) of
    0: ;
    1: StepVerticalMapScrollbar(-1);
    2: StepVerticalMapScrollbar(-16);
    3: StepVerticalMapScrollbar(16);
    4: StepVerticalMapScrollbar(1);
    5: StepHorizontalMapScrollbar(-1);
    6: StepHorizontalMapScrollbar(-18);
    7: StepHorizontalMapScrollbar(18);
    8: StepHorizontalMapScrollbar(1);
  end;
  if {$IFDEF PLUS}not LanGuest and {$ENDIF}(DATEN.TerrainEventFlags.EarthquakeActive = 1) then
  begin
    MainScreenForm.Left := LongInt(MainScreenForm.Left) + LongInt(Random(7)) - 3;
    MainScreenForm.Top := LongInt(MainScreenForm.Top) + LongInt(Random(7)) - 3;
    if AccountingTicks = 1 then SOUND.ApplyEarthquakeDamageBatch;
  end;
  if Byte(TControl(MAP.MonitorFormPtr).Visible) = 1 then UpdateNewsMonitorPlayback;
  if DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0 then
  begin
    {$IFDEF PLUS}if LanGuest then LANGAME.PlayGuestTick else {$ENDIF}EREIGN.AdvanceEventActors;
    if DATEN.ActorFrameEnabled = 1 then
    begin
      {$IFDEF PLUS}if not LanGuest then {$ENDIF}EREIGN.SpawnWorldAndViewportActors;
{$IFDEF PLUS}
      { Not after this computer has drawn. }
      if not GuestHasTick then LANSOUND.EndHostTick(CalendarTicks, AnimationsTimer.Interval);
      GuestHasTick := True;
{$ENDIF}
      ANIM.CollectAndSortVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= MapToolSabotage) and (Integer(MAP.ActiveMapToolMode) >= MapToolDemolish)) or
        (MAP.ActiveMapToolMode = MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MapToolLowerTerrain) then
        EREIGN.UpdateMapToolPreview;
{$IFDEF PLUS}
      if not SmoothFrames then
      begin
{$ENDIF}
      ANIM.RenderSortedVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= MapToolSabotage) and (Integer(MAP.ActiveMapToolMode) >= MapToolDemolish)) or
        (MAP.ActiveMapToolMode = MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MapToolLowerTerrain) then
        EREIGN.RenderMapToolPreview;
      MainScreenForm.Hauptbild.Repaint;
      if ((Integer(MAP.ActiveMapToolMode) <= MapToolSabotage) and (Integer(MAP.ActiveMapToolMode) >= MapToolDemolish)) or
        (MAP.ActiveMapToolMode = MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MapToolLowerTerrain) then
        EREIGN.RestoreObjectBackgroundRects;
      EREIGN.RestoreSortedObjectBackgroundRects;
{$IFDEF PLUS}
      end;
{$ENDIF}
    end;
  end
  else
    MainScreenForm.Hauptbild.Repaint;
{$IFDEF PLUS}
  EndTick;
  MIDIPLAY.KeepMusicPlaying;
  if not GuestHasTick then LANSOUND.EndHostTick(CalendarTicks, AnimationsTimer.Interval);
  if not LanGuest and (CalendarTicks = 0) then AutoSave;
  if not SmoothFrames or (DATEN.ActorProcessingOptions.ActorUpdatesEnabled = 0) then
    CountFrame(Milliseconds - TickStarted);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000424a0 }
{ ADDRESS: ERWEITERT 0x000424ab }
{ ADDRESS: MAIN 0x000424a0 }
procedure PauseMainAnimationTimer;
begin
{$IFDEF PLUS}
  if LanGameRuns then Exit; { nothing one player opens stops the other }
{$ENDIF}
  MainScreenForm.AnimationsTimer.Enabled := False;
end;

{ ADDRESS: ENGLISH 0x000424b7 }
{ ADDRESS: ERWEITERT 0x000424c2 }
{ ADDRESS: MAIN 0x000424b7 }
procedure ResumeMainAnimationTimer;
begin
  MainScreenForm.AnimationsTimer.Enabled := True;
end;

{ ADDRESS: ENGLISH 0x00042501 }
{ ADDRESS: ERWEITERT 0x0004250c }
{ ADDRESS: MAIN 0x00042501 }
procedure THauptschirm.InitializeMainWindowControls;
const
  MainMinimizeButtonSizeCheck = 1 div Ord(SizeOf(TMainMinimizeButton) = UIBASE.ControlButtonBytes);
  MainCloseButtonSizeCheck = 1 div Ord(SizeOf(TMainCloseButton) = UIBASE.ControlButtonBytes);
  MainCompassToggleSizeCheck = 1 div Ord(SizeOf(TMainCompassToggle) = 280 + ControlExtraBytes);
begin
  HorizontalThumbDragging := 0;
  VerticalThumbDragging := 0;
  LeftArrowPressed := 0;
  RightArrowPressed := 0;
  UpArrowPressed := 0;
  DownArrowPressed := 0;
  Height := 0;
  ApplyMainWindowLayout;
  RestoreMainWindowImageStrips;
{$IFDEF PLUS}
  PrepareScaledBitmap(Ueberschriftbild);
  PrepareScaledBitmap(InfoImage);
  PrepareScaledBitmap(Statusimage);
{$ENDIF}
  DrawMainWindowHeading;
  ScrollCoordinateX := 240;
  ScrollCoordinateY := 237;
  SetViewportOriginFromScrollCoordinates;
  SetVerticalMapScrollbarRange(0, 476, ScrollCoordinateY);
  SetHorizontalMapScrollbarRange(0, 481, ScrollCoordinateX);
  RedrawModeButtons;
  CompassBitmap := Graphics.TBitmap.Create;
  PressedCompassBitmap := Graphics.TBitmap.Create;
  Graphics.TBitmap(CompassBitmap).LoadFromFile(MAP.BitmapDirectory + 'kompkn.bmp');
  Graphics.TBitmap(PressedCompassBitmap).LoadFromFile(MAP.BitmapDirectory + 'kompknpr.bmp');
  MainCompassToggle.Initialize(@CompassBitmap, @PressedCompassBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 0, 0, 16, 16);
  MainCompassToggle.Enable(eckimage);
  with CloseBild do
  begin
    Height := 16;
    Width := 16;
    Left := 0;
    Top := 0;
  end;
  with Kleinbild do
  begin
    Height := 16;
    Width := 16;
{$IFDEF PLUS}
    Left := MainControlLayoutRows[CompassButtonRow].Left;
{$ELSE}
    Left := MAP.DefaultMapViewportWidth;
{$ENDIF}
    Top := 0;
  end;
  MinimizeBitmap := Graphics.TBitmap.Create;
  PressedMinimizeBitmap := Graphics.TBitmap.Create;
  Graphics.TBitmap(MinimizeBitmap).LoadFromFile(MAP.BitmapDirectory + 'minimize.bmp');
  Graphics.TBitmap(PressedMinimizeBitmap).LoadFromFile(MAP.BitmapDirectory + 'minimizp.bmp');
  MainCloseButton.Initialize(@MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  MainCloseButton.Enable(CloseBild);
  MainMinimizeButton.Initialize(@MinimizeBitmap, @PressedMinimizeBitmap, '', GFX.FontBody, 0, 0, 16, 16);
  MainMinimizeButton.Enable(Kleinbild);
{$IFDEF PLUS}
  ScaleImage(Ueberschriftbild);
  ScaleImage(InfoImage);
  ScaleImage(ButtonImage);
  ScaleImage(Statusimage);
  ScaleImage(NSScrollbild);
  ScaleImage(WOScrollbild);
  ScaleImage(eckimage);
  ScaleImage(CloseBild);
  ScaleImage(Kleinbild);
{$ENDIF}
{$IFNDEF WIN32}
  Show;
  Repaint;
  Hauptbild.Repaint;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0004283b }
{ ADDRESS: ERWEITERT 0x00042846 }
{ ADDRESS: MAIN 0x0004283b }
procedure THauptschirm.ActivateMainWindowAfterStartup;
begin
{$IFDEF PLUS}
  TControl(MAP.BackgroundFormPtr).Hide;
  SetBounds(Left, Top, MainControlLayoutRows[WindowRow].Width, MainControlLayoutRows[WindowRow].Height);
  TControl(MAP.CompassFormPtr).Left := Left + Width - TControl(MAP.CompassFormPtr).Width;
  TControl(MAP.CompassFormPtr).Top := Top;
  TControl(MAP.BuildMenuFormPtr).Left := Left + Width - TControl(MAP.BuildMenuFormPtr).Width - 1;
  TControl(MAP.BuildMenuFormPtr).Top := Top + Hauptbild.Top;
{$ENDIF}
  DATEN.RestoreGameWindowsOnActivate := 1;
{$IFDEF WIN32}
  AnimationsTimer.Enabled := False;
{$IFNDEF PLUS}
  Height := MainControlLayoutRows[WindowRow].Height;
{$ENDIF}
  WORLDOBJ.AdjustActorBalance(0, ActiveCompany);
  GFX.DrawRightInfoText(GFX.PCalendarState(MAP.GameCalendar)^.FormatDate);
{$IFDEF PLUS}
  if LanGuest then StartLanGame;
{$ENDIF}
  Show;
  SetWindowPos(Handle, HWND_TOP, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
  SetForegroundWindow(Handle);
  AnimationsTimer.Enabled := True;
{$IFDEF PLUS}
  RestartAutoSave;
  if not LanGuest then StartLanGame;
{$ENDIF}
{$ELSE}
  AnimationsTimer.Enabled := True;
  Height := MainControlLayoutRows[WindowRow].Height;
{$ENDIF}
end;

{$IFDEF WIN32}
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

{ ADDRESS: ENGLISH 0x00042866 }
{ ADDRESS: ERWEITERT 0x00042871 }
{ ADDRESS: MAIN 0x00042866 }
procedure THauptschirm.FormShow(Sender: TObject);
{$IFNDEF WIN32}
var
  SavedTag: Pointer;
{$ENDIF}
begin
{$IFDEF WIN32}
  ProcessStartupMessages;
{$ELSE}
  SavedTag := PStartupTimerTagView(BackgroundStartup^.StartupTimer)^.Tag;
  PStartupTimerTagView(BackgroundStartup^.StartupTimer)^.Tag := nil;
  Application.ProcessMessages;
  PStartupTimerTagView(BackgroundStartup^.StartupTimer)^.Tag := SavedTag;
{$ENDIF}
  DARSTELL.RenderFullMapView;
end;

{ ADDRESS: ENGLISH 0x000428bf }
{ ADDRESS: ERWEITERT 0x000428ca }
{ ADDRESS: MAIN 0x000428bf }
procedure THauptschirm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  CompassBitmap.Free;
  PressedCompassBitmap.Free;
  MinimizeBitmap.Free;
  PressedMinimizeBitmap.Free;
  Action := caFree;
end;

{ ADDRESS: ENGLISH 0x00042909 }
{ ADDRESS: ERWEITERT 0x00042914 }
{ ADDRESS: MAIN 0x00042909 }
procedure THauptschirm.WriteMainWindowState(var Stream: file);
begin
  {$I-}
  BlockWrite(Stream, ScrollCoordinateX, 4);
  BlockWrite(Stream, HorizontalThumbGrabOffset, 2);
  BlockWrite(Stream, VerticalThumbGrabOffset, 2);
  BlockWrite(Stream, VerticalMaximum, 2);
  BlockWrite(Stream, VerticalMinimum, 2);
  BlockWrite(Stream, VerticalPosition, 2);
  BlockWrite(Stream, HorizontalMaximum, 2);
  BlockWrite(Stream, HorizontalMinimum, 2);
  BlockWrite(Stream, HorizontalPosition, 2);
  BlockWrite(Stream, PreviousThumbOffset, 4);
  BlockWrite(Stream, HorizontalThumbDragging, 1);
  BlockWrite(Stream, VerticalThumbDragging, 1);
  BlockWrite(Stream, LeftArrowPressed, 1);
  BlockWrite(Stream, RightArrowPressed, 1);
  BlockWrite(Stream, UpArrowPressed, 1);
  BlockWrite(Stream, DownArrowPressed, 1);
  BlockWrite(Stream, MapPanAnchor.Bits, 4);
  BlockWrite(Stream, AccountingTicks, 2);
  BlockWrite(Stream, CalendarTicks, 2);
  BlockWrite(Stream, TitleDoubleClick, 1);
  BlockWrite(Stream, MainCompassToggle.Selected, 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00042b1d }
{ ADDRESS: ERWEITERT 0x00042b28 }
{ ADDRESS: MAIN 0x00042b1d }
procedure THauptschirm.ReadMainWindowState(var Stream: file);
begin
  {$I-}
  BlockRead(Stream, ScrollCoordinateX, 4);
  BlockRead(Stream, HorizontalThumbGrabOffset, 2);
  BlockRead(Stream, VerticalThumbGrabOffset, 2);
  BlockRead(Stream, VerticalMaximum, 2);
  BlockRead(Stream, VerticalMinimum, 2);
  BlockRead(Stream, VerticalPosition, 2);
  BlockRead(Stream, HorizontalMaximum, 2);
  BlockRead(Stream, HorizontalMinimum, 2);
  BlockRead(Stream, HorizontalPosition, 2);
  BlockRead(Stream, PreviousThumbOffset, 4);
  BlockRead(Stream, HorizontalThumbDragging, 1);
  BlockRead(Stream, VerticalThumbDragging, 1);
  BlockRead(Stream, LeftArrowPressed, 1);
  BlockRead(Stream, RightArrowPressed, 1);
  BlockRead(Stream, UpArrowPressed, 1);
  BlockRead(Stream, DownArrowPressed, 1);
  BlockRead(Stream, MapPanAnchor.Bits, 4);
  BlockRead(Stream, AccountingTicks, 2);
  BlockRead(Stream, CalendarTicks, 2);
  BlockRead(Stream, TitleDoubleClick, 1);
  BlockRead(Stream, MainCompassToggle.Selected, 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00042e09 }
{ ADDRESS: ERWEITERT 0x00042e14 }
{ ADDRESS: MAIN 0x00042e09 }
procedure THauptschirm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  UnusedFrameWord: Word;

{$F-}
  { ADDRESS: ENGLISH 0x00042d31 }
  { ADDRESS: ERWEITERT 0x00042d3c }
  { ADDRESS: MAIN 0x00042d31 }
  procedure RotateMapAndRefreshCompass(Orientation: Byte);
  begin
    DATEN.SetMapOrientation(Orientation);
    KOMPASS.TKompassform(MAP.CompassFormPtr).RefreshCompassModeSelection;
  end;

  { ADDRESS: ENGLISH 0x00042d4c }
  { ADDRESS: ERWEITERT 0x00042d57 }
  { ADDRESS: MAIN 0x00042d4c }
  procedure ScrollMapFromKeyboard(DeltaX, DeltaY: Integer);
  begin
    if HasPointerShiftState = 0 then
    begin
      OverviewMapForm.EraseOverviewViewportOutline;
      ScrollMainMapViewport(DeltaX, DeltaY);
      OverviewMapForm.DrawOverviewViewportOutline;
      OverviewMapForm.MapBild.Refresh;
      RefreshMainMapScrollbars;
    end;
  end;

  { ADDRESS: ENGLISH 0x00042daa }
  { ADDRESS: ERWEITERT 0x00042db5 }
  { ADDRESS: MAIN 0x00042daa }
  procedure ToggleModeButtonFromKeyboard(ModeIndex: Byte);
{$IFNDEF WIN32}
  var
    SavedTag: Pointer;
{$ENDIF}
  begin
    MAP.MainMenuItemIndex := ModeIndex;
{$IFDEF WIN32}
    ProcessStartupMessages;
{$ELSE}
    SavedTag := PStartupTimerTagView(BackgroundStartup^.StartupTimer)^.Tag;
    PStartupTimerTagView(BackgroundStartup^.StartupTimer)^.Tag := nil;
    Application.ProcessMessages;
    PStartupTimerTagView(BackgroundStartup^.StartupTimer)^.Tag := SavedTag;
{$ENDIF}
    ToggleSelectedModeButton;
  end;
{$F+}

begin
{$IFDEF PLUS}
  if HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_ESCAPE, Ord('Q'):
        if ENDE.TEndeform(MAP.EndFormPtr).QuitInProgress = 0 then
          TForm(MAP.EndFormPtr).Show;
      Ord('1'), Ord('D'): ToggleModeButtonFromKeyboard(MAP.ModeButtonFileMenu);
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      Ord('2'), VK_PAUSE, Ord('P'): ToggleModeButtonFromKeyboard(MAP.ModeButtonPause);
      Ord('3'), Ord('O'): ToggleModeButtonFromKeyboard(MAP.ModeButtonOptions);
      Ord('4'), Ord('N'): ToggleModeButtonFromKeyboard(MAP.ModeButtonNewsMonitor);
      Ord('5'), Ord('G'): ToggleModeButtonFromKeyboard(MAP.ModeButtonFinances);
      Ord('6'), Ord('U'), UIBASE.VkGermanUUmlaut: ToggleModeButtonFromKeyboard(MAP.ModeButtonOverviewMap);
      Ord('7'), Ord('H'): ToggleModeButtonFromKeyboard(MAP.MapToolRaiseTerrain);
      Ord('8'), Ord('S'): ToggleModeButtonFromKeyboard(MAP.MapToolLowerTerrain);
      Ord('9'), Ord('A'): ToggleModeButtonFromKeyboard(MAP.MapToolDemolish);
      Ord('0'), Ord('Y'): ToggleModeButtonFromKeyboard(MAP.MapToolSabotage);
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      UIBASE.VkGermanSharpS, Ord('I'): ToggleModeButtonFromKeyboard(MAP.MapToolPointer);
      VK_F1: ToggleModeButtonFromKeyboard(9);
      VK_F2:
{$IFDEF EXPANDED}
        if DATEN.ScenarioIndex <> DATEN.ScenarioBedAndBreakfast then
{$ENDIF}
          ToggleModeButtonFromKeyboard(10);
      VK_F3: ToggleModeButtonFromKeyboard(11);
      VK_F4: ToggleModeButtonFromKeyboard(12);
      VK_F5: ToggleModeButtonFromKeyboard(13);
      VK_F6: ToggleModeButtonFromKeyboard(14);
      VK_F7: ToggleModeButtonFromKeyboard(15);
      VK_F8: ToggleModeButtonFromKeyboard(MAP.MapToolConstructionLine);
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
{$IFDEF PLUS}
      Ord('R'):
        if Byte(MAP.ActiveMapToolMode) in
          [MAP.MapToolFirstBuild..MAP.MapToolConstructionLine - 1,
           MAP.MapToolConstructionLine + 1..MAP.MapToolLastBuild] then
          BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).RotateSelectedBuildingChoice;
{$ENDIF}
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
      Key := MAP.KeyConsumed;
      if ENDE.TEndeform(MAP.EndFormPtr).QuitInProgress = 0 then
        TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if Shift = [ssShift, ssAlt, ssCtrl] then
    case Key of
      Ord('G'):
        begin
{$IFDEF PLUS}
          if LanMatch then Exit;
{$ENDIF}
          WORLDOBJ.AdjustActorBalance(1000000000, 1);
          DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] := 1;
        end;
{$IFNDEF EXPANDED}
      Ord('N'): AnimationsTimer.Interval := Word(GFX.MaxInt32(10, LongInt(Word(AnimationsTimer.Interval - 10))));
      Ord('M'): AnimationsTimer.Interval := Word(GFX.MinInt32(200, LongInt(Word(AnimationsTimer.Interval + 10))));
{$ENDIF}
    end;
end;

{$IFDEF PLUS}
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
  OverviewMapForm.EraseOverviewViewportOutline;
  ScrollMainMapViewport(DeltaX, DeltaY);
  OverviewMapForm.DrawOverviewViewportOutline;
  OverviewMapForm.MapBild.Refresh;
  RefreshMainMapScrollbars;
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
  Result := HandlePlusKey(Key, Shift, DeltaX, DeltaY);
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
{$ENDIF}

{ ADDRESS: ENGLISH 0x000431af }
{ ADDRESS: ERWEITERT 0x000431ba }
{ ADDRESS: MAIN 0x00043214 }
procedure THauptschirm.eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainCompassToggle.ToggleAtPoint(X, Y, eckimage) <> 0 then
    eckimage.Refresh;
end;

{ ADDRESS: ENGLISH 0x000431e7 }
{ ADDRESS: ERWEITERT 0x000431f2 }
{ ADDRESS: MAIN 0x0004324c }
procedure THauptschirm.CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainCloseButton.HandleMouseDown(X, Y, CloseBild) then
    CloseBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00043221 }
{ ADDRESS: ERWEITERT 0x0004322c }
{ ADDRESS: MAIN 0x00043286 }
procedure THauptschirm.CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainCloseButton.HandleMouseUp(X, Y, CloseBild) then
    CloseBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x0004325b }
{ ADDRESS: ERWEITERT 0x00043266 }
{ ADDRESS: MAIN 0x000432c0 }
procedure THauptschirm.KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainMinimizeButton.HandleMouseDown(X, Y, Kleinbild) then
    Kleinbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00043295 }
{ ADDRESS: ERWEITERT 0x000432a0 }
{ ADDRESS: MAIN 0x000432fa }
procedure THauptschirm.KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MainMinimizeButton.HandleMouseUp(X, Y, Kleinbild) then
    Kleinbild.Refresh;
end;
end.
