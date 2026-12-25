unit SOUND;
{ Pascal reconstruction of German code segment 20 (12626 bytes).
  Role: sabotage, building and disaster events (oil spill, storm surge, earthquake);
  the German build also holds the wave mixer sound bank (butt*.wav, brandung.wav and more).
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses SysUtils, MMSystem, CREDIT;

const
  SabotageEventSlotCount = 5;
  BuildingEventSlotCount = 3;
  LowWordMask = $FFFF;
  DefaultMessageBeep = $FFFF;
type
  TBuildingEventSlot = packed record
    Kind: Byte;
    case Byte of
      0: (Location: LongInt; Delay: Word; Used: Byte);
      1: (LocationLowWord, LocationHighWord: Word);
  end;
  TBuildingEventSlots = array[1..BuildingEventSlotCount] of TBuildingEventSlot;
  PBuildingEventSlots = ^TBuildingEventSlots;
  TSabotageEventSlot = packed record
    InitiatingActor, TargetOwner, Kind: Byte;
    Location: LongInt;
    Delay: Word;
    Used: Byte;
  end;
  TSabotageEventSlots = array[1..SabotageEventSlotCount] of TSabotageEventSlot;
  PSabotageEventSlots = ^TSabotageEventSlots;
  TPackedMapPointWords = packed record
    X: Word;
    Y: Word;
  end;
  { 42 is MAP.SoundEffectCount; MAP is not visible in this interface. }
  TSoundReplayCountdownTable = array[1..42] of Word;
  PSoundReplayCountdownTable = ^TSoundReplayCountdownTable;
  TSoundReplayDelayTable = array[0..42] of Word;
  PSoundReplayDelayTable = ^TSoundReplayDelayTable;
  TWaveMixPlayParams = packed record
    Size, MixSession, Channel: Word;
    Wave: LongInt;
    NotifyWindow: Word;
    Flags: LongInt;
    Loops: Word;
  end;
  TWaveMixerPlaybackView = packed record
    ReplayCountdownTail: array[5..40] of Word;
    Waves: array[0..42] of LongInt; { Waves[0] overlaps countdowns 41..42; 1..MAP.SoundEffectCount used }
    MixSession: Word;
    Active: Boolean;
    UnusedAfterActive: Byte;
    StereoVolume: LongInt;
  end;
  PWaveMixerPlaybackView = ^TWaveMixerPlaybackView;
procedure QueueBuildingSpecialEvent(Position: LongInt; BuildingKind: Byte);
procedure ReplaceActorOwnershipGridValue(OldOwner, NewOwner: Byte);
procedure SetBuildingFootprintOwner(Position: LongInt; Actor: Byte);
procedure DispatchBuildingChoiceForActor(BuildingKind, Actor: Byte);
procedure BeginOilSpill(var OutputPosition);
procedure FinishOilSpill;
procedure ClearActorOwnedMapObjects(Actor: Byte);
procedure ApplyStormSurge;
procedure CreditStormSurgeCompensation;
procedure BeginEarthquake;
procedure ApplyEarthquakeDamageBatch;
procedure CreditEarthquakeCompensation;
procedure ShortenRunwaySoapCountdown(Location: LongInt);
function HasSabotageKindAtPosition(Location: LongInt; Kind: Byte): Boolean;
procedure AllocateSabotageAndBuildingEventBuffers;
procedure FreeSabotageBuffer;
procedure AdvanceSabotageAndBuildingEvents;
procedure RequestSabotageAtTile(Actor: Byte; Kind: ShortInt; Y, X: Integer);
procedure WriteSabotageAndBuildingEventState(var StateFile: file);
procedure ReadSabotageAndBuildingEventState(var StateFile: file);
{$IFNDEF ENGLISH}
procedure SetWaveOutputVolume(Volume: LongInt);
procedure ApplyNewsVolume(UnusedFirstWord, UnusedSecondWord: Word);
procedure DeactivateWaveMixer;
procedure ActivateWaveMixer;
procedure ShutdownWaveMixer;
procedure InitializeWaveMixer;
procedure PlaySoundEffect(EffectIndex: Word);
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}

var
  ReplayDelayTableBase: Word absolute CREDIT.{$IFDEF HD_WIN32}SoundReplayDelayBytes{$ELSE}SoundReplayDelayHeadBytes{$ENDIF};
  SoundLoadedFlags: array[0..41] of Byte absolute CREDIT.SoundLoadedFlagBytes;

implementation

{$IFDEF ENGLISH}
uses WINPROCS, DUMMY, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, GFX, MONITOR, DARSTELL,
  SCHLUSS, GELDMENU, WORLDOBJ, ANIM, BAUEN, MAP, UEMAP2;
{$ELSE}
uses WinProcs, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, GFX, MONITOR, DARSTELL,
  SCHLUSS, GELDMENU, WORLDOBJ, ANIM, BAUEN, MAP, UEMAP2;
{$ENDIF}

type
  TUnsignedFootprintRow = GFX.TFootprintView;
  TUnsignedFootprintTable = array[0..255] of TUnsignedFootprintRow;
  PUnsignedFootprintTable = ^TUnsignedFootprintTable;

{$IFNDEF ENGLISH}
{ Native WAVEMIX imports; function names are descriptive. }
const
  WaveMixFile = 1;
  WaveMixOpenAll = 1;
  WaveMixAll = 1;
function WaveMixActivate(Session, Active: Word): Word; far; external 'WAVEMIX' index 4;
function WaveMixPlay(var Params: TWaveMixPlayParams): Word; far; external 'WAVEMIX' index 7;
function WaveMixFreeWave(Session: Word; Wave: LongInt): Word; far; external 'WAVEMIX' index 10;
function WaveMixCloseSession(Session: Word): Word; far; external 'WAVEMIX' index 11;
function WaveMixFlushChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 8;
function WaveMixCloseChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 9;
function WaveMixGetInfo(Info: Pointer): Word; far; external 'WAVEMIX' index 14;
function WaveMixConfigureInit(Config: Pointer): Word; far; external 'WAVEMIX' index 15;
function WaveMixOpenWave(Session: Word; Name: PChar; Instance, FlagsHigh, FlagsLow: Word): LongInt; far;
  external 'WAVEMIX' index 5;
function WaveMixOpenChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 6;

{$ENDIF}
{$F-}
{ ADDRESS: MAIN 0x00140002 }
function PackedMapPositionsEqual(FirstPosition, SecondPosition: LongInt): Boolean;
var
  Left: TPackedMapPointWords absolute FirstPosition;
  Right: TPackedMapPointWords absolute SecondPosition;
begin
  PackedMapPositionsEqual := (Left.X = Right.X) and (Left.Y = Right.Y);
end;

{ ADDRESS: MAIN 0x00140026 }
procedure ReplaceBuildingFootprintKind(OriginY, OriginX: Word; Kind: Byte);
type
  TClassifiedBuildingNodeView = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    NodeTileX, NodeTileY: Word;
    Condition: Byte;
    Next: Pointer;
    Amount, RequestedQuantity: LongInt;
    ValueBand, Percent: Byte;
  end;
  PClassifiedBuildingNodeView = ^TClassifiedBuildingNodeView;
var
  Node: PClassifiedBuildingNodeView;
  TileX, TileY: Byte;
  Region: SCHLUSS.PRegionState;
  ActorIndex: Integer;
begin
  case Kind of
    111:
      for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
        if Slots^[ActorIndex].Kind in [77..80] then
          ANIM.RemoveActorSlot(ActorIndex);
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    122, 121:
      for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
        if Slots^[ActorIndex].Kind in [65] then
          ANIM.RemoveActorSlot(ActorIndex);
  end;
  Node := PClassifiedBuildingNodeView(WORLDOBJ.FindClassifiedNodeAtPoint(OriginY, OriginX));
  for TileX := Byte(OriginX) to Byte(Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width) + OriginX - 1) do
    for TileY := Byte(OriginY) to Byte(Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height) + OriginY - 1) do
      StructureTileKindMap^[TileX, TileY] := Kind;
  Node^.Kind := Kind;
  if Kind in DATEN.StockInitializedBuildingKinds then
    with Node^ do
    begin
      Region := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(NodeTileX, NodeTileY)));
      Amount := GFX.MinInt32(GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].Capacity, Region^.Board1.Total);
      Percent := Amount * 100 div GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].Capacity;
    end
  else if Kind in DATEN.ResetAmountBuildingKinds then
    with Node^ do
    begin
      Amount := 0;
      Percent := 0;
    end;
  DARSTELL.RedrawMapRect(OriginX, OriginY,
    Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width) + OriginX - 1,
    Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height) + OriginY - 1);
  UEMAP2.RefreshOverviewChangedArea(OriginX, OriginY,
    Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width) + OriginX - 1,
    Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height) + OriginY - 1, @PChar(OverviewMapFormPtr)^);
end;
{$F+}

{ ADDRESS: MAIN 0x001402ad }
procedure QueueBuildingSpecialEvent(Position: LongInt; BuildingKind: Byte);
var
  EventIndex: Integer;
  Queued: Byte;
  BuildingEvents: PBuildingEventSlots absolute BuildingEventSlotsOffset;
begin
  EventIndex := 1;
  Queued := 0;
  while (EventIndex <= BuildingEventSlotCount) and (Queued = 0) do
  begin
    with BuildingEvents^[EventIndex] do
      if Used = 0 then
      begin
        Queued := 1;
        Location := Position;
        Used := 1;
        case BuildingKind of
          111:
            begin
              Kind := 0;
              Delay := 60;
            end;
          113, 114, 115, 116:
            begin
              Kind := 1;
              Delay := 60;
            end;
          121, 122:
            begin
              Kind := 2;
              Delay := 30;
            end;
        end;
      end;
    Inc(EventIndex);
  end;
end;

{ ADDRESS: MAIN 0x00140346 }
procedure ReplaceActorOwnershipGridValue(OldOwner, NewOwner: Byte);
var
  TileX, TileY: Byte;
begin
  for TileX := 0 to MAP.LastMapTileIndex do
    for TileY := 0 to MAP.LastMapTileIndex do
      if MAP.TileOwnerIdMap^[TileX, TileY] = OldOwner then
        MAP.TileOwnerIdMap^[TileX, TileY] := NewOwner;
  SCHIRM.RedrawMainMap(@PChar(MAP.MainScreenFormPtr)^);
  UEMAP2.RefreshOverviewChangedArea(1, 1, MAP.LastInteriorTileIndex, MAP.LastInteriorTileIndex,
    @PChar(MAP.OverviewMapFormPtr)^);
end;

{ ADDRESS: MAIN 0x001403ca }
procedure SetBuildingFootprintOwner(Position: LongInt; Actor: Byte);
var
  TileX, TileY: Byte;
  Coord: TPackedMapPointWords absolute Position;
begin
  if StructureTileKindMap^[Coord.X, Coord.Y] = ConstructionSiteTileKind then
    with SCHLUSS.PPlacementNode(WORLDOBJ.FindPlacementContainingPoint(Coord.Y, Coord.X))^ do
    begin
      for TileX := Byte(Coord.X) to
        Byte(Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width) + Coord.X - 1) do
        for TileY := Byte(Coord.Y) to
          Byte(Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height) + Coord.Y - 1) do
          TileOwnerIdMap^[TileX, TileY] := Actor;
      DARSTELL.RedrawMapRect(Coord.X, Coord.Y,
        Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width) + Coord.X - 1,
        Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height) + Coord.Y - 1);
      UEMAP2.RefreshOverviewChangedArea(Coord.X, Coord.Y,
        Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width) + Coord.X - 1,
        Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height) + Coord.Y - 1, @PChar(OverviewMapFormPtr)^);
    end
  else if StructureTileKindMap^[Coord.X, Coord.Y] <> EmptyStructureTileKind then
  begin
    for TileX := Byte(Coord.X) to
      Byte(Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[Coord.X, Coord.Y]].Width) +
        Coord.X - 1) do
      for TileY := Byte(Coord.Y) to
        Byte(Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[Coord.X, Coord.Y]].Height) +
          Coord.Y - 1) do
        TileOwnerIdMap^[TileX, TileY] := Actor;
    DARSTELL.RedrawMapRect(Coord.X, Coord.Y,
      Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[Coord.X, Coord.Y]].Width) + Coord.X - 1,
      Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[Coord.X, Coord.Y]].Height) +
        Coord.Y - 1);
    UEMAP2.RefreshOverviewChangedArea(Coord.X, Coord.Y,
      Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[Coord.X, Coord.Y]].Width) + Coord.X - 1,
      Word(PUnsignedFootprintTable(TileRenderDefinitionsPtr)^[StructureTileKindMap^[Coord.X, Coord.Y]].Height) +
        Coord.Y - 1, @PChar(OverviewMapFormPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00140691 }
procedure DispatchBuildingChoiceForActor(BuildingKind, Actor: Byte);
begin
  case Actor of
    0:
      begin
        AddBuildMenuChoice(BuildingKind, BAUMENU.TBuildMenuState(BuildMenuFormPtr^));
        case BuildingKind of
          96, 100, 104:
            begin
              AddBuildingToMatchingChoices(BuildingKind);
              AddBuildingToMatchingChoices(BuildingKind + 1);
              AddBuildingToMatchingChoices(BuildingKind + 2);
              AddBuildingToMatchingChoices(BuildingKind + 3);
            end;
          44, 46, 48, 50:
            begin
              AddBuildingToMatchingChoices(BuildingKind);
              AddBuildingToMatchingChoices(BuildingKind + 1);
            end;
        else
          AddBuildingToMatchingChoices(BuildingKind);
        end;
      end;
    1: AddBuildMenuChoice(BuildingKind, BAUMENU.TBuildMenuState(BuildMenuFormPtr^));
    2, 3, 4, 5, 6, 7: AssignActorBuildingChoice(BuildingKind, Actor);
  end;
end;

{ ADDRESS: MAIN 0x0014074d }
procedure BeginOilSpill(var OutputPosition);
type
  TPlacementCoord = packed record X, Y: SmallInt; end;
var
  AttemptIndex, StepIndex: Integer;
  Coord, Next: TPlacementCoord;
  OutCoord: TPlacementCoord absolute OutputPosition;
  SpillCenter: TPlacementCoord absolute MAP.OilSpillCenterX;
begin
  for AttemptIndex := 0 to 1000 do
  begin
    Coord.X := Random(MAP.LastMapTileIndex);
    Coord.Y := Random(MAP.LastMapTileIndex);
    if (DUMMY.ReadBoundedTerrainBaseKind(Coord.X, Coord.Y) = WaterTerrainKind) and
      (DUMMY.ReadBoundedTerrainSlopeKind(Coord.X, Coord.Y) = FlatTerrainSlopeKind) and
      ((DUMMY.ReadBoundedTerrainBaseKind(Coord.X + 2, Coord.Y) = SandTerrainKind) or
        (DUMMY.ReadBoundedTerrainBaseKind(Coord.X - 2, Coord.Y) = SandTerrainKind) or
        (DUMMY.ReadBoundedTerrainBaseKind(Coord.X, Coord.Y + 2) = SandTerrainKind) or
        (DUMMY.ReadBoundedTerrainBaseKind(Coord.X, Coord.Y - 2) = SandTerrainKind)) then
    begin
{$IFNDEF HD_WIN32}
      AttemptIndex := 1000;
{$ENDIF}
      for StepIndex := 0 to 50 do
      begin
        Next.X := Coord.X + Random(3) - 1;
        Next.Y := Coord.Y + Random(3) - 1;
        if (DUMMY.ReadBoundedTerrainBaseKind(Next.X, Next.Y) = WaterTerrainKind) and
          (DUMMY.ReadBoundedTerrainSlopeKind(Next.X, Next.Y) = FlatTerrainSlopeKind) then
        begin
          Coord := Next;
          if not ANIM.HasAnyActorAtTile(Coord.Y, Coord.X) then
            case Random(3) of
              0: ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Coord)^, 43);
              1: ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Coord)^, 44);
              2: ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Coord)^, 45);
            end;
        end;
      end;
{$IFDEF HD_WIN32}
      Break;
{$ENDIF}
    end;
  end;
  OutCoord := Coord;
  SpillCenter := OutCoord;
  EventCompensationEnabled := DATEN.EndingFinanceColorState[2];
  EventCompensationAmount := ABRECHNE.ComputeActorPropertyValue(1) div 100;
  GFX.ScaleCoarseMapDiamondAndRedraw(OutCoord.X, OutCoord.Y, 50, 30, 0);
end;

{ ADDRESS: MAIN 0x00140915 }
procedure FinishOilSpill;
var
  ActorIndex: Integer;
begin
  GFX.ScaleCoarseMapDiamondAndRedraw(OilSpillCenterX, OilSpillCenterY, 50, 30, 1);
  if EventCompensationEnabled <> 0 then
  begin
    WORLDOBJ.AdjustActorBalance(EventCompensationAmount, 1);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, EventCompensationAmount,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  end;
  for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
    if (Slots^[ActorIndex].Kind = 43) or (Slots^[ActorIndex].Kind = 44) or (Slots^[ActorIndex].Kind = 45) then
    begin
      ANIM.RemoveActorSlot(ActorIndex);
      PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    end;
end;

{ ADDRESS: MAIN 0x001409ea }
procedure ClearActorOwnedMapObjects(Actor: Byte);
var
  TileY, TileX, ActorIndex: Integer;
  SavedSoundEffectsEnabled: Byte;
{$IFNDEF HD_WIN32}
  PackedTile: Pointer absolute TileX;
{$ENDIF}
begin
  SavedSoundEffectsEnabled := DATEN.GameFeatureFlags[1];
  DATEN.GameFeatureFlags[1] := 0;
  for TileX := 0 to MAP.LastMapTileIndex do
    for TileY := 0 to MAP.LastMapTileIndex do
      if (not (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) or
          ((TerrainBaseKindMap^[TileX, TileY] >= FirstRoadTerrainKind) and
            (TerrainBaseKindMap^[TileX, TileY] <= LastRiverBridgeTerrainKind))) and
        (TileOwnerIdMap^[TileX, TileY] = Actor) then
      begin
        WORLDOBJ.DemolishTileOrBuilding({$IFDEF HD_WIN32}Pointer(PackTile(TileX, TileY)){$ELSE}PackedTile{$ENDIF}, 0);
        if (PrimaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) or
          (SecondaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) then
          for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
            if (Slots^[ActorIndex].TileX = Word(TileX)) and (Slots^[ActorIndex].TileY = Word(TileY)) then
            begin
              ANIM.RemoveActorSlot(ActorIndex);
              PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
              SecondaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
            end;
      end;
  DATEN.GameFeatureFlags[1] := SavedSoundEffectsEnabled;
end;

{ ADDRESS: MAIN 0x00140b49 }
procedure ApplyStormSurge;
var
  TileY, TileX, ActorIndex: Integer;
{$IFNDEF HD_WIN32}
  PackedTile: Pointer absolute TileX;
{$ENDIF}
begin
  EventCompensationEnabled := DATEN.EndingFinanceColorState[2];
  EventCompensationAmount := 0;
  for TileX := 0 to MAP.LastMapTileIndex do
    for TileY := 0 to MAP.LastMapTileIndex do
      if not (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) then
      begin
        if GFX.GetMinCellHeight(TileX, TileY) <= 1 then
        begin
          if TileOwnerIdMap^[TileX, TileY] = 1 then
            EventCompensationAmount := EventCompensationAmount +
              GFX.PBuildingPriceTable(BuildingPricesPtr)^[StructureTileKindMap^[TileX, TileY]].BasePrice div 2;
          WORLDOBJ.DemolishTileOrBuilding({$IFDEF HD_WIN32}Pointer(PackTile(TileX, TileY)){$ELSE}PackedTile{$ENDIF}, 0);
        end;
        if (GFX.GetMinCellHeight(TileX, TileY) <= 1) and
          ((PrimaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState) or
            (SecondaryActorTileStateMap^[TileX, TileY] <> EmptyActorTileState)) then
          for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
            if (Slots^[ActorIndex].TileX = Word(TileX)) and (Slots^[ActorIndex].TileY = Word(TileY)) then
            begin
              ANIM.RemoveActorSlot(ActorIndex);
              PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
              SecondaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
            end;
      end;
end;

{ ADDRESS: MAIN 0x00140cce }
procedure CreditStormSurgeCompensation;
begin
  if EventCompensationEnabled <> 0 then
  begin
    WORLDOBJ.AdjustActorBalance(EventCompensationAmount, 1);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, EventCompensationAmount,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00140d09 }
procedure BeginEarthquake;
begin
  EventCompensationAmount := 0;
  EventCompensationEnabled := DATEN.EndingFinanceColorState[2];
end;

{ ADDRESS: MAIN 0x00140d1c }
procedure ApplyEarthquakeDamageBatch;
var
  SampleIndex, TileY, TileX: Word;
{$IFNDEF HD_WIN32}
  PackedTile: Pointer absolute TileX;
{$ENDIF}
begin
  for SampleIndex := 1 to 100 do
  begin
    TileX := Random(MAP.LastMapTileIndex);
    TileY := Random(MAP.LastMapTileIndex);
    if not (StructureTileKindMap^[TileX, TileY] in TerrainLikeStructureKinds) then
    begin
      if TileOwnerIdMap^[TileX, TileY] = 1 then
        EventCompensationAmount := EventCompensationAmount +
          PBuildingPriceTable(BuildingPricesPtr)^[StructureTileKindMap^[TileX, TileY]].BasePrice div 2;
      ClearTileActorsAndSpawnDemolition(TileY, TileX);
      DemolishTileOrBuilding({$IFDEF HD_WIN32}Pointer(PackTile(TileX, TileY)){$ELSE}PackedTile{$ENDIF}, 0);
    end;
  end;
end;

{ ADDRESS: MAIN 0x00140ddc }
procedure CreditEarthquakeCompensation;
begin
  if EventCompensationEnabled <> 0 then
  begin
    WORLDOBJ.AdjustActorBalance(EventCompensationAmount, 1);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, EventCompensationAmount,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  end;
end;

{ ADDRESS: MAIN 0x00140e17 }
procedure ShortenRunwaySoapCountdown(Location: LongInt);
var
  EventIndex: Integer;
  Found: Boolean;
  Origin: TMapPoint;
  PackedOrigin: LongInt absolute Origin;
  LocationPoint: TPackedMapPointWords absolute Location;
  SabotageEvents: PSabotageEventSlots absolute MAP.SabotageEventSlotsOffset;
begin
  if not (StructureTileKindMap^[LocationPoint.X, LocationPoint.Y] in TerrainLikeStructureKinds) then
    NormalizeMapPoint(Location, Origin)
  else
    PackedOrigin := Location;
  EventIndex := 1;
  Found := False;
  while (EventIndex <= SabotageEventSlotCount) and not Found do
    if PackedMapPositionsEqual(SabotageEvents^[EventIndex].Location, PackedOrigin) and
      (SabotageEvents^[EventIndex].Kind = MAP.SabotageRunwaySoap) then
      Found := True
    else
      Inc(EventIndex);
  if Found then
    SabotageEvents^[EventIndex].Delay := 1;
end;

{ ADDRESS: MAIN 0x00140ec8 }
function HasSabotageKindAtPosition(Location: LongInt; Kind: Byte): Boolean;
var
  EventIndex: Integer;
  Found: Boolean;
  Origin: TMapPoint;
  PackedOrigin: LongInt absolute Origin;
  LocationPoint: TPackedMapPointWords absolute Location;
  SabotageEvents: PSabotageEventSlots absolute MAP.SabotageEventSlotsOffset;
begin
  if not (StructureTileKindMap^[LocationPoint.X, LocationPoint.Y] in TerrainLikeStructureKinds) then
    NormalizeMapPoint(Location, Origin)
  else
    PackedOrigin := Location;
  EventIndex := 1;
  Found := False;
  while (EventIndex <= SabotageEventSlotCount) and not Found do
  begin
    if PackedMapPositionsEqual(SabotageEvents^[EventIndex].Location, PackedOrigin) and
      (SabotageEvents^[EventIndex].Kind = Kind) then
      Found := True;
    Inc(EventIndex);
  end;
  HasSabotageKindAtPosition := Found;
end;

{ ADDRESS: MAIN 0x00140f6c }
procedure AllocateSabotageAndBuildingEventBuffers;
var
  EventIndex: Integer;
  SabotageEvents: Pointer absolute MAP.SabotageEventSlotsOffset;
  BuildingEvents: Pointer absolute MAP.BuildingEventSlotsOffset;
begin
  GetMem(SabotageEvents, SizeOf(TSabotageEventSlots));
  GetMem(BuildingEvents, SizeOf(TBuildingEventSlots));
  FillChar(SabotageEvents^, SizeOf(TSabotageEventSlots), 0);
  FillChar(BuildingEvents^, SizeOf(TBuildingEventSlots), 0);
  { kept: FillChar already cleared every Used flag; dropping the loops changes the generated code. }
  for EventIndex := 1 to SabotageEventSlotCount do
    PSabotageEventSlots(SabotageEvents)^[EventIndex].Used := 0;
  for EventIndex := 1 to BuildingEventSlotCount do
    PBuildingEventSlots(BuildingEvents)^[EventIndex].Used := 0;
end;

{ ADDRESS: MAIN 0x00140fec }
procedure FreeSabotageBuffer;
var
  SabotageEvents: Pointer absolute MAP.SabotageEventSlotsOffset;
begin
  FreeMem(SabotageEvents, SizeOf(TSabotageEventSlots));
end;

{$F-}
{ ADDRESS: MAIN 0x00141000 }
procedure ClearSabotageTargetAtTile(Y, X: Integer);
type
  TSignedFootprintTable = GFX.TByteIndexedFootprints;
  PSignedFootprintTable = ^TSignedFootprintTable;
var
  TileY, TileX: Integer;
  Kind: Byte;
{$IFNDEF HD_WIN32}
  PackedTile: Pointer absolute X;
{$ENDIF}
begin
  Kind := StructureTileKindMap^[X, Y];
  ClearTileActorsAndSpawnDemolition(Y, X);
  DemolishTileOrBuilding({$IFDEF HD_WIN32}Pointer(PackTile(X, Y)){$ELSE}PackedTile{$ENDIF}, 0);
  ClearToolPreviewActorSlots(Y, X);
  if not (Kind in TerrainLikeStructureKinds) then
    for TileX := X to PSignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Width + X - 1 do
      for TileY := Y to PSignedFootprintTable(TileRenderDefinitionsPtr)^[Kind].Height + Y - 1 do
        SpawnActorAtPosition({$IFDEF HD_WIN32}PackTile(TileX, TileY){$ELSE}MAP.PLongIntValue(@TileX)^{$ENDIF}, 219);
end;

{ ADDRESS: MAIN 0x001410c6 }
procedure SpawnSurfChampionshipActors(Y, X: Integer);
var
  TargetY, TargetX, AttemptIndex: Integer;
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF HD_WIN32}absolute X{$ENDIF};
begin
{$IFDEF HD_WIN32}
  XY := PackTile(X, Y);
{$ENDIF}
  for AttemptIndex := 1 to 5 do
    if FindClearFlatWaterTileDistance(15, X, Y, X + 1, Y + 1, @TargetX, @TargetY) <> TileDistanceNotFound then
      case Random(2) of
        0:
          if TrySpawnOriginLinkedActor(XY, TargetY, TargetX, 32) then
            Inc(PrimaryActorTileStateMap^[X, Y]);
        1:
          if TrySpawnOriginLinkedActor(XY, TargetY, TargetX, 33) then
            Inc(PrimaryActorTileStateMap^[X, Y]);
      end;
end;
{$F+}

{ ADDRESS: MAIN 0x0014117e }
procedure AdvanceSabotageAndBuildingEvents;
type
  TSabotageEventDispatchView = packed record
    InitiatingActor, TargetOwner: Byte;
    Kind: ShortInt;
    case Byte of
      0: (X, Y: SmallInt; Delay: Word; Used: Byte);
      { The native calls push Y:X as one LongInt. }
      1: (XY: LongInt);
  end;
  TSabotageEventDispatchTable = array[1..SabotageEventSlotCount] of TSabotageEventDispatchView;
  PSabotageEventDispatchTable = ^TSabotageEventDispatchTable;
  TBuildingEventDispatchView = packed record
    Kind: Byte;
    case Byte of
      0: (X, Y: SmallInt; Delay: Word; Used: Byte);
      { The native calls push Y:X as one LongInt. }
      1: (XY: LongInt);
  end;
  TBuildingEventDispatchTable = array[1..BuildingEventSlotCount] of TBuildingEventDispatchView;
  PBuildingEventDispatchTable = ^TBuildingEventDispatchTable;
const
  SabotageDispatchSizeCheck = 1 div Ord(SizeOf(TSabotageEventDispatchView) = SizeOf(TSabotageEventSlot));
  BuildingDispatchSizeCheck = 1 div Ord(SizeOf(TBuildingEventDispatchView) = SizeOf(TBuildingEventSlot));
var
  EventIndex: Integer;
  Node: SCHLUSS.PPlacementNode;
  SabotageEvents: PSabotageEventDispatchTable absolute MAP.SabotageEventSlotsOffset;
  BuildingEvents: PBuildingEventDispatchTable absolute MAP.BuildingEventSlotsOffset;
begin
  for EventIndex := 1 to SabotageEventSlotCount do
    with SabotageEvents^[EventIndex] do
      if Used <> 0 then
      begin
        case Kind of
          MAP.SabotagePiranhas:
            case Delay of
              120: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 1);
            end;
          MAP.SabotageSharkDiver:
            case Delay of
              119: MONITOR.QueueNewsMessage(MAP.NewsKillerSharksSighted, InitiatingActor, 0, 0, 0, XY, False);
              118: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 10, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 10, 1);
            end;
          MAP.SabotageBomb:
            { kept: a one-label case; an if test changes the generated code. }
            case Delay of
              9: MONITOR.QueueNewsMessage(MAP.NewsGasExplosion, InitiatingActor, TargetOwner, 0, 0, XY, False);
            end;
          MAP.SabotageStinkBomb:
            case Delay of
              90: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 1);
            end;
          MAP.SabotageRats:
            case Delay of
              90: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 0);
              0: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 60, 1, 1);
            end;
          MAP.SabotageRunwaySoap:
            case Delay of
              2: Delay := 1;
              1: MONITOR.QueueNewsMessage(MAP.NewsPlaneCrash, InitiatingActor, 0, 0, 0, XY, False);
            end;
          MAP.SabotageConstructionDelay:
            { kept: a one-label case; an if test changes the generated code. }
            case Delay of
              10:
                if StructureTileKindMap^[X, Y] = ConstructionSiteTileKind then
                begin
                  Node := SCHLUSS.PPlacementNode(WORLDOBJ.FindPlacementContainingPoint(Y, X));
                  with Node^ do
                    TicksRemaining := TicksRemaining +
                      Word(GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].InitialCountdown);
                end
                else
                  Delay := 0;
            end;
          MAP.SabotageSmearCampaign:
            { kept: a one-label case; an if test changes the generated code. }
            case Delay of
              10: ActorStatusPtr^.Ratings[TargetOwner] := GFX.MaxInt32(0, ActorStatusPtr^.Ratings[TargetOwner] - 50);
            end;
        end;
        if Delay <= 0 then
          Used := 0
        else
          Dec(Delay);
      end;
  for EventIndex := 1 to BuildingEventSlotCount do
    with BuildingEvents^[EventIndex] do
      if Used <> 0 then
      begin
        case Kind of
          0:
            case StructureTileKindMap^[X, Y] of
              111, 112:
                case Delay of
                  55: ReplaceBuildingFootprintKind(Y, X, 112);
                  54: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                  53:
                    ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] :=
                      GFX.MinInt32(100, ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] + 50);
                  52: MONITOR.QueueNewsMessage(MAP.NewsTennisEventCrowds, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                  2: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                  1: ReplaceBuildingFootprintKind(Y, X, 111);
                end;
            end;
          1:
            if StructureTileKindMap^[X, Y] in [113..120] then
              case Delay of
                56: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] + 4);
                55: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                54: SpawnSurfChampionshipActors(Y, X);
                53: SpawnSurfChampionshipActors(Y, X);
                52: SpawnSurfChampionshipActors(Y, X);
                51: SpawnSurfChampionshipActors(Y, X);
                50: SpawnSurfChampionshipActors(Y, X);
                49: SpawnSurfChampionshipActors(Y, X);
                43:
                  ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] :=
                    GFX.MinInt32(100, ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] + 50);
                42: MONITOR.QueueNewsMessage(MAP.NewsSurfChampionshipRunning, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                36: SpawnSurfChampionshipActors(Y, X);
                30: SpawnSurfChampionshipActors(Y, X);
                20: SpawnSurfChampionshipActors(Y, X);
                10: SpawnSurfChampionshipActors(Y, X);
                3: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                2: ANIM.RemoveOriginLinkedActors(Y, X);
                1: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] - 4);
              end;
          2:
            if StructureTileKindMap^[X, Y] in [121..124] then
              case Delay of
                25: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] + 2);
                24: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                23:
                  ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] :=
                    GFX.MinInt32(100, ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] + 30);
                20: MONITOR.QueueNewsMessage(MAP.NewsMissHolidayContestRunning, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                2: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                1: ReplaceBuildingFootprintKind(Y, X, StructureTileKindMap^[X, Y] - 2);
              end;
        end;
        if Delay <= 0 then
          Used := 0
        else
          Dec(Delay);
      end;
end;

{$F-}
{ ADDRESS: MAIN 0x001419d2 }
procedure ApplySuccessfulSabotageEffects(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF HD_WIN32}absolute X{$ENDIF};
begin
{$IFDEF HD_WIN32}
  XY := PackTile(X, Y);
{$ENDIF}
  case Kind of
    MAP.SabotagePiranhas: MONITOR.QueueNewsMessage(MAP.NewsPoolAccidents, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageSharkDiver: SpawnActorAtPosition(XY, MAP.SharkActorKind);
    MAP.SabotageBomb: ClearSabotageTargetAtTile(Y, X);
    MAP.SabotageStinkBomb: MONITOR.QueueNewsMessage(MAP.NewsStenchAttack, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRats: MONITOR.QueueNewsMessage(MAP.NewsRatPlague, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRunwaySoap: ;
    MAP.SabotageConstructionDelay:
      MONITOR.QueueNewsMessage(MAP.NewsConstructionStrike, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageSmearCampaign:
      MONITOR.QueueNewsMessage(MAP.NewsResortOwnerCriticized, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRoad: ClearSabotageTargetAtTile(Y, X);
  end;
end;

{ ADDRESS: MAIN 0x00141b31 }
procedure ApplyDetectedSabotagePenalty(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF HD_WIN32}absolute X{$ENDIF};
begin
{$IFDEF HD_WIN32}
  XY := PackTile(X, Y);
{$ENDIF}
  ActorStatusPtr^.Ratings[Actor] := GFX.MaxInt32(0, ActorStatusPtr^.Ratings[Actor] - 50);
  case Kind of
    MAP.SabotagePiranhas:
      MONITOR.QueueNewsMessage(MAP.NewsPiranhaSabotageThwarted, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageSharkDiver:
      MONITOR.QueueNewsMessage(MAP.NewsHotelierBehindSabotage, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageBomb: MONITOR.QueueNewsMessage(MAP.NewsBombAttackThwarted, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageStinkBomb: MONITOR.QueueNewsMessage(MAP.NewsStinkBombsSolved, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRats: MONITOR.QueueNewsMessage(MAP.NewsSaboteurArrested, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRunwaySoap: MONITOR.QueueNewsMessage(MAP.NewsRunwaySoapRemoved, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageConstructionDelay:
      MONITOR.QueueNewsMessage(MAP.NewsBriberyUncovered, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageSmearCampaign:
      MONITOR.QueueNewsMessage(MAP.NewsHotelierSuspected, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRoad: MONITOR.QueueNewsMessage(MAP.NewsRoadSabotageThwarted, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
  end;
end;

{ ADDRESS: MAIN 0x00141d5e }
procedure ChargeAndAttemptSabotage(Actor: Byte; Kind: ShortInt; Y, X: Integer; Delay: Word);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF HD_WIN32}absolute X{$ENDIF};
  EventIndex: Integer;
  Queued: Boolean;
  SabotageEvents: PSabotageEventSlots absolute MAP.SabotageEventSlotsOffset;
begin
{$IFDEF HD_WIN32}
  XY := PackTile(X, Y);
{$ENDIF}
  WORLDOBJ.AdjustActorBalance(-MAP.PSabotageActions(SabotageActionsPtr)^[Kind].Cost, Actor);
  if Actor = ActiveCompany then
  begin
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -MAP.PSabotageActions(SabotageActionsPtr)^[Kind].Cost,
      @GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(XY, MAP.PSabotageActions(SabotageActionsPtr)^[Kind].Cost);
  end;
  if Random(100) < 30 then
  begin
    if Random(100) < 50 then
      MONITOR.QueueNewsMessage(MAP.NewsSaboteurLeftIsland, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False)
    else
      ApplyDetectedSabotagePenalty(Actor, Kind, Y, X);
  end
  else
  begin
    EventIndex := 1;
    Queued := False;
    while (EventIndex <= SabotageEventSlotCount) and not Queued do
    begin
      if SabotageEvents^[EventIndex].Used = 0 then
      begin
        Queued := True;
        SabotageEvents^[EventIndex].InitiatingActor := Actor;
        SabotageEvents^[EventIndex].TargetOwner := TileOwnerIdMap^[X, Y];
        SabotageEvents^[EventIndex].Kind := Kind;
        SabotageEvents^[EventIndex].Location := XY;
        SabotageEvents^[EventIndex].Delay := Delay;
        SabotageEvents^[EventIndex].Used := 1;
      end;
      Inc(EventIndex);
    end;
    if not Queued then
      MONITOR.QueueNewsMessage(MAP.NewsSaboteurLeftIsland, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False)
    else
      ApplySuccessfulSabotageEffects(Actor, Kind, Y, X);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00141f65 }
procedure RequestSabotageAtTile(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  AllowedKindIndex: Integer;
  Coord: GFX.TMapPoint;
  PackedTile: LongInt {$IFNDEF HD_WIN32}absolute X{$ENDIF};
begin
{$IFDEF HD_WIN32}
  PackedTile := PackTile(X, Y);
{$ENDIF}
  if not GFX.IsValidPackedMapPoint(PackedTile) then
    GFX.ShowStatusMessage(MAP.StatusOutsideMap)
  else if TileOwnerIdMap^[X, Y] = Actor then
    GFX.ShowStatusMessage(MAP.StatusAlreadyYours)
  else if (Actor = ActiveCompany) and
    (MAP.PSabotageActions(SabotageActionsPtr)^[Kind].Cost > WORLDOBJ.GetActorBalance(Actor)) then
    GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford)
  else
    case Kind of
      MAP.SabotagePiranhas:
        if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
        begin
          AllowedKindIndex := 0;
          while AllowedKindIndex <= 5 do
          begin
            if StructureTileKindMap^[X, Y] =
              MAP.PSabotageActions(SabotageActionsPtr)^[Kind].AllowedBuildingKinds[AllowedKindIndex] then
            begin
              AllowedKindIndex := 5;
              GFX.NormalizeMapPoint(PackedTile, Coord);
              ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 120);
            end;
            Inc(AllowedKindIndex);
          end;
          { The original test never passes: the loop always exits with AllowedKindIndex = 6. }
          if AllowedKindIndex = 5 then GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
        end
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageSharkDiver:
        if (TerrainSlopeKindMap^[X, Y] = FlatTerrainSlopeKind) and (TerrainBaseKindMap^[X, Y] = WaterTerrainKind) then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 120)
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageBomb:
        if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
        begin
          GFX.NormalizeMapPoint(PackedTile, Coord);
          ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 10);
        end
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageStinkBomb:
        if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
        begin
          GFX.NormalizeMapPoint(PackedTile, Coord);
          ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
        end
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageRats:
        if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
        begin
          GFX.NormalizeMapPoint(PackedTile, Coord);
          ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
        end
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageRunwaySoap:
        if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
        begin
          if GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[StructureTileKindMap^[X, Y]].ClassID = 9 then
          begin
            GFX.NormalizeMapPoint(PackedTile, Coord);
            ChargeAndAttemptSabotage(Actor, Kind, Coord.Y, Coord.X, 90);
          end
          else
            GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
        end
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageConstructionDelay:
        if StructureTileKindMap^[X, Y] = ConstructionSiteTileKind then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10)
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageSmearCampaign:
        if not (StructureTileKindMap^[X, Y] in DATEN.TerrainLikeStructureKinds) then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10)
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
      MAP.SabotageRoad:
        if (TerrainBaseKindMap^[X, Y] >= FirstRoadTerrainKind) and
          (TerrainBaseKindMap^[X, Y] <= LastRiverBridgeTerrainKind) then
          ChargeAndAttemptSabotage(Actor, Kind, Y, X, 10)
        else
          GFX.ShowStatusMessage(MAP.StatusSabotageNotPossible);
    end;
end;

{ ADDRESS: MAIN 0x0014232f }
procedure WriteSabotageAndBuildingEventState(var StateFile: file);
var
  ReservedSaveBytes: array[0..349] of Byte;
  SabotageEvents: Pointer absolute MAP.SabotageEventSlotsOffset;
  BuildingEvents: Pointer absolute MAP.BuildingEventSlotsOffset;
begin
  {$I-}
  BlockWrite(StateFile, SabotageEvents^, SizeOf(TSabotageEventSlots));
  FillChar(ReservedSaveBytes, SizeOf(ReservedSaveBytes), 0);
  BlockWrite(StateFile, ReservedSaveBytes, SizeOf(ReservedSaveBytes));
  BlockWrite(StateFile, EventCompensationAmount, 4);
  BlockWrite(StateFile, EventCompensationEnabled, 1);
  BlockWrite(StateFile, OilSpillCenterX, 4);
  BlockWrite(StateFile, BuildingEvents^, SizeOf(TBuildingEventSlots));
  {$I+}
end;

{ ADDRESS: MAIN 0x001423c9 }
procedure ReadSabotageAndBuildingEventState(var StateFile: file);
var
  ReservedSaveBytes: array[0..349] of Byte;
  SabotageEvents: Pointer absolute MAP.SabotageEventSlotsOffset;
  BuildingEvents: Pointer absolute MAP.BuildingEventSlotsOffset;
begin
  {$I-}
  BlockRead(StateFile, SabotageEvents^, SizeOf(TSabotageEventSlots));
  BlockRead(StateFile, ReservedSaveBytes, SizeOf(ReservedSaveBytes));
  BlockRead(StateFile, EventCompensationAmount, 4);
  BlockRead(StateFile, EventCompensationEnabled, 1);
  BlockRead(StateFile, OilSpillCenterX, 4);
  BlockRead(StateFile, BuildingEvents^, SizeOf(TBuildingEventSlots));
  {$I+}
end;

const
  StereoVolumeHighWordScale = $10000;

{$IFNDEF ENGLISH}
{ ADDRESS: MAIN 0x00142453 }
procedure SetWaveOutputVolume(Volume: LongInt);
var
  WaveResult: Word;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    MAP.WaveEffectsVolume := Volume;
    PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.StereoVolume :=
      MAP.WaveEffectsVolume * 655 + (MAP.WaveEffectsVolume * 655) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.StereoVolume);
  end;
end;

{ ADDRESS: MAIN 0x001424bc }
procedure ApplyNewsVolume(UnusedFirstWord, UnusedSecondWord: Word);
var
  WaveResult: Word;
  UnusedFrameLong: LongInt;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.StereoVolume :=
      MAP.NewsVolume * 655 + (MAP.NewsVolume * 655) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.StereoVolume);
  end;
end;

{ ADDRESS: MAIN 0x00142518 }
procedure DeactivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags[2] <> 0) and PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Active then
  begin
    WaveMixFlushChannel(PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession, 0, 0, WaveMixAll);
    PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Active :=
      WaveMixActivate(PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession, 0) <> 0;
  end;
end;

{ ADDRESS: MAIN 0x0014254f }
procedure ActivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags[2] <> 0) and not PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Active then
    PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Active :=
      WaveMixActivate(PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession, 1) = 0;
end;

{ ADDRESS: MAIN 0x00142577 }
procedure ShutdownWaveMixer;
label Done;
var
  WaveIndex: Integer;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    SetWaveOutputVolume(MAP.WaveOutputState.SavedOutputVolume);
    if PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession = 0 then goto Done;
    WaveMixCloseChannel(PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession, 0, 0, WaveMixAll);
    for WaveIndex := 1 to MAP.SoundEffectCount do
      if PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Waves[WaveIndex] <> 0 then
        WaveMixFreeWave(PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession,
          PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Waves[WaveIndex]);
    WaveMixCloseSession(PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession);
  Done:
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00142824 }
function GetSoundEffectFilePath(WaveIndex: Byte): string;
var
  FilePath: string;
begin
  case WaveIndex of
    SoundWhale: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'waal.wav';
    SoundChikli: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'chikli8b.wav';
    SoundHorn: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'hupe.wav';
    SoundHorn3: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'hupe3.wav';
    SoundDemolition: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'abris18b.wav';
    SoundElectricity: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'elektriz.wav';
    SoundLion: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'loewe8b.wav';
    SoundButtonHigh: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'butthi8b.wav';
    SoundButtonMid: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'buttmi8b.wav';
    SoundButtonLow: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'buttlo8b.wav';
    SoundClickClack: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'clicla8b.wav';
    SoundDuck: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'duck8b.wav';
    SoundWindowOpen: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'auf8b.wav';
    SoundWindowClose: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'zu8b.wav';
    SoundBicycle: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'bike38b.wav';
    SoundSurf: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'brandung.wav';
    SoundRoadBuild: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'strasb8b.wav';
    SoundBrakes: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'brems8b.wav';
    SoundHammer: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'hammer.wav';
    SoundAuctionGavel: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'aukha8b.wav';
    SoundCrash: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'crashku1.wav';
    SoundExplosion1: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'exploku1.wav';
    SoundExplosion2: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'exploku2.wav';
    SoundPlaneTakeoff: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'fliegst2.wav';
    SoundElephant: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'elefant.wav';
    SoundAuctionGoingOnce: FilePath := MAP.SpeechDirectoryPaths[0] + 'zum1.wav';
    SoundAuctionGoingTwice: FilePath := MAP.SpeechDirectoryPaths[0] + 'zum2.wav';
    SoundAuctionSold: FilePath := MAP.SpeechDirectoryPaths[0] + 'zum3.wav';
    SoundHelicopter: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'hublop8b.wav';
    SoundSewagePlant: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'klaerku.wav';
    SoundKlong: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'klonga8b.wav';
    SoundCrane: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'kranku.wav';
    SoundCircularSaw: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'kreisse.wav';
    SoundSeagull: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'moew2.wav';
    SoundFoghorn: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'nebel48b.wav';
    SoundNews: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'newskurz.wav';
    SoundPayment: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'payedit2.wav';
    SoundJackhammer: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'pressl.wav';
    SoundSaw: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'saege.wav';
    SoundGolfPutt: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'putt.wav';
    SoundGolfHoleInOne: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'hole-in.wav';
    SoundDisco: FilePath := MAP.MapScenarioSoundPaths.SoundDirectory + 'disco.wav';
  end;
  GetSoundEffectFilePath := FilePath;
end;
{$F+}

{ ADDRESS: MAIN 0x00142f5e }
procedure InitializeWaveMixer;
const
  WaveMixConfigChannels = 1;
type
  TWaveMixInfoBuffer = packed record
    Size: Word;
    VersionMajor, VersionMinor: Byte;
    Date: array[0..11] of Char;
    Formats: LongInt;
  end;
  TWaveMixConfigBuffer = packed record
    Size: Word;
    Flags: LongInt;
    Channels, SamplingRate: Word;
  end;
  TSoundEffectLoadedTable = array[1..MAP.SoundEffectCount] of Boolean;
var
  Info: TWaveMixInfoBuffer;
  Config: TWaveMixConfigBuffer;
  Error, WaveIndex: Word;
  { Native unused frame region; original declaration is unresolved. }
  UnusedFrameBytes: array[0..513] of Byte;
  WaveResult: Word;
  FileName: array[0..101] of Char;
  Mixer: TWaveMixerPlaybackView absolute MAP.WaveMixerHintAndCurrencyStorage;
  LoadedEffects: TSoundEffectLoadedTable absolute SoundLoadedFlags;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    WaveResult := waveOutGetVolume(0, @Mixer.StereoVolume);
    MAP.WaveEffectsVolume := (Mixer.StereoVolume and LowWordMask) div 655;
    MAP.NewsVolume := MAP.WaveEffectsVolume;
    MAP.WaveOutputState.SavedOutputVolume := MAP.WaveEffectsVolume;
    MAP.MidiVolumePercent := MAP.WaveEffectsVolume;
    { kept: the code below overwrites both stores before any read; dropping them changes the generated code. }
    FillChar(Mixer.Waves[1], MAP.SoundEffectCount * SizeOf(LongInt), 0);
    Mixer.MixSession := 0;
    Info.Size := SizeOf(TWaveMixInfoBuffer);
    if WaveMixGetInfo(@Info) <> 0 then
      MessageBeep(DefaultMessageBeep);
    Config.Size := SizeOf(TWaveMixConfigBuffer);
    Config.Flags := WaveMixConfigChannels;
    Config.Channels := 1;
    Mixer.MixSession := WaveMixConfigureInit(@Config);
    for WaveIndex := 1 to MAP.SoundEffectCount do
    begin
      StrPCopy(@FileName[0], GetSoundEffectFilePath(Byte(WaveIndex)));
      Mixer.Waves[WaveIndex] := WaveMixOpenWave(Mixer.MixSession, @FileName[0], 0, 0, WaveMixFile);
      LoadedEffects[WaveIndex] := Mixer.Waves[WaveIndex] <> 0;
      PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[WaveIndex] := 0;
    end;
    Error := WaveMixOpenChannel(Mixer.MixSession, 0, 0, WaveMixOpenAll);
    if Error <> 0 then
    begin
      MessageBeep(DefaultMessageBeep);
      MessageBeep(DefaultMessageBeep);
    end;
    Mixer.Active := False;
    ActivateWaveMixer;
  end;
end;

{ ADDRESS: MAIN 0x001430b6 }
procedure PlaySoundEffect(EffectIndex: Word);
const
  WaveMixUseLruChannel = 2;
var
  Playback: TWaveMixPlayParams;
begin
  if (DATEN.GameFeatureFlags[2] <> 0) and (DATEN.GameFeatureFlags[1] <> 0) then
  begin
    if EffectIndex = MAP.SoundEffect3Alias then EffectIndex := SoundHorn;
    if EffectIndex = MAP.SoundEffect2Alias then EffectIndex := SoundChikli;
    if PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[EffectIndex] = 0 then
    begin
      Playback.Size := SizeOf(TWaveMixPlayParams);
      Playback.MixSession := PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.MixSession;
      Playback.NotifyWindow := 0;
      Playback.Flags := WaveMixUseLruChannel;
      Playback.Loops := 0;
      Playback.Channel := 0;
      Playback.Wave := PWaveMixerPlaybackView(@MAP.WaveMixerHintAndCurrencyStorage)^.Waves[EffectIndex];
      WaveMixPlay(Playback);
      PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[EffectIndex] :=
        PSoundReplayDelayTable(@ReplayDelayTableBase)^[EffectIndex];
    end;
  end;
end;

{ ADDRESS: MAIN 0x00143145 }
procedure WriteStateHook(var StateFile: file);
begin
  { The native callback has no operations. }
end;

{ ADDRESS: MAIN 0x0014314c }
procedure ReadStateHook(var StateFile: file);
begin
  { The native callback has no operations. }
end;
{$ENDIF}
end.
