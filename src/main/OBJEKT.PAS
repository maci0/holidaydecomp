unit OBJEKT;
{ Reconstructed scaffold, holiday.exe code segment 19 (14811 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: no strings, logic-only unit, name unknown.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses Classes;

function InMap19(Y, X: Word): Boolean;
function Wrap19(N: Word): Word;
function Proc19_00EF(A0, A1: Word): LongInt;
function Proc19_01C0(A1, A2, A3: Word): Boolean;
procedure Proc19_03B3(A0: Integer; A1: Word; A2: Integer);
procedure Proc19_0745(A0: Word);
procedure Proc19_0A14(A0: Word);
procedure Proc19_0CE3(A0: Word);
procedure Proc19_0E6D(A0: Word);
procedure Proc19_109F(A0: Word);
var
  G3CF4: array[0..12, 0..3] of Integer;


implementation

uses THINTERG, TDUMMYFO, ANIM, SOUND, MAP, DataVal;

function InMap19(Y, X: Word): Boolean;
begin
  InMap19 := (Y > 0) and (Y < 250) and (X > 0) and (X < 250);
end;

function Wrap19(N: Word): Word;
var
  R: Word;
begin
  if N > 7 then
    R := N - 8
  else if N < 0 then
    R := N + 8
  else
    R := N;
  Wrap19 := R;
end;

{$F-}
{ ADDRESS: MAIN 0x00130002 }
function Proc19_0002(A0: Word): Word;
begin
  with PSlotArrF17(Slots)^[A0] do
    if (Proc0_3DC9(W0 + 1, W1) >= $58) and (Proc0_3DC9(W0 + 1, W1) <= $6B) then
      Proc19_0002 := 2
    else if (Proc0_3DC9(W0 - 1, W1) >= $58) and (Proc0_3DC9(W0 - 1, W1) <= $6B) then
      Proc19_0002 := 2
    else if (Proc0_3DC9(W0, W1 - 1) >= $58) and (Proc0_3DC9(W0, W1 - 1) <= $6B) then
      Proc19_0002 := 0
    else if (Proc0_3DC9(W0, W1 + 1) >= $58) and (Proc0_3DC9(W0, W1 + 1) <= $6B) then
      Proc19_0002 := 0
    else
      Proc17_2DF2(A0);
end;
{$F+}

{ ADDRESS: MAIN 0x001300ef }
function Proc19_00EF(A0, A1: Word): LongInt;
type
  TCoordinateView19 = packed record
    Prefix: array[0..$E3] of Byte;
    Points: array[0..3, 0..1] of Word;
  end;
  TCoordArray19 = array[0..3] of LongInt;
  PCoordArray19 = ^TCoordArray19;
var
  I: Integer;
  D: array[0..3] of Integer;
  Min, Best: Integer;
  Coordinates: TCoordinateView19 absolute DataVal.Data3C00;
begin
  Min := 5000;
  D[0] := Abs(Integer(A1) - Integer(Coordinates.Points[0, 0])) + Abs(Integer(A0) - Integer(Coordinates.Points[0, 1]));
  D[1] := Abs(Integer(A1) - Integer(Coordinates.Points[1, 0])) + Abs(Integer(A0) - Integer(Coordinates.Points[1, 1]));
  D[2] := Abs(Integer(A1) - Integer(Coordinates.Points[2, 0])) + Abs(Integer(A0) - Integer(Coordinates.Points[2, 1]));
  D[3] := Abs(Integer(A1) - Integer(Coordinates.Points[3, 0])) + Abs(Integer(A0) - Integer(Coordinates.Points[3, 1]));
  for I := 0 to 3 do
    if D[I] < Min then
    begin
      Min := D[I];
      Best := I;
    end;
  Proc19_00EF := PCoordArray19(@Coordinates.Points)^[Best];
end;

{ ADDRESS: MAIN 0x001301c0 }
function Proc19_01C0(A1, A2, A3: Word): Boolean;
begin
  if (Proc0_3E0D(A2, A1) = 2) and (Proc0_3E8D(A2, A1) = $10) and
     (Proc0_3D54(0, A1, A2) = $FF) and (Proc0_3DC9(A2, A1) = $FF) then
    Proc19_01C0 := True
  else
    Proc19_01C0 := False;
end;

{$F-}
{ ADDRESS: MAIN 0x00130217 }
function Proc19_0217(A0: Integer; A1: Word): Byte;
type
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
var
  X, Y: Integer;
  Directions: TDirectionView19 absolute DataVal.Data3600;
begin
  if (A0 >= 0) and (A0 <= 7) then
  begin
    Y := Integer(PSlotArrF17(Slots)^[A1].W0) + Directions.Steps[A0, 0];
    X := Integer(PSlotArrF17(Slots)^[A1].W1) + Directions.Steps[A0, 1];
    if (Proc0_3E0D(Y, X) = 2) and (Proc0_3E8D(Y, X) = $10) and
       (Proc0_3DC9(Y, X) = $FF) and (Proc0_3D54(0, X, Y) = $FF) then
      Proc19_0217 := 0
    else
      Proc19_0217 := 1;
  end
  else
  begin
    Proc17_2DF2(A1);
    Proc19_0217 := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001302c3 }
function Proc19_02C3(A0: Integer; A1: Word): Byte;
type
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
var
  X, Y: Integer;
  Directions: TDirectionView19 absolute DataVal.Data3600;
begin
  if (A0 >= 0) and (A0 <= 7) then
  begin
    Y := Integer(PSlotArrF17(Slots)^[A1].W0) + Directions.Steps[A0, 0];
    X := Integer(PSlotArrF17(Slots)^[A1].W1) + Directions.Steps[A0, 1];
    if (Proc0_3E0D(Y, X) = 2) and (Proc0_3E8D(Y, X) = $10) and
       (Proc0_3DC9(Y, X) = $FF) then
      Proc19_02C3 := 0
    else
      Proc19_02C3 := 1;
  end
  else
  begin
    Proc17_2DF2(A1);
    Proc19_02C3 := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00130357 }
function Proc19_0357(A0, A1: Word): Byte;
type
  TDirectionView19 = packed record
    Prefix: array[0..$5F] of Byte;
    Steps: array[0..7, 0..1] of Integer;
  end;
var
  X, Y: Integer;
  Directions: TDirectionView19 absolute DataVal.Data3600;
begin
  Y := Integer(PSlotArrF17(Slots)^[A1].W0) + Directions.Steps[A0, 0];
  X := Integer(PSlotArrF17(Slots)^[A1].W1) + Directions.Steps[A0, 1];
  if Proc19_01C0(X, Y, A1) then
    Proc19_0357 := 1
  else
    Proc19_0357 := 0;
end;
{$F+}

{ ADDRESS: MAIN 0x001303b3 }
procedure Proc19_03B3(A0: Integer; A1: Word; A2: Integer);
var
  I, C2, C0: Integer;
begin
  for I := 0 to A2 do
  begin
    C0 := Integer(PSlotArrF17(Slots)^[A1].W0) + Random(Word(A0)) - (A0 - 1) div 2;
    C2 := Integer(PSlotArrF17(Slots)^[A1].W1) + Random(Word(A0)) - (A0 - 1) div 2;
    if Proc19_01C0(C2, C0, A1) then
    begin
      I := A2;
      PSlotArrF17(Slots)^[A1].W1E := C0;
      PSlotArrF17(Slots)^[A1].W20 := C2;
    end
    else if I = A2 then
      Proc17_2DF2(A1);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00130497 }
function Proc19_0497(P: Integer): Integer;
var
  R: Integer;
begin
  if P > 7 then
    Proc19_0497 := P - 8
  else if P < 0 then
    Proc19_0497 := P + 8
  else
    Proc19_0497 := P;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001304ca }
function Proc19_04CA(X, A, B: Integer): Boolean;
begin
  if (A > 0) and (A < $FA) and (B > 0) and (B < $FA) then
    Proc19_04CA := False
  else
    Proc19_04CA := True;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001304f9 }
procedure Proc19_04F9(A0: Word);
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
  Directions: TDirectionView19 absolute DataVal.Data3600;
  Permutations: TPermutationView19 absolute DataVal.Data3C00;
begin
  Found := False;
  RandomRow := Random(8);
  for J := 0 to 5 do
  begin
    Clear := True;
    Direction := Proc19_0497(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
    for I := 0 to 9 do
    begin
      Coords.A := PSlotArrF17(Slots)^[A0].W0 + Word(Word(Directions.Steps[Direction, 0]) * I);
      Coords.B := PSlotArrF17(Slots)^[A0].W1 + Word(Word(Directions.Steps[Direction, 1]) * I);
      if (Proc0_3E0D(Coords.A, Coords.B) <> 2) or (Proc0_3E8D(Coords.A, Coords.B) <> $10) or
         Proc19_04CA(A0, Coords.A, Coords.B) then
      begin
        Clear := False;
        Break;
      end;
    end;
    if Clear then
    begin
      PSlotArrF17(Slots)^[A0].W26 := 9;
      PSlotArrF17(Slots)^[A0].W4 :=
        Proc19_0497(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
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
      Direction := Proc19_0497(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
      for I := 0 to 4 do
      begin
        if (Proc0_3E0D(Coords.A, Coords.B) <> 2) or (Proc0_3E8D(Coords.A, Coords.B) <> $10) or
           Proc19_04CA(A0, Coords.A, Coords.B) then
        begin
          Clear := False;
          Break;
        end;
      end;
      if Clear then
      begin
        PSlotArrF17(Slots)^[A0].W26 := 4;
        PSlotArrF17(Slots)^[A0].W4 :=
          Proc19_0497(Integer(PSlotArrF17(Slots)^[A0].W4) + Permutations.Rows[RandomRow, J]);
        Found := True;
        Break;
      end;
    end;
    if not Found then Proc17_2DF2(A0);
  end;
  if Random(50) = 1 then Proc17_2DF2(A0);
end;
{$F+}

{ ADDRESS: MAIN 0x00130745 }
procedure Proc19_0745;
begin
  case Pred7c of
    0:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 8;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 16;
            PSlotArrF17(Slots)^[A0].W3 := 5;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 24;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := PSlotArrF17(Slots)^[A0].W20;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
      end;
    2:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 16;
            PSlotArrF17(Slots)^[A0].W3 := 5;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 8;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := PSlotArrF17(Slots)^[A0].W20;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 24;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
      end;
    1:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 20;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 12;
            PSlotArrF17(Slots)^[A0].W3 := 4;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 4;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 28;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
      end;
    3:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 12;
            PSlotArrF17(Slots)^[A0].W3 := 4;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 20;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 28;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 4;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00130a14 }
procedure Proc19_0A14;
begin
  case Pred7c of
    3:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 8;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 16;
            PSlotArrF17(Slots)^[A0].W3 := 5;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 24;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := PSlotArrF17(Slots)^[A0].W20;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
      end;
    1:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 16;
            PSlotArrF17(Slots)^[A0].W3 := 5;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 8;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := PSlotArrF17(Slots)^[A0].W20;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 24;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
      end;
    0:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 20;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 12;
            PSlotArrF17(Slots)^[A0].W3 := 4;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 4;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 28;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
      end;
    2:
      case PSlotArrF17(Slots)^[A0].W20 of
        3:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 12;
            PSlotArrF17(Slots)^[A0].W3 := 4;
          end;
        2:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 20;
            PSlotArrF17(Slots)^[A0].W3 := 9;
          end;
        1:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 28;
            PSlotArrF17(Slots)^[A0].W3 := 14;
          end;
        0:
          begin
            PSlotArrF17(Slots)^[A0].W2 := 4;
            PSlotArrF17(Slots)^[A0].W3 := 1;
          end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x00130ce3 }
procedure Proc19_0CE3;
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
procedure Proc19_0E6D;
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
procedure Proc19_109F;
begin
end;
{ Synthetic CallersInit19 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
