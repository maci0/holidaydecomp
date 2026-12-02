unit DARSTELL;
{ Reconstructed scaffold, holiday.exe code segment 10 (16036 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: darstell.dat, links TPrinter (Printers unit).
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses ExtCtrls, Graphics, Classes, SysUtils;

type
  PPChar10 = ^PChar;
  TTileKindView = packed record
    Kind: Byte;
  end;
  PTileKindView = ^TTileKindView;
  TRow16 = packed record
    F0, F1, F2, F3, F4, F5: Byte;
    F6, F7, F8, F9: Byte;
    FA, FB: Byte;
    W0C: Integer;
    Rest: array[0..1] of Byte;
  end;
  TArr16 = array[0..255] of TRow16;
  PSel16 = ^TArr16;
function Hit10(A, B, C, D, E, F: Word): Boolean;
function StubF19(V: LongInt): Word;
function StubF53(V: LongInt): Word;
procedure CallE68Const;
procedure GuardedSpan10(N: Integer; M: Word);
procedure MaybeCall10(N: Word);
procedure MaybeCallNeg10(N: Integer);
procedure StubE68(A, B, C: Word);
procedure DrawActiveModeButton(Index: ShortInt);
procedure DrawInactiveModeButtons(Index: ShortInt);
procedure ScrollMapView(X,Y:Integer);
function GetViewCornerHeight(X, Y: Integer): Byte;
function RotateTileKindAndFrame(var Tile: TTileKindView; Frame: Byte): Byte;
procedure RedrawMapRect(A0, A1, A2, A3: Integer);
function IsMapTileVisible(A0,A1:Integer):Boolean;
procedure RedrawMapBetweenPoints(A0, A1, A2, A3: Integer);
procedure RedrawBottomMapRows(A0: Integer);
procedure RedrawTopMapRows(A0: Integer);
procedure RedrawMapColumnRange(A0, A1: Integer);
procedure RenderFullMapView;
procedure LoadRenderTablesFromFile;
procedure AllocateAndLoadRenderTables;
procedure FreeRenderTables;
procedure WriteRenderState(var A0:File);
procedure ReadRenderState(var A0:File);
procedure Proc10_3529(A0, A1, A2, A3, A4, A5, A6, A7, A8: Word);
procedure Proc10_35A0(A0, A1, A2: Word);
procedure Proc10_35E2(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc10_3644(A0, A1, A2: Word);
procedure Proc10_3682(A0, A1, A2: Word);
procedure Proc10_36F3(A0, A1, A2: Word);
procedure Proc10_383C(A0, A1, A2: Word);
procedure Proc10_3863(A0, A1: Word);
procedure Proc10_38B1(A0, A1, A2, A3, A4, A5, A6, A7, A8: Word);
procedure Proc10_3B4E(A0, A1: Word);
procedure Proc10_3B8D(A0, A1: Word);
procedure Proc10_3D7B(A0, A1: Word);
procedure Proc10_3DD3(A0, A1: Word);
procedure Proc10_3E49(A0, A1: Word);
procedure Proc10_3E6B;
procedure Proc10_3E7B;


implementation

uses WinProcs, DATEN, GFX, KOMPASS, START, MAP;

function Hit10(A, B, C, D, E, F: Word): Boolean;
begin
  Hit10 := (F <= $13) and (E >= 0) and (A * 9 div 32 + 1 <= C)
    and (B * 9 div 32 + $2A >= D);
end;

function StubF19(V: LongInt): Word;
begin
  StubF19 := 0;
end;

function StubF53(V: LongInt): Word;
begin
  StubF53 := 0;
end;

procedure CallE68Const;
begin
  StubE68(0, $13, 0);
end;

procedure GuardedSpan10(N: Integer; M: Word);
begin
  if (N >= 0) and (M <= $13) then
    StubE68(0, StubF19(M), StubF53(N));
end;

procedure MaybeCall10(N: Word);
begin
  if N > 0 then
    StubE68(0, $13, N);
end;

procedure MaybeCallNeg10(N: Integer);
begin
  if N > 0 then
    StubE68(0, $13, -N);
end;

procedure StubE68(A, B, C: Word);
begin
end;

{ ADDRESS: MAIN 0x000a0002 }
procedure DrawActiveModeButton(Index: ShortInt);
type
  PBitmapReference=^Pointer;
  PCanvasHandle=^Word;
  TModeButtonBounds=packed record Left,Right:Integer;end;
  TModeButtonBoundsTable=array[0..22]of TModeButtonBounds;
  PModeButtonBoundsTable=^TModeButtonBoundsTable;
  TMainModeImageView=packed record Prefix:array[0..$17F]of Byte;ButtonImage:TImage;end;
  PMainModeImageView=^TMainModeImageView;
begin
  PCanvasHandle(@MAP.Pad604A[0])^:=TBitmap(PBitmapReference(@MAP.Pad5FE4[$22])^).Canvas.Handle;
  MAP.MainMapCanvasHandle:=PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
  BitBlt(MAP.MainMapCanvasHandle,PModeButtonBoundsTable(@DATEN.Pair12AA[$16])^[Index].Left,0,25,25,
    PCanvasHandle(@MAP.Pad604A[0])^,PModeButtonBoundsTable(@DATEN.Pair12AA[$16])^[Index].Left,0,$00CC0020);
end;


{ ADDRESS: MAIN 0x000a0074 }
procedure DrawInactiveModeButtons(Index: ShortInt);
const AllModeButtons=23;
type
  PBitmapReference=^Pointer;
  PCanvasHandle=^Word;
  TModeButtonBounds=packed record Left,Right:Integer;end;
  TModeButtonBoundsTable=array[0..22]of TModeButtonBounds;
  PModeButtonBoundsTable=^TModeButtonBoundsTable;
  TMainModeImageView=packed record Prefix:array[0..$17F]of Byte;ButtonImage:TImage;end;
  PMainModeImageView=^TMainModeImageView;
begin
  if Index=AllModeButtons then
  begin
    PCanvasHandle(@MAP.Pad604A[0])^:=TBitmap(PBitmapReference(@MAP.Pad5FE4[$26])^).Canvas.Handle;
    MAP.MainMapCanvasHandle:=PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    BitBlt(MAP.MainMapCanvasHandle,0,0,640,25,PCanvasHandle(@MAP.Pad604A[0])^,0,0,$00CC0020);
  end
  else
  begin
    PCanvasHandle(@MAP.Pad604A[0])^:=TBitmap(PBitmapReference(@MAP.Pad5FE4[$26])^).Canvas.Handle;
    MAP.MainMapCanvasHandle:=PMainModeImageView(MAP.MainScreenFormPtr)^.ButtonImage.Canvas.Handle;
    BitBlt(MAP.MainMapCanvasHandle,PModeButtonBoundsTable(@DATEN.Pair12AA[$16])^[Index].Left,0,25,25,
      PCanvasHandle(@MAP.Pad604A[0])^,PModeButtonBoundsTable(@DATEN.Pair12AA[$16])^[Index].Left,0,$00CC0020);
  end;
end;


{ ADDRESS: MAIN 0x000a0144 }
procedure ScrollMapView(X,Y:Integer);
type
  TView10=packed record
    Pad0:array[0..$183]of Byte;
    Image:TImage;
  end;
  PView10=^TView10;
  TDimensions10=packed record
    Pad0:array[0..$11]of Byte;
    Width,Height:Integer;
  end;
  TDirty10=packed record
    Pad0:array[0..$73]of Byte;
    Value:Byte;
  end;
var
  Dimensions:TDimensions10 absolute DATEN.Pair12AA;
  Dirty:TDirty10 absolute DATEN.PadData1200_00CA;
begin
  if Dirty.Value<>0 then
  begin
    Dirty.Value:=0;
    RenderFullMapView;
  end
  else
    case Pred7c of
      0:begin
        if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X>0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width-X*32,Dimensions.Height,
              MainMapCanvasHandle,X*32,0,$00CC0020);
            RedrawMapColumnRange(21-X-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,X*(-32),0,X*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawMapColumnRange(0,-X-1);
          end;
        end
        else if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y>0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width,Dimensions.Height-Y*16,
              MainMapCanvasHandle,0,Y*16,$00CC0020);
            RedrawBottomMapRows(Y+1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,Y*(-16),Dimensions.Width,Y*16+Dimensions.Height,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawTopMapRows(-Y);
          end;
        end
        else RenderFullMapView;
      end;
      1:begin
        if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y>0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width-Y*32,Dimensions.Height,
              MainMapCanvasHandle,Y*32,0,$00CC0020);
            RedrawMapColumnRange(21-Y-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,Y*(-32),0,Y*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawMapColumnRange(0,-Y-1);
          end;
        end
        else if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width,X*16+Dimensions.Height,
              MainMapCanvasHandle,0,X*(-16),$00CC0020);
            RedrawBottomMapRows(-X+1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,X*16,Dimensions.Width,Dimensions.Height-X*16,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawTopMapRows(X);
          end;
        end
        else RenderFullMapView;
      end;
      2:begin
        if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,X*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,X*(-32),0,$00CC0020);
            RedrawMapColumnRange(X+21-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,X*32,0,Dimensions.Width-X*32,Dimensions.Height,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawMapColumnRange(0,X-1);
          end;
        end
        else if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Dimensions.Width,Y*16+Dimensions.Height,
              MainMapCanvasHandle,0,Y*(-16),$00CC0020);
            RedrawBottomMapRows(-Y+1);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,Y*16,Dimensions.Width,Dimensions.Height-Y*16,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawTopMapRows(Y);
          end;
        end
        else RenderFullMapView;
      end;
      3:begin
        if (X=0) and (Y<>0) and (Abs(Y)<23) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if Y<0 then
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,0,Y*32+Dimensions.Width,Dimensions.Height,
              MainMapCanvasHandle,Y*(-32),0,$00CC0020);
            RedrawMapColumnRange(Y+21-1-1,20);
          end
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,Y*32,0,Dimensions.Width-Y*32,Dimensions.Height,
              MainMapCanvasHandle,0,0,$00CC0020);
            RedrawMapColumnRange(0,Y-1);
          end;
        end
        else if (Y=0) and (X<>0) and (Abs(X)<18) then
        begin
          MainMapCanvasHandle:=PView10(MainScreenFormPtr)^.Image.Canvas.Handle;
          if X>0 then RenderFullMapView
          else
          begin
            WinProcs.BitBlt(MainMapCanvasHandle,0,X*(-16),Dimensions.Width,X*16+Dimensions.Height,
              MainMapCanvasHandle,0,0,$00CC0020);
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
  case DATEN.PredPair[0] of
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
  case Pred7c of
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
  FourColumnFrames: TFourColumnFrameTable absolute KOMPASS.TblA;
  SixColumnFrames: TSixColumnFrameTable absolute KOMPASS.TblB;
begin
  case Tile.Kind of
    $b: RotateTileKindAndFrame := FourColumnFrames[Pred7c, Frame];
    $34: RotateTileKindAndFrame := SixColumnFrames[Pred7c, Frame];
    0, $15, $0c, $1f, $24: RotateTileKindAndFrame := Frame;
  else
    begin
    RotateTileKindAndFrame := RotateTileFrameIndex(PSel16(Sel10Board)^[Tile.Kind].F6,
      PSel16(Sel10Board)^[Tile.Kind].F8, Frame mod PSel16(Sel10Board)^[Tile.Kind].W0C);
    case Pred7c of
      1, 3: Tile.Kind := PSel16(Sel10Board)^[Tile.Kind].F2;
    end;
    case Pred7c of
      2, 1:
        case Tile.Kind of
          $28: Tile.Kind := $51;
          $2c: Tile.Kind := $53;
          $30: Tile.Kind := $55;
        end;
    end;
    case Pred7c of
      2, 3:
        case Tile.Kind of
          $29: Tile.Kind := $52;
          $2d: Tile.Kind := $54;
          $31: Tile.Kind := $56;
        end;
    end;
    case Pred7c of
      2:
      case Tile.Kind of
      $58: Tile.Kind := $5a;
      $59: Tile.Kind := $5b;
      $5a: Tile.Kind := $58;
      $5b: Tile.Kind := $59;
      $5c: Tile.Kind := $5e;
      $5d: Tile.Kind := $5f;
      $5e: Tile.Kind := $5c;
      $5f: Tile.Kind := $5d;
      $60: Tile.Kind := $62;
      $61: Tile.Kind := $63;
      $62: Tile.Kind := $60;
      $63: Tile.Kind := $61;
      $64: Tile.Kind := $66;
      $65: Tile.Kind := $67;
      $66: Tile.Kind := $64;
      $67: Tile.Kind := $65;
      $68: Tile.Kind := $6a;
      $69: Tile.Kind := $6b;
      $6a: Tile.Kind := $68;
      $6b: Tile.Kind := $69;
      $71: Tile.Kind := $73;
      $72: Tile.Kind := $74;
      $73: Tile.Kind := $71;
      $74: Tile.Kind := $72;
      $75: Tile.Kind := $77;
      $76: Tile.Kind := $78;
      $77: Tile.Kind := $75;
      $78: Tile.Kind := $76;
      end;
      3:
      case Tile.Kind of
      $58: Tile.Kind := $5b;
      $59: Tile.Kind := $58;
      $5a: Tile.Kind := $59;
      $5b: Tile.Kind := $5a;
      $5c: Tile.Kind := $5f;
      $5d: Tile.Kind := $5c;
      $5e: Tile.Kind := $5d;
      $5f: Tile.Kind := $5e;
      $60: Tile.Kind := $63;
      $61: Tile.Kind := $60;
      $62: Tile.Kind := $61;
      $63: Tile.Kind := $62;
      $64: Tile.Kind := $67;
      $65: Tile.Kind := $64;
      $66: Tile.Kind := $65;
      $67: Tile.Kind := $66;
      $68: Tile.Kind := $6b;
      $69: Tile.Kind := $68;
      $6a: Tile.Kind := $69;
      $6b: Tile.Kind := $6a;
      $71: Tile.Kind := $74;
      $72: Tile.Kind := $71;
      $73: Tile.Kind := $72;
      $74: Tile.Kind := $73;
      $75: Tile.Kind := $78;
      $76: Tile.Kind := $75;
      $77: Tile.Kind := $76;
      $78: Tile.Kind := $77;
      end;
      1:
      case Tile.Kind of
      $58: Tile.Kind := $59;
      $59: Tile.Kind := $5a;
      $5a: Tile.Kind := $5b;
      $5b: Tile.Kind := $58;
      $5c: Tile.Kind := $5d;
      $5d: Tile.Kind := $5e;
      $5e: Tile.Kind := $5f;
      $5f: Tile.Kind := $5c;
      $60: Tile.Kind := $61;
      $61: Tile.Kind := $62;
      $62: Tile.Kind := $63;
      $63: Tile.Kind := $60;
      $64: Tile.Kind := $65;
      $65: Tile.Kind := $66;
      $66: Tile.Kind := $67;
      $67: Tile.Kind := $64;
      $68: Tile.Kind := $69;
      $69: Tile.Kind := $6a;
      $6a: Tile.Kind := $6b;
      $6b: Tile.Kind := $68;
      $71: Tile.Kind := $72;
      $72: Tile.Kind := $73;
      $73: Tile.Kind := $74;
      $74: Tile.Kind := $71;
      $75: Tile.Kind := $76;
      $76: Tile.Kind := $77;
      $77: Tile.Kind := $78;
      $78: Tile.Kind := $75;
      end;
    end;
    end;
  end;
end;


{$F-}
{ ADDRESS: MAIN 0x000a0e68 }
procedure RenderMapColumns(First,Last,Shift:Integer);
type
  TState10=packed record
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
  TRects10=packed record
    Height:Integer;
    Width2,SourceX,SourceY,MaskX,MaskY:Word;
    Top:Integer;
    HalfWidth:Word;
    Overlay:Integer;
    Roof,Ground,Reserved:Word;
  end;
  TRectsArray10=array[0..0]of TRects10;
  PRectsArray10=^TRectsArray10;
  TGroundRect10=packed record
    Height,SourceX,SourceY,Reserved,MaskX,MaskY:Integer;
  end;
  TGroundRects10=array[0..0]of TGroundRect10;
  PGroundRects10=^TGroundRects10;
  TKind10=packed record
    Pad0:array[0..3]of Byte;
    First:Integer;
    Pad6:array[6..11]of Byte;
    Period:Integer;
    Sheet:Word;
  end;
  TKinds10=array[0..0]of TKind10;
  PKinds10=^TKinds10;
  TBase10=packed record
    Reserved:Word;
    First:Integer;
  end;
  TBases10=array[0..0]of TBase10;
  PBases10=^TBases10;
  TBytes19x10=array[0..3,0..18]of Byte;
  PBytes19x10=^TBytes19x10;
  TBytes40x10=array[0..3,0..39]of Byte;
  PBytes40x10=^TBytes40x10;
  TBytes45x10=array[0..3,0..44]of Byte;
  PBytes45x10=^TBytes45x10;
  TCoords20x10=array[0..3,0..1,0..19]of Integer;
  PCoords20x10=^TCoords20x10;
  TCoords27x10=array[0..3,0..1,0..26]of Integer;
  PCoords27x10=^TCoords27x10;
  TSteps10=array[0..3,0..1]of Integer;
  PSteps10=^TSteps10;
  TOwnerRects10=array[1..3,1..8]of TRects10;
  POwnerRects10=^TOwnerRects10;
  TDamageRects10=array[1..3,0..10]of TRects10;
  PDamageRects10=^TDamageRects10;
  TFixed10=packed record
    Pad0:array[0..$289]of Byte;
    X,Y:Integer;
  end;
  PFixed10=^TFixed10;
  TRoots10=packed record
    Pad0:array[0..1]of Byte;
    Fixed:PFixed10;
    Base:PGroundRects10;
  end;
  TExtra10=packed record
    A,B:PGroundRects10;
  end;
  THeights10=packed record
    Pad0:array[0..7]of Byte;
    Values:array[0..16]of Integer;
  end;
  TBackground10=packed record
    Pad0:array[0..1]of Byte;
    First:array[0..9]of Byte;
    RoofHeight,Reserved,SourceX,SourceY,MaskX,MaskY,Top:Integer;
  end;
  THalfWidths10=packed record
    Pad0:array[0..137]of Byte;
    Values:array[0..1]of Integer;
  end;
  TPalette10=packed record
    Pad0:array[0..2]of Byte;
    Values:array[0..8]of Byte;
  end;
  TSize10=packed record
    Pad0:array[0..19]of Byte;
    Height:Integer;
  end;
  TImage10=packed record
    Pad0:array[0..$183]of Byte;
    Image:TImage;
  end;
  PImage10=^TImage10;
  TDcs10=array[0..16]of Word;
var
  StartRow:Integer;
  Palette,Level:Byte;
  ObjectIndex,GroundIndex:Integer;
  AllowGround,HasObject:Boolean;
  R:TState10 absolute G667E;
  Roots:TRoots10 absolute Pad54DC;
  Extra:TExtra10 absolute Pad54EA;
  Objects:PRectsArray10 absolute Pad54F6;
  Heights:THeights10 absolute DATEN.Pair00A4;
  Size:TSize10 absolute DATEN.Pair12AA;
  Background:TBackground10 absolute DATEN.PadData1200_0000;
  HalfWidths:THalfWidths10 absolute KOMPASS.Data1A00_0000;
  Palettes:TPalette10 absolute DATEN.Pair0070;
  Dcs:TDcs10 absolute W5FC0;
  Painted:Byte absolute W608A;
  ObjectSheet:Word absolute W6088;
  TileIndex:Integer absolute W6076;
  ImageTop:Integer absolute W6084;
  ImageHeight:Integer absolute W6086;
begin
  DATEN.G0056:=0;
  CacheBitmapCanvasHandles;
  MainMapCanvasHandle:=PImage10(MainScreenFormPtr)^.Image.Canvas.Handle;
  if Shift<0 then R.LimitY:=(-Shift)*16 else R.LimitY:=Size.Height;
  if Shift>0 then StartRow:=26-Shift else StartRow:=0;
  R.ScreenX:=First*32;
  R.ColumnParity:=((First mod 2)+Integer(ViewportParityBias)) mod 2;
  if Shift<0 then
    BitBlt(MainMapCanvasHandle,R.ScreenX,0,(Last+1-First)*32,(-Shift)*16,MainMapCanvasHandle,0,0,$00000042)
  else if Shift>0 then
    BitBlt(MainMapCanvasHandle,R.ScreenX,StartRow*16,(Last+1-First)*32,
      Size.Height-StartRow*16,MainMapCanvasHandle,0,0,$00000042)
  else BitBlt(MainMapCanvasHandle,R.ScreenX,0,(Last+1-First)*32,Size.Height,MainMapCanvasHandle,0,0,$00000042);
  for R.Column:=First to Last do
  begin
    R.ScreenY:=StartRow*16+(-16);
    R.WorldX:=PCoords20x10(R.Tables[5])^[Pred7c,R.ColumnParity,R.Column]+ViewportOriginXSigned+
      PCoords27x10(R.Tables[6])^[Pred7c,R.ColumnParity,StartRow];
    R.WorldY:=PCoords20x10(R.Tables[7])^[Pred7c,R.ColumnParity,R.Column]+ViewportOriginYSigned+
      PCoords27x10(R.Tables[8])^[Pred7c,R.ColumnParity,StartRow];
    R.Parity:=(1-R.ColumnParity+StartRow) mod 2;
    R.BaseMask:=False;
    repeat
      Painted:=0;
      if (R.WorldX>=0) and (R.WorldY>=0) and (R.WorldX<=250) and (R.WorldY<=250) then
      begin
        R.LandHeight:=GetViewCornerHeight(R.WorldX,R.WorldY);
        R.LandKind:=PBytes19x10(R.Tables[0])^[Pred7c,TerrainSlopeKindMap^[R.WorldX,R.WorldY]];
        R.Tile:=TerrainBaseKindMap^[R.WorldX,R.WorldY];
        R.Kind:=StructureTileKindMap^[R.WorldX,R.WorldY];
        R.Phase:=TileVisualVariantMap^[R.WorldX,R.WorldY];
        if DATEN.G0086<>0 then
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
              else R.Phase:=Integer(R.Phase) mod PKinds10(Sel10Board)^[R.Kind].Period;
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
              else R.Phase:=Integer(R.Phase) mod PKinds10(Sel10Board)^[R.Kind].Period;
            end;
          end;
        if R.Kind=255 then begin AllowGround:=True;HasObject:=False;end
        else
        begin
          HasObject:=True;
          ObjectIndex:=PKinds10(Sel10Board)^[R.Kind].First+
            Integer(RotateTileKindAndFrame(PTileKindView(@R.Kind)^,R.Phase)) mod PKinds10(Sel10Board)^[R.Kind].Period;
          if Objects^[ObjectIndex].Ground=1 then AllowGround:=True else AllowGround:=False;
        end;
        if AllowGround then
          if R.Tile>=10 then
          begin
            if R.Tile<55 then
            begin
              TileIndex:=PBytes45x10(R.Tables[2])^[Pred7c,R.Tile-10+0];
              R.DestY:=R.ScreenY-Integer(R.LandHeight)*9-Heights.Values[R.LandKind];
              if R.DestY<=R.LimitY then
              begin
if R.BaseMask then
          begin
            BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.A^[TileIndex].Height),W5FCE,Extra.A^[TileIndex].MaskX+Integer(R.Parity)*32,
    Extra.A^[TileIndex].MaskY,$008800C6);
            R.BaseMask:=False;
          end;
          BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.A^[TileIndex].Height),W5FCE,Extra.A^[TileIndex].SourceX+Integer(R.Parity)*32,
    Extra.A^[TileIndex].SourceY,$00EE0086);
          Painted:=1;
              end;
            end
            else if R.Tile<=94 then
            begin
              TileIndex:=PBytes40x10(R.Tables[1])^[Pred7c,R.Tile-55];
              R.DestY:=R.ScreenY-Integer(R.LandHeight)*9-Heights.Values[R.LandKind];
              if R.DestY<=R.LimitY then
              begin
if R.BaseMask then
          begin
            BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.B^[TileIndex].Height),W5FCE,Extra.B^[TileIndex].MaskX+Integer(R.Parity)*32,
    Extra.B^[TileIndex].MaskY,$008800C6);
            R.BaseMask:=False;
          end;
          BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,
    Extra.B^[TileIndex].Height),W5FCE,Extra.B^[TileIndex].SourceX+Integer(R.Parity)*32,
    Extra.B^[TileIndex].SourceY,$00EE0086);
          Painted:=1;
              end;
            end;
          end
          else
          begin
            GroundIndex:=Background.First[R.Tile]+R.LandKind;
            if R.Kind=255 then TileIndex:=PBases10(Tbl54E6)^[GroundIndex].First+R.Phase
            else TileIndex:=PBases10(Tbl54E6)^[GroundIndex].First+
              Integer(R.Phase) div PKinds10(Sel10Board)^[R.Kind].Period;
            ImageTop:=Integer(R.LandHeight)*9+Heights.Values[R.LandKind];
            R.DestY:=R.ScreenY-ImageTop;
            if R.DestY<=R.LimitY then
            begin
if R.BaseMask then
          begin
            BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],
    MinInt32(Roots.Base^[TileIndex].Height,R.LimitY-R.DestY),W5FCE,Roots.Base^[TileIndex].MaskX+
    Integer(R.Parity)*32,Roots.Base^[TileIndex].MaskY,$008800C6);
            R.BaseMask:=False;
          end;
          BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],
    MinInt32(Roots.Base^[TileIndex].Height,R.LimitY-R.DestY),W5FCE,Roots.Base^[TileIndex].SourceX+
    Integer(R.Parity)*32,Roots.Base^[TileIndex].SourceY,$00EE0086);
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
BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,ImageHeight),W5FC2,
    Integer(R.Parity)*32+Background.MaskX,Background.MaskY,$008800C6);
BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,ImageHeight),W5FC2,
    Integer(R.Parity)*32+Background.SourceX,Background.SourceY,$00EE0086);
              R.BaseMask:=True;
              Painted:=1;
            end;
          end;
          ObjectSheet:=PKinds10(Sel10Board)^[R.Kind].Sheet;
          TileIndex:=ObjectIndex;
          ImageTop:=R.Height*9+Objects^[TileIndex].Top;
          R.HalfWidth:=Objects^[TileIndex].HalfWidth;
          R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-Objects^[TileIndex].Width2*R.Parity);
          R.DestY:=R.ScreenY-ImageTop;
          if R.DestY<=R.LimitY then
          begin
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,
    Objects^[TileIndex].Height),Dcs[ObjectSheet],Objects^[TileIndex].MaskX+(32-R.HalfWidth)*R.Parity,
    Objects^[TileIndex].MaskY,$008800C6);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,
    Objects^[TileIndex].Height),Dcs[ObjectSheet],Objects^[TileIndex].SourceX+(32-R.HalfWidth)*R.Parity,
    Objects^[TileIndex].SourceY,$00660046);
            Painted:=1;
          end;
          if Objects^[TileIndex].Overlay>=1 then
            if DATEN.G0058<>0 then
            begin
              Palette:=Palettes.Values[TileOwnerIdMap^[R.WorldX,R.WorldY]];
              ImageTop:=R.Height*9+POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].Top;
              R.HalfWidth:=POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].HalfWidth;
              R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-
                POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].Width2*R.Parity);
              ImageHeight:=POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].Height;
              R.DestY:=R.ScreenY-ImageTop;
              if R.DestY<=R.LimitY then
              begin
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    W5FCE,POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].MaskX+(32-R.HalfWidth)*R.Parity,
    POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,Palette].MaskY,$008800C6);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    W5FCE,POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,
    Palette].SourceX+(32-R.HalfWidth)*R.Parity,POwnerRects10(R.OwnerMarks)^[Objects^[TileIndex].Overlay,
    Palette].SourceY,$00EE0086);
                Painted:=1;
              end;
            end
            else if DATEN.Pair0058[1]<>0 then
            begin
              Level:=MinInt32(10,Integer(TileRatingMap^[R.WorldX,R.WorldY]) div 10);
              ImageTop:=R.Height*9+PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].Top;
              R.HalfWidth:=PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].HalfWidth;
              R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-
                PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].Width2*R.Parity);
              ImageHeight:=PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].Height;
              R.DestY:=R.ScreenY-ImageTop;
              if R.DestY<=R.LimitY then
              begin
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    W5FCE,PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].MaskX+(32-R.HalfWidth)*R.Parity,
    PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].MaskY,$008800C6);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,MinInt32(R.LimitY-R.DestY,ImageHeight),
    W5FCE,PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].SourceX+(32-R.HalfWidth)*R.Parity,
    PDamageRects10(R.Damage)^[Objects^[TileIndex].Overlay,Level].SourceY,$00EE0086);
                Painted:=1;
              end;
            end;
        end;
      end
      else
      begin
        R.DestY:=R.ScreenY;
        if DATEN.G0086<>0 then R.DestY:=R.DestY-9;
        if R.DestY<=R.LimitY then
        begin
BitBlt(MainMapCanvasHandle,R.ScreenX,R.DestY,HalfWidths.Values[R.Parity],MinInt32(R.LimitY-R.DestY,32),W5FCE,
    Integer(R.Parity)*32+Roots.Fixed^.X,Roots.Fixed^.Y,$00EE0086);
          Painted:=1;
        end;
      end;
      R.ScreenY:=R.ScreenY+16;
      R.WorldX:=R.WorldX+PSteps10(R.Tables[3])^[Pred7c,R.Parity];
      R.WorldY:=R.WorldY+PSteps10(R.Tables[4])^[Pred7c,R.Parity];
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
          TileIndex:=PKinds10(Sel10Board)^[R.Kind].First+
            Integer(RotateTileKindAndFrame(PTileKindView(@R.Kind)^,R.Phase)) mod PKinds10(Sel10Board)^[R.Kind].Period;
          ImageTop:=R.Height*9+Objects^[TileIndex].Top;
          R.DestY:=R.ScreenY-ImageTop;
          if R.DestY<=R.LimitY then
          begin
            R.HalfWidth:=Objects^[TileIndex].HalfWidth;
            R.Span:=(1-R.Parity*2)*(32-R.HalfWidth-Objects^[TileIndex].Width2*R.Parity);
            ObjectSheet:=PKinds10(Sel10Board)^[R.Kind].Sheet;
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,R.LimitY-R.DestY,Dcs[ObjectSheet],
    Objects^[TileIndex].MaskX+(32-R.HalfWidth)*R.Parity,Objects^[TileIndex].MaskY,$008800C6);
BitBlt(MainMapCanvasHandle,(1-R.Parity)*R.HalfWidth+R.ScreenX,R.DestY,R.Span,R.LimitY-R.DestY,Dcs[ObjectSheet],
    Objects^[TileIndex].SourceX+(32-R.HalfWidth)*R.Parity,Objects^[TileIndex].SourceY,$00EE0086);
          end;
        end;
      end;
      R.ScreenY:=R.ScreenY+16;
      R.WorldX:=R.WorldX+PSteps10(R.Tables[3])^[Pred7c,R.Parity];
      R.WorldY:=R.WorldY+PSteps10(R.Tables[4])^[Pred7c,R.Parity];
      R.Parity:=1-R.Parity;
    end;
    R.ScreenX:=R.ScreenX+32;
    R.ColumnParity:=1-R.ColumnParity;
  end;
  DATEN.G0056:=1;
end;

{$F+}

{$F-}
{ ADDRESS: MAIN 0x000a21b7 }
function IsProjectedMapRangeVisible(A, B, C, D, E, F: Integer): Boolean;
begin
  IsProjectedMapRangeVisible := (A <= $13) and (B >= 0)
    and (((F * 9) div 32) + 1 <= D)
    and (((E * 9) div 32) + $2A >= C);
end;
{$F+}

{ ADDRESS: MAIN 0x000a21f9 }
procedure RedrawMapRect(A0, A1, A2, A3: Integer);
var
  Temp,First,Last,Lower,Upper,Z1,Z2: Integer;
  ViewX: Integer absolute ViewportOriginX;
  ViewY: Integer absolute ViewportOriginY;
  ViewBias: Integer absolute ViewportParityBias;
begin
  case DATEN.PredPair[0] of
    0: begin
         First := A0-ViewX-(A1-ViewY)+ViewBias-A3;
         Last := First+A2+A3-1;
         Lower := A0-ViewX+A1-ViewY+1;
         Upper := Lower+A2+A3-1-1;
         Z1 := GetMaxCellHeight(A0,A1);
         Z2 := GetMaxCellHeight(A0+A2-1,A1+A3-1);
       end;
    2: begin
         Temp := A0-ViewX-(A1-ViewY)+ViewBias-A3;
         First := 19-(Temp+A2+A3-1);
         Last := 19-Temp;
         Temp := A0-ViewX+A1-ViewY+1;
         Upper := 26-Temp;
         Lower := 26-(Temp+A2+A3-1-1);
         Z1 := GetMaxCellHeight(A0+A2-1,A1+A3-1);
         Z2 := GetMaxCellHeight(A0,A1);
       end;
    1: begin
         First := A0-ViewX+(A1-ViewY)-1;
         Last := First+A2+A3-1;
         Temp := A0-ViewX-(A1-ViewY)+ViewBias-A3;
         Upper := 19-Temp;
         Lower := Upper-A2-A3+1;
         Z1 := GetMaxCellHeight(A0+A2-1,A1);
         Z2 := GetMaxCellHeight(A0,A1+A3-1);
       end;
    3: begin
         Temp := A0-ViewX+(A1-ViewY)-1;
         First := 25-(Temp+A2+A3-1);
         Last := 25-Temp;
         Temp := A0-ViewX-(A1-ViewY)+ViewBias-A3;
         Lower := Temp;
         Upper := Temp+A2+A3-1;
         Z1 := GetMaxCellHeight(A0+A2-1,A1);
         Z2 := GetMaxCellHeight(A0,A1+A3-1);
       end;
  end;
  if IsProjectedMapRangeVisible(First,Last,Lower,Upper,Z1,Z2) then
    RedrawMapColumnRange(First,Last);
end;

{ ADDRESS: MAIN 0x000a245b }
function IsMapTileVisible(A0,A1:Integer):Boolean;
var
  Temp,First,Last,Lower,Upper,Z1,Z2:Integer;
  ViewX:Integer absolute ViewportOriginX;
  ViewY:Integer absolute ViewportOriginY;
  ViewBias:Integer absolute ViewportParityBias;
begin
  case DATEN.PredPair[0] of
    0:begin
      First:=A0-ViewX-(A1-ViewY)+ViewBias-1;
      Last:=First+1;
      Lower:=A0-ViewX+A1-ViewY+1;
      Upper:=Lower;
      Z1:=GetMaxCellHeight(A0,A1);
      Z2:=GetMaxCellHeight(A0,A1);
    end;
    2:begin
      Temp:=A0-ViewX-(A1-ViewY)+ViewBias-1;
      First:=19-(Temp+1);
      Last:=19-Temp;
      Temp:=A0-ViewX+A1-ViewY+1;
      Upper:=26-Temp;
      Lower:=26-Temp;
      Z1:=GetMaxCellHeight(A0,A1);
      Z2:=GetMaxCellHeight(A0,A1);
    end;
    1:begin
      First:=A0-ViewX+(A1-ViewY)-1;
      Last:=First+1;
      Temp:=A0-ViewX-(A1-ViewY)+ViewBias-1;
      Upper:=19-Temp;
      Lower:=Upper-1;
      Z1:=GetMaxCellHeight(A0,A1);
      Z2:=GetMaxCellHeight(A0,A1);
    end;
    3:begin
      Temp:=A0-ViewX+(A1-ViewY)-1;
      First:=25-(Temp+1);
      Last:=25-Temp;
      Temp:=A0-ViewX-(A1-ViewY)+ViewBias-1;
      Lower:=Temp;
      Upper:=Temp+1;
      Z1:=GetMaxCellHeight(A0,A1);
      Z2:=GetMaxCellHeight(A0,A1);
    end;
  end;
  if IsProjectedMapRangeVisible(First,Last,Lower,Upper,Z1,Z2) then
    IsMapTileVisible:=True
  else IsMapTileVisible:=False;
end;

{ ADDRESS: MAIN 0x000a264d }
procedure RedrawMapBetweenPoints(A0, A1, A2, A3: Integer);
begin
  RedrawMapRect(Word(MinInt32(A0, A2)), Word(MinInt32(A1, A3)),
    Abs(A0 - A2) + 1, Abs(A1 - A3) + 1);
end;

{ ADDRESS: MAIN 0x000a2697 }
procedure RedrawBottomMapRows(A0: Integer);
begin
  if A0 > 0 then
    RenderMapColumns(0, $13, A0);
end;

{ ADDRESS: MAIN 0x000a26ae }
procedure RedrawTopMapRows(A0: Integer);
begin
  if A0 > 0 then
    RenderMapColumns(0, $13, -A0);
end;

{ ADDRESS: MAIN 0x000a26c8 }
procedure RedrawMapColumnRange(A0, A1: Integer);
begin
  if (A1 >= 0) and (A0 <= 19) then
    RenderMapColumns(Word(MaxInt32(A0, 0)), Word(MinInt32(A1, 19)), 0);
end;

{ ADDRESS: MAIN 0x000a2700 }
procedure RenderFullMapView;
begin
  RenderMapColumns(0, $13, 0);
end;

{ ADDRESS: MAIN 0x000a271b }
procedure LoadRenderTablesFromFile;
type
  TBytes19 = array[0..3,0..18]of Byte;PBytes19=^TBytes19;
  TBytes40 = array[0..3,0..39]of Byte;PBytes40=^TBytes40;
  TBytes45 = array[0..3,0..44]of Byte;PBytes45=^TBytes45;
  TPairs = array[0..3,0..1]of Integer;PPairs=^TPairs;
  TStrip20 = array[0..3,0..1,0..19]of Integer;PStrip20=^TStrip20;
  TStrip27 = array[0..3,0..1,0..26]of Integer;PStrip27=^TStrip27;
  TGrid12 = array[1..3,0..10,0..11]of Integer;PGrid12=^TGrid12;
  TGrid8 = array[1..3,1..8,0..11]of Integer;PGrid8=^TGrid8;
var
  I: ShortInt;
  J,K: Integer;
  L: ShortInt;
  F: Text;
  B: Byte;
  W: Integer;
  Values19: PBytes19 absolute G667E;
  Values40: PBytes40 absolute G6682;
  Values45: PBytes45 absolute G6686;
  PairsA: PPairs absolute G668A;
  PairsB: PPairs absolute G668E;
  Strip20A: PStrip20 absolute G6692;
  Strip27A: PStrip27 absolute G6696;
  Strip20B: PStrip20 absolute G669A;
  Strip27B: PStrip27 absolute G669E;
  Grid12: PGrid12 absolute G66C2;
  Grid8: PGrid8 absolute G66C6;
  FilePath: String[144] absolute G4DE2;
{$I-}
begin
  Assign(F, FilePath+'darstell.dat');
  Reset(F);
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
  begin
    for J:=0 to 18 do
      begin Read(F,B); Values19^[I,J]:=B; end;
    ReadLn(F);
  end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
  begin
    for J:=0 to 39 do
      begin Read(F,B); Values40^[I,J]:=B; end;
    ReadLn(F);
  end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
  begin
    for J:=0 to 44 do
      begin Read(F,B); Values45^[I,J]:=B; end;
    ReadLn(F);
  end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
    for J:=0 to 1 do
      begin Read(F,W); PairsA^[I,J]:=W; end;
  ReadLn(F);
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
    for J:=0 to 1 do
      begin Read(F,W); PairsB^[I,J]:=W; end;
  ReadLn(F);
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
    for J:=0 to 1 do
    begin
      for K:=0 to 19 do
        begin Read(F,W); Strip20A^[I,J,K]:=W; end;
      ReadLn(F);
    end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
    for J:=0 to 1 do
    begin
      for K:=0 to 26 do
        begin Read(F,W); Strip27A^[I,J,K]:=W; end;
      ReadLn(F);
    end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
    for J:=0 to 1 do
    begin
      for K:=0 to 19 do
        begin Read(F,W); Strip20B^[I,J,K]:=W; end;
      ReadLn(F);
    end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for I:=0 to 3 do
    for J:=0 to 1 do
    begin
      for K:=0 to 26 do
        begin Read(F,W); Strip27B^[I,J,K]:=W; end;
      ReadLn(F);
    end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for J:=1 to 3 do
    for K:=0 to 10 do
    begin
      for L:=0 to 11 do
        begin Read(F,W); Grid12^[J,K,L]:=W; end;
      ReadLn(F);
    end;
  if not Eof(F) then ReadLn(F) else Halt(0);
  for J:=1 to 3 do
    for K:=1 to 8 do
    begin
      for L:=0 to 11 do
        begin Read(F,W); Grid8^[J,K,L]:=W; end;
      ReadLn(F);
    end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000a2d4c }
procedure AllocateAndLoadRenderTables;
begin
  GetMem(G66C2, 792);
  GetMem(G66C6, 576);
  GetMem(G667E, 76);
  GetMem(G6682, 160);
  GetMem(G6686, 180);
  GetMem(G668A, 16);
  GetMem(G668E, 16);
  GetMem(G6692, 320);
  GetMem(G6696, 432);
  GetMem(G669A, 320);
  GetMem(G669E, 432);
  LoadRenderTablesFromFile;
end;

{ ADDRESS: MAIN 0x000a2df8 }
procedure FreeRenderTables;
begin
  FreeMem(G667E, 76);
  FreeMem(G6682, 160);
  FreeMem(G6686, 180);
  FreeMem(G668A, 16);
  FreeMem(G668E, 16);
  FreeMem(G6692, 320);
  FreeMem(G6696, 432);
  FreeMem(G669A, 320);
  FreeMem(G669E, 432);
  FreeMem(G66C2, 792);
  FreeMem(G66C6, 576);
end;

{ ADDRESS: MAIN 0x000a2eaa }
procedure WriteRenderState(var A0:File);
{$I-}
begin
  BlockWrite(A0,G667E^,76);
  BlockWrite(A0,G6682^,160);
  BlockWrite(A0,G6686^,180);
  BlockWrite(A0,G668A^,16);
  BlockWrite(A0,G668E^,16);
  BlockWrite(A0,G6692^,320);
  BlockWrite(A0,G6696^,432);
  BlockWrite(A0,G669A^,320);
  BlockWrite(A0,G669E^,432);
  BlockWrite(A0,W66A2,2);
  BlockWrite(A0,W66A4,2);
  BlockWrite(A0,W66A6,2);
  BlockWrite(A0,W66A8,2);
  BlockWrite(A0,W66AA,2);
  BlockWrite(A0,W66AC,2);
  BlockWrite(A0,W66AE,2);
  BlockWrite(A0,W66B0,2);
  BlockWrite(A0,W66B2,2);
  BlockWrite(A0,W66B4,2);
  BlockWrite(A0,W66B6,2);
  BlockWrite(A0,W66B8,2);
  BlockWrite(A0,W66BA,2);
  BlockWrite(A0,B66BC,1);
  BlockWrite(A0,B66BD,1);
  BlockWrite(A0,B66BE,1);
  BlockWrite(A0,B66BF,1);
  BlockWrite(A0,B66C0,1);
  BlockWrite(A0,B66C1,1);
  BlockWrite(A0,G66C2^,792);
  BlockWrite(A0,G66C6^,576);
end;
{$I+}

{ ADDRESS: MAIN 0x000a313a }
procedure ReadRenderState(var A0:File);
{$I-}
begin
  BlockRead(A0,G667E^,76);
  BlockRead(A0,G6682^,160);
  BlockRead(A0,G6686^,180);
  BlockRead(A0,G668A^,16);
  BlockRead(A0,G668E^,16);
  BlockRead(A0,G6692^,320);
  BlockRead(A0,G6696^,432);
  BlockRead(A0,G669A^,320);
  BlockRead(A0,G669E^,432);
  BlockRead(A0,W66A2,2);
  BlockRead(A0,W66A4,2);
  BlockRead(A0,W66A6,2);
  BlockRead(A0,W66A8,2);
  BlockRead(A0,W66AA,2);
  BlockRead(A0,W66AC,2);
  BlockRead(A0,W66AE,2);
  BlockRead(A0,W66B0,2);
  BlockRead(A0,W66B2,2);
  BlockRead(A0,W66B4,2);
  BlockRead(A0,W66B6,2);
  BlockRead(A0,W66B8,2);
  BlockRead(A0,W66BA,2);
  BlockRead(A0,B66BC,1);
  BlockRead(A0,B66BD,1);
  BlockRead(A0,B66BE,1);
  BlockRead(A0,B66BF,1);
  BlockRead(A0,B66C0,1);
  BlockRead(A0,B66C1,1);
  BlockRead(A0,G66C2^,792);
  BlockRead(A0,G66C6^,576);
end;
{$I+}

{$F-}
{ ADDRESS: MAIN 0x000a341c }
function Proc10_341C(Cursor: PPChar10): PChar;
var
  Start, Walk: PChar;
begin
  Start := Cursor^;
  if Cursor^ <> nil then
  begin
    Walk := Cursor^;
    while Walk^ = ' ' do
      Inc(Walk);
    Start := Walk;
    while (Walk^ <> #0) and (Walk^ <> ',') do
      Inc(Walk);
    if Walk^ = ',' then
    begin
      Walk^ := #0;
      Inc(Walk);
    end;
    Cursor^ := Walk;
  end;
  Proc10_341C := Start;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000a34a9 }
procedure Proc10_34A9;
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000a34d6 }
procedure Proc10_34D6;
begin
end;
{$F+}

{ ADDRESS: MAIN 0x000a3529 }
procedure Proc10_3529;
begin
end;

{ ADDRESS: MAIN 0x000a35a0 }
procedure Proc10_35A0;
begin
end;

{ ADDRESS: MAIN 0x000a35e2 }
procedure Proc10_35E2;
begin
end;

{ ADDRESS: MAIN 0x000a3644 }
procedure Proc10_3644;
begin
end;

{ ADDRESS: MAIN 0x000a3682 }
procedure Proc10_3682;
begin
end;

{ ADDRESS: MAIN 0x000a36f3 }
procedure Proc10_36F3;
begin
end;

{ ADDRESS: MAIN 0x000a383c }
procedure Proc10_383C;
begin
end;

{ ADDRESS: MAIN 0x000a3863 }
procedure Proc10_3863;
begin
end;

{ ADDRESS: MAIN 0x000a38b1 }
procedure Proc10_38B1;
begin
end;

{ ADDRESS: MAIN 0x000a3b4e }
procedure Proc10_3B4E;
begin
end;

{ ADDRESS: MAIN 0x000a3b8d }
procedure Proc10_3B8D;
begin
end;

{ ADDRESS: MAIN 0x000a3d7b }
procedure Proc10_3D7B;
begin
end;

{ ADDRESS: MAIN 0x000a3dd3 }
procedure Proc10_3DD3;
begin
end;

{ ADDRESS: MAIN 0x000a3e49 }
procedure Proc10_3E49;
begin
end;

{ ADDRESS: MAIN 0x000a3e6b }
procedure Proc10_3E6B;
begin
end;

{ ADDRESS: MAIN 0x000a3e7b }
procedure Proc10_3E7B;
begin
end;
{ Synthetic CallersInit10 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
