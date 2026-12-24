/* BACKGROU.PAS: background form handlers and state hooks. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "game/game_data.h"
#include "ui/build_menu.h"
#include "ui/background.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000021a0 */
void NEAR RemoveScenarioBuildingChoices(void)
{
    RemoveBuildMenuChoice(111, BuildMenuFormPtr);
    RemoveBuildMenuChoice(113, BuildMenuFormPtr);
    RemoveBuildMenuChoice(121, BuildMenuFormPtr);
    RemoveBuildMenuChoice(126, BuildMenuFormPtr);
    RemoveBuildMenuChoice(37, BuildMenuFormPtr);
    RemoveBuildMenuChoice(60, BuildMenuFormPtr);
    RemoveBuildMenuChoice(30, BuildMenuFormPtr);
    RemoveBuildMenuChoice(29, BuildMenuFormPtr);
    RemoveBuildMenuChoice(125, BuildMenuFormPtr);
    RemoveBuildMenuChoice(35, BuildMenuFormPtr);
    RemoveBuildMenuChoice(108, BuildMenuFormPtr);
    RemoveBuildMenuChoice(110, BuildMenuFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00002241 */
void THintergrund__AppOnActivate(TObject Sender, void *Self)
{
    if (WindowActivationRestoreStorage[0] != 0)
        RestoreAndFocusGameWindows();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00002254 */
void THintergrund__FormShow(TObject Sender, THintergrund *Self)
{
    if (DeferBackgroundShowToTimer != 0) {
        TControl__Hide(Self->FilmPanel);
        TControl__Hide(Self->backgroundimage);
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 100; /* German; the English build keeps its Pascal */
        TTimer__SetEnabled(1, Self->Timer1);
        DeferBackgroundShowToTimer = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003938 */
void THintergrund__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, THintergrund *Self)
{
    TTimer__SetInterval(1, Self->Timer1);
    if (COMPONENT_TAG(Self->Timer1) == 1113)
        COMPONENT_TAG(Self->Timer1) = 1120;
    if (COMPONENT_TAG(Self->Timer1) == 410) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 420;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000039b7 */
void THintergrund__FilmPanelClick(TObject Sender, THintergrund *Self)
{
    if (COMPONENT_TAG(Self->Timer1) == 1113) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 1120;
    }
    if (COMPONENT_TAG(Self->Timer1) == 410) {
        TTimer__SetInterval(1, Self->Timer1);
        COMPONENT_TAG(Self->Timer1) = 420;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a36 */
void THintergrund__backgroundimageClick(TObject Sender, void *Self)
{
    THintergrund__FilmPanelClick(Sender, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a77 */
void THintergrund__FormActivate(TObject Sender, void *Self)
{
    THintergrund__AppOnActivate(Sender, Self);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00003a8e */
void THintergrund__FormClose(TObject Sender, uint8_t *Action, void *Self)
{
    TObject__Free(SharedButtonBitmaps[0]);
    TObject__Free(SharedButtonBitmaps[1]);
    TObject__Free(SharedButtonBitmaps[2]);
    TObject__Free(SharedButtonBitmaps[3]);
    TObject__Free(SharedButtonBitmaps[4]);
    TObject__Free(SharedButtonBitmaps[5]);
    TObject__Free(SharedButtonBitmaps[6]);
    TObject__Free(SharedButtonBitmaps[7]);
    TObject__Free(SharedButtonBitmaps[8]);
    *Action = 2;
} /* caFree */
#endif

#ifdef SPLICE /* {$IFNDEF ENGLISH} in BACKGROU.PAS */
/* ADDRESS: MAIN 0x00003aff */
void BackgroundWriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x00003b06 */
void BackgroundReadStateHook(void *StateFile)
{
}
#endif
