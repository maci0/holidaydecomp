unit BAUEN;
{ Reconstructed scaffold, holiday.exe code segment 21 (15314 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: WLB*/WLT* road- and building-placement logic, Compbau.dat.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses Classes;

type
  TFit21 = packed record
    Lo: Integer;
    Hi: Integer;
  end;
  PFitting21 = ^TFit21;
  TByte21 = array[2..384] of Byte;
  PByte21 = ^TByte21;
  TGuard21 = array[-127..255] of Byte;
  PGuard21 = ^TGuard21;
  TRec736E = packed record
    A: LongInt;
    Gap4: array[0..3] of Byte;
    C: LongInt;
    GapC: array[0..3] of Byte;
  end;
  TRec736ETab = array[0..255] of TRec736E;
  PRec736E = ^TRec736ETab;
  TVar21 = packed record
    case Word of
      0: (W: TFit21);
      1: (Ptr: Pointer);
  end;
  TCell12 = packed record
    P0: array[0..1] of Byte;
    B2: Byte;
    P3: Byte;
    B4: Byte;
    P5: array[0..2] of Byte;
    B8: Byte;
    P9: Byte;
    B10: Byte;
    P11: Byte;
  end;
  TCell12Tab = array[2..257] of TCell12;
  PCell12 = ^TCell12Tab;
  TSel21 = packed record
    P0: array[0..9] of Byte;
    W10: Integer;
    P12: array[0..3] of Byte;
  end;
  TSel21Tab = array[0..255] of TSel21;
  PSel21 = ^TSel21Tab;
procedure Proc21_0002;
procedure Proc21_0373(Amount: LongInt);
procedure Proc21_0523(Building: Byte);
procedure Proc21_2CC1(A0, A1: Byte);
procedure Proc21_302E;
procedure Proc21_3080(var F: File);
procedure Proc21_32EC(var F: File);
procedure Proc21_3558;
procedure Proc21_388B;
procedure Proc21_3A6C;


implementation

uses DATEN, GFX, SCHLUSS, SEG15, ANIM, MAP, DataVal;

{ ADDRESS: MAIN 0x00150002 }
procedure Proc21_0002;
type
  PPointer21 = ^Pointer;
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  TStreams21 = array[2..2] of GFX.TThree6;
  PStreams21 = ^TStreams21;
var
  Player: Byte;
  Y, X: Integer;
  Coord: TFit21 absolute X;
begin
  for Player := 2 to DataVal.Data1400[$79] do
  begin
    PByte21(G70D6)^[Player] := 0;
    PByte21(G70C6)^[Player] := 0;
    PByte21(G70D2)^[Player] := 0;
    for X := 1 to 250 do
      for Y := 1 to 250 do
        if G5514^[X, Y] = Player then
        begin
          { shortcut: one-row views retain native strides until allocation extents are recorded. }
          PCoords21(PPointer21(@MAP.Pad7080[$22])^)^[Player] := Coord;
          { Aliased stores preserve the native early exit from both for loops. }
          Coord.Lo := 250;
          Coord.Hi := 250;
        end;
  end;
  for X := 1 to 250 do
    for Y := 1 to 250 do
    begin
      Player := G5514^[X, Y];
      if (Player >= 2) and (Player <= DataVal.Data1400[$79]) and
        (MapTileA^[X, Y] >= 10) and (MapTileA^[X, Y] <= 58) and (Random(3) = 1) then
        Proc6_0CAF(@PStreams21(PPointer21(@MAP.Pad70E2[4])^)^[Player], Y, X, Random(4));
    end;
end;

{$F-}

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150221 }
function Proc21_0221(Player: Byte; Budget: LongInt): LongInt;
type
  PLong21 = ^LongInt;
  TPool21 = array[0..8] of LongInt;
  PPool21 = ^TPool21;
  PWord21 = ^Word;
  TForm21 = packed record
    Pad: array[0..$203] of Byte;
    W204, W206: Word;
  end;
  PForm21 = ^TForm21;
var
  Value: LongInt;
  Form: PForm21 absolute MAP.Pad6536;

{ ADDRESS: MAIN 0x00150167 }
function Proc21_0167: LongInt;
var
  Available: LongInt;
begin
  { shortcut: inline the pure native 15:057A getter until its shared declaration returns LongInt. }
  Available := Proc15_0191(Player) - PPool21(@MAP.Pad6F30[$1C])^[Player] +
    PLong21(@MAP.Pad64C2[12])^;
  if Budget > Available then
    Proc21_0167 := 0
  else
    Proc21_0167 := Budget +
      Random(1000) * (Proc6_0F53(Available, Budget * 3) - Budget) div 999;
end;

begin
  if (Player >= 2) and (Player <= DataVal.Data1400[$79]) then
  begin
    if PGuard21(G6F24)^[Player] <> 0 then
      Value := 0
    else if PWord21(@MAP.Pad653E[$30])^ = $15 then
    begin
      if Proc6_1FC2(Form^.W206, Form^.W204) then
      begin
        if G5514^[Form^.W204, Form^.W206] = Player then
          Value := 0
        else
          Value := Proc21_0167;
      end
      else
        Value := Proc21_0167;
    end
    else if PWord21(@MAP.Pad653E[$30])^ <> $16 then
    begin
      if PByte21(G70D6)^[Player] <> 0 then
        Value := 0
      else
        Value := Proc21_0167;
    end
    else
      Value := Proc21_0167;
  end
  else if Player = 1 then
  begin
    Value := Proc15_0191(1);
    if (PWord21(@MAP.Pad653E[$30])^ = $15) and
      Proc6_1FC2(Form^.W206, Form^.W204) and
      (G5514^[Form^.W204, Form^.W206] = Player) then
      Value := 0;
  end
  else
    Value := 0;
  Proc21_0221 := Value;
end;
{$F+}

{ ADDRESS: MAIN 0x00150373 }
procedure Proc21_0373(Amount: LongInt);
type
  TValues21 = array[1..8] of LongInt;
  PValues21 = ^TValues21;
var
  Player: Integer;
begin
  for Player := 1 to 8 do
    PValues21(@MAP.Pad653E[$10])^[Player] := Proc21_0221(Byte(Player), Amount);
end;

{$F-}
{ ADDRESS: MAIN 0x001503a6 }
function Proc21_03A6(Building: Byte; Kind: ShortInt): Boolean;
type
  TRule21 = packed record
    B0, B1, B2, B3, B4, B5, B6: Byte;
  end;
  TRules21 = array[0..12] of TRule21;
  PRules21 = ^TRules21;
  TBuilding21 = packed record
    Pad0: array[0..7] of Byte;
    W8, W10: Word;
    Pad12: array[0..7] of Byte;
  end;
  TBuildings21 = array[0..255] of TBuilding21;
  PBuildings21 = ^TBuildings21;
begin
  Proc21_03A6 :=
    ((PRules21(G70EE)^[Kind].B0 = $FF) or
     (PRules21(G70EE)^[Kind].B0 = PBuildings21(G7372)^[Building].W8)) and
    ((PRules21(G70EE)^[Kind].B1 = $FF) or
     (PRules21(G70EE)^[Kind].B1 = PBuildings21(G7372)^[Building].W10) or
     (PRules21(G70EE)^[Kind].B2 = $FF) or
     (PRules21(G70EE)^[Kind].B2 = PBuildings21(G7372)^[Building].W10)) and
    ((PRules21(G70EE)^[Kind].B3 = $FF) or (PRules21(G70EE)^[Kind].B3 = Building) or
     (PRules21(G70EE)^[Kind].B4 = $FF) or (PRules21(G70EE)^[Kind].B4 = Building) or
     (PRules21(G70EE)^[Kind].B5 = $FF) or (PRules21(G70EE)^[Kind].B5 = Building) or
     (PRules21(G70EE)^[Kind].B6 = $FF) or (PRules21(G70EE)^[Kind].B6 = Building));
end;
{$F+}

{ ADDRESS: MAIN 0x00150523 }
procedure Proc21_0523(Building: Byte);
type
  TBucket21 = packed record
    Count: Byte;
    Items: array[1..40] of Byte;
  end;
  TBuckets21 = array[0..10] of TBucket21;
  PBuckets21 = ^TBuckets21;
  PBucketPointer21 = ^PBuckets21;
var
  Kind: ShortInt;
begin
  for Kind := 0 to 10 do
    if Proc21_03A6(Building, Kind) then
    begin
      Inc(PBucketPointer21(@MAP.Pad70E2[8])^^[Kind].Count);
      PBucketPointer21(@MAP.Pad70E2[8])^^[Kind].Items[
        PBucketPointer21(@MAP.Pad70E2[8])^^[Kind].Count] := Building;
    end;
end;

{$F-}
{ ADDRESS: MAIN 0x00150582 }
function Proc21_0582(P: PFitting21; Amount, Code: Byte): Boolean;
var
  Ok: Boolean;
begin
  Ok := True;
  case Code of
    0:
      if (250 - Amount) >= P^.Hi then
        P^.Hi := Amount + P^.Hi
      else
        Ok := False;
    1:
      if (250 - Amount) >= P^.Lo then
        P^.Lo := Amount + P^.Lo
      else
        Ok := False;
    2:
      if Amount <= P^.Hi then
        P^.Hi := P^.Hi - Amount
      else
        Ok := False;
    3:
      if Amount <= P^.Lo then
        P^.Lo := P^.Lo - Amount
      else
        Ok := False;
  else
    Ok := False;
  end;
  Proc21_0582 := Ok;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015064b }
function Proc21_064B(Y, X: Word): Byte;
type
  TTileSets21 = packed record
    Pad: array[0..$3F] of Byte;
    Occupied, Special: DataVal.TByteSet;
  end;
var
  Code: Byte;
  TileSets: TTileSets21 absolute DataVal.PadData1200_00CA;
begin
  if not Proc6_1FC2(Y, X) then
    Code := 6
  else if not (MapTileMid^[X, Y] in DataVal.Set1358) then
    Code := 3
  else if MapTileA^[X, Y] = 2 then
    Code := 1
  else if (MapTileA^[X, Y] >= 10) and (MapTileA^[X, Y] <= 58) then
    Code := 4
  else if (MapTileA^[X, Y] > 58) and (MapTileA^[X, Y] <= 94) and
    not (MapTileA^[X, Y] in TileSets.Special) then
    Code := 2
  else if not (MapTileC^[X, Y] in TileSets.Occupied) then
    Code := 5
  else
    Code := 0;
  Proc21_064B := Code;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015078a }
function Proc21_078A(Actor: Byte): Boolean;
type
  TChoices21 = array[0..12, 0..40] of Byte;
  PChoices21 = ^TChoices21;
  PPChoices21 = ^PChoices21;
var
  Kind: ShortInt;
  Done, Found: Boolean;
  Attempts: Integer;
begin
  Kind := PByte21(G70CE)^[Actor];
  Done := False;
  case Kind of
    0:
      begin
        Found := False;
        Attempts := 1;
        while (not Found) and (Attempts <= 100) do
        begin
          PByte21(G70DA)^[Actor] := PPChoices21(@MAP.Pad70E2[8])^^[Kind, Random(PPChoices21(@MAP.Pad70E2[8])^^[Kind, 0]) + 1];
          Found := True;
          Done := True;
          Inc(Attempts);
        end;
      end;
    10:
      begin
        Found := False;
        Attempts := 1;
        while (not Found) and (Attempts <= 100) do
        begin
          PByte21(G70DA)^[Actor] := PPChoices21(@MAP.Pad70E2[8])^^[Kind, Random(PPChoices21(@MAP.Pad70E2[8])^^[Kind, 0]) + 1];
          Found := True;
          Done := True;
          Inc(Attempts);
        end;
      end;
    4, 5, 6, 7, 8, 9:
      begin
        Found := False;
        Attempts := 1;
        while (not Found) and (Attempts <= 100) do
        begin
          PByte21(G70DA)^[Actor] := PPChoices21(@MAP.Pad70E2[8])^^[Kind, Random(PPChoices21(@MAP.Pad70E2[8])^^[Kind, 0]) + 1];
          Found := True;
          Done := True;
          Inc(Attempts);
        end;
      end;
    1, 2, 3:
      begin
        PByte21(G70DA)^[Actor] := PPChoices21(@MAP.Pad70E2[8])^^[Kind, Random(PPChoices21(@MAP.Pad70E2[8])^^[Kind, 0]) + 1];
        Done := True;
      end;
  end;
  Proc21_078A := Done;
end;
{$F+}

{$F-}
{ Proc21_0927 is defined inside its native parent Proc21_0987. }
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150987 }
function Proc21_0987(Actor: Byte): Boolean;
type
  TCoords21 = array[2..8] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
  TDecisionRegion21 = packed record
    Pad0: array[0..2] of Byte;
    B3: Byte;
    Pad4: array[0..$1D] of Byte;
    L22: LongInt;
    Pad26: array[0..$27] of Byte;
    L4E: LongInt;
    Pad52: array[0..$27] of Byte;
    L7A: LongInt;
    Pad7E: array[0..$27] of Byte;
    LA6: LongInt;
    PadAA: array[0..$27] of Byte;
    LD2, LD6, LDA, LDE, LE2, LE6, LEA: LongInt;
  end;
  PDecisionRegion21 = ^TDecisionRegion21;
var
  Coord: TFit21;
  Region: Word;
  Info: PDecisionRegion21;
{ ADDRESS: MAIN 0x00150927 }
  function Proc21_0927(Extra, Limit: LongInt; Choice: ShortInt): Boolean;
  type
    TChoiceCosts21 = array[0..12] of LongInt;
    TPlayerCosts21 = array[2..8] of TChoiceCosts21;
    PPlayerCosts21 = ^TPlayerCosts21;
    PPPlayerCosts21 = ^PPlayerCosts21;
  begin
    Proc21_0927 := False;
    if PPPlayerCosts21(@MAP.Pad64F6[$1C])^^[Actor][Choice] + Extra <= Limit then
    begin
      PByte21(G70CE)^[Actor] := Byte(Choice);
      Proc21_0927 := True;
    end;
  end;
begin
  Coord := PPCoords21(@MAP.Pad7080[$22])^^[Actor];
  Region := GFX.Proc6_1E62(Coord.Lo, Coord.Hi);
  if Region = 0 then
    Proc21_0987 := False
  else if PByte21(G70D2)^[Actor] <> 0 then
  begin
    PByte21(G70CE)^[Actor] := 0;
    Proc21_0987 := True;
  end
  else
  begin
    Proc21_0987 := True;
    SCHLUSS.Proc13_2591(Region);
    asm
      mov word ptr Info, ax
      mov word ptr Info+2, dx
    end;
    with Info^ do
    begin
      if Proc21_0927(LDE, L22, 0) then Exit;
      if Proc21_0927(LE2 + Random(50), L22 * 3 div 5, 1) then Exit;
      if Proc21_0927(LE6 + Random(50), L22 * 3 div 5, 2) then Exit;
      if Proc21_0927(LEA + Random(50), L22 * 3 div 5, 3) then Exit;
      if Proc21_0927(B3 + Random(20), 51, 4) then Exit;
      if Proc21_0927(LDA + Random(40), L22 * 3 div 5, 4) then Exit;
      if Proc21_0927(LD6 + Random(40), L22 * 3 div 5, 5) then Exit;
      if Proc21_0927(L7A + Random(40), L22 * 3 div 5, 6) then Exit;
      if Proc21_0927(LD2 + Random(40), L22 * 3 div 5, 7) then Exit;
      if not Proc21_0927(LA6 + Random(40), L22 * 3 div 5, 9) then
        if not Proc21_0927(L4E + Random(40), L22 * 3 div 5, 8) then
          PByte21(G70CE)^[Actor] := 10;
    end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150cb6 }
function Proc21_0CB6(Value: Byte; RowOrigin, ColOrigin: Integer; RowSpan, ColSpan: Byte): Boolean;
var
  I, J: Integer;
  Ok: Boolean;
begin
  Proc21_0CB6 := False;
  Ok := True;
  I := RowOrigin - 1;
  while (RowSpan + RowOrigin >= I) and Ok do
  begin
    Ok := False;
    J := ColOrigin - 3;
    while (ColSpan + ColOrigin - 1 + 3 >= J) and not Ok do
    begin
      if Proc6_1F93(I, J) and (MapTileA^[I, J] >= 10) and (MapTileA^[I, J] <= 58) and (G5514^[I, J] = Value) then
        Ok := True;
      Inc(J);
    end;
    Inc(I);
  end;
  if Ok then
    Proc21_0CB6 := True
  else
  begin
    Ok := True;
    J := ColOrigin - 1;
    while (ColSpan + ColOrigin >= J) and Ok do
    begin
      Ok := False;
      I := RowOrigin - 3;
      while (RowSpan + RowOrigin - 1 + 3 >= I) and not Ok do
      begin
        if Proc6_1F93(I, J) and (MapTileA^[I, J] >= 10) and (MapTileA^[I, J] <= 58) and (G5514^[I, J] = Value) then
          Ok := True;
        Inc(I);
      end;
      Inc(J);
    end;
    if Ok then
      Proc21_0CB6 := True;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150e30 }
function Proc21_0E30(Actor: Byte; var Coord: TFit21): Boolean;
var
  Found: Boolean;
  Attempts, Region: Word;
  X, Y: Integer;
begin
  Found := False;
  Attempts := 0;
  X := Coord.Lo;
  Y := Coord.Hi;
  Region := Proc6_1E62(X, Y);
  while not Found and (Attempts < 100) do
  begin
    X := Proc6_0F53(250, Proc6_0F19(0, Random(5) + (X - 1 - 1)));
    Y := Proc6_0F53(250, Proc6_0F19(0, Random(5) + (Y - 1 - 1)));
    if LongInt(SmallInt(Proc6_1E62(X, Y))) = LongInt(Region) then
    begin
      if PByte21(G70D2)^[Actor] <> 0 then
      begin
        Found := True;
        Coord.Lo := X;
        Coord.Hi := Y;
      end
      else if (MapTileA^[X, Y] >= 10) and (MapTileA^[X, Y] <= 58) then
      begin
        Found := True;
        Coord.Lo := X;
        Coord.Hi := Y;
      end;
    end;
    Inc(Attempts);
  end;
  Proc21_0E30 := Found;
end;
{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151309 }
function Proc21_1309(Actor: Byte; var Coord: TFit21): Boolean;
type
  TShape21 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TShapes21 = array[0..255] of TShape21;
  PShapes21 = ^TShapes21;
var
  TileId: Word;
  Kind: Byte;
  Attempts: Word;
  Found: Boolean;
  X0, Y0, X, Y: Integer;

{ ADDRESS: MAIN 0x00151269 }
function Proc21_1269(X, Y: Integer): Boolean;

{ ADDRESS: MAIN 0x00150f67 }
function Proc21_0F67: Boolean;
var
  I, J: Integer;
begin
  Proc21_0F67 := True;
  for I := X to PShapes21(Sel10Board)^[Kind].Width + X - 1 do
    for J := Y to PShapes21(Sel10Board)^[Kind].Height + Y - 1 do
      if not Proc6_1F93(I, J) then
        Proc21_0F67 := False
      else if not (MapTileMid^[I, J] in Set1358) then
        Proc21_0F67 := False
      else if MapTileA^[I, J] >= 10 then
        Proc21_0F67 := False
      else if (Kind >= $58) and (Kind <= $6B) then
      begin
        if Proc6_1FDB(I, J) <> 1 then
          Proc21_0F67 := False
        else if Proc6_1FDB(I, J) < 1 then
          Proc21_0F67 := False;
      end;
end;

{ ADDRESS: MAIN 0x001511f7 }
function Proc21_11F7: Boolean;
type
  TRule21 = packed record
    Pad0: array[0..9] of Byte;
    Tag: Integer;
    PadC: array[0..7] of Byte;
  end;
  TRules21 = array[0..255] of TRule21;
  PRules21 = ^TRules21;

{ ADDRESS: MAIN 0x00151098 }
function Proc21_1098: Boolean;
var
  I, J: Integer;
  Found: Boolean;
begin
  Proc21_1098 := False;
  Found := False;
  I := X - 1 - 1;
  while (PShapes21(Sel10Board)^[Kind].Width + X - 1 + 2 >= I) and not Found do
  begin
    J := Y - 1 - 1;
    while (PShapes21(Sel10Board)^[Kind].Height + Y - 1 + 2 >= J) and not Found do
    begin
      if Proc6_1F93(I, J) and not (MapTileMid^[I, J] in Set1358) and
        (G5514^[I, J] = Actor) and
        ((PRules21(G7372)^[MapTileMid^[I, J]].Tag = 0) or
         (PRules21(G7372)^[MapTileMid^[I, J]].Tag = 1)) then
      begin
        Proc21_1098 := True;
        Found := True;
      end;
      Inc(J);
    end;
    Inc(I);
  end;
end;

begin
  Proc21_11F7 := True;
  case PByte21(G70CE)^[Actor] of
    10:
      if Proc6_180D(X, Y) < 180 then
        Proc21_11F7 := False;
  end;
  case PRules21(G7372)^[Kind].Tag of
    11, 9:
      begin
        if Proc21_1098 then
          Proc21_11F7 := False;
      end;
  end;
end;


begin
  Proc21_1269 := False;
  if LongInt(SmallInt(Proc6_1E62(X, Y))) = LongInt(TileId) then
  begin
    if Proc21_0F67 then
    begin
      if PByte21(G70D2)^[Actor] <> 0 then
        Proc21_1269 := True
      else if Proc21_0CB6(Actor, X, Y,
        Byte(PShapes21(Sel10Board)^[Kind].Width),
        Byte(PShapes21(Sel10Board)^[Kind].Height)) then
      begin
        if Proc21_11F7 then
          Proc21_1269 := True;
      end;
    end;
  end;
end;

begin
  Kind := PByte21(G70DA)^[Actor];
  Attempts := 0;
  Found := False;
  X0 := Coord.Lo;
  Y0 := Coord.Hi;
  TileId := Proc6_1E62(X0, Y0);
  if TileId <> 0 then
    while not Found and (Attempts <= 50) do
    begin
      X := Random(17) + (X0 - 8 - PShapes21(Sel10Board)^[Kind].Width + 1);
      Y := Random(17) + (Y0 - 8 - PShapes21(Sel10Board)^[Kind].Height + 1);
      if Proc21_1269(X, Y) then
      begin
        Found := True;
        Coord.Lo := X;
        Coord.Hi := Y;
      end;
      Inc(Attempts);
    end;
  Proc21_1309 := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001513f6 }
function Proc21_13F6(A0: Byte): Boolean;
type
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
var
  Coord: TFit21;
  Found: Boolean;
begin
  { shortcut: unchecked one-row view until the coordinate table allocation extent is established. }
  Coord := PPCoords21(@MAP.Pad7080[$22])^^[A0];
  Found := Proc21_0E30(A0, Coord);
  if Found then
    PPCoords21(@MAP.Pad7080[$26])^^[A0] := Coord;
  Proc21_13F6 := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151454 }
function Proc21_1454(A0: Byte): Boolean;
type
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
var
  Coord: TFit21;
  Found: Boolean;
begin
  { shortcut: unchecked one-row view until the coordinate table allocation extent is established. }
  Coord := PPCoords21(@MAP.Pad7080[$26])^^[A0];
  Found := Proc21_1309(A0, Coord);
  if Found then
    PPCoords21(@MAP.Pad7080[$22])^^[A0] := Coord;
  Proc21_1454 := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001514b2 }
procedure Proc21_14B2(Kind: Byte; Coord: TFit21; Actor: Byte);
type
  TShape21 = packed record
    Pad: array[0..5] of Byte;
    Width, Height: Integer;
    Tail: array[0..5] of Byte;
  end;
  TShapes21 = array[0..255] of TShape21;
  PShapes21 = ^TShapes21;
  TQueues21 = array[2..2] of GFX.TThree6Ptr;
  PQueues21 = ^TQueues21;
  PPQueues21 = ^PQueues21;
  TTileSets21 = packed record
    Pad: array[0..$3F] of Byte;
    Occupied: DataVal.TByteSet;
  end;
var
  MaxY, MaxX, J, I: Integer;
  TileSets: TTileSets21 absolute DataVal.PadData1200_00CA;
begin
  GFX.Proc6_0E15(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]);
  MaxX := PShapes21(Sel10Board)^[Kind].Width + Coord.Lo - 1;
  MaxY := PShapes21(Sel10Board)^[Kind].Height + Coord.Hi - 1;
  for I := Coord.Lo - 2 to MaxX + 2 do
    for J := Coord.Hi - 2 to MaxY + 2 do
      if (MapTileMid^[I, J] in DataVal.Set1358) and
        (MapTileC^[I, J] in TileSets.Occupied) and (GFX.Proc6_208D(I, J) > 0) then
      begin
        GFX.Proc6_0CAF(GFX.PThree6(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]), J, I, 0);
        GFX.Proc6_0CAF(GFX.PThree6(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]), J, I, 1);
        GFX.Proc6_0CAF(GFX.PThree6(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]), J, I, 2);
        GFX.Proc6_0CAF(GFX.PThree6(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]), J, I, 3);
      end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015163b }
function Proc21_163B(Actor: Byte): Word;
type
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
var
  Cost: LongInt;
  Code: Word;
begin
  Code := GFX.Proc6_04E3(PPCoords21(@MAP.Pad7080[$22])^^[Actor].Lo,
    PPCoords21(@MAP.Pad7080[$22])^^[Actor].Hi, PByte21(G70DA)^[Actor], Actor, Cost);
  if Code = 14 then
    Code := 0;
  if Code = 0 then
  begin
    { Preserve the native byte arguments of the shared seven-Word declaration. }
    asm
      mov al, Actor
      xor ah, ah
      shl ax, 2
      les di, dword ptr MAP.Pad7080[$22]
      add di, ax
      push word ptr es:[di-6]
      push word ptr es:[di-8]
      mov al, Actor
      xor ah, ah
      les di, G70DA
      add di, ax
      mov al, byte ptr es:[di-2]
      push ax
      mov al, Actor
      push ax
      mov al, Actor
      xor ah, ah
      les di, G70CE
      add di, ax
      mov al, byte ptr es:[di-2]
      push ax
      push word ptr Cost+2
      push word ptr Cost
      call SEG15.Proc15_1D21
    end;
    if (PByte21(G70D6)^[Actor] <> 0) and (PByte21(G70CE)^[Actor] = 0) then
      Proc21_14B2(PByte21(G70DA)^[Actor],
        PPCoords21(@MAP.Pad7080[$22])^^[Actor], Actor);
  end;
  Proc21_163B := Code;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015173b }
function Proc21_173B(Actor: Byte): Boolean;
type
  TFixed21 = packed record
    Pad0: array[0..1] of Byte;
    W0, W1, W2: array[1..8] of Word;
    B0, B1: array[1..8] of Byte;
  end;
  TCoords21 = array[2..8] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
  TShape21 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    Tail: array[0..5] of Byte;
  end;
  TShapes21 = array[0..255] of TShape21;
  PShapes21 = ^TShapes21;
  TRule21 = packed record
    Pad0: array[0..$D] of Byte;
    LevelMode: Word;
    Tail: array[0..3] of Byte;
  end;
  TRules21 = array[0..255] of TRule21;
  PRules21 = ^TRules21;
var
  Cost: LongInt;
  Coord: TFit21;
  Kind, Low, High, Level: Byte;
  I, J: Integer;
  Done: Boolean;
  Spare: Byte;
  Code: Word;
  RowCount, ColCount, Cols, Rows: Integer;
  Fixed: TFixed21 absolute MAP.G7060;
begin
  if Fixed.W2[Actor] = 0 then
  begin
    Coord := PPCoords21(@MAP.Pad7080[$22])^^[Actor];
    Kind := PByte21(G70DA)^[Actor];
    Low := DataVal.Pair00A2[0];
    High := 0;
    for I := Coord.Lo - 1 to PShapes21(Sel10Board)^[Kind].Width + Coord.Lo - 1 do
      for J := Coord.Hi - 1 to PShapes21(Sel10Board)^[Kind].Height + Coord.Hi - 1 do
      begin
        Low := GFX.Proc6_0F53(Low, Map0^[I, J]);
        High := GFX.Proc6_0F19(High, Map0^[I, J]);
      end;
    Level := (High + Low) div 2;
    if (Level > 0) and (Level < 10) and
      (((PRules21(G7372)^[Kind].LevelMode = 0) and (Level <= 2)) or
       ((PRules21(G7372)^[Kind].LevelMode = 1) and (Level >= 3)) or
       (PRules21(G7372)^[Kind].LevelMode = 2)) then
    begin
      Fixed.B0[Actor] := Level;
      Fixed.W2[Actor] := 1;
      Proc21_173B := False;
    end
    else
    begin
      Fixed.W2[Actor] := 0;
      Proc21_173B := True;
    end;
  end
  else if Fixed.W2[Actor] = 1 then
  begin
    Cost := 0;
    Coord := PPCoords21(@MAP.Pad7080[$22])^^[Actor];
    Kind := PByte21(G70DA)^[Actor];
    Done := False;
    Code := 0;
    ColCount := 1;
    Cols := PShapes21(Sel10Board)^[Kind].Width + 1;
    I := Random(Cols);
    while (ColCount <= Cols) and (not Done) do
    begin
      RowCount := 1;
      Rows := PShapes21(Sel10Board)^[Kind].Height + 1;
      J := Random(Rows);
      while (RowCount <= Rows) and (not Done) do
      begin
        if (G5514^[I + Coord.Lo - 1, J + Coord.Hi - 1] <> 0) and
          (G5514^[I + Coord.Lo - 1, J + Coord.Hi - 1] <> Actor) then
        begin
          Fixed.B1[Actor] := G5514^[I + Coord.Lo - 1, J + Coord.Hi - 1];
          Done := True;
          Code := 1;
        end
        else if Map0^[I + Coord.Lo - 1, J + Coord.Hi - 1] <>
          GFX.Proc6_0F53(10, Fixed.B0[Actor]) then
        begin
          Code := MAP.Proc22_2C83(I + Coord.Lo - 1, J + Coord.Hi - 1,
            GFX.Proc6_0F53(10, Fixed.B0[Actor]), Actor, @Cost);
          Done := True;
        end;
        Inc(RowCount);
        J := (J + 17) mod Rows;
      end;
      Inc(ColCount);
      I := (I + 17) mod Cols;
    end;
    if (not Done) or (Code <> 0) then
    begin
      Proc21_173B := True;
      Fixed.W2[Actor] := 0;
    end
    else Proc21_173B := False;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151b0a }
function Proc21_1B0A(Actor: Byte): Boolean;
type
  TCoords21 = array[2..8] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
  TQueues21 = array[2..8] of GFX.TThree6;
  PQueues21 = ^TQueues21;
  PPQueues21 = ^PQueues21;
  PPointer21 = ^Pointer;
var
  Ok: Boolean;
  OldCoord, Trial, OutputCoord: TFit21;
  Dir: Byte;
begin
  OldCoord := PPCoords21(@MAP.Pad7080[$2A])^^[Actor];
  Dir := PByte21(PPointer21(@MAP.Pad7080[$2E])^)^[Actor];
  Trial := OldCoord;
  if not Proc21_0582(@Trial, 5, Dir) then
    Ok := False
  else
  begin
    { Preserve value pairs, output reference and Byte actor across the shared scalar declaration. }
    asm
      push OldCoord.Hi
      push OldCoord.Lo
      push Trial.Hi
      push Trial.Lo
      lea di, OutputCoord
      push ss
      push di
      mov al, Actor
      push ax
      call SEG15.Proc15_2396
      mov Ok, al
    end;
    if Ok then
    begin
      Trial.Lo := OutputCoord.Lo;
      Trial.Hi := OutputCoord.Hi;
      PPCoords21(@MAP.Pad7080[$22])^^[Actor] := Trial;
      if PByte21(G70D6)^[Actor] <> 0 then
      begin
        GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], OldCoord.Hi, OldCoord.Lo, (Integer(Dir) + 2) mod 4);
        asm
          mov al, Actor
          xor ah, ah
          imul ax, ax, $C
          les di, dword ptr MAP.Pad70E2[4]
          add di, ax
          add di, $FFE8
          push es
          push di
          push Trial.Hi
          push Trial.Lo
          mov al, Dir
          push ax
          call GFX.Proc6_0CAF
        end;
        if GFX.Proc6_1FDB(Trial.Lo, Trial.Hi) = GFX.Proc6_208D(Trial.Lo, Trial.Hi) then
        begin
          GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], Trial.Hi, Trial.Lo, (Integer(Dir) + 1) mod 4);
          GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], Trial.Hi, Trial.Lo, (Integer(Dir) + 3) mod 4);
        end;
        if GFX.Proc6_1FDB(OldCoord.Lo, OldCoord.Hi) = GFX.Proc6_208D(OldCoord.Lo, OldCoord.Hi) then
        begin
          GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], OldCoord.Hi, OldCoord.Lo, (Integer(Dir) + 1) mod 4);
          GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], OldCoord.Hi, OldCoord.Lo, (Integer(Dir) + 3) mod 4);
        end;
      end
      else
      begin
        asm
          mov al, Actor
          xor ah, ah
          imul ax, ax, $C
          les di, dword ptr MAP.Pad70E2[4]
          add di, ax
          add di, $FFE8
          push es
          push di
          push Trial.Hi
          push Trial.Lo
          mov al, Dir
          push ax
          call GFX.Proc6_0CAF
        end;
        if ((GFX.Proc6_0FB2(Trial.Lo, OldCoord.Lo) >= 2) or
          (GFX.Proc6_0FB2(Trial.Hi, OldCoord.Hi) >= 2)) and
          (GFX.Proc6_1FDB(Trial.Lo, Trial.Hi) = GFX.Proc6_208D(Trial.Lo, Trial.Hi)) then
        begin
          GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], Trial.Hi, Trial.Lo, (Integer(Dir) + 1) mod 4);
          GFX.Proc6_0CAF(@PPQueues21(@MAP.Pad70E2[4])^^[Actor], Trial.Hi, Trial.Lo, (Integer(Dir) + 3) mod 4);
        end;
      end;
    end;
  end;
  Proc21_1B0A := Ok;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151ded }
function Proc21_1DED(Actor: Byte): Boolean;
type
  TQueues21 = array[2..2] of GFX.TThree6Ptr;
  PQueues21 = ^TQueues21;
  PPQueues21 = ^PQueues21;
var
  Count, Choice: Byte;
begin
  if PByte21(G70D6)^[Actor] <> 0 then
  begin
    Count := GFX.Proc6_0DCB(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]);
    if Count > 0 then
    begin
      Choice := Random(Count) + 1;
      { The shared scalar declarations omit the read helper's AL result. }
      asm
        mov al, Actor
        xor ah, ah
        imul ax, ax, $C
        les di, dword ptr MAP.Pad70E2[0]
        add di, ax
        add di, $FFE8
        push es
        push di
        mov al, Choice
        push ax
        mov al, Actor
        xor ah, ah
        shl ax, 2
        les di, dword ptr MAP.Pad7080[$2A]
        add di, ax
        add di, $FFF8
        push es
        push di
        call GFX.Proc6_0D20
        mov dl, al
        mov al, Actor
        xor ah, ah
        les di, dword ptr MAP.Pad7080[$2E]
        add di, ax
        mov byte ptr es:[di-2], dl
        mov al, Actor
        xor ah, ah
        imul ax, ax, $C
        les di, dword ptr MAP.Pad70E2[0]
        add di, ax
        add di, $FFE8
        push es
        push di
        mov al, Choice
        push ax
        call GFX.Proc6_0D71
      end;
      Proc21_1DED := True;
    end
    else
      Proc21_1DED := False;
  end
  else
  begin
    Count := GFX.Proc6_0DCB(@PPQueues21(@MAP.Pad70E2[4])^^[Actor]);
    if Count > 0 then
    begin
      Choice := Random(Count) + 1;
      { The shared scalar declarations omit the read helper's AL result. }
      asm
        mov al, Actor
        xor ah, ah
        imul ax, ax, $C
        les di, dword ptr MAP.Pad70E2[4]
        add di, ax
        add di, $FFE8
        push es
        push di
        mov al, Choice
        push ax
        mov al, Actor
        xor ah, ah
        shl ax, 2
        les di, dword ptr MAP.Pad7080[$2A]
        add di, ax
        add di, $FFF8
        push es
        push di
        call GFX.Proc6_0D20
        mov dl, al
        mov al, Actor
        xor ah, ah
        les di, dword ptr MAP.Pad7080[$2E]
        add di, ax
        mov byte ptr es:[di-2], dl
        mov al, Actor
        xor ah, ah
        imul ax, ax, $C
        les di, dword ptr MAP.Pad70E2[4]
        add di, ax
        add di, $FFE8
        push es
        push di
        mov al, Choice
        push ax
        call GFX.Proc6_0D71
      end;
      Proc21_1DED := True;
    end
    else
      Proc21_1DED := False;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151f44 }
function Proc21_1F44(Actor: Byte): Boolean;
type
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
  PPByte21 = ^PByte21;
var
  Found, Empty: Boolean;
  Attempts: LongInt;
  Coord: TFit21;
  Direction, Code: Byte;
begin
  Found := False;
  Empty := False;
  Attempts := 1;
  while (Attempts <= 10) and not Found and not Empty do
  begin
    if Proc21_1DED(Actor) then
    begin
      Coord := PPCoords21(@MAP.Pad7080[$2A])^^[Actor];
      Direction := PPByte21(@MAP.Pad7080[$2E])^^[Actor];
      if PByte21(G70D6)^[Actor] <> 0 then
        MAP.Proc22_53FE(Coord.Hi, Coord.Lo, Direction, Actor);
      if Proc21_0582(@Coord, 1, Direction) then
      begin
        Code := Proc21_064B(Coord.Hi, Coord.Lo);
        if Code = 0 then
          Found := True
        else if Code <> 5 then
          Inc(Attempts)
        else if MAP.Proc22_53FE(Coord.Hi, Coord.Lo, Direction, Actor) <> 0 then
          Found := True
        else
          Inc(Attempts);
      end
      else
        Inc(Attempts);
    end
    else
      Empty := True;
  end;
  Proc21_1F44 := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152060 }
function Proc21_2060(Actor: Byte): Boolean;
var
  Ok: Boolean;
begin
  Ok := Proc21_1F44(Actor);
  Proc21_2060 := Ok;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015207b }
function Proc21_207B(Actor: Byte): Boolean;
type
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
  PLookup21 = ^TLookup21;
  { Read-only minimum layout from the getter's key and next pointer. }
  TLookup21 = packed record
    Key: Integer;
    Pad2: array[0..$34F] of Byte;
    W352: Word;
    Pad354: array[0..11] of Byte;
    Next: Pointer;
  end;
var
  Coord: TFit21;
  Attempts: Word;
  Info: PLookup21;
  Region: Word;
begin
  Coord := PPCoords21(@MAP.Pad7080[$22])^^[Actor];
  Attempts := 0;
  Region := GFX.Proc6_1E62(Coord.Lo, Coord.Hi);
  SCHLUSS.Proc13_2591(Region);
  { Capture the native AX:DX pointer until the shared getter declaration returns it. }
  asm
    mov word ptr Info, ax
    mov word ptr Info+2, dx
  end;
  while ((Region = 0) or (Info^.W352 < 200)) and (Attempts < 100) do
  begin
    Inc(Attempts);
    case Random(4) of
      0: Coord.Lo := GFX.Proc6_0F53(250, Coord.Lo + Random(20));
      1: Coord.Lo := GFX.Proc6_0F19(0, Coord.Lo - Random(20));
      2: Coord.Hi := GFX.Proc6_0F53(250, Coord.Hi + Random(20));
      3: Coord.Hi := GFX.Proc6_0F19(0, Coord.Hi - Random(20));
    end;
    Region := GFX.Proc6_1E62(Coord.Lo, Coord.Hi);
    SCHLUSS.Proc13_2591(Region);
    asm
      mov word ptr Info, ax
      mov word ptr Info+2, dx
    end;
  end;
  if Attempts >= 100 then
    Proc21_207B := False
  else
  begin
    Proc21_207B := True;
    PPCoords21(@MAP.Pad7080[$22])^^[Actor] := Coord;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001521de }
function Proc21_21DE(Actor: Byte): Boolean;
type
  TCoords21 = array[2..2] of TFit21;
  PCoords21 = ^TCoords21;
  PPCoords21 = ^PCoords21;
  PLookup21 = ^TLookup21;
  { Read-only minimum layout from the getter's key and next pointer. }
  TLookup21 = packed record
    Key: Integer;
    Pad2: array[0..$34F] of Byte;
    W352: Word;
    Pad354: array[0..11] of Byte;
    Next: Pointer;
  end;
var
  Coord: TFit21;
  Region: Word;
  Attempts: Word;
  Info: PLookup21;
begin
  Coord := PPCoords21(@MAP.Pad7080[$22])^^[Actor];
  Region := GFX.Proc6_1E62(Coord.Lo, Coord.Hi);
  SCHLUSS.Proc13_2591(Region);
  asm
    mov word ptr Info, ax
    mov word ptr Info+2, dx
  end;
  Attempts := 0;
  while ((GFX.Proc6_1E62(Coord.Lo, Coord.Hi) = 0) or
    (Region = SmallInt(GFX.Proc6_1E62(Coord.Lo, Coord.Hi))) or
    (Info^.W352 < 200)) and (Attempts < 50) do
  begin
    Inc(Attempts);
    case Random(4) of
      0: Coord.Lo := GFX.Proc6_0F53(250, Coord.Lo + Random(15));
      1: Coord.Lo := GFX.Proc6_0F19(0, Coord.Lo - Random(15));
      2: Coord.Hi := GFX.Proc6_0F53(250, Coord.Hi + Random(15));
      3: Coord.Hi := GFX.Proc6_0F19(0, Coord.Hi - Random(15));
    end;
  end;
  if Attempts >= 50 then
    Proc21_21DE := False
  else
  begin
    Proc21_21DE := True;
    PPCoords21(@MAP.Pad7080[$22])^^[Actor] := Coord;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152463 }
procedure Proc21_2463(A0: Byte);
const
  M11 = 'WLBNichtstun';
  M9 = 'WLBStartInselsuchen';
  M8 = 'WLBInselwechseln';
  M0 = 'WLBGebaeudeartauswaehlen';
  M1 = 'WLBGebaedewaehlen';
  M2 = 'WLBGebaeudeBauPunktsuchen';
  M3 = 'WLBGebaeudeBauPunktsuchen2';
  M4 = 'WLBGebaeudebauen';
  M5 = 'WLBBauplatzebenmachen';
  M6 = 'WLBBauplatzhoeheausgleichen';
  M7 = 'WLBStrassebauen';
  M10 = 'WLBStrassenBauPunktsuchen';
var
  N: Integer;
begin
  if PGuard21(G6F24)^[A0] <> 0 then Exit;
  case PByte21(G70C6)^[A0] of
    11:
      G70F2 := M11;
    9:
      begin
        G70F2 := M9;
        if Proc21_207B(A0) then
        begin
          PByte21(G70C6)^[A0] := 1;
          PByte21(G70CE)^[A0] := 0;
          PByte21(G70D2)^[A0] := 1;
          PByte21(G70D6)^[A0] := 1;
        end;
      end;
    8:
      begin
        G70F2 := M8;
        if Proc21_21DE(A0) then
        begin
          PCell12(G70DE)^[A0].B8 := 0;
          PByte21(G70C6)^[A0] := 1;
          PByte21(G70CE)^[A0] := 0;
          PByte21(G70D2)^[A0] := 1;
          PByte21(G70D6)^[A0] := 1;
        end
        else
        begin
          Inc(PCell12(G70DE)^[A0].B8);
          if PCell12(G70DE)^[A0].B8 >= $64 then
          begin
            PCell12(G70DE)^[A0].B8 := 0;
            PByte21(G70C6)^[A0] := 1;
            PByte21(G70CE)^[A0] := 0;
            PByte21(G70D2)^[A0] := 1;
            PByte21(G70D6)^[A0] := 1;
          end;
        end;
      end;
    0:
      begin
        G70F2 := M0;
        Proc21_0987(A0);
        PByte21(G70C6)^[A0] := 1;
      end;
    1:
      begin
        G70F2 := M1;
        if Proc21_078A(A0) then
        begin
          PByte21(G70C6)^[A0] := 2;
          PCell12(G70DE)^[A0].B2 := 0;
        end
        else
        begin
          PByte21(G70C6)^[A0] := 0;
          PByte21(G70CA)^[A0] := 4;
        end;
      end;
    2:
      begin
        G70F2 := M2;
        Inc(PCell12(G70DE)^[A0].B2);
        if PCell12(G70DE)^[A0].B2 >
          Proc6_0F53(8, PSel21(Sel10Board)^[PByte21(G70DA)^[A0] * 16].W10) * 4 then
        begin
          PByte21(G70C6)^[A0] := $a;
          if PByte21(G70CA)^[A0] <> 1 then
            PByte21(G70CA)^[A0] := 2;
        end
        else if Proc21_13F6(A0) then
          PByte21(G70C6)^[A0] := 3;
      end;
    3:
      begin
        G70F2 := M3;
        if Proc21_1454(A0) then
        begin
          PByte21(G70C6)^[A0] := 4;
          PCell12(G70DE)^[A0].B4 := 0;
        end
        else
          PByte21(G70C6)^[A0] := 2;
      end;
    4:
      begin
        G70F2 := M4;
        Inc(PCell12(G70DE)^[A0].B4);
        N := Proc21_163B(A0);
        if N = 0 then
        begin
          if PByte21(G70D2)^[A0] <> 0 then
          begin
            PByte21(G70CA)^[A0] := 2;
            PByte21(G70C6)^[A0] := $a;
            PByte21(G70D2)^[A0] := 0;
          end
          else
          begin
            PByte21(G70C6)^[A0] := 0;
            PByte21(G70CA)^[A0] := 2;
          end;
        end
        else if PCell12(G70DE)^[A0].B4 > 1 then
          PByte21(G70C6)^[A0] := 2
        else if N = $14 then
          PByte21(G70C6)^[A0] := 5
        else if N = $c then
          PByte21(G70C6)^[A0] := 6
        else
          PByte21(G70C6)^[A0] := 2;
      end;
    5:
      begin
        G70F2 := M5;
        if Proc21_173B(A0) then
          PByte21(G70C6)^[A0] := 4;
      end;
    6:
      begin
        G70F2 := M6;
        if Proc21_173B(A0) then
          PByte21(G70C6)^[A0] := 4;
      end;
    7:
      begin
        G70F2 := M7;
        if G634C = 0 then
        begin
          if Proc21_1B0A(A0) then
          begin
            if PByte21(G70CA)^[A0] <> 1 then
            begin
              PByte21(G70CA)^[A0] := 2;
              PByte21(G70C6)^[A0] := 0;
            end
            else
            begin
              PByte21(G70C6)^[A0] := 2;
              PCell12(G70DE)^[A0].B2 := 0;
            end;
            PCell12(G70DE)^[A0].B10 := 0;
            if PByte21(G70D6)^[A0] <> 0 then
              PByte21(G70D6)^[A0] := 0;
          end
          else
            PByte21(G70C6)^[A0] := $a;
        end;
      end;
    10:
      begin
        G70F2 := M10;
        Inc(PCell12(G70DE)^[A0].B10);
        if PCell12(G70DE)^[A0].B10 <= $14 then
        begin
          if Proc21_2060(A0) then
            PByte21(G70C6)^[A0] := 7;
        end
        else
        begin
          PCell12(G70DE)^[A0].B10 := 0;
          PByte21(G70C6)^[A0] := 8;
        end;
      end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152a60 }
procedure Proc21_2A60(A0: Byte);
type
  TValues21 = array[0..8] of LongInt;
  PValues21 = ^TValues21;
  TFlags21 = array[1..8] of Byte;
  TCharge21 = packed record
    Pad0: array[0..7] of Byte;
    case Byte of
      0: (Value: LongInt);
      1: (Words: TFit21);
  end;
var
  Charge: TCharge21 absolute MAP.Pad64C2;
  Flags: TFlags21 absolute MAP.G6F28;
begin
  while (Proc15_0191(A0) < 0) and (Flags[A0] = 0) do
    Proc15_05C6(Charge.Words.Hi, Charge.Words.Lo, A0);
  { shortcut: inline the pure native 15:057A getter until its shared declaration returns LongInt. }
  while (Proc15_0191(A0) > Charge.Value) and
    (PValues21(@MAP.Pad6F30[$1C])^[A0] >= Charge.Value) do
    Proc15_061B(Charge.Words.Hi, Charge.Words.Lo, A0);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152ade }
function Proc21_2ADE(var X: TFit21; Actor: Byte): Boolean;
type
  PFirst21 = ^TFirst21;
  TFirst21 = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    Coord: TFit21;
    Pad7: Byte;
    Next: PFirst21;
    PadC: array[0..3] of Byte;
    Weight: Integer;
    Value: LongInt;
  end;
  PSecond21 = ^TSecond21;
  TSecond21 = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    Coord: TFit21;
    Pad7: Byte;
    Next: PSecond21;
    PadC: array[0..8] of Byte;
    Percent: Byte;
    Value: LongInt;
  end;
  TCost21 = packed record
    Pad0: array[0..3] of Byte;
    Limit: LongInt;
    Pad8: array[0..7] of Byte;
  end;
  TCosts21 = array[0..255] of TCost21;
  PCosts21 = ^TCosts21;
  TRule21 = packed record
    Pad0: array[0..5] of Byte;
    Capacity: Integer;
    Pad8: array[0..3] of Byte;
    Mode: Word;
    PadE: array[0..5] of Byte;
  end;
  TRules21 = array[0..255] of TRule21;
  PRules21 = ^TRules21;
  PPFirst21 = ^PFirst21;
  PPSecond21 = ^PSecond21;
var
  Best: Integer;
  First: PFirst21;
  Second: PSecond21;
begin
  Best := 100;
  First := PPFirst21(@MAP.W6F10)^;
  while First <> nil do
  begin
    with First^ do
      if G5514^[Coord.Lo, Coord.Hi] = Actor then
        if PCosts21(G736E)^[Kind].Limit > Weight * Value then
          if Weight * 100 div PRules21(G7372)^[Kind].Capacity < Best then
          begin
            X := Coord;
            Best := Weight * 100 div PRules21(G7372)^[Kind].Capacity;
          end;
    First := First^.Next;
  end;
  Second := PPSecond21(@MAP.W6F14)^;
  while Second <> nil do
  begin
    with Second^ do
      if G5514^[Coord.Lo, Coord.Hi] = Actor then
        if PCosts21(G736E)^[Kind].Limit > Percent * Value div 100 then
          if Percent < Best then
            if PRules21(G7372)^[Kind].Mode <> 1 then
            begin
              X := Coord;
              Best := Percent;
            end;
    Second := Second^.Next;
  end;
  Proc21_2ADE := Best < 100;
end;
{$F+}

{ ADDRESS: MAIN 0x00152cc1 }
procedure Proc21_2CC1(A0, A1: Byte);
begin
  PByte21(G70CA)^[A1] := 1;
  PByte21(G70DA)^[A1] := A0;
  PByte21(G70C6)^[A1] := 2;
end;

{$F-}
{ ADDRESS: MAIN 0x00152d5a }
procedure Proc21_2D5A(A0: Byte);
const
  Msg2 = 'WLTNaechstenSchrittubelegen';
  Msg5 = 'WLTNaechstenSchritte';
  Msg4 = 'WLTNAbwarten';
  Msg3 = 'WLTNGebaudeverkauf';
var
  Spot: TCoord6;
  Hold: LongInt;
  V: TVar21;
  Tile: Byte;
begin
  if PGuard21(G6F24)^[A0] <> 0 then Exit;
  case PByte21(G70CA)^[A0] of
    0:
      Proc21_2463(A0);
    1:
      Proc21_2463(A0);
    2:
      begin
        G70F2 := Msg2;
        Proc21_2A60(A0);
        if (G6F28[A0 - 1] <> 0) and (Proc15_0191(A0) < 0) then
        begin
          if Random(100) < 1 then
            PByte21(G70CA)^[A0] := 5
          else
            PByte21(G70CA)^[A0] := 4;
        end
        else if Random(1000) < 1 then
          PByte21(G70CA)^[A0] := 5
        else
          PByte21(G70CA)^[A0] := 0;
      end;
    5:
      begin
        G70F2 := Msg5;
        Inc(G7070[A0]);
        if G7070[A0] > 1 then
        begin
          G7070[A0] := 0;
          if Proc21_2ADE(V.W, A0) then
          begin
            if Random(100) < 20 then
            begin
              Proc6_154C(V.W.Hi, V.W.Lo, Spot);
              Tile := MapTileMid^[Spot.X, Spot.Y];
              if Tile <> $FF then
              begin
                if PRec736E(G736E)^[Tile].A <= 10 then
                  Proc2_3006(9, A0, 0, PRec736E(G736E)^[Tile].C * 2, 0, Spot.Y, Spot.X)
                else
                  Proc2_3006(9, A0, 0, PRec736E(G736E)^[Tile].A div 4, 0, Spot.Y, Spot.X);
              end;
            end
            else
            begin
              Proc17_6975(V.W.Hi, V.W.Lo);
              Proc15_280B(V.Ptr, A0);
              Proc17_6C5A(V.W.Hi, V.W.Lo);
            end;
            PByte21(G70CA)^[A0] := 2;
          end
          else
            PByte21(G70CA)^[A0] := 4;
        end;
      end;
    4:
      begin
        G70F2 := Msg4;
        Inc(G7060[A0]);
        if G7060[A0] > 10 then
        begin
          G7060[A0] := 0;
          PByte21(G70CA)^[A0] := 2;
        end;
      end;
    3:
      G70F2 := Msg3;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x0015302e }
procedure Proc21_302E;
type
  PLong21 = ^LongInt;
var
  B: Word;
  LowB: Byte absolute B;
begin
  G70F2 := 'Gar nix';
  LowB := 0;
  Inc(PLong21(@MAP.Pad7080[$42])^);
  if DataVal.Data1400[$78] > 0 then
    Proc21_2D5A(PLong21(@MAP.Pad7080[$42])^ mod DataVal.Data1400[$78] + 2);
end;

{ ADDRESS: MAIN 0x00153080 }
procedure Proc21_3080(var F: File);
{$I-}
type
  PPointer21 = ^Pointer;
  TSaveFixed21 = packed record
    Pad0: array[0..1] of Byte;
    A, B, C: array[0..15] of Byte;
    D, E: array[0..7] of Byte;
  end;
var
  Actor: Byte;
  Fixed: TSaveFixed21 absolute MAP.G7060;
begin
  BlockWrite(F, Fixed.A, 16);
  BlockWrite(F, Fixed.B, 16);
  BlockWrite(F, Fixed.C, 16);
  BlockWrite(F, Fixed.D, 8);
  BlockWrite(F, Fixed.E, 8);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$22])^^, 28);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$26])^^, 28);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$2A])^^, 28);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$2E])^^, 7);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$32])^^, 14);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$36])^^, 14);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$3A])^^, 14);
  BlockWrite(F, PPointer21(@MAP.Pad7080[$3E])^^, 14);
  BlockWrite(F, MAP.Pad7080[$42], 4);
  BlockWrite(F, G70C6^, 7);
  BlockWrite(F, G70CA^, 7);
  BlockWrite(F, G70CE^, 7);
  BlockWrite(F, G70D2^, 7);
  BlockWrite(F, G70D6^, 7);
  BlockWrite(F, G70DA^, 7);
  BlockWrite(F, G70DE^, 84);
  for Actor := 2 to DataVal.Data1400[$79] do
  begin
    { Preserve file/record far arguments while the shared declaration uses Words. }
    asm
      les di, dword ptr F
      push es
      push di
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[0]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0E6F
      les di, dword ptr F
      push es
      push di
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[4]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0E6F
    end;
  end;
  BlockWrite(F, PPointer21(@MAP.Pad70E2[8])^^, 533);
  BlockWrite(F, G70EE^, 91);
  BlockWrite(F, G70F2, 256);
end;
{$I+}

{ ADDRESS: MAIN 0x001532ec }
procedure Proc21_32EC(var F: File);
{$I-}
type
  PPointer21 = ^Pointer;
  TSaveFixed21 = packed record
    Pad0: array[0..1] of Byte;
    A, B, C: array[0..15] of Byte;
    D, E: array[0..7] of Byte;
  end;
var
  Actor: Byte;
  Fixed: TSaveFixed21 absolute MAP.G7060;
begin
  BlockRead(F, Fixed.A, 16);
  BlockRead(F, Fixed.B, 16);
  BlockRead(F, Fixed.C, 16);
  BlockRead(F, Fixed.D, 8);
  BlockRead(F, Fixed.E, 8);
  BlockRead(F, PPointer21(@MAP.Pad7080[$22])^^, 28);
  BlockRead(F, PPointer21(@MAP.Pad7080[$26])^^, 28);
  BlockRead(F, PPointer21(@MAP.Pad7080[$2A])^^, 28);
  BlockRead(F, PPointer21(@MAP.Pad7080[$2E])^^, 7);
  BlockRead(F, PPointer21(@MAP.Pad7080[$32])^^, 14);
  BlockRead(F, PPointer21(@MAP.Pad7080[$36])^^, 14);
  BlockRead(F, PPointer21(@MAP.Pad7080[$3A])^^, 14);
  BlockRead(F, PPointer21(@MAP.Pad7080[$3E])^^, 14);
  BlockRead(F, MAP.Pad7080[$42], 4);
  BlockRead(F, G70C6^, 7);
  BlockRead(F, G70CA^, 7);
  BlockRead(F, G70CE^, 7);
  BlockRead(F, G70D2^, 7);
  BlockRead(F, G70D6^, 7);
  BlockRead(F, G70DA^, 7);
  BlockRead(F, G70DE^, 84);
  for Actor := 2 to DataVal.Data1400[$79] do
  begin
    { Preserve file/record far arguments while the shared declaration uses Words. }
    asm
      les di, dword ptr F
      push es
      push di
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[0]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0EAB
      les di, dword ptr F
      push es
      push di
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[4]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0EAB
    end;
  end;
  BlockRead(F, PPointer21(@MAP.Pad70E2[8])^^, 533);
  BlockRead(F, G70EE^, 91);
  BlockRead(F, G70F2, 256);
end;
{$I+}

{ ADDRESS: MAIN 0x00153558 }
procedure Proc21_3558;
type
  TFixed21 = packed record
    Pad0: array[0..1] of Byte;
    W0, W1, W2: array[1..8] of Word;
    B0, B1: array[1..8] of Byte;
  end;
  TActorWords21 = array[2..8] of Word;
  PActorWords21 = ^TActorWords21;
  PPActorWords21 = ^PActorWords21;
  TActorCoords21 = array[2..8] of TFit21;
  PActorCoords21 = ^TActorCoords21;
  PPActorCoords21 = ^PActorCoords21;
  TActorBytes21 = array[2..8] of Byte;
  PActorBytes21 = ^TActorBytes21;
  PPActorBytes21 = ^PActorBytes21;
  TActorValues21 = array[2..8, 0..12] of LongInt;
  PActorValues21 = ^TActorValues21;
  PPActorValues21 = ^PActorValues21;
  TQueues21 = array[2..8] of GFX.TThree6Ptr;
  PQueues21 = ^TQueues21;
  PPQueues21 = ^PQueues21;
  TActorCells21 = array[2..8, 0..11] of Byte;
  PActorCells21 = ^TActorCells21;
  PLong21 = ^LongInt;
var
  Actor: Byte;
  I, J: ShortInt;
  Fixed: TFixed21 absolute MAP.G7060;
begin
  for Actor := 2 to DataVal.Data1400[$79] do
  begin
    Fixed.W0[Actor] := 0;
    Fixed.W1[Actor] := 0;
    Fixed.W2[Actor] := 0;
    Fixed.B0[Actor] := 0;
    Fixed.B1[Actor] := 0;
    PPActorCoords21(@MAP.Pad7080[$22])^^[Actor].Lo := Random(200) + 25;
    PPActorCoords21(@MAP.Pad7080[$22])^^[Actor].Hi := Random(200) + 25;
    PPActorCoords21(@MAP.Pad7080[$26])^^[Actor] := PPActorCoords21(@MAP.Pad7080[$22])^^[Actor];
    PPActorWords21(@MAP.Pad7080[$32])^^[Actor] := Random(7);
    PPActorWords21(@MAP.Pad7080[$36])^^[Actor] := 1;
    PPActorWords21(@MAP.Pad7080[$3A])^^[Actor] := Random(2) + 7;
    PPActorWords21(@MAP.Pad7080[$3E])^^[Actor] := PPActorWords21(@MAP.Pad7080[$32])^^[Actor];
    PActorBytes21(G70C6)^[Actor] := 9;
    PActorBytes21(G70CA)^[Actor] := 2;
    PActorBytes21(G70CE)^[Actor] := 0;
    PActorBytes21(G70DA)^[Actor] := $FF;
    for J := 0 to 12 do
      PPActorValues21(@MAP.Pad64F6[$1C])^^[Actor, J] := 0;
    PActorBytes21(G70D2)^[Actor] := 0;
    PActorBytes21(G70D6)^[Actor] := 0;
    GFX.Proc6_0E15(@PPQueues21(@MAP.Pad70E2[4])^^[Actor]);
    GFX.Proc6_0E15(@PPQueues21(@MAP.Pad70E2[0])^^[Actor]);
    PPActorCoords21(@MAP.Pad7080[$2A])^^[Actor] := PPActorCoords21(@MAP.Pad7080[$22])^^[Actor];
    PPActorBytes21(@MAP.Pad7080[$2E])^^[Actor] := 0;
    for I := 4 to 11 do
      PActorCells21(G70DE)^[Actor, I] := 0;
  end;
  PLong21(@MAP.Pad7080[$42])^ := 0;
end;

{$F-}
{$I-}
{ ADDRESS: MAIN 0x001537da }
procedure Proc21_37DA;
type
  TDirectory21 = string[145];
  PDirectory21 = ^TDirectory21;
  TRules21 = array[0..12, 0..6] of Byte;
  PRules21 = ^TRules21;
var
  I, J: ShortInt;
  F: TextFile;
  Value: Integer;
begin
  AssignFile(F, PDirectory21(@MAP.G4DE2)^ + 'Compbau.dat');
  Reset(F);
  for I := 0 to 12 do
    for J := 0 to 6 do
    begin
      Read(F, Value);
      if Value < 0 then
        PRules21(G70EE)^[I, J] := $FF
      else
        PRules21(G70EE)^[I, J] := Byte(Value);
    end;
  CloseFile(F);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x0015388b }
procedure Proc21_388B;
type
  PPointer21 = ^Pointer;
  TChoices21 = array[0..12, 0..40] of Byte;
  PChoices21 = ^TChoices21;
  PPChoices21 = ^PChoices21;
  TRule21 = packed record Pad: array[0..11] of Byte; W12: Word; Tail: array[0..5] of Byte; end;
  TRules21 = array[0..126] of TRule21;
  PRules21 = ^TRules21;
var
  Actor, Count, Building: Byte;
  Mode: ShortInt;
begin
  GetMem(PPointer21(@MAP.Pad7080[$32])^, 14);
  GetMem(PPointer21(@MAP.Pad7080[$36])^, 14);
  GetMem(PPointer21(@MAP.Pad7080[$3A])^, 14);
  GetMem(PPointer21(@MAP.Pad7080[$3E])^, 14);
  GetMem(PPointer21(@MAP.Pad7080[$26])^, 28);
  GetMem(PPointer21(@MAP.Pad7080[$22])^, 28);
  GetMem(PPointer21(@MAP.Pad7080[$2A])^, 28);
  GetMem(PPointer21(@MAP.Pad7080[$2E])^, 7);
  GetMem(G70C6, 7);
  GetMem(G70CA, 7);
  GetMem(G70CE, 7);
  GetMem(G70D2, 7);
  GetMem(G70D6, 7);
  GetMem(G70DA, 7);
  GetMem(PPointer21(@MAP.Pad64F6[$1C])^, 364);
  GetMem(G70DE, 84);
  GetMem(PPointer21(@MAP.Pad70E2[0])^, 84);
  GetMem(PPointer21(@MAP.Pad70E2[4])^, 84);
  GetMem(PPointer21(@MAP.Pad70E2[8])^, 533);
  GetMem(G70EE, 91);
  for Actor := 2 to 8 do
  begin
    { Preserve a far record argument while the shared declaration uses two Words. }
    asm
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[4]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0C82
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[0]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0C82
    end;
  end;
  Proc21_37DA;
  for Mode := 0 to 10 do
  begin
    Count := 0;
    for Building := 0 to 126 do
      if Proc21_03A6(Building, Mode) and (PRules21(G7372)^[Building].W12 = 0) then
      begin
        Inc(Count);
        PPChoices21(@MAP.Pad70E2[8])^^[Mode, Count] := Building;
      end;
    PPChoices21(@MAP.Pad70E2[8])^^[Mode, 0] := Count;
  end;
  Proc21_3558;
end;

{ ADDRESS: MAIN 0x00153a6c }
procedure Proc21_3A6C;
type
  PPointer21 = ^Pointer;
var
  Actor: Byte;
begin
  for Actor := 2 to 8 do
  begin
    { Preserve a far record argument while the shared declaration uses two Words. }
    asm
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[4]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0E42
      mov al, Actor
      xor ah, ah
      imul ax, ax, $C
      les di, dword ptr MAP.Pad70E2[0]
      add di, ax
      add di, $FFE8
      push es
      push di
      call GFX.Proc6_0E42
    end;
  end;
  FreeMem(PPointer21(@MAP.Pad7080[$32])^, 14);
  FreeMem(PPointer21(@MAP.Pad7080[$36])^, 14);
  FreeMem(PPointer21(@MAP.Pad7080[$3A])^, 14);
  FreeMem(PPointer21(@MAP.Pad7080[$3E])^, 14);
  FreeMem(PPointer21(@MAP.Pad7080[$26])^, 28);
  FreeMem(PPointer21(@MAP.Pad7080[$22])^, 28);
  FreeMem(PPointer21(@MAP.Pad7080[$2A])^, 28);
  FreeMem(PPointer21(@MAP.Pad7080[$2E])^, 7);
  FreeMem(G70C6, 7);
  FreeMem(G70CA, 7);
  FreeMem(G70CE, 7);
  FreeMem(PPointer21(@MAP.Pad64F6[$1C])^, 364);
  FreeMem(G70D2, 7);
  FreeMem(G70D6, 7);
  FreeMem(G70DA, 7);
  FreeMem(G70DE, 84);
  FreeMem(PPointer21(@MAP.Pad70E2[0])^, 84);
  FreeMem(PPointer21(@MAP.Pad70E2[4])^, 84);
  FreeMem(PPointer21(@MAP.Pad70E2[8])^, 533);
end;
{ Synthetic CallersInit21 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
