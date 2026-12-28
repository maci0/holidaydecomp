# Extracting game assets

Run from the repository root with a game folder or ISO 9660 CD image. Uses Python's standard library only; ISO input requires `bsdtar`.

```sh
python tools/extract_assets.py "/path/to/Holiday Island.iso"
python tools/extract_assets.py "/path/to/installed game" --output output/game-assets
```

Default destination: ignored `output/assets` (must be new or empty and separate from the input). Validates paths and entry types before copying, rejects links, uses exclusive writes, and preserves native case, directory layout and bytes. Selects game asset directories/extensions plus English `SPRACHE1`, `SPRACHE2`, `SPRACHE3` and `UPGRADE` media when present; skips installer files, recycle-bin content and Windows runtime installers. Run only on your own media and keep outputs untracked.

## Soundtrack titles and sources

Titles below come from `richmaster1343`'s fan gamerip (its “PC-98” label is catalog metadata; MobyGames lists the 1996 release for Windows / Windows 16-bit). [Fan catalog](https://downloads.khinsider.com/game-soundtracks/album/holiday-island-pc-98-gamerip-1996) · [MobyGames release and credits](https://www.mobygames.com/game/2290/holiday-island/credits/win3x/)

Files come from the German CD's `MUSIK` directory; matching names and the [startup](statemachines/machines/app/app-startup-sequencer.md) and [ending](statemachines/machines/app/app-ending-window.md) records corroborate title and ending tracks. `CUBAN.MID`, `SAMBA.MID` and `DUB.MID` rest on abbreviated filenames and durations, not title metadata: VLC reports the separate jv1010 OGG renditions `CUBAN.OGG`, `SAMBA.OGG` and `DUB.OGG` at 5:52, 6:30 and 5:29 vs catalog 5:51, 6:28 and 5:25 (within four seconds). No decisive audio match or official naming source exists.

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

MobyGames credits Andreas Wehrhahn and Björn Teubner for Music and Sound; a reported fan upload attributes “Cuban Memories” to both. Upload citation, per-track authorship and current rights holder remain unverified, with no public-domain dedication found. [Game credits](https://www.mobygames.com/game/2290/holiday-island/credits/win3x/)

Nordischsound's *Holiday Island Remastered* (6 April 2023) includes “Holiday Island - Holiday Island” and “Holiday Island - Dub'o'What” under “all rights reserved” (terms for that release only). [Bandcamp release](https://nordischsound.bandcamp.com/album/holiday-island-remastered)

### MIDI and copyright

For U.S. registration, the Copyright Office treats standard MIDI as a musical score and playback instructions without fixing specific sounds: eligible for musical-work claims, not sound-recording deposits. [U.S. Copyright Office Compendium, chapter 800, § 803.4(C)](https://www.copyright.gov/comp3/chap800/ch800-performing-arts.pdf#page=38)

The underlying composition may remain protected in MIDI form, and original arrangements or rendered recordings with copyrightable authorship can carry separate rights; reuse depends on applicable rights, permission or statutory exceptions. [U.S. Copyright Office Circular 14](https://www.copyright.gov/circs/circ14.pdf) · [Circular 56A](https://www.copyright.gov/circs/circ56a.pdf)

## Build with the replacement pack

```sh
./build.sh main
./build.sh english
make win32
```

Classic builds (`dist/HOLIDAY.EXE`, `HOLIDAYE.EXE`, `HOLIDAYX.EXE`, `HOLIDAY32.EXE`, `HOLIDAY32E.EXE`, `HOLIDAY32X.EXE`) share the original Classic data shape with no separate free-data binary; `dist/HOLIDAYPLUS.EXE` adds 2× and 24-bit HD support for the [replacement pack installer](https://github.com/maci0/holiday-free-data#running-a-source-build).

## What the manifest records

`manifest.json` records input paths (relative to manifest dir), sizes, outcome (`copied`, `skipped`, `failed`), source/output SHA-256 for copied files, and whole-image SHA-256 for ISOs. Companions nest under their native row so installers can copy only `status: copied` entries. Unsupported paths/types fail pre-extraction validation; copy/conversion failures are logged and exit nonzero.

## Companions

- `--png` converts BMPs to PNG via ffmpeg with no transparency rule. On the German CD, `GRAFIK/GFXGROU2.BMP` is truncated (109,896 bytes vs 572,038 declared in BMP header); ffmpeg fails, the truncation is logged, and original bytes are kept.
- Plain ASCII TXT/DAT files are already UTF-8; text companions preserve CRLF and NUL bytes. German media mix encodings; other text stays native unless its table format is supported.
- Twenty fixed-width German DAT tables get JSON Lines companions (layouts from ANIM, GFX, MONITOR, TIMEEVNT readers and CD rows), storing full raw hex rows and numeric prefixes without inferred column names. Annotations preserve exact bytes; MAP and HIS saves stay binary.

## Bundling the game DLL

Pass `--runtime-dir` pointing to a folder with the reviewed `WAVEMIX.DLL` to verify its vendor hash, copy it to `runtime/WAVEMIX.DLL`, and add a `runtime` manifest entry. The German CD's loose files omit it (and custom installer archives are not unpacked), so standalone local installs need the unchanged DLL from an installed game.

The packaged EXE imports WAVEMIX and Windows components (neither it nor the reviewed DLL imports WAVMIX16). No Windows SDK components are bundled. The German CD of 1996 does not supply all media of the 1997 editions.
