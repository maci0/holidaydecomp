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
  CompassEastToggleVMT: UIBASE.TControlVMT6 absolute CompassEastToggleVMTAnchor;
  CompassNorthToggleVMT: UIBASE.TControlVMT6 absolute CompassNorthToggleVMTAnchor;
  CompassWestToggleVMT: UIBASE.TControlVMT6 absolute CompassWestToggleVMTAnchor;
  CompassCollapseButtonVMT: UIBASE.TControlVMT7 absolute CompassCollapseButtonVMTAnchor;
