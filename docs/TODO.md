# Current work

Current counts belong in [STATUS.md](../STATUS.md). Resume bounded tasks via [investigation guide](investigation.md).

## Validation scope

Source restoration passed the stock Delphi build ([status.json](../status.json)) and an asset-free checkout. Native tests cover selected keyboard/helper bindings, key/hide callback arguments, published field layouts, volume/import behavior and flag-refresh code; [provenance](provenance.md) records current failures. None establish complete gameplay.

Form-source edits and address annotations must pass the current build and [form tests](../tools/test_form_sources.py). Check the standard Delphi scaffold separately with `rebrew init --check`.

Record numerical results in [status.json](../status.json) and per-function verdicts in [rebrew-functions.toml](../rebrew-functions.toml). A stored native comparison may predate a doc-only edit; its source/input fingerprint defines its scope.

## Priorities

1. Preserve both byte-identical executables across Pascal compilation and stock packaging, keeping raw compiler checks separate from packaged equality ([shared build evidence](game-binaries.md#exact-shared-language-builds)). No project DLL target is configured.
2. Preserve checked native startup and keep retention support unlinked ([runtime scope](build.md#runtime-scope)); validate live initialization and UI before calling the build playable.
3. Recover empty and unbound routines in [unit map](units.md); review non-empty candidates before claiming completion.
4. Resolve callee identities, stack contracts and near/far pointer distinctions for [blocked codegen families](codegen-walls.md).
5. Establish global storage ownership and alias extents, then migrate reviewed identities into [data registry](../rebrew-data.toml).
6. Keep [per-function verdicts](findings.md#per-function-byte-verdicts-2026-12-09) current by rerunning `rebrew verify` for both targets after source edits. `MAIN.0x000e3bf8` awaits Rebrew support for zero-filled NE segment tails.
7. Validate live UI and gameplay with appropriate original inputs. [Runtime validation](findings.md#wine-runtime-validation-2026-12-09) under 32-bit Wine 8.0 covers new game, building, time, save/load, scenario start, nearly four game years unattended, highscore table, patched-date win with highscore entry and loss with ending film, captured wave output and logged MIDI output. Wine cannot open blank-padded news-picture names in `DATA/FILENAME.DAT` (padded-name links in `GRAFIK` work around it). Speaker playback, rendered MIDI, unpatched scenario completion and native Windows remain unchecked.

Naming remains open across procedures, parameters, locals, controls, types, fields and data. Replace address-based placeholders only with native usage evidence, preserve published RTTI names, keep unknown roles explicit, and verify matched bytes after each batch ([naming rules](source-layout.md#rename-or-move)).

Coordinate-order notes:
- `GFX.GetRegionIdAtCell` takes `(TileX, TileY)`: both initializer and lookup index `TileRegionIdHalfMap[TileX div 2, TileY]`. Trace each caller before renaming or equating its coordinate arguments.
- `SOUND.ReplaceBuildingFootprintKind` calls it inside `with Node^` (classified node `X, Y`, not parameters), obtained from `FindClassifiedNodeAtPoint(Y, X)` (which normalizes and searches classified lists).
- `INFOBOXU.UpdateInfoBoxDescriptor` passes descriptor `X, Y` (also used to index structure/terrain maps).
- MAP's terrain-lowering code passes `X, Y` to `WORLDOBJ.RemoveCellFromRegion`, which indexes the height map in that order and matches caller parameter names.
- The construction footprint helper receives the packed point's Y word before X, then indexes maps as `X, Y`.
- Other WORLDOBJ coordinate names and calls remain under review.

## Definitions of completion

Source existence, form decoding, compilation, matching windows, per-function byte equality and whole-game behavior are distinct milestones ([evidence rules](evidence.md), [measurement](measurement.md)). No percentage from one substitutes for another.
