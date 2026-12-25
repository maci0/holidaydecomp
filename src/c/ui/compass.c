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

#define KOMPASS_BILD(Self) ((Self)->Bild)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000729e3 */
void TCompassSouthToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(0);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[1]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[2]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072a41 */
void TCompassEastToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(3);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[0]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[2]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072a9f */
void TCompassNorthToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(2);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[0]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[1]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072afd */
void TCompassWestToggle__Activate(void *Self)
{
    TKompassform *W;
    SetMapOrientation(1);
    W = CompassFormPtr;
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[0]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[1]);
    TBitmapToggle__ClearSelection(W->Bild, &W->ModeButtons[2]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072b5b */
void TCompassCollapseButton__Activate(void *Self)
{
    CollapseCompass(CompassFormPtr);
    TBitmapToggle__ClearSelection(MainScreenFormPtr->eckimage, &MainScreenFormPtr->MainCompassToggle);
    TControl__Refresh(MainScreenFormPtr->eckimage);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00072c04 */
#define NO_CAPTION CODE_LITERAL(0x2C03)
#define INITIALIZE_FACING(Index, Left, Top, Facing)                                                                    \
    TBitmapToggle__Initialize(&Self->Bitmaps[2 * (Index) + 1], &Self->Bitmaps[2 * (Index) + 2], NO_CAPTION, 0, 9,      \
                              Left, Top, 20, 20, VMT_OFFSET(TNativeCompass##Facing##Toggle_VMT),                       \
                              &Self->ModeButtons[Index])
#define ENABLE_FACING(Index)                                                                                           \
    VMT_METHOD(TDrawMethod, Self->ModeButtons[Index].Label.Control, VMT_ENABLE)(KOMPASS_BILD(Self),                    \
                                                                                &Self->ModeButtons[Index])
void TKompassform__InitializeCompass(TKompassform *Self)
{
    uint8_t Temp[256];
    CREATE_BITMAP(Self->Bitmaps[0]);
    CREATE_BITMAP(Self->Bitmaps[1]);
    CREATE_BITMAP(Self->Bitmaps[2]);
    CREATE_BITMAP(Self->Bitmaps[3]);
    CREATE_BITMAP(Self->Bitmaps[4]);
    CREATE_BITMAP(Self->Bitmaps[5]);
    CREATE_BITMAP(Self->Bitmaps[6]);
    CREATE_BITMAP(Self->Bitmaps[7]);
    CREATE_BITMAP(Self->Bitmaps[8]);
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2B9A), Self->Bitmaps[0]); /* komp.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BA3), Self->Bitmaps[1]); /* kompsu.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BAE), Self->Bitmaps[2]); /* kompsupr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BBB), Self->Bitmaps[3]); /* kompos.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BC6), Self->Bitmaps[4]); /* kompospr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BD3), Self->Bitmaps[5]); /* kompno.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BDE), Self->Bitmaps[6]); /* kompnopr.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BEB), Self->Bitmaps[7]); /* kompwe.bmp */
    LOAD_BITMAP(Temp, CODE_LITERAL(0x2BF6), Self->Bitmaps[8]); /* kompwepr.bmp */
    TBitmapButton__Initialize(&SharedButtonBitmaps[0], &SharedButtonBitmaps[1], NO_CAPTION, 9, 0, 0, 16, 16,
                              VMT_OFFSET(TCompassCollapseButton_VMT), &Self->CollapseButton);
    INITIALIZE_FACING(0, 20, 53, South);
    INITIALIZE_FACING(1, 37, 36, East);
    INITIALIZE_FACING(2, 20, 19, North);
    INITIALIZE_FACING(3, 3, 36, West);
    TCanvas__Draw(0, 0, Self->Bitmaps[0], TImage__GetCanvas(Self->Bild));
    ENABLE_FACING(0);
    ENABLE_FACING(1);
    ENABLE_FACING(2);
    ENABLE_FACING(3);
    TControl__SetHeight(76, Self);
    TControl__SetWidth(60, Self);
    TControl__SetHeight(Self->Form.Height, Self->Bild);
    TControl__SetWidth(Self->Form.Width, Self->Bild);
    TControl__SetTop(0, Self->Bild);
    TControl__SetLeft(0, Self->Bild);
    TControl__SetTop(0, Self);
    TControl__SetLeft((int)(DisplayWidth - Self->Form.Width), Self);
    TControl__SetHeight(0, Self);
    TForm__Show(Self);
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
/* ADDRESS: MAIN 0x0007314f */
/* VMT slots 0x0C and 0x14: Enable and Draw */
#define SELECT_FACING_BUTTON(Compass)                                                                                  \
    (Compass)->ModeButtons[0].Selected = 0;                                                                            \
    (Compass)->ModeButtons[1].Selected = 0;                                                                            \
    (Compass)->ModeButtons[2].Selected = 0;                                                                            \
    (Compass)->ModeButtons[3].Selected = 0;                                                                            \
    switch (MapFacing) {                                                                                               \
        case 0:                                                                                                        \
            (Compass)->ModeButtons[0].Selected = 1;                                                                    \
            break;                                                                                                     \
        case 3:                                                                                                        \
            (Compass)->ModeButtons[1].Selected = 1;                                                                    \
            break;                                                                                                     \
        case 2:                                                                                                        \
            (Compass)->ModeButtons[2].Selected = 1;                                                                    \
            break;                                                                                                     \
        case 1:                                                                                                        \
            (Compass)->ModeButtons[3].Selected = 1;                                                                    \
            break;                                                                                                     \
    }                                                                                                                  \
    DRAW_MODE_BUTTON(Compass, 0);                                                                                      \
    DRAW_MODE_BUTTON(Compass, 1);                                                                                      \
    DRAW_MODE_BUTTON(Compass, 2);                                                                                      \
    DRAW_MODE_BUTTON(Compass, 3)
#define DRAW_MODE_BUTTON(Compass, Index)                                                                               \
    VMT_METHOD(TDrawMethod, (Compass)->ModeButtons[Index].Label.Control, VMT_DRAW)                                     \
    (KOMPASS_BILD(Compass), &(Compass)->ModeButtons[Index])
void ExpandCompass(TKompassform *Window)
{
    VMT_METHOD(TDrawMethod, Window->CollapseButton.Control, VMT_ENABLE)(KOMPASS_BILD(Window), &Window->CollapseButton);
    SELECT_FACING_BUTTON(Window);
    TControl__SetHeight(Window->Bild->Height, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073243 */
void CollapseCompass(void *Window)
{
    TControl__SetHeight(0, Window);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073256 */
void RefreshCompassModeSelection(TKompassform *Compass)
{
    SELECT_FACING_BUTTON(Compass);
    TControl__Refresh(Compass->Bild);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00073329 */
void TKompassform__BildMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TKompassform *Self)
{
    Self->Drag.Active = 0;
    if (SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[0]) ||
        SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[1]) ||
        SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[2]) ||
        SelectBitmapToggleAtPoint(X, Y, KOMPASS_BILD(Self), &Self->ModeButtons[3]) ||
        VMT_METHOD(TPointerMethod, Self->CollapseButton.Control, VMT_MOUSE_DOWN)(
            X, Y, KOMPASS_BILD(Self), &Self->CollapseButton)) /* ModeButtons[0..3], CollapseButton.HandleMouseDown */
        TControl__Refresh(Self->Bild);
    else if (X >= 16 && X <= Self->Form.Width && Y >= 0 && Y < 16) {
        Self->Drag.Active = 1;
        GetCursorPos(&Self->Drag.Origin);
        Self->Drag.Origin.X = Self->Drag.Origin.X - Self->Form.Left;
        Self->Drag.Origin.Y = Self->Drag.Origin.Y - Self->Form.Top;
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
        GetCursorPos(&Self->Drag.Current);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - Self->Form.Width),
                                        MaxInt32(0, (int32_t)(Self->Drag.Current.X - Self->Drag.Origin.X))),
                          Self);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - Self->Form.Height),
                                       MaxInt32(0, (int32_t)(Self->Drag.Current.Y - Self->Drag.Origin.Y))),
                         Self);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000734fc */
void TKompassform__BildMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TKompassform *Self)
{
    if (VMT_METHOD(TPointerMethod, Self->CollapseButton.Control, VMT_MOUSE_UP)(X, Y, KOMPASS_BILD(Self),
                                                                               &Self->CollapseButton))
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
