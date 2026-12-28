{ Canonical initializers and views for the owning game unit. }

const
  CreditCloseButtonVMTAnchor: packed record end = ();
type
  PNativeCreditCloseButton = ^TNativeCreditCloseButton;
  TNativeCreditCloseButton = object(TCreditCloseButton) end;

var
  CreditCloseButtonVMT: UIBASE.TControlVMT7 absolute CreditCloseButtonVMTAnchor;
  BytesCreditCloseButtonVMT: array[0..35] of Byte absolute CreditCloseButtonVMTAnchor;
