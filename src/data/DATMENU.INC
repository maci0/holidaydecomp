{ Canonical initializers and views for the owning game unit. }

const
  FileListVMTAnchor: packed record end = ();
type
  PNativeFileList = ^TNativeFileList;
  TNativeFileList = object(TFileList) end;
const
  FileListUpButtonVMTAnchor: packed record end = ();
type
  PNativeFileListUpButton = ^TNativeFileListUpButton;
  TNativeFileListUpButton = object(TFileListUpButton) end;
const
  FileListDownButtonVMTAnchor: packed record end = ();
type
  PNativeFileListDownButton = ^TNativeFileListDownButton;
  TNativeFileListDownButton = object(TFileListDownButton) end;
const
  FileNameInputVMTAnchor: packed record end = ();
type
  PNativeFileNameInput = ^TNativeFileNameInput;
  TNativeFileNameInput = object(TFileNameInput) end;
const
  FileMenuBounds: TFileMenuBoundsRows = (
    (Left: 0; Top: 0; Right: 201; Bottom: 209),
    (Left: 0; Top: 0; Right: 15; Bottom: 15),
    (Left: 16; Top: 0; Right: 201; Bottom: 15),
    (Left: 97; Top: 46; Right: 192; Bottom: 146),
    (Left: 130; Top: 25; Right: 157; Bottom: 41),
    (Left: 130; Top: 25; Right: 157; Bottom: 41),
    (Left: 130; Top: 159; Right: 157; Bottom: 175),
    (Left: 130; Top: 159; Right: 157; Bottom: 175),
    (Left: 8; Top: 49; Right: 85; Bottom: 67),
    (Left: 8; Top: 49; Right: 85; Bottom: 67),
    (Left: 8; Top: 71; Right: 85; Bottom: 89),
    (Left: 8; Top: 71; Right: 85; Bottom: 89),
    (Left: 8; Top: 90; Right: 88; Bottom: 108),
    (Left: 8; Top: 114; Right: 85; Bottom: 132),
    (Left: 8; Top: 114; Right: 85; Bottom: 132),
    (Left: 8; Top: 136; Right: 85; Bottom: 154),
    (Left: 8; Top: 136; Right: 85; Bottom: 154),
{$IFDEF EXPANDED}
    (Left: 8; Top: 158; Right: 85; Bottom: 176),
    (Left: 8; Top: 158; Right: 85; Bottom: 176),
{$ENDIF}
    (Left: 8; Top: 186; Right: 85; Bottom: 204),
    (Left: 8; Top: 186; Right: 85; Bottom: 204),
    (Left: 106; Top: 186; Right: 183; Bottom: 204),
    (Left: 106; Top: 186; Right: 183; Bottom: 204));
  EndMenuBounds: array[0..7] of TFileMenuBounds = (
    (Left: 0; Top: 0; Right: 184; Bottom: 84),
    (Left: 0; Top: 0; Right: 15; Bottom: 15),
    (Left: 16; Top: 0; Right: 184; Bottom: 15),
    (Left: 8; Top: 24; Right: 176; Bottom: 50),
    (Left: 10; Top: 61; Right: 88; Bottom: 76),
    (Left: 10; Top: 61; Right: 87; Bottom: 75),
    (Left: 98; Top: 61; Right: 176; Bottom: 76),
    (Left: 98; Top: 61; Right: 175; Bottom: 75));

var
  FileListVMT: UIBASE.TControlVMT7 absolute FileListVMTAnchor;
  BytesFileListVMT: array[0..35] of Byte absolute FileListVMTAnchor;
  FileListUpButtonVMT: UIBASE.TControlVMT7 absolute FileListUpButtonVMTAnchor;
  BytesFileListUpButtonVMT: array[0..35] of Byte absolute FileListUpButtonVMTAnchor;
  FileListDownButtonVMT: UIBASE.TControlVMT7 absolute FileListDownButtonVMTAnchor;
  BytesFileListDownButtonVMT: array[0..35] of Byte absolute FileListDownButtonVMTAnchor;
  FileNameInputVMT: UIBASE.TControlVMT5 absolute FileNameInputVMTAnchor;
  BytesFileNameInputVMT: array[0..27] of Byte absolute FileNameInputVMTAnchor;
