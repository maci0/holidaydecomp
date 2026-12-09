unit DARSTELL;
{ Pascal reconstruction of German code segment 10 (16036 bytes).
  Role: isometric map rendering, viewport scrolling and mode-bar buttons; tables from darstell.dat.
  Stock Printers code follows it in the native segment.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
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
    FirstObjectIndex: Integer;
    FootprintWidth, FootprintWidthHighByte, FootprintHeight, FootprintHeightHighByte: Byte;
    VariantSpan: Integer;
    FramePeriod: Integer;
    ObjectSheetIndex: Word;
  end;
  TTileRenderDefinitions = array[0..255] of TTileRenderDefinitionView;
  PTileRenderDefinitions = ^TTileRenderDefinitions;
  TSlopeRotationRows = array[0..3, 0..18] of Byte;
  TUpperGroundRotations = array[0..3, 0..39] of Byte;
  TLowerGroundRotations = array[0..3, 0..44] of Byte;
  TGroundSpritePosition = packed record
    Height, ImageX, ImageY, Width, MaskX, MaskY: Integer;
  end;
  TGroupSpritePositions = array[0..140] of TGroundSpritePosition;
  PGroupSpritePositions = ^TGroupSpritePositions;
  TRoadSpritePositions = array[0..44] of TGroundSpritePosition;
  PRoadSpritePositions = ^TRoadSpritePositions;
  TRiverSpritePositions = array[0..39] of TGroundSpritePosition;
  PRiverSpritePositions = ^TRiverSpritePositions;
  TDamageRectangleTableWords = array[1..3, 0..10, 0..11] of Integer;
  TOwnerMarkRectangleTableWords = array[1..3, 1..8, 0..11] of Integer;
  PSlopeRotationRows = ^TSlopeRotationRows;
const
  { DrawInactiveModeButtons index that draws the whole mode bar inactive. }
  AllModeButtons = 23;

procedure DrawActiveModeButton(Index: ShortInt);
procedure DrawInactiveModeButtons(Index: ShortInt);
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
uses WINPROCS, DATEN, GFX, KOMPASS, START, MAP;
{$ELSE}
uses WinProcs, DATEN, GFX, KOMPASS, START, MAP;
{$ENDIF}

const
  LastViewportColumn = 19;
  LastRotationIndex = 3;

type
  PBitmapReference = ^Pointer;
  TMainModeImageView = packed record
    Prefix: array[0..383] of Byte;
    ButtonImage: TImage;
  end;
  PMainModeImageView = ^TMainModeImageView;
  TUpperGroundRotationRows = TUpperGroundRotations;
  TLowerGroundRotationRows = TLowerGroundRotations;
  TRowStepPairs = MAP.TViewportSteps;
  TColumnOffsetRows = MAP.TViewportColumnOffsets;
  TRowOffsetRows = MAP.TViewportRowOffsets;
  TDamageRectangleWords = TDamageRectangleTableWords;
  TOwnerMarkRectangleWords = TOwnerMarkRectangleTableWords;

{ ADDRESS: MAIN 0x000a0002 }
procedure DrawActiveModeButton(Index: ShortInt);
begin
  MAP.ModeButtonCanvasHandle := TBitmap(PBitmapReference(@MAP.SharedBitmapSlots.ButtonBitmap)^).Canvas.Handle;
  MAP.MainMapCanvasHandle := PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
  WinProcs.BitBlt(MAP.MainMapCanvasHandle, DATEN.ModeBarGeometry.Bounds[Index].Left, 0, 25, 25,
    MAP.ModeButtonCanvasHandle, DATEN.ModeBarGeometry.Bounds[Index].Left, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000a0074 }
procedure DrawInactiveModeButtons(Index: ShortInt);
begin
  if Index = AllModeButtons then
  begin
    MAP.ModeButtonCanvasHandle := TBitmap(PBitmapReference(@MAP.SharedBitmapSlots.DisabledButtonBitmap)^).Canvas.Handle;
    MAP.MainMapCanvasHandle := PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, 0, 0, 640, 25, MAP.ModeButtonCanvasHandle, 0, 0, SRCCOPY);
  end
  else
  begin
    MAP.ModeButtonCanvasHandle := TBitmap(PBitmapReference(@MAP.SharedBitmapSlots.DisabledButtonBitmap)^).Canvas.Handle;
    MAP.MainMapCanvasHandle := PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, DATEN.ModeBarGeometry.Bounds[Index].Left, 0, 25, 25,
      MAP.ModeButtonCanvasHandle, DATEN.ModeBarGeometry.Bounds[Index].Left, 0, SRCCOPY);
  end;
end;

{ ADDRESS: MAIN 0x000a0144 }
procedure ScrollMapView(X, Y: Integer);
type
  TScrollMapFormView = packed record
    Pad0: array[0..387] of Byte;
    Image: TImage;
  end;
  PScrollMapFormView = ^TScrollMapFormView;
  TRenderDimensions = packed record
    Pad0: array[0..17] of Byte;
    Width, Height: Integer;
  end;
var
  Dimensions: TRenderDimensions absolute DATEN.SlopeAndDisplayStorage;
begin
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
    Span, HalfWidth: Word;
    ObjectElevation: Integer;
    Parity: Word;
    ColumnParity, ExtraRow, Column: Integer;
    ScreenX: Word;
    ScreenY, DestY, LimitY, WorldX, WorldY: Integer;
    GroundMaskPending: Boolean;
    TerrainElevation, SlopeKind, GroundKind, Kind, Phase: Byte;
    Damage, OwnerMarks: Pointer;
  end;
  TRenderRects = GFX.TBuildingSpritePosition;
  TRenderRectsArray = GFX.TAllocatedBuildingSpritePositions;
  PRenderRectsArray = ^TRenderRectsArray;
  PRenderGroupSprites = PGroupSpritePositions;
  PRenderRoadSprites = PRoadSpritePositions;
  PRenderRiverSprites = PRiverSpritePositions;
  TRenderBases = MAP.TGroundFrameEntries;
  PRenderBases = ^TRenderBases;
  TRenderSlopeRotations = TSlopeRotationRows;
  PRenderSlopeRotations = ^TRenderSlopeRotations;
  TRenderUpperGroundRotations = TUpperGroundRotations;
  PRenderUpperGroundRotations = ^TRenderUpperGroundRotations;
  TRenderLowerGroundRotations = TLowerGroundRotations;
  PRenderLowerGroundRotations = ^TRenderLowerGroundRotations;
  TRenderColumnOffsets = MAP.TViewportColumnOffsets;
  PRenderColumnOffsets = ^TRenderColumnOffsets;
  TRenderRowOffsets = MAP.TViewportRowOffsets;
  PRenderRowOffsets = ^TRenderRowOffsets;
  TRenderSteps = MAP.TViewportSteps;
  PRenderSteps = ^TRenderSteps;
  TRenderOwnerRects = array[1..3, 1..8] of TRenderRects;
  PRenderOwnerRects = ^TRenderOwnerRects;
  TRenderDamageRects = array[1..3, 0..10] of TRenderRects;
  PRenderDamageRects = ^TRenderDamageRects;
  TGraphicPositionView = packed record
    Pad0: array[0..649] of Byte;
    SourceX, SourceY: Integer;
  end;
  PGraphicPositionView = ^TGraphicPositionView;
  TRenderResourceRoots = packed record
    Pad0: array[0..1] of Byte;
    Graphic: PGraphicPositionView;
    Group: PRenderGroupSprites;
  end;
  TTerrainSprites = packed record
    Road: PRenderRoadSprites;
    River: PRenderRiverSprites;
  end;
  TRenderBackground = packed record
    Pad0: array[0..1] of Byte;
    SlopeTableOffsets: array[0..9] of Byte;
    RoofHeight, Reserved, SourceX, SourceY, MaskX, MaskY, Top: Integer;
  end;
  TRenderHalfWidths = packed record
    Pad0: array[0..137] of Byte;
    Values: array[0..1] of Integer;
  end;
  TPlayerColorView = packed record
    Pad0: array[0..2] of Byte;
    Values: array[0..8] of Byte;
  end;
  TRenderSize = packed record
    Pad0: array[0..19] of Byte;
    Height: Integer;
  end;
  TRenderImage = packed record
    Pad0: array[0..387] of Byte;
    Image: TImage;
  end;
  PRenderImage = ^TRenderImage;
  TRenderDCs = array[0..16] of Word;
const
  GroupSpriteSizeCheck = 1 div Ord(SizeOf(TGroupSpritePositions) = SizeOf(MAP.TGroupPositionTable));
  RoadSpriteSizeCheck = 1 div Ord(SizeOf(TRoadSpritePositions) = SizeOf(MAP.TRoadPositionTable));
  RiverSpriteSizeCheck = 1 div Ord(SizeOf(TRiverSpritePositions) = SizeOf(MAP.TRiverPositionTable));
var
  StartRow: Integer;
{$IFDEF FREE_DATA}
  BackdropOnly: Boolean;
{$ENDIF}
  Color, Level: Byte;
  ObjectIndex, GroundIndex: Integer;
  AllowGround, HasObject: Boolean;
  R: TMapColumnRenderState absolute SlopeRotationTablePtr;
  Roots: TRenderResourceRoots absolute GraphicResourceStorage;
  Terrain: TTerrainSprites absolute TerrainPositionPointerStorage;
  Objects: PRenderRectsArray absolute BuildingPositionPointerStorage;
  Size: TRenderSize absolute DATEN.SlopeAndDisplayStorage;
  Background: TRenderBackground absolute DATEN.PadData1200_0000;
  HalfWidths: TRenderHalfWidths absolute KOMPASS.Data1A00_0000;
  PlayerColors: TPlayerColorView absolute DATEN.EndingFinanceColorState;
  DCs: TRenderDCs absolute PalmAtlasDC;
  Painted: Byte absolute RenderedTilePaintedStorage;
  ObjectSheet: Word absolute RenderedObjectSheet;
  TileIndex: Integer absolute SpriteDescriptorIndex;
  ImageTop: Integer absolute ElevationPixelOffset;
  ImageHeight: Integer absolute RenderedTileImageHeightStorage;
begin
  DATEN.ActorFrameEnabled := 0;
  CacheBitmapCanvasHandles;
  MainMapCanvasHandle := PRenderImage(MainScreenFormPtr)^.Image.Canvas.Handle;
  if Shift < 0 then
    R.LimitY := (-Shift) * 16
  else
    R.LimitY := Size.Height;
  if Shift > 0 then
    StartRow := 26 - Shift
  else
    StartRow := 0;
  R.ScreenX := First * 32;
  R.ColumnParity := ((First mod 2) + Integer(ViewportParityBias)) mod 2;
  if Shift < 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, 0, (Last + 1 - First) * 32, (-Shift) * 16,
      MainMapCanvasHandle, 0, 0, BLACKNESS)
  else if Shift > 0 then
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, StartRow * 16, (Last + 1 - First) * 32,
      Size.Height - StartRow * 16, MainMapCanvasHandle, 0, 0, BLACKNESS)
  else
    WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, 0, (Last + 1 - First) * 32, Size.Height,
      MainMapCanvasHandle, 0, 0, BLACKNESS);
{$IFDEF FREE_DATA}
  { Shared building frames can cover parts of adjacent tiles. }
  for BackdropOnly := True downto False do
  begin
    R.ScreenX := First * 32;
    R.ColumnParity := ((First mod 2) + Integer(ViewportParityBias)) mod 2;
{$ENDIF}
  for R.Column := First to Last do
  begin
    R.ScreenY := StartRow * 16 + (-16);
    R.WorldX := PRenderColumnOffsets(R.Tables[5])^[MapFacing, R.ColumnParity, R.Column] + ViewportOriginXSigned +
      PRenderRowOffsets(R.Tables[6])^[MapFacing, R.ColumnParity, StartRow];
    R.WorldY := PRenderColumnOffsets(R.Tables[7])^[MapFacing, R.ColumnParity, R.Column] + ViewportOriginYSigned +
      PRenderRowOffsets(R.Tables[8])^[MapFacing, R.ColumnParity, StartRow];
    R.Parity := (1 - R.ColumnParity + StartRow) mod 2;
    R.GroundMaskPending := False;
    repeat
      Painted := 0;
      if (R.WorldX >= 0) and (R.WorldY >= 0) and (R.WorldX <= MAP.LastMapTileIndex) and (R.WorldY <= MAP.LastMapTileIndex) then
      begin
        R.TerrainElevation := GetViewCornerHeight(R.WorldX, R.WorldY);
        R.SlopeKind := PRenderSlopeRotations(R.Tables[0])^[MapFacing, TerrainSlopeKindMap^[R.WorldX, R.WorldY]];
        R.GroundKind := TerrainBaseKindMap^[R.WorldX, R.WorldY];
        R.Kind := StructureTileKindMap^[R.WorldX, R.WorldY];
        R.Phase := TileVisualVariantMap^[R.WorldX, R.WorldY];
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
                  R.SlopeKind := 16;
                end;
                if R.Kind <> PalmTreeTileKind then
                begin
                  R.Phase := 0;
                  R.Kind := 255;
                end
                else
                  R.Phase := Integer(R.Phase) mod PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FramePeriod;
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
                if R.Kind <> PalmTreeTileKind then
                begin
                  R.Phase := 0;
                  R.Kind := 255;
                end
                else
                  R.Phase := Integer(R.Phase) mod PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FramePeriod;
              end;
          end;
{$IFDEF FREE_DATA}
        if (R.GroundKind >= FirstBridgeSpanTerrainKind) and (R.GroundKind <= LastBridgeSpanTerrainKind) then
          R.GroundKind := WaterTerrainKind;
{$ENDIF}
        if R.Kind = 255 then
        begin
          AllowGround := True;
          HasObject := False;
        end
        else
        begin
          HasObject := True;
          ObjectIndex :=
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(PTileKindView(@R.Kind)^, R.Phase)) mod
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FramePeriod;
          if Objects^[ObjectIndex].Ground = 1 then
            AllowGround := True
          else
            AllowGround := False;
        end;
{$IFDEF FREE_DATA}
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
              TileIndex := PRenderLowerGroundRotations(R.Tables[2])^[MapFacing, R.GroundKind - FirstRoadTerrainKind + 0];
              R.DestY := R.ScreenY - Integer(R.TerrainElevation) * 9 - DATEN.TerrainSlopeHeights.Values[R.SlopeKind];
              if R.DestY <= R.LimitY then
              begin
                if R.GroundMaskPending then
                begin
                  WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                    MinInt32(R.LimitY - R.DestY, Terrain.Road^[TileIndex].Height), GroundAtlasDC,
                    Terrain.Road^[TileIndex].MaskX + Integer(R.Parity) * 32, Terrain.Road^[TileIndex].MaskY, SRCAND);
                  R.GroundMaskPending := False;
                end;
                WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                  MinInt32(R.LimitY - R.DestY, Terrain.Road^[TileIndex].Height), GroundAtlasDC,
                  Terrain.Road^[TileIndex].ImageX + Integer(R.Parity) * 32, Terrain.Road^[TileIndex].ImageY, SRCPAINT);
                Painted := 1;
              end;
            end
            else if R.GroundKind <= LastRiverTerrainKind then
            begin
              TileIndex := PRenderUpperGroundRotations(R.Tables[1])^[MapFacing, R.GroundKind - FirstRiverBridgeTerrainKind];
              R.DestY := R.ScreenY - Integer(R.TerrainElevation) * 9 - DATEN.TerrainSlopeHeights.Values[R.SlopeKind];
              if R.DestY <= R.LimitY then
              begin
                if R.GroundMaskPending then
                begin
                  WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                    MinInt32(R.LimitY - R.DestY, Terrain.River^[TileIndex].Height), GroundAtlasDC,
                    Terrain.River^[TileIndex].MaskX + Integer(R.Parity) * 32, Terrain.River^[TileIndex].MaskY, SRCAND);
                  R.GroundMaskPending := False;
                end;
                WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                  MinInt32(R.LimitY - R.DestY, Terrain.River^[TileIndex].Height), GroundAtlasDC,
                  Terrain.River^[TileIndex].ImageX + Integer(R.Parity) * 32, Terrain.River^[TileIndex].ImageY, SRCPAINT);
                Painted := 1;
              end;
            end;
          end
          else
          begin
            GroundIndex := Background.SlopeTableOffsets[R.GroundKind] + R.SlopeKind;
            if R.Kind = 255 then
              TileIndex := Integer(PRenderBases(GroundNumberTablePtr)^[GroundIndex].FirstSprite) + R.Phase
            else
              TileIndex := Integer(PRenderBases(GroundNumberTablePtr)^[GroundIndex].FirstSprite) +
                Integer(R.Phase) div PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FramePeriod;
            ImageTop := Integer(R.TerrainElevation) * 9 + DATEN.TerrainSlopeHeights.Values[R.SlopeKind];
            R.DestY := R.ScreenY - ImageTop;
            if R.DestY <= R.LimitY then
            begin
              { Clear overlapping edges before compositing replacement terrain. }
{$IFNDEF FREE_DATA}
              if R.GroundMaskPending then
{$ENDIF}
              begin
                WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                  MinInt32(Roots.Group^[TileIndex].Height, R.LimitY - R.DestY), GroundAtlasDC,
                  Roots.Group^[TileIndex].MaskX + Integer(R.Parity) * 32, Roots.Group^[TileIndex].MaskY, SRCAND);
                R.GroundMaskPending := False;
              end;
              WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                MinInt32(Roots.Group^[TileIndex].Height, R.LimitY - R.DestY), GroundAtlasDC,
                Roots.Group^[TileIndex].ImageX + Integer(R.Parity) * 32, Roots.Group^[TileIndex].ImageY, SRCPAINT);
              Painted := 1;
            end;
          end;
        if HasObject then
        begin
          R.ObjectElevation := GetMaxCellHeight(R.WorldX, R.WorldY);
          if (R.SlopeKind <> 16) and (Objects^[ObjectIndex].Roof = 1) then
          begin
            ImageTop := R.ObjectElevation * 9 + Background.Top;
            if R.TerrainElevation = R.ObjectElevation then
              ImageHeight := Background.RoofHeight - 9
            else
              ImageHeight := Background.RoofHeight;
            R.DestY := R.ScreenY - ImageTop;
            if R.DestY <= R.LimitY then
            begin
              WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                MinInt32(R.LimitY - R.DestY, ImageHeight), HouseAtlasDC, Integer(R.Parity) * 32 + Background.MaskX,
                Background.MaskY, SRCAND);
              WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
                MinInt32(R.LimitY - R.DestY, ImageHeight), HouseAtlasDC, Integer(R.Parity) * 32 + Background.SourceX,
                Background.SourceY, SRCPAINT);
              R.GroundMaskPending := True;
              Painted := 1;
            end;
          end;
          ObjectSheet := PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].ObjectSheetIndex;
          TileIndex := ObjectIndex;
          ImageTop := R.ObjectElevation * 9 + Objects^[TileIndex].Top;
          R.HalfWidth := Objects^[TileIndex].HalfWidth;
          R.Span := (1 - R.Parity * 2) * (32 - R.HalfWidth - Objects^[TileIndex].Width2 * R.Parity);
          R.DestY := R.ScreenY - ImageTop;
          if R.DestY <= R.LimitY then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
              MinInt32(R.LimitY - R.DestY, Objects^[TileIndex].Height), DCs[ObjectSheet],
              Objects^[TileIndex].MaskX + (32 - R.HalfWidth) * R.Parity, Objects^[TileIndex].MaskY, SRCAND);
            WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
              MinInt32(R.LimitY - R.DestY, Objects^[TileIndex].Height), DCs[ObjectSheet],
              Objects^[TileIndex].SourceX + (32 - R.HalfWidth) * R.Parity, Objects^[TileIndex].SourceY,
              SRCINVERT);
            Painted := 1;
          end;
          if Objects^[TileIndex].Overlay >= 1 then
            if DATEN.OwnershipOverlayFlag <> 0 then
            begin
              Color := PlayerColors.Values[TileOwnerIdMap^[R.WorldX, R.WorldY]];
              ImageTop := R.ObjectElevation * 9 + PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].Top;
              R.HalfWidth := PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].HalfWidth;
              R.Span := (1 - R.Parity * 2) * (32 - R.HalfWidth -
                PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].Width2 * R.Parity);
              ImageHeight := PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].Height;
              R.DestY := R.ScreenY - ImageTop;
              if R.DestY <= R.LimitY then
              begin
                WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
                  MinInt32(R.LimitY - R.DestY, ImageHeight), GroundAtlasDC,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].MaskX + (32 - R.HalfWidth) * R.Parity,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].MaskY, SRCAND);
                WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
                  MinInt32(R.LimitY - R.DestY, ImageHeight), GroundAtlasDC,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].SourceX +
                    (32 - R.HalfWidth) * R.Parity,
                  PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay, Color].SourceY, SRCPAINT);
                Painted := 1;
              end;
            end
            else if DATEN.MapOverlayFlags[1] <> 0 then
            begin
              Level := MinInt32(10, Integer(TileRatingMap^[R.WorldX, R.WorldY]) div 10);
              ImageTop := R.ObjectElevation * 9 + PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].Top;
              R.HalfWidth := PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].HalfWidth;
              R.Span := (1 - R.Parity * 2) * (32 - R.HalfWidth -
                PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].Width2 * R.Parity);
              ImageHeight := PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].Height;
              R.DestY := R.ScreenY - ImageTop;
              if R.DestY <= R.LimitY then
              begin
                WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
                  MinInt32(R.LimitY - R.DestY, ImageHeight), GroundAtlasDC,
                  PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].MaskX + (32 - R.HalfWidth) * R.Parity,
                  PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].MaskY, SRCAND);
                WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
                  MinInt32(R.LimitY - R.DestY, ImageHeight), GroundAtlasDC,
                  PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].SourceX + (32 - R.HalfWidth) * R.Parity,
                  PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay, Level].SourceY, SRCPAINT);
                Painted := 1;
              end;
            end;
        end;
      end
      else
      begin
        R.DestY := R.ScreenY;
        if DATEN.StormSurgeActive <> 0 then R.DestY := R.DestY - 9;
        if R.DestY <= R.LimitY then
        begin
          WinProcs.BitBlt(MainMapCanvasHandle, R.ScreenX, R.DestY, HalfWidths.Values[R.Parity],
            MinInt32(R.LimitY - R.DestY, 32), GroundAtlasDC,
            Integer(R.Parity) * 32 + Roots.Graphic^.SourceX, Roots.Graphic^.SourceY, SRCPAINT);
          Painted := 1;
        end;
      end;
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + PRenderSteps(R.Tables[3])^[MapFacing, R.Parity];
      R.WorldY := R.WorldY + PRenderSteps(R.Tables[4])^[MapFacing, R.Parity];
      R.Parity := 1 - R.Parity;
    until Painted = 0;
{$IFDEF FREE_DATA}
    if not BackdropOnly then
{$ENDIF}
    for R.ExtraRow := 1 to 15 do
    begin
      if (R.WorldX >= 0) and (R.WorldY >= 0) and (R.WorldX <= MAP.LastMapTileIndex) and (R.WorldY <= MAP.LastMapTileIndex) then
      begin
        R.TerrainElevation := TerrainHeightMap^[R.WorldX, R.WorldY];
        R.Kind := StructureTileKindMap^[R.WorldX, R.WorldY];
        R.Phase := TileVisualVariantMap^[R.WorldX, R.WorldY];
        if R.Kind <> 255 then
        begin
          R.ObjectElevation := GetMaxCellHeight(R.WorldX, R.WorldY);
          TileIndex :=
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FirstObjectIndex +
            Integer(RotateTileKindAndFrame(PTileKindView(@R.Kind)^, R.Phase)) mod
            PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].FramePeriod;
          ImageTop := R.ObjectElevation * 9 + Objects^[TileIndex].Top;
          R.DestY := R.ScreenY - ImageTop;
          if R.DestY <= R.LimitY then
          begin
            R.HalfWidth := Objects^[TileIndex].HalfWidth;
            R.Span := (1 - R.Parity * 2) * (32 - R.HalfWidth - Objects^[TileIndex].Width2 * R.Parity);
            ObjectSheet := PTileRenderDefinitions(TileRenderDefinitionsPtr)^[R.Kind].ObjectSheetIndex;
            WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
{$IFDEF FREE_DATA}
              MinInt32(R.LimitY - R.DestY, Objects^[TileIndex].Height),
{$ELSE}
              R.LimitY - R.DestY,
{$ENDIF}
              DCs[ObjectSheet], Objects^[TileIndex].MaskX + (32 - R.HalfWidth) * R.Parity, Objects^[TileIndex].MaskY, SRCAND);
            WinProcs.BitBlt(MainMapCanvasHandle, (1 - R.Parity) * R.HalfWidth + R.ScreenX, R.DestY, R.Span,
{$IFDEF FREE_DATA}
              MinInt32(R.LimitY - R.DestY, Objects^[TileIndex].Height),
{$ELSE}
              R.LimitY - R.DestY,
{$ENDIF}
              DCs[ObjectSheet], Objects^[TileIndex].SourceX + (32 - R.HalfWidth) * R.Parity,
              Objects^[TileIndex].SourceY, SRCPAINT);
          end;
        end;
      end;
      R.ScreenY := R.ScreenY + 16;
      R.WorldX := R.WorldX + PRenderSteps(R.Tables[3])^[MapFacing, R.Parity];
      R.WorldY := R.WorldY + PRenderSteps(R.Tables[4])^[MapFacing, R.Parity];
      R.Parity := 1 - R.Parity;
    end;
    R.ScreenX := R.ScreenX + 32;
    R.ColumnParity := 1 - R.ColumnParity;
  end;
{$IFDEF FREE_DATA}
  end;
{$ENDIF}
  DATEN.ActorFrameEnabled := 1;
end;

{ ADDRESS: MAIN 0x000a21b7 }
function IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight,
  UpperBoundHeight: Integer): Boolean;
begin
  IsProjectedMapRangeVisible :=
    (FirstColumn <= LastViewportColumn) and (LastColumn >= 0) and
    (((UpperBoundHeight * 9) div 32) + 1 <= UpperRow) and (((LowerBoundHeight * 9) div 32) + 42 >= LowerRow);
end;
{$F+}

{ ADDRESS: MAIN 0x000a21f9 }
procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);
var
  Projection, FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight, UpperBoundHeight: Integer;
  ViewX: Integer absolute ViewportOriginX;
  ViewY: Integer absolute ViewportOriginY;
  ViewBias: Integer absolute ViewportParityBias;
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
  ViewX: Integer absolute ViewportOriginX;
  ViewY: Integer absolute ViewportOriginY;
  ViewBias: Integer absolute ViewportParityBias;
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
  if (LastColumn >= 0) and (FirstColumn <= LastViewportColumn) then
    RenderMapColumns(Word(MaxInt32(FirstColumn, 0)), Word(MinInt32(LastColumn, LastViewportColumn)), 0);
end;

{ ADDRESS: MAIN 0x000a2700 }
procedure RenderFullMapView;
begin
  RenderMapColumns(0, LastViewportColumn, 0);
end;

{ ADDRESS: MAIN 0x000a271b }
procedure LoadRenderTablesFromFile;
type
  PUpperGroundRotationRows = ^TUpperGroundRotationRows;
  PLowerGroundRotationRows = ^TLowerGroundRotationRows;
  PRowStepPairs = ^TRowStepPairs;
  PColumnOffsetRows = ^TColumnOffsetRows;
  PRowOffsetRows = ^TRowOffsetRows;
  PDamageRectangleWords = ^TDamageRectangleWords;
  POwnerMarkRectangleWords = ^TOwnerMarkRectangleWords;
var
  RotationIndex: ShortInt;
  TableRow, EntryIndex: Integer;
  RectangleWordIndex: ShortInt;
  RenderDataFile: Text;
  ByteValue: Byte;
  IntegerValue: Integer;
  SlopeRotations: PSlopeRotationRows absolute SlopeRotationTablePtr;
  UpperGroundRotations: PUpperGroundRotationRows absolute RotatedUpperGroundTilesPtr;
  LowerGroundRotations: PLowerGroundRotationRows absolute RotatedLowerGroundTilesPtr;
  RowStepsX: PRowStepPairs absolute RowStepXTablePtr;
  RowStepsY: PRowStepPairs absolute RowStepYTablePtr;
  ColumnOffsetsX: PColumnOffsetRows absolute ColumnTileXOffsetsPtr;
  RowOffsetsX: PRowOffsetRows absolute RowTileXOffsetsPtr;
  ColumnOffsetsY: PColumnOffsetRows absolute ColumnTileYOffsetsPtr;
  RowOffsetsY: PRowOffsetRows absolute RowTileYOffsetsPtr;
  DamageRectangleWords: PDamageRectangleWords absolute RenderDamageRectsPtr;
  OwnerMarkRectangleWords: POwnerMarkRectangleWords absolute RenderOwnerMarkRectsPtr;
  DataDirectory: string[144] absolute GameDataPathHead;
begin
  {$I-}
  Assign(RenderDataFile, DataDirectory + 'darstell.dat');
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
      UpperGroundRotations^[RotationIndex, TableRow] := ByteValue;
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
      LowerGroundRotations^[RotationIndex, TableRow] := ByteValue;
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
        DamageRectangleWords^[TableRow, EntryIndex, RectangleWordIndex] := IntegerValue;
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
  GetMem(RenderDamageRectsPtr, SizeOf(TDamageRectangleWords));
  GetMem(RenderOwnerMarkRectsPtr, SizeOf(TOwnerMarkRectangleWords));
  GetMem(SlopeRotationTablePtr, SizeOf(TSlopeRotationRows));
  GetMem(RotatedUpperGroundTilesPtr, SizeOf(TUpperGroundRotationRows));
  GetMem(RotatedLowerGroundTilesPtr, SizeOf(TLowerGroundRotationRows));
  GetMem(RowStepXTablePtr, SizeOf(TRowStepPairs));
  GetMem(RowStepYTablePtr, SizeOf(TRowStepPairs));
  GetMem(ColumnTileXOffsetsPtr, SizeOf(TColumnOffsetRows));
  GetMem(RowTileXOffsetsPtr, SizeOf(TRowOffsetRows));
  GetMem(ColumnTileYOffsetsPtr, SizeOf(TColumnOffsetRows));
  GetMem(RowTileYOffsetsPtr, SizeOf(TRowOffsetRows));
  LoadRenderTablesFromFile;
end;

{ ADDRESS: MAIN 0x000a2df8 }
procedure FreeRenderTables;
begin
  FreeMem(SlopeRotationTablePtr, SizeOf(TSlopeRotationRows));
  FreeMem(RotatedUpperGroundTilesPtr, SizeOf(TUpperGroundRotationRows));
  FreeMem(RotatedLowerGroundTilesPtr, SizeOf(TLowerGroundRotationRows));
  FreeMem(RowStepXTablePtr, SizeOf(TRowStepPairs));
  FreeMem(RowStepYTablePtr, SizeOf(TRowStepPairs));
  FreeMem(ColumnTileXOffsetsPtr, SizeOf(TColumnOffsetRows));
  FreeMem(RowTileXOffsetsPtr, SizeOf(TRowOffsetRows));
  FreeMem(ColumnTileYOffsetsPtr, SizeOf(TColumnOffsetRows));
  FreeMem(RowTileYOffsetsPtr, SizeOf(TRowOffsetRows));
  FreeMem(RenderDamageRectsPtr, SizeOf(TDamageRectangleWords));
  FreeMem(RenderOwnerMarkRectsPtr, SizeOf(TOwnerMarkRectangleWords));
end;

{ ADDRESS: MAIN 0x000a2eaa }
procedure WriteRenderState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, SlopeRotationTablePtr^, SizeOf(TSlopeRotationRows));
  BlockWrite(StateFile, RotatedUpperGroundTilesPtr^, SizeOf(TUpperGroundRotationRows));
  BlockWrite(StateFile, RotatedLowerGroundTilesPtr^, SizeOf(TLowerGroundRotationRows));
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
  BlockWrite(StateFile, RenderDamageRectsPtr^, SizeOf(TDamageRectangleWords));
  BlockWrite(StateFile, RenderOwnerMarkRectsPtr^, SizeOf(TOwnerMarkRectangleWords));
  {$I+}
end;

{ ADDRESS: MAIN 0x000a313a }
procedure ReadRenderState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, SlopeRotationTablePtr^, SizeOf(TSlopeRotationRows));
  BlockRead(StateFile, RotatedUpperGroundTilesPtr^, SizeOf(TUpperGroundRotationRows));
  BlockRead(StateFile, RotatedLowerGroundTilesPtr^, SizeOf(TLowerGroundRotationRows));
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
  BlockRead(StateFile, RenderDamageRectsPtr^, SizeOf(TDamageRectangleWords));
  BlockRead(StateFile, RenderOwnerMarkRectsPtr^, SizeOf(TOwnerMarkRectangleWords));
  {$I+}
{$IFDEF FREE_DATA}
  { Saved maps retain the graphics tables of the pack that created them. }
  LoadRenderTablesFromFile;
{$ENDIF}
end;
end.
