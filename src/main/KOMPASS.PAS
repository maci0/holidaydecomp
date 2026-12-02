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

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24, INFOBOXU;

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
procedure Proc7_3329(A0, A1, A2: Word; A3: Byte; A4, A5: Word; var A6: TObs3329);
procedure Proc7_346F(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc7_34FC(A0, A1, A2, A3, A4, A5: Word; var A6: TObs3329);
procedure Proc7_3557(A0, A1, A2, A3, A4, A5, A6: Word);


type
  TKompassform = class(TForm)
    Bild: TImage;
  private
    Bitmaps: array[0..8] of Graphics.TBitmap;
    ModeButtons: array[0..3] of SEG24.TBitmapToggle;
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

uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SEG15, UBERMENU, SOUND, MAP;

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
  SEG24.PBitmapToggle(@PSeg7(MainScreenFormPtr)^.Sub40C)^.ClearSelection(Pointer(PSeg7(MainScreenFormPtr)^.F19C));
  TControl(PSeg7(MainScreenFormPtr)^.F19C).Refresh;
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
  Bitmaps[0].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'komp.bmp');
  Bitmaps[1].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompsu.bmp');
  Bitmaps[2].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompsupr.bmp');
  Bitmaps[3].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompos.bmp');
  Bitmaps[4].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompospr.bmp');
  Bitmaps[5].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompno.bmp');
  Bitmaps[6].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompnopr.bmp');
  Bitmaps[7].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompwe.bmp');
  Bitmaps[8].LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'kompwepr.bmp');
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
  SEG24.PBitmapControlCallView(@ModeButtons[0])^.Enable(Pointer(Bild));
  SEG24.PBitmapControlCallView(@ModeButtons[1])^.Enable(Pointer(Bild));
  SEG24.PBitmapControlCallView(@ModeButtons[2])^.Enable(Pointer(Bild));
  SEG24.PBitmapControlCallView(@ModeButtons[3])^.Enable(Pointer(Bild));
  Height := 76;
  Width := 60;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := 0;
  Left := Integer(MAP.W54FC) - Width;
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
  SEG24.PBitmapControlCallView(@TKompassform(@Window).CollapseButton)^.Enable(Pointer(View.Image));
  View.Buttons[0].Selected := 0;
  View.Buttons[1].Selected := 0;
  View.Buttons[2].Selected := 0;
  View.Buttons[3].Selected := 0;
  case DATEN.Pred7c of
    0: View.Buttons[0].Selected := 1;
    3: View.Buttons[1].Selected := 1;
    2: View.Buttons[2].Selected := 1;
    1: View.Buttons[3].Selected := 1;
  end;
  { Near VMT +14 redraws each button with the owning image. }
  SEG24.PBitmapControlCallView(@View.Buttons[0])^.Draw(Pointer(View.Image));
  SEG24.PBitmapControlCallView(@View.Buttons[1])^.Draw(Pointer(View.Image));
  SEG24.PBitmapControlCallView(@View.Buttons[2])^.Draw(Pointer(View.Image));
  SEG24.PBitmapControlCallView(@View.Buttons[3])^.Draw(Pointer(View.Image));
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
  case DATEN.Pred7c of
    0: Compass.Buttons[0].Selected := 1;
    3: Compass.Buttons[1].Selected := 1;
    2: Compass.Buttons[2].Selected := 1;
    1: Compass.Buttons[3].Selected := 1;
  end;
  { Near VMT +14 redraws each button with the owning image. }
  SEG24.PBitmapControlCallView(@Compass.Buttons[0])^.Draw(Pointer(Compass.Image));
  SEG24.PBitmapControlCallView(@Compass.Buttons[1])^.Draw(Pointer(Compass.Image));
  SEG24.PBitmapControlCallView(@Compass.Buttons[2])^.Draw(Pointer(Compass.Image));
  SEG24.PBitmapControlCallView(@Compass.Buttons[3])^.Draw(Pointer(Compass.Image));
  Compass.Image.Refresh;
end;

procedure Proc7_3329(A0, A1, A2: Word; A3: Byte; A4, A5: Word; var A6: TObs3329);
begin
  A6.B71A := 0;
  if SelectBitmapToggleAtPoint(A4, A5, A6.F17C, A6.Items[0])
     or SelectBitmapToggleAtPoint(A4, A5, A6.F17C, A6.Items[1])
     or SelectBitmapToggleAtPoint(A4, A5, A6.F17C, A6.Items[2])
     or SelectBitmapToggleAtPoint(A4, A5, A6.F17C, A6.Items[3])
     or A6.Sub604.Disp^.H1C(A4, A5, A6.F17C, @A6.Sub604) then
    TControl(A6.F17C).Refresh
  else if (SmallInt(A4) >= $10) and (SmallInt(A4) <= A6.W22) and (SmallInt(A5) >= 0)
         and (SmallInt(A5) < $10) then
  begin
    A6.B71A := 1;
    INFOBOXU.Far348A(@A6.W71B);
    A6.W71B := A6.W71B - A6.W1E;
    A6.W71D := A6.W71D - A6.W20;
    if A6.B725 = 0 then
    begin
      A6.W723 := A6.W24;
      INFOBOXU.Far17E1($10, A6);
    end;
    if (A3 and $40) <> 0 then
      A6.B725 := 1
    else
      A6.B725 := 0;
  end;
end;

{ ADDRESS: MAIN 0x00073329 }
procedure TKompassform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Drag.Active := 0;
  if
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[0]) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[1]) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[2]) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[3]) or
    SEG24.PBitmapButton(@CollapseButton)^.HandleMouseDown(X, Y, Pointer(Bild)) then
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

procedure Proc7_346F;
begin
end;

{ ADDRESS: MAIN 0x0007346f }
procedure TKompassform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PDrag7 = ^TDrag7;
  TDrag7 = packed record
    Pad: array[0..$719] of Byte;
    Active: Byte;
    Origin, Current: TPoint;
  end;
var
  View: PDrag7 absolute Self;
begin
  if (View^.Active <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(View^.Current);
    Left := MinInt32(Integer(MAP.W54FC) - Width,
      MaxInt32(0, View^.Current.X - View^.Origin.X));
    Top := MinInt32(Integer(MAP.W54FE) - Height,
      MaxInt32(0, View^.Current.Y - View^.Origin.Y));
  end;

end;

procedure Proc7_34FC(A0, A1, A2, A3, A4, A5: Word; var A6: TObs3329);
begin
  if A6.Sub604.Disp^.H20(A4, A5, A6.F17C, @A6.Sub604) then
    TControl(A6.F17C).Refresh
  else if (A6.B71A <> 0) and (A6.B725 = 0) then
    INFOBOXU.Far17E1(A6.W723, A6);
end;

{ ADDRESS: MAIN 0x000734fc }
procedure TKompassform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SEG24.PBitmapButton(@CollapseButton)^.HandleMouseUp(X, Y, Pointer(Bild)) then
    Bild.Refresh
  else
  if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;

end;

procedure Proc7_3557;
begin
end;

{ ADDRESS: MAIN 0x00073557 }
procedure TKompassform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
end;
{ Synthetic CallersInit7 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
