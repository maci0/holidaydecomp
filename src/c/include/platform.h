/* platform.h: what only Borland C++ 3.1 needs spelled out. The build compiles with -ml -p, so a plain
   function is far pascal and a plain pointer is far; these macros mark the exceptions and expand to
   nothing for any other compiler. */
#ifndef PLATFORM_H
#define PLATFORM_H

#ifdef __BORLANDC__
/* Borland C++ 3.1 has no <stdint.h>; -ml: int is 16 bits, long 32 */
typedef unsigned char uint8_t;
typedef signed char int8_t;
typedef unsigned short uint16_t;
typedef int int16_t;
typedef unsigned long uint32_t;
typedef long int32_t;

#define NEAR near   /* a near routine (called within its segment), or data in the data segment */
#define FAR far     /* far data outside the data segment */
#define CDECL cdecl /* C convention: a register-convention helper, an intrinsic, a C-named symbol */
#else
#include <stdint.h>

#define NEAR
#define FAR
#define CDECL

/* Borland's register pseudo-variables, for code that must pin a value to a register. Elsewhere they are
   plain variables with the same aliasing (_AL is the low byte of _AX), so the code compiles and type-checks. */
typedef union {
    uint16_t X;
    struct {
        uint8_t L, H;
    } B;
} Register16;
extern Register16 CpuAX, CpuBX, CpuCX, CpuDX;
extern uint16_t CpuSI, CpuDI, CpuCS;
#define _AX (CpuAX.X)
#define _AL (CpuAX.B.L)
#define _AH (CpuAX.B.H)
#define _BX (CpuBX.X)
#define _CX (CpuCX.X)
#define _CL (CpuCX.B.L)
#define _DX (CpuDX.X)
#define _DL (CpuDX.B.L)
#define _SI CpuSI
#define _DI CpuDI
#define _CS CpuCS
#endif

#endif
