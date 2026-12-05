unit DARSTELL;
{ Reconstructed Pascal unit for German code segment 10 (16036 bytes).
  Role: darstell.dat, links TPrinter (Printers unit).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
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
    QuarterTurnKind, UnresolvedKindByte3, UnresolvedKindByte4, UnresolvedKindByte5: Byte;
    FootprintWidth, UnresolvedWidthNeighbor, FootprintHeight, UnresolvedHeightNeighbor: Byte;
    UnresolvedBeforeFramePeriod: array[0..1] of Byte;
    FramePeriod: Integer;
    Rest: array[0..1] of Byte;
  end;
  TTileRenderDefinitions = array[0..255] of TTileRenderDefinitionView;
  PTileRenderDefinitions = ^TTileRenderDefinitions;
procedure DrawActiveModeButton(Index: ShortInt);
procedure DrawInactiveModeButtons(Index: ShortInt);
procedure ScrollMapView(X,Y:Integer);
function GetViewCornerHeight(X, Y: Integer): Byte;
function RotateTileKindAndFrame(var Tile: TTileKindView; Frame: Byte): Byte;
procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);
function IsMapTileVisible(TileX,TileY:Integer):Boolean;
procedure RedrawMapBetweenPoints(FirstX, FirstY, LastX, LastY: Integer);
procedure RedrawBottomMapRows(RowCount: Integer);
procedure RedrawTopMapRows(RowCount: Integer);
procedure RedrawMapColumnRange(FirstColumn, LastColumn: Integer);
procedure RenderFullMapView;
procedure LoadRenderTablesFromFile;
procedure AllocateAndLoadRenderTables;
procedure FreeRenderTables;
procedure WriteRenderState(var StateFile:File);
procedure ReadRenderState(var StateFile:File);


implementation

{$IFDEF ENGLISH}
uses WINPROCS, DATEN, GFX, KOMPASS, START, MAP;
{$ELSE}
uses WinProcs, DATEN, GFX, KOMPASS, START, MAP;
{$ENDIF}


{ ADDRESS: MAIN 0x000a0002 }
procedure DrawActiveModeButton(Index: ShortInt);
type
  PBitmapReference=^Pointer;
  TMainModeImageView=packed record Prefix:array[0..383]of Byte;ButtonImage:TImage;end;
  PMainModeImageView=^TMainModeImageView;
begin
  MAP.ModeButtonCanvasHandle:=TBitmap(PBitmapReference(@MAP.SharedBitmapSlots.ButtonBitmap)^).Canvas.Handle;
  MAP.MainMapCanvasHandle:=PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
  BitBlt(MAP.MainMapCanvasHandle,DATEN.ModeBarGeometry.Bounds[Index].Left,0,25,25,
    MAP.ModeButtonCanvasHandle,DATEN.ModeBarGeometry.Bounds[Index].Left,0,SRCCOPY);
end;


{ ADDRESS: MAIN 0x000a0074 }
procedure DrawInactiveModeButtons(Index: ShortInt);
const AllModeButtons=23;
type
  PBitmapReference=^Pointer;
  TMainModeImageView=packed record Prefix:array[0..383]of Byte;ButtonImage:TImage;end;
  PMainModeImageView=^TMainModeImageView;
begin
  if Index=AllModeButtons then
  begin
    MAP.ModeButtonCanvasHandle:=TBitmap(PBitmapReference(@MAP.SharedBitmapSlots.DisabledButtonBitmap)^).Canvas.Handle;
    MAP.MainMapCanvasHandle:=PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    BitBlt(MAP.MainMapCanvasHandle,0,0,640,25,MAP.ModeButtonCanvasHandle,0,0,SRCCOPY);
  end
  else
  begin
    MAP.ModeButtonCanvasHandle:=TBitmap(PBitmapReference(@MAP.SharedBitmapSlots.DisabledButtonBitmap)^).Canvas.Handle;
    MAP.MainMapCanvasHandle:=PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    BitBlt(MAP.MainMapCanvasHandle,DATEN.ModeBarGeometry.Bounds[Index].Left,0,25,25,
      MAP.ModeButtonCanvasHandle,DATEN.ModeBarGeometry.Bounds[Index].Left,0,SRCCOPY);
  end;
end;


{ ADDRESS: MAIN 0x000a0144 }
procedure ScrollMapView(X,Y:Integer);
type
  TScrollMapFormView=packed record
    Pad0:array[0..387]of Byte;
    Image:TImage;
  end;
  PScrollMapFormView=^TScrollMapFormView;
  TRenderDimensions=packed record
    Pad0:array[0..17]of Byte;
    Width,Height:Integer;
  end;
var
  Dimensions:TRenderDimensions absolute DATEN.SlopeAndDisplayStorage;
begin
  if DATEN.MapOrientationSetFlag<>0 then
  begin
    DATEN.MapOrientationSetFlag:=0;
    RenderFullMapView;
  end
  else
    case MapFacing of
      0:begin
        if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X>0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width-X*32,Dimensions.Height,
              MainMapCanvasHandle,X*32,0,SRCCOPY);
            RedrawMapColumnRange(21-X-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,X*(-32),0,X*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawMapColumnRange(0,-X-1);
          end;
        end
        else if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y>0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width,Dimensions.Height-Y*16,
              MainMapCanvasHandle,0,Y*16,SRCCOPY);
            RedrawBottomMapRows(Y+1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,Y*(-16),Dimensions.Width,Y*16+Dimensions.Height,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawTopMapRows(-Y);
          end;
        end
        else RenderFullMapView;
      end;
      1:begin
        if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y>0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width-Y*32,Dimensions.Height,
              MainMapCanvasHandle,Y*32,0,SRCCOPY);
            RedrawMapColumnRange(21-Y-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,Y*(-32),0,Y*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawMapColumnRange(0,-Y-1);
          end;
        end
        else if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width,X*16+Dimensions.Height,
              MainMapCanvasHandle,0,X*(-16),SRCCOPY);
            RedrawBottomMapRows(-X+1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,X*16,Dimensions.Width,Dimensions.Height-X*16,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawTopMapRows(X);
          end;
        end
        else RenderFullMapView;
      end;
      2:begin
        if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,X*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,X*(-32),0,SRCCOPY);
            RedrawMapColumnRange(X+21-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,X*32,0,Dimensions.Width-X*32,Dimensions.Height,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawMapColumnRange(0,X-1);
          end;
        end
        else if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width,Y*16+Dimensions.Height,
              MainMapCanvasHandle,0,Y*(-16),SRCCOPY);
            RedrawBottomMapRows(-Y+1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,Y*16,Dimensions.Width,Dimensions.Height-Y*16,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawTopMapRows(Y);
          end;
        end
        else RenderFullMapView;
      end;
      3:begin
        if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Y*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,Y*(-32),0,SRCCOPY);
            RedrawMapColumnRange(Y+21-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,Y*32,0,Dimensions.Width-Y*32,Dimensions.Height,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawMapColumnRange(0,Y-1);
          end;
        end
        else if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PScrollMapFormView(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X>0 then RenderFullMapView
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,X*(-16),Dimensions.Width,X*16+Dimensions.Height,
              MainMapCanvasHandle,0,0,SRCCOPY);
            RedrawTopMapRows(-X);
          end;
        end
        else RenderFullMapView;
      end;
    end;
end;


{ ADDRESS: MAIN 0x000a075e }
function GetViewCornerHeight(X, Y: Integer): Byte;
begin
  case Byte(DATEN.MapFacing) of
    0: GetViewCornerHeight := TerrainHeightMap^[X,Y];
    1: if X >= 1 then
         GetViewCornerHeight := TerrainHeightMap^[X-1,Y]
       else GetViewCornerHeight := 0;
    2: if (X >= 1) and (Y >= 1) then
         GetViewCornerHeight := TerrainHeightMap^[X-1,Y-1]
       else GetViewCornerHeight := 0;
    3: if Y >= 1 then
         GetViewCornerHeight := TerrainHeightMap^[X,Y-1]
       else GetViewCornerHeight := 0;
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
    0, 21, 12, 31, 36: RotateTileKindAndFrame := Frame;
  else
    begin
    RotateTileKindAndFrame := RotateTileFrameIndex(PTileRenderDefinitions(TileRenderDefinitionsPtr)
      ^[Tile.Kind].FootprintWidth,
      PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Tile.Kind].FootprintHeight, Frame mod
        PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Tile.Kind].FramePeriod);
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
end;


{$F-}
{ ADDRESS: MAIN 0x000a0e68 }
procedure RenderMapColumns(First,Last,Shift:Integer);
type
  TMapColumnRenderState=packed record
    Tables:array[0..8]of Pointer;
    Span,HalfWidth:Word;
    Height:Integer;
    Parity:Word;
    ColumnParity,Step,Column:Integer;
    ScreenX:Word;
    ScreenY,DestY,LimitY,WorldX,WorldY:Integer;
    BaseMask:Boolean;
    LandHeight,LandKind,Tile,Kind,Phase:Byte;
    Damage,OwnerMarks:Pointer;
  end;
  TRenderRects=packed record
    Height:Integer;
    Width2,SourceX,SourceY,MaskX,MaskY:Word;
    Top:Integer;
    HalfWidth:Word;
    Overlay:Integer;
    Roof,Ground,Reserved:Word;
  end;
  TRenderRectsArray=array[0..0]of TRenderRects;
  PRenderRectsArray=^TRenderRectsArray;
  TRenderGroundRect=packed record
    Height,SourceX,SourceY,Reserved,MaskX,MaskY:Integer;
  end;
  TRenderGroundRects=array[0..0]of TRenderGroundRect;
  PRenderGroundRects=^TRenderGroundRects;
  TRenderKind=packed record
    Pad0:array[0..3]of Byte;
    First:Integer;
    Pad6:array[6..11]of Byte;
    Period:Integer;
    Sheet:Word;
  end;
  TRenderKinds=array[0..0]of TRenderKind;
  PRenderKinds=^TRenderKinds;
  TRenderBase=packed record
    Reserved:Word;
    First:Integer;
  end;
  TRenderBases=array[0..0]of TRenderBase;
  PRenderBases=^TRenderBases;
  TRenderByteRows19=array[0..3,0..18]of Byte;
  PRenderByteRows19=^TRenderByteRows19;
  TRenderByteRows40=array[0..3,0..39]of Byte;
  PRenderByteRows40=^TRenderByteRows40;
  TRenderByteRows45=array[0..3,0..44]of Byte;
  PRenderByteRows45=^TRenderByteRows45;
  TRenderCoordinateRows20=array[0..3,0..1,0..19]of Integer;
  PRenderCoordinateRows20=^TRenderCoordinateRows20;
  TRenderCoordinateRows27=array[0..3,0..1,0..26]of Integer;
  PRenderCoordinateRows27=^TRenderCoordinateRows27;
  TRenderSteps=array[0..3,0..1]of Integer;
  PRenderSteps=^TRenderSteps;
  TRenderOwnerRects=array[1..3,1..8]of TRenderRects;
  PRenderOwnerRects=^TRenderOwnerRects;
  TRenderDamageRects=array[1..3,0..10]of TRenderRects;
  PRenderDamageRects=^TRenderDamageRects;
  TRenderFixed=packed record
    Pad0:array[0..649]of Byte;
    X,Y:Integer;
  end;
  PRenderFixed=^TRenderFixed;
  TRenderResourceRoots=packed record
    Pad0:array[0..1]of Byte;
    Fixed:PRenderFixed;
    Base:PRenderGroundRects;
  end;
  TRenderExtra=packed record
    A,B:PRenderGroundRects;
  end;
  TRenderHeights=packed record
    Pad0:array[0..7]of Byte;
    Values:array[0..16]of Integer;
  end;
  TRenderBackground=packed record
    Pad0:array[0..1]of Byte;
    First:array[0..9]of Byte;
    RoofHeight,Reserved,SourceX,SourceY,MaskX,MaskY,Top:Integer;
  end;
  TRenderHalfWidths=packed record
    Pad0:array[0..137]of Byte;
    Values:array[0..1]of Integer;
  end;
  TRenderPalette=packed record
    Pad0:array[0..2]of Byte;
    Values:array[0..8]of Byte;
  end;
  TRenderSize=packed record
    Pad0:array[0..19]of Byte;
    Height:Integer;
  end;
  TRenderImage=packed record
    Pad0:array[0..387]of Byte;
    Image:TImage;
  end;
  PRenderImage=^TRenderImage;
  TRenderDcs=array[0..16]of Word;
var
  StartRow:Integer;
  Palette,Level:Byte;
  ObjectIndex,GroundIndex:Integer;
  AllowGround,HasObject:Boolean;
  R:TMapColumnRenderState absolute SlopeRotationTablePtr;
  Roots:TRenderResourceRoots absolute GraphicResourceStorage;
  Extra:TRenderExtra absolute TerrainPositionPointerStorage;
  Objects:PRenderRectsArray absolute BuildingPositionPointerStorage;
  Heights:TRenderHeights absolute DATEN.RenderOptionStorage;
  Size:TRenderSize absolute DATEN.SlopeAndDisplayStorage;
  Background:TRenderBackground absolute DATEN.PadData1200_0000;
  HalfWidths:TRenderHalfWidths absolute KOMPASS.Data1A00_0000;
  Palettes:TRenderPalette absolute DATEN.EndingFinanceColorState;
  Dcs:TRenderDcs absolute PalmAtlasDC;
  Painted:Byte absolute RenderedTilePaintedStorage;
  ObjectSheet:Word absolute RenderedObjectSheet;
  TileIndex:Integer absolute SpriteDescriptorIndex;
  ImageTop:Integer absolute ElevationPixelOffset;
  ImageHeight:Integer absolute RenderedTileImageHeightStorage;
begin
  DATEN.ActorFrameEnabled:=0;
  CacheBitmapCanvasHandles;
  MainMapCanvasHandle:=PRenderImage(MainScreenFormPtr)^.Image.Canvas.Handle;
  if Shift<0 then R.LimitY:=(-Shift)*16 else R.LimitY:=Size.Height;
  if Shift>0 then StartRow:=26-Shift else StartRow:=0;
  R.ScreenX:=First*32;
  R.ColumnParity:=((First mod 2)+Integer(ViewportParityBias)) mod 2;
  if Shift<0 then
    BitBlt(MainMapCanvasHandle,R.ScreenX,0,(Last+1-First)*32,(-Shift)*16,MainMapCanvasHandle,0,0,BLACKNESS)
  else if Shift>0 then
    BitBlt(MainMapCanvasHandle,R.ScreenX,StartRow*16,(Last+1-First)*32,
      Size.Height-StartRow*16,MainMapCanvasHandle,0,0,BLACKNESS)
  else BitBlt(MainMapCanvasHandle,R.ScreenX,0,(Last+1-First)*32,Size.Height,MainMapCanvasHandle,0,0,BLACKNESS);
  for R.Column:=First to Last do
  begin
    R.ScreenY:=StartRow*16+(-16);
    R.WorldX:=PRenderCoordinateRows20(R.Tables[5])^[MapFacing,R.ColumnParity,R.Column]+ViewportOriginXSigned+
      PRenderCoordinateRows27(R.Tables[6])^[MapFacing,R.ColumnParity,StartRow];
    R.WorldY:=PRenderCoordinateRows20(R.Tables[7])^[MapFacing,R.ColumnParity,R.Column]+ViewportOriginYSigned+
      PRenderCoordinateRows27(R.Tables[8])^[MapFacing,R.ColumnParity,StartRow];
    R.Parity:=(1-R.ColumnParity+StartRow) mod 2;
    R.BaseMask:=False;
    repeat
      Painted:=0;
      if (R.WorldX>=0) and (R.WorldY>=0) and (R.WorldX<=250) and (R.WorldY<=250) then
      begin
        R.LandHeight:=GetViewCornerHeight(R.WorldX,R.WorldY);
        R.LandKind:=PRenderByteRows19(R.Tables[0])^[MapFacing,TerrainSlopeKindMap^[R.WorldX,R.WorldY]];
        R.Tile:=TerrainBaseKindMap^[R.WorldX,R.WorldY];
        R.Kind:=StructureTileKindMap^[R.WorldX,R.WorldY];
        R.Phase:=TileVisualVariantMap^[R.WorldX,R.WorldY];
        if DATEN.LowTerrainDamageActive<>0 then
          case GetMinCellHeight(R.WorldX,R.WorldY) of
            0:begin
              if R.Tile>=55 then R.Tile:=2;
              R.LandHeight:=1;
              case R.LandKind of
                8,9,11:R.LandKind:=R.LandKind-4;
                10:begin R.LandKind:=6;Inc(R.LandHeight);end;
              else R.LandKind:=16;
              end;
              if R.Kind<>12 then begin R.Phase:=0;R.Kind:=255;end
              else R.Phase:=Integer(R.Phase) mod PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].Period;
            end;
            1:begin
              case R.Tile of
                71:R.Tile:=83;
                74:R.Tile:=84;
                77:R.Tile:=85;
                80:R.Tile:=86;
              else R.Tile:=2;
              end;
              if R.Kind<>12 then begin R.Phase:=0;R.Kind:=255;end
              else R.Phase:=Integer(R.Phase) mod PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].Period;
            end;
          end;
        if R.Kind=255 then begin AllowGround:=True;HasObject:=False;end
        else
        begin
          HasObject:=True;
          ObjectIndex:=PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].First+
            Integer(RotateTileKindAndFrame(PTileKindView(@R.Kind)^,R.Phase)) mod PRenderKinds(
            TileRenderDefinitionsPtr)^[R.Kind].Period;
          if Objects^[ObjectIndex].Ground=1 then AllowGround:=True else AllowGround:=False;
        end;
        if AllowGround then
          if R.Tile>=10 then
          begin
            if R.Tile<55 then
            begin
              TileIndex:=PRenderByteRows45(R.Tables[2])^[MapFacing,R.Tile-10+0];
              R.DestY:=R.ScreenY-Integer(R.LandHeight)*9-Heights.Values[R.LandKind];
              if R.DestY<=R.LimitY then
              begin
if R.BaseMask then
          begin
            BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.A^[TileIndex].Height),GroundAtlasDC,Extra.A^[TileIndex].MaskX+Integer(R.Parity)*32,
    Extra.A^[TileIndex].MaskY,SRCAND);
            R.BaseMask:=False;
          end;
          BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.A^[TileIndex].Height),GroundAtlasDC,Extra.A^[TileIndex].SourceX+Integer(R.Parity)*32,
    Extra.A^[TileIndex].SourceY,SRCPAINT);
          Painted:=1;
              end;
            end
            else if R.Tile<=94 then
            begin
              TileIndex:=PRenderByteRows40(R.Tables[1])^[MapFacing,R.Tile-55];
              R.DestY:=R.ScreenY-Integer(R.LandHeight)*9-Heights.Values[R.LandKind];
              if R.DestY<=R.LimitY then
              begin
if R.BaseMask then
          begin
            BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.B^[TileIndex].Height),GroundAtlasDC,Extra.B^[TileIndex].MaskX+Integer(R.Parity)*32,
    Extra.B^[TileIndex].MaskY,SRCAND);
            R.BaseMask:=False;
          end;
          BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.B^[TileIndex].Height),GroundAtlasDC,Extra.B^[TileIndex].SourceX+Integer(R.Parity)*32,
    Extra.B^[TileIndex].SourceY,SRCPAINT);
          Painted:=1;
              end;
            end;
          end
          else
          begin
            GroundIndex:=Background.First[R.Tile]+R.LandKind;
            if R.Kind=255 then TileIndex:=PRenderBases(GroundNumberTablePtr)^[GroundIndex].First+R.Phase
            else TileIndex:=PRenderBases(GroundNumberTablePtr)^[GroundIndex].First+
              Integer(R.Phase) div PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].Period;
            ImageTop:=Integer(R.LandHeight)*9+Heights.Values[R.LandKind];
            R.DestY:=R.ScreenY-ImageTop;
            if R.DestY<=R.LimitY then
            begin
if R.BaseMask then
          begin
            BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],
    MinInt32(Roots.Base^[TileIndex].Height,R.LimitY-R.DestY),GroundAtlasDC,Roots.Base^[TileIndex].MaskX+
    Integer(R.Parity)*32,Roots.Base^[TileIndex].MaskY,SRCAND);
            R.BaseMask:=False;
          end;
          BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],
    MinInt32(Roots.Base^[TileIndex].Height,R.LimitY-R.DestY),GroundAtlasDC,Roots.Base^[TileIndex].SourceX+
    Integer(R.Parity)*32,Roots.Base^[TileIndex].SourceY,SRCPAINT);
          Painted:=1;
            end;
          end;
        if HasObject then
        begin
          R.Height:=GetMaxCellHeight(R.WorldX,R.WorldY);
          if (R.LandKind<>16) and (Objects^[ObjectIndex].Roof=1) then
          begin
            ImageTop:=R.Height*9+Background.Top;
            if R.LandHeight=R.Height then ImageHeight:=Background.RoofHeight-9
            else ImageHeight:=Background.RoofHeight;
            R.DestY:=R.ScreenY-ImageTop;
            if R.DestY<=R.LimitY then
            begin
BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,ImageHeight),HouseAtlasDC,
    Integer(R.Parity)*32+Background.MaskX,Background.MaskY,SRCAND);
BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,ImageHeight),HouseAtlasDC,
    Integer(R.Parity)*32+Background.SourceX,Background.SourceY,SRCPAINT);
              R.BaseMask:=True;
              Painted:=1;
            end;
          end;
          ObjectSheet:=PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].Sheet;
          TileIndex:=ObjectIndex;
          ImageTop:=R.Height*9+Objects^[TileIndex].Top;
          R.HalfWidth:=Objects^[TileIndex].HalfWidth;
          R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-Objects^[TileIndex].Width2*R.Parity);
          R.DestY:=R.ScreenY-ImageTop;
          if R.DestY<=R.LimitY then
          begin
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,
    Objects^[TileIndex].Height),Dcs[ObjectSheet],Objects^[TileIndex].MaskX+(32-R.HalfWidth)*R.Parity,
    Objects^[TileIndex].MaskY,SRCAND);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,
    Objects^[TileIndex].Height),Dcs[ObjectSheet],Objects^[TileIndex].SourceX+(32-R.HalfWidth)*R.Parity,
    Objects^[TileIndex].SourceY,SRCINVERT);
            Painted:=1;
          end;
          if Objects^[TileIndex].Overlay>=1 then
            if DATEN.OwnershipOverlayFlag<>0 then
            begin
              Palette:=Palettes.Values[TileOwnerIdMap^[R.WorldX,R.WorldY]];
              ImageTop:=R.Height*9+PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].Top;
              R.HalfWidth:=PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].HalfWidth;
              R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-
                PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].Width2*R.Parity);
              ImageHeight:=PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].Height;
              R.DestY:=R.ScreenY-ImageTop;
              if R.DestY<=R.LimitY then
              begin
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    GroundAtlasDC,PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].MaskX+(32-R.HalfWidth)*R.Parity,
    PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].MaskY,SRCAND);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    GroundAtlasDC,PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,
    Palette].SourceX+(32-R.HalfWidth)*R.Parity,PRenderOwnerRects(R.OwnerMarks)^[Objects^[TileIndex].Overlay,
    Palette].SourceY,SRCPAINT);
                Painted:=1;
              end;
            end
            else if DATEN.MapOverlayFlags[1]<>0 then
            begin
              Level:=MinInt32(10,Integer(TileRatingMap^[R.WorldX,R.WorldY]) div 10);
              ImageTop:=R.Height*9+PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].Top;
              R.HalfWidth:=PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].HalfWidth;
              R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-
                PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].Width2*R.Parity);
              ImageHeight:=PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].Height;
              R.DestY:=R.ScreenY-ImageTop;
              if R.DestY<=R.LimitY then
              begin
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    GroundAtlasDC,PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].MaskX+(32-R.HalfWidth)*R.Parity,
    PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].MaskY,SRCAND);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    GroundAtlasDC,PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].SourceX+(32-R.HalfWidth)*R.Parity,
    PRenderDamageRects(R.Damage)^[Objects^[TileIndex].Overlay,Level].SourceY,SRCPAINT);
                Painted:=1;
              end;
            end;
        end;
      end
      else
      begin
        R.DestY:=R.ScreenY;
        if DATEN.LowTerrainDamageActive<>0 then R.DestY:=R.DestY-9;
        if R.DestY<=R.LimitY then
        begin
BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,32),GroundAtlasDC,
    Integer(R.Parity)*32+Roots.Fixed^.X,Roots.Fixed^.Y,SRCPAINT);
          Painted:=1;
        end;
      end;
      R.ScreenY:=R.ScreenY+16;
      R.WorldX:=R.WorldX+PRenderSteps(R.Tables[3])^[MapFacing,R.Parity];
      R.WorldY:=R.WorldY+PRenderSteps(R.Tables[4])^[MapFacing,R.Parity];
      R.Parity:=1-R.Parity;
    until Painted=0;
    for R.Step:=1 to 15 do
    begin
      if (R.WorldX>=0) and (R.WorldY>=0) and (R.WorldX<=250) and (R.WorldY<=250) then
      begin
        R.LandHeight:=TerrainHeightMap^[R.WorldX,R.WorldY];
        R.Kind:=StructureTileKindMap^[R.WorldX,R.WorldY];
        R.Phase:=TileVisualVariantMap^[R.WorldX,R.WorldY];
        if R.Kind<>255 then
        begin
          R.Height:=GetMaxCellHeight(R.WorldX,R.WorldY);
          TileIndex:=PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].First+
            Integer(RotateTileKindAndFrame(PTileKindView(@R.Kind)^,R.Phase)) mod PRenderKinds(
            TileRenderDefinitionsPtr)^[R.Kind].Period;
          ImageTop:=R.Height*9+Objects^[TileIndex].Top;
          R.DestY:=R.ScreenY-ImageTop;
          if R.DestY<=R.LimitY then
          begin
            R.HalfWidth:=Objects^[TileIndex].HalfWidth;
            R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-Objects^[TileIndex].Width2*R.Parity);
            ObjectSheet:=PRenderKinds(TileRenderDefinitionsPtr)^[R.Kind].Sheet;
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,R.LimitY-R.DestY,Dcs[ObjectSheet],
    Objects^[TileIndex].MaskX+(32-R.HalfWidth)*R.Parity,Objects^[TileIndex].MaskY,SRCAND);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,R.LimitY-R.DestY,Dcs[ObjectSheet],
    Objects^[TileIndex].SourceX+(32-R.HalfWidth)*R.Parity,Objects^[TileIndex].SourceY,SRCPAINT);
          end;
        end;
      end;
      R.ScreenY:=R.ScreenY+16;
      R.WorldX:=R.WorldX+PRenderSteps(R.Tables[3])^[MapFacing,R.Parity];
      R.WorldY:=R.WorldY+PRenderSteps(R.Tables[4])^[MapFacing,R.Parity];
      R.Parity:=1-R.Parity;
    end;
    R.ScreenX:=R.ScreenX+32;
    R.ColumnParity:=1-R.ColumnParity;
  end;
  DATEN.ActorFrameEnabled:=1;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x000a21b7 }
function IsProjectedMapRangeVisible(FirstColumn, LastColumn, LowerRow, UpperRow, LowerBoundHeight,
  UpperBoundHeight: Integer): Boolean;
const
  LastViewportColumn = 19;
begin
  IsProjectedMapRangeVisible := (FirstColumn <= LastViewportColumn) and (LastColumn >= 0)
    and (((UpperBoundHeight * 9) div 32) + 1 <= UpperRow)
    and (((LowerBoundHeight * 9) div 32) + 42 >= LowerRow);
end;
{$F+}

{ ADDRESS: MAIN 0x000a21f9 }
procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);
var
  Projection,FirstColumn,LastColumn,LowerRow,UpperRow,LowerBoundHeight,UpperBoundHeight: Integer;
  ViewX: Integer absolute ViewportOriginX;
  ViewY: Integer absolute ViewportOriginY;
  ViewBias: Integer absolute ViewportParityBias;
begin
  case Byte(DATEN.MapFacing) of
    0: begin
         FirstColumn := TileX-ViewX-(TileY-ViewY)+ViewBias-TileHeight;
         LastColumn := FirstColumn+TileWidth+TileHeight-1;
         LowerRow := TileX-ViewX+TileY-ViewY+1;
         UpperRow := LowerRow+TileWidth+TileHeight-1-1;
         LowerBoundHeight := GetMaxCellHeight(TileX,TileY);
         UpperBoundHeight := GetMaxCellHeight(TileX+TileWidth-1,TileY+TileHeight-1);
       end;
    2: begin
         Projection := TileX-ViewX-(TileY-ViewY)+ViewBias-TileHeight;
         FirstColumn := 19-(Projection+TileWidth+TileHeight-1);
         LastColumn := 19-Projection;
         Projection := TileX-ViewX+TileY-ViewY+1;
         UpperRow := 26-Projection;
         LowerRow := 26-(Projection+TileWidth+TileHeight-1-1);
         LowerBoundHeight := GetMaxCellHeight(TileX+TileWidth-1,TileY+TileHeight-1);
         UpperBoundHeight := GetMaxCellHeight(TileX,TileY);
       end;
    1: begin
         FirstColumn := TileX-ViewX+(TileY-ViewY)-1;
         LastColumn := FirstColumn+TileWidth+TileHeight-1;
         Projection := TileX-ViewX-(TileY-ViewY)+ViewBias-TileHeight;
         UpperRow := 19-Projection;
         LowerRow := UpperRow-TileWidth-TileHeight+1;
         LowerBoundHeight := GetMaxCellHeight(TileX+TileWidth-1,TileY);
         UpperBoundHeight := GetMaxCellHeight(TileX,TileY+TileHeight-1);
       end;
    3: begin
         Projection := TileX-ViewX+(TileY-ViewY)-1;
         FirstColumn := 25-(Projection+TileWidth+TileHeight-1);
         LastColumn := 25-Projection;
         Projection := TileX-ViewX-(TileY-ViewY)+ViewBias-TileHeight;
         LowerRow := Projection;
         UpperRow := Projection+TileWidth+TileHeight-1;
         LowerBoundHeight := GetMaxCellHeight(TileX+TileWidth-1,TileY);
         UpperBoundHeight := GetMaxCellHeight(TileX,TileY+TileHeight-1);
       end;
  end;
  if IsProjectedMapRangeVisible(FirstColumn,LastColumn,LowerRow,UpperRow,LowerBoundHeight,UpperBoundHeight) then
    RedrawMapColumnRange(FirstColumn,LastColumn);
end;

{ ADDRESS: MAIN 0x000a245b }
function IsMapTileVisible(TileX,TileY:Integer):Boolean;
var
  Projection,FirstColumn,LastColumn,LowerRow,UpperRow,FirstHeight,LastHeight:Integer;
  ViewX:Integer absolute ViewportOriginX;
  ViewY:Integer absolute ViewportOriginY;
  ViewBias:Integer absolute ViewportParityBias;
begin
  case Byte(DATEN.MapFacing) of
    0:begin
      FirstColumn:=TileX-ViewX-(TileY-ViewY)+ViewBias-1;
      LastColumn:=FirstColumn+1;
      LowerRow:=TileX-ViewX+TileY-ViewY+1;
      UpperRow:=LowerRow;
      FirstHeight:=GetMaxCellHeight(TileX,TileY);
      LastHeight:=GetMaxCellHeight(TileX,TileY);
    end;
    2:begin
      Projection:=TileX-ViewX-(TileY-ViewY)+ViewBias-1;
      FirstColumn:=19-(Projection+1);
      LastColumn:=19-Projection;
      Projection:=TileX-ViewX+TileY-ViewY+1;
      UpperRow:=26-Projection;
      LowerRow:=26-Projection;
      FirstHeight:=GetMaxCellHeight(TileX,TileY);
      LastHeight:=GetMaxCellHeight(TileX,TileY);
    end;
    1:begin
      FirstColumn:=TileX-ViewX+(TileY-ViewY)-1;
      LastColumn:=FirstColumn+1;
      Projection:=TileX-ViewX-(TileY-ViewY)+ViewBias-1;
      UpperRow:=19-Projection;
      LowerRow:=UpperRow-1;
      FirstHeight:=GetMaxCellHeight(TileX,TileY);
      LastHeight:=GetMaxCellHeight(TileX,TileY);
    end;
    3:begin
      Projection:=TileX-ViewX+(TileY-ViewY)-1;
      FirstColumn:=25-(Projection+1);
      LastColumn:=25-Projection;
      Projection:=TileX-ViewX-(TileY-ViewY)+ViewBias-1;
      LowerRow:=Projection;
      UpperRow:=Projection+1;
      FirstHeight:=GetMaxCellHeight(TileX,TileY);
      LastHeight:=GetMaxCellHeight(TileX,TileY);
    end;
  end;
  if IsProjectedMapRangeVisible(FirstColumn,LastColumn,LowerRow,UpperRow,FirstHeight,LastHeight) then
    IsMapTileVisible:=True
  else IsMapTileVisible:=False;
end;

{ ADDRESS: MAIN 0x000a264d }
procedure RedrawMapBetweenPoints(FirstX, FirstY, LastX, LastY: Integer);
begin
  RedrawMapRect(Word(MinInt32(FirstX, LastX)), Word(MinInt32(FirstY, LastY)),
    Abs(FirstX - LastX) + 1, Abs(FirstY - LastY) + 1);
end;

{ ADDRESS: MAIN 0x000a2697 }
procedure RedrawBottomMapRows(RowCount: Integer);
const
  LastViewportColumn = 19;
begin
  if RowCount > 0 then
    RenderMapColumns(0, LastViewportColumn, RowCount);
end;

{ ADDRESS: MAIN 0x000a26ae }
procedure RedrawTopMapRows(RowCount: Integer);
const
  LastViewportColumn = 19;
begin
  if RowCount > 0 then
    RenderMapColumns(0, LastViewportColumn, -RowCount);
end;

{ ADDRESS: MAIN 0x000a26c8 }
procedure RedrawMapColumnRange(FirstColumn, LastColumn: Integer);
const
  LastViewportColumn = 19;
begin
  if (LastColumn >= 0) and (FirstColumn <= LastViewportColumn) then
    RenderMapColumns(Word(MaxInt32(FirstColumn, 0)), Word(MinInt32(LastColumn, LastViewportColumn)), 0);
end;

{ ADDRESS: MAIN 0x000a2700 }
procedure RenderFullMapView;
const
  LastViewportColumn = 19;
begin
  RenderMapColumns(0, LastViewportColumn, 0);
end;

{ ADDRESS: MAIN 0x000a271b }
procedure LoadRenderTablesFromFile;
const
  LastRotationIndex = 3;
type
  TSlopeRotationRows = array[0..LastRotationIndex,0..18]of Byte;PSlopeRotationRows=^TSlopeRotationRows;
  TUpperGroundRotationRows = array[0..LastRotationIndex,0..39]of Byte;PUpperGroundRotationRows=^TUpperGroundRotationRows;
  TLowerGroundRotationRows = array[0..LastRotationIndex,0..44]of Byte;PLowerGroundRotationRows=^TLowerGroundRotationRows;
  TRowStepPairs = array[0..LastRotationIndex,0..1]of Integer;PRowStepPairs=^TRowStepPairs;
  TColumnOffsetRows = array[0..LastRotationIndex,0..1,0..19]of Integer;PColumnOffsetRows=^TColumnOffsetRows;
  TRowOffsetRows = array[0..LastRotationIndex,0..1,0..26]of Integer;PRowOffsetRows=^TRowOffsetRows;
  TDamageRectangleWords = array[1..3,0..10,0..11]of Integer;PDamageRectangleWords=^TDamageRectangleWords;
  TOwnerMarkRectangleWords = array[1..3,1..8,0..11]of Integer;POwnerMarkRectangleWords=^TOwnerMarkRectangleWords;
var
  RotationIndex: ShortInt;
  TableRow,EntryIndex: Integer;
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
  DataDirectory: String[144] absolute GameDataPathHead;
{$I-}
begin
  Assign(RenderDataFile, DataDirectory+'darstell.dat');
  Reset(RenderDataFile);
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
  begin
    for TableRow:=0 to 18 do
      begin Read(RenderDataFile,ByteValue); SlopeRotations^[RotationIndex,TableRow]:=ByteValue; end;
    ReadLn(RenderDataFile);
  end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
  begin
    for TableRow:=0 to 39 do
      begin Read(RenderDataFile,ByteValue); UpperGroundRotations^[RotationIndex,TableRow]:=ByteValue; end;
    ReadLn(RenderDataFile);
  end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
  begin
    for TableRow:=0 to 44 do
      begin Read(RenderDataFile,ByteValue); LowerGroundRotations^[RotationIndex,TableRow]:=ByteValue; end;
    ReadLn(RenderDataFile);
  end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
    for TableRow:=0 to 1 do
      begin Read(RenderDataFile,IntegerValue); RowStepsX^[RotationIndex,TableRow]:=IntegerValue; end;
  ReadLn(RenderDataFile);
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
    for TableRow:=0 to 1 do
      begin Read(RenderDataFile,IntegerValue); RowStepsY^[RotationIndex,TableRow]:=IntegerValue; end;
  ReadLn(RenderDataFile);
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
    for TableRow:=0 to 1 do
    begin
      for EntryIndex:=0 to 19 do
        begin Read(RenderDataFile,IntegerValue); ColumnOffsetsX^[RotationIndex,TableRow,EntryIndex]:=IntegerValue; end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
    for TableRow:=0 to 1 do
    begin
      for EntryIndex:=0 to 26 do
        begin Read(RenderDataFile,IntegerValue); RowOffsetsX^[RotationIndex,TableRow,EntryIndex]:=IntegerValue; end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
    for TableRow:=0 to 1 do
    begin
      for EntryIndex:=0 to 19 do
        begin Read(RenderDataFile,IntegerValue); ColumnOffsetsY^[RotationIndex,TableRow,EntryIndex]:=IntegerValue; end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for RotationIndex:=0 to LastRotationIndex do
    for TableRow:=0 to 1 do
    begin
      for EntryIndex:=0 to 26 do
        begin Read(RenderDataFile,IntegerValue); RowOffsetsY^[RotationIndex,TableRow,EntryIndex]:=IntegerValue; end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for TableRow:=1 to 3 do
    for EntryIndex:=0 to 10 do
    begin
      for RectangleWordIndex:=0 to 11 do
        begin Read(RenderDataFile,IntegerValue);
    DamageRectangleWords^[TableRow,EntryIndex,RectangleWordIndex]:=IntegerValue; end;
      ReadLn(RenderDataFile);
    end;
  if not Eof(RenderDataFile) then ReadLn(RenderDataFile) else Halt(0);
  for TableRow:=1 to 3 do
    for EntryIndex:=1 to 8 do
    begin
      for RectangleWordIndex:=0 to 11 do
        begin Read(RenderDataFile,IntegerValue);
    OwnerMarkRectangleWords^[TableRow,EntryIndex,RectangleWordIndex]:=IntegerValue; end;
      ReadLn(RenderDataFile);
    end;
  Close(RenderDataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x000a2d4c }
procedure AllocateAndLoadRenderTables;
const
  LastRotationIndex = 3;
type
  TSlopeRotationRows = array[0..LastRotationIndex,0..18]of Byte;
  TUpperGroundRotationRows = array[0..LastRotationIndex,0..39]of Byte;
  TLowerGroundRotationRows = array[0..LastRotationIndex,0..44]of Byte;
  TRowStepPairs = array[0..LastRotationIndex,0..1]of Integer;
  TColumnOffsetRows = array[0..LastRotationIndex,0..1,0..19]of Integer;
  TRowOffsetRows = array[0..LastRotationIndex,0..1,0..26]of Integer;
  TDamageRectangleWords = array[1..3,0..10,0..11]of Integer;
  TOwnerMarkRectangleWords = array[1..3,1..8,0..11]of Integer;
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
const
  LastRotationIndex = 3;
type
  TSlopeRotationRows = array[0..LastRotationIndex,0..18]of Byte;
  TUpperGroundRotationRows = array[0..LastRotationIndex,0..39]of Byte;
  TLowerGroundRotationRows = array[0..LastRotationIndex,0..44]of Byte;
  TRowStepPairs = array[0..LastRotationIndex,0..1]of Integer;
  TColumnOffsetRows = array[0..LastRotationIndex,0..1,0..19]of Integer;
  TRowOffsetRows = array[0..LastRotationIndex,0..1,0..26]of Integer;
  TDamageRectangleWords = array[1..3,0..10,0..11]of Integer;
  TOwnerMarkRectangleWords = array[1..3,1..8,0..11]of Integer;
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
procedure WriteRenderState(var StateFile:File);
const
  LastRotationIndex = 3;
type
  TSlopeRotationRows = array[0..LastRotationIndex,0..18]of Byte;
  TUpperGroundRotationRows = array[0..LastRotationIndex,0..39]of Byte;
  TLowerGroundRotationRows = array[0..LastRotationIndex,0..44]of Byte;
  TRowStepPairs = array[0..LastRotationIndex,0..1]of Integer;
  TColumnOffsetRows = array[0..LastRotationIndex,0..1,0..19]of Integer;
  TRowOffsetRows = array[0..LastRotationIndex,0..1,0..26]of Integer;
  TDamageRectangleWords = array[1..3,0..10,0..11]of Integer;
  TOwnerMarkRectangleWords = array[1..3,1..8,0..11]of Integer;
{$I-}
begin
  BlockWrite(StateFile,SlopeRotationTablePtr^,SizeOf(TSlopeRotationRows));
  BlockWrite(StateFile,RotatedUpperGroundTilesPtr^,SizeOf(TUpperGroundRotationRows));
  BlockWrite(StateFile,RotatedLowerGroundTilesPtr^,SizeOf(TLowerGroundRotationRows));
  BlockWrite(StateFile,RowStepXTablePtr^,SizeOf(TRowStepPairs));
  BlockWrite(StateFile,RowStepYTablePtr^,SizeOf(TRowStepPairs));
  BlockWrite(StateFile,ColumnTileXOffsetsPtr^,SizeOf(TColumnOffsetRows));
  BlockWrite(StateFile,RowTileXOffsetsPtr^,SizeOf(TRowOffsetRows));
  BlockWrite(StateFile,ColumnTileYOffsetsPtr^,SizeOf(TColumnOffsetRows));
  BlockWrite(StateFile,RowTileYOffsetsPtr^,SizeOf(TRowOffsetRows));
  BlockWrite(StateFile,RenderSpanWidth,2);
  BlockWrite(StateFile,RenderHalfWidth,2);
  BlockWrite(StateFile,RenderObjectElevation,2);
  BlockWrite(StateFile,RenderRowParity,2);
  BlockWrite(StateFile,RenderColumnParity,2);
  BlockWrite(StateFile,RenderExtraRowIndex,2);
  BlockWrite(StateFile,RenderColumnIndex,2);
  BlockWrite(StateFile,RenderScreenX,2);
  BlockWrite(StateFile,RenderScreenY,2);
  BlockWrite(StateFile,RenderDestinationY,2);
  BlockWrite(StateFile,RenderLimitY,2);
  BlockWrite(StateFile,RenderWorldX,2);
  BlockWrite(StateFile,RenderWorldY,2);
  BlockWrite(StateFile,RenderGroundMaskPending,1);
  BlockWrite(StateFile,RenderTerrainElevation,1);
  BlockWrite(StateFile,RenderSlopeKind,1);
  BlockWrite(StateFile,RenderGroundKind,1);
  BlockWrite(StateFile,RenderStructureKind,1);
  BlockWrite(StateFile,RenderTileVariant,1);
  BlockWrite(StateFile,RenderDamageRectsPtr^,SizeOf(TDamageRectangleWords));
  BlockWrite(StateFile,RenderOwnerMarkRectsPtr^,SizeOf(TOwnerMarkRectangleWords));
end;
{$I+}

{ ADDRESS: MAIN 0x000a313a }
procedure ReadRenderState(var StateFile:File);
const
  LastRotationIndex = 3;
type
  TSlopeRotationRows = array[0..LastRotationIndex,0..18]of Byte;
  TUpperGroundRotationRows = array[0..LastRotationIndex,0..39]of Byte;
  TLowerGroundRotationRows = array[0..LastRotationIndex,0..44]of Byte;
  TRowStepPairs = array[0..LastRotationIndex,0..1]of Integer;
  TColumnOffsetRows = array[0..LastRotationIndex,0..1,0..19]of Integer;
  TRowOffsetRows = array[0..LastRotationIndex,0..1,0..26]of Integer;
  TDamageRectangleWords = array[1..3,0..10,0..11]of Integer;
  TOwnerMarkRectangleWords = array[1..3,1..8,0..11]of Integer;
{$I-}
begin
  BlockRead(StateFile,SlopeRotationTablePtr^,SizeOf(TSlopeRotationRows));
  BlockRead(StateFile,RotatedUpperGroundTilesPtr^,SizeOf(TUpperGroundRotationRows));
  BlockRead(StateFile,RotatedLowerGroundTilesPtr^,SizeOf(TLowerGroundRotationRows));
  BlockRead(StateFile,RowStepXTablePtr^,SizeOf(TRowStepPairs));
  BlockRead(StateFile,RowStepYTablePtr^,SizeOf(TRowStepPairs));
  BlockRead(StateFile,ColumnTileXOffsetsPtr^,SizeOf(TColumnOffsetRows));
  BlockRead(StateFile,RowTileXOffsetsPtr^,SizeOf(TRowOffsetRows));
  BlockRead(StateFile,ColumnTileYOffsetsPtr^,SizeOf(TColumnOffsetRows));
  BlockRead(StateFile,RowTileYOffsetsPtr^,SizeOf(TRowOffsetRows));
  BlockRead(StateFile,RenderSpanWidth,2);
  BlockRead(StateFile,RenderHalfWidth,2);
  BlockRead(StateFile,RenderObjectElevation,2);
  BlockRead(StateFile,RenderRowParity,2);
  BlockRead(StateFile,RenderColumnParity,2);
  BlockRead(StateFile,RenderExtraRowIndex,2);
  BlockRead(StateFile,RenderColumnIndex,2);
  BlockRead(StateFile,RenderScreenX,2);
  BlockRead(StateFile,RenderScreenY,2);
  BlockRead(StateFile,RenderDestinationY,2);
  BlockRead(StateFile,RenderLimitY,2);
  BlockRead(StateFile,RenderWorldX,2);
  BlockRead(StateFile,RenderWorldY,2);
  BlockRead(StateFile,RenderGroundMaskPending,1);
  BlockRead(StateFile,RenderTerrainElevation,1);
  BlockRead(StateFile,RenderSlopeKind,1);
  BlockRead(StateFile,RenderGroundKind,1);
  BlockRead(StateFile,RenderStructureKind,1);
  BlockRead(StateFile,RenderTileVariant,1);
  BlockRead(StateFile,RenderDamageRectsPtr^,SizeOf(TDamageRectangleWords));
  BlockRead(StateFile,RenderOwnerMarkRectsPtr^,SizeOf(TOwnerMarkRectangleWords));
end;
{$I+}
end.
