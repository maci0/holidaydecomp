unit ANIM;
{ Pascal reconstruction of German code segment 17 (35517 bytes).
  Role: actor slots: spawning, sprite rendering and tile-layer bookkeeping; loads animdat1-4.dat and neintrag.dat.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, SysUtils{$IFDEF HD_WIN32}, UIBASE{$ENDIF};

type
  TMapImageReceiver = packed record
    OpaqueHead: array[0..0] of Byte;
  end;
  PMapImageReceiver = ^TMapImageReceiver;
  TAnimationMapWindowView = packed record
    FormAndLeadingImages: array[0..{$IFDEF HD_WIN32}VclFormBytes + 7{$ELSE}387{$ENDIF}] of Byte;
    MapImage: PMapImageReceiver;
  end;
  PAnimationMapWindowView = ^TAnimationMapWindowView;
  TSignedActorSlotView = packed record
    TileX, TileY: SmallInt;
    PixelOffsetX, PixelOffsetY, KindSpecificSelector: Word;
    case Boolean of
      False: (SpriteIndex: Word; ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
        UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
        KindSpecificState: Word;
        KindSpecificValue: LongInt;
        KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word);
      True: (SignedSpriteIndex: SmallInt);
  end;
  { 1600 is MAP.LastActorSlotIndex; MAP is not visible in this interface. }
  TSignedActorSlots = array[0..1600] of TSignedActorSlotView;
  PSignedActorSlots = ^TSignedActorSlots;  { Non-owning signed-coordinate view of MAP.Slots. }
  TAnimationDirectionDelta = packed record X, Y: SmallInt; end;
  { Non-owning typed view of logical UBERMENU.Data3C00, bytes 0..66. }
  TAnimationControlView = packed record
    Prefix: array[0..45] of Byte;
    Deltas: array[0..4] of TAnimationDirectionDelta;
    MissHolidayActorSpawned: Byte;
  end;
  { Non-owning typed view of logical SCHLUSS.Data3200 and the bytes after it, 3200..361F. }
  TAnimationLookupSpan = packed record
    Prefix: array[0..383] of Byte;
    StructureOffsets: array[0..3, 104..107] of TAnimationDirectionDelta;
    FacingSpriteBases: array[0..3, 53..58] of SmallInt;
    SpriteOffsets: array[0..3, 0..7] of SmallInt;
    case Boolean of
      False: (MotionRows: array[0..3, 0..15] of SmallInt;
        FacingOffsets: array[0..3, 0..2] of TAnimationDirectionDelta;
        FacingFrameRows: array[0..3, 0..39] of SmallInt);
      True: (UnsignedMotionRows: array[0..3, 0..15] of Word);
  end;
  TAnimationSpriteMetrics = packed record
    case Byte of
      0: (Height, Width, SourceX, SourceY, MaskX, MaskY: SmallInt;
        UnusedBytes: array[0..7] of Byte; SheetIndex: SmallInt);
      1: (UnsignedHeight, UnsignedWidth, UnsignedSourceX, UnsignedSourceY: Word);
      2: (Values: array[0..10] of SmallInt);
  end;
  TAnimationSpriteMetricsTable = array[0..682] of TAnimationSpriteMetrics;
  PAnimationSpriteMetricsTable = ^TAnimationSpriteMetricsTable;
  TAnimationFrame = packed record
    case Boolean of
      False: (X, Y, Direction: SmallInt);
      True: (UnsignedX, UnsignedY, UnsignedDirection: Word);
  end;
  TAnimationFrames = array[0..7, 0..15] of TAnimationFrame;
  PAnimationFrames = ^TAnimationFrames;
  TCoordinateFrameBanks = array[0..15, 0..30] of TAnimationFrame;
  PCoordinateFrameBanks = ^TCoordinateFrameBanks;
  { DS read span for signed orientation and every byte-valued structure tile kind. }
  TMissHolidayActorOffsetSpan = packed record
    Prefix: array[0..87] of Byte;
    Offsets: array[-128..127, 0..1] of TAnimationDirectionDelta;
    Overflow: array[0..1015] of Byte;
  end;
  TAnimationFrameRange = packed record LastFrame, InitialFrame: SmallInt; end;
  TAnimationMovementData = packed record
    Prefix: array[0..31] of Byte;
    Ranges: array[0..15] of TAnimationFrameRange;
    MotionDeltas: array[0..15] of TAnimationDirectionDelta;
    SiteGap: array[0..215] of Byte;
    StateToMotion: array[0..24] of Byte;
    Alignment: Byte;
    DirectionToMotion: array[0..15] of Byte;
    Tail: array[0..93] of Byte;
  end;

{$IFDEF HD_WIN32}
const
  ActorSlotSizeCheck = 1 div Ord(SizeOf(TSignedActorSlotView) = 40);
  AnimationFrameSizeCheck = 1 div Ord(SizeOf(TAnimationFrame) = 6);
  SpriteMetricsSizeCheck = 1 div Ord(SizeOf(TAnimationSpriteMetrics) = 22);
  MovementTableSizeCheck = 1 div Ord(SizeOf(TAnimationMovementData) = 512);
{$ENDIF}

procedure ClearMissHolidayActorSpawned;
function IsPackedPositionVisible(Position: LongInt): Byte;
procedure SpawnFloatingValueIndicator(Position, Value: LongInt);
procedure SpawnActorAtPosition(Position: LongInt; Kind: Word);
function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;
function RemoveFirstOriginLinkedActor(OriginY, OriginX: Word): Boolean;
function RemoveOriginLinkedActors(OriginY, OriginX: Word): Boolean;
procedure RemoveActorSlot(ActorIndex: Word);
procedure SaveActorBackgroundForDrawing(ActorIndex: Word);
{$IFDEF HD_WIN32}
procedure RefreshMapCanvasHandles;
{$ENDIF}
procedure CollectAndSortVisibleActors;
procedure RenderSortedVisibleActors;
procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; DrawTerrainOcclusion: Byte;
  UnusedSpriteWord: Word; SpriteSourceMode, FirstOcclusionIndex: Byte);
function HasActorSpawnConflict(TileY, TileX, Kind, Unused: Word): Boolean;
function HasAnyActorAtTile(TileY, TileX: Word): Boolean;
function GetRotatedSlopeKind(TileX, TileY: Word): Byte;
function GetViewCornerHeightOrZero(TileX, TileY: Word): Byte;
procedure UpdateRoadTrafficSpriteOffsets(ActorIndex: Word);
function MatchesActorStepTerrain(Direction: Byte; ActorIndex: Word): Boolean;
function NextTileMatchesAnyLayerState(Direction, ActorIndex: Word;
  State1, State2, State3, State4, State5, State6: Byte): Boolean;
function IsNextActorStepBlocked(Direction, ActorIndex: Word): Boolean;
procedure ClearActorTileLayers(ActorIndex: Word);
procedure ClearActorTransitionTileLayers(ActorIndex: Word);
procedure PlaceActorStateInTileLayer(ActorIndex: Word);
procedure ReserveNextActorTileState(ActorIndex, Direction: Word);
procedure UpdateActorMotionForTerrain(ActorIndex, MotionState, Direction: Word);
procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);
procedure ClearTileActorsAndSpawnDemolition(TileY, TileX: Integer);
procedure RemoveConstructionSiteActorsInFootprint(TileY, TileX: SmallInt; TileKind: Byte);
procedure ClearToolPreviewActorSlots(UnusedFirst, UnusedSecond: Word);
procedure ClearToolPreviewActors;
procedure UpdateHarborActorSpriteOffsets(ActorIndex: Word);
procedure UpdateSurfChampionshipSpriteOffsets(ActorIndex: Word);
procedure UpdateHelicopterSpritesAndOffsets(ActorIndex: Word);
procedure HideFilteredActorKinds;
procedure ShowFilteredActorKinds;
{$IFDEF MULTIPLAYER}
{$F-}
procedure RefreshActorsForViewRotation;
{$F+}
{$ENDIF}
procedure RenderAnimationFrame;
procedure InitializeAnimationSubsystem;
procedure ReleaseAnimationSubsystem;
procedure WriteAnimationState(var StateFile: file);
procedure ReadAnimationState(var StateFile: file);
var
  SortAnchor17: array[0..15] of Byte;

implementation

{$IFDEF ENGLISH}
uses {$IFDEF MULTIPLAYER}LANWORLD, LANSOUND, {$ENDIF}{$IFDEF HD}HDVIEW, {$IFDEF HD_WIN32}FRAMES, {$ENDIF}{$ENDIF}
  WINPROCS, DUMMY, BACKGROU, DATEN, GFX, DARSTELL, WAVEFX, SCHLUSS, UBERMENU, EREIGN, OBJEKT, SOUND, MAP;
{$ELSE}
uses {$IFDEF HD}HDVIEW, {$ENDIF}WinProcs, BACKGROU, DUMMY, DATEN, GFX, DARSTELL, SCHLUSS, UBERMENU, EREIGN, OBJEKT, SOUND,
  MAP;
{$ENDIF}

var
  ControlData: TAnimationControlView absolute UBERMENU.Data3C00;
  Maps: TAnimationLookupSpan absolute SCHLUSS.Data3200;
  MissHolidayActorOffsets: TMissHolidayActorOffsetSpan absolute UBERMENU.Data3600;

{ ADDRESS: MAIN 0x00110002 }
procedure ClearMissHolidayActorSpawned;
begin
  ControlData.MissHolidayActorSpawned := 0;
end;

{ ADDRESS: MAIN 0x0011000c }
function IsPackedPositionVisible(Position: LongInt): Byte;
var
  UnusedFrameLong: LongInt;
  Coordinates: GFX.TSignedMapPoint absolute Position;
begin
  IsPackedPositionVisible := Byte({$IFDEF MULTIPLAYER}LANSOUND.HeardAt{$ELSE}DARSTELL.IsMapTileVisible{$ENDIF}
    (Coordinates.X, Coordinates.Y));
end;

{$F-}
{ ADDRESS: MAIN 0x00110025 }
procedure AssignActorSlotFields(ActorIndex: Word;
  TileX, TileY, PixelOffsetX, PixelOffsetY, KindSpecificSelector, SpriteIndex: Word;
  UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible, ActorKind: Byte;
  KindSpecificState: Word;
  KindSpecificValue: LongInt;
  KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word);
begin
  Slots^[ActorIndex].TileX := TileX;
  Slots^[ActorIndex].TileY := TileY;
  Slots^[ActorIndex].PixelOffsetX := PixelOffsetX;
  Slots^[ActorIndex].PixelOffsetY := PixelOffsetY;
  Slots^[ActorIndex].KindSpecificSelector := KindSpecificSelector;
  Slots^[ActorIndex].SpriteIndex := SpriteIndex;
  Slots^[ActorIndex].UnusedSlotFlag := UnusedSlotFlag;
  Slots^[ActorIndex].SkipOcclusionAndTileCleanup := SkipOcclusionAndTileCleanup;
  Slots^[ActorIndex].Visible := Visible;
  Slots^[ActorIndex].Kind := ActorKind;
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
  for ActorIndex := LastReservedActorSlot + 1 to ActorSlotHighWaterStart - 1 do
    if Slots^[ActorIndex].Kind = 0 then
    begin
      Slots^[ActorIndex].Kind := 1;
      PActorStates(Slots)^[ActorIndex].Position := Position;
      Slots^[ActorIndex].PixelOffsetY := 15;
      Slots^[ActorIndex].UnusedSlotFlag := 1;
      Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
      Slots^[ActorIndex].Visible := 1;
      PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
      PActorStates(Slots)^[ActorIndex].KindSpecificValue := Value;
      Slots^[ActorIndex].SpriteIndex := 0;
      {$IFDEF HD_WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWaterStart - 1{$ENDIF};
    end;
end;

{ ADDRESS: MAIN 0x00110324 }
procedure SpawnActorAtPosition(Position: LongInt; Kind: Word);
type
  TSpawnLookupView = packed record
    Prefix: array[0..1] of Byte;
    case Byte of
      0: (StructureOffsets: array[0..255] of TAnimationDirectionDelta);
      1: (Skip: array[0..431] of Byte; SpriteOffsets: array[0..61] of Word);
  end;
  TSpawnVehicle = packed record
    FirstOffsetX, FirstOffsetY, UnusedFirstWord1, UnusedFirstWord2, KindSpecificSelector: SmallInt;
    SecondOffsetX, SecondOffsetY, UnusedSecondWord1, UnusedSecondWord2: SmallInt;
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
  SpawnLookup: TSpawnLookupView absolute UBERMENU.Data3A00;
  Vehicles: TSpawnVehicles absolute SCHLUSS.Data3200;
  CoordinateFrameRanges: TAnimationMovementData absolute UBERMENU.Data3600;
begin
  if (Kind <> 7) and (Kind <> 8) and (Kind <> 9) and (Kind <> MAP.HelicopterActorKind) then
  begin
    UsedHighWaterSlot := False;
    for ActorIndex := ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
      if (Slots^[ActorIndex].Kind = 0) and (ActorIndex < 1400) then
      begin
        if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
          case Kind of
            17, 18, 19, 20, 21, 22:
              if not HasActorSpawnConflict(Point.Y, Point.X, Kind, ActorIndex) then
              begin
                Slots^[ActorIndex].Kind := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].Position := Position;
                Slots^[ActorIndex].SpriteIndex := ((Kind - 17) shl 3) + 157;
                Slots^[ActorIndex].KindSpecificSelector := 2;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 2;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].PixelOffsetX :=
                  ActorFrameTable^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
                    Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].PixelOffsetX;
                Slots^[ActorIndex].PixelOffsetY :=
                  ActorFrameTable^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
                    Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].PixelOffsetY;
                case DUMMY.ReadBoundedTerrainBaseKind(Point.X, Point.Y) of
                  10, 12, 14, 16, 25, 27, 29, 31: PActorStates(Slots)^[ActorIndex].KindSpecificState := 2;
                  11, 13, 15, 26, 28, 30: PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                  17, 32: PActorStates(Slots)^[ActorIndex].KindSpecificState := 4;
                  18, 33: PActorStates(Slots)^[ActorIndex].KindSpecificState := 6;
                  19, 34: PActorStates(Slots)^[ActorIndex].KindSpecificState := 8;
                  20, 35: PActorStates(Slots)^[ActorIndex].KindSpecificState := 10;
                  21, 36, 51: PActorStates(Slots)^[ActorIndex].KindSpecificState := 12;
                  22, 37, 52: PActorStates(Slots)^[ActorIndex].KindSpecificState := 14;
                  23, 38, 53: PActorStates(Slots)^[ActorIndex].KindSpecificState := 17;
                  24, 39, 54: PActorStates(Slots)^[ActorIndex].KindSpecificState := 18;
                end;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PrimaryActorTileStateMap^[Integer(Point.X), Integer(Point.Y)] :=
                  Byte(PActorStates(Slots)^[ActorIndex].KindSpecificState);
                UpdateRoadTrafficSpriteOffsets(ActorIndex);
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := MAP.SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            MAP.WhaleActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState :=
                  28 - ((PSignedActorSlots(Slots)^[ActorIndex].TileX + PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 28);
                PActorStates(Slots)^[ActorIndex].KindSpecificValue :=
                  Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState) + 700;
                Slots^[ActorIndex].SpriteIndex :=
                  SpawnLookup.SpriteOffsets[(Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState) +
                      PSignedActorSlots(Slots)^[ActorIndex].TileX +
                      PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 28 + 22] + 24;
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundWhale);
                PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                  PSignedActorSlots(Slots)^[ActorIndex].TileY] := Byte(Kind);
              end;
            MAP.SharkActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 255;
                Slots^[ActorIndex].SpriteIndex :=
                  SpawnLookup.SpriteOffsets[(Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState) +
                      PSignedActorSlots(Slots)^[ActorIndex].TileX +
                      PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 12 + 10] + 24;
                PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                  PSignedActorSlots(Slots)^[ActorIndex].TileY] := Byte(Kind);
              end;
            MAP.TennisActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 255;
                Slots^[ActorIndex].SpriteIndex :=
                  SpawnLookup.SpriteOffsets[(Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState) +
                      PSignedActorSlots(Slots)^[ActorIndex].TileX +
                      PSignedActorSlots(Slots)^[ActorIndex].TileY) mod 10] + 24;
              end;
            26:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
                PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 34;
                Slots^[ActorIndex].PixelOffsetY := Word(-13);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 12;
                Slots^[ActorIndex].SpriteIndex := 227;
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundElectricity);
              end;
            27:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
                PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 6;
                Slots^[ActorIndex].PixelOffsetY := Word(-11);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 40;
                Slots^[ActorIndex].SpriteIndex := 239;
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundSewagePlant);
              end;
            28:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 50;
                Slots^[ActorIndex].PixelOffsetY := Word(-7);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 259;
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundElephant);
              end;
            29:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 55;
                Slots^[ActorIndex].PixelOffsetY := Word(-39);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 267;
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundLion);
              end;
            30:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := Word(-36);
                Slots^[ActorIndex].PixelOffsetY := Word(-33);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 275;
              end;
            31:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 9;
                Slots^[ActorIndex].PixelOffsetY := Word(-8);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 283;
              end;
            32:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].SpriteIndex := 291;
                { kept: overwritten below before any read, but dropping it changes the generated code. }
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := Position;
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileX) + LongInt(Random(5)) - 2;
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileY) + LongInt(Random(5)) - 2;
                PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                  PSignedActorSlots(Slots)^[ActorIndex].TileY] := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := MAP.SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            33:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].SpriteIndex := 299;
                { The repeated store is kept: dropping it changes the generated code. }
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := Position;
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := Position;
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileX) + LongInt(Random(5)) - 2;
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  LongInt(PSignedActorSlots(Slots)^[ActorIndex].TileY) + LongInt(Random(5)) - 2;
                PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                  PSignedActorSlots(Slots)^[ActorIndex].TileY] := Byte(Kind);
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := MAP.SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            34, 35, 36:
              begin
                PActorStates(Slots)^[ActorIndex].Position := OBJEKT.GetNearestMapCorner(Position);
                StructureKind := DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y);
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord := Integer(Point.X) +
                  SpawnLookup.StructureOffsets[StructureKind].X;
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord := Integer(Point.Y) +
                  SpawnLookup.StructureOffsets[StructureKind].Y;
                PActorStates(Slots)^[ActorIndex].SpawnOriginPosition := PActorStates(Slots)^[ActorIndex].Position;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificValue := 0;
                PActorStates(Slots)^[ActorIndex].KindSpecificTailWord := 0;
                case Kind of
                  34: Slots^[ActorIndex].SpriteIndex := 307;
                  35: Slots^[ActorIndex].SpriteIndex := 315;
                  36: Slots^[ActorIndex].SpriteIndex := 323;
                end;
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                  PSignedActorSlots(Slots)^[ActorIndex].TileY] := Byte(Kind);
              end;
            MAP.ConstructionSiteActorKind:
              begin
                AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 6, Word(-4), 0, 339, 1, 0, 1, Byte(Kind), 0, 20, 0, 0, 0,
                  0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  case Random(5) of
                    0: PlaySoundEffect(SoundHammer);
                    1: PlaySoundEffect(SoundCircularSaw);
                    2: PlaySoundEffect(SoundJackhammer);
                    3: PlaySoundEffect(SoundSaw);
                    4: PlaySoundEffect(SoundCrane);
                  end;
              end;
            39: AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 14, 3, 0, 359, 1, 0, 1, Byte(Kind), 0, 10, 0, 0, 0, 0, 0);
            40:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 33, 5, 0, 364, 1, 0, 1, Byte(Kind), 0, 32, 0,
                  0, 0, 0, 0);
              end;
            41: AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 32, 3, 0, 372, 1, 0, 1, Byte(Kind), 0, 8, 0, 0, 0, 0, 0);
            48: AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 25, 15, 0, 432, 1, 0, 1, Byte(Kind), 0, 6, 0, 0, 0, 0, 0);
            49:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 19, Word(-2), 0, 438, 1, 0, 1, Byte(Kind), 0,
                  9, 0, 0, 0, 0, 0);
              end;
            50:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 24, Word(-22), 0, 447, 1, 0, 1, Byte(Kind), 0,
                  7, 0, 0, 0, 0, 0);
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
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), Word(-29), Word(-34), 0, 461, 1, 0, 1,
                  Byte(Kind), 0, 17, 0, 0, 0, 0, 0);
              end;
            53:
              begin
                AssignActorSlotFields(ActorIndex, Point.X, Point.Y, Word(-1), 12, 0,
                  Maps.FacingSpriteBases[DATEN.MapFacing, Kind], 1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount,
                  4, 0, 0, 0);
                OBJEKT.UpdateActorNegativeYOffsets(ActorIndex);
              end;
            54:
              begin
                AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 27, 12, 0, Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                  1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 4, 0, 0, 0);
                OBJEKT.UpdateActorNegativeXOffsets(ActorIndex);
              end;
            55:
              begin
                AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 7, 11, 0, Maps.FacingSpriteBases[DATEN.MapFacing, Kind], 1,
                  0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 2, 0, 0, 0);
                OBJEKT.UpdateActorTwoStepNegativeYOffsets(ActorIndex);
              end;
            56:
              begin
                AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 25, 11, 0, Maps.FacingSpriteBases[DATEN.MapFacing, Kind],
                  1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 2, 0, 0, 0);
                OBJEKT.UpdateActorTwoStepNegativeXOffsets(ActorIndex);
              end;
            57:
              AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 16, 7, 0, Maps.FacingSpriteBases[DATEN.MapFacing, Kind], 1,
                0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 0, 0, 0, 0);
            58:
              AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 16, 7, 0, Maps.FacingSpriteBases[DATEN.MapFacing, Kind], 1,
                0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 0, 0, 0, 0);
            59:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), Word(-16), Word(-29), 0, 502, 1, 0, 1,
                  Byte(Kind), 0, 20, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundDisco);
              end;
            60:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 8, Word(-89), 0, 504, 1, 0, 1, Byte(Kind), 0,
                  20, 0, 0, 0, 0, 0);
              end;
            61:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 7, Word(-15), 0, 514, 1, 0, 1, Byte(Kind), 0,
                  20, 0, 0, 0, 0, 0);
              end;
            62:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 2].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 2].Y + Integer(Origin.Y), 54, Word(-33), 0, 524, 1, 0, 1, Byte(Kind), 0,
                  18, 0, 0, 0, 0, 0);
              end;
            63:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 0, 2, 0, 533, 1, 0, 1, Byte(Kind), 0, 40, 0, 0,
                  0, 0, 0);
              end;
            64:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 10, 2, 0, 543, 1, 0, 1, Byte(Kind), 0, 20, 0,
                  0, 0, 0, 0);
              end;
            65:
              begin
                ControlData.MissHolidayActorSpawned := 1;
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(
                  ActorIndex,
                  MissHolidayActorOffsets.Offsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y)].X +
                    Integer(Origin.X),
                  MissHolidayActorOffsets.Offsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y)].Y +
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
              AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 19, 12, 0, 563, 1, 0, 1, Byte(Kind), 0, 255, 0, 0, 0, 0, 0);
            67:
              AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 25, 14, 0, 573, 1, 0, 1, Byte(Kind), 0, 100, 0, 0, 0, 0, 0);
            68:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 2, Word(-35), 0, 583, 1, 0, 1, Byte(Kind), 0,
                  100, 0, 0, 0, 0, 0);
              end;
            69:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 16, Word(-7), 0, 593, 1, 0, 1, Byte(Kind), 0,
                  10, 0, 0, 0, 0, 0);
              end;
            71:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 59, 2, 0, 603, 1, 0, 1, Byte(Kind), 0, 10, 0,
                  0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            72:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), Word(-8), Word(-4), 0, 613, 1, 0, 1,
                  Byte(Kind), 0, 10, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            73:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 49, Word(-9), 0, 623, 1, 0, 1, Byte(Kind), 0,
                  10, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            74:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 22, 0, 0, 633, 1, 0, 1, Byte(Kind), 0, 10, 0,
                  0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            75:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 27, 11, 0, 643, 1, 0, 1, Byte(Kind), 0, 10, 0,
                  0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            76:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 10, Word(-12), 0, 653, 1, 0, 1, Byte(Kind), 0,
                  10, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            77:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 0, Word(-55), 0, 663, 1, 0, 1, Byte(Kind), 0,
                  60, 0, 0, 0, 0, 0);
              end;
            78:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 64, Word(-23), 0, 673, 1, 0, 1, Byte(Kind), 0,
                  60, 0, 0, 0, 0, 0);
              end;
            79:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 0, 9, 0, 663, 1, 0, 1, Byte(Kind), 0, 60, 0, 0,
                  0, 0, 0);
              end;
            80:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 0, Word(-23), 0, 663, 1, 0, 1, Byte(Kind), 0,
                  60, 0, 0, 0, 0, 0);
              end;
          end;
        case Kind of
          6: ;
          MAP.ExplosionActorKind:
            begin
              Slots^[ActorIndex].Kind := Byte(Kind);
              PActorStates(Slots)^[ActorIndex].Position := Position;
              Slots^[ActorIndex].UnusedSlotFlag := 1;
              Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              Slots^[ActorIndex].Visible := 1;
              PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
              PActorStates(Slots)^[ActorIndex].KindSpecificValue := 8;
              Slots^[ActorIndex].SpriteIndex := 219;
              Slots^[ActorIndex].PixelOffsetX :=
                31 - PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Width div 2;
              Slots^[ActorIndex].PixelOffsetY :=
                16 - PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Height div 2;
              if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                case Random(2) of
                  0: PlaySoundEffect(SoundExplosion1);
                  1: PlaySoundEffect(SoundExplosion2);
                end;
            end;
          MAP.DemolitionActorKind:
            begin
              Slots^[ActorIndex].Kind := Byte(Kind);
              PActorStates(Slots)^[ActorIndex].Position := Position;
              Slots^[ActorIndex].UnusedSlotFlag := 1;
              Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              Slots^[ActorIndex].Visible := 1;
              PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
              PActorStates(Slots)^[ActorIndex].KindSpecificValue := 8;
              Slots^[ActorIndex].SpriteIndex := 331;
              Slots^[ActorIndex].PixelOffsetX :=
                31 - PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Width div 2;
              Slots^[ActorIndex].PixelOffsetY :=
                16 - PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Height div 2;
              if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                case Random(2) of
                  0: PlaySoundEffect(SoundCrash);
                  1: PlaySoundEffect(SoundDemolition);
                end;
            end;
          42:
            AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 0, 0, 0, GetRotatedSlopeKind(Point.X, Point.Y) + 380,
              1, 1, 1, Byte(Kind), 0, 10, 0, 0, 0, 0, 0);
          70:
            AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 0, 0, 0, GetRotatedSlopeKind(Point.X, Point.Y) + 380,
              1, 1, 1, Byte(Kind), 0, 100, 0, 0, 0, 0, 0);
          43, 44, 45:
            begin
              AssignActorSlotFields(ActorIndex, Point.X, Point.Y, 0, 0, 0, (Kind - 43) * 3 + 399, 1, 0, 1, Byte(Kind), 0,
                30, 0, 0, 0, 0, 0);
              PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
                PSignedActorSlots(Slots)^[ActorIndex].TileY] := Byte(Kind);
            end;
        end;
        if ActorIndex = Integer(ActorSlotHighWater) then UsedHighWaterSlot := True;
        {$IFDEF HD_WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWater{$ENDIF};
      end;
    if (UsedHighWaterSlot = True) and (Integer(ActorSlotHighWater) < 1400) then Inc(ActorSlotHighWater);
  end
  else if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    for ActorIndex := 1400 to 1500 do
      if Slots^[ActorIndex].Kind = 0 then
        if Kind <> MAP.HelicopterActorKind then
        begin
          Slots^[ActorIndex].KindSpecificSelector :=
            Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].KindSpecificSelector;
          case Slots^[ActorIndex].KindSpecificSelector of
            25:
              if Random(2) = 1 then
              begin
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y))) - 1) * 9) div 24 +
                  Integer(Point.X) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetX;
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetY + Integer(Point.Y);
                PActorStates(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetX + Integer(Point.X);
                PActorStates(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetY + Integer(Point.Y);
              end
              else
              begin
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y))) - 1) * 9) div 24 +
                  Integer(Point.X) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetX;
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetY + Integer(Point.Y);
                PActorStates(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetX + Integer(Point.X);
                PActorStates(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetY + Integer(Point.Y);
              end;
            31:
              if Random(2) = 1 then
              begin
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetX + Integer(Point.X);
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y))) - 1) * 9) div 24 +
                  Integer(Point.Y) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetY;
                PActorStates(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetX + Integer(Point.X);
                PActorStates(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].FirstOffsetY + Integer(Point.Y);
              end
              else
              begin
                PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetX + Integer(Point.X);
                PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord :=
                  (220 - (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(Point.X), Integer(Point.Y))) - 1) * 9) div 24 +
                  Integer(Point.Y) + Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetY;
                PActorStates(Slots)^[ActorIndex].OriginTileX :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetX + Integer(Point.X);
                PActorStates(Slots)^[ActorIndex].OriginTileY :=
                  Vehicles.Rows[DUMMY.ReadBoundedStructureTileKind(Point.X, Point.Y) - 40].SecondOffsetY + Integer(Point.Y);
              end;
          end;
          PairedActorIndex := ActorIndex + 100;
          Slots^[ActorIndex].Kind := Byte(Kind);
          PActorStates(Slots)^[ActorIndex].Position :=
            OBJEKT.GetNearestMapCorner(PActorStates(Slots)^[ActorIndex].SpawnTargetPosition);
          Slots^[ActorIndex].PixelOffsetX := 0;
          Slots^[ActorIndex].PixelOffsetY := Word(-5);
          Slots^[ActorIndex].UnusedSlotFlag := 1;
          Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[ActorIndex].Visible := 1;
          PActorStates(Slots)^[ActorIndex].KindSpecificState := 0;
          PActorStates(Slots)^[ActorIndex].KindSpecificValue := 0;
          Slots^[ActorIndex].SpriteIndex := (Slots^[ActorIndex].Kind - 7) * 8 + 107 +
            Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
          PActorStates(Slots)^[ActorIndex].KindSpecificTailWord := 220;
          Slots^[PairedActorIndex].Kind := Byte(Kind + 3);
          PActorStates(Slots)^[PairedActorIndex].Position := PActorStates(Slots)^[ActorIndex].Position;
          Slots^[PairedActorIndex].KindSpecificSelector := Slots^[ActorIndex].KindSpecificSelector;
          Slots^[PairedActorIndex].PixelOffsetX := 0;
          PActorStates(Slots)^[PairedActorIndex].KindSpecificState := 0;
          Slots^[PairedActorIndex].SpriteIndex := (Slots^[ActorIndex].Kind - 7) * 8 + 131 +
            Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
          PActorStates(Slots)^[PairedActorIndex].KindSpecificValue := 0;
          Slots^[PairedActorIndex].PixelOffsetY := 0;
          Slots^[PairedActorIndex].UnusedSlotFlag := 1;
          Slots^[PairedActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[PairedActorIndex].Visible := 1;
          {$IFDEF HD_WIN32}Break{$ELSE}ActorIndex := 1500{$ENDIF};
        end
        else
        begin
          PairedActorIndex := ActorIndex + 100;
          PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord := 3;
          Slots^[ActorIndex].Kind := Byte(Kind);
          PActorStates(Slots)^[ActorIndex].Position := Position;
          Slots^[ActorIndex].UnusedSlotFlag := 1;
          Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[ActorIndex].Visible := 1;
          Slots^[ActorIndex].KindSpecificSelector := Random(8);
          PActorStates(Slots)^[ActorIndex].KindSpecificState := 20;
          PActorStates(Slots)^[ActorIndex].KindSpecificValue :=
            CoordinateFrameRanges.Ranges[Slots^[ActorIndex].KindSpecificSelector].InitialFrame;
          Slots^[ActorIndex].SpriteIndex := 408;
          PActorStates(Slots)^[ActorIndex].KindSpecificTailWord := 0;
          Slots^[PairedActorIndex].Kind := Byte(Kind + 1);
          PActorStates(Slots)^[PairedActorIndex].Position := PActorStates(Slots)^[ActorIndex].Position;
          Slots^[PairedActorIndex].KindSpecificSelector := Slots^[ActorIndex].KindSpecificSelector;
          Slots^[PairedActorIndex].PixelOffsetX := 0;
          PActorStates(Slots)^[PairedActorIndex].KindSpecificState := 0;
          PActorStates(Slots)^[PairedActorIndex].KindSpecificValue := 0;
          Slots^[PairedActorIndex].PixelOffsetY := 0;
          Slots^[PairedActorIndex].UnusedSlotFlag := 1;
          Slots^[PairedActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[PairedActorIndex].Visible := 1;
          UpdateHelicopterSpritesAndOffsets(ActorIndex);
{$IFNDEF HD_WIN32}
          ActorIndex := 1500;
{$ENDIF}
          PrimaryActorTileStateMap^[Integer(Point.X), Integer(Point.Y)] := 1;
{$IFDEF HD_WIN32}
          Break;
{$ENDIF}
        end;
end;

{ ADDRESS: MAIN 0x00112c04 }
function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;
begin
  MAP.SpawnOriginPosition := OriginPosition;
  SpawnActorAtPosition({$IFDEF HD_WIN32}GFX.PackTile(SpawnX, SpawnY){$ELSE}MAP.PLongIntValue(@SpawnX)^{$ENDIF}, ActorKind);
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
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    with PSignedActorSlots(Slots)^[ActorIndex] do
      case Kind of
        17, 18, 19, 20, 21, 22:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            ClearActorTransitionTileLayers(ActorIndex);
            RemoveActorSlot(ActorIndex);
            RemoveFirstOriginLinkedActor := True;
            PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
            {$IFDEF HD_WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWater{$ENDIF};
          end;
        32, 33:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            RemoveActorSlot(ActorIndex);
            RemoveFirstOriginLinkedActor := True;
            PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
            {$IFDEF HD_WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWater{$ENDIF};
          end;
      end;
end;

{ ADDRESS: MAIN 0x00112d2a }
function RemoveOriginLinkedActors(OriginY, OriginX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  RemoveOriginLinkedActors := False;
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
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
            PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
            RemoveActorSlot(ActorIndex);
            RemoveOriginLinkedActors := True;
          end;
      end;
end;

{ ADDRESS: MAIN 0x00112df2 }
procedure RemoveActorSlot(ActorIndex: Word);
begin
  case Slots^[ActorIndex].Kind of
    7, 8, 9, MAP.HelicopterActorKind:
      begin
        Slots^[ActorIndex].Kind := 0;
        Slots^[ActorIndex + 100].Kind := 0;
      end;
    17, 18, 19, 20, 21, 22:
      begin
        if PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
          PActorStates(Slots)^[ActorIndex].OriginTileY] > 0 then
          Dec(PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
            PActorStates(Slots)^[ActorIndex].OriginTileY]);
        if PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
          PActorStates(Slots)^[ActorIndex].OriginTileY] = 0 then
          PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
            PActorStates(Slots)^[ActorIndex].OriginTileY] := 255;
        ClearActorTransitionTileLayers(ActorIndex);
      end;
    32, 33:
      begin
        if PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
          PActorStates(Slots)^[ActorIndex].OriginTileY] > 0 then
          Dec(PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
            PActorStates(Slots)^[ActorIndex].OriginTileY]);
        if PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
          PActorStates(Slots)^[ActorIndex].OriginTileY] = 0 then
          PrimaryActorTileStateMap^[PActorStates(Slots)^[ActorIndex].OriginTileX,
            PActorStates(Slots)^[ActorIndex].OriginTileY] := 255;
      end;
  else
    if (Slots^[ActorIndex].Kind <> 0) and (PSignedActorSlots(Slots)^[ActorIndex].TileX > 0) and
      (PSignedActorSlots(Slots)^[ActorIndex].TileX < MAP.LastMapTileIndex) and
      (PSignedActorSlots(Slots)^[ActorIndex].TileY > 0) and
      (PSignedActorSlots(Slots)^[ActorIndex].TileY < MAP.LastMapTileIndex) then
    begin
      PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
        PSignedActorSlots(Slots)^[ActorIndex].TileY] := 255;
      SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
        PSignedActorSlots(Slots)^[ActorIndex].TileY] := 255;
    end;
  end;
  Slots^[ActorIndex].Kind := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x00113083 }
procedure RecordActorSortEntry(ActorIndex: Word);
begin
  VisibleActorsPtr^[VisibleActorCount].ActorIndex := ActorIndex;
  VisibleActorsPtr^[VisibleActorCount].Key := MAP.SpriteBackgroundScratch.ScreenY;
end;

{ ADDRESS: MAIN 0x001130ba }
procedure ProjectActorToScreenCoords(var ScreenX, ScreenY: SmallInt; ActorIndex: Word);
begin
  case MapFacing of
    0:
      begin
        ProjectedTileColumn := ((Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) -
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedTileRow := (Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) +
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned);
        ProjectedPixelY := ProjectedTileRow shl 4;
        ProjectedPixelX := (ProjectedTileColumn shl 6) + ((ProjectedTileRow and 1) shl 5);
        ScreenX := Integer(Slots^[ActorIndex].PixelOffsetX) + Integer(ProjectedPixelX) - 32 +
          (Integer(ViewportParityBias) shl 5);
        ScreenY := Integer(Slots^[ActorIndex].PixelOffsetY) + Integer(ProjectedPixelY) - 25 - Integer(ElevationPixelOffset);
      end;
    2:
      begin
        ProjectedTileColumn := ((Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) -
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedTileRow := (Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) +
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned);
        ProjectedTileColumn := 10 - ProjectedTileColumn;
        ProjectedTileRow := 26 - ProjectedTileRow;
        ProjectedPixelY := ProjectedTileRow shl 4;
        ProjectedPixelX := (ProjectedTileColumn shl 6) - ((ProjectedTileRow and 1) shl 5);
        ScreenX := Integer(Slots^[ActorIndex].PixelOffsetX) + Integer(ProjectedPixelX) - 32 -
          (Integer(ViewportParityBias) shl 5);
        ScreenY := Integer(Slots^[ActorIndex].PixelOffsetY) + Integer(ProjectedPixelY) - 25 - Integer(ElevationPixelOffset);
      end;
    3:
      begin
        ProjectedTileColumn := ((Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) +
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedTileRow := (Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) -
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned);
        ProjectedTileColumn := 13 - ProjectedTileColumn;
        ProjectedPixelY := ProjectedTileRow shl 4;
        ProjectedPixelX := (ProjectedTileColumn shl 6) - ((ProjectedTileRow and 1) shl 5);
        ScreenX := Integer(Slots^[ActorIndex].PixelOffsetX) + Integer(ProjectedPixelX) - 32;
        ScreenY := Integer(Slots^[ActorIndex].PixelOffsetY) + Integer(ProjectedPixelY) - 25 -
          Integer(ElevationPixelOffset) + (Integer(ViewportParityBias) shl 4);
      end;
    1:
      begin
        ProjectedTileColumn := ((Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) +
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedTileRow := (Integer(Slots^[ActorIndex].TileX) - ViewportOriginXSigned) -
          (Integer(Slots^[ActorIndex].TileY) - ViewportOriginYSigned);
        ProjectedTileRow := 19 - ProjectedTileRow;
        ProjectedPixelY := ProjectedTileRow shl 4;
        ProjectedPixelX := (ProjectedTileColumn shl 6) + ((1 - (ProjectedTileRow and 1)) shl 5);
        ScreenX := Integer(Slots^[ActorIndex].PixelOffsetX) + Integer(ProjectedPixelX) - 32;
        ScreenY := Integer(Slots^[ActorIndex].PixelOffsetY) + Integer(ProjectedPixelY) - 25 -
          Integer(ElevationPixelOffset) + ((1 - Integer(ViewportParityBias)) shl 4);
      end;
  end;
{$IFDEF HD}
  Inc(ScreenX, HDColumnInset * 32);
  Inc(ScreenY, HDRowInset * 16);
{$ENDIF}
end;
{$F+}

{$IFDEF HD_WIN32}
{ The VCL may free a bitmap's DC once it has painted the bitmap, so handles kept across a repaint are stale. }
procedure RefreshMapCanvasHandles;
begin
  MAP.SharedBitmapSlots.BackgroundCanvasDC := Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap).Canvas.Handle;
  MAP.MainMapCanvasHandle := TImage(PAnimationMapWindowView(MAP.MainScreenFormPtr)^.MapImage).Canvas.Handle;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00113496 }
procedure SaveActorBackgroundForDrawing(ActorIndex: Word);
var
  UnusedFrameWords: array[0..1] of Word;
  TileX, TileY: Integer;
begin
  MAP.SharedBitmapSlots.BackgroundCanvasDC := Graphics.TBitmap(MAP.SharedBitmapSlots.SceneBackgroundBitmap).Canvas.Handle;
  MAP.MainMapCanvasHandle := TImage(PAnimationMapWindowView(MAP.MainScreenFormPtr)^.MapImage).Canvas.Handle;
  TileX := MAP.Slots^[ActorIndex].TileX;
  TileY := MAP.Slots^[ActorIndex].TileY;
  MAP.SpriteBackgroundScratch.ClipHeight :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedHeight;
  MAP.SpriteBackgroundScratch.ClipWidth :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedWidth;
  MAP.SpriteBackgroundScratch.ClipSourceX :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedSourceX;
  MAP.SpriteBackgroundScratch.ClipSourceY :=
    PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedSourceY;
  case MAP.Slots^[ActorIndex].Kind of
    26, 27, 28, 29, 30, 31, 38, 39, 40, 41, 46, 47, 48, 49, 50, 51, 52, 59, 60, 61, 62, 63, 64, 65, 66, 67,
      68, 69, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80:
      begin
        MAP.ProjectedSlopeKind := GetRotatedSlopeKind(TileX, TileY);
        MAP.ElevationPixelOffset := Integer(GFX.GetMaxCellHeight(TileX, TileY)) * 9;
      end;
  else
    MAP.ProjectedCornerHeight := GetViewCornerHeightOrZero(TileX, TileY);
    MAP.ProjectedSlopeKind := GetRotatedSlopeKind(TileX, TileY);
    MAP.ElevationPixelOffset := (Integer(MAP.ProjectedCornerHeight) - 1) * 9 +
      DATEN.TerrainSlopeHeights.Values[MAP.ProjectedSlopeKind];
    if ActorIndex = 0 then
      MAP.ElevationPixelOffset := (Integer(MAP.ProjectedCornerHeight) - 1) * 9;
  end;
  ProjectActorToScreenCoords(MAP.SpriteBackgroundScratch.ScreenX, MAP.SpriteBackgroundScratch.ScreenY, ActorIndex);
  MAP.Slots^[ActorIndex].UnusedSlotFlag := 0;
  MAP.Slots^[ActorIndex].ScreenLeft := MAP.SpriteBackgroundScratch.ScreenX;
  MAP.Slots^[ActorIndex].ScreenTop := MAP.SpriteBackgroundScratch.ScreenY;
  MAP.Slots^[ActorIndex].ScreenWidth := MAP.SpriteBackgroundScratch.ClipWidth;
  MAP.Slots^[ActorIndex].ScreenHeight := MAP.SpriteBackgroundScratch.ClipHeight;
  {$IFDEF HD}HDVIEW.MapSurfaceBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
    MAP.SharedBitmapSlots.BackgroundCanvasDC, MAP.SpriteBackgroundScratch.ScreenX,
    MAP.SpriteBackgroundScratch.ScreenY, MAP.SpriteBackgroundScratch.ClipWidth, MAP.SpriteBackgroundScratch.ClipHeight,
    MAP.MainMapCanvasHandle, MAP.SpriteBackgroundScratch.ScreenX, MAP.SpriteBackgroundScratch.ScreenY, SRCCOPY);
  if (MAP.Slots^[ActorIndex].Kind = 7) or
    (MAP.Slots^[ActorIndex].Kind = 8) or
    (MAP.Slots^[ActorIndex].Kind = 9) or
    (MAP.Slots^[ActorIndex].Kind = MAP.HelicopterActorKind) then
    MAP.SpriteBackgroundScratch.ScreenY := MAP.SpriteBackgroundScratch.ScreenY + 2000;
  if (MAP.Slots^[ActorIndex].Kind = 10) or
    (MAP.Slots^[ActorIndex].Kind = 11) or
    (MAP.Slots^[ActorIndex].Kind = 12) or
    (MAP.Slots^[ActorIndex].Kind = 47) then
    MAP.SpriteBackgroundScratch.ScreenY := MAP.SpriteBackgroundScratch.ScreenY + 1000;
  if Integer(ActorIndex) > LastReservedActorSlot then
    RecordActorSortEntry(ActorIndex);
end;

{$F-}
{ ADDRESS: MAIN 0x00113727 }
procedure SortVisibleActorSlots;
var
  SortPass, EntryIndex: SmallInt;
  SavedSortKey: SmallInt;
  SavedActorIndex: Word;
  UnusedFrameWord: Word;
begin
  for SortPass := 1 to VisibleActorCount - 1 do
    for EntryIndex := 1 to VisibleActorCount - 1 do
      if VisibleActorsPtr^[EntryIndex].Key > VisibleActorsPtr^[EntryIndex + 1].Key then
      begin
        SavedSortKey := VisibleActorsPtr^[EntryIndex].Key;
        SavedActorIndex := VisibleActorsPtr^[EntryIndex].ActorIndex;
        VisibleActorsPtr^[EntryIndex].Key := VisibleActorsPtr^[EntryIndex + 1].Key;
        VisibleActorsPtr^[EntryIndex].ActorIndex := VisibleActorsPtr^[EntryIndex + 1].ActorIndex;
        VisibleActorsPtr^[EntryIndex + 1].Key := SavedSortKey;
        VisibleActorsPtr^[EntryIndex + 1].ActorIndex := SavedActorIndex;
      end;
end;
{$F+}

const
  TileGridBytes = SizeOf(MAP.TTileByteGrid);

{ ADDRESS: MAIN 0x0011385d }
procedure CollectAndSortVisibleActors;
const
  FirstSortableActorSlot = LastReservedActorSlot + 1;
var
  ActorIndex: Word;
begin
  VisibleActorCount := 0;
  for ActorIndex := FirstSortableActorSlot to LastActorSlotIndex do
    if (Slots^[ActorIndex].Kind <> 0) and (Slots^[ActorIndex].Visible = 1) then
{$IFDEF MULTIPLAYER}
      if DARSTELL.IsMapTileVisible(PSignedActorSlots(Slots)^[ActorIndex].TileX,
        PSignedActorSlots(Slots)^[ActorIndex].TileY) then
{$ELSE}
      if IsPackedPositionVisible(PActorStates(Slots)^[ActorIndex].Position) = 1 then
{$ENDIF}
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
  UnusedFrameWord: Word;
begin
  if VisibleActorCount > 0 then
    for SortedIndex := 1 to VisibleActorCount do
      if Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].Visible <> 0 then
        DrawSceneSprite(VisibleActorsPtr^[SortedIndex].ActorIndex,
          Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].TileX,
          Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].TileY,
          Byte(Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].SkipOcclusionAndTileCleanup = 0), 5, 2, 1);
end;

{ ADDRESS: MAIN 0x00113a19 }
procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; DrawTerrainOcclusion: Byte;
  UnusedSpriteWord: Word; SpriteSourceMode, FirstOcclusionIndex: Byte);
type
  TOcclusionTileOffset = packed record TileX, TileY, GridX, GridY: SmallInt; end;
  TOcclusionTileView = packed record
    Prefix: array[0..417] of Byte;
    Offsets: array[0..3, 0..29] of TOcclusionTileOffset;
  end;
  TGroundSpriteView = packed record Prefix: array[0..5] of Byte; Sprites: DARSTELL.PGroundSpritePositions; end;
  TTerrainSpriteTables = packed record Road: DARSTELL.PRoadSpritePositions; River: DARSTELL.PRiverSpritePositions; end;
  TRenderPatterns = GFX.TAllocatedBuildingSpritePositions;
  PRenderPatterns = ^TRenderPatterns;
  TTileDrawParametersView = packed record
{$IFNDEF HD_WIN32}
    Prefix: array[0..1] of Byte;
{$ENDIF}
    SpriteBase: array[0..9] of Byte;
    Height, Width, SourceX, SourceY, MaskX, MaskY, HeightBias, OffsetX: SmallInt;
  end;
  TRenderHandles = array[0..17] of HDC;
var
  OcclusionIndex, UnusedFrameWord, SampleX, SampleY: Integer;
  SourceDC: HDC;
  ProjectedColumn: SmallInt absolute MAP.ProjectedTileColumn;
  ProjectedRow: SmallInt absolute MAP.ProjectedTileRow;
  Frame: Byte;
  Tiles: TOcclusionTileView absolute UBERMENU.Data3600;
  Draw: MAP.TSpriteRenderStateView absolute MAP.SpriteRenderScratchStorage;
  Ground: TGroundSpriteView absolute MAP.GraphicResourceStorage;
  Terrain: TTerrainSpriteTables absolute MAP.TerrainPositionPointerStorage;
  Patterns: PRenderPatterns absolute MAP.BuildingPositionPointerStorage;
  TileData: TTileDrawParametersView absolute DATEN.{$IFDEF HD_WIN32}TerrainSlopeTableOffsets{$ELSE}PadData1200_0000{$ENDIF};
  Handles: TRenderHandles absolute MAP.PalmAtlasDC;
begin
  SampleX := TileX;
  SampleY := TileY;
  GFX.CacheBitmapCanvasHandles;
{$IFDEF HD}
  DARSTELL.RefreshMapAtlasHandles;
{$ENDIF}
  MAP.MainMapCanvasHandle := TImage(PAnimationMapWindowView(MAP.MainScreenFormPtr)^.MapImage).Canvas.Handle;
  case DATEN.MapFacing of
    0:
      begin
        ProjectedColumn := ((TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedRow := (TileY - MAP.ViewportOriginYSigned) + (TileX - MAP.ViewportOriginXSigned);
      end;
    2:
      begin
        ProjectedColumn :=
          10 - (((TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500);
        ProjectedRow := 26 - ((TileY - MAP.ViewportOriginYSigned) + (TileX - MAP.ViewportOriginXSigned));
      end;
    3:
      begin
        ProjectedColumn := ((TileX - MAP.ViewportOriginXSigned) + (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedRow := (TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned);
        ProjectedColumn := 13 - ProjectedColumn;
      end;
    1:
      begin
        ProjectedColumn := ((TileX - MAP.ViewportOriginXSigned) + (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedRow := (TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned);
        ProjectedRow := 19 - ProjectedRow;
      end;
  end;
{$IFDEF HD}
  Inc(ProjectedColumn, HDColumnInset div 2);
  Inc(ProjectedRow, HDRowInset);
{$ENDIF}
  case Slots^[SpriteOrActorIndex].Kind of
    26, 27, 28, 29, 30, 31, 38, 39, 40, 41, 46, 47, 48, 49, 50, 51, 52, 59, 60, 61, 62, 63, 64, 65, 66, 67,
      68, 69, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80:
      begin
        MAP.ProjectedSlopeKind := GetRotatedSlopeKind(SampleX, SampleY);
        MAP.ElevationPixelOffset := GFX.GetMaxCellHeight(SampleX, SampleY) * 9;
      end;
  else
    MAP.ProjectedCornerHeight := GetViewCornerHeightOrZero(SampleX, SampleY);
    MAP.ProjectedSlopeKind := GetRotatedSlopeKind(SampleX, SampleY);
    MAP.ElevationPixelOffset := (MAP.ProjectedCornerHeight - 1) * 9 + DATEN.TerrainSlopeHeights.Values[MAP.ProjectedSlopeKind];
    if SpriteOrActorIndex = 0 then MAP.ElevationPixelOffset := (MAP.ProjectedCornerHeight - 1) * 9;
  end;
  Draw.ClipX := {$IFDEF HD}SmallInt{$ELSE}Integer{$ENDIF}(Slots^[SpriteOrActorIndex].ScreenLeft);
  Draw.ClipY := {$IFDEF HD}SmallInt{$ELSE}Integer{$ENDIF}(Slots^[SpriteOrActorIndex].ScreenTop);
  if Slots^[SpriteOrActorIndex].Kind <> 1 then
  begin
    case SpriteSourceMode of
      0:
        begin
          if SpriteOrActorIndex = 9 then
            SpriteOrActorIndex :=
              Integer(MAP.PGroundFrameEntries(MAP.GroundNumberTablePtr)^[TileData.SpriteBase[SpriteOrActorIndex] +
                  GetRotatedSlopeKind(TileX, TileY)].FirstSprite)
          else if DUMMY.ReadBoundedStructureTileKind(TileX, TileY) <> EmptyStructureTileKind then
            SpriteOrActorIndex :=
              Integer(MAP.PGroundFrameEntries(MAP.GroundNumberTablePtr)^[TileData.SpriteBase[SpriteOrActorIndex] +
                  GetRotatedSlopeKind(TileX, TileY)].FirstSprite) +
              DUMMY.ReadBoundedTileVisualVariant(TileX, TileY) div
              DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[DUMMY.ReadBoundedStructureTileKind(TileX,
                  TileY)].FramePeriod
          else
            SpriteOrActorIndex :=
              Integer(MAP.PGroundFrameEntries(MAP.GroundNumberTablePtr)^[TileData.SpriteBase[SpriteOrActorIndex] +
                  GetRotatedSlopeKind(TileX, TileY)].FirstSprite) +
              DUMMY.ReadBoundedTileVisualVariant(TileX, TileY);
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          Draw.ClipHeight := Ground.Sprites^[MAP.SpriteDescriptorIndex].Height;
          Draw.ClipWidth := Ground.Sprites^[MAP.SpriteDescriptorIndex].Width;
          Draw.ClipSourceX := Ground.Sprites^[MAP.SpriteDescriptorIndex].ImageX;
          Draw.ClipSourceY := Ground.Sprites^[MAP.SpriteDescriptorIndex].ImageY;
          Draw.ClipMaskX := Ground.Sprites^[MAP.SpriteDescriptorIndex].MaskX;
          Draw.ClipMaskY := Ground.Sprites^[MAP.SpriteDescriptorIndex].MaskY;
          SourceDC := MAP.GroundAtlasDC;
        end;
      1:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          Draw.ClipHeight := Terrain.Road^[MAP.SpriteDescriptorIndex].Height;
          Draw.ClipWidth := Terrain.Road^[MAP.SpriteDescriptorIndex].Width;
          Draw.ClipSourceX := Terrain.Road^[MAP.SpriteDescriptorIndex].ImageX;
          Draw.ClipSourceY := Terrain.Road^[MAP.SpriteDescriptorIndex].ImageY;
          Draw.ClipMaskX := Terrain.Road^[MAP.SpriteDescriptorIndex].MaskX;
          Draw.ClipMaskY := Terrain.Road^[MAP.SpriteDescriptorIndex].MaskY;
          SourceDC := MAP.GroundAtlasDC;
        end;
      2:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          Draw.ClipHeight :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].Height;
          Draw.ClipWidth :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].Width;
          Draw.ClipSourceX :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceX;
          Draw.ClipSourceY :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceY;
          Draw.ClipMaskX :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskX;
          Draw.ClipMaskY :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskY;
          Slots^[SpriteOrActorIndex].UnusedSlotFlag := 0;
          SourceDC := Handles[PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[
            Slots^[SpriteOrActorIndex].SpriteIndex].SheetIndex];
        end;
      3:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          Draw.ClipHeight := Terrain.River^[MAP.SpriteDescriptorIndex].Height;
          Draw.ClipWidth := Terrain.River^[MAP.SpriteDescriptorIndex].Width;
          Draw.ClipSourceX := Terrain.River^[MAP.SpriteDescriptorIndex].ImageX;
          Draw.ClipSourceY := Terrain.River^[MAP.SpriteDescriptorIndex].ImageY;
          Draw.ClipMaskX := Terrain.River^[MAP.SpriteDescriptorIndex].MaskX;
          Draw.ClipMaskY := Terrain.River^[MAP.SpriteDescriptorIndex].MaskY;
          SourceDC := MAP.GroundAtlasDC;
        end;
      4:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          Draw.ClipHeight :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].Height;
          Draw.ClipWidth :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].Width;
          Draw.ClipSourceX :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceX;
          Draw.ClipSourceY :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceY;
          Draw.ClipMaskX :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskX;
          Draw.ClipMaskY :=
            PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskY;
          SourceDC := Handles[PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[
            Slots^[SpriteOrActorIndex].SpriteIndex].SheetIndex];
        end;
    end;
    {$IFDEF HD}HDVIEW.MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
      MAP.MainMapCanvasHandle, Draw.ClipX, Draw.ClipY, Draw.ClipWidth, Draw.ClipHeight,
      SourceDC, Draw.ClipMaskX, Draw.ClipMaskY, SRCAND);
    {$IFDEF HD}HDVIEW.MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
      MAP.MainMapCanvasHandle, Draw.ClipX, Draw.ClipY, Draw.ClipWidth, Draw.ClipHeight,
      SourceDC, Draw.ClipSourceX, Draw.ClipSourceY, SRCINVERT);
    if DrawTerrainOcclusion = 1 then
    begin
      if Slots^[SpriteOrActorIndex].Kind <> 59 then
        for OcclusionIndex := 0 to 2 do
        begin
          SampleX := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileX + TileX;
          SampleY := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileY + TileY;
          if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and (SampleY < MAP.LastMapTileIndex) then
          begin
            Draw.Kind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
            if Draw.Kind < 254 then
            begin
              Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Draw.Kind)^,
                DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
              Draw.Pattern := DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].FirstObjectIndex +
                Frame mod DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].FramePeriod;
              if (DUMMY.ReadBoundedTerrainSlopeKind(SampleX, SampleY) <> FlatTerrainSlopeKind) and
                (Patterns^[Draw.Pattern].Behind = 1) then
              begin
                Draw.Height := GFX.GetMaxCellHeight(SampleX, SampleY);
                Draw.DrawHeight := TileData.Height;
                Draw.MaskX := TileData.MaskX;
                Draw.MaskY := TileData.MaskY;
                Draw.SourceX := TileData.SourceX;
                Draw.SourceY := TileData.SourceY;
                Draw.Width := TileData.Width;
                Draw.OffsetX := TileData.OffsetX;
                case DATEN.MapFacing of
                  0:
                    begin
                      Draw.Left :=
                        ProjectedColumn * 64 +
                        (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (ProjectedRow and 1)) * 32;
                      Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                      Draw.Left := Draw.Left + Draw.OffsetX + Integer(MAP.ViewportParityBias) * 32;
                    end;
                  2:
                    begin
                      Draw.Left :=
                        ProjectedColumn * 64 +
                        (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32;
                      Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                      Draw.Left := Draw.Left + Draw.OffsetX - Integer(MAP.ViewportParityBias) * 32;
                    end;
                  3:
                    begin
                      Draw.Left :=
                        ProjectedColumn * 64 +
                        (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32;
                      Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                      Draw.Left := Draw.Left + Draw.OffsetX;
                      Draw.BaseY := Integer(MAP.ViewportParityBias) * 16 + Draw.BaseY;
                    end;
                  1:
                    begin
                      Draw.Left :=
                        ProjectedColumn * 64 +
                        (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (1 - (ProjectedRow and 1))) * 32;
                      Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                      Draw.Left := Draw.Left + Draw.OffsetX;
                      Draw.BaseY := (1 - Integer(MAP.ViewportParityBias)) * 16 + Draw.BaseY;
                    end;
                end;
                Draw.Elevation := (Draw.Height - 1) * 9 + TileData.HeightBias;
                Draw.Top := Draw.BaseY - Draw.Elevation - 25;
                if (Draw.ClipHeight + Draw.ClipY > Draw.Top) and (Draw.ClipX + Draw.ClipWidth > Draw.Left) and
                  (Draw.Left + Draw.Width > Draw.ClipX) then
                begin
                  if Draw.Left > Draw.ClipX then
                    Draw.Width := Draw.ClipWidth - (Draw.Left - Draw.ClipX)
                  else if Draw.Left + Draw.Width < Draw.ClipX + Draw.ClipWidth then
                  begin
                    Draw.Width := Draw.Width + Draw.Left - Draw.ClipX;
                    Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                    Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                    Draw.Left := Draw.ClipX;
                  end
                  else
                  begin
                    Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                    Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                    Draw.Width := Draw.ClipWidth;
                    Draw.Left := Draw.ClipX;
                  end;
                  if Draw.Top > Draw.ClipY then
                    Draw.DrawHeight := Draw.ClipHeight - (Draw.Top - Draw.ClipY)
                  else
                  begin
                    Draw.DrawHeight := Draw.ClipHeight;
                    Draw.MaskY := Draw.MaskY + Draw.ClipY - Draw.Top;
                    Draw.SourceY := Draw.SourceY + Draw.ClipY - Draw.Top;
                    Draw.Top := Draw.ClipY;
                  end;
                  {$IFDEF HD}HDVIEW.MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
                    MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                    MAP.HouseAtlasDC, Draw.MaskX, Draw.MaskY, SRCAND);
                  {$IFDEF HD}HDVIEW.MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
                    MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                    MAP.HouseAtlasDC, Draw.SourceX, Draw.SourceY, SRCINVERT);
                end;
              end;
            end;
          end;
        end;
      for OcclusionIndex := FirstOcclusionIndex to 29 do
      begin
        SampleX := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileX + TileX;
        SampleY := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileY + TileY;
        if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and (SampleY < MAP.LastMapTileIndex) then
        begin
          Draw.Kind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
          if Draw.Kind < 254 then
          begin
            Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@Draw.Kind)^,
              DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
            Draw.Pattern := DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].FirstObjectIndex +
              Frame mod DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].FramePeriod;
            if (Patterns^[Draw.Pattern].Occlusion <> 1) and
              not ((Slots^[SpriteOrActorIndex].Kind >= 17) and (Slots^[SpriteOrActorIndex].Kind <= 22) and
                (Patterns^[Draw.Pattern].Occlusion = 2)) then
            begin
              Draw.Height := GFX.GetMaxCellHeight(SampleX, SampleY);
              Draw.Sheet := SmallInt(DARSTELL.PTileRenderDefinitions(TileRenderDefinitionsPtr)^[Draw.Kind].ObjectSheetIndex);
              Draw.DrawHeight := Patterns^[Draw.Pattern].Height;
              Draw.MaskX := Patterns^[Draw.Pattern].AndX;
              Draw.MaskY := Patterns^[Draw.Pattern].AndY;
              Draw.SourceX := Patterns^[Draw.Pattern].XorX;
              Draw.SourceY := Patterns^[Draw.Pattern].XorY;
              Draw.Width := Patterns^[Draw.Pattern].Width;
              Draw.OffsetX := Patterns^[Draw.Pattern].ShiftX;
              case DATEN.MapFacing of
                0:
                  begin
                    Draw.Left :=
                      ProjectedColumn * 64 +
                      (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (ProjectedRow and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX + Integer(MAP.ViewportParityBias) * 32;
                  end;
                2:
                  begin
                    Draw.Left :=
                      ProjectedColumn * 64 +
                      (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX - Integer(MAP.ViewportParityBias) * 32;
                  end;
                3:
                  begin
                    Draw.Left :=
                      ProjectedColumn * 64 +
                      (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX;
                    Draw.BaseY := Integer(MAP.ViewportParityBias) * 16 + Draw.BaseY;
                  end;
                1:
                  begin
                    Draw.Left :=
                      ProjectedColumn * 64 +
                      (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridX + (1 - (ProjectedRow and 1))) * 32;
                    Draw.BaseY := (Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].GridY + ProjectedRow) * 16;
                    Draw.Left := Draw.Left + Draw.OffsetX;
                    Draw.BaseY := (1 - Integer(MAP.ViewportParityBias)) * 16 + Draw.BaseY;
                  end;
              end;
              Draw.Elevation := (Draw.Height - 1) * 9 + Patterns^[Draw.Pattern].Lift;
              Draw.Top := Draw.BaseY - Draw.Elevation - 25;
              if (Draw.ClipHeight + Draw.ClipY > Draw.Top) and (Draw.ClipX + Draw.ClipWidth > Draw.Left) and
                (Draw.Left + Draw.Width > Draw.ClipX) then
              begin
                if Draw.Left > Draw.ClipX then
                begin
                  if Draw.Left + Draw.Width < Draw.ClipX + Draw.ClipWidth then
                  begin
                    { Already inside the clip. }
                  end
                  else
                    Draw.Width := Draw.ClipWidth - (Draw.Left - Draw.ClipX);
                end
                else if Draw.Left + Draw.Width < Draw.ClipX + Draw.ClipWidth then
                begin
                  Draw.Width := Draw.Width + Draw.Left - Draw.ClipX;
                  Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                  Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                  Draw.Left := Draw.ClipX;
                end
                else
                begin
                  Draw.MaskX := Draw.MaskX + Draw.ClipX - Draw.Left;
                  Draw.SourceX := Draw.SourceX + Draw.ClipX - Draw.Left;
                  Draw.Width := Draw.ClipWidth;
                  Draw.Left := Draw.ClipX;
                end;
                if Draw.Top > Draw.ClipY then
                begin
                  if Draw.Top + Draw.DrawHeight < Draw.ClipY + Draw.ClipHeight then
                  begin
                    { Already inside the clip. }
                  end
                  else
                    Draw.DrawHeight := Draw.ClipHeight - (Draw.Top - Draw.ClipY);
                end
                else if Draw.Top + Draw.DrawHeight < Draw.ClipY + Draw.ClipHeight then
                begin
                  Draw.DrawHeight := Draw.DrawHeight + Draw.Top - Draw.ClipY;
                  Draw.MaskY := Draw.MaskY + Draw.ClipY - Draw.Top;
                  Draw.SourceY := Draw.SourceY + Draw.ClipY - Draw.Top;
                  Draw.Top := Draw.ClipY;
                end
                else
                begin
                  Draw.DrawHeight := Draw.ClipHeight;
                  Draw.MaskY := Draw.MaskY + Draw.ClipY - Draw.Top;
                  Draw.SourceY := Draw.SourceY + Draw.ClipY - Draw.Top;
                  Draw.Top := Draw.ClipY;
                end;
                {$IFDEF HD}HDVIEW.MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
                  MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                  Handles[Draw.Sheet], Draw.MaskX, Draw.MaskY, SRCAND);
                {$IFDEF HD}HDVIEW.MapSpriteBlt{$ELSE}WinProcs.BitBlt{$ENDIF}(
                  MAP.MainMapCanvasHandle, Draw.Left, Draw.Top, Draw.Width, Draw.DrawHeight,
                  Handles[Draw.Sheet], Draw.SourceX, Draw.SourceY, SRCINVERT);
              end;
            end;
          end;
        end;
      end;
    end;
  end
  else
    GFX.DrawBitmapText(PAnimationMapWindowView(MAP.MainScreenFormPtr)^.MapImage, 1, Draw.ClipX, Draw.ClipY,
      100, 0, TextAlignLeft, GFX.FormatScaledInteger(PActorStates(Slots)^[SpriteOrActorIndex].KindSpecificValue) +
        ' ' + PString(MAP.SharedTextPointers.CurrencyTextPtr)^);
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
        if (PrimaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) or
          (SecondaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) then
          HasActorSpawnConflict := True;
      end
  else
    for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
      if (Slots^[ActorIndex].Kind = Kind) and (Slots^[ActorIndex].TileX = TileX) and (Slots^[ActorIndex].TileY = TileY) then
        HasActorSpawnConflict := True;
  end;
end;

{ ADDRESS: MAIN 0x00114b93 }
function HasAnyActorAtTile(TileY, TileX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  HasAnyActorAtTile := False;
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    if (Slots^[ActorIndex].Kind <> 0) and (Slots^[ActorIndex].TileX = TileX) and (Slots^[ActorIndex].TileY = TileY) then
      HasAnyActorAtTile := True;
end;

{ ADDRESS: MAIN 0x00114bfa }
function GetRotatedSlopeKind(TileX, TileY: Word): Byte;
type
  TRotatedSlopeKindRows = array[0..0, 0..18] of Byte;
  PRotatedSlopeKindRows = ^TRotatedSlopeKindRows;
begin
  GetRotatedSlopeKind :=
    PRotatedSlopeKindRows(SlopeRotationTablePtr)^[MapFacing, DUMMY.ReadBoundedTerrainSlopeKind(TileX, TileY)];
end;

{ ADDRESS: MAIN 0x00114c27 }
function GetViewCornerHeightOrZero(TileX, TileY: Word): Byte;
begin
  if GFX.IsValidMapPoint(Integer(TileX), Integer(TileY)) then
    GetViewCornerHeightOrZero := DARSTELL.GetViewCornerHeight(Integer(TileX), Integer(TileY))
  else
    GetViewCornerHeightOrZero := 0;
end;

{ ADDRESS: MAIN 0x00114c55 }
procedure UpdateRoadTrafficSpriteOffsets(ActorIndex: Word);
var
  TerrainKind: Integer;
begin
  Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
      ActorFrameTable^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] +
    155 + (Integer(Slots^[ActorIndex].Kind) - 17) * 8;
  ActorSpriteHalfWidth :=
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  MAP.SpriteHalfHeight :=
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Height div 2;
  Slots^[ActorIndex].PixelOffsetX :=
    Integer(ActorFrameTable^[Maps.FacingFrameRows[DATEN.MapFacing, PActorStates(Slots)^[ActorIndex].KindSpecificState],
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].PixelOffsetX) - Integer(ActorSpriteHalfWidth);
  Slots^[ActorIndex].PixelOffsetY :=
    Integer(ActorFrameTable^[Maps.FacingFrameRows[DATEN.MapFacing, PActorStates(Slots)^[ActorIndex].KindSpecificState],
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].PixelOffsetY) - MAP.SpriteHalfHeight;
  TerrainKind := ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
    PSignedActorSlots(Slots)^[ActorIndex].TileY);
  if (TerrainKind = 96) or (TerrainKind = 97) or (TerrainKind = 99) or (TerrainKind = 100) then
    Slots^[ActorIndex].PixelOffsetY := Slots^[ActorIndex].PixelOffsetY - 9;
end;

{ ADDRESS: MAIN 0x00114e18 }
function MatchesActorStepTerrain(Direction: Byte; ActorIndex: Word): Boolean;
begin
  if (DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) < MAP.FirstRoadTerrainKind) or
    ((DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) > MAP.LastRiverBridgeTerrainKind) and
      (DUMMY.ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) <> 11) and
      (DUMMY.ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) <> 52)) then
    MatchesActorStepTerrain := False
  else
    MatchesActorStepTerrain := True;
end;

{ ADDRESS: MAIN 0x00114f4f }
function NextTileMatchesAnyLayerState(Direction, ActorIndex: Word;
  State1, State2, State3, State4, State5, State6: Byte): Boolean;
begin
  NextTileMatchesAnyLayerState := False;
  if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
    PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
  begin
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State1 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State2 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State3 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State4 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State5 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State6 then
      NextTileMatchesAnyLayerState := True;
  end;
  if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
    PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
  begin
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State1 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State2 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State3 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State4 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State5 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
      PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = State6 then
      NextTileMatchesAnyLayerState := True;
  end;
end;

{ ADDRESS: MAIN 0x00115386 }
function IsNextActorStepBlocked(Direction, ActorIndex: Word): Boolean;
var
  UnusedFrameWord: Word;
begin
  IsNextActorStepBlocked := False;
  if (PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] <> 255) or
    (SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
        PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] <> 255) then
    case PActorStates(Slots)^[ActorIndex].KindSpecificState of
      0, 9, 10, 12, 16, 22:
        if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 18) or
          (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 33) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 6, 17, 23) then IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 13, 17, 23) then
          IsNextActorStepBlocked := True;
      1, 5, 6, 13, 17, 23:
        if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 20) or
          (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 35) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 10, 16, 22) then IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 12, 16, 22) then
          IsNextActorStepBlocked := True;
      2, 4, 11, 14, 19, 21:
        if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 19) or
          (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 34) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 8, 18, 20) then IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 15, 18, 20) then
          IsNextActorStepBlocked := True;
      3, 7, 8, 15, 18, 20:
        if (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 17) or
          (ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) = 32) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 4, 19, 21) then IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 14, 19, 21) then
          IsNextActorStepBlocked := True;
    end;
end;

{ ADDRESS: MAIN 0x0011571e }
procedure ClearActorTileLayers(ActorIndex: Word);
begin
  { kept: the two conditional clears are overwritten below; dropping them changes the generated code. }
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
    PActorStates(Slots)^[ActorIndex].KindSpecificState then
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
    PActorStates(Slots)^[ActorIndex].KindSpecificState then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
end;

{ ADDRESS: MAIN 0x00115841 }
procedure ClearActorTransitionTileLayers(ActorIndex: Word);
begin
  { kept: in each arm the two conditional clears are overwritten; dropping them changes the generated code. }
  case ActorFrameTable^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
    Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].StepAction of
    10:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
      end;
    11:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
      end;
    12:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
      end;
    13:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] =
          PActorStates(Slots)^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
      end;
  else
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
      PActorStates(Slots)^[ActorIndex].KindSpecificState then
      PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
      PActorStates(Slots)^[ActorIndex].KindSpecificState then
      SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  end;
end;

{ ADDRESS: MAIN 0x00115e73 }
procedure PlaceActorStateInTileLayer(ActorIndex: Word);
begin
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState then
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := Slots^[ActorIndex].LayerValue
  else if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := Slots^[ActorIndex].LayerValue;
end;

{ ADDRESS: MAIN 0x00115f3e }
procedure ReserveNextActorTileState(ActorIndex, Direction: Word);
var
  UnusedFrameWord: Word;
begin
  if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
    PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
    case Direction of
      0:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveX;
      1:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeX;
      2:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeY;
      3:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveY;
    end
  else if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
    PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] = 255 then
    case Direction of
      0:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveX;
      1:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeX;
      2:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeY;
      3:
        if DUMMY.ReadBoundedTerrainBaseKind(PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
          PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
              PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                PSignedActorSlots(Slots)^[ActorIndex].TileX + ControlData.Deltas[Direction].X,
                PSignedActorSlots(Slots)^[ActorIndex].TileY + ControlData.Deltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveY;
    end;
  PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
    PSignedActorSlots(Slots)^[ActorIndex].TileY] := EmptyActorTileState;
  SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
    PSignedActorSlots(Slots)^[ActorIndex].TileY] := EmptyActorTileState;
  { kept: both layers hold 255 here, so this test only rewrites 255; dropping it changes the generated code. }
  if PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX, PSignedActorSlots(Slots)^[ActorIndex].TileY] =
    PActorStates(Slots)^[ActorIndex].KindSpecificState then
    PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
      PSignedActorSlots(Slots)^[ActorIndex].TileY] := EmptyActorTileState
  else if SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
      PSignedActorSlots(Slots)^[ActorIndex].TileY] =
    PActorStates(Slots)^[ActorIndex].KindSpecificState then
    SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[ActorIndex].TileX,
      PSignedActorSlots(Slots)^[ActorIndex].TileY] := EmptyActorTileState;
end;

{ ADDRESS: MAIN 0x00116769 }
procedure UpdateActorMotionForTerrain(ActorIndex, MotionState, Direction: Word);
begin
  if MatchesActorStepTerrain(Direction, ActorIndex) = False then
    case MotionState of
      5, 7, 9, 11:
        if Random(100) < 60 then
        begin
          ClearActorTileLayers(ActorIndex);
          PActorStates(Slots)^[ActorIndex].KindSpecificState := MotionState;
          PlaceActorStateInTileLayer(ActorIndex);
        end;
    else
      ClearActorTileLayers(ActorIndex);
      PActorStates(Slots)^[ActorIndex].KindSpecificState := MotionState;
      PlaceActorStateInTileLayer(ActorIndex);
    end
  else if ((PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState) and
      (SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
        PActorStates(Slots)^[ActorIndex].KindSpecificState)) or
    ((SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState) and
      (PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
        PActorStates(Slots)^[ActorIndex].KindSpecificState)) then
    if Random(100) < 50 then
    begin
      ClearActorTileLayers(ActorIndex);
      PActorStates(Slots)^[ActorIndex].KindSpecificState := MotionState;
      PlaceActorStateInTileLayer(ActorIndex);
    end;
end;

{ ADDRESS: MAIN 0x001168f1 }
procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);
begin
{$IFDEF MULTIPLAYER}
  if LANSOUND.HeardHere then
{$ENDIF}
  if Random(100) = 1 then
    RemoveActorSlot(ActorIndex);
  case Slots^[ActorIndex].Kind of
    21, 22:
      case Random(3) of
        0: PlaySoundEffect(SoundChikli);
        1: PlaySoundEffect(SoundBicycle);
        2: PlaySoundEffect(SoundEffect2Alias);
      end;
    17: PlaySoundEffect(SoundHorn3);
    18: PlaySoundEffect(SoundEffect3Alias);
    19, 20: PlaySoundEffect(SoundHorn);
  end;
end;

{ ADDRESS: MAIN 0x00116975 }
procedure ClearTileActorsAndSpawnDemolition(TileY, TileX: Integer);
var
  SlotIndex: Word;
  Origin: GFX.TMapPoint;
  CellY, CellX: Integer;
  OffsetX, OffsetY: Integer;
{$IFNDEF HD_WIN32}
  PackedTile: LongInt absolute TileX;
  PackedCell: LongInt absolute CellX;
{$ENDIF}
  FootprintKind: Word absolute PreviewKindStorage;
begin
  for SlotIndex := LastReservedActorSlot + 1 to LastActorSlotIndex do
    if (PSignedActorSlots(Slots)^[SlotIndex].TileX = TileX) and
      (PSignedActorSlots(Slots)^[SlotIndex].TileY = TileY) then
      RemoveActorSlot(SlotIndex);
  if (ReadBoundedStructureTileKind(TileX, TileY) < EmptyStructureTileKind) and
    (ReadBoundedStructureTileKind(TileX, TileY) <> PalmTreeTileKind) then
  begin
    GFX.NormalizeMapPoint({$IFDEF HD_WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Origin);
    FootprintKind := ReadBoundedStructureTileKind(Origin.X, Origin.Y);
    for OffsetX := 0 to GFX.PFootprintViews(TileRenderDefinitionsPtr)^[FootprintKind].Width - 1 do
      for OffsetY := 0 to GFX.PFootprintViews(TileRenderDefinitionsPtr)^[FootprintKind].Height - 1 do
      begin
        CellX := Integer(Origin.X) + OffsetX;
        CellY := Integer(Origin.Y) + OffsetY;
        SpawnActorAtPosition({$IFDEF HD_WIN32}GFX.PackTile(CellX, CellY){$ELSE}PackedCell{$ENDIF},
          MAP.DemolitionActorKind);
        PrimaryActorTileStateMap^[CellX, CellY] := EmptyActorTileState;
        SecondaryActorTileStateMap^[CellX, CellY] := EmptyActorTileState;
        for SlotIndex := LastReservedActorSlot + 1 to LastActorSlotIndex do
          if (PSignedActorSlots(Slots)^[SlotIndex].TileX = Integer(Origin.X) + OffsetX) and
            (PSignedActorSlots(Slots)^[SlotIndex].TileY = Integer(Origin.Y) + OffsetY) then
            case Slots^[SlotIndex].Kind of
              { kept: this label order is the native compare order; sorting the labels changes the generated code. }
              7, 10, 8, 11, 9, 12:
                if Slots^[SlotIndex].SkipOcclusionAndTileCleanup = 0 then
                begin
                  Slots^[SlotIndex].Kind := 0;
                  PrimaryActorTileStateMap^[PSignedActorSlots(Slots)^[SlotIndex].TileX,
                    PSignedActorSlots(Slots)^[SlotIndex].TileY] := 255;
                  SecondaryActorTileStateMap^[PSignedActorSlots(Slots)^[SlotIndex].TileX,
                    PSignedActorSlots(Slots)^[SlotIndex].TileY] := 255;
                end;
              { kept: this label order is the native compare order; sorting the labels changes the generated code. }
              MAP.ExplosionActorKind, MAP.DemolitionActorKind, 1: ;
            else
              Slots^[SlotIndex].Kind := 0;
            end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00116bac }
procedure RemoveConstructionSiteActorsInFootprint(TileY, TileX: SmallInt; TileKind: Byte);
var
  SlotIndex: Word;
begin
  for SlotIndex := ActorSlotHighWaterStart to 1400 do
    if (PSignedActorSlots(Slots)^[SlotIndex].TileX >= TileX) and
      (PSignedActorSlots(Slots)^[SlotIndex].TileX <
        GFX.PFootprintViews(TileRenderDefinitionsPtr)^[TileKind].Width + TileX) and
      (PSignedActorSlots(Slots)^[SlotIndex].TileY >= TileY) and
      (PSignedActorSlots(Slots)^[SlotIndex].TileY <
        GFX.PFootprintViews(TileRenderDefinitionsPtr)^[TileKind].Height + TileY) and
      (Slots^[SlotIndex].Kind = MAP.ConstructionSiteActorKind) then
      RemoveActorSlot(SlotIndex);
end;

{ ADDRESS: MAIN 0x00116c5a }
procedure ClearToolPreviewActorSlots(UnusedFirst, UnusedSecond: Word);
var
  SlotIndex: Word;
  PreviewKind: Word absolute PreviewKindStorage;
begin
  for SlotIndex := 0 to LastReservedActorSlot do
    Slots^[SlotIndex].Kind := 0;
  ToolPreviewState.ActorCount := 0;
  PreviewKind := 0;
end;

{ ADDRESS: MAIN 0x00116c8b }
procedure ClearToolPreviewActors;
var
  SlotIndex: Word;
  PreviewKind: Word absolute PreviewKindStorage;
begin
  for SlotIndex := 0 to LastReservedActorSlot do
    Slots^[SlotIndex].Kind := 0;
  ToolPreviewState.ActorCount := 0;
  PreviewKind := 0;
end;

{ ADDRESS: MAIN 0x00116cba }
procedure UpdateHarborActorSpriteOffsets(ActorIndex: Word);
begin
  case Slots^[ActorIndex].Kind of
    34:
      Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
        PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
          Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 307;
    35:
      Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
        PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
          Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 307 + 8;
    36:
      Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
        PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
          Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 307 + 16;
  end;
  ActorSpriteHalfWidth :=
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  MAP.SpriteHalfHeight :=
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Height div 2;
  Slots^[ActorIndex].PixelOffsetX :=
    PAnimationFrames(CompactActorFrameTablePtr)^[Maps.SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  Slots^[ActorIndex].PixelOffsetY :=
    PAnimationFrames(CompactActorFrameTablePtr)^[Maps.SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Y - MAP.SpriteHalfHeight;
end;

{ ADDRESS: MAIN 0x00116ee7 }
procedure UpdateSurfChampionshipSpriteOffsets(ActorIndex: Word);
begin
  case Slots^[ActorIndex].Kind of
    32:
      Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
        PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
          Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 291;
    33:
      Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
        PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
          Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 291 + 8;
  end;
  Slots^[ActorIndex].PixelOffsetX :=
    PAnimationFrames(CompactActorFrameTablePtr)^[Maps.SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].X -
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  Slots^[ActorIndex].PixelOffsetY :=
    PAnimationFrames(CompactActorFrameTablePtr)^[Maps.SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Y -
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Height div 2;
end;

{$F-}
{ ADDRESS: MAIN 0x001170ab }
procedure UpdatePlaneAndShadowSprites(ActorIndex: Word);
begin
  case Slots^[ActorIndex].KindSpecificSelector of
    27:
      case Slots^[ActorIndex].Kind of
        7:
          begin
            Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 107;
            Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 131;
          end;
        8:
          begin
            Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 107 + 8;
            Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 131 + 8;
          end;
        9:
          begin
            Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 107 + 16;
            Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[10, 0].Direction] + 131 + 16;
          end;
      end;
    35:
      case Slots^[ActorIndex].Kind of
        7:
          begin
            Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 107;
            Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 131;
          end;
        8:
          begin
            Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 107 + 8;
            Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 131 + 8;
          end;
        9:
          begin
            Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 107 + 16;
            Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
              PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[13, 0].Direction] + 131 + 16;
          end;
      end;
  else
    case Slots^[ActorIndex].Kind of
      7:
        begin
          Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
            PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
              Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 107;
          Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
            PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
              Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 131;
        end;
      8:
        begin
          Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
            PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
              Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 107 + 8;
          Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
            PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
              Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 131 + 8;
        end;
      9:
        begin
          Slots^[ActorIndex].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
            PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
              Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 107 + 16;
          Slots^[ActorIndex + 100].SpriteIndex := Maps.SpriteOffsets[DATEN.MapFacing,
            PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[PActorStates(Slots)^[ActorIndex].KindSpecificState,
              Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 131 + 16;
        end;
    end;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x001175de }
procedure UpdateHelicopterSpritesAndOffsets(ActorIndex: Word);
begin
  Slots^[ActorIndex].SpriteIndex :=
    Maps.SpriteOffsets[DATEN.MapFacing, PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] +
    408 + ((PActorStates(Slots)^[ActorIndex].KindSpecificValue +
        LongInt(Integer(PActorStates(Slots)^[ActorIndex].KindSpecificTailWord))) and 1) * 8;
  ActorSpriteHalfWidth :=
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  MAP.SpriteHalfHeight :=
    PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[Slots^[ActorIndex].SpriteIndex].Height div 2;
  Slots^[ActorIndex].PixelOffsetX :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
      Maps.MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  { kept: both arms store the same PixelOffsetY, but merging them changes the generated code. }
  if PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord = 1 then
    Slots^[ActorIndex].PixelOffsetY :=
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
        Maps.MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Y -
      Integer(PActorStates(Slots)^[ActorIndex].KindSpecificTailWord) - 5 +
      Integer(GFX.GetMaxCellHeight(PSignedActorSlots(Slots)^[ActorIndex].TileX,
          PSignedActorSlots(Slots)^[ActorIndex].TileY)) - MAP.SpriteHalfHeight
  else
    Slots^[ActorIndex].PixelOffsetY :=
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
        Maps.MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Y -
      Integer(PActorStates(Slots)^[ActorIndex].KindSpecificTailWord) - 5 +
      Integer(GFX.GetMaxCellHeight(PSignedActorSlots(Slots)^[ActorIndex].TileX,
          PSignedActorSlots(Slots)^[ActorIndex].TileY)) - MAP.SpriteHalfHeight;
  Slots^[ActorIndex + 100].SpriteIndex :=
    Maps.SpriteOffsets[DATEN.MapFacing, PAnimationFrames(CompactActorFrameTablePtr)^[Slots^[ActorIndex].KindSpecificSelector,
        Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Direction] + 408 + 16;
  Slots^[ActorIndex + 100].PixelOffsetX :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
      Maps.MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  Slots^[ActorIndex + 100].PixelOffsetY :=
    PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
      Maps.MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(PActorStates(Slots)^[ActorIndex].KindSpecificValue)].Y - MAP.SpriteHalfHeight + 5;
end;

{$F-}
{ ADDRESS: MAIN 0x00117a14 }
procedure RefreshActorsForViewRotation;
var
  ActorIndex: Word;
  Origin: GFX.TMapPoint;
  RotatedY, RotatedX: Integer;
begin
  for ActorIndex := 0 to LastActorSlotIndex do
    case Slots^[ActorIndex].Kind of
      26, 27, 40, 49, 59, 63, 68, 69, 71, 72, 73, 74, 75, 76:
        begin
          GFX.NormalizeMapPoint(PActorStates(Slots)^[ActorIndex].Position, Origin);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
          PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
        end;
      28, 29, 30, 31, 50, 52, 60, 61, 64, 77, 78, 79, 80:
        begin
          GFX.NormalizeMapPoint(PActorStates(Slots)^[ActorIndex].Position, Origin);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
          PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
        end;
      62:
        begin
          GFX.NormalizeMapPoint(PActorStates(Slots)^[ActorIndex].Position, Origin);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := Maps.FacingOffsets[DATEN.MapFacing, 2].X + Integer(Origin.X);
          PSignedActorSlots(Slots)^[ActorIndex].TileY := Maps.FacingOffsets[DATEN.MapFacing, 2].Y + Integer(Origin.Y);
        end;
      42, 70:
        Slots^[ActorIndex].SpriteIndex := GetRotatedSlopeKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
          PSignedActorSlots(Slots)^[ActorIndex].TileY) + 380;
      17, 18, 19, 20, 21, 22: UpdateRoadTrafficSpriteOffsets(ActorIndex);
      32, 33: UpdateSurfChampionshipSpriteOffsets(ActorIndex);
      34, 35, 36: UpdateHarborActorSpriteOffsets(ActorIndex);
      7, 8, 9: UpdatePlaneAndShadowSprites(ActorIndex);
      MAP.HelicopterActorKind: UpdateHelicopterSpritesAndOffsets(ActorIndex);
      53:
        begin
          OBJEKT.UpdateActorNegativeYOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            Maps.FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
        end;
      54:
        begin
          OBJEKT.UpdateActorNegativeXOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            Maps.FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
        end;
      55:
        begin
          OBJEKT.UpdateActorTwoStepNegativeYOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            Maps.FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
        end;
      56:
        begin
          OBJEKT.UpdateActorTwoStepNegativeXOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            Maps.FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
        end;
      57:
        Slots^[ActorIndex].SpriteIndex :=
          Maps.FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
          Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
      58:
        Slots^[ActorIndex].SpriteIndex :=
          Maps.FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
          Integer(PActorStates(Slots)^[ActorIndex].KindSpecificState);
      51:
        begin
          GFX.NormalizeMapPoint(PActorStates(Slots)^[ActorIndex].Position, Origin);
          RotatedX := Maps.StructureOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].X + Integer(Origin.X);
          RotatedY := Maps.StructureOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].Y + Integer(Origin.Y);
          PSignedActorSlots(Slots)^[ActorIndex].TileX := RotatedX;
          PSignedActorSlots(Slots)^[ActorIndex].TileY := RotatedY;
        end;
      65:
        begin
          GFX.NormalizeMapPoint(PActorStates(Slots)^[ActorIndex].Position, Origin);
          RotatedX := MissHolidayActorOffsets.Offsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].X + Integer(Origin.X);
          RotatedY := MissHolidayActorOffsets.Offsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(PSignedActorSlots(Slots)^[ActorIndex].TileX,
              PSignedActorSlots(Slots)^[ActorIndex].TileY)].Y + Integer(Origin.Y);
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
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    case Slots^[ActorIndex].Kind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      6, 42, 70, 1, MAP.ExplosionActorKind, MAP.DemolitionActorKind, 43, 44, 45: ;
    else
      Slots^[ActorIndex].Visible := 0;
    end;
end;

{ ADDRESS: MAIN 0x00117f4a }
procedure ShowFilteredActorKinds;
var
  ActorIndex: Integer;
begin
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    case Slots^[ActorIndex].Kind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      6, 42, 70, 1, MAP.ExplosionActorKind, MAP.DemolitionActorKind, 43, 44, 45: ;
    else
      Slots^[ActorIndex].Visible := 1;
    end;
end;

{ ADDRESS: MAIN 0x00117fb1 }
procedure RenderAnimationFrame;
begin
{$IFDEF MULTIPLAYER}
  if LanGuest then LANWORLD.RefreshWorldActors else
{$ENDIF}
    RefreshActorsForViewRotation;
  if DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0 then
  begin
    if ActorFrameEnabled = 1 then
    begin
{$IFDEF MULTIPLAYER}
      if not LanGuest then
{$ENDIF}
        SpawnWorldAndViewportActors;
{$IFDEF HD}{$IFDEF HD_WIN32}
      { A picture here would show the figures ahead of their glide. }
      if FRAMES.ShowsNextFrame then
      begin
        DARSTELL.MapRedrawn := True;
        Exit;
      end;
{$ENDIF}{$ENDIF}
      CollectAndSortVisibleActors;
      if ((SmallInt(ActiveMapToolMode) <= MapToolSabotage) and (SmallInt(ActiveMapToolMode) >= MapToolDemolish)) or
        (ActiveMapToolMode = MapToolRaiseTerrain) or (ActiveMapToolMode = MapToolLowerTerrain) then
        UpdateMapToolPreview;
      RenderSortedVisibleActors;
      if ((SmallInt(ActiveMapToolMode) <= MapToolSabotage) and (SmallInt(ActiveMapToolMode) >= MapToolDemolish)) or
        (ActiveMapToolMode = MapToolRaiseTerrain) or (ActiveMapToolMode = MapToolLowerTerrain) then
        RenderMapToolPreview;
      TImage(PAnimationMapWindowView(MainScreenFormPtr)^.MapImage).Refresh;
      if ((SmallInt(ActiveMapToolMode) <= MapToolSabotage) and (SmallInt(ActiveMapToolMode) >= MapToolDemolish)) or
        (ActiveMapToolMode = MapToolRaiseTerrain) or (ActiveMapToolMode = MapToolLowerTerrain) then
        RestoreObjectBackgroundRects;
      RestoreSortedObjectBackgroundRects;
{$IFDEF HD}{$IFDEF HD_WIN32}
      DARSTELL.MapRedrawn := True;
{$ENDIF}{$ENDIF}
    end;
  end
  else
    TImage(PAnimationMapWindowView(MainScreenFormPtr)^.MapImage).Refresh;
end;

{$F-}
{ ADDRESS: MAIN 0x001180a7 }
procedure LoadAnimationDataTables;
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
begin
  {$I-}
  Assign(AnimationFile, MAP.GameDataDirectory + 'animdat1.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to LastSpriteIndex do
  begin
    if not Eof(AnimationFile) then
      ReadLn(AnimationFile, DataLine)
    else
      Halt(0);
    for SpriteWordIndex := 0 to SpriteWordCount - 1 do
    begin
      PAnimationSpriteMetricsTable(ActorSpriteMetricsTablePtr)^[RowIndex].Values[SpriteWordIndex] :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  end;
  Close(AnimationFile);
  for RowIndex := 0 to 39 do
    for EntryIndex := 0 to 46 do
      for FrameByteIndex := 0 to 3 do
        ActorFrameTable^[RowIndex, EntryIndex].Values[FrameByteIndex] := 0;
  Assign(AnimationFile, MAP.GameDataDirectory + 'animdat2.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 39 do
  begin
    EntryIndex := 0;
    repeat
      if not Eof(AnimationFile) then
        ReadLn(AnimationFile, DataLine)
      else
        Halt(0);
      for FrameByteIndex := 0 to 3 do
      begin
        ActorFrameTable^[RowIndex, EntryIndex].Values[FrameByteIndex] := StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
        Delete(DataLine, 1, AnimationFieldWidth);
      end;
      Inc(EntryIndex);
    until ActorFrameTable^[RowIndex, EntryIndex - 1].StepAction = EndOfFrameSequence;
  end;
  Close(AnimationFile);
  Assign(AnimationFile, MAP.GameDataDirectory + 'neintrag.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 100 do
  begin
    if not Eof(AnimationFile) then
      ReadLn(AnimationFile, DataLine)
    else
      Halt(0);
    for EntryIndex := 0 to 3 do
    begin
      MAP.TerrainTransitionsPtr^[RowIndex].Values[EntryIndex] := StrToInt(Copy(DataLine, 1, TransitionFieldWidth));
      Delete(DataLine, 1, TransitionFieldWidth);
    end;
  end;
  Close(AnimationFile);
  Assign(AnimationFile, MAP.GameDataDirectory + 'animdat3.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 15 do
    for EntryIndex := 0 to CoordinateFrameRanges.Ranges[RowIndex].LastFrame do
    begin
      if not Eof(AnimationFile) then
        ReadLn(AnimationFile, DataLine)
      else
        Halt(0);
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[RowIndex, EntryIndex].X :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[RowIndex, EntryIndex].Y :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[RowIndex, EntryIndex].Direction :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  Close(AnimationFile);
  Assign(AnimationFile, MAP.GameDataDirectory + 'animdat4.dat');
  Reset(AnimationFile);
  for RowIndex := 0 to 7 do
    for EntryIndex := 0 to 15 do
    begin
      if not Eof(AnimationFile) then
        ReadLn(AnimationFile, DataLine)
      else
        Halt(0);
      PAnimationFrames(CompactActorFrameTablePtr)^[RowIndex, EntryIndex].X :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PAnimationFrames(CompactActorFrameTablePtr)^[RowIndex, EntryIndex].Y :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      PAnimationFrames(CompactActorFrameTablePtr)^[RowIndex, EntryIndex].Direction :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  Close(AnimationFile);
  {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x0011868c }
procedure InitializeAnimationSubsystem;
const
  ActorSlotSizeCheck = 1 div Ord(SizeOf(MAP.TActorRuntimeStateView) = 40);
  SharedSlotSizeCheck = 1 div Ord(SizeOf(MAP.TObjectSlotView) = 40);
  SignedSlotSizeCheck = 1 div Ord(SizeOf(TSignedActorSlotView) = 40);
var
  Index, GridRow: Integer;
begin
  GetMem(VisibleActorsPtr, SizeOf(MAP.TActorSortEntries));
  GetMem(Slots, SizeOf(MAP.TActorStates));
  GetMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));
  GetMem(ActorFrameTable, SizeOf(MAP.TByteAnimationFrameTable));
  GetMem(PrimaryActorTileStateMap, TileGridBytes);
  GetMem(SecondaryActorTileStateMap, TileGridBytes);
  GetMem(MAP.TerrainTransitionsPtr, SizeOf(MAP.TTerrainTransitions));
  GetMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));
  GetMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));
  for Index := 0 to MAP.LastMapTileIndex do
    for GridRow := 0 to MAP.LastMapTileIndex do
    begin
      PrimaryActorTileStateMap^[Index, GridRow] := EmptyActorTileState;
      SecondaryActorTileStateMap^[Index, GridRow] := EmptyActorTileState;
    end;
  for Index := 1 to LastActorSlotIndex do
  begin
    Slots^[Index].TileX := 0;
    Slots^[Index].TileY := 0;
    Slots^[Index].PixelOffsetX := 0;
    Slots^[Index].PixelOffsetY := 0;
    Slots^[Index].KindSpecificSelector := 0;
    Slots^[Index].SpriteIndex := 0;
    Slots^[Index].ScreenLeft := 0;
    Slots^[Index].ScreenTop := 0;
    Slots^[Index].ScreenWidth := 0;
    Slots^[Index].ScreenHeight := 0;
    Slots^[Index].Visible := 0;
    Slots^[Index].Kind := 0;
    PActorStates(Slots)^[Index].KindSpecificState := 0;
    PActorStates(Slots)^[Index].KindSpecificValue := 100;
  end;
  for Index := 1 to LastReservedActorSlot do
    Slots^[Index].Kind := 6;
  for Index := 0 to LastActorSlotIndex do
  begin
    Slots^[Index].UnusedSlotFlag := 1;
    Slots^[Index].SkipOcclusionAndTileCleanup := 0;
  end;
  ActorSlotHighWater := ActorSlotHighWaterStart;
  SpawnedSharkCount := 0;
  SpawnedWhaleCount := 0;
  LoadAnimationDataTables;
end;

{ ADDRESS: MAIN 0x001188bb }
procedure ReleaseAnimationSubsystem;
begin
  FreeMem(Slots, SizeOf(MAP.TActorStates));
  FreeMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));
  FreeMem(ActorFrameTable, SizeOf(MAP.TByteAnimationFrameTable));
  FreeMem(PrimaryActorTileStateMap, TileGridBytes);
  FreeMem(SecondaryActorTileStateMap, TileGridBytes);
  FreeMem(MAP.TerrainTransitionsPtr, SizeOf(MAP.TTerrainTransitions));
  FreeMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));
  FreeMem(VisibleActorsPtr, SizeOf(MAP.TActorSortEntries));
  FreeMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));
end;

{ ADDRESS: MAIN 0x00118950 }
procedure WriteAnimationState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, ControlData.Deltas, SizeOf(ControlData.Deltas));
  BlockWrite(StateFile, Slots^, SizeOf(MAP.TActorStates));
  BlockWrite(StateFile, ActorFrameTable^, SizeOf(MAP.TByteAnimationFrameTable));
  BlockWrite(StateFile, MAP.TerrainTransitionsPtr^, SizeOf(MAP.TTerrainTransitions));
  BlockWrite(StateFile, ActorCoordinateFrameTablePtr^, SizeOf(TCoordinateFrameBanks));
  BlockWrite(StateFile, ActorSlotHighWater, 2);
  BlockWrite(StateFile, SpawnedWhaleCount, 2);
  BlockWrite(StateFile, SpawnedSharkCount, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00118a07 }
procedure ReadAnimationState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, ControlData.Deltas, SizeOf(ControlData.Deltas));
  BlockRead(StateFile, Slots^, SizeOf(MAP.TActorStates));
  BlockRead(StateFile, ActorFrameTable^, SizeOf(MAP.TByteAnimationFrameTable));
  BlockRead(StateFile, MAP.TerrainTransitionsPtr^, SizeOf(MAP.TTerrainTransitions));
  BlockRead(StateFile, ActorCoordinateFrameTablePtr^, SizeOf(TCoordinateFrameBanks));
  BlockRead(StateFile, ActorSlotHighWater, 2);
  BlockRead(StateFile, SpawnedWhaleCount, 2);
  BlockRead(StateFile, SpawnedSharkCount, 2);
  {$I+}
end;
end.
