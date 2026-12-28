{ Canonical initializers and views for the owning game unit. }

const
  FinanceModePrevious: TFinanceModeCycle = (5, 0, 1, 2, 3, 4);
  FinanceModeNext: TFinanceModeCycle = (1, 2, 3, 4, 5, 0);
  FinanceModeByItem: TFinanceModeByItem = (0, 1, 2, 3, 4, 5);
  FinanceModeSelectedItem: TFinanceSelectedItems = (9, 10, 11, 12, 13, 14);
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
  FinanceModeNameIndices: array[0..5] of ShortInt = (29, 30, 31, 32, 33, 34);
  RenovationCyclePrevious: array[0..5] of Byte = (5, 1, 1, 2, 3, 4);
  RenovationCycleNext: array[0..5] of Byte = (0, 2, 3, 4, 5, 0);

var
  FinanceMenuButtonVMT: UIBASE.TControlVMT7 absolute FinanceMenuButtonVMTAnchor;
  BytesFinanceMenuButtonVMT: array[0..35] of Byte absolute FinanceMenuButtonVMTAnchor;
  FinanceValueToggleVMT: UIBASE.TControlVMT6 absolute FinanceValueToggleVMTAnchor;
  BytesFinanceValueToggleVMT: array[0..31] of Byte absolute FinanceValueToggleVMTAnchor;
