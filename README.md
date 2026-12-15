<p align="center">
  <img src="assets/logo.png" alt="holidaydecomp" width="560">
</p>

# holidaydecomp

Object Pascal reconstruction of **Holiday Island**. Both retail Win16 builds
reproduce the German and English executables byte for byte without the
original game EXEs. Naming and annotations are still improving.

[Knowledge base](docs/README.md) · [Status](STATUS.md) · [Form sources](src/forms/README.md)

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

Run `python3 launcher/holiday.py` with Python 3.10+ and Tk. Choose a version
and asset pack. **Language** selects the matching executable and folder for
16-bit Classic. **Original text** uses local game wording with the free artwork.
HD defaults to the desktop size. Choose a preset or enter a
[custom size](docs/build.md#build-holiday-island-hd). Set the map and interface
scales independently and toggle terrain fixes. See [launcher setup](launcher/README.md) and the
[free asset pack](https://github.com/maci0/holiday-free-data).

![Holiday Island launcher with architecture, graphics, language and display settings](launcher/launcher.png)

For [two-player LAN play](docs/build.md#play-on-a-lan), select **32-bit HD**
on both computers. Choose **Host LAN** to start an island with **2 players**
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

Tested on Linux x86-64. Requires Git, GNU Make, uv 0.13.15 and a running Docker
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

Current release: **v0.21.0**. See [CHANGELOG.md](CHANGELOG.md).
There is no production service to deploy.
