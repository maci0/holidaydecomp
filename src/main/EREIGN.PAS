unit EREIGN;
{ Pascal reconstruction of German code segment 18 (24990 bytes).
  Role: event actors and construction previews.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses UBERMENU;

type
  TEventSite = packed record
    X, Y: Word;
    { Variants gate the decreasing and increasing height-counter paths. }
    PrimaryDescentVariant, PrimaryAscentVariant: Word;
    Kind, AltX, AltY: Word;
    AlternateDescentVariant, AlternateAscentVariant: Word;
  end;
  TEventSiteTable = array[0..11] of TEventSite;
const
  EventSitesSizeCheck = 1 div Ord(SizeOf(TEventSiteTable) = 216);
var
  EventSites: TEventSiteTable absolute UBERMENU.EventSiteBackingBytes;
type
  TSpawnOffset = packed record X1, Y1, X2, Y2, X3, Y3: Integer; end;
  TSpawnOffsetTable = array[0..3] of TSpawnOffset;
const
  SpawnOffsetsSizeCheck = 1 div Ord(SizeOf(TSpawnOffsetTable) = 48);
var
  SpawnOffsets: TSpawnOffsetTable absolute UBERMENU.SpawnOffsetBackingBytes;
procedure UpdateConstructionPreview;
procedure UpdateMapToolPreview;
procedure RenderConstructionPreview;
procedure RestoreObjectBackgroundRects;
procedure RestoreSortedObjectBackgroundRects;
procedure SpawnActorsForTileKind(Coord: LongInt);
procedure SpawnWorldAndViewportActors;
procedure AdvanceActorEventState(ActorIndex: Word);
procedure AdvanceEventActors;


implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, DUMMY, BACKGROU, DATEN, BAUMENU, GFX, DARSTELL, WAVEFX, SCHLUSS, WORLDOBJ,
  ANIM, OBJEKT, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, BACKGROU, DUMMY, DATEN, BAUMENU, GFX, DARSTELL, SCHLUSS, WORLDOBJ, ANIM,
  OBJEKT, SOUND, MAP;
{$ENDIF}


{ ADDRESS: MAIN 0x00120014 }
procedure UpdateConstructionPreview;
label CheckFootprint;
type
  TPreviewActorSlot = MAP.TActorRuntimeStateView;
  TPreviewActorSlots = array[0..1600] of TPreviewActorSlot; PPreviewActorSlots = ^TPreviewActorSlots;
  TConstructionPreviewPoint = packed record X, Y: Integer; end;
  TMapPointStorage = GFX.TMapPoint;
  PMapPointStorage = ^TMapPointStorage;
  TToolPreviewView = packed record Count, X, Y: Integer; Tail: Word; end;
  TTileKindSet = set of Byte;
  TExistingKindsView = packed record Pad: array[0..13] of Byte; Kinds: TTileKindSet; Tail: array[0..17] of Byte; end;
  TRestrictedTerrainKindsView = packed record Pad: array[0..109] of Byte; Kinds: TTileKindSet; end;
  TSabotageActionView = packed record
    Pad: array[0..545] of Byte; Cost: LongInt; AllowedBuildingKinds: array[0..5] of Word;
  end;
  TSabotageActions = array[0..8] of TSabotageActionView; PSabotageActions = ^TSabotageActions;
  TFootprintDimensions = GFX.TFootprintView;
  TFootprintTable = array[0..126] of TFootprintDimensions; PFootprintTable = ^TFootprintTable;
  TBuildingKindView = GFX.TPlacementTileRuleView;
  TBuildingKinds = array[0..126] of TBuildingKindView; PBuildingKinds = ^TBuildingKinds;
const
  PreviewActorSlotsSize = 1 div Ord(SizeOf(TPreviewActorSlots) = $FA28);
  SabotageActionsSize = 1 div Ord(SizeOf(TSabotageActions) = $13C2);
  FootprintTableSize = 1 div Ord(SizeOf(TFootprintTable) = 2032);
  BuildingKindsSize = 1 div Ord(SizeOf(TBuildingKinds) = 2540);
  TileKindSetSize = 1 div Ord(SizeOf(TTileKindSet) = 32);
var
  I, J, N: Integer;
  Value: LongInt;
  Invalid: Boolean;
  K: Integer;
  StartX: Integer absolute MAP.DragPreviewStartX;
  StartY: Integer absolute MAP.DragPreviewStartY;
  Endpoint: TConstructionPreviewPoint absolute MAP.DragPreviewEndCoordBits;
  Origin: TConstructionPreviewPoint absolute MAP.PreviewOriginStorage;
  SelectedKind: Word absolute MAP.SelectedConstructionKindStorage;
  PreviewKind: Word absolute MAP.PreviewKindStorage;
  Preview: TToolPreviewView absolute MAP.ToolPreviewStorage;
  Existing: TExistingKindsView absolute DATEN.ClassSlotsAndTerrainKindStorage;
  Restricted: TRestrictedTerrainKindsView absolute DATEN.PadData1200_018A;
begin
  if (MAP.ActiveMapToolMode = 16) and (MAP.DragPreviewActiveFlag = 1) then
  begin
    Preview.Count := 0;
    Endpoint.X := MAP.HoveredTileX;
    Endpoint.Y := MAP.HoveredTileY;
    if (MAP.PointerInput.DragStartTerrainKind <> 2) and (MAP.PointerInput.DragStartTerrainKind <> 3) then
    begin
      if Abs(Endpoint.X - StartX) > Abs(Endpoint.Y - StartY) then
      begin
        if StartX < Endpoint.X then
        begin
          I := StartX;
          while (UBERMENU.CanExtendConstructionDragLine(I, StartY) = True) and (I <= Endpoint.X) do
          begin
            if (DUMMY.ReadBoundedStructureTileKind(I, StartY) = 255) or (DUMMY.ReadBoundedStructureTileKind(I, StartY) =
  12) then
            begin
              N := Preview.Count + 1;
              PPreviewActorSlots(MAP.Slots)^[N].TileX := I;
              PPreviewActorSlots(MAP.Slots)^[N].TileY := StartY;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
              PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(I, StartY);
              Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
              Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
              PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
              PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
              ANIM.SaveActorBackgroundForDrawing(N);
              Inc(Preview.Count);
            end;
            Inc(I);
          end;
        end
        else
        begin
          I := StartX;
          while (UBERMENU.CanExtendConstructionDragLine(I, StartY) = True) and (I >= Endpoint.X) do
          begin
            if (DUMMY.ReadBoundedStructureTileKind(I, StartY) = 255) or (DUMMY.ReadBoundedStructureTileKind(I, StartY) =
  12) then
            begin
              N := Preview.Count + 1;
              PPreviewActorSlots(MAP.Slots)^[N].TileX := I;
              PPreviewActorSlots(MAP.Slots)^[N].TileY := StartY;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
              PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(I, StartY);
              Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
              Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
              PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
              PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
              ANIM.SaveActorBackgroundForDrawing(N);
              Inc(Preview.Count);
            end;
            Dec(I);
          end;
        end;
      end
      else
      begin
        if StartY < Endpoint.Y then
        begin
          J := StartY;
          while (UBERMENU.CanExtendConstructionDragLine(StartX, J) = True) and (J <= Endpoint.Y) do
          begin
            if (DUMMY.ReadBoundedStructureTileKind(StartX, J) = 255) or (DUMMY.ReadBoundedStructureTileKind(StartX, J) =
  12) then
            begin
              N := Preview.Count + 1;
              PPreviewActorSlots(MAP.Slots)^[N].TileX := StartX;
              PPreviewActorSlots(MAP.Slots)^[N].TileY := J;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
              PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(StartX, J);
              Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
              Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
              PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
              PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
              ANIM.SaveActorBackgroundForDrawing(N);
              Inc(Preview.Count);
            end;
            Inc(J);
          end;
        end
        else
        begin
          J := StartY;
          while (UBERMENU.CanExtendConstructionDragLine(StartX, J) = True) and (J >= Endpoint.Y) do
          begin
            if (DUMMY.ReadBoundedStructureTileKind(StartX, J) = 255) or (DUMMY.ReadBoundedStructureTileKind(StartX, J) =
  12) then
            begin
              N := Preview.Count + 1;
              PPreviewActorSlots(MAP.Slots)^[N].TileX := StartX;
              PPreviewActorSlots(MAP.Slots)^[N].TileY := J;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
              PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
              PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
              PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(StartX, J);
              Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
              Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
              PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
              PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
              ANIM.SaveActorBackgroundForDrawing(N);
              Inc(Preview.Count);
            end;
            Dec(J);
          end;
        end;
      end;
    end
    else
    begin
      if Abs(Endpoint.X - StartX) > Abs(Endpoint.Y - StartY) then
      begin
        if StartX < Endpoint.X then
        begin
          I := StartX;
          while (UBERMENU.CanPlaceConstructionCrossingTile(I, StartY) = True) and (I <= Endpoint.X) do
          begin
            N := Preview.Count + 1;
            PPreviewActorSlots(MAP.Slots)^[N].TileX := I;
            PPreviewActorSlots(MAP.Slots)^[N].TileY := StartY;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
            PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(I, StartY);
            Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
            Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
            PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
            PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
            ANIM.SaveActorBackgroundForDrawing(N);
            Inc(Preview.Count);
            Inc(I);
          end;
        end
        else
        begin
          I := StartX;
          while (UBERMENU.CanPlaceConstructionCrossingTile(I, StartY) = True) and (I >= Endpoint.X) do
          begin
            N := Preview.Count + 1;
            PPreviewActorSlots(MAP.Slots)^[N].TileX := I;
            PPreviewActorSlots(MAP.Slots)^[N].TileY := StartY;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
            PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(I, StartY);
            Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
            Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
            PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
            PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
            ANIM.SaveActorBackgroundForDrawing(N);
            Inc(Preview.Count);
            Dec(I);
          end;
        end;
      end
      else
      begin
        if StartY < Endpoint.Y then
        begin
          J := StartY;
          while (UBERMENU.CanPlaceConstructionCrossingTile(StartX, J) = True) and (J <= Endpoint.Y) do
          begin
            N := Preview.Count + 1;
            PPreviewActorSlots(MAP.Slots)^[N].TileX := StartX;
            PPreviewActorSlots(MAP.Slots)^[N].TileY := J;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
            PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(StartX, J);
            Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
            Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
            PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
            PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
            ANIM.SaveActorBackgroundForDrawing(N);
            Inc(Preview.Count);
            Inc(J);
          end;
        end
        else
        begin
          J := StartY;
          while (UBERMENU.CanPlaceConstructionCrossingTile(StartX, J) = True) and (J >= Endpoint.Y) do
          begin
            N := Preview.Count + 1;
            PPreviewActorSlots(MAP.Slots)^[N].TileX := StartX;
            PPreviewActorSlots(MAP.Slots)^[N].TileY := J;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
            PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
    ANIM.GetRotatedTileVariant(StartX, J);
            Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
            Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
            PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
            PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
            ANIM.SaveActorBackgroundForDrawing(N);
            Inc(Preview.Count);
            Dec(J);
          end;
        end;
      end;
    end;
  end
  else
  begin
    Origin.X := MAP.HoveredTileX;
    Origin.Y := MAP.HoveredTileY;
    if Origin.X < 0 then Origin.X := 0;
    if Origin.Y < 0 then Origin.Y := 0;
    if Origin.X > 250 then Origin.X := 250;
    if Origin.Y > 250 then Origin.Y := 250;
    if (MAP.ActiveMapToolMode = 8) or (MAP.ActiveMapToolMode = 21) then
      if (DUMMY.ReadBoundedStructureTileKind(MAP.HoveredTileX, MAP.HoveredTileY) < 255) and
         (DUMMY.ReadBoundedStructureTileKind(MAP.HoveredTileX, MAP.HoveredTileY) <> 12) then
      begin
        GFX.NormalizeMapPoint(MAP.PLongIntValue(@MAP.HoveredTileX)^, PMapPointStorage(@Origin)^);
        PreviewKind := DUMMY.ReadBoundedStructureTileKind(Origin.X, Origin.Y);
      end;
    Preview.Count := 0;
    Invalid := False;
    if (MAP.ActiveMapToolMode <> 8) and (MAP.ActiveMapToolMode <> 16) and (MAP.ActiveMapToolMode <> 21) then
    begin
      PreviewKind := SelectedKind;
      if GFX.ValidateTilePlacement(Origin.X, Origin.Y, Byte(PreviewKind), 1, Value) = 0 then
        Invalid := False
      else
        Invalid := True;
    end
    else if MAP.ActiveMapToolMode = 16 then
    begin
      PreviewKind := 0;
      if GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@Origin.X)^) then
      begin
        if (UBERMENU.CanPlaceConstructionCrossingTile(Origin.X, Origin.Y) or
  UBERMENU.CanPlaceConstructionGroundTile(Origin.X, Origin.Y)) and
           not (WORLDOBJ.GetActorBalance(1) < MAP.ConstructionCosts.LinePlacementPerTile) then
        begin
          if (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] >= 55) and
             (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] <= 94) then
            Invalid := not (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] in Restricted.Kinds)
          else
            Invalid := False;
        end
        else Invalid := True;
      end
      else Invalid := True;
    end
    else if MAP.ActiveMapToolMode = 21 then
    begin
      Invalid := True;
      if GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@Origin.X)^) then
        if MAP.TileOwnerIdMap^[Origin.X, Origin.Y] <> 1 then
        begin
          if Boolean(1) and
             (PSabotageActions(MAP.SabotageActionsPtr)^[
             MAP.AuctionDecisions.SelectedSabotageItem].Cost > WORLDOBJ.GetActorBalance(1)) then
            goto CheckFootprint;
          case MAP.AuctionDecisions.SelectedSabotageItem of
            0:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then
              begin
                K := 0;
                while K <= 5 do
                begin
                  if MAP.StructureTileKindMap^[Origin.X, Origin.Y] =
                     PSabotageActions(MAP.SabotageActionsPtr)^[
             MAP.AuctionDecisions.SelectedSabotageItem].AllowedBuildingKinds[K] then
                  begin
                    K := 5;
                    Invalid := False;
                  end;
                  Inc(K);
                end;
              end;
            3:
              if (MAP.TerrainSlopeKindMap^[Origin.X, Origin.Y] = 16) and
                 (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] = 2) then Invalid := False;
            1:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            2:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            4:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            5:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) and
                 (PBuildingKinds(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Origin.X, Origin.Y]].ClassID = 9) then
                   Invalid := False;
            6:
              if MAP.StructureTileKindMap^[Origin.X, Origin.Y] = 31 then Invalid := False;
            7:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            8:
              if (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] >= 10) and
                 (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] <= 58) then Invalid := False;
          end;
        end;
    end;
  CheckFootprint:
    for I := 0 to Word(PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Width) - 1 do
      for J := 0 to Word(PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Height) - 1 do
      begin
        N := J + 1 + Integer(Word(PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Height) * Word(I));
        case MAP.ActiveMapToolMode of
          8, 21:
            if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then
            begin
              if not Invalid then
              begin
                PPreviewActorSlots(MAP.Slots)^[N].TileX := Origin.X + I;
                PPreviewActorSlots(MAP.Slots)^[N].TileY := Origin.Y + J;
                PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
                PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
                PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
                PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
                PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
                  ANIM.GetRotatedTileVariant(Origin.X + I, Origin.Y + J);
                Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
                Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
                PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
                PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
                ANIM.SaveActorBackgroundForDrawing(N);
                Inc(Preview.Count);
              end
              else
              begin
                PPreviewActorSlots(MAP.Slots)^[N].TileX := Origin.X + I;
                PPreviewActorSlots(MAP.Slots)^[N].TileY := Origin.Y + J;
                PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
                PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
                PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
                PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
                PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := 380 + ANIM.GetRotatedTileVariant(Origin.X + I,
    Origin.Y + J);
                Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
                Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
                PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
                PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
                ANIM.SaveActorBackgroundForDrawing(N);
                Inc(Preview.Count);
              end;
            end
            else
            begin
              I := Word(PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Width) - 1;
              J := Word(PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Height) - 1;
            end;
        else
          if not Invalid then
          begin
            PPreviewActorSlots(MAP.Slots)^[N].TileX := Origin.X + I;
            PPreviewActorSlots(MAP.Slots)^[N].TileY := Origin.Y + J;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
            PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := DATEN.ConstructionPreviewSprites.Base +
              ANIM.GetRotatedTileVariant(Origin.X + I, Origin.Y + J);
            Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
            Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
            PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
            PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
            ANIM.SaveActorBackgroundForDrawing(N);
            Inc(Preview.Count);
          end
          else
          begin
            PPreviewActorSlots(MAP.Slots)^[N].TileX := Origin.X + I;
            PPreviewActorSlots(MAP.Slots)^[N].TileY := Origin.Y + J;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetX := 0;
            PPreviewActorSlots(MAP.Slots)^[N].PixelOffsetY := 0;
            PPreviewActorSlots(MAP.Slots)^[N].UnresolvedByteBeforeOcclusion := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SkipOcclusionAndTileCleanup := 1;
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := 380 + ANIM.GetRotatedTileVariant(Origin.X + I, Origin.Y + J);
            Preview.X := PPreviewActorSlots(MAP.Slots)^[N].TileX;
            Preview.Y := PPreviewActorSlots(MAP.Slots)^[N].TileY;
            PPreviewActorSlots(MAP.Slots)^[N].Visible := 1;
            PPreviewActorSlots(MAP.Slots)^[N].Kind := 6;
            ANIM.SaveActorBackgroundForDrawing(N);
            Inc(Preview.Count);
          end;
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x0012124f }
procedure UpdateMapToolPreview;
type
  TMapToolPreviewSlot = packed record
    TileX, TileY: Integer;
    PixelOffsetX, PixelOffsetY: Word;
    KindSpecificSelector: Word;
    SpriteIndex: Word;
    OpaqueBeforeFlags: array[0..7] of Byte;
    UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    OpaqueTail: array[0..15] of Byte;
  end;
  TMapToolPreviewSlots = array[0..0] of TMapToolPreviewSlot;
  PMapToolPreviewSlots = ^TMapToolPreviewSlots;
begin
  case Integer(ActiveMapToolMode) of
    6, 7:
    begin
      ReadCursorMapCellAbovePointer(HoveredTileX);
      PMapToolPreviewSlots(Slots)^[0].Kind := 0;
      ToolPreviewState.ActorCount := 0;
      PMapToolPreviewSlots(Slots)^[0].TileX := HoveredTileX;
      PMapToolPreviewSlots(Slots)^[0].TileY := HoveredTileY;
      PMapToolPreviewSlots(Slots)^[0].PixelOffsetX := 25;
      PMapToolPreviewSlots(Slots)^[0].PixelOffsetY := 6;
      PMapToolPreviewSlots(Slots)^[0].UnresolvedByteBeforeOcclusion := 1;
      PMapToolPreviewSlots(Slots)^[0].SkipOcclusionAndTileCleanup := 1;
      Inc(ToolPreviewState.AnimationFrame);
      if ToolPreviewState.AnimationFrame > 7 then
        ToolPreviewState.AnimationFrame := 0;
      case ActiveMapToolMode of
        6:
        begin
          PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 16;
          PMapToolPreviewSlots(Slots)^[0].Kind := 14;
        end;
        7:
        begin
          PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 8;
          PMapToolPreviewSlots(Slots)^[0].Kind := 15;
        end;
      end;
      ProjectedTileColumn := (PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) -
        (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
      ProjectedTileRow := PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) +
        (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY));
      ToolPreviewState.TileX := PMapToolPreviewSlots(Slots)^[0].TileX;
      ToolPreviewState.TileY := PMapToolPreviewSlots(Slots)^[0].TileY;
      PMapToolPreviewSlots(Slots)^[0].Visible := 1;
      SaveActorBackgroundForDrawing(0);
    end;
    8..21:
    begin
      ReadCursorMapCell(HoveredTileX);
      PMapToolPreviewSlots(Slots)^[0].Kind := 0;
      ToolPreviewState.ActorCount := 0;
      UpdateConstructionPreview;
      if ActiveMapToolMode = 8 then
      begin
        PMapToolPreviewSlots(Slots)^[0].Kind := 13;
        PMapToolPreviewSlots(Slots)^[0].TileX := HoveredTileX;
        PMapToolPreviewSlots(Slots)^[0].TileY := HoveredTileY;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetX := 16;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetY := 0;
        PMapToolPreviewSlots(Slots)^[0].UnresolvedByteBeforeOcclusion := 1;
        PMapToolPreviewSlots(Slots)^[0].SkipOcclusionAndTileCleanup := 1;
        Inc(ToolPreviewState.AnimationFrame);
        if ToolPreviewState.AnimationFrame > 7 then
          ToolPreviewState.AnimationFrame := 0;
        PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 60;
        ProjectedTileColumn := (PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) -
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
        ProjectedTileRow := PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) +
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PMapToolPreviewSlots(Slots)^[0].TileX;
        ToolPreviewState.TileY := PMapToolPreviewSlots(Slots)^[0].TileY;
        PMapToolPreviewSlots(Slots)^[0].Visible := 1;
        SaveActorBackgroundForDrawing(0);
      end;
      if ActiveMapToolMode = 21 then
      begin
        PMapToolPreviewSlots(Slots)^[0].Kind := 16;
        PMapToolPreviewSlots(Slots)^[0].TileX := HoveredTileX;
        PMapToolPreviewSlots(Slots)^[0].TileY := HoveredTileY;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetX := 22;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetY := 0;
        PMapToolPreviewSlots(Slots)^[0].UnresolvedByteBeforeOcclusion := 1;
        PMapToolPreviewSlots(Slots)^[0].SkipOcclusionAndTileCleanup := 1;
        Inc(ToolPreviewState.AnimationFrame);
        if ToolPreviewState.AnimationFrame > 7 then
          ToolPreviewState.AnimationFrame := 0;
        PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 68;
        ProjectedTileColumn := (PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) -
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY)) - 1000) div 2 - 500;
        ProjectedTileRow := PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) +
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PMapToolPreviewSlots(Slots)^[0].TileX;
        ToolPreviewState.TileY := PMapToolPreviewSlots(Slots)^[0].TileY;
        PMapToolPreviewSlots(Slots)^[0].Visible := 1;
        SaveActorBackgroundForDrawing(0);
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x0012155b }
procedure RenderConstructionPreview;
type
  TPreviewActorView = packed record
    TileX, TileY: Integer;
    PixelOffsetX, PixelOffsetY, KindSpecificSelector: Word;
    SpriteIndex: Integer;
    Pad: array[0..7] of Byte;
    UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    KindSpecificState: Word;
    KindSpecificValue: LongInt;
    KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word;
  end;
  TPreviewActorViews = array[0..0] of TPreviewActorView;
  PPreviewActorViews = ^TPreviewActorViews;
var
  ActorIndex: Integer;
label AfterLoop;
begin
  case Integer(ActiveMapToolMode) of
    6, 7:
    begin
      case ActiveMapToolMode of
        6: PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 16;
        7: PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 8;
      end;
      ProjectedTileColumn := (PPreviewActorViews(Slots)^[0].TileX - Integer(ViewportOriginX) -
        (PPreviewActorViews(Slots)^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
      ProjectedTileRow := PPreviewActorViews(Slots)^[0].TileX - Integer(ViewportOriginX) +
        (PPreviewActorViews(Slots)^[0].TileY - Integer(ViewportOriginY));
      ToolPreviewState.TileX := PPreviewActorViews(Slots)^[0].TileX;
      ToolPreviewState.TileY := PPreviewActorViews(Slots)^[0].TileY;
      PPreviewActorViews(Slots)^[0].Visible := 1;
      DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 1);
    end;
    8..21:
    begin
      if ToolPreviewState.ActorCount = 0 then
        goto AfterLoop;
      for ActorIndex := 1 to ToolPreviewState.ActorCount + 1 - 1 do
      begin
        ProjectedTileColumn := (PPreviewActorViews(Slots)^[ActorIndex].TileX - Integer(ViewportOriginX) -
          (PPreviewActorViews(Slots)^[ActorIndex].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
        ProjectedTileRow := PPreviewActorViews(Slots)^[ActorIndex].TileX - Integer(ViewportOriginX) +
          (PPreviewActorViews(Slots)^[ActorIndex].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PPreviewActorViews(Slots)^[ActorIndex].TileX;
        ToolPreviewState.TileY := PPreviewActorViews(Slots)^[ActorIndex].TileY;
        PPreviewActorViews(Slots)^[ActorIndex].Visible := 1;
        DrawSceneSprite(ActorIndex, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 7, 4, 0);
      end;
    AfterLoop:
      if ActiveMapToolMode = 8 then
      begin
        PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 60;
        ProjectedTileColumn := (PPreviewActorViews(Slots)^[0].TileX - Integer(ViewportOriginX) -
          (PPreviewActorViews(Slots)^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
        ProjectedTileRow := PPreviewActorViews(Slots)^[0].TileX - Integer(ViewportOriginX) +
          (PPreviewActorViews(Slots)^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PPreviewActorViews(Slots)^[0].TileX;
        ToolPreviewState.TileY := PPreviewActorViews(Slots)^[0].TileY;
        PPreviewActorViews(Slots)^[0].Visible := 1;
        DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 0);
      end;
      if ActiveMapToolMode = 21 then
      begin
        PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 68;
        ProjectedTileColumn := (PPreviewActorViews(Slots)^[0].TileX - Integer(ViewportOriginX) -
          (PPreviewActorViews(Slots)^[0].TileY - Integer(ViewportOriginY)) + 1000) div 2 - 500;
        ProjectedTileRow := PPreviewActorViews(Slots)^[0].TileX - Integer(ViewportOriginX) +
          (PPreviewActorViews(Slots)^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PPreviewActorViews(Slots)^[0].TileX;
        ToolPreviewState.TileY := PPreviewActorViews(Slots)^[0].TileY;
        PPreviewActorViews(Slots)^[0].Visible := 1;
        DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 0);
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00121836 }
procedure RestoreObjectBackgroundRects;
label Done;
var
  SlotIndex: Integer;
  RestoreCount: Word absolute MAP.ToolPreviewStorage;
  TargetDC: Word absolute MAP.MainMapCanvasHandle;
  SourceDC: Word absolute MAP.SharedBitmapStorage;
begin
  if Slots^[0].Kind <> 0 then
    WinProcs.BitBlt(TargetDC, Slots^[0].ScreenLeft, Slots^[0].ScreenTop,
      Slots^[0].ScreenWidth, Slots^[0].ScreenHeight, SourceDC,
      Slots^[0].ScreenLeft, Slots^[0].ScreenTop, WinTypes.SRCCOPY);
  if RestoreCount = 0 then
    goto Done;
  for SlotIndex := 1 to RestoreCount + 1 - 1 do
    WinProcs.BitBlt(TargetDC, Slots^[SlotIndex].ScreenLeft, Slots^[SlotIndex].ScreenTop,
      Slots^[SlotIndex].ScreenWidth, Slots^[SlotIndex].ScreenHeight, SourceDC,
      Slots^[SlotIndex].ScreenLeft, Slots^[SlotIndex].ScreenTop, WinTypes.SRCCOPY);
Done:
end;

{ ADDRESS: MAIN 0x00121919 }
procedure RestoreSortedObjectBackgroundRects;
type
  TSortedObjectIndexView = packed record
    SlotIndex: Word;
    Unrecovered: Word;
    SortKey: SmallInt;
  end;
  TSortedObjectIndexViews = array[0..0] of TSortedObjectIndexView;
  PSortedObjectIndexViews = ^TSortedObjectIndexViews;
var
  SortedIndex: Integer;
  TargetDC: Word absolute MAP.MainMapCanvasHandle;
  SourceDC: Word absolute MAP.SharedBitmapStorage;
begin
  if VisibleActorCount > 0 then
    for SortedIndex := 1 to VisibleActorCount do
      WinProcs.BitBlt(TargetDC,
        Slots^[PSortedObjectIndexViews(VisibleActorsPtr)^[SortedIndex].SlotIndex].ScreenLeft,
        Slots^[PSortedObjectIndexViews(VisibleActorsPtr)^[SortedIndex].SlotIndex].ScreenTop,
        Slots^[PSortedObjectIndexViews(VisibleActorsPtr)^[SortedIndex].SlotIndex].ScreenWidth,
        Slots^[PSortedObjectIndexViews(VisibleActorsPtr)^[SortedIndex].SlotIndex].ScreenHeight,
        SourceDC,
        Slots^[PSortedObjectIndexViews(VisibleActorsPtr)^[SortedIndex].SlotIndex].ScreenLeft,
        Slots^[PSortedObjectIndexViews(VisibleActorsPtr)^[SortedIndex].SlotIndex].ScreenTop,
        WinTypes.SRCCOPY);
end;

{ ADDRESS: MAIN 0x00121a25 }
procedure SpawnActorsForTileKind(Coord: LongInt);
type
  TEventCoordPair = packed record
    case Word of
      0: (Value: LongInt);
      1: (X, Y: Integer);
  end;
var Reserved0, P, Q, Reserved1: LongInt; Reserved2: Word;
begin
  P := Coord;
  case DUMMY.ReadBoundedStructureTileKind(TEventCoordPair(Coord).X, TEventCoordPair(Coord).Y) of
    7:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 4, 0) then
        ANIM.SpawnActorAtPosition(P, 4);
    58:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 66, 0) then
        ANIM.SpawnActorAtPosition(P, 66);
    6:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 67, 0) then
        ANIM.SpawnActorAtPosition(P, 67);
    73:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if Random(2) = 1 then
        begin
          if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 68, 0) then
            ANIM.SpawnActorAtPosition(P, 68);
        end
        else
        begin
          if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 69, 0) then
            ANIM.SpawnActorAtPosition(P, 69);
        end;
      end;
    87:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 48, 0) then
        ANIM.SpawnActorAtPosition(P, 48);
    78:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 49, 0) then
          ANIM.SpawnActorAtPosition(P, 49);
      end;
    80:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 50, 0) then
          ANIM.SpawnActorAtPosition(P, 50);
      end;
    70:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 52, 0) then
          ANIM.SpawnActorAtPosition(P, 52);
      end;
    65:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        case Random(6) of
          0:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 71, 0) then
              ANIM.SpawnActorAtPosition(P, 71);
          1:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 72, 0) then
              ANIM.SpawnActorAtPosition(P, 72);
          2:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 73, 0) then
              ANIM.SpawnActorAtPosition(P, 73);
          3:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 74, 0) then
              ANIM.SpawnActorAtPosition(P, 74);
          4:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 75, 0) then
              ANIM.SpawnActorAtPosition(P, 75);
          5:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 76, 0) then
              ANIM.SpawnActorAtPosition(P, 76);
        end;
      end;
    74:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 59, 0) then
          ANIM.SpawnActorAtPosition(P, 59);
      end;
    55:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 60, 0) then
          ANIM.SpawnActorAtPosition(P, 60);
      end;
    38:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 61, 0) then
          ANIM.SpawnActorAtPosition(P, 61);
      end;
    56:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X3 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y3 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 62, 0) then
          ANIM.SpawnActorAtPosition(P, 62);
      end;
    39:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 64, 0) then
          ANIM.SpawnActorAtPosition(P, 64);
      end;
    64:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 63, 0) then
          ANIM.SpawnActorAtPosition(P, 63);
      end;
    32:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 26, 0) then
          ANIM.SpawnActorAtPosition(P, 26);
      end;
    33:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 27, 0) then
          ANIM.SpawnActorAtPosition(P, 27);
      end;
    20:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 39, 0) then
        ANIM.SpawnActorAtPosition(P, 39);
    23:
      if DUMMY.ReadBoundedActorTileState(0, TEventCoordPair(P).Y, TEventCoordPair(P).X) = 255 then
        ANIM.SpawnActorAtPosition(P, 46);
    72:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 40, 0) then
          ANIM.SpawnActorAtPosition(P, 40);
      end;
    57:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 41, 0) then
        ANIM.SpawnActorAtPosition(P, 41);
    69:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[DATEN.MapFacing].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[DATEN.MapFacing].Y2 + TEventCoordPair(P).Y;
        case Random(4) of
          0:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 28, 0) then
              ANIM.SpawnActorAtPosition(P, 28);
          1:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 29, 0) then
              ANIM.SpawnActorAtPosition(P, 29);
          2:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 30, 0) then
              ANIM.SpawnActorAtPosition(P, 30);
          3:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, 31, 0) then
              ANIM.SpawnActorAtPosition(P, 31);
        end;
      end;
    40..51:
      if Random(35) = 12 then
        if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
          case Random(3) of
            0:
              if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 7, 0) then
                ANIM.SpawnActorAtPosition(P, 7);
            1:
              if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 8, 0) then
                ANIM.SpawnActorAtPosition(P, 8);
            2:
              if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, 9, 0) then
                ANIM.SpawnActorAtPosition(P, 9);
          end;
    88..107:
      if Random(30) < 1 then
        if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
          case Random(3) of
            0:
              if not ANIM.HasAnyActorAtTile(TEventCoordPair(P).Y, TEventCoordPair(P).X) then
                ANIM.SpawnActorAtPosition(P, 34);
            1:
              if not ANIM.HasAnyActorAtTile(TEventCoordPair(P).Y, TEventCoordPair(P).X) then
                ANIM.SpawnActorAtPosition(P, 35);
            2:
              if not ANIM.HasAnyActorAtTile(TEventCoordPair(P).Y, TEventCoordPair(P).X) then
                ANIM.SpawnActorAtPosition(P, 36);
          end;
  end;
end;

{ ADDRESS: MAIN 0x00122373 }
procedure SpawnWorldAndViewportActors;
type
  TTileOffset = packed record X, Y: Integer; end;
  TSpawnOffsetPair = array[0..3, 123..124] of TTileOffset;
  TSpawnOffsetQuad = array[0..3, 104..107] of TTileOffset;
  TSpawnOffsetPairView = packed record
    Pad: array[0..67] of Byte; Directions: TSpawnOffsetPair; Tail: array[0..411] of Byte;
  end;
  TSpawnOffsetQuadView = packed record
    Pad: array[0..383] of Byte; Directions: TSpawnOffsetQuad; Tail: array[0..63] of Byte;
  end;
const
  SpawnOffsetPairViewSize = 1 div Ord(SizeOf(TSpawnOffsetPairView) = 512);
  SpawnOffsetQuadViewSize = 1 div Ord(SizeOf(TSpawnOffsetQuadView) = 512);
var
  I, J, Y, X, Y2, X2, Reserved0, Reserved1, Reserved2: Integer;
  PairOffsets: TSpawnOffsetPairView absolute UBERMENU.Data3C00;
  QuadOffsets: TSpawnOffsetQuadView absolute SCHLUSS.Data3200;
begin
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
  begin
    X := Random(250);
    Y := Random(250);
    if (DUMMY.ReadBoundedTerrainSlopeKind(X, Y) = 16) and
       (DUMMY.ReadBoundedTerrainBaseKind(X, Y) = 2) and (Integer(MAP.SpawnedKind3Count) < 10) and
       not ANIM.HasActorSpawnConflict(Y, X, 3, 0) then
    begin
      ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 3);
      Inc(MAP.SpawnedKind3Count);
      if ((DUMMY.ReadBoundedTerrainBaseKind(X + 2, Y) = 0) or
          (DUMMY.ReadBoundedTerrainBaseKind(X - 2, Y) = 0) or
          (DUMMY.ReadBoundedTerrainBaseKind(X, Y + 2) = 0) or
          (DUMMY.ReadBoundedTerrainBaseKind(X, Y - 2) = 0)) and (X > 3) then
        X := X - 3;
    end;
    X := Random(250);
    Y := Random(250);
    if (DUMMY.ReadBoundedTerrainSlopeKind(X, Y) = 16) and
       (DUMMY.ReadBoundedTerrainBaseKind(X, Y) = 2) and (Integer(MAP.SpawnedKind2Count) < 10) and
       not ANIM.HasActorSpawnConflict(Y, X, 2, 0) then
    begin
      ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 2);
      Inc(MAP.SpawnedKind2Count);
    end;
    for I := 0 to 60 do
      for J := 0 to 10 do
      begin
        X := MAP.IsometricGrid[J, I].X + Integer(MAP.ViewportOriginX);
        Y := MAP.IsometricGrid[J, I].Y + Integer(MAP.ViewportOriginY);
        if (X < 250) and (X > 0) and (Y < 250) and (Y > 0) then
          case DUMMY.ReadBoundedStructureTileKind(X, Y) of
            112:
              if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
              begin
                X2 := SpawnOffsets[DATEN.MapFacing].X2 + X;
                Y2 := SpawnOffsets[DATEN.MapFacing].Y2 + Y;
                if not ANIM.HasActorSpawnConflict(Y2, X2, 77, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 77);
                if not ANIM.HasActorSpawnConflict(Y2, X2, 78, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 78);
                if not ANIM.HasActorSpawnConflict(Y2, X2, 79, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 79);
                if not ANIM.HasActorSpawnConflict(Y2, X2, 80, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 80);
              end;
            124, 123:
              if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
              begin
                X2 := PairOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].X + X;
                Y2 := PairOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].Y + Y;
                if not ANIM.HasActorSpawnConflict(Y, X, 65, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 65);
              end;
            31:
              if (DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0) and (Random(50) = 1) then
                if not ANIM.HasActorSpawnConflict(Y, X, 38, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 38);
            40..51:
              if Random(100) = 1 then
                case DUMMY.ReadBoundedStructureTileKind(X, Y) of
                  40:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 5 then
                    begin
                      MAP.InitialEffectTileTravelCount := 3;
                      if not ANIM.HasActorSpawnConflict(Y, X, 58, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 58);
                    end;
                  41:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 5 then
                    begin
                      MAP.InitialEffectTileTravelCount := 3;
                      if not ANIM.HasActorSpawnConflict(Y, X, 57, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 57);
                    end;
                  42:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 3 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, 58, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 58);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 11 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, 58, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 58);
                      end;
                    end;
                  43:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 9 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, 57, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 57);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 11 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, 57, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 57);
                      end;
                    end;
                  44:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 7 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, 56, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 56);
                    end;
                  45:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 7 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, 55, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 55);
                    end;
                  46:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 5 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, 56, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 56);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 17 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, 56, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 56);
                      end;
                    end;
                  47:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 15 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, 55, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 55);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 17 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, 55, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 55);
                      end;
                    end;
                  48:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 14 then
                    begin
                      MAP.InitialEffectTileTravelCount := 5;
                      if not ANIM.HasActorSpawnConflict(Y, X, 54, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 54);
                    end;
                  49:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 14 then
                    begin
                      MAP.InitialEffectTileTravelCount := 5;
                      if not ANIM.HasActorSpawnConflict(Y, X, 53, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 53);
                    end;
                  50:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 6 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, 54, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 54);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 34 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, 54, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 54);
                      end;
                    end;
                  51:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 30 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, 53, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 53);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 34 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, 53, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 53);
                      end;
                    end;
                end;
            88..107:
            begin
              if (Random(500) = 1) and DARSTELL.IsMapTileVisible(X, Y) then
                case Random(2) of
                  0:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(34);
                  1:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(16);
                end;
              case DUMMY.ReadBoundedStructureTileKind(X, Y) of
                104..107:
                  if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
                  begin
                    X2 := QuadOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].X + X;
                    Y2 := QuadOffsets.Directions[DATEN.MapFacing, DUMMY.ReadBoundedStructureTileKind(X, Y)].Y + Y;
                    if Random(10) = 1 then
                      if not ANIM.HasActorSpawnConflict(Y2, X2, 51, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, 51);
                  end;
              end;
            end;
          end;
      end;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00122c1f }
function MatchesActorEventSite(ActorIndex: Word): Boolean;
var StructureKind: Integer; BuildingOrigin: GFX.TMapPoint;
begin
  with MAP.PActorStates(MAP.Slots)^[ActorIndex] do
  begin
    StructureKind := DUMMY.ReadBoundedStructureTileKind(OriginTileX, OriginTileY);
    if (StructureKind >= 40) and (StructureKind <= 51) then
    begin
      GFX.NormalizeMapPoint(MAP.PLongIntValue(@OriginTileX)^, BuildingOrigin);
      if ((EventSites[StructureKind - 40].X + BuildingOrigin.X = OriginTileX) and
          (EventSites[StructureKind - 40].Y + BuildingOrigin.Y = OriginTileY)) or
         (EventSites[StructureKind - 40].AltX + BuildingOrigin.X = OriginTileX) or
         (EventSites[StructureKind - 40].AltY + BuildingOrigin.Y = OriginTileY) then
        MatchesActorEventSite := True
      else
        MatchesActorEventSite := False;
    end
    else
      MatchesActorEventSite := False;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00122ce5 }
procedure AdvanceActorEventState(ActorIndex: Word);
type
  TEventPoint = packed record case Byte of
    0: (X, Y: Integer); 1: (Value: LongInt); 2: (Raw: Pointer);
  end;
  TActorEventSlot = packed record
    Position: TEventPoint; PixelOffsetX, PixelOffsetY, State: Integer; SpriteIndex: Word;
    Pad: array[0..7] of Byte; UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    Motion: Word;
    { Used as an action frame index or an timing counter, depending on state. }
    KindSpecificValue: LongInt; TargetPosition: TEventPoint;
    OriginTileX, OriginTileY, ElevationPixels: Integer;
  end;
  TActorEventSlots = array[0..1600] of TActorEventSlot; PActorEventSlots = ^TActorEventSlots;
  TActorActionFrame = packed record OffsetX, OffsetY, Direction: Word; end;
  TActorActionFrameTable = array[0..15, 0..30] of TActorActionFrame; PActorActionFrameTable = ^TActorActionFrameTable;
  TActorStateGrid = array[0..250, 0..250] of Byte; PActorStateGrid = ^TActorStateGrid;
  TEventData = packed record
    Pad: array[0..31] of Byte;
    FrameRanges: array[0..15] of ANIM.TAnimationFrameRange;
    MotionDeltas: array[0..15] of ANIM.TAnimationDirectionDelta;
    SiteGap: array[0..215] of Byte;
    StateToMotion: array[0..24] of Byte; Alignment: Byte;
    DirectionToMotion: array[0..15] of Byte; Tail: array[0..93] of Byte;
  end;
  TEventFrameData = packed record
    Pad: array[0..495] of Byte;
    FacingSpriteOffsets: array[0..3, 0..7] of Integer;
    FacingMotionRows: array[0..3, 0..15] of Word;
    Tail: array[0..335] of Byte;
  end;
const
  ActorsSize18 = 1 div Ord(SizeOf(TActorEventSlots) = $FA28);
  ActionsSize18 = 1 div Ord(SizeOf(TActorActionFrameTable) = 2976);
  SpritesSize18 = 1 div Ord(SizeOf(ANIM.TAnimationSpriteMetricsTable) = $3AB2);
  GridSize18 = 1 div Ord(SizeOf(TActorStateGrid) = $F619);
  EventDataSize18 = 1 div Ord(SizeOf(TEventData) = 512);
  FrameDataSize18 = 1 div Ord(SizeOf(TEventFrameData) = 1024);
  HeightDataSize18 = 1 div Ord(SizeOf(DATEN.RenderOptionStorage) = 94);
var
  Reserved0, Direction, Reserved1, Reserved2: Integer;
  Deferred: Boolean;
  Motion: TEventData absolute UBERMENU.Data3600;
  Facing: TEventFrameData absolute SCHLUSS.Data3200;
  HalfSpriteWidth: Integer absolute MAP.ActorSpriteHalfWidth;
  HalfSpriteHeight: Integer absolute MAP.SpriteHalfHeightStorage;
begin
  Deferred := False;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    case PActorEventSlots(MAP.Slots)^[ActorIndex].Kind of
      7, 8, 9:
      begin
        Inc(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue);
        if (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> 27) and
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> 35) then
        begin
          case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
            25, 26, 0..24, 29, 30, 31, 32, 36..60, 34:
              if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue >
                Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].LastFrame then
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X := PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X +
                  Motion.MotionDeltas[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].X;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y := PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y +
                  Motion.MotionDeltas[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Y;
                PActorEventSlots(MAP.Slots)^[ActorIndex + 100].Position.X :=
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X;
                PActorEventSlots(MAP.Slots)^[ActorIndex + 100].Position.Y :=
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y;
              end;
            61: if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Motion.FrameRanges[0].LastFrame then
              Deferred := True;
            62: if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Motion.FrameRanges[4].LastFrame then
              Deferred := True;
            28:
              if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Motion.FrameRanges[9].LastFrame then
              begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := 27;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
            33:
              if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Motion.FrameRanges[12].LastFrame then
              begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := 35;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
          end;
          if (PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetX = 31) and
            (PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetY = 15) then
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              0..24:
              begin
                Inc(PActorEventSlots(MAP.Slots)^[ActorIndex].State);
                if PActorEventSlots(MAP.Slots)^[ActorIndex].State = 24 then
                begin
                  if MatchesActorEventSite(ActorIndex) then
                  begin
                    if PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] = 255 then
                    begin
                      PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 26;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                        Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                        Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end
                    else
                    begin
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
                        Motion.StateToMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State];
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                        Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                        Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end;
                  end
                  else
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Value :=
    OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                      ^[ActorIndex].Position.Value);
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                      Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
                    Motion.StateToMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State];
                  PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                    Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                  PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                    Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                end;
              end;
              36..60:
              begin
                Inc(PActorEventSlots(MAP.Slots)^[ActorIndex].State);
                if PActorEventSlots(MAP.Slots)^[ActorIndex].State = 60 then
                begin
                  if MatchesActorEventSite(ActorIndex) then
                  begin
                    if PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] = 255 then
                    begin
                      PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 32;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                        Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                        Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end
                    else
                    begin
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 36;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
                        Motion.StateToMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State - 36];
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                        Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                        Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end;
                  end
                  else
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Value :=
    OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                      ^[ActorIndex].Position.Value);
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                      Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
                    Motion.StateToMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State - 36];
                  PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                    Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                  PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                    Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                end;
              end;
              25, 30, 31:
              begin
                Direction := 0;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X >
    PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.X then Direction := Direction + 1;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X <
    PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.X then Direction := Direction + 2;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y >
    PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Y then Direction := Direction + 4;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y <
    PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Y then Direction := Direction + 8;
                if Motion.DirectionToMotion[Direction] = 255 then
                  case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
                    25:
                    begin
                      if MatchesActorEventSite(ActorIndex) then
                      begin
                        if PActorStateGrid(MAP.PrimaryActorTileStateMap)^[
                          PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                          PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] = 255 then
                        begin
                          PActorStateGrid(MAP.PrimaryActorTileStateMap)^[
                            PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                            PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 26;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                            Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + 107 +
                            Facing.FacingSpriteOffsets[DATEN.MapFacing,
                            PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                              Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                        end
                        else
                        begin
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                            Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + 107 +
                            Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                        end;
                      end
                      else
                      begin
                        PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Value :=
                          OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value);
                        PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                          shl 3) + 107 +
                          Facing.FacingSpriteOffsets[DATEN.MapFacing,
                          PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                      end;
                    end;
                    30: ANIM.RemoveActorSlot(ActorIndex);
                    31:
                    begin
                      if MatchesActorEventSite(ActorIndex) then
                      begin
                        if PActorStateGrid(MAP.PrimaryActorTileStateMap)^[
                          PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                          PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] = 255 then
                        begin
                          PActorStateGrid(MAP.PrimaryActorTileStateMap)^[
                            PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                            PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 32;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                            Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + 107 +
                            Facing.FacingSpriteOffsets[DATEN.MapFacing,
                            PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                              Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                        end
                        else
                        begin
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 36;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                            Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + 107 +
                            Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                        end;
                      end
                      else
                      begin
                        PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Value :=
                          OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value);
                        PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                          shl 3) + 107 +
                          Facing.FacingSpriteOffsets[DATEN.MapFacing,
                          PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                      end;
                    end;
                  end
                else
                  if (PActorEventSlots(MAP.Slots)^[ActorIndex].State < 0) or
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State > 24) then
                    if (PActorEventSlots(MAP.Slots)^[ActorIndex].State < 36) or
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State > 60) then
                    begin
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := Motion.DirectionToMotion[Direction];
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                        Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                        Facing.FacingSpriteOffsets[DATEN.MapFacing, PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end;
              end;
              26, 32:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 3 >
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)] then
                  PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 3
                else
                begin
                  if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(
                    MAP.Slots)^[ActorIndex].Position.X)^) <> 0
                    then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(18);
                  PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                  PActorEventSlots(MAP.Slots)^[ActorIndex + 100].SkipOcclusionAndTileCleanup := 0;
                  PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y))
                    - 1) * 9 + DATEN.TerrainSlopeHeights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(
                      MAP.Slots)^[ActorIndex].Position.X,
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)];
                end;
              29, 34:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 3 <=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)] then
                begin
                  if (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) >= 40) and
                    (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) <= 51) then
                  begin
                    if (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(
                        MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) -
                      40].PrimaryAscentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(
                        MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) -
                      40].AlternateAscentVariant)) then
                    begin
                      PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] := 255;
                      PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y] := 255;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
                      PActorEventSlots(MAP.Slots)^[ActorIndex + 100].SkipOcclusionAndTileCleanup := 1;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
                        PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels + 3;
                      if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(
                        MAP.Slots)^[ActorIndex].Position.X)^)
                        <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(24);
                    end;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value, 25);
                    ANIM.RemoveActorSlot(ActorIndex);
                    Deferred := True;
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels + 3;
                  if PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels >= 220 then
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels := 220;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                      Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end;
              61: ;
              62: ;
              28: begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := 27;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
              33: begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := 35;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
            end
          else
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              26, 32:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 3 >
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)] then
                  PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 3
                else
                  if (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) >= 40) and
                    (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) <= 51) then
                  begin
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(
                      MAP.Slots)^[ActorIndex].Position.X)^) <>
                      0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(18);
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex + 100].SkipOcclusionAndTileCleanup := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)) - 1) * 9 +
                      DATEN.TerrainSlopeHeights.Values[
                        DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)];
                    if (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(
                        MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) -
                      40].PrimaryDescentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(
                        MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) -
                      40].AlternateDescentVariant)) then
                      case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
                        26:
                          if SOUND.HasSabotageKindAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value, 5) then
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 61;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + 107 +
                              Facing.FacingSpriteOffsets[DATEN.MapFacing,
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end
                          else
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 28;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 9;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + 107 +
                              Facing.FacingSpriteOffsets[DATEN.MapFacing,
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end;
                        32:
                          if SOUND.HasSabotageKindAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value, 5) then
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 62;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + 107 +
                              Facing.FacingSpriteOffsets[DATEN.MapFacing,
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end
                          else
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 33;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 12;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + 107 +
                              Facing.FacingSpriteOffsets[DATEN.MapFacing,
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end;
                      end;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value, 25);
                    Deferred := True;
                    ANIM.RemoveActorSlot(ActorIndex);
                  end;
              61: ;
              62: ;
              28:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 9;
                PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                  Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
              33:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 12;
                PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                  Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
              29, 34:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 3 <=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)) - 1) * 9 +
                    DATEN.TerrainSlopeHeights.Values[
                      DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y)] then
                begin
                  if (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) =
                    Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(
                      MAP.Slots)^[ActorIndex].Position.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) -
                    40].PrimaryAscentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) =
                    Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(
                      MAP.Slots)^[ActorIndex].Position.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y) -
                    40].AlternateAscentVariant)) then
                  begin
                    PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y] := 255;
                    PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileY] := 255;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
                    PActorEventSlots(MAP.Slots)^[ActorIndex + 100].SkipOcclusionAndTileCleanup := 1;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels + 3;
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(
                      MAP.Slots)^[ActorIndex].Position.X)^) <>
                      0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(24);
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels :=
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels + 3;
                  if PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels >= 220 then
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels := 220;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                      Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end;
            end;
        end
        else
          if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > 100 then
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              27:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].State := 29;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 10;
                PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                  Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Value :=
                  OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].Position.Value);
                PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                  Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
              35:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].State := 34;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 13;
                PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
                  Motion.FrameRanges[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].InitialFrame;
                PActorEventSlots(MAP.Slots)^[ActorIndex].TargetPosition.Value :=
                  OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].Position.Value);
                PActorEventSlots(MAP.Slots)^[ActorIndex].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 107 +
                  Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
            end;
        if (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> 27) and
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> 35) and (not Deferred) then
        begin
          HalfSpriteWidth :=
            ANIM.PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[PActorEventSlots(
              MAP.Slots)^[ActorIndex].SpriteIndex].Width div 2;
          HalfSpriteHeight :=
            ANIM.PAnimationSpriteMetricsTable(MAP.ActorSpriteMetricsTablePtr)^[PActorEventSlots(
              MAP.Slots)^[ActorIndex].SpriteIndex].Height div 2;
          PActorEventSlots(MAP.Slots)^[ActorIndex].PixelOffsetX :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Facing.FacingMotionRows[DATEN.MapFacing,
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetX) - HalfSpriteWidth;
          PActorEventSlots(MAP.Slots)^[ActorIndex].PixelOffsetY :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Facing.FacingMotionRows[DATEN.MapFacing,
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetY) -
              PActorEventSlots(MAP.Slots)^[ActorIndex].ElevationPixels - 5 +
            (Integer(ANIM.GetViewCornerHeightOrZero(PActorEventSlots(
              MAP.Slots)^[ActorIndex].Position.X, PActorEventSlots(MAP.Slots)
              ^[ActorIndex].Position.Y)) - 1) * 9 +
            DATEN.TerrainSlopeHeights.Values[ANIM.GetRotatedTileVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X,
    PActorEventSlots(MAP.Slots)
              ^[ActorIndex].Position.Y)] - HalfSpriteHeight;
          PActorEventSlots(MAP.Slots)^[ActorIndex + 100].SpriteIndex :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + 131 +
            Facing.FacingSpriteOffsets[DATEN.MapFacing,
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
          PActorEventSlots(MAP.Slots)^[ActorIndex + 100].PixelOffsetX :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Facing.FacingMotionRows[DATEN.MapFacing,
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetX) - HalfSpriteWidth;
          PActorEventSlots(MAP.Slots)^[ActorIndex + 100].PixelOffsetY :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Facing.FacingMotionRows[DATEN.MapFacing,
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetY) - HalfSpriteHeight;
        end
        else
          if Deferred then
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              61:
              begin
                SOUND.ShortenKind5SabotageCountdown(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value);
                PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
    PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].OriginTileY] := 255;
                Dec(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.X);
                ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value, 25);
                WORLDOBJ.DemolishTileOrBuilding(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Raw, 0);
                ANIM.RemoveActorSlot(ActorIndex);
              end;
              62:
              begin
                SOUND.ShortenKind5SabotageCountdown(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value);
                PActorStateGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].OriginTileX,
    PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].OriginTileY] := 255;
                Dec(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Y);
                ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Value, 25);
                WORLDOBJ.DemolishTileOrBuilding(PActorEventSlots(MAP.Slots)^[ActorIndex].Position.Raw, 0);
                ANIM.RemoveActorSlot(ActorIndex);
              end;
            end;
      end;
    end;
end;

{ ADDRESS: MAIN 0x00125293 }
procedure AdvanceEventActors;
type
  TEventActorSlot = MAP.TActorRuntimeStateView;
  TEventActorSlots = array[0..1600] of TEventActorSlot; PEventActorSlots = ^TEventActorSlots;
  TActorPathStep = packed record OffsetX, OffsetY, Direction, StepAction: Byte; end;
  TTerrainTransition = packed record
    NextPathPositiveX, NextPathNegativeX, NextPathNegativeY, NextPathPositiveY: Byte;
  end;
  TActorPaths = array[0..39, 0..46] of TActorPathStep; PActorPaths = ^TActorPaths;
  TTerrainTransitions = array[0..100] of TTerrainTransition; PTerrainTransitions = ^TTerrainTransitions;
  TSoundReplayCountdownView = packed record TicksRemaining: array[1..42] of Integer; end;
const
  FirstUpdatedActorSlot = 36;
  LastActorSlotIndex = 1600;
  SoundEffectCount = 42;
  SoundCountdownViewSize = 1 div Ord(SizeOf(TSoundReplayCountdownView) = 84);
  EventActorSlotsSize = 1 div Ord(SizeOf(TEventActorSlots) = $FA28);
  ActorPathsSize = 1 div Ord(SizeOf(TActorPaths) = $1D60);
  TerrainTransitionsSize = 1 div Ord(SizeOf(TTerrainTransitions) = 404);
var
  Index, Kind, Reserved0, Reserved1, Reserved2: Integer;
  SoundReplayCountdowns: TSoundReplayCountdownView absolute MAP.SoundReplayCountdownAnchor;
  TransitionPtr: Pointer absolute MAP.TransitionRowsStorage;
begin
  for Index := 1 to SoundEffectCount do
    if SoundReplayCountdowns.TicksRemaining[Index] > 0 then Dec(SoundReplayCountdowns.TicksRemaining[Index]);
  for Index := FirstUpdatedActorSlot to LastActorSlotIndex do
  begin
    OBJEKT.AdvanceActorSlotState(Index);
    AdvanceActorEventState(Index);
    if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
      case PEventActorSlots(MAP.Slots)^[Index].Kind of
        17, 18, 19, 20, 21, 22:
        begin
          Inc(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue);
          Kind := DUMMY.ReadBoundedTerrainBaseKind(PEventActorSlots(MAP.Slots)^[Index].TileX,
            PEventActorSlots(MAP.Slots)^[Index].TileY) - 10;
          case PActorPaths(MAP.ActorFrameTable)^[PEventActorSlots(MAP.Slots)^[Index].KindSpecificState,
            Word(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue)].StepAction of
            0: ANIM.UpdateKind17To22SpriteOffsets(Index);
            1:
            begin
              case PEventActorSlots(MAP.Slots)^[Index].KindSpecificState of
                0:
                  if not ANIM.MatchesActorStepTerrain(0, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 24;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                1:
                  if not ANIM.MatchesActorStepTerrain(1, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 25;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                2:
                  if not ANIM.MatchesActorStepTerrain(2, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 26;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                3:
                  if not ANIM.MatchesActorStepTerrain(3, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 27;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                12:
                  if not ANIM.MatchesActorStepTerrain(0, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 28;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                13:
                  if not ANIM.MatchesActorStepTerrain(1, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 29;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                14:
                  if not ANIM.MatchesActorStepTerrain(2, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 30;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                15:
                  if not ANIM.MatchesActorStepTerrain(3, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 31;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                16:
                  if not ANIM.MatchesActorStepTerrain(0, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 32;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                17:
                  if not ANIM.MatchesActorStepTerrain(1, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 33;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                18:
                  if not ANIM.MatchesActorStepTerrain(3, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 34;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                19:
                  if not ANIM.MatchesActorStepTerrain(2, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 35;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                20:
                  if not ANIM.MatchesActorStepTerrain(3, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 36;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                21:
                  if not ANIM.MatchesActorStepTerrain(2, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 37;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                22:
                  if not ANIM.MatchesActorStepTerrain(0, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 38;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
                23:
                  if not ANIM.MatchesActorStepTerrain(1, Index) then
                  begin
                    ANIM.ClearActorTileLayers(Index);
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 39;
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  end;
              end;
              case PEventActorSlots(MAP.Slots)^[Index].KindSpecificState of
                0, 9, 10, 12, 16, 22:
                  if not ANIM.IsNextActorStepBlocked(0, Index) then
                    ANIM.ReserveNextActorTileState(Index, 0)
                  else if PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue <> 0 then
                  begin
                    Dec(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue);
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^) <> 0
                      then
                      ANIM.PlayActorSoundWithRemovalChance(Index);
                  end;
                1, 5, 6, 13, 17, 23:
                  if not ANIM.IsNextActorStepBlocked(1, Index) then
                    ANIM.ReserveNextActorTileState(Index, 1)
                  else if PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue <> 0 then
                  begin
                    Dec(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue);
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^) <> 0
                      then
                      ANIM.PlayActorSoundWithRemovalChance(Index);
                  end;
                2, 4, 11, 14, 19, 21:
                  if not ANIM.IsNextActorStepBlocked(2, Index) then
                    ANIM.ReserveNextActorTileState(Index, 2)
                  else if PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue <> 0 then
                  begin
                    Dec(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue);
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^) <> 0
                      then
                      ANIM.PlayActorSoundWithRemovalChance(Index);
                  end;
                3, 7, 8, 15, 18, 20:
                  if not ANIM.IsNextActorStepBlocked(3, Index) then
                    ANIM.ReserveNextActorTileState(Index, 3)
                  else if PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue <> 0 then
                  begin
                    Dec(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue);
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^) <> 0
                      then
                      ANIM.PlayActorSoundWithRemovalChance(Index);
                  end;
              end;
            end;
            2:
            begin
              if (Kind = 2) or (Kind = 3) or (Kind = 6) or
                 (Kind = 17) or (Kind = 18) or (Kind = 21) then
                if not ANIM.IsNextActorStepBlocked(3, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 7, 0);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            3:
            begin
              if (Kind = 2) or (Kind = 5) or (Kind = 6) or
                 (Kind = 17) or (Kind = 20) or (Kind = 21) then
                if (not ANIM.MatchesActorStepTerrain(0, Index)) or not ANIM.IsNextActorStepBlocked(2, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 4, 0);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            4:
            begin
              if (Kind = 4) or (Kind = 5) or (Kind = 6) or
                 (Kind = 19) or (Kind = 20) or (Kind = 21) then
                if not ANIM.IsNextActorStepBlocked(2, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 11, 1);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            5:
            begin
              if (Kind = 3) or (Kind = 4) or (Kind = 6) or
                 (Kind = 18) or (Kind = 19) or (Kind = 21) then
                if (not ANIM.MatchesActorStepTerrain(1, Index)) or not ANIM.IsNextActorStepBlocked(3, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 8, 1);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            6:
            begin
              if (Kind = 4) or (Kind = 3) or (Kind = 6) or
                 (Kind = 19) or (Kind = 18) or (Kind = 21) then
                if not ANIM.IsNextActorStepBlocked(0, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 9, 2);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            7:
            begin
              if (Kind = 3) or (Kind = 2) or (Kind = 6) or
                 (Kind = 18) or (Kind = 17) or (Kind = 21) then
                if (not ANIM.MatchesActorStepTerrain(2, Index)) or not ANIM.IsNextActorStepBlocked(1, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 6, 2);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            8:
            begin
              if (Kind = 2) or (Kind = 5) or (Kind = 6) or
                 (Kind = 17) or (Kind = 20) or (Kind = 21) then
                if not ANIM.IsNextActorStepBlocked(1, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 5, 3);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            9:
            begin
              if (Kind = 4) or (Kind = 5) or (Kind = 6) or
                 (Kind = 19) or (Kind = 20) or (Kind = 21) then
                if (not ANIM.MatchesActorStepTerrain(3, Index)) or not ANIM.IsNextActorStepBlocked(0, Index) then
                  ANIM.UpdateActorMotionForTerrain(Index, 10, 3);
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
            10: ANIM.UpdateKind17To22SpriteOffsets(Index);
            11: ANIM.UpdateKind17To22SpriteOffsets(Index);
            12: ANIM.UpdateKind17To22SpriteOffsets(Index);
            13: ANIM.UpdateKind17To22SpriteOffsets(Index);
            255:
            begin
              case PActorPaths(MAP.ActorFrameTable)^[PEventActorSlots(MAP.Slots)^[Index].KindSpecificState,
                Word(PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue)].Direction of
                0:
                begin
                  if ANIM.MatchesActorStepTerrain(0, Index) = True then
                  begin
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState :=
                      PTerrainTransitions(TransitionPtr)^[(DUMMY.ReadBoundedTerrainBaseKind(
                        PEventActorSlots(MAP.Slots)^[Index].TileX + 1,
                          PEventActorSlots(MAP.Slots)^[Index].TileY) - 10)].NextPathPositiveX;
                    PEventActorSlots(MAP.Slots)^[Index].TileX := PEventActorSlots(MAP.Slots)^[Index].TileX + 1;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, 25);
                    ANIM.RemoveActorSlot(Index);
                  end;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                end;
                1:
                begin
                  if ANIM.MatchesActorStepTerrain(1, Index) = True then
                  begin
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState :=
                      PTerrainTransitions(TransitionPtr)^[(DUMMY.ReadBoundedTerrainBaseKind(
                        PEventActorSlots(MAP.Slots)^[Index].TileX - 1,
                          PEventActorSlots(MAP.Slots)^[Index].TileY) - 10)].NextPathNegativeX;
                    PEventActorSlots(MAP.Slots)^[Index].TileX := PEventActorSlots(MAP.Slots)^[Index].TileX - 1;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, 25);
                    ANIM.RemoveActorSlot(Index);
                  end;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                end;
                2:
                begin
                  if ANIM.MatchesActorStepTerrain(2, Index) = True then
                  begin
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState :=
                      PTerrainTransitions(TransitionPtr)^[(DUMMY.ReadBoundedTerrainBaseKind(
                        PEventActorSlots(MAP.Slots)^[Index].TileX,
                          PEventActorSlots(MAP.Slots)^[Index].TileY - 1) - 10)].NextPathNegativeY;
                    PEventActorSlots(MAP.Slots)^[Index].TileY := PEventActorSlots(MAP.Slots)^[Index].TileY - 1;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, 25);
                    ANIM.RemoveActorSlot(Index);
                  end;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                end;
                3:
                begin
                  if ANIM.MatchesActorStepTerrain(3, Index) = True then
                  begin
                    PEventActorSlots(MAP.Slots)^[Index].KindSpecificState :=
                      PTerrainTransitions(TransitionPtr)^[(DUMMY.ReadBoundedTerrainBaseKind(
                        PEventActorSlots(MAP.Slots)^[Index].TileX,
                          PEventActorSlots(MAP.Slots)^[Index].TileY + 1) - 10)].NextPathPositiveY;
                    PEventActorSlots(MAP.Slots)^[Index].TileY := PEventActorSlots(MAP.Slots)^[Index].TileY + 1;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, 25);
                    ANIM.RemoveActorSlot(Index);
                  end;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 0;
                end;
                4:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 1;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                5:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 0;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                6:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 3;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                7:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 2;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 14;
                end;
                8:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 13;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                9:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 12;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                10:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 15;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                11:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 14;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                12:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 17;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 14;
                end;
                13:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 16;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 14;
                end;
                14:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 19;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 14;
                end;
                15:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 18;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                16:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 21;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                17:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 20;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                18:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 23;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
                19:
                begin
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificState := 22;
                  PEventActorSlots(MAP.Slots)^[Index].KindSpecificValue := 15;
                end;
              end;
              ANIM.UpdateKind17To22SpriteOffsets(Index);
            end;
          end;
        end;
      end;
  end;
end;
end.
