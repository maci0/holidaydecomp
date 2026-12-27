unit MAPRENDER;
{ Flat 32-bit top-down DIBSection renderer and pre-compiled span-RLE sprite cache for Plus Edition.
  Keeps a clean static map backing surface (BackingDib) separate from the composited display frame
  (FrameDib), eliminating per-frame GDI StretchBlt, Canvas.Handle churn, and background save copies. }
interface
uses Windows, Classes, ExtCtrls, Graphics, PLUSVIEW;

type
  PLongWord = ^LongWord;
  TLongWordArray = array[0..$0FFFFFFF] of LongWord;
  PLongWordArray = ^TLongWordArray;
  TIntegerArray = array[0..$0FFFFFFF] of Integer;
  PIntegerArray = ^TIntegerArray;

  TDibSurface = record
    DC: HDC;
    Bitmap: HBITMAP;
    OldBitmap: HBITMAP;
    Bits: PLongWordArray;
    Width, Height: Integer;
  end;
  PDibSurface = ^TDibSurface;

  PRleSprite = ^TRleSprite;
  TRleSprite = record
    AtlasIdx: Byte;
    Op: Byte; { 0 = SRCINVERT (xor), 1 = SRCPAINT (or) }
    HasPartialMask: Boolean;
    SrcX, SrcY, MaskX, MaskY, W, H: SmallInt;
    PhysW, PhysH: SmallInt;
    MinX, MinY, MaxX, MaxY: SmallInt; { tight non-transparent physical bbox; MaxX < MinX if empty }
    RowStart: PIntegerArray;
    Ops: PLongWordArray;
    OpsCount: Integer;
  end;

  TOcclInput = record
    Sprite: PRleSprite;
    RelX, RelY: Integer; { physical coords relative to merge box origin }
  end;

  PRectArray = ^TRectArray;
  TRectArray = array[0..4095] of TRect;

function BackingGen: LongWord;
function RleGen: LongWord;
function MapReady: Boolean;
function AtlasesReady: Boolean;
function BackingDC: HDC;
function FrameDC: HDC;
function BackingSurface: PDibSurface;
function FrameSurface: PDibSurface;
function IsMainMapImage(Image: TImage): Boolean;
function SheetIndexToAtlas(SheetIndex: Integer): Integer;

procedure BindMainMap(Image: TImage; LogicalW, LogicalH, Scale: Integer);
procedure ReleaseMainMap;
procedure RegisterAtlas(Kind: TMapAtlasKind; Original, Scaled2x: Graphics.TBitmap; NativeDC: HDC);
procedure UpdateAtlasDC(Kind: TMapAtlasKind; NativeDC: HDC);
procedure ReleaseAtlases;

function ReadGroundAtlasPixel(LogicalX, LogicalY: Integer): LongWord;
function GetOrBuildRle(AtlasIdx: Integer; Op: Byte; SrcX, SrcY, MaskX, MaskY, W, H: Integer): PRleSprite;
function BuildMergedRle(const Items: array of TOcclInput; Count, PhysBoxW, PhysBoxH: Integer): PRleSprite;
procedure EraseBackingRects(var Dest, Src: TDibSurface; const Rects: array of TRect; Count: Integer);

procedure BlitRle(var Dest: TDibSurface; DestX, DestY: Integer; Sprite: PRleSprite);
procedure BlitRleClipped(var Dest: TDibSurface; DestX, DestY: Integer; Sprite: PRleSprite;
  ClipL, ClipT, ClipR, ClipB: Integer);

function TryMapSpriteBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt): Boolean;
function TryMapSurfaceBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt): Boolean;
procedure FlushPendingMask;

procedure CopyDibRect(var Dest, Src: TDibSurface; L, T, R, B: Integer);
procedure RestoreBackingRect(LogicalX, LogicalY, LogicalW, LogicalH: Integer);
procedure EnsureFrameSynced;
procedure MarkBackingDirtyRect(L, T, R, B: Integer);
procedure MarkBackingDirtyFull;
function HasBackingDirty: Boolean;
procedure SyncBackingToFrame(var OutDirty: TRect; var OutFull: Boolean);
procedure MarkFrameValid;
procedure MarkFrameNeedsSync;

procedure PresentDirtyRects(MainHandle: HWND; MapLeft, MapTop, MapVisW, MapVisH: Integer;
  const Rects: array of TRect; Count: Integer; FullPresent: Boolean);

implementation
uses SysUtils;

const
  RleTableSize = 16384; { power of two }
  RleTableMask = RleTableSize - 1;
  ArenaChunkBytes = 1024 * 1024; { 1 MB arena chunks for RLE command streams }
  MaxMergedRects = 8;
  MergeWasteThreshold = 45000; { physical pixels: amortizes X11/Wine BitBlt syscall cost }
  MaxEraseRects = 32;
  EraseMergeWaste = 2048;

type
  PArenaChunk = ^TArenaChunk;
  TArenaChunk = record
    Next: PArenaChunk;
    Used, Capacity: Integer;
    Data: array[0..0] of Byte;
  end;

  TMapFrameBitmap = class(Graphics.TBitmap)
  protected
    function GetWidth: Integer; override;
    function GetHeight: Integer; override;
    procedure Draw(ACanvas: TCanvas; const Rect: TRect); override;
  end;

var
  BoundMapImage: TImage;
  MapBitmapObj: TMapFrameBitmap;
  BackingDib, FrameDib: TDibSurface;
  RenderScale: Integer;
  HasMapSurfaces: Boolean;
  FrameSynced: Boolean;
  BackingDirty: Boolean;
  BackingDirtyFull: Boolean;
  BackingDirtyBox: TRect;
  BackingGenVal: LongWord;
  RleGenVal: LongWord;

  AtlasDibs: array[TMapAtlasKind] of TDibSurface;
  AtlasNativeDCs: array[TMapAtlasKind] of HDC;
  AtlasCountReady: Integer;
  SheetToAtlasMap: array[0..17] of ShortInt;

  RleTable: array[0..RleTableMask] of PRleSprite;
  RleSpriteCount: Integer;
  ArenaHead: PArenaChunk;

  PendingMask: Boolean;
  PendDest: PDibSurface;
  PendAtlas: Integer;
  PendX, PendY, PendW, PendH, PendMaskX, PendMaskY: Integer;

  { Reusable tile-bitmask grid for zero-overdraw coalesced erasing (up to 8192x8192 at 32px tiles) }
  EraseMaskRows: array[0..255, 0..7] of LongWord;
  { Reusable scratch buffers for RLE compilation and occlusion merging }
  CompileOps: PLongWordArray;
  CompileOpsCap: Integer;
  CompileRows: PIntegerArray;
  CompileRowsCap: Integer;
  MergePixels: PLongWordArray;
  MergeMask: PByte;
  MergeCap: Integer;

function ArenaAlloc(Bytes: Integer): Pointer;
var
  Chunk: PArenaChunk;
  Cap: Integer;
begin
  Bytes := (Bytes + 3) and not 3;
  if (ArenaHead = nil) or (ArenaHead^.Used + Bytes > ArenaHead^.Capacity) then
  begin
    Cap := ArenaChunkBytes;
    if Bytes > Cap then Cap := Bytes;
    GetMem(Chunk, SizeOf(TArenaChunk) + Cap);
    Chunk^.Next := ArenaHead;
    Chunk^.Used := 0;
    Chunk^.Capacity := Cap;
    ArenaHead := Chunk;
  end;
  Result := @ArenaHead^.Data[ArenaHead^.Used];
  Inc(ArenaHead^.Used, Bytes);
end;

procedure ClearRleCache;
var
  Chunk, NextChunk: PArenaChunk;
begin
  Inc(RleGenVal);
  FillChar(RleTable, SizeOf(RleTable), 0);
  RleSpriteCount := 0;
  Chunk := ArenaHead;
  while Chunk <> nil do
  begin
    NextChunk := Chunk^.Next;
    FreeMem(Chunk);
    Chunk := NextChunk;
  end;
  ArenaHead := nil;
end;

function CreateDibSurface(var Surf: TDibSurface; W, H: Integer): Boolean;
var
  Info: TBitmapInfo;
begin
  Result := False;
  if (W <= 0) or (H <= 0) then Exit;
  FillChar(Surf, SizeOf(Surf), 0);
  FillChar(Info, SizeOf(Info), 0);
  with Info.bmiHeader do
  begin
    biSize := SizeOf(TBitmapInfoHeader);
    biWidth := W;
    biHeight := -H; { top-down }
    biPlanes := 1;
    biBitCount := 32;
    biCompression := BI_RGB;
  end;
  Surf.DC := CreateCompatibleDC(0);
  if Surf.DC = 0 then Exit;
  Surf.Bitmap := CreateDIBSection(Surf.DC, Info, DIB_RGB_COLORS, Pointer(Surf.Bits), 0, 0);
  if (Surf.Bitmap = 0) or (Surf.Bits = nil) then
  begin
    DeleteDC(Surf.DC);
    FillChar(Surf, SizeOf(Surf), 0);
    Exit;
  end;
  Surf.OldBitmap := SelectObject(Surf.DC, Surf.Bitmap);
  Surf.Width := W;
  Surf.Height := H;
  FillChar(Surf.Bits^, W * H * 4, 0);
  Result := True;
end;

procedure FreeDibSurface(var Surf: TDibSurface);
begin
  if Surf.DC <> 0 then
  begin
    if Surf.OldBitmap <> 0 then SelectObject(Surf.DC, Surf.OldBitmap);
    if Surf.Bitmap <> 0 then DeleteObject(Surf.Bitmap);
    DeleteDC(Surf.DC);
  end;
  FillChar(Surf, SizeOf(Surf), 0);
end;

function BackingGen: LongWord;
begin
  Result := BackingGenVal;
end;

function RleGen: LongWord;
begin
  Result := RleGenVal;
end;

function MapReady: Boolean;
begin
  Result := HasMapSurfaces and (BackingDib.Bits <> nil) and (FrameDib.Bits <> nil);
end;

function AtlasesReady: Boolean;
begin
  Result := AtlasCountReady > 0;
end;

function BackingDC: HDC;
begin
  Result := BackingDib.DC;
end;

function FrameDC: HDC;
begin
  Result := FrameDib.DC;
end;

function BackingSurface: PDibSurface;
begin
  Result := @BackingDib;
end;

function FrameSurface: PDibSurface;
begin
  Result := @FrameDib;
end;

function IsMainMapImage(Image: TImage): Boolean;
begin
  Result := (BoundMapImage <> nil) and (Image = BoundMapImage);
end;

function SheetIndexToAtlas(SheetIndex: Integer): Integer;
begin
  if (SheetIndex >= 0) and (SheetIndex <= 17) then
    Result := SheetToAtlasMap[SheetIndex]
  else
    Result := -1;
end;

function TMapFrameBitmap.GetWidth: Integer;
begin
  if HasMapSurfaces then Result := FrameDib.Width else Result := inherited GetWidth;
end;

function TMapFrameBitmap.GetHeight: Integer;
begin
  if HasMapSurfaces then Result := FrameDib.Height else Result := inherited GetHeight;
end;

procedure TMapFrameBitmap.Draw(ACanvas: TCanvas; const Rect: TRect);
var
  SrcDC: HDC;
  W, H: Integer;
begin
  if HasMapSurfaces then
  begin
    FlushPendingMask;
    if FrameSynced then SrcDC := FrameDib.DC else SrcDC := BackingDib.DC;
    W := Rect.Right - Rect.Left;
    H := Rect.Bottom - Rect.Top;
    if W > FrameDib.Width then W := FrameDib.Width;
    if H > FrameDib.Height then H := FrameDib.Height;
    if (W > 0) and (H > 0) then
      BitBlt(ACanvas.Handle, Rect.Left, Rect.Top, W, H, SrcDC, 0, 0, SRCCOPY);
  end
  else
    inherited Draw(ACanvas, Rect);
end;

procedure BindMainMap(Image: TImage; LogicalW, LogicalH, Scale: Integer);
var
  W, H: Integer;
begin
  FlushPendingMask;
  if Scale < 1 then Scale := 1;
  RenderScale := Scale;
  W := LogicalW * Scale;
  H := LogicalH * Scale;
  FreeDibSurface(BackingDib);
  FreeDibSurface(FrameDib);
  HasMapSurfaces := CreateDibSurface(BackingDib, W, H) and CreateDibSurface(FrameDib, W, H);
  if not HasMapSurfaces then
  begin
    FreeDibSurface(BackingDib);
    FreeDibSurface(FrameDib);
    Exit;
  end;
  BoundMapImage := Image;
  FrameSynced := False;
  BackingDirty := True;
  BackingDirtyFull := True;
  BackingDirtyBox := Rect(0, 0, W, H);
  MapBitmapObj := TMapFrameBitmap.Create;
  try
    MapBitmapObj.Width := 1;
    MapBitmapObj.Height := 1;
    Image.Picture.Graphic := MapBitmapObj;
  finally
    MapBitmapObj.Free;
    MapBitmapObj := nil;
  end;
end;

procedure ReleaseMainMap;
begin
  FlushPendingMask;
  HasMapSurfaces := False;
  BoundMapImage := nil;
  FreeDibSurface(BackingDib);
  FreeDibSurface(FrameDib);
end;

procedure RegisterAtlas(Kind: TMapAtlasKind; Original, Scaled2x: Graphics.TBitmap; NativeDC: HDC);
var
  W, H, Total, I: Integer;
  Scale: Integer;
  Bits: PLongWordArray;
begin
  if Original = nil then Exit;
  Scale := MapScale;
  if Scale < 1 then Scale := 1;
  W := Original.Width * Scale;
  H := Original.Height * Scale;
  if (W <= 0) or (H <= 0) then Exit;
  if AtlasDibs[Kind].DC <> 0 then
  begin
    FreeDibSurface(AtlasDibs[Kind]);
    Dec(AtlasCountReady);
  end;
  if not CreateDibSurface(AtlasDibs[Kind], W, H) then Exit;
  if (Scale = 2) and (Scaled2x <> nil) and (Scaled2x.Handle <> 0) and
    (Scaled2x.Width = W) and (Scaled2x.Height = H) then
    BitBlt(AtlasDibs[Kind].DC, 0, 0, W, H, Scaled2x.Canvas.Handle, 0, 0, SRCCOPY)
  else if Scale = 2 then
  begin
    SetStretchBltMode(AtlasDibs[Kind].DC, COLORONCOLOR);
    StretchBlt(AtlasDibs[Kind].DC, 0, 0, W, H, Original.Canvas.Handle, 0, 0,
      Original.Width, Original.Height, SRCCOPY);
  end
  else
    BitBlt(AtlasDibs[Kind].DC, 0, 0, W, H, Original.Canvas.Handle, 0, 0, SRCCOPY);
  GdiFlush;
  { Normalize upper byte to 0 so opaque/transparent mask tests are exact across all GDI drivers. }
  Bits := AtlasDibs[Kind].Bits;
  Total := W * H;
  for I := 0 to Total - 1 do
    Bits^[I] := Bits^[I] and $00FFFFFF;
  AtlasNativeDCs[Kind] := NativeDC;
  Inc(AtlasCountReady);
end;

procedure UpdateAtlasDC(Kind: TMapAtlasKind; NativeDC: HDC);
begin
  AtlasNativeDCs[Kind] := NativeDC;
end;

procedure ReleaseAtlases;
var
  Kind: TMapAtlasKind;
begin
  FlushPendingMask;
  ClearRleCache;
  for Kind := Low(Kind) to High(Kind) do
  begin
    FreeDibSurface(AtlasDibs[Kind]);
    AtlasNativeDCs[Kind] := 0;
  end;
  AtlasCountReady := 0;
end;

function ReadGroundAtlasPixel(LogicalX, LogicalY: Integer): LongWord;
var
  PX, PY: Integer;
begin
  Result := 0;
  if AtlasDibs[GroundMapAtlas].Bits = nil then Exit;
  PX := LogicalX * MapScale;
  PY := LogicalY * MapScale;
  if (PX < 0) or (PY < 0) or (PX >= AtlasDibs[GroundMapAtlas].Width) or
     (PY >= AtlasDibs[GroundMapAtlas].Height) then Exit;
  Result := AtlasDibs[GroundMapAtlas].Bits^[PY * AtlasDibs[GroundMapAtlas].Width + PX];
end;

function FindAtlasByDC(SourceDC: HDC): Integer;
var
  Kind: TMapAtlasKind;
begin
  { Fast check for the two hottest atlases during map rendering (Ground and House1). }
  if SourceDC = AtlasNativeDCs[GroundMapAtlas] then begin Result := Ord(GroundMapAtlas); Exit; end;
  if SourceDC = AtlasNativeDCs[House1MapAtlas] then begin Result := Ord(House1MapAtlas); Exit; end;
  for Kind := Low(Kind) to High(Kind) do
    if (AtlasNativeDCs[Kind] = SourceDC) and (AtlasDibs[Kind].Bits <> nil) then
    begin
      Result := Ord(Kind);
      Exit;
    end;
  Result := -1;
end;

function FindDestSurface(DestDC: HDC): PDibSurface;
begin
  if not HasMapSurfaces then begin Result := nil; Exit; end;
  if DestDC = BackingDib.DC then Result := @BackingDib
  else if DestDC = FrameDib.DC then Result := @FrameDib
  else Result := nil;
end;

procedure EnsureCompileCap(NeedOps, NeedRows: Integer);
begin
  if NeedOps > CompileOpsCap then
  begin
    if CompileOpsCap = 0 then CompileOpsCap := 16384;
    while CompileOpsCap < NeedOps do CompileOpsCap := CompileOpsCap * 2;
    ReallocMem(CompileOps, CompileOpsCap * SizeOf(LongWord));
  end;
  if NeedRows > CompileRowsCap then
  begin
    if CompileRowsCap = 0 then CompileRowsCap := 1024;
    while CompileRowsCap < NeedRows do CompileRowsCap := CompileRowsCap * 2;
    ReallocMem(CompileRows, CompileRowsCap * SizeOf(Integer));
  end;
end;

function CompileRleSprite(AtlasIdx: Integer; Op: Byte; SrcX, SrcY, MaskX, MaskY, W, H: Integer): PRleSprite;
var
  Atlas: PDibSurface;
  Scale, PhysW, PhysH, PSrcX, PSrcY, PMaskX, PMaskY: Integer;
  Y, X, RunStart, RunLen, OpCount, RowCount, FirstRow, LastRow, MinX, MaxX, K: Integer;
  SrcRow, MaskRow: PLongWordArray;
  M, S: LongWord;
  RunKind: LongWord;
  OutSprite: PRleSprite;
begin
  Atlas := @AtlasDibs[TMapAtlasKind(AtlasIdx)];
  Scale := MapScale;
  if Scale < 1 then Scale := 1;
  PhysW := W * Scale;
  PhysH := H * Scale;
  PSrcX := SrcX * Scale;
  PSrcY := SrcY * Scale;
  PMaskX := MaskX * Scale;
  PMaskY := MaskY * Scale;

  { Clamp sprite dimensions to atlas bounds safely. }
  if PSrcX < 0 then PSrcX := 0;
  if PSrcY < 0 then PSrcY := 0;
  if PMaskX < 0 then PMaskX := 0;
  if PMaskY < 0 then PMaskY := 0;
  if PSrcX + PhysW > Atlas^.Width then PhysW := Atlas^.Width - PSrcX;
  if PMaskX + PhysW > Atlas^.Width then PhysW := Atlas^.Width - PMaskX;
  if PSrcY + PhysH > Atlas^.Height then PhysH := Atlas^.Height - PSrcY;
  if PMaskY + PhysH > Atlas^.Height then PhysH := Atlas^.Height - PMaskY;

  OutSprite := ArenaAlloc(SizeOf(TRleSprite));
  FillChar(OutSprite^, SizeOf(TRleSprite), 0);
  OutSprite^.AtlasIdx := Byte(AtlasIdx);
  OutSprite^.Op := Op;
  OutSprite^.SrcX := SmallInt(SrcX);
  OutSprite^.SrcY := SmallInt(SrcY);
  OutSprite^.MaskX := SmallInt(MaskX);
  OutSprite^.MaskY := SmallInt(MaskY);
  OutSprite^.W := SmallInt(W);
  OutSprite^.H := SmallInt(H);
  OutSprite^.PhysW := SmallInt(PhysW);
  OutSprite^.PhysH := SmallInt(PhysH);
  OutSprite^.MinX := 1;
  OutSprite^.MaxX := 0;
  OutSprite^.MinY := 1;
  OutSprite^.MaxY := 0;

  if (PhysW <= 0) or (PhysH <= 0) or (Atlas^.Bits = nil) then
  begin
    Result := OutSprite;
    Exit;
  end;

  EnsureCompileCap(PhysH * (PhysW * 2 + 8), PhysH + 2);
  OpCount := 0;
  FirstRow := -1;
  LastRow := -1;
  MinX := PhysW;
  MaxX := 0;

  for Y := 0 to PhysH - 1 do
  begin
    CompileRows^[Y] := OpCount;
    SrcRow := @Atlas^.Bits^[(PSrcY + Y) * Atlas^.Width + PSrcX];
    MaskRow := @Atlas^.Bits^[(PMaskY + Y) * Atlas^.Width + PMaskX];
    X := 0;
    while X < PhysW do
    begin
      M := MaskRow^[X];
      S := SrcRow^[X];
      if (M = $00FFFFFF) and (S = 0) then
      begin
        Inc(X);
        Continue;
      end;
      if FirstRow < 0 then FirstRow := Y;
      LastRow := Y;
      if X < MinX then MinX := X;
      if M = 0 then
      begin
        { Opaque run: (Dst and 0) xor/or S = S }
        RunStart := X;
        Inc(X);
        while (X < PhysW) and (MaskRow^[X] = 0) do Inc(X);
        RunLen := X - RunStart;
        if X > MaxX then MaxX := X;
        CompileOps^[OpCount] := (LongWord(RunStart) shl 16) or LongWord(RunLen);
        Inc(OpCount);
        Move(SrcRow^[RunStart], CompileOps^[OpCount], RunLen shl 2);
        Inc(OpCount, RunLen);
      end
      else
      begin
        { Partial-mask run }
        OutSprite^.HasPartialMask := True;
        RunStart := X;
        Inc(X);
        while (X < PhysW) do
        begin
          M := MaskRow^[X];
          S := SrcRow^[X];
          if (M = 0) or ((M = $00FFFFFF) and (S = 0)) then Break;
          Inc(X);
        end;
        RunLen := X - RunStart;
        if X > MaxX then MaxX := X;
        if Op = 0 then RunKind := 1 else RunKind := 2;
        CompileOps^[OpCount] := (RunKind shl 30) or (LongWord(RunStart) shl 16) or LongWord(RunLen);
        Inc(OpCount);
        for K := RunStart to X - 1 do
        begin
          CompileOps^[OpCount] := MaskRow^[K];
          CompileOps^[OpCount + 1] := SrcRow^[K];
          Inc(OpCount, 2);
        end;
      end;
    end;
  end;
  CompileRows^[PhysH] := OpCount;

  if (FirstRow >= 0) and (MaxX > MinX) then
  begin
    OutSprite^.MinX := SmallInt(MinX);
    OutSprite^.MaxX := SmallInt(MaxX);
    OutSprite^.MinY := SmallInt(FirstRow);
    OutSprite^.MaxY := SmallInt(LastRow + 1);
    RowCount := LastRow - FirstRow + 1;
    OutSprite^.RowStart := ArenaAlloc((RowCount + 1) * SizeOf(Integer));
    Move(CompileRows^[FirstRow], OutSprite^.RowStart^[0], (RowCount + 1) * SizeOf(Integer));
    if OpCount > 0 then
    begin
      OutSprite^.Ops := ArenaAlloc(OpCount * SizeOf(LongWord));
      Move(CompileOps^[0], OutSprite^.Ops^[0], OpCount * SizeOf(LongWord));
    end;
    OutSprite^.OpsCount := OpCount;
  end;
  Result := OutSprite;
end;

function HashRleKey(AtlasIdx: Integer; Op: Byte; SrcX, SrcY, MaskX, MaskY, W, H: Integer): LongWord;
var
  K: LongWord;
begin
  K := $811C9DC5;
  K := (K xor LongWord(AtlasIdx or (Op shl 8))) * $01000193;
  K := (K xor LongWord((SrcX and $FFFF) or (SrcY shl 16))) * $01000193;
  K := (K xor LongWord((MaskX and $FFFF) or (MaskY shl 16))) * $01000193;
  K := (K xor LongWord((W and $FFFF) or (H shl 16))) * $01000193;
  Result := K xor (K shr 16);
end;

function GetOrBuildRle(AtlasIdx: Integer; Op: Byte; SrcX, SrcY, MaskX, MaskY, W, H: Integer): PRleSprite;
var
  Slot, StartSlot: LongWord;
  Entry: PRleSprite;
begin
  if (AtlasIdx < 0) or (AtlasIdx > Ord(High(TMapAtlasKind))) or (W <= 0) or (H <= 0) then
  begin
    Result := nil;
    Exit;
  end;
  if RleSpriteCount >= (RleTableSize * 3) div 4 then
    ClearRleCache;
  Slot := HashRleKey(AtlasIdx, Op, SrcX, SrcY, MaskX, MaskY, W, H) and RleTableMask;
  StartSlot := Slot;
  repeat
    Entry := RleTable[Slot];
    if Entry = nil then
    begin
      Entry := CompileRleSprite(AtlasIdx, Op, SrcX, SrcY, MaskX, MaskY, W, H);
      RleTable[Slot] := Entry;
      Inc(RleSpriteCount);
      Result := Entry;
      Exit;
    end;
    if (Entry^.AtlasIdx = Byte(AtlasIdx)) and (Entry^.Op = Op) and
       (Entry^.SrcX = SrcX) and (Entry^.SrcY = SrcY) and
       (Entry^.MaskX = MaskX) and (Entry^.MaskY = MaskY) and
       (Entry^.W = W) and (Entry^.H = H) then
    begin
      Result := Entry;
      Exit;
    end;
    Slot := (Slot + 1) and RleTableMask;
  until Slot = StartSlot;
  Result := CompileRleSprite(AtlasIdx, Op, SrcX, SrcY, MaskX, MaskY, W, H);
end;

function BuildMergedRle(const Items: array of TOcclInput; Count, PhysBoxW, PhysBoxH: Integer): PRleSprite;
var
  NeedPixels, I, R, RStart, REnd, Idx, EndIdx, RelX, Len, X0, X1, Skip, CopyLen: Integer;
  DX, DY, Y0, Y1, LocalL, LocalR, Y, X, RunStart, RunLen, OpCount, FirstRow, LastRow, MinX, MaxX, RowCount: Integer;
  Tag: LongWord;
  Spr, OutSprite: PRleSprite;
  Ops: PLongWordArray;
  RowStart: PIntegerArray;
  DstPixRow: PLongWordArray;
  DstMaskRow: PByteArray;
begin
  Result := nil;
  if (Count <= 0) or (PhysBoxW <= 0) or (PhysBoxH <= 0) then Exit;
  for I := 0 to Count - 1 do
    if (Items[I].Sprite <> nil) and Items[I].Sprite^.HasPartialMask then Exit;

  NeedPixels := PhysBoxW * PhysBoxH;
  if NeedPixels > MergeCap then
  begin
    if MergeCap = 0 then MergeCap := 65536;
    while MergeCap < NeedPixels do MergeCap := MergeCap * 2;
    ReallocMem(MergePixels, MergeCap * SizeOf(LongWord));
    ReallocMem(MergeMask, MergeCap);
  end;
  FillChar(MergeMask^, NeedPixels, 0);

  for I := 0 to Count - 1 do
  begin
    Spr := Items[I].Sprite;
    if (Spr = nil) or (Spr^.MaxX <= Spr^.MinX) then Continue;
    DX := Items[I].RelX;
    DY := Items[I].RelY;
    if (DX + Spr^.MinX >= PhysBoxW) or (DX + Spr^.MaxX <= 0) then Continue;
    Y0 := DY + Spr^.MinY;
    Y1 := DY + Spr^.MaxY;
    if (Y0 >= PhysBoxH) or (Y1 <= 0) then Continue;
    if Y0 < 0 then RStart := -Y0 else RStart := 0;
    if Y1 > PhysBoxH then REnd := PhysBoxH - Y0 else REnd := Y1 - Y0;
    LocalL := -DX;
    LocalR := PhysBoxW - DX;
    Ops := Spr^.Ops;
    RowStart := Spr^.RowStart;
    for R := RStart to REnd - 1 do
    begin
      DstPixRow := @MergePixels^[(Y0 + R) * PhysBoxW];
      DstMaskRow := PByteArray(LongWord(MergeMask) + LongWord((Y0 + R) * PhysBoxW));
      Idx := RowStart^[R];
      EndIdx := RowStart^[R + 1];
      while Idx < EndIdx do
      begin
        Tag := Ops^[Idx];
        Inc(Idx);
        RelX := (Tag shr 16) and $3FFF;
        Len := Tag and $FFFF;
        X0 := RelX;
        X1 := RelX + Len;
        if (X1 > LocalL) and (X0 < LocalR) then
        begin
          if X0 < LocalL then Skip := LocalL - X0 else Skip := 0;
          if X1 > LocalR then CopyLen := LocalR - (X0 + Skip) else CopyLen := X1 - (X0 + Skip);
          Move(Ops^[Idx + Skip], DstPixRow^[DX + X0 + Skip], CopyLen shl 2);
          FillChar(DstMaskRow^[DX + X0 + Skip], CopyLen, 1);
        end;
        Inc(Idx, Len);
      end;
    end;
  end;

  OutSprite := ArenaAlloc(SizeOf(TRleSprite));
  FillChar(OutSprite^, SizeOf(TRleSprite), 0);
  OutSprite^.PhysW := SmallInt(PhysBoxW);
  OutSprite^.PhysH := SmallInt(PhysBoxH);
  OutSprite^.MinX := 1;
  OutSprite^.MaxX := 0;
  OutSprite^.MinY := 1;
  OutSprite^.MaxY := 0;

  EnsureCompileCap(PhysBoxH * (PhysBoxW + 8), PhysBoxH + 2);
  OpCount := 0;
  FirstRow := -1;
  LastRow := -1;
  MinX := PhysBoxW;
  MaxX := 0;

  for Y := 0 to PhysBoxH - 1 do
  begin
    CompileRows^[Y] := OpCount;
    DstPixRow := @MergePixels^[Y * PhysBoxW];
    DstMaskRow := PByteArray(LongWord(MergeMask) + LongWord(Y * PhysBoxW));
    X := 0;
    while X < PhysBoxW do
    begin
      if DstMaskRow^[X] = 0 then
      begin
        Inc(X);
        Continue;
      end;
      if FirstRow < 0 then FirstRow := Y;
      LastRow := Y;
      if X < MinX then MinX := X;
      RunStart := X;
      Inc(X);
      while (X < PhysBoxW) and (DstMaskRow^[X] <> 0) do Inc(X);
      RunLen := X - RunStart;
      if X > MaxX then MaxX := X;
      CompileOps^[OpCount] := (LongWord(RunStart) shl 16) or LongWord(RunLen);
      Inc(OpCount);
      Move(DstPixRow^[RunStart], CompileOps^[OpCount], RunLen shl 2);
      Inc(OpCount, RunLen);
    end;
  end;
  CompileRows^[PhysBoxH] := OpCount;

  if (FirstRow >= 0) and (MaxX > MinX) then
  begin
    OutSprite^.MinX := SmallInt(MinX);
    OutSprite^.MaxX := SmallInt(MaxX);
    OutSprite^.MinY := SmallInt(FirstRow);
    OutSprite^.MaxY := SmallInt(LastRow + 1);
    RowCount := LastRow - FirstRow + 1;
    OutSprite^.RowStart := ArenaAlloc((RowCount + 1) * SizeOf(Integer));
    Move(CompileRows^[FirstRow], OutSprite^.RowStart^[0], (RowCount + 1) * SizeOf(Integer));
    if OpCount > 0 then
    begin
      OutSprite^.Ops := ArenaAlloc(OpCount * SizeOf(LongWord));
      Move(CompileOps^[0], OutSprite^.Ops^[0], OpCount * SizeOf(LongWord));
    end;
    OutSprite^.OpsCount := OpCount;
  end;
  Result := OutSprite;
end;

procedure EraseBackingRects(var Dest, Src: TDibSurface; const Rects: array of TRect; Count: Integer);
var
  I, TY, TX, TY0, TY1, TX0, TX1, MinTY, MaxTY, MaxTXWord, WIdx, BitIdx: Integer;
  SpanStart, SpanEnd, TopY, BotY, LeftX, RightX: Integer;
  R: TRect;
  WordMask, Bit: LongWord;
begin
  if Count <= 0 then Exit;
  if Count <= 4 then
  begin
    for I := 0 to Count - 1 do
      CopyDibRect(Dest, Src, Rects[I].Left, Rects[I].Top, Rects[I].Right, Rects[I].Bottom);
    Exit;
  end;

  { Zero-overdraw 32x32 tile-bitmask eraser: each dirty pixel is copied at most once
    using wide contiguous horizontal Move spans. }
  MinTY := 255;
  MaxTY := 0;
  MaxTXWord := (Dest.Width - 1) shr 10; { each LongWord covers 32 tiles = 1024 px }
  if MaxTXWord > 7 then MaxTXWord := 7;

  { Clear only the rows we might touch: track MinTY..MaxTY first. }
  for I := 0 to Count - 1 do
  begin
    R := Rects[I];
    if R.Left < 0 then R.Left := 0;
    if R.Top < 0 then R.Top := 0;
    if R.Right > Dest.Width then R.Right := Dest.Width;
    if R.Bottom > Dest.Height then R.Bottom := Dest.Height;
    if (R.Left >= R.Right) or (R.Top >= R.Bottom) then Continue;
    TY0 := R.Top shr 5;
    TY1 := (R.Bottom - 1) shr 5;
    if TY1 > 255 then TY1 := 255;
    if TY0 < MinTY then MinTY := TY0;
    if TY1 > MaxTY then MaxTY := TY1;
  end;
  if MinTY > MaxTY then Exit;

  for TY := MinTY to MaxTY do
    for WIdx := 0 to MaxTXWord do
      EraseMaskRows[TY, WIdx] := 0;

  for I := 0 to Count - 1 do
  begin
    R := Rects[I];
    if R.Left < 0 then R.Left := 0;
    if R.Top < 0 then R.Top := 0;
    if R.Right > Dest.Width then R.Right := Dest.Width;
    if R.Bottom > Dest.Height then R.Bottom := Dest.Height;
    if (R.Left >= R.Right) or (R.Top >= R.Bottom) then Continue;
    TY0 := R.Top shr 5;
    TY1 := (R.Bottom - 1) shr 5;
    if TY1 > 255 then TY1 := 255;
    TX0 := R.Left shr 5;
    TX1 := (R.Right - 1) shr 5;
    if TX1 > 255 then TX1 := 255;
    for TY := TY0 to TY1 do
      for TX := TX0 to TX1 do
        EraseMaskRows[TY, TX shr 5] := EraseMaskRows[TY, TX shr 5] or (LongWord(1) shl (TX and 31));
  end;

  for TY := MinTY to MaxTY do
  begin
    TopY := TY shl 5;
    BotY := TopY + 32;
    if BotY > Dest.Height then BotY := Dest.Height;
    SpanStart := -1;
    for WIdx := 0 to MaxTXWord do
    begin
      WordMask := EraseMaskRows[TY, WIdx];
      if WordMask = 0 then
      begin
        if SpanStart >= 0 then
        begin
          LeftX := SpanStart shl 5;
          RightX := (WIdx shl 10);
          if RightX > Dest.Width then RightX := Dest.Width;
          CopyDibRect(Dest, Src, LeftX, TopY, RightX, BotY);
          SpanStart := -1;
        end;
        Continue;
      end;
      if (WordMask = $FFFFFFFF) and (SpanStart >= 0) then Continue;
      Bit := 1;
      for BitIdx := 0 to 31 do
      begin
        if (WordMask and Bit) <> 0 then
        begin
          if SpanStart < 0 then SpanStart := (WIdx shl 5) + BitIdx;
        end
        else if SpanStart >= 0 then
        begin
          SpanEnd := (WIdx shl 5) + BitIdx;
          LeftX := SpanStart shl 5;
          RightX := SpanEnd shl 5;
          if RightX > Dest.Width then RightX := Dest.Width;
          CopyDibRect(Dest, Src, LeftX, TopY, RightX, BotY);
          SpanStart := -1;
        end;
        Bit := Bit shl 1;
      end;
    end;
    if SpanStart >= 0 then
    begin
      LeftX := SpanStart shl 5;
      RightX := (MaxTXWord + 1) shl 10;
      if RightX > Dest.Width then RightX := Dest.Width;
      CopyDibRect(Dest, Src, LeftX, TopY, RightX, BotY);
    end;
  end;
end;

procedure CopyRect32(Dst, Src: Pointer; CountDWords, Rows, DstRowBytes, SrcRowBytes: Integer);
asm
  push esi
  push edi
  push ebx
  mov edi, eax
  mov esi, edx
  mov ebx, ecx
  mov edx, Rows
  test ebx, ebx
  jle @done
  test edx, edx
  jle @done
  mov eax, ebx
  shl eax, 2
  sub DstRowBytes, eax
  sub SrcRowBytes, eax
  cld
@row:
  mov ecx, ebx
  rep movsd
  add edi, DstRowBytes
  add esi, SrcRowBytes
  dec edx
  jnz @row
@done:
  pop ebx
  pop edi
  pop esi
end;

procedure BlitOpaqueRleUnclippedAsm(DstBase: Pointer; DstStrideBytes: Integer;
  Ops, RowStart: Pointer; RowCount: Integer);
var
  OpsBase: Pointer;
asm
  push ebx
  push esi
  push edi
  mov OpsBase, ecx
  mov ebx, RowCount
  test ebx, ebx
  jle @done
  cld
@row_loop:
  push eax
  push edx
  mov edx, RowStart
  mov edi, [edx]
  mov esi, [edx + 4]
  add edx, 4
  mov RowStart, edx
  sub esi, edi
  jle @next_row
  mov ecx, OpsBase
  lea edx, [ecx + edi * 4]
  lea esi, [edx + esi * 4]
@run_loop:
  cmp edx, esi
  jae @next_row
  push esi
  mov edi, [edx]
  add edx, 4
  mov esi, edx
  mov ecx, edi
  and ecx, $FFFF
  shr edi, 16
  lea edi, [eax + edi * 4]
  lea edx, [esi + ecx * 4]
  rep movsd
  pop esi
  jmp @run_loop
@next_row:
  pop edx
  pop eax
  add eax, edx
  dec ebx
  jnz @row_loop
@done:
  pop edi
  pop esi
  pop ebx
end;

procedure BlitOpaqueRleClippedAsm(DstBase: Pointer; DstStrideBytes: Integer;
  Ops, RowStart: Pointer; RowCount, LocalL, LocalR: Integer);
var
  OpsBase, EndPtr: Pointer;
  StrideBytes: Integer;
asm
  push ebx
  push esi
  push edi
  mov OpsBase, ecx
  mov StrideBytes, edx
  mov ebx, RowCount
  test ebx, ebx
  jle @done
  cld
@row_loop:
  mov edx, RowStart
  mov edi, [edx]
  mov esi, [edx + 4]
  add edx, 4
  mov RowStart, edx
  sub esi, edi
  jle @next_row
  mov ecx, OpsBase
  lea edx, [ecx + edi * 4]
  lea esi, [edx + esi * 4]
  mov EndPtr, esi
@run_loop:
  cmp edx, EndPtr
  jae @next_row
  mov edi, [edx]          { Tag = (RelX shl 16) or Len }
  add edx, 4
  mov ecx, edi
  and ecx, $FFFF          { Len }
  shr edi, 16             { X0 = RelX }
  lea esi, [edi + ecx]    { X1 = X0 + Len }
  cmp esi, LocalL
  jle @skip_run
  cmp edi, LocalR
  jge @skip_run
  { Intersect [X0..X1] with [LocalL..LocalR] }
  push edx                { save SrcBase }
  push ecx                { save full Len }
  mov ecx, LocalL
  cmp edi, ecx
  jge @no_left_clip
  sub ecx, edi            { Skip = LocalL - X0 }
  add edi, ecx            { X0 = LocalL }
  lea edx, [edx + ecx * 4]
@no_left_clip:
  mov ecx, LocalR
  cmp esi, ecx
  jle @no_right_clip
  mov esi, ecx
@no_right_clip:
  sub esi, edi            { CopyLen = min(X1, LocalR) - max(X0, LocalL) }
  jle @after_copy
  mov ecx, esi
  mov esi, edx            { Src }
  lea edi, [eax + edi * 4] { Dst = DstRow + X0 * 4 }
  rep movsd
@after_copy:
  pop ecx                 { full Len }
  pop edx                 { SrcBase }
@skip_run:
  lea edx, [edx + ecx * 4]
  jmp @run_loop
@next_row:
  add eax, StrideBytes
  dec ebx
  jnz @row_loop
@done:
  pop edi
  pop esi
  pop ebx
end;

procedure BlitRle(var Dest: TDibSurface; DestX, DestY: Integer; Sprite: PRleSprite);
var
  Stride, R, RowCount, Idx, EndIdx, RelX, Len, K: Integer;
  Tag, Kind: LongWord;
  Ops: PLongWordArray;
  RowStart: PIntegerArray;
  DstRow: PLongWordArray;
  P, S: PLongWord;
begin
  if (Sprite = nil) or (Sprite^.MaxX <= Sprite^.MinX) then Exit;
  if (DestX + Sprite^.MinX >= 0) and (DestY + Sprite^.MinY >= 0) and
     (DestX + Sprite^.MaxX <= Dest.Width) and (DestY + Sprite^.MaxY <= Dest.Height) then
  begin
    if not Sprite^.HasPartialMask then
    begin
      BlitOpaqueRleUnclippedAsm(@Dest.Bits^[(DestY + Sprite^.MinY) * Dest.Width + DestX],
        Dest.Width shl 2, Sprite^.Ops, Sprite^.RowStart, Sprite^.MaxY - Sprite^.MinY);
      Exit;
    end;
    Stride := Dest.Width;
    Ops := Sprite^.Ops;
    RowStart := Sprite^.RowStart;
    DstRow := @Dest.Bits^[(DestY + Sprite^.MinY) * Stride + DestX];
    RowCount := Sprite^.MaxY - Sprite^.MinY;
    for R := 0 to RowCount - 1 do
    begin
      Idx := RowStart^[R];
      EndIdx := RowStart^[R + 1];
      while Idx < EndIdx do
      begin
        Tag := Ops^[Idx];
        Inc(Idx);
        Kind := Tag shr 30;
        RelX := (Tag shr 16) and $3FFF;
        Len := Tag and $FFFF;
        if Kind = 0 then
        begin
          P := @DstRow^[RelX];
          if Len <= 4 then
          begin
            S := @Ops^[Idx];
            P^ := S^;
            if Len >= 2 then begin Inc(P); Inc(S); P^ := S^; end;
            if Len >= 3 then begin Inc(P); Inc(S); P^ := S^; end;
            if Len = 4 then begin Inc(P); Inc(S); P^ := S^; end;
          end
          else
            Move(Ops^[Idx], P^, Len shl 2);
          Inc(Idx, Len);
        end
        else if Kind = 1 then
        begin
          P := @DstRow^[RelX];
          S := @Ops^[Idx];
          for K := 0 to Len - 1 do
          begin
            P^ := (P^ and S^) xor PLongWord(LongWord(S) + 4)^;
            Inc(P);
            Inc(S, 2);
          end;
          Inc(Idx, Len shl 1);
        end
        else
        begin
          P := @DstRow^[RelX];
          S := @Ops^[Idx];
          for K := 0 to Len - 1 do
          begin
            P^ := (P^ and S^) or PLongWord(LongWord(S) + 4)^;
            Inc(P);
            Inc(S, 2);
          end;
          Inc(Idx, Len shl 1);
        end;
      end;
      Inc(PByte(DstRow), Stride shl 2);
    end;
    Exit;
  end;
  BlitRleClipped(Dest, DestX, DestY, Sprite, 0, 0, Dest.Width, Dest.Height);
end;

procedure BlitRleClipped(var Dest: TDibSurface; DestX, DestY: Integer; Sprite: PRleSprite;
  ClipL, ClipT, ClipR, ClipB: Integer);
var
  CL, CT, CR, CB, Y0, Y1, LocalL, LocalR: Integer;
  Stride, R, RStart, REnd, Idx, EndIdx, RelX, Len, X0, X1, Skip, CopyLen, K: Integer;
  Tag, Kind: LongWord;
  Ops: PLongWordArray;
  RowStart: PIntegerArray;
  DstRow: PLongWordArray;
  P, S: PLongWord;
begin
  if (Sprite = nil) or (Sprite^.MaxX <= Sprite^.MinX) then Exit;
  CL := ClipL; if CL < 0 then CL := 0;
  CT := ClipT; if CT < 0 then CT := 0;
  CR := ClipR; if CR > Dest.Width then CR := Dest.Width;
  CB := ClipB; if CB > Dest.Height then CB := Dest.Height;
  if (CL >= CR) or (CT >= CB) then Exit;

  if DestX + Sprite^.MinX >= CR then Exit;
  if DestX + Sprite^.MaxX <= CL then Exit;
  Y0 := DestY + Sprite^.MinY;
  Y1 := DestY + Sprite^.MaxY;
  if (Y0 >= CB) or (Y1 <= CT) then Exit;

  if Y0 < CT then RStart := CT - Y0 else RStart := 0;
  if Y1 > CB then REnd := CB - Y0 else REnd := Y1 - Y0;
  LocalL := CL - DestX;
  LocalR := CR - DestX;

  if not Sprite^.HasPartialMask then
  begin
    BlitOpaqueRleClippedAsm(@Dest.Bits^[(Y0 + RStart) * Dest.Width + DestX],
      Dest.Width shl 2, Sprite^.Ops, @Sprite^.RowStart^[RStart], REnd - RStart, LocalL, LocalR);
    Exit;
  end;

  Stride := Dest.Width;
  Ops := Sprite^.Ops;
  RowStart := Sprite^.RowStart;
  DstRow := @Dest.Bits^[(Y0 + RStart) * Stride + DestX];

  for R := RStart to REnd - 1 do
  begin
    Idx := RowStart^[R];
    EndIdx := RowStart^[R + 1];
    while Idx < EndIdx do
    begin
      Tag := Ops^[Idx];
      Inc(Idx);
      Kind := Tag shr 30;
      RelX := (Tag shr 16) and $3FFF;
      Len := Tag and $FFFF;
      X0 := RelX;
      X1 := RelX + Len;
      if (X1 > LocalL) and (X0 < LocalR) then
      begin
        if X0 < LocalL then Skip := LocalL - X0 else Skip := 0;
        if X1 > LocalR then CopyLen := LocalR - (X0 + Skip) else CopyLen := X1 - (X0 + Skip);
        if Kind = 0 then
        begin
          P := @DstRow^[X0 + Skip];
          if CopyLen <= 4 then
          begin
            S := @Ops^[Idx + Skip];
            P^ := S^;
            if CopyLen >= 2 then begin Inc(P); Inc(S); P^ := S^; end;
            if CopyLen >= 3 then begin Inc(P); Inc(S); P^ := S^; end;
            if CopyLen = 4 then begin Inc(P); Inc(S); P^ := S^; end;
          end
          else
            Move(Ops^[Idx + Skip], P^, CopyLen shl 2);
        end
        else if Kind = 1 then
        begin
          P := @DstRow^[X0 + Skip];
          S := @Ops^[Idx + (Skip shl 1)];
          for K := 0 to CopyLen - 1 do
          begin
            P^ := (P^ and S^) xor PLongWord(LongWord(S) + 4)^;
            Inc(P);
            Inc(S, 2);
          end;
        end
        else
        begin
          P := @DstRow^[X0 + Skip];
          S := @Ops^[Idx + (Skip shl 1)];
          for K := 0 to CopyLen - 1 do
          begin
            P^ := (P^ and S^) or PLongWord(LongWord(S) + 4)^;
            Inc(P);
            Inc(S, 2);
          end;
        end;
      end;
      if Kind = 0 then Inc(Idx, Len) else Inc(Idx, Len shl 1);
    end;
    Inc(PByte(DstRow), Stride shl 2);
  end;
end;

procedure BlitRawAtlasOp(Dest: PDibSurface; AtlasIdx, LogicalX, LogicalY, LogicalW, LogicalH,
  SrcX, SrcY: Integer; RasterOp: LongInt);
var
  Atlas: PDibSurface;
  Scale, DX, DY, DW, DH, SX, SY, Y, X: Integer;
  DstRow, SrcRow: PLongWord;
begin
  Atlas := @AtlasDibs[TMapAtlasKind(AtlasIdx)];
  if Atlas^.Bits = nil then Exit;
  Scale := MapScale;
  if Scale < 1 then Scale := 1;
  DX := LogicalX * Scale;
  DY := LogicalY * Scale;
  DW := LogicalW * Scale;
  DH := LogicalH * Scale;
  SX := SrcX * Scale;
  SY := SrcY * Scale;

  if DX < 0 then begin Inc(SX, -DX); Inc(DW, DX); DX := 0; end;
  if DY < 0 then begin Inc(SY, -DY); Inc(DH, DY); DY := 0; end;
  if SX < 0 then begin Inc(DX, -SX); Inc(DW, SX); SX := 0; end;
  if SY < 0 then begin Inc(DY, -SY); Inc(DH, SY); SY := 0; end;
  if DX + DW > Dest^.Width then DW := Dest^.Width - DX;
  if DY + DH > Dest^.Height then DH := Dest^.Height - DY;
  if SX + DW > Atlas^.Width then DW := Atlas^.Width - SX;
  if SY + DH > Atlas^.Height then DH := Atlas^.Height - SY;
  if (DW <= 0) or (DH <= 0) then Exit;

  if RasterOp = SRCCOPY then
  begin
    for Y := 0 to DH - 1 do
      Move(Atlas^.Bits^[(SY + Y) * Atlas^.Width + SX],
        Dest^.Bits^[(DY + Y) * Dest^.Width + DX], DW shl 2);
  end
  else if RasterOp = SRCPAINT then
  begin
    for Y := 0 to DH - 1 do
    begin
      DstRow := @Dest^.Bits^[(DY + Y) * Dest^.Width + DX];
      SrcRow := @Atlas^.Bits^[(SY + Y) * Atlas^.Width + SX];
      for X := 0 to DW - 1 do
      begin
        DstRow^ := DstRow^ or SrcRow^;
        Inc(DstRow);
        Inc(SrcRow);
      end;
    end;
  end
  else if RasterOp = SRCAND then
  begin
    for Y := 0 to DH - 1 do
    begin
      DstRow := @Dest^.Bits^[(DY + Y) * Dest^.Width + DX];
      SrcRow := @Atlas^.Bits^[(SY + Y) * Atlas^.Width + SX];
      for X := 0 to DW - 1 do
      begin
        DstRow^ := DstRow^ and SrcRow^;
        Inc(DstRow);
        Inc(SrcRow);
      end;
    end;
  end
  else if RasterOp = SRCINVERT then
  begin
    for Y := 0 to DH - 1 do
    begin
      DstRow := @Dest^.Bits^[(DY + Y) * Dest^.Width + DX];
      SrcRow := @Atlas^.Bits^[(SY + Y) * Atlas^.Width + SX];
      for X := 0 to DW - 1 do
      begin
        DstRow^ := DstRow^ xor SrcRow^;
        Inc(DstRow);
        Inc(SrcRow);
      end;
    end;
  end;
end;

procedure FlushPendingMask;
begin
  if not PendingMask then Exit;
  PendingMask := False;
  BlitRawAtlasOp(PendDest, PendAtlas, PendX, PendY, PendW, PendH, PendMaskX, PendMaskY, SRCAND);
end;

procedure MarkBackingDirtyRect(L, T, R, B: Integer);
begin
  if not HasMapSurfaces then Exit;
  Inc(BackingGenVal);
  if L < 0 then L := 0;
  if T < 0 then T := 0;
  if R > BackingDib.Width then R := BackingDib.Width;
  if B > BackingDib.Height then B := BackingDib.Height;
  if (L >= R) or (T >= B) then Exit;
  if not BackingDirty then
  begin
    BackingDirty := True;
    BackingDirtyFull := False;
    BackingDirtyBox := Rect(L, T, R, B);
  end
  else if not BackingDirtyFull then
  begin
    if L < BackingDirtyBox.Left then BackingDirtyBox.Left := L;
    if T < BackingDirtyBox.Top then BackingDirtyBox.Top := T;
    if R > BackingDirtyBox.Right then BackingDirtyBox.Right := R;
    if B > BackingDirtyBox.Bottom then BackingDirtyBox.Bottom := B;
  end;
  FrameSynced := False;
end;

procedure MarkBackingDirtyFull;
begin
  if not HasMapSurfaces then Exit;
  Inc(BackingGenVal);
  BackingDirty := True;
  BackingDirtyFull := True;
  BackingDirtyBox := Rect(0, 0, BackingDib.Width, BackingDib.Height);
  FrameSynced := False;
end;

function HasBackingDirty: Boolean;
begin
  Result := BackingDirty;
end;

procedure CopyDibRect(var Dest, Src: TDibSurface; L, T, R, B: Integer);
begin
  if L < 0 then L := 0;
  if T < 0 then T := 0;
  if R > Dest.Width then R := Dest.Width;
  if B > Dest.Height then B := Dest.Height;
  if R > Src.Width then R := Src.Width;
  if B > Src.Height then B := Src.Height;
  if (L >= R) or (T >= B) then Exit;
  if (L = 0) and (R = Dest.Width) and (Dest.Width = Src.Width) then
  begin
    CopyRect32(@Dest.Bits^[T * Dest.Width], @Src.Bits^[T * Src.Width],
      (B - T) * Dest.Width, 1, 0, 0);
    Exit;
  end;
  CopyRect32(@Dest.Bits^[T * Dest.Width + L], @Src.Bits^[T * Src.Width + L],
    R - L, B - T, Dest.Width shl 2, Src.Width shl 2);
end;

procedure FillDibBlack(var Dest: TDibSurface; L, T, R, B: Integer);
var
  Y, Bytes, Stride: Integer;
  DstP: PByte;
begin
  if L < 0 then L := 0;
  if T < 0 then T := 0;
  if R > Dest.Width then R := Dest.Width;
  if B > Dest.Height then B := Dest.Height;
  if (L >= R) or (T >= B) then Exit;
  if (L = 0) and (R = Dest.Width) then
  begin
    FillChar(Dest.Bits^[T * Dest.Width], (B - T) * Dest.Width * 4, 0);
    Exit;
  end;
  Bytes := (R - L) shl 2;
  Stride := Dest.Width shl 2;
  DstP := PByte(@Dest.Bits^[T * Dest.Width + L]);
  for Y := T to B - 1 do
  begin
    FillChar(DstP^, Bytes, 0);
    Inc(DstP, Stride);
  end;
end;

procedure ScrollDibSelf(var Surf: TDibSurface; DstX, DstY, W, H, SrcX, SrcY: Integer);
var
  Y, Bytes, Stride: Integer;
begin
  if DstX < 0 then begin Inc(SrcX, -DstX); Inc(W, DstX); DstX := 0; end;
  if DstY < 0 then begin Inc(SrcY, -DstY); Inc(H, DstY); DstY := 0; end;
  if SrcX < 0 then begin Inc(DstX, -SrcX); Inc(W, SrcX); SrcX := 0; end;
  if SrcY < 0 then begin Inc(DstY, -SrcY); Inc(H, SrcY); SrcY := 0; end;
  if DstX + W > Surf.Width then W := Surf.Width - DstX;
  if SrcX + W > Surf.Width then W := Surf.Width - SrcX;
  if DstY + H > Surf.Height then H := Surf.Height - DstY;
  if SrcY + H > Surf.Height then H := Surf.Height - SrcY;
  if (W <= 0) or (H <= 0) then Exit;
  Bytes := W shl 2;
  Stride := Surf.Width;
  if DstY <= SrcY then
    for Y := 0 to H - 1 do
      Move(Surf.Bits^[(SrcY + Y) * Stride + SrcX], Surf.Bits^[(DstY + Y) * Stride + DstX], Bytes)
  else
    for Y := H - 1 downto 0 do
      Move(Surf.Bits^[(SrcY + Y) * Stride + SrcX], Surf.Bits^[(DstY + Y) * Stride + DstX], Bytes);
end;

function TryMapSpriteBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt): Boolean;
var
  Dest: PDibSurface;
  AtlasIdx, Scale: Integer;
  Sprite: PRleSprite;
begin
  Result := False;
  Dest := FindDestSurface(DestDC);
  if Dest = nil then Exit;
  AtlasIdx := FindAtlasByDC(SourceDC);
  if AtlasIdx < 0 then Exit;
  Result := True;
  if (W <= 0) or (H <= 0) then Exit;
  Scale := MapScale;
  if Scale < 1 then Scale := 1;
  if Dest = @BackingDib then
    MarkBackingDirtyRect(X * Scale, Y * Scale, (X + W) * Scale, (Y + H) * Scale);

  if RasterOp = SRCAND then
  begin
    if PendingMask then FlushPendingMask;
    PendingMask := True;
    PendDest := Dest;
    PendAtlas := AtlasIdx;
    PendX := X;
    PendY := Y;
    PendW := W;
    PendH := H;
    PendMaskX := SourceX;
    PendMaskY := SourceY;
    Exit;
  end;

  if (RasterOp = SRCINVERT) or (RasterOp = SRCPAINT) then
  begin
    if PendingMask and (PendDest = Dest) and (PendAtlas = AtlasIdx) and
       (PendX = X) and (PendY = Y) and (PendW = W) and (PendH = H) then
    begin
      PendingMask := False;
      Sprite := GetOrBuildRle(AtlasIdx, Ord(RasterOp = SRCPAINT),
        SourceX, SourceY, PendMaskX, PendMaskY, W, H);
      BlitRle(Dest^, X * Scale, Y * Scale, Sprite);
      Exit;
    end;
    if PendingMask then FlushPendingMask;
    BlitRawAtlasOp(Dest, AtlasIdx, X, Y, W, H, SourceX, SourceY, RasterOp);
    Exit;
  end;

  if PendingMask then FlushPendingMask;
  BlitRawAtlasOp(Dest, AtlasIdx, X, Y, W, H, SourceX, SourceY, RasterOp);
end;

function TryMapSurfaceBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt): Boolean;
var
  Dest, Src: PDibSurface;
  Scale: Integer;
begin
  Result := False;
  Dest := FindDestSurface(DestDC);
  if Dest = nil then Exit;
  if PendingMask then FlushPendingMask;
  Scale := MapScale;
  if Scale < 1 then Scale := 1;

  if RasterOp = BLACKNESS then
  begin
    FillDibBlack(Dest^, X * Scale, Y * Scale, (X + W) * Scale, (Y + H) * Scale);
    if Dest = @BackingDib then
      MarkBackingDirtyRect(X * Scale, Y * Scale, (X + W) * Scale, (Y + H) * Scale);
    Result := True;
    Exit;
  end;

  if RasterOp = SRCCOPY then
  begin
    Src := FindDestSurface(SourceDC);
    if Src = Dest then
    begin
      ScrollDibSelf(Dest^, X * Scale, Y * Scale, W * Scale, H * Scale, SourceX * Scale, SourceY * Scale);
      if Dest = @BackingDib then MarkBackingDirtyFull;
      Result := True;
      Exit;
    end
    else if Src <> nil then
    begin
      CopyDibRect(Dest^, Src^, X * Scale, Y * Scale, (X + W) * Scale, (Y + H) * Scale);
      Result := True;
      Exit;
    end;
  end;
end;

procedure RestoreBackingRect(LogicalX, LogicalY, LogicalW, LogicalH: Integer);
var
  Scale: Integer;
begin
  if not HasMapSurfaces then Exit;
  if PendingMask then FlushPendingMask;
  Scale := MapScale;
  if Scale < 1 then Scale := 1;
  CopyDibRect(FrameDib, BackingDib, LogicalX * Scale, LogicalY * Scale,
    (LogicalX + LogicalW) * Scale, (LogicalY + LogicalH) * Scale);
end;

procedure EnsureFrameSynced;
begin
  if not HasMapSurfaces then Exit;
  if PendingMask then FlushPendingMask;
  if not FrameSynced then
  begin
    if BackingDirty and not BackingDirtyFull then
      CopyDibRect(FrameDib, BackingDib, BackingDirtyBox.Left, BackingDirtyBox.Top,
        BackingDirtyBox.Right, BackingDirtyBox.Bottom)
    else
      CopyDibRect(FrameDib, BackingDib, 0, 0, BackingDib.Width, BackingDib.Height);
    FrameSynced := True;
  end;
end;

procedure SyncBackingToFrame(var OutDirty: TRect; var OutFull: Boolean);
begin
  if PendingMask then FlushPendingMask;
  OutFull := BackingDirtyFull or not FrameSynced;
  if OutFull then
  begin
    CopyDibRect(FrameDib, BackingDib, 0, 0, BackingDib.Width, BackingDib.Height);
    OutDirty := Rect(0, 0, BackingDib.Width, BackingDib.Height);
  end
  else if BackingDirty then
  begin
    OutDirty := BackingDirtyBox;
    CopyDibRect(FrameDib, BackingDib, OutDirty.Left, OutDirty.Top, OutDirty.Right, OutDirty.Bottom);
  end
  else
    OutDirty := Rect(0, 0, 0, 0);
  BackingDirty := False;
  BackingDirtyFull := False;
  FrameSynced := True;
end;

procedure MarkFrameValid;
begin
  FrameSynced := True;
end;

procedure MarkFrameNeedsSync;
begin
  FrameSynced := False;
end;

procedure PresentDirtyRects(MainHandle: HWND; MapLeft, MapTop, MapVisW, MapVisH: Integer;
  const Rects: array of TRect; Count: Integer; FullPresent: Boolean);
var
  DC: HDC;
  Merged: array[0..MaxMergedRects - 1] of TRect;
  Areas: array[0..MaxMergedRects - 1] of Integer;
  MergedCount, I, J, BestJ, BestWaste, Waste, TotalArea, FullArea: Integer;
  R, U: TRect;
  RArea, UArea: Integer;
begin
  if not HasMapSurfaces or (MainHandle = 0) or (MapVisW <= 0) or (MapVisH <= 0) then Exit;
  if PendingMask then FlushPendingMask;
  if MapVisW > FrameDib.Width then MapVisW := FrameDib.Width;
  if MapVisH > FrameDib.Height then MapVisH := FrameDib.Height;

  if FullPresent then
  begin
    DC := GetDCEx(MainHandle, 0, DCX_CACHE or DCX_CLIPCHILDREN);
    if DC <> 0 then
    begin
      BitBlt(DC, MapLeft, MapTop, MapVisW, MapVisH, FrameDib.DC, 0, 0, SRCCOPY);
      ReleaseDC(MainHandle, DC);
    end;
    Exit;
  end;

  if Count <= 0 then Exit;
  MergedCount := 0;
  TotalArea := 0;
  FullArea := MapVisW * MapVisH;

  for I := 0 to Count - 1 do
  begin
    R := Rects[I];
    if R.Left < 0 then R.Left := 0;
    if R.Top < 0 then R.Top := 0;
    if R.Right > MapVisW then R.Right := MapVisW;
    if R.Bottom > MapVisH then R.Bottom := MapVisH;
    if (R.Left >= R.Right) or (R.Top >= R.Bottom) then Continue;
    RArea := (R.Right - R.Left) * (R.Bottom - R.Top);

    BestJ := -1;
    BestWaste := MaxInt;
    for J := 0 to MergedCount - 1 do
    begin
      if R.Left < Merged[J].Left then U.Left := R.Left else U.Left := Merged[J].Left;
      if R.Top < Merged[J].Top then U.Top := R.Top else U.Top := Merged[J].Top;
      if R.Right > Merged[J].Right then U.Right := R.Right else U.Right := Merged[J].Right;
      if R.Bottom > Merged[J].Bottom then U.Bottom := R.Bottom else U.Bottom := Merged[J].Bottom;
      UArea := (U.Right - U.Left) * (U.Bottom - U.Top);
      Waste := UArea - Areas[J] - RArea;
      if Waste < BestWaste then
      begin
        BestWaste := Waste;
        BestJ := J;
      end;
    end;

    if (BestJ >= 0) and ((BestWaste <= MergeWasteThreshold) or (MergedCount >= MaxMergedRects)) then
    begin
      if R.Left < Merged[BestJ].Left then Merged[BestJ].Left := R.Left;
      if R.Top < Merged[BestJ].Top then Merged[BestJ].Top := R.Top;
      if R.Right > Merged[BestJ].Right then Merged[BestJ].Right := R.Right;
      if R.Bottom > Merged[BestJ].Bottom then Merged[BestJ].Bottom := R.Bottom;
      Dec(TotalArea, Areas[BestJ]);
      Areas[BestJ] := (Merged[BestJ].Right - Merged[BestJ].Left) * (Merged[BestJ].Bottom - Merged[BestJ].Top);
      Inc(TotalArea, Areas[BestJ]);
    end
    else if MergedCount < MaxMergedRects then
    begin
      Merged[MergedCount] := R;
      Areas[MergedCount] := RArea;
      Inc(MergedCount);
      Inc(TotalArea, RArea);
    end
    else
    begin
      { Fallback merge into slot 0 }
      if R.Left < Merged[0].Left then Merged[0].Left := R.Left;
      if R.Top < Merged[0].Top then Merged[0].Top := R.Top;
      if R.Right > Merged[0].Right then Merged[0].Right := R.Right;
      if R.Bottom > Merged[0].Bottom then Merged[0].Bottom := R.Bottom;
      Dec(TotalArea, Areas[0]);
      Areas[0] := (Merged[0].Right - Merged[0].Left) * (Merged[0].Bottom - Merged[0].Top);
      Inc(TotalArea, Areas[0]);
    end;
  end;

  if MergedCount = 0 then Exit;

  { Second-pass coalesce on the small merged list so overlapping boxes combine cleanly. }
  I := 0;
  while I < MergedCount do
  begin
    J := I + 1;
    while J < MergedCount do
    begin
      if Merged[J].Left < Merged[I].Left then U.Left := Merged[J].Left else U.Left := Merged[I].Left;
      if Merged[J].Top < Merged[I].Top then U.Top := Merged[J].Top else U.Top := Merged[I].Top;
      if Merged[J].Right > Merged[I].Right then U.Right := Merged[J].Right else U.Right := Merged[I].Right;
      if Merged[J].Bottom > Merged[I].Bottom then U.Bottom := Merged[J].Bottom else U.Bottom := Merged[I].Bottom;
      UArea := (U.Right - U.Left) * (U.Bottom - U.Top);
      if UArea - Areas[I] - Areas[J] <= MergeWasteThreshold then
      begin
        Dec(TotalArea, Areas[I] + Areas[J]);
        Merged[I] := U;
        Areas[I] := UArea;
        Inc(TotalArea, UArea);
        Dec(MergedCount);
        if J < MergedCount then
        begin
          Merged[J] := Merged[MergedCount];
          Areas[J] := Areas[MergedCount];
        end;
      end
      else
        Inc(J);
    end;
    Inc(I);
  end;

  { Compute overall bounding box; if it is nearly tight, one BitBlt beats multiple calls. }
  U := Merged[0];
  for I := 1 to MergedCount - 1 do
  begin
    if Merged[I].Left < U.Left then U.Left := Merged[I].Left;
    if Merged[I].Top < U.Top then U.Top := Merged[I].Top;
    if Merged[I].Right > U.Right then U.Right := Merged[I].Right;
    if Merged[I].Bottom > U.Bottom then U.Bottom := Merged[I].Bottom;
  end;
  UArea := (U.Right - U.Left) * (U.Bottom - U.Top);

  DC := GetDCEx(MainHandle, 0, DCX_CACHE or DCX_CLIPCHILDREN);
  if DC = 0 then Exit;
  try
    if (UArea * 100 >= FullArea * 85) and (TotalArea * 100 >= FullArea * 60) then
      BitBlt(DC, MapLeft, MapTop, MapVisW, MapVisH, FrameDib.DC, 0, 0, SRCCOPY)
    else if (MergedCount > 1) and ((UArea - TotalArea) <= MergeWasteThreshold * MergedCount) then
      BitBlt(DC, MapLeft + U.Left, MapTop + U.Top, U.Right - U.Left, U.Bottom - U.Top,
        FrameDib.DC, U.Left, U.Top, SRCCOPY)
    else
      for I := 0 to MergedCount - 1 do
        BitBlt(DC, MapLeft + Merged[I].Left, MapTop + Merged[I].Top,
          Merged[I].Right - Merged[I].Left, Merged[I].Bottom - Merged[I].Top,
          FrameDib.DC, Merged[I].Left, Merged[I].Top, SRCCOPY);
  finally
    ReleaseDC(MainHandle, DC);
  end;
end;

procedure InitSheetToAtlasMap;
var
  I: Integer;
begin
  for I := 0 to 17 do SheetToAtlasMap[I] := -1;
  SheetToAtlasMap[0] := Ord(PalmMapAtlas);
  SheetToAtlasMap[1] := Ord(House1MapAtlas);
  SheetToAtlasMap[2] := Ord(House6MapAtlas);
  SheetToAtlasMap[3] := Ord(GroundAnimation2MapAtlas);
  SheetToAtlasMap[4] := Ord(House5MapAtlas);
  SheetToAtlasMap[5] := Ord(AutoMapAtlas);
  SheetToAtlasMap[7] := Ord(GroundMapAtlas);
  SheetToAtlasMap[9] := Ord(House9MapAtlas);
  SheetToAtlasMap[11] := Ord(GroundAnimationMapAtlas);
  SheetToAtlasMap[15] := Ord(FlightMapAtlas);
end;

initialization
  InitSheetToAtlasMap;
finalization
  ReleaseAtlases;
  ReleaseMainMap;
  if CompileOps <> nil then FreeMem(CompileOps);
  if CompileRows <> nil then FreeMem(CompileRows);
  if MergePixels <> nil then FreeMem(MergePixels);
  if MergeMask <> nil then FreeMem(MergeMask);
end.
