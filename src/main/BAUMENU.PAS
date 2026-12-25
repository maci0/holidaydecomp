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
  TBaumenue = class(TForm)
    Baumenuebild: TImage;
  public
    ChoiceCounts: PBuildMenuModeBytes;
    ChoiceVariants: PBuildMenuChoices;
  private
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
  public
    ActiveToolLayoutShown: Byte;
    function HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt): Boolean;
{$IFDEF ENGLISH}
    procedure ResetBuildMode14Scroll;
{$ENDIF}
    procedure LoadBuildMenuCaptionsAndBounds;
    procedure DrawBuildingPreview;
    procedure DrawBuildingPreviewBackground;
    procedure RestoreBuildMenuControlBitmap(ControlIndex: ShortInt);
    procedure RestoreBuildRotationButton;
    procedure RestoreBuildMenuRect(X0, Y0, X1, Y1: Integer);
    procedure DrawBuildMenuControlText(ControlIndex: ShortInt; Alignment, FontIndex: Word; Text: string);
    procedure DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string);
    procedure DrawSelectedBuildingDetails;
    procedure DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string);
    procedure DrawBuildMenuChoiceList;
    procedure DrawBuildMenuModeLabels;
    procedure RestoreBuildMenuCloseButton;
    procedure ReleaseBuildRotationButton;
    procedure RestoreBuildMenuKeepToolButton;
    procedure RestoreBuildMenuCancelButton;
    procedure DrawPressedBuildMenuCloseButton;
    procedure DrawPressedBuildRotationButton;
    procedure DrawPressedBuildMenuKeepToolButton;
    procedure DrawPressedBuildMenuCancelButton;
    procedure DrawPressedBuildScrollUpButton;
    procedure RestoreBuildScrollUpButton;
    procedure DrawPressedBuildScrollDownButton;
    procedure RestoreBuildScrollDownButton;
    procedure SelectBuildChoiceAtListY(ListY: Integer);
    procedure AddBuildMenuChoice(BuildingKind: Byte);
    procedure RemoveBuildMenuChoice(BuildingKind: Byte);
    procedure RefreshSelectedBuildingPreview;
{$IFDEF HD}{$IFDEF HD_WIN32}
    procedure RotateSelectedBuildingChoice;
{$ENDIF}{$ENDIF}
    procedure RefreshBuildMenuForActiveTool;
    procedure ShowBuildMenuForActiveTool;
    { Called by menu handlers and other units when the build menu must collapse. }
    procedure CollapseBuildMenu;
    procedure InitializeBuildMenu;
    procedure ReleaseBuildMenuTables;
    procedure WriteBuildMenuState(var StateFile: file);
    procedure ReadBuildMenuState(var StateFile: file);
  published
    procedure BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure BaumenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  end;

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
procedure TBaumenue.ResetBuildMode14Scroll;
begin
  FirstVisibleChoice^[14] := 0;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x0003015f }
function TBaumenue.HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt): Boolean;
begin
  HitTestBuildMenuControl := GFX.PointWithinBounds(X, Y,
    ControlBounds^[LayoutIndex, ControlIndex].Left, ControlBounds^[LayoutIndex, ControlIndex].Top,
    ControlBounds^[LayoutIndex, ControlIndex].Right, ControlBounds^[LayoutIndex, ControlIndex].Bottom);
end;

{ ADDRESS: MAIN 0x00030208 }
procedure TBaumenue.BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if Button = mbLeft then
  begin
    if HitTestBuildMenuControl(X, Y, 1) then
    begin
      PressedControl := 1;
      DrawPressedBuildMenuCloseButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if (CanRotateChoice <> 0) and HitTestBuildMenuControl(X, Y, 10) then
    begin
      PressedControl := 10;
      DrawPressedBuildRotationButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 5) then
    begin
      PressedControl := 5;
      DrawPressedBuildScrollUpButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 7) then
    begin
      PressedControl := 7;
      DrawPressedBuildScrollDownButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 8) then
    begin
      SelectBuildChoiceAtListY(Y - ControlBounds^[LayoutIndex, 8].Top);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
      if ssDouble in Shift then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if HitTestBuildMenuControl(X, Y, 31) then
    begin
      PressedControl := 31;
      DrawPressedBuildMenuKeepToolButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, 29) then
    begin
      PressedControl := 29;
      DrawPressedBuildMenuCancelButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end;
  if HitTestBuildMenuControl(X, Y, 2) then
  begin
    PressedControl := 2;
    WinProcs.GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - TBaumenue(MAP.BuildMenuFormPtr).Left;
    DragOffset.Y := DragOffset.Y - TBaumenue(MAP.BuildMenuFormPtr).Top;
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
    TitleDoubleClick := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00030461 }
procedure TBaumenue.BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if PressedControl = 2 then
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
    if PressedControl = 1 then
    begin
      RestoreBuildMenuCloseButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 1) then
      begin
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeAndSelectDefault(MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PressedControl = 29 then
    begin
      RestoreBuildMenuCancelButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 29) then
      begin
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeAndSelectDefault(MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PressedControl = 31 then
    begin
      RestoreBuildMenuKeepToolButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 31) then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if PressedControl = 10 then
    begin
      ReleaseBuildRotationButton;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 10) then
      begin
        ChoiceRotation[BuildMode] := (ChoiceRotation[BuildMode] + 1) mod 4;
        DrawSelectedBuildingDetails;
      end;
      Baumenuebild.Refresh;
    end
    else if PressedControl = 5 then
    begin
      RestoreBuildScrollUpButton;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 5) then
      begin
        FirstVisibleChoice^[BuildMode] := GFX.MaxInt32(0, FirstVisibleChoice^[BuildMode] - 1);
        DrawBuildMenuChoiceList;
      end;
      Baumenuebild.Refresh;
    end
    else if PressedControl = 7 then
    begin
      RestoreBuildScrollDownButton;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, 7) then
      begin
        FirstVisibleChoice^[BuildMode] :=
          GFX.MinInt32(GFX.MaxInt32(0,
              Integer(ChoiceCounts^[BuildMode]) - DATEN.BuildMenuCycleKeys.VisibleRows[LayoutIndex]),
            FirstVisibleChoice^[BuildMode] + 1);
        DrawBuildMenuChoiceList;
      end;
      Baumenuebild.Refresh;
    end;
  end;
  if (PressedControl = 2) and (TitleDoubleClick = 0) then
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight :=
{$IFDEF HD}
      Baumenuebild.Height;
{$ELSE}
      ControlBounds^[LayoutIndex, 0].Bottom + 1;
{$ENDIF}
  PressedControl := 0;
end;

{ ADDRESS: MAIN 0x0003080f }
procedure TBaumenue.LoadBuildMenuCaptionsAndBounds;
type
  TBuildMenuGameDirectoryPath = string[144];
var
  Mode: Byte;
  EntryIndex, VariantIndex: Integer;
  CaptionIndex, ControlIndex, FieldIndex: ShortInt;
  DataFile: System.Text;
  Line: string;
  TextPath: TBuildMenuGameDirectoryPath absolute MAP.TextFilesDirectory;
begin
  {$I-}
  System.Assign(DataFile, TextPath + 'Baumenu.txt');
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
    ModeCaptions^[EntryIndex] := Line;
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
    ControlCaptions^[CaptionIndex] := Line;
  end;
  System.Close(DataFile);
  System.Assign(DataFile, MAP.GameDataDirectory + 'Baumenu.dat');
  Reset(DataFile);
  for Mode := 9 to 20 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, Line)
    else
      Halt(0);
    ChoiceCounts^[Mode] := 0;
    for EntryIndex := 0 to 19 do
    begin
      for VariantIndex := 0 to 3 do
        Read(DataFile, ChoiceVariants^[Mode, EntryIndex, VariantIndex]);
      if ChoiceVariants^[Mode, EntryIndex, 0] <> -1 then
        Inc(ChoiceCounts^[Mode]);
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
        ControlBounds^[EntryIndex, ControlIndex].Coordinates[FieldIndex] := StrToInt(Copy(Line, 1, 5));
        Delete(Line, 1, 5);
      end;
    end;
  System.Close(DataFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x00030e4d }
procedure TBaumenue.DrawBuildingPreview;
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
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], Frames^[Tile].AndX, Frames^[Tile].AndY,
        Frames^[Tile].Width, Frames^[Tile].Height, SRCAND);
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight,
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
    X := ControlBounds^[LayoutIndex, 9].Left + X + LeftClip;
    Y := ControlBounds^[LayoutIndex, 9].Top + Y + TopClip;
    BlitWidth := BlitWidth - LeftClip - RightClip;
    BlitHeight := BlitHeight - TopClip - BottomClip;
{$IFDEF HD}{$IFDEF HD_WIN32}
    if (BlitWidth > 0) and (BlitHeight > 0) then
    begin
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        Frames^[Tile].AndX + LeftClip, Frames^[Tile].AndY + TopClip, BlitWidth, BlitHeight, SRCAND);
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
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
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  Kind := MAP.SelectedConstructionKindByte;
  DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Kind)^, 0);
  FirstTile := Word(Defs^[Kind].FirstObjectIndex);
  { kept: VariantSpan is not read; dropping the store changes the generated code. }
  VariantSpan := Word(Defs^[Kind].VariantSpan);
  ClipWidth := ControlBounds^[LayoutIndex, 9].Right - ControlBounds^[LayoutIndex, 9].Left + 1;
  ClipHeight := ControlBounds^[LayoutIndex, 9].Bottom - ControlBounds^[LayoutIndex, 9].Top + 1;
  { kept: the original never reads CenterX/CenterY; dropping the stores changes the generated code. }
  CenterX := ControlBounds^[LayoutIndex, 9].Left + ClipWidth div 2;
  CenterY := ControlBounds^[LayoutIndex, 9].Top + ClipHeight div 2;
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
procedure TBaumenue.DrawBuildingPreviewBackground;
var
  SourceDC, DestinationDC: HDC;
  SelectedKind: SmallInt absolute MAP.SelectedConstructionKindStorage;
  PlacementRules: GFX.PPlacementTileRuleTable absolute MAP.BuildingAttributesPtr;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  if PlacementRules^[SelectedKind].TerrainPlacementRule = 0 then
    BlitScaledUI(Baumenuebild,
      ControlBounds^[LayoutIndex, 9].Left, ControlBounds^[LayoutIndex, 9].Top,
      ControlBounds^[LayoutIndex, 9].Right - ControlBounds^[LayoutIndex, 9].Left + 1,
      ControlBounds^[LayoutIndex, 9].Bottom - ControlBounds^[LayoutIndex, 9].Top + 1,
      MenuBitmaps.SandBackground, 0, 0)
  else
    BlitScaledUI(Baumenuebild,
      ControlBounds^[LayoutIndex, 9].Left, ControlBounds^[LayoutIndex, 9].Top,
      ControlBounds^[LayoutIndex, 9].Right - ControlBounds^[LayoutIndex, 9].Left + 1,
      ControlBounds^[LayoutIndex, 9].Bottom - ControlBounds^[LayoutIndex, 9].Top + 1,
      MenuBitmaps.GrassBackground, 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  { The terrain placement rule also selects the preview background. }
  if PlacementRules^[SelectedKind].TerrainPlacementRule = 0 then
    SourceDC := MenuBitmaps.SandBackground.Canvas.Handle
  else
    SourceDC := MenuBitmaps.GrassBackground.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 9].Left,
    ControlBounds^[LayoutIndex, 9].Top,
    ControlBounds^[LayoutIndex, 9].Right - ControlBounds^[LayoutIndex, 9].Left + 1,
    ControlBounds^[LayoutIndex, 9].Bottom - ControlBounds^[LayoutIndex, 9].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000311ce }
procedure TBaumenue.RestoreBuildMenuControlBitmap(ControlIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  case LayoutIndex of
    1: BlitScaledUI(Baumenuebild,
         ControlBounds^[LayoutIndex, ControlIndex].Left,
         ControlBounds^[LayoutIndex, ControlIndex].Top,
         ControlBounds^[LayoutIndex, ControlIndex].Right - ControlBounds^[LayoutIndex, ControlIndex].Left + 1,
         ControlBounds^[LayoutIndex, ControlIndex].Bottom - ControlBounds^[LayoutIndex, ControlIndex].Top + 1,
         MenuBitmaps.FirstLayoutBackground,
         ControlBounds^[LayoutIndex, ControlIndex].Left,
         ControlBounds^[LayoutIndex, ControlIndex].Top);
    2: BlitScaledUI(Baumenuebild,
         ControlBounds^[LayoutIndex, ControlIndex].Left,
         ControlBounds^[LayoutIndex, ControlIndex].Top,
         ControlBounds^[LayoutIndex, ControlIndex].Right - ControlBounds^[LayoutIndex, ControlIndex].Left + 1,
         ControlBounds^[LayoutIndex, ControlIndex].Bottom - ControlBounds^[LayoutIndex, ControlIndex].Top + 1,
         MenuBitmaps.SecondLayoutBackground,
         ControlBounds^[LayoutIndex, ControlIndex].Left,
         ControlBounds^[LayoutIndex, ControlIndex].Top);
  end;
  Exit;
{$ENDIF}{$ENDIF}
  case LayoutIndex of
    1: SourceDC := MenuBitmaps.FirstLayoutBackground.Canvas.Handle;
    2: SourceDC := MenuBitmaps.SecondLayoutBackground.Canvas.Handle;
  end;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top,
    ControlBounds^[LayoutIndex, ControlIndex].Right - ControlBounds^[LayoutIndex, ControlIndex].Left + 1,
    ControlBounds^[LayoutIndex, ControlIndex].Bottom - ControlBounds^[LayoutIndex, ControlIndex].Top + 1,
    SourceDC, ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031374 }
procedure TBaumenue.RestoreBuildRotationButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  DrawBuildRotateGlyph(Baumenuebild,
    ControlBounds^[LayoutIndex, 10].Left,
    ControlBounds^[LayoutIndex, 10].Top,
    ControlBounds^[LayoutIndex, 10].Right - ControlBounds^[LayoutIndex, 10].Left + 1,
    ControlBounds^[LayoutIndex, 10].Bottom - ControlBounds^[LayoutIndex, 10].Top + 1,
    MenuBitmaps.RotationButton, False);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := MenuBitmaps.RotationButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 10].Left,
    ControlBounds^[LayoutIndex, 10].Top,
    ControlBounds^[LayoutIndex, 10].Right - ControlBounds^[LayoutIndex, 10].Left + 1,
    ControlBounds^[LayoutIndex, 10].Bottom - ControlBounds^[LayoutIndex, 10].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031468 }
procedure TBaumenue.RestoreBuildMenuRect(X0, Y0, X1, Y1: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  case LayoutIndex of
    1: BlitScaledUI(Baumenuebild, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, MenuBitmaps.FirstLayoutBackground, X0, Y0);
    2: BlitScaledUI(Baumenuebild, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, MenuBitmaps.SecondLayoutBackground, X0, Y0);
  end;
  Exit;
{$ENDIF}{$ENDIF}
  case LayoutIndex of
    1: SourceDC := MenuBitmaps.FirstLayoutBackground.Canvas.Handle;
    2: SourceDC := MenuBitmaps.SecondLayoutBackground.Canvas.Handle;
  end;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, SourceDC, X0, Y0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031502 }
procedure TBaumenue.DrawBuildMenuControlText(ControlIndex: ShortInt; Alignment, FontIndex: Word; Text: string);
begin
  RestoreBuildMenuControlBitmap(ControlIndex);
  GFX.DrawBitmapText(Baumenuebild, FontIndex,
    ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top - 1,
    ControlBounds^[LayoutIndex, ControlIndex].Right - ControlBounds^[LayoutIndex, ControlIndex].Left,
    0, Alignment, Text);
end;

{ ADDRESS: MAIN 0x000315e1 }
procedure TBaumenue.DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string);
begin
  GFX.DrawBitmapText(Baumenuebild, 9,
    ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top + 1,
    ControlBounds^[LayoutIndex, ControlIndex].Right -
      ControlBounds^[LayoutIndex, ControlIndex].Left, 0, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x000316c8 }
procedure TBaumenue.DrawSelectedBuildingDetails;
begin
  CanRotateChoice := 0;
  case BuildMode of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        if ChoiceVariants^[BuildMode, SelectedChoice[BuildMode], 1] <> -1 then
          CanRotateChoice := 1;
        if CanRotateChoice <> 0 then
          MAP.SelectedConstructionKindWord := ChoiceVariants^[BuildMode, SelectedChoice[BuildMode],
            ChoiceRotation[BuildMode]]
        else
          MAP.SelectedConstructionKindWord := ChoiceVariants^[BuildMode, SelectedChoice[BuildMode], 0];
      end;
  end;
  DrawBuildMenuControlText(11, 1, 10, MAP.BuildingLongNamesPtr^[MAP.SelectedConstructionKindWord]);
  DrawBuildMenuControlText(14, 2, 9,
    GFX.FormatScaledInteger(GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].BasePrice));
  DrawBuildMenuControlText(17, 2, 9,
    IntToStr(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].BuildTime));
  DrawBuildMenuControlText(18, 0, 9,
    MAP.BuildingCategoryNamesPtr^[
      GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].Category]);
  DrawBuildMenuControlText(20, 2, 9, GFX.FormatScaledInteger(
    GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].MaintenanceCost));
  DrawBuildMenuControlText(26, 2, 9, GFX.FormatScaledInteger(
    GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].RevenueRate));
  DrawBuildMenuControlText(23, 2, 9,
    IntToStr(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].Capacity));
  DrawBuildingPreviewBackground;
  DrawBuildingPreview;
  if CanRotateChoice <> 0 then RestoreBuildRotationButton;
end;

const
  ChoiceRowHeight = 15;

{ ADDRESS: MAIN 0x00031917 }
procedure TBaumenue.DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string);
var
  RowTop: Integer;
begin
  RowTop := ControlBounds^[LayoutIndex, 8].Top + 2 + Row * ChoiceRowHeight;
  RestoreBuildMenuRect(ControlBounds^[LayoutIndex, 8].Left, RowTop + 1,
    ControlBounds^[LayoutIndex, 8].Right, RowTop + ChoiceRowHeight);
  if Selected <> 0 then
    GFX.DrawBitmapText(Baumenuebild, 10, ControlBounds^[LayoutIndex, 8].Left + 2, RowTop, 200, 0, TextAlignLeft, Text)
  else
    GFX.DrawBitmapText(Baumenuebild, 9, ControlBounds^[LayoutIndex, 8].Left + 2, RowTop, 200, 0, TextAlignLeft, Text);
end;

{ ADDRESS: MAIN 0x00031a43 }
procedure TBaumenue.DrawBuildMenuChoiceList;
var
  ChoiceIndex, Row: Integer;
begin
  case BuildMode of
    9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20:
      begin
        Row := 0;
        ChoiceIndex := FirstVisibleChoice^[BuildMode];
        while (DATEN.BuildMenuCycleKeys.VisibleRows[LayoutIndex] > Row) and
          (Integer(ChoiceCounts^[BuildMode]) > ChoiceIndex) do
        begin
          if SelectedChoice[BuildMode] = ChoiceIndex then
            DrawBuildChoiceRow(Row, 1, MAP.BuildingShortNamesPtr^[ChoiceVariants^[BuildMode, ChoiceIndex, 0]])
          else
            DrawBuildChoiceRow(Row, 0, MAP.BuildingShortNamesPtr^[ChoiceVariants^[BuildMode, ChoiceIndex, 0]]);
          Inc(Row);
          Inc(ChoiceIndex);
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00031b5e }
procedure TBaumenue.DrawBuildMenuModeLabels;
begin
  DrawBuildMenuControlText(3, 1, 1, ModeCaptions^[BuildMode]);
  DrawBuildMenuControlText(13, 0, 9, ControlCaptions^[0]);
  DrawBuildMenuControlText(15, 0, 9, PString(MAP.SharedTextPointers.CurrencyTextPtr)^);
  DrawBuildMenuControlText(16, 0, 9, ControlCaptions^[1]);
  DrawBuildMenuControlText(19, 0, 9, ControlCaptions^[2]);
  DrawBuildMenuControlText(21, 0, 9, ControlCaptions^[3]);
  DrawBuildMenuControlText(22, 0, 9, ControlCaptions^[4]);
  DrawBuildMenuControlText(24, 0, 9, ControlCaptions^[5]);
  case BuildMode of
    9, 10: DrawBuildMenuControlText(25, 0, 9, ControlCaptions^[6]);
  else
    DrawBuildMenuControlText(25, 0, 9, ControlCaptions^[7]);
  end;
  DrawBuildMenuControlText(27, 0, 9, ControlCaptions^[3]);
  DrawBuildMenuButtonLabel(30, ControlCaptions^[9]);
  DrawBuildMenuButtonLabel(28, ControlCaptions^[8]);
  DrawBuildMenuChoiceList;
end;

{ ADDRESS: MAIN 0x00031cff }
procedure TBaumenue.RestoreBuildMenuCloseButton;
begin
  RestoreBuildMenuControlBitmap(1);
end;

{ ADDRESS: MAIN 0x00031d12 }
procedure TBaumenue.ReleaseBuildRotationButton;
begin
  RestoreBuildRotationButton;
end;

{ ADDRESS: MAIN 0x00031d23 }
procedure TBaumenue.RestoreBuildMenuKeepToolButton;
begin
  RestoreBuildMenuControlBitmap(30);
  DrawBuildMenuButtonLabel(30, ControlCaptions^[9]);
end;

{ ADDRESS: MAIN 0x00031d50 }
procedure TBaumenue.RestoreBuildMenuCancelButton;
begin
  RestoreBuildMenuControlBitmap(28);
  DrawBuildMenuButtonLabel(28, ControlCaptions^[8]);
end;

{ ADDRESS: MAIN 0x00031d7d }
procedure TBaumenue.DrawPressedBuildMenuCloseButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, 1].Left,
    ControlBounds^[LayoutIndex, 1].Top,
    ControlBounds^[LayoutIndex, 1].Right - ControlBounds^[LayoutIndex, 1].Left + 1,
    ControlBounds^[LayoutIndex, 1].Bottom - ControlBounds^[LayoutIndex, 1].Top + 1,
    Graphics.TBitmap(MAP.SharedButtonBitmaps[1]), 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 1].Left,
    ControlBounds^[LayoutIndex, 1].Top,
    ControlBounds^[LayoutIndex, 1].Right - ControlBounds^[LayoutIndex, 1].Left + 1,
    ControlBounds^[LayoutIndex, 1].Bottom - ControlBounds^[LayoutIndex, 1].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031e6d }
procedure TBaumenue.DrawPressedBuildRotationButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  DrawBuildRotateGlyph(Baumenuebild,
    ControlBounds^[LayoutIndex, 10].Left,
    ControlBounds^[LayoutIndex, 10].Top,
    ControlBounds^[LayoutIndex, 10].Right - ControlBounds^[LayoutIndex, 10].Left + 1,
    ControlBounds^[LayoutIndex, 10].Bottom - ControlBounds^[LayoutIndex, 10].Top + 1,
    MenuBitmaps.PressedRotationButton, True);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := MenuBitmaps.PressedRotationButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 10].Left,
    ControlBounds^[LayoutIndex, 10].Top,
    ControlBounds^[LayoutIndex, 10].Right - ControlBounds^[LayoutIndex, 10].Left + 1,
    ControlBounds^[LayoutIndex, 10].Bottom - ControlBounds^[LayoutIndex, 10].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00031f61 }
procedure TBaumenue.DrawPressedBuildMenuKeepToolButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, 30].Left,
    ControlBounds^[LayoutIndex, 30].Top,
    ControlBounds^[LayoutIndex, 30].Right - ControlBounds^[LayoutIndex, 30].Left + 1,
    ControlBounds^[LayoutIndex, 30].Bottom - ControlBounds^[LayoutIndex, 30].Top + 1,
    MenuBitmaps.PressedButton, 0, 0);
  DrawBuildMenuButtonLabel(31, ControlCaptions^[9]);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := MenuBitmaps.PressedButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 30].Left,
    ControlBounds^[LayoutIndex, 30].Top,
    ControlBounds^[LayoutIndex, 30].Right - ControlBounds^[LayoutIndex, 30].Left + 1,
    ControlBounds^[LayoutIndex, 30].Bottom - ControlBounds^[LayoutIndex, 30].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
  DrawBuildMenuButtonLabel(31, ControlCaptions^[9]);
end;

{ ADDRESS: MAIN 0x00032069 }
procedure TBaumenue.DrawPressedBuildMenuCancelButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, 28].Left,
    ControlBounds^[LayoutIndex, 28].Top,
    ControlBounds^[LayoutIndex, 28].Right - ControlBounds^[LayoutIndex, 28].Left + 1,
    ControlBounds^[LayoutIndex, 28].Bottom - ControlBounds^[LayoutIndex, 28].Top + 1,
    MenuBitmaps.PressedButton, 0, 0);
  DrawBuildMenuButtonLabel(29, ControlCaptions^[8]);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := MenuBitmaps.PressedButton.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 28].Left,
    ControlBounds^[LayoutIndex, 28].Top,
    ControlBounds^[LayoutIndex, 28].Right - ControlBounds^[LayoutIndex, 28].Left + 1,
    ControlBounds^[LayoutIndex, 28].Bottom - ControlBounds^[LayoutIndex, 28].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
  DrawBuildMenuButtonLabel(29, ControlCaptions^[8]);
end;

{ ADDRESS: MAIN 0x00032171 }
procedure TBaumenue.DrawPressedBuildScrollUpButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, 4].Left,
    ControlBounds^[LayoutIndex, 4].Top,
    ControlBounds^[LayoutIndex, 4].Right - ControlBounds^[LayoutIndex, 4].Left + 1,
    ControlBounds^[LayoutIndex, 4].Bottom - ControlBounds^[LayoutIndex, 4].Top + 1,
    MenuBitmaps.PressedScrollUp, 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := MenuBitmaps.PressedScrollUp.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 4].Left,
    ControlBounds^[LayoutIndex, 4].Top,
    ControlBounds^[LayoutIndex, 4].Right - ControlBounds^[LayoutIndex, 4].Left + 1,
    ControlBounds^[LayoutIndex, 4].Bottom - ControlBounds^[LayoutIndex, 4].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00032265 }
procedure TBaumenue.RestoreBuildScrollUpButton;
begin
  RestoreBuildMenuControlBitmap(4);
end;

{ ADDRESS: MAIN 0x00032278 }
procedure TBaumenue.DrawPressedBuildScrollDownButton;
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, 6].Left,
    ControlBounds^[LayoutIndex, 6].Top,
    ControlBounds^[LayoutIndex, 6].Right - ControlBounds^[LayoutIndex, 6].Left + 1,
    ControlBounds^[LayoutIndex, 6].Bottom - ControlBounds^[LayoutIndex, 6].Top + 1,
    MenuBitmaps.PressedScrollDown, 0, 0);
  Exit;
{$ENDIF}{$ENDIF}
  SourceDC := MenuBitmaps.PressedScrollDown.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, 6].Left,
    ControlBounds^[LayoutIndex, 6].Top,
    ControlBounds^[LayoutIndex, 6].Right - ControlBounds^[LayoutIndex, 6].Left + 1,
    ControlBounds^[LayoutIndex, 6].Bottom - ControlBounds^[LayoutIndex, 6].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x0003236c }
procedure TBaumenue.RestoreBuildScrollDownButton;
begin
  RestoreBuildMenuControlBitmap(6);
end;

{ ADDRESS: MAIN 0x0003237f }
procedure TBaumenue.SelectBuildChoiceAtListY(ListY: Integer);
begin
  ListY := ListY div ChoiceRowHeight;
  ListY := FirstVisibleChoice^[BuildMode] + ListY;
  if (ListY >= 0) and (SelectableCount[BuildMode] - 1 >= ListY) then
  begin
    SelectedChoice[BuildMode] := ListY;
    DrawBuildMenuChoiceList;
    DrawSelectedBuildingDetails;
  end;
end;

var
  ModeMap: TBuildMenuModeMap absolute DATEN.RenderOptionStorage;

{ ADDRESS: MAIN 0x000323f8 }
procedure TBaumenue.AddBuildMenuChoice(BuildingKind: Byte);
var
  Mode: Integer;
begin
  Mode := ModeMap.Modes[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].ClassID];
  if ChoiceCounts^[Mode] < 20 then
  begin
    ChoiceVariants^[Mode, ChoiceCounts^[Mode], 0] := BuildingKind;
    case BuildingKind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      113, 117, 88, 92, 96, 100, 104:
        begin
          ChoiceVariants^[Mode, ChoiceCounts^[Mode], 1] := BuildingKind + 1;
          ChoiceVariants^[Mode, ChoiceCounts^[Mode], 2] := BuildingKind + 2;
          ChoiceVariants^[Mode, ChoiceCounts^[Mode], 3] := BuildingKind + 3;
        end;
    else
      if GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].QuarterTurnKind <> BuildingKind then
      begin
        ChoiceVariants^[Mode, ChoiceCounts^[Mode], 1] :=
          GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].QuarterTurnKind;
        ChoiceVariants^[Mode, ChoiceCounts^[Mode], 2] := BuildingKind;
        ChoiceVariants^[Mode, ChoiceCounts^[Mode], 3] :=
          GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[BuildingKind].QuarterTurnKind;
      end
      else
      begin
        ChoiceVariants^[Mode, ChoiceCounts^[Mode], 1] := -1;
        ChoiceVariants^[Mode, ChoiceCounts^[Mode], 2] := -1;
        ChoiceVariants^[Mode, ChoiceCounts^[Mode], 3] := -1;
      end;
    end;
    Inc(ChoiceCounts^[Mode]);
    Inc(SelectableCount[Mode]);
  end;
end;

{ ADDRESS: MAIN 0x000326b9 }
procedure TBaumenue.RemoveBuildMenuChoice(BuildingKind: Byte);
var
  Mode, FoundIndex, ChoiceIndex: Integer;
begin
  FoundIndex := 255;
  Mode := ModeMap.Modes[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].ClassID];
  for ChoiceIndex := 0 to Integer(ChoiceCounts^[Mode]) - 1 do
    if (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 0]) or
      (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 1]) or
      (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 2]) or
      (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 3]) then
    begin
      FoundIndex := ChoiceIndex;
{$IFDEF HD_WIN32}
      Break;
{$ELSE}
      ChoiceIndex := Integer(ChoiceCounts^[Mode]) - 1;
{$ENDIF}
    end;
  if FoundIndex <> 255 then
  begin
    for ChoiceIndex := FoundIndex to Integer(ChoiceCounts^[Mode]) - 2 do
    begin
      ChoiceVariants^[Mode, ChoiceIndex, 0] := ChoiceVariants^[Mode, ChoiceIndex + 1, 0];
      ChoiceVariants^[Mode, ChoiceIndex, 1] := ChoiceVariants^[Mode, ChoiceIndex + 1, 1];
      ChoiceVariants^[Mode, ChoiceIndex, 2] := ChoiceVariants^[Mode, ChoiceIndex + 1, 2];
      ChoiceVariants^[Mode, ChoiceIndex, 3] := ChoiceVariants^[Mode, ChoiceIndex + 1, 3];
    end;
    ChoiceVariants^[Mode, Integer(ChoiceCounts^[Mode]) - 1, 0] := -1;
    ChoiceVariants^[Mode, Integer(ChoiceCounts^[Mode]) - 1, 1] := -1;
    ChoiceVariants^[Mode, Integer(ChoiceCounts^[Mode]) - 1, 2] := -1;
    ChoiceVariants^[Mode, Integer(ChoiceCounts^[Mode]) - 1, 3] := -1;
    Dec(ChoiceCounts^[Mode]);
    Dec(SelectableCount[Mode]);
    SelectedChoice[Mode] := 0;
  end;
end;

{ ADDRESS: MAIN 0x000329f7 }
procedure TBaumenue.RefreshSelectedBuildingPreview;
begin
  DrawSelectedBuildingDetails;
  Baumenuebild.Refresh;
end;

{$IFDEF HD}{$IFDEF HD_WIN32}
procedure TBaumenue.RotateSelectedBuildingChoice;
begin
  if CanRotateChoice <> 0 then
  begin
    ChoiceRotation[BuildMode] := (ChoiceRotation[BuildMode] + 1) mod 4;
    DrawSelectedBuildingDetails;
    Baumenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
  end;
end;
{$ENDIF}{$ENDIF}

{ ADDRESS: MAIN 0x00032a17 }
procedure TBaumenue.RefreshBuildMenuForActiveTool;
begin
  BuildMode := Byte(MAP.ActiveMapToolMode);
  MainMenuItem := MAP.MainMenuItemIndex;
  case BuildMode of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    10, 18, 14: LayoutIndex := 2;
  else
    LayoutIndex := 1;
  end;
  PressedControl := 0;
  Baumenuebild.Width := ControlBounds^[LayoutIndex, 0].Right + 1;
  Baumenuebild.Height := ControlBounds^[LayoutIndex, 0].Bottom + 1;
  Baumenuebild.Left := 0;
  Baumenuebild.Top := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Baumenuebild);
  ScaleImage(Baumenuebild);
  Width := Baumenuebild.Width;
  if ActiveToolLayoutShown <> 0 then
  begin
    Height := Baumenuebild.Height;
    RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
  end;
{$ENDIF}
  RestoreBuildMenuControlBitmap(0);
  DrawBuildMenuModeLabels;
  DrawSelectedBuildingDetails;
  Baumenuebild.Refresh;
end;

{ ADDRESS: MAIN 0x00032b01 }
procedure TBaumenue.ShowBuildMenuForActiveTool;
begin
  BuildMode := Byte(MAP.ActiveMapToolMode);
  MainMenuItem := MAP.MainMenuItemIndex;
  case BuildMode of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    10, 18, 14: LayoutIndex := 2;
  else
    LayoutIndex := 1;
  end;
  PressedControl := 0;
  Width := ControlBounds^[LayoutIndex, 0].Right + 1;
  Baumenuebild.Width := ControlBounds^[LayoutIndex, 0].Right + 1;
  Baumenuebild.Height := ControlBounds^[LayoutIndex, 0].Bottom + 1;
  Baumenuebild.Left := 0;
  Baumenuebild.Top := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Baumenuebild);
  ScaleImage(Baumenuebild);
  Width := Baumenuebild.Width;
{$ENDIF}
  RestoreBuildMenuControlBitmap(0);
  DrawBuildMenuModeLabels;
  DrawSelectedBuildingDetails;
  Baumenuebild.Refresh;
  BringToFront;
  ActiveToolLayoutShown := 1;
{$IFDEF HD}
  Height := Baumenuebild.Height;
  RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
{$ELSE}
  Left := GFX.MinInt32(Left, Integer(MAP.DisplayWidth) - Width - 1);
  Height := ControlBounds^[LayoutIndex, 0].Bottom + 1;
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: MAIN 0x00032c71 }
procedure TBaumenue.CollapseBuildMenu;
begin
  PlaySoundEffect(SoundWindowClose);
  Height := 0;
  ActiveToolLayoutShown := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00032d12 }
procedure TBaumenue.FormCreate(Sender: TObject);
begin
  MenuBitmaps.GrassBackground := Graphics.TBitmap.Create;
  MenuBitmaps.SandBackground := Graphics.TBitmap.Create;
  MenuBitmaps.FirstLayoutBackground := Graphics.TBitmap.Create;
  MenuBitmaps.SecondLayoutBackground := Graphics.TBitmap.Create;
  MenuBitmaps.PressedButton := Graphics.TBitmap.Create;
  MenuBitmaps.RotationButton := Graphics.TBitmap.Create;
  MenuBitmaps.PressedRotationButton := Graphics.TBitmap.Create;
  MenuBitmaps.PressedScrollUp := Graphics.TBitmap.Create;
  MenuBitmaps.PressedScrollDown := Graphics.TBitmap.Create;
  MenuBitmaps.GrassBackground.LoadFromFile(MAP.BitmapDirectory + 'backgras.BMP');
  MenuBitmaps.SandBackground.LoadFromFile(MAP.BitmapDirectory + 'backsand.BMP');
  MenuBitmaps.FirstLayoutBackground.LoadFromFile(MAP.BitmapDirectory + 'bauwin1.BMP');
  MenuBitmaps.SecondLayoutBackground.LoadFromFile(MAP.BitmapDirectory + 'bauwin2.BMP');
  MenuBitmaps.PressedButton.LoadFromFile(MAP.BitmapDirectory + 'bmbutpre.BMP');
  MenuBitmaps.RotationButton.LoadFromFile(MAP.BitmapDirectory + 'bmdrehbu.BMP');
  MenuBitmaps.PressedRotationButton.LoadFromFile(MAP.BitmapDirectory + 'bmdrbupr.BMP');
  MenuBitmaps.PressedScrollUp.LoadFromFile(MAP.BitmapDirectory + 'bmuppres.BMP');
  MenuBitmaps.PressedScrollDown.LoadFromFile(MAP.BitmapDirectory + 'bmdownpr.BMP');
end;

{ ADDRESS: MAIN 0x00032fa2 }
procedure TBaumenue.InitializeBuildMenu;
var
  Mode: Byte;
begin
  GetMem(ChoiceCounts, SizeOf(TBuildMenuModeBytes));
  GetMem(ChoiceVariants, SizeOf(TBuildMenuChoices));
  GetMem(ControlCaptions, SizeOf(TBuildMenuStrings));
  GetMem(ModeCaptions, SizeOf(TBuildMenuModeCaptions));
  GetMem(ControlBounds, SizeOf(TBuildMenuHitTable));
  LoadBuildMenuCaptionsAndBounds;
  GetMem(FirstVisibleChoice, SizeOf(TBuildMenuModeWords));
  for Mode := 9 to 20 do
  begin
    SelectedChoice[Mode] := 0;
    ChoiceRotation[Mode] := 0;
    SelectableCount[Mode] := ChoiceCounts^[Mode];
    FirstVisibleChoice^[Mode] := 0;
  end;
  PressedControl := 0;
  Height := 0;
  Show;
  LayoutIndex := 2;
  Baumenuebild.Width := ControlBounds^[LayoutIndex, 0].Right + 1;
  Baumenuebild.Height := ControlBounds^[LayoutIndex, 0].Bottom + 1;
  Baumenuebild.Left := 0;
  Baumenuebild.Top := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Baumenuebild);
  ScaleImage(Baumenuebild);
  Width := Baumenuebild.Width;
{$ENDIF}
  RestoreBuildMenuControlBitmap(0);
  ActiveToolLayoutShown := 0;
{$IFDEF HD}
  Top := TControl(MAP.MainScreenFormPtr).Top + 59 * UIScale;
{$ELSE}
  Top := (Integer(MAP.DisplayHeight) - 480) div 2 + 59;
{$ENDIF}
  Left := Integer(MAP.DisplayWidth) - Width - 1;
end;

{ ADDRESS: MAIN 0x00033175 }
procedure TBaumenue.FormDestroy(Sender: TObject);
begin
  MenuBitmaps.GrassBackground.Free;
  MenuBitmaps.SandBackground.Free;
  MenuBitmaps.FirstLayoutBackground.Free;
  MenuBitmaps.SecondLayoutBackground.Free;
  MenuBitmaps.PressedButton.Free;
  MenuBitmaps.RotationButton.Free;
  MenuBitmaps.PressedRotationButton.Free;
  MenuBitmaps.PressedScrollUp.Free;
  MenuBitmaps.PressedScrollDown.Free;
end;

{ ADDRESS: MAIN 0x00033203 }
procedure TBaumenue.ReleaseBuildMenuTables;
begin
  FreeMem(FirstVisibleChoice, SizeOf(TBuildMenuModeWords));
  FreeMem(ChoiceCounts, SizeOf(TBuildMenuModeBytes));
  FreeMem(ChoiceVariants, SizeOf(TBuildMenuChoices));
  FreeMem(ControlCaptions, SizeOf(TBuildMenuStrings));
  FreeMem(ModeCaptions, SizeOf(TBuildMenuModeCaptions));
  FreeMem(ControlBounds, SizeOf(TBuildMenuHitTable));
  Hide;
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
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[BuildMode];
{$IFDEF ENGLISH}
        if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
          MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[10];
{$ENDIF}
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton;
      end;
    VK_LEFT:
      begin
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[BuildMode];
{$IFDEF ENGLISH}
        if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
          MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[10];
{$ENDIF}
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton;
      end;
    VK_ESCAPE:
      begin
        {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeAndSelectDefault(MainMenuItem);
        CollapseBuildMenu;
      end;
    VK_RETURN: CollapseBuildMenu;
{$IFDEF HD}{$IFDEF HD_WIN32}
    Ord('R'): RotateSelectedBuildingChoice;
    VK_SPACE: CollapseBuildMenu;
{$ELSE}
    VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}{$ELSE}
    VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
  end;
end;

{ ADDRESS: MAIN 0x00033350 }
procedure TBaumenue.WriteBuildMenuState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, ChoiceCounts^, SizeOf(TBuildMenuModeBytes));
  BlockWrite(StateFile, ChoiceVariants^, SizeOf(TBuildMenuChoices));
  BlockWrite(StateFile, BuildMode, 1);
  BlockWrite(StateFile, MainMenuItem, 1);
  BlockWrite(StateFile, SelectedChoice, SizeOf(TBuildMenuModeWords));
  BlockWrite(StateFile, SelectableCount, SizeOf(TBuildMenuModeWords));
  BlockWrite(StateFile, ChoiceRotation, SizeOf(TBuildMenuModeBytes));
  BlockWrite(StateFile, CanRotateChoice, 1);
  BlockWrite(StateFile, PressedControl, 1);
  BlockWrite(StateFile, LayoutIndex, 1);
  BlockWrite(StateFile, FirstVisibleChoice^, SizeOf(TBuildMenuModeWords));
  BlockWrite(StateFile, TitleDoubleClick, 1);
  BlockWrite(StateFile, ActiveToolLayoutShown, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x000334a0 }
procedure TBaumenue.ReadBuildMenuState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, ChoiceCounts^, SizeOf(TBuildMenuModeBytes));
  BlockRead(StateFile, ChoiceVariants^, SizeOf(TBuildMenuChoices));
  BlockRead(StateFile, BuildMode, 1);
  BlockRead(StateFile, MainMenuItem, 1);
  BlockRead(StateFile, SelectedChoice, SizeOf(TBuildMenuModeWords));
  BlockRead(StateFile, SelectableCount, SizeOf(TBuildMenuModeWords));
  BlockRead(StateFile, ChoiceRotation, SizeOf(TBuildMenuModeBytes));
  BlockRead(StateFile, CanRotateChoice, 1);
  BlockRead(StateFile, PressedControl, 1);
  BlockRead(StateFile, LayoutIndex, 1);
  BlockRead(StateFile, FirstVisibleChoice^, SizeOf(TBuildMenuModeWords));
  BlockRead(StateFile, TitleDoubleClick, 1);
  BlockRead(StateFile, ActiveToolLayoutShown, 1);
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
  X := X - TControl(MAP.MainScreenFormPtr).Left - SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Left;
  X := GFX.MaxInt32(0, X);
  X := GFX.MinInt32(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Width{$IFDEF HD} - 1{$ENDIF}, X);
  Y := Y - TControl(MAP.MainScreenFormPtr).Top - SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Top;
  Y := GFX.MaxInt32(0, Y);
  Y := GFX.MinInt32(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Height{$IFDEF HD} - 1{$ENDIF}, Y);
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
