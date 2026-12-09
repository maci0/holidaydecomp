# Extracting game assets

Run from the repository root with a game folder or ISO 9660 CD image.
Python uses the standard library only. ISO input needs `bsdtar`.

```sh
python tools/extract_assets.py "/path/to/Holiday Island.iso"
python tools/extract_assets.py "/path/to/installed game" --output output/game-assets
```

The default destination is the ignored `output/assets` directory. Use a new
or empty destination separate from the input. The extractor validates paths
and entry types before copying, rejects links, and uses exclusive writes.
The native media keep their original case, directory layout, and bytes.
Selection uses the game's asset directories and extensions. English speech
directories `SPRACHE1`, `SPRACHE2`, and `SPRACHE3` and additional media under
`UPGRADE` are included when present. Installer files,
recycle-bin content, and Windows runtime installers are listed as skipped.
Run this on your own game media. Keep the local outputs out of source control.

## Build with the replacement pack

From this source checkout, build each edition with the free-data switch.

```sh
./build.sh main --free-data
./build.sh english --free-data
```

This writes `dist/free-data/main/HOLIDAY.EXE` and
`dist/free-data/english/HOLIDAY.EXE`. Pass the matching executable to the
[replacement pack installer](https://github.com/maci0/holiday-free-data#running-a-source-build).
The switch lets opponents retry their island search when a saved construction
seed points into water. The default build retains the original behavior for
byte comparisons.

## What the manifest records

`manifest.json` lists the input files, their sizes, and the copied, skipped,
or failed outcome. Each copied native row gives its source and output
SHA-256. Paths are relative to the manifest directory. ISO manifests also
record the whole image SHA-256. Companions are nested under their originating
native row, so an installer can copy only entries with `status: copied`.
An unsupported input path or entry type fails validation before extraction
starts. Copy and conversion failures are reported in the manifest and cause
the command to exit nonzero.

## Companions

- With `--png`, ffmpeg converts BMPs to PNG beside the originals. The extractor
  applies no transparency rule. On the German CD, ffmpeg cannot decode
  `GRAFIK/GFXGROU2.BMP`. The CD file contains 109,896 bytes and its BMP
  header declares 572,038 bytes. The extractor records the truncation and
  preserves the original bytes.
- Plain ASCII TXT and DAT files already contain valid UTF-8. Their text
  companions preserve CRLF and NUL bytes. The German media mix encodings.
  Other text remains native unless its table format is supported.
- Twenty fixed-width German DAT tables also have a JSON Lines companion.
  The recognized layouts come from the ANIM, GFX, MONITOR, and TIMEEVNT
  readers and the CD rows. The JSON records preserve the complete raw row
  as hexadecimal and expose numeric prefixes without inferred column
  names. Annotations retain their exact bytes. MAP and HIS save streams
  remain binary.

## Bundling the game DLL

Use `--runtime-dir` with a folder containing the reviewed `WAVEMIX.DLL`
to add it to the bundle. This checks the DLL against the known vendor hash.
The copied DLL goes to `runtime/WAVEMIX.DLL` and has a separate `runtime`
manifest entry. The German CD's loose asset files contain no copy of it.
A fresh CD extraction needs the unchanged DLL from an installed game for
a standalone local game directory. The extractor does not unpack the
CD's custom installer archives.

The packaged executable imports WAVEMIX and components of Windows.
WAVMIX16 is not an import of the executable or the reviewed DLL. No Windows
SDK components are bundled. The German CD supplies German media and does
not provide all files needed for the English edition.
