unit Uemap2;
{ Pascal reconstruction of German code segment 23 (21383 bytes).
  Role: form TUebersichtsmap2 (component count 7).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses UIBASE, WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UBERMENU;

const
  OverviewCanvasWidth = 1002;
  OverviewCanvasHeight = 502;

  OverviewLayoutLarge = 0;
  OverviewLayoutSmall = 1;

  OverviewLayerOwnership = 0;
  OverviewLayerStructure = 1;
  OverviewLayerCoarseValues = 2;
  OverviewLayerStructureClasses = 3;
  OverviewLayerTileRatings = 4;
  OverviewLayerTerrain = 5;

  OverviewMaskAllLayers = 63;
  OverviewMaskOverlayLayers = 31;
  OverviewMaskLayers1To4 = 30;
  OverviewMaskTileRatings = 16;
  OverviewMaskCoarseValues = 4;

  OverviewCtrlWindow = 0;
  OverviewCtrlHeading = 1;
  OverviewCtrlHeadingClose = 2;
  OverviewCtrlHeadingResize = 3;
  OverviewCtrlReliefToggle = 4;
  OverviewCtrlVerticalScroll = 5;
  OverviewCtrlScrollUp = 6;
  OverviewCtrlVerticalTrack = 7;
  OverviewCtrlScrollDown = 8;
  OverviewCtrlMap = 9;
  OverviewCtrlMenu = 10;
  OverviewNoLayerControl = 10;
  OverviewCtrlScrollLeft = 12;
  OverviewCtrlHorizontalTrack = 13;
  OverviewCtrlScrollRight = 14;
  OverviewCtrlLayerBar = 15;
  OverviewCtrlLayerOwnership = 16;
  OverviewCtrlLayerStructure = 17;
  OverviewCtrlLayerCoarseValues = 18;
  OverviewCtrlLayerStructureClasses = 19;
  OverviewCtrlLayerTileRatings = 20;
  OverviewCtrlCloseButton = 21;

  OverviewScrollNone = 0;
  OverviewScrollLineBack = 1;
  OverviewScrollPageBack = 2;
  OverviewScrollPageForward = 3;
  OverviewScrollLineForward = 4;

type
  TOverviewControlBounds = packed record Left, Top, Right, Bottom: Word; end;
  TOverviewLayoutBounds = array[0..1, 0..21] of TOverviewControlBounds;
  POverviewLayoutBounds = ^TOverviewLayoutBounds;
  TOverviewLayerAtlasBounds = array[16..21] of TOverviewControlBounds;
  POverviewLayerAtlasBounds = ^TOverviewLayerAtlasBounds;

  TOverviewLayerMask = set of 0..7;
  TOverviewAtlasLookup = function(CellX, CellY: Word): Word;

  TUebersichtsmap2 = class(TForm)
    Ueberschriftbild: TImage;
    Umschaltbild: TImage;
    NSScrollbild: TImage;
    Menubild: TImage;
    MapBild: TImage;
    NSScrolltimer: TTimer;
    WOScrolltimer: TTimer;
  private
    SelectedLayerControl: ShortInt;
    LayerIndex: ShortInt;
    PressedControl: Byte;
    MapImageWidth: SmallInt;
    MapImageHeight: SmallInt;
    ReliefEnabled: Byte;
    SavedOnlyFirstWord: Word;
    SavedOnlySecondWord: Word;
    SavedOnlyByte: Byte;
    DraggingVerticalThumb: Byte;
    ScrollUpPressed: Byte;
    ScrollDownPressed: Byte;
    PressedLayerAtlasBounds: POverviewLayerAtlasBounds;
    HeadingCaption: Pointer;
    MapScrollPixelX: Word;
    MapScrollPixelY: Word;
    HeadingDragOffset, HeadingDragCursor: TPoint;
    HorizontalThumbGrabX: SmallInt;
    VerticalThumbGrabY: Word;
    VerticalScrollMaximum, VerticalScrollMinimum: SmallInt;
    VerticalScrollValue: SmallInt;
    HorizontalScrollMaximum: SmallInt;
    HorizontalScrollMinimum: SmallInt;
    HorizontalScrollValue: SmallInt;
    PanAnchorX, PanAnchorY: SmallInt;
    SavedOnlyTailWord: Word;
    MapTileAtlas: TBitmap;
    ViewportOutlineBitmap: TBitmap;
    LargeHeadingBitmap: TBitmap;
    SmallHeadingBitmap: TBitmap;
    LargePressedHeadingBitmap: TBitmap;
    SmallPressedHeadingBitmap: TBitmap;
    SlopeToggleBitmap: TBitmap;
    ReliefToggleBitmap: TBitmap;
    PressedSlopeToggleBitmap: TBitmap;
    PressedReliefToggleBitmap: TBitmap;
    LargeMenuBitmap: TBitmap;
    SmallMenuBitmap: TBitmap;
    PressedMenuAtlas: TBitmap;
    LargeVerticalScrollBitmap: TBitmap;
    SmallVerticalScrollBitmap: TBitmap;
  public
    LayoutControlBounds: POverviewLayoutBounds;
    HeadingDoubleClick: Byte;
    LayoutIndex: ShortInt;
    function HitTestOverviewControl(PixelX, PixelY: Word; ControlIndex: ShortInt): Byte;
    procedure OverviewPixelsToMapCell(PixelX, PixelY: Integer;
      var CellX, CellY, PixelRemainderX, PixelRemainderY: Integer);
    function ProjectOverviewPixelX(CellX, CellY: Word): Word;
    function ProjectOverviewPixelY(CellX, CellY: Word): Word;
    procedure BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
      AtlasX, AtlasY: TOverviewAtlasLookup);
    procedure DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
{$IFDEF PLUS}
    function HDOverviewOutline: TRect;
    procedure CenterMainMapFromOverview(X, Y: Integer);
{$ENDIF}
    procedure DrawOverviewViewportOutline;
    procedure EraseOverviewViewportOutline;
    procedure RefreshOverviewMapArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewTileRatingArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewPlacementArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewRemovalArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewCoarseValueArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewRouteArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewChangedArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RefreshOverviewLayers1To4Area(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
    procedure RedrawOverviewMapCellRect(LayerMask: Byte; FirstCellX, FirstCellY, LastCellX, LastCellY: Word;
      ExpandLayerBounds: Byte);
    procedure DrawOverviewPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure DrawOverviewExposedPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
    procedure RedrawOverviewPixelRect(LayerMask: Byte; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
      ExpandLayerBounds: Byte);
    procedure RedrawOverviewPixelsWithOutline(Layers: TOverviewLayerMask;
      LeftPixel, TopPixel, RightPixel, BottomPixel: Word; ExpandLayerBounds, EraseOldOutline: Byte);
    procedure DrawOverviewPixelsForActiveLayer(Layers: TOverviewLayerMask;
      LeftPixel, TopPixel, RightPixel, BottomPixel: Word; ExpandLayerBounds: Byte);
    procedure RedrawWholeOverview;
    procedure PanOverviewMap(DeltaX, DeltaY: Integer);
    procedure SyncOverviewScrollThumbs;
    procedure InitializeOverviewVerticalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Word);
    procedure SetOverviewVerticalThumb(Value: Word);
    function GetOverviewVerticalThumbY: LongInt;
    function OverviewVerticalThumbYToScrollValue(ThumbY: LongInt): LongInt;
    procedure DrawOverviewVerticalThumb;
    procedure EraseOverviewVerticalThumb;
    procedure StepOverviewVerticalScroll(ScrollDelta: Integer);
    procedure StartOverviewVerticalScroll(Direction: Integer);
    procedure StopOverviewVerticalScroll;
    procedure InitializeOverviewHorizontalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Integer);
    procedure SetOverviewHorizontalThumb(Value: Integer);
    function GetOverviewHorizontalThumbX: LongInt;
    function OverviewHorizontalThumbXToScrollValue(ThumbX: LongInt): LongInt;
    procedure DrawOverviewHorizontalThumb;
    procedure EraseOverviewHorizontalThumb;
    procedure StepOverviewHorizontalScroll(ScrollDelta: Integer);
    procedure StartOverviewHorizontalScroll(Direction: Integer);
    procedure StopOverviewHorizontalScroll;
    procedure SelectOverviewLayer(ControlIndex: ShortInt);
    procedure RestoreOverviewControlBitmap(var Image: TImage; ControlIndex: ShortInt; var Bitmap: TBitmap);
    procedure SetOverviewImageBounds(Image: TImage; ControlIndex: ShortInt);
    procedure CopyOverviewImageBackground(var Image: TImage; ControlIndex: ShortInt; var Bitmap: TBitmap);
    procedure LayoutOverviewControls;
    procedure ResizeOverviewForLayout;
    procedure DrawOverviewCloseCaption;
    procedure CloseOverviewWindow;
    procedure ResetOverviewToLargeLayout;
    procedure ActivateOverviewWindow;
    procedure LoadOverviewCaptionsAndBounds;
    procedure InitializeOverviewWindow;
    procedure ReleaseOverviewWindowAssets;
    procedure WriteOverviewWindowState(var Stream: file);
    procedure ReadOverviewWindowState(var Stream: file);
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

function GetOwnershipReliefAtlasX(CellX, CellY: Word): Word;
function GetOwnershipReliefAtlasY(CellX, CellY: Word): Word;
function GetOwnershipSlopeAtlasX(CellX, CellY: Word): Word;
function GetOwnershipSlopeAtlasY(CellX, CellY: Word): Word;
function GetTerrainReliefAtlasX(CellX, CellY: Word): Word;
function GetTerrainReliefAtlasY(CellX, CellY: Word): Word;
function GetTerrainSlopeAtlasX(CellX, CellY: Word): Word;
function GetTerrainSlopeAtlasY(CellX, CellY: Word): Word;
function GetStructureReliefAtlasX(CellX, CellY: Word): Word;
function GetStructureReliefAtlasY(CellX, CellY: Word): Word;
function GetStructureSlopeAtlasX(CellX, CellY: Word): Word;
function GetStructureSlopeAtlasY(CellX, CellY: Word): Word;
function GetCoarseValuesAtlasX(CellX, CellY: Word): Word;
function GetCoarseValuesAtlasY(CellX, CellY: Word): Word;
function GetTileRatingAtlasX(CellX, CellY: Word): Word;
function GetTileRatingAtlasY(CellX, CellY: Word): Word;
function GetStructureClassesAtlasX(CellX, CellY: Word): Word;
function GetStructureClassesAtlasY(CellX, CellY: Word): Word;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, DARSTELL, {$ENDIF}
  WINPROCS, SESSION, MODEBAR, DATEN, SCHIRM, ENDE, GFX, WAVEFX, SOUND, MAP;
{$ELSE}
uses WinProcs, DATEN, MODEBAR, SCHIRM, ENDE, GFX, SOUND, WAVEFX, MAP;
{$ENDIF}

type
  TBitmap = Graphics.TBitmap;

var
  OwnerPaletteIndices: array[-3..8] of Byte absolute EndingFinanceColorState;

{ ADDRESS: ENGLISH 0x001802e9 }
{ ADDRESS: ERWEITERT 0x001802e9 }
{ ADDRESS: MAIN 0x001702e9 }
function TUebersichtsmap2.HitTestOverviewControl(PixelX, PixelY: Word; ControlIndex: ShortInt): Byte;
begin
  HitTestOverviewControl := Byte(GFX.PointWithinBounds(PixelX, PixelY,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Left,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Top,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Right,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Bottom));
end;

{ ADDRESS: ENGLISH 0x0018038d }
{ ADDRESS: ERWEITERT 0x0018038d }
{ ADDRESS: MAIN 0x0017038d }
procedure TUebersichtsmap2.OverviewPixelsToMapCell(PixelX, PixelY: Integer;
  var CellX, CellY, PixelRemainderX, PixelRemainderY: Integer);
var
  HalfProjectedX: Integer;
begin
  HalfProjectedX := (PixelX + Integer(MapScrollPixelX)) div 2;
  CellY := ((PixelY + Integer(MapScrollPixelY) - HalfProjectedX + MAP.LastMapTileIndex + 1000) div 2) - 500;
  PixelRemainderY := (PixelY + Integer(MapScrollPixelY) - HalfProjectedX + MAP.LastMapTileIndex) mod 2;
  CellX := ((PixelY + Integer(MapScrollPixelY) + HalfProjectedX - MAP.LastMapTileIndex + 1000) div 2) - 500;
  PixelRemainderX := (PixelX + Integer(MapScrollPixelX)) mod 2;
end;

{ ADDRESS: ENGLISH 0x00180422 }
{ ADDRESS: ERWEITERT 0x00180422 }
{ ADDRESS: MAIN 0x00170422 }
function TUebersichtsmap2.ProjectOverviewPixelX(CellX, CellY: Word): Word;
begin
  ProjectOverviewPixelX := ((CellX - CellY + MAP.LastMapTileIndex) * 2) - MapScrollPixelX;
end;

{ ADDRESS: ENGLISH 0x00180443 }
{ ADDRESS: ERWEITERT 0x00180443 }
{ ADDRESS: MAIN 0x00170443 }
function TUebersichtsmap2.ProjectOverviewPixelY(CellX, CellY: Word): Word;
begin
  ProjectOverviewPixelY := (CellX + CellY) - MapScrollPixelY;
end;

{ ADDRESS: ENGLISH 0x0018045f }
{ ADDRESS: ERWEITERT 0x0018045f }
{ ADDRESS: MAIN 0x0017045f }
function GetOwnershipReliefAtlasX(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind) and
    (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetOwnershipReliefAtlasX := 50
  else
    GetOwnershipReliefAtlasX := 48;
end;

{ ADDRESS: ENGLISH 0x001804b1 }
{ ADDRESS: ERWEITERT 0x001804b1 }
{ ADDRESS: MAIN 0x001704b1 }
function GetOwnershipReliefAtlasY(CellX, CellY: Word): Word;
begin
  if ((TerrainBaseKindMap^[CellX, CellY] >= FirstRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastRiverBridgeTerrainKind)) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstBridgeSpanTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastBridgeSpanTerrainKind)) then
    GetOwnershipReliefAtlasY := 24
  else if (TerrainBaseKindMap^[CellX, CellY] > LastRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
    GetOwnershipReliefAtlasY := 26
  else if not (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetOwnershipReliefAtlasY := (OwnerPaletteIndices[TileOwnerIdMap^[CellX, CellY]] - 1) * 2
  else if TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind then
    GetOwnershipReliefAtlasY := MinInt32((Integer(TerrainHeightMap^[CellX, CellY]) - 3) * 2, 36)
  else
    GetOwnershipReliefAtlasY := TerrainHeightMap^[CellX, CellY] * 2 + 26;
end;

{ ADDRESS: ENGLISH 0x001805f8 }
{ ADDRESS: ERWEITERT 0x001805f8 }
{ ADDRESS: MAIN 0x001705f8 }
function GetOwnershipSlopeAtlasX(CellX, CellY: Word): Word;
begin
  if StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds then
  begin
    if TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind then
      GetOwnershipSlopeAtlasX := 54
    else if (TerrainBaseKindMap^[CellX, CellY] = SandTerrainKind) or
      (TerrainBaseKindMap^[CellX, CellY] = GrassSandTerrainKind) then
      GetOwnershipSlopeAtlasX := 52
    else
      GetOwnershipSlopeAtlasX := 48;
  end
  else
    GetOwnershipSlopeAtlasX := 48;
end;

{ ADDRESS: ENGLISH 0x00180684 }
{ ADDRESS: ERWEITERT 0x00180684 }
{ ADDRESS: MAIN 0x00170684 }
function GetOwnershipSlopeAtlasY(CellX, CellY: Word): Word;
begin
  if ((TerrainBaseKindMap^[CellX, CellY] >= FirstRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastRiverBridgeTerrainKind)) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstBridgeSpanTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastBridgeSpanTerrainKind)) then
    GetOwnershipSlopeAtlasY := 24
  else if (TerrainBaseKindMap^[CellX, CellY] > LastRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
    GetOwnershipSlopeAtlasY := 26
  else if not (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetOwnershipSlopeAtlasY := (OwnerPaletteIndices[TileOwnerIdMap^[CellX, CellY]] - 1) * 2
  else
    GetOwnershipSlopeAtlasY := TerrainSlopeKindMap^[CellX, CellY] * 2;
end;

{ ADDRESS: ENGLISH 0x00180786 }
{ ADDRESS: ERWEITERT 0x00180786 }
{ ADDRESS: MAIN 0x00170786 }
function GetTerrainReliefAtlasX(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstGrassRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastGrassRoadTerrainKind)) then
    GetTerrainReliefAtlasX := 50
  else
    GetTerrainReliefAtlasX := 48;
end;

{ ADDRESS: ENGLISH 0x001807df }
{ ADDRESS: ERWEITERT 0x001807df }
{ ADDRESS: MAIN 0x001707df }
function GetTerrainReliefAtlasY(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] >= FirstRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
    GetTerrainReliefAtlasY := 26
  else if (TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstGrassRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastGrassRoadTerrainKind)) then
    GetTerrainReliefAtlasY := MinInt32((Integer(TerrainHeightMap^[CellX, CellY]) - 3) * 2, 36)
  else
    GetTerrainReliefAtlasY := TerrainHeightMap^[CellX, CellY] * 2 + 26;
end;

{ ADDRESS: ENGLISH 0x001808a8 }
{ ADDRESS: ERWEITERT 0x001808a8 }
{ ADDRESS: MAIN 0x001708a8 }
function GetTerrainSlopeAtlasX(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] >= FirstRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
    GetTerrainSlopeAtlasX := 48
  else if (TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstGrassRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastGrassRoadTerrainKind)) then
    GetTerrainSlopeAtlasX := 54
  else
    GetTerrainSlopeAtlasX := 52;
end;

{ ADDRESS: ENGLISH 0x00180934 }
{ ADDRESS: ERWEITERT 0x00180934 }
{ ADDRESS: MAIN 0x00170934 }
function GetTerrainSlopeAtlasY(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] >= FirstRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
    GetTerrainSlopeAtlasY := 26
  else
    GetTerrainSlopeAtlasY := TerrainSlopeKindMap^[CellX, CellY] * 2;
end;

{ ADDRESS: ENGLISH 0x0018098c }
{ ADDRESS: ERWEITERT 0x0018098c }
{ ADDRESS: MAIN 0x0017098c }
function GetStructureReliefAtlasX(CellX, CellY: Word): Word;
begin
  if not (StructureTileKindMap^[CellX, CellY] in TerrainDisplayStructureKinds) then
    GetStructureReliefAtlasX := 56
  else if (TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind) and
    (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetStructureReliefAtlasX := 50
  else
    GetStructureReliefAtlasX := 48;
end;

{ ADDRESS: ENGLISH 0x00180a0a }
{ ADDRESS: ERWEITERT 0x00180a0a }
{ ADDRESS: MAIN 0x00170a0a }
function GetStructureReliefAtlasY(CellX, CellY: Word): Word;
begin
  if ((TerrainBaseKindMap^[CellX, CellY] >= FirstRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastRiverBridgeTerrainKind)) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstBridgeSpanTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastBridgeSpanTerrainKind)) then
  begin
    GetStructureReliefAtlasY := 24;
    Exit;
  end;
  if (TerrainBaseKindMap^[CellX, CellY] > LastRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
  begin
    GetStructureReliefAtlasY := 26;
    Exit;
  end;
  if not (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetStructureReliefAtlasY :=
      (GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[StructureTileKindMap^[CellX, CellY]].ClassID shl 1) + 2
  else if TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind then
    GetStructureReliefAtlasY := MinInt32((TerrainHeightMap^[CellX, CellY] - 3) * 2, 36)
  else
    GetStructureReliefAtlasY := TerrainHeightMap^[CellX, CellY] * 2 + 26;
end;

{ ADDRESS: ENGLISH 0x00180b57 }
{ ADDRESS: ERWEITERT 0x00180b57 }
{ ADDRESS: MAIN 0x00170b57 }
function GetStructureSlopeAtlasX(CellX, CellY: Word): Word;
begin
  if not (StructureTileKindMap^[CellX, CellY] in TerrainDisplayStructureKinds) then
    GetStructureSlopeAtlasX := 56
  else if StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds then
  begin
    if TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind then
      GetStructureSlopeAtlasX := 54
    else if (TerrainBaseKindMap^[CellX, CellY] = SandTerrainKind) or
      (TerrainBaseKindMap^[CellX, CellY] = GrassSandTerrainKind) then
      GetStructureSlopeAtlasX := 52
    else
      GetStructureSlopeAtlasX := 48;
  end
  else
    GetStructureSlopeAtlasX := 48;
end;

{ ADDRESS: ENGLISH 0x00180c10 }
{ ADDRESS: ERWEITERT 0x00180c10 }
{ ADDRESS: MAIN 0x00170c10 }
function GetStructureSlopeAtlasY(CellX, CellY: Word): Word;
begin
  if ((TerrainBaseKindMap^[CellX, CellY] >= FirstRoadTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastRiverBridgeTerrainKind)) or
    ((TerrainBaseKindMap^[CellX, CellY] >= FirstBridgeSpanTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastBridgeSpanTerrainKind)) then
  begin
    GetStructureSlopeAtlasY := 24;
    Exit;
  end;
  if (TerrainBaseKindMap^[CellX, CellY] > LastRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
  begin
    GetStructureSlopeAtlasY := 26;
    Exit;
  end;
  if not (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetStructureSlopeAtlasY :=
      (GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[StructureTileKindMap^[CellX, CellY]].ClassID shl 1) + 2
  else
    GetStructureSlopeAtlasY := TerrainSlopeKindMap^[CellX, CellY] * 2;
end;

{ ADDRESS: ENGLISH 0x00180d18 }
{ ADDRESS: ERWEITERT 0x00180d18 }
{ ADDRESS: MAIN 0x00170d18 }
function GetCoarseValuesAtlasX(CellX, CellY: Word): Word;
begin
  GetCoarseValuesAtlasX := 58;
end;

{ ADDRESS: ENGLISH 0x00180d28 }
{ ADDRESS: ERWEITERT 0x00180d28 }
{ ADDRESS: MAIN 0x00170d28 }
function GetCoarseValuesAtlasY(CellX, CellY: Word): Word;
begin
  GetCoarseValuesAtlasY := 36 - (Integer(GFX.GetCoarseMapValue(Integer(CellX), Integer(CellY))) * 36) div 255;
end;

{ ADDRESS: ENGLISH 0x00180d53 }
{ ADDRESS: ERWEITERT 0x00180d53 }
{ ADDRESS: MAIN 0x00170d53 }
function GetTileRatingAtlasX(CellX, CellY: Word): Word;
begin
  GetTileRatingAtlasX := 60;
end;

{ ADDRESS: ENGLISH 0x00180d63 }
{ ADDRESS: ERWEITERT 0x00180d63 }
{ ADDRESS: MAIN 0x00170d63 }
function GetTileRatingAtlasY(CellX, CellY: Word): Word;
begin
  if StructureTileKindMap^[CellX, CellY] in TerrainDisplayStructureKinds then
    GetTileRatingAtlasY := 36
  else
    GetTileRatingAtlasY := 32 - (Integer(TileRatingMap^[CellX, CellY]) shl 5) div 100;
end;

{ ADDRESS: ENGLISH 0x00180dc2 }
{ ADDRESS: ERWEITERT 0x00180dc2 }
{ ADDRESS: MAIN 0x00170dc2 }
function GetStructureClassesAtlasX(CellX, CellY: Word): Word;
begin
  GetStructureClassesAtlasX := 56;
end;

{ ADDRESS: ENGLISH 0x00180dd2 }
{ ADDRESS: ERWEITERT 0x00180dd2 }
{ ADDRESS: MAIN 0x00170dd2 }
function GetStructureClassesAtlasY(CellX, CellY: Word): Word;
begin
  if StructureTileKindMap^[CellX, CellY] = PalmTreeTileKind then
  begin
    GetStructureClassesAtlasY := 30;
    Exit;
  end;
  if not (StructureTileKindMap^[CellX, CellY] in TerrainDisplayStructureKinds) then
  begin
    if GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[StructureTileKindMap^[CellX, CellY]].ClassID = 6 then
      GetStructureClassesAtlasY := 32
    else
      GetStructureClassesAtlasY := 34;
  end
  else
  begin
    if ((TerrainBaseKindMap^[CellX, CellY] >= FirstRoadTerrainKind) and
        (TerrainBaseKindMap^[CellX, CellY] <= LastRiverBridgeTerrainKind)) or
      ((TerrainBaseKindMap^[CellX, CellY] >= FirstBridgeSpanTerrainKind) and
        (TerrainBaseKindMap^[CellX, CellY] <= LastBridgeSpanTerrainKind)) then
    begin
      GetStructureClassesAtlasY := 34;
      Exit;
    end;
    if (TerrainBaseKindMap^[CellX, CellY] >= FirstRiverBridgeTerrainKind) and
      (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
      GetStructureClassesAtlasY := 32
    else
      GetStructureClassesAtlasY := 36;
  end;
end;

{ ADDRESS: ENGLISH 0x00180eeb }
{ ADDRESS: ERWEITERT 0x00180eeb }
{ ADDRESS: MAIN 0x00170eeb }
procedure TUebersichtsmap2.BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  AtlasX, AtlasY: TOverviewAtlasLookup);
const
  AtlasBackdropWidth = 48;
  AtlasBackdropHeight = 38;
var
  PixelX, PixelY: Integer;
  UnusedFrameWords: array[0..3] of Integer;
  CellY, CellX, PixelRemainderY, PixelRemainderX: Integer;
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := KeptDC(MapBild.Canvas);
  SourceDC := KeptDC(MapTileAtlas.Canvas);
{$ELSE}
  DestinationDC := MapBild.Canvas.Handle;
  SourceDC := MapTileAtlas.Canvas.Handle;
{$ENDIF}
  for PixelY := 0 to (Integer(BottomPixel) - Integer(TopPixel)) div AtlasBackdropHeight - 1 do
    for PixelX := 0 to (Integer(RightPixel) - Integer(LeftPixel)) div AtlasBackdropWidth - 1 do
      WinProcs.BitBlt(DestinationDC, PixelX * AtlasBackdropWidth + Integer(LeftPixel),
        PixelY * AtlasBackdropHeight + Integer(TopPixel), AtlasBackdropWidth, AtlasBackdropHeight,
        SourceDC, 0, 0, SRCCOPY);
  for PixelY := 0 to (Integer(BottomPixel) - Integer(TopPixel)) div AtlasBackdropHeight - 1 do
    WinProcs.BitBlt(DestinationDC,
      ((Integer(RightPixel) - Integer(LeftPixel)) div AtlasBackdropWidth) * AtlasBackdropWidth + Integer(LeftPixel),
      PixelY * AtlasBackdropHeight + Integer(TopPixel),
      Integer(RightPixel) -
        (((Integer(RightPixel) - Integer(LeftPixel)) div AtlasBackdropWidth) * AtlasBackdropWidth + Integer(LeftPixel)),
      AtlasBackdropHeight, SourceDC, 0, 0, SRCCOPY);
  for PixelX := 0 to (Integer(RightPixel) - Integer(LeftPixel)) div AtlasBackdropWidth - 1 do
    WinProcs.BitBlt(DestinationDC, PixelX * AtlasBackdropWidth + Integer(LeftPixel),
      ((Integer(BottomPixel) - Integer(TopPixel)) div AtlasBackdropHeight) * AtlasBackdropHeight + Integer(TopPixel),
      AtlasBackdropWidth,
      Integer(BottomPixel) -
        (((Integer(BottomPixel) - Integer(TopPixel)) div AtlasBackdropHeight) * AtlasBackdropHeight + Integer(TopPixel)),
      SourceDC, 0, 0, SRCCOPY);
  WinProcs.BitBlt(DestinationDC,
    ((Integer(RightPixel) - Integer(LeftPixel)) div AtlasBackdropWidth) * AtlasBackdropWidth + Integer(LeftPixel),
    ((Integer(BottomPixel) - Integer(TopPixel)) div AtlasBackdropHeight) * AtlasBackdropHeight + Integer(TopPixel),
    Integer(RightPixel) -
      (((Integer(RightPixel) - Integer(LeftPixel)) div AtlasBackdropWidth) * AtlasBackdropWidth + Integer(LeftPixel)),
    Integer(BottomPixel) -
      (((Integer(BottomPixel) - Integer(TopPixel)) div AtlasBackdropHeight) * AtlasBackdropHeight + Integer(TopPixel)),
    SourceDC, 0, 0, SRCCOPY);
  PixelY := Integer(TopPixel) - 2;
  while PixelY <= Integer(BottomPixel) + 2 do
  begin
    PixelX := Integer(LeftPixel) - 1;
    while PixelX <= Integer(RightPixel) + 1 do
    begin
      OverviewPixelsToMapCell(PixelX, PixelY, CellX, CellY, PixelRemainderX, PixelRemainderY);
{$IFDEF WIN32}
      if GFX.IsValidMapPoint(CellX, CellY) then
{$ELSE}
      if GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@CellX)^) then
{$ENDIF}
        if MAP.TerrainBaseKindMap^[CellX, CellY] <> MAP.WaterTerrainKind then
          WinProcs.BitBlt(DestinationDC, PixelX - PixelRemainderX, PixelY - PixelRemainderY - 2,
            2, 2, SourceDC, AtlasX(CellX, CellY), AtlasY(CellX, CellY), SRCCOPY);
      PixelX := PixelX + 2;
    end;
    PixelY := PixelY + 2;
  end;
end;

{ ADDRESS: ENGLISH 0x001811b4 }
{ ADDRESS: ERWEITERT 0x001811b4 }
{ ADDRESS: MAIN 0x001711b4 }
procedure TUebersichtsmap2.DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetOwnershipReliefAtlasX,
    GetOwnershipReliefAtlasY);
end;

{ ADDRESS: ENGLISH 0x001811e1 }
{ ADDRESS: ERWEITERT 0x001811e1 }
{ ADDRESS: MAIN 0x001711e1 }
procedure TUebersichtsmap2.DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureReliefAtlasX,
    GetStructureReliefAtlasY);
end;

{ ADDRESS: ENGLISH 0x0018120e }
{ ADDRESS: ERWEITERT 0x0018120e }
{ ADDRESS: MAIN 0x0017120e }
procedure TUebersichtsmap2.DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetCoarseValuesAtlasX,
    GetCoarseValuesAtlasY);
end;

{ ADDRESS: ENGLISH 0x0018123b }
{ ADDRESS: ERWEITERT 0x0018123b }
{ ADDRESS: MAIN 0x0017123b }
procedure TUebersichtsmap2.DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureClassesAtlasX,
    GetStructureClassesAtlasY);
end;

{ ADDRESS: ENGLISH 0x00181268 }
{ ADDRESS: ERWEITERT 0x00181268 }
{ ADDRESS: MAIN 0x00171268 }
procedure TUebersichtsmap2.DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTileRatingAtlasX,
    GetTileRatingAtlasY);
end;

{ ADDRESS: ENGLISH 0x00181295 }
{ ADDRESS: ERWEITERT 0x00181295 }
{ ADDRESS: MAIN 0x00171295 }
procedure TUebersichtsmap2.DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTerrainReliefAtlasX,
    GetTerrainReliefAtlasY);
end;

{ ADDRESS: ENGLISH 0x001812c2 }
{ ADDRESS: ERWEITERT 0x001812c2 }
{ ADDRESS: MAIN 0x001712c2 }
procedure TUebersichtsmap2.DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureSlopeAtlasX,
    GetStructureSlopeAtlasY);
end;

{ ADDRESS: ENGLISH 0x001812ef }
{ ADDRESS: ERWEITERT 0x001812ef }
{ ADDRESS: MAIN 0x001712ef }
procedure TUebersichtsmap2.DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetOwnershipSlopeAtlasX,
    GetOwnershipSlopeAtlasY);
end;

{ ADDRESS: ENGLISH 0x0018131c }
{ ADDRESS: ERWEITERT 0x0018131c }
{ ADDRESS: MAIN 0x0017131c }
procedure TUebersichtsmap2.DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTerrainSlopeAtlasX,
    GetTerrainSlopeAtlasY);
end;

{$IFDEF PLUS}
function TUebersichtsmap2.HDOverviewOutline: TRect;
var
  HorizontalGrowth, VerticalGrowth, HorizontalInset, VerticalInset: Integer;
begin
  if MapFacing mod 2 = 0 then
  begin
    HorizontalGrowth := (HDMapWidth - MAP.DefaultMapViewportWidth) div 16;
    VerticalGrowth := (HDMapHeight - 404) div 16;
  end
  else
  begin
    HorizontalGrowth := (HDMapHeight - 404) div 8;
    VerticalGrowth := (HDMapWidth - MAP.DefaultMapViewportWidth) div 32;
  end;
  HorizontalInset := HorizontalGrowth div 2;
  VerticalInset := VerticalGrowth div 2;
  { Quarter turns swap or reverse the logical viewport offsets on the overview. }
  if MapScale > 1 then
    case MapFacing of
      0:
        begin
          HorizontalInset := HDColumnInset * 2;
          VerticalInset := HDRowInset;
        end;
      1:
        begin
          HorizontalInset := HorizontalGrowth - HDRowInset * 2;
          VerticalInset := HDColumnInset;
        end;
      2:
        begin
          HorizontalInset := HorizontalGrowth - HDColumnInset * 2;
          VerticalInset := VerticalGrowth - HDRowInset;
        end;
      3:
        begin
          HorizontalInset := HDRowInset * 2;
          VerticalInset := VerticalGrowth - HDColumnInset;
        end;
    end;
  with Result do
  begin
    Left := THauptschirm(MainScreenFormPtr).ScrollCoordinateX * 2 - 1 -
      Integer(MapScrollPixelX) - SOUND.OverviewOutlineGeometry[MapFacing, 6] - HorizontalInset;
    Top := THauptschirm(MainScreenFormPtr).ScrollCoordinateY -
      Integer(MapScrollPixelY) - SOUND.OverviewOutlineGeometry[MapFacing, 7] - VerticalInset;
    Right := Left + SOUND.OverviewOutlineGeometry[MapFacing, 0] + HorizontalGrowth;
    Bottom := Top + SOUND.OverviewOutlineGeometry[MapFacing, 1] + VerticalGrowth;
  end;
end;

procedure TUebersichtsmap2.CenterMainMapFromOverview(X, Y: Integer);
var
  Bounds: TRect;
begin
  with THauptschirm(MainScreenFormPtr) do
    if MapScale > 1 then
    begin
      Bounds := HDOverviewOutline;
      ScrollCoordinateX := (ScrollCoordinateX * 2 + X - Bounds.Left - (Bounds.Right - Bounds.Left) div 2) div 2;
      ScrollCoordinateY := ScrollCoordinateY + Y - Bounds.Top - (Bounds.Bottom - Bounds.Top) div 2;
    end
    else
    begin
      ScrollCoordinateX := (X - SOUND.OverviewOutlineGeometry[MapFacing, 8] + Integer(MapScrollPixelX)) div 2;
      ScrollCoordinateY := Y - SOUND.OverviewOutlineGeometry[MapFacing, 9] + Integer(MapScrollPixelY);
    end;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00181349 }
{ ADDRESS: ERWEITERT 0x00181349 }
{ ADDRESS: MAIN 0x00171349 }
procedure TUebersichtsmap2.DrawOverviewViewportOutline;
var
  SourceDC, DestinationDC: HDC;
{$IFDEF PLUS}
  Bounds: TRect;
  PreviousMode: Integer;
{$ENDIF}
begin
{$IFDEF PLUS}
  DestinationDC := KeptDC(MapBild.Canvas);
  SourceDC := KeptDC(ViewportOutlineBitmap.Canvas);
{$ELSE}
  DestinationDC := MapBild.Canvas.Handle;
  SourceDC := ViewportOutlineBitmap.Canvas.Handle;
{$ENDIF}
{$IFDEF PLUS}
  Bounds := HDOverviewOutline;
  PreviousMode := WinProcs.SetStretchBltMode(DestinationDC, COLORONCOLOR);
  with Bounds do
  begin
    WinProcs.StretchBlt(DestinationDC, Left, Top, Right - Left, Bottom - Top, SourceDC,
      SOUND.OverviewOutlineGeometry[MapFacing, 2], SOUND.OverviewOutlineGeometry[MapFacing, 3],
      SOUND.OverviewOutlineGeometry[MapFacing, 0], SOUND.OverviewOutlineGeometry[MapFacing, 1], SRCAND);
    WinProcs.StretchBlt(DestinationDC, Left, Top, Right - Left, Bottom - Top, SourceDC,
      SOUND.OverviewOutlineGeometry[MapFacing, 4], SOUND.OverviewOutlineGeometry[MapFacing, 5],
      SOUND.OverviewOutlineGeometry[MapFacing, 0], SOUND.OverviewOutlineGeometry[MapFacing, 1], SRCINVERT);
  end;
  WinProcs.SetStretchBltMode(DestinationDC, PreviousMode);
{$ELSE}
  WinProcs.BitBlt(DestinationDC,
    (THauptschirm(MainScreenFormPtr).ScrollCoordinateX * 2 - 1) -
      Integer(MapScrollPixelX) - SOUND.OverviewOutlineGeometry[MapFacing, 6],
    THauptschirm(MainScreenFormPtr).ScrollCoordinateY - Integer(MapScrollPixelY) -
      SOUND.OverviewOutlineGeometry[MapFacing, 7],
    SOUND.OverviewOutlineGeometry[MapFacing, 0], SOUND.OverviewOutlineGeometry[MapFacing, 1], SourceDC,
    SOUND.OverviewOutlineGeometry[MapFacing, 2], SOUND.OverviewOutlineGeometry[MapFacing, 3], SRCAND);
  WinProcs.BitBlt(DestinationDC,
    (THauptschirm(MainScreenFormPtr).ScrollCoordinateX * 2 - 1) -
      Integer(MapScrollPixelX) - SOUND.OverviewOutlineGeometry[MapFacing, 6],
    THauptschirm(MainScreenFormPtr).ScrollCoordinateY - Integer(MapScrollPixelY) -
      SOUND.OverviewOutlineGeometry[MapFacing, 7],
    SOUND.OverviewOutlineGeometry[MapFacing, 0], SOUND.OverviewOutlineGeometry[MapFacing, 1], SourceDC,
    SOUND.OverviewOutlineGeometry[MapFacing, 4], SOUND.OverviewOutlineGeometry[MapFacing, 5], SRCINVERT);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00181485 }
{ ADDRESS: ERWEITERT 0x00181485 }
{ ADDRESS: MAIN 0x00171485 }
procedure TUebersichtsmap2.EraseOverviewViewportOutline;
var
{$IFDEF PLUS}
  Bounds: TRect;
begin
  if Height = 0 then Exit;
  Bounds := HDOverviewOutline;
  with Bounds do
    if (Right > 0) and (Bottom > 0) and (Left < MapImageWidth) and (Top < MapImageHeight) then
      DrawOverviewPixels(GFX.MaxInt32(0, Left - 1), GFX.MaxInt32(0, Top - 1),
        GFX.MinInt32(Right, MapImageWidth), GFX.MinInt32(Bottom, MapImageHeight));
{$ELSE}
  OutlineX, OutlineY: Integer;
begin
  OutlineX := (THauptschirm(MainScreenFormPtr).ScrollCoordinateX * 2 - 1) -
    Integer(MapScrollPixelX) - SOUND.OverviewOutlineGeometry[MapFacing, 6];
  OutlineY := THauptschirm(MainScreenFormPtr).ScrollCoordinateY -
    Integer(MapScrollPixelY) - SOUND.OverviewOutlineGeometry[MapFacing, 7];
  DrawOverviewPixels(OutlineX - 1, OutlineY - 1,
    SOUND.OverviewOutlineGeometry[MapFacing, 0] + OutlineX, SOUND.OverviewOutlineGeometry[MapFacing, 1] + OutlineY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00181504 }
{ ADDRESS: ERWEITERT 0x00181504 }
{ ADDRESS: MAIN 0x00171504 }
procedure TUebersichtsmap2.RefreshOverviewMapArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskAllLayers, FirstCellX, FirstCellY, LastCellX, LastCellY, 0);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181534 }
{ ADDRESS: ERWEITERT 0x00181534 }
{ ADDRESS: MAIN 0x00171534 }
procedure TUebersichtsmap2.RefreshOverviewTileRatingArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
{$IFDEF PLUS}
  DARSTELL.NoteMapChange(FirstCellX, FirstCellY, LastCellX - FirstCellX + 1, LastCellY - FirstCellY + 1);
{$ENDIF}
  RedrawOverviewMapCellRect(OverviewMaskTileRatings, FirstCellX, FirstCellY, LastCellX, LastCellY, 0);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181564 }
{ ADDRESS: ERWEITERT 0x00181564 }
{ ADDRESS: MAIN 0x00171564 }
procedure TUebersichtsmap2.RefreshOverviewPlacementArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskOverlayLayers, FirstCellX, FirstCellY, LastCellX, LastCellY, 1);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181594 }
{ ADDRESS: ERWEITERT 0x00181594 }
{ ADDRESS: MAIN 0x00171594 }
procedure TUebersichtsmap2.RefreshOverviewRemovalArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskOverlayLayers, FirstCellX, FirstCellY, LastCellX, LastCellY, 1);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x001815c4 }
{ ADDRESS: ERWEITERT 0x001815c4 }
{ ADDRESS: MAIN 0x001715c4 }
procedure TUebersichtsmap2.RefreshOverviewCoarseValueArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskCoarseValues, FirstCellX, FirstCellY, LastCellX, LastCellY, 1);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x001815f4 }
{ ADDRESS: ERWEITERT 0x001815f4 }
{ ADDRESS: MAIN 0x001715f4 }
procedure TUebersichtsmap2.RefreshOverviewRouteArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskOverlayLayers, FirstCellX, FirstCellY, LastCellX, LastCellY, 1);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181624 }
{ ADDRESS: ERWEITERT 0x00181624 }
{ ADDRESS: MAIN 0x00171624 }
procedure TUebersichtsmap2.RefreshOverviewChangedArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskOverlayLayers, FirstCellX, FirstCellY, LastCellX, LastCellY, 1);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181654 }
{ ADDRESS: ERWEITERT 0x00181654 }
{ ADDRESS: MAIN 0x00171654 }
procedure TUebersichtsmap2.RefreshOverviewLayers1To4Area(FirstCellX, FirstCellY, LastCellX, LastCellY: Word);
begin
  RedrawOverviewMapCellRect(OverviewMaskLayers1To4, FirstCellX, FirstCellY, LastCellX, LastCellY, 1);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181684 }
{ ADDRESS: ERWEITERT 0x00181684 }
{ ADDRESS: MAIN 0x00171684 }
procedure TUebersichtsmap2.RedrawOverviewMapCellRect(LayerMask: Byte; FirstCellX, FirstCellY, LastCellX, LastCellY: Word;
  ExpandLayerBounds: Byte);
{$IFDEF WIN32}
var
  LeftPixel, TopPixel, RightPixel, BottomPixel, Expansion: Integer;
{$ENDIF}
begin
{$IFDEF WIN32}
  if (FirstCellX > LastCellX) or (FirstCellY > LastCellY) then Exit;
{$IFDEF PLUS}
  { Opening it draws all of it. }
  if Height = 0 then Exit;
{$ENDIF}
  Expansion := 0;
  if ExpandLayerBounds <> 0 then
    case LayerIndex of
      OverviewLayerCoarseValues: Expansion := CoarseMapEffectExtent;
      OverviewLayerStructureClasses: Expansion := Byte(StructureClassEffectExtent);
    end;
{$IFDEF PLUS}
  Inc(Expansion, 2); { a cell's size }
{$ENDIF}
  LeftPixel := MaxInt32(0, SmallInt(ProjectOverviewPixelX(FirstCellX, FirstCellY)) -
    (LastCellY - FirstCellY) * 2 - Expansion);
  TopPixel := MaxInt32(0, SmallInt(ProjectOverviewPixelY(FirstCellX, FirstCellY)) - Expansion);
  RightPixel := MinInt32(MapImageWidth, (LastCellY - FirstCellY) * 2 +
    SmallInt(ProjectOverviewPixelX(LastCellX, LastCellY)) + Expansion);
  BottomPixel := MinInt32(MapImageHeight,
    SmallInt(ProjectOverviewPixelY(LastCellX, LastCellY)) + 1 + Expansion);
  if (LeftPixel <= RightPixel) and (TopPixel <= BottomPixel) then
    RedrawOverviewPixelRect(LayerMask, LeftPixel, TopPixel, RightPixel, BottomPixel, 0);
{$ELSE}
  RedrawOverviewPixelRect(LayerMask,
    ProjectOverviewPixelX(FirstCellX, FirstCellY) - (LastCellY - FirstCellY) * 2,
    ProjectOverviewPixelY(FirstCellX, FirstCellY),
    (LastCellY - FirstCellY) * 2 + ProjectOverviewPixelX(LastCellX, LastCellY),
    ProjectOverviewPixelY(LastCellX, LastCellY) + 1,
    ExpandLayerBounds);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x001816fa }
{ ADDRESS: ERWEITERT 0x001816fa }
{ ADDRESS: MAIN 0x001716fa }
procedure TUebersichtsmap2.DrawOverviewPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  DrawOverviewPixelsForActiveLayer([OverviewLayerOwnership..OverviewLayerTerrain],
    LeftPixel, TopPixel, RightPixel, BottomPixel, 0);
end;

{ ADDRESS: ENGLISH 0x0018171b }
{ ADDRESS: ERWEITERT 0x0018171b }
{ ADDRESS: MAIN 0x0017171b }
procedure TUebersichtsmap2.DrawOverviewExposedPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word);
begin
  RedrawOverviewPixelsWithOutline([OverviewLayerOwnership..OverviewLayerTerrain],
    LeftPixel, TopPixel, RightPixel, BottomPixel, 0, 0);
end;

{ ADDRESS: ENGLISH 0x0018173e }
{ ADDRESS: ERWEITERT 0x0018173e }
{ ADDRESS: MAIN 0x0017173e }
procedure TUebersichtsmap2.RedrawOverviewPixelRect(LayerMask: Byte; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds: Byte);
begin
  RedrawOverviewPixelsWithOutline(TOverviewLayerMask(LayerMask), LeftPixel, TopPixel, RightPixel, BottomPixel,
    ExpandLayerBounds, 1);
end;

{ ADDRESS: ENGLISH 0x00181765 }
{ ADDRESS: ERWEITERT 0x00181765 }
{ ADDRESS: MAIN 0x00171765 }
procedure TUebersichtsmap2.RedrawOverviewPixelsWithOutline(Layers: TOverviewLayerMask;
  LeftPixel, TopPixel, RightPixel, BottomPixel: Word; ExpandLayerBounds, EraseOldOutline: Byte);
{$IFDEF PLUS}
var
  MapDC: HDC;
  SavedState: Integer;
{$ENDIF}
begin
  if LayerIndex in Layers then
  begin
{$IFDEF PLUS}
    { The outline has not moved, so that nothing outside these pixels needs drawing. }
    if EraseOldOutline <> 0 then
    begin
      MapDC := KeptDC(MapBild.Canvas);
      SavedState := WinProcs.SaveDC(MapDC);
      WinProcs.IntersectClipRect(MapDC, LeftPixel, TopPixel, RightPixel, BottomPixel);
      DrawOverviewPixelsForActiveLayer(Layers, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds);
      with HDOverviewOutline do
        if (Left < RightPixel) and (Top < BottomPixel) and (Right > LeftPixel) and (Bottom > TopPixel) then
          DrawOverviewViewportOutline;
      WinProcs.RestoreDC(MapDC, SavedState);
      Exit;
    end;
{$ENDIF}
    if EraseOldOutline <> 0 then
      EraseOverviewViewportOutline;
    DrawOverviewPixelsForActiveLayer(Layers, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds);
    DrawOverviewViewportOutline;
  end;
end;

{ ADDRESS: ENGLISH 0x001817cf }
{ ADDRESS: ERWEITERT 0x001817cf }
{ ADDRESS: MAIN 0x001717cf }
procedure TUebersichtsmap2.DrawOverviewPixelsForActiveLayer(Layers: TOverviewLayerMask;
  LeftPixel, TopPixel, RightPixel, BottomPixel: Word; ExpandLayerBounds: Byte);
begin
  if LayerIndex in Layers then
    if ReliefEnabled = 1 then
      case LayerIndex of
        OverviewLayerOwnership: DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerStructure: DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerCoarseValues:
          if ExpandLayerBounds <> 0 then
            DrawOverviewCoarseValues(LeftPixel - CoarseMapEffectExtent, TopPixel - CoarseMapEffectExtent,
              CoarseMapEffectExtent + RightPixel, CoarseMapEffectExtent + BottomPixel)
          else
            DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerStructureClasses:
          if ExpandLayerBounds <> 0 then
            DrawOverviewStructureClasses(LeftPixel - Byte(StructureClassEffectExtent),
              TopPixel - Byte(StructureClassEffectExtent), Byte(StructureClassEffectExtent) + RightPixel,
              Byte(StructureClassEffectExtent) + BottomPixel)
          else
            DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerTileRatings: DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerTerrain: DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel);
      end
    else
      case LayerIndex of
        OverviewLayerOwnership: DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerStructure: DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerCoarseValues:
          if ExpandLayerBounds <> 0 then
            DrawOverviewCoarseValues(LeftPixel - CoarseMapEffectExtent, TopPixel - CoarseMapEffectExtent,
              CoarseMapEffectExtent + RightPixel, CoarseMapEffectExtent + BottomPixel)
          else
            DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerStructureClasses:
          if ExpandLayerBounds <> 0 then
            DrawOverviewStructureClasses(LeftPixel - Byte(StructureClassEffectExtent),
              TopPixel - Byte(StructureClassEffectExtent), Byte(StructureClassEffectExtent) + RightPixel,
              Byte(StructureClassEffectExtent) + BottomPixel)
          else
            DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerTileRatings: DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel);
        OverviewLayerTerrain: DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel);
      end;
end;

{ ADDRESS: ENGLISH 0x00181a49 }
{ ADDRESS: ERWEITERT 0x00181a49 }
{ ADDRESS: MAIN 0x00171a49 }
procedure TUebersichtsmap2.RedrawWholeOverview;
begin
  RedrawOverviewPixelsWithOutline([OverviewLayerOwnership..OverviewLayerTerrain],
    0, 0, MapImageWidth, MapImageHeight, 0, 0);
end;

{ ADDRESS: ENGLISH 0x00181a6e }
{ ADDRESS: ERWEITERT 0x00181a6e }
{ ADDRESS: MAIN 0x00171a6e }
procedure TUebersichtsmap2.PanOverviewMap(DeltaX, DeltaY: Integer);
var
  DestinationDC: HDC;
begin
  DestinationDC := MapBild.Canvas.Handle;
  if Integer(MapScrollPixelX) + DeltaX > HorizontalScrollMaximum then
    DeltaX := HorizontalScrollMaximum - Integer(MapScrollPixelX)
  else if Integer(MapScrollPixelX) + DeltaX < HorizontalScrollMinimum then
    DeltaX := HorizontalScrollMinimum - Integer(MapScrollPixelX);
  if Integer(MapScrollPixelY) + DeltaY > VerticalScrollMaximum then
    DeltaY := VerticalScrollMaximum - Integer(MapScrollPixelY)
  else if Integer(MapScrollPixelY) + DeltaY < VerticalScrollMinimum then
    DeltaY := VerticalScrollMinimum - Integer(MapScrollPixelY);
  WinProcs.BitBlt(DestinationDC, Word(ClampNonNegative(-DeltaX)), Word(ClampNonNegative(-DeltaY)),
    MapImageWidth - Abs(DeltaX), MapImageHeight - Abs(DeltaY), DestinationDC,
    Word(ClampNonNegative(DeltaX)), Word(ClampNonNegative(DeltaY)), SRCCOPY);
  MapScrollPixelX := Integer(MapScrollPixelX) + DeltaX;
  MapScrollPixelY := Integer(MapScrollPixelY) + DeltaY;
  if DeltaX > 0 then
    DrawOverviewExposedPixels(MapImageWidth - DeltaX, 0, MapImageWidth, MapImageHeight);
  if DeltaX < 0 then
    DrawOverviewExposedPixels(0, 0, -DeltaX, MapImageHeight);
  if DeltaY > 0 then
    DrawOverviewExposedPixels(Word(ClampNonNegative(-DeltaX)), MapImageHeight - DeltaY,
      Word(LongInt(MapImageWidth) - ClampNonNegative(DeltaX)), MapImageHeight);
  if DeltaY < 0 then
    DrawOverviewExposedPixels(Word(ClampNonNegative(-DeltaX)), 0,
      Word(LongInt(MapImageWidth) - ClampNonNegative(DeltaX)), -DeltaY);
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00181c74 }
{ ADDRESS: ERWEITERT 0x00181c74 }
{ ADDRESS: MAIN 0x00171c74 }
procedure TUebersichtsmap2.UmschaltbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Button = mbLeft then
  begin
    if ReliefEnabled = 1 then
      SourceDC := PressedReliefToggleBitmap.Canvas.Handle
    else
      SourceDC := PressedSlopeToggleBitmap.Canvas.Handle;
    DestinationDC := Umschaltbild.Canvas.Handle;
    PressedControl := OverviewCtrlReliefToggle;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    Umschaltbild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
end;

{ ADDRESS: ENGLISH 0x00181d21 }
{ ADDRESS: ERWEITERT 0x00181d21 }
{ ADDRESS: MAIN 0x00171d21 }
procedure TUebersichtsmap2.UmschaltbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Button = mbLeft then
  begin
    if PressedControl = OverviewCtrlReliefToggle then
      if GFX.PointWithinBounds(X, Y, 0, 0, 16, 16) then
      begin
        if ReliefEnabled = 1 then
          ReliefEnabled := 0
        else
          ReliefEnabled := 1;
        RedrawWholeOverview;
        MapBild.Refresh;
      end;
    if ReliefEnabled = 1 then
      SourceDC := ReliefToggleBitmap.Canvas.Handle
    else
      SourceDC := SlopeToggleBitmap.Canvas.Handle;
    DestinationDC := Umschaltbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    Umschaltbild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    PressedControl := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00181e25 }
{ ADDRESS: ERWEITERT 0x00181e25 }
{ ADDRESS: MAIN 0x00171e25 }
procedure TUebersichtsmap2.SyncOverviewScrollThumbs;
begin
  SetOverviewVerticalThumb(MapScrollPixelY);
  SetOverviewHorizontalThumb(MapScrollPixelX);
end;

{ ADDRESS: ENGLISH 0x00181e4a }
{ ADDRESS: ERWEITERT 0x00181e4a }
{ ADDRESS: MAIN 0x00171e4a }
procedure TUebersichtsmap2.InitializeOverviewVerticalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Word);
begin
  VerticalScrollMinimum := MinimumScrollValue;
  VerticalScrollMaximum := MaximumScrollValue;
  VerticalScrollValue := ScrollValue;
  DrawOverviewVerticalThumb;
end;

{ ADDRESS: ENGLISH 0x00181e73 }
{ ADDRESS: ERWEITERT 0x00181e73 }
{ ADDRESS: MAIN 0x00171e73 }
procedure TUebersichtsmap2.SetOverviewVerticalThumb(Value: Word);
begin
  EraseOverviewVerticalThumb;
  VerticalScrollValue := Value;
  DrawOverviewVerticalThumb;
end;

{ ADDRESS: ENGLISH 0x00181e96 }
{ ADDRESS: ERWEITERT 0x00181e96 }
{ ADDRESS: MAIN 0x00171e96 }
function TUebersichtsmap2.GetOverviewVerticalThumbY: LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartY, TrackEndY, ThumbY: LongInt;
begin
  MinimumScrollValue := VerticalScrollMinimum;
  MaximumScrollValue := VerticalScrollMaximum;
  ScrollValue := VerticalScrollValue;
  TrackStartY := 16;
  TrackEndY := NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16 - 19;
  ThumbY := ((ScrollValue - MinimumScrollValue) * (TrackEndY - TrackStartY) +
      (MaximumScrollValue - MinimumScrollValue) * TrackStartY) div (MaximumScrollValue - MinimumScrollValue);
  GetOverviewVerticalThumbY := ThumbY;
end;

{ ADDRESS: ENGLISH 0x00181f52 }
{ ADDRESS: ERWEITERT 0x00181f52 }
{ ADDRESS: MAIN 0x00171f52 }
function TUebersichtsmap2.OverviewVerticalThumbYToScrollValue(ThumbY: LongInt): LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartY, TrackEndY, ThumbPixelY: LongInt;
begin
  MinimumScrollValue := VerticalScrollMinimum;
  MaximumScrollValue := VerticalScrollMaximum;
  ThumbPixelY := ThumbY;
  TrackStartY := 16;
  TrackEndY := NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16 - 19;
  ScrollValue := ((ThumbPixelY - TrackStartY) * (MaximumScrollValue - MinimumScrollValue) +
      (TrackEndY - TrackStartY) * MinimumScrollValue) div (TrackEndY - TrackStartY);
  OverviewVerticalThumbYToScrollValue := ScrollValue;
end;

{ ADDRESS: ENGLISH 0x0018200e }
{ ADDRESS: ERWEITERT 0x0018200e }
{ ADDRESS: MAIN 0x0017200e }
procedure TUebersichtsmap2.DrawOverviewVerticalThumb;
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
  DestinationDC := NSScrollbild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, Word(GetOverviewVerticalThumbY), 16, 19, SourceDC, 0, 16, SRCAND);
  WinProcs.BitBlt(DestinationDC, 0, Word(GetOverviewVerticalThumbY), 16, 19, SourceDC, 16, 16, SRCINVERT);
  NSScrollbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x001820a5 }
{ ADDRESS: ERWEITERT 0x001820a5 }
{ ADDRESS: MAIN 0x001720a5 }
procedure TUebersichtsmap2.EraseOverviewVerticalThumb;
begin
  if LayoutIndex = OverviewLayoutLarge then
    RestoreOverviewControlBitmap(NSScrollbild, OverviewCtrlVerticalTrack, LargeVerticalScrollBitmap)
  else
    RestoreOverviewControlBitmap(NSScrollbild, OverviewCtrlVerticalTrack, SmallVerticalScrollBitmap);
end;

{ ADDRESS: ENGLISH 0x001820f2 }
{ ADDRESS: ERWEITERT 0x001820f2 }
{ ADDRESS: MAIN 0x001720f2 }
procedure TUebersichtsmap2.StepOverviewVerticalScroll(ScrollDelta: Integer);
var
  NewScrollValue: Integer;
begin
  NewScrollValue := VerticalScrollValue + ScrollDelta;
  if NewScrollValue < VerticalScrollMinimum then
    NewScrollValue := VerticalScrollMinimum
  else if NewScrollValue > VerticalScrollMaximum then
    NewScrollValue := VerticalScrollMaximum;
  EraseOverviewVerticalThumb;
  VerticalScrollValue := NewScrollValue;
  DrawOverviewVerticalThumb;
  PanOverviewMap(0, VerticalScrollValue - Integer(MapScrollPixelY));
end;

{ ADDRESS: ENGLISH 0x0018216e }
{ ADDRESS: ERWEITERT 0x0018216e }
{ ADDRESS: MAIN 0x0017216e }
procedure TUebersichtsmap2.NSScrolltimerTimer(Sender: TObject);
begin
  case Word(NSScrolltimer.Tag) of
    OverviewScrollNone: ;
    OverviewScrollLineBack: StepOverviewVerticalScroll(-5);
    OverviewScrollPageBack: StepOverviewVerticalScroll(-30);
    OverviewScrollPageForward: StepOverviewVerticalScroll(30);
    OverviewScrollLineForward: StepOverviewVerticalScroll(5);
  end;
end;

{ ADDRESS: ENGLISH 0x001821c7 }
{ ADDRESS: ERWEITERT 0x001821c7 }
{ ADDRESS: MAIN 0x001721c7 }
procedure TUebersichtsmap2.StartOverviewVerticalScroll(Direction: Integer);
begin
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Tag := Direction;
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Enabled := True;
  ActorFrameEnabled := 0;
end;

{ ADDRESS: ENGLISH 0x001821fa }
{ ADDRESS: ERWEITERT 0x001821fa }
{ ADDRESS: MAIN 0x001721fa }
procedure TUebersichtsmap2.StopOverviewVerticalScroll;
begin
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Tag := 0;
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Enabled := False;
  ActorFrameEnabled := 1;
end;

{ ADDRESS: ENGLISH 0x0018222b }
{ ADDRESS: ERWEITERT 0x0018222b }
{ ADDRESS: MAIN 0x0017222b }
procedure TUebersichtsmap2.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Y < 16 then
  begin
    SourceDC := TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).Canvas.Handle;
    DestinationDC := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    ScrollUpPressed := 1;
    NSScrollbild.Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewVerticalScroll(-5);
    StartOverviewVerticalScroll(OverviewScrollLineBack);
  end
  else if NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16 <= Y then
  begin
    SourceDC := TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).Canvas.Handle;
    DestinationDC := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, NSScrollbild.{$IFDEF PLUS}Picture.{$ENDIF}Height - 16,
      16, 16, SourceDC, 0, 0, SRCCOPY);
    ScrollDownPressed := 1;
    NSScrollbild.Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewVerticalScroll(5);
    StartOverviewVerticalScroll(OverviewScrollLineForward);
  end
  else if Y < GetOverviewVerticalThumbY then
  begin
    StepOverviewVerticalScroll(-30);
    PlaySoundEffect(SoundButtonMid);
    StartOverviewVerticalScroll(OverviewScrollPageBack);
  end
  else if Y > GetOverviewVerticalThumbY + 15 then
  begin
    StepOverviewVerticalScroll(30);
    PlaySoundEffect(SoundButtonMid);
    StartOverviewVerticalScroll(OverviewScrollPageForward);
  end
  else
  begin
    VerticalThumbGrabY := Y - GetOverviewVerticalThumbY;
    PlaySoundEffect(SoundButtonMid);
    DraggingVerticalThumb := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x00182421 }
{ ADDRESS: ERWEITERT 0x00182421 }
{ ADDRESS: MAIN 0x00172421 }
procedure TUebersichtsmap2.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbPixelY: Integer;
begin
  if ssLeft in Shift then
    if DraggingVerticalThumb <> 0 then
    begin
      ThumbPixelY := Y - Integer(VerticalThumbGrabY);
      if ThumbPixelY < 0 then
        ThumbPixelY := 0
{$IFDEF PLUS}
      else if NSScrollbild.Picture.Height - 14 < ThumbPixelY then
        ThumbPixelY := NSScrollbild.Picture.Height - 14;
{$ELSE}
      else if NSScrollbild.Height - 14 < ThumbPixelY then
        ThumbPixelY := NSScrollbild.Height - 14;
{$ENDIF}
      StepOverviewVerticalScroll(Integer(OverviewVerticalThumbYToScrollValue(ThumbPixelY) - Integer(MapScrollPixelY)));
    end;
end;

{ ADDRESS: ENGLISH 0x001824a1 }
{ ADDRESS: ERWEITERT 0x001824a1 }
{ ADDRESS: MAIN 0x001724a1 }
procedure TUebersichtsmap2.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLong: LongInt;
begin
  if ScrollDownPressed <> 0 then
  begin
    if LayoutIndex = OverviewLayoutLarge then
      RestoreOverviewControlBitmap(NSScrollbild, OverviewCtrlScrollDown, LargeVerticalScrollBitmap)
    else
      RestoreOverviewControlBitmap(NSScrollbild, OverviewCtrlScrollDown, SmallVerticalScrollBitmap);
    ScrollDownPressed := 0;
    NSScrollbild.Refresh;
  end;
  if ScrollUpPressed <> 0 then
  begin
    if LayoutIndex = OverviewLayoutLarge then
      RestoreOverviewControlBitmap(NSScrollbild, OverviewCtrlScrollUp, LargeVerticalScrollBitmap)
    else
      RestoreOverviewControlBitmap(NSScrollbild, OverviewCtrlScrollUp, SmallVerticalScrollBitmap);
    ScrollUpPressed := 0;
    NSScrollbild.Refresh;
  end;
  DraggingVerticalThumb := 0;
  StopOverviewVerticalScroll;
end;

{ ADDRESS: ENGLISH 0x0018257f }
{ ADDRESS: ERWEITERT 0x0018257f }
{ ADDRESS: MAIN 0x0017257f }
procedure TUebersichtsmap2.InitializeOverviewHorizontalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Integer);
begin
  HorizontalScrollMinimum := MinimumScrollValue;
  HorizontalScrollMaximum := MaximumScrollValue;
  HorizontalScrollValue := ScrollValue;
  DrawOverviewHorizontalThumb;
end;

{ ADDRESS: ENGLISH 0x001825a8 }
{ ADDRESS: ERWEITERT 0x001825a8 }
{ ADDRESS: MAIN 0x001725a8 }
procedure TUebersichtsmap2.SetOverviewHorizontalThumb(Value: Integer);
begin
  EraseOverviewHorizontalThumb;
  HorizontalScrollValue := Value;
  DrawOverviewHorizontalThumb;
end;

{ ADDRESS: ENGLISH 0x001825cb }
{ ADDRESS: ERWEITERT 0x001825cb }
{ ADDRESS: MAIN 0x001725cb }
function TUebersichtsmap2.GetOverviewHorizontalThumbX: LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbX: LongInt;
begin
  MinimumScrollValue := HorizontalScrollMinimum;
  MaximumScrollValue := HorizontalScrollMaximum;
  ScrollValue := HorizontalScrollValue;
  TrackStartX := 16;
  TrackEndX := Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHorizontalTrack].Right) -
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHorizontalTrack].Left) + 1;
  ThumbX := ((ScrollValue - MinimumScrollValue) * (TrackEndX - TrackStartX) +
      (MaximumScrollValue - MinimumScrollValue) * TrackStartX) div (MaximumScrollValue - MinimumScrollValue);
  GetOverviewHorizontalThumbX := ThumbX;
end;

{ ADDRESS: ENGLISH 0x001826a8 }
{ ADDRESS: ERWEITERT 0x001826a8 }
{ ADDRESS: MAIN 0x001726a8 }
function TUebersichtsmap2.OverviewHorizontalThumbXToScrollValue(ThumbX: LongInt): LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbPixelX: LongInt;
begin
  MinimumScrollValue := HorizontalScrollMinimum;
  MaximumScrollValue := HorizontalScrollMaximum;
  ThumbPixelX := ThumbX;
  TrackStartX := 16;
  TrackEndX := Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHorizontalTrack].Right) -
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHorizontalTrack].Left) + 1;
  ScrollValue := ((ThumbPixelX - TrackStartX) * (MaximumScrollValue - MinimumScrollValue) +
      (TrackEndX - TrackStartX) * MinimumScrollValue) div (TrackEndX - TrackStartX);
  OverviewHorizontalThumbXToScrollValue := ScrollValue;
end;

{ ADDRESS: ENGLISH 0x00182785 }
{ ADDRESS: ERWEITERT 0x00182785 }
{ ADDRESS: MAIN 0x00172785 }
procedure TUebersichtsmap2.DrawOverviewHorizontalThumb;
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Menubild).Handle;
{$ELSE}
  DestinationDC := Menubild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, Word(GetOverviewHorizontalThumbX), 0, 20, 16, SourceDC, 0, 0, SRCAND);
  WinProcs.BitBlt(DestinationDC, Word(GetOverviewHorizontalThumbX), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
  Menubild.Refresh;
end;

{ ADDRESS: ENGLISH 0x0018281c }
{ ADDRESS: ERWEITERT 0x0018281c }
{ ADDRESS: MAIN 0x0017281c }
procedure TUebersichtsmap2.EraseOverviewHorizontalThumb;
begin
  if LayoutIndex = OverviewLayoutLarge then
    RestoreOverviewControlBitmap(Menubild, OverviewCtrlHorizontalTrack, LargeMenuBitmap)
  else
    RestoreOverviewControlBitmap(Menubild, OverviewCtrlHorizontalTrack, SmallMenuBitmap);
end;

{ ADDRESS: ENGLISH 0x00182869 }
{ ADDRESS: ERWEITERT 0x00182869 }
{ ADDRESS: MAIN 0x00172869 }
procedure TUebersichtsmap2.StepOverviewHorizontalScroll(ScrollDelta: Integer);
var
  NewScrollValue: Integer;
begin
  NewScrollValue := HorizontalScrollValue + ScrollDelta;
  if NewScrollValue < HorizontalScrollMinimum then
    NewScrollValue := HorizontalScrollMinimum
  else if NewScrollValue > HorizontalScrollMaximum then
    NewScrollValue := HorizontalScrollMaximum;
  EraseOverviewHorizontalThumb;
  HorizontalScrollValue := NewScrollValue;
  DrawOverviewHorizontalThumb;
  PanOverviewMap(HorizontalScrollValue - Integer(MapScrollPixelX), 0);
end;

{ ADDRESS: ENGLISH 0x001828e5 }
{ ADDRESS: ERWEITERT 0x001828e5 }
{ ADDRESS: MAIN 0x001728e5 }
procedure TUebersichtsmap2.WOScrolltimerTimer(Sender: TObject);
begin
  case Word(WOScrolltimer.Tag) of
    OverviewScrollNone: ;
    OverviewScrollLineBack: StepOverviewHorizontalScroll(-5);
    OverviewScrollPageBack: StepOverviewHorizontalScroll(-30);
    OverviewScrollPageForward: StepOverviewHorizontalScroll(30);
    OverviewScrollLineForward: StepOverviewHorizontalScroll(5);
  end;
end;

{ ADDRESS: ENGLISH 0x0018293e }
{ ADDRESS: ERWEITERT 0x0018293e }
{ ADDRESS: MAIN 0x0017293e }
procedure TUebersichtsmap2.StartOverviewHorizontalScroll(Direction: Integer);
begin
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Tag := Direction;
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Enabled := True;
  ActorFrameEnabled := 0;
end;

{ ADDRESS: ENGLISH 0x00182971 }
{ ADDRESS: ERWEITERT 0x00182971 }
{ ADDRESS: MAIN 0x00172971 }
procedure TUebersichtsmap2.StopOverviewHorizontalScroll;
begin
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Tag := 0;
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Enabled := False;
  ActorFrameEnabled := 1;
end;

{ ADDRESS: ENGLISH 0x001829a2 }
{ ADDRESS: ERWEITERT 0x001829a2 }
{ ADDRESS: MAIN 0x001729a2 }
procedure TUebersichtsmap2.MenubildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Button <> mbLeft then Exit;
  if HitTestOverviewControl(X, Y, OverviewCtrlScrollLeft) <> 0 then
  begin
    SourceDC := TBitmap(LeftScrollPressedBitmap).Canvas.Handle;
{$IFDEF PLUS}
    DestinationDC := LogicalCanvas(Menubild).Handle;
{$ELSE}
    DestinationDC := Menubild.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    PressedControl := OverviewCtrlScrollLeft;
    Menubild.Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewHorizontalScroll(-5);
    StartOverviewHorizontalScroll(OverviewScrollLineBack);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlScrollRight) <> 0 then
  begin
    SourceDC := TBitmap(RightScrollPressedBitmap).Canvas.Handle;
{$IFDEF PLUS}
    DestinationDC := LogicalCanvas(Menubild).Handle;
{$ELSE}
    DestinationDC := Menubild.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC, LayoutControlBounds^[LayoutIndex, OverviewCtrlScrollRight].Left,
      0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    PressedControl := OverviewCtrlScrollRight;
    Menubild.Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewHorizontalScroll(5);
    StartOverviewHorizontalScroll(OverviewScrollLineForward);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlHorizontalTrack) <> 0 then
  begin
    if X < GetOverviewHorizontalThumbX then
    begin
      StepOverviewHorizontalScroll(-30);
      PlaySoundEffect(SoundButtonMid);
      StartOverviewHorizontalScroll(OverviewScrollPageBack);
    end
    else if X > GetOverviewHorizontalThumbX + 15 then
    begin
      StepOverviewHorizontalScroll(30);
      PlaySoundEffect(SoundButtonMid);
      StartOverviewHorizontalScroll(OverviewScrollPageForward);
    end
    else
    begin
      HorizontalThumbGrabX := X - GetOverviewHorizontalThumbX;
      PlaySoundEffect(SoundButtonMid);
      PressedControl := OverviewCtrlHorizontalTrack;
    end;
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlLayerOwnership) <> 0 then
  begin
    PressedControl := OverviewCtrlLayerOwnership;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlLayerStructure) <> 0 then
  begin
    PressedControl := OverviewCtrlLayerStructure;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlLayerCoarseValues) <> 0 then
  begin
    PressedControl := OverviewCtrlLayerCoarseValues;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlLayerStructureClasses) <> 0 then
  begin
    PressedControl := OverviewCtrlLayerStructureClasses;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlLayerTileRatings) <> 0 then
  begin
    PressedControl := OverviewCtrlLayerTileRatings;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, OverviewCtrlCloseButton) <> 0 then
  begin
    SourceDC := PressedMenuAtlas.Canvas.Handle;
{$IFDEF PLUS}
    DestinationDC := LogicalCanvas(Menubild).Handle;
{$ELSE}
    DestinationDC := Menubild.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC,
      LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Left,
      LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Top,
      LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Right -
        LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Left,
      LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Bottom -
        LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Top + 1,
      SourceDC,
      LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Left -
        LayoutControlBounds^[LayoutIndex, OverviewCtrlLayerOwnership].Left, 0, SRCCOPY);
    DrawOverviewCloseCaption;
    PressedControl := OverviewCtrlCloseButton;
    Menubild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
end;

{ ADDRESS: ENGLISH 0x00182e01 }
{ ADDRESS: ERWEITERT 0x00182e01 }
{ ADDRESS: MAIN 0x00172e01 }
procedure TUebersichtsmap2.MenubildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbPixelX, NewScrollValue: Integer;
  UnusedFrameWord: Integer;
begin
  if ssLeft in Shift then
    if PressedControl = OverviewCtrlHorizontalTrack then
    begin
      ThumbPixelX := X - HorizontalThumbGrabX;
      if ThumbPixelX < 0 then
        ThumbPixelX := 0
      else if Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHorizontalTrack].Right) - 14 < ThumbPixelX then
        ThumbPixelX := Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHorizontalTrack].Right) - 14;
      NewScrollValue := Integer(OverviewHorizontalThumbXToScrollValue(ThumbPixelX));
      StepOverviewHorizontalScroll(NewScrollValue - Integer(MapScrollPixelX));
    end;
end;

{ ADDRESS: ENGLISH 0x00182e99 }
{ ADDRESS: ERWEITERT 0x00182e99 }
{ ADDRESS: MAIN 0x00172e99 }
procedure TUebersichtsmap2.MenubildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLong: LongInt;
begin
  case PressedControl of
    OverviewCtrlScrollLeft:
      begin
        if LayoutIndex = OverviewLayoutLarge then
          RestoreOverviewControlBitmap(Menubild, OverviewCtrlScrollLeft, LargeMenuBitmap)
        else
          RestoreOverviewControlBitmap(Menubild, OverviewCtrlScrollLeft, SmallMenuBitmap);
        Menubild.Refresh;
      end;
    OverviewCtrlScrollRight:
      begin
        if LayoutIndex = OverviewLayoutLarge then
          RestoreOverviewControlBitmap(Menubild, OverviewCtrlScrollRight, LargeMenuBitmap)
        else
          RestoreOverviewControlBitmap(Menubild, OverviewCtrlScrollRight, SmallMenuBitmap);
        Menubild.Refresh;
      end;
    OverviewCtrlLayerOwnership..OverviewCtrlLayerTileRatings:
      if HitTestOverviewControl(X, Y, PressedControl) <> 0 then
        SelectOverviewLayer(PressedControl);
    OverviewCtrlCloseButton:
      begin
        if LayoutIndex = OverviewLayoutLarge then
          RestoreOverviewControlBitmap(Menubild, OverviewCtrlCloseButton, LargeMenuBitmap)
        else
          RestoreOverviewControlBitmap(Menubild, OverviewCtrlCloseButton, SmallMenuBitmap);
        DrawOverviewCloseCaption;
        Menubild.Refresh;
        PlaySoundEffect(SoundButtonLow);
        if HitTestOverviewControl(X, Y, PressedControl) <> 0 then
          CloseOverviewWindow;
      end;
  end;
  PressedControl := 0;
  StopOverviewHorizontalScroll;
end;

{ ADDRESS: ENGLISH 0x0018303e }
{ ADDRESS: ERWEITERT 0x0018303e }
{ ADDRESS: MAIN 0x0017303e }
procedure TUebersichtsmap2.SelectOverviewLayer(ControlIndex: ShortInt);
var
  DestinationDC, SourceDC: HDC;
begin
  if ControlIndex <> OverviewNoLayerControl then
    if SelectedLayerControl = ControlIndex then
    begin
      SelectedLayerControl := OverviewNoLayerControl;
      LayerIndex := OverviewLayerTerrain;
    end
    else
    begin
      SelectedLayerControl := ControlIndex;
      case ControlIndex of
        OverviewCtrlLayerOwnership: LayerIndex := OverviewLayerOwnership;
        OverviewCtrlLayerStructure: LayerIndex := OverviewLayerStructure;
        OverviewCtrlLayerCoarseValues: LayerIndex := OverviewLayerCoarseValues;
        OverviewCtrlLayerStructureClasses: LayerIndex := OverviewLayerStructureClasses;
        OverviewCtrlLayerTileRatings: LayerIndex := OverviewLayerTileRatings;
      end;
    end;
  if LayoutIndex = OverviewLayoutLarge then
    RestoreOverviewControlBitmap(Menubild, OverviewCtrlLayerBar, LargeMenuBitmap)
  else
    RestoreOverviewControlBitmap(Menubild, OverviewCtrlLayerBar, SmallMenuBitmap);
  if SelectedLayerControl <> OverviewNoLayerControl then
  begin
    SourceDC := PressedMenuAtlas.Canvas.Handle;
{$IFDEF PLUS}
    DestinationDC := LogicalCanvas(Menubild).Handle;
{$ELSE}
    DestinationDC := Menubild.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC, LayoutControlBounds^[LayoutIndex, SelectedLayerControl].Left,
      LayoutControlBounds^[LayoutIndex, SelectedLayerControl].Top, 32, 32, SourceDC,
      PressedLayerAtlasBounds^[SelectedLayerControl].Left,
      PressedLayerAtlasBounds^[SelectedLayerControl].Top, SRCCOPY);
  end;
  Menubild.Refresh;
  RedrawWholeOverview;
  MapBild.Refresh;
end;

{ ADDRESS: ENGLISH 0x001831f8 }
{ ADDRESS: ERWEITERT 0x001831f8 }
{ ADDRESS: MAIN 0x001731f8 }
procedure TUebersichtsmap2.RestoreOverviewControlBitmap(var Image: TImage; ControlIndex: ShortInt; var Bitmap: TBitmap);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  SourceDC := Bitmap.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, LayoutControlBounds^[LayoutIndex, ControlIndex].Left,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Top,
    Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Right) -
      Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Left) + 1,
    Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Bottom) -
      Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Top) + 1, SourceDC,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Left,
    LayoutControlBounds^[LayoutIndex, ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00183363 }
{ ADDRESS: ERWEITERT 0x00183363 }
{ ADDRESS: MAIN 0x00173363 }
procedure TUebersichtsmap2.SetOverviewImageBounds(Image: TImage; ControlIndex: ShortInt);
begin
  Image.Width := Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Right) -
    Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Left) + 1;
  Image.Height := Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Bottom) -
    Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Top) + 1;
  Image.Left := Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Left);
  Image.Top := Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Top);
{$IFDEF PLUS}
  if (Image = Ueberschriftbild) or (Image = Menubild) then
    PrepareScaledBitmap(Image);
  ScaleChild(Image);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0018346a }
{ ADDRESS: ERWEITERT 0x0018346a }
{ ADDRESS: MAIN 0x0017346a }
procedure TUebersichtsmap2.CopyOverviewImageBackground(var Image: TImage; ControlIndex: ShortInt; var Bitmap: TBitmap);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Image).Handle;
{$ELSE}
  DestinationDC := Image.Canvas.Handle;
{$ENDIF}
  SourceDC := Bitmap.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0,
    Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Right) -
      Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Left) + 1,
    Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Bottom) -
      Integer(LayoutControlBounds^[LayoutIndex, ControlIndex].Top) + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00183553 }
{ ADDRESS: ERWEITERT 0x00183553 }
{ ADDRESS: MAIN 0x00173553 }
procedure TUebersichtsmap2.LayoutOverviewControls;
begin
  SetOverviewImageBounds(MapBild, OverviewCtrlMap);
  SetOverviewImageBounds(Ueberschriftbild, OverviewCtrlHeading);
  SetOverviewImageBounds(NSScrollbild, OverviewCtrlVerticalScroll);
  SetOverviewImageBounds(Umschaltbild, OverviewCtrlReliefToggle);
  SetOverviewImageBounds(Menubild, OverviewCtrlMenu);
  MapImageHeight := Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Bottom) -
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Top) + 1;
  MapImageWidth := Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Right) -
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Left) + 1;
  MapScrollPixelY := GFX.MinInt32(Integer(MapScrollPixelY), OverviewCanvasHeight - MapImageHeight);
  MapScrollPixelX := GFX.MinInt32(Integer(MapScrollPixelX), OverviewCanvasWidth - MapImageWidth);
  InitializeOverviewVerticalScroll(0, OverviewCanvasHeight - MapImageHeight, MapScrollPixelY);
  InitializeOverviewHorizontalScroll(0, OverviewCanvasWidth - MapImageWidth, MapScrollPixelX);
  if LayoutIndex = OverviewLayoutLarge then
  begin
    CopyOverviewImageBackground(Ueberschriftbild, OverviewCtrlHeading, LargeHeadingBitmap);
    CopyOverviewImageBackground(NSScrollbild, OverviewCtrlVerticalScroll, LargeVerticalScrollBitmap);
    CopyOverviewImageBackground(Menubild, OverviewCtrlMenu, LargeMenuBitmap);
  end
  else
  begin
    CopyOverviewImageBackground(Ueberschriftbild, OverviewCtrlHeading, SmallHeadingBitmap);
    CopyOverviewImageBackground(NSScrollbild, OverviewCtrlVerticalScroll, SmallVerticalScrollBitmap);
    CopyOverviewImageBackground(Menubild, OverviewCtrlMenu, SmallMenuBitmap);
  end;
  if ReliefEnabled = 1 then
    CopyOverviewImageBackground(Umschaltbild, OverviewCtrlReliefToggle, ReliefToggleBitmap)
  else
    CopyOverviewImageBackground(Umschaltbild, OverviewCtrlReliefToggle, SlopeToggleBitmap);
  DrawOverviewCloseCaption;
  GFX.DrawBitmapText(Ueberschriftbild, GFX.FontBody, 0, 2,
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHeading].Right), 1,
    TextAlignCenter, PString(HeadingCaption)^);
end;

{ ADDRESS: ENGLISH 0x001837f5 }
{ ADDRESS: ERWEITERT 0x001837f5 }
{ ADDRESS: MAIN 0x001737f5 }
procedure TUebersichtsmap2.MapBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLong: LongInt;
  CursorPos: TPoint;
begin
  if Shift = [ssLeft] then
  begin
    EraseOverviewViewportOutline;
{$IFDEF PLUS}
    CenterMainMapFromOverview(X, Y);
{$ELSE}
    X := X - SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 8];
    Y := Y - SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 9];
    THauptschirm(MAP.MainScreenFormPtr).ScrollCoordinateX :=
      (X + Integer(MapScrollPixelX)) div 2;
    THauptschirm(MAP.MainScreenFormPtr).ScrollCoordinateY :=
      Y + Integer(MapScrollPixelY);
    { kept: X and Y are not read again, but dropping this restore changes the generated code. }
    X := SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 8] + X;
    Y := SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 9] + Y;
{$ENDIF}
    DrawOverviewViewportOutline;
    MapBild.Refresh;
    THauptschirm(MAP.MainScreenFormPtr).RefreshMainMapScrollbars;
    THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
  end
  else if Shift = [ssRight] then
  begin
{$IFDEF PLUS}
    PanOverviewMap(X - MapImageWidth div 2, Y - MapImageHeight div 2);
{$ELSE}
    PanAnchorX := TUebersichtsmap2(MAP.OverviewMapFormPtr).Left + MapBild.Left +
      (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Right) -
        Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Left)) div 2;
    PanAnchorY := TUebersichtsmap2(MAP.OverviewMapFormPtr).Top + MapBild.Top +
      (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Bottom) -
        Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlMap].Top)) div 2;
    WinProcs.GetCursorPos(CursorPos);
    PanOverviewMap(-PanAnchorX + CursorPos.X, -PanAnchorY + CursorPos.Y);
{$ENDIF}
    SyncOverviewScrollThumbs;
    MapBild.Refresh;
  end;
end;

{ ADDRESS: ENGLISH 0x001839b1 }
{ ADDRESS: ERWEITERT 0x001839b1 }
{ ADDRESS: MAIN 0x001739b1 }
procedure TUebersichtsmap2.MapBildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLongA, UnusedFrameLongB: LongInt;
begin
  if X < 0 then Exit;
  if X > {$IFDEF PLUS}MapImageWidth{$ELSE}MapBild.Width{$ENDIF} then Exit;
  if Y < 0 then Exit;
  if Y > {$IFDEF PLUS}MapImageHeight{$ELSE}MapBild.Height{$ENDIF} then Exit;
  if Shift <> [ssLeft] then Exit;
  EraseOverviewViewportOutline;
{$IFDEF PLUS}
  CenterMainMapFromOverview(X, Y);
{$ELSE}
  X := X - SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 8];
  Y := Y - SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 9];
  THauptschirm(MAP.MainScreenFormPtr).ScrollCoordinateX :=
    (X + Integer(MapScrollPixelX)) div 2;
  THauptschirm(MAP.MainScreenFormPtr).ScrollCoordinateY :=
    Y + Integer(MapScrollPixelY);
  { kept: X and Y are not read again, but dropping this restore changes the generated code. }
  X := SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 8] + X;
  Y := SOUND.OverviewOutlineGeometry[DATEN.MapFacing, 9] + Y;
{$ENDIF}
  DrawOverviewViewportOutline;
  MapBild.Refresh;
  THauptschirm(MAP.MainScreenFormPtr).RefreshMainMapScrollbars;
  THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
end;

{ ADDRESS: ENGLISH 0x00183aab }
{ ADDRESS: ERWEITERT 0x00183aab }
{ ADDRESS: MAIN 0x00173aab }
procedure TUebersichtsmap2.MapBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
end;

{ ADDRESS: ENGLISH 0x00183ac3 }
{ ADDRESS: ERWEITERT 0x00183ac3 }
{ ADDRESS: MAIN 0x00173ac3 }
procedure TUebersichtsmap2.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  DestinationDC, SourceDC: HDC;
begin
  if Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHeadingClose].Right) >= X then
  begin
    if ssLeft in Shift then
    begin
      PressedControl := OverviewCtrlHeadingClose;
      SourceDC := TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
{$IFDEF PLUS}
      DestinationDC := LogicalCanvas(Ueberschriftbild).Handle;
{$ELSE}
      DestinationDC := Ueberschriftbild.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      Ueberschriftbild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end
  else if Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlHeadingResize].Left) <= X then
  begin
    if ssLeft in Shift then
    begin
      PressedControl := OverviewCtrlHeadingResize;
      if LayoutIndex = OverviewLayoutLarge then
        SourceDC := SmallPressedHeadingBitmap.Canvas.Handle
      else
        SourceDC := LargePressedHeadingBitmap.Canvas.Handle;
{$IFDEF PLUS}
      DestinationDC := LogicalCanvas(Ueberschriftbild).Handle;
{$ELSE}
      DestinationDC := Ueberschriftbild.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(DestinationDC, LayoutControlBounds^[LayoutIndex, OverviewCtrlHeadingResize].Left,
        0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      Ueberschriftbild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end
  else
  begin
    PressedControl := OverviewCtrlHeading;
    WinProcs.GetCursorPos(HeadingDragOffset);
    HeadingDragOffset.X := HeadingDragOffset.X - TUebersichtsmap2(MAP.OverviewMapFormPtr).Left;
    HeadingDragOffset.Y := HeadingDragOffset.Y - TUebersichtsmap2(MAP.OverviewMapFormPtr).Top;
    TUebersichtsmap2(MAP.OverviewMapFormPtr).ClientHeight := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    HeadingDoubleClick := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x00183c9b }
{ ADDRESS: ERWEITERT 0x00183c9b }
{ ADDRESS: MAIN 0x00173c9b }
procedure TUebersichtsmap2.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if ssLeft in Shift then
    if PressedControl = OverviewCtrlHeading then
    begin
      WinProcs.GetCursorPos(HeadingDragCursor);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(HeadingDragCursor.X - HeadingDragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(HeadingDragCursor.Y - HeadingDragOffset.Y))));
    end;
end;

{ ADDRESS: ENGLISH 0x00183d2b }
{ ADDRESS: ERWEITERT 0x00183d2b }
{ ADDRESS: MAIN 0x00173d2b }
procedure TUebersichtsmap2.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PressedControl = OverviewCtrlHeadingClose then
  begin
    RestoreOverviewControlBitmap(Ueberschriftbild, OverviewCtrlHeadingClose, SmallHeadingBitmap);
    Ueberschriftbild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if HitTestOverviewControl(X, Y, OverviewCtrlHeadingClose) <> 0 then
      CloseOverviewWindow;
  end
  else if PressedControl = OverviewCtrlHeadingResize then
  begin
    if LayoutIndex = OverviewLayoutLarge then
      RestoreOverviewControlBitmap(Ueberschriftbild, OverviewCtrlHeadingResize, LargeHeadingBitmap)
    else
      RestoreOverviewControlBitmap(Ueberschriftbild, OverviewCtrlHeadingResize, SmallHeadingBitmap);
    Ueberschriftbild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if HitTestOverviewControl(X, Y, OverviewCtrlHeadingResize) <> 0 then
    begin
      if LayoutIndex = OverviewLayoutLarge then
        LayoutIndex := OverviewLayoutSmall
      else
        LayoutIndex := OverviewLayoutLarge;
      ResizeOverviewForLayout;
    end;
  end
  else if PressedControl = OverviewCtrlHeading then
    if HeadingDoubleClick = 0 then
      Height := (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Bottom) + 1)
        {$IFDEF PLUS} * UIScale{$ENDIF};
  PressedControl := 0;
end;

{ ADDRESS: ENGLISH 0x00183e73 }
{ ADDRESS: ERWEITERT 0x00183e73 }
{ ADDRESS: MAIN 0x00173e73 }
procedure TUebersichtsmap2.ResizeOverviewForLayout;
begin
  Height := 0;
  Width := (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Right) + 1){$IFDEF PLUS} * UIScale{$ENDIF};
  LayoutOverviewControls;
  SelectOverviewLayer(OverviewNoLayerControl);
  SyncOverviewScrollThumbs;
  Height := (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Bottom) + 1){$IFDEF PLUS} * UIScale{$ENDIF};
end;

{ ADDRESS: ENGLISH 0x00183eee }
{ ADDRESS: ERWEITERT 0x00183eee }
{ ADDRESS: MAIN 0x00173eee }
procedure TUebersichtsmap2.DrawOverviewCloseCaption;
begin
  GFX.DrawBitmapText(Menubild, GFX.FontBody,
    LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Left,
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Top) + 8,
    Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Right) -
      Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlCloseButton].Left),
    0, TextAlignCenter, MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionClose]);
end;

{ ADDRESS: ENGLISH 0x00183f7f }
{ ADDRESS: ERWEITERT 0x00183f7f }
{ ADDRESS: MAIN 0x00173f7f }
procedure TUebersichtsmap2.CloseOverviewWindow;
begin
  PlaySoundEffect(SoundWindowClose);
  Height := 0;
  DeactivateModeButton(ModeButtonOverviewMap);
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: ENGLISH 0x00183fab }
{ ADDRESS: ERWEITERT 0x00183fab }
{ ADDRESS: MAIN 0x00173fab }
procedure TUebersichtsmap2.ResetOverviewToLargeLayout;
begin
  LayoutIndex := OverviewLayoutLarge;
  if Height > 0 then
  begin
    Height := 0;
    Width := (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Right) + 1){$IFDEF PLUS} * UIScale{$ENDIF};
    LayoutOverviewControls;
    SelectOverviewLayer(OverviewNoLayerControl);
    SyncOverviewScrollThumbs;
    Height := (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Bottom) + 1){$IFDEF PLUS} * UIScale{$ENDIF};
  end
  else
  begin
    Width := (Integer(LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Right) + 1){$IFDEF PLUS} * UIScale{$ENDIF};
    LayoutOverviewControls;
    SelectOverviewLayer(OverviewNoLayerControl);
    SyncOverviewScrollThumbs;
  end;
end;

{ ADDRESS: ENGLISH 0x00184079 }
{ ADDRESS: ERWEITERT 0x00184079 }
{ ADDRESS: MAIN 0x00174079 }
procedure TUebersichtsmap2.ActivateOverviewWindow;
begin
  MapScrollPixelX :=
    MaxInt32(MinInt32((THauptschirm(MainScreenFormPtr).ScrollCoordinateX + 10) * 2 -
          MapImageWidth div 2, OverviewCanvasWidth - MapImageWidth), 0);
  MapScrollPixelY :=
    MaxInt32(MinInt32(THauptschirm(MainScreenFormPtr).ScrollCoordinateY + 13 - MapImageHeight div 2,
        OverviewCanvasHeight - MapImageHeight), 0);
  InitializeOverviewVerticalScroll(0, OverviewCanvasHeight - MapImageHeight, MapScrollPixelY);
  InitializeOverviewHorizontalScroll(0, OverviewCanvasWidth - MapImageWidth, MapScrollPixelX);
  SelectOverviewLayer(OverviewNoLayerControl);
  BringToFront;
  SyncOverviewScrollThumbs;
  DrawOverviewCloseCaption;
{$IFDEF PLUS}
  Height := (LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Bottom + 1) * UIScale;
  RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
{$ELSE}
  Height := LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Bottom + 1;
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: ENGLISH 0x001841ad }
{ ADDRESS: ERWEITERT 0x001841ad }
{ ADDRESS: MAIN 0x001741ad }
procedure TUebersichtsmap2.LoadOverviewCaptionsAndBounds;
type
  THeadingCaptionLines = array[1..1] of string[255];
  PHeadingCaptionLines = ^THeadingCaptionLines;
  TPressedAtlasBoundWords = array[16..21, 0..3] of SmallInt;
  PPressedAtlasBoundWords = ^TPressedAtlasBoundWords;
  TLayoutBoundWords = array[0..1, 0..21, 0..3] of SmallInt;
  PLayoutBoundWords = ^TLayoutBoundWords;
const
  BoundsFieldWidth = 5;
var
  Layout, ControlIndex, BoundIndex: ShortInt;
  InputFile: System.Text;
  DataLine: string;
begin
  {$I-}
  System.Assign(InputFile, MAP.TextDirectory + 'Uebermap.txt');
  Reset(InputFile);
  if not Eof(InputFile) then
    ReadLn(InputFile, DataLine)
  else
    Halt(0);
  { The one-pass loop is kept: a plain statement changes the generated code. }
  for ControlIndex := 1 to 1 do
  begin
    if not Eof(InputFile) then
      ReadLn(InputFile, DataLine)
    else
      Halt(0);
    PHeadingCaptionLines(HeadingCaption)^[ControlIndex] := DataLine;
  end;
  System.Close(InputFile);
  System.Assign(InputFile, MAP.GameDataDirectory + 'Uebermap.dat');
  Reset(InputFile);
  if not Eof(InputFile) then
    ReadLn(InputFile, DataLine)
  else
    Halt(0);
  for ControlIndex := OverviewCtrlLayerOwnership to OverviewCtrlCloseButton do
  begin
    if not Eof(InputFile) then
      ReadLn(InputFile, DataLine)
    else
      Halt(0);
    for BoundIndex := 0 to 3 do
    begin
      PPressedAtlasBoundWords(PressedLayerAtlasBounds)^[ControlIndex, BoundIndex] :=
        StrToInt(Copy(DataLine, 1, BoundsFieldWidth));
      Delete(DataLine, 1, BoundsFieldWidth);
    end;
  end;
  if not Eof(InputFile) then
    ReadLn(InputFile, DataLine)
  else
    Halt(0);
  for Layout := OverviewLayoutLarge to OverviewLayoutSmall do
    for ControlIndex := OverviewCtrlWindow to OverviewCtrlCloseButton do
    begin
      if not Eof(InputFile) then
        ReadLn(InputFile, DataLine)
      else
        Halt(0);
      for BoundIndex := 0 to 3 do
      begin
        PLayoutBoundWords(LayoutControlBounds)^[Layout, ControlIndex, BoundIndex] :=
          StrToInt(Copy(DataLine, 1, BoundsFieldWidth));
        Delete(DataLine, 1, BoundsFieldWidth);
      end;
    end;
  System.Close(InputFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00184538 }
{ ADDRESS: ERWEITERT 0x00184538 }
{ ADDRESS: MAIN 0x00174538 }
procedure TUebersichtsmap2.InitializeOverviewWindow;
begin
  MapTileAtlas := TBitmap.Create;
  ViewportOutlineBitmap := TBitmap.Create;
  LargeHeadingBitmap := TBitmap.Create;
  SmallHeadingBitmap := TBitmap.Create;
  LargePressedHeadingBitmap := TBitmap.Create;
  SmallPressedHeadingBitmap := TBitmap.Create;
  SlopeToggleBitmap := TBitmap.Create;
  ReliefToggleBitmap := TBitmap.Create;
  PressedSlopeToggleBitmap := TBitmap.Create;
  PressedReliefToggleBitmap := TBitmap.Create;
  LargeMenuBitmap := TBitmap.Create;
  SmallMenuBitmap := TBitmap.Create;
  PressedMenuAtlas := TBitmap.Create;
  LargeVerticalScrollBitmap := TBitmap.Create;
  SmallVerticalScrollBitmap := TBitmap.Create;
  MapTileAtlas.LoadFromFile(MAP.BitmapDirectory + 'Ueberma2.BMP');
  ViewportOutlineBitmap.LoadFromFile(MAP.BitmapDirectory + 'UeRecht.BMP');
  LargeHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigueb.BMP');
  SmallHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmaueb.BMP');
  LargePressedHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigpre.BMP');
  SmallPressedHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmapre.BMP');
  SlopeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'uehoebut.BMP');
  ReliefToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'ueschbut.BMP');
  PressedSlopeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'uehoepre.BMP');
  PressedReliefToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'ueschpre.BMP');
  LargeMenuBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigmen.BMP');
  SmallMenuBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmamen.BMP');
  PressedMenuAtlas.LoadFromFile(MAP.BitmapDirectory + 'uemenpre.BMP');
  LargeVerticalScrollBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigns.BMP');
  SmallVerticalScrollBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmans.BMP');
  GetMem(PressedLayerAtlasBounds, SizeOf(TOverviewLayerAtlasBounds));
  GetMem(LayoutControlBounds, SizeOf(TOverviewLayoutBounds));
  GetMem(HeadingCaption, SizeOf(string));
  LoadOverviewCaptionsAndBounds;
  MapImageWidth := 0;
  MapImageHeight := 0;
  SavedOnlyFirstWord := 0;
  SavedOnlySecondWord := 0;
  LayoutIndex := OverviewLayoutLarge;
  SavedOnlyByte := 0;
  DraggingVerticalThumb := 0;
  ScrollUpPressed := 0;
  ScrollDownPressed := 0;
  ReliefEnabled := 1;
  SelectedLayerControl := OverviewNoLayerControl;
  PressedControl := 0;
  LayerIndex := OverviewLayerTerrain;
  LayoutOverviewControls;
  Height := 0;
  Width := (LayoutControlBounds^[LayoutIndex, OverviewCtrlWindow].Right + 1){$IFDEF PLUS} * UIScale{$ENDIF};
  Top := 0;
  Left := 0;
  MapScrollPixelX :=
    MaxInt32(MinInt32((THauptschirm(MainScreenFormPtr).ScrollCoordinateX + 10) * 2 -
          MapImageWidth div 2, OverviewCanvasWidth - MapImageWidth), 0);
  MapScrollPixelY :=
    MaxInt32(MinInt32(THauptschirm(MainScreenFormPtr).ScrollCoordinateY + 13 - MapImageHeight div 2,
        OverviewCanvasHeight - MapImageHeight), 0);
  InitializeOverviewVerticalScroll(0, OverviewCanvasHeight - MapImageHeight, MapScrollPixelY);
  InitializeOverviewHorizontalScroll(0, OverviewCanvasWidth - MapImageWidth, MapScrollPixelX);
  Show;
end;

{ ADDRESS: ENGLISH 0x00184b29 }
{ ADDRESS: ERWEITERT 0x00184b29 }
{ ADDRESS: MAIN 0x00174b29 }
procedure TUebersichtsmap2.ReleaseOverviewWindowAssets;
begin
  Hide;
  MapTileAtlas.Free;
  ViewportOutlineBitmap.Free;
  LargeHeadingBitmap.Free;
  SmallHeadingBitmap.Free;
  LargePressedHeadingBitmap.Free;
  SmallPressedHeadingBitmap.Free;
  SlopeToggleBitmap.Free;
  ReliefToggleBitmap.Free;
  PressedSlopeToggleBitmap.Free;
  PressedReliefToggleBitmap.Free;
  LargeMenuBitmap.Free;
  SmallMenuBitmap.Free;
  PressedMenuAtlas.Free;
  LargeVerticalScrollBitmap.Free;
  SmallVerticalScrollBitmap.Free;
  FreeMem(PressedLayerAtlasBounds, SizeOf(TOverviewLayerAtlasBounds));
  FreeMem(LayoutControlBounds, SizeOf(TOverviewLayoutBounds));
  FreeMem(HeadingCaption, SizeOf(string));
end;

{ ADDRESS: ENGLISH 0x00184c95 }
{ ADDRESS: ERWEITERT 0x00184c95 }
{ ADDRESS: MAIN 0x00174c95 }
procedure TUebersichtsmap2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

{$F-}
  { ADDRESS: ENGLISH 0x00184c59 }
  { ADDRESS: ERWEITERT 0x00184c59 }
  { ADDRESS: MAIN 0x00174c59 }
  procedure PanOverviewFromKeyboard(DeltaX, DeltaY: Integer);
  begin
    PanOverviewMap(DeltaX, DeltaY);
    SyncOverviewScrollThumbs;
    MapBild.Refresh;
  end;
{$F+}

begin
{$IFDEF PLUS}
  if (Key <> VK_RETURN) and SCHIRM.THauptschirm(MAP.MainScreenFormPtr).HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      Ord('1'), VK_F1: SelectOverviewLayer(OverviewCtrlLayerOwnership);
      Ord('2'), VK_F2: SelectOverviewLayer(OverviewCtrlLayerStructure);
      Ord('3'), VK_F3: SelectOverviewLayer(OverviewCtrlLayerCoarseValues);
      Ord('4'), VK_F4: SelectOverviewLayer(OverviewCtrlLayerStructureClasses);
      Ord('5'), VK_F5: SelectOverviewLayer(OverviewCtrlLayerTileRatings);
      VK_END, VK_NUMPAD1: PanOverviewFromKeyboard(-20, 20);
      VK_DOWN, VK_NUMPAD2: PanOverviewFromKeyboard(0, 20);
      VK_NEXT, VK_NUMPAD3: PanOverviewFromKeyboard(20, 20);
      VK_LEFT, VK_NUMPAD4: PanOverviewFromKeyboard(-20, 0);
      VK_RIGHT, VK_NUMPAD6: PanOverviewFromKeyboard(20, 0);
      VK_HOME, VK_NUMPAD7: PanOverviewFromKeyboard(-20, -20);
      VK_UP, VK_NUMPAD8: PanOverviewFromKeyboard(0, -20);
      VK_PRIOR, VK_NUMPAD9: PanOverviewFromKeyboard(20, -20);
      VK_RETURN, VK_ESCAPE: CloseOverviewWindow;
{$IFDEF PLUS}
      VK_SPACE: CloseOverviewWindow;
{$ELSE}
      VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
    else
      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = VK_F4 then
    begin
      Key := MAP.KeyConsumed;
      CloseOverviewWindow;
    end;
end;

{ ADDRESS: ENGLISH 0x00184e34 }
{ ADDRESS: ERWEITERT 0x00184e34 }
{ ADDRESS: MAIN 0x00174e34 }
procedure TUebersichtsmap2.WriteOverviewWindowState(var Stream: file);
begin
  {$I-}
  BlockWrite(Stream, SelectedLayerControl, 1);
  BlockWrite(Stream, LayerIndex, 1);
  BlockWrite(Stream, PressedControl, 1);
  BlockWrite(Stream, MapImageWidth, 2);
  BlockWrite(Stream, MapImageHeight, 2);
  BlockWrite(Stream, ReliefEnabled, 1);
  BlockWrite(Stream, SavedOnlyFirstWord, 2);
  BlockWrite(Stream, SavedOnlySecondWord, 2);
  BlockWrite(Stream, LayoutIndex, 1);
  BlockWrite(Stream, SavedOnlyByte, 1);
  BlockWrite(Stream, DraggingVerticalThumb, 1);
  BlockWrite(Stream, ScrollUpPressed, 1);
  BlockWrite(Stream, ScrollDownPressed, 1);
  BlockWrite(Stream, MapScrollPixelX, 4);
{$IFDEF WIN32}
  WriteSavedPoint(Stream, HeadingDragOffset);
  WriteSavedPoint(Stream, HeadingDragCursor);
{$ELSE}
  BlockWrite(Stream, HeadingDragOffset, 4);
  BlockWrite(Stream, HeadingDragCursor, 4);
{$ENDIF}
  BlockWrite(Stream, HorizontalThumbGrabX, 2);
  BlockWrite(Stream, VerticalThumbGrabY, 2);
  BlockWrite(Stream, VerticalScrollMaximum, 2);
  BlockWrite(Stream, VerticalScrollMinimum, 2);
  BlockWrite(Stream, VerticalScrollValue, 2);
  BlockWrite(Stream, HorizontalScrollMaximum, 2);
  BlockWrite(Stream, HorizontalScrollMinimum, 2);
  BlockWrite(Stream, HorizontalScrollValue, 2);
  BlockWrite(Stream, PanAnchorX, 4);
  BlockWrite(Stream, SavedOnlyTailWord, 2);
  BlockWrite(Stream, HeadingDoubleClick, 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x001850de }
{ ADDRESS: ERWEITERT 0x001850de }
{ ADDRESS: MAIN 0x001750de }
procedure TUebersichtsmap2.ReadOverviewWindowState(var Stream: file);
begin
  {$I-}
  BlockRead(Stream, SelectedLayerControl, 1);
  BlockRead(Stream, LayerIndex, 1);
  BlockRead(Stream, PressedControl, 1);
  BlockRead(Stream, MapImageWidth, 2);
  BlockRead(Stream, MapImageHeight, 2);
  BlockRead(Stream, ReliefEnabled, 1);
  BlockRead(Stream, SavedOnlyFirstWord, 2);
  BlockRead(Stream, SavedOnlySecondWord, 2);
  BlockRead(Stream, LayoutIndex, 1);
  BlockRead(Stream, SavedOnlyByte, 1);
  BlockRead(Stream, DraggingVerticalThumb, 1);
  BlockRead(Stream, ScrollUpPressed, 1);
  BlockRead(Stream, ScrollDownPressed, 1);
  BlockRead(Stream, MapScrollPixelX, 4);
{$IFDEF WIN32}
  ReadSavedPoint(Stream, HeadingDragOffset);
  ReadSavedPoint(Stream, HeadingDragCursor);
{$ELSE}
  BlockRead(Stream, HeadingDragOffset, 4);
  BlockRead(Stream, HeadingDragCursor, 4);
{$ENDIF}
  BlockRead(Stream, HorizontalThumbGrabX, 2);
  BlockRead(Stream, VerticalThumbGrabY, 2);
  BlockRead(Stream, VerticalScrollMaximum, 2);
  BlockRead(Stream, VerticalScrollMinimum, 2);
  BlockRead(Stream, VerticalScrollValue, 2);
  BlockRead(Stream, HorizontalScrollMaximum, 2);
  BlockRead(Stream, HorizontalScrollMinimum, 2);
  BlockRead(Stream, HorizontalScrollValue, 2);
  BlockRead(Stream, PanAnchorX, 4);
  BlockRead(Stream, SavedOnlyTailWord, 2);
  BlockRead(Stream, HeadingDoubleClick, 1);
  {$I+}
end;
end.
