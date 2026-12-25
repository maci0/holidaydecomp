unit DARSTELL;
{ Pascal reconstruction of German code segment 10 (16036 bytes).
  Role: isometric map rendering, viewport scrolling and mode-bar buttons; tables from darstell.dat.
  Stock Printers code follows it in the native segment.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
{$IFDEF FREE_DATA}
{ The Win16 free-data build draws all terrain before the buildings. }
{$IFNDEF HD}
{$IFNDEF HD_WIN32}
{$DEFINE FREE_TERRAIN_PASS}
{$ENDIF}
{$ENDIF}
{$ENDIF}

interface

uses WinTypes, ExtCtrls, Graphics, Classes, SysUtils;

type
  PCharPointerSlot = ^PChar;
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
const
  { DrawInactiveModeButtons index that draws the whole mode bar inactive. }
  AllModeButtons = 23;

{$IFDEF HD}
var
  HDMapWidth, HDMapHeight, HDColumnInset, HDRowInset, HDLastColumn: Integer;
{$IFDEF HD_WIN32}
  MapRedrawn: Boolean; { the window may show an older map; FRAMES repaints it and clears this }
{$ENDIF}
{$IFDEF MULTIPLAYER}
{ Between these two, RedrawMapRect only notes its columns. The second draws each noted column once. }
procedure HoldMapColumns;
procedure DrawHeldMapColumns;
{$ENDIF}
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

{$IFDEF ENGLISH}
uses WINPROCS, {$IFDEF HD}{$IFDEF HD_WIN32}FRAMES, {$ENDIF}HDVIEW, {$ENDIF}
  DATEN, GFX, KOMPASS, START, MAP{$IFDEF HD_WIN32}, UIBASE{$ENDIF};
{$ELSE}
uses WinProcs, {$IFDEF HD}HDVIEW, {$ENDIF}DATEN, GFX, KOMPASS, START, MAP{$IFDEF HD_WIN32}, UIBASE{$ENDIF};
{$ENDIF}

const
  LastViewportColumn = 19;
  LastRotationIndex = 3;

type
  TMainModeImageView = packed record
    Prefix: array[0..{$IFDEF HD_WIN32}UIBASE.VclFormBytes + 3{$ELSE}383{$ENDIF}] of Byte;
    ButtonImage: TImage;
  end;
  PMainModeImageView = ^TMainModeImageView;
  TRowStepPairs = MAP.TViewportSteps;
  TColumnOffsetRows = MAP.TViewportColumnOffsets;
  TRowOffsetRows = MAP.TViewportRowOffsets;

{$IFDEF MULTIPLAYER}
var
  HoldingColumns: Boolean;
  HeldColumns: array[0..1023] of Boolean;
{$ENDIF}

{$IFDEF HD}
{ Every two columns repeat the native parity pattern one tile farther along each axis. }
procedure HDColumnOrigin(Column, Parity: Integer; var X, Y: Integer);
type
  PColumns = ^TColumnOffsetRows;
  PSteps = ^TRowStepPairs;
  function Offset(Columns: PColumns; Steps: PSteps): Integer;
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
  procedure Load(Kind: TMapAtlasKind; Original: Pointer; Name: string);
  begin
    LoadMapAtlas(Kind, Graphics.TBitmap(Original), Directory + Name);
  end;
begin
  if MapScale <> 2 then Exit;
  Directory := Copy(MAP.BitmapDirectory, 1, Length(MAP.BitmapDirectory) - 1) + '2\';
  Load(GroundMapAtlas, MAP.SharedBitmapSlots.GroundAtlasBitmap, 'GFXGROUN.BMP');
  Load(PalmMapAtlas, MAP.SharedBitmapSlots.PalmAtlasBitmap, 'GFXPALM2.BMP');
  Load(House1MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas1Bitmap, 'GFXHAUS1.BMP');
  Load(House5MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas5Bitmap, 'GFXHAUS5.BMP');
  Load(House6MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas6Bitmap, 'GFXHAUS6.BMP');
  Load(House9MapAtlas, MAP.SharedBitmapSlots.BuildingAtlas9Bitmap, 'GFXHAUS9.BMP');
  Load(GroundAnimationMapAtlas, MAP.AdditionalBitmapSlots.GroundAnimationBitmap, 'GROUNDAN.BMP');
  Load(GroundAnimation2MapAtlas, MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap, 'GRANIM2.BMP');
  Load(AutoMapAtlas, MAP.AdditionalBitmapSlots.AutoBitmap, 'AUTO.BMP');
  Load(FlightMapAtlas, MAP.SharedBitmapSlots.AircraftAtlasBitmap, 'GFXFLUG.BMP');
end;

procedure RefreshMapAtlasHandles;
begin
  if MapScale <> 2 then Exit;
  BindMapAtlasHandle(GroundMapAtlas, MAP.GroundAtlasDC);
  BindMapAtlasHandle(PalmMapAtlas, MAP.PalmAtlasDC);
  BindMapAtlasHandle(House1MapAtlas, MAP.HouseAtlasDC);
  BindMapAtlasHandle(House5MapAtlas, MAP.BitmapCanvases.Building5Canvas);
  BindMapAtlasHandle(House6MapAtlas, MAP.BitmapCanvases.Building6Canvas);
  BindMapAtlasHandle(House9MapAtlas, MAP.BitmapCanvases.Building9Canvas);
  BindMapAtlasHandle(GroundAnimationMapAtlas, MAP.BitmapCanvases.GroundAnimationCanvas);
  BindMapAtlasHandle(GroundAnimation2MapAtlas, MAP.BitmapCanvases.GroundAnimation2Canvas);
  BindMapAtlasHandle(AutoMapAtlas, MAP.BitmapCanvases.AutoCanvas);
  BindMapAtlasHandle(FlightMapAtlas, MAP.BitmapCanvases.FlightCanvas);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000a0002 }
procedure DrawActiveModeButton(ButtonIndex: ShortInt);
begin
  MAP.ModeButtonCanvasHandle := Graphics.TBitmap(MAP.SharedBitmapSlots.ButtonBitmap).Canvas.Handle;
  MAP.MainMapCanvasHandle := PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
  WinProcs.BitBlt(MAP.MainMapCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, 25, 25,
    MAP.ModeButtonCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000a0074 }
procedure DrawInactiveModeButtons(ButtonIndex: ShortInt);
begin
  if ButtonIndex = AllModeButtons then
  begin
    MAP.ModeButtonCanvasHandle := Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).Canvas.Handle;
    MAP.MainMapCanvasHandle := PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, 0, 0, 640, 25, MAP.ModeButtonCanvasHandle, 0, 0, SRCCOPY);
  end
  else
  begin
    MAP.ModeButtonCanvasHandle := Graphics.TBitmap(MAP.SharedBitmapSlots.DisabledButtonBitmap).Canvas.Handle;
    MAP.MainMapCanvasHandle := PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, 25, 25,
      MAP.ModeButtonCanvasHandle, DATEN.ModeBarGeometry.Bounds[ButtonIndex].Left, 0, SRCCOPY);
  end;
end;

{ ADDRESS: MAIN 0x000a0144 }
procedure ScrollMapView(X, Y: Integer);
type
  TScrollMapFormView = packed record
    Pad0: array[0..{$IFDEF HD_WIN32}UIBASE.VclFormBytes + 7{$ELSE}387{$ENDIF}] of Byte;
    Image: TImage;
  end;
  PScrollMapFormView = ^TScrollMapFormView;
  TRenderDimensions = packed record
    Pad0: array[0..17] of Byte;
    Width, Height: SmallInt;
  end;
var
  Dimensions: TRenderDimensions {$IFNDEF HD_WIN32}absolute DATEN.SlopeAndDisplayStorage{$ENDIF};
{$IFDEF HD}
  Across, Down, Pixels: Integer;
{$ENDIF}
begin
{$IFDEF HD}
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
    MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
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
{$IFDEF HD_WIN32}
  Dimensions.Width := DATEN.MapImageWidthWord;
  Dimensions.Height := DATEN.MapImageHeightWord;
{$ENDIF}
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
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Dimensions.Width - X * 32, Dimensions.Height,
              MainMapCanvasHandle, X * 32, 0, SRCCOPY);
            RedrawMapColumnRange(21 - X - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, X * (-32), 0, X * 32 + Dimensions.Width, Dimensions.Height,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, -X - 1);
          end;
        end
        else if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Dimensions.Width, Dimensions.Height - Y * 16,
              MainMapCanvasHandle, 0, Y * 16, SRCCOPY);
            RedrawBottomMapRows(Y + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, Y * (-16), Dimensions.Width, Y * 16 + Dimensions.Height,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(-Y);
          end;
        end
        else
          RenderFullMapView;
      1:
        if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y > 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Dimensions.Width - Y * 32, Dimensions.Height,
              MainMapCanvasHandle, Y * 32, 0, SRCCOPY);
            RedrawMapColumnRange(21 - Y - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, Y * (-32), 0, Y * 32 + Dimensions.Width, Dimensions.Height,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, -Y - 1);
          end;
        end
        else if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Dimensions.Width, X * 16 + Dimensions.Height,
              MainMapCanvasHandle, 0, X * (-16), SRCCOPY);
            RedrawBottomMapRows(-X + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, X * 16, Dimensions.Width, Dimensions.Height - X * 16,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(X);
          end;
        end
        else
          RenderFullMapView;
      2:
        if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, X * 32 + Dimensions.Width, Dimensions.Height,
              MainMapCanvasHandle, X * (-32), 0, SRCCOPY);
            RedrawMapColumnRange(X + 21 - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, X * 32, 0, Dimensions.Width - X * 32, Dimensions.Height,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, X - 1);
          end;
        end
        else if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Dimensions.Width, Y * 16 + Dimensions.Height,
              MainMapCanvasHandle, 0, Y * (-16), SRCCOPY);
            RedrawBottomMapRows(-Y + 1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, Y * 16, Dimensions.Width, Dimensions.Height - Y * 16,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(Y);
          end;
        end
        else
          RenderFullMapView;
      3:
        if (X = 0) and (Y <> 0) and (Abs(Y) < 23) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y < 0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, 0, Y * 32 + Dimensions.Width, Dimensions.Height,
              MainMapCanvasHandle, Y * (-32), 0, SRCCOPY);
            RedrawMapColumnRange(Y + 21 - 1 - 1, 20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, Y * 32, 0, Dimensions.Width - Y * 32, Dimensions.Height,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawMapColumnRange(0, Y - 1);
          end;
        end
        else if (Y = 0) and (X <> 0) and (Abs(X) < 18) then
        begin
          MainMapCanvasHandle := PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X > 0 then
            RenderFullMapView
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, 0, X * (-16), Dimensions.Width, X * 16 + Dimensions.Height,
              MainMapCanvasHandle, 0, 0, SRCCOPY);
            RedrawTopMapRows(-X);
          end;
        end
        else
          RenderFullMapView;
    end;
{$ENDIF}
end;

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

{ ADDRESS: MAIN 0x000a0997 }
function RotateTileKindAndFrame(var Tile: TTileKindView; Frame: Byte): Byte;
type
  TFourColumnFrameTable = array[0..3, 0..3] of Byte;
  TSixColumnFrameTable = array[0..3, 0..5] of Byte;
var
  FourColumnFrames: TFourColumnFrameTable absolute KOMPASS.FourColumnFrameRotationBytes;
  SixColumnFrames: TSixColumnFrameTable absolute KOMPASS.SixColumnFrameRotationBytes;
begin
  case Tile.Kind of
    11: RotateTileKindAndFrame := FourColumnFrames[MapFacing, Frame];
    52: RotateTileKindAndFrame := SixColumnFrames[MapFacing, Frame];
    MAP.CampingSiteTileKind, MAP.KioskTileKind, MAP.PalmTreeTileKind, MAP.ConstructionSiteTileKind,
      MAP.TouristTileKind: RotateTileKindAndFrame := Frame;
  else
    RotateTileKindAndFrame :=
      RotateTileFrameIndex(PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Tile.Kind].FootprintWidth,
        PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Tile.Kind].FootprintHeight,
        Frame mod PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Tile.Kind].FramePeriod);
    case MapFacing of
      1, 3: Tile.Kind := PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Tile.Kind].QuarterTurnKind;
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

{$F-}
{ ADDRESS: MAIN 0x000a0e68 }
procedure RenderMapColumns(First, Last, Shift: Integer);
type
  TMapColumnRenderState = packed record
    Tables: array[0..8] of Pointer;
    SpanWidth, HalfWidth: Word;
    ObjectElevation: Integer;
    RowParity: Word;
    ColumnParity, ExtraRowIndex, ColumnIndex: Integer;
    ScreenX: Word;
    ScreenY, DestinationY, LimitY, WorldX, WorldY: Integer;
    GroundMaskPending: Boolean;
    TerrainElevation, SlopeKind, GroundKind, StructureKind, TileVariant: Byte;
    RatingMarks, OwnerMarks: Pointer;
  end;
  TRenderRects = GFX.TBuildingSpritePosition;
  TRenderRectsArray = GFX.TAllocatedBuildingSpritePositions;
  PRenderRectsArray = ^TRenderRectsArray;
  PRenderRiverRotations = ^TRiverRotations;
  PRenderRoadRotations = ^TRoadRotations;
  TRenderColumnOffsets = MAP.TViewportColumnOffsets;
  PRenderColumnOffsets = ^TRenderColumnOffsets;
  TRenderRowOffsets = MAP.TViewportRowOffsets;
  PRenderRowOffsets = ^TRenderRowOffsets;
  TRenderSteps = MAP.TViewportSteps;
  PRenderSteps = ^TRenderSteps;
  TRenderOwnerRects = array[1..3, 1..8] of TRenderRects;
  PRenderOwnerRects = ^TRenderOwnerRects;
  TRenderRatingRects = array[1..3, 0..10] of TRenderRects;
  PRenderRatingRects = ^TRenderRatingRects;
  TGraphicPositionView = packed record
    Pad0: array[0..649] of Byte;
    SourceX, SourceY: SmallInt;
  end;
  PGraphicPositionView = ^TGraphicPositionView;
  TRenderResourceRoots = packed record
    Pad0: array[0..1] of Byte;
    Graphic: PGraphicPositionView;
    Ground: PGroundSpritePositions;
  end;
  TTerrainSprites = packed record
    Road: PRoadSpritePositions;
    River: PRiverSpritePositions;
  end;
  TRenderBackground = packed record
{$IFNDEF HD_WIN32}
    Pad0: array[0..1] of Byte;
{$ENDIF}
    SlopeTableOffsets: array[0..9] of Byte;
    RoofHeight, Reserved, SourceX, SourceY, MaskX, MaskY, Top: SmallInt;
  end;
  TRenderHalfWidths = packed record
    Pad0: array[0..137] of Byte;
    Values: array[0..1] of SmallInt;
  end;
  TPlayerColorView = packed record
    Pad0: array[0..2] of Byte;
    Values: array[0..8] of Byte;
  end;
  TRenderSize = packed record
{$IFNDEF HD_WIN32}
    Pad0: array[0..19] of Byte;
{$ENDIF}
    Height: SmallInt;
  end;
  TRenderImage = packed record
    Pad0: array[0..{$IFDEF HD_WIN32}UIBASE.VclFormBytes + 7{$ELSE}387{$ENDIF}] of Byte;
    Image: TImage;
  end;
  PRenderImage = ^TRenderImage;
  TRenderDCs = array[0..16] of HDC;
const
  GroundSpriteSizeCheck = 1 div Ord(SizeOf(TGroundSpritePositions) = SizeOf(MAP.TGroundPositionTable));
  RoadSpriteSizeCheck = 1 div Ord(SizeOf(TRoadSpritePositions) = SizeOf(MAP.TRoadPositionTable));
  RiverSpriteSizeCheck = 1 div Ord(SizeOf(TRiverSpritePositions) = SizeOf(MAP.TRiverPositionTable));
var
  StartRow: Integer;
{$IFDEF FREE_TERRAIN_PASS}
  BackdropOnly: Boolean;
{$ENDIF}
{$IFDEF HD_WIN32}
  ColumnIndex, ExtraRowIndex: Integer;
{$ENDIF}
  Color, RatingBand: Byte;
  ObjectIndex, GroundIndex: Integer;
  AllowGround, HasObject: Boolean;
  R: TMapColumnRenderState {$IFNDEF HD_WIN32}absolute SlopeRotationTablePtr{$ENDIF};
  Roots: TRenderResourceRoots absolute GraphicResourceStorage;
  Terrain: TTerrainSprites absolute TerrainPositionPointerStorage;
  Objects: PRenderRectsArray absolute BuildingPositionPointerStorage;
{$IFDEF HD_WIN32}
  Size: TRenderSize absolute DATEN.MapImageHeightWord;
  Background: TRenderBackground absolute DATEN.TerrainSlopeTableOffsets;
{$ELSE}
  Size: TRenderSize absolute DATEN.SlopeAndDisplayStorage;
  Background: TRenderBackground absolute DATEN.PadData1200_0000;
{$ENDIF}
  HalfWidths: TRenderHalfWidths absolute KOMPASS.Data1A00_0000;
  PlayerColors: TPlayerColorView absolute DATEN.EndingFinanceColorState;
  DCs: TRenderDCs absolute PalmAtlasDC;
  Painted: Byte absolute RenderedTilePaintedStorage;
  ObjectSheet: Word absolute RenderedObjectSheet;
  SpriteIndex: SmallInt absolute SpriteDescriptorIndex;
  ImageTop: SmallInt absolute ElevationPixelOffset;
  ImageHeight: SmallInt absolute RenderedTileImageHeightStorage;
begin
{$IFDEF HD_WIN32}
  { Win32 globals need not occupy consecutive addresses. }
  FillChar(R, SizeOf(R), 0);
  R.Tables[0] := SlopeRotationTablePtr;
  R.Tables[1] := RotatedRiverTilesPtr;
  R.Tables[2] := RotatedRoadTilesPtr;
  R.Tables[3] := RowStepXTablePtr;
  R.Tables[4] := RowStepYTablePtr;
{$IFNDEF HD}
  R.Tables[5] := ColumnTileXOffsetsPtr;
  R.Tables[6] := RowTileXOffsetsPtr;
  R.Tables[7] := ColumnTileYOffsetsPtr;
  R.Tables[8] := RowTileYOffsetsPtr;
{$ENDIF}
  R.RatingMarks := RenderRatingMarkRectsPtr;
  R.OwnerMarks := RenderOwnerMarkRectsPtr;
{$ENDIF}
  DATEN.ActorFrameEnabled := 0;
  CacheBitmapCanvasHandles;
{$IFDEF HD}
{$IFDEF HD_WIN32}
  MapRedrawn := True;
  FRAMES.DrawSoon;
{$ENDIF}
  RefreshMapAtlasHandles;
{$ENDIF}
  MainMapCanvasHandle := PRenderImage(MainScreenFormPtr)^.Image.Canvas.Handle;
  if Shift < 0 then
    R.LimitY := (-Shift) * 16
  else
{$IFDEF HD}
    R.LimitY := HDMapHeight;
{$ELSE}
    R.LimitY := Size.Height;
{$ENDIF}
  if Shift > 0 then
    StartRow := 26 - Shift
  else
    StartRow := 0;
  R.ScreenX := First * 32;
  R.ColumnParity := ((First mod 2) + Integer(ViewportParityBias)) mod 2;
{$IFDEF HD}
  MapSurfaceBlt(MainMapCanvasHandle, R.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
    R.LimitY - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS);
{$ELSE}
  if Shift < 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, 0, (Last + 1 - First) * 32, (-Shift) * 16,
      MainMapCanvasHandle, 0, 0, BLACKNESS)
  else if Shift > 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
      Size.Height - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS)
  else
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, 0, (Last + 1 - First) * 32, Size.Height,
      MainMapCanvasHandle, 0, 0, BLACKNESS);
{$ENDIF}
{$IFDEF FREE_TERRAIN_PASS}
  { Shared building frames can cover parts of adjacent tiles. }
  for BackdropOnly := True downto False do
  begin
    R.ScreenX := First * 32;
    R.ColumnParity := ((First mod 2) + Integer(ViewportParityBias)) mod 2;
{$ENDIF}
  for {$IFDEF HD_WIN32}ColumnIndex{$ELSE}R.ColumnIndex{$ENDIF} := First to Last do
  begin
{$IFDEF HD_WIN32}
    R.ColumnIndex := ColumnIndex;
{$ENDIF}
    R.ScreenY := StartRow * 16 + (-16);
{$IFDEF HD}
    HDColumnOrigin(R.ColumnIndex, R.ColumnParity, R.WorldX, R.WorldY);
{$ELSE}
    R.WorldX := PRenderColumnOffsets(R.Tables[5])^[MapFacing, R.ColumnParity, R.ColumnIndex] + ViewportOriginXSigned +
      PRenderRowOffsets(R.Tables[6])^[MapFacing, R.ColumnParity, StartRow];
    R.WorldY := PRenderColumnOffsets(R.Tables[7])^[MapFacing, R.ColumnParity, R.ColumnIndex] + ViewportOriginYSigned +
      PRenderRowOffsets(R.Tables[8])^[MapFacing, R.ColumnParity, StartRow];
{$ENDIF}
    R.RowParity := (1 - R.ColumnParity + StartRow) mod 2;
    R.GroundMaskPending := False;
    repeat
      Painted := 0;
      if (R.WorldX >= 0) and (R.WorldY >= 0) and (R.WorldX <= MAP.LastMapTileIndex) and (R.WorldY <= MAP.LastMapTileIndex) then
      begin
        R.TerrainElevation := GetViewCornerHeight(R.WorldX, R.WorldY);
        R.SlopeKind := PSlopeRotationRows(R.Tables[0])^[MapFacing, TerrainSlopeKindMap^[R.WorldX, R.WorldY]];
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
                    Integer(R.TileVariant) mod PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FramePeriod;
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
                    Integer(R.TileVariant) mod PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FramePeriod;
              end;
          end;
{$IFDEF FREE_DATA}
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
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(PTileKindView(@R.StructureKind)^, R.TileVariant)) mod
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FramePeriod;
          if Objects^[ObjectIndex].Ground = 1 then
            AllowGround := True
          else
            AllowGround := False;
        end;
{$IFDEF FREE_TERRAIN_PASS}
        if BackdropOnly then
        begin
          AllowGround := True;
          HasObject := False;
        end;
{$ENDIF}
        if AllowGround then
          if R.GroundKind >= FirstRoadTerrainKind then
          begin
            if R.GroundKind < FirstRiverBridgeTerrainKind then
            begin
              { The "+ 0" is kept: dropping it changes the generated code. }
              SpriteIndex := PRenderRoadRotations(R.Tables[2])^[MapFacing, R.GroundKind - FirstRoadTerrainKind + 0];
              R.DestinationY := R.ScreenY - Integer(R.TerrainElevation) * 9 - DATEN.TerrainSlopeHeights.Values[R.SlopeKind];
              if R.DestinationY <= R.LimitY then
              begin
{$IFNDEF FREE_TERRAIN_PASS}
                if R.GroundMaskPending {$IFDEF HD}or FixTerrainMasks{$ENDIF} then
{$ENDIF}
                begin
                  {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                    (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                    MinInt32(R.LimitY - R.DestinationY, Terrain.Road^[SpriteIndex].Height), GroundAtlasDC,
                    Terrain.Road^[SpriteIndex].MaskX + Integer(R.RowParity) * 32, Terrain.Road^[SpriteIndex].MaskY, SRCAND);
                  R.GroundMaskPending := False;
                end;
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                  MinInt32(R.LimitY - R.DestinationY, Terrain.Road^[SpriteIndex].Height), GroundAtlasDC,
                  Terrain.Road^[SpriteIndex].ImageX + Integer(R.RowParity) * 32, Terrain.Road^[SpriteIndex].ImageY, SRCPAINT);
                Painted := 1;
              end;
            end
            else if R.GroundKind <= LastRiverTerrainKind then
            begin
              SpriteIndex := PRenderRiverRotations(R.Tables[1])^[MapFacing, R.GroundKind - FirstRiverBridgeTerrainKind];
              R.DestinationY := R.ScreenY - Integer(R.TerrainElevation) * 9 - DATEN.TerrainSlopeHeights.Values[R.SlopeKind];
              if R.DestinationY <= R.LimitY then
              begin
{$IFNDEF FREE_TERRAIN_PASS}
                if R.GroundMaskPending {$IFDEF HD}or FixTerrainMasks{$ENDIF} then
{$ENDIF}
                begin
                  {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                    (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                    MinInt32(R.LimitY - R.DestinationY, Terrain.River^[SpriteIndex].Height), GroundAtlasDC,
                    Terrain.River^[SpriteIndex].MaskX + Integer(R.RowParity) * 32, Terrain.River^[SpriteIndex].MaskY, SRCAND);
                  R.GroundMaskPending := False;
                end;
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                  MinInt32(R.LimitY - R.DestinationY, Terrain.River^[SpriteIndex].Height), GroundAtlasDC,
                  Terrain.River^[SpriteIndex].ImageX + Integer(R.RowParity) * 32,
                  Terrain.River^[SpriteIndex].ImageY, SRCPAINT);
                Painted := 1;
              end;
            end;
          end
          else
          begin
            GroundIndex := Background.SlopeTableOffsets[R.GroundKind] + R.SlopeKind;
            if R.StructureKind = EmptyStructureTileKind then
              SpriteIndex := Integer(PGroundFrameEntries(GroundNumberTablePtr)^[GroundIndex].FirstSprite) + R.TileVariant
            else
              SpriteIndex := Integer(PGroundFrameEntries(GroundNumberTablePtr)^[GroundIndex].FirstSprite) +
                Integer(R.TileVariant) div PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FramePeriod;
            ImageTop := Integer(R.TerrainElevation) * 9 + DATEN.TerrainSlopeHeights.Values[R.SlopeKind];
            R.DestinationY := R.ScreenY - ImageTop;
            if R.DestinationY <= R.LimitY then
            begin
              { Clear overlapping edges before compositing replacement terrain. }
{$IFDEF HD}
              if R.GroundMaskPending or FixTerrainMasks then
{$ELSE}
{$IFNDEF FREE_TERRAIN_PASS}
              if R.GroundMaskPending then
{$ENDIF}
{$ENDIF}
              begin
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                  MinInt32(Roots.Ground^[SpriteIndex].Height, R.LimitY - R.DestinationY), GroundAtlasDC,
                  Roots.Ground^[SpriteIndex].MaskX + Integer(R.RowParity) * 32, Roots.Ground^[SpriteIndex].MaskY, SRCAND);
                R.GroundMaskPending := False;
              end;
              {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                MinInt32(Roots.Ground^[SpriteIndex].Height, R.LimitY - R.DestinationY), GroundAtlasDC,
                Roots.Ground^[SpriteIndex].ImageX + Integer(R.RowParity) * 32, Roots.Ground^[SpriteIndex].ImageY, SRCPAINT);
              Painted := 1;
            end;
          end;
        if HasObject then
        begin
          R.ObjectElevation := GetMaxCellHeight(R.WorldX, R.WorldY);
          if (R.SlopeKind <> FlatTerrainSlopeKind) and (Objects^[ObjectIndex].Roof = 1) then
          begin
            ImageTop := R.ObjectElevation * 9 + Background.Top;
            if R.TerrainElevation = R.ObjectElevation then
              ImageHeight := Background.RoofHeight - 9
            else
              ImageHeight := Background.RoofHeight;
            R.DestinationY := R.ScreenY - ImageTop;
            if R.DestinationY <= R.LimitY then
            begin
              {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                MinInt32(R.LimitY - R.DestinationY, ImageHeight), HouseAtlasDC, Integer(R.RowParity) * 32 + Background.MaskX,
                Background.MaskY, SRCAND);
              {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
                MinInt32(R.LimitY - R.DestinationY, ImageHeight), HouseAtlasDC, Integer(R.RowParity) * 32 + Background.SourceX,
                Background.SourceY, SRCPAINT);
              R.GroundMaskPending := True;
              Painted := 1;
            end;
          end;
          ObjectSheet := PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].ObjectSheetIndex;
          SpriteIndex := ObjectIndex;
          ImageTop := R.ObjectElevation * 9 + Objects^[SpriteIndex].Top;
          R.HalfWidth := Objects^[SpriteIndex].HalfWidth;
          R.SpanWidth := (1 - R.RowParity * 2) * (32 - R.HalfWidth - Objects^[SpriteIndex].UnsignedWidth * R.RowParity);
          R.DestinationY := R.ScreenY - ImageTop;
          if R.DestinationY <= R.LimitY then
          begin
            {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteIndex].Height), DCs[ObjectSheet],
              Objects^[SpriteIndex].MaskX + (32 - R.HalfWidth) * R.RowParity, Objects^[SpriteIndex].MaskY, SRCAND);
            {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteIndex].Height), DCs[ObjectSheet],
              Objects^[SpriteIndex].SourceX + (32 - R.HalfWidth) * R.RowParity, Objects^[SpriteIndex].SourceY, SRCINVERT);
            Painted := 1;
          end;
          if Objects^[SpriteIndex].Overlay >= 1 then
            if DATEN.OwnershipOverlayFlag <> 0 then
            begin
              Color := PlayerColors.Values[TileOwnerIdMap^[R.WorldX, R.WorldY]];
              ImageTop := R.ObjectElevation * 9 + PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].Top;
              R.HalfWidth := PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].HalfWidth;
              R.SpanWidth := (1 - R.RowParity * 2) * (32 - R.HalfWidth -
                PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].UnsignedWidth * R.RowParity);
              ImageHeight := PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].Height;
              R.DestinationY := R.ScreenY - ImageTop;
              if R.DestinationY <= R.LimitY then
              begin
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, ImageHeight), GroundAtlasDC,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].MaskX +
                    (32 - R.HalfWidth) * R.RowParity,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].MaskY, SRCAND);
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, ImageHeight), GroundAtlasDC,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].SourceX +
                    (32 - R.HalfWidth) * R.RowParity,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[SpriteIndex].Overlay, Color].SourceY, SRCPAINT);
                Painted := 1;
              end;
            end
            else if DATEN.MapOverlayFlags[1] <> 0 then
            begin
              RatingBand := MinInt32(10, Integer(TileRatingMap^[R.WorldX, R.WorldY]) div 10);
              ImageTop := R.ObjectElevation * 9 +
                PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].Top;
              R.HalfWidth := PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].HalfWidth;
              R.SpanWidth := (1 - R.RowParity * 2) * (32 - R.HalfWidth -
                PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].UnsignedWidth * R.RowParity);
              ImageHeight := PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].Height;
              R.DestinationY := R.ScreenY - ImageTop;
              if R.DestinationY <= R.LimitY then
              begin
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, ImageHeight), GroundAtlasDC,
                  PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].MaskX +
                    (32 - R.HalfWidth) * R.RowParity,
                  PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].MaskY, SRCAND);
                {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
                  (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
                  MinInt32(R.LimitY - R.DestinationY, ImageHeight), GroundAtlasDC,
                  PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].SourceX +
                    (32 - R.HalfWidth) * R.RowParity,
                  PRenderRatingRects(R.RatingMarks)^[Objects^[SpriteIndex].Overlay, RatingBand].SourceY, SRCPAINT);
                Painted := 1;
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
          {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
            (MainMapCanvasHandle, R.ScreenX, R.DestinationY, HalfWidths.Values[R.RowParity],
            MinInt32(R.LimitY - R.DestinationY, 32), GroundAtlasDC,
            Integer(R.RowParity) * 32 + Roots.Graphic^.SourceX, Roots.Graphic^.SourceY, SRCPAINT);
          Painted := 1;
        end;
      end;
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + PRenderSteps(R.Tables[3])^[MapFacing, R.RowParity];
      R.WorldY := R.WorldY + PRenderSteps(R.Tables[4])^[MapFacing, R.RowParity];
      R.RowParity := 1 - R.RowParity;
    until Painted = 0;
{$IFDEF FREE_TERRAIN_PASS}
    if not BackdropOnly then
{$ENDIF}
    for {$IFDEF HD_WIN32}ExtraRowIndex{$ELSE}R.ExtraRowIndex{$ENDIF} := 1 to 15 do
    begin
{$IFDEF HD_WIN32}
      R.ExtraRowIndex := ExtraRowIndex;
{$ENDIF}
      if (R.WorldX >= 0) and (R.WorldY >= 0) and (R.WorldX <= MAP.LastMapTileIndex) and (R.WorldY <= MAP.LastMapTileIndex) then
      begin
        R.TerrainElevation := TerrainHeightMap^[R.WorldX, R.WorldY];
        R.StructureKind := StructureTileKindMap^[R.WorldX, R.WorldY];
        R.TileVariant := TileVisualVariantMap^[R.WorldX, R.WorldY];
        if R.StructureKind <> EmptyStructureTileKind then
        begin
          R.ObjectElevation := GetMaxCellHeight(R.WorldX, R.WorldY);
          SpriteIndex :=
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(PTileKindView(@R.StructureKind)^, R.TileVariant)) mod
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].FramePeriod;
          ImageTop := R.ObjectElevation * 9 + Objects^[SpriteIndex].Top;
          R.DestinationY := R.ScreenY - ImageTop;
          if R.DestinationY <= R.LimitY then
          begin
            R.HalfWidth := Objects^[SpriteIndex].HalfWidth;
            R.SpanWidth := (1 - R.RowParity * 2) * (32 - R.HalfWidth - Objects^[SpriteIndex].UnsignedWidth * R.RowParity);
            ObjectSheet := PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.StructureKind].ObjectSheetIndex;
            {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
{$IFDEF FREE_DATA}
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteIndex].Height),
{$ELSE}
              R.LimitY - R.DestinationY,
{$ENDIF}
              DCs[ObjectSheet], Objects^[SpriteIndex].MaskX + (32 - R.HalfWidth) * R.RowParity,
              Objects^[SpriteIndex].MaskY, SRCAND);
            {$IFDEF HD}MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}
              (MainMapCanvasHandle, (1 - R.RowParity) * R.HalfWidth + R.ScreenX, R.DestinationY, R.SpanWidth,
{$IFDEF FREE_DATA}
              MinInt32(R.LimitY - R.DestinationY, Objects^[SpriteIndex].Height),
{$ELSE}
              R.LimitY - R.DestinationY,
{$ENDIF}
              DCs[ObjectSheet], Objects^[SpriteIndex].SourceX + (32 - R.HalfWidth) * R.RowParity,
              Objects^[SpriteIndex].SourceY, SRCPAINT);
          end;
        end;
      end;
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + PRenderSteps(R.Tables[3])^[MapFacing, R.RowParity];
      R.WorldY := R.WorldY + PRenderSteps(R.Tables[4])^[MapFacing, R.RowParity];
      R.RowParity := 1 - R.RowParity;
    end;
    R.ScreenX := R.ScreenX + 32;
    R.ColumnParity := 1 - R.ColumnParity;
  end;
{$IFDEF FREE_TERRAIN_PASS}
  end;
{$ENDIF}
{$IFDEF HD_WIN32}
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
  DATEN.ActorFrameEnabled := 1;
end;

{ ADDRESS: MAIN 0x000a21b7 }
function IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight,
  UpperBoundHeight: Integer): Boolean;
begin
{$IFDEF HD}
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

{ ADDRESS: MAIN 0x000a21f9 }
procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);
var
  Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight: Integer;
  ViewX: SmallInt absolute ViewportOriginX;
  ViewY: SmallInt absolute ViewportOriginY;
  ViewBias: SmallInt absolute ViewportParityBias;
begin
  case Byte(DATEN.MapFacing) of
    0:
      begin
        FirstColumn := TileX - ViewX - (TileY - ViewY) + ViewBias - TileHeight;
        LastColumn := FirstColumn + TileWidth + TileHeight - 1;
        LowerRow := TileX - ViewX + TileY - ViewY + 1;
        UpperRow := LowerRow + TileWidth + TileHeight - 1 - 1;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
      end;
    2:
      begin
        Projection := TileX - ViewX - (TileY - ViewY) + ViewBias - TileHeight;
        FirstColumn := LastViewportColumn - (Projection + TileWidth + TileHeight - 1);
        LastColumn := LastViewportColumn - Projection;
        Projection := TileX - ViewX + TileY - ViewY + 1;
        UpperRow := 26 - Projection;
        LowerRow := 26 - (Projection + TileWidth + TileHeight - 1 - 1);
        LowerBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY + TileHeight - 1);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    1:
      begin
        FirstColumn := TileX - ViewX + (TileY - ViewY) - 1;
        LastColumn := FirstColumn + TileWidth + TileHeight - 1;
        Projection := TileX - ViewX - (TileY - ViewY) + ViewBias - TileHeight;
        UpperRow := 19 - Projection;
        LowerRow := UpperRow - TileWidth - TileHeight + 1;
        LowerBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY + TileHeight - 1);
      end;
    3:
      begin
        Projection := TileX - ViewX + (TileY - ViewY) - 1;
        FirstColumn := 25 - (Projection + TileWidth + TileHeight - 1);
        LastColumn := 25 - Projection;
        Projection := TileX - ViewX - (TileY - ViewY) + ViewBias - TileHeight;
        LowerRow := Projection;
        UpperRow := Projection + TileWidth + TileHeight - 1;
        LowerBoundHeight := GetMaxCellHeight(TileX + TileWidth - 1, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY + TileHeight - 1);
      end;
  end;
  if IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight) then
    RedrawMapColumnRange(FirstColumn, LastColumn);
end;

{ ADDRESS: MAIN 0x000a245b }
function IsMapTileVisible(TileX, TileY: Integer): Boolean;
var
  Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight: Integer;
  ViewX: SmallInt absolute ViewportOriginX;
  ViewY: SmallInt absolute ViewportOriginY;
  ViewBias: SmallInt absolute ViewportParityBias;
begin
  case Byte(DATEN.MapFacing) of
    0:
      begin
        FirstColumn := TileX - ViewX - (TileY - ViewY) + ViewBias - 1;
        LastColumn := FirstColumn + 1;
        LowerRow := TileX - ViewX + TileY - ViewY + 1;
        UpperRow := LowerRow;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    2:
      begin
        Projection := TileX - ViewX - (TileY - ViewY) + ViewBias - 1;
        FirstColumn := LastViewportColumn - (Projection + 1);
        LastColumn := LastViewportColumn - Projection;
        Projection := TileX - ViewX + TileY - ViewY + 1;
        UpperRow := 26 - Projection;
        LowerRow := 26 - Projection;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    1:
      begin
        FirstColumn := TileX - ViewX + (TileY - ViewY) - 1;
        LastColumn := FirstColumn + 1;
        Projection := TileX - ViewX - (TileY - ViewY) + ViewBias - 1;
        UpperRow := 19 - Projection;
        LowerRow := UpperRow - 1;
        LowerBoundHeight := GetMaxCellHeight(TileX, TileY);
        UpperBoundHeight := GetMaxCellHeight(TileX, TileY);
      end;
    3:
      begin
        Projection := TileX - ViewX + (TileY - ViewY) - 1;
        FirstColumn := 25 - (Projection + 1);
        LastColumn := 25 - Projection;
        Projection := TileX - ViewX - (TileY - ViewY) + ViewBias - 1;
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

{ ADDRESS: MAIN 0x000a264d }
procedure RedrawMapBetweenPoints(FirstX, FirstY, LastX, LastY: Integer);
begin
  RedrawMapRect(Word(MinInt32(FirstX, LastX)), Word(MinInt32(FirstY, LastY)),
    Abs(FirstX - LastX) + 1, Abs(FirstY - LastY) + 1);
end;

{ ADDRESS: MAIN 0x000a2697 }
procedure RedrawBottomMapRows(RowCount: Integer);
begin
  if RowCount > 0 then
    RenderMapColumns(0, LastViewportColumn, RowCount);
end;

{ ADDRESS: MAIN 0x000a26ae }
procedure RedrawTopMapRows(RowCount: Integer);
begin
  if RowCount > 0 then
    RenderMapColumns(0, LastViewportColumn, -RowCount);
end;

{ ADDRESS: MAIN 0x000a26c8 }
procedure RedrawMapColumnRange(FirstColumn, LastColumn: Integer);
begin
{$IFDEF HD}
  Inc(FirstColumn, HDColumnInset);
  Inc(LastColumn, HDColumnInset);
{$IFDEF MULTIPLAYER}
  if HoldingColumns then
  begin
    for FirstColumn := MaxInt32(FirstColumn, 0) to MinInt32(LastColumn, HDLastColumn) do HeldColumns[FirstColumn] := True;
    Exit;
  end;
{$ENDIF}
  if (LastColumn >= 0) and (FirstColumn <= HDLastColumn) then
    RenderMapColumns(MaxInt32(FirstColumn, 0), MinInt32(LastColumn, HDLastColumn), 0);
{$ELSE}
  if (LastColumn >= 0) and (FirstColumn <= LastViewportColumn) then
    RenderMapColumns(Word(MaxInt32(FirstColumn, 0)), Word(MinInt32(LastColumn, LastViewportColumn)), 0);
{$ENDIF}
end;

{$IFDEF MULTIPLAYER}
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
    while (Last <= HDLastColumn) and HeldColumns[Last] do
    begin
      HeldColumns[Last] := False;
      Inc(Last);
    end;
    if Last > First then RenderMapColumns(First, Last - 1, 0);
    First := Last + 1;
  end;
end;

{$ENDIF}
{ ADDRESS: MAIN 0x000a2700 }
procedure RenderFullMapView;
begin
{$IFDEF HD}
  RenderMapColumns(0, HDLastColumn, 0);
{$ELSE}
  RenderMapColumns(0, LastViewportColumn, 0);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000a271b }
procedure LoadRenderTablesFromFile;
type
  PRiverRotationRows = ^TRiverRotations;
  PRoadRotationRows = ^TRoadRotations;
  PRowStepPairs = ^TRowStepPairs;
  PColumnOffsetRows = ^TColumnOffsetRows;
  PRowOffsetRows = ^TRowOffsetRows;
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
  RiverRotations: PRiverRotationRows absolute RotatedRiverTilesPtr;
  RoadRotations: PRoadRotationRows absolute RotatedRoadTilesPtr;
  RowStepsX: PRowStepPairs absolute RowStepXTablePtr;
  RowStepsY: PRowStepPairs absolute RowStepYTablePtr;
  ColumnOffsetsX: PColumnOffsetRows absolute ColumnTileXOffsetsPtr;
  RowOffsetsX: PRowOffsetRows absolute RowTileXOffsetsPtr;
  ColumnOffsetsY: PColumnOffsetRows absolute ColumnTileYOffsetsPtr;
  RowOffsetsY: PRowOffsetRows absolute RowTileYOffsetsPtr;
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
      RowStepsX^[RotationIndex, TableRow] := IntegerValue;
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
      RowStepsY^[RotationIndex, TableRow] := IntegerValue;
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
        ColumnOffsetsX^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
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
        RowOffsetsX^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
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
        ColumnOffsetsY^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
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
        RowOffsetsY^[RotationIndex, TableRow, EntryIndex] := IntegerValue;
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

{ ADDRESS: MAIN 0x000a2d4c }
procedure AllocateAndLoadRenderTables;
begin
  GetMem(RenderRatingMarkRectsPtr, SizeOf(TRatingMarkRectangleTableWords));
  GetMem(RenderOwnerMarkRectsPtr, SizeOf(TOwnerMarkRectangleTableWords));
  GetMem(SlopeRotationTablePtr, SizeOf(TSlopeRotationRows));
  GetMem(RotatedRiverTilesPtr, SizeOf(TRiverRotations));
  GetMem(RotatedRoadTilesPtr, SizeOf(TRoadRotations));
  GetMem(RowStepXTablePtr, SizeOf(TRowStepPairs));
  GetMem(RowStepYTablePtr, SizeOf(TRowStepPairs));
  GetMem(ColumnTileXOffsetsPtr, SizeOf(TColumnOffsetRows));
  GetMem(RowTileXOffsetsPtr, SizeOf(TRowOffsetRows));
  GetMem(ColumnTileYOffsetsPtr, SizeOf(TColumnOffsetRows));
  GetMem(RowTileYOffsetsPtr, SizeOf(TRowOffsetRows));
  LoadRenderTablesFromFile;
{$IFDEF HD}
  LoadMapArt;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000a2df8 }
procedure FreeRenderTables;
begin
{$IFDEF HD}
  ReleaseMapAtlases;
{$ENDIF}
  FreeMem(SlopeRotationTablePtr, SizeOf(TSlopeRotationRows));
  FreeMem(RotatedRiverTilesPtr, SizeOf(TRiverRotations));
  FreeMem(RotatedRoadTilesPtr, SizeOf(TRoadRotations));
  FreeMem(RowStepXTablePtr, SizeOf(TRowStepPairs));
  FreeMem(RowStepYTablePtr, SizeOf(TRowStepPairs));
  FreeMem(ColumnTileXOffsetsPtr, SizeOf(TColumnOffsetRows));
  FreeMem(RowTileXOffsetsPtr, SizeOf(TRowOffsetRows));
  FreeMem(ColumnTileYOffsetsPtr, SizeOf(TColumnOffsetRows));
  FreeMem(RowTileYOffsetsPtr, SizeOf(TRowOffsetRows));
  FreeMem(RenderRatingMarkRectsPtr, SizeOf(TRatingMarkRectangleTableWords));
  FreeMem(RenderOwnerMarkRectsPtr, SizeOf(TOwnerMarkRectangleTableWords));
end;

{ ADDRESS: MAIN 0x000a2eaa }
procedure WriteRenderState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, SlopeRotationTablePtr^, SizeOf(TSlopeRotationRows));
  BlockWrite(StateFile, RotatedRiverTilesPtr^, SizeOf(TRiverRotations));
  BlockWrite(StateFile, RotatedRoadTilesPtr^, SizeOf(TRoadRotations));
  BlockWrite(StateFile, RowStepXTablePtr^, SizeOf(TRowStepPairs));
  BlockWrite(StateFile, RowStepYTablePtr^, SizeOf(TRowStepPairs));
  BlockWrite(StateFile, ColumnTileXOffsetsPtr^, SizeOf(TColumnOffsetRows));
  BlockWrite(StateFile, RowTileXOffsetsPtr^, SizeOf(TRowOffsetRows));
  BlockWrite(StateFile, ColumnTileYOffsetsPtr^, SizeOf(TColumnOffsetRows));
  BlockWrite(StateFile, RowTileYOffsetsPtr^, SizeOf(TRowOffsetRows));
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

{ ADDRESS: MAIN 0x000a313a }
procedure ReadRenderState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, SlopeRotationTablePtr^, SizeOf(TSlopeRotationRows));
  BlockRead(StateFile, RotatedRiverTilesPtr^, SizeOf(TRiverRotations));
  BlockRead(StateFile, RotatedRoadTilesPtr^, SizeOf(TRoadRotations));
  BlockRead(StateFile, RowStepXTablePtr^, SizeOf(TRowStepPairs));
  BlockRead(StateFile, RowStepYTablePtr^, SizeOf(TRowStepPairs));
  BlockRead(StateFile, ColumnTileXOffsetsPtr^, SizeOf(TColumnOffsetRows));
  BlockRead(StateFile, RowTileXOffsetsPtr^, SizeOf(TRowOffsetRows));
  BlockRead(StateFile, ColumnTileYOffsetsPtr^, SizeOf(TColumnOffsetRows));
  BlockRead(StateFile, RowTileYOffsetsPtr^, SizeOf(TRowOffsetRows));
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
{$IFDEF FREE_DATA}
  { Saved maps retain the graphics tables of the pack that created them. }
  LoadRenderTablesFromFile;
{$ENDIF}
end;
end.
