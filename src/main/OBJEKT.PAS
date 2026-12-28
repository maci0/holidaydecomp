unit OBJEKT;
{ Pascal reconstruction of German code segment 19 (14811 bytes).
  Role: object motion, dispatch and event callbacks.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses UBERMENU;

function GetNearestMapCorner(Position: LongInt): LongInt;
function IsActorNavigationTileClear(TileY, TileX, UnusedActorIndex: Word): Boolean;
procedure ChooseRandomActorTargetOrRemove(SearchWidth: Integer; ActorIndex: Word; LastAttempt: Integer);
procedure UpdateActorNegativeYOffsets(ActorIndex: Word);
procedure UpdateActorNegativeXOffsets(ActorIndex: Word);
procedure UpdateActorTwoStepNegativeYOffsets(ActorIndex: Word);
procedure UpdateActorTwoStepNegativeXOffsets(ActorIndex: Word);
procedure AdvanceActorSlotState(ActorIndex: Word);
var
  TerrainPathPointBounds: array[0..12, 0..3] of SmallInt absolute UBERMENU.TerrainPathPointBoundsBytes;

implementation

{$IFDEF EXPANDED}
uses DUMMY, BACKGROU, DATEN, WAVEFX, SCHLUSS, ANIM, SOUND, MAP;
{$ELSE}
uses BACKGROU, DUMMY, DATEN, SCHLUSS, ANIM, SOUND, WAVEFX, MAP;
{$ENDIF}

const
  NoRouteDirection = 255;

var
  Directions: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;

{$F-}
{ ADDRESS: ENGLISH 0x00140002 }
{ ADDRESS: ERWEITERT 0x00140002 }
{ ADDRESS: MAIN 0x00130002 }
function ResolveAdjacentHarborHeading(ActorIndex: Word): Word;
begin
  with Slots^[ActorIndex] do
    if (ReadBoundedStructureTileKind(TileX + 1, TileY) >= FirstHarborTileKind) and
      (ReadBoundedStructureTileKind(TileX + 1, TileY) <= LastHarborTileKind) then
      ResolveAdjacentHarborHeading := 2
    else if (ReadBoundedStructureTileKind(TileX - 1, TileY) >= FirstHarborTileKind) and
      (ReadBoundedStructureTileKind(TileX - 1, TileY) <= LastHarborTileKind) then
      ResolveAdjacentHarborHeading := 2
    else if (ReadBoundedStructureTileKind(TileX, TileY - 1) >= FirstHarborTileKind) and
      (ReadBoundedStructureTileKind(TileX, TileY - 1) <= LastHarborTileKind) then
      ResolveAdjacentHarborHeading := 0
    else if (ReadBoundedStructureTileKind(TileX, TileY + 1) >= FirstHarborTileKind) and
      (ReadBoundedStructureTileKind(TileX, TileY + 1) <= LastHarborTileKind) then
      ResolveAdjacentHarborHeading := 0
    else
      RemoveActorSlot(ActorIndex);
end;
{$F+}

{ ADDRESS: ENGLISH 0x001400ef }
{ ADDRESS: ERWEITERT 0x001400ef }
{ ADDRESS: MAIN 0x001300ef }
function GetNearestMapCorner(Position: LongInt): LongInt;
const
  LastCornerIndex = 3;
type
  TMapCornerCoordinateView = packed record
    Prefix: array[0..227] of Byte;
    Corners: array[0..LastCornerIndex, 0..1] of Word;
  end;
  TPackedMapCorners = array[0..LastCornerIndex] of LongInt;
  PPackedMapCorners = ^TPackedMapCorners;
var
  InputPoint: MAP.TMapTilePoint absolute Position;
  CornerIndex: Integer;
  CornerDistances: array[0..LastCornerIndex] of Integer;
  BestDistance, BestCorner: Integer;
  MapCorners: TMapCornerCoordinateView absolute UBERMENU.Data3C00;
begin
  BestDistance := 5000;
  CornerDistances[0] := Abs(Integer(InputPoint.X) - Integer(MapCorners.Corners[0, 0])) +
    Abs(Integer(InputPoint.Y) - Integer(MapCorners.Corners[0, 1]));
  CornerDistances[1] := Abs(Integer(InputPoint.X) - Integer(MapCorners.Corners[1, 0])) +
    Abs(Integer(InputPoint.Y) - Integer(MapCorners.Corners[1, 1]));
  CornerDistances[2] := Abs(Integer(InputPoint.X) - Integer(MapCorners.Corners[2, 0])) +
    Abs(Integer(InputPoint.Y) - Integer(MapCorners.Corners[2, 1]));
  CornerDistances[3] := Abs(Integer(InputPoint.X) - Integer(MapCorners.Corners[3, 0])) +
    Abs(Integer(InputPoint.Y) - Integer(MapCorners.Corners[3, 1]));
  for CornerIndex := 0 to LastCornerIndex do
    if CornerDistances[CornerIndex] < BestDistance then
    begin
      BestDistance := CornerDistances[CornerIndex];
      BestCorner := CornerIndex;
    end;
  GetNearestMapCorner := PPackedMapCorners(@MapCorners.Corners)^[BestCorner];
end;

{ ADDRESS: ENGLISH 0x001401c0 }
{ ADDRESS: ERWEITERT 0x001401c0 }
{ ADDRESS: MAIN 0x001301c0 }
function IsActorNavigationTileClear(TileY, TileX, UnusedActorIndex: Word): Boolean;
begin
  if (ReadBoundedTerrainBaseKind(TileX, TileY) = WaterTerrainKind) and
    (ReadBoundedTerrainSlopeKind(TileX, TileY) = FlatTerrainSlopeKind) and
    (ReadBoundedActorTileState(0, TileY, TileX) = EmptyActorTileState) and
    (ReadBoundedStructureTileKind(TileX, TileY) = EmptyStructureTileKind) then
    IsActorNavigationTileClear := True
  else
    IsActorNavigationTileClear := False;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00140217 }
{ ADDRESS: ERWEITERT 0x00140217 }
{ ADDRESS: MAIN 0x00130217 }
function IsActorDirectionBlocked(Direction: Integer; ActorIndex: Word): Byte;
var
  NextTileY, NextTileX: Integer;
begin
  if (Direction >= 0) and (Direction <= 7) then
  begin
    NextTileX := Integer(Slots^[ActorIndex].TileX) + Directions.MotionDeltas[Direction].X;
    NextTileY := Integer(Slots^[ActorIndex].TileY) + Directions.MotionDeltas[Direction].Y;
    if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) = WaterTerrainKind) and
      (ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) = FlatTerrainSlopeKind) and
      (ReadBoundedStructureTileKind(NextTileX, NextTileY) = EmptyStructureTileKind) and
      (ReadBoundedActorTileState(0, NextTileY, NextTileX) = EmptyActorTileState) then
      IsActorDirectionBlocked := 0
    else
      IsActorDirectionBlocked := 1;
  end
  else
  begin
    RemoveActorSlot(ActorIndex);
    IsActorDirectionBlocked := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x001402c3 }
{ ADDRESS: ERWEITERT 0x001402c3 }
{ ADDRESS: MAIN 0x001302c3 }
function IsActorDirectionTerrainBlocked(Direction: Integer; ActorIndex: Word): Byte;
var
  NextTileY, NextTileX: Integer;
begin
  if (Direction >= 0) and (Direction <= 7) then
  begin
    NextTileX := Integer(Slots^[ActorIndex].TileX) + Directions.MotionDeltas[Direction].X;
    NextTileY := Integer(Slots^[ActorIndex].TileY) + Directions.MotionDeltas[Direction].Y;
    if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) = WaterTerrainKind) and
      (ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) = FlatTerrainSlopeKind) and
      (ReadBoundedStructureTileKind(NextTileX, NextTileY) = EmptyStructureTileKind) then
      IsActorDirectionTerrainBlocked := 0
    else
      IsActorDirectionTerrainBlocked := 1;
  end
  else
  begin
    RemoveActorSlot(ActorIndex);
    IsActorDirectionTerrainBlocked := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00140357 }
{ ADDRESS: ERWEITERT 0x00140357 }
{ ADDRESS: MAIN 0x00130357 }
function CanActorStepToClearTile(Direction, ActorIndex: Word): Byte;
var
  NextTileY, NextTileX: Integer;
begin
  NextTileX := Integer(Slots^[ActorIndex].TileX) + Directions.MotionDeltas[Direction].X;
  NextTileY := Integer(Slots^[ActorIndex].TileY) + Directions.MotionDeltas[Direction].Y;
  if IsActorNavigationTileClear(NextTileY, NextTileX, ActorIndex) then
    CanActorStepToClearTile := 1
  else
    CanActorStepToClearTile := 0;
end;
{$F+}

{ ADDRESS: ENGLISH 0x001403b3 }
{ ADDRESS: ERWEITERT 0x001403b3 }
{ ADDRESS: MAIN 0x001303b3 }
procedure ChooseRandomActorTargetOrRemove(SearchWidth: Integer; ActorIndex: Word; LastAttempt: Integer);
var
  AttemptIndex, TargetY, TargetX: Integer;
begin
  for AttemptIndex := 0 to LastAttempt do
  begin
    TargetX := Integer(Slots^[ActorIndex].TileX) + Random(Word(SearchWidth)) - (SearchWidth - 1) div 2;
    TargetY := Integer(Slots^[ActorIndex].TileY) + Random(Word(SearchWidth)) - (SearchWidth - 1) div 2;
    if IsActorNavigationTileClear(TargetY, TargetX, ActorIndex) then
    begin
{$IFNDEF WIN32}
      AttemptIndex := LastAttempt;
{$ENDIF}
      Slots^[ActorIndex].KindSpecificFirstWord := TargetX;
      Slots^[ActorIndex].KindSpecificSecondWord := TargetY;
{$IFDEF WIN32}
      Break;
{$ENDIF}
    end
    else if AttemptIndex = LastAttempt then
      RemoveActorSlot(ActorIndex);
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00140497 }
{ ADDRESS: ERWEITERT 0x00140497 }
{ ADDRESS: MAIN 0x00130497 }
function AdjustOctantDirectionOnce(Direction: Integer): Integer;
const
  OctantCount = 8;
var
  UnusedFrameWord: Integer;
begin
  if Direction > OctantCount - 1 then
    AdjustOctantDirectionOnce := Direction - OctantCount
  else if Direction < 0 then
    AdjustOctantDirectionOnce := Direction + OctantCount
  else
    AdjustOctantDirectionOnce := Direction;
end;

{ ADDRESS: ENGLISH 0x001404ca }
{ ADDRESS: ERWEITERT 0x001404ca }
{ ADDRESS: MAIN 0x001304ca }
function IsOutsideInnerMapBounds(UnusedActorIndex, TileX, TileY: Integer): Boolean;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    IsOutsideInnerMapBounds := False
  else
    IsOutsideInnerMapBounds := True;
end;

{ ADDRESS: ENGLISH 0x001404f9 }
{ ADDRESS: ERWEITERT 0x001404f9 }
{ ADDRESS: MAIN 0x001304f9 }
procedure ChooseActorDetourOrRemove(ActorIndex: Word);
type
  TDetourTilePoint = packed record
    case Byte of
      0: (TileX, TileY: Word);
      1: (Position: LongInt);
  end;
  TActorDetourDirectionOrderView = packed record
    Prefix: array[0..115] of Byte;
    Rows: array[0..7, 0..5] of SmallInt;
  end;
var
  ProbeIndex, ChoiceIndex: Word;
  ProbeTile: TDetourTilePoint;
  Direction: Integer;
  Clear, Found: Boolean;
  RandomRow: Word;
  Permutations: TActorDetourDirectionOrderView absolute UBERMENU.Data3C00;
begin
  Found := False;
  RandomRow := Random(8);
  for ChoiceIndex := 0 to 5 do
  begin
    Clear := True;
    Direction := AdjustOctantDirectionOnce(Integer(Slots^[ActorIndex].KindSpecificSelector) +
        Permutations.Rows[RandomRow, ChoiceIndex]);
    for ProbeIndex := 0 to 9 do
    begin
      ProbeTile.TileX := Slots^[ActorIndex].TileX + Word(Directions.MotionDeltas[Direction].X) * ProbeIndex;
      ProbeTile.TileY := Slots^[ActorIndex].TileY + Word(Directions.MotionDeltas[Direction].Y) * ProbeIndex;
      if (ReadBoundedTerrainBaseKind(ProbeTile.TileX, ProbeTile.TileY) <> WaterTerrainKind) or
        (ReadBoundedTerrainSlopeKind(ProbeTile.TileX, ProbeTile.TileY) <> FlatTerrainSlopeKind) or
        IsOutsideInnerMapBounds(ActorIndex, ProbeTile.TileX, ProbeTile.TileY) then
      begin
        Clear := False;
        Break;
      end;
    end;
    if Clear then
    begin
      Slots^[ActorIndex].KindSpecificTailWord := 9;
      Slots^[ActorIndex].KindSpecificSelector :=
        AdjustOctantDirectionOnce(Integer(Slots^[ActorIndex].KindSpecificSelector) +
          Permutations.Rows[RandomRow, ChoiceIndex]);
      Found := True;
      Break;
    end;
  end;
  RandomRow := Random(8);
  if not Found then
  begin
    for ChoiceIndex := 0 to 5 do
    begin
      ProbeTile.Position := Slots^[ActorIndex].Position;
      Clear := True;
      Direction := AdjustOctantDirectionOnce(Integer(Slots^[ActorIndex].KindSpecificSelector) +
          Permutations.Rows[RandomRow, ChoiceIndex]);
      { kept: ProbeTile never moves, so this pass tests the actor's own tile five times; Direction is not read. }
      for ProbeIndex := 0 to 4 do
        if (ReadBoundedTerrainBaseKind(ProbeTile.TileX, ProbeTile.TileY) <> WaterTerrainKind) or
          (ReadBoundedTerrainSlopeKind(ProbeTile.TileX, ProbeTile.TileY) <> FlatTerrainSlopeKind) or
          IsOutsideInnerMapBounds(ActorIndex, ProbeTile.TileX, ProbeTile.TileY) then
        begin
          Clear := False;
          Break;
        end;
      if Clear then
      begin
        Slots^[ActorIndex].KindSpecificTailWord := 4;
        Slots^[ActorIndex].KindSpecificSelector :=
          AdjustOctantDirectionOnce(Integer(Slots^[ActorIndex].KindSpecificSelector) +
            Permutations.Rows[RandomRow, ChoiceIndex]);
        Found := True;
        Break;
      end;
    end;
    if not Found then RemoveActorSlot(ActorIndex);
  end;
  if Random(50) = 1 then RemoveActorSlot(ActorIndex);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00140745 }
{ ADDRESS: ERWEITERT 0x00140745 }
{ ADDRESS: MAIN 0x00130745 }
procedure UpdateActorNegativeYOffsets(ActorIndex: Word);
begin
  case MapFacing of
    0:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 8;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 16;
            Slots^[ActorIndex].PixelOffsetY := 5;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 24;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 0;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
      end;
    2:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 16;
            Slots^[ActorIndex].PixelOffsetY := 5;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 8;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 0;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 24;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
      end;
    1:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 20;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 12;
            Slots^[ActorIndex].PixelOffsetY := 4;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 4;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 28;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
      end;
    3:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 12;
            Slots^[ActorIndex].PixelOffsetY := 4;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 20;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 28;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 4;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00140a14 }
{ ADDRESS: ERWEITERT 0x00140a14 }
{ ADDRESS: MAIN 0x00130a14 }
procedure UpdateActorNegativeXOffsets(ActorIndex: Word);
begin
  case MapFacing of
    3:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 8;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 16;
            Slots^[ActorIndex].PixelOffsetY := 5;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 24;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 0;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
      end;
    1:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 16;
            Slots^[ActorIndex].PixelOffsetY := 5;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 8;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 0;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 24;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
      end;
    0:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 20;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 12;
            Slots^[ActorIndex].PixelOffsetY := 4;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 4;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 28;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
      end;
    2:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        3:
          begin
            Slots^[ActorIndex].PixelOffsetX := 12;
            Slots^[ActorIndex].PixelOffsetY := 4;
          end;
        2:
          begin
            Slots^[ActorIndex].PixelOffsetX := 20;
            Slots^[ActorIndex].PixelOffsetY := 9;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 28;
            Slots^[ActorIndex].PixelOffsetY := 14;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 4;
            Slots^[ActorIndex].PixelOffsetY := 1;
          end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00140ce3 }
{ ADDRESS: ERWEITERT 0x00140ce3 }
{ ADDRESS: MAIN 0x00130ce3 }
procedure UpdateActorTwoStepNegativeYOffsets(ActorIndex: Word);
begin
  case MapFacing of
    3:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 10;
            Slots^[ActorIndex].PixelOffsetY := 2;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 25;
            Slots^[ActorIndex].PixelOffsetY := 11;
          end;
      end;
    1:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 10;
            Slots^[ActorIndex].PixelOffsetY := 2;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 25;
            Slots^[ActorIndex].PixelOffsetY := 11;
          end;
      end;
    0:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 22;
            Slots^[ActorIndex].PixelOffsetY := 2;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 7;
            Slots^[ActorIndex].PixelOffsetY := 11;
          end;
      end;
    2:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 22;
            Slots^[ActorIndex].PixelOffsetY := 2;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 7;
            Slots^[ActorIndex].PixelOffsetY := 11;
          end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00140e6d }
{ ADDRESS: ERWEITERT 0x00140e6d }
{ ADDRESS: MAIN 0x00130e6d }
procedure UpdateActorTwoStepNegativeXOffsets(ActorIndex: Word);
begin
  case MapFacing of
    3:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 23;
            Slots^[ActorIndex].PixelOffsetY := 3;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 8;
            Slots^[ActorIndex].PixelOffsetY := 12;
          end;
      end;
    1:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 23;
            Slots^[ActorIndex].PixelOffsetY := 3;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 8;
            Slots^[ActorIndex].PixelOffsetY := 12;
          end;
      end;
    0:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 11;
            Slots^[ActorIndex].PixelOffsetY := 3;
          end;
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 26;
            Slots^[ActorIndex].PixelOffsetY := 12;
          end;
      end;
    2:
      case Slots^[ActorIndex].KindSpecificSecondWord of
        0:
          begin
            Slots^[ActorIndex].PixelOffsetX := 11;
            Slots^[ActorIndex].PixelOffsetY := 3;
          end;
        1:
          begin
            Slots^[ActorIndex].PixelOffsetX := 26;
            Slots^[ActorIndex].PixelOffsetY := 12;
          end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x0014109f }
{ ADDRESS: ERWEITERT 0x0014109f }
{ ADDRESS: MAIN 0x0013109f }
procedure AdvanceActorSlotState(ActorIndex: Word);
type
  { Native reserves BP-6 without reading or writing it. }
  TActorStepProbeFrame = packed record Reserved: Word; ProbeTileX, ProbeTileY: SmallInt; end;
  TActorTilePair = packed record X, Y: SmallInt; end;
  TActorStateDispatchSlot = packed record
    TileX, TileY, PixelOffsetX, PixelOffsetY, Direction, SpriteIndex: SmallInt;
    ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
    UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    KindSpecificCounter: SmallInt;
    KindSpecificLimit: LongInt;
    case Byte of
      0: (KindSpecificFirstWord, KindSpecificSecondWord, KindSpecificThirdWord,
          KindSpecificFourthWord, KindSpecificTailWord: SmallInt);
      1: (Target, Origin: TActorTilePair; Tail: SmallInt);
  end;
  TActorStateDispatchSlots = array[0..MAP.LastActorSlotIndex] of TActorStateDispatchSlot;
  PActorStateDispatchSlots = ^TActorStateDispatchSlots;
  TActorSpriteCycleView = packed record
    Prefix: array[0..433] of Byte;
    SpriteOffsets: array[0..61] of Word;
  end;
  TActorProbeRotationView = packed record
    Prefix: array[0..211] of Byte;
    Steps: array[0..3, 0..1] of SmallInt;
  end;
  TActorMotionTimings = packed record
    Prefix: array[0..99] of Byte;
    LimitsByDirection: array[0..7] of SmallInt;
  end;
{$IFDEF WIN32}
const
  ActorStrideCheck = 1 div Ord(SizeOf(TActorStateDispatchSlot) = SizeOf(MAP.TActorRuntimeStateView));
{$ENDIF}
var
  Frame: TActorStepProbeFrame;
  RouteMask: SmallInt absolute MAP.ActorRouteMask;
  SpriteCycle: TActorSpriteCycleView absolute UBERMENU.Data3A00;
  Rotations: TActorProbeRotationView absolute UBERMENU.Data3C00;
  Timings: TActorMotionTimings absolute UBERMENU.Data3C00;
  Sprites: ANIM.TAnimationLookupSpan absolute UBERMENU.AnimationLookupSpan;
  Actors: PActorStateDispatchSlots absolute MAP.Slots;
begin
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    case Actors^[ActorIndex].Kind of
      MAP.TennisActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              SpriteCycle.SpriteOffsets[(Actors^[ActorIndex].KindSpecificCounter +
                  Actors^[ActorIndex].TileX +
                  Actors^[ActorIndex].TileY) mod 10] + 24;
        end;
      MAP.WhaleActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            RemoveActorSlot(ActorIndex);
            Dec(SpawnedWhaleCount);
            PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
              Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
          end
          else
          begin
            Actors^[ActorIndex].SpriteIndex :=
              SpriteCycle.SpriteOffsets[Actors^[ActorIndex].KindSpecificCounter mod 28 + 22] + 24;
            if Actors^[ActorIndex].KindSpecificCounter mod 28 = 0 then
            begin
{$IFDEF PLUS}
              { In a LAN game one player's view must not lead the whales of both. }
              Frame.ProbeTileX := Actors^[ActorIndex].TileX +
                Rotations.Steps[DATEN.MapFacing * Ord(not DATEN.LanMatch), 0];
              Frame.ProbeTileY := Actors^[ActorIndex].TileY +
                Rotations.Steps[DATEN.MapFacing * Ord(not DATEN.LanMatch), 1];
{$ELSE}
              Frame.ProbeTileX := Actors^[ActorIndex].TileX + Rotations.Steps[DATEN.MapFacing, 0];
              Frame.ProbeTileY := Actors^[ActorIndex].TileY + Rotations.Steps[DATEN.MapFacing, 1];
{$ENDIF}
              if (Frame.ProbeTileX > 0) and (Frame.ProbeTileX < MAP.LastMapTileIndex) and (Frame.ProbeTileY > 0) and
                (Frame.ProbeTileY < MAP.LastMapTileIndex) then
              begin
                if (ReadBoundedTerrainBaseKind(Frame.ProbeTileX, Frame.ProbeTileY) = WaterTerrainKind) and
                  (ReadBoundedTerrainSlopeKind(Frame.ProbeTileX, Frame.ProbeTileY) = FlatTerrainSlopeKind) and
                  (ReadBoundedActorTileState(0, Frame.ProbeTileY, Frame.ProbeTileX) = EmptyActorTileState) then
                begin
                  if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                    PlaySoundEffect(SoundWhale);
                  PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                    Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
                  Actors^[ActorIndex].TileY := Frame.ProbeTileY;
                  Actors^[ActorIndex].TileX := Frame.ProbeTileX;
                  PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                    Actors^[ActorIndex].TileY] := MAP.WhaleActorKind;
                end
                else
                begin
                  Dec(SpawnedWhaleCount);
                  RemoveActorSlot(ActorIndex);
                  PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                    Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
                end;
              end
              else
              begin
                Dec(SpawnedWhaleCount);
                RemoveActorSlot(ActorIndex);
                PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                  Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
              end;
            end;
          end;
        end;
      MAP.PowerPlantActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 227;
            if Actors^[ActorIndex].KindSpecificCounter = 7 then
            begin
              Actors^[ActorIndex].PixelOffsetX := -11;
              Actors^[ActorIndex].PixelOffsetY := -13;
            end;
          end;
        end;
      MAP.SewagePlantActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter div 2 + 239;
        end;
      MAP.SharkActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            RemoveActorSlot(ActorIndex);
            Dec(SpawnedSharkCount);
            PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
              Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
          end
          else
            Actors^[ActorIndex].SpriteIndex :=
              SpriteCycle.SpriteOffsets[(Actors^[ActorIndex].KindSpecificCounter +
                  Actors^[ActorIndex].TileX +
                  Actors^[ActorIndex].TileY) mod 12 + 10] + 24;
        end;
      MAP.ElephantActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 259;
        end;
      MAP.LionActorKind:
        begin
          if (IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0) and
            (Actors^[ActorIndex].KindSpecificCounter = 0) then
            PlaySoundEffect(SoundLion);
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 267;
        end;
      30:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 275;
        end;
      31:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 283;
        end;
      MAP.ConstructionSiteActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 339;
        end;
      39:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter div 2 + 359;
        end;
      40:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 8 + 364;
        end;
      41:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 372;
        end;
      MAP.Surfer1ActorKind, MAP.Surfer2ActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificLimit);
          if Actors^[ActorIndex].KindSpecificLimit > 15 then
          begin
            Actors^[ActorIndex].KindSpecificLimit := 0;
            PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
              Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
            Actors^[ActorIndex].TileX := Actors^[ActorIndex].TileX +
              Directions.MotionDeltas[Actors^[ActorIndex].Direction].X;
            Actors^[ActorIndex].TileY := Actors^[ActorIndex].TileY +
              Directions.MotionDeltas[Actors^[ActorIndex].Direction].Y;
            PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                Actors^[ActorIndex].TileY] :=
              Actors^[ActorIndex].Kind;
          end;
          if (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[Actors^[ActorIndex].Direction,
                Integer(Actors^[ActorIndex].KindSpecificLimit)].X = 31) and
            (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[Actors^[ActorIndex].Direction,
                Integer(Actors^[ActorIndex].KindSpecificLimit)].Y = 15) then
          begin
            RouteMask := 0;
            if Actors^[ActorIndex].TileX >
              Actors^[ActorIndex].KindSpecificFirstWord then
              RouteMask := RouteMask + 1;
            if Actors^[ActorIndex].TileX <
              Actors^[ActorIndex].KindSpecificFirstWord then
              RouteMask := RouteMask + 2;
            if Actors^[ActorIndex].TileY >
              Actors^[ActorIndex].KindSpecificSecondWord then
              RouteMask := RouteMask + 4;
            if Actors^[ActorIndex].TileY <
              Actors^[ActorIndex].KindSpecificSecondWord then
              RouteMask := RouteMask + 8;
            if Directions.DirectionToMotion[RouteMask] = NoRouteDirection then
              ChooseRandomActorTargetOrRemove(5, ActorIndex, 20)
            else
            begin
              Actors^[ActorIndex].Direction := Directions.DirectionToMotion[RouteMask];
              Actors^[ActorIndex].KindSpecificLimit :=
                Timings.LimitsByDirection[Actors^[ActorIndex].Direction];
            end;
            if CanActorStepToClearTile(Actors^[ActorIndex].Direction, ActorIndex) = 0 then
            begin
              ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
              RouteMask := 0;
              if Actors^[ActorIndex].TileX >
                Actors^[ActorIndex].KindSpecificFirstWord then
                RouteMask := RouteMask + 1;
              if Actors^[ActorIndex].TileX <
                Actors^[ActorIndex].KindSpecificFirstWord then
                RouteMask := RouteMask + 2;
              if Actors^[ActorIndex].TileY >
                Actors^[ActorIndex].KindSpecificSecondWord then
                RouteMask := RouteMask + 4;
              if Actors^[ActorIndex].TileY <
                Actors^[ActorIndex].KindSpecificSecondWord then
                RouteMask := RouteMask + 8;
              if Directions.DirectionToMotion[RouteMask] = NoRouteDirection then
                ChooseRandomActorTargetOrRemove(5, ActorIndex, 20)
              else
              begin
                Actors^[ActorIndex].Direction := Directions.DirectionToMotion[RouteMask];
                Actors^[ActorIndex].KindSpecificLimit :=
                  Timings.LimitsByDirection[Actors^[ActorIndex].Direction];
              end;
              if CanActorStepToClearTile(Actors^[ActorIndex].Direction, ActorIndex) = 0 then
                RemoveActorSlot(ActorIndex);
            end;
          end;
          UpdateSurfChampionshipSpriteOffsets(ActorIndex);
        end;
      MAP.HarborShip1ActorKind, MAP.HarborShip2ActorKind, MAP.HarborShip3ActorKind:
        begin
          if Actors^[ActorIndex].KindSpecificCounter = 0 then
          begin
            Inc(Actors^[ActorIndex].KindSpecificLimit);
            if Actors^[ActorIndex].KindSpecificLimit > 15 then
            begin
              Actors^[ActorIndex].KindSpecificLimit := 0;
              PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
              Actors^[ActorIndex].TileX := Actors^[ActorIndex].TileX +
                Directions.MotionDeltas[Actors^[ActorIndex].Direction].X;
              Actors^[ActorIndex].TileY := Actors^[ActorIndex].TileY +
                Directions.MotionDeltas[Actors^[ActorIndex].Direction].Y;
              PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                  Actors^[ActorIndex].TileY] :=
                Actors^[ActorIndex].Kind;
            end;
            if (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[Actors^[ActorIndex].Direction,
                  Integer(Actors^[ActorIndex].KindSpecificLimit)].X = 31) and
              (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[Actors^[ActorIndex].Direction,
                  Integer(Actors^[ActorIndex].KindSpecificLimit)].Y = 15) then
            begin
              if Actors^[ActorIndex].KindSpecificTailWord = 0 then
              begin
                RouteMask := 0;
                if Actors^[ActorIndex].TileX >
                  Actors^[ActorIndex].KindSpecificFirstWord then
                  RouteMask := RouteMask + 1;
                if Actors^[ActorIndex].TileX <
                  Actors^[ActorIndex].KindSpecificFirstWord then
                  RouteMask := RouteMask + 2;
                if Actors^[ActorIndex].TileY >
                  Actors^[ActorIndex].KindSpecificSecondWord then
                  RouteMask := RouteMask + 4;
                if Actors^[ActorIndex].TileY <
                  Actors^[ActorIndex].KindSpecificSecondWord then
                  RouteMask := RouteMask + 8;
                if Directions.DirectionToMotion[RouteMask] = NoRouteDirection then
                begin
                  if (Actors^[ActorIndex].TileX =
                      Actors^[ActorIndex].KindSpecificFirstWord) and
                    (Actors^[ActorIndex].TileY =
                      Actors^[ActorIndex].KindSpecificSecondWord) then
                  begin
                    Actors^[ActorIndex].Target := Actors^[ActorIndex].Origin;
                    Actors^[ActorIndex].KindSpecificCounter := 100;
                    Actors^[ActorIndex].Direction := ResolveAdjacentHarborHeading(ActorIndex);
                    if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                      PlaySoundEffect(SoundFoghorn);
                  end;
                  if (Actors^[ActorIndex].TileX =
                      Actors^[ActorIndex].KindSpecificThirdWord) and
                    (Actors^[ActorIndex].TileY =
                      Actors^[ActorIndex].KindSpecificFourthWord) then
                    RemoveActorSlot(ActorIndex);
                end
                else
                begin
                  Actors^[ActorIndex].Direction := Directions.DirectionToMotion[RouteMask];
                  Actors^[ActorIndex].KindSpecificLimit :=
                    Timings.LimitsByDirection[Actors^[ActorIndex].Direction];
                end;
                if IsActorDirectionBlocked(Actors^[ActorIndex].Direction, ActorIndex) = 1 then
                  ChooseActorDetourOrRemove(ActorIndex);
              end
              else if IsActorDirectionTerrainBlocked(Actors^[ActorIndex].Direction,
                ActorIndex) = 1 then
                RemoveActorSlot(ActorIndex)
              else if (Actors^[ActorIndex].TileX +
                  Directions.MotionDeltas[Actors^[ActorIndex].Direction].X > 0) and
                (Actors^[ActorIndex].TileX +
                  Directions.MotionDeltas[Actors^[ActorIndex].Direction].X <
                  MAP.LastMapTileIndex) and
                (Actors^[ActorIndex].TileY +
                  Directions.MotionDeltas[Actors^[ActorIndex].Direction].Y > 0) and
                (Actors^[ActorIndex].TileY +
                  Directions.MotionDeltas[Actors^[ActorIndex].Direction].Y <
                  MAP.LastMapTileIndex) then
              begin
                PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                  Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
                PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX +
                      Directions.MotionDeltas[Actors^[ActorIndex].Direction].X,
                    Actors^[ActorIndex].TileY +
                      Directions.MotionDeltas[Actors^[ActorIndex].Direction].Y] :=
                  Actors^[ActorIndex].Kind;
                Dec(Actors^[ActorIndex].KindSpecificTailWord);
              end
              else
                RemoveActorSlot(ActorIndex);
            end;
          end
          else
          begin
            Dec(Actors^[ActorIndex].KindSpecificCounter);
            { kept: the 34, 35, 36 arm already fixes Kind; dropping the test changes the generated code. }
            if Actors^[ActorIndex].Kind in [MAP.HarborShip1ActorKind..MAP.HarborShip3ActorKind] then
              UpdateHarborActorSpriteOffsets(ActorIndex);
          end;
          if Actors^[ActorIndex].Kind in [MAP.HarborShip1ActorKind..MAP.HarborShip3ActorKind] then
            UpdateHarborActorSpriteOffsets(ActorIndex);
        end;
      MAP.HelicopterActorKind:
        begin
          case Actors^[ActorIndex].KindSpecificFirstWord of
            3:
              begin
                Dec(Actors^[ActorIndex].KindSpecificCounter);
                if Actors^[ActorIndex].KindSpecificCounter = 0 then
                  Actors^[ActorIndex].KindSpecificFirstWord := 0;
              end;
            4:
              begin
                Dec(Actors^[ActorIndex].KindSpecificCounter);
                if Actors^[ActorIndex].KindSpecificCounter = 0 then
                begin
                  RemoveActorSlot(ActorIndex);
                  PrimaryActorTileStateMap^[Actors^[ActorIndex].TileX,
                    Actors^[ActorIndex].TileY] := MAP.EmptyActorTileState;
                end;
              end;
            0:
              begin
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundHelicopter);
                if Actors^[ActorIndex].KindSpecificTailWord < MAP.AirActorCruiseElevation then
                  Actors^[ActorIndex].KindSpecificTailWord :=
                    Actors^[ActorIndex].KindSpecificTailWord + 3
                else
                begin
                  Actors^[ActorIndex].KindSpecificFirstWord := 2;
                  Actors^[ActorIndex].KindSpecificSecondWord := 8;
                  Actors^[ActorIndex].KindSpecificFourthWord := 0;
                  Actors^[ActorIndex].KindSpecificCounter := Random(5) + 3;
                  Actors^[ActorIndex].KindSpecificThirdWord :=
                    Actors^[ActorIndex].KindSpecificCounter;
                end;
              end;
            1:
              if Actors^[ActorIndex].KindSpecificTailWord > 0 then
              begin
                Actors^[ActorIndex].KindSpecificTailWord :=
                  Actors^[ActorIndex].KindSpecificTailWord - 3;
                if Actors^[ActorIndex].KindSpecificTailWord <= 0 then
                begin
                  Actors^[ActorIndex].KindSpecificTailWord := 0;
                  Actors^[ActorIndex].KindSpecificFirstWord := 4;
                  Actors^[ActorIndex].KindSpecificCounter := 20;
                end;
              end;
            2:
              begin
                Inc(Actors^[ActorIndex].KindSpecificLimit);
                if Actors^[ActorIndex].KindSpecificLimit >
                  Directions.Ranges[Actors^[ActorIndex].Direction].LastFrame then
                begin
                  Actors^[ActorIndex].KindSpecificLimit := 0;
                  Actors^[ActorIndex].TileX := Actors^[ActorIndex].TileX +
                    Directions.MotionDeltas[Actors^[ActorIndex].Direction].X;
                  Actors^[ActorIndex].TileY := Actors^[ActorIndex].TileY +
                    Directions.MotionDeltas[Actors^[ActorIndex].Direction].Y;
                  Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].TileX :=
                    Actors^[ActorIndex].TileX;
                  Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].TileY :=
                    Actors^[ActorIndex].TileY;
                end;
                if (ANIM.PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
                      Actors^[ActorIndex].Direction,
                      Integer(Actors^[ActorIndex].KindSpecificLimit)].X = 31) and
                  (ANIM.PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
                      Actors^[ActorIndex].Direction,
                      Integer(Actors^[ActorIndex].KindSpecificLimit)].Y = 15) then
                begin
                  Inc(Actors^[ActorIndex].KindSpecificFourthWord);
                  if Actors^[ActorIndex].KindSpecificFourthWord =
                    Actors^[ActorIndex].KindSpecificThirdWord then
                  begin
                    Actors^[ActorIndex].KindSpecificFourthWord := 0;
                    Actors^[ActorIndex].Direction :=
                      AdjustOctantDirectionOnce(Actors^[ActorIndex].Direction + 1);
                    Dec(Actors^[ActorIndex].KindSpecificSecondWord);
                    if Actors^[ActorIndex].KindSpecificSecondWord = 0 then
                      Actors^[ActorIndex].KindSpecificFirstWord := 1;
                  end;
                  Actors^[ActorIndex].KindSpecificLimit :=
                    Directions.Ranges[Actors^[ActorIndex].Direction].InitialFrame;
                end;
              end;
          end;
          UpdateHelicopterSpritesAndOffsets(ActorIndex);
        end;
      48:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 432;
        end;
      49:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 438;
        end;
      50:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 447;
        end;
      51:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 454;
        end;
      52:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 461;
            if Actors^[ActorIndex].KindSpecificCounter = 6 then
            begin
              Actors^[ActorIndex].PixelOffsetX := 8;
              Actors^[ActorIndex].PixelOffsetY := 3;
            end;
          end;
        end;
      53:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            Dec(Actors^[ActorIndex].KindSpecificSecondWord);
            UpdateActorNegativeYOffsets(ActorIndex);
            if Actors^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(Actors^[ActorIndex].TileY);
              Dec(Actors^[ActorIndex].KindSpecificFirstWord);
              Actors^[ActorIndex].KindSpecificSecondWord := 4;
            end;
            if Actors^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            Actors^[ActorIndex].KindSpecificCounter := 1;
          end;
          Actors^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 53] +
            Actors^[ActorIndex].KindSpecificCounter;
        end;
      54:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            Dec(Actors^[ActorIndex].KindSpecificSecondWord);
            UpdateActorNegativeXOffsets(ActorIndex);
            if Actors^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(Actors^[ActorIndex].TileX);
              Dec(Actors^[ActorIndex].KindSpecificFirstWord);
              Actors^[ActorIndex].KindSpecificSecondWord := 4;
            end;
            if Actors^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            Actors^[ActorIndex].KindSpecificCounter := 1;
          end;
          Actors^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 54] +
            Actors^[ActorIndex].KindSpecificCounter;
        end;
      55:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            Dec(Actors^[ActorIndex].KindSpecificSecondWord);
            UpdateActorTwoStepNegativeYOffsets(ActorIndex);
            if Actors^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(Actors^[ActorIndex].TileY);
              Dec(Actors^[ActorIndex].KindSpecificFirstWord);
              Actors^[ActorIndex].KindSpecificSecondWord := 2;
            end;
            if Actors^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            Actors^[ActorIndex].KindSpecificCounter := 1;
          end;
          Actors^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 55] +
            Actors^[ActorIndex].KindSpecificCounter;
        end;
      56:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            Dec(Actors^[ActorIndex].KindSpecificSecondWord);
            UpdateActorTwoStepNegativeXOffsets(ActorIndex);
            if Actors^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(Actors^[ActorIndex].TileX);
              Dec(Actors^[ActorIndex].KindSpecificFirstWord);
              Actors^[ActorIndex].KindSpecificSecondWord := 2;
            end;
            if Actors^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            Actors^[ActorIndex].KindSpecificCounter := 1;
          end;
          Actors^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 56] +
            Actors^[ActorIndex].KindSpecificCounter;
        end;
      57:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            Dec(Actors^[ActorIndex].TileY);
            Dec(Actors^[ActorIndex].KindSpecificFirstWord);
            if Actors^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            Actors^[ActorIndex].KindSpecificCounter := 1;
          end;
          Actors^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 57] +
            Actors^[ActorIndex].KindSpecificCounter;
        end;
      58:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
          begin
            Dec(Actors^[ActorIndex].TileX);
            Dec(Actors^[ActorIndex].KindSpecificFirstWord);
            if Actors^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            Actors^[ActorIndex].KindSpecificCounter := 1;
          end;
          Actors^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 58] +
            Actors^[ActorIndex].KindSpecificCounter;
        end;
      MAP.DiscoActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 2 + 502;
        end;
      60:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter div 2 + 504;
        end;
      61:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter div 2 + 514;
        end;
      62:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter div 2 + 524;
        end;
      63:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 533;
        end;
      64:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter div 2 + 543;
        end;
      MAP.MissHolidayActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 553;
        end;
      66:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 563;
        end;
      67:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 573;
        end;
      68:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 583;
        end;
      69:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 593;
        end;
      MAP.FirstGolfActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 603;
        end;
      MAP.FirstGolfActorKind + 1:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 613;
        end;
      MAP.FirstGolfActorKind + 2:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 623;
        end;
      MAP.FirstGolfActorKind + 3:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 633;
        end;
      MAP.FirstGolfActorKind + 4:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 643;
        end;
      MAP.LastGolfActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter + 653;
        end;
      MAP.FirstTennisEventActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 663;
        end;
      MAP.FirstTennisEventActorKind + 1:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 673;
        end;
      MAP.FirstTennisEventActorKind + 2:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 663;
        end;
      MAP.LastTennisEventActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificCounter);
          if Actors^[ActorIndex].KindSpecificCounter >=
            Actors^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
            Actors^[ActorIndex].SpriteIndex :=
              Actors^[ActorIndex].KindSpecificCounter mod 10 + 663;
        end;
    end;
  case Actors^[ActorIndex].Kind of
    MAP.ShortTileHighlightActorKind:
      begin
        Inc(Actors^[ActorIndex].KindSpecificCounter);
        if Actors^[ActorIndex].KindSpecificCounter >=
          Actors^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex);
      end;
    MAP.LongTileHighlightActorKind:
      begin
        Inc(Actors^[ActorIndex].KindSpecificCounter);
        if Actors^[ActorIndex].KindSpecificCounter >=
          Actors^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex);
      end;
    MAP.ExplosionActorKind:
      begin
        Inc(Actors^[ActorIndex].KindSpecificCounter);
        if Actors^[ActorIndex].KindSpecificCounter >=
          Actors^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex)
        else
          Actors^[ActorIndex].SpriteIndex :=
            Actors^[ActorIndex].KindSpecificCounter + 219;
      end;
    MAP.DemolitionActorKind:
      begin
        Inc(Actors^[ActorIndex].KindSpecificCounter);
        if Actors^[ActorIndex].KindSpecificCounter >=
          Actors^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex)
        else
          Actors^[ActorIndex].SpriteIndex :=
            Actors^[ActorIndex].KindSpecificCounter + 331;
      end;
    MAP.FloatingValueActorKind:
      begin
        Dec(Actors^[ActorIndex].PixelOffsetY);
        if Actors^[ActorIndex].PixelOffsetY = 0 then RemoveActorSlot(ActorIndex);
      end;
    MAP.OilSpill1ActorKind, MAP.OilSpill2ActorKind, MAP.OilSpill3ActorKind:
      begin
        Inc(Actors^[ActorIndex].KindSpecificCounter);
        if Actors^[ActorIndex].KindSpecificCounter >=
          Actors^[ActorIndex].KindSpecificLimit then
          Actors^[ActorIndex].KindSpecificCounter := 0;
        Actors^[ActorIndex].SpriteIndex :=
          (Actors^[ActorIndex].Kind - MAP.OilSpill1ActorKind) * 3 + 399 +
          Actors^[ActorIndex].KindSpecificCounter div 10;
      end;
  end;
end;
end.
