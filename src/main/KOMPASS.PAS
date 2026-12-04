unit Kompass;
{ Reconstructed scaffold, holiday.exe code segment 7 (16296 bytes).
  This is form unit for TKompassform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TKompassform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE, INFOBOXU;

type
  TCompassSouthToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassEastToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassNorthToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassWestToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassCollapseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;

procedure ReleaseCompassWindowResources(var Window);
procedure ExpandCompass(var Window);
procedure CollapseCompass(var Window);
procedure RefreshCompassModeSelection(var Compass: TCompassStateView);


type
  TKompassform = class(TForm)
    Bild: TImage;
  private
    Bitmaps: array[0..8] of Graphics.TBitmap;
    ModeButtons: array[0..3] of UIBASE.TBitmapToggle;
    CollapseButton: array[0..$115] of Byte;
    Drag: TCompassDragState;
  public
    { GFX calls this receiver helper too. }
    procedure InitializeCompass;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

{$I KOMPASS.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, WORLDOBJ, UBERMENU, SOUND, MAP;
{$ENDIF}


{ ADDRESS: MAIN 0x000729e3 }
procedure TCompassSouthToggle.Activate;
begin
  SetMapOrientation(0);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[1].ClearSelection(Pointer(Bild));
    ModeButtons[2].ClearSelection(Pointer(Bild));
    ModeButtons[3].ClearSelection(Pointer(Bild));
  end;
end;

{ ADDRESS: MAIN 0x00072a41 }
procedure TCompassEastToggle.Activate;
begin
  SetMapOrientation(3);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[0].ClearSelection(Pointer(Bild));
    ModeButtons[2].ClearSelection(Pointer(Bild));
    ModeButtons[3].ClearSelection(Pointer(Bild));
  end;
end;

{ ADDRESS: MAIN 0x00072a9f }
procedure TCompassNorthToggle.Activate;
begin
  SetMapOrientation(2);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[0].ClearSelection(Pointer(Bild));
    ModeButtons[1].ClearSelection(Pointer(Bild));
    ModeButtons[3].ClearSelection(Pointer(Bild));
  end;
end;

{ ADDRESS: MAIN 0x00072afd }
procedure TCompassWestToggle.Activate;
begin
  SetMapOrientation(1);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[0].ClearSelection(Pointer(Bild));
    ModeButtons[1].ClearSelection(Pointer(Bild));
    ModeButtons[2].ClearSelection(Pointer(Bild));
  end;
end;

{ ADDRESS: MAIN 0x00072b5b }
procedure TCompassCollapseButton.Activate;
begin
  CollapseCompass(CompassFormPtr^);
  UIBASE.PBitmapToggle(@PMainCompassControlView(MainScreenFormPtr)^.CompassToggle)
    ^.ClearSelection(Pointer(PMainCompassControlView(MainScreenFormPtr)^.CompassImage));
  TControl(PMainCompassControlView(MainScreenFormPtr)^.CompassImage).Refresh;
end;

{ ADDRESS: MAIN 0x00072c04 }
procedure TKompassform.InitializeCompass;
type
  TDirectory7 = string[247];
  PDirectory7 = ^TDirectory7;
begin
  Bitmaps[0] := Graphics.TBitmap.Create;
  Bitmaps[1] := Graphics.TBitmap.Create;
  Bitmaps[2] := Graphics.TBitmap.Create;
  Bitmaps[3] := Graphics.TBitmap.Create;
  Bitmaps[4] := Graphics.TBitmap.Create;
  Bitmaps[5] := Graphics.TBitmap.Create;
  Bitmaps[6] := Graphics.TBitmap.Create;
  Bitmaps[7] := Graphics.TBitmap.Create;
  Bitmaps[8] := Graphics.TBitmap.Create;
  Bitmaps[0].LoadFromFile(MAP.BitmapDirectory + 'komp.bmp');
  Bitmaps[1].LoadFromFile(MAP.BitmapDirectory + 'kompsu.bmp');
  Bitmaps[2].LoadFromFile(MAP.BitmapDirectory + 'kompsupr.bmp');
  Bitmaps[3].LoadFromFile(MAP.BitmapDirectory + 'kompos.bmp');
  Bitmaps[4].LoadFromFile(MAP.BitmapDirectory + 'kompospr.bmp');
  Bitmaps[5].LoadFromFile(MAP.BitmapDirectory + 'kompno.bmp');
  Bitmaps[6].LoadFromFile(MAP.BitmapDirectory + 'kompnopr.bmp');
  Bitmaps[7].LoadFromFile(MAP.BitmapDirectory + 'kompwe.bmp');
  Bitmaps[8].LoadFromFile(MAP.BitmapDirectory + 'kompwepr.bmp');
  PNativeCompassCollapseButton(@CollapseButton)^.Initialize(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '', 9, 0, 0, 16, 16);
  PNativeCompassSouthToggle(@ModeButtons[0])^.Initialize(
    @Bitmaps[1], @Bitmaps[2], '', 0, 9, 20, 53, 20, 20);
  PNativeCompassEastToggle(@ModeButtons[1])^.Initialize(
    @Bitmaps[3], @Bitmaps[4], '', 0, 9, 37, 36, 20, 20);
  PNativeCompassNorthToggle(@ModeButtons[2])^.Initialize(
    @Bitmaps[5], @Bitmaps[6], '', 0, 9, 20, 19, 20, 20);
  PNativeCompassWestToggle(@ModeButtons[3])^.Initialize(
    @Bitmaps[7], @Bitmaps[8], '', 0, 9, 3, 36, 20, 20);
  Bild.Canvas.Draw(0, 0, Bitmaps[0]);
  UIBASE.PBitmapControlCallView(@ModeButtons[0])^.Enable(Pointer(Bild));
  UIBASE.PBitmapControlCallView(@ModeButtons[1])^.Enable(Pointer(Bild));
  UIBASE.PBitmapControlCallView(@ModeButtons[2])^.Enable(Pointer(Bild));
  UIBASE.PBitmapControlCallView(@ModeButtons[3])^.Enable(Pointer(Bild));
  Height := 76;
  Width := 60;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := 0;
  Left := Integer(MAP.DisplayWidth) - Width;
  Height := 0;
  Show;
end;

{ ADDRESS: MAIN 0x000730b7 }
procedure ReleaseCompassWindowResources(var Window);
begin
  TForm(@Window).Hide;
  TKompassform(@Window).Bitmaps[0].Free;
  TKompassform(@Window).Bitmaps[1].Free;
  TKompassform(@Window).Bitmaps[2].Free;
  TKompassform(@Window).Bitmaps[3].Free;
  TKompassform(@Window).Bitmaps[4].Free;
  TKompassform(@Window).Bitmaps[5].Free;
  TKompassform(@Window).Bitmaps[6].Free;
  TKompassform(@Window).Bitmaps[7].Free;
  TKompassform(@Window).Bitmaps[8].Free;
end;

{ ADDRESS: MAIN 0x0007314f }
procedure ExpandCompass(var Window);
var View: TCompassStateView absolute Window;
begin
  UIBASE.PBitmapControlCallView(@TKompassform(@Window).CollapseButton)^.Enable(Pointer(View.Image));
  View.Buttons[0].Selected := 0;
  View.Buttons[1].Selected := 0;
  View.Buttons[2].Selected := 0;
  View.Buttons[3].Selected := 0;
  case DATEN.MapFacing of
    0: View.Buttons[0].Selected := 1;
    3: View.Buttons[1].Selected := 1;
    2: View.Buttons[2].Selected := 1;
    1: View.Buttons[3].Selected := 1;
  end;
  { Near VMT +14 redraws each button with the owning image. }
  UIBASE.PBitmapControlCallView(@View.Buttons[0])^.Draw(Pointer(View.Image));
  UIBASE.PBitmapControlCallView(@View.Buttons[1])^.Draw(Pointer(View.Image));
  UIBASE.PBitmapControlCallView(@View.Buttons[2])^.Draw(Pointer(View.Image));
  UIBASE.PBitmapControlCallView(@View.Buttons[3])^.Draw(Pointer(View.Image));
  TForm(@Window).Height := View.Image.Height;
end;

{ ADDRESS: MAIN 0x00073243 }
procedure CollapseCompass(var Window);
begin
  TForm(@Window).Height := 0;
end;

{ ADDRESS: MAIN 0x00073256 }
procedure RefreshCompassModeSelection(var Compass: TCompassStateView);
begin
  Compass.Buttons[0].Selected := 0;
  Compass.Buttons[1].Selected := 0;
  Compass.Buttons[2].Selected := 0;
  Compass.Buttons[3].Selected := 0;
  case DATEN.MapFacing of
    0: Compass.Buttons[0].Selected := 1;
    3: Compass.Buttons[1].Selected := 1;
    2: Compass.Buttons[2].Selected := 1;
    1: Compass.Buttons[3].Selected := 1;
  end;
  { Near VMT +14 redraws each button with the owning image. }
  UIBASE.PBitmapControlCallView(@Compass.Buttons[0])^.Draw(Pointer(Compass.Image));
  UIBASE.PBitmapControlCallView(@Compass.Buttons[1])^.Draw(Pointer(Compass.Image));
  UIBASE.PBitmapControlCallView(@Compass.Buttons[2])^.Draw(Pointer(Compass.Image));
  UIBASE.PBitmapControlCallView(@Compass.Buttons[3])^.Draw(Pointer(Compass.Image));
  Compass.Image.Refresh;
end;

{ ADDRESS: MAIN 0x00073329 }
procedure TKompassform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Drag.Active := 0;
  if
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[0]) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[1]) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[2]) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[3]) or
    UIBASE.PBitmapButton(@CollapseButton)^.HandleMouseDown(X, Y, Pointer(Bild)) then
    Bild.Refresh
  else
  if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
  begin
    Drag.Active := 1;
    GetCursorPos(PPoint(@Drag.OriginX)^);
    Drag.OriginX := Drag.OriginX - Left;
    Drag.OriginY := Drag.OriginY - Top;
    if Drag.Latched = 0 then
    begin
      Drag.SavedHeight := Height;
      Height := 16;
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;

end;

{ ADDRESS: MAIN 0x0007346f }
procedure TKompassform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PCompassMouseDragView = ^TCompassMouseDragView;
  TCompassMouseDragView = packed record
    Pad: array[0..$719] of Byte;
    Dragging: Byte;
    PointerOffset, ScreenCursor: TPoint;
  end;
var
  DragView: PCompassMouseDragView absolute Self;
begin
  if (DragView^.Dragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(DragView^.ScreenCursor);
    Left := MinInt32(Integer(MAP.DisplayWidth) - Width,
      MaxInt32(0, DragView^.ScreenCursor.X - DragView^.PointerOffset.X));
    Top := MinInt32(Integer(MAP.DisplayHeight) - Height,
      MaxInt32(0, DragView^.ScreenCursor.Y - DragView^.PointerOffset.Y));
  end;

end;

{ ADDRESS: MAIN 0x000734fc }
procedure TKompassform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.PBitmapButton(@CollapseButton)^.HandleMouseUp(X, Y, Pointer(Bild)) then
    Bild.Refresh
  else
  if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;

end;

{ ADDRESS: MAIN 0x00073557 }
procedure TKompassform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
end;
end.
