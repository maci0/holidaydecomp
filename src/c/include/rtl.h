/* rtl.h: System and SysUtils routines, and asmopt pseudo-routines. */
#ifndef RTL_H
#define RTL_H

#include "types.h"

/* STRING RESULT */ extern void IntToStr(uint8_t *Result, int32_t Value); /* SysUtils */
extern void *GetMem(uint16_t Size);
extern void FreeMem(TObject P, uint16_t Size);
extern void BlockRead(void *F, void *Buf, uint16_t Count, uint16_t *Result);
extern void BlockWrite(void *F, void *Buf, uint16_t Count, uint16_t *Result);
extern int32_t SysLongDiv(void);                                          /* System: DX:AX / BX:CX, result in DX:AX */
/* STRING RESULT */ extern void PStrLoad(uint8_t *Temp, uint8_t *Source); /* System: Temp := Source */
/* REF ARGS */ extern void PStrStore(uint8_t *Source, uint8_t *Dest, uint8_t MaxLength); /* System string assignment */
/* STRING RESULT */ extern void PStrCat(uint8_t *Temp, uint8_t *Source);           /* System: Temp := Temp + Source */
/* STRING RESULT */ extern void SysCharStr(uint8_t *Dest, uint8_t Ch);             /* System: Char -> string */
extern void SysInsert(uint8_t *Source, uint8_t *S, uint16_t MaxLength, int Index); /* System.Insert */
extern void CDECL
SysSetMask(void); /* System: AL element, AH 1, DX set size -> DX byte index, AL bit mask; name unverified */
/* Pascal `Element in Set`: Set is a byte array, one bit per element */
#ifdef __BORLANDC__
#define IN_SET(Set, Element)                                                                                           \
    ((_AL = (Element), _AH = 1, _DX = sizeof(Set), SysSetMask(), _BX = _DX, (Set)[_BX] & _AL) != 0)
#else
#define IN_SET(Set, Element) (((Set)[(Element) >> 3] & 1 << ((Element) & 7)) != 0)
#endif
/* LongInt operators whose right operand Delphi evaluates first: pseudo-routines, expanded by asmopt */
#ifdef __BORLANDC__
extern int32_t LONG_SUM(int32_t Right, int32_t Left);
extern int32_t LONG_DIFFERENCE(int32_t Right, int32_t Left);
extern int32_t LONG_PRODUCT(int32_t Right, int32_t Left);
extern int32_t LONG_QUOTIENT(int32_t Right, int32_t Left);
#else
#define LONG_SUM(Right, Left) ((Left) + (Right))
#define LONG_DIFFERENCE(Right, Left) ((Left) - (Right))
#define LONG_PRODUCT(Right, Left) ((Left) * (Right))
#define LONG_QUOTIENT(Right, Left) ((Left) / (Right))
#endif
extern uint16_t Random(uint16_t Range);
extern void Randomize(void);
extern int CDECL __abs__(int); /* Borland intrinsic, inline cwd/xor/sub */
extern void TObject__Free(void *Self);
extern void RecordStore(void *Source, void *Dest, uint16_t Size);   /* System record assignment */
extern void RecordParam(void NEAR *Copy, void *Arg, uint16_t Size); /* Delphi value-record copy, expanded by asmopt */
extern void StrParam(uint8_t NEAR *Copy, uint8_t *Arg);             /* Delphi value-string copy, expanded by asmopt */

#endif
