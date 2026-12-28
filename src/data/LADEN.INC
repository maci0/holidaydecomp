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
  LoaderUpButtonVMT: UIBASE.TControlVMT7 absolute LoaderUpButtonVMTAnchor;
  LoaderDownButtonVMT: UIBASE.TControlVMT7 absolute LoaderDownButtonVMTAnchor;
  LoaderCancelButtonVMT: UIBASE.TControlVMT7 absolute LoaderCancelButtonVMTAnchor;
  LoaderLoadButtonVMT: UIBASE.TControlVMT7 absolute LoaderLoadButtonVMTAnchor;
