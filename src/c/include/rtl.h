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
/* Pascal `Element in Set` on a SetBytes-byte set: afterwards the element's bit is `Set[_BX] & _AL` */
#define SET_BIT(SetBytes, Element) (_AL = (Element), _AH = 1, _DX = (SetBytes), SysSetMask(), _BX = _DX)
extern uint16_t Random(uint16_t Range);
extern void Randomize(void);
extern void TObject__Free(void *Self);
extern void StrParam(uint8_t NEAR *Copy, uint8_t *Arg); /* Delphi value-string copy, expanded by asmopt */

#endif
