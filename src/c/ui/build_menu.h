/* build_menu.h: routines of BAUMENU.PAS the C calls. */
#ifndef BUILD_MENU_H
#define BUILD_MENU_H

#include "types.h"
#include "vcl.h"

/* BAUMENU.TBuildMenuState: the build menu form (TBaumenue) through its private fields. Mode-indexed
   arrays run over modes 9..20. */
typedef struct TBuildMenuState {
    TFormFields Form;
    void *MenuImage;              /* TImage */
    uint8_t *ChoiceCounts;        /* ^array[9..20] of Byte */
    int (*ChoiceVariants)[20][4]; /* ^array[9..20, 0..19, 0..3] of Integer */
    struct {
        void *GrassBackground, *SandBackground, *FirstLayoutBackground, *SecondLayoutBackground, *PressedButton,
            *RotationButton, *PressedRotationButton, *PressedScrollUp, *PressedScrollDown; /* TBitmap */
    } MenuBitmaps;
    uint8_t BuildMode;
    uint8_t MainMenuItem;
    int SelectedChoice[12];
    int SelectableCount[12];
    uint8_t ChoiceRotation[12];
    uint8_t CanRotateChoice;
    uint8_t PressedControl;
    uint8_t LayoutIndex;       /* 1 or 2 */
    int *FirstVisibleChoice;   /* ^array[9..20] of Integer */
    TCaption *ControlCaptions; /* [0..9] */
    TCaption *ModeCaptions;    /* [9..20] */
    uint8_t TitleDoubleClick;
    TRect (*ControlBounds)[32]; /* ^array[1..2, 0..31] of TRect */
    uint8_t ActiveToolLayoutShown;
} TBuildMenuState;

extern void RestoreBuildMenuControlBitmap(int8_t ControlIndex, TBuildMenuState *Obj);
extern void RestoreBuildRotationButton(TBuildMenuState *Obj);
extern void RestoreBuildMenuCloseButton(void *Menu);
extern void ReleaseBuildRotationButton(void *Menu);
extern void RestoreBuildMenuKeepToolButton(TBuildMenuState *Obj);
extern void RestoreBuildMenuCancelButton(TBuildMenuState *Obj);
extern void RestoreBuildScrollUpButton(void *Menu);
extern void RestoreBuildScrollDownButton(void *Menu);
/* REF ARGS */ extern void DrawBuildMenuButtonLabel(int8_t ControlIndex, uint8_t *Caption, TBuildMenuState *Obj);
extern void DrawPressedBuildMenuCloseButton(TBuildMenuState *Obj);
extern void DrawPressedBuildRotationButton(TBuildMenuState *Obj);
extern void DrawPressedBuildMenuKeepToolButton(TBuildMenuState *Obj);
extern void DrawPressedBuildMenuCancelButton(TBuildMenuState *Obj);
extern void DrawPressedBuildScrollUpButton(TBuildMenuState *Obj);
extern void DrawPressedBuildScrollDownButton(TBuildMenuState *Obj);
extern void SelectBuildChoiceAtListY(int ListY, TBuildMenuState *Obj);
extern void DrawBuildMenuModeLabels(TBuildMenuState *Obj);
extern void DrawSelectedBuildingDetails(TBuildMenuState *Obj);
/* REF ARGS */ extern void DrawBuildMenuControlText(int8_t ControlIndex, uint16_t Alignment, uint16_t FontIndex,
                                                    uint8_t *Text, TBuildMenuState *Obj);
extern void DrawBuildingPreviewBackground(TBuildMenuState *Obj);
extern void DrawBuildingPreview(TBuildMenuState *Obj);
extern int8_t NEAR BuildMenuPreviousMode[]; /* DATEN.BuildMenuCycleKeys, by build mode */
extern int8_t NEAR BuildMenuNextMode[];
extern int NEAR BuildMenuVisibleRows[2]; /* DATEN.BuildMenuCycleKeys.VisibleRows, by layout from 1 */
extern int NEAR ClassBuildModes[];       /* DATEN.RenderOptionStorage as BAUMENU.TBuildMenuModeMap.Modes */
extern void RemoveBuildMenuChoice(uint8_t BuildingKind, TBuildMenuState *Obj);
extern void AddBuildMenuChoice(uint8_t BuildingKind, TBuildMenuState *Obj);
extern void DrawBuildMenuChoiceList(TBuildMenuState *Obj);
extern void RefreshSelectedBuildingPreview(TBuildMenuState *Menu);
/* REF ARGS */ extern void ShowBuildMenuForActiveTool(TBuildMenuState *Obj);
extern void TBaumenue__CollapseBuildMenu(TBuildMenuState *Self);
/* REF ARGS */ extern void InitializeBuildMenu(TBuildMenuState *Obj);
extern void LoadBuildMenuCaptionsAndBounds(TBuildMenuState *Obj);
extern void ReleaseBuildMenuTables(TBuildMenuState *Obj);
extern void SetMidiOutputVolume(int32_t VolumePercent);
extern void ResetMidiPlaylist(void);
extern void CloseMidiPlayer(void);
extern void StartMusicPlayback(void);
extern void StopMusicPlayback(void);
extern void UpdateHoveredMainMenuItem(void);
extern void ClearMouseHistoryHold(void);
extern void UpdateHoveredMapTile(void);
extern void NEAR ScreenPointToMapCell(int Y, int X, void *OutputPoint);
extern void ReadCursorMapCell(void *OutputPoint);
extern void ReadCursorMapCellAbovePointer(void *OutputPoint);
extern void BuildMenuReadStateHook(void *StateFile);  /* ReadMidiStateHook */
extern void BuildMenuWriteStateHook(void *StateFile); /* WriteMidiStateHook */
extern void ReadCursorState(void *StateFile);
extern void WriteCursorState(void *StateFile);
extern void ReadBuildMenuState(void *Stream, struct TBuildMenuState *Menu);
extern void WriteBuildMenuState(void *Stream, struct TBuildMenuState *Menu);
/* REF ARGS */ extern void RefreshBuildMenuForActiveTool(TBuildMenuState *Menu);
extern void UpdateMidiPlayback(void);
extern int8_t GetMainMenuItemUnderCursor(void);
#ifdef ENGLISH
extern void ResetBuildMode14Scroll(TBuildMenuState *Obj);
#endif
#define NO_MAIN_MENU_ITEM 23

#endif
