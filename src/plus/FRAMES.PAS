unit FRAMES;
{ Draws the map more often than the game advances. The game still advances its simulation ten
  times a second. Between ticks figures glide between their last two positions using flat 32-bit
  DIB surfaces, pre-compiled span-RLE sprites, per-tile cached occlusions, and direct coalesced
  dirty-rect presentation driven from Application.OnIdle. }
interface

{ The game's own tick has drawn a frame. False if it must show that frame itself. }
function SmoothFrames: Boolean;
{ A frame between ticks shows the map soon. The game need not. }
function ShowsNextFrame: Boolean;
procedure BeginTick;
procedure EndTick;
{ During a tick, or a frame between two. }
function IsBusy: Boolean;
{ The figures stand elsewhere than the last tick left them. }
procedure MoveFigures;
{ Something new need not wait for the next frame. }
procedure DrawSoon;

implementation
uses Windows, Messages, Classes, ExtCtrls, Forms, Graphics, Math, MMSystem, SysUtils,
  ANIM, DARSTELL, DATEN, DUMMY, EREIGN, GFX, MAPRENDER, PLUSTEXT, PLUSVIEW,
  LANCURS, LANPLAY, MAP, PERFVIEW, SCHIRM, UBERMENU;

const
  OriginalRate = 10;
  FallbackRefreshRate = 60;
  LongestGlide = 96; { logical pixels in one tick; anything further is a new place }
  FirstFigure = LastReservedActorSlot + 1;
  MaxRenderActors = LastActorSlotIndex - FirstFigure + 1;
  MaxCachedOcclusions = 16384;
  TileOcclTableSize = 2048; { power of two }
  TileOcclTableMask = TileOcclTableSize - 1;
  MaxToolSprites = 32;
  MaxDirtyRects = 2560;

type
  TOcclusionTileOffset = packed record
    TileX, TileY, GridX, GridY: SmallInt;
  end;
  TOcclusionTileView = packed record
    Prefix: array[0..417] of Byte;
    Offsets: array[0..3, 0..29] of TOcclusionTileOffset;
  end;

  TCachedOcclusion = record
    Sprite: PRleSprite;
    OccLeft, OccTop: SmallInt; { logical coords }
    OccW, OccH: SmallInt;
  end;

  TTileOcclEntry = record
    Gen: LongWord;
    Key: LongWord; { packed (ModeFlags shl 18) or (TileY shl 9) or TileX }
    StartIdx, Count: Word;
    MergedSprite: PRleSprite;
    MergedOrigX, MergedOrigY, MergedW, MergedH: SmallInt;
  end;

  TRenderActor = record
    Slot: Word;
    Kind: Byte;
    SkipOcclusion: Byte;
    TileX, TileY: SmallInt;
    BaseLeft, BaseTop: SmallInt; { logical destination position at end of glide }
    BehindX, BehindY: SmallInt;  { logical glide delta at GlideStart }
    ScreenW, ScreenH: SmallInt;  { logical sprite box }
    CurLeft, CurTop: SmallInt;   { current frame logical pos }
    LastLeft, LastTop: SmallInt; { previously drawn logical pos }
    LastPhysRect: TRect;         { previously drawn physical rect }
    Sprite: PRleSprite;          { nil for FloatingValueActorKind }
    FloatValue: LongInt;
    OcclStart, OcclCount: Word;
    MergedOccl: PRleSprite;
    MergedOrigX, MergedOrigY, MergedW, MergedH: SmallInt;
    HasDrawn: Boolean;
  end;

  TPrevPos = record
    Gen: LongWord;
    Kind: Byte;
    Left, Top: SmallInt;
    BehindX, BehindY: SmallInt;
  end;

  TToolSpriteEntry = record
    Sprite: PRleSprite;
    Left, Top: SmallInt;
    W, H: SmallInt;
  end;

  TFrameDriver = class
  private
    PrevOnIdle: TIdleEvent;
    Installed: Boolean;
    TimerPeriodSet: Boolean;
    ClockRate, RefreshPeriod, Period, Due: Int64;
    FDwmModule: HMODULE;
    Flush: function: HRESULT; stdcall;
    procedure OnIdle(Sender: TObject; var Done: Boolean);
  public
    constructor Create;
    destructor Destroy; override;
    procedure EnsureInstalled;
  end;

var
  Driver: TFrameDriver;
  InTick, HaveTick, DrawsSoon: Boolean;
  GlideStart, GlideTime: Extended; { milliseconds }
  TickFacing: ShortInt;
  TickOriginX, TickOriginY, TickParity: Word;
  TickSerial, DrawnTickSerial: LongWord;

  PrevPos: array[FirstFigure..LastActorSlotIndex] of TPrevPos;
  PosGen: LongWord;

  ActorSpriteCache: array[0..682] of PRleSprite;
  ActorSpriteCacheRleGen: LongWord;

  RenderActors: array[0..MaxRenderActors - 1] of TRenderActor;
  RenderActorCount: Integer;

  { Per-tile occlusion cache, invalidated only when map view or static geometry changes. }
  TileOcclTable: array[0..TileOcclTableMask] of TTileOcclEntry;
  TileOcclPool: array[0..MaxCachedOcclusions - 1] of TCachedOcclusion;
  TileOcclPoolCount: Integer;
  TileOcclGen: LongWord;
  TileOcclFacing: ShortInt;
  TileOcclOriginX, TileOcclOriginY, TileOcclParity: Word;
  TileOcclBackingGen: LongWord;
  TileOcclRleGen: LongWord;
  OcclusionsBaked: Boolean;

  ToolSprites: array[0..MaxToolSprites - 1] of TToolSpriteEntry;
  ToolSpriteCount: Integer;
  LastToolMouse: TPoint;
  LastToolMode: Byte;
  LastToolTickSerial: LongWord;
  LastToolValid: Boolean;

  PrevRects: array[0..MaxDirtyRects - 1] of TRect;
  PrevRectCount: Integer;
  PresentRects: array[0..MaxDirtyRects - 1] of TRect;
  PresentRectCount: Integer;
  HasLastOtherCursor: Boolean;
  LastOtherCursorRect: TRect;

function Clock: Int64;
begin
  QueryPerformanceCounter(Result);
end;

function ToolPreviewActive: Boolean;
begin
  Result := Integer(MAP.ActiveMapToolMode) in [MapToolRaiseTerrain..MapToolSabotage];
end;

function SameView: Boolean;
begin
  Result := (MapFacing = TickFacing) and (ViewportOriginX = TickOriginX) and
    (ViewportOriginY = TickOriginY) and (ViewportParityBias = TickParity);
end;

{ The part of the glide still to come: 1 at its start, 0 at its end. }
function GlideLeft: Extended;
begin
  Result := 0;
  if GlideTime > 0 then Result := Max(0, 1 - (Milliseconds - GlideStart) / GlideTime);
end;

function GlideLeftFixed16: Integer;
var
  Rem: Extended;
begin
  if GlideTime <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  Rem := 1.0 - (Milliseconds - GlideStart) / GlideTime;
  if Rem <= 0 then Result := 0
  else if Rem >= 1.0 then Result := 65536
  else Result := Trunc(Rem * 65536.0 + 0.5);
end;

function ScaleGlide(Behind, RemFix: Integer): Integer;
var
  Prod: Integer;
begin
  if (Behind = 0) or (RemFix = 0) then
  begin
    Result := 0;
    Exit;
  end;
  Prod := Behind * RemFix;
  if Prod >= 0 then Result := (Prod + 32768) shr 16
  else Result := -((-Prod + 32768) shr 16);
end;

procedure AddPrevRect(L, T, R, B: Integer);
begin
  if (L >= R) or (T >= B) or (PrevRectCount >= MaxDirtyRects) then Exit;
  PrevRects[PrevRectCount].Left := L;
  PrevRects[PrevRectCount].Top := T;
  PrevRects[PrevRectCount].Right := R;
  PrevRects[PrevRectCount].Bottom := B;
  Inc(PrevRectCount);
end;

procedure AddPresentRect(L, T, R, B: Integer);
begin
  if (L >= R) or (T >= B) or (PresentRectCount >= MaxDirtyRects) then Exit;
  PresentRects[PresentRectCount].Left := L;
  PresentRects[PresentRectCount].Top := T;
  PresentRects[PresentRectCount].Right := R;
  PresentRects[PresentRectCount].Bottom := B;
  Inc(PresentRectCount);
end;

procedure AddPresentTRect(const R: TRect);
begin
  if (R.Left >= R.Right) or (R.Top >= R.Bottom) or (PresentRectCount >= MaxDirtyRects) then Exit;
  PresentRects[PresentRectCount] := R;
  Inc(PresentRectCount);
end;

procedure EnsureTileOcclCacheValid;
var
  CurBackGen, CurRleGen: LongWord;
begin
  CurBackGen := MAPRENDER.BackingGen;
  CurRleGen := MAPRENDER.RleGen;
  if (TileOcclGen = 0) or (TileOcclFacing <> MapFacing) or
     (TileOcclOriginX <> ViewportOriginX) or (TileOcclOriginY <> ViewportOriginY) or
     (TileOcclParity <> ViewportParityBias) or (TileOcclBackingGen <> CurBackGen) or
     (TileOcclRleGen <> CurRleGen) or (TileOcclPoolCount > MaxCachedOcclusions - 64) then
  begin
    Inc(TileOcclGen);
    if TileOcclGen = 0 then
    begin
      FillChar(TileOcclTable, SizeOf(TileOcclTable), 0);
      TileOcclGen := 1;
    end;
    TileOcclPoolCount := 0;
    TileOcclFacing := MapFacing;
    TileOcclOriginX := ViewportOriginX;
    TileOcclOriginY := ViewportOriginY;
    TileOcclParity := ViewportParityBias;
    TileOcclBackingGen := CurBackGen;
    TileOcclRleGen := CurRleGen;
  end;
end;

procedure LookupOrBuildTileOcclusions(var A: TRenderActor);
const
  MergePad = 16; { logical pixels around actor base box for glide headroom }
var
  Tiles: TOcclusionTileView absolute UBERMENU.Data3600;
  Patterns: GFX.PAllocatedBuildingSpritePositions absolute MAP.BuildingPositionPointerStorage;
  TileRenderDefs: DARSTELL.PTileRenderDefinitions absolute MAP.TileRenderDefinitionsPtr;
  TileData: DARSTELL.TTileDrawParametersView absolute DATEN.TerrainSlopeTableOffsets;
  ModeFlags: LongWord;
  Key, Slot, StartSlot: LongWord;
  ProjectedColumn, ProjectedRow, OcclusionIndex, SampleX, SampleY: Integer;
  OccKind, Frame: Byte;
  Pattern, DrawH, DrawW, CalcLeft, BaseY, CalcTop, HeightVal, Elevation, AtlasIdx: Integer;
  OutStart, OutCount: Word;
  Spr: PRleSprite;
  MergeInputs: array[0..31] of TOcclInput;
  MergeCount, BoxL, BoxT, BoxW, BoxH, Scale, K: Integer;
  MergedSpr: PRleSprite;
begin
  A.OcclStart := 0;
  A.OcclCount := 0;
  A.MergedOccl := nil;
  if (A.TileX < 0) or (A.TileY < 0) or (A.TileX > MAP.LastMapTileIndex) or (A.TileY > MAP.LastMapTileIndex) then Exit;

  if A.Kind = MAP.DiscoActorKind then ModeFlags := 2
  else if (A.Kind >= MAP.FirstRoadTrafficActorKind) and (A.Kind <= MAP.LastRoadTrafficActorKind) then ModeFlags := 1
  else ModeFlags := 0;

  Key := (ModeFlags shl 18) or (LongWord(A.TileY) shl 9) or LongWord(A.TileX);
  Slot := ((Key * 2654435761) shr 21) and TileOcclTableMask;
  StartSlot := Slot;
  repeat
    if TileOcclTable[Slot].Gen <> TileOcclGen then Break;
    if TileOcclTable[Slot].Key = Key then
    begin
      A.OcclStart := TileOcclTable[Slot].StartIdx;
      A.OcclCount := TileOcclTable[Slot].Count;
      A.MergedOccl := TileOcclTable[Slot].MergedSprite;
      A.MergedOrigX := TileOcclTable[Slot].MergedOrigX;
      A.MergedOrigY := TileOcclTable[Slot].MergedOrigY;
      A.MergedW := TileOcclTable[Slot].MergedW;
      A.MergedH := TileOcclTable[Slot].MergedH;
      Exit;
    end;
    Slot := (Slot + 1) and TileOcclTableMask;
  until Slot = StartSlot;

  OutStart := Word(TileOcclPoolCount);
  OutCount := 0;
  case DATEN.MapFacing of
    0:
      begin
        ProjectedColumn := ((A.TileX - MAP.ViewportOriginXSigned) - (A.TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedRow := (A.TileY - MAP.ViewportOriginYSigned) + (A.TileX - MAP.ViewportOriginXSigned);
      end;
    2:
      begin
        ProjectedColumn := 10 - (((A.TileX - MAP.ViewportOriginXSigned) - (A.TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500);
        ProjectedRow := 26 - ((A.TileY - MAP.ViewportOriginYSigned) + (A.TileX - MAP.ViewportOriginXSigned));
      end;
    3:
      begin
        ProjectedColumn := 13 - (((A.TileX - MAP.ViewportOriginXSigned) + (A.TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500);
        ProjectedRow := (A.TileX - MAP.ViewportOriginXSigned) - (A.TileY - MAP.ViewportOriginYSigned);
      end;
    1:
      begin
        ProjectedColumn := ((A.TileX - MAP.ViewportOriginXSigned) + (A.TileY - MAP.ViewportOriginYSigned) + 1000) div 2 - 500;
        ProjectedRow := 19 - ((A.TileX - MAP.ViewportOriginXSigned) - (A.TileY - MAP.ViewportOriginYSigned));
      end;
  else
    Exit;
  end;
  Inc(ProjectedColumn, HDColumnInset div 2);
  Inc(ProjectedRow, HDRowInset);

  { Pass 1: sloped foundation tiles (offsets 0..2), matching ANIM.DrawSceneSprite. }
  if ModeFlags <> 2 then
    for OcclusionIndex := 0 to 2 do
    begin
      if TileOcclPoolCount >= MaxCachedOcclusions then Break;
      SampleX := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileX + A.TileX;
      SampleY := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileY + A.TileY;
      if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and (SampleY < MAP.LastMapTileIndex) then
      begin
        OccKind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
        if OccKind < 254 then
        begin
          Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@OccKind)^,
            DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
          Pattern := TileRenderDefs^[OccKind].FirstObjectIndex + Frame mod TileRenderDefs^[OccKind].FramePeriod;
          if (DUMMY.ReadBoundedTerrainSlopeKind(SampleX, SampleY) <> FlatTerrainSlopeKind) and
             (Patterns^[Pattern].Behind = 1) then
          begin
            HeightVal := GFX.GetMaxCellHeight(SampleX, SampleY);
            DrawW := TileData.Width;
            DrawH := TileData.Height;
            case DATEN.MapFacing of
              0:
                begin
                  CalcLeft := ProjectedColumn * 64 +
                    (Tiles.Offsets[0, OcclusionIndex].GridX + (ProjectedRow and 1)) * 32 +
                    TileData.OffsetX + Integer(MAP.ViewportParityBias) * 32;
                  BaseY := (Tiles.Offsets[0, OcclusionIndex].GridY + ProjectedRow) * 16;
                end;
              2:
                begin
                  CalcLeft := ProjectedColumn * 64 +
                    (Tiles.Offsets[2, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32 +
                    TileData.OffsetX - Integer(MAP.ViewportParityBias) * 32;
                  BaseY := (Tiles.Offsets[2, OcclusionIndex].GridY + ProjectedRow) * 16;
                end;
              3:
                begin
                  CalcLeft := ProjectedColumn * 64 +
                    (Tiles.Offsets[3, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32 + TileData.OffsetX;
                  BaseY := (Tiles.Offsets[3, OcclusionIndex].GridY + ProjectedRow + Integer(MAP.ViewportParityBias)) * 16;
                end;
              1:
                begin
                  CalcLeft := ProjectedColumn * 64 +
                    (Tiles.Offsets[1, OcclusionIndex].GridX + (1 - (ProjectedRow and 1))) * 32 + TileData.OffsetX;
                  BaseY := (Tiles.Offsets[1, OcclusionIndex].GridY + ProjectedRow + (1 - Integer(MAP.ViewportParityBias))) * 16;
                end;
            else
              begin
                CalcLeft := 0; BaseY := 0;
              end;
            end;
            Elevation := (HeightVal - 1) * 9 + TileData.HeightBias;
            CalcTop := BaseY - Elevation - 25;
            Spr := MAPRENDER.GetOrBuildRle(Ord(House1MapAtlas), 0,
              TileData.SourceX, TileData.SourceY, TileData.MaskX, TileData.MaskY, DrawW, DrawH);
            if (Spr <> nil) and (Spr^.MaxX > Spr^.MinX) then
            begin
              TileOcclPool[TileOcclPoolCount].Sprite := Spr;
              TileOcclPool[TileOcclPoolCount].OccLeft := SmallInt(CalcLeft);
              TileOcclPool[TileOcclPoolCount].OccTop := SmallInt(CalcTop);
              TileOcclPool[TileOcclPoolCount].OccW := SmallInt(DrawW);
              TileOcclPool[TileOcclPoolCount].OccH := SmallInt(DrawH);
              Inc(TileOcclPoolCount);
              Inc(OutCount);
            end;
          end;
        end;
      end;
    end;

  { Pass 2: foreground buildings and trees (offsets 1..29), matching ANIM.DrawSceneSprite. }
  for OcclusionIndex := 1 to 29 do
  begin
    if TileOcclPoolCount >= MaxCachedOcclusions then Break;
    SampleX := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileX + A.TileX;
    SampleY := Tiles.Offsets[DATEN.MapFacing, OcclusionIndex].TileY + A.TileY;
    if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and (SampleY < MAP.LastMapTileIndex) then
    begin
      OccKind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
      if OccKind < 254 then
      begin
        Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@OccKind)^,
          DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
        Pattern := TileRenderDefs^[OccKind].FirstObjectIndex + Frame mod TileRenderDefs^[OccKind].FramePeriod;
        if (Patterns^[Pattern].Occlusion <> 1) and
           not ((ModeFlags = 1) and (Patterns^[Pattern].Occlusion = 2)) then
        begin
          HeightVal := GFX.GetMaxCellHeight(SampleX, SampleY);
          DrawW := Patterns^[Pattern].Width;
          DrawH := Patterns^[Pattern].Height;
          case DATEN.MapFacing of
            0:
              begin
                CalcLeft := ProjectedColumn * 64 +
                  (Tiles.Offsets[0, OcclusionIndex].GridX + (ProjectedRow and 1)) * 32 +
                  Patterns^[Pattern].ShiftX + Integer(MAP.ViewportParityBias) * 32;
                BaseY := (Tiles.Offsets[0, OcclusionIndex].GridY + ProjectedRow) * 16;
              end;
            2:
              begin
                CalcLeft := ProjectedColumn * 64 +
                  (Tiles.Offsets[2, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32 +
                  Patterns^[Pattern].ShiftX - Integer(MAP.ViewportParityBias) * 32;
                BaseY := (Tiles.Offsets[2, OcclusionIndex].GridY + ProjectedRow) * 16;
              end;
            3:
              begin
                CalcLeft := ProjectedColumn * 64 +
                  (Tiles.Offsets[3, OcclusionIndex].GridX - (ProjectedRow and 1)) * 32 + Patterns^[Pattern].ShiftX;
                BaseY := (Tiles.Offsets[3, OcclusionIndex].GridY + ProjectedRow + Integer(MAP.ViewportParityBias)) * 16;
              end;
            1:
              begin
                CalcLeft := ProjectedColumn * 64 +
                  (Tiles.Offsets[1, OcclusionIndex].GridX + (1 - (ProjectedRow and 1))) * 32 + Patterns^[Pattern].ShiftX;
                BaseY := (Tiles.Offsets[1, OcclusionIndex].GridY + ProjectedRow + (1 - Integer(MAP.ViewportParityBias))) * 16;
              end;
          else
            begin
              CalcLeft := 0; BaseY := 0;
            end;
          end;
          Elevation := (HeightVal - 1) * 9 + Patterns^[Pattern].Lift;
          CalcTop := BaseY - Elevation - 25;
          AtlasIdx := MAPRENDER.SheetIndexToAtlas(TileRenderDefs^[OccKind].ObjectSheetIndex);
          if AtlasIdx >= 0 then
          begin
            Spr := MAPRENDER.GetOrBuildRle(AtlasIdx, 0,
              Patterns^[Pattern].XorX, Patterns^[Pattern].XorY,
              Patterns^[Pattern].AndX, Patterns^[Pattern].AndY, DrawW, DrawH);
            if (Spr <> nil) and (Spr^.MaxX > Spr^.MinX) then
            begin
              TileOcclPool[TileOcclPoolCount].Sprite := Spr;
              TileOcclPool[TileOcclPoolCount].OccLeft := SmallInt(CalcLeft);
              TileOcclPool[TileOcclPoolCount].OccTop := SmallInt(CalcTop);
              TileOcclPool[TileOcclPoolCount].OccW := SmallInt(DrawW);
              TileOcclPool[TileOcclPoolCount].OccH := SmallInt(DrawH);
              Inc(TileOcclPoolCount);
              Inc(OutCount);
            end;
          end;
        end;
      end;
    end;
  end;

  { Pre-merge all overlapping occlusions for this tile into one zero-overdraw RLE sprite! }
  MergedSpr := nil;
  BoxL := A.BaseLeft - MergePad;
  BoxT := A.BaseTop - MergePad;
  BoxW := A.ScreenW + MergePad * 2;
  BoxH := A.ScreenH + MergePad * 2;
  if OutCount > 0 then
  begin
    Scale := MapScale;
    if Scale < 1 then Scale := 1;
    MergeCount := 0;
    for K := 0 to OutCount - 1 do
      with TileOcclPool[OutStart + K] do
        if (BoxL + BoxW > OccLeft) and (OccLeft + OccW > BoxL) and
           (BoxT + BoxH > OccTop) and (OccTop + OccH > BoxT) then
        begin
          if MergeCount < 32 then
          begin
            MergeInputs[MergeCount].Sprite := Sprite;
            MergeInputs[MergeCount].RelX := (OccLeft - BoxL) * Scale;
            MergeInputs[MergeCount].RelY := (OccTop - BoxT) * Scale;
            Inc(MergeCount);
          end;
        end;
    if MergeCount > 0 then
      MergedSpr := MAPRENDER.BuildMergedRle(MergeInputs, MergeCount, BoxW * Scale, BoxH * Scale)
    else
      OutCount := 0; { none of the nearby structures actually overlap the padded actor box }
  end;

  A.OcclStart := OutStart;
  A.OcclCount := OutCount;
  A.MergedOccl := MergedSpr;
  A.MergedOrigX := SmallInt(BoxL);
  A.MergedOrigY := SmallInt(BoxT);
  A.MergedW := SmallInt(BoxW);
  A.MergedH := SmallInt(BoxH);

  if TileOcclTable[Slot].Gen <> TileOcclGen then
  begin
    TileOcclTable[Slot].Gen := TileOcclGen;
    TileOcclTable[Slot].Key := Key;
    TileOcclTable[Slot].StartIdx := OutStart;
    TileOcclTable[Slot].Count := OutCount;
    TileOcclTable[Slot].MergedSprite := MergedSpr;
    TileOcclTable[Slot].MergedOrigX := SmallInt(BoxL);
    TileOcclTable[Slot].MergedOrigY := SmallInt(BoxT);
    TileOcclTable[Slot].MergedW := SmallInt(BoxW);
    TileOcclTable[Slot].MergedH := SmallInt(BoxH);
  end;
end;

procedure RebakeAllOcclusions;
var
  I: Integer;
begin
  EnsureTileOcclCacheValid;
  for I := 0 to RenderActorCount - 1 do
    if (RenderActors[I].Kind = MAP.FloatingValueActorKind) or (RenderActors[I].SkipOcclusion <> 0) then
    begin
      RenderActors[I].OcclStart := 0;
      RenderActors[I].OcclCount := 0;
      RenderActors[I].MergedOccl := nil;
    end
    else
      LookupOrBuildTileOcclusions(RenderActors[I]);
  OcclusionsBaked := True;
end;

function ResolveActorSprite(Slot: Word): PRleSprite;
var
  SpriteMetrics: ANIM.PAnimationSpriteMetricsTable absolute MAP.ActorSpriteMetricsTablePtr;
  SprIdx: Word;
  AtlasIdx: Integer;
  CurRleGen: LongWord;
begin
  Result := nil;
  SprIdx := Slots^[Slot].SpriteIndex;
  if SprIdx > 682 then Exit;
  CurRleGen := MAPRENDER.RleGen;
  if ActorSpriteCacheRleGen <> CurRleGen then
  begin
    FillChar(ActorSpriteCache, SizeOf(ActorSpriteCache), 0);
    ActorSpriteCacheRleGen := CurRleGen;
  end;
  Result := ActorSpriteCache[SprIdx];
  if Result <> nil then Exit;
  AtlasIdx := MAPRENDER.SheetIndexToAtlas(SpriteMetrics^[SprIdx].SheetIndex);
  if AtlasIdx < 0 then Exit;
  with SpriteMetrics^[SprIdx] do
    Result := MAPRENDER.GetOrBuildRle(AtlasIdx, 0, SourceX, SourceY, MaskX, MaskY, Width, Height);
  ActorSpriteCache[SprIdx] := Result;
end;

function UpdateToolSprites(ViewChanged: Boolean): Boolean;
var
  CurMouse: TPoint;
  SavedFrame: Byte;
  SavedSlot0: TActorRuntimeStateView;
  SavedPreview: array[1..SizeOf(MAP.ToolPreviewStorage)] of Byte;
  NewCount, I: Integer;
  NewSprites: array[0..MaxToolSprites - 1] of TToolSpriteEntry;
  Spr: PRleSprite;

  procedure AddSlot(Slot: Word);
  begin
    if NewCount >= MaxToolSprites then Exit;
    Spr := ResolveActorSprite(Slot);
    if Spr = nil then Exit;
    with NewSprites[NewCount] do
    begin
      Sprite := Spr;
      Left := SmallInt(Slots^[Slot].ScreenLeft);
      Top := SmallInt(Slots^[Slot].ScreenTop);
      W := SmallInt(Slots^[Slot].ScreenWidth);
      H := SmallInt(Slots^[Slot].ScreenHeight);
    end;
    Inc(NewCount);
  end;

begin
  Result := False;
  if not ToolPreviewActive then
  begin
    if ToolSpriteCount > 0 then
    begin
      ToolSpriteCount := 0;
      LastToolValid := False;
      Result := True;
    end;
    Exit;
  end;

  GetCursorPos(CurMouse);
  if LastToolValid and not ViewChanged and (CurMouse.X = LastToolMouse.X) and
     (CurMouse.Y = LastToolMouse.Y) and (MAP.ActiveMapToolMode = LastToolMode) and
     (LastToolTickSerial = TickSerial) then
    Exit;

  SavedSlot0 := Slots^[0];
  Move(MAP.ToolPreviewStorage, SavedPreview, SizeOf(SavedPreview));
  SavedFrame := MAP.ToolPreviewState.AnimationFrame;
  try
    { Restore pre-increment AnimationFrame so UpdateMapToolPreview uses the current tick's frame. }
    if SavedFrame = 0 then MAP.ToolPreviewState.AnimationFrame := 7
    else MAP.ToolPreviewState.AnimationFrame := SavedFrame - 1;
    EREIGN.UpdateMapToolPreview;

    NewCount := 0;
    if MAP.ToolPreviewState.ActorCount > 0 then
      for I := 1 to MAP.ToolPreviewState.ActorCount do
        AddSlot(Word(I));
    if Slots^[0].Kind <> MAP.EmptyActorKind then
      AddSlot(0);
  finally
    Slots^[0] := SavedSlot0;
    Move(SavedPreview, MAP.ToolPreviewStorage, SizeOf(SavedPreview));
  end;

  LastToolMouse := CurMouse;
  LastToolMode := MAP.ActiveMapToolMode;
  LastToolTickSerial := TickSerial;
  LastToolValid := True;

  if NewCount <> ToolSpriteCount then
    Result := True
  else
    for I := 0 to NewCount - 1 do
      if (NewSprites[I].Sprite <> ToolSprites[I].Sprite) or
         (NewSprites[I].Left <> ToolSprites[I].Left) or
         (NewSprites[I].Top <> ToolSprites[I].Top) then
      begin
        Result := True;
        Break;
      end;

  if Result then
  begin
    ToolSpriteCount := NewCount;
    if NewCount > 0 then
      Move(NewSprites[0], ToolSprites[0], NewCount * SizeOf(TToolSpriteEntry));
  end;
end;

function ShowsNextFrame: Boolean;
var
  Main: THauptschirm;
begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  Result := SmoothFrames and HaveTick and Main.Visible and Main.AnimationsTimer.Enabled and
    not IsIconic(Application.Handle) and (DATEN.ActorProcessingOptions.ActorUpdatesEnabled <> 0) and
    (DATEN.ActorFrameEnabled = 1);
end;

procedure DrawFrame;
var
  Main: THauptschirm;
  RemFix, I, J, Scale, CX, CY, RL, RT, RR, RB, UL, UT, UR, UB: Integer;
  Started: Extended;
  ViewChanged, BackingWasDirty, FullSync, AnyMoved, ActorsChanged, ToolChanged, CursorActive, NeedsRedraw: Boolean;
  BackingRect, OtherCursor: TRect;
  FrameSurf, BackingSurf: PDibSurface;
  FloatText: string;
  Occl: ^TCachedOcclusion;
  Spr: PRleSprite;
begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if InTick or not ShowsNextFrame or not MAPRENDER.MapReady then Exit;
  if LanMatch then LANCURS.ShareCursor(Main.Hauptbild);
  if LanGuest and LANPLAY.GuestTickDue then Main.AnimationsTimerTimer(nil);
  Started := Milliseconds;
  InTick := True;
  try
    Scale := MapScale;
    if Scale < 1 then Scale := 1;
    ViewChanged := not SameView;
    if ViewChanged then
    begin
      DARSTELL.MapRedrawn := True;
      ANIM.CollectAndSortVisibleActors;
      TickFacing := MapFacing;
      TickOriginX := ViewportOriginX;
      TickOriginY := ViewportOriginY;
      TickParity := ViewportParityBias;
      GlideTime := 0;
      Inc(TickSerial);
      RenderActorCount := 0;
      for I := 1 to VisibleActorCount do
      begin
        if RenderActorCount >= MaxRenderActors then Break;
        with RenderActors[RenderActorCount] do
        begin
          Slot := VisibleActorsPtr^[I].ActorIndex;
          Kind := Slots^[Slot].Kind;
          SkipOcclusion := Slots^[Slot].SkipOcclusionAndTileCleanup;
          TileX := SmallInt(Slots^[Slot].TileX);
          TileY := SmallInt(Slots^[Slot].TileY);
          BaseLeft := SmallInt(Slots^[Slot].ScreenLeft);
          BaseTop := SmallInt(Slots^[Slot].ScreenTop);
          BehindX := 0;
          BehindY := 0;
          ScreenW := SmallInt(Slots^[Slot].ScreenWidth);
          ScreenH := SmallInt(Slots^[Slot].ScreenHeight);
          CurLeft := BaseLeft;
          CurTop := BaseTop;
          HasDrawn := False;
          if Kind = MAP.FloatingValueActorKind then
          begin
            Sprite := nil;
            FloatValue := Slots^[Slot].KindSpecificValue;
          end
          else
            Sprite := ResolveActorSprite(Slot);
        end;
        Inc(RenderActorCount);
      end;
      OcclusionsBaked := False;
    end;

    BackingWasDirty := DARSTELL.MapRedrawn or MAPRENDER.HasBackingDirty;
    if BackingWasDirty then
    begin
      MAPRENDER.SyncBackingToFrame(BackingRect, FullSync);
      DARSTELL.MapRedrawn := False;
      PrevRectCount := 0;
      OcclusionsBaked := False;
    end
    else
      FullSync := False;

    if not OcclusionsBaked then RebakeAllOcclusions;

    RemFix := GlideLeftFixed16;
    ActorsChanged := (DrawnTickSerial <> TickSerial);
    AnyMoved := False;
    for I := 0 to RenderActorCount - 1 do
      with RenderActors[I] do
      begin
        CX := BaseLeft + ScaleGlide(BehindX, RemFix);
        CY := BaseTop + ScaleGlide(BehindY, RemFix);
        CurLeft := SmallInt(CX);
        CurTop := SmallInt(CY);
        if (not HasDrawn) or (CX <> LastLeft) or (CY <> LastTop) then
          AnyMoved := True;
      end;

    ToolChanged := UpdateToolSprites(ViewChanged);
    CursorActive := LanMatch;
    NeedsRedraw := BackingWasDirty or ActorsChanged or AnyMoved or ToolChanged or CursorActive or HasLastOtherCursor or DrawsSoon;
    DrawsSoon := False;

    if not NeedsRedraw then
    begin
      PERFVIEW.CountFrame(Milliseconds - Started);
      Exit;
    end;

    FrameSurf := MAPRENDER.FrameSurface;
    BackingSurf := MAPRENDER.BackingSurface;
    PresentRectCount := 0;

    if BackingWasDirty then
    begin
      if not FullSync then AddPresentTRect(BackingRect);
    end
    else
    begin
      { Erase previous dynamic rects from BackingDib -> FrameDib using coalesced non-redundant copies. }
      MAPRENDER.EraseBackingRects(FrameSurf^, BackingSurf^, PrevRects, PrevRectCount);
      for I := 0 to PrevRectCount - 1 do
        if (RenderActorCount = 0) or (I >= RenderActorCount) then
          AddPresentTRect(PrevRects[I]);
      PrevRectCount := 0;
    end;

    { Composite all visible actors and their per-tile cached occlusions in flat 32-bit RAM. }
    for I := 0 to RenderActorCount - 1 do
      with RenderActors[I] do
      begin
        CX := CurLeft * Scale;
        CY := CurTop * Scale;
        if Sprite <> nil then
        begin
          Spr := Sprite;
          if Spr^.MaxX > Spr^.MinX then
          begin
            MAPRENDER.BlitRle(FrameSurf^, CX, CY, Spr);
            RL := CX + Spr^.MinX;
            RT := CY + Spr^.MinY;
            RR := CX + Spr^.MaxX;
            RB := CY + Spr^.MaxY;
            if OcclCount > 0 then
            begin
              if (MergedOccl <> nil) and
                 (CurLeft >= MergedOrigX) and (CurTop >= MergedOrigY) and
                 (CurLeft + ScreenW <= MergedOrigX + MergedW) and
                 (CurTop + ScreenH <= MergedOrigY + MergedH) then
                MAPRENDER.BlitRleClipped(FrameSurf^,
                  MergedOrigX * Scale, MergedOrigY * Scale,
                  MergedOccl, CX, CY, CX + ScreenW * Scale, CY + ScreenH * Scale)
              else
              begin
                Occl := @TileOcclPool[OcclStart];
                for J := 0 to OcclCount - 1 do
                begin
                  { Quick reject in logical coords before calling BlitRleClipped. }
                  if (CurLeft + ScreenW > Occl^.OccLeft) and (Occl^.OccLeft + Occl^.OccW > CurLeft) and
                     (CurTop + ScreenH > Occl^.OccTop) and (Occl^.OccTop + Occl^.OccH > CurTop) then
                    MAPRENDER.BlitRleClipped(FrameSurf^,
                      Occl^.OccLeft * Scale, Occl^.OccTop * Scale,
                      Occl^.Sprite, CX, CY, CX + ScreenW * Scale, CY + ScreenH * Scale);
                  Inc(Occl);
                end;
              end;
              { Occlusions clip to the full actor box, so include that box in erase/present bounds. }
              RL := CX;
              RT := CY;
              RR := CX + ScreenW * Scale;
              RB := CY + ScreenH * Scale;
            end;
            AddPrevRect(RL, RT, RR, RB);
            if not FullSync then
            begin
              if HasDrawn and (LastPhysRect.Left < LastPhysRect.Right) then
              begin
                if LastPhysRect.Left < RL then UL := LastPhysRect.Left else UL := RL;
                if LastPhysRect.Top < RT then UT := LastPhysRect.Top else UT := RT;
                if LastPhysRect.Right > RR then UR := LastPhysRect.Right else UR := RR;
                if LastPhysRect.Bottom > RB then UB := LastPhysRect.Bottom else UB := RB;
                AddPresentRect(UL, UT, UR, UB);
              end
              else
                AddPresentRect(RL, RT, RR, RB);
            end;
            LastPhysRect.Left := RL;
            LastPhysRect.Top := RT;
            LastPhysRect.Right := RR;
            LastPhysRect.Bottom := RB;
          end;
        end
        else if Kind = MAP.FloatingValueActorKind then
        begin
          FloatText := GFX.FormatScaledInteger(FloatValue) + ' ' + MAP.SharedTextPointers.CurrencyTextPtr^;
          MAP.FontCanvasHandle := Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle;
          PLUSTEXT.DrawScaledText(FrameSurf^.DC, MAP.FontCanvasHandle, Scale, GFX.FontTitle,
            CurLeft, CurTop, 100, GFX.TextAlignLeft, False, FloatText,
            TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
          GdiFlush;
          RL := CX - 2 * Scale;
          RT := CY - 2 * Scale;
          RR := (CurLeft + 104) * Scale;
          RB := (CurTop + 26) * Scale;
          AddPrevRect(RL, RT, RR, RB);
          if not FullSync then
          begin
            if HasDrawn and (LastPhysRect.Left < LastPhysRect.Right) then
              AddPresentTRect(LastPhysRect);
            AddPresentRect(RL, RT, RR, RB);
          end;
          LastPhysRect.Left := RL;
          LastPhysRect.Top := RT;
          LastPhysRect.Right := RR;
          LastPhysRect.Bottom := RB;
        end;
        LastLeft := CurLeft;
        LastTop := CurTop;
        HasDrawn := True;
      end;

    { Composite tool preview sprites in flat 32-bit RAM. }
    for I := 0 to ToolSpriteCount - 1 do
      with ToolSprites[I] do
      begin
        CX := Left * Scale;
        CY := Top * Scale;
        MAPRENDER.BlitRle(FrameSurf^, CX, CY, Sprite);
        RL := CX + Sprite^.MinX;
        RT := CY + Sprite^.MinY;
        RR := CX + Sprite^.MaxX;
        RB := CY + Sprite^.MaxY;
        AddPrevRect(RL, RT, RR, RB);
        if not FullSync then AddPresentRect(RL, RT, RR, RB);
      end;

    { Composite LAN remote cursor if active. }
    HasLastOtherCursor := False;
    if CursorActive then
    begin
      LANCURS.DrawOtherCursor(Main.Hauptbild, OtherCursor);
      if not IsRectEmpty(OtherCursor) then
      begin
        HasLastOtherCursor := True;
        LastOtherCursorRect := OtherCursor;
        AddPrevRect(OtherCursor.Left, OtherCursor.Top, OtherCursor.Right, OtherCursor.Bottom);
        if not FullSync then AddPresentTRect(OtherCursor);
      end;
    end;

    DrawnTickSerial := TickSerial;
    MAPRENDER.MarkFrameValid;
    MAPRENDER.PresentDirtyRects(Main.Handle, Main.Hauptbild.Left, Main.Hauptbild.Top,
      Main.Hauptbild.Width, Main.Hauptbild.Height, PresentRects, PresentRectCount, FullSync);
    PERFVIEW.CountFrame(Milliseconds - Started);
  finally
    InTick := False;
  end;
end;

function SmoothFrames: Boolean;
begin
  Result := (FrameLimit = 0) or (FrameLimit > OriginalRate);
end;

procedure BeginTick;
begin
  InTick := True;
end;

{ Snapshots only the currently visible actors (not all 2,000 slots), computes glide offsets
  against their previous tick positions, resolves RLE sprites, and attaches cached occlusions. }
procedure TakePositions(Glide: Extended);
var
  I, N, BX, BY, NewLeft, NewTop: Integer;
  Slot: Word;
  Remaining: Extended;
  OldGen, NewGen: LongWord;
  Moved, Comparable, SameActorOrder, NeedRebake: Boolean;
  KindVal: Byte;
  RemFix: Integer;
  NowMs: Extended;
begin
  NowMs := Milliseconds;
  if GlideTime <= 0 then RemFix := 0
  else
  begin
    Remaining := 1.0 - (NowMs - GlideStart) / GlideTime;
    if Remaining <= 0 then RemFix := 0
    else if Remaining >= 1.0 then RemFix := 65536
    else RemFix := Trunc(Remaining * 65536.0 + 0.5);
  end;
  Comparable := SameView;
  if not Comparable then DARSTELL.MapRedrawn := True;

  OldGen := PosGen;
  Inc(PosGen);
  if PosGen = 0 then
  begin
    FillChar(PrevPos, SizeOf(PrevPos), 0);
    PosGen := 1;
    OldGen := 0;
  end;
  NewGen := PosGen;

  Moved := False;
  N := VisibleActorCount;
  if N > MaxRenderActors then N := MaxRenderActors;

  SameActorOrder := (N = RenderActorCount) and Comparable;
  NeedRebake := (not OcclusionsBaked) or (not SameActorOrder);
  if N <> RenderActorCount then Moved := True;

  if ActorSpriteCacheRleGen <> MAPRENDER.RleGen then
  begin
    FillChar(ActorSpriteCache, SizeOf(ActorSpriteCache), 0);
    ActorSpriteCacheRleGen := MAPRENDER.RleGen;
  end;

  for I := 1 to N do
  begin
    Slot := VisibleActorsPtr^[I].ActorIndex;
    KindVal := Slots^[Slot].Kind;
    NewLeft := SmallInt(Slots^[Slot].ScreenLeft);
    NewTop := SmallInt(Slots^[Slot].ScreenTop);
    if (PrevPos[Slot].Gen <> OldGen) or (PrevPos[Slot].Kind <> KindVal) or
       (PrevPos[Slot].Left <> NewLeft) or (PrevPos[Slot].Top <> NewTop) then
      Moved := True;
    if SameActorOrder then
    begin
      if (RenderActors[I - 1].Slot <> Slot) then
      begin
        SameActorOrder := False;
        NeedRebake := True;
      end
      else if (RenderActors[I - 1].TileX <> SmallInt(Slots^[Slot].TileX)) or
              (RenderActors[I - 1].TileY <> SmallInt(Slots^[Slot].TileY)) or
              (RenderActors[I - 1].Kind <> KindVal) or
              (RenderActors[I - 1].SkipOcclusion <> Slots^[Slot].SkipOcclusionAndTileCleanup) then
        NeedRebake := True;
    end;
  end;

  for I := 1 to N do
  begin
    Slot := VisibleActorsPtr^[I].ActorIndex;
    KindVal := Slots^[Slot].Kind;
    NewLeft := SmallInt(Slots^[Slot].ScreenLeft);
    NewTop := SmallInt(Slots^[Slot].ScreenTop);
    BX := 0;
    BY := 0;
    if Moved and Comparable and (PrevPos[Slot].Gen = OldGen) and (PrevPos[Slot].Kind = KindVal) then
    begin
      BX := PrevPos[Slot].Left + ScaleGlide(PrevPos[Slot].BehindX, RemFix) - NewLeft;
      BY := PrevPos[Slot].Top + ScaleGlide(PrevPos[Slot].BehindY, RemFix) - NewTop;
      if (Abs(BX) > LongestGlide) or (Abs(BY) > LongestGlide) then
      begin
        BX := 0;
        BY := 0;
      end;
    end
    else if (not Moved) and Comparable and (PrevPos[Slot].Gen = OldGen) and (PrevPos[Slot].Kind = KindVal) then
    begin
      BX := PrevPos[Slot].BehindX;
      BY := PrevPos[Slot].BehindY;
    end;

    with RenderActors[I - 1] do
    begin
      Slot := VisibleActorsPtr^[I].ActorIndex;
      Kind := KindVal;
      SkipOcclusion := Slots^[Slot].SkipOcclusionAndTileCleanup;
      TileX := SmallInt(Slots^[Slot].TileX);
      TileY := SmallInt(Slots^[Slot].TileY);
      BaseLeft := SmallInt(NewLeft);
      BaseTop := SmallInt(NewTop);
      BehindX := SmallInt(BX);
      BehindY := SmallInt(BY);
      ScreenW := SmallInt(Slots^[Slot].ScreenWidth);
      ScreenH := SmallInt(Slots^[Slot].ScreenHeight);
      if not SameActorOrder then
      begin
        HasDrawn := False;
        LastPhysRect := Rect(0, 0, 0, 0);
      end;
      if KindVal = MAP.FloatingValueActorKind then
      begin
        Sprite := nil;
        FloatValue := Slots^[Slot].KindSpecificValue;
      end
      else if (Slots^[Slot].SpriteIndex <= 682) and (ActorSpriteCache[Slots^[Slot].SpriteIndex] <> nil) then
        Sprite := ActorSpriteCache[Slots^[Slot].SpriteIndex]
      else
        Sprite := ResolveActorSprite(Slot);
    end;

    PrevPos[Slot].Gen := NewGen;
    PrevPos[Slot].Kind := KindVal;
    PrevPos[Slot].Left := SmallInt(NewLeft);
    PrevPos[Slot].Top := SmallInt(NewTop);
    PrevPos[Slot].BehindX := SmallInt(BX);
    PrevPos[Slot].BehindY := SmallInt(BY);
  end;

  RenderActorCount := N;
  if Moved and Comparable then
  begin
    GlideStart := NowMs;
    GlideTime := Glide;
  end
  else if Moved then
    GlideTime := 0;

  TickFacing := MapFacing;
  TickOriginX := ViewportOriginX;
  TickOriginY := ViewportOriginY;
  TickParity := ViewportParityBias;
  Inc(TickSerial);
  if NeedRebake then OcclusionsBaked := False;
  HaveTick := True;

  if Driver = nil then Driver := TFrameDriver.Create;
  Driver.EnsureInstalled;
end;

procedure EndTick;
begin
  InTick := False;
  if not SmoothFrames then Exit;
  if LanGuest then TakePositions(LANPLAY.GuestTickLeft)
  else TakePositions(THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Interval);
end;

function IsBusy: Boolean;
begin
  Result := InTick;
end;

procedure MoveFigures;
begin
  if InTick or not ShowsNextFrame then Exit;
  ANIM.CollectAndSortVisibleActors;
  EndTick;
end;

procedure DrawSoon;
begin
  DrawsSoon := True;
end;

constructor TFrameDriver.Create;
var
  ScreenDC: HDC;
  Rate: Integer;
begin
  inherited Create;
  QueryPerformanceFrequency(ClockRate);
  ScreenDC := GetDC(0);
  Rate := GetDeviceCaps(ScreenDC, VREFRESH);
  ReleaseDC(0, ScreenDC);
  if Rate < 2 then Rate := FallbackRefreshRate;
  RefreshPeriod := ClockRate div Rate;
  Period := 0;
  if FrameLimit > 0 then Period := ClockRate div FrameLimit;
  if VSync then
  begin
    if Period < RefreshPeriod then Period := RefreshPeriod;
    FDwmModule := LoadLibrary('dwmapi.dll');
    if FDwmModule <> 0 then @Flush := GetProcAddress(FDwmModule, 'DwmFlush');
  end;
  if Period > 0 then
  begin
    timeBeginPeriod(1);
    TimerPeriodSet := True;
  end;
  Due := Clock;
end;

destructor TFrameDriver.Destroy;
begin
  if Installed then
  begin
    Application.OnIdle := PrevOnIdle;
    Installed := False;
  end;
  if TimerPeriodSet then
  begin
    timeEndPeriod(1);
    TimerPeriodSet := False;
  end;
  if FDwmModule <> 0 then
  begin
    FreeLibrary(FDwmModule);
    FDwmModule := 0;
  end;
  inherited Destroy;
end;

procedure TFrameDriver.EnsureInstalled;
begin
  if Installed then Exit;
  PrevOnIdle := Application.OnIdle;
  Application.OnIdle := OnIdle;
  Installed := True;
end;

procedure TFrameDriver.OnIdle(Sender: TObject; var Done: Boolean);
const
  MinFlushDeltaDivisor = 10000;
var
  NowTicks, StartedFlush, RemainTicks: Int64;
  WaitMs: DWORD;
  DummyHandle: THandle;
begin
  if Assigned(PrevOnIdle) then PrevOnIdle(Sender, Done);
  if InTick or not ShowsNextFrame then
  begin
    Done := True;
    Exit;
  end;

  { Uncapped mode: draw immediately and return Done=False so the message loop stays responsive
    with zero thread switching and zero kernel Sleep(1) overhead. }
  if (Period = 0) and not VSync then
  begin
    DrawFrame;
    Done := False;
    Exit;
  end;

  NowTicks := Clock;
  if DrawsSoon then
  begin
    DrawFrame;
    Due := Clock + Period;
    Done := False;
    Exit;
  end;

  if NowTicks < Due then
  begin
    if Assigned(Flush) and (Due - NowTicks <= RefreshPeriod) then
    begin
      StartedFlush := NowTicks;
      if (Flush <> S_OK) or (Clock - StartedFlush < ClockRate div MinFlushDeltaDivisor) then
        @Flush := nil;
    end
    else
    begin
      RemainTicks := Due - NowTicks;
      WaitMs := DWORD((RemainTicks * 1000) div ClockRate);
      if WaitMs > 1 then
      begin
        DummyHandle := 0;
        MsgWaitForMultipleObjects(0, DummyHandle, False, WaitMs - 1, QS_ALLINPUT);
      end
      else
        Sleep(0);
    end;
    Done := False;
    Exit;
  end;

  Inc(Due, Period);
  if Due < NowTicks then Due := NowTicks + Period;
  DrawFrame;
  Done := False;
end;

initialization
finalization
  FreeAndNil(Driver);
end.
