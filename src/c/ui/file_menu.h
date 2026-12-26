/* file_menu.h: routines of DATMENU.PAS the C calls. */
#ifndef FILE_MENU_H
#define FILE_MENU_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* DATMENU.TDateimenue. */
typedef struct TDateimenue {
    TFormFields Form;
    void *Dateimenuebild; /* TImage */
    TTextInput FileNameInput;
    TBitmapList FileListState; /* TFileListSelectionView: Items are the file name rows */
    TBitmapButton FileListUpButton, FileListDownButton;
} TDateimenue;

extern void ActivateFileMenuSave(TDateimenue *Window);
extern void LoadSelectedFileMenuGame(TDateimenue *Window);
extern void ResetFileMenuState(void);
#ifdef ENGLISH
extern void DeleteSelectedMapFile(TDateimenue *Window);
#endif
extern void PopulateFileMenuMapList(TDateimenue *Window);
extern void NEAR ScanFileMenuMaps(void);
extern void FileMenuReadStateHook(void *StateFile);  /* ReadFileMenuStateHook */
extern void FileMenuWriteStateHook(void *StateFile); /* WriteFileMenuStateHook */

#endif
