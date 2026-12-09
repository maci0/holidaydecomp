{ Canonical initializers and views for the owning game unit. }

const
  LoaderMapListVMTAnchor: packed record end = ();
type
  PNativeLoaderMapList = ^TNativeLoaderMapList;
  TNativeLoaderMapList = object(TLoaderMapList) end;
const
  LoaderUpButtonVMTAnchor: packed record end = ();
type
  PNativeLoaderUpButton = ^TNativeLoaderUpButton;
  TNativeLoaderUpButton = object(TLoaderUpButton) end;
const
  LoaderDownButtonVMTAnchor: packed record end = ();
type
  PNativeLoaderDownButton = ^TNativeLoaderDownButton;
  TNativeLoaderDownButton = object(TLoaderDownButton) end;
const
  LoaderCancelButtonVMTAnchor: packed record end = ();
type
  PNativeLoaderCancelButton = ^TNativeLoaderCancelButton;
  TNativeLoaderCancelButton = object(TLoaderCancelButton) end;
const
  LoaderLoadButtonVMTAnchor: packed record end = ();
type
  PNativeLoaderLoadButton = ^TNativeLoaderLoadButton;
  TNativeLoaderLoadButton = object(TLoaderLoadButton) end;

var
  LoaderMapListVMT: UIBASE.TControlVMT7 absolute LoaderMapListVMTAnchor;
  BytesLoaderMapListVMT: array[0..35] of Byte absolute LoaderMapListVMTAnchor;
  LoaderUpButtonVMT: UIBASE.TControlVMT7 absolute LoaderUpButtonVMTAnchor;
  BytesLoaderUpButtonVMT: array[0..35] of Byte absolute LoaderUpButtonVMTAnchor;
  LoaderDownButtonVMT: UIBASE.TControlVMT7 absolute LoaderDownButtonVMTAnchor;
  BytesLoaderDownButtonVMT: array[0..35] of Byte absolute LoaderDownButtonVMTAnchor;
  LoaderCancelButtonVMT: UIBASE.TControlVMT7 absolute LoaderCancelButtonVMTAnchor;
  BytesLoaderCancelButtonVMT: array[0..35] of Byte absolute LoaderCancelButtonVMTAnchor;
  LoaderLoadButtonVMT: UIBASE.TControlVMT7 absolute LoaderLoadButtonVMTAnchor;
  BytesLoaderLoadButtonVMT: array[0..35] of Byte absolute LoaderLoadButtonVMTAnchor;
