<p align="center">
  <img src="assets/logo.png" alt="holidaydecomp" width="560">
</p>

# holidaydecomp

Object Pascal reconstruction of both Win16 **Holiday Island** editions.
This source builds byte-identical German and English executables without the
original game EXEs. Naming and annotations are still improving.

[Knowledge base](docs/README.md) · [Status](STATUS.md) · [Form sources](src/forms/README.md)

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

These commands are tested on Linux x86-64. Install Git, GNU Make, Docker and
uv 0.13.10 first. Docker must be running and accessible to your user.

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

Building does not require the original EXEs. Running the game still requires
its external media and data files; they are not included here. Under 32-bit Wine 8.0 both editions start a game, and the German build was
checked through building, time passing, saving, loading, a scenario start,
one game year of play, a game win with its highscore entry, a scenario loss
with its ending film, and captured wave audio. Wine 11 (new WoW64)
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

## Extract game assets

Use your own game CD image or installation. ISO input requires `bsdtar`.

```sh
python tools/extract_assets.py "/path/to/Holiday Island.iso"
```

The extractor copies native assets into ignored `output/assets` and records
their hashes in a manifest. See [asset extraction](docs/assets.md) for folder
input, companions, and bundling the reviewed WAVEMIX runtime.

## Source and development

- [src/main](src/main): Pascal program and units, including their generated source snapshots.
- [src/data](src/data): editable initial-data declarations and the text icon model.
- [src/forms](src/forms): editable form model and generated DFM snapshots.
- [src/runtime](src/runtime): reconstructed runtime provider and original SDK assembly helpers.
- [tools](tools): generation, verification and analysis tools.
- [rebrew-functions.toml](rebrew-functions.toml): managed native function bindings.
- [rebrew-data.toml](rebrew-data.toml): managed data bindings.

```sh
make check
make docs-check
```

Native comparison checks use optional local references and skip when those
references are absent. Source-only building does not run reference extraction.

`tools/gen_tree.py` owns Pascal code generation. Editing that generator and
regenerating source is a research workflow that still uses the optional reference
at `original/holiday.exe`; see [source editing](docs/source-layout.md#generator-and-snapshots).
The ordinary `make build` command compiles the committed source and needs no
reference. Keep initializer edits in `src/data`, not the ignored staging includes.

## Release

Current release: **v0.21.0**. See [CHANGELOG.md](CHANGELOG.md).
There is no production service to deploy.
