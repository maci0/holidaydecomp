{ Canonical initializers and views for the owning game unit. }

const
  ScoreCloseButtonVMTAnchor: packed record end = ();
type
  PNativeHighScoreCloseButton = ^TNativeHighScoreCloseButton;
  TNativeHighScoreCloseButton = object(THighScoreCloseButton) end;
const
  ScoreBackButtonVMTAnchor: packed record end = ();
type
  PNativeHighScoreBackButton = ^TNativeHighScoreBackButton;
  TNativeHighScoreBackButton = object(THighScoreBackButton) end;
const
  ScoreClearButtonVMTAnchor: packed record end = ();
type
  PNativeHighScoreClearButton = ^TNativeHighScoreClearButton;
  TNativeHighScoreClearButton = object(THighScoreClearButton) end;
const
  ScoreCategory1VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory1Toggle = ^TNativeHighScoreCategory1Toggle;
  TNativeHighScoreCategory1Toggle = object(THighScoreCategory1Toggle) end;
const
  ScoreCategory2VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory2Toggle = ^TNativeHighScoreCategory2Toggle;
  TNativeHighScoreCategory2Toggle = object(THighScoreCategory2Toggle) end;
const
  ScoreCategory3VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory3Toggle = ^TNativeHighScoreCategory3Toggle;
  TNativeHighScoreCategory3Toggle = object(THighScoreCategory3Toggle) end;
const
  ScoreCategory4VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory4Toggle = ^TNativeHighScoreCategory4Toggle;
  TNativeHighScoreCategory4Toggle = object(THighScoreCategory4Toggle) end;
const
  ScoreCategory5VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory5Toggle = ^TNativeHighScoreCategory5Toggle;
  TNativeHighScoreCategory5Toggle = object(THighScoreCategory5Toggle) end;
const
  ScoreCategory6VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory6Toggle = ^TNativeHighScoreCategory6Toggle;
  TNativeHighScoreCategory6Toggle = object(THighScoreCategory6Toggle) end;
const
{$IFDEF EXPANDED}
  ScoreCategory8VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory8Toggle = ^TNativeHighScoreCategory8Toggle;
  TNativeHighScoreCategory8Toggle = object(THighScoreCategory8Toggle) end;
const
  ScoreCategory9VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory9Toggle = ^TNativeHighScoreCategory9Toggle;
  TNativeHighScoreCategory9Toggle = object(THighScoreCategory9Toggle) end;
const
  ScoreCategory10VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory10Toggle = ^TNativeHighScoreCategory10Toggle;
  TNativeHighScoreCategory10Toggle = object(THighScoreCategory10Toggle) end;
const
  ScoreCategory11VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory11Toggle = ^TNativeHighScoreCategory11Toggle;
  TNativeHighScoreCategory11Toggle = object(THighScoreCategory11Toggle) end;
const
  ScoreCategory12VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory12Toggle = ^TNativeHighScoreCategory12Toggle;
  TNativeHighScoreCategory12Toggle = object(THighScoreCategory12Toggle) end;
const
  ScoreCategory13VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory13Toggle = ^TNativeHighScoreCategory13Toggle;
  TNativeHighScoreCategory13Toggle = object(THighScoreCategory13Toggle) end;
const
{$ENDIF}
  ScoreCategory0VMTAnchor: packed record end = ();
type
  PNativeHighScoreCategory0Toggle = ^TNativeHighScoreCategory0Toggle;
  TNativeHighScoreCategory0Toggle = object(THighScoreCategory0Toggle) end;

var
  ScoreCloseButtonVMT: UIBASE.TControlVMT7 absolute ScoreCloseButtonVMTAnchor;
  BytesScoreCloseButtonVMT: array[0..35] of Byte absolute ScoreCloseButtonVMTAnchor;
  ScoreBackButtonVMT: UIBASE.TControlVMT7 absolute ScoreBackButtonVMTAnchor;
  BytesScoreBackButtonVMT: array[0..35] of Byte absolute ScoreBackButtonVMTAnchor;
  ScoreClearButtonVMT: UIBASE.TControlVMT7 absolute ScoreClearButtonVMTAnchor;
  BytesScoreClearButtonVMT: array[0..35] of Byte absolute ScoreClearButtonVMTAnchor;
  ScoreCategory1VMT: UIBASE.TControlVMT6 absolute ScoreCategory1VMTAnchor;
  BytesScoreCategory1VMT: array[0..31] of Byte absolute ScoreCategory1VMTAnchor;
  ScoreCategory2VMT: UIBASE.TControlVMT6 absolute ScoreCategory2VMTAnchor;
  BytesScoreCategory2VMT: array[0..31] of Byte absolute ScoreCategory2VMTAnchor;
  ScoreCategory3VMT: UIBASE.TControlVMT6 absolute ScoreCategory3VMTAnchor;
  BytesScoreCategory3VMT: array[0..31] of Byte absolute ScoreCategory3VMTAnchor;
  ScoreCategory4VMT: UIBASE.TControlVMT6 absolute ScoreCategory4VMTAnchor;
  BytesScoreCategory4VMT: array[0..31] of Byte absolute ScoreCategory4VMTAnchor;
  ScoreCategory5VMT: UIBASE.TControlVMT6 absolute ScoreCategory5VMTAnchor;
  BytesScoreCategory5VMT: array[0..31] of Byte absolute ScoreCategory5VMTAnchor;
  ScoreCategory6VMT: UIBASE.TControlVMT6 absolute ScoreCategory6VMTAnchor;
  BytesScoreCategory6VMT: array[0..31] of Byte absolute ScoreCategory6VMTAnchor;
{$IFDEF EXPANDED}
  ScoreCategory8VMT: UIBASE.TControlVMT6 absolute ScoreCategory8VMTAnchor;
  ScoreCategory9VMT: UIBASE.TControlVMT6 absolute ScoreCategory9VMTAnchor;
  ScoreCategory10VMT: UIBASE.TControlVMT6 absolute ScoreCategory10VMTAnchor;
  ScoreCategory11VMT: UIBASE.TControlVMT6 absolute ScoreCategory11VMTAnchor;
  ScoreCategory12VMT: UIBASE.TControlVMT6 absolute ScoreCategory12VMTAnchor;
  ScoreCategory13VMT: UIBASE.TControlVMT6 absolute ScoreCategory13VMTAnchor;
{$ENDIF}
  ScoreCategory0VMT: UIBASE.TControlVMT6 absolute ScoreCategory0VMTAnchor;
  BytesScoreCategory0VMT: array[0..31] of Byte absolute ScoreCategory0VMTAnchor;
