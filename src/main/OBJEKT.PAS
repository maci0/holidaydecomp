unit OBJEKT;
{ Reconstructed scaffold, holiday.exe code segment 19 (14811 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: no strings, logic-only unit, name unknown.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses UBERMENU;

function GetNearestMapCorner(Position: LongInt): LongInt;
function IsActorNavigationTileClear(A1, A2, A3: Word): Boolean;
procedure ChooseRandomActorTargetOrRemove(A0: Integer; A1: Word; A2: Integer);
procedure UpdateActorNegativeYOffsets(ActorIndex: Word);
procedure UpdateActorNegativeXOffsets(ActorIndex: Word);
procedure UpdateActorTwoStepNegativeYOffsets(A0: Word);
procedure UpdateActorTwoStepNegativeXOffsets(A0: Word);
procedure AdvanceActorSlotState(A0: Word);
var
  TerrainPathPointBounds: array[0..12, 0..3] of Integer absolute UBERMENU.Cell3CF4;


implementation

{$IFDEF ENGLISH}
uses DUMMY, BACKGROU, DATEN, WAVEFX, SCHLUSS, ANIM, SOUND, MAP;
{$ELSE}
uses BACKGROU, DUMMY, DATEN, SCHLUSS, ANIM, SOUND, MAP;
{$ENDIF}


{$F-}
{ ADDRESS: MAIN 0x00130002 }
function ResolveAdjacentKind88To107Heading(A0: Word): Word;
begin
  with PSlotArrF17(Slots)^[A0] do
    if (ReadBoundedStructureTileKind(W0 + 1, W1) >= $58) and (ReadBoundedStructureTileKind(W0 + 1, W1) <= $6B) then
      ResolveAdjacentKind88To107Heading := 2
    else if (ReadBoundedStructureTileKind(W0 - 1, W1) >= $58) and (ReadBoundedStructureTileKind(W0 - 1, W1) <= $6B) then
      ResolveAdjacentKind88To107Heading := 2
    else if (ReadBoundedStructureTileKind(W0, W1 - 1) >= $58) and (ReadBoundedStructureTileKind(W0, W1 - 1) <= $6B) then
      ResolveAdjacentKind88To107Heading := 0
    else if (ReadBoundedStructureTileKind(W0, W1 + 1) >= $58) and (ReadBoundedStructureTileKind(W0, W1 + 1) <= $6B) then
      ResolveAdjacentKind88To107Heading := 0
    else
      RemoveActorSlot(A0);
end;
{$F+}

{ ADDRESS: MAIN 0x001300ef }
function GetNearestMapCorner(Position: LongInt): LongInt;
type
  TInput19 = packed record Lo, Hi: Word; end;
  TCoordinateView19 = packed record
    Prefix: array[0..$E3] of Byte;
    Points: array[0..3, 0..1] of Word;
  end;
  TCoordArray19 = array[0..3] of LongInt;
  PCoordArray19 = ^TCoordArray19;
var
  XY: TInput19 absolute Position;
  I: Integer;
  D: array[0..3] of Integer;
  Min, Best: Integer;
  Coordinates: TCoordinateView19 absolute UBERMENU.Data3C00;
begin
  Min := 5000;
  D[0] := Abs(Integer(XY.Lo) - Integer(Coordinates.Points[0, 0])) + Abs(Integer(XY.Hi) - Integer(Coordinates.Points[0, 1]));
  D[1] := Abs(Integer(XY.Lo) - Integer(Coordinates.Points[1, 0])) + Abs(Integer(XY.Hi) - Integer(Coordinates.Points[1, 1]));
  D[2] := Abs(Integer(XY.Lo) - Integer(Coordinates.Points[2, 0])) + Abs(Integer(XY.Hi) - Integer(Coordinates.Points[2, 1]));
  D[3] := Abs(Integer(XY.Lo) - Integer(Coordinates.Points[3, 0])) + Abs(Integer(XY.Hi) - Integer(Coordinates.Points[3, 1]));
  for I := 0 to 3 do
    if D[I] < Min then
    begin
      Min := D[I];
      Best := I;
    end;
  GetNearestMapCorner := PCoordArray19(@Coordinates.Points)^[Best];
end;

{ ADDRESS: MAIN 0x001301c0 }
function IsActorNavigationTileClear(A1, A2, A3: Word): Boolean;
begin
  if (ReadBoundedTerrainBaseKind(A2, A1) = 2) and (ReadBoundedTerrainSlopeKind(A2, A1) = $10) and
     (ReadBoundedActorTileState(0, A1, A2) = $FF) and (ReadBoundedStructureTileKind(A2, A1) = $FF) then
    IsActorNavigationTileClear := True
  else
    IsActorNavigationTileClear := False;
end;

{$F-}
{ ADDRESS: MAIN 0x00130217 }
function IsActorDirectionBlocked(A0: Integer; A1: Word): Byte;
type
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
var
  X, Y: Integer;
  Directions: TDirectionView19 absolute UBERMENU.Data3600;
begin
  if (A0 >= 0) and (A0 <= 7) then
  begin
    Y := Integer(PSlotArrF17(Slots)^[A1].W0) + Directions.Steps[A0, 0];
    X := Integer(PSlotArrF17(Slots)^[A1].W1) + Directions.Steps[A0, 1];
    if (ReadBoundedTerrainBaseKind(Y, X) = 2) and (ReadBoundedTerrainSlopeKind(Y, X) = $10) and
       (ReadBoundedStructureTileKind(Y, X) = $FF) and (ReadBoundedActorTileState(0, X, Y) = $FF) then
      IsActorDirectionBlocked := 0
    else
      IsActorDirectionBlocked := 1;
  end
  else
  begin
    RemoveActorSlot(A1);
    IsActorDirectionBlocked := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001302c3 }
function IsActorDirectionTerrainBlocked(A0: Integer; A1: Word): Byte;
type
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
var
  X, Y: Integer;
  Directions: TDirectionView19 absolute UBERMENU.Data3600;
begin
  if (A0 >= 0) and (A0 <= 7) then
  begin
    Y := Integer(PSlotArrF17(Slots)^[A1].W0) + Directions.Steps[A0, 0];
    X := Integer(PSlotArrF17(Slots)^[A1].W1) + Directions.Steps[A0, 1];
    if (ReadBoundedTerrainBaseKind(Y, X) = 2) and (ReadBoundedTerrainSlopeKind(Y, X) = $10) and
       (ReadBoundedStructureTileKind(Y, X) = $FF) then
      IsActorDirectionTerrainBlocked := 0
    else
      IsActorDirectionTerrainBlocked := 1;
  end
  else
  begin
    RemoveActorSlot(A1);
    IsActorDirectionTerrainBlocked := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00130357 }
function CanActorStepToClearTile(A0, A1: Word): Byte;
type
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
var
  X, Y: Integer;
  Directions: TDirectionView19 absolute UBERMENU.Data3600;
begin
  Y := Integer(PSlotArrF17(Slots)^[A1].W0) + Directions.Steps[A0, 0];
  X := Integer(PSlotArrF17(Slots)^[A1].W1) + Directions.Steps[A0, 1];
  if IsActorNavigationTileClear(X, Y, A1) then
    CanActorStepToClearTile := 1
  else
    CanActorStepToClearTile := 0;
end;
{$F+}

{ ADDRESS: MAIN 0x001303b3 }
procedure ChooseRandomActorTargetOrRemove(A0: Integer; A1: Word; A2: Integer);
var
  I, C2, C0: Integer;
begin
  for I := 0 to A2 do
  begin
    C0 := Integer(PSlotArrF17(Slots)^[A1].W0) + Random(Word(A0)) - (A0 - 1) div 2;
    C2 := Integer(PSlotArrF17(Slots)^[A1].W1) + Random(Word(A0)) - (A0 - 1) div 2;
    if IsActorNavigationTileClear(C2, C0, A1) then
    begin
      I := A2;
      PSlotArrF17(Slots)^[A1].W1E := C0;
      PSlotArrF17(Slots)^[A1].W20 := C2;
    end
    else if I = A2 then
      RemoveActorSlot(A1);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00130497 }
function AdjustOctantDirectionOnce(P: Integer): Integer;
var
  R: Integer;
begin
  if P > 7 then
    AdjustOctantDirectionOnce := P - 8
  else if P < 0 then
    AdjustOctantDirectionOnce := P + 8
  else
    AdjustOctantDirectionOnce := P;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001304ca }
function IsOutsideInnerMapBounds(X, A, B: Integer): Boolean;
begin
  if (A > 0) and (A < $FA) and (B > 0) and (B < $FA) then
    IsOutsideInnerMapBounds := False
  else
    IsOutsideInnerMapBounds := True;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001304f9 }
procedure ChooseActorDetourOrRemove(A0: Word);
type
  TCoords19 = packed record
    case Byte of
      0: (A, B: Word);
      1: (Value: LongInt);
  end;
  PLong19 = ^LongInt;
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
  TPermutationView19 = packed record
    Prefix: array[0..$73] of Byte;
    Rows: array[0..7, 0..5] of Integer;
  end;
var
  I, J: Word;
  Coords: TCoords19;
  Direction: Integer;
  Clear, Found: Boolean;
  RandomRow: Word;
  Directions: TDirectionView19 absolute UBERMENU.Data3600;
  Permutations: TPermutationView19 absolute UBERMENU.Data3C00;
begin
  Found := False;
  RandomRow := Random(8);
  for J := 0 to 5 do
  begin
    Clear := True;
    Direction := AdjustOctantDirectionOnce(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
    for I := 0 to 9 do
    begin
      Coords.A := PSlotArrF17(Slots)^[A0].W0 + Word(Word(Directions.Steps[Direction, 0]) * I);
      Coords.B := PSlotArrF17(Slots)^[A0].W1 + Word(Word(Directions.Steps[Direction, 1]) * I);
      if (ReadBoundedTerrainBaseKind(Coords.A, Coords.B) <> 2) or (ReadBoundedTerrainSlopeKind(Coords.A, Coords.B) <> $10) or
         IsOutsideInnerMapBounds(A0, Coords.A, Coords.B) then
      begin
        Clear := False;
        Break;
      end;
    end;
    if Clear then
    begin
      PSlotArrF17(Slots)^[A0].W26 := 9;
      PSlotArrF17(Slots)^[A0].W4 :=
        AdjustOctantDirectionOnce(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
      Found := True;
      Break;
    end;
  end;
  RandomRow := Random(8);
  if not Found then
  begin
    for J := 0 to 5 do
    begin
      Coords.Value := PLong19(@PSlotArrF17(Slots)^[A0].W0)^;
      Clear := True;
      Direction := AdjustOctantDirectionOnce(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
      for I := 0 to 4 do
      begin
        if (ReadBoundedTerrainBaseKind(Coords.A, Coords.B) <> 2) or (ReadBoundedTerrainSlopeKind(Coords.A, Coords.B) <>
  $10) or
           IsOutsideInnerMapBounds(A0, Coords.A, Coords.B) then
        begin
          Clear := False;
          Break;
        end;
      end;
      if Clear then
      begin
        PSlotArrF17(Slots)^[A0].W26 := 4;
        PSlotArrF17(Slots)^[A0].W4 :=
          AdjustOctantDirectionOnce(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
        Found := True;
        Break;
      end;
    end;
    if not Found then RemoveActorSlot(A0);
  end;
  if Random(50) = 1 then RemoveActorSlot(A0);
end;
{$F+}

{ ADDRESS: MAIN 0x00130745 }
procedure UpdateActorNegativeYOffsets(ActorIndex: Word);
begin
  case Pred7c of
    0:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 8;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 16;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 5;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 24;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 0;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
      end;
    2:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 16;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 5;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 8;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 0;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 24;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
      end;
    1:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 20;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 12;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 4;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 4;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 28;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
      end;
    3:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 12;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 4;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 20;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 28;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 4;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00130a14 }
procedure UpdateActorNegativeXOffsets(ActorIndex: Word);
begin
  case Pred7c of
    3:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 8;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 16;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 5;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 24;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 0;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
      end;
    1:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 16;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 5;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 8;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 0;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 24;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
      end;
    0:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 20;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 12;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 4;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 4;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 28;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
      end;
    2:
      case PSlotArrF17(Slots)^[ActorIndex].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 12;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 4;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 20;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 28;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[ActorIndex].W2 := 4;
            PSlotArrF17(Slots)^[ActorIndex].W3 := 1;
          end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00130ce3 }
procedure UpdateActorTwoStepNegativeYOffsets;
begin
  case Pred7c of
    3:
      case PSlotArrF17(Slots)^[A0].W20 of
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 10;
            PSlotArrF17(Slots)^[A0].W3 := 2;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 25;
            PSlotArrF17(Slots)^[A0].W3 := 11;
          end;
      end;
    1:
      case PSlotArrF17(Slots)^[A0].W20 of
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 10;
            PSlotArrF17(Slots)^[A0].W3 := 2;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 25;
            PSlotArrF17(Slots)^[A0].W3 := 11;
          end;
      end;
    0:
      case PSlotArrF17(Slots)^[A0].W20 of
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 22;
            PSlotArrF17(Slots)^[A0].W3 := 2;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 7;
            PSlotArrF17(Slots)^[A0].W3 := 11;
          end;
      end;
    2:
      case PSlotArrF17(Slots)^[A0].W20 of
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 22;
            PSlotArrF17(Slots)^[A0].W3 := 2;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 7;
            PSlotArrF17(Slots)^[A0].W3 := 11;
          end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00130e6d }
procedure UpdateActorTwoStepNegativeXOffsets;
begin
  case Pred7c of
    3:
      case PSlotArrF17(Slots)^[A0].W20 of
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 23;
            PSlotArrF17(Slots)^[A0].W3 := 3;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 8;
            PSlotArrF17(Slots)^[A0].W3 := 12;
          end;
      end;
    1:
      case PSlotArrF17(Slots)^[A0].W20 of
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 23;
            PSlotArrF17(Slots)^[A0].W3 := 3;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 8;
            PSlotArrF17(Slots)^[A0].W3 := 12;
          end;
      end;
    0:
      case PSlotArrF17(Slots)^[A0].W20 of
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 11;
            PSlotArrF17(Slots)^[A0].W3 := 3;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 26;
            PSlotArrF17(Slots)^[A0].W3 := 12;
          end;
      end;
    2:
      case PSlotArrF17(Slots)^[A0].W20 of
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 11;
            PSlotArrF17(Slots)^[A0].W3 := 3;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 26;
            PSlotArrF17(Slots)^[A0].W3 := 12;
          end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x0013109f }
procedure AdvanceActorSlotState(A0: Word);
type
  TCoordinateSlot19 = packed record
    Coordinate: LongInt;
    Tail: array[0..35] of Byte;
  end;
  TCoordinateSlots19 = array[0..1600] of TCoordinateSlot19;
  PCoordinateSlots19 = ^TCoordinateSlots19;
  { Native reserves BP-6 without reading or writing it. }
  TDispatchFrame19 = packed record Reserved: Word; Y, X: Integer; end;
  TPair19 = packed record X, Y: Integer; end;
  TDispatchSlot19 = packed record
    W0, W1, W2, W3, W4, W5: Integer;
    Pad: array[0..7] of Byte;
    B14, B15, B16, B17: Byte;
    W18: Integer;
    L1A: LongInt;
    case Byte of
      0: (W1E, W20, W22, W24, W26: Integer);
      1: (Target, Finish: TPair19; Tail: Integer);
  end;
  TSlots19 = array[0..1600] of TDispatchSlot19;
  PSlots19 = ^TSlots19;
  TMotion19 = array[0..7, 0..15, 0..2] of Integer;
  PMotion19 = ^TMotion19;
  TWideMotion19 = array[0..7, 0..30, 0..2] of Integer;
  PWideMotion19 = ^TWideMotion19;
  TLookup19 = packed record
    Prefix: array[0..$1B1] of Byte;
    Values: array[0..61] of Word;
  end;
  TDirections19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
  TRotations19 = packed record
    Prefix: array[0..$D3] of Byte;
    Steps: array[0..3, 0..1] of Integer;
  end;
  TRoutes19 = packed record
    Prefix: array[0..$191] of Byte;
    Values: array[0..15] of Byte;
  end;
  TTimings19 = packed record
    Prefix: array[0..$63] of Byte;
    Values: array[0..7] of Integer;
  end;
  TCounts19 = packed record
    Prefix: array[0..$1F] of Byte;
    Values: array[0..15, 0..1] of Integer;
  end;
  TSprites19 = packed record
    Prefix: array[0..$1BF] of Byte;
    Values: array[0..3, 53..58] of Integer;
  end;
var
  Frame: TDispatchFrame19;
  Routing: Integer absolute MAP.W6FCA;
  Lookup: TLookup19 absolute UBERMENU.Data3A00;
  Directions: TDirections19 absolute UBERMENU.Data3600;
  Rotations: TRotations19 absolute UBERMENU.Data3C00;
  Routes: TRoutes19 absolute UBERMENU.Data3600;
  Timings: TTimings19 absolute UBERMENU.Data3C00;
  Counts: TCounts19 absolute UBERMENU.Data3600;
  Sprites: TSprites19 absolute SCHLUSS.Data3200;
begin
  if DATEN.Data0000_004E[7] <> 0 then
    case PSlots19(Slots)^[A0].B17 of
    4:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := Lookup.Values[(PSlots19(Slots)^[A0].W18 + PSlots19(Slots)^[A0].W0
        + PSlots19(Slots)^[A0].W1) mod 10] + 24;

      end;
    end;
    2:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        RemoveActorSlot(A0);
        Dec(G6FEE);
        PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
      end
      else
      begin
        PSlots19(Slots)^[A0].W5 := Lookup.Values[PSlots19(Slots)^[A0].W18 mod 28 + 22] + 24;
        if PSlots19(Slots)^[A0].W18 mod 28 = 0 then
        begin
          Frame.Y := PSlots19(Slots)^[A0].W0 + Rotations.Steps[DATEN.Pred7c, 0];
          Frame.X := PSlots19(Slots)^[A0].W1 + Rotations.Steps[DATEN.Pred7c, 1];
          if (Frame.Y > 0) and (Frame.Y < 250) and (Frame.X > 0) and (Frame.X < 250) then
          begin
            if (ReadBoundedTerrainBaseKind(Frame.Y, Frame.X) = 2) and (ReadBoundedTerrainSlopeKind(Frame.Y, Frame.X) = 16) and
               (ReadBoundedActorTileState(0, Frame.X, Frame.Y) = 255) then
            begin
              if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(1);
              PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
              PSlots19(Slots)^[A0].W1 := Frame.X;
              PSlots19(Slots)^[A0].W0 := Frame.Y;
              PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 2;
            end
            else
            begin
              Dec(G6FEE);
              RemoveActorSlot(A0);
              PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
            end;
          end
          else
          begin
            Dec(G6FEE);
            RemoveActorSlot(A0);
            PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
          end;
        end;
      end;
    end;
    26:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 227;
        if PSlots19(Slots)^[A0].W18 = 7 then
        begin
          PSlots19(Slots)^[A0].W2 := -11;
          PSlots19(Slots)^[A0].W3 := -13;
        end;
      end;
    end;
    27:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 div 2 + 239;

      end;
    end;
    3:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        RemoveActorSlot(A0);
        Dec(G6FF0);
        PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
      end
      else
        PSlots19(Slots)^[A0].W5 := Lookup.Values[(PSlots19(Slots)^[A0].W18 + PSlots19(Slots)^[A0].W0
        + PSlots19(Slots)^[A0].W1) mod 12 + 10] + 24;
    end;
    28:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 259;

      end;
    end;
    29:
    begin
        if (IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0) and (PSlots19(Slots)^[A0]
          .W18 = 0) then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(7);
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 267;

      end;
    end;
    30:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 275;

      end;
    end;
    31:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 283;

      end;
    end;
    38:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 339;

      end;
    end;
    39:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 div 2 + 359;

      end;
    end;
    40:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 8 + 364;

      end;
    end;
    41:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 372;

      end;
    end;
    32, 33:
    begin
      Inc(PSlots19(Slots)^[A0].L1A);
      if PSlots19(Slots)^[A0].L1A > 15 then
      begin
        PSlots19(Slots)^[A0].L1A := 0;
      PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
      PSlots19(Slots)^[A0].W0 := PSlots19(Slots)^[A0].W0 + Directions.Steps[PSlots19(Slots)^[A0].W4, 0];
      PSlots19(Slots)^[A0].W1 := PSlots19(Slots)^[A0].W1 + Directions.Steps[PSlots19(Slots)^[A0].W4, 1];
      PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := PSlots19(Slots)^[A0].B17;
      end;
      if (PMotion19(G6FC6)^[PSlots19(Slots)^[A0].W4, Integer(PSlots19(Slots)^[A0].L1A), 0] = 31) and
         (PMotion19(G6FC6)^[PSlots19(Slots)^[A0].W4, Integer(PSlots19(Slots)^[A0].L1A), 1] = 15) then
      begin
      Routing := 0;
      if PSlots19(Slots)^[A0].W0 > PSlots19(Slots)^[A0].W1E then Routing := Routing + 1;
      if PSlots19(Slots)^[A0].W0 < PSlots19(Slots)^[A0].W1E then Routing := Routing + 2;
      if PSlots19(Slots)^[A0].W1 > PSlots19(Slots)^[A0].W20 then Routing := Routing + 4;
      if PSlots19(Slots)^[A0].W1 < PSlots19(Slots)^[A0].W20 then Routing := Routing + 8;
      if Routes.Values[Routing] = 255 then
        ChooseRandomActorTargetOrRemove(5, A0, 20)
      else
      begin
      PSlots19(Slots)^[A0].W4 := Routes.Values[Routing];
      PSlots19(Slots)^[A0].L1A := Timings.Values[PSlots19(Slots)^[A0].W4];
      end;
        if CanActorStepToClearTile(PSlots19(Slots)^[A0].W4, A0) = 0 then
        begin
          ChooseRandomActorTargetOrRemove(5, A0, 20);
      Routing := 0;
      if PSlots19(Slots)^[A0].W0 > PSlots19(Slots)^[A0].W1E then Routing := Routing + 1;
      if PSlots19(Slots)^[A0].W0 < PSlots19(Slots)^[A0].W1E then Routing := Routing + 2;
      if PSlots19(Slots)^[A0].W1 > PSlots19(Slots)^[A0].W20 then Routing := Routing + 4;
      if PSlots19(Slots)^[A0].W1 < PSlots19(Slots)^[A0].W20 then Routing := Routing + 8;
      if Routes.Values[Routing] = 255 then
        ChooseRandomActorTargetOrRemove(5, A0, 20)
      else
      begin
      PSlots19(Slots)^[A0].W4 := Routes.Values[Routing];
      PSlots19(Slots)^[A0].L1A := Timings.Values[PSlots19(Slots)^[A0].W4];
      end;
          if CanActorStepToClearTile(PSlots19(Slots)^[A0].W4, A0) = 0 then
            RemoveActorSlot(A0);
        end;
      end;
      UpdateKind32To33SpriteOffsets(A0);
    end;
    34, 35, 36:
    begin
      if PSlots19(Slots)^[A0].W18 = 0 then
      begin
        Inc(PSlots19(Slots)^[A0].L1A);
        if PSlots19(Slots)^[A0].L1A > 15 then
        begin
          PSlots19(Slots)^[A0].L1A := 0;
      PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
      PSlots19(Slots)^[A0].W0 := PSlots19(Slots)^[A0].W0 + Directions.Steps[PSlots19(Slots)^[A0].W4, 0];
      PSlots19(Slots)^[A0].W1 := PSlots19(Slots)^[A0].W1 + Directions.Steps[PSlots19(Slots)^[A0].W4, 1];
      PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := PSlots19(Slots)^[A0].B17;
        end;
        if (PMotion19(G6FC6)^[PSlots19(Slots)^[A0].W4, Integer(PSlots19(Slots)^[A0].L1A), 0] = 31) and
         (PMotion19(G6FC6)^[PSlots19(Slots)^[A0].W4, Integer(PSlots19(Slots)^[A0].L1A), 1] = 15) then
        begin
          if PSlots19(Slots)^[A0].W26 = 0 then
          begin
      Routing := 0;
      if PSlots19(Slots)^[A0].W0 > PSlots19(Slots)^[A0].W1E then Routing := Routing + 1;
      if PSlots19(Slots)^[A0].W0 < PSlots19(Slots)^[A0].W1E then Routing := Routing + 2;
      if PSlots19(Slots)^[A0].W1 > PSlots19(Slots)^[A0].W20 then Routing := Routing + 4;
      if PSlots19(Slots)^[A0].W1 < PSlots19(Slots)^[A0].W20 then Routing := Routing + 8;
            if Routes.Values[Routing] = 255 then
            begin
              if (PSlots19(Slots)^[A0].W0 = PSlots19(Slots)^[A0].W1E)
        and (PSlots19(Slots)^[A0].W1 = PSlots19(Slots)^[A0].W20) then
              begin
                PSlots19(Slots)^[A0].Target := PSlots19(Slots)^[A0].Finish;
                PSlots19(Slots)^[A0].W18 := 100;
                PSlots19(Slots)^[A0].W4 := ResolveAdjacentKind88To107Heading(A0);
              if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(35);
              end;
              if (PSlots19(Slots)^[A0].W0 = PSlots19(Slots)^[A0].W22)
        and (PSlots19(Slots)^[A0].W1 = PSlots19(Slots)^[A0].W24) then
                RemoveActorSlot(A0);
            end
            else
            begin
      PSlots19(Slots)^[A0].W4 := Routes.Values[Routing];
      PSlots19(Slots)^[A0].L1A := Timings.Values[PSlots19(Slots)^[A0].W4];
            end;
            if IsActorDirectionBlocked(PSlots19(Slots)^[A0].W4, A0) = 1 then
              ChooseActorDetourOrRemove(A0);
          end
          else
          begin
            if IsActorDirectionTerrainBlocked(PSlots19(Slots)^[A0].W4, A0) = 1 then
              RemoveActorSlot(A0)
            else
            begin
              if (PSlots19(Slots)^[A0].W0 + Directions.Steps[PSlots19(Slots)^[A0].W4, 0] > 0) and
                 (PSlots19(Slots)^[A0].W0 + Directions.Steps[PSlots19(Slots)^[A0].W4, 0] < 250) and
                 (PSlots19(Slots)^[A0].W1 + Directions.Steps[PSlots19(Slots)^[A0].W4, 1] > 0) and
                 (PSlots19(Slots)^[A0].W1 + Directions.Steps[PSlots19(Slots)^[A0].W4, 1] < 250) then
              begin
                PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
                PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0 + Directions.Steps[PSlots19(Slots)^[A0].W4, 0],
                  PSlots19(Slots)^[A0].W1 + Directions.Steps[PSlots19(Slots)^[A0].W4, 1]] := PSlots19(Slots)^[A0].B17;
                Dec(PSlots19(Slots)^[A0].W26);
              end
              else
                RemoveActorSlot(A0);
            end;
          end;
        end;
      end
      else
      begin
        Dec(PSlots19(Slots)^[A0].W18);
        if PSlots19(Slots)^[A0].B17 in [34..36] then UpdateKind34To36SpriteOffsets(A0);
      end;
      if PSlots19(Slots)^[A0].B17 in [34..36] then UpdateKind34To36SpriteOffsets(A0);
    end;
    46:
    begin
      case PSlots19(Slots)^[A0].W1E of
      3: begin
        Dec(PSlots19(Slots)^[A0].W18);
        if PSlots19(Slots)^[A0].W18 = 0 then PSlots19(Slots)^[A0].W1E := 0;
      end;
      4: begin
        Dec(PSlots19(Slots)^[A0].W18);
        if PSlots19(Slots)^[A0].W18 = 0 then
        begin
          RemoveActorSlot(A0);
          PrimaryActorTileStateMap^[PSlots19(Slots)^[A0].W0, PSlots19(Slots)^[A0].W1] := 255;
        end;
      end;
      0: begin
              if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(29);
        if PSlots19(Slots)^[A0].W26 < 220 then
          PSlots19(Slots)^[A0].W26 := PSlots19(Slots)^[A0].W26 + 3
        else
        begin
          PSlots19(Slots)^[A0].W1E := 2;
          PSlots19(Slots)^[A0].W20 := 8;
          PSlots19(Slots)^[A0].W24 := 0;
          PSlots19(Slots)^[A0].W18 := Random(5) + 3;
          PSlots19(Slots)^[A0].W22 := PSlots19(Slots)^[A0].W18;
        end;
      end;
      1: begin
        if PSlots19(Slots)^[A0].W26 > 0 then
        begin
          PSlots19(Slots)^[A0].W26 := PSlots19(Slots)^[A0].W26 - 3;
          if PSlots19(Slots)^[A0].W26 <= 0 then
          begin
            PSlots19(Slots)^[A0].W26 := 0;
            PSlots19(Slots)^[A0].W1E := 4;
            PSlots19(Slots)^[A0].W18 := 20;
          end;
        end;
      end;
      2: begin
        Inc(PSlots19(Slots)^[A0].L1A);
        if PSlots19(Slots)^[A0].L1A > Counts.Values[PSlots19(Slots)^[A0].W4, 0] then
        begin
          PSlots19(Slots)^[A0].L1A := 0;
          PSlots19(Slots)^[A0].W0 := PSlots19(Slots)^[A0].W0 + Directions.Steps[PSlots19(Slots)^[A0].W4, 0];
          PSlots19(Slots)^[A0].W1 := PSlots19(Slots)^[A0].W1 + Directions.Steps[PSlots19(Slots)^[A0].W4, 1];
          PSlots19(Slots)^[A0 + 100].W0 := PSlots19(Slots)^[A0].W0;
          PSlots19(Slots)^[A0 + 100].W1 := PSlots19(Slots)^[A0].W1;
        end;
        if (PWideMotion19(G6FE2)^[PSlots19(Slots)^[A0].W4, Integer(PSlots19(Slots)^[A0].L1A), 0] = 31) and
           (PWideMotion19(G6FE2)^[PSlots19(Slots)^[A0].W4, Integer(PSlots19(Slots)^[A0].L1A), 1] = 15) then
        begin
          Inc(PSlots19(Slots)^[A0].W24);
          if PSlots19(Slots)^[A0].W24 = PSlots19(Slots)^[A0].W22 then
          begin
            PSlots19(Slots)^[A0].W24 := 0;
            PSlots19(Slots)^[A0].W4 := AdjustOctantDirectionOnce(PSlots19(Slots)^[A0].W4 + 1);
            Dec(PSlots19(Slots)^[A0].W20);
            if PSlots19(Slots)^[A0].W20 = 0 then PSlots19(Slots)^[A0].W1E := 1;
          end;
          PSlots19(Slots)^[A0].L1A := Counts.Values[PSlots19(Slots)^[A0].W4, 1];
        end;
      end;
      end;
      UpdateKind46PairedSpritesAndOffsets(A0);
    end;
    48:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 432;

      end;
    end;
    49:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 438;

      end;
    end;
    50:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 447;

      end;
    end;
    51:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 454;

      end;
    end;
    52:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 461;
        if PSlots19(Slots)^[A0].W18 = 6 then
        begin
          PSlots19(Slots)^[A0].W2 := 8;
          PSlots19(Slots)^[A0].W3 := 3;
        end;
      end;
    end;
    53:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        Dec(PSlots19(Slots)^[A0].W20);
        UpdateActorNegativeYOffsets(A0);
        if PSlots19(Slots)^[A0].W20 = 0 then
        begin
          Dec(PSlots19(Slots)^[A0].W1);
          Dec(PSlots19(Slots)^[A0].W1E);
          PSlots19(Slots)^[A0].W20 := 4;
        end;
        if PSlots19(Slots)^[A0].W1E = 0 then RemoveActorSlot(A0);
        PSlots19(Slots)^[A0].W18 := 1;
      end;
      PSlots19(Slots)^[A0].W5 := Sprites.Values[DATEN.Pred7c, 53] + PSlots19(Slots)^[A0].W18;
    end;
    54:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        Dec(PSlots19(Slots)^[A0].W20);
        UpdateActorNegativeXOffsets(A0);
        if PSlots19(Slots)^[A0].W20 = 0 then
        begin
          Dec(PSlots19(Slots)^[A0].W0);
          Dec(PSlots19(Slots)^[A0].W1E);
          PSlots19(Slots)^[A0].W20 := 4;
        end;
        if PSlots19(Slots)^[A0].W1E = 0 then RemoveActorSlot(A0);
        PSlots19(Slots)^[A0].W18 := 1;
      end;
      PSlots19(Slots)^[A0].W5 := Sprites.Values[DATEN.Pred7c, 54] + PSlots19(Slots)^[A0].W18;
    end;
    55:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        Dec(PSlots19(Slots)^[A0].W20);
        UpdateActorTwoStepNegativeYOffsets(A0);
        if PSlots19(Slots)^[A0].W20 = 0 then
        begin
          Dec(PSlots19(Slots)^[A0].W1);
          Dec(PSlots19(Slots)^[A0].W1E);
          PSlots19(Slots)^[A0].W20 := 2;
        end;
        if PSlots19(Slots)^[A0].W1E = 0 then RemoveActorSlot(A0);
        PSlots19(Slots)^[A0].W18 := 1;
      end;
      PSlots19(Slots)^[A0].W5 := Sprites.Values[DATEN.Pred7c, 55] + PSlots19(Slots)^[A0].W18;
    end;
    56:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        Dec(PSlots19(Slots)^[A0].W20);
        UpdateActorTwoStepNegativeXOffsets(A0);
        if PSlots19(Slots)^[A0].W20 = 0 then
        begin
          Dec(PSlots19(Slots)^[A0].W0);
          Dec(PSlots19(Slots)^[A0].W1E);
          PSlots19(Slots)^[A0].W20 := 2;
        end;
        if PSlots19(Slots)^[A0].W1E = 0 then RemoveActorSlot(A0);
        PSlots19(Slots)^[A0].W18 := 1;
      end;
      PSlots19(Slots)^[A0].W5 := Sprites.Values[DATEN.Pred7c, 56] + PSlots19(Slots)^[A0].W18;
    end;
    57:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        Dec(PSlots19(Slots)^[A0].W1);
        Dec(PSlots19(Slots)^[A0].W1E);
        if PSlots19(Slots)^[A0].W1E = 0 then RemoveActorSlot(A0);
        PSlots19(Slots)^[A0].W18 := 1;
      end;
      PSlots19(Slots)^[A0].W5 := Sprites.Values[DATEN.Pred7c, 57] + PSlots19(Slots)^[A0].W18;
    end;
    58:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      begin
        Dec(PSlots19(Slots)^[A0].W0);
        Dec(PSlots19(Slots)^[A0].W1E);
        if PSlots19(Slots)^[A0].W1E = 0 then RemoveActorSlot(A0);
        PSlots19(Slots)^[A0].W18 := 1;
      end;
      PSlots19(Slots)^[A0].W5 := Sprites.Values[DATEN.Pred7c, 58] + PSlots19(Slots)^[A0].W18;
    end;
    59:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 2 + 502;

      end;
    end;
    60:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 div 2 + 504;

      end;
    end;
    61:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 div 2 + 514;

      end;
    end;
    62:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 div 2 + 524;

      end;
    end;
    63:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 533;

      end;
    end;
    64:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 div 2 + 543;

      end;
    end;
    65:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 553;

      end;
    end;
    66:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 563;

      end;
    end;
    67:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 573;

      end;
    end;
    68:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 583;

      end;
    end;
    69:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 593;

      end;
    end;
    71:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 = 9 then
          if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(41);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 603;

      end;
    end;
    72:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 = 9 then
          if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(41);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 613;

      end;
    end;
    73:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 = 9 then
          if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(41);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 623;

      end;
    end;
    74:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 = 9 then
          if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(41);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 633;

      end;
    end;
    75:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 = 9 then
          if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(41);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 643;

      end;
    end;
    76:
    begin
      Inc(PSlots19(Slots)^[A0].W18);
      if PSlots19(Slots)^[A0].W18 = 9 then
          if IsPackedPositionVisible(PCoordinateSlots19(Slots)^[A0].Coordinate) <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(41);
      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 653;

      end;
    end;
    77:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 663;

      end;
    end;
    78:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 673;

      end;
    end;
    79:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 663;

      end;
    end;
    80:
    begin
      Inc(PSlots19(Slots)^[A0].W18);

      if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
        RemoveActorSlot(A0)
      else
      begin
        PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 mod 10 + 663;

      end;
    end;
    end;
  case PSlots19(Slots)^[A0].B17 of
  42: begin
    Inc(PSlots19(Slots)^[A0].W18);
    if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then RemoveActorSlot(A0);
  end;
  70: begin
    Inc(PSlots19(Slots)^[A0].W18);
    if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then RemoveActorSlot(A0);
  end;
  25: begin

    Inc(PSlots19(Slots)^[A0].W18);

    if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      RemoveActorSlot(A0)
    else
    begin
      PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 219;

    end;
  end;
  37: begin

    Inc(PSlots19(Slots)^[A0].W18);

    if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then
      RemoveActorSlot(A0)
    else
    begin
      PSlots19(Slots)^[A0].W5 := PSlots19(Slots)^[A0].W18 + 331;

    end;
  end;
  1: begin
    Dec(PSlots19(Slots)^[A0].W3);
    if PSlots19(Slots)^[A0].W3 = 0 then RemoveActorSlot(A0);
  end;
  43, 44, 45: begin
    Inc(PSlots19(Slots)^[A0].W18);
    if PSlots19(Slots)^[A0].W18 >= PSlots19(Slots)^[A0].L1A then PSlots19(Slots)^[A0].W18 := 0;
    PSlots19(Slots)^[A0].W5 := (PSlots19(Slots)^[A0].B17 - 43) * 3 + 399 + PSlots19(Slots)^[A0].W18 div 10;
  end;
  end;
end;
end.
