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
#define SRCCOPY 0x00CC0020L
#define SRCAND 0x008800C6L
#define SRCINVERT 0x00660046L
#define WAVE_MIX_USE_LRU_CHANNEL 2
extern uint16_t WaveMixPlay(TWaveMixPlayParams *Parameters);
extern uint16_t WaveMixActivate(uint16_t Session, uint16_t Activate);
extern uint16_t WaveMixFlushChannel(uint16_t Session, uint16_t Channel, int32_t Flags);
extern int BitBlt(uint16_t DestDC, int X, int Y, int Width, int Height, uint16_t SrcDC, int XSrc, int YSrc,
                  uint32_t Rop);
#define VOLUME_STEP 655L                                            /* a percent of a channel's 0xFFFF */
#define RIGHT_CHANNEL 0x10000L                                      /* the right channel's volume is the high word */
extern uint16_t midiOutSetVolume(uint16_t Device, uint32_t Volume); /* MMSYSTEM */
extern uint16_t waveOutSetVolume(uint16_t Device, uint32_t Volume); /* MMSYSTEM */
extern void GetCursorPos(TPoint *Point);                            /* WinProcs */

#endif
