{ Canonical initializers and views for the owning game unit. }

const
  SelectorVmt7Anchor: packed record end = ();
type
  PNativeLoaderMapList = ^TNativeLoaderMapList;
  TNativeLoaderMapList = object(TLoaderMapList) end;
const
  UpVmt7Anchor: packed record end = ();
type
  PNativeLoaderUpButton = ^TNativeLoaderUpButton;
  TNativeLoaderUpButton = object(TLoaderUpButton) end;
const
  DownVmt7Anchor: packed record end = ();
type
  PNativeLoaderDownButton = ^TNativeLoaderDownButton;
  TNativeLoaderDownButton = object(TLoaderDownButton) end;
const
  CancelVmt7Anchor: packed record end = ();
type
  PNativeLoaderCancelButton = ^TNativeLoaderCancelButton;
  TNativeLoaderCancelButton = object(TLoaderCancelButton) end;
const
  LoadVmt7Anchor: packed record end = ();
type
  PNativeLoaderLoadButton = ^TNativeLoaderLoadButton;
  TNativeLoaderLoadButton = object(TLoaderLoadButton) end;

var
  SelectorVmt7: UIBASE.TControlVMT7 absolute SelectorVmt7Anchor;
  BytesSelectorVmt7: array[0..35] of Byte absolute SelectorVmt7Anchor;
  UpVmt7: UIBASE.TControlVMT7 absolute UpVmt7Anchor;
  BytesUpVmt7: array[0..35] of Byte absolute UpVmt7Anchor;
  DownVmt7: UIBASE.TControlVMT7 absolute DownVmt7Anchor;
  BytesDownVmt7: array[0..35] of Byte absolute DownVmt7Anchor;
  CancelVmt7: UIBASE.TControlVMT7 absolute CancelVmt7Anchor;
  BytesCancelVmt7: array[0..35] of Byte absolute CancelVmt7Anchor;
  LoadVmt7: UIBASE.TControlVMT7 absolute LoadVmt7Anchor;
  BytesLoadVmt7: array[0..35] of Byte absolute LoadVmt7Anchor;
