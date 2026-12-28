# Game binary inventory

The supplied `HOLIDAY` directory holds ten EXE/DLL paths and eight unique Win16 NE images (its `holiday.exe` matches the German reference; copies stay untracked in `original/game/`). Stock SDK components are dependencies to identify and reuse, outside reversing scope. See [status](../STATUS.md) for main measurements.

| Installed path | Bytes | SHA-256 |
| --- | ---: | --- |
| `holiday.exe` | 672992 | `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07` |
| `holiuvbe.exe` | 18750 | `0c193447355141d7f0cb5c5c4ca60acb5eac3c4403109b4539246b62a75847b7` |
| `pmpro61.dll` | 18890 | `f36e35e9b2cae953b1e78a5f4ba53c56b72336a01614634e20d69096f668dae6` |
| `uninst.exe` | 290592 | `b77aed7c41f8a97dd90dbfc1279dcab32e7080deb6ce75d47b6c1e0612e9d2dd` |
| `vbe/wconfig.exe` | 302080 | `7845f996d38ba11839661ebe0f4108ec9e2a666465a447ad950eac4c5ad96bdf` |
| `wavemix.dll` | 26112 | `bccd6ea5572138fc267899449f9dd6373a4d7768fe5f45ba075092ec24cc46c6` |
| `wavmix16.dll` | 27136 | `1e40eee4846f65343bcfd18ba1b0644b7828666829fbcbeecbc8db8622b63985` |
| `wdir61.dll` | 23696 | `a025593aa6885e65bcdfd7bf8d7d86e64d9697efb32a449e2ef6d60c14020dea` |

`vbe/pmpro61.dll` and `vbe/wdir61.dll` duplicate root copies. `original/holiday_en.exe` has SHA-256 `cfdda08c46a8500e151421209a6b8e3bed7edca8cd64593135db1f3bc670d7f9`. The installers of two more 1997 discs hold two further variants:

| Local reference | Source disc | File date | Bytes | SHA-256 |
| --- | --- | --- | ---: | --- |
| `original/holiday_erw.exe` | German *Erweiterte Version* (Redump 43268), `_FILES.1` | October 1997 | 689424 | `27dade6abba98b4ee3da776a79864a00b345bae63ad95546d1cf5c91cb05c997` |
| `original/holiday_jp.exe` | Japanese disc *Resort-ou e no Michi* (Redump 91430) | 27 August 1997 | 688624 | `c9b24b2c5a25f2909d249ccfb726d3876827614261e8a67184869ed62713ba5d` |

Shared conditional source reproduces all four retail EXEs byte for byte. No English version of the 1996 game is known: every English build has the twelve scenarios of 1997.

## Exact shared language builds

`make build` (German, 1996) and `./build.sh` with `english`, `erweitert` or `japan` produce byte-identical retail EXEs from `src/main/HOLIDAY.DPR`, tracked form models, owner includes, pinned Delphi 1 and stock W8LOSS ([status.json](../status.json)).

All editions share reconstruction-named `SESSION`, `MODEBAR`, `TIMEEVNT`, `MIDIPLAY`, `MAPCURS`, `MAPTOOLS`, `COMMONTX`, `GAMELOAD` and `WAVEFX` directly.

The ending routine of the 1997 games preserves 81 bytes of unreachable constant pool via a dead Pascal branch interning six filenames and an opaque 11-byte string (12 pool tail bytes of unknown original meaning; emits no instructions and reproduces the packaged EXE exactly).

## German Erweiterte Version

`erweitert` (`EXPANDED`, `ERWEITERT`) has the code of the English game with the German locale and these changes, all found by comparing the two files:

- `ABRECHNE`: an accounting pass announces at most one bankruptcy auction; the other rivals wait for the next one.
- `BACKGROU`: the ecology scenario starts with automatic compensation, advertising level and renovation period 0 at zero.
- `BAUEN`: a rival's bid adds `Random(20)` steps of one 19th of its margin instead of `Random(1000) * margin div 999`, whose product can exceed 32 bits.
- `SCHIRM`: the main timer stops for news only while the news monitor is visible.

Only these four routines differ in size from their English counterparts: `0x00011FC5` (13,165 to 13,170 bytes), `0x00020591` (5,806 to 5,824), `0x00160176` (186 to 185) and `0x00041E9B` (1,541 to 1,552). The `erweitert` target has its own inventory, `src/erweitert/function_structure.json`, and `ERWEITERT` address comments.

## English game of the Japanese disc

`japan` is an English build one month older than the British one. Its 36 segments are identical to those of `original/holiday_en.exe`; form values, the reserved byte of the icon group and the Delphi message strings (English instead of German) differ. It therefore shares the inventory and address comments of `english`.

## English reference variant

English has 26 game-bearing code segments (443002 payload bytes) vs German's 25 (427359). English seg 25 matches German `UIBASE` (seg 24) at 7429/7430 offsets (only segment marker differs; 5 relocations keep sites/addends with 4 internal selectors +1 and unchanged import).

All 23 form unit names, component trees and event bindings match, while every serialized stream differs (22 captions → Holiday Island, DPI/layout properties). WaveMix imports move from German seg 20 to English seg 8 (all 10 ordinals and relative positions preserved); high-score form ownership also moves. English adds event-table, ending-movie and high-score asset references (not proof of asset availability).

The binaries do not prove whether original devs used one tree or two; `EXPANDED`, `ENGLISH` and `ERWEITERT` are reconstruction defines. (Delphi 1 `LoadStr`/string tables support resource localization; see [resource API documentation](https://docwiki.embarcadero.com/Libraries/Alexandria/en/System.SysUtils.LoadStr); but moving inline strings would break layout.)

The `english` target (`ENGLISH` namespace, inventory `src/english/function_structure.json`, shared `src/main` root) binds every routine of the shared sources that it compiles, and the 36 library-derived procedures ([how addresses and sizes were checked](measurement.md#status-graphs)). Note: bounded compiler fixtures below verify complete bodies and resolved operands, not raw linked verdicts or whole-EXE equality (whole-file equality is verified separately above).

- **GFX helpers**: 8 reviewed English spans (6 literal leaf matches, 2 wrappers resolving `System:14A4` and `IsValidMapPoint`; 5 truncated auto-extents repaired with boundary evidence).
- **SysUtils & file deletion**: stock-provider comparison attributes English SysUtils's +36 bytes to `DeleteFile` (calling raw-identical `StrPLCopy` and KEYBOARD ordinal 5). Real caller: `DATMENU` `0x0008110C` (`DeleteSelectedMapFile`, under `EXPANDED`), plus 5 bound cache helpers.
- **Common text**: `0x00023E42` loader (226 B), `0x00023F24` init (92 B), `0x00023F80` release (69 B); 25 English vs 24 German captions (6400 B/6144 B alloc/release, 35 tooltips, unresolved leading LongInt). Reads `Sonstige.txt` from `Upgrade\` (assigned literally after `Maps`, no install root prefix); English adds `UpgradeDirectoryPath` (`string[144]`) before `PendingGeneratedMapFileName` and packed 3-element `SpeechDirectoryPaths` ([path storage](data-ownership.md#directory-path-owners)).
- **File menu**: 23 English vs 21 German bounds rows ([variant bounds](data-ownership.md#variant-menu-bounds)); mouse/key handlers wire delete button + `D` shortcut to `DeleteSelectedMapFile`, caption 24, return-to-start region 16 (6 bodies = 2808 B + 77 B hit test checked; virtual slots unmasked). [English form model](forms.md) reproduces all 23 linked form streams and icon.
- **Startup error mode**: saves `SetErrorMode($8001)` before module query and restores after `Application.Run` inside module guard (separate `ModuleHandleWord` and `SavedErrorMode` aliasing accounting prefix).

## English start-screen reconstruction

Selects 12 scenario controls (IDs 1–6, 8–13; no ID 7); each clears the other 11 in native order and copies from the dense 12-slot description bank ([caption owners](data-ownership.md#start-screen-caption-owners)).

Two extra bitmap refs and six 282-byte controls expand the form from `0x35B5` to `0x3C59` (`Bild` stays at `0x17C`; BACKGROU reads `0x3B19`/`0x3C47`; 6 extra compiler-owned VMTs follow scenario 6). The 2520 B text loader reads `Start.txt` from Texte and `szenario.txt` from Upgrade (52 reads, 2 discarded lines, 50 string destinations, scenario-mode caption between scenarios 1–6 and 8–13).

Joint fixture checks all 21 bodies (18833 stored bytes + 1 zero tail byte completing final key handler's return), peer order, 12 typed VMTs, constructor args, event fields, RTTI size, initialized-data extent (19474 B) and minalloc (32690).

## English scenario callback family

12 START scenario selectors use `DATEN.TScenarioToggleCallbacks` (reconstruction name, 5-px caption inset) sibling to the 16-px extended-toggle family (3 START modes + 13 HIGHSCOR categories) under the same `UIBASE` base (no extra fields/storage). [test_english_scenario_callbacks.py](../tools/test_english_scenario_callbacks.py) checks 4 methods (406 B; +203B added pair), 28 typed VMTs, 56 Draw/state refs, 6 slots and 282 B headers.

## English background scenario setup

Timer handles all 12 scenarios: IDs 1–6 use scenario/event dirs, IDs 8–13 read from Upgrade (`Challeng.his`/`ereign12.dat` for 13; no arm for 7). Actor seed init uses set `{1..8, 11, 13}` (includes 7; skips 9, 10, 12). Scenario 10 sets building-choice count to 7; 11 removes 3 choices; 12 resets build-mode 14 after `RemoveScenarioBuildingChoices` ([storage views](data-ownership.md#scenario-building-choice-views)).

English timer differences: state 100 → 422, mixer shutdown starts state 110, state 420 skips German font release/reload and returns to 100 (later font pair kept). Individual seed-case labels preserve the jump table (ranges emit different branches). Fixture checks the 5806 B timer + 4 helpers (6047 B total), 276 far calls, 7 near calls, 10 literal virtual calls, 63 data cells, 52 literals, 11 class refs and three 13-entry dispatch tables.

## English accounting scenarios

Adds 4 English scenario predicates and 6 extra outcome-switch cases, preserving signed totals, field widths, list traversal, 12,016 B stack frame and scenario-11 32-byte kind-set view at `1458` (no added storage). [test_english_accounting.py](../tools/test_english_accounting.py) checks 7 bodies (1,874 B, including region lookup) and all 14 targets in each outcome table; inventory retires a false mid-instruction head.

## English high-score reconstruction

Retains two legacy 7-column files (4690 B each): `Sound\highscor.wav` → columns 0–6, `Upgrade\highsco2.wav` legacy columns 1–6 → current 8–13 (writes reverse, keeping legacy col 0; col 7 untouched; sort visits all 14). `LoadHighScoreCaptions` reads 16 + 6 captions ([high-score layout](data-ownership.md#high-score-owners-and-record-layout)). Constructor keeps 10 bitmap loads with mixed dirs; 13 controls select IDs 1–6, 8–13, 0 (receiver puts 0 before additions; hit test visits 0 last; native peer-clear order).

Form size is `0x1329` (`Bild` at `0x17C`, background pointer/flag at `0x1324`/`0x1328`, 6 compiler-owned VMTs). Fixture checks 30 routines (last mouse-up: 129 stored bytes + 1 zero allocation-tail byte) and class layout.

## English installation checks

`STATEIO.LoadAndValidateInstallationPaths` keeps German/French/English error messages and speech paths; `AdditionalEndingMoviesAvailable` checks 6 extra ending movies before the 22 required assets (`setup.dat` guard/choices/owners/Halt unchanged). [test_english_setup.py](../tools/test_english_setup.py) checks the 2,370 B body, 947 B constant prefix, 166 SDK calls and canonical globals; 1 missing entry admitted, 5 false heads retired.

## English main-window input

`Tumenuform.BildMouseDown` keeps English coordinate bound and clears selected index on mode change; `FormKeyDown` resets selection/scroll on left/right mode changes and clamps keyboard scroll ≥0. [test_english_ubermenu.py](../tools/test_english_ubermenu.py) checks 4 published handlers + 1 helper (1,819 B) and two switch tables (44 B); 4 truncated extents repaired.

## English return-to-menu and MIDI ownership

`DATEN.ReturnToStartMenu` restores the English CD retry loop checking `surfwm.avi` (retry on confirm, halt on cancel, then disable background form/image); [test_english_return_menu.py](../tools/test_english_return_menu.py) checks 450 B body, 148 B prefix, globals, class operand and 27 far calls.

All editions place MIDI playback in shared reconstruction-named [MIDIPLAY.PAS](../src/main/MIDIPLAY.PAS); callers target the owner directly with no forwarders or new storage. [test_english_midi.py](../tools/test_english_midi.py) checks all 8 bodies (788 B), 25 resolved calls, and linked MPLAYER/SYSTEM providers and relocs.

## English ending selection

`SCHLUSS.LoadEndingText` reads `Schluss.txt` from Upgrade for all 14 scenario IDs (keeping ID 7's distinct path); activation adds a second `case` for IDs 8–13. [test_english_endings.py](../tools/test_english_endings.py) checks the 2,233 B loader, 48 B helper, 42 B prefix, 1,121 B activation body, strings and both movie tables; 16 false internal heads retired. Retains the 81 B local constant gap (6 duplicate filenames + 12 B tail, see above).

## Stock library providers

Microsoft WaveMix is outside reversing scope; exact archived binary providers (not source-rebuild verdicts; vendor source stays local):
- [Microsoft WaveMix package](https://ftpmirror.your.org/pub/misc/ftp.microsoft.com/developr/drg/Multimedia/WAVEMIX.ZIP) (303481 B, SHA-256 `30a5825bebe3cceef3a161b448ca93fa3c5e23dd784a98bf3ba6ca72373121e9`): identical `WAVEMIX.DLL` (`wavemix.dll`).
- [July 1994 WaveMix directory](https://github.com/templeblock/ArchiveGit/tree/f9cf965cb7946faa91b64e95fbcf8ad47f438e8b/Clients/Powerhouse/Wavemix): identical `WAVMIX16.DLL` (`wavmix16.dll`, version 2.00; all 16 entry points match link map/DEF).

Compiler candidates: Delphi (game, uninstaller), Watcom C/C++ 16-bit (`holiuvbe.exe`), Borland C++ (`pmpro61.dll`, `wdir61.dll`, `wconfig.exe`). SciTech components stay outside game targets ([published SciTech sources](https://github.com/kendallb/scitech-snap-graphics/tree/197dc366fe6cc455f737bce975e20fafb3454802) document WinDirect `WDIR16V2` and UVBELib; exact providers of PM/Pro, WinDirect and WCONFIG remain unresolved).

| Image | Target decision | Installed evidence |
| --- | --- | --- |
| HOLIDAY, four editions | `main`, `english`, `erweitert`, `japan` | Four references for one shared Pascal program |
| HOLIUVBE | `holiuvbe`, rebuilt | Personalized launcher (`holiday.exe`, relative VBE dir), imports PMPRO61, embeds SciTech UVBELib Build 52 (Sep 4, 1996); rebuilt byte-identically from C below (`WinMain` is publisher code; UVBELib diffs unresolved) |
| UNINST | Excluded by project scope | SUNFLOWERS GmbH 1995 De-Installation (Delphi runtime + Win16 imports) |
| WCONFIG | SciTech utility | SciTech UVBELib Graphics Configuration; imports WDIR61 and PMPRO61 |
| WDIR61 | SciTech runtime | 16-bit WinDirect DLL (`WDIRECT.INI`; identical copy beside WCONFIG) |
| PMPRO61 | SciTech runtime | PM/DPMI selector APIs; imported by HOLIUVBE and WCONFIG (identical copy beside WCONFIG) |
| WAVEMIX and WAVMIX16 | Microsoft SDK | Exact archived providers above |

`tools/build_holiuvbe.py` (`make holiuvbe`, override via `WATCOM_IMAGE`, default `rebrew/watcom:10.5-win16`, image `watcom-10.5-win16` release [1.21.0](https://github.com/maci0/recompile-toolchains/releases/tag/v1.21.0)) rebuilds `holiuvbe.exe` byte-identically from `src/holiuvbe/main.c` and `src/holiuvbe/uvbelib.c` (UVBELib 5.3 Build 52) using Win32 Watcom 10.5 CD tools (`BINNT`, `BINW`, `H`, `LIB286/WIN/CLIBL.LIB`) under `wibo`, exiting nonzero on SHA-256 mismatch. Source CD: WinWorld "Watcom C/C++ 10.x" ISO (`e7d8275b71f05c782b69918365c770716bde8f56a08fcdc62fe23dc43d808b9b`; 10.6 CD compiles identically; segment sizes 15,980 and 1,784 B).
- `main.c`: `WCC -zq -bt=windows -ml -zW -s -d2 -0` (matches directly).
- `uvbelib.c`: `WCC -zq -bt=windows -ml -zW -s -5 -oaxt` (all functions except `UV_install` match; WDISASM + 8 asserted text patches `UV_INSTALL_PATCHES` + WASM restores accumulator ALU immediates, sign-extended 8-bit immediates, `O` far-call COMENT and EXTDEF order).
- Link: WLINK (`format windows`, `stack=8k`, `heapsize=1k`, module `holliday`); PMPRO61 imports (9 ordinal, `_PM_GETRMVECT`/`_PM_SETRMVECT` by name) via WLIB import lib searched after `windows.lib` (plain `import` puts PMPRO61 before KERNEL/USER).

Discovery inventory: 113 candidates in `src/holiuvbe/function_structure.json`. [Preserved Watcom 10.6 archive](https://github.com/archaic-toolchains/watcom1x/releases/tag/2026-11-10) (`c455edf32dc73f29c2b4e0aa5c6988768809641033ef54700725242711b04e29`, 726 members) cannot build it (lacks `binw/wcc.exe` and `.lib` files).

Delphi runtime follows the same reuse rule ([status](../STATUS.md)). Local intake receipts stay in ignored `.scratch/game-intake/`.
