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
const
  MainControlLayoutRowBytes: array[0..141] of Byte = (
    $00, $00, $00, $00, $00, $00, $80, $02, $DF, $01, $01, $00, $00, $00, $00, $00, $10, $00,
    $10, $00, $00, $00, $10, $00, $00, $00, $60, $02, $10, $00, $01, $00, $70, $02, $00, $00,
    $10, $00, $10, $00, $00, $00, $00, $00, $10, $00, $80, $02, $12, $00, $00, $00, $00, $00,
    $22, $00, $80, $02, $19, $00, $00, $00, $00, $00, $3B, $00, $70, $02, $94, $01, $00, $00,
    $70, $02, $3B, $00, $10, $00, $94, $01, $00, $00, $00, $00, $CF, $01, $DB, $00, $10, $00,
    $00, $00, $DB, $00, $CF, $01, $95, $01, $10, $00, $00, $00, $70, $02, $CF, $01, $10, $00,
    $10, $00, $01, $00, $C7, $00, $B8, $00, $11, $01, $6A, $00, $00, $00, $00, $00, $00, $00,
    $10, $00, $10, $00, $00, $00, $10, $00, $00, $00, $01, $01, $10, $00, $00, $00);
  PadData1600_0000_L0000: array[0..323] of Byte = (
    $22, $00, $1E, $00, $D0, $00, $22, $00, $00, $00, $16, $00, $4A, $00, $48, $00, $15, $00,
    $00, $00, $AD, $00, $4A, $00, $48, $00, $15, $00, $01, $00, $00, $00, $00, $00, $BB, $00,
    $FA, $00, $00, $00, $00, $00, $00, $00, $BB, $00, $10, $00, $1D, $1E, $1F, $20, $21, $22,
    $18, $19, $1A, $1B, $1C, $00, $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0A, $0B,
    $0C, $0D, $0E, $0F, $10, $11, $12, $13, $14, $15, $16, $00, $00, $00, $00, $00, $54, $01,
    $4F, $01, $00, $00, $00, $00, $54, $01, $EB, $00, $00, $00, $00, $00, $54, $01, $41, $00,
    $C5, $00, $07, $00, $2C, $01, $21, $00, $C5, $00, $23, $00, $2C, $01, $3D, $00, $10, $00,
    $00, $00, $54, $01, $10, $00, $00, $00, $00, $00, $10, $00, $10, $00, $00, $00, $29, $00,
    $36, $00, $29, $00, $6C, $00, $29, $00, $00, $00, $4B, $00, $36, $00, $4B, $00, $6C, $00,
    $4B, $00, $00, $00, $6D, $00, $36, $00, $6D, $00, $6A, $00, $6D, $00, $00, $00, $8F, $00,
    $34, $00, $8F, $00, $00, $00, $00, $00, $9B, $01, $D9, $00, $10, $00, $00, $00, $9B, $01,
    $10, $00, $00, $00, $00, $00, $0F, $00, $0F, $00, $73, $00, $2E, $00, $F0, $00, $AB, $00,
    $F4, $00, $BF, $00, $40, $01, $CF, $00, $F4, $00, $BF, $00, $40, $01, $CF, $00, $45, $01,
    $BF, $00, $91, $01, $CF, $00, $45, $01, $BF, $00, $91, $01, $CF, $00, $2E, $00, $1A, $00,
    $4A, $00, $2A, $00, $2E, $00, $1A, $00, $4A, $00, $2A, $00, $2E, $00, $BE, $00, $4A, $00,
    $CE, $00, $2E, $00, $BE, $00, $4A, $00, $CE, $00, $0B, $00, $2E, $00, $6E, $00, $B9, $00,
    $73, $00, $AC, $00, $EF, $00, $BA, $00, $F5, $00, $2E, $00, $8F, $01, $BA, $00, $00, $01,
    $02, $03, $04, $05, $06, $07, $08, $00, $00, $01, $02, $03, $04, $05, $06, $07, $08, $00);

type
  TInfoBoxModeLookup = packed record
    Prefix: array[0..$17C] of Byte;
    ByBuildingClass: array[0..0] of ShortInt;
  end;

var
  MainCompassToggleVMT: UIBASE.TControlVMT6 absolute MainCompassToggleVMTAnchor;
  BytesMainCompassToggleVMT: array[0..31] of Byte absolute MainCompassToggleVMTAnchor;
  MainCloseButtonVMT: UIBASE.TControlVMT7 absolute MainCloseButtonVMTAnchor;
  BytesMainCloseButtonVMT: array[0..35] of Byte absolute MainCloseButtonVMTAnchor;
  MainMinimizeButtonVMT: UIBASE.TControlVMT7 absolute MainMinimizeButtonVMTAnchor;
  BytesMainMinimizeButtonVMT: array[0..35] of Byte absolute MainMinimizeButtonVMTAnchor;
{$IFDEF HD_WIN32}
  Data1600: array[0..393] of Byte; { assembled by SPANDATA }
{$ELSE}
  PadData1600_0000: array[0..529] of Byte absolute PadData1600_0000_L0000;
  Data1600: array[0..511] of Byte absolute PadData1600_0000_L0000;
{$ENDIF}
  InfoBoxModeLookup: TInfoBoxModeLookup absolute Data1600;

type
  TMainControlLayoutRow = packed record
    HideControl, Left, Top, Width, Height: SmallInt;
  end;
  TMainControlLayoutRows = array[0..10] of TMainControlLayoutRow;
const
  MainControlLayoutSizeCheck = 1 div Ord(SizeOf(TMainControlLayoutRows) = 110);
var
  MainControlLayoutRows: TMainControlLayoutRows absolute MainControlLayoutRowBytes;
