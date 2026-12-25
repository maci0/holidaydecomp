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
#define PICTURE_GRAPHIC(Picture) (*(TObject *)((uint8_t *)(Picture) + 4)) /* TPicture.Graphic */

/* virtual TGraphic.GetWidth */
#define TGraphic__GetWidth(Graphic) (*(TGetSize *)(*(uint8_t **)(Graphic) + 0x1C))(Graphic)
#define TGraphic__GetHeight(Graphic) (*(TGetSize *)(*(uint8_t **)(Graphic) + 0x18))(Graphic)
#define TGraphic__SetWidth(Width, Graphic) (*(TSetSize *)(*(uint8_t **)(Graphic) + 0x28))(Width, Graphic)
#define TGraphic__SetHeight(Height, Graphic) (*(TSetSize *)(*(uint8_t **)(Graphic) + 0x24))(Height, Graphic)
/* virtual TPersistent.Assign: VMT slot 8 */
#define TPersistent__Assign(Source, Dest) (*(TAssign *)(*(uint8_t **)(Dest) + 8))(Source, Dest)
/* virtual TGraphic.LoadFromFile: VMT slot 0x30 of the far VMT at the object's start */
#define TGraphic__LoadFromFile(FileName, Graphic) (*(TLoadFromFile *)(*(uint8_t **)(Graphic) + 0x30))(FileName, Graphic)
/* virtual TWinControl.SetFocus: VMT slot 0x78 */
#define TWinControl__SetFocus(Control) (*(TFarMethod *)(*(uint8_t **)(Control) + 0x78))(Control)
/* virtual TControl.SetBounds */
#define TControl__SetBounds(Left, Top, Width, Height, Control)                                                         \
    (*(TSetBounds *)(*(uint8_t **)(Control) + 0x4C))(Left, Top, Width, Height, Control)
/* virtual TControl.Repaint: VMT slot 0x48 */
#define TControl__Repaint(Control) (*(TFarMethod *)(*(uint8_t **)(Control) + 0x48))(Control)
#define TIMER_ENABLED(Timer) (((uint8_t *)(Timer))[0x1A])                     /* TTimer.Enabled */
#define TIMER_INTERVAL(Timer) (*(uint16_t *)((uint8_t *)(Timer) + 0x1C))      /* TTimer.Interval */
#define COMPONENT_TAG(Component) (*(int32_t *)((uint8_t *)(Component) + 0xC)) /* TComponent.Tag */

#define MEDIA_FILE_NAME(Player) ((uint8_t *)(Player) + 0x1CB)                /* TMediaPlayer.FileName */
#define MEDIA_ERROR(Player) (*(int32_t *)((uint8_t *)(Player) + 0x1BE))      /* TMediaPlayer.Error */
#define MEDIA_DEVICE_ID(Player) (*(uint16_t *)((uint8_t *)(Player) + 0x1AF)) /* TMediaPlayer.DeviceID */
/* TShiftState with one key held */
#define SHIFT_KEY 1
#define ALT_KEY 2
#define CTRL_KEY 4
#define CURSOR_DEFAULT 0
#define CURSOR_HOURGLASS (-11)

/* A constructor's Alloc flag: allocate the instance. Delphi loads it as `mov al, 1; push ax`. */
#define NEW_INSTANCE (_AL = 1, _AL)

extern void TMediaPlayer__Open(void *Self);
extern void TMediaPlayer__Close(void *Self);
extern void TMediaPlayer__Play(void *Self);
extern void TMediaPlayer__Stop(void *Self);
extern void TMediaPlayer__Eject(void *Self);
extern int32_t TMediaPlayer__GetPosition(void *Self);
extern void TMediaPlayer__SetDisplayRect(TRect *Value, void *Self);
extern int32_t TMediaPlayer__GetLength(void *Self);
extern uint8_t TMediaPlayer__GetMode(void *Self);
#define MP_STOPPED 1
extern void *TImage__GetCanvas(void *Self);
extern void TTimer__SetEnabled(uint8_t Value, void *Self);
extern void TTimer__SetInterval(uint16_t Value, void *Self);
extern uint8_t FAR CDECL TBitmap_VMT[]; /* class reference: far pointer to the VMT */
extern void TCanvas__Draw(int X, int Y, TObject Graphic, void *Self);
extern uint16_t TCanvas__GetHandle(void *Self);
extern void TPicture__SetGraphic(void *Value, void *Self);
extern int TPicture__GetWidth(void *Self);
extern int TPicture__GetHeight(void *Self);
extern void TPicture__LoadFromFile(uint8_t *FileName, void *Self);
extern void *TBitmap__Create(uint8_t Alloc, void *Vmt);
extern void *TBitmap__GetCanvas(void *Self);
extern uint8_t TWinControl__Focused(void *Self);
extern void TControl__SetLeft(int Value, void *Self);
extern void TControl__SetTop(int Value, void *Self);
extern void TControl__SetWidth(int Value, void *Self);
extern void TControl__SetColor(uint32_t Value, void *Self);
extern void TControl__SetHeight(int Value, void *Self);
extern int TControl__GetClientWidth(void *Self);
extern void TControl__SetClientWidth(int Value, void *Self);
extern int TControl__GetClientHeight(void *Self);
extern void TControl__SetClientHeight(int Value, void *Self);
extern void TControl__SetEnabled(uint8_t Value, void *Self);
extern void TControl__SetVisible(uint8_t Value, void *Self);
extern void TControl__SetCursor(int Value, void *Self);
extern void TControl__BringToFront(void *Self);
extern void TControl__Show(void *Self);
extern void TControl__Hide(void *Self);
extern void TControl__Refresh(void *Self);
/* VALUE ARGS */ extern void *TForm__Create(TObject Owner, uint8_t Alloc,
                                            void *Vmt); /* inherited: the form class does not override Create */
extern void TForm__SetClientWidth(int Value, void *Self);
extern void TForm__SetClientHeight(int Value, void *Self);
extern void TForm__SetVisible(uint8_t Value, void *Self);
extern void TForm__Close(void *Self);
extern void TForm__Hide(void *Self);
extern void TForm__Show(void *Self);
extern void TScreen__SetCursor(int Value, void *Self);
extern int TScreen__GetWidth(void *Self);
extern void TForm__SetWindowState(uint8_t Value, void *Self);
#define WS_NORMAL 0
extern void TImage__SetStretch(uint8_t Value, void *Self);
extern int TScreen__GetHeight(void *Self);
/* TApplication, up to the event the game sets */
typedef struct TApplicationFields {
    uint8_t Unused[149];
    TMethod OnActivate;
} TApplicationFields;

extern void TApplication__Minimize(void *Self);
extern void TApplication__Restore(void *Self);
extern void TApplication__ProcessMessages(void *Self);
extern void TApplication__Terminate(void *Self);
/* STRING RESULT */ extern void TApplication__GetTitle(uint8_t *Result, void *Self);
extern void TControl__SetText(uint8_t *Value, void *Self);

#define MT_ERROR 1
#define MB_OK_SET 4         /* [mbOK] */
#define MB_OK_CANCEL_SET 12 /* [mbOK, mbCancel] */
#define MT_INFORMATION 2
#define MT_CONFIRMATION 3
#define MR_OK 1
#define MR_CANCEL 2
extern int MessageDlg(uint8_t *Message, uint8_t DialogType, uint16_t Buttons, int32_t HelpContext); /* Dialogs */

#endif
