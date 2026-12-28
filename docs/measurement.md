# What a measurement proves

Use the artifact that tests the claim; record result, source/input hashes and exact commands. See [current numbers](../STATUS.md).

| Check | Establishes | Does not establish |
| --- | --- | --- |
| Source/metadata check | Files, declarations, bindings and generated snapshots agree | Native execution or semantics |
| Form codec round trip | Modeled form stream re-encodes consistently | Callback recovery or original artwork |
| Successful Delphi build | Complete source compiles with selected inputs | Runnable game or byte equality |
| Complete masked body comparison | Agreement outside explicitly excluded operands | Unresolved operands or raw equality |
| Recorded EXACT | Verified byte scope agrees under that workflow | Other functions or whole image |
| Whole-file byte equality | Entire compared files agree | Original source spelling or ownership |
| Matching-window union | Reference bytes covered by windows anywhere in rebuild | Placement, semantics or percent decompiled |

## Current overlap metric

[gen_status.py](../tools/gen_status.py) uses Rebrew's `ne_analysis.comparison_content` with 16-byte windows, counting each covered reference byte once across the entire rebuilt image (matches may sit at different offsets or in library/data/resource regions).

The receipt records same-offset bytes and complete-file equality separately from content overlap. A source candidate is not an EXACT verdict, and Rebrew source coverage includes empty stubs.

## Status graphs

`make status-graphics` renders the README graphs from Rebrew's verdicts and [status.json](../status.json) (`make check` fails if stale).

- **File match**: complete-file equality of the packaged image, separate from function verdicts.
- **Function matches**: the game's own functions. The 36 library-derived procedures of each target are left out.
- **Code by origin**: `make status-measure` counts as library every unit in DCC's link map that has no source here. The rest is mostly class tables and text constants between functions.

Once the whole file is equal, every span in it is equal too, so a function verdict adds only as much as its address and size are right. [gen_functions_json.py](../tools/gen_functions_json.py) discovers the inventories in the original files. They were checked against DCC's map with line numbers (`-GD -$D+ -$L+` leaves the executable unchanged): the entries of all 1,267 bound German and all 1,289 bound English routines are at their `begin` lines, and their sizes end at the return behind the `end` line, apart from jump tables and constants after it. A segment's last procedure is listed one byte short because the packer drops the final zero of `retf N`. The German expanded inventory has the English entries and sizes except for [four changed routines](game-binaries.md#german-erweiterte-version); `japan` uses the English one.

## Procedure regions and far calls

Read `size` from `src/main/function_structure.json` and pass native offset + size to `ne-compare`. Inventory segment indices are zero-based; Rebrew `--range` segment numbers are one-based (example: Holiday `24:0x006b`, 72 bytes):

```sh
uv run --frozen rebrew binary ne-compare bin/main/HOLIDAY.EXE \
  --window 16 --range 25:0x006b:72 --json
```

Inspect `regions` for matching window starts, covered bytes, runs and verbatim file offsets (repeat `--range` for multiple procedures; short extents can match verbatim with zero full windows). Differing EXEs exit 1 even when ranges match.

Older figures (`79/81` for `22:0x4FD1`, `37/51` for `22:0x354C`, `44/54` for `22:0x33BC`, `44/50` for `22:0x2D70`) lack their original commands/inputs; reproduce with this window definition and record input hashes.

List callee references with `uv run --frozen rebrew binary xrefs 0x18005C --kind call --json` using the flattened address (`segment_index * 0x10000 + offset`; internal far calls use NE fixups).

## Freshness

`make status-measure` records local reference/rebuilt hashes and the source/build-input fingerprint (it does not verify the EXE came from those sources; run `make build` first). `make status` keeps the receipt only if the fingerprint still matches; in asset-free clones it validates fingerprint and doc consistency only.

Resource edits (including removing the original icon) change overlap; never restore excluded bytes or alter masks to chase an old score.

## Native scope

Review complete function extents (tails, switch data, cleanup paths), not just prefixes or first returns. Raw file bytes and mapped zero-filled tails are separate scopes ([physical and mapped tails](codegen-patterns.md#physical-and-mapped-tails)).

Per-segment content overlap in `status.json` uses zero-based reference segment indices (`-1` = bytes after the last segment) and does not imply same-index segment equality.
