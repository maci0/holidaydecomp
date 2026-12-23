/* win16.h: Windows API and DLL imports. */
#ifndef WIN16_H
#define WIN16_H

#include "types.h"

/* WAVEMIX.DLL MIXPLAYPARAMS */
typedef struct {
    uint16_t Size, MixSession, Channel;
    int32_t Wave;
    uint16_t NotifyWindow;
    int32_t Flags;
    uint16_t Loops;
} TWaveMixPlayParams;
#define WAVE_MIX_USE_LRU_CHANNEL 2
extern uint16_t WaveMixPlay(TWaveMixPlayParams *Parameters);
extern uint16_t WaveMixActivate(uint16_t Session, uint16_t Activate);
extern uint16_t WaveMixFlushChannel(uint16_t Session, uint16_t Channel, int32_t Flags);
extern int BitBlt(uint16_t DestDC, int X, int Y, int Width, int Height, uint16_t SrcDC, int XSrc, int YSrc,
                  uint32_t Rop);
extern void GetCursorPos(TPoint *Point); /* WinProcs */

#endif
