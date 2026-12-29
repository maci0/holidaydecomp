unit DARSTELL;
{ Pascal reconstruction of German code segment 10 (16036 bytes).
  Role: isometric map rendering, viewport scrolling and mode-bar buttons; tables from darstell.dat.
  Stock Printers code follows it in the native segment.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}

interface

uses WinTypes, ExtCtrls, Graphics, Classes, SysUtils, UIBASE;

const
  { DrawInactiveModeButtons index that draws the whole mode bar inactive. }
  AllModeButtons = 23;
  RenderTileHalfWidths: array[0..1] of SmallInt = (32, 30);
  FourColumnFrameRotations: array[0..3, 0..3] of Byte = (
    (0, 1, 2, 3),
    (1, 0, 3, 2),
    (0, 1, 2, 3),
    (1, 0, 3, 2));
  SixColumnFrameRotations: array[0..3, 0..5] of Byte = (
    (0, 1, 2, 3, 4, 5),
    (1, 2, 3, 0, 5, 4),
    (2, 3, 0, 1, 4, 5),
    (3, 0, 1, 2, 5, 4));

{$IFDEF PLUS}
type
  TMapChange = record
    Left, Top, Width, Height: SmallInt; { tiles, some of them perhaps over the edge }
  end;

var
  HDMapWidth, HDMapHeight, HDColumnInset, HDRowInset, HDLastColumn: Integer;
  MapRedrawn: Boolean; { the window may show an older map; FRAMES repaints it and clears this }
  { Where the map last changed for a player to see: the change with number N is at N mod (High(MapChanges) + 1).
    Each asks for a redraw, and a rating that comes with another mark for one of the overview. }
  MapChanges: array[0..63] of TMapChange;
  MapChangeCount: Integer;
procedure NoteMapChange(TileX, TileY, TileWidth, TileHeight: Integer);
{ Between these two, RedrawMapRect only notes its columns. The second draws each noted column once. }
procedure HoldMapColumns;
procedure DrawHeldMapColumns;
{ RedrawMapRect for a tile with a new structure, variant or ground at the same height. While the columns are held,
  only the rows that its old or its new picture reaches are drawn. }
procedure RedrawMapTile(TileX, TileY: Integer; OldKind, OldVariant: Byte);
procedure HDColumnOrigin(Column, Parity: Integer; var X, Y: Integer);
procedure RefreshMapAtlasHandles;
{$ENDIF}

procedure DrawActiveModeButton(ButtonIndex: ShortInt);
procedure DrawInactiveModeButtons(ButtonIndex: ShortInt);
procedure ScrollMapView(X, Y: Integer);
function GetViewCornerHeight(X, Y: Integer): Byte;
function RotateTileKindAndFrame(var TileKind: Byte; Frame: Byte): Byte;
procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);
function IsMapTileVisible(TileX, TileY: Integer): Boolean;
procedure RedrawMapBetweenPoints(FirstX, FirstY, LastX, LastY: Integer);
procedure RedrawBottomMapRows(RowCount: Integer);
procedure RedrawTopMapRows(RowCount: Integer);
procedure RedrawMapColumnRange(FirstColumn, LastColumn: Integer);
procedure RenderFullMapView;
procedure LoadRenderTablesFromFile;
procedure AllocateAndLoadRenderTables;
procedure FreeRenderTables;
procedure WriteRenderState(var StateFile: file);
procedure ReadRenderState(var StateFile: file);

implementation

uses WinProcs, {$IFDEF PLUS}FRAMES, MAPRENDER, PLUSVIEW, {$ENDIF}SCHIRM, DATEN, GFX, KOMPASS, START, MAP;

const
  LastViewportColumn = 19;
  LastRotationIndex = 3;

{$IFDEF PLUS}
const
  WholeColumn = -1;
  EndOfColumn = MaxInt div 2;
  ReachBelow = 48; { no picture reaches farther below the place of its tile, }
  ReachAbove = 15 * 16; { and none farther above }
  RatingMarkCount = 11;
  OwnerMarkCount = 8;

var
  HoldingColumns: Boolean;
  { The rows of pixels to draw; none if Bottom is 0. }
  HeldColumns: array[0..1023] of record Top, Bottom: SmallInt; end;
  TileReach: Integer = WholeColumn; { how many pixels above its place the tile to redraw reaches }
  BandTop: Integer; { the rows that RenderMapColumns draws }
  BandBottom: Integer = EndOfColumn;

procedure NoteMapChange(TileX, TileY, TileWidth, TileHeight: Integer);
begin
  with MapChanges[MapChangeCount and High(MapChanges)] do
  begin
    Left := TileX;
    Top := TileY;
    Width := TileWidth;
    Height := TileHeight;
  end;
  Inc(MapChangeCount);
end;

{ Every two columns repeat the native parity pattern one tile farther along each axis. }
procedure HDColumnOrigin(Column, Parity: Integer; var X, Y: Integer);
  function Offset(Columns: MAP.PViewportColumnOffsets; Steps: MAP.PViewportSteps): Integer;
  begin
    Offset := Columns^[MapFacing, Parity, Column mod 2] +
      ((Column - Column mod 2 - HDColumnInset) div 2) *
      (Columns^[MapFacing, Parity, 2] - Columns^[MapFacing, Parity, 0]) -
      (HDRowInset div 2) * (Steps^[MapFacing, 0] + Steps^[MapFacing, 1]);
  end;
begin
  X := ViewportOriginXSigned + Offset(ColumnTileXOffsetsPtr, RowStepXTablePtr);
  Y := ViewportOriginYSigned + Offset(ColumnTileYOffsetsPtr, RowStepYTablePtr);
end;

procedure LoadMapArt;
var
  Directory: string;
  procedure Load(Kind: TMapAtlasKind; Original: Graphics.TBitmap; NativeDC: HDC; Name: string);
  begin
    if MapScale = 2 then
      LoadMapAtlas(Kind, Original, Directory + Name);
    MAPRENDER.RegisterAtlas(Kind, Original, MapAtlasBitmap(Kind), NativeDC);
  end;
begin
  GFX.CacheBitmapCanvasHandles;
  Directory := Copy(MAP.BitmapDirectory, 1, Length(MAP.BitmapDirectory) - 1) + '2\';
  Load(GroundMapAtlas, MAP.SharedBitmapSlots.GroundAtlasBitmap, MAP.GroundAtlasDC, 'GFXGROUN.BMP');
  Load(PalmMapAtlas, MAP.SharedBitmapSlots.PalmAtlasBitmap, MAP.PalmAtlasDC, 'GFXPALM2.BMP');
  Load(House1MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas1Bitmap, MAP.HouseAtlasDC, 'GFXHAUS1.BMP');
  Load(House5MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas5Bitmap,
    MAP.BitmapCanvases.Building5Canvas, 'GFXHAUS5.BMP');
  Load(House6MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas6Bitmap,
    MAP.BitmapCanvases.Building6Canvas, 'GFXHAUS6.BMP');
  Load(House9MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas9Bitmap,
    MAP.BitmapCanvases.Building9Canvas, 'GFXHAUS9.BMP');
  Load(GroundAnimationMapAtlas, MAP.AdditionalBitmapSlots.GroundAnimationBitmap,
    MAP.BitmapCanvases.GroundAnimationCanvas, 'GROUNDAN.BMP');
  Load(GroundAnimation2MapAtlas, MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap,
    MAP.BitmapCanvases.GroundAnimation2Canvas, 'GRANIM2.BMP');
  Load(AutoMapAtlas, MAP.AdditionalBitmapSlots.AutoBitmap, MAP.BitmapCanvases.AutoCanvas, 'AUTO.BMP');
  Load(FlightMapAtlas, MAP.SharedBitmapSlots.AircraftAtlasBitmap,
    MAP.BitmapCanvases.FlightCanvas, 'GFXFLUG.BMP');
end;

procedure RefreshMapAtlasHandles;
  procedure Bind(Kind: TMapAtlasKind; SourceDC: HDC);
  begin
    if MapScale = 2 then BindMapAtlasHandle(Kind, SourceDC);
    MAPRENDER.UpdateAtlasDC(Kind, SourceDC);
  end;
begin
  Bind(GroundMapAtlas, MAP.GroundAtlasDC);
  Bind(PalmMapAtlas, MAP.PalmAtlasDC);
  Bind(House1MapAtlas, MAP.HouseAtlasDC);
  Bind(House5MapAtlas, MAP.BitmapCanvases.Building5Canvas);
  Bind(House6MapAtlas, MAP.BitmapCanvases.Building6Canvas);
  Bind(House9MapAtlas, MAP.BitmapCanvases.Building9Canvas);
  Bind(GroundAnimationMapAtlas, MAP.BitmapCanvases.GroundAnimationCanvas);
  Bind(GroundAnimation2MapAtlas, MAP.BitmapCanvases.GroundAnimation2Canvas);
  Bind(AutoMapAtlas, MAP.BitmapCanvases.AutoCanvas);
  Bind(FlightMapAtlas, MAP.BitmapCanvases.FlightCanvas);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000a0002 }
{ ADDRESS: ERWEITERT 0x000a0002 }
{ ADDRESS: MAIN 0x000a0002 }
procedure DrawActiveModeButton(ButtonIndex: ShortInt);
begin
  MAP.ModeButtonCanvasHandle := MAP.SharedBitmapSlots.ButtonBitmap.Canvas.Handle;
  MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Canvas.Handle;
  WinProcs.BitBlt(MAP.MainMapCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, 25, 25,
    MAP.ModeButtonCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x000a0074 }
{ ADDRESS: ERWEITERT 0x000a0074 }
{ ADDRESS: MAIN 0x000a0074 }
procedure DrawInactiveModeButtons(ButtonIndex: ShortInt);
begin
  if ButtonIndex = AllModeButtons then
  begin
    MAP.ModeButtonCanvasHandle := MAP.SharedBitmapSlots.DisabledButtonBitmap.Canvas.Handle;
    MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, 0, 0, 640, 25, MAP.ModeButtonCanvasHandle, 0, 0, SRCCOPY);
  end
  else
  begin
    MAP.ModeButtonCanvasHandle := MAP.SharedBitmapSlots.DisabledButtonBitmap.Canvas.Handle;
    MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, 25, 25,
      MAP.ModeButtonCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, SRCCOPY);
  end;
end;

{ ADDRESS: ENGLISH 0x000a0144 }
{ ADDRESS: ERWEITERT 0x000a0144 }
{ ADDRESS: MAIN 0x000a0144 }
procedure ScrollMapView(X, Y: Integer);
var
  MainMapWindow: SCHIRM.THauptschirm absolute MainScreenFormPtr;
{$IFDEF PLUS}
  Across, Down, Pixels: Integer;
{$ENDIF}
begin
{$IFDEF PLUS}
  case MapFacing of
    0: begin Across := X; Down := Y; end;
    1: begin Across := Y; Down := -X; end;
    2: begin Across := -X; Down := -Y; end;
    3: begin Across := -Y; Down := X; end;
  end;
  if MapOrientationSetFlag <> 0 then
  begin
    MapOrientationSetFlag := 0;
    RenderFullMapView;
  end
  else if (Down <> 0) or Odd(Across) or (Abs(Across) >= HDLastColumn) then
    RenderFullMapView
  else if Across <> 0 then
  begin
    { Even shifts preserve the alternating column origins and the actor-free backing bitmap. }
    if MAPRENDER.MapReady then MainMapCanvasHandle := MAPRENDER.BackingDC
    else MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
    Pixels := Abs(Across) * 32;
    if Across > 0 then
    begin
      MapSurfaceBlt(MainMapCanvasHandle, 0, 0, HDMapWidth - Pixels, HDMapHeight,
        MainMapCanvasHandle, Pixels, 0, SRCCOPY);
      RedrawMapColumnRange(HDLastColumn - Across - HDColumnInset, HDLastColumn - HDColumnInset);
    end
    else
    begin
      MapSurfaceBlt(MainMapCanvasHandle, Pixels, 0, HDMapWidth - Pixels, HDMapHeight,
        MainMapCanvasHandle, 0, 0, SRCCOPY);
      RedrawMapColumnRange(-HDColumnInset, -Across - 1 - HDColumnInset);
    end;
  end;
{$ELSE}
  if DATEN.MapOrientationSetFlag <> 0 then
  begin
    DATEN.MapOrientationSetFlag := 0;
    RenderFullMapView;
  end
  else
    case MapFacing of
      0:
        if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if X > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, DATEN.MapImageWidthWord - X * 32,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, X * 32, 0, SRCCOPY);
            RedrawMapColumnRange(21 - X - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, X * (-32), 0, X * 32 + DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, -X - 1);
          end;
        end
        else if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if Y > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord - Y * 16, MainMapCanvasHandle, 0, Y * 16, SRCCOPY);
            RedrawBottomMapRows(Y + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, Y * (-16), DATEN.MapImageWidthWord,
              Y * 16 + DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(-Y);
          end;
        end
        else
          RenderFullMapView;
      1:
        if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if Y > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, DATEN.MapImageWidthWord - Y * 32,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, Y * 32, 0, SRCCOPY);
            RedrawMapColumnRange(21 - Y - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, Y * (-32), 0, Y * 32 + DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, -Y - 1);
          end;
        end
        else if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if X < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, DATEN.MapImageWidthWord,
              X * 16 + DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, X * (-16), SRCCOPY);
            RedrawBottomMapRows(-X + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, X * 16, DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord - X * 16, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(X);
          end;
        end
        else
          RenderFullMapView;
      2:
        if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if X < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, X * 32 + DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, X * (-32), 0, SRCCOPY);
            RedrawMapColumnRange(X + 21 - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, X * 32, 0, DATEN.MapImageWidthWord - X * 32,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, X - 1);
          end;
        end
        else if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if Y < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, DATEN.MapImageWidthWord,
              Y * 16 + DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, Y * (-16), SRCCOPY);
            RedrawBottomMapRows(-Y + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, Y * 16, DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord - Y * 16, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(Y);
          end;
        end
        else
          RenderFullMapView;
      3:
        if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if Y < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Y * 32 + DATEN.MapImageWidthWord,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, Y * (-32), 0, SRCCOPY);
            RedrawMapColumnRange(Y + 21 - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, Y * 32, 0, DATEN.MapImageWidthWord - Y * 32,
              DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, Y - 1);
          end;
        end
        else if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if X > 0 then
            RenderFullMapView
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, X * (-16), DATEN.MapImageWidthWord,
              X * 16 + DATEN.MapImageHeightWord, MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(-X);
          end;
        end
        else
          RenderFullMapView;
    end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000a075e }
{ ADDRESS: ERWEITERT 0x000a075e }
{ ADDRESS: MAIN 0x000a075e }
function GetViewCornerHeight(X, Y: Integer): Byte;
begin
  case Byte(DATEN.MapFacing) of
    0: GetViewCornerHeight := TerrainHeightMap^[X, Y];
    1:
      if X >= 1 then
        GetViewCornerHeight := TerrainHeightMap^[X - 1, Y]
      else
        GetViewCornerHeight := 0;
    2:
      if (X >= 1) and (Y >= 1) then
        GetViewCornerHeight := TerrainHeightMap^[X - 1, Y - 1]
      else
        GetViewCornerHeight := 0;
    3:
      if Y >= 1 then
        GetViewCornerHeight := TerrainHeightMap^[X, Y - 1]
      else
        GetViewCornerHeight := 0;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x000a0811 }
{ ADDRESS: ERWEITERT 0x000a0811 }
{ ADDRESS: MAIN 0x000a0811 }
function RotateTileFrameIndex(Width, Height, Frame: Byte): Byte;
var
  RotatedFrame: Word;
begin
  case MapFacing of
    0: RotatedFrame := Frame;
    1: RotatedFrame := (Frame div Width) + Height * ((Width - 1) - (Frame mod Width));
    2: RotatedFrame := Width * Height - 1 - Frame;
    3: RotatedFrame := (Height - 1) - (Frame div Width) + Height * (Frame mod Width);
  end;
  RotateTileFrameIndex := RotatedFrame;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000a0997 }
{ ADDRESS: ERWEITERT 0x000a0997 }
{ ADDRESS: MAIN 0x000a0997 }
function RotateTileKindAndFrame(var TileKind: Byte; Frame: Byte): Byte;
begin
  case TileKind of
    MAP.RiverBridgeTileKind: RotateTileKindAndFrame := FourColumnFrameRotations[MapFacing, Frame];
    MAP.BridgeSpanTileKind: RotateTileKindAndFrame := SixColumnFrameRotations[MapFacing, Frame];
    MAP.CampingSiteTileKind, MAP.KioskTileKind, MAP.PalmTreeTileKind, MAP.ConstructionSiteTileKind,
      MAP.TouristTileKind: RotateTileKindAndFrame := Frame;
  else
    RotateTileKindAndFrame :=
      RotateTileFrameIndex(TileRenderDefinitionsPtr^[TileKind].FootprintWidth,
        TileRenderDefinitionsPtr^[TileKind].FootprintHeight,
        Frame mod TileRenderDefinitionsPtr^[TileKind].FramePeriod);
    case MapFacing of
      1, 3: TileKind := TileRenderDefinitionsPtr^[TileKind].QuarterTurnKindByte;
    end;
    case MapFacing of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      2, 1:
        case TileKind of
          40: TileKind := 81;
          44: TileKind := 83;
          48: TileKind := 85;
        end;
    end;
    case MapFacing of
      2, 3:
        case TileKind of
          41: TileKind := 82;
          45: TileKind := 84;
          49: TileKind := 86;
        end;
    end;
    case MapFacing of
      2:
        case TileKind of
          88: TileKind := 90;
          89: TileKind := 91;
          90: TileKind := 88;
          91: TileKind := 89;
          92: TileKind := 94;
          93: TileKind := 95;
          94: TileKind := 92;
          95: TileKind := 93;
          96: TileKind := 98;
          97: TileKind := 99;
          98: TileKind := 96;
          99: TileKind := 97;
          100: TileKind := 102;
          101: TileKind := 103;
          102: TileKind := 100;
          103: TileKind := 101;
          104: TileKind := 106;
          105: TileKind := 107;
          106: TileKind := 104;
          107: TileKind := 105;
          113: TileKind := 115;
          114: TileKind := 116;
          115: TileKind := 113;
          116: TileKind := 114;
          117: TileKind := 119;
          118: TileKind := 120;
          119: TileKind := 117;
          120: TileKind := 118;
        end;
      3:
        case TileKind of
          88: TileKind := 91;
          89: TileKind := 88;
          90: TileKind := 89;
          91: TileKind := 90;
          92: TileKind := 95;
          93: TileKind := 92;
          94: TileKind := 93;
          95: TileKind := 94;
          96: TileKind := 99;
          97: TileKind := 96;
          98: TileKind := 97;
          99: TileKind := 98;
          100: TileKind := 103;
          101: TileKind := 100;
          102: TileKind := 101;
          103: TileKind := 102;
          104: TileKind := 107;
          105: TileKind := 104;
          106: TileKind := 105;
          107: TileKind := 106;
          113: TileKind := 116;
          114: TileKind := 113;
          115: TileKind := 114;
          116: TileKind := 115;
          117: TileKind := 120;
          118: TileKind := 117;
          119: TileKind := 118;
          120: TileKind := 119;
        end;
      1:
        case TileKind of
          88: TileKind := 89;
          89: TileKind := 90;
          90: TileKind := 91;
          91: TileKind := 88;
          92: TileKind := 93;
          93: TileKind := 94;
          94: TileKind := 95;
          95: TileKind := 92;
          96: TileKind := 97;
          97: TileKind := 98;
          98: TileKind := 99;
          99: TileKind := 96;
          100: TileKind := 101;
          101: TileKind := 102;
          102: TileKind := 103;
          103: TileKind := 100;
          104: TileKind := 105;
          105: TileKind := 106;
          106: TileKind := 107;
          107: TileKind := 104;
          113: TileKind := 114;
          114: TileKind := 115;
          115: TileKind := 116;
          116: TileKind := 113;
          117: TileKind := 118;
          118: TileKind := 119;
          119: TileKind := 120;
          120: TileKind := 117;
        end;
    end;
  end;
end;

{$IFDEF PLUS}
procedure BitBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer; RasterOp: LongInt);
begin
  PLUSVIEW.MapSpriteBlt(DestDC, X, Y, W, H, SourceDC, SourceX, SourceY, RasterOp);
end;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x000a0e68 }
{ ADDRESS: ERWEITERT 0x000a0e68 }
{ ADDRESS: MAIN 0x000a0e68 }
procedure RenderMapColumns(First, Last, Shift: Integer);
type
  TMapColumnRenderState = packed record
    SlopeRotations: PSlopeRotationRows;
    RiverRotations: PRiverRotations;
    RoadRotations: PRoadRotations;
    RowStepX, RowStepY: MAP.PViewportSteps;
    ColumnOffsetX: MAP.PViewportColumnOffsets;
    RowOffsetX: MAP.PViewportRowOffsets;
    ColumnOffsetY: MAP.PViewportColumnOffsets;
    RowOffsetY: MAP.PViewportRowOffsets;
    SpanWidth, HalfWidth: Word;
    ObjectElevation: Integer;
    RowParity: Word;
    ColumnParity, ExtraRowIndex, ColumnIndex: Integer;
    ScreenX: Word;
    ScreenY, DestinationY, LimitY, WorldX, WorldY: Integer;
    GroundMaskPending: Boolean;
    TerrainElevation, SlopeKind, GroundKind, StructureKind, TileVariant: Byte;
    RatingMarks: UIBASE.PRatingMarkRectangleWords;
    OwnerMarks: UIBASE.POwnerMarkRectangleWords;
  end;
const
  GroundSpriteSizeCheck = 1 div Ord(SizeOf(TGroundSpritePositions) = SizeOf(MAP.TGroundPositionTable));
  RoadSpriteSizeCheck = 1 div Ord(SizeOf(TRoadSpritePositions) = SizeOf(MAP.TRoadPositionTable));
  RiverSpriteSizeCheck = 1 div Ord(SizeOf(TRiverSpritePositions) = SizeOf(MAP.TRiverPositionTable));
var
  StartRow: Integer;
{$IFDEF WIN32}
  ColumnIndex, ExtraRowIndex: Integer;
{$ENDIF}
  Color, RatingBand: Byte;
  ObjectIndex, GroundIndex: Integer;
  AllowGround, HasObject: Boolean;
  State: TMapColumnRenderState {$IFNDEF WIN32}absolute SlopeRotationTablePtr{$ENDIF};
  MainMapWindow: SCHIRM.THauptschirm absolute MainScreenFormPtr;
begin
{$IFDEF WIN32}
  { Win32 globals need not occupy consecutive addresses. }
  FillChar(State, SizeOf(State), 0);
  State.SlopeRotations := SlopeRotationTablePtr;
  State.RiverRotations := RotatedRiverTilesPtr;
  State.RoadRotations := RotatedRoadTilesPtr;
  State.RowStepX := RowStepXTablePtr;
  State.RowStepY := RowStepYTablePtr;
  State.ColumnOffsetX := ColumnTileXOffsetsPtr;
  State.RowOffsetX := RowTileXOffsetsPtr;
  State.ColumnOffsetY := ColumnTileYOffsetsPtr;
  State.RowOffsetY := RowTileYOffsetsPtr;
  State.RatingMarks := RenderRatingMarkRectsPtr;
  State.OwnerMarks := RenderOwnerMarkRectsPtr;
{$ENDIF}
  DATEN.ActorUpdateFlags.ActorFrameEnabled := 0;
{$IFDEF PLUS}
  if not MAPRENDER.AtlasesReady then
  begin
    CacheBitmapCanvasHandles;
    RefreshMapAtlasHandles;
  end;
  MapRedrawn := True;
  FRAMES.DrawSoon;
  if MAPRENDER.MapReady then MainMapCanvasHandle := MAPRENDER.BackingDC
  else MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
{$ELSE}
  CacheBitmapCanvasHandles;
  MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
{$ENDIF}
  if Shift < 0 then
    State.LimitY := (-Shift) * 16
  else
{$IFDEF PLUS}
    State.LimitY := HDMapHeight;
{$ELSE}
    State.LimitY := DATEN.MapImageHeightWord;
{$ENDIF}
  if Shift > 0 then
    StartRow := 26 - Shift
  else
    StartRow := 0;
  State.ScreenX := First * 32;
  State.ColumnParity := ((First mod 2) + Integer(ViewportParityBias)) mod 2;
{$IFDEF PLUS}
  MapSurfaceBlt(MainMapCanvasHandle, State.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
    State.LimitY - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS);
{$ELSE}
  if Shift < 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, State.ScreenX, 0, (Last + 1 - First) * 32, (-Shift) * 16,
      MainMapCanvasHandle, 0, 0, BLACKNESS)
  else if Shift > 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, State.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
      DATEN.MapImageHeightWord - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS)
  else
    WinProcs.BitBlt(MainMapCanvasHandle, State.ScreenX, 0, (Last + 1 - First) * 32, DATEN.MapImageHeightWord,
      MainMapCanvasHandle, 0, 0, BLACKNESS);
{$ENDIF}
  for {$IFDEF WIN32}ColumnIndex{$ELSE}State.ColumnIndex{$ENDIF} := First to Last do
  begin
{$IFDEF WIN32}
    State.ColumnIndex := ColumnIndex;
{$ENDIF}
    State.ScreenY := StartRow * 16 + (-16);
{$IFDEF PLUS}
    HDColumnOrigin(State.ColumnIndex, State.ColumnParity, State.WorldX, State.WorldY);
{$ELSE}
    State.WorldX := State.ColumnOffsetX^[MapFacing, State.ColumnParity, State.ColumnIndex] + ViewportOriginXSigned +
      State.RowOffsetX^[MapFacing, State.ColumnParity, StartRow];
    State.WorldY := State.ColumnOffsetY^[MapFacing, State.ColumnParity, State.ColumnIndex] + ViewportOriginYSigned +
      State.RowOffsetY^[MapFacing, State.ColumnParity, StartRow];
{$ENDIF}
    State.RowParity := (1 - State.ColumnParity + StartRow) mod 2;
    State.GroundMaskPending := False;
{$IFDEF PLUS}
    while State.ScreenY + 2 * ReachBelow <= BandTop do
    begin
      State.ScreenY := State.ScreenY + 16;
      State.WorldX := State.WorldX + State.RowStepX^[MapFacing, State.RowParity];
      State.WorldY := State.WorldY + State.RowStepY^[MapFacing, State.RowParity];
      State.RowParity := 1 - State.RowParity;
    end;
{$ENDIF}
    repeat
      RenderedTilePainted := 0;
      if (State.WorldX >= 0) and (State.WorldY >= 0) and (State.WorldX <= MAP.LastMapTileIndex) and
        (State.WorldY <= MAP.LastMapTileIndex) then
      begin
        State.TerrainElevation := GetViewCornerHeight(State.WorldX, State.WorldY);
        State.SlopeKind := State.SlopeRotations^[MapFacing, TerrainSlopeKindMap^[State.WorldX, State.WorldY]];
        State.GroundKind := TerrainBaseKindMap^[State.WorldX, State.WorldY];
        State.StructureKind := StructureTileKindMap^[State.WorldX, State.WorldY];
        State.TileVariant := TileVisualVariantMap^[State.WorldX, State.WorldY];
        if DATEN.StormSurgeActive <> 0 then
          case GetMinCellHeight(State.WorldX, State.WorldY) of
            0:
              begin
                if State.GroundKind >= FirstRiverBridgeTerrainKind then State.GroundKind := WaterTerrainKind;
                State.TerrainElevation := 1;
                case State.SlopeKind of
                  8, 9, 11: State.SlopeKind := State.SlopeKind - 4;
                  10:
                    begin
                      State.SlopeKind := 6;
                      Inc(State.TerrainElevation);
                    end;
                else
                  State.SlopeKind := FlatTerrainSlopeKind;
                end;
                if State.StructureKind <> PalmTreeTileKind then
                begin
                  State.TileVariant := 0;
                  State.StructureKind := EmptyStructureTileKind;
                end
                else
                  State.TileVariant :=
                    Integer(State.TileVariant) mod TileRenderDefinitionsPtr^[State.StructureKind].FramePeriod;
              end;
            1:
              begin
                case State.GroundKind of
                  71: State.GroundKind := 83;
                  74: State.GroundKind := 84;
                  77: State.GroundKind := 85;
                  80: State.GroundKind := 86;
                else
                  State.GroundKind := WaterTerrainKind;
                end;
                if State.StructureKind <> PalmTreeTileKind then
                begin
                  State.TileVariant := 0;
                  State.StructureKind := EmptyStructureTileKind;
                end
                else
                  State.TileVariant :=
                    Integer(State.TileVariant) mod TileRenderDefinitionsPtr^[State.StructureKind].FramePeriod;
              end;
          end;
{$IFDEF PLUS}
        if (State.GroundKind >= FirstBridgeSpanTerrainKind) and (State.GroundKind <= LastBridgeSpanTerrainKind) then
          State.GroundKind := WaterTerrainKind;
{$ENDIF}
        if State.StructureKind = EmptyStructureTileKind then
        begin
          AllowGround := True;
          HasObject := False;
        end
        else
        begin
          HasObject := True;
          ObjectIndex :=
            TileRenderDefinitionsPtr^[State.StructureKind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(State.StructureKind, State.TileVariant)) mod
            TileRenderDefinitionsPtr^[State.StructureKind].FramePeriod;
          if BuildingPositionsPtr^[ObjectIndex].Ground = 1 then
            AllowGround := True
          else
            AllowGround := False;
        end;
        if AllowGround then
          if State.GroundKind >= FirstRoadTerrainKind then
          begin
            if State.GroundKind < FirstRiverBridgeTerrainKind then
            begin
              { The "+ 0" is kept: dropping it changes the generated code. }
              SpriteDescriptorIndex := State.RoadRotations^[MapFacing, State.GroundKind - FirstRoadTerrainKind + 0];
              State.DestinationY := State.ScreenY - Integer(State.TerrainElevation) * 9 -
                DATEN.TerrainSlopeHeights[State.SlopeKind];
              if State.DestinationY <= State.LimitY then
              begin
                if State.GroundMaskPending {$IFDEF PLUS}or FixTerrainMasks{$ENDIF} then
                begin
                  BitBlt
                    (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                    MinInt32(State.LimitY - State.DestinationY,
                      TerrainPositionTables.RoadPositionsPtr^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                    TerrainPositionTables.RoadPositionsPtr^[SpriteDescriptorIndex].MaskX +
                      Integer(State.RowParity) * 32,
                    TerrainPositionTables.RoadPositionsPtr^[SpriteDescriptorIndex].MaskY, SRCAND);
                  State.GroundMaskPending := False;
                end;
                BitBlt
                  (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                  MinInt32(State.LimitY - State.DestinationY,
                    TerrainPositionTables.RoadPositionsPtr^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                  TerrainPositionTables.RoadPositionsPtr^[SpriteDescriptorIndex].ImageX +
                    Integer(State.RowParity) * 32,
                  TerrainPositionTables.RoadPositionsPtr^[SpriteDescriptorIndex].ImageY,
                  SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end
            else if State.GroundKind <= LastRiverTerrainKind then
            begin
              SpriteDescriptorIndex := State.RiverRotations^[MapFacing, State.GroundKind - FirstRiverBridgeTerrainKind];
              State.DestinationY := State.ScreenY - Integer(State.TerrainElevation) * 9 -
                DATEN.TerrainSlopeHeights[State.SlopeKind];
              if State.DestinationY <= State.LimitY then
              begin
                if State.GroundMaskPending {$IFDEF PLUS}or FixTerrainMasks{$ENDIF} then
                begin
                  BitBlt
                    (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                    MinInt32(State.LimitY - State.DestinationY,
                      TerrainPositionTables.RiverPositionsPtr^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                    TerrainPositionTables.RiverPositionsPtr^[SpriteDescriptorIndex].MaskX +
                      Integer(State.RowParity) * 32,
                    TerrainPositionTables.RiverPositionsPtr^[SpriteDescriptorIndex].MaskY,
                    SRCAND);
                  State.GroundMaskPending := False;
                end;
                BitBlt
                  (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                  MinInt32(State.LimitY - State.DestinationY,
                    TerrainPositionTables.RiverPositionsPtr^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                  TerrainPositionTables.RiverPositionsPtr^[SpriteDescriptorIndex].ImageX +
                    Integer(State.RowParity) * 32,
                  TerrainPositionTables.RiverPositionsPtr^[SpriteDescriptorIndex].ImageY, SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end;
          end
          else
          begin
            GroundIndex := DATEN.ConstructionPreviewSprites.SpriteBase[State.GroundKind] + State.SlopeKind;
            if State.StructureKind = EmptyStructureTileKind then
              SpriteDescriptorIndex :=
                Integer(GroundNumberTablePtr^[GroundIndex].FirstSprite) + State.TileVariant
            else
              SpriteDescriptorIndex := Integer(GroundNumberTablePtr^[GroundIndex].FirstSprite) +
                Integer(State.TileVariant) div TileRenderDefinitionsPtr^[State.StructureKind].FramePeriod;
            ElevationPixelOffset := Integer(State.TerrainElevation) * 9 + DATEN.TerrainSlopeHeights[State.SlopeKind];
            State.DestinationY := State.ScreenY - ElevationPixelOffset;
            if State.DestinationY <= State.LimitY then
            begin
              { Clear overlapping edges before compositing replacement terrain. }
              if State.GroundMaskPending {$IFDEF PLUS}or FixTerrainMasks{$ENDIF} then
              begin
                BitBlt
                  (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                  MinInt32(GraphicResources.GroundPositionsPtr^[SpriteDescriptorIndex].Height,
                    State.LimitY - State.DestinationY), GroundAtlasDC,
                  GraphicResources.GroundPositionsPtr^[SpriteDescriptorIndex].MaskX + Integer(State.RowParity) * 32,
                  GraphicResources.GroundPositionsPtr^[SpriteDescriptorIndex].MaskY, SRCAND);
                State.GroundMaskPending := False;
              end;
              BitBlt
                (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                MinInt32(GraphicResources.GroundPositionsPtr^[SpriteDescriptorIndex].Height,
                  State.LimitY - State.DestinationY), GroundAtlasDC,
                GraphicResources.GroundPositionsPtr^[SpriteDescriptorIndex].ImageX + Integer(State.RowParity) * 32,
                GraphicResources.GroundPositionsPtr^[SpriteDescriptorIndex].ImageY, SRCPAINT);
              RenderedTilePainted := 1;
            end;
          end;
        if HasObject then
        begin
          State.ObjectElevation := GetMaxCellHeight(State.WorldX, State.WorldY);
          if (State.SlopeKind <> FlatTerrainSlopeKind) and (BuildingPositionsPtr^[ObjectIndex].Roof = 1) then
          begin
            ElevationPixelOffset := State.ObjectElevation * 9 + DATEN.ConstructionPreviewSprites.HeightBias;
            if State.TerrainElevation = State.ObjectElevation then
              RenderedTileImageHeight := DATEN.ConstructionPreviewSprites.Height - 9
            else
              RenderedTileImageHeight := DATEN.ConstructionPreviewSprites.Height;
            State.DestinationY := State.ScreenY - ElevationPixelOffset;
            if State.DestinationY <= State.LimitY then
            begin
              BitBlt
                (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                MinInt32(State.LimitY - State.DestinationY, RenderedTileImageHeight), HouseAtlasDC,
                Integer(State.RowParity) * 32 + DATEN.ConstructionPreviewSprites.MaskX,
                DATEN.ConstructionPreviewSprites.MaskY, SRCAND);
              BitBlt
                (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
                MinInt32(State.LimitY - State.DestinationY, RenderedTileImageHeight), HouseAtlasDC,
                Integer(State.RowParity) * 32 + DATEN.ConstructionPreviewSprites.SourceX,
                DATEN.ConstructionPreviewSprites.SourceY, SRCPAINT);
              State.GroundMaskPending := True;
              RenderedTilePainted := 1;
            end;
          end;
          RenderedObjectSheet := TileRenderDefinitionsPtr^[State.StructureKind].ObjectSheetIndex;
          SpriteDescriptorIndex := ObjectIndex;
          ElevationPixelOffset := State.ObjectElevation * 9 + BuildingPositionsPtr^[SpriteDescriptorIndex].Top;
          State.HalfWidth := BuildingPositionsPtr^[SpriteDescriptorIndex].HalfWidth;
          State.SpanWidth := (1 - State.RowParity * 2) *
            (32 - State.HalfWidth - BuildingPositionsPtr^[SpriteDescriptorIndex].UnsignedWidth * State.RowParity);
          State.DestinationY := State.ScreenY - ElevationPixelOffset;
          if State.DestinationY <= State.LimitY then
          begin
            BitBlt
              (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
              MinInt32(State.LimitY - State.DestinationY, BuildingPositionsPtr^[SpriteDescriptorIndex].Height),
              BitmapCanvases.Values[RenderedObjectSheet],
              BuildingPositionsPtr^[SpriteDescriptorIndex].MaskX + (32 - State.HalfWidth) * State.RowParity,
              BuildingPositionsPtr^[SpriteDescriptorIndex].MaskY, SRCAND);
            BitBlt
              (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
              MinInt32(State.LimitY - State.DestinationY, BuildingPositionsPtr^[SpriteDescriptorIndex].Height),
              BitmapCanvases.Values[RenderedObjectSheet],
              BuildingPositionsPtr^[SpriteDescriptorIndex].SourceX + (32 - State.HalfWidth) * State.RowParity,
              BuildingPositionsPtr^[SpriteDescriptorIndex].SourceY, SRCINVERT);
            RenderedTilePainted := 1;
          end;
          if BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay >= 1 then
            if DATEN.MapOverlayFlags.OwnershipOverlay <> 0 then
            begin
              Color := DATEN.OwnerColorState.PaletteIndices[TileOwnerIdMap^[State.WorldX, State.WorldY]];
              ElevationPixelOffset := State.ObjectElevation * 9 +
                State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].Top;
              State.HalfWidth :=
                State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].HalfWidth;
              State.SpanWidth := (1 - State.RowParity * 2) * (32 - State.HalfWidth -
                State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].UnsignedWidth *
                  State.RowParity);
              RenderedTileImageHeight :=
                State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].Height;
              State.DestinationY := State.ScreenY - ElevationPixelOffset;
              if State.DestinationY <= State.LimitY then
              begin
                BitBlt
                  (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
                  MinInt32(State.LimitY - State.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].MaskX +
                    (32 - State.HalfWidth) * State.RowParity,
                  State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].MaskY, SRCAND);
                BitBlt
                  (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
                  MinInt32(State.LimitY - State.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].SourceX +
                    (32 - State.HalfWidth) * State.RowParity,
                  State.OwnerMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, Color].SourceY, SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end
            else if DATEN.MapOverlayFlags.RatingOverlay <> 0 then
            begin
              RatingBand := MinInt32(10, Integer(TileRatingMap^[State.WorldX, State.WorldY]) div 10);
              ElevationPixelOffset := State.ObjectElevation * 9 +
                State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].Top;
              State.HalfWidth :=
                State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].HalfWidth;
              State.SpanWidth := (1 - State.RowParity * 2) * (32 - State.HalfWidth -
                State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].UnsignedWidth *
                  State.RowParity);
              RenderedTileImageHeight :=
                State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].Height;
              State.DestinationY := State.ScreenY - ElevationPixelOffset;
              if State.DestinationY <= State.LimitY then
              begin
                BitBlt
                  (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
                  MinInt32(State.LimitY - State.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].MaskX +
                    (32 - State.HalfWidth) * State.RowParity,
                  State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].MaskY, SRCAND);
                BitBlt
                  (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
                  MinInt32(State.LimitY - State.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].SourceX +
                    (32 - State.HalfWidth) * State.RowParity,
                  State.RatingMarks^[BuildingPositionsPtr^[SpriteDescriptorIndex].Overlay, RatingBand].SourceY,
                  SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end;
        end;
      end
      else
      begin
        State.DestinationY := State.ScreenY;
        if DATEN.StormSurgeActive <> 0 then State.DestinationY := State.DestinationY - 9;
        if State.DestinationY <= State.LimitY then
        begin
          BitBlt
            (MainMapCanvasHandle, State.ScreenX, State.DestinationY, RenderTileHalfWidths[State.RowParity],
            MinInt32(State.LimitY - State.DestinationY, 32), GroundAtlasDC,
            Integer(State.RowParity) * 32 + GraphicResources.GraphicPositionsPtr^[54].ImageX,
            GraphicResources.GraphicPositionsPtr^[54].ImageY, SRCPAINT);
          RenderedTilePainted := 1;
        end;
      end;
      State.ScreenY := State.ScreenY + 16;
      State.WorldX := State.WorldX + State.RowStepX^[MapFacing, State.RowParity];
      State.WorldY := State.WorldY + State.RowStepY^[MapFacing, State.RowParity];
      State.RowParity := 1 - State.RowParity;
    until (RenderedTilePainted = 0){$IFDEF PLUS} or (State.ScreenY >= BandBottom + ReachAbove){$ENDIF};
    for {$IFDEF WIN32}ExtraRowIndex{$ELSE}State.ExtraRowIndex{$ENDIF} := 1 to
      {$IFDEF PLUS}15 * (1 - RenderedTilePainted){$ELSE}15{$ENDIF} do
    begin
{$IFDEF WIN32}
      State.ExtraRowIndex := ExtraRowIndex;
{$ENDIF}
      if (State.WorldX >= 0) and (State.WorldY >= 0) and (State.WorldX <= MAP.LastMapTileIndex) and
        (State.WorldY <= MAP.LastMapTileIndex) then
      begin
        State.TerrainElevation := TerrainHeightMap^[State.WorldX, State.WorldY];
        State.StructureKind := StructureTileKindMap^[State.WorldX, State.WorldY];
        State.TileVariant := TileVisualVariantMap^[State.WorldX, State.WorldY];
        if State.StructureKind <> EmptyStructureTileKind then
        begin
          State.ObjectElevation := GetMaxCellHeight(State.WorldX, State.WorldY);
          SpriteDescriptorIndex :=
            TileRenderDefinitionsPtr^[State.StructureKind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(State.StructureKind, State.TileVariant)) mod
            TileRenderDefinitionsPtr^[State.StructureKind].FramePeriod;
          ElevationPixelOffset := State.ObjectElevation * 9 + BuildingPositionsPtr^[SpriteDescriptorIndex].Top;
          State.DestinationY := State.ScreenY - ElevationPixelOffset;
          if State.DestinationY <= State.LimitY then
          begin
            State.HalfWidth := BuildingPositionsPtr^[SpriteDescriptorIndex].HalfWidth;
            State.SpanWidth := (1 - State.RowParity * 2) *
              (32 - State.HalfWidth - BuildingPositionsPtr^[SpriteDescriptorIndex].UnsignedWidth * State.RowParity);
            RenderedObjectSheet := TileRenderDefinitionsPtr^[State.StructureKind].ObjectSheetIndex;
            BitBlt
              (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
{$IFDEF PLUS}
              MinInt32(State.LimitY - State.DestinationY, BuildingPositionsPtr^[SpriteDescriptorIndex].Height),
{$ELSE}
              State.LimitY - State.DestinationY,
{$ENDIF}
              BitmapCanvases.Values[RenderedObjectSheet],
              BuildingPositionsPtr^[SpriteDescriptorIndex].MaskX + (32 - State.HalfWidth) * State.RowParity,
              BuildingPositionsPtr^[SpriteDescriptorIndex].MaskY, SRCAND);
            BitBlt
              (MainMapCanvasHandle, (1 - State.RowParity) * State.HalfWidth + State.ScreenX, State.DestinationY,
              State.SpanWidth,
{$IFDEF PLUS}
              MinInt32(State.LimitY - State.DestinationY, BuildingPositionsPtr^[SpriteDescriptorIndex].Height),
{$ELSE}
              State.LimitY - State.DestinationY,
{$ENDIF}
              BitmapCanvases.Values[RenderedObjectSheet],
              BuildingPositionsPtr^[SpriteDescriptorIndex].SourceX + (32 - State.HalfWidth) * State.RowParity,
              BuildingPositionsPtr^[SpriteDescriptorIndex].SourceY, SRCPAINT);
          end;
        end;
      end;
      State.ScreenY := State.ScreenY + 16;
      State.WorldX := State.WorldX + State.RowStepX^[MapFacing, State.RowParity];
      State.WorldY := State.WorldY + State.RowStepY^[MapFacing, State.RowParity];
      State.RowParity := 1 - State.RowParity;
    end;
    State.ScreenX := State.ScreenX + 32;
    State.ColumnParity := 1 - State.ColumnParity;
  end;
{$IFDEF WIN32}
  RenderSpanWidth := State.SpanWidth;
  RenderHalfWidth := State.HalfWidth;
  RenderObjectElevation := State.ObjectElevation;
  RenderRowParity := State.RowParity;
  RenderColumnParity := State.ColumnParity;
  RenderExtraRowIndex := State.ExtraRowIndex;
  RenderColumnIndex := State.ColumnIndex;
  RenderScreenX := State.ScreenX;
  RenderScreenY := State.ScreenY;
  RenderDestinationY := State.DestinationY;
  RenderLimitY := State.LimitY;
  RenderWorldX := State.WorldX;
  RenderWorldY := State.WorldY;
  RenderGroundMaskPending := Ord(State.GroundMaskPending);
  RenderTerrainElevation := State.TerrainElevation;
  RenderSlopeKind := State.SlopeKind;
  RenderGroundKind := State.GroundKind;
  RenderStructureKind := State.StructureKind;
  RenderTileVariant := State.TileVariant;
{$ENDIF}
{$IFDEF PLUS}
  MAPRENDER.FlushPendingMask;
{$ENDIF}
  DATEN.ActorUpdateFlags.ActorFrameEnabled := 1;
end;

{ ADDRESS: ENGLISH 0x000a21b7 }
{ ADDRESS: ERWEITERT 0x000a21b7 }
{ ADDRESS: MAIN 0x000a21b7 }
function IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight,
  UpperBoundHeight: Integer): Boolean;
begin
{$IFDEF PLUS}
  IsProjectedMapRangeVisible := (FirstColumn + HDColumnInset <= HDLastColumn) and
    (LastColumn + HDColumnInset >= 0) and (UpperRow + HDRowInset >= 0) and
    (LowerRow + HDRowInset <= HDMapHeight div 16 + 17 + LowerBoundHeight);
{$ELSE}
  IsProjectedMapRangeVisible :=
    (FirstColumn <= LastViewportColumn) and (LastColumn >= 0) and
    (((UpperBoundHeight * 9) div 32) + 1 <= UpperRow) and (((LowerBoundHeight * 9) div 32) + 42 >= LowerRow);
{$ENDIF}
end;
{$F+}

{$IFDEF PLUS}
procedure HoldColumnRows(First, Last, Top, Bottom: Integer);
var
  Column: Integer;
begin
  Top := MaxInt32(Top, 0);
  Bottom := MinInt32(Bottom, HDMapHeight);
  if Top >= Bottom then Exit;
  for Column := MaxInt32(First + HDColumnInset, 0) to MinInt32(Last + HDColumnInset, HDLastColumn) do
  begin
    if HeldColumns[Column].Bottom = 0 then HeldColumns[Column].Top := Top;
    HeldColumns[Column].Top := MinInt32(HeldColumns[Column].Top, Top);
    HeldColumns[Column].Bottom := MaxInt32(HeldColumns[Column].Bottom, Bottom);
  end;
end;

{$ENDIF}
{ ADDRESS: ENGLISH 0x000a21f9 }
{ ADDRESS: ERWEITERT 0x000a21f9 }
{ ADDRESS: MAIN 0x000a21f9 }
procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);
var
  Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight: Integer;
begin
{$IFDEF PLUS}
  NoteMapChange(TileX, TileY, TileWidth, TileHeight);
{$ENDIF}
  case Byte(DATEN.MapFacing) of
    0:
      begin
        FirstColumn := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) +
          ViewportParityBias - TileHeight;
        LastColumn := FirstColumn + TileWidth + TileHeight - 1;
        LowerRow := TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow := LowerRow + TileWidth + TileHeight - 1 - 1;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
      end;
    2:
      begin
        Projection := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) +
          ViewportParityBias - TileHeight;
        FirstColumn := LastViewportColumn - (Projection + TileWidth + TileHeight - 1);
        LastColumn := LastViewportColumn - Projection;
        Projection := TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow := 26 - Projection;
        LowerRow := 26 - (Projection + TileWidth + TileHeight - 1 - 1);
        LowerBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    1:
      begin
        FirstColumn := TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
        LastColumn := FirstColumn + TileWidth + TileHeight - 1;
        Projection := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) +
          ViewportParityBias - TileHeight;
        UpperRow := LastViewportColumn - Projection;
        LowerRow := UpperRow - TileWidth - TileHeight + 1;
        LowerBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY + TileHeight - 1);
      end;
    3:
      begin
        Projection := TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
        FirstColumn := 25 - (Projection + TileWidth + TileHeight - 1);
        LastColumn := 25 - Projection;
        Projection := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) +
          ViewportParityBias - TileHeight;
        LowerRow := Projection;
        UpperRow := Projection + TileWidth + TileHeight - 1;
        LowerBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY + TileHeight - 1);
      end;
  end;
  if IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight) then
{$IFDEF PLUS}
    if TileReach <> WholeColumn then
      HoldColumnRows(FirstColumn, LastColumn, (LowerRow + HDRowInset - 1) * 16 - TileReach,
        (UpperRow + HDRowInset - 1) * 16 + ReachBelow)
    else
{$ENDIF}
    RedrawMapColumnRange(FirstColumn, LastColumn);
end;

{$IFDEF PLUS}
procedure RedrawMapTile(TileX, TileY: Integer; OldKind, OldVariant: Byte);

  function PictureTop(Kind, Variant: Byte): Integer;
  var
    Picture, Mark: ^UIBASE.TBuildingSpritePosition;
    I: Integer;
  begin
    Result := MaxInt32(DATEN.ConstructionPreviewSprites.HeightBias, 32);
    if Kind = EmptyStructureTileKind then Exit;
    Variant := RotateTileKindAndFrame(Kind, Variant);
    Picture := @BuildingPositionsPtr^[TileRenderDefinitionsPtr^[Kind].FirstObjectIndex +
      Variant mod TileRenderDefinitionsPtr^[Kind].FramePeriod];
    Result := MaxInt32(Result, Picture^.Top);
    if (Picture^.Overlay < 1) or
      (DATEN.MapOverlayFlags.OwnershipOverlay or DATEN.MapOverlayFlags.RatingOverlay = 0) then Exit;
    { The marks of a building's size, of which it may lose one and get another. }
    Mark := @RenderRatingMarkRectsPtr^[Picture^.Overlay, 0];
    for I := 1 to RatingMarkCount do
    begin
      Result := MaxInt32(Result, Mark^.Top);
      Inc(Mark);
    end;
    if DATEN.MapOverlayFlags.OwnershipOverlay = 0 then Exit;
    Mark := @RenderOwnerMarkRectsPtr^[Picture^.Overlay, 1];
    for I := 1 to OwnerMarkCount do
    begin
      Result := MaxInt32(Result, Mark^.Top);
      Inc(Mark);
    end;
  end;

begin
  { A storm surge lifts the sea. }
  if HoldingColumns and MAPRENDER.MapReady and (DATEN.StormSurgeActive = 0) then
    TileReach := GetMaxCellHeight(TileX, TileY) * 9 + MaxInt32(PictureTop(OldKind, OldVariant),
      PictureTop(StructureTileKindMap^[TileX, TileY], TileVisualVariantMap^[TileX, TileY]));
  RedrawMapRect(TileX, TileY, 1, 1);
  TileReach := WholeColumn;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000a245b }
{ ADDRESS: ERWEITERT 0x000a245b }
{ ADDRESS: MAIN 0x000a245b }
function IsMapTileVisible(TileX, TileY: Integer): Boolean;
var
  Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight: Integer;
begin
  case Byte(DATEN.MapFacing) of
    0:
      begin
        FirstColumn := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
        LastColumn := FirstColumn + 1;
        LowerRow := TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow := LowerRow;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    2:
      begin
        Projection := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
        FirstColumn := LastViewportColumn - (Projection + 1);
        LastColumn := LastViewportColumn - Projection;
        Projection := TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned + 1;
        UpperRow := 26 - Projection;
        LowerRow := 26 - Projection;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    1:
      begin
        FirstColumn := TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
        LastColumn := FirstColumn + 1;
        Projection := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
        UpperRow := LastViewportColumn - Projection;
        LowerRow := UpperRow - 1;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    3:
      begin
        Projection := TileX - ViewportOriginXSigned + (TileY - ViewportOriginYSigned) - 1;
        FirstColumn := 25 - (Projection + 1);
        LastColumn := 25 - Projection;
        Projection := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned) + ViewportParityBias - 1;
        LowerRow := Projection;
        UpperRow := Projection + 1;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
  end;
  if IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight) then
    IsMapTileVisible := True
  else
    IsMapTileVisible := False;
end;

{ ADDRESS: ENGLISH 0x000a264d }
{ ADDRESS: ERWEITERT 0x000a264d }
{ ADDRESS: MAIN 0x000a264d }
procedure RedrawMapBetweenPoints(FirstX, FirstY, LastX, LastY: Integer);
begin
  RedrawMapRect(Word(MinInt32(FirstX, LastX)), Word(MinInt32(FirstY, LastY)),
    Abs(FirstX - LastX) + 1, Abs(FirstY - LastY) + 1);
end;

{ ADDRESS: ENGLISH 0x000a2697 }
{ ADDRESS: ERWEITERT 0x000a2697 }
{ ADDRESS: MAIN 0x000a2697 }
procedure RedrawBottomMapRows(RowCount: Integer);
begin
  if RowCount > 0 then
    RenderMapColumns(0, LastViewportColumn, RowCount);
end;

{ ADDRESS: ENGLISH 0x000a26ae }
{ ADDRESS: ERWEITERT 0x000a26ae }
{ ADDRESS: MAIN 0x000a26ae }
procedure RedrawTopMapRows(RowCount: Integer);
begin
  if RowCount > 0 then
    RenderMapColumns(0, LastViewportColumn, -RowCount);
end;

{ ADDRESS: ENGLISH 0x000a26c8 }
{ ADDRESS: ERWEITERT 0x000a26c8 }
{ ADDRESS: MAIN 0x000a26c8 }
procedure RedrawMapColumnRange(FirstColumn, LastColumn: Integer);
begin
{$IFDEF PLUS}
  if HoldingColumns then
  begin
    HoldColumnRows(FirstColumn, LastColumn, 0, HDMapHeight);
    Exit;
  end;
  Inc(FirstColumn, HDColumnInset);
  Inc(LastColumn, HDColumnInset);
  if (LastColumn >= 0) and (FirstColumn <= HDLastColumn) then
    RenderMapColumns(MaxInt32(FirstColumn, 0), MinInt32(LastColumn, HDLastColumn), 0);
{$ELSE}
  if (LastColumn >= 0) and (FirstColumn <= LastViewportColumn) then
    RenderMapColumns(Word(MaxInt32(FirstColumn, 0)), Word(MinInt32(LastColumn, LastViewportColumn)), 0);
{$ENDIF}
end;

{$IFDEF PLUS}
procedure HoldMapColumns;
begin
  HoldingColumns := HDLastColumn < High(HeldColumns);
end;

procedure DrawHeldMapColumns;
var
  First, Last: Integer;
begin
  HoldingColumns := False;
  First := 0;
  while First <= HDLastColumn do
  begin
    Last := First;
    BandTop := HDMapHeight;
    BandBottom := 0;
    while (Last <= HDLastColumn) and (HeldColumns[Last].Bottom > 0) do
    begin
      BandTop := MinInt32(BandTop, HeldColumns[Last].Top);
      BandBottom := MaxInt32(BandBottom, HeldColumns[Last].Bottom);
      HeldColumns[Last].Bottom := 0;
      Inc(Last);
    end;
    if Last > First then
    begin
      MAPRENDER.DrawOnlyRows(BandTop, BandBottom);
      RenderMapColumns(First, Last - 1, 0);
      MAPRENDER.DrawOnlyRows(0, MaxInt);
    end;
    First := Last + 1;
  end;
  BandTop := 0;
  BandBottom := EndOfColumn;
end;

{$ENDIF}
{ ADDRESS: ENGLISH 0x000a2700 }
{ ADDRESS: ERWEITERT 0x000a2700 }
{ ADDRESS: MAIN 0x000a2700 }
procedure RenderFullMapView;
begin
{$IFDEF PLUS}
  RenderMapColumns(0, HDLastColumn, 0);
{$ELSE}
  RenderMapColumns(0, LastViewportColumn, 0);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000a271b }
{ ADDRESS: ERWEITERT 0x000a271b }
{ ADDRESS: MAIN 0x000a271b }
procedure LoadRenderTablesFromFile;
var
  RotationIndex: ShortInt;
  TableRow, EntryIndex: Integer;
  RectangleWordIndex: ShortInt;
  RenderDataFile: Text;
  ByteValue: Byte;
  IntegerValue: Integer;
begin
  {$I-}
  Assign(RenderDataFile, MAP.GameDataDirectory + 'darstell.dat');
  Reset(RenderDataFile);
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
  begin
    for TableRow := 0 to 18 do
    begin
      Read(RenderDataFile, ByteValue);
      SlopeRotationTablePtr^[RotationIndex, TableRow] := ByteValue;
    end;
    ReadLn(RenderDataFile);
  end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
  begin
    for TableRow := 0 to 39 do
    begin
      Read(RenderDataFile, ByteValue);
      RotatedRiverTilesPtr^[RotationIndex, TableRow] := ByteValue;
    end;
    ReadLn(RenderDataFile);
  end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
  begin
    for TableRow := 0 to 44 do
    begin
      Read(RenderDataFile, ByteValue);
      RotatedRoadTilesPtr^[RotationIndex, TableRow] := ByteValue;
    end;
    ReadLn(RenderDataFile);
  end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
    for TableRow := 0 to 1 do
    begin
      Read(RenderDataFile, IntegerValue);
      RowStepXTablePtr^[RotationIndex, TableRow] := IntegerValue;
    end;
  ReadLn(RenderDataFile);
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
    for TableRow := 0 to 1 do
    begin
      Read(RenderDataFile, IntegerValue);
      RowStepYTablePtr^[RotationIndex, TableRow] := IntegerValue;
    end;
  ReadLn(RenderDataFile);
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
    for TableRow := 0 to 1 do
    begin
      for EntryIndex := 0 to LastViewportColumn do
      begin
        Read(RenderDataFile, IntegerValue);
        ColumnTileXOffsetsPtr^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
      end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
    for TableRow := 0 to 1 do
    begin
      for EntryIndex := 0 to 26 do
      begin
        Read(RenderDataFile, IntegerValue);
        RowTileXOffsetsPtr^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
      end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
    for TableRow := 0 to 1 do
    begin
      for EntryIndex := 0 to LastViewportColumn do
      begin
        Read(RenderDataFile, IntegerValue);
        ColumnTileYOffsetsPtr^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
      end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for RotationIndex := 0 to LastRotationIndex do
    for TableRow := 0 to 1 do
    begin
      for EntryIndex := 0 to 26 do
      begin
        Read(RenderDataFile, IntegerValue);
        RowTileYOffsetsPtr^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
      end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for TableRow := 1 to 3 do
    for EntryIndex := 0 to 10 do
    begin
      for RectangleWordIndex := 0 to 11 do
      begin
        Read(RenderDataFile, IntegerValue);
        RenderRatingMarkRectsPtr^[TableRow, EntryIndex].Words[RectangleWordIndex] := IntegerValue;
      end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then
    ReadLn(RenderDataFile)
  else
    Halt(0);
  for TableRow := 1 to 3 do
    for EntryIndex := 1 to 8 do
    begin
      for RectangleWordIndex := 0 to 11 do
      begin
        Read(RenderDataFile, IntegerValue);
        RenderOwnerMarkRectsPtr^[TableRow, EntryIndex].Words[RectangleWordIndex] := IntegerValue;
      end;
      ReadLn(RenderDataFile);
    end;
  Close(RenderDataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000a2d4c }
{ ADDRESS: ERWEITERT 0x000a2d4c }
{ ADDRESS: MAIN 0x000a2d4c }
procedure AllocateAndLoadRenderTables;
begin
  GetMem(RenderRatingMarkRectsPtr, SizeOf(TRatingMarkRectangleTableWords));
  GetMem(RenderOwnerMarkRectsPtr, SizeOf(TOwnerMarkRectangleTableWords));
  GetMem(SlopeRotationTablePtr, SizeOf(TSlopeRotationRows));
  GetMem(RotatedRiverTilesPtr, SizeOf(TRiverRotations));
  GetMem(RotatedRoadTilesPtr, SizeOf(TRoadRotations));
  GetMem(RowStepXTablePtr, SizeOf(MAP.TViewportSteps));
  GetMem(RowStepYTablePtr, SizeOf(MAP.TViewportSteps));
  GetMem(ColumnTileXOffsetsPtr, SizeOf(MAP.TViewportColumnOffsets));
  GetMem(RowTileXOffsetsPtr, SizeOf(MAP.TViewportRowOffsets));
  GetMem(ColumnTileYOffsetsPtr, SizeOf(MAP.TViewportColumnOffsets));
  GetMem(RowTileYOffsetsPtr, SizeOf(MAP.TViewportRowOffsets));
  LoadRenderTablesFromFile;
{$IFDEF PLUS}
  LoadMapArt;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000a2df8 }
{ ADDRESS: ERWEITERT 0x000a2df8 }
{ ADDRESS: MAIN 0x000a2df8 }
procedure FreeRenderTables;
begin
{$IFDEF PLUS}
  ReleaseMapAtlases;
{$ENDIF}
  FreeMem(SlopeRotationTablePtr, SizeOf(TSlopeRotationRows));
  FreeMem(RotatedRiverTilesPtr, SizeOf(TRiverRotations));
  FreeMem(RotatedRoadTilesPtr, SizeOf(TRoadRotations));
  FreeMem(RowStepXTablePtr, SizeOf(MAP.TViewportSteps));
  FreeMem(RowStepYTablePtr, SizeOf(MAP.TViewportSteps));
  FreeMem(ColumnTileXOffsetsPtr, SizeOf(MAP.TViewportColumnOffsets));
  FreeMem(RowTileXOffsetsPtr, SizeOf(MAP.TViewportRowOffsets));
  FreeMem(ColumnTileYOffsetsPtr, SizeOf(MAP.TViewportColumnOffsets));
  FreeMem(RowTileYOffsetsPtr, SizeOf(MAP.TViewportRowOffsets));
  FreeMem(RenderRatingMarkRectsPtr, SizeOf(TRatingMarkRectangleTableWords));
  FreeMem(RenderOwnerMarkRectsPtr, SizeOf(TOwnerMarkRectangleTableWords));
end;

{ ADDRESS: ENGLISH 0x000a2eaa }
{ ADDRESS: ERWEITERT 0x000a2eaa }
{ ADDRESS: MAIN 0x000a2eaa }
procedure WriteRenderState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, SlopeRotationTablePtr^, SizeOf(TSlopeRotationRows));
  BlockWrite(StateFile, RotatedRiverTilesPtr^, SizeOf(TRiverRotations));
  BlockWrite(StateFile, RotatedRoadTilesPtr^, SizeOf(TRoadRotations));
  BlockWrite(StateFile, RowStepXTablePtr^, SizeOf(MAP.TViewportSteps));
  BlockWrite(StateFile, RowStepYTablePtr^, SizeOf(MAP.TViewportSteps));
  BlockWrite(StateFile, ColumnTileXOffsetsPtr^, SizeOf(MAP.TViewportColumnOffsets));
  BlockWrite(StateFile, RowTileXOffsetsPtr^, SizeOf(MAP.TViewportRowOffsets));
  BlockWrite(StateFile, ColumnTileYOffsetsPtr^, SizeOf(MAP.TViewportColumnOffsets));
  BlockWrite(StateFile, RowTileYOffsetsPtr^, SizeOf(MAP.TViewportRowOffsets));
  BlockWrite(StateFile, RenderSpanWidth, 2);
  BlockWrite(StateFile, RenderHalfWidth, 2);
  BlockWrite(StateFile, RenderObjectElevation, 2);
  BlockWrite(StateFile, RenderRowParity, 2);
  BlockWrite(StateFile, RenderColumnParity, 2);
  BlockWrite(StateFile, RenderExtraRowIndex, 2);
  BlockWrite(StateFile, RenderColumnIndex, 2);
  BlockWrite(StateFile, RenderScreenX, 2);
  BlockWrite(StateFile, RenderScreenY, 2);
  BlockWrite(StateFile, RenderDestinationY, 2);
  BlockWrite(StateFile, RenderLimitY, 2);
  BlockWrite(StateFile, RenderWorldX, 2);
  BlockWrite(StateFile, RenderWorldY, 2);
  BlockWrite(StateFile, RenderGroundMaskPending, 1);
  BlockWrite(StateFile, RenderTerrainElevation, 1);
  BlockWrite(StateFile, RenderSlopeKind, 1);
  BlockWrite(StateFile, RenderGroundKind, 1);
  BlockWrite(StateFile, RenderStructureKind, 1);
  BlockWrite(StateFile, RenderTileVariant, 1);
  BlockWrite(StateFile, RenderRatingMarkRectsPtr^, SizeOf(TRatingMarkRectangleTableWords));
  BlockWrite(StateFile, RenderOwnerMarkRectsPtr^, SizeOf(TOwnerMarkRectangleTableWords));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000a313a }
{ ADDRESS: ERWEITERT 0x000a313a }
{ ADDRESS: MAIN 0x000a313a }
procedure ReadRenderState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, SlopeRotationTablePtr^, SizeOf(TSlopeRotationRows));
  BlockRead(StateFile, RotatedRiverTilesPtr^, SizeOf(TRiverRotations));
  BlockRead(StateFile, RotatedRoadTilesPtr^, SizeOf(TRoadRotations));
  BlockRead(StateFile, RowStepXTablePtr^, SizeOf(MAP.TViewportSteps));
  BlockRead(StateFile, RowStepYTablePtr^, SizeOf(MAP.TViewportSteps));
  BlockRead(StateFile, ColumnTileXOffsetsPtr^, SizeOf(MAP.TViewportColumnOffsets));
  BlockRead(StateFile, RowTileXOffsetsPtr^, SizeOf(MAP.TViewportRowOffsets));
  BlockRead(StateFile, ColumnTileYOffsetsPtr^, SizeOf(MAP.TViewportColumnOffsets));
  BlockRead(StateFile, RowTileYOffsetsPtr^, SizeOf(MAP.TViewportRowOffsets));
  BlockRead(StateFile, RenderSpanWidth, 2);
  BlockRead(StateFile, RenderHalfWidth, 2);
  BlockRead(StateFile, RenderObjectElevation, 2);
  BlockRead(StateFile, RenderRowParity, 2);
  BlockRead(StateFile, RenderColumnParity, 2);
  BlockRead(StateFile, RenderExtraRowIndex, 2);
  BlockRead(StateFile, RenderColumnIndex, 2);
  BlockRead(StateFile, RenderScreenX, 2);
  BlockRead(StateFile, RenderScreenY, 2);
  BlockRead(StateFile, RenderDestinationY, 2);
  BlockRead(StateFile, RenderLimitY, 2);
  BlockRead(StateFile, RenderWorldX, 2);
  BlockRead(StateFile, RenderWorldY, 2);
  BlockRead(StateFile, RenderGroundMaskPending, 1);
  BlockRead(StateFile, RenderTerrainElevation, 1);
  BlockRead(StateFile, RenderSlopeKind, 1);
  BlockRead(StateFile, RenderGroundKind, 1);
  BlockRead(StateFile, RenderStructureKind, 1);
  BlockRead(StateFile, RenderTileVariant, 1);
  BlockRead(StateFile, RenderRatingMarkRectsPtr^, SizeOf(TRatingMarkRectangleTableWords));
  BlockRead(StateFile, RenderOwnerMarkRectsPtr^, SizeOf(TOwnerMarkRectangleTableWords));
  {$I+}
{$IFDEF PLUS}
  { Saved maps retain the graphics tables of the pack that created them. }
  LoadRenderTablesFromFile;
{$ENDIF}
end;
end.
