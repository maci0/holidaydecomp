# Changelog

## 0.29.0

- All 1267 routines build from C, up from 1260 in 0.26.0. Both retail executables remain byte-identical.
- The C sources use ordinary loops, `switch`, table subscripts, operators, return values and local variables. The converter in `tools/cbuild` adds what the match needs.
- The game and the launcher are the same as in 0.28.0.

## 0.28.0

- LAN and internet games are no longer turn-based: both players build at the same time. **Pass turn** is gone.
- The host can add up to six computer rivals.
- Each player sees the other's pointer with the name beside it.
- Players' names from the launcher appear in the game. The host can also change the name on the setup screen.
- The guest hears the sounds of the island, such as building sites and the harbor. Before, each sound played at most once.
- Music goes on after the first track, also for the guest. A track that does not open no longer turns the music off.
- Under Wine, the game is one window in the taskbar and in Alt+Tab. Before, every panel had its own.
- The map is no longer cleared before it is redrawn, which could show as flicker while scrolling.
- The **Multiplayer** page has a list to choose the game, for example one with the free assets.
- The LAN protocol changed: both players need this release. Saved LAN games still load.
- **Copy the invite code** works in the Flatpak and with Wine 10.17 to 11.13, such as the stable Wine 11.0. Before, the launcher said "Copied", but other programs could not paste the code.

## 0.27.0

- One 32-bit program has every addition: `HOLIDAY32HD.EXE` now also plays LAN games, and the launcher switches everything. The launcher removes the separate `HOLIDAY32MP.EXE`. LAN games stay compatible with 0.25.0 and 0.26.0.
- 32-bit Classic is the original game compiled for Win32 and nothing else: `HOLIDAY32.EXE` is the German edition, `HOLIDAY32E.EXE` the English one. Each takes no options and needs the original CD of its language. The launcher now includes both and installs the one that fits.
- 32-bit HD with the indexed (`free`) graphics no longer redraws parts of the map in black and white.
- `make win32` builds all three programs and runs the LAN checks; `make multiplayer` is gone.
- Play over the internet: the host sends the other player an invite code from the launcher. No account and no open port are needed. The launcher downloads [tailcat](https://github.com/tailscale/tailcat), which makes the encrypted connection, and runs its Linux program under Wine.
- The launcher's **LAN game** page is now called **Multiplayer**. It finds open games on every network this computer is attached to, also behind a firewall on the guest's side. Before, it only listened for announcements, which such a firewall drops, and the list stayed empty.
- The **Allow Guest** window stays in front of the game. Before, a click on the game or the end of a firewall question hid it on Windows, and the guest waited in vain.
- The launcher opens its network port on the **Multiplayer** page, not when it starts. Windows no longer asks single players about the firewall.
- The host's lobby shows only the addresses other players are likely to reach, not those of Docker or virtual machines.

## 0.26.0

- The launcher updates installed games by the build time inside the programs. Before, a game file with a later date kept its old version, and the lobby's advice to start the new release once did not help.
- The launcher refuses a CD image that is cut off. Before, the installation stopped halfway with "Stream read error". **Download** replaces a damaged image of the free assets.
- A game that lacks files is no longer shown as ready to play. The **Play** page names a missing file, and the first start opens with a complete game if there is one.
- On the **Install** page, a half-copied game no longer keeps the launcher from using the CD in the drive.
- Hints and errors on the **Install** page stay when the search for sources ends. The image dialog also lists `.ccd` and `.mds` files.
- The LAN games are compatible with 0.25.0.
- Build 1260 routines in 36 units from C, up from 982. Both retail executables remain byte-identical.

## 0.25.0

- Play LAN games with the German CD, the English CD, the free assets or a mix, different on each side. The guest uses the host's prices and rules. The LAN protocol changed, so earlier releases cannot join.
- From this release on, different releases can play together while the LAN protocol stays the same: the lobby compares the protocol, not the program file.
- The launcher shows which data and languages each game has: German CD, English CD, both CDs, free assets, a mix, or incomplete. Games without `setup.dat`, or with files left on the CD, no longer count as incomplete.
- Every missing source on the **Install** page has a button for its archive.org page or the download, whatever is already installed.
- A game without the launcher's language starts in the one it has.
- The launcher finds installed games in subfolders and images in `Downloads`, takes sources from installed games, chooses a new target folder by itself and answers clicks while it searches.
- Everything in the launcher is translated, including errors. A lost download continues where it stopped.
- The German LAN game has German window titles. **Save LAN game** no longer covers the title, and long texts are no longer cut off.
- Play music in the Flatpak, which now includes the FluidSynth synthesizer and a soundfont.
- News videos fill the scaled TV panel in the HD editions.
- The Win16 free-data build draws terrain behind buildings that cover parts of adjacent tiles.
- Both retail executables remain byte-identical.

## 0.24.0

- Build 982 routines in 35 units from C, up from 768. Both retail executables remain byte-identical.
- Fix the C build in a fresh clone, where the German EXE did not match.
- The Pascal to C converter handles strings, files, LongInt `mod` and more record, table and `case` forms, and compiles up to eight units at once.
- Fix the Flatpak build, which could bundle an older local build. The game programs and the launcher are the same as in 0.23.0, so both releases can play together on a LAN.

## 0.23.0

- Add a launcher for Windows and Wine that installs the 32-bit HD game from a German or English CD, its ISO image or free assets it downloads, and mixes original and free assets by type.
- Add a LAN lobby with chat to the launcher.
- Add a Flatpak with Wine for Linux.
- Add an illustrated guide to [installing and playing](docs/play.md), alone or on a LAN.
- Keep open dialogs above the title picture in the 32-bit builds when it is clicked.
- Both retail executables remain byte-identical.

## 0.22.0

- Fix Win32 access violations and division-by-zero dialogs caused by the retail data and stack layout.
- Add the Pascal to C conversion tooling and update Rebrew to 6.148.2.
- Make the committed Pascal the source: remove the template generator and its tools; native bindings come from the source address comments.
- Condense Markdown and comments; add `tools/token_check.py` to catch dropped addresses, numbers, spans and links.
- Run the Python suite in parallel under pytest-xdist and add `make coverage` (slipcover).
- Update uv to 0.13.15, ruff to 0.17.7 and the setup-uv action to v10.4.2.

## 0.21.0

- Name actor motion and rendering fields and share terrain slope table types.
- Update Rebrew to 6.109.0 and keep both executable builds byte-identical.

## 0.20.0

- Clarify actor state, spawn origins, graphics names and historical evidence while preserving both executable builds.
- Update Rebrew and improve native test fixtures, status fingerprints and binary verification.

## 0.19.0

- Share typed music options and facing rotation tables. Both editions remain byte-identical.
- Reuse canonical word options in startup, state IO and finance. Remove duplicate save aliases.

## 0.18.0

- Share one canonical form model and named Pascal state views while preserving byte-identical German and English executables.
- Add CD asset extraction and a directory installer for the German game.
- Simplify source generation and use the released Rebrew 6.105.0 pin.

## 0.17.0

- Reproduce both German and English executables from one conditional Pascal source tree without original executables as build inputs.
- Name controls, packed views, procedure arguments and local state while retaining exact executable bytes.
- Show complete-file equality for both editions and document naming measurements and Delphi IDE setup.

## 0.16.0

- Name recovered game procedures and remove obsolete source scaffolds.
- Build the German executable from tracked source and show reconstruction metrics in the README.

- Restore the native Uemap2 identifier, overview procedure order and idle horizontal-scroll timer case.

- Restore native Auktion and Sabotage unit layout, direct balance arguments, news short-string copies and media getter order.

- Restore the native Schirm and Ende unit boundaries, main-window callback stack arguments, orientation byte forwarding and stock overview-form Show call.

- Restore the Infoboxu, Kompass and Laden unit boundaries, move their bindings and callers, and replace the compass collapse callback's empty refresh proxy with the stock control method.

- Restore native start-window slider and toggle calls, timer setters and form hiding; remove seven linked stand-ins and interleave handlers in native order.

- Restore Optionen and Geldmenu unit names, filenames and native handler order; update callers and bindings, and read finance bounds with the native numeric helper instead of consuming a line after each value.

- Restore the native Schluss unit spelling and interleave ending-window handlers with free procedures, recovering every procedure offset and all non-call bytes in its segment.

- Restore native map procedure order and Maperste.dat loading with stock text I/O; replace four empty runtime proxies and name the grid reader, loader, initialization and release routines.

- Restore the construction state machines, diagnostic strings, rule indexing and tile-set backing; name the actor building/task transitions and verify the complete segment outside resolved calls.

- Restore native accounting, animation and event order; clear object kinds without erasing layer values, correct the background restore count, and replace two empty drawing proxies with stock BitBlt calls.

- Restore native rendering procedure order and the complete rendering segment with its relocation table; name the mode-button renderers and view-corner height query, and correct the stock printer parser's library attribution.

- Restore the native Baumenu unit identity and procedure order, remove the main-window key dispatcher adapter, and verify direct keyboard forwarding from all four caller windows.

## 0.15.0 (2026-12-02)

- Restore native form unit identities, procedure order, control layout, window-state I/O and terrain refresh calls; name the recovered helpers and verify their call providers.

- Reproduce stock executable packaging and expand native payload, relocation and call-target regressions. The current build remains short of whole-file byte identity.

- Restore the bitmap text renderer's native alignment branch layout and verify its complete body and font bindings.

- Restore the overview menu's stock canvas getters and BitBlt imports, remove empty stand-ins and name its horizontal-scroll starter.

- Restore native overview refresh packets and stock control refresh calls; name the eight area refresh entrypoints.

- Use the released Rebrew 6.101.0 pin.

- Restore the native construction-preview case layout and name its actor coordinate and sprite-index views.

- Restore native pointer forwarding for info-box and scrollbar actions and the high-score close sequence; name all three actions and remove seven excess code bytes.

- Use the released Rebrew 6.100.0 pin.

- Restore typed file-reference forwarding for region persistence, remove eight excess code bytes, and name the region, child and placement serialization routines and record views.

- Restore native info-group header and footer code, name their group renderer and statistics-category lookup, and reuse the canonical info-state view.

- Restore native timed-event redraw argument setup, remove four excess code bytes, name the scheduler and rendering chain, and describe its existing event table and tick counter through typed views.

- Restore direct region-statistics merging through the canonical record type, remove its function-pointer adapter and four excess code bytes, and name the merge, statistics helpers and cell-membership update.

- Restore the native tile-kind reference and typed rotation tables, remove six excess code bytes, name both rotation routines, and verify all five incoming call packets.

- Restore direct construction-line placement, remove its local function-pointer adapter and ten excess code bytes, and name the placement routines and active-selection caller.

## 0.14.0 (2026-12-02)

- Restore packed terrain-edge coordinates and shared failure paths, name the leveling routine and queued-build caller, and preserve native height-query call order.

- Restore typed ending-screen buttons and labels, remove both constructor adapters, name the callbacks and initializer, and verify the complete native setup body.

- Restore all remaining start-window constructors and named callbacks, remove the final three constructor proxies, and verify the complete 4987-byte initializer with its operand bindings.

- Restore typed construction of the three start-mode and six scenario toggles, name their callbacks and tables, and remove the empty extended-toggle proxy.

- Construct all eight start-window color toggles through native owning types, name their callbacks and color-order helper, and remove the empty toggle constructor proxy.

- Restore start-window geometry, signed centering, captions and default selections; construct all 24 labels through native types and remove four empty proxies.

- Construct the main-window controls through native owning types, name their callbacks and initializer, and remove two adapters and 18 excess code bytes.

## 0.13.0 (2026-12-02)

- Restore the native actor terrain predicate and random state-update calls, name both routines, and remove two zero-returning proxies.

- Restore native clear-tile predicates and perimeter-search control flow, name the query helpers and search bounds, and remove the promoted region comparison.

- Restore typed build-coordinate updates and direct item-payment calls, remove five obsolete procedure-variable slots, and eliminate 65 excess code bytes.

- Restore the packed actor-spawn position across all 82 callers, correct the event countdown view, and remove 80 excess event code bytes.

- Restore four native zero-offset stores in negative-axis actor movement, name both offset routines, and remove 52 excess code bytes.

- Restore direct ending-text financial calls and the native stack frame, remove two function-pointer slots, and name the text loader and line-skip helper.

- Restore typed overview activation and native control providers, remove two empty proxies, and eliminate 23 excess bytes from the activation body.

- Restore native compass cleanup through the existing form and bitmap owners, remove two empty proxies and the redundant resource record, and name the release routine.

## 0.12.0 (2026-12-02)

- Restore native window-state I/O checking and name the four main and overview serialization routines, removing 345 excess code bytes.

- Restore native start-mode bitmap operations and start-window receiver handling, remove 364 excess code bytes, and name the scenario toggle and display routines.

- Restore signed construction-preview coordinates and the native short-circuit cost gate, removing 460 excess code bytes; verify the complete preview routine and its case table.

- Name the finance account operations and graph coordinates, consolidate their window view, and remove 28 unreferenced helper bodies while preserving the rebuilt executable exactly.

- Restore the bounded finance history sum through the native minimum provider and shared history records, remove its empty proxy, and eliminate thirteen excess code bytes.

- Restore finance item hit testing and account-total refresh through native providers, remove three empty proxies, and preserve the native typed receiver without redundant pointer reloads.

- Restore finance graph drawing and account-summary queries through native providers, remove nine empty proxies, and name the graph point and line renderers.

## 0.11.0 (2026-12-02)

- Restore native finance cleanup and state I/O, remove thirty empty proxies, and share the named window-state view across callers.

- Bind finance text and background drawing to the native shared renderer and GDI blitter, remove seven empty proxies, and name the image-selection pipeline.

- Restore typed finance caption refresh and replace the empty redraw proxy with the native VCL image refresh method.

- Restore native menu mouse dispatch through named controls and drag points, removing three function-pointer bridges and 169 excess code bytes.

- Restore native menu keyboard dispatch through named controls, removing 83 excess code bytes and the adapted keyboard comparison.

- Restore direct native menu construction and named callbacks, remove the final constructor adapters, and align initialized data with the native extent.

- Construct file-dialog controls through native Pascal types and shared tables, remove eight excess initialized bytes, and bind calendar advancement to its native month-length table.

## 0.10.0 (2026-12-02)

- Place calendar, credit and progress tables at native data offsets, removing 72 excess initialized bytes.

- Use named options lifecycle methods, bind native height collapse, and restore bounded caption string assignment.

- Restore options mouse and keyboard dispatch through named controls, native cursor handling and bounded window dragging.

- Restore native options window bounds and centering through VCL properties, removing four empty setter proxies.

## 0.9.0 (2026-12-01)

- Restore 14 typed settings toggles and named callbacks, completing direct construction of all 45 options controls.

- Restore 15 typed music toggles, correct track-state offsets, and bind the native media eject sequence.

- Restore four options sliders with typed value fields, virtual sound callbacks and named MIDI/wave setters.

- Construct eight options labels and four named buttons through native Pascal constructors, restoring 34 empty captions.

- Bind native options table arguments to their owners and complete direct Pascal construction of all ten score controls.

- Use named Pascal score-control types and compiler-owned tables, removing four excess initialized bytes.

- Restore the native score-category redraw receiver packet and name the category actions and row renderer.

## 0.8.0 (2026-12-01)

- Restore native compass direction bodies and toggle deselection through typed receiver scopes.

- Replace the remaining loader assembly with Pascal and restore native list-scroll dispatch and receiver contracts.

- Replace compass constructor assembly with inherited Pascal construction and compiler-owned native tables.

- Use direct Pascal construction and compiler-owned native finance tables, removing 72 excess initialized bytes.

- Replace three finance label bindings with direct Pascal constructors and a compiler-owned table at its native data position.

## 0.7.0 (2026-12-01)

- Replace loader mouse dispatch assembly with Pascal while preserving the Shift packet, probe order and compiled bytes.
- Replace compass redraw and mouse dispatch assembly with byte-preserving Pascal and name the expansion and mode-refresh routines.
- Bind compass collapse to the native VCL height setter instead of an empty local proxy.
- Replace compass and map-loader enable assembly with native-equivalent Pascal virtual calls and name their initializers.
- Replace info-box assembly with a typed Pascal reference while preserving the rebuilt image bytes.

## 0.6.0 (2026-12-01)

- Restore Pascal frame links, shared native control tables and typed credit/finance initialization.
- Name recovered procedures, controls, types and data from native evidence.
- Validate 428 passing tests with one integration skip; whole-file byte equality and live gameplay remain unverified.

- Use Rebrew for procedure-region scoring, Win16 resource output, and native far-call fixups. Refresh the pinned tool and project workflow.

## 0.5.0 (2026-12-01)

- Restore compass and loader tables in shared native storage and preserve native caption arguments.
- Correct the end-screen receiver view and expand complete-body checks.
- Validate 433 tests with one existing integration skip; whole-file byte equality remains false.

## 0.4.0 (2026-12-01)

- Consolidate native callback recovery, shared VMT storage and corrected end-screen pointer views on main.
- Preserve pinned tooling and asset-free forms; validate 433 tests with one existing integration skip.

## 0.3.0 (2026-11-30)

- Update Rebrew to 6.94.0 and uv to 0.13.10; adapt analysis tools to the released APIs.
- Merge initialized-data ownership, native linker-order findings and native call/reachability work.
- Consolidate independent Pascal verification and runtime findings into the canonical reconstruction.
- Check complete routine bodies and resolve data operands through a fresh linker map of the exact tested image.
- Stop executing synthetic `CallersInit` fragments at unit initialization and the `ReachMore` call at program startup.
- Recover additional procedure bodies as non-empty candidates; current counts are in [STATUS.md](STATUS.md).

## 0.2.0 (2026-11-05)

- Add a linked technical knowledge base and a local Obsidian vault setup.
- Track asset-free form models, DFM snapshots and callback address indexes; compile resources from those sources.
- Add Delphi 1-compatible native address comments to bound Pascal implementations.
- Make zero-based analysis indices and one-based NE segment numbers explicit.

## 0.1.2 (2026-11-05)

- Restore the reconstructed Pascal units and Delphi project to Git.
- Preserve reconstructed source during cleanup.
- Add managed Rebrew function/data stores, NE segment metadata and the standard Delphi project instructions.
- Add a decompilation tracker separating candidates, empty stubs, unbound procedures and measured byte overlap.
- Remove publication-specific documentation and checks.

## 0.1.1 (2026-11-05)

- Fix handling of annotated release tags in repository checks.

## 0.1.0 (2026-11-05)

- Initial analysis tooling, Pascal generator and original project logo.
