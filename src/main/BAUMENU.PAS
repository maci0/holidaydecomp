unit Baumenu;
{ Pascal reconstruction of German code segment 3 (16053 bytes).
  Role: form TBaumenue (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils{$IFDEF HD_WIN32}, UIBASE{$ENDIF};

const
  { Main-menu items are the mode-bar cells 0..22; this value means none. }
  NoMainMenuItem = 23;

type
  TBuildMenuHitCell = packed record
    case Byte of
      0: (Left, Top, Right, Bottom: SmallInt);
      1: (Coordinates: array[0..3] of SmallInt);
  end;
  TBuildMenuHitTable = array[1..2, 0..31] of TBuildMenuHitCell;
  PBuildMenuHitTable = ^TBuildMenuHitTable;
  TBuildMenuStrings = array[0..9] of string[255];
  PBuildMenuStrings = ^TBuildMenuStrings;
  { Native building modes use indices 9 through 20. }
  TBuildMenuModeCaptions = array[9..20] of string[255];
  PBuildMenuModeCaptions = ^TBuildMenuModeCaptions;
  TBuildMenuModeBytes = array[9..20] of Byte;
  PBuildMenuModeBytes = ^TBuildMenuModeBytes;
  TBuildMenuModeWords = array[9..20] of SmallInt;
  PBuildMenuModeWords = ^TBuildMenuModeWords;
  TBuildMenuChoices = array[9..20, 0..19, 0..3] of SmallInt;
  PBuildMenuChoices = ^TBuildMenuChoices;
  TBuildMenuModeMap = packed record
    Prefix: array[0..69] of Byte;
    Modes: array[0..11] of SmallInt;
  end;
  TBuildMenuBitmaps = packed record
    GrassBackground, SandBackground: Graphics.TBitmap;
    FirstLayoutBackground, SecondLayoutBackground: Graphics.TBitmap;
    PressedButton, RotationButton, PressedRotationButton: Graphics.TBitmap;
    PressedScrollUp, PressedScrollDown: Graphics.TBitmap;
  end;
  { Field view of a whole TBaumenue instance: TForm fields, Baumenuebild, then PrivateStateStorage. }
  TBuildMenuState = packed record
    InheritedFormFields: array[0..{$IFDEF HD_WIN32}VclFormBytes - 1{$ELSE}379{$ENDIF}] of Byte;
    MenuImage: TImage;
    ChoiceCounts: PBuildMenuModeBytes;
    ChoiceVariants: PBuildMenuChoices;
    MenuBitmaps: TBuildMenuBitmaps;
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
    ModeCaptions: PBuildMenuModeCaptions;
    TitleDoubleClick: Byte;
    ControlBounds: PBuildMenuHitTable;
    ActiveToolLayoutShown: Byte;
  end;
  PBuildMenuState = ^TBuildMenuState;

function HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt; var Obj: TBuildMenuState): Boolean;
{$IFDEF ENGLISH}
procedure ResetBuildMode14Scroll(var Obj: TBuildMenuState);
{$ENDIF}
procedure LoadBuildMenuCaptionsAndBounds(var Obj: TBuildMenuState);
procedure DrawBuildingPreview(var Obj: TBuildMenuState);
procedure DrawBuildingPreviewBackground(var Obj: TBuildMenuState);
procedure RestoreBuildMenuControlBitmap(ControlIndex: ShortInt; var Obj: TBuildMenuState);
procedure RestoreBuildRotationButton(var Obj: TBuildMenuState);
procedure RestoreBuildMenuRect(X0, Y0, X1, Y1: Integer; var Obj: TBuildMenuState);
procedure DrawBuildMenuControlText(ControlIndex: ShortInt; Alignment, FontIndex: Word; Text: string; var Obj: TBuildMenuState);
procedure DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string; var Obj: TBuildMenuState);
procedure DrawSelectedBuildingDetails(var Obj: TBuildMenuState);
procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string; var Obj: TBuildMenuState);
procedure DrawBuildMenuChoiceList(var Obj: TBuildMenuState);
procedure DrawBuildMenuModeLabels(var Obj: TBuildMenuState);
procedure RestoreBuildMenuCloseButton(Menu: Pointer);
procedure ReleaseBuildRotationButton(Menu: Pointer);
procedure RestoreBuildMenuKeepToolButton(var Obj: TBuildMenuState);
procedure RestoreBuildMenuCancelButton(var Obj: TBuildMenuState);
procedure DrawPressedBuildMenuCloseButton(var Obj: TBuildMenuState);
procedure DrawPressedBuildRotationButton(var Obj: TBuildMenuState);
procedure DrawPressedBuildMenuKeepToolButton(var Obj: TBuildMenuState);
procedure DrawPressedBuildMenuCancelButton(var Obj: TBuildMenuState);
procedure DrawPressedBuildScrollUpButton(var Obj: TBuildMenuState);
procedure RestoreBuildScrollUpButton(var Menu);
procedure DrawPressedBuildScrollDownButton(var Obj: TBuildMenuState);
procedure RestoreBuildScrollDownButton(var Menu);
procedure SelectBuildChoiceAtListY(ListY: Integer; var Obj: TBuildMenuState);
procedure AddBuildMenuChoice(BuildingKind: Byte; var Obj: TBuildMenuState);
procedure RemoveBuildMenuChoice(BuildingKind: Byte; var Menu);
procedure RefreshSelectedBuildingPreview(var Menu);
{$IFDEF HD}{$IFDEF HD_WIN32}
procedure RotateSelectedBuildingChoice(var Obj: TBuildMenuState);
{$ENDIF}{$ENDIF}
procedure RefreshBuildMenuForActiveTool(var Obj: TBuildMenuState);
procedure ShowBuildMenuForActiveTool(var Obj: TBuildMenuState);
procedure InitializeBuildMenu(var Obj: TBuildMenuState);
procedure ReleaseBuildMenuTables(var Obj: TBuildMenuState);
procedure WriteBuildMenuState(var StateFile: file; var Obj: TBuildMenuState);
procedure ReadBuildMenuState(var StateFile: file; var Obj: TBuildMenuState);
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
procedure WriteCursorState(var StateFile: file);
procedure ReadCursorState(var StateFile: file);

type
  TBaumenue = class(TForm)
    Baumenuebild: TImage;
  public
    { Called by menu handlers and other units when the build menu must collapse. }
    procedure CollapseBuildMenu;
  private
    { TBuildMenuState exposes the named fields over this same storage. }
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
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, WINTYPES, MMSYSTEM, SESSION, BACKGROU, DATEN, MAPTOOLS, SCHIRM, ENDE, GFX, DARSTELL,
  WAVEFX, SCHLUSS, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, MMSystem, BACKGROU, DATEN, SCHIRM, ENDE, GFX, DARSTELL, SCHLUSS, SOUND,
  MAP;
{$ENDIF}

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x0003015f }
procedure ResetBuildMode14Scroll(var Obj: TBuildMenuState);
begin
  Obj.FirstVisibleChoice^[14] := 0;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x0003015f }
function HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt; var Obj: TBuildMenuState): Boolean;
begin
  HitTestBuildMenuControl := GFX.PointWithinBounds(X, Y,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left, Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right, Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Bottom);
end;

{ ADDRESS: MAIN 0x00030208 }
procedure TBaumenue.BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if Button = mbLeft then
  begin
    if HitTestBuildMenuControl(X, Y, 1, PBuildMenuState(Self)^) then
    begin
      PBuildMenuState(Self)^.PressedControl := 1;
      DrawPressedBuildMenuCloseButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if (PBuildMenuState(Self)^.CanRotateChoice <> 0) and HitTestBuildMenuControl(X, Y, 10, PBuildMenuState(Self)^) then
    begin
      PBuildMenuState(Self)^.PressedControl := 10;
      DrawPressedBuildRotationButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 5, PBuildMenuState(Self)^) then
    begin
      PBuildMenuState(Self)^.PressedControl := 5;
      DrawPressedBuildScrollUpButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 7, PBuildMenuState(Self)^) then
    begin
      PBuildMenuState(Self)^.PressedControl := 7;
      DrawPressedBuildScrollDownButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 8, PBuildMenuState(Self)^) then
    begin
      SelectBuildChoiceAtListY(Y - PBuildMenuState(Self)^.ControlBounds^[PBuildMenuState(Self)^.LayoutIndex, 8].Top,
        PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
      if ssDouble in Shift then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if HitTestBuildMenuControl(X, Y, 31, PBuildMenuState(Self)^) then
    begin
      PBuildMenuState(Self)^.PressedControl := 31;
      DrawPressedBuildMenuKeepToolButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 29, PBuildMenuState(Self)^) then
    begin
      PBuildMenuState(Self)^.PressedControl := 29;
      DrawPressedBuildMenuCancelButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end;
  if HitTestBuildMenuControl(X, Y, 2, PBuildMenuState(Self)^) then
  begin
    PBuildMenuState(Self)^.PressedControl := 2;
    WinProcs.GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - TBaumenue(MAP.BuildMenuFormPtr).Left;
    DragOffset.Y := DragOffset.Y - TBaumenue(MAP.BuildMenuFormPtr).Top;
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
    PBuildMenuState(Self)^.TitleDoubleClick := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00030461 }
procedure TBaumenue.BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if PBuildMenuState(Self)^.PressedControl = 2 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;
end;

{ ADDRESS: MAIN 0x000304e7 }
procedure TBaumenue.BaumenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if PBuildMenuState(Self)^.PressedControl = 1 then
    begin
      RestoreBuildMenuCloseButton(@PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 1, PBuildMenuState(Self)^) then
      begin
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeAndSelectDefault(PBuildMenuState(Self)^.MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuState(Self)^.PressedControl = 29 then
    begin
      RestoreBuildMenuCancelButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 29, PBuildMenuState(Self)^) then
      begin
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeAndSelectDefault(PBuildMenuState(Self)^.MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuState(Self)^.PressedControl = 31 then
    begin
      RestoreBuildMenuKeepToolButton(PBuildMenuState(Self)^);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 31, PBuildMenuState(Self)^) then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if PBuildMenuState(Self)^.PressedControl = 10 then
    begin
      ReleaseBuildRotationButton(@PBuildMenuState(Self)^);
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 10, PBuildMenuState(Self)^) then
      begin
        PBuildMenuState(Self)^.ChoiceRotation[PBuildMenuState(Self)^.BuildMode] :=
          (PBuildMenuState(Self)^.ChoiceRotation[PBuildMenuState(Self)^.BuildMode] + 1) mod 4;
        DrawSelectedBuildingDetails(PBuildMenuState(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if PBuildMenuState(Self)^.PressedControl = 5 then
    begin
      RestoreBuildScrollUpButton(PBuildMenuState(Self)^);
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 5, PBuildMenuState(Self)^) then
      begin
        PBuildMenuState(Self)^.FirstVisibleChoice^[PBuildMenuState(Self)^.BuildMode] :=
          GFX.MaxInt32(0, PBuildMenuState(Self)^.FirstVisibleChoice^[PBuildMenuState(Self)^.BuildMode] - 1);
        DrawBuildMenuChoiceList(PBuildMenuState(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if PBuildMenuState(Self)^.PressedControl = 7 then
    begin
      RestoreBuildScrollDownButton(PBuildMenuState(Self)^);
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 7, PBuildMenuState(Self)^) then
      begin
        PBuildMenuState(Self)^.FirstVisibleChoice^[PBuildMenuState(Self)^.BuildMode] :=
          GFX.MinInt32(GFX.MaxInt32(0,
              Integer(PBuildMenuState(Self)^.ChoiceCounts^[PBuildMenuState(Self)^.BuildMode]) -
                DATEN.BuildMenuCycleKeys.VisibleRows[PBuildMenuState(Self)^.LayoutIndex]),
            PBuildMenuState(Self)^.FirstVisibleChoice^[PBuildMenuState(Self)^.BuildMode] + 1);
        DrawBuildMenuChoiceList(PBuildMenuState(Self)^);
      end;
      Baumenuebild.Refresh;
    end;
  end;
  if (PBuildMenuState(Self)^.PressedControl = 2) and (PBuildMenuState(Self)^.TitleDoubleClick = 0) then
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight :=
{$IFDEF HD}
      Baumenuebild.Height;
{$ELSE}
      PBuildMenuState(Self)^.ControlBounds^[PBuildMenuState(Self)^.LayoutIndex, 0].Bottom + 1;
{$ENDIF}
  PBuildMenuState(Self)^.PressedControl := 0;
end;

{ ADDRESS: MAIN 0x0003080f }
procedure LoadBuildMenuCaptionsAndBounds(var Obj: TBuildMenuState);
type
  TBuildMenuGameDirectoryPath = string[144];
var
  Mode: Byte;
  EntryIndex, VariantIndex: Integer;
  CaptionIndex, ControlIndex, FieldIndex: ShortInt;
  DataFile: Text;
  Line: string;
  TextPath: TBuildMenuGameDirectoryPath absolute MAP.TextFilesDirectory;
begin
  {$I-}
  Assign(DataFile, TextPath + 'Baumenu.txt');
  Reset(DataFile);
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt(0);
  for EntryIndex := 9 to 20 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt(0);
    Obj.ModeCaptions^[EntryIndex] := Line;
  end;
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt(0);
  for CaptionIndex := 0 to 9 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt(0);
    Obj.ControlCaptions^[CaptionIndex] := Line;
  end;
  Close(DataFile);
  Assign(DataFile, MAP.GameDataDirectory + 'Baumenu.dat');
  Reset(DataFile);
  for Mode := 9 to 20 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt(0);
    Obj.ChoiceCounts^[Mode] := 0;
    for EntryIndex := 0 to 19 do
    begin
      for VariantIndex := 0 to 3 do
        Read(DataFile, Obj.ChoiceVariants^[Mode, EntryIndex, VariantIndex]);
      if Obj.ChoiceVariants^[Mode, EntryIndex, 0] <> -1 then
        Inc(Obj.ChoiceCounts^[Mode]);
      ReadLn(DataFile);
    end;
  end;
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt(0);
  for EntryIndex := 1 to 2 do
    for ControlIndex := 0 to 31 do
    begin
      if not Eof(DataFile) then
        ReadLn(DataFile, Line)
      else
        Halt(0);
      for FieldIndex := 0 to 3 do
      begin
        Obj.ControlBounds^[EntryIndex, ControlIndex].Coordinates[FieldIndex] := StrToInt(Copy(Line, 1, 5));
        Delete(Line, 1, 5);
      end;
    end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x00030e4d }
procedure DrawBuildingPreview(var Obj: TBuildMenuState);
type
  TBuildPreviewFrames = GFX.TAllocatedBuildingSpritePositions;
  PBuildPreviewFrames = ^TBuildPreviewFrames;
  TBuildPreviewDefinitions = GFX.TAllocatedFootprintTable;
  PBuildPreviewDefinitions = ^TBuildPreviewDefinitions;
var
  DestinationDC: HDC;
  CenterX, CenterY, ClipWidth, ClipHeight: Integer;
  FirstTile, VariantSpan, UnusedFrameWord: Word;
  Column, Row: Integer;
  ColumnCount, RowCount: Word;
  Sum, WholeWidth, WholeHeight, XBase, YBase: Integer;
{$IFDEF FREE_DATA}
  PreviewScale, PreviewLeft, PreviewTop, HeightScale, StretchMode: Integer;
{$ENDIF}
  Tile: Word;
  Kind: Byte;
  Defs: PBuildPreviewDefinitions absolute MAP.TileRenderDefinitionsPtr;
  Frames: PBuildPreviewFrames absolute MAP.BuildingPositionPointerStorage;

{$F-}
  { ADDRESS: MAIN 0x00030b9a }
  procedure BlitBuildPreviewTile(Tile, Bank: Word; X, Y: Integer);
  var
    LeftClip, RightClip, TopClip, BottomClip, BlitWidth, BlitHeight: Integer;
  begin
{$IFDEF FREE_DATA}
    if PreviewScale < 100 then
    begin
      BlitWidth := ((X + Frames^[Tile].Width) * PreviewScale) div 100 - (X * PreviewScale) div 100;
      BlitHeight := ((Y + Frames^[Tile].Height) * PreviewScale) div 100 - (Y * PreviewScale) div 100;
      X := PreviewLeft + (X * PreviewScale) div 100;
      Y := PreviewTop + (Y * PreviewScale) div 100;
{$IFDEF HD}{$IFDEF HD_WIN32}
      MapPreviewTileBlt(Obj.MenuImage, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].AndX, Frames^[Tile].AndY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCAND);
      MapPreviewTileBlt(Obj.MenuImage, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].XorX, Frames^[Tile].XorY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCINVERT);
{$ELSE}
      WinProcs.StretchBlt(DestinationDC, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].AndX, Frames^[Tile].AndY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCAND);
      WinProcs.StretchBlt(DestinationDC, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].XorX, Frames^[Tile].XorY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCINVERT);
{$ENDIF}{$ELSE}
      WinProcs.StretchBlt(DestinationDC, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].AndX, Frames^[Tile].AndY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCAND);
      WinProcs.StretchBlt(DestinationDC, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].XorX, Frames^[Tile].XorY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCINVERT);
{$ENDIF}
      Exit;
    end;
{$ENDIF}
    LeftClip := GFX.ClampNonNegative(-X);
    TopClip := GFX.ClampNonNegative(-Y);
    BlitWidth := Frames^[Tile].Width;
    BlitHeight := Frames^[Tile].Height;
    RightClip := GFX.ClampNonNegative(X + BlitWidth - ClipWidth);
    BottomClip := GFX.ClampNonNegative(Y + BlitHeight - ClipHeight);
    X := Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + X + LeftClip;
    Y := Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + Y + TopClip;
    BlitWidth := BlitWidth - LeftClip - RightClip;
    BlitHeight := BlitHeight - TopClip - BottomClip;
{$IFDEF HD}{$IFDEF HD_WIN32}
    if (BlitWidth > 0) and (BlitHeight > 0) then
    begin
      MapPreviewTileBlt(Obj.MenuImage, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].AndX + LeftClip, Frames^[Tile].AndY + TopClip, BlitWidth, BlitHeight, SRCAND);
      MapPreviewTileBlt(Obj.MenuImage, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].XorX + LeftClip, Frames^[Tile].XorY + TopClip, BlitWidth, BlitHeight, SRCINVERT);
    end;
    Exit;
{$ENDIF}{$ENDIF}
    if BlitWidth = 62 then
    begin
      WinProcs.BitBlt(DestinationDC, X, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].AndX, Frames^[Tile].AndY + TopClip, SRCAND);
      WinProcs.BitBlt(DestinationDC, X, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].XorX, Frames^[Tile].XorY + TopClip, SRCINVERT);
      WinProcs.BitBlt(DestinationDC, X + 30, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].AndX + 30, Frames^[Tile].AndY + TopClip, SRCAND);
      WinProcs.BitBlt(DestinationDC, X + 30, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].XorX + 30, Frames^[Tile].XorY + TopClip, SRCINVERT);
    end
    else if (BlitWidth > 0) and (BlitHeight > 0) then
    begin
      WinProcs.BitBlt(DestinationDC, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].AndX + LeftClip, Frames^[Tile].AndY + TopClip, SRCAND);
      WinProcs.BitBlt(DestinationDC, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].XorX + LeftClip, Frames^[Tile].XorY + TopClip, SRCINVERT);
    end;
  end;
{$F+}

begin
  GFX.CacheBitmapCanvasHandles;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  Kind := MAP.SelectedConstructionKindByte;
  DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Kind)^, 0);
  FirstTile := Word(Defs^[Kind].FirstObjectIndex);
  { kept: VariantSpan is not read; dropping the store changes the generated code. }
  VariantSpan := Word(Defs^[Kind].VariantSpan);
  ClipWidth := Obj.ControlBounds^[Obj.LayoutIndex, 9].Right - Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + 1;
  ClipHeight := Obj.ControlBounds^[Obj.LayoutIndex, 9].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + 1;
  { kept: the original never reads CenterX/CenterY; dropping the stores changes the generated code. }
  CenterX := Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + ClipWidth div 2;
  CenterY := Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + ClipHeight div 2;
  ColumnCount := Word(Defs^[Kind].Width);
  RowCount := Word(Defs^[Kind].Height);
  Sum := ColumnCount + RowCount;
  WholeWidth := Sum * 31;
  WholeHeight := Sum * 16 + Frames^[FirstTile].Lift;
  XBase := (ClipWidth - WholeWidth) div 2;
  YBase := (ClipHeight - WholeHeight) div 2 + Frames^[FirstTile].Lift;
{$IFDEF FREE_DATA}
  PreviewScale := 100;
  if (Frames^[FirstTile].Ground = 0) and (Frames^[FirstTile].Height = 48) then
  begin
    WholeWidth := WholeWidth + 2;
    PreviewScale := ((ClipWidth - 8) * 100) div WholeWidth;
    HeightScale := ((ClipHeight - 8) * 100) div WholeHeight;
    if HeightScale < PreviewScale then
      PreviewScale := HeightScale;
    if PreviewScale < 100 then
    begin
      PreviewLeft := CenterX - (WholeWidth * PreviewScale) div 200;
      PreviewTop := CenterY - (WholeHeight * PreviewScale) div 200;
      XBase := 0;
      YBase := Frames^[FirstTile].Lift;
      StretchMode := WinProcs.SetStretchBltMode(DestinationDC, COLORONCOLOR);
    end;
  end;
{$ENDIF}
  for Column := 0 to ColumnCount - 1 do
    for Row := 0 to RowCount - 1 do
    begin
      Tile := FirstTile + Word(Column) + Word(Row) * ColumnCount;
      BlitBuildPreviewTile(Tile, Defs^[Kind].ObjectSheetIndex,
        (Integer(RowCount) - 1 - Row + Column) * 31 + XBase + Frames^[Tile].ShiftX,
        YBase - Frames^[Tile].Lift + (Column + Row) * 16);
    end;
{$IFDEF FREE_DATA}
  if PreviewScale < 100 then
    WinProcs.SetStretchBltMode(DestinationDC, StretchMode);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000310a9 }
procedure DrawBuildingPreviewBackground(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
  SelectedKind: SmallInt absolute MAP.SelectedConstructionKindStorage;
  PlacementRules: GFX.PPlacementTileRuleTable absolute MAP.BuildingAttributesPtr;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  if PlacementRules^[SelectedKind].TerrainPlacementRule = 0 then
    BlitScaledUI(Obj.MenuImage,
      Obj.ControlBounds^[Obj.LayoutIndex, 9].Left, Obj.ControlBounds^[Obj.LayoutIndex, 9].Top,
      Obj.ControlBounds^[Obj.LayoutIndex, 9].Right - Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + 1,
      Obj.ControlBounds^[Obj.LayoutIndex, 9].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + 1,
      Obj.MenuBitmaps.SandBackground, 0, 0)
  else
    BlitScaledUI(Obj.MenuImage,
      Obj.ControlBounds^[Obj.LayoutIndex, 9].Left, Obj.ControlBounds^[Obj.LayoutIndex, 9].Top,
      Obj.ControlBounds^[Obj.LayoutIndex, 9].Right - Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + 1,
      Obj.ControlBounds^[Obj.LayoutIndex, 9].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + 1,
      Obj.MenuBitmaps.GrassBackground, 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  { The terrain placement rule also selects the preview background. }
  if PlacementRules^[SelectedKind].TerrainPlacementRule = 0 then
    SourceDC := Obj.MenuBitmaps.SandBackground.Canvas.Handle
  else
    SourceDC := Obj.MenuBitmaps.GrassBackground.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Right - Obj.ControlBounds^[Obj.LayoutIndex, 9].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 9].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 9].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000311ce }
procedure RestoreBuildMenuControlBitmap(ControlIndex: ShortInt; var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  case Obj.LayoutIndex of
    1: BlitScaledUI(Obj.MenuImage,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left + 1,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top + 1,
         Obj.MenuBitmaps.FirstLayoutBackground,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top);
    2: BlitScaledUI(Obj.MenuImage,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left + 1,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top + 1,
         Obj.MenuBitmaps.SecondLayoutBackground,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
         Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top);
  end;
  Exit;
{$ENDIF}{$ENDIF}
  case Obj.LayoutIndex of
    1: SourceDC := Obj.MenuBitmaps.FirstLayoutBackground.Canvas.Handle;
    2: SourceDC := Obj.MenuBitmaps.SecondLayoutBackground.Canvas.Handle;
  end;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top + 1,
    SourceDC, Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031374 }
procedure RestoreBuildRotationButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  DrawBuildRotateGlyph(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Right - Obj.ControlBounds^[Obj.LayoutIndex, 10].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 10].Top + 1,
    Obj.MenuBitmaps.RotationButton, False);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Obj.MenuBitmaps.RotationButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Right - Obj.ControlBounds^[Obj.LayoutIndex, 10].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 10].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031468 }
procedure RestoreBuildMenuRect(X0, Y0, X1, Y1: Integer; var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  case Obj.LayoutIndex of
    1: BlitScaledUI(Obj.MenuImage, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, Obj.MenuBitmaps.FirstLayoutBackground, X0, Y0);
    2: BlitScaledUI(Obj.MenuImage, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, Obj.MenuBitmaps.SecondLayoutBackground, X0, Y0);
  end;
  Exit;
{$ENDIF}{$ENDIF}
  case Obj.LayoutIndex of
    1: SourceDC := Obj.MenuBitmaps.FirstLayoutBackground.Canvas.Handle;
    2: SourceDC := Obj.MenuBitmaps.SecondLayoutBackground.Canvas.Handle;
  end;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, SourceDC, X0, Y0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031502 }
procedure DrawBuildMenuControlText(ControlIndex: ShortInt; Alignment, FontIndex: Word; Text: string; var Obj: TBuildMenuState);
begin
  RestoreBuildMenuControlBitmap(ControlIndex, Obj);
  GFX.DrawBitmapText(Obj.MenuImage, FontIndex,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top - 1,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right - Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    0, Alignment, Text);
end;

{ ADDRESS: MAIN 0x000315e1 }
procedure DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string; var Obj: TBuildMenuState);
begin
  GFX.DrawBitmapText(Obj.MenuImage, 9,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Top + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Right -
      Obj.ControlBounds^[Obj.LayoutIndex, ControlIndex].Left, 0, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x000316c8 }
procedure DrawSelectedBuildingDetails(var Obj: TBuildMenuState);
begin
  Obj.CanRotateChoice := 0;
  case Obj.BuildMode of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        if Obj.ChoiceVariants^[Obj.BuildMode, Obj.SelectedChoice[Obj.BuildMode], 1] <> -1 then
          Obj.CanRotateChoice := 1;
        if Obj.CanRotateChoice <> 0 then
          MAP.SelectedConstructionKindWord := Obj.ChoiceVariants^[Obj.BuildMode, Obj.SelectedChoice[Obj.BuildMode],
            Obj.ChoiceRotation[Obj.BuildMode]]
        else
          MAP.SelectedConstructionKindWord := Obj.ChoiceVariants^[Obj.BuildMode, Obj.SelectedChoice[Obj.BuildMode], 0];
      end;
  end;
  DrawBuildMenuControlText(11, 1, 10, MAP.BuildingLongNamesPtr^[MAP.SelectedConstructionKindWord], Obj);
  DrawBuildMenuControlText(14, 2, 9,
    GFX.FormatScaledInteger(GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].BasePrice), Obj);
  DrawBuildMenuControlText(17, 2, 9,
    IntToStr(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].BuildTime), Obj);
  DrawBuildMenuControlText(18, 0, 9,
    MAP.BuildingCategoryNamesPtr^[
      GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].Category], Obj);
  DrawBuildMenuControlText(20, 2, 9,
    GFX.FormatScaledInteger(GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].MaintenanceCost),
    Obj);
  DrawBuildMenuControlText(26, 2, 9,
    GFX.FormatScaledInteger(GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].RevenueRate),
    Obj);
  DrawBuildMenuControlText(23, 2, 9,
    IntToStr(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].Capacity), Obj);
  DrawBuildingPreviewBackground(Obj);
  DrawBuildingPreview(Obj);
  if Obj.CanRotateChoice <> 0 then RestoreBuildRotationButton(Obj);
end;

const
  ChoiceRowHeight = 15;

{ ADDRESS: MAIN 0x00031917 }
procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string; var Obj: TBuildMenuState);
var
  RowTop: Integer;
begin
  RowTop := Obj.ControlBounds^[Obj.LayoutIndex, 8].Top + 2 + Row * ChoiceRowHeight;
  RestoreBuildMenuRect(Obj.ControlBounds^[Obj.LayoutIndex, 8].Left, RowTop + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 8].Right, RowTop + ChoiceRowHeight, Obj);
  if Selected <> 0 then
    GFX.DrawBitmapText(Obj.MenuImage, 10, Obj.ControlBounds^[Obj.LayoutIndex, 8].Left + 2, RowTop, 200, 0, TextAlignLeft, Text)
  else
    GFX.DrawBitmapText(Obj.MenuImage, 9, Obj.ControlBounds^[Obj.LayoutIndex, 8].Left + 2, RowTop, 200, 0, TextAlignLeft, Text);
end;

{ ADDRESS: MAIN 0x00031a43 }
procedure DrawBuildMenuChoiceList(var Obj: TBuildMenuState);
var
  ChoiceIndex, Row: Integer;
begin
  case Obj.BuildMode of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        Row := 0;
        ChoiceIndex := Obj.FirstVisibleChoice^[Obj.BuildMode];
        while (DATEN.BuildMenuCycleKeys.VisibleRows[Obj.LayoutIndex] > Row) and
          (Integer(Obj.ChoiceCounts^[Obj.BuildMode]) > ChoiceIndex) do
        begin
          if Obj.SelectedChoice[Obj.BuildMode] = ChoiceIndex then
            DrawBuildChoiceRow(Row, 1, MAP.BuildingShortNamesPtr^[Obj.ChoiceVariants^[Obj.BuildMode, ChoiceIndex, 0]], Obj)
          else
            DrawBuildChoiceRow(Row, 0, MAP.BuildingShortNamesPtr^[Obj.ChoiceVariants^[Obj.BuildMode, ChoiceIndex, 0]], Obj);
          Inc(Row);
          Inc(ChoiceIndex);
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00031b5e }
procedure DrawBuildMenuModeLabels(var Obj: TBuildMenuState);
begin
  DrawBuildMenuControlText(3, 1, 1, Obj.ModeCaptions^[Obj.BuildMode], Obj);
  DrawBuildMenuControlText(13, 0, 9, Obj.ControlCaptions^[0], Obj);
  DrawBuildMenuControlText(15, 0, 9, PString(MAP.SharedTextPointers.CurrencyTextPtr)^, Obj);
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
procedure RestoreBuildMenuCloseButton(Menu: Pointer);
begin
  RestoreBuildMenuControlBitmap(1, PBuildMenuState(Menu)^);
end;

{ ADDRESS: MAIN 0x00031d12 }
procedure ReleaseBuildRotationButton(Menu: Pointer);
begin
  RestoreBuildRotationButton(PBuildMenuState(Menu)^);
end;

{ ADDRESS: MAIN 0x00031d23 }
procedure RestoreBuildMenuKeepToolButton(var Obj: TBuildMenuState);
begin
  RestoreBuildMenuControlBitmap(30, Obj);
  DrawBuildMenuButtonLabel(30, Obj.ControlCaptions^[9], Obj);
end;

{ ADDRESS: MAIN 0x00031d50 }
procedure RestoreBuildMenuCancelButton(var Obj: TBuildMenuState);
begin
  RestoreBuildMenuControlBitmap(28, Obj);
  DrawBuildMenuButtonLabel(28, Obj.ControlCaptions^[8], Obj);
end;

{ ADDRESS: MAIN 0x00031d7d }
procedure DrawPressedBuildMenuCloseButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Right - Obj.ControlBounds^[Obj.LayoutIndex, 1].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 1].Top + 1,
    Graphics.TBitmap(MAP.SharedButtonBitmaps[1]), 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Right - Obj.ControlBounds^[Obj.LayoutIndex, 1].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 1].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 1].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031e6d }
procedure DrawPressedBuildRotationButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  DrawBuildRotateGlyph(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Right - Obj.ControlBounds^[Obj.LayoutIndex, 10].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 10].Top + 1,
    Obj.MenuBitmaps.PressedRotationButton, True);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Obj.MenuBitmaps.PressedRotationButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Right - Obj.ControlBounds^[Obj.LayoutIndex, 10].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 10].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 10].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031f61 }
procedure DrawPressedBuildMenuKeepToolButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Right - Obj.ControlBounds^[Obj.LayoutIndex, 30].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 30].Top + 1,
    Obj.MenuBitmaps.PressedButton, 0, 0);
  DrawBuildMenuButtonLabel(31, Obj.ControlCaptions^[9], Obj);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Obj.MenuBitmaps.PressedButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Right - Obj.ControlBounds^[Obj.LayoutIndex, 30].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 30].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 30].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
  DrawBuildMenuButtonLabel(31, Obj.ControlCaptions^[9], Obj);
end;

{ ADDRESS: MAIN 0x00032069 }
procedure DrawPressedBuildMenuCancelButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Right - Obj.ControlBounds^[Obj.LayoutIndex, 28].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 28].Top + 1,
    Obj.MenuBitmaps.PressedButton, 0, 0);
  DrawBuildMenuButtonLabel(29, Obj.ControlCaptions^[8], Obj);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Obj.MenuBitmaps.PressedButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Right - Obj.ControlBounds^[Obj.LayoutIndex, 28].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 28].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 28].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
  DrawBuildMenuButtonLabel(29, Obj.ControlCaptions^[8], Obj);
end;

{ ADDRESS: MAIN 0x00032171 }
procedure DrawPressedBuildScrollUpButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Right - Obj.ControlBounds^[Obj.LayoutIndex, 4].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 4].Top + 1,
    Obj.MenuBitmaps.PressedScrollUp, 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Obj.MenuBitmaps.PressedScrollUp.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Right - Obj.ControlBounds^[Obj.LayoutIndex, 4].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 4].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 4].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00032265 }
procedure RestoreBuildScrollUpButton(var Menu);
begin
  RestoreBuildMenuControlBitmap(4, PBuildMenuState(@Menu)^);
end;

{ ADDRESS: MAIN 0x00032278 }
procedure DrawPressedBuildScrollDownButton(var Obj: TBuildMenuState);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Obj.MenuImage,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Right - Obj.ControlBounds^[Obj.LayoutIndex, 6].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 6].Top + 1,
    Obj.MenuBitmaps.PressedScrollDown, 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Obj.MenuBitmaps.PressedScrollDown.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Obj.MenuImage).Handle;
{$ELSE}
  DestinationDC := Obj.MenuImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Left,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Top,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Right - Obj.ControlBounds^[Obj.LayoutIndex, 6].Left + 1,
    Obj.ControlBounds^[Obj.LayoutIndex, 6].Bottom - Obj.ControlBounds^[Obj.LayoutIndex, 6].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x0003236c }
procedure RestoreBuildScrollDownButton(var Menu);
begin
  RestoreBuildMenuControlBitmap(6, PBuildMenuState(@Menu)^);
end;

{ ADDRESS: MAIN 0x0003237f }
procedure SelectBuildChoiceAtListY(ListY: Integer; var Obj: TBuildMenuState);
begin
  ListY := ListY div ChoiceRowHeight;
  ListY := Obj.FirstVisibleChoice^[Obj.BuildMode] + ListY;
  if (ListY >= 0) and (Obj.SelectableCount[Obj.BuildMode] - 1 >= ListY) then
  begin
    Obj.SelectedChoice[Obj.BuildMode] := ListY;
    DrawBuildMenuChoiceList(Obj);
    DrawSelectedBuildingDetails(Obj);
  end;
end;

var
  ModeMap: TBuildMenuModeMap absolute DATEN.RenderOptionStorage;

{ ADDRESS: MAIN 0x000323f8 }
procedure AddBuildMenuChoice(BuildingKind: Byte; var Obj: TBuildMenuState);
var
  Mode: Integer;
begin
  Mode := ModeMap.Modes[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].ClassID];
  if Obj.ChoiceCounts^[Mode] < 20 then
  begin
    Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 0] := BuildingKind;
    case BuildingKind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      113, 117, 88, 92, 96, 100, 104:
        begin
          Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 1] := BuildingKind + 1;
          Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 2] := BuildingKind + 2;
          Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 3] := BuildingKind + 3;
        end;
    else
      if GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].QuarterTurnKind <> BuildingKind then
      begin
        Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 1] :=
          GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].QuarterTurnKind;
        Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 2] := BuildingKind;
        Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 3] :=
          GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].QuarterTurnKind;
      end
      else
      begin
        Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 1] := -1;
        Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 2] := -1;
        Obj.ChoiceVariants^[Mode, Obj.ChoiceCounts^[Mode], 3] := -1;
      end;
    end;
    Inc(Obj.ChoiceCounts^[Mode]);
    Inc(Obj.SelectableCount[Mode]);
  end;
end;

{ ADDRESS: MAIN 0x000326b9 }
procedure RemoveBuildMenuChoice(BuildingKind: Byte; var Menu);
var
  Mode, FoundIndex, ChoiceIndex: Integer;
  Obj: TBuildMenuState absolute Menu;
begin
  FoundIndex := 255;
  Mode := ModeMap.Modes[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].ClassID];
  for ChoiceIndex := 0 to Integer(Obj.ChoiceCounts^[Mode]) - 1 do
    if (BuildingKind = Obj.ChoiceVariants^[Mode, ChoiceIndex, 0]) or
      (BuildingKind = Obj.ChoiceVariants^[Mode, ChoiceIndex, 1]) or
      (BuildingKind = Obj.ChoiceVariants^[Mode, ChoiceIndex, 2]) or
      (BuildingKind = Obj.ChoiceVariants^[Mode, ChoiceIndex, 3]) then
    begin
      FoundIndex := ChoiceIndex;
{$IFDEF HD_WIN32}
      Break;
{$ELSE}
      ChoiceIndex := Integer(Obj.ChoiceCounts^[Mode]) - 1;
{$ENDIF}
    end;
  if FoundIndex <> 255 then
  begin
    for ChoiceIndex := FoundIndex to Integer(Obj.ChoiceCounts^[Mode]) - 2 do
    begin
      Obj.ChoiceVariants^[Mode, ChoiceIndex, 0] := Obj.ChoiceVariants^[Mode, ChoiceIndex + 1, 0];
      Obj.ChoiceVariants^[Mode, ChoiceIndex, 1] := Obj.ChoiceVariants^[Mode, ChoiceIndex + 1, 1];
      Obj.ChoiceVariants^[Mode, ChoiceIndex, 2] := Obj.ChoiceVariants^[Mode, ChoiceIndex + 1, 2];
      Obj.ChoiceVariants^[Mode, ChoiceIndex, 3] := Obj.ChoiceVariants^[Mode, ChoiceIndex + 1, 3];
    end;
    Obj.ChoiceVariants^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 0] := -1;
    Obj.ChoiceVariants^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 1] := -1;
    Obj.ChoiceVariants^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 2] := -1;
    Obj.ChoiceVariants^[Mode, Integer(Obj.ChoiceCounts^[Mode]) - 1, 3] := -1;
    Dec(Obj.ChoiceCounts^[Mode]);
    Dec(Obj.SelectableCount[Mode]);
    Obj.SelectedChoice[Mode] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000329f7 }
procedure RefreshSelectedBuildingPreview(var Menu);
begin
  DrawSelectedBuildingDetails(PBuildMenuState(@Menu)^);
  TBaumenue(@Menu).Baumenuebild.Refresh;
end;

{$IFDEF HD}{$IFDEF HD_WIN32}
procedure RotateSelectedBuildingChoice(var Obj: TBuildMenuState);
begin
  if Obj.CanRotateChoice <> 0 then
  begin
    Obj.ChoiceRotation[Obj.BuildMode] := (Obj.ChoiceRotation[Obj.BuildMode] + 1) mod 4;
    DrawSelectedBuildingDetails(Obj);
    Obj.MenuImage.Refresh;
    PlaySoundEffect(SoundButtonLow);
  end;
end;
{$ENDIF}{$ENDIF}

{ ADDRESS: MAIN 0x00032a17 }
procedure RefreshBuildMenuForActiveTool(var Obj: TBuildMenuState);
begin
  Obj.BuildMode := Byte(MAP.ActiveMapToolMode);
  Obj.MainMenuItem := MAP.MainMenuItemIndex;
  case Obj.BuildMode of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    10, 18, 14: Obj.LayoutIndex := 2;
  else
    Obj.LayoutIndex := 1;
  end;
  Obj.PressedControl := 0;
  Obj.MenuImage.Width := Obj.ControlBounds^[Obj.LayoutIndex, 0].Right + 1;
  Obj.MenuImage.Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;
  Obj.MenuImage.Left := 0;
  Obj.MenuImage.Top := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Obj.MenuImage);
  ScaleImage(Obj.MenuImage);
  TBaumenue(@Obj).Width := Obj.MenuImage.Width;
  if Obj.ActiveToolLayoutShown <> 0 then
  begin
    TBaumenue(@Obj).Height := Obj.MenuImage.Height;
    RaiseGamePanel(TBaumenue(@Obj), TControl(MAP.MainScreenFormPtr));
  end;
{$ENDIF}
  RestoreBuildMenuControlBitmap(0, Obj);
  DrawBuildMenuModeLabels(Obj);
  DrawSelectedBuildingDetails(Obj);
  Obj.MenuImage.Refresh;
end;

{ ADDRESS: MAIN 0x00032b01 }
procedure ShowBuildMenuForActiveTool(var Obj: TBuildMenuState);
begin
  Obj.BuildMode := Byte(MAP.ActiveMapToolMode);
  Obj.MainMenuItem := MAP.MainMenuItemIndex;
  case Obj.BuildMode of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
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
{$IFDEF HD}
  PrepareScaledBitmap(Obj.MenuImage);
  ScaleImage(Obj.MenuImage);
  TBaumenue(@Obj).Width := Obj.MenuImage.Width;
{$ENDIF}
  RestoreBuildMenuControlBitmap(0, Obj);
  DrawBuildMenuModeLabels(Obj);
  DrawSelectedBuildingDetails(Obj);
  Obj.MenuImage.Refresh;
  TBaumenue(@Obj).BringToFront;
  Obj.ActiveToolLayoutShown := 1;
{$IFDEF HD}
  TBaumenue(@Obj).Height := Obj.MenuImage.Height;
  RaiseGamePanel(TBaumenue(@Obj), TControl(MAP.MainScreenFormPtr));
{$ELSE}
  TBaumenue(@Obj).Left := GFX.MinInt32(TBaumenue(@Obj).Left, Integer(MAP.DisplayWidth) - TBaumenue(@Obj).Width - 1);
  TBaumenue(@Obj).Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: MAIN 0x00032c71 }
procedure TBaumenue.CollapseBuildMenu;
begin
  PlaySoundEffect(SoundWindowClose);
  Height := 0;
  PBuildMenuState(Self)^.ActiveToolLayoutShown := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00032d12 }
procedure TBaumenue.FormCreate(Sender: TObject);
begin
  PBuildMenuState(Self)^.MenuBitmaps.GrassBackground := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.SandBackground := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.FirstLayoutBackground := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.SecondLayoutBackground := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.PressedButton := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.RotationButton := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.PressedRotationButton := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.PressedScrollUp := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.PressedScrollDown := Graphics.TBitmap.Create;
  PBuildMenuState(Self)^.MenuBitmaps.GrassBackground.LoadFromFile(MAP.BitmapDirectory + 'backgras.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.SandBackground.LoadFromFile(MAP.BitmapDirectory + 'backsand.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.FirstLayoutBackground.LoadFromFile(MAP.BitmapDirectory + 'bauwin1.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.SecondLayoutBackground.LoadFromFile(MAP.BitmapDirectory + 'bauwin2.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.PressedButton.LoadFromFile(MAP.BitmapDirectory + 'bmbutpre.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.RotationButton.LoadFromFile(MAP.BitmapDirectory + 'bmdrehbu.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.PressedRotationButton.LoadFromFile(MAP.BitmapDirectory + 'bmdrbupr.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.PressedScrollUp.LoadFromFile(MAP.BitmapDirectory + 'bmuppres.BMP');
  PBuildMenuState(Self)^.MenuBitmaps.PressedScrollDown.LoadFromFile(MAP.BitmapDirectory + 'bmdownpr.BMP');
end;

{ ADDRESS: MAIN 0x00032fa2 }
procedure InitializeBuildMenu(var Obj: TBuildMenuState);
var
  Mode: Byte;
begin
  GetMem(Obj.ChoiceCounts, SizeOf(TBuildMenuModeBytes));
  GetMem(Obj.ChoiceVariants, SizeOf(TBuildMenuChoices));
  GetMem(Obj.ControlCaptions, SizeOf(TBuildMenuStrings));
  GetMem(Obj.ModeCaptions, SizeOf(TBuildMenuModeCaptions));
  GetMem(Obj.ControlBounds, SizeOf(TBuildMenuHitTable));
  LoadBuildMenuCaptionsAndBounds(Obj);
  GetMem(Obj.FirstVisibleChoice, SizeOf(TBuildMenuModeWords));
  for Mode := 9 to 20 do
  begin
    Obj.SelectedChoice[Mode] := 0;
    Obj.ChoiceRotation[Mode] := 0;
    Obj.SelectableCount[Mode] := Obj.ChoiceCounts^[Mode];
    Obj.FirstVisibleChoice^[Mode] := 0;
  end;
  Obj.PressedControl := 0;
  TBaumenue(@Obj).Height := 0;
  TBaumenue(@Obj).Show;
  Obj.LayoutIndex := 2;
  Obj.MenuImage.Width := Obj.ControlBounds^[Obj.LayoutIndex, 0].Right + 1;
  Obj.MenuImage.Height := Obj.ControlBounds^[Obj.LayoutIndex, 0].Bottom + 1;
  Obj.MenuImage.Left := 0;
  Obj.MenuImage.Top := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Obj.MenuImage);
  ScaleImage(Obj.MenuImage);
  TBaumenue(@Obj).Width := Obj.MenuImage.Width;
{$ENDIF}
  RestoreBuildMenuControlBitmap(0, Obj);
  Obj.ActiveToolLayoutShown := 0;
{$IFDEF HD}
  TBaumenue(@Obj).Top := TControl(MAP.MainScreenFormPtr).Top + 59 * UIScale;
{$ELSE}
  TBaumenue(@Obj).Top := (Integer(MAP.DisplayHeight) - 480) div 2 + 59;
{$ENDIF}
  TBaumenue(@Obj).Left := Integer(MAP.DisplayWidth) - TBaumenue(@Obj).Width - 1;
end;

{ ADDRESS: MAIN 0x00033175 }
procedure TBaumenue.FormDestroy(Sender: TObject);
begin
  PBuildMenuState(Self)^.MenuBitmaps.GrassBackground.Free;
  PBuildMenuState(Self)^.MenuBitmaps.SandBackground.Free;
  PBuildMenuState(Self)^.MenuBitmaps.FirstLayoutBackground.Free;
  PBuildMenuState(Self)^.MenuBitmaps.SecondLayoutBackground.Free;
  PBuildMenuState(Self)^.MenuBitmaps.PressedButton.Free;
  PBuildMenuState(Self)^.MenuBitmaps.RotationButton.Free;
  PBuildMenuState(Self)^.MenuBitmaps.PressedRotationButton.Free;
  PBuildMenuState(Self)^.MenuBitmaps.PressedScrollUp.Free;
  PBuildMenuState(Self)^.MenuBitmaps.PressedScrollDown.Free;
end;

{ ADDRESS: MAIN 0x00033203 }
procedure ReleaseBuildMenuTables(var Obj: TBuildMenuState);
begin
  FreeMem(Obj.FirstVisibleChoice, SizeOf(TBuildMenuModeWords));
  FreeMem(Obj.ChoiceCounts, SizeOf(TBuildMenuModeBytes));
  FreeMem(Obj.ChoiceVariants, SizeOf(TBuildMenuChoices));
  FreeMem(Obj.ControlCaptions, SizeOf(TBuildMenuStrings));
  FreeMem(Obj.ModeCaptions, SizeOf(TBuildMenuModeCaptions));
  FreeMem(Obj.ControlBounds, SizeOf(TBuildMenuHitTable));
  TBaumenue(@Obj).Hide;
end;

{ ADDRESS: MAIN 0x00033290 }
procedure TBaumenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  if (Key <> VK_RETURN) and SCHIRM.THauptschirm(MAP.MainScreenFormPtr).HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}{$ENDIF}
  case Key of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    VK_F1..VK_F12, Ord('1')..Ord('9'), VK_PAUSE: SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
    VK_RIGHT:
      begin
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[PBuildMenuState(Self)^.BuildMode];
{$IFDEF ENGLISH}
        if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
          MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[10];
{$ENDIF}
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton;
      end;
    VK_LEFT:
      begin
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[PBuildMenuState(Self)^.BuildMode];
{$IFDEF ENGLISH}
        if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
          MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[10];
{$ENDIF}
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton;
      end;
    VK_ESCAPE:
      begin
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeAndSelectDefault(PBuildMenuState(Self)^.MainMenuItem);
        CollapseBuildMenu;
      end;
    VK_RETURN: CollapseBuildMenu;
{$IFDEF HD}{$IFDEF HD_WIN32}
    Ord('R'): RotateSelectedBuildingChoice(PBuildMenuState(Self)^);
    VK_SPACE: CollapseBuildMenu;
{$ELSE}
    VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}{$ELSE}
    VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
  end;
end;

{ ADDRESS: MAIN 0x00033350 }
procedure WriteBuildMenuState(var StateFile: file; var Obj: TBuildMenuState);
begin
  {$I-}
  BlockWrite(StateFile, Obj.ChoiceCounts^, SizeOf(TBuildMenuModeBytes));
  BlockWrite(StateFile, Obj.ChoiceVariants^, SizeOf(TBuildMenuChoices));
  BlockWrite(StateFile, Obj.BuildMode, 1);
  BlockWrite(StateFile, Obj.MainMenuItem, 1);
  BlockWrite(StateFile, Obj.SelectedChoice, SizeOf(TBuildMenuModeWords));
  BlockWrite(StateFile, Obj.SelectableCount, SizeOf(TBuildMenuModeWords));
  BlockWrite(StateFile, Obj.ChoiceRotation, SizeOf(TBuildMenuModeBytes));
  BlockWrite(StateFile, Obj.CanRotateChoice, 1);
  BlockWrite(StateFile, Obj.PressedControl, 1);
  BlockWrite(StateFile, Obj.LayoutIndex, 1);
  BlockWrite(StateFile, Obj.FirstVisibleChoice^, SizeOf(TBuildMenuModeWords));
  BlockWrite(StateFile, Obj.TitleDoubleClick, 1);
  BlockWrite(StateFile, Obj.ActiveToolLayoutShown, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x000334a0 }
procedure ReadBuildMenuState(var StateFile: file; var Obj: TBuildMenuState);
begin
  {$I-}
  BlockRead(StateFile, Obj.ChoiceCounts^, SizeOf(TBuildMenuModeBytes));
  BlockRead(StateFile, Obj.ChoiceVariants^, SizeOf(TBuildMenuChoices));
  BlockRead(StateFile, Obj.BuildMode, 1);
  BlockRead(StateFile, Obj.MainMenuItem, 1);
  BlockRead(StateFile, Obj.SelectedChoice, SizeOf(TBuildMenuModeWords));
  BlockRead(StateFile, Obj.SelectableCount, SizeOf(TBuildMenuModeWords));
  BlockRead(StateFile, Obj.ChoiceRotation, SizeOf(TBuildMenuModeBytes));
  BlockRead(StateFile, Obj.CanRotateChoice, 1);
  BlockRead(StateFile, Obj.PressedControl, 1);
  BlockRead(StateFile, Obj.LayoutIndex, 1);
  BlockRead(StateFile, Obj.FirstVisibleChoice^, SizeOf(TBuildMenuModeWords));
  BlockRead(StateFile, Obj.TitleDoubleClick, 1);
  BlockRead(StateFile, Obj.ActiveToolLayoutShown, 1);
  {$I+}
end;

{$IFNDEF ENGLISH}
{ ADDRESS: MAIN 0x000335f0 }
procedure SetMidiOutputVolume(VolumePercent: LongInt);
const
  StereoVolumeHighWordScale = $10000;
var
  MidiResultCode: Word;
begin
  MAP.MidiVolumePercent := VolumePercent;
  MAP.ScaledMidiVolume := MAP.MidiVolumePercent * 655 + (MAP.MidiVolumePercent * 655) * StereoVolumeHighWordScale;
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID,
    MAP.ScaledMidiVolume);
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID + 1,
    MAP.ScaledMidiVolume);
end;

{ ADDRESS: MAIN 0x0003367e }
procedure UpdateMidiPlayback;
var
  PreviousTrackIndex: Integer;
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
{$IFDEF HD_WIN32}
  if not IsMidiPlayerOpen then Exit;
{$ENDIF}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position = MAP.SavedMusicPosition then
    begin
      PreviousTrackIndex := MAP.SelectedMusicTrack;
      Inc(MAP.SelectedMusicTrack);
      if MAP.SelectedMusicTrack > 6 then MAP.SelectedMusicTrack := 0;
      while (MAP.MusicTrackEnabledFlags[MAP.SelectedMusicTrack] = 0) and (PreviousTrackIndex <> MAP.SelectedMusicTrack) do
      begin
        Inc(MAP.SelectedMusicTrack);
        if MAP.SelectedMusicTrack > 6 then MAP.SelectedMusicTrack := 0;
      end;
{$IFDEF HD_WIN32}
      CloseOpenMidiPlayer;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[MAP.SelectedMusicTrack];
      if not TryOpenMidiPlayer then Exit;
      PlayOpenMidiPlayer;
      if not IsMidiPlayerOpen then Exit;
{$ELSE}
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[MAP.SelectedMusicTrack];
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
{$ENDIF}
    end;
    MAP.SavedMusicPosition := THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position;
  end;
end;

{ ADDRESS: MAIN 0x000337de }
procedure ResetMidiPlaylist;
var
  TrackIndex: Integer;
begin
  for TrackIndex := 0 to 6 do MAP.MusicTrackEnabledFlags[TrackIndex] := 1;
  MAP.SelectedMusicTrack := 0;
  MAP.SavedMusicPosition := 12345;
  { The empty test is kept: dropping it changes the generated code. }
  if DATEN.MusicOptionsView.Enabled <> 0 then;
end;

{ ADDRESS: MAIN 0x00033814 }
procedure CloseMidiPlayer;
begin
{$IFDEF HD_WIN32}
  CloseOpenMidiPlayer;
{$ELSE}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00033850 }
procedure StartMusicPlayback;
var
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
  if DATEN.MusicOptionsView.Enabled = 0 then
  begin
    MAP.SavedMusicPosition := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
      Playlist.TrackFileNames[MAP.SelectedMusicTrack];
{$IFDEF HD_WIN32}
    if not TryOpenMidiPlayer then Exit;
    PlayOpenMidiPlayer;
    DATEN.MusicOptionsView.Enabled := Ord(IsMidiPlayerOpen);
{$ELSE}
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    DATEN.MusicOptionsView.Enabled := 1;
{$ENDIF}
  end;
end;

{ ADDRESS: MAIN 0x000338c5 }
procedure StopMusicPlayback;
begin
{$IFDEF HD_WIN32}
  CloseOpenMidiPlayer;
  DATEN.MusicOptionsView.Enabled := 0;
{$ELSE}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
    DATEN.MusicOptionsView.Enabled := 0;
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000338f6 }
procedure WriteStateHook(var StateFile: file);
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{ ADDRESS: MAIN 0x000338fd }
procedure ReadStateHook(var StateFile: file);
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00033904 }
procedure UpdateHoveredMainMenuItem;
var
  ItemIndex: ShortInt; { kept in the English build too: dropping it there changes the stack frame. }
begin
{$IFDEF ENGLISH}
  MAP.MainMenuItemIndex := GetMainMenuItemUnderCursor;
{$ELSE}
  MAP.MainMenuItemIndex := NoMainMenuItem;
  for ItemIndex := 0 to 22 do
    if (DATEN.ModeBarGeometry.Bounds[ItemIndex].Left <= MAP.PointerInput.MouseX) and
      (DATEN.ModeBarGeometry.Bounds[ItemIndex].Right >= MAP.PointerInput.MouseX) then
    begin
      MAP.MainMenuItemIndex := ItemIndex;
{$IFDEF HD_WIN32}
      Break;
{$ELSE}
      ItemIndex := 22;
{$ENDIF}
    end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0003394e }
function GetMainMenuItemUnderCursor: ShortInt;
var
  ItemIndex: ShortInt;
{$IFDEF ENGLISH}
  MenuItem: ShortInt;
{$ENDIF}
begin
{$IFDEF ENGLISH}
  MenuItem := NoMainMenuItem;
{$ELSE}
  GetMainMenuItemUnderCursor := NoMainMenuItem;
{$ENDIF}
  for ItemIndex := 0 to 22 do
    if (DATEN.ModeBarGeometry.Bounds[ItemIndex].Left <= MAP.PointerInput.MouseX) and
      (DATEN.ModeBarGeometry.Bounds[ItemIndex].Right >= MAP.PointerInput.MouseX) then
    begin
{$IFDEF ENGLISH}
      MenuItem := ItemIndex;
{$ELSE}
      GetMainMenuItemUnderCursor := ItemIndex;
{$ENDIF}
{$IFDEF HD_WIN32}
      Break;
{$ELSE}
      ItemIndex := 22;
{$ENDIF}
    end;
{$IFDEF ENGLISH}
  if (DATEN.ScenarioIndex = 10) and (MenuItem = 10) then
    MenuItem := NoMainMenuItem;
  GetMainMenuItemUnderCursor := MenuItem;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0003399a }
procedure ClearMouseHistoryHold;
type
  TPointerShiftBits = set of 0..7;
begin
  MAP.HoldMouseHistory := 0;
  { The empty test is kept: dropping it changes the generated code. }
  if 3 in TPointerShiftBits(MAP.PointerInput.ShiftBits) then
    { kept: a one-label case; an if test changes the generated code. }
    case MAP.ActiveMapToolMode of
      MapToolConstructionLine: ;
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
    Prefix: array[0..{$IFDEF HD_WIN32}VclFormBytes + 7{$ELSE}387{$ENDIF}] of Byte;
    Image: TImage;
  end;
  PBuildMenuMapForm = ^TBuildMenuMapForm;
  TBuildMenuColumnOffsets = MAP.TViewportColumnOffsets;
  PBuildMenuColumnOffsets = ^TBuildMenuColumnOffsets;
  TBuildMenuRowOffsets = MAP.TViewportRowOffsets;
  PBuildMenuRowOffsets = ^TBuildMenuRowOffsets;
  TBuildMenuStepOffsets = MAP.TViewportSteps;
  PBuildMenuStepOffsets = ^TBuildMenuStepOffsets;
  TBuildMenuFrames = array[0..18] of DARSTELL.TGroundSpritePosition;
  PBuildMenuFrames = ^TBuildMenuFrames;
var
  Column, YOffset, TileTop, PixelY, PixelX, NextParity, Parity, MouseY: Integer;
  WorldX, WorldY, CornerHeight, SlopeVariant, HeightPixels: Integer;
  Found: Boolean;
  ResultPoint: GFX.TSignedMapPoint absolute OutputPoint;
begin
  X := X - TControl(MAP.MainScreenFormPtr).Left - PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Left;
  X := GFX.MaxInt32(0, X);
  X := GFX.MinInt32(PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Width{$IFDEF HD} - 1{$ENDIF}, X);
  Y := Y - TControl(MAP.MainScreenFormPtr).Top - PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Top;
  Y := GFX.MaxInt32(0, Y);
  Y := GFX.MinInt32(PBuildMenuMapForm(MAP.MainScreenFormPtr)^.Image.Height{$IFDEF HD} - 1{$ENDIF}, Y);
{$IFDEF HD}
  X := X div MapScale;
  Y := Y div MapScale;
{$ENDIF}
  Column := X div 32;
  GFX.CacheBitmapCanvasHandles;
  MouseY := Y;
  Parity := (Column mod 2 + Integer(MAP.ViewportParityBias)) mod 2;
  Found := False;
  YOffset := -16;
{$IFDEF HD}
  DARSTELL.HDColumnOrigin(Column, Parity, WorldX, WorldY);
{$ELSE}
  WorldX := PBuildMenuColumnOffsets(MAP.ColumnTileXOffsetsPtr)^[DATEN.MapFacing, Parity, Column] +
    MAP.ViewportOriginXSigned +
    PBuildMenuRowOffsets(MAP.RowTileXOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
  WorldY := PBuildMenuColumnOffsets(MAP.ColumnTileYOffsetsPtr)^[DATEN.MapFacing, Parity, Column] +
    MAP.ViewportOriginYSigned +
    PBuildMenuRowOffsets(MAP.RowTileYOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
{$ENDIF}
  NextParity := 1 - Parity;
  repeat
    if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= MAP.LastMapTileIndex) and (WorldY <= MAP.LastMapTileIndex) then
    begin
      CornerHeight := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
      SlopeVariant := DARSTELL.PSlopeRotationRows(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing,
        MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
    end
    else
    begin
      CornerHeight := 0;
      SlopeVariant := 16;
    end;
    HeightPixels := 9 * CornerHeight + DATEN.TerrainSlopeHeights.Values[SlopeVariant];
    TileTop := YOffset - HeightPixels;
    if TileTop > MouseY then
    begin
      Found := True;
      YOffset := YOffset - 16;
      NextParity := 1 - NextParity;
      WorldX := WorldX - PBuildMenuStepOffsets(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
      WorldY := WorldY - PBuildMenuStepOffsets(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
      if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= MAP.LastMapTileIndex) and (WorldY <= MAP.LastMapTileIndex) then
      begin
        CornerHeight := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
        SlopeVariant := DARSTELL.PSlopeRotationRows(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing,
          MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
      end
      else
      begin
        CornerHeight := 0;
        SlopeVariant := 16;
      end;
      HeightPixels := 9 * CornerHeight + DATEN.TerrainSlopeHeights.Values[SlopeVariant];
      TileTop := YOffset - HeightPixels;
      PixelY := MouseY - TileTop;
      PixelX := X mod 32 + NextParity * 32;
      if WinProcs.GetPixel(MAP.GroundAtlasDC,
        PBuildMenuFrames(MAP.GraphicResources.GraphicPositionsPtr)^[SlopeVariant].ImageX + PixelX,
        PBuildMenuFrames(MAP.GraphicResources.GraphicPositionsPtr)^[SlopeVariant].ImageY + PixelY) = 0 then
      begin
        ResultPoint.X := WorldX - PBuildMenuStepOffsets(MAP.RowStepXTablePtr)^[DATEN.MapFacing, 1 - NextParity];
        ResultPoint.Y := WorldY - PBuildMenuStepOffsets(MAP.RowStepYTablePtr)^[DATEN.MapFacing, 1 - NextParity];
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
var
  CursorPos: TPoint;
begin
  WinProcs.GetCursorPos(CursorPos);
  ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
end;

{ ADDRESS: MAIN 0x00033dad }
procedure ReadCursorMapCellAbovePointer(var OutputPoint);
var
  CursorPos: TPoint;
begin
  WinProcs.GetCursorPos(CursorPos);
  CursorPos.Y := CursorPos.Y - 16{$IFDEF HD} * MapScale{$ENDIF};
  ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
end;

{ ADDRESS: MAIN 0x00033dd6 }
procedure WriteCursorState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.PointerInput.MouseX, 2);
  BlockWrite(StateFile, MAP.PointerInput.MouseY, 2);
  BlockWrite(StateFile, MAP.PointerInput.PreviousMouseX, 2);
  BlockWrite(StateFile, MAP.PointerInput.PreviousMouseY, 2);
  BlockWrite(StateFile, MAP.PointerInput.ShiftBits, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00033e46 }
procedure ReadCursorState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.PointerInput.MouseX, 2);
  BlockRead(StateFile, MAP.PointerInput.MouseY, 2);
  BlockRead(StateFile, MAP.PointerInput.PreviousMouseX, 2);
  BlockRead(StateFile, MAP.PointerInput.PreviousMouseY, 2);
  BlockRead(StateFile, MAP.PointerInput.ShiftBits, 1);
  {$I+}
end;
end.
