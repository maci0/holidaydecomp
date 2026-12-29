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
uses Windows, Classes, Forms, Graphics, MMSystem, SysUtils,
  ANIM, DARSTELL, DATEN, DUMMY, EREIGN, GFX, MAPRENDER, PLUSTEXT, PLUSVIEW,
  LANCURS, LANPLAY, MAP, PERFVIEW, SCHIRM;

const
  OriginalRate = 10;
  FallbackRefreshRate = 60;
  LongestGlide = 96; { logical pixels in one tick; anything further is a new place }
  FirstFigure = LastReservedActorSlot + 1;
  MaxRenderActors = LastActorSlotIndex - FirstFigure + 1;
  LastActorSpriteIndex = High(ANIM.TAnimationSpriteMetricsTable);

  MaxCachedOcclusions = 16384;
  OcclPoolHeadroom = 64;
  TileOcclTableBits = 11;
  TileOcclTableSize = 1 shl TileOcclTableBits;
  TileOcclTableMask = TileOcclTableSize - 1;
  TileOcclMaxEntries = (TileOcclTableSize * 3) div 4;
  TileOcclHashShift = 32 - TileOcclTableBits;
  KnuthHashMultiplier = LongWord($9E3779B1);
  TileKeyYShift = 9;
  TileKeyModeShift = 18;
  OcclModeNormal = 0;
  OcclModeRoadTraffic = 1;
  OcclModeDisco = 2;

  MaxFoundationOcclIdx = 2;
  FirstForegroundOcclIdx = 1;
  LastOcclOffsetIdx = 29;
  FirstNonStructureTileKind = 254;
  MaxMergeInputs = 32;
  OcclMergePad = 16; { logical pixels around actor base box for glide headroom }

  FloorDivBias = 1000;
  FloorDivHalfBias = 500;
  Facing2ColOrigin = 10;
  Facing2RowOrigin = 26;
  Facing3ColOrigin = 13;
  Facing1RowOrigin = 19;
  TileFullWidth = 64;
  TileHalfWidth = 32;
  TileHalfHeight = 16;
  ElevationStepPx = 9;
  SpriteBaseYOffset = 25;

  GlideFixedShift = 16;
  GlideFixedOne = 1 shl GlideFixedShift;
  GlideFixedHalf = GlideFixedOne shr 1;

  MaxToolSprites = 32;
  LastToolPreviewFrame = 7;
  FloatTextWidth = 100;
  FloatTextPad = 2;
  FloatTextBoxW = 104;
  FloatTextBoxH = 26;
  MaxDirtyRects = 2560;
  MsPerSecond = 1000;

type
  TCachedOcclusion = record
    Sprite: PRleSprite;
    OccLeft, OccTop: SmallInt; { logical coords }
    OccW, OccH: SmallInt;
  end;

  TTileOcclEntry = record
    Gen: LongWord;
    Key: LongWord; { packed (ModeFlags shl TileKeyModeShift) or (TileY shl TileKeyYShift) or TileX }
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

  ActorSpriteCache: array[0..LastActorSpriteIndex] of PRleSprite;
  ActorSpriteCacheRleGen: LongWord;

  RenderActors: array[0..MaxRenderActors - 1] of TRenderActor;
  RenderActorCount: Integer;
  ActorsPreserved: Boolean;

  { Per-tile occlusion cache, invalidated only when map view or static geometry changes. }
  TileOcclTable: array[0..TileOcclTableMask] of TTileOcclEntry;
  TileOcclPool: array[0..MaxCachedOcclusions - 1] of TCachedOcclusion;
  TileOcclPoolCount, TileOcclEntryCount: Integer;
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
  LastToolTickSerial, LastToolRleGen: LongWord;
  LastToolValid: Boolean;

  PrevRects: array[0..MaxDirtyRects - 1] of TRect;
  PrevRectCount: Integer;
  PrevActorRectCount: Integer;
  PresentRects: array[0..MaxDirtyRects - 1] of TRect;
  PresentRectCount: Integer;
  HasLastOtherCursor: Boolean;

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

function GlideLeftFixed16(NowMs: Extended): Integer;
var
  Rem: Extended;
begin
  if GlideTime <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  Rem := 1.0 - (NowMs - GlideStart) / GlideTime;
  if Rem <= 0 then Result := 0
  else if Rem >= 1.0 then Result := GlideFixedOne
  else Result := Trunc(Rem * GlideFixedOne + 0.5);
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
  if Prod >= 0 then Result := (Prod + GlideFixedHalf) shr GlideFixedShift
  else Result := -((-Prod + GlideFixedHalf) shr GlideFixedShift);
end;

procedure AddPrevRect(L, T, R, B: Integer; var Overflow: Boolean);
begin
  if (L >= R) or (T >= B) then Exit;
  if PrevRectCount >= MaxDirtyRects then
  begin
    Overflow := True;
    Exit;
  end;
  PrevRects[PrevRectCount].Left := L;
  PrevRects[PrevRectCount].Top := T;
  PrevRects[PrevRectCount].Right := R;
  PrevRects[PrevRectCount].Bottom := B;
  Inc(PrevRectCount);
end;

procedure AddPresentRect(L, T, R, B: Integer; var Overflow: Boolean);
begin
  if (L >= R) or (T >= B) then Exit;
  if PresentRectCount >= MaxDirtyRects then
  begin
    Overflow := True;
    Exit;
  end;
  PresentRects[PresentRectCount].Left := L;
  PresentRects[PresentRectCount].Top := T;
  PresentRects[PresentRectCount].Right := R;
  PresentRects[PresentRectCount].Bottom := B;
  Inc(PresentRectCount);
end;

procedure AddPresentTRect(const R: TRect; var Overflow: Boolean);
begin
  AddPresentRect(R.Left, R.Top, R.Right, R.Bottom, Overflow);
end;

procedure EnsureActorSpriteCacheValid;
var
  CurRleGen: LongWord;
begin
  CurRleGen := MAPRENDER.RleGen;
  if ActorSpriteCacheRleGen <> CurRleGen then
  begin
    FillChar(ActorSpriteCache, SizeOf(ActorSpriteCache), 0);
    ActorSpriteCacheRleGen := CurRleGen;
  end;
end;

function ResolveActorSprite(SlotIndex: Word): PRleSprite;
var
  SpriteMetrics: ANIM.PAnimationSpriteMetricsTable absolute MAP.ActorSpriteMetricsTablePtr;
  SprIdx: Word;
  AtlasIdx: Integer;
begin
  Result := nil;
  SprIdx := Slots^[SlotIndex].SpriteIndex;
  if SprIdx > LastActorSpriteIndex then Exit;
  EnsureActorSpriteCacheValid;
  Result := ActorSpriteCache[SprIdx];
  if Result <> nil then Exit;
  AtlasIdx := MAPRENDER.SheetIndexToAtlas(SpriteMetrics^[SprIdx].SheetIndex);
  if AtlasIdx < 0 then Exit;
  with SpriteMetrics^[SprIdx] do
    Result := MAPRENDER.GetOrBuildRle(AtlasIdx, RleOpXor, SourceX, SourceY, MaskX, MaskY, Width, Height);
  EnsureActorSpriteCacheValid;
  ActorSpriteCache[SprIdx] := Result;
end;

procedure PopulateRenderActor(var Actor: TRenderActor; SlotIndex: Word; NewLeft, NewTop, BX, BY: Integer;
  PreserveDrawState: Boolean);
var
  KindVal: Byte;
  SprIdx: Word;
begin
  KindVal := Slots^[SlotIndex].Kind;
  Actor.Slot := SlotIndex;
  Actor.Kind := KindVal;
  Actor.SkipOcclusion := Slots^[SlotIndex].SkipOcclusionAndTileCleanup;
  Actor.TileX := SmallInt(Slots^[SlotIndex].TileX);
  Actor.TileY := SmallInt(Slots^[SlotIndex].TileY);
  Actor.BaseLeft := SmallInt(NewLeft);
  Actor.BaseTop := SmallInt(NewTop);
  Actor.BehindX := SmallInt(BX);
  Actor.BehindY := SmallInt(BY);
  Actor.ScreenW := SmallInt(Slots^[SlotIndex].ScreenWidth);
  Actor.ScreenH := SmallInt(Slots^[SlotIndex].ScreenHeight);
  if not PreserveDrawState then
  begin
    Actor.HasDrawn := False;
    Actor.LastPhysRect := Rect(0, 0, 0, 0);
  end;
  if KindVal = MAP.FloatingValueActorKind then
  begin
    Actor.Sprite := nil;
    Actor.FloatValue := Slots^[SlotIndex].KindSpecificValue;
  end
  else
  begin
    SprIdx := Slots^[SlotIndex].SpriteIndex;
    if (SprIdx <= LastActorSpriteIndex) and (ActorSpriteCache[SprIdx] <> nil) then
      Actor.Sprite := ActorSpriteCache[SprIdx]
    else
      Actor.Sprite := ResolveActorSprite(SlotIndex);
  end;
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
     (TileOcclRleGen <> CurRleGen) or
     (TileOcclPoolCount > MaxCachedOcclusions - OcclPoolHeadroom) or
     (TileOcclEntryCount >= TileOcclMaxEntries) then
  begin
    MAPRENDER.ResetMergedRleArena;
    Inc(TileOcclGen);
    if TileOcclGen = 0 then
    begin
      FillChar(TileOcclTable, SizeOf(TileOcclTable), 0);
      TileOcclGen := 1;
    end;
    TileOcclPoolCount := 0;
    TileOcclEntryCount := 0;
    TileOcclFacing := MapFacing;
    TileOcclOriginX := ViewportOriginX;
    TileOcclOriginY := ViewportOriginY;
    TileOcclParity := ViewportParityBias;
    TileOcclBackingGen := CurBackGen;
    TileOcclRleGen := CurRleGen;
  end;
end;

procedure LookupOrBuildTileOcclusions(var A: TRenderActor);
var
  ModeFlags: LongWord;
  Key, TableSlot, StartSlot: LongWord;
  ProjectedColumn, ProjectedRow, OcclusionIndex, SampleX, SampleY: Integer;
  OccKind, Frame: Byte;
  Pattern, DrawH, DrawW, CalcLeft, CalcTop, HeightVal, AtlasIdx: Integer;
  OutStart, OutCount: Word;
  Spr, MergedSpr: PRleSprite;
  MergeInputs: array[0..MaxMergeInputs - 1] of TOcclInput;
  MergeCount, BoxL, BoxT, BoxW, BoxH, Scale, K: Integer;

  procedure CalcOcclusionPos(OccIdx, ShiftX, Lift, CellHeight: Integer; out LeftPx, TopPx: Integer);
  var
    BaseY, Elevation: Integer;
  begin
    case DATEN.MapFacing of
      0:
        begin
          LeftPx := ProjectedColumn * TileFullWidth +
            (ANIM.OcclusionTileOffsets[0, OccIdx].GridX + (ProjectedRow and 1)) * TileHalfWidth +
            ShiftX + Integer(MAP.ViewportParityBias) * TileHalfWidth;
          BaseY := (ANIM.OcclusionTileOffsets[0, OccIdx].GridY + ProjectedRow) * TileHalfHeight;
        end;
      2:
        begin
          LeftPx := ProjectedColumn * TileFullWidth +
            (ANIM.OcclusionTileOffsets[2, OccIdx].GridX - (ProjectedRow and 1)) * TileHalfWidth +
            ShiftX - Integer(MAP.ViewportParityBias) * TileHalfWidth;
          BaseY := (ANIM.OcclusionTileOffsets[2, OccIdx].GridY + ProjectedRow) * TileHalfHeight;
        end;
      3:
        begin
          LeftPx := ProjectedColumn * TileFullWidth +
            (ANIM.OcclusionTileOffsets[3, OccIdx].GridX - (ProjectedRow and 1)) * TileHalfWidth + ShiftX;
          BaseY := (ANIM.OcclusionTileOffsets[3, OccIdx].GridY + ProjectedRow + Integer(MAP.ViewportParityBias)) * TileHalfHeight;
        end;
      1:
        begin
          LeftPx := ProjectedColumn * TileFullWidth +
            (ANIM.OcclusionTileOffsets[1, OccIdx].GridX + (1 - (ProjectedRow and 1))) * TileHalfWidth + ShiftX;
          BaseY := (ANIM.OcclusionTileOffsets[1, OccIdx].GridY + ProjectedRow + (1 - Integer(MAP.ViewportParityBias))) *
            TileHalfHeight;
        end;
    else
      begin
        LeftPx := 0;
        BaseY := 0;
      end;
    end;
    Elevation := (CellHeight - 1) * ElevationStepPx + Lift;
    TopPx := BaseY - Elevation - SpriteBaseYOffset;
  end;

  procedure AppendOcclusion(OccSprite: PRleSprite; LeftPx, TopPx, WidthPx, HeightPx: Integer);
  begin
    if (OccSprite = nil) or (OccSprite^.MaxX <= OccSprite^.MinX) then Exit;
    if TileOcclPoolCount >= MaxCachedOcclusions then Exit;
    TileOcclPool[TileOcclPoolCount].Sprite := OccSprite;
    TileOcclPool[TileOcclPoolCount].OccLeft := SmallInt(LeftPx);
    TileOcclPool[TileOcclPoolCount].OccTop := SmallInt(TopPx);
    TileOcclPool[TileOcclPoolCount].OccW := SmallInt(WidthPx);
    TileOcclPool[TileOcclPoolCount].OccH := SmallInt(HeightPx);
    Inc(TileOcclPoolCount);
    Inc(OutCount);
  end;

begin
  A.OcclStart := 0;
  A.OcclCount := 0;
  A.MergedOccl := nil;
  if (A.TileX < 0) or (A.TileY < 0) or (A.TileX > MAP.LastMapTileIndex) or (A.TileY > MAP.LastMapTileIndex) then Exit;

  if A.Kind = MAP.DiscoActorKind then ModeFlags := OcclModeDisco
  else if (A.Kind >= MAP.FirstRoadTrafficActorKind) and (A.Kind <= MAP.LastRoadTrafficActorKind) then
    ModeFlags := OcclModeRoadTraffic
  else ModeFlags := OcclModeNormal;

  Key := (ModeFlags shl TileKeyModeShift) or (LongWord(A.TileY) shl TileKeyYShift) or LongWord(A.TileX);
{$IFOPT Q+}{$DEFINE FRAMES_RESTORE_Q}{$Q-}{$ENDIF}
  TableSlot := ((Key * KnuthHashMultiplier) shr TileOcclHashShift) and TileOcclTableMask;
{$IFDEF FRAMES_RESTORE_Q}{$UNDEF FRAMES_RESTORE_Q}{$Q+}{$ENDIF}
  StartSlot := TableSlot;
  repeat
    if TileOcclTable[TableSlot].Gen <> TileOcclGen then Break;
    if TileOcclTable[TableSlot].Key = Key then
    begin
      A.OcclStart := TileOcclTable[TableSlot].StartIdx;
      A.OcclCount := TileOcclTable[TableSlot].Count;
      A.MergedOccl := TileOcclTable[TableSlot].MergedSprite;
      A.MergedOrigX := TileOcclTable[TableSlot].MergedOrigX;
      A.MergedOrigY := TileOcclTable[TableSlot].MergedOrigY;
      A.MergedW := TileOcclTable[TableSlot].MergedW;
      A.MergedH := TileOcclTable[TableSlot].MergedH;
      Exit;
    end;
    TableSlot := (TableSlot + 1) and TileOcclTableMask;
  until TableSlot = StartSlot;

  OutStart := Word(TileOcclPoolCount);
  OutCount := 0;
  case DATEN.MapFacing of
    0:
      begin
        ProjectedColumn := ((A.TileX - MAP.ViewportOriginXSigned) - (A.TileY - MAP.ViewportOriginYSigned) +
          FloorDivBias) div 2 - FloorDivHalfBias;
        ProjectedRow := (A.TileY - MAP.ViewportOriginYSigned) + (A.TileX - MAP.ViewportOriginXSigned);
      end;
    2:
      begin
        ProjectedColumn := Facing2ColOrigin - (((A.TileX - MAP.ViewportOriginXSigned) -
          (A.TileY - MAP.ViewportOriginYSigned) + FloorDivBias) div 2 - FloorDivHalfBias);
        ProjectedRow := Facing2RowOrigin - ((A.TileY - MAP.ViewportOriginYSigned) +
          (A.TileX - MAP.ViewportOriginXSigned));
      end;
    3:
      begin
        ProjectedColumn := Facing3ColOrigin - (((A.TileX - MAP.ViewportOriginXSigned) +
          (A.TileY - MAP.ViewportOriginYSigned) + FloorDivBias) div 2 - FloorDivHalfBias);
        ProjectedRow := (A.TileX - MAP.ViewportOriginXSigned) - (A.TileY - MAP.ViewportOriginYSigned);
      end;
    1:
      begin
        ProjectedColumn := ((A.TileX - MAP.ViewportOriginXSigned) + (A.TileY - MAP.ViewportOriginYSigned) +
          FloorDivBias) div 2 - FloorDivHalfBias;
        ProjectedRow := Facing1RowOrigin - ((A.TileX - MAP.ViewportOriginXSigned) -
          (A.TileY - MAP.ViewportOriginYSigned));
      end;
  else
    Exit;
  end;
  Inc(ProjectedColumn, HDColumnInset div 2);
  Inc(ProjectedRow, HDRowInset);

  { Pass 1: sloped foundation tiles (offsets 0..2), matching ANIM.DrawSceneSprite. }
  if ModeFlags <> OcclModeDisco then
    for OcclusionIndex := 0 to MaxFoundationOcclIdx do
    begin
      if TileOcclPoolCount >= MaxCachedOcclusions then Break;
      SampleX := ANIM.OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileX + A.TileX;
      SampleY := ANIM.OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileY + A.TileY;
      if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and (SampleY < MAP.LastMapTileIndex) then
      begin
        OccKind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
        if OccKind < FirstNonStructureTileKind then
        begin
          Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@OccKind)^,
            DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
          Pattern := MAP.TileRenderDefinitionsPtr^[OccKind].FirstObjectIndex +
            Frame mod MAP.TileRenderDefinitionsPtr^[OccKind].FramePeriod;
          if (DUMMY.ReadBoundedTerrainSlopeKind(SampleX, SampleY) <> FlatTerrainSlopeKind) and
             (MAP.BuildingPositionsPtr^[Pattern].Behind = 1) then
          begin
            HeightVal := GFX.GetMaxCellHeight(SampleX, SampleY);
            DrawW := DATEN.ConstructionPreviewSprites.Width;
            DrawH := DATEN.ConstructionPreviewSprites.Height;
            CalcOcclusionPos(OcclusionIndex, DATEN.ConstructionPreviewSprites.OffsetX,
              DATEN.ConstructionPreviewSprites.HeightBias, HeightVal, CalcLeft, CalcTop);
            Spr := MAPRENDER.GetOrBuildRle(Ord(House1MapAtlas), RleOpXor,
              DATEN.ConstructionPreviewSprites.SourceX, DATEN.ConstructionPreviewSprites.SourceY,
              DATEN.ConstructionPreviewSprites.MaskX, DATEN.ConstructionPreviewSprites.MaskY, DrawW, DrawH);
            AppendOcclusion(Spr, CalcLeft, CalcTop, DrawW, DrawH);
          end;
        end;
      end;
    end;

  { Pass 2: foreground buildings and trees (offsets 1..29), matching ANIM.DrawSceneSprite. }
  for OcclusionIndex := FirstForegroundOcclIdx to LastOcclOffsetIdx do
  begin
    if TileOcclPoolCount >= MaxCachedOcclusions then Break;
    SampleX := ANIM.OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileX + A.TileX;
    SampleY := ANIM.OcclusionTileOffsets[DATEN.MapFacing, OcclusionIndex].TileY + A.TileY;
    if (SampleX > 0) and (SampleX < MAP.LastMapTileIndex) and (SampleY > 0) and (SampleY < MAP.LastMapTileIndex) then
    begin
      OccKind := DUMMY.ReadBoundedStructureTileKind(SampleX, SampleY);
      if OccKind < FirstNonStructureTileKind then
      begin
        Frame := DARSTELL.RotateTileKindAndFrame(DARSTELL.PTileKindView(@OccKind)^,
          DUMMY.ReadBoundedTileVisualVariant(SampleX, SampleY));
        Pattern := MAP.TileRenderDefinitionsPtr^[OccKind].FirstObjectIndex +
          Frame mod MAP.TileRenderDefinitionsPtr^[OccKind].FramePeriod;
        if (MAP.BuildingPositionsPtr^[Pattern].Occlusion <> 1) and
           not ((ModeFlags = OcclModeRoadTraffic) and (MAP.BuildingPositionsPtr^[Pattern].Occlusion = 2)) then
        begin
          HeightVal := GFX.GetMaxCellHeight(SampleX, SampleY);
          DrawW := MAP.BuildingPositionsPtr^[Pattern].Width;
          DrawH := MAP.BuildingPositionsPtr^[Pattern].Height;
          CalcOcclusionPos(OcclusionIndex, MAP.BuildingPositionsPtr^[Pattern].ShiftX,
            MAP.BuildingPositionsPtr^[Pattern].Lift, HeightVal, CalcLeft, CalcTop);
          AtlasIdx := MAPRENDER.SheetIndexToAtlas(MAP.TileRenderDefinitionsPtr^[OccKind].ObjectSheetIndex);
          if AtlasIdx >= 0 then
          begin
            Spr := MAPRENDER.GetOrBuildRle(AtlasIdx, RleOpXor,
              MAP.BuildingPositionsPtr^[Pattern].XorX, MAP.BuildingPositionsPtr^[Pattern].XorY,
              MAP.BuildingPositionsPtr^[Pattern].AndX, MAP.BuildingPositionsPtr^[Pattern].AndY, DrawW, DrawH);
            AppendOcclusion(Spr, CalcLeft, CalcTop, DrawW, DrawH);
          end;
        end;
      end;
    end;
  end;

  { Pre-merge all overlapping occlusions for this tile into one zero-overdraw RLE sprite.
    Keep OutCount intact in TileOcclTable even when MergeCount = 0 so a second actor on
    the same tile with a different offset still tests TileOcclPool. }
  MergedSpr := nil;
  BoxL := A.BaseLeft - OcclMergePad;
  BoxT := A.BaseTop - OcclMergePad;
  BoxW := A.ScreenW + OcclMergePad * 2;
  BoxH := A.ScreenH + OcclMergePad * 2;
  if OutCount > 0 then
  begin
    Scale := MAPRENDER.EffectiveMapScale;
    MergeCount := 0;
    for K := 0 to OutCount - 1 do
      with TileOcclPool[OutStart + K] do
        if (BoxL + BoxW > OccLeft) and (OccLeft + OccW > BoxL) and
           (BoxT + BoxH > OccTop) and (OccTop + OccH > BoxT) then
          if MergeCount < MaxMergeInputs then
          begin
            MergeInputs[MergeCount].Sprite := Sprite;
            MergeInputs[MergeCount].RelX := (OccLeft - BoxL) * Scale;
            MergeInputs[MergeCount].RelY := (OccTop - BoxT) * Scale;
            Inc(MergeCount);
          end;
    if MergeCount > 0 then
      MergedSpr := MAPRENDER.BuildMergedRle(MergeInputs, MergeCount, BoxW * Scale, BoxH * Scale);
  end;

  A.OcclStart := OutStart;
  A.OcclCount := OutCount;
  A.MergedOccl := MergedSpr;
  A.MergedOrigX := SmallInt(BoxL);
  A.MergedOrigY := SmallInt(BoxT);
  A.MergedW := SmallInt(BoxW);
  A.MergedH := SmallInt(BoxH);

  if TileOcclTable[TableSlot].Gen <> TileOcclGen then
  begin
    TileOcclTable[TableSlot].Gen := TileOcclGen;
    TileOcclTable[TableSlot].Key := Key;
    TileOcclTable[TableSlot].StartIdx := OutStart;
    TileOcclTable[TableSlot].Count := OutCount;
    TileOcclTable[TableSlot].MergedSprite := MergedSpr;
    TileOcclTable[TableSlot].MergedOrigX := SmallInt(BoxL);
    TileOcclTable[TableSlot].MergedOrigY := SmallInt(BoxT);
    TileOcclTable[TableSlot].MergedW := SmallInt(BoxW);
    TileOcclTable[TableSlot].MergedH := SmallInt(BoxH);
    Inc(TileOcclEntryCount);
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

procedure RefreshActorSpritesAfterRleReset;
var
  I: Integer;
begin
  EnsureActorSpriteCacheValid;
  for I := 0 to RenderActorCount - 1 do
    if RenderActors[I].Kind <> MAP.FloatingValueActorKind then
      RenderActors[I].Sprite := ResolveActorSprite(RenderActors[I].Slot);
end;

function UpdateToolSprites(ViewChanged: Boolean): Boolean;
var
  CurMouse: TPoint;
  SavedFrame: Byte;
  SavedSlot0: TActorRuntimeStateView;
  SavedPreview: array[1..SizeOf(MAP.ToolPreviewState)] of Byte;
  NewCount, I: Integer;
  NewSprites: array[0..MaxToolSprites - 1] of TToolSpriteEntry;
  Spr: PRleSprite;
  CurRleGen: LongWord;

  procedure AddSlot(SlotIndex: Word);
  begin
    if NewCount >= MaxToolSprites then Exit;
    Spr := ResolveActorSprite(SlotIndex);
    if Spr = nil then Exit;
    with NewSprites[NewCount] do
    begin
      Sprite := Spr;
      Left := SmallInt(Slots^[SlotIndex].ScreenLeft);
      Top := SmallInt(Slots^[SlotIndex].ScreenTop);
      W := SmallInt(Slots^[SlotIndex].ScreenWidth);
      H := SmallInt(Slots^[SlotIndex].ScreenHeight);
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
  CurRleGen := MAPRENDER.RleGen;
  if LastToolValid and not ViewChanged and (CurMouse.X = LastToolMouse.X) and
     (CurMouse.Y = LastToolMouse.Y) and (MAP.ActiveMapToolMode = LastToolMode) and
     (LastToolTickSerial = TickSerial) and (LastToolRleGen = CurRleGen) then
    Exit;

  SavedSlot0 := Slots^[0];
  Move(MAP.ToolPreviewState, SavedPreview, SizeOf(SavedPreview));
  SavedFrame := MAP.ToolPreviewState.AnimationFrame;
  try
    { Restore pre-increment AnimationFrame so UpdateMapToolPreview uses the current tick's frame. }
    if SavedFrame = 0 then MAP.ToolPreviewState.AnimationFrame := LastToolPreviewFrame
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
    Move(SavedPreview, MAP.ToolPreviewState, SizeOf(SavedPreview));
  end;

  LastToolMouse := CurMouse;
  LastToolMode := MAP.ActiveMapToolMode;
  LastToolTickSerial := TickSerial;
  LastToolRleGen := MAPRENDER.RleGen;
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
    (DATEN.ActorUpdateFlags.ActorFrameEnabled = 1);
end;

procedure DrawFrame;
var
  Main: THauptschirm;
  RemFix, I, J, Scale, CX, CY, RL, RT, RR, RB, UL, UT, UR, UB: Integer;
  Started: Extended;
  RleGenBefore: LongWord;
  ViewChanged, BackingWasDirty, FullSync, AnyMoved, ActorsChanged, ToolChanged, CursorActive, NeedsRedraw: Boolean;
  BackingRect, OtherCursor: TRect;
  FrameSurf, BackingSurf: PDibSurface;
  FloatText: string;
  Occl: ^TCachedOcclusion;
  Spr: PRleSprite;
  SlotIndex: Word;
begin
  Main := THauptschirm(MAP.MainScreenFormPtr);
  if InTick or not ShowsNextFrame or not MAPRENDER.MapReady then Exit;
  if LanMatch then LANCURS.ShareCursor(Main.Hauptbild);
  if LanGuest and LANPLAY.GuestTickDue then Main.AnimationsTimerTimer(nil);
  Started := Milliseconds;
  InTick := True;
  try
    Scale := MAPRENDER.EffectiveMapScale;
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
      EnsureActorSpriteCacheValid;
      RenderActorCount := 0;
      for I := 1 to VisibleActorCount do
      begin
        if RenderActorCount >= MaxRenderActors then Break;
        SlotIndex := VisibleActorsPtr^[I].ActorIndex;
        PopulateRenderActor(RenderActors[RenderActorCount], SlotIndex,
          SmallInt(Slots^[SlotIndex].ScreenLeft), SmallInt(Slots^[SlotIndex].ScreenTop), 0, 0, False);
        Inc(RenderActorCount);
      end;
      ActorsPreserved := False;
      OcclusionsBaked := False;
    end;

    BackingWasDirty := DARSTELL.MapRedrawn or MAPRENDER.HasBackingDirty;
    if BackingWasDirty then
    begin
      MAPRENDER.SyncBackingToFrame(BackingRect, FullSync);
      DARSTELL.MapRedrawn := False;
      if FullSync then
      begin
        PrevRectCount := 0;
        PrevActorRectCount := 0;
      end;
      OcclusionsBaked := False;
    end
    else
      FullSync := False;

    RleGenBefore := MAPRENDER.RleGen;
    if not OcclusionsBaked then RebakeAllOcclusions;

    RemFix := GlideLeftFixed16(Started);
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

    { If RLE eviction fired while compiling occlusions or tool sprites, re-resolve all
      cached PRleSprite pointers so none are dangling before blitting. }
    if MAPRENDER.RleGen <> RleGenBefore then
    begin
      RefreshActorSpritesAfterRleReset;
      RebakeAllOcclusions;
      UpdateToolSprites(True);
      ToolChanged := True;
      ActorsChanged := True;
    end;

    CursorActive := LanMatch;
    NeedsRedraw := BackingWasDirty or ActorsChanged or AnyMoved or ToolChanged or
      CursorActive or HasLastOtherCursor or DrawsSoon;
    DrawsSoon := False;

    if not NeedsRedraw then
    begin
      PERFVIEW.CountFrame(Milliseconds - Started);
      Exit;
    end;

    FrameSurf := MAPRENDER.FrameSurface;
    BackingSurf := MAPRENDER.BackingSurface;
    PresentRectCount := 0;

    if BackingWasDirty and not FullSync then
      AddPresentTRect(BackingRect, FullSync);

    if not FullSync then
    begin
      { Erase previous dynamic rects from BackingDib -> FrameDib using coalesced non-redundant copies. }
      MAPRENDER.EraseBackingRects(FrameSurf^, BackingSurf^, PrevRects, PrevRectCount);
      for I := 0 to PrevRectCount - 1 do
        if (not ActorsPreserved) or (PrevActorRectCount = 0) or (I >= PrevActorRectCount) then
          AddPresentTRect(PrevRects[I], FullSync);
      PrevRectCount := 0;
      PrevActorRectCount := 0;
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
            AddPrevRect(RL, RT, RR, RB, FullSync);
            if not FullSync then
            begin
              if ActorsPreserved and HasDrawn and (LastPhysRect.Left < LastPhysRect.Right) then
              begin
                if LastPhysRect.Left < RL then UL := LastPhysRect.Left else UL := RL;
                if LastPhysRect.Top < RT then UT := LastPhysRect.Top else UT := RT;
                if LastPhysRect.Right > RR then UR := LastPhysRect.Right else UR := RR;
                if LastPhysRect.Bottom > RB then UB := LastPhysRect.Bottom else UB := RB;
                AddPresentRect(UL, UT, UR, UB, FullSync);
              end
              else
                AddPresentRect(RL, RT, RR, RB, FullSync);
            end;
            LastPhysRect.Left := RL;
            LastPhysRect.Top := RT;
            LastPhysRect.Right := RR;
            LastPhysRect.Bottom := RB;
          end
          else
          begin
            if not FullSync and ActorsPreserved and HasDrawn and (LastPhysRect.Left < LastPhysRect.Right) then
              AddPresentTRect(LastPhysRect, FullSync);
            LastPhysRect := Rect(0, 0, 0, 0);
          end;
        end
        else if Kind = MAP.FloatingValueActorKind then
        begin
          FloatText := GFX.FormatScaledInteger(FloatValue) + ' ' + MAP.SharedTextPointers.CurrencyTextPtr^;
          MAP.FontCanvasHandle := Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle;
          PLUSTEXT.DrawScaledText(FrameSurf^.DC, MAP.FontCanvasHandle, Scale, GFX.FontTitle,
            CurLeft, CurTop, FloatTextWidth, GFX.TextAlignLeft, False, FloatText,
            TFontByteTable(MAP.FontGlyphColumns^), TFontByteTable(MAP.FontGlyphAdvances^));
          GdiFlush;
          RL := CX - FloatTextPad * Scale;
          RT := CY - FloatTextPad * Scale;
          RR := (CurLeft + FloatTextBoxW) * Scale;
          RB := (CurTop + FloatTextBoxH) * Scale;
          AddPrevRect(RL, RT, RR, RB, FullSync);
          if not FullSync then
          begin
            if ActorsPreserved and HasDrawn and (LastPhysRect.Left < LastPhysRect.Right) then
              AddPresentTRect(LastPhysRect, FullSync);
            AddPresentRect(RL, RT, RR, RB, FullSync);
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
    PrevActorRectCount := PrevRectCount;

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
        AddPrevRect(RL, RT, RR, RB, FullSync);
        if not FullSync then AddPresentRect(RL, RT, RR, RB, FullSync);
      end;

    { Composite LAN remote cursor if active. }
    HasLastOtherCursor := False;
    if CursorActive then
    begin
      LANCURS.DrawOtherCursor(Main.Hauptbild, OtherCursor);
      if not IsRectEmpty(OtherCursor) then
      begin
        HasLastOtherCursor := True;
        AddPrevRect(OtherCursor.Left, OtherCursor.Top, OtherCursor.Right, OtherCursor.Bottom, FullSync);
        if not FullSync then AddPresentTRect(OtherCursor, FullSync);
      end;
    end;

    ActorsPreserved := True;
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

{ Snapshots only the currently visible actors (not all 1,600 slots), computes glide offsets
  against their previous tick positions, resolves RLE sprites, and attaches cached occlusions. }
procedure TakePositions(Glide: Extended);
var
  I, N, BX, BY, NewLeft, NewTop, RemFix: Integer;
  SlotIndex: Word;
  OldGen, NewGen, RleGenStart: LongWord;
  Moved, Comparable, SameActorOrder, NeedRebake: Boolean;
  KindVal: Byte;
  NowMs: Extended;
begin
  NowMs := Milliseconds;
  RemFix := GlideLeftFixed16(NowMs);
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

  EnsureActorSpriteCacheValid;
  RleGenStart := MAPRENDER.RleGen;

  for I := 1 to N do
  begin
    SlotIndex := VisibleActorsPtr^[I].ActorIndex;
    KindVal := Slots^[SlotIndex].Kind;
    NewLeft := SmallInt(Slots^[SlotIndex].ScreenLeft);
    NewTop := SmallInt(Slots^[SlotIndex].ScreenTop);
    if (PrevPos[SlotIndex].Gen <> OldGen) or (PrevPos[SlotIndex].Kind <> KindVal) or
       (PrevPos[SlotIndex].Left <> NewLeft) or (PrevPos[SlotIndex].Top <> NewTop) then
      Moved := True;
    if SameActorOrder then
    begin
      if RenderActors[I - 1].Slot <> SlotIndex then
      begin
        SameActorOrder := False;
        NeedRebake := True;
      end
      else if (RenderActors[I - 1].TileX <> SmallInt(Slots^[SlotIndex].TileX)) or
              (RenderActors[I - 1].TileY <> SmallInt(Slots^[SlotIndex].TileY)) or
              (RenderActors[I - 1].Kind <> KindVal) or
              (RenderActors[I - 1].SkipOcclusion <> Slots^[SlotIndex].SkipOcclusionAndTileCleanup) then
        NeedRebake := True;
    end;
  end;

  for I := 1 to N do
  begin
    SlotIndex := VisibleActorsPtr^[I].ActorIndex;
    KindVal := Slots^[SlotIndex].Kind;
    NewLeft := SmallInt(Slots^[SlotIndex].ScreenLeft);
    NewTop := SmallInt(Slots^[SlotIndex].ScreenTop);
    BX := 0;
    BY := 0;
    if Moved and Comparable and (PrevPos[SlotIndex].Gen = OldGen) and (PrevPos[SlotIndex].Kind = KindVal) then
    begin
      BX := PrevPos[SlotIndex].Left + ScaleGlide(PrevPos[SlotIndex].BehindX, RemFix) - NewLeft;
      BY := PrevPos[SlotIndex].Top + ScaleGlide(PrevPos[SlotIndex].BehindY, RemFix) - NewTop;
      if (Abs(BX) > LongestGlide) or (Abs(BY) > LongestGlide) then
      begin
        BX := 0;
        BY := 0;
      end;
    end
    else if (not Moved) and Comparable and (PrevPos[SlotIndex].Gen = OldGen) and
            (PrevPos[SlotIndex].Kind = KindVal) then
    begin
      BX := PrevPos[SlotIndex].BehindX;
      BY := PrevPos[SlotIndex].BehindY;
    end;

    PopulateRenderActor(RenderActors[I - 1], SlotIndex, NewLeft, NewTop, BX, BY, SameActorOrder);

    PrevPos[SlotIndex].Gen := NewGen;
    PrevPos[SlotIndex].Kind := KindVal;
    PrevPos[SlotIndex].Left := SmallInt(NewLeft);
    PrevPos[SlotIndex].Top := SmallInt(NewTop);
    PrevPos[SlotIndex].BehindX := SmallInt(BX);
    PrevPos[SlotIndex].BehindY := SmallInt(BY);
  end;

  RenderActorCount := N;
  if not SameActorOrder then ActorsPreserved := False;
  if MAPRENDER.RleGen <> RleGenStart then
  begin
    RefreshActorSpritesAfterRleReset;
    NeedRebake := True;
  end;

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
  Rate := FallbackRefreshRate;
  ScreenDC := GetDC(0);
  if ScreenDC <> 0 then
  begin
    Rate := GetDeviceCaps(ScreenDC, VREFRESH);
    ReleaseDC(0, ScreenDC);
    if Rate < 2 then Rate := FallbackRefreshRate;
  end;
  if ClockRate > 0 then
  begin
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

  { Uncapped mode (or unavailable QPC): draw immediately and return Done=False so the message
    loop stays responsive with zero thread switching and zero kernel Sleep(1) overhead. }
  if (ClockRate <= 0) or ((Period = 0) and not VSync) then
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
      WaitMs := DWORD((RemainTicks * MsPerSecond) div ClockRate);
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
