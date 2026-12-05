unit EREIGN;
{ Reconstructed Pascal unit for German code segment 18 (24990 bytes).
  Role: event actors and construction previews.
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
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
  TConstructionRateView = packed record Pad: LongInt; Amount: LongInt; end;
  TTileKindSet = set of Byte;
  TExistingKindsView = packed record Pad: array[0..13] of Byte; Kinds: TTileKindSet; Tail: array[0..17] of Byte; end;
  TRestrictedTerrainKindsView = packed record Pad: array[0..109] of Byte; Kinds: TTileKindSet; end;
  TSabotageActionView = packed record
    Pad: array[0..$221] of Byte; Cost: LongInt; Allowed: array[0..5] of Word;
  end;
  TSabotageActions = array[0..8] of TSabotageActionView; PSabotageActions = ^TSabotageActions;
  TFootprintDimensions = packed record Pad: array[0..5] of Byte; Width, Height: Word; Tail: array[0..5] of Byte; end;
  TFootprintTable = array[0..126] of TFootprintDimensions; PFootprintTable = ^TFootprintTable;
  TBuildingKindView = packed record Pad: array[0..9] of Byte; Kind: Word; Tail: array[0..7] of Byte; end;
  TBuildingKinds = array[0..126] of TBuildingKindView; PBuildingKinds = ^TBuildingKinds;
const
  PreviewActorSlotsSize = 1 div Ord(SizeOf(TPreviewActorSlots) = $FA28);
  SabotageActionsSize = 1 div Ord(SizeOf(TSabotageActions) = $13C2);
  FootprintTableSize = 1 div Ord(SizeOf(TFootprintTable) = $7F0);
  BuildingKindsSize = 1 div Ord(SizeOf(TBuildingKinds) = $9EC);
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
  Money: TConstructionRateView absolute MAP.DemolitionAndLineCostStorage;
  Existing: TExistingKindsView absolute DATEN.ClassSlotsAndTerrainKindStorage;
  Restricted: TRestrictedTerrainKindsView absolute DATEN.PadData1200_018A;
begin
  if (MAP.ActiveMapToolMode = $10) and (MAP.DragPreviewActiveFlag = 1) then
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
            if (DUMMY.ReadBoundedStructureTileKind(I, StartY) = $FF) or (DUMMY.ReadBoundedStructureTileKind(I, StartY) =
  $C) then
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
            if (DUMMY.ReadBoundedStructureTileKind(I, StartY) = $FF) or (DUMMY.ReadBoundedStructureTileKind(I, StartY) =
  $C) then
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
            if (DUMMY.ReadBoundedStructureTileKind(StartX, J) = $FF) or (DUMMY.ReadBoundedStructureTileKind(StartX, J) =
  $C) then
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
            if (DUMMY.ReadBoundedStructureTileKind(StartX, J) = $FF) or (DUMMY.ReadBoundedStructureTileKind(StartX, J) =
  $C) then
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
    if (MAP.ActiveMapToolMode = 8) or (MAP.ActiveMapToolMode = $15) then
      if (DUMMY.ReadBoundedStructureTileKind(MAP.HoveredTileX, MAP.HoveredTileY) < $FF) and
         (DUMMY.ReadBoundedStructureTileKind(MAP.HoveredTileX, MAP.HoveredTileY) <> $C) then
      begin
        GFX.NormalizeMapPoint(MAP.PLongIntValue(@MAP.HoveredTileX)^, PMapPointStorage(@Origin)^);
        PreviewKind := DUMMY.ReadBoundedStructureTileKind(Origin.X, Origin.Y);
      end;
    Preview.Count := 0;
    Invalid := False;
    if (MAP.ActiveMapToolMode <> 8) and (MAP.ActiveMapToolMode <> $10) and (MAP.ActiveMapToolMode <> $15) then
    begin
      PreviewKind := SelectedKind;
      if GFX.ValidateTilePlacement(Origin.X, Origin.Y, Byte(PreviewKind), 1, Value) = 0 then
        Invalid := False
      else
        Invalid := True;
    end
    else if MAP.ActiveMapToolMode = $10 then
    begin
      PreviewKind := 0;
      if GFX.IsValidPackedMapPoint(MAP.PLongIntValue(@Origin.X)^) then
      begin
        if (UBERMENU.CanPlaceConstructionCrossingTile(Origin.X, Origin.Y) or
  UBERMENU.CanPlaceConstructionGroundTile(Origin.X, Origin.Y)) and
           not (WORLDOBJ.GetActorBalance(1) < Money.Amount) then
        begin
          if (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] >= $37) and
             (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] <= $5E) then
            Invalid := not (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] in Restricted.Kinds)
          else
            Invalid := False;
        end
        else Invalid := True;
      end
      else Invalid := True;
    end
    else if MAP.ActiveMapToolMode = $15 then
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
             MAP.AuctionDecisions.SelectedSabotageItem].Allowed[K] then
                  begin
                    K := 5;
                    Invalid := False;
                  end;
                  Inc(K);
                end;
              end;
            3:
              if (MAP.TerrainSlopeKindMap^[Origin.X, Origin.Y] = $10) and
                 (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] = 2) then Invalid := False;
            1:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            2:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            4:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            5:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) and
                 (PBuildingKinds(MAP.BuildingAttributesPtr)^[MAP.StructureTileKindMap^[Origin.X, Origin.Y]].Kind = 9) then
                   Invalid := False;
            6:
              if MAP.StructureTileKindMap^[Origin.X, Origin.Y] = $1F then Invalid := False;
            7:
              if not (MAP.StructureTileKindMap^[Origin.X, Origin.Y] in Existing.Kinds) then Invalid := False;
            8:
              if (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] >= $A) and
                 (MAP.TerrainBaseKindMap^[Origin.X, Origin.Y] <= $3A) then Invalid := False;
          end;
        end;
    end;
  CheckFootprint:
    for I := 0 to PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Width - 1 do
      for J := 0 to PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Height - 1 do
      begin
        N := J + 1 + Integer(PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Height * Word(I));
        case MAP.ActiveMapToolMode of
          8, $15:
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
                PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := $17C + ANIM.GetRotatedTileVariant(Origin.X + I,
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
              I := PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Width - 1;
              J := PFootprintTable(MAP.TileRenderDefinitionsPtr)^[PreviewKind].Height - 1;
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
            PPreviewActorSlots(MAP.Slots)^[N].SpriteIndex := $17C + ANIM.GetRotatedTileVariant(Origin.X + I, Origin.Y + J);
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
    PAB: array[0..1] of Byte;
    SpriteIndex: Word;
    OpaqueBeforeFlags: array[0..7] of Byte;
    UnknownFlag14, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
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
      PMapToolPreviewSlots(Slots)^[0].PixelOffsetX := $19;
      PMapToolPreviewSlots(Slots)^[0].PixelOffsetY := 6;
      PMapToolPreviewSlots(Slots)^[0].UnknownFlag14 := 1;
      PMapToolPreviewSlots(Slots)^[0].SkipOcclusionAndTileCleanup := 1;
      Inc(ToolPreviewState.AnimationFrame);
      if ToolPreviewState.AnimationFrame > 7 then
        ToolPreviewState.AnimationFrame := 0;
      case ActiveMapToolMode of
        6:
        begin
          PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + $10;
          PMapToolPreviewSlots(Slots)^[0].Kind := $0E;
        end;
        7:
        begin
          PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 8;
          PMapToolPreviewSlots(Slots)^[0].Kind := $0F;
        end;
      end;
      ProjectedTileColumn := (PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) -
        (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY)) + $3E8) div 2 - $1F4;
      ProjectedTileRow := PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) +
        (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY));
      ToolPreviewState.TileX := PMapToolPreviewSlots(Slots)^[0].TileX;
      ToolPreviewState.TileY := PMapToolPreviewSlots(Slots)^[0].TileY;
      PMapToolPreviewSlots(Slots)^[0].Visible := 1;
      SaveActorBackgroundForDrawing(0);
    end;
    8..$15:
    begin
      ReadCursorMapCell(HoveredTileX);
      PMapToolPreviewSlots(Slots)^[0].Kind := 0;
      ToolPreviewState.ActorCount := 0;
      UpdateConstructionPreview;
      if ActiveMapToolMode = 8 then
      begin
        PMapToolPreviewSlots(Slots)^[0].Kind := $0D;
        PMapToolPreviewSlots(Slots)^[0].TileX := HoveredTileX;
        PMapToolPreviewSlots(Slots)^[0].TileY := HoveredTileY;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetX := $10;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetY := 0;
        PMapToolPreviewSlots(Slots)^[0].UnknownFlag14 := 1;
        PMapToolPreviewSlots(Slots)^[0].SkipOcclusionAndTileCleanup := 1;
        Inc(ToolPreviewState.AnimationFrame);
        if ToolPreviewState.AnimationFrame > 7 then
          ToolPreviewState.AnimationFrame := 0;
        PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + $3C;
        ProjectedTileColumn := (PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) -
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY)) + $3E8) div 2 - $1F4;
        ProjectedTileRow := PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) +
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PMapToolPreviewSlots(Slots)^[0].TileX;
        ToolPreviewState.TileY := PMapToolPreviewSlots(Slots)^[0].TileY;
        PMapToolPreviewSlots(Slots)^[0].Visible := 1;
        SaveActorBackgroundForDrawing(0);
      end;
      if ActiveMapToolMode = $15 then
      begin
        PMapToolPreviewSlots(Slots)^[0].Kind := $10;
        PMapToolPreviewSlots(Slots)^[0].TileX := HoveredTileX;
        PMapToolPreviewSlots(Slots)^[0].TileY := HoveredTileY;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetX := $16;
        PMapToolPreviewSlots(Slots)^[0].PixelOffsetY := 0;
        PMapToolPreviewSlots(Slots)^[0].UnknownFlag14 := 1;
        PMapToolPreviewSlots(Slots)^[0].SkipOcclusionAndTileCleanup := 1;
        Inc(ToolPreviewState.AnimationFrame);
        if ToolPreviewState.AnimationFrame > 7 then
          ToolPreviewState.AnimationFrame := 0;
        PMapToolPreviewSlots(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + $44;
        ProjectedTileColumn := (PMapToolPreviewSlots(Slots)^[0].TileX - Integer(ViewportOriginX) -
          (PMapToolPreviewSlots(Slots)^[0].TileY - Integer(ViewportOriginY)) - $3E8) div 2 - $1F4;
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
    X, Y: Integer;
    Unknown04: array[0..5] of Byte;
    SpriteIndex: Integer;
    Unknown0C: array[0..9] of Byte;
    Unknown16: Byte;
    Unknown17: array[0..16] of Byte;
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
        6: PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + $10;
        7: PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + 8;
      end;
      ProjectedTileColumn := (PPreviewActorViews(Slots)^[0].X - Integer(ViewportOriginX) -
        (PPreviewActorViews(Slots)^[0].Y - Integer(ViewportOriginY)) + $3E8) div 2 - $1F4;
      ProjectedTileRow := PPreviewActorViews(Slots)^[0].X - Integer(ViewportOriginX) +
        (PPreviewActorViews(Slots)^[0].Y - Integer(ViewportOriginY));
      ToolPreviewState.TileX := PPreviewActorViews(Slots)^[0].X;
      ToolPreviewState.TileY := PPreviewActorViews(Slots)^[0].Y;
      PPreviewActorViews(Slots)^[0].Unknown16 := 1;
      DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 1);
    end;
    8..$15:
    begin
      if ToolPreviewState.ActorCount = 0 then
        goto AfterLoop;
      for ActorIndex := 1 to ToolPreviewState.ActorCount + 1 - 1 do
      begin
        ProjectedTileColumn := (PPreviewActorViews(Slots)^[ActorIndex].X - Integer(ViewportOriginX) -
          (PPreviewActorViews(Slots)^[ActorIndex].Y - Integer(ViewportOriginY)) + $3E8) div 2 - $1F4;
        ProjectedTileRow := PPreviewActorViews(Slots)^[ActorIndex].X - Integer(ViewportOriginX) +
          (PPreviewActorViews(Slots)^[ActorIndex].Y - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PPreviewActorViews(Slots)^[ActorIndex].X;
        ToolPreviewState.TileY := PPreviewActorViews(Slots)^[ActorIndex].Y;
        PPreviewActorViews(Slots)^[ActorIndex].Unknown16 := 1;
        DrawSceneSprite(ActorIndex, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 7, 4, 0);
      end;
    AfterLoop:
      if ActiveMapToolMode = 8 then
      begin
        PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + $3C;
        ProjectedTileColumn := (PPreviewActorViews(Slots)^[0].X - Integer(ViewportOriginX) -
          (PPreviewActorViews(Slots)^[0].Y - Integer(ViewportOriginY)) + $3E8) div 2 - $1F4;
        ProjectedTileRow := PPreviewActorViews(Slots)^[0].X - Integer(ViewportOriginX) +
          (PPreviewActorViews(Slots)^[0].Y - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PPreviewActorViews(Slots)^[0].X;
        ToolPreviewState.TileY := PPreviewActorViews(Slots)^[0].Y;
        PPreviewActorViews(Slots)^[0].Unknown16 := 1;
        DrawSceneSprite(0, ToolPreviewState.TileX, ToolPreviewState.TileY, 0, 5, 2, 0);
      end;
      if ActiveMapToolMode = $15 then
      begin
        PPreviewActorViews(Slots)^[0].SpriteIndex := ToolPreviewState.AnimationFrame + $44;
        ProjectedTileColumn := (PPreviewActorViews(Slots)^[0].X - Integer(ViewportOriginX) -
          (PPreviewActorViews(Slots)^[0].Y - Integer(ViewportOriginY)) + $3E8) div 2 - $1F4;
        ProjectedTileRow := PPreviewActorViews(Slots)^[0].X - Integer(ViewportOriginX) +
          (PPreviewActorViews(Slots)^[0].Y - Integer(ViewportOriginY));
        ToolPreviewState.TileX := PPreviewActorViews(Slots)^[0].X;
        ToolPreviewState.TileY := PPreviewActorViews(Slots)^[0].Y;
        PPreviewActorViews(Slots)^[0].Unknown16 := 1;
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
    $7:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $4, 0) then
        ANIM.SpawnActorAtPosition(P, $4);
    $3A:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $42, 0) then
        ANIM.SpawnActorAtPosition(P, $42);
    $6:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $43, 0) then
        ANIM.SpawnActorAtPosition(P, $43);
    $49:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if Random(2) = 1 then
        begin
          if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $44, 0) then
            ANIM.SpawnActorAtPosition(P, $44);
        end
        else
        begin
          if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $45, 0) then
            ANIM.SpawnActorAtPosition(P, $45);
        end;
      end;
    $57:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $30, 0) then
        ANIM.SpawnActorAtPosition(P, $30);
    $4E:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $31, 0) then
          ANIM.SpawnActorAtPosition(P, $31);
      end;
    $50:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $32, 0) then
          ANIM.SpawnActorAtPosition(P, $32);
      end;
    $46:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $34, 0) then
          ANIM.SpawnActorAtPosition(P, $34);
      end;
    $41:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        case Random(6) of
          0:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $47, 0) then
              ANIM.SpawnActorAtPosition(P, $47);
          1:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $48, 0) then
              ANIM.SpawnActorAtPosition(P, $48);
          2:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $49, 0) then
              ANIM.SpawnActorAtPosition(P, $49);
          3:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $4A, 0) then
              ANIM.SpawnActorAtPosition(P, $4A);
          4:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $4B, 0) then
              ANIM.SpawnActorAtPosition(P, $4B);
          5:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $4C, 0) then
              ANIM.SpawnActorAtPosition(P, $4C);
        end;
      end;
    $4A:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $3B, 0) then
          ANIM.SpawnActorAtPosition(P, $3B);
      end;
    $37:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $3C, 0) then
          ANIM.SpawnActorAtPosition(P, $3C);
      end;
    $26:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $3D, 0) then
          ANIM.SpawnActorAtPosition(P, $3D);
      end;
    $38:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X3 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y3 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $3E, 0) then
          ANIM.SpawnActorAtPosition(P, $3E);
      end;
    $27:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $40, 0) then
          ANIM.SpawnActorAtPosition(P, $40);
      end;
    $40:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $3F, 0) then
          ANIM.SpawnActorAtPosition(P, $3F);
      end;
    $20:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $1A, 0) then
          ANIM.SpawnActorAtPosition(P, $1A);
      end;
    $21:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $1B, 0) then
          ANIM.SpawnActorAtPosition(P, $1B);
      end;
    $14:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $27, 0) then
        ANIM.SpawnActorAtPosition(P, $27);
    $17:
      if DUMMY.ReadBoundedActorTileState(0, TEventCoordPair(P).Y, TEventCoordPair(P).X) = $FF then
        ANIM.SpawnActorAtPosition(P, $2E);
    $48:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X1 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y1 + TEventCoordPair(P).Y;
        if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $28, 0) then
          ANIM.SpawnActorAtPosition(P, $28);
      end;
    $39:
      if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $29, 0) then
        ANIM.SpawnActorAtPosition(P, $29);
    $45:
      if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
      begin
        TEventCoordPair(Q).X := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + TEventCoordPair(P).X;
        TEventCoordPair(Q).Y := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + TEventCoordPair(P).Y;
        case Random(4) of
          0:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $1C, 0) then
              ANIM.SpawnActorAtPosition(P, $1C);
          1:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $1D, 0) then
              ANIM.SpawnActorAtPosition(P, $1D);
          2:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $1E, 0) then
              ANIM.SpawnActorAtPosition(P, $1E);
          3:
            if not ANIM.HasActorSpawnConflict(TEventCoordPair(Q).Y, TEventCoordPair(Q).X, $1F, 0) then
              ANIM.SpawnActorAtPosition(P, $1F);
        end;
      end;
    $28..$33:
      if Random($23) = 12 then
        if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
          case Random(3) of
            0:
              if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $7, 0) then
                ANIM.SpawnActorAtPosition(P, $7);
            1:
              if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $8, 0) then
                ANIM.SpawnActorAtPosition(P, $8);
            2:
              if not ANIM.HasActorSpawnConflict(TEventCoordPair(P).Y, TEventCoordPair(P).X, $9, 0) then
                ANIM.SpawnActorAtPosition(P, $9);
          end;
    $58..$6B:
      if Random($1E) < 1 then
        if DUMMY.ReadBoundedTileVisualVariant(TEventCoordPair(P).X, TEventCoordPair(P).Y) = 0 then
          case Random(3) of
            0:
              if not ANIM.HasAnyActorAtTile(TEventCoordPair(P).Y, TEventCoordPair(P).X) then
                ANIM.SpawnActorAtPosition(P, $22);
            1:
              if not ANIM.HasAnyActorAtTile(TEventCoordPair(P).Y, TEventCoordPair(P).X) then
                ANIM.SpawnActorAtPosition(P, $23);
            2:
              if not ANIM.HasAnyActorAtTile(TEventCoordPair(P).Y, TEventCoordPair(P).X) then
                ANIM.SpawnActorAtPosition(P, $24);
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
    Pad: array[0..$43] of Byte; Directions: TSpawnOffsetPair; Tail: array[0..$19B] of Byte;
  end;
  TSpawnOffsetQuadView = packed record
    Pad: array[0..$17F] of Byte; Directions: TSpawnOffsetQuad; Tail: array[0..$3F] of Byte;
  end;
const
  SpawnOffsetPairViewSize = 1 div Ord(SizeOf(TSpawnOffsetPairView) = 512);
  SpawnOffsetQuadViewSize = 1 div Ord(SizeOf(TSpawnOffsetQuadView) = 512);
var
  I, J, Y, X, Y2, X2, Reserved0, Reserved1, Reserved2: Integer;
  Pairs: TSpawnOffsetPairView absolute UBERMENU.Data3C00;
  Fours: TSpawnOffsetQuadView absolute SCHLUSS.Data3200;
begin
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
  begin
    X := Random(250);
    Y := Random(250);
    if (DUMMY.ReadBoundedTerrainSlopeKind(X, Y) = $10) and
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
    if (DUMMY.ReadBoundedTerrainSlopeKind(X, Y) = $10) and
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
            $70:
              if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
              begin
                X2 := SpawnOffsets[ShortInt(DATEN.PredPair[0])].X2 + X;
                Y2 := SpawnOffsets[ShortInt(DATEN.PredPair[0])].Y2 + Y;
                if not ANIM.HasActorSpawnConflict(Y2, X2, $4D, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $4D);
                if not ANIM.HasActorSpawnConflict(Y2, X2, $4E, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $4E);
                if not ANIM.HasActorSpawnConflict(Y2, X2, $4F, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $4F);
                if not ANIM.HasActorSpawnConflict(Y2, X2, $50, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $50);
              end;
            $7C, $7B:
              if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
              begin
                X2 := Pairs.Directions[ShortInt(DATEN.PredPair[0]), DUMMY.ReadBoundedStructureTileKind(X, Y)].X + X;
                Y2 := Pairs.Directions[ShortInt(DATEN.PredPair[0]), DUMMY.ReadBoundedStructureTileKind(X, Y)].Y + Y;
                if not ANIM.HasActorSpawnConflict(Y, X, $41, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $41);
              end;
            $1F:
              if (DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0) and (Random(50) = 1) then
                if not ANIM.HasActorSpawnConflict(Y, X, $26, 0) then
                  ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $26);
            $28..$33:
              if Random(100) = 1 then
                case DUMMY.ReadBoundedStructureTileKind(X, Y) of
                  $28:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $5 then
                    begin
                      MAP.InitialEffectTileTravelCount := 3;
                      if not ANIM.HasActorSpawnConflict(Y, X, $3A, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $3A);
                    end;
                  $29:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $5 then
                    begin
                      MAP.InitialEffectTileTravelCount := 3;
                      if not ANIM.HasActorSpawnConflict(Y, X, $39, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $39);
                    end;
                  $2A:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $3 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, $3A, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $3A);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $B then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, $3A, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $3A);
                      end;
                    end;
                  $2B:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $9 then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, $39, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $39);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $B then
                      begin
                        MAP.InitialEffectTileTravelCount := 4;
                        if not ANIM.HasActorSpawnConflict(Y, X, $39, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $39);
                      end;
                    end;
                  $2C:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $7 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, $38, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $38);
                    end;
                  $2D:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $7 then
                    begin
                      MAP.InitialEffectTileTravelCount := 4;
                      if not ANIM.HasActorSpawnConflict(Y, X, $37, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $37);
                    end;
                  $2E:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $5 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, $38, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $38);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $11 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, $38, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $38);
                      end;
                    end;
                  $2F:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $F then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, $37, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $37);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $11 then
                      begin
                        MAP.InitialEffectTileTravelCount := 6;
                        if not ANIM.HasActorSpawnConflict(Y, X, $37, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $37);
                      end;
                    end;
                  $30:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $E then
                    begin
                      MAP.InitialEffectTileTravelCount := 5;
                      if not ANIM.HasActorSpawnConflict(Y, X, $36, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $36);
                    end;
                  $31:
                    if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $E then
                    begin
                      MAP.InitialEffectTileTravelCount := 5;
                      if not ANIM.HasActorSpawnConflict(Y, X, $35, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $35);
                    end;
                  $32:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $6 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, $36, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $36);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $22 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, $36, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $36);
                      end;
                    end;
                  $33:
                    if Random(2) = 1 then
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $1E then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, $35, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $35);
                      end;
                    end
                    else
                    begin
                      if DUMMY.ReadBoundedTileVisualVariant(X, Y) = $22 then
                      begin
                        MAP.InitialEffectTileTravelCount := 7;
                        if not ANIM.HasActorSpawnConflict(Y, X, $35, 0) then
                          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $35);
                      end;
                    end;
                end;
            $58..$6B:
            begin
              if (Random(500) = 1) and DARSTELL.IsMapTileVisible(X, Y) then
                case Random(2) of
                  0:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($22);
                  1:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($10);
                end;
              case DUMMY.ReadBoundedStructureTileKind(X, Y) of
                $68..$6B:
                  if DUMMY.ReadBoundedTileVisualVariant(X, Y) = 0 then
                  begin
                    X2 := Fours.Directions[ShortInt(DATEN.PredPair[0]), DUMMY.ReadBoundedStructureTileKind(X, Y)].X + X;
                    Y2 := Fours.Directions[ShortInt(DATEN.PredPair[0]), DUMMY.ReadBoundedStructureTileKind(X, Y)].Y + Y;
                    if Random(10) = 1 then
                      if not ANIM.HasActorSpawnConflict(Y2, X2, $33, 0) then
                        ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@X)^, $33);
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
    Pos: TEventPoint; DX, DY, State: Integer; Sprite: Word;
    Pad: array[0..7] of Byte; UnknownFlag14, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    Motion: Word;
    { Used as an action frame index or an timing counter, depending on state. }
    KindSpecificValue: LongInt; Target: TEventPoint;
    GridX, GridY, Counter: Integer;
  end;
  TActorEventSlots = array[0..1600] of TActorEventSlot; PActorEventSlots = ^TActorEventSlots;
  TActorActionFrame = packed record OffsetX, OffsetY, Direction: Word; end;
  TActorActionFrameTable = array[0..15, 0..30] of TActorActionFrame; PActorActionFrameTable = ^TActorActionFrameTable;
  TEventSpriteDimensions = packed record Height, Width: Integer; Tail: array[0..17] of Byte; end;
  TEventSpriteDimensionTable = array[0..682] of TEventSpriteDimensions; PEventSpriteDimensionTable =
    ^TEventSpriteDimensionTable;
  TEventGrid = array[0..250, 0..250] of Byte; PEventGrid = ^TEventGrid;
  TEventTiming = packed record Limit, Initial: Integer; end;
  TEventData = packed record
    Pad: array[0..$1F] of Byte;
    Timing: array[0..15] of TEventTiming;
    Delta: array[0..15] of TEventPoint;
    SiteGap: array[0..215] of Byte;
    StateMotion: array[0..24] of Byte; Alignment: Byte;
    Directions: array[0..15] of Byte; Tail: array[0..93] of Byte;
  end;
  TEventFrameData = packed record
    Pad: array[0..$1EF] of Byte;
    Sprite: array[0..3, 0..7] of Integer;
    Motion: array[0..3, 0..15] of Word;
    Tail: array[0..335] of Byte;
  end;
  TEventHeightData = packed record Pad: array[0..7] of Byte;
    Values: array[0..18] of Integer; Tail: array[0..47] of Byte;
  end;
const
  ActorsSize18 = 1 div Ord(SizeOf(TActorEventSlots) = $FA28);
  ActionsSize18 = 1 div Ord(SizeOf(TActorActionFrameTable) = $BA0);
  SpritesSize18 = 1 div Ord(SizeOf(TEventSpriteDimensionTable) = $3AB2);
  GridSize18 = 1 div Ord(SizeOf(TEventGrid) = $F619);
  EventDataSize18 = 1 div Ord(SizeOf(TEventData) = 512);
  FrameDataSize18 = 1 div Ord(SizeOf(TEventFrameData) = 1024);
  HeightDataSize18 = 1 div Ord(SizeOf(TEventHeightData) = 94);
var
  Reserved0, Direction, Reserved1, Reserved2: Integer;
  Deferred: Boolean;
  Data: TEventData absolute UBERMENU.Data3600;
  Frames: TEventFrameData absolute SCHLUSS.Data3200;
  Heights: TEventHeightData absolute DATEN.RenderOptionStorage;
  HalfSpriteWidth: Integer absolute MAP.ActorSpriteHalfWidth;
  HalfSpriteHeight: Integer absolute MAP.SpriteHalfHeightStorage;
begin
  Deferred := False;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    case PActorEventSlots(MAP.Slots)^[ActorIndex].Kind of
      7, 8, 9:
      begin
        Inc(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue);
        if (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> $1B) and
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> $23) then
        begin
          case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
            $19, $1A, 0..$18, $1D, $1E, $1F, $20, $24..$3C, $22:
              if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue >
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Limit then
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X := PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X +
                  Data.Delta[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].X;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y := PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y +
                  Data.Delta[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Y;
                PActorEventSlots(MAP.Slots)^[ActorIndex + $64].Pos.X := PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X;
                PActorEventSlots(MAP.Slots)^[ActorIndex + $64].Pos.Y := PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y;
              end;
            $3D: if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Data.Timing[0].Limit then Deferred := True;
            $3E: if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Data.Timing[4].Limit then Deferred := True;
            $1C:
              if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Data.Timing[9].Limit then
              begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := $1B;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
            $21:
              if PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue > Data.Timing[12].Limit then
              begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := $23;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
          end;
          if (PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetX = $1F) and
            (PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetY = $F) then
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              0..24:
              begin
                Inc(PActorEventSlots(MAP.Slots)^[ActorIndex].State);
                if PActorEventSlots(MAP.Slots)^[ActorIndex].State = 24 then
                begin
                  if MatchesActorEventSite(ActorIndex) then
                  begin
                    if PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] = $FF then
                    begin
                      PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 26;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                        Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end
                    else
                    begin
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
    Data.StateMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State];
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                        Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end;
                  end
                  else
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Value :=
    OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                      ^[ActorIndex].Pos.Value);
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                      Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
    Data.StateMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State];
                  PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                    Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                end;
              end;
              36..60:
              begin
                Inc(PActorEventSlots(MAP.Slots)^[ActorIndex].State);
                if PActorEventSlots(MAP.Slots)^[ActorIndex].State = 60 then
                begin
                  if MatchesActorEventSite(ActorIndex) then
                  begin
                    if PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] = $FF then
                    begin
                      PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] := 0;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 32;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                        Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end
                    else
                    begin
                      PActorEventSlots(MAP.Slots)^[ActorIndex].State := 36;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
    Data.StateMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State - $24];
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                        Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end;
                  end
                  else
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Value :=
    OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                      ^[ActorIndex].Pos.Value);
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                      Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Motion :=
    Data.StateMotion[PActorEventSlots(MAP.Slots)^[ActorIndex].State - $24];
                  PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                    Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                end;
              end;
              $19, $1E, $1F:
              begin
                Direction := 0;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X >
    PActorEventSlots(MAP.Slots)^[ActorIndex].Target.X then Direction := Direction + 1;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X <
    PActorEventSlots(MAP.Slots)^[ActorIndex].Target.X then Direction := Direction + 2;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y >
    PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Y then Direction := Direction + 4;
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y <
    PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Y then Direction := Direction + 8;
                if Data.Directions[Direction] = $FF then
                  case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
                    $19:
                    begin
                      if MatchesActorEventSite(ActorIndex) then
                      begin
                        if PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                          PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] = $FF then
                        begin
                          PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                            PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 26;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + $6B +
                            Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                            PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                              Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                        end
                        else
                        begin
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + $6B +
                            Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                        end;
                      end
                      else
                      begin
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Value :=
                          OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value);
                        PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                          shl 3) + $6B +
                          Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                          PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                      end;
                    end;
                    $1E: ANIM.RemoveActorSlot(ActorIndex);
                    $1F:
                    begin
                      if MatchesActorEventSite(ActorIndex) then
                      begin
                        if PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                          PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] = $FF then
                        begin
                          PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                            PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] := 0;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 32;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + $6B +
                            Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                            PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                              Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                        end
                        else
                        begin
                          PActorEventSlots(MAP.Slots)^[ActorIndex].State := 36;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                          PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                            shl 3) + $6B +
                            Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                        end;
                      end
                      else
                      begin
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Value :=
                          OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value);
                        PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7)
                          shl 3) + $6B +
                          Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                          PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                      end;
                    end;
                  end
                else
                  if (PActorEventSlots(MAP.Slots)^[ActorIndex].State < 0) or
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State > $18) then
                    if (PActorEventSlots(MAP.Slots)^[ActorIndex].State < $24) or
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State > $3C) then
                    begin
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := Data.Directions[Direction];
                      PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                        Frames.Sprite[ShortInt(DATEN.PredPair[0]), PActorEventSlots(MAP.Slots)^[ActorIndex].Motion];
                    end;
              end;
              $1A, $20:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 3 >
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)) - 1) * 9 +
                    Heights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)] then
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 3
                else
                begin
                  if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X)^) <> 0
                    then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($12);
                  PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                  PActorEventSlots(MAP.Slots)^[ActorIndex + $64].SkipOcclusionAndTileCleanup := 0;
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Counter :=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y))
                    - 1) * 9 + Heights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)];
                end;
              $1D, $22:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 3 <=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)) - 1) * 9 +
                    Heights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)] then
                begin
                  if (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) >= $28) and
                    (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) <= $33) then
                  begin
                    if (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) -
                      40].PrimaryAscentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) -
                      40].AlternateAscentVariant)) then
                    begin
                      PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] := $FF;
                      PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y] := $FF;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
                      PActorEventSlots(MAP.Slots)^[ActorIndex + $64].SkipOcclusionAndTileCleanup := 1;
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := PActorEventSlots(MAP.Slots)^[ActorIndex].Counter + 3;
                      if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X)^)
                        <> 0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($18);
                    end;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value, $19);
                    ANIM.RemoveActorSlot(ActorIndex);
                    Deferred := True;
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := PActorEventSlots(MAP.Slots)^[ActorIndex].Counter + 3;
                  if PActorEventSlots(MAP.Slots)^[ActorIndex].Counter >= $DC then
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := $DC;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                      Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                      Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                  end;
                end;
              $3D: ;
              $3E: ;
              $1C: begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := $1B;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
              $21: begin PActorEventSlots(MAP.Slots)^[ActorIndex].State := $23;
    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0; end;
            end
          else
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              $1A, $20:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 3 >
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)) - 1) * 9 +
                    Heights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)] then
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 3
                else
                  if (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) >= $28) and
                    (DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) <= $33) then
                  begin
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X)^) <>
                      0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($12);
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex + $64].SkipOcclusionAndTileCleanup := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Counter :=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)) - 1) * 9 +
                      Heights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)];
                    if (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) -
                      40].PrimaryDescentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) =
                      Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                        PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) -
                      40].AlternateDescentVariant)) then
                      case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
                        26:
                          if SOUND.HasSabotageKindAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value, 5) then
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 61;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + $6B +
                              Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end
                          else
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 28;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 9;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + $6B +
                              Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end;
                        32:
                          if SOUND.HasSabotageKindAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value, 5) then
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 62;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 2;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + $6B +
                              Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end
                          else
                          begin
                            PActorEventSlots(MAP.Slots)^[ActorIndex].State := 33;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 12;
                            PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) -
                              7) shl 3) + $6B +
                              Frames.Sprite[ShortInt(DATEN.PredPair[0]),
                              PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(
    MAP.Slots)^[ActorIndex].Motion,
                                Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
                          end;
                      end;
                  end
                  else
                  begin
                    ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value, $19);
                    Deferred := True;
                    ANIM.RemoveActorSlot(ActorIndex);
                  end;
              $3D: ;
              $3E: ;
              $1C:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 9;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                  Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
              $21:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 12;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                  Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
              $1D, $22:
                if PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 3 <=
  (Integer(DUMMY.ReadBoundedMaxCellHeight(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)) - 1) * 9 +
                    Heights.Values[DUMMY.ReadBoundedTerrainSlopeKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y)] then
                begin
                  if (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
  PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) =
                    Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) -
                    40].PrimaryAscentVariant)) or
                      (DUMMY.ReadBoundedTileVisualVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) =
                    Integer(EventSites[DUMMY.ReadBoundedStructureTileKind(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y) -
                    40].AlternateAscentVariant)) then
                  begin
                    PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y] := $FF;
                    PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
                      PActorEventSlots(MAP.Slots)^[ActorIndex].GridY] := $FF;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].SkipOcclusionAndTileCleanup := 1;
                    PActorEventSlots(MAP.Slots)^[ActorIndex + $64].SkipOcclusionAndTileCleanup := 1;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := PActorEventSlots(MAP.Slots)^[ActorIndex].Counter + 3;
                    if ANIM.IsPackedPositionVisible(MAP.PLongIntValue(@PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X)^) <>
                      0 then

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($18);
                  end;
                end
                else
                begin
                  PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := PActorEventSlots(MAP.Slots)^[ActorIndex].Counter + 3;
                  if PActorEventSlots(MAP.Slots)^[ActorIndex].Counter >= $DC then
                  begin
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Counter := $DC;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].State := 30;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue := 0;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 3;
                    PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                      Frames.Sprite[ShortInt(DATEN.PredPair[0]),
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
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Value := OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].Pos.Value);
                PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                  Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
              35:
              begin
                PActorEventSlots(MAP.Slots)^[ActorIndex].State := 34;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Motion := 13;
                PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue :=
    Data.Timing[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion].Initial;
                PActorEventSlots(MAP.Slots)^[ActorIndex].Target.Value := OBJEKT.GetNearestMapCorner(PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].Pos.Value);
                PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $6B +
                  Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
                  Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
              end;
            end;
        if (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> $1B) and
    (PActorEventSlots(MAP.Slots)^[ActorIndex].State <> $23) and (not Deferred) then
        begin
          HalfSpriteWidth :=
    PEventSpriteDimensionTable(MAP.ActorSpriteMetricsTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite].Width div 2;
          HalfSpriteHeight :=
    PEventSpriteDimensionTable(MAP.ActorSpriteMetricsTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Sprite].Height div 2;
          PActorEventSlots(MAP.Slots)^[ActorIndex].DX :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Frames.Motion[ShortInt(DATEN.PredPair[0]),
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetX) - HalfSpriteWidth;
          PActorEventSlots(MAP.Slots)^[ActorIndex].DY :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Frames.Motion[ShortInt(DATEN.PredPair[0]),
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetY) -
              PActorEventSlots(MAP.Slots)^[ActorIndex].Counter - 5 +
            (Integer(ANIM.GetViewCornerHeightOrZero(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X, PActorEventSlots(MAP.Slots)
              ^[ActorIndex].Pos.Y)) - 1) * 9 +
            Heights.Values[ANIM.GetRotatedTileVariant(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X,
    PActorEventSlots(MAP.Slots)
              ^[ActorIndex].Pos.Y)] - HalfSpriteHeight;
          PActorEventSlots(MAP.Slots)^[ActorIndex + $64].Sprite :=
    ((Integer(PActorEventSlots(MAP.Slots)^[ActorIndex].Kind) - 7) shl 3) + $83 +
            Frames.Sprite[ShortInt(DATEN.PredPair[0]),
    PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[PActorEventSlots(MAP.Slots)^[ActorIndex].Motion,
            Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].Direction];
          PActorEventSlots(MAP.Slots)^[ActorIndex + $64].DX :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Frames.Motion[ShortInt(DATEN.PredPair[0]),
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetX) - HalfSpriteWidth;
          PActorEventSlots(MAP.Slots)^[ActorIndex + $64].DY :=
    Integer(PActorActionFrameTable(MAP.ActorCoordinateFrameTablePtr)^[Frames.Motion[ShortInt(DATEN.PredPair[0]),
            PActorEventSlots(MAP.Slots)^[ActorIndex].Motion],
    Word(PActorEventSlots(MAP.Slots)^[ActorIndex].KindSpecificValue)].OffsetY) - HalfSpriteHeight;
        end
        else
          if Deferred then
            case PActorEventSlots(MAP.Slots)^[ActorIndex].State of
              61:
              begin
                SOUND.ShortenKind5SabotageCountdown(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value);
                PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
    PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].GridY] := $FF;
                Dec(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.X);
                ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value, $19);
                WORLDOBJ.DemolishTileOrBuilding(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Raw, 0);
                ANIM.RemoveActorSlot(ActorIndex);
              end;
              62:
              begin
                SOUND.ShortenKind5SabotageCountdown(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value);
                PEventGrid(MAP.PrimaryActorTileStateMap)^[PActorEventSlots(MAP.Slots)^[ActorIndex].GridX,
    PActorEventSlots(MAP.Slots)
                  ^[ActorIndex].GridY] := $FF;
                Dec(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Y);
                ANIM.SpawnActorAtPosition(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Value, $19);
                WORLDOBJ.DemolishTileOrBuilding(PActorEventSlots(MAP.Slots)^[ActorIndex].Pos.Raw, 0);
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
  TerrainTransitionsSize = 1 div Ord(SizeOf(TTerrainTransitions) = $194);
var
  Index, Kind, Reserved0, Reserved1, Reserved2: Integer;
  SoundReplayCountdowns: TSoundReplayCountdownView absolute MAP.SwapP22A;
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
          case PActorPaths(MAP.Table)^[PEventActorSlots(MAP.Slots)^[Index].KindSpecificState,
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
            $FF:
            begin
              case PActorPaths(MAP.Table)^[PEventActorSlots(MAP.Slots)^[Index].KindSpecificState,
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
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, $19);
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
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, $19);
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
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, $19);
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
                    ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@PEventActorSlots(MAP.Slots)^[Index].TileX)^, $19);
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
