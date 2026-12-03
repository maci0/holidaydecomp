unit Uemap2;
{ Reconstructed scaffold, holiday.exe code segment 23 (21383 bytes).
  This is form unit for TUebersichtsmap2; the original kept its forms inside the segment's own
  unit (docs/tree.md).
  Evidence: form TUebersichtsmap2, 7 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UBERMENU;

type
  TCell21 = packed record
    F0, F1, F2, F3, F4, F5, F6: Byte;
  end;
  TCellArr21 = array[0..0] of TCell21;
  PCell21 = ^TCellArr21;
  TMap21 = packed record
    W0, W1, W2, W3, W4: Word;
    W5: Word;
    W6, W7, W8, W9: Word;
  end;
  TMapArr21 = array[0..0] of TMap21;
  PMap21 = ^TMapArr21;
  TInner = packed record
    Pad: array[0..11] of Byte;
    Sel: Word;
    More: Word;
  end;
  PInner = ^TInner;
  TOuter = packed record
    Pad: array[0..$18f] of Byte;
    Inner: PInner;
  end;
  POuter = ^TOuter;
  TOuter2 = packed record
    Pad: array[0..$193] of Byte;
    Inner: PInner;
  end;
  POuter2 = ^TOuter2;
  TCell8 = packed record W0, W1, W2, W3: Word; end;
  TGrid8 = array[0..1, 0..21] of TCell8;
  PGrid8 = ^TGrid8;
  TTab8 = array[16..21] of TCell8;
  PTab8 = ^TTab8;
  PPtr23 = ^Pointer;
  TThing23 = class(TObject)
    procedure Slot0; virtual;
    procedure Slot1; virtual;
    procedure Slot2; virtual;
    procedure Slot3; virtual;
    procedure Slot4; virtual;
    procedure Slot5; virtual;
    procedure Slot6; virtual;
    procedure Slot7; virtual;
    procedure Slot8; virtual;
    procedure Slot9; virtual;
    procedure Slot10; virtual;
    procedure Slot11; virtual;
    procedure Slot12; virtual;
  end;
  TRec18C = packed record
    Pad: array[0..$21] of Byte;
    W22: Integer;
    W24: Integer;
  end;
  PRec18C = ^TRec18C;
  TRec20N = packed record
    W0, W2: Integer;
    Pad: array[0..15] of Byte;
  end;
  TArr20N = array[0..255] of TRec20N;
  TSet7 = set of 0..7;
  TRec7372N = packed record
    Pad: array[0..9] of Byte;
    W0A: Word;
    Rest: array[0..7] of Byte;
  end;
  TArr7372N = array[0..126] of TRec7372N;
  PArr7372N = ^TArr7372N;
  TOverState23 = packed record
    F198: ShortInt;
    F199: ShortInt;
    F19A: Byte;
    F19B: Integer;
    F19D: Integer;
    F19F: Byte;
    F1A0: Word;
    F1A2: Word;
    F1A4: Byte;
    F1A5: Byte;
    F1A6: Byte;
    F1A7: Byte;
    F1A8: PTab8;
    F1AC: Pointer;
    F1B0: Word;
    F1B2: Word;
    Pad1B4: array[0..7] of Byte;
    F1BC: Integer;
    F1BE: Word;
    F1C0, F1C2: Integer;
    F1C4: Word;
    F1C6: Integer;
    F1C8: Integer;
    F1CA: Integer;
    Pad1CC: array[0..5] of Byte;
    F1D2: TBitmap;
    F1D6: TBitmap;
    F1DA: TBitmap;
    F1DE: TBitmap;
    F1E2: TBitmap;
    F1E6: TBitmap;
    F1EA: TBitmap;
    F1EE: TBitmap;
    F1F2: TBitmap;
    F1F6: TBitmap;
    F1FA: TBitmap;
    F1FE: TBitmap;
    F202: TBitmap;
    F206: TBitmap;
    F20A: TBitmap;
    F20E: PGrid8;
    Pad212: Byte;
    F213: ShortInt;
  end;
  TOver23 = packed record
    Pad000: array[0..$23] of Byte;
    F24: Integer;
    Pad26: array[0..$155] of Byte;
    F17C: TImage;
    F180: Pointer;
    F184: Pointer;
    F188: Pointer;
    F18C: PRec18C;
    Pad190: array[0..7] of Byte;
    F198: ShortInt;
    F199: ShortInt;
    F19A: Byte;
    F19B: Integer;
    F19D: Integer;
    F19F: Byte;
    F1A0: Word;
    F1A2: Word;
    F1A4: Byte;
    F1A5: Byte;
    F1A6: Byte;
    F1A7: Byte;
    F1A8: PTab8;
    F1AC: Pointer;
    F1B0: Word;
    F1B2: Word;
    Pad1B4: array[0..7] of Byte;
    F1BC: Integer;
    F1BE: Word;
    F1C0, F1C2: Integer;
    F1C4: Integer;
    F1C6: Integer;
    F1C8: Integer;
    F1CA: Integer;
    Pad1CC: array[0..5] of Byte;
    F1D2: TBitmap;
    F1D6: TBitmap;
    F1DA: TBitmap;
    F1DE: TBitmap;
    F1E2: TBitmap;
    F1E6: TBitmap;
    F1EA: TBitmap;
    F1EE: TBitmap;
    F1F2: TBitmap;
    F1F6: TBitmap;
    F1FA: TBitmap;
    F1FE: TBitmap;
    F202: TBitmap;
    F206: TBitmap;
    F20A: TBitmap;
    F20E: PGrid8;
    Pad212: Byte;
    F213: ShortInt;
  end;
  POver23 = ^TOver23;
  TCallback23 = function(A0, A1: Word): Word;
  TRec6532 = packed record
    Pad: array[0..$407] of Byte;
    W408: Integer;
    W40A: Integer;
  end;
  PRec6532 = ^TRec6532;
  { Non-owning view of logical UBERMENU.Data3C00 through 3DCF. }
  TGeometry23 = packed record
    Prefix: array[0..$17F] of Byte;
    Rows: array[0..3, 0..9] of Integer;
  end;

function Const38(P: Pointer): Word;
function Const3A(P: Pointer): Word;
function Const3C(P: Pointer): Word;
function HitTestOverviewControl(A0, A1: Word; A2: ShortInt; var A3: TOver23): Byte;
procedure OverviewPixelsToMapCell(X, Y: Integer; var MapY, MapX, DX, DY: Integer; var Obj: TOver23);
function ProjectOverviewPixelX(A0, A1: Word; A2: Pointer): Word;
function ProjectOverviewPixelY(A0, A1: Word; A2: Pointer): Word;
function GetOwnershipReliefAtlasX(A0, A1: Word): Word;
function GetOwnershipReliefAtlasY(A0, A1: Word): Word;
function GetOwnershipSlopeAtlasX(A0, A1: Word): Word;
function GetOwnershipSlopeAtlasY(A0, A1: Word): Word;
function GetTerrainReliefAtlasX(A0, A1: Word): Word;
function GetTerrainReliefAtlasY(A0, A1: Word): Word;
function GetTerrainSlopeAtlasX(A0, A1: Word): Word;
function GetTerrainSlopeAtlasY(A0, A1: Word): Word;
function GetStructureReliefAtlasX(A0, A1: Word): Word;
function GetStructureReliefAtlasY(A0, A1: Word): Word;
function GetStructureSlopeAtlasX(A0, A1: Word): Word;
function GetStructureSlopeAtlasY(A0, A1: Word): Word;
function GetCoarseValuesAtlasX(A0, A1: Word): Word;
function GetCoarseValuesAtlasY(A0, A1: Word): Word;
function GetTileRatingAtlasX(A0, A1: Word): Word;
function GetTileRatingAtlasY(A0, A1: Word): Word;
function GetStructureClassesAtlasX(A0, A1: Word): Word;
function GetStructureClassesAtlasY(A0, A1: Word): Word;
procedure BlitOverviewTiles(A0, A1, A2, A3: Word; C0, C1: TCallback23; var Obj: TOver23);
procedure DrawOverviewOwnershipRelief(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewStructureRelief(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewCoarseValues(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewStructureClasses(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewTileRatings(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewTerrainRelief(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewStructureSlopes(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewOwnershipSlopes(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewTerrainSlopes(A0, A1, A2, A3: Word; A4: Pointer);
procedure DrawOverviewViewportOutline(var Obj: TOver23);
procedure EraseOverviewViewportOutline(var Obj: TOver23);
procedure RefreshOverviewMapArea(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewMode4Area(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewPlacementArea(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewRemovalArea(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewMode2Area(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewRouteArea(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewChangedArea(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RefreshOverviewModes1To4Area(X1, Y1, X2, Y2: Word; Window: Pointer);
procedure RedrawOverviewMapCellRect(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; A6: Pointer);
procedure DrawOverviewPixels(A0, A1, A2, A3: Word; var Obj: TOver23);
procedure DrawOverviewExposedPixels(A0, A1, A2, A3: Word; var Obj: TOver23);
procedure RedrawOverviewPixelRect(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
procedure RedrawOverviewPixelsWithOutline(A0: TSet7; A1, A2, A3, A4: Word; A5, A6: Byte; var A7: TOver23);
procedure DrawOverviewPixelsForActiveLayer(A0: TSet7; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
procedure RedrawWholeOverview(var Obj: TOver23);
procedure PanOverviewMap(DX, DY: Integer; var Obj: TOver23);
procedure Proc23_1D21(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
procedure SyncOverviewScrollThumbs(var Obj: TOver23);
procedure InitializeOverviewVerticalScroll(A0, A1, A2: Word; var Obj: TOver23);
procedure SetOverviewVerticalThumb(Value: Word; var Obj: TOver23);
function GetOverviewVerticalThumbY(var Obj: TOver23): LongInt;
function OverviewVerticalThumbYToScrollValue(A1: LongInt; var Obj: TOver23): LongInt;
procedure DrawOverviewVerticalThumb(var Obj: TOver23);
procedure EraseOverviewVerticalThumb(var Obj: TOver23);
procedure StepOverviewVerticalScroll(A0: Integer; var Obj: TOver23);
procedure Proc23_216E(A, B: Word; R: POuter);
procedure StartOverviewVerticalScroll(A0: Integer; A1: Pointer);
procedure StopOverviewVerticalScroll(A0: Pointer);
procedure Proc23_24A1(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
procedure InitializeOverviewHorizontalScroll(A0, A1, A2: Integer; var Obj: TOver23);
procedure SetOverviewHorizontalThumb(Value: Integer; var Obj: TOver23);
function GetOverviewHorizontalThumbX(var Obj: TOver23): LongInt;
function OverviewHorizontalThumbXToScrollValue(Value: LongInt; var Obj: TOver23): LongInt;
procedure DrawOverviewHorizontalThumb(var Obj: TOver23);
procedure EraseOverviewHorizontalThumb(var Obj: TOver23);
procedure StepOverviewHorizontalScroll(A0: Integer; var Obj: TOver23);
procedure Proc23_28E5(A, B: Word; R: POuter2);
procedure StartOverviewHorizontalScroll(Direction: Integer; UnusedWindow: Pointer);
procedure StopOverviewHorizontalScroll(A0: Pointer);
procedure Proc23_2E99(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
procedure SelectOverviewLayer(A0: ShortInt; var A1: TOver23);
procedure RestoreOverviewControlBitmap(var A0; A1: ShortInt; var A2; var A3: TOver23);
procedure SetOverviewImageBounds(Image: TImage; Mode: ShortInt; var Obj: TOver23);
procedure CopyOverviewImageBackground(var Image; Mode: ShortInt; var Bitmap; var Obj: TOver23);
procedure LayoutOverviewControls(var Obj: TOver23);
procedure ResizeOverviewForLayout(var Obj: TOver23);
procedure DrawOverviewCloseCaption(var Obj: TOver23);
procedure CloseOverviewWindow(var Obj: TOver23);
procedure ResetOverviewToLargeLayout(var Obj: TOver23);
procedure ActivateOverviewWindow(var Window: TOver23);
procedure LoadOverviewCaptionsAndBounds(var Obj: TOver23);
procedure InitializeOverviewWindow(var A0: TOver23);
function Far535A(A0: Byte; A1: Pointer): TThing23;
procedure Far15CD(A0, A1: Pointer);
procedure Far164C(A0: string);
function Far182(A0: Word): Pointer;
procedure Far179D(A0: Word; A1: Pointer);
procedure Far177B(A0: Word; A1: Pointer);
procedure Far56E1(A0: Pointer);
procedure ReleaseOverviewWindowAssets(var Obj: TOver23);
procedure WriteOverviewWindowState(var Stream: File; var Window: TOver23);
procedure ReadOverviewWindowState(var Stream: File; var Window: TOver23);
procedure Far335B(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
procedure Far354B(A0, A1, A2, A3, A4, A5, A6, A7, A8: Word);
function Far1517(A0, A1, A2, A3, A4, A5: Word): Byte;
procedure Far17BF(A0: Word; A1: Pointer);


type
  TUebersichtsmap2 = class(TForm)
    Ueberschriftbild: TImage;
    Umschaltbild: TImage;
    NSScrollbild: TImage;
    Menubild: TImage;
    MapBild: TImage;
    NSScrolltimer: TTimer;
    WOScrolltimer: TTimer;
  private
    State: TOverState23;
  published
    procedure MapBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MapBildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MapBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrolltimerTimer(Sender: TObject);
    procedure WOScrolltimerTimer(Sender: TObject);
    procedure UmschaltbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UmschaltbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenubildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenubildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MenubildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

uses WinProcs, DATEN, SCHIRM, ENDE, GFX, SOUND, MAP, SEG24;

function Const38(P: Pointer): Word;
var
  R: Word;
begin
  R := $38;
  Const38 := R;
end;

function Const3A(P: Pointer): Word;
var
  R: Word;
begin
  R := $3A;
  Const3A := R;
end;

function Const3C(P: Pointer): Word;
var
  R: Word;
begin
  R := $3C;
  Const3C := R;
end;

function Far535A(A0: Byte; A1: Pointer): TThing23;
begin
end;

procedure Far15CD(A0, A1: Pointer);
begin
end;

procedure Far164C(A0: string);
begin
end;

function Far182(A0: Word): Pointer;
begin
end;

procedure Far179D(A0: Word; A1: Pointer);
begin
end;

procedure Far177B(A0: Word; A1: Pointer);
begin
end;

procedure Far56E1(A0: Pointer);
begin
end;

procedure TThing23.Slot0;
begin
end;

procedure TThing23.Slot1;
begin
end;

procedure TThing23.Slot2;
begin
end;

procedure TThing23.Slot3;
begin
end;

procedure TThing23.Slot4;
begin
end;

procedure TThing23.Slot5;
begin
end;

procedure TThing23.Slot6;
begin
end;

procedure TThing23.Slot7;
begin
end;

procedure TThing23.Slot8;
begin
end;

procedure TThing23.Slot9;
begin
end;

procedure TThing23.Slot10;
begin
end;

procedure TThing23.Slot11;
begin
end;

procedure TThing23.Slot12;
begin
end;

procedure Far335B(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9: Word);
begin
end;

procedure Far354B(A0, A1, A2, A3, A4, A5, A6, A7, A8: Word);
begin
end;

function Far1517(A0, A1, A2, A3, A4, A5: Word): Byte;
begin
  Far1517 := 0;
end;

procedure Far17BF(A0: Word; A1: Pointer);
begin
end;

{ ADDRESS: MAIN 0x001702e9 }
function HitTestOverviewControl(A0, A1: Word; A2: ShortInt; var A3: TOver23): Byte;
begin
  HitTestOverviewControl := Byte(GFX.PointWithinBounds(A0, A1,
    A3.F20E^[A3.F213, A2].W0,
    A3.F20E^[A3.F213, A2].W1,
    A3.F20E^[A3.F213, A2].W2,
    A3.F20E^[A3.F213, A2].W3));
end;

{ ADDRESS: MAIN 0x0017038d }
procedure OverviewPixelsToMapCell;
var Half: Integer;
begin
  Half := (X + Integer(Obj.F1B0)) div 2;
  MapX := ((Y + Integer(Obj.F1B2) - Half + 250 + 1000) div 2) - 500;
  DY := (Y + Integer(Obj.F1B2) - Half + 250) mod 2;
  MapY := ((Y + Integer(Obj.F1B2) + Half - 250 + 1000) div 2) - 500;
  DX := (X + Integer(Obj.F1B0)) mod 2;
end;

{ ADDRESS: MAIN 0x00170422 }
function ProjectOverviewPixelX(A0, A1: Word; A2: Pointer): Word;
begin
  ProjectOverviewPixelX := ((A0 - A1 + 250) * 2) - POver23(A2)^.F1B0;
end;

{ ADDRESS: MAIN 0x00170443 }
function ProjectOverviewPixelY(A0, A1: Word; A2: Pointer): Word;
begin
  ProjectOverviewPixelY := (A0 + A1) - POver23(A2)^.F1B2;
end;

{ ADDRESS: MAIN 0x0017045f }
function GetOwnershipReliefAtlasX;
begin
  if (TerrainBaseKindMap^[A0, A1] = 1) and (StructureTileKindMap^[A0, A1] in Set1358) then
    GetOwnershipReliefAtlasX := $32
  else
    GetOwnershipReliefAtlasX := $30;
end;

{ ADDRESS: MAIN 0x001704b1 }
function GetOwnershipReliefAtlasY;
var
  Bytes73: array[-3..8] of Byte absolute Pair0070;
begin
  if ((TerrainBaseKindMap^[A0, A1] >= $0A) and (TerrainBaseKindMap^[A0, A1] <= $3A)) or
     ((TerrainBaseKindMap^[A0, A1] >= $5F) and (TerrainBaseKindMap^[A0, A1] <= $64)) then
    GetOwnershipReliefAtlasY := $18
  else if (TerrainBaseKindMap^[A0, A1] > $3A) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
    GetOwnershipReliefAtlasY := $1A
  else if not (StructureTileKindMap^[A0, A1] in Set1358) then
    GetOwnershipReliefAtlasY := (Bytes73[TileOwnerIdMap^[A0, A1]] - 1) * 2
  else
    if TerrainBaseKindMap^[A0, A1] = 1 then
      GetOwnershipReliefAtlasY := MinInt32((Integer(TerrainHeightMap^[A0, A1]) - 3) * 2, $24)
    else
      GetOwnershipReliefAtlasY := TerrainHeightMap^[A0, A1] * 2 + $1A;
end;

{ ADDRESS: MAIN 0x001705f8 }
function GetOwnershipSlopeAtlasX;
begin
  if StructureTileKindMap^[A0, A1] in Set1358 then
  begin
    if TerrainBaseKindMap^[A0, A1] = 1 then
      GetOwnershipSlopeAtlasX := $36
    else if (TerrainBaseKindMap^[A0, A1] = 0) or (TerrainBaseKindMap^[A0, A1] = 4) then
      GetOwnershipSlopeAtlasX := $34
    else
      GetOwnershipSlopeAtlasX := $30;
  end
  else
    GetOwnershipSlopeAtlasX := $30;
end;

{ ADDRESS: MAIN 0x00170684 }
function GetOwnershipSlopeAtlasY;
var
  Bytes73: array[-3..8] of Byte absolute Pair0070;
begin
  if ((TerrainBaseKindMap^[A0, A1] >= $0A) and (TerrainBaseKindMap^[A0, A1] <= $3A)) or
     ((TerrainBaseKindMap^[A0, A1] >= $5F) and (TerrainBaseKindMap^[A0, A1] <= $64)) then
    GetOwnershipSlopeAtlasY := $18
  else if (TerrainBaseKindMap^[A0, A1] > $3A) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
    GetOwnershipSlopeAtlasY := $1A
  else if not (StructureTileKindMap^[A0, A1] in Set1358) then
    GetOwnershipSlopeAtlasY := (Bytes73[TileOwnerIdMap^[A0, A1]] - 1) * 2
  else
    GetOwnershipSlopeAtlasY := TerrainSlopeKindMap^[A0, A1] * 2;
end;

{ ADDRESS: MAIN 0x00170786 }
function GetTerrainReliefAtlasX;
begin
  if (TerrainBaseKindMap^[A0, A1] = 1) or
     ((TerrainBaseKindMap^[A0, A1] >= $19) and (TerrainBaseKindMap^[A0, A1] <= $27)) then
    GetTerrainReliefAtlasX := $32
  else
    GetTerrainReliefAtlasX := $30;
end;

{ ADDRESS: MAIN 0x001707df }
function GetTerrainReliefAtlasY;
begin
  if (TerrainBaseKindMap^[A0, A1] >= $37) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
    GetTerrainReliefAtlasY := $1A
  else if (TerrainBaseKindMap^[A0, A1] = 1) or
          ((TerrainBaseKindMap^[A0, A1] >= $19) and (TerrainBaseKindMap^[A0, A1] <= $27)) then
    GetTerrainReliefAtlasY := MinInt32((Integer(TerrainHeightMap^[A0, A1]) - 3) * 2, $24)
  else
    GetTerrainReliefAtlasY := TerrainHeightMap^[A0, A1] * 2 + $1A;
end;

{ ADDRESS: MAIN 0x001708a8 }
function GetTerrainSlopeAtlasX;
begin
  if (TerrainBaseKindMap^[A0, A1] >= $37) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
    GetTerrainSlopeAtlasX := $30
  else if (TerrainBaseKindMap^[A0, A1] = 1) or
          ((TerrainBaseKindMap^[A0, A1] >= $19) and (TerrainBaseKindMap^[A0, A1] <= $27)) then
    GetTerrainSlopeAtlasX := $36
  else
    GetTerrainSlopeAtlasX := $34;
end;

{ ADDRESS: MAIN 0x00170934 }
function GetTerrainSlopeAtlasY;
begin
  if (TerrainBaseKindMap^[A0, A1] >= $37) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
    GetTerrainSlopeAtlasY := $1A
  else
    GetTerrainSlopeAtlasY := TerrainSlopeKindMap^[A0, A1] * 2;
end;

{ ADDRESS: MAIN 0x0017098c }
function GetStructureReliefAtlasX;
begin
  if not (StructureTileKindMap^[A0, A1] in Set1378) then
    GetStructureReliefAtlasX := $38
  else if (TerrainBaseKindMap^[A0, A1] = 1) and (StructureTileKindMap^[A0, A1] in Set1358) then
    GetStructureReliefAtlasX := $32
  else
    GetStructureReliefAtlasX := $30;
end;

{ ADDRESS: MAIN 0x00170a0a }
function GetStructureReliefAtlasY(A0, A1: Word): Word;
begin
  if ((TerrainBaseKindMap^[A0, A1] >= $0A) and (TerrainBaseKindMap^[A0, A1] <= $3A)) or
     ((TerrainBaseKindMap^[A0, A1] >= $5F) and (TerrainBaseKindMap^[A0, A1] <= $64)) then
  begin
    GetStructureReliefAtlasY := $18;
    Exit;
  end;
  if (TerrainBaseKindMap^[A0, A1] > $3A) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
  begin
    GetStructureReliefAtlasY := $1A;
    Exit;
  end;
  if not (StructureTileKindMap^[A0, A1] in Set1358) then
  GetStructureReliefAtlasY := (PArr7372N(G7372)^[StructureTileKindMap^[A0, A1]].W0A shl 1) + 2
  else if TerrainBaseKindMap^[A0, A1] = 1 then
    GetStructureReliefAtlasY := MinInt32((TerrainHeightMap^[A0, A1] - 3) * 2, $24)
  else
    GetStructureReliefAtlasY := TerrainHeightMap^[A0, A1] * 2 + $1A;
end;

{ ADDRESS: MAIN 0x00170b57 }
function GetStructureSlopeAtlasX;
begin
  if not (StructureTileKindMap^[A0, A1] in Set1378) then
    GetStructureSlopeAtlasX := $38
  else if StructureTileKindMap^[A0, A1] in Set1358 then
  begin
    if TerrainBaseKindMap^[A0, A1] = 1 then
      GetStructureSlopeAtlasX := $36
    else if (TerrainBaseKindMap^[A0, A1] = 0) or (TerrainBaseKindMap^[A0, A1] = 4) then
      GetStructureSlopeAtlasX := $34
    else
      GetStructureSlopeAtlasX := $30;
  end
  else
    GetStructureSlopeAtlasX := $30;
end;

{ ADDRESS: MAIN 0x00170c10 }
function GetStructureSlopeAtlasY(A0, A1: Word): Word;
begin
  if ((TerrainBaseKindMap^[A0, A1] >= $0A) and (TerrainBaseKindMap^[A0, A1] <= $3A)) or
     ((TerrainBaseKindMap^[A0, A1] >= $5F) and (TerrainBaseKindMap^[A0, A1] <= $64)) then
  begin
    GetStructureSlopeAtlasY := $18;
    Exit;
  end;
  if (TerrainBaseKindMap^[A0, A1] > $3A) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
  begin
    GetStructureSlopeAtlasY := $1A;
    Exit;
  end;
  if not (StructureTileKindMap^[A0, A1] in Set1358) then
  GetStructureSlopeAtlasY := (PArr7372N(G7372)^[StructureTileKindMap^[A0, A1]].W0A shl 1) + 2
  else
    GetStructureSlopeAtlasY := TerrainSlopeKindMap^[A0, A1] * 2;
end;

{ ADDRESS: MAIN 0x00170d18 }
function GetCoarseValuesAtlasX;
begin
  GetCoarseValuesAtlasX := $3A;
end;

{ ADDRESS: MAIN 0x00170d28 }
function GetCoarseValuesAtlasY;
begin
  GetCoarseValuesAtlasY := $24 - (Integer(GFX.GetCoarseMapValue(Integer(A0), Integer(A1))) * $24) div $FF;
end;

{ ADDRESS: MAIN 0x00170d53 }
function GetTileRatingAtlasX;
begin
  GetTileRatingAtlasX := $3C;
end;

{ ADDRESS: MAIN 0x00170d63 }
function GetTileRatingAtlasY;
begin
  if StructureTileKindMap^[A0, A1] in Set1378 then
    GetTileRatingAtlasY := $24
  else
    GetTileRatingAtlasY := $20 - (Integer(TileRatingMap^[A0, A1]) shl 5) div 100;
end;

{ ADDRESS: MAIN 0x00170dc2 }
function GetStructureClassesAtlasX;
begin
  GetStructureClassesAtlasX := $38;
end;

{ ADDRESS: MAIN 0x00170dd2 }
function GetStructureClassesAtlasY(A0, A1: Word): Word;
begin
  if StructureTileKindMap^[A0, A1] = $0C then
  begin
    GetStructureClassesAtlasY := $1E;
    Exit;
  end;
  if not (StructureTileKindMap^[A0, A1] in Set1378) then
  begin
    if PArr7372N(G7372)^[StructureTileKindMap^[A0, A1]].W0A = 6 then
      GetStructureClassesAtlasY := $20
    else
      GetStructureClassesAtlasY := $22;
  end
  else
  begin
    if ((TerrainBaseKindMap^[A0, A1] >= $0A) and (TerrainBaseKindMap^[A0, A1] <= $3A)) or
       ((TerrainBaseKindMap^[A0, A1] >= $5F) and (TerrainBaseKindMap^[A0, A1] <= $64)) then
    begin
      GetStructureClassesAtlasY := $22;
      Exit;
    end;
    if (TerrainBaseKindMap^[A0, A1] >= $37) and (TerrainBaseKindMap^[A0, A1] <= $5E) then
      GetStructureClassesAtlasY := $20
    else
      GetStructureClassesAtlasY := $24;
  end;
end;

{ ADDRESS: MAIN 0x00170eeb }
procedure BlitOverviewTiles;
var
  Col, Row: Integer;
  Spare: array[0..3] of Integer;
  MapX, MapY, DY, DX: Integer;
  Dest, Src: Word;
begin
  Dest := TImage(Obj.F18C).Canvas.Handle;
  Src := TBitmap(Obj.F1D2).Canvas.Handle;
  for Row := 0 to (Integer(A3) - Integer(A1)) div $26 - 1 do
    for Col := 0 to (Integer(A2) - Integer(A0)) div $30 - 1 do
      WinProcs.BitBlt(Dest, Col * $30 + Integer(A0), Row * $26 + Integer(A1),
        $30, $26, Src, 0, 0, $00CC0020);
  for Row := 0 to (Integer(A3) - Integer(A1)) div $26 - 1 do
    WinProcs.BitBlt(Dest,
      ((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0),
      Row * $26 + Integer(A1),
      Integer(A2) - (((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0)),
      $26, Src, 0, 0, $00CC0020);
  for Col := 0 to (Integer(A2) - Integer(A0)) div $30 - 1 do
    WinProcs.BitBlt(Dest, Col * $30 + Integer(A0),
      ((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1),
      $30, Integer(A3) - (((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1)),
      Src, 0, 0, $00CC0020);
  WinProcs.BitBlt(Dest,
    ((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0),
    ((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1),
    Integer(A2) - (((Integer(A2) - Integer(A0)) div $30) * $30 + Integer(A0)),
    Integer(A3) - (((Integer(A3) - Integer(A1)) div $26) * $26 + Integer(A1)),
    Src, 0, 0, $00CC0020);
  Row := Integer(A1) - 2;
  while Row <= Integer(A3) + 2 do
  begin
    Col := Integer(A0) - 1;
    while Col <= Integer(A2) + 1 do
    begin
      OverviewPixelsToMapCell(Col, Row, MapY, MapX, DX, DY, Obj);
      if GFX.IsValidPackedMapPoint(MAP.PLong22(@MapY)^) then
        if MAP.TerrainBaseKindMap^[MapY, MapX] <> 2 then
          WinProcs.BitBlt(Dest, Col - DX, Row - DY - 2,
            2, 2, Src, C0(MapY, MapX), C1(MapY, MapX), $00CC0020);
      Col := Col + 2;
    end;
    Row := Row + 2;
  end;
end;

{ ADDRESS: MAIN 0x001711b4 }
procedure DrawOverviewOwnershipRelief;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetOwnershipReliefAtlasX, GetOwnershipReliefAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x001711e1 }
procedure DrawOverviewStructureRelief;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetStructureReliefAtlasX, GetStructureReliefAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x0017120e }
procedure DrawOverviewCoarseValues;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetCoarseValuesAtlasX, GetCoarseValuesAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x0017123b }
procedure DrawOverviewStructureClasses;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetStructureClassesAtlasX, GetStructureClassesAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x00171268 }
procedure DrawOverviewTileRatings;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetTileRatingAtlasX, GetTileRatingAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x00171295 }
procedure DrawOverviewTerrainRelief;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetTerrainReliefAtlasX, GetTerrainReliefAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x001712c2 }
procedure DrawOverviewStructureSlopes;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetStructureSlopeAtlasX, GetStructureSlopeAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x001712ef }
procedure DrawOverviewOwnershipSlopes;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetOwnershipSlopeAtlasX, GetOwnershipSlopeAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x0017131c }
procedure DrawOverviewTerrainSlopes;
begin
  BlitOverviewTiles(A0, A1, A2, A3, GetTerrainSlopeAtlasX, GetTerrainSlopeAtlasY, POver23(A4)^);
end;

{ ADDRESS: MAIN 0x00171349 }
procedure DrawOverviewViewportOutline;
var
  Src, Dest: Word;
  View: TGeometry23 absolute UBERMENU.Data3C00;
begin
  Dest := TImage(Obj.F18C).Canvas.Handle;
  Src := TBitmap(Obj.F1D6).Canvas.Handle;
  WinProcs.BitBlt(Dest,
    (PRec6532(MainScreenFormPtr)^.W408 * 2 - 1) - Integer(Obj.F1B0) - View.Rows[ShortInt(Pred7c), 6],
    PRec6532(MainScreenFormPtr)^.W40A - Integer(Obj.F1B2) - View.Rows[ShortInt(Pred7c), 7],
    View.Rows[ShortInt(Pred7c), 0], View.Rows[ShortInt(Pred7c), 1], Src,
    View.Rows[ShortInt(Pred7c), 2], View.Rows[ShortInt(Pred7c), 3], $008800C6);
  WinProcs.BitBlt(Dest,
    (PRec6532(MainScreenFormPtr)^.W408 * 2 - 1) - Integer(Obj.F1B0) - View.Rows[ShortInt(Pred7c), 6],
    PRec6532(MainScreenFormPtr)^.W40A - Integer(Obj.F1B2) - View.Rows[ShortInt(Pred7c), 7],
    View.Rows[ShortInt(Pred7c), 0], View.Rows[ShortInt(Pred7c), 1], Src,
    View.Rows[ShortInt(Pred7c), 4], View.Rows[ShortInt(Pred7c), 5], $00660046);
end;

{ ADDRESS: MAIN 0x00171485 }
procedure EraseOverviewViewportOutline;
var
  X, Y: Integer;
  View: TGeometry23 absolute UBERMENU.Data3C00;
begin
  X := (PRec6532(MainScreenFormPtr)^.W408 * 2 - 1) - Integer(Obj.F1B0) - View.Rows[ShortInt(Pred7c), 6];
  Y := PRec6532(MainScreenFormPtr)^.W40A - Integer(Obj.F1B2) - View.Rows[ShortInt(Pred7c), 7];
  DrawOverviewPixels(X - 1, Y - 1,
    View.Rows[ShortInt(Pred7c), 0] + X, View.Rows[ShortInt(Pred7c), 1] + Y, Obj);
end;

{ ADDRESS: MAIN 0x00171504 }
procedure RefreshOverviewMapArea(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($3F, X1, Y1, X2, Y2, 0, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171534 }
procedure RefreshOverviewMode4Area(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($10, X1, Y1, X2, Y2, 0, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171564 }
procedure RefreshOverviewPlacementArea(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($1F, X1, Y1, X2, Y2, 1, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171594 }
procedure RefreshOverviewRemovalArea(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($1F, X1, Y1, X2, Y2, 1, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x001715c4 }
procedure RefreshOverviewMode2Area(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(4, X1, Y1, X2, Y2, 1, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x001715f4 }
procedure RefreshOverviewRouteArea(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($1F, X1, Y1, X2, Y2, 1, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171624 }
procedure RefreshOverviewChangedArea(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($1F, X1, Y1, X2, Y2, 1, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171654 }
procedure RefreshOverviewModes1To4Area(X1, Y1, X2, Y2: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect($1E, X1, Y1, X2, Y2, 1, @POver23(Window)^);
  TControl(POver23(Window)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171684 }
procedure RedrawOverviewMapCellRect(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; A6: Pointer);
begin
  RedrawOverviewPixelRect(A0,
    ProjectOverviewPixelX(A1, A2, @POver23(A6)^) - (A4 - A2) * 2,
    ProjectOverviewPixelY(A1, A2, @POver23(A6)^),
    (A4 - A2) * 2 + ProjectOverviewPixelX(A3, A4, @POver23(A6)^),
    ProjectOverviewPixelY(A3, A4, @POver23(A6)^) + 1,
    A5, POver23(A6)^);
end;

{ ADDRESS: MAIN 0x001716fa }
procedure DrawOverviewPixels;
begin
  DrawOverviewPixelsForActiveLayer([0..5], A0, A1, A2, A3, 0, Obj);
end;

{ ADDRESS: MAIN 0x0017171b }
procedure DrawOverviewExposedPixels;
begin
  RedrawOverviewPixelsWithOutline([0..5], A0, A1, A2, A3, 0, 0, Obj);
end;

{ ADDRESS: MAIN 0x0017173e }
procedure RedrawOverviewPixelRect(A0: Byte; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
begin
  RedrawOverviewPixelsWithOutline(TSet7(A0), A1, A2, A3, A4, A5, 1, A6);
end;

{ ADDRESS: MAIN 0x00171765 }
procedure RedrawOverviewPixelsWithOutline;
begin
  if A7.F199 in A0 then
  begin
    if A6 <> 0 then
      EraseOverviewViewportOutline(A7);
    DrawOverviewPixelsForActiveLayer(A0, A1, A2, A3, A4, A5, A7);
    DrawOverviewViewportOutline(A7);
  end;
end;

{ ADDRESS: MAIN 0x001717cf }
procedure DrawOverviewPixelsForActiveLayer(A0: TSet7; A1, A2, A3, A4: Word; A5: Byte; var A6: TOver23);
begin
  if A6.F199 in A0 then
    if A6.F19F = 1 then
    begin
      case A6.F199 of
        0: DrawOverviewOwnershipRelief(A1, A2, A3, A4, @A6);
        1: DrawOverviewStructureRelief(A1, A2, A3, A4, @A6);
        2: if A5 <> 0 then DrawOverviewCoarseValues(A1 - G64BF, A2 - G64BF, G64BF + A3, G64BF + A4, @A6)
           else DrawOverviewCoarseValues(A1, A2, A3, A4, @A6);
        3: if A5 <> 0 then DrawOverviewStructureClasses(A1 - Byte(G64C0), A2 - Byte(G64C0), Byte(G64C0) + A3,
  Byte(G64C0) + A4, @A6)
           else DrawOverviewStructureClasses(A1, A2, A3, A4, @A6);
        4: DrawOverviewTileRatings(A1, A2, A3, A4, @A6);
        5: DrawOverviewTerrainRelief(A1, A2, A3, A4, @A6);
      end;
    end
    else
    begin
      case A6.F199 of
        0: DrawOverviewOwnershipSlopes(A1, A2, A3, A4, @A6);
        1: DrawOverviewStructureSlopes(A1, A2, A3, A4, @A6);
        2: if A5 <> 0 then DrawOverviewCoarseValues(A1 - G64BF, A2 - G64BF, G64BF + A3, G64BF + A4, @A6)
           else DrawOverviewCoarseValues(A1, A2, A3, A4, @A6);
        3: if A5 <> 0 then DrawOverviewStructureClasses(A1 - Byte(G64C0), A2 - Byte(G64C0), Byte(G64C0) + A3,
  Byte(G64C0) + A4, @A6)
           else DrawOverviewStructureClasses(A1, A2, A3, A4, @A6);
        4: DrawOverviewTileRatings(A1, A2, A3, A4, @A6);
        5: DrawOverviewTerrainSlopes(A1, A2, A3, A4, @A6);
      end;
    end;
end;

{ ADDRESS: MAIN 0x00171a49 }
procedure RedrawWholeOverview(var Obj: TOver23);
begin
  RedrawOverviewPixelsWithOutline([$0..$5], 0, 0, Obj.F19B, Obj.F19D,
              0, 0, Obj);
end;

{ ADDRESS: MAIN 0x00171a6e }
procedure PanOverviewMap;
var Dest: Word;
begin
  Dest := TImage(Obj.F18C).Canvas.Handle;
  if Integer(Obj.F1B0) + DX > Obj.F1C6 then
    DX := Obj.F1C6 - Integer(Obj.F1B0)
  else if Integer(Obj.F1B0) + DX < Obj.F1C8 then
    DX := Obj.F1C8 - Integer(Obj.F1B0);
  if Integer(Obj.F1B2) + DY > Obj.F1C0 then
    DY := Obj.F1C0 - Integer(Obj.F1B2)
  else if Integer(Obj.F1B2) + DY < Obj.F1C2 then
    DY := Obj.F1C2 - Integer(Obj.F1B2);
  WinProcs.BitBlt(Dest, Word(ClampNonNegative(-DX)), Word(ClampNonNegative(-DY)),
    Obj.F19B - Abs(DX), Obj.F19D - Abs(DY), Dest,
    Word(ClampNonNegative(DX)), Word(ClampNonNegative(DY)), $00CC0020);
  Obj.F1B0 := Integer(Obj.F1B0) + DX;
  Obj.F1B2 := Integer(Obj.F1B2) + DY;
  if DX > 0 then
    DrawOverviewExposedPixels(Obj.F19B - DX, 0, Obj.F19B, Obj.F19D, Obj);
  if DX < 0 then
    DrawOverviewExposedPixels(0, 0, -DX, Obj.F19D, Obj);
  if DY > 0 then
    DrawOverviewExposedPixels(Word(ClampNonNegative(-DX)), Obj.F19D - DY,
      Word(LongInt(Obj.F19B) - ClampNonNegative(DX)), Obj.F19D, Obj);
  if DY < 0 then
    DrawOverviewExposedPixels(Word(ClampNonNegative(-DX)), 0,
      Word(LongInt(Obj.F19B) - ClampNonNegative(DX)), -DY, Obj);
  TImage(Obj.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x00171c74 }
procedure TUebersichtsmap2.UmschaltbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Src, Dest: Word;
begin
  if Button = mbLeft then begin
    if State.F19F = 1 then
      Src := Graphics.TBitmap(Pointer(State.F1F6)).Canvas.Handle
    else
      Src := Graphics.TBitmap(Pointer(State.F1F2)).Canvas.Handle;
    Dest := Umschaltbild.Canvas.Handle;
    State.F19A := 4;
    WinProcs.BitBlt(Dest, 0, 0, $10, $10, Src, 0, 0, $00CC0020);
    Umschaltbild.Refresh;
    PlaySoundEffect(8);
  end;
end;

procedure Proc23_1D21(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
var
  SourceHandle, DestinationHandle: Word;
begin
  if A2 = 0 then
  begin
    if A6^.F19A = 4 then
      if Far1517(A4, A5, 0, 0, $10, $10) <> 0 then
      begin
        if A6^.F19F = 1 then A6^.F19F := 0 else A6^.F19F := 1;
        RedrawWholeOverview(A6^);
        TControl(A6^.F18C).Refresh;
      end;
    if A6^.F19F = 1 then
      SourceHandle := TBitmap(A6^.F1EE).Canvas.Handle
    else
      SourceHandle := TBitmap(A6^.F1EA).Canvas.Handle;
    DestinationHandle := TImage(A6^.F180).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle, 0, 0, $10, $10, SourceHandle, 0, 0, $00CC0020);
    TControl(A6^.F180).Refresh;
    PlaySoundEffect($A);
    A6^.F19A := 0;
  end;
end;

{ ADDRESS: MAIN 0x00171d21 }
procedure TUebersichtsmap2.UmschaltbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Src, Dest: Word;
begin
  if Button = mbLeft then begin
    if State.F19A = 4 then
      if GFX.PointWithinBounds(X, Y, 0, 0, $10, $10) then begin
        if State.F19F = 1 then State.F19F := 0 else State.F19F := 1;
        RedrawWholeOverview(POver23(Self)^);
        MapBild.Refresh;
      end;
    if State.F19F = 1 then
      Src := Graphics.TBitmap(Pointer(State.F1EE)).Canvas.Handle
    else
      Src := Graphics.TBitmap(Pointer(State.F1EA)).Canvas.Handle;
    Dest := Umschaltbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, $10, $10, Src, 0, 0, $00CC0020);
    Umschaltbild.Refresh;
    PlaySoundEffect($A);
    State.F19A := 0;
  end;
end;

{ ADDRESS: MAIN 0x00171e25 }
procedure SyncOverviewScrollThumbs;
begin
  SetOverviewVerticalThumb(Obj.F1B2, Obj);
  SetOverviewHorizontalThumb(Obj.F1B0, Obj);
end;

{ ADDRESS: MAIN 0x00171e4a }
procedure InitializeOverviewVerticalScroll;
begin
  Obj.F1C2 := A0;
  Obj.F1C0 := A1;
  Obj.F1C4 := A2;
  DrawOverviewVerticalThumb(Obj);
end;

{ ADDRESS: MAIN 0x00171e73 }
procedure SetOverviewVerticalThumb;
begin
  EraseOverviewVerticalThumb(Obj);
  Obj.F1C4 := Value;
  DrawOverviewVerticalThumb(Obj);
end;

{ ADDRESS: MAIN 0x00171e96 }
function GetOverviewVerticalThumbY(var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, Q: LongInt;
begin
  L1 := Obj.F1C2;
  L2 := Obj.F1C0;
  L3 := Obj.F1C4;
  L4 := 16;
  L5 := TImage(Obj.F184).Height - 16 - 19;
  Q := ((L3 - L1) * (L5 - L4) + (L2 - L1) * L4) div (L2 - L1);
  GetOverviewVerticalThumbY := Q;
end;

{ ADDRESS: MAIN 0x00171f52 }
function OverviewVerticalThumbYToScrollValue(A1: LongInt; var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, P: LongInt;
begin
  L1 := Obj.F1C2;
  L2 := Obj.F1C0;
  P := A1;
  L4 := 16;
  L5 := TImage(Obj.F184).Height - 16 - 19;
  L3 := ((P - L4) * (L2 - L1) + (L5 - L4) * L1) div (L5 - L4);
  OverviewVerticalThumbYToScrollValue := L3;
end;

{ ADDRESS: MAIN 0x0017200e }
procedure DrawOverviewVerticalThumb;
var Src, Dest: Word;
begin
  Src := TBitmap(PPtr23(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(Obj.F184).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Word(GetOverviewVerticalThumbY(Obj)), $10, $13, Src, 0, $10, $008800C6);
  WinProcs.BitBlt(Dest, 0, Word(GetOverviewVerticalThumbY(Obj)), $10, $13, Src, $10, $10, $00660046);
  TImage(Obj.F184).Refresh;
end;

{ ADDRESS: MAIN 0x001720a5 }
procedure EraseOverviewVerticalThumb;
begin
  if Obj.F213 = 0 then
    RestoreOverviewControlBitmap(Obj.F184, 7, Obj.F206, Obj)
  else
    RestoreOverviewControlBitmap(Obj.F184, 7, Obj.F20A, Obj);
end;

{ ADDRESS: MAIN 0x001720f2 }
procedure StepOverviewVerticalScroll;
var T: Integer;
begin
  T := Integer(Obj.F1C4) + A0;
  if T < Obj.F1C2 then
    T := Obj.F1C2
  else if T > Obj.F1C0 then
    T := Obj.F1C0;
  EraseOverviewVerticalThumb(Obj);
  Obj.F1C4 := T;
  DrawOverviewVerticalThumb(Obj);
  PanOverviewMap(0, Integer(Obj.F1C4) - Integer(Obj.F1B2), Obj);
end;

procedure Proc23_216E(A, B: Word; R: POuter);
begin
  case R^.Inner^.Sel of
    0: ;
    1: StepOverviewVerticalScroll(-5, POver23(R)^);
    2: StepOverviewVerticalScroll(-30, POver23(R)^);
    3: StepOverviewVerticalScroll(30, POver23(R)^);
    4: StepOverviewVerticalScroll(5, POver23(R)^);
  end;
end;

{ ADDRESS: MAIN 0x0017216e }
procedure TUebersichtsmap2.NSScrolltimerTimer(Sender: TObject);
begin
  case POuter(Self)^.Inner^.Sel of
    0: ;
    1: StepOverviewVerticalScroll(-5, POver23(Self)^);
    2: StepOverviewVerticalScroll(-30, POver23(Self)^);
    3: StepOverviewVerticalScroll(30, POver23(Self)^);
    4: StepOverviewVerticalScroll(5, POver23(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x001721c7 }
procedure StartOverviewVerticalScroll;
begin
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Tag := A0;
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Enabled := True;
  G0056 := 0;
end;

{ ADDRESS: MAIN 0x001721fa }
procedure StopOverviewVerticalScroll;
begin
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Tag := 0;
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Enabled := False;
  G0056 := 1;
end;

{ ADDRESS: MAIN 0x0017222b }
procedure TUebersichtsmap2.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var Src, Dest: Word;
begin
  if Y < 16 then
  begin
    Src := Graphics.TBitmap(PPtr23(@MAP.Pad5FE4[$3E])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
    State.F1A6 := 1;
    NSScrollbild.Refresh;
    SOUND.PlaySoundEffect(9);
    StepOverviewVerticalScroll(-5, POver23(Self)^);
    StartOverviewVerticalScroll(1, @POver23(Self)^);
  end
  else if NSScrollbild.Height - 16 <= Y then
  begin
    Src := Graphics.TBitmap(PPtr23(@MAP.Pad5FE4[$42])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, $00CC0020);
    State.F1A7 := 1;
    NSScrollbild.Refresh;
    SOUND.PlaySoundEffect(9);
    StepOverviewVerticalScroll(5, POver23(Self)^);
    StartOverviewVerticalScroll(4, @POver23(Self)^);
  end
  else if Y < GetOverviewVerticalThumbY(POver23(Self)^) then
  begin
    StepOverviewVerticalScroll(-30, POver23(Self)^);
    SOUND.PlaySoundEffect(9);
    StartOverviewVerticalScroll(2, @POver23(Self)^);
  end
  else if Y > GetOverviewVerticalThumbY(POver23(Self)^) + 15 then
  begin
    StepOverviewVerticalScroll(30, POver23(Self)^);
    SOUND.PlaySoundEffect(9);
    StartOverviewVerticalScroll(3, @POver23(Self)^);
  end
  else
  begin
    State.F1BE := Y - GetOverviewVerticalThumbY(POver23(Self)^);
    SOUND.PlaySoundEffect(9);
    State.F1A5 := 1;
  end;
end;

{ ADDRESS: MAIN 0x00172421 }
procedure TUebersichtsmap2.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  T: Integer;
begin
  if ssLeft in Shift then
    if State.F1A5 <> 0 then
    begin
      T := Y - Integer(State.F1BE);
      if T < 0 then
        T := 0
      else if NSScrollbild.Height - 14 < T then
        T := NSScrollbild.Height - 14;
      StepOverviewVerticalScroll(Integer(OverviewVerticalThumbYToScrollValue(T, POver23(Self)^) - Integer(State.F1B2)),
                  POver23(Self)^);
    end;
end;

procedure Proc23_24A1(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
var
  Pad4: LongInt;
begin
  if A6^.F1A7 <> 0 then
  begin
    if A6^.F213 = 0 then
      RestoreOverviewControlBitmap(A6^.F184, 8, A6^.F206, A6^)
    else
      RestoreOverviewControlBitmap(A6^.F184, 8, A6^.F20A, A6^);
    A6^.F1A7 := 0;
    TControl(A6^.F184).Refresh;
  end;
  if A6^.F1A6 <> 0 then
  begin
    if A6^.F213 = 0 then
      RestoreOverviewControlBitmap(A6^.F184, 6, A6^.F206, A6^)
    else
      RestoreOverviewControlBitmap(A6^.F184, 6, A6^.F20A, A6^);
    A6^.F1A6 := 0;
    TControl(A6^.F184).Refresh;
  end;
  A6^.F1A5 := 0;
  StopOverviewVerticalScroll(A6);
end;

{ ADDRESS: MAIN 0x001724a1 }
procedure TUebersichtsmap2.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  { Native unused four-byte frame. }
  Pad4: LongInt;
begin
  if State.F1A7 <> 0 then begin
    if State.F213 = 0 then
      RestoreOverviewControlBitmap(NSScrollbild, 8, State.F206, POver23(Self)^)
    else
      RestoreOverviewControlBitmap(NSScrollbild, 8, State.F20A, POver23(Self)^);
    State.F1A7 := 0;
    NSScrollbild.Refresh;
  end;
  if State.F1A6 <> 0 then begin
    if State.F213 = 0 then
      RestoreOverviewControlBitmap(NSScrollbild, 6, State.F206, POver23(Self)^)
    else
      RestoreOverviewControlBitmap(NSScrollbild, 6, State.F20A, POver23(Self)^);
    State.F1A6 := 0;
    NSScrollbild.Refresh;
  end;
  State.F1A5 := 0;
  StopOverviewVerticalScroll(@POver23(Self)^);
end;

{ ADDRESS: MAIN 0x0017257f }
procedure InitializeOverviewHorizontalScroll(A0, A1, A2: Integer; var Obj: TOver23);
begin
  Obj.F1C8 := A0;
  Obj.F1C6 := A1;
  Obj.F1CA := A2;
  DrawOverviewHorizontalThumb(Obj);
end;

{ ADDRESS: MAIN 0x001725a8 }
procedure SetOverviewHorizontalThumb(Value: Integer; var Obj: TOver23);
begin
  EraseOverviewHorizontalThumb(Obj);
  Obj.F1CA := Value;
  DrawOverviewHorizontalThumb(Obj);
end;

{ ADDRESS: MAIN 0x001725cb }
function GetOverviewHorizontalThumbX(var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, Q: LongInt;
begin
  L1 := Obj.F1C8;
  L2 := Obj.F1C6;
  L3 := Obj.F1CA;
  L4 := 16;
  L5 := Integer(Obj.F20E^[Obj.F213, 13].W2) - Integer(Obj.F20E^[Obj.F213, 13].W0) + 1;
  Q := ((L3 - L1) * (L5 - L4) + (L2 - L1) * L4) div (L2 - L1);
  GetOverviewHorizontalThumbX := Q;
end;

{ ADDRESS: MAIN 0x001726a8 }
function OverviewHorizontalThumbXToScrollValue(Value: LongInt; var Obj: TOver23): LongInt;
var
  L1, L2, L3, L4, L5, P: LongInt;
begin
  L1 := Obj.F1C8;
  L2 := Obj.F1C6;
  P := Value;
  L4 := 16;
  L5 := Integer(Obj.F20E^[Obj.F213, 13].W2) - Integer(Obj.F20E^[Obj.F213, 13].W0) + 1;
  L3 := ((P - L4) * (L2 - L1) + (L5 - L4) * L1) div (L5 - L4);
  OverviewHorizontalThumbXToScrollValue := L3;
end;

{ ADDRESS: MAIN 0x00172785 }
procedure DrawOverviewHorizontalThumb;
var Src, Dest: Word;
begin
  Src := TBitmap(PPtr23(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(Obj.F188).Canvas.Handle;
  WinProcs.BitBlt(Dest, Word(GetOverviewHorizontalThumbX(Obj)), 0, $14, $10, Src, 0, 0, $008800C6);
  WinProcs.BitBlt(Dest, Word(GetOverviewHorizontalThumbX(Obj)), 0, $14, $10, Src, $14, 0, $00660046);
  TImage(Obj.F188).Refresh;
end;

{ ADDRESS: MAIN 0x0017281c }
procedure EraseOverviewHorizontalThumb;
begin
  if Obj.F213 = 0 then
    RestoreOverviewControlBitmap(Obj.F188, $0D, Obj.F1FA, Obj)
  else
    RestoreOverviewControlBitmap(Obj.F188, $0D, Obj.F1FE, Obj);
end;

{ ADDRESS: MAIN 0x00172869 }
procedure StepOverviewHorizontalScroll;
var T: Integer;
begin
  T := Obj.F1CA + A0;
  if T < Obj.F1C8 then
    T := Obj.F1C8
  else if T > Obj.F1C6 then
    T := Obj.F1C6;
  EraseOverviewHorizontalThumb(Obj);
  Obj.F1CA := T;
  DrawOverviewHorizontalThumb(Obj);
  PanOverviewMap(Obj.F1CA - Integer(Obj.F1B0), 0, Obj);
end;

procedure Proc23_28E5(A, B: Word; R: POuter2);
begin
  case R^.Inner^.Sel of
    0: ;
    1: StepOverviewHorizontalScroll(-5, POver23(R)^);
    2: StepOverviewHorizontalScroll(-30, POver23(R)^);
    3: StepOverviewHorizontalScroll(30, POver23(R)^);
    4: StepOverviewHorizontalScroll(5, POver23(R)^);
  end;
end;

{ ADDRESS: MAIN 0x001728e5 }
procedure TUebersichtsmap2.WOScrolltimerTimer(Sender: TObject);
begin
  case POuter2(Self)^.Inner^.Sel of
    0: ;
    1: StepOverviewHorizontalScroll(-5, POver23(Self)^);
    2: StepOverviewHorizontalScroll(-30, POver23(Self)^);
    3: StepOverviewHorizontalScroll(30, POver23(Self)^);
    4: StepOverviewHorizontalScroll(5, POver23(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x0017293e }
procedure StartOverviewHorizontalScroll;
begin
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Tag := Direction;
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Enabled := True;
  G0056 := 0;
end;

{ ADDRESS: MAIN 0x00172971 }
procedure StopOverviewHorizontalScroll;
begin
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Tag := 0;
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Enabled := False;
  G0056 := 1;
end;

{ ADDRESS: MAIN 0x001729a2 }
procedure TUebersichtsmap2.MenubildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var SourceHandle, DestinationHandle: Word;
begin
  if Button <> mbLeft then Exit;
  if HitTestOverviewControl(X, Y, $0C, POver23(Self)^) <> 0 then
  begin
    SourceHandle := TBitmap(G602A).Canvas.Handle;
    DestinationHandle := TImage(POver23(Self)^.F188).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle, 0, 0, $10, $10, SourceHandle, 0, 0, $00CC0020);
    POver23(Self)^.F19A := $0C;
    TControl(POver23(Self)^.F188).Refresh;
    PlaySoundEffect(9);
    StepOverviewHorizontalScroll(-5, POver23(Self)^);
    StartOverviewHorizontalScroll(1, @POver23(Self)^);
  end
  else if HitTestOverviewControl(X, Y, $0E, POver23(Self)^) <> 0 then
  begin
    SourceHandle := TBitmap(G602E).Canvas.Handle;
    DestinationHandle := TImage(POver23(Self)^.F188).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle,
      POver23(Self)^.F20E^[POver23(Self)^.F213, 14].W0, 0, $10, $10, SourceHandle, 0, 0, $00CC0020);
    POver23(Self)^.F19A := $0E;
    TControl(POver23(Self)^.F188).Refresh;
    PlaySoundEffect(9);
    StepOverviewHorizontalScroll(5, POver23(Self)^);
    StartOverviewHorizontalScroll(4, @POver23(Self)^);
  end
  else if HitTestOverviewControl(X, Y, $0D, POver23(Self)^) <> 0 then
  begin
    if X < GetOverviewHorizontalThumbX(POver23(Self)^) then
    begin
      StepOverviewHorizontalScroll(-$1E, POver23(Self)^);
      PlaySoundEffect(9);
      StartOverviewHorizontalScroll(2, @POver23(Self)^);
    end
    else if X > GetOverviewHorizontalThumbX(POver23(Self)^) + 15 then
    begin
      StepOverviewHorizontalScroll($1E, POver23(Self)^);
      PlaySoundEffect(9);
      StartOverviewHorizontalScroll(3, @POver23(Self)^);
    end
    else
    begin
      POver23(Self)^.F1BC := X - GetOverviewHorizontalThumbX(POver23(Self)^);
      PlaySoundEffect(9);
      POver23(Self)^.F19A := $0D;
    end;
  end
  else if HitTestOverviewControl(X, Y, $10, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $10;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, $11, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $11;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, $12, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $12;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, $13, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $13;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, $14, POver23(Self)^) <> 0 then
  begin
    POver23(Self)^.F19A := $14;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, $15, POver23(Self)^) <> 0 then
  begin
    SourceHandle := TBitmap(POver23(Self)^.F202).Canvas.Handle;
    DestinationHandle := TImage(POver23(Self)^.F188).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W0,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W1,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W2 - POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W0,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W3 - POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W1 + 1,
            SourceHandle,
            POver23(Self)^.F20E^[POver23(Self)^.F213, 21].W0 - POver23(Self)^.F20E^[POver23(Self)^.F213, 16].W0,
            0, $00CC0020);
    DrawOverviewCloseCaption(POver23(Self)^);
    POver23(Self)^.F19A := $15;
    TControl(POver23(Self)^.F188).Refresh;
    PlaySoundEffect(8);
  end;
end;

{ ADDRESS: MAIN 0x00172e01 }
procedure TUebersichtsmap2.MenubildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  T, NewPos: Integer;
  { Native unused stack slot. }
  Pad6: Integer;
begin
  if ssLeft in Shift then
    if State.F19A = $0D then begin
      T := X - State.F1BC;
      if T < 0 then T := 0
      else if Integer(State.F20E^[State.F213, 13].W2) - $0E < T then
        T := Integer(State.F20E^[State.F213, 13].W2) - $0E;
      NewPos := Integer(OverviewHorizontalThumbXToScrollValue(T, POver23(Self)^));
      StepOverviewHorizontalScroll(NewPos - Integer(State.F1B0), POver23(Self)^);
    end;
end;

procedure Proc23_2E99(A0, A1, A2, A3, A4, A5: Word; A6: POver23);
var
  Pad4: LongInt;
begin
  if A6^.F19A = $C then
  begin
    if A6^.F213 = 0 then
      RestoreOverviewControlBitmap(A6^.F188, $C, A6^.F1FA, A6^)
    else
      RestoreOverviewControlBitmap(A6^.F188, $C, A6^.F1FE, A6^);
    TControl(A6^.F188).Refresh;
  end
  else if A6^.F19A = $E then
  begin
    if A6^.F213 = 0 then
      RestoreOverviewControlBitmap(A6^.F188, $E, A6^.F1FA, A6^)
    else
      RestoreOverviewControlBitmap(A6^.F188, $E, A6^.F1FE, A6^);
    TControl(A6^.F188).Refresh;
  end
  else if (A6^.F19A >= $10) and (A6^.F19A <= $14) then
  begin
    if HitTestOverviewControl(A4, A5, A6^.F19A, A6^) <> 0 then
      SelectOverviewLayer(A6^.F19A, A6^);
  end
  else if A6^.F19A = $15 then
  begin
    if A6^.F213 = 0 then
      RestoreOverviewControlBitmap(A6^.F188, $15, A6^.F1FA, A6^)
    else
      RestoreOverviewControlBitmap(A6^.F188, $15, A6^.F1FE, A6^);
    DrawOverviewCloseCaption(A6^);
    TControl(A6^.F188).Refresh;
    PlaySoundEffect($A);
    if HitTestOverviewControl(A4, A5, A6^.F19A, A6^) <> 0 then
      CloseOverviewWindow(A6^);
  end;
  A6^.F19A := 0;
  StopOverviewHorizontalScroll(A6);
end;

{ ADDRESS: MAIN 0x00172e99 }
procedure TUebersichtsmap2.MenubildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var FramePad: LongInt;
begin
  case State.F19A of
    12:
    begin
      if State.F213 = 0 then
        RestoreOverviewControlBitmap(Menubild, 12, State.F1FA, POver23(Self)^)
      else
        RestoreOverviewControlBitmap(Menubild, 12, State.F1FE, POver23(Self)^);
      Menubild.Refresh;
    end;
    14:
    begin
      if State.F213 = 0 then
        RestoreOverviewControlBitmap(Menubild, 14, State.F1FA, POver23(Self)^)
      else
        RestoreOverviewControlBitmap(Menubild, 14, State.F1FE, POver23(Self)^);
      Menubild.Refresh;
    end;
    16..20:
      if HitTestOverviewControl(X, Y, State.F19A, POver23(Self)^) <> 0 then
        SelectOverviewLayer(State.F19A, POver23(Self)^);
    21:
    begin
      if State.F213 = 0 then
        RestoreOverviewControlBitmap(Menubild, 21, State.F1FA, POver23(Self)^)
      else
        RestoreOverviewControlBitmap(Menubild, 21, State.F1FE, POver23(Self)^);
      DrawOverviewCloseCaption(POver23(Self)^);
      Menubild.Refresh;
      SOUND.PlaySoundEffect(10);
      if HitTestOverviewControl(X, Y, State.F19A, POver23(Self)^) <> 0 then
        CloseOverviewWindow(POver23(Self)^);
    end;
  end;
  State.F19A := 0;
  StopOverviewHorizontalScroll(@POver23(Self)^);
end;

{ ADDRESS: MAIN 0x0017303e }
procedure SelectOverviewLayer(A0: ShortInt; var A1: TOver23);
var
  TB, TA: Word;
begin
  if A0 <> $A then
  begin
    if A1.F198 = A0 then
    begin
      A1.F198 := $A;
      A1.F199 := 5;
    end
    else
    begin
      A1.F198 := A0;
      case A0 of
        $10: A1.F199 := 0;
        $11: A1.F199 := 1;
        $12: A1.F199 := 2;
        $13: A1.F199 := 3;
        $14: A1.F199 := 4;
      end;
    end;
  end;
  if A1.F213 = 0 then
    RestoreOverviewControlBitmap(A1.F188, $F, A1.F1FA, A1)
  else
    RestoreOverviewControlBitmap(A1.F188, $F, A1.F1FE, A1);
  if A1.F198 <> $A then
  begin
    TA := Graphics.TBitmap(A1.F202).Canvas.Handle;
    TB := TImage(A1.F188).Canvas.Handle;
    WinProcs.BitBlt(TB,
      A1.F20E^[A1.F213, A1.F198].W0,
      A1.F20E^[A1.F213, A1.F198].W1,
      $20, $20, TA,
      A1.F1A8^[A1.F198].W0,
      A1.F1A8^[A1.F198].W1,
      $00CC0020);
  end;
  TImage(A1.F188).Refresh;
  RedrawWholeOverview(A1);
  TImage(A1.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x001731f8 }
procedure RestoreOverviewControlBitmap;
var Dest, Src: Word;
begin
  Dest := TImage(PPtr23(@A0)^).Canvas.Handle;
  Src := TBitmap(PPtr23(@A2)^).Canvas.Handle;
  WinProcs.BitBlt(Dest,
    A3.F20E^[A3.F213, A1].W0,
    A3.F20E^[A3.F213, A1].W1,
    Integer(A3.F20E^[A3.F213, A1].W2) - Integer(A3.F20E^[A3.F213, A1].W0) + 1,
    Integer(A3.F20E^[A3.F213, A1].W3) - Integer(A3.F20E^[A3.F213, A1].W1) + 1,
    Src,
    A3.F20E^[A3.F213, A1].W0,
    A3.F20E^[A3.F213, A1].W1, $00CC0020);
end;

{ ADDRESS: MAIN 0x00173363 }
procedure SetOverviewImageBounds;
begin
  Image.Width := Integer(Obj.F20E^[Obj.F213, Mode].W2) -
    Integer(Obj.F20E^[Obj.F213, Mode].W0) + 1;
  Image.Height := Integer(Obj.F20E^[Obj.F213, Mode].W3) -
    Integer(Obj.F20E^[Obj.F213, Mode].W1) + 1;
  Image.Left := Integer(Obj.F20E^[Obj.F213, Mode].W0);
  Image.Top := Integer(Obj.F20E^[Obj.F213, Mode].W1);
end;

{ ADDRESS: MAIN 0x0017346a }
procedure CopyOverviewImageBackground;
var
  Dest, Src: Word;
begin
  Dest := TImage(PPtr23(@Image)^).Canvas.Handle;
  Src := TBitmap(PPtr23(@Bitmap)^).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0,
    Integer(Obj.F20E^[Obj.F213, Mode].W2) - Integer(Obj.F20E^[Obj.F213, Mode].W0) + 1,
    Integer(Obj.F20E^[Obj.F213, Mode].W3) - Integer(Obj.F20E^[Obj.F213, Mode].W1) + 1,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00173553 }
procedure LayoutOverviewControls;
type
  TText23 = string[255];
  PText23 = ^TText23;
begin
  SetOverviewImageBounds(TImage(Obj.F18C), 9, Obj);
  SetOverviewImageBounds(Obj.F17C, 1, Obj);
  SetOverviewImageBounds(TImage(Obj.F184), 5, Obj);
  SetOverviewImageBounds(TImage(Obj.F180), 4, Obj);
  SetOverviewImageBounds(TImage(Obj.F188), 10, Obj);
  Obj.F19D := Integer(Obj.F20E^[Obj.F213, 9].W3) - Integer(Obj.F20E^[Obj.F213, 9].W1) + 1;
  Obj.F19B := Integer(Obj.F20E^[Obj.F213, 9].W2) - Integer(Obj.F20E^[Obj.F213, 9].W0) + 1;
  Obj.F1B2 := GFX.MinInt32(Integer(Obj.F1B2), 502 - Obj.F19D);
  Obj.F1B0 := GFX.MinInt32(Integer(Obj.F1B0), 1002 - Obj.F19B);
  InitializeOverviewVerticalScroll(0, 502 - Obj.F19D, Obj.F1B2, Obj);
  InitializeOverviewHorizontalScroll(0, 1002 - Obj.F19B, Obj.F1B0, Obj);
  if Obj.F213 = 0 then
  begin
    CopyOverviewImageBackground(Obj.F17C, 1, Obj.F1DA, Obj);
    CopyOverviewImageBackground(Obj.F184, 5, Obj.F206, Obj);
    CopyOverviewImageBackground(Obj.F188, 10, Obj.F1FA, Obj);
  end
  else
  begin
    CopyOverviewImageBackground(Obj.F17C, 1, Obj.F1DE, Obj);
    CopyOverviewImageBackground(Obj.F184, 5, Obj.F20A, Obj);
    CopyOverviewImageBackground(Obj.F188, 10, Obj.F1FE, Obj);
  end;
  if Obj.F19F = 1 then
    CopyOverviewImageBackground(Obj.F180, 4, Obj.F1EE, Obj)
  else
    CopyOverviewImageBackground(Obj.F180, 4, Obj.F1EA, Obj);
  DrawOverviewCloseCaption(Obj);
  GFX.DrawBitmapText(Pointer(Obj.F17C), 9, 0, 2,
    Integer(Obj.F20E^[Obj.F213, 1].W2), 1, 1, PText23(Obj.F1AC)^);
end;

{ ADDRESS: MAIN 0x001737f5 }
procedure TUebersichtsmap2.MapBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TAnchor23 = packed record
    Prefix: array[0..$1CB] of Byte;
    X, Y: Integer;
  end;
  PAnchor23 = ^TAnchor23;
var
  FramePad: LongInt;
  Cursor: TPoint;
  Geometry: TGeometry23 absolute UBERMENU.Data3C00;
begin
  if Shift = [ssLeft] then
  begin
    EraseOverviewViewportOutline(POver23(Self)^);
    X := X - Geometry.Rows[DATEN.Pred7c, 8];
    Y := Y - Geometry.Rows[DATEN.Pred7c, 9];
    PRec6532(MAP.MainScreenFormPtr)^.W408 := (X + Integer(POver23(Self)^.F1B0)) div 2;
    PRec6532(MAP.MainScreenFormPtr)^.W40A := Y + Integer(POver23(Self)^.F1B2);
    X := Geometry.Rows[DATEN.Pred7c, 8] + X;
    Y := Geometry.Rows[DATEN.Pred7c, 9] + Y;
    DrawOverviewViewportOutline(POver23(Self)^);
    TImage(POver23(Self)^.F18C).Refresh;
    RefreshMainMapScrollbars(SCHIRM.TState4(MAP.MainScreenFormPtr^));
    RedrawMainMap(@MAP.MainScreenFormPtr^);
  end
  else if Shift = [ssRight] then
  begin
    PAnchor23(Self)^.X := TUebersichtsmap2(MAP.OverviewMapFormPtr).Left + TImage(POver23(Self)^.F18C).Left +
      (Integer(State.F20E^[State.F213, 9].W2) - Integer(State.F20E^[State.F213, 9].W0)) div 2;
    PAnchor23(Self)^.Y := TUebersichtsmap2(MAP.OverviewMapFormPtr).Top + TImage(POver23(Self)^.F18C).Top +
      (Integer(State.F20E^[State.F213, 9].W3) - Integer(State.F20E^[State.F213, 9].W1)) div 2;
    WinProcs.GetCursorPos(Cursor);
    PanOverviewMap(-PAnchor23(Self)^.X + Cursor.X, -PAnchor23(Self)^.Y + Cursor.Y, POver23(Self)^);
    SyncOverviewScrollThumbs(POver23(Self)^);
    TImage(POver23(Self)^.F18C).Refresh;
  end;
end;

{ ADDRESS: MAIN 0x001739b1 }
procedure TUebersichtsmap2.MapBildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  FramePadA, FramePadB: LongInt;
  Geometry: TGeometry23 absolute UBERMENU.Data3C00;
begin
  if X < 0 then Exit;
  if X > POver23(Self)^.F18C^.W22 then Exit;
  if Y < 0 then Exit;
  if Y > POver23(Self)^.F18C^.W24 then Exit;
  if Shift <> [ssLeft] then Exit;
  EraseOverviewViewportOutline(POver23(Self)^);
  X := X - Geometry.Rows[DATEN.Pred7c, 8];
  Y := Y - Geometry.Rows[DATEN.Pred7c, 9];
  PRec6532(MAP.MainScreenFormPtr)^.W408 := (X + Integer(POver23(Self)^.F1B0)) div 2;
  PRec6532(MAP.MainScreenFormPtr)^.W40A := Y + Integer(POver23(Self)^.F1B2);
  X := Geometry.Rows[DATEN.Pred7c, 8] + X;
  Y := Geometry.Rows[DATEN.Pred7c, 9] + Y;
  DrawOverviewViewportOutline(POver23(Self)^);
  TImage(POver23(Self)^.F18C).Refresh;
  RefreshMainMapScrollbars(SCHIRM.TState4(MAP.MainScreenFormPtr^));
  RedrawMainMap(@MAP.MainScreenFormPtr^);
end;

{ ADDRESS: MAIN 0x00173aab }
procedure TUebersichtsmap2.MapBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then RedrawMainMap(@MAP.MainScreenFormPtr^);
end;

{ ADDRESS: MAIN 0x00173ac3 }
procedure TUebersichtsmap2.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var Dest, Src: Word;
begin
  if Integer(State.F20E^[State.F213, 2].W2) >= X then
  begin
    if ssLeft in Shift then
    begin
      State.F19A := 2;
      Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
      Dest := Ueberschriftbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
      Ueberschriftbild.Refresh;
      SOUND.PlaySoundEffect(8);
    end;
  end
  else if Integer(State.F20E^[State.F213, 3].W0) <= X then
  begin
    if ssLeft in Shift then
    begin
      State.F19A := 3;
      if State.F213 = 0 then
        Src := Graphics.TBitmap(State.F1E6).Canvas.Handle
      else
        Src := Graphics.TBitmap(State.F1E2).Canvas.Handle;
      Dest := Ueberschriftbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, State.F20E^[State.F213, 3].W0, 0, 16, 16, Src, 0, 0, $00CC0020);
      Ueberschriftbild.Refresh;
      SOUND.PlaySoundEffect(8);
    end;
  end
  else
  begin
    State.F19A := 1;
    WinProcs.GetCursorPos(PPoint(@State.Pad1B4)^);
    PPoint(@State.Pad1B4)^.X := PPoint(@State.Pad1B4)^.X - TUebersichtsmap2(MAP.OverviewMapFormPtr).Left;
    PPoint(@State.Pad1B4)^.Y := PPoint(@State.Pad1B4)^.Y - TUebersichtsmap2(MAP.OverviewMapFormPtr).Top;
    TUebersichtsmap2(MAP.OverviewMapFormPtr).ClientHeight := 16;
    State.Pad212 := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00173c9b }
procedure TUebersichtsmap2.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  TDrag23 = packed record
    Pad00: array[0..$1B3] of Byte;
    Origin, Cursor: TPoint;
  end;
  PDrag23 = ^TDrag23;
begin
  if ssLeft in Shift then
    if State.F19A = 1 then begin
      WinProcs.GetCursorPos(PDrag23(Self)^.Cursor);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.W54FC) - Width),
        GFX.MaxInt32(0, LongInt(PDrag23(Self)^.Cursor.X - PDrag23(Self)^.Origin.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.W54FE) - Height),
        GFX.MaxInt32(0, LongInt(PDrag23(Self)^.Cursor.Y - PDrag23(Self)^.Origin.Y))));
    end;
end;

{ ADDRESS: MAIN 0x00173d2b }
procedure TUebersichtsmap2.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if State.F19A = 2 then
  begin
    RestoreOverviewControlBitmap(Ueberschriftbild, 2, State.F1DE, POver23(Self)^);
    Ueberschriftbild.Refresh;
    PlaySoundEffect($A);
    if HitTestOverviewControl(X, Y, 2, POver23(Self)^) <> 0 then
      CloseOverviewWindow(POver23(Self)^);
  end
  else if State.F19A = 3 then
  begin
    if State.F213 = 0 then
      RestoreOverviewControlBitmap(Ueberschriftbild, 3, State.F1DA, POver23(Self)^)
    else
      RestoreOverviewControlBitmap(Ueberschriftbild, 3, State.F1DE, POver23(Self)^);
    Ueberschriftbild.Refresh;
    PlaySoundEffect($A);
    if HitTestOverviewControl(X, Y, 3, POver23(Self)^) <> 0 then
    begin
      if State.F213 = 0 then State.F213 := 1 else State.F213 := 0;
      ResizeOverviewForLayout(POver23(Self)^);
    end;
  end
  else if State.F19A = 1 then
    if State.Pad212 = 0 then
      Height := Integer(State.F20E^[State.F213, 0].W3) + 1;
  State.F19A := 0;
end;

{ ADDRESS: MAIN 0x00173e73 }
procedure ResizeOverviewForLayout;
begin
  TUebersichtsmap2(@Obj).Height := 0;
  TUebersichtsmap2(@Obj).Width := Integer(Obj.F20E^[Obj.F213, 0].W2) + 1;
  LayoutOverviewControls(Obj);
  SelectOverviewLayer($A, Obj);
  SyncOverviewScrollThumbs(Obj);
  TUebersichtsmap2(@Obj).Height := Integer(Obj.F20E^[Obj.F213, 0].W3) + 1;
end;

{ ADDRESS: MAIN 0x00173eee }
procedure DrawOverviewCloseCaption(var Obj: TOver23);
type
  { shortcut: prefix through the referenced caption; expand after bank extent verification. }
  TCaptionPrefix23 = packed record
    Pad00: array[0..$CFF] of Byte;
    Text: string[255];
  end;
  PCaptionPrefix23 = ^TCaptionPrefix23;
begin
  GFX.DrawBitmapText(Obj.F188, 9,
    Obj.F20E^[Obj.F213, 21].W0,
    Integer(Obj.F20E^[Obj.F213, 21].W1) + 8,
    Integer(Obj.F20E^[Obj.F213, 21].W2) - Integer(Obj.F20E^[Obj.F213, 21].W0),
    0, 1, PCaptionPrefix23(PPtr23(@MAP.Pad734E[0])^)^.Text);
end;

{ ADDRESS: MAIN 0x00173f7f }
procedure CloseOverviewWindow;
begin
  PlaySoundEffect($E);
  TUebersichtsmap2(@Obj).Height := 0;
  DATEN.DeactivateModeButton(5);
  TControl(@MAP.MainScreenFormPtr^).BringToFront;
end;

{ ADDRESS: MAIN 0x00173fab }
procedure ResetOverviewToLargeLayout;
begin
  Obj.F213 := 0;
  if Obj.F24 > 0 then
  begin
    TUebersichtsmap2(@Obj).Height := 0;
    TUebersichtsmap2(@Obj).Width := Integer(Obj.F20E^[Obj.F213, 0].W2) + 1;
    LayoutOverviewControls(Obj);
    SelectOverviewLayer($A, Obj);
    SyncOverviewScrollThumbs(Obj);
    TUebersichtsmap2(@Obj).Height := Integer(Obj.F20E^[Obj.F213, 0].W3) + 1;
  end
  else
  begin
    TUebersichtsmap2(@Obj).Width := Integer(Obj.F20E^[Obj.F213, 0].W2) + 1;
    LayoutOverviewControls(Obj);
    SelectOverviewLayer($A, Obj);
    SyncOverviewScrollThumbs(Obj);
  end;
end;

{ ADDRESS: MAIN 0x00174079 }
procedure ActivateOverviewWindow(var Window: TOver23);
begin
  Window.F1B0 := MaxInt32(MinInt32((PRec6532(MainScreenFormPtr)^.W408 + 10) * 2 - Window.F19B div 2, $3EA -
    Window.F19B), 0);
  Window.F1B2 := MaxInt32(MinInt32(PRec6532(MainScreenFormPtr)^.W40A + $D - Window.F19D div 2, $1F6 - Window.F19D), 0);
  InitializeOverviewVerticalScroll(0, $1F6 - Window.F19D, Window.F1B2, Window);
  InitializeOverviewHorizontalScroll(0, $3EA - Window.F19B, Window.F1B0, Window);
  SelectOverviewLayer($A, Window);
  TControl(@Window).BringToFront;
  SyncOverviewScrollThumbs(Window);
  DrawOverviewCloseCaption(Window);
  TControl(@Window).Height := Window.F20E^[Window.F213, 0].W3 + 1;
  PlaySoundEffect($D);
end;

{ ADDRESS: MAIN 0x001741ad }
procedure LoadOverviewCaptionsAndBounds;
type
  TPath144_23 = string[144];
  TCaption23 = array[1..1] of string[255];
  PCaption23 = ^TCaption23;
  TTabWords23 = array[16..21, 0..3] of Integer;
  PTabWords23 = ^TTabWords23;
  TGridWords23 = array[0..1, 0..21, 0..3] of Integer;
  PGridWords23 = ^TGridWords23;
var
  I, J, K: ShortInt;
  F: Text;
  Line: string;
  TextPath: TPath144_23 absolute MAP.AuktionTxt;
  DataPath: TPath144_23 absolute MAP.G4DE2;
begin
  {$I-}
  Assign(F, TextPath + 'Uebermap.txt');
  Reset(F);
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for J := 1 to 1 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    PCaption23(Obj.F1AC)^[J] := Line;
  end;
  Close(F);
  Assign(F, DataPath + 'Uebermap.dat');
  Reset(F);
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for J := 16 to 21 do
  begin
    if not Eof(F) then ReadLn(F, Line) else Halt(0);
    for K := 0 to 3 do
    begin
      PTabWords23(Obj.F1A8)^[J, K] := StrToInt(Copy(Line, 1, 5));
      Delete(Line, 1, 5);
    end;
  end;
  if not Eof(F) then ReadLn(F, Line) else Halt(0);
  for I := 0 to 1 do
    for J := 0 to 21 do
    begin
      if not Eof(F) then ReadLn(F, Line) else Halt(0);
      for K := 0 to 3 do
      begin
        PGridWords23(Obj.F20E)^[I, J, K] := StrToInt(Copy(Line, 1, 5));
        Delete(Line, 1, 5);
      end;
    end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00174538 }
procedure InitializeOverviewWindow(var A0: TOver23);
type PPath23 = ^string;
begin
  A0.F1D2 := TBitmap.Create;
  A0.F1D6 := TBitmap.Create;
  A0.F1DA := TBitmap.Create;
  A0.F1DE := TBitmap.Create;
  A0.F1E2 := TBitmap.Create;
  A0.F1E6 := TBitmap.Create;
  A0.F1EA := TBitmap.Create;
  A0.F1EE := TBitmap.Create;
  A0.F1F2 := TBitmap.Create;
  A0.F1F6 := TBitmap.Create;
  A0.F1FA := TBitmap.Create;
  A0.F1FE := TBitmap.Create;
  A0.F202 := TBitmap.Create;
  A0.F206 := TBitmap.Create;
  A0.F20A := TBitmap.Create;
  A0.F1D2.LoadFromFile(PPath23(@MAP.G4F98)^ + 'Ueberma2.BMP');
  A0.F1D6.LoadFromFile(PPath23(@MAP.G4F98)^ + 'UeRecht.BMP');
  A0.F1DA.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uebigueb.BMP');
  A0.F1DE.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uesmaueb.BMP');
  A0.F1E2.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uebigpre.BMP');
  A0.F1E6.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uesmapre.BMP');
  A0.F1EA.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uehoebut.BMP');
  A0.F1EE.LoadFromFile(PPath23(@MAP.G4F98)^ + 'ueschbut.BMP');
  A0.F1F2.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uehoepre.BMP');
  A0.F1F6.LoadFromFile(PPath23(@MAP.G4F98)^ + 'ueschpre.BMP');
  A0.F1FA.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uebigmen.BMP');
  A0.F1FE.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uesmamen.BMP');
  A0.F202.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uemenpre.BMP');
  A0.F206.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uebigns.BMP');
  A0.F20A.LoadFromFile(PPath23(@MAP.G4F98)^ + 'uesmans.BMP');
  GetMem(A0.F1A8, $30);
  GetMem(A0.F20E, $160);
  GetMem(A0.F1AC, $100);
  LoadOverviewCaptionsAndBounds(A0);
  A0.F19B := 0;
  A0.F19D := 0;
  A0.F1A0 := 0;
  A0.F1A2 := 0;
  A0.F213 := 0;
  A0.F1A4 := 0;
  A0.F1A5 := 0;
  A0.F1A6 := 0;
  A0.F1A7 := 0;
  A0.F19F := 1;
  A0.F198 := $0A;
  A0.F19A := 0;
  A0.F199 := 5;
  LayoutOverviewControls(A0);
  TForm(@A0).Height := 0;
  TForm(@A0).Width := A0.F20E^[A0.F213, 0].W2 + 1;
  TForm(@A0).Top := 0;
  TForm(@A0).Left := 0;
  A0.F1B0 := MaxInt32(MinInt32((PRec6532(MainScreenFormPtr)^.W408 + 10) * 2 - A0.F19B div 2, $3EA - A0.F19B), 0);
  A0.F1B2 := MaxInt32(MinInt32(PRec6532(MainScreenFormPtr)^.W40A + $D - A0.F19D div 2, $1F6 - A0.F19D), 0);
  InitializeOverviewVerticalScroll(0, $1F6 - A0.F19D, A0.F1B2, A0);
  InitializeOverviewHorizontalScroll(0, $3EA - A0.F19B, A0.F1B0, A0);
  TForm(@A0).Show;
end;

{ ADDRESS: MAIN 0x00174b29 }
procedure ReleaseOverviewWindowAssets;
begin
  TUebersichtsmap2(@Obj).Hide;
  Obj.F1D2.Free;
  Obj.F1D6.Free;
  Obj.F1DA.Free;
  Obj.F1DE.Free;
  Obj.F1E2.Free;
  Obj.F1E6.Free;
  Obj.F1EA.Free;
  Obj.F1EE.Free;
  Obj.F1F2.Free;
  Obj.F1F6.Free;
  Obj.F1FA.Free;
  Obj.F1FE.Free;
  Obj.F202.Free;
  Obj.F206.Free;
  Obj.F20A.Free;
  FreeMem(Obj.F1A8, SizeOf(TTab8));
  FreeMem(Obj.F20E, SizeOf(TGrid8));
  FreeMem(Obj.F1AC, $100);
end;

{ ADDRESS: MAIN 0x00174c95 }
procedure TUebersichtsmap2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
{$F-}
{ ADDRESS: MAIN 0x00174c59 }
procedure PanOverviewFromKeyboard(DX, DY: Integer);
begin
  PanOverviewMap(DX, DY, POver23(Self)^);
  SyncOverviewScrollThumbs(POver23(Self)^);
  MapBild.Refresh;
end;
{$F+}
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $31, $70: SelectOverviewLayer($10, POver23(Self)^);
      $32, $71: SelectOverviewLayer($11, POver23(Self)^);
      $33, $72: SelectOverviewLayer($12, POver23(Self)^);
      $34, $73: SelectOverviewLayer($13, POver23(Self)^);
      $35, $74: SelectOverviewLayer($14, POver23(Self)^);
      $23, $61: PanOverviewFromKeyboard(-20, 20);
      $28, $62: PanOverviewFromKeyboard(0, 20);
      $22, $63: PanOverviewFromKeyboard(20, 20);
      $25, $64: PanOverviewFromKeyboard(-20, 0);
      $27, $66: PanOverviewFromKeyboard(20, 0);
      $24, $67: PanOverviewFromKeyboard(-20, -20);
      $26, $68: PanOverviewFromKeyboard(0, -20);
      $21, $69: PanOverviewFromKeyboard(20, -20);
      $0D, $1B: CloseOverviewWindow(POver23(Self)^);
      $20: TControl(@MAP.MainScreenFormPtr^).BringToFront;
    else
      SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = $73 then begin
      Key := $FF;
      CloseOverviewWindow(POver23(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x00174e34 }
procedure WriteOverviewWindowState(var Stream: File; var Window: TOver23);
begin
  {$I-}
  BlockWrite(Stream, Window.F198, 1);
  BlockWrite(Stream, Window.F199, 1);
  BlockWrite(Stream, Window.F19A, 1);
  BlockWrite(Stream, Window.F19B, 2);
  BlockWrite(Stream, Window.F19D, 2);
  BlockWrite(Stream, Window.F19F, 1);
  BlockWrite(Stream, Window.F1A0, 2);
  BlockWrite(Stream, Window.F1A2, 2);
  BlockWrite(Stream, Window.F213, 1);
  BlockWrite(Stream, Window.F1A4, 1);
  BlockWrite(Stream, Window.F1A5, 1);
  BlockWrite(Stream, Window.F1A6, 1);
  BlockWrite(Stream, Window.F1A7, 1);
  BlockWrite(Stream, Window.F1B0, 4);
  BlockWrite(Stream, Window.Pad1B4[0], 4);
  BlockWrite(Stream, Window.Pad1B4[4], 4);
  BlockWrite(Stream, Window.F1BC, 2);
  BlockWrite(Stream, Window.F1BE, 2);
  BlockWrite(Stream, Window.F1C0, 2);
  BlockWrite(Stream, Window.F1C2, 2);
  BlockWrite(Stream, Window.F1C4, 2);
  BlockWrite(Stream, Window.F1C6, 2);
  BlockWrite(Stream, Window.F1C8, 2);
  BlockWrite(Stream, Window.F1CA, 2);
  BlockWrite(Stream, Window.Pad1CC[0], 4);
  BlockWrite(Stream, Window.Pad1CC[4], 2);
  BlockWrite(Stream, Window.Pad212, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x001750de }
procedure ReadOverviewWindowState(var Stream: File; var Window: TOver23);
begin
  {$I-}
  BlockRead(Stream, Window.F198, 1);
  BlockRead(Stream, Window.F199, 1);
  BlockRead(Stream, Window.F19A, 1);
  BlockRead(Stream, Window.F19B, 2);
  BlockRead(Stream, Window.F19D, 2);
  BlockRead(Stream, Window.F19F, 1);
  BlockRead(Stream, Window.F1A0, 2);
  BlockRead(Stream, Window.F1A2, 2);
  BlockRead(Stream, Window.F213, 1);
  BlockRead(Stream, Window.F1A4, 1);
  BlockRead(Stream, Window.F1A5, 1);
  BlockRead(Stream, Window.F1A6, 1);
  BlockRead(Stream, Window.F1A7, 1);
  BlockRead(Stream, Window.F1B0, 4);
  BlockRead(Stream, Window.Pad1B4[0], 4);
  BlockRead(Stream, Window.Pad1B4[4], 4);
  BlockRead(Stream, Window.F1BC, 2);
  BlockRead(Stream, Window.F1BE, 2);
  BlockRead(Stream, Window.F1C0, 2);
  BlockRead(Stream, Window.F1C2, 2);
  BlockRead(Stream, Window.F1C4, 2);
  BlockRead(Stream, Window.F1C6, 2);
  BlockRead(Stream, Window.F1C8, 2);
  BlockRead(Stream, Window.F1CA, 2);
  BlockRead(Stream, Window.Pad1CC[0], 4);
  BlockRead(Stream, Window.Pad1CC[4], 2);
  BlockRead(Stream, Window.Pad212, 1);
  {$I+}
end;
{ Synthetic CallersInit23 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
