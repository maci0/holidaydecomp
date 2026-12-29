unit ANIM;
{ Pascal reconstruction of German code segment 17 (35517 bytes).
  Role: actor slots: spawning, sprite rendering and tile-layer bookkeeping; loads animdat1-4.dat and neintrag.dat.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, SysUtils, UIBASE;

type
  TAnimationDirectionDelta = packed record X, Y: SmallInt; end;
  TEventSite = packed record
    X, Y: Word;
    { Variants gate the decreasing and increasing ElevationPixels paths. }
    PrimaryDescentVariant, PrimaryAscentVariant: Word;
    Kind, AlternateX, AlternateY: Word;
    AlternateDescentVariant, AlternateAscentVariant: Word;
  end;
  TEventSiteTable = array[0..11] of TEventSite;
  TOcclusionTileOffset = packed record TileX, TileY, GridX, GridY: SmallInt; end;
  TAnimationSpriteMetrics = UIBASE.TAnimationSpriteMetrics;
  TAnimationSpriteMetricsTable = UIBASE.TAnimationSpriteMetricsTable;
  PAnimationSpriteMetricsTable = UIBASE.PAnimationSpriteMetricsTable;
  TAnimationFrame = UIBASE.TAnimationFrame;
  TAnimationFrames = UIBASE.TAnimationFrames;
  PAnimationFrames = UIBASE.PAnimationFrames;
  TCoordinateFrameBanks = UIBASE.TCoordinateFrameBanks;
  PCoordinateFrameBanks = UIBASE.PCoordinateFrameBanks;
  TAnimationFrameRange = packed record LastFrame, InitialFrame: SmallInt; end;

const
  EventSitesSizeCheck = 1 div Ord(SizeOf(TEventSiteTable) = 216);
{$IFDEF WIN32}
  AnimationFrameSizeCheck = 1 div Ord(SizeOf(TAnimationFrame) = 6);
  SpriteMetricsSizeCheck = 1 div Ord(SizeOf(TAnimationSpriteMetrics) = 22);
{$ENDIF}
  QuadSpawnOffsets: array[0..3, 104..107] of TAnimationDirectionDelta = (
    ((X: 0; Y: 2), (X: 2; Y: 1), (X: 1; Y: 2), (X: 2; Y: 0)),
    ((X: 0; Y: 2), (X: 0; Y: 1), (X: 1; Y: 2), (X: 0; Y: 0)),
    ((X: 0; Y: 0), (X: 0; Y: 1), (X: 1; Y: 0), (X: 0; Y: 0)),
    ((X: 0; Y: 0), (X: 2; Y: 1), (X: 1; Y: 0), (X: 2; Y: 0)));
  FacingSpriteBases: array[0..3, 53..58] of SmallInt = (
    (478, 482, 486, 490, 494, 498),
    (482, 478, 490, 486, 498, 494),
    (478, 482, 486, 490, 494, 498),
    (482, 478, 490, 486, 498, 494));
  SpriteOffsets: array[0..3, 0..7] of SmallInt = (
    (0, 1, 2, 3, 4, 5, 6, 7),
    (6, 7, 0, 1, 2, 3, 4, 5),
    (4, 5, 6, 7, 0, 1, 2, 3),
    (2, 3, 4, 5, 6, 7, 0, 1));
  MotionRows: array[0..3, 0..15] of SmallInt = (
    (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15),
    (6, 7, 0, 1, 2, 3, 4, 5, 6, 14, 2, 0, 9, 4, 15, 12),
    (4, 5, 6, 7, 0, 1, 2, 3, 4, 15, 8, 6, 14, 2, 12, 9),
    (2, 3, 4, 5, 6, 7, 0, 1, 11, 12, 6, 4, 15, 0, 9, 14));
  FacingSpawnOffsets: array[0..3, 0..2] of TAnimationDirectionDelta = (
    ((X: 1; Y: 1), (X: 2; Y: 2), (X: 3; Y: 3)),
    ((X: 0; Y: 1), (X: 0; Y: 2), (X: 0; Y: 3)),
    ((X: 0; Y: 0), (X: 0; Y: 0), (X: 0; Y: 0)),
    ((X: 1; Y: 0), (X: 2; Y: 0), (X: 3; Y: 0)));
  FacingFrameRows: array[0..3, 0..39] of SmallInt = (
    (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
     20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39),
    (2, 3, 1, 0, 6, 7, 8, 9, 10, 11, 4, 5, 14, 15, 17, 16, 19, 18, 12, 13,
     22, 23, 21, 20, 26, 27, 25, 24, 30, 31, 33, 32, 35, 34, 28, 29, 38, 39, 37, 36),
    (1, 0, 3, 2, 8, 9, 10, 11, 4, 5, 6, 7, 17, 16, 18, 19, 13, 12, 14, 15,
     21, 20, 23, 22, 25, 24, 27, 26, 33, 32, 34, 35, 29, 28, 30, 31, 37, 36, 39, 38),
    (3, 2, 0, 1, 10, 11, 4, 5, 6, 7, 8, 9, 18, 19, 12, 13, 15, 14, 17, 16,
     23, 22, 20, 21, 27, 26, 24, 25, 34, 35, 28, 29, 31, 30, 33, 32, 39, 38, 36, 37));
  CoordinateFrameRanges: array[0..15] of TAnimationFrameRange = (
    (LastFrame: 7; InitialFrame: 4), (LastFrame: 15; InitialFrame: 8),
    (LastFrame: 7; InitialFrame: 4), (LastFrame: 15; InitialFrame: 8),
    (LastFrame: 7; InitialFrame: 3), (LastFrame: 15; InitialFrame: 7),
    (LastFrame: 7; InitialFrame: 3), (LastFrame: 15; InitialFrame: 7),
    (LastFrame: 7; InitialFrame: 4), (LastFrame: 14; InitialFrame: 0),
    (LastFrame: 7; InitialFrame: 3), (LastFrame: 7; InitialFrame: 3),
    (LastFrame: 14; InitialFrame: 0), (LastFrame: 7; InitialFrame: 4),
    (LastFrame: 14; InitialFrame: 0), (LastFrame: 14; InitialFrame: 0));
  MotionDeltas: array[0..15] of TAnimationDirectionDelta = (
    (X: -1; Y: 0), (X: -1; Y: -1), (X: 0; Y: -1), (X: 1; Y: -1),
    (X: 1; Y: 0), (X: 1; Y: 1), (X: 0; Y: 1), (X: -1; Y: 1),
    (X: -1; Y: 0), (X: 0; Y: 0), (X: 1; Y: 0), (X: 0; Y: -1),
    (X: 0; Y: 0), (X: 0; Y: 1), (X: 0; Y: 0), (X: 0; Y: 0));
  EventSites: TEventSiteTable = (
    (X: 2; Y: 1; PrimaryDescentVariant: 3; PrimaryAscentVariant: 5; Kind: 25;
     AlternateX: 2; AlternateY: 1; AlternateDescentVariant: 3; AlternateAscentVariant: 5),
    (X: 1; Y: 2; PrimaryDescentVariant: 1; PrimaryAscentVariant: 5; Kind: 31;
     AlternateX: 1; AlternateY: 2; AlternateDescentVariant: 1; AlternateAscentVariant: 5),
    (X: 3; Y: 2; PrimaryDescentVariant: 8; PrimaryAscentVariant: 11; Kind: 25;
     AlternateX: 3; AlternateY: 0; AlternateDescentVariant: 0; AlternateAscentVariant: 3),
    (X: 2; Y: 3; PrimaryDescentVariant: 2; PrimaryAscentVariant: 11; Kind: 31;
     AlternateX: 0; AlternateY: 3; AlternateDescentVariant: 0; AlternateAscentVariant: 9),
    (X: 3; Y: 1; PrimaryDescentVariant: 4; PrimaryAscentVariant: 7; Kind: 25;
     AlternateX: 3; AlternateY: 1; AlternateDescentVariant: 4; AlternateAscentVariant: 7),
    (X: 1; Y: 3; PrimaryDescentVariant: 1; PrimaryAscentVariant: 7; Kind: 31;
     AlternateX: 1; AlternateY: 3; AlternateDescentVariant: 1; AlternateAscentVariant: 7),
    (X: 5; Y: 2; PrimaryDescentVariant: 12; PrimaryAscentVariant: 17; Kind: 25;
     AlternateX: 5; AlternateY: 0; AlternateDescentVariant: 0; AlternateAscentVariant: 5),
    (X: 2; Y: 5; PrimaryDescentVariant: 2; PrimaryAscentVariant: 17; Kind: 31;
     AlternateX: 0; AlternateY: 5; AlternateDescentVariant: 0; AlternateAscentVariant: 15),
    (X: 4; Y: 2; PrimaryDescentVariant: 10; PrimaryAscentVariant: 14; Kind: 25;
     AlternateX: 4; AlternateY: 2; AlternateDescentVariant: 10; AlternateAscentVariant: 14),
    (X: 2; Y: 4; PrimaryDescentVariant: 2; PrimaryAscentVariant: 14; Kind: 31;
     AlternateX: 2; AlternateY: 4; AlternateDescentVariant: 2; AlternateAscentVariant: 14),
    (X: 6; Y: 4; PrimaryDescentVariant: 28; PrimaryAscentVariant: 34; Kind: 25;
     AlternateX: 6; AlternateY: 0; AlternateDescentVariant: 0; AlternateAscentVariant: 6),
    (X: 4; Y: 6; PrimaryDescentVariant: 4; PrimaryAscentVariant: 34; Kind: 31;
     AlternateX: 0; AlternateY: 6; AlternateDescentVariant: 0; AlternateAscentVariant: 30));
  StateToMotion: array[0..24] of Byte = (
    2, 2, 2, 1, 1, 1, 0, 0, 0, 7, 7, 7, 6, 6, 6, 5, 5, 5, 4, 4, 4, 3, 3, 3, 3);
  DirectionToMotion: array[0..15] of Byte = (
    255, 0, 4, 255, 2, 1, 3, 255, 6, 7, 5, 255, 255, 255, 255, 255);
  OcclusionTileOffsets: array[0..3, 0..29] of TOcclusionTileOffset = (
    (
      (TileX: 0; TileY: 0; GridX: -1; GridY: 0), (TileX: 0; TileY: 1; GridX: -2; GridY: 1),
      (TileX: 1; TileY: 0; GridX: 0; GridY: 1), (TileX: 1; TileY: 1; GridX: -1; GridY: 2),
      (TileX: 1; TileY: 2; GridX: -2; GridY: 3), (TileX: 2; TileY: 1; GridX: 0; GridY: 3),
      (TileX: 2; TileY: 2; GridX: -1; GridY: 4), (TileX: 2; TileY: 3; GridX: -2; GridY: 5),
      (TileX: 3; TileY: 2; GridX: 0; GridY: 5), (TileX: 3; TileY: 3; GridX: -1; GridY: 6),
      (TileX: 3; TileY: 4; GridX: -2; GridY: 7), (TileX: 4; TileY: 3; GridX: 0; GridY: 7),
      (TileX: 4; TileY: 4; GridX: -1; GridY: 8), (TileX: 4; TileY: 5; GridX: -2; GridY: 9),
      (TileX: 5; TileY: 4; GridX: 0; GridY: 9), (TileX: 5; TileY: 5; GridX: -1; GridY: 10),
      (TileX: 5; TileY: 6; GridX: -2; GridY: 11), (TileX: 6; TileY: 5; GridX: 0; GridY: 11),
      (TileX: 6; TileY: 6; GridX: -1; GridY: 12), (TileX: 7; TileY: 7; GridX: -1; GridY: 14),
      (TileX: -1; TileY: 1; GridX: -3; GridY: 0), (TileX: 1; TileY: -1; GridX: 1; GridY: 0),
      (TileX: 0; TileY: 2; GridX: -3; GridY: 2), (TileX: 2; TileY: 0; GridX: 1; GridY: 2),
      (TileX: 1; TileY: 3; GridX: -3; GridY: 4), (TileX: 3; TileY: 1; GridX: 1; GridY: 4),
      (TileX: 2; TileY: 4; GridX: -3; GridY: 6), (TileX: 4; TileY: 2; GridX: 1; GridY: 6),
      (TileX: 3; TileY: 5; GridX: -3; GridY: 8), (TileX: 5; TileY: 3; GridX: 1; GridY: 8)),
    (
      (TileX: 0; TileY: 0; GridX: -1; GridY: 0), (TileX: -1; TileY: 0; GridX: -2; GridY: 1),
      (TileX: 0; TileY: 1; GridX: 0; GridY: 1), (TileX: -1; TileY: 1; GridX: -1; GridY: 2),
      (TileX: -2; TileY: 1; GridX: -2; GridY: 3), (TileX: -1; TileY: 2; GridX: 0; GridY: 3),
      (TileX: -2; TileY: 2; GridX: -1; GridY: 4), (TileX: -3; TileY: 2; GridX: -2; GridY: 5),
      (TileX: -2; TileY: 3; GridX: 0; GridY: 5), (TileX: -3; TileY: 3; GridX: -1; GridY: 6),
      (TileX: -4; TileY: 3; GridX: -2; GridY: 7), (TileX: -3; TileY: 4; GridX: 0; GridY: 7),
      (TileX: -4; TileY: 4; GridX: -1; GridY: 8), (TileX: -5; TileY: 4; GridX: -2; GridY: 9),
      (TileX: -4; TileY: 5; GridX: 0; GridY: 9), (TileX: -5; TileY: 5; GridX: -1; GridY: 10),
      (TileX: -6; TileY: 5; GridX: -2; GridY: 11), (TileX: -5; TileY: 6; GridX: 0; GridY: 11),
      (TileX: -6; TileY: 6; GridX: -1; GridY: 12), (TileX: -7; TileY: 7; GridX: -1; GridY: 14),
      (TileX: -1; TileY: -1; GridX: -3; GridY: 0), (TileX: 1; TileY: 1; GridX: 1; GridY: 0),
      (TileX: -2; TileY: 0; GridX: -3; GridY: 2), (TileX: 0; TileY: 2; GridX: 1; GridY: 2),
      (TileX: -3; TileY: 1; GridX: -3; GridY: 4), (TileX: -1; TileY: 3; GridX: 1; GridY: 4),
      (TileX: -4; TileY: 2; GridX: -3; GridY: 6), (TileX: -2; TileY: 4; GridX: 1; GridY: 6),
      (TileX: -5; TileY: 3; GridX: -3; GridY: 8), (TileX: -3; TileY: 5; GridX: 1; GridY: 8)),
    (
      (TileX: 0; TileY: 0; GridX: -1; GridY: 0), (TileX: 0; TileY: -1; GridX: -2; GridY: 1),
      (TileX: -1; TileY: 0; GridX: 0; GridY: 1), (TileX: -1; TileY: -1; GridX: -1; GridY: 2),
      (TileX: -1; TileY: -2; GridX: -2; GridY: 3), (TileX: -2; TileY: -1; GridX: 0; GridY: 3),
      (TileX: -2; TileY: -2; GridX: -1; GridY: 4), (TileX: -2; TileY: -3; GridX: -2; GridY: 5),
      (TileX: -3; TileY: -2; GridX: 0; GridY: 5), (TileX: -3; TileY: -3; GridX: -1; GridY: 6),
      (TileX: -3; TileY: -4; GridX: -2; GridY: 7), (TileX: -4; TileY: -3; GridX: 0; GridY: 7),
      (TileX: -4; TileY: -4; GridX: -1; GridY: 8), (TileX: -4; TileY: -5; GridX: -2; GridY: 9),
      (TileX: -5; TileY: -4; GridX: 0; GridY: 9), (TileX: -5; TileY: -5; GridX: -1; GridY: 10),
      (TileX: -5; TileY: -6; GridX: -2; GridY: 11), (TileX: -6; TileY: -5; GridX: 0; GridY: 11),
      (TileX: -6; TileY: -6; GridX: -1; GridY: 12), (TileX: -7; TileY: -7; GridX: -1; GridY: 14),
      (TileX: 1; TileY: -1; GridX: -3; GridY: 0), (TileX: -1; TileY: 1; GridX: 1; GridY: 0),
      (TileX: 0; TileY: -2; GridX: -3; GridY: 2), (TileX: -2; TileY: 0; GridX: 1; GridY: 2),
      (TileX: -1; TileY: -3; GridX: -3; GridY: 4), (TileX: -3; TileY: -1; GridX: 1; GridY: 4),
      (TileX: -2; TileY: -4; GridX: -3; GridY: 6), (TileX: -4; TileY: -2; GridX: 1; GridY: 6),
      (TileX: -3; TileY: -5; GridX: -3; GridY: 8), (TileX: -5; TileY: -3; GridX: 1; GridY: 8)),
    (
      (TileX: 0; TileY: 0; GridX: -1; GridY: 0), (TileX: 1; TileY: 0; GridX: -2; GridY: 1),
      (TileX: 0; TileY: -1; GridX: 0; GridY: 1), (TileX: 1; TileY: -1; GridX: -1; GridY: 2),
      (TileX: 2; TileY: -1; GridX: -2; GridY: 3), (TileX: 1; TileY: -2; GridX: 0; GridY: 3),
      (TileX: 2; TileY: -2; GridX: -1; GridY: 4), (TileX: 3; TileY: -2; GridX: -2; GridY: 5),
      (TileX: 2; TileY: -3; GridX: 0; GridY: 5), (TileX: 3; TileY: -3; GridX: -1; GridY: 6),
      (TileX: 4; TileY: -3; GridX: -2; GridY: 7), (TileX: 3; TileY: -4; GridX: 0; GridY: 7),
      (TileX: 4; TileY: -4; GridX: -1; GridY: 8), (TileX: 5; TileY: -4; GridX: -2; GridY: 9),
      (TileX: 4; TileY: -5; GridX: 0; GridY: 9), (TileX: 5; TileY: -5; GridX: -1; GridY: 10),
      (TileX: 6; TileY: -5; GridX: -2; GridY: 11), (TileX: 5; TileY: -6; GridX: 0; GridY: 11),
      (TileX: 6; TileY: -6; GridX: -1; GridY: 12), (TileX: 7; TileY: -7; GridX: -1; GridY: 14),
      (TileX: 1; TileY: 1; GridX: -3; GridY: 0), (TileX: -1; TileY: -1; GridX: 1; GridY: 0),
      (TileX: 2; TileY: 0; GridX: -3; GridY: 2), (TileX: 0; TileY: -2; GridX: 1; GridY: 2),
      (TileX: 3; TileY: -1; GridX: -3; GridY: 4), (TileX: 1; TileY: -3; GridX: 1; GridY: 4),
      (TileX: 4; TileY: -2; GridX: -3; GridY: 6), (TileX: 2; TileY: -4; GridX: 1; GridY: 6),
      (TileX: 5; TileY: -3; GridX: -3; GridY: 8), (TileX: 3; TileY: -5; GridX: 1; GridY: 8)));
  HarborShipTargetOffsets: array[88..107] of TAnimationDirectionDelta = (
    (X: 2; Y: 0), (X: 0; Y: -1), (X: -1; Y: 0), (X: 0; Y: 2),
    (X: 2; Y: 0), (X: 0; Y: -1), (X: -1; Y: 0), (X: 0; Y: 2),
    (X: 2; Y: 0), (X: 0; Y: -1), (X: -1; Y: 0), (X: 0; Y: 2),
    (X: 2; Y: 0), (X: 0; Y: -1), (X: -1; Y: 0), (X: 0; Y: 2),
    (X: 2; Y: 0), (X: 0; Y: -1), (X: -1; Y: 0), (X: 0; Y: 2));
  TennisSpriteCycleOffsets: array[0..61] of Word = (
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16,
    17, 18, 19, 20, 21, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33,
    34, 35, 29, 29, 29, 29, 29, 28, 27, 26, 25, 24, 23, 23, 23, 23,
    23, 23, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82);
  CardinalDirectionDeltas: array[0..4] of TAnimationDirectionDelta = (
    (X: 1; Y: 0), (X: -1; Y: 0), (X: 0; Y: -1), (X: 0; Y: 1), (X: 0; Y: 0));
  MissHolidayActorSpawned: Byte = 0;
  PairSpawnOffsets: array[0..3, 123..124] of TAnimationDirectionDelta = (
    ((X: 0; Y: 1), (X: 1; Y: 0)),
    ((X: 0; Y: 1), (X: 0; Y: 0)),
    ((X: 0; Y: 0), (X: 0; Y: 0)),
    ((X: 0; Y: 0), (X: 1; Y: 0)));

procedure ClearMissHolidayActorSpawned;
function IsPackedPositionVisible(Position: LongInt): Byte;
procedure SpawnFloatingValueIndicator(Position, Value: LongInt);
procedure SpawnActorAtPosition(Position: LongInt; Kind: Word);
function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;
function RemoveFirstOriginLinkedActor(OriginY, OriginX: Word): Boolean;
function RemoveOriginLinkedActors(OriginY, OriginX: Word): Boolean;
procedure RemoveActorSlot(ActorIndex: Word);
procedure SaveActorBackgroundForDrawing(ActorIndex: Word);
{$IFDEF WIN32}
procedure RefreshMapCanvasHandles;
{$ENDIF}
procedure CollectAndSortVisibleActors;
procedure RenderSortedVisibleActors;
procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; DrawTerrainOcclusion: Byte;
  UnusedSpriteWord: Word; SpriteSourceMode, FirstOcclusionIndex: Byte);
function HasActorSpawnConflict(TileY, TileX, Kind, ExcludeActorIndex: Word): Boolean;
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
procedure ClearToolPreviewActorSlots(TileY, TileX: Word);
procedure ClearToolPreviewActors;
procedure UpdateHarborActorSpriteOffsets(ActorIndex: Word);
procedure UpdateSurfChampionshipSpriteOffsets(ActorIndex: Word);
procedure UpdateHelicopterSpritesAndOffsets(ActorIndex: Word);
procedure HideFilteredActorKinds;
procedure ShowFilteredActorKinds;
{$IFDEF PLUS}
{$F-}
procedure RefreshActorsForViewRotation;
{$F+}
{$ENDIF}
procedure RenderAnimationFrame;
procedure InitializeAnimationSubsystem;
procedure ReleaseAnimationSubsystem;
procedure WriteAnimationState(var StateFile: file);
procedure ReadAnimationState(var StateFile: file);

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANWORLD, LANSOUND, MAPRENDER, PLUSVIEW, FRAMES, {$ENDIF}
  WinProcs, DUMMY, BACKGROU, DATEN, SCHIRM, GFX, DARSTELL, WAVEFX, SCHLUSS, EREIGN, OBJEKT, SOUND, MAP;
{$ELSE}
uses WinProcs, BACKGROU, DUMMY, DATEN, SCHIRM, GFX, DARSTELL, SCHLUSS, EREIGN, OBJEKT, SOUND,
  WAVEFX, MAP;
{$ENDIF}


{ ADDRESS: ENGLISH 0x00120002 }
{ ADDRESS: ERWEITERT 0x00120002 }
{ ADDRESS: MAIN 0x00110002 }
procedure ClearMissHolidayActorSpawned;
begin
  MissHolidayActorSpawned := 0;
end;

{ ADDRESS: ENGLISH 0x0012000c }
{ ADDRESS: ERWEITERT 0x0012000c }
{ ADDRESS: MAIN 0x0011000c }
function IsPackedPositionVisible(Position: LongInt): Byte;
var
  UnusedFrameLong: LongInt;
begin
  IsPackedPositionVisible := Byte({$IFDEF PLUS}LANSOUND.HeardAt{$ELSE}DARSTELL.IsMapTileVisible{$ENDIF}
    (GFX.TSignedMapPoint(Position).X, GFX.TSignedMapPoint(Position).Y));
end;

{$F-}
{ ADDRESS: ENGLISH 0x00120025 }
{ ADDRESS: ERWEITERT 0x00120025 }
{ ADDRESS: MAIN 0x00110025 }
procedure AssignActorSlotFields(ActorIndex: Word;
  TileX, TileY: Word; PixelOffsetX, PixelOffsetY: SmallInt; KindSpecificSelector, SpriteIndex: Word;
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
  Slots^[ActorIndex].KindSpecificState := KindSpecificState;
  Slots^[ActorIndex].KindSpecificValue := KindSpecificValue;
  Slots^[ActorIndex].KindSpecificFirstWord := KindSpecificFirstWord;
  Slots^[ActorIndex].KindSpecificSecondWord := KindSpecificSecondWord;
  Slots^[ActorIndex].OriginTileX := OriginTileX;
  Slots^[ActorIndex].OriginTileY := OriginTileY;
  Slots^[ActorIndex].KindSpecificTailWord := KindSpecificTailWord;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00120153 }
{ ADDRESS: ERWEITERT 0x00120153 }
{ ADDRESS: MAIN 0x00110153 }
procedure SpawnFloatingValueIndicator(Position, Value: LongInt);
var
  ActorIndex: Integer;
begin
  for ActorIndex := LastReservedActorSlot + 1 to ActorSlotHighWaterStart - 1 do
    if Slots^[ActorIndex].Kind = MAP.EmptyActorKind then
    begin
      Slots^[ActorIndex].Kind := MAP.FloatingValueActorKind;
      Slots^[ActorIndex].Position := Position;
      Slots^[ActorIndex].PixelOffsetY := 15;
      Slots^[ActorIndex].UnusedSlotFlag := 1;
      Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
      Slots^[ActorIndex].Visible := 1;
      Slots^[ActorIndex].KindSpecificState := 0;
      Slots^[ActorIndex].KindSpecificValue := Value;
      Slots^[ActorIndex].SpriteIndex := 0;
      {$IFDEF WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWaterStart - 1{$ENDIF};
    end;
end;

{ ADDRESS: ENGLISH 0x00120324 }
{ ADDRESS: ERWEITERT 0x00120324 }
{ ADDRESS: MAIN 0x00110324 }
procedure SpawnActorAtPosition(Position: LongInt; Kind: Word);
var
  ActorIndex, PairedActorIndex: Integer;
  UsedHighWaterSlot: Boolean;
  Origin: GFX.TMapPoint;
  StructureKind: Word;
begin
  if (Kind <> MAP.Airplane1ActorKind) and (Kind <> MAP.Airplane2ActorKind) and (Kind <> MAP.Airplane3ActorKind) and
    (Kind <> MAP.HelicopterActorKind) then
  begin
    UsedHighWaterSlot := False;
    for ActorIndex := ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
      if (Slots^[ActorIndex].Kind = MAP.EmptyActorKind) and (ActorIndex < MAP.FirstAirActorSlot) then
      begin
        if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
          case Kind of
            MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
              MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
              MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
              if not HasActorSpawnConflict(GFX.TMapPoint(Position).Y, GFX.TMapPoint(Position).X, Kind, ActorIndex) then
              begin
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].Position := Position;
                Slots^[ActorIndex].SpriteIndex := ((Kind - MAP.FirstRoadTrafficActorKind) shl 3) + 157;
                Slots^[ActorIndex].KindSpecificSelector := 2;
                Slots^[ActorIndex].KindSpecificState := 2;
                Slots^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].PixelOffsetX :=
                  ActorFrameTable^[Slots^[ActorIndex].KindSpecificState,
                    Word(Slots^[ActorIndex].KindSpecificValue)].PixelOffsetX;
                Slots^[ActorIndex].PixelOffsetY :=
                  ActorFrameTable^[Slots^[ActorIndex].KindSpecificState,
                    Word(Slots^[ActorIndex].KindSpecificValue)].PixelOffsetY;
                case DUMMY.ReadBoundedTerrainBaseKind(GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y) of
                  10, 12, 14, 16, 25, 27, 29, 31: Slots^[ActorIndex].KindSpecificState := 2;
                  11, 13, 15, 26, 28, 30: Slots^[ActorIndex].KindSpecificState := 0;
                  17, 32: Slots^[ActorIndex].KindSpecificState := 4;
                  18, 33: Slots^[ActorIndex].KindSpecificState := 6;
                  19, 34: Slots^[ActorIndex].KindSpecificState := 8;
                  20, 35: Slots^[ActorIndex].KindSpecificState := 10;
                  21, 36, 51: Slots^[ActorIndex].KindSpecificState := 12;
                  22, 37, 52: Slots^[ActorIndex].KindSpecificState := 14;
                  23, 38, 53: Slots^[ActorIndex].KindSpecificState := 17;
                  24, 39, 54: Slots^[ActorIndex].KindSpecificState := 18;
                end;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                PrimaryActorTileStateMap^[Integer(GFX.TMapPoint(Position).X), Integer(GFX.TMapPoint(Position).Y)] :=
                  Byte(Slots^[ActorIndex].KindSpecificState);
                UpdateRoadTrafficSpriteOffsets(ActorIndex);
                Slots^[ActorIndex].SpawnOriginPosition := MAP.SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            MAP.WhaleActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState :=
                  28 - ((Slots^[ActorIndex].SignedTileX + Slots^[ActorIndex].SignedTileY) mod 28);
                Slots^[ActorIndex].KindSpecificValue :=
                  Integer(Slots^[ActorIndex].KindSpecificState) + 700;
                Slots^[ActorIndex].SpriteIndex :=
                  TennisSpriteCycleOffsets[(Integer(Slots^[ActorIndex].KindSpecificState) +
                      Slots^[ActorIndex].SignedTileX +
                      Slots^[ActorIndex].SignedTileY) mod 28 + 22] + 24;
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundWhale);
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := Byte(Kind);
              end;
            MAP.SharkActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 255;
                Slots^[ActorIndex].SpriteIndex :=
                  TennisSpriteCycleOffsets[(Integer(Slots^[ActorIndex].KindSpecificState) +
                      Slots^[ActorIndex].SignedTileX +
                      Slots^[ActorIndex].SignedTileY) mod 12 + 10] + 24;
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := Byte(Kind);
              end;
            MAP.TennisActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 255;
                Slots^[ActorIndex].SpriteIndex :=
                  TennisSpriteCycleOffsets[(Integer(Slots^[ActorIndex].KindSpecificState) +
                      Slots^[ActorIndex].SignedTileX +
                      Slots^[ActorIndex].SignedTileY) mod 10] + 24;
              end;
            MAP.PowerPlantActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
                Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 34;
                Slots^[ActorIndex].PixelOffsetY := -13;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 12;
                Slots^[ActorIndex].SpriteIndex := 227;
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundElectricity);
              end;
            MAP.SewagePlantActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
                Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 6;
                Slots^[ActorIndex].PixelOffsetY := -11;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 40;
                Slots^[ActorIndex].SpriteIndex := 239;
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundSewagePlant);
              end;
            MAP.ElephantActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 50;
                Slots^[ActorIndex].PixelOffsetY := -7;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 259;
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundElephant);
              end;
            MAP.LionActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 55;
                Slots^[ActorIndex].PixelOffsetY := -39;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 267;
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundLion);
              end;
            MAP.ZooAnimal3ActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := -36;
                Slots^[ActorIndex].PixelOffsetY := -33;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 275;
              end;
            MAP.ZooAnimal4ActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
                Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
                Slots^[ActorIndex].PixelOffsetX := 9;
                Slots^[ActorIndex].PixelOffsetY := -8;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 8;
                Slots^[ActorIndex].SpriteIndex := 283;
              end;
            MAP.Surfer1ActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].SpriteIndex := 291;
                { kept: overwritten below before any read, but dropping it changes the generated code. }
                Slots^[ActorIndex].SpawnOriginPosition := Position;
                Slots^[ActorIndex].KindSpecificFirstWord :=
                  LongInt(Slots^[ActorIndex].SignedTileX) + LongInt(Random(5)) - 2;
                Slots^[ActorIndex].KindSpecificSecondWord :=
                  LongInt(Slots^[ActorIndex].SignedTileY) + LongInt(Random(5)) - 2;
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := Byte(Kind);
                Slots^[ActorIndex].SpawnOriginPosition := MAP.SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            MAP.Surfer2ActorKind:
              begin
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].Position := Position;
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].SpriteIndex := 299;
                { The repeated store is kept: dropping it changes the generated code. }
                Slots^[ActorIndex].SpawnOriginPosition := Position;
                Slots^[ActorIndex].SpawnOriginPosition := Position;
                Slots^[ActorIndex].KindSpecificFirstWord :=
                  LongInt(Slots^[ActorIndex].SignedTileX) + LongInt(Random(5)) - 2;
                Slots^[ActorIndex].KindSpecificSecondWord :=
                  LongInt(Slots^[ActorIndex].SignedTileY) + LongInt(Random(5)) - 2;
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := Byte(Kind);
                Slots^[ActorIndex].SpawnOriginPosition := MAP.SpawnOriginPosition;
                MAP.SpawnOriginLowWord := UnassignedSpawnOrigin;
              end;
            MAP.HarborShip1ActorKind, MAP.HarborShip2ActorKind, MAP.HarborShip3ActorKind:
              begin
                Slots^[ActorIndex].Position := OBJEKT.GetNearestMapCorner(Position);
                StructureKind :=
                  DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y);
                Slots^[ActorIndex].KindSpecificFirstWord := Integer(GFX.TMapPoint(Position).X) +
                  HarborShipTargetOffsets[StructureKind].X;
                Slots^[ActorIndex].KindSpecificSecondWord := Integer(GFX.TMapPoint(Position).Y) +
                  HarborShipTargetOffsets[StructureKind].Y;
                Slots^[ActorIndex].SpawnOriginPosition := Slots^[ActorIndex].Position;
                Slots^[ActorIndex].Kind := Byte(Kind);
                Slots^[ActorIndex].UnusedSlotFlag := 1;
                Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                Slots^[ActorIndex].Visible := 1;
                Slots^[ActorIndex].KindSpecificState := 0;
                Slots^[ActorIndex].KindSpecificValue := 0;
                Slots^[ActorIndex].KindSpecificTailWord := 0;
                case Kind of
                  MAP.HarborShip1ActorKind: Slots^[ActorIndex].SpriteIndex := 307;
                  MAP.HarborShip2ActorKind: Slots^[ActorIndex].SpriteIndex := 315;
                  MAP.HarborShip3ActorKind: Slots^[ActorIndex].SpriteIndex := 323;
                end;
                Slots^[ActorIndex].PixelOffsetX := 0;
                Slots^[ActorIndex].PixelOffsetY := 0;
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := Byte(Kind);
              end;
            MAP.ConstructionSiteActorKind:
              begin
                AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 6, -4, 0, 339,
                  1,
                  0, 1, Byte(Kind), 0, 20, 0, 0, 0,
                  0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  case Random(5) of
                    0: PlaySoundEffect(SoundHammer);
                    1: PlaySoundEffect(SoundCircularSaw);
                    2: PlaySoundEffect(SoundJackhammer);
                    3: PlaySoundEffect(SoundSaw);
                    4: PlaySoundEffect(SoundCrane);
                  end;
              end;
            39:
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 14, 3, 0, 359, 1,
                0, 1, Byte(Kind), 0, 10, 0, 0, 0, 0, 0);
            40:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 33, 5, 0, 364, 1, 0, 1, Byte(Kind), 0,
                    32, 0,
                  0, 0, 0, 0);
              end;
            41: AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 32, 3, 0, 372,
              1,
              0, 1, Byte(Kind), 0, 8, 0, 0, 0, 0, 0);
            48:
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 25, 15, 0, 432, 1,
                0, 1, Byte(Kind), 0, 6, 0, 0, 0, 0, 0);
            49:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 19, -2, 0, 438, 1, 0, 1, Byte(Kind), 0,
                  9, 0, 0, 0, 0, 0);
              end;
            50:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 24, -22, 0, 447, 1, 0, 1, Byte(Kind), 0,
                  7, 0, 0, 0, 0, 0);
              end;
            51:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(
                  ActorIndex,
                  QuadSpawnOffsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y)].X +
                    Integer(Origin.X),
                  QuadSpawnOffsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y)].Y +
                    Integer(Origin.Y),
                  26,
                  -7,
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
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), -29, -34, 0, 461, 1, 0, 1,
                  Byte(Kind), 0, 17, 0, 0, 0, 0, 0);
              end;
            MAP.LargeAirportRunwayNegYActorKind:
              begin
                AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, -1, 12, 0,
                  FacingSpriteBases[DATEN.MapFacing, Kind], 1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount,
                  4, 0, 0, 0);
                OBJEKT.UpdateActorNegativeYOffsets(ActorIndex);
              end;
            MAP.LargeAirportRunwayNegXActorKind:
              begin
                AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 27, 12, 0,
                  FacingSpriteBases[DATEN.MapFacing, Kind],
                  1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 4, 0, 0, 0);
                OBJEKT.UpdateActorNegativeXOffsets(ActorIndex);
              end;
            MAP.MediumAirportRunwayNegYActorKind:
              begin
                AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 7, 11, 0,
                  FacingSpriteBases[DATEN.MapFacing, Kind],
                  1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 2, 0, 0, 0);
                OBJEKT.UpdateActorTwoStepNegativeYOffsets(ActorIndex);
              end;
            MAP.MediumAirportRunwayNegXActorKind:
              begin
                AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 25, 11, 0,
                  FacingSpriteBases[DATEN.MapFacing, Kind],
                  1, 0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 2, 0, 0, 0);
                OBJEKT.UpdateActorTwoStepNegativeXOffsets(ActorIndex);
              end;
            MAP.SmallAirportRunwayNegYActorKind:
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 16, 7, 0,
                FacingSpriteBases[DATEN.MapFacing, Kind], 1,
                0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 0, 0, 0, 0);
            MAP.SmallAirportRunwayNegXActorKind:
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 16, 7, 0,
                FacingSpriteBases[DATEN.MapFacing, Kind], 1,
                0, 1, Byte(Kind), 0, 4, MAP.InitialEffectTileTravelCount, 0, 0, 0, 0);
            MAP.DiscoActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), -16, -29, 0, 502, 1, 0, 1,
                  Byte(Kind), 0, 20, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundDisco);
              end;
            60:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 8, -89, 0, 504, 1, 0, 1, Byte(Kind), 0,
                  20, 0, 0, 0, 0, 0);
              end;
            61:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 7, -15, 0, 514, 1, 0, 1, Byte(Kind), 0,
                  20, 0, 0, 0, 0, 0);
              end;
            62:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 2].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 2].Y + Integer(Origin.Y), 54, -33, 0, 524, 1, 0, 1, Byte(Kind), 0,
                  18, 0, 0, 0, 0, 0);
              end;
            63:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 0, 2, 0, 533, 1, 0, 1, Byte(Kind), 0,
                    40,
                  0, 0, 0, 0, 0);
              end;
            64:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 10, 2, 0, 543, 1, 0, 1, Byte(Kind), 0,
                    20, 0,
                  0, 0, 0, 0);
              end;
            MAP.MissHolidayActorKind:
              begin
                MissHolidayActorSpawned := 1;
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(
                  ActorIndex,
                  PairSpawnOffsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y)].X +
                    Integer(Origin.X),
                  PairSpawnOffsets[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y)].Y +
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
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 19, 12, 0, 563, 1,
                0, 1, Byte(Kind), 0, 255, 0, 0, 0,
                0, 0);
            67:
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 25, 14, 0, 573, 1,
                0, 1, Byte(Kind), 0, 100, 0, 0, 0,
                0, 0);
            68:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 2, -35, 0, 583, 1, 0, 1, Byte(Kind), 0,
                  100, 0, 0, 0, 0, 0);
              end;
            69:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 16, -7, 0, 593, 1, 0, 1, Byte(Kind), 0,
                  10, 0, 0, 0, 0, 0);
              end;
            MAP.FirstGolfActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 59, 2, 0, 603, 1, 0, 1, Byte(Kind), 0,
                    10, 0,
                  0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            MAP.FirstGolfActorKind + 1:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), -8, -4, 0, 613, 1, 0, 1,
                  Byte(Kind), 0, 10, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            MAP.FirstGolfActorKind + 2:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 49, -9, 0, 623, 1, 0, 1, Byte(Kind), 0,
                  10, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            MAP.FirstGolfActorKind + 3:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 22, 0, 0, 633, 1, 0, 1, Byte(Kind), 0,
                    10, 0,
                  0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            MAP.FirstGolfActorKind + 4:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 27, 11, 0, 643, 1, 0, 1, Byte(Kind), 0,
                    10,
                  0, 0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            MAP.LastGolfActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y), 10, -12, 0, 653, 1, 0, 1, Byte(Kind), 0,
                  10, 0, 0, 0, 0, 0);
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundGolfPutt);
              end;
            MAP.FirstTennisEventActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 0, -55, 0, 663, 1, 0, 1, Byte(Kind), 0,
                  60, 0, 0, 0, 0, 0);
              end;
            MAP.FirstTennisEventActorKind + 1:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 64, -23, 0, 673, 1, 0, 1, Byte(Kind), 0,
                  60, 0, 0, 0, 0, 0);
              end;
            MAP.FirstTennisEventActorKind + 2:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 0, 9, 0, 663, 1, 0, 1, Byte(Kind), 0,
                    60,
                  0, 0, 0, 0, 0);
              end;
            MAP.LastTennisEventActorKind:
              begin
                GFX.NormalizeMapPoint(Position, Origin);
                AssignActorSlotFields(ActorIndex, FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X),
                  FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y), 0, -23, 0, 663, 1, 0, 1, Byte(Kind), 0,
                  60, 0, 0, 0, 0, 0);
              end;
          end;
        case Kind of
          MAP.ConstructionPreviewActorKind: ;
          MAP.ExplosionActorKind:
            begin
              Slots^[ActorIndex].Kind := Byte(Kind);
              Slots^[ActorIndex].Position := Position;
              Slots^[ActorIndex].UnusedSlotFlag := 1;
              Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              Slots^[ActorIndex].Visible := 1;
              Slots^[ActorIndex].KindSpecificState := 0;
              Slots^[ActorIndex].KindSpecificValue := 8;
              Slots^[ActorIndex].SpriteIndex := 219;
              Slots^[ActorIndex].PixelOffsetX :=
                31 - MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Width div 2;
              Slots^[ActorIndex].PixelOffsetY :=
                16 - MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Height div 2;
              if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                case Random(2) of
                  0: PlaySoundEffect(SoundExplosion1);
                  1: PlaySoundEffect(SoundExplosion2);
                end;
            end;
          MAP.DemolitionActorKind:
            begin
              Slots^[ActorIndex].Kind := Byte(Kind);
              Slots^[ActorIndex].Position := Position;
              Slots^[ActorIndex].UnusedSlotFlag := 1;
              Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
              Slots^[ActorIndex].Visible := 1;
              Slots^[ActorIndex].KindSpecificState := 0;
              Slots^[ActorIndex].KindSpecificValue := 8;
              Slots^[ActorIndex].SpriteIndex := 331;
              Slots^[ActorIndex].PixelOffsetX :=
                31 - MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Width div 2;
              Slots^[ActorIndex].PixelOffsetY :=
                16 - MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Height div 2;
              if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                case Random(2) of
                  0: PlaySoundEffect(SoundCrash);
                  1: PlaySoundEffect(SoundDemolition);
                end;
            end;
          MAP.ShortTileHighlightActorKind:
            AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 0, 0, 0,
              GetRotatedSlopeKind(GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y) + MAP.RedTileOverlaySpriteBase,
              1, 1, 1, Byte(Kind), 0, 10, 0, 0, 0, 0, 0);
          MAP.LongTileHighlightActorKind:
            AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 0, 0, 0,
              GetRotatedSlopeKind(GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y) + MAP.RedTileOverlaySpriteBase,
              1, 1, 1, Byte(Kind), 0, 100, 0, 0, 0, 0, 0);
          MAP.OilSpill1ActorKind, MAP.OilSpill2ActorKind, MAP.OilSpill3ActorKind:
            begin
              AssignActorSlotFields(ActorIndex, GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 0, 0, 0,
                (Kind - MAP.OilSpill1ActorKind) * 3 + 399, 1, 0, 1, Byte(Kind), 0,
                30, 0, 0, 0, 0, 0);
              PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                Slots^[ActorIndex].SignedTileY] := Byte(Kind);
            end;
        end;
        if ActorIndex = Integer(ActorSlotHighWater) then UsedHighWaterSlot := True;
        {$IFDEF WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWater{$ENDIF};
      end;
    if (UsedHighWaterSlot = True) and (Integer(ActorSlotHighWater) < MAP.FirstAirActorSlot) then
      Inc(ActorSlotHighWater);
  end
  else if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    for ActorIndex := MAP.FirstAirActorSlot to MAP.LastAirActorSlot do
      if Slots^[ActorIndex].Kind = MAP.EmptyActorKind then
        if Kind <> MAP.HelicopterActorKind then
        begin
          Slots^[ActorIndex].KindSpecificSelector :=
            EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y) -
              MAP.FirstAirportTileKind].Kind;
          case Slots^[ActorIndex].KindSpecificSelector of
            25:
              if Random(2) = 1 then
              begin
                Slots^[ActorIndex].KindSpecificFirstWord :=
                  (MAP.AirActorCruiseElevation -
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(GFX.TMapPoint(Position).X),
                      Integer(GFX.TMapPoint(Position).Y))) - 1) * 9) div 24 +
                  Integer(GFX.TMapPoint(Position).X) +
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].X);
                Slots^[ActorIndex].KindSpecificSecondWord :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].Y) + Integer(GFX.TMapPoint(Position).Y);
                Slots^[ActorIndex].OriginTileX :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].X) + Integer(GFX.TMapPoint(Position).X);
                Slots^[ActorIndex].OriginTileY :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].Y) + Integer(GFX.TMapPoint(Position).Y);
              end
              else
              begin
                Slots^[ActorIndex].KindSpecificFirstWord :=
                  (MAP.AirActorCruiseElevation -
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(GFX.TMapPoint(Position).X),
                      Integer(GFX.TMapPoint(Position).Y))) - 1) * 9) div 24 +
                  Integer(GFX.TMapPoint(Position).X) +
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateX);
                Slots^[ActorIndex].KindSpecificSecondWord :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateY) + Integer(GFX.TMapPoint(Position).Y);
                Slots^[ActorIndex].OriginTileX :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateX) + Integer(GFX.TMapPoint(Position).X);
                Slots^[ActorIndex].OriginTileY :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateY) + Integer(GFX.TMapPoint(Position).Y);
              end;
            31:
              if Random(2) = 1 then
              begin
                Slots^[ActorIndex].KindSpecificFirstWord :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].X) + Integer(GFX.TMapPoint(Position).X);
                Slots^[ActorIndex].KindSpecificSecondWord :=
                  (MAP.AirActorCruiseElevation -
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(GFX.TMapPoint(Position).X),
                      Integer(GFX.TMapPoint(Position).Y))) - 1) * 9) div 24 +
                  Integer(GFX.TMapPoint(Position).Y) +
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].Y);
                Slots^[ActorIndex].OriginTileX :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].X) + Integer(GFX.TMapPoint(Position).X);
                Slots^[ActorIndex].OriginTileY :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].Y) + Integer(GFX.TMapPoint(Position).Y);
              end
              else
              begin
                Slots^[ActorIndex].KindSpecificFirstWord :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateX) + Integer(GFX.TMapPoint(Position).X);
                Slots^[ActorIndex].KindSpecificSecondWord :=
                  (MAP.AirActorCruiseElevation -
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Integer(GFX.TMapPoint(Position).X),
                      Integer(GFX.TMapPoint(Position).Y))) - 1) * 9) div 24 +
                  Integer(GFX.TMapPoint(Position).Y) +
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateY);
                Slots^[ActorIndex].OriginTileX :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateX) + Integer(GFX.TMapPoint(Position).X);
                Slots^[ActorIndex].OriginTileY :=
                  SmallInt(EventSites[DUMMY.ReadBoundedStructureTileKind(GFX.TMapPoint(Position).X,
                    GFX.TMapPoint(Position).Y) -
                    MAP.FirstAirportTileKind].AlternateY) + Integer(GFX.TMapPoint(Position).Y);
              end;
          end;
          PairedActorIndex := ActorIndex + MAP.AirShadowActorSlotOffset;
          Slots^[ActorIndex].Kind := Byte(Kind);
          Slots^[ActorIndex].Position :=
            OBJEKT.GetNearestMapCorner(Slots^[ActorIndex].SpawnTargetPosition);
          Slots^[ActorIndex].PixelOffsetX := 0;
          Slots^[ActorIndex].PixelOffsetY := -5;
          Slots^[ActorIndex].UnusedSlotFlag := 1;
          Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[ActorIndex].Visible := 1;
          Slots^[ActorIndex].KindSpecificState := 0;
          Slots^[ActorIndex].KindSpecificValue := 0;
          Slots^[ActorIndex].SpriteIndex := (Slots^[ActorIndex].Kind - MAP.Airplane1ActorKind) * 8 + 107 +
            Integer(Slots^[ActorIndex].KindSpecificState);
          Slots^[ActorIndex].KindSpecificTailWord := MAP.AirActorCruiseElevation;
          Slots^[PairedActorIndex].Kind := Byte(Kind + 3);
          Slots^[PairedActorIndex].Position := Slots^[ActorIndex].Position;
          Slots^[PairedActorIndex].KindSpecificSelector := Slots^[ActorIndex].KindSpecificSelector;
          Slots^[PairedActorIndex].PixelOffsetX := 0;
          Slots^[PairedActorIndex].KindSpecificState := 0;
          Slots^[PairedActorIndex].SpriteIndex := (Slots^[ActorIndex].Kind - MAP.Airplane1ActorKind) * 8 + 131 +
            Integer(Slots^[ActorIndex].KindSpecificState);
          Slots^[PairedActorIndex].KindSpecificValue := 0;
          Slots^[PairedActorIndex].PixelOffsetY := 0;
          Slots^[PairedActorIndex].UnusedSlotFlag := 1;
          Slots^[PairedActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[PairedActorIndex].Visible := 1;
          {$IFDEF WIN32}Break{$ELSE}ActorIndex := MAP.LastAirActorSlot{$ENDIF};
        end
        else
        begin
          PairedActorIndex := ActorIndex + MAP.AirShadowActorSlotOffset;
          Slots^[ActorIndex].KindSpecificFirstWord := MAP.HelicopterStatePreTakeoffWait;
          Slots^[ActorIndex].Kind := Byte(Kind);
          Slots^[ActorIndex].Position := Position;
          Slots^[ActorIndex].UnusedSlotFlag := 1;
          Slots^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[ActorIndex].Visible := 1;
          Slots^[ActorIndex].KindSpecificSelector := Random(8);
          Slots^[ActorIndex].KindSpecificState := MAP.HelicopterWaitTicks;
          Slots^[ActorIndex].KindSpecificValue :=
            CoordinateFrameRanges[Slots^[ActorIndex].KindSpecificSelector].InitialFrame;
          Slots^[ActorIndex].SpriteIndex := 408;
          Slots^[ActorIndex].KindSpecificTailWord := 0;
          Slots^[PairedActorIndex].Kind := Byte(Kind + 1);
          Slots^[PairedActorIndex].Position := Slots^[ActorIndex].Position;
          Slots^[PairedActorIndex].KindSpecificSelector := Slots^[ActorIndex].KindSpecificSelector;
          Slots^[PairedActorIndex].PixelOffsetX := 0;
          Slots^[PairedActorIndex].KindSpecificState := 0;
          Slots^[PairedActorIndex].KindSpecificValue := 0;
          Slots^[PairedActorIndex].PixelOffsetY := 0;
          Slots^[PairedActorIndex].UnusedSlotFlag := 1;
          Slots^[PairedActorIndex].SkipOcclusionAndTileCleanup := 1;
          Slots^[PairedActorIndex].Visible := 1;
          UpdateHelicopterSpritesAndOffsets(ActorIndex);
{$IFNDEF WIN32}
          ActorIndex := MAP.LastAirActorSlot;
{$ENDIF}
          PrimaryActorTileStateMap^[Integer(GFX.TMapPoint(Position).X), Integer(GFX.TMapPoint(Position).Y)] := 1;
{$IFDEF WIN32}
          Break;
{$ENDIF}
        end;
end;

{ ADDRESS: ENGLISH 0x00122c04 }
{ ADDRESS: ERWEITERT 0x00122c04 }
{ ADDRESS: MAIN 0x00112c04 }
function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;
begin
  MAP.SpawnOriginPosition := OriginPosition;
  SpawnActorAtPosition({$IFDEF WIN32}GFX.PackTile(SpawnX, SpawnY){$ELSE}MAP.PLongIntValue(@SpawnX)^{$ENDIF}, ActorKind);
  if SpawnOriginLowWord = UnassignedSpawnOrigin then
    TrySpawnOriginLinkedActor := True
  else
    TrySpawnOriginLinkedActor := False;
end;

{ ADDRESS: ENGLISH 0x00122c3b }
{ ADDRESS: ERWEITERT 0x00122c3b }
{ ADDRESS: MAIN 0x00112c3b }
function RemoveFirstOriginLinkedActor(OriginY, OriginX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  RemoveFirstOriginLinkedActor := False;
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    with Slots^[ActorIndex] do
      case Kind of
        MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
        MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
        MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            ClearActorTransitionTileLayers(ActorIndex);
            RemoveActorSlot(ActorIndex);
            RemoveFirstOriginLinkedActor := True;
            PrimaryActorTileStateMap^[SignedTileX, SignedTileY] := EmptyActorTileState;
            {$IFDEF WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWater{$ENDIF};
          end;
        MAP.Surfer1ActorKind, MAP.Surfer2ActorKind:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            RemoveActorSlot(ActorIndex);
            RemoveFirstOriginLinkedActor := True;
            PrimaryActorTileStateMap^[SignedTileX, SignedTileY] := EmptyActorTileState;
            {$IFDEF WIN32}Break{$ELSE}ActorIndex := ActorSlotHighWater{$ENDIF};
          end;
      end;
end;

{ ADDRESS: ENGLISH 0x00122d2a }
{ ADDRESS: ERWEITERT 0x00122d2a }
{ ADDRESS: MAIN 0x00112d2a }
function RemoveOriginLinkedActors(OriginY, OriginX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  RemoveOriginLinkedActors := False;
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    with Slots^[ActorIndex] do
      case Kind of
        MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
        MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
        MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            ClearActorTransitionTileLayers(ActorIndex);
            RemoveActorSlot(ActorIndex);
            RemoveOriginLinkedActors := True;
          end;
        MAP.Surfer1ActorKind, MAP.Surfer2ActorKind:
          if (OriginX = OriginTileX) and (OriginY = OriginTileY) then
          begin
            PrimaryActorTileStateMap^[SignedTileX, SignedTileY] := EmptyActorTileState;
            RemoveActorSlot(ActorIndex);
            RemoveOriginLinkedActors := True;
          end;
      end;
end;

{ ADDRESS: ENGLISH 0x00122df2 }
{ ADDRESS: ERWEITERT 0x00122df2 }
{ ADDRESS: MAIN 0x00112df2 }
procedure RemoveActorSlot(ActorIndex: Word);
begin
  case Slots^[ActorIndex].Kind of
    MAP.Airplane1ActorKind, MAP.Airplane2ActorKind, MAP.Airplane3ActorKind, MAP.HelicopterActorKind:
      begin
        Slots^[ActorIndex].Kind := MAP.EmptyActorKind;
        Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].Kind := MAP.EmptyActorKind;
      end;
    MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
      MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
      MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
          Slots^[ActorIndex].OriginTileY] > 0 then
          Dec(PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
            Slots^[ActorIndex].OriginTileY]);
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
          Slots^[ActorIndex].OriginTileY] = 0 then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
            Slots^[ActorIndex].OriginTileY] := EmptyActorTileState;
        ClearActorTransitionTileLayers(ActorIndex);
      end;
    MAP.Surfer1ActorKind, MAP.Surfer2ActorKind:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
          Slots^[ActorIndex].OriginTileY] > 0 then
          Dec(PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
            Slots^[ActorIndex].OriginTileY]);
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
          Slots^[ActorIndex].OriginTileY] = 0 then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].OriginTileX,
            Slots^[ActorIndex].OriginTileY] := EmptyActorTileState;
      end;
  else
    if (Slots^[ActorIndex].Kind <> MAP.EmptyActorKind) and (Slots^[ActorIndex].SignedTileX > 0) and
      (Slots^[ActorIndex].SignedTileX < MAP.LastMapTileIndex) and
      (Slots^[ActorIndex].SignedTileY > 0) and
      (Slots^[ActorIndex].SignedTileY < MAP.LastMapTileIndex) then
    begin
      PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
        Slots^[ActorIndex].SignedTileY] := EmptyActorTileState;
      SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
        Slots^[ActorIndex].SignedTileY] := EmptyActorTileState;
    end;
  end;
  Slots^[ActorIndex].Kind := MAP.EmptyActorKind;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00123083 }
{ ADDRESS: ERWEITERT 0x00123083 }
{ ADDRESS: MAIN 0x00113083 }
procedure RecordActorSortEntry(ActorIndex: Word);
begin
  VisibleActorsPtr^[VisibleActorCount].ActorIndex := ActorIndex;
  VisibleActorsPtr^[VisibleActorCount].Key := SpriteRenderState.ScreenY;
end;

{ ADDRESS: ENGLISH 0x001230ba }
{ ADDRESS: ERWEITERT 0x001230ba }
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
        ScreenY := Integer(Slots^[ActorIndex].PixelOffsetY) + Integer(ProjectedPixelY) - 25 - ElevationPixelOffset;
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
        ScreenY := Integer(Slots^[ActorIndex].PixelOffsetY) + Integer(ProjectedPixelY) - 25 - ElevationPixelOffset;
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
          ElevationPixelOffset + (Integer(ViewportParityBias) shl 4);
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
          ElevationPixelOffset + ((1 - Integer(ViewportParityBias)) shl 4);
      end;
  end;
{$IFDEF PLUS}
  Inc(ScreenX, HDColumnInset * 32);
  Inc(ScreenY, HDRowInset * 16);
{$ENDIF}
end;
{$F+}

{$IFDEF WIN32}
{ The VCL may free a bitmap's DC once it has painted the bitmap, so handles kept across a repaint are stale. }
procedure RefreshMapCanvasHandles;
begin
{$IFDEF PLUS}
  if MAPRENDER.MapReady then
  begin
    MAP.MainMapCanvasHandle := MAPRENDER.FrameDC;
    Exit;
  end;
{$ENDIF}
  MAP.SharedBitmapSlots.BackgroundCanvasDC := MAP.SharedBitmapSlots.SceneBackgroundBitmap.Canvas.Handle;
  MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Canvas.Handle;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00123496 }
{ ADDRESS: ERWEITERT 0x00123496 }
{ ADDRESS: MAIN 0x00113496 }
procedure SaveActorBackgroundForDrawing(ActorIndex: Word);
var
  UnusedFrameWords: array[0..1] of Word;
  TileX, TileY: Integer;
begin
{$IFDEF PLUS}
  if not MAPRENDER.MapReady then
  begin
    MAP.SharedBitmapSlots.BackgroundCanvasDC := MAP.SharedBitmapSlots.SceneBackgroundBitmap.Canvas.Handle;
    MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Canvas.Handle;
  end;
{$ELSE}
  MAP.SharedBitmapSlots.BackgroundCanvasDC := MAP.SharedBitmapSlots.SceneBackgroundBitmap.Canvas.Handle;
  MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Canvas.Handle;
{$ENDIF}
  TileX := MAP.Slots^[ActorIndex].TileX;
  TileY := MAP.Slots^[ActorIndex].TileY;
  SpriteRenderState.BackgroundHeight :=
    MAP.ActorSpriteMetricsTablePtr^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedHeight;
  SpriteRenderState.BackgroundWidth :=
    MAP.ActorSpriteMetricsTablePtr^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedWidth;
  SpriteRenderState.BackgroundSourceX :=
    MAP.ActorSpriteMetricsTablePtr^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedSourceX;
  SpriteRenderState.BackgroundSourceY :=
    MAP.ActorSpriteMetricsTablePtr^[MAP.Slots^[ActorIndex].SpriteIndex].UnsignedSourceY;
  case MAP.Slots^[ActorIndex].Kind of
    MAP.PowerPlantActorKind, MAP.SewagePlantActorKind, MAP.ElephantActorKind, MAP.LionActorKind,
    MAP.ZooAnimal3ActorKind, MAP.ZooAnimal4ActorKind,
      MAP.ConstructionSiteActorKind, 39, 40, 41, MAP.HelicopterActorKind, MAP.HelicopterShadowActorKind, 48, 49, 50,
      51, 52, MAP.DiscoActorKind, 60, 61, 62, 63, 64, MAP.MissHolidayActorKind, 66, 67, 68, 69,
      MAP.FirstGolfActorKind, MAP.FirstGolfActorKind + 1, MAP.FirstGolfActorKind + 2, MAP.FirstGolfActorKind + 3,
      MAP.FirstGolfActorKind + 4, MAP.LastGolfActorKind, MAP.FirstTennisEventActorKind,
      MAP.FirstTennisEventActorKind + 1, MAP.FirstTennisEventActorKind + 2, MAP.LastTennisEventActorKind:
      begin
        MAP.ProjectedSlopeKind := GetRotatedSlopeKind(TileX, TileY);
        MAP.ElevationPixelOffset := Integer(GFX.GetMaxCellHeight(TileX, TileY)) * 9;
      end;
  else
    MAP.ProjectedCornerHeight := GetViewCornerHeightOrZero(TileX, TileY);
    MAP.ProjectedSlopeKind := GetRotatedSlopeKind(TileX, TileY);
    MAP.ElevationPixelOffset := (Integer(MAP.ProjectedCornerHeight) - 1) * 9 +
      DATEN.TerrainSlopeHeights[MAP.ProjectedSlopeKind];
    if ActorIndex = 0 then
      MAP.ElevationPixelOffset := (Integer(MAP.ProjectedCornerHeight) - 1) * 9;
  end;
  ProjectActorToScreenCoords(SpriteRenderState.ScreenX, SpriteRenderState.ScreenY, ActorIndex);
  MAP.Slots^[ActorIndex].UnusedSlotFlag := 0;
  MAP.Slots^[ActorIndex].ScreenLeft := SpriteRenderState.ScreenX;
  MAP.Slots^[ActorIndex].ScreenTop := SpriteRenderState.ScreenY;
  MAP.Slots^[ActorIndex].ScreenWidth := SpriteRenderState.BackgroundWidth;
  MAP.Slots^[ActorIndex].ScreenHeight := SpriteRenderState.BackgroundHeight;
{$IFDEF PLUS}
  if not MAPRENDER.MapReady then
    PLUSVIEW.MapSurfaceBlt(
      MAP.SharedBitmapSlots.BackgroundCanvasDC, SpriteRenderState.ScreenX,
      SpriteRenderState.ScreenY, SpriteRenderState.BackgroundWidth, SpriteRenderState.BackgroundHeight,
      MAP.MainMapCanvasHandle, SpriteRenderState.ScreenX, SpriteRenderState.ScreenY, SRCCOPY);
{$ELSE}
  WinProcs.BitBlt(
    MAP.SharedBitmapSlots.BackgroundCanvasDC, SpriteRenderState.ScreenX,
    SpriteRenderState.ScreenY, SpriteRenderState.BackgroundWidth, SpriteRenderState.BackgroundHeight,
    MAP.MainMapCanvasHandle, SpriteRenderState.ScreenX, SpriteRenderState.ScreenY, SRCCOPY);
{$ENDIF}
  if (MAP.Slots^[ActorIndex].Kind = MAP.Airplane1ActorKind) or
    (MAP.Slots^[ActorIndex].Kind = MAP.Airplane2ActorKind) or
    (MAP.Slots^[ActorIndex].Kind = MAP.Airplane3ActorKind) or
    (MAP.Slots^[ActorIndex].Kind = MAP.HelicopterActorKind) then
    SpriteRenderState.ScreenY := SpriteRenderState.ScreenY + 2000;
  if (MAP.Slots^[ActorIndex].Kind = MAP.AirplaneShadow1ActorKind) or
    (MAP.Slots^[ActorIndex].Kind = MAP.AirplaneShadow2ActorKind) or
    (MAP.Slots^[ActorIndex].Kind = MAP.AirplaneShadow3ActorKind) or
    (MAP.Slots^[ActorIndex].Kind = MAP.HelicopterShadowActorKind) then
    SpriteRenderState.ScreenY := SpriteRenderState.ScreenY + 1000;
  if Integer(ActorIndex) > LastReservedActorSlot then
    RecordActorSortEntry(ActorIndex);
end;

{$F-}
{ ADDRESS: ENGLISH 0x00123727 }
{ ADDRESS: ERWEITERT 0x00123727 }
{ ADDRESS: MAIN 0x00113727 }
procedure SortVisibleActorSlots;
var
  SortPass, EntryIndex: SmallInt;
  SavedSortKey: SmallInt;
  SavedActorIndex: Word;
  UnusedFrameWord: Word;
begin
{$IFDEF PLUS}
  for SortPass := 2 to VisibleActorCount do
  begin
    SavedSortKey := VisibleActorsPtr^[SortPass].Key;
    SavedActorIndex := VisibleActorsPtr^[SortPass].ActorIndex;
    EntryIndex := SortPass - 1;
    while (EntryIndex >= 1) and (VisibleActorsPtr^[EntryIndex].Key > SavedSortKey) do
    begin
      VisibleActorsPtr^[EntryIndex + 1] := VisibleActorsPtr^[EntryIndex];
      Dec(EntryIndex);
    end;
    VisibleActorsPtr^[EntryIndex + 1].Key := SavedSortKey;
    VisibleActorsPtr^[EntryIndex + 1].ActorIndex := SavedActorIndex;
  end;
{$ELSE}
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
{$ENDIF}
end;
{$F+}

{ ADDRESS: ENGLISH 0x0012385d }
{ ADDRESS: ERWEITERT 0x0012385d }
{ ADDRESS: MAIN 0x0011385d }
procedure CollectAndSortVisibleActors;
const
  FirstSortableActorSlot = LastReservedActorSlot + 1;
var
  ActorIndex: Word;
{$IFDEF PLUS}
  HighSlot: Word;
{$ENDIF}
begin
  VisibleActorCount := 0;
{$IFDEF PLUS}
  HighSlot := MAP.ActorSlotHighWater;
  if HighSlot >= MAP.FirstAirActorSlot then HighSlot := MAP.FirstAirActorSlot - 1;
  for ActorIndex := FirstSortableActorSlot to HighSlot do
    if (Slots^[ActorIndex].Kind <> MAP.EmptyActorKind) and (Slots^[ActorIndex].Visible = 1) then
      if DARSTELL.IsMapTileVisible(Slots^[ActorIndex].SignedTileX,
        Slots^[ActorIndex].SignedTileY) then
      begin
        Inc(VisibleActorCount);
        SaveActorBackgroundForDrawing(ActorIndex);
      end;
  for ActorIndex := MAP.FirstAirActorSlot to LastActorSlotIndex do
    if (Slots^[ActorIndex].Kind <> MAP.EmptyActorKind) and (Slots^[ActorIndex].Visible = 1) then
      if DARSTELL.IsMapTileVisible(Slots^[ActorIndex].SignedTileX,
        Slots^[ActorIndex].SignedTileY) then
      begin
        Inc(VisibleActorCount);
        SaveActorBackgroundForDrawing(ActorIndex);
      end;
{$ELSE}
  for ActorIndex := FirstSortableActorSlot to LastActorSlotIndex do
    if (Slots^[ActorIndex].Kind <> MAP.EmptyActorKind) and (Slots^[ActorIndex].Visible = 1) then
      if IsPackedPositionVisible(Slots^[ActorIndex].Position) = 1 then
      begin
        Inc(VisibleActorCount);
        SaveActorBackgroundForDrawing(ActorIndex);
      end;
{$ENDIF}
  SortVisibleActorSlots;
end;

{ ADDRESS: ENGLISH 0x001238c4 }
{ ADDRESS: ERWEITERT 0x001238c4 }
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

{$IFDEF PLUS}
procedure BitBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer; RasterOp: LongInt);
begin
  PLUSVIEW.MapSpriteBlt(DestDC, X, Y, W, H, SourceDC, SourceX, SourceY, RasterOp);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00123a19 }
{ ADDRESS: ERWEITERT 0x00123a19 }
{ ADDRESS: MAIN 0x00113a19 }
procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; DrawTerrainOcclusion: Byte;
  UnusedSpriteWord: Word; SpriteSourceMode, FirstOcclusionIndex: Byte);
var
  OcclusionIndex, UnusedFrameWord, SampleX, SampleY: Integer;
  SourceDC: HDC;
  Frame: Byte;
begin
  SampleX := TileX;
  SampleY := TileY;
{$IFDEF PLUS}
  if not MAPRENDER.AtlasesReady then
  begin
    GFX.CacheBitmapCanvasHandles;
    DARSTELL.RefreshMapAtlasHandles;
  end;
  if MAPRENDER.MapReady then
  begin
    MAPRENDER.EnsureFrameSynced;
    MAP.MainMapCanvasHandle := MAPRENDER.FrameDC;
  end
  else
    MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Canvas.Handle;
{$ELSE}
  GFX.CacheBitmapCanvasHandles;
  MAP.MainMapCanvasHandle := SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Canvas.Handle;
{$ENDIF}
  case DATEN.MapFacing of
    0:
      begin
        MAP.ProjectedTileColumn :=
          ((TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        MAP.ProjectedTileRow := (TileY - MAP.ViewportOriginYSigned) + (TileX - MAP.ViewportOriginXSigned);
      end;
    2:
      begin
        MAP.ProjectedTileColumn :=
          10 - (((TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500);
        MAP.ProjectedTileRow := 26 - ((TileY - MAP.ViewportOriginYSigned) + (TileX - MAP.ViewportOriginXSigned));
      end;
    3:
      begin
        MAP.ProjectedTileColumn :=
          ((TileX - MAP.ViewportOriginXSigned) + (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        MAP.ProjectedTileRow := (TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned);
        MAP.ProjectedTileColumn := 13 - MAP.ProjectedTileColumn;
      end;
    1:
      begin
        MAP.ProjectedTileColumn :=
          ((TileX - MAP.ViewportOriginXSigned) + (TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        MAP.ProjectedTileRow := (TileX - MAP.ViewportOriginXSigned) - (TileY - MAP.ViewportOriginYSigned);
        MAP.ProjectedTileRow := 19 - MAP.ProjectedTileRow;
      end;
  end;
{$IFDEF PLUS}
  Inc(MAP.ProjectedTileColumn, HDColumnInset div 2);
  Inc(MAP.ProjectedTileRow, HDRowInset);
{$ENDIF}
  case Slots^[SpriteOrActorIndex].Kind of
    MAP.PowerPlantActorKind, MAP.SewagePlantActorKind, MAP.ElephantActorKind, MAP.LionActorKind,
    MAP.ZooAnimal3ActorKind, MAP.ZooAnimal4ActorKind,
      MAP.ConstructionSiteActorKind, 39, 40, 41, MAP.HelicopterActorKind, MAP.HelicopterShadowActorKind, 48, 49, 50, 51,
        52,
      MAP.DiscoActorKind, 60, 61, 62, 63, 64, MAP.MissHolidayActorKind, 66, 67, 68, 69,
      MAP.FirstGolfActorKind, MAP.FirstGolfActorKind + 1, MAP.FirstGolfActorKind + 2, MAP.FirstGolfActorKind + 3,
      MAP.FirstGolfActorKind + 4, MAP.LastGolfActorKind, MAP.FirstTennisEventActorKind,
      MAP.FirstTennisEventActorKind + 1, MAP.FirstTennisEventActorKind + 2, MAP.LastTennisEventActorKind:
      begin
        MAP.ProjectedSlopeKind := GetRotatedSlopeKind(SampleX, SampleY);
        MAP.ElevationPixelOffset := GFX.GetMaxCellHeight(SampleX, SampleY) * 9;
      end;
  else
    MAP.ProjectedCornerHeight := GetViewCornerHeightOrZero(SampleX, SampleY);
    MAP.ProjectedSlopeKind := GetRotatedSlopeKind(SampleX, SampleY);
    MAP.ElevationPixelOffset :=
      (MAP.ProjectedCornerHeight - 1) * 9 + DATEN.TerrainSlopeHeights[MAP.ProjectedSlopeKind];
    if SpriteOrActorIndex = 0 then MAP.ElevationPixelOffset := (MAP.ProjectedCornerHeight - 1) * 9;
  end;
  SpriteRenderState.ClipX := SmallInt(Slots^[SpriteOrActorIndex].ScreenLeft);
  SpriteRenderState.ClipY := SmallInt(Slots^[SpriteOrActorIndex].ScreenTop);
  if Slots^[SpriteOrActorIndex].Kind <> MAP.FloatingValueActorKind then
  begin
    case SpriteSourceMode of
      0:
        begin
          if SpriteOrActorIndex = 9 then
            SpriteOrActorIndex :=
              Integer(MAP.GroundNumberTablePtr^[
                DATEN.ConstructionPreviewSprites.SpriteBase[SpriteOrActorIndex] +
                  GetRotatedSlopeKind(TileX, TileY)].FirstSprite)
          else if DUMMY.ReadBoundedStructureTileKind(TileX, TileY) <> EmptyStructureTileKind then
            SpriteOrActorIndex :=
              Integer(MAP.GroundNumberTablePtr^[
                DATEN.ConstructionPreviewSprites.SpriteBase[SpriteOrActorIndex] +
                  GetRotatedSlopeKind(TileX, TileY)].FirstSprite) +
              DUMMY.ReadBoundedTileVisualVariant(TileX, TileY) div
              MAP.TileRenderDefinitionsPtr^[DUMMY.ReadBoundedStructureTileKind(TileX,
                  TileY)].FramePeriod
          else
            SpriteOrActorIndex :=
              Integer(MAP.GroundNumberTablePtr^[
                DATEN.ConstructionPreviewSprites.SpriteBase[SpriteOrActorIndex] +
                  GetRotatedSlopeKind(TileX, TileY)].FirstSprite) +
              DUMMY.ReadBoundedTileVisualVariant(TileX, TileY);
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          SpriteRenderState.ClipHeight :=
            MAP.GraphicResources.GroundPositionsPtr^[MAP.SpriteDescriptorIndex].Height;
          SpriteRenderState.ClipWidth :=
            MAP.GraphicResources.GroundPositionsPtr^[MAP.SpriteDescriptorIndex].Width;
          SpriteRenderState.ClipSourceX :=
            MAP.GraphicResources.GroundPositionsPtr^[MAP.SpriteDescriptorIndex].ImageX;
          SpriteRenderState.ClipSourceY :=
            MAP.GraphicResources.GroundPositionsPtr^[MAP.SpriteDescriptorIndex].ImageY;
          SpriteRenderState.ClipMaskX :=
            MAP.GraphicResources.GroundPositionsPtr^[MAP.SpriteDescriptorIndex].MaskX;
          SpriteRenderState.ClipMaskY :=
            MAP.GraphicResources.GroundPositionsPtr^[MAP.SpriteDescriptorIndex].MaskY;
          SourceDC := MAP.GroundAtlasDC;
        end;
      1:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          SpriteRenderState.ClipHeight :=
            MAP.TerrainPositionTables.RoadPositionsPtr^[MAP.SpriteDescriptorIndex].Height;
          SpriteRenderState.ClipWidth :=
            MAP.TerrainPositionTables.RoadPositionsPtr^[MAP.SpriteDescriptorIndex].Width;
          SpriteRenderState.ClipSourceX :=
            MAP.TerrainPositionTables.RoadPositionsPtr^[MAP.SpriteDescriptorIndex].ImageX;
          SpriteRenderState.ClipSourceY :=
            MAP.TerrainPositionTables.RoadPositionsPtr^[MAP.SpriteDescriptorIndex].ImageY;
          SpriteRenderState.ClipMaskX :=
            MAP.TerrainPositionTables.RoadPositionsPtr^[MAP.SpriteDescriptorIndex].MaskX;
          SpriteRenderState.ClipMaskY :=
            MAP.TerrainPositionTables.RoadPositionsPtr^[MAP.SpriteDescriptorIndex].MaskY;
          SourceDC := MAP.GroundAtlasDC;
        end;
      2:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          SpriteRenderState.ClipHeight :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].Height;
          SpriteRenderState.ClipWidth :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].Width;
          SpriteRenderState.ClipSourceX :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceX;
          SpriteRenderState.ClipSourceY :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceY;
          SpriteRenderState.ClipMaskX :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskX;
          SpriteRenderState.ClipMaskY :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskY;
          Slots^[SpriteOrActorIndex].UnusedSlotFlag := 0;
          SourceDC := MAP.BitmapCanvases.Values[MAP.ActorSpriteMetricsTablePtr^[
            Slots^[SpriteOrActorIndex].SpriteIndex].SheetIndex];
        end;
      3:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          SpriteRenderState.ClipHeight :=
            MAP.TerrainPositionTables.RiverPositionsPtr^[MAP.SpriteDescriptorIndex].Height;
          SpriteRenderState.ClipWidth :=
            MAP.TerrainPositionTables.RiverPositionsPtr^[MAP.SpriteDescriptorIndex].Width;
          SpriteRenderState.ClipSourceX :=
            MAP.TerrainPositionTables.RiverPositionsPtr^[MAP.SpriteDescriptorIndex].ImageX;
          SpriteRenderState.ClipSourceY :=
            MAP.TerrainPositionTables.RiverPositionsPtr^[MAP.SpriteDescriptorIndex].ImageY;
          SpriteRenderState.ClipMaskX :=
            MAP.TerrainPositionTables.RiverPositionsPtr^[MAP.SpriteDescriptorIndex].MaskX;
          SpriteRenderState.ClipMaskY :=
            MAP.TerrainPositionTables.RiverPositionsPtr^[MAP.SpriteDescriptorIndex].MaskY;
          SourceDC := MAP.GroundAtlasDC;
        end;
      4:
        begin
          MAP.SpriteDescriptorIndex := SpriteOrActorIndex;
          SpriteRenderState.ClipHeight :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].Height;
          SpriteRenderState.ClipWidth :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].Width;
          SpriteRenderState.ClipSourceX :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceX;
          SpriteRenderState.ClipSourceY :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].SourceY;
          SpriteRenderState.ClipMaskX :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskX;
          SpriteRenderState.ClipMaskY :=
            MAP.ActorSpriteMetricsTablePtr^[Slots^[SpriteOrActorIndex].SpriteIndex].MaskY;
          SourceDC := MAP.BitmapCanvases.Values[MAP.ActorSpriteMetricsTablePtr^[
            Slots^[SpriteOrActorIndex].SpriteIndex].SheetIndex];
        end;
    end;
    BitBlt(
      MAP.MainMapCanvasHandle, SpriteRenderState.ClipX, SpriteRenderState.ClipY, SpriteRenderState.ClipWidth,
        SpriteRenderState.ClipHeight,
      SourceDC, SpriteRenderState.ClipMaskX, SpriteRenderState.ClipMaskY, SRCAND);
    BitBlt(
      MAP.MainMapCanvasHandle, SpriteRenderState.ClipX, SpriteRenderState.ClipY, SpriteRenderState.ClipWidth,
        SpriteRenderState.ClipHeight,
      SourceDC, SpriteRenderState.ClipSourceX, SpriteRenderState.ClipSourceY, SRCINVERT);
    if DrawTerrainOcclusion = 1 then
    begin
      if Slots^[SpriteOrActorIndex].Kind <> MAP.DiscoActorKind then
        for OcclusionIndex := 0 to 2 do
        begin
          SampleX := OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileX + TileX;
          SampleY := OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileY + TileY;
          if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and
            (SampleY < MAP.LastMapTileIndex) then
          begin
            SpriteRenderState.Kind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
            if SpriteRenderState.Kind < 254 then
            begin
              Frame := DARSTELL.RotateTileKindAndFrame(SpriteRenderState.Kind,
                DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
              SpriteRenderState.Pattern := MAP.TileRenderDefinitionsPtr^[SpriteRenderState.Kind].FirstObjectIndex +
                Frame mod MAP.TileRenderDefinitionsPtr^[SpriteRenderState.Kind].FramePeriod;
              if (DUMMY.ReadBoundedTerrainSlopeKind(SampleX, SampleY) <> FlatTerrainSlopeKind) and
                (MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].Behind = 1) then
              begin
                SpriteRenderState.Height := GFX.GetMaxCellHeight(SampleX, SampleY);
                SpriteRenderState.DrawHeight := DATEN.ConstructionPreviewSprites.Height;
                SpriteRenderState.MaskX := DATEN.ConstructionPreviewSprites.MaskX;
                SpriteRenderState.MaskY := DATEN.ConstructionPreviewSprites.MaskY;
                SpriteRenderState.SourceX := DATEN.ConstructionPreviewSprites.SourceX;
                SpriteRenderState.SourceY := DATEN.ConstructionPreviewSprites.SourceY;
                SpriteRenderState.Width := DATEN.ConstructionPreviewSprites.Width;
                SpriteRenderState.OffsetX := DATEN.ConstructionPreviewSprites.OffsetX;
                case DATEN.MapFacing of
                  0:
                    begin
                      SpriteRenderState.Left :=
                        MAP.ProjectedTileColumn * 64 +
                        (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX + (MAP.ProjectedTileRow and
                          1)) * 32;
                      SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                        MAP.ProjectedTileRow) * 16;
                      SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX +
                        Integer(MAP.ViewportParityBias) * 32;
                    end;
                  2:
                    begin
                      SpriteRenderState.Left :=
                        MAP.ProjectedTileColumn * 64 +
                        (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX - (MAP.ProjectedTileRow and
                          1)) * 32;
                      SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                        MAP.ProjectedTileRow) * 16;
                      SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX -
                        Integer(MAP.ViewportParityBias) * 32;
                    end;
                  3:
                    begin
                      SpriteRenderState.Left :=
                        MAP.ProjectedTileColumn * 64 +
                        (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX - (MAP.ProjectedTileRow and
                          1)) * 32;
                      SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                        MAP.ProjectedTileRow) * 16;
                      SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX;
                      SpriteRenderState.BaseY := Integer(MAP.ViewportParityBias) * 16 + SpriteRenderState.BaseY;
                    end;
                  1:
                    begin
                      SpriteRenderState.Left :=
                        MAP.ProjectedTileColumn * 64 +
                        (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX +
                          (1 - (MAP.ProjectedTileRow and 1))) * 32;
                      SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                        MAP.ProjectedTileRow) * 16;
                      SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX;
                      SpriteRenderState.BaseY := (1 - Integer(MAP.ViewportParityBias)) * 16 + SpriteRenderState.BaseY;
                    end;
                end;
                SpriteRenderState.Elevation :=
                  (SpriteRenderState.Height - 1) * 9 + DATEN.ConstructionPreviewSprites.HeightBias;
                SpriteRenderState.Top := SpriteRenderState.BaseY - SpriteRenderState.Elevation - 25;
                if (SpriteRenderState.ClipHeight + SpriteRenderState.ClipY > SpriteRenderState.Top) and
                  (SpriteRenderState.ClipX + SpriteRenderState.ClipWidth > SpriteRenderState.Left) and
                  (SpriteRenderState.Left + SpriteRenderState.Width > SpriteRenderState.ClipX) then
                begin
                  if SpriteRenderState.Left > SpriteRenderState.ClipX then
                    SpriteRenderState.Width := SpriteRenderState.ClipWidth - (SpriteRenderState.Left -
                      SpriteRenderState.ClipX)
                  else if SpriteRenderState.Left + SpriteRenderState.Width < SpriteRenderState.ClipX +
                    SpriteRenderState.ClipWidth then
                  begin
                    SpriteRenderState.Width :=
                      SpriteRenderState.Width + SpriteRenderState.Left - SpriteRenderState.ClipX;
                    SpriteRenderState.MaskX :=
                      SpriteRenderState.MaskX + SpriteRenderState.ClipX - SpriteRenderState.Left;
                    SpriteRenderState.SourceX := SpriteRenderState.SourceX + SpriteRenderState.ClipX -
                      SpriteRenderState.Left;
                    SpriteRenderState.Left := SpriteRenderState.ClipX;
                  end
                  else
                  begin
                    SpriteRenderState.MaskX :=
                      SpriteRenderState.MaskX + SpriteRenderState.ClipX - SpriteRenderState.Left;
                    SpriteRenderState.SourceX := SpriteRenderState.SourceX + SpriteRenderState.ClipX -
                      SpriteRenderState.Left;
                    SpriteRenderState.Width := SpriteRenderState.ClipWidth;
                    SpriteRenderState.Left := SpriteRenderState.ClipX;
                  end;
                  if SpriteRenderState.Top > SpriteRenderState.ClipY then
                    SpriteRenderState.DrawHeight := SpriteRenderState.ClipHeight - (SpriteRenderState.Top -
                      SpriteRenderState.ClipY)
                  else
                  begin
                    SpriteRenderState.DrawHeight := SpriteRenderState.ClipHeight;
                    SpriteRenderState.MaskY :=
                      SpriteRenderState.MaskY + SpriteRenderState.ClipY - SpriteRenderState.Top;
                    SpriteRenderState.SourceY :=
                      SpriteRenderState.SourceY + SpriteRenderState.ClipY - SpriteRenderState.Top;
                    SpriteRenderState.Top := SpriteRenderState.ClipY;
                  end;
                  BitBlt(
                    MAP.MainMapCanvasHandle, SpriteRenderState.Left, SpriteRenderState.Top, SpriteRenderState.Width,
                      SpriteRenderState.DrawHeight,
                    MAP.HouseAtlasDC, SpriteRenderState.MaskX, SpriteRenderState.MaskY, SRCAND);
                  BitBlt(
                    MAP.MainMapCanvasHandle, SpriteRenderState.Left, SpriteRenderState.Top, SpriteRenderState.Width,
                      SpriteRenderState.DrawHeight,
                    MAP.HouseAtlasDC, SpriteRenderState.SourceX, SpriteRenderState.SourceY, SRCINVERT);
                end;
              end;
            end;
          end;
        end;
      for OcclusionIndex := FirstOcclusionIndex to 29 do
      begin
        SampleX := OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileX + TileX;
        SampleY := OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileY + TileY;
        if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and
          (SampleY < MAP.LastMapTileIndex) then
        begin
          SpriteRenderState.Kind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
          if SpriteRenderState.Kind < 254 then
          begin
            Frame := DARSTELL.RotateTileKindAndFrame(SpriteRenderState.Kind,
              DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
            SpriteRenderState.Pattern := MAP.TileRenderDefinitionsPtr^[SpriteRenderState.Kind].FirstObjectIndex +
              Frame mod MAP.TileRenderDefinitionsPtr^[SpriteRenderState.Kind].FramePeriod;
            if (MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].Occlusion <> 1) and
              not ((Slots^[SpriteOrActorIndex].Kind >= MAP.FirstRoadTrafficActorKind) and
                (Slots^[SpriteOrActorIndex].Kind <= MAP.LastRoadTrafficActorKind) and
                (MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].Occlusion = 2)) then
            begin
              SpriteRenderState.Height := GFX.GetMaxCellHeight(SampleX, SampleY);
              SpriteRenderState.Sheet :=
                SmallInt(MAP.TileRenderDefinitionsPtr^[SpriteRenderState.Kind].ObjectSheetIndex);
              SpriteRenderState.DrawHeight := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].Height;
              SpriteRenderState.MaskX := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].AndX;
              SpriteRenderState.MaskY := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].AndY;
              SpriteRenderState.SourceX := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].XorX;
              SpriteRenderState.SourceY := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].XorY;
              SpriteRenderState.Width := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].Width;
              SpriteRenderState.OffsetX := MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].ShiftX;
              case DATEN.MapFacing of
                0:
                  begin
                    SpriteRenderState.Left :=
                      MAP.ProjectedTileColumn * 64 +
                      (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX + (MAP.ProjectedTileRow and 1)) * 32;
                    SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                      MAP.ProjectedTileRow) * 16;
                    SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX +
                      Integer(MAP.ViewportParityBias) * 32;
                  end;
                2:
                  begin
                    SpriteRenderState.Left :=
                      MAP.ProjectedTileColumn * 64 +
                      (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX - (MAP.ProjectedTileRow and 1)) * 32;
                    SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                      MAP.ProjectedTileRow) * 16;
                    SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX -
                      Integer(MAP.ViewportParityBias) * 32;
                  end;
                3:
                  begin
                    SpriteRenderState.Left :=
                      MAP.ProjectedTileColumn * 64 +
                      (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX - (MAP.ProjectedTileRow and 1)) * 32;
                    SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                      MAP.ProjectedTileRow) * 16;
                    SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX;
                    SpriteRenderState.BaseY := Integer(MAP.ViewportParityBias) * 16 + SpriteRenderState.BaseY;
                  end;
                1:
                  begin
                    SpriteRenderState.Left :=
                      MAP.ProjectedTileColumn * 64 +
                      (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridX +
                        (1 - (MAP.ProjectedTileRow and 1))) * 32;
                    SpriteRenderState.BaseY := (OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].GridY +
                      MAP.ProjectedTileRow) * 16;
                    SpriteRenderState.Left := SpriteRenderState.Left + SpriteRenderState.OffsetX;
                    SpriteRenderState.BaseY := (1 - Integer(MAP.ViewportParityBias)) * 16 + SpriteRenderState.BaseY;
                  end;
              end;
              SpriteRenderState.Elevation :=
                (SpriteRenderState.Height - 1) * 9 + MAP.BuildingPositionsPtr^[SpriteRenderState.Pattern].Lift;
              SpriteRenderState.Top := SpriteRenderState.BaseY - SpriteRenderState.Elevation - 25;
              if (SpriteRenderState.ClipHeight + SpriteRenderState.ClipY > SpriteRenderState.Top) and
                (SpriteRenderState.ClipX + SpriteRenderState.ClipWidth > SpriteRenderState.Left) and
                (SpriteRenderState.Left + SpriteRenderState.Width > SpriteRenderState.ClipX) then
              begin
                if SpriteRenderState.Left > SpriteRenderState.ClipX then
                begin
                  if SpriteRenderState.Left + SpriteRenderState.Width < SpriteRenderState.ClipX +
                    SpriteRenderState.ClipWidth then
                  begin
                    { Already inside the clip. }
                  end
                  else
                    SpriteRenderState.Width := SpriteRenderState.ClipWidth - (SpriteRenderState.Left -
                      SpriteRenderState.ClipX);
                end
                else if SpriteRenderState.Left + SpriteRenderState.Width < SpriteRenderState.ClipX +
                  SpriteRenderState.ClipWidth then
                begin
                  SpriteRenderState.Width := SpriteRenderState.Width + SpriteRenderState.Left - SpriteRenderState.ClipX;
                  SpriteRenderState.MaskX := SpriteRenderState.MaskX + SpriteRenderState.ClipX - SpriteRenderState.Left;
                  SpriteRenderState.SourceX :=
                    SpriteRenderState.SourceX + SpriteRenderState.ClipX - SpriteRenderState.Left;
                  SpriteRenderState.Left := SpriteRenderState.ClipX;
                end
                else
                begin
                  SpriteRenderState.MaskX := SpriteRenderState.MaskX + SpriteRenderState.ClipX - SpriteRenderState.Left;
                  SpriteRenderState.SourceX :=
                    SpriteRenderState.SourceX + SpriteRenderState.ClipX - SpriteRenderState.Left;
                  SpriteRenderState.Width := SpriteRenderState.ClipWidth;
                  SpriteRenderState.Left := SpriteRenderState.ClipX;
                end;
                if SpriteRenderState.Top > SpriteRenderState.ClipY then
                begin
                  if SpriteRenderState.Top + SpriteRenderState.DrawHeight < SpriteRenderState.ClipY +
                    SpriteRenderState.ClipHeight then
                  begin
                    { Already inside the clip. }
                  end
                  else
                    SpriteRenderState.DrawHeight := SpriteRenderState.ClipHeight - (SpriteRenderState.Top -
                      SpriteRenderState.ClipY);
                end
                else if SpriteRenderState.Top + SpriteRenderState.DrawHeight < SpriteRenderState.ClipY +
                  SpriteRenderState.ClipHeight then
                begin
                  SpriteRenderState.DrawHeight := SpriteRenderState.DrawHeight + SpriteRenderState.Top -
                    SpriteRenderState.ClipY;
                  SpriteRenderState.MaskY := SpriteRenderState.MaskY + SpriteRenderState.ClipY - SpriteRenderState.Top;
                  SpriteRenderState.SourceY :=
                    SpriteRenderState.SourceY + SpriteRenderState.ClipY - SpriteRenderState.Top;
                  SpriteRenderState.Top := SpriteRenderState.ClipY;
                end
                else
                begin
                  SpriteRenderState.DrawHeight := SpriteRenderState.ClipHeight;
                  SpriteRenderState.MaskY := SpriteRenderState.MaskY + SpriteRenderState.ClipY - SpriteRenderState.Top;
                  SpriteRenderState.SourceY :=
                    SpriteRenderState.SourceY + SpriteRenderState.ClipY - SpriteRenderState.Top;
                  SpriteRenderState.Top := SpriteRenderState.ClipY;
                end;
                BitBlt(
                  MAP.MainMapCanvasHandle, SpriteRenderState.Left, SpriteRenderState.Top, SpriteRenderState.Width,
                    SpriteRenderState.DrawHeight,
                  MAP.BitmapCanvases.Values[SpriteRenderState.Sheet], SpriteRenderState.MaskX, SpriteRenderState.MaskY,
                    SRCAND);
                BitBlt(
                  MAP.MainMapCanvasHandle, SpriteRenderState.Left, SpriteRenderState.Top, SpriteRenderState.Width,
                    SpriteRenderState.DrawHeight,
                  MAP.BitmapCanvases.Values[SpriteRenderState.Sheet], SpriteRenderState.SourceX,
                    SpriteRenderState.SourceY, SRCINVERT);
              end;
            end;
          end;
        end;
      end;
    end;
  end
  else
    GFX.DrawBitmapText(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild, GFX.FontTitle, SpriteRenderState.ClipX,
      SpriteRenderState.ClipY,
      100, 0, TextAlignLeft, GFX.FormatScaledInteger(Slots^[SpriteOrActorIndex].KindSpecificValue) +
        ' ' + MAP.SharedTextPointers.CurrencyTextPtr^);
end;

{ ADDRESS: ENGLISH 0x00124ae2 }
{ ADDRESS: ERWEITERT 0x00124ae2 }
{ ADDRESS: MAIN 0x00114ae2 }
function HasActorSpawnConflict(TileY, TileX, Kind, ExcludeActorIndex: Word): Boolean;
var
  ActorIndex: Integer;
begin
  HasActorSpawnConflict := False;
  case Kind of
    MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
      MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
      MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
      begin
        if (PrimaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) or
          (SecondaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) then
          HasActorSpawnConflict := True;
      end
  else
    for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
      if (Slots^[ActorIndex].Kind = Kind) and (Slots^[ActorIndex].TileX = TileX) and
        (Slots^[ActorIndex].TileY = TileY) then
        HasActorSpawnConflict := True;
  end;
end;

{ ADDRESS: ENGLISH 0x00124b93 }
{ ADDRESS: ERWEITERT 0x00124b93 }
{ ADDRESS: MAIN 0x00114b93 }
function HasAnyActorAtTile(TileY, TileX: Word): Boolean;
var
  ActorIndex: Integer;
begin
  HasAnyActorAtTile := False;
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    if (Slots^[ActorIndex].Kind <> MAP.EmptyActorKind) and (Slots^[ActorIndex].TileX = TileX) and
      (Slots^[ActorIndex].TileY = TileY) then
      HasAnyActorAtTile := True;
end;

{ ADDRESS: ENGLISH 0x00124bfa }
{ ADDRESS: ERWEITERT 0x00124bfa }
{ ADDRESS: MAIN 0x00114bfa }
function GetRotatedSlopeKind(TileX, TileY: Word): Byte;
begin
  GetRotatedSlopeKind :=
    SlopeRotationTablePtr^[MapFacing, DUMMY.ReadBoundedTerrainSlopeKind(TileX, TileY)];
end;

{ ADDRESS: ENGLISH 0x00124c27 }
{ ADDRESS: ERWEITERT 0x00124c27 }
{ ADDRESS: MAIN 0x00114c27 }
function GetViewCornerHeightOrZero(TileX, TileY: Word): Byte;
begin
  if GFX.IsValidMapPoint(Integer(TileX), Integer(TileY)) then
    GetViewCornerHeightOrZero := DARSTELL.GetViewCornerHeight(Integer(TileX), Integer(TileY))
  else
    GetViewCornerHeightOrZero := 0;
end;

{ ADDRESS: ENGLISH 0x00124c55 }
{ ADDRESS: ERWEITERT 0x00124c55 }
{ ADDRESS: MAIN 0x00114c55 }
procedure UpdateRoadTrafficSpriteOffsets(ActorIndex: Word);
var
  TerrainKind: Integer;
begin
  Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
      ActorFrameTable^[Slots^[ActorIndex].KindSpecificState,
        Word(Slots^[ActorIndex].KindSpecificValue)].Direction] +
    155 + (Integer(Slots^[ActorIndex].Kind) - MAP.FirstRoadTrafficActorKind) * 8;
  ActorSpriteHalfWidth :=
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  MAP.SpriteHalfHeight :=
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Height div 2;
  Slots^[ActorIndex].PixelOffsetX :=
    Integer(ActorFrameTable^[FacingFrameRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificState],
        Word(Slots^[ActorIndex].KindSpecificValue)].PixelOffsetX) - Integer(ActorSpriteHalfWidth);
  Slots^[ActorIndex].PixelOffsetY :=
    Integer(ActorFrameTable^[FacingFrameRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificState],
        Word(Slots^[ActorIndex].KindSpecificValue)].PixelOffsetY) - MAP.SpriteHalfHeight;
  TerrainKind := ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX,
    Slots^[ActorIndex].SignedTileY);
  if (TerrainKind = MAP.FirstBridgeSpanTerrainKind + 1) or (TerrainKind = MAP.FirstBridgeSpanTerrainKind + 2) or
    (TerrainKind = MAP.FirstBridgeSpanTerrainKind + 4) or (TerrainKind = MAP.FirstBridgeSpanTerrainKind + 5) then
    Slots^[ActorIndex].PixelOffsetY := Slots^[ActorIndex].PixelOffsetY - 9;
end;

{ ADDRESS: ENGLISH 0x00124e18 }
{ ADDRESS: ERWEITERT 0x00124e18 }
{ ADDRESS: MAIN 0x00114e18 }
function MatchesActorStepTerrain(Direction: Byte; ActorIndex: Word): Boolean;
begin
  if (DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
        Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) < MAP.FirstRoadTerrainKind) or
    ((DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) > MAP.LastRiverBridgeTerrainKind) and
      (DUMMY.ReadBoundedStructureTileKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) <> MAP.RiverBridgeTileKind) and
      (DUMMY.ReadBoundedStructureTileKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) <> MAP.BridgeSpanTileKind)) then
    MatchesActorStepTerrain := False
  else
    MatchesActorStepTerrain := True;
end;

{ ADDRESS: ENGLISH 0x00124f4f }
{ ADDRESS: ERWEITERT 0x00124f4f }
{ ADDRESS: MAIN 0x00114f4f }
function NextTileMatchesAnyLayerState(Direction, ActorIndex: Word;
  State1, State2, State3, State4, State5, State6: Byte): Boolean;
begin
  NextTileMatchesAnyLayerState := False;
  if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
    Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = MAP.EmptyActorTileState then
  begin
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State1 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State2 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State3 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State4 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State5 then
      NextTileMatchesAnyLayerState := True;
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State6 then
      NextTileMatchesAnyLayerState := True;
  end;
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
    Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = MAP.EmptyActorTileState then
  begin
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State1 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State2 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State3 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State4 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State5 then
      NextTileMatchesAnyLayerState := True;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
      Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = State6 then
      NextTileMatchesAnyLayerState := True;
  end;
end;

{ ADDRESS: ENGLISH 0x00125386 }
{ ADDRESS: ERWEITERT 0x00125386 }
{ ADDRESS: MAIN 0x00115386 }
function IsNextActorStepBlocked(Direction, ActorIndex: Word): Boolean;
var
  UnusedFrameWord: Word;
begin
  IsNextActorStepBlocked := False;
  if (PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
        Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] <> MAP.EmptyActorTileState) or
    (SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
        Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] <> MAP.EmptyActorTileState) then
    case Slots^[ActorIndex].KindSpecificState of
      0, 9, 10, 12, 16, 22:
        if (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 18) or
          (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 33) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 6, 17, 23) then
            IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 1, 5, 11, 13, 17, 23) then
          IsNextActorStepBlocked := True;
      1, 5, 6, 13, 17, 23:
        if (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 20) or
          (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 35) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 10, 16, 22) then
            IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 0, 7, 9, 12, 16, 22) then
          IsNextActorStepBlocked := True;
      2, 4, 11, 14, 19, 21:
        if (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 19) or
          (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 34) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 8, 18, 20) then IsNextActorStepBlocked :=
            True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 3, 5, 7, 15, 18, 20) then
          IsNextActorStepBlocked := True;
      3, 7, 8, 15, 18, 20:
        if (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 17) or
          (ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) = 32) then
        begin
          if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 4, 19, 21) then
            IsNextActorStepBlocked := True;
        end
        else if not NextTileMatchesAnyLayerState(Direction, ActorIndex, 2, 9, 11, 14, 19, 21) then
          IsNextActorStepBlocked := True;
    end;
end;

{ ADDRESS: ENGLISH 0x0012571e }
{ ADDRESS: ERWEITERT 0x0012571e }
{ ADDRESS: MAIN 0x0011571e }
procedure ClearActorTileLayers(ActorIndex: Word);
begin
  { kept: the two conditional clears are overwritten below; dropping them changes the generated code. }
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
    Slots^[ActorIndex].KindSpecificState then
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
    Slots^[ActorIndex].KindSpecificState then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
end;

{ ADDRESS: ENGLISH 0x00125841 }
{ ADDRESS: ERWEITERT 0x00125841 }
{ ADDRESS: MAIN 0x00115841 }
procedure ClearActorTransitionTileLayers(ActorIndex: Word);
begin
  { kept: in each arm the two conditional clears are overwritten; dropping them changes the generated code. }
  case ActorFrameTable^[Slots^[ActorIndex].KindSpecificState,
    Word(Slots^[ActorIndex].KindSpecificValue)].StepAction of
    10:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] =
          Slots^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] =
          Slots^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX + 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
      end;
    11:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] =
          Slots^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] =
          Slots^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX - 1, Slots^[ActorIndex].TileY] := EmptyActorTileState;
      end;
    12:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] =
          Slots^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] =
          Slots^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY - 1] := EmptyActorTileState;
      end;
    13:
      begin
        if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] =
          Slots^[ActorIndex].KindSpecificState then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
        if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] =
          Slots^[ActorIndex].KindSpecificState then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
        PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
        SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY + 1] := EmptyActorTileState;
      end;
  else
    if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
      Slots^[ActorIndex].KindSpecificState then
      PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
      Slots^[ActorIndex].KindSpecificState then
      SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
  end;
end;

{ ADDRESS: ENGLISH 0x00125e73 }
{ ADDRESS: ERWEITERT 0x00125e73 }
{ ADDRESS: MAIN 0x00115e73 }
procedure PlaceActorStateInTileLayer(ActorIndex: Word);
begin
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState then
    PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := Slots^[ActorIndex].LayerValue
  else if SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := Slots^[ActorIndex].LayerValue;
end;

{ ADDRESS: ENGLISH 0x00125f3e }
{ ADDRESS: ERWEITERT 0x00125f3e }
{ ADDRESS: MAIN 0x00115f3e }
procedure ReserveNextActorTileState(ActorIndex, Direction: Word);
var
  UnusedFrameWord: Word;
begin
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
    Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = MAP.EmptyActorTileState then
    case Direction of
      0:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveX;
      1:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeX;
      2:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeY;
      3:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveY;
    end
  else if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
    Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] = MAP.EmptyActorTileState then
    case Direction of
      0:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveX;
      1:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeX;
      2:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathNegativeY;
      3:
        if DUMMY.ReadBoundedTerrainBaseKind(Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
          Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) >= MAP.FirstRoadTerrainKind then
          SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
              Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y] :=
            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(
                Slots^[ActorIndex].SignedTileX + CardinalDirectionDeltas[Direction].X,
                Slots^[ActorIndex].SignedTileY + CardinalDirectionDeltas[Direction].Y) -
              MAP.FirstRoadTerrainKind].NextPathPositiveY;
    end;
  PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
    Slots^[ActorIndex].SignedTileY] := EmptyActorTileState;
  SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
    Slots^[ActorIndex].SignedTileY] := EmptyActorTileState;
  { kept: both layers hold 255 here, so this test only rewrites 255; dropping it changes the generated code. }
  if PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX, Slots^[ActorIndex].SignedTileY] =
    Slots^[ActorIndex].KindSpecificState then
    PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
      Slots^[ActorIndex].SignedTileY] := EmptyActorTileState
  else if SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
      Slots^[ActorIndex].SignedTileY] =
    Slots^[ActorIndex].KindSpecificState then
    SecondaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
      Slots^[ActorIndex].SignedTileY] := EmptyActorTileState;
end;

{ ADDRESS: ENGLISH 0x00126769 }
{ ADDRESS: ERWEITERT 0x00126769 }
{ ADDRESS: MAIN 0x00116769 }
procedure UpdateActorMotionForTerrain(ActorIndex, MotionState, Direction: Word);
begin
  if not MatchesActorStepTerrain(Direction, ActorIndex) then
    case MotionState of
      5, 7, 9, 11:
        if Random(100) < 60 then
        begin
          ClearActorTileLayers(ActorIndex);
          Slots^[ActorIndex].KindSpecificState := MotionState;
          PlaceActorStateInTileLayer(ActorIndex);
        end;
    else
      ClearActorTileLayers(ActorIndex);
      Slots^[ActorIndex].KindSpecificState := MotionState;
      PlaceActorStateInTileLayer(ActorIndex);
    end
  else if ((PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState) and
      (SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
        Slots^[ActorIndex].KindSpecificState)) or
    ((SecondaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] = EmptyActorTileState) and
      (PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] =
        Slots^[ActorIndex].KindSpecificState)) then
    if Random(100) < 50 then
    begin
      ClearActorTileLayers(ActorIndex);
      Slots^[ActorIndex].KindSpecificState := MotionState;
      PlaceActorStateInTileLayer(ActorIndex);
    end;
end;

{ ADDRESS: ENGLISH 0x001268f1 }
{ ADDRESS: ERWEITERT 0x001268f1 }
{ ADDRESS: MAIN 0x001168f1 }
procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);
begin
{$IFDEF PLUS}
  if LANSOUND.HeardHere then
{$ENDIF}
  if Random(100) = 1 then
    RemoveActorSlot(ActorIndex);
  case Slots^[ActorIndex].Kind of
    MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
      case Random(3) of
        0: PlaySoundEffect(SoundChikli);
        1: PlaySoundEffect(SoundBicycle);
        2: PlaySoundEffect(SoundEffect2Alias);
      end;
    MAP.FirstRoadTrafficActorKind: PlaySoundEffect(SoundHorn3);
    MAP.FirstRoadTrafficActorKind + 1: PlaySoundEffect(SoundEffect3Alias);
    MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3: PlaySoundEffect(SoundHorn);
  end;
end;

{ ADDRESS: ENGLISH 0x00126975 }
{ ADDRESS: ERWEITERT 0x00126975 }
{ ADDRESS: MAIN 0x00116975 }
procedure ClearTileActorsAndSpawnDemolition(TileY, TileX: Integer);
var
  SlotIndex: Word;
  Origin: GFX.TMapPoint;
  CellY, CellX: Integer;
  OffsetX, OffsetY: Integer;
{$IFNDEF WIN32}
  PackedTile: LongInt absolute TileX;
  PackedCell: LongInt absolute CellX;
{$ENDIF}
begin
  for SlotIndex := LastReservedActorSlot + 1 to LastActorSlotIndex do
    if (Slots^[SlotIndex].SignedTileX = TileX) and
      (Slots^[SlotIndex].SignedTileY = TileY) then
      RemoveActorSlot(SlotIndex);
  if (ReadBoundedStructureTileKind(TileX, TileY) < EmptyStructureTileKind) and
    (ReadBoundedStructureTileKind(TileX, TileY) <> PalmTreeTileKind) then
  begin
    GFX.NormalizeMapPoint({$IFDEF WIN32}GFX.PackTile(TileX, TileY){$ELSE}PackedTile{$ENDIF}, Origin);
    PreviewKind := ReadBoundedStructureTileKind(Origin.X, Origin.Y);
    for OffsetX := 0 to TileRenderDefinitionsPtr^[PreviewKind].Width - 1 do
      for OffsetY := 0 to TileRenderDefinitionsPtr^[PreviewKind].Height - 1 do
      begin
        CellX := Integer(Origin.X) + OffsetX;
        CellY := Integer(Origin.Y) + OffsetY;
        SpawnActorAtPosition({$IFDEF WIN32}GFX.PackTile(CellX, CellY){$ELSE}PackedCell{$ENDIF},
          MAP.DemolitionActorKind);
        PrimaryActorTileStateMap^[CellX, CellY] := EmptyActorTileState;
        SecondaryActorTileStateMap^[CellX, CellY] := EmptyActorTileState;
        for SlotIndex := LastReservedActorSlot + 1 to LastActorSlotIndex do
          if (Slots^[SlotIndex].SignedTileX = Integer(Origin.X) + OffsetX) and
            (Slots^[SlotIndex].SignedTileY = Integer(Origin.Y) + OffsetY) then
            case Slots^[SlotIndex].Kind of
              { kept: this label order is the native compare order; sorting the labels changes the generated code. }
              MAP.Airplane1ActorKind, MAP.AirplaneShadow1ActorKind,
              MAP.Airplane2ActorKind, MAP.AirplaneShadow2ActorKind,
              MAP.Airplane3ActorKind, MAP.AirplaneShadow3ActorKind:
                if Slots^[SlotIndex].SkipOcclusionAndTileCleanup = 0 then
                begin
                  Slots^[SlotIndex].Kind := MAP.EmptyActorKind;
                  PrimaryActorTileStateMap^[Slots^[SlotIndex].SignedTileX,
                    Slots^[SlotIndex].SignedTileY] := EmptyActorTileState;
                  SecondaryActorTileStateMap^[Slots^[SlotIndex].SignedTileX,
                    Slots^[SlotIndex].SignedTileY] := EmptyActorTileState;
                end;
              { kept: this label order is the native compare order; sorting the labels changes the generated code. }
              MAP.ExplosionActorKind, MAP.DemolitionActorKind, MAP.FloatingValueActorKind: ;
            else
              Slots^[SlotIndex].Kind := MAP.EmptyActorKind;
            end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00126bac }
{ ADDRESS: ERWEITERT 0x00126bac }
{ ADDRESS: MAIN 0x00116bac }
procedure RemoveConstructionSiteActorsInFootprint(TileY, TileX: SmallInt; TileKind: Byte);
var
  SlotIndex: Word;
begin
  for SlotIndex := ActorSlotHighWaterStart to MAP.FirstAirActorSlot do
    if (Slots^[SlotIndex].SignedTileX >= TileX) and
      (Slots^[SlotIndex].SignedTileX <
        TileRenderDefinitionsPtr^[TileKind].Width + TileX) and
      (Slots^[SlotIndex].SignedTileY >= TileY) and
      (Slots^[SlotIndex].SignedTileY <
        TileRenderDefinitionsPtr^[TileKind].Height + TileY) and
      (Slots^[SlotIndex].Kind = MAP.ConstructionSiteActorKind) then
      RemoveActorSlot(SlotIndex);
end;

{ ADDRESS: ENGLISH 0x00126c5a }
{ ADDRESS: ERWEITERT 0x00126c5a }
{ ADDRESS: MAIN 0x00116c5a }
procedure ClearToolPreviewActorSlots(TileY, TileX: Word);
var
  SlotIndex: Word;
begin
  for SlotIndex := 0 to LastReservedActorSlot do
    Slots^[SlotIndex].Kind := MAP.EmptyActorKind;
  ToolPreviewState.ActorCount := 0;
  PreviewKind := 0;
end;

{ ADDRESS: ENGLISH 0x00126c8b }
{ ADDRESS: ERWEITERT 0x00126c8b }
{ ADDRESS: MAIN 0x00116c8b }
procedure ClearToolPreviewActors;
var
  SlotIndex: Word;
begin
  for SlotIndex := 0 to LastReservedActorSlot do
    Slots^[SlotIndex].Kind := MAP.EmptyActorKind;
  ToolPreviewState.ActorCount := 0;
  PreviewKind := 0;
end;

{ ADDRESS: ENGLISH 0x00126cba }
{ ADDRESS: ERWEITERT 0x00126cba }
{ ADDRESS: MAIN 0x00116cba }
procedure UpdateHarborActorSpriteOffsets(ActorIndex: Word);
begin
  case Slots^[ActorIndex].Kind of
    MAP.HarborShip1ActorKind:
      Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
        MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
          Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 307;
    MAP.HarborShip2ActorKind:
      Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
        MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
          Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 307 + 8;
    MAP.HarborShip3ActorKind:
      Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
        MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
          Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 307 + 16;
  end;
  ActorSpriteHalfWidth :=
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  MAP.SpriteHalfHeight :=
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Height div 2;
  Slots^[ActorIndex].PixelOffsetX :=
    MAP.CompactActorFrameTablePtr^[SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  Slots^[ActorIndex].PixelOffsetY :=
    MAP.CompactActorFrameTablePtr^[SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].Y - MAP.SpriteHalfHeight;
end;

{ ADDRESS: ENGLISH 0x00126ee7 }
{ ADDRESS: ERWEITERT 0x00126ee7 }
{ ADDRESS: MAIN 0x00116ee7 }
procedure UpdateSurfChampionshipSpriteOffsets(ActorIndex: Word);
begin
  case Slots^[ActorIndex].Kind of
    MAP.Surfer1ActorKind:
      Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
        MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
          Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 291;
    MAP.Surfer2ActorKind:
      Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
        MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
          Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 291 + 8;
  end;
  Slots^[ActorIndex].PixelOffsetX :=
    MAP.CompactActorFrameTablePtr^[SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].X -
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  Slots^[ActorIndex].PixelOffsetY :=
    MAP.CompactActorFrameTablePtr^[SpriteOffsets[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].Y -
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Height div 2;
end;

{$F-}
{ ADDRESS: ENGLISH 0x001270ab }
{ ADDRESS: ERWEITERT 0x001270ab }
{ ADDRESS: MAIN 0x001170ab }
procedure UpdatePlaneAndShadowSprites(ActorIndex: Word);
begin
  case Slots^[ActorIndex].KindSpecificSelector of
    27:
      case Slots^[ActorIndex].Kind of
        MAP.Airplane1ActorKind:
          begin
            Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[10, 0].Direction] + 107;
            Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[10, 0].Direction] + 131;
          end;
        MAP.Airplane2ActorKind:
          begin
            Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[10, 0].Direction] + 107 + 8;
            Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[10, 0].Direction] + 131 + 8;
          end;
        MAP.Airplane3ActorKind:
          begin
            Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[10, 0].Direction] + 107 + 16;
            Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[10, 0].Direction] + 131 + 16;
          end;
      end;
    35:
      case Slots^[ActorIndex].Kind of
        MAP.Airplane1ActorKind:
          begin
            Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[13, 0].Direction] + 107;
            Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[13, 0].Direction] + 131;
          end;
        MAP.Airplane2ActorKind:
          begin
            Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[13, 0].Direction] + 107 + 8;
            Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[13, 0].Direction] + 131 + 8;
          end;
        MAP.Airplane3ActorKind:
          begin
            Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[13, 0].Direction] + 107 + 16;
            Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
              MAP.ActorCoordinateFrameTablePtr^[13, 0].Direction] + 131 + 16;
          end;
      end;
  else
    case Slots^[ActorIndex].Kind of
      MAP.Airplane1ActorKind:
        begin
          Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
            MAP.ActorCoordinateFrameTablePtr^[Slots^[ActorIndex].KindSpecificState,
              Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 107;
          Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
            MAP.ActorCoordinateFrameTablePtr^[Slots^[ActorIndex].KindSpecificState,
              Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 131;
        end;
      MAP.Airplane2ActorKind:
        begin
          Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
            MAP.ActorCoordinateFrameTablePtr^[Slots^[ActorIndex].KindSpecificState,
              Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 107 + 8;
          Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
            MAP.ActorCoordinateFrameTablePtr^[Slots^[ActorIndex].KindSpecificState,
              Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 131 + 8;
        end;
      MAP.Airplane3ActorKind:
        begin
          Slots^[ActorIndex].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
            MAP.ActorCoordinateFrameTablePtr^[Slots^[ActorIndex].KindSpecificState,
              Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 107 + 16;
          Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex := SpriteOffsets[DATEN.MapFacing,
            MAP.ActorCoordinateFrameTablePtr^[Slots^[ActorIndex].KindSpecificState,
              Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 131 + 16;
        end;
    end;
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x001275de }
{ ADDRESS: ERWEITERT 0x001275de }
{ ADDRESS: MAIN 0x001175de }
procedure UpdateHelicopterSpritesAndOffsets(ActorIndex: Word);
begin
  Slots^[ActorIndex].SpriteIndex :=
    SpriteOffsets[DATEN.MapFacing, MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
        Word(Slots^[ActorIndex].KindSpecificValue)].Direction] +
    408 + ((Slots^[ActorIndex].KindSpecificValue +
        LongInt(Integer(Slots^[ActorIndex].KindSpecificTailWord))) and 1) * 8;
  ActorSpriteHalfWidth :=
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Width div 2;
  MAP.SpriteHalfHeight :=
    MAP.ActorSpriteMetricsTablePtr^[Slots^[ActorIndex].SpriteIndex].Height div 2;
  Slots^[ActorIndex].PixelOffsetX :=
    MAP.ActorCoordinateFrameTablePtr^[
      MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  { kept: both arms store the same PixelOffsetY, but merging them changes the generated code. }
  if Slots^[ActorIndex].KindSpecificFirstWord = 1 then
    Slots^[ActorIndex].PixelOffsetY :=
      MAP.ActorCoordinateFrameTablePtr^[
        MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
        Word(Slots^[ActorIndex].KindSpecificValue)].Y -
      Integer(Slots^[ActorIndex].KindSpecificTailWord) - 5 +
      Integer(GFX.GetMaxCellHeight(Slots^[ActorIndex].SignedTileX,
          Slots^[ActorIndex].SignedTileY)) - MAP.SpriteHalfHeight
  else
    Slots^[ActorIndex].PixelOffsetY :=
      MAP.ActorCoordinateFrameTablePtr^[
        MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
        Word(Slots^[ActorIndex].KindSpecificValue)].Y -
      Integer(Slots^[ActorIndex].KindSpecificTailWord) - 5 +
      Integer(GFX.GetMaxCellHeight(Slots^[ActorIndex].SignedTileX,
          Slots^[ActorIndex].SignedTileY)) - MAP.SpriteHalfHeight;
  Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex :=
    SpriteOffsets[DATEN.MapFacing, MAP.CompactActorFrameTablePtr^[Slots^[ActorIndex].KindSpecificSelector,
        Word(Slots^[ActorIndex].KindSpecificValue)].Direction] + 408 + 16;
  Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].PixelOffsetX :=
    MAP.ActorCoordinateFrameTablePtr^[
      MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].X - Integer(ActorSpriteHalfWidth);
  Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].PixelOffsetY :=
    MAP.ActorCoordinateFrameTablePtr^[
      MotionRows[DATEN.MapFacing, Slots^[ActorIndex].KindSpecificSelector],
      Word(Slots^[ActorIndex].KindSpecificValue)].Y - MAP.SpriteHalfHeight + 5;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00127a14 }
{ ADDRESS: ERWEITERT 0x00127a14 }
{ ADDRESS: MAIN 0x00117a14 }
procedure RefreshActorsForViewRotation;
var
  ActorIndex: Word;
  Origin: GFX.TMapPoint;
  RotatedY, RotatedX: Integer;
begin
  for ActorIndex := 0 to LastActorSlotIndex do
    case Slots^[ActorIndex].Kind of
      MAP.PowerPlantActorKind, MAP.SewagePlantActorKind, 40, 49, MAP.DiscoActorKind, 63, 68, 69,
        MAP.FirstGolfActorKind, MAP.FirstGolfActorKind + 1, MAP.FirstGolfActorKind + 2, MAP.FirstGolfActorKind + 3,
        MAP.FirstGolfActorKind + 4, MAP.LastGolfActorKind:
        begin
          GFX.NormalizeMapPoint(Slots^[ActorIndex].Position, Origin);
          Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 0].X + Integer(Origin.X);
          Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 0].Y + Integer(Origin.Y);
        end;
      MAP.ElephantActorKind, MAP.LionActorKind, MAP.ZooAnimal3ActorKind, MAP.ZooAnimal4ActorKind, 50, 52, 60, 61, 64,
        MAP.FirstTennisEventActorKind, MAP.FirstTennisEventActorKind + 1, MAP.FirstTennisEventActorKind + 2,
        MAP.LastTennisEventActorKind:
        begin
          GFX.NormalizeMapPoint(Slots^[ActorIndex].Position, Origin);
          Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 1].X + Integer(Origin.X);
          Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 1].Y + Integer(Origin.Y);
        end;
      62:
        begin
          GFX.NormalizeMapPoint(Slots^[ActorIndex].Position, Origin);
          Slots^[ActorIndex].SignedTileX := FacingSpawnOffsets[DATEN.MapFacing, 2].X + Integer(Origin.X);
          Slots^[ActorIndex].SignedTileY := FacingSpawnOffsets[DATEN.MapFacing, 2].Y + Integer(Origin.Y);
        end;
      MAP.ShortTileHighlightActorKind, MAP.LongTileHighlightActorKind:
        Slots^[ActorIndex].SpriteIndex := GetRotatedSlopeKind(Slots^[ActorIndex].SignedTileX,
          Slots^[ActorIndex].SignedTileY) + MAP.RedTileOverlaySpriteBase;
      MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
        MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
        MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind: UpdateRoadTrafficSpriteOffsets(ActorIndex);
      MAP.Surfer1ActorKind, MAP.Surfer2ActorKind: UpdateSurfChampionshipSpriteOffsets(ActorIndex);
      MAP.HarborShip1ActorKind, MAP.HarborShip2ActorKind, MAP.HarborShip3ActorKind:
        UpdateHarborActorSpriteOffsets(ActorIndex);
      MAP.Airplane1ActorKind, MAP.Airplane2ActorKind, MAP.Airplane3ActorKind: UpdatePlaneAndShadowSprites(ActorIndex);
      MAP.HelicopterActorKind: UpdateHelicopterSpritesAndOffsets(ActorIndex);
      MAP.LargeAirportRunwayNegYActorKind:
        begin
          OBJEKT.UpdateActorNegativeYOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(Slots^[ActorIndex].KindSpecificState);
        end;
      MAP.LargeAirportRunwayNegXActorKind:
        begin
          OBJEKT.UpdateActorNegativeXOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(Slots^[ActorIndex].KindSpecificState);
        end;
      MAP.MediumAirportRunwayNegYActorKind:
        begin
          OBJEKT.UpdateActorTwoStepNegativeYOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(Slots^[ActorIndex].KindSpecificState);
        end;
      MAP.MediumAirportRunwayNegXActorKind:
        begin
          OBJEKT.UpdateActorTwoStepNegativeXOffsets(ActorIndex);
          Slots^[ActorIndex].SpriteIndex :=
            FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
            Integer(Slots^[ActorIndex].KindSpecificState);
        end;
      MAP.SmallAirportRunwayNegYActorKind:
        Slots^[ActorIndex].SpriteIndex :=
          FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
          Integer(Slots^[ActorIndex].KindSpecificState);
      MAP.SmallAirportRunwayNegXActorKind:
        Slots^[ActorIndex].SpriteIndex :=
          FacingSpriteBases[DATEN.MapFacing, Slots^[ActorIndex].Kind] +
          Integer(Slots^[ActorIndex].KindSpecificState);
      51:
        begin
          GFX.NormalizeMapPoint(Slots^[ActorIndex].Position, Origin);
          RotatedX := QuadSpawnOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY)].X + Integer(Origin.X);
          RotatedY := QuadSpawnOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY)].Y + Integer(Origin.Y);
          Slots^[ActorIndex].SignedTileX := RotatedX;
          Slots^[ActorIndex].SignedTileY := RotatedY;
        end;
      MAP.MissHolidayActorKind:
        begin
          GFX.NormalizeMapPoint(Slots^[ActorIndex].Position, Origin);
          RotatedX := PairSpawnOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY)].X + Integer(Origin.X);
          RotatedY := PairSpawnOffsets[DATEN.MapFacing,
            ReadBoundedStructureTileKind(Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY)].Y + Integer(Origin.Y);
          Slots^[ActorIndex].SignedTileX := RotatedX;
          Slots^[ActorIndex].SignedTileY := RotatedY;
        end;
    end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00127ee3 }
{ ADDRESS: ERWEITERT 0x00127ee3 }
{ ADDRESS: MAIN 0x00117ee3 }
procedure HideFilteredActorKinds;
var
  ActorIndex: Integer;
begin
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    case Slots^[ActorIndex].Kind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      MAP.ConstructionPreviewActorKind, MAP.ShortTileHighlightActorKind, MAP.LongTileHighlightActorKind,
      MAP.FloatingValueActorKind, MAP.ExplosionActorKind, MAP.DemolitionActorKind,
      MAP.OilSpill1ActorKind, MAP.OilSpill2ActorKind, MAP.OilSpill3ActorKind: ;
    else
      Slots^[ActorIndex].Visible := 0;
    end;
end;

{ ADDRESS: ENGLISH 0x00127f4a }
{ ADDRESS: ERWEITERT 0x00127f4a }
{ ADDRESS: MAIN 0x00117f4a }
procedure ShowFilteredActorKinds;
var
  ActorIndex: Integer;
begin
  for ActorIndex := ActorSlotHighWaterStart to ActorSlotHighWater do
    case Slots^[ActorIndex].Kind of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      MAP.ConstructionPreviewActorKind, MAP.ShortTileHighlightActorKind, MAP.LongTileHighlightActorKind,
      MAP.FloatingValueActorKind, MAP.ExplosionActorKind, MAP.DemolitionActorKind,
      MAP.OilSpill1ActorKind, MAP.OilSpill2ActorKind, MAP.OilSpill3ActorKind: ;
    else
      Slots^[ActorIndex].Visible := 1;
    end;
end;

{ ADDRESS: ENGLISH 0x00127fb1 }
{ ADDRESS: ERWEITERT 0x00127fb1 }
{ ADDRESS: MAIN 0x00117fb1 }
procedure RenderAnimationFrame;
begin
{$IFDEF PLUS}
  if LanGuest then LANWORLD.RefreshWorldActors else
{$ENDIF}
    RefreshActorsForViewRotation;
  if DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0 then
  begin
    if ActorUpdateFlags.ActorFrameEnabled = 1 then
    begin
{$IFDEF PLUS}
      if not LanGuest then
{$ENDIF}
        SpawnWorldAndViewportActors;
{$IFDEF PLUS}
      { A picture here would show the figures ahead of their glide. }
      if FRAMES.ShowsNextFrame then
      begin
        DARSTELL.MapRedrawn := True;
        Exit;
      end;
{$ENDIF}
      CollectAndSortVisibleActors;
      if ((SmallInt(ActiveMapToolMode) <= MapToolSabotage) and (SmallInt(ActiveMapToolMode) >= MapToolDemolish)) or
        (ActiveMapToolMode = MapToolRaiseTerrain) or (ActiveMapToolMode = MapToolLowerTerrain) then
        UpdateMapToolPreview;
      RenderSortedVisibleActors;
      if ((SmallInt(ActiveMapToolMode) <= MapToolSabotage) and (SmallInt(ActiveMapToolMode) >= MapToolDemolish)) or
        (ActiveMapToolMode = MapToolRaiseTerrain) or (ActiveMapToolMode = MapToolLowerTerrain) then
        RenderMapToolPreview;
      SCHIRM.THauptschirm(MainScreenFormPtr).Hauptbild.Refresh;
      if ((SmallInt(ActiveMapToolMode) <= MapToolSabotage) and (SmallInt(ActiveMapToolMode) >= MapToolDemolish)) or
        (ActiveMapToolMode = MapToolRaiseTerrain) or (ActiveMapToolMode = MapToolLowerTerrain) then
        RestoreObjectBackgroundRects;
      RestoreSortedObjectBackgroundRects;
{$IFDEF PLUS}
      DARSTELL.MapRedrawn := True;
{$ENDIF}
    end;
  end
  else
    SCHIRM.THauptschirm(MainScreenFormPtr).Hauptbild.Refresh;
end;

{$F-}
{ ADDRESS: ENGLISH 0x001280a7 }
{ ADDRESS: ERWEITERT 0x001280a7 }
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
      MAP.ActorSpriteMetricsTablePtr^[RowIndex].Values[SpriteWordIndex] :=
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
        ActorFrameTable^[RowIndex, EntryIndex].Values[FrameByteIndex] :=
          StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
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
    for EntryIndex := 0 to CoordinateFrameRanges[RowIndex].LastFrame do
    begin
      if not Eof(AnimationFile) then
        ReadLn(AnimationFile, DataLine)
      else
        Halt(0);
      MAP.ActorCoordinateFrameTablePtr^[RowIndex, EntryIndex].X :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      MAP.ActorCoordinateFrameTablePtr^[RowIndex, EntryIndex].Y :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      MAP.ActorCoordinateFrameTablePtr^[RowIndex, EntryIndex].Direction :=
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
      MAP.CompactActorFrameTablePtr^[RowIndex, EntryIndex].X :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      MAP.CompactActorFrameTablePtr^[RowIndex, EntryIndex].Y :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
      MAP.CompactActorFrameTablePtr^[RowIndex, EntryIndex].Direction :=
        StrToInt(Copy(DataLine, 1, AnimationFieldWidth));
      Delete(DataLine, 1, AnimationFieldWidth);
    end;
  Close(AnimationFile);
  {$I+}
end;
{$F+}

{ ADDRESS: ENGLISH 0x0012868c }
{ ADDRESS: ERWEITERT 0x0012868c }
{ ADDRESS: MAIN 0x0011868c }
procedure InitializeAnimationSubsystem;
const
  ActorSlotSizeCheck = 1 div Ord(SizeOf(MAP.TActorRuntimeStateView) = 40);
var
  Index, GridRow: Integer;
begin
  GetMem(VisibleActorsPtr, SizeOf(MAP.TActorSortEntries));
  GetMem(Slots, SizeOf(MAP.TActorStates));
  GetMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));
  GetMem(ActorFrameTable, SizeOf(MAP.TByteAnimationFrameTable));
  GetMem(PrimaryActorTileStateMap, MAP.TerrainGridBytes);
  GetMem(SecondaryActorTileStateMap, MAP.TerrainGridBytes);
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
    Slots^[Index].Kind := MAP.EmptyActorKind;
    Slots^[Index].KindSpecificState := 0;
    Slots^[Index].KindSpecificValue := 100;
  end;
  for Index := 1 to LastReservedActorSlot do
    Slots^[Index].Kind := MAP.ConstructionPreviewActorKind;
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

{ ADDRESS: ENGLISH 0x001288bb }
{ ADDRESS: ERWEITERT 0x001288bb }
{ ADDRESS: MAIN 0x001188bb }
procedure ReleaseAnimationSubsystem;
begin
  FreeMem(Slots, SizeOf(MAP.TActorStates));
  FreeMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));
  FreeMem(ActorFrameTable, SizeOf(MAP.TByteAnimationFrameTable));
  FreeMem(PrimaryActorTileStateMap, MAP.TerrainGridBytes);
  FreeMem(SecondaryActorTileStateMap, MAP.TerrainGridBytes);
  FreeMem(MAP.TerrainTransitionsPtr, SizeOf(MAP.TTerrainTransitions));
  FreeMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));
  FreeMem(VisibleActorsPtr, SizeOf(MAP.TActorSortEntries));
  FreeMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));
end;

{ ADDRESS: ENGLISH 0x00128950 }
{ ADDRESS: ERWEITERT 0x00128950 }
{ ADDRESS: MAIN 0x00118950 }
procedure WriteAnimationState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, CardinalDirectionDeltas, SizeOf(CardinalDirectionDeltas));
  BlockWrite(StateFile, Slots^, SizeOf(MAP.TActorStates));
  BlockWrite(StateFile, ActorFrameTable^, SizeOf(MAP.TByteAnimationFrameTable));
  BlockWrite(StateFile, MAP.TerrainTransitionsPtr^, SizeOf(MAP.TTerrainTransitions));
  BlockWrite(StateFile, ActorCoordinateFrameTablePtr^, SizeOf(TCoordinateFrameBanks));
  BlockWrite(StateFile, ActorSlotHighWater, 2);
  BlockWrite(StateFile, SpawnedWhaleCount, 2);
  BlockWrite(StateFile, SpawnedSharkCount, 2);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00128a07 }
{ ADDRESS: ERWEITERT 0x00128a07 }
{ ADDRESS: MAIN 0x00118a07 }
procedure ReadAnimationState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, CardinalDirectionDeltas, SizeOf(CardinalDirectionDeltas));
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
