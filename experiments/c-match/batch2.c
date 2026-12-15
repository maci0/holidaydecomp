/* Second batch: string result, DS globals, LongInt, boolean chains.
   Offsets and helper argument order come from the reference disassembly. */
typedef unsigned char Byte;
typedef signed char ShortInt;
typedef unsigned short Word;
typedef char TMonthName[16];   /* string[15] */

/* System unit string copy (Dst := Copy(Src, 1, Max)); stack arguments only. */
extern void far pascal PStrNCpy(const char far *Src, char far *Dst, int Max);

typedef struct { TMonthName far *MonthNames; Byte Pad; Byte Month; } TCalendarText;
void far pascal GetCalendarMonthName(char far *Result, TCalendarText far *Calendar)
{ PStrNCpy(Calendar->MonthNames[Calendar->Month - 1], Result, 255); }
void far pascal GetCalendarMonthName_V1(char far *Result, TCalendarText far *Calendar)
{ PStrNCpy((char far *)Calendar->MonthNames + Calendar->Month * 16 - 16, Result, 255); }

extern ShortInt near MapFacing;
extern Byte far * near SlopeRotationTablePtr;
extern Word far pascal ReadBoundedTerrainSlopeKind(Word TileX, Word TileY);
Byte far pascal GetRotatedTileVariant(Word TileX, Word TileY)
{ Byte Result; Result = SlopeRotationTablePtr[MapFacing * 19 + ReadBoundedTerrainSlopeKind(TileX, TileY)]; return Result; }
Byte far pascal GetRotatedTileVariant_V1(Word TileX, Word TileY)
{ Byte Result; _DX = ReadBoundedTerrainSlopeKind(TileX, TileY); Result = *(SlopeRotationTablePtr + MapFacing * 19 + _DX); return Result; }

extern Byte far pascal GetRegionRoadOrBridgeFlag(Word RegionId, Word TileX, Word TileY);
extern Byte near pascal AreMapTileLayersClear(Word TileX, Word TileY);
Byte near pascal IsRegionTileClear(Word RegionId, Word TileX, Word TileY)
{ Byte Result; if (GetRegionRoadOrBridgeFlag(RegionId, TileX, TileY) != 0 && AreMapTileLayersClear(TileX, TileY)) goto t;
  _AL = 0; goto e; t: _AL = 1; e: Result = _AL; return Result; }

typedef struct { Byte Pad[0x49]; long AccountValues[1]; } TFinanceWindow;
void far pascal AddFinanceAccountValue(ShortInt AccountIndex, long Amount, TFinanceWindow far *Window)
{ Window->AccountValues[AccountIndex] = Window->AccountValues[AccountIndex] + Amount; }
void far pascal AddFinanceAccountValue_V1(ShortInt AccountIndex, long Amount, TFinanceWindow far *Window)
{ Window->AccountValues[AccountIndex] += Amount; }

typedef struct { int Top, Left, Width, Height; Byte Enabled; } TControlBounds;
Byte far pascal ControlContainsPoint(int PointerX, int PointerY, TControlBounds far *Bounds)
{ Byte Result;
  if (Bounds->Enabled != 0 && PointerX >= Bounds->Left && PointerY >= Bounds->Top &&
      Bounds->Left + Bounds->Width >= PointerX && Bounds->Top + Bounds->Height >= PointerY) goto t;
  _AL = 0; goto e; t: _AL = 1; e: Result = _AL; return Result; }

extern Byte near EndingFinanceColorState[];
extern Byte near LastActorCount;
extern long near Balances[];
long far pascal GetActorBalance(Byte Actor)
{ long Result;
  if (EndingFinanceColorState[0] == 0) {
    if (Actor >= 1 && Actor <= LastActorCount) Result = Balances[Actor]; else Result = 100000000L;
  } else Result = 100000000L;
  return Result; }
Byte far pascal ControlContainsPoint_V1(int PointerX, int PointerY, TControlBounds far *Bounds)
{ Byte Result;
  if (Bounds->Enabled == 0) goto f;
  _AX = PointerX; if ((int)_AX < Bounds->Left) goto f;
  _AX = PointerY; if ((int)_AX < Bounds->Top) goto f;
  _AX = Bounds->Left + Bounds->Width; if ((int)_AX < PointerX) goto f;
  _AX = Bounds->Top + Bounds->Height; if ((int)_AX >= PointerY) goto t;
  f: _AL = 0; goto e; t: _AL = 1; e: Result = _AL; return Result; }
