#define FP_OFF(p) ((unsigned)(p))
#define FP_SEG(p) ((unsigned)((unsigned long)(void far *)(p) >> 16))
#define MK_FP(s, o) ((void far *)(((unsigned long)(s) << 16) | (unsigned)(o)))
typedef unsigned char Byte;
typedef struct { Byte pad[4]; Byte Day; Byte Month; unsigned Year; } TCalendar;
Byte far pascal GetCalendarDay_V1(TCalendar far *Calendar)
{ Byte Result; _DI = FP_OFF(Calendar); _ES = FP_SEG(Calendar); Result = *(Byte far *)MK_FP(_ES, _DI + 4); return Result; }
Byte far pascal GetCalendarDay_V2(TCalendar far *Calendar)
{ Byte Result; register TCalendar near *p; _ES = FP_SEG(Calendar); p = (TCalendar near *)FP_OFF(Calendar); Result = *(Byte far *)MK_FP(_ES, (unsigned)&p->Day); return Result; }
Byte far pascal GetCalendarDay_V3(TCalendar far *Calendar)
{ Byte Result; TCalendar _seg *s = (TCalendar _seg *)FP_SEG(Calendar); register unsigned o = FP_OFF(Calendar); Result = *((Byte _seg *)s + o + 4); return Result; }
