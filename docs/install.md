# Assemble a German game directory

Build the German edition and use the packaged `dist/HOLIDAY.EXE`. You also need
the German game media and the verified `WAVEMIX.DLL` from a local copy of the
installed game. ISO extraction requires `bsdtar`. Use the Linux build host
described in the [main README](../README.md).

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
