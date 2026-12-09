unit OBJEKT;
{ Pascal reconstruction of German code segment 19 (14811 bytes).
  Role: object motion, dispatch and event callbacks.
  Published members follow native RTTI and form streams.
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
  TerrainPathPointBounds: array[0..12, 0..3] of Integer absolute UBERMENU.TerrainPathPointBoundsBytes;


implementation

{$IFDEF ENGLISH}
uses DUMMY, BACKGROU, DATEN, WAVEFX, SCHLUSS, ANIM, SOUND, MAP;
{$ELSE}
uses BACKGROU, DUMMY, DATEN, SCHLUSS, ANIM, SOUND, MAP;
{$ENDIF}


{$F-}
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

{ ADDRESS: MAIN 0x001300ef }
function GetNearestMapCorner(Position: LongInt): LongInt;
const
  LastCornerIndex = 3;
type
  TPackedTilePoint = packed record TileX, TileY: Word; end;
  TMapCornerCoordinateView = packed record
    Prefix: array[0..227] of Byte;
    Corners: array[0..LastCornerIndex, 0..1] of Word;
  end;
  TPackedMapCorners = array[0..LastCornerIndex] of LongInt;
  PPackedMapCorners = ^TPackedMapCorners;
var
  InputPoint: TPackedTilePoint absolute Position;
  CornerIndex: Integer;
  CornerDistances: array[0..LastCornerIndex] of Integer;
  BestDistance, BestCorner: Integer;
  MapCorners: TMapCornerCoordinateView absolute UBERMENU.Data3C00;
begin
  BestDistance := 5000;
  CornerDistances[0] := Abs(Integer(InputPoint.TileX) - Integer(MapCorners.Corners[0, 0])) +
    Abs(Integer(InputPoint.TileY) - Integer(MapCorners.Corners[0, 1]));
  CornerDistances[1] := Abs(Integer(InputPoint.TileX) - Integer(MapCorners.Corners[1, 0])) +
    Abs(Integer(InputPoint.TileY) - Integer(MapCorners.Corners[1, 1]));
  CornerDistances[2] := Abs(Integer(InputPoint.TileX) - Integer(MapCorners.Corners[2, 0])) +
    Abs(Integer(InputPoint.TileY) - Integer(MapCorners.Corners[2, 1]));
  CornerDistances[3] := Abs(Integer(InputPoint.TileX) - Integer(MapCorners.Corners[3, 0])) +
    Abs(Integer(InputPoint.TileY) - Integer(MapCorners.Corners[3, 1]));
  for CornerIndex := 0 to LastCornerIndex do
    if CornerDistances[CornerIndex] < BestDistance then
    begin
      BestDistance := CornerDistances[CornerIndex];
      BestCorner := CornerIndex;
    end;
  GetNearestMapCorner := PPackedMapCorners(@MapCorners.Corners)^[BestCorner];
end;

{ ADDRESS: MAIN 0x001301c0 }
function IsActorNavigationTileClear(TileY, TileX, UnusedActorIndex: Word): Boolean;
begin
  if (ReadBoundedTerrainBaseKind(TileX, TileY) = WaterTerrainKind) and (ReadBoundedTerrainSlopeKind(TileX, TileY) = 16) and
     (ReadBoundedActorTileState(0, TileY, TileX) = 255) and (ReadBoundedStructureTileKind(TileX, TileY) = 255) then
    IsActorNavigationTileClear := True
  else
    IsActorNavigationTileClear := False;
end;

{$F-}
{ ADDRESS: MAIN 0x00130217 }
function IsActorDirectionBlocked(Direction: Integer; ActorIndex: Word): Byte;
var
  NextTileY, NextTileX: Integer;
  Directions: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
begin
  if (Direction >= 0) and (Direction <= 7) then
  begin
    NextTileX := Integer(Slots^[ActorIndex].TileX) + Directions.MotionDeltas[Direction].X;
    NextTileY := Integer(Slots^[ActorIndex].TileY) + Directions.MotionDeltas[Direction].Y;
    if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) = WaterTerrainKind) and
      (ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) = 16) and
       (ReadBoundedStructureTileKind(NextTileX, NextTileY) = 255) and
       (ReadBoundedActorTileState(0, NextTileY, NextTileX) = 255) then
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001302c3 }
function IsActorDirectionTerrainBlocked(Direction: Integer; ActorIndex: Word): Byte;
var
  NextTileY, NextTileX: Integer;
  Directions: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
begin
  if (Direction >= 0) and (Direction <= 7) then
  begin
    NextTileX := Integer(Slots^[ActorIndex].TileX) + Directions.MotionDeltas[Direction].X;
    NextTileY := Integer(Slots^[ActorIndex].TileY) + Directions.MotionDeltas[Direction].Y;
    if (ReadBoundedTerrainBaseKind(NextTileX, NextTileY) = WaterTerrainKind) and
      (ReadBoundedTerrainSlopeKind(NextTileX, NextTileY) = 16) and
       (ReadBoundedStructureTileKind(NextTileX, NextTileY) = 255) then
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00130357 }
function CanActorStepToClearTile(Direction, ActorIndex: Word): Byte;
var
  NextTileY, NextTileX: Integer;
  Directions: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
begin
  NextTileX := Integer(Slots^[ActorIndex].TileX) + Directions.MotionDeltas[Direction].X;
  NextTileY := Integer(Slots^[ActorIndex].TileY) + Directions.MotionDeltas[Direction].Y;
  if IsActorNavigationTileClear(NextTileY, NextTileX, ActorIndex) then
    CanActorStepToClearTile := 1
  else
    CanActorStepToClearTile := 0;
end;
{$F+}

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
      AttemptIndex := LastAttempt;
      PActorStates(Slots)^[ActorIndex].KindSpecificFirstWord := TargetX;
      PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord := TargetY;
    end
    else if AttemptIndex = LastAttempt then
      RemoveActorSlot(ActorIndex);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00130497 }
function AdjustOctantDirectionOnce(Direction: Integer): Integer;
const
  OctantCount = 8;
var
  UnusedDirectionTemp: Integer;
begin
  if Direction > OctantCount - 1 then
    AdjustOctantDirectionOnce := Direction - OctantCount
  else if Direction < 0 then
    AdjustOctantDirectionOnce := Direction + OctantCount
  else
    AdjustOctantDirectionOnce := Direction;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001304ca }
function IsOutsideInnerMapBounds(UnusedInput, TileX, TileY: Integer): Boolean;
begin
  if (TileX > 0) and (TileX < 250) and (TileY > 0) and (TileY < 250) then
    IsOutsideInnerMapBounds := False
  else
    IsOutsideInnerMapBounds := True;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001304f9 }
procedure ChooseActorDetourOrRemove(ActorIndex: Word);
type
  TDetourTilePoint = packed record
    case Byte of
      0: (TileX, TileY: Word);
      1: (Value: LongInt);
  end;
  TActorDetourDirectionOrderView = packed record
    Prefix: array[0..115] of Byte;
    Rows: array[0..7, 0..5] of Integer;
  end;
var
  ProbeIndex, ChoiceIndex: Word;
  Coords: TDetourTilePoint;
  Direction: Integer;
  Clear, Found: Boolean;
  RandomRow: Word;
  Directions: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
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
      Coords.TileX := Slots^[ActorIndex].TileX + Word(Word(Directions.MotionDeltas[Direction].X) * ProbeIndex);
      Coords.TileY := Slots^[ActorIndex].TileY + Word(Word(Directions.MotionDeltas[Direction].Y) * ProbeIndex);
      if (ReadBoundedTerrainBaseKind(Coords.TileX, Coords.TileY) <> WaterTerrainKind) or
        (ReadBoundedTerrainSlopeKind(Coords.TileX, Coords.TileY) <> 16) or
         IsOutsideInnerMapBounds(ActorIndex, Coords.TileX, Coords.TileY) then
      begin
        Clear := False;
        Break;
      end;
    end;
    if Clear then
    begin
      PActorStates(Slots)^[ActorIndex].KindSpecificTailWord := 9;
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
      Coords.Value := PActorStates(Slots)^[ActorIndex].Position;
      Clear := True;
      Direction := AdjustOctantDirectionOnce(Integer(Slots^[ActorIndex].KindSpecificSelector) +
        Permutations.Rows[RandomRow, ChoiceIndex]);
      for ProbeIndex := 0 to 4 do
      begin
        if (ReadBoundedTerrainBaseKind(Coords.TileX, Coords.TileY) <> WaterTerrainKind) or
          (ReadBoundedTerrainSlopeKind(Coords.TileX, Coords.TileY) <>
          16) or
           IsOutsideInnerMapBounds(ActorIndex, Coords.TileX, Coords.TileY) then
        begin
          Clear := False;
          Break;
        end;
      end;
      if Clear then
      begin
        PActorStates(Slots)^[ActorIndex].KindSpecificTailWord := 4;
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

{ ADDRESS: MAIN 0x00130745 }
procedure UpdateActorNegativeYOffsets(ActorIndex: Word);
begin
  case MapFacing of
    0:
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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

{ ADDRESS: MAIN 0x00130a14 }
procedure UpdateActorNegativeXOffsets(ActorIndex: Word);
begin
  case MapFacing of
    3:
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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

{ ADDRESS: MAIN 0x00130ce3 }
procedure UpdateActorTwoStepNegativeYOffsets;
begin
  case MapFacing of
    3:
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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

{ ADDRESS: MAIN 0x00130e6d }
procedure UpdateActorTwoStepNegativeXOffsets;
begin
  case MapFacing of
    3:
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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
      case PActorStates(Slots)^[ActorIndex].KindSpecificSecondWord of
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

{ ADDRESS: MAIN 0x0013109f }
procedure AdvanceActorSlotState(ActorIndex: Word);
type
  { Native reserves BP-6 without reading or writing it. }
  TActorStepProbeFrame = packed record Reserved: Word; ProbeTileX, ProbeTileY: Integer; end;
  TActorTilePair = packed record X, Y: Integer; end;
  TActorStateDispatchSlot = packed record
    TileX, TileY, PixelOffsetX, PixelOffsetY, Direction, SpriteIndex: Integer;
    Pad: array[0..7] of Byte;
    UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup,
      Visible, Kind: Byte;
    KindSpecificCounter: Integer;
    KindSpecificLimit: LongInt;
    case Byte of
      0: (KindSpecificFirstWord, KindSpecificSecondWord, KindSpecificThirdWord,
          KindSpecificFourthWord, KindSpecificTailWord: Integer);
      1: (Target, Finish: TActorTilePair; Tail: Integer);
  end;
  TActorStateDispatchSlots = array[0..1600] of TActorStateDispatchSlot;
  PActorStateDispatchSlots = ^TActorStateDispatchSlots;
  TActorSpriteCycleView = packed record
    Prefix: array[0..433] of Byte;
    SpriteOffsets: array[0..61] of Word;
  end;

  TActorProbeRotationView = packed record
    Prefix: array[0..211] of Byte;
    Steps: array[0..3, 0..1] of Integer;
  end;
  TActorRouteDirectionView = packed record
    Prefix: array[0..401] of Byte;
    DirectionByRoute: array[0..15] of Byte;
  end;
  TActorMotionTimings = packed record
    Prefix: array[0..99] of Byte;
    LimitsByDirection: array[0..7] of Integer;
  end;
var
  Frame: TActorStepProbeFrame;
  Routing: Integer absolute MAP.ActorRouteMask;
  SpriteCycle: TActorSpriteCycleView absolute UBERMENU.Data3A00;
  Directions: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
  Rotations: TActorProbeRotationView absolute UBERMENU.Data3C00;
  Routes: TActorRouteDirectionView absolute UBERMENU.Data3600;
  Timings: TActorMotionTimings absolute UBERMENU.Data3C00;
  FrameRanges: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
  Sprites: ANIM.TAnimationLookupSpan absolute SCHLUSS.Data3200;
begin
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    case PActorStateDispatchSlots(Slots)^[ActorIndex].Kind of
      MAP.TennisActorKind:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex :=
              SpriteCycle.SpriteOffsets[(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter +
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileX
              + PActorStateDispatchSlots(Slots)^[ActorIndex].TileY) mod 10] + 24;

          end;
        end;
      MAP.WhaleActorKind:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            RemoveActorSlot(ActorIndex);
            Dec(SpawnedWhaleCount);
            PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
          end
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex :=
              SpriteCycle.SpriteOffsets[PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter mod 28 + 22] + 24;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter mod 28 = 0 then
            begin
              Frame.ProbeTileX := PActorStateDispatchSlots(Slots)^[ActorIndex].TileX + Rotations.Steps[DATEN.MapFacing, 0];
              Frame.ProbeTileY := PActorStateDispatchSlots(Slots)^[ActorIndex].TileY + Rotations.Steps[DATEN.MapFacing, 1];
              if (Frame.ProbeTileX > 0) and (Frame.ProbeTileX < 250) and (Frame.ProbeTileY > 0) and
                (Frame.ProbeTileY < 250) then
              begin
                if (ReadBoundedTerrainBaseKind(Frame.ProbeTileX, Frame.ProbeTileY) = WaterTerrainKind) and
                  (ReadBoundedTerrainSlopeKind(Frame.ProbeTileX, Frame.ProbeTileY) = 16) and
                   (ReadBoundedActorTileState(0, Frame.ProbeTileY, Frame.ProbeTileX) = 255) then
                begin
                  if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                    {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(1);
                  PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                    PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].TileY := Frame.ProbeTileY;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].TileX := Frame.ProbeTileX;
                  PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                    PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 2;
                end
                else
                begin
                  Dec(SpawnedWhaleCount);
                  RemoveActorSlot(ActorIndex);
                  PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                    PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
                end;
              end
              else
              begin
                Dec(SpawnedWhaleCount);
                RemoveActorSlot(ActorIndex);
                PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                  PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
              end;
            end;
          end;
        end;
      26:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 227;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 7 then
            begin
              PActorStateDispatchSlots(Slots)^[ActorIndex].PixelOffsetX := -11;
              PActorStateDispatchSlots(Slots)^[ActorIndex].PixelOffsetY := -13;
            end;
          end;
        end;
      27:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter div 2 +
              239;

          end;
        end;
      MAP.SharkActorKind:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            RemoveActorSlot(ActorIndex);
            Dec(SpawnedSharkCount);
            PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
          end
          else
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex :=
              SpriteCycle.SpriteOffsets[(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter +
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileX
              + PActorStateDispatchSlots(Slots)^[ActorIndex].TileY) mod 12 + 10] + 24;
        end;
      28:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 259;

          end;
        end;
      29:
        begin
          if (IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0) and
            (PActorStateDispatchSlots(Slots)^[ActorIndex]
            .KindSpecificCounter = 0) then
            {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(7);
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 267;

          end;
        end;
      30:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 275;

          end;
        end;
      31:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 283;

          end;
        end;
      MAP.ConstructionSiteActorKind:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 339;

          end;
        end;
      39:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter div 2 +
              359;

          end;
        end;
      40:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 8 +
              364;

          end;
        end;
      41:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 372;

          end;
        end;
      32, 33:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit > 15 then
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit := 0;
            PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
            PActorStateDispatchSlots(Slots)^[ActorIndex].TileX := PActorStateDispatchSlots(Slots)^[ActorIndex].TileX +
              Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].X;
            PActorStateDispatchSlots(Slots)^[ActorIndex].TileY := PActorStateDispatchSlots(Slots)^[ActorIndex].TileY +
              Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].Y;
            PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] :=
              PActorStateDispatchSlots(Slots)^[ActorIndex].Kind;
          end;
          if (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction,
            Integer(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit)].X = 31) and
             (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction,
            Integer(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit)].Y = 15) then
          begin
            Routing := 0;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].TileX >
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord then Routing := Routing + 1;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].TileX <
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord then Routing := Routing + 2;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].TileY >
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord then Routing := Routing + 4;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].TileY <
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord then Routing := Routing + 8;
            if Routes.DirectionByRoute[Routing] = 255 then
              ChooseRandomActorTargetOrRemove(5, ActorIndex, 20)
            else
            begin
              PActorStateDispatchSlots(Slots)^[ActorIndex].Direction := Routes.DirectionByRoute[Routing];
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit :=
                Timings.LimitsByDirection[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction];
            end;
            if CanActorStepToClearTile(PActorStateDispatchSlots(Slots)^[ActorIndex].Direction, ActorIndex) = 0 then
            begin
              ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
              Routing := 0;
              if PActorStateDispatchSlots(Slots)^[ActorIndex].TileX >
                PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord then Routing := Routing + 1;
              if PActorStateDispatchSlots(Slots)^[ActorIndex].TileX <
                PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord then Routing := Routing + 2;
              if PActorStateDispatchSlots(Slots)^[ActorIndex].TileY >
                PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord then Routing := Routing + 4;
              if PActorStateDispatchSlots(Slots)^[ActorIndex].TileY <
                PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord then Routing := Routing + 8;
              if Routes.DirectionByRoute[Routing] = 255 then
                ChooseRandomActorTargetOrRemove(5, ActorIndex, 20)
              else
              begin
                PActorStateDispatchSlots(Slots)^[ActorIndex].Direction := Routes.DirectionByRoute[Routing];
                PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit :=
                  Timings.LimitsByDirection[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction];
              end;
              if CanActorStepToClearTile(PActorStateDispatchSlots(Slots)^[ActorIndex].Direction, ActorIndex) = 0 then
                RemoveActorSlot(ActorIndex);
            end;
          end;
          UpdateSurfChampionshipSpriteOffsets(ActorIndex);
        end;
      34, 35, 36:
        begin
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 0 then
          begin
            Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit > 15 then
            begin
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit := 0;
              PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileX := PActorStateDispatchSlots(Slots)^[ActorIndex].TileX +
                Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].X;
              PActorStateDispatchSlots(Slots)^[ActorIndex].TileY := PActorStateDispatchSlots(Slots)^[ActorIndex].TileY +
                Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].Y;
              PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] :=
                PActorStateDispatchSlots(Slots)^[ActorIndex].Kind;
            end;
            if (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction,
              Integer(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit)].X = 31) and
              (ANIM.PAnimationFrames(CompactActorFrameTablePtr)^[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction,
              Integer(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit)].Y = 15) then
            begin
              if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord = 0 then
              begin
                Routing := 0;
                if PActorStateDispatchSlots(Slots)^[ActorIndex].TileX >
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord then Routing := Routing + 1;
                if PActorStateDispatchSlots(Slots)^[ActorIndex].TileX <
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord then Routing := Routing + 2;
                if PActorStateDispatchSlots(Slots)^[ActorIndex].TileY >
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord then Routing := Routing + 4;
                if PActorStateDispatchSlots(Slots)^[ActorIndex].TileY <
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord then Routing := Routing + 8;
                if Routes.DirectionByRoute[Routing] = 255 then
                begin
                  if (PActorStateDispatchSlots(Slots)^[ActorIndex].TileX =
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord)
                    and (PActorStateDispatchSlots(Slots)^[ActorIndex].TileY =
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord) then
                  begin
                    PActorStateDispatchSlots(Slots)^[ActorIndex].Target := PActorStateDispatchSlots(Slots)^[ActorIndex].Finish;
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 100;
                    PActorStateDispatchSlots(Slots)^[ActorIndex].Direction := ResolveAdjacentHarborHeading(ActorIndex);
                    if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                      {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(35);
                  end;
                  if (PActorStateDispatchSlots(Slots)^[ActorIndex].TileX =
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificThirdWord)
                    and (PActorStateDispatchSlots(Slots)^[ActorIndex].TileY =
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFourthWord) then
                    RemoveActorSlot(ActorIndex);
                end
                else
                begin
                  PActorStateDispatchSlots(Slots)^[ActorIndex].Direction := Routes.DirectionByRoute[Routing];
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit :=
                    Timings.LimitsByDirection[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction];
                end;
                if IsActorDirectionBlocked(PActorStateDispatchSlots(Slots)^[ActorIndex].Direction, ActorIndex) = 1 then
                  ChooseActorDetourOrRemove(ActorIndex);
              end
              else
              begin
                if IsActorDirectionTerrainBlocked(PActorStateDispatchSlots(Slots)^[ActorIndex].Direction, ActorIndex) = 1 then
                  RemoveActorSlot(ActorIndex)
                else
                begin
                  if (PActorStateDispatchSlots(Slots)^[ActorIndex].TileX +
                    Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].X > 0) and
                     (PActorStateDispatchSlots(Slots)^[ActorIndex].TileX +
                    Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].X < 250) and
                     (PActorStateDispatchSlots(Slots)^[ActorIndex].TileY +
                    Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].Y > 0) and
                     (PActorStateDispatchSlots(Slots)^[ActorIndex].TileY +
                    Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].Y < 250) then
                  begin
                    PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                      PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
                    PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX
                      + Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].X,
                      PActorStateDispatchSlots(Slots)^[ActorIndex].TileY
                      + Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].Y] :=
                      PActorStateDispatchSlots(Slots)^[ActorIndex].Kind;
                    Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord);
                  end
                  else
                    RemoveActorSlot(ActorIndex);
                end;
              end;
            end;
          end
          else
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].Kind in [34..36] then UpdateHarborActorSpriteOffsets(ActorIndex);
          end;
          if PActorStateDispatchSlots(Slots)^[ActorIndex].Kind in [34..36] then UpdateHarborActorSpriteOffsets(ActorIndex);
        end;
      MAP.HelicopterActorKind:
        begin
          case PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord of
            3:
              begin
                Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
                if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 0 then PActorStateDispatchSlots(Slots)^[
                  ActorIndex].KindSpecificFirstWord := 0;
              end;
            4:
              begin
                Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
                if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 0 then
                begin
                  RemoveActorSlot(ActorIndex);
                  PrimaryActorTileStateMap^[PActorStateDispatchSlots(Slots)^[ActorIndex].TileX,
                    PActorStateDispatchSlots(Slots)^[ActorIndex].TileY] := 255;
                end;
              end;
            0:
              begin
                if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
                  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(29);
                if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord < 220 then
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord :=
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord + 3
                else
                begin
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord := 2;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord := 8;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFourthWord := 0;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := Random(5) + 3;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificThirdWord := PActorStateDispatchSlots(Slots)
                    ^[ActorIndex].KindSpecificCounter;
                end;
              end;
            1:
              begin
                if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord > 0 then
                begin
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord :=
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord - 3;
                  if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord <= 0 then
                  begin
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificTailWord := 0;
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord := 4;
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 20;
                  end;
                end;
              end;
            2:
              begin
                Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit);
                if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit > FrameRanges.Ranges[
                  PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].LastFrame then
                begin
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit := 0;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].TileX := PActorStateDispatchSlots(Slots)^[ActorIndex].TileX +
                    Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].X;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].TileY := PActorStateDispatchSlots(Slots)^[ActorIndex].TileY +
                    Directions.MotionDeltas[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].Y;
                  PActorStateDispatchSlots(Slots)^[ActorIndex + 100].TileX :=
                    PActorStateDispatchSlots(Slots)^[ActorIndex].TileX;
                  PActorStateDispatchSlots(Slots)^[ActorIndex + 100].TileY :=
                    PActorStateDispatchSlots(Slots)^[ActorIndex].TileY;
                end;
                if (ANIM.PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
                      PActorStateDispatchSlots(Slots)^[ActorIndex].Direction,
                      Integer(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit)].X = 31) and
                   (ANIM.PCoordinateFrameBanks(ActorCoordinateFrameTablePtr)^[
                      PActorStateDispatchSlots(Slots)^[ActorIndex].Direction,
                      Integer(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit)].Y = 15) then
                begin
                  Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFourthWord);
                  if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFourthWord =
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificThirdWord then
                  begin
                    PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFourthWord := 0;
                    PActorStateDispatchSlots(Slots)^[ActorIndex].Direction :=
                      AdjustOctantDirectionOnce(PActorStateDispatchSlots(Slots)^[ActorIndex].Direction + 1);
                    Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord);
                    if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord = 0 then
                      PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord := 1;
                  end;
                  PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificLimit :=
                    FrameRanges.Ranges[PActorStateDispatchSlots(Slots)^[ActorIndex].Direction].InitialFrame;
                end;
              end;
          end;
          UpdateHelicopterSpritesAndOffsets(ActorIndex);
        end;
      48:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 432;

          end;
        end;
      49:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 438;

          end;
        end;
      50:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 447;

          end;
        end;
      51:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 454;

          end;
        end;
      52:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 461;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 6 then
            begin
              PActorStateDispatchSlots(Slots)^[ActorIndex].PixelOffsetX := 8;
              PActorStateDispatchSlots(Slots)^[ActorIndex].PixelOffsetY := 3;
            end;
          end;
        end;
      53:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord);
            UpdateActorNegativeYOffsets(ActorIndex);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].TileY);
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord);
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord := 4;
            end;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 1;
          end;
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 53] +
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter;
        end;
      54:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord);
            UpdateActorNegativeXOffsets(ActorIndex);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].TileX);
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord);
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord := 4;
            end;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 1;
          end;
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 54] +
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter;
        end;
      55:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord);
            UpdateActorTwoStepNegativeYOffsets(ActorIndex);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].TileY);
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord);
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord := 2;
            end;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 1;
          end;
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 55] +
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter;
        end;
      56:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord);
            UpdateActorTwoStepNegativeXOffsets(ActorIndex);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord = 0 then
            begin
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].TileX);
              Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord);
              PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificSecondWord := 2;
            end;
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 1;
          end;
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 56] +
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter;
        end;
      57:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].TileY);
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 1;
          end;
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 57] +
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter;
        end;
      58:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
          begin
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].TileX);
            Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord);
            if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificFirstWord = 0 then RemoveActorSlot(ActorIndex);
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 1;
          end;
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := Sprites.FacingSpriteBases[DATEN.MapFacing, 58] +
            PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter;
        end;
      59:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 2 +
              502;

          end;
        end;
      60:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter div 2 +
              504;

          end;
        end;
      61:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter div 2 +
              514;

          end;
        end;
      62:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter div 2 +
              524;

          end;
        end;
      63:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              533;

          end;
        end;
      64:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter div 2 +
              543;

          end;
        end;
      65:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              553;

          end;
        end;
      66:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              563;

          end;
        end;
      67:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              573;

          end;
        end;
      68:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              583;

          end;
        end;
      69:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 593;

          end;
        end;
      71:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
              {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(41);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 603;

          end;
        end;
      72:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
              {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(41);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 613;

          end;
        end;
      73:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
              {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(41);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 623;

          end;
        end;
      74:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
              {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(41);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 633;

          end;
        end;
      75:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
              {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(41);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 643;

          end;
        end;
      76:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter = 9 then
            if IsPackedPositionVisible(MAP.PActorStates(Slots)^[ActorIndex].Position) <> 0 then
              {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(41);
          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter + 653;

          end;
        end;
      77:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              663;

          end;
        end;
      78:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              673;

          end;
        end;
      79:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              663;

          end;
        end;
      80:
        begin
          Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

          if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificLimit then
            RemoveActorSlot(ActorIndex)
          else
          begin
            PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
              ^[ActorIndex].KindSpecificCounter mod 10 +
              663;

          end;
        end;
    end;
  case PActorStateDispatchSlots(Slots)^[ActorIndex].Kind of
    42:
      begin
        Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
        if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
          ^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex);
      end;
    70:
      begin
        Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
        if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
          ^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex);
      end;
    MAP.ExplosionActorKind:
      begin

        Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

        if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
          ^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex)
        else
        begin
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificCounter + 219;

        end;
      end;
    MAP.DemolitionActorKind:
      begin

        Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);

        if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
          ^[ActorIndex].KindSpecificLimit then
          RemoveActorSlot(ActorIndex)
        else
        begin
          PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex := PActorStateDispatchSlots(Slots)
            ^[ActorIndex].KindSpecificCounter + 331;

        end;
      end;
    1:
      begin
        Dec(PActorStateDispatchSlots(Slots)^[ActorIndex].PixelOffsetY);
        if PActorStateDispatchSlots(Slots)^[ActorIndex].PixelOffsetY = 0 then RemoveActorSlot(ActorIndex);
      end;
    43, 44, 45:
      begin
        Inc(PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter);
        if PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter >= PActorStateDispatchSlots(Slots)
          ^[ActorIndex].KindSpecificLimit then
          PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter := 0;
        PActorStateDispatchSlots(Slots)^[ActorIndex].SpriteIndex :=
          (PActorStateDispatchSlots(Slots)^[ActorIndex].Kind - 43) * 3 + 399 +
          PActorStateDispatchSlots(Slots)^[ActorIndex].KindSpecificCounter div 10;
      end;
  end;
end;
end.
