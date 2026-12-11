{ Canonical initializers and views for the owning game unit. }

const
  FinanceMenuButtonVMTAnchor: packed record end = ();
type
  PNativeFinanceMenuButton = ^TNativeFinanceMenuButton;
  TNativeFinanceMenuButton = object(TFinanceMenuButton) end;
const
  FinanceValueToggleVMTAnchor: packed record end = ();
type
  PNativeFinanceValueToggle = ^TNativeFinanceValueToggle;
  TNativeFinanceValueToggle = object(TFinanceValueToggle) end;
const
  FinanceModeAndTaxCycleBytes: array[0..17] of Byte = (
    $1D, $1E, $1F, $20, $21, $22, $05, $01, $01, $02, $03, $04, $00, $02, $03, $04, $05, $00);

var
  FinanceMenuButtonVMT: UIBASE.TControlVMT7 absolute FinanceMenuButtonVMTAnchor;
  BytesFinanceMenuButtonVMT: array[0..35] of Byte absolute FinanceMenuButtonVMTAnchor;
  FinanceValueToggleVMT: UIBASE.TControlVMT6 absolute FinanceValueToggleVMTAnchor;
  BytesFinanceValueToggleVMT: array[0..31] of Byte absolute FinanceValueToggleVMTAnchor;
  FinanceModeNameIndices: array[0..5] of ShortInt absolute FinanceModeAndTaxCycleBytes;
