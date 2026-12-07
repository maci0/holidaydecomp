unit ANIM;
{ Pascal reconstruction of German code segment 17 (35517 bytes).
  Role: animdat1-4.dat, neintrag.dat: animation tables.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, SysUtils;

const
  UnassignedActorOffset = $FFFF;
type
  TSortedActorEntry = packed record
    ActorIndex: Word;
    Pad: Word;
    Key: SmallInt;
  end;
  TSortedActorEntries = array[0..1601] of TSortedActorEntry;
  PSortedActorEntries = ^TSortedActorEntries;
  TVisibleActorEntries = TSortedActorEntries;
  PVisibleActorEntries = ^TVisibleActorEntries;
  TMapImageReceiver = packed record
    Pad: array[0..0] of Byte;
  end;
  PMapImageReceiver = ^TMapImageReceiver;
  TAnimationMapWindowView = packed record
    Pad: array[0..387] of Byte;
    MapImage: PMapImageReceiver;
  end;
  PAnimationMapWindowView = ^TAnimationMapWindowView;
  TSignedActorSlotView = packed record
    TileX, TileY: SmallInt;
    PixelOffsetX, PixelOffsetY, KindSpecificSelector: Word;
    case Boolean of
      False: (SpriteIndex: Word; ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
        UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
        KindSpecificState: Word; KindSpecificValue: LongInt;
        KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word);
      True: (SignedSpriteIndex: Integer);
  end;
  TSignedActorSlots = array[0..1600] of TSignedActorSlotView;
  PSignedActorSlots = ^TSignedActorSlots;  { Non-owning signed-coordinate view of MAP.Slots. }
  TAnimationDirectionDelta = packed record X, Y: Integer; end;
  { Non-owning typed view of logical UBERMENU.Data3C00, bytes 0..66. }
  TAnimationControlView = packed record
    Prefix: array[0..45] of Byte;
    Deltas: array[0..4] of TAnimationDirectionDelta;
    UnresolvedControlFlag: Byte;
  end;
  { Typed span of the existing contiguous logical initialized copy, 3200..361F. }
  TAnimationLookupSpan = packed record
    Prefix: array[0..383] of Byte;
    StructureOffsets: array[0..3, 104..107] of TAnimationDirectionDelta;
    FacingSpriteBases: array[0..3, 53..58] of Integer;
    SpriteOffsets: array[0..3, 0..7] of Integer;
    case Boolean of
      False: (MotionRows: array[0..3, 0..15] of Integer;
        FacingOffsets: array[0..3, 0..2] of TAnimationDirectionDelta;
        FacingFrameRows: array[0..3, 0..39] of Integer);
      True: (UnsignedMotionRows: array[0..3, 0..15] of Word);
  end;
  TAnimationSpriteMetrics = packed record
    case Boolean of
      False: (Height, Width, MaskX, MaskY, SourceX, SourceY: Integer;
        UnresolvedBytes: array[0..7] of Byte; SheetIndex: Integer);
      True: (UnsignedHeight, UnsignedWidth, UnsignedMaskX, UnsignedMaskY: Word);
  end;
  TAnimationSpriteMetricsTable = array[0..682] of TAnimationSpriteMetrics;
  PAnimationSpriteMetricsTable = ^TAnimationSpriteMetricsTable;
  TAnimationByteFrameGrid = packed array[0..39, 0..46, 0..3] of Byte;
  PAnimationByteFrameGrid = ^TAnimationByteFrameGrid;
  TAnimationFrame = packed record
    case Boolean of
      False: (X, Y, Direction: Integer);
      True: (OffsetX, OffsetY, UnsignedDirection: Word);
  end;
  TAnimationFrames = array[0..7, 0..15] of TAnimationFrame;
  PAnimationFrames = ^TAnimationFrames;
  TCoordinateFrameBanks = array[0..15, 0..30] of TAnimationFrame;
  PCoordinateFrameBanks = ^TCoordinateFrameBanks;
  TActorPositionSlot = packed record Position: LongInt; Tail: array[0..35] of Byte; end;
  TActorPositionSlots = array[0..1600] of TActorPositionSlot;
  PActorPositionSlots = ^TActorPositionSlots;
  { DS read span for signed orientation and every byte-valued terrain result. }
  TKind65OffsetSpan = packed record
    Prefix: array[0..87] of Byte;
    Offsets: array[-128..127, 0..1] of TAnimationDirectionDelta;
    Overflow: array[0..1015] of Byte;
  end;
  TAnimationSpriteWords = array[0..682, 0..10] of Integer;
  PAnimationSpriteWords = ^TAnimationSpriteWords;
  TAnimationByteRows = array[0..100, 0..3] of Byte;
  PAnimationByteRows = ^TAnimationByteRows;
  TAnimationFrameRange = packed record LastFrame, InitialFrame: Integer; end;
  TAnimationMovementData = packed record
    Prefix: array[0..31] of Byte;
    Ranges: array[0..15] of TAnimationFrameRange;
    MotionDeltas: array[0..15] of TAnimationDirectionDelta;
    SiteGap: array[0..215] of Byte;
    StateToMotion: array[0..24] of Byte; Alignment: Byte;
    DirectionToMotion: array[0..15] of Byte; Tail: array[0..93] of Byte;
  end;
const
  VisibleActorEntriesSize = 1 div Ord(SizeOf(TVisibleActorEntries) = $258C);

procedure ClearAnimationControlFlag;
function IsPackedPositionVisible(Position: LongInt): Byte;
procedure SpawnFloatingValueIndicator(Position, Value: LongInt);
procedure SpawnActorAtPosition(Position: LongInt; Kind: Word);
function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;
function RemoveFirstOriginLinkedActor(OriginY, OriginX: Word): Boolean;
function RemoveOriginLinkedActors(OriginY, OriginX: Word): Boolean;
procedure RemoveActorSlot(ActorIndex: Word);
procedure SaveActorBackgroundForDrawing(ActorIndex: Word);
procedure CollectAndSortVisibleActors;
procedure RenderSortedVisibleActors;
procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; DrawTerrainOcclusion: Byte;
  UnusedSpriteWord: Word; SpriteSourceMode, FirstOcclusionIndex: Byte);
function HasActorSpawnConflict(TileY, TileX, Kind, Unused: Word): Boolean;
function HasAnyActorAtTile(TileY, TileX: Word): Boolean;
function GetRotatedTileVariant(TileX, TileY: Word): Byte;
function GetViewCornerHeightOrZero(TileX, TileY: Word): Byte;
procedure UpdateKind17To22SpriteOffsets(ActorIndex: Word);
function MatchesActorStepTerrain(Direction: Byte; ActorIndex: Word): Boolean;
function NextTileMatchesAnyLayerState(Direction, ActorIndex: Word; State1, State2, State3, State4, State5, State6:
  Byte): Boolean;
function IsNextActorStepBlocked(Direction, ActorIndex: Word): Boolean;
procedure ClearActorTileLayers(ActorIndex: Word);
procedure ClearActorTransitionTileLayers(ActorIndex: Word);
procedure PlaceActorStateInTileLayer(ActorIndex: Word);
procedure ReserveNextActorTileState(ActorIndex, Direction: Word);
procedure UpdateActorMotionForTerrain(ActorIndex, MotionState, Direction: Word);
procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);
procedure ClearTileActorsAndSpawnKind37(TileY, TileX: Integer);
procedure RemoveKind38ActorsInFootprint(TileY, TileX: SmallInt; TileKind: Byte);
procedure ClearInitialObjectKinds(UnusedFirst, UnusedSecond: Word);
procedure ClearInitialActorSlotKinds;
procedure UpdateKind34To36SpriteOffsets(ActorIndex: Word);
procedure UpdateKind32To33SpriteOffsets(ActorIndex: Word);
procedure UpdateKind46PairedSpritesAndOffsets(ActorIndex: Word);
procedure HideFilteredActorKinds;
procedure ShowFilteredActorKinds;
procedure RenderAnimationFrame;
procedure InitializeAnimationSubsystem;
procedure ReleaseAnimationSubsystem;
procedure WriteAnimationState(var StateFile: file);
procedure ReadAnimationState(var StateFile: file);
var
  SortAnchor17: array[0..15] of Byte;


implementation

{$IFDEF ENGLISH}
uses WINPROCS, DUMMY, BACKGROU, DATEN, GFX, DARSTELL, WAVEFX, SCHLUSS, UBERMENU, EREIGN, OBJEKT,
  SOUND, MAP;
{$ELSE}
uses WinProcs, BACKGROU, DUMMY, DATEN, GFX, DARSTELL, SCHLUSS, UBERMENU, EREIGN, OBJEKT, SOUND,
  MAP;
{$ENDIF}


{ ADDRESS: MAIN 0x00110002 }
procedure ClearAnimationControlFlag;
var ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
begin
  ControlData.UnresolvedControlFlag := 0;
end;

{ ADDRESS: MAIN 0x0011000c }
function IsPackedPositionVisible(Position: LongInt): Byte;
type TPackedTileCoordinates=packed record X,Y:Integer;end;
var
  Spare: LongInt; { Preserve the native six-byte frame. }
  Coordinates: TPackedTileCoordinates absolute Position;
begin
  IsPackedPositionVisible := Byte(DARSTELL.IsMapTileVisible(Coordinates.X, Coordinates.Y));
end;

{$F-}
{ ADDRESS: MAIN 0x00110025 }
procedure AssignActorSlotFields(ActorIndex: Word; TileX, TileY, PixelOffsetX, PixelOffsetY, KindSpecificSelector,
  SpriteIndex: Word; UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, ActorKind: Byte;
  KindSpecificState: Word; KindSpecificValue: LongInt;
  KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word);
begin
  PActorStates(Slots)^[ActorIndex].TileX := TileX;
  PActorStates(Slots)^[ActorIndex].TileY := TileY;
  PActorStates(Slots)^[ActorIndex].PixelOffsetX := PixelOffsetX;
  PActorStates(Slots)^[ActorIndex].PixelOffsetY := PixelOffsetY;
  PActorStates(Slots)^[ActorIndex].KindSpecificSelector := KindSpecificSelector;
  PActorStates(Slots)^[ActorIndex].SpriteIndex := SpriteIndex;
  PActorStates(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := UnresolvedByteBeforeOcclusion;
  PActorStates(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := SkipOcclusionAndTileCleanup;
  PActorStates(Slots)^[ActorIndex].Visible := Visible;
  PActorStates(Slots)^[ActorIndex].Kind := ActorKind;
  PActorStates(Slots)^[ActorIndex].KindSpecificState := KindSpecificState;
  PActorStates(Slots)^[ActorIndex].KindSpecificValue := KindSpecificValue;
  PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord := KindSpecificFirstWord;
  PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord := KindSpecificSecondWord;
  PActorStates(Slots)^[ActorIndex].OriginTileX := OriginTileX;
  PActorStates(Slots)^[ActorIndex].OriginTileY := OriginTileY;
  PActorStates(Slots)^[ActorIndex].KindSpecificTailWord := KindSpecificTailWord;
end;
{$F+}

{ ADDRESS: MAIN 0x00110153 }
procedure SpawnFloatingValueIndicator(Position, Value: LongInt);
var
  ActorIndex: Integer;
begin
  for ActorIndex := 36 to 46 do
    if PActorStates(Slots)^[ActorIndex].Kind = 0 then
    begin
      PActorStates(Slots)^[ActorIndex].Kind := 1;
      PActorStates(Slots)^[ActorIndex].Position := Position;
      PActorStates(Slots)^[ActorIndex].PixelOffsetY := 15;
      PActorStates(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
      PActorStates(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
      PActorStates(Slots)^[ActorIndex].Visible := 1;
      PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
      PActorStates(Slots)^[ActorIndex].KindSpecificValue := Value;
      PActorStates(Slots)^[ActorIndex].SpriteIndex := 0;
      ActorIndex := 46;
    end;
end;

{ ADDRESS: MAIN 0x00110324 }
procedure SpawnActorAtPosition(Position: LongInt; Kind: Word);
type
  TSpawnActorStates = array[0..1600] of MAP.TActorRuntimeStateView;
  PSpawnActorStates = ^TSpawnActorStates;
  TSpawnLookupView = packed record
    Prefix: array[0..1] of Byte;
    case Byte of
      0: (StructureOffsets: array[0..255] of TAnimationDirectionDelta);
      1: (Skip: array[0..431] of Byte; SpriteOffsets: array[0..61] of Word);
  end;
  TSpawnVehicle = packed record
    FirstOffsetX, FirstOffsetY, OpaqueWord04, OpaqueWord06, Kind: Integer;
    SecondOffsetX, SecondOffsetY, OpaqueWord0E, OpaqueWord10: Integer;
  end;
  TSpawnVehicles = packed record
    Prefix: array[0..463] of Byte;
    Rows: array[-40..215] of TSpawnVehicle;
  end;
var
  ActorIndex, PairedActorIndex: Integer;
  UsedHighWaterSlot: Boolean;
  Origin: GFX.TMapPoint;
  StructureKind: Word;
  Point: GFX.TMapPoint absolute Position;
  Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
  SpawnLookup: TSpawnLookupView absolute UBERMENU.Data3A00;
  Vehicles: TSpawnVehicles absolute SCHLUSS.Data3200;
  FrameRanges: TAnimationMovementData absolute UBERMENU.Data3600;
  Kind65Offsets: TKind65OffsetSpan absolute UBERMENU.Data3600;
  ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
  SpawnOriginPosition: LongInt absolute MAP.SpawnOriginLowWord;
begin
  if (Kind <> 7) and (Kind <> 8) and (Kind <> 9) and (Kind <> 46) then
  begin
    UsedHighWaterSlot := False;
    for ActorIndex := 47 to Integer(ActorSlotHighWater) do
      if (PSignedActorSlots(Slots)^[ActorIndex].Kind = 0) and (ActorIndex < 1400) then
      begin
        if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
          case Kind of
            17, 18, 19, 20, 21, 22:
            begin
              if not HasActorSpawnConflict(Point.Y, Point.X, Kind, ActorIndex) then
              begin
                PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
                PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
                PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := ((Kind - 17) shl 3) + 157;
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector := 2;
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 2;
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 0;
                PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX :=
                  PAnimationByteFrameGrid(ActorFrameTable)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
                    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue), 0];
                PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY :=
                  PAnimationByteFrameGrid(ActorFrameTable)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
                    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue), 1];
                case DUMMY.ReadBoundedTerrainBaseKind(Point.X, Point.Y) of
                  10, 12, 14, 16, 25, 27, 29, 31: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 2;
                  11, 13, 15, 26, 28, 30: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
                  17, 32: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 4;
                  18, 33: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 6;
                  19, 34: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 8;
                  20, 35: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 10;
                  21, 36, 51: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 12;
                  22, 37, 52: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 14;
                  23, 38, 53: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 17;
                  24, 39, 54: PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 18;
                end;
                PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
                PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
                PrimaryActorTileStateMap^[Integer(Point.X), Integer(Point.Y)] :=
                  Byte(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
                UpdateKind17To22SpriteOffsets(ActorIndex);
                PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition := SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            end;
            2:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 28 - ((PSignedActorSlots(Slots)^[ActorIndex].TileX
                +
                PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 28);
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue :=
                Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState) + 700;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex :=
                SpawnLookup.SpriteOffsets[(Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState) +
                  PSignedActorSlots(Slots)^[ActorIndex].TileX +
                  PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 28 + 22] + 24;
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(1);
              PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
                Byte(Kind);
            end;
            3:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 255;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex :=
                SpawnLookup.SpriteOffsets[(Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState) +
                  PSignedActorSlots(Slots)^[ActorIndex].TileX +
                  PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 12 + 10] + 24;
              PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
                Byte(Kind);
            end;
            4:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 255;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex :=
                SpawnLookup.SpriteOffsets[(Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState) +
                  PSignedActorSlots(Slots)^[ActorIndex].TileX +
                  PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 10] + 24;
            end;
            26:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
              PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 34;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-13);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 12;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 227;
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(6);
            end;
            27:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
              PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 6;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-11);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 40;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 239;
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(30);
            end;
            28:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
              PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 50;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-7);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 8;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 259;
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(25);
            end;
            29:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
              PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 55;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-39);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 8;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 267;
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(7);
            end;
            30:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
              PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := Word(-36);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-33);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 8;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 275;
            end;
            31:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
              PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 9;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-8);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 8;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 283;
            end;
            32:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 0;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 291;
              PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition := Position;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord :=
                LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileX) + LongInt(Word(Random(5))) -
                2;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord :=
                LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileY) + LongInt(Word(Random(5))) -
                2;
              PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
                Byte(Kind);
              PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition := SpawnOriginPosition;
              MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
            end;
            33:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 0;
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 299;
              PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition := Position;
              PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition := Position;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord :=
                LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileX) + LongInt(Word(Random(5))) -
                2;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord :=
                LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileY) + LongInt(Word(Random(5))) -
                2;
              PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
                Byte(Kind);
              PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition := SpawnOriginPosition;
              MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
            end;
            34, 35, 36:
            begin
              PActorPositionSlots(Slots)^[ActorIndex].Position := OBJEKT.GetNearestMapCorner(Position);
              StructureKind := DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y);
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord := Integer(Point.X) +
                SpawnLookup.StructureOffsets[StructureKind].X;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord := Integer(Point.Y) +
                SpawnLookup.StructureOffsets[StructureKind].Y;
              PSpawnActorStates(Slots)^[ActorIndex].SpawnOriginPosition :=
                PActorPositionSlots(Slots)^[ActorIndex].Position;
              PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
              PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
              PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 0;
              PSignedActorSlots(Slots)^[ActorIndex].KindSpecificTailWord := 0;
              case Kind of
                34: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 307;
                35: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 315;
                36: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 323;
              end;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
              PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 0;
              PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
                Byte(Kind);
            end;
            38:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                6,
                Word(-4),
                0,
                339,
                1,
                0,
                1,
                Byte(Kind),
                0,
                20,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then
                case Word(Random(5)) of
                  0:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(19);
                  1:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(33);
                  2:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(38);
                  3:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(39);
                  4:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(32);
                end;
            end;
            39:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                14,
                3,
                0,
                359,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
            end;
            40:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                33,
                5,
                0,
                364,
                1,
                0,
                1,
                Byte(Kind),
                0,
                32,
                0,
                0,
                0,
                0,
                0);
            end;
            41:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                32,
                3,
                0,
                372,
                1,
                0,
                1,
                Byte(Kind),
                0,
                8,
                0,
                0,
                0,
                0,
                0);
            end;
            48:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                25,
                15,
                0,
                432,
                1,
                0,
                1,
                Byte(Kind),
                0,
                6,
                0,
                0,
                0,
                0,
                0);
            end;
            49:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                19,
                Word(-2),
                0,
                438,
                1,
                0,
                1,
                Byte(Kind),
                0,
                9,
                0,
                0,
                0,
                0,
                0);
            end;
            50:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                24,
                Word(-22),
                0,
                447,
                1,
                0,
                1,
                Byte(Kind),
                0,
                7,
                0,
                0,
                0,
                0,
                0);
            end;
            51:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                Maps.StructureOffsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y)].X +
                  Integer(Origin.X),
                Maps.StructureOffsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y)].Y +
                  Integer(Origin.Y),
                26,
                Word(-7),
                0,
                454,
                1,
                0,
                1,
                Byte(Kind),
                0,
                7,
                0,
                0,
                0,
                0,
                0);
            end;
            52:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                Word(-29),
                Word(-34),
                0,
                461,
                1,
                0,
                1,
                Byte(Kind),
                0,
                17,
                0,
                0,
                0,
                0,
                0);
            end;
            53:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                UnassignedActorOffset,
                12,
                0,
                Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                1,
                0,
                1,
                Byte(Kind),
                0,
                4,
                MAP.InitialEffectTileTravelCount,
                4,
                0,
                0,
                0);
              OBJEKT.UpdateActorNegativeYOffsets(ActorIndex);
            end;
            54:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                27,
                12,
                0,
                Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                1,
                0,
                1,
                Byte(Kind),
                0,
                4,
                MAP.InitialEffectTileTravelCount,
                4,
                0,
                0,
                0);
              OBJEKT.UpdateActorNegativeXOffsets(ActorIndex);
            end;
            55:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                7,
                11,
                0,
                Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                1,
                0,
                1,
                Byte(Kind),
                0,
                4,
                MAP.InitialEffectTileTravelCount,
                2,
                0,
                0,
                0);
              OBJEKT.UpdateActorTwoStepNegativeYOffsets(ActorIndex);
            end;
            56:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                25,
                11,
                0,
                Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                1,
                0,
                1,
                Byte(Kind),
                0,
                4,
                MAP.InitialEffectTileTravelCount,
                2,
                0,
                0,
                0);
              OBJEKT.UpdateActorTwoStepNegativeXOffsets(ActorIndex);
            end;
            57:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                16,
                7,
                0,
                Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                1,
                0,
                1,
                Byte(Kind),
                0,
                4,
                MAP.InitialEffectTileTravelCount,
                0,
                0,
                0,
                0);
            end;
            58:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                16,
                7,
                0,
                Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                1,
                0,
                1,
                Byte(Kind),
                0,
                4,
                MAP.InitialEffectTileTravelCount,
                0,
                0,
                0,
                0);
            end;
            59:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                Word(-16),
                Word(-29),
                0,
                502,
                1,
                0,
                1,
                Byte(Kind),
                0,
                20,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(42);
            end;
            60:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                8,
                Word(-89),
                0,
                504,
                1,
                0,
                1,
                Byte(Kind),
                0,
                20,
                0,
                0,
                0,
                0,
                0);
            end;
            61:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                7,
                Word(-15),
                0,
                514,
                1,
                0,
                1,
                Byte(Kind),
                0,
                20,
                0,
                0,
                0,
                0,
                0);
            end;
            62:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 2].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 2].Y + Integer(Origin.Y)),
                54,
                Word(-33),
                0,
                524,
                1,
                0,
                1,
                Byte(Kind),
                0,
                18,
                0,
                0,
                0,
                0,
                0);
            end;
            63:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                0,
                2,
                0,
                533,
                1,
                0,
                1,
                Byte(Kind),
                0,
                40,
                0,
                0,
                0,
                0,
                0);
            end;
            64:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                10,
                2,
                0,
                543,
                1,
                0,
                1,
                Byte(Kind),
                0,
                20,
                0,
                0,
                0,
                0,
                0);
            end;
            65:
            begin
              ControlData.UnresolvedControlFlag := 1;
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                Kind65Offsets.Offsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y)].X +
  Integer(Origin.X),
                Kind65Offsets.Offsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y)].Y +
  Integer(Origin.Y),
                18,
                12,
                0,
                553,
                1,
                0,
                1,
                Byte(Kind),
                0,
                255,
                0,
                0,
                0,
                0,
                0);
            end;
            66:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                19,
                12,
                0,
                563,
                1,
                0,
                1,
                Byte(Kind),
                0,
                255,
                0,
                0,
                0,
                0,
                0);
            end;
            67:
            begin
              AssignActorSlotFields(
                ActorIndex,
                Point.X,
                Point.Y,
                25,
                14,
                0,
                573,
                1,
                0,
                1,
                Byte(Kind),
                0,
                100,
                0,
                0,
                0,
                0,
                0);
            end;
            68:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                2,
                Word(-35),
                0,
                583,
                1,
                0,
                1,
                Byte(Kind),
                0,
                100,
                0,
                0,
                0,
                0,
                0);
            end;
            69:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                16,
                Word(-7),
                0,
                593,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
            end;
            71:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                59,
                2,
                0,
                603,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(40);
            end;
            72:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                Word(-8),
                Word(-4),
                0,
                613,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(40);
            end;
            73:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                49,
                Word(-9),
                0,
                623,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(40);
            end;
            74:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                22,
                0,
                0,
                633,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(40);
            end;
            75:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                27,
                11,
                0,
                643,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(40);
            end;
            76:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y)),
                10,
                Word(-12),
                0,
                653,
                1,
                0,
                1,
                Byte(Kind),
                0,
                10,
                0,
                0,
                0,
                0,
                0);
              if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(40);
            end;
            77:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                0,
                Word(-55),
                0,
                663,
                1,
                0,
                1,
                Byte(Kind),
                0,
                60,
                0,
                0,
                0,
                0,
                0);
            end;
            78:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                64,
                Word(-23),
                0,
                673,
                1,
                0,
                1,
                Byte(Kind),
                0,
                60,
                0,
                0,
                0,
                0,
                0);
            end;
            79:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                0,
                9,
                0,
                663,
                1,
                0,
                1,
                Byte(Kind),
                0,
                60,
                0,
                0,
                0,
                0,
                0);
            end;
            80:
            begin
              GFX.NormalizeMapPoint(Position, Origin);
              AssignActorSlotFields(
                ActorIndex,
                (Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X)),
                (Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y)),
                0,
                Word(-23),
                0,
                663,
                1,
                0,
                1,
                Byte(Kind),
                0,
                60,
                0,
                0,
                0,
                0,
                0);
            end;
          end;
        case Kind of
          6: ;
          25:
          begin
            PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
            PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
            PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
            PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
            PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
            PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
            PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 8;
            PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 219;
            PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 31 -
              PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
                Slots)^[ActorIndex].SpriteIndex].Width
                div 2;
            PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 16 -
              PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
                Slots)^[ActorIndex].SpriteIndex].Height
                div 2;
            if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then
              case Word(Random(2)) of
                0:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(22);
                1:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(23);
              end;
          end;
          37:
          begin
            PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
            PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
            PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
            PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
            PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
            PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
            PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 8;
            PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 331;
            PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 31 -
              PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
                Slots)^[ActorIndex].SpriteIndex].Width
                div 2;
            PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := 16 -
              PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
                Slots)^[ActorIndex].SpriteIndex].Height
                div 2;
            if IsPackedPositionVisible(PActorPositionSlots(Slots)^[ActorIndex].Position) <> 0 then
              case Word(Random(2)) of
                0:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(21);
                1:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(5);
              end;
          end;
          42:
          begin
            AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 0, 0, 0, GetRotatedTileVariant(Point.X, Point.Y) + 380,
              1, 1, 1, Byte(Kind), 0,
              10, 0, 0, 0, 0, 0);
          end;
          70:
          begin
            AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 0, 0, 0, GetRotatedTileVariant(Point.X, Point.Y) + 380,
              1, 1, 1, Byte(Kind), 0,
              100, 0, 0, 0, 0, 0);
          end;
          43, 44, 45:
          begin
            AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 0, 0, 0, (Kind - 43) * 3 + 399, 1, 0, 1, Byte(Kind), 0,
              30, 0, 0, 0, 0, 0);
            PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
              Byte(Kind);
          end;
        end;
        if ActorIndex = Integer(ActorSlotHighWater) then UsedHighWaterSlot := True;
        ActorIndex := ActorSlotHighWater;
      end;
    if (UsedHighWaterSlot = True) and (Integer(ActorSlotHighWater) < 1400) then Inc(ActorSlotHighWater);
  end
  else if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    for ActorIndex := 1400 to 1500 do
      if PSignedActorSlots(Slots)^[ActorIndex].Kind = 0 then
      begin
        if Kind <> 46 then
        begin
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector :=
            Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].Kind;
          case PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector of
            25: if Word(Random(2)) = 1 then
              begin
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y)))
                   - 1) * 9) div 24 + Integer(Point.X) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetX;
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetY + Integer(Point.Y);
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetX + Integer(Point.X);
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetY + Integer(Point.Y);
              end
              else
              begin
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y)))
                   - 1) * 9) div 24 + Integer(Point.X) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetX;
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetY + Integer(Point.Y);
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetX + Integer(Point.X);
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetY + Integer(Point.Y);
              end;
            31: if Word(Random(2)) = 1 then
              begin
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetX + Integer(Point.X);
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y)))
                   - 1) * 9) div 24 + Integer(Point.Y) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetY;
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetX + Integer(Point.X);
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].FirstOffsetY + Integer(Point.Y);
              end
              else
              begin
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetX + Integer(Point.X);
                PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y)))
                   - 1) * 9) div 24 + Integer(Point.Y) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetY;
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetX + Integer(Point.X);
                PSignedActorSlots(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) -
                    40].SecondOffsetY + Integer(Point.Y);
              end;
          end;
          PairedActorIndex := ActorIndex + 100;
          PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
          PActorPositionSlots(Slots)^[ActorIndex].Position :=
            OBJEKT.GetNearestMapCorner(PSpawnActorStates(Slots)^[ActorIndex].SpawnTargetPosition);
          PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := 0;
          PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Word(-5);
          PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
          PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
          PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 0;
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue := 0;
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := (PSignedActorSlots(Slots)^[ActorIndex].Kind - 7) * 8 + 107 +
            Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificTailWord := 220;
          PSignedActorSlots(Slots)^[PairedActorIndex].Kind := Byte(Kind + 3);
          PActorPositionSlots(Slots)^[PairedActorIndex].Position := PActorPositionSlots(Slots)^[ActorIndex].Position;
          PSignedActorSlots(Slots)^[PairedActorIndex].KindSpecificSelector :=
            PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector;
          PSignedActorSlots(Slots)^[PairedActorIndex].PixelOffsetX := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].KindSpecificState := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].SpriteIndex := (PSignedActorSlots(Slots)^[ActorIndex].Kind - 7) * 8 +
            131 +
            Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
          PSignedActorSlots(Slots)^[PairedActorIndex].KindSpecificValue := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].PixelOffsetY := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].UnresolvedByteBeforeOcclusion := 1;
          PSignedActorSlots(Slots)^[PairedActorIndex].SkipOcclusionAndTileCleanup := 1;
          PSignedActorSlots(Slots)^[PairedActorIndex].Visible := 1;
          ActorIndex := 1500;
        end
        else
        begin
          PairedActorIndex := ActorIndex + 100;
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord := 3;
          PSignedActorSlots(Slots)^[ActorIndex].Kind := Byte(Kind);
          PActorPositionSlots(Slots)^[ActorIndex].Position := Position;
          PSignedActorSlots(Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 1;
          PSignedActorSlots(Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
          PSignedActorSlots(Slots)^[ActorIndex].Visible := 1;
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector := Word(Random(8));
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState := 20;
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue :=
            FrameRanges.Ranges[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector].InitialFrame;
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := 408;
          PSignedActorSlots(Slots)^[ActorIndex].KindSpecificTailWord := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].Kind := Byte(Kind + 1);
          PActorPositionSlots(Slots)^[PairedActorIndex].Position := PActorPositionSlots(Slots)^[ActorIndex].Position;
          PSignedActorSlots(Slots)^[PairedActorIndex].KindSpecificSelector :=
            PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector;
          PSignedActorSlots(Slots)^[PairedActorIndex].PixelOffsetX := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].KindSpecificState := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].KindSpecificValue := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].PixelOffsetY := 0;
          PSignedActorSlots(Slots)^[PairedActorIndex].UnresolvedByteBeforeOcclusion := 1;
          PSignedActorSlots(Slots)^[PairedActorIndex].SkipOcclusionAndTileCleanup := 1;
          PSignedActorSlots(Slots)^[PairedActorIndex].Visible := 1;
          UpdateKind46PairedSpritesAndOffsets(ActorIndex);
          ActorIndex := 1500;
          PrimaryActorTileStateMap^[Integer(Point.X), Integer(Point.Y)] := 1;
        end;
      end;
end;

{ ADDRESS: MAIN 0x00112c04 }
function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;
type
  PLongIntValue = ^LongInt;
begin
  PLongIntValue(@SpawnOriginLowWord)^ := OriginPosition;
  SpawnActorAtPosition(MAP.PLongIntValue(@SpawnX)^, ActorKind);
  if SpawnOriginLowWord = UnassignedSpawnOrigin then
    TrySpawnOriginLinkedActor := True
  else
    TrySpawnOriginLinkedActor := False;
end;

{ ADDRESS: MAIN 0x00112c3b }
function RemoveFirstOriginLinkedActor(OriginY, OriginX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  RemoveFirstOriginLinkedActor := False;
  for ActorIndex := 47 to ActorSlotHighWater do
    with PSignedActorSlots(Slots)^[ActorIndex] do
      case Kind of
        17, 18, 19, 20, 21, 22:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            ClearActorTransitionTileLayers(ActorIndex);
            RemoveActorSlot(ActorIndex);
            RemoveFirstOriginLinkedActor := True;
            PrimaryActorTileStateMap^[TileX, TileY] := 255;
            ActorIndex := ActorSlotHighWater;
          end;
        32, 33:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            RemoveActorSlot(ActorIndex);
            RemoveFirstOriginLinkedActor := True;
            PrimaryActorTileStateMap^[TileX, TileY] := 255;
            ActorIndex := ActorSlotHighWater;
          end;
      end;
end;

{ ADDRESS: MAIN 0x00112d2a }
function RemoveOriginLinkedActors(OriginY, OriginX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  RemoveOriginLinkedActors := False;
  for ActorIndex := 47 to ActorSlotHighWater do
    with PSignedActorSlots(Slots)^[ActorIndex] do
      case Kind of
        17, 18, 19, 20, 21, 22:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            ClearActorTransitionTileLayers(ActorIndex);
            RemoveActorSlot(ActorIndex);
            RemoveOriginLinkedActors := True;
          end;
        32, 33:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            PrimaryActorTileStateMap^[TileX, TileY] := 255;
            RemoveActorSlot(ActorIndex);
            RemoveOriginLinkedActors := True;
          end;
      end;
end;

{ ADDRESS: MAIN 0x00112df2 }
procedure RemoveActorSlot(ActorIndex: Word);
begin
  case PSignedActorSlots(Slots)^[ActorIndex].Kind of
    7, 8, 9, 46:
      begin
        PSignedActorSlots(Slots)^[ActorIndex].Kind := 0;
        PSignedActorSlots(Slots)^[ActorIndex + 100].Kind := 0;
      end;
    17, 18, 19, 20, 21, 22:
      begin
        if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
          PSignedActorSlots(Slots)^[ActorIndex].OriginTileY] > 0 then
          Dec(PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
            PSignedActorSlots(Slots)^[ActorIndex].OriginTileY]);
        if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
          PSignedActorSlots(Slots)^[ActorIndex].OriginTileY] = 0 then
          PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
            PSignedActorSlots(Slots)^[ActorIndex].OriginTileY] := 255;
        ClearActorTransitionTileLayers(ActorIndex);
      end;
    32, 33:
      begin
        if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
          PSignedActorSlots(Slots)^[ActorIndex].OriginTileY] > 0 then
          Dec(PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
            PSignedActorSlots(Slots)^[ActorIndex].OriginTileY]);
        if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
          PSignedActorSlots(Slots)^[ActorIndex].OriginTileY] = 0 then
          PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].OriginTileX,
            PSignedActorSlots(Slots)^[ActorIndex].OriginTileY] := 255;
      end;
    else
      if (PSignedActorSlots(Slots)^[ActorIndex].Kind <> 0) and (PSignedActorSlots(Slots)^[ActorIndex].TileX > 0) and
         (PSignedActorSlots(Slots)^[ActorIndex].TileX < 250) and (PSignedActorSlots(Slots)^[ActorIndex].TileY > 0) and
         (PSignedActorSlots(Slots)^[ActorIndex].TileY < 250) then
      begin
        PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
          PSignedActorSlots(Slots)^[ActorIndex].TileY] := 255;
        SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
          PSignedActorSlots(Slots)^[ActorIndex].TileY] := 255;
      end;
  end;
  PSignedActorSlots(Slots)^[ActorIndex].Kind := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x00113083 }
procedure RecordActorSortEntry(ActorIndex: Word);
begin
  PSortedActorEntries(VisibleActorsPtr)^[VisibleActorCount].ActorIndex := ActorIndex;
  PSortedActorEntries(VisibleActorsPtr)^[VisibleActorCount].Key := MAP.SpriteBackgroundScratch.ScreenY;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001130ba }
procedure ProjectActorToScreenCoords(var ScreenX, ScreenY: Integer; Index: Word);
begin
  case MapFacing of
  0:
    begin
      ProjectedTileColumn := Integer((Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) -
        (Integer(PActorStates(Slots)^[Index].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
      ProjectedTileRow := (Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) + (Integer(PActorStates(Slots)
        ^[Index].TileY) -
        ViewportOriginYSigned);
      ProjectedPixelY := ProjectedTileRow shl 4;
      ProjectedPixelX := (ProjectedTileColumn shl 6) + ((ProjectedTileRow and 1) shl 5);
      ScreenX := Integer(PActorStates(Slots)^[Index].PixelOffsetX) + Integer(ProjectedPixelX) - 32 + (Integer(
    ViewportParityBias) shl 5);
      ScreenY := Integer(PActorStates(Slots)^[Index].PixelOffsetY) + Integer(ProjectedPixelY) - 25 -
        Integer(ElevationPixelOffset);
    end;
  2:
    begin
      ProjectedTileColumn := Integer((Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) -
        (Integer(PActorStates(Slots)^[Index].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
      ProjectedTileRow := (Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) + (Integer(PActorStates(Slots)
        ^[Index].TileY) -
        ViewportOriginYSigned);
      ProjectedTileColumn := 10 - ProjectedTileColumn;
      ProjectedTileRow := 26 - ProjectedTileRow;
      ProjectedPixelY := ProjectedTileRow shl 4;
      ProjectedPixelX := (ProjectedTileColumn shl 6) - ((ProjectedTileRow and 1) shl 5);
      ScreenX := Integer(PActorStates(Slots)^[Index].PixelOffsetX) + Integer(ProjectedPixelX) - 32 - (Integer(
    ViewportParityBias) shl 5);
      ScreenY := Integer(PActorStates(Slots)^[Index].PixelOffsetY) + Integer(ProjectedPixelY) - 25 -
        Integer(ElevationPixelOffset);
    end;
  3:
    begin
      ProjectedTileColumn := Integer((Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) +
        (Integer(PActorStates(Slots)^[Index].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
      ProjectedTileRow := (Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) - (Integer(PActorStates(Slots)
        ^[Index].TileY) -
        ViewportOriginYSigned);
      ProjectedTileColumn := 13 - ProjectedTileColumn;
      ProjectedPixelY := ProjectedTileRow shl 4;
      ProjectedPixelX := (ProjectedTileColumn shl 6) - ((ProjectedTileRow and 1) shl 5);
      ScreenX := Integer(PActorStates(Slots)^[Index].PixelOffsetX) + Integer(ProjectedPixelX) - 32;
      ScreenY := Integer(PActorStates(Slots)^[Index].PixelOffsetY) + Integer(ProjectedPixelY) - 25 -
        Integer(ElevationPixelOffset) +
        (Integer(ViewportParityBias) shl 4);
    end;
  1:
    begin
      ProjectedTileColumn := Integer((Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) +
        (Integer(PActorStates(Slots)^[Index].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
      ProjectedTileRow := (Integer(PActorStates(Slots)^[Index].TileX) - ViewportOriginXSigned) - (Integer(PActorStates(Slots)
        ^[Index].TileY) -
        ViewportOriginYSigned);
      ProjectedTileRow := 19 - ProjectedTileRow;
      ProjectedPixelY := ProjectedTileRow shl 4;
      ProjectedPixelX := (ProjectedTileColumn shl 6) + ((1 - (ProjectedTileRow and 1)) shl 5);
      ScreenX := Integer(PActorStates(Slots)^[Index].PixelOffsetX) + Integer(ProjectedPixelX) - 32;
      ScreenY := Integer(PActorStates(Slots)^[Index].PixelOffsetY) + Integer(ProjectedPixelY) - 25 - Integer(
    ElevationPixelOffset) + ((1 -
        Integer(ViewportParityBias)) shl
        4);
    end;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00113496 }
procedure SaveActorBackgroundForDrawing(ActorIndex: Word);
type
  TActorBackgroundSlot = MAP.TActorRuntimeStateView;
  TActorBackgroundSlots = array[0..1600] of TActorBackgroundSlot;
  PActorBackgroundSlots = ^TActorBackgroundSlots;
  PBackgroundBitmapSlot = ^Pointer;
  TMapImageWindowView = packed record
    Pad: array[0..387] of Byte;
    Image: TImage;
  end;
  PMapImageWindowView = ^TMapImageWindowView;
var
  Reserved: array[0..1] of Word;
  TileX, TileY: Integer;
begin
  MAP.SharedBitmapSlots.BackgroundCanvasDC :=
    Graphics.TBitmap(PBackgroundBitmapSlot(@MAP.SharedBitmapSlots.SceneBackgroundBitmap)^).Canvas.Handle;
  MAP.MainMapCanvasHandle := PMapImageWindowView(MAP.MainScreenFormPtr)^.Image.Canvas.Handle;
  TileX := PActorBackgroundSlots(MAP.Slots)^[ActorIndex].TileX;
  TileY := PActorBackgroundSlots(MAP.Slots)^[ActorIndex].TileY;
  MAP.SpriteBackgroundScratch.ClipHeight :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[PActorBackgroundSlots(
    MAP.Slots)^[ActorIndex].SpriteIndex].UnsignedHeight;
  MAP.SpriteBackgroundScratch.ClipWidth :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[PActorBackgroundSlots(
    MAP.Slots)^[ActorIndex].SpriteIndex].UnsignedWidth;
  MAP.SpriteBackgroundScratch.ClipMaskX :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[PActorBackgroundSlots(
    MAP.Slots)^[ActorIndex].SpriteIndex].UnsignedMaskX;
  MAP.SpriteBackgroundScratch.ClipMaskY :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[PActorBackgroundSlots(
    MAP.Slots)^[ActorIndex].SpriteIndex].UnsignedMaskY;
  case PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind of
  26, 27, 28, 29, 30, 31, 38, 39, 40, 41, 46, 47, 48, 49, 50, 51, 52, 59, 60,
    61, 62, 63, 64, 65, 66, 67, 68, 69, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80:
    begin
      MAP.ProjectedTileVariant := GetRotatedTileVariant(TileX, TileY);
      MAP.ElevationPixelOffset := Integer(GFX.GetMaxCellHeight(TileX, TileY)) * 9;
    end;
  else
    begin
      MAP.ProjectedCornerHeight := GetViewCornerHeightOrZero(TileX, TileY);
      MAP.ProjectedTileVariant := GetRotatedTileVariant(TileX, TileY);
      MAP.ElevationPixelOffset := (Integer(MAP.ProjectedCornerHeight) - 1) * 9 +
        DATEN.TerrainSlopeHeights.Values[MAP.ProjectedTileVariant];
      if ActorIndex = 0 then
        MAP.ElevationPixelOffset := (Integer(MAP.ProjectedCornerHeight) - 1) * 9;
    end;
  end;
  ProjectActorToScreenCoords(MAP.SpriteBackgroundScratch.ScreenX, MAP.SpriteBackgroundScratch.ScreenY, ActorIndex);
  PActorBackgroundSlots(MAP.Slots)^[ActorIndex].UnresolvedByteBeforeOcclusion := 0;
  PActorBackgroundSlots(MAP.Slots)^[ActorIndex].ScreenLeft := MAP.SpriteBackgroundScratch.ScreenX;
  PActorBackgroundSlots(MAP.Slots)^[ActorIndex].ScreenTop := MAP.SpriteBackgroundScratch.ScreenY;
  PActorBackgroundSlots(MAP.Slots)^[ActorIndex].ScreenWidth := MAP.SpriteBackgroundScratch.ClipWidth;
  PActorBackgroundSlots(MAP.Slots)^[ActorIndex].ScreenHeight := MAP.SpriteBackgroundScratch.ClipHeight;
  WinProcs.BitBlt(MAP.SharedBitmapSlots.BackgroundCanvasDC, MAP.SpriteBackgroundScratch.ScreenX,
        MAP.SpriteBackgroundScratch.ScreenY, MAP.SpriteBackgroundScratch.ClipWidth, MAP.SpriteBackgroundScratch.ClipHeight,
        MAP.MainMapCanvasHandle, MAP.SpriteBackgroundScratch.ScreenX, MAP.SpriteBackgroundScratch.ScreenY, SRCCOPY);
  if (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 7) or
     (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 8) or
     (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 9) or
     (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 46) then
    MAP.SpriteBackgroundScratch.ScreenY := MAP.SpriteBackgroundScratch.ScreenY + 2000;
  if (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 10) or
     (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 11) or
     (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 12) or
     (PActorBackgroundSlots(MAP.Slots)^[ActorIndex].Kind = 47) then
    MAP.SpriteBackgroundScratch.ScreenY := MAP.SpriteBackgroundScratch.ScreenY + 1000;
  if Integer(ActorIndex) > 35 then
    RecordActorSortEntry(ActorIndex);
end;

{$F-}
{ ADDRESS: MAIN 0x00113727 }
procedure SortVisibleActorSlots;
var
  SortPass, EntryIndex: SmallInt;
  SavedSortKey: SmallInt;
  SavedActorIndex: Word;
  Spare: Word;                    { declared and never used: the target's frame is 0xe, not 0xc }
begin
  for SortPass := 1 to VisibleActorCount - 1 do
    for EntryIndex := 1 to VisibleActorCount - 1 do
      if PSortedActorEntries(VisibleActorsPtr)^[EntryIndex].Key > PSortedActorEntries(VisibleActorsPtr)^[EntryIndex +
        1].Key then
      begin
        SavedSortKey := PSortedActorEntries(VisibleActorsPtr)^[EntryIndex].Key;
        SavedActorIndex := PSortedActorEntries(VisibleActorsPtr)^[EntryIndex].ActorIndex;
        PSortedActorEntries(VisibleActorsPtr)^[EntryIndex].Key := PSortedActorEntries(VisibleActorsPtr)^[EntryIndex +
          1].Key;
        PSortedActorEntries(VisibleActorsPtr)^[EntryIndex].ActorIndex := PSortedActorEntries(VisibleActorsPtr)^[EntryIndex
          + 1].ActorIndex;
        PSortedActorEntries(VisibleActorsPtr)^[EntryIndex + 1].Key := SavedSortKey;
        PSortedActorEntries(VisibleActorsPtr)^[EntryIndex + 1].ActorIndex := SavedActorIndex;
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x0011385d }
procedure CollectAndSortVisibleActors;
const
  FirstSortableActorSlot = 36;
  LastActorSlotIndex = 1600;
var
  ActorIndex: Word;
begin
  VisibleActorCount := 0;
  for ActorIndex := FirstSortableActorSlot to LastActorSlotIndex do
    if (PActorStates(Slots)^[ActorIndex].Kind <> 0) and (PActorStates(Slots)^[ActorIndex].Visible = 1) then
      if IsPackedPositionVisible(MAP.PLongIntValue(@PActorStates(Slots)^[ActorIndex].TileX)^) = 1 then
      begin
        Inc(VisibleActorCount);
        SaveActorBackgroundForDrawing(ActorIndex);
      end;
  SortVisibleActorSlots;
end;

{ ADDRESS: MAIN 0x001138c4 }
procedure RenderSortedVisibleActors;
var
  SortedIndex: Integer;
  Reserved: Word; { Retain the native six-byte frame including the loop bound. }
begin
  if VisibleActorCount > 0 then
    for SortedIndex := 1 to VisibleActorCount do
      if PActorStates(Slots)^[PSortedActorEntries(VisibleActorsPtr)^[SortedIndex].ActorIndex].Visible <> 0 then
        DrawSceneSprite(PSortedActorEntries(VisibleActorsPtr)^[SortedIndex].ActorIndex,
          PActorStates(Slots)^[PSortedActorEntries(VisibleActorsPtr)^[SortedIndex].ActorIndex].TileX,
          PActorStates(Slots)^[PSortedActorEntries(VisibleActorsPtr)^[SortedIndex].ActorIndex].TileY,
          Byte(PActorStates(Slots)^[PSortedActorEntries(VisibleActorsPtr)
    ^[SortedIndex].ActorIndex].SkipOcclusionAndTileCleanup = 0), 5, 2, 1);
end;

{ ADDRESS: MAIN 0x00113a19 }
procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; DrawTerrainOcclusion: Byte;
  UnusedSpriteWord: Word; SpriteSourceMode, FirstOcclusionIndex: Byte);
type
  TRenderSlot = MAP.TActorRuntimeStateView;
  TRenderSlots = array[0..1600] of TRenderSlot;
  PRenderSlots = ^TRenderSlots;
  TOcclusionTileOffset = packed record TileX, TileY, GridX, GridY: Integer; end;
  TOcclusionTileView = packed record
    Prefix: array[0..417] of Byte;
    Offsets: array[0..3, 0..29] of TOcclusionTileOffset;
  end;
  PRenderGroupSprites = DARSTELL.PGroupSpritePositions;
  PRenderRoadSprites = DARSTELL.PRoadSpritePositions;
  PRenderRiverSprites = DARSTELL.PRiverSpritePositions;
  TGroundFrameRanges = MAP.TGroundFrameEntries;
  PGroundFrameRanges = ^TGroundFrameRanges;
  TGroupSpriteView = packed record Prefix: array[0..5] of Byte; Sprites: PRenderGroupSprites; end;
  TTerrainSpriteTables = packed record Road: PRenderRoadSprites; River: PRenderRiverSprites; end;
  TRenderPatterns = GFX.TAllocatedBuildingSpritePositions;
  PRenderPatterns = ^TRenderPatterns;
  TTileDrawParametersView = packed record
    Prefix: array[0..1] of Byte;
    SpriteBase: array[0..9] of Byte;
    Height, OffsetX, MaskX, MaskY, SourceX, SourceY, HeightBias, Left: Integer;
  end;
  TRenderHandles = array[0..8] of Word;
  TRenderString = string;
  PRenderString = ^TRenderString;
var
  OcclusionIndex, Reserved, SampleX, SampleY: Integer;
  Source: Word;
  OriginX: Integer absolute MAP.ProjectedTileColumn;
  OriginY: Integer absolute MAP.ProjectedTileRow;
  Frame: Byte;
  Tiles: TOcclusionTileView absolute UBERMENU.Data3600;
  Draw: MAP.TSpriteRenderStateView absolute MAP.SpriteRenderScratchStorage;
  Group: TGroupSpriteView absolute MAP.GraphicResourceStorage;
  Terrain: TTerrainSpriteTables absolute MAP.TerrainPositionPointerStorage;
  Patterns: PRenderPatterns absolute MAP.BuildingPositionPointerStorage;
  TileData: TTileDrawParametersView absolute DATEN.PadData1200_0000;
  Handles: TRenderHandles absolute MAP.PalmAtlasDC;
begin
  SampleX := TileX;
  SampleY := TileY;
  GFX.CacheBitmapCanvasHandles;
  MAP.MainMapCanvasHandle := TImage(PAnimationMapWindowView(MAP.MainScreenFormPtr)^.MapImage).Canvas.Handle;
  case DATEN.MapFacing of
    0: begin
      OriginX := (Integer(TileX - MAP.ViewportOriginXSigned) - Integer(TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
      OriginY := Integer(TileY - MAP.ViewportOriginYSigned) + Integer(TileX - MAP.ViewportOriginXSigned);
    end;
    2: begin
      OriginX := 10 - ((Integer(TileX - MAP.ViewportOriginXSigned) - Integer(TileY - MAP.ViewportOriginYSigned) +
        1000) div 2 - 500);
      OriginY := 26 - (Integer(TileY - MAP.ViewportOriginYSigned) + Integer(TileX - MAP.ViewportOriginXSigned));
    end;
    3: begin
      OriginX := (Integer(TileX - MAP.ViewportOriginXSigned) + Integer(TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
      OriginY := Integer(TileX - MAP.ViewportOriginXSigned) - Integer(TileY - MAP.ViewportOriginYSigned);
      OriginX := 13 - OriginX;
    end;
    1: begin
      OriginX := (Integer(TileX - MAP.ViewportOriginXSigned) + Integer(TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
      OriginY := Integer(TileX - MAP.ViewportOriginXSigned) - Integer(TileY - MAP.ViewportOriginYSigned);
      OriginY := 19 - OriginY;
    end;
  end;
  case PRenderSlots(Slots)^[SpriteOrActorIndex].Kind of
    26, 27, 28, 29, 30, 31, 38, 39, 40, 41, 46, 47, 48, 49, 50, 51, 52,
    59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80:
      begin
        MAP.ProjectedTileVariant := GetRotatedTileVariant(SampleX, SampleY);
        MAP.ElevationPixelOffset := GFX.GetMaxCellHeight(SampleX, SampleY) * 9;
      end;
  else
    MAP.ProjectedCornerHeight := GetViewCornerHeightOrZero(SampleX, SampleY);
    MAP.ProjectedTileVariant := GetRotatedTileVariant(SampleX, SampleY);
    MAP.ElevationPixelOffset := (MAP.ProjectedCornerHeight - 1) * 9 +
      DATEN.TerrainSlopeHeights.Values[MAP.ProjectedTileVariant];
    if SpriteOrActorIndex = 0 then MAP.ElevationPixelOffset := (MAP.ProjectedCornerHeight - 1) * 9;
  end;
  Draw.ClipX := Integer(PRenderSlots(Slots)^[SpriteOrActorIndex].ScreenLeft);
  Draw.ClipY := Integer(PRenderSlots(Slots)^[SpriteOrActorIndex].ScreenTop);
  if PRenderSlots(Slots)^[SpriteOrActorIndex].Kind <> 1 then
  begin
    case SpriteSourceMode of
      0: begin
        if SpriteOrActorIndex = 9 then
          SpriteOrActorIndex :=
            Integer(PGroundFrameRanges(MAP.GroundNumberTablePtr)^[TileData.SpriteBase[SpriteOrActorIndex] +
            GetRotatedTileVariant(TileX, TileY)].FirstSprite)
        else if DUMMY.ReadBoundedStructureTileKind(TileX, TileY) <> 255 then
          SpriteOrActorIndex :=
            Integer(PGroundFrameRanges(MAP.GroundNumberTablePtr)^[TileData.SpriteBase[SpriteOrActorIndex] +
            GetRotatedTileVariant(TileX, TileY)].FirstSprite)
            + DUMMY.ReadBoundedTileVisualVariant(TileX, TileY) div
  DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[DUMMY.ReadBoundedStructureTileKind(
    TileX, TileY)].FramePeriod
        else SpriteOrActorIndex :=
            Integer(PGroundFrameRanges(MAP.GroundNumberTablePtr)^[TileData.SpriteBase[SpriteOrActorIndex] +
          GetRotatedTileVariant(TileX, TileY)].FirstSprite)
            + DUMMY.ReadBoundedTileVisualVariant(TileX, TileY);
        MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
        Draw.ClipHeight := Group.Sprites^[MAP.SpriteDescriptorIndex].Height;
        Draw.ClipWidth := Group.Sprites^[MAP.SpriteDescriptorIndex].Width;
        Draw.ClipMaskX := Group.Sprites^[MAP.SpriteDescriptorIndex].ImageX;
        Draw.ClipMaskY := Group.Sprites^[MAP.SpriteDescriptorIndex].ImageY;
        Draw.ClipSourceX := Group.Sprites^[MAP.SpriteDescriptorIndex].MaskX;
        Draw.ClipSourceY := Group.Sprites^[MAP.SpriteDescriptorIndex].MaskY;
        Source := MAP.GroundAtlasDC;
      end;
      1: begin
        MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
        Draw.ClipHeight := Terrain.Road^[MAP.SpriteDescriptorIndex].Height;
        Draw.ClipWidth := Terrain.Road^[MAP.SpriteDescriptorIndex].Width;
        Draw.ClipMaskX := Terrain.Road^[MAP.SpriteDescriptorIndex].ImageX;
        Draw.ClipMaskY := Terrain.Road^[MAP.SpriteDescriptorIndex].ImageY;
        Draw.ClipSourceX := Terrain.Road^[MAP.SpriteDescriptorIndex].MaskX;
        Draw.ClipSourceY := Terrain.Road^[MAP.SpriteDescriptorIndex].MaskY;
        Source := MAP.GroundAtlasDC;
      end;
      2: begin
        MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
        Draw.ClipHeight := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].Height;
        Draw.ClipWidth := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].Width;
        Draw.ClipMaskX := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].MaskX;
        Draw.ClipMaskY := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].MaskY;
        Draw.ClipSourceX := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].SourceX;
        Draw.ClipSourceY := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].SourceY;
        PSignedActorSlots(Slots)^[SpriteOrActorIndex].UnresolvedByteBeforeOcclusion := 0;
        Source := Handles[PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].SheetIndex];
      end;
      3: begin
        MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
        Draw.ClipHeight := Terrain.River^[MAP.SpriteDescriptorIndex].Height;
        Draw.ClipWidth := Terrain.River^[MAP.SpriteDescriptorIndex].Width;
        Draw.ClipMaskX := Terrain.River^[MAP.SpriteDescriptorIndex].ImageX;
        Draw.ClipMaskY := Terrain.River^[MAP.SpriteDescriptorIndex].ImageY;
        Draw.ClipSourceX := Terrain.River^[MAP.SpriteDescriptorIndex].MaskX;
        Draw.ClipSourceY := Terrain.River^[MAP.SpriteDescriptorIndex].MaskY;
        Source := MAP.GroundAtlasDC;
      end;
      4: begin
        MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
        Draw.ClipHeight := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].Height;
        Draw.ClipWidth := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].Width;
        Draw.ClipMaskX := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].MaskX;
        Draw.ClipMaskY := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].MaskY;
        Draw.ClipSourceX := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].SourceX;
        Draw.ClipSourceY := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].SourceY;
        Source := Handles[PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PRenderSlots(
          Slots)^[SpriteOrActorIndex].SpriteIndex].SheetIndex];
      end;
    end;
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, Draw.ClipX, Draw.ClipY, Draw.ClipWidth, Draw.ClipHeight,
      Source, Draw.ClipSourceX, Draw.ClipSourceY, SRCAND);
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, Draw.ClipX, Draw.ClipY, Draw.ClipWidth, Draw.ClipHeight,
      Source, Draw.ClipMaskX, Draw.ClipMaskY, SRCINVERT);
    if DrawTerrainOcclusion = 1 then
    begin
      if PRenderSlots(Slots)^[SpriteOrActorIndex].Kind <> 59 then
        for OcclusionIndex := 0 to 2 do
        begin
          SampleX := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileX + TileX;
          SampleY := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileY + TileY;
          if (SampleX > 0) and (SampleX < 250) and (SampleY > 0) and (SampleY < 250) then
          begin
            Draw.Kind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
            if Draw.Kind < 254 then
            begin
              Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Draw.Kind)^,
  DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
              Draw.Pattern := DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].FirstObjectIndex
                + Frame mod DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind]
            .FramePeriod;
              if (DUMMY.ReadBoundedTerrainSlopeKind(SampleX, SampleY) <> 16) and (Patterns^[Draw.Pattern].Behind = 1) then
              begin
                Draw.Height := GFX.GetMaxCellHeight(SampleX, SampleY);
                Draw.DrawHeight := TileData.Height;
                Draw.SourceX := TileData.SourceX;
                Draw.SourceY := TileData.SourceY;
                Draw.MaskX := TileData.MaskX;
                Draw.MaskY := TileData.MaskY;
                Draw.Width := TileData.OffsetX;
                Draw.OffsetX := TileData.Left;
                case DATEN.MapFacing of
                  0: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (OriginY and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX + Integer(MAP.ViewportParityBias) * 32;
                  end;
                  2: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (OriginY and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX - Integer(MAP.ViewportParityBias) * 32;
                  end;
                  3: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (OriginY and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX;
                    Draw.BaseY := Integer(MAP.ViewportParityBias) * 16 + Draw.BaseY;
                  end;
                  1: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (1 - (OriginY and 1))) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX;
                    Draw.BaseY := (1 - Integer(MAP.ViewportParityBias)) * 16 + Draw.BaseY;
                  end;
                end;
                Draw.Elevation := (Draw.Height - 1) * 9 + TileData.HeightBias;
                Draw.Top := Draw.BaseY - Draw.Elevation - 25;
                if (Draw.ClipHeight + Draw.ClipY > Draw.Top)
                    and (Draw.ClipX + Draw.ClipWidth > Draw.Left)
                    and (Draw.Left + Draw.Width > Draw.ClipX) then
                begin
                  if Draw.Left > Draw.ClipX then
                    Draw.Width := Draw.ClipWidth - (Draw.Left - Draw.ClipX)
                  else if Draw.Left + Draw.Width < Draw.ClipX + Draw.ClipWidth then
                  begin
                    Draw.Width := Draw.Width + Draw.Left - Draw.ClipX;
                    Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                    Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                    Draw.Left := Draw.ClipX;
                  end
                  else
                  begin
                    Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                    Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                    Draw.Width := Draw.ClipWidth;
                    Draw.Left := Draw.ClipX;
                  end;
                  if Draw.Top > Draw.ClipY then
                    Draw.DrawHeight := Draw.ClipHeight - (Draw.Top - Draw.ClipY)
                  else
                  begin
                    Draw.DrawHeight := Draw.ClipHeight;
                    Draw.SourceY := Draw.SourceY + Draw.ClipY - Draw.Top;
                    Draw.MaskY := Draw.MaskY + Draw.ClipY - Draw.Top;
                    Draw.Top := Draw.ClipY;
                  end;
                  WinProcs.BitBlt(MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                    MAP.HouseAtlasDC, Draw.SourceX, Draw.SourceY, SRCAND);
                  WinProcs.BitBlt(MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                    MAP.HouseAtlasDC, Draw.MaskX, Draw.MaskY, SRCINVERT);
                end;
              end;
            end;
          end;
        end;
      for OcclusionIndex := FirstOcclusionIndex to 29 do
        begin
          SampleX := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileX + TileX;
          SampleY := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileY + TileY;
          if (SampleX > 0) and (SampleX < 250) and (SampleY > 0) and (SampleY < 250) then
          begin
            Draw.Kind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
            if Draw.Kind < 254 then
            begin
              Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Draw.Kind)^,
  DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
              Draw.Pattern := DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].FirstObjectIndex
                + Frame mod DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind]
            .FramePeriod;
              if (Patterns^[Draw.Pattern].Occlusion <> 1) and not ((PRenderSlots(Slots)^[SpriteOrActorIndex].Kind >= 17)
                  and (PRenderSlots(Slots)^[SpriteOrActorIndex].Kind <= 22) and (Patterns^[Draw.Pattern].Occlusion = 2)) then
              begin
                Draw.Height := GFX.GetMaxCellHeight(SampleX, SampleY);
                Draw.Sheet := SmallInt(DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].ObjectSheetIndex);
                Draw.DrawHeight := Patterns^[Draw.Pattern].Height;
                Draw.SourceX := Patterns^[Draw.Pattern].AndX;
                Draw.SourceY := Patterns^[Draw.Pattern].AndY;
                Draw.MaskX := Patterns^[Draw.Pattern].XorX;
                Draw.MaskY := Patterns^[Draw.Pattern].XorY;
                Draw.Width := Patterns^[Draw.Pattern].Width;
                Draw.OffsetX := Patterns^[Draw.Pattern].ShiftX;
                case DATEN.MapFacing of
                  0: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (OriginY and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX + Integer(MAP.ViewportParityBias) * 32;
                  end;
                  2: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (OriginY and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX - Integer(MAP.ViewportParityBias) * 32;
                  end;
                  3: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (OriginY and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX;
                    Draw.BaseY := Integer(MAP.ViewportParityBias) * 16 + Draw.BaseY;
                  end;
                  1: begin
                    Draw.Left := OriginX * 64
                      + (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (1 - (OriginY and 1))) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + OriginY) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX;
                    Draw.BaseY := (1 - Integer(MAP.ViewportParityBias)) * 16 + Draw.BaseY;
                  end;
                end;
                Draw.Elevation := (Draw.Height - 1) * 9 + Patterns^[Draw.Pattern].Lift;
                Draw.Top := Draw.BaseY - Draw.Elevation - 25;
                if (Draw.ClipHeight + Draw.ClipY > Draw.Top)
                    and (Draw.ClipX + Draw.ClipWidth > Draw.Left)
                    and (Draw.Left + Draw.Width > Draw.ClipX) then
                begin
                  if Draw.Left > Draw.ClipX then
                  begin
                    if Draw.Left + Draw.Width < Draw.ClipX + Draw.ClipWidth then begin end
                    else Draw.Width := Draw.ClipWidth - (Draw.Left - Draw.ClipX);
                  end
                  else if Draw.Left + Draw.Width < Draw.ClipX + Draw.ClipWidth then
                  begin
                    Draw.Width := Draw.Width + Draw.Left - Draw.ClipX;
                    Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                    Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                    Draw.Left := Draw.ClipX;
                  end
                  else
                  begin
                    Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                    Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                    Draw.Width := Draw.ClipWidth;
                    Draw.Left := Draw.ClipX;
                  end;
                  if Draw.Top > Draw.ClipY then
                  begin
                    if Draw.Top + Draw.DrawHeight < Draw.ClipY + Draw.ClipHeight then begin end
                    else Draw.DrawHeight := Draw.ClipHeight - (Draw.Top - Draw.ClipY);
                  end
                  else if Draw.Top + Draw.DrawHeight < Draw.ClipY + Draw.ClipHeight then
                  begin
                    Draw.DrawHeight := Draw.DrawHeight + Draw.Top - Draw.ClipY;
                    Draw.SourceY := Draw.SourceY + Draw.ClipY - Draw.Top;
                    Draw.MaskY := Draw.MaskY + Draw.ClipY - Draw.Top;
                    Draw.Top := Draw.ClipY;
                  end
                  else
                  begin
                    Draw.DrawHeight := Draw.ClipHeight;
                    Draw.SourceY := Draw.SourceY + Draw.ClipY - Draw.Top;
                    Draw.MaskY := Draw.MaskY + Draw.ClipY - Draw.Top;
                    Draw.Top := Draw.ClipY;
                  end;
                  WinProcs.BitBlt(MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                    Handles[Draw.Sheet], Draw.SourceX, Draw.SourceY, SRCAND);
                  WinProcs.BitBlt(MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                    Handles[Draw.Sheet], Draw.MaskX, Draw.MaskY, SRCINVERT);
                end;
              end;
            end;
          end;
        end;
    end;
  end
  else GFX.DrawBitmapText(PAnimationMapWindowView(MAP.MainScreenFormPtr)^.MapImage, 1, Draw.ClipX, Draw.ClipY,
    100, 0, 0, GFX.FormatScaledInteger(PRenderSlots(Slots)^[SpriteOrActorIndex].KindSpecificValue) +
    ' ' + PRenderString(MAP.SharedTextPointers.CurrencyTextPtr)^);
end;

{ ADDRESS: MAIN 0x00114ae2 }
function HasActorSpawnConflict(TileY, TileX, Kind, Unused: Word): Boolean;
var
  ActorIndex: Integer;
begin
  HasActorSpawnConflict := False;
  case Kind of
    17, 18, 19, 20, 21, 22:
      begin
        if (PrimaryActorTileStateMap^[TileX, TileY] <> 255) or (SecondaryActorTileStateMap^[TileX, TileY] <> 255) then
          HasActorSpawnConflict := True;
      end
  else
    for ActorIndex := 47 to ActorSlotHighWater do
      if (PActorStates(Slots)^[ActorIndex].Kind = Kind) and (PActorTiles(Slots)^[ActorIndex].TileX = TileX) and
         (PActorTiles(Slots)^[ActorIndex].TileY = TileY) then
        HasActorSpawnConflict := True;
  end;
end;

{ ADDRESS: MAIN 0x00114b93 }
function HasAnyActorAtTile(TileY, TileX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  HasAnyActorAtTile := False;
  for ActorIndex := 47 to ActorSlotHighWater do
    if (PActorStates(Slots)^[ActorIndex].Kind <> 0) and (Slots^[ActorIndex].TileX = TileX) and
       (Slots^[ActorIndex].TileY = TileY) then
      HasAnyActorAtTile := True;
end;

{ ADDRESS: MAIN 0x00114bfa }
function GetRotatedTileVariant(TileX, TileY: Word): Byte;
type
  TRotatedSlopeKindRows = array[0..0, 0..18] of Byte;
  PRotatedSlopeKindRows = ^TRotatedSlopeKindRows;
begin
  GetRotatedTileVariant := PRotatedSlopeKindRows(SlopeRotationTablePtr)^[MapFacing,
    DUMMY.ReadBoundedTerrainSlopeKind(TileX, TileY)];
end;

{ ADDRESS: MAIN 0x00114c27 }
function GetViewCornerHeightOrZero(TileX, TileY: Word): Byte;
begin
  if GFX.IsValidMapPoint(Integer(TileX), Integer(TileY)) then
  begin
    GetViewCornerHeightOrZero := DARSTELL.GetViewCornerHeight(Integer(TileX), Integer(TileY));
  end
  else
    GetViewCornerHeightOrZero := 0;
end;

{ ADDRESS: MAIN 0x00114c55 }
procedure UpdateKind17To22SpriteOffsets(ActorIndex: Word);
var
  Terrain: Integer;
  Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
  HalfHeight: Integer absolute MAP.SpriteHalfHeightStorage;
begin
  PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
    PAnimationByteFrameGrid(ActorFrameTable)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
      Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue), 2]] +
    155 + (Integer(PSignedActorSlots(Slots)^[ActorIndex].Kind) - 17) * 8;
  ActorSpriteHalfWidth := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].SpriteIndex].Width div 2;
  HalfHeight := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].SpriteIndex].Height div 2;
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := Integer(
    PAnimationByteFrameGrid(ActorFrameTable)^[Maps.FacingFrameRows[DATEN.MapFacing,
      PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState],
      Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue), 0]) -
      Integer(ActorSpriteHalfWidth);
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := Integer(
    PAnimationByteFrameGrid(ActorFrameTable)^[Maps.FacingFrameRows[DATEN.MapFacing,
      PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState],
      Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue), 1]) -
      HalfHeight;
  Terrain := ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
    PSignedActorSlots(Slots)^[ActorIndex].TileY);
  if (Terrain = 96) or (Terrain = 97) or (Terrain = 99) or (Terrain = 100) then
    PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY - 9;
end;

{ ADDRESS: MAIN 0x00114e18 }
function MatchesActorStepTerrain(Direction: Byte; ActorIndex: Word): Boolean;
var ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
begin
  if (DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) < 10) or
     ((DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) > 58) and
      (DUMMY.ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) <> 11) and
      (DUMMY.ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) <> 52)) then
    MatchesActorStepTerrain := False
  else
    MatchesActorStepTerrain := True;
end;

{ ADDRESS: MAIN 0x00114f4f }
function NextTileMatchesAnyLayerState(Direction, ActorIndex: Word; State1, State2, State3, State4, State5, State6:
  Byte): Boolean;
var ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
begin
  Result := False;
  if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
  begin
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State1 then Result := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State2 then Result := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State3 then Result := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State4 then Result := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State5 then Result := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State6 then Result := True;
  end;
  if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
  begin
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State1 then Result := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State2 then Result := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State3 then Result := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State4 then Result := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State5 then Result := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State6 then Result := True;
  end;
end;

{ ADDRESS: MAIN 0x00115386 }
function IsNextActorStepBlocked(Direction, ActorIndex: Word): Boolean;
var
  Reserved: Word;
  ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
begin
  Result := False;
  if (PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] <> 255) or
     (SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] <> 255) then
    case PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState of
      0, 9, 10, 12, 16, 22:
        begin
          if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 18) or
             (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 33) then
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 6, 17, 23) then Result := True;
          end
          else
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 13, 17, 23) then Result := True;
          end;
        end;
      1, 5, 6, 13, 17, 23:
        begin
          if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 20) or
             (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 35) then
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 10, 16, 22) then Result := True;
          end
          else
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 12, 16, 22) then Result := True;
          end;
        end;
      2, 4, 11, 14, 19, 21:
        begin
          if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 19) or
             (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 34) then
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 8, 18, 20) then Result := True;
          end
          else
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 15, 18, 20) then Result := True;
          end;
        end;
      3, 7, 8, 15, 18, 20:
        begin
          if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 17) or
             (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 32) then
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 4, 19, 21) then Result := True;
          end
          else
          begin
            if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 14, 19, 21) then Result := True;
          end;
        end;
    end;
end;

{ ADDRESS: MAIN 0x0011571e }
procedure ClearActorTileLayers(ActorIndex: Word);
begin
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
    PActorTiles(Slots)^[ActorIndex].TileState then
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := 255;
  if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
    PActorTiles(Slots)^[ActorIndex].TileState then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := 255;
  PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := 255;
  SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := 255;
end;

{ ADDRESS: MAIN 0x00115841 }
procedure ClearActorTransitionTileLayers(ActorIndex: Word);
begin
  case ActorFrameTable^[PActorFrames(Slots)^[ActorIndex].FrameRow, PActorFrames(Slots)^[ActorIndex].FrameIndex].StepAction of
    10:
      begin
        if PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX + 1, PActorFrames(Slots)^[ActorIndex].TileY] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX + 1,
            PActorFrames(Slots)^[ActorIndex].TileY] := 255;
        if SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX + 1, PActorFrames(Slots)^[ActorIndex].TileY] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX + 1,
            PActorFrames(Slots)^[ActorIndex].TileY] := 255;
        PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX + 1, PActorFrames(Slots)^[ActorIndex].TileY] := 255;
        SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX + 1,
          PActorFrames(Slots)^[ActorIndex].TileY] := 255;
      end;
    11:
      begin
        if PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX - 1, PActorFrames(Slots)^[ActorIndex].TileY] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX - 1,
            PActorFrames(Slots)^[ActorIndex].TileY] := 255;
        if SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX - 1, PActorFrames(Slots)^[ActorIndex].TileY] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX - 1,
            PActorFrames(Slots)^[ActorIndex].TileY] := 255;
        PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX - 1, PActorFrames(Slots)^[ActorIndex].TileY] := 255;
        SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX - 1,
          PActorFrames(Slots)^[ActorIndex].TileY] := 255;
      end;
    12:
      begin
        if PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY - 1] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX,
            PActorFrames(Slots)^[ActorIndex].TileY - 1] := 255;
        if SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY - 1] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX,
            PActorFrames(Slots)^[ActorIndex].TileY - 1] := 255;
        PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY - 1] := 255;
        SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX,
          PActorFrames(Slots)^[ActorIndex].TileY - 1] := 255;
      end;
    13:
      begin
        if PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY + 1] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX,
            PActorFrames(Slots)^[ActorIndex].TileY + 1] := 255;
        if SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY + 1] =
          PActorFrames(Slots)^[ActorIndex].FrameRow then
          SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX,
            PActorFrames(Slots)^[ActorIndex].TileY + 1] := 255;
        PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY + 1] := 255;
        SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX,
          PActorFrames(Slots)^[ActorIndex].TileY + 1] := 255;
      end;
  else
    begin
      if PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY] =
        PActorFrames(Slots)^[ActorIndex].FrameRow then
        PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY] := 255;
      if SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY] =
        PActorFrames(Slots)^[ActorIndex].FrameRow then
        SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY] := 255;
      PrimaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY] := 255;
      SecondaryActorTileStateMap^[PActorFrames(Slots)^[ActorIndex].TileX, PActorFrames(Slots)^[ActorIndex].TileY] := 255;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00115e73 }
procedure PlaceActorStateInTileLayer(ActorIndex: Word);
begin
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = 255 then
  begin
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := Slots^[ActorIndex].LayerValue;
  end
  else if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = 255 then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := Slots^[ActorIndex].LayerValue;
end;

{ ADDRESS: MAIN 0x00115f3e }
procedure ReserveNextActorTileState(ActorIndex, Direction: Word);
var
  Reserved: Word;
  ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
  ByteRows: PAnimationByteRows absolute MAP.TransitionRowsStorage;
begin
  if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
  begin
    case Direction of
      0: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 0];
      1: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 1];
      2: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 2];
      3: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 3];
    end;
  end
  else if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
  begin
    case Direction of
      0: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 0];
      1: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 1];
      2: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 2];
      3: if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= 10 then
        SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
            PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
              ByteRows^[DUMMY.ReadBoundedTerrainBaseKind(
              PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) - 10, 3];
    end;
  end;
  PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX, PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
    255;
  SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX, PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
    255;
  if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX, PSignedActorSlots(Slots)^[ActorIndex].TileY] =
    PSignedActorSlots(Slots)
    ^[ActorIndex].KindSpecificState then
    PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX, PSignedActorSlots(Slots)^[ActorIndex].TileY] :=
      255
  else if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
    PSignedActorSlots(Slots)^[ActorIndex].TileY] =
    PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState then
    SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX, PSignedActorSlots(Slots)^[ActorIndex].TileY]
      := 255;
end;

{ ADDRESS: MAIN 0x00116769 }
procedure UpdateActorMotionForTerrain(ActorIndex, MotionState, Direction: Word);
begin
  if MatchesActorStepTerrain(Direction, ActorIndex) = False then
  begin
    case MotionState of
      5, 7, 9, 11:
        if Word(Random(100)) < 60 then
        begin
          ClearActorTileLayers(ActorIndex);
          PActorStates(Slots)^[ActorIndex].KindSpecificState := MotionState;
          PlaceActorStateInTileLayer(ActorIndex);
        end;
    else
      begin
        ClearActorTileLayers(ActorIndex);
        PActorStates(Slots)^[ActorIndex].KindSpecificState := MotionState;
        PlaceActorStateInTileLayer(ActorIndex);
      end;
    end;
  end
  else if ((PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].TileX,
    PActorStates(Slots)^[ActorIndex].TileY] = 255) and
           (SecondaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].TileX, PActorStates(Slots)^[ActorIndex].TileY] =
             PActorStates(Slots)^[ActorIndex].KindSpecificState)) or
          ((SecondaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].TileX, PActorStates(Slots)^[ActorIndex]
            .TileY] = 255) and
           (PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].TileX, PActorStates(Slots)^[ActorIndex].TileY] =
             PActorStates(Slots)^[ActorIndex].KindSpecificState)) then
  begin
    if Word(Random(100)) < 50 then
    begin
      ClearActorTileLayers(ActorIndex);
      PActorStates(Slots)^[ActorIndex].KindSpecificState := MotionState;
      PlaceActorStateInTileLayer(ActorIndex);
    end;
  end;
end;

{ ADDRESS: MAIN 0x001168f1 }
procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);
begin
  if Random(100) = 1 then
    RemoveActorSlot(ActorIndex);
  case PActorStates(Slots)^[ActorIndex].Kind of
    21, 22:
      case Random(3) of
        0: PlaySoundEffect(2);
        1: PlaySoundEffect(15);
        2: PlaySoundEffect(44);
      end;
    17: PlaySoundEffect(4);
    18: PlaySoundEffect(43);
    19, 20: PlaySoundEffect(3);
  end;
end;

{ ADDRESS: MAIN 0x00116975 }
procedure ClearTileActorsAndSpawnKind37(TileY, TileX: Integer);
var
  SlotIndex: Word;
  Spot: GFX.TMapPoint;
  CellY, CellX: Integer;
  OffsetX, OffsetY: Integer;
  PreviewKind: Word absolute PreviewKindStorage;
begin
  for SlotIndex := 36 to 1600 do
    if (PSignedActorSlots(Slots)^[SlotIndex].TileX = TileX) and
       (PSignedActorSlots(Slots)^[SlotIndex].TileY = TileY) then
      RemoveActorSlot(SlotIndex);
  if (ReadBoundedStructureTileKind(TileX, TileY) < 255) and (ReadBoundedStructureTileKind(TileX, TileY) <> 12) then
  begin
    GFX.NormalizeMapPoint(MAP.PLongIntValue(@TileX)^, Spot);
    PreviewKind := ReadBoundedStructureTileKind(Spot.X, Spot.Y);
    for OffsetX := 0 to GFX.PFootprintViews(TileRenderDefinitionsPtr)^[PreviewKind].Width - 1 do
      for OffsetY := 0 to GFX.PFootprintViews(TileRenderDefinitionsPtr)^[PreviewKind].Height - 1 do
      begin
        CellX := Integer(Spot.X) + OffsetX;
        CellY := Integer(Spot.Y) + OffsetY;
        SpawnActorAtPosition(MAP.PLongIntValue(@CellX)^, 37);
        PrimaryActorTileStateMap^[CellX, CellY] := 255;
        SecondaryActorTileStateMap^[CellX, CellY] := 255;
        for SlotIndex := 36 to 1600 do
          if (PSignedActorSlots(Slots)^[SlotIndex].TileX = Integer(Spot.X) + OffsetX) and
             (PSignedActorSlots(Slots)^[SlotIndex].TileY = Integer(Spot.Y) + OffsetY) then
            case PSignedActorSlots(Slots)^[SlotIndex].Kind of
              7, 10, 8, 11, 9, 12:
                if PSignedActorSlots(Slots)^[SlotIndex].SkipOcclusionAndTileCleanup = 0 then
                begin
                  PSignedActorSlots(Slots)^[SlotIndex].Kind := 0;
                  PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[SlotIndex].TileX,
                    PSignedActorSlots(Slots)^[SlotIndex].TileY] := 255;
                  SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[SlotIndex].TileX,
                    PSignedActorSlots(Slots)^[SlotIndex].TileY] :=
                    255;
                end;
              25, 37, 1: ;
              else PSignedActorSlots(Slots)^[SlotIndex].Kind := 0;
            end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00116bac }
procedure RemoveKind38ActorsInFootprint(TileY, TileX: SmallInt; TileKind: Byte);
type
  TVisibleActorSlotView = packed record
    TileX, TileY: SmallInt;
    Pad1: array[0..17] of Byte;
    Visible: Byte;
    Kind: Byte;
    Rest: array[0..15] of Byte;
  end;
  PVisibleActorSlots = ^TVisibleActorSlots;
  TVisibleActorSlots = array[0..1600] of TVisibleActorSlotView;
  PSignedFootprintViews = GFX.PFootprintViews;
var
  SlotIndex: Word;
begin
  for SlotIndex := 47 to 1400 do
    if (PVisibleActorSlots(Slots)^[SlotIndex].TileX >= TileX) and
       (PVisibleActorSlots(Slots)^[SlotIndex].TileX < PSignedFootprintViews(TileRenderDefinitionsPtr)^[Byte(
         TileKind)].Width + TileX) and
       (PVisibleActorSlots(Slots)^[SlotIndex].TileY >= TileY) and
       (PVisibleActorSlots(Slots)^[SlotIndex].TileY < PSignedFootprintViews(TileRenderDefinitionsPtr)^[Byte(
         TileKind)].Height + TileY) and
       (PVisibleActorSlots(Slots)^[SlotIndex].Kind = 38) then
      RemoveActorSlot(SlotIndex);
end;

{ ADDRESS: MAIN 0x00116c5a }
procedure ClearInitialObjectKinds(UnusedFirst, UnusedSecond: Word);
var
  SlotIndex: Word;
  PreviewKind: Word absolute PreviewKindStorage;
begin
  for SlotIndex := 0 to 35 do
    PObjectSlotViews(Slots)^[SlotIndex].Kind := 0;
  ToolPreviewState.ActorCount := 0;
  PreviewKind := 0;
end;

{ ADDRESS: MAIN 0x00116c8b }
procedure ClearInitialActorSlotKinds;
var
  SlotIndex: Word;
  PreviewKind: Word absolute PreviewKindStorage;
begin
  for SlotIndex := 0 to 35 do
    PSignedActorSlots(Slots)^[SlotIndex].Kind := 0;
  ToolPreviewState.ActorCount := 0;
  PreviewKind := 0;
end;

{ ADDRESS: MAIN 0x00116cba }
procedure UpdateKind34To36SpriteOffsets(ActorIndex: Word);
var
  Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
  HalfHeight: Integer absolute MAP.SpriteHalfHeightStorage;
begin
  case PSignedActorSlots(Slots)^[ActorIndex].Kind of
    34: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
      PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector,
        Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 307;
    35: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
      PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector,
        Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 307 + 8;
    36: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
      PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector,
        Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 307 + 16;
  end;
  ActorSpriteHalfWidth := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].SpriteIndex].Width div 2;
  HalfHeight := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].SpriteIndex].Height div 2;
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := PAnimationFrames(CompactActorFrameTablePtr)^[
    Maps.SpriteOffsets[DATEN.MapFacing, PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := PAnimationFrames(CompactActorFrameTablePtr)^[
    Maps.SpriteOffsets[DATEN.MapFacing, PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Y - HalfHeight;
end;

{ ADDRESS: MAIN 0x00116ee7 }
procedure UpdateKind32To33SpriteOffsets(ActorIndex: Word);
var Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
begin
  case PSignedActorSlots(Slots)^[ActorIndex].Kind of
    32: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
      PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector,
        Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 291;
    33: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
      PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector,
        Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 291 + 8;
  end;
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX := PAnimationFrames(CompactActorFrameTablePtr)^[
    Maps.SpriteOffsets[DATEN.MapFacing, PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].X -
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex].Width
      div 2;
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY := PAnimationFrames(CompactActorFrameTablePtr)^[
    Maps.SpriteOffsets[DATEN.MapFacing, PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Y -
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex].Height
      div 2;
end;

{$F-}
{ ADDRESS: MAIN 0x001170ab }
procedure UpdateKind7To9PairedSprites(ActorIndex: Word);
var Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
begin
  case PSignedActorSlots(Slots)^[ActorIndex].KindSpecificSelector of
    27:
      begin
        case PSignedActorSlots(Slots)^[ActorIndex].Kind of
          7:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 107;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 131;
            end;
          8:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 107 + 8;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 131 + 8;
            end;
          9:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 107 + 16;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 131 + 16;
            end;
        end;
      end;
    35:
      begin
        case PSignedActorSlots(Slots)^[ActorIndex].Kind of
          7:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 107;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 131;
            end;
          8:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 107 + 8;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 131 + 8;
            end;
          9:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 107 + 16;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 131 + 16;
            end;
        end;
      end;
    else
      begin
        case PSignedActorSlots(Slots)^[ActorIndex].Kind of
          7:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
            Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 107;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
            Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 131;
            end;
          8:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
            Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 107 + 8;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
            Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 131 + 8;
            end;
          9:
            begin
              PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
            Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 107 + 16;
              PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
                PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState,
            Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 131 + 16;
            end;
        end;
      end;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x001175de }
procedure UpdateKind46PairedSpritesAndOffsets(ActorIndex: Word);
var
  Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
  HalfHeight: Integer absolute MAP.SpriteHalfHeightStorage;
begin
  PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex :=
    Maps.SpriteOffsets[DATEN.MapFacing, PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector,
      Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] +
    408 + ((PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue +
      LongInt(Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificTailWord))) and 1) * 8;
  ActorSpriteHalfWidth := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].SpriteIndex].Width div 2;
  HalfHeight := PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].SpriteIndex].Height div 2;
  PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetX :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[Maps.MotionRows[DATEN.MapFacing, PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  { Both identical arms retain the native branch layout. }
  if PSignedActorSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 1 then
    PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[Maps.MotionRows[DATEN.MapFacing, PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Y -
      Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificTailWord) -
      5 +
      Integer(GFX.GetMaxCellHeight(PSignedActorSlots(Slots)^[ActorIndex].TileX,
        PSignedActorSlots(Slots)^[ActorIndex].TileY)) - HalfHeight
  else
    PSignedActorSlots(Slots)^[ActorIndex].PixelOffsetY :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[Maps.MotionRows[DATEN.MapFacing, PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Y -
      Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificTailWord) -
      5 +
      Integer(GFX.GetMaxCellHeight(PSignedActorSlots(Slots)^[ActorIndex].TileX,
        PSignedActorSlots(Slots)^[ActorIndex].TileY)) - HalfHeight;
  PSignedActorSlots(Slots)^[ActorIndex + 100].SpriteIndex :=
    Maps.SpriteOffsets[DATEN.MapFacing, PAnimationFrames(CompactActorFrameTablePtr)^[PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector,
      Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 408 + 16;
  PSignedActorSlots(Slots)^[ActorIndex + 100].PixelOffsetX :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[Maps.MotionRows[DATEN.MapFacing, PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  PSignedActorSlots(Slots)^[ActorIndex + 100].PixelOffsetY :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[Maps.MotionRows[DATEN.MapFacing, PSignedActorSlots(
    Slots)^[ActorIndex].KindSpecificSelector],
    Word(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificValue)].Y - HalfHeight + 5;
end;

{$F-}
{ ADDRESS: MAIN 0x00117a14 }
procedure RefreshActorsForViewRotation;
var
  ActorIndex: Word;
  Origin: GFX.TMapPoint;
  RotatedY, RotatedX: Integer;
  Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
  Kind65Offsets: TKind65OffsetSpan absolute UBERMENU.Data3600;
begin
  for ActorIndex := 0 to 1600 do
    case PSignedActorSlots(Slots)^[ActorIndex].Kind of
      26, 27, 40, 49, 59, 63, 68, 69, 71, 72, 73, 74, 75, 76:
        begin
          GFX.NormalizeMapPoint(PActorPositionSlots(Slots)^[ActorIndex].Position, Origin);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
          PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
        end;
      28, 29, 30, 31, 50, 52, 60, 61, 64, 77, 78, 79, 80:
        begin
          GFX.NormalizeMapPoint(PActorPositionSlots(Slots)^[ActorIndex].Position, Origin);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
          PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
        end;
      62:
        begin
          GFX.NormalizeMapPoint(PActorPositionSlots(Slots)^[ActorIndex].Position, Origin);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 2].X + Integer(Origin.X);
          PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 2].Y + Integer(Origin.Y);
        end;
      42, 70: PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := GetRotatedTileVariant(
        PSignedActorSlots(Slots)^[ActorIndex].TileX,
        PSignedActorSlots(Slots)
        ^[ActorIndex].TileY) + 380;
      17, 18, 19, 20, 21, 22: UpdateKind17To22SpriteOffsets(ActorIndex);
      32, 33: UpdateKind32To33SpriteOffsets(ActorIndex);
      34, 35, 36: UpdateKind34To36SpriteOffsets(ActorIndex);
      7, 8, 9: UpdateKind7To9PairedSprites(ActorIndex);
      46: UpdateKind46PairedSpritesAndOffsets(ActorIndex);
      53:
        begin
          OBJEKT.UpdateActorNegativeYOffsets(ActorIndex);
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.FacingSpriteBases[DATEN.MapFacing,
            PSignedActorSlots(Slots)^[ActorIndex].Kind] + Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
        end;
      54:
        begin
          OBJEKT.UpdateActorNegativeXOffsets(ActorIndex);
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.FacingSpriteBases[DATEN.MapFacing,
            PSignedActorSlots(Slots)^[ActorIndex].Kind] + Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
        end;
      55:
        begin
          OBJEKT.UpdateActorTwoStepNegativeYOffsets(ActorIndex);
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.FacingSpriteBases[DATEN.MapFacing,
            PSignedActorSlots(Slots)^[ActorIndex].Kind] + Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
        end;
      56:
        begin
          OBJEKT.UpdateActorTwoStepNegativeXOffsets(ActorIndex);
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.FacingSpriteBases[DATEN.MapFacing,
            PSignedActorSlots(Slots)^[ActorIndex].Kind] + Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
        end;
      57:
        begin
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.FacingSpriteBases[DATEN.MapFacing,
            PSignedActorSlots(Slots)^[ActorIndex].Kind] + Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
        end;
      58:
        begin
          PSignedActorSlots(Slots)^[ActorIndex].SpriteIndex := Maps.FacingSpriteBases[DATEN.MapFacing,
            PSignedActorSlots(Slots)^[ActorIndex].Kind] + Integer(PSignedActorSlots(Slots)^[ActorIndex].KindSpecificState);
        end;
      51:
        begin
          GFX.NormalizeMapPoint(PActorPositionSlots(Slots)^[ActorIndex].Position, Origin);
          RotatedX := Maps.StructureOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].X +
              Integer(Origin.X);
          RotatedY := Maps.StructureOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].Y +
              Integer(Origin.Y);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := RotatedX;
          PSignedActorSlots(Slots)^[ActorIndex].TileY := RotatedY;
        end;
      65:
        begin
          GFX.NormalizeMapPoint(PActorPositionSlots(Slots)^[ActorIndex].Position, Origin);
          RotatedX := Kind65Offsets.Offsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].X +
              Integer(Origin.X);
          RotatedY := Kind65Offsets.Offsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].Y +
              Integer(Origin.Y);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := RotatedX;
          PSignedActorSlots(Slots)^[ActorIndex].TileY := RotatedY;
        end;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x00117ee3 }
procedure HideFilteredActorKinds;
var
  ActorIndex: Integer;
begin
  for ActorIndex := 47 to ActorSlotHighWater do
    case PActorStates(Slots)^[ActorIndex].Kind of
      6, 42, 70, 1, 25, 37, 43, 44, 45:
        ;
    else
      PActorStates(Slots)^[ActorIndex].Visible := 0;
    end;
end;

{ ADDRESS: MAIN 0x00117f4a }
procedure ShowFilteredActorKinds;
var
  ActorIndex: Integer;
begin
  for ActorIndex := 47 to ActorSlotHighWater do
    case PActorStates(Slots)^[ActorIndex].Kind of
      6, 42, 70, 1, 25, 37, 43, 44, 45:
        ;
    else
      PActorStates(Slots)^[ActorIndex].Visible := 1;
    end;
end;

{ ADDRESS: MAIN 0x00117fb1 }
procedure RenderAnimationFrame;
begin
  RefreshActorsForViewRotation;
  if DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0 then
  begin
    if ActorFrameEnabled = 1 then
    begin
      SpawnWorldAndViewportActors;
      CollectAndSortVisibleActors;
      if (SmallInt(ActiveMapToolMode) <= 21) and (SmallInt(ActiveMapToolMode) >= 8) or (ActiveMapToolMode =
        6) or (ActiveMapToolMode = 7) then
        UpdateMapToolPreview;
      RenderSortedVisibleActors;
      if (SmallInt(ActiveMapToolMode) <= 21) and (SmallInt(ActiveMapToolMode) >= 8) or (ActiveMapToolMode =
        6) or (ActiveMapToolMode = 7) then
        RenderConstructionPreview;
      TImage(PAnimationMapWindowView(MainScreenFormPtr)^.MapImage).Refresh;
      if (SmallInt(ActiveMapToolMode) <= 21) and (SmallInt(ActiveMapToolMode) >= 8) or (ActiveMapToolMode =
        6) or (ActiveMapToolMode = 7) then
        RestoreObjectBackgroundRects;
      RestoreSortedObjectBackgroundRects;
    end;
  end
  else
    TImage(PAnimationMapWindowView(MainScreenFormPtr)^.MapImage).Refresh;
end;

{$F-}
{$I-}
{ ADDRESS: MAIN 0x001180a7 }
procedure LoadAnimationDataTables;
type TAnimationDataDirectory = string;
const
  AnimationFieldWidth = 5;
  TransitionFieldWidth = 3;
  SpriteWordCount = 11;
  LastSpriteIndex = 682;
  EndOfFrameSequence = 255;
var
  RowIndex: Integer;
  SpriteWordIndex, FrameByteIndex: ShortInt;
  EntryIndex: Integer;
  AnimationFile: Text;
  DataLine: string;
  CoordinateFrameRanges: TAnimationMovementData absolute UBERMENU.Data3600;
  TransitionRows: PAnimationByteRows absolute MAP.TransitionRowsStorage;
  DataDirectory: TAnimationDataDirectory absolute MAP.GameDataPathHead;
begin
  Assign(AnimationFile, DataDirectory + 'animdat1.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to LastSpriteIndex do
  begin
    if not Eof(AnimationFile) then Readln(AnimationFile, DataLine) else Halt(0);
    for SpriteWordIndex := 0 to SpriteWordCount - 1 do
    begin
      PAnimationSpriteWords(ActorSpriteMetricsTablePtr)^[RowIndex, SpriteWordIndex] := StrToInt(Copy(DataLine, 1,
    AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  end;
  Close(AnimationFile);
  for RowIndex := 0 to 39 do
    for EntryIndex := 0 to 46 do
      for FrameByteIndex := 0 to 3 do
        PAnimationByteFrameGrid(ActorFrameTable)^[RowIndex, EntryIndex, FrameByteIndex] := 0;
  Assign(AnimationFile, DataDirectory + 'animdat2.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 39 do
  begin
    EntryIndex := 0;
    repeat
      if not Eof(AnimationFile) then Readln(AnimationFile, DataLine) else Halt(0);
      for FrameByteIndex := 0 to 3 do
      begin
        PAnimationByteFrameGrid(ActorFrameTable)^[RowIndex, EntryIndex, FrameByteIndex] := StrToInt(Copy(DataLine, 1,
          AnimationFieldWidth));
        Delete(DataLine, 1, AnimationFieldWidth);
      end;
      Inc(EntryIndex);
    until PAnimationByteFrameGrid(ActorFrameTable)^[RowIndex, EntryIndex - 1, 3] = EndOfFrameSequence;
  end;
  Close(AnimationFile);
  Assign(AnimationFile, DataDirectory + 'neintrag.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 100 do
  begin
    if not Eof(AnimationFile) then Readln(AnimationFile, DataLine) else Halt(0);
    for EntryIndex := 0 to 3 do
    begin
      TransitionRows^[RowIndex, EntryIndex] := StrToInt(Copy(DataLine, 1, TransitionFieldWidth));
      Delete(DataLine, 1, TransitionFieldWidth);
    end;
  end;
  Close(AnimationFile);
  Assign(AnimationFile, DataDirectory + 'animdat3.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 15 do
    for EntryIndex := 0 to CoordinateFrameRanges.Ranges[RowIndex].LastFrame do
    begin
      if not Eof(AnimationFile) then Readln(AnimationFile, DataLine) else Halt(0);
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[RowIndex, EntryIndex].X := StrToInt(Copy(DataLine, 1,
    AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[RowIndex, EntryIndex].Y := StrToInt(Copy(DataLine, 1,
    AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[RowIndex, EntryIndex].Direction := StrToInt(Copy(
    DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  Close(AnimationFile);
  Assign(AnimationFile, DataDirectory + 'animdat4.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 7 do
    for EntryIndex := 0 to 15 do
    begin
      if not Eof(AnimationFile) then Readln(AnimationFile, DataLine) else Halt(0);
      PAnimationFrames(CompactActorFrameTablePtr)^[RowIndex, EntryIndex].X := StrToInt(Copy(DataLine, 1,
    AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PAnimationFrames(CompactActorFrameTablePtr)^[RowIndex, EntryIndex].Y := StrToInt(Copy(DataLine, 1,
    AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PAnimationFrames(CompactActorFrameTablePtr)^[RowIndex, EntryIndex].Direction := StrToInt(Copy(DataLine, 1,
    AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  Close(AnimationFile);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x0011868c }
procedure InitializeAnimationSubsystem;
type
  PTransitionStorage = ^Pointer;
const
  LastMapTileIndex = 250;
  LastActorSlotIndex = 1600;
  LastReservedActorSlot = 35;
const
  TerrainGridBytes = SizeOf(MAP.TTileByteGrid);
var Index, GridColumn: Integer;
begin
  GetMem(VisibleActorsPtr, SizeOf(TVisibleActorEntries));
  GetMem(Slots, SizeOf(TActorPositionSlots));
  GetMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));
  GetMem(ActorFrameTable, SizeOf(TAnimationByteFrameGrid));
  GetMem(PrimaryActorTileStateMap, TerrainGridBytes);
  GetMem(SecondaryActorTileStateMap, TerrainGridBytes);
  GetMem(PTransitionStorage(@TransitionRowsStorage[0])^, SizeOf(TAnimationByteRows));
  GetMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));
  GetMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));
  for Index := 0 to LastMapTileIndex do
    for GridColumn := 0 to LastMapTileIndex do
    begin
      PrimaryActorTileStateMap^[Index, GridColumn] := 255;
      SecondaryActorTileStateMap^[Index, GridColumn] := 255;
    end;
  for Index := 1 to LastActorSlotIndex do
  begin
    MAP.PActorStates(Slots)^[Index].TileX := 0;
    MAP.PActorStates(Slots)^[Index].TileY := 0;
    MAP.PActorStates(Slots)^[Index].PixelOffsetX := 0;
    MAP.PActorStates(Slots)^[Index].PixelOffsetY := 0;
    MAP.PActorStates(Slots)^[Index].KindSpecificSelector := 0;
    MAP.PActorStates(Slots)^[Index].SpriteIndex := 0;
    MAP.PActorStates(Slots)^[Index].ScreenLeft := 0;
    MAP.PActorStates(Slots)^[Index].ScreenTop := 0;
    MAP.PActorStates(Slots)^[Index].ScreenWidth := 0;
    MAP.PActorStates(Slots)^[Index].ScreenHeight := 0;
    MAP.PActorStates(Slots)^[Index].Visible := 0;
    MAP.PActorStates(Slots)^[Index].Kind := 0;
    MAP.PActorStates(Slots)^[Index].KindSpecificState := 0;
    MAP.PActorStates(Slots)^[Index].KindSpecificValue := 100;
  end;
  for Index := 1 to LastReservedActorSlot do
    MAP.PActorStates(Slots)^[Index].Kind := 6;
  for Index := 0 to LastActorSlotIndex do
  begin
    MAP.PActorStates(Slots)^[Index].UnresolvedByteBeforeOcclusion := 1;
    MAP.PActorStates(Slots)^[Index].SkipOcclusionAndTileCleanup := 0;
  end;
  ActorSlotHighWater := 47;
  SpawnedKind3Count := 0;
  SpawnedKind2Count := 0;
  LoadAnimationDataTables;
end;

{ ADDRESS: MAIN 0x001188bb }
procedure ReleaseAnimationSubsystem;
type
  PTransitionRowsSlot = ^Pointer;
const
  TerrainGridBytes = SizeOf(MAP.TTileByteGrid);
begin
  FreeMem(Slots, SizeOf(TActorPositionSlots));
  FreeMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));
  FreeMem(ActorFrameTable, SizeOf(TAnimationByteFrameGrid));
  FreeMem(PrimaryActorTileStateMap, TerrainGridBytes);
  FreeMem(SecondaryActorTileStateMap, TerrainGridBytes);
  FreeMem(PTransitionRowsSlot(@TransitionRowsStorage[0])^, SizeOf(TAnimationByteRows));
  FreeMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));
  FreeMem(VisibleActorsPtr, SizeOf(TVisibleActorEntries));
  FreeMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));
end;

{$I-}
{ ADDRESS: MAIN 0x00118950 }
procedure WriteAnimationState(var StateFile: file);
type PPointerSlot = ^Pointer;
var ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
begin
  BlockWrite(StateFile, ControlData.Deltas, SizeOf(ControlData.Deltas));
  BlockWrite(StateFile, Slots^, SizeOf(TActorPositionSlots));
  BlockWrite(StateFile, ActorFrameTable^, SizeOf(TAnimationByteFrameGrid));
  BlockWrite(StateFile, PPointerSlot(@TransitionRowsStorage[0])^^, SizeOf(TAnimationByteRows));
  BlockWrite(StateFile, ActorCoordinateFrameTablePtr^, SizeOf(TCoordinateFrameBanks));
  BlockWrite(StateFile, ActorSlotHighWater, 2);
  BlockWrite(StateFile, SpawnedKind2Count, 2);
  BlockWrite(StateFile, SpawnedKind3Count, 2);
end;
{$I+}

{$I-}
{ ADDRESS: MAIN 0x00118a07 }
procedure ReadAnimationState(var StateFile: file);
type PPointerSlot = ^Pointer;
var ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
begin
  BlockRead(StateFile, ControlData.Deltas, SizeOf(ControlData.Deltas));
  BlockRead(StateFile, Slots^, SizeOf(TActorPositionSlots));
  BlockRead(StateFile, ActorFrameTable^, SizeOf(TAnimationByteFrameGrid));
  BlockRead(StateFile, PPointerSlot(@TransitionRowsStorage[0])^^, SizeOf(TAnimationByteRows));
  BlockRead(StateFile, ActorCoordinateFrameTablePtr^, SizeOf(TCoordinateFrameBanks));
  BlockRead(StateFile, ActorSlotHighWater, 2);
  BlockRead(StateFile, SpawnedKind2Count, 2);
  BlockRead(StateFile, SpawnedKind3Count, 2);
end;
{$I+}
end.
