# Changelog

## 0.38.0

- LAN: added periodic confirmed world-state FNV-1a hashing (`TWorldHash`, `TLanCoder.WorldHash`) with desync logging/HUD indicators, rate-limited host auto-resync (`HILAN011`), live TAS desync coverage, and deterministic simulation testing (`src/probes/lan/LANDTS.DPR`, `make lan-dts`).
- Source: replaced remaining raw byte-array storage aliases, VCL form overlays, and hex constant chunks across `src/main/` with direct typed globals and typed constants while keeping all four retail builds byte-identical.
- Launcher and atlas: refined launcher boarding-pass styling and added surprise discoveries to the state machine atlas homepage.

## 0.37.0

- The German *Erweiterte Version* of October 1997 and the English game on the Japanese disc now also rebuild byte for byte from the same Pascal source (`./build.sh erweitert`, `./build.sh japan`). With the German game of 1996 and the English one of 1997 these are all four known retail executables.
- The launcher installs from the expanded German CD, too, and asks which edition to install when it finds several CDs: German (1996), German expanded (1997), English (1997) or both languages. `install.sh` and `INSTALL.EXE` have `--edition` and `/edition` for it.
- New `HOLIDAY32X.EXE`, the German expanded game for Win32. Plus shows all twelve scenarios in German with the files of that CD.
- Source: `EXPANDED` now selects the code of 1997; `ENGLISH` and `ERWEITERT` only what is special in one edition.
- LAN: hardened range codec bounds, encoder buffer growth, pre-render actor validation, late-game reconnects past 10,000 palm growth rounds, calendar synchronization, actor prediction constants, cursor cadence, and `LANREAD.EXE` limits (`HILAN010`).
- Added decompilati.onl progress report generation workflow and README progress badges.

## 0.36.0

- Plus: no window ends up behind the game any more. Questions, file dialogs and the list of keys disappeared behind it after one click on the map while the game waited for them. Finances, the island overview and the other windows now also open in front under other window managers than KDE's, such as Openbox.
- Plus: opening the building menu no longer leaves the map black, or with black columns on the guest's screen of a LAN game.
- A running LAN game sends 81 to 88% fewer bytes of its own, 41 to 48% fewer with TCP/IP headers, and spends about 75% less time on each game tick, on both computers (measured against commit `08f2a22f`).
- The LAN protocol changed: both players need this release. Saved LAN games still load.
- The status graphs count only the game's own functions and show library code separately. All 1,268 German and 1,290 English ones now have their address, size and a byte-exact verdict; before, the English list was an unreviewed scan.
- The Windows launcher and the Flatpak are attached to the release again. 0.35.0 had no downloads.

## 0.35.0

- Fixed Holiday Island Plus achievement bugs: bounded map-grid scans and terrain hashing to `0..250`, cleared achievement state and `GameCalendar` before `FreeMem` on quit/return to menu, hardened `ACHIEVEMENTS.INI` loads/saves with unique temp files and retries, respected `/noachievements` at startup, wired direct hooks for rush orders, player palm planting, and all 9 sabotage types (including road sabotage), isolated Co-op LAN guest actions from solo unlocks, reset polling baselines on save load, and synced the achievement viewer with modal dialogs.
- Fixed LAN multiplayer bugs: allowed company rating `0` in Finance History graph 5 without rejecting world snapshots, fixed `TLanCoder.Digits` wraparound for `-2147483648`, preserved `LanNames` when resuming `.lan` saves, and paused guest actions while the host's Save LAN dialog is open.
- Cleaned up `src/main/` Pascal aliases, redundant local types, and named wealth-milestone event indices while keeping both 16-bit retail binaries byte-identical, resolved all Rebrew metadata `E001`/`W016`/`W038` diagnostics, and answered all remaining State Machine Atlas open questions.
- Updated `pas2bcc` to `0.8.0`.

## 0.34.0

- Added 50 local achievements to `HOLIDAYPLUS.EXE`, reorganized Win32 and Plus units under `src/win32/` and `src/plus/`, consolidated edition defines to `WIN32` and `PLUS`, and removed the separate `FREE_DATA` build and Python launcher.
- Sped up launcher clicks and rendering (cached own DC, x86 `BlitRows`, deferred page capture), added automatic reuse of existing data folders with a Play existing option, enabled free assets for 32-bit Classic, and fixed install, download, clipboard, focus, and lobby edge cases.
- Extracted the C build pipeline into `pas2bcc` (0.7.0) with `pas2bcc.toml` and `Makefile` targets (`c-check`, `c-build`, `c-callees`, `c-convert`).
- Consolidated shared Pascal types, constants, and `absolute` aliases across game units, synced State Machine Atlas citations, and dropped obsolete reversing docs, receipts, experiments, and scripts while keeping both 16-bit retail binaries byte-identical.

## 0.33.0

- Removed the 16-bit HD game (`HOLIDAYHD.EXE`, `make hd`) from the launcher and builds. The 16-bit retail and free-data builds remain.
- Renamed the 32-bit HD game to **Plus** (`HOLIDAY32HD.EXE` is now `HOLIDAYPLUS.EXE`). The launcher replaces the old program in installed games; saves and `HOLHD.INI` stay.
- Redesigned the Windows and Python launchers, README header, status graphics, logo, app icon, and Flatpak metadata under one shared travel-line design language with the State Machine Atlas and Free Data browser.
- Sped up the Windows launcher's startup, rendering, page switching, and media probing (single-pass software drawing, background I/O threads, deduplicated probes, and no extra redraws).
- Recovered native Delphi form, control, and calendar methods across all 23 forms and `UIBASE`, consolidated actor, region, statistics, and render table types, replaced remaining `goto` statements and numeric constants, updated state machine atlas citations, and defaulted Win32/Plus/launcher builds to Docker image `rebrew/borland:5.6-win32` while keeping both 16-bit retail binaries byte-identical.

## 0.32.0

- The state machine atlas has a new design for the home page, graph and machines, including on phones.
- Mission replays give the session a screen size so `tools/mission/replay.py` no longer stops with an `AttributeError`.
- The C sources write string constants with `CODE_TEXT(...)` and use `int16_t` and `HDC` for 16-bit globals and device contexts so all three editions still match under a 32-bit compiler.

## 0.31.0

- The guest of a LAN or internet game no longer waits for the host after a click: its game builds at once. On a slow line (50 to 90 ms each way) a click shows after 10 ms instead of 169.
- What one player builds shows on the other's screen 3 to 4 ms after the line has carried it. Before, the host's took 79 ms and the guest's 14.
- Visitors, cars, the date and income keep the same time on both screens. Before, the guest's were one to two seconds behind. Its game now works out each step itself, and the host sends only what comes out otherwise.
- A running LAN game sends 81% fewer bytes in 84% fewer packets: 1.9 KB instead of 10 KB in 32 seconds of a busy island, with headers.
- **Load LAN game** opens where LAN games were saved, with the newest filled in. All installed games now share this folder. Before, each saved in its own, so a game started with other data showed an empty one. Saves of installed games are copied there.
- New co-op mode for LAN and internet games: with **One company** on the setup screen, both players share buildings, land, money, loans and accounts, against up to seven computer rivals. **Two companies** stays the default.
- No window of one player stops a LAN game for the other any more: options, quit and save dialogs, finances and news leave the calendar running. LAN games have no pause.
- The news appears for both players of a LAN game.
- A bankrupt computer rival leaves a LAN game, and the match goes on.
- 32-bit HD: finances, the island overview, the building menu and the sabotage window no longer open behind the game under KDE, and a click on the map no longer hides them. They open below the row of icons if there is room. Space closes them.
- 32-bit HD: the mouse wheel scrolls the map, with Shift sideways.
- 32-bit HD: the options, file and sabotage windows open in the middle of the screen.
- Chat in the game: Enter opens it, Enter sends. The game also says when the other player joins, leaves or returns.
- **J** goes to the other player's pointer.
- The host lets the guest from the launcher's lobby in without asking, and so any guest who comes back after a lost connection.
- Both players see how long a message takes there and back, and a warning if the other computer does not answer.
- 32-bit HD saves the island by itself every five minutes, to **Autosave**. `AutoSave=N` in `HOLHD.INI` sets the minutes, 0 turns it off. An interrupted save no longer destroys the previous one.
- 32-bit HD: **+** and **-** change the game speed, **K** lists all keys.
- HD: polished wood fills the row beside the icons instead of a flat color, in the tone of the installed graphics, with double-size artwork for `/scale=2`.
- HD: the network icon is a key like its neighbors, with two joined computers: a tick when connected, dots while waiting, a cross when the connection is gone.
- HD no longer shows a white line below the information strip.
- The LAN protocol changed: both players need this release. Saved LAN games still load.

## 0.30.0

- The state machine atlas graph shows the game's procedures and calls beside the machines. Machines have corrected source lines, checked on every build, and cover LAN pointers and sounds.
- The C sources also hold the 16-bit HD and English-only code: 1300 HD and 1289 English routines compile to the same code as those editions. The HD game itself is still built from the Pascal.
- Shorter documentation and tool docstrings.
- Game and launcher unchanged from 0.28.0.

## 0.29.0

- All 1267 routines build from C (up from 1260 in 0.26.0); both retail EXEs remain byte-identical.
- C sources use ordinary loops, `switch`, table subscripts, operators, return values and locals; `tools/cbuild` lowers match-specific forms.
- Game and launcher unchanged from 0.28.0.

## 0.28.0

- Simultaneous LAN/internet building (**Pass turn** removed) with up to six computer rivals, remote named pointers, launcher player names (editable on host setup), and island sounds/continuous music for guests (failed tracks no longer disable music).
- Single Wine taskbar/Alt+Tab window; map no longer clears before redraw (eliminating scroll flicker).
- **Multiplayer** page adds a game selector. LAN protocol bumped (both players need 0.28.0; `.lan` saves still load).
- **Copy the invite code** fixed in Flatpak and Wine 10.17–11.13 (including Wine 11.0).

## 0.27.0

- Merged LAN into `HOLIDAY32HD.EXE` (removing `HOLIDAY32MP.EXE`; LAN stays compatible with 0.25.0/0.26.0); `make win32` builds all three Win32 EXEs and runs LAN checks (`make multiplayer` removed).
- Added 32-bit Classic (`HOLIDAY32.EXE` German, `HOLIDAY32E.EXE` English: unmodified retail Win32 ports needing matching CDs) to launcher.
- Fixed black-and-white map redraw in 32-bit HD with indexed (`free`) graphics.
- Added internet play via invite codes and [tailcat](https://github.com/tailscale/tailcat) (Linux binary under Wine; no account/open port).
- Renamed **LAN game** to **Multiplayer**: scans all host networks (working behind guest firewalls), hides Docker/VM host addresses, defers port open until **Multiplayer** opens, and keeps **Allow Guest** in front.

## 0.26.0

- Launcher updates games by internal build timestamps (not mtimes), rejects truncated CD images (**Download** replaces damaged free-assets ISO), flags incomplete games on **Play** naming a missing file, prefers complete CDs over half-copied installs, keeps hints/errors after scan, and lists `.ccd`/`.mds` images.
- LAN stays compatible with 0.25.0.
- 1260 routines in 36 units build from C (up from 982); retail EXEs remain byte-identical.

## 0.25.0

- Cross-data LAN play (German CD, English CD, free assets or mix; guest uses host prices/rules; protocol bumped so older releases cannot join; lobby now compares protocol rather than EXE for cross-release compatibility).
- Launcher shows data/language status (no longer penalizing missing `setup.dat` or CD-left files), adds missing-source archive.org/download buttons, falls back to available game language, scans subfolders/`Downloads`/installed games, auto-picks target folders, stays responsive while scanning, translates all UI/errors, and resumes interrupted downloads.
- Fixed German LAN window titles, **Save LAN game** overlap and clipped strings; bundled FluidSynth + soundfont in Flatpak; scaled HD news videos; fixed Win16 free-data terrain behind overhanging buildings. Retail EXEs remain byte-identical.

## 0.24.0

- 982 routines in 35 units build from C (up from 768); fixed fresh-clone German C build; retail EXEs remain byte-identical.
- Converter handles strings, files, LongInt `mod`, more record/table/`case` forms, and compiles up to 8 units at once.
- Fixed Flatpak bundling stale local builds (game/launcher unchanged from 0.23.0; LAN-compatible).

## 0.23.0

- Added Windows/Wine launcher (CD/ISO/free-assets install, per-type mixing, LAN lobby with chat), Linux Flatpak with Wine, and illustrated [play guide](docs/play.md).
- Kept Win32 dialogs above title picture on click; retail EXEs remain byte-identical.

## 0.22.0

- Fixed Win32 access violations and division-by-zero dialogs from retail data/stack layout.
- Added Pascal-to-C tooling; updated Rebrew to 6.148.2, uv to 0.13.15, ruff to 0.17.7, setup-uv to v10.4.2.
- Made committed Pascal the sole source (removed template generator); condensed docs/comments and added `tools/token_check.py`; enabled parallel pytest-xdist and `make coverage` (slipcover).

## 0.21.0

- Named actor motion/rendering fields, shared terrain slope table types, updated Rebrew to 6.109.0; retail EXEs remain byte-identical.

## 0.20.0

- Clarified actor state, spawn origins, graphics names and historical evidence; updated Rebrew, native test fixtures, status fingerprints and binary verification; retail EXEs remain byte-identical.

## 0.19.0

- Shared typed music options, facing rotation tables and canonical word options (removing duplicate save aliases); retail EXEs remain byte-identical.

## 0.18.0

- Shared canonical form model and named Pascal state views; added CD asset extractor and German directory installer; simplified generation; pinned Rebrew 6.105.0; retail EXEs remain byte-identical.

## 0.17.0

- Reproduced both German and English EXEs from one conditional Pascal tree without original EXEs as inputs; named controls/views/params/locals; added full-file equality graphs, naming stats and Delphi IDE docs.

## 0.16.0

- Named recovered game procedures, removed obsolete scaffolds, built German EXE from tracked source, added README metrics.
- Restored native unit identities, boundaries, interleaved handler/free-proc order and call/payload checks across `Uemap2`, `Auktion`/`Sabotage`, `Schirm`/`Ende`, `Infoboxu`/`Kompass`/`Laden`, `Start` (-7 stand-ins), `Optionen`/`Geldmenu`, `Schluss` (all 60 offsets), `Map` (`Maperste.dat`, -4 proxies), `Bauen` (construction state machines/set backing), `Abrechne`/`Anim`/`Ereign` (slot kinds, background restore, stock BitBlt), `Darstell` (stock Printers attribution), and `Baumenu` (direct keyboard forwarding).

## 0.15.0 (2026-12-02)

- Restored native form unit identities/order/control layouts/window-state I/O/terrain refresh and stock W8LOSS packaging (short of whole-file equality).
- Updated Rebrew to 6.100.0 then 6.101.0.
- Restored native bodies and removed proxies/adapters for bitmap text alignment, overview BitBlt/refresh/scroll, construction preview case layout, info-box/scrollbar/high-score forwarding (-7 B), region persistence (-8 B), info-group rendering, timed-event redraw (-4 B), region-stats merge (-4 B), tile rotation (-6 B), and construction-line placement (-10 B).

## 0.14.0 (2026-12-02)

- Restored packed terrain-edge coords/leveling, typed ending-screen controls, all start-window constructors/toggles/24 labels (4987 B initializer, removing remaining proxies), and typed main-window controls (-2 adapters, -18 B).

## 0.13.0 (2026-12-02)

- Restored native actor terrain/random calls (-2 proxies), clear-tile/perimeter search, typed build coords/payments (-5 slots, -65 B), packed actor spawn across 82 callers (-80 B), negative-axis zero stores (-52 B), direct ending-text finance calls (-2 slots), typed overview activation (-2 proxies, -23 B), and compass cleanup (-2 proxies).

## 0.12.0 (2026-12-02)

- Restored window-state I/O (-345 B), start-mode bitmaps/receivers (-364 B), signed construction preview/cost gate (-460 B), finance accounts (-28 unreferenced helpers), bounded finance history sum (-13 B), finance hit-testing (-3 proxies), and finance graph rendering (-9 proxies).

## 0.11.0 (2026-12-02)

- Restored finance cleanup/I/O (-30 proxies), finance rendering/BitBlt (-7 proxies), typed finance captions, menu mouse (-3 bridges, -169 B) and keyboard (-83 B) dispatch, direct menu construction (aligned initialized data with native extent), file-dialog native types (-8 B init data), and calendar month-length table.

## 0.10.0 (2026-12-02)

- Aligned calendar/credit/progress tables (-72 B init data) and restored options lifecycle, collapse, bounded captions, mouse/keyboard dispatch, and VCL window bounds (-4 proxies).

## 0.9.0 (2026-12-01)

- Completed direct construction of all 45 options controls (14 settings toggles, 15 music toggles, 4 sliders, 8 labels restoring 34 empty captions, 4 buttons) and 10 score controls (-4 B init data), plus score-category redraw.

## 0.8.0 (2026-12-01)

- Replaced compass/loader assembly with Pascal and inherited/direct construction plus compiler-owned finance/label tables (-72 B init data).

## 0.7.0 (2026-12-01)

- Replaced loader mouse, compass redraw/mouse/enable and info-box assembly with byte-preserving Pascal; bound compass collapse to VCL height setter.

## 0.6.0 (2026-12-01)

- Restored Pascal frame links, shared control tables and typed credit/finance init; named procedures/controls/types/data; migrated region scoring, Win16 resources and far-call fixups to Rebrew (428 passing tests, 1 skip; whole-file equality and live play unverified).

## 0.5.0 (2026-12-01)

- Restored compass/loader tables in shared storage, corrected end-screen view and expanded complete-body checks (433 tests, 1 skip; whole-file equality false).

## 0.4.0 (2026-12-01)

- Consolidated callback recovery, shared VMT storage and end-screen views; preserved pins and asset-free forms (433 tests, 1 skip).

## 0.3.0 (2026-11-30)

- Updated Rebrew to 6.94.0 and uv to 0.13.10; merged DGROUP ownership, link-order, call/reachability and independent probe findings; stopped executing `CallersInit`/`ReachMore`; recovered more candidates ([STATUS.md](STATUS.md)).

## 0.2.0 (2026-11-05)

- Added linked knowledge base, Obsidian vault setup, tracked asset-free forms/DFM snapshots/callback indexes, Delphi 1 brace address comments, and explicit zero-based/one-based segment notation.

## 0.1.2 (2026-11-05)

- Restored reconstructed Pascal/DPR to Git, preserved source on cleanup, added managed Rebrew stores, NE metadata, Delphi project instructions and decompilation tracker; removed publication-specific docs/checks.

## 0.1.1 (2026-11-05)

- Fixed annotated release tag handling in repository checks.

## 0.1.0 (2026-11-05)

- Initial analysis tooling, Pascal generator and project logo.
