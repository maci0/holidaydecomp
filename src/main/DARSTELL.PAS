unit DARSTELL;
{ Pascal reconstruction of German code segment 10 (16036 bytes).
  Role: isometric map rendering, viewport scrolling and mode-bar buttons; tables from darstell.dat.
  Stock Printers code follows it in the native segment.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}

interface

uses WinTypes, ExtCtrls, Graphics, Classes, SysUtils;

type
  TTileKindView = packed record
    Kind: Byte;
  end;
  PTileKindView = ^TTileKindView;
  TTileRenderDefinitionView = packed record
    VariantCount: Word;
    QuarterTurnKind, QuarterTurnKindHighByte: Byte;
    FirstObjectIndex: SmallInt;
    FootprintWidth, FootprintWidthHighByte, FootprintHeight, FootprintHeightHighByte: Byte;
    VariantSpan: SmallInt;
    FramePeriod: SmallInt;
    ObjectSheetIndex: Word;
  end;
  TTileRenderDefinitions = array[0..255] of TTileRenderDefinitionView;
  PTileRenderDefinitions = ^TTileRenderDefinitions;
  TSlopeRotationRows = array[0..3, 0..18] of Byte;
  TRiverRotations = array[0..3, 0..39] of Byte;
  TRoadRotations = array[0..3, 0..44] of Byte;
  TGroundSpritePosition = packed record
    Height, ImageX, ImageY, Width, MaskX, MaskY: SmallInt;
  end;
  TGroundSpritePositions = array[0..140] of TGroundSpritePosition;
  PGroundSpritePositions = ^TGroundSpritePositions;
  TRoadSpritePositions = array[0..44] of TGroundSpritePosition;
  PRoadSpritePositions = ^TRoadSpritePositions;
  TRiverSpritePositions = array[0..39] of TGroundSpritePosition;
  PRiverSpritePositions = ^TRiverSpritePositions;
  TRatingMarkRectangleTableWords = array[1..3, 0..10, 0..11] of SmallInt;
  TOwnerMarkRectangleTableWords = array[1..3, 1..8, 0..11] of SmallInt;
  PSlopeRotationRows = ^TSlopeRotationRows;
  PRiverRotations = ^TRiverRotations;
  PRoadRotations = ^TRoadRotations;
  TTerrainSprites = packed record
    Road: PRoadSpritePositions;
    River: PRiverSpritePositions;
  end;
  TTileDrawParametersView = packed record
    SpriteBase: array[0..9] of Byte;
    Height, Width, SourceX, SourceY, MaskX, MaskY, HeightBias, OffsetX: SmallInt;
  end;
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
  { Where the map last changed for a player to see: the change with number N is at N mod (High(MapChanges) + 1). Each asks
    for a redraw, and a rating that comes with another mark for one of the overview. }
  MapChanges: array[0..63] of TMapChange;
  MapChangeCount: Integer;
procedure NoteMapChange(TileX, TileY, TileWidth, TileHeight: Integer);
{ Between these two, RedrawMapRect only notes its columns. The second draws each noted column once. }
procedure HoldMapColumns;
procedure DrawHeldMapColumns;
{ RedrawMapRect for a tile with a new structure, variant or ground at the same height. While the columns are held, only the
  rows that its old or its new picture reaches are drawn. }
procedure RedrawMapTile(TileX, TileY: Integer; OldKind, OldVariant: Byte);
procedure HDColumnOrigin(Column, Parity: Integer; var X, Y: Integer);
procedure RefreshMapAtlasHandles;
{$ENDIF}

procedure DrawActiveModeButton(ButtonIndex: ShortInt);
procedure DrawInactiveModeButtons(ButtonIndex: ShortInt);
procedure ScrollMapView(X, Y: Integer);
function GetViewCornerHeight(X, Y: Integer): Byte;
function RotateTileKindAndFrame(var Tile: TTileKindView; Frame: Byte): Byte;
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

uses WinProcs, {$IFDEF PLUS}FRAMES, MAPRENDER, PLUSVIEW, {$ENDIF}SCHIRM, DATEN, GFX, KOMPASS, START, MAP, UIBASE;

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
  procedure Load(Kind: TMapAtlasKind; Original: Pointer; NativeDC: HDC; Name: string);
  begin
    if MapScale = 2 then
      LoadMapAtlas(Kind, Graphics.TBitmap(Original), Directory + Name);
    MAPRENDER.RegisterAtlas(Kind, Graphics.TBitmap(Original), MapAtlasBitmap(Kind), NativeDC);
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
  MAP.ModeButtonCanvasHandle := Graphics.TBitmap(MAP.SharedBitmapSlots.ButtonBitmap).Canvas.Handle;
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
    MAP.ModeButtonCanvasHandle := Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).Canvas.Handle;
    MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, 0, 0, 640, 25, MAP.ModeButtonCanvasHandle, 0, 0, SRCCOPY);
  end
  else
  begin
    MAP.ModeButtonCanvasHandle := Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).Canvas.Handle;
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
  MapImageWidth: SmallInt absolute DATEN.MapImageWidthWord;
  MapImageHeight: SmallInt absolute DATEN.MapImageHeightWord;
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
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, MapImageWidth - X * 32, MapImageHeight,
              MainMapCanvasHandle, X * 32, 0, SRCCOPY);
            RedrawMapColumnRange(21 - X - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, X * (-32), 0, X * 32 + MapImageWidth, MapImageHeight,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, -X - 1);
          end;
        end
        else if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if Y > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, MapImageWidth, MapImageHeight - Y * 16,
              MainMapCanvasHandle, 0, Y * 16, SRCCOPY);
            RedrawBottomMapRows(Y + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, Y * (-16), MapImageWidth, Y * 16 + MapImageHeight,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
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
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, MapImageWidth - Y * 32, MapImageHeight,
              MainMapCanvasHandle, Y * 32, 0, SRCCOPY);
            RedrawMapColumnRange(21 - Y - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, Y * (-32), 0, Y * 32 + MapImageWidth, MapImageHeight,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, -Y - 1);
          end;
        end
        else if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if X < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, MapImageWidth, X * 16 + MapImageHeight,
              MainMapCanvasHandle, 0, X * (-16), SRCCOPY);
            RedrawBottomMapRows(-X + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, X * 16, MapImageWidth, MapImageHeight - X * 16,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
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
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, X * 32 + MapImageWidth, MapImageHeight,
              MainMapCanvasHandle, X * (-32), 0, SRCCOPY);
            RedrawMapColumnRange(X + 21 - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, X * 32, 0, MapImageWidth - X * 32, MapImageHeight,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, X - 1);
          end;
        end
        else if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := MainMapWindow.Hauptbild.Canvas.Handle;
          if Y < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, MapImageWidth, Y * 16 + MapImageHeight,
              MainMapCanvasHandle, 0, Y * (-16), SRCCOPY);
            RedrawBottomMapRows(-Y + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, Y * 16, MapImageWidth, MapImageHeight - Y * 16,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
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
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Y * 32 + MapImageWidth, MapImageHeight,
              MainMapCanvasHandle, Y * (-32), 0, SRCCOPY);
            RedrawMapColumnRange(Y + 21 - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, Y * 32, 0, MapImageWidth - Y * 32, MapImageHeight,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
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
            WinProcs.BitBlt(MainMapCanvasHandle, 0, X * (-16), MapImageWidth, X * 16 + MapImageHeight,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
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
function RotateTileKindAndFrame(var Tile: TTileKindView; Frame: Byte): Byte;
var
  TileDefs: PTileRenderDefinitions absolute TileRenderDefinitionsPtr;
begin
  case Tile.Kind of
    MAP.RiverBridgeTileKind: RotateTileKindAndFrame := FourColumnFrameRotations[MapFacing, Frame];
    MAP.BridgeSpanTileKind: RotateTileKindAndFrame := SixColumnFrameRotations[MapFacing, Frame];
    MAP.CampingSiteTileKind, MAP.KioskTileKind, MAP.PalmTreeTileKind, MAP.ConstructionSiteTileKind,
      MAP.TouristTileKind: RotateTileKindAndFrame := Frame;
  else
    RotateTileKindAndFrame :=
      RotateTileFrameIndex(TileDefs^[Tile.Kind].FootprintWidth,
        TileDefs^[Tile.Kind].FootprintHeight,
        Frame mod TileDefs^[Tile.Kind].FramePeriod);
    case MapFacing of
      1, 3: Tile.Kind := TileDefs^[Tile.Kind].QuarterTurnKind;
    end;
    case MapFacing of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      2, 1:
        case Tile.Kind of
          40: Tile.Kind := 81;
          44: Tile.Kind := 83;
          48: Tile.Kind := 85;
        end;
    end;
    case MapFacing of
      2, 3:
        case Tile.Kind of
          41: Tile.Kind := 82;
          45: Tile.Kind := 84;
          49: Tile.Kind := 86;
        end;
    end;
    case MapFacing of
      2:
        case Tile.Kind of
          88: Tile.Kind := 90;
          89: Tile.Kind := 91;
          90: Tile.Kind := 88;
          91: Tile.Kind := 89;
          92: Tile.Kind := 94;
          93: Tile.Kind := 95;
          94: Tile.Kind := 92;
          95: Tile.Kind := 93;
          96: Tile.Kind := 98;
          97: Tile.Kind := 99;
          98: Tile.Kind := 96;
          99: Tile.Kind := 97;
          100: Tile.Kind := 102;
          101: Tile.Kind := 103;
          102: Tile.Kind := 100;
          103: Tile.Kind := 101;
          104: Tile.Kind := 106;
          105: Tile.Kind := 107;
          106: Tile.Kind := 104;
          107: Tile.Kind := 105;
          113: Tile.Kind := 115;
          114: Tile.Kind := 116;
          115: Tile.Kind := 113;
          116: Tile.Kind := 114;
          117: Tile.Kind := 119;
          118: Tile.Kind := 120;
          119: Tile.Kind := 117;
          120: Tile.Kind := 118;
        end;
      3:
        case Tile.Kind of
          88: Tile.Kind := 91;
          89: Tile.Kind := 88;
          90: Tile.Kind := 89;
          91: Tile.Kind := 90;
          92: Tile.Kind := 95;
          93: Tile.Kind := 92;
          94: Tile.Kind := 93;
          95: Tile.Kind := 94;
          96: Tile.Kind := 99;
          97: Tile.Kind := 96;
          98: Tile.Kind := 97;
          99: Tile.Kind := 98;
          100: Tile.Kind := 103;
          101: Tile.Kind := 100;
          102: Tile.Kind := 101;
          103: Tile.Kind := 102;
          104: Tile.Kind := 107;
          105: Tile.Kind := 104;
          106: Tile.Kind := 105;
          107: Tile.Kind := 106;
          113: Tile.Kind := 116;
          114: Tile.Kind := 113;
          115: Tile.Kind := 114;
          116: Tile.Kind := 115;
          117: Tile.Kind := 120;
          118: Tile.Kind := 117;
          119: Tile.Kind := 118;
          120: Tile.Kind := 119;
        end;
      1:
        case Tile.Kind of
          88: Tile.Kind := 89;
          89: Tile.Kind := 90;
          90: Tile.Kind := 91;
          91: Tile.Kind := 88;
          92: Tile.Kind := 93;
          93: Tile.Kind := 94;
          94: Tile.Kind := 95;
          95: Tile.Kind := 92;
          96: Tile.Kind := 97;
          97: Tile.Kind := 98;
          98: Tile.Kind := 99;
          99: Tile.Kind := 96;
          100: Tile.Kind := 101;
          101: Tile.Kind := 102;
          102: Tile.Kind := 103;
          103: Tile.Kind := 100;
          104: Tile.Kind := 105;
          105: Tile.Kind := 106;
          106: Tile.Kind := 107;
          107: Tile.Kind := 104;
          113: Tile.Kind := 114;
          114: Tile.Kind := 115;
          115: Tile.Kind := 116;
          116: Tile.Kind := 113;
          117: Tile.Kind := 118;
          118: Tile.Kind := 119;
          119: Tile.Kind := 120;
          120: Tile.Kind := 117;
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
  TRenderOwnerRects = array[1..3, 1..8] of GFX.TBuildingSpritePosition;
  PRenderOwnerRects = ^TRenderOwnerRects;
  TRenderRatingRects = array[1..3, 0..10] of GFX.TBuildingSpritePosition;
  PRenderRatingRects = ^TRenderRatingRects;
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
    RatingMarks: PRenderRatingRects;
    OwnerMarks: PRenderOwnerRects;
  end;
  TGraphicPositionView = packed record
    LeadingGraphicPositions: array[0..649] of Byte;
    SourceX, SourceY: SmallInt;
  end;
  PGraphicPositionView = ^TGraphicPositionView;
  TRenderResourceRoots = packed record
    LowQualitySound, UnusedAfterLowQualitySound: Byte;
    Graphic: PGraphicPositionView;
    Ground: PGroundSpritePositions;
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
  R: TMapColumnRenderState {$IFNDEF WIN32}absolute SlopeRotationTablePtr{$ENDIF};
  Roots: TRenderResourceRoots absolute GraphicResources;
  Terrain: TTerrainSprites absolute TerrainPositionTables;
  Objects: GFX.PAllocatedBuildingSpritePositions absolute BuildingPositionsPtr;
  MapImageHeight: SmallInt absolute DATEN.MapImageHeightWord;
  Background: TTileDrawParametersView absolute DATEN.TerrainSlopeTableOffsets;
  PlayerColors: DATEN.TOwnerPaletteIndicesView absolute DATEN.EndingFinanceColorState;
  TileDefs: PTileRenderDefinitions absolute TileRenderDefinitionsPtr;
  MainMapWindow: SCHIRM.THauptschirm absolute MainScreenFormPtr;
begin
{$IFDEF WIN32}
  { Win32 globals need not occupy consecutive addresses. }
  FillChar(R, SizeOf(R), 0);
  R.SlopeRotations := SlopeRotationTablePtr;
  R.RiverRotations := RotatedRiverTilesPtr;
  R.RoadRotations := RotatedRoadTilesPtr;
  R.RowStepX := RowStepXTablePtr;
  R.RowStepY := RowStepYTablePtr;
  R.ColumnOffsetX := ColumnTileXOffsetsPtr;
  R.RowOffsetX := RowTileXOffsetsPtr;
  R.ColumnOffsetY := ColumnTileYOffsetsPtr;
  R.RowOffsetY := RowTileYOffsetsPtr;
  R.RatingMarks := RenderRatingMarkRectsPtr;
  R.OwnerMarks := RenderOwnerMarkRectsPtr;
{$ENDIF}
  DATEN.ActorFrameEnabled := 0;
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
    R.LimitY := (-Shift) * 16
  else
{$IFDEF PLUS}
    R.LimitY := HDMapHeight;
{$ELSE}
    R.LimitY := MapImageHeight;
{$ENDIF}
  if Shift > 0 then
    StartRow := 26 - Shift
  else
    StartRow := 0;
  R.ScreenX := First * 32;
  R.ColumnParity := ((First mod 2) + Integer(ViewportParityBias)) mod 2;
{$IFDEF PLUS}
  MapSurfaceBlt(MainMapCanvasHandle, R.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
    R.LimitY - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS);
{$ELSE}
  if Shift < 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, 0, (Last + 1 - First) * 32, (-Shift) * 16,
      MainMapCanvasHandle, 0, 0, BLACKNESS)
  else if Shift > 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
      MapImageHeight - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS)
  else
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, 0, (Last + 1 - First) * 32, MapImageHeight,
      MainMapCanvasHandle, 0, 0, BLACKNESS);
{$ENDIF}
  for {$IFDEF WIN32}ColumnIndex{$ELSE}R.ColumnIndex{$ENDIF} := First to Last do
  begin
{$IFDEF WIN32}
    R.ColumnIndex := ColumnIndex;
{$ENDIF}
    R.ScreenY := StartRow * 16 + (-16);
{$IFDEF PLUS}
    HDColumnOrigin(R.ColumnIndex, R.ColumnParity, R.WorldX, R.WorldY);
{$ELSE}
    R.WorldX := R.ColumnOffsetX^[MapFacing, R.ColumnParity, R.ColumnIndex] + ViewportOriginXSigned +
      R.RowOffsetX^[MapFacing, R.ColumnParity, StartRow];
    R.WorldY := R.ColumnOffsetY^[MapFacing, R.ColumnParity, R.ColumnIndex] + ViewportOriginYSigned +
      R.RowOffsetY^[MapFacing, R.ColumnParity, StartRow];
{$ENDIF}
    R.RowParity := (1 - R.ColumnParity + StartRow) mod 2;
    R.GroundMaskPending := False;
{$IFDEF PLUS}
    while R.ScreenY + 2 * ReachBelow <= BandTop do
    begin
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + R.RowStepX^[MapFacing, R.RowParity];
      R.WorldY := R.WorldY + R.RowStepY^[MapFacing, R.RowParity];
      R.RowParity := 1 - R.RowParity;
    end;
{$ENDIF}
    repeat
      RenderedTilePainted := 0;
      if (R.WorldX >= 0) and (R.WorldY >= 0) and (R.WorldX <= MAP.LastMapTileIndex) and
        (R.WorldY <= MAP.LastMapTileIndex) then
      begin
        R.TerrainElevation := GetViewCornerHeight(R.WorldX, R.WorldY);
        R.SlopeKind := R.SlopeRotations^[MapFacing, TerrainSlopeKindMap^[R.WorldX, R.WorldY]];
        R.GroundKind := TerrainBaseKindMap^[R.WorldX, R.WorldY];
        R.StructureKind := StructureTileKindMap^[R.WorldX, R.WorldY];
        R.TileVariant := TileVisualVariantMap^[R.WorldX, R.WorldY];
        if DATEN.StormSurgeActive <> 0 then
          case GetMinCellHeight(R.WorldX, R.WorldY) of
            0:
              begin
                if R.GroundKind >= FirstRiverBridgeTerrainKind then R.GroundKind := WaterTerrainKind;
                R.TerrainElevation := 1;
                case R.SlopeKind of
                  8, 9, 11: R.SlopeKind := R.SlopeKind - 4;
                  10:
                    begin
                      R.SlopeKind := 6;
                      Inc(R.TerrainElevation);
                    end;
                else
                  R.SlopeKind := FlatTerrainSlopeKind;
                end;
                if R.StructureKind <> PalmTreeTileKind then
                begin
                  R.TileVariant := 0;
                  R.StructureKind := EmptyStructureTileKind;
                end
                else
                  R.TileVariant :=
                    Integer(R.TileVariant) mod TileDefs^[R.StructureKind].FramePeriod;
              end;
            1:
              begin
                case R.GroundKind of
                  71: R.GroundKind := 83;
                  74: R.GroundKind := 84;
                  77: R.GroundKind := 85;
                  80: R.GroundKind := 86;
                else
                  R.GroundKind := WaterTerrainKind;
                end;
                if R.StructureKind <> PalmTreeTileKind then
                begin
                  R.TileVariant := 0;
                  R.StructureKind := EmptyStructureTileKind;
                end
                else
                  R.TileVariant :=
                    Integer(R.TileVariant) mod TileDefs^[R.StructureKind].FramePeriod;
              end;
          end;
{$IFDEF PLUS}
        if (R.GroundKind >= FirstBridgeSpanTerrainKind) and (R.GroundKind <= LastBridgeSpanTerrainKind) then
          R.GroundKind := WaterTerrainKind;
{$ENDIF}
        if R.StructureKind = EmptyStructureTileKind then
        begin
          AllowGround := True;
          HasObject := False;
        end
        else
        begin
          HasObject := True;
          ObjectIndex :=
            TileDefs^[R.StructureKind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(PTileKindView(@R.StructureKind)^, R.TileVariant)) mod
            TileDefs^[R.StructureKind].FramePeriod;
          if Objects^[ObjectIndex].Ground = 1 then
            AllowGround := True
          else
            AllowGround := False;
        end;
        if AllowGround then
          if R.GroundKind >= FirstRoadTerrainKind then
          begin
            if R.GroundKind < FirstRiverBridgeTerrainKind then
            begin
              { The "+ 0" is kept: dropping it changes the generated code. }
              SpriteDescriptorIndex := R.RoadRotations^[MapFacing, R.GroundKind - FirstRoadTerrainKind + 0];
              R.DestinationY := R.ScreenY - Integer(R.TerrainElevation) * 9 - DATEN.TerrainSlopeHeights[R.SlopeKind];
              if R.DestinationY <= R.LimitY then
              begin
                if R.GroundMaskPending {$IFDEF PLUS}or FixTerrainMasks{$ENDIF} then
                begin
                  BitBlt
                    (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                    MinInt32(R.LimitY - R.DestinationY, Terrain.Road^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                    Terrain.Road^[SpriteDescriptorIndex].MaskX + Integer(R.RowParity) * 32,
                    Terrain.Road^[SpriteDescriptorIndex].MaskY, SRCAND);
                  R.GroundMaskPending := False;
                end;
                BitBlt
                  (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                  MinInt32(R.LimitY - R.DestinationY, Terrain.Road^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                  Terrain.Road^[SpriteDescriptorIndex].ImageX + Integer(R.RowParity) * 32,
                  Terrain.Road^[SpriteDescriptorIndex].ImageY,
                  SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end
            else if R.GroundKind <= LastRiverTerrainKind then
            begin
              SpriteDescriptorIndex := R.RiverRotations^[MapFacing, R.GroundKind - FirstRiverBridgeTerrainKind];
              R.DestinationY := R.ScreenY - Integer(R.TerrainElevation) * 9 - DATEN.TerrainSlopeHeights[R.SlopeKind];
              if R.DestinationY <= R.LimitY then
              begin
                if R.GroundMaskPending {$IFDEF PLUS}or FixTerrainMasks{$ENDIF} then
                begin
                  BitBlt
                    (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                    MinInt32(R.LimitY - R.DestinationY, Terrain.River^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                    Terrain.River^[SpriteDescriptorIndex].MaskX + Integer(R.RowParity) * 32,
                    Terrain.River^[SpriteDescriptorIndex].MaskY,
                    SRCAND);
                  R.GroundMaskPending := False;
                end;
                BitBlt
                  (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                  MinInt32(R.LimitY - R.DestinationY, Terrain.River^[SpriteDescriptorIndex].Height), GroundAtlasDC,
                  Terrain.River^[SpriteDescriptorIndex].ImageX + Integer(R.RowParity) * 32,
                  Terrain.River^[SpriteDescriptorIndex].ImageY, SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end;
          end
          else
          begin
            GroundIndex := Background.SpriteBase[R.GroundKind] + R.SlopeKind;
            if R.StructureKind = EmptyStructureTileKind then
              SpriteDescriptorIndex :=
                Integer(PGroundFrameEntries(GroundNumberTablePtr)^[GroundIndex].FirstSprite) + R.TileVariant
            else
              SpriteDescriptorIndex := Integer(PGroundFrameEntries(GroundNumberTablePtr)^[GroundIndex].FirstSprite) +
                Integer(R.TileVariant) div TileDefs^[R.StructureKind].FramePeriod;
            ElevationPixelOffset := Integer(R.TerrainElevation) * 9 + DATEN.TerrainSlopeHeights[R.SlopeKind];
            R.DestinationY := R.ScreenY - ElevationPixelOffset;
            if R.DestinationY <= R.LimitY then
            begin
              { Clear overlapping edges before compositing replacement terrain. }
              if R.GroundMaskPending {$IFDEF PLUS}or FixTerrainMasks{$ENDIF} then
              begin
                BitBlt
                  (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                  MinInt32(Roots.Ground^[SpriteDescriptorIndex].Height, R.LimitY - R.DestinationY), GroundAtlasDC,
                  Roots.Ground^[SpriteDescriptorIndex].MaskX + Integer(R.RowParity) * 32,
                  Roots.Ground^[SpriteDescriptorIndex].MaskY, SRCAND);
                R.GroundMaskPending := False;
              end;
              BitBlt
                (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                MinInt32(Roots.Ground^[SpriteDescriptorIndex].Height, R.LimitY - R.DestinationY), GroundAtlasDC,
                Roots.Ground^[SpriteDescriptorIndex].ImageX + Integer(R.RowParity) * 32,
                Roots.Ground^[SpriteDescriptorIndex].ImageY, SRCPAINT);
              RenderedTilePainted := 1;
            end;
          end;
        if HasObject then
        begin
          R.ObjectElevation := GetMaxCellHeight(R.WorldX, R.WorldY);
          if (R.SlopeKind <> FlatTerrainSlopeKind) and (Objects^[ObjectIndex].Roof = 1) then
          begin
            ElevationPixelOffset := R.ObjectElevation * 9 + Background.HeightBias;
            if R.TerrainElevation = R.ObjectElevation then
              RenderedTileImageHeight := Background.Height - 9
            else
              RenderedTileImageHeight := Background.Height;
            R.DestinationY := R.ScreenY - ElevationPixelOffset;
            if R.DestinationY <= R.LimitY then
            begin
              BitBlt
                (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                MinInt32(R.LimitY - R.DestinationY, RenderedTileImageHeight), HouseAtlasDC,
                Integer(R.RowParity) * 32 + Background.MaskX, Background.MaskY, SRCAND);
              BitBlt
                (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
                MinInt32(R.LimitY - R.DestinationY, RenderedTileImageHeight), HouseAtlasDC,
                Integer(R.RowParity) * 32 + Background.SourceX,
                Background.SourceY, SRCPAINT);
              R.GroundMaskPending := True;
              RenderedTilePainted := 1;
            end;
          end;
          RenderedObjectSheet := TileDefs^[R.StructureKind].ObjectSheetIndex;
          SpriteDescriptorIndex := ObjectIndex;
          ElevationPixelOffset := R.ObjectElevation * 9 + Objects^[SpriteDescriptorIndex].Top;
          R.HalfWidth := Objects^[SpriteDescriptorIndex].HalfWidth;
          R.SpanWidth := (1 - R.RowParity * 2) *
            (32 - R.HalfWidth - Objects^[SpriteDescriptorIndex].UnsignedWidth * R.RowParity);
          R.DestinationY := R.ScreenY - ElevationPixelOffset;
          if R.DestinationY <= R.LimitY then
          begin
            BitBlt
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteDescriptorIndex].Height),
              BitmapCanvases.Values[RenderedObjectSheet],
              Objects^[SpriteDescriptorIndex].MaskX + (32 - R.HalfWidth) * R.RowParity,
              Objects^[SpriteDescriptorIndex].MaskY, SRCAND);
            BitBlt
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteDescriptorIndex].Height),
              BitmapCanvases.Values[RenderedObjectSheet],
              Objects^[SpriteDescriptorIndex].SourceX + (32 - R.HalfWidth) * R.RowParity,
              Objects^[SpriteDescriptorIndex].SourceY, SRCINVERT);
            RenderedTilePainted := 1;
          end;
          if Objects^[SpriteDescriptorIndex].Overlay >= 1 then
            if DATEN.OwnershipOverlayFlag <> 0 then
            begin
              Color := PlayerColors.Values[TileOwnerIdMap^[R.WorldX, R.WorldY]];
              ElevationPixelOffset :=
                R.ObjectElevation * 9 + R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].Top;
              R.HalfWidth := R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].HalfWidth;
              R.SpanWidth := (1 - R.RowParity * 2) * (32 - R.HalfWidth -
                R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].UnsignedWidth * R.RowParity);
              RenderedTileImageHeight := R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].Height;
              R.DestinationY := R.ScreenY - ElevationPixelOffset;
              if R.DestinationY <= R.LimitY then
              begin
                BitBlt
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].MaskX +
                    (32 - R.HalfWidth) * R.RowParity,
                  R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].MaskY, SRCAND);
                BitBlt
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].SourceX +
                    (32 - R.HalfWidth) * R.RowParity,
                  R.OwnerMarks^[Objects^[SpriteDescriptorIndex].Overlay, Color].SourceY, SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end
            else if DATEN.MapOverlayFlags[DATEN.MapOverlayRating] <> 0 then
            begin
              RatingBand := MinInt32(10, Integer(TileRatingMap^[R.WorldX, R.WorldY]) div 10);
              ElevationPixelOffset := R.ObjectElevation * 9 +
                R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].Top;
              R.HalfWidth := R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].HalfWidth;
              R.SpanWidth := (1 - R.RowParity * 2) * (32 - R.HalfWidth -
                R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].UnsignedWidth * R.RowParity);
              RenderedTileImageHeight := R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].Height;
              R.DestinationY := R.ScreenY - ElevationPixelOffset;
              if R.DestinationY <= R.LimitY then
              begin
                BitBlt
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].MaskX +
                    (32 - R.HalfWidth) * R.RowParity,
                  R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].MaskY, SRCAND);
                BitBlt
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, RenderedTileImageHeight), GroundAtlasDC,
                  R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].SourceX +
                    (32 - R.HalfWidth) * R.RowParity,
                  R.RatingMarks^[Objects^[SpriteDescriptorIndex].Overlay, RatingBand].SourceY, SRCPAINT);
                RenderedTilePainted := 1;
              end;
            end;
        end;
      end
      else
      begin
        R.DestinationY := R.ScreenY;
        if DATEN.StormSurgeActive <> 0 then R.DestinationY := R.DestinationY - 9;
        if R.DestinationY <= R.LimitY then
        begin
          BitBlt
            (MainMapCanvasHandle, R.ScreenX, R.DestinationY, RenderTileHalfWidths[R.RowParity],
            MinInt32(R.LimitY - R.DestinationY, 32), GroundAtlasDC,
            Integer(R.RowParity) * 32 + Roots.Graphic^.SourceX, Roots.Graphic^.SourceY, SRCPAINT);
          RenderedTilePainted := 1;
        end;
      end;
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + R.RowStepX^[MapFacing, R.RowParity];
      R.WorldY := R.WorldY + R.RowStepY^[MapFacing, R.RowParity];
      R.RowParity := 1 - R.RowParity;
    until (RenderedTilePainted = 0){$IFDEF PLUS} or (R.ScreenY >= BandBottom + ReachAbove){$ENDIF};
    for {$IFDEF WIN32}ExtraRowIndex{$ELSE}R.ExtraRowIndex{$ENDIF} := 1 to
      {$IFDEF PLUS}15 * (1 - RenderedTilePainted){$ELSE}15{$ENDIF} do
    begin
{$IFDEF WIN32}
      R.ExtraRowIndex := ExtraRowIndex;
{$ENDIF}
      if (R.WorldX >= 0) and (R.WorldY >= 0) and (R.WorldX <= MAP.LastMapTileIndex) and
        (R.WorldY <= MAP.LastMapTileIndex) then
      begin
        R.TerrainElevation := TerrainHeightMap^[R.WorldX, R.WorldY];
        R.StructureKind := StructureTileKindMap^[R.WorldX, R.WorldY];
        R.TileVariant := TileVisualVariantMap^[R.WorldX, R.WorldY];
        if R.StructureKind <> EmptyStructureTileKind then
        begin
          R.ObjectElevation := GetMaxCellHeight(R.WorldX, R.WorldY);
          SpriteDescriptorIndex :=
            TileDefs^[R.StructureKind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(PTileKindView(@R.StructureKind)^, R.TileVariant)) mod
            TileDefs^[R.StructureKind].FramePeriod;
          ElevationPixelOffset := R.ObjectElevation * 9 + Objects^[SpriteDescriptorIndex].Top;
          R.DestinationY := R.ScreenY - ElevationPixelOffset;
          if R.DestinationY <= R.LimitY then
          begin
            R.HalfWidth := Objects^[SpriteDescriptorIndex].HalfWidth;
            R.SpanWidth := (1 - R.RowParity * 2) *
              (32 - R.HalfWidth - Objects^[SpriteDescriptorIndex].UnsignedWidth * R.RowParity);
            RenderedObjectSheet := TileDefs^[R.StructureKind].ObjectSheetIndex;
            BitBlt
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
{$IFDEF PLUS}
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteDescriptorIndex].Height),
{$ELSE}
              R.LimitY - R.DestinationY,
{$ENDIF}
              BitmapCanvases.Values[RenderedObjectSheet],
              Objects^[SpriteDescriptorIndex].MaskX + (32 - R.HalfWidth) * R.RowParity,
              Objects^[SpriteDescriptorIndex].MaskY, SRCAND);
            BitBlt
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
{$IFDEF PLUS}
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteDescriptorIndex].Height),
{$ELSE}
              R.LimitY - R.DestinationY,
{$ENDIF}
              BitmapCanvases.Values[RenderedObjectSheet],
              Objects^[SpriteDescriptorIndex].SourceX + (32 - R.HalfWidth) * R.RowParity,
              Objects^[SpriteDescriptorIndex].SourceY, SRCPAINT);
          end;
        end;
      end;
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + R.RowStepX^[MapFacing, R.RowParity];
      R.WorldY := R.WorldY + R.RowStepY^[MapFacing, R.RowParity];
      R.RowParity := 1 - R.RowParity;
    end;
    R.ScreenX := R.ScreenX + 32;
    R.ColumnParity := 1 - R.ColumnParity;
  end;
{$IFDEF WIN32}
  RenderSpanWidth := R.SpanWidth;
  RenderHalfWidth := R.HalfWidth;
  RenderObjectElevation := R.ObjectElevation;
  RenderRowParity := R.RowParity;
  RenderColumnParity := R.ColumnParity;
  RenderExtraRowIndex := R.ExtraRowIndex;
  RenderColumnIndex := R.ColumnIndex;
  RenderScreenX := R.ScreenX;
  RenderScreenY := R.ScreenY;
  RenderDestinationY := R.DestinationY;
  RenderLimitY := R.LimitY;
  RenderWorldX := R.WorldX;
  RenderWorldY := R.WorldY;
  RenderGroundMaskPending := Ord(R.GroundMaskPending);
  RenderTerrainElevation := R.TerrainElevation;
  RenderSlopeKind := R.SlopeKind;
  RenderGroundKind := R.GroundKind;
  RenderStructureKind := R.StructureKind;
  RenderTileVariant := R.TileVariant;
{$ENDIF}
{$IFDEF PLUS}
  MAPRENDER.FlushPendingMask;
{$ENDIF}
  DATEN.ActorFrameEnabled := 1;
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
var
  Defs: PTileRenderDefinitions absolute TileRenderDefinitionsPtr;
  Objects: GFX.PAllocatedBuildingSpritePositions absolute BuildingPositionsPtr;
  Background: TTileDrawParametersView absolute DATEN.TerrainSlopeTableOffsets;

  function PictureTop(Kind, Variant: Byte): Integer;
  var
    Picture, Mark: ^GFX.TBuildingSpritePosition;
    I: Integer;
  begin
    Result := MaxInt32(Background.HeightBias, 32);
    if Kind = EmptyStructureTileKind then Exit;
    Variant := RotateTileKindAndFrame(PTileKindView(@Kind)^, Variant);
    Picture := @Objects^[Defs^[Kind].FirstObjectIndex + Variant mod Defs^[Kind].FramePeriod];
    Result := MaxInt32(Result, Picture^.Top);
    if (Picture^.Overlay < 1) or (DATEN.OwnershipOverlayFlag or DATEN.MapOverlayFlags[DATEN.MapOverlayRating] = 0) then Exit;
    { The marks of a building's size, of which it may lose one and get another. }
    Mark := RenderRatingMarkRectsPtr;
    Inc(Mark, (Picture^.Overlay - 1) * RatingMarkCount);
    for I := 1 to RatingMarkCount do
    begin
      Result := MaxInt32(Result, Mark^.Top);
      Inc(Mark);
    end;
    if DATEN.OwnershipOverlayFlag = 0 then Exit;
    Mark := RenderOwnerMarkRectsPtr;
    Inc(Mark, (Picture^.Overlay - 1) * OwnerMarkCount);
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
type
  PRatingMarkRectangleWords = ^TRatingMarkRectangleTableWords;
  POwnerMarkRectangleWords = ^TOwnerMarkRectangleTableWords;
var
  RotationIndex: ShortInt;
  TableRow, EntryIndex: Integer;
  RectangleWordIndex: ShortInt;
  RenderDataFile: Text;
  ByteValue: Byte;
  IntegerValue: Integer;
  SlopeRotations: PSlopeRotationRows absolute SlopeRotationTablePtr;
  RiverRotations: PRiverRotations absolute RotatedRiverTilesPtr;
  RoadRotations: PRoadRotations absolute RotatedRoadTilesPtr;
  RatingMarkRectangleWords: PRatingMarkRectangleWords absolute RenderRatingMarkRectsPtr;
  OwnerMarkRectangleWords: POwnerMarkRectangleWords absolute RenderOwnerMarkRectsPtr;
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
      SlopeRotations^[RotationIndex, TableRow] := ByteValue;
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
      RiverRotations^[RotationIndex, TableRow] := ByteValue;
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
      RoadRotations^[RotationIndex, TableRow] := ByteValue;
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
        RatingMarkRectangleWords^[TableRow, EntryIndex, RectangleWordIndex] := IntegerValue;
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
        OwnerMarkRectangleWords^[TableRow, EntryIndex, RectangleWordIndex] := IntegerValue;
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
