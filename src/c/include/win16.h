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
/* virtual key codes */
#define VK_BACK 8
#define VK_RETURN 13
#define VK_PAUSE 19
#define VK_ESCAPE 27
#define VK_SPACE 32
#define VK_PRIOR 33
#define VK_NEXT 34
#define VK_END 35
#define VK_HOME 36
#define VK_LEFT 37
#define VK_UP 38
#define VK_RIGHT 39
#define VK_DOWN 40
#define VK_INSERT 45
#define VK_DELETE 46
#define VK_NUMPAD0 96
#define VK_NUMPAD1 97
#define VK_NUMPAD2 98
#define VK_NUMPAD3 99
#define VK_NUMPAD4 100
#define VK_NUMPAD5 101
#define VK_NUMPAD6 102
#define VK_NUMPAD7 103
#define VK_NUMPAD8 104
#define VK_NUMPAD9 105
#define VK_ADD 107
#define VK_SUBTRACT 109
#define VK_DECIMAL 110
#define VK_F1 112
#define VK_F2 113
#define VK_F3 114
#define VK_F4 115
#define VK_F5 116
#define VK_F6 117
#define VK_F7 118
#define VK_F8 119
#define VK_F9 120
#define VK_F10 121
#define VK_F11 122
#define VK_F12 123
#define VK_U_UMLAUT 186 /* the German layout's keys */
#define VK_PLUS 187
#define VK_MINUS 189
#define VK_O_UMLAUT 192
#define VK_SHARP_S 219
#define SRCCOPY 0x00CC0020L
#define SRCAND 0x008800C6L
#define SRCINVERT 0x00660046L
#define SRCPAINT 0x00EE0086L
#define BLACKNESS 0x00000042L
#define WAVE_MIX_USE_LRU_CHANNEL 2
/* WAVEMIX.DLL MIXCONFIG and WAVEMIXINFO */
typedef struct {
    uint16_t Size;
    int32_t Flags; /* WAVE_MIX_CONFIG_CHANNELS: Channels is set */
    uint16_t Channels, SamplingRate;
} TWaveMixConfig;
typedef struct {
    uint16_t Size;
    uint8_t VersionMajor, VersionMinor;
    char Date[12];
    int32_t Formats;
} TWaveMixInfo;
#define WAVE_MIX_CONFIG_CHANNELS 1
#define WAVE_MIX_FILE 1 /* WaveMixOpenWave reads a file, not a resource */
#define WAVE_MIX_ALL 1  /* every channel */
extern uint16_t WaveMixGetInfo(TWaveMixInfo *Info);
extern uint16_t WaveMixConfigureInit(TWaveMixConfig *Config);
extern int32_t WaveMixOpenWave(uint16_t Session, char *Name, uint16_t Instance, int32_t Flags);
extern uint16_t WaveMixOpenChannel(uint16_t Session, uint16_t Channel, int32_t Flags);
extern uint16_t WaveMixCloseChannel(uint16_t Session, uint16_t Channel, int32_t Flags);
extern uint16_t WaveMixFreeWave(uint16_t Session, int32_t Wave);
extern uint16_t WaveMixCloseSession(uint16_t Session);
extern void MessageBeep(uint16_t Type);
extern uint16_t WaveMixPlay(TWaveMixPlayParams *Parameters);
extern uint16_t WaveMixActivate(uint16_t Session, uint16_t Activate);
extern uint16_t WaveMixFlushChannel(uint16_t Session, uint16_t Channel, int32_t Flags);
extern int MessageBox(uint16_t Window, char *Text, char *Caption, uint16_t Type);
#define MB_OK 0
extern uint32_t GetPixel(uint16_t DC, int X, int Y);
#define COLORONCOLOR 3
extern int SetStretchBltMode(uint16_t DC, int Mode);
extern int StretchBlt(uint16_t DestDC, int X, int Y, int Width, int Height, uint16_t SrcDC, int XSrc, int YSrc,
                      int SrcWidth, int SrcHeight, int32_t Rop);
extern int BitBlt(uint16_t DestDC, int X, int Y, int Width, int Height, uint16_t SrcDC, int XSrc, int YSrc,
                  uint32_t Rop);
#define VOLUME_STEP 655L                                            /* a percent of a channel's 0xFFFF */
#define RIGHT_CHANNEL 0x10000L                                      /* the right channel's volume is the high word */
extern uint16_t midiOutSetVolume(uint16_t Device, uint32_t Volume); /* MMSYSTEM */
extern uint16_t waveOutSetVolume(uint16_t Device, uint32_t Volume); /* MMSYSTEM */
extern uint16_t waveOutGetVolume(uint16_t Device, int32_t *Volume);
extern int32_t GetTickCount(void);
extern void GetCursorPos(TPoint *Point); /* WinProcs */
extern void SetRect(TRect *Rect, int Left, int Top, int Right, int Bottom);

#endif
