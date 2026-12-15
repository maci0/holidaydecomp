unit LANWORLD;

interface

{$IFDEF MULTIPLAYER}
procedure CaptureWorld(var Data: AnsiString);
function ApplyWorld(const Data: AnsiString): Boolean;
procedure RefreshWorldActors;

var
  HostActiveCompany, WorldStatusLocale: Byte;
  WorldStatus: string[255];
  WorldStatusSerial: LongWord;
  WorldStatusCode, WorldStatusTileX, WorldStatusTileY: Word;
  WorldError: string;
{$ENDIF}

implementation

{$IFDEF MULTIPLAYER}
uses SysUtils, ANIM, DARSTELL, DATEN, GELDMENU, GFX, MAP, SCHLUSS;

const
  WorldVersion = 2;
  LastBuildingKind = 126;
  LastActorSprite = 682;
  FirstWorldActor = ActorSlotHighWaterStart;
  MaxWorldActors = LastActorSlotIndex - FirstWorldActor + 1;
  MaxWorldNodes = (LastMapTileIndex + 1) * (LastMapTileIndex + 1);

type
  TWorldHeader = packed record
    Version: Word;
    ActiveCompany, Outcome, CompanyCount, StormSurge: Byte;
    Locale, Day, Month: Byte;
    StatusText: string[255];
    StatusSerial: LongWord;
    StatusCode, StatusTileX, StatusTileY: Word;
    Year: Word;
    OwnerColors: array[0..8] of Byte;
    PlayerNames: array[1..8] of string[32];
    Ledger: TActorLedgerAndWaveView;
    AdvertisingLevels, Ratings: array[1..8] of Byte;
    Renovation: array[0..1] of Byte;
    Accounts1, Accounts2: TFinanceAccountValues;
    History: TFinanceHistoryTable;
    PlacementCount, FirstCount, SecondCount, RegionCount, ActorCount: Word;
  end;

  TWorldMap = packed record
    Height, Ground, Structure, Slope, Variant, Owner, Rating: TTileByteGrid;
    Coarse: TCoarseMapValues;
    Region: TTileWordGrid;
  end;
  PWorldMap = ^TWorldMap;

  TPlacement = packed record
    X, Y, Ticks: Word;
    Kind, Category: Byte;
  end;

  TBuilding = packed record
    X, Y: Word;
    Kind, Age, Distance, Condition: Byte;
    Count: SmallInt;
    UnitValue: LongInt;
    ValueScore: Byte;
  end;

  TRegion = packed record
    Id: Word;
    LandTileCount: Word;
    CompositePercent: Byte;
    BoardTotal: LongInt;
  end;

  TActorFrame = packed record
    X, Y, PixelX, PixelY, Sprite: Word;
  end;
  TWorldActor = packed record
    Kind, SkipOcclusion: Byte;
    Value: LongInt;
    Frames: array[0..3] of TActorFrame;
  end;
  TWorldActors = array of TWorldActor;
  PRegionLink = ^PRegionState;
  PPlacementLink = ^PPlacementNode;

  PFirstBuilding = ^TFirstBuilding;
  PFirstBuildingLink = ^PFirstBuilding;
  TFirstBuilding = packed record
    Kind, Age, Distance: Byte;
    X, Y: Word;
    Condition: Byte;
    Next: PFirstBuilding;
    Padding: array[0..3] of Byte;
    Count: SmallInt;
    UnitValue: LongInt;
    Score: Byte;
    Tail: array[0..20] of Byte;
  end;

  PSecondBuilding = ^TSecondBuilding;
  PSecondBuildingLink = ^PSecondBuilding;
  TSecondBuilding = packed record
    Kind, Age, Distance: Byte;
    X, Y: Word;
    Condition: Byte;
    Next: PSecondBuilding;
    Padding: array[0..8] of Byte;
    Count: Byte;
    UnitValue: LongInt;
    Score: Byte;
  end;

const
  FirstBuildingSizeCheck = 1 div Ord(SizeOf(TFirstBuilding) = FirstRegionChildNodeBytes);
  SecondBuildingSizeCheck = 1 div Ord(SizeOf(TSecondBuilding) = SecondRegionChildNodeBytes);

var
  GuestActors: TWorldActors;
  PlacementHead: PPlacementNode absolute MAP.PlacementHeadOffset;
  FirstHead: PFirstBuilding absolute MAP.FirstRegionChildHeadOffset;
  SecondHead: PSecondBuilding absolute MAP.SecondRegionChildHeadOffset;
  RegionHead: PRegionState absolute MAP.RegionHeadOffset;

function WorldBytes(const Header: TWorldHeader): Integer;
begin
  Result := SizeOf(Header) + SizeOf(TWorldMap) +
    Integer(Header.PlacementCount) * SizeOf(TPlacement) +
    (Integer(Header.FirstCount) + Integer(Header.SecondCount)) * SizeOf(TBuilding) +
    Integer(Header.RegionCount) * SizeOf(TRegion) +
    Integer(Header.ActorCount) * SizeOf(TWorldActor);
end;

procedure CaptureActors(var Actors: TWorldActors);
var
  SavedSlots: PObjectSlotViews;
  SavedFacing: ShortInt;
  Facing, Slot, Count: Integer;
begin
  SetLength(Actors, MaxWorldActors);
  GetMem(SavedSlots, SizeOf(TObjectSlotViews));
  SavedSlots^ := Slots^;
  SavedFacing := MapFacing;
  try
    for Facing := 0 to 3 do
    begin
      Slots^ := SavedSlots^;
      MapFacing := Facing;
      if Facing <> SavedFacing then ANIM.RefreshActorsForViewRotation;
      Count := 0;
      for Slot := FirstWorldActor to LastActorSlotIndex do
        with Slots^[Slot] do
          if (Visible = 1) and (Kind <> 0) then
          begin
            Actors[Count].Kind := Kind;
            Actors[Count].SkipOcclusion := Byte(SkipOcclusionAndTileCleanup <> 0);
            Actors[Count].Value := PActorStates(Slots)^[Slot].KindSpecificValue;
            with Actors[Count].Frames[Facing] do
            begin
              X := TileX;
              Y := TileY;
              PixelX := PixelOffsetX;
              PixelY := PixelOffsetY;
              Sprite := SpriteIndex;
            end;
            Inc(Count);
          end;
    end;
    SetLength(Actors, Count);
  finally
    MapFacing := SavedFacing;
    Slots^ := SavedSlots^;
    FreeMem(SavedSlots, SizeOf(TObjectSlotViews));
  end;
end;

procedure CaptureWorld(var Data: AnsiString);
var
  Header: TWorldHeader;
  Grids: PWorldMap;
  Calendar: PCalendarFieldsView;
  Finance: PFinanceWindowStateView;
  Placement: PPlacementNode;
  First: PFirstBuilding;
  Second: PSecondBuilding;
  Region: PRegionState;
  PlacementData: TPlacement;
  BuildingData: TBuilding;
  RegionData: TRegion;
  Actors: TWorldActors;
  I, Cursor: Integer;

  procedure Write(const Value; Bytes: Integer);
  begin
    Move(Value, Data[Cursor], Bytes);
    Inc(Cursor, Bytes);
  end;

begin
  CaptureActors(Actors);
  FillChar(Header, SizeOf(Header), 0);
  Header.Version := WorldVersion;
  Header.ActiveCompany := ActiveCompany;
  Header.Outcome := LanOutcome;
  Header.CompanyCount := ActorCountBytes[LastConfiguredActorIndex];
  Header.StormSurge := Byte(StormSurgeActive <> 0);
  Calendar := PCalendarFieldsView(GameCalendar);
  Header.Locale := LocaleMode;
  Header.StatusText := LanCompanyStatus;
  Header.StatusSerial := LanCompanyStatusSerial;
  Header.StatusCode := LanCompanyStatusCode;
  Header.StatusTileX := LanCompanyStatusTileX;
  Header.StatusTileY := LanCompanyStatusTileY;
  Header.Day := Calendar^.Day;
  Header.Month := Calendar^.Month;
  Header.Year := Calendar^.Year;
  for I := 1 to 8 do Header.OwnerColors[I] := OwnerColorState.PlayerColorOrder[I - 1];
  for I := 1 to Header.CompanyCount do
  begin
    Header.PlayerNames[I] := TileOwnerDisplayNames[I];
    Header.Ledger.Balances[I] := ActorLedgerAndWave.Balances[I];
    Header.Ledger.LoanBalances[I] := ActorLedgerAndWave.LoanBalances[I];
    Header.Ledger.LoanCharges[I] := ActorLedgerAndWave.LoanCharges[I];
    Header.Ledger.ClassZeroCounts[I] := ActorLedgerAndWave.ClassZeroCounts[I];
    Header.AdvertisingLevels[I] := MinInt32(7, ActorStatusPtr^.AdvertisingLevels[I]);
    Header.Ratings[I] := ActorStatusPtr^.Ratings[I];
  end;
  for I := 0 to 1 do Header.Renovation[I] := RenovationPeriods[I];
  CopyLanFinanceAccounts(Header.Accounts1, Header.Accounts2);
  Finance := PFinanceWindowStateView(FinanceMenuFormPtr);
  Header.History := Finance^.HistoryGraphs^;
  Header.PlacementCount := PlacementNodeCount;
  Header.FirstCount := FirstRegionChildCount;
  Header.SecondCount := SecondRegionChildCount;
  Header.RegionCount := HighestRegionId;
  Header.ActorCount := Length(Actors);
  SetLength(Data, WorldBytes(Header));
  Cursor := 1;
  Write(Header, SizeOf(Header));
  Grids := PWorldMap(@Data[Cursor]);
  Grids^.Height := TerrainHeightMap^;
  Grids^.Ground := TerrainBaseKindMap^;
  Grids^.Structure := StructureTileKindMap^;
  Grids^.Slope := TerrainSlopeKindMap^;
  Grids^.Variant := TileVisualVariantMap^;
  Grids^.Owner := TileOwnerIdMap^;
  Grids^.Rating := TileRatingMap^;
  Grids^.Coarse := CoarseMapValues^;
  Grids^.Region := TileRegionIdHalfMap^;
  Inc(Cursor, SizeOf(TWorldMap));
  Placement := PlacementHead;
  for I := 1 to Header.PlacementCount do
  begin
    PlacementData.X := Placement^.CellX;
    PlacementData.Y := Placement^.CellY;
    PlacementData.Ticks := Placement^.TicksRemaining;
    PlacementData.Kind := Placement^.Kind;
    PlacementData.Category := Placement^.CategoryIndex;
    Write(PlacementData, SizeOf(PlacementData));
    Placement := Placement^.Next;
  end;
  First := FirstHead;
  for I := 1 to Header.FirstCount do
  begin
    BuildingData.X := First^.X;
    BuildingData.Y := First^.Y;
    BuildingData.Kind := First^.Kind;
    BuildingData.Age := First^.Age;
    BuildingData.Distance := First^.Distance;
    BuildingData.Condition := First^.Condition;
    BuildingData.Count := First^.Count;
    BuildingData.UnitValue := First^.UnitValue;
    BuildingData.ValueScore := First^.Score;
    Write(BuildingData, SizeOf(BuildingData));
    First := First^.Next;
  end;
  Second := SecondHead;
  for I := 1 to Header.SecondCount do
  begin
    BuildingData.X := Second^.X;
    BuildingData.Y := Second^.Y;
    BuildingData.Kind := Second^.Kind;
    BuildingData.Age := Second^.Age;
    BuildingData.Distance := Second^.Distance;
    BuildingData.Condition := Second^.Condition;
    BuildingData.Count := Second^.Count;
    BuildingData.UnitValue := Second^.UnitValue;
    BuildingData.ValueScore := Second^.Score;
    Write(BuildingData, SizeOf(BuildingData));
    Second := Second^.Next;
  end;
  Region := RegionHead;
  for I := 1 to Header.RegionCount do
  begin
    RegionData.Id := Region^.RegionId;
    RegionData.LandTileCount := Region^.LandTileCount;
    RegionData.CompositePercent := Region^.CompositePercent;
    RegionData.BoardTotal := Region^.Board1.Total;
    Write(RegionData, SizeOf(RegionData));
    Region := Region^.Next;
  end;
  if Length(Actors) <> 0 then Write(Actors[0], Length(Actors) * SizeOf(TWorldActor));
  Assert(Cursor = Length(Data) + 1);
end;

procedure RefreshWorldActors;
var
  I: Integer;
begin
  FillChar(Slots^[FirstWorldActor], MaxWorldActors * SizeOf(TObjectSlotView), 0);
  for I := 0 to Length(GuestActors) - 1 do
    with Slots^[FirstWorldActor + I], GuestActors[I].Frames[MapFacing] do
    begin
      TileX := X;
      TileY := Y;
      PixelOffsetX := PixelX;
      PixelOffsetY := PixelY;
      SpriteIndex := Sprite;
      Kind := GuestActors[I].Kind;
      SkipOcclusionAndTileCleanup := GuestActors[I].SkipOcclusion;
      Visible := 1;
      PActorStates(Slots)^[FirstWorldActor + I].KindSpecificValue := GuestActors[I].Value;
    end;
end;

function ApplyWorld(const Data: AnsiString): Boolean;
var
  Header: TWorldHeader;
  Grids: PWorldMap;
  Calendar: PCalendarFieldsView;
  Finance: PFinanceWindowStateView;
  Actors: TWorldActors;
  Placement, Placements: PPlacementNode;
  First, FirstList: PFirstBuilding;
  Second, SecondList: PSecondBuilding;
  Region, Regions: PRegionState;
  RegionLink: PRegionLink;
  PlacementLink: PPlacementLink;
  FirstLink: PFirstBuildingLink;
  SecondLink: PSecondBuildingLink;
  PlacementData: TPlacement;
  BuildingData: TBuilding;
  RegionData: TRegion;
  Coverage, RegionIds: PTileByteGrid;
  I, X, Y, Cursor, NodeStart, Kind, ClassId, Width, Height, CellOffset, OriginX, OriginY: Integer;
  Counts, Facing, Series, Sample: Integer;

  procedure Read(var Value; Bytes: Integer);
  begin
    Move(Data[Cursor], Value, Bytes);
    Inc(Cursor, Bytes);
  end;

  function ValidBuilding(Kind: Integer): Boolean;
  begin
    Result := (Kind >= 0) and (Kind <= LastBuildingKind);
    if Result then
      with GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Kind] do
        Result := (Width > 0) and (Height > 0) and (FramePeriod > 0) and (VariantSpan > 0);
  end;

  function ValidGridCell: Boolean;
  var
    Ground, Slope, Variant, Period, GroundIndex, F: Integer;
  begin
    Result := False;
    Kind := Grids^.Structure[X, Y];
    Ground := Grids^.Ground[X, Y];
    Slope := Grids^.Slope[X, Y];
    Variant := Grids^.Variant[X, Y];
    if (Ground > LastBridgeSpanTerrainKind) or (Slope > 18) or (Grids^.Owner[X, Y] > 8) then Exit;
    if ((Kind = 11) and (Variant > 3)) or ((Kind = 52) and (Variant > 5)) then Exit;
    if ((Y = 0) and (Slope = 3)) or ((Y = LastMapTileIndex) and (Slope = 1)) then Exit;
    Period := 1;
    if Kind <> 255 then
    begin
      if not ValidBuilding(Kind) then Exit;
      Period := GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Kind].FramePeriod;
    end;
    if (Ground < FirstRoadTerrainKind) or (Ground >= FirstBridgeSpanTerrainKind) then
    begin
      if Ground >= FirstBridgeSpanTerrainKind then Ground := WaterTerrainKind;
      for F := 0 to 3 do
      begin
        GroundIndex := DATEN.TerrainSlopeTableOffsets[Ground] + PSlopeRotationRows(SlopeRotationTablePtr)^[F, Slope];
        if (GroundIndex > High(TGroundFrameEntries)) or
          (Integer(PGroundFrameEntries(GroundNumberTablePtr)^[GroundIndex].FirstSprite) +
            Variant div Period > High(TGroundSpritePositions)) then Exit;
      end;
    end;
    Result := True;
  end;

begin
  Result := False;
  WorldError := 'header';
  if Length(Data) < SizeOf(Header) + SizeOf(TWorldMap) then Exit;
  Cursor := 1;
  Read(Header, SizeOf(Header));
  if (Header.Version <> WorldVersion) or (Length(Data) <> WorldBytes(Header)) or
    (Header.ActiveCompany < 1) or (Header.ActiveCompany > 2) or (Header.Outcome > 3) or
    (Header.CompanyCount < 2) or (Header.CompanyCount > 8) or (Header.StormSurge > 1) or (Header.Locale > 3) or
    (Header.Month < 1) or (Header.Month > 12) or (Header.Day < 1) or (Header.Day > 31) or
    (Header.ActorCount > MaxWorldActors) or (Integer(Header.RegionCount) > High(SmallInt)) or
    (Integer(Header.FirstCount) + Header.SecondCount + Header.PlacementCount > MaxWorldNodes) then Exit;
  WorldError := 'status';
  if Header.StatusCode = $FFFF then
  begin
    if (Header.StatusTileX > LastMapTileIndex) or (Header.StatusTileY > LastMapTileIndex) then Exit;
  end
  else if Header.StatusCode > High(TStatusMessageTable) then Exit;
  for I := 1 to 8 do
  begin
    if (Header.OwnerColors[I] < 1) or (Header.OwnerColors[I] > 8) then
    begin
      WorldError := 'company color ' + IntToStr(I) + '=' + IntToStr(Header.OwnerColors[I]);
      Exit;
    end;
    if (Ord(Header.PlayerNames[I][0]) > 32) or (Header.AdvertisingLevels[I] > 7) then
    begin
      WorldError := 'company details ' + IntToStr(I);
      Exit;
    end;
  end;
  WorldError := 'renovation period';
  for I := 0 to 1 do
    if Header.Renovation[I] > 5 then Exit;
  WorldError := 'finance history';
  for I := Low(Header.History) to High(Header.History) do
    with Header.History[I] do
    begin
      if (Count > 120) or (First >= 120) or (MaxValue < MinValue) then Exit;
      for Series := 1 to Header.CompanyCount do
        for Sample := 0 to Integer(Count) - 1 do
          if (Rows[(First + Sample) mod 120, Series] < MinValue) or
            (Rows[(First + Sample) mod 120, Series] > MaxValue) then Exit;
    end;

  Grids := PWorldMap(@Data[Cursor]);
  Inc(Cursor, SizeOf(TWorldMap));
  NodeStart := Cursor;
  for X := 0 to LastMapTileIndex do
    for Y := 0 to LastMapTileIndex do
      if not ValidGridCell then
      begin
        WorldError := 'tile ' + IntToStr(X) + ',' + IntToStr(Y) + ' ground=' + IntToStr(Grids^.Ground[X, Y]) +
          ' slope=' + IntToStr(Grids^.Slope[X, Y]) + ' structure=' + IntToStr(Grids^.Structure[X, Y]) +
          ' variant=' + IntToStr(Grids^.Variant[X, Y]) + ' owner=' + IntToStr(Grids^.Owner[X, Y]);
        Exit;
      end;
  WorldError := 'region grid';
  for X := 0 to LastHalfTileIndex do
    for Y := 0 to LastMapTileIndex do
      if (Grids^.Region[X, Y] > Header.RegionCount) and (Grids^.Region[X, Y] <> $FFFF) then Exit;

  New(Coverage);
  RegionIds := nil;
  try
    New(RegionIds);
    FillChar(Coverage^, SizeOf(TTileByteGrid), 0);
    FillChar(RegionIds^, SizeOf(TTileByteGrid), 0);
    WorldError := 'placement';
    for I := 1 to Header.PlacementCount do
    begin
      Read(PlacementData, SizeOf(PlacementData));
      if not ValidBuilding(PlacementData.Kind) then Exit;
      Width := GFX.PFootprintViews(TileRenderDefinitionsPtr)^[PlacementData.Kind].Width;
      Height := GFX.PFootprintViews(TileRenderDefinitionsPtr)^[PlacementData.Kind].Height;
      if (Integer(PlacementData.X) + Width - 1 > LastMapTileIndex) or
        (Integer(PlacementData.Y) + Height - 1 > LastMapTileIndex) then Exit;
      for X := PlacementData.X to Integer(PlacementData.X) + Width - 1 do
        for Y := PlacementData.Y to Integer(PlacementData.Y) + Height - 1 do
          if Grids^.Structure[X, Y] = ConstructionSiteTileKind then Coverage^[X, Y] := 1;
    end;
    WorldError := 'building';
    Counts := Integer(Header.FirstCount) + Header.SecondCount;
    for I := 1 to Counts do
    begin
      Read(BuildingData, SizeOf(BuildingData));
      with BuildingData do
      begin
        if (X > LastMapTileIndex) or (Y > LastMapTileIndex) or not ValidBuilding(Kind) then Exit;
        if (Grids^.Structure[X, Y] <> Kind) or (Coverage^[X, Y] <> 0) then Exit;
        ClassId := GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID;
        if (ClassId < Low(ClassCategories)) or (ClassId > High(ClassCategories)) then Exit;
        ClassId := ClassCategories[ClassId];
        if I <= Header.FirstCount then
        begin
          if ClassId <> 0 then Exit;
        end
        else if (ClassId < 1) or (ClassId > 2) or (Count < 0) or (Count > 255) then Exit;
        Coverage^[X, Y] := 2;
      end;
    end;
    WorldError := 'building coverage';
    for X := 0 to LastMapTileIndex do
      for Y := 0 to LastMapTileIndex do
      begin
        Kind := Grids^.Structure[X, Y];
        if Kind = ConstructionSiteTileKind then
        begin
          if Coverage^[X, Y] <> 1 then Exit;
        end
        else if not (Kind in DATEN.TerrainDisplayStructureKinds) then
        begin
          ClassId := GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Kind].ClassID;
          if (ClassId < Low(ClassCategories)) or (ClassId > High(ClassCategories)) then Exit;
          if ClassCategories[ClassId] in [0, 1, 2] then
          begin
            with GFX.PFootprintViews(TileRenderDefinitionsPtr)^[Kind] do
            begin
              CellOffset := Grids^.Variant[X, Y] mod VariantSpan;
              OriginX := X - (CellOffset mod Width);
              OriginY := Y - (CellOffset div Width);
            end;
            if (OriginX < 0) or (OriginY < 0) then Exit;
            if (Grids^.Structure[OriginX, OriginY] <> Kind) or (Coverage^[OriginX, OriginY] <> 2) then Exit;
          end;
        end;
      end;
    WorldError := 'region';
    for I := 1 to Header.RegionCount do
    begin
      Read(RegionData, SizeOf(RegionData));
      if (RegionData.Id = 0) or (RegionData.Id > Header.RegionCount) then Exit;
      X := RegionData.Id div (LastMapTileIndex + 1);
      Y := RegionData.Id mod (LastMapTileIndex + 1);
      if RegionIds^[X, Y] <> 0 then Exit;
      RegionIds^[X, Y] := 1;
    end;
  finally
    if RegionIds <> nil then Dispose(RegionIds);
    Dispose(Coverage);
  end;

  WorldError := 'actor';
  SetLength(Actors, Header.ActorCount);
  for I := 0 to Length(Actors) - 1 do
  begin
    Read(Actors[I], SizeOf(TWorldActor));
    if (Actors[I].Kind = 0) or (Actors[I].Kind > 80) or (Actors[I].SkipOcclusion > 1) then Exit;
    for Facing := 0 to 3 do
      with Actors[I].Frames[Facing] do
        if (Sprite > LastActorSprite) or (SmallInt(X) < -LastMapTileIndex) or
          (SmallInt(X) > 2 * LastMapTileIndex) or (SmallInt(Y) < -LastMapTileIndex) or
          (SmallInt(Y) > 2 * LastMapTileIndex) then Exit;
  end;

  Assert(Cursor = Length(Data) + 1);
  { Allocate replacement lists before changing the live world. }
  Cursor := NodeStart;
  Placements := nil;
  FirstList := nil;
  SecondList := nil;
  Regions := nil;
  try
    PlacementLink := @Placements;
    for I := 1 to Header.PlacementCount do
    begin
      Read(PlacementData, SizeOf(PlacementData));
      New(Placement);
      FillChar(Placement^, SizeOf(TPlacementNode), 0);
      PlacementLink^ := Placement;
      PlacementLink := @Placement^.Next;
      Placement^.CellX := PlacementData.X;
      Placement^.CellY := PlacementData.Y;
      Placement^.TicksRemaining := PlacementData.Ticks;
      Placement^.Kind := PlacementData.Kind;
      Placement^.CategoryIndex := PlacementData.Category;
    end;
    FirstLink := @FirstList;
    for I := 1 to Header.FirstCount do
    begin
      Read(BuildingData, SizeOf(BuildingData));
      New(First);
      FillChar(First^, SizeOf(TFirstBuilding), 0);
      FirstLink^ := First;
      FirstLink := @First^.Next;
      First^.X := BuildingData.X;
      First^.Y := BuildingData.Y;
      First^.Kind := BuildingData.Kind;
      First^.Age := BuildingData.Age;
      First^.Distance := BuildingData.Distance;
      First^.Condition := BuildingData.Condition;
      First^.Count := BuildingData.Count;
      First^.UnitValue := BuildingData.UnitValue;
      First^.Score := BuildingData.ValueScore;
    end;
    SecondLink := @SecondList;
    for I := 1 to Header.SecondCount do
    begin
      Read(BuildingData, SizeOf(BuildingData));
      New(Second);
      FillChar(Second^, SizeOf(TSecondBuilding), 0);
      SecondLink^ := Second;
      SecondLink := @Second^.Next;
      Second^.X := BuildingData.X;
      Second^.Y := BuildingData.Y;
      Second^.Kind := BuildingData.Kind;
      Second^.Age := BuildingData.Age;
      Second^.Distance := BuildingData.Distance;
      Second^.Condition := BuildingData.Condition;
      Second^.Count := BuildingData.Count;
      Second^.UnitValue := BuildingData.UnitValue;
      Second^.Score := BuildingData.ValueScore;
    end;
    RegionLink := @Regions;
    for I := 1 to Header.RegionCount do
    begin
      Read(RegionData, SizeOf(RegionData));
      New(Region);
      FillChar(Region^, SizeOf(TRegionState), 0);
      RegionLink^ := Region;
      RegionLink := @Region^.Next;
      Region^.RegionId := RegionData.Id;
      Region^.LandTileCount := RegionData.LandTileCount;
      Region^.CompositePercent := RegionData.CompositePercent;
      Region^.Board1.Total := RegionData.BoardTotal;
    end;

    FreeRegionList;
    FreeFirstRegionChildList;
    FreeSecondRegionChildList;
    FreePlacementList;
    RegionHead := Regions;
    FirstHead := FirstList;
    SecondHead := SecondList;
    PlacementHead := Placements;
    Regions := nil;
    FirstList := nil;
    SecondList := nil;
    Placements := nil;
    HighestRegionId := Header.RegionCount;
    FirstRegionChildCount := Header.FirstCount;
    SecondRegionChildCount := Header.SecondCount;
    PlacementNodeCount := Header.PlacementCount;
  finally
    while Placements <> nil do
    begin
      Placement := Placements;
      Placements := Placement^.Next;
      Dispose(Placement);
    end;
    while FirstList <> nil do
    begin
      First := FirstList;
      FirstList := First^.Next;
      Dispose(First);
    end;
    while SecondList <> nil do
    begin
      Second := SecondList;
      SecondList := Second^.Next;
      Dispose(Second);
    end;
    while Regions <> nil do
    begin
      Region := Regions;
      Regions := Region^.Next;
      Dispose(Region);
    end;
  end;

  TerrainHeightMap^ := Grids^.Height;
  TerrainBaseKindMap^ := Grids^.Ground;
  StructureTileKindMap^ := Grids^.Structure;
  TerrainSlopeKindMap^ := Grids^.Slope;
  TileVisualVariantMap^ := Grids^.Variant;
  TileOwnerIdMap^ := Grids^.Owner;
  TileRatingMap^ := Grids^.Rating;
  CoarseMapValues^ := Grids^.Coarse;
  TileRegionIdHalfMap^ := Grids^.Region;
  for X := 0 to LastHalfTileIndex do
    for Y := 0 to LastMapTileIndex do
      if TileRegionIdHalfMap^[X, Y] = $FFFF then TileRegionIdHalfMap^[X, Y] := 0;
  HostActiveCompany := Header.ActiveCompany;
  WorldStatusLocale := Header.Locale;
  WorldStatus := Header.StatusText;
  WorldStatusSerial := Header.StatusSerial;
  WorldStatusCode := Header.StatusCode;
  WorldStatusTileX := Header.StatusTileX;
  WorldStatusTileY := Header.StatusTileY;
  LanOutcome := Header.Outcome;
  ActorCountBytes[LastConfiguredActorIndex] := Header.CompanyCount;
  ActorCountBytes[ComputerOpponentCountIndex] := Header.CompanyCount - 2;
  StormSurgeActive := Header.StormSurge;
  Calendar := PCalendarFieldsView(GameCalendar);
  Calendar^.Day := Header.Day;
  Calendar^.Month := Header.Month;
  Calendar^.Year := Header.Year;
  for I := 1 to 8 do OwnerColorState.PlayerColorOrder[I - 1] := Header.OwnerColors[I];
  for I := 1 to 8 do
  begin
    if I <= 2 then TileOwnerDisplayNames[I] := LanCompanyName(I)
    else TileOwnerDisplayNames[I] := Header.PlayerNames[I];
    PlayerNames[I - 1] := TileOwnerDisplayNames[I];
  end;
  ActorLedgerAndWave.Balances := Header.Ledger.Balances;
  ActorLedgerAndWave.LoanBalances := Header.Ledger.LoanBalances;
  ActorLedgerAndWave.LoanCharges := Header.Ledger.LoanCharges;
  ActorLedgerAndWave.ClassZeroCounts := Header.Ledger.ClassZeroCounts;
  for I := 1 to Header.CompanyCount do
  begin
    ActorStatusPtr^.AdvertisingLevels[I] := Header.AdvertisingLevels[I];
    ActorStatusPtr^.Ratings[I] := Header.Ratings[I];
  end;
  Finance := PFinanceWindowStateView(FinanceMenuFormPtr);
  Finance^.HistoryGraphs^ := Header.History;
  for I := 0 to 1 do RenovationPeriods[I] := Header.Renovation[I];
  ApplyLanFinanceAccounts(Header.Accounts1, Header.Accounts2);
  GuestActors := Actors;
  RefreshWorldActors;
  WorldError := '';
  Result := True;
end;
{$ENDIF}

end.
