/* Alternative C phrasings of funcs.c procedures; NAME_Vn is compared with
   the reference for NAME. */
typedef unsigned char Byte;
typedef signed char ShortInt;
typedef unsigned short Word;
typedef struct { Byte pad[0x1b0]; Word MapScrollPixelX; Word MapScrollPixelY; } TOverviewWindow;
typedef struct { Word X; Word Y; } TPoint;

ShortInt near pascal GetOppositeCardinalDirection_V1(Byte Direction)
{ ShortInt Result; Result = ((int)Direction + 2) % 4; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V2(Byte Direction)
{ ShortInt Result; int t = Direction; t++; t++; Result = t % 4; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V3(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; Result = _AX % 4; return Result; }

Word far pascal ProjectOverviewPixelY_V1(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; Result = CellX + CellY; Result -= Window->MapScrollPixelY; return Result; }
Word far pascal ProjectOverviewPixelY_V2(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; _AX = CellX + CellY; Result = _AX - Window->MapScrollPixelY; return Result; }
Word far pascal ProjectOverviewPixelY_V3(Word CellX, Word CellY, TOverviewWindow far *Window)
{ Word Result; Result = -Window->MapScrollPixelY + (CellX + CellY); return Result; }

Byte near pascal PackedMapPositionsEqual_V1(TPoint Left, TPoint Right)
{ Byte Result; if (Left.X == Right.X && Left.Y == Right.Y) Result = 1; else Result = 0; return Result; }
Byte near pascal PackedMapPositionsEqual_V2(TPoint Left, TPoint Right)
{ Byte Result; if (Left.X != Right.X || Left.Y != Right.Y) _AL = 0; else _AL = 1; Result = _AL; return Result; }
Byte near pascal PackedMapPositionsEqual_V3(TPoint Left, TPoint Right)
{ Byte Result; Result = (Byte)(Left.X == Right.X && Left.Y == Right.Y); return Result; }
Byte near pascal PackedMapPositionsEqual_V4(TPoint Left, TPoint Right)
{ Byte Result; if (Left.X == Right.X && Left.Y == Right.Y) goto t; _AL = 0; goto e; t: _AL = 1; e: Result = _AL; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V4(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; Result = (int)_AX % 4; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V5(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; _CX = 4; Result = (int)_AX % (int)_CX; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V6(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; _CX = 4; _DX = (int)_AX % (int)_CX; _AL = _DL; Result = _AL; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V7(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; Result = (int)_AX % (int)(_CX = 4); return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V8(Byte Direction)
{ ShortInt Result; _AX = Direction; _AX++; _AX++; _CX = 4; _AX = (int)_AX % (int)_CX; Result = _AL; return Result; }
ShortInt near pascal GetOppositeCardinalDirection_V9(Byte Direction)
{ ShortInt Result; int t; _AX = Direction; _AX++; _AX++; t = _AX; Result = t % 4; return Result; }
