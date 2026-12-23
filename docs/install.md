# Assemble a German game directory

To play the 32-bit HD game from a CD, ISO image or free assets, follow
[Install and play](play.md). The steps below assemble the 16-bit
retail edition and unmodified media folders.

On the [Linux build host](../README.md), build the German edition for packaged
`dist/HOLIDAY.EXE`. Supply German game media and verified `WAVEMIX.DLL` from a
local installed copy. ISO extraction requires `bsdtar`.

From the repository root, replace the CD image and vendor runtime paths with
your own. Choose a new or empty installation directory whose parent exists.

```sh
uv run --frozen --no-sync python tools/extract_assets.py /path/to/german-cd.iso \
  --output output/german-assets --runtime-dir /path/to/original/game
uv run --frozen --no-sync python tools/install_game.py output/holiday \
  --manifest output/german-assets/manifest.json
```

The extractor also accepts a directory containing the German CD files. For an
asset-only manifest, pass `--wavemix /path/to/WAVEMIX.DLL` to the installer.
Provide the original vendor DLL with SHA-256
`bccd6ea5572138fc267899449f9dd6373a4d7768fe5f45ba075092ec24cc46c6`.
It is the game's only non-Windows DLL dependency. A different EXE location can
be selected with `--exe`.

The installer validates the packaged executable, runtime and copied asset
hashes, checks required startup media, and preserves each native filename.
The finished directory contains `HOLIDAY.EXE`, `WAVEMIX.DLL`, native assets and
`setup.dat`. Decoder companions and extraction reports stay in the asset
bundle. The installer rejects nonempty destinations, overlapping input paths,
symlinks and unsafe manifest paths.

`setup.dat` uses DOS line endings and the following choices.

```text
.\
0
0
H
H
```

These choices resolve the directories relative to the working directory,
including high-quality movies and wave audio. Use the installed directory as
the working directory in a compatible Win16 environment. Assembly does not
launch the game or change the host system.

The available German CD cannot supply the English build's speech directories,
additional ending movies or Upgrade resources such as `DATWIN1D.BMP`. The
installer reports this limitation when given the English EXE.

## Assemble a German Win32 HD directory

Build `dist/HOLIDAY32HD.EXE` with `make win32`. Copy it and a compatible
[PE32 WaveMix runtime](build.md#build-holiday-island-hd) into a writable
directory with these unmodified German CD directories.

```text
DATA FILMHI FILMLO GRAFIK MAPS MUSIK SOUND SOUNDLO
SPRADEU1 SPRADEU2 SPRADEU3 SZENARIO TEXTE
```

Keep the retail `TEXTE` name and use the CRLF `setup.dat` above. Start from
this directory with `/de`. The same EXE accepts `/en` in an English install.
An existing bilingual installation with `Deutsch/START.TXT` keeps its
twelve-scenario layout.

For roughly 720p, use `/de /size=1280x720 /scale=1 /mapscale=1`. The separate
scenario chooser is 500×334 at scale 1. If the reported desktop leaves too
little space, try `/size=1152x648`. The in-game **Musik** checkbox controls
MIDI playback. AVI audio can play with music disabled.
