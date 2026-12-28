unit Baumenu;
{ Pascal reconstruction of German code segment 3 (16053 bytes).
  Role: form TBaumenue (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UIBASE;

const
  BuildCtrlWindow = 0;
  BuildCtrlClose = 1;
  BuildCtrlTitleBar = 2;
  BuildCtrlHeading = 3;
  BuildCtrlScrollUp = 4;
  BuildCtrlScrollUpHit = 5;
  BuildCtrlScrollDown = 6;
  BuildCtrlScrollDownHit = 7;
  BuildCtrlChoiceList = 8;
  BuildCtrlPreview = 9;
  BuildCtrlRotate = 10;
  BuildCtrlBuildingName = 11;
  BuildCtrlPriceLabel = 13;
  BuildCtrlPriceValue = 14;
  BuildCtrlPriceCurrency = 15;
  BuildCtrlBuildTimeLabel = 16;
  BuildCtrlBuildTimeValue = 17;
  BuildCtrlCategoryValue = 18;
  BuildCtrlMaintenanceLabel = 19;
  BuildCtrlMaintenanceValue = 20;
  BuildCtrlMaintenanceCurrency = 21;
  BuildCtrlCapacityLabel = 22;
  BuildCtrlCapacityValue = 23;
  BuildCtrlCapacityUnit = 24;
  BuildCtrlRevenueLabel = 25;
  BuildCtrlRevenueValue = 26;
  BuildCtrlRevenueCurrency = 27;
  BuildCtrlCancel = 28;
  BuildCtrlCancelHit = 29;
  BuildCtrlKeepTool = 30;
  BuildCtrlKeepToolHit = 31;

  BuildCaptionPrice = 0;
  BuildCaptionBuildTime = 1;
  BuildCaptionMaintenance = 2;
  BuildCaptionCurrencyPerMonth = 3;
  BuildCaptionCapacity = 4;
  BuildCaptionCapacityUnit = 5;
  BuildCaptionRent = 6;
  BuildCaptionFee = 7;
  BuildCaptionCancel = 8;
  BuildCaptionKeepTool = 9;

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
{$IFDEF EXPANDED}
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
{$IFDEF PLUS}
    procedure RotateSelectedBuildingChoice;
{$ENDIF}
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

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}MAPRENDER, PLUSVIEW, {$ENDIF}
  WINPROCS, WINTYPES, MMSYSTEM, SESSION, MODEBAR, BACKGROU, DATEN, MAPCURS, MAPTOOLS, SCHIRM, ENDE, GFX, DARSTELL,
  WAVEFX, SCHLUSS, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, MMSystem, BACKGROU, DATEN, MODEBAR, MIDIPLAY, MAPCURS, SCHIRM, ENDE, GFX, DARSTELL, SCHLUSS, SOUND,
  WAVEFX, MAP;
{$ENDIF}

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x0003015f }
{ ADDRESS: ERWEITERT 0x0003015f }
procedure TBaumenue.ResetBuildMode14Scroll;
begin
  FirstVisibleChoice^[14] := 0;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00030174 }
{ ADDRESS: ERWEITERT 0x00030174 }
{ ADDRESS: MAIN 0x0003015f }
function TBaumenue.HitTestBuildMenuControl(X, Y: Integer; ControlIndex: ShortInt): Boolean;
begin
  HitTestBuildMenuControl := GFX.PointWithinBounds(X, Y,
    ControlBounds^[LayoutIndex, ControlIndex].Left, ControlBounds^[LayoutIndex, ControlIndex].Top,
    ControlBounds^[LayoutIndex, ControlIndex].Right, ControlBounds^[LayoutIndex, ControlIndex].Bottom);
end;

{ ADDRESS: ENGLISH 0x0003021d }
{ ADDRESS: ERWEITERT 0x0003021d }
{ ADDRESS: MAIN 0x00030208 }
procedure TBaumenue.BaumenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if HitTestBuildMenuControl(X, Y, BuildCtrlClose) then
    begin
      PressedControl := BuildCtrlClose;
      DrawPressedBuildMenuCloseButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if (CanRotateChoice <> 0) and HitTestBuildMenuControl(X, Y, BuildCtrlRotate) then
    begin
      PressedControl := BuildCtrlRotate;
      DrawPressedBuildRotationButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, BuildCtrlScrollUpHit) then
    begin
      PressedControl := BuildCtrlScrollUpHit;
      DrawPressedBuildScrollUpButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, BuildCtrlScrollDownHit) then
    begin
      PressedControl := BuildCtrlScrollDownHit;
      DrawPressedBuildScrollDownButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, BuildCtrlChoiceList) then
    begin
      SelectBuildChoiceAtListY(Y - ControlBounds^[LayoutIndex, BuildCtrlChoiceList].Top);
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
      if ssDouble in Shift then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if HitTestBuildMenuControl(X, Y, BuildCtrlKeepToolHit) then
    begin
      PressedControl := BuildCtrlKeepToolHit;
      DrawPressedBuildMenuKeepToolButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if HitTestBuildMenuControl(X, Y, BuildCtrlCancelHit) then
    begin
      PressedControl := BuildCtrlCancelHit;
      DrawPressedBuildMenuCancelButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end;
  if HitTestBuildMenuControl(X, Y, BuildCtrlTitleBar) then
  begin
    PressedControl := BuildCtrlTitleBar;
    WinProcs.GetCursorPos(MAP.WindowDragOffset);
    MAP.WindowDragOffset.X := MAP.WindowDragOffset.X - TBaumenue(MAP.BuildMenuFormPtr).Left;
    MAP.WindowDragOffset.Y := MAP.WindowDragOffset.Y - TBaumenue(MAP.BuildMenuFormPtr).Top;
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    TitleDoubleClick := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x00030476 }
{ ADDRESS: ERWEITERT 0x00030476 }
{ ADDRESS: MAIN 0x00030461 }
procedure TBaumenue.BaumenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if PressedControl = BuildCtrlTitleBar then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(MAP.WindowDragCursor);
      Left := Integer(GFX.MinInt32(LongInt(MAP.DisplayWidth - Width),
        GFX.MaxInt32(0, LongInt(MAP.WindowDragCursor.X - MAP.WindowDragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(MAP.DisplayHeight - Height),
        GFX.MaxInt32(0, LongInt(MAP.WindowDragCursor.Y - MAP.WindowDragOffset.Y))));
    end;
end;

{ ADDRESS: ENGLISH 0x000304fc }
{ ADDRESS: ERWEITERT 0x000304fc }
{ ADDRESS: MAIN 0x000304e7 }
procedure TBaumenue.BaumenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if PressedControl = BuildCtrlClose then
    begin
      RestoreBuildMenuCloseButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, BuildCtrlClose) then
      begin
        DeactivateModeAndSelectDefault(MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PressedControl = BuildCtrlCancelHit then
    begin
      RestoreBuildMenuCancelButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, BuildCtrlCancelHit) then
      begin
        DeactivateModeAndSelectDefault(MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PressedControl = BuildCtrlKeepToolHit then
    begin
      RestoreBuildMenuKeepToolButton;
      Baumenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, BuildCtrlKeepToolHit) then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if PressedControl = BuildCtrlRotate then
    begin
      ReleaseBuildRotationButton;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, BuildCtrlRotate) then
      begin
        ChoiceRotation[BuildMode] := (ChoiceRotation[BuildMode] + 1) mod 4;
        DrawSelectedBuildingDetails;
      end;
      Baumenuebild.Refresh;
    end
    else if PressedControl = BuildCtrlScrollUpHit then
    begin
      RestoreBuildScrollUpButton;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, BuildCtrlScrollUpHit) then
      begin
        FirstVisibleChoice^[BuildMode] := GFX.MaxInt32(0, FirstVisibleChoice^[BuildMode] - 1);
        DrawBuildMenuChoiceList;
      end;
      Baumenuebild.Refresh;
    end
    else if PressedControl = BuildCtrlScrollDownHit then
    begin
      RestoreBuildScrollDownButton;
      PlaySoundEffect(SoundButtonLow);
      if HitTestBuildMenuControl(X, Y, BuildCtrlScrollDownHit) then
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
  if (PressedControl = BuildCtrlTitleBar) and (TitleDoubleClick = 0) then
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight :=
{$IFDEF PLUS}
      Baumenuebild.Height;
{$ELSE}
      ControlBounds^[LayoutIndex, BuildCtrlWindow].Bottom + 1;
{$ENDIF}
  PressedControl := 0;
end;

{ ADDRESS: ENGLISH 0x00030824 }
{ ADDRESS: ERWEITERT 0x00030824 }
{ ADDRESS: MAIN 0x0003080f }
procedure TBaumenue.LoadBuildMenuCaptionsAndBounds;
var
  Mode: Byte;
  EntryIndex, VariantIndex: Integer;
  CaptionIndex, ControlIndex, FieldIndex: ShortInt;
  DataFile: System.Text;
  Line: string;
begin
  {$I-}
  System.Assign(DataFile, MAP.TextDirectory + 'Baumenu.txt');
  Reset(DataFile);
  if not Eof(DataFile) then
    ReadLn(DataFile, Line)
  else
    Halt(0);
  for EntryIndex := MAP.MapToolFirstBuild to MAP.MapToolLastBuild do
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
  for Mode := MAP.MapToolFirstBuild to MAP.MapToolLastBuild do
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

{ ADDRESS: ENGLISH 0x00030e62 }
{ ADDRESS: ERWEITERT 0x00030e62 }
{ ADDRESS: MAIN 0x00030e4d }
procedure TBaumenue.DrawBuildingPreview;
var
  DestinationDC: HDC;
  CenterX, CenterY, ClipWidth, ClipHeight: Integer;
  FirstTile, VariantSpan, UnusedFrameWord: Word;
  Column, Row: Integer;
  ColumnCount, RowCount: Word;
  Sum, WholeWidth, WholeHeight, XBase, YBase: Integer;
{$IFDEF PLUS}
  PreviewScale, PreviewLeft, PreviewTop, HeightScale, StretchMode: Integer;
{$ENDIF}
  Tile: Word;
  Kind: Byte;

{$F-}
  { ADDRESS: ENGLISH 0x00030baf }
  { ADDRESS: ERWEITERT 0x00030baf }
  { ADDRESS: MAIN 0x00030b9a }
  procedure BlitBuildPreviewTile(Tile, Bank: Word; X, Y: Integer);
  var
    LeftClip, RightClip, TopClip, BottomClip, BlitWidth, BlitHeight: Integer;
  begin
{$IFDEF PLUS}
    if PreviewScale < 100 then
    begin
      BlitWidth :=
        ((X + MAP.BuildingPositionsPtr^[Tile].Width) * PreviewScale) div 100 - (X * PreviewScale) div 100;
      BlitHeight :=
        ((Y + MAP.BuildingPositionsPtr^[Tile].Height) * PreviewScale) div 100 - (Y * PreviewScale) div 100;
      X := PreviewLeft + (X * PreviewScale) div 100;
      Y := PreviewTop + (Y * PreviewScale) div 100;
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], MAP.BuildingPositionsPtr^[Tile].AndX,
        MAP.BuildingPositionsPtr^[Tile].AndY,
        MAP.BuildingPositionsPtr^[Tile].Width, MAP.BuildingPositionsPtr^[Tile].Height, SRCAND);
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight,
        MAP.BitmapCanvases.Values[Bank], MAP.BuildingPositionsPtr^[Tile].XorX,
        MAP.BuildingPositionsPtr^[Tile].XorY,
        MAP.BuildingPositionsPtr^[Tile].Width, MAP.BuildingPositionsPtr^[Tile].Height, SRCINVERT);
      Exit;
    end;
{$ENDIF}
    LeftClip := GFX.ClampNonNegative(-X);
    TopClip := GFX.ClampNonNegative(-Y);
    BlitWidth := MAP.BuildingPositionsPtr^[Tile].Width;
    BlitHeight := MAP.BuildingPositionsPtr^[Tile].Height;
    RightClip := GFX.ClampNonNegative(X + BlitWidth - ClipWidth);
    BottomClip := GFX.ClampNonNegative(Y + BlitHeight - ClipHeight);
    X := ControlBounds^[LayoutIndex, BuildCtrlPreview].Left + X + LeftClip;
    Y := ControlBounds^[LayoutIndex, BuildCtrlPreview].Top + Y + TopClip;
    BlitWidth := BlitWidth - LeftClip - RightClip;
    BlitHeight := BlitHeight - TopClip - BottomClip;
{$IFDEF PLUS}
    if (BlitWidth > 0) and (BlitHeight > 0) then
    begin
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].AndX + LeftClip, MAP.BuildingPositionsPtr^[Tile].AndY + TopClip,
        BlitWidth, BlitHeight, SRCAND);
      MapPreviewTileBlt(Baumenuebild, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].XorX + LeftClip, MAP.BuildingPositionsPtr^[Tile].XorY + TopClip,
        BlitWidth, BlitHeight, SRCINVERT);
    end;
    Exit;
{$ENDIF}
    if BlitWidth = 62 then
    begin
      WinProcs.BitBlt(DestinationDC, X, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].AndX, MAP.BuildingPositionsPtr^[Tile].AndY + TopClip, SRCAND);
      WinProcs.BitBlt(DestinationDC, X, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].XorX, MAP.BuildingPositionsPtr^[Tile].XorY + TopClip, SRCINVERT);
      WinProcs.BitBlt(DestinationDC, X + 30, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].AndX + 30, MAP.BuildingPositionsPtr^[Tile].AndY + TopClip, SRCAND);
      WinProcs.BitBlt(DestinationDC, X + 30, Y, 32, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].XorX + 30, MAP.BuildingPositionsPtr^[Tile].XorY + TopClip, SRCINVERT);
    end
    else if (BlitWidth > 0) and (BlitHeight > 0) then
    begin
      WinProcs.BitBlt(DestinationDC, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].AndX + LeftClip,
        MAP.BuildingPositionsPtr^[Tile].AndY + TopClip, SRCAND);
      WinProcs.BitBlt(DestinationDC, X, Y, BlitWidth, BlitHeight, MAP.BitmapCanvases.Values[Bank],
        MAP.BuildingPositionsPtr^[Tile].XorX + LeftClip,
        MAP.BuildingPositionsPtr^[Tile].XorY + TopClip, SRCINVERT);
    end;
  end;
{$F+}

begin
  GFX.CacheBitmapCanvasHandles;
{$IFDEF PLUS}
  DARSTELL.RefreshMapAtlasHandles;
  DestinationDC := LogicalCanvas(Baumenuebild).Handle;
{$ELSE}
  DestinationDC := Baumenuebild.Canvas.Handle;
{$ENDIF}
  Kind := MAP.SelectedConstructionKindByte;
  DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Kind)^, 0);
  FirstTile := Word(MAP.TileRenderDefinitionsPtr^[Kind].FirstObjectIndex);
  { kept: VariantSpan is not read; dropping the store changes the generated code. }
  VariantSpan := Word(MAP.TileRenderDefinitionsPtr^[Kind].VariantSpan);
  ClipWidth := ControlBounds^[LayoutIndex, BuildCtrlPreview].Right - ControlBounds^[LayoutIndex, BuildCtrlPreview].Left + 1;
  ClipHeight := ControlBounds^[LayoutIndex, BuildCtrlPreview].Bottom - ControlBounds^[LayoutIndex, BuildCtrlPreview].Top + 1;
  { kept: the original never reads CenterX/CenterY; dropping the stores changes the generated code. }
  CenterX := ControlBounds^[LayoutIndex, BuildCtrlPreview].Left + ClipWidth div 2;
  CenterY := ControlBounds^[LayoutIndex, BuildCtrlPreview].Top + ClipHeight div 2;
  ColumnCount := Word(MAP.TileRenderDefinitionsPtr^[Kind].Width);
  RowCount := Word(MAP.TileRenderDefinitionsPtr^[Kind].Height);
  Sum := ColumnCount + RowCount;
  WholeWidth := Sum * 31;
  WholeHeight := Sum * 16 + MAP.BuildingPositionsPtr^[FirstTile].Lift;
  XBase := (ClipWidth - WholeWidth) div 2;
  YBase := (ClipHeight - WholeHeight) div 2 + MAP.BuildingPositionsPtr^[FirstTile].Lift;
{$IFDEF PLUS}
  PreviewScale := 100;
  if (MAP.BuildingPositionsPtr^[FirstTile].Ground = 0) and
    (MAP.BuildingPositionsPtr^[FirstTile].Height = 48) then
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
      YBase := MAP.BuildingPositionsPtr^[FirstTile].Lift;
      StretchMode := WinProcs.SetStretchBltMode(DestinationDC, COLORONCOLOR);
    end;
  end;
{$ENDIF}
  for Column := 0 to ColumnCount - 1 do
    for Row := 0 to RowCount - 1 do
    begin
      Tile := FirstTile + Word(Column) + Word(Row) * ColumnCount;
      BlitBuildPreviewTile(Tile, MAP.TileRenderDefinitionsPtr^[Kind].ObjectSheetIndex,
        (Integer(RowCount) - 1 - Row + Column) * 31 + XBase + MAP.BuildingPositionsPtr^[Tile].ShiftX,
        YBase - MAP.BuildingPositionsPtr^[Tile].Lift + (Column + Row) * 16);
    end;
{$IFDEF PLUS}
  if PreviewScale < 100 then
    WinProcs.SetStretchBltMode(DestinationDC, StretchMode);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000310be }
{ ADDRESS: ERWEITERT 0x000310be }
{ ADDRESS: MAIN 0x000310a9 }
procedure TBaumenue.DrawBuildingPreviewBackground;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  if MAP.BuildingAttributesPtr^[MAP.SelectedConstructionKindWord].TerrainPlacementRule = 0 then
    BlitScaledUI(Baumenuebild,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Left,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Top,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Right -
        ControlBounds^[LayoutIndex, BuildCtrlPreview].Left + 1,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Bottom -
        ControlBounds^[LayoutIndex, BuildCtrlPreview].Top + 1,
      MenuBitmaps.SandBackground, 0, 0)
  else
    BlitScaledUI(Baumenuebild,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Left,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Top,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Right -
        ControlBounds^[LayoutIndex, BuildCtrlPreview].Left + 1,
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Bottom -
        ControlBounds^[LayoutIndex, BuildCtrlPreview].Top + 1,
      MenuBitmaps.GrassBackground, 0, 0);
{$ELSE}
  { The terrain placement rule also selects the preview background. }
  if MAP.BuildingAttributesPtr^[MAP.SelectedConstructionKindWord].TerrainPlacementRule = 0 then
    SourceDC := MenuBitmaps.SandBackground.Canvas.Handle
  else
    SourceDC := MenuBitmaps.GrassBackground.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlPreview].Left,
    ControlBounds^[LayoutIndex, BuildCtrlPreview].Top,
    ControlBounds^[LayoutIndex, BuildCtrlPreview].Right -
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlPreview].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlPreview].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000311e3 }
{ ADDRESS: ERWEITERT 0x000311e3 }
{ ADDRESS: MAIN 0x000311ce }
procedure TBaumenue.RestoreBuildMenuControlBitmap(ControlIndex: ShortInt);
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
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
{$ELSE}
  case LayoutIndex of
    1: SourceDC := MenuBitmaps.FirstLayoutBackground.Canvas.Handle;
    2: SourceDC := MenuBitmaps.SecondLayoutBackground.Canvas.Handle;
  end;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top,
    ControlBounds^[LayoutIndex, ControlIndex].Right - ControlBounds^[LayoutIndex, ControlIndex].Left + 1,
    ControlBounds^[LayoutIndex, ControlIndex].Bottom - ControlBounds^[LayoutIndex, ControlIndex].Top + 1,
    SourceDC, ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00031389 }
{ ADDRESS: ERWEITERT 0x00031389 }
{ ADDRESS: MAIN 0x00031374 }
procedure TBaumenue.RestoreBuildRotationButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  DrawBuildRotateGlyph(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Left,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Top,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Right -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Top + 1,
    MenuBitmaps.RotationButton, False);
{$ELSE}
  SourceDC := MenuBitmaps.RotationButton.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Left,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Top,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Right -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0003147d }
{ ADDRESS: ERWEITERT 0x0003147d }
{ ADDRESS: MAIN 0x00031468 }
procedure TBaumenue.RestoreBuildMenuRect(X0, Y0, X1, Y1: Integer);
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  case LayoutIndex of
    1: BlitScaledUI(Baumenuebild, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, MenuBitmaps.FirstLayoutBackground, X0, Y0);
    2: BlitScaledUI(Baumenuebild, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, MenuBitmaps.SecondLayoutBackground, X0, Y0);
  end;
{$ELSE}
  case LayoutIndex of
    1: SourceDC := MenuBitmaps.FirstLayoutBackground.Canvas.Handle;
    2: SourceDC := MenuBitmaps.SecondLayoutBackground.Canvas.Handle;
  end;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, X0, Y0, X1 - X0 + 1, Y1 - Y0 + 1, SourceDC, X0, Y0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00031517 }
{ ADDRESS: ERWEITERT 0x00031517 }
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

{ ADDRESS: ENGLISH 0x000315f6 }
{ ADDRESS: ERWEITERT 0x000315f6 }
{ ADDRESS: MAIN 0x000315e1 }
procedure TBaumenue.DrawBuildMenuButtonLabel(ControlIndex: ShortInt; Caption: string);
begin
  GFX.DrawBitmapText(Baumenuebild, GFX.FontBody,
    ControlBounds^[LayoutIndex, ControlIndex].Left,
    ControlBounds^[LayoutIndex, ControlIndex].Top + 1,
    ControlBounds^[LayoutIndex, ControlIndex].Right -
      ControlBounds^[LayoutIndex, ControlIndex].Left, 0, TextAlignCenter, Caption);
end;

{ ADDRESS: ENGLISH 0x000316dd }
{ ADDRESS: ERWEITERT 0x000316dd }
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
  DrawBuildMenuControlText(BuildCtrlBuildingName, TextAlignCenter, GFX.FontHighlight,
    MAP.BuildingLongNamesPtr^[MAP.SelectedConstructionKindWord]);
  DrawBuildMenuControlText(BuildCtrlPriceValue, TextAlignRight, GFX.FontBody,
    GFX.FormatScaledInteger(
      GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].BasePrice));
  DrawBuildMenuControlText(BuildCtrlBuildTimeValue, TextAlignRight, GFX.FontBody,
    IntToStr(
      GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].BuildTime));
  DrawBuildMenuControlText(BuildCtrlCategoryValue, TextAlignLeft, GFX.FontBody,
    MAP.BuildingCategoryNamesPtr^[
      GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].Category]);
  DrawBuildMenuControlText(BuildCtrlMaintenanceValue, TextAlignRight, GFX.FontBody, GFX.FormatScaledInteger(
    GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].MaintenanceCost));
  DrawBuildMenuControlText(BuildCtrlRevenueValue, TextAlignRight, GFX.FontBody, GFX.FormatScaledInteger(
    GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[MAP.SelectedConstructionKindWord].RevenueRate));
  DrawBuildMenuControlText(BuildCtrlCapacityValue, TextAlignRight, GFX.FontBody,
    IntToStr(
      GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[MAP.SelectedConstructionKindWord].Capacity));
  DrawBuildingPreviewBackground;
  DrawBuildingPreview;
  if CanRotateChoice <> 0 then RestoreBuildRotationButton;
end;

const
  ChoiceRowHeight = 15;

{ ADDRESS: ENGLISH 0x0003192c }
{ ADDRESS: ERWEITERT 0x0003192c }
{ ADDRESS: MAIN 0x00031917 }
procedure TBaumenue.DrawBuildChoiceRow(Row: Integer; Selected: Byte; Text: string);
var
  RowTop: Integer;
begin
  RowTop := ControlBounds^[LayoutIndex, BuildCtrlChoiceList].Top + 2 + Row * ChoiceRowHeight;
  RestoreBuildMenuRect(ControlBounds^[LayoutIndex, BuildCtrlChoiceList].Left, RowTop + 1,
    ControlBounds^[LayoutIndex, BuildCtrlChoiceList].Right, RowTop + ChoiceRowHeight);
  if Selected <> 0 then
    GFX.DrawBitmapText(Baumenuebild, GFX.FontHighlight, ControlBounds^[LayoutIndex, BuildCtrlChoiceList].Left + 2,
      RowTop, 200, 0, TextAlignLeft, Text)
  else
    GFX.DrawBitmapText(Baumenuebild, GFX.FontBody, ControlBounds^[LayoutIndex, BuildCtrlChoiceList].Left + 2,
      RowTop, 200, 0, TextAlignLeft, Text);
end;

{ ADDRESS: ENGLISH 0x00031a58 }
{ ADDRESS: ERWEITERT 0x00031a58 }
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

{ ADDRESS: ENGLISH 0x00031b73 }
{ ADDRESS: ERWEITERT 0x00031b73 }
{ ADDRESS: MAIN 0x00031b5e }
procedure TBaumenue.DrawBuildMenuModeLabels;
begin
  DrawBuildMenuControlText(BuildCtrlHeading, TextAlignCenter, GFX.FontTitle, ModeCaptions^[BuildMode]);
  DrawBuildMenuControlText(BuildCtrlPriceLabel, TextAlignLeft, GFX.FontBody, ControlCaptions^[BuildCaptionPrice]);
  DrawBuildMenuControlText(BuildCtrlPriceCurrency, TextAlignLeft, GFX.FontBody,
    MAP.SharedTextPointers.CurrencyTextPtr^);
  DrawBuildMenuControlText(BuildCtrlBuildTimeLabel, TextAlignLeft, GFX.FontBody,
    ControlCaptions^[BuildCaptionBuildTime]);
  DrawBuildMenuControlText(BuildCtrlMaintenanceLabel, TextAlignLeft, GFX.FontBody,
    ControlCaptions^[BuildCaptionMaintenance]);
  DrawBuildMenuControlText(BuildCtrlMaintenanceCurrency, TextAlignLeft, GFX.FontBody,
    ControlCaptions^[BuildCaptionCurrencyPerMonth]);
  DrawBuildMenuControlText(BuildCtrlCapacityLabel, TextAlignLeft, GFX.FontBody,
    ControlCaptions^[BuildCaptionCapacity]);
  DrawBuildMenuControlText(BuildCtrlCapacityUnit, TextAlignLeft, GFX.FontBody,
    ControlCaptions^[BuildCaptionCapacityUnit]);
  case BuildMode of
    9, 10: DrawBuildMenuControlText(BuildCtrlRevenueLabel, TextAlignLeft, GFX.FontBody,
      ControlCaptions^[BuildCaptionRent]);
  else
    DrawBuildMenuControlText(BuildCtrlRevenueLabel, TextAlignLeft, GFX.FontBody,
      ControlCaptions^[BuildCaptionFee]);
  end;
  DrawBuildMenuControlText(BuildCtrlRevenueCurrency, TextAlignLeft, GFX.FontBody,
    ControlCaptions^[BuildCaptionCurrencyPerMonth]);
  DrawBuildMenuButtonLabel(BuildCtrlKeepTool, ControlCaptions^[BuildCaptionKeepTool]);
  DrawBuildMenuButtonLabel(BuildCtrlCancel, ControlCaptions^[BuildCaptionCancel]);
  DrawBuildMenuChoiceList;
end;

{ ADDRESS: ENGLISH 0x00031d14 }
{ ADDRESS: ERWEITERT 0x00031d14 }
{ ADDRESS: MAIN 0x00031cff }
procedure TBaumenue.RestoreBuildMenuCloseButton;
begin
  RestoreBuildMenuControlBitmap(BuildCtrlClose);
end;

{ ADDRESS: ENGLISH 0x00031d27 }
{ ADDRESS: ERWEITERT 0x00031d27 }
{ ADDRESS: MAIN 0x00031d12 }
procedure TBaumenue.ReleaseBuildRotationButton;
begin
  RestoreBuildRotationButton;
end;

{ ADDRESS: ENGLISH 0x00031d38 }
{ ADDRESS: ERWEITERT 0x00031d38 }
{ ADDRESS: MAIN 0x00031d23 }
procedure TBaumenue.RestoreBuildMenuKeepToolButton;
begin
  RestoreBuildMenuControlBitmap(BuildCtrlKeepTool);
  DrawBuildMenuButtonLabel(BuildCtrlKeepTool, ControlCaptions^[BuildCaptionKeepTool]);
end;

{ ADDRESS: ENGLISH 0x00031d65 }
{ ADDRESS: ERWEITERT 0x00031d65 }
{ ADDRESS: MAIN 0x00031d50 }
procedure TBaumenue.RestoreBuildMenuCancelButton;
begin
  RestoreBuildMenuControlBitmap(BuildCtrlCancel);
  DrawBuildMenuButtonLabel(BuildCtrlCancel, ControlCaptions^[BuildCaptionCancel]);
end;

{ ADDRESS: ENGLISH 0x00031d92 }
{ ADDRESS: ERWEITERT 0x00031d92 }
{ ADDRESS: MAIN 0x00031d7d }
procedure TBaumenue.DrawPressedBuildMenuCloseButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Left,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Top,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Right -
      ControlBounds^[LayoutIndex, BuildCtrlClose].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlClose].Top + 1,
    Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]), 0, 0);
{$ELSE}
  SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Left,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Top,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Right -
      ControlBounds^[LayoutIndex, BuildCtrlClose].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlClose].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlClose].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00031e82 }
{ ADDRESS: ERWEITERT 0x00031e82 }
{ ADDRESS: MAIN 0x00031e6d }
procedure TBaumenue.DrawPressedBuildRotationButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  DrawBuildRotateGlyph(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Left,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Top,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Right -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Top + 1,
    MenuBitmaps.PressedRotationButton, True);
{$ELSE}
  SourceDC := MenuBitmaps.PressedRotationButton.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Left,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Top,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Right -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlRotate].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlRotate].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00031f76 }
{ ADDRESS: ERWEITERT 0x00031f76 }
{ ADDRESS: MAIN 0x00031f61 }
procedure TBaumenue.DrawPressedBuildMenuKeepToolButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Left,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Top,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Right -
      ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Top + 1,
    MenuBitmaps.PressedButton, 0, 0);
{$ELSE}
  SourceDC := MenuBitmaps.PressedButton.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Left,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Top,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Right -
      ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlKeepTool].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
  DrawBuildMenuButtonLabel(BuildCtrlKeepToolHit, ControlCaptions^[BuildCaptionKeepTool]);
end;

{ ADDRESS: ENGLISH 0x0003207e }
{ ADDRESS: ERWEITERT 0x0003207e }
{ ADDRESS: MAIN 0x00032069 }
procedure TBaumenue.DrawPressedBuildMenuCancelButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Left,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Top,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Right -
      ControlBounds^[LayoutIndex, BuildCtrlCancel].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlCancel].Top + 1,
    MenuBitmaps.PressedButton, 0, 0);
{$ELSE}
  SourceDC := MenuBitmaps.PressedButton.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Left,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Top,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Right -
      ControlBounds^[LayoutIndex, BuildCtrlCancel].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlCancel].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlCancel].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
  DrawBuildMenuButtonLabel(BuildCtrlCancelHit, ControlCaptions^[BuildCaptionCancel]);
end;

{ ADDRESS: ENGLISH 0x00032186 }
{ ADDRESS: ERWEITERT 0x00032186 }
{ ADDRESS: MAIN 0x00032171 }
procedure TBaumenue.DrawPressedBuildScrollUpButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Left,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Top,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Right -
      ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Top + 1,
    MenuBitmaps.PressedScrollUp, 0, 0);
{$ELSE}
  SourceDC := MenuBitmaps.PressedScrollUp.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Left,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Top,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Right -
      ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlScrollUp].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0003227a }
{ ADDRESS: ERWEITERT 0x0003227a }
{ ADDRESS: MAIN 0x00032265 }
procedure TBaumenue.RestoreBuildScrollUpButton;
begin
  RestoreBuildMenuControlBitmap(BuildCtrlScrollUp);
end;

{ ADDRESS: ENGLISH 0x0003228d }
{ ADDRESS: ERWEITERT 0x0003228d }
{ ADDRESS: MAIN 0x00032278 }
procedure TBaumenue.DrawPressedBuildScrollDownButton;
{$IFNDEF PLUS}
var
  SourceDC, DestinationDC: HDC;
{$ENDIF}
begin
{$IFDEF PLUS}
  BlitScaledUI(Baumenuebild,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Left,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Top,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Right -
      ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Top + 1,
    MenuBitmaps.PressedScrollDown, 0, 0);
{$ELSE}
  SourceDC := MenuBitmaps.PressedScrollDown.Canvas.Handle;
  DestinationDC := Baumenuebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Left,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Top,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Right -
      ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Left + 1,
    ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Bottom -
      ControlBounds^[LayoutIndex, BuildCtrlScrollDown].Top + 1,
    SourceDC, 0, 0, SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00032381 }
{ ADDRESS: ERWEITERT 0x00032381 }
{ ADDRESS: MAIN 0x0003236c }
procedure TBaumenue.RestoreBuildScrollDownButton;
begin
  RestoreBuildMenuControlBitmap(BuildCtrlScrollDown);
end;

{ ADDRESS: ENGLISH 0x00032394 }
{ ADDRESS: ERWEITERT 0x00032394 }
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

{ ADDRESS: ENGLISH 0x0003240d }
{ ADDRESS: ERWEITERT 0x0003240d }
{ ADDRESS: MAIN 0x000323f8 }
procedure TBaumenue.AddBuildMenuChoice(BuildingKind: Byte);
var
  Mode: Integer;
begin
  Mode := DATEN.ClassToBuildMenuMode[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].ClassID];
  if ChoiceCounts^[Mode] < 20 then
  begin
    ChoiceVariants^[Mode, ChoiceCounts^[Mode], 0] := BuildingKind;
    case BuildingKind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      MAP.FirstSurfVenueIdleTileKind, MAP.FirstSurfVenueActiveTileKind, MAP.FirstHarborTileKind, 92, 96, 100, 104:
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

{ ADDRESS: ENGLISH 0x000326ce }
{ ADDRESS: ERWEITERT 0x000326ce }
{ ADDRESS: MAIN 0x000326b9 }
procedure TBaumenue.RemoveBuildMenuChoice(BuildingKind: Byte);
const
  NotFound = 255;
var
  Mode, FoundIndex, ChoiceIndex: Integer;
begin
  FoundIndex := NotFound;
  Mode := DATEN.ClassToBuildMenuMode[GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[BuildingKind].ClassID];
  for ChoiceIndex := 0 to Integer(ChoiceCounts^[Mode]) - 1 do
    if (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 0]) or
      (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 1]) or
      (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 2]) or
      (BuildingKind = ChoiceVariants^[Mode, ChoiceIndex, 3]) then
    begin
      FoundIndex := ChoiceIndex;
{$IFDEF WIN32}
      Break;
{$ELSE}
      ChoiceIndex := Integer(ChoiceCounts^[Mode]) - 1;
{$ENDIF}
    end;
  if FoundIndex <> NotFound then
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

{ ADDRESS: ENGLISH 0x00032a0c }
{ ADDRESS: ERWEITERT 0x00032a0c }
{ ADDRESS: MAIN 0x000329f7 }
procedure TBaumenue.RefreshSelectedBuildingPreview;
begin
  DrawSelectedBuildingDetails;
  Baumenuebild.Refresh;
end;

{$IFDEF PLUS}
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
{$ENDIF}

{ ADDRESS: ENGLISH 0x00032a2c }
{ ADDRESS: ERWEITERT 0x00032a2c }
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
  Baumenuebild.Width := ControlBounds^[LayoutIndex, BuildCtrlWindow].Right + 1;
  Baumenuebild.Height := ControlBounds^[LayoutIndex, BuildCtrlWindow].Bottom + 1;
  Baumenuebild.Left := 0;
  Baumenuebild.Top := 0;
{$IFDEF PLUS}
  PrepareScaledBitmap(Baumenuebild);
  ScaleImage(Baumenuebild);
  Width := Baumenuebild.Width;
  if ActiveToolLayoutShown <> 0 then
  begin
    Height := Baumenuebild.Height;
    RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
  end;
{$ENDIF}
  RestoreBuildMenuControlBitmap(BuildCtrlWindow);
  DrawBuildMenuModeLabels;
  DrawSelectedBuildingDetails;
  Baumenuebild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00032b16 }
{ ADDRESS: ERWEITERT 0x00032b16 }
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
  Width := ControlBounds^[LayoutIndex, BuildCtrlWindow].Right + 1;
  Baumenuebild.Width := ControlBounds^[LayoutIndex, BuildCtrlWindow].Right + 1;
  Baumenuebild.Height := ControlBounds^[LayoutIndex, BuildCtrlWindow].Bottom + 1;
  Baumenuebild.Left := 0;
  Baumenuebild.Top := 0;
{$IFDEF PLUS}
  PrepareScaledBitmap(Baumenuebild);
  ScaleImage(Baumenuebild);
  Width := Baumenuebild.Width;
{$ENDIF}
  RestoreBuildMenuControlBitmap(BuildCtrlWindow);
  DrawBuildMenuModeLabels;
  DrawSelectedBuildingDetails;
  Baumenuebild.Refresh;
  BringToFront;
  ActiveToolLayoutShown := 1;
{$IFDEF PLUS}
  Height := Baumenuebild.Height;
  RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
{$ELSE}
  Left := GFX.MinInt32(Left, MAP.DisplayWidth - Width - 1);
  Height := ControlBounds^[LayoutIndex, BuildCtrlWindow].Bottom + 1;
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: ENGLISH 0x00032c86 }
{ ADDRESS: ERWEITERT 0x00032c86 }
{ ADDRESS: MAIN 0x00032c71 }
procedure TBaumenue.CollapseBuildMenu;
begin
  PlaySoundEffect(SoundWindowClose);
  Height := 0;
  ActiveToolLayoutShown := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: ENGLISH 0x00032d27 }
{ ADDRESS: ERWEITERT 0x00032d27 }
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

{ ADDRESS: ENGLISH 0x00032fb7 }
{ ADDRESS: ERWEITERT 0x00032fb7 }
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
  for Mode := MAP.MapToolFirstBuild to MAP.MapToolLastBuild do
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
  Baumenuebild.Width := ControlBounds^[LayoutIndex, BuildCtrlWindow].Right + 1;
  Baumenuebild.Height := ControlBounds^[LayoutIndex, BuildCtrlWindow].Bottom + 1;
  Baumenuebild.Left := 0;
  Baumenuebild.Top := 0;
{$IFDEF PLUS}
  PrepareScaledBitmap(Baumenuebild);
  ScaleImage(Baumenuebild);
  Width := Baumenuebild.Width;
{$ENDIF}
  RestoreBuildMenuControlBitmap(BuildCtrlWindow);
  ActiveToolLayoutShown := 0;
{$IFDEF PLUS}
  Top := TControl(MAP.MainScreenFormPtr).Top + 59 * UIScale;
{$ELSE}
  Top := (MAP.DisplayHeight - 480) div 2 + 59;
{$ENDIF}
  Left := MAP.DisplayWidth - Width - 1;
end;

{ ADDRESS: ENGLISH 0x0003318a }
{ ADDRESS: ERWEITERT 0x0003318a }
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

{ ADDRESS: ENGLISH 0x00033218 }
{ ADDRESS: ERWEITERT 0x00033218 }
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

{ ADDRESS: ENGLISH 0x000332a5 }
{ ADDRESS: ERWEITERT 0x000332a5 }
{ ADDRESS: MAIN 0x00033290 }
procedure TBaumenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
{$IFDEF PLUS}
  if (Key <> VK_RETURN) and SCHIRM.THauptschirm(MAP.MainScreenFormPtr).HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}
  case Key of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    VK_F1..VK_F12, Ord('1')..Ord('9'), VK_PAUSE: SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
    VK_RIGHT:
      begin
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[BuildMode];
{$IFDEF EXPANDED}
        if (DATEN.ScenarioIndex = DATEN.ScenarioBedAndBreakfast) and (MAP.MainMenuItemIndex = 10) then
          MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.NextMode[10];
{$ENDIF}
        ToggleSelectedModeButton;
      end;
    VK_LEFT:
      begin
        MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[BuildMode];
{$IFDEF EXPANDED}
        if (DATEN.ScenarioIndex = DATEN.ScenarioBedAndBreakfast) and (MAP.MainMenuItemIndex = 10) then
          MAP.MainMenuItemIndex := DATEN.BuildMenuCycleKeys.PreviousMode[10];
{$ENDIF}
        ToggleSelectedModeButton;
      end;
    VK_ESCAPE:
      begin
        DeactivateModeAndSelectDefault(MainMenuItem);
        CollapseBuildMenu;
      end;
    VK_RETURN: CollapseBuildMenu;
{$IFDEF PLUS}
    Ord('R'): RotateSelectedBuildingChoice;
    VK_SPACE: CollapseBuildMenu;
{$ELSE}
    VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x0003338e }
{ ADDRESS: ERWEITERT 0x0003338e }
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

{ ADDRESS: ENGLISH 0x000334de }
{ ADDRESS: ERWEITERT 0x000334de }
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

end.
