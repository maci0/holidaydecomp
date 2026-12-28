# Assemble a German game directory

For the Plus game (CD, ISO or free assets), see [Install and play](play.md). Steps below assemble the 16-bit retail German edition with unmodified media.

On the [Linux build host](../README.md), build `dist/HOLIDAY.EXE` and supply German media plus verified `WAVEMIX.DLL` from a local install (`bsdtar` required for ISO input). Choose a new or empty destination whose parent exists:

```sh
uv run --frozen --no-sync python tools/extract_assets.py /path/to/german-cd.iso \
  --output output/german-assets --runtime-dir /path/to/original/game
uv run --frozen --no-sync python tools/install_game.py output/holiday \
  --manifest output/german-assets/manifest.json
```

The extractor also accepts a German CD directory. For an asset-only manifest, pass `--wavemix /path/to/WAVEMIX.DLL` (required vendor SHA-256 `bccd6ea5572138fc267899449f9dd6373a4d7768fe5f45ba075092ec24cc46c6`, the only non-Windows DLL dependency); `--exe` selects a custom EXE path.

The installer verifies EXE, runtime and asset hashes, checks required startup media, preserves native filenames, and rejects nonempty destinations, overlapping paths, symlinks and unsafe manifest paths. Output contains `HOLIDAY.EXE`, `WAVEMIX.DLL`, native assets and CRLF `setup.dat` (companions and reports stay in the asset bundle):

```text
.\
0
0
H
H
```

This resolves paths relative to the working directory with high-quality movies and wave audio. Run from the installed directory in a Win16-compatible environment; assembly neither launches the game nor alters the host. The German CD of 1996 lacks English speech directories, extra ending movies and Upgrade resources (e.g. `DATWIN1D.BMP`); the installer flags this for an English EXE. For the 1997 CDs use the [launcher](../launcher/README.md#install).

## Assemble a German Plus directory

Build `dist/HOLIDAYPLUS.EXE` via `make win32`. Copy it and a compatible [PE32 WaveMix runtime](build.md#build-holiday-island-plus) into a writable directory with unmodified German CD folders (from the expanded CD of 1997 also `UPGRADE`):

```text
DATA FILMHI FILMLO GRAFIK MAPS MUSIK SOUND SOUNDLO
SPRADEU1 SPRADEU2 SPRADEU3 SZENARIO TEXTE
```

Keep `TEXTE` and the CRLF `setup.dat` above; launch from this directory with `/de` (`/en` for an English install). Bilingual installs with `Deutsch/START.TXT` keep the twelve-scenario layout.

For ~720p, pass `/de /size=1280x720 /scale=1 /mapscale=1` (scenario chooser is 500×334 at scale 1; try `/size=1152x648` if desktop space is tight). The in-game **Musik** checkbox controls MIDI; AVI audio can still play with music off.
