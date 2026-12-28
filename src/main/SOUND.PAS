unit SOUND;
{ Pascal reconstruction of German code segment 20 (sabotage, building and disaster events:
  oil spill, storm surge, earthquake). Wave mixer sound effects live in WAVEFX.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses SysUtils, MMSystem, CREDIT;

const
  SabotageEventSlotCount = 5;
  BuildingEventSlotCount = 3;
  LowWordMask = $FFFF;
  DefaultMessageBeep = $FFFF;
  WaveMixFile = 1;
  WaveMixOpenAll = 1;
  WaveMixAll = 1;
  WaveMixConfigChannels = 1;
  WaveMixUseLruChannel = 2;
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
  TSoundReplayDelayTable = array[1..42] of Word;
  TSoundEffectLoadedTable = array[1..42] of Boolean;
  TOverviewOutlineGeometryTable = array[0..3, 0..9] of SmallInt;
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

const
  { Emitted right before SoundReplayDelays to keep native DGROUP placement after CREDIT. }
  OverviewOutlineGeometry: TOverviewOutlineGeometryTable = (
    (40, 40, 0, 0, 40, 0, 0, 0, 20, 12),
    (55, 25, 0, 130, 0, 155, 15, 4, 20, 8),
    (40, 40, 0, 40, 40, 40, 0, 15, 20, 12),
    (55, 25, 0, 80, 0, 105, 0, -1, 20, 13));
  SoundReplayDelays: TSoundReplayDelayTable = (
    50, 50, 50, 50, 0, 50, 50, 0, 0, 0, 0, 0, 0, 0,
    50, 50, 0, 50, 25, 0, 0, 0, 0, 50, 50, 0, 0, 0,
    50, 50, 0, 25, 50, 50, 0, 0, 50, 25, 25, 25, 25, 25);
  SoundLoadedFlags: TSoundEffectLoadedTable = (
    True, True, True, True, True, True, True, True, True, True, True, True, True, True,
    True, True, True, True, True, True, True, True, True, True, True, True, True, True,
    True, True, True, True, True, True, True, True, True, True, True, True, True, True);

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}ACHIEVE, {$ENDIF}
  WinProcs, DUMMY, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, GFX, MONITOR, DARSTELL,
  SCHLUSS, GELDMENU, WORLDOBJ, ANIM, BAUEN, MAP, UEMAP2;
{$ELSE}
uses WinProcs, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, GFX, MONITOR, DARSTELL,
  SCHLUSS, GELDMENU, WORLDOBJ, ANIM, BAUEN, MAP, UEMAP2;
{$ENDIF}

const
  BuildingEventTennisTournament = 0;
  BuildingEventSurfChampionship = 1;
  BuildingEventMissHoliday = 2;

var
  Footprints: GFX.PByteIndexedFootprints absolute MAP.TileRenderDefinitionsPtr;
  SabotageActions: MAP.PSabotageActions absolute MAP.SabotageActionsPtr;
  SabotageEvents: PSabotageEventSlots absolute MAP.SabotageEventSlotsOffset;
  BuildingEvents: PBuildingEventSlots absolute MAP.BuildingEventSlotsOffset;
{$F-}
{ ADDRESS: ENGLISH 0x00150002 }
{ ADDRESS: ERWEITERT 0x00150002 }
{ ADDRESS: MAIN 0x00140002 }
function PackedMapPositionsEqual(FirstPosition, SecondPosition: LongInt): Boolean;
var
  Left: TPackedMapPointWords absolute FirstPosition;
  Right: TPackedMapPointWords absolute SecondPosition;
begin
  PackedMapPositionsEqual := (Left.X = Right.X) and (Left.Y = Right.Y);
end;

{ ADDRESS: ENGLISH 0x00150026 }
{ ADDRESS: ERWEITERT 0x00150026 }
{ ADDRESS: MAIN 0x00140026 }
procedure ReplaceBuildingFootprintKind(OriginY, OriginX: Word; Kind: Byte);
var
  Node: SCHLUSS.PFacilityNode;
  TileX, TileY: Byte;
  Region: SCHLUSS.PRegionState;
  ActorIndex: Integer;
begin
  case Kind of
    MAP.TennisArenaIdleTileKind:
      for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
        if Slots^[ActorIndex].Kind in [MAP.FirstTennisEventActorKind..MAP.LastTennisEventActorKind] then
          ANIM.RemoveActorSlot(ActorIndex);
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    MAP.LastMissHolidayIdleTileKind, MAP.FirstMissHolidayIdleTileKind:
      for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
        if Slots^[ActorIndex].Kind in [MAP.MissHolidayActorKind] then
          ANIM.RemoveActorSlot(ActorIndex);
  end;
  Node := SCHLUSS.PFacilityNode(WORLDOBJ.FindClassifiedNodeAtPoint(OriginY, OriginX));
  for TileX := Byte(OriginX) to Byte(Word(Footprints^[Kind].Width) + OriginX - 1) do
    for TileY := Byte(OriginY) to Byte(Word(Footprints^[Kind].Height) + OriginY - 1) do
      StructureTileKindMap^[TileX, TileY] := Kind;
  Node^.Kind := Kind;
  if Kind in DATEN.StockInitializedBuildingKinds then
    with Node^ do
    begin
      Region := SCHLUSS.PRegionState(SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(UnsignedX, UnsignedY)));
      AllocatedQuantity := GFX.MinInt32(GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].Capacity,
        Region^.GuestBoard.Total);
      AllocatedPercent := AllocatedQuantity * 100 div GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].Capacity;
    end
  else if Kind in DATEN.ResetAmountBuildingKinds then
    with Node^ do
    begin
      AllocatedQuantity := 0;
      AllocatedPercent := 0;
    end;
  DARSTELL.RedrawMapRect(OriginX, OriginY,
    Word(Footprints^[Kind].Width) + OriginX - 1,
    Word(Footprints^[Kind].Height) + OriginY - 1);
  UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewChangedArea(OriginX, OriginY,
    Word(Footprints^[Kind].Width) + OriginX - 1,
    Word(Footprints^[Kind].Height) + OriginY - 1);
end;
{$F+}

{ ADDRESS: ENGLISH 0x001502ad }
{ ADDRESS: ERWEITERT 0x001502ad }
{ ADDRESS: MAIN 0x001402ad }
procedure QueueBuildingSpecialEvent(Position: LongInt; BuildingKind: Byte);
var
  EventIndex: Integer;
  Queued: Byte;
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
          MAP.TennisArenaIdleTileKind:
            begin
              Kind := BuildingEventTennisTournament;
              Delay := 60;
            end;
          MAP.FirstSurfVenueIdleTileKind, MAP.FirstSurfVenueIdleTileKind + 1,
            MAP.FirstSurfVenueIdleTileKind + 2, MAP.LastSurfVenueIdleTileKind:
            begin
              Kind := BuildingEventSurfChampionship;
              Delay := 60;
            end;
          MAP.FirstMissHolidayIdleTileKind, MAP.LastMissHolidayIdleTileKind:
            begin
              Kind := BuildingEventMissHoliday;
              Delay := 30;
            end;
        end;
      end;
    Inc(EventIndex);
  end;
end;

{ ADDRESS: ENGLISH 0x00150346 }
{ ADDRESS: ERWEITERT 0x00150346 }
{ ADDRESS: MAIN 0x00140346 }
procedure ReplaceActorOwnershipGridValue(OldOwner, NewOwner: Byte);
var
  TileX, TileY: Byte;
begin
  for TileX := 0 to MAP.LastMapTileIndex do
    for TileY := 0 to MAP.LastMapTileIndex do
      if MAP.TileOwnerIdMap^[TileX, TileY] = OldOwner then
        MAP.TileOwnerIdMap^[TileX, TileY] := NewOwner;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
  UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).RefreshOverviewChangedArea(
    1, 1, MAP.LastInteriorTileIndex, MAP.LastInteriorTileIndex);
end;

{ ADDRESS: ENGLISH 0x001503ca }
{ ADDRESS: ERWEITERT 0x001503ca }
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
        Byte(Word(Footprints^[Kind].Width) + Coord.X - 1) do
        for TileY := Byte(Coord.Y) to
          Byte(Word(Footprints^[Kind].Height) + Coord.Y - 1) do
          TileOwnerIdMap^[TileX, TileY] := Actor;
      DARSTELL.RedrawMapRect(Coord.X, Coord.Y,
        Word(Footprints^[Kind].Width) + Coord.X - 1,
        Word(Footprints^[Kind].Height) + Coord.Y - 1);
      UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewChangedArea(Coord.X, Coord.Y,
        Word(Footprints^[Kind].Width) + Coord.X - 1,
        Word(Footprints^[Kind].Height) + Coord.Y - 1);
    end
  else if StructureTileKindMap^[Coord.X, Coord.Y] <> EmptyStructureTileKind then
  begin
    for TileX := Byte(Coord.X) to
      Byte(Word(Footprints^[StructureTileKindMap^[Coord.X, Coord.Y]].Width) +
        Coord.X - 1) do
      for TileY := Byte(Coord.Y) to
        Byte(Word(Footprints^[StructureTileKindMap^[Coord.X, Coord.Y]].Height) +
          Coord.Y - 1) do
        TileOwnerIdMap^[TileX, TileY] := Actor;
    DARSTELL.RedrawMapRect(Coord.X, Coord.Y,
      Word(Footprints^[StructureTileKindMap^[Coord.X, Coord.Y]].Width) + Coord.X - 1,
      Word(Footprints^[StructureTileKindMap^[Coord.X, Coord.Y]].Height) +
        Coord.Y - 1);
    UEMAP2.TUebersichtsmap2(OverviewMapFormPtr).RefreshOverviewChangedArea(Coord.X, Coord.Y,
      Word(Footprints^[StructureTileKindMap^[Coord.X, Coord.Y]].Width) + Coord.X - 1,
      Word(Footprints^[StructureTileKindMap^[Coord.X, Coord.Y]].Height) +
        Coord.Y - 1);
  end;
end;

{ ADDRESS: ENGLISH 0x00150691 }
{ ADDRESS: ERWEITERT 0x00150691 }
{ ADDRESS: MAIN 0x00140691 }
procedure DispatchBuildingChoiceForActor(BuildingKind, Actor: Byte);
begin
  case Actor of
    0:
      begin
        TBaumenue(BuildMenuFormPtr).AddBuildMenuChoice(BuildingKind);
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
    1: TBaumenue(BuildMenuFormPtr).AddBuildMenuChoice(BuildingKind);
    2, 3, 4, 5, 6, 7: AssignActorBuildingChoice(BuildingKind, Actor);
  end;
end;

{ ADDRESS: ENGLISH 0x0015074d }
{ ADDRESS: ERWEITERT 0x0015074d }
{ ADDRESS: MAIN 0x0014074d }
procedure BeginOilSpill(var OutputPosition);
var
  AttemptIndex, StepIndex: Integer;
  Coord, Next: GFX.TSignedMapPoint;
  OutCoord: GFX.TSignedMapPoint absolute OutputPosition;
  SpillCenter: GFX.TSignedMapPoint absolute MAP.OilSpillCenterX;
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
{$IFNDEF WIN32}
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
              0: ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Coord)^, MAP.OilSpill1ActorKind);
              1: ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Coord)^, MAP.OilSpill2ActorKind);
              2: ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Coord)^, MAP.OilSpill3ActorKind);
            end;
        end;
      end;
{$IFDEF WIN32}
      Break;
{$ENDIF}
    end;
  end;
  OutCoord := Coord;
  SpillCenter := OutCoord;
  EventCompensationEnabled := DATEN.EndingFinanceColorState[DATEN.FinanceAutoCompensationFlag];
  EventCompensationAmount := ABRECHNE.ComputeActorPropertyValue(DATEN.ActiveCompany) div 100;
  GFX.ScaleCoarseMapDiamondAndRedraw(OutCoord.X, OutCoord.Y, 50, 30, 0);
end;

{ ADDRESS: ENGLISH 0x00150915 }
{ ADDRESS: ERWEITERT 0x00150915 }
{ ADDRESS: MAIN 0x00140915 }
procedure FinishOilSpill;
var
  ActorIndex: Integer;
begin
  GFX.ScaleCoarseMapDiamondAndRedraw(OilSpillCenterX, OilSpillCenterY, 50, 30, 1);
  if EventCompensationEnabled <> 0 then
  begin
    WORLDOBJ.AdjustActorBalance(EventCompensationAmount, DATEN.ActiveCompany);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast, EventCompensationAmount);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
  end;
  for ActorIndex := MAP.ActorSlotHighWaterStart to Integer(ActorSlotHighWater) do
    if (Slots^[ActorIndex].Kind = MAP.OilSpill1ActorKind) or (Slots^[ActorIndex].Kind = MAP.OilSpill2ActorKind) or
      (Slots^[ActorIndex].Kind = MAP.OilSpill3ActorKind) then
    begin
      ANIM.RemoveActorSlot(ActorIndex);
      PrimaryActorTileStateMap^[Slots^[ActorIndex].TileX, Slots^[ActorIndex].TileY] := EmptyActorTileState;
    end;
end;

{ ADDRESS: ENGLISH 0x001509ea }
{ ADDRESS: ERWEITERT 0x001509ea }
{ ADDRESS: MAIN 0x001409ea }
procedure ClearActorOwnedMapObjects(Actor: Byte);
var
  TileY, TileX, ActorIndex: Integer;
  SavedSoundEffectsEnabled: Byte;
{$IFNDEF WIN32}
  PackedTile: Pointer absolute TileX;
{$ENDIF}
begin
  SavedSoundEffectsEnabled := DATEN.GameFeatureFlags[DATEN.FeatureSoundEffects];
  DATEN.GameFeatureFlags[DATEN.FeatureSoundEffects] := 0;
  for TileX := 0 to MAP.LastMapTileIndex do
    for TileY := 0 to MAP.LastMapTileIndex do
      if (not (StructureTileKindMap^[TileX, TileY] in DATEN.TerrainLikeStructureKinds) or
          ((TerrainBaseKindMap^[TileX, TileY] >= FirstRoadTerrainKind) and
            (TerrainBaseKindMap^[TileX, TileY] <= LastRiverBridgeTerrainKind))) and
        (TileOwnerIdMap^[TileX, TileY] = Actor) then
      begin
        WORLDOBJ.DemolishTileOrBuilding({$IFDEF WIN32}Pointer(PackTile(TileX, TileY)){$ELSE}PackedTile{$ENDIF}, 0);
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
  DATEN.GameFeatureFlags[DATEN.FeatureSoundEffects] := SavedSoundEffectsEnabled;
end;

{ ADDRESS: ENGLISH 0x00150b49 }
{ ADDRESS: ERWEITERT 0x00150b49 }
{ ADDRESS: MAIN 0x00140b49 }
procedure ApplyStormSurge;
var
  TileY, TileX, ActorIndex: Integer;
{$IFNDEF WIN32}
  PackedTile: Pointer absolute TileX;
{$ENDIF}
begin
  EventCompensationEnabled := DATEN.EndingFinanceColorState[DATEN.FinanceAutoCompensationFlag];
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
          WORLDOBJ.DemolishTileOrBuilding({$IFDEF WIN32}Pointer(PackTile(TileX, TileY)){$ELSE}PackedTile{$ENDIF}, 0);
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

{ ADDRESS: ENGLISH 0x00150cce }
{ ADDRESS: ERWEITERT 0x00150cce }
{ ADDRESS: MAIN 0x00140cce }
procedure CreditStormSurgeCompensation;
begin
  if EventCompensationEnabled <> 0 then
  begin
    WORLDOBJ.AdjustActorBalance(EventCompensationAmount, DATEN.ActiveCompany);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast, EventCompensationAmount);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
  end;
end;

{ ADDRESS: ENGLISH 0x00150d09 }
{ ADDRESS: ERWEITERT 0x00150d09 }
{ ADDRESS: MAIN 0x00140d09 }
procedure BeginEarthquake;
begin
  EventCompensationAmount := 0;
  EventCompensationEnabled := DATEN.EndingFinanceColorState[DATEN.FinanceAutoCompensationFlag];
end;

{ ADDRESS: ENGLISH 0x00150d1c }
{ ADDRESS: ERWEITERT 0x00150d1c }
{ ADDRESS: MAIN 0x00140d1c }
procedure ApplyEarthquakeDamageBatch;
var
  SampleIndex, TileY, TileX: Word;
{$IFNDEF WIN32}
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
      DemolishTileOrBuilding({$IFDEF WIN32}Pointer(PackTile(TileX, TileY)){$ELSE}PackedTile{$ENDIF}, 0);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00150ddc }
{ ADDRESS: ERWEITERT 0x00150ddc }
{ ADDRESS: MAIN 0x00140ddc }
procedure CreditEarthquakeCompensation;
begin
  if EventCompensationEnabled <> 0 then
  begin
    WORLDOBJ.AdjustActorBalance(EventCompensationAmount, DATEN.ActiveCompany);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast, EventCompensationAmount);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
  end;
end;

{ ADDRESS: ENGLISH 0x00150e17 }
{ ADDRESS: ERWEITERT 0x00150e17 }
{ ADDRESS: MAIN 0x00140e17 }
procedure ShortenRunwaySoapCountdown(Location: LongInt);
var
  EventIndex: Integer;
  Found: Boolean;
  Origin: TMapPoint;
  PackedOrigin: LongInt absolute Origin;
  LocationPoint: TPackedMapPointWords absolute Location;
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

{ ADDRESS: ENGLISH 0x00150ec8 }
{ ADDRESS: ERWEITERT 0x00150ec8 }
{ ADDRESS: MAIN 0x00140ec8 }
function HasSabotageKindAtPosition(Location: LongInt; Kind: Byte): Boolean;
var
  EventIndex: Integer;
  Found: Boolean;
  Origin: TMapPoint;
  PackedOrigin: LongInt absolute Origin;
  LocationPoint: TPackedMapPointWords absolute Location;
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

{ ADDRESS: ENGLISH 0x00150f6c }
{ ADDRESS: ERWEITERT 0x00150f6c }
{ ADDRESS: MAIN 0x00140f6c }
procedure AllocateSabotageAndBuildingEventBuffers;
var
  EventIndex: Integer;
begin
  GetMem(SabotageEvents, SizeOf(TSabotageEventSlots));
  GetMem(BuildingEvents, SizeOf(TBuildingEventSlots));
  FillChar(SabotageEvents^, SizeOf(TSabotageEventSlots), 0);
  FillChar(BuildingEvents^, SizeOf(TBuildingEventSlots), 0);
  { kept: FillChar already cleared every Used flag; dropping the loops changes the generated code. }
  for EventIndex := 1 to SabotageEventSlotCount do
    SabotageEvents^[EventIndex].Used := 0;
  for EventIndex := 1 to BuildingEventSlotCount do
    BuildingEvents^[EventIndex].Used := 0;
end;

{ ADDRESS: ENGLISH 0x00150fec }
{ ADDRESS: ERWEITERT 0x00150fec }
{ ADDRESS: MAIN 0x00140fec }
procedure FreeSabotageBuffer;
begin
  FreeMem(SabotageEvents, SizeOf(TSabotageEventSlots));
end;

{$F-}
{ ADDRESS: ENGLISH 0x00151000 }
{ ADDRESS: ERWEITERT 0x00151000 }
{ ADDRESS: MAIN 0x00141000 }
procedure ClearSabotageTargetAtTile(Y, X: Integer);
var
  TileY, TileX: Integer;
  Kind: Byte;
{$IFNDEF WIN32}
  PackedTile: Pointer absolute X;
{$ENDIF}
begin
  Kind := StructureTileKindMap^[X, Y];
  ClearTileActorsAndSpawnDemolition(Y, X);
  DemolishTileOrBuilding({$IFDEF WIN32}Pointer(PackTile(X, Y)){$ELSE}PackedTile{$ENDIF}, 0);
  ClearToolPreviewActorSlots(Y, X);
  if not (Kind in TerrainLikeStructureKinds) then
    for TileX := X to Footprints^[Kind].Width + X - 1 do
      for TileY := Y to Footprints^[Kind].Height + Y - 1 do
        { kept: original binary passes actor kind 219 here (unused/out-of-range in ANIMDAT1). }
        SpawnActorAtPosition({$IFDEF WIN32}PackTile(TileX, TileY){$ELSE}MAP.PLongIntValue(@TileX)^{$ENDIF}, 219);
end;

{ ADDRESS: ENGLISH 0x001510c6 }
{ ADDRESS: ERWEITERT 0x001510c6 }
{ ADDRESS: MAIN 0x001410c6 }
procedure SpawnSurfChampionshipActors(Y, X: Integer);
var
  TargetY, TargetX, AttemptIndex: Integer;
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF WIN32}absolute X{$ENDIF};
begin
{$IFDEF WIN32}
  XY := PackTile(X, Y);
{$ENDIF}
  for AttemptIndex := 1 to 5 do
    if FindClearFlatWaterTileDistance(15, X, Y, X + 1, Y + 1, @TargetX, @TargetY) <> TileDistanceNotFound then
      case Random(2) of
        0:
          if TrySpawnOriginLinkedActor(XY, TargetY, TargetX, MAP.Surfer1ActorKind) then
            Inc(PrimaryActorTileStateMap^[X, Y]);
        1:
          if TrySpawnOriginLinkedActor(XY, TargetY, TargetX, MAP.Surfer2ActorKind) then
            Inc(PrimaryActorTileStateMap^[X, Y]);
      end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0015117e }
{ ADDRESS: ERWEITERT 0x0015117e }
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
          BuildingEventTennisTournament:
            case StructureTileKindMap^[X, Y] of
              MAP.TennisArenaIdleTileKind, MAP.TennisArenaActiveTileKind:
                case Delay of
                  55: ReplaceBuildingFootprintKind(Y, X, MAP.TennisArenaActiveTileKind);
                  54: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 0);
                  53:
                    ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] :=
                      GFX.MinInt32(100, ActorStatusPtr^.Ratings[TileOwnerIdMap^[X, Y]] + 50);
                  52: MONITOR.QueueNewsMessage(MAP.NewsTennisEventCrowds, TileOwnerIdMap^[X, Y], 0, 0, 0, XY, True);
                  2: GFX.ScaleCoarseMapDiamondAndRedraw(X, Y, 160, 1, 1);
                  1: ReplaceBuildingFootprintKind(Y, X, MAP.TennisArenaIdleTileKind);
                end;
            end;
          BuildingEventSurfChampionship:
            if StructureTileKindMap^[X, Y] in [MAP.FirstSurfVenueIdleTileKind..MAP.LastSurfVenueActiveTileKind] then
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
          BuildingEventMissHoliday:
            if StructureTileKindMap^[X, Y] in [MAP.FirstMissHolidayIdleTileKind..MAP.LastMissHolidayActiveTileKind] then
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
{ ADDRESS: ENGLISH 0x001519d2 }
{ ADDRESS: ERWEITERT 0x001519d2 }
{ ADDRESS: MAIN 0x001419d2 }
procedure ApplySuccessfulSabotageEffects(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF WIN32}absolute X{$ENDIF};
begin
{$IFDEF WIN32}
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
{$IFDEF PLUS}
  ACHIEVE.OnSabotageSuccess(Actor, Kind);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00151b31 }
{ ADDRESS: ERWEITERT 0x00151b31 }
{ ADDRESS: MAIN 0x00141b31 }
procedure ApplyDetectedSabotagePenalty(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF WIN32}absolute X{$ENDIF};
begin
{$IFDEF WIN32}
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
    MAP.SabotageRunwaySoap:
      MONITOR.QueueNewsMessage(MAP.NewsRunwaySoapRemoved, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageConstructionDelay:
      MONITOR.QueueNewsMessage(MAP.NewsBriberyUncovered, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageSmearCampaign:
      MONITOR.QueueNewsMessage(MAP.NewsHotelierSuspected, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
    MAP.SabotageRoad: MONITOR.QueueNewsMessage(MAP.NewsRoadSabotageThwarted, Actor, TileOwnerIdMap^[X, Y], 0, 0, XY, False);
  end;
end;

{ ADDRESS: ENGLISH 0x00151d5e }
{ ADDRESS: ERWEITERT 0x00151d5e }
{ ADDRESS: MAIN 0x00141d5e }
procedure ChargeAndAttemptSabotage(Actor: Byte; Kind: ShortInt; Y, X: Integer; Delay: Word);
var
  { The native calls push Y:X as one stack LongInt. }
  XY: LongInt {$IFNDEF WIN32}absolute X{$ENDIF};
  EventIndex: Integer;
  Queued: Boolean;
begin
{$IFDEF WIN32}
  XY := PackTile(X, Y);
{$ENDIF}
  WORLDOBJ.AdjustActorBalance(-SabotageActions^[Kind].Cost, Actor);
  if Actor = ActiveCompany then
  begin
    GELDMENU.TGeldmenuform(FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast,
      -SabotageActions^[Kind].Cost);
    GELDMENU.TGeldmenuform(FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
    ANIM.SpawnFloatingValueIndicator(XY, SabotageActions^[Kind].Cost);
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

{ ADDRESS: ENGLISH 0x00151f65 }
{ ADDRESS: ERWEITERT 0x00151f65 }
{ ADDRESS: MAIN 0x00141f65 }
procedure RequestSabotageAtTile(Actor: Byte; Kind: ShortInt; Y, X: Integer);
var
  AllowedKindIndex: Integer;
  Coord: GFX.TMapPoint;
  PackedTile: LongInt {$IFNDEF WIN32}absolute X{$ENDIF};
begin
{$IFDEF WIN32}
  PackedTile := PackTile(X, Y);
{$ENDIF}
  if not GFX.IsValidPackedMapPoint(PackedTile) then
    GFX.ShowStatusMessage(MAP.StatusOutsideMap)
  else if TileOwnerIdMap^[X, Y] = Actor then
    GFX.ShowStatusMessage(MAP.StatusAlreadyYours)
  else if (Actor = ActiveCompany) and
    (SabotageActions^[Kind].Cost > WORLDOBJ.GetActorBalance(Actor)) then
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
              SabotageActions^[Kind].AllowedBuildingKinds[AllowedKindIndex] then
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
          if GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[StructureTileKindMap^[X, Y]].ClassID =
            MAP.AirportBuildingClassId then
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

{ ADDRESS: ENGLISH 0x0015232f }
{ ADDRESS: ERWEITERT 0x0015232f }
{ ADDRESS: MAIN 0x0014232f }
procedure WriteSabotageAndBuildingEventState(var StateFile: file);
var
  ReservedSaveBytes: array[0..349] of Byte;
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

{ ADDRESS: ENGLISH 0x001523c9 }
{ ADDRESS: ERWEITERT 0x001523c9 }
{ ADDRESS: MAIN 0x001423c9 }
procedure ReadSabotageAndBuildingEventState(var StateFile: file);
var
  ReservedSaveBytes: array[0..349] of Byte;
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
end.
