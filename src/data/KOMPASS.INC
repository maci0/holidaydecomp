{ Canonical initializers and views for the owning game unit. }

const
  CompassSouthToggleVMTAnchor: packed record end = ();
type
  PNativeCompassSouthToggle = ^TNativeCompassSouthToggle;
  TNativeCompassSouthToggle = object(TCompassSouthToggle) end;
const
  CompassEastToggleVMTAnchor: packed record end = ();
type
  PNativeCompassEastToggle = ^TNativeCompassEastToggle;
  TNativeCompassEastToggle = object(TCompassEastToggle) end;
const
  CompassNorthToggleVMTAnchor: packed record end = ();
type
  PNativeCompassNorthToggle = ^TNativeCompassNorthToggle;
  TNativeCompassNorthToggle = object(TCompassNorthToggle) end;
const
  CompassWestToggleVMTAnchor: packed record end = ();
type
  PNativeCompassWestToggle = ^TNativeCompassWestToggle;
  TNativeCompassWestToggle = object(TCompassWestToggle) end;
const
  CompassCollapseButtonVMTAnchor: packed record end = ();
type
  PNativeCompassCollapseButton = ^TNativeCompassCollapseButton;
  TNativeCompassCollapseButton = object(TCompassCollapseButton) end;

var
  CompassSouthToggleVMT: UIBASE.TControlVMT6 absolute CompassSouthToggleVMTAnchor;
  BytesCompassSouthToggleVMT: array[0..31] of Byte absolute CompassSouthToggleVMTAnchor;
  CompassEastToggleVMT: UIBASE.TControlVMT6 absolute CompassEastToggleVMTAnchor;
  BytesCompassEastToggleVMT: array[0..31] of Byte absolute CompassEastToggleVMTAnchor;
  CompassNorthToggleVMT: UIBASE.TControlVMT6 absolute CompassNorthToggleVMTAnchor;
  BytesCompassNorthToggleVMT: array[0..31] of Byte absolute CompassNorthToggleVMTAnchor;
  CompassWestToggleVMT: UIBASE.TControlVMT6 absolute CompassWestToggleVMTAnchor;
  BytesCompassWestToggleVMT: array[0..31] of Byte absolute CompassWestToggleVMTAnchor;
  CompassCollapseButtonVMT: UIBASE.TControlVMT7 absolute CompassCollapseButtonVMTAnchor;
  BytesCompassCollapseButtonVMT: array[0..35] of Byte absolute CompassCollapseButtonVMTAnchor;
