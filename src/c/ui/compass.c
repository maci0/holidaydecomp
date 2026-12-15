/* KOMPASS.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "render/bitmap_controls.h"
#include "ui/compass.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000729e3 */
void TCompassSouthToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(0);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[1]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[2]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072a41 */
void TCompassEastToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(3);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[0]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[2]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072a9f */
void TCompassNorthToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(2);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[0]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[1]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072afd */
void TCompassWestToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(1);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[0]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[1]);
    TBitmapToggle__ClearSelection(*(TObject *)&W->Bild, &W->ModeButtons[2]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072b5b */
void TCompassCollapseButton__Activate(void *Self)
{
    CollapseCompass(CompassFormPtr);
    TBitmapToggle__ClearSelection(*(TObject *)&MainScreenFormPtr->eckimage, &MainScreenFormPtr->MainCompassToggle);
    TControl__Refresh(MainScreenFormPtr->eckimage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000730b7 */
void ReleaseCompassWindowResources(TKompassform *Window)
{
    TForm__Hide(Window);
    TObject__Free(Window->Bitmaps[0]);
    TObject__Free(Window->Bitmaps[1]);
    TObject__Free(Window->Bitmaps[2]);
    TObject__Free(Window->Bitmaps[3]);
    TObject__Free(Window->Bitmaps[4]);
    TObject__Free(Window->Bitmaps[5]);
    TObject__Free(Window->Bitmaps[6]);
    TObject__Free(Window->Bitmaps[7]);
    TObject__Free(Window->Bitmaps[8]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073243 */
void CollapseCompass(void *Window)
{
    TControl__SetHeight(0, Window);
}
#endif

#define KOMPASS_BILD(Self) (*(TObject *)&(Self)->Bild)

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073329 */
void TKompassform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TKompassform *Self)
{
    Self->Drag.Active = 0;
    if (SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[0]) ||
        SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[1]) ||
        SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[2]) ||
        SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[3]) ||
        VMT_METHOD(TPointerMethod, Self->CollapseButton.Control, 0x1C)(
            X, Y, KOMPASS_BILD(Self), &Self->CollapseButton)) /* ModeButtons[0..3], CollapseButton.HandleMouseDown */
        TControl__Refresh(Self->Bild);
    else if (X >= 16 && (int)(_AX = X) <= Self->Form.Width && Y >= 0 && Y < 16) {
        Self->Drag.Active = 1;
        GetCursorPos((TPoint *)&Self->Drag.OriginX);
        Self->Drag.OriginX = Self->Drag.OriginX - Self->Form.Left;
        Self->Drag.OriginY = Self->Drag.OriginY - Self->Form.Top;
        if (Self->Drag.Latched == 0) {
            Self->Drag.SavedHeight = Self->Form.Height;
            TControl__SetHeight(16, Self);
        }
        Self->Drag.Latched = (Shift & 0x40) != 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0007346f */
void TKompassform__BildMouseMove(TObject Sender, uint8_t Shift, int X, int Y, TKompassform *Self)
{
    if (Self->Drag.Active != 0 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos((TPoint *)&Self->Drag.CurrentX);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->Drag.CurrentX - Self->Drag.OriginX))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->Drag.CurrentY - Self->Drag.OriginY))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000734fc */
void TKompassform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TKompassform *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->CollapseButton.Control, 0x20)(X, Y, KOMPASS_BILD(Self), &Self->CollapseButton))
        TControl__Refresh(Self->Bild);
    else if (Self->Drag.Active != 0 && Self->Drag.Latched == 0)
        TControl__SetHeight(Self->Drag.SavedHeight, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073557 */
void TKompassform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self)
{
    THauptschirm__FormKeyDown(Sender, Key, Shift, MainScreenFormPtr);
}
#endif
