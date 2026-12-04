unit Baumenu;
{ Reconstructed scaffold, holiday.exe code segment 3 (16053 bytes).
  This is form unit for TBaumenue; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TBaumenue, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  { Native building modes use indices 9 through 20. }
  TKeyTable3 = array[9..20] of Byte;
  PKeyTable3 = ^TKeyTable3;
  THitCell3 = packed record
    W0, W2, W4, W6: Integer;
  end;
  THitTable3 = array[1..2, 0..31] of THitCell3;
  PHitTable3 = ^THitTable3;
  TBuildStrings3 = array[0..9] of string[255];
  PBuildStrings3 = ^TBuildStrings3;
  TModeBytes3 = array[9..20] of Byte;
  PModeBytes3 = ^TModeBytes3;
  TModeWords3 = array[9..20] of Integer;
  PModeWords3 = ^TModeWords3;
  { Prefix view only; the original form allocation extent remains unverified. }
  TBuildHit3 = packed record
    Pad000: array[0..$17B] of Byte;
    F17C: TImage;
    F180: PModeBytes3;
    F184: Pointer;
    F188: array[0..8] of TObject;
    F1AC: Byte;
    Pad1AD: Byte;
    F1AE: TModeWords3;
    F1C6: TModeWords3;
    F1DE: TModeBytes3;
    F1EA: Byte;
    F1EB: Byte;
    F1EC: Byte;
    F1ED: PModeWords3;
    F1F1: PBuildStrings3;
    F1F5: Pointer;
    Pad1F9: Byte;
    F1FA: PHitTable3;
    F1FE: Byte;
  end;
  PBuildHit3 = ^TBuildHit3;

function HitTestBuildMenuControl(A0, A1: Integer; A2: ShortInt; var Obj: TBuildHit3): Boolean;
{$IFDEF ENGLISH}
procedure ResetBuildMode14Value(var Menu: TBuildHit3);
{$ENDIF}
procedure LoadBuildMenuCaptionsAndBounds(var Obj: TBuildHit3);
procedure DrawBuildingPreview(var Obj: TBuildHit3);
procedure DrawBuildingPreviewBackground(var Obj: TBuildHit3);
procedure RestoreBuildMenuControlBitmap(A0: ShortInt; var Obj: TBuildHit3);
procedure RestoreBuildRotationButton(var Obj: TBuildHit3);
procedure FillBuildMenuRect(X0, Y0, X1, Y1: Integer; var Obj: TBuildHit3);
procedure DrawBuildMenuControlText(Mode: ShortInt; Flag, Font: Word; Text: string; var Obj: TBuildHit3);
procedure DrawBuildMenuButtonLabel(A0: ShortInt; A1: string; var Obj: TBuildHit3);
procedure DrawSelectedBuildingDetails(var Obj: TBuildHit3);
procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string; var Obj: TBuildHit3);
procedure DrawBuildMenuChoiceList(var Obj: TBuildHit3);
procedure DrawBuildMenuModeLabels(var Obj: TBuildHit3);
procedure RestoreBuildMenuCloseButton(A0: Pointer);
procedure ReleaseBuildRotationButton(A0: Pointer);
procedure RestoreBuildMenuKeepToolButton(var Obj: TBuildHit3);
procedure RestoreBuildMenuCancelButton(var Obj: TBuildHit3);
procedure DrawPressedBuildMenuCloseButton(var Obj: TBuildHit3);
procedure DrawPressedBuildRotationButton(var Obj: TBuildHit3);
procedure DrawPressedBuildMenuKeepToolButton(var Obj: TBuildHit3);
procedure DrawPressedBuildMenuCancelButton(var Obj: TBuildHit3);
procedure DrawPressedBuildScrollUpButton(var Obj: TBuildHit3);
procedure RestoreBuildScrollUpButton(var A0);
procedure DrawPressedBuildScrollDownButton(var Obj: TBuildHit3);
procedure RestoreBuildScrollDownButton(var A0);
procedure SelectBuildChoiceAtListY(A0: Integer; var Obj: TBuildHit3);
procedure AddBuildMenuChoice(A0: Byte; var Obj: TBuildHit3);
procedure RemoveBuildMenuChoice(A0: Byte; var A1);
procedure RefreshSelectedBuildingPreview(var A0);
procedure RefreshBuildMenuForActiveTool(var Obj: TBuildHit3);
procedure ShowBuildMenuForActiveTool(var Obj: TBuildHit3);
procedure InitializeBuildMenu(var Obj: TBuildHit3);
procedure ReleaseBuildMenuTables(var Obj: TBuildHit3);
procedure WriteBuildMenuState(var F: file; var Obj: TBuildHit3);
procedure ReadBuildMenuState(var F: file; var Obj: TBuildHit3);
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
procedure ReadCursorMapCell(var A0);
procedure ReadCursorMapCellAbovePointer(var A0);
procedure WriteCursorState(var F: file);
procedure ReadCursorState(var F: file);


type
  TBaumenue = class(TForm)
    Baumenuebild: TImage;
  public
    { Called by menu handlers and other units when the build menu must collapse. }
    procedure CollapseBuildMenu;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..126] of Byte;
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
procedure ResetBuildMode14Value(var Menu: TBuildHit3);
begin
  Menu.F1ED^[14] := 0;
end;
{$ENDIF}
{ ADDRESS: MAIN 0x0003015f }
function HitTestBuildMenuControl(A0, A1: Integer; A2: ShortInt; var Obj: TBuildHit3): Boolean;
begin
  HitTestBuildMenuControl := GFX.PointWithinBounds(A0, A1,
    Obj.F1FA^[Obj.F1EC, A2].W0, Obj.F1FA^[Obj.F1EC, A2].W2,
    Obj.F1FA^[Obj.F1EC, A2].W4, Obj.F1FA^[Obj.F1EC, A2].W6);
end;

{ ADDRESS: MAIN 0x00030208 }
procedure TBaumenue.BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PPtr3 = ^Pointer;
var Base: TPoint absolute MAP.WindowDragOffset;
begin
  if Button = mbLeft then
  begin
    if HitTestBuildMenuControl(X, Y, 1, PBuildHit3(Self)^) then
    begin
      UnrecoveredState[$6B] := 1;
      DrawPressedBuildMenuCloseButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if (UnrecoveredState[$6A] <> 0) and HitTestBuildMenuControl(X, Y, 10, PBuildHit3(Self)^) then
    begin
      UnrecoveredState[$6B] := 10;
      DrawPressedBuildRotationButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 5, PBuildHit3(Self)^) then
    begin
      UnrecoveredState[$6B] := 5;
      DrawPressedBuildScrollUpButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 7, PBuildHit3(Self)^) then
    begin
      UnrecoveredState[$6B] := 7;
      DrawPressedBuildScrollDownButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 8, PBuildHit3(Self)^) then
    begin
      SelectBuildChoiceAtListY(Y - PHitTable3(PPtr3(@UnrecoveredState[$7A])^)^[UnrecoveredState[$6C], 8].W2,
        PBuildHit3(Self)^);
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
    else if HitTestBuildMenuControl(X, Y, 31, PBuildHit3(Self)^) then
    begin
      UnrecoveredState[$6B] := 31;
      DrawPressedBuildMenuKeepToolButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if HitTestBuildMenuControl(X, Y, 29, PBuildHit3(Self)^) then
    begin
      UnrecoveredState[$6B] := 29;
      DrawPressedBuildMenuCancelButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end;
  end;
  if HitTestBuildMenuControl(X, Y, 2, PBuildHit3(Self)^) then
  begin
    UnrecoveredState[$6B] := 2;
    WinProcs.GetCursorPos(Base);
    Base.X := Base.X - TBaumenue(MAP.BuildMenuFormPtr).Left;
    Base.Y := Base.Y - TBaumenue(MAP.BuildMenuFormPtr).Top;
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := 16;
    UnrecoveredState[$79] := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00030461 }
procedure TBaumenue.BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if PBuildHit3(Self)^.F1EB = 2 then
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
  TRowLimits3 = packed record
    Prefix: array[0..$C9] of Byte;
    Rows: array[1..2] of Integer;
  end;
var Limits: TRowLimits3 absolute DATEN.Data1400;
begin
  if Button = mbLeft then
  begin
    if UnrecoveredState[$6B] = 1 then
    begin
      RestoreBuildMenuCloseButton(@PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 1, PBuildHit3(Self)^) then
      begin

{$IFDEF ENGLISH}
SESSION.DeactivateModeAndSelectDefault
{$ELSE}
DATEN.DeactivateModeAndSelectDefault
{$ENDIF}
(UnrecoveredState[$2D]);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if UnrecoveredState[$6B] = 29 then
    begin
      RestoreBuildMenuCancelButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 29, PBuildHit3(Self)^) then
      begin

{$IFDEF ENGLISH}
SESSION.DeactivateModeAndSelectDefault
{$ELSE}
DATEN.DeactivateModeAndSelectDefault
{$ENDIF}
(UnrecoveredState[$2D]);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if UnrecoveredState[$6B] = 31 then
    begin
      RestoreBuildMenuKeepToolButton(PBuildHit3(Self)^);
      Baumenuebild.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 31, PBuildHit3(Self)^) then
      begin
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if UnrecoveredState[$6B] = 10 then
    begin
      ReleaseBuildRotationButton(@PBuildHit3(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 10, PBuildHit3(Self)^) then
      begin
        PBuildHit3(Self)^.F1DE[PBuildHit3(Self)^.F1AC] :=
          (PBuildHit3(Self)^.F1DE[PBuildHit3(Self)^.F1AC] + 1) mod 4;
        DrawSelectedBuildingDetails(PBuildHit3(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if UnrecoveredState[$6B] = 5 then
    begin
      RestoreBuildScrollUpButton(PBuildHit3(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 5, PBuildHit3(Self)^) then
      begin
        PBuildHit3(Self)^.F1ED^[PBuildHit3(Self)^.F1AC] :=
          GFX.MaxInt32(0, PBuildHit3(Self)^.F1ED^[PBuildHit3(Self)^.F1AC] - 1);
        DrawBuildMenuChoiceList(PBuildHit3(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if UnrecoveredState[$6B] = 7 then
    begin
      RestoreBuildScrollDownButton(PBuildHit3(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestBuildMenuControl(X, Y, 7, PBuildHit3(Self)^) then
      begin
        PBuildHit3(Self)^.F1ED^[PBuildHit3(Self)^.F1AC] :=
          GFX.MinInt32(GFX.MaxInt32(0,
            Integer(PBuildHit3(Self)^.F180^[PBuildHit3(Self)^.F1AC]) - Limits.Rows[UnrecoveredState[$6C]]),
            PBuildHit3(Self)^.F1ED^[PBuildHit3(Self)^.F1AC] + 1);
        DrawBuildMenuChoiceList(PBuildHit3(Self)^);
      end;
      Baumenuebild.Refresh;
    end;
  end;
  if (UnrecoveredState[$6B] = 2) and (UnrecoveredState[$79] = 0) then
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := PBuildHit3(Self)^.F1FA^[UnrecoveredState[$6C], 0].W6 + 1;
  UnrecoveredState[$6B] := 0;
end;

{ ADDRESS: MAIN 0x0003080f }
procedure LoadBuildMenuCaptionsAndBounds;
type
  TPath144_3 = string[144];
  TModeCaptions3 = array[9..20] of string[255];
  PModeCaptions3 = ^TModeCaptions3;
  TChoiceWords3 = array[9..20, 0..19, 0..3] of Integer;
  PChoiceWords3 = ^TChoiceWords3;
  THitWords3 = array[1..2, 0..31, 0..3] of Integer;
  PHitWords3 = ^THitWords3;
var
  Mode: Byte;
  I, J: Integer;
  Caption, Hit, Field: ShortInt;
  F: Text;
  Line: string;
  TextPath: TPath144_3 absolute MAP.AuktionTxt;
  DataPath: TPath144_3 absolute MAP.GameDataPathHead;
begin
  {$I-}
  Assign(F, TextPath + 'Baumenu.txt');
  Reset(F);
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for I := 9 to 20 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    PModeCaptions3(Obj.F1F5)^[I] := Line;
  end;
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for Caption := 0 to 9 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    Obj.F1F1^[Caption] := Line;
  end;
  Close(F);
  Assign(F, DataPath + 'Baumenu.dat');
  Reset(F);
  for Mode := 9 to 20 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    Obj.F180^[Mode] := 0;
    for I := 0 to 19 do
    begin
      for J := 0 to 3 do
        Read(F, PChoiceWords3(Obj.F184)^[Mode, I, J]);
      if PChoiceWords3(Obj.F184)^[Mode, I, 0] <> -1 then
        Inc(Obj.F180^[Mode]);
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
        PHitWords3(Obj.F1FA)^[I, Hit, Field] := StrToInt(Copy(Line, 1, 5));
        Delete(Line, 1, 5);
      end;
    end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00030e4d }
procedure DrawBuildingPreview;
type
  TFrame24_3 = packed record
    Height, Width, XorX, XorY, AndX, AndY, Lift, ShiftX: Integer;
    Pad10: array[0..7] of Byte;
  end;
  TFrames24_3 = array[0..672] of TFrame24_3;
  PFrames24_3 = ^TFrames24_3;
  TDef16_3 = packed record
    Pad00: array[0..3] of Byte;
    FirstTile, Cols, Rows, Other: Word;
    Pad0C: Word;
    Bank: Word;
  end;
  TDefs16_3 = array[0..126] of TDef16_3;
  PDefs16_3 = ^TDefs16_3;
  { shortcut: observed read-only prefix; recover the full bank before adding bounds. }
  TSourceDCs3 = array[0..15] of Word;
var
  Dest: Word;
  CenterX, CenterY, ClipWidth, ClipHeight: Integer;
  FirstTile, Other, Pad10: Word;
  I, J: Integer;
  Cols, Rows: Word;
  Sum, WholeWidth, WholeHeight, XBase, YBase: Integer;
  Tile: Word;
  Kind: Byte;
  Defs: PDefs16_3 absolute MAP.Sel10Board;
  Frames: PFrames24_3 absolute MAP.Pad54F6;
  Selection: Byte absolute MAP.SelectedConstructionKindStorage;
{$F-}
{ ADDRESS: MAIN 0x00030b9a }
procedure BlitBuildPreviewTile(Tile, Bank: Word; X, Y: Integer);
var
  LeftClip, RightClip, TopClip, BottomClip, W, H: Integer;
  Frames: PFrames24_3 absolute MAP.Pad54F6;
  Sources: TSourceDCs3 absolute MAP.W5FC0;
begin
  LeftClip := GFX.ClampNonNegative(-X);
  TopClip := GFX.ClampNonNegative(-Y);
  W := Frames^[Tile].Width;
  H := Frames^[Tile].Height;
  RightClip := GFX.ClampNonNegative(X + W - ClipWidth);
  BottomClip := GFX.ClampNonNegative(Y + H - ClipHeight);
  X := Obj.F1FA^[Obj.F1EC, 9].W0 + X + LeftClip;
  Y := Obj.F1FA^[Obj.F1EC, 9].W2 + Y + TopClip;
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
  Dest := Obj.F17C.Canvas.Handle;
  Kind := Selection;
  DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Kind)^, 0);
  FirstTile := Defs^[Kind].FirstTile;
  Other := Defs^[Kind].Other;
  ClipWidth := Obj.F1FA^[Obj.F1EC, 9].W4 - Obj.F1FA^[Obj.F1EC, 9].W0 + 1;
  ClipHeight := Obj.F1FA^[Obj.F1EC, 9].W6 - Obj.F1FA^[Obj.F1EC, 9].W2 + 1;
  CenterX := Obj.F1FA^[Obj.F1EC, 9].W0 + ClipWidth div 2;
  CenterY := Obj.F1FA^[Obj.F1EC, 9].W2 + ClipHeight div 2;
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
  TRow20_3 = packed record
    Pad00: array[0..13] of Byte;
    W0E: Word;
    Pad10: array[0..3] of Byte;
  end;
  { Native allocator and release both use 2540 bytes for these 127 records. }
  TRows20_3 = array[0..126] of TRow20_3;
  PRows20_3 = ^TRows20_3;
var
  Src, Dest: Word;
  Selected: Integer absolute MAP.SelectedConstructionKindStorage;
  Bank: PRows20_3 absolute MAP.BuildingAttributesPtr;
begin
  if Bank^[Selected].W0E = 0 then
    Src := Graphics.TBitmap(Obj.F188[1]).Canvas.Handle
  else
    Src := Graphics.TBitmap(Obj.F188[0]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 9].W0,
    Obj.F1FA^[Obj.F1EC, 9].W2,
    Obj.F1FA^[Obj.F1EC, 9].W4 - Obj.F1FA^[Obj.F1EC, 9].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 9].W6 - Obj.F1FA^[Obj.F1EC, 9].W2 + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x000311ce }
procedure RestoreBuildMenuControlBitmap;
var
  Src, Dest: Word;
begin
  case Obj.F1EC of
    1: Src := Graphics.TBitmap(Obj.F188[2]).Canvas.Handle;
    2: Src := Graphics.TBitmap(Obj.F188[3]).Canvas.Handle;
  end;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, A0].W0,
    Obj.F1FA^[Obj.F1EC, A0].W2,
    Obj.F1FA^[Obj.F1EC, A0].W4 - Obj.F1FA^[Obj.F1EC, A0].W0 + 1,
    Obj.F1FA^[Obj.F1EC, A0].W6 - Obj.F1FA^[Obj.F1EC, A0].W2 + 1,
    Src, Obj.F1FA^[Obj.F1EC, A0].W0,
    Obj.F1FA^[Obj.F1EC, A0].W2, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031374 }
procedure RestoreBuildRotationButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.F188[5]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 10].W0,
    Obj.F1FA^[Obj.F1EC, 10].W2,
    Obj.F1FA^[Obj.F1EC, 10].W4 - Obj.F1FA^[Obj.F1EC, 10].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 10].W6 - Obj.F1FA^[Obj.F1EC, 10].W2 + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031468 }
procedure FillBuildMenuRect;
var
  Src, Dest: Word;
begin
  case Obj.F1EC of
    1: Src := Graphics.TBitmap(Obj.F188[2]).Canvas.Handle;
    2: Src := Graphics.TBitmap(Obj.F188[3]).Canvas.Handle;
  end;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1,
    Src, X0, Y0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031502 }
procedure DrawBuildMenuControlText(Mode: ShortInt; Flag, Font: Word; Text: string; var Obj: TBuildHit3);
begin
  RestoreBuildMenuControlBitmap(Mode, Obj);
  GFX.DrawBitmapText(Pointer(Obj.F17C), Font,
    Obj.F1FA^[Obj.F1EC, Mode].W0,
    Obj.F1FA^[Obj.F1EC, Mode].W2 - 1,
    Obj.F1FA^[Obj.F1EC, Mode].W4 - Obj.F1FA^[Obj.F1EC, Mode].W0,
    0, Flag, Text);
end;

{ ADDRESS: MAIN 0x000315e1 }
procedure DrawBuildMenuButtonLabel(A0: ShortInt; A1: string; var Obj: TBuildHit3);
begin
  GFX.DrawBitmapText(Pointer(TBaumenue(@Obj).Baumenuebild), 9,
    Obj.F1FA^[Obj.F1EC, A0].W0,
    Obj.F1FA^[Obj.F1EC, A0].W2 + 1,
    Obj.F1FA^[Obj.F1EC, A0].W4 - Obj.F1FA^[Obj.F1EC, A0].W0, 0, 1, A1);
end;

{ ADDRESS: MAIN 0x000316c8 }
procedure DrawSelectedBuildingDetails;
type
  TChoiceWords3 = array[9..20, 0..19, 0..3] of Integer;
  PChoiceWords3 = ^TChoiceWords3;
  TNames127_3 = array[0..126] of string[255];
  PNames127_3 = ^TNames127_3;
  TCategories3 = array[0..7] of string[255];
  PCategories3 = ^TCategories3;
  TValue16_3 = packed record Value0, Value4, Value8, ValueC: LongInt; end;
  TValues16_3 = array[0..126] of TValue16_3;
  PValues16_3 = ^TValues16_3;
  TStats20_3 = packed record
    Pad00: Word;
    Value2: Integer;
    Category: Word;
    Value6: Integer;
    Pad08: array[0..11] of Byte;
  end;
  TStats3 = array[0..126] of TStats20_3;
  PStats3 = ^TStats3;
var
  Selection: Word absolute MAP.SelectedConstructionKindStorage;
begin
  Obj.F1EA := 0;
  case Obj.F1AC of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        if PChoiceWords3(Obj.F184)^[Obj.F1AC, Obj.F1AE[Obj.F1AC], 1] <> -1 then Obj.F1EA := 1;
        if Obj.F1EA <> 0 then
          Selection := PChoiceWords3(Obj.F184)^[Obj.F1AC, Obj.F1AE[Obj.F1AC], Obj.F1DE[Obj.F1AC]]
        else
          Selection := PChoiceWords3(Obj.F184)^[Obj.F1AC, Obj.F1AE[Obj.F1AC], 0];
      end;
  end;
  DrawBuildMenuControlText(11, 1, 10, PNames127_3(MAP.BuildingLongNamesPtr)^[Selection], Obj);
  DrawBuildMenuControlText(14, 2, 9, GFX.FormatScaledInteger(PValues16_3(MAP.BuildingPricesPtr)^[Selection].Value0), Obj);
  DrawBuildMenuControlText(17, 2, 9, IntToStr(PStats3(MAP.BuildingAttributesPtr)^[Selection].Value2), Obj);
  DrawBuildMenuControlText(18, 0, 9,
  PCategories3(MAP.BuildingCategoryNamesPtr)^[PStats3(MAP.BuildingAttributesPtr)^[Selection].Category], Obj);
  DrawBuildMenuControlText(20, 2, 9, GFX.FormatScaledInteger(PValues16_3(MAP.BuildingPricesPtr)^[Selection].Value4), Obj);
  DrawBuildMenuControlText(26, 2, 9, GFX.FormatScaledInteger(PValues16_3(MAP.BuildingPricesPtr)^[Selection].Value8), Obj);
  DrawBuildMenuControlText(23, 2, 9, IntToStr(PStats3(MAP.BuildingAttributesPtr)^[Selection].Value6), Obj);
  DrawBuildingPreviewBackground(Obj);
  DrawBuildingPreview(Obj);
  if Obj.F1EA <> 0 then RestoreBuildRotationButton(Obj);
end;

{ ADDRESS: MAIN 0x00031917 }
procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string; var Obj: TBuildHit3);
var
  Y: Integer;
begin
  Y := Obj.F1FA^[Obj.F1EC, 8].W2 + 2 + Row * 15;
  FillBuildMenuRect(Obj.F1FA^[Obj.F1EC, 8].W0, Y + 1,
    Obj.F1FA^[Obj.F1EC, 8].W4, Y + 15, Obj);
  if Selected <> 0 then
    GFX.DrawBitmapText(Pointer(Obj.F17C), 10,
      Obj.F1FA^[Obj.F1EC, 8].W0 + 2, Y, 200, 0, 0, Text)
  else
    GFX.DrawBitmapText(Pointer(Obj.F17C), 9,
      Obj.F1FA^[Obj.F1EC, 8].W0 + 2, Y, 200, 0, 0, Text);
end;

{ ADDRESS: MAIN 0x00031a43 }
procedure DrawBuildMenuChoiceList;
type
  TLimitView3 = packed record
    Prefix: array[0..$C9] of Byte;
    Rows: array[1..2] of Integer;
  end;
  TChoices3 = array[9..20, 0..19] of THitCell3;
  PChoices3 = ^TChoices3;
  TNames3 = array[0..126] of string[255];
  PNames3 = ^TNames3;
var
  Index, Row: Integer;
  Limits: TLimitView3 absolute DATEN.Data1400;
begin
  case Obj.F1AC of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        Row := 0;
        Index := Obj.F1ED^[Obj.F1AC];
        while (Limits.Rows[Obj.F1EC] > Row) and
              (Integer(Obj.F180^[Obj.F1AC]) > Index) do
        begin
          if Obj.F1AE[Obj.F1AC] = Index then
            DrawBuildChoiceRow(Row, 1,
              PNames3(MAP.BuildingShortNamesPtr)^[PChoices3(Obj.F184)^[Obj.F1AC, Index].W0], Obj)
          else
            DrawBuildChoiceRow(Row, 0,
              PNames3(MAP.BuildingShortNamesPtr)^[PChoices3(Obj.F184)^[Obj.F1AC, Index].W0], Obj);
          Inc(Row);
          Inc(Index);
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00031b5e }
procedure DrawBuildMenuModeLabels;
type
  TText3 = string[255];
  PText3 = ^TText3;
  TModeTexts3 = array[9..20] of TText3;
  PModeTexts3 = ^TModeTexts3;
  TLabelView3 = packed record
    Pad00: array[0..3] of Byte;
    Title: PText3;
    Pad08: array[0..11] of Byte;
  end;
var
  Labels: TLabelView3 absolute MAP.Pad734E;
begin
  DrawBuildMenuControlText(3, 1, 1, PModeTexts3(Obj.F1F5)^[Obj.F1AC], Obj);
  DrawBuildMenuControlText(13, 0, 9, Obj.F1F1^[0], Obj);
  DrawBuildMenuControlText(15, 0, 9, Labels.Title^, Obj);
  DrawBuildMenuControlText(16, 0, 9, Obj.F1F1^[1], Obj);
  DrawBuildMenuControlText(19, 0, 9, Obj.F1F1^[2], Obj);
  DrawBuildMenuControlText(21, 0, 9, Obj.F1F1^[3], Obj);
  DrawBuildMenuControlText(22, 0, 9, Obj.F1F1^[4], Obj);
  DrawBuildMenuControlText(24, 0, 9, Obj.F1F1^[5], Obj);
  case Obj.F1AC of
    9, 10: DrawBuildMenuControlText(25, 0, 9, Obj.F1F1^[6], Obj);
  else
    DrawBuildMenuControlText(25, 0, 9, Obj.F1F1^[7], Obj);
  end;
  DrawBuildMenuControlText(27, 0, 9, Obj.F1F1^[3], Obj);
  DrawBuildMenuButtonLabel(30, Obj.F1F1^[9], Obj);
  DrawBuildMenuButtonLabel(28, Obj.F1F1^[8], Obj);
  DrawBuildMenuChoiceList(Obj);
end;

{ ADDRESS: MAIN 0x00031cff }
procedure RestoreBuildMenuCloseButton;
begin
  RestoreBuildMenuControlBitmap(1, PBuildHit3(A0)^);
end;

{ ADDRESS: MAIN 0x00031d12 }
procedure ReleaseBuildRotationButton;
begin
  RestoreBuildRotationButton(PBuildHit3(A0)^);
end;

{ ADDRESS: MAIN 0x00031d23 }
procedure RestoreBuildMenuKeepToolButton(var Obj: TBuildHit3);
begin
  RestoreBuildMenuControlBitmap($1E, Obj);
  DrawBuildMenuButtonLabel($1E, Obj.F1F1^[9], Obj);
end;

{ ADDRESS: MAIN 0x00031d50 }
procedure RestoreBuildMenuCancelButton(var Obj: TBuildHit3);
begin
  RestoreBuildMenuControlBitmap($1C, Obj);
  DrawBuildMenuButtonLabel($1C, Obj.F1F1^[8], Obj);
end;

{ ADDRESS: MAIN 0x00031d7d }
procedure DrawPressedBuildMenuCloseButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 1].W0,
    Obj.F1FA^[Obj.F1EC, 1].W2,
    Obj.F1FA^[Obj.F1EC, 1].W4 - Obj.F1FA^[Obj.F1EC, 1].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 1].W6 - Obj.F1FA^[Obj.F1EC, 1].W2 + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031e6d }
procedure DrawPressedBuildRotationButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.F188[6]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 10].W0,
    Obj.F1FA^[Obj.F1EC, 10].W2,
    Obj.F1FA^[Obj.F1EC, 10].W4 - Obj.F1FA^[Obj.F1EC, 10].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 10].W6 - Obj.F1FA^[Obj.F1EC, 10].W2 + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00031f61 }
procedure DrawPressedBuildMenuKeepToolButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.F188[4]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 30].W0,
    Obj.F1FA^[Obj.F1EC, 30].W2,
    Obj.F1FA^[Obj.F1EC, 30].W4 - Obj.F1FA^[Obj.F1EC, 30].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 30].W6 - Obj.F1FA^[Obj.F1EC, 30].W2 + 1,
    Src, 0, 0, $00CC0020);
  DrawBuildMenuButtonLabel($1F, Obj.F1F1^[9], Obj);
end;

{ ADDRESS: MAIN 0x00032069 }
procedure DrawPressedBuildMenuCancelButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.F188[4]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 28].W0,
    Obj.F1FA^[Obj.F1EC, 28].W2,
    Obj.F1FA^[Obj.F1EC, 28].W4 - Obj.F1FA^[Obj.F1EC, 28].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 28].W6 - Obj.F1FA^[Obj.F1EC, 28].W2 + 1,
    Src, 0, 0, $00CC0020);
  DrawBuildMenuButtonLabel($1D, Obj.F1F1^[8], Obj);
end;

{ ADDRESS: MAIN 0x00032171 }
procedure DrawPressedBuildScrollUpButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.F188[7]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 4].W0,
    Obj.F1FA^[Obj.F1EC, 4].W2,
    Obj.F1FA^[Obj.F1EC, 4].W4 - Obj.F1FA^[Obj.F1EC, 4].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 4].W6 - Obj.F1FA^[Obj.F1EC, 4].W2 + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00032265 }
procedure RestoreBuildScrollUpButton;
begin
  RestoreBuildMenuControlBitmap(4, PBuildHit3(@A0)^);
end;

{ ADDRESS: MAIN 0x00032278 }
procedure DrawPressedBuildScrollDownButton;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(Obj.F188[8]).Canvas.Handle;
  Dest := Obj.F17C.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    Obj.F1FA^[Obj.F1EC, 6].W0,
    Obj.F1FA^[Obj.F1EC, 6].W2,
    Obj.F1FA^[Obj.F1EC, 6].W4 - Obj.F1FA^[Obj.F1EC, 6].W0 + 1,
    Obj.F1FA^[Obj.F1EC, 6].W6 - Obj.F1FA^[Obj.F1EC, 6].W2 + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x0003236c }
procedure RestoreBuildScrollDownButton;
begin
  RestoreBuildMenuControlBitmap(6, PBuildHit3(@A0)^);
end;

{ ADDRESS: MAIN 0x0003237f }
procedure SelectBuildChoiceAtListY(A0: Integer; var Obj: TBuildHit3);
begin
  A0 := A0 div $0F;
  A0 := Obj.F1ED^[Obj.F1AC] + A0;
  if (A0 >= 0) and (Obj.F1C6[Obj.F1AC] - 1 >= A0) then begin
    Obj.F1AE[Obj.F1AC] := A0;
    DrawBuildMenuChoiceList(Obj);
    DrawSelectedBuildingDetails(Obj);
  end;
end;

{ ADDRESS: MAIN 0x000323f8 }
procedure AddBuildMenuChoice;
type
  TModeMap3 = packed record
    Prefix: array[0..$45] of Byte;
    Modes: array[0..11] of Integer;
  end;
  TKind20_3 = packed record
    Prefix: array[0..9] of Byte;
    Kind: Word;
    Tail: array[0..7] of Byte;
  end;
  TKindBank3 = array[0..126] of TKind20_3;
  PKindBank3 = ^TKindBank3;
  TAlternate16_3 = packed record
    Pad00, Alternate: Word;
    Tail: array[0..11] of Byte;
  end;
  TAlternates3 = array[0..126] of TAlternate16_3;
  PAlternates3 = ^TAlternates3;
  TChoices3 = array[9..20, 0..19, 0..3] of Integer;
  PChoices3 = ^TChoices3;
var
  Mode: Integer;
  ModeMap: TModeMap3 absolute DATEN.Pair00A4;
begin
  Mode := ModeMap.Modes[PKindBank3(MAP.BuildingAttributesPtr)^[A0].Kind];
  if Obj.F180^[Mode] < 20 then
  begin
    PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 0] := A0;
    case A0 of
    113, 117, 88, 92, 96, 100, 104:
    begin
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 1] := A0 + 1;
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 2] := A0 + 2;
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 3] := A0 + 3;
    end;
    else if PAlternates3(MAP.Sel10Board)^[A0].Alternate <> A0 then
    begin
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 1] := PAlternates3(MAP.Sel10Board)^[A0].Alternate;
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 2] := A0;
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 3] := PAlternates3(MAP.Sel10Board)^[A0].Alternate;
    end
    else
    begin
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 1] := -1;
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 2] := -1;
      PChoices3(Obj.F184)^[Mode, Obj.F180^[Mode], 3] := -1;
    end;
    end;
    Inc(Obj.F180^[Mode]);
    Inc(Obj.F1C6[Mode]);
  end;
end;

{ ADDRESS: MAIN 0x000326b9 }
procedure RemoveBuildMenuChoice;
type
  TModeMap3 = packed record
    Prefix: array[0..$45] of Byte;
    Modes: array[0..11] of Integer;
  end;
  TKind20_3 = packed record
    Prefix: array[0..9] of Byte;
    Kind: Word;
    Tail: array[0..7] of Byte;
  end;
  TKindBank3 = array[0..126] of TKind20_3;
  PKindBank3 = ^TKindBank3;
  TChoices3 = array[9..20, 0..19, 0..3] of Integer;
  PChoices3 = ^TChoices3;
var
  Mode, Found, I: Integer;
  Obj: TBuildHit3 absolute A1;
  ModeMap: TModeMap3 absolute DATEN.Pair00A4;
begin
  Found := 255;
  Mode := ModeMap.Modes[PKindBank3(MAP.BuildingAttributesPtr)^[A0].Kind];
  for I := 0 to Integer(Obj.F180^[Mode]) - 1 do
    if (A0 = PChoices3(Obj.F184)^[Mode, I, 0]) or
       (A0 = PChoices3(Obj.F184)^[Mode, I, 1]) or
       (A0 = PChoices3(Obj.F184)^[Mode, I, 2]) or
       (A0 = PChoices3(Obj.F184)^[Mode, I, 3]) then
    begin
      Found := I;
      I := Integer(Obj.F180^[Mode]) - 1;
    end;
  if Found <> 255 then
  begin
    for I := Found to Integer(Obj.F180^[Mode]) - 2 do
    begin
      PChoices3(Obj.F184)^[Mode, I, 0] := PChoices3(Obj.F184)^[Mode, I + 1, 0];
      PChoices3(Obj.F184)^[Mode, I, 1] := PChoices3(Obj.F184)^[Mode, I + 1, 1];
      PChoices3(Obj.F184)^[Mode, I, 2] := PChoices3(Obj.F184)^[Mode, I + 1, 2];
      PChoices3(Obj.F184)^[Mode, I, 3] := PChoices3(Obj.F184)^[Mode, I + 1, 3];
    end;
    PChoices3(Obj.F184)^[Mode, Integer(Obj.F180^[Mode]) - 1, 0] := -1;
    PChoices3(Obj.F184)^[Mode, Integer(Obj.F180^[Mode]) - 1, 1] := -1;
    PChoices3(Obj.F184)^[Mode, Integer(Obj.F180^[Mode]) - 1, 2] := -1;
    PChoices3(Obj.F184)^[Mode, Integer(Obj.F180^[Mode]) - 1, 3] := -1;
    Dec(Obj.F180^[Mode]);
    Dec(Obj.F1C6[Mode]);
    Obj.F1AE[Mode] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000329f7 }
procedure RefreshSelectedBuildingPreview(var A0);
begin
  DrawSelectedBuildingDetails(PBuildHit3(@A0)^);
  TBaumenue(@A0).Baumenuebild.Refresh;
end;

{ ADDRESS: MAIN 0x00032a17 }
procedure RefreshBuildMenuForActiveTool;
begin
  Obj.F1AC := Byte(MAP.ActiveMapToolMode);
  Obj.Pad1AD := MAP.MainMenuItemIndex;
  case Obj.F1AC of
    10, 18, 14: Obj.F1EC := 2;
  else
    Obj.F1EC := 1;
  end;
  Obj.F1EB := 0;
  Obj.F17C.Width := Obj.F1FA^[Obj.F1EC, 0].W4 + 1;
  Obj.F17C.Height := Obj.F1FA^[Obj.F1EC, 0].W6 + 1;
  Obj.F17C.Left := 0;
  Obj.F17C.Top := 0;
  RestoreBuildMenuControlBitmap(0, Obj);
  DrawBuildMenuModeLabels(Obj);
  DrawSelectedBuildingDetails(Obj);
  Obj.F17C.Refresh;
end;

{ ADDRESS: MAIN 0x00032b01 }
procedure ShowBuildMenuForActiveTool;
begin
  Obj.F1AC := Byte(MAP.ActiveMapToolMode);
  Obj.Pad1AD := MAP.MainMenuItemIndex;
  case Obj.F1AC of
    10, 18, 14: Obj.F1EC := 2;
  else
    Obj.F1EC := 1;
  end;
  Obj.F1EB := 0;
  TBaumenue(@Obj).Width := Obj.F1FA^[Obj.F1EC, 0].W4 + 1;
  Obj.F17C.Width := Obj.F1FA^[Obj.F1EC, 0].W4 + 1;
  Obj.F17C.Height := Obj.F1FA^[Obj.F1EC, 0].W6 + 1;
  Obj.F17C.Left := 0;
  Obj.F17C.Top := 0;
  RestoreBuildMenuControlBitmap(0, Obj);
  DrawBuildMenuModeLabels(Obj);
  DrawSelectedBuildingDetails(Obj);
  Obj.F17C.Refresh;
  TBaumenue(@Obj).BringToFront;
  Obj.F1FE := 1;
  TBaumenue(@Obj).Left := GFX.MinInt32(TBaumenue(@Obj).Left,
    Integer(MAP.DisplayWidth) - TBaumenue(@Obj).Width - 1);
  TBaumenue(@Obj).Height := Obj.F1FA^[Obj.F1EC, 0].W6 + 1;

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
  UnrecoveredState[$7E] := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00032d12 }
procedure TBaumenue.FormCreate;
type TPath144_3 = string[144];
{ Native capacity145 includes the existing prefix and following layout padding. }
var Path: TPath144_3 absolute MAP.BitmapPathHead;
begin
  PBuildHit3(Self)^.F188[0] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[1] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[2] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[3] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[4] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[5] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[6] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[7] := Graphics.TBitmap.Create;
  PBuildHit3(Self)^.F188[8] := Graphics.TBitmap.Create;
  Graphics.TBitmap(PBuildHit3(Self)^.F188[0]).LoadFromFile(Path + 'backgras.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[1]).LoadFromFile(Path + 'backsand.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[2]).LoadFromFile(Path + 'bauwin1.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[3]).LoadFromFile(Path + 'bauwin2.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[4]).LoadFromFile(Path + 'bmbutpre.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[5]).LoadFromFile(Path + 'bmdrehbu.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[6]).LoadFromFile(Path + 'bmdrbupr.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[7]).LoadFromFile(Path + 'bmuppres.BMP');
  Graphics.TBitmap(PBuildHit3(Self)^.F188[8]).LoadFromFile(Path + 'bmdownpr.BMP');
end;

{ ADDRESS: MAIN 0x00032fa2 }
procedure InitializeBuildMenu;
var
  Index: Byte;
begin
  GetMem(Obj.F180, 12);
  GetMem(Obj.F184, 1920);
  GetMem(Obj.F1F1, SizeOf(TBuildStrings3));
  GetMem(Obj.F1F5, 3072);
  GetMem(Obj.F1FA, SizeOf(THitTable3));
  LoadBuildMenuCaptionsAndBounds(Obj);
  GetMem(Obj.F1ED, SizeOf(TModeWords3));
  for Index := 9 to 20 do
  begin
    Obj.F1AE[Index] := 0;
    Obj.F1DE[Index] := 0;
    Obj.F1C6[Index] := Obj.F180^[Index];
    Obj.F1ED^[Index] := 0;
  end;
  Obj.F1EB := 0;
  TBaumenue(@Obj).Height := 0;
  TBaumenue(@Obj).Show;
  Obj.F1EC := 2;
  Obj.F17C.Width := Obj.F1FA^[Obj.F1EC, 0].W4 + 1;
  Obj.F17C.Height := Obj.F1FA^[Obj.F1EC, 0].W6 + 1;
  Obj.F17C.Left := 0;
  Obj.F17C.Top := 0;
  RestoreBuildMenuControlBitmap(0, Obj);
  Obj.F1FE := 0;
  TBaumenue(@Obj).Top := (Integer(MAP.DisplayHeight) - 480) div 2 + 59;
  TBaumenue(@Obj).Left := Integer(MAP.DisplayWidth) - TBaumenue(@Obj).Width - 1;
end;

{ ADDRESS: MAIN 0x00033175 }
procedure TBaumenue.FormDestroy;
begin
  PBuildHit3(Self)^.F188[0].Free;
  PBuildHit3(Self)^.F188[1].Free;
  PBuildHit3(Self)^.F188[2].Free;
  PBuildHit3(Self)^.F188[3].Free;
  PBuildHit3(Self)^.F188[4].Free;
  PBuildHit3(Self)^.F188[5].Free;
  PBuildHit3(Self)^.F188[6].Free;
  PBuildHit3(Self)^.F188[7].Free;
  PBuildHit3(Self)^.F188[8].Free;
end;

{ ADDRESS: MAIN 0x00033203 }
procedure ReleaseBuildMenuTables(var Obj: TBuildHit3);
begin
  FreeMem(Obj.F1ED, SizeOf(TModeWords3));
  FreeMem(Obj.F180, SizeOf(TModeBytes3));
  FreeMem(Obj.F184, $0780);
  FreeMem(Obj.F1F1, SizeOf(TBuildStrings3));
  FreeMem(Obj.F1F5, $0C00);
  FreeMem(Obj.F1FA, SizeOf(THitTable3));
  TBaumenue(@Obj).Hide;
end;

{ ADDRESS: MAIN 0x00033290 }
procedure TBaumenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    $70..$7B, $31..$39, $13:
      SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
    $27: begin
      MAP.MainMenuItemIndex := PKeyTable3(@DATEN.Data1400[$DA])^[UnrecoveredState[$2C]];
{$IFDEF ENGLISH}
      if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
        MAP.MainMenuItemIndex := PKeyTable3(@DATEN.Data1400[$DA])^[10];
{$ENDIF}

{$IFDEF ENGLISH}
SESSION.ToggleSelectedModeButton
{$ELSE}
DATEN.ToggleSelectedModeButton
{$ENDIF}
;
    end;
    $25: begin
      MAP.MainMenuItemIndex := PKeyTable3(@DATEN.Data1400[$CE])^[UnrecoveredState[$2C]];
{$IFDEF ENGLISH}
      if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
        MAP.MainMenuItemIndex := PKeyTable3(@DATEN.Data1400[$CE])^[10];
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
(UnrecoveredState[$2D]);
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
  BlockWrite(F, Obj.F180^, 12);
  BlockWrite(F, Obj.F184^, 1920);
  BlockWrite(F, Obj.F1AC, 1);
  BlockWrite(F, Obj.Pad1AD, 1);
  BlockWrite(F, Obj.F1AE, 24);
  BlockWrite(F, Obj.F1C6, 24);
  BlockWrite(F, Obj.F1DE, 12);
  BlockWrite(F, Obj.F1EA, 1);
  BlockWrite(F, Obj.F1EB, 1);
  BlockWrite(F, Obj.F1EC, 1);
  BlockWrite(F, Obj.F1ED^, 24);
  BlockWrite(F, Obj.Pad1F9, 1);
  BlockWrite(F, Obj.F1FE, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x000334a0 }
procedure ReadBuildMenuState;
begin
  {$I-}
  BlockRead(F, Obj.F180^, 12);
  BlockRead(F, Obj.F184^, 1920);
  BlockRead(F, Obj.F1AC, 1);
  BlockRead(F, Obj.Pad1AD, 1);
  BlockRead(F, Obj.F1AE, 24);
  BlockRead(F, Obj.F1C6, 24);
  BlockRead(F, Obj.F1DE, 12);
  BlockRead(F, Obj.F1EA, 1);
  BlockRead(F, Obj.F1EB, 1);
  BlockRead(F, Obj.F1EC, 1);
  BlockRead(F, Obj.F1ED^, 24);
  BlockRead(F, Obj.Pad1F9, 1);
  BlockRead(F, Obj.F1FE, 1);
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
  TMidiDirectoryView = packed record
    Prefix: array[0..$79] of Byte;
    Directory: string[144];
  end;
var
  PreviousTrackIndex: Integer;
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
  PlaybackState: TMidiPlaybackStateView absolute MAP.EndingMusicStateView;
  MusicPath: TMidiDirectoryView absolute MAP.Pad4E8C;
begin
  if DATEN.Pair005A[1] <> 0 then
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
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MusicPath.Directory +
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
  if DATEN.Pair005A[1] <> 0 then begin end;
end;

{ ADDRESS: MAIN 0x00033814 }
procedure CloseMidiPlayer;
begin
  if DATEN.Pair005A[1] <> 0 then begin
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
  TMidiDirectoryView = packed record
    Prefix: array[0..$79] of Byte;
    Directory: string[144];
  end;
var
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
  PlaybackPosition: TMidiPlaybackPositionView absolute MAP.EndingMusicStateView;
  MusicPath: TMidiDirectoryView absolute MAP.Pad4E8C;
begin
  if DATEN.Pair005A[1] = 0 then
  begin
    PlaybackPosition.LastPlaybackPosition := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MusicPath.Directory +
      Playlist.TrackFileNames[PlaybackPosition.SelectedTrackIndex];
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    DATEN.Pair005A[1] := 1;
  end;
end;

{ ADDRESS: MAIN 0x000338c5 }
procedure StopMusicPlayback;
begin
  if DATEN.Pair005A[1] <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
    DATEN.Pair005A[1] := 0;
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
  TRangeView3 = packed record
    Prefix: array[0..21] of Byte;
    Rows: array[0..22, 0..1] of Integer;
  end;
var
  Index: ShortInt;
  Ranges: TRangeView3 absolute DATEN.Pair12AA;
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
  TRangeView3 = packed record
    Prefix: array[0..21] of Byte;
    Rows: array[0..22, 0..1] of Integer;
  end;
var
  Index: ShortInt;
{$IFDEF ENGLISH}
  MenuItem: ShortInt;
{$ENDIF}
  Ranges: TRangeView3 absolute DATEN.Pair12AA;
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
  TFlags3 = set of 0..7;
begin
  MAP.HoldMouseHistory := 0;
  if 3 in TFlags3(MAP.PointerInput.ShiftBits) then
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
procedure ScreenPointToMapCell(Y, X: Integer; var A0);
type
  TMapForm3 = packed record
    Prefix: array[0..$183] of Byte;
    Image: TImage;
  end;
  PMapForm3 = ^TMapForm3;
  TColumnOffsets3 = array[0..3, 0..1, 0..19] of Integer;
  PColumnOffsets3 = ^TColumnOffsets3;
  TRowOffsets3 = array[0..3, 0..1, 0..26] of Integer;
  PRowOffsets3 = ^TRowOffsets3;
  TStepOffsets3 = array[0..3, 0..1] of Integer;
  PStepOffsets3 = ^TStepOffsets3;
  TTerrainMap3 = array[0..3, 0..18] of Byte;
  PTerrainMap3 = ^TTerrainMap3;
  TFrames3 = array[0..18, 0..5] of Integer;
  PFrames3 = ^TFrames3;
  PFramePointer3 = ^PFrames3;
  THeightOffsets3 = packed record
    Prefix: array[0..7] of Byte;
    Values: array[0..16] of Integer;
  end;
var
  Column, YOffset, Top, PixelY, PixelX, NextParity, Parity, MouseY: Integer;
  WorldX, WorldY, Height, Terrain, HeightPixels: Integer;
  Found: Boolean;
  ResultPoint: TPoint absolute A0;
  Heights: THeightOffsets3 absolute DATEN.Pair00A4;
begin
  X := X - TControl(MAP.MainScreenFormPtr).Left - PMapForm3(MAP.MainScreenFormPtr)^.Image.Left;
  X := GFX.MaxInt32(0, X);
  X := GFX.MinInt32(PMapForm3(MAP.MainScreenFormPtr)^.Image.Width, X);
  Y := Y - TControl(MAP.MainScreenFormPtr).Top - PMapForm3(MAP.MainScreenFormPtr)^.Image.Top;
  Y := GFX.MaxInt32(0, Y);
  Y := GFX.MinInt32(PMapForm3(MAP.MainScreenFormPtr)^.Image.Height, Y);
  Column := X div 32;
  GFX.CacheBitmapCanvasHandles;
  MouseY := Y;
  Parity := (Column mod 2 + Integer(MAP.ViewportParityBias)) mod 2;
  Found := False;
  YOffset := -16;
  WorldX := PColumnOffsets3(MAP.ColumnTileXOffsetsPtr)^[DATEN.MapFacing, Parity, Column] + MAP.ViewportOriginXSigned +
    PRowOffsets3(MAP.RowTileXOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
  WorldY := PColumnOffsets3(MAP.ColumnTileYOffsetsPtr)^[DATEN.MapFacing, Parity, Column] + MAP.ViewportOriginYSigned +
    PRowOffsets3(MAP.RowTileYOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
  NextParity := 1 - Parity;
  repeat
    if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= 250) and (WorldY <= 250) then
    begin
      Height := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
      Terrain := PTerrainMap3(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing, MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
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
      WorldX := WorldX - PStepOffsets3(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
      WorldY := WorldY - PStepOffsets3(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
      if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= 250) and (WorldY <= 250) then
      begin
        Height := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
        Terrain := PTerrainMap3(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing, MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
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
        PFramePointer3(@MAP.Pad54DC[2])^^[Terrain, 1] + PixelX,
        PFramePointer3(@MAP.Pad54DC[2])^^[Terrain, 2] + PixelY) = 0 then
      begin
        ResultPoint.X := WorldX - PStepOffsets3(MAP.RowStepXTablePtr)^[DATEN.MapFacing, 1 - NextParity];
        ResultPoint.Y := WorldY - PStepOffsets3(MAP.RowStepYTablePtr)^[DATEN.MapFacing, 1 - NextParity];
      end
      else
      begin
        ResultPoint.X := WorldX;
        ResultPoint.Y := WorldY;
      end;
    end;
    YOffset := YOffset + 16;
    WorldX := WorldX + PStepOffsets3(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
    WorldY := WorldY + PStepOffsets3(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
    NextParity := 1 - NextParity;
  until Found;
end;
{$F+}

{ ADDRESS: MAIN 0x00033d8d }
procedure ReadCursorMapCell(var A0);
var P: TPoint;
begin
  WinProcs.GetCursorPos(P);
  ScreenPointToMapCell(P.Y, P.X, A0);
end;

{ ADDRESS: MAIN 0x00033dad }
procedure ReadCursorMapCellAbovePointer(var A0);
var P: TPoint;
begin
  WinProcs.GetCursorPos(P);
  P.Y := P.Y - $10;
  ScreenPointToMapCell(P.Y, P.X, A0);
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
