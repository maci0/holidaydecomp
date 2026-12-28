unit EREIGN;
{ Pascal reconstruction of German code segment 18 (24990 bytes).
  Role: event actors and construction previews.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses UBERMENU;

type
  TEventSite = packed record
    X, Y: Word;
    { Variants gate the decreasing and increasing ElevationPixels paths. }
    PrimaryDescentVariant, PrimaryAscentVariant: Word;
    Kind, AlternateX, AlternateY: Word;
    AlternateDescentVariant, AlternateAscentVariant: Word;
  end;
  TEventSiteTable = array[0..11] of TEventSite;
const
  EventSitesSizeCheck = 1 div Ord(SizeOf(TEventSiteTable) = 216);
var
  EventSites: TEventSiteTable absolute UBERMENU.EventSiteBackingBytes;
type
  TSpawnOffset = packed record X1, Y1, X2, Y2, X3, Y3: SmallInt; end;
  TSpawnOffsetTable = array[0..3] of TSpawnOffset;
const
  SpawnOffsetsSizeCheck = 1 div Ord(SizeOf(TSpawnOffsetTable) = 48);
var
  SpawnOffsets: TSpawnOffsetTable absolute UBERMENU.SpawnOffsetBackingBytes;
procedure UpdateConstructionPreview;
procedure UpdateMapToolPreview;
procedure RenderMapToolPreview;
procedure RestoreObjectBackgroundRects;
procedure RestoreSortedObjectBackgroundRects;
procedure SpawnActorsForTileKind(Coord: LongInt);
procedure SpawnWorldAndViewportActors;
procedure AdvanceActorEventState(ActorIndex: Word);
procedure AdvanceEventActors;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANCODE, LANSOUND, MAPRENDER, PLUSVIEW, {$ENDIF}
  WinProcs, WinTypes, DUMMY, BACKGROU, DATEN, BAUMENU, MAPCURS, GFX, DARSTELL, WAVEFX, SCHLUSS, WORLDOBJ,
  ANIM, OBJEKT, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, BACKGROU, DUMMY, DATEN, BAUMENU, MAPCURS, GFX, DARSTELL, SCHLUSS, WORLDOBJ, ANIM,
  OBJEKT, SOUND, WAVEFX, MAP;
{$ENDIF}

var
  SignedSlots: ANIM.PSignedActorSlots absolute MAP.Slots;
  CoordinateFrameBanks: ANIM.PCoordinateFrameBanks absolute MAP.ActorCoordinateFrameTablePtr;
  Footprints: GFX.PFootprintViews absolute MAP.TileRenderDefinitionsPtr;

{ ADDRESS: ENGLISH 0x00130014 }
{ ADDRESS: ERWEITERT 0x00130014 }
{ ADDRESS: MAIN 0x00120014 }
procedure UpdateConstructionPreview;
const
  PreviewActorSlotsSizeCheck = 1 div Ord(SizeOf(MAP.TActorStates) = 64040);
  SabotageActionsSizeCheck = 1 div Ord(SizeOf(MAP.TSabotageActions) = 5058);
  FootprintTableSizeCheck = 1 div Ord(SizeOf(GFX.TAllocatedFootprintTable) = 2032);
  PlacementRuleTableSizeCheck = 1 div Ord(SizeOf(GFX.TAllocatedPlacementRuleTable) = 2540);
var
  ScanX, ScanY, SlotIndex: Integer;
  ConstructionCost: LongInt;
  PreviewInvalid: Boolean;
  AllowedKindIndex: Integer;
  StartX: SmallInt absolute MAP.DragPreviewStartX;
  StartY: SmallInt absolute MAP.DragPreviewStartY;
  Endpoint: GFX.TSignedMapPoint absolute MAP.DragPreviewEnd;
  Origin: GFX.TSignedMapPoint absolute MAP.PreviewOriginStorage;
  PreviewKind: Word absolute MAP.PreviewKindStorage;
begin
  if (MAP.ActiveMapToolMode = MapToolConstructionLine) and (MAP.DragPreviewActiveFlag = 1) then
  begin
    MAP.ToolPreviewState.ActorCount := 0;
    Endpoint.X := MAP.HoveredTileX;
    Endpoint.Y := MAP.HoveredTileY;
    if (MAP.PointerInput.DragStartTerrainKind <> MAP.WaterTerrainKind) and
      (MAP.PointerInput.DragStartTerrainKind <> MAP.ShoreTerrainKind) then
    begin
      if Abs(Endpoint.X - StartX) > Abs(Endpoint.Y - StartY) then
      begin
        if StartX < Endpoint.X then
        begin
          ScanX := StartX;
          while (UBERMENU.CanExtendConstructionDragLine(ScanX, StartY) = True) and (ScanX <= Endpoint.X) do
          begin
            if (DUMMY.ReadBoundedStructureTileKind(ScanX, StartY) = MAP.EmptyStructureTileKind) or
              (DUMMY.ReadBoundedStructureTileKind(ScanX, StartY) = PalmTreeTileKind) then
            begin
              SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
              MAP.Slots^[SlotIndex].TileX := ScanX;
              MAP.Slots^[SlotIndex].TileY := StartY;
              MAP.Slots^[SlotIndex].PixelOffsetX := 0;
              MAP.Slots^[SlotIndex].PixelOffsetY := 0;
              MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
              MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
              MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
                ANIM.GetRotatedSlopeKind(ScanX, StartY);
              MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
              MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
              MAP.Slots^[SlotIndex].Visible := 1;
              MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
              ANIM.SaveActorBackgroundForDrawing(SlotIndex);
              Inc(MAP.ToolPreviewState.ActorCount);
            end;
            Inc(ScanX);
          end;
        end
        else
        begin
          ScanX := StartX;
          while (UBERMENU.CanExtendConstructionDragLine(ScanX, StartY) = True) and (ScanX >= Endpoint.X) do
          begin
            if (DUMMY.ReadBoundedStructureTileKind(ScanX, StartY) = MAP.EmptyStructureTileKind) or
              (DUMMY.ReadBoundedStructureTileKind(ScanX, StartY) = PalmTreeTileKind) then
            begin
              SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
              MAP.Slots^[SlotIndex].TileX := ScanX;
              MAP.Slots^[SlotIndex].TileY := StartY;
              MAP.Slots^[SlotIndex].PixelOffsetX := 0;
              MAP.Slots^[SlotIndex].PixelOffsetY := 0;
              MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
              MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
              MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
                ANIM.GetRotatedSlopeKind(ScanX, StartY);
              MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
              MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
              MAP.Slots^[SlotIndex].Visible := 1;
              MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
              ANIM.SaveActorBackgroundForDrawing(SlotIndex);
              Inc(MAP.ToolPreviewState.ActorCount);
            end;
            Dec(ScanX);
          end;
        end;
      end
      else if StartY < Endpoint.Y then
      begin
        ScanY := StartY;
        while (UBERMENU.CanExtendConstructionDragLine(StartX, ScanY) = True) and (ScanY <= Endpoint.Y) do
        begin
          if (DUMMY.ReadBoundedStructureTileKind(StartX, ScanY) = MAP.EmptyStructureTileKind) or
            (DUMMY.ReadBoundedStructureTileKind(StartX, ScanY) = PalmTreeTileKind) then
          begin
            SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
            MAP.Slots^[SlotIndex].TileX := StartX;
            MAP.Slots^[SlotIndex].TileY := ScanY;
            MAP.Slots^[SlotIndex].PixelOffsetX := 0;
            MAP.Slots^[SlotIndex].PixelOffsetY := 0;
            MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
            MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
            MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
              ANIM.GetRotatedSlopeKind(StartX, ScanY);
            MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
            MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
            MAP.Slots^[SlotIndex].Visible := 1;
            MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
            ANIM.SaveActorBackgroundForDrawing(SlotIndex);
            Inc(MAP.ToolPreviewState.ActorCount);
          end;
          Inc(ScanY);
        end;
      end
      else
      begin
        ScanY := StartY;
        while (UBERMENU.CanExtendConstructionDragLine(StartX, ScanY) = True) and (ScanY >= Endpoint.Y) do
        begin
          if (DUMMY.ReadBoundedStructureTileKind(StartX, ScanY) = MAP.EmptyStructureTileKind) or
            (DUMMY.ReadBoundedStructureTileKind(StartX, ScanY) = PalmTreeTileKind) then
          begin
            SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
            MAP.Slots^[SlotIndex].TileX := StartX;
            MAP.Slots^[SlotIndex].TileY := ScanY;
            MAP.Slots^[SlotIndex].PixelOffsetX := 0;
            MAP.Slots^[SlotIndex].PixelOffsetY := 0;
            MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
            MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
            MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
              ANIM.GetRotatedSlopeKind(StartX, ScanY);
            MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
            MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
            MAP.Slots^[SlotIndex].Visible := 1;
            MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
            ANIM.SaveActorBackgroundForDrawing(SlotIndex);
            Inc(MAP.ToolPreviewState.ActorCount);
          end;
          Dec(ScanY);
        end;
      end;
    end
    else if Abs(Endpoint.X - StartX) > Abs(Endpoint.Y - StartY) then
    begin
      if StartX < Endpoint.X then
      begin
        ScanX := StartX;
        while (UBERMENU.CanPlaceConstructionCrossingTile(ScanX, StartY) = True) and (ScanX <= Endpoint.X) do
        begin
          SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
          MAP.Slots^[SlotIndex].TileX := ScanX;
          MAP.Slots^[SlotIndex].TileY := StartY;
          MAP.Slots^[SlotIndex].PixelOffsetX := 0;
          MAP.Slots^[SlotIndex].PixelOffsetY := 0;
          MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
          MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
          MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
            ANIM.GetRotatedSlopeKind(ScanX, StartY);
          MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
          MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
          MAP.Slots^[SlotIndex].Visible := 1;
          MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
          ANIM.SaveActorBackgroundForDrawing(SlotIndex);
          Inc(MAP.ToolPreviewState.ActorCount);
          Inc(ScanX);
        end;
      end
      else
      begin
        ScanX := StartX;
        while (UBERMENU.CanPlaceConstructionCrossingTile(ScanX, StartY) = True) and (ScanX >= Endpoint.X) do
        begin
          SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
          MAP.Slots^[SlotIndex].TileX := ScanX;
          MAP.Slots^[SlotIndex].TileY := StartY;
          MAP.Slots^[SlotIndex].PixelOffsetX := 0;
          MAP.Slots^[SlotIndex].PixelOffsetY := 0;
          MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
          MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
          MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
            ANIM.GetRotatedSlopeKind(ScanX, StartY);
          MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
          MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
          MAP.Slots^[SlotIndex].Visible := 1;
          MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
          ANIM.SaveActorBackgroundForDrawing(SlotIndex);
          Inc(MAP.ToolPreviewState.ActorCount);
          Dec(ScanX);
        end;
      end;
    end
    else if StartY < Endpoint.Y then
    begin
      ScanY := StartY;
      while (UBERMENU.CanPlaceConstructionCrossingTile(StartX, ScanY) = True) and (ScanY <= Endpoint.Y) do
      begin
        SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
        MAP.Slots^[SlotIndex].TileX := StartX;
        MAP.Slots^[SlotIndex].TileY := ScanY;
        MAP.Slots^[SlotIndex].PixelOffsetX := 0;
        MAP.Slots^[SlotIndex].PixelOffsetY := 0;
        MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
        MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
        MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
          ANIM.GetRotatedSlopeKind(StartX, ScanY);
        MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
        MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
        MAP.Slots^[SlotIndex].Visible := 1;
        MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
        ANIM.SaveActorBackgroundForDrawing(SlotIndex);
        Inc(MAP.ToolPreviewState.ActorCount);
        Inc(ScanY);
      end;
    end
    else
    begin
      ScanY := StartY;
      while (UBERMENU.CanPlaceConstructionCrossingTile(StartX, ScanY) = True) and (ScanY >= Endpoint.Y) do
      begin
        SlotIndex := MAP.ToolPreviewState.ActorCount + 1;
        MAP.Slots^[SlotIndex].TileX := StartX;
        MAP.Slots^[SlotIndex].TileY := ScanY;
        MAP.Slots^[SlotIndex].PixelOffsetX := 0;
        MAP.Slots^[SlotIndex].PixelOffsetY := 0;
        MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
        MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
        MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
          ANIM.GetRotatedSlopeKind(StartX, ScanY);
        MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
        MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
        MAP.Slots^[SlotIndex].Visible := 1;
        MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
        ANIM.SaveActorBackgroundForDrawing(SlotIndex);
        Inc(MAP.ToolPreviewState.ActorCount);
        Dec(ScanY);
      end;
    end;
  end
  else
  begin
    Origin.X := MAP.HoveredTileX;
    Origin.Y := MAP.HoveredTileY;
    if Origin.X < 0 then Origin.X := 0;
    if Origin.Y < 0 then Origin.Y := 0;
    if Origin.X > MAP.LastMapTileIndex then Origin.X := MAP.LastMapTileIndex;
    if Origin.Y > MAP.LastMapTileIndex then Origin.Y := MAP.LastMapTileIndex;
    if (MAP.ActiveMapToolMode = MapToolDemolish) or (MAP.ActiveMapToolMode = MapToolSabotage) then
      if (DUMMY.ReadBoundedStructureTileKind(MAP.HoveredTileX, MAP.HoveredTileY) < MAP.EmptyStructureTileKind) and
        (DUMMY.ReadBoundedStructureTileKind(MAP.HoveredTileX, MAP.HoveredTileY) <> PalmTreeTileKind) then
      begin
        GFX.NormalizeMapPoint(MAP.HoveredTilePosition, GFX.PMapPoint(@Origin)^);
        PreviewKind := DUMMY.ReadBoundedStructureTileKind(Origin.X, Origin.Y);
      end;
    MAP.ToolPreviewState.ActorCount := 0;
    PreviewInvalid := False;
    if (MAP.ActiveMapToolMode <> MapToolDemolish) and (MAP.ActiveMapToolMode <> MapToolConstructionLine) and
      (MAP.ActiveMapToolMode <> MapToolSabotage) then
    begin
      PreviewKind := MAP.SelectedConstructionKindWord;
      if GFX.ValidateTilePlacement(Origin.X, Origin.Y, Byte(PreviewKind), ActiveCompany,
        ConstructionCost) = MAP.StatusSuccess then
        PreviewInvalid := False
      else
        PreviewInvalid := True;
    end
    else if MAP.ActiveMapToolMode = MapToolConstructionLine then
    begin
      PreviewKind := 0;
      if GFX.IsValidPackedMapPoint(LongInt(Origin)) then
      begin
        if (UBERMENU.CanPlaceConstructionCrossingTile(Origin.X, Origin.Y) or
            UBERMENU.CanPlaceConstructionGroundTile(Origin.X, Origin.Y)) and
          not (WORLDOBJ.GetActorBalance(ActiveCompany) < MAP.ConstructionCosts.LinePlacementPerTile) then
        begin
          if (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] >= MAP.FirstRiverBridgeTerrainKind) and
            (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] <= MAP.LastRiverTerrainKind) then
            PreviewInvalid := not (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] in DATEN.RestrictedLineTerrainKinds)
          else
            PreviewInvalid := False;
        end
        else
          PreviewInvalid := True;
      end
      else
        PreviewInvalid := True;
    end
    else if MAP.ActiveMapToolMode = MapToolSabotage then
    begin
      PreviewInvalid := True;
      if GFX.IsValidPackedMapPoint(LongInt(Origin)) then
        if MAP.TileOwnerIdMap^[Origin.X, Origin.Y] <> ActiveCompany then
          { The "Boolean(1) and" and empty then-branch are kept: changing them alters the generated code. }
          if Boolean(1) and
            (MAP.PSabotageActions(MAP.SabotageActionsPtr)^[MAP.AuctionDecisions.SelectedSabotageItem].Cost >
              WORLDOBJ.GetActorBalance(ActiveCompany)) then
          else
            case MAP.AuctionDecisions.SelectedSabotageItem of
              MAP.SabotagePiranhas:
                if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) then
                begin
                  AllowedKindIndex := 0;
                  while AllowedKindIndex <= 5 do
                  begin
                    if MAP.StructureTileKindMap^[Origin.X, Origin.Y] =
                      MAP.PSabotageActions(MAP.SabotageActionsPtr)^[
                        MAP.AuctionDecisions.SelectedSabotageItem].AllowedBuildingKinds[AllowedKindIndex] then
                    begin
                      AllowedKindIndex := 5;
                      PreviewInvalid := False;
                    end;
                    Inc(AllowedKindIndex);
                  end;
                end;
              MAP.SabotageSharkDiver:
                if (MAP.TerrainSlopeKindMap^[Origin.X, Origin.Y] = MAP.FlatTerrainSlopeKind) and
                  (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] = MAP.WaterTerrainKind) then
                  PreviewInvalid := False;
              MAP.SabotageBomb:
                if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) then
                  PreviewInvalid := False;
              MAP.SabotageStinkBomb:
                if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) then
                  PreviewInvalid := False;
              MAP.SabotageRats:
                if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) then
                  PreviewInvalid := False;
              MAP.SabotageRunwaySoap:
                if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) and
                  (GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[
                      MAP.StructureTileKindMap^[Origin.X, Origin.Y]].ClassID = MAP.AirportBuildingClassId) then
                  PreviewInvalid := False;
              MAP.SabotageConstructionDelay:
                if MAP.StructureTileKindMap^[Origin.X, Origin.Y] = MAP.ConstructionSiteTileKind then
                  PreviewInvalid := False;
              MAP.SabotageSmearCampaign:
                if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) then
                  PreviewInvalid := False;
              MAP.SabotageRoad:
                if (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] >= MAP.FirstRoadTerrainKind) and
                  (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] <= MAP.LastRiverBridgeTerrainKind) then
                  PreviewInvalid := False;
            end;
    end;
    for ScanX := 0 to Word(Footprints^[PreviewKind].Width) - 1 do
      for ScanY := 0 to Word(Footprints^[PreviewKind].Height) - 1 do
      begin
        SlotIndex := ScanY + 1 +
          Integer(Word(Footprints^[PreviewKind].Height) * Word(ScanX));
        case MAP.ActiveMapToolMode of
          MapToolDemolish, MapToolSabotage:
            if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in DATEN.TerrainLikeStructureKinds) then
            begin
              if not PreviewInvalid then
              begin
                MAP.Slots^[SlotIndex].TileX := Origin.X + ScanX;
                MAP.Slots^[SlotIndex].TileY := Origin.Y + ScanY;
                MAP.Slots^[SlotIndex].PixelOffsetX := 0;
                MAP.Slots^[SlotIndex].PixelOffsetY := 0;
                MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
                MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
                MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
                  ANIM.GetRotatedSlopeKind(Origin.X + ScanX, Origin.Y + ScanY);
                MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
                MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
                MAP.Slots^[SlotIndex].Visible := 1;
                MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
                ANIM.SaveActorBackgroundForDrawing(SlotIndex);
                Inc(MAP.ToolPreviewState.ActorCount);
              end
              else
              begin
                MAP.Slots^[SlotIndex].TileX := Origin.X + ScanX;
                MAP.Slots^[SlotIndex].TileY := Origin.Y + ScanY;
                MAP.Slots^[SlotIndex].PixelOffsetX := 0;
                MAP.Slots^[SlotIndex].PixelOffsetY := 0;
                MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
                MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
                MAP.Slots^[SlotIndex].SpriteIndex := MAP.RedTileOverlaySpriteBase +
                  ANIM.GetRotatedSlopeKind(Origin.X + ScanX, Origin.Y + ScanY);
                MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
                MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
                MAP.Slots^[SlotIndex].Visible := 1;
                MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
                ANIM.SaveActorBackgroundForDrawing(SlotIndex);
                Inc(MAP.ToolPreviewState.ActorCount);
              end;
            end
            else
            begin
{$IFDEF WIN32}
              Exit;
{$ELSE}
              ScanX := Word(Footprints^[PreviewKind].Width) - 1;
              ScanY := Word(Footprints^[PreviewKind].Height) - 1;
{$ENDIF}
            end;
        else
          if not PreviewInvalid then
          begin
            MAP.Slots^[SlotIndex].TileX := Origin.X + ScanX;
            MAP.Slots^[SlotIndex].TileY := Origin.Y + ScanY;
            MAP.Slots^[SlotIndex].PixelOffsetX := 0;
            MAP.Slots^[SlotIndex].PixelOffsetY := 0;
            MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
            MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
            MAP.Slots^[SlotIndex].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
              ANIM.GetRotatedSlopeKind(Origin.X + ScanX, Origin.Y + ScanY);
            MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
            MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
            MAP.Slots^[SlotIndex].Visible := 1;
            MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
            ANIM.SaveActorBackgroundForDrawing(SlotIndex);
            Inc(MAP.ToolPreviewState.ActorCount);
          end
          else
          begin
            MAP.Slots^[SlotIndex].TileX := Origin.X + ScanX;
            MAP.Slots^[SlotIndex].TileY := Origin.Y + ScanY;
            MAP.Slots^[SlotIndex].PixelOffsetX := 0;
            MAP.Slots^[SlotIndex].PixelOffsetY := 0;
            MAP.Slots^[SlotIndex].UnusedSlotFlag := 1;
            MAP.Slots^[SlotIndex].SkipOcclusionAndTileCleanup := 1;
            MAP.Slots^[SlotIndex].SpriteIndex := MAP.RedTileOverlaySpriteBase +
              ANIM.GetRotatedSlopeKind(Origin.X + ScanX, Origin.Y + ScanY);
            MAP.ToolPreviewState.TileX := MAP.Slots^[SlotIndex].TileX;
            MAP.ToolPreviewState.TileY := MAP.Slots^[SlotIndex].TileY;
            MAP.Slots^[SlotIndex].Visible := 1;
            MAP.Slots^[SlotIndex].Kind := MAP.ConstructionPreviewActorKind;
            ANIM.SaveActorBackgroundForDrawing(SlotIndex);
            Inc(MAP.ToolPreviewState.ActorCount);
          end;
        end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x0013124f }
{ ADDRESS: ERWEITERT 0x0013124f }
{ ADDRESS: MAIN 0x0012124f }
procedure UpdateMapToolPreview;
begin
  case Integer(ActiveMapToolMode) of
    MapToolRaiseTerrain, MapToolLowerTerrain:
      begin
        ReadCursorMapCellAbovePointer(HoveredTileX);
        { kept: the mode 6 and 7 arms below set Kind again before any read; dropping this store changes the generated code. }
        Slots^[0].Kind := MAP.EmptyActorKind;
        ToolPreviewState.ActorCount := 0;
        SignedSlots^[0].TileX := HoveredTileX;
        SignedSlots^[0].TileY := HoveredTileY;
        Slots^[0].PixelOffsetX := 25;
        Slots^[0].PixelOffsetY := 6;
        Slots^[0].UnusedSlotFlag := 1;
        Slots^[0].SkipOcclusionAndTileCleanup := 1;
        Inc(ToolPreviewState.AnimationFrame);
        if ToolPreviewState.AnimationFrame > 7 then
          ToolPreviewState.AnimationFrame := 0;
        case ActiveMapToolMode of
          MapToolRaiseTerrain:
            begin
              Slots^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 16;
              Slots^[0].Kind := MAP.RaiseTerrainPreviewActorKind;
            end;
          MapToolLowerTerrain:
            begin
              Slots^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 8;
              Slots^[0].Kind := MAP.LowerTerrainPreviewActorKind;
            end;
        end;
        ProjectedTileColumn := (SignedSlots^[0].TileX - Integer(ViewportOriginX) -
          (SignedSlots^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
        ProjectedTileRow := SignedSlots^[0].TileX - Integer(ViewportOriginX) +
          (SignedSlots^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := SignedSlots^[0].TileX;
        ToolPreviewState.TileY := SignedSlots^[0].TileY;
        Slots^[0].Visible := 1;
        SaveActorBackgroundForDrawing(0);
      end;
    MapToolDemolish..MapToolSabotage:
      begin
        ReadCursorMapCell(HoveredTileX);
        Slots^[0].Kind := MAP.EmptyActorKind;
        ToolPreviewState.ActorCount := 0;
        UpdateConstructionPreview;
        if ActiveMapToolMode = MapToolDemolish then
        begin
          Slots^[0].Kind := MAP.DemolishPreviewActorKind;
          SignedSlots^[0].TileX := HoveredTileX;
          SignedSlots^[0].TileY := HoveredTileY;
          Slots^[0].PixelOffsetX := 16;
          Slots^[0].PixelOffsetY := 0;
          Slots^[0].UnusedSlotFlag := 1;
          Slots^[0].SkipOcclusionAndTileCleanup := 1;
          Inc(ToolPreviewState.AnimationFrame);
          if ToolPreviewState.AnimationFrame > 7 then
            ToolPreviewState.AnimationFrame := 0;
          Slots^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 60;
          ProjectedTileColumn := (SignedSlots^[0].TileX - Integer(ViewportOriginX) -
            (SignedSlots^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
          ProjectedTileRow := SignedSlots^[0].TileX - Integer(ViewportOriginX) +
            (SignedSlots^[0].TileY - Integer(ViewportOriginY));
          ToolPreviewState.TileX := SignedSlots^[0].TileX;
          ToolPreviewState.TileY := SignedSlots^[0].TileY;
          Slots^[0].Visible := 1;
          SaveActorBackgroundForDrawing(0);
        end;
        if ActiveMapToolMode = MapToolSabotage then
        begin
          Slots^[0].Kind := MAP.SabotagePreviewActorKind;
          SignedSlots^[0].TileX := HoveredTileX;
          SignedSlots^[0].TileY := HoveredTileY;
          Slots^[0].PixelOffsetX := 22;
          Slots^[0].PixelOffsetY := 0;
          Slots^[0].UnusedSlotFlag := 1;
          Slots^[0].SkipOcclusionAndTileCleanup := 1;
          Inc(ToolPreviewState.AnimationFrame);
          if ToolPreviewState.AnimationFrame > 7 then
            ToolPreviewState.AnimationFrame := 0;
          Slots^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 68;
          { Subtracts 1000 where the sibling arms add it; the native code does the same. }
          ProjectedTileColumn := (SignedSlots^[0].TileX - Integer(ViewportOriginX) -
            (SignedSlots^[0].TileY - Integer(ViewportOriginY)) - 1000) div 2 - 500;
          ProjectedTileRow := SignedSlots^[0].TileX - Integer(ViewportOriginX) +
            (SignedSlots^[0].TileY - Integer(ViewportOriginY));
          ToolPreviewState.TileX := SignedSlots^[0].TileX;
          ToolPreviewState.TileY := SignedSlots^[0].TileY;
          Slots^[0].Visible := 1;
          SaveActorBackgroundForDrawing(0);
        end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x0013155b }
{ ADDRESS: ERWEITERT 0x0013155b }
{ ADDRESS: MAIN 0x0012155b }
procedure RenderMapToolPreview;
var
  ActorIndex: Integer;
begin
  case Integer(ActiveMapToolMode) of
    MapToolRaiseTerrain, MapToolLowerTerrain:
      begin
        case ActiveMapToolMode of
          MapToolRaiseTerrain: SignedSlots^[0].SignedSpriteIndex := ToolPreviewState.AnimationFrame + 16;
          MapToolLowerTerrain: SignedSlots^[0].SignedSpriteIndex := ToolPreviewState.AnimationFrame + 8;
        end;
        ProjectedTileColumn := (SignedSlots^[0].TileX - Integer(ViewportOriginX) -
          (SignedSlots^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
        ProjectedTileRow := SignedSlots^[0].TileX - Integer(ViewportOriginX) +
          (SignedSlots^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := SignedSlots^[0].TileX;
        ToolPreviewState.TileY := SignedSlots^[0].TileY;
        Slots^[0].Visible := 1;
        DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 1);
      end;
    MapToolDemolish..MapToolSabotage:
      begin
        if ToolPreviewState.ActorCount <> 0 then
          { The "+ 1 - 1" is kept: dropping it changes the generated code. }
          for ActorIndex := 1 to ToolPreviewState.ActorCount + 1 - 1 do
          begin
            ProjectedTileColumn := (SignedSlots^[ActorIndex].TileX - Integer(ViewportOriginX) -
              (SignedSlots^[ActorIndex].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
            ProjectedTileRow := SignedSlots^[ActorIndex].TileX - Integer(ViewportOriginX) +
              (SignedSlots^[ActorIndex].TileY - Integer(ViewportOriginY));
            ToolPreviewState.TileX := SignedSlots^[ActorIndex].TileX;
            ToolPreviewState.TileY := SignedSlots^[ActorIndex].TileY;
            Slots^[ActorIndex].Visible := 1;
            DrawSceneSprite(ActorIndex, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 7, 4, 0);
          end;
        if ActiveMapToolMode = MapToolDemolish then
        begin
          SignedSlots^[0].SignedSpriteIndex := ToolPreviewState.AnimationFrame + 60;
          ProjectedTileColumn := (SignedSlots^[0].TileX - Integer(ViewportOriginX) -
            (SignedSlots^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
          ProjectedTileRow := SignedSlots^[0].TileX - Integer(ViewportOriginX) +
            (SignedSlots^[0].TileY - Integer(ViewportOriginY));
          ToolPreviewState.TileX := SignedSlots^[0].TileX;
          ToolPreviewState.TileY := SignedSlots^[0].TileY;
          Slots^[0].Visible := 1;
          DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 0);
        end;
        if ActiveMapToolMode = MapToolSabotage then
        begin
          SignedSlots^[0].SignedSpriteIndex := ToolPreviewState.AnimationFrame + 68;
          ProjectedTileColumn := (SignedSlots^[0].TileX - Integer(ViewportOriginX) -
            (SignedSlots^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
          ProjectedTileRow := SignedSlots^[0].TileX - Integer(ViewportOriginX) +
            (SignedSlots^[0].TileY - Integer(ViewportOriginY));
          ToolPreviewState.TileX := SignedSlots^[0].TileX;
          ToolPreviewState.TileY := SignedSlots^[0].TileY;
          Slots^[0].Visible := 1;
          DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 0);
        end;
      end;
  end;
end;

{$IFDEF PLUS}
procedure RestoreMapActorBackground(SlotIndex: Word);
var
  X, Y: SmallInt;
begin
  X := SmallInt(Slots^[SlotIndex].ScreenLeft);
  Y := SmallInt(Slots^[SlotIndex].ScreenTop);
  if MAPRENDER.MapReady then
    MAPRENDER.RestoreBackingRect(X, Y, Slots^[SlotIndex].ScreenWidth, Slots^[SlotIndex].ScreenHeight)
  else
    PLUSVIEW.MapSurfaceBlt(MAP.MainMapCanvasHandle, X, Y, Slots^[SlotIndex].ScreenWidth,
      Slots^[SlotIndex].ScreenHeight, MAP.SharedBitmapSlots.BackgroundCanvasDC, X, Y, WinTypes.SRCCOPY);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00131836 }
{ ADDRESS: ERWEITERT 0x00131836 }
{ ADDRESS: MAIN 0x00121836 }
procedure RestoreObjectBackgroundRects;
var
  SlotIndex: Integer;
begin
{$IFDEF WIN32}
  ANIM.RefreshMapCanvasHandles;
{$ENDIF}
  if Slots^[0].Kind <> MAP.EmptyActorKind then
{$IFDEF PLUS}
    RestoreMapActorBackground(0);
{$ELSE}
    WinProcs.BitBlt(MAP.MainMapCanvasHandle, Slots^[0].ScreenLeft, Slots^[0].ScreenTop,
      Slots^[0].ScreenWidth, Slots^[0].ScreenHeight, MAP.SharedBitmapSlots.BackgroundCanvasDC,
      Slots^[0].ScreenLeft, Slots^[0].ScreenTop, WinTypes.SRCCOPY);
{$ENDIF}
  if MAP.ToolPreviewState.ActorCount <> 0 then
    { The "+ 1 - 1" is kept: dropping it changes the generated code. }
    for SlotIndex := 1 to MAP.ToolPreviewState.ActorCount + 1 - 1 do
{$IFDEF PLUS}
      RestoreMapActorBackground(SlotIndex);
{$ELSE}
      WinProcs.BitBlt(MAP.MainMapCanvasHandle, Slots^[SlotIndex].ScreenLeft, Slots^[SlotIndex].ScreenTop,
        Slots^[SlotIndex].ScreenWidth, Slots^[SlotIndex].ScreenHeight, MAP.SharedBitmapSlots.BackgroundCanvasDC,
        Slots^[SlotIndex].ScreenLeft, Slots^[SlotIndex].ScreenTop, WinTypes.SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00131919 }
{ ADDRESS: ERWEITERT 0x00131919 }
{ ADDRESS: MAIN 0x00121919 }
procedure RestoreSortedObjectBackgroundRects;
var
  SortedIndex: Integer;
begin
{$IFDEF WIN32}
  ANIM.RefreshMapCanvasHandles;
{$ENDIF}
  if VisibleActorCount > 0 then
    for SortedIndex := 1 to VisibleActorCount do
{$IFDEF PLUS}
      RestoreMapActorBackground(VisibleActorsPtr^[SortedIndex].ActorIndex);
{$ELSE}
      WinProcs.BitBlt(MAP.MainMapCanvasHandle, Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].ScreenLeft,
        Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].ScreenTop,
        Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].ScreenWidth,
        Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].ScreenHeight, MAP.SharedBitmapSlots.BackgroundCanvasDC,
        Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].ScreenLeft,
        Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].ScreenTop, WinTypes.SRCCOPY);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00131a25 }
{ ADDRESS: ERWEITERT 0x00131a25 }
{ ADDRESS: MAIN 0x00121a25 }
procedure SpawnActorsForTileKind(Coord: LongInt);
type
  TEventCoordPair = packed record
    case Word of
      0: (Value: LongInt);
      1: (X, Y: SmallInt);
  end;
var
  UnusedFrameLongA: LongInt;
  SpawnCoord, OffsetCoord: TEventCoordPair;
  UnusedFrameLongB: LongInt;
  UnusedFrameWord: Word;
  InputCoord: TEventCoordPair absolute Coord;
begin
  SpawnCoord.Value := Coord;
  case DUMMY.ReadBoundedStructureTileKind(InputCoord.X, InputCoord.Y) of
    7:
      if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X,
        MAP.TennisActorKind, 0) then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.TennisActorKind);
    58:
      if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, 66, 0) then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, 66);
    6:
      if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, 67, 0) then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, 67);
    73:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if Random(2) = 1 then
        begin
          if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 68, 0) then
            ANIM.SpawnActorAtPosition(SpawnCoord.Value, 68);
        end
        else if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 69, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 69);
      end;
    87:
      if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, 48, 0) then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, 48);
    78:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 49, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 49);
      end;
    80:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X2 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y2 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 50, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 50);
      end;
    70:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X2 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y2 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 52, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 52);
      end;
    MAP.GolfCourseTileKind:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        case Random(6) of
          0:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.FirstGolfActorKind, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.FirstGolfActorKind);
          1:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.FirstGolfActorKind + 1, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.FirstGolfActorKind + 1);
          2:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.FirstGolfActorKind + 2, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.FirstGolfActorKind + 2);
          3:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.FirstGolfActorKind + 3, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.FirstGolfActorKind + 3);
          4:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.FirstGolfActorKind + 4, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.FirstGolfActorKind + 4);
          5:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.LastGolfActorKind, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.LastGolfActorKind);
        end;
      end;
    MAP.DiscoTileKind:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.DiscoActorKind, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.DiscoActorKind);
      end;
    55:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X2 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y2 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 60, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 60);
      end;
    38:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X2 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y2 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 61, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 61);
      end;
    56:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X3 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y3 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 62, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 62);
      end;
    39:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X2 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y2 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 64, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 64);
      end;
    64:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 63, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 63);
      end;
    MAP.PowerPlantTileKind:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.PowerPlantActorKind, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.PowerPlantActorKind);
      end;
    MAP.SewagePlantTileKind:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.SewagePlantActorKind, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.SewagePlantActorKind);
      end;
    20:
      if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, 39, 0) then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, 39);
    23:
      if DUMMY.ReadBoundedActorTileState(0, SpawnCoord.Y,
          SpawnCoord.X) = EmptyActorTileState then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.HelicopterActorKind);
    72:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X1 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y1 + SpawnCoord.Y;
        if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 40, 0) then
          ANIM.SpawnActorAtPosition(SpawnCoord.Value, 40);
      end;
    57:
      if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, 41, 0) then
        ANIM.SpawnActorAtPosition(SpawnCoord.Value, 41);
    69:
      if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
      begin
        OffsetCoord.X := SpawnOffsets[DATEN.MapFacing].X2 + SpawnCoord.X;
        OffsetCoord.Y := SpawnOffsets[DATEN.MapFacing].Y2 + SpawnCoord.Y;
        case Random(4) of
          0:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.ElephantActorKind, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.ElephantActorKind);
          1:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, MAP.LionActorKind, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.LionActorKind);
          2:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 30, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, 30);
          3:
            if not ANIM.HasActorSpawnConflict(OffsetCoord.Y, OffsetCoord.X, 31, 0) then
              ANIM.SpawnActorAtPosition(SpawnCoord.Value, 31);
        end;
      end;
    MAP.FirstAirportTileKind..MAP.LastAirportTileKind:
      if Random(35) = 12 then
        if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
          case Random(3) of
            0:
              if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, MAP.Airplane1ActorKind, 0) then
                ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.Airplane1ActorKind);
            1:
              if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, MAP.Airplane2ActorKind, 0) then
                ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.Airplane2ActorKind);
            2:
              if not ANIM.HasActorSpawnConflict(SpawnCoord.Y, SpawnCoord.X, MAP.Airplane3ActorKind, 0) then
                ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.Airplane3ActorKind);
          end;
    MAP.FirstHarborTileKind..MAP.LastHarborTileKind:
      if Random(30) < 1 then
        if DUMMY.ReadBoundedTileVisualVariant(SpawnCoord.X, SpawnCoord.Y) = 0 then
          case Random(3) of
            0:
              if not ANIM.HasAnyActorAtTile(SpawnCoord.Y, SpawnCoord.X) then
                ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.HarborShip1ActorKind);
            1:
              if not ANIM.HasAnyActorAtTile(SpawnCoord.Y, SpawnCoord.X) then
                ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.HarborShip2ActorKind);
            2:
              if not ANIM.HasAnyActorAtTile(SpawnCoord.Y, SpawnCoord.X) then
                ANIM.SpawnActorAtPosition(SpawnCoord.Value, MAP.HarborShip3ActorKind);
          end;
  end;
end;

{ ADDRESS: ENGLISH 0x00132373 }
{ ADDRESS: ERWEITERT 0x00132373 }
{ ADDRESS: MAIN 0x00122373 }
procedure SpawnWorldAndViewportActors;
type
  TSpawnOffsetPair = array[0..3, 123..124] of GFX.TSignedMapPoint;
  TSpawnOffsetQuad = array[0..3, 104..107] of GFX.TSignedMapPoint;
  TSpawnOffsetPairView = packed record
    LeadingTableBytes: array[0..67] of Byte;
    Directions: TSpawnOffsetPair;
    TrailingTableBytes: array[0..411] of Byte;
  end;
  TSpawnOffsetQuadView = packed record
    LeadingTableBytes: array[0..383] of Byte;
    Directions: TSpawnOffsetQuad;
    TrailingTableBytes: array[0..63] of Byte;
  end;
const
  SpawnOffsetPairViewSizeCheck = 1 div Ord(SizeOf(TSpawnOffsetPairView) = 512);
  SpawnOffsetQuadViewSizeCheck = 1 div Ord(SizeOf(TSpawnOffsetQuadView) = 512);
var
  GridRow, GridColumn, Y, X, OffsetTileY, OffsetTileX, UnusedFrameWordA, UnusedFrameWordB, UnusedFrameWordC: Integer;
  PackedTile: LongInt{$IFNDEF WIN32} absolute X{$ENDIF};
  PairOffsets: TSpawnOffsetPairView absolute UBERMENU.Data3C00;
  QuadOffsets: TSpawnOffsetQuadView absolute SCHLUSS.Data3200;
{$IFDEF PLUS}
  SavedSeed: LongInt;
{$ENDIF}
begin
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
  begin
{$IFDEF PLUS}
    { The guest's game draws the same places. }
    SavedSeed := RandSeed;
    if DATEN.LanMatch then
    begin
      RandSeed := LANCODE.SeaSeed(MAP.LanSeaTicks);
      Inc(MAP.LanSeaTicks);
    end;
{$ENDIF}
    X := Random(MAP.LastMapTileIndex);
    Y := Random(MAP.LastMapTileIndex);
    if (DUMMY.ReadBoundedTerrainSlopeKind(X, Y) = MAP.FlatTerrainSlopeKind) and
      (DUMMY.ReadBoundedTerrainBaseKind(X, Y) = WaterTerrainKind) and (Integer(MAP.SpawnedSharkCount) < 10) and
      not ANIM.HasActorSpawnConflict(Y, X, MAP.SharkActorKind, 0) then
    begin
      ANIM.SpawnActorAtPosition({$IFDEF WIN32}GFX.PackTile(X, Y){$ELSE}PackedTile{$ENDIF}, MAP.SharkActorKind);
      Inc(MAP.SpawnedSharkCount);
      { kept: X is drawn again below before any read, but dropping this test and store changes the generated code. }
      if ((DUMMY.ReadBoundedTerrainBaseKind(X + 2, Y) = SandTerrainKind) or
          (DUMMY.ReadBoundedTerrainBaseKind(X - 2, Y) = SandTerrainKind) or
          (DUMMY.ReadBoundedTerrainBaseKind(X, Y + 2) = SandTerrainKind) or
          (DUMMY.ReadBoundedTerrainBaseKind(X, Y - 2) = SandTerrainKind)) and (X > 3) then
        X := X - 3;
    end;
    X := Random(MAP.LastMapTileIndex);
    Y := Random(MAP.LastMapTileIndex);
    if (DUMMY.ReadBoundedTerrainSlopeKind(X, Y) = MAP.FlatTerrainSlopeKind) and
      (DUMMY.ReadBoundedTerrainBaseKind(X, Y) = WaterTerrainKind) and (Integer(MAP.SpawnedWhaleCount) < 10) and
      not ANIM.HasActorSpawnConflict(Y, X, MAP.WhaleActorKind, 0) then
    begin
      ANIM.SpawnActorAtPosition({$IFDEF WIN32}GFX.PackTile(X, Y){$ELSE}PackedTile{$ENDIF}, MAP.WhaleActorKind);
      Inc(MAP.SpawnedWhaleCount);
    end;
{$IFDEF PLUS}
    if DATEN.LanMatch then RandSeed := SavedSeed;
{$ENDIF}
    for GridRow := 0 to 60 do
      for GridColumn := 0 to 10 do
      begin
        X := MAP.IsometricGrid[GridColumn, GridRow].X + Integer(MAP.ViewportOriginX);
        Y := MAP.IsometricGrid[GridColumn, GridRow].Y + Integer(MAP.ViewportOriginY);
        if (X < MAP.LastMapTileIndex) and (X > 0) and (Y < MAP.LastMapTileIndex) and (Y > 0) then
        begin
{$IFDEF WIN32}
          PackedTile := GFX.PackTile(X, Y);
{$ENDIF}
          case DUMMY.ReadBoundedStructureTileKind(X, Y) of
            MAP.TennisArenaActiveTileKind:
              if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
              begin
                OffsetTileX := SpawnOffsets[DATEN.MapFacing].X2 + X;
                OffsetTileY := SpawnOffsets[DATEN.MapFacing].Y2 + Y;
                if not ANIM.HasActorSpawnConflict(OffsetTileY, OffsetTileX, MAP.FirstTennisEventActorKind, 0) then
                  ANIM.SpawnActorAtPosition(PackedTile, MAP.FirstTennisEventActorKind);
                if not ANIM.HasActorSpawnConflict(OffsetTileY, OffsetTileX, MAP.FirstTennisEventActorKind + 1, 0) then
                  ANIM.SpawnActorAtPosition(PackedTile, MAP.FirstTennisEventActorKind + 1);
                if not ANIM.HasActorSpawnConflict(OffsetTileY, OffsetTileX, MAP.FirstTennisEventActorKind + 2, 0) then
                  ANIM.SpawnActorAtPosition(PackedTile, MAP.FirstTennisEventActorKind + 2);
                if not ANIM.HasActorSpawnConflict(OffsetTileY, OffsetTileX, MAP.LastTennisEventActorKind, 0) then
                  ANIM.SpawnActorAtPosition(PackedTile, MAP.LastTennisEventActorKind);
              end;
            { kept: this label order is the native compare order; sorting the labels changes the generated code. }
            MAP.LastMissHolidayActiveTileKind, MAP.FirstMissHolidayActiveTileKind:
              if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
              begin
                { kept: this arm never reads OffsetTileX/Y; dropping the stores changes the generated code. }
                OffsetTileX := PairOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].X + X;
                OffsetTileY := PairOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].Y + Y;
                if not ANIM.HasActorSpawnConflict(Y, X, MAP.MissHolidayActorKind, 0) then
                  ANIM.SpawnActorAtPosition(PackedTile, MAP.MissHolidayActorKind);
              end;
            MAP.ConstructionSiteTileKind:
              if (DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0) and (Random(50) = 1) then
                if not ANIM.HasActorSpawnConflict(Y, X, MAP.ConstructionSiteActorKind, 0) then
                  ANIM.SpawnActorAtPosition(PackedTile,
                    MAP.ConstructionSiteActorKind);
            MAP.FirstAirportTileKind..MAP.LastAirportTileKind:
              if Random(100) = 1 then
                case DUMMY.ReadBoundedStructureTileKind(X, Y) of
                  40:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 5 then
                    begin
                      MAP.InitialEffectTileTravelCount := 3;
                      if not ANIM.HasActorSpawnConflict(Y, X, 58, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 58);
                    end;
                  41:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 5 then
                    begin
                      MAP.InitialEffectTileTravelCount := 3;
                      if not ANIM.HasActorSpawnConflict(Y, X, 57, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 57);
                    end;
                  42:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 3 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, 58, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 58);
                      end;
                    end
                    else if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 11 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, 58, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 58);
                    end;
                  43:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 9 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, 57, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 57);
                      end;
                    end
                    else if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 11 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, 57, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 57);
                    end;
                  44:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 7 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, 56, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 56);
                    end;
                  45:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 7 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, 55, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 55);
                    end;
                  46:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 5 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, 56, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 56);
                      end;
                    end
                    else if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 17 then
                    begin
                      MAP.InitialEffectTileTravelCount := 6;
                      if not ANIM.HasActorSpawnConflict(Y, X, 56, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 56);
                    end;
                  47:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 15 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, 55, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 55);
                      end;
                    end
                    else if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 17 then
                    begin
                      MAP.InitialEffectTileTravelCount := 6;
                      if not ANIM.HasActorSpawnConflict(Y, X, 55, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 55);
                    end;
                  48:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 14 then
                    begin
                      MAP.InitialEffectTileTravelCount := 5;
                      if not ANIM.HasActorSpawnConflict(Y, X, 54, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 54);
                    end;
                  49:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 14 then
                    begin
                      MAP.InitialEffectTileTravelCount := 5;
                      if not ANIM.HasActorSpawnConflict(Y, X, 53, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 53);
                    end;
                  50:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 6 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, 54, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 54);
                      end;
                    end
                    else if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 34 then
                    begin
                      MAP.InitialEffectTileTravelCount := 7;
                      if not ANIM.HasActorSpawnConflict(Y, X, 54, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 54);
                    end;
                  51:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 30 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, 53, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 53);
                      end;
                    end
                    else if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 34 then
                    begin
                      MAP.InitialEffectTileTravelCount := 7;
                      if not ANIM.HasActorSpawnConflict(Y, X, 53, 0) then
                        ANIM.SpawnActorAtPosition(PackedTile, 53);
                    end;
                end;
            MAP.FirstHarborTileKind..MAP.LastHarborTileKind:
              begin
                if (Random(500) = 1) and
                  {$IFDEF PLUS}LANSOUND.HeardAt{$ELSE}DARSTELL.IsMapTileVisible{$ENDIF}(X, Y) then
                  case Random(2) of
                    0: PlaySoundEffect(SoundSeagull);
                    1: PlaySoundEffect(SoundSurf);
                  end;
                case DUMMY.ReadBoundedStructureTileKind(X, Y) of
                  104..107:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
                    begin
                      OffsetTileX := QuadOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].X + X;
                      OffsetTileY := QuadOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].Y + Y;
                      if Random(10) = 1 then
                        if not ANIM.HasActorSpawnConflict(OffsetTileY, OffsetTileX, 51, 0) then
                          ANIM.SpawnActorAtPosition(PackedTile, 51);
                    end;
                end;
              end;
          end;
        end;
      end;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00132c1f }
{ ADDRESS: ERWEITERT 0x00132c1f }
{ ADDRESS: MAIN 0x00122c1f }
function MatchesActorEventSite(ActorIndex: Word): Boolean;
var
  StructureKind: Integer;
  BuildingOrigin: GFX.TMapPoint;
begin
  with MAP.Slots^[ActorIndex] do
  begin
    StructureKind := DUMMY.ReadBoundedStructureTileKind(OriginTileX, OriginTileY);
    if (StructureKind >= MAP.FirstAirportTileKind) and (StructureKind <= MAP.LastAirportTileKind) then
    begin
      GFX.NormalizeMapPoint(SpawnOriginPosition, BuildingOrigin);
      if ((EventSites[StructureKind - MAP.FirstAirportTileKind].X + BuildingOrigin.X = OriginTileX) and
          (EventSites[StructureKind - MAP.FirstAirportTileKind].Y + BuildingOrigin.Y = OriginTileY)) or
        (EventSites[StructureKind - MAP.FirstAirportTileKind].AlternateX + BuildingOrigin.X = OriginTileX) or
        (EventSites[StructureKind - MAP.FirstAirportTileKind].AlternateY + BuildingOrigin.Y = OriginTileY) then
        MatchesActorEventSite := True
      else
        MatchesActorEventSite := False;
    end
    else
      MatchesActorEventSite := False;
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00132ce5 }
{ ADDRESS: ERWEITERT 0x00132ce5 }
{ ADDRESS: MAIN 0x00122ce5 }
procedure AdvanceActorEventState(ActorIndex: Word);
type
  TEventPoint = packed record
    case Byte of
      0: (X, Y: SmallInt);
      1: (Value: LongInt);
      2: (Raw: Pointer);
  end;
  TActorEventSlot = packed record
    Position: TEventPoint;
    PixelOffsetX, PixelOffsetY, KindSpecificSelector: SmallInt;
    SpriteIndex: Word;
    ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
    UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    Motion: Word;
    { Used as an action frame index or a timing counter, depending on state. }
    KindSpecificValue: LongInt;
    TargetPosition: TEventPoint;
    OriginTileX, OriginTileY, ElevationPixels: SmallInt;
  end;
  TActorEventSlots = array[0..MAP.LastActorSlotIndex] of TActorEventSlot;
  PActorEventSlots = ^TActorEventSlots;
const
  ActorsSizeCheck = 1 div Ord(SizeOf(TActorEventSlots) = 64040);
  CoordinateFrameBanksSizeCheck = 1 div Ord(SizeOf(ANIM.TCoordinateFrameBanks) = 2976);
  SpriteMetricsSizeCheck = 1 div Ord(SizeOf(ANIM.TAnimationSpriteMetricsTable) = 15026);
  GridSizeCheck = 1 div Ord(SizeOf(MAP.TTileByteGrid) = 63001);
  MovementDataSizeCheck = 1 div Ord(SizeOf(ANIM.TAnimationMovementData) = 512);
  LookupSpanSizeCheck = 1 div Ord(SizeOf(ANIM.TAnimationLookupSpan) = 1056);
  RenderOptionStorageSizeCheck = 1 div Ord(SizeOf(DATEN.RenderOptionStorage) = 94);
var
  UnusedFrameWordA, RouteMask, UnusedFrameWordB, UnusedFrameWordC: Integer;
  SkipSpriteUpdate: Boolean;
  MovementData: ANIM.TAnimationMovementData absolute UBERMENU.Data3600;
  Sprites: ANIM.TAnimationLookupSpan absolute SCHLUSS.Data3200;
  SpriteHalfWidth: SmallInt absolute MAP.ActorSpriteHalfWidth;
  Actors: PActorEventSlots absolute MAP.Slots;
begin
  SkipSpriteUpdate := False;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    case Actors^[ActorIndex].Kind of
      MAP.Airplane1ActorKind, MAP.Airplane2ActorKind, MAP.Airplane3ActorKind:
        begin
          Inc(Actors^[ActorIndex].KindSpecificValue);
          if (Actors^[ActorIndex].KindSpecificSelector <> 27) and
            (Actors^[ActorIndex].KindSpecificSelector <> 35) then
          begin
            case Actors^[ActorIndex].KindSpecificSelector of
              { kept: this label order is the native compare order; sorting the labels changes the generated code. }
              25, 26, 0..24, 29, 30, 31, 32, 36..60, 34:
                if Actors^[ActorIndex].KindSpecificValue >
                  MovementData.Ranges[Actors^[ActorIndex].Motion].LastFrame then
                begin
                  Actors^[ActorIndex].KindSpecificValue := 0;
                  Actors^[ActorIndex].Position.X := Actors^[ActorIndex].Position.X +
                    MovementData.MotionDeltas[Actors^[ActorIndex].Motion].X;
                  Actors^[ActorIndex].Position.Y := Actors^[ActorIndex].Position.Y +
                    MovementData.MotionDeltas[Actors^[ActorIndex].Motion].Y;
                  Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].Position.X :=
                    Actors^[ActorIndex].Position.X;
                  Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].Position.Y :=
                    Actors^[ActorIndex].Position.Y;
                end;
              61:
                if Actors^[ActorIndex].KindSpecificValue > MovementData.Ranges[0].LastFrame then
                  SkipSpriteUpdate := True;
              62:
                if Actors^[ActorIndex].KindSpecificValue > MovementData.Ranges[4].LastFrame then
                  SkipSpriteUpdate := True;
              28:
                if Actors^[ActorIndex].KindSpecificValue > MovementData.Ranges[9].LastFrame then
                begin
                  Actors^[ActorIndex].KindSpecificSelector := 27;
                  Actors^[ActorIndex].KindSpecificValue := 0;
                end;
              33:
                if Actors^[ActorIndex].KindSpecificValue > MovementData.Ranges[12].LastFrame then
                begin
                  Actors^[ActorIndex].KindSpecificSelector := 35;
                  Actors^[ActorIndex].KindSpecificValue := 0;
                end;
            end;
            if (CoordinateFrameBanks^[Actors^[ActorIndex].Motion,
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedX = 31) and
              (CoordinateFrameBanks^[Actors^[ActorIndex].Motion,
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedY = 15) then
              case Actors^[ActorIndex].KindSpecificSelector of
                0..24:
                  begin
                    Inc(Actors^[ActorIndex].KindSpecificSelector);
                    if Actors^[ActorIndex].KindSpecificSelector = 24 then
                    begin
                      if MatchesActorEventSite(ActorIndex) then
                      begin
                        if MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                          Actors^[ActorIndex].OriginTileY] = MAP.EmptyActorTileState then
                        begin
                          MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                            Actors^[ActorIndex].OriginTileY] := 0;
                          Actors^[ActorIndex].KindSpecificSelector := 26;
                          Actors^[ActorIndex].Motion := 0;
                          Actors^[ActorIndex].KindSpecificValue :=
                            MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                          Actors^[ActorIndex].SpriteIndex :=
                            ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                            Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                        end
                        else
                        begin
                          Actors^[ActorIndex].KindSpecificSelector := 0;
                          Actors^[ActorIndex].Motion :=
                            MovementData.StateToMotion[Actors^[ActorIndex].KindSpecificSelector];
                          Actors^[ActorIndex].KindSpecificValue :=
                            MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                          Actors^[ActorIndex].SpriteIndex :=
                            ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                            Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                        end;
                      end
                      else
                      begin
                        Actors^[ActorIndex].TargetPosition.Value :=
                          OBJEKT.GetNearestMapCorner(Actors^[ActorIndex].Position.Value);
                        Actors^[ActorIndex].KindSpecificSelector := 30;
                        Actors^[ActorIndex].KindSpecificValue := 0;
                        Actors^[ActorIndex].Motion := 3;
                        Actors^[ActorIndex].SpriteIndex :=
                          ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                          Sprites.SpriteOffsets[DATEN.MapFacing,
                            CoordinateFrameBanks^[
                              Actors^[ActorIndex].Motion,
                              Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                      end;
                    end
                    else
                    begin
                      Actors^[ActorIndex].Motion :=
                        MovementData.StateToMotion[Actors^[ActorIndex].KindSpecificSelector];
                      Actors^[ActorIndex].KindSpecificValue :=
                        MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                      Actors^[ActorIndex].SpriteIndex :=
                        ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                        Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                    end;
                  end;
                36..60:
                  begin
                    Inc(Actors^[ActorIndex].KindSpecificSelector);
                    if Actors^[ActorIndex].KindSpecificSelector = 60 then
                    begin
                      if MatchesActorEventSite(ActorIndex) then
                      begin
                        if MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                          Actors^[ActorIndex].OriginTileY] = MAP.EmptyActorTileState then
                        begin
                          MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                            Actors^[ActorIndex].OriginTileY] := 0;
                          Actors^[ActorIndex].KindSpecificSelector := 32;
                          Actors^[ActorIndex].Motion := 2;
                          Actors^[ActorIndex].KindSpecificValue :=
                            MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                          Actors^[ActorIndex].SpriteIndex :=
                            ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                            Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                        end
                        else
                        begin
                          Actors^[ActorIndex].KindSpecificSelector := 36;
                          Actors^[ActorIndex].Motion :=
                            MovementData.StateToMotion[Actors^[ActorIndex].KindSpecificSelector - 36];
                          Actors^[ActorIndex].KindSpecificValue :=
                            MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                          Actors^[ActorIndex].SpriteIndex :=
                            ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                            Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                        end;
                      end
                      else
                      begin
                        Actors^[ActorIndex].TargetPosition.Value :=
                          OBJEKT.GetNearestMapCorner(Actors^[ActorIndex].Position.Value);
                        Actors^[ActorIndex].KindSpecificSelector := 30;
                        Actors^[ActorIndex].KindSpecificValue := 0;
                        Actors^[ActorIndex].Motion := 3;
                        Actors^[ActorIndex].SpriteIndex :=
                          ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                          Sprites.SpriteOffsets[DATEN.MapFacing,
                            CoordinateFrameBanks^[
                              Actors^[ActorIndex].Motion,
                              Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                      end;
                    end
                    else
                    begin
                      Actors^[ActorIndex].Motion :=
                        MovementData.StateToMotion[Actors^[ActorIndex].KindSpecificSelector - 36];
                      Actors^[ActorIndex].KindSpecificValue :=
                        MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                      Actors^[ActorIndex].SpriteIndex :=
                        ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                        Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                    end;
                  end;
                25, 30, 31:
                  begin
                    RouteMask := 0;
                    if Actors^[ActorIndex].Position.X >
                      Actors^[ActorIndex].TargetPosition.X then
                      RouteMask := RouteMask + 1;
                    if Actors^[ActorIndex].Position.X <
                      Actors^[ActorIndex].TargetPosition.X then
                      RouteMask := RouteMask + 2;
                    if Actors^[ActorIndex].Position.Y >
                      Actors^[ActorIndex].TargetPosition.Y then
                      RouteMask := RouteMask + 4;
                    if Actors^[ActorIndex].Position.Y <
                      Actors^[ActorIndex].TargetPosition.Y then
                      RouteMask := RouteMask + 8;
                    if MovementData.DirectionToMotion[RouteMask] = 255 then
                      case Actors^[ActorIndex].KindSpecificSelector of
                        25:
                          if MatchesActorEventSite(ActorIndex) then
                          begin
                            if MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                              Actors^[ActorIndex].OriginTileY] = MAP.EmptyActorTileState then
                            begin
                              MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                                Actors^[ActorIndex].OriginTileY] := 0;
                              Actors^[ActorIndex].KindSpecificSelector := 26;
                              Actors^[ActorIndex].Motion := 0;
                              Actors^[ActorIndex].KindSpecificValue :=
                                MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                              Actors^[ActorIndex].SpriteIndex :=
                                ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                                Sprites.SpriteOffsets[DATEN.MapFacing,
                                  CoordinateFrameBanks^[
                                    Actors^[ActorIndex].Motion,
                                    Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                            end
                            else
                            begin
                              Actors^[ActorIndex].KindSpecificSelector := 0;
                              Actors^[ActorIndex].Motion := 2;
                              Actors^[ActorIndex].KindSpecificValue :=
                                MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                              Actors^[ActorIndex].SpriteIndex :=
                                ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                                Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                            end;
                          end
                          else
                          begin
                            Actors^[ActorIndex].TargetPosition.Value :=
                              OBJEKT.GetNearestMapCorner(Actors^[ActorIndex].Position.Value);
                            Actors^[ActorIndex].KindSpecificSelector := 30;
                            Actors^[ActorIndex].KindSpecificValue := 0;
                            Actors^[ActorIndex].Motion := 3;
                            Actors^[ActorIndex].SpriteIndex :=
                              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                              Sprites.SpriteOffsets[DATEN.MapFacing,
                                CoordinateFrameBanks^[
                                  Actors^[ActorIndex].Motion,
                                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                          end;
                        30: ANIM.RemoveActorSlot(ActorIndex);
                        31:
                          if MatchesActorEventSite(ActorIndex) then
                          begin
                            if MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                              Actors^[ActorIndex].OriginTileY] = MAP.EmptyActorTileState then
                            begin
                              MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                                Actors^[ActorIndex].OriginTileY] := 0;
                              Actors^[ActorIndex].KindSpecificSelector := 32;
                              Actors^[ActorIndex].Motion := 2;
                              Actors^[ActorIndex].KindSpecificValue :=
                                MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                              Actors^[ActorIndex].SpriteIndex :=
                                ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                                Sprites.SpriteOffsets[DATEN.MapFacing,
                                  CoordinateFrameBanks^[
                                    Actors^[ActorIndex].Motion,
                                    Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                            end
                            else
                            begin
                              Actors^[ActorIndex].KindSpecificSelector := 36;
                              Actors^[ActorIndex].Motion := 2;
                              Actors^[ActorIndex].KindSpecificValue :=
                                MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                              Actors^[ActorIndex].SpriteIndex :=
                                ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                                Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                            end;
                          end
                          else
                          begin
                            Actors^[ActorIndex].TargetPosition.Value :=
                              OBJEKT.GetNearestMapCorner(Actors^[ActorIndex].Position.Value);
                            Actors^[ActorIndex].KindSpecificSelector := 30;
                            Actors^[ActorIndex].KindSpecificValue := 0;
                            Actors^[ActorIndex].Motion := 3;
                            Actors^[ActorIndex].SpriteIndex :=
                              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                              Sprites.SpriteOffsets[DATEN.MapFacing,
                                CoordinateFrameBanks^[
                                  Actors^[ActorIndex].Motion,
                                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                          end;
                      end
                    { kept: selector is 25, 30 or 31, so both range tests pass; dropping them changes codegen. }
                    else if (Actors^[ActorIndex].KindSpecificSelector < 0) or
                      (Actors^[ActorIndex].KindSpecificSelector > 24) then
                      if (Actors^[ActorIndex].KindSpecificSelector < 36) or
                        (Actors^[ActorIndex].KindSpecificSelector > 60) then
                      begin
                        Actors^[ActorIndex].Motion := MovementData.DirectionToMotion[RouteMask];
                        Actors^[ActorIndex].KindSpecificValue :=
                          MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                        Actors^[ActorIndex].SpriteIndex :=
                          ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                          Sprites.SpriteOffsets[DATEN.MapFacing, Actors^[ActorIndex].Motion];
                      end;
                  end;
                26, 32:
                  if Actors^[ActorIndex].ElevationPixels - 3 >
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y)] then
                    Actors^[ActorIndex].ElevationPixels :=
                      Actors^[ActorIndex].ElevationPixels - 3
                  else
                  begin
                    if ANIM.IsPackedPositionVisible(Actors^[ActorIndex].Position.Value) <> 0 then
                      PlaySoundEffect(SoundBrakes);
                    Actors^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                    Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].SkipOcclusionAndTileCleanup := 0;
                    Actors^[ActorIndex].ElevationPixels :=
                      (Integer(DUMMY.ReadBoundedMaxCellHeight(Actors^[ActorIndex].Position.X,
                            Actors^[ActorIndex].Position.Y)) - 1) * 9 +
                      DATEN.TerrainSlopeHeights.Values[
                        DUMMY.ReadBoundedTerrainSlopeKind(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y)];
                  end;
                29, 34:
                  if Actors^[ActorIndex].ElevationPixels - 3 <=
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y)] then
                  begin
                    if (DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y) >= MAP.FirstAirportTileKind) and
                      (DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y) <= MAP.LastAirportTileKind) then
                    begin
                      if (DUMMY.ReadBoundedTileVisualVariant(Actors^[ActorIndex].Position.X,
                            Actors^[ActorIndex].Position.Y) = Integer(EventSites[
                              DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                                Actors^[ActorIndex].Position.Y) - MAP.FirstAirportTileKind].PrimaryAscentVariant)) or
                        (DUMMY.ReadBoundedTileVisualVariant(Actors^[ActorIndex].Position.X,
                            Actors^[ActorIndex].Position.Y) = Integer(EventSites[
                              DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                                Actors^[ActorIndex].Position.Y) - MAP.FirstAirportTileKind].AlternateAscentVariant)) then
                      begin
                        MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                          Actors^[ActorIndex].OriginTileY] := MAP.EmptyActorTileState;
                        MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y] := MAP.EmptyActorTileState;
                        Actors^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
                        Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].SkipOcclusionAndTileCleanup := 1;
                        Actors^[ActorIndex].ElevationPixels :=
                          Actors^[ActorIndex].ElevationPixels + 3;
                        if ANIM.IsPackedPositionVisible(Actors^[ActorIndex].Position.Value) <> 0 then
                          PlaySoundEffect(SoundPlaneTakeoff);
                      end;
                    end
                    else
                    begin
                      ANIM.SpawnActorAtPosition(Actors^[ActorIndex].Position.Value,
                        MAP.ExplosionActorKind);
                      ANIM.RemoveActorSlot(ActorIndex);
                      SkipSpriteUpdate := True;
                    end;
                  end
                  else
                  begin
                    Actors^[ActorIndex].ElevationPixels :=
                      Actors^[ActorIndex].ElevationPixels + 3;
                    if Actors^[ActorIndex].ElevationPixels >= MAP.AirActorCruiseElevation then
                    begin
                      Actors^[ActorIndex].ElevationPixels := MAP.AirActorCruiseElevation;
                      Actors^[ActorIndex].KindSpecificSelector := 30;
                      Actors^[ActorIndex].KindSpecificValue := 0;
                      Actors^[ActorIndex].Motion := 3;
                      Actors^[ActorIndex].SpriteIndex :=
                        ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                        Sprites.SpriteOffsets[DATEN.MapFacing,
                          CoordinateFrameBanks^[
                            Actors^[ActorIndex].Motion,
                            Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                    end;
                  end;
                61: ;
                62: ;
                28:
                  begin
                    Actors^[ActorIndex].KindSpecificSelector := 27;
                    Actors^[ActorIndex].KindSpecificValue := 0;
                  end;
                33:
                  begin
                    Actors^[ActorIndex].KindSpecificSelector := 35;
                    Actors^[ActorIndex].KindSpecificValue := 0;
                  end;
              end
            else
              case Actors^[ActorIndex].KindSpecificSelector of
                26, 32:
                  if Actors^[ActorIndex].ElevationPixels - 3 >
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y)] then
                    Actors^[ActorIndex].ElevationPixels :=
                      Actors^[ActorIndex].ElevationPixels - 3
                  else if (DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y) >= MAP.FirstAirportTileKind) and
                    (DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y) <= MAP.LastAirportTileKind) then
                  begin
                    if ANIM.IsPackedPositionVisible(Actors^[ActorIndex].Position.Value) <> 0 then
                      PlaySoundEffect(SoundBrakes);
                    Actors^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                    Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].SkipOcclusionAndTileCleanup := 0;
                    Actors^[ActorIndex].ElevationPixels :=
                      (Integer(DUMMY.ReadBoundedMaxCellHeight(Actors^[ActorIndex].Position.X,
                            Actors^[ActorIndex].Position.Y)) - 1) * 9 +
                      DATEN.TerrainSlopeHeights.Values[
                        DUMMY.ReadBoundedTerrainSlopeKind(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y)];
                    if (DUMMY.ReadBoundedTileVisualVariant(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y) = Integer(EventSites[
                            DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                              Actors^[ActorIndex].Position.Y) - MAP.FirstAirportTileKind].PrimaryDescentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y) = Integer(EventSites[
                            DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                              Actors^[ActorIndex].Position.Y) - MAP.FirstAirportTileKind].AlternateDescentVariant)) then
                      case Actors^[ActorIndex].KindSpecificSelector of
                        26:
                          if SOUND.HasSabotageKindAtPosition(Actors^[ActorIndex].Position.Value,
                            MAP.SabotageRunwaySoap) then
                          begin
                            Actors^[ActorIndex].KindSpecificSelector := 61;
                            Actors^[ActorIndex].KindSpecificValue := 0;
                            Actors^[ActorIndex].Motion := 0;
                            Actors^[ActorIndex].SpriteIndex :=
                              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                              Sprites.SpriteOffsets[DATEN.MapFacing,
                                CoordinateFrameBanks^[
                                  Actors^[ActorIndex].Motion,
                                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                          end
                          else
                          begin
                            Actors^[ActorIndex].KindSpecificSelector := 28;
                            Actors^[ActorIndex].KindSpecificValue := 0;
                            Actors^[ActorIndex].Motion := 9;
                            Actors^[ActorIndex].SpriteIndex :=
                              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                              Sprites.SpriteOffsets[DATEN.MapFacing,
                                CoordinateFrameBanks^[
                                  Actors^[ActorIndex].Motion,
                                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                          end;
                        32:
                          if SOUND.HasSabotageKindAtPosition(Actors^[ActorIndex].Position.Value,
                            MAP.SabotageRunwaySoap) then
                          begin
                            Actors^[ActorIndex].KindSpecificSelector := 62;
                            Actors^[ActorIndex].KindSpecificValue := 0;
                            Actors^[ActorIndex].Motion := 2;
                            Actors^[ActorIndex].SpriteIndex :=
                              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                              Sprites.SpriteOffsets[DATEN.MapFacing,
                                CoordinateFrameBanks^[
                                  Actors^[ActorIndex].Motion,
                                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                          end
                          else
                          begin
                            Actors^[ActorIndex].KindSpecificSelector := 33;
                            Actors^[ActorIndex].KindSpecificValue := 0;
                            Actors^[ActorIndex].Motion := 12;
                            Actors^[ActorIndex].SpriteIndex :=
                              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                              Sprites.SpriteOffsets[DATEN.MapFacing,
                                CoordinateFrameBanks^[
                                  Actors^[ActorIndex].Motion,
                                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                          end;
                      end;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(Actors^[ActorIndex].Position.Value, MAP.ExplosionActorKind);
                    SkipSpriteUpdate := True;
                    ANIM.RemoveActorSlot(ActorIndex);
                  end;
                61: ;
                62: ;
                28:
                  begin
                    Actors^[ActorIndex].Motion := 9;
                    Actors^[ActorIndex].SpriteIndex :=
                      ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                      Sprites.SpriteOffsets[DATEN.MapFacing,
                        CoordinateFrameBanks^[
                          Actors^[ActorIndex].Motion,
                          Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                  end;
                33:
                  begin
                    Actors^[ActorIndex].Motion := 12;
                    Actors^[ActorIndex].SpriteIndex :=
                      ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                      Sprites.SpriteOffsets[DATEN.MapFacing,
                        CoordinateFrameBanks^[
                          Actors^[ActorIndex].Motion,
                          Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                  end;
                29, 34:
                  if Actors^[ActorIndex].ElevationPixels - 3 <=
                    (Integer(DUMMY.ReadBoundedMaxCellHeight(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y)] then
                  begin
                    if (DUMMY.ReadBoundedTileVisualVariant(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y) = Integer(EventSites[
                            DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                              Actors^[ActorIndex].Position.Y) - MAP.FirstAirportTileKind].PrimaryAscentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(Actors^[ActorIndex].Position.X,
                          Actors^[ActorIndex].Position.Y) = Integer(EventSites[
                            DUMMY.ReadBoundedStructureTileKind(Actors^[ActorIndex].Position.X,
                              Actors^[ActorIndex].Position.Y) - MAP.FirstAirportTileKind].AlternateAscentVariant)) then
                    begin
                      MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].Position.X,
                        Actors^[ActorIndex].Position.Y] := MAP.EmptyActorTileState;
                      MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                        Actors^[ActorIndex].OriginTileY] := MAP.EmptyActorTileState;
                      Actors^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
                      Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].SkipOcclusionAndTileCleanup := 1;
                      Actors^[ActorIndex].ElevationPixels :=
                        Actors^[ActorIndex].ElevationPixels + 3;
                      if ANIM.IsPackedPositionVisible(Actors^[ActorIndex].Position.Value) <> 0 then
                        PlaySoundEffect(SoundPlaneTakeoff);
                    end;
                  end
                  else
                  begin
                    Actors^[ActorIndex].ElevationPixels :=
                      Actors^[ActorIndex].ElevationPixels + 3;
                    if Actors^[ActorIndex].ElevationPixels >= MAP.AirActorCruiseElevation then
                    begin
                      Actors^[ActorIndex].ElevationPixels := MAP.AirActorCruiseElevation;
                      Actors^[ActorIndex].KindSpecificSelector := 30;
                      Actors^[ActorIndex].KindSpecificValue := 0;
                      Actors^[ActorIndex].Motion := 3;
                      Actors^[ActorIndex].SpriteIndex :=
                        ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                        Sprites.SpriteOffsets[DATEN.MapFacing,
                          CoordinateFrameBanks^[
                            Actors^[ActorIndex].Motion,
                            Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                    end;
                  end;
              end;
          end
          else if Actors^[ActorIndex].KindSpecificValue > 100 then
            case Actors^[ActorIndex].KindSpecificSelector of
              27:
                begin
                  Actors^[ActorIndex].KindSpecificSelector := 29;
                  Actors^[ActorIndex].Motion := 10;
                  Actors^[ActorIndex].KindSpecificValue :=
                    MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                  Actors^[ActorIndex].TargetPosition.Value :=
                    OBJEKT.GetNearestMapCorner(Actors^[ActorIndex].Position.Value);
                  Actors^[ActorIndex].SpriteIndex :=
                    ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                    Sprites.SpriteOffsets[DATEN.MapFacing,
                      CoordinateFrameBanks^[
                        Actors^[ActorIndex].Motion,
                        Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                end;
              35:
                begin
                  Actors^[ActorIndex].KindSpecificSelector := 34;
                  Actors^[ActorIndex].Motion := 13;
                  Actors^[ActorIndex].KindSpecificValue :=
                    MovementData.Ranges[Actors^[ActorIndex].Motion].InitialFrame;
                  Actors^[ActorIndex].TargetPosition.Value :=
                    OBJEKT.GetNearestMapCorner(Actors^[ActorIndex].Position.Value);
                  Actors^[ActorIndex].SpriteIndex :=
                    ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 107 +
                    Sprites.SpriteOffsets[DATEN.MapFacing,
                      CoordinateFrameBanks^[
                        Actors^[ActorIndex].Motion,
                        Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
                end;
            end;
          if (Actors^[ActorIndex].KindSpecificSelector <> 27) and
            (Actors^[ActorIndex].KindSpecificSelector <> 35) and not SkipSpriteUpdate then
          begin
            SpriteHalfWidth :=
              ANIM.PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[
                Actors^[ActorIndex].SpriteIndex].Width div 2;
            MAP.SpriteHalfHeight :=
              ANIM.PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[
                Actors^[ActorIndex].SpriteIndex].Height div 2;
            Actors^[ActorIndex].PixelOffsetX :=
              Integer(CoordinateFrameBanks^[Sprites.UnsignedMotionRows[DATEN.MapFacing,
                    Actors^[ActorIndex].Motion],
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedX) - SpriteHalfWidth;
            Actors^[ActorIndex].PixelOffsetY :=
              Integer(CoordinateFrameBanks^[Sprites.UnsignedMotionRows[DATEN.MapFacing,
                    Actors^[ActorIndex].Motion],
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedY) -
              Actors^[ActorIndex].ElevationPixels - 5 +
              (Integer(ANIM.GetViewCornerHeightOrZero(Actors^[ActorIndex].Position.X,
                    Actors^[ActorIndex].Position.Y)) - 1) * 9 +
              DATEN.TerrainSlopeHeights.Values[ANIM.GetRotatedSlopeKind(Actors^[ActorIndex].Position.X,
                  Actors^[ActorIndex].Position.Y)] - MAP.SpriteHalfHeight;
            Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].SpriteIndex :=
              ((Integer(Actors^[ActorIndex].Kind) - MAP.Airplane1ActorKind) shl 3) + 131 +
              Sprites.SpriteOffsets[DATEN.MapFacing,
                CoordinateFrameBanks^[Actors^[ActorIndex].Motion,
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedDirection];
            Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].PixelOffsetX :=
              Integer(CoordinateFrameBanks^[Sprites.UnsignedMotionRows[DATEN.MapFacing,
                    Actors^[ActorIndex].Motion],
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedX) - SpriteHalfWidth;
            Actors^[ActorIndex + MAP.AirShadowActorSlotOffset].PixelOffsetY :=
              Integer(CoordinateFrameBanks^[Sprites.UnsignedMotionRows[DATEN.MapFacing,
                    Actors^[ActorIndex].Motion],
                  Word(Actors^[ActorIndex].KindSpecificValue)].UnsignedY) - MAP.SpriteHalfHeight;
          end
          else if SkipSpriteUpdate then
            case Actors^[ActorIndex].KindSpecificSelector of
              61:
                begin
                  SOUND.ShortenRunwaySoapCountdown(Actors^[ActorIndex].Position.Value);
                  MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                    Actors^[ActorIndex].OriginTileY] := MAP.EmptyActorTileState;
                  Dec(Actors^[ActorIndex].Position.X);
                  ANIM.SpawnActorAtPosition(Actors^[ActorIndex].Position.Value, MAP.ExplosionActorKind);
                  WORLDOBJ.DemolishTileOrBuilding(Actors^[ActorIndex].Position.Raw, 0);
                  ANIM.RemoveActorSlot(ActorIndex);
                end;
              62:
                begin
                  SOUND.ShortenRunwaySoapCountdown(Actors^[ActorIndex].Position.Value);
                  MAP.PrimaryActorTileStateMap^[Actors^[ActorIndex].OriginTileX,
                    Actors^[ActorIndex].OriginTileY] := MAP.EmptyActorTileState;
                  Dec(Actors^[ActorIndex].Position.Y);
                  ANIM.SpawnActorAtPosition(Actors^[ActorIndex].Position.Value, MAP.ExplosionActorKind);
                  WORLDOBJ.DemolishTileOrBuilding(Actors^[ActorIndex].Position.Raw, 0);
                  ANIM.RemoveActorSlot(ActorIndex);
                end;
            end;
        end;
    end;
end;

{ ADDRESS: ENGLISH 0x00135293 }
{ ADDRESS: ERWEITERT 0x00135293 }
{ ADDRESS: MAIN 0x00125293 }
procedure AdvanceEventActors;
type
  TSoundReplayCountdownView = packed record TicksRemaining: array[1..MAP.SoundEffectCount] of SmallInt; end;
const
  FirstUpdatedActorSlot = MAP.LastReservedActorSlot + 1;
  EndOfFrameSequence = 255;
  SoundCountdownViewSizeCheck = 1 div Ord(SizeOf(TSoundReplayCountdownView) = 84);
  EventActorSlotsSizeCheck = 1 div Ord(SizeOf(MAP.TActorStates) = 64040);
  ByteAnimationFrameTableSizeCheck = 1 div Ord(SizeOf(MAP.TByteAnimationFrameTable) = 7520);
  TerrainTransitionsSizeCheck = 1 div Ord(SizeOf(MAP.TTerrainTransitions) = 404);
var
  Index, RoadPieceIndex, UnusedFrameWordA, UnusedFrameWordB, UnusedFrameWordC: Integer;
  SoundReplayCountdowns: TSoundReplayCountdownView absolute MAP.SoundReplayCountdownAnchor;
begin
  for Index := 1 to SoundEffectCount do
    if SoundReplayCountdowns.TicksRemaining[Index] > 0 then Dec(SoundReplayCountdowns.TicksRemaining[Index]);
  for Index := FirstUpdatedActorSlot to LastActorSlotIndex do
  begin
    OBJEKT.AdvanceActorSlotState(Index);
    AdvanceActorEventState(Index);
    if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
      case MAP.Slots^[Index].Kind of
        MAP.FirstRoadTrafficActorKind, MAP.FirstRoadTrafficActorKind + 1,
        MAP.FirstRoadTrafficActorKind + 2, MAP.FirstRoadTrafficActorKind + 3,
        MAP.Bicycle1ActorKind, MAP.Bicycle2ActorKind:
          begin
            Inc(MAP.Slots^[Index].KindSpecificValue);
            RoadPieceIndex := DUMMY.ReadBoundedTerrainBaseKind(MAP.Slots^[Index].TileX,
              MAP.Slots^[Index].TileY) - MAP.FirstRoadTerrainKind;
            case MAP.ActorFrameTable^[MAP.Slots^[Index].KindSpecificState,
              Word(MAP.Slots^[Index].KindSpecificValue)].StepAction of
              0: ANIM.UpdateRoadTrafficSpriteOffsets(Index);
              1:
                begin
                  case MAP.Slots^[Index].KindSpecificState of
                    0:
                      if not ANIM.MatchesActorStepTerrain(0, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 24;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    1:
                      if not ANIM.MatchesActorStepTerrain(1, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 25;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    2:
                      if not ANIM.MatchesActorStepTerrain(2, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 26;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    3:
                      if not ANIM.MatchesActorStepTerrain(3, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 27;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    12:
                      if not ANIM.MatchesActorStepTerrain(0, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 28;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    13:
                      if not ANIM.MatchesActorStepTerrain(1, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 29;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    14:
                      if not ANIM.MatchesActorStepTerrain(2, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 30;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    15:
                      if not ANIM.MatchesActorStepTerrain(3, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 31;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    16:
                      if not ANIM.MatchesActorStepTerrain(0, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 32;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    17:
                      if not ANIM.MatchesActorStepTerrain(1, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 33;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    18:
                      if not ANIM.MatchesActorStepTerrain(3, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 34;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    19:
                      if not ANIM.MatchesActorStepTerrain(2, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 35;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    20:
                      if not ANIM.MatchesActorStepTerrain(3, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 36;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    21:
                      if not ANIM.MatchesActorStepTerrain(2, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 37;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    22:
                      if not ANIM.MatchesActorStepTerrain(0, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 38;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    23:
                      if not ANIM.MatchesActorStepTerrain(1, Index) then
                      begin
                        ANIM.ClearActorTileLayers(Index);
                        MAP.Slots^[Index].KindSpecificState := 39;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                  end;
                  case MAP.Slots^[Index].KindSpecificState of
                    0, 9, 10, 12, 16, 22:
                      if not ANIM.IsNextActorStepBlocked(0, Index) then
                        ANIM.ReserveNextActorTileState(Index, 0)
                      else if MAP.Slots^[Index].KindSpecificValue <> 0 then
                      begin
                        Dec(MAP.Slots^[Index].KindSpecificValue);
                        if ANIM.IsPackedPositionVisible(MAP.Slots^[Index].Position) <> 0 then
                          ANIM.PlayActorSoundWithRemovalChance(Index);
                      end;
                    1, 5, 6, 13, 17, 23:
                      if not ANIM.IsNextActorStepBlocked(1, Index) then
                        ANIM.ReserveNextActorTileState(Index, 1)
                      else if MAP.Slots^[Index].KindSpecificValue <> 0 then
                      begin
                        Dec(MAP.Slots^[Index].KindSpecificValue);
                        if ANIM.IsPackedPositionVisible(MAP.Slots^[Index].Position) <> 0 then
                          ANIM.PlayActorSoundWithRemovalChance(Index);
                      end;
                    2, 4, 11, 14, 19, 21:
                      if not ANIM.IsNextActorStepBlocked(2, Index) then
                        ANIM.ReserveNextActorTileState(Index, 2)
                      else if MAP.Slots^[Index].KindSpecificValue <> 0 then
                      begin
                        Dec(MAP.Slots^[Index].KindSpecificValue);
                        if ANIM.IsPackedPositionVisible(MAP.Slots^[Index].Position) <> 0 then
                          ANIM.PlayActorSoundWithRemovalChance(Index);
                      end;
                    3, 7, 8, 15, 18, 20:
                      if not ANIM.IsNextActorStepBlocked(3, Index) then
                        ANIM.ReserveNextActorTileState(Index, 3)
                      else if MAP.Slots^[Index].KindSpecificValue <> 0 then
                      begin
                        Dec(MAP.Slots^[Index].KindSpecificValue);
                        if ANIM.IsPackedPositionVisible(MAP.Slots^[Index].Position) <> 0 then
                          ANIM.PlayActorSoundWithRemovalChance(Index);
                      end;
                  end;
                end;
              2:
                begin
                  if (RoadPieceIndex = 2) or (RoadPieceIndex = 3) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 17) or (RoadPieceIndex = 18) or (RoadPieceIndex = 21) then
                    if not ANIM.IsNextActorStepBlocked(3, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 7, 0);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              3:
                begin
                  if (RoadPieceIndex = 2) or (RoadPieceIndex = 5) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 17) or (RoadPieceIndex = 20) or (RoadPieceIndex = 21) then
                    if not ANIM.MatchesActorStepTerrain(0, Index) or not ANIM.IsNextActorStepBlocked(2, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 4, 0);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              4:
                begin
                  if (RoadPieceIndex = 4) or (RoadPieceIndex = 5) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 19) or (RoadPieceIndex = 20) or (RoadPieceIndex = 21) then
                    if not ANIM.IsNextActorStepBlocked(2, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 11, 1);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              5:
                begin
                  if (RoadPieceIndex = 3) or (RoadPieceIndex = 4) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 18) or (RoadPieceIndex = 19) or (RoadPieceIndex = 21) then
                    if not ANIM.MatchesActorStepTerrain(1, Index) or not ANIM.IsNextActorStepBlocked(3, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 8, 1);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              6:
                begin
                  if (RoadPieceIndex = 4) or (RoadPieceIndex = 3) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 19) or (RoadPieceIndex = 18) or (RoadPieceIndex = 21) then
                    if not ANIM.IsNextActorStepBlocked(0, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 9, 2);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              7:
                begin
                  if (RoadPieceIndex = 3) or (RoadPieceIndex = 2) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 18) or (RoadPieceIndex = 17) or (RoadPieceIndex = 21) then
                    if not ANIM.MatchesActorStepTerrain(2, Index) or not ANIM.IsNextActorStepBlocked(1, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 6, 2);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              8:
                begin
                  if (RoadPieceIndex = 2) or (RoadPieceIndex = 5) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 17) or (RoadPieceIndex = 20) or (RoadPieceIndex = 21) then
                    if not ANIM.IsNextActorStepBlocked(1, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 5, 3);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              9:
                begin
                  if (RoadPieceIndex = 4) or (RoadPieceIndex = 5) or (RoadPieceIndex = 6) or
                    (RoadPieceIndex = 19) or (RoadPieceIndex = 20) or (RoadPieceIndex = 21) then
                    if not ANIM.MatchesActorStepTerrain(3, Index) or not ANIM.IsNextActorStepBlocked(0, Index) then
                      ANIM.UpdateActorMotionForTerrain(Index, 10, 3);
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
              10: ANIM.UpdateRoadTrafficSpriteOffsets(Index);
              11: ANIM.UpdateRoadTrafficSpriteOffsets(Index);
              12: ANIM.UpdateRoadTrafficSpriteOffsets(Index);
              13: ANIM.UpdateRoadTrafficSpriteOffsets(Index);
              EndOfFrameSequence:
                begin
                  case MAP.ActorFrameTable^[MAP.Slots^[Index].KindSpecificState,
                    Word(MAP.Slots^[Index].KindSpecificValue)].Direction of
                    0:
                      begin
                        if ANIM.MatchesActorStepTerrain(0, Index) = True then
                        begin
                          MAP.Slots^[Index].KindSpecificState :=
                            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(MAP.Slots^[Index].TileX + 1,
                                MAP.Slots^[Index].TileY) - MAP.FirstRoadTerrainKind].NextPathPositiveX;
                          MAP.Slots^[Index].TileX := MAP.Slots^[Index].TileX + 1;
                        end
                        else
                        begin
                          ANIM.SpawnActorAtPosition(MAP.Slots^[Index].Position, MAP.ExplosionActorKind);
                          ANIM.RemoveActorSlot(Index);
                        end;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    1:
                      begin
                        if ANIM.MatchesActorStepTerrain(1, Index) = True then
                        begin
                          MAP.Slots^[Index].KindSpecificState :=
                            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(MAP.Slots^[Index].TileX - 1,
                                MAP.Slots^[Index].TileY) - MAP.FirstRoadTerrainKind].NextPathNegativeX;
                          MAP.Slots^[Index].TileX := MAP.Slots^[Index].TileX - 1;
                        end
                        else
                        begin
                          ANIM.SpawnActorAtPosition(MAP.Slots^[Index].Position, MAP.ExplosionActorKind);
                          ANIM.RemoveActorSlot(Index);
                        end;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    2:
                      begin
                        if ANIM.MatchesActorStepTerrain(2, Index) = True then
                        begin
                          MAP.Slots^[Index].KindSpecificState :=
                            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(MAP.Slots^[Index].TileX,
                                MAP.Slots^[Index].TileY - 1) - MAP.FirstRoadTerrainKind].NextPathNegativeY;
                          MAP.Slots^[Index].TileY := MAP.Slots^[Index].TileY - 1;
                        end
                        else
                        begin
                          ANIM.SpawnActorAtPosition(MAP.Slots^[Index].Position, MAP.ExplosionActorKind);
                          ANIM.RemoveActorSlot(Index);
                        end;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    3:
                      begin
                        if ANIM.MatchesActorStepTerrain(3, Index) = True then
                        begin
                          MAP.Slots^[Index].KindSpecificState :=
                            MAP.TerrainTransitionsPtr^[DUMMY.ReadBoundedTerrainBaseKind(MAP.Slots^[Index].TileX,
                                MAP.Slots^[Index].TileY + 1) - MAP.FirstRoadTerrainKind].NextPathPositiveY;
                          MAP.Slots^[Index].TileY := MAP.Slots^[Index].TileY + 1;
                        end
                        else
                        begin
                          ANIM.SpawnActorAtPosition(MAP.Slots^[Index].Position, MAP.ExplosionActorKind);
                          ANIM.RemoveActorSlot(Index);
                        end;
                        { The repeated store is kept: dropping it changes the generated code. }
                        MAP.Slots^[Index].KindSpecificValue := 0;
                        MAP.Slots^[Index].KindSpecificValue := 0;
                      end;
                    4:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 1;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    5:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 0;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    6:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 3;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    7:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 2;
                        MAP.Slots^[Index].KindSpecificValue := 14;
                      end;
                    8:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 13;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    9:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 12;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    10:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 15;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    11:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 14;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    12:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 17;
                        MAP.Slots^[Index].KindSpecificValue := 14;
                      end;
                    13:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 16;
                        MAP.Slots^[Index].KindSpecificValue := 14;
                      end;
                    14:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 19;
                        MAP.Slots^[Index].KindSpecificValue := 14;
                      end;
                    15:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 18;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    16:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 21;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    17:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 20;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    18:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 23;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                    19:
                      begin
                        MAP.Slots^[Index].KindSpecificState := 22;
                        MAP.Slots^[Index].KindSpecificValue := 15;
                      end;
                  end;
                  ANIM.UpdateRoadTrafficSpriteOffsets(Index);
                end;
            end;
          end;
      end;
  end;
end;
end.
