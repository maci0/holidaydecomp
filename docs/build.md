# Build and compare

See [measurement definitions](measurement.md).

## Prerequisites

Requires Git, Make, Docker and the pinned Python/uv/Rebrew versions in [.python-version](../.python-version), [pyproject.toml](../pyproject.toml) and [uv.lock](../uv.lock). Uses the `delphi-1.0` profile in [rebrew-project.toml](../rebrew-project.toml) (stock Delphi 1 in Docker):

```sh
uv sync --frozen
docker info
uv run --frozen rebrew toolchain pull delphi-1.0
uv run --frozen rebrew doctor --json
```

Skip the pull if `uv run --frozen rebrew toolchain status delphi-1.0` shows the image present. `rebrew doctor` warnings about optional analysis tools or missing PE layout (`rebrew build layout` is PE-only; see [layout notes](../layout/main/README.md)) do not affect the Delphi build.

## Build the retail editions from source

Follow [fresh-checkout commands](../README.md#build) (tested on Linux x86-64). The first build needs network access for Python packages, compiler image and optimizer; later builds use local caches.
`make build` requires no original EXE: it stages [initial-data source](../src/data/README.md), encodes the form model and text icon, compiles `HOLIDAY.DPR` with `-$S-`, and runs stock W8LOSS. Raw output stays in `bin/main/HOLIDAY.EXE`; packaged output is `dist/HOLIDAY.EXE`.

| Packaged file | Bytes | SHA-256 |
| --- | --- | --- |
| `dist/HOLIDAY.EXE` | 672,992 | `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07` |
| `dist/HOLIDAYE.EXE` | 689,392 | `cfdda08c46a8500e151421209a6b8e3bed7edca8cd64593135db1f3bc670d7f9` |
| `dist/HOLIDAYX.EXE` | 689,424 | `27dade6abba98b4ee3da776a79864a00b345bae63ad95546d1cf5c91cb05c997` |
| `dist/HOLIDAYJ.EXE` | 688,624 | `c9b24b2c5a25f2909d249ccfb726d3876827614261e8a67184869ed62713ba5d` |

If a hash differs, do not change pinned versions to troubleshoot. The [pre-HD tag](https://github.com/maci0/holidaydecomp/tree/pre-hd) preserves the pre-HD reconstruction. See [Build from C](c-build.md) for regenerating C via `pas2bcc`.

The other editions compile the same Pascal source with these defines and their own form values:

| Command | Edition | Defines | Packaged file |
| --- | --- | --- | --- |
| `./build.sh main` (`make build`) | German, 1996 | none | `dist/HOLIDAY.EXE` |
| `./build.sh english` | English, September 1997 | `EXPANDED`, `ENGLISH` | `dist/HOLIDAYE.EXE` |
| `./build.sh erweitert` | German *Erweiterte Version*, October 1997 | `EXPANDED`, `ERWEITERT` | `dist/HOLIDAYX.EXE` |
| `./build.sh japan` | English game of the Japanese disc, August 1997 | `EXPANDED`, `ENGLISH` | `dist/HOLIDAYJ.EXE` |

`EXPANDED` is the code all 1997 games share, `ENGLISH` the language and `ERWEITERT` the [changes of October 1997](game-binaries.md#german-erweiterte-version). Raw output and its `.MAP` go to `bin/<target>/`. All four packaged builds are byte-identical to retail.

`japan` also needs the English message strings of Delphi 1. The first build takes them from the pinned [Delphi 1 CD repository](https://github.com/archaic-toolchains/delphi10-cd) into the ignored `toolchain/`.

To compare against local references (`holiday.exe`, `holiday_en.exe`, `holiday_erw.exe` and `holiday_jp.exe` in `original/`):

```sh
make compare
```

## Export the original source

```sh
make original OUT=../holiday-original
```

Exports the Win16 retail decompilation (all four editions, retaining `EXPANDED`, `ENGLISH` and `ERWEITERT`, stripping HD/Win32/LAN/free-data/bilingual code and feature-only units) to a new or empty directory using tracked files plus uncommitted edits, then builds them in a copy and verifies original hashes (originals not required). `uv run --frozen python tools/export_original.py --no-build DIRECTORY` skips building.

The exporter resolves `FEATURES` conditionals in [export_original.py](../tools/export_original.py) and fails if any feature symbol remains, so new feature code must use an existing or newly listed conditional. `INCLUDED` lists other exported files; README, Makefile and build script come from `tools/original`. Tests, C sources, launcher and state machine atlas are omitted.

## Build Holiday Island Plus

With all four references in `original/`, `make win32` builds the four experimental PE32 EXEs with maps in `dist/`. It first rebuilds the retail EXEs and aborts on any byte mismatch.

| Program | Defines |
| --- | --- |
| `HOLIDAYPLUS.EXE` | `EXPANDED`, `ENGLISH`, `WIN32`, `PLUS` |
| `HOLIDAY32.EXE` | `WIN32` |
| `HOLIDAY32X.EXE` | `EXPANDED`, `ERWEITERT`, `WIN32` |
| `HOLIDAY32E.EXE` | `EXPANDED`, `ENGLISH`, `WIN32` |

`HOLIDAYPLUS.EXE` includes all additions (HD, LAN, both languages, terrain fixes), configurable via CLI or launcher. `HOLIDAY32.EXE` (German, 1996), `HOLIDAY32X.EXE` (German, 1997) and `HOLIDAY32E.EXE` (English) are Win32 ports of the retail editions using the original Classic data shape, forms and icon, with no options or HD fixes; they fill the desktop and open windows at original size. [Mission replays](#mission-replays) compare them against retail.

Win32 builds require `i686-w64-mingw32-windres` and either Docker image `rebrew/borland:5.6-win32` (default, override via `BORLAND_IMAGE`) or Wine with a local Delphi 6 SDK (`BIN/DCC32.EXE`, `LIB/Obj`) at `DELPHI32`. Tracked forms compile as Win32 resources. (An earlier Free Pascal 3.2.2 attempt stopped at Delphi 1 `Forms`.)

`HOLIDAYPLUS.EXE` loads [original German media](install.md#assemble-a-german-plus-directory) with `/de` (six scenarios from the 1996 CD, twelve from the expanded one) and English media with `/en`.

`blender -b --factory-startup --python-exit-code 1 --python tools/render_hd_art.py` renders the HD wood and network keys in `src/art` again; builds use the tracked files without Blender.

`make launcher` builds and checks the single-file [launcher and installer](../launcher/README.md) (`DELPHI32`, `i686-w64-mingw32-windres`) and copies `WAVEMIX.DLL` into `dist/` from a sibling free-data checkout.

To stage editions for [LAUNCHER.EXE](../launcher/README.md) using a sibling [free data checkout](https://github.com/maci0/holiday-free-data) (each installer requires a new directory; Classic builds use the original Classic data shape while Plus adds 2× and 24-bit HD assets):

```sh
mkdir -p play
./build.sh main
./build.sh english
make win32 launcher
../holiday-free-data/install.sh german dist/HOLIDAY.EXE play/german-free
../holiday-free-data/install.sh english dist/HOLIDAYE.EXE play/english-free
../holiday-free-data/install.sh plus dist/HOLIDAYPLUS.EXE play/plus-rgb
../holiday-free-data/install.sh plus dist/HOLIDAYPLUS.EXE play/plus-free free
wine dist/LAUNCHER.EXE
```

Bilingual installs stage German text/speech beside English data, sharing English's twelve scenario slots and save layout. HD installs 24-bit bitmaps where art exceeds 256 colors (`free` keeps indexed bitmaps). Run directly from the install directory:

```sh
wine HOLIDAYPLUS.EXE /en /size=1600x1000 /scale=2 /skipintro
```

- Language: prompted on first launch and saved to `HOLHD.INI` if writable; `/lang` re-prompts, `/de` or `/en` forces it.
- `/size=WIDTHxHEIGHT`: centered window capped to desktop (default: desktop size); bounds 640×480 to 8192 px/axis and 35,389,440 px total. Example: native 4K `/size=3840x2160 /scale=2`; centered 1080p on 4K `/size=1920x1080`.
- `/scale=1` or `/scale=2`: doubles bitmap controls independently of map at `2`; requires ≥1280×960 and rounds odd dimensions down to even (default `/scale=2`, falling back to `1` below 1280×960).
- `/mapscale=1` or `/mapscale=2`: draws 64-pixel tiles at 128 pixels at `2` (default `/mapscale=2`, falling back to `1` below 1280×720 unless explicit). Current `rgb` installs read 2× 24-bit sheets from `GRAFIK2` (keep `GRAFIK`/`GRAFIK2` from the same pack version), falling back to enlarging `GRAFIK` if missing/mismatched. Large sprites + controls: `/size=3840x2160 /scale=2 /mapscale=2`.
- UI text (both scales) renders via Windows TrueType at display resolution using font-atlas metrics/breaks/alignment/colors; game symbols and unsupported glyphs use atlas masks; font/antialiasing depend on Windows/Wine; artwork text scales with artwork.
- Ctrl+F8 toggles the HD performance overlay (frame interval, jitter, draw time; LAN adds network graphs).
- Plus keys: **K** lists them all, **+**/**-** change the game speed, the mouse wheel scrolls the map (with Shift sideways); in a LAN game **Enter** opens the chat and **J** goes to the other player's pointer.
- Plus saves every five minutes while the game runs: `MAPS\Autosave.map`, or in a LAN game, on the host only, `Autosave.lan` in the [LAN save folder](#lan-saves). `AutoSave=N` under `[Game]` in `HOLHD.INI` sets the minutes (up to 1440; 0 is off). A save goes to a temporary file first, so an interrupted one leaves the previous save intact.
- Plus interpolates figures between the 10 ticks/s simulation (simulation unchanged), defaulting to `/vsync` and `/fps=0` (refresh rate). `/fps=N` caps up to 1000 (`≤10` restores 10 fps motion); `/novsync` disables VSync (without `/fps`, draws uncapped at full CPU core). `HOLHD.INI` `[Game]` supports `VSync=0` or `1` and `FPS=N`; CLI overrides INI.
- `/skipintro`: skips intro movies and title splash.
- `/achievements` or `/noachievements`: enables or disables [local achievements](achievements.md) (50 achievements; default on; `Achievements=0|1` in `HOLHD.INI`; press **E** in game).
- `/fixes` (default): clears overlapping land/road/river pixels before painting. `/original` restores original mask conditions (can reintroduce seams) while keeping HD sizing and runtime compatibility.

Win32 uses its own VCL controls/resources, replaces segmented pointers, widens window/bitmap handles, and preserves 16-bit saved-record fields. Gameplay and saves remain under test.

Because Win32's linker 4-byte-aligns typed constants, strips unreferenced ones, reorders units, and widens `Integer` to 32 bits: Win32 declares each data table as one contiguous typed constant, and packed map points use `GFX.PackTile` instead of a `LongInt` over two stack words (`tools/test_win32_data.py` checks these invariants; previously Win32 hit access violations and repeated `Division by zero.` dialogs from January).

Every Plus window, file dialog and message belongs to the main window or to the window that asks, before a game to the start picture (`PLUSVIEW.FindOwner`, called for each new window), so it stays above it. None is always on top: Wine brings a window to the front only if no visible one comes before it, and the collapsed hint, compass and building details count as visible. Windows open below the row of icons if there is room. Space closes finances, the island overview and the building menu, where the original puts the main window in front of them.

Known issue: in Plus at sea, a moving whale can leave sprite trails across tiles until redrawn.

Use the pack's `WAVEMIX` runtime for Win32: [WaveMix 1.80 toolkit](https://www.compuphase.com/wavemix.htm) `WAVMIX32.DLL` uses different ordinals for all ten imports and a 24-byte playback record (Holiday expects 18 bytes), so renaming it calls wrong functions.

### Win32 MIDI regression check

- On WinPE without an MCI MIDI driver: run `HOLIDAYPLUS.EXE /host /en /skipintro /size=1024x768` from a full install, start an island, open **Options**; reaches setup and map without media error; enabling music leaves it disabled and play continues.
- On the same system: run `HOLIDAYPLUS.EXE /join=192.168.1.10 /de /skipintro /size=1024x768` against a reachable host; connection screen appears and map opens after approval.
- On Windows with MCI MIDI: start solo, toggle music off/on in **Options**, switch to another enabled track; playback stops, resumes and switches.

### Win32 quit dialog regression check

- Open a map, click main window's top-left **X**: at 1024×768 dialog opens centered at 185×85; drag title strip, release, cancel; reopen and confirm quit works.
- Repeat at `/scale=2` on desktop ≥1280×960: opens at 370×170 and restores height after dragging.
- Confirm exit code 0 after movie; on WinPE without AVI driver, skips movie and exits cleanly.

## Play on a LAN

LAN play is built into `HOLIDAYPLUS.EXE` (`HOLIDAY32HD.EXE` through 0.30.0; LAN used `HOLIDAY32MP.EXE` through 0.26.0); internet play tunnels the same protocol ([launcher tunnel](../launcher/README.md#over-the-internet)).

Both computers need matching LAN protocol, full data pack and `WAVEMIX.DLL`. Graphics, resolution, map/interface scale, language and data source (German CD, English CD, free assets or mix) are independent per side.

1. Host: `wine HOLIDAYPLUS.EXE /host /en /skipintro` from install dir, pick **2 players**. Listens on TCP 17492 once map opens (`/host=192.168.1.10` binds one interface).
2. Guest: `wine HOLIDAYPLUS.EXE /join=192.168.1.10 /de` (skips intro). Host clicks **Allow Guest**. A host started with `/guest=192.168.1.20` lets that address in without asking; the launcher passes the guest from its lobby.
3. Both play simultaneously. `"/name=Anna"` sets up to 16-char name; host can also set its name on the setup screen.
4. On the setup screen the host chooses **Two companies** (the players compete, up to six computer rivals) or **One company** (they share land, buildings, money, loans and accounts, up to seven rivals).

Host simulates and sends the island on join, then only compressed changes. Each side renders and pans independently.

The guest's game makes each tick at the moment when the host's does and works out by itself where cars and visitors go next and when a day begins (`TLanCoder.Foresee`). The host works out the same, so it knows what the guest shows. If that differs from its own game where the guest's player looks, or the island or the guest's balance changes, it sends the difference at once; the rest follows within ten seconds. The guest's clock follows the messages that take the shortest way and runs ahead of them by half the time there and back (`TLanPeer.SetClock`).

What the guest's player does leaves for the host first and then shows at once: the guest's game carries it out by the same rules and with the same random numbers (`LANCMD.PAS`). The host checks it against the game rules and carries it out as company 2, or company 1 if shared. If both agree, the next world only counts it as answered. If the host refuses, its world leaves at once and the guest takes back what it did. Until the answer, the guest repeats its open actions on each world that arrives. Only sabotage waits for the host. What the host's player builds leaves before the host's own screen shows it (`LANGAME.ShareAction`).

Two companies share a calendar with separate land, buildings, balances, loans and accounts. A shared company is called after both players, such as "Anna & Ben". Omit `/host` and `/join` for solo play.

Host sends its 4842-byte `TWorldRules` (`LANWORLD.PAS`: prices, building data, economic rules) so both sides see identical economics regardless of local data; guest rejects a host whose building classes or placement rules differ, because it draws and places buildings itself.

Host sends a periodic confirmed world-state FNV-1a digest (`TWorldHash` in `LANPLAY.PAS`, `TLanCoder.WorldHash` in `LANCODE.PAS`) right after `MsgState`; a guest mismatch reports back to the host, logs via `OutputDebugString`, increments `Traffic.Desyncs`, flags the status line and Ctrl+F8 overlay, and triggers a rate-limited host reconnect (at most once per 60 s) to resync.

`WireHello` (`LANPLAY.PAS`) ends with an 8-char protocol tag (e.g. `HILAN011`), whose number opens the guest's hello. Hosts and the launcher lobby reject mismatched versions. Bump the tag (and sync `VERSION` in `tools/lan/wire.py`) when messages, world data or guest-action handling change; keep it otherwise for cross-release compatibility.

If the guest disconnects, the host continues and the guest can rejoin; the host lets in the address it accepted before without asking.

Victory: in January 2056, higher net worth (property + cash − loans) wins (tie = draw). Earlier bankruptcy (net worth below negative loan limit plus prior-year accounting loss) awards the opponent victory (simultaneous bankruptcy = draw). A bankrupt computer rival loses its property and stops; the match goes on. Players who share a company win in January 2056 if no rival is worth more, and lose if they go bankrupt. Result freezes the match and can be saved.

No window stops the game for the other player. LAN games have no pause, only the host saves and sets the game speed, and the news appears for both. If their languages differ, the news is in each player's own; other reports, such as a rival's bankruptcy, are only in the host's language and shown only to a guest with the same.

**Enter** or **T** opens the chat at the bottom left of the map. Enter sends up to 160 characters, Escape cancels. Messages stay for 15 seconds, and the taskbar button flashes if the game is not in front. The same place says when a player joins, leaves or returns, and under which name a game was saved. **J** goes to the other player's pointer. The host's **+** and **-** change the game speed for both.

Limits: a generated island; no scenarios, auctions, scripted disasters or insurance. Traffic is unencrypted; use a trusted LAN.

Each player sees the other's pointer and name unless `/fps` caps to 1–10 fps. `LANCURS.PAS` sends it as a place on the island, at most every 50 ms and only while the other player's view shows it; otherwise it travels with the next message. Host sends island sounds in the guest's view with their place (3 bytes, `LANSOUND.PAS`) in the tick they belong to.

The strip beside the lower scrollbar shows connection state, B/s and the time a message takes there and back in ms; it turns yellow if a message from the other computer is 2 seconds late. The network key at the right end of the tool buttons shows a tick when connected, dots while waiting and a cross when the connection is gone. Clicking either toggles Ctrl+F8: directional B/s, network jitter (guest: how far ticks arrive from when they were due; host: how much the time there and back varies), time there and back, work per game tick for the connection, and time from a message's arrival to the frame that shows it.

### LAN saves

Host saves via **Save LAN game** or Ctrl+S and resumes `.lan` saves (separate from solo `.map`) via **Load LAN game**, which offers the newest first. Both windows open `%APPDATA%\Holiday Island\Saves`, the same folder for every installed game, because a save carries the host's rules and loads with any data. In the Flatpak it is `~/.var/app/io.github.maci0.HolidayIsland/data/wine/drive_c/users/<name>/AppData/Roaming/Holiday Island/Saves`.

Through 0.30.0 each game kept its LAN saves in its own `MAPS`. When the game creates the folder, it copies in the `.lan` files from its own `MAPS` and from those of the games beside it (`MONITOR.CopyOldLanSaves`). If two have the same name, one gets the name of its game added. If the folder cannot be created, saves stay in `MAPS`.

### LAN replays

`tools/lan/tas.py` runs scripted matches between two containerized Wine instances on a private Docker network, sending real input, decoding traffic via `dist/LANREAD.EXE` (built from `LANCODE.PAS` by `make win32`), and asserting shared world state per step. Requires Docker, Delphi image, Xvfb, xdotool, installed `plus` dir and `.MAP` beside EXE:

```sh
uv run --frozen python tools/lan/tas.py --game play/plus-rgb --exe dist/HOLIDAYPLUS.EXE \
  --out .scratch/lan-tas tools/lan/scripts/play.tas
```

| Script | Checks |
| --- | --- |
| `play.tas` | Building, terrain, demolition and finance for both companies |
| `rivals.tas` | Names, computer rivals, simultaneous building, pointers and sounds |
| `pointer.tas` | Remote pointer on all four map edges |
| `connection.tas` | Disconnects, reconnects without a second approval, and malformed messages to either side |
| `coop.tas` | One company for both players: money, buildings, loans, seven rivals, saving and loading |
| `windows.tas` | Options, quit and save dialogs of one player do not stop the other's game, and none can end up behind the game's window |
| `news.tas` | Messages about pause and saving, sabotage against the guest and its news on both sides |
| `chat.tas` | Chat both ways, joining notices, speed keys, key list, jump to the other pointer |
| `save.tas` | Mid-match save, the newest save offered for loading, resume |
| `autosave.tas` | The automatic save during a match, and loading it |
| `traffic.tas` | Bytes and packets on join, idle, building and running; `network` includes TCP and IP headers and acknowledgments |
| `performance.tas` | Ctrl+F8 overlay on both machines |
| `latency.tas` | Click → changed picture on the player's own screen, on a fast and on a slow, uneven line; each game's time to answer a message beside an ICMP ping |
| `delay.tas` | Click → changed picture on the other screen, on a fast and on a slow, uneven line, with and without the line's own time |

Fixes the RNG seed in its EXE copy so identical host data yields the same island (real-clock timing varies across runs). `--guest-game DIR` tests mixed installations (e.g. German CD vs free assets), `--screen WxH` sets the size of the test screens. Verbs are documented at the top of `tas.py`; screenshots and traffic go to `--out`. `make win32` also runs `src/probes/lan/LANSTATECHECK.DPR` (update codec on random/corrupted worlds, `.lan` saves, victory rules) and `src/probes/lan/LANDTS.DPR` (deterministic simulation tests; run more seeds with `make lan-dts`).

### Mission replays

`tools/mission/replay.py` runs a scripted mission in two builds and compares all saved-game state every tick (`money-maker.tas` completes Money Maker in 18,300 ticks; one EXE records only). `tools/mission/build.py` builds test copies (`build.py --german` for German). Requires Docker, Delphi image, full language-matching install with films (`--game`, copied unmodified), plus `DELPHI32` and the pack's `WAVEMIX.DLL` for Win32. Stripped installs with empty speech/placeholder films halt Win16 at the first spoken report; copy `FILMHI`, `FILMLO`, `MUSIK`, `SOUND`, `SOUNDLO` and `SPRACHE1`..`SPRACHE3` (German: `SPRADEU1`..`SPRADEU3`) from disc first. Script syntax is at the top of `replay.py`.

```sh
uv run --frozen python tools/mission/build.py .scratch/mission/win16 win16
uv run --frozen python tools/mission/build.py .scratch/mission/win32 win32
uv run --frozen python tools/mission/replay.py --game HOLIDAY_EN --out .scratch/mission/out \
  tools/mission/scripts/money-maker.tas .scratch/mission/win16/HOLIDAY.EXE .scratch/mission/win32/HOLIDAY.EXE
```

## Optional reference-based research

Place local references at `original/holiday.exe` and `original/holiday_en.exe` to compare or generate analysis-only local data units (both stay untracked):

```sh
make generate
make metadata
./build.sh main && ./build.sh english
cmp original/holiday.exe dist/HOLIDAY.EXE && cmp original/holiday_en.exe dist/HOLIDAYE.EXE
make status-measure
make check
```

Keep initializer edits in `src/data`. `make compare` exits 1 on mismatch.

`make check` includes compile-only SDK probes (need local Delphi image) and reference comparisons (need local originals/rebuilds); source-only CI skips them without proving binary/runtime results.

Python tests use pytest-xdist (`-n auto` in `pyproject.toml`; `uv run --frozen pytest -k KEYWORD` filters). `make coverage` measures `tools/` line coverage via slipcover. Because tests run in parallel, each test must use a unique scratch path.

## Stock executable optimizer

W8LOSS 1.0 is preserved with the complete CD in [archaic-toolchains/delphi10-cd](https://github.com/archaic-toolchains/delphi10-cd) (whose DCC matches the pinned compiler byte for byte). Isolated DOSBox runs reproduce reference alignment, iterated data and trimmed segment tails. The build runs W8LOSS through Rebrew's hardened container/DOSBox runner (no host fallback), downloads only the immutable CD tool, checks its SHA-256 before caching in ignored `toolchain/W8LOSS.EXE`, and rejects mismatched caches without replacing them.

Each run writes isolated raw copy, optimizer copy, output and logs under `build/<target>/w8loss-*`, replacing the packaged EXE only on valid NE output (preserving prior package on failure) and never overwriting the raw DCC image. Status receipts record packaged output and raw input hashes; packaging assigns no per-function verdicts.

## Runtime scope

Both packaged EXEs match retail byte for byte and run under 32-bit Wine 8.0; Wine 11 (new WoW64) corrupts DGROUP at startup. Synthetic retention initializers and `POOLS`/`TABLES` stay unlinked (`LoadData` is a calibration probe; keep retention probes in private compile-only artifacts).

## Cleanup

`make clean` removes `build`, `bin`, `output`, `dist`, `.scratch`, `.rebrew`, `.ruff_cache`, `.pytest_cache`, `__pycache__` under `tools/` and `launcher/`, extracted data units, `HOLIDAY.RES`, `HOLIDAYE.RES`, staged `src/main/GRAPHICS.PAS` and staged `src/main/*.INC`, preserving tracked Pascal, form layouts, metadata, docs and `status.json` (checked by [test_project.py](../tools/test_project.py) for Pascal, form sources, `rebrew-functions.toml`, `STATUS.md` vs `DATAVAL.PAS`, `build/`, `.scratch/`).
