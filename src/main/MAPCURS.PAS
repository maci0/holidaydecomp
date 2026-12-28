unit MAPCURS;
{ Map pointer, mode-bar hit testing, and isometric screen-to-tile projection. }
{$F+}
interface

const
  NoMainMenuItem = 23;

procedure UpdateHoveredMainMenuItem;
function GetMainMenuItemUnderCursor: ShortInt;
procedure ClearMouseHistoryHold;
procedure UpdateHoveredMapTile;
procedure ReadCursorMapCell(var OutputPoint);
procedure ReadCursorMapCellAbovePointer(var OutputPoint);
procedure WriteCursorState(var StateFile: file);
procedure ReadCursorState(var StateFile: file);

implementation

uses {$IFDEF PLUS}MAPRENDER, PLUSVIEW, {$ENDIF}
  Controls, WinProcs, WinTypes, DATEN, SCHIRM, GFX, DARSTELL, MAP;

{ ADDRESS: ENGLISH 0x0003362e }
{ ADDRESS: ERWEITERT 0x0003362e }
{ ADDRESS: MAIN 0x00033904 }
procedure UpdateHoveredMainMenuItem;
var
  ItemIndex: ShortInt; { kept in the English build too: dropping it there changes the stack frame. }
begin
{$IFDEF EXPANDED}
  MAP.MainMenuItemIndex := GetMainMenuItemUnderCursor;
{$ELSE}
  MAP.MainMenuItemIndex := NoMainMenuItem;
  for ItemIndex := 0 to MAP.MapToolPointer do
    if (DATEN.ModeBarGeometry.Bounds[ItemIndex].Left <= MAP.PointerInput.MouseX) and
      (DATEN.ModeBarGeometry.Bounds[ItemIndex].Right >= MAP.PointerInput.MouseX) then
    begin
      MAP.MainMenuItemIndex := ItemIndex;
{$IFDEF WIN32}
      Break;
{$ELSE}
      ItemIndex := MAP.MapToolPointer;
{$ENDIF}
    end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0003363c }
{ ADDRESS: ERWEITERT 0x0003363c }
{ ADDRESS: MAIN 0x0003394e }
function GetMainMenuItemUnderCursor: ShortInt;
var
  ItemIndex: ShortInt;
{$IFDEF EXPANDED}
  MenuItem: ShortInt;
{$ENDIF}
begin
{$IFDEF EXPANDED}
  MenuItem := NoMainMenuItem;
{$ELSE}
  GetMainMenuItemUnderCursor := NoMainMenuItem;
{$ENDIF}
  for ItemIndex := 0 to MAP.MapToolPointer do
    if (DATEN.ModeBarGeometry.Bounds[ItemIndex].Left <= MAP.PointerInput.MouseX) and
      (DATEN.ModeBarGeometry.Bounds[ItemIndex].Right >= MAP.PointerInput.MouseX) then
    begin
{$IFDEF EXPANDED}
      MenuItem := ItemIndex;
{$ELSE}
      GetMainMenuItemUnderCursor := ItemIndex;
{$ENDIF}
{$IFDEF WIN32}
      Break;
{$ELSE}
      ItemIndex := MAP.MapToolPointer;
{$ENDIF}
    end;
{$IFDEF EXPANDED}
  if (DATEN.ScenarioIndex = DATEN.ScenarioBedAndBreakfast) and (MenuItem = 10) then
    MenuItem := NoMainMenuItem;
  GetMainMenuItemUnderCursor := MenuItem;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0003369f }
{ ADDRESS: ERWEITERT 0x0003369f }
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

{ ADDRESS: ENGLISH 0x000336b8 }
{ ADDRESS: ERWEITERT 0x000336b8 }
{ ADDRESS: MAIN 0x000339b3 }
procedure UpdateHoveredMapTile;
begin
  ReadCursorMapCell(MAP.HoveredTileX);
end;

{$F-}
{ ADDRESS: ENGLISH 0x000336c7 }
{ ADDRESS: ERWEITERT 0x000336c7 }
{ ADDRESS: MAIN 0x000339c2 }
procedure ScreenPointToMapCell(Y, X: Integer; var OutputPoint);
var
  Column, YOffset, TileTop, PixelY, PixelX, NextParity, Parity, MouseY: Integer;
  WorldX, WorldY, CornerHeight, SlopeVariant, HeightPixels: Integer;
{$IFDEF PLUS}
  AtlasX, AtlasY: Integer;
{$ENDIF}
  Found: Boolean;
  ResultPoint: GFX.TSignedMapPoint absolute OutputPoint;
begin
  X := X - TControl(MAP.MainScreenFormPtr).Left - SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Left;
  X := GFX.MaxInt32(0, X);
  X := GFX.MinInt32(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Width{$IFDEF PLUS} - 1{$ENDIF}, X);
  Y := Y - TControl(MAP.MainScreenFormPtr).Top - SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Top;
  Y := GFX.MaxInt32(0, Y);
  Y := GFX.MinInt32(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Height{$IFDEF PLUS} - 1{$ENDIF}, Y);
{$IFDEF PLUS}
  X := X div MapScale;
  Y := Y div MapScale;
{$ENDIF}
  Column := X div 32;
{$IFDEF PLUS}
  if not MAPRENDER.AtlasesReady then GFX.CacheBitmapCanvasHandles;
{$ELSE}
  GFX.CacheBitmapCanvasHandles;
{$ENDIF}
  MouseY := Y;
  Parity := (Column mod 2 + Integer(MAP.ViewportParityBias)) mod 2;
  Found := False;
  YOffset := -16;
{$IFDEF PLUS}
  DARSTELL.HDColumnOrigin(Column, Parity, WorldX, WorldY);
{$ELSE}
  WorldX := MAP.PViewportColumnOffsets(MAP.ColumnTileXOffsetsPtr)^[DATEN.MapFacing, Parity, Column] +
    MAP.ViewportOriginXSigned +
    MAP.PViewportRowOffsets(MAP.RowTileXOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
  WorldY := MAP.PViewportColumnOffsets(MAP.ColumnTileYOffsetsPtr)^[DATEN.MapFacing, Parity, Column] +
    MAP.ViewportOriginYSigned +
    MAP.PViewportRowOffsets(MAP.RowTileYOffsetsPtr)^[DATEN.MapFacing, Parity, 0];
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
      SlopeVariant := MAP.FlatTerrainSlopeKind;
    end;
    HeightPixels := 9 * CornerHeight + DATEN.TerrainSlopeHeights.Values[SlopeVariant];
    TileTop := YOffset - HeightPixels;
    if TileTop > MouseY then
    begin
      Found := True;
      YOffset := YOffset - 16;
      NextParity := 1 - NextParity;
      WorldX := WorldX - MAP.PViewportSteps(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
      WorldY := WorldY - MAP.PViewportSteps(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
      if (WorldX >= 0) and (WorldY >= 0) and (WorldX <= MAP.LastMapTileIndex) and (WorldY <= MAP.LastMapTileIndex) then
      begin
        CornerHeight := DARSTELL.GetViewCornerHeight(WorldX, WorldY);
        SlopeVariant := DARSTELL.PSlopeRotationRows(MAP.SlopeRotationTablePtr)^[DATEN.MapFacing,
          MAP.TerrainSlopeKindMap^[WorldX, WorldY]];
      end
      else
      begin
        CornerHeight := 0;
        SlopeVariant := MAP.FlatTerrainSlopeKind;
      end;
      HeightPixels := 9 * CornerHeight + DATEN.TerrainSlopeHeights.Values[SlopeVariant];
      TileTop := YOffset - HeightPixels;
      PixelY := MouseY - TileTop;
      PixelX := X mod 32 + NextParity * 32;
{$IFDEF PLUS}
      AtlasX := DARSTELL.PGroundSpritePositions(MAP.GraphicResources.GraphicPositionsPtr)^[SlopeVariant].ImageX +
        PixelX;
      AtlasY := DARSTELL.PGroundSpritePositions(MAP.GraphicResources.GraphicPositionsPtr)^[SlopeVariant].ImageY +
        PixelY;
      if (MAPRENDER.AtlasesReady and (MAPRENDER.ReadGroundAtlasPixel(AtlasX, AtlasY) = 0)) or
        ((not MAPRENDER.AtlasesReady) and (WinProcs.GetPixel(MAP.GroundAtlasDC, AtlasX, AtlasY) = 0)) then
{$ELSE}
      if WinProcs.GetPixel(MAP.GroundAtlasDC,
        DARSTELL.PGroundSpritePositions(MAP.GraphicResources.GraphicPositionsPtr)^[SlopeVariant].ImageX + PixelX,
        DARSTELL.PGroundSpritePositions(MAP.GraphicResources.GraphicPositionsPtr)^[SlopeVariant].ImageY + PixelY) = 0 then
{$ENDIF}
      begin
        ResultPoint.X := WorldX - MAP.PViewportSteps(MAP.RowStepXTablePtr)^[DATEN.MapFacing, 1 - NextParity];
        ResultPoint.Y := WorldY - MAP.PViewportSteps(MAP.RowStepYTablePtr)^[DATEN.MapFacing, 1 - NextParity];
      end
      else
      begin
        ResultPoint.X := WorldX;
        ResultPoint.Y := WorldY;
      end;
    end;
    YOffset := YOffset + 16;
    WorldX := WorldX + MAP.PViewportSteps(MAP.RowStepXTablePtr)^[DATEN.MapFacing, NextParity];
    WorldY := WorldY + MAP.PViewportSteps(MAP.RowStepYTablePtr)^[DATEN.MapFacing, NextParity];
    NextParity := 1 - NextParity;
  until Found;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00033a92 }
{ ADDRESS: ERWEITERT 0x00033a92 }
{ ADDRESS: MAIN 0x00033d8d }
procedure ReadCursorMapCell(var OutputPoint);
var
  CursorPos: TPoint;
begin
  WinProcs.GetCursorPos(CursorPos);
  ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
end;

{ ADDRESS: ENGLISH 0x00033ab2 }
{ ADDRESS: ERWEITERT 0x00033ab2 }
{ ADDRESS: MAIN 0x00033dad }
procedure ReadCursorMapCellAbovePointer(var OutputPoint);
var
  CursorPos: TPoint;
begin
  WinProcs.GetCursorPos(CursorPos);
  CursorPos.Y := CursorPos.Y - 16{$IFDEF PLUS} * MapScale{$ENDIF};
  ScreenPointToMapCell(CursorPos.Y, CursorPos.X, OutputPoint);
end;

{ ADDRESS: ENGLISH 0x00033adb }
{ ADDRESS: ERWEITERT 0x00033adb }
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

{ ADDRESS: ENGLISH 0x00033b4b }
{ ADDRESS: ERWEITERT 0x00033b4b }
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
