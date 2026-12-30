# Source layout and naming

Tracked units, form classes and support code are reconstructions; original filenames remain unproven. See [unit map](units.md) and [native addresses](native-format.md#native-addresses).

## Pascal sources

Committed `src/main/*.PAS` and `src/main/HOLIDAY.DPR` are the authoritative compiler inputs (builds never read original EXEs). Private type names reflect consuming subsystems or observed layouts while preserving published RTTI names, bounds, signedness and storage views; clearer names prove neither storage ownership nor unknown field semantics.

## Ownership evidence

- Form class names, published callbacks and unit-name fields come from RTTI/form streams.
- Segment membership and relocations constrain grouping; filenames and private record/field names are reconstruction choices. Neither readable names nor matching bytes prove original ownership.

Unit grouping and native order (implementation dependencies place each native successor first, reproducing segments 0–24 while preserving interface dependencies, runtime roots and shared BSS checked by native-recovery tests; a placement constraint, not proof of original unit boundaries; `POOLS`, `TABLES` and zero-storage `DATAVAL` stay unlinked; local generated data includes supply initialized game backing):

- **Seg 0 (`STATEIO`, `BACKGROU`, `DUMMY`)**: `STATEIO` (reconstruction name) holds the 6 early routines `0243..1FCD`; RTTI retains `Backgrou` (background form + preceding routines) and `Dummy` (dummy form, show/hide helpers, grid queries). Grouping reproduces placement without proving ownership.
- **`MONITOR.PAS`**: RTTI `Monitor` (`TFernseher`); 8 callbacks precede remaining file routines, restoring all 57 segment-9 entries.
- **`GFX.PAS`, `GAMELOAD.PAS`, `CREDIT.PAS`**: `GFX` holds calendar/drawing helpers; `GAMELOAD` holds game resource allocation, bitmap loading and session teardown; `CREDIT` (RTTI `Credit`) owns credit form/callbacks after them, keeping `Dummy`/`WinProcs` in seg 0 without extra runtime calls.
- **Seg 8 (`DATMENU`, `HIGHSCOR`, `WASNUN`, `PAUSE`, `HELP`)**: RTTI spellings `Datmenu`, `highscor`, `Wasnun`, `Pause`, `Help` in native order.
- **Seg 7 (`INFOBOXU`, `KOMPASS`, `LADEN`)**: RTTI `Infoboxu`, `Kompass`, `Laden` in native order; compass/loader callback objects live in their own units.
- **Seg 4 (`SCHIRM`, `ENDE`, `COMMONTX`)**: RTTI `Schirm`, `Ende` followed by shared common-text loader `COMMONTX`.
- **Seg 5 (`AUKTION`, `SABOTAGE`, `MAPTOOLS`)**: RTTI `Auktion`, `Sabotage` followed by shared cursor-tool dispatch `MAPTOOLS`; `AUKTION` keeps only form pointer `AuctionForm` over `MAP.AuctionDecisions`.
- **`UEMAP2.PAS`**: RTTI `Uemap2` (replaces `UEBERMAP.PAS`), interleaved handlers/free procs.
- **`UIBASE`, `START`**: `UIBASE` (curated role name) owns bitmap-control objects (restoring control payloads/relocs) and shared pure record/pointer types imported by `MAP`, removing cross-unit `absolute` pointer views without altering unit init order. `START` (RTTI `Start`) shares text/constructor/mode records across editions via field-level `EXPANDED` guards (identical field order/widths/bounds), reads opponent counts via `ActorCountState`, and interleaves handlers/free procs calling `UIBASE` controls and stock setters.
- **Seg 2 (`SESSION`, `DATEN`, `MODEBAR`, `TIMEEVNT`)**: `SESSION` holds shared economy model setup and window geometry persistence (`WriteWindowStates`/`RestoreWindowStates`), `DATEN` holds data/font/table loading and map queries, `MODEBAR` owns the main-screen mode-bar state machine, and `TIMEEVNT` holds timed-event loading/scheduling. `SESSION` and `MODEBAR` are shared across all editions.
- **Seg 3 (`BAUMENU`, `MIDIPLAY`, `MAPCURS`)**: RTTI `Baumenu` for `TBaumenue` (replaces `BAUFEN`), interleaved handlers/private helper/free procs with direct keyboard forwarding to main form, followed by shared `MIDIPLAY` (MIDI music/playlist controller) and `MAPCURS` (pointer/mode-bar hit testing and screen-to-tile projection).
- **`UBERMENU.PAS`**: RTTI `ubermenu` for `Tumenuform` (old `MENU` collided with VCL `Menu` in `with`-scope), interleaving handlers/free procs with terrain/construction refresh helpers.
- **`DARSTELL`**: native order followed by linked stock `Printers` at offset `33CA`.
- **`ABRECHNE`, `ANIM`, `EREIGN`**: native order; `MAP` declares shared `TActorRuntimeStateView` and `TActorSortEntries` ([data ownership](data-ownership.md#object-slot-view-and-background-rectangles)).
- **`MAP`**: native order; loader keeps nested reader's static link and stock text I/O.
- **`SCHLUSS.PAS`**: RTTI `Schluss`, 60 entry offsets interleaved.
- **`OPTIONEN.PAS`, `GELDMENU.PAS`**: RTTI `Optionen`, `Geldmenu` (replacing `OPTION.PAS`, `GELD.PAS`), interleaved handlers/free procs.

Cross-edition placement constrains unit consolidation. `STATEIO` and `BACKGROU` share German segment 0 but occupy expanded segments 0 and 2. `GFX` and `GAMELOAD` share German segment 6 but occupy expanded segments 6 and 7. `MAPCURS` and `MAPTOOLS` share expanded segment 3 but occupy German segments 3 and 5.

## Edits and address comments

After editing units, rebuild all editions and compare them with the originals (`make compare`). Preserve measured near declarations, `uses` order, packed fields and init calls.

Some native hooks have empty bodies. Check their recorded byte verdicts before treating them as incomplete implementations.

`{ ADDRESS: <module> 0x... }` above a routine binds it to a native identity ([comment syntax](codegen-patterns.md#comments-and-source-syntax); read by [pascal_source.py](../tools/pascal_source.py)). A shared routine has one comment each for MAIN, ENGLISH and ERWEITERT (`japan` has the addresses of ENGLISH). `make metadata` updates them; `tools/gen_rebrew_functions.py --check` (`make check`) enforces agreement with the inventories. Interface declarations and synthetic helpers have no binding.

[layouts.json](../src/forms/layouts.json) owns form sources; DFM files are generated snapshots ([forms](forms.md)).

## Rename or move

Verify callers, target identity, extent, storage ownership and compiler inputs first; update managed bindings via Rebrew APIs, move address comments with routines, and run `make check` (moves earn no verdict). Never assign an original type by offset coincidence; keep descriptive/opaque views until width, lifetime and owner are proven ([data ownership](data-ownership.md)).

Summary of completed evidence-based naming passes (preserving published RTTI names, native widths, padding, declaration order, calling conventions, unresolved explicit names, and exact hashes across all editions):

- **State & sound**: 9 serialization/init routines (`StateFile` params, 3-entry speech paths); `SOUND` owns sabotage/building/disaster events and `WAVEFX` shares the WaveMix sound bank across all editions (`TWaveMixPlayParams` with `Size`, `MixSession`, `Channel`, `Wave`, `NotifyWindow`, `Loops`, split-word imports, `WaveMixFreeWave`/`WaveMixCloseSession` ordinals 10/11, `ApplyNewsVolume(Volume: LongInt)`, and `NewsVolume` at DS:6338 shared with options news slider/VMT/serialization view).
- **Loaders, START & OPTIONEN**: map-loader list/scan/close helpers; `START` bitmap release, background/slider/color-toggle/caption views (partial overlays); control dispatch slots (`OPTIONEN` `Slot5` = `UIBASE.RestoreBackground` stays a 0-arg placeholder).
- **Rendering, economy & accounting**: clipping/redraw (`LoadRenderTablesFromFile` reads `darstell.dat`, `RedrawMapBetweenPoints` inclusive rect), `ArmTimedEvent`, weighted scores/ratios/interpolation/outcomes/rollover (explicit kind numbers where domain roles like advertising/insurance/guest kinds remain unresolved; offset-driven tests resolve via managed identities).
- **Terrain, animation, construction & events**: recursive height/region/slope/polygon/river routines (cost helpers accumulate/return cost; caller debits; river-source keeps stopping conditions; map init keeps flag-gated clear path); animation slot/projection/sort/render/lifecycle (numeric kind families kept); building candidate/footprint/seed/auction/loan/task routines (`LoadActorBuildingRules` reads `Compbau.dat`; nested helpers keep captured frames/addresses); `HasSabotageKindAtPosition` (kind ID) and `TriggerPhaseScheduledNodeEvents` (frame phase).
- **Map, finance & statistics data**: 47 MAP data names confirmed at existing DS offsets (`ViewportOriginXSigned`/`YSigned`, 32-bit `MidiVolumePercent`, packed-tile `DragPreviewEnd`); private finance views (balances, loan charges/factors, class-zero totals, disabled flags; initial-finance difficulty branches/views); statistics matrices/indices/remainder/counters, sine-wave divisors (no assumed day period), and explicit `First`/`Second`/`F354`/`F356`.
- **File menu & common text**: cache helpers plus `DeleteSelectedMapFile` of the 1997 games (144-char directory limit; no storage/retention in the 1996 game; [shared builds](game-binaries.md#exact-shared-language-builds)); drawing helpers (`RestoreFileMenuRegionBackground`, `RestoreFileMenuButton`, `DrawPressedFileMenuButton`, `DrawFileMenuButtonCaption`, `DrawPressedFileMenuButtonCaption`, `DrawFileMenuCaptions`; initial pass also draws title, no allocations); `MAP.TCommonMenuCaptions` (24 German, 25 English) with `LoadCommonTextResources`/`InitializeCommonTextResources`/`ReleaseCommonTextResources` keeping all four buffers paired ([game binaries](game-binaries.md)).
- **High scores & MIDI**: high-score sort/record/IO/caption/display/release routines and entry fields (label, date, rating, net worth; English keeps 4 heap owners, 13 controls, 2-file conversion; [high-score reconstruction](game-binaries.md#english-high-score-reconstruction)); MIDI helpers (`UpdateMidiPlayback`, `ResetMidiPlaylist` enabling 7 tracks, `CloseMidiPlayer` keeping playback flag) and local playlist/position/directory/stereo-volume views.
