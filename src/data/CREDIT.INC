{ Canonical initializers and views for the owning game unit. }

const
  CreditCloseButtonVMTAnchor: packed record end = ();
type
  PNativeCreditCloseButton = ^TNativeCreditCloseButton;
  TNativeCreditCloseButton = object(TCreditCloseButton) end;
const
  Data3C00_L0180: array[0..77] of Byte = (
    $28, $00, $28, $00, $00, $00, $00, $00, $28, $00, $00, $00, $00, $00, $00, $00, $14, $00,
    $0C, $00, $37, $00, $19, $00, $00, $00, $82, $00, $00, $00, $9B, $00, $0F, $00, $04, $00,
    $14, $00, $08, $00, $28, $00, $28, $00, $00, $00, $28, $00, $28, $00, $28, $00, $00, $00,
    $0F, $00, $14, $00, $0C, $00, $37, $00, $19, $00, $00, $00, $50, $00, $00, $00, $69, $00,
    $00, $00, $FF, $FF, $14, $00);
  SoundReplayDelayHeadBytes: array[0..49] of Byte = (
    $0D, $00, $32, $00, $32, $00, $32, $00, $32, $00, $00, $00, $32, $00, $32, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $32, $00, $32, $00, $00, $00,
    $32, $00, $19, $00, $00, $00, $00, $00, $00, $00, $00, $00, $32, $00);
  Data3E00_L0000: array[0..35] of Byte = (
    $32, $00, $00, $00, $00, $00, $00, $00, $32, $00, $32, $00, $00, $00, $19, $00, $32, $00,
    $32, $00, $00, $00, $00, $00, $32, $00, $19, $00, $19, $00, $19, $00, $19, $00, $19, $00);
  SoundLoadedFlagBytes: array[0..41] of Byte = (
    $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01,
    $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01,
    $01, $01, $01, $01, $01, $01);

var
  CreditCloseButtonVMT: UIBASE.TControlVMT7 absolute CreditCloseButtonVMTAnchor;
  BytesCreditCloseButtonVMT: array[0..35] of Byte absolute CreditCloseButtonVMTAnchor;
{$IFDEF HD_WIN32}
  SoundReplayDelayBytes: array[0..85] of Byte; { assembled by SPANDATA }
{$ELSE}
  Data3E00: array[0..105] of Byte absolute Data3E00_L0000;
{$ENDIF}
