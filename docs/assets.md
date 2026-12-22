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

## Soundtrack titles and sources

The ten titles below follow a fan gamerip uploaded by `richmaster1343`. Its
“PC-98” label is catalog metadata. MobyGames lists the 1996 release under
Windows and Windows 16-bit. [Fan catalog](https://downloads.khinsider.com/game-soundtracks/album/holiday-island-pc-98-gamerip-1996) · [MobyGames release and credits](https://www.mobygames.com/game/2290/holiday-island/credits/win3x/)

The file column uses the German CD's `MUSIK` directory. Matching names support
the listed associations. The startup and ending records corroborate the title
and ending filenames. [Startup sequence](statemachines/machines/app/app-startup-sequencer.md) · [Ending window](statemachines/machines/app/app-ending-window.md)

These three associations rest on filenames and durations, not on title
metadata. A visual check of the German `MUSIK` directory found `CUBAN.MID`,
`SAMBA.MID`, and `DUB.MID`. Each name abbreviates one catalog title, and VLC
shows the separate jv1010 OGG renditions `CUBAN.OGG`, `SAMBA.OGG`, and
`DUB.OGG` at 5:52, 6:30, and 5:29, within four seconds of the catalog's 5:51,
6:28, and 5:25. No decisive audio match is claimed, and no official source naming
these files was found.

| Catalog title | German CD file |
| --- | --- |
| Holiday Island | `HOLIDAY.MID` |
| Cuban Memories | `CUBAN.MID` |
| Ukanchi | `UKANCHI.MID` |
| Samba Do | `SAMBA.MID` |
| Floatin' | `FLOATIN'.MID` |
| Dub'o'What | `DUB.MID` |
| Anotrian | `ANOTRIAN.MID` |
| Pleite | `PLEITE.MID` |
| Gewonnen | `GEWONN.MID` |
| Endeloop | `ENDELOOP.MID` |

MobyGames credits Andreas Wehrhahn and Björn Teubner for Music and Sound.
A reported fan upload attributes “Cuban Memories” to both. The upload citation,
individual track authorship, and current rights holder remain unverified. No
public-domain dedication was found in the sources reviewed. [Game credits](https://www.mobygames.com/game/2290/holiday-island/credits/win3x/)

Nordischsound's separate *Holiday Island Remastered* release (6 April 2023)
contains “Holiday Island - Holiday Island” and “Holiday Island - Dub'o'What.”
The release page marks it “all rights reserved.” The page establishes the terms
stated for that release only. [Bandcamp release](https://nordischsound.bandcamp.com/album/holiday-island-remastered)

### MIDI and copyright

For U.S. registration, the Copyright Office says standard MIDI encodes a
musical score and playback instructions without fixing a specific series of
sounds. The Office may accept standard MIDI for a musical-work claim and
declines it as a sound-recording deposit. [U.S. Copyright Office Compendium, chapter 800, § 803.4(C)](https://www.copyright.gov/comp3/chap800/ch800-performing-arts.pdf#page=38)

The underlying composition can remain protected in MIDI form. An original
arrangement or a rendered recording with copyrightable authorship may carry
separate rights. Reuse depends on the rights involved, permission, or an
applicable exception under the relevant jurisdiction. [U.S. Copyright Office Circular 14](https://www.copyright.gov/circs/circ14.pdf) · [Circular 56A](https://www.copyright.gov/circs/circ56a.pdf)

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
