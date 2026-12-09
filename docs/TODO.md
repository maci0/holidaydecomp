# Current work

Keep current counts and headlines in [STATUS.md](../STATUS.md). Resume bounded tasks with the [investigation guide](investigation.md).

## Validation scope

The source restoration was checked with the stock Delphi build (receipt in [status.json](../status.json)) and with an asset-free source checkout. Native tests cover selected keyboard/helper bindings, key/hide callback arguments, published field layouts, volume/import behavior and flag-refresh code; the [provenance ledger](provenance.md) records which of them currently fail. They do not establish complete gameplay.

Form-source changes and address annotations must pass the current build and [form tests](../tools/test_form_sources.py). The standard Delphi scaffold is checked separately with `rebrew init --check`.

Current numerical results belong in [status.json](../status.json), and per-function verified verdicts in [rebrew-functions.toml](../rebrew-functions.toml). A stored native comparison may be older than a documentation-only edit; its source/input fingerprint states the scope.

## Priorities

1. Preserve both byte-identical executables through Pascal compilation and the stock packaging stage. Keep raw compiler checks separate from packaged file equality. See the [shared build evidence](game-binaries.md#exact-shared-language-builds). No project DLL target is configured.
2. Preserve the checked native startup and keep retention support unlinked ([runtime scope](build.md#runtime-scope)); validate live initialization and UI before treating the build as playable.
3. Recover empty and unbound routines in the [unit map](units.md); review existing non-empty candidates before claiming them complete.
4. Resolve callee identities, stack contracts and near/far pointer distinctions for the [blocked codegen families](codegen-walls.md).
5. Establish global storage ownership and alias extents, then migrate reviewed identities into the [data registry](../rebrew-data.toml).
6. Keep the [per-function verdicts](findings.md#per-function-byte-verdicts-2026-12-09) current: rerun `rebrew verify` for both targets after source edits. One row (`MAIN.0x000e3bf8`) waits on rebrew reading zero-filled NE segment tails.
7. Validate actual UI and gameplay behavior with appropriate original inputs. The [runtime validation](findings.md#wine-runtime-validation-2026-12-09) covers new game, building, time, save and load, a scenario start, almost four game years of unattended play, the highscore table, a game win with highscore entry and a scenario loss with its ending film (from saves with patched dates), captured wave output and logged MIDI output under 32-bit Wine 8.0. Wine cannot open the blank-padded news-picture names in `DATA/FILENAME.DAT` (padded-name links in `GRAFIK` work around it). Playback on real speakers, rendered MIDI, a scenario end by unpatched play and native Windows remain unchecked.

Naming remains open across procedures, parameters, locals, controls, types,
fields and data. Replace address-based placeholders when native use establishes
a role, preserve published RTTI names, and verify that each batch preserves the
matched bytes. The [naming rules](source-layout.md#rename-or-move) describe the
first state and sound batch; unknown roles must stay explicit.

The first and second arguments of `GFX.GetRegionIdAtCell` follow tile X and Y:
the region map initializer writes `TileRegionIdHalfMap[TileX div 2, TileY]`,
and the lookup reads the same indices. Continue tracing individual callers
before renaming their coordinates or treating their inputs as equivalent.

In `SOUND.ReplaceBuildingFootprintKind`, the region lookup is inside
`with Node^`, so its `X` and `Y` refer to the classified node fields, not the
procedure's parameters. The node comes from `FindClassifiedNodeAtPoint(Y, X)`,
which normalizes the point and searches the classified lists. In
`INFOBOXU.UpdateInfoBoxDescriptor`, the lookup uses the descriptor's `X` and
`Y`, also used together to index the structure and terrain maps. MAP passes
`X, Y` from its terrain-lowering operation to WORLDOBJ's
`RemoveCellFromRegion`, which indexes the height map in that same order; its
parameter names follow the caller. The construction footprint helper receives
the packed point's Y word before its X word, then indexes the maps as X, Y.
Other WORLDOBJ coordinate names and calls still need review.

## Definitions of completion

A source body existing, a form decoding, the compiler succeeding, matching windows, per-function byte equality and whole-game behavior are different milestones. [Evidence rules](evidence.md) and [measurement](measurement.md) define them. No percentage from one milestone substitutes for another.
