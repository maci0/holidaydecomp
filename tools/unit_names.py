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
    20: ("SOUND.PAS", "the 42 sound commands"),
    21: ("BAUEN.PAS", "the building unit: placement, roads and the eleven kinds"),
    22: ("MAP.PAS", "the map unit: six maps, the board and the search"),
    23: ("UEMAP2.PAS", "the overview map"),
    24: ("UIBASE.PAS", "shared bitmap controls and their input dispatch; reconstruction name"),
}
