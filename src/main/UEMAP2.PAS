unit Uemap2;
{ Pascal reconstruction of German code segment 23 (21383 bytes).
  Role: form TUebersichtsmap2 (component count 7).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses {$IFDEF HD_WIN32}UIBASE, {$ENDIF}WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UBERMENU;

type
  TOverviewScrollTimerTag = packed record
    LeadingComponentFields: array[0..11] of Byte;
    Direction: Word;
    TagHighWord: Word;
  end;
  POverviewScrollTimerTag = ^TOverviewScrollTimerTag;
  TOverviewVerticalTimerView = packed record
    FormAndLeadingImages: array[0..399] of Byte;
    Timer: POverviewScrollTimerTag;
  end;
  POverviewVerticalTimerView = ^TOverviewVerticalTimerView;
  TOverviewHorizontalTimerView = packed record
    FormThroughVerticalTimer: array[0..403] of Byte;
    Timer: POverviewScrollTimerTag;
  end;
  POverviewHorizontalTimerView = ^TOverviewHorizontalTimerView;
  TOverviewControlBounds = packed record Left, Top, Right, Bottom: Word; end;
  TOverviewLayoutBounds = array[0..1, 0..21] of TOverviewControlBounds;
  POverviewLayoutBounds = ^TOverviewLayoutBounds;
  TOverviewLayerAtlasBounds = array[16..21] of TOverviewControlBounds;
  POverviewLayerAtlasBounds = ^TOverviewLayerAtlasBounds;

  TOverviewMapImageBounds = packed record
    LeadingControlFields: array[0..33] of Byte;
    Width: Integer;
    Height: Integer;
  end;
  POverviewMapImageBounds = ^TOverviewMapImageBounds;
  TOverviewLayerMask = set of 0..7;
  TOverviewFormState = packed record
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
{$IFDEF HD_WIN32}
    HeadingDragOffset, HeadingDragCursor: TPoint;
{$ELSE}
    HeadingDragOffsetBytes: array[0..7] of Byte;
{$ENDIF}
    HorizontalThumbGrabX: SmallInt;
    VerticalThumbGrabY: Word;
    VerticalScrollMaximum, VerticalScrollMinimum: SmallInt;
    VerticalScrollValue: Word;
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
    LayoutControlBounds: POverviewLayoutBounds;
    HeadingDoubleClick: Byte;
    LayoutIndex: ShortInt;
  end;
  TOverviewWindowView = packed record
{$IFDEF HD_WIN32}
    FormFields: array[1..VclFormBytes] of Byte;
{$ELSE}
    FormFieldsBeforeHeight: array[0..35] of Byte;
    WindowHeight: SmallInt;
    FormFieldsAfterHeight: array[0..341] of Byte;
{$ENDIF}
    HeadingImage: TImage;
    ReliefToggleImage: Pointer;
    VerticalScrollImage: Pointer;
    MenuImage: Pointer;
    MapImage: POverviewMapImageBounds;
    ScrollTimers: array[0..7] of Byte;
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
{$IFDEF HD_WIN32}
    HeadingDragOffset, HeadingDragCursor: TPoint;
{$ELSE}
    HeadingDragOffsetBytes: array[0..7] of Byte;
{$ENDIF}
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
    LayoutControlBounds: POverviewLayoutBounds;
    HeadingDoubleClick: Byte;
    LayoutIndex: ShortInt;
  end;
  POverviewWindowView = ^TOverviewWindowView;
  TOverviewAtlasLookup = function(CellX, CellY: Word): Word;
{$IFNDEF HD_WIN32}
  TMainViewportProjectionView = packed record
    FormAndControlsBeforeScroll: array[0..1031] of Byte;
    ScrollCoordinateX: Integer;
    ScrollCoordinateY: Integer;
  end;
  PMainViewportProjectionView = ^TMainViewportProjectionView;
{$ENDIF}
  { Non-owning view of logical UBERMENU.Data3C00 through 3DCF. }
  TOverviewOutlineGeometry = packed record
    Prefix: array[0..383] of Byte;
    Rows: array[0..3, 0..9] of SmallInt;
  end;

function HitTestOverviewControl(PixelX, PixelY: Word; ControlIndex: ShortInt; var Window: TOverviewWindowView): Byte;
procedure OverviewPixelsToMapCell(PixelX, PixelY: Integer; var CellX, CellY, PixelRemainderX, PixelRemainderY: Integer;
  var Window: TOverviewWindowView);
function ProjectOverviewPixelX(CellX, CellY: Word; Window: Pointer): Word;
function ProjectOverviewPixelY(CellX, CellY: Word; Window: Pointer): Word;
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
procedure BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  AtlasX, AtlasY: TOverviewAtlasLookup; var Window: TOverviewWindowView);
procedure DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
procedure DrawOverviewViewportOutline(var Window: TOverviewWindowView);
procedure EraseOverviewViewportOutline(var Window: TOverviewWindowView);
procedure RefreshOverviewMapArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewTileRatingArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewPlacementArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewRemovalArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewCoarseValueArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewRouteArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewChangedArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RefreshOverviewLayers1To4Area(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
procedure RedrawOverviewMapCellRect(LayerMask: Byte; FirstCellX, FirstCellY, LastCellX, LastCellY: Word;
  ExpandLayerBounds: Byte; Window: Pointer);
procedure DrawOverviewPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; var Window: TOverviewWindowView);
procedure DrawOverviewExposedPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; var Window: TOverviewWindowView);
procedure RedrawOverviewPixelRect(LayerMask: Byte; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds: Byte; var Window: TOverviewWindowView);
procedure RedrawOverviewPixelsWithOutline(Layers: TOverviewLayerMask; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds, EraseOldOutline: Byte; var Window: TOverviewWindowView);
procedure DrawOverviewPixelsForActiveLayer(Layers: TOverviewLayerMask; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds: Byte; var Window: TOverviewWindowView);
procedure RedrawWholeOverview(var Window: TOverviewWindowView);
procedure PanOverviewMap(DeltaX, DeltaY: Integer; var Window: TOverviewWindowView);
procedure SyncOverviewScrollThumbs(var Window: TOverviewWindowView);
procedure InitializeOverviewVerticalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Word;
  var Window: TOverviewWindowView);
procedure SetOverviewVerticalThumb(Value: Word; var Window: TOverviewWindowView);
function GetOverviewVerticalThumbY(var Window: TOverviewWindowView): LongInt;
function OverviewVerticalThumbYToScrollValue(ThumbY: LongInt; var Window: TOverviewWindowView): LongInt;
procedure DrawOverviewVerticalThumb(var Window: TOverviewWindowView);
procedure EraseOverviewVerticalThumb(var Window: TOverviewWindowView);
procedure StepOverviewVerticalScroll(ScrollDelta: Integer; var Window: TOverviewWindowView);
procedure StartOverviewVerticalScroll(Direction: Integer; UnusedWindow: Pointer);
procedure StopOverviewVerticalScroll(UnusedWindow: Pointer);
procedure InitializeOverviewHorizontalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Integer;
  var Window: TOverviewWindowView);
procedure SetOverviewHorizontalThumb(Value: Integer; var Window: TOverviewWindowView);
function GetOverviewHorizontalThumbX(var Window: TOverviewWindowView): LongInt;
function OverviewHorizontalThumbXToScrollValue(ThumbX: LongInt; var Window: TOverviewWindowView): LongInt;
procedure DrawOverviewHorizontalThumb(var Window: TOverviewWindowView);
procedure EraseOverviewHorizontalThumb(var Window: TOverviewWindowView);
procedure StepOverviewHorizontalScroll(ScrollDelta: Integer; var Window: TOverviewWindowView);
procedure StartOverviewHorizontalScroll(Direction: Integer; UnusedWindow: Pointer);
procedure StopOverviewHorizontalScroll(UnusedWindow: Pointer);
procedure SelectOverviewLayer(ControlIndex: ShortInt; var Window: TOverviewWindowView);
procedure RestoreOverviewControlBitmap(var Image; ControlIndex: ShortInt; var Bitmap; var Window: TOverviewWindowView);
procedure SetOverviewImageBounds(Image: TImage; ControlIndex: ShortInt; var Window: TOverviewWindowView);
procedure CopyOverviewImageBackground(var Image; ControlIndex: ShortInt; var Bitmap; var Window: TOverviewWindowView);
procedure LayoutOverviewControls(var Window: TOverviewWindowView);
procedure ResizeOverviewForLayout(var Window: TOverviewWindowView);
procedure DrawOverviewCloseCaption(var Window: TOverviewWindowView);
procedure CloseOverviewWindow(var Window: TOverviewWindowView);
procedure ResetOverviewToLargeLayout(var Window: TOverviewWindowView);
procedure ActivateOverviewWindow(var Window: TOverviewWindowView);
procedure LoadOverviewCaptionsAndBounds(var Window: TOverviewWindowView);
procedure InitializeOverviewWindow(var Window: TOverviewWindowView);
procedure ReleaseOverviewWindowAssets(var Window: TOverviewWindowView);
procedure WriteOverviewWindowState(var Stream: file; var Window: TOverviewWindowView);
procedure ReadOverviewWindowState(var Stream: file; var Window: TOverviewWindowView);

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
    State: TOverviewFormState;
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

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, SESSION, DATEN, SCHIRM, ENDE, GFX, WAVEFX, SOUND, MAP{$IFNDEF HD_WIN32}, UIBASE{$ENDIF}
{$IFDEF HD}
  , DARSTELL
{$ENDIF}
  ;
{$ELSE}
uses WinProcs, DATEN, SCHIRM, ENDE, GFX, SOUND, MAP{$IFNDEF HD_WIN32}, UIBASE{$ENDIF};
{$ENDIF}

{$IFDEF HD_WIN32}
type
  TBitmap = Graphics.TBitmap;
  PMainViewportProjectionView = SCHIRM.PMainWindowStateView;
{$ENDIF}

{ ADDRESS: MAIN 0x001702e9 }
function HitTestOverviewControl(PixelX, PixelY: Word; ControlIndex: ShortInt; var Window: TOverviewWindowView): Byte;
begin
  HitTestOverviewControl := Byte(GFX.PointWithinBounds(PixelX, PixelY,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Right,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Bottom));
end;

{ ADDRESS: MAIN 0x0017038d }
procedure OverviewPixelsToMapCell(PixelX, PixelY: Integer; var CellX, CellY, PixelRemainderX, PixelRemainderY: Integer;
  var Window: TOverviewWindowView);
var
  HalfProjectedX: Integer;
begin
  HalfProjectedX := (PixelX + Integer(Window.MapScrollPixelX)) div 2;
  CellY := ((PixelY + Integer(Window.MapScrollPixelY) - HalfProjectedX + MAP.LastMapTileIndex + 1000) div 2) - 500;
  PixelRemainderY := (PixelY + Integer(Window.MapScrollPixelY) - HalfProjectedX + MAP.LastMapTileIndex) mod 2;
  CellX := ((PixelY + Integer(Window.MapScrollPixelY) + HalfProjectedX - MAP.LastMapTileIndex + 1000) div 2) - 500;
  PixelRemainderX := (PixelX + Integer(Window.MapScrollPixelX)) mod 2;
end;

{ ADDRESS: MAIN 0x00170422 }
function ProjectOverviewPixelX(CellX, CellY: Word; Window: Pointer): Word;
begin
  ProjectOverviewPixelX := ((CellX - CellY + MAP.LastMapTileIndex) * 2) - POverviewWindowView(Window)^.MapScrollPixelX;
end;

{ ADDRESS: MAIN 0x00170443 }
function ProjectOverviewPixelY(CellX, CellY: Word; Window: Pointer): Word;
begin
  ProjectOverviewPixelY := (CellX + CellY) - POverviewWindowView(Window)^.MapScrollPixelY;
end;

{ ADDRESS: MAIN 0x0017045f }
function GetOwnershipReliefAtlasX(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] = GrassTerrainKind) and
    (StructureTileKindMap^[CellX, CellY] in TerrainLikeStructureKinds) then
    GetOwnershipReliefAtlasX := 50
  else
    GetOwnershipReliefAtlasX := 48;
end;

{ ADDRESS: MAIN 0x001704b1 }
function GetOwnershipReliefAtlasY(CellX, CellY: Word): Word;
var
  OwnerPaletteIndices: array[-3..8] of Byte absolute EndingFinanceColorState;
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

{ ADDRESS: MAIN 0x00170684 }
function GetOwnershipSlopeAtlasY(CellX, CellY: Word): Word;
var
  OwnerPaletteIndices: array[-3..8] of Byte absolute EndingFinanceColorState;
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

{ ADDRESS: MAIN 0x00170934 }
function GetTerrainSlopeAtlasY(CellX, CellY: Word): Word;
begin
  if (TerrainBaseKindMap^[CellX, CellY] >= FirstRiverBridgeTerrainKind) and
    (TerrainBaseKindMap^[CellX, CellY] <= LastRiverTerrainKind) then
    GetTerrainSlopeAtlasY := 26
  else
    GetTerrainSlopeAtlasY := TerrainSlopeKindMap^[CellX, CellY] * 2;
end;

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

{ ADDRESS: MAIN 0x00170d18 }
function GetCoarseValuesAtlasX(CellX, CellY: Word): Word;
begin
  GetCoarseValuesAtlasX := 58;
end;

{ ADDRESS: MAIN 0x00170d28 }
function GetCoarseValuesAtlasY(CellX, CellY: Word): Word;
begin
  GetCoarseValuesAtlasY := 36 - (Integer(GFX.GetCoarseMapValue(Integer(CellX), Integer(CellY))) * 36) div 255;
end;

{ ADDRESS: MAIN 0x00170d53 }
function GetTileRatingAtlasX(CellX, CellY: Word): Word;
begin
  GetTileRatingAtlasX := 60;
end;

{ ADDRESS: MAIN 0x00170d63 }
function GetTileRatingAtlasY(CellX, CellY: Word): Word;
begin
  if StructureTileKindMap^[CellX, CellY] in TerrainDisplayStructureKinds then
    GetTileRatingAtlasY := 36
  else
    GetTileRatingAtlasY := 32 - (Integer(TileRatingMap^[CellX, CellY]) shl 5) div 100;
end;

{ ADDRESS: MAIN 0x00170dc2 }
function GetStructureClassesAtlasX(CellX, CellY: Word): Word;
begin
  GetStructureClassesAtlasX := 56;
end;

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

{ ADDRESS: MAIN 0x00170eeb }
procedure BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  AtlasX, AtlasY: TOverviewAtlasLookup; var Window: TOverviewWindowView);
const
  AtlasBackdropWidth = 48;
  AtlasBackdropHeight = 38;
var
  PixelX, PixelY: Integer;
  UnusedFrameWords: array[0..3] of Integer;
  CellY, CellX, PixelRemainderY, PixelRemainderX: Integer;
  DestinationDC, SourceDC: HDC;
begin
  DestinationDC := TImage(Window.MapImage).Canvas.Handle;
  SourceDC := Window.MapTileAtlas.Canvas.Handle;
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
      OverviewPixelsToMapCell(PixelX, PixelY, CellX, CellY, PixelRemainderX, PixelRemainderY, Window);
{$IFDEF HD_WIN32}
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

{ ADDRESS: MAIN 0x001711b4 }
procedure DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetOwnershipReliefAtlasX,
    GetOwnershipReliefAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x001711e1 }
procedure DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureReliefAtlasX,
    GetStructureReliefAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x0017120e }
procedure DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetCoarseValuesAtlasX,
    GetCoarseValuesAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x0017123b }
procedure DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureClassesAtlasX,
    GetStructureClassesAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x00171268 }
procedure DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTileRatingAtlasX,
    GetTileRatingAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x00171295 }
procedure DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTerrainReliefAtlasX,
    GetTerrainReliefAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x001712c2 }
procedure DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetStructureSlopeAtlasX,
    GetStructureSlopeAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x001712ef }
procedure DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetOwnershipSlopeAtlasX,
    GetOwnershipSlopeAtlasY, POverviewWindowView(Window)^);
end;

{ ADDRESS: MAIN 0x0017131c }
procedure DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; Window: Pointer);
begin
  BlitOverviewTiles(LeftPixel, TopPixel, RightPixel, BottomPixel, GetTerrainSlopeAtlasX,
    GetTerrainSlopeAtlasY, POverviewWindowView(Window)^);
end;

var
  OutlineGeometry: TOverviewOutlineGeometry absolute UBERMENU.Data3C00;

{$IFDEF HD}
function HDOverviewOutline(var Window: TOverviewWindowView): TRect;
var
  HorizontalGrowth, VerticalGrowth, HorizontalInset, VerticalInset: Integer;
begin
  if MapFacing mod 2 = 0 then
  begin
    HorizontalGrowth := (HDMapWidth - 624) div 16;
    VerticalGrowth := (HDMapHeight - 404) div 16;
  end
  else
  begin
    HorizontalGrowth := (HDMapHeight - 404) div 8;
    VerticalGrowth := (HDMapWidth - 624) div 32;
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
    Left := PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateX * 2 - 1 -
      Integer(Window.MapScrollPixelX) - OutlineGeometry.Rows[MapFacing, 6] - HorizontalInset;
    Top := PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateY -
      Integer(Window.MapScrollPixelY) - OutlineGeometry.Rows[MapFacing, 7] - VerticalInset;
    Right := Left + OutlineGeometry.Rows[MapFacing, 0] + HorizontalGrowth;
    Bottom := Top + OutlineGeometry.Rows[MapFacing, 1] + VerticalGrowth;
  end;
end;

procedure CenterMainMapFromOverview(X, Y: Integer; var Window: TOverviewWindowView);
var
  Bounds: TRect;
begin
  with PMainViewportProjectionView(MainScreenFormPtr)^ do
    if MapScale > 1 then
    begin
      Bounds := HDOverviewOutline(Window);
      ScrollCoordinateX := (ScrollCoordinateX * 2 + X - Bounds.Left - (Bounds.Right - Bounds.Left) div 2) div 2;
      ScrollCoordinateY := ScrollCoordinateY + Y - Bounds.Top - (Bounds.Bottom - Bounds.Top) div 2;
    end
    else
    begin
      ScrollCoordinateX := (X - OutlineGeometry.Rows[MapFacing, 8] + Integer(Window.MapScrollPixelX)) div 2;
      ScrollCoordinateY := Y - OutlineGeometry.Rows[MapFacing, 9] + Integer(Window.MapScrollPixelY);
    end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00171349 }
procedure DrawOverviewViewportOutline(var Window: TOverviewWindowView);
var
  SourceDC, DestinationDC: HDC;
{$IFDEF HD}
  Bounds: TRect;
  PreviousMode: Integer;
{$ENDIF}
begin
  DestinationDC := TImage(Window.MapImage).Canvas.Handle;
  SourceDC := Window.ViewportOutlineBitmap.Canvas.Handle;
{$IFDEF HD}
  Bounds := HDOverviewOutline(Window);
  PreviousMode := WinProcs.SetStretchBltMode(DestinationDC, COLORONCOLOR);
  with Bounds do
  begin
    WinProcs.StretchBlt(DestinationDC, Left, Top, Right - Left, Bottom - Top, SourceDC,
      OutlineGeometry.Rows[MapFacing, 2], OutlineGeometry.Rows[MapFacing, 3],
      OutlineGeometry.Rows[MapFacing, 0], OutlineGeometry.Rows[MapFacing, 1], SRCAND);
    WinProcs.StretchBlt(DestinationDC, Left, Top, Right - Left, Bottom - Top, SourceDC,
      OutlineGeometry.Rows[MapFacing, 4], OutlineGeometry.Rows[MapFacing, 5],
      OutlineGeometry.Rows[MapFacing, 0], OutlineGeometry.Rows[MapFacing, 1], SRCINVERT);
  end;
  WinProcs.SetStretchBltMode(DestinationDC, PreviousMode);
{$ELSE}
  WinProcs.BitBlt(DestinationDC,
    (PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateX * 2 - 1) -
      Integer(Window.MapScrollPixelX) - OutlineGeometry.Rows[MapFacing, 6],
    PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateY - Integer(Window.MapScrollPixelY) -
      OutlineGeometry.Rows[MapFacing, 7],
    OutlineGeometry.Rows[MapFacing, 0], OutlineGeometry.Rows[MapFacing, 1], SourceDC,
    OutlineGeometry.Rows[MapFacing, 2], OutlineGeometry.Rows[MapFacing, 3], SRCAND);
  WinProcs.BitBlt(DestinationDC,
    (PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateX * 2 - 1) -
      Integer(Window.MapScrollPixelX) - OutlineGeometry.Rows[MapFacing, 6],
    PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateY - Integer(Window.MapScrollPixelY) -
      OutlineGeometry.Rows[MapFacing, 7],
    OutlineGeometry.Rows[MapFacing, 0], OutlineGeometry.Rows[MapFacing, 1], SourceDC,
    OutlineGeometry.Rows[MapFacing, 4], OutlineGeometry.Rows[MapFacing, 5], SRCINVERT);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00171485 }
procedure EraseOverviewViewportOutline(var Window: TOverviewWindowView);
var
{$IFDEF HD}
  Bounds: TRect;
begin
  if TControl(@Window).Height = 0 then Exit;
  Bounds := HDOverviewOutline(Window);
  with Bounds do
    if (Right > 0) and (Bottom > 0) and (Left < Window.MapImageWidth) and (Top < Window.MapImageHeight) then
      DrawOverviewPixels(GFX.MaxInt32(0, Left - 1), GFX.MaxInt32(0, Top - 1),
        GFX.MinInt32(Right, Window.MapImageWidth), GFX.MinInt32(Bottom, Window.MapImageHeight), Window);
{$ELSE}
  OutlineX, OutlineY: Integer;
begin
  OutlineX := (PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateX * 2 - 1) -
    Integer(Window.MapScrollPixelX) - OutlineGeometry.Rows[MapFacing, 6];
  OutlineY := PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateY -
    Integer(Window.MapScrollPixelY) - OutlineGeometry.Rows[MapFacing, 7];
  DrawOverviewPixels(OutlineX - 1, OutlineY - 1,
    OutlineGeometry.Rows[MapFacing, 0] + OutlineX, OutlineGeometry.Rows[MapFacing, 1] + OutlineY, Window);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00171504 }
procedure RefreshOverviewMapArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(63, FirstCellX, FirstCellY, LastCellX, LastCellY, 0, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171534 }
procedure RefreshOverviewTileRatingArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(16, FirstCellX, FirstCellY, LastCellX, LastCellY, 0, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171564 }
procedure RefreshOverviewPlacementArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171594 }
procedure RefreshOverviewRemovalArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x001715c4 }
procedure RefreshOverviewCoarseValueArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(4, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x001715f4 }
procedure RefreshOverviewRouteArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171624 }
procedure RefreshOverviewChangedArea(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(31, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171654 }
procedure RefreshOverviewLayers1To4Area(FirstCellX, FirstCellY, LastCellX, LastCellY: Word; Window: Pointer);
begin
  RedrawOverviewMapCellRect(30, FirstCellX, FirstCellY, LastCellX, LastCellY, 1, @POverviewWindowView(Window)^);
  TControl(POverviewWindowView(Window)^.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171684 }
procedure RedrawOverviewMapCellRect(LayerMask: Byte; FirstCellX, FirstCellY, LastCellX, LastCellY: Word;
  ExpandLayerBounds: Byte; Window: Pointer);
{$IFDEF HD_WIN32}
var
  Overview: POverviewWindowView;
  LeftPixel, TopPixel, RightPixel, BottomPixel, Expansion: Integer;
{$ENDIF}
begin
{$IFDEF HD_WIN32}
  if (FirstCellX > LastCellX) or (FirstCellY > LastCellY) then Exit;
  Overview := POverviewWindowView(Window);
{$IFDEF HD}
  { Opening it draws all of it. }
  if TControl(Window).Height = 0 then Exit;
{$ENDIF}
  Expansion := 0;
  if ExpandLayerBounds <> 0 then
    case Overview^.LayerIndex of
      2: Expansion := CoarseMapEffectExtent;
      3: Expansion := Byte(StructureClassEffectExtent);
    end;
{$IFDEF HD}
  Inc(Expansion, 2); { a cell's size }
{$ENDIF}
  LeftPixel := MaxInt32(0, SmallInt(ProjectOverviewPixelX(FirstCellX, FirstCellY, Window)) -
    (LastCellY - FirstCellY) * 2 - Expansion);
  TopPixel := MaxInt32(0, SmallInt(ProjectOverviewPixelY(FirstCellX, FirstCellY, Window)) - Expansion);
  RightPixel := MinInt32(Overview^.MapImageWidth, (LastCellY - FirstCellY) * 2 +
    SmallInt(ProjectOverviewPixelX(LastCellX, LastCellY, Window)) + Expansion);
  BottomPixel := MinInt32(Overview^.MapImageHeight,
    SmallInt(ProjectOverviewPixelY(LastCellX, LastCellY, Window)) + 1 + Expansion);
  if (LeftPixel <= RightPixel) and (TopPixel <= BottomPixel) then
    RedrawOverviewPixelRect(LayerMask, LeftPixel, TopPixel, RightPixel, BottomPixel, 0, Overview^);
{$ELSE}
  RedrawOverviewPixelRect(LayerMask,
    ProjectOverviewPixelX(FirstCellX, FirstCellY, @POverviewWindowView(Window)^) - (LastCellY - FirstCellY) * 2,
    ProjectOverviewPixelY(FirstCellX, FirstCellY, @POverviewWindowView(Window)^),
    (LastCellY - FirstCellY) * 2 + ProjectOverviewPixelX(LastCellX, LastCellY, @POverviewWindowView(Window)^),
    ProjectOverviewPixelY(LastCellX, LastCellY, @POverviewWindowView(Window)^) + 1,
    ExpandLayerBounds, POverviewWindowView(Window)^);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x001716fa }
procedure DrawOverviewPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; var Window: TOverviewWindowView);
begin
  DrawOverviewPixelsForActiveLayer([0..5], LeftPixel, TopPixel, RightPixel, BottomPixel, 0, Window);
end;

{ ADDRESS: MAIN 0x0017171b }
procedure DrawOverviewExposedPixels(LeftPixel, TopPixel, RightPixel, BottomPixel: Word; var Window: TOverviewWindowView);
begin
  RedrawOverviewPixelsWithOutline([0..5], LeftPixel, TopPixel, RightPixel, BottomPixel, 0, 0, Window);
end;

{ ADDRESS: MAIN 0x0017173e }
procedure RedrawOverviewPixelRect(LayerMask: Byte; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds: Byte; var Window: TOverviewWindowView);
begin
  RedrawOverviewPixelsWithOutline(TOverviewLayerMask(LayerMask), LeftPixel, TopPixel, RightPixel, BottomPixel,
    ExpandLayerBounds, 1, Window);
end;

{ ADDRESS: MAIN 0x00171765 }
procedure RedrawOverviewPixelsWithOutline(Layers: TOverviewLayerMask; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds, EraseOldOutline: Byte; var Window: TOverviewWindowView);
{$IFDEF HD}{$IFDEF HD_WIN32}
var
  MapDC: HDC;
  SavedState: Integer;
{$ENDIF}{$ENDIF}
begin
  if Window.LayerIndex in Layers then
  begin
{$IFDEF HD}{$IFDEF HD_WIN32}
    { The outline has not moved, so that nothing outside these pixels needs drawing. }
    if EraseOldOutline <> 0 then
    begin
      MapDC := TImage(Window.MapImage).Canvas.Handle;
      SavedState := WinProcs.SaveDC(MapDC);
      WinProcs.IntersectClipRect(MapDC, LeftPixel, TopPixel, RightPixel, BottomPixel);
      DrawOverviewPixelsForActiveLayer(Layers, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds, Window);
      DrawOverviewViewportOutline(Window);
      WinProcs.RestoreDC(MapDC, SavedState);
      Exit;
    end;
{$ENDIF}{$ENDIF}
    if EraseOldOutline <> 0 then
      EraseOverviewViewportOutline(Window);
    DrawOverviewPixelsForActiveLayer(Layers, LeftPixel, TopPixel, RightPixel, BottomPixel, ExpandLayerBounds, Window);
    DrawOverviewViewportOutline(Window);
  end;
end;

{ ADDRESS: MAIN 0x001717cf }
procedure DrawOverviewPixelsForActiveLayer(Layers: TOverviewLayerMask; LeftPixel, TopPixel, RightPixel, BottomPixel: Word;
  ExpandLayerBounds: Byte; var Window: TOverviewWindowView);
begin
  if Window.LayerIndex in Layers then
    if Window.ReliefEnabled = 1 then
      case Window.LayerIndex of
        0: DrawOverviewOwnershipRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        1: DrawOverviewStructureRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        2:
          if ExpandLayerBounds <> 0 then
            DrawOverviewCoarseValues(LeftPixel - CoarseMapEffectExtent, TopPixel - CoarseMapEffectExtent,
              CoarseMapEffectExtent + RightPixel, CoarseMapEffectExtent + BottomPixel, @Window)
          else
            DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        3:
          if ExpandLayerBounds <> 0 then
            DrawOverviewStructureClasses(LeftPixel - Byte(StructureClassEffectExtent),
              TopPixel - Byte(StructureClassEffectExtent), Byte(StructureClassEffectExtent) + RightPixel,
              Byte(StructureClassEffectExtent) + BottomPixel, @Window)
          else
            DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        4: DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        5: DrawOverviewTerrainRelief(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
      end
    else
      case Window.LayerIndex of
        0: DrawOverviewOwnershipSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        1: DrawOverviewStructureSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        2:
          if ExpandLayerBounds <> 0 then
            DrawOverviewCoarseValues(LeftPixel - CoarseMapEffectExtent, TopPixel - CoarseMapEffectExtent,
              CoarseMapEffectExtent + RightPixel, CoarseMapEffectExtent + BottomPixel, @Window)
          else
            DrawOverviewCoarseValues(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        3:
          if ExpandLayerBounds <> 0 then
            DrawOverviewStructureClasses(LeftPixel - Byte(StructureClassEffectExtent),
              TopPixel - Byte(StructureClassEffectExtent), Byte(StructureClassEffectExtent) + RightPixel,
              Byte(StructureClassEffectExtent) + BottomPixel, @Window)
          else
            DrawOverviewStructureClasses(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        4: DrawOverviewTileRatings(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
        5: DrawOverviewTerrainSlopes(LeftPixel, TopPixel, RightPixel, BottomPixel, @Window);
      end;
end;

{ ADDRESS: MAIN 0x00171a49 }
procedure RedrawWholeOverview(var Window: TOverviewWindowView);
begin
  RedrawOverviewPixelsWithOutline([0..5], 0, 0, Window.MapImageWidth, Window.MapImageHeight, 0, 0, Window);
end;

{ ADDRESS: MAIN 0x00171a6e }
procedure PanOverviewMap(DeltaX, DeltaY: Integer; var Window: TOverviewWindowView);
var
  DestinationDC: HDC;
begin
  DestinationDC := TImage(Window.MapImage).Canvas.Handle;
  if Integer(Window.MapScrollPixelX) + DeltaX > Window.HorizontalScrollMaximum then
    DeltaX := Window.HorizontalScrollMaximum - Integer(Window.MapScrollPixelX)
  else if Integer(Window.MapScrollPixelX) + DeltaX < Window.HorizontalScrollMinimum then
    DeltaX := Window.HorizontalScrollMinimum - Integer(Window.MapScrollPixelX);
  if Integer(Window.MapScrollPixelY) + DeltaY > Window.VerticalScrollMaximum then
    DeltaY := Window.VerticalScrollMaximum - Integer(Window.MapScrollPixelY)
  else if Integer(Window.MapScrollPixelY) + DeltaY < Window.VerticalScrollMinimum then
    DeltaY := Window.VerticalScrollMinimum - Integer(Window.MapScrollPixelY);
  WinProcs.BitBlt(DestinationDC, Word(ClampNonNegative(-DeltaX)), Word(ClampNonNegative(-DeltaY)),
    Window.MapImageWidth - Abs(DeltaX), Window.MapImageHeight - Abs(DeltaY), DestinationDC,
    Word(ClampNonNegative(DeltaX)), Word(ClampNonNegative(DeltaY)), SRCCOPY);
  Window.MapScrollPixelX := Integer(Window.MapScrollPixelX) + DeltaX;
  Window.MapScrollPixelY := Integer(Window.MapScrollPixelY) + DeltaY;
  if DeltaX > 0 then
    DrawOverviewExposedPixels(Window.MapImageWidth - DeltaX, 0, Window.MapImageWidth, Window.MapImageHeight, Window);
  if DeltaX < 0 then
    DrawOverviewExposedPixels(0, 0, -DeltaX, Window.MapImageHeight, Window);
  if DeltaY > 0 then
    DrawOverviewExposedPixels(Word(ClampNonNegative(-DeltaX)), Window.MapImageHeight - DeltaY,
      Word(LongInt(Window.MapImageWidth) - ClampNonNegative(DeltaX)), Window.MapImageHeight, Window);
  if DeltaY < 0 then
    DrawOverviewExposedPixels(Word(ClampNonNegative(-DeltaX)), 0,
      Word(LongInt(Window.MapImageWidth) - ClampNonNegative(DeltaX)), -DeltaY, Window);
  TImage(Window.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x00171c74 }
procedure TUebersichtsmap2.UmschaltbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Button = mbLeft then
  begin
    if State.ReliefEnabled = 1 then
      SourceDC := State.PressedReliefToggleBitmap.Canvas.Handle
    else
      SourceDC := State.PressedSlopeToggleBitmap.Canvas.Handle;
    DestinationDC := Umschaltbild.Canvas.Handle;
    State.PressedControl := 4;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    Umschaltbild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
end;

{ ADDRESS: MAIN 0x00171d21 }
procedure TUebersichtsmap2.UmschaltbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Button = mbLeft then
  begin
    if State.PressedControl = 4 then
      if GFX.PointWithinBounds(X, Y, 0, 0, 16, 16) then
      begin
        if State.ReliefEnabled = 1 then
          State.ReliefEnabled := 0
        else
          State.ReliefEnabled := 1;
        RedrawWholeOverview(POverviewWindowView(Self)^);
        MapBild.Refresh;
      end;
    if State.ReliefEnabled = 1 then
      SourceDC := State.ReliefToggleBitmap.Canvas.Handle
    else
      SourceDC := State.SlopeToggleBitmap.Canvas.Handle;
    DestinationDC := Umschaltbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    Umschaltbild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    State.PressedControl := 0;
  end;
end;

{ ADDRESS: MAIN 0x00171e25 }
procedure SyncOverviewScrollThumbs(var Window: TOverviewWindowView);
begin
  SetOverviewVerticalThumb(Window.MapScrollPixelY, Window);
  SetOverviewHorizontalThumb(Window.MapScrollPixelX, Window);
end;

{ ADDRESS: MAIN 0x00171e4a }
procedure InitializeOverviewVerticalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Word;
  var Window: TOverviewWindowView);
begin
  Window.VerticalScrollMinimum := MinimumScrollValue;
  Window.VerticalScrollMaximum := MaximumScrollValue;
  Window.VerticalScrollValue := ScrollValue;
  DrawOverviewVerticalThumb(Window);
end;

{ ADDRESS: MAIN 0x00171e73 }
procedure SetOverviewVerticalThumb(Value: Word; var Window: TOverviewWindowView);
begin
  EraseOverviewVerticalThumb(Window);
  Window.VerticalScrollValue := Value;
  DrawOverviewVerticalThumb(Window);
end;

{ ADDRESS: MAIN 0x00171e96 }
function GetOverviewVerticalThumbY(var Window: TOverviewWindowView): LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartY, TrackEndY, ThumbY: LongInt;
begin
  MinimumScrollValue := Window.VerticalScrollMinimum;
  MaximumScrollValue := Window.VerticalScrollMaximum;
  ScrollValue := Window.VerticalScrollValue;
  TrackStartY := 16;
  TrackEndY := TImage(Window.VerticalScrollImage).{$IFDEF HD}Picture.{$ENDIF}Height - 16 - 19;
  ThumbY := ((ScrollValue - MinimumScrollValue) * (TrackEndY - TrackStartY) +
      (MaximumScrollValue - MinimumScrollValue) * TrackStartY) div (MaximumScrollValue - MinimumScrollValue);
  GetOverviewVerticalThumbY := ThumbY;
end;

{ ADDRESS: MAIN 0x00171f52 }
function OverviewVerticalThumbYToScrollValue(ThumbY: LongInt; var Window: TOverviewWindowView): LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartY, TrackEndY, ThumbPixelY: LongInt;
begin
  MinimumScrollValue := Window.VerticalScrollMinimum;
  MaximumScrollValue := Window.VerticalScrollMaximum;
  ThumbPixelY := ThumbY;
  TrackStartY := 16;
  TrackEndY := TImage(Window.VerticalScrollImage).{$IFDEF HD}Picture.{$ENDIF}Height - 16 - 19;
  ScrollValue := ((ThumbPixelY - TrackStartY) * (MaximumScrollValue - MinimumScrollValue) +
      (TrackEndY - TrackStartY) * MinimumScrollValue) div (TrackEndY - TrackStartY);
  OverviewVerticalThumbYToScrollValue := ScrollValue;
end;

{ ADDRESS: MAIN 0x0017200e }
procedure DrawOverviewVerticalThumb(var Window: TOverviewWindowView);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
  DestinationDC := TImage(Window.VerticalScrollImage).Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, Word(GetOverviewVerticalThumbY(Window)), 16, 19, SourceDC, 0, 16, SRCAND);
  WinProcs.BitBlt(DestinationDC, 0, Word(GetOverviewVerticalThumbY(Window)), 16, 19, SourceDC, 16, 16, SRCINVERT);
  TImage(Window.VerticalScrollImage).Refresh;
end;

{ ADDRESS: MAIN 0x001720a5 }
procedure EraseOverviewVerticalThumb(var Window: TOverviewWindowView);
begin
  if Window.LayoutIndex = 0 then
    RestoreOverviewControlBitmap(Window.VerticalScrollImage, 7, Window.LargeVerticalScrollBitmap, Window)
  else
    RestoreOverviewControlBitmap(Window.VerticalScrollImage, 7, Window.SmallVerticalScrollBitmap, Window);
end;

{ ADDRESS: MAIN 0x001720f2 }
procedure StepOverviewVerticalScroll(ScrollDelta: Integer; var Window: TOverviewWindowView);
var
  NewScrollValue: Integer;
begin
  NewScrollValue := Window.VerticalScrollValue + ScrollDelta;
  if NewScrollValue < Window.VerticalScrollMinimum then
    NewScrollValue := Window.VerticalScrollMinimum
  else if NewScrollValue > Window.VerticalScrollMaximum then
    NewScrollValue := Window.VerticalScrollMaximum;
  EraseOverviewVerticalThumb(Window);
  Window.VerticalScrollValue := NewScrollValue;
  DrawOverviewVerticalThumb(Window);
  PanOverviewMap(0, Window.VerticalScrollValue - Integer(Window.MapScrollPixelY), Window);
end;

{ ADDRESS: MAIN 0x0017216e }
procedure TUebersichtsmap2.NSScrolltimerTimer(Sender: TObject);
begin
{$IFDEF HD_WIN32}
  case NSScrolltimer.Tag of
{$ELSE}
  case POverviewVerticalTimerView(Self)^.Timer^.Direction of
{$ENDIF}
    0: ;
    1: StepOverviewVerticalScroll(-5, POverviewWindowView(Self)^);
    2: StepOverviewVerticalScroll(-30, POverviewWindowView(Self)^);
    3: StepOverviewVerticalScroll(30, POverviewWindowView(Self)^);
    4: StepOverviewVerticalScroll(5, POverviewWindowView(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x001721c7 }
procedure StartOverviewVerticalScroll(Direction: Integer; UnusedWindow: Pointer);
begin
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Tag := Direction;
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Enabled := True;
  ActorFrameEnabled := 0;
end;

{ ADDRESS: MAIN 0x001721fa }
procedure StopOverviewVerticalScroll(UnusedWindow: Pointer);
begin
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Tag := 0;
  TUebersichtsmap2(OverviewMapFormPtr).NSScrolltimer.Enabled := False;
  ActorFrameEnabled := 1;
end;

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
    State.ScrollUpPressed := 1;
    NSScrollbild.Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewVerticalScroll(-5, POverviewWindowView(Self)^);
    StartOverviewVerticalScroll(1, @POverviewWindowView(Self)^);
  end
  else if NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 16 <= Y then
  begin
    SourceDC := TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).Canvas.Handle;
    DestinationDC := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(DestinationDC, 0, NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 16, 16, 16, SourceDC, 0, 0, SRCCOPY);
    State.ScrollDownPressed := 1;
    NSScrollbild.Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewVerticalScroll(5, POverviewWindowView(Self)^);
    StartOverviewVerticalScroll(4, @POverviewWindowView(Self)^);
  end
  else if Y < GetOverviewVerticalThumbY(POverviewWindowView(Self)^) then
  begin
    StepOverviewVerticalScroll(-30, POverviewWindowView(Self)^);
    PlaySoundEffect(SoundButtonMid);
    StartOverviewVerticalScroll(2, @POverviewWindowView(Self)^);
  end
  else if Y > GetOverviewVerticalThumbY(POverviewWindowView(Self)^) + 15 then
  begin
    StepOverviewVerticalScroll(30, POverviewWindowView(Self)^);
    PlaySoundEffect(SoundButtonMid);
    StartOverviewVerticalScroll(3, @POverviewWindowView(Self)^);
  end
  else
  begin
    State.VerticalThumbGrabY := Y - GetOverviewVerticalThumbY(POverviewWindowView(Self)^);
    PlaySoundEffect(SoundButtonMid);
    State.DraggingVerticalThumb := 1;
  end;
end;

{ ADDRESS: MAIN 0x00172421 }
procedure TUebersichtsmap2.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbPixelY: Integer;
begin
  if ssLeft in Shift then
    if State.DraggingVerticalThumb <> 0 then
    begin
      ThumbPixelY := Y - Integer(State.VerticalThumbGrabY);
      if ThumbPixelY < 0 then
        ThumbPixelY := 0
      else if NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 14 < ThumbPixelY then
        ThumbPixelY := NSScrollbild.{$IFDEF HD}Picture.{$ENDIF}Height - 14;
      StepOverviewVerticalScroll(Integer(OverviewVerticalThumbYToScrollValue(ThumbPixelY, POverviewWindowView(Self)^) -
          Integer(State.MapScrollPixelY)), POverviewWindowView(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x001724a1 }
procedure TUebersichtsmap2.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLong: LongInt;
begin
  if State.ScrollDownPressed <> 0 then
  begin
    if State.LayoutIndex = 0 then
      RestoreOverviewControlBitmap(NSScrollbild, 8, State.LargeVerticalScrollBitmap, POverviewWindowView(Self)^)
    else
      RestoreOverviewControlBitmap(NSScrollbild, 8, State.SmallVerticalScrollBitmap, POverviewWindowView(Self)^);
    State.ScrollDownPressed := 0;
    NSScrollbild.Refresh;
  end;
  if State.ScrollUpPressed <> 0 then
  begin
    if State.LayoutIndex = 0 then
      RestoreOverviewControlBitmap(NSScrollbild, 6, State.LargeVerticalScrollBitmap, POverviewWindowView(Self)^)
    else
      RestoreOverviewControlBitmap(NSScrollbild, 6, State.SmallVerticalScrollBitmap, POverviewWindowView(Self)^);
    State.ScrollUpPressed := 0;
    NSScrollbild.Refresh;
  end;
  State.DraggingVerticalThumb := 0;
  StopOverviewVerticalScroll(@POverviewWindowView(Self)^);
end;

{ ADDRESS: MAIN 0x0017257f }
procedure InitializeOverviewHorizontalScroll(MinimumScrollValue, MaximumScrollValue, ScrollValue: Integer;
  var Window: TOverviewWindowView);
begin
  Window.HorizontalScrollMinimum := MinimumScrollValue;
  Window.HorizontalScrollMaximum := MaximumScrollValue;
  Window.HorizontalScrollValue := ScrollValue;
  DrawOverviewHorizontalThumb(Window);
end;

{ ADDRESS: MAIN 0x001725a8 }
procedure SetOverviewHorizontalThumb(Value: Integer; var Window: TOverviewWindowView);
begin
  EraseOverviewHorizontalThumb(Window);
  Window.HorizontalScrollValue := Value;
  DrawOverviewHorizontalThumb(Window);
end;

{ ADDRESS: MAIN 0x001725cb }
function GetOverviewHorizontalThumbX(var Window: TOverviewWindowView): LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbX: LongInt;
begin
  MinimumScrollValue := Window.HorizontalScrollMinimum;
  MaximumScrollValue := Window.HorizontalScrollMaximum;
  ScrollValue := Window.HorizontalScrollValue;
  TrackStartX := 16;
  TrackEndX := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 13].Right) -
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 13].Left) + 1;
  ThumbX := ((ScrollValue - MinimumScrollValue) * (TrackEndX - TrackStartX) +
      (MaximumScrollValue - MinimumScrollValue) * TrackStartX) div (MaximumScrollValue - MinimumScrollValue);
  GetOverviewHorizontalThumbX := ThumbX;
end;

{ ADDRESS: MAIN 0x001726a8 }
function OverviewHorizontalThumbXToScrollValue(ThumbX: LongInt; var Window: TOverviewWindowView): LongInt;
var
  MinimumScrollValue, MaximumScrollValue, ScrollValue, TrackStartX, TrackEndX, ThumbPixelX: LongInt;
begin
  MinimumScrollValue := Window.HorizontalScrollMinimum;
  MaximumScrollValue := Window.HorizontalScrollMaximum;
  ThumbPixelX := ThumbX;
  TrackStartX := 16;
  TrackEndX := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 13].Right) -
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 13].Left) + 1;
  ScrollValue := ((ThumbPixelX - TrackStartX) * (MaximumScrollValue - MinimumScrollValue) +
      (TrackEndX - TrackStartX) * MinimumScrollValue) div (TrackEndX - TrackStartX);
  OverviewHorizontalThumbXToScrollValue := ScrollValue;
end;

{ ADDRESS: MAIN 0x00172785 }
procedure DrawOverviewHorizontalThumb(var Window: TOverviewWindowView);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := TBitmap(MAP.SharedBitmapSlots.ThumbBitmap).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(Window.MenuImage)).Handle;
{$ELSE}
  DestinationDC := TImage(Window.MenuImage).Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, Word(GetOverviewHorizontalThumbX(Window)), 0, 20, 16, SourceDC, 0, 0, SRCAND);
  WinProcs.BitBlt(DestinationDC, Word(GetOverviewHorizontalThumbX(Window)), 0, 20, 16, SourceDC, 20, 0, SRCINVERT);
  TImage(Window.MenuImage).Refresh;
end;

{ ADDRESS: MAIN 0x0017281c }
procedure EraseOverviewHorizontalThumb(var Window: TOverviewWindowView);
begin
  if Window.LayoutIndex = 0 then
    RestoreOverviewControlBitmap(Window.MenuImage, 13, Window.LargeMenuBitmap, Window)
  else
    RestoreOverviewControlBitmap(Window.MenuImage, 13, Window.SmallMenuBitmap, Window);
end;

{ ADDRESS: MAIN 0x00172869 }
procedure StepOverviewHorizontalScroll(ScrollDelta: Integer; var Window: TOverviewWindowView);
var
  NewScrollValue: Integer;
begin
  NewScrollValue := Window.HorizontalScrollValue + ScrollDelta;
  if NewScrollValue < Window.HorizontalScrollMinimum then
    NewScrollValue := Window.HorizontalScrollMinimum
  else if NewScrollValue > Window.HorizontalScrollMaximum then
    NewScrollValue := Window.HorizontalScrollMaximum;
  EraseOverviewHorizontalThumb(Window);
  Window.HorizontalScrollValue := NewScrollValue;
  DrawOverviewHorizontalThumb(Window);
  PanOverviewMap(Window.HorizontalScrollValue - Integer(Window.MapScrollPixelX), 0, Window);
end;

{ ADDRESS: MAIN 0x001728e5 }
procedure TUebersichtsmap2.WOScrolltimerTimer(Sender: TObject);
begin
{$IFDEF HD_WIN32}
  case WOScrolltimer.Tag of
{$ELSE}
  case POverviewHorizontalTimerView(Self)^.Timer^.Direction of
{$ENDIF}
    0: ;
    1: StepOverviewHorizontalScroll(-5, POverviewWindowView(Self)^);
    2: StepOverviewHorizontalScroll(-30, POverviewWindowView(Self)^);
    3: StepOverviewHorizontalScroll(30, POverviewWindowView(Self)^);
    4: StepOverviewHorizontalScroll(5, POverviewWindowView(Self)^);
  end;
end;

{ ADDRESS: MAIN 0x0017293e }
procedure StartOverviewHorizontalScroll(Direction: Integer; UnusedWindow: Pointer);
begin
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Tag := Direction;
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Enabled := True;
  ActorFrameEnabled := 0;
end;

{ ADDRESS: MAIN 0x00172971 }
procedure StopOverviewHorizontalScroll(UnusedWindow: Pointer);
begin
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Tag := 0;
  TUebersichtsmap2(OverviewMapFormPtr).WOScrolltimer.Enabled := False;
  ActorFrameEnabled := 1;
end;

{ ADDRESS: MAIN 0x001729a2 }
procedure TUebersichtsmap2.MenubildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SourceDC, DestinationDC: HDC;
begin
  if Button <> mbLeft then Exit;
  if HitTestOverviewControl(X, Y, 12, POverviewWindowView(Self)^) <> 0 then
  begin
    SourceDC := TBitmap(LeftScrollPressedBitmap).Canvas.Handle;
{$IFDEF HD}
    DestinationDC := LogicalCanvas(TImage(POverviewWindowView(Self)^.MenuImage)).Handle;
{$ELSE}
    DestinationDC := TImage(POverviewWindowView(Self)^.MenuImage).Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
    POverviewWindowView(Self)^.PressedControl := 12;
    TControl(POverviewWindowView(Self)^.MenuImage).Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewHorizontalScroll(-5, POverviewWindowView(Self)^);
    StartOverviewHorizontalScroll(1, @POverviewWindowView(Self)^);
  end
  else if HitTestOverviewControl(X, Y, 14, POverviewWindowView(Self)^) <> 0 then
  begin
    SourceDC := TBitmap(RightScrollPressedBitmap).Canvas.Handle;
{$IFDEF HD}
    DestinationDC := LogicalCanvas(TImage(POverviewWindowView(Self)^.MenuImage)).Handle;
{$ELSE}
    DestinationDC := TImage(POverviewWindowView(Self)^.MenuImage).Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 14].Left, 0, 16, 16,
      SourceDC, 0, 0, SRCCOPY);
    POverviewWindowView(Self)^.PressedControl := 14;
    TControl(POverviewWindowView(Self)^.MenuImage).Refresh;
    PlaySoundEffect(SoundButtonMid);
    StepOverviewHorizontalScroll(5, POverviewWindowView(Self)^);
    StartOverviewHorizontalScroll(4, @POverviewWindowView(Self)^);
  end
  else if HitTestOverviewControl(X, Y, 13, POverviewWindowView(Self)^) <> 0 then
  begin
    if X < GetOverviewHorizontalThumbX(POverviewWindowView(Self)^) then
    begin
      StepOverviewHorizontalScroll(-30, POverviewWindowView(Self)^);
      PlaySoundEffect(SoundButtonMid);
      StartOverviewHorizontalScroll(2, @POverviewWindowView(Self)^);
    end
    else if X > GetOverviewHorizontalThumbX(POverviewWindowView(Self)^) + 15 then
    begin
      StepOverviewHorizontalScroll(30, POverviewWindowView(Self)^);
      PlaySoundEffect(SoundButtonMid);
      StartOverviewHorizontalScroll(3, @POverviewWindowView(Self)^);
    end
    else
    begin
      POverviewWindowView(Self)^.HorizontalThumbGrabX := X - GetOverviewHorizontalThumbX(POverviewWindowView(Self)^);
      PlaySoundEffect(SoundButtonMid);
      POverviewWindowView(Self)^.PressedControl := 13;
    end;
  end
  else if HitTestOverviewControl(X, Y, 16, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.PressedControl := 16;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, 17, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.PressedControl := 17;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, 18, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.PressedControl := 18;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, 19, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.PressedControl := 19;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, 20, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.PressedControl := 20;
    PlaySoundEffect(SoundButtonMid);
  end
  else if HitTestOverviewControl(X, Y, 21, POverviewWindowView(Self)^) <> 0 then
  begin
    SourceDC := POverviewWindowView(Self)^.PressedMenuAtlas.Canvas.Handle;
{$IFDEF HD}
    DestinationDC := LogicalCanvas(TImage(POverviewWindowView(Self)^.MenuImage)).Handle;
{$ELSE}
    DestinationDC := TImage(POverviewWindowView(Self)^.MenuImage).Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Left,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Top,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Right -
        POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Left,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Bottom -
        POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Top + 1,
      SourceDC,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Left -
        POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 16].Left, 0, SRCCOPY);
    DrawOverviewCloseCaption(POverviewWindowView(Self)^);
    POverviewWindowView(Self)^.PressedControl := 21;
    TControl(POverviewWindowView(Self)^.MenuImage).Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
end;

{ ADDRESS: MAIN 0x00172e01 }
procedure TUebersichtsmap2.MenubildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbPixelX, NewScrollValue: Integer;
  UnusedFrameWord: Integer;
begin
  if ssLeft in Shift then
    if State.PressedControl = 13 then
    begin
      ThumbPixelX := X - State.HorizontalThumbGrabX;
      if ThumbPixelX < 0 then
        ThumbPixelX := 0
      else if Integer(State.LayoutControlBounds^[State.LayoutIndex, 13].Right) - 14 < ThumbPixelX then
        ThumbPixelX := Integer(State.LayoutControlBounds^[State.LayoutIndex, 13].Right) - 14;
      NewScrollValue := Integer(OverviewHorizontalThumbXToScrollValue(ThumbPixelX, POverviewWindowView(Self)^));
      StepOverviewHorizontalScroll(NewScrollValue - Integer(State.MapScrollPixelX), POverviewWindowView(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x00172e99 }
procedure TUebersichtsmap2.MenubildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLong: LongInt;
begin
  case State.PressedControl of
    12:
      begin
        if State.LayoutIndex = 0 then
          RestoreOverviewControlBitmap(Menubild, 12, State.LargeMenuBitmap, POverviewWindowView(Self)^)
        else
          RestoreOverviewControlBitmap(Menubild, 12, State.SmallMenuBitmap, POverviewWindowView(Self)^);
        Menubild.Refresh;
      end;
    14:
      begin
        if State.LayoutIndex = 0 then
          RestoreOverviewControlBitmap(Menubild, 14, State.LargeMenuBitmap, POverviewWindowView(Self)^)
        else
          RestoreOverviewControlBitmap(Menubild, 14, State.SmallMenuBitmap, POverviewWindowView(Self)^);
        Menubild.Refresh;
      end;
    16..20:
      if HitTestOverviewControl(X, Y, State.PressedControl, POverviewWindowView(Self)^) <> 0 then
        SelectOverviewLayer(State.PressedControl, POverviewWindowView(Self)^);
    21:
      begin
        if State.LayoutIndex = 0 then
          RestoreOverviewControlBitmap(Menubild, 21, State.LargeMenuBitmap, POverviewWindowView(Self)^)
        else
          RestoreOverviewControlBitmap(Menubild, 21, State.SmallMenuBitmap, POverviewWindowView(Self)^);
        DrawOverviewCloseCaption(POverviewWindowView(Self)^);
        Menubild.Refresh;
        PlaySoundEffect(SoundButtonLow);
        if HitTestOverviewControl(X, Y, State.PressedControl, POverviewWindowView(Self)^) <> 0 then
          CloseOverviewWindow(POverviewWindowView(Self)^);
      end;
  end;
  State.PressedControl := 0;
  StopOverviewHorizontalScroll(@POverviewWindowView(Self)^);
end;

{ ADDRESS: MAIN 0x0017303e }
procedure SelectOverviewLayer(ControlIndex: ShortInt; var Window: TOverviewWindowView);
var
  DestinationDC, SourceDC: HDC;
begin
  if ControlIndex <> 10 then
    if Window.SelectedLayerControl = ControlIndex then
    begin
      Window.SelectedLayerControl := 10;
      Window.LayerIndex := 5;
    end
    else
    begin
      Window.SelectedLayerControl := ControlIndex;
      case ControlIndex of
        16: Window.LayerIndex := 0;
        17: Window.LayerIndex := 1;
        18: Window.LayerIndex := 2;
        19: Window.LayerIndex := 3;
        20: Window.LayerIndex := 4;
      end;
    end;
  if Window.LayoutIndex = 0 then
    RestoreOverviewControlBitmap(Window.MenuImage, 15, Window.LargeMenuBitmap, Window)
  else
    RestoreOverviewControlBitmap(Window.MenuImage, 15, Window.SmallMenuBitmap, Window);
  if Window.SelectedLayerControl <> 10 then
  begin
    SourceDC := Window.PressedMenuAtlas.Canvas.Handle;
{$IFDEF HD}
    DestinationDC := LogicalCanvas(TImage(Window.MenuImage)).Handle;
{$ELSE}
    DestinationDC := TImage(Window.MenuImage).Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(DestinationDC, Window.LayoutControlBounds^[Window.LayoutIndex, Window.SelectedLayerControl].Left,
      Window.LayoutControlBounds^[Window.LayoutIndex, Window.SelectedLayerControl].Top, 32, 32, SourceDC,
      Window.PressedLayerAtlasBounds^[Window.SelectedLayerControl].Left,
      Window.PressedLayerAtlasBounds^[Window.SelectedLayerControl].Top, SRCCOPY);
  end;
  TImage(Window.MenuImage).Refresh;
  RedrawWholeOverview(Window);
  TImage(Window.MapImage).Refresh;
end;

{ ADDRESS: MAIN 0x001731f8 }
procedure RestoreOverviewControlBitmap(var Image; ControlIndex: ShortInt; var Bitmap; var Window: TOverviewWindowView);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(GFX.PPointerSlot(@Image)^)).Handle;
{$ELSE}
  DestinationDC := TImage(GFX.PPointerSlot(@Image)^).Canvas.Handle;
{$ENDIF}
  SourceDC := TBitmap(GFX.PPointerSlot(@Bitmap)^).Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Right) -
      Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left) + 1,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Bottom) -
      Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top) + 1, SourceDC,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left,
    Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00173363 }
procedure SetOverviewImageBounds(Image: TImage; ControlIndex: ShortInt; var Window: TOverviewWindowView);
begin
  Image.Width := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Right) -
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left) + 1;
  Image.Height := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Bottom) -
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top) + 1;
  Image.Left := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left);
  Image.Top := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top);
{$IFDEF HD}
  if (Image = Window.HeadingImage) or (Image = TImage(Window.MenuImage)) then
    PrepareScaledBitmap(Image);
  ScaleChild(Image);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x0017346a }
procedure CopyOverviewImageBackground(var Image; ControlIndex: ShortInt; var Bitmap; var Window: TOverviewWindowView);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(GFX.PPointerSlot(@Image)^)).Handle;
{$ELSE}
  DestinationDC := TImage(GFX.PPointerSlot(@Image)^).Canvas.Handle;
{$ENDIF}
  SourceDC := TBitmap(GFX.PPointerSlot(@Bitmap)^).Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Right) -
      Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Left) + 1,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Bottom) -
      Integer(Window.LayoutControlBounds^[Window.LayoutIndex, ControlIndex].Top) + 1,
    SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00173553 }
procedure LayoutOverviewControls(var Window: TOverviewWindowView);
begin
  SetOverviewImageBounds(TImage(Window.MapImage), 9, Window);
  SetOverviewImageBounds(Window.HeadingImage, 1, Window);
  SetOverviewImageBounds(TImage(Window.VerticalScrollImage), 5, Window);
  SetOverviewImageBounds(TImage(Window.ReliefToggleImage), 4, Window);
  SetOverviewImageBounds(TImage(Window.MenuImage), 10, Window);
  Window.MapImageHeight := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 9].Bottom) -
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 9].Top) + 1;
  Window.MapImageWidth := Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 9].Right) -
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 9].Left) + 1;
  Window.MapScrollPixelY := GFX.MinInt32(Integer(Window.MapScrollPixelY), 502 - Window.MapImageHeight);
  Window.MapScrollPixelX := GFX.MinInt32(Integer(Window.MapScrollPixelX), 1002 - Window.MapImageWidth);
  InitializeOverviewVerticalScroll(0, 502 - Window.MapImageHeight, Window.MapScrollPixelY, Window);
  InitializeOverviewHorizontalScroll(0, 1002 - Window.MapImageWidth, Window.MapScrollPixelX, Window);
  if Window.LayoutIndex = 0 then
  begin
    CopyOverviewImageBackground(Window.HeadingImage, 1, Window.LargeHeadingBitmap, Window);
    CopyOverviewImageBackground(Window.VerticalScrollImage, 5, Window.LargeVerticalScrollBitmap, Window);
    CopyOverviewImageBackground(Window.MenuImage, 10, Window.LargeMenuBitmap, Window);
  end
  else
  begin
    CopyOverviewImageBackground(Window.HeadingImage, 1, Window.SmallHeadingBitmap, Window);
    CopyOverviewImageBackground(Window.VerticalScrollImage, 5, Window.SmallVerticalScrollBitmap, Window);
    CopyOverviewImageBackground(Window.MenuImage, 10, Window.SmallMenuBitmap, Window);
  end;
  if Window.ReliefEnabled = 1 then
    CopyOverviewImageBackground(Window.ReliefToggleImage, 4, Window.ReliefToggleBitmap, Window)
  else
    CopyOverviewImageBackground(Window.ReliefToggleImage, 4, Window.SlopeToggleBitmap, Window);
  DrawOverviewCloseCaption(Window);
  GFX.DrawBitmapText(Window.HeadingImage, 9, 0, 2,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 1].Right), 1, 1, PString(Window.HeadingCaption)^);
end;

{ ADDRESS: MAIN 0x001737f5 }
procedure TUebersichtsmap2.MapBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TOverviewPanAnchorView = packed record
    Prefix: array[0..459] of Byte;
    X, Y: Integer;
  end;
  POverviewPanAnchorView = ^TOverviewPanAnchorView;
var
  UnusedFrameLong: LongInt;
  CursorPos: TPoint;
begin
  if Shift = [ssLeft] then
  begin
    EraseOverviewViewportOutline(POverviewWindowView(Self)^);
{$IFDEF HD}
    CenterMainMapFromOverview(X, Y, POverviewWindowView(Self)^);
{$ELSE}
    X := X - OutlineGeometry.Rows[DATEN.MapFacing, 8];
    Y := Y - OutlineGeometry.Rows[DATEN.MapFacing, 9];
    PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateX :=
      (X + Integer(POverviewWindowView(Self)^.MapScrollPixelX)) div 2;
    PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateY :=
      Y + Integer(POverviewWindowView(Self)^.MapScrollPixelY);
    { kept: X and Y are not read again, but dropping this restore changes the generated code. }
    X := OutlineGeometry.Rows[DATEN.MapFacing, 8] + X;
    Y := OutlineGeometry.Rows[DATEN.MapFacing, 9] + Y;
{$ENDIF}
    DrawOverviewViewportOutline(POverviewWindowView(Self)^);
    TImage(POverviewWindowView(Self)^.MapImage).Refresh;
    RefreshMainMapScrollbars(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
    RedrawMainMap(@MAP.MainScreenFormPtr^);
  end
  else if Shift = [ssRight] then
  begin
{$IFDEF HD}
    with POverviewWindowView(Self)^ do
      PanOverviewMap(X - MapImageWidth div 2, Y - MapImageHeight div 2, POverviewWindowView(Self)^);
{$ELSE}
    POverviewPanAnchorView(Self)^.X := TUebersichtsmap2(MAP.OverviewMapFormPtr).Left +
      TImage(POverviewWindowView(Self)^.MapImage).Left +
      (Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Right) -
        Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Left)) div 2;
    POverviewPanAnchorView(Self)^.Y := TUebersichtsmap2(MAP.OverviewMapFormPtr).Top +
      TImage(POverviewWindowView(Self)^.MapImage).Top +
      (Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Bottom) -
        Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Top)) div 2;
    WinProcs.GetCursorPos(CursorPos);
    PanOverviewMap(-POverviewPanAnchorView(Self)^.X + CursorPos.X, -POverviewPanAnchorView(Self)^.Y + CursorPos.Y,
      POverviewWindowView(Self)^);
{$ENDIF}
    SyncOverviewScrollThumbs(POverviewWindowView(Self)^);
    TImage(POverviewWindowView(Self)^.MapImage).Refresh;
  end;
end;

{ ADDRESS: MAIN 0x001739b1 }
procedure TUebersichtsmap2.MapBildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameLongA, UnusedFrameLongB: LongInt;
begin
  if X < 0 then Exit;
  if X > POverviewWindowView(Self)^.{$IFDEF HD}MapImageWidth{$ELSE}MapImage^.Width{$ENDIF} then Exit;
  if Y < 0 then Exit;
  if Y > POverviewWindowView(Self)^.{$IFDEF HD}MapImageHeight{$ELSE}MapImage^.Height{$ENDIF} then Exit;
  if Shift <> [ssLeft] then Exit;
  EraseOverviewViewportOutline(POverviewWindowView(Self)^);
{$IFDEF HD}
  CenterMainMapFromOverview(X, Y, POverviewWindowView(Self)^);
{$ELSE}
  X := X - OutlineGeometry.Rows[DATEN.MapFacing, 8];
  Y := Y - OutlineGeometry.Rows[DATEN.MapFacing, 9];
  PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateX :=
    (X + Integer(POverviewWindowView(Self)^.MapScrollPixelX)) div 2;
  PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateY :=
    Y + Integer(POverviewWindowView(Self)^.MapScrollPixelY);
  { kept: X and Y are not read again, but dropping this restore changes the generated code. }
  X := OutlineGeometry.Rows[DATEN.MapFacing, 8] + X;
  Y := OutlineGeometry.Rows[DATEN.MapFacing, 9] + Y;
{$ENDIF}
  DrawOverviewViewportOutline(POverviewWindowView(Self)^);
  TImage(POverviewWindowView(Self)^.MapImage).Refresh;
  RefreshMainMapScrollbars(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
  RedrawMainMap(@MAP.MainScreenFormPtr^);
end;

{ ADDRESS: MAIN 0x00173aab }
procedure TUebersichtsmap2.MapBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then RedrawMainMap(@MAP.MainScreenFormPtr^);
end;

{ ADDRESS: MAIN 0x00173ac3 }
procedure TUebersichtsmap2.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DestinationDC, SourceDC: HDC;
begin
  if Integer(State.LayoutControlBounds^[State.LayoutIndex, 2].Right) >= X then
  begin
    if ssLeft in Shift then
    begin
      State.PressedControl := 2;
      SourceDC := TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
{$IFDEF HD}
      DestinationDC := LogicalCanvas(Ueberschriftbild).Handle;
{$ELSE}
      DestinationDC := Ueberschriftbild.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(DestinationDC, 0, 0, 16, 16, SourceDC, 0, 0, SRCCOPY);
      Ueberschriftbild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end
  else if Integer(State.LayoutControlBounds^[State.LayoutIndex, 3].Left) <= X then
  begin
    if ssLeft in Shift then
    begin
      State.PressedControl := 3;
      if State.LayoutIndex = 0 then
        SourceDC := State.SmallPressedHeadingBitmap.Canvas.Handle
      else
        SourceDC := State.LargePressedHeadingBitmap.Canvas.Handle;
{$IFDEF HD}
      DestinationDC := LogicalCanvas(Ueberschriftbild).Handle;
{$ELSE}
      DestinationDC := Ueberschriftbild.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(DestinationDC, State.LayoutControlBounds^[State.LayoutIndex, 3].Left, 0, 16, 16,
        SourceDC, 0, 0, SRCCOPY);
      Ueberschriftbild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end;
  end
  else
  begin
    State.PressedControl := 1;
{$IFDEF HD_WIN32}
    WinProcs.GetCursorPos(State.HeadingDragOffset);
    State.HeadingDragOffset.X := State.HeadingDragOffset.X -
      TUebersichtsmap2(MAP.OverviewMapFormPtr).Left;
    State.HeadingDragOffset.Y := State.HeadingDragOffset.Y -
      TUebersichtsmap2(MAP.OverviewMapFormPtr).Top;
{$ELSE}
    WinProcs.GetCursorPos(PPoint(@State.HeadingDragOffsetBytes)^);
    PPoint(@State.HeadingDragOffsetBytes)^.X := PPoint(@State.HeadingDragOffsetBytes)^.X -
      TUebersichtsmap2(MAP.OverviewMapFormPtr).Left;
    PPoint(@State.HeadingDragOffsetBytes)^.Y := PPoint(@State.HeadingDragOffsetBytes)^.Y -
      TUebersichtsmap2(MAP.OverviewMapFormPtr).Top;
{$ENDIF}
    TUebersichtsmap2(MAP.OverviewMapFormPtr).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
    State.HeadingDoubleClick := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00173c9b }
procedure TUebersichtsmap2.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
{$IFNDEF HD_WIN32}
type
  TOverviewHeadingDragView = packed record
    Prefix: array[0..435] of Byte;
    DragOffset, Cursor: TPoint;
  end;
  POverviewHeadingDragView = ^TOverviewHeadingDragView;
{$ENDIF}
begin
  if ssLeft in Shift then
    if State.PressedControl = 1 then
    begin
{$IFDEF HD_WIN32}
      WinProcs.GetCursorPos(State.HeadingDragCursor);
      Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width,
        GFX.MaxInt32(0, State.HeadingDragCursor.X - State.HeadingDragOffset.X));
      Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height,
        GFX.MaxInt32(0, State.HeadingDragCursor.Y - State.HeadingDragOffset.Y));
{$ELSE}
      WinProcs.GetCursorPos(POverviewHeadingDragView(Self)^.Cursor);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(POverviewHeadingDragView(Self)^.Cursor.X - POverviewHeadingDragView(Self)^.DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(POverviewHeadingDragView(Self)^.Cursor.Y - POverviewHeadingDragView(Self)^.DragOffset.Y))));
{$ENDIF}
    end;
end;

{ ADDRESS: MAIN 0x00173d2b }
procedure TUebersichtsmap2.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if State.PressedControl = 2 then
  begin
    RestoreOverviewControlBitmap(Ueberschriftbild, 2, State.SmallHeadingBitmap, POverviewWindowView(Self)^);
    Ueberschriftbild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if HitTestOverviewControl(X, Y, 2, POverviewWindowView(Self)^) <> 0 then
      CloseOverviewWindow(POverviewWindowView(Self)^);
  end
  else if State.PressedControl = 3 then
  begin
    if State.LayoutIndex = 0 then
      RestoreOverviewControlBitmap(Ueberschriftbild, 3, State.LargeHeadingBitmap, POverviewWindowView(Self)^)
    else
      RestoreOverviewControlBitmap(Ueberschriftbild, 3, State.SmallHeadingBitmap, POverviewWindowView(Self)^);
    Ueberschriftbild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if HitTestOverviewControl(X, Y, 3, POverviewWindowView(Self)^) <> 0 then
    begin
      if State.LayoutIndex = 0 then
        State.LayoutIndex := 1
      else
        State.LayoutIndex := 0;
      ResizeOverviewForLayout(POverviewWindowView(Self)^);
    end;
  end
  else if State.PressedControl = 1 then
    if State.HeadingDoubleClick = 0 then
      Height :=
      (Integer(State.LayoutControlBounds^[State.LayoutIndex, 0].Bottom) + 1){$IFDEF HD} * UIScale{$ENDIF};
  State.PressedControl := 0;
end;

{ ADDRESS: MAIN 0x00173e73 }
procedure ResizeOverviewForLayout(var Window: TOverviewWindowView);
begin
  TUebersichtsmap2(@Window).Height := 0;
  TUebersichtsmap2(@Window).Width :=
      (Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 0].Right) + 1){$IFDEF HD} * UIScale{$ENDIF};
  LayoutOverviewControls(Window);
  SelectOverviewLayer(10, Window);
  SyncOverviewScrollThumbs(Window);
  TUebersichtsmap2(@Window).Height :=
      (Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 0].Bottom) + 1){$IFDEF HD} * UIScale{$ENDIF};
end;

{ ADDRESS: MAIN 0x00173eee }
procedure DrawOverviewCloseCaption(var Window: TOverviewWindowView);
begin
  GFX.DrawBitmapText(Window.MenuImage, 9,
    Window.LayoutControlBounds^[Window.LayoutIndex, 21].Left,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 21].Top) + 8,
    Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 21].Right) -
      Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 21].Left),
    0, 1, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[13]);
end;

{ ADDRESS: MAIN 0x00173f7f }
procedure CloseOverviewWindow(var Window: TOverviewWindowView);
begin
  PlaySoundEffect(SoundWindowClose);
  TUebersichtsmap2(@Window).Height := 0;
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(ModeButtonOverviewMap);
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00173fab }
procedure ResetOverviewToLargeLayout(var Window: TOverviewWindowView);
begin
  Window.LayoutIndex := 0;
  if {$IFDEF HD_WIN32}TForm(@Window).Height{$ELSE}Window.WindowHeight{$ENDIF} > 0 then
  begin
    TUebersichtsmap2(@Window).Height := 0;
    TUebersichtsmap2(@Window).Width :=
      (Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 0].Right) + 1){$IFDEF HD} * UIScale{$ENDIF};
    LayoutOverviewControls(Window);
    SelectOverviewLayer(10, Window);
    SyncOverviewScrollThumbs(Window);
    TUebersichtsmap2(@Window).Height :=
      (Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 0].Bottom) + 1){$IFDEF HD} * UIScale{$ENDIF};
  end
  else
  begin
    TUebersichtsmap2(@Window).Width :=
      (Integer(Window.LayoutControlBounds^[Window.LayoutIndex, 0].Right) + 1){$IFDEF HD} * UIScale{$ENDIF};
    LayoutOverviewControls(Window);
    SelectOverviewLayer(10, Window);
    SyncOverviewScrollThumbs(Window);
  end;
end;

{ ADDRESS: MAIN 0x00174079 }
procedure ActivateOverviewWindow(var Window: TOverviewWindowView);
begin
  Window.MapScrollPixelX :=
    MaxInt32(MinInt32((PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateX + 10) * 2 -
          Window.MapImageWidth div 2, 1002 - Window.MapImageWidth), 0);
  Window.MapScrollPixelY :=
    MaxInt32(MinInt32(PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateY + 13 - Window.MapImageHeight div 2,
        502 - Window.MapImageHeight), 0);
  InitializeOverviewVerticalScroll(0, 502 - Window.MapImageHeight, Window.MapScrollPixelY, Window);
  InitializeOverviewHorizontalScroll(0, 1002 - Window.MapImageWidth, Window.MapScrollPixelX, Window);
  SelectOverviewLayer(10, Window);
  TControl(@Window).BringToFront;
  SyncOverviewScrollThumbs(Window);
  DrawOverviewCloseCaption(Window);
  TControl(@Window).Height :=
      (Window.LayoutControlBounds^[Window.LayoutIndex, 0].Bottom + 1){$IFDEF HD} * UIScale{$ENDIF};
{$IFDEF HD}
  RaiseGamePanel(TForm(@Window), TControl(MAP.MainScreenFormPtr));
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: MAIN 0x001741ad }
procedure LoadOverviewCaptionsAndBounds(var Window: TOverviewWindowView);
type
  TOverviewGameDirectoryPath = string[144];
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
  InputFile: Text;
  DataLine: string;
  TextDirectory: TOverviewGameDirectoryPath absolute MAP.TextFilesDirectory;
begin
  {$I-}
  Assign(InputFile, TextDirectory + 'Uebermap.txt');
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
    PHeadingCaptionLines(Window.HeadingCaption)^[ControlIndex] := DataLine;
  end;
  Close(InputFile);
  Assign(InputFile, MAP.GameDataDirectory + 'Uebermap.dat');
  Reset(InputFile);
  if not Eof(InputFile) then
    ReadLn(InputFile, DataLine)
  else
    Halt(0);
  for ControlIndex := 16 to 21 do
  begin
    if not Eof(InputFile) then
      ReadLn(InputFile, DataLine)
    else
      Halt(0);
    for BoundIndex := 0 to 3 do
    begin
      PPressedAtlasBoundWords(Window.PressedLayerAtlasBounds)^[ControlIndex, BoundIndex] :=
        StrToInt(Copy(DataLine, 1, BoundsFieldWidth));
      Delete(DataLine, 1, BoundsFieldWidth);
    end;
  end;
  if not Eof(InputFile) then
    ReadLn(InputFile, DataLine)
  else
    Halt(0);
  for Layout := 0 to 1 do
    for ControlIndex := 0 to 21 do
    begin
      if not Eof(InputFile) then
        ReadLn(InputFile, DataLine)
      else
        Halt(0);
      for BoundIndex := 0 to 3 do
      begin
        PLayoutBoundWords(Window.LayoutControlBounds)^[Layout, ControlIndex, BoundIndex] :=
          StrToInt(Copy(DataLine, 1, BoundsFieldWidth));
        Delete(DataLine, 1, BoundsFieldWidth);
      end;
    end;
  Close(InputFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x00174538 }
procedure InitializeOverviewWindow(var Window: TOverviewWindowView);
begin
  Window.MapTileAtlas := TBitmap.Create;
  Window.ViewportOutlineBitmap := TBitmap.Create;
  Window.LargeHeadingBitmap := TBitmap.Create;
  Window.SmallHeadingBitmap := TBitmap.Create;
  Window.LargePressedHeadingBitmap := TBitmap.Create;
  Window.SmallPressedHeadingBitmap := TBitmap.Create;
  Window.SlopeToggleBitmap := TBitmap.Create;
  Window.ReliefToggleBitmap := TBitmap.Create;
  Window.PressedSlopeToggleBitmap := TBitmap.Create;
  Window.PressedReliefToggleBitmap := TBitmap.Create;
  Window.LargeMenuBitmap := TBitmap.Create;
  Window.SmallMenuBitmap := TBitmap.Create;
  Window.PressedMenuAtlas := TBitmap.Create;
  Window.LargeVerticalScrollBitmap := TBitmap.Create;
  Window.SmallVerticalScrollBitmap := TBitmap.Create;
  Window.MapTileAtlas.LoadFromFile(MAP.BitmapDirectory + 'Ueberma2.BMP');
  Window.ViewportOutlineBitmap.LoadFromFile(MAP.BitmapDirectory + 'UeRecht.BMP');
  Window.LargeHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigueb.BMP');
  Window.SmallHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmaueb.BMP');
  Window.LargePressedHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigpre.BMP');
  Window.SmallPressedHeadingBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmapre.BMP');
  Window.SlopeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'uehoebut.BMP');
  Window.ReliefToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'ueschbut.BMP');
  Window.PressedSlopeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'uehoepre.BMP');
  Window.PressedReliefToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'ueschpre.BMP');
  Window.LargeMenuBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigmen.BMP');
  Window.SmallMenuBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmamen.BMP');
  Window.PressedMenuAtlas.LoadFromFile(MAP.BitmapDirectory + 'uemenpre.BMP');
  Window.LargeVerticalScrollBitmap.LoadFromFile(MAP.BitmapDirectory + 'uebigns.BMP');
  Window.SmallVerticalScrollBitmap.LoadFromFile(MAP.BitmapDirectory + 'uesmans.BMP');
  GetMem(Window.PressedLayerAtlasBounds, SizeOf(TOverviewLayerAtlasBounds));
  GetMem(Window.LayoutControlBounds, SizeOf(TOverviewLayoutBounds));
  GetMem(Window.HeadingCaption, SizeOf(string));
  LoadOverviewCaptionsAndBounds(Window);
  Window.MapImageWidth := 0;
  Window.MapImageHeight := 0;
  Window.SavedOnlyFirstWord := 0;
  Window.SavedOnlySecondWord := 0;
  Window.LayoutIndex := 0;
  Window.SavedOnlyByte := 0;
  Window.DraggingVerticalThumb := 0;
  Window.ScrollUpPressed := 0;
  Window.ScrollDownPressed := 0;
  Window.ReliefEnabled := 1;
  Window.SelectedLayerControl := 10;
  Window.PressedControl := 0;
  Window.LayerIndex := 5;
  LayoutOverviewControls(Window);
  TForm(@Window).Height := 0;
  TForm(@Window).Width :=
      (Window.LayoutControlBounds^[Window.LayoutIndex, 0].Right + 1){$IFDEF HD} * UIScale{$ENDIF};
  TForm(@Window).Top := 0;
  TForm(@Window).Left := 0;
  Window.MapScrollPixelX :=
    MaxInt32(MinInt32((PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateX + 10) * 2 -
          Window.MapImageWidth div 2, 1002 - Window.MapImageWidth), 0);
  Window.MapScrollPixelY :=
    MaxInt32(MinInt32(PMainViewportProjectionView(MainScreenFormPtr)^.ScrollCoordinateY + 13 - Window.MapImageHeight div 2,
        502 - Window.MapImageHeight), 0);
  InitializeOverviewVerticalScroll(0, 502 - Window.MapImageHeight, Window.MapScrollPixelY, Window);
  InitializeOverviewHorizontalScroll(0, 1002 - Window.MapImageWidth, Window.MapScrollPixelX, Window);
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x00174b29 }
procedure ReleaseOverviewWindowAssets(var Window: TOverviewWindowView);
begin
  TUebersichtsmap2(@Window).Hide;
  Window.MapTileAtlas.Free;
  Window.ViewportOutlineBitmap.Free;
  Window.LargeHeadingBitmap.Free;
  Window.SmallHeadingBitmap.Free;
  Window.LargePressedHeadingBitmap.Free;
  Window.SmallPressedHeadingBitmap.Free;
  Window.SlopeToggleBitmap.Free;
  Window.ReliefToggleBitmap.Free;
  Window.PressedSlopeToggleBitmap.Free;
  Window.PressedReliefToggleBitmap.Free;
  Window.LargeMenuBitmap.Free;
  Window.SmallMenuBitmap.Free;
  Window.PressedMenuAtlas.Free;
  Window.LargeVerticalScrollBitmap.Free;
  Window.SmallVerticalScrollBitmap.Free;
  FreeMem(Window.PressedLayerAtlasBounds, SizeOf(TOverviewLayerAtlasBounds));
  FreeMem(Window.LayoutControlBounds, SizeOf(TOverviewLayoutBounds));
  FreeMem(Window.HeadingCaption, SizeOf(string));
end;

{ ADDRESS: MAIN 0x00174c95 }
procedure TUebersichtsmap2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

{$F-}
  { ADDRESS: MAIN 0x00174c59 }
  procedure PanOverviewFromKeyboard(DeltaX, DeltaY: Integer);
  begin
    PanOverviewMap(DeltaX, DeltaY, POverviewWindowView(Self)^);
    SyncOverviewScrollThumbs(POverviewWindowView(Self)^);
    MapBild.Refresh;
  end;
{$F+}

begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  if (Key <> VK_RETURN) and SCHIRM.THauptschirm(MAP.MainScreenFormPtr).HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}{$ENDIF}
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      Ord('1'), VK_F1: SelectOverviewLayer(16, POverviewWindowView(Self)^);
      Ord('2'), VK_F2: SelectOverviewLayer(17, POverviewWindowView(Self)^);
      Ord('3'), VK_F3: SelectOverviewLayer(18, POverviewWindowView(Self)^);
      Ord('4'), VK_F4: SelectOverviewLayer(19, POverviewWindowView(Self)^);
      Ord('5'), VK_F5: SelectOverviewLayer(20, POverviewWindowView(Self)^);
      VK_END, VK_NUMPAD1: PanOverviewFromKeyboard(-20, 20);
      VK_DOWN, VK_NUMPAD2: PanOverviewFromKeyboard(0, 20);
      VK_NEXT, VK_NUMPAD3: PanOverviewFromKeyboard(20, 20);
      VK_LEFT, VK_NUMPAD4: PanOverviewFromKeyboard(-20, 0);
      VK_RIGHT, VK_NUMPAD6: PanOverviewFromKeyboard(20, 0);
      VK_HOME, VK_NUMPAD7: PanOverviewFromKeyboard(-20, -20);
      VK_UP, VK_NUMPAD8: PanOverviewFromKeyboard(0, -20);
      VK_PRIOR, VK_NUMPAD9: PanOverviewFromKeyboard(20, -20);
      VK_RETURN, VK_ESCAPE: CloseOverviewWindow(POverviewWindowView(Self)^);
{$IFDEF HD}{$IFDEF HD_WIN32}
      VK_SPACE: CloseOverviewWindow(POverviewWindowView(Self)^);
{$ELSE}
      VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}{$ELSE}
      VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
    else
      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = VK_F4 then
    begin
      Key := 255;
      CloseOverviewWindow(POverviewWindowView(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x00174e34 }
procedure WriteOverviewWindowState(var Stream: file; var Window: TOverviewWindowView);
begin
  {$I-}
  BlockWrite(Stream, Window.SelectedLayerControl, 1);
  BlockWrite(Stream, Window.LayerIndex, 1);
  BlockWrite(Stream, Window.PressedControl, 1);
  BlockWrite(Stream, Window.MapImageWidth, 2);
  BlockWrite(Stream, Window.MapImageHeight, 2);
  BlockWrite(Stream, Window.ReliefEnabled, 1);
  BlockWrite(Stream, Window.SavedOnlyFirstWord, 2);
  BlockWrite(Stream, Window.SavedOnlySecondWord, 2);
  BlockWrite(Stream, Window.LayoutIndex, 1);
  BlockWrite(Stream, Window.SavedOnlyByte, 1);
  BlockWrite(Stream, Window.DraggingVerticalThumb, 1);
  BlockWrite(Stream, Window.ScrollUpPressed, 1);
  BlockWrite(Stream, Window.ScrollDownPressed, 1);
  BlockWrite(Stream, Window.MapScrollPixelX, 4);
{$IFDEF HD_WIN32}
  WriteSavedPoint(Stream, Window.HeadingDragOffset);
  WriteSavedPoint(Stream, Window.HeadingDragCursor);
{$ELSE}
  BlockWrite(Stream, Window.HeadingDragOffsetBytes[0], 4);
  BlockWrite(Stream, Window.HeadingDragOffsetBytes[4], 4);
{$ENDIF}
  BlockWrite(Stream, Window.HorizontalThumbGrabX, 2);
  BlockWrite(Stream, Window.VerticalThumbGrabY, 2);
  BlockWrite(Stream, Window.VerticalScrollMaximum, 2);
  BlockWrite(Stream, Window.VerticalScrollMinimum, 2);
  BlockWrite(Stream, Window.VerticalScrollValue, 2);
  BlockWrite(Stream, Window.HorizontalScrollMaximum, 2);
  BlockWrite(Stream, Window.HorizontalScrollMinimum, 2);
  BlockWrite(Stream, Window.HorizontalScrollValue, 2);
  BlockWrite(Stream, Window.PanAnchorX, 4);
  BlockWrite(Stream, Window.SavedOnlyTailWord, 2);
  BlockWrite(Stream, Window.HeadingDoubleClick, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x001750de }
procedure ReadOverviewWindowState(var Stream: file; var Window: TOverviewWindowView);
begin
  {$I-}
  BlockRead(Stream, Window.SelectedLayerControl, 1);
  BlockRead(Stream, Window.LayerIndex, 1);
  BlockRead(Stream, Window.PressedControl, 1);
  BlockRead(Stream, Window.MapImageWidth, 2);
  BlockRead(Stream, Window.MapImageHeight, 2);
  BlockRead(Stream, Window.ReliefEnabled, 1);
  BlockRead(Stream, Window.SavedOnlyFirstWord, 2);
  BlockRead(Stream, Window.SavedOnlySecondWord, 2);
  BlockRead(Stream, Window.LayoutIndex, 1);
  BlockRead(Stream, Window.SavedOnlyByte, 1);
  BlockRead(Stream, Window.DraggingVerticalThumb, 1);
  BlockRead(Stream, Window.ScrollUpPressed, 1);
  BlockRead(Stream, Window.ScrollDownPressed, 1);
  BlockRead(Stream, Window.MapScrollPixelX, 4);
{$IFDEF HD_WIN32}
  ReadSavedPoint(Stream, Window.HeadingDragOffset);
  ReadSavedPoint(Stream, Window.HeadingDragCursor);
{$ELSE}
  BlockRead(Stream, Window.HeadingDragOffsetBytes[0], 4);
  BlockRead(Stream, Window.HeadingDragOffsetBytes[4], 4);
{$ENDIF}
  BlockRead(Stream, Window.HorizontalThumbGrabX, 2);
  BlockRead(Stream, Window.VerticalThumbGrabY, 2);
  BlockRead(Stream, Window.VerticalScrollMaximum, 2);
  BlockRead(Stream, Window.VerticalScrollMinimum, 2);
  BlockRead(Stream, Window.VerticalScrollValue, 2);
  BlockRead(Stream, Window.HorizontalScrollMaximum, 2);
  BlockRead(Stream, Window.HorizontalScrollMinimum, 2);
  BlockRead(Stream, Window.HorizontalScrollValue, 2);
  BlockRead(Stream, Window.PanAnchorX, 4);
  BlockRead(Stream, Window.SavedOnlyTailWord, 2);
  BlockRead(Stream, Window.HeadingDoubleClick, 1);
  {$I+}
end;
end.
