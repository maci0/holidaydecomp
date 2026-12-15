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
  FileEndMenuBoundsBytes: array[0..{$IFDEF ENGLISH}205{$ELSE}189{$ENDIF}] of Byte = (
    $00, $00, $00, $00, $C9, $00, $D1, $00, $00, $00, $00, $00, $0F, $00, $0F, $00, $10, $00,
    $00, $00, $C9, $00, $0F, $00, $61, $00, $2E, $00, $C0, $00, $92, $00, $82, $00, $19, $00,
    $9D, $00, $29, $00, $82, $00, $19, $00, $9D, $00, $29, $00, $82, $00, $9F, $00, $9D, $00,
    $AF, $00, $82, $00, $9F, $00, $9D, $00, $AF, $00, $08, $00, $31, $00, $55, $00, $43, $00,
    $08, $00, $31, $00, $55, $00, $43, $00, $08, $00, $47, $00, $55, $00, $59, $00, $08, $00,
    $47, $00, $55, $00, $59, $00, $08, $00, $5A, $00, $58, $00, $6C, $00, $08, $00, $72, $00,
    $55, $00, $84, $00, $08, $00, $72, $00, $55, $00, $84, $00, $08, $00, $88, $00, $55, $00,
    $9A, $00, $08, $00, $88, $00, $55, $00, $9A, $00,
{$IFDEF ENGLISH}
    $08, $00, $9E, $00, $55, $00, $B0, $00, $08, $00, $9E, $00, $55, $00, $B0, $00,
{$ENDIF}
    $08, $00, $BA, $00, $55, $00, $CC, $00, $08, $00, $BA, $00, $55, $00, $CC, $00, $6A, $00,
    $BA, $00, $B7, $00, $CC, $00, $6A, $00, $BA, $00, $B7, $00, $CC, $00, $00, $00, $00, $00,
    $B8, $00, $54, $00, $00, $00, $00, $00, $0F, $00, $0F, $00, $10, $00, $00, $00, $B8, $00);
  EndMenuBoundsContinuationBytes: array[0..41] of Byte = (
    $0F, $00, $08, $00, $18, $00, $B0, $00, $32, $00, $0A, $00, $3D, $00, $58, $00, $4C, $00,
    $0A, $00, $3D, $00, $57, $00, $4B, $00, $62, $00, $3D, $00, $B0, $00, $4C, $00, $62, $00,
    $3D, $00, $AF, $00, $4B, $00);

var
  FileListVMT: UIBASE.TControlVMT7 absolute FileListVMTAnchor;
  BytesFileListVMT: array[0..35] of Byte absolute FileListVMTAnchor;
  FileListUpButtonVMT: UIBASE.TControlVMT7 absolute FileListUpButtonVMTAnchor;
  BytesFileListUpButtonVMT: array[0..35] of Byte absolute FileListUpButtonVMTAnchor;
  FileListDownButtonVMT: UIBASE.TControlVMT7 absolute FileListDownButtonVMTAnchor;
  BytesFileListDownButtonVMT: array[0..35] of Byte absolute FileListDownButtonVMTAnchor;
  FileNameInputVMT: UIBASE.TControlVMT5 absolute FileNameInputVMTAnchor;
  BytesFileNameInputVMT: array[0..27] of Byte absolute FileNameInputVMTAnchor;
{$IFNDEF HD_WIN32}
  EndMenuBoundsContinuation: array[0..169] of Byte absolute EndMenuBoundsContinuationBytes;
{$ENDIF}
