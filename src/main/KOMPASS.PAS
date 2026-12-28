unit Kompass;
{ Pascal reconstruction of German code segment 7 (16296 bytes).
  Role: form TKompassform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE, INFOBOXU;

type
  TCompassSouthToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TCompassEastToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TCompassNorthToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TCompassWestToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TCompassCollapseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;

type
  TKompassform = class(TForm)
    Bild: TImage;
  private
    Bitmaps: array[0..8] of Graphics.TBitmap;
    ModeButtons: array[0..3] of UIBASE.TBitmapToggle;
    CollapseButton: TCompassCollapseButton;
    Drag: UIBASE.TWindowDragState;
  public
    { GAMELOAD.InitializeGameSubsystems calls this. }
    procedure InitializeCompass;
    procedure ReleaseCompassWindowResources;
    procedure ExpandCompass;
    procedure CollapseCompass;
    procedure RefreshCompassModeSelection;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

{$I KOMPASS.INC}

implementation

uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}WinProcs, WinTypes, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, WORLDOBJ, UBERMENU, SOUND, MAP;

const
  CompassSouthButton = 0;
  CompassEastButton = 1;
  CompassNorthButton = 2;
  CompassWestButton = 3;

  FacingSouth = 0;
  FacingWest = 1;
  FacingNorth = 2;
  FacingEast = 3;

  CompassBackgroundBitmap = 0;
  CompassSouthBitmap = 1;
  CompassSouthPressedBitmap = 2;
  CompassEastBitmap = 3;
  CompassEastPressedBitmap = 4;
  CompassNorthBitmap = 5;
  CompassNorthPressedBitmap = 6;
  CompassWestBitmap = 7;
  CompassWestPressedBitmap = 8;

{ ADDRESS: ENGLISH 0x00081b62 }
{ ADDRESS: ERWEITERT 0x00081b62 }
{ ADDRESS: MAIN 0x000729e3 }
procedure TCompassSouthToggle.Activate;
begin
  SetMapOrientation(FacingSouth);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[CompassEastButton].ClearSelection(Bild);
    ModeButtons[CompassNorthButton].ClearSelection(Bild);
    ModeButtons[CompassWestButton].ClearSelection(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x00081bc0 }
{ ADDRESS: ERWEITERT 0x00081bc0 }
{ ADDRESS: MAIN 0x00072a41 }
procedure TCompassEastToggle.Activate;
begin
  SetMapOrientation(FacingEast);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[CompassSouthButton].ClearSelection(Bild);
    ModeButtons[CompassNorthButton].ClearSelection(Bild);
    ModeButtons[CompassWestButton].ClearSelection(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x00081c1e }
{ ADDRESS: ERWEITERT 0x00081c1e }
{ ADDRESS: MAIN 0x00072a9f }
procedure TCompassNorthToggle.Activate;
begin
  SetMapOrientation(FacingNorth);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[CompassSouthButton].ClearSelection(Bild);
    ModeButtons[CompassEastButton].ClearSelection(Bild);
    ModeButtons[CompassWestButton].ClearSelection(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x00081c7c }
{ ADDRESS: ERWEITERT 0x00081c7c }
{ ADDRESS: MAIN 0x00072afd }
procedure TCompassWestToggle.Activate;
begin
  SetMapOrientation(FacingWest);
  with TKompassform(CompassFormPtr) do
  begin
    ModeButtons[CompassSouthButton].ClearSelection(Bild);
    ModeButtons[CompassEastButton].ClearSelection(Bild);
    ModeButtons[CompassNorthButton].ClearSelection(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x00081cda }
{ ADDRESS: ERWEITERT 0x00081cda }
{ ADDRESS: MAIN 0x00072b5b }
procedure TCompassCollapseButton.Activate;
begin
  TKompassform(CompassFormPtr).CollapseCompass;
  SCHIRM.THauptschirm(MainScreenFormPtr).MainCompassToggle.ClearSelection(
    SCHIRM.THauptschirm(MainScreenFormPtr).eckimage);
  SCHIRM.THauptschirm(MainScreenFormPtr).eckimage.Refresh;
end;

{ ADDRESS: ENGLISH 0x00081d83 }
{ ADDRESS: ERWEITERT 0x00081d83 }
{ ADDRESS: MAIN 0x00072c04 }
procedure TKompassform.InitializeCompass;
const
  CompassCollapseButtonSizeCheck = 1 div Ord(SizeOf(TCompassCollapseButton) = UIBASE.ControlButtonBytes);
begin
  Bitmaps[CompassBackgroundBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassSouthBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassSouthPressedBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassEastBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassEastPressedBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassNorthBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassNorthPressedBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassWestBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassWestPressedBitmap] := Graphics.TBitmap.Create;
  Bitmaps[CompassBackgroundBitmap].LoadFromFile(MAP.BitmapDirectory + 'komp.bmp');
  Bitmaps[CompassSouthBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompsu.bmp');
  Bitmaps[CompassSouthPressedBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompsupr.bmp');
  Bitmaps[CompassEastBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompos.bmp');
  Bitmaps[CompassEastPressedBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompospr.bmp');
  Bitmaps[CompassNorthBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompno.bmp');
  Bitmaps[CompassNorthPressedBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompnopr.bmp');
  Bitmaps[CompassWestBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompwe.bmp');
  Bitmaps[CompassWestPressedBitmap].LoadFromFile(MAP.BitmapDirectory + 'kompwepr.bmp');
  PNativeCompassCollapseButton(@CollapseButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  PNativeCompassSouthToggle(@ModeButtons[CompassSouthButton])^.Initialize(
    @Bitmaps[CompassSouthBitmap], @Bitmaps[CompassSouthPressedBitmap], '', GFX.TextAlignLeft,
    GFX.FontBody, 20, 53, 20, 20);
  PNativeCompassEastToggle(@ModeButtons[CompassEastButton])^.Initialize(
    @Bitmaps[CompassEastBitmap], @Bitmaps[CompassEastPressedBitmap], '', GFX.TextAlignLeft,
    GFX.FontBody, 37, 36, 20, 20);
  PNativeCompassNorthToggle(@ModeButtons[CompassNorthButton])^.Initialize(
    @Bitmaps[CompassNorthBitmap], @Bitmaps[CompassNorthPressedBitmap], '', GFX.TextAlignLeft,
    GFX.FontBody, 20, 19, 20, 20);
  PNativeCompassWestToggle(@ModeButtons[CompassWestButton])^.Initialize(
    @Bitmaps[CompassWestBitmap], @Bitmaps[CompassWestPressedBitmap], '', GFX.TextAlignLeft,
    GFX.FontBody, 3, 36, 20, 20);
  Bild.Canvas.Draw(0, 0, Bitmaps[CompassBackgroundBitmap]);
  ModeButtons[CompassSouthButton].Enable(Bild);
  ModeButtons[CompassEastButton].Enable(Bild);
  ModeButtons[CompassNorthButton].Enable(Bild);
  ModeButtons[CompassWestButton].Enable(Bild);
  Height := 76;
  Width := 60;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := 0;
  Left := Integer(MAP.DisplayWidth) - Width;
{$IFDEF PLUS}
  ScalePanel(Self, Bild);
{$ENDIF}
  Height := 0;
  Show;
end;

{ ADDRESS: ENGLISH 0x00082236 }
{ ADDRESS: ERWEITERT 0x00082236 }
{ ADDRESS: MAIN 0x000730b7 }
procedure TKompassform.ReleaseCompassWindowResources;
begin
  Hide;
  Bitmaps[CompassBackgroundBitmap].Free;
  Bitmaps[CompassSouthBitmap].Free;
  Bitmaps[CompassSouthPressedBitmap].Free;
  Bitmaps[CompassEastBitmap].Free;
  Bitmaps[CompassEastPressedBitmap].Free;
  Bitmaps[CompassNorthBitmap].Free;
  Bitmaps[CompassNorthPressedBitmap].Free;
  Bitmaps[CompassWestBitmap].Free;
  Bitmaps[CompassWestPressedBitmap].Free;
end;

{ ADDRESS: ENGLISH 0x000822ce }
{ ADDRESS: ERWEITERT 0x000822ce }
{ ADDRESS: MAIN 0x0007314f }
procedure TKompassform.ExpandCompass;
begin
  CollapseButton.Enable(Bild);
  ModeButtons[CompassSouthButton].Selected := 0;
  ModeButtons[CompassEastButton].Selected := 0;
  ModeButtons[CompassNorthButton].Selected := 0;
  ModeButtons[CompassWestButton].Selected := 0;
  case DATEN.MapFacing of
    FacingSouth: ModeButtons[CompassSouthButton].Selected := 1;
    FacingEast: ModeButtons[CompassEastButton].Selected := 1;
    FacingNorth: ModeButtons[CompassNorthButton].Selected := 1;
    FacingWest: ModeButtons[CompassWestButton].Selected := 1;
  end;
  ModeButtons[CompassSouthButton].Draw(Bild);
  ModeButtons[CompassEastButton].Draw(Bild);
  ModeButtons[CompassNorthButton].Draw(Bild);
  ModeButtons[CompassWestButton].Draw(Bild);
  Height := Bild.Height;
{$IFDEF PLUS}
  RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000823c2 }
{ ADDRESS: ERWEITERT 0x000823c2 }
{ ADDRESS: MAIN 0x00073243 }
procedure TKompassform.CollapseCompass;
begin
  Height := 0;
end;

{ ADDRESS: ENGLISH 0x000823d5 }
{ ADDRESS: ERWEITERT 0x000823d5 }
{ ADDRESS: MAIN 0x00073256 }
procedure TKompassform.RefreshCompassModeSelection;
begin
  ModeButtons[CompassSouthButton].Selected := 0;
  ModeButtons[CompassEastButton].Selected := 0;
  ModeButtons[CompassNorthButton].Selected := 0;
  ModeButtons[CompassWestButton].Selected := 0;
  case DATEN.MapFacing of
    FacingSouth: ModeButtons[CompassSouthButton].Selected := 1;
    FacingEast: ModeButtons[CompassEastButton].Selected := 1;
    FacingNorth: ModeButtons[CompassNorthButton].Selected := 1;
    FacingWest: ModeButtons[CompassWestButton].Selected := 1;
  end;
  ModeButtons[CompassSouthButton].Draw(Bild);
  ModeButtons[CompassEastButton].Draw(Bild);
  ModeButtons[CompassNorthButton].Draw(Bild);
  ModeButtons[CompassWestButton].Draw(Bild);
  Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000824a8 }
{ ADDRESS: ERWEITERT 0x000824a8 }
{ ADDRESS: MAIN 0x00073329 }
procedure TKompassform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Drag.Active := 0;
  if ModeButtons[CompassSouthButton].SelectAtPoint(X, Y, Bild) or
    ModeButtons[CompassEastButton].SelectAtPoint(X, Y, Bild) or
    ModeButtons[CompassNorthButton].SelectAtPoint(X, Y, Bild) or
    ModeButtons[CompassWestButton].SelectAtPoint(X, Y, Bild) or
    CollapseButton.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh
  else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
  begin
    Drag.Active := 1;
    GetCursorPos(PPoint(@Drag.OriginX)^);
    Drag.OriginX := Drag.OriginX - Left;
    Drag.OriginY := Drag.OriginY - Top;
    if Drag.Latched = 0 then
    begin
      Drag.SavedHeight := Height;
      Height := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x000825ee }
{ ADDRESS: ERWEITERT 0x000825ee }
{ ADDRESS: MAIN 0x0007346f }
procedure TKompassform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (Drag.Active <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(PPoint(@Drag.CurrentX)^);
    Left := MinInt32(Integer(MAP.DisplayWidth) - Width, MaxInt32(0, Drag.CurrentX - Drag.OriginX));
    Top := MinInt32(Integer(MAP.DisplayHeight) - Height, MaxInt32(0, Drag.CurrentY - Drag.OriginY));
  end;
end;

{ ADDRESS: ENGLISH 0x0008267b }
{ ADDRESS: ERWEITERT 0x0008267b }
{ ADDRESS: MAIN 0x000734fc }
procedure TKompassform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CollapseButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh
  else if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;
end;

{ ADDRESS: ENGLISH 0x000826d6 }
{ ADDRESS: ERWEITERT 0x000826d6 }
{ ADDRESS: MAIN 0x00073557 }
procedure TKompassform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
end;
end.
