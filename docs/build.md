# Build and compare

See [validation scope](TODO.md) and [measurement definitions](measurement.md).

## Prerequisites

Use Git, Make, Docker and the exact Python/uv/Rebrew versions in [.python-version](../.python-version), [pyproject.toml](../pyproject.toml) and [uv.lock](../uv.lock). The compiler is the `delphi-1.0` profile from [rebrew-project.toml](../rebrew-project.toml), running the stock Delphi 1 compiler in Docker.

```sh
uv sync --frozen
docker info
uv run --frozen rebrew toolchain pull delphi-1.0
uv run --frozen rebrew doctor --json
```

Existing toolchain installations can be reused: skip the pull when `uv run --frozen rebrew toolchain status delphi-1.0` reports the image is present. Rebrew's optional analysis-tool warnings, and its warning about the absent PE layout package (`rebrew build layout` is PE-only; see [layout notes](../layout/main/README.md)), do not mean those tools are required for the Delphi build.

## Build either edition from source

Follow the [fresh-checkout commands](../README.md#build). They are tested on Linux x86-64.
The first build needs network access for the Python packages, compiler image and
optimizer; later builds reuse those caches.
`make build` needs no original game executable. It stages the canonical
[initial-data source](../src/data/README.md), encodes the form model and text icon,
compiles the committed `HOLIDAY.DPR` with `-$S-`, and runs stock W8LOSS.
Raw output remains in `bin/main/HOLIDAY.EXE`; the final file is `dist/HOLIDAY.EXE`.

| Packaged file | Bytes | SHA-256 |
| --- | --- | --- |
| `dist/HOLIDAY.EXE` | 672,992 | `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07` |
| `dist/HOLIDAYE.EXE` | 689,392 | `cfdda08c46a8500e151421209a6b8e3bed7edca8cd64593135db1f3bc670d7f9` |

If a hash differs, do not update the pinned versions to troubleshoot it.
The [pre-HD tag](https://github.com/maci0/holidaydecomp/tree/pre-hd) preserves the
reconstruction before the HD changes. [Build from C](c-build.md) covers the C sources.

Run `./build.sh english` to build the same Pascal program using the English
target's `-DENGLISH` switch. It stages the English form model with the same
textual icon. English raw output remains in `bin/english/HOLIDAY.EXE` and the
packaged output is `dist/HOLIDAYE.EXE`. Each build writes a map beside its
raw executable. Both packaged builds are byte-identical to their references.

To compare against local references, place the German EXE at
`original/holiday.exe` and the English EXE at `original/holiday_en.exe`.
Use the command for the edition you built.

```sh
make compare
uv run --frozen rebrew binary ne-compare dist/HOLIDAYE.EXE --target english --window 16
```

## Export the original source

```sh
make original OUT=../holiday-original
```

writes the Win16 decompilation of both retail editions, without the HD, Win32,
LAN, free-data and combined German/English code, to a new or empty directory.
The `ENGLISH` conditional stays: it selects the retail edition. It takes tracked
files with their uncommitted edits, builds both editions in a copy and compares
them with the original hashes; the originals are not needed.
`uv run --frozen python tools/export_original.py --no-build DIRECTORY` skips the
build.

The export resolves the feature conditionals (`FEATURES` in
[export_original.py](../tools/export_original.py)) in the Pascal source and drops units that only those
features use. It fails if a feature name is left, so new feature code needs
one of these conditionals, or a new one listed there. `INCLUDED` lists the other exported
files; the README, Makefile and build script come from `tools/original`.
Tests, the C sources, the launcher and the state machine atlas are left out.

## Build Holiday Island HD

With both references in `original/`, run `make hd` for Win16 NE or `make win32`
for the three experimental PE32 programs. Each command first rebuilds both retail
executables and stops on any byte difference. Win16 HD produces
`dist/HOLIDAYHD.EXE` and `dist/HOLIDAYHD.MAP`.

| Program | Defines |
| --- | --- |
| `HOLIDAYHD.EXE` | `ENGLISH`, `FREE_DATA`, `BILINGUAL`, `HD` |
| `HOLIDAY32HD.EXE` | the same, `HD_WIN32` and `MULTIPLAYER` |
| `HOLIDAY32.EXE` | `HD_WIN32` |
| `HOLIDAY32E.EXE` | `ENGLISH`, `HD_WIN32` |

`HOLIDAY32HD.EXE` has every addition: HD, LAN games, both languages and the
terrain fixes, each set on its command line or in the launcher.
`HOLIDAY32.EXE` and `HOLIDAY32E.EXE` are the German and the English original
compiled for Win32, each from its edition's own source, forms and icon. They take no options and
no free graphics or rules, fill the desktop, and open their windows at the original size. Each needs
the CD files of its language.
[Mission replays](#mission-replays) compare them with the retail programs.

For Win32, install Wine, `i686-w64-mingw32-windres` and a local Delphi 6 SDK
with `BIN/DCC32.EXE` and `LIB/Obj`. Set `DELPHI32` to the SDK root. The build
compiles the tracked forms as Win32 resources and writes the three
programs with their maps in `dist/`. SPANDATA, linked only into Win32
builds, copies the retail data chunks of tables that span several chunks into
one array at startup. The earlier Free Pascal 3.2.2
attempt stopped at the Delphi 1 `Forms` dependency.

The same `HOLIDAY32HD.EXE` loads [original German media](install.md#assemble-a-german-win32-hd-directory)
with `/de` and English media with `/en`. The original German layout uses six
scenarios.

`make launcher` builds the one-file [launcher and installer](../launcher/README.md) with the
Delphi 6 SDK in `DELPHI32` and `i686-w64-mingw32-windres`, checks them, and adds
`WAVEMIX.DLL` to `dist/` from a sibling free data checkout.

To prepare the [Python launcher](../launcher/README.md#python-launcher) with a sibling
[free data checkout](https://github.com/maci0/holiday-free-data), choose the
commands for the editions you want. Each installer needs a new directory. The
two classic Win16 free builds work without retail references. `--free-data`
uses the icon in `src/data/free-data-icon.json`.

```sh
mkdir -p play
./build.sh main --free-data
./build.sh english --free-data
../holiday-free-data/install.sh german dist/free-data/main/HOLIDAY.EXE play/german-free
../holiday-free-data/install.sh english dist/free-data/english/HOLIDAYE.EXE play/english-free
make hd
../holiday-free-data/install.sh hd dist/HOLIDAYHD.EXE play/hd-rgb
../holiday-free-data/install.sh hd dist/HOLIDAYHD.EXE play/hd-free free
make win32
../holiday-free-data/install.sh hd32 dist/HOLIDAY32HD.EXE play/hd32-rgb
../holiday-free-data/install.sh hd32 dist/HOLIDAY32HD.EXE play/hd32-free free
python3 launcher/holiday.py
```

The bilingual installers stage German text and speech alongside the English
data. Both languages share the English edition's twelve scenario slots and
save layout. HD installs 24-bit bitmaps where the artwork exceeds 256 colors.
Use `free` to keep indexed bitmaps. For a direct launch, run the executable
from its installed game directory. Win16 HD has been tested with 32-bit Wine 8.0.

```sh
wine HOLIDAYHD.EXE /en /size=1600x1000 /scale=2 /skipintro
```

- Choose Deutsch or English at first launch. A writable game directory keeps the
  choice in `HOLHD.INI`. Use `/lang` to choose again or `/de` or `/en` to set it.
- HD uses the desktop size by default. `/size=WIDTHxHEIGHT` requests a
  centered window capped to the desktop. Enter any size from 640×480 with
  at most 8192 pixels per axis and 35,389,440 pixels in total. Larger desktops
  are fitted within these limits.
- For native 4K use `/size=3840x2160 /scale=2`. On a 3840×2160 desktop
  `/size=1920x1080` keeps the game in a centered 1920×1080 window.
- `/scale=2` doubles bitmap controls independently of the map.
  It needs at least 1280×960 and rounds odd dimensions down to even pixels.
  Smaller windows use the default `/scale=1`.
- `/mapscale=2` draws each 64-pixel tile at 128 pixels. The default
  `/mapscale=1` shows more of the island. With a current `rgb` install,
  the game reads double-size 24-bit map sheets from `GRAFIK2`. If a sheet
  is missing or has the wrong format or dimensions, the game enlarges its
  `GRAFIK` counterpart. Keep both directories from the same pack version.
  For large sprites and controls use `/size=3840x2160 /scale=2 /mapscale=2`.
- At both scales, Win16 and Win32 HD draw interface text with a Windows
  TrueType font at the control's display resolution. Line breaks, alignment,
  character advances and ink colors come from the installed font atlas and
  metrics. Game symbols and unsupported glyphs use the atlas masks. The
  selected font and antialiasing depend on the Windows or Wine installation.
  Text painted into artwork scales with the artwork.
- Ctrl+F8 shows or hides the performance display in every HD build: graphs of
  the time between frames, how much it varies, and the time spent drawing one.
  A LAN game adds network graphs.
- Win32 HD draws figures between the game's ten ticks per second so that they
  glide. The simulation is unchanged. By default it follows the screen's refresh
  rate. `/fps=N` sets a limit up to 1000; 10 or less restores the original
  motion. `/novsync` stops waiting for the screen, and without `/fps` then draws
  as often as it can, using a full processor core. `/vsync` and `/fps=0` are the
  defaults. `HOLHD.INI` takes the same settings as `VSync=0` or `1` and `FPS=N`
  under `[Game]`; the command line wins. Win16 HD stays at ten frames.
- `/skipintro` skips the introductory movies and title splash.
- HD defaults to `/fixes`, clearing overlapping land, road and river pixels
  before painting. `/original` restores the original mask conditions and can
  bring back visible seams. It leaves HD sizing and runtime compatibility
  changes in place.

Win32 uses its own VCL controls and resources. The port replaces segmented
pointers, widens window and bitmap handles and retains 16-bit fields in saved
records. Gameplay and save compatibility still need testing.

The Win32 linker pads each typed constant to four bytes, drops unreferenced
ones and reorders units, and `Integer` is 32 bits wide. Win32 builds therefore
declare each data table as one constant, and `src/main/SPANDATA.PAS` assembles
the tables that span several retail data chunks at startup. Packed map points
are built with `GFX.PackTile` instead of a `LongInt` laid over two stack words.
`tools/test_win32_data.py` checks all three rules. Before this, Win32 games
raised access violations and repeated `Division by zero.` dialogs from January.

Known issue: in Win32 HD at sea, a moving whale can leave copies of its sprite
on each tile it passes until the view is redrawn.

Use the pack's `WAVEMIX` runtime for Win32. The [WaveMix 1.80 toolkit](https://www.compuphase.com/wavemix.htm)
ships `WAVMIX32.DLL` with different ordinals for all ten imports and a 24-byte
playback record. Holiday expects 18 bytes. Renaming that DLL would call the
wrong functions.

### Win32 MIDI regression check

- In WinPE without an MCI MIDI driver, run `HOLIDAY32HD.EXE /host /en /skipintro /size=1024x768`
  from a complete installation. Start an island and open **Options**. The game reaches setup and
  the map without a media error. Switching music on leaves it disabled and gameplay continues.
- On the same system, run `HOLIDAY32HD.EXE /join=192.168.1.10 /de /skipintro /size=1024x768`
  using a reachable host's address. The connection screen appears and the map opens after approval.
- On a Windows system with working MCI MIDI, start a solo game. In **Options**, switch music off and
  on, then select another enabled track. Confirm playback stops, resumes and switches tracks.

### Win32 quit dialog regression check

- Open a map and click the main window's top-left **X**. At 1024×768 the quit
  dialog opens centered at 185×85. Drag its title strip, release it and
  cancel. Open it again and confirm the quit button works.
- Repeat at `/scale=2` on a desktop of at least 1280×960. The dialog opens at
  370×170 and restores that height after dragging.
- Confirm the game exits with code 0 after the movie. Repeat on WinPE without an AVI driver. The game should skip the movie and exit cleanly.

## Play on a LAN

LAN games are part of `HOLIDAY32HD.EXE`. Up to 0.26.0 they had their own `HOLIDAY32MP.EXE`.
Over the internet, the launcher carries the same connection [through a tunnel](../launcher/README.md#over-the-internet).

Install a build with the same LAN protocol on both computers, with the full data
pack and `WAVEMIX.DLL` runtime. Each computer uses its own graphics, resolution,
map scale, interface scale and language. The data may come from the German CD,
the English CD, the free assets or a mix, different on each side.

1. From the installed directory, run `wine HOLIDAY32HD.EXE /host /en /skipintro`.
   Choose **2 players** to generate an island. The host listens on TCP 17492
   once the map opens, with `/host=192.168.1.10` only at that address of the computer.
2. On the guest computer, run `wine HOLIDAY32HD.EXE /join=192.168.1.10 /de`
   with the host's LAN IPv4 address. Joining skips the intro. Select **Allow Guest** on the host.
3. The host controls Player 1 and the guest controls Player 2, both at the same
   time. `"/name=Anna"` sets a player's name of up to 16 characters; the host can
   also type one on the setup screen and choose up to six computer rivals there.

The host runs the simulation and sends the island when the guest joins.
Later updates carry only what changed, compressed, once per ten game ticks. They
leave after two ticks if money or a message changed, and at once after
a guest's action. The guest shows figures about a second late, tick by tick, so
they move evenly. Each computer renders its own view and controls its camera.
The host checks the guest's commands against the game rules and carries them out as
company 2.
The companies share a calendar and keep separate land, buildings, balances,
loans and accounts. Omit `/host` and `/join` for solo play.

The host also sends its prices, building data and economic rules (4842 bytes,
`TWorldRules` in `LANWORLD.PAS`). The guest uses them instead of its own, so both
see the same amounts even if their data differs. It refuses a host whose
buildings have other classes or placement rules than its own data, because it
draws and places them itself.

The guest's first message, `WireHello` in `LANPLAY.PAS`, ends with the protocol's
name of 8 characters, such as `HILAN006`. A host refuses a guest with another
name, and the launcher's lobby compares the names found in both programs. Raise
the number when the messages, the world data or the host's handling of a guest's
actions change, and copy the text to `HELLO` in `tools/lan/wire.py`. Other changes
keep it, so that different releases can play together.

Use **Save LAN game** or Ctrl+S on the host. Choose
**Load LAN game** from the host setup screen to resume a `.lan` save. LAN files
are separate from the solo `.map` files. If the guest leaves, the host plays on and
the guest can join again.

At the January 2056 accounting check, the company with higher net worth wins.
Net worth is property value plus cash minus loans. Equal totals give a draw.
Before then, one company wins if the other goes bankrupt.
Bankruptcy requires net worth below the negative loan limit and a loss in the
previous year's accounts. Both companies going bankrupt at the same check is a
draw. The result freezes the match and can be saved.

LAN play supports two human companies and up to six computer rivals on a generated
island. Scenarios, auctions, scripted disasters and insurance are unavailable. Use a
trusted LAN. The connection sends game state and commands without encryption.

Each player sees the other's pointer on the island, with the name beside it, unless
`/fps` limits the game to 1 to 10 frames per second. `LANCURS.PAS` sends it as a place on the island, at
most every 50 ms. Only the host's game knows what makes a sound on the island, so
it sends each one with its place (3 bytes, `LANSOUND.PAS`), and the guest plays those in its own view.

The strip beside the lower scroll bar shows the connection state and the bytes
per second. The network icon at the right end of the tool buttons shows the state
by color. A click on either works like Ctrl+F8, which on either computer graphs bytes per second in each direction, network
jitter (how much the time between updates varies) and the time spent processing
an update. The guest also sees how long the host takes to answer an action, in
milliseconds beside the bytes per second.

### LAN replays

`tools/lan/tas.py` plays scripted matches between two copies of the game. Each
copy runs under Wine in its own container on a private Docker network. The
runner sends real mouse and keyboard input, decodes the traffic between them and
checks the shared world after each step. `dist/LANREAD.EXE`, which
`make win32` builds from the game's own `LANCODE.PAS`, does the decoding. It needs Docker, the Delphi image,
Xvfb, xdotool, an installed `hd32` game directory and the `.MAP` beside the EXE.

```sh
uv run --frozen python tools/lan/tas.py --game play/hd32-rgb --exe dist/HOLIDAY32HD.EXE \
  --out .scratch/lan-tas tools/lan/scripts/play.tas
```

| Script | Checks |
| --- | --- |
| `play.tas` | Building, terrain, demolition and finance for both companies |
| `rivals.tas` | Names, computer rivals, both players building at once, pointers and sounds |
| `pointer.tas` | The other player's pointer on all four sides of the map |
| `connection.tas` | Lost connections, reconnecting, and malformed messages to either side |
| `save.tas` | Saving during a match, loading it and resuming |
| `traffic.tas` | Bytes sent when joining, idle, building and running |
| `performance.tas` | The Ctrl+F8 display on both computers |
| `latency.tas` | Time from a guest's click to the message, and from there to the changed world |

The runner fixes the random seed in its copy of the EXE, so every run with the same host data starts on
the same island. Timing follows the real clock, so worlds differ between runs.
`--guest-game DIR` gives the guest another installation, such as the German CD
against the free assets. The verbs are listed at the top of `tas.py`. Screenshots and recorded traffic go
to the `--out` directory. `make win32` also runs
`src/probes/lan/LANSTATECHECK.DPR`, which checks the update encoding on random
worlds and damaged updates, LAN save files and the victory rules.

### Mission replays

`tools/mission/replay.py` plays the same scripted mission in two builds and
compares all saved-game state after every tick. `money-maker.tas` plays Money
Maker from the start window until it is won, in 18,300 ticks. With one EXE the
run is only recorded, which is enough while writing a script. `tools/mission/build.py`
makes the test copies. They need Docker, the Delphi image and a full install of
the game with its films, in the language of the test copies (`--game`, copied and not changed); a Win32 copy
also needs `DELPHI32` and the pack's `WAVEMIX.DLL` beside its EXE. The script lines are listed at the top of
`replay.py`. Some stripped installs have empty speech files and placeholder
films; copy `FILMHI`, `FILMLO`, `MUSIK`, `SOUND`, `SOUNDLO` and `SPRACHE1` to
`SPRACHE3` (German: `SPRADEU1` to `SPRADEU3`) from the disc first, or Win16 stops at the first spoken report.

```sh
uv run --frozen python tools/mission/build.py .scratch/mission/win16 win16
uv run --frozen python tools/mission/build.py .scratch/mission/win32 win32
uv run --frozen python tools/mission/replay.py --game HOLIDAY_EN --out .scratch/mission/out \
  tools/mission/scripts/money-maker.tas .scratch/mission/win16/HOLIDAY.EXE .scratch/mission/win32/HOLIDAY.EXE
```

`build.py --german` makes the copies of the German edition.

## Optional reference-based research

To compare against a local game copy or derive the analysis-only data units,
place your German reference at `original/holiday.exe` (and the English one at
`original/holiday_en.exe`). This is separate from building the committed source.
Original executables and generated compatibility units remain local.

```sh
make generate
make metadata
./build.sh main && ./build.sh english
cmp original/holiday.exe dist/HOLIDAY.EXE && cmp original/holiday_en.exe dist/HOLIDAYE.EXE
make status-measure
make check
```

Keep initializer changes in the canonical `src/data` files. A differing image
is a comparison result, not proof that the files match. `make compare` exits 1
for inequality.

`make check` includes compile-only SDK probes that require the local pinned
Delphi image. Hosted source-only checks skip those probes when the image is
absent. Game comparisons also require the local reference and rebuilt images.
Skipped checks establish no binary or runtime result.

The Python suite runs under pytest with pytest-xdist (`-n auto`, set in
`pyproject.toml`); `uv run --frozen pytest -k KEYWORD` runs a keyword subset.
`make coverage` runs the same suite under slipcover and prints line coverage
of `tools/`. Tests run in parallel workers, so a test's scratch path must be
unique to that test.

## Stock executable optimizer

The original W8LOSS 1.0 tool is preserved with the complete CD in
[archaic-toolchains/delphi10-cd](https://github.com/archaic-toolchains/delphi10-cd).
Its CD compiler equals the pinned DCC executable byte for byte. An isolated
DOSBox run reproduces the reference's alignment, iterated data representation
and trimmed segment tails. The build runs the same stock optimizer through
Rebrew's existing hardened container runner and DOSBox wrapper. It downloads
only the immutable CD tool, verifies its SHA-256 before caching or running it
and keeps the cache in ignored `toolchain/W8LOSS.EXE`. A mismatched cache is
rejected without replacement. There is no host execution fallback.

Each run keeps a fresh raw-input copy, optimizer copy, output and logs under
`build/<target>/w8loss-*`. Only a successful run with a parseable NE output replaces
the edition’s packaged executable; failures preserve the previous package. The raw DCC image
is never replaced by the optimizer. Status measurements name the packaged
artifact and retain both input and output hashes. This packaging step assigns
no per-function byte verdicts.

[The optimizer finding](findings.md#2026-12-02-stock-w8loss-and-complete-cd-preservation)
and [preservation receipt](evidence/w8loss-preservation.json) record the inputs,
comparison and limits of the initial isolated experiment. The build integration
has its own [finding](findings.md#2026-12-02-reproducible-stock-optimizer-stage).

The [German SDK and bitmap-stream finding](findings.md#german-sdk-and-bitmap-stream-residual-2026-12-02)
records the remaining Graphics source change and the rejected import-order probe.
Those experiments preserve the compiler pins and do not replace stock libraries.

## Runtime scope

Both packaged executables reproduce their references byte for byte. Under 32-bit Wine 8.0 both run a game; Wine 11 (new WoW64) corrupts DGROUP at
startup ([runtime validation](findings.md#wine-runtime-validation-2026-12-09)). The program excludes synthetic retention
initializers and does not link REACH, POOLS or TABLES. `LoadData` belongs to a
compiler calibration probe. Keep retention probes in private compile-only
artifacts. The [startup finding](findings.md#native-program-startup-without-retention-loaders-2026-12-01)
records the main block's instruction and operand checks.
[Remaining work](TODO.md) owns live UI and gameplay validation.

The [independent probe evidence](independent-probe.md) records additional native
source constraints and an unresolved Wine heap-buffer file-I/O diagnostic. It is
not evidence that this application build has run successfully.

## Cleanup

`make clean` removes compiled output (`build`, `bin`, `output`, `dist`), caches (`.rebrew`, `.ruff_cache`, `.pytest_cache`, `__pycache__` under `tools/`), ignored `.scratch/` experiments, extracted data units, `HOLIDAY.RES`, `HOLIDAYE.RES` and the staged `src/main/GRAPHICS.PAS`. It preserves reconstructed Pascal, tracked form layouts, metadata, the knowledge base and the last measured status receipt. [test_project.py](../tools/test_project.py) checks that it keeps Pascal, form sources, `rebrew-functions.toml` and `STATUS.md` and removes `DATAVAL.PAS`, `build/` and `.scratch/`.
