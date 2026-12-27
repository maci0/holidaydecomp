#!/usr/bin/env python3
"""Curated working unit names and roles by native code segment.

The tree and unit dossier share JOBS. Native RTTI supplies reviewed unit
identifiers; other names describe reconstructed source ownership. See
`docs/source-layout.md` for that distinction and `docs/units.md` for evidence.

Segment 17 is ANIM because it loads and consumes the animation tables.
Segment 19 is OBJEKT because it primarily updates the object table.
"""

from __future__ import annotations

JOBS: dict[int, tuple[str, str]] = {
    0: ("HOLIDAY.DPR", "start-up, the CD check, the intro and the main form's bitmap"),
    1: ("ABRECHNE.PAS", "the accounting pass over a game's ledger"),
    2: ("DATEN.PAS", "loads and saves the game data files and the map"),
    3: ("BAUMENU.PAS", "the building window"),
    4: ("SCHIRM.PAS", "main window and exit dialog"),
    5: ("AUKTION.PAS", "the auction of buildings and land"),
    6: ("GFX.PAS", "the display's shared helpers, bitmaps and the map allocators"),
    7: ("INFOBOXU.PAS", "information, compass and map-loader windows"),
    8: ("DATMENU.PAS", "file menu, high scores, progress, pause and help"),
    9: ("MONITOR.PAS", "the TV window and its data files"),
    10: ("DARSTELL.PAS", "the map's rendering pass"),
    11: ("START.PAS", "the start screen and the credits"),
    12: ('OPTIONEN.PAS', "the options screen"),
    13: ("SCHLUSS.PAS", "the end-of-game form and the linked lists"),
    14: ('GELDMENU.PAS', "the money screen"),
    15: ("WORLDOBJ.PAS", "world-object placement, demolition and region membership; reconstruction name"),
    16: ("UBERMENU.PAS", "the upper menu"),
    17: ("ANIM.PAS", "the animation tables: animdat1-4.dat and neintrag.dat"),
    18: ("EREIGN.PAS", "events and construction"),
    19: ("OBJEKT.PAS", "the object step: the object table and its dispatch"),
    20: ("SOUND.PAS", "sabotage, building and disaster events; WaveMix bank in WAVEFX.PAS"),
    21: ("BAUEN.PAS", "the building unit: placement, roads and the eleven kinds"),
    22: ("MAP.PAS", "the map unit: six maps, the board and the search"),
    23: ("UEMAP2.PAS", "the overview map"),
    24: ("UIBASE.PAS", "shared bitmap controls and their input dispatch; reconstruction name"),
}


#: (segment, unit, form classes, evidence) for every mapped source unit, in native
#: segment order. STATEIO also sits in segment 0 but declares no form.
SOURCE_UNITS: tuple[tuple[int, str, tuple[str, ...], str], ...] = (
    (0, 'BACKGROU', ('THintergrund',), 'form THintergrund'),
    (0, 'DUMMY', ('TDummyForm',), 'form TDummyForm'),
    (1, 'ABRECHNE', (), 'accounting phases, scenario win/loss checks and actor net worth; tables from abrechne.dat'),
    (2, 'SESSION', (), 'economy model setup and window geometry state persistence'),
    (2, 'DATEN', (), 'MoDatyp/Namen/ereignis/holiday.mid, font tables'),
    (2, 'MODEBAR', (), 'main-screen mode-bar button state machine and tool switching'),
    (2, 'TIMEEVNT', (), 'timed event table loader and scheduler'),
    (3, 'BAUMENU', ('TBaumenue',), 'build menu form, Baumenu.dat/.txt, bauwin*.BMP'),
    (3, 'MIDIPLAY', (), 'MIDI music playback and playlist controller'),
    (3, 'MAPCURS', (), 'map pointer, mode-bar hit testing and screen-to-tile projection'),
    (4, 'SCHIRM', ('THauptschirm',), 'native Schirm form unit'),
    (4, 'ENDE', ('TEndeform',), 'native Ende form unit'),
    (4, 'COMMONTX', (), 'shared menu caption and context hint text loader'),
    (5, 'AUKTION', ('TAuktionsform',), 'native Auktion form unit'),
    (5, 'SABOTAGE', ('TSabowin',), 'native Sabotage form unit'),
    (5, 'MAPTOOLS', (), 'map cursor construction, demolition and terrain tool dispatch'),
    (6, 'GFX', (), 'calendar and graphics helpers'),
    (6, 'GAMELOAD', (), 'game resource allocation, bitmap loading and session teardown'),
    (6, 'CREDIT', ('TCreditform',), 'native Credit form unit'),
    (7, 'INFOBOXU', ('TInfobox2',), 'native Infoboxu form unit'),
    (7, 'KOMPASS', ('TKompassform',), 'native Kompass form unit'),
    (7, 'LADEN', ('TLadenForm',), 'native Laden form unit'),
    (8, 'DATMENU', ('TDateimenue',), 'native Datmenu form unit'),
    (8, 'HIGHSCOR', ('Thighscoreform',), 'native highscor form unit'),
    (8, 'WASNUN', ('TWasNunForm',), 'native Wasnun form unit'),
    (8, 'PAUSE', ('TPauseform',), 'native Pause form unit'),
    (8, 'HELP', ('THelpform',), 'native Help form unit'),
    (9, 'MONITOR', ('TFernseher',), 'TV form, Haus*.dat, Auswahl.txt'),
    (10, 'DARSTELL', (), 'darstell.dat; stock Printers code follows it in the native segment'),
    (11, 'START', ('TStartform',), 'start screen, start*.bmp, scr*.bmp'),
    (12, 'OPTIONEN', ('TOptionenform',), 'options form, optionen.bmp, opt*.bmp'),
    (13, 'SCHLUSS', ('TSchlussform',), 'closing form, AB*.avi endings'),
    (14, 'GELDMENU', ('TGeldmenuform',), 'money menu form, Geldmenu.dat, GELDMENU*.BMP'),
    (15, 'WORLDOBJ', (), 'world-object placement, actor balances and region membership'),
    (16, 'UBERMENU', ('Tumenuform',), 'upper menu form, menu*.bmp'),
    (17, 'ANIM', (), 'actor slots: spawning, sprite rendering and tile-layer bookkeeping; loads animdat1-4.dat and neintrag.dat'),
    (18, 'EREIGN', (), 'event actors and construction previews'),
    (19, 'OBJEKT', (), 'object motion, dispatch and event callbacks'),
    (20, 'SOUND', (), 'sabotage, building and disaster events'),
    (20, 'WAVEFX', (), 'WaveMix sound effect bank (butt*.wav, brandung.wav and more)'),
    (21, 'BAUEN', (), 'WLB*/WLT* road- and building-placement logic, Compbau.dat'),
    (22, 'MAP', (), 'Maperste.dat: map data'),
    (23, 'UEMAP2', ('TUebersichtsmap2',), 'overview map form, UEMAP2.dat, ue*.BMP'),
    (24, 'UIBASE', (), 'shared bitmap controls and input dispatch'),
)

#: The original's resource name table order (`docs/units.md`): the form
#: classes as the linker recorded them, i.e. the order their units were linked.
FORM_ORDER = (
    "THintergrund", "TBaumenue", "THauptschirm", "TAuktionsform", "TSabowin", "TInfobox2",
    "TDateimenue", "TEndeform", "TKompassform", "TDummyForm", "TFernseher", "TStartform",
    "TLadenForm", "TOptionenform", "Thighscoreform", "TSchlussform", "TGeldmenuform",
    "Tumenuform", "TWasNunForm", "TCreditform", "TPauseform", "TUebersichtsmap2", "THelpform",
)


def form_unit(cls: str) -> tuple[int, str]:
    """(segment, unit) of the source unit declaring form class *cls*."""
    return next((segment, unit) for segment, unit, classes, _ in SOURCE_UNITS if cls in classes)

