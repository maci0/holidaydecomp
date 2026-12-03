unit SOUND;
{ Reconstructed scaffold, holiday.exe code segment 20 (12626 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: wav bank (butt*.wav, brandung.wav and more).
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses SysUtils, MMSystem, CREDIT;

type
  TRec20Slot = packed record
    Kind: Byte;
    case Byte of
      0: (Location: LongInt; W5: Word; Used: Byte);
      1: (W1, W3: Word);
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
  TWaveMixPlayParams = packed record
    Size, MixSession, Channel: Word;
    Wave: LongInt;
    NotifyWindow: Word;
    Flags: LongInt;
    Loops: Word;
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
procedure QueueBuildingSpecialEvent(Position: LongInt; Code: Byte);
procedure ReplaceActorOwnershipGridValue(A0, A1: Byte);
procedure SetBuildingFootprintOwner(Position: LongInt; Actor: Byte);
procedure DispatchBuildingChoiceForActor(Code, Actor: Byte);
procedure BeginKind43To45AreaEffect(var A0);
procedure FinishKind43To45AreaEffect;
procedure ClearActorOwnedMapObjects(Actor: Byte);
procedure ApplyLowTerrainDamage;
procedure CreditLowTerrainDamageCompensation;
procedure InitializeRandomTileDamageEvent;
procedure ApplyRandomTileDamageBatch;
procedure CreditRandomTileDamageCompensation;
procedure ShortenKind5SabotageCountdown(Location: LongInt);
function HasSabotageKindAtPosition(Location: LongInt; Kind: Byte): Boolean;
procedure AllocateSabotageAndBuildingEventBuffers;
procedure FreeSabotageBuffer;
procedure AdvanceSabotageAndBuildingEvents;
procedure RequestSabotageAtTile(Actor: Byte; Kind: ShortInt; Y, X: Integer);
procedure WriteSoundEventState(var StateFile: File);
procedure ReadSoundEventState(var StateFile: File);
procedure SetWaveOutputVolume(A0: LongInt);
procedure ApplyNewsVolume(A0, A1: Word);
procedure DeactivateWaveMixer;
procedure ActivateWaveMixer;
procedure ShutdownWaveMixer;
procedure InitializeWaveMixer;
procedure PlaySoundEffect(A0: Word);
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
procedure ResetGlobals20;
procedure SoundTarget20(A, B, C: Word);
var
  W3DCE: Word absolute CREDIT.Cell3DCE;
  Pad3E24: array[0..41] of Byte absolute CREDIT.Cell3E24;

implementation

uses WinProcs, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, GFX, MONITOR, DARSTELL,
  SCHLUSS, GELDMENU, SEG15, ANIM, BAUEN, MAP, UEMAP2;

{ Native WAVEMIX imports; function names are descriptive. }
function WaveMixActivate(Session, Active: Word): Word; far;
  external 'WAVEMIX' index 4;
function WaveMixPlay(var P: TWaveMixPlayParams): Word; far;
  external 'WAVEMIX' index 7;
function WaveMixFreeWave(Session: Word; Wave: LongInt): Word; far;
  external 'WAVEMIX' index 10;
function WaveMixCloseSession(Session: Word): Word; far;
  external 'WAVEMIX' index 11;
function WaveMixFlushChannel(A, B, C, D: Word): Word; far;
  external 'WAVEMIX' index 8;
function WaveMixCloseChannel(A, B, C, D: Word): Word; far;
  external 'WAVEMIX' index 9;
function WaveMixGetInfo(Info: Pointer): Word; far;
  external 'WAVEMIX' index 14;
function WaveMixConfigureInit(Config: Pointer): Word; far;
  external 'WAVEMIX' index 15;
function WaveMixOpenWave(Session: Word; Name: PChar; A, B, C: Word): LongInt; far;
  external 'WAVEMIX' index 5;
function WaveMixOpenChannel(A, B, C, D: Word): Word; far;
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
function PackedMapPositionsEqual(A, B: LongInt): Boolean;
var
  Left: TFar4_20 absolute A;
  Right: TFar4_20 absolute B;
begin
  PackedMapPositionsEqual := (Left.Lo = Right.Lo) and (Left.Hi = Right.Hi);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00140026 }
procedure ReplaceBuildingFootprintKind(Y, X: Word; Kind: Byte);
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
          ANIM.RemoveActorSlot(K);
    122, 121:
      for K := 47 to Integer(HighMark17) do
        if MAP.PSlotArrF17(Slots)^[K].B17 in [65] then
          ANIM.RemoveActorSlot(K);
  end;
  Node := PNode20(SEG15.FindClassifiedNodeAtPoint(Y, X));
  for I := Byte(X) to Byte(PShapes20(Sel10Board)^[Kind].Width + X - 1) do
    for J := Byte(Y) to Byte(PShapes20(Sel10Board)^[Kind].Height + Y - 1) do
      StructureTileKindMap^[I, J] := Kind;
  Node^.Kind := Kind;
  if Kind in DATEN.Set1418 then
  begin
    with Node^ do
    begin
      Region := PRegion20(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(X, Y)));
      Amount := GFX.MinInt32(PRules20(G7372)^[Kind].Capacity, Region^.Available);
      Percent := Amount * 100 div PRules20(G7372)^[Kind].Capacity;
    end;
  end
  else if Kind in DATEN.Set1438 then
  begin
    with Node^ do
    begin
      Amount := 0;
      Percent := 0;
    end;
  end;
  DARSTELL.RedrawMapRect(X, Y, PShapes20(Sel10Board)^[Kind].Width + X - 1,
    PShapes20(Sel10Board)^[Kind].Height + Y - 1);
  UEMAP2.RefreshOverviewChangedArea(X, Y, PShapes20(Sel10Board)^[Kind].Width + X - 1,
    PShapes20(Sel10Board)^[Kind].Height + Y - 1, @PChar(OverviewMapFormPtr)^);
end;
{$F+}

{ ADDRESS: MAIN 0x001402ad }
procedure QueueBuildingSpecialEvent(Position: LongInt; Code: Byte);
var
  I: Integer;
  Flag: Byte;
  P705E: PRec20Arr absolute G705E;
begin
  I := 1;
  Flag := 0;
  while (I <= 3) and (Flag = 0) do
  begin
    with P705E^[I] do
      if Used = 0 then
      begin
        Flag := 1;
        Location := Position;
        Used := 1;
        case Code of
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
    Inc(I);
  end;
end;

{ ADDRESS: MAIN 0x00140346 }
procedure ReplaceActorOwnershipGridValue(A0, A1: Byte);
var
  I, J: Byte;
begin
  for I := 0 to $FA do
    for J := 0 to $FA do
      if MAP.TileOwnerIdMap^[I, J] = A0 then
        MAP.TileOwnerIdMap^[I, J] := A1;
  SCHIRM.RedrawMainMap(@PChar(MAP.MainScreenFormPtr)^);
  UEMAP2.RefreshOverviewChangedArea(1, 1, $F9, $F9, @PChar(MAP.OverviewMapFormPtr)^);
end;

{ ADDRESS: MAIN 0x001403ca }
procedure SetBuildingFootprintOwner(Position: LongInt; Actor: Byte);
type
  TNode20 = packed record
    Pad0: array[0..6] of Byte;
    Kind: Byte;
  end;
  PNode20 = ^TNode20;
  TShape20 = packed record
    Pad0: array[0..5] of Byte;
    Width, Height: Word;
    PadA: array[0..5] of Byte;
  end;
  TShapes20 = array[0..255] of TShape20;
  PShapes20 = ^TShapes20;
var
  I, J: Byte;
  Coord: TFar4_20 absolute Position;
begin
  if StructureTileKindMap^[Coord.Lo, Coord.Hi] = 31 then
  begin
    with PNode20(SEG15.FindPlacementContainingPoint(Coord.Hi, Coord.Lo))^ do
    begin
      for I := Byte(Coord.Lo) to Byte(PShapes20(Sel10Board)^[Kind].Width + Coord.Lo - 1) do
        for J := Byte(Coord.Hi) to Byte(PShapes20(Sel10Board)^[Kind].Height + Coord.Hi - 1) do
          TileOwnerIdMap^[I, J] := Actor;
      DARSTELL.RedrawMapRect(Coord.Lo, Coord.Hi,
        PShapes20(Sel10Board)^[Kind].Width + Coord.Lo - 1,
        PShapes20(Sel10Board)^[Kind].Height + Coord.Hi - 1);
      UEMAP2.RefreshOverviewChangedArea(Coord.Lo, Coord.Hi,
        PShapes20(Sel10Board)^[Kind].Width + Coord.Lo - 1,
        PShapes20(Sel10Board)^[Kind].Height + Coord.Hi - 1, @PChar(OverviewMapFormPtr)^);
    end;
  end
  else if StructureTileKindMap^[Coord.Lo, Coord.Hi] <> $FF then
  begin
    for I := Byte(Coord.Lo) to Byte(PShapes20(Sel10Board)^[StructureTileKindMap^[Coord.Lo, Coord.Hi]].Width
      + Coord.Lo - 1) do
      for J := Byte(Coord.Hi) to Byte(PShapes20(Sel10Board)^[StructureTileKindMap^[Coord.Lo, Coord.Hi]]
        .Height + Coord.Hi - 1) do
        TileOwnerIdMap^[I, J] := Actor;
    DARSTELL.RedrawMapRect(Coord.Lo, Coord.Hi,
      PShapes20(Sel10Board)^[StructureTileKindMap^[Coord.Lo, Coord.Hi]].Width + Coord.Lo - 1,
      PShapes20(Sel10Board)^[StructureTileKindMap^[Coord.Lo, Coord.Hi]].Height + Coord.Hi - 1);
    UEMAP2.RefreshOverviewChangedArea(Coord.Lo, Coord.Hi,
      PShapes20(Sel10Board)^[StructureTileKindMap^[Coord.Lo, Coord.Hi]].Width + Coord.Lo - 1,
      PShapes20(Sel10Board)^[StructureTileKindMap^[Coord.Lo, Coord.Hi]].Height + Coord.Hi - 1,
        @PChar(OverviewMapFormPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00140691 }
procedure DispatchBuildingChoiceForActor(Code, Actor: Byte);
begin
  case Actor of
    0:
      begin
        AddBuildMenuChoice(Code, BAUMENU.TBuildHit3(BuildMenuFormPtr^));
        case Code of
          $60, $64, $68:
            begin
              AddBuildingToMatchingChoices(Code);
              AddBuildingToMatchingChoices(Code + 1);
              AddBuildingToMatchingChoices(Code + 2);
              AddBuildingToMatchingChoices(Code + 3);
            end;
          $2C, $2E, $30, $32:
            begin
              AddBuildingToMatchingChoices(Code);
              AddBuildingToMatchingChoices(Code + 1);
            end;
        else
          AddBuildingToMatchingChoices(Code);
        end;
      end;
    1:
      AddBuildMenuChoice(Code, BAUMENU.TBuildHit3(BuildMenuFormPtr^));
    2, 3, 4, 5, 6, 7:
      AssignActorBuildingChoice(Code, Actor);
  end;
end;

{ ADDRESS: MAIN 0x0014074d }
procedure BeginKind43To45AreaEffect(var A0);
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
    if (DUMMY.ReadBoundedTerrainBaseKind(Coord.X, Coord.Y) = 2) and
      (DUMMY.ReadBoundedTerrainSlopeKind(Coord.X, Coord.Y) = 16) and
      ((DUMMY.ReadBoundedTerrainBaseKind(Coord.X + 2, Coord.Y) = 0) or
       (DUMMY.ReadBoundedTerrainBaseKind(Coord.X - 2, Coord.Y) = 0) or
       (DUMMY.ReadBoundedTerrainBaseKind(Coord.X, Coord.Y + 2) = 0) or
       (DUMMY.ReadBoundedTerrainBaseKind(Coord.X, Coord.Y - 2) = 0)) then
    begin
      I := 1000;
      for J := 0 to 50 do
      begin
        Next.X := Coord.X + Random(3) - 1;
        Next.Y := Coord.Y + Random(3) - 1;
        if (DUMMY.ReadBoundedTerrainBaseKind(Next.X, Next.Y) = 2) and
          (DUMMY.ReadBoundedTerrainSlopeKind(Next.X, Next.Y) = 16) then
        begin
          Coord := Next;
          if not ANIM.HasAnyActorAtTile(Coord.Y, Coord.X) then
            case Random(3) of
              0: ANIM.SpawnActorAtPosition(MAP.PLong22(@Coord)^, 43);
              1: ANIM.SpawnActorAtPosition(MAP.PLong22(@Coord)^, 44);
              2: ANIM.SpawnActorAtPosition(MAP.PLong22(@Coord)^, 45);
            end;
        end;
      end;
    end;
  end;
  OutCoord := Coord;
  LastCoord := OutCoord;
  G7054 := DATEN.Pair0070[2];
  L7050 := ABRECHNE.ComputeActorPropertyValue(1) div 100;
  GFX.ScaleCoarseMapDiamondAndRedraw(OutCoord.X, OutCoord.Y, 50, 30, 0);
end;

{ ADDRESS: MAIN 0x00140915 }
procedure FinishKind43To45AreaEffect;
var
  I: Integer;
begin
  GFX.ScaleCoarseMapDiamondAndRedraw(G7056, G7058, 50, 30, 1);
  if G7054 <> 0 then
  begin
    SEG15.AdjustActorBalance(PLong20(@MAP.G7050)^, 1);
    GELDMENU.AddFinanceAccountValue($6A, PLong20(@MAP.G7050)^,
      GELDMENU.PFinanceWindowStateView(@PChar(MAP.FinanceMenuFormPtr)^));
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  end;
  for I := 47 to Integer(HighMark17) do
    if (Slots^[I].Kind = $2B) or (Slots^[I].Kind = $2C) or
      (Slots^[I].Kind = $2D) then
    begin
      ANIM.RemoveActorSlot(I);
      PrimaryActorTileStateMap^[Slots^[I].Coordinate0, Slots^[I].Coordinate1] := $FF;
    end;
end;

{ ADDRESS: MAIN 0x001409ea }
procedure ClearActorOwnedMapObjects(Actor: Byte);
var
  J, I, K: Integer;
  SavedFlag: Byte;
  Coord: Pointer absolute I;
begin
  SavedFlag := DATEN.Pair0060[1];
  DATEN.Pair0060[1] := 0;
  for I := 0 to 250 do
    for J := 0 to 250 do
      if (not (StructureTileKindMap^[I, J] in DATEN.Set1358) or
        ((TerrainBaseKindMap^[I, J] >= 10) and (TerrainBaseKindMap^[I, J] <= 58))) and
        (TileOwnerIdMap^[I, J] = Actor) then
      begin
        SEG15.DemolishTileOrBuilding(Coord, 0);
        if (PrimaryActorTileStateMap^[I, J] <> $FF) or (SecondaryActorTileStateMap^[I, J] <> $FF) then
          for K := 47 to Integer(HighMark17) do
            if (Slots^[K].Coordinate0 = Word(I)) and (Slots^[K].Coordinate1 = Word(J)) then
            begin
              ANIM.RemoveActorSlot(K);
              PrimaryActorTileStateMap^[I, J] := $FF;
              SecondaryActorTileStateMap^[I, J] := $FF;
            end;
      end;
  DATEN.Pair0060[1] := SavedFlag;
end;

{ ADDRESS: MAIN 0x00140b49 }
procedure ApplyLowTerrainDamage;
var
  J, I, K: Integer;
  Coord: Pointer absolute I;
  L7050: LongInt absolute MAP.G7050;
begin
  G7054 := DATEN.Pair0070[2];
  L7050 := 0;
  for I := 0 to 250 do
    for J := 0 to 250 do
      if not (StructureTileKindMap^[I, J] in DATEN.Set1358) then
      begin
        if GFX.GetMinCellHeight(I, J) <= 1 then
        begin
          if TileOwnerIdMap^[I, J] = 1 then
            L7050 := L7050 + GFX.PRecE16(G736E)^[StructureTileKindMap^[I, J]].A div 2;
          SEG15.DemolishTileOrBuilding(Coord, 0);
        end;
        if (GFX.GetMinCellHeight(I, J) <= 1) and
          ((PrimaryActorTileStateMap^[I, J] <> $FF) or (SecondaryActorTileStateMap^[I, J] <> $FF)) then
          for K := 47 to Integer(HighMark17) do
            if (Slots^[K].Coordinate0 = Word(I)) and (Slots^[K].Coordinate1 = Word(J)) then
            begin
              ANIM.RemoveActorSlot(K);
              PrimaryActorTileStateMap^[I, J] := $FF;
              SecondaryActorTileStateMap^[I, J] := $FF;
            end;
      end;
end;

{ ADDRESS: MAIN 0x00140cce }
procedure CreditLowTerrainDamageCompensation;
begin
  if G7054 <> 0 then
  begin
    SEG15.AdjustActorBalance(PLong20(@MAP.G7050)^, 1);
    GELDMENU.AddFinanceAccountValue($6A, PLong20(@MAP.G7050)^,
      GELDMENU.PFinanceWindowStateView(@PChar(MAP.FinanceMenuFormPtr)^));
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00140d09 }
procedure InitializeRandomTileDamageEvent;
var
  L7050: LongInt absolute G7050;
begin
  L7050 := 0;
  G7054 := DATEN.Pair0070[2];
end;

{ ADDRESS: MAIN 0x00140d1c }
procedure ApplyRandomTileDamageBatch;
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
    if not (StructureTileKindMap^[V1, V2] in Set1358) then
    begin
      if TileOwnerIdMap^[V1, V2] = 1 then
        L7050 := L7050 + PRecE16(G736E)^[StructureTileKindMap^[V1, V2]].A div 2;
      ClearTileActorsAndSpawnKind37(V2, V1);
      DemolishTileOrBuilding(P, 0);
    end;
  end;
end;

{ ADDRESS: MAIN 0x00140ddc }
procedure CreditRandomTileDamageCompensation;
begin
  if G7054 <> 0 then
  begin
    SEG15.AdjustActorBalance(PLong20(@MAP.G7050)^, 1);
    GELDMENU.AddFinanceAccountValue($6A, PLong20(@MAP.G7050)^,
      GELDMENU.PFinanceWindowStateView(@PChar(MAP.FinanceMenuFormPtr)^));
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00140e17 }
procedure ShortenKind5SabotageCountdown(Location: LongInt);
var
  I: Integer;
  Found: Boolean;
  Coord: TMapPoint;
  CoordValue: LongInt absolute Coord;
  Input: TFar4_20 absolute Location;
  Buffer5: PSlots5 absolute MAP.G705A;
begin
  if not (StructureTileKindMap^[Input.Lo, Input.Hi] in Set1358) then
    NormalizeMapPoint(Location, Coord)
  else
    CoordValue := Location;
  I := 1;
  Found := False;
  while (I <= 5) and not Found do
    if PackedMapPositionsEqual(Buffer5^[I].Location, CoordValue) and
      (Buffer5^[I].Actor = 5) then
      Found := True
    else
      Inc(I);
  if Found then
    Buffer5^[I].W7 := 1;
end;

{ ADDRESS: MAIN 0x00140ec8 }
function HasSabotageKindAtPosition(Location: LongInt; Kind: Byte): Boolean;
var
  I: Integer;
  Found: Boolean;
  Coord: TMapPoint;
  CoordValue: LongInt absolute Coord;
  Input: TFar4_20 absolute Location;
  Buffer5: PSlots5 absolute MAP.G705A;
begin
  if not (StructureTileKindMap^[Input.Lo, Input.Hi] in Set1358) then
    NormalizeMapPoint(Location, Coord)
  else
    CoordValue := Location;
  I := 1;
  Found := False;
  while (I <= 5) and not Found do
  begin
    if PackedMapPositionsEqual(Buffer5^[I].Location, CoordValue) and
      (Buffer5^[I].Actor = Kind) then
      Found := True;
    Inc(I);
  end;
  HasSabotageKindAtPosition := Found;
end;

{ ADDRESS: MAIN 0x00140f6c }
procedure AllocateSabotageAndBuildingEventBuffers;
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

{ ADDRESS: MAIN 0x00140fec }
procedure FreeSabotageBuffer;
var
  Buffer5: Pointer absolute MAP.G705A;
begin
  FreeMem(Buffer5, $32);
end;

{$F-}
{ ADDRESS: MAIN 0x00141000 }
procedure ClearSabotageTargetAtTile(Y, X: Integer);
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
  Kind := StructureTileKindMap^[X, Y];
  ClearTileActorsAndSpawnKind37(Y, X);
  DemolishTileOrBuilding(Coord, 0);
  ClearInitialObjectKinds(Y, X);
  if not (Kind in Set1358) then
    for J := X to PShapes20(Sel10Board)^[Kind].Width + X - 1 do
      for I := Y to PShapes20(Sel10Board)^[Kind].Height + Y - 1 do
        SpawnActorAtPosition(MAP.PLong22(@J)^, $DB);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001410c6 }
procedure SpawnOriginLinkedKind32To33Actors(Y, X: Integer);
var
  TargetY, TargetX, I: Integer;
  { The native call pushes Y:X as one stack LongInt. }
  XY: LongInt absolute X;
begin
  for I := 1 to 5 do
    if FindClearType2TileDistance(15, X, Y, X + 1, Y + 1, @TargetX, @TargetY) <> $FFFF then
      case Random(2) of
        0:
          if TrySpawnOriginLinkedActor(XY, TargetY, TargetX, $20) then
            Inc(PrimaryActorTileStateMap^[X, Y]);
        1:
          if TrySpawnOriginLinkedActor(XY, TargetY, TargetX, $21) then
            Inc(PrimaryActorTileStateMap^[X, Y]);
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x0014117e }
procedure AdvanceSabotageAndBuildingEvents;
type
  TEvent20 = packed record
    Actor, Owner: Byte;
    Kind: ShortInt;
    case Byte of
      0: (X, Y: Integer; Delay: Word; Used: Byte);
      { The native calls push Y:X as one LongInt. }
      1: (XY: LongInt);
  end;
  TEvents20 = array[1..5] of TEvent20;
  PEvents20 = ^TEvents20;
  TPhase20 = packed record
    Kind: Byte;
    case Byte of
      0: (X, Y: Integer; Delay: Word; Used: Byte);
      { The native calls push Y:X as one LongInt. }
      1: (XY: LongInt);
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
              120: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 1);
            end;
          3:
            case Delay of
              119: MONITOR.QueueNewsMessage(4, Actor, 0, 0, 0, XY, False);
              118: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 10, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 10, 1);
            end;
          1:
            case Delay of
              9: MONITOR.QueueNewsMessage(23, Actor, Owner, 0, 0, XY, False);
            end;
          2:
            case Delay of
              90: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 1);
            end;
          4:
            case Delay of
              90: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 1);
            end;
          5:
            case Delay of
              2: Delay := 1;
              1: MONITOR.QueueNewsMessage(66, Actor, 0, 0, 0, XY, False);
            end;
          6:
            case Delay of
              10:
                if StructureTileKindMap^[X, Y] = 31 then
                begin
                  Node := PEventNode20(SEG15.FindPlacementContainingPoint(Y, X));
                  with Node^ do
                    W5 := W5 + PEventRules20(G7372)^[Kind].W0;
                end
                else Delay := 0;
            end;
          7:
            case Delay of
              10: PActorRates20(G6F24)^.Rates[Owner] :=
                GFX.MaxInt32(0, PActorRates20(G6F24)^.Rates[Owner] - 50);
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
            case StructureTileKindMap^[X, Y] of
              111, 112: case Delay of
                55: ReplaceBuildingFootprintKind(Y, X, 112);
                54: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                53: PActorRates20(G6F24)^.Rates[TileOwnerIdMap^[X, Y]] :=
                  GFX.MinInt32(100, PActorRates20(G6F24)^.Rates[TileOwnerIdMap^[X, Y]] + 50);
                52: MONITOR.QueueNewsMessage(88, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                2: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                1: ReplaceBuildingFootprintKind(Y, X, 111);
              end;
            end;
          1:
            if StructureTileKindMap^[X, Y] in [113..120] then
              case Delay of
                56: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] + 4);
                55: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                54: SpawnOriginLinkedKind32To33Actors(Y, X);
                53: SpawnOriginLinkedKind32To33Actors(Y, X);
                52: SpawnOriginLinkedKind32To33Actors(Y, X);
                51: SpawnOriginLinkedKind32To33Actors(Y, X);
                50: SpawnOriginLinkedKind32To33Actors(Y, X);
                49: SpawnOriginLinkedKind32To33Actors(Y, X);
                43: PActorRates20(G6F24)^.Rates[TileOwnerIdMap^[X, Y]] :=
                  GFX.MinInt32(100, PActorRates20(G6F24)^.Rates[TileOwnerIdMap^[X, Y]] + 50);
                42: MONITOR.QueueNewsMessage(87, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                36: SpawnOriginLinkedKind32To33Actors(Y, X);
                30: SpawnOriginLinkedKind32To33Actors(Y, X);
                20: SpawnOriginLinkedKind32To33Actors(Y, X);
                10: SpawnOriginLinkedKind32To33Actors(Y, X);
                3: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                2: ANIM.RemoveOriginLinkedActors(Y, X);
                1: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] - 4);
              end;
          2:
            if StructureTileKindMap^[X, Y] in [121..124] then
              case Delay of
                25: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] + 2);
                24: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                23: PActorRates20(G6F24)^.Rates[TileOwnerIdMap^[X, Y]] :=
                  GFX.MinInt32(100, PActorRates20(G6F24)^.Rates[TileOwnerIdMap^[X, Y]] + 30);
                20: MONITOR.QueueNewsMessage(89, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                2: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                1: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] - 2);
              end;
        end;
        if Delay <= 0 then Used := 0 else Dec(Delay);
      end;
end;

{$F-}
{ ADDRESS: MAIN 0x001419d2 }
procedure ApplySuccessfulSabotageEffects(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt absolute X;
begin
  case Kind of
    0: MONITOR.QueueNewsMessage($21, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    3: SpawnActorAtPosition(MAP.PLong22(@X)^, 3);
    1: ClearSabotageTargetAtTile(Y, X);
    2: MONITOR.QueueNewsMessage($2F, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    4: MONITOR.QueueNewsMessage($30, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    5: begin end;
    6: MONITOR.QueueNewsMessage($18, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    7: MONITOR.QueueNewsMessage($19, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    8: ClearSabotageTargetAtTile(Y, X);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00141b31 }
procedure ApplyDetectedSabotagePenalty(Actor: Byte; Kind: ShortInt; Y, X: Integer);
type
  TActorValues20 = packed record
    Pad0: array[0..$2E] of Byte;
    Rates: array[0..8] of Byte;
  end;
  PActorValues20 = ^TActorValues20;
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt absolute X;
begin
  PActorValues20(G6F24)^.Rates[Actor] :=
    GFX.MaxInt32(0, PActorValues20(G6F24)^.Rates[Actor] - 50);
  case Kind of
    0: MONITOR.QueueNewsMessage($1B, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    3: MONITOR.QueueNewsMessage($20, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    1: MONITOR.QueueNewsMessage($1D, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    2: MONITOR.QueueNewsMessage($3E, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    4: MONITOR.QueueNewsMessage($3F, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    5: MONITOR.QueueNewsMessage($40, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    6: MONITOR.QueueNewsMessage($1E, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    7: MONITOR.QueueNewsMessage($1F, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    8: MONITOR.QueueNewsMessage($41, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00141d5e }
procedure ChargeAndAttemptSabotage(Actor: Byte; Kind: ShortInt; Y, X: Integer; Delay: Word);
type
  TAmount20 = packed record
    Pad0: array[0..$221] of Byte;
    Amount: LongInt;
    Tail: array[0..11] of Byte;
  end;
  TAmounts20 = array[0..0] of TAmount20;
  PAmounts20 = ^TAmounts20;
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt absolute X;
  I: Integer;
  Done: Boolean;
  Buffer5: PSlots5 absolute MAP.G705A;
  Coord: LongInt absolute X;
begin
  SEG15.AdjustActorBalance(-PAmounts20(G65BC)^[Kind].Amount, Actor);
  if Actor = 1 then
  begin
    GELDMENU.AddFinanceAccountValue(106, -PAmounts20(G65BC)^[Kind].Amount,
      @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(XY, PAmounts20(G65BC)^[Kind].Amount);
  end;
  if Random(100) < 30 then
  begin
    if Random(100) < 50 then
      MONITOR.QueueNewsMessage(28, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False)
    else
      ApplyDetectedSabotagePenalty(Actor, Kind, Y, X);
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
        Buffer5^[I].B1 := TileOwnerIdMap^[X, Y];
        Buffer5^[I].Actor := Kind;
        Buffer5^[I].Location := Coord;
        Buffer5^[I].W7 := Delay;
        Buffer5^[I].Used := 1;
      end;
      Inc(I);
    end;
    if not Done then
      MONITOR.QueueNewsMessage(28, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False)
    else
      ApplySuccessfulSabotageEffects(Actor, Kind, Y, X);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00141f65 }
procedure RequestSabotageAtTile(Actor: Byte; Kind: ShortInt; Y, X: Integer);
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
  Coord: GFX.TMapPoint;
begin
  if not GFX.IsValidPackedMapPoint(MAP.PLong22(@X)^) then
    GFX.ShowStatusMessage(22)
  else if TileOwnerIdMap^[X, Y] = Actor then
    GFX.ShowStatusMessage(25)
  else if (Actor = 1) and
    (PRequestCosts20(G65BC)^[Kind].Amount > SEG15.GetActorBalance(Actor)) then
    GFX.ShowStatusMessage(14)
  else
    case Kind of
      0:
        if not (StructureTileKindMap^[X, Y] in DATEN.Set1358) then
        begin
          I := 0;
          while I <= 5 do
          begin
            if StructureTileKindMap^[X, Y] = PRequestCosts20(G65BC)^[Kind].Allowed[I] then
            begin
              I := 5;
              GFX.NormalizeMapPoint(MAP.PLong22(@X)^, Coord);
              ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 120);
            end;
            Inc(I);
          end;
          if I = 5 then GFX.ShowStatusMessage(26);
        end
        else GFX.ShowStatusMessage(26);
      3:
        if (TerrainSlopeKindMap^[X, Y] = 16) and (TerrainBaseKindMap^[X, Y] = 2) then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 120)
        else GFX.ShowStatusMessage(26);
      1:
        if not (StructureTileKindMap^[X, Y] in DATEN.Set1358) then
        begin
          GFX.NormalizeMapPoint(MAP.PLong22(@X)^, Coord);
          ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 10);
        end
        else GFX.ShowStatusMessage(26);
      2:
        if not (StructureTileKindMap^[X, Y] in DATEN.Set1358) then
        begin
          GFX.NormalizeMapPoint(MAP.PLong22(@X)^, Coord);
          ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
        end
        else GFX.ShowStatusMessage(26);
      4:
        if not (StructureTileKindMap^[X, Y] in DATEN.Set1358) then
        begin
          GFX.NormalizeMapPoint(MAP.PLong22(@X)^, Coord);
          ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
        end
        else GFX.ShowStatusMessage(26);
      5:
        if not (StructureTileKindMap^[X, Y] in DATEN.Set1358) then
        begin
          if PRequestRules20(G7372)^[StructureTileKindMap^[X, Y]].WA = 9 then
          begin
            GFX.NormalizeMapPoint(MAP.PLong22(@X)^, Coord);
            ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
          end
          else GFX.ShowStatusMessage(26);
        end
        else GFX.ShowStatusMessage(26);
      6:
        if StructureTileKindMap^[X, Y] = 31 then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10)
        else GFX.ShowStatusMessage(26);
      7:
        if not (StructureTileKindMap^[X, Y] in DATEN.Set1358) then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10)
        else GFX.ShowStatusMessage(26);
      8:
        if (TerrainBaseKindMap^[X, Y] >= 10) and (TerrainBaseKindMap^[X, Y] <= 58) then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10)
        else GFX.ShowStatusMessage(26);
    end;
end;

{ ADDRESS: MAIN 0x0014232f }
procedure WriteSoundEventState(var StateFile: File);
{$I-}
var
  Padding: array[0..349] of Byte;
  Buffer5: Pointer absolute MAP.G705A;
  Buffer3: Pointer absolute MAP.G705E;
begin
  BlockWrite(StateFile, Buffer5^, $32);
  FillChar(Padding, SizeOf(Padding), 0);
  BlockWrite(StateFile, Padding, SizeOf(Padding));
  BlockWrite(StateFile, G7050, 4);
  BlockWrite(StateFile, G7054, 1);
  BlockWrite(StateFile, G7056, 4);
  BlockWrite(StateFile, Buffer3^, $18);
end;
{$I+}

{ ADDRESS: MAIN 0x001423c9 }
procedure ReadSoundEventState(var StateFile: File);
{$I-}
var
  Padding: array[0..349] of Byte;
  Buffer5: Pointer absolute MAP.G705A;
  Buffer3: Pointer absolute MAP.G705E;
begin
  BlockRead(StateFile, Buffer5^, $32);
  BlockRead(StateFile, Padding, SizeOf(Padding));
  BlockRead(StateFile, G7050, 4);
  BlockRead(StateFile, G7054, 1);
  BlockRead(StateFile, G7056, 4);
  BlockRead(StateFile, Buffer3^, $18);
end;
{$I+}

{ ADDRESS: MAIN 0x00142453 }
procedure SetWaveOutputVolume;
var R: Word;
begin
  if DATEN.Pair0060[2] <> 0 then
  begin
    MAP.WaveEffectsVolume := A0;
    PWaveState20(@MAP.TileAnchorB)^.StereoVolume :=
      MAP.WaveEffectsVolume * $28F + (MAP.WaveEffectsVolume * $28F) * $10000;
    R := waveOutSetVolume(0, PWaveState20(@MAP.TileAnchorB)^.StereoVolume);
  end;
end;

{ ADDRESS: MAIN 0x001424bc }
procedure ApplyNewsVolume;
var R: Word;
    X: LongInt;
begin
  if DATEN.Pair0060[2] <> 0 then
  begin
    PWaveState20(@MAP.TileAnchorB)^.StereoVolume :=
      MAP.NewsVolume * $28F + (MAP.NewsVolume * $28F) * $10000;
    R := waveOutSetVolume(0, PWaveState20(@MAP.TileAnchorB)^.StereoVolume);
  end;
end;

{ ADDRESS: MAIN 0x00142518 }
procedure DeactivateWaveMixer;
begin
  if (DATEN.Pair0060[2] <> 0) and PWaveState20(@MAP.TileAnchorB)^.Active then
  begin
    WaveMixFlushChannel(PWaveState20(@MAP.TileAnchorB)^.MixSession, 0, 0, 1);
    PWaveState20(@MAP.TileAnchorB)^.Active :=
      WaveMixActivate(PWaveState20(@MAP.TileAnchorB)^.MixSession, 0) <> 0;
  end;
end;

{ ADDRESS: MAIN 0x0014254f }
procedure ActivateWaveMixer;
begin
  if (DATEN.Pair0060[2] <> 0) and not PWaveState20(@MAP.TileAnchorB)^.Active then
    PWaveState20(@MAP.TileAnchorB)^.Active :=
      WaveMixActivate(PWaveState20(@MAP.TileAnchorB)^.MixSession, 1) = 0;
end;

{ ADDRESS: MAIN 0x00142577 }
procedure ShutdownWaveMixer;
label Done;
var
  I: Integer;
  { Saved volume is the LongInt at native 6340, inside MAP.Pad633C. }
begin
  if DATEN.Pair0060[2] <> 0 then
  begin
    SetWaveOutputVolume(PLong20(@MAP.Pad633C[4])^);
    if PWaveState20(@MAP.TileAnchorB)^.MixSession = 0 then goto Done;
      WaveMixCloseChannel(PWaveState20(@MAP.TileAnchorB)^.MixSession, 0, 0, 1);
      for I := 1 to 42 do
        if PWaveState20(@MAP.TileAnchorB)^.Waves[I] <> 0 then
          WaveMixFreeWave(PWaveState20(@MAP.TileAnchorB)^.MixSession,
            PWaveState20(@MAP.TileAnchorB)^.Waves[I]);
      WaveMixCloseSession(PWaveState20(@MAP.TileAnchorB)^.MixSession);
Done:
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00142824 }
function GetSoundEffectFilePath(Index: Byte): string;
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
    26: Name := PDirectory20(@MAP.SpeechDirectoryPaths[0])^ + 'zum1.wav';
    27: Name := PDirectory20(@MAP.SpeechDirectoryPaths[0])^ + 'zum2.wav';
    28: Name := PDirectory20(@MAP.SpeechDirectoryPaths[0])^ + 'zum3.wav';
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
  GetSoundEffectFilePath := Name;
end;
{$F+}

{ ADDRESS: MAIN 0x00142f5e }
procedure InitializeWaveMixer;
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
  if DATEN.Pair0060[2] <> 0 then
  begin
    Result := waveOutGetVolume(0, @Wave.StereoVolume);
    MAP.WaveEffectsVolume := (Wave.StereoVolume and $FFFF) div $28F;
    MAP.NewsVolume := MAP.WaveEffectsVolume;
    PLong20(@MAP.Pad633C[4])^ := MAP.WaveEffectsVolume;
    PLong20(@MAP.MidiVolumeBits)^ := MAP.WaveEffectsVolume;
    FillChar(Wave.Waves[1], 168, 0);
    Wave.MixSession := 0;
    Info.Size := 20;
    if WaveMixGetInfo(@Info) <> 0 then
      MessageBeep($FFFF);
    Config.Size := 10;
    Config.L2 := 1;
    Config.W6 := 1;
    Wave.MixSession := WaveMixConfigureInit(@Config);
    for I := 1 to 42 do
    begin
      StrPCopy(@FileName[0], GetSoundEffectFilePath(Byte(I)));
      Wave.Waves[I] := WaveMixOpenWave(Wave.MixSession, @FileName[0], 0, 0, 1);
      Loaded[I] := Wave.Waves[I] <> 0;
      PFlags20(@MAP.SwapP22A)^[I] := 0;
    end;
    Error := WaveMixOpenChannel(Wave.MixSession, 0, 0, 1);
    if Error <> 0 then
    begin
      MessageBeep($FFFF);
      MessageBeep($FFFF);
    end;
    Wave.Active := False;
    ActivateWaveMixer;
  end;
end;

{ ADDRESS: MAIN 0x001430b6 }
procedure PlaySoundEffect;
var
  P: TWaveMixPlayParams;
begin
  if (DATEN.Pair0060[2] <> 0) and (DATEN.Pair0060[1] <> 0) then
  begin
    if A0 = $2B then A0 := 3;
    if A0 = $2C then A0 := 2;
    if PFlags20(@MAP.SwapP22A)^[A0] = 0 then
    begin
      P.Size := SizeOf(TWaveMixPlayParams);
      P.MixSession := PWaveState20(@MAP.TileAnchorB)^.MixSession;
      P.NotifyWindow := 0;
      P.Flags := 2;
      P.Loops := 0;
      P.Channel := 0;
      P.Wave := PWaveState20(@MAP.TileAnchorB)^.Waves[A0];
      WaveMixPlay(P);
      PFlags20(@MAP.SwapP22A)^[A0] := PDelay20(@W3DCE)^[A0];
    end;
  end;
end;

{ ADDRESS: MAIN 0x00143145 }
procedure WriteStateHook;
begin
  { Native callback intentionally has no operations. }
end;

{ ADDRESS: MAIN 0x0014314c }
procedure ReadStateHook;
begin
  { Native callback intentionally has no operations. }
end;

procedure ResetGlobals20;
var
  L7050: LongInt absolute G7050;
begin
  L7050 := 0;
  G7054 := DATEN.Pair0070[2];
end;

procedure SoundTarget20(A, B, C: Word);
begin
end;
{ Synthetic CallersInit20 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
