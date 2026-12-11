/* Hand translations of small Delphi 1 procedures, written in the form the
   Delphi code takes: Pascal calling convention, a Result local assigned then
   returned. Field offsets come from the reference disassembly. */
typedef unsigned char Byte;
typedef signed char ShortInt;
typedef unsigned short Word;

typedef struct { Byte pad[4]; Byte Day; Byte Month; Word Year; } TCalendar;
typedef struct { Byte pad[0x1b0]; Word MapScrollPixelX; Word MapScrollPixelY; } TOverviewWindow;
typedef struct { Word X; Word Y; } TPoint;

/* GFX 6:0x0382 */
Byte far pascal GetCalendarDay(TCalendar far *Calendar)
{ Byte Result; Result = Calendar->Day; return Result; }

/* GFX 6:0x0397 */
Byte far pascal GetCalendarMonth(TCalendar far *Calendar)
{ Byte Result; Result = Calendar->Month; return Result; }

/* GFX 6:0x03ac */
Word far pascal GetCalendarYear(TCalendar far *Calendar)
{ Word Result; Result = Calendar->Year; return Result; }

/* GFX 6:0x0c01 */
Byte far pascal GetByteBufferCount(Byte far * far *Buffer)
{ Byte Result; Result = **Buffer; return Result; }

/* GFX 6:0x0c18 */
void far pascal ClearByteBuffer(Byte far * far *Buffer)
{ **Buffer = 0; }

/* GFX 6:0x1fc2 */
extern Byte far pascal IsValidMapPoint(short X, short Y);
Byte far pascal IsValidPackedMapPoint(TPoint Point)
{ Byte Result; Result = IsValidMapPoint(Point.X, Point.Y); return Result; }

/* MAP 22:0x4bea (near) */
ShortInt near pascal GetOppositeCardinalDirection(Byte Direction)
{ ShortInt Result; Result = (int)(Direction + 2) % 4; return Result; }

/* UEMAP2 23:0x0422 */
Word far pascal ProjectOverviewPixelX(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; Result = ((CellX - CellY + 250) * 2) - Window->MapScrollPixelX; return Result; }

/* UEMAP2 23:0x0443 */
Word far pascal ProjectOverviewPixelY(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; Result = (CellX + CellY) - Window->MapScrollPixelY; return Result; }

/* SOUND 20:0x0002 (near) */
Byte near pascal PackedMapPositionsEqual(TPoint Left, TPoint Right)
{ Byte Result; Result = (Left.X == Right.X) && (Left.Y == Right.Y); return Result; }
