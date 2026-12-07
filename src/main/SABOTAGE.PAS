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
uses WINPROCS, SESSION, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  WAVEFX, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN, GELDMENU,
  WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ENDIF}

const
  SabotageNoPressedControl = 0;
  SabotageTitleRegion = 1;
  SabotageCloseRegion = 2;
  SabotageCancelRegion = 4;
  SabotageApplyRegion = 6;
  SabotageListRegion = 12;

{$F-}
{ ADDRESS: MAIN 0x00052ad7 }
function PointInSabotageControl(X,Y:Integer;ControlIndex:ShortInt):Boolean;
var Tables: TAuctionSabotageTablesView absolute SCHIRM.Data1600;
begin
 PointInSabotageControl:=GFX.PointWithinBounds(X,Y,
 Tables.SabotageControlBounds[ControlIndex].Left,
 Tables.SabotageControlBounds[ControlIndex].Top,
 Tables.SabotageControlBounds[ControlIndex].Right,
 Tables.SabotageControlBounds[ControlIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x00052b24 }
procedure TSabowin.Schreibaufpressedbutton(ControlIndex: ShortInt; Caption: string);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
begin
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[ControlIndex].Left + 3,
  Tables.SabotageControlBounds[ControlIndex].Top + 2, Tables.SabotageControlBounds[ControlIndex].Right -
  Tables.SabotageControlBounds[ControlIndex].Left, 1, 1, Caption);
end;

{ ADDRESS: MAIN 0x00052b9f }
procedure TSabowin.Schreibaufunpressedbutton(ControlIndex: ShortInt; Caption: string);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
begin
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[ControlIndex].Left + 2,
  Tables.SabotageControlBounds[ControlIndex].Top + 1, Tables.SabotageControlBounds[ControlIndex].Right -
  Tables.SabotageControlBounds[ControlIndex].Left, 1, 1, Caption);
end;

{ ADDRESS: MAIN 0x00052c18 }
procedure TSabowin.Malbuttonunpressed(ControlIndex: ShortInt);
begin
ErneuerFenster(ControlIndex);
case ControlIndex of
 4: Schreibaufunpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
 6: Schreibaufunpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
end;
end;

{ ADDRESS: MAIN 0x00052c62 }
procedure TSabowin.Malbuttonpressed(ControlIndex: ShortInt);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SourceDC,DestinationDC: Word;
begin
DestinationDC := Saboimage.Canvas.Handle;
case ControlIndex of
 2: SourceDC := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 4,6: SourceDC := WindowState.PressedButtonBitmap.Canvas.Handle;
end;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Top,
  Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Bottom -
  Tables.SabotageControlBounds[ControlIndex].Top, SourceDC, 0, 0, SRCCOPY);
case ControlIndex of
 4: Schreibaufpressedbutton(ControlIndex,PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
 6: Schreibaufpressedbutton(ControlIndex,PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
end;
end;

{ ADDRESS: MAIN 0x00052d67 }
procedure TSabowin.SaboimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
const
  SabotageListRowHeight = 14;
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SelectionState:TAuctionStateView absolute MAP.AuctionStateStorage;
DragOrigin:TPoint absolute MAP.WindowDragOffset;
begin
WindowState.PressedControlIndex := SabotageNoPressedControl;
if Button <> mbLeft then Exit;
if PointInSabotageControl(X,Y,SabotageCloseRegion) then begin
 WindowState.PressedControlIndex := SabotageCloseRegion; Malbuttonpressed(SabotageCloseRegion);
   Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
end else if PointInSabotageControl(X,Y,SabotageCancelRegion) then begin
 WindowState.PressedControlIndex := SabotageCancelRegion; Malbuttonpressed(SabotageCancelRegion);
   Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
end else if PointInSabotageControl(X,Y,SabotageApplyRegion) then begin
 WindowState.PressedControlIndex := SabotageApplyRegion; Malbuttonpressed(SabotageApplyRegion);
   Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
end else if PointInSabotageControl(X,Y,SabotageTitleRegion) then begin
 WindowState.PressedControlIndex := SabotageTitleRegion;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TSabowin(WindowState.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TSabowin(WindowState.Form).Top;
 TSabowin(WindowState.Form).ClientHeight := 16;
end else if PointInSabotageControl(X,Y,SabotageListRegion) then begin
 WindowState.PressedControlIndex := SabotageListRegion;
 if (Y - Tables.SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight <= 8 then begin
  SelectionState.SelectedSabotageItem := Tables.SabotageRowToItem[(Y -
    Tables.SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight];
  Textefestlegen;
  Saboimage.Refresh;
 end;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
end;
end;

{ ADDRESS: MAIN 0x00052ecc }
procedure TSabowin.SaboimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
CursorPoint: TPoint absolute MAP.WindowDragCursor;
DragOrigin: TPoint absolute MAP.WindowDragOffset;
begin
if (WindowState.PressedControlIndex = SabotageTitleRegion) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 Self.Left := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayWidth) - Self.Width),
   GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOrigin.X))));
 Self.Top := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayHeight) - Self.Height),
   GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;
end;

{ ADDRESS: MAIN 0x00052f4e }
procedure TSabowin.SaboimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
begin
if Button <> mbLeft then Exit;
if WindowState.PressedControlIndex = SabotageCloseRegion then begin
 Malbuttonunpressed(SabotageCloseRegion); Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
 if PointInSabotageControl(X,Y,SabotageCloseRegion) then begin TSabowin(WindowState.Form).Hide;

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(21);

{$IFDEF ENGLISH}
SESSION.ActivateModeButton
{$ELSE}
DATEN.ActivateModeButton
{$ENDIF}
(22);
MAP.ActiveMapToolMode := 22; end;
end else if WindowState.PressedControlIndex = SabotageCancelRegion then begin
 Malbuttonunpressed(SabotageCancelRegion); Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
 if PointInSabotageControl(X,Y,SabotageCancelRegion) then begin TSabowin(WindowState.Form).Hide;

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(21);

{$IFDEF ENGLISH}
SESSION.ActivateModeButton
{$ELSE}
DATEN.ActivateModeButton
{$ENDIF}
(22);
MAP.ActiveMapToolMode := 22; end;
end else if WindowState.PressedControlIndex = SabotageApplyRegion then begin
 Malbuttonunpressed(SabotageApplyRegion); Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
 MAP.ActiveMapToolMode := 21;
 MAP.SabotageTargetSelectionFlag := 1;
 if PointInSabotageControl(X,Y,SabotageApplyRegion) then TSabowin(WindowState.Form).Hide;
end else if WindowState.PressedControlIndex = SabotageTitleRegion then
  TSabowin(WindowState.Form).ClientHeight := Tables.SabotageControlBounds[0].Bottom;
end;

{ ADDRESS: MAIN 0x00053079 }
procedure TSabowin.Textefestlegen;
const
  SabotageListRowHeight = 14;
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SelectionState:TAuctionStateView absolute MAP.AuctionStateStorage;
Items:PSabotageListEntries absolute MAP.SabotageActionsPtr;
ItemIndex:ShortInt;
DisplayRow:Integer;
SourceDC,DestinationDC:Word;
begin
Schreibaufunpressedbutton(4,PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
Schreibaufunpressedbutton(6,PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
GFX.DrawBitmapText(Saboimage, 1, Tables.SabotageControlBounds[1].Left, Tables.SabotageControlBounds[1].Top,
  Tables.SabotageControlBounds[1].Right -
  Tables.SabotageControlBounds[1].Left, 0, 1, PShortString(MAP.SharedTextPointers.SabotageHeadingPtr)^);
DisplayRow := 0;
for ItemIndex := 0 to 8 do begin
 if ItemIndex = SelectionState.SelectedSabotageItem then
 GFX.DrawBitmapText(Saboimage, 11, Tables.SabotageControlBounds[12].Left, DisplayRow * SabotageListRowHeight +
   Tables.SabotageControlBounds[12].Top, Tables.SabotageControlBounds[12].Right -
  Tables.SabotageControlBounds[12].Left, 0,
  0, Items^[ItemIndex].Name)
 else
 GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[12].Left, DisplayRow * SabotageListRowHeight +
   Tables.SabotageControlBounds[12].Top, Tables.SabotageControlBounds[12].Right -
  Tables.SabotageControlBounds[12].Left, 0,
  0, Items^[ItemIndex].Name);
 Inc(DisplayRow);
end;
ErneuerFenster(13);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[13].Left, Tables.SabotageControlBounds[13].Top,
  Tables.SabotageControlBounds[13].Right -
  Tables.SabotageControlBounds[13].Left, 0, 1,
  Items^[SelectionState.SelectedSabotageItem].Name);
ErneuerFenster(14);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left, Tables.SabotageControlBounds[14].Top,
  Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  Items^[SelectionState.SelectedSabotageItem].Description);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 56, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  WindowState.DetailLabels^[0]);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 42, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  Items^[SelectionState.SelectedSabotageItem].Description2);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 28, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  WindowState.DetailLabels^[1]);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 14, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  GFX.FormatScaledInteger(Items^[SelectionState.SelectedSabotageItem].Cost) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
WindowState.PreviewBitmap := Graphics.TBitmap.Create;
WindowState.PreviewBitmap.LoadFromFile(MAP.BitmapDirectory + Items^[SelectionState.SelectedSabotageItem].ImageName);
SourceDC := WindowState.PreviewBitmap.Canvas.Handle;
DestinationDC := Saboimage.Canvas.Handle;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[3].Left, Tables.SabotageControlBounds[3].Top,
  Tables.SabotageControlBounds[3].Right - Tables.SabotageControlBounds[3].Left,
  Tables.SabotageControlBounds[3].Bottom -
  Tables.SabotageControlBounds[3].Top, SourceDC, 0, 0, SRCCOPY);
WindowState.PreviewBitmap.Free;
TSabowin(WindowState.Form).Saboimage.Refresh;
end;

{ ADDRESS: MAIN 0x000533d0 }
procedure TSabowin.ErneuerFenster(ControlIndex: ShortInt);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SourceDC,DestinationDC: Word;
begin
SourceDC := WindowState.BackgroundBitmap.Canvas.Handle;
DestinationDC := Saboimage.Canvas.Handle;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Top,
  Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Bottom -
  Tables.SabotageControlBounds[ControlIndex].Top, SourceDC, Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000534a2 }
procedure TSabowin.FormShow;
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SourceDC,DestinationDC:Word;
begin
TSabowin(WindowState.Form).Saboimage.ClientWidth := Tables.SabotageControlBounds[0].Right;
TSabowin(WindowState.Form).Saboimage.ClientHeight := Tables.SabotageControlBounds[0].Bottom;
TSabowin(WindowState.Form).ClientWidth := Tables.SabotageControlBounds[0].Right;
TSabowin(WindowState.Form).ClientHeight := Tables.SabotageControlBounds[0].Bottom;
WindowState.BackgroundBitmap := Graphics.TBitmap.Create;
WindowState.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'samenu.bmp');
WindowState.PressedButtonBitmap := Graphics.TBitmap.Create;
WindowState.PressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'sabupr.BMP');
SourceDC := WindowState.BackgroundBitmap.Canvas.Handle;
DestinationDC := Saboimage.Canvas.Handle;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[0].Left, Tables.SabotageControlBounds[0].Top,
  Tables.SabotageControlBounds[0].Right - Tables.SabotageControlBounds[0].Left,
  Tables.SabotageControlBounds[0].Bottom -
  Tables.SabotageControlBounds[0].Top, SourceDC, 0, 0, SRCCOPY);
Textefestlegen;
Saboimage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(13);
end;

{ ADDRESS: MAIN 0x000535ee }
procedure TSabowin.FormHide;
var SabotageWindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(14);
  SabotageWindowState.BackgroundBitmap.Free;
  SabotageWindowState.PressedButtonBitmap.Free;
end;

{$I-}
{ ADDRESS: MAIN 0x0005361f }
procedure LoadSabotageData;
var WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
AuctionState:TAuctionStateView absolute MAP.AuctionStateStorage;
Items:PSabotageListEntries absolute MAP.SabotageActionsPtr;
FlagIndex:Integer;
DataFile:Text;
ActionIndex:ShortInt;
Line:string;
AllowedKindIndex:Integer;
TargetSelectionFlags:array[0..0] of Byte absolute MAP.SabotageTargetSelectionFlag;
begin
GetMem(MAP.SharedTextPointers.SabotageHeadingPtr,SizeOf(String));
GetMem(MAP.SharedTextPointers.SabotageCancelPtr,SizeOf(String));
GetMem(MAP.SharedTextPointers.SabotageApplyPtr,SizeOf(String));
GetMem(Items,SizeOf(TSabotageListEntries));
GetMem(WindowState.DetailLabels,SizeOf(TSabotageDetailLabels));
Assign(DataFile,PShortString(@MAP.TextFilesDirectory)^ + 'sabotage.txt');
Reset(DataFile);
ReadLn(DataFile,Line); WindowState.DetailLabels^[0] := Line;
ReadLn(DataFile,Line); WindowState.DetailLabels^[1] := Line;
for ActionIndex := 0 to SabotageActionCount - 1 do begin
 if not EOF(DataFile) then begin
  ReadLn(DataFile,Line); Items^[ActionIndex].Name := Line;
  ReadLn(DataFile,Line); Items^[ActionIndex].ImageName := Line;
  ReadLn(DataFile,Line); Items^[ActionIndex].Description := Line;
  ReadLn(DataFile,Line); Items^[ActionIndex].Description2 := Line;
  ReadLn(DataFile,Line); Items^[ActionIndex].Cost := StrToInt(Line);
  ReadLn(DataFile,Line);
  for AllowedKindIndex := 0 to SabotageAllowedBuildingCount - 1 do begin
   Items^[ActionIndex].AllowedBuildingKinds[AllowedKindIndex] := Integer(StrToInt(Copy(Line,1,5)));
   Delete(Line,1,5);
  end;
 end else Halt(0);
end;
Close(DataFile);
MONITOR.LoadSabotageText;
for FlagIndex := 0 to 0 do TargetSelectionFlags[FlagIndex] := 0;
AuctionState.SelectedSabotageItem := 0;
end;
{$I+}

{ ADDRESS: MAIN 0x000538f8 }
procedure FreeSabotageData;
var SabotageWindowState:TSabotageWindowView absolute MAP.SabotageWindowStorage;
begin
 FreeMem(MAP.SharedTextPointers.SabotageHeadingPtr,SizeOf(String));
 FreeMem(MAP.SharedTextPointers.SabotageCancelPtr,SizeOf(String));
 FreeMem(MAP.SharedTextPointers.SabotageApplyPtr,SizeOf(String));
 FreeMem(MAP.SabotageActionsPtr,SizeOf(TSabotageListEntries));
 FreeMem(SabotageWindowState.DetailLabels,SizeOf(TSabotageDetailLabels));
end;

{ ADDRESS: MAIN 0x0005394c }
procedure TSabowin.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SelectionState:TAuctionStateView absolute MAP.AuctionStateStorage;
begin
if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
  27,32: begin TSabowin(WindowState.Form).Hide;

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(21);

{$IFDEF ENGLISH}
SESSION.ActivateModeButton
{$ELSE}
DATEN.ActivateModeButton
{$ENDIF}
(22);
MAP.ActiveMapToolMode := 22; end;
  38: if Tables.SabotageKeyboardOrder[SelectionState.SelectedSabotageItem] > 0 then begin
   Dec(SelectionState.SelectedSabotageItem); Textefestlegen; Saboimage.Refresh;
  end;
  40: if Tables.SabotageKeyboardOrder[SelectionState.SelectedSabotageItem] < 8 then begin
   Inc(SelectionState.SelectedSabotageItem); Textefestlegen; Saboimage.Refresh;
  end;
  13: begin
   Malbuttonunpressed(6); Saboimage.Refresh;
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
   MAP.ActiveMapToolMode := 21; MAP.SabotageTargetSelectionFlag := 1; TSabowin(WindowState.Form).Hide;
  end;
 end;
end else if (Shift = [ssAlt]) and (Key = 115) then begin
 Key := 255;
 TSabowin(WindowState.Form).Hide;

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(21);

{$IFDEF ENGLISH}
SESSION.ActivateModeButton
{$ELSE}
DATEN.ActivateModeButton
{$ENDIF}
(22);
MAP.ActiveMapToolMode := 22;
end;
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00053a68 }
procedure TryLowerTerrainAtCursor(Actor:Byte);
var Cost:LongInt;
EditResult:Word;
CursorCell:TPoint;
begin
BAUMENU.ReadCursorMapCellAbovePointer(CursorCell);
case Byte(DATEN.MapFacing) of
 0: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X,CursorCell.Y,Actor,Cost);
 1: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1,CursorCell.Y,Actor,Cost);
 2: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1,CursorCell.Y - 1,Actor,Cost);
 3: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X,CursorCell.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Kind := 0;
if EditResult = 0 then begin
 WORLDOBJ.AdjustActorBalance(-Cost,Actor);
 GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell),Cost);

SOUND.PlaySoundEffect
(31);
end else if EditResult = 1 then GFX.ShowTileStatusMessage(MAP.BlockedTileY,MAP.BlockedTileX)
else GFX.ShowStatusMessage(EditResult);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053b7c }
procedure TryRaiseTerrainAtCursor(Actor:Byte);
var Cost:LongInt;
EditResult:Word;
CursorCell:TPoint;
begin
BAUMENU.ReadCursorMapCellAbovePointer(CursorCell);
case Byte(DATEN.MapFacing) of
 0: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X,CursorCell.Y,Actor,Cost);
 1: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1,CursorCell.Y,Actor,Cost);
 2: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1,CursorCell.Y - 1,Actor,Cost);
 3: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X,CursorCell.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Kind := 0;
if EditResult = 0 then begin
 WORLDOBJ.AdjustActorBalance(-Cost,Actor);
 GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell),Cost);

SOUND.PlaySoundEffect
(31);
end else if EditResult = 1 then GFX.ShowTileStatusMessage(MAP.BlockedTileY,MAP.BlockedTileX)
else GFX.ShowStatusMessage(EditResult);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053c90 }
procedure DemolishAtCursor(Actor:Byte);
var CursorCell:TPackedMapPointArgument;
begin
BAUMENU.ReadCursorMapCell(CursorCell);
WORLDOBJ.DemolishTileOrBuilding(CursorCell.Value,Actor);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053cb1 }
procedure TryConstructionAtCursor(Actor:Byte);
var CursorCell:TPoint;
PlacementResult:Word;
Cost:LongInt;
SelectedConstructionKind:Byte absolute MAP.SelectedConstructionKindStorage;
begin
BAUMENU.ReadCursorMapCell(CursorCell);
PlacementResult := GFX.ValidateTilePlacement(CursorCell.X,CursorCell.Y,SelectedConstructionKind,Actor,Cost);
if PlacementResult = 0 then begin

SOUND.PlaySoundEffect
(31);
 WORLDOBJ.PlaceConstruction(LongInt(CursorCell),SelectedConstructionKind,Actor,11,Cost);
end else if PlacementResult = 1 then GFX.ShowTileStatusMessage(MAP.BlockedTileY,MAP.BlockedTileX)
else GFX.ShowStatusMessage(PlacementResult);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d25 }
procedure TryConstructionForMapTool9;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d2f }
procedure TryConstructionForMapTool10;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d39 }
procedure TryConstructionForMapTool11;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d43 }
procedure TryConstructionForMapTool12;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d4d }
procedure TryConstructionForMapTool13;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d57 }
procedure TryConstructionForMapTool14;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d61 }
procedure TryConstructionForMapTool15;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d6b }
procedure TryConstructionForMapTool17;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d75 }
procedure TryConstructionForMapTool18;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d7f }
procedure TryConstructionForMapTool19;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d89 }
procedure TryConstructionForMapTool20;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d93 }
procedure RequestSelectedSabotageAtCursor;
var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
BAUMENU.UpdateHoveredMapTile;
SOUND.RequestSabotageAtTile(1,Auction.SelectedSabotageItem,MAP.HoveredTileY,MAP.HoveredTileX);
end;
{$F+}

{ ADDRESS: MAIN 0x00053dd0 }
procedure ApplySelectedMapTool;
begin
case MAP.ActiveMapToolMode of
 6: TryRaiseTerrainAtCursor(1);
 7: TryLowerTerrainAtCursor(1);
 8: DemolishAtCursor(1);
 9: TryConstructionForMapTool9;
 10: TryConstructionForMapTool10;
 11: TryConstructionForMapTool11;
 12: TryConstructionForMapTool12;
 13: TryConstructionForMapTool13;
 14: TryConstructionForMapTool14;
 15: TryConstructionForMapTool15;
 16: begin end;
 17: TryConstructionForMapTool17;
 18: TryConstructionForMapTool18;
 19: TryConstructionForMapTool19;
 20: TryConstructionForMapTool20;
 21: RequestSelectedSabotageAtCursor;
end;
end;

{ ADDRESS: MAIN 0x00053e3a }
procedure WriteStateHook;
begin
end;

{ ADDRESS: MAIN 0x00053e41 }
procedure ReadStateHook(var StateFile: file);
begin
end;
{$ENDIF}

end.
