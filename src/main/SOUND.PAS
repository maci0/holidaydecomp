unit SOUND;
{ Reconstructed scaffold, holiday.exe code segment 20 (12626 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: wav bank (butt*.wav, brandung.wav and more).
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses SysUtils, MMSystem;

type
  TRec20Slot = packed record
    Kind: Byte;
    W1, W3, W5: Word;
    Used: Byte;
  end;
  TRec20Arr = array[1..3] of TRec20Slot;
  PRec20Arr = ^TRec20Arr;
  TSlot5 = packed record
    B0, B1, Actor: Byte;
    Location: LongInt;
    W7: Word;
    Used: Byte;
  end;
  TSlots5 = array[1..5] of TSlot5;
  PSlots5 = ^TSlots5;
  TFar4_20 = packed record
    Lo: Word;
    Hi: Word;
  end;
  TCell21 = packed record
    F0, F1, F2, F3, F4, F5, F6: Byte;
  end;
  TCellArr21 = array[0..0] of TCell21;
  PCell21 = ^TCellArr21;
  TMap21 = packed record
    W0, W1, W2, W3, W4: Word;
    W5: Word;
    W6, W7, W8, W9: Word;
  end;
  TMapArr21 = array[0..0] of TMap21;
  PMap21 = ^TMapArr21;
  TFlags20 = array[1..42] of Word;
  PFlags20 = ^TFlags20;
  TDelay20 = array[0..42] of Word;
  PDelay20 = ^TDelay20;
  TPlay20 = packed record
    W0, W2, W4: Word;
    L6: LongInt;
    W10, W12, W14, W16: Word;
  end;
  PLong20 = ^LongInt;
  TWaveState20 = packed record
    Pad: array[0..71] of Byte;
    Waves: array[0..42] of LongInt;
    MixSession: Word;
    Active: Boolean;
    Pad733D: Byte;
    StereoVolume: LongInt;
  end;
  PWaveState20 = ^TWaveState20;
function Equal20(A, B: TFar4_20): Boolean;
function EqualPair20(A, B, C, D: Word): Boolean;
procedure CallSound20;
procedure Empty20A;
procedure Empty20B;
procedure Proc20_02AD(A0: Byte; A1, A2: Word);
procedure Proc20_0346(A0, A1: Byte);
procedure Proc20_03CA(A0, A1, A2: Word);
procedure Proc20_0691(Code, Actor: Byte);
procedure Proc20_074D(var A0);
procedure Far185D(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Far2DF2(A0: Word);
procedure Proc20_0915;
procedure Proc20_09EA(Actor: Byte);
procedure Proc20_0B49;
procedure Far1E7(A0, A1, A2: Word);
procedure Far1419(A0: ShortInt; A1, A2: Word; var A3);
procedure Far2617(var A0);
procedure Proc20_0CCE;
procedure Proc20_0D09;
procedure Proc20_0D1C;
procedure Proc20_0DDC;
procedure Proc20_0E17(Location: LongInt);
function Proc20_0EC8(Location: LongInt; Actor: Byte): Boolean;
procedure Proc20_0F6C;
procedure Far19C(A0, A1, A2: Word);
procedure Proc20_0FEC;
procedure Proc20_117E;
procedure Proc20_1F65(Actor: Byte; Kind: ShortInt; Y, X: Integer);
procedure Proc20_232F(var F: File);
procedure Proc20_23C9(var F: File);
procedure Proc20_2453(A0: LongInt);
procedure Proc20_24BC(A0, A1: Word);
procedure Proc20_2518;
procedure Proc20_254F;
procedure Proc20_2577;
procedure Proc20_2F5E;
procedure Proc20_30B6(A0: Word);
procedure Proc20_3145(A0, A1: Word);
procedure Proc20_314C(A0, A1: Word);
procedure ResetGlobals20;
procedure SoundTarget20(A, B, C: Word);
var
  W3DCE: Word;
  Pad3DD0: array[0..82] of Byte;
  B3E23: Byte;
  Pad3E24: array[0..110] of Byte;

implementation

uses THINTERG, TDUMMYFO, ABRECHNE, DATEN, BAUFEN, DATWIN, GFX, HAUS, DARSTELL, SCHLUSS, GELD,
  SEG15, ANIM, BAUEN, UEBERMAP, MAP, DataVal, WinProcs;

{ Native WAVEMIX imports; function names are descriptive. }
function WaveMixActivate(Session, Active: Word): Word; far;
  external 'WAVEMIX' index 4;
function WaveMixPlay(var P: TPlay20): Word; far;
  external 'WAVEMIX' index 7;
function WaveMixFree(Session: Word; Wave: LongInt): Word; far;
  external 'WAVEMIX' index 10;
function WaveMixClose(Session: Word): Word; far;
  external 'WAVEMIX' index 11;
function WaveMix8(A, B, C, D: Word): Word; far;
  external 'WAVEMIX' index 8;
function WaveMix14(Info: Pointer): Word; far;
  external 'WAVEMIX' index 14;
function WaveMix15(Config: Pointer): Word; far;
  external 'WAVEMIX' index 15;
function WaveMix5(Session: Word; Name: PChar; A, B, C: Word): LongInt; far;
  external 'WAVEMIX' index 5;
function WaveMix6(A, B, C, D: Word): Word; far;
  external 'WAVEMIX' index 6;

function Equal20(A, B: TFar4_20): Boolean;
begin
  Equal20 := (A.Lo = B.Lo) and (A.Hi = B.Hi);
end;

function EqualPair20(A, B, C, D: Word): Boolean;
begin
  EqualPair20 := (A = B) and (C = D);
end;

procedure CallSound20;
begin
  SoundTarget20($32, 0, 0);
end;

procedure Empty20A;
begin
end;

procedure Empty20B;
begin
end;

{$F-}
{ ADDRESS: MAIN 0x00140002 }
function Proc20_0002(A, B: LongInt): Boolean;
var
  Left: TFar4_20 absolute A;
  Right: TFar4_20 absolute B;
begin
  Proc20_0002 := (Left.Lo = Right.Lo) and (Left.Hi = Right.Hi);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00140026 }
procedure Proc20_0026(Y, X: Word; Kind: Byte);
type
  TNode20 = packed record
    Kind: Byte;
    Pad1: array[0..1] of Byte;
    X, Y: Word;
    Pad7: array[0..4] of Byte;
    Amount: LongInt;
    Pad10: array[0..4] of Byte;
    Percent: Byte;
  end;
  PNode20 = ^TNode20;
  TRegion20 = packed record
    Pad0: array[0..$ED] of Byte;
    Available: LongInt;
  end;
  PRegion20 = ^TRegion20;
  TRule20 = packed record
    Pad0: array[0..5] of Byte;
    Capacity: Integer;
    Pad8: array[0..11] of Byte;
  end;
  TRules20 = array[0..255] of TRule20;
  PRules20 = ^TRules20;
  TShape20 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Word;
    PadA: array[0..5] of Byte;
  end;
  TShapes20 = array[0..255] of TShape20;
  PShapes20 = ^TShapes20;
var
  Node: PNode20;
  I, J: Byte;
  Region: PRegion20;
  K: Integer;
begin
  case Kind of
    111:
      for K := 47 to Integer(HighMark17) do
        if MAP.PSlotArrF17(Slots)^[K].B17 in [77..80] then
          ANIM.Proc17_2DF2(K);
    122, 121:
      for K := 47 to Integer(HighMark17) do
        if MAP.PSlotArrF17(Slots)^[K].B17 in [65] then
          ANIM.Proc17_2DF2(K);
  end;
  SEG15.Proc15_169A(Y, X);
  asm
    mov word ptr Node, ax
    mov word ptr Node+2, dx
  end;
  for I := Byte(X) to Byte(PShapes20(Sel10Board)^[Kind].Width + X - 1) do
    for J := Byte(Y) to Byte(PShapes20(Sel10Board)^[Kind].Height + Y - 1) do
      MapTileMid^[I, J] := Kind;
  Node^.Kind := Kind;
  if Kind in DataVal.Set1418 then
  begin
    with Node^ do
    begin
      SCHLUSS.Proc13_2591(GFX.Proc6_1E62(X, Y));
      asm
        mov word ptr Region, ax
        mov word ptr Region+2, dx
      end;
      Amount := GFX.Proc6_0F53(PRules20(G7372)^[Kind].Capacity, Region^.Available);
      Percent := Amount * 100 div PRules20(G7372)^[Kind].Capacity;
    end;
  end
  else if Kind in DataVal.Set1438 then
  begin
    with Node^ do
    begin
      Amount := 0;
      Percent := 0;
    end;
  end;
  DARSTELL.Proc10_21F9(X, Y, PShapes20(Sel10Board)^[Kind].Width + X - 1,
    PShapes20(Sel10Board)^[Kind].Height + Y - 1);
  UEBERMAP.Proc23_1624(X, Y, PShapes20(Sel10Board)^[Kind].Width + X - 1,
    PShapes20(Sel10Board)^[Kind].Height + Y - 1, @PChar(G723A)^);
end;
{$F+}

{ ADDRESS: MAIN 0x001402ad }
procedure Proc20_02AD(A0: Byte; A1, A2: Word);
label Loop, Body, Next, Done;
var
  I: Integer;
  Flag: Byte;
  P705E: PRec20Arr absolute G705E;
begin
  I := 1;
  Flag := 0;
Loop:
  if I > 3 then goto Done;
  if Flag <> 0 then goto Done;
  with P705E^[I] do
  begin
    if Used <> 0 then goto Next;
    Flag := 1;
    W1 := A1;
    W3 := A2;
    Used := 1;
    case A0 of
      $6F:
      begin
        Kind := 0;
        W5 := $3C;
      end;
      $71, $72, $73, $74:
      begin
        Kind := 1;
        W5 := $3C;
      end;
      $79, $7A:
      begin
        Kind := 2;
        W5 := $1E;
      end;
    end;
  end;
Next:
  Inc(I);
  goto Loop;
Done:
end;

{ ADDRESS: MAIN 0x00140346 }
procedure Proc20_0346(A0, A1: Byte);
var
  I, J: Byte;
begin
  for I := 0 to $FA do
    for J := 0 to $FA do
      if MAP.G5514^[I, J] = A0 then
        MAP.G5514^[I, J] := A1;
  DATWIN.Proc4_04B0(MAP.P6532);
  UEBERMAP.Proc23_1624(1, 1, $F9, $F9, MAP.G723A);
end;

{ ADDRESS: MAIN 0x001403ca }
procedure Proc20_03CA(A0, A1, A2: Word);
type
  TNode20 = packed record
    Pad0: array[0..6] of Byte;
    Kind: Byte;
  end;
  PNode20 = ^TNode20;
  TNodeGetter20 = function(Y, X: Word): PNode20;
  TShape20 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Word;
    PadA: array[0..5] of Byte;
  end;
  TShapes20 = array[0..255] of TShape20;
  PShapes20 = ^TShapes20;
const
  GetterAddress: Pointer = @SEG15.Proc15_1995;
var
  I, J: Byte;
  Coord: TFar4_20 absolute A1;
  Actor: Byte absolute A2;
  GetNode: TNodeGetter20 absolute GetterAddress;
begin
  if MapTileMid^[Coord.Lo, Coord.Hi] = 31 then
  begin
    { The shared declaration hides the getter's AX:DX pointer result. }
    with GetNode(Coord.Hi, Coord.Lo)^ do
    begin
      for I := Byte(Coord.Lo) to Byte(PShapes20(Sel10Board)^[Kind].Width + Coord.Lo - 1) do
        for J := Byte(Coord.Hi) to Byte(PShapes20(Sel10Board)^[Kind].Height + Coord.Hi - 1) do
          G5514^[I, J] := Actor;
      DARSTELL.Proc10_21F9(Coord.Lo, Coord.Hi,
        PShapes20(Sel10Board)^[Kind].Width + Coord.Lo - 1,
        PShapes20(Sel10Board)^[Kind].Height + Coord.Hi - 1);
      UEBERMAP.Proc23_1624(Coord.Lo, Coord.Hi,
        PShapes20(Sel10Board)^[Kind].Width + Coord.Lo - 1,
        PShapes20(Sel10Board)^[Kind].Height + Coord.Hi - 1, @PChar(G723A)^);
    end;
  end
  else if MapTileMid^[Coord.Lo, Coord.Hi] <> $FF then
  begin
    for I := Byte(Coord.Lo) to Byte(PShapes20(Sel10Board)^[MapTileMid^[Coord.Lo, Coord.Hi]].Width + Coord.Lo - 1) do
      for J := Byte(Coord.Hi) to Byte(PShapes20(Sel10Board)^[MapTileMid^[Coord.Lo, Coord.Hi]].Height + Coord.Hi - 1) do
        G5514^[I, J] := Actor;
    DARSTELL.Proc10_21F9(Coord.Lo, Coord.Hi,
      PShapes20(Sel10Board)^[MapTileMid^[Coord.Lo, Coord.Hi]].Width + Coord.Lo - 1,
      PShapes20(Sel10Board)^[MapTileMid^[Coord.Lo, Coord.Hi]].Height + Coord.Hi - 1);
    UEBERMAP.Proc23_1624(Coord.Lo, Coord.Hi,
      PShapes20(Sel10Board)^[MapTileMid^[Coord.Lo, Coord.Hi]].Width + Coord.Lo - 1,
      PShapes20(Sel10Board)^[MapTileMid^[Coord.Lo, Coord.Hi]].Height + Coord.Hi - 1, @PChar(G723A)^);
  end;
end;

{ ADDRESS: MAIN 0x00140691 }
procedure Proc20_0691(Code, Actor: Byte);
begin
  case Actor of
    0:
      begin
        { shortcut: split the receiver until the shared selector declaration accepts a far pointer. }
        Proc3_23F8(Code, Seg(P6516^), Ofs(P6516^));
        case Code of
          $60, $64, $68:
            begin
              Proc21_0523(Code);
              Proc21_0523(Code + 1);
              Proc21_0523(Code + 2);
              Proc21_0523(Code + 3);
            end;
          $2C, $2E, $30, $32:
            begin
              Proc21_0523(Code);
              Proc21_0523(Code + 1);
            end;
        else
          Proc21_0523(Code);
        end;
      end;
    1:
      Proc3_23F8(Code, Seg(P6516^), Ofs(P6516^));
    2, 3, 4, 5, 6, 7:
      Proc21_2CC1(Code, Actor);
  end;
end;

{ ADDRESS: MAIN 0x0014074d }
procedure Proc20_074D(var A0);
type
  TCoord20 = packed record X, Y: Integer; end;
var
  I, J: Integer;
  Coord, Next: TCoord20;
  OutCoord: TCoord20 absolute A0;
  LastCoord: TCoord20 absolute MAP.G7056;
  L7050: LongInt absolute MAP.G7050;
begin
  for I := 0 to 1000 do
  begin
    Coord.X := Random(250);
    Coord.Y := Random(250);
    if (THINTERG.Proc0_3E0D(Coord.X, Coord.Y) = 2) and
      (THINTERG.Proc0_3E8D(Coord.X, Coord.Y) = 16) and
      ((THINTERG.Proc0_3E0D(Coord.X + 2, Coord.Y) = 0) or
       (THINTERG.Proc0_3E0D(Coord.X - 2, Coord.Y) = 0) or
       (THINTERG.Proc0_3E0D(Coord.X, Coord.Y + 2) = 0) or
       (THINTERG.Proc0_3E0D(Coord.X, Coord.Y - 2) = 0)) then
    begin
      I := 1000;
      for J := 0 to 50 do
      begin
        Next.X := Coord.X + Random(3) - 1;
        Next.Y := Coord.Y + Random(3) - 1;
        if (THINTERG.Proc0_3E0D(Next.X, Next.Y) = 2) and
          (THINTERG.Proc0_3E8D(Next.X, Next.Y) = 16) then
        begin
          Coord := Next;
          if not ANIM.Proc17_4B93(Coord.Y, Coord.X) then
            case Random(3) of
              0: ANIM.Proc17_0324(Coord.Y, Coord.X, 43);
              1: ANIM.Proc17_0324(Coord.Y, Coord.X, 44);
              2: ANIM.Proc17_0324(Coord.Y, Coord.X, 45);
            end;
        end;
      end;
    end;
  end;
  OutCoord := Coord;
  LastCoord := OutCoord;
  G7054 := DataVal.Pair0070[2];
  ABRECHNE.Proc1_0B0B(1);
  { Preserve AX:DX while the shared procedure declaration has no result. }
  asm
    mov word ptr L7050, ax
    mov word ptr L7050+2, dx
  end;
  L7050 := L7050 div 100;
  GFX.Proc6_185D(OutCoord.X, OutCoord.Y, 50, 30, 0);
end;

procedure Far185D(A0, A1, A2, A3, A4, A5, A6: Word);
begin
end;

procedure Far2DF2(A0: Word);
begin
end;

{ ADDRESS: MAIN 0x00140915 }
procedure Proc20_0915;
label Back, Body, Call2, Tail, Done;
var
  I, N: Word;
begin
  Far185D(G7056, G7058, 0, $32, 0, $1E, 1);
  if G7054 <> 0 then
  begin
    Far1E7(G7052, G7050, 1);
    Far1419($6A, G7052, G7050, G6F04^);
    Far2617(G6F04^);
  end;
  N := HighMark17;
  if $2F > N then goto Done;
  I := $2F;
  goto Body;
Back:
  Inc(I);
Body:
  if Slots^[I].Pad[19] = $2B then goto Call2;
  if Slots^[I].Pad[19] = $2C then goto Call2;
  if Slots^[I].Pad[19] <> $2D then goto Tail;
Call2:
  Far2DF2(I);
  MapTile1^[Slots^[I].W0, Slots^[I].W1] := $FF;
Tail:
  if I <> N then goto Back;
Done:
end;

{ ADDRESS: MAIN 0x001409ea }
procedure Proc20_09EA(Actor: Byte);
var
  J, I, K: Integer;
  SavedFlag: Byte;
  Coord: Pointer absolute I;
begin
  SavedFlag := DataVal.Pair0060[1];
  DataVal.Pair0060[1] := 0;
  for I := 0 to 250 do
    for J := 0 to 250 do
      if (not (MapTileMid^[I, J] in DataVal.Set1358) or
        ((MapTileA^[I, J] >= 10) and (MapTileA^[I, J] <= 58))) and
        (G5514^[I, J] = Actor) then
      begin
        SEG15.Proc15_280B(Coord, 0);
        if (MapTile1^[I, J] <> $FF) or (MapTile2^[I, J] <> $FF) then
          for K := 47 to Integer(HighMark17) do
            if (Slots^[K].W0 = Word(I)) and (Slots^[K].W1 = Word(J)) then
            begin
              ANIM.Proc17_2DF2(K);
              MapTile1^[I, J] := $FF;
              MapTile2^[I, J] := $FF;
            end;
      end;
  DataVal.Pair0060[1] := SavedFlag;
end;

{ ADDRESS: MAIN 0x00140b49 }
procedure Proc20_0B49;
var
  J, I, K: Integer;
  Coord: Pointer absolute I;
  L7050: LongInt absolute MAP.G7050;
begin
  G7054 := DataVal.Pair0070[2];
  L7050 := 0;
  for I := 0 to 250 do
    for J := 0 to 250 do
      if not (MapTileMid^[I, J] in DataVal.Set1358) then
      begin
        if GFX.Proc6_208D(I, J) <= 1 then
        begin
          if G5514^[I, J] = 1 then
            L7050 := L7050 + GFX.PRecE16(G736E)^[MapTileMid^[I, J]].A div 2;
          SEG15.Proc15_280B(Coord, 0);
        end;
        if (GFX.Proc6_208D(I, J) <= 1) and
          ((MapTile1^[I, J] <> $FF) or (MapTile2^[I, J] <> $FF)) then
          for K := 47 to Integer(HighMark17) do
            if (Slots^[K].W0 = Word(I)) and (Slots^[K].W1 = Word(J)) then
            begin
              ANIM.Proc17_2DF2(K);
              MapTile1^[I, J] := $FF;
              MapTile2^[I, J] := $FF;
            end;
      end;
end;

procedure Far1E7(A0, A1, A2: Word);
begin
end;

procedure Far1419(A0: ShortInt; A1, A2: Word; var A3);
begin
end;

procedure Far2617(var A0);
begin
end;

{ ADDRESS: MAIN 0x00140cce }
procedure Proc20_0CCE;
begin
  if G7054 <> 0 then
  begin
    Far1E7(G7052, G7050, 1);
    Far1419($6A, G7052, G7050, G6F04^);
    Far2617(G6F04^);
  end;
end;

{ ADDRESS: MAIN 0x00140d09 }
procedure Proc20_0D09;
var
  L7050: LongInt absolute G7050;
begin
  L7050 := 0;
  G7054 := DataVal.Pair0070[2];
end;

{ ADDRESS: MAIN 0x00140d1c }
procedure Proc20_0D1C;
var
  I: Word;
  V2: Word;
  V1: Word;
  L7050: LongInt absolute G7050;
  P: Pointer absolute V1;
begin
  for I := 1 to 100 do
  begin
    V1 := Random(250);
    V2 := Random(250);
    if not (MapTileMid^[V1, V2] in Set1358) then
    begin
      if G5514^[V1, V2] = 1 then
        L7050 := L7050 + PRecE16(G736E)^[MapTileMid^[V1, V2]].A div 2;
      Proc17_6975(V2, V1);
      Proc15_280B(P, 0);
    end;
  end;
end;

{ ADDRESS: MAIN 0x00140ddc }
procedure Proc20_0DDC;
begin
  if G7054 <> 0 then
  begin
    Far1E7(G7052, G7050, 1);
    Far1419($6A, G7052, G7050, G6F04^);
    Far2617(G6F04^);
  end;
end;

{ ADDRESS: MAIN 0x00140e17 }
procedure Proc20_0E17(Location: LongInt);
var
  I: Integer;
  Found: Boolean;
  Coord: TCoord6;
  CoordValue: LongInt absolute Coord;
  Input: TFar4_20 absolute Location;
  Buffer5: PSlots5 absolute MAP.G705A;
begin
  if not (MapTileMid^[Input.Lo, Input.Hi] in Set1358) then
    Proc6_154C(Input.Hi, Input.Lo, Coord)
  else
    CoordValue := Location;
  I := 1;
  Found := False;
  while (I <= 5) and not Found do
    if Proc20_0002(Buffer5^[I].Location, CoordValue) and
      (Buffer5^[I].Actor = 5) then
      Found := True
    else
      Inc(I);
  if Found then
    Buffer5^[I].W7 := 1;
end;

{ ADDRESS: MAIN 0x00140ec8 }
function Proc20_0EC8(Location: LongInt; Actor: Byte): Boolean;
var
  I: Integer;
  Found: Boolean;
  Coord: TCoord6;
  CoordValue: LongInt absolute Coord;
  Input: TFar4_20 absolute Location;
  Buffer5: PSlots5 absolute MAP.G705A;
begin
  if not (MapTileMid^[Input.Lo, Input.Hi] in Set1358) then
    Proc6_154C(Input.Hi, Input.Lo, Coord)
  else
    CoordValue := Location;
  I := 1;
  Found := False;
  while (I <= 5) and not Found do
  begin
    if Proc20_0002(Buffer5^[I].Location, CoordValue) and
      (Buffer5^[I].Actor = Actor) then
      Found := True;
    Inc(I);
  end;
  Proc20_0EC8 := Found;
end;

{ ADDRESS: MAIN 0x00140f6c }
procedure Proc20_0F6C;
var
  I: Integer;
  Buffer5: Pointer absolute MAP.G705A;
  Buffer3: Pointer absolute MAP.G705E;
begin
  GetMem(Buffer5, 50);
  GetMem(Buffer3, 24);
  FillChar(Buffer5^, 50, 0);
  FillChar(Buffer3^, 24, 0);
  for I := 1 to 5 do
    PSlots5(Buffer5)^[I].Used := 0;
  for I := 1 to 3 do
    PRec20Arr(Buffer3)^[I].Used := 0;
end;

procedure Far19C(A0, A1, A2: Word);
begin
end;

{ ADDRESS: MAIN 0x00140fec }
procedure Proc20_0FEC;
begin
  Far19C(G705C, G705A, $32);
end;

{$F-}
{ ADDRESS: MAIN 0x00141000 }
procedure Proc20_1000(Y, X: Integer);
type
  TShape20 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Integer;
    PadA: array[0..5] of Byte;
  end;
  TShapes20 = array[0..255] of TShape20;
  PShapes20 = ^TShapes20;
var
  I, J: Integer;
  Kind: Byte;
  Coord: Pointer absolute X;
begin
  Kind := MapTileMid^[X, Y];
  Proc17_6975(Y, X);
  Proc15_280B(Coord, 0);
  Proc17_6C5A(Y, X);
  if not (Kind in Set1358) then
    for J := X to PShapes20(Sel10Board)^[Kind].Width + X - 1 do
      for I := Y to PShapes20(Sel10Board)^[Kind].Height + Y - 1 do
        Proc17_0324(I, J, $DB);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001410c6 }
procedure Proc20_10C6(Y, X: Integer);
var
  TargetY, TargetX, I: Integer;
begin
  for I := 1 to 5 do
    if Proc2_20E0(15, X, Y, X + 1, Y + 1, @TargetX, @TargetY) <> $FFFF then
      case Random(2) of
        0:
          begin
            Proc17_2C04(Y, X, TargetY, TargetX, $20);
            { shortcut: capture the shared Boolean result in a dead output until its owner returns Boolean. }
            asm
              mov byte ptr TargetX, al
            end;
            if Byte(TargetX) <> 0 then
              Inc(MapTile1^[X, Y]);
          end;
        1:
          begin
            Proc17_2C04(Y, X, TargetY, TargetX, $21);
            asm
              mov byte ptr TargetX, al
            end;
            if Byte(TargetX) <> 0 then
              Inc(MapTile1^[X, Y]);
          end;
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x0014117e }
procedure Proc20_117E;
type
  TEvent20 = packed record
    Actor, Owner: Byte;
    Kind: ShortInt;
    X, Y: Integer;
    Delay: Word;
    Used: Byte;
  end;
  TEvents20 = array[1..5] of TEvent20;
  PEvents20 = ^TEvents20;
  TPhase20 = packed record
    Kind: Byte;
    X, Y: Integer;
    Delay: Word;
    Used: Byte;
  end;
  TPhases20 = array[1..3] of TPhase20;
  PPhases20 = ^TPhases20;
  TEventNode20 = packed record
    Pad0: array[0..4] of Byte;
    W5: Word;
    Kind: Byte;
  end;
  PEventNode20 = ^TEventNode20;
  TEventRule20 = packed record
    W0: Word;
    Tail: array[0..17] of Byte;
  end;
  TEventRules20 = array[0..255] of TEventRule20;
  PEventRules20 = ^TEventRules20;
  TActorRates20 = packed record
    Pad0: array[0..$2E] of Byte;
    Rates: array[0..8] of Byte;
  end;
  PActorRates20 = ^TActorRates20;
var
  I: Integer;
  Node: PEventNode20;
  Events: PEvents20 absolute MAP.G705A;
  Phases: PPhases20 absolute MAP.G705E;
begin
  for I := 1 to 5 do
    with Events^[I] do
      if Used <> 0 then
      begin
        case Kind of
          0:
            case Delay of
              120: GFX.Proc6_185D(X, Y, 60, 1, 0);
              0: GFX.Proc6_185D(X, Y, 60, 1, 1);
            end;
          3:
            case Delay of
              119: HAUS.Proc9_0A54(4, Actor, 0, 0, 0, 0, 0, Y, X, 0);
              118: GFX.Proc6_185D(X, Y, 60, 10, 0);
              0: GFX.Proc6_185D(X, Y, 60, 10, 1);
            end;
          1:
            case Delay of
              9: HAUS.Proc9_0A54(23, Actor, Owner, 0, 0, 0, 0, Y, X, 0);
            end;
          2:
            case Delay of
              90: GFX.Proc6_185D(X, Y, 60, 1, 0);
              0: GFX.Proc6_185D(X, Y, 60, 1, 1);
            end;
          4:
            case Delay of
              90: GFX.Proc6_185D(X, Y, 60, 1, 0);
              0: GFX.Proc6_185D(X, Y, 60, 1, 1);
            end;
          5:
            case Delay of
              2: Delay := 1;
              1: HAUS.Proc9_0A54(66, Actor, 0, 0, 0, 0, 0, Y, X, 0);
            end;
          6:
            case Delay of
              10:
                if MapTileMid^[X, Y] = 31 then
                begin
                  SEG15.Proc15_1995(Y, X);
                  asm
                    mov word ptr Node, ax
                    mov word ptr Node+2, dx
                  end;
                  with Node^ do
                    W5 := W5 + PEventRules20(G7372)^[Kind].W0;
                end
                else Delay := 0;
            end;
          7:
            case Delay of
              10: PActorRates20(G6F24)^.Rates[Owner] :=
                GFX.Proc6_0F19(0, PActorRates20(G6F24)^.Rates[Owner] - 50);
            end;
        end;
        if Delay <= 0 then Used := 0 else Dec(Delay);
      end;
  for I := 1 to 3 do
    with Phases^[I] do
      if Used <> 0 then
      begin
        case Kind of
          0:
            case MapTileMid^[X, Y] of
              111, 112: case Delay of
                55: Proc20_0026(Y, X, 112);
                54: GFX.Proc6_185D(X, Y, 160, 1, 0);
                53: PActorRates20(G6F24)^.Rates[G5514^[X, Y]] :=
                  GFX.Proc6_0F53(100, PActorRates20(G6F24)^.Rates[G5514^[X, Y]] + 50);
                52: HAUS.Proc9_0A54(88, G5514^[X, Y], 0, 0, 0, 0, 0, Y, X, 1);
                2: GFX.Proc6_185D(X, Y, 160, 1, 1);
                1: Proc20_0026(Y, X, 111);
              end;
            end;
          1:
            if MapTileMid^[X, Y] in [113..120] then
              case Delay of
                56: Proc20_0026(Y, X, MapTileMid^[X, Y] + 4);
                55: GFX.Proc6_185D(X, Y, 160, 1, 0);
                54: Proc20_10C6(Y, X);
                53: Proc20_10C6(Y, X);
                52: Proc20_10C6(Y, X);
                51: Proc20_10C6(Y, X);
                50: Proc20_10C6(Y, X);
                49: Proc20_10C6(Y, X);
                43: PActorRates20(G6F24)^.Rates[G5514^[X, Y]] :=
                  GFX.Proc6_0F53(100, PActorRates20(G6F24)^.Rates[G5514^[X, Y]] + 50);
                42: HAUS.Proc9_0A54(87, G5514^[X, Y], 0, 0, 0, 0, 0, Y, X, 1);
                36: Proc20_10C6(Y, X);
                30: Proc20_10C6(Y, X);
                20: Proc20_10C6(Y, X);
                10: Proc20_10C6(Y, X);
                3: GFX.Proc6_185D(X, Y, 160, 1, 1);
                2: ANIM.Proc17_2D2A(Y, X);
                1: Proc20_0026(Y, X, MapTileMid^[X, Y] - 4);
              end;
          2:
            if MapTileMid^[X, Y] in [121..124] then
              case Delay of
                25: Proc20_0026(Y, X, MapTileMid^[X, Y] + 2);
                24: GFX.Proc6_185D(X, Y, 160, 1, 0);
                23: PActorRates20(G6F24)^.Rates[G5514^[X, Y]] :=
                  GFX.Proc6_0F53(100, PActorRates20(G6F24)^.Rates[G5514^[X, Y]] + 30);
                20: HAUS.Proc9_0A54(89, G5514^[X, Y], 0, 0, 0, 0, 0, Y, X, 1);
                2: GFX.Proc6_185D(X, Y, 160, 1, 1);
                1: Proc20_0026(Y, X, MapTileMid^[X, Y] - 2);
              end;
        end;
        if Delay <= 0 then Used := 0 else Dec(Delay);
      end;
end;

{$F-}
{ ADDRESS: MAIN 0x001419d2 }
procedure Proc20_19D2(Actor: Byte; Kind: ShortInt; Y, X: Integer);
begin
  case Kind of
    0: HAUS.Proc9_0A54($21, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    3: Proc17_0324(Y, X, 3);
    1: Proc20_1000(Y, X);
    2: HAUS.Proc9_0A54($2F, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    4: HAUS.Proc9_0A54($30, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    5: begin end;
    6: HAUS.Proc9_0A54($18, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    7: HAUS.Proc9_0A54($19, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    8: Proc20_1000(Y, X);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00141b31 }
procedure Proc20_1B31(Actor: Byte; Kind: ShortInt; Y, X: Integer);
type
  TActorValues20 = packed record
    Pad0: array[0..$2E] of Byte;
    Rates: array[0..8] of Byte;
  end;
  PActorValues20 = ^TActorValues20;
begin
  PActorValues20(G6F24)^.Rates[Actor] :=
    GFX.Proc6_0F19(0, PActorValues20(G6F24)^.Rates[Actor] - 50);
  case Kind of
    0: HAUS.Proc9_0A54($1B, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    3: HAUS.Proc9_0A54($20, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    1: HAUS.Proc9_0A54($1D, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    2: HAUS.Proc9_0A54($3E, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    4: HAUS.Proc9_0A54($3F, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    5: HAUS.Proc9_0A54($40, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    6: HAUS.Proc9_0A54($1E, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    7: HAUS.Proc9_0A54($1F, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
    8: HAUS.Proc9_0A54($41, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00141d5e }
procedure Proc20_1D5E(Actor: Byte; Kind: ShortInt; Y, X: Integer; Delay: Word);
type
  TAmount20 = packed record
    Pad0: array[0..$221] of Byte;
    Amount: LongInt;
    Tail: array[0..11] of Byte;
  end;
  TAmounts20 = array[0..0] of TAmount20;
  PAmounts20 = ^TAmounts20;
var
  I: Integer;
  Done: Boolean;
  Buffer5: PSlots5 absolute MAP.G705A;
  Coord: LongInt absolute X;
begin
  { Preserve LongInt/Byte arguments while the shared declaration uses Words. }
  asm
    mov al, Kind
    cbw
    imul ax, ax, $232
    les di, dword ptr MAP.G65BC
    add di, ax
    mov ax, es:[di+$222]
    mov dx, es:[di+$224]
    not dx
    neg ax
    sbb dx, -1
    push dx
    push ax
    mov al, Actor
    push ax
    call SEG15.Proc15_01E7
  end;
  if Actor = 1 then
  begin
    GELD.Proc14_1419(106, -PAmounts20(G65BC)^[Kind].Amount, @GELD.PFar14L(G6F04)^);
    GELD.Proc14_2617(GELD.PFar14L(G6F04)^);
    asm
      push Y
      push X
      mov al, Kind
      cbw
      imul ax, ax, $232
      les di, dword ptr MAP.G65BC
      add di, ax
      push word ptr es:[di+$224]
      push word ptr es:[di+$222]
      call ANIM.Proc17_0153
    end;
  end;
  if Random(100) < 30 then
  begin
    if Random(100) < 50 then
      HAUS.Proc9_0A54(28, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0)
    else
      Proc20_1B31(Actor, Kind, Y, X);
  end
  else
  begin
    I := 1;
    Done := False;
    while (I <= 5) and (not Done) do
    begin
      if Buffer5^[I].Used = 0 then
      begin
        Done := True;
        Buffer5^[I].B0 := Actor;
        Buffer5^[I].B1 := G5514^[X, Y];
        Buffer5^[I].Actor := Kind;
        Buffer5^[I].Location := Coord;
        Buffer5^[I].W7 := Delay;
        Buffer5^[I].Used := 1;
      end;
      Inc(I);
    end;
    if not Done then
      HAUS.Proc9_0A54(28, Actor, G5514^[X, Y], 0, 0, 0, 0, Y, X, 0)
    else
      Proc20_19D2(Actor, Kind, Y, X);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00141f65 }
procedure Proc20_1F65(Actor: Byte; Kind: ShortInt; Y, X: Integer);
type
  TRequestCost20 = packed record
    Pad0: array[0..$221] of Byte;
    Amount: LongInt;
    Allowed: array[0..5] of Word;
  end;
  TRequestCosts20 = array[0..0] of TRequestCost20;
  PRequestCosts20 = ^TRequestCosts20;
  TRequestRule20 = packed record
    Pad0: array[0..9] of Byte;
    WA: Word;
    Tail: array[0..7] of Byte;
  end;
  TRequestRules20 = array[0..0] of TRequestRule20;
  PRequestRules20 = ^TRequestRules20;
var
  I: Integer;
  Coord: GFX.TCoord6;
begin
  if not GFX.Proc6_1FC2(Y, X) then
    GFX.Proc6_232D(22)
  else if G5514^[X, Y] = Actor then
    GFX.Proc6_232D(25)
  else if (Actor = 1) and
    (PRequestCosts20(G65BC)^[Kind].Amount > SEG15.Proc15_0191(Actor)) then
    GFX.Proc6_232D(14)
  else
    case Kind of
      0:
        if not (MapTileMid^[X, Y] in DataVal.Set1358) then
        begin
          I := 0;
          while I <= 5 do
          begin
            if MapTileMid^[X, Y] = PRequestCosts20(G65BC)^[Kind].Allowed[I] then
            begin
              I := 5;
              GFX.Proc6_154C(Y, X, Coord);
              Proc20_1D5E(Actor, Kind, Coord.Y, Coord.X, 120);
            end;
            Inc(I);
          end;
          if I = 5 then GFX.Proc6_232D(26);
        end
        else GFX.Proc6_232D(26);
      3:
        if (MapTileC^[X, Y] = 16) and (MapTileA^[X, Y] = 2) then
          Proc20_1D5E(Actor, Kind, Y, X, 120)
        else GFX.Proc6_232D(26);
      1:
        if not (MapTileMid^[X, Y] in DataVal.Set1358) then
        begin
          GFX.Proc6_154C(Y, X, Coord);
          Proc20_1D5E(Actor, Kind, Coord.Y, Coord.X, 10);
        end
        else GFX.Proc6_232D(26);
      2:
        if not (MapTileMid^[X, Y] in DataVal.Set1358) then
        begin
          GFX.Proc6_154C(Y, X, Coord);
          Proc20_1D5E(Actor, Kind, Coord.Y, Coord.X, 90);
        end
        else GFX.Proc6_232D(26);
      4:
        if not (MapTileMid^[X, Y] in DataVal.Set1358) then
        begin
          GFX.Proc6_154C(Y, X, Coord);
          Proc20_1D5E(Actor, Kind, Coord.Y, Coord.X, 90);
        end
        else GFX.Proc6_232D(26);
      5:
        if not (MapTileMid^[X, Y] in DataVal.Set1358) then
        begin
          if PRequestRules20(G7372)^[MapTileMid^[X, Y]].WA = 9 then
          begin
            GFX.Proc6_154C(Y, X, Coord);
            Proc20_1D5E(Actor, Kind, Coord.Y, Coord.X, 90);
          end
          else GFX.Proc6_232D(26);
        end
        else GFX.Proc6_232D(26);
      6:
        if MapTileMid^[X, Y] = 31 then
          Proc20_1D5E(Actor, Kind, Y, X, 10)
        else GFX.Proc6_232D(26);
      7:
        if not (MapTileMid^[X, Y] in DataVal.Set1358) then
          Proc20_1D5E(Actor, Kind, Y, X, 10)
        else GFX.Proc6_232D(26);
      8:
        if (MapTileA^[X, Y] >= 10) and (MapTileA^[X, Y] <= 58) then
          Proc20_1D5E(Actor, Kind, Y, X, 10)
        else GFX.Proc6_232D(26);
    end;
end;

{ ADDRESS: MAIN 0x0014232f }
procedure Proc20_232F(var F: File);
{$I-}
var
  Padding: array[0..349] of Byte;
  Buffer5: Pointer absolute MAP.G705A;
  Buffer3: Pointer absolute MAP.G705E;
begin
  BlockWrite(F, Buffer5^, $32);
  FillChar(Padding, SizeOf(Padding), 0);
  BlockWrite(F, Padding, SizeOf(Padding));
  BlockWrite(F, G7050, 4);
  BlockWrite(F, G7054, 1);
  BlockWrite(F, G7056, 4);
  BlockWrite(F, Buffer3^, $18);
end;
{$I+}

{ ADDRESS: MAIN 0x001423c9 }
procedure Proc20_23C9(var F: File);
{$I-}
var
  Padding: array[0..349] of Byte;
  Buffer5: Pointer absolute MAP.G705A;
  Buffer3: Pointer absolute MAP.G705E;
begin
  BlockRead(F, Buffer5^, $32);
  BlockRead(F, Padding, SizeOf(Padding));
  BlockRead(F, G7050, 4);
  BlockRead(F, G7054, 1);
  BlockRead(F, G7056, 4);
  BlockRead(F, Buffer3^, $18);
end;
{$I+}

{ ADDRESS: MAIN 0x00142453 }
procedure Proc20_2453;
var R: Word;
begin
  if DataVal.Pair0060[2] <> 0 then
  begin
    MAP.P6334 := A0;
    PWaveState20(@MAP.TileAnchorB)^.StereoVolume :=
      MAP.P6334 * $28F + (MAP.P6334 * $28F) * $10000;
    R := waveOutSetVolume(0, PWaveState20(@MAP.TileAnchorB)^.StereoVolume);
  end;
end;

{ ADDRESS: MAIN 0x001424bc }
procedure Proc20_24BC;
var R: Word;
    X: LongInt;
begin
  if DataVal.Pair0060[2] <> 0 then
  begin
    PWaveState20(@MAP.TileAnchorB)^.StereoVolume :=
      MAP.L6338 * $28F + (MAP.L6338 * $28F) * $10000;
    R := waveOutSetVolume(0, PWaveState20(@MAP.TileAnchorB)^.StereoVolume);
  end;
end;

{ ADDRESS: MAIN 0x00142518 }
procedure Proc20_2518;
begin
  if (DataVal.Pair0060[2] <> 0) and PWaveState20(@MAP.TileAnchorB)^.Active then
  begin
    WaveMix8(PWaveState20(@MAP.TileAnchorB)^.MixSession, 0, 0, 1);
    PWaveState20(@MAP.TileAnchorB)^.Active :=
      WaveMixActivate(PWaveState20(@MAP.TileAnchorB)^.MixSession, 0) <> 0;
  end;
end;

{ ADDRESS: MAIN 0x0014254f }
procedure Proc20_254F;
begin
  if (DataVal.Pair0060[2] <> 0) and not PWaveState20(@MAP.TileAnchorB)^.Active then
    PWaveState20(@MAP.TileAnchorB)^.Active :=
      WaveMixActivate(PWaveState20(@MAP.TileAnchorB)^.MixSession, 1) = 0;
end;

{ ADDRESS: MAIN 0x00142577 }
procedure Proc20_2577;
label Done;
var
  I: Integer;
  { Saved volume is the LongInt at native 6340, inside MAP.Pad633C. }
begin
  if DataVal.Pair0060[2] <> 0 then
  begin
    Proc20_2453(PLong20(@MAP.Pad633C[4])^);
    if PWaveState20(@MAP.TileAnchorB)^.MixSession = 0 then goto Done;
      WaveMix8(PWaveState20(@MAP.TileAnchorB)^.MixSession, 0, 0, 1);
      for I := 1 to 42 do
        if PWaveState20(@MAP.TileAnchorB)^.Waves[I] <> 0 then
          WaveMixFree(PWaveState20(@MAP.TileAnchorB)^.MixSession,
            PWaveState20(@MAP.TileAnchorB)^.Waves[I]);
      WaveMixClose(PWaveState20(@MAP.TileAnchorB)^.MixSession);
Done:
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00142824 }
function Proc20_2824(Index: Byte): string;
type
  { shortcut: read-only directory views; name fields when startup is recovered. }
  PDirectory20 = ^string;
var
  Name: string;
begin
  case Index of
    1: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'waal.wav';
    2: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'chikli8b.wav';
    3: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'hupe.wav';
    4: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'hupe3.wav';
    5: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'abris18b.wav';
    6: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'elektriz.wav';
    7: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'loewe8b.wav';
    8: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'butthi8b.wav';
    9: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'buttmi8b.wav';
    10: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'buttlo8b.wav';
    11: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'clicla8b.wav';
    12: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'duck8b.wav';
    13: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'auf8b.wav';
    14: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'zu8b.wav';
    15: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'bike38b.wav';
    16: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'brandung.wav';
    17: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'strasb8b.wav';
    18: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'brems8b.wav';
    19: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'hammer.wav';
    20: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'aukha8b.wav';
    21: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'crashku1.wav';
    22: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'exploku1.wav';
    23: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'exploku2.wav';
    24: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'fliegst2.wav';
    25: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'elefant.wav';
    26: Name := PDirectory20(@MAP.TileAnchorA[$274])^ + 'zum1.wav';
    27: Name := PDirectory20(@MAP.TileAnchorA[$274])^ + 'zum2.wav';
    28: Name := PDirectory20(@MAP.TileAnchorA[$274])^ + 'zum3.wav';
    29: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'hublop8b.wav';
    30: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'klaerku.wav';
    31: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'klonga8b.wav';
    32: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'kranku.wav';
    33: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'kreisse.wav';
    34: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'moew2.wav';
    35: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'nebel48b.wav';
    36: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'newskurz.wav';
    37: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'payedit2.wav';
    38: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'pressl.wav';
    39: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'saege.wav';
    40: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'putt.wav';
    41: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'hole-in.wav';
    42: Name := PDirectory20(@MAP.TileAnchorA[$150])^ + 'disco.wav';
  end;
  Proc20_2824 := Name;
end;
{$F+}

{ ADDRESS: MAIN 0x00142f5e }
procedure Proc20_2F5E;
type
  TInfo20 = packed record
    Size: Word;
    Data: array[0..17] of Byte;
  end;
  TConfig20 = packed record
    Size: Word;
    L2: LongInt;
    W6, W8: Word;
  end;
  TLoaded20 = array[1..42] of Boolean;
var
  Info: TInfo20;
  Config: TConfig20;
  Error, I: Word;
  { Native unused frame region; original declaration is unresolved. }
  Reserved: array[0..513] of Byte;
  Result: Word;
  FileName: array[0..101] of Char;
  Wave: TWaveState20 absolute MAP.TileAnchorB;
  Loaded: TLoaded20 absolute Pad3E24;
begin
  if DataVal.Pair0060[2] <> 0 then
  begin
    Result := waveOutGetVolume(0, @Wave.StereoVolume);
    MAP.P6334 := (Wave.StereoVolume and $FFFF) div $28F;
    MAP.L6338 := MAP.P6334;
    PLong20(@MAP.Pad633C[4])^ := MAP.P6334;
    PLong20(@MAP.P6330)^ := MAP.P6334;
    FillChar(Wave.Waves[1], 168, 0);
    Wave.MixSession := 0;
    Info.Size := 20;
    if WaveMix14(@Info) <> 0 then
      MessageBeep($FFFF);
    Config.Size := 10;
    Config.L2 := 1;
    Config.W6 := 1;
    Wave.MixSession := WaveMix15(@Config);
    for I := 1 to 42 do
    begin
      StrPCopy(@FileName[0], Proc20_2824(Byte(I)));
      Wave.Waves[I] := WaveMix5(Wave.MixSession, @FileName[0], 0, 0, 1);
      Loaded[I] := Wave.Waves[I] <> 0;
      PFlags20(@MAP.SwapP22A)^[I] := 0;
    end;
    Error := WaveMix6(Wave.MixSession, 0, 0, 1);
    if Error <> 0 then
    begin
      MessageBeep($FFFF);
      MessageBeep($FFFF);
    end;
    Wave.Active := False;
    Proc20_254F;
  end;
end;

{ ADDRESS: MAIN 0x001430b6 }
procedure Proc20_30B6;
label Done;
var
  P: TPlay20;
begin
  if DataVal.Pair0060[2] = 0 then goto Done;
  if DataVal.Pair0060[1] <> 0 then
  begin
    if A0 = $2B then A0 := 3;
    if A0 = $2C then A0 := 2;
    if PFlags20(@MAP.SwapP22A)^[A0] = 0 then
    begin
      P.W0 := SizeOf(TPlay20);
      P.W2 := PWaveState20(@MAP.TileAnchorB)^.MixSession;
      P.W10 := 0;
      P.W12 := 2;
      P.W14 := 0;
      P.W16 := 0;
      P.W4 := 0;
      P.L6 := PWaveState20(@MAP.TileAnchorB)^.Waves[A0];
      WaveMixPlay(P);
      PFlags20(@MAP.SwapP22A)^[A0] := PDelay20(@W3DCE)^[A0];
    end;
  end;
Done:
end;

{ ADDRESS: MAIN 0x00143145 }
procedure Proc20_3145;
begin
  { Native callback intentionally has no operations. }
end;

{ ADDRESS: MAIN 0x0014314c }
procedure Proc20_314C;
begin
  { Native callback intentionally has no operations. }
end;

procedure ResetGlobals20;
var
  L7050: LongInt absolute G7050;
begin
  L7050 := 0;
  G7054 := DataVal.Pair0070[2];
end;

procedure SoundTarget20(A, B, C: Word);
begin
end;
{ Synthetic CallersInit20 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
