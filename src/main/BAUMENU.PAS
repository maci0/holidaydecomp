unit Baumenu;
{ Reconstructed Pascal unit for German code segment 3 (16053 bytes).
  Role: form TBaumenue (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  { Native building modes use indices 9 through 20. }
  TBuildMenuHitCell = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TBuildMenuHitTable = array[1..2, 0..31] of TBuildMenuHitCell;
  PBuildMenuHitTable = ^TBuildMenuHitTable;
  TBuildMenuStrings = array[0..9] of string[255];
  PBuildMenuStrings = ^TBuildMenuStrings;
  TBuildMenuModeBytes = array[9..20] of Byte;
  PBuildMenuModeBytes = ^TBuildMenuModeBytes;
  TBuildMenuModeWords = array[9..20] of Integer;
  PBuildMenuModeWords = ^TBuildMenuModeWords;
  { Prefix view only; the original form allocation extent remains unverified. }
  TBuildMenuHit = packed record
    Pad000: array[0..$17B] of Byte;
    MenuImage: TImage;
    ChoiceCounts: PBuildMenuModeBytes;
    ChoiceVariants: Pointer;
    MenuBitmaps: array[0..8] of TObject;
    BuildMode: Byte;
    MainMenuItem: Byte;
    SelectedChoice: TBuildMenuModeWords;
    SelectableCount: TBuildMenuModeWords;
    ChoiceRotation: TBuildMenuModeBytes;
    CanRotateChoice: Byte;
    PressedControl: Byte;
    LayoutIndex: Byte;
    FirstVisibleChoice: PBuildMenuModeWords;
    ControlCaptions: PBuildMenuStrings;
    ModeCaptions: Pointer;
    TitleDoubleClick: Byte;
    ControlBounds: PBuildMenuHitTable;
    ActiveToolLayoutShown: Byte;
  end;
  PBuildMenuHit = ^TBuildMenuHit;

function HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt; var Obj: TBuildMenuHit): Boolean;
{$IFDEF ENGLISH}
procedure ResetBuildMode14Value(var Menu: TBuildMenuHit);
{$ENDIF}
procedure LoadBuildMenuCaptionsAndBounds(var Obj: TBuildMenuHit);
procedure DrawBuildingPreview(var Obj: TBuildMenuHit);
procedure DrawBuildingPreviewBackground(var Obj: TBuildMenuHit);
procedure RestoreBuildMenuControlBitmap(ControlIndex: ShortInt; var Obj: TBuildMenuHit);
procedure RestoreBuildRotationButton(var Obj: TBuildMenuHit);
procedure FillBuildMenuRect(X0, Y0, X1, Y1: Integer; var Obj: TBuildMenuHit);
procedure DrawBuildMenuControlText(Mode: ShortInt; Flag, Font: Word; Text: string; var Obj: TBuildMenuHit);
procedure DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string; var Obj: TBuildMenuHit);
procedure DrawSelectedBuildingDetails(var Obj: TBuildMenuHit);
procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string; var Obj: TBuildMenuHit);
procedure DrawBuildMenuChoiceList(var Obj: TBuildMenuHit);
procedure DrawBuildMenuModeLabels(var Obj: TBuildMenuHit);
procedure RestoreBuildMenuCloseButton(Menu: Pointer);
procedure ReleaseBuildRotationButton(Menu: Pointer);
procedure RestoreBuildMenuKeepToolButton(var Obj: TBuildMenuHit);
procedure RestoreBuildMenuCancelButton(var Obj: TBuildMenuHit);
procedure DrawPressedBuildMenuCloseButton(var Obj: TBuildMenuHit);
procedure DrawPressedBuildRotationButton(var Obj: TBuildMenuHit);
procedure DrawPressedBuildMenuKeepToolButton(var Obj: TBuildMenuHit);
procedure DrawPressedBuildMenuCancelButton(var Obj: TBuildMenuHit);
procedure DrawPressedBuildScrollUpButton(var Obj: TBuildMenuHit);
procedure RestoreBuildScrollUpButton(var Menu);
procedure DrawPressedBuildScrollDownButton(var Obj: TBuildMenuHit);
procedure RestoreBuildScrollDownButton(var Menu);
procedure SelectBuildChoiceAtListY(ListY: Integer; var Obj: TBuildMenuHit);
procedure AddBuildMenuChoice(BuildingKind: Byte; var Obj: TBuildMenuHit);
procedure RemoveBuildMenuChoice(BuildingKind: Byte; var MenuState);
procedure RefreshSelectedBuildingPreview(var Menu);
procedure RefreshBuildMenuForActiveTool(var Obj: TBuildMenuHit);
procedure ShowBuildMenuForActiveTool(var Obj: TBuildMenuHit);
procedure InitializeBuildMenu(var Obj: TBuildMenuHit);
procedure ReleaseBuildMenuTables(var Obj: TBuildMenuHit);
procedure WriteBuildMenuState(var F: file; var Obj: TBuildMenuHit);
procedure ReadBuildMenuState(var F: file; var Obj: TBuildMenuHit);
{$IFNDEF ENGLISH}
procedure SetMidiOutputVolume(VolumePercent: LongInt);
procedure UpdateMidiPlayback;
procedure ResetMidiPlaylist;
procedure CloseMidiPlayer;
procedure StartMusicPlayback;
procedure StopMusicPlayback;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}
procedure UpdateHoveredMainMenuItem;
function GetMainMenuItemUnderCursor: ShortInt;
procedure ClearMouseHistoryHold;
procedure UpdateHoveredMapTile;
procedure ReadCursorMapCell(var OutputPoint);
procedure ReadCursorMapCellAbovePointer(var OutputPoint);
procedure WriteCursorState(var F: file);
procedure ReadCursorState(var F: file);


type
  TBaumenue = class(TForm)
    Baumenuebild: TImage;
  public
    { Called by menu handlers and other units when the build menu must collapse. }
    procedure CollapseBuildMenu;
  private
    { TBuildMenuHit exposes the named fields over this same storage. }
    PrivateStateStorage: array[0..126] of Byte;
  published
    procedure BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure BaumenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  end;

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, MMSYSTEM, SESSION, BACKGROU, DATEN, MAPTOOLS, SCHIRM, ENDE, GFX, DARSTELL,
  WAVEFX, SCHLUSS, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, MMSystem, BACKGROU, DATEN, SCHIRM, ENDE, GFX, DARSTELL, SCHLUSS, SOUND,
  MAP;
{$ENDIF}

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x0003015f }
procedure ResetBuildMode14Value(var Menu: TBuildMenuHit);
begin
  Menu.FirstVisibleChoice^[14] := 0;
end;
{$ENDIF}
{ ADDRESS: MAIN 0x0003015f }
function HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt; var Obj: TBuildMenuHit): Boolean;
begin
  HitTestBuildMenuControl := GFX.PointWithinBounds(X, Y,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left, Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right, Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Bottom);
end;

{ ADDRESS: MAIN 0x00030208 }
procedure TBaumenue.BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Base: TPoint absolute MAP.WindowDragOffset;
begin
  if Button = mbLeft then
  begin
    if HitTestBuildMenuControl(X, Y, 1, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 1;
      DrawPressedBuildMenuCloseButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if (PBuildMenuHit(Self)^.CanRotateChoice <> 0) and HitTestBuildMenuControl(X, Y, 10, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 10;
      DrawPressedBuildRotationButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 5, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 5;
      DrawPressedBuildScrollUpButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 7, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 7;
      DrawPressedBuildScrollDownButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 8, PBuildMenuHit(Self)^) then
    begin
      SelectBuildChoiceAtListY(Y - PBuildMenuHit(Self)^.ControlBounds^[PBuildMenuHit(Self)^.LayoutIndex, 8].Top,
        PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
      if ssDouble in Shift then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if HitTestBuildMenuControl(X, Y, 31, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 31;
      DrawPressedBuildMenuKeepToolButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 29, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 29;
      DrawPressedBuildMenuCancelButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end;
  end;
  if HitTestBuildMenuControl(X, Y, 2, PBuildMenuHit(Self)^) then
  begin
    PBuildMenuHit(Self)^.PressedControl := 2;
    WinProcs.GetCursorPos(Base);
    Base.X := Base.X - TBaumenue(MAP.BuildMenuFormPtr).Left;
    Base.Y := Base.Y - TBaumenue(MAP.BuildMenuFormPtr).Top;
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := 16;
    PBuildMenuHit(Self)^.TitleDoubleClick := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00030461 }
procedure TBaumenue.BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if PBuildMenuHit(Self)^.PressedControl = 2 then
    if ssLeft in Shift then begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;
end;

{ ADDRESS: MAIN 0x000304e7 }
procedure TBaumenue.BaumenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TBuildMenuRowLimits = packed record
    Prefix: array[0..$C9] of Byte;
    Rows: array[1..2] of Integer;
  end;
var Limits: TBuildMenuRowLimits absolute DATEN.Data1400;
begin
  if Button = mbLeft then
  begin
    if PBuildMenuHit(Self)^.PressedControl = 1 then
    begin
      RestoreBuildMenuCloseButton(@PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 1, PBuildMenuHit(Self)^) then
      begin

{$IFDEF ENGLISH}
SESSION.DeactivateModeAndSelectDefault
{$ELSE}
DATEN.DeactivateModeAndSelectDefault
{$ENDIF}
(PBuildMenuHit(Self)^.MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 29 then
    begin
      RestoreBuildMenuCancelButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 29, PBuildMenuHit(Self)^) then
      begin

{$IFDEF ENGLISH}
SESSION.DeactivateModeAndSelectDefault
{$ELSE}
DATEN.DeactivateModeAndSelectDefault
{$ENDIF}
(PBuildMenuHit(Self)^.MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 31 then
    begin
      RestoreBuildMenuKeepToolButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 31, PBuildMenuHit(Self)^) then
      begin
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 10 then
    begin
      ReleaseBuildRotationButton(@PBuildMenuHit(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 10, PBuildMenuHit(Self)^) then
      begin
        PBuildMenuHit(Self)^.ChoiceRotation[PBuildMenuHit(Self)^.BuildMode] :=
          (PBuildMenuHit(Self)^.ChoiceRotation[PBuildMenuHit(Self)^.BuildMode] + 1) mod 4;
        DrawSelectedBuildingDetails(PBuildMenuHit(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 5 then
    begin
      RestoreBuildScrollUpButton(PBuildMenuHit(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 5, PBuildMenuHit(Self)^) then
      begin
        PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] :=
          GFX.MaxInt32(0, PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] - 1);
        DrawBuildMenuChoiceList(PBuildMenuHit(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 7 then
    begin
      RestoreBuildScrollDownButton(PBuildMenuHit(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 7, PBuildMenuHit(Self)^) then
      begin
        PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] :=
          GFX.MinInt32(GFX.MaxInt32(0,
            Integer(PBuildMenuHit(Self)^.ChoiceCounts^[PBuildMenuHit(Self)^.BuildMode]) - Limits.Rows[
            PBuildMenuHit(Self)^.LayoutIndex]),
            PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] + 1);
        DrawBuildMenuChoiceList(PBuildMenuHit(Self)^);
      end;
      Baumenuebild.Refresh;
    end;
  end;
  if (PBuildMenuHit(Self)^.PressedControl = 2) and (PBuildMenuHit(Self)^.TitleDoubleClick = 0) then
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := PBuildMenuHit(Self)^.ControlBounds^[PBuildMenuHit(
      Self)^.LayoutIndex, 0]
      .Bottom + 1;
  PBuildMenuHit(Self)^.PressedControl := 0;
end;

{ ADDRESS: MAIN 0x0003080f }
procedure LoadBuildMenuCaptionsAndBounds;
type
  TBuildMenuGameDirectoryPath = string[144];
  TBuildMenuModeCaptions = array[9..20] of string[255];
  PBuildMenuModeCaptions = ^TBuildMenuModeCaptions;
  TBuildMenuChoiceWords = array[9..20, 0..19, 0..3] of Integer;
  PBuildMenuChoiceWords = ^TBuildMenuChoiceWords;
  TBuildMenuHitWords = array[1..2, 0..31, 0..3] of Integer;
  PBuildMenuHitWords = ^TBuildMenuHitWords;
var
  Mode: Byte;
  I, J: Integer;
  Caption, Hit, Field: ShortInt;
  F: Text;
  Line: string;
  TextPath: TBuildMenuGameDirectoryPath absolute MAP.AuktionTxt;
  DataPath: TBuildMenuGameDirectoryPath absolute MAP.GameDataPathHead;
begin
  {$I-}
  Assign(F, TextPath + 'Baumenu.txt');
  Reset(F);
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for I := 9 to 20 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    PBuildMenuModeCaptions(Obj.ModeCaptions)^[I] := Line;
  end;
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for Caption := 0 to 9 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    Obj.ControlCaptions^[Caption] := Line;
  end;
  Close(F);
  Assign(F, DataPath + 'Baumenu.dat');
  Reset(F);
  for Mode := 9 to 20 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    Obj.ChoiceCounts^[Mode] := 0;
    for I := 0 to 19 do
    begin
      for J := 0 to 3 do
        Read(F, PBuildMenuChoiceWords(Obj.ChoiceVariants)^[Mode, I, J]);
      if PBuildMenuChoiceWords(Obj.ChoiceVariants)^[Mode, I, 0] <> -1 then
        Inc(Obj.ChoiceCounts^[Mode]);
      ReadLn(F);
    end;
  end;
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for I := 1 to 2 do
    for Hit := 0 to 31 do
    begin
      if not Eof(F) then ReadLn(F, Line) else Halt(0);
      for Field := 0 to 3 do
      begin
        PBuildMenuHitWords(Obj.ControlBounds)^[I, Hit, Field] := StrToInt(Copy(Line, 1, 5));
        Delete(Line, 1, 5);
      end;
    end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00030e4d }
procedure DrawBuildingPreview;
type
  TBuildPreviewFrameView = packed record
    Height, Width, XorX, XorY, AndX, AndY, Lift, ShiftX: Integer;
    Pad10: array[0..7] of Byte;
  end;
  TBuildPreviewFrames = array[0..672] of TBuildPreviewFrameView;
  PBuildPreviewFrames = ^TBuildPreviewFrames;
  TBuildPreviewDefinitionView = packed record
    Pad00: array[0..3] of Byte;
    FirstTile, Cols, Rows, Other: Word;
    Pad0C: Word;
    Bank: Word;
  end;
  TBuildPreviewDefinitions = array[0..126] of TBuildPreviewDefinitionView;
  PBuildPreviewDefinitions = ^TBuildPreviewDefinitions;
  { shortcut: observed read-only prefix; recover the full bank before adding bounds. }
  TBuildMenuSourceDCs = array[0..15] of Word;
var
  Dest: Word;
  CenterX, CenterY, ClipWidth, ClipHeight: Integer;
  FirstTile, Other, Pad10: Word;
  I, J: Integer;
  Cols, Rows: Word;
  Sum, WholeWidth, WholeHeight, XBase, YBase: Integer;
  Tile: Word;
  Kind: Byte;
  Defs: PBuildPreviewDefinitions absolute MAP.TileRenderDefinitionsPtr;
  Frames: PBuildPreviewFrames absolute MAP.BuildingPositionPointerStorage;
  Selection: Byte absolute MAP.SelectedConstructionKindStorage;
{$F-}
{ ADDRESS: MAIN 0x00030b9a }
procedure BlitBuildPreviewTile(Tile, Bank: Word; X, Y: Integer);
var
  LeftClip, RightClip, TopClip, BottomClip, W, H: Integer;
  Frames: PBuildPreviewFrames absolute MAP.BuildingPositionPointerStorage;
  Sources: TBuildMenuSourceDCs absolute MAP.PalmAtlasDC;
begin
  LeftClip := GFX.ClampNonNegative(-X);
  TopClip := GFX.ClampNonNegative(-Y);
  W := Frames^[Tile].Width;
  H := Frames^[Tile].Height;
  RightClip := GFX.ClampNonNegative(X + W - ClipWidth);
  BottomClip := GFX.ClampNonNegative(Y + H - ClipHeight);
  X := Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + X + LeftClip;
  Y := Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + Y + TopClip;
  W := W - LeftClip - RightClip;
  H := H - TopClip - BottomClip;
  if W = 62 then
  begin
    WinProcs.BitBlt(Dest, X, Y, 32, H, Sources[Bank],
      Frames^[Tile].AndX, Frames^[Tile].AndY + TopClip, $008800C6);
    WinProcs.BitBlt(Dest, X, Y, 32, H, Sources[Bank],
      Frames^[Tile].XorX, Frames^[Tile].XorY + TopClip, $00660046);
    WinProcs.BitBlt(Dest, X + 30, Y, 32, H, Sources[Bank],
      Frames^[Tile].AndX + 30, Frames^[Tile].AndY + TopClip, $008800C6);
    WinProcs.BitBlt(Dest, X + 30, Y, 32, H, Sources[Bank],
      Frames^[Tile].XorX + 30, Frames^[Tile].XorY + TopClip, $00660046);
  end
  else if (W > 0) and (H > 0) then
  begin
    WinProcs.BitBlt(Dest, X, Y, W, H, Sources[Bank],
      Frames^[Tile].AndX + LeftClip, Frames^[Tile].AndY + TopClip, $008800C6);
    WinProcs.BitBlt(Dest, X, Y, W, H, Sources[Bank],
      Frames^[Tile].XorX + LeftClip, Frames^[Tile].XorY + TopClip, $00660046);
  end;
end;
{$F+}
begin
  GFX.CacheBitmapCanvasHandles;
  Dest := Obj.MenuImage.Canvas.Handle;
  Kind := Selection;
  DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Kind)^, 0);
  FirstTile := Defs^[Kind].FirstTile;
  Other := Defs^[Kind].Other;
  ClipWidth := Obj.ControlBounds^[Obj.LayoutIndex, 9].Right - Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + 1;
  ClipHeight := Obj.ControlBounds^[Obj.LayoutIndex, 9].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + 1;
  CenterX := Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + ClipWidth div 2;
  CenterY := Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + ClipHeight div 2;
  Cols := Defs^[Kind].Cols;
  Rows := Defs^[Kind].Rows;
  Sum := Cols + Rows;
  WholeWidth := Sum * 31;
  WholeHeight := Sum * 16 + Frames^[FirstTile].Lift;
  XBase := (ClipWidth - WholeWidth) div 2;
  YBase := (ClipHeight - WholeHeight) div 2 + Frames^[FirstTile].Lift;
  for I := 0 to Cols - 1 do
    for J := 0 to Rows - 1 do
    begin
      Tile := FirstTile + Word(I) + Word(J) * Cols;
      BlitBuildPreviewTile(Tile, Defs^[Kind].Bank,
        (Integer(Rows) - 1 - J + I) * 31 + XBase + Frames^[Tile].ShiftX,
        YBase - Frames^[Tile].Lift + (I + J) * 16);
    end;
end;

{ ADDRESS: MAIN 0x000310a9 }
procedure DrawBuildingPreviewBackground;
type
  TBuildPreviewBackgroundRule = packed record
    Pad00: array[0..13] of Byte;
    PreviewBackgroundSelector: Word;
    Pad10: array[0..3] of Byte;
  end;
  { Native allocator and release both use 2540 bytes for these 127 records. }
  TBuildPreviewBackgroundRules = array[0..126] of TBuildPreviewBackgroundRule;
  PBuildPreviewBackgroundRules = ^TBuildPreviewBackgroundRules;
var
  Src, Dest: Word;
  Selected: Integer absolute MAP.SelectedConstructionKindStorage;
  Bank: PBuildPreviewBackgroundRules absolute MAP.BuildingAttributesPtr;
begin
  if Bank^[Selected].PreviewBackgroundSelector = 0 then
    Src := Graphics.TBitmap(Obj.MenuBitmaps[1]).Canvas.Handle
  else
    Src := Graphics.TBitmap(Obj.MenuBitmaps[0]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Right - Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x000311ce }
procedure RestoreBuildMenuControlBitmap;
var
  Src, Dest: Word;
begin
  case Obj.LayoutIndex of
    1: Src := Graphics.TBitmap(Obj.MenuBitmaps[2]).Canvas.Handle;
    2: Src := Graphics.TBitmap(Obj.MenuBitmaps[3]).Canvas.Handle;
  end;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top + 1,
    Src, Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031374 }
procedure RestoreBuildRotationButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.MenuBitmaps[5]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Right - Obj.ControlBounds^[Obj.LayoutIndex, 10].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 10].Top + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031468 }
procedure FillBuildMenuRect;
var
  Src, Dest: Word;
begin
  case Obj.LayoutIndex of
    1: Src := Graphics.TBitmap(Obj.MenuBitmaps[2]).Canvas.Handle;
    2: Src := Graphics.TBitmap(Obj.MenuBitmaps[3]).Canvas.Handle;
  end;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1,
    Src, X0, Y0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031502 }
procedure DrawBuildMenuControlText(Mode: ShortInt; Flag, Font: Word; Text: string; var Obj: TBuildMenuHit);
begin
  RestoreBuildMenuControlBitmap(Mode, Obj);
  GFX.DrawBitmapText(Pointer(Obj.MenuImage), Font,
    Obj.ControlBounds^[Obj.LayoutIndex, Mode].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, Mode].Top - 1,
    Obj.ControlBounds^[Obj.LayoutIndex, Mode].Right - Obj.ControlBounds^[Obj.LayoutIndex, Mode].Left,
    0, Flag, Text);
end;

{ ADDRESS: MAIN 0x000315e1 }
procedure DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string; var Obj: TBuildMenuHit);
begin
  GFX.DrawBitmapText(Pointer(TBaumenue(@Obj).Baumenuebild), 9,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left, 0, 1,
      Caption);
end;

{ ADDRESS: MAIN 0x000316c8 }
procedure DrawSelectedBuildingDetails;
type
  TBuildMenuChoiceWords = array[9..20, 0..19, 0..3] of Integer;
  PBuildMenuChoiceWords = ^TBuildMenuChoiceWords;
  TBuildMenuLongNames = array[0..126] of string[255];
  PBuildMenuLongNames = ^TBuildMenuLongNames;
  TBuildMenuCategories = array[0..7] of string[255];
  PBuildMenuCategories = ^TBuildMenuCategories;
  TBuildMenuPriceView = GFX.TBuildingPriceView;
  TBuildMenuPriceRows = array[0..126] of TBuildMenuPriceView;
  PBuildMenuPriceRows = ^TBuildMenuPriceRows;
  TBuildMenuAttributeView = packed record
    Pad00: Word;
    BuildTime: Integer;
    Category: Word;
    Capacity: Integer;
    Pad08: array[0..11] of Byte;
  end;
  TBuildMenuAttributes = array[0..126] of TBuildMenuAttributeView;
  PBuildMenuAttributes = ^TBuildMenuAttributes;
var
  Selection: Word absolute MAP.SelectedConstructionKindStorage;
begin
  Obj.CanRotateChoice := 0;
  case Obj.BuildMode of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        if PBuildMenuChoiceWords(Obj.ChoiceVariants)^[Obj.BuildMode, Obj.SelectedChoice[Obj.BuildMode], 1] <> -1 then
          Obj.CanRotateChoice := 1;
        if Obj.CanRotateChoice <> 0 then
          Selection := PBuildMenuChoiceWords(Obj.ChoiceVariants)^[Obj.BuildMode, Obj.SelectedChoice[Obj.BuildMode],
            Obj.ChoiceRotation[Obj.BuildMode]]
        else
          Selection := PBuildMenuChoiceWords(Obj.ChoiceVariants)^[Obj.BuildMode, Obj.SelectedChoice[Obj.BuildMode], 0];
      end;
  end;
  DrawBuildMenuControlText(11, 1, 10, PBuildMenuLongNames(MAP.BuildingLongNamesPtr)^[Selection], Obj);
  DrawBuildMenuControlText(14, 2, 9, GFX.FormatScaledInteger(PBuildMenuPriceRows(
    MAP.BuildingPricesPtr)^[Selection]
    .BasePrice), Obj);
  DrawBuildMenuControlText(17, 2, 9, IntToStr(PBuildMenuAttributes(MAP.BuildingAttributesPtr)^[
    Selection].BuildTime), Obj);
  DrawBuildMenuControlText(18, 0, 9,
  PBuildMenuCategories(MAP.BuildingCategoryNamesPtr)^[PBuildMenuAttributes(
    MAP.BuildingAttributesPtr)^[Selection]
    .Category], Obj);
  DrawBuildMenuControlText(20, 2, 9, GFX.FormatScaledInteger(PBuildMenuPriceRows(
    MAP.BuildingPricesPtr)^[Selection]
    .MaintenanceCost), Obj);
  DrawBuildMenuControlText(26, 2, 9, GFX.FormatScaledInteger(PBuildMenuPriceRows(
    MAP.BuildingPricesPtr)^[Selection]
    .RevenueRate), Obj);
  DrawBuildMenuControlText(23, 2, 9, IntToStr(PBuildMenuAttributes(MAP.BuildingAttributesPtr)^[
    Selection].Capacity), Obj);
  DrawBuildingPreviewBackground(Obj);
  DrawBuildingPreview(Obj);
  if Obj.CanRotateChoice <> 0 then RestoreBuildRotationButton(Obj);
end;

{ ADDRESS: MAIN 0x00031917 }
procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string; var Obj: TBuildMenuHit);
const ChoiceRowHeight = 15;
var
  Y: Integer;
begin
  Y := Obj.ControlBounds^[Obj.LayoutIndex, 8].Top + 2 + Row * ChoiceRowHeight;
  FillBuildMenuRect(Obj.ControlBounds^[Obj.LayoutIndex, 8].Left, Y + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 8].Right, Y + ChoiceRowHeight, Obj);
  if Selected <> 0 then
    GFX.DrawBitmapText(Pointer(Obj.MenuImage), 10,
      Obj.ControlBounds^[Obj.LayoutIndex, 8].Left + 2, Y, 200, 0, 0, Text)
  else
    GFX.DrawBitmapText(Pointer(Obj.MenuImage), 9,
      Obj.ControlBounds^[Obj.LayoutIndex, 8].Left + 2, Y, 200, 0, 0, Text);
end;

{ ADDRESS: MAIN 0x00031a43 }
procedure DrawBuildMenuChoiceList;
type
  TVisibleRowCounts = packed record
    Prefix: array[0..$C9] of Byte;
    Rows: array[1..2] of Integer;
  end;
  TChoiceVariants = array[0..3] of Integer;
  TBuildMenuChoices = array[9..20, 0..19] of TChoiceVariants;
  PBuildMenuChoices = ^TBuildMenuChoices;
  TBuildMenuNames = array[0..126] of string[255];
  PBuildMenuNames = ^TBuildMenuNames;
var
  Index, Row: Integer;
  Limits: TVisibleRowCounts absolute DATEN.Data1400;
begin
  case Obj.BuildMode of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        Row := 0;
        Index := Obj.FirstVisibleChoice^[Obj.BuildMode];
        while (Limits.Rows[Obj.LayoutIndex] > Row) and
              (Integer(Obj.ChoiceCounts^[Obj.BuildMode]) > Index) do
        begin
          if Obj.SelectedChoice[Obj.BuildMode] = Index then
            DrawBuildChoiceRow(Row, 1,
              PBuildMenuNames(MAP.BuildingShortNamesPtr)^[PBuildMenuChoices(Obj.ChoiceVariants)^[Obj.BuildMode,
            Index][0]], Obj)
          else
            DrawBuildChoiceRow(Row, 0,
              PBuildMenuNames(MAP.BuildingShortNamesPtr)^[PBuildMenuChoices(Obj.ChoiceVariants)^[Obj.BuildMode,
            Index][0]], Obj);
          Inc(Row);
          Inc(Index);
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00031b5e }
procedure DrawBuildMenuModeLabels;
type
  TBuildMenuText = string[255];
  PBuildMenuText = ^TBuildMenuText;
  TBuildMenuModeTexts = array[9..20] of TBuildMenuText;
  PBuildMenuModeTexts = ^TBuildMenuModeTexts;
  TBuildMenuCurrencyView = packed record
    Pad00: array[0..3] of Byte;
    Text: PBuildMenuText;
    Pad08: array[0..11] of Byte;
  end;
var
  Currency: TBuildMenuCurrencyView absolute MAP.SharedTextPointerStorage;
begin
  DrawBuildMenuControlText(3, 1, 1, PBuildMenuModeTexts(Obj.ModeCaptions)^[Obj.BuildMode], Obj);
  DrawBuildMenuControlText(13, 0, 9, Obj.ControlCaptions^[0], Obj);
  DrawBuildMenuControlText(15, 0, 9, Currency.Text^, Obj);
  DrawBuildMenuControlText(16, 0, 9, Obj.ControlCaptions^[1], Obj);
  DrawBuildMenuControlText(19, 0, 9, Obj.ControlCaptions^[2], Obj);
  DrawBuildMenuControlText(21, 0, 9, Obj.ControlCaptions^[3], Obj);
  DrawBuildMenuControlText(22, 0, 9, Obj.ControlCaptions^[4], Obj);
  DrawBuildMenuControlText(24, 0, 9, Obj.ControlCaptions^[5], Obj);
  case Obj.BuildMode of
    9, 10: DrawBuildMenuControlText(25, 0, 9, Obj.ControlCaptions^[6], Obj);
  else
    DrawBuildMenuControlText(25, 0, 9, Obj.ControlCaptions^[7], Obj);
  end;
  DrawBuildMenuControlText(27, 0, 9, Obj.ControlCaptions^[3], Obj);
  DrawBuildMenuButtonLabel(30, Obj.ControlCaptions^[9], Obj);
  DrawBuildMenuButtonLabel(28, Obj.ControlCaptions^[8], Obj);
  DrawBuildMenuChoiceList(Obj);
end;

{ ADDRESS: MAIN 0x00031cff }
procedure RestoreBuildMenuCloseButton;
begin
  RestoreBuildMenuControlBitmap(1, PBuildMenuHit(Menu)^);
end;

{ ADDRESS: MAIN 0x00031d12 }
procedure ReleaseBuildRotationButton;
begin
  RestoreBuildRotationButton(PBuildMenuHit(Menu)^);
end;

{ ADDRESS: MAIN 0x00031d23 }
procedure RestoreBuildMenuKeepToolButton(var Obj: TBuildMenuHit);
begin
  RestoreBuildMenuControlBitmap($1E, Obj);
  DrawBuildMenuButtonLabel($1E, Obj.ControlCaptions^[9], Obj);
end;

{ ADDRESS: MAIN 0x00031d50 }
procedure RestoreBuildMenuCancelButton(var Obj: TBuildMenuHit);
begin
  RestoreBuildMenuControlBitmap($1C, Obj);
  DrawBuildMenuButtonLabel($1C, Obj.ControlCaptions^[8], Obj);
end;

{ ADDRESS: MAIN 0x00031d7d }
procedure DrawPressedBuildMenuCloseButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Right - Obj.ControlBounds^[Obj.LayoutIndex, 1].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 1].Top + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031e6d }
procedure DrawPressedBuildRotationButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.MenuBitmaps[6]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Right - Obj.ControlBounds^[Obj.LayoutIndex, 10].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 10].Top + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031f61 }
procedure DrawPressedBuildMenuKeepToolButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.MenuBitmaps[4]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Right - Obj.ControlBounds^[Obj.LayoutIndex, 30].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 30].Top + 1,
    Src, 0, 0, $00CC0020);
  DrawBuildMenuButtonLabel($1F, Obj.ControlCaptions^[9], Obj);
end;

{ ADDRESS: MAIN 0x00032069 }
procedure DrawPressedBuildMenuCancelButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.MenuBitmaps[4]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Right - Obj.ControlBounds^[Obj.LayoutIndex, 28].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 28].Top + 1,
    Src, 0, 0, $00CC0020);
  DrawBuildMenuButtonLabel($1D, Obj.ControlCaptions^[8], Obj);
end;

{ ADDRESS: MAIN 0x00032171 }
procedure DrawPressedBuildScrollUpButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.MenuBitmaps[7]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Right - Obj.ControlBounds^[Obj.LayoutIndex, 4].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 4].Top + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00032265 }
procedure RestoreBuildScrollUpButton;
begin
  RestoreBuildMenuControlBitmap(4, PBuildMenuHit(@Menu)^);
end;

{ ADDRESS: MAIN 0x00032278 }
procedure DrawPressedBuildScrollDownButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.MenuBitmaps[8]).Canvas.Handle;
  Dest := Obj.MenuImage.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Right - Obj.ControlBounds^[Obj.LayoutIndex, 6].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 6].Top + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x0003236c }
procedure RestoreBuildScrollDownButton;
begin
  RestoreBuildMenuControlBitmap(6, PBuildMenuHit(@Menu)^);
end;

{ ADDRESS: MAIN 0x0003237f }
procedure SelectBuildChoiceAtListY(ListY: Integer; var Obj: TBuildMenuHit);
const ChoiceRowHeight = 15;
begin
  ListY := ListY div ChoiceRowHeight;
  ListY := Obj.FirstVisibleChoice^[Obj.BuildMode] + ListY;
  if (ListY >= 0) and (Obj.SelectableCount[Obj.BuildMode] - 1 >= ListY) then begin
    Obj.SelectedChoice[Obj.BuildMode] := ListY;
    DrawBuildMenuChoiceList(Obj);
    DrawSelectedBuildingDetails(Obj);
  end;
end;

{ ADDRESS: MAIN 0x000323f8 }
procedure AddBuildMenuChoice;
type
  TBuildMenuModeMap = packed record
    Prefix: array[0..$45] of Byte;
    Modes: array[0..11] of Integer;
  end;
  TBuildMenuKindView = packed record
    Prefix: array[0..9] of Byte;
    Kind: Word;
    Tail: array[0..7] of Byte;
  end;
  TBuildMenuKindBank = array[0..126] of TBuildMenuKindView;
  PBuildMenuKindBank = ^TBuildMenuKindBank;
  TBuildMenuAlternateChoiceView = packed record
    Pad00, Alternate: Word;
    Tail: array[0..11] of Byte;
  end;
  TBuildMenuAlternates = array[0..126] of TBuildMenuAlternateChoiceView;
  PBuildMenuAlternates = ^TBuildMenuAlternates;
  TBuildMenuChoices = array[9..20, 0..19, 0..3] of Integer;
  PBuildMenuChoices = ^TBuildMenuChoices;
var
  Mode: Integer;
  ModeMap: TBuildMenuModeMap absolute DATEN.RenderOptionStorage;
begin
  Mode := ModeMap.Modes[PBuildMenuKindBank(MAP.BuildingAttributesPtr)^[BuildingKind].Kind];
  if Obj.ChoiceCounts^[Mode] < 20 then
  begin
    PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 0] := BuildingKind;
    case BuildingKind of
    113, 117, 88, 92, 96, 100, 104:
    begin
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 1] := BuildingKind + 1;
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 2] := BuildingKind + 2;
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 3] := BuildingKind + 3;
    end;
    else if PBuildMenuAlternates(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Alternate <> BuildingKind then
    begin
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 1] :=
        PBuildMenuAlternates(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Alternate;
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 2] := BuildingKind;
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 3] :=
        PBuildMenuAlternates(MAP.TileRenderDefinitionsPtr)^[BuildingKind].Alternate;
    end
    else
    begin
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 1] := -1;
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 2] := -1;
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Obj.ChoiceCounts^[Mode], 3] := -1;
    end;
    end;
    Inc(Obj.ChoiceCounts^[Mode]);
    Inc(Obj.SelectableCount[Mode]);
  end;
end;

{ ADDRESS: MAIN 0x000326b9 }
procedure RemoveBuildMenuChoice;
type
  TBuildMenuModeMap = packed record
    Prefix: array[0..$45] of Byte;
    Modes: array[0..11] of Integer;
  end;
  TBuildMenuKindView = packed record
    Prefix: array[0..9] of Byte;
    Kind: Word;
    Tail: array[0..7] of Byte;
  end;
  TBuildMenuKindBank = array[0..126] of TBuildMenuKindView;
  PBuildMenuKindBank = ^TBuildMenuKindBank;
  TBuildMenuChoices = array[9..20, 0..19, 0..3] of Integer;
  PBuildMenuChoices = ^TBuildMenuChoices;
var
  Mode, Found, I: Integer;
  Obj: TBuildMenuHit absolute MenuState;
  ModeMap: TBuildMenuModeMap absolute DATEN.RenderOptionStorage;
begin
  Found := 255;
  Mode := ModeMap.Modes[PBuildMenuKindBank(MAP.BuildingAttributesPtr)^[BuildingKind].Kind];
  for I := 0 to Integer(Obj.ChoiceCounts^[Mode]) - 1 do
    if (BuildingKind = PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 0]) or
       (BuildingKind = PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 1]) or
       (BuildingKind = PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 2]) or
       (BuildingKind = PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 3]) then
    begin
      Found := I;
      I := Integer(Obj.ChoiceCounts^[Mode]) - 1;
    end;
  if Found <> 255 then
  begin
    for I := Found to Integer(Obj.ChoiceCounts^[Mode]) - 2 do
    begin
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 0] := PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I + 1, 0];
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 1] := PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I + 1, 1];
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 2] := PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I + 1, 2];
      PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I, 3] := PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, I + 1, 3];
    end;
    PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 0] := -1;
    PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 1] := -1;
    PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 2] := -1;
    PBuildMenuChoices(Obj.ChoiceVariants)^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 3] := -1;
    Dec(Obj.ChoiceCounts^[Mode]);
    Dec(Obj.SelectableCount[Mode]);
    Obj.SelectedChoice[Mode] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000329f7 }
procedure RefreshSelectedBuildingPreview(var Menu);
begin
  DrawSelectedBuildingDetails(PBuildMenuHit(@Menu)^);
  TBaumenue(@Menu).Baumenuebild.Refresh;
end;

{ ADDRESS: MAIN 0x00032a17 }
procedure RefreshBuildMenuForActiveTool;
begin
  Obj.BuildMode := Byte(MAP.ActiveMapToolMode);
  Obj.MainMenuItem := MAP.MainMenuItemIndex;
  case Obj.BuildMode of
    10, 18, 14: Obj.LayoutIndex := 2;
  else
    Obj.LayoutIndex := 1;
  end;
  Obj.PressedControl := 0;
  Obj.MenuImage.Width := Obj.ControlBounds^[Obj.LayoutIndex, 0].Right + 1;
  Obj.MenuImage.Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;
  Obj.MenuImage.Left := 0;
  Obj.MenuImage.Top := 0;
  RestoreBuildMenuControlBitmap(0, Obj);
  DrawBuildMenuModeLabels(Obj);
  DrawSelectedBuildingDetails(Obj);
  Obj.MenuImage.Refresh;
end;

{ ADDRESS: MAIN 0x00032b01 }
procedure ShowBuildMenuForActiveTool;
begin
  Obj.BuildMode := Byte(MAP.ActiveMapToolMode);
  Obj.MainMenuItem := MAP.MainMenuItemIndex;
  case Obj.BuildMode of
    10, 18, 14: Obj.LayoutIndex := 2;
  else
    Obj.LayoutIndex := 1;
  end;
  Obj.PressedControl := 0;
  TBaumenue(@Obj).Width := Obj.ControlBounds^[Obj.LayoutIndex, 0].Right + 1;
  Obj.MenuImage.Width := Obj.ControlBounds^[Obj.LayoutIndex, 0].Right + 1;
  Obj.MenuImage.Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;
  Obj.MenuImage.Left := 0;
  Obj.MenuImage.Top := 0;
  RestoreBuildMenuControlBitmap(0, Obj);
  DrawBuildMenuModeLabels(Obj);
  DrawSelectedBuildingDetails(Obj);
  Obj.MenuImage.Refresh;
  TBaumenue(@Obj).BringToFront;
  Obj.ActiveToolLayoutShown := 1;
  TBaumenue(@Obj).Left := GFX.MinInt32(TBaumenue(@Obj).Left,
    Integer(MAP.DisplayWidth) - TBaumenue(@Obj).Width - 1);
  TBaumenue(@Obj).Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(13);
end;

{ ADDRESS: MAIN 0x00032c71 }
procedure TBaumenue.CollapseBuildMenu;
begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($E);
  Height := 0;
  PBuildMenuHit(Self)^.ActiveToolLayoutShown := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00032d12 }
procedure TBaumenue.FormCreate;
type TBuildMenuGameDirectoryPath = string[144];
{ Native capacity145 includes the existing prefix and following layout padding. }
var Path: TBuildMenuGameDirectoryPath absolute MAP.BitmapPathHead;
begin
  PBuildMenuHit(Self)^.MenuBitmaps[0] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[1] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[2] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[3] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[4] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[5] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[6] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[7] := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps[8] := Graphics.TBitmap.Create;
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[0]).LoadFromFile(Path + 'backgras.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[1]).LoadFromFile(Path + 'backsand.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[2]).LoadFromFile(Path + 'bauwin1.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[3]).LoadFromFile(Path + 'bauwin2.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[4]).LoadFromFile(Path + 'bmbutpre.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[5]).LoadFromFile(Path + 'bmdrehbu.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[6]).LoadFromFile(Path + 'bmdrbupr.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[7]).LoadFromFile(Path + 'bmuppres.BMP');
  Graphics.TBitmap(PBuildMenuHit(Self)^.MenuBitmaps[8]).LoadFromFile(Path + 'bmdownpr.BMP');
end;

{ ADDRESS: MAIN 0x00032fa2 }
procedure InitializeBuildMenu;
var
  Index: Byte;
begin
  GetMem(Obj.ChoiceCounts, 12);
  GetMem(Obj.ChoiceVariants, 1920);
  GetMem(Obj.ControlCaptions, SizeOf(TBuildMenuStrings));
  GetMem(Obj.ModeCaptions, 3072);
  GetMem(Obj.ControlBounds, SizeOf(TBuildMenuHitTable));
  LoadBuildMenuCaptionsAndBounds(Obj);
  GetMem(Obj.FirstVisibleChoice, SizeOf(TBuildMenuModeWords));
  for Index := 9 to 20 do
  begin
    Obj.SelectedChoice[Index] := 0;
    Obj.ChoiceRotation[Index] := 0;
    Obj.SelectableCount[Index] := Obj.ChoiceCounts^[Index];
    Obj.FirstVisibleChoice^[Index] := 0;
  end;
  Obj.PressedControl := 0;
  TBaumenue(@Obj).Height := 0;
  TBaumenue(@Obj).Show;
  Obj.LayoutIndex := 2;
  Obj.MenuImage.Width := Obj.ControlBounds^[Obj.LayoutIndex, 0].Right + 1;
  Obj.MenuImage.Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;
  Obj.MenuImage.Left := 0;
  Obj.MenuImage.Top := 0;
  RestoreBuildMenuControlBitmap(0, Obj);
  Obj.ActiveToolLayoutShown := 0;
  TBaumenue(@Obj).Top := (Integer(MAP.DisplayHeight) - 480) div 2 + 59;
  TBaumenue(@Obj).Left := Integer(MAP.DisplayWidth) - TBaumenue(@Obj).Width - 1;
end;

{ ADDRESS: MAIN 0x00033175 }
procedure TBaumenue.FormDestroy;
begin
  PBuildMenuHit(Self)^.MenuBitmaps[0].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[1].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[2].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[3].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[4].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[5].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[6].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[7].Free;
  PBuildMenuHit(Self)^.MenuBitmaps[8].Free;
end;

{ ADDRESS: MAIN 0x00033203 }
procedure ReleaseBuildMenuTables(var Obj: TBuildMenuHit);
begin
  FreeMem(Obj.FirstVisibleChoice, SizeOf(TBuildMenuModeWords));
  FreeMem(Obj.ChoiceCounts, SizeOf(TBuildMenuModeBytes));
  FreeMem(Obj.ChoiceVariants, $0780);
  FreeMem(Obj.ControlCaptions, SizeOf(TBuildMenuStrings));
  FreeMem(Obj.ModeCaptions, $0C00);
  FreeMem(Obj.ControlBounds, SizeOf(TBuildMenuHitTable));
  TBaumenue(@Obj).Hide;
end;

{ ADDRESS: MAIN 0x00033290 }
procedure TBaumenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    $70..$7B, $31..$39, $13:
      SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
    $27: begin
      MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[PBuildMenuHit(Self)^.BuildMode];
{$IFDEF ENGLISH}
      if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[10];
{$ENDIF}

{$IFDEF ENGLISH}
SESSION.ToggleSelectedModeButton
{$ELSE}
DATEN.ToggleSelectedModeButton
{$ENDIF}
;
    end;
    $25: begin
      MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[PBuildMenuHit(Self)^.BuildMode];
{$IFDEF ENGLISH}
      if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[10];
{$ENDIF}

{$IFDEF ENGLISH}
SESSION.ToggleSelectedModeButton
{$ELSE}
DATEN.ToggleSelectedModeButton
{$ENDIF}
;
    end;
    $1B: begin

{$IFDEF ENGLISH}
SESSION.DeactivateModeAndSelectDefault
{$ELSE}
DATEN.DeactivateModeAndSelectDefault
{$ENDIF}
(PBuildMenuHit(Self)^.MainMenuItem);
      CollapseBuildMenu;
    end;
    $0D: CollapseBuildMenu;
    $20: TControl(MAP.MainScreenFormPtr).BringToFront;
  end;
end;

{ ADDRESS: MAIN 0x00033350 }
procedure WriteBuildMenuState;
begin
  {$I-}
  BlockWrite(F, Obj.ChoiceCounts^, 12);
  BlockWrite(F, Obj.ChoiceVariants^, 1920);
  BlockWrite(F, Obj.BuildMode, 1);
  BlockWrite(F, Obj.MainMenuItem, 1);
  BlockWrite(F, Obj.SelectedChoice, 24);
  BlockWrite(F, Obj.SelectableCount, 24);
  BlockWrite(F, Obj.ChoiceRotation, 12);
  BlockWrite(F, Obj.CanRotateChoice, 1);
  BlockWrite(F, Obj.PressedControl, 1);
  BlockWrite(F, Obj.LayoutIndex, 1);
  BlockWrite(F, Obj.FirstVisibleChoice^, 24);
  BlockWrite(F, Obj.TitleDoubleClick, 1);
  BlockWrite(F, Obj.ActiveToolLayoutShown, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x000334a0 }
procedure ReadBuildMenuState;
begin
  {$I-}
  BlockRead(F, Obj.ChoiceCounts^, 12);
  BlockRead(F, Obj.ChoiceVariants^, 1920);
  BlockRead(F, Obj.BuildMode, 1);
  BlockRead(F, Obj.MainMenuItem, 1);
  BlockRead(F, Obj.SelectedChoice, 24);
  BlockRead(F, Obj.SelectableCount, 24);
  BlockRead(F, Obj.ChoiceRotation, 12);
  BlockRead(F, Obj.CanRotateChoice, 1);
  BlockRead(F, Obj.PressedControl, 1);
  BlockRead(F, Obj.LayoutIndex, 1);
  BlockRead(F, Obj.FirstVisibleChoice^, 24);
  BlockRead(F, Obj.TitleDoubleClick, 1);
  BlockRead(F, Obj.ActiveToolLayoutShown, 1);
  {$I+}
end;

{$IFNDEF ENGLISH}
{ ADDRESS: MAIN 0x000335f0 }
procedure SetMidiOutputVolume(VolumePercent: LongInt);
type
  TMidiVolumeStateView = packed record
    Pad00: array[0..21] of Byte;
    StereoVolume: LongInt;
  end;
var
  MidiResultCode: Word;
  MidiVolumePercent: LongInt absolute MAP.MidiVolumeBits;
  VolumeState: TMidiVolumeStateView absolute MAP.EndingMusicStateView;
begin
  MidiVolumePercent := VolumePercent;
  VolumeState.StereoVolume := MidiVolumePercent * $028F + (MidiVolumePercent * $028F) * $10000;
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID,
    VolumeState.StereoVolume);
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID + 1,
    VolumeState.StereoVolume);
end;

{ ADDRESS: MAIN 0x0003367e }
procedure UpdateMidiPlayback;
type
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..$1D5] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
  TMidiPlaybackStateView = packed record
    Prefix: array[0..7] of Byte;
    TrackEnabledFlags: array[0..6] of Byte;
    Pad0F: Byte;
    SelectedTrackIndex: Integer;
    LastPlaybackPosition: LongInt;
  end;
var
  PreviousTrackIndex: Integer;
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
  PlaybackState: TMidiPlaybackStateView absolute MAP.EndingMusicStateView;
begin
  if DATEN.MusicOptionBytes[1] <> 0 then
  begin
    if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position = PlaybackState.LastPlaybackPosition then
    begin
      PreviousTrackIndex := PlaybackState.SelectedTrackIndex;
      Inc(PlaybackState.SelectedTrackIndex);
      if PlaybackState.SelectedTrackIndex > 6 then PlaybackState.SelectedTrackIndex := 0;
      while (PlaybackState.TrackEnabledFlags[PlaybackState.SelectedTrackIndex] = 0) and (PreviousTrackIndex <>
        PlaybackState.SelectedTrackIndex) do
      begin
        Inc(PlaybackState.SelectedTrackIndex);
        if PlaybackState.SelectedTrackIndex > 6 then PlaybackState.SelectedTrackIndex := 0;
      end;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[PlaybackState.SelectedTrackIndex];
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    end;
    PlaybackState.LastPlaybackPosition := THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position;
  end;
end;

{ ADDRESS: MAIN 0x000337de }
procedure ResetMidiPlaylist;
type
  TMidiPlaylistResetView = packed record
    Pad00: array[0..7] of Byte;
    TrackEnabledFlags: array[0..6] of Byte;
    Pad0F: Byte;
    SelectedTrackIndex: Integer;
    LastPlaybackPosition: LongInt;
    Pad16: array[0..3] of Byte;
  end;
var
  TrackIndex: Integer;
  { EndingMusicStateView begins two bytes after SelectedHighScoreCategory because of word alignment. }
  PlaylistState: TMidiPlaylistResetView absolute MAP.EndingMusicStateView;
begin
  for TrackIndex := 0 to 6 do PlaylistState.TrackEnabledFlags[TrackIndex] := 1;
  PlaylistState.SelectedTrackIndex := 0;
  PlaylistState.LastPlaybackPosition := 12345;
  if DATEN.MusicOptionBytes[1] <> 0 then begin end;
end;

{ ADDRESS: MAIN 0x00033814 }
procedure CloseMidiPlayer;
begin
  if DATEN.MusicOptionBytes[1] <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  end;
end;

{ ADDRESS: MAIN 0x00033850 }
procedure StartMusicPlayback;
type
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..$1D5] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
  TMidiPlaybackPositionView = packed record
    Prefix: array[0..15] of Byte;
    SelectedTrackIndex: Integer;
    LastPlaybackPosition: LongInt;
  end;
var
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
  PlaybackPosition: TMidiPlaybackPositionView absolute MAP.EndingMusicStateView;
begin
  if DATEN.MusicOptionBytes[1] = 0 then
  begin
    PlaybackPosition.LastPlaybackPosition := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
      Playlist.TrackFileNames[PlaybackPosition.SelectedTrackIndex];
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    DATEN.MusicOptionBytes[1] := 1;
  end;
end;

{ ADDRESS: MAIN 0x000338c5 }
procedure StopMusicPlayback;
begin
  if DATEN.MusicOptionBytes[1] <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
    DATEN.MusicOptionBytes[1] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000338f6 }
procedure WriteStateHook;
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{ ADDRESS: MAIN 0x000338fd }
procedure ReadStateHook;
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{$ENDIF}
{ ADDRESS: MAIN 0x00033904 }
procedure UpdateHoveredMainMenuItem;
type
  TMainMenuBoundsView = packed record
    Prefix: array[0..21] of Byte;
    Rows: array[0..22, 0..1] of Integer;
  end;
var
  Index: ShortInt;
  Ranges: TMainMenuBoundsView absolute DATEN.SlopeAndDisplayStorage;
begin
{$IFDEF ENGLISH}
  MAP.MainMenuItemIndex := GetMainMenuItemUnderCursor;
{$ELSE}
  MAP.MainMenuItemIndex := 23;
  for Index := 0 to 22 do
    if (Ranges.Rows[Index, 0] <= MAP.PointerInput.MouseX) and
       (Ranges.Rows[Index, 1] >= MAP.PointerInput.MouseX) then
    begin
      MAP.MainMenuItemIndex := Index;
      Index := 22;
    end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0003394e }
function GetMainMenuItemUnderCursor: ShortInt;
type
  TMainMenuBoundsView = packed record
    Prefix: array[0..21] of Byte;
    Rows: array[0..22, 0..1] of Integer;
  end;
var
  Index: ShortInt;
{$IFDEF ENGLISH}
  MenuItem: ShortInt;
{$ENDIF}
  Ranges: TMainMenuBoundsView absolute DATEN.SlopeAndDisplayStorage;
begin
{$IFDEF ENGLISH}
  MenuItem := 23;
{$ELSE}
  GetMainMenuItemUnderCursor := 23;
{$ENDIF}
  for Index := 0 to 22 do
    if (Ranges.Rows[Index, 0] <= MAP.PointerInput.MouseX) and
       (Ranges.Rows[Index, 1] >= MAP.PointerInput.MouseX) then
    begin
{$IFDEF ENGLISH}
      MenuItem := Index;
{$ELSE}
      GetMainMenuItemUnderCursor := Index;
{$ENDIF}
      Index := 22;
    end;
{$IFDEF ENGLISH}
  if (DATEN.ScenarioIndex = 10) and (MenuItem = 10) then
    MenuItem := 23;
  GetMainMenuItemUnderCursor := MenuItem;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0003399a }
procedure ClearMouseHistoryHold;
type
  TBuildMenuFlags = set of 0..7;
begin
  MAP.HoldMouseHistory := 0;
  if 3 in TBuildMenuFlags(MAP.PointerInput.ShiftBits) then
    case MAP.ActiveMapToolMode of
      $10: ;
    end;
end;

{ ADDRESS: MAIN 0x000339b3 }
procedure UpdateHoveredMapTile;
begin
  ReadCursorMapCell(MAP.HoveredTileX);
end;

{$F-}
{ ADDRESS: MAIN 0x000339c2 }
procedure ScreenPointToMapCell(Y, X: Integer; var OutputPoint);
type
  TBuildMenuMapForm = packed record
    Prefix: array[0..$183] of Byte;
    Image: TImage;
  end;
  PBuildMenuMapForm = ^TBuildMenuMapForm;
  TBuildMenuColumnOffsets = array[0..3, 0..1, 0..19] of Integer;
  PBuildMenuColumnOffsets = ^TBuildMenuColumnOffsets;
  TBuildMenuRowOffsets = array[0..3, 0..1, 0..26] of Integer;
  PBuildMenuRowOffsets = ^TBuildMenuRowOffsets;
  TBuildMenuStepOffsets = array[0..3, 0..1] of Integer;
  PBuildMenuStepOffsets = ^TBuildMenuStepOffsets;
  TBuildMenuTerrainMap = array[0..3, 0..18] of Byte;
  PBuildMenuTerrainMap = ^TBuildMenuTerrainMap;
  TBuildMenuFrames = array[0..18, 0..5] of Integer;
  PBuildMenuFrames = ^TBuildMenuFrames;
  TBuildMenuHeightOffsets = packed record
    Prefix: array[0..7] of Byte;
    Values: array[0..16] of Integer;
  end;
var
  Column, YOffset, Top, PixelY, PixelX, NextParity, Parity, MouseY: Integer;
  WorldX, WorldY, Height, Terrain, HeightPixels: Integer;
  Found: Boolean;
  ResultPoint: TPoint absolute OutputPoint;
  Heights: TBuildMenuHeightOffsets absolute DATEN.RenderOptionStorage;
begin
  X := X - TControl(MAP.MainScreenFormPtr).Left - PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Left;
  X := GFX.MaxInt32(0, X);
  X := GFX.MinInt32(PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Width, X);
  Y := Y - TControl(MAP.MainScreenFormPtr).Top - PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Top;
  Y := GFX.MaxInt32(0, Y);
  Y := GFX.MinInt32(PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Height, Y);
  Column := X div 32;
  GFX.CacheBitmapCanvasHandles;
  MouseY := Y;
  Parity := (Column mod 2 + Integer(MAP.ViewportParityBias)) mod 2;
  Found := False;
  YOffset := -16;
  WorldX := PBuildMenuColumnOffsets(MAP.ColumnTileXOffsetsPtr)^[DATEN.MapFacing, Parity, Column] +
    MAP.ViewportOriginXSigned +
    PBuildMenuRowOffsets(MAP.RowTileXOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
  WorldY := PBuildMenuColumnOffsets(MAP.ColumnTileYOffsetsPtr)^[DATEN.MapFacing, Parity, Column] +
    MAP.ViewportOriginYSigned +
    PBuildMenuRowOffsets(MAP.RowTileYOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
  NextParity := 1 - Parity;
  repeat
    if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= 250) and (WorldY <= 250) then
    begin
      Height := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
      Terrain := PBuildMenuTerrainMap(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing,
        MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
    end
    else
    begin
      Height := 0;
      Terrain := 16;
    end;
    HeightPixels := 9 * Height + Heights.Values[Terrain];
    Top := YOffset - HeightPixels;
    if Top > MouseY then
    begin
      Found := True;
      YOffset := YOffset - 16;
      NextParity := 1 - NextParity;
      WorldX := WorldX - PBuildMenuStepOffsets(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
      WorldY := WorldY - PBuildMenuStepOffsets(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
      if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= 250) and (WorldY <= 250) then
      begin
        Height := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
        Terrain := PBuildMenuTerrainMap(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing,
          MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
      end
      else
      begin
        Height := 0;
        Terrain := 16;
      end;
      HeightPixels := 9 * Height + Heights.Values[Terrain];
      Top := YOffset - HeightPixels;
      PixelY := MouseY - Top;
      PixelX := X mod 32 + NextParity * 32;
      if WinProcs.GetPixel(MAP.GroundAtlasDC,
        PBuildMenuFrames(MAP.GraphicResources.GraphicPositionsPtr)^[Terrain, 1] + PixelX,
        PBuildMenuFrames(MAP.GraphicResources.GraphicPositionsPtr)^[Terrain, 2] + PixelY) = 0 then
      begin
        ResultPoint.X := WorldX - PBuildMenuStepOffsets(MAP.RowStepXTablePtr)^[DATEN.MapFacing, 1
          - NextParity];
        ResultPoint.Y := WorldY - PBuildMenuStepOffsets(MAP.RowStepYTablePtr)^[DATEN.MapFacing, 1
          - NextParity];
      end
      else
      begin
        ResultPoint.X := WorldX;
        ResultPoint.Y := WorldY;
      end;
    end;
    YOffset := YOffset + 16;
    WorldX := WorldX + PBuildMenuStepOffsets(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
    WorldY := WorldY + PBuildMenuStepOffsets(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
    NextParity := 1 - NextParity;
  until Found;
end;
{$F+}

{ ADDRESS: MAIN 0x00033d8d }
procedure ReadCursorMapCell(var OutputPoint);
var Cursor: TPoint;
begin
  WinProcs.GetCursorPos(Cursor);
  ScreenPointToMapCell(Cursor.Y, Cursor.X, OutputPoint);
end;

{ ADDRESS: MAIN 0x00033dad }
procedure ReadCursorMapCellAbovePointer(var OutputPoint);
var Cursor: TPoint;
begin
  WinProcs.GetCursorPos(Cursor);
  Cursor.Y := Cursor.Y - $10;
  ScreenPointToMapCell(Cursor.Y, Cursor.X, OutputPoint);
end;

{ ADDRESS: MAIN 0x00033dd6 }
procedure WriteCursorState(var F: file);
begin
  {$I-}
  BlockWrite(F, MAP.PointerInput.MouseX, 2);
  BlockWrite(F, MAP.PointerInput.MouseY, 2);
  BlockWrite(F, MAP.PointerInput.PreviousMouseX, 2);
  BlockWrite(F, MAP.PointerInput.PreviousMouseY, 2);
  BlockWrite(F, MAP.PointerInput.ShiftBits, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00033e46 }
procedure ReadCursorState(var F: file);
begin
  {$I-}
  BlockRead(F, MAP.PointerInput.MouseX, 2);
  BlockRead(F, MAP.PointerInput.MouseY, 2);
  BlockRead(F, MAP.PointerInput.PreviousMouseX, 2);
  BlockRead(F, MAP.PointerInput.PreviousMouseY, 2);
  BlockRead(F, MAP.PointerInput.ShiftBits, 1);
  {$I+}
end;
end.
