unit Sabotage;
{ Pascal reconstruction of German code segment 5 (15943 bytes).
  Role: form TSabowin (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, AUKTION;

const
  SabotageControlBounds: array[0..14] of TAuctionRegionBounds = (
    (Left: 0; Top: 0; Right: 411; Bottom: 217),
    (Left: 16; Top: 0; Right: 411; Bottom: 16),
    (Left: 0; Top: 0; Right: 15; Bottom: 15),
    (Left: 115; Top: 46; Right: 240; Bottom: 171),
    (Left: 244; Top: 191; Right: 320; Bottom: 207),
    (Left: 244; Top: 191; Right: 320; Bottom: 207),
    (Left: 325; Top: 191; Right: 401; Bottom: 207),
    (Left: 325; Top: 191; Right: 401; Bottom: 207),
    (Left: 46; Top: 26; Right: 74; Bottom: 42),
    (Left: 46; Top: 26; Right: 74; Bottom: 42),
    (Left: 46; Top: 190; Right: 74; Bottom: 206),
    (Left: 46; Top: 190; Right: 74; Bottom: 206),
    (Left: 11; Top: 46; Right: 110; Bottom: 185),
    (Left: 115; Top: 172; Right: 239; Bottom: 186),
    (Left: 245; Top: 46; Right: 399; Bottom: 186));
  SabotageKeyboardOrder: array[0..SabotageActionCount - 1] of Byte = (0, 1, 2, 3, 4, 5, 6, 7, 8);
  SabotageRowToItem: array[0..SabotageActionCount - 1] of Byte = (0, 1, 2, 3, 4, 5, 6, 7, 8);

procedure LoadSabotageData;
procedure FreeSabotageData;

type
  TSabowin = class(TForm)
    Saboimage: TImage;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure SaboimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SaboimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure SaboimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure Schreibaufpressedbutton(ControlIndex: ShortInt; Caption: string);
    procedure Schreibaufunpressedbutton(ControlIndex: ShortInt; Caption: string);
    procedure Malbuttonunpressed(ControlIndex: ShortInt);
    procedure ErneuerFenster(ControlIndex: ShortInt);
    procedure Malbuttonpressed(ControlIndex: ShortInt);
    procedure Textefestlegen;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, SESSION, MODEBAR, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  WAVEFX, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses WinProcs, DATEN, MODEBAR, BAUMENU, SCHIRM, ENDE, MAPTOOLS, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  GELDMENU, WORLDOBJ, ANIM, SOUND, WAVEFX, BAUEN, MAP;
{$ENDIF}

const
  SabotageNoPressedControl = 0;
  SabotageWindowRegion = 0;
  SabotageTitleRegion = 1;
  SabotageCloseRegion = 2;
  SabotagePreviewRegion = 3;
  SabotageCancelRegion = 4;
  SabotageApplyRegion = 6;
  SabotageListRegion = 12;
  SabotageNameRegion = 13;
  SabotageDetailsRegion = 14;
  SabotageListRowHeight = 14;
  SabotageAllowedKindFieldWidth = 5;

var
  SabotageWindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
  SaboForm: TSabowin absolute MAP.SabotageWindowStorage;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
  SabotageActions: PSabotageListEntries absolute MAP.SabotageActionsPtr;

{$F-}
{ ADDRESS: ENGLISH 0x000601d9 }
{ ADDRESS: ERWEITERT 0x000601d9 }
{ ADDRESS: MAIN 0x00052ad7 }
function PointInSabotageControl(X, Y: Integer; ControlIndex: ShortInt): Boolean;
begin
  PointInSabotageControl := GFX.PointWithinBounds(X, Y,
    SabotageControlBounds[ControlIndex].Left,
    SabotageControlBounds[ControlIndex].Top,
    SabotageControlBounds[ControlIndex].Right,
    SabotageControlBounds[ControlIndex].Bottom);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00060226 }
{ ADDRESS: ERWEITERT 0x00060226 }
{ ADDRESS: MAIN 0x00052b24 }
procedure TSabowin.Schreibaufpressedbutton(ControlIndex: ShortInt; Caption: string);
begin
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[ControlIndex].Left + 3,
    SabotageControlBounds[ControlIndex].Top + 2,
    SabotageControlBounds[ControlIndex].Right -
      SabotageControlBounds[ControlIndex].Left{$IFDEF PLUS} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: ENGLISH 0x000602a1 }
{ ADDRESS: ERWEITERT 0x000602a1 }
{ ADDRESS: MAIN 0x00052b9f }
procedure TSabowin.Schreibaufunpressedbutton(ControlIndex: ShortInt; Caption: string);
begin
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[ControlIndex].Left + 2,
    SabotageControlBounds[ControlIndex].Top + 1,
    SabotageControlBounds[ControlIndex].Right -
      SabotageControlBounds[ControlIndex].Left{$IFDEF PLUS} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: ENGLISH 0x0006031a }
{ ADDRESS: ERWEITERT 0x0006031a }
{ ADDRESS: MAIN 0x00052c18 }
procedure TSabowin.Malbuttonunpressed(ControlIndex: ShortInt);
begin
  ErneuerFenster(ControlIndex);
  case ControlIndex of
    SabotageCancelRegion: Schreibaufunpressedbutton(ControlIndex, MAP.SharedTextPointers.SabotageCancelPtr^);
    SabotageApplyRegion: Schreibaufunpressedbutton(ControlIndex, MAP.SharedTextPointers.SabotageApplyPtr^);
  end;
end;

{ ADDRESS: ENGLISH 0x00060364 }
{ ADDRESS: ERWEITERT 0x00060364 }
{ ADDRESS: MAIN 0x00052c62 }
procedure TSabowin.Malbuttonpressed(ControlIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  case ControlIndex of
    SabotageCloseRegion: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
    SabotageCancelRegion, SabotageApplyRegion: SourceDC := SabotageWindowState.PressedButtonBitmap.Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, SabotageControlBounds[ControlIndex].Left,
    SabotageControlBounds[ControlIndex].Top,
    SabotageControlBounds[ControlIndex].Right - SabotageControlBounds[ControlIndex].Left,
    SabotageControlBounds[ControlIndex].Bottom - SabotageControlBounds[ControlIndex].Top,
    SourceDC, 0, 0, SRCCOPY);
  case ControlIndex of
    SabotageCancelRegion: Schreibaufpressedbutton(ControlIndex, MAP.SharedTextPointers.SabotageCancelPtr^);
    SabotageApplyRegion: Schreibaufpressedbutton(ControlIndex, MAP.SharedTextPointers.SabotageApplyPtr^);
  end;
end;

{ ADDRESS: ENGLISH 0x00060469 }
{ ADDRESS: ERWEITERT 0x00060469 }
{ ADDRESS: MAIN 0x00052d67 }
procedure TSabowin.SaboimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  SabotageWindowState.PressedControlIndex := SabotageNoPressedControl;
  if Button <> mbLeft then Exit;
  if PointInSabotageControl(X, Y, SabotageCloseRegion) then
  begin
    SabotageWindowState.PressedControlIndex := SabotageCloseRegion;
    Malbuttonpressed(SabotageCloseRegion);
    Saboimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if PointInSabotageControl(X, Y, SabotageCancelRegion) then
  begin
    SabotageWindowState.PressedControlIndex := SabotageCancelRegion;
    Malbuttonpressed(SabotageCancelRegion);
    Saboimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if PointInSabotageControl(X, Y, SabotageApplyRegion) then
  begin
    SabotageWindowState.PressedControlIndex := SabotageApplyRegion;
    Malbuttonpressed(SabotageApplyRegion);
    Saboimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if PointInSabotageControl(X, Y, SabotageTitleRegion) then
  begin
    SabotageWindowState.PressedControlIndex := SabotageTitleRegion;
    GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - SaboForm.Left;
    DragOffset.Y := DragOffset.Y - SaboForm.Top;
    SaboForm.ClientHeight := 16{$IFDEF PLUS} * UIScale{$ENDIF};
  end
  else if PointInSabotageControl(X, Y, SabotageListRegion) then
  begin
    SabotageWindowState.PressedControlIndex := SabotageListRegion;
    if (Y - SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight <= SabotageActionCount - 1 then
    begin
      MAP.AuctionDecisions.SelectedSabotageItem :=
        SabotageRowToItem[(Y - SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight];
      Textefestlegen;
      Saboimage.Refresh;
    end;
    PlaySoundEffect(SoundButtonMid);
  end;
end;

{ ADDRESS: ENGLISH 0x000605ce }
{ ADDRESS: ERWEITERT 0x000605ce }
{ ADDRESS: MAIN 0x00052ecc }
procedure TSabowin.SaboimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPoint: TPoint absolute MAP.WindowDragCursor;
begin
  if (SabotageWindowState.PressedControlIndex = SabotageTitleRegion) and (ssLeft in Shift) then
  begin
    GetCursorPos(CursorPoint);
    Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOffset.X))));
    Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOffset.Y))));
  end;
end;

{ ADDRESS: ENGLISH 0x00060650 }
{ ADDRESS: ERWEITERT 0x00060650 }
{ ADDRESS: MAIN 0x00052f4e }
procedure TSabowin.SaboimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  if SabotageWindowState.PressedControlIndex = SabotageCloseRegion then
  begin
    Malbuttonunpressed(SabotageCloseRegion);
    Saboimage.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if PointInSabotageControl(X, Y, SabotageCloseRegion) then
    begin
      SaboForm.Hide;
      DeactivateModeButton(MapToolSabotage);
      ActivateModeButton(MapToolPointer);
      MAP.ActiveMapToolMode := MapToolPointer;
    end;
  end
  else if SabotageWindowState.PressedControlIndex = SabotageCancelRegion then
  begin
    Malbuttonunpressed(SabotageCancelRegion);
    Saboimage.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if PointInSabotageControl(X, Y, SabotageCancelRegion) then
    begin
      SaboForm.Hide;
      DeactivateModeButton(MapToolSabotage);
      ActivateModeButton(MapToolPointer);
      MAP.ActiveMapToolMode := MapToolPointer;
    end;
  end
  else if SabotageWindowState.PressedControlIndex = SabotageApplyRegion then
  begin
    Malbuttonunpressed(SabotageApplyRegion);
    Saboimage.Refresh;
    PlaySoundEffect(SoundButtonLow);
    MAP.ActiveMapToolMode := MapToolSabotage;
    MAP.SabotageTargetSelectionFlag := 1;
    if PointInSabotageControl(X, Y, SabotageApplyRegion) then SaboForm.Hide;
  end
  else if SabotageWindowState.PressedControlIndex = SabotageTitleRegion then
{$IFDEF PLUS}
    SaboForm.ClientHeight := (SabotageControlBounds[SabotageWindowRegion].Bottom) * UIScale;
{$ELSE}
    SaboForm.ClientHeight := SabotageControlBounds[SabotageWindowRegion].Bottom;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0006077b }
{ ADDRESS: ERWEITERT 0x0006077b }
{ ADDRESS: MAIN 0x00053079 }
procedure TSabowin.Textefestlegen;
var
  ItemIndex: ShortInt;
  DisplayRow: Integer;
  SourceDC, DestinationDC: HDC;
begin
  Schreibaufunpressedbutton(SabotageCancelRegion, MAP.SharedTextPointers.SabotageCancelPtr^);
  Schreibaufunpressedbutton(SabotageApplyRegion, MAP.SharedTextPointers.SabotageApplyPtr^);
  GFX.DrawBitmapText(Saboimage, GFX.FontTitle, SabotageControlBounds[SabotageTitleRegion].Left,
    SabotageControlBounds[SabotageTitleRegion].Top,
    SabotageControlBounds[SabotageTitleRegion].Right - SabotageControlBounds[SabotageTitleRegion].Left,
    0, TextAlignCenter,
    MAP.SharedTextPointers.SabotageHeadingPtr^);
  DisplayRow := 0;
  for ItemIndex := 0 to SabotageActionCount - 1 do
  begin
    if ItemIndex = MAP.AuctionDecisions.SelectedSabotageItem then
      GFX.DrawBitmapText(Saboimage, GFX.FontAlert, SabotageControlBounds[SabotageListRegion].Left,
        DisplayRow * SabotageListRowHeight + SabotageControlBounds[SabotageListRegion].Top,
        SabotageControlBounds[SabotageListRegion].Right - SabotageControlBounds[SabotageListRegion].Left,
        0, TextAlignLeft,
        SabotageActions^[ItemIndex].Name)
    else
      GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageListRegion].Left,
        DisplayRow * SabotageListRowHeight + SabotageControlBounds[SabotageListRegion].Top,
        SabotageControlBounds[SabotageListRegion].Right - SabotageControlBounds[SabotageListRegion].Left,
        0, TextAlignLeft,
        SabotageActions^[ItemIndex].Name);
    Inc(DisplayRow);
  end;
  ErneuerFenster(SabotageNameRegion);
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageNameRegion].Left,
    SabotageControlBounds[SabotageNameRegion].Top,
    SabotageControlBounds[SabotageNameRegion].Right - SabotageControlBounds[SabotageNameRegion].Left,
    0, TextAlignCenter,
    SabotageActions^[MAP.AuctionDecisions.SelectedSabotageItem].Name);
  ErneuerFenster(SabotageDetailsRegion);
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageDetailsRegion].Left,
    SabotageControlBounds[SabotageDetailsRegion].Top,
    SabotageControlBounds[SabotageDetailsRegion].Right -
      SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageActions^[MAP.AuctionDecisions.SelectedSabotageItem].Description);
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageDetailsRegion].Left,
    SabotageControlBounds[SabotageDetailsRegion].Bottom - 4 * SabotageListRowHeight,
    SabotageControlBounds[SabotageDetailsRegion].Right -
      SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageWindowState.DetailLabels^[0]);
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageDetailsRegion].Left,
    SabotageControlBounds[SabotageDetailsRegion].Bottom - 3 * SabotageListRowHeight,
    SabotageControlBounds[SabotageDetailsRegion].Right -
      SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageActions^[MAP.AuctionDecisions.SelectedSabotageItem].UsableOnText);
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageDetailsRegion].Left,
    SabotageControlBounds[SabotageDetailsRegion].Bottom - 2 * SabotageListRowHeight,
    SabotageControlBounds[SabotageDetailsRegion].Right -
      SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageWindowState.DetailLabels^[1]);
  GFX.DrawBitmapText(Saboimage, GFX.FontBody, SabotageControlBounds[SabotageDetailsRegion].Left,
    SabotageControlBounds[SabotageDetailsRegion].Bottom - SabotageListRowHeight,
    SabotageControlBounds[SabotageDetailsRegion].Right -
      SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    GFX.FormatScaledInteger(SabotageActions^[MAP.AuctionDecisions.SelectedSabotageItem].Cost) + ' ' +
      MAP.SharedTextPointers.CurrencyTextPtr^);
  SabotageWindowState.PreviewBitmap := Graphics.TBitmap.Create;
  SabotageWindowState.PreviewBitmap.LoadFromFile(MAP.BitmapDirectory +
    SabotageActions^[MAP.AuctionDecisions.SelectedSabotageItem].ImageName);
  SourceDC := SabotageWindowState.PreviewBitmap.Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, SabotageControlBounds[SabotagePreviewRegion].Left,
    SabotageControlBounds[SabotagePreviewRegion].Top,
    SabotageControlBounds[SabotagePreviewRegion].Right - SabotageControlBounds[SabotagePreviewRegion].Left,
    SabotageControlBounds[SabotagePreviewRegion].Bottom - SabotageControlBounds[SabotagePreviewRegion].Top,
    SourceDC, 0, 0, SRCCOPY);
  SabotageWindowState.PreviewBitmap.Free;
  SaboForm.Saboimage.Refresh;
end;

{ ADDRESS: ENGLISH 0x00060ad2 }
{ ADDRESS: ERWEITERT 0x00060ad2 }
{ ADDRESS: MAIN 0x000533d0 }
procedure TSabowin.ErneuerFenster(ControlIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := SabotageWindowState.BackgroundBitmap.Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, SabotageControlBounds[ControlIndex].Left,
    SabotageControlBounds[ControlIndex].Top,
    SabotageControlBounds[ControlIndex].Right - SabotageControlBounds[ControlIndex].Left,
    SabotageControlBounds[ControlIndex].Bottom - SabotageControlBounds[ControlIndex].Top, SourceDC,
    SabotageControlBounds[ControlIndex].Left, SabotageControlBounds[ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00060ba4 }
{ ADDRESS: ERWEITERT 0x00060ba4 }
{ ADDRESS: MAIN 0x000534a2 }
procedure TSabowin.FormShow(Sender: TObject);
var
  SourceDC, DestinationDC: HDC;
begin
  SaboForm.Saboimage.ClientWidth := SabotageControlBounds[SabotageWindowRegion].Right;
  SaboForm.Saboimage.ClientHeight := SabotageControlBounds[SabotageWindowRegion].Bottom;
  SaboForm.ClientWidth := SabotageControlBounds[SabotageWindowRegion].Right;
  SaboForm.ClientHeight := SabotageControlBounds[SabotageWindowRegion].Bottom;
  SabotageWindowState.BackgroundBitmap := Graphics.TBitmap.Create;
  SabotageWindowState.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'samenu.bmp');
  SabotageWindowState.PressedButtonBitmap := Graphics.TBitmap.Create;
  SabotageWindowState.PressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'sabupr.BMP');
  SourceDC := SabotageWindowState.BackgroundBitmap.Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, SabotageControlBounds[SabotageWindowRegion].Left,
    SabotageControlBounds[SabotageWindowRegion].Top,
    SabotageControlBounds[SabotageWindowRegion].Right - SabotageControlBounds[SabotageWindowRegion].Left,
    SabotageControlBounds[SabotageWindowRegion].Bottom - SabotageControlBounds[SabotageWindowRegion].Top,
    SourceDC, 0, 0, SRCCOPY);
{$IFDEF PLUS}
  PrepareScaledBitmap(Saboimage);
  ScalePanel(Self, Saboimage);
  Left := (Screen.Width - Width) div 2;
  Top := (Screen.Height - Height) div 2;
{$ENDIF}
  Textefestlegen;
  Saboimage.Refresh;
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: ENGLISH 0x00060cf0 }
{ ADDRESS: ERWEITERT 0x00060cf0 }
{ ADDRESS: MAIN 0x000535ee }
procedure TSabowin.FormHide(Sender: TObject);
begin
  PlaySoundEffect(SoundWindowClose);
  SabotageWindowState.BackgroundBitmap.Free;
  SabotageWindowState.PressedButtonBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x00060d21 }
{ ADDRESS: ERWEITERT 0x00060d21 }
{ ADDRESS: MAIN 0x0005361f }
procedure LoadSabotageData;
var
  FlagIndex: Integer;
  DataFile: Text;
  ActionIndex: ShortInt;
  Line: string;
  AllowedKindIndex: Integer;
  TargetSelectionFlags: array[0..0] of Byte absolute MAP.SabotageTargetSelectionFlag;
begin
  {$I-}
  GetMem(MAP.SharedTextPointers.SabotageHeadingPtr, SizeOf(string));
  GetMem(MAP.SharedTextPointers.SabotageCancelPtr, SizeOf(string));
  GetMem(MAP.SharedTextPointers.SabotageApplyPtr, SizeOf(string));
  GetMem(SabotageActions, SizeOf(TSabotageListEntries));
  GetMem(SabotageWindowState.DetailLabels, SizeOf(TSabotageDetailLabels));
  Assign(DataFile, MAP.TextDirectory + 'sabotage.txt');
  Reset(DataFile);
  ReadLn(DataFile, Line);
  SabotageWindowState.DetailLabels^[0] := Line;
  ReadLn(DataFile, Line);
  SabotageWindowState.DetailLabels^[1] := Line;
  for ActionIndex := 0 to SabotageActionCount - 1 do
    if not Eof(DataFile) then
    begin
      ReadLn(DataFile, Line);
      SabotageActions^[ActionIndex].Name := Line;
      ReadLn(DataFile, Line);
      SabotageActions^[ActionIndex].ImageName := Line;
      ReadLn(DataFile, Line);
      SabotageActions^[ActionIndex].Description := Line;
      ReadLn(DataFile, Line);
      SabotageActions^[ActionIndex].UsableOnText := Line;
      ReadLn(DataFile, Line);
      SabotageActions^[ActionIndex].Cost := StrToInt(Line);
      ReadLn(DataFile, Line);
      for AllowedKindIndex := 0 to SabotageAllowedBuildingCount - 1 do
      begin
        SabotageActions^[ActionIndex].AllowedBuildingKinds[AllowedKindIndex] :=
          Integer(StrToInt(Copy(Line, 1, SabotageAllowedKindFieldWidth)));
        Delete(Line, 1, SabotageAllowedKindFieldWidth);
      end;
    end
    else
      Halt(0);
  Close(DataFile);
  MONITOR.LoadSabotageText;
  { The one-pass loop is kept: a plain statement changes the generated code. }
  for FlagIndex := 0 to 0 do TargetSelectionFlags[FlagIndex] := 0;
  MAP.AuctionDecisions.SelectedSabotageItem := MAP.SabotagePiranhas;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00060ffa }
{ ADDRESS: ERWEITERT 0x00060ffa }
{ ADDRESS: MAIN 0x000538f8 }
procedure FreeSabotageData;
begin
  FreeMem(MAP.SharedTextPointers.SabotageHeadingPtr, SizeOf(string));
  FreeMem(MAP.SharedTextPointers.SabotageCancelPtr, SizeOf(string));
  FreeMem(MAP.SharedTextPointers.SabotageApplyPtr, SizeOf(string));
  FreeMem(SabotageActions, SizeOf(TSabotageListEntries));
  FreeMem(SabotageWindowState.DetailLabels, SizeOf(TSabotageDetailLabels));
end;

{ ADDRESS: ENGLISH 0x0006104e }
{ ADDRESS: ERWEITERT 0x0006104e }
{ ADDRESS: MAIN 0x0005394c }
procedure TSabowin.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
  begin
    case Key of
      VK_ESCAPE, VK_SPACE:
        begin
          SaboForm.Hide;
          DeactivateModeButton(MapToolSabotage);
          ActivateModeButton(MapToolPointer);
          MAP.ActiveMapToolMode := MapToolPointer;
        end;
      VK_UP:
        if SabotageKeyboardOrder[MAP.AuctionDecisions.SelectedSabotageItem] > 0 then
        begin
          Dec(MAP.AuctionDecisions.SelectedSabotageItem);
          Textefestlegen;
          Saboimage.Refresh;
        end;
      VK_DOWN:
        if SabotageKeyboardOrder[MAP.AuctionDecisions.SelectedSabotageItem] < SabotageActionCount - 1 then
        begin
          Inc(MAP.AuctionDecisions.SelectedSabotageItem);
          Textefestlegen;
          Saboimage.Refresh;
        end;
      VK_RETURN:
        begin
          Malbuttonunpressed(SabotageApplyRegion);
          Saboimage.Refresh;
          PlaySoundEffect(SoundButtonLow);
          MAP.ActiveMapToolMode := MapToolSabotage;
          MAP.SabotageTargetSelectionFlag := 1;
          SaboForm.Hide;
        end;
    end;
  end
  else if (Shift = [ssAlt]) and (Key = VK_F4) then
  begin
    Key := MAP.KeyConsumed;
    SaboForm.Hide;
    DeactivateModeButton(MapToolSabotage);
    ActivateModeButton(MapToolPointer);
    MAP.ActiveMapToolMode := MapToolPointer;
  end;
end;
end.
