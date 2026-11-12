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
procedure Proc21_3080(A0, A1: Word);
procedure Proc21_32EC(A0, A1: Word);
procedure Proc21_3558;
procedure Proc21_388B;
procedure Proc21_3A6C;


implementation

uses DATEN, GFX, SCHLUSS, SEG15, ANIM, MAP, DataVal;

{ ADDRESS: MAIN 0x00150002 }
procedure Proc21_0002;
begin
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
{ ADDRESS: MAIN 0x0015064b }
procedure Proc21_064B;
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015078a }
function Proc21_078A(A0: Byte): Boolean;
begin
  Proc21_078A := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150927 }
function Proc21_0927(Extra, Limit: LongInt; Choice: ShortInt; ParentFrame: Word): Boolean;
type
  TParentFrame21 = packed record
    Pad0: array[0..3] of Byte;
    Player: Byte;
  end;
  PParentFrame21 = ^TParentFrame21;
  TChoiceCosts21 = array[0..12] of LongInt;
  TPlayerCosts21 = array[2..255] of TChoiceCosts21;
  PPlayerCosts21 = ^TPlayerCosts21;
  PPPlayerCosts21 = ^PPlayerCosts21;
begin
  Proc21_0927 := False;
  { shortcut: explicit static-link word until the enclosing 0987 body owns this nested helper. }
  if PPPlayerCosts21(@MAP.Pad64F6[$1C])^^[PParentFrame21(Ptr(SSeg, ParentFrame))^.Player][Choice] + Extra <= Limit then
  begin
    PByte21(G70CE)^[PParentFrame21(Ptr(SSeg, ParentFrame))^.Player] := Byte(Choice);
    Proc21_0927 := True;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150987 }
procedure Proc21_0987(A0: Byte);
begin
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
procedure Proc21_0E30;
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00150f67 }
function Proc21_0F67(ParentFrame: Word): Boolean;
type
  TFrame21 = packed record
    SavedBP, ReturnOffset, OuterFrame: Word;
    Y, X: Integer;
  end;
  PFrame21 = ^TFrame21;
  PKind21 = ^Byte;
  TShape21 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TShapes21 = array[0..255] of TShape21;
  PShapes21 = ^TShapes21;
var
  I, J: Integer;
begin
  Proc21_0F67 := True;
  { shortcut: explicit static-frame views until the enclosing placement helpers regain lexical scope. }
  for I := PFrame21(Ptr(SSeg, ParentFrame))^.X to PShapes21(Sel10Board)^[PKind21(Ptr(SSeg, PFrame21(Ptr(SSeg,
      ParentFrame))^.OuterFrame - 5))^].Width + PFrame21(Ptr(SSeg, ParentFrame))^.X - 1 do
    for J := PFrame21(Ptr(SSeg, ParentFrame))^.Y to PShapes21(Sel10Board)^[PKind21(Ptr(SSeg,
      PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame - 5))^].Height + PFrame21(Ptr(SSeg, ParentFrame))^.Y - 1 do
      if not Proc6_1F93(I, J) then
        Proc21_0F67 := False
      else if not (MapTileMid^[I, J] in Set1358) then
        Proc21_0F67 := False
      else if MapTileA^[I, J] >= 10 then
        Proc21_0F67 := False
      else if (PKind21(Ptr(SSeg, PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame - 5))^ >= $58) and
      (PKind21(Ptr(SSeg, PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame - 5))^ <= $6B) then
      begin
        if Proc6_1FDB(I, J) <> 1 then
          Proc21_0F67 := False
        else if Proc6_1FDB(I, J) < 1 then
          Proc21_0F67 := False;
      end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151098 }
function Proc21_1098(ParentFrame: Word): Boolean;
type
  TFrame21 = packed record
    SavedBP, ReturnOffset, OuterFrame: Word;
    Y, X: Integer;
  end;
  PFrame21 = ^TFrame21;
  TActor21 = packed record
    Pad0: array[0..7] of Byte;
    Actor: Byte;
  end;
  PActor21 = ^TActor21;
  PKind21 = ^Byte;
  TShape21 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TShapes21 = array[0..255] of TShape21;
  PShapes21 = ^TShapes21;
  TRule21 = packed record
    Pad0: array[0..9] of Byte;
    Tag: Integer;
    PadC: array[0..7] of Byte;
  end;
  TRules21 = array[0..255] of TRule21;
  PRules21 = ^TRules21;
var
  I, J: Integer;
  Found: Boolean;
begin
  Proc21_1098 := False;
  Found := False;
  { shortcut: explicit static-frame views until the enclosing placement helpers regain lexical scope. }
  I := PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame))^.X - 1 - 1;
  while (PShapes21(Sel10Board)^[PKind21(Ptr(SSeg, PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg,
      ParentFrame))^.OuterFrame))^.OuterFrame - 5))^].Width +
    PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame))^.X - 1 + 2 >= I) and not Found do
  begin
    J := PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame))^.Y - 1 - 1;
    while (PShapes21(Sel10Board)^[PKind21(Ptr(SSeg, PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg,
      ParentFrame))^.OuterFrame))^.OuterFrame - 5))^].Height +
      PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame))^.Y - 1 + 2 >= J) and not Found do
    begin
      if Proc6_1F93(I, J) and not (MapTileMid^[I, J] in Set1358) and
        (G5514^[I, J] = PActor21(Ptr(SSeg, PFrame21(Ptr(SSeg, PFrame21(Ptr(SSeg,
      ParentFrame))^.OuterFrame))^.OuterFrame))^.Actor) and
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001511f7 }
function Proc21_11F7(ParentFrame: Word): Boolean;
type
  TCheckFrame21 = packed record
    SavedBP, ReturnOffset, OuterFrame: Word;
    Y, X: Integer;
  end;
  PCheckFrame21 = ^TCheckFrame21;
  TActorFrame21 = packed record
    Pad0: array[0..7] of Byte;
    Actor: Byte;
  end;
  PActorFrame21 = ^TActorFrame21;
  PKind21 = ^Byte;
  TRule21 = packed record
    Pad0: array[0..9] of Byte;
    Tag: Integer;
    PadC: array[0..7] of Byte;
  end;
  TRules21 = array[0..255] of TRule21;
  PRules21 = ^TRules21;
var
  Nearby: Boolean;
begin
  Proc21_11F7 := True;
  if PByte21(G70CE)^[PActorFrame21(Ptr(SSeg,
    PCheckFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame))^.Actor] = 10 then
    if Proc6_180D(PCheckFrame21(Ptr(SSeg, ParentFrame))^.X,
      PCheckFrame21(Ptr(SSeg, ParentFrame))^.Y) < 180 then
      Proc21_11F7 := False;
  case PRules21(G7372)^[PKind21(Ptr(SSeg,
    PCheckFrame21(Ptr(SSeg, ParentFrame))^.OuterFrame - 5))^].Tag of
    11, 9:
      begin
        { shortcut: forward this static frame until both helpers regain their enclosing lexical scope. }
        asm
          push bp
          call Proc21_1098
          mov Nearby, al
        end;
        if Nearby then
          Proc21_11F7 := False;
      end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151269 }
function Proc21_1269(X, Y: Integer; ParentFrame: Word): Boolean;
type
  PWord21 = ^Word;
  PKind21 = ^Byte;
  TActor21 = packed record
    Pad0: array[0..7] of Byte;
    Actor: Byte;
  end;
  PActor21 = ^TActor21;
  TShape21 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TShapes21 = array[0..255] of TShape21;
  PShapes21 = ^TShapes21;
var
  Fits: Boolean;
begin
  Proc21_1269 := False;
  if LongInt(SmallInt(Proc6_1E62(X, Y))) = LongInt(PWord21(Ptr(SSeg, ParentFrame - 4))^) then
  begin
    { shortcut: forward this frame until the placement helpers regain their enclosing lexical scope. }
    asm
      push bp
      call Proc21_0F67
      mov Fits, al
    end;
    if Fits then
    begin
      if PByte21(G70D2)^[PActor21(Ptr(SSeg, ParentFrame))^.Actor] <> 0 then
        Proc21_1269 := True
      else if Proc21_0CB6(PActor21(Ptr(SSeg, ParentFrame))^.Actor, X, Y,
        Byte(PShapes21(Sel10Board)^[PKind21(Ptr(SSeg, ParentFrame - 5))^].Width),
        Byte(PShapes21(Sel10Board)^[PKind21(Ptr(SSeg, ParentFrame - 5))^].Height)) then
      begin
        asm
          push bp
          call Proc21_11F7
          mov Fits, al
        end;
        if Fits then
          Proc21_1269 := True;
      end;
    end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151309 }
function Proc21_1309(Actor: Byte; var Coord: TFit21): Boolean;
label Next;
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
      { shortcut: forward the static link until the predicate regains this enclosing lexical scope. }
      asm
        push X
        push Y
        push bp
        call Proc21_1269
        or al, al
        jz Next
      end;
      Found := True;
      Coord.Lo := X;
      Coord.Hi := Y;
Next:
      Inc(Attempts);
    end;
  Proc21_1309 := Found;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001513f6 }
function Proc21_13F6(A0: Byte): Boolean;
begin
  Proc21_13F6 := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151454 }
function Proc21_1454(A0: Byte): Boolean;
begin
  Proc21_1454 := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001514b2 }
procedure Proc21_14B2;
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015163b }
function Proc21_163B(A0: Byte): Word;
begin
  Proc21_163B := 0;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015173b }
function Proc21_173B(A0: Byte): Boolean;
begin
  Proc21_173B := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151b0a }
function Proc21_1B0A(A0: Byte): Boolean;
begin
  Proc21_1B0A := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151ded }
procedure Proc21_1DED;
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00151f44 }
procedure Proc21_1F44;
begin
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00152060 }
function Proc21_2060(A0: Byte): Boolean;
begin
  Proc21_2060 := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0015207b }
function Proc21_207B(A0: Byte): Boolean;
begin
  Proc21_207B := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001521de }
function Proc21_21DE(A0: Byte): Boolean;
begin
  Proc21_21DE := False;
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
function Proc21_2ADE(var X: TFit21; A0: Word): Boolean;
begin
  Proc21_2ADE := False;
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
procedure Proc21_3080;
begin
end;

{ ADDRESS: MAIN 0x001532ec }
procedure Proc21_32EC;
begin
end;

{ ADDRESS: MAIN 0x00153558 }
procedure Proc21_3558;
begin
end;

{$F-}
{ ADDRESS: MAIN 0x001537da }
procedure Proc21_37DA;
begin
end;
{$F+}

{ ADDRESS: MAIN 0x0015388b }
procedure Proc21_388B;
begin
end;

{ ADDRESS: MAIN 0x00153a6c }
procedure Proc21_3A6C;
begin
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
{ Synthetic CallersInit21 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
