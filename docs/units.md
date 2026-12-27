# Source unit map

`tools/gen_docs_index.py` renders the unit table and curated roles in `tools/unit_names.py`.
Segment membership and form RTTI are evidence. Filenames and subsystem labels are reconstruction choices.
[Current status](../STATUS.md) owns progress counts. [Native addressing](native-format.md#native-addresses) owns the address convention.

| Segment | Tracked unit | Form classes | Working role |
| ---: | --- | --- | --- |
| 0 | [STATEIO.PAS](../src/main/STATEIO.PAS) | logic-only | native 0243..1FCD, before form class metadata; reconstruction name |
| 0 | [BACKGROU.PAS](../src/main/BACKGROU.PAS) | `THintergrund` | shares segment 0's role with HOLIDAY.DPR |
| 0 | [DUMMY.PAS](../src/main/DUMMY.PAS) | `TDummyForm` | shares segment 0's role with HOLIDAY.DPR |
| 1 | [ABRECHNE.PAS](../src/main/ABRECHNE.PAS) | logic-only | the accounting pass over a game's ledger |
| 2 | [SESSION.PAS](../src/main/SESSION.PAS) | logic-only | shares segment 2's role with DATEN.PAS |
| 2 | [DATEN.PAS](../src/main/DATEN.PAS) | logic-only | loads and saves the game data files and the map |
| 2 | [MODEBAR.PAS](../src/main/MODEBAR.PAS) | logic-only | shares segment 2's role with DATEN.PAS |
| 2 | [TIMEEVNT.PAS](../src/main/TIMEEVNT.PAS) | logic-only | shares segment 2's role with DATEN.PAS |
| 3 | [BAUMENU.PAS](../src/main/BAUMENU.PAS) | `TBaumenue` | the building window |
| 3 | [MIDIPLAY.PAS](../src/main/MIDIPLAY.PAS) | logic-only | shares segment 3's role with BAUMENU.PAS |
| 3 | [MAPCURS.PAS](../src/main/MAPCURS.PAS) | logic-only | shares segment 3's role with BAUMENU.PAS |
| 4 | [SCHIRM.PAS](../src/main/SCHIRM.PAS) | `THauptschirm` | main window and exit dialog |
| 4 | [ENDE.PAS](../src/main/ENDE.PAS) | `TEndeform` | shares segment 4's role with SCHIRM.PAS |
| 4 | [COMMONTX.PAS](../src/main/COMMONTX.PAS) | logic-only | shares segment 4's role with SCHIRM.PAS |
| 5 | [AUKTION.PAS](../src/main/AUKTION.PAS) | `TAuktionsform` | the auction of buildings and land |
| 5 | [SABOTAGE.PAS](../src/main/SABOTAGE.PAS) | `TSabowin` | shares segment 5's role with AUKTION.PAS |
| 5 | [MAPTOOLS.PAS](../src/main/MAPTOOLS.PAS) | logic-only | shares segment 5's role with AUKTION.PAS |
| 6 | [GFX.PAS](../src/main/GFX.PAS) | logic-only | the display's shared helpers, bitmaps and the map allocators |
| 6 | [GAMELOAD.PAS](../src/main/GAMELOAD.PAS) | logic-only | shares segment 6's role with GFX.PAS |
| 6 | [CREDIT.PAS](../src/main/CREDIT.PAS) | `TCreditform` | credits window; native Credit unit identifier from RTTI |
| 7 | [INFOBOXU.PAS](../src/main/INFOBOXU.PAS) | `TInfobox2` | information, compass and map-loader windows |
| 7 | [KOMPASS.PAS](../src/main/KOMPASS.PAS) | `TKompassform` | shares segment 7's role with INFOBOXU.PAS |
| 7 | [LADEN.PAS](../src/main/LADEN.PAS) | `TLadenForm` | shares segment 7's role with INFOBOXU.PAS |
| 8 | [DATMENU.PAS](../src/main/DATMENU.PAS) | `TDateimenue` | file menu, high scores, progress, pause and help |
| 8 | [HIGHSCOR.PAS](../src/main/HIGHSCOR.PAS) | `Thighscoreform` | shares segment 8's role with DATMENU.PAS |
| 8 | [WASNUN.PAS](../src/main/WASNUN.PAS) | `TWasNunForm` | shares segment 8's role with DATMENU.PAS |
| 8 | [PAUSE.PAS](../src/main/PAUSE.PAS) | `TPauseform` | shares segment 8's role with DATMENU.PAS |
| 8 | [HELP.PAS](../src/main/HELP.PAS) | `THelpform` | shares segment 8's role with DATMENU.PAS |
| 9 | [MONITOR.PAS](../src/main/MONITOR.PAS) | `TFernseher` | the TV window and its data files |
| 10 | [DARSTELL.PAS](../src/main/DARSTELL.PAS) | logic-only | the map's rendering pass |
| 11 | [START.PAS](../src/main/START.PAS) | `TStartform` | the start screen and the credits |
| 12 | [OPTIONEN.PAS](../src/main/OPTIONEN.PAS) | `TOptionenform` | the options screen |
| 13 | [SCHLUSS.PAS](../src/main/SCHLUSS.PAS) | `TSchlussform` | the end-of-game form and the linked lists |
| 14 | [GELDMENU.PAS](../src/main/GELDMENU.PAS) | `TGeldmenuform` | the money screen |
| 15 | [WORLDOBJ.PAS](../src/main/WORLDOBJ.PAS) | logic-only | world-object placement, demolition and region membership; reconstruction name |
| 16 | [UBERMENU.PAS](../src/main/UBERMENU.PAS) | `Tumenuform` | the upper menu |
| 17 | [ANIM.PAS](../src/main/ANIM.PAS) | logic-only | the animation tables: animdat1-4.dat and neintrag.dat |
| 18 | [EREIGN.PAS](../src/main/EREIGN.PAS) | logic-only | events and construction |
| 19 | [OBJEKT.PAS](../src/main/OBJEKT.PAS) | logic-only | the object step: the object table and its dispatch |
| 20 | [SOUND.PAS](../src/main/SOUND.PAS) | logic-only | sabotage, building and disaster events; WaveMix bank in WAVEFX.PAS |
| 20 | [WAVEFX.PAS](../src/main/WAVEFX.PAS) | logic-only | shares segment 20's role with SOUND.PAS |
| 21 | [BAUEN.PAS](../src/main/BAUEN.PAS) | logic-only | the building unit: placement, roads and the eleven kinds |
| 22 | [MAP.PAS](../src/main/MAP.PAS) | logic-only | the map unit: six maps, the board and the search |
| 23 | [UEMAP2.PAS](../src/main/UEMAP2.PAS) | `TUebersichtsmap2` | the overview map |
| 24 | [UIBASE.PAS](../src/main/UIBASE.PAS) | logic-only | shared bitmap controls and their input dispatch; reconstruction name |

## Build support

- [HOLIDAY.DPR](../src/main/HOLIDAY.DPR) creates the forms and starts the VCL application.
- [Form sources](../src/forms/README.md) own component layouts and callback wiring.
- Local `*.INC` data files hold reference-derived constants in their declaring game units. `DATAVAL.PAS` provides zero-storage compatibility views; it, `POOLS.PAS` and `TABLES.PAS` remain unlinked from the program.

See [source ownership](source-layout.md) before moving definitions or assigning original unit names.
