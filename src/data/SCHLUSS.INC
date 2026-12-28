{ Canonical initializers and views for the owning game unit. }

const
  EndingResumeButtonVMTAnchor: packed record end = ();
type
  PNativeEndingResumeButton = ^TNativeEndingResumeButton;
  TNativeEndingResumeButton = object(TEndingResumeButton) end;
const
  EndingScoresButtonVMTAnchor: packed record end = ();
type
  PNativeEndingScoresButton = ^TNativeEndingScoresButton;
  TNativeEndingScoresButton = object(TEndingScoresButton) end;
const
  EndingQuitButtonVMTAnchor: packed record end = ();
type
  PNativeEndingQuitButton = ^TNativeEndingQuitButton;
  TNativeEndingQuitButton = object(TEndingQuitButton) end;
const
  EndingStartMenuButtonVMTAnchor: packed record end = ();
type
  PNativeEndingStartMenuButton = ^TNativeEndingStartMenuButton;
  TNativeEndingStartMenuButton = object(TEndingStartMenuButton) end;
const
  EndingCloseButtonVMTAnchor: packed record end = ();
type
  PNativeEndingCloseButton = ^TNativeEndingCloseButton;
  TNativeEndingCloseButton = object(TEndingCloseButton) end;
const
  SavedGameMarkerText: string = 'Ich bin ein abgespeichertes Spiel';
  SavedGameSectionHeaders: array[0..8] of string = (
    'Datentypdaten', 'Hauptschirm', 'Spielwerte', 'Abrechnung',
    'Listen', 'Bauunit', 'Compbau', 'Bilanz', 'Schluss');
  StartMapHeaderText: string = 'Ich bin eine Startmap (Version 2)';
  StartMapFooterText: string = 'Schluss Startmap (Version 2)';
  MidiPlaylistNames: array[0..6] of string[12] = (
    'anotrian.mid', 'dub.mid', 'floatin''.mid', 'samba.mid',
    'ukanchi.mid', 'cuban.mid', 'holiday.mid');

var
  EndingResumeButtonVMT: UIBASE.TControlVMT7 absolute EndingResumeButtonVMTAnchor;
  BytesEndingResumeButtonVMT: array[0..35] of Byte absolute EndingResumeButtonVMTAnchor;
  EndingScoresButtonVMT: UIBASE.TControlVMT7 absolute EndingScoresButtonVMTAnchor;
  BytesEndingScoresButtonVMT: array[0..35] of Byte absolute EndingScoresButtonVMTAnchor;
  EndingQuitButtonVMT: UIBASE.TControlVMT7 absolute EndingQuitButtonVMTAnchor;
  BytesEndingQuitButtonVMT: array[0..35] of Byte absolute EndingQuitButtonVMTAnchor;
  EndingStartMenuButtonVMT: UIBASE.TControlVMT7 absolute EndingStartMenuButtonVMTAnchor;
  BytesEndingStartMenuButtonVMT: array[0..35] of Byte absolute EndingStartMenuButtonVMTAnchor;
  EndingCloseButtonVMT: UIBASE.TControlVMT7 absolute EndingCloseButtonVMTAnchor;
  BytesEndingCloseButtonVMT: array[0..35] of Byte absolute EndingCloseButtonVMTAnchor;
