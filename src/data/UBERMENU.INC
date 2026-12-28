{ Canonical initializers and views for the owning game unit. }

const
  MenuScrollVMTAnchor: packed record end = ();
type
  PNativeMenuScrollBar = ^TNativeMenuScrollBar;
  TNativeMenuScrollBar = object(TMenuScrollBar) end;
const
  MenuRepairButtonVMTAnchor: packed record end = ();
type
  PNativeMenuRepairButton = ^TNativeMenuRepairButton;
  TNativeMenuRepairButton = object(TMenuRepairButton) end;
const
  MenuLocateButtonVMTAnchor: packed record end = ();
type
  PNativeMenuLocateButton = ^TNativeMenuLocateButton;
  TNativeMenuLocateButton = object(TMenuLocateButton) end;
const
  MenuDecreaseButtonVMTAnchor: packed record end = ();
type
  PNativeMenuDecreaseButton = ^TNativeMenuDecreaseButton;
  TNativeMenuDecreaseButton = object(TMenuDecreaseButton) end;
const
  MenuIncreaseButtonVMTAnchor: packed record end = ();
type
  PNativeMenuIncreaseButton = ^TNativeMenuIncreaseButton;
  TNativeMenuIncreaseButton = object(TMenuIncreaseButton) end;
const
  MenuCloseButtonVMTAnchor: packed record end = ();
type
  PNativeMenuCloseButton = ^TNativeMenuCloseButton;
  TNativeMenuCloseButton = object(TMenuCloseButton) end;
const
  MenuRowColors: array[Boolean] of Word = (9, 7);

var
  MenuScrollVMT: UIBASE.TControlVMT8 absolute MenuScrollVMTAnchor;
  BytesMenuScrollVMT: array[0..39] of Byte absolute MenuScrollVMTAnchor;
  MenuRepairButtonVMT: UIBASE.TControlVMT7 absolute MenuRepairButtonVMTAnchor;
  BytesMenuRepairButtonVMT: array[0..35] of Byte absolute MenuRepairButtonVMTAnchor;
  MenuLocateButtonVMT: UIBASE.TControlVMT7 absolute MenuLocateButtonVMTAnchor;
  BytesMenuLocateButtonVMT: array[0..35] of Byte absolute MenuLocateButtonVMTAnchor;
  MenuDecreaseButtonVMT: UIBASE.TControlVMT7 absolute MenuDecreaseButtonVMTAnchor;
  BytesMenuDecreaseButtonVMT: array[0..35] of Byte absolute MenuDecreaseButtonVMTAnchor;
  MenuIncreaseButtonVMT: UIBASE.TControlVMT7 absolute MenuIncreaseButtonVMTAnchor;
  BytesMenuIncreaseButtonVMT: array[0..35] of Byte absolute MenuIncreaseButtonVMTAnchor;
  MenuCloseButtonVMT: UIBASE.TControlVMT7 absolute MenuCloseButtonVMTAnchor;
  BytesMenuCloseButtonVMT: array[0..35] of Byte absolute MenuCloseButtonVMTAnchor;
