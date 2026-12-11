/* Best Borland C++ 3.1 translations found so far (see README). _AX/_AL/_CX are
   Borland pseudo-register variables: plain C expressions the compiler
   evaluates in that register, not inline assembly. */
typedef unsigned char Byte;
typedef signed char ShortInt;
typedef unsigned short Word;

typedef struct { Byte pad[4]; Byte Day; Byte Month; Word Year; } TCalendar;
typedef struct { Byte pad[0x1b0]; Word MapScrollPixelX; Word MapScrollPixelY; } TOverviewWindow;
typedef struct { Word X; Word Y; } TPoint;

Byte far pascal GetCalendarDay(TCalendar far *Calendar)
{ Byte Result; Result = Calendar->Day; return Result; }

Byte far pascal GetCalendarMonth(TCalendar far *Calendar)
{ Byte Result; Result = Calendar->Month; return Result; }

Word far pascal GetCalendarYear(TCalendar far *Calendar)
{ Word Result; Result = Calendar->Year; return Result; }

Byte far pascal GetByteBufferCount(Byte far * far *Buffer)
{ Byte Result; Result = **Buffer; return Result; }

void far pascal ClearByteBuffer(Byte far * far *Buffer)
{ **Buffer = 0; }

extern Byte far pascal IsValidMapPoint(short X, short Y);
Byte far pascal IsValidPackedMapPoint(TPoint Point)
{ Byte Result; Result = IsValidMapPoint(Point.X, Point.Y); return Result; }

ShortInt near pascal GetOppositeCardinalDirection(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; _CX = 4; Result = (int)_AX % (int)_CX; return Result; }

Word far pascal ProjectOverviewPixelX(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; Result = ((CellX - CellY + 250) * 2) - Window->MapScrollPixelX; return Result; }

Word far pascal ProjectOverviewPixelY(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; _AX = CellX + CellY; Result = _AX - Window->MapScrollPixelY; return Result; }

Byte near pascal PackedMapPositionsEqual(TPoint Left, TPoint Right)
{ Byte Result; if (Left.X == Right.X && Left.Y == Right.Y) goto t; _AL = 0; goto e; t: _AL = 1; e: Result = _AL; return Result; }
