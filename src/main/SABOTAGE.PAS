unit Sabotage;
{ Pascal reconstruction of German code segment 5 (15943 bytes).
  Role: form TSabowin (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, AUKTION;

procedure LoadSabotageData;
procedure FreeSabotageData;
{$IFNDEF ENGLISH}
procedure ApplySelectedMapTool;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}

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

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, SESSION, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  WAVEFX, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN, GELDMENU,
  WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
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

var
  Tables: TAuctionSabotageTablesView absolute SCHIRM.Data1600;
  SabotageWindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
  SelectionState: TAuctionStateView absolute MAP.AuctionStateStorage;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
  SabotageActions: PSabotageListEntries absolute MAP.SabotageActionsPtr;

{$F-}
{ ADDRESS: MAIN 0x00052ad7 }
function PointInSabotageControl(X, Y: Integer; ControlIndex: ShortInt): Boolean;
begin
  PointInSabotageControl := GFX.PointWithinBounds(X, Y,
    Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Top,
    Tables.SabotageControlBounds[ControlIndex].Right,
    Tables.SabotageControlBounds[ControlIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x00052b24 }
procedure TSabowin.Schreibaufpressedbutton(ControlIndex: ShortInt; Caption: string);
begin
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[ControlIndex].Left + 3,
    Tables.SabotageControlBounds[ControlIndex].Top + 2,
    Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left{$IFDEF HD} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x00052b9f }
procedure TSabowin.Schreibaufunpressedbutton(ControlIndex: ShortInt; Caption: string);
begin
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[ControlIndex].Left + 2,
    Tables.SabotageControlBounds[ControlIndex].Top + 1,
    Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left{$IFDEF HD} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x00052c18 }
procedure TSabowin.Malbuttonunpressed(ControlIndex: ShortInt);
begin
  ErneuerFenster(ControlIndex);
  case ControlIndex of
    SabotageCancelRegion: Schreibaufunpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
    SabotageApplyRegion: Schreibaufunpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00052c62 }
procedure TSabowin.Malbuttonpressed(ControlIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  case ControlIndex of
    SabotageCloseRegion: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
    SabotageCancelRegion, SabotageApplyRegion: SourceDC := SabotageWindowState.PressedButtonBitmap.Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Top,
    Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Bottom - Tables.SabotageControlBounds[ControlIndex].Top,
    SourceDC, 0, 0, SRCCOPY);
  case ControlIndex of
    SabotageCancelRegion: Schreibaufpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
    SabotageApplyRegion: Schreibaufpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
  end;
end;

const
  SabotageListRowHeight = 14;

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
    DragOffset.X := DragOffset.X - TSabowin(SabotageWindowState.Form).Left;
    DragOffset.Y := DragOffset.Y - TSabowin(SabotageWindowState.Form).Top;
    TSabowin(SabotageWindowState.Form).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
  end
  else if PointInSabotageControl(X, Y, SabotageListRegion) then
  begin
    SabotageWindowState.PressedControlIndex := SabotageListRegion;
    if (Y - Tables.SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight <= SabotageActionCount - 1 then
    begin
      SelectionState.SelectedSabotageItem :=
        Tables.SabotageRowToItem[(Y - Tables.SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight];
      Textefestlegen;
      Saboimage.Refresh;
    end;
    PlaySoundEffect(SoundButtonMid);
  end;
end;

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
      TSabowin(SabotageWindowState.Form).Hide;
      {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(MapToolSabotage);
      {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ActivateModeButton(MapToolPointer);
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
      TSabowin(SabotageWindowState.Form).Hide;
      {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(MapToolSabotage);
      {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ActivateModeButton(MapToolPointer);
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
    if PointInSabotageControl(X, Y, SabotageApplyRegion) then TSabowin(SabotageWindowState.Form).Hide;
  end
  else if SabotageWindowState.PressedControlIndex = SabotageTitleRegion then
{$IFDEF HD}
    TSabowin(SabotageWindowState.Form).ClientHeight := (Tables.SabotageControlBounds[SabotageWindowRegion].Bottom) * UIScale;
{$ELSE}
    TSabowin(SabotageWindowState.Form).ClientHeight := Tables.SabotageControlBounds[SabotageWindowRegion].Bottom;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00053079 }
procedure TSabowin.Textefestlegen;
var
  ItemIndex: ShortInt;
  DisplayRow: Integer;
  SourceDC, DestinationDC: HDC;
begin
  Schreibaufunpressedbutton(SabotageCancelRegion, PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
  Schreibaufunpressedbutton(SabotageApplyRegion, PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
  GFX.DrawBitmapText(Saboimage, 1, Tables.SabotageControlBounds[SabotageTitleRegion].Left,
    Tables.SabotageControlBounds[SabotageTitleRegion].Top,
    Tables.SabotageControlBounds[SabotageTitleRegion].Right - Tables.SabotageControlBounds[SabotageTitleRegion].Left,
    0, TextAlignCenter,
    PShortString(MAP.SharedTextPointers.SabotageHeadingPtr)^);
  DisplayRow := 0;
  for ItemIndex := 0 to SabotageActionCount - 1 do
  begin
    if ItemIndex = SelectionState.SelectedSabotageItem then
      GFX.DrawBitmapText(Saboimage, 11, Tables.SabotageControlBounds[SabotageListRegion].Left,
        DisplayRow * SabotageListRowHeight + Tables.SabotageControlBounds[SabotageListRegion].Top,
        Tables.SabotageControlBounds[SabotageListRegion].Right - Tables.SabotageControlBounds[SabotageListRegion].Left,
        0, TextAlignLeft,
        SabotageActions^[ItemIndex].Name)
    else
      GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageListRegion].Left,
        DisplayRow * SabotageListRowHeight + Tables.SabotageControlBounds[SabotageListRegion].Top,
        Tables.SabotageControlBounds[SabotageListRegion].Right - Tables.SabotageControlBounds[SabotageListRegion].Left,
        0, TextAlignLeft,
        SabotageActions^[ItemIndex].Name);
    Inc(DisplayRow);
  end;
  ErneuerFenster(SabotageNameRegion);
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageNameRegion].Left,
    Tables.SabotageControlBounds[SabotageNameRegion].Top,
    Tables.SabotageControlBounds[SabotageNameRegion].Right - Tables.SabotageControlBounds[SabotageNameRegion].Left,
    0, TextAlignCenter,
    SabotageActions^[SelectionState.SelectedSabotageItem].Name);
  ErneuerFenster(SabotageDetailsRegion);
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageDetailsRegion].Left,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Top,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Right -
      Tables.SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageActions^[SelectionState.SelectedSabotageItem].Description);
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageDetailsRegion].Left,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Bottom - 56,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Right -
      Tables.SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageWindowState.DetailLabels^[0]);
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageDetailsRegion].Left,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Bottom - 42,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Right -
      Tables.SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageActions^[SelectionState.SelectedSabotageItem].UsableOnText);
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageDetailsRegion].Left,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Bottom - 28,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Right -
      Tables.SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    SabotageWindowState.DetailLabels^[1]);
  GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[SabotageDetailsRegion].Left,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Bottom - 14,
    Tables.SabotageControlBounds[SabotageDetailsRegion].Right -
      Tables.SabotageControlBounds[SabotageDetailsRegion].Left, 0, TextAlignCenter,
    GFX.FormatScaledInteger(SabotageActions^[SelectionState.SelectedSabotageItem].Cost) + ' ' +
      PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
  SabotageWindowState.PreviewBitmap := Graphics.TBitmap.Create;
  SabotageWindowState.PreviewBitmap.LoadFromFile(MAP.BitmapDirectory +
    SabotageActions^[SelectionState.SelectedSabotageItem].ImageName);
  SourceDC := SabotageWindowState.PreviewBitmap.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[SabotagePreviewRegion].Left,
    Tables.SabotageControlBounds[SabotagePreviewRegion].Top,
    Tables.SabotageControlBounds[SabotagePreviewRegion].Right - Tables.SabotageControlBounds[SabotagePreviewRegion].Left,
    Tables.SabotageControlBounds[SabotagePreviewRegion].Bottom - Tables.SabotageControlBounds[SabotagePreviewRegion].Top,
    SourceDC, 0, 0, SRCCOPY);
  SabotageWindowState.PreviewBitmap.Free;
  TSabowin(SabotageWindowState.Form).Saboimage.Refresh;
end;

{ ADDRESS: MAIN 0x000533d0 }
procedure TSabowin.ErneuerFenster(ControlIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := SabotageWindowState.BackgroundBitmap.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Top,
    Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Bottom - Tables.SabotageControlBounds[ControlIndex].Top, SourceDC,
    Tables.SabotageControlBounds[ControlIndex].Left, Tables.SabotageControlBounds[ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000534a2 }
procedure TSabowin.FormShow(Sender: TObject);
var
  SourceDC, DestinationDC: HDC;
begin
  TSabowin(SabotageWindowState.Form).Saboimage.ClientWidth := Tables.SabotageControlBounds[SabotageWindowRegion].Right;
  TSabowin(SabotageWindowState.Form).Saboimage.ClientHeight := Tables.SabotageControlBounds[SabotageWindowRegion].Bottom;
  TSabowin(SabotageWindowState.Form).ClientWidth := Tables.SabotageControlBounds[SabotageWindowRegion].Right;
  TSabowin(SabotageWindowState.Form).ClientHeight := Tables.SabotageControlBounds[SabotageWindowRegion].Bottom;
  SabotageWindowState.BackgroundBitmap := Graphics.TBitmap.Create;
  SabotageWindowState.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'samenu.bmp');
  SabotageWindowState.PressedButtonBitmap := Graphics.TBitmap.Create;
  SabotageWindowState.PressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'sabupr.BMP');
  SourceDC := SabotageWindowState.BackgroundBitmap.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Saboimage).Handle;
{$ELSE}
  DestinationDC := Saboimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[SabotageWindowRegion].Left,
    Tables.SabotageControlBounds[SabotageWindowRegion].Top,
    Tables.SabotageControlBounds[SabotageWindowRegion].Right - Tables.SabotageControlBounds[SabotageWindowRegion].Left,
    Tables.SabotageControlBounds[SabotageWindowRegion].Bottom - Tables.SabotageControlBounds[SabotageWindowRegion].Top,
    SourceDC, 0, 0, SRCCOPY);
{$IFDEF HD}
  PrepareScaledBitmap(Saboimage);
  ScalePanel(Self, Saboimage);
  Left := (Screen.Width - Width) div 2;
  Top := (Screen.Height - Height) div 2;
{$ENDIF}
  Textefestlegen;
  Saboimage.Refresh;
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: MAIN 0x000535ee }
procedure TSabowin.FormHide(Sender: TObject);
begin
  PlaySoundEffect(SoundWindowClose);
  SabotageWindowState.BackgroundBitmap.Free;
  SabotageWindowState.PressedButtonBitmap.Free;
end;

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
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'sabotage.txt');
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
        SabotageActions^[ActionIndex].AllowedBuildingKinds[AllowedKindIndex] := Integer(StrToInt(Copy(Line, 1, 5)));
        Delete(Line, 1, 5);
      end;
    end
    else
      Halt(0);
  Close(DataFile);
  MONITOR.LoadSabotageText;
  { The one-pass loop is kept: a plain statement changes the generated code. }
  for FlagIndex := 0 to 0 do TargetSelectionFlags[FlagIndex] := 0;
  SelectionState.SelectedSabotageItem := 0;
  {$I+}
end;

{ ADDRESS: MAIN 0x000538f8 }
procedure FreeSabotageData;
begin
  FreeMem(MAP.SharedTextPointers.SabotageHeadingPtr, SizeOf(string));
  FreeMem(MAP.SharedTextPointers.SabotageCancelPtr, SizeOf(string));
  FreeMem(MAP.SharedTextPointers.SabotageApplyPtr, SizeOf(string));
  FreeMem(SabotageActions, SizeOf(TSabotageListEntries));
  FreeMem(SabotageWindowState.DetailLabels, SizeOf(TSabotageDetailLabels));
end;

{ ADDRESS: MAIN 0x0005394c }
procedure TSabowin.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
  begin
    case Key of
      VK_ESCAPE, VK_SPACE:
        begin
          TSabowin(SabotageWindowState.Form).Hide;
          {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(MapToolSabotage);
          {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ActivateModeButton(MapToolPointer);
          MAP.ActiveMapToolMode := MapToolPointer;
        end;
      VK_UP:
        if Tables.SabotageKeyboardOrder[SelectionState.SelectedSabotageItem] > 0 then
        begin
          Dec(SelectionState.SelectedSabotageItem);
          Textefestlegen;
          Saboimage.Refresh;
        end;
      VK_DOWN:
        if Tables.SabotageKeyboardOrder[SelectionState.SelectedSabotageItem] < SabotageActionCount - 1 then
        begin
          Inc(SelectionState.SelectedSabotageItem);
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
          TSabowin(SabotageWindowState.Form).Hide;
        end;
    end;
  end
  else if (Shift = [ssAlt]) and (Key = VK_F4) then
  begin
    Key := 255;
    TSabowin(SabotageWindowState.Form).Hide;
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(MapToolSabotage);
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ActivateModeButton(MapToolPointer);
    MAP.ActiveMapToolMode := MapToolPointer;
  end;
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00053a68 }
procedure TryLowerTerrainAtCursor(Actor: Byte);
var
  Cost: LongInt;
  EditResult: Word;
  CursorCell: GFX.TSignedMapPoint;
begin
  BAUMENU.ReadCursorMapCellAbovePointer(CursorCell);
  case Byte(DATEN.MapFacing) of
    0: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X, CursorCell.Y, Actor, Cost);
    1: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y, Actor, Cost);
    2: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y - 1, Actor, Cost);
    3: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X, CursorCell.Y - 1, Actor, Cost);
  end;
  MAP.Slots^[0].Kind := 0;
  if EditResult = 0 then
  begin
    WORLDOBJ.AdjustActorBalance(-Cost, Actor);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell), Cost);
    PlaySoundEffect(SoundKlong);
  end
  else if EditResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(EditResult);
end;

{ ADDRESS: MAIN 0x00053b7c }
procedure TryRaiseTerrainAtCursor(Actor: Byte);
var
  Cost: LongInt;
  EditResult: Word;
  CursorCell: GFX.TSignedMapPoint;
begin
  BAUMENU.ReadCursorMapCellAbovePointer(CursorCell);
  case Byte(DATEN.MapFacing) of
    0: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X, CursorCell.Y, Actor, Cost);
    1: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y, Actor, Cost);
    2: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y - 1, Actor, Cost);
    3: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X, CursorCell.Y - 1, Actor, Cost);
  end;
  MAP.Slots^[0].Kind := 0;
  if EditResult = 0 then
  begin
    WORLDOBJ.AdjustActorBalance(-Cost, Actor);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell), Cost);
    PlaySoundEffect(SoundKlong);
  end
  else if EditResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(EditResult);
end;

{ ADDRESS: MAIN 0x00053c90 }
procedure DemolishAtCursor(Actor: Byte);
var
  CursorCell: TPackedMapPointArgument;
begin
  BAUMENU.ReadCursorMapCell(CursorCell);
  WORLDOBJ.DemolishTileOrBuilding(CursorCell.Value, Actor);
end;

{ ADDRESS: MAIN 0x00053cb1 }
procedure TryConstructionAtCursor(Actor: Byte);
var
  CursorCell: GFX.TSignedMapPoint;
  PlacementResult: Word;
  Cost: LongInt;
begin
  BAUMENU.ReadCursorMapCell(CursorCell);
  PlacementResult := GFX.ValidateTilePlacement(CursorCell.X, CursorCell.Y, MAP.SelectedConstructionKindByte, Actor, Cost);
  if PlacementResult = 0 then
  begin
    PlaySoundEffect(SoundKlong);
    WORLDOBJ.PlaceConstruction(LongInt(CursorCell), MAP.SelectedConstructionKindByte, Actor, 11, Cost);
  end
  else if PlacementResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(PlacementResult);
end;

{ ADDRESS: MAIN 0x00053d25 }
procedure TryConstructionForMapTool9;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d2f }
procedure TryConstructionForMapTool10;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d39 }
procedure TryConstructionForMapTool11;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d43 }
procedure TryConstructionForMapTool12;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d4d }
procedure TryConstructionForMapTool13;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d57 }
procedure TryConstructionForMapTool14;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d61 }
procedure TryConstructionForMapTool15;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d6b }
procedure TryConstructionForMapTool17;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d75 }
procedure TryConstructionForMapTool18;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d7f }
procedure TryConstructionForMapTool19;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d89 }
procedure TryConstructionForMapTool20;
begin
  TryConstructionAtCursor(1);
end;

{ ADDRESS: MAIN 0x00053d93 }
procedure RequestSelectedSabotageAtCursor;
begin
  BAUMENU.UpdateHoveredMapTile;
  SOUND.RequestSabotageAtTile(1, SelectionState.SelectedSabotageItem, MAP.HoveredTileY, MAP.HoveredTileX);
end;
{$F+}

{ ADDRESS: MAIN 0x00053dd0 }
procedure ApplySelectedMapTool;
begin
  case MAP.ActiveMapToolMode of
    MapToolRaiseTerrain: TryRaiseTerrainAtCursor(1);
    MapToolLowerTerrain: TryLowerTerrainAtCursor(1);
    MapToolDemolish: DemolishAtCursor(1);
    9: TryConstructionForMapTool9;
    10: TryConstructionForMapTool10;
    11: TryConstructionForMapTool11;
    12: TryConstructionForMapTool12;
    13: TryConstructionForMapTool13;
    14: TryConstructionForMapTool14;
    15: TryConstructionForMapTool15;
    MapToolConstructionLine: ;
    17: TryConstructionForMapTool17;
    18: TryConstructionForMapTool18;
    19: TryConstructionForMapTool19;
    20: TryConstructionForMapTool20;
    MapToolSabotage: RequestSelectedSabotageAtCursor;
  end;
end;

{ ADDRESS: MAIN 0x00053e3a }
procedure WriteStateHook(var StateFile: file);
begin
end;

{ ADDRESS: MAIN 0x00053e41 }
procedure ReadStateHook(var StateFile: file);
begin
end;
{$ENDIF}
end.
