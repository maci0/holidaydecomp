{ Canonical initializers and views for the owning game unit. }

const
  SouthVmt7Anchor: packed record end = ();
type
  PNativeCompassSouthToggle = ^TNativeCompassSouthToggle;
  TNativeCompassSouthToggle = object(TCompassSouthToggle) end;
const
  EastVmt7Anchor: packed record end = ();
type
  PNativeCompassEastToggle = ^TNativeCompassEastToggle;
  TNativeCompassEastToggle = object(TCompassEastToggle) end;
const
  NorthVmt7Anchor: packed record end = ();
type
  PNativeCompassNorthToggle = ^TNativeCompassNorthToggle;
  TNativeCompassNorthToggle = object(TCompassNorthToggle) end;
const
  WestVmt7Anchor: packed record end = ();
type
  PNativeCompassWestToggle = ^TNativeCompassWestToggle;
  TNativeCompassWestToggle = object(TCompassWestToggle) end;
const
  CollapseVmt7Anchor: packed record end = ();
type
  PNativeCompassCollapseButton = ^TNativeCompassCollapseButton;
  TNativeCompassCollapseButton = object(TCompassCollapseButton) end;
const
  NewsCategoryTableStartBytes: array[0..29] of Byte = (
    $00, $00, $00, $00, $00, $00, $FF, $00, $02, $00, $04, $00, $04, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00);
  NewsCategoryWords15And16Bytes: array[0..3] of Byte = (
    $00, $00, $00, $00);
  NewsCategoryWords17To48Bytes: array[0..63] of Byte = (
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $02, $00, $02, $00, $02, $00,
    $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $FF, $00,
    $FF, $00, $FF, $00, $00, $00, $00, $00, $04, $00, $00, $00, $00, $00, $00, $00, $04, $00,
    $04, $00, $03, $00, $03, $00, $02, $00, $02, $00);
  Data1A00_0000: array[0..141] of Byte = (
    $02, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00,
    $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00,
    $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00, $01, $00,
    $00, $00, $00, $00, $04, $00, $04, $00, $04, $00, $00, $00, $00, $00, $60, $01, $3F, $01,
    $6B, $00, $16, $01, $8B, $00, $36, $01, $8F, $00, $16, $01, $AF, $00, $36, $01, $B3, $00,
    $16, $01, $D3, $00, $36, $01, $D7, $00, $16, $01, $F7, $00, $36, $01, $00, $00, $00, $00,
    $10, $00, $10, $00, $10, $00, $00, $00, $60, $01, $10, $00, $20, $00, $1E, $00);
  FourColumnFrameRotationBytes: array[0..15] of Byte = (
    $00, $01, $02, $03, $01, $00, $03, $02, $00, $01, $02, $03, $01, $00, $03, $02);
  SixColumnFrameRotationBytes: array[0..23] of Byte = (
    $00, $01, $02, $03, $04, $05, $01, $02, $03, $00, $05, $04, $02, $03, $00, $01, $04, $05,
    $03, $00, $01, $02, $05, $04);

var
  SouthVmt7: UIBASE.TControlVMT6 absolute SouthVmt7Anchor;
  BytesSouthVmt7: array[0..31] of Byte absolute SouthVmt7Anchor;
  EastVmt7: UIBASE.TControlVMT6 absolute EastVmt7Anchor;
  BytesEastVmt7: array[0..31] of Byte absolute EastVmt7Anchor;
  NorthVmt7: UIBASE.TControlVMT6 absolute NorthVmt7Anchor;
  BytesNorthVmt7: array[0..31] of Byte absolute NorthVmt7Anchor;
  WestVmt7: UIBASE.TControlVMT6 absolute WestVmt7Anchor;
  BytesWestVmt7: array[0..31] of Byte absolute WestVmt7Anchor;
  CollapseVmt7: UIBASE.TControlVMT7 absolute CollapseVmt7Anchor;
  BytesCollapseVmt7: array[0..35] of Byte absolute CollapseVmt7Anchor;
  NewsCategoryWords15And16: array[0..1] of Word absolute NewsCategoryWords15And16Bytes;
  NewsCategoryByMessageKind: array[0..89] of Word absolute NewsCategoryTableStartBytes;
