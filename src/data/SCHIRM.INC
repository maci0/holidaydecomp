{ Canonical initializers and views for the owning game unit. }

const
  MainCompassToggleVMTAnchor: packed record end = ();
type
  PNativeMainCompassToggle = ^TNativeMainCompassToggle;
  TNativeMainCompassToggle = object(TMainCompassToggle) end;
const
  MainCloseButtonVMTAnchor: packed record end = ();
type
  PNativeMainCloseButton = ^TNativeMainCloseButton;
  TNativeMainCloseButton = object(TMainCloseButton) end;
const
  MainMinimizeButtonVMTAnchor: packed record end = ();
type
  PNativeMainMinimizeButton = ^TNativeMainMinimizeButton;
  TNativeMainMinimizeButton = object(TMainMinimizeButton) end;
type
  TMainControlLayoutRow = packed record
    HideControl, Left, Top, Width, Height: SmallInt;
  end;
  TMainControlLayoutRows = array[0..18] of TMainControlLayoutRow;
const
  MainControlLayoutSizeCheck = 1 div Ord(SizeOf(TMainControlLayoutRows) = 190);
  MainControlLayoutRows: TMainControlLayoutRows = (
    (HideControl: 0; Left: 0; Top: 0; Width: 640; Height: 479),
    (HideControl: 1; Left: 0; Top: 0; Width: 16; Height: 16),
    (HideControl: 0; Left: 16; Top: 0; Width: 608; Height: 16),
    (HideControl: 1; Left: 624; Top: 0; Width: 16; Height: 16),
    (HideControl: 0; Left: 0; Top: 16; Width: 640; Height: 18),
    (HideControl: 0; Left: 0; Top: 34; Width: 640; Height: 25),
    (HideControl: 0; Left: 0; Top: 59; Width: 624; Height: 404),
    (HideControl: 0; Left: 624; Top: 59; Width: 16; Height: 404),
    (HideControl: 0; Left: 0; Top: 463; Width: 219; Height: 16),
    (HideControl: 0; Left: 219; Top: 463; Width: 405; Height: 16),
    (HideControl: 0; Left: 624; Top: 463; Width: 16; Height: 16),
    (HideControl: 1; Left: 199; Top: 184; Width: 273; Height: 106),
    (HideControl: 0; Left: 0; Top: 0; Width: 16; Height: 16),
    (HideControl: 0; Left: 16; Top: 0; Width: 257; Height: 16),
    (HideControl: 0; Left: 34; Top: 30; Width: 208; Height: 34),
    (HideControl: 0; Left: 22; Top: 74; Width: 72; Height: 21),
    (HideControl: 0; Left: 173; Top: 74; Width: 72; Height: 21),
    (HideControl: 1; Left: 0; Top: 0; Width: 187; Height: 250),
    (HideControl: 0; Left: 0; Top: 0; Width: 187; Height: 16));
  FinanceHintIds: array[9..14] of Byte = (29, 30, 31, 32, 33, 34);
  OverviewHintIds: array[16..20] of Byte = (24, 25, 26, 27, 28);
  MainModeHintIds: array[0..22] of Byte = (
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22);

var
  MainCompassToggleVMT: UIBASE.TControlVMT6 absolute MainCompassToggleVMTAnchor;
  BytesMainCompassToggleVMT: array[0..31] of Byte absolute MainCompassToggleVMTAnchor;
  MainCloseButtonVMT: UIBASE.TControlVMT7 absolute MainCloseButtonVMTAnchor;
  BytesMainCloseButtonVMT: array[0..35] of Byte absolute MainCloseButtonVMTAnchor;
  MainMinimizeButtonVMT: UIBASE.TControlVMT7 absolute MainMinimizeButtonVMTAnchor;
  BytesMainMinimizeButtonVMT: array[0..35] of Byte absolute MainMinimizeButtonVMTAnchor;
