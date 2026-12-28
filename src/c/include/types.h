/* types.h: types shared by every unit. */
#ifndef TYPES_H
#define TYPES_H

#include "platform.h"

/* An object, or memory, whatever its class; 32 bits to Borland, which then passes one as Delphi does. */
#ifdef __BORLANDC__
typedef uint32_t TObject;
#else
typedef void *TObject;
#endif
/* A Pascal method pointer (`procedure(...) of object`) */
typedef struct {
    void *Code, *Self;
} TMethod;
typedef struct {
    uint16_t ActorIndex;
    uint16_t Unused;
    uint16_t Key;
} TVisibleActorEntry; /* 6 bytes: ActorIndex +0, Key +4 */
typedef struct {
    int X, Y;
} TPoint;
typedef struct {
    uint16_t X, Y;
} TMapPoint;
typedef struct {
    int16_t X, Y;
} TGridPoint;
typedef uint16_t HDC; /* a Windows device context */
/* GFX.TCoordinateQueuePointers: three 256-byte buffers, count first */
typedef struct {
    uint8_t *Values, *XCoordinates, *YCoordinates;
} TCoordinateQueue;
typedef struct {
    int Left, Top, Right, Bottom;
} TRect;
typedef uint8_t TCaption[256]; /* string */
/* System file variables: a typed or untyped `file`, and `Text` */
typedef uint8_t TFile[128];
typedef uint8_t TText[256];
/* SysUtils.TSearchRec */
typedef struct {
    uint8_t Fill[21], Attributes;
    int32_t Time, Size;
    uint8_t Name[14]; /* string[12] */
} TSearchRec;
#define ANY_FILE 0x3F
typedef int (*TGetSize)(void *Self);
typedef void (*TSetSize)(int Value, void *Self);
typedef void (*TAssign)(void *Source, void *Self);
typedef void (*TLoadFromFile)(uint8_t *FileName, void *Self);
typedef uint8_t (*TPointerMethod)(uint16_t X, uint16_t Y, TObject Image, void *Self);
typedef void (*TDrawMethod)(TObject C, void *Self);
typedef uint8_t *PTileByteGrid;
typedef struct {
    int Left, Top, Right, Bottom;
} TItemBounds;
/* INFOBOXU.TMapFileNameNode: one map file name in a singly linked list. */
typedef struct TMapFileNameNode {
    uint8_t Text[256]; /* string */
    struct TMapFileNameNode *Next;
} TMapFileNameNode;
/* HIGHSCOR.THighScoreEntry: one category's entry in a high score row; the texts are string[20]. */
typedef struct {
    uint8_t EntryLabelText[21];
    uint8_t RecordedDateText[21];
    int32_t RatingScore;
    uint8_t NetWorthText[21];
} THighScoreEntry;
/* pas2bcc compiles the English game with ENGLISH alone. */
#if defined(ENGLISH) && !defined(EXPANDED)
#define EXPANDED
#endif
#ifdef EXPANDED
#define HIGH_SCORE_CATEGORIES 14
#else
#define HIGH_SCORE_CATEGORIES 7
#endif
typedef THighScoreEntry THighScoreRow[HIGH_SCORE_CATEGORIES];
typedef THighScoreEntry TLegacyHighScoreRow[7]; /* as the score files keep them */
typedef void (*TRestoreMethod)(TObject C, void *Back, void *Self);
typedef uint8_t (*TListPointerMethod)(uint16_t X, uint16_t Y, uint8_t Shift, TObject Image, void *Self);
typedef void (*TFarMethod)(void *Self);
typedef void (*TSetBounds)(int Left, int Top, int Width, int Height, void *Self);
typedef void (*TVirtualProc)(void *Self);
typedef uint16_t (*TAtlasCoordinate)(uint16_t CellX, uint16_t CellY);
typedef void (*TPlainMethod)(void *Self);

#define IN_RANGE(Value, First, Last) ((Value) >= (First) && (Value) <= (Last))

/* The 16-bit halves of a 32-bit variable, read or written in place. */
#define LOW_WORD(Long) (((uint16_t *)&(Long))[0])
#define HIGH_WORD(Long) (((uint16_t *)&(Long))[1])
#define LOW_INT(Long) (((int *)&(Long))[0])
#define HIGH_INT(Long) (((int *)&(Long))[1])
#define LOW_BYTE(Value) (((uint8_t *)&(Value))[0])

/* An object parameter as the address `@P^`, which Delphi pushes from ES:DI. */
#define REFERENCE(Object) (*(void **)&(Object))

/* Point's X and Y as one 32-bit value. */
#define POINT_BITS(Point) (*(int32_t *)&(Point))
/* The int Sum, computed as written: Borland would move or fold a constant inside it. */
#ifdef __BORLANDC__
#define UNFOLDED(Sum) ((int)(_AX = (Sum)))
#else
#define UNFOLDED(Sum) ((int)(Sum))
#endif
/* Map[X][Y] with Y evaluated first, as Delphi does, and held in DX. */
#ifdef __BORLANDC__
#define MAP_CELL(Map, X, Y) Map[(_DX = (Y), (X))][_DX]
#else
#define MAP_CELL(Map, X, Y) Map[X][Y]
#endif
/* Table[Row][Col] with the column's byte offset formed first, as Delphi does, and held in Register. */
#ifdef __BORLANDC__
#define FAR_CELL(Type, Table, Row, Col, Register)                                                                      \
    (*(Type *)(Register = (Col) * sizeof(Type), (uint8_t *)(Table)[Row] + Register))
#else
#define FAR_CELL(Type, Table, Row, Col, Register) ((Table)[Row][Col])
#endif
/* Table[Plane][Row][Col]: the column's offset first, in CX, then the row's, in DX */
#ifdef __BORLANDC__
#define FAR_CELL3(Type, Table, Plane, Row, Col)                                                                        \
    (*(Type *)(_CX = (Col) * sizeof(Type), _DX = (Row) * sizeof((Table)[0][0]), (uint8_t *)(Table)[Plane] + _DX + _CX))
#else
#define FAR_CELL3(Type, Table, Plane, Row, Col) ((Table)[Plane][Row][Col])
#endif
/* Table[Row][Col - First] of a table in the data segment, the column's offset first, in DX */
#ifdef __BORLANDC__
#define NEAR_CELL(Type, Table, Row, Col, First)                                                                        \
    (*(Type NEAR *)(_DX = (Col) * sizeof(Type),                                                                        \
                    &((uint8_t NEAR *)&(Table)[0][-(First)])[(Row) * sizeof((Table)[0]) + _DX]))
#else
#define NEAR_CELL(Type, Table, Row, Col, First) ((Table)[Row][(Col) - (First)])
#endif
/* Left Op Right with Right evaluated first, as Delphi does, and held in Register; WORD_RIGHT_FIRST is unsigned. */
#ifdef __BORLANDC__
#define RIGHT_FIRST(Register, Left, Op, Right) ((Register = (Right), Left) Op(int) Register)
#define WORD_RIGHT_FIRST(Register, Left, Op, Right) ((Register = (Right), Left) Op Register)
#else
#define RIGHT_FIRST(Register, Left, Op, Right) ((Left)Op(int)(Right))
#define WORD_RIGHT_FIRST(Register, Left, Op, Right) ((Left)Op(uint16_t)(Right))
#endif

/* Lo and Hi as one 32-bit value: under Borland they must be adjacent in memory, Hi above Lo (two pascal
   parameters with Hi declared first, or a TPoint's X and Y). */
#ifdef __BORLANDC__
#define MAKE_LONG(Lo, Hi) (*(int32_t *)&(Lo))
#else
#define MAKE_LONG(Lo, Hi) ((int32_t)((uint32_t)(uint16_t)(Hi) << 16 | (uint16_t)(Lo)))
#endif

#define CODE_LITERAL(Offset) ((uint8_t *)(((uint32_t)_CS << 16) | (Offset))) /* a constant in this code segment */
/* a Pascal string constant; the build makes it the CODE_LITERAL of its place */
#define CODE_TEXT(Text) ((uint8_t *)(Text))

#endif
