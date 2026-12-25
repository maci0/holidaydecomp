/* rtl.h: System and SysUtils routines, and asmopt pseudo-routines. */
#ifndef RTL_H
#define RTL_H

#include "types.h"

/* STRING RESULT */ extern void IntToStr(uint8_t *Result, int32_t Value); /* SysUtils */
extern void *GetMem(uint16_t Size);
/* System: an object constructor's entry, 0 when it could not allocate, and a destructor's exit. VmtOffset, passed in
   DI, is where the object holds its VMT offset. */
extern uint8_t ObjectInit(uint16_t VmtOffset);
extern void ObjectDone(uint16_t VmtOffset);
/* Delphi's exception blocks: TRY { .. } FINALLY { .. } END_FINALLY, TRY { .. } EXCEPT { .. } END_EXCEPT. asmopt.py replaces
   the calls with the exception frame. No `return` out of a block. */
extern void TryEnter(void);
extern void TryFinally(void);
extern void TryExcept(void);
extern void TryEnd(void);
extern void TryHandled(void);
#define TRY TryEnter();
#define FINALLY TryFinally();
#define END_FINALLY TryEnd();
#define EXCEPT TryExcept();
#define END_EXCEPT TryHandled();
#define INHERITED (_AX = 0, _AX) /* the VMT argument of an inherited constructor or destructor call */
extern void FreeMem(TObject P, uint16_t Size);
/* REF ARGS */ extern void BlockRead(void *F, void *Buf, uint16_t Count, uint16_t *Result);
/* REF ARGS */ extern void BlockWrite(void *F, void *Buf, uint16_t Count, uint16_t *Result);
extern void AssignFile(void *F, uint8_t *FileName);
extern void ResetFile(void *F, uint16_t RecordSize);
extern void RewriteFile(void *F, uint16_t RecordSize);
extern void CloseFile(void *F);
extern int IOResult(void);
extern void AssignText(void *F, uint8_t *FileName);
extern void ResetText(void *F);
extern void CloseText(void *F);
/* Read and ReadLn on a Text: each item's routine leaves F on the stack for the next, ReadEnd or ReadLnEnd takes it */
/* STRING RESULT */ extern void ReadString(void *F, uint8_t *S, uint16_t MaxLength);
/* FILE STAYS */ extern int32_t ReadInteger(void *F);
/* FILE STAYS */ extern uint8_t ReadChar(void *F);
extern void ReadEnd(void *F);
extern void ReadLnEnd(void *F);
#define READ_LINE(File, Line) ReadLnEnd((ReadString(File, Line, 255), File)) /* ReadLn(File, Line) */
extern uint8_t Eof(void *F);
extern int32_t FileSize(void *F);
extern void SeekFile(void *F, int32_t Position);
extern void SysHalt(void); /* System.Halt, exit code in AX */
#define Halt(Code) (_AX = (Code), SysHalt())
/* ReadLn(File, Line), or Halt(0) at the end of the file */
#define READ_LINE_OR_HALT(File, Line)                                                                                  \
    if (Eof(File) == 0) {                                                                                              \
        READ_LINE(File, Line);                                                                                         \
    } else                                                                                                             \
        Halt(0)
#define SKIP_LINE_OR_HALT(File) /* the same with ReadLn(File) */                                                       \
    if (Eof(File) == 0) {                                                                                              \
        ReadLnEnd(File);                                                                                               \
    } else                                                                                                             \
        Halt(0)
/* STRING RESULT */ extern void SysCopy(uint8_t *Temp, uint8_t *S, int Index,
                                        int Count);                           /* System: Copy(S, Index, Count) */
extern int32_t StrToInt(uint8_t *S);                                          /* SysUtils */
extern int FindFirst(uint8_t *Mask, uint16_t Attributes, TSearchRec *Search); /* SysUtils */
extern int FindNext(TSearchRec *Search);
extern uint8_t FileExists(uint8_t *FileName);                             /* SysUtils */
extern uint8_t DeleteFile(uint8_t *FileName);                             /* SysUtils */
extern int32_t SysLongDiv(void);                                          /* System: DX:AX / BX:CX, result in DX:AX */
/* STRING RESULT */ extern void PStrLoad(uint8_t *Temp, uint8_t *Source); /* System: Temp := Source */
/* REF ARGS */ extern void PStrStore(uint8_t *Source, uint8_t *Dest, uint8_t MaxLength); /* System string assignment */
/* STRING RESULT */ extern void PStrCat(uint8_t *Temp, uint8_t *Source); /* System: Temp := Temp + Source */
/* System string compare; the result comes back in the zero flag */
/* REF ARGS */ extern uint8_t PStrDiffer(uint8_t *Left, uint8_t *Right);
/* STRING RESULT */ extern void SysCharStr(uint8_t *Dest, uint8_t Ch);             /* System: Char -> string */
extern void SysInsert(uint8_t *Source, uint8_t *S, uint16_t MaxLength, int Index); /* System.Insert */
extern void SysDelete(uint8_t *S, int Index, int Count);                           /* System.Delete */
extern void CDECL
SysSetMask(void); /* System: AL element, AH 1, DX set size -> DX byte index, AL bit mask; name unverified */
/* Pascal `Element in Set`: Set is a byte array, one bit per element */
#ifdef __BORLANDC__
#define IN_SET(Set, Element)                                                                                           \
    ((_AL = (Element), _AH = 1, _DX = sizeof(Set), SysSetMask(), _BX = _DX, (Set)[_BX] & _AL) != 0)
#else
#define IN_SET(Set, Element) (((Set)[(Element) >> 3] & 1 << ((Element) & 7)) != 0)
#endif
/* `Element in Set` for a one-byte set, its Element in _CL */
#ifdef __BORLANDC__
#define IN_SMALL_SET(Set, Element) ((_CL = (Element), _CL) < 8 && (_AL = 1, _AL <<= _CL, (Set) & _AL))
#else
#define IN_SMALL_SET(Set, Element) ((Element) < 8 && ((Set) & 1 << (Element)))
#endif
#define ODD(Value) ((Value) & 1) /* System.Odd of an Integer */
/* A nested routine's hidden last argument: the enclosing routine's frame */
#ifdef __BORLANDC__
#define ENCLOSING_FRAME _BP
#define ENCLOSING_VALUE(Type, Enclosing, Offset)                                                                       \
    (*(Type _ss *)((Enclosing) + (Offset)))                                       /* its parameter at BP + Offset */
#define ENCLOSING_LOCAL(Enclosing, Offset) ((void _ss *)((Enclosing) - (Offset))) /* its local at BP - Offset */
#else
#define ENCLOSING_FRAME 0
#define ENCLOSING_LOCAL(Enclosing, Offset) ((void *)(unsigned long)((Enclosing) - (Offset)))
#define ENCLOSING_VALUE(Type, Enclosing, Offset) (*(Type *)(unsigned long)((Enclosing) + (Offset)))
#endif
/* in a routine nested twice: the frame that encloses the enclosing one */
#define OUTER_FRAME(Enclosing) ENCLOSING_VALUE(uint16_t, Enclosing, 4)
#define ENCLOSING_SELF(Type, Enclosing) ENCLOSING_VALUE(Type *, Enclosing, 6) /* the enclosing method's Self */
/* LongInt operators whose right operand Delphi evaluates first: pseudo-routines, expanded by asmopt */
#ifdef __BORLANDC__
extern int32_t LONG_SUM(int32_t Right, int32_t Left);
extern int32_t LONG_DIFFERENCE(int32_t Right, int32_t Left);
extern int32_t LONG_PRODUCT(int32_t Right, int32_t Left);
extern int32_t LONG_QUOTIENT(int32_t Right, int32_t Left);
extern uint16_t WORD_DIFFERENCE(uint16_t Right, uint16_t Left); /* the left operand is a call's result */
extern uint16_t WORD_SUM(uint16_t Right, uint16_t Left);
extern uint16_t WORD_EQUAL(uint16_t Right, uint16_t Left); /* conditions only */
extern int INT_REMAINDER(int Right, int Left);
extern int INT_QUOTIENT(int Right, int Left);
extern int32_t LONG_ABS(int32_t Value);
extern int32_t LONG_LOW_WORD(int32_t Value);
extern int32_t LONG_NEGATED(uint32_t Value); /* of a Word, in 32 bits */
extern int CDECL __abs__(int Value);         /* compiled inline */
#define INT_ABS(Value) __abs__(Value)
/* System.Round of a Double: Borland's conversion, for which asmopt calls Delphi's Round */
#define ROUND(Value) ((int32_t)(Value))
extern void LONG_STORE(int32_t Value, int32_t *Dest);            /* *Dest = Value, the value formed first */
extern void METHOD_STORE(TMethod *Dest, void *Code, void *Self); /* *Dest = Self's method */
extern uint8_t LONG_GREATER(int32_t Right, int32_t Left);        /* conditions only */
extern uint8_t LONG_AT_LEAST(int32_t Right, int32_t Left);
extern uint8_t LONG_LESS(int32_t Right, int32_t Left);
extern uint8_t LONG_AT_MOST(int32_t Right, int32_t Left);
extern uint8_t LONG_EQUAL(int32_t Right, int32_t Left);
#else
#define LONG_GREATER(Right, Left) ((Left) > (Right))
#define LONG_AT_LEAST(Right, Left) ((Left) >= (Right))
#define LONG_LESS(Right, Left) ((Left) < (Right))
#define LONG_AT_MOST(Right, Left) ((Left) <= (Right))
#define LONG_EQUAL(Right, Left) ((Left) == (Right))
#define LONG_SUM(Right, Left) ((Left) + (Right))
#define LONG_DIFFERENCE(Right, Left) ((Left) - (Right))
#define LONG_PRODUCT(Right, Left) ((Left) * (Right))
#define LONG_QUOTIENT(Right, Left) ((Left) / (Right))
#define WORD_DIFFERENCE(Right, Left) ((uint16_t)((Left) - (Right)))
#define WORD_SUM(Right, Left) ((uint16_t)((Left) + (Right)))
#define WORD_EQUAL(Right, Left) ((uint16_t)(Left) == (uint16_t)(Right))
#define INT_REMAINDER(Right, Left) ((Left) % (Right))
#define INT_QUOTIENT(Right, Left) ((Left) / (Right))
#define INT_ABS(Value) ((Value) < 0 ? -(Value) : (Value))
#define LONG_ABS(Value) ((Value) < 0 ? -(Value) : (Value))
#define LONG_LOW_WORD(Value) ((Value) & 0xFFFFL)
#define LONG_NEGATED(Value) (-(int32_t)(Value))
#define ROUND(Value) ((int32_t)((Value) < 0 ? (Value) - 0.5 : (Value) + 0.5)) /* Delphi rounds halves to even */
#define LONG_STORE(Value, Dest) (*(Dest) = (Value))
#define METHOD_STORE(Dest, Method, Object) ((Dest)->Code = (Method), (Dest)->Self = (Object))
#endif
/* REF ARGS */ extern void FillChar(void *Dest, uint16_t Count, uint8_t Value);
extern uint16_t Random(uint16_t Range);
extern void Randomize(void);
extern char *StrPCopy(char *Dest, uint8_t *Source);                    /* SysUtils */
extern double Date(void);                                              /* SysUtils: TDateTime */
/* STRING RESULT */ extern void DateToStr(uint8_t *Temp, double Date); /* SysUtils */
extern int CDECL __abs__(int);                                         /* Borland intrinsic, inline cwd/xor/sub */
extern void TObject__Free(void *Self);
extern void RecordStore(void *Source, void *Dest, uint16_t Size);   /* System record assignment */
extern void RecordParam(void NEAR *Copy, void *Arg, uint16_t Size); /* Delphi value-record copy, expanded by asmopt */
extern void StrParam(uint8_t NEAR *Copy, uint8_t *Arg);             /* Delphi value-string copy, expanded by asmopt */

/* Turbo Pascal's six-byte Real, which System's helpers take in AX, BX and DX */
typedef struct {
    uint16_t Low, Middle, High;
} TReal;
#ifdef __BORLANDC__
extern void SysLongToReal(int32_t Value);
extern double SysRealToDouble(void);
extern double SysSin(double Value);
#define REAL_STORE(Dest, Value)                                                                                        \
    (SysLongToReal(Value), (Dest).Low = _AX, (Dest).Middle = _BX, (Dest).High = _DX) /* Dest := Value, a LongInt */
#define REAL_VALUE(Source) (_AX = (Source).Low, _BX = (Source).Middle, _DX = (Source).High, SysRealToDouble())
#define CODE_SINGLE(Offset, Value) (*(const float _cs *)(Offset)) /* a constant before the routine */
#else
extern double SysSin(double Value);
extern void StoreReal(TReal *Dest, int32_t Value);
extern double RealValue(const TReal *Source);
#define REAL_STORE(Dest, Value) StoreReal(&(Dest), Value)
#define REAL_VALUE(Source) RealValue(&(Source))
#define CODE_SINGLE(Offset, Value) ((float)(Value))
#endif

#endif
