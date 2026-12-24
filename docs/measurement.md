# What a measurement proves

Use the artifact that tests the claim. Record result, source/input hashes and exact commands. See [current numbers](../STATUS.md) and [confidence labels](evidence.md).

| Check | Establishes | Does not establish |
| --- | --- | --- |
| Source/metadata check | Files, declarations, bindings and generated snapshots agree | Native execution or correct semantics |
| Form codec round trip | The modeled form stream re-encodes consistently | Callback recovery or original artwork |
| Successful Delphi build | The complete source compiles with the selected inputs | A runnable complete game or native byte equality |
| Complete masked body comparison | Agreement outside the explicitly excluded operands | Correct unresolved operands or raw equality |
| Recorded EXACT | The verified byte scope agrees under that workflow | Every other function or the whole image agrees |
| Whole-file byte equality | The entire compared files agree | Original source spelling or ownership |
| Matching-window union | Reference bytes covered by windows found anywhere in the rebuild | Placement, semantic recovery or percent decompiled |

## Current overlap metric

[gen_status.py](../tools/gen_status.py) uses Rebrew's `ne_analysis.comparison_content` with 16-byte windows. Each reference byte covered by any matching window is counted once. The comparison searches the whole rebuilt image, so matches may be at different offsets or in library/data/resource regions.

The receipt also records same-offset bytes and complete-file equality. These are separate from content overlap. A source candidate is not an EXACT verdict, and Rebrew source coverage includes empty stubs.

## Status graphs

`make status-graphics` renders the README's two graphs from Rebrew's status and the [status receipt](../status.json); `make check` fails when they are stale. The raw-file rows are complete-file equality, which measures something else than the stored function verdicts. Main's 37 functions without an EXACT verdict are 36 library-derived procedures and one span Rebrew cannot extract. The English inventory includes unreviewed discovery heads, so only the 157 procedures with English address comments carry verdicts.

## Procedure regions and far calls

For a procedure, read `size` from `src/main/function_structure.json`. Pass
that size and the native offset to `ne-compare`. Holiday's inventory segment
indices start at zero. Rebrew's `--range` segment numbers start at one. This
example scores Holiday's `24:0x006b` using its 72-byte inventory extent.

```sh
uv run --frozen rebrew binary ne-compare bin/main/HOLIDAY.EXE \
  --window 16 --range 25:0x006b:72 --json
```

Read `regions` for matching window starts, covered bytes, consecutive runs and
the file offset of the whole range when it occurs verbatim. Repeat `--range`
to score more procedures in the same comparison. Short extents can have zero
complete windows and still occur verbatim. A differing executable returns
exit 1 even when individual regions match.

Older notes quoted `79/81` for `22:0x4FD1`, `37/51` for `22:0x354C`,
`44/54` for `22:0x33BC`, and `44/50` for `22:0x2D70`. The original
scoring command and inputs for those figures are unavailable. Reproduce
comparisons using this window definition and record the input hashes.

To list references to a callee, run
`uv run --frozen rebrew binary xrefs 0x18005C --kind call --json` with the
callee's flattened inventory address (`segment_index * 0x10000 + offset`).
Internal far calls use their NE fixups. The project-specific call-graph and
heuristic calibration still lives in [call_truth.py](../tools/call_truth.py).

## Freshness

`make status-measure` reads the local original and rebuilt images and records their hashes plus the current source/build-input fingerprint. It does not check that the executable was built from those sources; run `make build` successfully before measuring. `make status` retains that receipt only if the fingerprint still agrees. Native inputs are absent in an asset-free clone, so `make status` there can check the recorded source fingerprint and document consistency, not rerun the binary measurement.

Resource-source changes, including removal of the original icon, change overlap. Never restore excluded image bytes or alter comparison masks just to recover an old headline.

## Native scope

Review the complete function extent, including tails, switch data and cleanup paths. A prefix or first-return scan can miss later blocks. Raw file bytes and mapped zero-filled tails are distinct scopes; see [codegen patterns](codegen-patterns.md#physical-and-mapped-tails).

Per-segment content overlap uses zero-based reference segment indices in the status receipt; index `-1` counts the file bytes after the last segment. It does not assert that the rebuild's segment at the same index has the same contents.
