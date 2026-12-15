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

extern void ActivateFileMenuSave(void *View);
extern void LoadSelectedFileMenuGame(void *View);
extern void ResetFileMenuState(void);

#endif
