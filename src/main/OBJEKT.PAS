unit OBJEKT;
{ Pascal reconstruction of German code segment 19 (14811 bytes).
  Role: object motion, dispatch and event callbacks.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

function GetNearestMapCorner(Position: LongInt): LongInt;
function IsActorNavigationTileClear(TileY, TileX, ActorIndex: Word): Boolean;
procedure ChooseRandomActorTargetOrRemove(SearchWidth: Integer; ActorIndex: Word; LastAttempt: Integer);
procedure UpdateActorNegativeYOffsets(ActorIndex: Word);
procedure UpdateActorNegativeXOffsets(ActorIndex: Word);
procedure UpdateActorTwoStepNegativeYOffsets(ActorIndex: Word);
procedure UpdateActorTwoStepNegativeXOffsets(ActorIndex: Word);
procedure AdvanceActorSlotState(ActorIndex: Word);

const
  ActorDirectionStepLimits: array[0..7] of SmallInt = (8, 8, 8, 8, 7, 7, 7, 7);
  ActorDetourDirectionOrders: array[0..7, 0..5] of SmallInt = (
    (1, -1, 2, -2, 3, -3),
    (2, -2, 1, -1, 3, -3),
    (3, -3, 1, -1, 2, -2),
    (-1, 2, -2, 3, -3, 1),
    (-1, 2, 1, -2, 3, -3),
    (1, 3, -2, 2, -3, -1),
    (2, -2, -1, 1, 3, -3),
    (-3, 3, -2, 2, -1, 1));
  ActorProbeRotationSteps: array[0..3, 0..1] of SmallInt = (
    (-1, 1), (-1, -1), (1, -1), (1, 1));
  MapCornerCoordinates: array[0..3, 0..1] of Word = (
    (0, 0), (0, 250), (250, 0), (250, 250));
  TerrainPathPointBounds: array[0..12, 0..3] of SmallInt = (
    (180, 180, 220, 220),
    (190, 125, 249, 180),
    (190, 70, 249, 125),
    (180, 30, 220, 70),
    (125, 1, 180, 60),
    (70, 1, 125, 60),
    (30, 30, 70, 70),
    (1, 70, 60, 125),
    (1, 125, 60, 180),
    (30, 180, 70, 220),
    (70, 190, 125, 249),
    (125, 190, 180, 249),
    (55, 55, 195, 195));

implementation

{$IFDEF EXPANDED}
uses DUMMY, BACKGROU, DATEN, WAVEFX, SCHLUSS, ANIM, CREDIT, SOUND, MAP, UIBASE;
{$ELSE}
uses BACKGROU, DUMMY, DATEN, SCHLUSS, ANIM, CREDIT, SOUND, WAVEFX, MAP, UIBASE;
{$ENDIF}

const
  NoRouteDirection = 255;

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
  TPackedMapCorners = array[0..LastCornerIndex] of LongInt;
  PPackedMapCorners = ^TPackedMapCorners;
var
  CornerIndex: Integer;
  CornerDistances: array[0..LastCornerIndex] of Integer;
  BestDistance, BestCorner: Integer;
begin
  BestDistance := 5000;
  CornerDistances[0] := Abs(Integer(MAP.TMapTilePoint(Position).X) - Integer(MapCornerCoordinates[0, 0])) +
    Abs(Integer(MAP.TMapTilePoint(Position).Y) - Integer(MapCornerCoordinates[0, 1]));
  CornerDistances[1] := Abs(Integer(MAP.TMapTilePoint(Position).X) - Integer(MapCornerCoordinates[1, 0])) +
    Abs(Integer(MAP.TMapTilePoint(Position).Y) - Integer(MapCornerCoordinates[1, 1]));
  CornerDistances[2] := Abs(Integer(MAP.TMapTilePoint(Position).X) - Integer(MapCornerCoordinates[2, 0])) +
    Abs(Integer(MAP.TMapTilePoint(Position).Y) - Integer(MapCornerCoordinates[2, 1]));
  CornerDistances[3] := Abs(Integer(MAP.TMapTilePoint(Position).X) - Integer(MapCornerCoordinates[3, 0])) +
    Abs(Integer(MAP.TMapTilePoint(Position).Y) - Integer(MapCornerCoordinates[3, 1]));
  for CornerIndex := 0 to LastCornerIndex do
    if CornerDistances[CornerIndex] < BestDistance then
    begin
      BestDistance := CornerDistances[CornerIndex];
      BestCorner := CornerIndex;
    end;
  GetNearestMapCorner := PPackedMapCorners(@MapCornerCoordinates)^[BestCorner];
end;

{ ADDRESS: ENGLISH 0x001401c0 }
{ ADDRESS: ERWEITERT 0x001401c0 }
{ ADDRESS: MAIN 0x001301c0 }
function IsActorNavigationTileClear(TileY, TileX, ActorIndex: Word): Boolean;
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
    NextTileX := Integer(Slots^[ActorIndex].TileX) + ANIM.MotionDeltas[Direction].X;
    NextTileY := Integer(Slots^[ActorIndex].TileY) + ANIM.MotionDeltas[Direction].Y;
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
    NextTileX := Integer(Slots^[ActorIndex].TileX) + ANIM.MotionDeltas[Direction].X;
    NextTileY := Integer(Slots^[ActorIndex].TileY) + ANIM.MotionDeltas[Direction].Y;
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
  NextTileX := Integer(Slots^[ActorIndex].TileX) + ANIM.MotionDeltas[Direction].X;
  NextTileY := Integer(Slots^[ActorIndex].TileY) + ANIM.MotionDeltas[Direction].Y;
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
function IsOutsideInnerMapBounds(ActorIndex, TileX, TileY: Integer): Boolean;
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
var
  ProbeIndex, ChoiceIndex: Word;
  ProbeTile: TDetourTilePoint;
  Direction: Integer;
  Clear, Found: Boolean;
  RandomRow: Word;
begin
  Found := False;
  RandomRow := Random(8);
  for ChoiceIndex := 0 to 5 do
  begin
    Clear := True;
    Direction := AdjustOctantDirectionOnce(Integer(Slots^[ActorIndex].KindSpecificSelector) +
        ActorDetourDirectionOrders[RandomRow, ChoiceIndex]);
    for ProbeIndex := 0 to 9 do
    begin
      ProbeTile.TileX := Slots^[ActorIndex].TileX + Word(ANIM.MotionDeltas[Direction].X) * ProbeIndex;
      ProbeTile.TileY := Slots^[ActorIndex].TileY + Word(ANIM.MotionDeltas[Direction].Y) * ProbeIndex;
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
          ActorDetourDirectionOrders[RandomRow, ChoiceIndex]);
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
          ActorDetourDirectionOrders[RandomRow, ChoiceIndex]);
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
            ActorDetourDirectionOrders[RandomRow, ChoiceIndex]);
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
var
  Frame: TActorStepProbeFrame;
begin
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    case Slots^[ActorIndex].Kind of
      MAP.TennisActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              ANIM.TennisSpriteCycleOffsets[(Slots^[ActorIndex].SignedState +
                  Slots^[ActorIndex].SignedTileX +
                  Slots^[ActorIndex].SignedTileY) mod 10] + 24;
        end;
      MAP.WhaleActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            RemoveActorSlot(ActorIndex);
            Dec(SpawnedWhaleCount);
            PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
          end
          else
          begin
            Slots^[ActorIndex].SignedSpriteIndex :=
              ANIM.TennisSpriteCycleOffsets[Slots^[ActorIndex].SignedState mod 28 + 22] + 24;
            if Slots^[ActorIndex].SignedState mod 28 = 0 then
            begin
{$IFDEF PLUS}
              { In a LAN game one player's view must not lead the whales of both. }
              Frame.ProbeTileX := Slots^[ActorIndex].SignedTileX +
                ActorProbeRotationSteps[DATEN.MapFacing * Ord(not DATEN.LanMatch), 0];
              Frame.ProbeTileY := Slots^[ActorIndex].SignedTileY +
                ActorProbeRotationSteps[DATEN.MapFacing * Ord(not DATEN.LanMatch), 1];
{$ELSE}
              Frame.ProbeTileX := Slots^[ActorIndex].SignedTileX + ActorProbeRotationSteps[DATEN.MapFacing, 0];
              Frame.ProbeTileY := Slots^[ActorIndex].SignedTileY + ActorProbeRotationSteps[DATEN.MapFacing, 1];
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
                  PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                    Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
                  Slots^[ActorIndex].SignedTileY := Frame.ProbeTileY;
                  Slots^[ActorIndex].SignedTileX := Frame.ProbeTileX;
                  PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                    Slots^[ActorIndex].SignedTileY] := MAP.WhaleActorKind;
                end
                else
                begin
                  Dec(SpawnedWhaleCount);
                  RemoveActorSlot(ActorIndex);
                  PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                    Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
                end;
              end
              else
              begin
                Dec(SpawnedWhaleCount);
                RemoveActorSlot(ActorIndex);
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
              end;
            end;
          end;
        end;
      MAP.PowerPlantActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
          begin
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 227;
            if Slots^[ActorIndex].SignedState = 7 then
            begin
              Slots^[ActorIndex].PixelOffsetX := -11;
              Slots^[ActorIndex].PixelOffsetY := -13;
            end;
          end;
        end;
      MAP.SewagePlantActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState div 2 + 239;
        end;
      MAP.SharkActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            RemoveActorSlot(ActorIndex);
            Dec(SpawnedSharkCount);
            PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
          end
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              ANIM.TennisSpriteCycleOffsets[(Slots^[ActorIndex].SignedState +
                  Slots^[ActorIndex].SignedTileX +
                  Slots^[ActorIndex].SignedTileY) mod 12 + 10] + 24;
        end;
      MAP.ElephantActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 259;
        end;
      MAP.LionActorKind:
        begin
          if (IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0) and
            (Slots^[ActorIndex].SignedState = 0) then
            PlaySoundEffect(SoundLion);
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 267;
        end;
      MAP.ZooAnimal3ActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 275;
        end;
      MAP.ZooAnimal4ActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 283;
        end;
      MAP.ConstructionSiteActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 339;
        end;
      39:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState div 2 + 359;
        end;
      40:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 8 + 364;
        end;
      41:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 372;
        end;
      MAP.Surfer1ActorKind, MAP.Surfer2ActorKind:
        begin
          Inc(Slots^[ActorIndex].KindSpecificValue);
          if Slots^[ActorIndex].KindSpecificValue > 15 then
          begin
            Slots^[ActorIndex].KindSpecificValue := 0;
            PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
              Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
            Slots^[ActorIndex].SignedTileX := Slots^[ActorIndex].SignedTileX +
              ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].X;
            Slots^[ActorIndex].SignedTileY := Slots^[ActorIndex].SignedTileY +
              ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].Y;
            PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                Slots^[ActorIndex].SignedTileY] :=
              Slots^[ActorIndex].Kind;
          end;
          if (CompactActorFrameTablePtr^[Slots^[ActorIndex].SignedSelector,
                Integer(Slots^[ActorIndex].KindSpecificValue)].X = 31) and
            (CompactActorFrameTablePtr^[Slots^[ActorIndex].SignedSelector,
                Integer(Slots^[ActorIndex].KindSpecificValue)].Y = 15) then
          begin
            MAP.ActorRouteMask := 0;
            if Slots^[ActorIndex].SignedTileX >
              Slots^[ActorIndex].TargetPoint.X then
              MAP.ActorRouteMask := MAP.ActorRouteMask + 1;
            if Slots^[ActorIndex].SignedTileX <
              Slots^[ActorIndex].TargetPoint.X then
              MAP.ActorRouteMask := MAP.ActorRouteMask + 2;
            if Slots^[ActorIndex].SignedTileY >
              Slots^[ActorIndex].TargetPoint.Y then
              MAP.ActorRouteMask := MAP.ActorRouteMask + 4;
            if Slots^[ActorIndex].SignedTileY <
              Slots^[ActorIndex].TargetPoint.Y then
              MAP.ActorRouteMask := MAP.ActorRouteMask + 8;
            if ANIM.DirectionToMotion[MAP.ActorRouteMask] = NoRouteDirection then
              ChooseRandomActorTargetOrRemove(5, ActorIndex, 20)
            else
            begin
              Slots^[ActorIndex].SignedSelector := ANIM.DirectionToMotion[MAP.ActorRouteMask];
              Slots^[ActorIndex].KindSpecificValue :=
                ActorDirectionStepLimits[Slots^[ActorIndex].SignedSelector];
            end;
            if CanActorStepToClearTile(Slots^[ActorIndex].SignedSelector, ActorIndex) = 0 then
            begin
              ChooseRandomActorTargetOrRemove(5, ActorIndex, 20);
              MAP.ActorRouteMask := 0;
              if Slots^[ActorIndex].SignedTileX >
                Slots^[ActorIndex].TargetPoint.X then
                MAP.ActorRouteMask := MAP.ActorRouteMask + 1;
              if Slots^[ActorIndex].SignedTileX <
                Slots^[ActorIndex].TargetPoint.X then
                MAP.ActorRouteMask := MAP.ActorRouteMask + 2;
              if Slots^[ActorIndex].SignedTileY >
                Slots^[ActorIndex].TargetPoint.Y then
                MAP.ActorRouteMask := MAP.ActorRouteMask + 4;
              if Slots^[ActorIndex].SignedTileY <
                Slots^[ActorIndex].TargetPoint.Y then
                MAP.ActorRouteMask := MAP.ActorRouteMask + 8;
              if ANIM.DirectionToMotion[MAP.ActorRouteMask] = NoRouteDirection then
                ChooseRandomActorTargetOrRemove(5, ActorIndex, 20)
              else
              begin
                Slots^[ActorIndex].SignedSelector := ANIM.DirectionToMotion[MAP.ActorRouteMask];
                Slots^[ActorIndex].KindSpecificValue :=
                  ActorDirectionStepLimits[Slots^[ActorIndex].SignedSelector];
              end;
              if CanActorStepToClearTile(Slots^[ActorIndex].SignedSelector, ActorIndex) = 0 then
                RemoveActorSlot(ActorIndex);
            end;
          end;
          UpdateSurfChampionshipSpriteOffsets(ActorIndex);
        end;
      MAP.HarborShip1ActorKind, MAP.HarborShip2ActorKind, MAP.HarborShip3ActorKind:
        begin
          if Slots^[ActorIndex].SignedState = MAP.HarborShipSailingState then
          begin
            Inc(Slots^[ActorIndex].KindSpecificValue);
            if Slots^[ActorIndex].KindSpecificValue > 15 then
            begin
              Slots^[ActorIndex].KindSpecificValue := 0;
              PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
              Slots^[ActorIndex].SignedTileX := Slots^[ActorIndex].SignedTileX +
                ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].X;
              Slots^[ActorIndex].SignedTileY := Slots^[ActorIndex].SignedTileY +
                ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].Y;
              PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] :=
                Slots^[ActorIndex].Kind;
            end;
            if (CompactActorFrameTablePtr^[Slots^[ActorIndex].SignedSelector,
                  Integer(Slots^[ActorIndex].KindSpecificValue)].X = 31) and
              (CompactActorFrameTablePtr^[Slots^[ActorIndex].SignedSelector,
                  Integer(Slots^[ActorIndex].KindSpecificValue)].Y = 15) then
            begin
              if Slots^[ActorIndex].ElevationPixels = 0 then
              begin
                MAP.ActorRouteMask := 0;
                if Slots^[ActorIndex].SignedTileX >
                  Slots^[ActorIndex].TargetPoint.X then
                  MAP.ActorRouteMask := MAP.ActorRouteMask + 1;
                if Slots^[ActorIndex].SignedTileX <
                  Slots^[ActorIndex].TargetPoint.X then
                  MAP.ActorRouteMask := MAP.ActorRouteMask + 2;
                if Slots^[ActorIndex].SignedTileY >
                  Slots^[ActorIndex].TargetPoint.Y then
                  MAP.ActorRouteMask := MAP.ActorRouteMask + 4;
                if Slots^[ActorIndex].SignedTileY <
                  Slots^[ActorIndex].TargetPoint.Y then
                  MAP.ActorRouteMask := MAP.ActorRouteMask + 8;
                if ANIM.DirectionToMotion[MAP.ActorRouteMask] = NoRouteDirection then
                begin
                  if (Slots^[ActorIndex].SignedTileX =
                      Slots^[ActorIndex].TargetPoint.X) and
                    (Slots^[ActorIndex].SignedTileY =
                      Slots^[ActorIndex].TargetPoint.Y) then
                  begin
                    Slots^[ActorIndex].TargetPoint := Slots^[ActorIndex].OriginPoint;
                    Slots^[ActorIndex].SignedState := MAP.HarborShipDockWaitTicks;
                    Slots^[ActorIndex].SignedSelector := ResolveAdjacentHarborHeading(ActorIndex);
                    if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                      PlaySoundEffect(SoundFoghorn);
                  end;
                  if (Slots^[ActorIndex].SignedTileX =
                      Slots^[ActorIndex].OriginPoint.X) and
                    (Slots^[ActorIndex].SignedTileY =
                      Slots^[ActorIndex].OriginPoint.Y) then
                    RemoveActorSlot(ActorIndex);
                end
                else
                begin
                  Slots^[ActorIndex].SignedSelector := ANIM.DirectionToMotion[MAP.ActorRouteMask];
                  Slots^[ActorIndex].KindSpecificValue :=
                    ActorDirectionStepLimits[Slots^[ActorIndex].SignedSelector];
                end;
                if IsActorDirectionBlocked(Slots^[ActorIndex].SignedSelector, ActorIndex) = 1 then
                  ChooseActorDetourOrRemove(ActorIndex);
              end
              else if IsActorDirectionTerrainBlocked(Slots^[ActorIndex].SignedSelector,
                ActorIndex) = 1 then
                RemoveActorSlot(ActorIndex)
              else if (Slots^[ActorIndex].SignedTileX +
                  ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].X > 0) and
                (Slots^[ActorIndex].SignedTileX +
                  ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].X <
                  MAP.LastMapTileIndex) and
                (Slots^[ActorIndex].SignedTileY +
                  ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].Y > 0) and
                (Slots^[ActorIndex].SignedTileY +
                  ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].Y <
                  MAP.LastMapTileIndex) then
              begin
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                  Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
                PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX +
                      ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].X,
                    Slots^[ActorIndex].SignedTileY +
                      ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].Y] :=
                  Slots^[ActorIndex].Kind;
                Dec(Slots^[ActorIndex].ElevationPixels);
              end
              else
                RemoveActorSlot(ActorIndex);
            end;
          end
          else
          begin
            Dec(Slots^[ActorIndex].SignedState);
            { kept: the 34, 35, 36 arm already fixes Kind; dropping the test changes the generated code. }
            if Slots^[ActorIndex].Kind in [MAP.HarborShip1ActorKind..MAP.HarborShip3ActorKind] then
              UpdateHarborActorSpriteOffsets(ActorIndex);
          end;
          if Slots^[ActorIndex].Kind in [MAP.HarborShip1ActorKind..MAP.HarborShip3ActorKind] then
            UpdateHarborActorSpriteOffsets(ActorIndex);
        end;
      MAP.HelicopterActorKind:
        begin
          case Slots^[ActorIndex].TargetPoint.X of
            MAP.HelicopterStatePreTakeoffWait:
              begin
                Dec(Slots^[ActorIndex].SignedState);
                if Slots^[ActorIndex].SignedState = 0 then
                  Slots^[ActorIndex].TargetPoint.X := MAP.HelicopterStateAscend;
              end;
            MAP.HelicopterStatePostLandingWait:
              begin
                Dec(Slots^[ActorIndex].SignedState);
                if Slots^[ActorIndex].SignedState = 0 then
                begin
                  RemoveActorSlot(ActorIndex);
                  PrimaryActorTileStateMap^[Slots^[ActorIndex].SignedTileX,
                    Slots^[ActorIndex].SignedTileY] := MAP.EmptyActorTileState;
                end;
              end;
            MAP.HelicopterStateAscend:
              begin
                if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
                  PlaySoundEffect(SoundHelicopter);
                if Slots^[ActorIndex].ElevationPixels < MAP.AirActorCruiseElevation then
                  Slots^[ActorIndex].ElevationPixels :=
                    Slots^[ActorIndex].ElevationPixels + 3
                else
                begin
                  Slots^[ActorIndex].TargetPoint.X := MAP.HelicopterStateCruise;
                  Slots^[ActorIndex].TargetPoint.Y := 8;
                  Slots^[ActorIndex].OriginPoint.Y := 0;
                  Slots^[ActorIndex].SignedState := Random(5) + 3;
                  Slots^[ActorIndex].OriginPoint.X :=
                    Slots^[ActorIndex].SignedState;
                end;
              end;
            MAP.HelicopterStateDescend:
              if Slots^[ActorIndex].ElevationPixels > 0 then
              begin
                Slots^[ActorIndex].ElevationPixels :=
                  Slots^[ActorIndex].ElevationPixels - 3;
                if Slots^[ActorIndex].ElevationPixels <= 0 then
                begin
                  Slots^[ActorIndex].ElevationPixels := 0;
                  Slots^[ActorIndex].TargetPoint.X := MAP.HelicopterStatePostLandingWait;
                  Slots^[ActorIndex].SignedState := MAP.HelicopterWaitTicks;
                end;
              end;
            MAP.HelicopterStateCruise:
              begin
                Inc(Slots^[ActorIndex].KindSpecificValue);
                if Slots^[ActorIndex].KindSpecificValue >
                  ANIM.CoordinateFrameRanges[Slots^[ActorIndex].SignedSelector].LastFrame then
                begin
                  Slots^[ActorIndex].KindSpecificValue := 0;
                  Slots^[ActorIndex].SignedTileX := Slots^[ActorIndex].SignedTileX +
                    ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].X;
                  Slots^[ActorIndex].SignedTileY := Slots^[ActorIndex].SignedTileY +
                    ANIM.MotionDeltas[Slots^[ActorIndex].SignedSelector].Y;
                  Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SignedTileX :=
                    Slots^[ActorIndex].SignedTileX;
                  Slots^[ActorIndex + MAP.AirShadowActorSlotOffset].SignedTileY :=
                    Slots^[ActorIndex].SignedTileY;
                end;
                if (ActorCoordinateFrameTablePtr^[
                      Slots^[ActorIndex].SignedSelector,
                      Integer(Slots^[ActorIndex].KindSpecificValue)].X = 31) and
                  (ActorCoordinateFrameTablePtr^[
                      Slots^[ActorIndex].SignedSelector,
                      Integer(Slots^[ActorIndex].KindSpecificValue)].Y = 15) then
                begin
                  Inc(Slots^[ActorIndex].OriginPoint.Y);
                  if Slots^[ActorIndex].OriginPoint.Y =
                    Slots^[ActorIndex].OriginPoint.X then
                  begin
                    Slots^[ActorIndex].OriginPoint.Y := 0;
                    Slots^[ActorIndex].SignedSelector :=
                      AdjustOctantDirectionOnce(Slots^[ActorIndex].SignedSelector + 1);
                    Dec(Slots^[ActorIndex].TargetPoint.Y);
                    if Slots^[ActorIndex].TargetPoint.Y = 0 then
                      Slots^[ActorIndex].TargetPoint.X := MAP.HelicopterStateDescend;
                  end;
                  Slots^[ActorIndex].KindSpecificValue :=
                    ANIM.CoordinateFrameRanges[Slots^[ActorIndex].SignedSelector].InitialFrame;
                end;
              end;
          end;
          UpdateHelicopterSpritesAndOffsets(ActorIndex);
        end;
      48:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 432;
        end;
      49:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 438;
        end;
      50:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 447;
        end;
      51:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 454;
        end;
      52:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
          begin
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 461;
            if Slots^[ActorIndex].SignedState = 6 then
            begin
              Slots^[ActorIndex].PixelOffsetX := 8;
              Slots^[ActorIndex].PixelOffsetY := 3;
            end;
          end;
        end;
      MAP.LargeAirportRunwayNegYActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            Dec(Slots^[ActorIndex].TargetPoint.Y);
            UpdateActorNegativeYOffsets(ActorIndex);
            if Slots^[ActorIndex].TargetPoint.Y = 0 then
            begin
              Dec(Slots^[ActorIndex].SignedTileY);
              Dec(Slots^[ActorIndex].TargetPoint.X);
              Slots^[ActorIndex].TargetPoint.Y := 4;
            end;
            if Slots^[ActorIndex].TargetPoint.X = 0 then RemoveActorSlot(ActorIndex);
            Slots^[ActorIndex].SignedState := 1;
          end;
          Slots^[ActorIndex].SignedSpriteIndex :=
            ANIM.FacingSpriteBases[DATEN.MapFacing, MAP.LargeAirportRunwayNegYActorKind] +
            Slots^[ActorIndex].SignedState;
        end;
      MAP.LargeAirportRunwayNegXActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            Dec(Slots^[ActorIndex].TargetPoint.Y);
            UpdateActorNegativeXOffsets(ActorIndex);
            if Slots^[ActorIndex].TargetPoint.Y = 0 then
            begin
              Dec(Slots^[ActorIndex].SignedTileX);
              Dec(Slots^[ActorIndex].TargetPoint.X);
              Slots^[ActorIndex].TargetPoint.Y := 4;
            end;
            if Slots^[ActorIndex].TargetPoint.X = 0 then RemoveActorSlot(ActorIndex);
            Slots^[ActorIndex].SignedState := 1;
          end;
          Slots^[ActorIndex].SignedSpriteIndex :=
            ANIM.FacingSpriteBases[DATEN.MapFacing, MAP.LargeAirportRunwayNegXActorKind] +
            Slots^[ActorIndex].SignedState;
        end;
      MAP.MediumAirportRunwayNegYActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            Dec(Slots^[ActorIndex].TargetPoint.Y);
            UpdateActorTwoStepNegativeYOffsets(ActorIndex);
            if Slots^[ActorIndex].TargetPoint.Y = 0 then
            begin
              Dec(Slots^[ActorIndex].SignedTileY);
              Dec(Slots^[ActorIndex].TargetPoint.X);
              Slots^[ActorIndex].TargetPoint.Y := 2;
            end;
            if Slots^[ActorIndex].TargetPoint.X = 0 then RemoveActorSlot(ActorIndex);
            Slots^[ActorIndex].SignedState := 1;
          end;
          Slots^[ActorIndex].SignedSpriteIndex :=
            ANIM.FacingSpriteBases[DATEN.MapFacing, MAP.MediumAirportRunwayNegYActorKind] +
            Slots^[ActorIndex].SignedState;
        end;
      MAP.MediumAirportRunwayNegXActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            Dec(Slots^[ActorIndex].TargetPoint.Y);
            UpdateActorTwoStepNegativeXOffsets(ActorIndex);
            if Slots^[ActorIndex].TargetPoint.Y = 0 then
            begin
              Dec(Slots^[ActorIndex].SignedTileX);
              Dec(Slots^[ActorIndex].TargetPoint.X);
              Slots^[ActorIndex].TargetPoint.Y := 2;
            end;
            if Slots^[ActorIndex].TargetPoint.X = 0 then RemoveActorSlot(ActorIndex);
            Slots^[ActorIndex].SignedState := 1;
          end;
          Slots^[ActorIndex].SignedSpriteIndex :=
            ANIM.FacingSpriteBases[DATEN.MapFacing, MAP.MediumAirportRunwayNegXActorKind] +
            Slots^[ActorIndex].SignedState;
        end;
      MAP.SmallAirportRunwayNegYActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            Dec(Slots^[ActorIndex].SignedTileY);
            Dec(Slots^[ActorIndex].TargetPoint.X);
            if Slots^[ActorIndex].TargetPoint.X = 0 then RemoveActorSlot(ActorIndex);
            Slots^[ActorIndex].SignedState := 1;
          end;
          Slots^[ActorIndex].SignedSpriteIndex :=
            ANIM.FacingSpriteBases[DATEN.MapFacing, MAP.SmallAirportRunwayNegYActorKind] +
            Slots^[ActorIndex].SignedState;
        end;
      MAP.SmallAirportRunwayNegXActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
          begin
            Dec(Slots^[ActorIndex].SignedTileX);
            Dec(Slots^[ActorIndex].TargetPoint.X);
            if Slots^[ActorIndex].TargetPoint.X = 0 then RemoveActorSlot(ActorIndex);
            Slots^[ActorIndex].SignedState := 1;
          end;
          Slots^[ActorIndex].SignedSpriteIndex :=
            ANIM.FacingSpriteBases[DATEN.MapFacing, MAP.SmallAirportRunwayNegXActorKind] +
            Slots^[ActorIndex].SignedState;
        end;
      MAP.DiscoActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 2 + 502;
        end;
      60:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState div 2 + 504;
        end;
      61:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState div 2 + 514;
        end;
      62:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState div 2 + 524;
        end;
      63:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 533;
        end;
      64:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState div 2 + 543;
        end;
      MAP.MissHolidayActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 553;
        end;
      66:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 563;
        end;
      67:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 573;
        end;
      68:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 583;
        end;
      69:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 593;
        end;
      MAP.FirstGolfActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 603;
        end;
      MAP.FirstGolfActorKind + 1:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 613;
        end;
      MAP.FirstGolfActorKind + 2:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 623;
        end;
      MAP.FirstGolfActorKind + 3:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 633;
        end;
      MAP.FirstGolfActorKind + 4:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 643;
        end;
      MAP.LastGolfActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState = 9 then
            if IsPackedPositionVisible(Slots^[ActorIndex].Position) <> 0 then
              PlaySoundEffect(SoundGolfHoleInOne);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState + 653;
        end;
      MAP.FirstTennisEventActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 663;
        end;
      MAP.FirstTennisEventActorKind + 1:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 673;
        end;
      MAP.FirstTennisEventActorKind + 2:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 663;
        end;
      MAP.LastTennisEventActorKind:
        begin
          Inc(Slots^[ActorIndex].SignedState);
          if Slots^[ActorIndex].SignedState >=
            Slots^[ActorIndex].KindSpecificValue then
            RemoveActorSlot(ActorIndex)
          else
            Slots^[ActorIndex].SignedSpriteIndex :=
              Slots^[ActorIndex].SignedState mod 10 + 663;
        end;
    end;
  case Slots^[ActorIndex].Kind of
    MAP.ShortTileHighlightActorKind:
      begin
        Inc(Slots^[ActorIndex].SignedState);
        if Slots^[ActorIndex].SignedState >=
          Slots^[ActorIndex].KindSpecificValue then
          RemoveActorSlot(ActorIndex);
      end;
    MAP.LongTileHighlightActorKind:
      begin
        Inc(Slots^[ActorIndex].SignedState);
        if Slots^[ActorIndex].SignedState >=
          Slots^[ActorIndex].KindSpecificValue then
          RemoveActorSlot(ActorIndex);
      end;
    MAP.ExplosionActorKind:
      begin
        Inc(Slots^[ActorIndex].SignedState);
        if Slots^[ActorIndex].SignedState >=
          Slots^[ActorIndex].KindSpecificValue then
          RemoveActorSlot(ActorIndex)
        else
          Slots^[ActorIndex].SignedSpriteIndex :=
            Slots^[ActorIndex].SignedState + 219;
      end;
    MAP.DemolitionActorKind:
      begin
        Inc(Slots^[ActorIndex].SignedState);
        if Slots^[ActorIndex].SignedState >=
          Slots^[ActorIndex].KindSpecificValue then
          RemoveActorSlot(ActorIndex)
        else
          Slots^[ActorIndex].SignedSpriteIndex :=
            Slots^[ActorIndex].SignedState + 331;
      end;
    MAP.FloatingValueActorKind:
      begin
        Dec(Slots^[ActorIndex].PixelOffsetY);
        if Slots^[ActorIndex].PixelOffsetY = 0 then RemoveActorSlot(ActorIndex);
      end;
    MAP.OilSpill1ActorKind, MAP.OilSpill2ActorKind, MAP.OilSpill3ActorKind:
      begin
        Inc(Slots^[ActorIndex].SignedState);
        if Slots^[ActorIndex].SignedState >=
          Slots^[ActorIndex].KindSpecificValue then
          Slots^[ActorIndex].SignedState := 0;
        Slots^[ActorIndex].SignedSpriteIndex :=
          (Slots^[ActorIndex].Kind - MAP.OilSpill1ActorKind) * 3 + 399 +
          Slots^[ActorIndex].SignedState div 10;
      end;
  end;
end;
end.
