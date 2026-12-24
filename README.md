<p align="center">
  <img src="assets/logo.png" alt="holidaydecomp" width="560">
</p>

# holidaydecomp

Object Pascal reconstruction of **Holiday Island**. Both retail Win16 builds
reproduce the German and English executables byte for byte without the
original game EXEs. Naming and annotations are still improving.

[Knowledge base](docs/README.md) · [Status](STATUS.md) · [Form sources](src/forms/README.md)
· [State machine atlas](https://maci0.github.io/holidaydecomp/)

## Choose a version

All versions build from [one Pascal source tree](src/main). The
[pre-HD tag](https://github.com/maci0/holidaydecomp/tree/pre-hd) preserves the
reconstruction before the HD changes.

| Version | Executable in `dist/` | Language | Graphics | Terrain fixes | Build |
| --- | --- | --- | --- | --- | --- |
| Win16 Classic | `HOLIDAY.EXE` (DE) or `HOLIDAYE.EXE` (EN) | German or English | Classic | Retail | `./build.sh main` (DE) or `./build.sh english` (EN) |
| Win16 HD | `HOLIDAYHD.EXE` | German or English | 4K or custom, indexed or 24-bit | On or off | `make hd` |
| Win32 classic (experimental) | `HOLIDAY32.EXE` | German or English | 640×480, indexed | Retail drawing order | `make win32` |
| Win32 HD (experimental) | `HOLIDAY32HD.EXE` | German or English | 4K or custom, indexed or 24-bit | On or off | `make win32` |
| Win32 HD, LAN (experimental) | `HOLIDAY32MP.EXE` | German or English per player | Local display settings | On or off | `make multiplayer` |

`make hd`, `make win32` and `make multiplayer` **rebuild and byte-compare both
retail editions** before compiling the requested version. Only the two retail builds reproduce
the original files. For the classic Win16 free pack, use the separate
[`--free-data` builds](docs/build.md#build-holiday-island-hd). Use Win16 HD
for bilingual play. The Win32 ports still need full gameplay and save testing.

### Graphical launcher

To play, download the launcher for Windows or the Flatpak for Linux and follow
[Install and play](docs/play.md). It has screenshots and covers LAN games. On Linux:

```sh
curl -fLO https://github.com/maci0/holidaydecomp/releases/latest/download/HolidayIsland.flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user ./HolidayIsland.flatpak
flatpak run io.github.maci0.HolidayIsland
```

`make launcher` builds `dist/LAUNCHER.EXE` for Windows and Wine. It installs the
32-bit game from your original CD, its ISO image or the free assets, starts it,
and finds other players on the LAN. Graphics, movies, sound, music, speech and
rules can each come from either source. On Linux, `launcher/install.sh` installs
from a terminal. See [launcher setup](launcher/README.md).

![Holiday Island launcher with Play, LAN game, Settings and Install pages](launcher/native.png)

For the 16-bit builds, run `python3 launcher/holiday.py` with Python 3.10+ and Tk. Choose a version
and asset pack. **Language** selects the matching executable and folder for
16-bit Classic. **Original text** uses local game wording with the free artwork.
HD defaults to the desktop size. Choose a preset or enter a
[custom size](docs/build.md#build-holiday-island-hd). Set the map and interface
scales independently and toggle terrain fixes. See the [Python launcher](launcher/README.md#python-launcher) and the
[free asset pack](https://github.com/maci0/holiday-free-data).

![Holiday Island launcher with architecture, graphics, language and display settings](launcher/launcher.png)

For [two-player LAN play](docs/build.md#play-on-a-lan), open the **LAN game** page on
both computers. In the Python launcher, select **32-bit HD** on both. Choose **Host LAN** to start an island with **2 players**
or load a saved match. Once the map opens, choose **Join LAN** on the second
computer and enter the host's IPv4 address. The host selects **Allow Guest**.
Use **Pass turn** to switch control. Each computer renders its own view of
the island. Only the host saves.
Play on a trusted network because the connection is unencrypted.

The company with the higher net worth in January 2056 wins. Equal net worth
means a draw. An earlier bankruptcy can decide the match.

**Win32 HD at 1280×720** with the [free 24-bit artwork](https://maci0.github.io/holiday-free-data/browser/).
This in-game broadcast follows the windsurfing auction.

![Island Dispatch over a palm-lined coast in the English Win32 HD game](assets/win32-hd-news.png)

Compare the [3840×2160 island map](assets/win16-hd-4k.png) in Win16 HD with
[2× map artwork](https://maci0.github.io/holiday-free-data/screenshots/hd-map-2x-4k-en.png).
Both use 2× controls. Choose **Free · HD** and **Map scale → 2×** to see the
larger sprites, or keep 1× to see more of the island.

## Reconstruction status

![Code accounting, function verdicts and packaged-file equality for the German and English targets](assets/reconstruction-status.svg)

Both packaged executables match their references byte for byte (the raw-file
rows). German and English compile from the same Pascal source using the
`ENGLISH` conditional. Stored function verdicts and complete-file equality
measure different properties: main's 37 functions without an EXACT verdict are
36 library-derived procedures and one span Rebrew cannot extract, and the English
inventory includes unreviewed discovery heads, so only the 157 procedures with
English address comments carry verdicts.

![Address-ordered function map of verdicts per target](assets/function-map.svg)

`make status-graphics` regenerates both graphs from Rebrew's status and the
[status receipt](status.json); `make check` fails when they are stale.

## Build the German EXE from a fresh checkout

Tested on Linux x86-64. Requires Git, GNU Make, uv 0.14.0 and a running Docker
daemon accessible to your user.

```sh
git clone https://github.com/maci0/holidaydecomp.git
cd holidaydecomp

uv python install 3.15.2
uv sync --frozen
docker info
uv run --frozen rebrew toolchain pull delphi-1.0

make build
sha256sum dist/HOLIDAY.EXE
```

Expected result:

```text
dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07  dist/HOLIDAY.EXE
```

The finished German executable is **672,992 bytes**. Raw compiler output remains
at `bin/main/HOLIDAY.EXE`; it is not the packaged game executable.

The build stages the owner-specific Pascal initializers from [src/data](src/data),
encodes the tracked form model and text icon into a local resource file, compiles
the committed Pascal units with the pinned Delphi 1 toolchain, then runs the
checksum-pinned W8LOSS optimizer. The first build needs network access for the
Python packages, compiler image and optimizer. Later builds can reuse those caches.
Compiler files, compiled resources and executables are not checked in.

Python, Rebrew and supporting package versions are pinned in
[.python-version](.python-version), [pyproject.toml](pyproject.toml) and [uv.lock](uv.lock).
Do not update those pins to troubleshoot a different output hash.

Running the game requires its external media and data files, which are not
included. Under 32-bit Wine 8.0 both editions start a game, and the German build was
checked through building, time passing, saving, loading, a scenario start,
almost four game years of play, a game win with its highscore entry, a scenario loss
with its ending film, captured wave audio and MIDI output. News pictures with
blank-padded names need padded-name links under Wine. Wine 11 (new WoW64)
corrupts the game at startup. Details and what remains unchecked are in the
[runtime validation](docs/findings.md#wine-runtime-validation-2026-12-09).

## Assemble the German game directory

With an extracted German asset bundle and the vendor runtime, assemble a new
game directory on the build host.

```sh
uv run --frozen --no-sync python tools/install_game.py output/holiday \
  --manifest output/german-assets/manifest.json
```

See [installation instructions](docs/install.md) for asset extraction and
runtime inputs.

## Build the English EXE

Run `./build.sh english` after the same setup to build the English edition from
the shared Pascal source. It produces `dist/HOLIDAYE.EXE`, 689,392 bytes,
with SHA-256
`cfdda08c46a8500e151421209a6b8e3bed7edca8cd64593135db1f3bc670d7f9`.
The build uses the English form model and enables the `ENGLISH` conditional.
See [binary variants](docs/game-binaries.md) for the edition differences.

## Build from C

`tools/pas2c.py SRC_DIR OUT_DIR` translates every `.PAS`, `.INC` and `.DPR` in
`SRC_DIR` into C syntax (`begin`/`end` as braces, `if( ... )`, `switch`, `==`,
`!=`, C strings and hex, `/* */` comments), keeping all whitespace. The
translation is lossless: `pas2c.to_pas` restores the Pascal exactly. Only
Delphi 1 reproduces the shipped bytes and no C compiler accepts the output
(declarations, sets and ranges stay Pascal), so building the C means lowering
it back and compiling that:

```sh
uv run --frozen python tools/build_from_c.py
```

It stages a project copy in `.scratch/c-build`, replaces `src/main` with Pascal
regenerated from the C, builds both targets and prints `MATCH` when each
`dist` EXE has the reference SHA-256 from `status.json` (exit 1 otherwise).
`tools/test_pas2c.py` checks the round trip of every unit.

### Routines compiled by a C compiler

`src/c/<area>/<name>.c` holds routines written in real C, grouped as `game/`
(simulation and data: `accounting.c`, `construction.c`, `map.c`, ...), `render/`
(`graphics.c`, `map_render.c`, `bitmap_controls.c`) and `ui/` (one file per window:
`build_menu.c`, `finance_menu.c`, ...). Each file names its Pascal unit on its first
line (`/* BAUMENU.PAS: ... */`, read by `tools/cbuild/sources.py`) and has its
header beside it; `src/c/include` holds the shared `rtl.h`, `vcl.h`, `win16.h`,
`data.h` (the data segment by offset), `types.h` and `platform.h`. The build
compiles with `-ml -p`, so a plain function is far pascal and a plain pointer far;
`platform.h` gives the fixed-width types (Borland C++ 3.1 has no `<stdint.h>`) and
the `NEAR`, `FAR` and `CDECL` exceptions, empty for other compilers, where Borland's
register pseudo-variables (`_AX`, `_DL`, ...) become ordinary variables. `types.h`
macros such as `EXTENT(First, Last)` keep the register-pinned spelling the byte match
needs under `__BORLANDC__` and give other compilers the plain expression. Every form
the C reads is a struct named after its Pascal class (in the unit's header, starting with
`TFormFields` from `vcl.h`), and the UIBASE controls (`TBitmapControl` and the objects
built on it) nest their parent struct first, so a method passes `&Self->Control` where
Pascal calls the inherited one. Virtual calls go through `VMT_METHOD` (controls) or
`TGraphic__LoadFromFile`/`TWinControl__SetFocus` (VCL objects); forms with English-only
fields declare them under `#ifdef ENGLISH`, as the Pascal does. Loops Delphi tests at the
top are `for (;;) { if (...) break; ... }`: a C `while` puts the test at the bottom and
changes the bytes. Pascal `for` loops are `for (I = A;; I++) { ...; if (I == E) break; }`,
which `asmopt.py`'s `rotate_loops` lays out as Delphi does (entry jump, increment first,
bottom `jne`). The C is C89 (Borland C++ 3.1), so declarations open their block;
`lint-c.sh` checks that with `-Wdeclaration-after-statement`. `tools/cbuild/translate.py` emits the same spelling.
`tools/c_build.py` inlines the headers and compiles each file with Borland C++ 3.1
(`-S -ml -p -2 -O -r- -w-par`), rewrites the assembly with
`tools/cbuild/asmopt.py`, assembles it with Open Watcom `wasm`, lengthens the forward
jumps Delphi would (`tools/cbuild/reach.py`), patches it with `tools/cbuild/delphify.py`, and links the object into the Delphi build through
`external` declarations and `{$L}`:

```sh
uv run --frozen python tools/c_build.py            # build both EXEs, compare hashes
uv run --frozen python tools/c_build.py --check DUMMY   # per-routine EXACT/diff, by Pascal unit
uv run --frozen python tools/cbuild/callees.py         # after --check: every call and data reference names the original target
tools/cbuild/lint-c.sh                                 # clang-format, cppcheck, and gcc in all three configurations
```

`src/c/cppcheck.supp` lists, with reasons, the cppcheck findings the byte match
requires (frame pad members, word views of longs, a kept uninitialized read). gcc
only type-checks the C (`-fsyntax-only`); the code runs only as the 16-bit
build. `PositionAndShowInfoBox` in `ui/info_box.c` is fenced from clang-format:
asmopt reads its statement line layout.

Delphi places linked code at the end of the unit's code segment, so each file
must cover a suffix of its unit: routines in ascending `/* ADDRESS: MAIN ... */`
order, ending at the unit's last routine. The object is staged as
`C<UNIT[:7]>.INC` because rebrew's delphi16 stage copies no `.obj` siblings.
A C name `Type__Method` is the object-file name `TYPE@METHOD`, so C can call
and define Delphi methods (`Self` is the last parameter). Each file is
compiled twice, the second time with `-DENGLISH`; routines that are German-only
in the Pascal sit under `#ifndef ENGLISH`. Routines under `#ifdef SPLICE`
skip the DCC link: in the German build their Pascal becomes a filler of the
C code's exact size (BASM calls, reads of typed constants only C uses, a Pascal
body for code-segment literals or game class references, so smart linking keeps what the Pascal kept), and
`tools/cbuild/link.py` writes the C code into it and threads its fixups into
the NE relocation chains, so they may call System helpers and sit anywhere in a
unit (the English EXE keeps their Pascal). First the full build runs
`tools/cbuild/callees.py`, which fails unless every call and data name in the C
resolves to the original's target and every routine's relocated sites and jump
tables equal the original's. Currently all 1267 routines, in 36 units, build from
C with both EXEs matching: 1187 are linked and 80 spliced into the built EXE. Known limits: DCC rejects every System
standard routine as an EXTRN (`GetMem`, `FreeMem`, `Move`, `FillChar`, `Copy`,
`Random`: "Error 52: Invalid EXTRN definition"), and string, file and LongInt
helpers have no name at all, so a unit's C suffix stops at the first routine
that uses one (constructors such as `TBitmap.Create` fail the same way; System methods such as `TObject.Free` and other units' routines
link);
string-result functions use a different calling convention; `-O` deletes
empty-branch jumps Delphi keeps.

## Extract game assets

Use your own game CD image or installation. ISO input requires `bsdtar`.

```sh
python tools/extract_assets.py "/path/to/Holiday Island.iso"
```

The extractor copies native assets into ignored `output/assets` and records
their hashes in a manifest. See [asset extraction](docs/assets.md) for folder
input, companions, and bundling the reviewed WAVEMIX runtime.

## Source and development

- [src/main](src/main): Pascal program and units, the source of truth.
- [src/data](src/data): editable initial-data declarations and the text icon model.
- [src/forms](src/forms): editable form model and generated DFM snapshots.
- [src/runtime](src/runtime): reconstructed runtime provider and original SDK assembly helpers.
- [tools](tools): generation, verification and analysis tools.
- [experiments/p2c](experiments/p2c): Pascal-to-C transpile attempt; no unit compiles.
- [rebrew-functions.toml](rebrew-functions.toml): managed native function bindings.
- [rebrew-data.toml](rebrew-data.toml): managed data bindings.

```sh
make check
make docs-check
```

Native comparison checks use optional local references and skip without them.

The committed Pascal in `src/main` is the source; edit it directly and rebuild
([source editing](docs/source-layout.md#edits-and-address-comments)).
`make build` compiles it without a reference executable. Keep initializer edits in `src/data`, not the ignored staging includes.

## Release

Current release: **v0.22.0**. See [CHANGELOG.md](CHANGELOG.md).
There is no production service to deploy.
