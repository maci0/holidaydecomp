/* vcl.h: VCL routines (Classes, Graphics, Controls, Forms, ExtCtrls, MPlayer, ...). */
#ifndef VCL_H
#define VCL_H

#include "types.h"

/* A TForm instance (0x17C bytes in Delphi 1) with the TControl fields the original code reads. */
typedef struct {
    uint8_t Private1[0x1E];
    int Left, Top, Width, Height;
    uint8_t Private2[3];
    uint8_t Visible, Enabled;
    uint8_t Private3[0x17C - 0x2B];
} TFormFields;

/* The TControl fields the original code reads from any control. */
typedef struct {
    uint8_t Private1[0x1E];
    int Left, Top, Width, Height;
} TControlFields;

/* A TImage instance up to its Picture field. */
typedef struct {
    TControlFields Control;
    uint8_t Private1[0x8E - 0x26];
    void *Picture; /* TPicture */
} TImageFields;

/* virtual TGraphic.LoadFromFile: VMT slot 0x30 of the far VMT at the object's start */
#define TGraphic__LoadFromFile(FileName, Graphic) (*(TLoadFromFile *)(*(uint8_t **)(Graphic) + 0x30))(FileName, Graphic)
/* virtual TWinControl.SetFocus: VMT slot 0x78 */
#define TWinControl__SetFocus(Control) (*(TFarMethod *)(*(uint8_t **)(Control) + 0x78))(Control)
#define COMPONENT_TAG(Component) (*(int32_t *)((uint8_t *)(Component) + 0xC)) /* TComponent.Tag */

#define MEDIA_DEVICE_ID(Player) (*(uint16_t *)((uint8_t *)(Player) + 0x1AF)) /* TMediaPlayer.DeviceID */
#define CURSOR_DEFAULT 0
#define CURSOR_HOURGLASS (-11)

/* A constructor's Alloc flag: allocate the instance. Delphi loads it as `mov al, 1; push ax`. */
#define NEW_INSTANCE (_AL = 1, _AL)

extern void TMediaPlayer__Open(void *Self);
extern void TMediaPlayer__Close(void *Self);
extern void TMediaPlayer__Play(void *Self);
extern void TMediaPlayer__Stop(void *Self);
extern void TMediaPlayer__Eject(void *Self);
extern void *TImage__GetCanvas(void *Self);
extern void TTimer__SetEnabled(uint8_t Value, void *Self);
extern void TTimer__SetInterval(uint16_t Value, void *Self);
extern uint8_t FAR CDECL TBitmap_VMT[]; /* class reference: far pointer to the VMT */
extern void TCanvas__Draw(int X, int Y, TObject Graphic, void *Self);
extern uint16_t TCanvas__GetHandle(void *Self);
extern void TPicture__LoadFromFile(uint8_t *FileName, void *Self);
extern void *TBitmap__Create(uint8_t Alloc, void *Vmt);
extern void *TBitmap__GetCanvas(void *Self);
extern void TControl__SetLeft(int Value, void *Self);
extern void TControl__SetTop(int Value, void *Self);
extern void TControl__SetWidth(int Value, void *Self);
extern void TControl__SetHeight(int Value, void *Self);
extern int TControl__GetClientWidth(void *Self);
extern void TControl__SetClientWidth(int Value, void *Self);
extern int TControl__GetClientHeight(void *Self);
extern void TControl__SetClientHeight(int Value, void *Self);
extern void TControl__SetEnabled(uint8_t Value, void *Self);
extern void TControl__SetCursor(int Value, void *Self);
extern void TControl__BringToFront(void *Self);
extern void TControl__Show(void *Self);
extern void TControl__Hide(void *Self);
extern void TControl__Refresh(void *Self);
extern void *TForm__Create(TObject Owner, uint8_t Alloc,
                           void *Vmt); /* inherited: the form class does not override Create */
extern void TForm__SetClientWidth(int Value, void *Self);
extern void TForm__SetClientHeight(int Value, void *Self);
extern void TForm__Close(void *Self);
extern void TForm__Hide(void *Self);
extern void TForm__Show(void *Self);
extern void TScreen__SetCursor(int Value, void *Self);
extern void TApplication__Minimize(void *Self);
extern void TApplication__Restore(void *Self);
extern void TApplication__ProcessMessages(void *Self);
extern void TApplication__Terminate(void *Self);

#endif
