# Changelog

## Unreleased

- Removed the 16-bit HD game (`HOLIDAYHD.EXE`, `make hd`) from the launcher and builds. The 16-bit retail and free-data builds remain.
- Renamed the 32-bit HD game to **Plus** (`HOLIDAY32HD.EXE` is now `HOLIDAYPLUS.EXE`). The launcher replaces the old program in installed games; saves and `HOLHD.INI` stay.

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
