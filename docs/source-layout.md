# Source layout and naming

Tracked units, form classes and support code are reconstructions; original filenames remain unproven. See [unit map](units.md) and [native addresses](native-format.md#native-addresses).

## Pascal sources

Committed `src/main/*.PAS` and `src/main/HOLIDAY.DPR` are the authoritative compiler inputs (builds never read original EXEs). Private type names reflect consuming subsystems or observed layouts while preserving published RTTI names, bounds, signedness and storage views; clearer names prove neither storage ownership nor unknown field semantics.

## Ownership evidence

- Form class names, published callbacks and unit-name fields come from RTTI/form streams ([unit-name differences](findings.md#native-form-unit-names-2026-12-01)).
- Segment membership and relocations constrain grouping; filenames and private record/field names are reconstruction choices. Neither readable names nor matching bytes prove original ownership.

Unit grouping and native order (implementation dependencies place each native successor first, reproducing segments 0–24 while preserving interface dependencies, runtime roots and shared BSS checked by native-recovery tests; a placement constraint, not proof of original unit boundaries; `REACH`, `POOLS`, `TABLES` and zero-storage `DATAVAL` stay unlinked; local generated data includes supply initialized game backing):

- **Seg 0 (`STATEIO`, `BACKGROU`, `DUMMY`)**: `STATEIO` (reconstruction name) holds the 6 early routines `0243..1FCD`; RTTI retains `Backgrou` (background form + preceding routines) and `Dummy` (dummy form, show/hide helpers, grid queries). Grouping reproduces placement without proving ownership.
- **`MONITOR.PAS`**: RTTI `Monitor` (`TFernseher`); 8 callbacks precede remaining file routines, restoring all 57 segment-9 entries.
- **`GFX.PAS`, `CREDIT.PAS`**: `GFX` holds calendar/drawing/resource helpers; `CREDIT` (RTTI `Credit`) owns credit form/callbacks after helpers, keeping `Dummy`/`WinProcs` in seg 0 without extra runtime calls ([Credit finding](findings.md#2026-12-02-credit-unit-layout-and-native-memory-release)).
- **Seg 8 (`DATMENU`, `HIGHSCOR`, `WASNUN`, `PAUSE`, `HELP`)**: RTTI spellings `Datmenu`, `highscor`, `Wasnun`, `Pause`, `Help` in native order; shared form views live in type-only `DATVIEWS` with `DATMENU` compatibility aliases ([seg-8 finding](findings.md#five-native-form-units-in-segment-eight-2026-12-02)).
- **Seg 7 (`INFOBOXU`, `KOMPASS`, `LADEN`)**: RTTI `Infoboxu`, `Kompass`, `Laden` in native order; shared record views live in `INFOBOXU`, compass/loader callback objects in their own units ([seg-7 finding](findings.md#native-infobox-compass-and-loader-units-2026-12-02)).
- **Seg 4 (`SCHIRM`, `ENDE`)**: RTTI `Schirm`, `Ende` in native order; shared non-owning views in `SCHIRM` ([main-window finding](findings.md#native-main-and-exit-window-layout-2026-12-02)).
- **Seg 5 (`AUKTION`, `SABOTAGE`)**: RTTI `Auktion`, `Sabotage` in native order; shared views in `AUKTION` ([auction/news finding](findings.md#native-auction-sabotage-and-news-call-bindings-2026-12-02)).
- **`UEMAP2.PAS`**: RTTI `Uemap2` (replaces `UEBERMAP.PAS`), interleaved handlers/free procs ([overview finding](findings.md#native-overview-unit-order-and-idle-timer-case-2026-12-02)).
- **`UIBASE`, `START`**: `UIBASE` (curated role name) owns bitmap-control objects restoring control payloads/relocs ([control finding](findings.md#native-control-layout-and-start-sdk-calls-2026-12-02)). `START` (RTTI `Start`) shares text/constructor/mode records across editions via field-level `ENGLISH` guards (identical field order/widths/bounds), reads opponent counts via `ActorCountBytes` and named indices, and interleaves handlers/free procs calling `UIBASE` controls and stock setters ([start-window finding](findings.md#native-start-window-controls-and-stock-setters-2026-12-02)).
- **`DATEN`, `UBERMENU.PAS`**: RTTI `ubermenu` for `Tumenuform` (old `MENU` collided with VCL `Menu` in `with`-scope); `DATEN` emits `WriteWindowStates`/`RestoreWindowStates` in native order ([window-state finding](findings.md#native-data-unit-order-and-window-state-recovery-2026-12-02)), and `UBERMENU` interleaves handlers/free procs with terrain/construction refresh helpers ([upper-menu finding](findings.md#native-upper-menu-order-and-terrain-refresh-2026-12-02)).
- **`BAUMENU.PAS`**: RTTI `Baumenu` for `TBaumenue` (replaces `BAUFEN`), interleaved handlers/private helper/free procs with direct keyboard forwarding to main form ([building-menu finding](findings.md#native-building-menu-unit-and-direct-keyboard-forwarding-2026-12-02)).
- **`DARSTELL`**: native order followed by linked stock `Printers` at offset `33CA` ([rendering finding](findings.md#native-rendering-order-and-stock-printer-ownership-2026-12-02)).
- **`ABRECHNE`, `ANIM`, `EREIGN`**: native order ([object-slot finding](findings.md#native-logic-order-object-slot-kinds-and-background-restoration-2026-12-02)); `MAP` declares shared `TObjectSlotView` ([data ownership](data-ownership.md#object-slot-view-and-background-rectangles)). `ANIM` and `MAP` duplicate visible-actor sort table views because moving `MAP` into `ANIM`'s interface `uses` altered both edition hashes (cause unverified).
- **`MAP`**: native order; loader keeps nested reader's static link and stock text I/O ([map finding](findings.md#native-map-order-and-map-data-loading-2026-12-02)).
- **`SCHLUSS.PAS`**: RTTI `Schluss`, 60 entry offsets interleaved ([ending finding](findings.md#native-ending-window-order-and-unit-identity-2026-12-02)).
- **`OPTIONEN.PAS`, `GELDMENU.PAS`**: RTTI `Optionen`, `Geldmenu` (replacing `OPTION.PAS`, `GELD.PAS`), interleaved handlers/free procs ([options/finance finding](findings.md#native-options-and-finance-identities-and-order-2026-12-02)).

## Edits and address comments

After editing units, rebuild both editions (`./build.sh main`, `./build.sh english`) and compare `dist/HOLIDAY.EXE` and `dist/HOLIDAYE.EXE` with originals. Preserve measured near declarations, `uses` order, packed fields and init calls.

`{ ADDRESS: <module> 0x... }` above a routine binds it to a native identity ([comment syntax](codegen-patterns.md#comments-and-source-syntax); read by [pascal_source.py](../tools/pascal_source.py)). `make metadata` updates MAIN bindings and tracks renames of bound ENGLISH routines; `tools/gen_rebrew_functions.py --check` (`make check`) enforces agreement. Interface declarations and synthetic helpers have no binding.

[layouts.json](../src/forms/layouts.json) owns form sources; DFM files are generated snapshots ([forms](forms.md)).

## Rename or move

Verify callers, target identity, extent, storage ownership and compiler inputs first; update managed bindings via Rebrew APIs, move address comments with routines, and run `make check` (moves earn no verdict). Never assign an original type by offset coincidence; keep descriptive/opaque views until width, lifetime and owner are proven ([data ownership](data-ownership.md)).

Summary of completed evidence-based naming passes (preserving published RTTI names, native widths, padding, declaration order, calling conventions, unresolved explicit names, and exact hashes across both editions):

- **State & sound**: 9 serialization/init routines (`StateFile` params, 3-entry speech paths); `SOUND` uses `TWaveMixPlayParams` (`Size`, `MixSession`, `Channel`, `Wave`, `NotifyWindow`, `Loops`), split-word imports, `WaveMixFreeWave`/`WaveMixCloseSession` (ordinals 10/11), audio routines (`ApplyNewsVolume` retains unused legacy params), and `NewsVolume` (DS:6338, shared with options news slider/VMT/serialization view).
- **Loaders, START & OPTIONEN**: map-loader list/scan/close helpers; `START` bitmap release, background/slider/color-toggle/caption views (partial overlays); control dispatch slots (`OPTIONEN` `Slot5` = `UIBASE.RestoreBackground` stays a 0-arg placeholder).
- **Rendering, economy & accounting**: clipping/redraw (`LoadRenderTablesFromFile` reads `darstell.dat`, `RedrawMapBetweenPoints` inclusive rect), `ArmTimedEvent`, weighted scores/ratios/interpolation/outcomes/rollover (explicit kind numbers where domain roles like advertising/insurance/guest kinds remain unresolved; offset-driven tests resolve via managed identities).
- **Terrain, animation, construction & events**: recursive height/region/slope/polygon/river routines (cost helpers accumulate/return cost; caller debits; river-source keeps stopping conditions; map init keeps flag-gated clear path); animation slot/projection/sort/render/lifecycle (numeric kind families kept); building candidate/footprint/seed/auction/loan/task routines (`LoadActorBuildingRules` reads `Compbau.dat`; nested helpers keep captured frames/addresses); `HasSabotageKindAtPosition` (kind ID) and `TriggerPhaseScheduledNodeEvents` (frame phase).
- **Map, finance & statistics data**: 47 MAP data names confirmed at existing DS offsets (`ViewportOriginXSigned`/`YSigned`, 32-bit `MidiVolumePercent`, packed-tile `DragPreviewEnd`); private finance views (balances, loan charges/factors, class-zero totals, disabled flags; initial-finance difficulty branches/views); statistics matrices/indices/remainder/counters, sine-wave divisors (no assumed day period), and explicit `First`/`Second`/`F354`/`F356`.
- **File menu & common text**: cache helpers plus English-only `DeleteSelectedMapFile` (144-char directory limit; no German storage/retention; [shared builds](game-binaries.md#exact-shared-language-builds)); drawing helpers (`RestoreFileMenuRegionBackground`, `RestoreFileMenuButton`, `DrawPressedFileMenuButton`, `DrawFileMenuButtonCaption`, `DrawPressedFileMenuButtonCaption`, `DrawFileMenuCaptions`; initial pass also draws title, no allocations); `DATEN.TCommonMenuCaptions` (24 German, 25 English) with `LoadCommonTextResources`/`InitializeCommonTextResources`/`ReleaseCommonTextResources` keeping all four buffers paired ([game binaries](game-binaries.md)).
- **High scores & MIDI**: high-score sort/record/IO/caption/display/release routines and entry fields (label, date, rating, net worth; English keeps 4 heap owners, 13 controls, 2-file conversion; [high-score reconstruction](game-binaries.md#english-high-score-reconstruction)); MIDI helpers (`UpdateMidiPlayback`, `ResetMidiPlaylist` enabling 7 tracks, `CloseMidiPlayer` keeping playback flag) and local playlist/position/directory/stereo-volume views.
